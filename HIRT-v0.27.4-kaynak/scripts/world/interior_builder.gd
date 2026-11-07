class_name InteriorBuilder
extends RefCounted






const HOME_O: = Vector3(440, 0, 0)   # v0.26: pist deposu kaldırıldı; ev iç mekânı sınır duvarının (x 400) ötesine taşındı
const PD_O: = Vector3(300, 0, 80)
const KOSE_RECT: = Rect2(-63.5, -31.5, 18.0, 22.0)

const PD_LOBBY: = Rect2(-12.0, 2.0, 16.0, 7.2)
const PD_CELL1: = Rect2(4.2, 3.6, 2.6, 5.4)



static func wall(w: WorldBuilder, a: Vector3, b: Vector3, h: float, mat: Material, gaps: Array = [], t: float = 0.15, lintel: bool = true) -> void :
	var along_x: = absf(b.x - a.x) > absf(b.z - a.z)
	var length: = absf(b.x - a.x) if along_x else absf(b.z - a.z)
	var dir: = (b - a).normalized()
	var cuts: Array = [0.0]
	var sorted_gaps: = gaps.duplicate()
	sorted_gaps.sort_custom( func(x, y): return x[0] < y[0])
	for g in sorted_gaps:
		cuts.append(g[0])
		cuts.append(g[1])
	cuts.append(length)
	for i in range(0, cuts.size(), 2):
		var s0: float = cuts[i]
		var s1: float = cuts[i + 1]
		if s1 - s0 < 0.02:
			continue
		var mid: Vector3 = a + dir * ((s0 + s1) * 0.5)
		var size: = Vector3(s1 - s0, h, t) if along_x else Vector3(t, h, s1 - s0)
		w.box(size, Vector3(mid.x, h * 0.5, mid.z), mat)

	if lintel:
		for g in sorted_gaps:
			var gl: float = g[1] - g[0]
			var gm: Vector3 = a + dir * ((float(g[0]) + float(g[1])) * 0.5)
			var lh: = h - 2.15
			if lh > 0.05:
				var sz: = Vector3(gl, lh, t) if along_x else Vector3(t, lh, gl)
				w.box(sz, Vector3(gm.x, 2.15 + lh * 0.5, gm.z), mat, false)

static func rot_x_disc(w: WorldBuilder, r: float, pos: Vector3, mat: Material, thick: float = 0.012) -> void :
	var c: = CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = thick
	c.radial_segments = 16
	c.rings = 1
	w._batch(c, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), pos), mat)

static func omni(w: WorldBuilder, pos: Vector3, rng_m: float, energy: float, col: Color = Color(1, 0.9, 0.75)) -> OmniLight3D:
	var l: = OmniLight3D.new()
	l.position = w.fp(pos)
	l.omni_range = rng_m
	l.light_energy = energy
	l.light_color = col
	l.shadow_enabled = false


	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 10.0
	w.geo_root.add_child(l)
	return l


static func sofa(w: WorldBuilder, center: Vector3, length: float, along_x: bool, facing: Vector3, fabric: Material, pillow: Material) -> void :
	var depth: = 0.85
	var sz: = Vector3(length, 0.42, depth) if along_x else Vector3(depth, 0.42, length)
	w.box(sz, center + Vector3(0, 0.21, 0), fabric)
	var back: = center - facing * (depth * 0.5 - 0.1)
	var bsz: = Vector3(length, 0.5, 0.2) if along_x else Vector3(0.2, 0.5, length)
	w.box(bsz, back + Vector3(0, 0.62, 0), fabric, false)
	var n: = int(length / 0.8)
	for k in n:
		var off: = - length * 0.5 + 0.4 + k * (length - 0.8) / maxf(1.0, n - 1.0)
		var pp: = back + facing * 0.18 + (Vector3(off, 0, 0) if along_x else Vector3(0, 0, off)) + Vector3(0, 0.62, 0)
		w.box(Vector3(0.42, 0.36, 0.14) if along_x else Vector3(0.14, 0.36, 0.42), pp, pillow, false)


