class_name GangMember
extends NPC





var post: = Vector3.ZERO
var post_yaw: = 0.0
var zone: = ""
var detect: = 0.0
var alerted: = false
var last_known: = Vector3.INF
var is_boss: = false
var is_lookout: = false
var always_hostile: = false
var is_gate: = false
var is_courier: = false
var _gate_talk_cd: = 0.0
var _courier_fast: = false
var territory: Node
var icon: Label3D
var _lost_t: = 0.0
var _patrol_t: = 0.0
var _patrol_target: = Vector3.ZERO
var _taunt_cd: = 8.0
var boss_id: = ""
var gun: = ""
var _gun_aim: = -1.0
var _gun_cd: = 1.0
var _search_pts: Array = []
var _srch_repath: = 0.0
var _srch_goal: = Vector3.INF
var gang: = "cakal"

func _ready() -> void :
	super._ready()
	faction = gang
	group = "kartallar" if gang == "kartal" else "cakallar"
	icon = Label3D.new()
	icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	icon.font_size = 64
	icon.pixel_size = 0.008
	icon.outline_size = 12
	icon.position = Vector3(0, 2.25, 0)
	icon.modulate = Color(1, 0.85, 0.2, 0)
	icon.no_depth_test = true
	add_child(icon)
	_patrol_target = post


## v0.24.3: Görev dışında sokakta dolaşan çete adamlarına saldırılamaz; onlar da saldırmaz.
## Görev hedefleri: hikâye/ekip adamları (always_hostile), yöneticiler, ulak, gözcü, görev dalgaları,
## aktif bölge savaşı ve hikâyede o çeteyle savaşın sürdüğü aşamalar.
# v0.27.4: çete üyelerinin günlük programı yok — uyku/zaman atlamasında "eve gidip" görünmez olmasınlar
# (görevde hedefin kaybolması ve "adamları temizle" görevinin takılması buradan geliyordu)
func place_now() -> void :
	if state == S.HOME:
		set_state(S.AT_PLACE)

func update_routine(force: bool = false) -> void :
	if state == S.HOME:
		set_state(S.AT_PLACE)

func mission_target() -> bool:
	if always_hostile or is_boss or is_courier or is_lookout or boss_id != "" or has_meta("squad"):
		return true
	if territory and territory.war_zone != "" and territory.war_zone == zone:
		return true
	if main == null or main.get("missions") == null:
		return true
	var st: int = main.missions.stage()
	if gang == "kartal":
		return bool(Game.flags.get("kartal_savas", false))
	if gang == "cakal":
		return bool(Game.flags.get("savas", false)) and st < 15
	return false

var _peace_note_t: = 0.0

func _peace_notice() -> void:
	var now: = Time.get_ticks_msec() / 1000.0
	if now - _peace_note_t < 4.0:
		return
	_peace_note_t = now
	if main and main.hud:
		main.hud.show_notify("Görev dışında %s adamlarına saldıramazsın." % ("Kartal" if gang == "kartal" else "Çakal"))

func hostile_now() -> bool:
	if is_courier:
		return false
	if not mission_target():
		return false
	if zone == "Yokuşbaşı":

		if territory and territory.district_hostile():
			return true
		if always_hostile:
			return true
		if is_gate:
			return false
		return Game.zone_at(player.global_position) == "Yokuşbaşı" and not territory.player_permitted()
	if zone == "Çarşı" and Game.flags.get("carsi_bekle", false) and not always_hostile:
		return false
	if gang == "kartal":
		if always_hostile or Game.flags.get("kartal_savas", false) or Game.flags.get("kartal_dusman", false):
			return true
	elif always_hostile or Game.flags.get("savas", false) or Game.flags.get("cakal_dusman", false):
		return true
	if Game.equipped != "" and Game.zone_at(player.global_position) == zone:
		return true
	return main != null and main.crew_size() > 0 and Game.zone_at(player.global_position) == zone

