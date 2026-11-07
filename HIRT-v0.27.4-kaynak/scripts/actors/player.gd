class_name Player
extends CharacterBody3D


const WALK_SPEED: = 3.6
const RUN_SPEED: = 7.2
const JUMP_VELOCITY: = 7.0
const ACCEL: = 14.0

var cam_yaw: float = 0.0
var move_input: = Vector2.ZERO
var model: HumanModel
var detector: Area3D
var vehicle: Node = null
var frozen: = false
const GANG_DMG_MULT: = 0.55
var blocks_made: = 0
var _step_d: = 0.0

var _windup: = -1.0
var _attack_cd: = 0.0
var _dodge_t: = 0.0
var _dodge_cd: = 0.0
var _dodge_dir: = Vector3.ZERO
var _combo: = 0
var _combo_t: = 0.0
var _stagger: = 0.0
var _no_dmg_t: = 10.0
var blocking: = false
var lock_target: Node3D = null
var down: = false
var crouching: = false
var main: Node
var _windup_need: = 0.15

var _charge_t: = -1.0
var _parry_t: = 0.0
var _punch_mult: = 1.0
var _punch_heavy: = false
var _punch_kind: = ""
var punches_thrown: = {}
const CHARGE_T: = 0.42

const PUNCH_CHAIN: = [
	["jab_l", "jab", true, 0.85, false, 0.32, 0.12], 
	["cross", "jab", false, 1.05, false, 0.34, 0.13], 
	["hook_l", "hook", true, 1.2, false, 0.38, 0.17], 
	["upper", "uppercut", false, 1.55, true, 0.48, 0.24], 
]

var aiming: = false
var _fire_cd: = 0.0
var _bloom: = 0.0
var _reload_t: = -1.0
var _reload_dur: = 1.0
var last_hit_marker: = 0.0
var last_lethal: = false
const CROUCH_SPEED: = 1.9
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

var _last_pos: = Vector3.ZERO

func _ready() -> void :
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	collision_layer = 1 << 1
	collision_mask = 1 | (1 << 2) | (1 << 3)
	var cs: = CollisionShape3D.new()
	var cap: = CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	add_child(cs)
	model = HumanModel.new()
	add_child(model)
	model.setup_appearance(_look_for(Game.outfit))
	detector = Area3D.new()
	detector.collision_layer = 0
	detector.collision_mask = 1 << 5
	detector.monitoring = true
	var dcs: = CollisionShape3D.new()
	var ds: = SphereShape3D.new()
	ds.radius = 1.8
	dcs.shape = ds
	dcs.position = Vector3(0, 0.9, 0)
	detector.add_child(dcs)
	add_child(detector)
	Game.outfit_changed.connect(_on_outfit)
	floor_snap_length = 0.4


func _look_for(id: String) -> Dictionary:
	var o: Dictionary = Game.OUTFITS.get(id, Game.OUTFITS["esofman"])
	var suit: bool = o.get("style", "") == "suit"
	return {"top": o["ust"], "bottom": o["alt"], "hair_col": Game.hair_color, "skin": Color(0.82, 0.62, 0.44), 
		"gender": "m", "hair": str(Game.flags.get("sac_modeli", "fade")), "stubble": str(Game.flags.get("sakal", "stubble")) == "stubble",
		"beard": str(Game.flags.get("sakal", "stubble")) == "beard", "mustache": str(Game.flags.get("sakal", "")) == "mustache", "goatee": str(Game.flags.get("sakal", "")) == "goatee", "mole": true, "nose": 1.35, "build": 0.98, "height": 1.02, 
		"style": o.get("style", "puffer"), "skinny": not suit, "shoes": "dress" if suit else "sneaker", 
		"shoe_col": Color.html(str(Game.flags["shoe_color"])) if Game.flags.has("shoe_color") else o.get("shoe", Color(0.95, 0.95, 0.95)), "accent": Color(0.55, 0.08, 0.1), 
		"gng_code": id if o.get("brand", "") == "GNG" else "", "gng_short": o.get("kategori", "") == "Şort"}