static func build_home(w: WorldBuilder) -> void :
	var o: = HOME_O
	var H: = 2.8
	var paint: = Tex.color_mat(Color(0.93, 0.89, 0.8), 0.9)
	var paint_room: = Tex.color_mat(Color(0.78, 0.85, 0.8), 0.9)
	var paint_kid: = Tex.color_mat(Color(0.75, 0.82, 0.95), 0.9)
	var tile_k: = Tex.pbr("tiles", Vector3(0.6, 0.6, 0.6), Tex.tiles(Color(0.9, 0.88, 0.84), Color(0.72, 0.7, 0.66)), 1.0)
	var parquet: = Tex.pbr("parquet", Vector3(1.6, 1.6, 1.6), Tex.tiles(Color(0.55, 0.38, 0.25), Color(0.5, 0.34, 0.22)), 1.0)
	var wood: Material = w.m_wood
	var dark_wood: = Tex.color_mat(Color(0.28, 0.17, 0.1), 0.55)
	var white: = Tex.color_mat(Color(0.95, 0.95, 0.93), 0.4)
	var metal: = Tex.color_mat(Color(0.75, 0.76, 0.78), 0.25, 0.8)
	var glass: = Tex.color_mat(Color(0.6, 0.75, 0.85, 0.3), 0.05)
	var window_mat: = Tex.emissive_mat(Color(0.75, 0.86, 1.0), 0.9)
	var tul: = Tex.color_mat(Color(0.97, 0.97, 0.95, 0.55), 0.9)
	var curtain: = Tex.color_mat(Color(0.5, 0.12, 0.14), 0.9)
	var velvet: = Tex.color_mat(Color(0.22, 0.32, 0.22), 0.95)
	var pillow: = Tex.color_mat(Color(0.75, 0.6, 0.3), 0.95)
	var rug_red: = Tex.color_mat(Color(0.55, 0.1, 0.1), 0.95)
	var rug_blue: = Tex.color_mat(Color(0.12, 0.16, 0.35), 0.95)
	var rug_cream: = Tex.color_mat(Color(0.88, 0.8, 0.62), 0.95)

	w.box(Vector3(13.2, 0.2, 10.2), o + Vector3(0, -0.1, 0), parquet)
	w.box(Vector3(6.0, 0.012, 4.4), o + Vector3(3.5, 0.007, -2.8), tile_k, false)
	w.box(Vector3(13.2, 0.6, 10.2), o + Vector3(0, H + 0.3, 0), paint, true)

	wall(w, o + Vector3(-6.5, 0, -5), o + Vector3(6.5, 0, -5), H, paint)
	wall(w, o + Vector3(-6.5, 0, 5), o + Vector3(6.5, 0, 5), H, paint)

	wall(w, o + Vector3(-6.5, 0, -5), o + Vector3(-6.5, 0, 5), H, paint, [[5.0, 5.95]])
	wall(w, o + Vector3(6.5, 0, -5), o + Vector3(6.5, 0, 5), H, paint)



	wall(w, o + Vector3(-6.5, 0, 1.0), o + Vector3(6.5, 0, 1.0), H, paint, [[2.5, 3.4], [5.4, 6.3], [8.85, 10.1], [11.85, 12.7]])   # v0.27.3: anne-baba odası kapısı genişledi
	wall(w, o + Vector3(-2.2, 0, 1.0), o + Vector3(-2.2, 0, 5.0), H, paint_room)
	wall(w, o + Vector3(1.8, 0, 1.0), o + Vector3(1.8, 0, 5.0), H, paint_kid)
	wall(w, o + Vector3(4.6, 0, 1.0), o + Vector3(4.6, 0, 5.0), H, paint)

	w.box(Vector3(0.02, H, 3.9), o + Vector3(-6.41, H * 0.5, 3.0), paint_room, false)
	w.box(Vector3(4.2, H, 0.02), o + Vector3(-4.35, H * 0.5, 4.91), paint_room, false)
	w.box(Vector3(3.9, H, 0.02), o + Vector3(-0.2, H * 0.5, 4.91), paint_kid, false)

	wall(w, o + Vector3(0.5, 0, -5.0), o + Vector3(0.5, 0, -0.6), H, paint, [[0.6, 1.6]])
	wall(w, o + Vector3(2.4, 0, -0.6), o + Vector3(6.5, 0, -0.6), H, paint)

	for dd in [[o + Vector3(2.95, 2.35, 0.9), "ANNEMLERİN ODASI"], [o + Vector3(5.85, 2.35, 0.9), "BANYO"]]:
		w.label(dd[1], dd[0], 20, Color(0.95, 0.9, 0.8), PI, 4)
	_home_extra_rooms(w, o, H, paint, parquet, dark_wood, white, metal, wood, window_mat, tul, curtain, velvet, pillow, rug_red, rug_blue, rug_cream)

	w.box(Vector3(0.08, 2.15, 1.0), o + Vector3(6.44, 1.075, 0.2), dark_wood, false)
	w.box(Vector3(0.05, 0.05, 0.16), o + Vector3(6.38, 1.0, -0.15), metal, false)
	w.box(Vector3(0.9, 0.01, 0.6), o + Vector3(5.9, 0.012, 0.2), Tex.color_mat(Color(0.35, 0.22, 0.12), 1.0), false)
	w.box(Vector3(1.1, 0.5, 0.35), o + Vector3(3.6, 0.25, 0.8), wood)
	for k in 4:
		w.box(Vector3(0.12, 0.08, 0.26), o + Vector3(3.2 + k * 0.25, 0.54, 0.78), Tex.color_mat(Color.from_hsv(0.05 * k, 0.3, 0.25 + 0.15 * (k % 2))), false)
	w.box(Vector3(0.6, 0.9, 0.03), o + Vector3(3.6, 1.6, 0.97), Tex.color_mat(Color(0.8, 0.88, 0.92), 0.04, 0.9), false)
	for k in 3:
		w.box(Vector3(0.05, 0.05, 0.1), o + Vector3(5.0 + k * 0.3, 1.75, -0.52), metal, false)
	w.box(Vector3(0.45, 0.9, 0.12), o + Vector3(5.3, 1.25, -0.48), Tex.color_mat(Color(0.2, 0.22, 0.28)), false)



	sofa(w, o + Vector3(-6.0, 0, -2.2), 3.8, false, Vector3(1, 0, 0), velvet, pillow)
	sofa(w, o + Vector3(-4.0, 0, -4.5), 2.4, true, Vector3(0, 0, 1), velvet, pillow)

	w.box(Vector3(3.4, 0.012, 2.5), o + Vector3(-3.5, 0.008, -2.1), rug_red, false)
	w.box(Vector3(3.0, 0.012, 2.1), o + Vector3(-3.5, 0.016, -2.1), rug_blue, false)
	w.box(Vector3(2.7, 0.012, 1.8), o + Vector3(-3.5, 0.024, -2.1), rug_red, false)
	for k in 3:
		w.box(Vector3(0.5, 0.012, 0.5), o + Vector3(-4.4 + k * 0.9, 0.032, -2.1), rug_cream, false, PI * 0.25)

	w.box(Vector3(1.1, 0.06, 0.6), o + Vector3(-3.9, 0.42, -2.2), dark_wood, true)
	for p in [Vector3(-4.3, 0.2, -2.4), Vector3(-3.5, 0.2, -2.4), Vector3(-4.3, 0.2, -2.0), Vector3(-3.5, 0.2, -2.0)]:
		w.box(Vector3(0.05, 0.4, 0.05), o + p, dark_wood, false)
	var tea: = Tex.color_mat(Color(0.62, 0.18, 0.06, 0.85), 0.05)
	for k in 3:
		w.cylinder(0.028, 0.08, o + Vector3(-4.2 + k * 0.22, 0.49, -2.1 - (k % 2) * 0.12), tea)
		w.cylinder(0.045, 0.006, o + Vector3(-4.2 + k * 0.22, 0.452, -2.1 - (k % 2) * 0.12), white)
	w.cylinder(0.14, 0.04, o + Vector3(-3.6, 0.47, -2.3), white)
	for k in 6:
		w.sphere(0.025, o + Vector3(-3.66 + (k % 3) * 0.05, 0.5, -2.33 + (k / 3) * 0.05), Tex.color_mat(Color(0.75, 0.6, 0.35)))

	w.box(Vector3(0.5, 0.5, 1.9), o + Vector3(0.2, 0.25, -1.8), dark_wood)
	w.box(Vector3(0.06, 0.78, 1.32), o + Vector3(0.25, 1.05, -1.8), Tex.color_mat(Color(0.03, 0.03, 0.035), 0.15, 0.3), false)
	var screen: = Tex.emissive_mat(Color(0.35, 0.5, 0.75), 0.6)
	w.box(Vector3(0.01, 0.7, 1.24), o + Vector3(0.215, 1.05, -1.8), screen, false)
	w.box(Vector3(0.2, 0.3, 0.2), o + Vector3(0.2, 0.65, -2.55), Tex.color_mat(Color(0.1, 0.1, 0.1)), false)
	w.box(Vector3(0.25, 0.08, 0.15), o + Vector3(0.2, 0.54, -1.2), Tex.color_mat(Color(0.12, 0.12, 0.12)), false)

	w.box(Vector3(1.6, 1.9, 0.45), o + Vector3(-1.2, 0.95, -4.75), dark_wood)
	w.box(Vector3(1.4, 1.0, 0.02), o + Vector3(-1.2, 1.35, -4.52), glass, false)
	for row in 2:
		for k in 5:
			rot_x_disc(w, 0.08, o + Vector3(-1.75 + k * 0.27, 1.05 + row * 0.45, -4.62), white, 0.01)

	w.box(Vector3(1.8, 1.3, 0.04), o + Vector3(-3.9, 1.55, -4.97), window_mat, false)
	w.box(Vector3(1.9, 0.06, 0.12), o + Vector3(-3.9, 0.88, -4.9), white, false)
	w.box(Vector3(1.9, 1.6, 0.02), o + Vector3(-3.9, 1.55, -4.86), tul, false)
	for sx in [-1.2, 1.2]:
		w.box(Vector3(0.5, 2.3, 0.05), o + Vector3(-3.9 + sx, 1.3, -4.83), curtain, false)
	w.box(Vector3(2.8, 0.05, 0.05), o + Vector3(-3.9, 2.5, -4.85), metal, false)

	rot_x_disc(w, 0.17, o + Vector3(-1.2, 2.25, -4.5), white, 0.03)
	w.box(Vector3(0.012, 0.13, 0.01), o + Vector3(-1.2, 2.29, -4.48), Tex.color_mat(Color(0.05, 0.05, 0.05)), false)
	w.box(Vector3(0.1, 0.012, 0.01), o + Vector3(-1.16, 2.25, -4.48), Tex.color_mat(Color(0.05, 0.05, 0.05)), false)
	var frame: = Tex.color_mat(Color(0.75, 0.6, 0.3), 0.4, 0.6)
	for k in 3:
		var fp: = o + Vector3(-6.43, 1.75 + (k % 2) * 0.25, -3.2 + k * 0.9)
		w.box(Vector3(0.03, 0.42, 0.34), fp, frame, false)
		w.box(Vector3(0.02, 0.34, 0.26), fp + Vector3(0.012, 0, 0), Tex.color_mat(Color.from_hsv(0.08 + k * 0.05, 0.25, 0.55)), false)

	w.cylinder(0.18, 0.35, o + Vector3(0.0, 0.17, -4.6), Tex.color_mat(Color(0.65, 0.32, 0.18)), true)
	for k in 7:
		var a: = k * TAU / 7.0
		w.box(Vector3(0.06, 0.55, 0.16), o + Vector3(cos(a) * 0.08, 0.6, -4.6 + sin(a) * 0.08), Tex.color_mat(Color(0.15, 0.45, 0.18)), false, a)

	w.cylinder(0.01, 0.4, o + Vector3(-3.5, H - 0.2, -2.1), metal)
	w.sphere(0.22, o + Vector3(-3.5, H - 0.48, -2.1), Tex.emissive_mat(Color(1.0, 0.88, 0.65), 1.4))
	omni(w, o + Vector3(-3.5, H - 0.7, -2.1), 7.5, 1.25)


	var counter_top: = Tex.color_mat(Color(0.86, 0.85, 0.82), 0.2)
	var cab: = Tex.color_mat(Color(0.9, 0.86, 0.78), 0.6)
	w.box(Vector3(4.6, 0.86, 0.6), o + Vector3(3.3, 0.43, -4.68), cab)
	w.box(Vector3(4.7, 0.04, 0.64), o + Vector3(3.3, 0.88, -4.66), counter_top, false)
	for k in 6:
		w.box(Vector3(0.02, 0.6, 0.01), o + Vector3(1.4 + k * 0.76, 0.45, -4.37), Tex.color_mat(Color(0.7, 0.66, 0.6)), false)

	w.box(Vector3(3.2, 0.7, 0.35), o + Vector3(2.7, 1.95, -4.8), cab, false)

	w.box(Vector3(0.7, 0.05, 0.45), o + Vector3(2.2, 0.885, -4.66), metal, false)
	w.cylinder(0.015, 0.3, o + Vector3(2.2, 1.05, -4.88), metal)

	w.box(Vector3(0.62, 0.02, 0.55), o + Vector3(3.9, 0.9, -4.66), Tex.color_mat(Color(0.05, 0.05, 0.05), 0.2), false)
	for p in [Vector3(-0.15, 0, -0.12), Vector3(0.15, 0, -0.12), Vector3(-0.15, 0, 0.12), Vector3(0.15, 0, 0.12)]:
		w.cylinder(0.07, 0.015, o + Vector3(3.9, 0.915, -4.66) + p, Tex.color_mat(Color(0.2, 0.2, 0.2)))
	w.cylinder(0.11, 0.17, o + Vector3(3.75, 1.0, -4.78), metal)
	w.cylinder(0.08, 0.14, o + Vector3(3.75, 1.15, -4.78), metal)
	w.box(Vector3(0.6, 0.06, 0.45), o + Vector3(3.9, 2.25, -4.75), metal, false)

	w.box(Vector3(0.7, 1.85, 0.68), o + Vector3(6.05, 0.925, -4.55), white)
	w.box(Vector3(0.02, 0.5, 0.04), o + Vector3(5.72, 1.3, -4.2), metal, false)
	for k in 4:
		w.box(Vector3(0.01, 0.07, 0.07), o + Vector3(5.695, 1.1 + k * 0.12, -4.4 + (k % 2) * 0.15), Tex.color_mat(Color.from_hsv(k * 0.23, 0.7, 0.9)), false)

	w.box(Vector3(0.04, 1.0, 1.2), o + Vector3(6.47, 1.6, -2.6), window_mat, false)
	w.box(Vector3(0.02, 1.2, 1.3), o + Vector3(6.4, 1.6, -2.6), tul, false)

	w.box(Vector3(1.3, 0.05, 0.85), o + Vector3(3.6, 0.76, -2.45), Tex.color_mat(Color(0.95, 0.93, 0.88), 0.5), true)
	w.box(Vector3(1.32, 0.012, 0.87), o + Vector3(3.6, 0.79, -2.45), Tex.color_mat(Color(0.8, 0.2, 0.2), 0.9), false)
	for p in [Vector3(-0.58, 0, -0.36), Vector3(0.58, 0, -0.36), Vector3(-0.58, 0, 0.36), Vector3(0.58, 0, 0.36)]:
		w.box(Vector3(0.05, 0.74, 0.05), o + Vector3(3.6, 0.37, -2.45) + p, wood, false)
	for cx in [3.0, 4.2]:
		w.box(Vector3(0.42, 0.04, 0.42), o + Vector3(cx, 0.45, -1.72), wood, false)
		w.box(Vector3(0.42, 0.5, 0.04), o + Vector3(cx, 0.72, -1.5), wood, false)
	w.box(Vector3(0.04, 0.5, 0.42), o + Vector3(2.68, 0.72, -2.45), wood, false)
	w.box(Vector3(0.42, 0.04, 0.42), o + Vector3(2.88, 0.45, -2.45), wood, false)
	for k in 4:
		w.cylinder(0.1, 0.01, o + Vector3(3.15 + k * 0.3, 0.8, -2.45), white)
	w.cylinder(0.12, 0.03, o + Vector3(3.6, 0.82, -2.3), Tex.color_mat(Color(0.75, 0.55, 0.3)))
	w.cylinder(0.035, 0.08, o + Vector3(3.3, 0.84, -2.65), tea)
	w.cylinder(0.035, 0.08, o + Vector3(3.9, 0.84, -2.65), tea)
	w.sphere(0.04, o + Vector3(3.5, 0.83, -2.6), Tex.color_mat(Color(0.95, 0.95, 0.9)))
	for k in 5:
		w.sphere(0.018, o + Vector3(3.72 + (k % 3) * 0.03, 0.82, -2.58 + (k / 3) * 0.03), Tex.color_mat(Color(0.1, 0.1, 0.08)))
	w.box(Vector3(1.2, 0.04, 0.6), o + Vector3(3.5, H - 0.03, -2.6), Tex.emissive_mat(Color(1.0, 0.97, 0.9), 1.2), false)
	omni(w, o + Vector3(3.5, H - 0.4, -2.6), 5.5, 1.1, Color(1.0, 0.96, 0.9))
	omni(w, o + Vector3(4.6, H - 0.4, 0.2), 3.2, 0.5)


	w.box(Vector3(1.05, 0.38, 2.05), o + Vector3(-5.9, 0.19, 3.85), wood)
	w.box(Vector3(1.0, 0.16, 1.95), o + Vector3(-5.9, 0.46, 3.85), Tex.color_mat(Color(0.95, 0.95, 0.95)), false)
	w.box(Vector3(1.02, 0.08, 1.4), o + Vector3(-5.9, 0.56, 3.55), Tex.color_mat(Color(0.1, 0.12, 0.28), 0.95), false)
	w.box(Vector3(0.7, 0.13, 0.36), o + Vector3(-5.9, 0.6, 4.6), Tex.color_mat(Color(0.92, 0.92, 0.9)), false)
	w.box(Vector3(1.05, 0.8, 0.08), o + Vector3(-5.9, 0.6, 4.88), wood, false)

	w.box(Vector3(0.6, 2.2, 1.3), o + Vector3(-2.55, 1.1, 3.4), dark_wood)
	w.box(Vector3(0.02, 1.9, 0.01), o + Vector3(-2.86, 1.1, 3.4), Tex.color_mat(Color(0.1, 0.07, 0.04)), false)
	for zz in [3.3, 3.5]:
		w.box(Vector3(0.03, 0.15, 0.03), o + Vector3(-2.87, 1.15, zz), metal, false)

	w.box(Vector3(1.2, 0.05, 0.6), o + Vector3(-4.3, 0.75, 4.62), wood, true)
	w.box(Vector3(0.05, 0.73, 0.55), o + Vector3(-4.85, 0.37, 4.62), wood, false)
	w.box(Vector3(0.05, 0.73, 0.55), o + Vector3(-3.75, 0.37, 4.62), wood, false)
	w.box(Vector3(0.55, 0.4, 0.06), o + Vector3(-4.3, 1.02, 4.72), Tex.color_mat(Color(0.08, 0.08, 0.09), 0.3), false)
	w.box(Vector3(0.5, 0.33, 0.01), o + Vector3(-4.3, 1.02, 4.685), Tex.emissive_mat(Color(0.2, 0.45, 0.3), 0.5), false)
	w.box(Vector3(0.45, 0.02, 0.15), o + Vector3(-4.3, 0.785, 4.45), Tex.color_mat(Color(0.12, 0.12, 0.12)), false)
	w.box(Vector3(0.45, 0.05, 0.45), o + Vector3(-4.3, 0.47, 4.0), Tex.color_mat(Color(0.12, 0.12, 0.14)), false)
	w.box(Vector3(1.2, 1.0, 0.04), o + Vector3(-4.3, 1.75, 4.97), window_mat, false)
	w.box(Vector3(1.3, 1.2, 0.02), o + Vector3(-4.3, 1.7, 4.88), tul, false)

	w.box(Vector3(0.02, 0.9, 0.62), o + Vector3(-6.385, 1.75, 2.4), Tex.color_mat(Color(0.08, 0.08, 0.1)), false)
	w.label("HIRT", o + Vector3(-6.372, 1.98, 2.4), 56, Color(0.95, 0.2, 0.15), PI * 0.5, 6)
	w.label("MAHALLE\nBİZİM", o + Vector3(-6.372, 1.46, 2.4), 20, Color(0.95, 0.95, 0.9), PI * 0.5, 4)
	for k in 6:
		w.box(Vector3(0.02, 0.2, 0.18), o + Vector3(-6.385, 2.45, 1.55 + k * 0.18 + 1.6), Tex.color_mat(Color(0.75, 0.08, 0.08) if k % 2 == 0 else Color(0.95, 0.85, 0.1)), false)
	w.cylinder(0.01, 0.8, o + Vector3(-2.75, H - 0.4, 1.8), metal)
	w.cylinder(0.17, 0.85, o + Vector3(-2.75, 1.55, 1.8), Tex.color_mat(Color(0.5, 0.08, 0.08), 0.6), true)
	for k in 2:
		w.cylinder(0.022, 0.32, o + Vector3(-5.2 + k * 0.4, 0.06, 1.5), metal)
		w.box(Vector3(0.1, 0.1, 0.1), o + Vector3(-5.2 + k * 0.4, 0.06, 1.36), Tex.color_mat(Color(0.08, 0.08, 0.08)), false)
	w.label("ODAM", o + Vector3(-3.55, 2.35, 0.9), 26, Color(1, 0.85, 0.4), PI, 5)
	omni(w, o + Vector3(-4.3, H - 0.4, 3.0), 4.6, 0.85)


	w.box(Vector3(1.7, 0.32, 0.85), o + Vector3(-0.6, 0.16, 4.45), wood)
	w.box(Vector3(1.65, 0.12, 0.8), o + Vector3(-0.6, 0.38, 4.45), Tex.color_mat(Color(0.25, 0.55, 0.85), 0.95), false)
	for k in 5:
		w.box(Vector3(0.08, 0.005, 0.08), o + Vector3(-1.2 + k * 0.3, 0.442, 4.3 + (k % 2) * 0.25), Tex.color_mat(Color(1, 0.9, 0.2)), false, PI * 0.25)
	w.box(Vector3(0.6, 0.05, 1.1), o + Vector3(1.45, 0.66, 2.3), Tex.color_mat(Color(0.95, 0.95, 0.95)), true)
	for k in 5:
		w.box(Vector3(0.22, 0.03, 0.3), o + Vector3(1.5, 0.7 + k * 0.03, 2.0), Tex.color_mat(Color.from_hsv(k * 0.18, 0.6, 0.8)), false)
	w.box(Vector3(0.35, 0.4, 0.15), o + Vector3(1.1, 0.2, 3.3), Tex.color_mat(Color(0.85, 0.15, 0.2)), false)
	w.box(Vector3(0.38, 0.05, 0.38), o + Vector3(0.9, 0.42, 2.3), Tex.color_mat(Color(0.2, 0.5, 0.9)), false)
	w.sphere(0.11, o + Vector3(-1.5, 0.11, 1.6), Tex.color_mat(Color(0.95, 0.95, 0.95)))
	w.box(Vector3(0.18, 0.08, 0.32), o + Vector3(0.2, 0.04, 1.8), Tex.color_mat(Color(0.85, 0.1, 0.1), 0.3, 0.4), false, 0.4)
	for k in 6:
		w.box(Vector3(0.06, 0.06, 0.06), o + Vector3(-0.6 + (k % 3) * 0.08, 0.03 + (k / 3) * 0.06, 2.1), Tex.color_mat(Color.from_hsv(k * 0.15, 0.8, 0.9)), false)
	w.box(Vector3(0.02, 0.5, 0.7), o + Vector3(-2.105, 1.6, 3.0), Tex.color_mat(Color(0.95, 0.95, 0.9)), false)
	w.label("EFE", o + Vector3(-2.09, 1.6, 3.0), 30, Color(0.2, 0.4, 0.9), PI * 0.5, 3)
	w.label("EFE'NİN ODASI", o + Vector3(-0.75, 2.35, 0.9), 22, Color(0.6, 0.85, 1.0), PI, 5)
	omni(w, o + Vector3(-0.2, H - 0.4, 3.0), 4.2, 0.75)

	w.points["home_interior"] = o + Vector3(5.6, 0.2, 0.2)
	w.points["home_exit"] = o + Vector3(6.1, 0, 0.2)
	w.points["home_bed"] = o + Vector3(-5.0, 0, 3.4)
	w.points["home_wardrobe"] = o + Vector3(-3.0, 0, 3.4)
	w.points["home_wake"] = o + Vector3(-4.8, 0.2, 2.4)
	w.points["home_pc"] = o + Vector3(-4.3, 0.0, 3.95)
	w.safe_zones.append([o, 9.0])