func _set_icon() -> void :

	if interact:
		interact.enabled = state != S.DEAD and state != S.DOWN and not alerted and not hostile_now()
	if state == S.DEAD or state == S.DOWN:
		icon.modulate.a = 0.0
	elif alerted:
		icon.text = "!"
		icon.modulate = Color(1, 0.2, 0.15, 1)
	elif detect > 0.2:
		icon.text = "?"
		icon.modulate = Color(1, 0.85, 0.2, clampf(detect + 0.3, 0, 1))
	else:
		icon.modulate.a = 0.0

func can_see(target: Node3D, rng: float) -> bool:
	var to: = target.global_position - global_position
	to.y = 0
	var d: = to.length()
	if d > rng:
		return false
	var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))

	var close_sense: bool = d < 2.5 and not (target == main.player and main.player.crouching)
	var dot: = fwd.dot(to.normalized())

	if not close_sense and dot < 0.3 and not (dot > -0.3 and d < 10.0):
		return false
	return main.has_los(global_position + Vector3(0, 1.6, 0), target.global_position + Vector3(0, 1.0 if not main.player.crouching else 0.6, 0))

func _sense() -> void :
	if MissionCutscene.running():
		detect = 0.0
		return
	_set_icon()
	if state in [S.DOWN, S.DEAD, S.DIALOG] or player == null or main == null:
		return
	if player.vehicle != null or player.global_position.x > 200.0:
		detect = maxf(0.0, detect - 0.3)
		return
	var interval: float = [0.25, 1.0, 3.0][lod]
	var crouch: bool = main.player.crouching
	var rng: = 27.0 if not alerted_recently() else 34.0
	if crouch:
		rng *= 0.5
	if Game.is_night():
		rng *= 0.75
	if Game.is_gun(Game.equipped) and main.player.aiming:
		rng *= 1.15
	var d: = global_position.distance_to(player.global_position)
	if not hostile_now():
		if is_courier:
			return
		if is_gate:
			_gate_talk_cd -= interval
			if d < 11.0 and can_see(player, 14.0):
				model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
				if _gate_talk_cd <= 0.0 and territory:
					_gate_talk_cd = 7.0
					say(territory.gate_line(), 3.0)
			return

		if d < 6.0 and can_see(player, 8.0):
			model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
			_taunt_cd -= interval
			if _taunt_cd <= 0.0:
				_taunt_cd = randf_range(15.0, 30.0)
				say(DialogueDB.line("cakal_laf", self), 2.5)
		return
	if state == S.FIGHT or state == S.FLEE:
		if can_see(player, 30.0):
			last_known = player.global_position
			_lost_t = 0.0
		return
	if can_see(player, rng):
		var rate: = (1.0 - d / rng) * 3.0 + 0.45
		if crouch:
			rate *= 0.45
		var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
		if fwd.dot((player.global_position - global_position).normalized()) < 0.3:
			rate *= 0.5
		elif detect > 0.25:
			model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
		detect += rate * interval
		last_known = player.global_position
	elif d < 7.0 and not crouch and player.velocity.length() > 4.5:
		detect += 0.6 * interval
		last_known = player.global_position
	else:
		detect = maxf(0.0, detect - 0.25 * interval)
	if detect >= 1.0 and ( not alerted or state not in [S.FIGHT, S.ALERT]):
		become_alert(player)



func _resume() -> void :
	if state == S.DEAD:
		return
	model.set_pose("")
	_fight_target = null
	if territory:
		territory.release_token(self)
	if hostile_now() and player != null and (always_hostile or (territory and territory.war_zone == zone)):
		alerted = true
		last_known = player.global_position
		_search_pts.clear()
		set_state(S.ALERT)
		return
	alerted = false
	detect = 0.35
	model.look_at_point(null)
	set_state(S.AT_PLACE)
	_patrol_t = 0.0

var _alert_mem: = -100.0
var _last_stand: = false
var disband: = false
func alerted_recently() -> bool:
	return Time.get_ticks_msec() / 1000.0 - _alert_mem < 90.0