func _on_outfit(id: String) -> void :
	var r: = model.rotation
	model.setup_appearance(_look_for(id))
	model.rotation = r

func get_input_vector() -> Vector2:
	var v: = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if Game.has_meta("test_move"):
		var t: Vector2 = Game.get_meta("test_move")
		if t.length() > v.length():
			v = t
	return v.limit_length(1.0)

func _physics_process(delta: float) -> void :
	if global_position.distance_to(_last_pos) > 3.0:
		reset_physics_interpolation()
	_last_pos = global_position
	if vehicle != null:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	_dodge_t = maxf(0.0, _dodge_t - delta)
	_dodge_cd = maxf(0.0, _dodge_cd - delta)
	_combat(delta)
	var inp: = Vector2.ZERO if (frozen or down) else get_input_vector()
	if _stagger > 0.0:
		inp *= 0.25
	if blocking:
		inp *= 0.45
	var dir: = Vector3(inp.x, 0, inp.y).rotated(Vector3.UP, cam_yaw)
	var running: = Input.is_action_pressed("run")
	var speed: = WALK_SPEED
	if crouching:
		speed = CROUCH_SPEED
		running = false
	if running and dir.length() > 0.1 and Game.stamina > 1.0 and not blocking:
		speed = RUN_SPEED
		Game.use_stamina(14.0 * delta)
	else:
		Game.regen_stamina(9.0 * delta)
	var target: = dir * speed
	var hv: = Vector3(velocity.x, 0, velocity.z)
	hv = hv.move_toward(target, ACCEL * delta * (1.0 if is_on_floor() else 0.35) * speed)
	velocity.x = hv.x
	velocity.z = hv.z
	if not frozen and Input.is_action_just_pressed("jump") and is_on_floor():
		if blocking and _dodge_cd <= 0.0 and Game.stamina >= 18.0:
			_dodge_dir = dir.normalized() if dir.length() > 0.1 else - Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
			_dodge_t = 0.26
			_dodge_cd = 0.85
			Game.use_stamina(18.0)
			_windup = -1.0
			_charge_t = -1.0
		elif crouching:
			set_crouch(false)
		else:
			velocity.y = JUMP_VELOCITY
	if _dodge_t > 0.0:
		velocity.x = _dodge_dir.x * 6.0
		velocity.z = _dodge_dir.z * 6.0
	move_and_slide()
	if lock_target != null and is_instance_valid(lock_target) and (blocking or _windup >= 0.0):
		var tl: = lock_target.global_position - global_position
		model.rotation.y = lerp_angle(model.rotation.y, atan2(tl.x, tl.z), minf(1.0, delta * 14.0))
	elif hv.length() > 0.3:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(hv.x, hv.z), minf(1.0, delta * 12.0))
	model.crouch = crouching
	model.animate(hv.length(), delta, not is_on_floor())

	if is_on_floor() and hv.length() > 0.5:
		_step_d += hv.length() * delta
		if _step_d > (1.9 if speed > WALK_SPEED else 1.35):
			_step_d = 0.0
			if not crouching:
				Sfx.play("step", -14.0 if speed <= WALK_SPEED else -10.0, randf_range(0.85, 1.15))
				if main:
					main.make_noise(global_position, 4.5 if speed <= WALK_SPEED else 11.0, self, "adim")
	if global_position.y < -10.0:
		global_position = Vector3(global_position.x, 2, global_position.z)
		velocity = Vector3.ZERO

func nearest_interactable() -> Interactable:
	if vehicle != null or detector == null:
		return null
	var best: Interactable = null
	var bd: = INF
	for a in detector.get_overlapping_areas():
		if a is Interactable and a.enabled and a.visible:
			var d: = global_position.distance_to(a.global_position)
			if d < bd:
				bd = d
				best = a
	return best

func enter_vehicle(car: Node) -> void :
	vehicle = car
	visible = false
	collision_layer = 0
	collision_mask = 0
	velocity = Vector3.ZERO

