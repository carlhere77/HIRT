class_name WeaponModels
extends RefCounted





static var _cache: Dictionary = {}
static var _mats: Dictionary = {}

static func mat(key: String) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m: = StandardMaterial3D.new()
	match key:
		"steel":
			m.albedo_color = Color(0.78, 0.8, 0.83);m.metallic = 0.95;m.roughness = 0.18
		"blade":
			m.albedo_color = Color(0.62, 0.64, 0.67);m.metallic = 0.9;m.roughness = 0.35
		"blued":
			m.albedo_color = Color(0.09, 0.095, 0.11);m.metallic = 0.75;m.roughness = 0.38
		"polymer":
			m.albedo_color = Color(0.06, 0.06, 0.065);m.metallic = 0.0;m.roughness = 0.72
		"rubber":
			m.albedo_color = Color(0.035, 0.035, 0.04);m.metallic = 0.0;m.roughness = 0.95
		"wood":
			m.albedo_color = Color(0.36, 0.2, 0.1);m.metallic = 0.0;m.roughness = 0.42
		"wood_dark":
			m.albedo_color = Color(0.22, 0.12, 0.06);m.metallic = 0.0;m.roughness = 0.5
		"nickel":
			m.albedo_color = Color(0.7, 0.71, 0.72);m.metallic = 0.92;m.roughness = 0.22
		"brass":
			m.albedo_color = Color(0.85, 0.66, 0.3);m.metallic = 0.9;m.roughness = 0.3
		"sight":
			m.albedo_color = Color(0.9, 1.0, 0.6);m.emission_enabled = true;m.emission = Color(0.6, 1.0, 0.3);m.emission_energy_multiplier = 0.6
		"handle_knife":
			m.albedo_color = Color(0.12, 0.07, 0.04);m.roughness = 0.8
		"bat":
			m.albedo_color = Color(0.68, 0.5, 0.3);m.roughness = 0.55
		"tape":
			m.albedo_color = Color(0.08, 0.08, 0.09);m.roughness = 0.9
		"tool_red":
			m.albedo_color = Color(0.72, 0.1, 0.08);m.roughness = 0.55
		"tool_yellow":
			m.albedo_color = Color(0.92, 0.7, 0.08);m.roughness = 0.5
		"tool_blue":
			m.albedo_color = Color(0.12, 0.28, 0.62);m.roughness = 0.5
		"chrome":
			m.albedo_color = Color(0.82, 0.84, 0.86);m.metallic = 0.95;m.roughness = 0.15
		"bristle":
			m.albedo_color = Color(0.55, 0.42, 0.2);m.roughness = 1.0
		"oil_jug":
			m.albedo_color = Color(0.95, 0.78, 0.1);m.roughness = 0.4
		"tan":
			m.albedo_color = Color(0.55, 0.47, 0.33); m.metallic = 0.0; m.roughness = 0.7
		"lens":
			m.albedo_color = Color(0.05, 0.12, 0.16); m.metallic = 0.6; m.roughness = 0.05
		"steel_dark":
			m.albedo_color = Color(0.25, 0.26, 0.28); m.metallic = 0.9; m.roughness = 0.3
		"hose":
			m.albedo_color = Color(0.1, 0.1, 0.11);m.roughness = 0.8
		_:
			m.albedo_color = Color(0.5, 0.5, 0.5)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats[key] = m
	return m


