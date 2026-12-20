class_name AracHasar
extends Node3D









const MAX_EZIK: = 0.3
const MOTOR_CARPAN: = 5.0 / 15.0
const DUMAN_BEYAZ: = 400.0
const DUMAN_KARA: = 200.0
const YANGIN_SURE: = 9.0

static var _kirik_cam: StandardMaterial3D
static var son_surulen: Car = null

var car: Car
var motor: = 1000.0
var govde: = 1000.0
var bolge: = {"on": 0.0, "arka": 0.0, "sol": 0.0, "sag": 0.0}
var cam_kirik: = false
var far_kirik: = false
var stop_kirik: = false
var yanik: = false
var yangin_t: = -1.0
var zirh: = 0
var anahtar: = ""
var _ezik_cd: = 0.0
var _duman: CPUParticles3D
var _ates: CPUParticles3D
var _ates_isik: OmniLight3D
var _tek_t: = 0.0
var _kayit_t: = 0.0
var _sil_t: = -1.0
var cam: CamKirilma
var _sars: = Vector2.ZERO
var _sars_h: = Vector2.ZERO
var _sars_dugum: Array = []
var _sars_taban: Array = []
var tampon_dustu: = {"on": false, "arka": false}

static func al(c: Car) -> AracHasar:
	var h: = c.get_node_or_null("Hasar") as AracHasar
	if h == null:
		h = AracHasar.new()
		h.name = "Hasar"
		h.car = c
		h.cam = CamKirilma.new(h)
		c.add_child(h)
	return h

static func varsa(c: Node) -> AracHasar:
	return c.get_node_or_null("Hasar") as AracHasar if c != null else null


func guc() -> float:
	if yanik:
		return 0.0
	var m: = motor / 1000.0
	if m <= 0.0:
		return 0.18

	return 1.0 if m >= 0.15 else lerpf(0.7, 1.0, m / 0.15)


func cekme() -> float:
	return 0.25 * clampf((bolge["sag"] - bolge["sol"]) * 0.22 + (0.0 if bolge["on"] < 0.5 else 0.03 * signf(bolge["sag"] - bolge["sol"] + 0.001)), -0.3, 0.3)


func tekliyor(delta: float) -> bool:
	if motor > 80.0:
		return false
	_tek_t -= delta
	if _tek_t <= - randf_range(0.6, 2.4):
		_tek_t = randf_range(0.15, 0.4)
	return _tek_t > 0.0

func hasarli() -> bool:
	return motor < 999.0 or govde < 999.0 or cam_kirik or yanik



var _son_ms: = 0
func carp(p: Vector3, yon: Vector3, hiz: float, kaynak: Node = null) -> void :
	if yanik or hiz < 4.5:
		return

	var now: = Time.get_ticks_msec()
	if now - _son_ms < 250:
		return
	_son_ms = now
	var zm: = 1.0 - 0.18 * zirh
	var dmg: = pow(hiz - 4.0, 1.45) * 4.6 * zm
	var lp: = car.to_local(p)
	var z: = "on"
	if absf(lp.z) * 0.9 > absf(lp.x):
		z = "on" if lp.z < 0.0 else "arka"
	else:
		z = "sol" if lp.x < 0.0 else "sag"
	motor -= dmg * MOTOR_CARPAN * (1.0 if z == "on" else (0.35 if z == "arka" else 0.55))
	govde = maxf(0.0, govde - dmg)
	bolge[z] = clampf(float(bolge[z]) + dmg / 650.0, 0.0, 1.0)
	if _ezik_cd <= 0.0:
		_ezik_cd = 0.12
		ezik(p, yon, clampf(0.05 + hiz * 0.011, 0.05, 0.3) * zm, 0.55 + hiz * 0.035)

		if z == "on" and hiz > 11.0:
			var d0: = CarModels.def(car.model_id)
			var kp: = car.to_global(Vector3(randf_range(-0.15, 0.15), float(d0["belt"][1][1]) + 0.05, - float(d0["L"]) * 0.3))
			ezik(kp, car.global_basis.y, clampf((hiz - 11.0) * 0.006, 0.02, 0.09) * zm, 0.45)

	cam.darbe(lp, hiz * (1.0 if float(bolge[z]) < 0.55 else 1.3))

	var ly: = (car.global_basis.inverse() * yon).normalized()
	_sars_h += Vector2( - ly.z, ly.x) * clampf(hiz / 20.0, 0.1, 1.4) * 1.3
	if (z == "on" or z == "arka") and not bool(tampon_dustu[z]) and (hiz > 19.0 or float(bolge[z]) > 0.8):
		tampon_dustu[z] = true
		_tampon_dus(z, hiz)
	if not far_kirik and float(bolge["on"]) > 0.5:
		far_kir()
	if not stop_kirik and float(bolge["arka"]) > 0.5:
		stop_kir()
	if car.mode == Car.Mode.PLAYER:
		var cam = car.player.main.get("cam") if car.player != null and car.player.get("main") != null else null
		if cam != null and cam.has_method("shake"):
			cam.shake(clampf(hiz / 25.0, 0.15, 1.0))
		if hiz > 21.0:

			Game.health = maxf(1.0, Game.health - (hiz - 21.0) * 2.2)
			Game.notify.emit("Sert kaza! Yaralandın.")
	if motor <= 0.0 and yangin_t < 0.0:
		yangin_t = YANGIN_SURE
		if car.mode == Car.Mode.PLAYER:
			Game.notify.emit("Motor alev aldı! Hemen arabadan in!")
	_efekt()
	_kaydet_iste()


