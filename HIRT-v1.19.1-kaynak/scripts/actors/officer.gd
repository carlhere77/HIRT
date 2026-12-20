class_name Officer
extends NPC






enum O{SEARCH, CHASE, ARREST, RETURN, TRAFFIC}
var kind: = "devriye"
var post: = Vector3.ZERO
var post_yaw: = 0.0
var _melee_cd: = 0.8
var omode: int = O.SEARCH
var search_center: = Vector3.ZERO
var search_time: = 25.0
var _search_target: = Vector3.ZERO
var _arrest_t: = 0.0
var police_sys: Node
var car: Node3D
var _aim_t: = -1.0
var _shot_cd: = 0.4
var _flank: = 0.0
var shots: = 0

func _ready() -> void :
	super._ready()
	role = "polis"
	group = "polis"
	traits = {"cesaret": 0.85, "saldirganlik": 0.35, "sabir": 0.6, "sosyal": 0.7}
	health = 140.0
	_speed = 1.8
	match kind:
		"cevik": health = 230.0
		"sivil": health = 125.0
	_flank = randf_range(-1.0, 1.0)

func begin_search(center: Vector3, dur: float) -> void :
	search_center = center
	search_time = dur
	omode = O.SEARCH
	state_t = 0.0
	_pick_search_point()

func _pick_search_point() -> void :
	_search_target = search_center + Vector3(randf_range(-12, 12), 0, randf_range(-12, 12))
	_path = main.pednav.path(global_position, _search_target) if main else PackedVector3Array()
	_path_i = 0

func sight_range() -> float:
	return 38.0 if kind == "sivil" else 30.0

func chase_speed() -> float:
	match kind:
		"sivil": return 6.9
		"cevik": return 5.3
	return 6.4

func _sense() -> void :
	if state == S.DOWN or state == S.DEAD or player == null or police_sys == null:
		return
	if omode == O.TRAFFIC:
		if Game.wanted == 0 or not police_sys.unit_sees_player(self, 26.0):
			return
	if police_sys.unit_sees_player(self, sight_range()):
		police_sys.on_unit_spotted(self)
		if omode != O.CHASE and omode != O.ARREST:
			omode = O.CHASE
			say(DialogueDB.line("polis_dur", self), 2.0)

func take_hit(attacker: Node3D, dmg: float, heavy: bool, lethal: bool = false) -> void :
	if state == S.DEAD:
		return
	if (attacker == player or (attacker is NPC and attacker.is_crew)) and police_sys:
		police_sys.on_officer_assaulted(self)
	if kind == "cevik" and attacker != null:

		var to_a: = (attacker.global_position - global_position).normalized()
		if to_a.dot(Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))) > 0.3:
			dmg *= 0.35
			Sfx.play_at("punch", global_position + Vector3(0, 1.2, 0), get_parent(), -6.0, 0.6)
	if omode == O.TRAFFIC:
		omode = O.CHASE
	super.take_hit(attacker, dmg, heavy, lethal)
	if state == S.DEAD or state == S.DOWN:
		return
	if state == S.FLEE or state == S.SURRENDER:
		set_state(S.ROUTINE)
	if state != S.DOWN:
		set_state(S.ROUTINE)
		omode = O.CHASE

