class_name VillaBuilder
extends RefCounted









const PLOTS: = {
	"villa": [Vector3(18.0, 0, 83.0), Vector3(-1, 0, 0)], 
	"konak": [Vector3(-18.0, 0, 83.0), Vector3(1, 0, 0)], 
	"malikane": [Vector3(51.0, 0, 83.0), Vector3(1, 0, 0)], 
}
const HALF: = 12.5

static func build_all(w: WorldBuilder) -> void :
	for id in PLOTS:
		_build(w, id, PLOTS[id][0], PLOTS[id][1])


static func _frame(f: Vector3) -> Array:
	var yaw: = atan2(f.x, f.z)
	var r: = Vector3(cos(yaw), 0, - sin(yaw))
	return [yaw, r]

static func _build(w: WorldBuilder, id: String, o: Vector3, f: Vector3) -> void :
	var fr: = _frame(f)
	var yaw: float = fr[0]
	var r: Vector3 = fr[1]
	var L: = func(a: float, y: float, b: float) -> Vector3: return o + r * a + Vector3(0, y, 0) + f * b
	var B: = func(size: Vector3, a: float, y: float, b: float, mat: Material, col: bool = true) -> void :
		w.box(size, L.call(a, y, b), mat, col, yaw)
	var grass: = Tex.pbr("grass2", Vector3(3, 3, 3), null, 1.0, 0.55)
	var stone: = Tex.pbr("concrete", Vector3(2, 2, 2), null, 0.88, 0.5)
	var paving: = Tex.pbr("pavement", Vector3(2.5, 2.5, 2.5), null, 0.86, 0.6)
	var dark: = Tex.color_mat(Color(0.12, 0.12, 0.13), 0.6)
	var water: = Tex.emissive_mat(Color(0.2, 0.62, 0.85), 0.35)
	water.albedo_color = Color(0.25, 0.65, 0.9, 0.85)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.roughness = 0.05
	water.metallic = 0.2
	var white: = Tex.pbr("plaster0", Vector3(3, 3, 3), null, 0.85, 0.35)
	var glass: = Tex.color_mat(Color(0.35, 0.5, 0.6, 0.75), 0.05, 0.4)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var H: = HALF

	B.call(Vector3(H * 2.0, 0.04, H * 2.0), 0.0, 0.02, 0.0, grass, false)
	var wall_h: = 2.3 if id == "konak" else 1.0
	var wall_mat: Material = stone if id != "villa" else white
	B.call(Vector3(H * 2.0, wall_h, 0.3), 0.0, wall_h * 0.5, - H, wall_mat)
	B.call(Vector3(0.3, wall_h, H * 2.0), - H, wall_h * 0.5, 0.0, wall_mat)
	B.call(Vector3(0.3, wall_h, H * 2.0), H, wall_h * 0.5, 0.0, wall_mat)
	var gate: = 2.4
	B.call(Vector3(H - gate, wall_h, 0.3), - (H + gate) * 0.5, wall_h * 0.5, H, wall_mat)
	B.call(Vector3(H - gate, wall_h, 0.3), (H + gate) * 0.5, wall_h * 0.5, H, wall_mat)
	for sx in [ - gate, gate]:
		B.call(Vector3(0.6, wall_h + 0.9, 0.6), sx, (wall_h + 0.9) * 0.5, H, stone)
		w.sphere(0.25, L.call(sx, wall_h + 1.15, H), Tex.emissive_mat(Color(1, 0.9, 0.7), 1.6))
	B.call(Vector3(gate * 2.0 - 0.6, 0.05, H * 0.9), 0.0, 0.035, H * 0.55, paving, false)

	for k in 4:
		w.tree(L.call( - H + 1.4, 0, - H + 2.0 + k * 5.0), 0.9, "servi")
		w.tree(L.call(H - 1.4, 0, - H + 2.0 + k * 5.0), 0.9, "servi")
	w.flower_bed(L.call( - gate - 2.2, 0, H - 1.2), 3.0, 1.0)
	w.flower_bed(L.call(gate + 2.2, 0, H - 1.2), 3.0, 1.0)
	var door_b: = 0.0
	var door_a: = 0.0
	match id:
		"villa":
			door_b = _villa(w, L, B, yaw, white, glass, dark, water, paving)
			door_a = -1.0
		"konak":
			door_b = _konak(w, L, B, yaw, stone, glass, dark, water, paving)
		"malikane":
			door_b = _malikane(w, L, B, yaw, white, glass, dark, water, paving)
	_facade_details(w, id, L, B, yaw, dark, stone)
	# v0.26: kapıda koruma noktaları (ev sahibi oyuncuysa korumalar çıkar), kameralar; malikânede lüks araba
	w.points["guards_" + id] = {"posts": [[L.call(-1.9, 0, H - 1.6), yaw], [L.call(1.9, 0, H - 1.6), yaw]], "route": [], "owned": id}
	for sx in [-gate, gate]:
		w.box(Vector3(0.16, 0.14, 0.3), L.call(sx, wall_h + 1.55, H), Tex.color_mat(Color(0.92, 0.92, 0.92), 0.4), false, yaw)
	if id == "malikane":
		load("res://scripts/world/gallery_builder.gd").car_display(w, "mrc_c63", L.call(5.0, 0.05, 9.5), Color(0.06, 0.06, 0.07), yaw + PI * 0.5)
	var out: Vector3 = L.call(door_a, 0, door_b + 1.2)
	w.points["evdis_" + id] = {"out": out, "dir": f, "sign": L.call(gate + 1.6, wall_h + 0.6, H + 0.2), "sign_yaw": yaw}
	w.building_rects.append(Rect2(o.x - H, o.z - H, H * 2.0, H * 2.0))
	w.shop_labels[{"villa": "Tepe Villası", "konak": "Tarihi Konak", "malikane": "Hırt Malikânesi"}[id]] = L.call(0, 0, H + 1.0)