static var _enkaz: Array = []
static func enkaz(c: Car, p: Vector3, n: Vector3, hiz: float) -> void :
	var adet: = clampi(int((hiz - 6.0) * 0.9), 3, 14)
	var renk: Color = c.body_color
	for k in adet:
		while _enkaz.size() > 60:
			var eski = _enkaz.pop_front()
			if is_instance_valid(eski):
				eski.queue_free()
		var rb: = RigidBody3D.new()
		rb.collision_layer = 0
		rb.collision_mask = 1
		rb.mass = 0.3
		rb.gravity_scale = 1.4
		rb.linear_damp = 0.4
		rb.angular_damp = 1.0
		var tur: = randi() % 3
		var sz: = Vector3(randf_range(0.06, 0.22), randf_range(0.01, 0.04), randf_range(0.05, 0.18))
		var mi: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = sz
		mi.mesh = bm
		var m: = StandardMaterial3D.new()
		match tur:
			0:
				m.albedo_color = renk
				m.metallic = 0.4
				m.roughness = 0.4
			1:
				m.albedo_color = Color(0.85, 0.92, 0.95, 0.7)
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				m.roughness = 0.1
			2:
				m.albedo_color = Color(0.06, 0.06, 0.07)
				m.roughness = 0.8
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rb.add_child(mi)
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		rb.add_child(cs)
		c.get_parent().add_child(rb)
		rb.global_position = p + Vector3(randf_range(-0.3, 0.3), randf_range(0.0, 0.35), randf_range(-0.3, 0.3))
		var yon: = (n * randf_range(1.5, 4.0) + Vector3(randf_range(-2.5, 2.5), randf_range(1.5, 4.0), randf_range(-2.5, 2.5))) * clampf(hiz / 15.0, 0.5, 1.6)
		rb.linear_velocity = yon
		rb.angular_velocity = Vector3(randf_range(-12, 12), randf_range(-12, 12), randf_range(-12, 12))
		_enkaz.append(rb)
		var t: = rb.get_tree().create_timer(25.0)
		t.timeout.connect( func():
			if is_instance_valid(rb):
				rb.queue_free())

func kursun(p: Vector3, d: Vector3) -> void :
	if yanik:
		return
	var lp: = car.to_local(p)
	var on_bolge: = lp.z < -0.6
	motor -= (55.0 if on_bolge else 14.0) * MOTOR_CARPAN
	govde = maxf(0.0, govde - 12.0)
	ezik(p, d.normalized(), 0.025, 0.14)
	if lp.y > 0.75:
		cam.darbe(lp, 0.0, true)
	if motor <= 0.0 and yangin_t < 0.0:
		yangin_t = YANGIN_SURE
	_efekt()
	_kaydet_iste()


