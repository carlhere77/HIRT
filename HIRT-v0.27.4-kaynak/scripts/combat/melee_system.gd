class_name MeleeSystem
extends RefCounted
## v0.64.0: oyuncunun yakın dövüşü (yumruk, tekme, diz, dirsek, kafa, itme, yaka, fırlatma, bıçak).
## Her hareket AttackData kaydıdır: süre, hasar, menzil, dayanıklılık, toparlanma. Vuruş, uzvun süpürdüğü yolun
## hedef kapsülüyle kesişimiyle bulunur (HitboxComponent). Girdi tamponu ve kombo ComboSystem'dedir.

enum S { IDLE, WINDUP, ACTIVE, RECOVER }

var p: Player
var model: HumanModel
var combo: = ComboSystem.new()
var vit: = StaminaSystem.new()
var hitbox: HitboxComponent
var state: int = S.IDLE
var cur: AttackData = null
var cur_tok: = ""
var cur_bonus: = 1.0
var cur_combo: = ""
var cur_more: = false
var t: = 0.0
var held: NPC = null
var held_t: = 0.0
var _chain: = 0
var _chain_until: = 0.0
var _side: = false            # kroşe/aparkat sol-sağ dönüşümü
var _hold_t: = -1.0           # sol tık basılı süresi (ağır yumruk için)
var _hit_count: = 0
var last_move: = ""
var last_hits: = 0
var stats: Dictionary = {"vurus": 0, "kombo": 0, "karsi": 0, "firlatma": 0}

func _init(player: Player) -> void:
	p = player
	model = player.model
	hitbox = HitboxComponent.new(player, model)
	vit.knocked_down.connect(_on_balance_lost)
	CombatAudio.ensure()

func busy() -> bool:
	return state != S.IDLE

func knows(mv: String) -> bool:
	return CombatProgression.knows(mv)

# ------------------------------------------------------------------ girdi
func _shared_free() -> bool:
	# F'nin araca bin işlevi: yakında araç varsa o kazanır; yoksa tekme atılabilir
	if p.main == null or not p.main.has_method("_nearest_car_name"):
		return false
	return p.main._nearest_car_name() == ""

func _knife() -> bool:
	return Game.equipped == "bicak" and p.tool_override == ""

func tick(delta: float) -> void:
	combo.tick(delta)
	var ready: = p._stagger <= 0.0 and p._floor_t <= 0.0
	if ready:
		_input(delta)
	_advance(delta)
	_held_tick(delta)
	p._windup = 0.0 if state != S.IDLE else -1.0

func vitals(delta: float) -> void:
	vit.tick(delta, p._in_fight or state != S.IDLE, Game.stamina)
	CombatAudio.tick(p.main, p, vit, delta, p._in_fight)
	if p.main != null and p.main.get("cam") != null:
		p.main.cam.fov_extra = CombatCamera.fov_extra(p, vit)

func _input(delta: float) -> void:
	# --- hafif (basınca HEMEN) / ağır (basılı tutma) --- v0.66.0: yumruk tuşu bırakınca değil basınca atılır
	if Input.is_action_just_pressed("attack"):
		_hold_t = 0.0
		_request("P" if p.blocking else "L")
	if _hold_t >= 0.0:
		_hold_t += delta
		if not Input.is_action_pressed("attack"):
			_hold_t = -1.0
		elif _hold_t >= 0.5:
			_hold_t = -1.0
			if not p.blocking:
				_request("H")
	# kroşe / aparkat tuşları (sol-sağ dönüşümlü)
	if Input.is_action_just_pressed("hook_attack"):
		_request("HK")
	if Input.is_action_just_pressed("upper_attack"):
		_request("UC")
	if Input.is_action_just_pressed("heavy_attack"):
		_request("H")
	# F ve E araç / etkileşimle paylaşılır: yakında düşman yoksa o işlevlere bırakılır
	if Input.is_action_just_pressed("kick") and (p.fight_target_near() or _shared_free()):
		_request("K")
	if Input.is_action_just_pressed("grab") and (p.fight_target_near() or held != null):
		_request("G")
	if Input.is_action_just_pressed("dodge"):
		_request("D")