static func _villa(w: WorldBuilder, L: Callable, B: Callable, yaw: float, white: Material, glass: Material, dark: Material, water: Material, paving: Material) -> float:
	var wood: = Tex.pbr("parquet", Vector3(2, 2, 2), null, 0.65, 0.5)
	var hb: = -4.5
	var D: = 8.0
	B.call(Vector3(13.0, 3.2, D), -1.0, 1.6, hb, white)
	B.call(Vector3(14.0, 3.0, D - 1.0), -0.5, 4.7, hb - 0.3, wood)
	B.call(Vector3(14.6, 0.3, D + 0.8), -0.5, 6.35, hb, white)
	B.call(Vector3(13.6, 0.3, D + 1.4), -1.0, 3.25, hb + 0.3, white, false)

	var fb: = hb + D * 0.5 + 0.04
	for k in 3:
		B.call(Vector3(2.6, 2.6, 0.06), -5.6 + k * 3.0, 1.45, fb, glass, false)
	B.call(Vector3(5.0, 2.6, 0.06), 3.4, 1.45, fb, glass, false)
	B.call(Vector3(1.4, 2.4, 0.08), -1.0 + 0.0, 1.2, fb + 0.02, dark, false)
	B.call(Vector3(11.0, 1.3, 0.06), -0.5, 4.8, fb - 0.45, glass, false)

	B.call(Vector3(13.6, 0.9, 0.05), -1.0, 3.85, hb + D * 0.5 + 0.95, glass, false)

	var pa: = 6.0
	var pb: = 5.5
	B.call(Vector3(5.6, 0.18, 9.0), pa, 0.09, pb, Tex.color_mat(Color(0.92, 0.92, 0.9), 0.6), false)
	B.call(Vector3(4.6, 0.1, 8.0), pa, 0.19, pb, water, false)
	B.call(Vector3(4.6, 0.02, 8.0), pa, 0.12, pb, Tex.color_mat(Color(0.2, 0.55, 0.75), 0.4), false)
	for k in 3:
		var sb: = pb - 3.0 + k * 3.0
		B.call(Vector3(0.7, 0.3, 1.9), pa - 4.0, 0.3, sb, white, false)
		B.call(Vector3(0.7, 0.5, 0.15), pa - 4.0, 0.6, sb - 0.85, white, false)
	w.cylinder(0.04, 2.4, L.call(pa - 4.0, 1.2, pb + 4.3), dark)
	w.cylinder(1.3, 0.35, L.call(pa - 4.0, 2.45, pb + 4.3), Tex.color_mat(Color(0.95, 0.95, 0.9), 0.8), false, 0.05)
	w.label("HAVUZ", L.call(pa + 2.85, 0.35, pb), 18, Color(0.2, 0.45, 0.8), yaw + PI * 0.5, 3)

	B.call(Vector3(4.6, 2.8, 6.0), -9.4, 1.4, -2.0, white)
	B.call(Vector3(3.6, 2.2, 0.08), -9.4, 1.1, 1.04, Tex.color_mat(Color(0.3, 0.32, 0.35), 0.5, 0.6), false)
	B.call(Vector3(3.6, 0.05, 10.5), -9.4, 0.035, 6.6, paving, false)
	w.bush(L.call(4.5, 0, -1.0), 1.1)
	w.bush(L.call(-6.5, 0, 0.6), 1.0)
	InteriorBuilder.omni(w, L.call(pa, 1.6, pb), 7.0, 0.8, Color(0.6, 0.85, 1.0))
	return hb + D * 0.5


