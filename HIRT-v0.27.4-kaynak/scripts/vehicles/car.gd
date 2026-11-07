class_name Car
extends CharacterBody3D


enum Mode{PARKED, PLAYER, POLICE, TRAFFIC}

const MAX_SPEED: = 24.0
const MAX_REVERSE: = 7.0
const ACCEL: = 9.0
const BRAKE: = 22.0
const STEER_RATE: = 2.1

var mode: int = Mode.PARKED
var kind: String = "civil"
var body_color: = Color(0.7, 0.1, 0.1)
var display_name: = "Sedan"
var model_id: = "anka"
var car_class: = "sedan"
var vmax: = 30.0
var accel: = 9.0
var brake_force: = 22.0
var steer_rate: = 2.1
var grip_mult: = 1.0
var _paint_mat: StandardMaterial3D
var _tail_mat: StandardMaterial3D
var _wheel_spin: Array = []
var _wheel_r: = 0.33
var _braking_vis: = false
var _night: = false
var _lights_set: = false
var xenon: = false
var speed: float = 0.0
var steer: float = 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


var world: WorldBuilder
var player: Player
var _rest_n: = 0
var _skip_acc: = 0.0
var _skip_n: = 0
var _path: PackedVector3Array = PackedVector3Array()
var _path_i: = 0
var _repath_t: = 0.0
var _stuck_t: = 0.0
var _reverse_t: = 0.0
var _patrol_i: = 0
var _hit_cooldown: = 0.0
var _flash_t: = 0.0
var chasing: = false
var _wait_t: = 0.0
var last_throttle: = 0.0
var police_sys: Node = null
var sees_player: = false
var investigate_pos: = Vector3.INF
var _preview: = Vector3.INF
var _last_ang: = 0.0
var _step_cd: = 0.0
var _turn_t: = 0.0
var parked_until: = 0.0
var _patrol_stuck: = 0.0
var _patrol_chk_t: = 0.0
var _patrol_last: = Vector3.INF
var _siren_player: AudioStreamPlayer3D

var _wheels: Array = []

var _v: = Vector3.ZERO
var slip: = 0.0
var gear: = 1
var rpm01: = 0.0
var _body: Node3D
var _body_mi: MeshInstance3D
var _far_shadow: = false

# v0.27.3 optimizasyon: model tanımı her karede yeniden (ve sivil polis için derin kopya) üretilmesin
var _def_c: Dictionary = {}
var _def_id: = ""
func _cdef() -> Dictionary:
	if _def_id != model_id or _def_c.is_empty():
		_def_c = CarModels.def(model_id)
		_def_id = model_id
	return _def_c

func set_far(far: bool) -> void :
	if far == _far_shadow or _body_mi == null:
		return
	_far_shadow = far
	_body_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if far else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
var _pitch: = 0.0
var _roll: = 0.0
var _pitch_v: = 0.0
var _roll_v: = 0.0
var _prev_speed: = 0.0
var _skid_t: = 0.0
var _rear_l: = Vector3.ZERO
var _rear_r: = Vector3.ZERO
var _exhaust: = Vector3.ZERO
var _light_r: MeshInstance3D
var _light_b: MeshInstance3D
var _siren_light: OmniLight3D
var _head_mat: StandardMaterial3D

func setup(p_kind: String, p_color: Color, p_name: String = "", p_model: String = "") -> void :
	kind = p_kind
	body_color = p_color
	if p_model == "":
		p_model = "polis" if p_kind == "police" else "anka"
	model_id = p_model
	var d: = CarModels.def(model_id)
	car_class = d["sinif"]
	vmax = d["vmax"]
	accel = d["accel"]
	brake_force = d["brake"]
	steer_rate = d["steer"]
	display_name = p_name if p_name != "" else str(d["ad"])

func class_name_tr() -> String:
	return CarModels.CLASS_NAMES.get(car_class, car_class)

func _ready() -> void :
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	collision_layer = 1 << 2
	collision_mask = 1 | (1 << 1) | (1 << 2) | (1 << 3)
	var d: = CarModels.def(model_id)
	var cs: = CollisionShape3D.new()
	var sh: = BoxShape3D.new()
	var hgt: float = float(d["cabin"][4]) - float(d["gc"]) - 0.05
	sh.size = Vector3(float(d["W"]) * 0.98, hgt, float(d["L"]) * 0.97)
	cs.shape = sh
	cs.position = Vector3(0, float(d["gc"]) + 0.05 + hgt * 0.5, 0)
	add_child(cs)
	_build_visual()
	floor_snap_length = 0.5
	safe_margin = 0.04
	if mode == Mode.PARKED:
		set_physics_process(true)

func _mat(c: Color, rough: float = 0.4, metal: float = 0.3) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m