static func _home_extra_rooms(w: WorldBuilder, o: Vector3, H: float, paint: Material, parquet: Material, dark_wood: Material, 
		white: Material, metal: Material, wood: Material, window_mat: Material, tul: Material, curtain: Material, 
		velvet: Material, pillow: Material, rug_red: Material, rug_blue: Material, rug_cream: Material) -> void :

	var lilac: = Tex.color_mat(Color(0.86, 0.8, 0.88), 0.9)
	w.box(Vector3(2.7, H, 0.02), o + Vector3(3.2, H * 0.5, 4.91), lilac, false)
	w.box(Vector3(1.6, 0.38, 2.0), o + Vector3(3.2, 0.19, 3.85), dark_wood)
	w.box(Vector3(1.55, 0.18, 1.95), o + Vector3(3.2, 0.47, 3.85), Tex.color_mat(Color(0.96, 0.95, 0.93)), false)
	w.box(Vector3(1.58, 0.08, 1.35), o + Vector3(3.2, 0.58, 3.55), Tex.color_mat(Color(0.55, 0.2, 0.3), 0.95), false)
	for px in [2.85, 3.55]:
		w.box(Vector3(0.6, 0.14, 0.34), o + Vector3(px, 0.62, 4.6), Tex.color_mat(Color(0.95, 0.94, 0.9)), false)
	w.box(Vector3(1.65, 1.0, 0.08), o + Vector3(3.2, 0.7, 4.88), dark_wood, false)
	for nx in [2.15, 4.25]:
		w.box(Vector3(0.45, 0.5, 0.4), o + Vector3(nx, 0.25, 4.6), dark_wood)
		w.cylinder(0.08, 0.3, o + Vector3(nx, 0.65, 4.6), Tex.color_mat(Color(0.95, 0.85, 0.6), 0.6))
	w.box(Vector3(0.6, 2.1, 1.3), o + Vector3(4.25, 1.05, 2.0), dark_wood)
	# v0.27.3: şifonyer kapının önünü kapatıyordu; batı duvarına alındı
	w.box(Vector3(0.45, 0.8, 1.0), o + Vector3(2.07, 0.4, 2.55), dark_wood)
	w.box(Vector3(0.03, 0.8, 0.6), o + Vector3(1.86, 1.35, 2.55), Tex.color_mat(Color(0.8, 0.88, 0.92), 0.04, 0.9), false)
	w.box(Vector3(2.0, 0.012, 1.4), o + Vector3(3.2, 0.01, 2.35), rug_cream, false)
	w.box(Vector3(1.0, 1.0, 0.04), o + Vector3(3.2, 1.75, 4.97), window_mat, false)
	omni(w, o + Vector3(3.2, H - 0.4, 3.0), 5.0, 1.15)

	var btile: = Tex.pbr("tiles", Vector3(0.5, 0.5, 0.5), Tex.tiles(Color(0.82, 0.9, 0.95), Color(0.65, 0.75, 0.82)), 1.0)
	w.box(Vector3(1.8, 0.012, 3.9), o + Vector3(5.55, 0.008, 3.0), btile, false)
	w.box(Vector3(0.02, 1.4, 3.9), o + Vector3(6.4, 0.7, 3.0), btile, false)
	w.box(Vector3(1.8, 1.4, 0.02), o + Vector3(5.55, 0.7, 4.9), btile, false)
	w.box(Vector3(0.4, 0.42, 0.55), o + Vector3(6.1, 0.21, 2.0), white)
	w.box(Vector3(0.38, 0.4, 0.18), o + Vector3(6.25, 0.6, 2.0), white, false)
	w.box(Vector3(0.45, 0.15, 0.38), o + Vector3(6.2, 0.82, 3.0), white, false)
	w.box(Vector3(0.1, 0.8, 0.1), o + Vector3(6.25, 0.4, 3.0), white, false)
	w.box(Vector3(0.02, 0.6, 0.45), o + Vector3(6.38, 1.45, 3.0), Tex.color_mat(Color(0.8, 0.88, 0.92), 0.04, 0.9), false)
	w.box(Vector3(0.9, 0.08, 0.9), o + Vector3(5.85, 0.04, 4.35), white, false)
	w.box(Vector3(0.9, 1.9, 0.02), o + Vector3(5.85, 1.15, 3.88), Tex.color_mat(Color(0.3, 0.55, 0.75, 0.6), 0.6), false)
	w.cylinder(0.05, 0.05, o + Vector3(6.2, 2.0, 4.6), metal)
	w.box(Vector3(0.6, 0.85, 0.6), o + Vector3(5.0, 0.43, 4.5), white)
	w.cylinder(0.2, 0.02, o + Vector3(5.0, 0.5, 4.19), Tex.color_mat(Color(0.3, 0.35, 0.4), 0.1, 0.6))
	omni(w, o + Vector3(5.5, H - 0.4, 3.0), 4.0, 1.1, Color(0.95, 0.98, 1.0))

	var room_o: = o + Vector3(-8.5, 0, -2.0)
	w.box(Vector3(3.95, 0.2, 6.2), o + Vector3(-8.575, -0.1, -2.0), parquet)
	w.box(Vector3(3.95, 0.6, 6.2), o + Vector3(-8.575, H + 0.3, -2.0), paint, true)
	wall(w, o + Vector3(-10.5, 0, -5.0), o + Vector3(-6.5, 0, -5.0), H, paint)
	wall(w, o + Vector3(-10.5, 0, 1.0), o + Vector3(-6.5, 0, 1.0), H, paint)
	wall(w, o + Vector3(-10.5, 0, -5.0), o + Vector3(-10.5, 0, 1.0), H, paint)
	var cream: = Tex.color_mat(Color(0.95, 0.9, 0.78), 0.9)
	w.box(Vector3(0.02, H, 5.9), o + Vector3(-10.39, H * 0.5, -2.0), cream, false)
	w.box(Vector3(1.0, 0.05, 2.2), room_o + Vector3(0.2, 0.76, 0), dark_wood, true)
	for lp in [Vector3(-0.42, 0, -1.0), Vector3(0.42, 0, -1.0), Vector3(-0.42, 0, 1.0), Vector3(0.42, 0, 1.0)]:
		w.box(Vector3(0.06, 0.74, 0.06), room_o + Vector3(0.2, 0.37, 0) + lp, dark_wood, false)
	w.box(Vector3(1.02, 0.012, 1.4), room_o + Vector3(0.2, 0.79, 0), Tex.color_mat(Color(0.95, 0.93, 0.85), 0.9), false)
	for k in 3:
		for sx in [-1.0, 1.0]:
			var cp: = room_o + Vector3(0.2 + sx * 0.72, 0, -0.75 + k * 0.75)
			w.box(Vector3(0.42, 0.05, 0.42), cp + Vector3(0, 0.46, 0), dark_wood, false)
			w.box(Vector3(0.05, 0.55, 0.42), cp + Vector3(sx * 0.2, 0.75, 0), dark_wood, false)
	w.cylinder(0.12, 0.2, room_o + Vector3(0.2, 0.9, 0), Tex.color_mat(Color(0.75, 0.5, 0.3), 0.3, 0.7))
	w.box(Vector3(0.45, 1.9, 1.6), o + Vector3(-10.2, 0.95, -3.2), dark_wood)
	w.box(Vector3(0.02, 1.0, 1.4), o + Vector3(-9.96, 1.35, -3.2), Tex.color_mat(Color(0.6, 0.75, 0.85, 0.3), 0.05), false)
	sofa(w, o + Vector3(-10.0, 0, -0.6), 2.2, false, Vector3(1, 0, 0), velvet, pillow)
	w.box(Vector3(1.6, 1.2, 0.04), o + Vector3(-8.5, 1.6, -4.97), window_mat, false)
	w.box(Vector3(1.7, 1.4, 0.02), o + Vector3(-8.5, 1.55, -4.86), tul, false)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.4, 2.2, 0.05), o + Vector3(-8.5 + sx * 1.05, 1.3, -4.83), curtain, false)
	w.box(Vector3(3.0, 0.012, 3.8), room_o + Vector3(0.2, 0.01, 0), rug_red, false)
	w.box(Vector3(2.6, 0.012, 3.4), room_o + Vector3(0.2, 0.018, 0), rug_blue, false)
	w.cylinder(0.01, 0.35, room_o + Vector3(0.2, H - 0.18, 0), metal)
	w.sphere(0.24, room_o + Vector3(0.2, H - 0.45, 0), Tex.emissive_mat(Color(1.0, 0.88, 0.65), 1.3))
	w.label("MİSAFİR ODASI", o + Vector3(-6.62, 2.35, 0.5), 20, Color(1, 0.88, 0.6), - PI * 0.5, 4)
	omni(w, room_o + Vector3(0.2, H - 0.6, 0), 6.0, 1.0)