static func _extrude(sts: Dictionary, key: String, poly: PackedVector2Array, t: float, xform: Transform3D = Transform3D.IDENTITY, bevel: float = 0.0) -> void :
	var st: SurfaceTool = _st(sts, key + "#x")
	var idx: = Geometry2D.triangulate_polygon(poly)
	if idx.is_empty():
		return
	var h: = t * 0.5
	var inner: = poly
	if bevel > 0.0:
		var off: = Geometry2D.offset_polygon(poly, - bevel)
		if not off.is_empty() and off[0].size() >= 3:
			inner = off[0]
	var iidx: = Geometry2D.triangulate_polygon(inner)
	if iidx.is_empty():
		inner = poly
		iidx = idx

	for side in [-1.0, 1.0]:
		var n: Vector3 = xform.basis * Vector3(side, 0, 0)
		var cap: = inner
		var cidx: = iidx
		for k in range(0, cidx.size(), 3):
			var tri: = [cidx[k], cidx[k + 1], cidx[k + 2]]
			if side < 0:
				tri = [cidx[k], cidx[k + 2], cidx[k + 1]]
			for vi in tri:
				var p2: Vector2 = cap[vi]
				st.set_normal(n.normalized())
				st.add_vertex(xform * Vector3(side * h, p2.y, p2.x))

	var w: = poly.size()
	var sgn: = 1.0 if Geometry2D.is_polygon_clockwise(poly) else -1.0
	var hs: = h * (0.6 if inner != poly else 1.0)
	for i in w:
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % w]
		var e: = b - a
		var nrm2: = Vector2(e.y, - e.x).normalized() * - sgn
		var n3: Vector3 = (xform.basis * Vector3(0, nrm2.y, nrm2.x)).normalized()
		var q: = [Vector3( - hs, a.y, a.x), Vector3(hs, a.y, a.x), Vector3(hs, b.y, b.x), Vector3( - hs, b.y, b.x)]
		var order: = [0, 1, 2, 0, 2, 3] if sgn > 0 else [0, 2, 1, 0, 3, 2]
		for oi in order:
			st.set_normal(n3)
			st.add_vertex(xform * q[oi])
	if inner != poly:

		for side in [-1.0, 1.0]:
			for i in w:
				var a2: Vector2 = poly[i]
				var b2: Vector2 = poly[(i + 1) % w]
				var ia: = _nearest(inner, a2)
				var ib: = _nearest(inner, b2)
				var e2: = b2 - a2
				var nrm: = Vector2(e2.y, - e2.x).normalized() * - sgn
				var nn: Vector3 = (xform.basis * Vector3(side * 0.7, nrm.y, nrm.x)).normalized()
				var v: = [Vector3(side * hs, a2.y, a2.x), Vector3(side * hs, b2.y, b2.x), Vector3(side * h, ib.y, ib.x), Vector3(side * h, ia.y, ia.x)]
				var ord: = [0, 1, 2, 0, 2, 3]
				if (side > 0) != (sgn > 0):
					ord = [0, 2, 1, 0, 3, 2]
				for oi in ord:
					st.set_normal(nn)
					st.add_vertex(xform * v[oi])

static func _nearest(pts: PackedVector2Array, p: Vector2) -> Vector2:
	var best: = pts[0]
	var bd: = 1000000000.0
	for q in pts:
		var d: = q.distance_squared_to(p)
		if d < bd:
			bd = d
			best = q
	return best

static func _st(sts: Dictionary, key: String) -> SurfaceTool:
	if not sts.has(key):
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		sts[key] = st
	return sts[key]

static func _prim(sts: Dictionary, key: String, mesh: Mesh, xf: Transform3D) -> void :
	_st(sts, key).append_from(mesh, 0, xf)

static func _box(sts: Dictionary, key: String, size: Vector3, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> void :
	var b: = BoxMesh.new()
	b.size = size
	_prim(sts, key, b, Transform3D(Basis.from_euler(rot), pos))


static func _tube(sts: Dictionary, key: String, r: float, length: float, center: Vector3, seg: int = 12, r2: float = -1.0) -> void :
	var c: = CylinderMesh.new()
	c.top_radius = r if r2 < 0.0 else r2
	c.bottom_radius = r
	c.height = length
	c.radial_segments = seg
	c.rings = 1
	_prim(sts, key, c, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), center))

static func _commit(sts: Dictionary) -> ArrayMesh:
	var am: = ArrayMesh.new()
	var keys: = sts.keys()
	keys.sort()
	for k in keys:
		var st: SurfaceTool = sts[k]
		st.commit(am)
		am.surface_set_material(am.get_surface_count() - 1, mat(str(k).get_slice("#", 0)))
	return am