func exit_vehicle(pos: Vector3) -> void :
	vehicle = null
	visible = true
	collision_layer = 1 << 1
	collision_mask = 1 | (1 << 2) | (1 << 3)
	global_position = pos
	velocity = Vector3.ZERO
	_last_pos = pos
	if is_inside_tree():
		reset_physics_interpolation()

func teleport(pos: Vector3, yaw: float = 0.0) -> void :
	global_position = pos
	velocity = Vector3.ZERO
	model.rotation.y = yaw
	_last_pos = pos
	if is_inside_tree():
		reset_physics_interpolation()



func is_winding_up() -> bool:
	return _windup >= 0.0

func is_down() -> bool:
	return down

func _combat(delta: float) -> void :
	_attack_cd -= delta
	_combo_t -= delta
	_stagger -= delta
	_no_dmg_t += delta
	_fire_cd -= delta
	_bloom = maxf(0.0, _bloom - delta * 2.6)
	if _no_dmg_t > 6.0 and Game.health < 100.0:
		Game.health = minf(100.0, Game.health + 1.5 * delta)
	if frozen or down or get_tree().paused:
		blocking = false
		_set_aiming(false)
		return
	if Game.is_gun(Game.equipped):
		blocking = false
		_gun(delta)
		return
	_set_aiming(false)
	_reload_t = -1.0
	blocking = Input.is_action_pressed("block") and _windup < 0.0
	if blocking or _windup >= 0.0:
		lock_target = _find_target(7.0, -1.0)
	if blocking:
		model.set_pose("block")
	elif model.pose == "block":
		model.set_pose("")
	_parry_t -= delta


	if Game.equipped == "" and tool_override == "":
		_fists(delta)
	elif Input.is_action_just_pressed("attack") and _attack_cd <= 0.0 and _windup < 0.0 and _stagger <= 0.0 and Game.stamina > 4.0:
		_windup = 0.0
		if _combo_t <= 0.0:
			_combo = 0
		_combo += 1

		match Game.equipped:
			"bicak": model.play_action("stab", 0.42)
			"sopa": model.play_action("swing", 0.62)
			_:
				var acts: = ["jab", "hook", "uppercut"]
				model.play_action(acts[(_combo - 1) % 3], 0.36 if _combo < 3 else 0.48)
		model.set_pose("")
		_windup_need = (0.18 if Game.equipped == "bicak" else (0.3 if Game.equipped == "sopa" else (0.16 if _combo < 3 else 0.24)))
	if _windup >= 0.0:
		_windup += delta
		if _windup >= _windup_need:
			_windup = -1.0
			_strike()

func _fists(delta: float) -> void :
	var ready: = _attack_cd <= 0.0 and _windup < 0.0 and _stagger <= 0.0 and Game.stamina > 4.0
	if Input.is_action_just_pressed("attack") and ready:
		_charge_t = 0.0
	if _charge_t >= 0.0:
		if not ready and _windup >= 0.0:
			_charge_t = -1.0
			return
		var before: = _charge_t
		_charge_t += delta
		if before < 0.18 and _charge_t >= 0.18 and Input.is_action_pressed("attack"):
			model.play_action("haymaker", 1.4)
		if _charge_t >= CHARGE_T and Input.is_action_pressed("attack"):
			_charge_t = -1.0
			_start_punch("haymaker")
		elif not Input.is_action_pressed("attack"):
			_charge_t = -1.0
			if _parry_t > 0.0:
				_start_punch("counter")
			elif crouching:
				_start_punch("body")
			else:
				_start_punch("chain")