func _mesh(mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	add_child(mi)
	return mi

func _build_visual() -> void :
	var d: = CarModels.def(model_id)
	var W: float = d["W"]
	var L: float = d["L"]
	var body: = MeshInstance3D.new()
	body.mesh = CarModels.body_mesh(model_id)
	_paint_mat = CarModels.paint_mat(Color(1, 1, 1) if model_id in ["polis", "zirhli"] else body_color)
	_head_mat = CarModels.head_mat()
	_tail_mat = CarModels.tail_mat()
	body.set_surface_override_material(0, _paint_mat)
	body.set_surface_override_material(6, _head_mat)
	body.set_surface_override_material(7, _tail_mat)
	body.visibility_range_end = CarModels.FAR_D
	body.visibility_range_end_margin = 4.0
	add_child(body)
	_body_mi = body
	if model_id != "sivil_polis":
		CarModels.add_plate_labels(body, model_id, CarModels.random_plate())
	if not model_id in CarModels.POLICE_MODELS:
		CarModels.add_decor(body, model_id)
	var roof: float = d["cabin"][4]
	var roof_t: float = (float(d["cabin"][1]) + float(d["cabin"][2])) * 0.5
	var roof_z: = - L * 0.5 + roof_t * L
	if model_id in CarModels.POLICE_MODELS:
		if model_id == "sivil_polis":

			var gl: = BoxMesh.new()
			gl.size = Vector3(0.16, 0.05, 0.04)
			var gz: = - L * 0.5 + 0.04
			var gy: = float(d["belt"][1][1]) - 0.12
			_light_r = _mesh(gl, Vector3(-0.32, gy, gz), _mat(Color(0.5, 0.05, 0.05), 0.1, 0.0))
			_light_b = _mesh(gl, Vector3(0.32, gy, gz), _mat(Color(0.05, 0.1, 0.5), 0.1, 0.0))
		else:
			var bar: = BoxMesh.new()
			bar.size = Vector3(1.1 if model_id == "polis" else 1.5, 0.06, 0.26)
			_mesh(bar, Vector3(0, roof + 0.03, roof_z), CarModels.shared("trim"))
			var lb: = BoxMesh.new()
			lb.size = Vector3(0.5, 0.1, 0.22)
			_light_r = _mesh(lb, Vector3(-0.27, roof + 0.1, roof_z), _mat(Color(0.8, 0.05, 0.05), 0.1, 0.0))
			_light_b = _mesh(lb, Vector3(0.27, roof + 0.1, roof_z), _mat(Color(0.05, 0.2, 0.9), 0.1, 0.0))
		for sx in ([] if model_id == "sivil_polis" else [-1.0, 1.0]):
			var lbl: = Label3D.new()
			lbl.text = "POLİS" if model_id == "polis" else "ÇEVİK KUVVET"
			lbl.font_size = 38 if model_id == "polis" else 30
			lbl.pixel_size = 0.01
			lbl.position = Vector3(sx * (W * 0.5 + 0.012), float(d["belt"][2][1]) - 0.15, 0.1)
			lbl.position.y = float(CarModels._interp(d["belt"], 0.5)) - 0.3
			lbl.position.x = sx * (CarModels._side_x(d, 0.52, lbl.position.y) + 0.012)
			lbl.rotation.y = sx * PI * 0.5
			lbl.modulate = Color(1, 1, 1)   # v0.27.5: mavi şeridin üstünde beyaz yazı
			lbl.outline_size = 0
			add_child(lbl)
		_siren_light = OmniLight3D.new()
		_siren_light.position = Vector3(0, roof + 0.5, roof_z)
		_siren_light.omni_range = 10
		_siren_light.light_energy = 0.0
		_siren_light.shadow_enabled = false
		if model_id == "sivil_polis":
			_siren_light.position = Vector3(0, 0.75, - L * 0.5 - 0.4)
		add_child(_siren_light)
		_siren_player = AudioStreamPlayer3D.new()
		_siren_player.stream = Sfx.streams.get("siren")
		_siren_player.bus = "SFX"
		_siren_player.unit_size = 10.0
		_siren_player.max_distance = 120.0
		_siren_player.volume_db = -6.0
		add_child(_siren_player)
	elif model_id == "taksi":
		var sign: = BoxMesh.new()
		sign.size = Vector3(0.6, 0.16, 0.22)
		var sm: = _mat(Color(0.98, 0.9, 0.2), 0.3, 0.0)
		sm.emission_enabled = true
		sm.emission = Color(1.0, 0.85, 0.3)
		sm.emission_energy_multiplier = 0.5
		_mesh(sign, Vector3(0, roof + 0.08, roof_z), sm)
		for sx in [-1.0, 1.0]:
			var tl: = Label3D.new()
			tl.text = "TAKSİ"
			tl.font_size = 22
			tl.pixel_size = 0.01
			tl.position = Vector3(0, roof + 0.08, roof_z + sx * 0.115)
			tl.rotation.y = 0.0 if sx > 0 else PI
			tl.modulate = Color(0.1, 0.1, 0.1)
			tl.outline_size = 0
			add_child(tl)

	var wm: = CarModels.wheel_mesh(model_id)
	_wheel_r = d["wr"]
	var tw: = 0.24 if car_class != "super" else 0.3
	var wx: = W * 0.5 - tw * 0.5 - 0.03
	var zf: = - L * 0.5 + float(d["foh"])
	var zr: = zf + float(d["wb"])
	for p in [Vector3( - wx, _wheel_r, zf), Vector3(wx, _wheel_r, zf), Vector3( - wx, _wheel_r, zr), Vector3(wx, _wheel_r, zr)]:
		var pivot: = Node3D.new()
		pivot.position = p
		add_child(pivot)
		var flip: = Node3D.new()
		flip.rotation.y = PI if p.x < 0 else 0.0
		pivot.add_child(flip)
		var w: = MeshInstance3D.new()
		w.mesh = wm

		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.visibility_range_end = CarModels.FAR_D
		w.visibility_range_end_margin = 4.0
		flip.add_child(w)
		_wheels.append(pivot)
		_wheel_spin.append([w, -1.0 if p.x < 0 else 1.0])
	var far: = MeshInstance3D.new()
	far.mesh = CarModels.far_mesh(model_id, [Vector3( - wx, _wheel_r, zf), Vector3(wx, _wheel_r, zf), Vector3( - wx, _wheel_r, zr), Vector3(wx, _wheel_r, zr)])
	far.set_surface_override_material(0, _paint_mat)
	far.set_surface_override_material(1, _head_mat)
	far.set_surface_override_material(2, _tail_mat)
	far.visibility_range_begin = CarModels.FAR_D
	far.visibility_range_begin_margin = 4.0
	far.visibility_range_end = 170.0
	far.visibility_range_end_margin = 10.0
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(far)

	var vis: = Node3D.new()
	vis.name = "Gorsel"
	vis.position.y = float(d["gc"]) + 0.05
	add_child(vis)
	for c in get_children():
		if c == vis or c is CollisionShape3D or c is AudioStreamPlayer3D:
			continue
		c.reparent(vis, false)

	_body = Node3D.new()
	_body.name = "Govde"
	vis.add_child(_body)
	for c in vis.get_children():
		if c == _body or _wheels.has(c):
			continue
		c.reparent(_body, false)
	_rear_l = Vector3( - wx, 0.02, zr)
	_rear_r = Vector3(wx, 0.02, zr)
	_exhaust = Vector3(wx * 0.6, 0.25, L * 0.5 + 0.05)

func forward() -> Vector3:
	return - global_transform.basis.z

func set_headlights(on: bool) -> void :
	if on == _night and _head_mat != null and _lights_set:
		return
	_lights_set = true
	_night = on
	if _head_mat:
		_head_mat.emission_energy_multiplier = (7.5 if xenon else 4.0) if on else 0.15
		if xenon:
			_head_mat.emission = Color(0.85, 0.92, 1.0)
	_update_tail()

func _update_tail() -> void :
	if _tail_mat:
		_tail_mat.emission_energy_multiplier = 3.0 if _braking_vis else (1.2 if _night else 0.25)

func recolor(c: Color) -> void :
	body_color = c
	if _paint_mat:
		_paint_mat.albedo_color = c


var _ip_last: = Vector3.ZERO

func _physics_process(delta: float) -> void :
	if global_position.distance_to(_ip_last) > 4.0:
		reset_physics_interpolation()
	_ip_last = global_position

	if mode == Mode.PARKED and absf(speed) < 0.01:
		if _rest_n > 6:
			return
		if is_on_floor():
			_rest_n += 1
	else:
		_rest_n = 0

	if mode == Mode.TRAFFIC and player != null and kind != "police":
		var far: bool = global_position.distance_squared_to(player.global_position) > 90.0 * 90.0
		if far:
			_skip_acc += delta
			_skip_n += 1
			if _skip_n < 3:
				return
			delta = _skip_acc
		_skip_acc = 0.0
		_skip_n = 0
	_hit_cooldown = maxf(0.0, _hit_cooldown - delta)
	_step_cd = maxf(0.0, _step_cd - delta)
	var throttle: = 0.0
	var steer_in: = 0.0
	var braking: = false
	match mode:
		Mode.PARKED:
			throttle = 0.0
			braking = true
		Mode.PLAYER:
			var v: = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
			if Game.has_meta("test_move"):
				var t: Vector2 = Game.get_meta("test_move")
				if t.length() > v.length():
					v = t

			var rt: = Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT)
			var lt: = Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
			if rt > 0.1 or lt > 0.1:
				v.y = lt - rt
			last_throttle = clampf( - v.y, 0.0, 1.0)
			if Input.is_action_just_pressed("horn"):
				if kind == "stolen_police":
					chasing = not chasing
				else:
					Sfx.play("horn", -4.0)
			throttle = - v.y
			steer_in = - v.x
			braking = Input.is_action_pressed("brake")
		Mode.POLICE, Mode.TRAFFIC:
			var r: = _ai(delta)
			throttle = r.x
			steer_in = r.y
			braking = r.z > 0.5



	var brake_now: = braking or (throttle > 0.05 and speed < -0.5) or (throttle < -0.05 and speed > 0.5)
	if braking:
		speed = move_toward(speed, 0.0, brake_force * delta)
	elif throttle > 0.05:
		if speed < -0.5:
			speed = move_toward(speed, 0.0, brake_force * delta)
		else:
			var drag: = clampf(1.15 - absf(speed) / vmax, 0.25, 1.0)
			var acc: = accel * drag
			if mode == Mode.PLAYER:

				drag = clampf(1.3 - 0.85 * absf(speed) / vmax, 0.45, 1.0)
				acc = accel * 1.25 * drag * (1.35 if absf(speed) < 10.0 else 1.0)
			speed = move_toward(speed, vmax * throttle * _speed_cap(), acc * delta)
	elif throttle < -0.05:
		if speed > 0.5:
			speed = move_toward(speed, 0.0, brake_force * delta)
		else:
			speed = move_toward(speed, - MAX_REVERSE * - throttle, accel * 0.6 * delta)
	else:
		speed = move_toward(speed, 0.0, 3.5 * delta)
	if brake_now != _braking_vis and mode != Mode.PARKED:
		_braking_vis = brake_now
		_update_tail()

	steer = move_toward(steer, steer_in, delta * (4.0 if mode == Mode.PLAYER else 6.5))
	var handbrake: bool = mode == Mode.PLAYER and braking and absf(speed) > 6.0
	if absf(speed) > 0.3:
		var grip: = clampf(absf(speed) / 6.0, 0.0, 1.0) * clampf(1.4 - absf(speed) / vmax, 0.55, 1.0)
		var yaw_rate: = steer * steer_rate * grip * signf(speed)
		if handbrake:
			yaw_rate *= 1.55
		rotate_y(yaw_rate * delta)

	var f: = forward()
	var vy: = velocity.y
	if is_on_floor():
		vy = -0.5
	else:
		vy -= gravity * delta
	if mode == Mode.PLAYER:


		var want: = f * speed
		var tire_grip: = (9.0 if car_class != "super" else 11.0) * grip_mult
		tire_grip *= clampf(1.25 - absf(steer) * absf(speed) / (vmax * 1.1), 0.45, 1.0)
		if handbrake:
			tire_grip = 1.6
		if _v.length() < 0.05:
			_v = want



		var lat: = _v - f * _v.dot(f)
		lat = lat.lerp(Vector3.ZERO, clampf(tire_grip * delta, 0.0, 1.0))
		_v = want + lat
		slip = lat.length()
		velocity = _v + Vector3(0, vy, 0)
	else:
		_v = f * speed
		slip = 0.0
		velocity = f * speed + Vector3(0, vy, 0)
	move_and_slide()
	if mode == Mode.PLAYER:
		var hv: = Vector3(velocity.x, 0, velocity.z)
		if hv.length() < _v.length() - 0.5:
			_v = hv
			speed = clampf(_v.dot(f), - absf(speed), absf(speed))
	_update_body(delta, braking)


	for i in get_slide_collision_count():
		var col: = get_slide_collision(i)
		var other: = col.get_collider()
		if other == null:
			continue
		if other.has_method("hit_by_car"):
			other.hit_by_car(self, absf(speed))
			if mode == Mode.PLAYER and absf(speed) > 4.0 and _hit_cooldown <= 0.0:
				Game.notify.emit("Bir yayaya çarptın!")
				_hit_cooldown = 5.0
			continue
		var n: = col.get_normal()
		# v0.27.1: kaldırım/basamak tırmanma — temas noktası tabanın 28 cm üstünden alçaksa arabayı kaldır
		if absf(n.y) < 0.6 and absf(speed) > 0.4 and _step_cd <= 0.0:
			var base_y: = global_position.y + float(_cdef()["gc"]) + 0.05
			if col.get_position().y < base_y + 0.28:
				global_position += Vector3(0, 0.26, 0) + f * 0.06 * signf(speed)
				_step_cd = 0.12
				continue
		if absf(n.y) < 0.6 and mode != Mode.PLAYER:
			speed *= 0.9
		if absf(n.y) < 0.6:
			var impact: = - f.dot(n) * speed
			if impact > 2.0:
				if mode == Mode.PLAYER and impact > 5.0 and _hit_cooldown <= 0.0:
					Sfx.play("crash", clampf(-14.0 + impact, -14.0, 0.0), randf_range(0.85, 1.1))
				speed *= 0.35
				if mode == Mode.PLAYER and other is Car and other.kind == "police" and _hit_cooldown <= 0.0:
					Game.add_wanted(1, "Polis aracına çarptın!")
					_hit_cooldown = 5.0

	for i in _wheels.size():
		var w: Node3D = _wheels[i]
		if i < 2:
			w.rotation.y = steer * 0.45
		var sp: Array = _wheel_spin[i]
		(sp[0] as Node3D).rotation.x -= speed * delta / _wheel_r * float(sp[1])

	if kind == "police" or kind == "stolen_police":
		_flash_t += delta
		var on: = chasing and int(_flash_t * 6.0) % 2 == 0
		if _light_r:
			_light_r.material_override.emission_enabled = true
			_light_r.material_override.emission = Color(1, 0.1, 0.1)
			_light_r.material_override.emission_energy_multiplier = 4.0 if on else 0.0
			_light_b.material_override.emission_enabled = true
			_light_b.material_override.emission = Color(0.1, 0.3, 1)
			_light_b.material_override.emission_energy_multiplier = 0.0 if on or not chasing else 4.0
		if _siren_player:
			if chasing and not _siren_player.playing:
				_siren_player.play(randf() * 1.5)
			elif not chasing and _siren_player.playing:
				_siren_player.stop()
		if _siren_light:
			_siren_light.light_energy = 2.5 if chasing else 0.0
			_siren_light.light_color = Color(1, 0.1, 0.1) if on else Color(0.1, 0.3, 1)
	if global_position.y < -10.0:
		global_position.y = 2.0
		velocity = Vector3.ZERO