static func P(arr: Array) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for a in arr:
		out.append(Vector2(a[0], a[1]))
	return out


static func get_model(id: String) -> Dictionary:
	if _cache.has(id):
		return _cache[id]
	var sts: = {}
	var muz: = Vector3.INF
	var frame: = "gun"
	match id:
		"bicak":
			frame = "melee"
			_knife(sts)
		"sopa":
			frame = "melee"
			_bat(sts)
		"cop":
			frame = "melee"
			_baton(sts)
		"tabanca":
			muz = _pistol(sts)
		"altipatlar":
			muz = _revolver(sts)
		"pompali":
			muz = _shotgun(sts)
		"tarama":
			muz = _smg(sts)
		"mpt55", "bora", "piyade":
			var am: ArrayMesh = load("res://assets/models/silah/%s.res" % id)
			for si in am.get_surface_count():
				am.surface_set_material(si, mat(am.surface_get_name(si)))
			var mz: Dictionary = {"mpt55": Vector3(0, 0.07, 0.52), "bora": Vector3(0, 0.065, 0.95), "piyade": Vector3(0, 0.068, 0.74)}
			var dg: = { "mesh": am, "muzzle": mz[id], "frame": "gun" }
			_cache[id] = dg
			return dg
		"anahtar", "cekic", "supurge", "tornavida", "zimpara", "kaynak", "yag_bidonu", "bijon", "boya_tab":

			var dm: = {"mesh": Props.get_mesh("tool_" + id), "muzzle": Vector3.INF, "frame": "gun" if id in ["bijon", "boya_tab"] else "melee"}
			_cache[id] = dm
			return dm
		_:
			return {}
	var d: = {"mesh": _commit(sts), "muzzle": muz, "frame": frame}
	_cache[id] = d
	return d



static func _knife(sts: Dictionary) -> void :

	var xf: = Transform3D.IDENTITY

	_extrude(sts, "handle_knife", P([[-0.013, 0.05], [0.012, 0.05], [0.015, 0.035], [0.011, 0.025], [0.015, 0.012], [0.011, 0.0], [0.015, -0.012], [0.012, -0.025], [0.015, -0.04], 
		[0.013, -0.05], [-0.013, -0.05], [-0.015, -0.03], [-0.014, 0.0], [-0.015, 0.03]]), 0.024, xf, 0.003)
	_box(sts, "tape", Vector3(0.026, 0.004, 0.03), Vector3(0, 0.02, 0))
	_box(sts, "tape", Vector3(0.026, 0.004, 0.03), Vector3(0, -0.02, 0))

	_extrude(sts, "steel", P([[-0.014, 0.05], [0.013, 0.05], [0.011, 0.062], [-0.011, 0.062]]), 0.022, xf, 0.002)
	_extrude(sts, "blued", P([[-0.022, -0.05], [0.026, -0.05], [0.028, -0.057], [-0.024, -0.057]]), 0.02, xf, 0.002)

	var blade: = P([[-0.008, -0.057], [0.014, -0.057], [0.016, -0.12], [0.014, -0.17], [0.006, -0.205], [-0.003, -0.222], [-0.006, -0.2], [-0.002, -0.185], [-0.009, -0.17], [-0.009, -0.06]])
	_extrude(sts, "blade", blade, 0.0045, xf, 0.0012)
	var edge: = P([[0.011, -0.065], [0.0165, -0.065], [0.0175, -0.12], [0.0155, -0.172], [0.007, -0.208], [-0.002, -0.224], [0.001, -0.205], [0.008, -0.17], [0.0105, -0.12]])
	_extrude(sts, "steel", edge, 0.0018, xf)

	_box(sts, "blued", Vector3(0.0048, 0.07, 0.003), Vector3(0, -0.11, -0.004))


