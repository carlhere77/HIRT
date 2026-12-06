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
var shoulder_side: = 1.0
var roll_kick: = 0.0    # v0.64.0: darbe yalpası
var fov_punch: = 0.0    # v0.64.0: darbede kısa FOV genişlemesi
var fov_extra: = 0.0    # v0.64.0: dinamik görüş alanı (hedef)
var _fov_extra_cur: = 0.0
var _aim_k: = 0.0
var _cur_len: = -1.0
var _drop: = 0.0
var _hold_t: = 0.0
var _cast_shape: SphereShape3D
## v0.58.3: namazda kamera oyuncuyu önden-yukarıdan görür (secdede arkadan görüntü olmasın).
## focus_yaw NAN değilse etkin; fare/pad ile çevirince bir süre oyuncunun açısı kalır, sonra yavaşça döner.
var focus_yaw: = NAN
var focus_pitch: = -0.55
var focus_dist: = 3.3
var focus_height: = 1.0
## v0.61.0: kokpit (sürücü gözü) kamerası — araçtayken kamera modu tuşu (V) dış kamera ile değiştirir.
## Fareyle kafa çevrilir (sınırlı); bırakınca yola döner. Sürücü modeli gizlenir, kamera başının hizasına konur.
var cockpit: = false
var _cyaw: = 0.0
var _cpitch: = -0.08
var _hidden_head: Node3D = null
var _cockpit_car: Node3D = null
## v0.91.1: lunapark koltuk (iç) kamerası — oyuncu bir alete binince göz koltuktadır (baş gizli): oturduğu koltuk,
## önündeki tutunma barı ve elleri görünür. Alet dönerken/sallanırken koltukla birlikte döner. [V] dış kamera ile değişir.
var seat_view: Node3D = null
var seat_inside: = false
var _seat_model: Node3D = null
var _seat_head: Node3D = null

## Kamera kolunun güvenli uzunluğu: küre süpürmesiyle engel bulunur; engel yaklaşırsa hızla içeri girer
## (duvarın arkası görünmesin), açılınca yavaşça geri çıkar — kapı pervazlarında titreme olmaz.
func _cam_len(delta: float) -> float:
	if _cur_len < 0.0:
		_cur_len = _distance
	if _cast_shape == null:
		_cast_shape = SphereShape3D.new()
		_cast_shape.radius = 0.15
	var space: = get_world_3d().direct_space_state
	var dir: = arm.global_transform.basis.z.normalized()
	var ex: Array[RID] = []
	if target is CollisionObject3D:
		ex.append((target as CollisionObject3D).get_rid())
	# v0.37.2: kapı aralarında kamera öne atlayıp geri açılmasın (dalgalanma): önce kamerayı biraz alçaltmayı
	# dene — kapı üstü duvarın altından görüş varsa mesafe sabit kalır; yoksa en uzak güvenli mesafeyi seç
	var best_len: = -1.0
	var best_drop: = 0.0
	for drop in [0.0, 0.35, 0.7, 1.0]:
		if _vehicle and drop > 0.0:
			break
		var from: = global_position + Vector3(0, - drop, 0) + global_transform.basis.x * arm.position.x
		var q: = PhysicsShapeQueryParameters3D.new()
		q.shape = _cast_shape
		q.transform = Transform3D(Basis(), from)
		q.motion = dir * _distance
		q.collision_mask = 1
		q.exclude = ex
		var r: PackedFloat32Array = space.cast_motion(q)
		var L: = _distance
		if r.size() > 0 and r[0] < 1.0:
			L = maxf(0.35, _distance * r[0] - 0.05)
		if L > best_len + 0.25:
			best_len = L
			best_drop = drop
		if L >= _distance - 0.01:
			break
	_drop = lerpf(_drop, best_drop, minf(1.0, delta * 7.0))
	arm.position.y = - _drop
	var safe: = best_len
	_hold_t -= delta
	if safe < _cur_len - 0.02:
		_cur_len = safe if _cur_len - safe > 0.6 else lerpf(_cur_len, safe, minf(1.0, delta * 22.0))
		_hold_t = 0.7   # içeri girdikten sonra hemen geri açılma — dar kapıda ileri geri sallanmasın
	elif _hold_t <= 0.0:
		_cur_len = move_toward(_cur_len, safe, delta * 2.4)
	return _cur_len