static func build_station_exterior(w: WorldBuilder) -> void :
	var zf: = WorldBuilder.MAIN_HALF + WorldBuilder.WALK
	var x0: = 76.5
	var x1: = 97.5
	var depth: = 20.0
	var cx: = (x0 + x1) * 0.5
	var zc: = zf + depth * 0.5
	var wdt: = x1 - x0
	var white: = Tex.color_mat(Color(0.93, 0.93, 0.92), 0.6)
	var blue: = Tex.color_mat(Color(0.08, 0.2, 0.55), 0.45)
	var dark_glass: = Tex.color_mat(Color(0.1, 0.14, 0.2, 0.92), 0.05, 0.4)
	var metal: Material = w.m_metal

	w.box(Vector3(wdt, 4.0, depth), Vector3(cx, 2.0, zc), white)
	w.box(Vector3(wdt, 9.0, depth), Vector3(cx, 4.0 + 4.5, zc), w.m_facades[2])
	w.box(Vector3(wdt + 0.4, 0.5, depth + 0.4), Vector3(cx, 13.25, zc), w.m_roof, false)
	for fy in [4.0, 7.0, 10.0]:
		w.box(Vector3(wdt + 0.05, 0.35, 0.06), Vector3(cx, fy, zf - 0.03), blue, false)
	var occ: = OccluderInstance3D.new()
	var bo: = BoxOccluder3D.new()
	bo.size = Vector3(wdt - 0.3, 12.8, depth - 0.3)
	occ.occluder = bo
	occ.position = Vector3(cx, 6.5, zc)
	w.geo_root.add_child(occ)
	w.building_rects.append(Rect2(x0, zf, wdt, depth))

	for seg in [[x0 + 0.6, cx - 2.2], [cx + 2.2, x1 - 0.6]]:
		var sw: float = seg[1] - seg[0]
		w.box(Vector3(sw, 2.2, 0.05), Vector3((seg[0] + seg[1]) * 0.5, 1.9, zf - 0.03), dark_glass, false)

	for k in 3:
		w.box(Vector3(6.0 - k * 0.6, 0.15, 1.2 - k * 0.3), Vector3(cx, 0.075 + k * 0.15, zf - 0.6 + k * 0.15), w.m_concrete, k < 1)
	w.box(Vector3(8.0, 0.35, 2.3), Vector3(cx, 3.9, zf - 1.15), white, false)
	w.box(Vector3(8.05, 0.12, 2.35), Vector3(cx, 3.68, zf - 1.15), blue, false)
	for sx in [-3.6, 3.6]:
		w.cylinder(0.16, 3.7, Vector3(cx + sx, 1.85, zf - 2.0), white, true)
	w.box(Vector3(2.8, 2.6, 0.08), Vector3(cx, 1.3, zf - 0.04), dark_glass, false)
	w.box(Vector3(0.05, 2.6, 0.1), Vector3(cx, 1.3, zf - 0.09), metal, false)

	w.box(Vector3(7.4, 0.8, 0.1), Vector3(cx, 4.55, zf - 2.28), blue, false)
	w.label("İLÇE EMNİYET MÜDÜRLÜĞÜ", Vector3(cx, 4.55, zf - 2.35), 64, Color(1, 1, 1), PI, 6)
	w.label("POLİS", Vector3(cx, 11.6, zf - 0.08), 220, Color(0.1, 0.25, 0.65), PI, 10)
	w.label("155", Vector3(cx + 5.5, 2.8, zf - 0.08), 60, Color(0.1, 0.25, 0.65), PI, 6)

	var red: = Tex.color_mat(Color(0.82, 0.05, 0.08), 0.8)
	var wht: = Tex.color_mat(Color(0.98, 0.98, 0.98), 0.8)
	for px in [x0 + 2.0, x1 - 2.0]:
		var base: = Vector3(px, 0, zf - 1.6)
		w.cylinder(0.07, 8.0, base + Vector3(0, 4.0, 0), metal, true)
		w.sphere(0.1, base + Vector3(0, 8.05, 0), Tex.color_mat(Color(0.85, 0.7, 0.2), 0.3, 0.8))
		var fc: = base + Vector3(0.95, 7.2, 0)
		w.box(Vector3(1.8, 1.2, 0.02), fc, red, false)
		for sz in [-1.0, 1.0]:
			rot_x_disc(w, 0.3, fc + Vector3(-0.25, 0, sz * 0.012), wht, 0.004)
			rot_x_disc(w, 0.24, fc + Vector3(-0.18, 0, sz * 0.016), red, 0.004)
			w.label("★", fc + Vector3(0.18, 0, sz * 0.02), 40, Color(1, 1, 1), 0.0 if sz > 0 else PI, 0)

	w.box(Vector3(1.6, 2.4, 1.6), Vector3(x1 - 0.3, 1.2, zf - 1.1), white)
	w.box(Vector3(1.62, 0.6, 1.62), Vector3(x1 - 0.3, 1.6, zf - 1.1), dark_glass, false)
	w.box(Vector3(1.8, 0.15, 1.8), Vector3(x1 - 0.3, 2.47, zf - 1.1), blue, false)
	var x: = x0 + 1.0
	while x < x1 - 1.5:
		if absf(x - cx) > 3.4:
			w.cylinder(0.12, 0.8, Vector3(x, 0.4, WorldBuilder.MAIN_HALF + 0.45), Tex.color_mat(Color(0.15, 0.15, 0.17), 0.5, 0.4), true)
		x += 2.2
	var l: = OmniLight3D.new()
	l.position = Vector3(cx, 3.4, zf - 1.2)
	l.omni_range = 7.0
	l.light_energy = 0.9
	l.light_color = Color(0.85, 0.92, 1.0)
	w.geo_root.add_child(l)
	# v0.26: çatıda telsiz anteni ve çanaklar, cephede mavi LED şerit ve kameralar, kapı önünde X-ray turnike işareti
	w.cylinder(0.12, 9.0, Vector3(x1 - 3.0, 18.0, zc + 4.0), metal)
	for k in 4:
		w.box(Vector3(1.6 - k * 0.3, 0.05, 0.05), Vector3(x1 - 3.0, 15.0 + k * 2.0, zc + 4.0), metal, false)
	w.sphere(0.15, Vector3(x1 - 3.0, 22.6, zc + 4.0), Tex.emissive_mat(Color(1.0, 0.1, 0.1), 2.5))
	for k in 2:
		w.cylinder(0.7, 0.12, Vector3(x0 + 4.0 + k * 2.2, 14.2, zc + 3.0), Tex.color_mat(Color(0.9, 0.9, 0.92), 0.4), false)
		w.box(Vector3(0.1, 0.8, 0.1), Vector3(x0 + 4.0 + k * 2.2, 13.8, zc + 3.0), metal, false)
	w.box(Vector3(wdt + 0.1, 0.08, 0.06), Vector3(cx, 12.9, zf - 0.05), Tex.emissive_mat(Color(0.15, 0.4, 1.0), 2.0), false)
	for px in [x0 + 0.4, x1 - 0.4]:
		w.box(Vector3(0.18, 0.15, 0.35), Vector3(px, 3.7, zf - 0.25), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.4), false)
	w.label("7/24 AÇIK · İHBAR 155 · KAYIP EŞYA · RUHSAT", Vector3(cx, 3.3, zf - 2.33), 26, Color(0.85, 0.9, 1.0), PI, 3)
	w.points["karakol"] = Vector3(cx, 0.3, 5.0)
	w.points["pd_door_out"] = Vector3(cx, 0, zf - 1.3)
	w.points["pd_parking"] = [[Vector3(91.0, 0.3, 5.6), PI * 0.5, "polis"], [Vector3(96.2, 0.3, 5.6), PI * 0.5, "zirhli"]]
	w.shop_labels["Karakol"] = Vector3(cx, 0, zf)