func hear(pos: Vector3, source: Node3D, loud: float, kind: String = "ses") -> void :
	if state in [S.DOWN, S.DEAD, S.DIALOG] or is_courier or source == self:
		return
	if source is GangMember:
		if loud > 0.6 and source.alerted and not alerted and source.last_known != Vector3.INF:
			last_known = source.last_known
			set_state(S.ALERT)
		return
	var by_us: bool = source == player or (source is NPC and source.is_crew)
	var gunshot: = kind == "silah"
	if not mission_target():
		return
	if gunshot and by_us and global_position.distance_to(pos) < 35.0:
		Game.flags[gang + "_dusman"] = true
		if zone == "Çarşı" and main != null and Game.flags.get("carsi_bekle", false):
			main.missions.carsi_provoked()
	if not hostile_now():
		return
	if state == S.FIGHT:
		return
	detect += loud * (1.4 if gunshot else (0.45 if kind == "adim" else 0.9))
	last_known = pos
	model.look_at_point(pos + Vector3(0, 1.4, 0))
	if detect >= 1.0 and not alerted:
		if can_see(player, 30.0):
			become_alert(player)
		else:
			alerted = true
			say(["Bir ses geldi!", "Orada biri var!", "Kim var lan orada?"].pick_random(), 1.8)
			_search_pts.clear()
			set_state(S.ALERT)
			if territory:
				territory.alert(global_position, player, 18.0, self)

func become_alert(target: Node3D) -> void :
	_alert_mem = Time.get_ticks_msec() / 1000.0
	alerted = true
	detect = 1.0
	last_known = target.global_position
	say(DialogueDB.line("cakal_alarm", self), 2.2)
	Sfx.play_at("alarm_shout", global_position, get_parent(), -6.0, randf_range(0.9, 1.1))
	if territory:
		territory.alert(global_position, target, 28.0, self)
		if zone == "Yokuşbaşı":
			territory.raise_district_alarm("Bir Çakal seni gördü! Yokuşbaşı ayaklandı.")
	start_fight(target)
	_set_icon()

func start_fight(target: Node3D) -> void :
	_fight_target = target
	alerted = true
	set_state(S.FIGHT)
	model.set_pose("guard")
	_attack_cd = randf_range(0.4, 1.0)

var cine_look: = Vector3.INF
func _brain(delta: float) -> Vector3:
	if MissionCutscene.running() and state not in [S.DOWN, S.DEAD]:
		if cine_look != Vector3.INF:
			var dv: = cine_look - global_position
			model.rotation.y = lerp_angle(model.rotation.y, atan2(dv.x, dv.z), minf(1.0, delta * 8.0))
			model.look_at_point(cine_look + Vector3(0, 1.6, 0))
		return Vector3.ZERO
	if is_courier and state not in [S.DOWN, S.DEAD, S.DIALOG]:
		return _courier_walk(delta)
	if state in [S.FIGHT, S.ALERT] and not mission_target():
		# görev dışı: kavgayı bırakıp yerine döner
		alerted = false
		detect = 0.0
		_fight_target = null
		if territory:
			territory.release_token(self)
		set_state(S.ROUTINE)
		_set_icon()
		return Vector3.ZERO
	match state:
		S.FIGHT:
			return _gang_fight(delta)
		S.ALERT:
			return _search(delta)
		S.FLEE, S.SURRENDER:
			if disband:

				var away: = global_position - (player.global_position if player else _flee_from)
				away.y = 0
				if away.length() > 40.0 or state_t > 14.0:
					if territory:
						territory.members.erase(self)
					if main:
						main.remove_npc(self)
					return Vector3.ZERO
				return _avoid(away.normalized() * 5.5)

			if _fight_target != null and is_instance_valid(_fight_target):
				start_fight(_fight_target)
			elif player:
				start_fight(player)
			return Vector3.ZERO
		S.DOWN, S.DEAD, S.DIALOG:
			return super._brain(delta)
	return _guard_post(delta)