func _brain(delta: float) -> Vector3:
	if state == S.DOWN or state == S.DEAD:
		return super._brain(delta)
	_shot_cd -= delta
	_melee_cd -= delta
	if kind == "cevik":
		model.set_weapon("cop")
	else:
		model.set_weapon("tabanca" if Game.wanted >= 2 and omode != O.TRAFFIC else "")
	match omode:
		O.TRAFFIC:

			var tp: = post - global_position
			tp.y = 0
			if tp.length() > 0.8:
				return tp.normalized() * 1.6
			model.rotation.y = lerp_angle(model.rotation.y, post_yaw, minf(1.0, delta * 3.0))
			if model.pose == "" and fmod(state_t, 9.0) < delta:
				model.set_pose("point", 1.2)
			return Vector3.ZERO
		O.SEARCH:
			model.set_pose("")
			if state_t > search_time:
				omode = O.RETURN
				return Vector3.ZERO
			var v: = _follow(delta, 2.2)
			if v == Vector3.ZERO:
				if fmod(state_t, 6.0) < delta:
					say(DialogueDB.line("polis_ara", self), 2.0)
				_pick_search_point()
			return v
		O.CHASE:
			if player == null:
				omode = O.RETURN
				return Vector3.ZERO
			if Game.wanted == 0 and not police_sys.player_matches_suspect():
				omode = O.RETURN
				return Vector3.ZERO
			var target: Vector3 = police_sys.last_seen
			var sees: bool = police_sys.unit_sees_player(self, sight_range())
			if sees:
				target = player.global_position

				if kind == "cevik" and player.vehicle == null and not player.is_down():
					var md: = global_position.distance_to(player.global_position)
					if md < 1.9:
						_face(player.global_position, delta * 3.0)
						if _melee_cd <= 0.0:
							_melee_cd = randf_range(1.0, 1.5)
							model.set_pose("swing", 0.35)
							if randf() < 0.7:
								player.take_hit(self, randf_range(11.0, 16.0), true, false)
						return Vector3.ZERO

				var pd: = global_position.distance_to(player.global_position)
				if kind != "cevik" and Game.wanted >= 2 and player.vehicle == null and pd > 3.0 and pd < 24.0 and not player.is_down():
					if _aim_t < 0.0 and _shot_cd <= 0.0:
						_aim_t = 0.0
						if randf() < 0.4:
							say(["Dur! Ateş ederim!", "Yere yat!", "Kıpırdama!"].pick_random(), 1.5)
					if _aim_t >= 0.0:
						_aim_t += delta
						_face(player.global_position, delta * 3.0)
						model.set_pose("aim")
						if _aim_t > 0.85:
							_shoot(pd)
						return Vector3.ZERO
				else:
					_aim_t = -1.0

				var side: = (player.global_position - global_position).cross(Vector3.UP).normalized()
				if pd > 5.0:
					target += side * _flank * 3.0
			var to: = target - global_position
			to.y = 0
			if kind != "cevik" and player.vehicle == null and global_position.distance_to(player.global_position) < 1.5:
				omode = O.ARREST
				_arrest_t = 0.0
				return Vector3.ZERO
			if to.length() < 1.0:

				begin_search(police_sys.predicted_point() + Vector3(_flank * 6.0, 0, - _flank * 4.0), 20.0)
				return Vector3.ZERO
			return to.normalized() * chase_speed()
		O.ARREST:
			_face(player.global_position, delta)
			model.set_pose("point")
			var d: = global_position.distance_to(player.global_position)
			if d > 2.2 or player.vehicle != null:
				omode = O.CHASE
				model.set_pose("")
				return Vector3.ZERO
			_arrest_t += delta
			police_sys.arrest_progress(self, _arrest_t / 1.6)
			if _arrest_t > 1.6:
				police_sys.arrest_player(self)
				omode = O.RETURN
			return Vector3.ZERO
		O.RETURN:
			model.set_pose("")
			if car == null or not is_instance_valid(car):
				queue_free_safe()
				return Vector3.ZERO
			var to2: = car.global_position - global_position
			to2.y = 0
			if to2.length() < 2.5:
				queue_free_safe()
				return Vector3.ZERO
			return to2.normalized() * 2.6
	return Vector3.ZERO

func queue_free_safe() -> void :
	if police_sys:
		police_sys.officer_gone(self)
	queue_free()

func witness(_e: Dictionary) -> void :
	pass



func _shoot(_dist: float) -> void :
	_aim_t = -1.0
	shots += 1
	_shot_cd = randf_range(1.0, 1.7) if Game.wanted >= 3 else randf_range(1.8, 2.8)
	var acc: = 0.8 + 0.04 * Game.wanted + (0.08 if kind == "sivil" else 0.0)
	npc_fire(player, "tabanca", acc, 14.0 + Game.wanted * 1.5)


func hear(pos: Vector3, source: Node3D, loud: float, kind: String = "ses") -> void :
	if state in [S.DOWN, S.DEAD] or omode in [O.CHASE, O.ARREST] or police_sys == null:
		return
	if source != null and source is Officer:
		return
	if police_sys.mission_shield() and Game.wanted == 0:
		return
	if kind != "silah" and (Game.wanted == 0 or loud < 0.3):
		return
	if omode == O.TRAFFIC and loud < 0.5:
		return
	if police_sys.unit_sees_player(self, sight_range()) and (Game.wanted > 0 or source == player):
		omode = O.CHASE
		return
	say(["Silah sesi! Merkez, takviye istiyorum!", "Bu ses nereden geldi?", "Dikkat! Olay yerine gidiyorum."].pick_random(), 2.0)
	begin_search(pos, 25.0)