## Girdi geldi: boştaysa hemen, değilse tampona
func _request(tok: String) -> void:
	if not combo.press(tok):
		return
	if state == S.IDLE or (state == S.RECOVER and cur != null and t >= cur.recovery * 0.62):
		_try_start(tok)
	else:
		combo.buffer(tok)

func _move_default(tok: String) -> String:
	var kn: = _knife()
	var run: bool = Vector2(p.velocity.x, p.velocity.z).length() > 5.5
	match tok:
		"L":
			if p._parry_t > 0.0 and not kn:
				return "counter"
			if kn:
				if run:
					return "k_run"
				var ch: = ["k_slash", "k_backslash", "k_thrust"]
				return ch[_chain % ch.size()]
			if run and knows("run_attack"):
				return "run_attack"
			if p.crouching:
				return "body"
			var chn: = ["jab", "cross", "hook", "cross", "upper"]
			return chn[_chain % chn.size()]
		"HK":
			if kn:
				return "k_slash"
			_side = not _side
			return "hook" if _side else "hook_r"
		"UC":
			if kn:
				return "k_thrust"
			_side = not _side
			return "upper_l" if _side else "upper"
		"H":
			if kn:
				return "k_overhead" if p.crouching or _chain >= 2 else "k_lunge"
			return "haymaker"
		"K":
			var tg: = p._find_target(1.5, 0.3)
			if tg is NPC and tg.state == NPC.S.DOWN:
				return "stomp"
			if tg != null and p.global_position.distance_to(tg.global_position) < 1.25:
				return "knee"
			return "kick_front"
		"G":
			if held != null:
				return "throw" if knows("throw") else "shove"
			return "grab"
		"P":
			return "shove"
	return ""

func _try_start(tok: String) -> void:
	if p._attack_cd > 0.0 and state == S.IDLE and tok != "D":
		combo.buffer(tok)
		return
	if tok == "D":
		_dodge()
		return
	# sessiz bayıltma / infaz (arkadan, farkında olmayan)
	if tok == "L" and state == S.IDLE and p.try_takedown():
		return
	var dm: = _move_default(tok)
	if dm == "":
		return
	var r: = combo.resolve(tok, dm, Callable(self, "knows"), CombatProgression.style())
	var mv: String = str(r["move"])
	var a: = CombatDB.attack(mv)
	if a == null:
		a = CombatDB.attack(dm)
		if a == null:
			return
	if not knows(a.id) and a.unlock != "":
		a = CombatDB.attack(dm)
	# v0.71.0: elde bıçak varken yumruk kombosu çözülse bile yalnızca bıçak hareketi yapılır
	if _knife() and a != null and a.kind != "knife" and tok in ["L", "HK", "UC", "H"]:
		a = CombatDB.attack(dm)
		r = {"move": dm, "bonus": 0.0, "combo": "", "cont": false}
		if a == null or a.kind != "knife":
			return
	# dayanıklılık
	var cost: float = a.stamina * combo.stamina_mult() * (1.0 + vit.fatigue * 0.3)
	if Game.stamina < cost * 0.4:
		p.main.hud.show_notify("Nefesin kesildi!") if p.main and randf() < 0.1 else null
		return
	Game.use_stamina(cost)
	_start(a, tok, float(r["bonus"]), str(r["combo"]), bool(r["cont"]))