func _guard_post(delta: float) -> Vector3:
	_patrol_t -= delta
	if _patrol_t <= 0.0:
		_patrol_t = randf_range(5.0, 12.0)
		var rr: = 1.5 if zone == "Çarşı" else 4.0
		_patrol_target = keep_off_road(post + Vector3(randf_range( - rr, rr), 0, randf_range( - rr, rr)), post) if not is_lookout and not is_boss and not is_gate else post
		if _patrol_target != post:
			_patrol_target = _clear_spot(_patrol_target)
	var to: = _patrol_target - global_position
	to.y = 0
	if to.length() > 0.6:
		return to.normalized() * 1.1
	if is_lookout or is_boss or is_gate:
		model.rotation.y = lerp_angle(model.rotation.y, post_yaw + sin(state_t * 0.3) * 0.6, minf(1.0, delta * 2.0))
	return Vector3.ZERO




func _clear_spot(p: Vector3) -> Vector3:
	if not is_inside_tree():
		return post
	var sp: = get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(post + Vector3(0, 1.0, 0), p + Vector3(0, 1.0, 0), 1)
	q.exclude = [get_rid()]
	var hit: = sp.intersect_ray(q)
	if not hit.is_empty():
		var hp: Vector3 = hit["position"]
		var back: = post + (Vector3(hp.x, 0, hp.z) - Vector3(post.x, 0, post.z)) * 0.7
		if Vector3(back.x, 0, back.z).distance_to(Vector3(post.x, 0, post.z)) < 0.6:
			return post
		p = Vector3(back.x, post.y, back.z)
	var cap: = CylinderShape3D.new()
	cap.radius = 0.35
	cap.height = 1.4
	var sq: = PhysicsShapeQueryParameters3D.new()
	sq.shape = cap
	sq.transform = Transform3D(Basis(), p + Vector3(0, 0.95, 0))
	sq.collision_mask = 1
	sq.exclude = [get_rid()]
	if not sp.intersect_shape(sq, 1).is_empty():
		return post
	return p


static func keep_off_road(p: Vector3, post_p: Vector3) -> Vector3:
	for rz in WorldBuilder.Z_ROADS:
		var hw: float = WorldBuilder.road_hw(rz) + 0.6
		if absf(p.z - rz) < hw and absf(post_p.z - rz) >= hw - 0.6:
			p.z = rz + signf(post_p.z - rz) * hw
	for rx in WorldBuilder.X_ROADS:
		var hw2: float = WorldBuilder.SIDE_HALF + 0.6
		if absf(p.x - rx) < hw2 and absf(post_p.x - rx) >= hw2 - 0.6:
			p.x = rx + signf(post_p.x - rx) * hw2
	return p


func _courier_walk(delta: float) -> Vector3:
	if _path.is_empty() or _path_i >= _path.size():
		if main:
			_path = main.pednav.path(global_position, main.world.points["gate"])
			_path_i = 0
	if main and global_position.distance_to(main.world.points["gate"]) < 2.5:
		if territory:
			territory.courier_escaped(self)
		return Vector3.ZERO
	return _avoid(_follow(delta, 5.2 if _courier_fast else 1.5))



func _search(delta: float) -> Vector3:
	if last_known == Vector3.INF or state_t > 24.0:
		alerted = false
		detect = 0.35
		_search_pts.clear()
		set_state(S.AT_PLACE)
		_patrol_t = 0.0
		return Vector3.ZERO
	if can_see(player, 24.0) and player.vehicle == null:
		become_alert(player)
		return Vector3.ZERO
	var to: = last_known - global_position
	to.y = 0

	if to.length() > 6.0 and main != null and main.pednav != null:
		_srch_repath -= get_physics_process_delta_time()
		if _srch_repath <= 0.0 or _srch_goal.distance_to(last_known) > 4.0 or _path.is_empty():
			_srch_repath = 3.0
			_srch_goal = last_known
			_path = main.pednav.path(global_position, last_known)
			_path_i = 0

			if _path.size() > 1 and global_position.distance_to(_path[1]) < _path[0].distance_to(_path[1]):
				_path_i = 1
		if not _path.is_empty() and _path_i < _path.size():
			return _follow(delta, 3.6)
	if to.length() < 1.5:
		if _search_pts.is_empty():
			var esc: = Vector3(player.velocity.x, 0, player.velocity.z).normalized() if player else Vector3.ZERO
			for k in 3:
				var a: = randf() * TAU
				_search_pts.append(last_known + esc * randf_range(4.0, 9.0) + Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 6.0))
			if fmod(state_t, 5.0) < 0.5:
				say(["Buralarda bir yerde...", "Saklanma, bulacağız!", "Şu köşeye bak!"].pick_random(), 1.8)
		last_known = _search_pts.pop_front()
		model.rotation.y += delta * 3.0
		return Vector3.ZERO
	return _avoid(to.normalized() * 3.4)