func _speed_cap() -> float:
	if mode == Mode.TRAFFIC:
		return minf(1.0, 10.0 / vmax)
	if mode == Mode.POLICE:
		if chasing:
			return minf(1.0, (17.0 + 2.5 * Game.wanted) / vmax)
		return minf(1.0, 10.0 / vmax)
	return 1.0



func _ai(delta: float) -> Vector3:
	if world == null:
		return Vector3(0, 0, 1)
	var target: Vector3
	chasing = false
	_preview = Vector3.INF
	parked_until -= delta
	if mode == Mode.POLICE and parked_until > 0.0 and ( not (Game.wanted > 0 and sees_player and player.vehicle != null) or (police_sys != null and police_sys.is_barricade(self))):
		chasing = Game.wanted > 0
		return Vector3(0, 0, 1)
	if mode == Mode.POLICE and Game.wanted > 0 and player != null and police_sys != null:
		chasing = true
		var ppos: Vector3 = police_sys.car_target(self)
		var dist: = global_position.distance_to(ppos)
		if dist < 28.0 or ppos.x > 200.0:
			target = ppos
			_path = PackedVector3Array()
		else:
			_repath_t -= delta
			if _repath_t <= 0.0 or _path.is_empty():
				_repath_t = 1.2
				_path = world.road_path(global_position, ppos)
				_path_i = 0
				if _path.size() > 1:
					_path_i = 1
			target = _follow_path(ppos, false)
		if player.vehicle == null and global_position.distance_to(player.global_position) < 5.5:
			return Vector3(0, 0, 1)
		if not sees_player and dist < 6.0:
			return Vector3(0.3, 0, 0)
	elif mode == Mode.POLICE and investigate_pos != Vector3.INF:
		chasing = true
		var dist2: = global_position.distance_to(investigate_pos)
		if dist2 < 10.0:
			if police_sys:
				police_sys.car_arrived(self)
			return Vector3(0, 0, 1)
		_repath_t -= delta
		if _repath_t <= 0.0 or _path.is_empty():
			_repath_t = 2.0
			_path = world.road_path(global_position, investigate_pos)
			_path_i = 1 if _path.size() > 1 else 0
		target = _follow_path(investigate_pos, false)
	elif mode == Mode.POLICE:
		var pr: Array = world.patrol_route
		var pa: Vector3 = pr[(_patrol_i - 1 + pr.size()) % pr.size()]
		var pb: Vector3 = pr[_patrol_i]
		var flat: = Vector3(global_position.x, 0, global_position.z)

		if flat.distance_to(pb) < 9.0 or (pb - pa).dot(pb - flat) < 0.0:
			_patrol_i = (_patrol_i + 1) % pr.size()
			pa = pb
			pb = pr[_patrol_i]
		target = _lane_target(pa, pb)

		_patrol_chk_t += delta
		if _patrol_chk_t > 6.0:
			_patrol_chk_t = 0.0
			_patrol_stuck = _patrol_stuck + 6.0 if flat.distance_to(_patrol_last) < 4.0 else 0.0
			_patrol_last = flat
		if _patrol_stuck > 8.0 and (player == null or global_position.distance_to(player.global_position) > 35.0 or not _on_screen()):
			_patrol_stuck = 0.0
			var np: Vector3 = pr[_patrol_i]
			var nxt: Vector3 = pr[(_patrol_i + 1) % pr.size()]
			global_position = np + Vector3(0, 0.3, 0)
			look_at(Vector3(nxt.x, global_position.y, nxt.z), Vector3.UP)
			speed = 0.0
			_v = Vector3.ZERO
			velocity = Vector3.ZERO
			reset_physics_interpolation()
	else:
		if _path.is_empty() or _path_i >= _path.size():
			var dest: = world.graph.get_point_position(randi() % world.graph.get_point_count())
			_path = world.road_path(global_position, dest)
			_path_i = 0
			if _path.size() < 2:
				_path = PackedVector3Array()
				return Vector3(0, 0, 1)
		target = _follow_path(Vector3.ZERO, true)
		if _red_light_ahead():
			return Vector3(0, 0, 1)

	# v0.27.1: yeni sürüş denetçisi — ileri bakışlı takip, viraj öncesi yavaşlama, PD direksiyon,
	# üç bıyık + iki yan ışınla duvar/araç kaçınma, hedef hıza göre gaz/fren.
	var f: = forward()
	var to: = target - global_position
	to.y = 0
	var ang: = f.signed_angle_to(to.normalized(), Vector3.UP) if to.length() > 0.1 else 0.0
	var ang2: = ang
	if _preview != Vector3.INF:
		var to2: = _preview - global_position
		to2.y = 0
		if to2.length() > 0.5:
			ang2 = f.signed_angle_to(to2.normalized(), Vector3.UP)
	var cap: = maxf(4.0, vmax * _speed_cap())
	var corner: = clampf(1.0 - maxf(absf(ang), absf(ang2) * 0.85) / 1.05, 0.22, 1.0)
	var want_v: = maxf(4.5, cap * corner)
	if _preview == Vector3.INF and to.length() < 12.0 and mode == Mode.POLICE:
		want_v = minf(want_v, maxf(4.0, to.length() * 1.1))
	var d_ang: = (ang - _last_ang) / maxf(delta, 0.001)
	_last_ang = ang
	var steer_v: = clampf(ang * 1.6 + clampf(d_ang, -6.0, 6.0) * 0.05, -1.0, 1.0)

	var space: = get_world_3d().direct_space_state
	var half_l: = float(_cdef()["L"]) * 0.5
	var from: = global_position + Vector3(0, 0.75, 0) + f * (half_l + 0.2)
	var look: = 5.0 + absf(speed) * 0.85
	var mask_all: = 1 | (1 << 2) | (1 << 3) | (1 << 1)
	var q: = PhysicsRayQueryParameters3D.create(from, from + f * look, mask_all)
	q.exclude = [get_rid()]
	var hit: = space.intersect_ray(q)
	var brake: = 0.0
	# yan bıyıklar: duvara/araca yaklaşınca yumuşakça uzaklaş
	var wl: = look * 0.75
	var dl: = _ray_free(space, from, f.rotated(Vector3.UP, 0.38), wl, mask_all)
	var dr: = _ray_free(space, from, f.rotated(Vector3.UP, -0.38), wl, mask_all)
	var side_from: = global_position + Vector3(0, 0.75, 0)
	var sl: = _ray_free(space, side_from, f.rotated(Vector3.UP, 1.2), 2.6, 1)
	var sr: = _ray_free(space, side_from, f.rotated(Vector3.UP, -1.2), 2.6, 1)
	var push: = (1.0 - dr / wl) - (1.0 - dl / wl)
	push += ((1.0 - sr / 2.6) - (1.0 - sl / 2.6)) * 0.6
	steer_v = clampf(steer_v + push * 0.8, -1.0, 1.0)
	if not hit.is_empty():
		var hd: = from.distance_to(hit["position"])
		var collider: Object = hit["collider"]
		var is_target_player: = chasing and (collider == player or (player != null and collider == player.vehicle))
		var blocks_lane: bool = collider is CharacterBody3D and not (collider is Car and collider.mode == Mode.PARKED)
		if not is_target_player:
			if mode == Mode.TRAFFIC and blocks_lane and (_wait_t < 4.0 or not (collider is Car)):
				if hd < (8.5 if not (collider is Car) else 7.0):
					brake = 1.0
					want_v = 0.0
					_wait_t += delta
				else:
					want_v = minf(want_v, maxf(2.0, (hd - 6.0) * 1.2))
			elif mode == Mode.TRAFFIC and not (collider is Car):
				want_v = minf(want_v, maxf(3.0, hd * 0.9))
			else:
				# engel: boş tarafa dön, mesafeye göre yavaşla
				var avoid: = 1.0 if dl > dr else -1.0
				var urgency: = clampf(1.0 - hd / look, 0.0, 1.0)
				steer_v = clampf(steer_v * (1.0 - urgency * 0.6) + avoid * urgency * 0.9, -1.0, 1.0)
				want_v = minf(want_v, maxf(3.0, hd * 1.1))
				if hd < 3.0 and absf(speed) > 5.0:
					brake = 1.0
	if brake < 0.5:
		_wait_t = maxf(0.0, _wait_t - delta * 0.5)
	# geri dönüş (hedef arkada kaldıysa): önü dar ise üç noktada dönüş — geri vites, ters direksiyon
	if absf(ang) > 1.75 and absf(speed) < 7.0 and _reverse_t <= 0.0:
		var front_free: = _ray_free(space, from, f, 7.0, 1 | (1 << 2))
		if front_free < 6.5:
			_turn_t = 1.1
	if _turn_t > 0.0:
		_turn_t -= delta
		if absf(ang) < 0.9:
			_turn_t = 0.0
		else:
			return Vector3(-0.6, - signf(ang), 0)
	# hız denetimi
	var thr: = 0.0
	if brake < 0.5:
		if speed > want_v + 1.8:
			brake = 1.0
		else:
			thr = clampf(want_v / cap, 0.12, 1.0)

	var real_v: = Vector3(get_real_velocity().x, 0, get_real_velocity().z).length()
	if real_v < 0.7 and thr > 0.15 and brake < 0.5:
		_stuck_t += delta
	else:
		_stuck_t = maxf(0.0, _stuck_t - delta)
	if _stuck_t > 1.0:
		_reverse_t = 1.2
		_stuck_t = 0.0
	if _reverse_t > 0.0:
		_reverse_t -= delta
		return Vector3(-1.0, - steer_v, 0)
	return Vector3(thr, steer_v, brake)