func _start(a: AttackData, tok: String, bonus: float, combo_name: String, more: bool) -> void:
	cur = a
	cur_tok = tok
	cur_bonus = bonus
	cur_combo = combo_name
	cur_more = more
	t = 0.0
	state = S.WINDUP
	last_move = a.id
	var tempo: = vit.tempo()
	if model.pose != "":
		model.set_pose("")
	model.play_action(a.anim, a.duration / tempo, 0.0, a.mirror)
	var hit_in: = a.hit_time / tempo
	if a.lunge > 0.0:
		p._step_in(hit_in, a.lunge)
	_chain = (_chain + 1) if Time.get_ticks_msec() / 1000.0 < _chain_until else 1
	if _chain > 8:
		_chain = 1
	if a.effect in ["push", "stun"] or a.heavy:
		_chain = 0
	p._attack_cd = 0.0
	p.model.rotation.y = _face_target(a)
	Sfx.play("whoosh", -12.0, randf_range(0.85, 1.2) if not a.heavy else 0.8)
	if p.main:
		p.main.make_noise(p.global_position, 9.0 if not a.heavy else 12.0, p)

func _face_target(a: AttackData) -> float:
	var tg: Node3D = p._find_target(a.reach + 0.8, 0.2)
	if tg == null:
		return model.rotation.y
	var to: = tg.global_position - p.global_position
	return atan2(to.x, to.z)

func _advance(delta: float) -> void:
	if state == S.IDLE or cur == null:
		return
	t += delta
	var tempo: = vit.tempo()
	var hit_t: = cur.hit_time / tempo
	match state:
		S.WINDUP:
			if t >= hit_t:
				state = S.ACTIVE
				if cur.effect == "throw":
					throw_held()
				hitbox.begin(cur.limb if cur.limb != "" else "hand_r", 0.26 if cur.kind != "knife" else 0.2)
				_bag_done = false
				last_hits = 0
		S.ACTIVE:
			_sweep()
			if t >= hit_t + maxf(0.12, cur.active_len):
				if last_hits == 0:
					_assist_hit()
				hitbox.end()
				state = S.RECOVER
				_finish_swing()
		S.RECOVER:
			if t >= cur.recovery / tempo + hit_t:
				state = S.IDLE
				var window: = cur.combo_window
				_chain_until = Time.get_ticks_msec() / 1000.0 + window
				combo.window_until = maxf(combo.window_until, Time.get_ticks_msec() / 1000.0 + window)
				var b: = combo.take_buffer()
				if b != "":
					_try_start(b)
	# toparlanma bittiğinde ama kombo penceresi içinde tampondaki girdi
	if state == S.RECOVER and t >= hit_t + cur.recovery * 0.62:
		var b2: = combo.buffered
		if b2 != "" and (cur_more or cur_combo != ""):
			combo.take_buffer()
			_try_start(b2)

func _candidates() -> Array:
	var out: Array = []
	if p.main == null:
		return out
	for n in p.main.npcs:
		if not is_instance_valid(n) or not n.visible or n.is_crew:
			continue
		if n.state in [NPC.S.HOME, NPC.S.DEAD]:
			continue
		if n.state == NPC.S.DOWN and cur.id != "stomp":
			continue
		if n == held:
			continue
		var to: Vector3 = n.global_position - p.global_position
		if absf(to.y) > 1.8 or to.length() > cur.reach + 0.5:
			continue
		out.append(n)
	return out

var _bag_done: = false   # v0.78.1: bu savuruş bir boks torbasına değdi mi
func _sweep() -> void:
	var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
	if not _bag_done and HeavyBag.strike(p.global_position, fwd, cur.reach, 1.6 if (cur.heavy or cur.poise >= 2.0) else 1.0):
		_bag_done = true
	var cands: Array = []
	for n in _candidates():
		var to: Vector3 = n.global_position - p.global_position
		to.y = 0
		var d: = to.length()
		if d > 0.35 and fwd.dot(to.normalized()) < cur.arc - 0.1:
			continue
		cands.append(n)
	for tg in hitbox.sweep(cands):
		_land(tg)

## Düşük kare hızında uzuv yolu örneklenemeyebilir: menzil ve koni içindeki en yakın hedef, savuruş bitince cömertçe isabet sayılır
func _assist_hit() -> void:
	var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
	var best: Node3D = null
	var bd: = cur.reach
	for n in _candidates():
		if hitbox.already_hit(n):
			continue
		var to: Vector3 = n.global_position - p.global_position
		to.y = 0
		var dd: = to.length()
		if dd > bd or (dd > 0.35 and fwd.dot(to.normalized()) < cur.arc):
			continue
		bd = dd
		best = n
	if best != null:
		hitbox.mark(best)
		_land(best)