var _retarget_t: = 0.0

func _pick_target(cur: Node3D) -> Node3D:
	if main == null or player == null or territory == null:
		return cur
	var cands: Array = []
	if player.vehicle == null and not player.is_down() and global_position.distance_to(player.global_position) < 30.0:
		cands.append(player)
	for n in main.crew_members():
		if is_instance_valid(n) and n.is_alive() and n.state != S.DOWN and n.global_position.distance_to(global_position) < 22.0:
			cands.append(n)
	if cands.size() <= 1:
		return cands[0] if cands.size() == 1 else cur
	var best: Node3D = cur
	var best_sc: = INF
	for c in cands:
		var cnt: = 0
		for g in territory.members:
			if is_instance_valid(g) and g != self and g.state == S.FIGHT and g._fight_target == c:
				cnt += 1
		var sc: float = float(cnt) + global_position.distance_to(c.global_position) * 0.06
		if c == cur:
			sc -= 0.6
		if sc < best_sc:
			best_sc = sc
			best = c
	return best


func _gang_fight(delta: float) -> Vector3:
	var t: = _fight_target
	if t == null or not is_instance_valid(t) or (t is NPC and t.is_neutralized()) or (t == player and (player.vehicle != null or player.is_down())):
		if territory:
			territory.release_token(self)

		var other: Node3D = territory.nearest_threat(self) if territory else null
		if other:
			start_fight(other)
		else:
			set_state(S.ALERT)
		return Vector3.ZERO


	_retarget_t -= delta
	if _retarget_t <= 0.0:
		_retarget_t = randf_range(1.6, 2.6)
		var nt: = _pick_target(t)
		if nt != null and nt != t:
			if territory:
				territory.release_token(self)
			_fight_target = nt
			t = nt
	if t == player and not can_see(player, 30.0):
		_lost_t += delta
		if _lost_t > 6.0:
			territory.release_token(self)
			set_state(S.ALERT)
			return Vector3.ZERO
	else:
		_lost_t = 0.0
		last_known = t.global_position

	if health < 30.0 and not _last_stand:
		_last_stand = true
		say(["Daha bitmedi lan!", "Ölürüm de kaçmam!", "Gel! Gel bakalım!", "Bu kan yerde kalmaz!"].pick_random(), 2.0)
		_attack_cd = minf(_attack_cd, 0.25)

	if gun != "" and t == player and player.vehicle == null:
		var gd: = global_position.distance_to(t.global_position)
		_gun_cd -= delta
		if gd > 3.5 and gd < 26.0 and can_see(player, 30.0):
			_face(t.global_position, delta * 3.0)
			model.look_at_point(t.global_position + Vector3(0, 1.5, 0))
			model.set_weapon(gun)
			if _gun_aim < 0.0 and _gun_cd <= 0.0:
				_gun_aim = 0.0
			if _gun_aim >= 0.0:
				_gun_aim += delta
				model.set_pose("aim")
				if _gun_aim > 0.7:
					_gun_aim = -1.0
					_gun_cd = randf_range(1.1, 2.0)
					var gw: Dictionary = Game.ITEMS[gun]
					npc_fire(player, gun, 0.72, float(gw["hasar"]) * 0.45)
				return Vector3.ZERO

			return t.global_position.direction_to(global_position).rotated(Vector3.UP, PI * 0.5) * 1.2 * sin(state_t)
		_gun_aim = -1.0
	var has_token: bool = territory.request_token(t, self) if territory else true
	if has_token:
		return _fight(delta)

	var slot: float = territory.slot_angle(self, t) if territory else 0.0
	var ring: = t.global_position + Vector3(sin(slot), 0, cos(slot)) * 3.0
	var to: = ring - global_position
	to.y = 0
	_face(t.global_position, delta * 2.0)
	model.look_at_point(t.global_position + Vector3(0, 1.6, 0))
	if model.pose == "" or model.pose == "talk":
		model.set_pose("guard")
	if to.length() > 0.6:
		return to.normalized() * (4.5 if to.length() > 4.0 else 2.5)
	return Vector3.ZERO