static func _konak(w: WorldBuilder, L: Callable, B: Callable, yaw: float, stone: Material, glass: Material, dark: Material, water: Material, paving: Material) -> float:
	var wood_w: = Tex.pbr("plaster1", Vector3(3, 3, 3), null, 0.8, 0.4)
	var beam: = Tex.color_mat(Color(0.32, 0.2, 0.12), 0.75)
	var roof: = Tex.pbr("rooftile", Vector3(2, 2, 2), null, 0.85)
	var hb: = -4.0
	var D: = 9.0
	B.call(Vector3(14.0, 3.4, D), 0.0, 1.7, hb, stone)
	B.call(Vector3(16.0, 3.2, D + 1.4), 0.0, 5.0, hb, wood_w)
	B.call(Vector3(5.0, 3.0, 1.6), 0.0, 5.0, hb + (D + 1.4) * 0.5 + 0.8, wood_w)

	for yy in [3.45, 6.55]:
		B.call(Vector3(16.2, 0.18, D + 1.6), 0.0, yy, hb, beam, false)
	for k in 7:
		B.call(Vector3(0.14, 3.1, 0.08), -7.5 + k * 2.5, 5.0, hb + (D + 1.4) * 0.5 + 0.05, beam, false)
	for k in 9:
		B.call(Vector3(0.18, 0.18, 1.0), -7.0 + k * 1.75, 3.3, hb + (D * 0.5) + 0.3, beam, false)

	for k in 6:
		var ax: = -6.2 + k * 2.48
		if absf(ax) < 2.6:
			continue
		B.call(Vector3(0.9, 1.6, 0.06), ax, 5.0, hb + (D + 1.4) * 0.5 + 0.07, glass, false)
		B.call(Vector3(0.95, 1.65, 0.03), ax, 5.0, hb + (D + 1.4) * 0.5 + 0.1, Tex.color_mat(Color(0.45, 0.28, 0.15, 0.6), 0.8), false)
	for k in 3:
		B.call(Vector3(0.9, 1.5, 0.06), -1.6 + k * 1.6, 5.0, hb + (D + 1.4) * 0.5 + 1.62, glass, false)
	for ax in [-5.0, 5.0]:
		B.call(Vector3(1.0, 1.4, 0.06), ax, 1.8, hb + D * 0.5 + 0.04, glass, false)
		B.call(Vector3(1.2, 0.1, 0.25), ax, 1.05, hb + D * 0.5 + 0.12, stone, false)

	B.call(Vector3(2.2, 2.8, 0.12), 0.0, 1.4, hb + D * 0.5 + 0.06, beam, false)
	w.label("HIRT KONAĞI · 1897", L.call(0, 3.0, hb + D * 0.5 + 0.12), 24, Color(0.95, 0.85, 0.55), yaw, 5)

	for sgn in [-1.0, 1.0]:
		var rb: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(17.6, 0.22, (D + 2.6) * 0.56)
		rb.mesh = bm
		rb.material_override = roof
		rb.position = L.call(0, 7.55, hb + sgn * (D + 2.6) * 0.25)
		rb.rotation = Vector3(0, yaw, 0)
		rb.rotate_object_local(Vector3.RIGHT, sgn * 0.42)
		w.geo_root.add_child(rb)
	B.call(Vector3(17.0, 0.25, 0.3), 0.0, 8.6, hb, roof, false)
	B.call(Vector3(16.4, 1.6, D + 1.8), 0.0, 7.0, hb, wood_w)
	for ax in [-5.0, 5.0]:
		B.call(Vector3(0.7, 1.4, 0.7), ax, 9.2, hb - 1.0, Tex.color_mat(Color(0.75, 0.7, 0.62), 0.9))

	var fa: = 0.0
	var fb: = 5.6
	B.call(Vector3(7.0, 0.05, 6.0), fa, 0.035, fb, paving, false)
	w.cylinder(1.5, 0.6, L.call(fa, 0.3, fb), stone, true)
	w.cylinder(1.3, 0.1, L.call(fa, 0.58, fb), water)
	w.cylinder(0.25, 1.6, L.call(fa, 1.1, fb), stone)
	w.sphere(0.5, L.call(fa, 2.0, fb), Tex.color_mat(Color(0.5, 0.55, 0.6), 0.4, 0.6))
	w.tree(L.call(-7.0, 0, 6.0), 1.25, "cinar")
	w.tree(L.call(7.5, 0, 7.5), 1.1, "ihlamur")
	for k in 2:
		B.call(Vector3(1.8, 0.45, 0.5), -3.0 + k * 6.0, 0.25, fb + 2.6, Tex.color_mat(Color(0.45, 0.3, 0.18), 0.8), false)
	InteriorBuilder.omni(w, L.call(0, 3.0, hb + D * 0.5 + 1.5), 8.0, 0.9)
	return hb + D * 0.5