func ezik(p: Vector3, yon: Vector3, miktar: float, r: float) -> void :
	for mi in _orgular():
		_ezik_orgu(mi, p, yon, miktar, r)

func _orgular() -> Array:
	var out: Array = []
	var dis: Array = []
	for w in car.get("_wheels"):
		dis.append(w)
	for k in ["_far_mi", "_proxy_mi", "_steer_wheel"]:
		var n = car.get(k)
		if n != null:
			dis.append(n)
	for mi in car.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		if m.mesh == null or not m.is_visible_in_tree():
			continue
		var skip: = false
		var a: Node = m
		while a != null and a != car:
			if a in dis or a is HumanModel or a is CPUParticles3D or a == self or str(a.name).begins_with("Wheel"):
				skip = true
				break
			a = a.get_parent()
		if not skip:
			out.append(m)
	return out


func hz_hazirla(mi: MeshInstance3D) -> void :
	if not mi.has_meta("hz_orj"):
		_ezik_orgu(mi, Vector3(1000000.0, 1000000.0, 1000000.0), Vector3.UP, 0.0, 0.0)


func hz_yeniden(mi: MeshInstance3D) -> void :
	var surfs2: Array = mi.get_meta("hz_arr")
	var am: = ArrayMesh.new()
	var mats2: Array = mi.get_meta("hz_mat")
	var prims2: Array = mi.get_meta("hz_prim")
	for si in surfs2.size():
		am.add_surface_from_arrays(prims2[si], surfs2[si])
		am.surface_set_material(si, mats2[si])
	mi.mesh = am

func _ezik_orgu(mi: MeshInstance3D, p: Vector3, yon: Vector3, miktar: float, r: float) -> void :
	if not mi.has_meta("hz_orj"):
		var src: Mesh = mi.mesh
		var surfs: Array = []
		for s in src.get_surface_count():
			var arr: Array = src.surface_get_arrays(s)
			if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
				return
			surfs.append(arr)
		var mats: Array = []
		for s in src.get_surface_count():
			mats.append(src.surface_get_material(s))
		var prims: Array = []
		for s in src.get_surface_count():
			prims.append(src.surface_get_primitive_type(s) if src is ArrayMesh else Mesh.PRIMITIVE_TRIANGLES)
		mi.set_meta("hz_orj", src)
		mi.set_meta("hz_arr", surfs)
		var ov: Array = []
		for s in surfs:
			ov.append((s[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate())
		mi.set_meta("hz_ov", ov)
		mi.set_meta("hz_mat", mats)
		mi.set_meta("hz_prim", prims)
	var inv: = mi.global_transform.affine_inverse()
	var lp: = inv * p
	var ld: = (inv.basis * yon).normalized()
	var sc: = mi.global_transform.basis.get_scale()
	var lr: = r / maxf(0.01, (sc.x + sc.y + sc.z) / 3.0)
	var lm: = miktar / maxf(0.01, (sc.x + sc.y + sc.z) / 3.0)
	var lmax: = MAX_EZIK / maxf(0.01, (sc.x + sc.y + sc.z) / 3.0)
	var surfs2: Array = mi.get_meta("hz_arr")
	var ov2: Array = mi.get_meta("hz_ov")
	var degisti: = false
	for si in surfs2.size():
		var v: PackedVector3Array = surfs2[si][Mesh.ARRAY_VERTEX]
		var o: PackedVector3Array = ov2[si]
		var rr: = lr * lr
		for i in v.size():
			var dd: = v[i].distance_squared_to(lp)
			if dd >= rr:
				continue
			var k: = 1.0 - sqrt(dd) / lr
			var nv: = v[i] + ld * (lm * k * k * randf_range(0.8, 1.15))
			var off: = nv - o[i]
			if off.length() > lmax:
				nv = o[i] + off.normalized() * lmax
			v[i] = nv
			degisti = true
		surfs2[si][Mesh.ARRAY_VERTEX] = v
	if not degisti:
		return
	hz_yeniden(mi)

func cam_kir() -> void :
	cam_kirik = true
	if cam != null and cam._hazirla():
		cam.hepsini_catlat()
		return
	if _kirik_cam == null:
		_kirik_cam = StandardMaterial3D.new()
		_kirik_cam.albedo_texture = _catlak_doku()
		_kirik_cam.albedo_color = Color(0.85, 0.9, 0.95, 0.62)
		_kirik_cam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_kirik_cam.roughness = 0.35
		_kirik_cam.uv1_triplanar = true
		_kirik_cam.uv1_scale = Vector3(1.6, 1.6, 1.6)
	var glass: = CarModels.shared("glass")
	for mi in car.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		if m.mesh == null:
			continue
		for s in m.mesh.get_surface_count():
			var cur: Material = m.get_surface_override_material(s)
			if cur == null:
				cur = m.mesh.surface_get_material(s)
			if cur == glass or (cur != null and cur.resource_name == "Glass"):
				if not m.has_meta("hz_cam"):
					m.set_meta("hz_cam", {})
				(m.get_meta("hz_cam") as Dictionary)[s] = m.get_surface_override_material(s)
				m.set_surface_override_material(s, _kirik_cam)
	Sfx.play("glass", -6.0 if car.mode == Car.Mode.PLAYER else -14.0, randf_range(0.9, 1.1))

static func _catlak_doku() -> ImageTexture:
	var img: = Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0.25))
	var rng: = RandomNumberGenerator.new()
	rng.seed = 77
	for c in 4:
		var cx: = rng.randi_range(40, 216)
		var cy: = rng.randi_range(40, 216)
		for k in 14:
			var a: = rng.randf() * TAU
			var x: = float(cx)
			var y: = float(cy)
			for st in 70:
				a += rng.randf_range(-0.25, 0.25)
				x += cos(a) * 2.0
				y += sin(a) * 2.0
				if x < 0 or y < 0 or x > 255 or y > 255:
					break
				img.set_pixel(int(x), int(y), Color(1, 1, 1, 1))
		for rr in [10, 22, 36]:
			for t in 90:
				var aa: = t * TAU / 90.0
				var px: = cx + int(cos(aa) * rr + rng.randf_range(-2, 2))
				var py: = cy + int(sin(aa) * rr + rng.randf_range(-2, 2))
				if px >= 0 and py >= 0 and px < 256 and py < 256:
					img.set_pixel(px, py, Color(1, 1, 1, 0.9))
	return ImageTexture.create_from_image(img)