func _land(tg: Node3D) -> void:
	var a: = cur
	last_hits += 1
	stats["vurus"] += 1
	if a.effect == "grab":
		_grab(tg)
		return
	var bonus: = cur_bonus
	var finisher: bool = tg is NPC and tg.is_stunned()
	if finisher:
		bonus *= 2.2
		p.main.hud.show_notify("Bitirici darbe!") if p.main else null
	var tip: = hitbox.tip()
	var was_block: bool = tg is NPC and tg.is_blocking()
	var res: = DamageSystem.melee_hit(p, tg, a, bonus, tip, vit, combo.spam)
	if not is_instance_valid(tg):
		return
	# --- geri bildirim: ses, kıvılcım, kamera, hit-stop
	var dir: Vector3 = ((tg.global_position - p.global_position) * Vector3(1, 0, 1)).normalized()
	if not was_block:
		Sfx.play_at(CombatAudio.hit_sound(a.kind), tip, p.get_parent(), -2.0 if a.heavy else -5.0)
		CombatEffects.hit_spark(p.main, tip, -dir, a.kind, a.heavy)
		CombatCamera.hit(p.main, dir, 1.0 if (a.heavy or finisher) else 0.5)
		p._hitstop(0.085 if (a.heavy or finisher) else 0.04)
	else:
		Sfx.play_at("impact", tip, p.get_parent(), -6.0)
	if finisher:
		CombatCamera.slowmo(p.get_tree(), 0.35, 0.28)
	if a.kind == "knife" and tg is NPC and not was_block:
		_bleed(tg, a)
	if a.effect == "counter":
		stats["karsi"] += 1
		if p.main:
			p.main.hud.show_notify("Karşı vuruş!")
		p._parry_t = 0.0
	vit.add_adrenaline(5.0 if a.heavy else 3.0)
	CombatProgression.add_xp(2 if a.heavy else 1)
	if p.main:
		p.main.make_noise(p.global_position, 14.0, p)

func _bleed(tg: NPC, a: AttackData) -> void:
	var bt: = 5.0 if a.heavy else 4.0
	var bd: = 3.0 if a.heavy else 1.2
	for b in p._bleeds:
		if b[0] == tg:
			b[1] = maxf(float(b[1]), bt)
			b[2] = minf(5.0, float(b[2]) + bd * 0.5)
			return
	p._bleeds.append([tg, bt, bd])

func _finish_swing() -> void:
	if cur == null:
		return
	var bonus: = cur_bonus
	if last_hits > 0:
		combo.commit(cur_tok, cur.id, cur.recovery + cur.combo_window, cur_combo, cur_more)
		if cur_combo != "":
			stats["kombo"] += 1
			if p.main:
				p.main.hud.show_notify("Kombo: %s" % cur_combo)
			CombatProgression.add_xp(4)
	else:
		# ıska: kombo kırılır, dayanıklılık boşa gider
		combo.reset()
		Game.use_stamina(2.0)
	_hold_t = -1.0

# ------------------------------------------------------------------ yakalama / fırlatma
func _grab(tg: Node3D) -> void:
	if not (tg is NPC) or not tg.is_alive():
		return
	if tg.has_method("grabbed_by"):
		tg.grabbed_by(p, 2.6)
		held = tg
		held_t = 2.6
		Sfx.play("punch", -10.0, 1.4)
		combo.mark("G", "grab", 1.2)

func _held_tick(delta: float) -> void:
	if held == null:
		return
	if not is_instance_valid(held) or not held.is_alive() or held.state in [NPC.S.DOWN, NPC.S.DEAD]:
		held = null
		return
	held_t -= delta
	if held_t <= 0.0:
		release()