func _red_light_ahead() -> bool:
	var f: = forward()
	var p: = global_position
	for mz in WorldBuilder.MAIN_Z:
		for ix in WorldBuilder.X_ROADS:
			if absf(f.x) > 0.7 and absf(p.z - mz) < 7.0:
				var d: float = (ix - p.x) * signf(f.x) - (world.SIDE_HALF + 3.0)
				if d > -1.0 and d < 9.0 and world.light_state("ana") != "green":
					return true
			elif absf(f.z) > 0.7 and absf(p.x - ix) < 4.5:
				var d2: float = (mz - p.z) * signf(f.z) - (world.MAIN_HALF + 3.0)
				if d2 > -1.0 and d2 < 9.0 and world.light_state("yan") != "green":
					return true
	return false

func _ray_free(space: PhysicsDirectSpaceState3D, from: Vector3, dir: Vector3, length: float, mask: int) -> float:
	var q: = PhysicsRayQueryParameters3D.create(from, from + dir * length, mask)
	q.exclude = [get_rid()]
	var h: = space.intersect_ray(q)
	return length if h.is_empty() else from.distance_to(h["position"])

func _follow_path(final_target: Vector3, use_lane: bool) -> Vector3:
	_preview = Vector3.INF
	if _path.is_empty():
		return final_target
	_path_i = clampi(_path_i, 0, _path.size() - 1)
	var wp: = _path[_path_i]
	var prev: Vector3 = _path[_path_i - 1] if _path_i > 0 else global_position
	var seg: = wp - prev
	seg.y = 0
	var rel: = wp - global_position
	rel.y = 0
	if rel.length() < 8.0 or (seg.length() > 0.5 and seg.dot(rel) < 0.0):
		_path_i += 1
		if _path_i >= _path.size():
			return final_target if not use_lane else wp
	var la: = clampf(4.0 + absf(speed) * 0.45, 5.0, 12.0)
	_preview = _path_point_ahead(la * 2.5, use_lane, final_target)
	return _path_point_ahead(la, use_lane, final_target)