static func build_station_interior(w: WorldBuilder) -> void :
	var o: = PD_O
	var H: = 3.2
	var floor_m: = Tex.pbr("tiles", Vector3(0.8, 0.8, 0.8), Tex.tiles(Color(0.82, 0.83, 0.84), Color(0.66, 0.68, 0.7)), 1.0)
	var upper: = Tex.color_mat(Color(0.93, 0.93, 0.9), 0.9)
	var lower: = Tex.color_mat(Color(0.55, 0.66, 0.78), 0.7)
	var blue: = Tex.color_mat(Color(0.08, 0.2, 0.55), 0.45)
	var wood: = Tex.color_mat(Color(0.45, 0.32, 0.2), 0.6)
	var metal: = Tex.color_mat(Color(0.6, 0.62, 0.65), 0.3, 0.8)
	var dark: = Tex.color_mat(Color(0.08, 0.08, 0.09), 0.4)
	var glass: = Tex.color_mat(Color(0.65, 0.8, 0.9, 0.25), 0.03)
	var bars: = Tex.color_mat(Color(0.25, 0.27, 0.3), 0.35, 0.85)
	var concrete: Material = w.m_concrete
	w.box(Vector3(24.4, 0.2, 18.4), o + Vector3(0, -0.1, 0), floor_m)
	w.box(Vector3(24.4, 0.6, 18.4), o + Vector3(0, H + 0.3, 0), upper, true)

	for seg in [[Vector3(-12, 0, -9), Vector3(12, 0, -9)], [Vector3(-12, 0, 9), Vector3(12, 0, 9)], [Vector3(-12, 0, -9), Vector3(-12, 0, 9)], [Vector3(12, 0, -9), Vector3(12, 0, 9)]]:
		# v0.26: doğu duvarında ek bina (operasyon kanadı) kapısı
		wall(w, o + seg[0], o + seg[1], H, upper, [[7.4, 9.6]] if seg[0].x == 12 else [], 0.3)
		var a: Vector3 = seg[0]
		var b: Vector3 = seg[1]
		var mid: = (a + b) * 0.5
		var inward: = - mid.normalized() * 0.16
		var along_x: = absf(b.x - a.x) > 0.1
		var sz: = Vector3(absf(b.x - a.x), 1.2, 0.02) if along_x else Vector3(0.02, 1.2, absf(b.z - a.z))
		w.box(sz, o + mid + Vector3(inward.x if not along_x else 0.0, 0.6, inward.z if along_x else 0.0), lower, false)

	w.box(Vector3(1.8, 2.4, 0.05), o + Vector3(-4, 1.2, 8.83), Tex.color_mat(Color(0.15, 0.2, 0.25, 0.9), 0.05), false)

	for sx in [-0.55, 0.55]:
		w.box(Vector3(0.12, 2.1, 0.45), o + Vector3(-4 + sx, 1.05, 7.6), Tex.color_mat(Color(0.75, 0.75, 0.72), 0.5), false)
	w.box(Vector3(1.22, 0.15, 0.45), o + Vector3(-4, 2.15, 7.6), Tex.color_mat(Color(0.75, 0.75, 0.72), 0.5), false)
	w.box(Vector3(0.3, 0.05, 0.05), o + Vector3(-4, 2.1, 7.37), Tex.emissive_mat(Color(0.2, 1.0, 0.3), 1.5), false)

	w.box(Vector3(13.0, 1.1, 0.7), o + Vector3(-5.5, 0.55, 2.0), Tex.color_mat(Color(0.85, 0.85, 0.83), 0.4))
	w.box(Vector3(13.0, 0.05, 0.8), o + Vector3(-5.5, 1.12, 2.0), wood, false)
	w.box(Vector3(13.0, 1.0, 0.03), o + Vector3(-5.5, 1.75, 2.15), glass, false)
	w.box(Vector3(13.0, 0.2, 0.7), o + Vector3(-5.5, 0.1, 2.0), blue, false)
	w.box(Vector3(5.0, 0.45, 0.06), o + Vector3(-3.0, 2.65, 2.3), blue, false)
	w.label("DANIŞMA — NÖBETÇİ AMİRLİĞİ", o + Vector3(-3.0, 2.65, 2.34), 34, Color(1, 1, 1), 0.0, 4)

	w.box(Vector3(0.3, 1.0, 0.3), o + Vector3(1.4, 0.5, 2.0), metal)
	w.box(Vector3(0.3, 1.0, 0.3), o + Vector3(3.7, 0.5, 2.0), metal)
	w.box(Vector3(2.0, 0.05, 0.05), o + Vector3(2.55, 0.95, 2.0), Tex.color_mat(Color(0.85, 0.1, 0.1)), false)
	w.label("PERSONEL DIŞINDA\nGİRİLMEZ", o + Vector3(2.55, 1.55, 2.12), 26, Color(0.95, 0.2, 0.15), 0.0, 5)

	wall(w, o + Vector3(4, 0, 0), o + Vector3(4, 0, 9), H, upper)
	wall(w, o + Vector3(4, 0, -9), o + Vector3(4, 0, -3), H, upper)

	w.box(Vector3(1.0, H, 0.12), o + Vector3(4.5, H * 0.5, -3), upper)
	w.box(Vector3(6.0, H, 0.06), o + Vector3(9.0, H * 0.5, -3), glass)
	w.box(Vector3(6.0, 0.08, 0.1), o + Vector3(9.0, 1.0, -3), metal, false)
	w.label("KOMİSER", o + Vector3(5.5, 2.4, -2.94), 26, Color(0.1, 0.2, 0.5), 0.0, 3)

	wall(w, o + Vector3(-7, 0, -9), o + Vector3(-7, 0, -4), H, upper, [[3.8, 4.8]])
	wall(w, o + Vector3(-12, 0, -4), o + Vector3(-7, 0, -4), H, upper)
	w.label("EMANET", o + Vector3(-6.92, 2.4, -4.7), 26, Color(0.1, 0.2, 0.5), PI * 0.5, 3)
	w.box(Vector3(0.5, 2.2, 3.6), o + Vector3(-11.6, 1.1, -6.6), metal)
	for k in 1:
		for lvl in 4:
			for b in 4:
				w.box(Vector3(0.4, 0.3, 0.45), o + Vector3(-11.6, 0.35 + lvl * 0.55, -8.0 + b * 0.9), Tex.color_mat(Color(0.7, 0.58, 0.4) if (lvl + b) % 3 else Color(0.55, 0.45, 0.32)), false)

	for xw in [6.8, 9.4]:
		wall(w, o + Vector3(xw, 0, 3.5), o + Vector3(xw, 0, 9), H, concrete, [], 0.2)
	var bx: = 4.25
	while bx < 11.95:
		var in_door: = bx > 4.85 and bx < 6.15
		if not in_door:
			w.cylinder(0.025, H, o + Vector3(bx, H * 0.5, 3.5), bars)
		bx += 0.16
	w.box(Vector3(7.8, 0.08, 0.08), o + Vector3(8.1, 2.2, 3.5), bars, false)
	w.box(Vector3(7.8, 0.08, 0.08), o + Vector3(8.1, 0.15, 3.5), bars, false)

	w.box(Vector3(0.62, H, 0.1), o + Vector3(4.53, H * 0.5, 3.5), bars, false)
	_collider(w, Vector3(0.62, H, 0.1), o + Vector3(4.53, H * 0.5, 3.5))
	_collider(w, Vector3(5.85, H, 0.1), o + Vector3(9.075, H * 0.5, 3.5))
	for cxk in [5.5, 8.1, 10.7]:
		w.box(Vector3(2.3, 0.45, 0.6), o + Vector3(cxk, 0.225, 8.6), concrete)
		w.box(Vector3(0.5, 0.06, 0.3), o + Vector3(cxk - 0.6, 0.48, 8.6), Tex.color_mat(Color(0.35, 0.33, 0.3)), false)
	w.label("NEZARETHANE", o + Vector3(8.1, 2.75, 3.42), 30, Color(0.95, 0.85, 0.3), PI, 5)

	var door: = StaticBody3D.new()
	door.name = "HucreKapisi"
	door.collision_layer = 1
	var dcs: = CollisionShape3D.new()
	var dsh: = BoxShape3D.new()
	dsh.size = Vector3(1.3, H, 0.12)
	dcs.shape = dsh
	door.add_child(dcs)
	var k2: = 0.0
	while k2 < 1.25:
		var mi: = MeshInstance3D.new()
		var cm: = CylinderMesh.new()
		cm.top_radius = 0.025
		cm.bottom_radius = 0.025
		cm.height = H
		cm.radial_segments = 6
		mi.mesh = cm
		mi.material_override = bars
		mi.position = Vector3(-0.6 + k2, 0, 0)
		door.add_child(mi)
		k2 += 0.16
	var lock: = MeshInstance3D.new()
	var lb: = BoxMesh.new()
	lb.size = Vector3(0.18, 0.25, 0.12)
	lock.mesh = lb
	lock.material_override = metal
	lock.position = Vector3(0.5, -0.4, 0)
	door.add_child(lock)
	door.position = o + Vector3(5.5, H * 0.5, 3.5)
	w.geo_root.add_child(door)
	w.set_meta("cell_door", door)

	for dp in [Vector3(-4.0, 0, -1.2), Vector3(-0.6, 0, -1.2), Vector3(-4.0, 0, -6.0), Vector3(-0.6, 0, -6.0)]:
		w.box(Vector3(1.6, 0.05, 0.8), o + dp + Vector3(0, 0.75, 0), wood, true)
		w.box(Vector3(1.55, 0.72, 0.04), o + dp + Vector3(0, 0.37, -0.36), wood, false)
		w.box(Vector3(0.55, 0.38, 0.05), o + dp + Vector3(0, 1.0, -0.2), dark, false)
		w.box(Vector3(0.5, 0.32, 0.01), o + dp + Vector3(0, 1.0, -0.17), Tex.emissive_mat(Color(0.3, 0.55, 0.9), 0.7), false)
		w.box(Vector3(0.45, 0.02, 0.15), o + dp + Vector3(0, 0.785, 0.1), dark, false)
		w.box(Vector3(0.3, 0.06, 0.22), o + dp + Vector3(0.55, 0.8, 0.0), Tex.color_mat(Color(0.95, 0.95, 0.9)), false)
		w.box(Vector3(0.48, 0.05, 0.48), o + dp + Vector3(0, 0.47, 0.75), Tex.color_mat(Color(0.12, 0.12, 0.14)), false)
		w.box(Vector3(0.48, 0.55, 0.05), o + dp + Vector3(0, 0.78, 0.98), Tex.color_mat(Color(0.12, 0.12, 0.14)), false)
	for k in 4:
		w.box(Vector3(0.5, 1.35, 0.6), o + Vector3(-5.5 + k * 0.55, 0.675, -8.6), Tex.color_mat(Color(0.55, 0.57, 0.6), 0.4, 0.6))

	w.box(Vector3(0.04, 1.4, 3.2), o + Vector3(3.88, 1.75, -6.0), Tex.color_mat(Color(0.97, 0.97, 0.95), 0.3), false)
	w.label("ÇAKALLAR\nYokuşbaşı", o + Vector3(3.85, 2.25, -6.0), 26, Color(0.75, 0.1, 0.1), - PI * 0.5, 0)
	for p in [Vector3(0, 1.75, -6.0), Vector3(0, 1.35, -7.0), Vector3(0, 1.35, -5.0), Vector3(0, 1.35, -6.0)]:
		w.box(Vector3(0.02, 0.28, 0.22), o + Vector3(3.86, 0, 0) + p, Tex.color_mat(Color(0.55, 0.5, 0.45)), false)
	w.label("NECMİ?", o + Vector3(3.84, 1.55, -6.0), 16, Color(0.1, 0.1, 0.1), - PI * 0.5, 0)

	w.box(Vector3(2.0, 0.06, 0.95), o + Vector3(8.0, 0.78, -6.6), Tex.color_mat(Color(0.3, 0.18, 0.1), 0.4), true)
	w.box(Vector3(1.95, 0.74, 0.05), o + Vector3(8.0, 0.39, -6.2), Tex.color_mat(Color(0.3, 0.18, 0.1), 0.4), false)
	w.box(Vector3(0.6, 0.1, 0.6), o + Vector3(8.0, 0.5, -7.5), Tex.color_mat(Color(0.1, 0.06, 0.04), 0.5), false)
	w.box(Vector3(0.6, 0.85, 0.12), o + Vector3(8.0, 0.95, -7.85), Tex.color_mat(Color(0.1, 0.06, 0.04), 0.5), false)
	w.box(Vector3(0.32, 0.2, 0.05), o + Vector3(8.0, 0.92, -6.75), Tex.color_mat(Color(0.75, 0.6, 0.3), 0.3, 0.7), false)
	w.box(Vector3(1.8, 2.2, 0.4), o + Vector3(10.5, 1.1, -8.7), Tex.color_mat(Color(0.3, 0.18, 0.1), 0.5))
	for lvl in 4:
		for k in 8:
			w.box(Vector3(0.12, 0.35, 0.28), o + Vector3(9.8 + k * 0.2, 0.4 + lvl * 0.5, -8.5), Tex.color_mat(Color.from_hsv(k * 0.11 + lvl * 0.3, 0.45, 0.45)), false)
	w.cylinder(0.025, 2.2, o + Vector3(6.0, 1.1, -8.4), Tex.color_mat(Color(0.85, 0.7, 0.2), 0.3, 0.8))
	w.box(Vector3(0.03, 0.9, 1.3), o + Vector3(6.0, 1.7, -7.75), Tex.color_mat(Color(0.82, 0.05, 0.08), 0.8), false)
	w.label("★", o + Vector3(6.03, 1.7, -7.6), 40, Color(1, 1, 1), PI * 0.5, 0)

	for row in 2:
		var zr: = 4.2 + row * 2.4
		w.box(Vector3(0.5, 0.06, 2.4), o + Vector3(-11.3, 0.45, zr), metal, true)
		w.box(Vector3(0.06, 0.5, 2.4), o + Vector3(-11.55, 0.75, zr), metal, false)
		w.box(Vector3(0.4, 0.42, 0.06), o + Vector3(-11.3, 0.21, zr - 1.1), metal, false)
		w.box(Vector3(0.4, 0.42, 0.06), o + Vector3(-11.3, 0.21, zr + 1.1), metal, false)
		for k in 3:
			w.seats.append([o + Vector3(-11.25, 0, zr - 0.8 + k * 0.8), PI * 0.5, "pd_lobby"])
	w.box(Vector3(0.04, 1.3, 2.4), o + Vector3(3.86, 1.65, 6.0), Tex.color_mat(Color(0.55, 0.42, 0.28), 0.9), false)
	w.label("ARANANLAR", o + Vector3(3.83, 2.15, 6.0), 30, Color(0.75, 0.08, 0.08), - PI * 0.5, 3)
	var wanted_lbl: = w.label("—", o + Vector3(3.83, 1.5, 6.0), 18, Color(0.1, 0.1, 0.1), - PI * 0.5, 0)
	wanted_lbl.width = 220
	wanted_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	w.set_meta("wanted_board", wanted_lbl)
	w.box(Vector3(0.35, 1.2, 0.35), o + Vector3(-11.6, 0.6, 1.2) + Vector3(0, 0, 7.0), Tex.color_mat(Color(0.92, 0.92, 0.9)), true)
	w.cylinder(0.14, 0.4, o + Vector3(-11.6, 1.4, 8.2), Tex.color_mat(Color(0.5, 0.7, 0.95, 0.6), 0.05))

	for lp in [Vector3(-6, 0, 5.5), Vector3(0, 0, 5.5), Vector3(-6, 0, -1.5), Vector3(0, 0, -1.5), Vector3(-6, 0, -6.5), Vector3(0, 0, -6.5), Vector3(8, 0, -6), Vector3(8, 0, 1.6), Vector3(8, 0, 6.2)]:
		w.box(Vector3(1.2, 0.04, 0.3), o + lp + Vector3(0, H - 0.03, 0), Tex.emissive_mat(Color(0.92, 0.97, 1.0), 1.6), false)
	omni(w, o + Vector3(-4, H - 0.4, 5.5), 9.0, 1.2, Color(0.93, 0.97, 1.0))
	omni(w, o + Vector3(-4, H - 0.4, -3.5), 10.0, 1.15, Color(0.93, 0.97, 1.0))
	omni(w, o + Vector3(8, H - 0.4, 4.0), 7.0, 0.8, Color(0.9, 0.95, 1.0))
	omni(w, o + Vector3(8, H - 0.4, -6.0), 5.5, 1.0, Color(1.0, 0.95, 0.85))
	w.points["pd_spawn"] = o + Vector3(-4, 0.2, 7.2)
	w.points["pd_exit"] = o + Vector3(-4, 0, 8.3)
	w.points["pd_desk"] = o + Vector3(-3.0, 0, 2.9)
	w.points["pd_cell"] = o + Vector3(5.5, 0.2, 6.6)
	_station_annex(w, o, H, floor_m, upper, lower, blue, wood, metal, dark, bars)