func _start_punch(kind: String) -> void :
	_windup = 0.0
	model.set_pose("")
	match kind:
		"haymaker":
			_punch_kind = "haymaker"
			model.play_action("haymaker", 0.62, 0.3, false)
			_punch_mult = 2.2
			_punch_heavy = true
			_windup_need = 0.3
			_combo = 0
		"counter":
			_punch_kind = "counter"
			model.play_action("jab", 0.3, 0.0, false)
			_punch_mult = 1.8
			_punch_heavy = true
			_windup_need = 0.1
			_parry_t = 0.0
		"body":
			_punch_kind = "body"
			_combo = (_combo + 1) if _combo_t > 0.0 else 1
			model.play_action("body", 0.4, 0.0, _combo % 2 == 1)
			_punch_mult = 1.0
			_punch_heavy = false
			_windup_need = 0.16
		_:
			if _combo_t <= 0.0 or _combo >= PUNCH_CHAIN.size():
				_combo = 0
			var c: Array = PUNCH_CHAIN[_combo]
			_combo += 1
			_punch_kind = c[0]
			model.play_action(c[1], c[5], 0.0, c[2])
			_punch_mult = c[3]
			_punch_heavy = c[4]
			_windup_need = c[6]
	punches_thrown[_punch_kind] = int(punches_thrown.get(_punch_kind, 0)) + 1




func _set_aiming(v: bool) -> void :
	if aiming == v:
		return
	aiming = v
	if main:
		main.cam.aiming = v
	if not v and model.pose in ["aim", "aim2"]:
		model.set_pose("")

func _gun(delta: float) -> void :
	var id: String = Game.equipped
	var w: Dictionary = Game.ITEMS[id]
	var two_hand: bool = id in ["pompali", "tarama"]
	_set_aiming(Input.is_action_pressed("block") and vehicle == null)
	var cam_fwd: = Vector3.FORWARD.rotated(Vector3.UP, cam_yaw)
	if main:
		cam_fwd = - main.cam.camera.global_transform.basis.z
	var firing_pose: = aiming or _fire_cd > -0.6
	if firing_pose:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(cam_fwd.x, cam_fwd.z), minf(1.0, delta * 18.0))
		model.aim_pitch = asin(clampf(cam_fwd.y, -0.9, 0.9)) + 0.08
		if model.action() == "" or model.action().begins_with("recoil"):
			model.set_pose("aim2" if two_hand else "aim")
	elif model.pose in ["aim", "aim2"]:
		model.set_pose("")

	if _reload_t >= 0.0:
		_reload_t += delta
		if _reload_t >= _reload_dur:
			_reload_t = -1.0
			Game.reload_gun(id)
		return
	if Input.is_action_just_pressed("reload"):
		start_reload()
		return
	var want_fire: bool = Input.is_action_pressed("attack") if bool(w["otomatik"]) else Input.is_action_just_pressed("attack")
	if want_fire and _fire_cd <= 0.0 and _stagger <= 0.0:
		if Game.mag_of(id) <= 0:
			_fire_cd = 0.3
			Sfx.play("dry", -4.0)
			if Game.reserve(id) > 0:
				start_reload()
			elif main:
				main.hud.show_notify("Mermin bitti! Kör Bedri'den mermi al.")
			return
		fire(w)

func start_reload() -> void :
	var id: String = Game.equipped
	if not Game.is_gun(id) or _reload_t >= 0.0:
		return
	var w: Dictionary = Game.ITEMS[id]
	if Game.mag_of(id) >= int(w["sarjor"]) or Game.reserve(id) <= 0:
		return
	_reload_dur = float(w["dolum"])
	_reload_t = 0.0
	model.play_action("reload", _reload_dur)
	Sfx.play("reload", -4.0, 1.0 if id != "pompali" else 0.8)

func is_reloading() -> bool:
	return _reload_t >= 0.0


func aim_point(max_d: float) -> Dictionary:
	var cam: Camera3D = main.cam.camera
	var from: = cam.global_position
	var dir: = - cam.global_transform.basis.z

	var skip: = maxf(0.0, (global_position + Vector3(0, 1.4, 0) - from).dot(dir))
	from += dir * skip
	var q: = PhysicsRayQueryParameters3D.create(from, from + dir * max_d, 1 | (1 << 2) | (1 << 3))
	q.exclude = [get_rid()]
	var hit: = get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return {"pos": from + dir * max_d, "collider": null}
	return {"pos": hit["position"], "collider": hit["collider"]}

