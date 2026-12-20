class_name CamKirilma
extends RefCounted




const PENCERE: = ["on", "arka", "sol_on", "sol_arka", "sag_on", "sag_arka"]

var hasar
var durum: = {}
var _ucgen: = {}
var _merkez: = {}
var _normal: = {}
var _catlak: = {}
var _hazir: = false
var _cam_si: = -1

static var _ag_doku: ImageTexture
static var _kirinti_mat: StandardMaterial3D

func _init(h) -> void :
	hasar = h
	for k in PENCERE:
		durum[k] = 0

func _govde() -> MeshInstance3D:
	var mi: MeshInstance3D = hasar.car.get("_body_mi")
	if mi == null or not is_instance_valid(mi) or mi.mesh == null or not mi.is_visible_in_tree():
		return null
	return mi

func _diziler(mi: MeshInstance3D) -> Array:
	if mi.has_meta("hz_arr"):
		return mi.get_meta("hz_arr")
	var out: = []
	for s in mi.mesh.get_surface_count():
		out.append(mi.mesh.surface_get_arrays(s))
	return out

func _hazirla() -> bool:
	if _hazir:
		return _cam_si >= 0
	_hazir = true
	var mi: = _govde()
	if mi == null:
		return false
	var glass: = CarModels.shared("glass")
	for s in mi.mesh.get_surface_count():
		var m: Material = mi.get_surface_override_material(s)
		if m == null:
			m = mi.mesh.surface_get_material(s)
		if m == glass:
			_cam_si = s
			break
	if _cam_si < 0:
		return false
	var arr: Array = _diziler(mi)[_cam_si]
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var tn: int = (ix.size() if ix.size() > 0 else vs.size()) / 3
	var d: = CarModels.def(hasar.car.model_id)
	var cab: Array = d["cabin"]
	var L: float = d["L"]
	var zmid: = - L * 0.5 + L * (float(cab[1]) + float(cab[2])) * 0.5
	var topla: = {}
	for k in PENCERE:
		topla[k] = [PackedInt32Array(), Vector3.ZERO, Vector3.ZERO, 0]
	for t in tn:
		var a: = vs[ix[t * 3] if ix.size() > 0 else t * 3]
		var b: = vs[ix[t * 3 + 1] if ix.size() > 0 else t * 3 + 1]
		var c: = vs[ix[t * 3 + 2] if ix.size() > 0 else t * 3 + 2]
		var n: = (c - a).cross(b - a)
		if n.length_squared() < 1e-10:
			continue
		n = n.normalized()
		var m: = (a + b + c) / 3.0
		var k: String
		if absf(n.z) > 0.55 and absf(m.x) < 0.75:
			k = "on" if m.z < zmid else "arka"
		else:
			k = ("sol_" if m.x < 0.0 else "sag_") + ("on" if m.z < zmid else "arka")
		var e: Array = topla[k]
		var pa: PackedInt32Array = e[0]
		pa.append(t)
		e[0] = pa
		e[1] = (e[1] as Vector3) + m
		e[2] = (e[2] as Vector3) + n
		e[3] = int(e[3]) + 1
	for k in PENCERE:
		var e: Array = topla[k]
		if int(e[3]) == 0:
			durum[k] = 2
			continue
		_ucgen[k] = e[0]
		_merkez[k] = (e[1] as Vector3) / float(e[3])
		_normal[k] = ((e[2] as Vector3) / float(e[3])).normalized()
	return true


func darbe(lp: Vector3, hiz: float, kursun: = false) -> void :
	if not _hazirla():
		return
	for k in PENCERE:
		if int(durum[k]) >= 2 or not _merkez.has(k):
			continue
		var dist: float = (_merkez[k] as Vector3).distance_to(lp)

		if (k == "on" and lp.z < (_merkez[k] as Vector3).z) or (k == "arka" and lp.z > (_merkez[k] as Vector3).z):
			dist = maxf(0.0, dist - 0.8)
		var menzil: = 0.9 if kursun else clampf(0.8 + hiz * 0.05, 1.0, 2.4)
		if dist > menzil:
			continue
		var oran: = dist / menzil
		var guc: = (1.0 - oran * oran) * (1.0 if kursun else hiz / 16.0)
		if kursun:
			if int(durum[k]) == 1:
				kir(k)
			else:
				catlat(k, lp)
			return
		if guc > 0.95 or (int(durum[k]) == 1 and guc > 0.55):
			kir(k)
		elif guc > 0.35 and randf() < 0.85:
			catlat(k, lp)


func hepsini_catlat() -> void :
	if not _hazirla():
		return
	for k in PENCERE:
		if int(durum[k]) == 0 and _merkez.has(k):
			catlat(k, _merkez[k] + Vector3(randf_range(-0.2, 0.2), randf_range(-0.1, 0.1), 0))