## v0.26: Emniyet'in operasyon kanadı (doğu ek bina): koridor, sorgu odası + aynalı gözlem odası,
## kamera izleme / operasyon merkezi (ekran duvarı, şehir haritası), cephanelik, delil odası, K-9 köşesi.
static func _station_annex(w: WorldBuilder, o: Vector3, H: float, floor_m: Material, upper: Material, lower: Material, blue: Material,
		wood: Material, metal: Material, dark: Material, bars: Material) -> void :
	var ax0: = 12.0
	var ax1: = 23.4
	w.box(Vector3(ax1 - ax0, 0.2, 18.4), o + Vector3((ax0 + ax1) * 0.5, -0.1, 0), floor_m)
	w.box(Vector3(ax1 - ax0 + 0.2, 0.6, 18.4), o + Vector3((ax0 + ax1) * 0.5, H + 0.3, 0), upper, true)
	wall(w, o + Vector3(ax0, 0, -9), o + Vector3(ax1, 0, -9), H, upper, [], 0.3)
	wall(w, o + Vector3(ax0, 0, 9), o + Vector3(ax1, 0, 9), H, upper, [], 0.3)
	wall(w, o + Vector3(ax1, 0, -9), o + Vector3(ax1, 0, 9), H, upper, [], 0.3)
	# koridor duvarları (z ±1.6), oda kapıları
	wall(w, o + Vector3(ax0, 0, -1.6), o + Vector3(ax1, 0, -1.6), H, upper, [[1.2, 2.2], [7.0, 8.0]])
	wall(w, o + Vector3(ax0, 0, 1.6), o + Vector3(ax1, 0, 1.6), H, upper, [[1.2, 2.2], [7.0, 8.0]])
	w.box(Vector3(ax1 - ax0, 0.02, 1.2), o + Vector3((ax0 + ax1) * 0.5, 0.005, 0), blue, false)
	w.label("OPERASYON KANADI", o + Vector3(ax0 + 0.2, 2.6, 0), 34, Color(0.1, 0.2, 0.55), PI * 0.5, 4)
	# --- kuzey: sorgu odası (x 12–17.6) ve gözlem odası (17.6–23.4), arada aynalı cam
	var mirror: = Tex.color_mat(Color(0.55, 0.6, 0.65, 0.55), 0.02, 1.0)
	mirror.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wall(w, o + Vector3(17.6, 0, -9), o + Vector3(17.6, 0, -1.6), H, Tex.color_mat(Color(0.5, 0.52, 0.55), 0.7), [[2.0, 5.4]], 0.2, true)
	w.box(Vector3(0.05, 1.6, 3.4), o + Vector3(17.6, 1.6, -5.3), mirror, false)
	_collider(w, Vector3(0.2, H, 3.4), o + Vector3(17.6, H * 0.5, -5.3))
	var grey: = Tex.color_mat(Color(0.38, 0.4, 0.42), 0.8)
	w.box(Vector3(1.6, 0.06, 0.9), o + Vector3(14.8, 0.76, -5.3), metal, true)
	w.box(Vector3(0.08, 0.74, 0.08), o + Vector3(14.8, 0.37, -5.3), metal, false)
	for cz in [-6.2, -4.4]:
		w.box(Vector3(0.45, 0.05, 0.45), o + Vector3(14.8, 0.46, cz), grey, false)
		w.box(Vector3(0.45, 0.5, 0.05), o + Vector3(14.8, 0.72, cz + (-0.22 if cz < -5.3 else 0.22)), grey, false)
	w.box(Vector3(0.12, 0.1, 0.06), o + Vector3(14.9, 0.81, -5.3), Tex.color_mat(Color(0.7, 0.7, 0.72), 0.3, 0.9), false)
	w.cylinder(0.25, 0.25, o + Vector3(14.8, H - 0.6, -5.3), Tex.color_mat(Color(0.15, 0.15, 0.15), 0.5))
	w.box(Vector3(0.12, 0.1, 0.12), o + Vector3(12.4, H - 0.4, -8.6), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.4), false)
	w.label("SORGU 1", o + Vector3(14.8, 2.5, -1.75), 30, Color(0.1, 0.1, 0.12), PI, 3)
	# gözlem odası: ekranlar, kayıt cihazı, sandalyeler
	w.box(Vector3(0.6, 0.75, 3.0), o + Vector3(18.4, 0.38, -5.3), wood, true)
	for k in 2:
		w.box(Vector3(0.05, 0.4, 0.6), o + Vector3(18.2, 1.0, -6.0 + k * 1.4), dark, false)
		w.box(Vector3(0.02, 0.34, 0.54), o + Vector3(18.17, 1.0, -6.0 + k * 1.4), Tex.emissive_mat(Color(0.35, 0.55, 0.45), 0.7), false)
	w.label("GÖZLEM", o + Vector3(20.5, 2.5, -1.75), 30, Color(0.1, 0.1, 0.12), PI, 3)
	# --- güney: operasyon / kamera merkezi (x 12–18) ve cephanelik (18–23.4)
	wall(w, o + Vector3(18.0, 0, 1.6), o + Vector3(18.0, 0, 9), H, upper, [], 0.2)
	for r in 3:
		for c in 4:
			var sp: = o + Vector3(12.2, 1.0 + r * 0.62, 3.4 + c * 1.15)
			w.box(Vector3(0.06, 0.56, 1.05), sp, dark, false)
			w.box(Vector3(0.02, 0.5, 0.98), sp + Vector3(0.04, 0, 0), Tex.emissive_mat(Color.from_hsv(0.55 + (r * 4 + c) * 0.013, 0.35, 0.75), 0.9), false)
	w.box(Vector3(1.0, 0.06, 4.6), o + Vector3(13.4, 0.76, 5.1), Tex.color_mat(Color(0.2, 0.22, 0.25), 0.4), true)
	for k in 3:
		w.box(Vector3(0.05, 0.25, 0.4), o + Vector3(13.2, 0.95, 3.6 + k * 1.5), dark, false)
		w.box(Vector3(0.45, 0.05, 0.45), o + Vector3(14.3, 0.46, 3.6 + k * 1.5), Tex.color_mat(Color(0.1, 0.1, 0.12), 0.6), false)
	# şehir haritası (bölge sahipleri renkli işaretlerle)
	w.box(Vector3(3.2, 1.8, 0.04), o + Vector3(15.4, 1.7, 8.8), Tex.color_mat(Color(0.86, 0.85, 0.78), 0.9), false)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 155
	for k in 18:
		w.sphere(0.04, o + Vector3(14.0 + rng.randf() * 2.8, 0.95 + rng.randf() * 1.5, 8.76), Tex.color_mat([Color(0.85, 0.1, 0.1), Color(0.1, 0.3, 0.85), Color(0.95, 0.75, 0.1)][k % 3], 0.4))
	w.label("ŞEHİR SUÇ HARİTASI", o + Vector3(15.4, 2.75, 8.75), 26, Color(0.1, 0.1, 0.12), PI, 3)
	w.label("OPERASYON MERKEZİ", o + Vector3(14.8, 2.5, 1.75), 28, Color(0.1, 0.1, 0.12), 0.0, 3)
	# cephanelik: parmaklık arkasında tüfek rafları, yelekler, kalkanlar, kask
	w.box(Vector3(5.2, 0.06, 0.06), o + Vector3(20.7, 2.4, 3.2), bars, false)
	for k in 13:
		w.box(Vector3(0.04, 2.4, 0.04), o + Vector3(18.3 + k * 0.4, 1.2, 3.2), bars, false)
	_collider(w, Vector3(5.2, 2.4, 0.15), o + Vector3(20.7, 1.2, 3.2))
	for k in 8:
		w.box(Vector3(0.06, 1.0, 0.12), o + Vector3(23.1, 1.3, 4.4 + k * 0.5), dark, false, 0.0)
		w.box(Vector3(0.05, 0.2, 0.05), o + Vector3(23.05, 0.85, 4.4 + k * 0.5), Tex.color_mat(Color(0.3, 0.2, 0.1), 0.5), false)
	for k in 4:
		w.box(Vector3(0.5, 0.65, 0.12), o + Vector3(19.0 + k * 0.9, 1.5, 8.75), Tex.color_mat(Color(0.12, 0.14, 0.18), 0.7), false)
		w.label("POLİS", o + Vector3(19.0 + k * 0.9, 1.55, 8.68), 16, Color(1, 1, 1), PI, 0)
	for k in 3:
		w.box(Vector3(0.05, 1.1, 0.6), o + Vector3(18.4, 0.6, 5.0 + k * 0.8), Tex.color_mat(Color(0.6, 0.7, 0.8, 0.6), 0.1, 0.3), false)
		w.sphere(0.16, o + Vector3(19.3 + k * 0.5, 1.95, 4.6), Tex.color_mat(Color(0.1, 0.12, 0.2), 0.3))
	w.label("CEPHANELİK · YETKİSİZ GİRİLMEZ", o + Vector3(20.7, 2.6, 3.12), 22, Color(0.8, 0.1, 0.1), PI, 3)
	# koridor sonu: delil dolapları ve K-9 köşesi
	for k in 6:
		w.box(Vector3(0.5, 1.9, 0.5), o + Vector3(23.0, 0.95, -1.2 + k * 0.48), Tex.color_mat(Color(0.55, 0.58, 0.62), 0.35, 0.6), false)
	w.label("DELİL", o + Vector3(22.7, 2.2, 0), 26, Color(0.1, 0.1, 0.12), - PI * 0.5, 3)
	w.cylinder(0.5, 0.15, o + Vector3(20.5, 0.08, -1.0), Tex.color_mat(Color(0.5, 0.25, 0.15), 0.9))
	w.box(Vector3(0.3, 0.1, 0.2), o + Vector3(21.3, 0.05, -1.2), metal, false)
	w.label("K-9 \"Karabaş\"", o + Vector3(20.5, 1.4, -1.55), 22, Color(0.1, 0.1, 0.12), 0.0, 2)
	for lp in [Vector3(15, 0, 0), Vector3(20, 0, 0), Vector3(14.8, 0, -5.3), Vector3(20.5, 0, -5.3), Vector3(15, 0, 5.3), Vector3(20.7, 0, 6.0)]:
		w.box(Vector3(1.2, 0.04, 0.3), o + lp + Vector3(0, H - 0.03, 0), Tex.emissive_mat(Color(0.92, 0.97, 1.0), 1.6), false)
	omni(w, o + Vector3(17.5, H - 0.4, 0), 8.0, 1.0, Color(0.93, 0.97, 1.0))
	omni(w, o + Vector3(14.8, H - 0.6, -5.3), 4.0, 1.4, Color(1.0, 0.95, 0.8))
	omni(w, o + Vector3(15.0, H - 0.4, 5.3), 6.0, 0.7, Color(0.7, 0.85, 1.0))
	omni(w, o + Vector3(20.7, H - 0.4, 6.0), 5.0, 0.8, Color(0.93, 0.97, 1.0))
	omni(w, o + Vector3(20.5, H - 0.4, -5.3), 5.0, 0.6, Color(0.8, 0.9, 1.0))
	w.points["pd_kamera"] = o + Vector3(14.2, 0, 5.1)
	w.points["pd_sorgu"] = o + Vector3(16.6, 0, -5.3)
	w.points["pd_gozlem"] = o + Vector3(19.5, 0, -5.3)
	w.points["pd_cephanelik"] = o + Vector3(20.7, 0, 2.6)
	w.points["pd_delil"] = o + Vector3(22.2, 0, 0.0)
	w.points["pd_k9"] = o + Vector3(20.5, 0, -0.6)