func far_kir() -> void :
	far_kirik = true
	var hm: StandardMaterial3D = car.get("_head_mat")
	if hm != null:
		hm.emission_energy_multiplier = 0.0
		hm.albedo_color = Color(0.25, 0.25, 0.27)
	for b in car.get("_beams"):
		if is_instance_valid(b):
			(b as Node3D).visible = false
	Sfx.play("glass", -12.0, 1.3)

func stop_kir() -> void :
	stop_kirik = true
	var tm: StandardMaterial3D = car.get("_tail_mat")
	if tm != null:
		tm.emission_energy_multiplier = 0.0
		tm.albedo_color = Color(0.2, 0.05, 0.05)


func _efekt() -> void :
	var d: Dictionary = CarModels.def(car.model_id)
	var L: float = d["L"]
	var kaput: = Vector3(0, 0.95, - L * 0.34)
	if motor < DUMAN_BEYAZ and _duman == null:
		_duman = _parcacik(Color(0.9, 0.9, 0.9, 0.5), 0.22, 26, 2.2)
		_duman.position = kaput
		_duman.emitting = true
	if _duman != null:
		var kara: = motor < DUMAN_KARA
		var g: Gradient = _duman.color_ramp
		g.set_color(0, Color(0.12, 0.12, 0.13, 0.75) if kara else Color(0.92, 0.92, 0.92, 0.45))
		g.set_color(1, Color(0.2, 0.2, 0.2, 0.0) if kara else Color(1, 1, 1, 0.0))
		_duman.amount = 40 if kara else 22
	if yangin_t >= 0.0 and _ates == null:
		_ates = _parcacik(Color(1.0, 0.55, 0.1, 0.95), 0.18, 46, 0.7)
		_ates.position = kaput + Vector3(0, -0.1, 0.1)
		var ga: Gradient = _ates.color_ramp
		ga.set_color(0, Color(1.0, 0.85, 0.3, 1.0))
		ga.set_color(1, Color(0.9, 0.15, 0.02, 0.0))
		(_ates.material_override as StandardMaterial3D).emission_enabled = true
		(_ates.material_override as StandardMaterial3D).emission = Color(1.0, 0.45, 0.08)
		(_ates.material_override as StandardMaterial3D).emission_energy_multiplier = 3.0
		_ates.gravity = Vector3(0, 3.5, 0)
		_ates.emitting = true
		_ates_isik = OmniLight3D.new()
		_ates_isik.light_color = Color(1.0, 0.5, 0.15)
		_ates_isik.omni_range = 7.0
		_ates_isik.light_energy = 2.5
		_ates_isik.position = kaput + Vector3(0, 0.4, 0)
		add_child(_ates_isik)

