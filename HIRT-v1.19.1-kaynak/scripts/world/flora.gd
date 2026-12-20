class_name Flora
extends RefCounted




const ATLAS: = {"broad": Rect2(0, 0, 0.5, 0.5), "pine": Rect2(0.5, 0, 0.5, 0.5), "blossom": Rect2(0, 0.5, 0.5, 0.5), "cypress": Rect2(0.5, 0.5, 0.5, 0.5)}
const SPECIES: = ["cinar", "ihlamur", "kiraz", "cam", "servi"]

static var _fol_mat: ShaderMaterial

static func foliage_material() -> ShaderMaterial:
	if _fol_mat == null:
		_fol_mat = ShaderMaterial.new()
		_fol_mat.shader = load("res://shaders/foliage.gdshader")
		_fol_mat.set_shader_parameter("albedo_tex", Tex.file_tex("foliage_a"))
		Kit.surf_mats["foliage"] = _fol_mat
	return _fol_mat

static func tree(species: String, variant: int) -> ArrayMesh:
	foliage_material()
	return Kit.cached("tree_%s_%d" % [species, variant], func(k: Kit): _build_tree(k, species, variant))

static func pick_species(r: RandomNumberGenerator) -> String:
	var x: = r.randf()
	if x < 0.34: return "cinar"
	if x < 0.62: return "ihlamur"
	if x < 0.78: return "kiraz"
	if x < 0.9: return "servi"
	return "cam"


static func _build_tree(k: Kit, sp: String, v: int) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = hash(sp) + v * 7919
	var leaves: Array = []
	match sp:
		"cinar":
			var bark: = Color(0.52, 0.48, 0.4)
			var top: = _trunk(k, Vector3.ZERO, Vector3(r.randf_range(-0.08, 0.08), 1, r.randf_range(-0.08, 0.08)).normalized(), 3.0, 0.24, bark, r)
			for i in 5:
				var a: = TAU * i / 5.0 + r.randf() * 0.6
				var dir: = Vector3(cos(a) * 0.75, 1.0, sin(a) * 0.75).normalized()
				_branch(k, top - Vector3(0, r.randf_range(0, 0.6), 0), dir, r.randf_range(2.2, 3.0), 0.12, 2, bark, r, leaves, "broad", 1.5)
		"ihlamur":
			var bark2: = Color(0.33, 0.28, 0.22)
			var top2: = _trunk(k, Vector3.ZERO, Vector3.UP, 2.6, 0.2, bark2, r)
			for i in 6:
				var a2: = TAU * i / 6.0 + r.randf() * 0.5
				var dir2: = Vector3(cos(a2) * 0.45, 1.0, sin(a2) * 0.45).normalized()
				_branch(k, top2 - Vector3(0, r.randf_range(0, 0.8), 0), dir2, r.randf_range(2.0, 2.8), 0.1, 2, bark2, r, leaves, "broad", 1.35)
			_branch(k, top2, Vector3.UP, 2.4, 0.12, 2, bark2, r, leaves, "broad", 1.35)
		"kiraz":
			var bark3: = Color(0.32, 0.2, 0.16)
			var top3: = _trunk(k, Vector3.ZERO, Vector3(0.1, 1, 0).normalized(), 1.6, 0.14, bark3, r)
			for i in 4:
				var a3: = TAU * i / 4.0 + r.randf() * 0.8
				var dir3: = Vector3(cos(a3), 0.8, sin(a3)).normalized()
				_branch(k, top3, dir3, r.randf_range(1.6, 2.2), 0.08, 2, bark3, r, leaves, "blossom", 1.2)
		"cam":
			var bark4: = Color(0.36, 0.22, 0.14)
			var H: = r.randf_range(8.0, 9.5)
			_trunk(k, Vector3.ZERO, Vector3.UP, H, 0.22, bark4, r, 0.04)
			var y: = 2.4
			var whorl: = 0
			while y < H - 0.4:
				var f: = 1.0 - (y - 2.4) / (H - 2.4)
				var n: = 5 + r.randi() % 2
				for i in n:
					var a4: = TAU * i / n + whorl * 0.6 + r.randf() * 0.3
					var L: = 0.6 + f * 2.4
					var dir4: = Vector3(cos(a4), -0.15 + (1.0 - f) * 0.4, sin(a4)).normalized()
					var p0: = Vector3(0, y, 0)
					var p1: = p0 + dir4 * L
					k.tube([p0, p0.lerp(p1, 0.5) + Vector3(0, 0.08, 0), p1], [0.05 * (0.4 + f), 0.03 * (0.4 + f), 0.01], bark4, 5, false)
					var cnt: = 2 + int(L * 1.6)
					for j in cnt:
						var q: = p0.lerp(p1, 0.3 + 0.7 * float(j) / cnt)
						leaves.append([q, 0.9 + f * 0.6, "pine", Color(0.9, 1.0, 0.9) * r.randf_range(0.85, 1.05)])
				y += r.randf_range(0.65, 0.85)
				whorl += 1
			leaves.append([Vector3(0, H, 0), 1.0, "pine", Color.WHITE])
		"servi":
			var bark5: = Color(0.3, 0.22, 0.15)
			var H2: = r.randf_range(6.5, 8.0)
			_trunk(k, Vector3.ZERO, Vector3.UP, H2 * 0.8, 0.15, bark5, r, 0.03)

			var steps: = int(H2 / 0.45)
			for i in steps:
				var yy: = 0.9 + i * 0.45
				var t: = yy / H2
				var rad: = 0.95 * sin(clampf(t, 0.0, 1.0) * PI) ** 0.7 + 0.08
				for j in 3:
					var a5: = r.randf() * TAU
					leaves.append([Vector3(cos(a5) * rad * 0.4, yy, sin(a5) * rad * 0.4), rad * 1.6 + 0.4, "cypress", Color(0.95, 1.0, 0.95) * r.randf_range(0.85, 1.05)])
		"cali":
			for i in 22:
				var a6: = r.randf() * TAU
				var rr: = r.randf() * 0.5
				leaves.append([Vector3(cos(a6) * rr, 0.35 + r.randf() * 0.5, sin(a6) * rr), 0.9, "broad", Color(0.85, 1.0, 0.8) * r.randf_range(0.8, 1.05)])

	var cen: = Vector3.ZERO
	for lf in leaves:
		cen += lf[0]
	cen /= maxf(1.0, leaves.size())
	for lf in leaves:
		var p: Vector3 = lf[0]
		var s: float = lf[1]
		var rect: Rect2 = ATLAS[lf[2]]
		var col: Color = lf[3]
		for c in 3:
			var rot: = Vector3(r.randf_range(-0.5, 0.5), c * PI / 3.0 + r.randf() * 0.5, r.randf_range(-0.35, 0.35))
			var b: = Basis.from_euler(rot)
			var on: = (p - cen) * Vector3(1, 0.6, 1) + Vector3(0, 0.35, 0) * cen.distance_to(p)
			k.card(s, s, p - b * Vector3(0, s * 0.5, 0), rot, "foliage", col, rect, on.normalized() if on.length() > 0.01 else Vector3.UP)