func fire(w: Dictionary) -> void :
	var id: String = Game.equipped
	Game.use_round(id)
	_fire_cd = float(w["atis"])
	var moving: = Vector2(velocity.x, velocity.z).length() > 1.0
	var spread_deg: float = float(w["dagilim"]) * (1.0 if aiming else 2.3) * (1.7 if moving else 1.0) * (0.75 if crouching else 1.0) + _bloom
	_bloom = minf(_bloom + float(w["geri"]) * 40.0, 6.0)
	var rng: float = float(w["menzil"])
	var ap: = aim_point(rng * 1.6)
	var target: Vector3 = ap["pos"]
	var muzzle: = model.muzzle_pos()
	var base_dir: = (target - muzzle).normalized()
	if base_dir.dot( - main.cam.camera.global_transform.basis.z) < 0.2:
		base_dir = - main.cam.camera.global_transform.basis.z
	var space: = get_world_3d().direct_space_state
	var pellets: = int(w["sacma"])
	var hits: = 0
	for k in pellets:
		var d: = _spread(base_dir, spread_deg)
		var q: = PhysicsRayQueryParameters3D.create(muzzle, muzzle + d * rng * 1.6, 1 | (1 << 2) | (1 << 3))
		q.exclude = [get_rid()]
		var hit: = space.intersect_ray(q)
		var end: Vector3 = muzzle + d * rng * 1.6
		if not hit.is_empty():
			end = hit["position"]
			if _bullet_hit(hit, d, w, muzzle.distance_to(end)):
				hits += 1
		if k < 3:
			main.fx.tracer(muzzle, end)
	if hits > 0:
		last_hit_marker = 0.18
	main.fx.muzzle(muzzle, id == "pompali" or id == "altipatlar")
	if id != "altipatlar":
		var side: = Vector3(cos(model.rotation.y), 0, - sin(model.rotation.y))
		main.fx.shell(muzzle - base_dir * 0.12, side, global_position.y)
	Sfx.play(str(w["ses"]), 0.0, randf_range(0.95, 1.05))
	model.play_action(str(w["tepme"]), 0.18 if w["tepme"] == "recoil" else 0.3)

	main.cam.kick(float(w["geri"]), randf_range(-0.4, 0.4) * float(w["geri"]))
	main.cam.shake(0.25 if pellets > 1 or id == "altipatlar" else 0.1)
	main.on_gunshot(global_position, self)
	if Game.mag_of(id) <= 0 and Game.reserve(id) > 0:
		get_tree().create_timer(0.25).timeout.connect(start_reload)

static func _spread(dir: Vector3, deg: float) -> Vector3:
	if deg <= 0.0:
		return dir
	var r: = deg_to_rad(deg) * sqrt(randf())
	var a: = randf() * TAU
	var right: = dir.cross(Vector3.UP).normalized()
	if right.length() < 0.1:
		right = Vector3.RIGHT
	var up: = right.cross(dir).normalized()
	return (dir + (right * cos(a) + up * sin(a)) * tan(r)).normalized()


func _bullet_hit(hit: Dictionary, d: Vector3, w: Dictionary, dist: float) -> bool:
	var col: Object = hit["collider"]
	var pos: Vector3 = hit["position"]
	var n: Node = col as Node
	while n != null and not (n is NPC) and not (n is Car):
		n = n.get_parent()
	if n is NPC:
		var npc: NPC = n
		var rel_h: = pos.y - npc.global_position.y
		var head: = rel_h > 1.5
		var leg: = rel_h < 0.75
		var falloff: = clampf(1.25 - dist / float(w["menzil"]), 0.35, 1.0)
		var dmg: float = float(w["hasar"]) * falloff * (2.4 if head else (0.7 if leg else 1.0))
		main.fx.blood(pos, d, 0.6 + (0.6 if head else 0.0), npc.global_position.y)
		main.fx.drip(npc, 15.0)
		if npc.has_method("take_bullet"):
			npc.take_bullet(self, dmg, d, head)
		else:
			npc.take_hit(self, dmg, true, true)
		if npc.state == NPC.S.DEAD:
			main.fx.pool(npc.global_position + Vector3(0, 0.01, 0), 1.2 + randf() * 0.5)
		return true
	main.fx.impact(pos, hit["normal"], n is Car)
	if n is Car and n.has_method("bullet_hit"):
		n.bullet_hit(pos, d)
	return false