static func _malikane(w: WorldBuilder, L: Callable, B: Callable, yaw: float, white: Material, glass: Material, dark: Material, water: Material, paving: Material) -> float:
	var cream: = Tex.pbr("plaster2", Vector3(3, 3, 3), null, 0.82, 0.4)
	var roof: = Tex.pbr("roof", Vector3(2, 2, 2), null, 0.7)
	var hb: = -5.0
	var D: = 9.0
	B.call(Vector3(18.0, 7.0, D), 0.0, 3.5, hb, cream)
	B.call(Vector3(18.8, 0.4, D + 0.8), 0.0, 7.2, hb, white)
	B.call(Vector3(18.4, 1.4, D + 0.4), 0.0, 8.1, hb, roof)
	B.call(Vector3(18.4, 0.25, D + 0.6), 0.0, 3.6, hb, white, false)
	var fb: = hb + D * 0.5

	for k in 6:
		var ax: = -5.0 + k * 2.0
		w.cylinder(0.32, 6.6, L.call(ax, 3.3, fb + 2.4), white, true)
		w.cylinder(0.42, 0.3, L.call(ax, 6.65, fb + 2.4), white)
		w.cylinder(0.42, 0.3, L.call(ax, 0.15, fb + 2.4), white)
	B.call(Vector3(12.0, 0.35, 3.0), 0.0, 6.95, fb + 1.5, white)
	B.call(Vector3(12.0, 0.9, 0.12), 0.0, 7.55, fb + 2.95, white, false)
	for k in 3:
		B.call(Vector3(12.0 - k * 3.6, 0.55, 0.4), 0.0, 7.4 + k * 0.55, fb + 2.8, white, false)
	w.label("HIRT", L.call(0, 8.25, fb + 3.02), 46, Color(0.75, 0.6, 0.25), yaw, 6)

	for k in 3:
		B.call(Vector3(6.0 - k * 0.8, 0.15, 1.2), 0.0, 0.075 + k * 0.15, fb + 3.6 - k * 0.4, white)
	B.call(Vector3(2.4, 3.2, 0.12), 0.0, 1.6, fb + 0.06, dark, false)

	for fy in [1.8, 5.2]:
		for k in 8:
			var ax: = -7.9 + k * 2.26
			if fy < 3.0 and absf(ax) < 1.8:
				continue
			B.call(Vector3(1.1, 1.8, 0.06), ax, fy, fb + 0.04, glass, false)
			B.call(Vector3(1.3, 0.12, 0.2), ax, fy - 1.0, fb + 0.1, white, false)

	var cb: = 7.2
	w.cylinder(2.0, 0.5, L.call(0, 0.25, cb), white, true)
	w.cylinder(1.8, 0.08, L.call(0, 0.48, cb), water)
	w.cylinder(0.3, 1.4, L.call(0, 1.0, cb), white)
	w.cylinder(0.8, 0.12, L.call(0, 1.7, cb), white)
	w.cylinder(0.65, 0.05, L.call(0, 1.78, cb), water)
	B.call(Vector3(10.0, 0.05, 6.0), 0.0, 0.035, cb, paving, false)

	var pa: = -8.4
	var pb: = 4.0
	B.call(Vector3(5.0, 0.18, 10.0), pa, 0.09, pb, white, false)
	B.call(Vector3(4.0, 0.1, 9.0), pa, 0.19, pb, water, false)
	for k in 3:
		B.call(Vector3(0.7, 0.3, 1.9), pa + 3.4, 0.3, pb - 3.0 + k * 3.0, white, false)
	for k in 6:
		w.bush(L.call(-5.5 + k * 2.2, 0, fb + 4.6), 0.8)
	InteriorBuilder.omni(w, L.call(0, 4.0, fb + 4.0), 10.0, 1.0)
	return fb + 3.6