func kick(up: float, side: float = 0.0) -> void :
	pitch = clampf(pitch + up, -1.15, 0.3)
	yaw += side

func shake(a: float) -> void :
	_shake = maxf(_shake, a)

func toggle_mode() -> void :
	if seat_view != null and is_instance_valid(seat_view):
		seat_inside = not seat_inside
		_cyaw = 0.0
		_cpitch = -0.5
		_apply_seat_vis()
		return
	if _vehicle:
		cockpit = not cockpit
		_cyaw = 0.0
		_cpitch = -0.08
		_apply_cockpit_vis()
		return
	Settings.set_v("camera_mode", 1 - int(Settings.get_v("camera_mode")))
	Settings.save()

func _ready() -> void :
	arm = SpringArm3D.new()
	# v0.37.0: kol çarpışmasını kendimiz hesaplıyoruz (yumuşatılmış); SpringArm'ın anlık zıplaması dar
	# kapı aralarında kamerayı ileri geri titretiyordu
	arm.collision_mask = 0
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
	if _in_cockpit() or _in_seat():
		var ylim: = 2.6 if _in_seat() else 2.0
		_cyaw = clampf(_cyaw - rel.x * 0.0032 * sens * invx, - ylim, ylim)
		_cpitch = clampf(_cpitch - rel.y * 0.0026 * sens * inv, -1.1, 0.6)
		return
	yaw -= rel.x * 0.0032 * sens * invx
	pitch = clampf(pitch - rel.y * 0.0026 * sens * inv, -1.15, 0.3)

func add_zoom(d: float) -> void :
	zoom = clampf(zoom + d, -2.0, 5.0)

func snap_behind(node_yaw: float) -> void :
	yaw = node_yaw

func set_vehicle_mode(on: bool) -> void :
	_vehicle = on
	height = 2.2 if on else 1.6
	_cyaw = 0.0
	_cpitch = -0.08
	_apply_cockpit_vis()

func _in_seat() -> bool:
	return seat_inside and seat_view != null and is_instance_valid(seat_view)

## Lunapark: koltuk çapası + binenin modeli verilir (null → kapat). inside: içeriden başla.
func set_seat_view(seat: Node3D, model: Node3D, inside: bool) -> void:
	seat_view = seat
	_seat_model = model
	seat_inside = inside and seat != null
	_cyaw = 0.0
	_cpitch = -0.5
	_apply_seat_vis()

func _apply_seat_vis() -> void:
	if _seat_head != null and is_instance_valid(_seat_head):
		_seat_head.visible = true
	_seat_head = null
	if not _in_seat():
		if not _in_cockpit():
			camera.near = 0.08
		return
	var h: Variant = _seat_model.get("_head") if _seat_model != null and is_instance_valid(_seat_model) else null
	if h is Node3D:
		_seat_head = h
		_seat_head.visible = false
	camera.near = 0.03