func release() -> void:
	if held != null and is_instance_valid(held) and held.has_method("released"):
		held.released()
	held = null

## Tutulan hedefi fırlat (throw hareketi vuruş anında çağrılır)
func throw_held() -> void:
	if held == null:
		return
	var h: = held
	release()
	var dir: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
	stats["firlatma"] += 1
	if is_instance_valid(h):
		h.take_hit(p, 14.0 * Game.power_mult(), true, false)
		if is_instance_valid(h) and h.has_method("combat_effect"):
			h.combat_effect({"zone": "govde", "dmg": 14.0, "attack": CombatDB.attack("throw"), "attacker": p, "dir": dir})
		CombatCamera.hit(p.main, dir, 1.0)

# ------------------------------------------------------------------ kaçınma
func _dodge() -> void:
	if p._dodge_cd > 0.0 or Game.stamina < 12.0:
		return
	var inp: = p.get_input_vector()
	var dir: Vector3
	var anim: = "dodge_back"
	if inp.length() > 0.2:
		dir = Vector3(inp.x, 0, inp.y).rotated(Vector3.UP, p.cam_yaw).normalized()
		var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
		anim = "dodge_side" if absf(fwd.dot(dir)) < 0.7 else ("dodge_back" if fwd.dot(dir) < 0.0 else "slip")
	else:
		dir = -Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
	if anim == "slip" and not knows("slip"):
		anim = "dodge_side"
	var a: = CombatDB.attack(anim)
	Game.use_stamina((a.stamina if a else 13.0) * (1.0 + vit.fatigue * 0.3))
	p._dodge_dir = dir
	p._dodge_t = 0.3
	p._dodge_cd = 0.8
	state = S.IDLE
	hitbox.end()
	model.play_action(anim, 0.34, 0.0, dir.dot(model.global_transform.basis.x) < 0.0)
	combo.mark("D", anim, 0.8)
	Sfx.play("whoosh", -9.0, 1.3)

# ------------------------------------------------------------------ hasar alınırken
func on_block() -> void:
	combo.mark("B", "parry", 0.6)

## Player.take_hit sonunda: bölgesel yaralanma, denge, adrenalin
func on_hurt(attacker: Node3D, dmg: float, heavy: bool) -> void:
	var zone: = StaminaSystem.roll_incoming_zone()
	vit.injure(zone, dmg * CombatDB.zone_mult(zone), 1.0)
	vit.add_adrenaline(10.0 + dmg * 0.3)
	if state != S.IDLE and heavy:
		interrupt()
	elif state != S.IDLE and cur != null and cur.poise < 1.5 and dmg > 8.0:
		interrupt()
	if held != null:
		release()
	var from: = (attacker.global_position - p.global_position) * Vector3(1, 0, 1) if attacker else Vector3.ZERO
	var bal: = dmg * (1.6 if heavy else 0.7) * (1.5 if zone.ends_with("bacak") else 1.0)
	if zone == "bas":
		bal *= 1.3
	if vit.hit_balance(bal) and p._floor_t <= 0.0:
		_fall(-from.normalized() if from.length() > 0.01 else Vector3.ZERO, heavy)

func interrupt() -> void:
	state = S.IDLE
	hitbox.end()
	combo.reset()
	cur = null

func _on_balance_lost() -> void:
	pass

func _fall(dir: Vector3, heavy: bool) -> void:
	interrupt()
	RagdollController.knock_down(p, dir, 5.0 if heavy else 3.0, 1.5 if heavy else 1.1)
	if p.main:
		p.main.hud.show_notify("Dengeni kaybettin!")

## Savunmasız tekme/itme sonrası oyuncunun yere düşmesi (dışarıdan)
func knock_player(dir: Vector3, force: float, dur: float) -> void:
	interrupt()
	RagdollController.knock_down(p, dir, force, dur)

## Test / yeni oyun: tüm durumu sıfırla
func reset_all() -> void:
	state = S.IDLE
	hitbox.end()
	combo.reset()
	held = null
	cur = null
	_hold_t = -1.0