func _parcacik(col: Color, size: float, amount: int, life: float) -> CPUParticles3D:
	var p: = CPUParticles3D.new()
	var sm: = SphereMesh.new()
	sm.radius = size
	sm.height = size * 2.0
	sm.radial_segments = 6
	sm.rings = 3
	p.mesh = sm
	var m: = StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color.WHITE
	p.material_override = m
	p.amount = amount
	p.lifetime = life
	p.local_coords = false
	p.direction = Vector3(0, 1, 0)
	p.spread = 18.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 1.8
	p.gravity = Vector3(0, 1.2, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.35, 0.05, 0.3)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.6
	var curve: = Curve.new()
	curve.add_point(Vector2(0, 0.5))
	curve.add_point(Vector2(1, 2.0))
	p.scale_amount_curve = curve
	var grad: = Gradient.new()
	grad.set_color(0, col)
	grad.set_color(1, Color(col.r, col.g, col.b, 0.0))
	p.color_ramp = grad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	return p

func _process(delta: float) -> void :
	_ezik_cd = maxf(0.0, _ezik_cd - delta)
	_sars_isle(delta)
	if yangin_t >= 0.0 and not yanik:
		yangin_t -= delta
		if _ates_isik != null:
			_ates_isik.light_energy = 2.0 + randf() * 1.6
		if yangin_t <= 0.0:
			patla()
	if _kayit_t > 0.0:
		_kayit_t -= delta
		if _kayit_t <= 0.0:
			kaydet()
	if _sil_t > 0.0:
		_sil_t -= delta
		if _sil_t <= 0.0:
			var pl = car.player
			if anahtar == "" and car.mode != Car.Mode.PLAYER and (pl == null or pl.global_position.distance_to(car.global_position) > 70.0):
				var main = pl.get("main") if pl != null else null
				if main != null:
					(main.cars as Array).erase(car)
				car.queue_free()
			else:
				_sil_t = 30.0