static func _collider(w: WorldBuilder, size: Vector3, center: Vector3) -> void :
	var cs: = CollisionShape3D.new()
	var sh: = BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = center
	w._static_body.add_child(cs)


static func build_kose(w: WorldBuilder) -> void :
	var r: = KOSE_RECT
	var c: = Vector3(r.get_center().x, 0, r.get_center().y)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 5150
	var m_dirt: = Tex.pbr("dirt", Vector3(5, 5, 5), null, 1.0)
	var m_briket: = Tex.pbr("briket", Vector3(2, 2, 2), null, 1.0)
	var m_rust: = Tex.pbr("rust", Vector3(2, 2, 2), null, 1.0)
	var wood: = Tex.color_mat(Color(0.52, 0.38, 0.24), 0.9)
	w.box(Vector3(r.size.x, 0.05, r.size.y), Vector3(c.x, 0.025, c.z), m_dirt, false)

	wall(w, Vector3(r.position.x, 0, r.end.y - 0.1), Vector3(r.end.x, 0, r.end.y - 0.1), 0.95, m_briket, [[5.5, 12.5]], 0.25, false)
	wall(w, Vector3(r.position.x + 0.1, 0, r.position.y), Vector3(r.position.x + 0.1, 0, r.end.y), 1.25, m_briket, [[9.5, 13.0]], 0.25, false)
	w.box(Vector3(r.size.x, 2.6, 0.3), Vector3(c.x, 1.3, r.position.y + 0.15), m_briket)
	for k in 6:
		w.box(Vector3(0.4, 0.2, 0.2), Vector3(rng.randf_range(r.position.x + 1, r.end.x - 1), 0.1, rng.randf_range(r.position.y + 1, r.end.y - 1)), m_briket, false, rng.randf() * PI)

	var sofa_p: = Vector3(c.x - 2.0, 0, r.position.y + 2.0)
	sofa(w, sofa_p, 2.2, true, Vector3(0, 0, 1), Tex.color_mat(Color(0.42, 0.28, 0.2), 0.95), Tex.color_mat(Color(0.3, 0.32, 0.4), 0.95))
	w.seats.append([sofa_p + Vector3(-0.5, 0, 0.1), 0.0, "kose"])
	w.seats.append([sofa_p + Vector3(0.5, 0, 0.1), 0.0, "kose"])

	var tp: = Vector3(c.x + 1.5, 0, c.z - 2.5)
	w.cylinder(0.6, 0.06, tp + Vector3(0, 0.72, 0), wood, true)
	w.cylinder(0.18, 0.66, tp + Vector3(0, 0.36, 0), wood)
	w.cylinder(0.6, 0.06, tp + Vector3(0, 0.03, 0), wood)
	w.box(Vector3(0.5, 0.04, 0.35), tp + Vector3(0, 0.77, 0), Tex.color_mat(Color(0.35, 0.18, 0.08), 0.6), false)
	w.label("TAVLA", tp + Vector3(0, 0.795, 0), 14, Color(0.95, 0.85, 0.6), 0.0, 0).rotation.x = - PI * 0.5
	for k in 4:
		var a: = k * TAU / 4.0 + 0.4
		var sp: = tp + Vector3(cos(a) * 1.05, 0, sin(a) * 1.05)
		var yaw: = atan2(tp.x - sp.x, tp.z - sp.z)
		var col: = Color(0.95, 0.95, 0.95) if k % 2 == 0 else Color(0.8, 0.12, 0.1)
		w.box(Vector3(0.44, 0.04, 0.42), sp + Vector3(0, 0.44, 0), Tex.color_mat(col, 0.5), false, yaw)
		w.box(Vector3(0.44, 0.45, 0.04), sp + Vector3(0, 0.68, 0) - Vector3(sin(yaw), 0, cos(yaw)) * 0.2, Tex.color_mat(col, 0.5), false, yaw)
		w.seats.append([sp, yaw, "kose"])

	var bp: = Vector3(c.x - 3.0, 0, c.z + 3.2)
	w.cylinder(0.32, 0.9, bp + Vector3(0, 0.45, 0), m_rust, true)
	w.cylinder(0.27, 0.05, bp + Vector3(0, 0.88, 0), Tex.emissive_mat(Color(1.0, 0.45, 0.1), 3.0))
	var fl: = OmniLight3D.new()
	fl.position = bp + Vector3(0, 1.3, 0)
	fl.omni_range = 6.5
	fl.light_energy = 1.4
	fl.light_color = Color(1.0, 0.55, 0.25)
	fl.shadow_enabled = false
	w.geo_root.add_child(fl)
	w.fire_lights.append(fl)

	var gp: = Vector3(r.position.x + 1.6, 0, c.z + 3.0)
	for sz in [-1.2, 1.2]:
		w.cylinder(0.05, 1.2, gp + Vector3(0, 0.6, sz), Tex.color_mat(Color(0.95, 0.95, 0.95)))
	w.box(Vector3(0.08, 0.08, 2.5), gp + Vector3(0, 1.2, 0), Tex.color_mat(Color(0.95, 0.95, 0.95)), false)
	w.sphere(0.11, gp + Vector3(3.0, 0.11, 0.6), Tex.color_mat(Color(0.95, 0.95, 0.95)))

	for k in 3:
		w.cylinder(0.36, 0.22, Vector3(r.end.x - 1.2, 0.11 + k * 0.23, r.position.y + 1.4), Tex.color_mat(Color(0.07, 0.07, 0.07), 0.9))
	for k in 3:
		w.box(Vector3(0.55, 0.32, 0.4), Vector3(r.end.x - 2.6 + k * 0.1, 0.16 + (k % 2) * 0.32, r.position.y + 1.2), Tex.color_mat(Color(0.2, 0.45, 0.25) if k != 1 else Color(0.8, 0.5, 0.1), 0.7), false, k * 0.2)

	var poles: = [Vector3(r.position.x + 0.6, 0, r.end.y - 0.6), Vector3(r.end.x - 0.6, 0, r.end.y - 0.6), Vector3(r.end.x - 0.6, 0, r.position.y + 0.6), Vector3(r.position.x + 0.6, 0, r.position.y + 0.6)]
	for p in poles:
		w.cylinder(0.06, 3.2, p + Vector3(0, 1.6, 0), Tex.color_mat(Color(0.35, 0.27, 0.2), 0.9))
	for i in 4:
		var a2: Vector3 = poles[i] + Vector3(0, 3.0, 0)
		var b2: Vector3 = poles[(i + 1) % 4] + Vector3(0, 3.0, 0)
		var n: = int(a2.distance_to(b2) / 1.4)
		for k in n:
			var t: = (k + 0.5) / n
			var sag: = sin(t * PI) * 0.45
			w.sphere(0.07, a2.lerp(b2, t) - Vector3(0, sag, 0), w.bulb_mat)
	var night: = OmniLight3D.new()
	night.position = c + Vector3(0, 2.6, 0)
	night.omni_range = 11.0
	night.light_energy = 0.8
	night.light_color = Color(1.0, 0.8, 0.5)
	night.shadow_enabled = false
	w.geo_root.add_child(night)

	w.box(Vector3(2.2, 0.6, 0.06), Vector3(c.x + 4.0, 1.7, r.end.y - 0.3), wood, false)
	w.label("KÖŞE", Vector3(c.x + 4.0, 1.7, r.end.y - 0.34), 60, Color(0.95, 0.9, 0.75), PI, 4)
	var tags: = [["BİZİM MAHALLE", Color(0.9, 0.15, 0.15)], ["HIRT'IN ÇOCUKLARI", Color(0.95, 0.8, 0.1)], ["SANAYİ", Color(0.2, 0.55, 0.95)], ["ÇAKAL GİREMEZ", Color(0.1, 0.1, 0.1)]]

	w.box(Vector3(0.3, 2.3, r.size.y - 0.3), Vector3(r.end.x - 0.15, 1.15, r.get_center().y + 0.05), m_briket)
	for i in tags.size():
		w.graffiti_piece(GraffitiAtlas.index_of(tags[i][0]), Vector3(r.end.x - 0.32, 1.3, r.position.y + 3.5 + i * 4.5), - PI * 0.5, 3.8)
	w.points["kose"] = c
	w.shop_labels["Köşe"] = c
	w.ped_chains.append([Vector3(c.x, 0, r.end.y + 1.2), Vector3(c.x, 0, r.end.y - 2.5), c + Vector3(0, 0, 2.0), c, c + Vector3(0, 0, -4.0), Vector3(c.x - 2.0, 0, r.position.y + 3.0)])
	w.ped_chains.append([Vector3(r.position.x - 1.2, 0, r.position.y + 11.2), Vector3(r.position.x + 2.0, 0, r.position.y + 11.2), c + Vector3(-3.0, 0, 0)])