static func _trunk(k: Kit, base: Vector3, dir: Vector3, length: float, rad: float, bark: Color, r: RandomNumberGenerator, tip: float = -1.0) -> Vector3:
	var pts: Array = []
	var rads: Array = []
	var p: = base
	var n: = 7
	for i in n + 1:
		var t: = float(i) / n
		pts.append(p)
		var flare: = 1.0 + maxf(0.0, 0.18 - t) * 3.0
		rads.append(lerpf(rad, tip if tip > 0.0 else rad * 0.55, t) * flare)
		p += (dir + Vector3(r.randf_range(-0.06, 0.06), 0, r.randf_range(-0.06, 0.06))).normalized() * (length / n)
	k.tube(pts, rads, [bark, 0.95, 0.0], 9, false)

	for i in 4:
		var a: = TAU * i / 4.0 + r.randf()
		k.tube([base + Vector3(cos(a) * rad * 0.6, 0.25, sin(a) * rad * 0.6), base + Vector3(cos(a) * rad * 1.8, -0.02, sin(a) * rad * 1.8)], [rad * 0.35, rad * 0.12], [bark, 0.95, 0.0], 5, false)
	return pts[pts.size() - 1]


static func _branch(k: Kit, p0: Vector3, dir: Vector3, length: float, rad: float, depth: int, bark: Color, r: RandomNumberGenerator, leaves: Array, atlas: String, leaf_size: float) -> void :
	var pts: Array = [p0]
	var rads: Array = [rad]
	var p: = p0
	var d: = dir
	var n: = 4
	for i in n:
		d = (d + Vector3(r.randf_range(-0.25, 0.25), r.randf_range(-0.05, 0.15), r.randf_range(-0.25, 0.25))).normalized()
		p += d * (length / n)
		pts.append(p)
		rads.append(rad * (1.0 - float(i + 1) / n * 0.75))
	k.tube(pts, rads, [bark, 0.95, 0.0], 6 if depth > 0 else 5, false)
	if depth > 0:
		var kids: = 2 + r.randi() % 2
		for c in kids:
			var at: = 0.45 + 0.5 * float(c + 1) / (kids + 1)
			var idx: = clampi(int(at * n), 1, n)
			var cd: = (d + Vector3(r.randf_range(-0.9, 0.9), r.randf_range(-0.1, 0.5), r.randf_range(-0.9, 0.9))).normalized()
			_branch(k, pts[idx], cd, length * r.randf_range(0.5, 0.7), rads[idx] * 0.8, depth - 1, bark, r, leaves, atlas, leaf_size)
	var cnt: = 2 if depth == 0 else 1
	for i in cnt:
		var q: Vector3 = (pts[n] as Vector3).lerp(pts[n - 1], 0.4 * i) + Vector3(r.randf_range(-0.3, 0.3), r.randf_range(-0.1, 0.3), r.randf_range(-0.3, 0.3))
		var tint: = Color(r.randf_range(0.82, 1.05), r.randf_range(0.9, 1.05), r.randf_range(0.8, 1.0))
		leaves.append([q, leaf_size * r.randf_range(0.85, 1.25), atlas, tint])