func patla() -> void :
	if yanik:
		return
	yanik = true
	yangin_t = -1.0
	motor = -1000.0
	govde = 0.0
	var p: = car.global_position + Vector3(0, 0.8, 0)
	var pl = car.player
	var main = pl.get("main") if pl != null else null

	var yak: bool = pl != null and pl.global_position.distance_to(p) < 80.0
	if yak:
		Sfx.play("shotgun", 2.0, 0.45)
		Sfx.play("crash", 0.0, 0.7)
	var top: = _parcacik(Color(1.0, 0.6, 0.15, 1.0), 0.6, 60, 1.1)
	top.global_position = p
	top.one_shot = true
	top.explosiveness = 0.95
	top.spread = 180.0
	top.initial_velocity_min = 3.0
	top.initial_velocity_max = 7.0
	top.gravity = Vector3(0, 2.0, 0)
	(top.material_override as StandardMaterial3D).emission_enabled = true
	(top.material_override as StandardMaterial3D).emission = Color(1.0, 0.5, 0.1)
	(top.material_override as StandardMaterial3D).emission_energy_multiplier = 4.0
	top.emitting = true
	var flas: = OmniLight3D.new()
	flas.light_color = Color(1.0, 0.6, 0.2)
	flas.omni_range = 18.0
	flas.light_energy = 9.0
	add_child(flas)
	flas.global_position = p
	var tw: = create_tween()
	tw.tween_property(flas, "light_energy", 0.0, 0.9)
	tw.tween_callback(flas.queue_free)

	if not cam_kirik:
		cam_kir()
	far_kir()
	stop_kir()
	var pm: StandardMaterial3D = car.get("_paint_mat")
	if pm != null:
		pm.albedo_color = Color(0.07, 0.065, 0.06)
		pm.albedo_texture = null
		pm.metallic = 0.0
		pm.roughness = 1.0
	ezik(p + Vector3(0, 0.6, 0), Vector3.DOWN, 0.2, 2.2)
	if _ates != null:
		_ates.amount = 24
	if _duman == null:
		motor = 0.0
		_efekt()
		motor = -1000.0
	var g: Gradient = _duman.color_ramp
	g.set_color(0, Color(0.08, 0.08, 0.08, 0.85))
	car.speed = 0.0

	if main != null and pl.vehicle == car:
		main.exit_vehicle_forced()
		Game.health = maxf(1.0, Game.health - 70.0)
		Game.notify.emit("Araba patladı!")
	elif pl != null:
		var dpl: float = pl.global_position.distance_to(p)
		if dpl < 7.0 and pl.has_method("take_hit"):
			pl.take_hit(car, 55.0 * (1.0 - dpl / 7.0) + 10.0, true)
	if main != null:
		for n in main.npcs:
			if is_instance_valid(n) and n.visible and n.global_position.distance_to(p) < 6.0 and n.has_method("hit_by_car"):
				n.hit_by_car(car, 14.0)
		for o in main.cars:
			if o != car and is_instance_valid(o) and o.global_position.distance_to(p) < 7.5:
				var od: float = o.global_position.distance_to(p)
				AracHasar.al(o).carp(o.global_position + Vector3(0, 0.6, 0), (o.global_position - p).normalized(), 24.0 * (1.0 - od / 7.5) + 6.0, car)
	if car.mode != Car.Mode.PLAYER and anahtar == "":
		car.mode = Car.Mode.PARKED
		_sil_t = 120.0
	_kaydet_iste()



func bedel(tur: String) -> int:
	var f: float = {"super": 2.4, "spor": 1.7, "suv": 1.3, "sedan": 1.0, "hatch": 0.85}.get(car.car_class, 1.0)
	var motor_k: = maxf(0.0, 1000.0 - maxf(motor, 0.0)) * 1.3
	var govde_k: = maxf(0.0, 1000.0 - govde) * 0.9 + (180.0 if cam_kirik else 0.0) + (120.0 if far_kirik else 0.0) + (90.0 if stop_kirik else 0.0)
	var b: = 0.0
	match tur:
		"motor": b = motor_k
		"govde": b = govde_k
		_: b = motor_k + govde_k + (2500.0 if yanik else 0.0)
	return int(round(b * f / 10.0)) * 10

func tamir(tur: String = "hepsi") -> void :
	if tur in ["hepsi", "motor"]:
		motor = 1000.0
		yangin_t = -1.0
		for n in [_duman, _ates, _ates_isik]:
			if n != null and is_instance_valid(n):
				n.queue_free()
		_duman = null
		_ates = null
		_ates_isik = null
	if tur in ["hepsi", "govde"]:
		govde = 1000.0
		for k in bolge:
			bolge[k] = 0.0
		for mi in car.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = mi
			if m.has_meta("hz_orj"):
				m.mesh = m.get_meta("hz_orj")
				for k in ["hz_orj", "hz_arr", "hz_ov", "hz_mat", "hz_prim"]:
					m.remove_meta(k)
			if m.has_meta("hz_cam"):
				var dct: Dictionary = m.get_meta("hz_cam")
				for s in dct:
					m.set_surface_override_material(int(s), dct[s])
				m.remove_meta("hz_cam")
		cam_kirik = false
		if cam != null:
			cam.tamir()
		_tampon_geri()
		if far_kirik:
			var hm: StandardMaterial3D = car.get("_head_mat")
			if hm != null:
				var fresh: = CarModels.head_mat()
				hm.albedo_color = fresh.albedo_color
				hm.emission_energy_multiplier = fresh.emission_energy_multiplier
			car.set("_lights_set", false)
			for b in car.get("_beams"):
				if is_instance_valid(b):
					(b as Node3D).visible = bool(car.get("_night"))
		if stop_kirik:
			var tm: StandardMaterial3D = car.get("_tail_mat")
			var ft: = CarModels.tail_mat()
			if tm != null:
				tm.albedo_color = ft.albedo_color
				tm.emission_energy_multiplier = ft.emission_energy_multiplier
		far_kirik = false
		stop_kirik = false
		if yanik:
			yanik = false
			car.recolor(car.body_color)
			var pm: StandardMaterial3D = car.get("_paint_mat")
			if pm != null:
				pm.roughness = 0.35
				pm.metallic = 0.3
			if anahtar == "1":
				CarMods.apply(car)
	kaydet()