func take_hit(attacker: Node3D, dmg: float, heavy: bool, lethal: bool = false) -> void :
	if state in [S.DEAD, S.DOWN]:
		return
	if is_courier:
		health -= dmg
		Sfx.play_at("punch", global_position + Vector3(0, 1.3, 0), get_parent(), -2.0)
		_hit_fx(attacker, dmg, heavy, lethal)
		if health <= 0.0:
			health = 0.0
			if lethal:
				die(attacker)
			else:
				knock_out(attacker)
		elif not _courier_fast:
			_courier_fast = true
			say("İmdat! Çakallar, kapıyı açın!", 2.0)
		return
	if (attacker == player or (attacker is NPC and attacker.is_crew)) and not mission_target():
		if attacker == player:
			_peace_notice()
		return
	if attacker == player:
		Game.flags[gang + "_dusman"] = true
	if zone == "Çarşı" and main != null and Game.flags.get("carsi_bekle", false) and (attacker == player or (attacker is NPC and attacker.is_crew)):
		main.missions.carsi_provoked()
	var was_aware: = alerted
	if is_blocking():
		dmg *= 0.3
	health -= dmg
	Sfx.play_at("stab" if lethal and dmg > 25 else "punch", global_position + Vector3(0, 1.3, 0), get_parent(), -2.0, randf_range(0.85, 1.15))
	_hit_fx(attacker, dmg, heavy, lethal)
	_knock = ((global_position - attacker.global_position) * Vector3(1, 0, 1)).normalized() * (4.0 if heavy else 2.0)
	_windup = -1.0
	if health <= 0.0:
		health = 0.0
		if lethal:
			die(attacker)
		else:
			knock_out(attacker)
		return
	detect = 1.0
	if not was_aware:
		become_alert(attacker)
	elif state != S.FIGHT:
		start_fight(attacker)

func knock_out(attacker: Node3D) -> void :
	if territory:
		territory.release_token(self)
	set_state(S.DOWN)
	model.set_pose("")
	model.set_knocked(true)
	collision_layer = 0
	alerted = false
	_set_icon()
	if territory:
		territory.on_member_down(self, attacker)

func die(killer: Node3D) -> void :
	if boss_id != "":

		health = 0.0
		if main and main.fx:
			main.fx.pool(global_position, 1.0)
		knock_out(killer)
		return
	if territory:
		territory.release_token(self)
	alerted = false
	super.die(killer)
	_set_icon()
	if territory:
		territory.on_member_down(self, killer)

func witness(e: Dictionary) -> void :
	if state in [S.DOWN, S.DEAD] or e.get("actor") == self:
		return
	if not mission_target():
		return
	var d: = global_position.distance_to(e["pos"])
	var victim = e.get("victim")
	var quiet: bool = e.get("quiet", false)
	if quiet and d > 8.0:
		return
	var same_gang: bool = victim is GangMember and victim.gang == gang
	if d < 22.0 and (same_gang or e["type"] in ["cinayet", "kavga", "nakavt"]):
		if hostile_now() or same_gang:
			Game.flags[gang + "_dusman"] = true
			if not alerted:
				become_alert(e["actor"] if e["actor"] != null else player)