func catlat(k: String, lp: Vector3) -> void :
	if int(durum[k]) >= 1:
		return
	var mi: = _govde()
	if mi == null:
		return
	durum[k] = 1
	hasar.cam_kirik = true
	var arr: Array = _diziler(mi)[_cam_si]
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var n: Vector3 = _normal[k]

	var u: = n.cross(Vector3.UP)
	if u.length_squared() < 0.01:
		u = n.cross(Vector3.RIGHT)
	u = u.normalized()
	var v: = n.cross(u).normalized()
	var mrk: = lp - n * (lp - (_merkez[k] as Vector3)).dot(n)
	var olcek: = 1.0 / (2.0 * randf_range(0.45, 0.7))
	var pv: = PackedVector3Array()
	var pn: = PackedVector3Array()
	var puv: = PackedVector2Array()
	for t in (_ucgen[k] as PackedInt32Array):
		for j in 3:
			var p: = vs[ix[t * 3 + j] if ix.size() > 0 else t * 3 + j]
			var d: = p - mrk
			pv.append(p + n * 0.004)
			pn.append(n)
			puv.append(Vector2(0.5 + d.dot(u) * olcek, 0.5 + d.dot(v) * olcek))
	var a: = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = pv
	a[Mesh.ARRAY_NORMAL] = pn
	a[Mesh.ARRAY_TEX_UV] = puv
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var ov: = MeshInstance3D.new()
	ov.mesh = am
	ov.material_override = _ag_mat()
	ov.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ov.name = "Catlak_" + k
	mi.add_child(ov)
	_catlak[k] = ov
	Sfx.play("glass", -8.0 if hasar.car.mode == Car.Mode.PLAYER else -16.0, randf_range(1.05, 1.25))

func kir(k: String, sessiz: = false) -> void :
	if int(durum[k]) >= 2:
		return
	var mi: = _govde()
	if mi == null:
		return
	durum[k] = 2
	hasar.cam_kirik = true
	if _catlak.has(k) and is_instance_valid(_catlak[k]):
		(_catlak[k] as Node).queue_free()
	_catlak.erase(k)

	hasar.hz_hazirla(mi)
	var surfs: Array = mi.get_meta("hz_arr")
	var arr: Array = surfs[_cam_si]
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if ix.size() == 0:
		for i in vs.size():
			ix.append(i)
	var sil: = {}
	for t in (_ucgen[k] as PackedInt32Array):
		sil[t] = true
	var yeni: = PackedInt32Array()
	for t in ix.size() / 3:
		if sil.has(t):
			yeni.append_array([ix[t * 3], ix[t * 3], ix[t * 3]])
		else:
			yeni.append_array([ix[t * 3], ix[t * 3 + 1], ix[t * 3 + 2]])
	arr[Mesh.ARRAY_INDEX] = yeni
	surfs[_cam_si] = arr
	hasar.hz_yeniden(mi)
	if sessiz:
		return
	_sac(mi, k)
	Sfx.play("glass", -3.0 if hasar.car.mode == Car.Mode.PLAYER else -10.0, randf_range(0.8, 0.95))


func _sac(mi: MeshInstance3D, k: String) -> void :
	var car: Car = hasar.car
	var gp: = mi.global_transform * (_merkez[k] as Vector3)
	var gn: = (mi.global_transform.basis * (_normal[k] as Vector3)).normalized()
	var root: Node = car.get_parent()

	var p: = CPUParticles3D.new()
	var qm: = QuadMesh.new()
	qm.size = Vector2(0.035, 0.035)
	p.mesh = qm
	p.material_override = _kirinti()
	p.amount = 70
	p.lifetime = 1.1
	p.one_shot = true
	p.explosiveness = 0.95
	p.direction = gn
	p.spread = 70.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 4.5
	p.gravity = Vector3(0, -9.8, 0)
	p.angular_velocity_min = -720
	p.angular_velocity_max = 720
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.3
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.3
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(p)
	p.global_position = gp
	p.emitting = true
	var tm: = root.get_tree().create_timer(2.5)
	tm.timeout.connect( func():
		if is_instance_valid(p):
			p.queue_free())

	for i in 8:
		var rb: = RigidBody3D.new()
		rb.collision_layer = 0
		rb.collision_mask = 1
		rb.mass = 0.05
		var sz: = Vector3(randf_range(0.04, 0.13), 0.006, randf_range(0.03, 0.1))
		var m3: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = sz
		m3.mesh = bm
		m3.material_override = _kirinti()
		m3.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rb.add_child(m3)
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		rb.add_child(cs)
		root.add_child(rb)
		rb.global_position = gp + Vector3(randf_range(-0.3, 0.3), randf_range(-0.15, 0.15), randf_range(-0.3, 0.3))
		rb.linear_velocity = gn * randf_range(1.0, 3.0) + Vector3(randf_range(-1.5, 1.5), randf_range(0.5, 2.5), randf_range(-1.5, 1.5))
		rb.angular_velocity = Vector3(randf_range(-15, 15), randf_range(-15, 15), randf_range(-15, 15))
		var t2: = root.get_tree().create_timer(20.0)
		t2.timeout.connect( func():
			if is_instance_valid(rb):
				rb.queue_free())

	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var kq: = QuadMesh.new()
	kq.size = Vector2(0.014, 0.014)
	kq.orientation = PlaneMesh.FACE_Y
	mm.mesh = kq
	mm.instance_count = 90
	var yer: = car.global_position.y + 0.012
	var dis: = gp + gn * 0.35
	for i in 90:
		var r: = randf() * 0.9
		var a: = randf() * TAU
		var pos: = Vector3(dis.x + cos(a) * r, yer + randf() * 0.004, dis.z + sin(a) * r)
		var tr: = Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(0.5, 1.6)), pos)
		mm.set_instance_transform(i, tr)
	var mmi: = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = _kirinti()
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mmi)
	var t3: = root.get_tree().create_timer(40.0)
	t3.timeout.connect( func():
		if is_instance_valid(mmi):
			mmi.queue_free())