func set_crouch(v: bool) -> void :
	crouching = v

func toggle_crouch() -> void :
	set_crouch( not crouching)

func _strike() -> void :
	var w: Dictionary = Game.weapon_stats()
	var fists: bool = Game.equipped == "" and tool_override == ""
	var heavy: = _combo >= 3
	var mult: = 1.6 if heavy else 1.0
	if fists:
		heavy = _punch_heavy
		mult = _punch_mult
	Game.use_stamina((16.0 if _punch_kind == "haymaker" else (12.0 if heavy else 6.0)) if fists else (7.0 if not heavy else 12.0))
	_attack_cd = float(w["bekleme"]) * ((1.7 if _punch_kind == "haymaker" else (1.4 if heavy else 0.75)) if fists else (1.6 if heavy else 1.0))
	_combo_t = 1.05
	if heavy and not fists:
		_combo = 0
	if fists and (_punch_kind in ["upper", "haymaker", "counter"]):
		_combo = 0
	var t: = _find_target(float(w["menzil"]), 0.45)
	if t == null or not t.has_method("take_hit"):
		Sfx.play("whoosh", -10.0, randf_range(0.9, 1.2))
		return

	if t is NPC and _is_unaware_behind(t):
		model.play_action("takedown", 0.9)
		_attack_cd = 0.9
		if Game.equipped == "bicak":
			Sfx.play_at("stab", t.global_position + Vector3(0, 1.2, 0), get_parent(), -6.0)
			if main:
				main.hud.show_notify("Sessiz infaz.")
				var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
				main.fx.blood(t.global_position + Vector3(0, 1.25, 0), fwd, 1.2, t.global_position.y)
			t.die(self)
			return
		elif Game.equipped == "" or Game.equipped == "sopa":
			if main:
				main.hud.show_notify("Sessizce bayılttın.")
			t.health = 0.0
			t.knock_out(self)
			return
	var dmg: float = float(w["hasar"]) * randf_range(0.85, 1.15) * mult * Game.power_mult()
	_impact_fx(t, Game.equipped, heavy)
	t.take_hit(self, dmg, heavy or Game.equipped == "sopa", bool(w["olumcul"]))
	if fists and t is NPC and is_instance_valid(t):
		if _punch_kind == "body":

			t._attack_cd = maxf(t._attack_cd, 1.1)
			t._windup = -1.0
		elif _punch_kind == "counter":
			t._attack_cd = maxf(t._attack_cd, 0.8)
			t._windup = -1.0
			if main:
				main.hud.show_notify("Karşı vuruş!")


func _impact_fx(t: Node3D, wid: String, heavy: bool) -> void :
	if main == null:
		return
	if t is NPC and t.is_blocking():
		main.cam.shake(0.15)
		return
	main.cam.shake(0.35 if heavy or wid == "sopa" else 0.2)
	if wid == "bicak":
		main.fx.drip(t, 12.0)
	main.make_noise(global_position, 14.0, self)


func _is_unaware_behind(t: NPC) -> bool:
	if t.state in [NPC.S.FIGHT, NPC.S.FLEE, NPC.S.CONFRONT, NPC.S.ALERT, NPC.S.DEAD, NPC.S.DOWN]:
		return false
	if t is GangMember and (t.alerted or t.detect > 0.6):
		return false
	var tf: = Vector3(sin(t.model.rotation.y), 0, cos(t.model.rotation.y))
	var to_me: = global_position - t.global_position
	to_me.y = 0
	return tf.dot(to_me.normalized()) < -0.25