static func flower_bed(kind: String, variant: int) -> ArrayMesh:
	return Kit.cached("fbed_%s_%d" % [kind, variant], func(k: Kit): _flower_bed(k, kind, variant))

const FLOWER_COLS: = [Color(0.85, 0.08, 0.1), Color(0.95, 0.8, 0.1), Color(0.95, 0.45, 0.65), Color(0.6, 0.2, 0.75), Color(0.98, 0.98, 0.95), Color(0.95, 0.45, 0.08)]


static func _flower_bed(k: Kit, kind: String, variant: int) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = hash(kind) * 31 + variant
	k.box(Vector3(1.0, 0.06, 1.0), Vector3(0, 0.03, 0), "soil")
	var n: int = {"lale": 22, "papatya": 28, "sardunya": 14, "gul": 6}.get(kind, 18)
	for i in n:
		var p: = Vector3(r.randf_range(-0.42, 0.42), 0.06, r.randf_range(-0.42, 0.42))
		var c: Color = FLOWER_COLS[(variant + (i % 3 if kind == "lale" else 0)) % FLOWER_COLS.size()]
		match kind:
			"lale": _tulip(k, p, c, r)
			"papatya": _daisy(k, p, r)
			"sardunya": _geranium(k, p, Color(0.85, 0.08, 0.12) if variant % 2 == 0 else Color(0.95, 0.35, 0.55), r)
			"gul": _rose_bush(k, p, c, r)

static func _leaf_blade(k: Kit, p: Vector3, h: float, w: float, yaw: float, tilt: float, col) -> void :
	k.extrude(PackedVector2Array([Vector2( - w * 0.5, 0), Vector2(w * 0.5, 0), Vector2(w * 0.3, h * 0.6), Vector2(0, h), Vector2( - w * 0.3, h * 0.6)]), 0.004, p, col, Vector3(tilt, yaw, 0))


static func _tulip(k: Kit, p: Vector3, c: Color, r: RandomNumberGenerator) -> void :
	var h: = r.randf_range(0.28, 0.38)
	var lean: = Vector3(r.randf_range(-0.03, 0.03), 0, r.randf_range(-0.03, 0.03))
	k.tube([p, p + Vector3(0, h, 0) + lean], 0.005, "leaf", 3, false)
	for i in 2:
		_leaf_blade(k, p, h * 0.55, 0.05, r.randf() * TAU, 0.25, "leaf")
	k.cyl(0.017, 0.05, p + Vector3(0, h + 0.022, 0) + lean, c, 6, Vector3.ZERO, 0.025)