static func _window_trim(B: Callable, x: float, y: float, z: float, width: float, height: float, trim: Material, sill: Material) -> void :
	for edge in [-1.0, 1.0]:
		B.call(Vector3(0.065, height + 0.12, 0.12), x + edge * (width + 0.065) * 0.5, y, z + 0.035, trim, false)
		B.call(Vector3(width + 0.18, 0.065, 0.12), x, y + edge * (height + 0.065) * 0.5, z + 0.035, trim, false)
	B.call(Vector3(width + 0.24, 0.08, 0.25), x, y - height * 0.5 - 0.09, z + 0.1, sill, false)
	B.call(Vector3(0.04, height, 0.08), x, y, z + 0.06, trim, false)

static func _facade_details(w: WorldBuilder, id: String, L: Callable, B: Callable, yaw: float, metal: Material, stone: Material) -> void :
	var front: = -0.46
	var half_width: = 6.5
	if id == "villa":
		for k in 3:
			_window_trim(B, -5.6 + k * 3.0, 1.45, -0.46, 2.6, 2.6, metal, stone)
		_window_trim(B, 3.4, 1.45, -0.46, 5.0, 2.6, metal, stone)
		_window_trim(B, -0.5, 4.8, -0.91, 11.0, 1.3, metal, stone)

		for k in 27:
			var x: float = -7.3 + k * 0.52
			for y in [3.72, 5.8]:
				B.call(Vector3(0.035, 0.72, 0.07), x, y, -1.26, metal, false)
		B.call(Vector3(2.5, 0.12, 1.4), -1.0, 2.9, 0.05, metal, false)
		for x in [-2.15, 0.15]:
			B.call(Vector3(0.08, 2.8, 0.08), x, 1.4, 0.7, metal, false)

		B.call(Vector3(13.7, 0.06, 0.07), -1.0, 4.33, 0.45, metal, false)
		for k in 8:
			B.call(Vector3(0.045, 0.95, 0.07), -7.7 + k * 1.9, 3.85, 0.45, metal, false)
	elif id == "konak":
		front = 0.54
		half_width = 7.0
		for k in 6:
			var x: float = -6.2 + k * 2.48
			if absf(x) >= 2.6:
				_window_trim(B, x, 5.0, 1.27, 0.9, 1.6, metal, stone)
		for k in 3:
			_window_trim(B, -1.6 + k * 1.6, 5.0, 2.82, 0.9, 1.5, metal, stone)
		for x in [-5.0, 5.0]:
			_window_trim(B, x, 1.8, 0.54, 1.0, 1.4, metal, stone)
	else:
		half_width = 9.0
		for y in [1.8, 5.2]:
			for k in 8:
				var x: float = -7.9 + k * 2.26
				if y < 3.0 and absf(x) < 1.8:
					continue
				_window_trim(B, x, y, -0.46, 1.1, 1.8, metal, stone)

		for y in 14:
			for side in [-1.0, 1.0]:
				B.call(Vector3(0.8 if y % 2 == 0 else 0.55, 0.42, 0.18), side * 8.65, 0.25 + y * 0.48, -0.43, stone, false)

	for side in [-1.0, 1.0]:
		B.call(Vector3(0.075, 6.2, 0.075), side * (half_width - 0.18), 3.15, front + 0.13, metal, false)
		B.call(Vector3(0.1, 0.075, 0.3), side * (half_width - 0.18), 0.16, front + 0.24, metal, false)
	for x in [-1.7, 1.7]:
		B.call(Vector3(0.14, 0.38, 0.18), x, 2.15, front + 0.12, metal, false)
		B.call(Vector3(0.1, 0.22, 0.03), x, 2.15, front + 0.22, Tex.emissive_mat(Color(1, 0.78, 0.48), 0.7), false)
