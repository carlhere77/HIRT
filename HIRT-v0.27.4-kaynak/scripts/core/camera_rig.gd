class_name CameraRig
extends Node3D



var target: Node3D
var yaw: = 0.0
var pitch: = -0.32
var height: = 1.6
var camera: Camera3D
var arm: SpringArm3D
var zoom: = 0.0
var _manual_t: = 0.0
var _vehicle: = false
var _distance: = 4.6
var _shake: = 0.0
var lock_target: Node3D = null
var _pending: = Vector2.ZERO
var aiming: = false
var _aim_k: = 0.0


func kick(up: float, side: float = 0.0) -> void :
	pitch = clampf(pitch + up, -1.15, 0.3)
	yaw += side

func shake(a: float) -> void :
	_shake = maxf(_shake, a)

func toggle_mode() -> void :
	if _vehicle:
		return
	Settings.set_v("camera_mode", 1 - int(Settings.get_v("camera_mode")))
	Settings.save()

func _ready() -> void :
	arm = SpringArm3D.new()
	arm.collision_mask = 1
	arm.margin = 0.25
	var sh: = SphereShape3D.new()
	sh.radius = 0.25
	arm.shape = sh
	add_child(arm)
	camera = Camera3D.new()
	camera.fov = 70
	camera.far = 260
	camera.near = 0.08
	arm.add_child(camera)
	camera.current = true



var _mute_t: = 0.0
func mute_input(t: float) -> void :
	_mute_t = maxf(_mute_t, t)
	_pending = Vector2.ZERO

func look(rel: Vector2) -> void :
	if _mute_t > 0.0 or rel.length() > 350.0:
		return
	if float(Settings.get_v("mouse_smooth")) > 0.01:
		_pending += rel
	else:
		_apply_look(rel)
	_manual_t = 1.6

func _apply_look(rel: Vector2) -> void :
	var sens: float = Settings.get_v("mouse_sens")
	if _vehicle:
		sens *= float(Settings.get_v("vehicle_sens"))
	var inv: = -1.0 if Settings.get_v("invert_y") else 1.0
	var invx: = -1.0 if Settings.get_v("invert_x") else 1.0
	yaw -= rel.x * 0.0032 * sens * invx
	pitch = clampf(pitch - rel.y * 0.0026 * sens * inv, -1.15, 0.3)

func add_zoom(d: float) -> void :
	zoom = clampf(zoom + d, -2.0, 5.0)

func snap_behind(node_yaw: float) -> void :
	yaw = node_yaw

func set_vehicle_mode(on: bool) -> void :
	_vehicle = on
	height = 2.2 if on else 1.6

func _process(delta: float) -> void :
	if _mute_t > 0.0:
		_mute_t -= delta
	if target == null:
		return

	var rx: = Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var ry: = Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	if absf(rx) > 0.15 or absf(ry) > 0.15:
		var ps: float = Settings.get_v("pad_sens")
		var inv: = -1.0 if Settings.get_v("invert_y") else 1.0
		yaw -= rx * delta * 3.0 * ps
		pitch = clampf(pitch - ry * delta * 2.0 * ps * inv, -1.15, 0.3)
		_manual_t = 1.6
	if _pending.length_squared() > 0.0001:
		var sm: float = clampf(float(Settings.get_v("mouse_smooth")), 0.0, 0.9)
		var take: = _pending * clampf(1.0 - pow(sm, delta * 60.0), 0.05, 1.0)
		_apply_look(take)
		_pending -= take
	_manual_t -= delta

	var tpos: Vector3 = target.get_global_transform_interpolated().origin if target.is_physics_interpolated_and_enabled() else target.global_position
	var tp: = tpos + Vector3(0, height, 0)
	if global_position.distance_to(tp) > 30.0:
		global_position = tp
	else:
		global_position = global_position.lerp(tp, minf(1.0, delta * 12.0))
	if target is Car and _manual_t <= 0.0:
		var car: Car = target
		if absf(car.speed) > 2.0:
			var f: = car.forward()
			if car.speed < 0:
				f = - f
			yaw = lerp_angle(yaw, atan2( - f.x, - f.z), minf(1.0, delta * 2.5))
			pitch = lerpf(pitch, -0.22, delta * 2.0)
	if lock_target != null and is_instance_valid(lock_target) and not _vehicle and _manual_t <= 0.5:
		var tl: = lock_target.global_position - target.global_position
		yaw = lerp_angle(yaw, atan2( - tl.x, - tl.z), minf(1.0, delta * 5.0))
	var base: float = float(Settings.get_v("cam_distance"))
	var shoulder: = int(Settings.get_v("camera_mode")) == 1 and not _vehicle
	if shoulder:
		base = 2.1
	_aim_k = move_toward(_aim_k, 1.0 if (aiming and not _vehicle) else 0.0, delta * 6.0)
	var sx: = lerpf(0.55 if shoulder else 0.0, 0.62, _aim_k)
	arm.position.x = lerpf(arm.position.x, sx, minf(1.0, delta * 10.0))
	var want: = (base * 1.75 if _vehicle else base) + zoom
	want = lerpf(want, 1.55, _aim_k)
	var fov_base: float = float(Settings.get_v("fov"))
	camera.fov = lerpf(fov_base, fov_base * 0.72, _aim_k)
	_distance = lerpf(_distance, maxf(1.2, want), delta * (12.0 if aiming else 6.0))
	arm.spring_length = _distance
	rotation = Vector3(pitch, yaw, 0)
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 2.5)
		camera.h_offset = randf_range(-1, 1) * _shake * 0.08
		camera.v_offset = randf_range(-1, 1) * _shake * 0.08
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