static func _daisy(k: Kit, p: Vector3, r: RandomNumberGenerator) -> void :
	var h: = r.randf_range(0.15, 0.28)
	var top: = p + Vector3(r.randf_range(-0.02, 0.02), h, r.randf_range(-0.02, 0.02))
	k.tube([p, top], 0.003, "leaf", 3, false)
	_leaf_blade(k, p, 0.08, 0.03, r.randf() * TAU, 0.6, "leaf")
	var tilt: = Vector3(r.randf_range(-0.3, 0.3), 0, r.randf_range(-0.3, 0.3))
	k.cyl(0.022, 0.003, top, "white", 8, tilt)
	k.box(Vector3(0.013, 0.006, 0.013), top + Vector3(0, 0.003, 0), "yellow", tilt)

static func _geranium(k: Kit, p: Vector3, c: Color, r: RandomNumberGenerator) -> void :
	for i in 3:
		var a: = r.randf() * TAU
		k.box(Vector3(0.06, 0.005, 0.055), p + Vector3(cos(a) * 0.045, 0.06 + i * 0.025, sin(a) * 0.045), Color(0.2, 0.42, 0.15), Vector3(r.randf_range(-0.4, 0.4), a, r.randf_range(-0.3, 0.3)))
	var top: = p + Vector3(r.randf_range(-0.02, 0.02), r.randf_range(0.2, 0.28), r.randf_range(-0.02, 0.02))
	k.tube([p, top], 0.004, "leaf", 3, false)
	for i in 3:
		k.box(Vector3(0.045, 0.035, 0.045), top + Vector3(r.randf_range(-0.012, 0.012), i * 0.008, r.randf_range(-0.012, 0.012)), c * (1.0 - i * 0.06), Vector3(r.randf(), r.randf() * TAU, r.randf()))

static func _rose_bush(k: Kit, p: Vector3, c: Color, r: RandomNumberGenerator) -> void :
	for i in 7:
		var a: = r.randf() * TAU
		var rr: = r.randf_range(0.03, 0.12)
		k.box(Vector3(0.06, 0.004, 0.04), p + Vector3(cos(a) * rr, r.randf_range(0.1, 0.38), sin(a) * rr), Color(0.15, 0.35, 0.12), Vector3(r.randf(), a, 0))
	for i in 3:
		var t: = p + Vector3(r.randf_range(-0.08, 0.08), r.randf_range(0.32, 0.45), r.randf_range(-0.08, 0.08))
		k.tube([p, t], 0.004, Color(0.2, 0.35, 0.12), 3, false)
		k.sphere(0.024, t, c, 3, Vector3(1, 0.8, 1))


static func pot(variant: int) -> ArrayMesh:
	return Kit.cached("pot_%d" % variant, func(k: Kit): _pot(k, variant))

static func _pot(k: Kit, variant: int) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = 400 + variant
	k.lathe([Vector2(0, 0), Vector2(0.08, 0), Vector2(0.11, 0.17), Vector2(0.125, 0.185), Vector2(0.11, 0.2)], Vector3.ZERO, "terracotta", 10)
	k.cyl(0.105, 0.01, Vector3(0, 0.185, 0), "soil", 8)
	var c: = Color(0.85, 0.08, 0.12) if variant % 3 == 0 else (Color(0.95, 0.4, 0.6) if variant % 3 == 1 else Color(0.98, 0.95, 0.95))
	for i in 3:
		_geranium(k, Vector3(r.randf_range(-0.04, 0.04), 0.16, r.randf_range(-0.04, 0.04)), c, r)


static func grass_tuft(flowers: bool) -> ArrayMesh:
	foliage_material()
	if not Kit.surf_mats.has("grass"):
		var gm: = ShaderMaterial.new()
		gm.shader = load("res://shaders/foliage.gdshader")
		gm.set_shader_parameter("albedo_tex", Tex.file_tex("grass2_a"))
		gm.set_shader_parameter("sway_height", 0.45)
		gm.set_shader_parameter("alpha_cut", 0.5)
		gm.set_shader_parameter("wind", 0.6)
		Kit.surf_mats["grass"] = gm
	return Kit.cached("grass_%s" % flowers, func(k: Kit): _grass(k, flowers))

static func _grass(k: Kit, flowers: bool) -> void :
	var rect: = Rect2(0.5, 0, 0.5, 1) if flowers else Rect2(0, 0, 0.5, 1)
	for c in 3:
		k.card(0.75, 0.38, Vector3.ZERO, Vector3(0, c * PI / 3.0, 0), "grass", Color.WHITE, rect, Vector3.UP)