## v0.27.1: yol çizgisinde (gerekirse şerit kaydırmalı) mevcut konumdan `dist` metre ilerideki nokta
func _path_point_ahead(dist: float, use_lane: bool, final_target: Vector3) -> Vector3:
	var i: = maxi(_path_i - 1, 0)
	var pos: = global_position
	if _path.size() < 2:
		return _path[0]
	var a: Vector3 = _path[i]
	var b: Vector3 = _path[mini(i + 1, _path.size() - 1)]
	var d: = b - a
	d.y = 0
	var cur: = a
	if d.length() > 0.1:
		var t: = clampf((pos - a).dot(d.normalized()), 0.0, d.length())
		cur = a + d.normalized() * t
	# v0.27.1: araç henüz bu yol parçasına girmediyse köşeyi kesme — önce köşeye yaklaş
	var off: = Vector2(pos.x - cur.x, pos.z - cur.z).length()
	if use_lane:
		off = maxf(0.0, off - _lane_w(a, b))
	var remaining: = maxf(0.0, dist - off * 1.6)
	if remaining <= 0.01:
		var dd: = d.normalized() if d.length() > 0.1 else forward()
		return cur + (dd.cross(Vector3.UP) * _lane_w(a, b) if use_lane else Vector3.ZERO)
	while true:
		var seg: = b - cur
		seg.y = 0
		var ln: = seg.length()
		var dir: = (b - a)
		dir.y = 0
		dir = dir.normalized() if dir.length() > 0.1 else forward()
		if ln >= remaining:
			var pt: = cur + seg.normalized() * remaining if ln > 0.01 else b
			return pt + (dir.cross(Vector3.UP) * _lane_w(a, b) if use_lane else Vector3.ZERO)
		remaining -= ln
		i += 1
		if i + 1 >= _path.size():
			if use_lane:
				return b + dir.cross(Vector3.UP) * _lane_w(a, b)
			return final_target if final_target != Vector3.ZERO else b
		a = _path[i]
		b = _path[i + 1]
		cur = a
	return b