static func _bat(sts: Dictionary) -> void :
	var c: = CylinderMesh.new()
	c.top_radius = 0.016
	c.bottom_radius = 0.037
	c.height = 0.62
	c.radial_segments = 14
	_prim(sts, "bat", c, Transform3D(Basis.IDENTITY, Vector3(0, -0.36, 0)))
	var s: = SphereMesh.new()
	s.radius = 0.037
	s.height = 0.05
	s.radial_segments = 14
	s.rings = 6
	_prim(sts, "bat", s, Transform3D(Basis.IDENTITY, Vector3(0, -0.672, 0)))
	var g: = CylinderMesh.new()
	g.top_radius = 0.018
	g.bottom_radius = 0.017
	g.height = 0.16
	g.radial_segments = 12
	_prim(sts, "tape", g, Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0)))
	var k: = CylinderMesh.new()
	k.top_radius = 0.026
	k.bottom_radius = 0.026
	k.height = 0.018
	k.radial_segments = 12
	_prim(sts, "bat", k, Transform3D(Basis.IDENTITY, Vector3(0, 0.085, 0)))

static func _baton(sts: Dictionary) -> void :
	var c: = CylinderMesh.new()
	c.top_radius = 0.017
	c.bottom_radius = 0.02
	c.height = 0.58
	c.radial_segments = 12
	_prim(sts, "polymer", c, Transform3D(Basis.IDENTITY, Vector3(0, -0.25, 0)))
	var h: = CylinderMesh.new()
	h.top_radius = 0.021
	h.bottom_radius = 0.021
	h.height = 0.13
	h.radial_segments = 12
	_prim(sts, "rubber", h, Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 0)))



static func _pistol(sts: Dictionary) -> Vector3:
	var bore_y: = 0.062

	_extrude(sts, "blued", P([[-0.06, 0.046], [0.125, 0.046], [0.128, 0.05], [0.128, 0.074], [0.118, 0.081], [-0.052, 0.081], [-0.06, 0.074]]), 0.026, Transform3D.IDENTITY, 0.003)
	for k in 7:
		_box(sts, "polymer", Vector3(0.0265, 0.022, 0.0025), Vector3(0, 0.064, -0.05 + k * 0.006))
	_box(sts, "polymer", Vector3(0.0262, 0.012, 0.03), Vector3(0.0, 0.07, 0.03))

	_tube(sts, "steel", 0.0062, 0.012, Vector3(0, bore_y, 0.126), 12)
	_tube(sts, "polymer", 0.0042, 0.013, Vector3(0, bore_y, 0.127), 10)

	_extrude(sts, "polymer", P([[-0.045, 0.026], [0.118, 0.026], [0.12, 0.046], [-0.05, 0.046]]), 0.024, Transform3D.IDENTITY, 0.002)
	_box(sts, "polymer", Vector3(0.022, 0.008, 0.05), Vector3(0, 0.022, 0.085))

	var grip: = Transform3D(Basis(Vector3.RIGHT, 0.32), Vector3(0, 0.0, -0.022))
	_extrude(sts, "polymer", P([[-0.024, 0.03], [0.022, 0.03], [0.019, -0.01], [0.022, -0.05], [0.018, -0.08], [-0.028, -0.08], [-0.03, -0.04], [-0.026, 0.0]]), 0.03, grip, 0.004)
	for k in 5:
		_box(sts, "rubber", Vector3(0.0312, 0.004, 0.034), grip * Vector3(0, -0.06 + k * 0.016, -0.003))

	_extrude(sts, "polymer", P([[0.0, 0.028], [0.05, 0.028], [0.054, 0.012], [0.05, -0.008], [0.04, -0.012], [0.004, -0.012], [0.004, -0.006], [0.038, -0.006], [0.045, 0.006], [0.045, 0.016], [0.04, 0.022], [0.006, 0.022]]), 0.012)
	_extrude(sts, "blued", P([[0.016, 0.026], [0.022, 0.026], [0.024, 0.01], [0.019, -0.002], [0.016, 0.004]]), 0.006)

	_box(sts, "blued", Vector3(0.006, 0.008, 0.008), Vector3(0, 0.085, 0.114))
	_box(sts, "sight", Vector3(0.0025, 0.0025, 0.001), Vector3(0, 0.087, 0.1185))
	_extrude(sts, "blued", P([[-0.056, 0.081], [-0.044, 0.081], [-0.044, 0.09], [-0.056, 0.09]]), 0.022)
	_box(sts, "polymer", Vector3(0.006, 0.01, 0.014), Vector3(0, 0.086, -0.05))
	return Vector3(0, bore_y, 0.135)