func tamir() -> void :
	for k in _catlak:
		if is_instance_valid(_catlak[k]):
			(_catlak[k] as Node).queue_free()
	_catlak.clear()
	for k in PENCERE:
		if _merkez.has(k):
			durum[k] = 0
	_hazir = false
	_cam_si = -1

func veri() -> Dictionary:
	return durum.duplicate()

static func _ag_mat() -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_texture = _ag()
	m.albedo_color = Color(0.92, 0.95, 1.0, 1.0)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.15
	m.metallic_specular = 0.8
	m.texture_repeat = false
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func _kirinti() -> StandardMaterial3D:
	if _kirinti_mat == null:
		_kirinti_mat = StandardMaterial3D.new()
		_kirinti_mat.albedo_color = Color(0.8, 0.9, 0.95, 0.75)
		_kirinti_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_kirinti_mat.roughness = 0.05
		_kirinti_mat.metallic = 0.3
		_kirinti_mat.emission_enabled = true
		_kirinti_mat.emission = Color(0.12, 0.14, 0.16)
		_kirinti_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _kirinti_mat


static func _ag() -> ImageTexture:
	if _ag_doku != null:
		return _ag_doku
	var N: = 512
	var img: = Image.create(N, N, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0.0))
	var rng: = RandomNumberGenerator.new()
	rng.seed = 4242
	var c: = Vector2(N * 0.5, N * 0.5)
	var nokta: = func(x: float, y: float, al: float) -> void :
		var ix: = int(x)
		var iy: = int(y)
		if ix < 0 or iy < 0 or ix >= N or iy >= N:
			return
		for ox in [0, 1, -1]:
			for oy in [0, 1, -1]:
				var jx: int = ix + ox
				var jy: int = iy + oy
				if jx < 0 or jy < 0 or jx >= N or jy >= N:
					continue
				var a2: float = al if (ox == 0 and oy == 0) else al * 0.55
				var cur: = img.get_pixel(jx, jy)
				img.set_pixel(jx, jy, Color(1, 1, 1, maxf(cur.a, a2)))

	var isinlar: Array = []
	var ana: = rng.randi_range(14, 20)
	for i in ana:
		isinlar.append([c.x, c.y, TAU * i / ana + rng.randf_range(-0.12, 0.12), rng.randf_range(150, 250), 0.95])
	while not isinlar.is_empty():
		var r: Array = isinlar.pop_back()
		var x: float = r[0]
		var y: float = r[1]
		var a: float = r[2]
		var boy: float = r[3]
		var al: float = r[4]
		var adim: = 0.0
		while adim < boy:
			a += rng.randf_range(-0.09, 0.09)
			x += cos(a) * 1.5
			y += sin(a) * 1.5
			adim += 1.5
			var k: = al * (1.0 - adim / boy * 0.6)
			nokta.call(x, y, k)
			nokta.call(x + 1, y, k * 0.6)
			if rng.randf() < 0.006 and al > 0.4:
				isinlar.append([x, y, a + rng.randf_range(-0.9, 0.9), boy * 0.35, al * 0.7])

	for rr in [16.0, 34.0, 58.0, 88.0, 122.0]:
		var adet: int = int(float(rr) * 4.0)
		var ofs: = rng.randf_range(-3, 3)
		for t in adet:
			if rng.randf() < 0.12:
				continue
			var aa: = TAU * t / adet
			var rj: float = rr + ofs + sin(aa * 7.0 + rr) * rr * 0.06
			nokta.call(c.x + cos(aa) * rj, c.y + sin(aa) * rj, 0.75 * (1.0 - float(rr) / 200.0))

	for y in N:
		for x in N:
			var dd: = Vector2(x, y).distance_to(c) / (N * 0.5)
			if dd < 1.0:
				var cur2: = img.get_pixel(x, y)
				var bug: = (1.0 - dd) * 0.22 * rng.randf_range(0.7, 1.0)
				if cur2.a < bug:
					img.set_pixel(x, y, Color(0.92, 0.95, 1.0, bug))

	for t in 1600:
		var rr2: = pow(rng.randf(), 2.0) * 22.0
		var aa2: = rng.randf() * TAU
		nokta.call(c.x + cos(aa2) * rr2, c.y + sin(aa2) * rr2, rng.randf_range(0.4, 0.9))
	img.generate_mipmaps()
	_ag_doku = ImageTexture.create_from_image(img)
	return _ag_doku