func _lane_w(a: Vector3, b: Vector3) -> float:
	return 3.4 if absf(a.z) < 1.0 and absf(b.z) < 1.0 else 2.0

func _lane_target(a: Vector3, b: Vector3) -> Vector3:
	var d: = (b - a)
	d.y = 0
	if d.length() < 0.1:
		return b
	d = d.normalized()
	var right: = d.cross(Vector3.UP)
	var lane: = _lane_w(a, b)
	var p: = global_position - a
	var la: = clampf(4.0 + absf(speed) * 0.45, 5.0, 12.0)
	var t: = clampf(p.dot(d) + la, 0.0, (b - a).length())
	_preview = a + d * clampf(p.dot(d) + la * 2.5, 0.0, (b - a).length()) + right * lane
	return a + d * t + right * lane

func make_parked() -> void :
	mode = Mode.PARKED
	chasing = false
	speed = 0.0




func _update_body(delta: float, braking: bool) -> void :
	if _body == null:
		return
	var acc: = (speed - _prev_speed) / maxf(delta, 0.001)
	_prev_speed = speed
	var lat_acc: = steer * speed * speed / 18.0
	var t_pitch: = clampf(acc * 0.0045, -0.05, 0.045)
	var t_roll: = clampf( - lat_acc * 0.0022, -0.06, 0.06)
	_pitch_v += ((t_pitch - _pitch) * 90.0 - _pitch_v * 11.0) * delta
	_roll_v += ((t_roll - _roll) * 70.0 - _roll_v * 9.0) * delta
	_pitch += _pitch_v * delta
	_roll += _roll_v * delta
	_body.rotation = Vector3(_pitch, 0, _roll)

	var s01: = clampf(absf(speed) / vmax, 0.0, 1.0)
	var edges: = [0.0, 0.16, 0.33, 0.52, 0.74, 1.01]
	gear = 1
	for g in range(1, 6):
		if s01 >= edges[g]:
			gear = g + 1
	gear = mini(gear, 5)
	rpm01 = clampf((s01 - edges[gear - 1]) / (edges[gear] - edges[gear - 1]), 0.0, 1.0)
	if speed < -0.3:
		gear = 0

	if mode != Mode.PLAYER or main_fx() == null:
		return
	var hard_brake: = braking and absf(speed) > 9.0
	_skid_t -= delta
	if (slip > 3.0 or hard_brake) and is_on_floor():
		if _skid_t <= 0.0:
			_skid_t = 0.04
			var fx = main_fx()
			var b: = global_transform.basis
			var d: = (_v.normalized() if _v.length() > 0.5 else forward())
			for wp in [_rear_l, _rear_r]:
				var p: Vector3 = global_transform * wp
				p.y = 0.03
				fx.skid(p, d, minf(1.0, (slip + (6.0 if hard_brake else 0.0)) / 10.0))
				if slip > 4.5 or (hard_brake and absf(speed) > 14.0):
					fx.tire_smoke(p + Vector3(0, 0.15, 0), - d * 1.5 + b.y * 0.6)
	elif absf(last_throttle) > 0.7 and absf(speed) < 4.0 and randf() < 0.3:
		var fx2 = main_fx()
		fx2.exhaust(global_transform * _exhaust, forward() * -0.6)

var _fx_ref = null
func main_fx():
	if _fx_ref == null and player != null and player.get("main") != null:
		_fx_ref = player.main.fx
	return _fx_ref


func _on_screen() -> bool:
	var cam: = get_viewport().get_camera_3d()
	if cam == null:
		return false
	return not cam.is_position_behind(global_position) and global_position.distance_to(cam.global_position) < 80.0