func _seat_cam(delta: float) -> void:
	var sxf: = seat_view.global_transform.orthonormalized()
	var eye: Vector3
	if _seat_head != null and is_instance_valid(_seat_head):
		# başın merkezi, biraz önde (boyun/yaka görüntüye girmesin)
		eye = _seat_head.global_position + sxf.basis.z * 0.07 + sxf.basis.y * 0.04
	else:
		eye = sxf * Vector3(0, 1.15, 0.05)
	if _manual_t <= -3.0:
		_cyaw = lerpf(_cyaw, 0.0, minf(1.0, delta * 1.5))
		_cpitch = lerpf(_cpitch, -0.5, minf(1.0, delta * 1.5))
	# koltuk +Z'ye bakar (HumanModel ileri yönü); kamera −Z'ye baktığından π döndürülür
	var b: = sxf.basis * Basis(Vector3.UP, PI + _cyaw) * Basis(Vector3.RIGHT, _cpitch)
	global_transform = Transform3D(b, eye)
	var f: = - b.z
	yaw = atan2( - f.x, - f.z)
	arm.position = Vector3.ZERO
	arm.spring_length = 0.0
	_cur_len = -1.0
	camera.fov = float(Settings.get_v("fov")) + 6.0
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 2.5)
		camera.h_offset = randf_range(-1, 1) * _shake * 0.03
		camera.v_offset = randf_range(-1, 1) * _shake * 0.03
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0

func _in_cockpit() -> bool:
	return cockpit and _vehicle and target is Car

## Sürücü modeli (Koltuk0 çapasındaki HumanModel)
func _driver_model(car: Node3D) -> Node3D:
	if car == null or not is_instance_valid(car):
		return null
	var b: Variant = car.get("_body")
	if not (b is Node3D):
		return null
	var a: Node = (b as Node3D).get_node_or_null("Koltuk0")
	if a == null or a.get_child_count() == 0:
		return null
	return a.get_child(0) as Node3D

func _apply_cockpit_vis() -> void:
	var on: = _in_cockpit()
	# önceki durumu geri al
	if _hidden_head != null and is_instance_valid(_hidden_head):
		_hidden_head.visible = true
	_hidden_head = null
	if _cockpit_car != null and is_instance_valid(_cockpit_car) and _cockpit_car.has_method("set_cockpit_view"):
		_cockpit_car.call("set_cockpit_view", false)
	_cockpit_car = null
	camera.near = 0.08
	if not on:
		return
	_cockpit_car = target
	if target.has_method("set_cockpit_view"):
		target.call("set_cockpit_view", true)
	var hm: = _driver_model(target)
	if hm != null:
		hm.visible = false
		_hidden_head = hm
	camera.near = 0.03

func _cockpit_cam(delta: float) -> void:
	var car: Car = target
	if _hidden_head == null or not is_instance_valid(_hidden_head):
		var hm0: = _driver_model(car)
		if hm0 != null:
			hm0.visible = false
			_hidden_head = hm0
	var eye: Vector3
	var head: Variant = _hidden_head.get("_head") if _hidden_head != null else null
	if head is Node3D:
		eye = (head as Node3D).global_transform * Vector3(0, 0.12, -0.02)
	else:
		var sp: Dictionary = CarModels.seat_points(car.model_id)
		var s0: Vector3 = sp["seats"][0]
		var b: Node3D = car.get("_body") if car.get("_body") is Node3D else car
		eye = b.global_transform * (s0 + Vector3(0, 1.18 * CarModels.seat_scale(CarModels.def(car.model_id)), 0))
	var cxf: = car.global_transform
	if car.is_physics_interpolated_and_enabled():
		# araç ara değerlenerek çiziliyor: göz noktası da ara değerlenmiş dönüşüme taşınır (titreme olmasın)
		var ixf: = car.get_global_transform_interpolated()
		eye = ixf * (cxf.affine_inverse() * eye)
		cxf = ixf
	if _manual_t <= -0.6:
		_cyaw = lerpf(_cyaw, 0.0, minf(1.0, delta * 2.5))
		_cpitch = lerpf(_cpitch, -0.08, minf(1.0, delta * 2.5))
	var f: = - cxf.basis.z
	var car_yaw: = atan2( - f.x, - f.z)
	var car_pitch: = asin(clampf(f.y, -1.0, 1.0))
	global_position = eye
	rotation = Vector3(_cpitch + car_pitch * 0.9, car_yaw + _cyaw, 0)
	yaw = car_yaw
	pitch = -0.22
	arm.position = Vector3.ZERO
	arm.spring_length = 0.0
	_cur_len = -1.0
	var fov_base: float = float(Settings.get_v("fov"))
	camera.fov = fov_base + 4.0
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 2.5)
		camera.h_offset = randf_range(-1, 1) * _shake * 0.03
		camera.v_offset = randf_range(-1, 1) * _shake * 0.03
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0