func _kaydet_iste() -> void :
	if anahtar != "":
		_kayit_t = 0.5

func veri() -> Dictionary:
	return {"m": car.model_id, "motor": snappedf(motor, 0.1), "govde": snappedf(govde, 0.1), "bolge": bolge.duplicate(), "cam": cam_kirik, "camlar": cam.veri() if cam != null else {}, "far": far_kirik, 
		"stop": stop_kirik, "yanik": yanik}

func kaydet() -> void :
	if anahtar == "":
		return
	var all: Dictionary = Game.flags.get("arac_hasar", {})
	if hasarli():
		all[anahtar] = veri()
	else:
		all.erase(anahtar)
	Game.flags["arac_hasar"] = all


static func yukle(c: Car, key: String) -> void :
	if c == null:
		return
	var all: Dictionary = Game.flags.get("arac_hasar", {})
	var z: = int(CarMods.mods().get("zirh", 0)) if key == "1" else 0
	if not all.has(key) and z == 0:
		return
	var h: = AracHasar.al(c)
	h.anahtar = key
	h.zirh = z
	if not all.has(key):
		return
	var d: Dictionary = all[key]
	if str(d.get("m", c.model_id)) != c.model_id:
		all.erase(key)
		return
	h.motor = float(d.get("motor", 1000.0))
	h.govde = float(d.get("govde", 1000.0))
	var bd: Dictionary = d.get("bolge", {})
	var cd: Dictionary = CarModels.def(c.model_id)
	var L: float = cd["L"]
	var W: float = cd["W"]
	var noktalar: = {"on": [Vector3(0, 0.7, - L * 0.5), Vector3(0, 0, 1)], "arka": [Vector3(0, 0.75, L * 0.5), Vector3(0, 0, -1)], 
		"sol": [Vector3( - W * 0.5, 0.7, 0), Vector3(1, 0, 0)], "sag": [Vector3(W * 0.5, 0.7, 0), Vector3(-1, 0, 0)]}
	for k in h.bolge:
		var v: = float(bd.get(k, 0.0))
		h.bolge[k] = v
		if v > 0.02:
			var np: Array = noktalar[k]
			h.ezik(c.to_global(np[0]), c.global_basis * (np[1] as Vector3), clampf(v * 0.3, 0.04, 0.28), 0.9 + v * 0.6)
	var cl: Dictionary = d.get("camlar", {})
	if not cl.is_empty() and h.cam._hazirla():
		for k in cl:
			if int(cl[k]) == 1 and h.cam._merkez.has(k):
				h.cam.catlat(k, h.cam._merkez[k])
			elif int(cl[k]) == 2 and h.cam._merkez.has(k):
				h.cam.kir(k, true)
	elif bool(d.get("cam", false)):
		h.cam_kir()
	if bool(d.get("far", false)):
		h.far_kir()
	if bool(d.get("stop", false)):
		h.stop_kir()
	if bool(d.get("yanik", false)):
		h.yanik = false
		h.patla_sessiz()
	h._efekt()