func _find_target(rng: float, cone: float) -> Node3D:
	if main == null:
		return null
	var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
	var best: Node3D = null
	var bd: = rng
	for n in main.npcs:
		if not is_instance_valid(n) or not n.visible or n.state in [NPC.S.DOWN, NPC.S.HOME, NPC.S.DEAD] or n.is_crew:
			continue
		var to: Vector3 = n.global_position - global_position
		if absf(to.y) > 1.7 or not main.has_los(global_position + Vector3(0, 1.2, 0), n.global_position + Vector3(0, 1.2, 0)):
			continue
		to.y = 0
		var d: = to.length()
		if d > bd:
			continue
		if cone > -1.0 and d > 0.3 and fwd.dot(to.normalized()) < cone:
			continue

		if cone <= -1.0 and n.state != NPC.S.FIGHT and n.state != NPC.S.CONFRONT and n.role != "polis" and not (n is GangMember and n.alerted):
			continue
		bd = d
		best = n
	return best

func take_hit(attacker: Node3D, dmg: float, heavy: bool, lethal: bool = false) -> void :
	if _dodge_t > 0.08 and not lethal:
		return
	if down:
		return
	if Game.has_meta("trailer_god"):

		var fr: = attacker.global_position - global_position
		fr.y = 0
		model.play_hit(fr.normalized() if fr.length() > 0.01 else Vector3.FORWARD, heavy)
		return

	if attacker is GangMember:
		dmg *= GANG_DMG_MULT


	if blocking and attacker != null:
		var to_a: = attacker.global_position - global_position
		to_a.y = 0
		var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
		var melee: = to_a.length() < 3.2
		if melee and (to_a.length() < 0.05 or fwd.dot(to_a.normalized()) > -0.1):
			if Game.stamina >= 5.0:
				Game.use_stamina(5.0)
				Game.stamina_changed.emit(Game.stamina)
				blocks_made += 1
				var wpn: String = str(attacker.get("weapon")) if attacker.get("weapon") != null else ""
				Sfx.play("impact" if wpn in ["bicak", "sopa"] else "punch", -4.0, randf_range(1.4, 1.7))
				if main and main.fx:
					main.fx.impact(global_position + Vector3(0, 1.35, 0) + to_a.normalized() * 0.35, - to_a.normalized(), wpn in ["bicak", "sopa"])
				model.play_hit(to_a.normalized(), false)
				model.set_pose("block")
				velocity += - to_a.normalized() * 0.8
				if attacker.has_method("blocked_by_target"):
					attacker.blocked_by_target()
				_parry_t = 0.45
				return
			if main:
				main.hud.show_notify("Savunma kırıldı! (dayanıklılık bitti)")
			dmg *= 0.5
	if blocking:
		dmg *= 0.25
		Game.use_stamina(6.0)
	Game.health = maxf(0.0, Game.health - dmg)
	last_lethal = lethal and dmg > 6.0
	Game.stamina_changed.emit(Game.stamina)
	_no_dmg_t = 0.0
	_stagger = 0.3 if not heavy else 0.6
	_windup = -1.0
	if crouching:
		set_crouch(false)
	if not blocking:
		var from: = attacker.global_position - global_position
		from.y = 0
		model.set_pose("")
		model.play_hit(from.normalized() if from.length() > 0.01 else Vector3.FORWARD, heavy)
		if main and main.fx and lethal and dmg > 8.0:
			main.fx.blood(global_position + Vector3(0, 1.2, 0), - from.normalized(), clampf(dmg / 30.0, 0.3, 1.0), global_position.y)
	velocity += (global_position - attacker.global_position).normalized() * (3.0 if heavy else 1.5)
	Sfx.play("stab" if lethal and dmg > 13.0 else "punch", -1.0, randf_range(0.8, 1.0))
	if main:
		main.on_player_hit(attacker)
		if main.hud.has_method("flash_damage"):
			main.hud.flash_damage()
	if Game.health <= 0.0 and main:
		main.player_knocked_out(attacker)


var tool_override: = ""
func _process(_delta: float) -> void :
	if model:
		model.set_weapon(tool_override if tool_override != "" and vehicle == null else (Game.equipped if vehicle == null else ""))