static func _revolver(sts: Dictionary) -> Vector3:
	var bore_y: = 0.066
	_extrude(sts, "blued", P([[-0.05, 0.04], [0.03, 0.04], [0.035, 0.05], [0.035, 0.088], [-0.03, 0.092], [-0.055, 0.075]]), 0.024, Transform3D.IDENTITY, 0.003)

	_tube(sts, "nickel", 0.024, 0.045, Vector3(0, bore_y - 0.002, 0.012), 18)
	for k in 6:
		var a: = k * TAU / 6.0
		_tube(sts, "blued", 0.0045, 0.046, Vector3(sin(a) * 0.022, bore_y - 0.002 + cos(a) * 0.022, 0.012), 6)
	_tube(sts, "blued", 0.006, 0.006, Vector3(0, bore_y - 0.002, 0.037), 10)

	_tube(sts, "blued", 0.0095, 0.13, Vector3(0, bore_y, 0.1), 14)
	_tube(sts, "blued", 0.0075, 0.1, Vector3(0, bore_y - 0.016, 0.088), 10)
	_box(sts, "blued", Vector3(0.008, 0.008, 0.13), Vector3(0, bore_y + 0.011, 0.1))
	_box(sts, "blued", Vector3(0.004, 0.012, 0.012), Vector3(0, bore_y + 0.018, 0.158))
	_tube(sts, "polymer", 0.005, 0.004, Vector3(0, bore_y, 0.166), 10)

	_extrude(sts, "blued", P([[-0.052, 0.07], [-0.044, 0.08], [-0.06, 0.1], [-0.07, 0.098], [-0.058, 0.074]]), 0.008)

	var grip: = Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 0.0, -0.03))
	_extrude(sts, "wood", P([[-0.022, 0.035], [0.018, 0.035], [0.02, 0.0], [0.016, -0.045], [0.004, -0.07], [-0.024, -0.072], [-0.03, -0.03]]), 0.032, grip, 0.006)
	_tube(sts, "nickel", 0.004, 0.034, grip * Vector3(0, -0.01, -0.004), 8)

	_extrude(sts, "blued", P([[-0.01, 0.04], [0.035, 0.04], [0.038, 0.02], [0.03, 0.006], [0.0, 0.006], [0.0, 0.012], [0.027, 0.012], [0.031, 0.022], [0.028, 0.034], [-0.006, 0.034]]), 0.01)
	_extrude(sts, "blued", P([[0.008, 0.04], [0.013, 0.04], [0.012, 0.02], [0.006, 0.014]]), 0.005)
	return Vector3(0, bore_y, 0.17)