func patla_sessiz() -> void :
	yanik = true
	motor = -1000.0
	var pm: StandardMaterial3D = car.get("_paint_mat")
	if pm != null:
		pm.albedo_color = Color(0.07, 0.065, 0.06)
		pm.albedo_texture = null
		pm.roughness = 1.0
	if not cam_kirik:
		cam_kir()
	far_kir()
	stop_kir()




func _sars_isle(delta: float) -> void :
	if _sars_h.length_squared() < 1e-07 and _sars.length_squared() < 1e-07:
		if not _sars_dugum.is_empty():
			_sars_uygula(Vector2.ZERO)
			_sars_dugum.clear()
			_sars_taban.clear()
		return
	if _sars_dugum.is_empty():
		for k in ["_body_mi", "_steer_wheel"]:
			var n = car.get(k)
			if n != null and is_instance_valid(n):
				var nd: Node3D = n if k == "_body_mi" else (n as Node3D).get_parent()
				_sars_dugum.append(nd)
		var hol: = car.get_node_or_null("SinematikGovde")
		if hol != null:
			_sars_dugum.append(hol)
		for c in car.get_children():
			if c is HumanModel:
				_sars_dugum.append(c)
		for nd in _sars_dugum:
			_sars_taban.append((nd as Node3D).transform)

	var kalan: = minf(delta, 0.25)
	while kalan > 0.0:
		var dt: = minf(kalan, 1.0 / 120.0)
		kalan -= dt
		var acc: = - _sars * 260.0 - _sars_h * 13.0
		_sars_h += acc * dt
		_sars += _sars_h * dt
	_sars = _sars.limit_length(0.09)
	if _sars.length_squared() < 1e-07 and _sars_h.length_squared() < 1e-06:
		_sars = Vector2.ZERO
		_sars_h = Vector2.ZERO
	_sars_uygula(_sars)

func _sars_uygula(a: Vector2) -> void :
	var rot: = Basis(Vector3.RIGHT, a.x) * Basis(Vector3.BACK, a.y)
	for i in _sars_dugum.size():
		var nd: Node3D = _sars_dugum[i]
		if not is_instance_valid(nd):
			continue
		var t0: Transform3D = _sars_taban[i]
		nd.transform = Transform3D(rot * t0.basis, rot * t0.origin)


func _tampon_dus(z: String, hiz: float) -> void :
	var d: = CarModels.def(car.model_id)
	var L: float = d["L"]
	var W: float = d["W"]
	var gc: float = d["gc"]
	var on: = z == "on"
	var krom: bool = d.get("chrome_bumper", false)
	var rb: = RigidBody3D.new()
	rb.collision_layer = 0
	rb.collision_mask = 1
	rb.mass = 6.0
	var sz: = Vector3(W * 0.86, 0.15, 0.1)
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	var m: = StandardMaterial3D.new()
	if krom:
		m.albedo_color = Color(0.82, 0.84, 0.86)
		m.metallic = 0.95
		m.roughness = 0.12
	else:
		m.albedo_color = car.body_color
		m.metallic = 0.4
		m.roughness = 0.35
	mi.material_override = m
	rb.add_child(mi)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	rb.add_child(cs)
	car.get_parent().add_child(rb)
	var lp: = Vector3(0, gc + 0.2, ( - L * 0.5 - 0.06) if on else (L * 0.5 + 0.06))
	rb.global_transform = Transform3D(car.global_basis, car.to_global(lp))
	var dis: = car.global_basis * Vector3(0, 0, -1.0 if on else 1.0)
	rb.linear_velocity = car.velocity * 0.6 + dis * clampf(hiz * 0.15, 1.0, 4.0) + Vector3(0, randf_range(1.5, 3.0), 0)
	rb.angular_velocity = Vector3(randf_range(-4, 4), randf_range(-6, 6), randf_range(-4, 4))
	var t: = rb.get_tree().create_timer(30.0)
	t.timeout.connect( func():
		if is_instance_valid(rb):
			rb.queue_free())

	ezik(car.to_global(Vector3(0, gc + 0.2, ( - L * 0.5) if on else (L * 0.5))), dis * -1.0, 0.07, 0.7)
	Sfx.play("glass", -10.0, 0.6)

func _tampon_geri() -> void :
	tampon_dustu = {"on": false, "arka": false}