var swim_lift: = 0.0   # v0.84.0: yüzerken bakış noktası yukarı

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
		if _in_cockpit() or _in_seat():
			_cyaw = clampf(_cyaw - rx * delta * 3.0 * ps, -2.6, 2.6)
			_cpitch = clampf(_cpitch - ry * delta * 2.0 * ps * inv, -0.75, 0.5)
		else:
			yaw -= rx * delta * 3.0 * ps
			pitch = clampf(pitch - ry * delta * 2.0 * ps * inv, -1.15, 0.3)
		_manual_t = 1.6
	if _pending.length_squared() > 0.0001:
		var sm: float = clampf(float(Settings.get_v("mouse_smooth")), 0.0, 0.9)
		var take: = _pending * clampf(1.0 - pow(sm, delta * 60.0), 0.05, 1.0)
		_apply_look(take)
		_pending -= take
	_manual_t -= delta
	if _in_seat():
		_seat_cam(delta)
		return
	if _in_cockpit():
		_cockpit_cam(delta)
		return

	var tpos: Vector3 = target.get_global_transform_interpolated().origin if target.is_physics_interpolated_and_enabled() else target.global_position
	var tp: = tpos + Vector3(0, height + swim_lift, 0)
	if swim_lift > 0.0:
		pitch = minf(pitch, -0.1)   # v0.84.0: yüzerken kamera su altına inmesin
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
	var focus_on: = not is_nan(focus_yaw)
	if focus_on:
		if _manual_t <= -2.0:
			yaw = lerp_angle(yaw, focus_yaw, minf(1.0, delta * 1.5))
			pitch = lerpf(pitch, focus_pitch, minf(1.0, delta * 1.5))
		height = lerpf(height, focus_height, minf(1.0, delta * 3.0))
	elif not _vehicle and absf(height - 1.6) > 0.001:
		height = lerpf(height, 1.6, minf(1.0, delta * 3.0))
	var base: float = float(Settings.get_v("cam_distance"))
	if focus_on:
		base = focus_dist
	var shoulder: = int(Settings.get_v("camera_mode")) == 1 and not _vehicle
	if shoulder:
		base = 2.1
	_aim_k = move_toward(_aim_k, 1.0 if (aiming and not _vehicle) else 0.0, delta * 6.0)
	var sx: = lerpf(0.55 if shoulder else 0.0, 0.62, _aim_k) * shoulder_side
	arm.position.x = lerpf(arm.position.x, sx, minf(1.0, delta * 10.0))
	var want: = (base * 1.75 if _vehicle else base) + zoom
	want = lerpf(want, 1.55, _aim_k)
	var fov_base: float = float(Settings.get_v("fov"))
	_fov_extra_cur = lerpf(_fov_extra_cur, fov_extra, minf(1.0, delta * 3.0))
	fov_punch = lerpf(fov_punch, 0.0, minf(1.0, delta * 9.0))
	roll_kick = lerpf(roll_kick, 0.0, minf(1.0, delta * 8.0))
	camera.fov = lerpf(fov_base, fov_base * 0.72, _aim_k) + _fov_extra_cur + fov_punch
	_distance = lerpf(_distance, maxf(1.2, want), delta * (12.0 if aiming else 6.0))
	rotation = Vector3(pitch, yaw, roll_kick)
	arm.spring_length = _cam_len(delta)
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 2.5)
		camera.h_offset = randf_range(-1, 1) * _shake * 0.08
		camera.v_offset = randf_range(-1, 1) * _shake * 0.08
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