static func _shotgun(sts: Dictionary) -> Vector3:
	var bore_y: = 0.07

	_extrude(sts, "blued", P([[-0.07, 0.04], [0.11, 0.04], [0.11, 0.09], [-0.05, 0.092], [-0.07, 0.08]]), 0.034, Transform3D.IDENTITY, 0.004)
	_box(sts, "polymer", Vector3(0.0345, 0.018, 0.06), Vector3(0, 0.074, 0.04))

	_tube(sts, "blued", 0.011, 0.5, Vector3(0, bore_y + 0.006, 0.35), 14)
	_tube(sts, "blued", 0.0105, 0.4, Vector3(0, bore_y - 0.018, 0.3), 12)
	_box(sts, "blued", Vector3(0.026, 0.04, 0.012), Vector3(0, bore_y - 0.006, 0.5))
	var bead: = SphereMesh.new()
	bead.radius = 0.0035
	bead.height = 0.007
	_prim(sts, "brass", bead, Transform3D(Basis.IDENTITY, Vector3(0, bore_y + 0.019, 0.595)))
	_tube(sts, "polymer", 0.0075, 0.004, Vector3(0, bore_y + 0.006, 0.6), 12)

	_tube(sts, "wood_dark", 0.019, 0.15, Vector3(0, bore_y - 0.018, 0.26), 14)
	for k in 7:
		_tube(sts, "polymer", 0.0195, 0.006, Vector3(0, bore_y - 0.018, 0.2 + k * 0.02), 14)

	_extrude(sts, "blued", P([[-0.02, 0.042], [0.035, 0.042], [0.038, 0.02], [0.03, 0.006], [-0.016, 0.006], [-0.016, 0.012], [0.027, 0.012], [0.031, 0.022], [0.028, 0.036], [-0.014, 0.036]]), 0.012)
	_extrude(sts, "blued", P([[0.004, 0.042], [0.009, 0.042], [0.008, 0.022], [0.002, 0.016]]), 0.006)

	var grip: = Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3(0, 0.0, -0.045))
	_extrude(sts, "wood", P([[-0.025, 0.045], [0.02, 0.045], [0.018, -0.02], [0.012, -0.06], [-0.025, -0.065], [-0.03, -0.02]]), 0.03, grip, 0.005)
	_extrude(sts, "wood", P([[-0.07, 0.045], [-0.045, 0.09], [-0.32, 0.075], [-0.33, 0.02], [-0.32, -0.04], [-0.29, -0.045], [-0.1, 0.0]]), 0.034, Transform3D.IDENTITY, 0.006)
	_extrude(sts, "rubber", P([[-0.32, 0.075], [-0.335, 0.074], [-0.345, -0.04], [-0.32, -0.04]]), 0.036)
	return Vector3(0, bore_y + 0.006, 0.6)


static func _smg(sts: Dictionary) -> Vector3:
	var bore_y: = 0.065
	_extrude(sts, "blued", P([[-0.09, 0.04], [0.12, 0.04], [0.125, 0.05], [0.125, 0.088], [-0.08, 0.09], [-0.095, 0.075]]), 0.032, Transform3D.IDENTITY, 0.004)
	_box(sts, "polymer", Vector3(0.0325, 0.016, 0.05), Vector3(0, 0.08, 0.02))
	_box(sts, "blued", Vector3(0.006, 0.012, 0.14), Vector3(0, 0.095, 0.02))
	for k in 8:
		_box(sts, "polymer", Vector3(0.0062, 0.004, 0.006), Vector3(0, 0.102, -0.045 + k * 0.018))
	_tube(sts, "blued", 0.0085, 0.08, Vector3(0, bore_y, 0.16), 12)
	_tube(sts, "steel", 0.0105, 0.018, Vector3(0, bore_y, 0.2), 12)
	_tube(sts, "polymer", 0.0055, 0.019, Vector3(0, bore_y, 0.201), 10)

	_extrude(sts, "polymer", P([[0.03, 0.04], [0.058, 0.04], [0.07, -0.06], [0.078, -0.14], [0.05, -0.145], [0.042, -0.06]]), 0.024, Transform3D.IDENTITY, 0.003)

	var grip: = Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(0, 0.0, -0.03))
	_extrude(sts, "rubber", P([[-0.022, 0.042], [0.018, 0.042], [0.016, -0.02], [0.018, -0.06], [-0.026, -0.062], [-0.028, 0.0]]), 0.03, grip, 0.004)
	_extrude(sts, "blued", P([[-0.004, 0.042], [0.03, 0.042], [0.033, 0.024], [0.026, 0.012], [-0.002, 0.012], [-0.002, 0.018], [0.023, 0.018], [0.026, 0.026], [0.024, 0.036], [0.0, 0.036]]), 0.01)
	_extrude(sts, "blued", P([[0.008, 0.042], [0.013, 0.042], [0.012, 0.026], [0.006, 0.02]]), 0.005)

	for sx in [-0.017, 0.017]:
		_box(sts, "blued", Vector3(0.004, 0.006, 0.17), Vector3(sx, 0.094, -0.02))
	_box(sts, "blued", Vector3(0.038, 0.03, 0.006), Vector3(0, 0.084, 0.068))
	return Vector3(0, bore_y, 0.212)
