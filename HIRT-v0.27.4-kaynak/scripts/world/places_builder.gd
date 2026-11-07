class_name PlacesBuilder
extends RefCounted







const HOSP_O: = Vector3(300, 0, 160)
const HIRT_O: = Vector3(300, 0, 230)


static func build_hospital_exterior(w: WorldBuilder) -> void :
	var zf: = WorldBuilder.MAIN_HALF + WorldBuilder.WALK
	var x0: = -97.5
	var x1: = -76.5
	var depth: = 20.0
	var cx: = (x0 + x1) * 0.5
	var zc: = zf + depth * 0.5
	var wdt: = x1 - x0
	var white: = Tex.color_mat(Color(0.95, 0.95, 0.94), 0.6)
	var red: = Tex.color_mat(Color(0.8, 0.07, 0.08), 0.5)
	var green: = Tex.color_mat(Color(0.1, 0.45, 0.32), 0.5)
	var glass: = Tex.color_mat(Color(0.18, 0.28, 0.32, 0.9), 0.05, 0.4)
	w.box(Vector3(wdt, 4.0, depth), Vector3(cx, 2.0, zc), white)
	w.box(Vector3(wdt, 12.0, depth), Vector3(cx, 4.0 + 6.0, zc), w.m_facades[0])
	w.box(Vector3(wdt + 0.4, 0.5, depth + 0.4), Vector3(cx, 16.25, zc), w.m_roof, false)
	for fy in [4.0, 7.0, 10.0, 13.0]:
		w.box(Vector3(wdt + 0.05, 0.3, 0.06), Vector3(cx, fy, zf - 0.03), green, false)

	w.cylinder(4.0, 0.06, Vector3(cx, 16.55, zc), Tex.color_mat(Color(0.3, 0.3, 0.32), 0.9))
	w.label("H", Vector3(cx, 16.6, zc), 520, Color(1, 1, 1), 0.0, 0).rotation.x = - PI * 0.5
	var occ: = OccluderInstance3D.new()
	var bo: = BoxOccluder3D.new()
	bo.size = Vector3(wdt - 0.3, 15.8, depth - 0.3)
	occ.occluder = bo
	occ.position = Vector3(cx, 8.0, zc)
	w.geo_root.add_child(occ)
	w.building_rects.append(Rect2(x0, zf, wdt, depth))

	for seg in [[x0 + 0.6, cx - 2.6], [cx + 2.6, x1 - 0.6]]:
		var sw: float = seg[1] - seg[0]
		w.box(Vector3(sw, 2.3, 0.05), Vector3((seg[0] + seg[1]) * 0.5, 1.9, zf - 0.03), glass, false)

	w.box(Vector3(9.0, 0.35, 3.2), Vector3(cx, 3.9, zf - 1.6), white, false)
	w.box(Vector3(9.05, 0.5, 3.25), Vector3(cx, 3.55, zf - 1.6), red, false)
	for sx in [-4.2, 4.2]:
		w.cylinder(0.15, 3.6, Vector3(cx + sx, 1.8, zf - 3.0), white, true)
	w.box(Vector3(6.0, 0.08, 3.0), Vector3(cx, 0.04, zf - 1.5), w.m_concrete, false)
	w.box(Vector3(3.0, 2.6, 0.08), Vector3(cx, 1.3, zf - 0.04), glass, false)
	w.box(Vector3(0.05, 2.6, 0.1), Vector3(cx, 1.3, zf - 0.09), w.m_metal, false)
	w.label("ACİL", Vector3(cx, 3.55, zf - 3.24), 110, Color(1, 1, 1), PI, 8)
	w.label("MAHALLE DEVLET HASTANESİ", Vector3(cx, 14.6, zf - 0.08), 120, Color(0.1, 0.45, 0.32), PI, 8)

	for p in [Vector3(x0 + 2.5, 9.0, zf - 0.1), Vector3(x1 - 2.5, 9.0, zf - 0.1)]:
		w.box(Vector3(1.8, 0.55, 0.08), p, red, false)
		w.box(Vector3(0.55, 1.8, 0.08), p, red, false)
	w.label("112", Vector3(x1 - 2.5, 2.9, zf - 0.08), 60, Color(0.8, 0.07, 0.08), PI, 6)
	var l: = OmniLight3D.new()
	l.position = Vector3(cx, 3.3, zf - 1.6)
	l.omni_range = 8.0
	l.light_energy = 1.0
	l.light_color = Color(0.92, 0.97, 1.0)
	w.geo_root.add_child(l)
	w.points["hastane"] = Vector3(cx, 0.3, 5.0)
	w.points["hosp_door_out"] = Vector3(cx, 0, zf - 1.4)
	w.points["hosp_parking"] = [Vector3(x0 + 3.0, 0.3, 5.6), PI * 0.5]
	w.shop_labels["Hastane"] = Vector3(cx, 0, zf)
	w.safe_zones.append([Vector3(cx, 0, zf - 2.0), 7.0])


static func build_hospital_interior(w: WorldBuilder) -> void :
	var o: = HOSP_O
	var H: = 3.1
	var floor_m: = Tex.pbr("tiles", Vector3(0.6, 0.6, 0.6), Tex.tiles(Color(0.86, 0.9, 0.88), Color(0.72, 0.78, 0.76)), 1.0)
	var upper: = Tex.color_mat(Color(0.95, 0.96, 0.95), 0.9)
	var lower: = Tex.color_mat(Color(0.55, 0.78, 0.7), 0.7)
	var white: = Tex.color_mat(Color(0.97, 0.97, 0.97), 0.5)
	var sheet: = Tex.color_mat(Color(0.9, 0.94, 0.98), 0.95)
	var blanket: = Tex.color_mat(Color(0.45, 0.62, 0.78), 0.95)
	var metal: = Tex.color_mat(Color(0.72, 0.74, 0.76), 0.3, 0.8)
	var curtain: = Tex.color_mat(Color(0.55, 0.75, 0.85, 0.85), 0.9)
	var wood: = Tex.color_mat(Color(0.55, 0.42, 0.3), 0.6)
	var green: = Tex.color_mat(Color(0.1, 0.45, 0.32), 0.5)
	var seat: = Tex.color_mat(Color(0.2, 0.45, 0.7), 0.5)
	w.box(Vector3(24.4, 0.2, 16.4), o + Vector3(0, -0.1, 0), floor_m)
	w.box(Vector3(24.4, 0.6, 16.4), o + Vector3(0, H + 0.3, 0), upper, true)
	for seg in [[Vector3(-12, 0, -8), Vector3(12, 0, -8)], [Vector3(-12, 0, 8), Vector3(12, 0, 8)], [Vector3(-12, 0, -8), Vector3(-12, 0, 8)], [Vector3(12, 0, -8), Vector3(12, 0, 8)]]:
		InteriorBuilder.wall(w, o + seg[0], o + seg[1], H, upper, [], 0.3)
		var a: Vector3 = seg[0]
		var b: Vector3 = seg[1]
		var mid: = (a + b) * 0.5
		var inward: = - mid.normalized() * 0.16
		var along_x: = absf(b.x - a.x) > 0.1
		var sz: = Vector3(absf(b.x - a.x), 1.1, 0.02) if along_x else Vector3(0.02, 1.1, absf(b.z - a.z))
		w.box(sz, o + mid + Vector3(inward.x if not along_x else 0.0, 0.55, inward.z if along_x else 0.0), lower, false)

	InteriorBuilder.wall(w, o + Vector3(-12, 0, 0), o + Vector3(12, 0, 0), H, upper, [[4.5, 6.5], [17.5, 19.5]])
	w.label("SERVİS", o + Vector3(-6.5, 2.5, 0.2), 40, Color(0.1, 0.45, 0.32), PI, 4)
	w.label("ACİL SERVİS", o + Vector3(6.5, 2.5, 0.2), 40, Color(0.8, 0.07, 0.08), PI, 4)

	w.box(Vector3(2.4, 2.4, 0.05), o + Vector3(0, 1.2, 7.82), Tex.color_mat(Color(0.2, 0.3, 0.32, 0.85), 0.05), false)

	w.box(Vector3(4.2, 1.1, 0.7), o + Vector3(-6.5, 0.55, 3.0), white)
	w.box(Vector3(4.3, 0.06, 0.8), o + Vector3(-6.5, 1.13, 3.0), green, false)
	w.box(Vector3(0.5, 0.35, 0.05), o + Vector3(-7.4, 1.35, 2.75), Tex.color_mat(Color(0.05, 0.05, 0.06), 0.3), false)
	w.label("DANIŞMA — VEZNE", o + Vector3(-6.5, 2.5, 1.6), 44, Color(0.1, 0.45, 0.32), PI, 4)

	for row in 3:
		var z: = 3.4 + row * 1.5
		for k in 4:
			var p: = o + Vector3(2.0 + k * 0.62, 0, z)
			w.box(Vector3(0.52, 0.06, 0.48), p + Vector3(0, 0.45, 0), seat, false)
			w.box(Vector3(0.52, 0.45, 0.06), p + Vector3(0, 0.7, 0.23), seat, false)
			w.seats.append([p, PI, "hastane"])
		w.box(Vector3(2.6, 0.05, 0.05), o + Vector3(2.93, 0.3, z), metal, false)

	w.box(Vector3(1.2, 0.4, 0.08), o + Vector3(3.0, 2.4, 0.2), Tex.color_mat(Color(0.05, 0.05, 0.06), 0.3), false)
	w.label("SIRA: 047", o + Vector3(3.0, 2.4, 0.26), 34, Color(1, 0.3, 0.2), PI, 0)

	w.box(Vector3(0.35, 1.1, 0.35), o + Vector3(11.4, 0.55, 6.5), white)
	w.cylinder(0.14, 0.4, o + Vector3(11.4, 1.3, 6.5), Tex.color_mat(Color(0.6, 0.8, 1.0, 0.5), 0.05))
	w.label("SİGARA İÇMEK YASAKTIR", o + Vector3(8.5, 1.9, 7.8), 30, Color(0.8, 0.07, 0.08), PI, 3)
	w.label("Acil durumda 112", o + Vector3(-11.8, 1.8, 5.0), 30, Color(0.1, 0.45, 0.32), PI * 0.5, 3)

	var beds: Array = []
	for i in 6:
		var bx: = -10.0 + i * 3.8
		var bp: = o + Vector3(bx + 0.9, 0, -6.2)
		w.box(Vector3(1.0, 0.5, 2.1), bp + Vector3(0, 0.45, 0), metal)
		w.box(Vector3(0.95, 0.14, 2.0), bp + Vector3(0, 0.77, 0), sheet, false)
		w.box(Vector3(0.97, 0.06, 1.3), bp + Vector3(0, 0.86, 0.35), blanket, false)
		w.box(Vector3(0.6, 0.12, 0.35), bp + Vector3(0, 0.9, -0.78), white, false)
		w.box(Vector3(1.0, 0.8, 0.05), bp + Vector3(0, 0.9, -1.05), metal, false)
		w.cylinder(0.02, 1.9, bp + Vector3(0.75, 0.95, -0.7), metal)
		w.box(Vector3(0.12, 0.2, 0.05), bp + Vector3(0.75, 1.8, -0.7), Tex.color_mat(Color(0.85, 0.92, 1.0, 0.6), 0.05), false)
		w.box(Vector3(0.35, 0.28, 0.2), bp + Vector3(-0.75, 1.3, -0.9), Tex.color_mat(Color(0.08, 0.09, 0.1), 0.3), false)
		w.box(Vector3(0.28, 0.2, 0.01), bp + Vector3(-0.75, 1.3, -0.79), Tex.emissive_mat(Color(0.2, 0.9, 0.4), 0.8), false)
		if i < 5:
			w.box(Vector3(0.04, 2.0, 2.4), o + Vector3(bx + 2.8, 1.25, -6.2), curtain, false)
		beds.append([bp + Vector3(0, 0.7, 0.85), 0.0])
		w.label("YATAK %d" % (i + 1), bp + Vector3(0, 2.2, -1.07), 24, Color(0.1, 0.45, 0.32), 0.0, 3)

	w.box(Vector3(0.7, 0.8, 2.0), o + Vector3(8.0, 0.4, -2.0), metal)
	w.box(Vector3(0.7, 0.1, 1.9), o + Vector3(8.0, 0.85, -2.0), sheet, false)
	w.box(Vector3(1.6, 2.0, 0.45), o + Vector3(10.8, 1.0, -1.0), white)
	w.box(Vector3(1.5, 1.8, 0.02), o + Vector3(10.8, 1.0, -0.77), Tex.color_mat(Color(0.7, 0.85, 0.9, 0.4), 0.05), false)
	w.box(Vector3(1.2, 0.8, 0.6), o + Vector3(-1.0, 0.4, -1.6), wood)
	for x in [-9.0, -3.0, 3.0, 9.0]:
		w.box(Vector3(1.4, 0.05, 0.3), o + Vector3(x, H - 0.03, -4.0), Tex.emissive_mat(Color(1, 1, 0.97), 1.4), false)
		w.box(Vector3(1.4, 0.05, 0.3), o + Vector3(x, H - 0.03, 4.0), Tex.emissive_mat(Color(1, 1, 0.97), 1.4), false)
		InteriorBuilder.omni(w, o + Vector3(x, H - 0.4, -4.0), 6.5, 0.7, Color(0.95, 1.0, 1.0))
		InteriorBuilder.omni(w, o + Vector3(x, H - 0.4, 4.0), 6.5, 0.7, Color(0.95, 1.0, 1.0))
	w.points["hosp_beds"] = beds
	w.points["hosp_spawn"] = o + Vector3(0, 0.2, 6.3)
	w.points["hosp_exit"] = o + Vector3(0, 0, 7.3)
	w.points["hosp_desk"] = o + Vector3(-6.5, 0, 3.8)
	w.points["hosp_wake"] = o + Vector3(-8.2, 0.2, -4.6)
	w.points["hosp_nurse"] = o + Vector3(-6.5, 0, 2.3)
	w.points["hosp_doctor"] = o + Vector3(6.5, 0, -2.5)


static func build_hirtiye_exterior(w: WorldBuilder) -> void :


	w.begin_flip(Vector2(-17.0, 26.5))
	_hirtiye_exterior(w)
	w.end_flip()

static func _hirtiye_exterior(w: WorldBuilder) -> void :
	var zf: = WorldBuilder.MAIN_HALF + WorldBuilder.WALK + 3.0
	var x0: = -21.0
	var x1: = -13.0
	var cx: = (x0 + x1) * 0.5
	var depth: = 9.0
	var zc: = zf + depth * 0.5
	var plaster: = Tex.color_mat(Color(0.93, 0.8, 0.62), 0.9)
	var trim: = Tex.color_mat(Color(0.95, 0.94, 0.9), 0.6)
	var tile_roof: = Tex.color_mat(Color(0.62, 0.24, 0.14), 0.8)
	var green: = Tex.color_mat(Color(0.2, 0.4, 0.22), 0.8)
	var wood: = Tex.color_mat(Color(0.42, 0.26, 0.14), 0.6)
	var glass: = Tex.color_mat(Color(0.55, 0.7, 0.8, 0.7), 0.05, 0.3)
	var lace: = Tex.color_mat(Color(0.98, 0.98, 0.95, 0.85), 0.9)
	w.box(Vector3(x1 - x0, 6.2, depth), Vector3(cx, 3.1, zc), plaster)
	w.box(Vector3(x1 - x0 + 0.1, 0.25, depth + 0.1), Vector3(cx, 3.05, zc), trim, false)

	for sgn in [-1.0, 1.0]:
		var rb: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(x1 - x0 + 0.8, 0.2, depth * 0.58)
		rb.mesh = bm
		rb.material_override = tile_roof
		rb.position = w.fp(Vector3(cx, 7.05, zc + sgn * depth * 0.25))
		rb.rotation.x = sgn * 0.5 * (-1.0 if w._flip else 1.0)
		w.geo_root.add_child(rb)
	w.building_rects.append(w.frect(Rect2(x0, zf, x1 - x0, depth)))

	for fy in [1.6, 4.6]:
		for wx in [x0 + 1.6, x1 - 1.6]:
			if fy < 2.0 and absf(wx - cx) < 2.5 and wx > cx:
				pass
			w.box(Vector3(1.3, 1.3, 0.06), Vector3(wx, fy, zf - 0.03), glass, false)
			w.box(Vector3(1.2, 1.2, 0.02), Vector3(wx, fy, zf + 0.02), lace, false)
			w.box(Vector3(1.5, 0.08, 0.3), Vector3(wx, fy - 0.72, zf - 0.15), trim, false)
			for k in 3:
				w.sphere(0.13, Vector3(wx - 0.4 + k * 0.4, fy - 0.55, zf - 0.17), Tex.color_mat(Color.from_hsv(0.95 - k * 0.12, 0.75, 0.9), 0.8))

	w.box(Vector3(1.1, 2.2, 0.08), Vector3(cx, 1.1, zf - 0.04), wood, false)
	w.box(Vector3(0.06, 0.06, 0.1), Vector3(cx + 0.38, 1.05, zf - 0.1), Tex.color_mat(Color(0.8, 0.65, 0.2), 0.3, 0.9), false)
	w.box(Vector3(1.8, 0.16, 0.8), Vector3(cx, 0.08, zf - 0.4), w.m_concrete)
	w.label("No: 7", Vector3(cx, 2.45, zf - 0.08), 26, Color(0.25, 0.2, 0.15), PI, 0)
	InteriorBuilder.omni(w, Vector3(cx, 2.6, zf - 0.5), 4.0, 0.6, Color(1, 0.85, 0.6))

	w.box(Vector3(3.2, 0.15, 1.0), Vector3(cx, 3.4, zf - 0.5), w.m_concrete, false)
	w.box(Vector3(3.2, 0.9, 0.05), Vector3(cx, 3.9, zf - 0.98), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.4, 0.6), false)

	var gz0: = WorldBuilder.MAIN_HALF + WorldBuilder.WALK
	w.box(Vector3(x1 - x0, 0.02, 3.0), Vector3(cx, 0.015, gz0 + 1.5), green, false)
	for seg in [[x0, cx - 0.7], [cx + 0.7, x1]]:
		var sw: float = seg[1] - seg[0]
		w.box(Vector3(sw, 0.7, 0.18), Vector3((seg[0] + seg[1]) * 0.5, 0.35, gz0 + 0.1), trim)
	w.box(Vector3(0.18, 0.7, 3.0), Vector3(x0 + 0.09, 0.35, gz0 + 1.5), trim)
	w.box(Vector3(0.18, 0.7, 3.0), Vector3(x1 - 0.09, 0.35, gz0 + 1.5), trim)

	w.flower_bed(Vector3(x0 + 1.8, 0.03, gz0 + 1.2), 2.0, 1.0, "gul")
	for sx in [cx - 1.0, cx + 1.0]:
		w.pot(w.fp(Vector3(sx, 0.0, zf - 0.6)), 1.3)
	w.tree(Vector3(x1 - 1.4, 0, gz0 + 1.6), 0.8, "kiraz")
	w.label("HIRTİYE", Vector3(cx, 3.6, zf - 1.05), 40, Color(0.95, 0.4, 0.55), PI, 6)
	w.points["hirtiye_door"] = w.fp(Vector3(cx, 0, zf - 1.0))
	w.points["hirtiye_garden"] = w.fp(Vector3(cx - 1.8, 0, gz0 + 1.6))
	w.points["hirtiye_gate"] = w.fp(Vector3(cx, 0, gz0 - 0.6))
	w.points["hirtiye_out"] = w.fp(Vector3(cx, 0, zf - 1.0) + Vector3(0, 0, -1)) - w.points["hirtiye_door"]
	w.shop_labels["Hırtiye"] = w.fp(Vector3(cx, 0, gz0))


static func build_hirtiye_interior(w: WorldBuilder) -> void :
	var o: = HIRT_O
	var H: = 2.7
	var paint: = Tex.color_mat(Color(0.96, 0.9, 0.88), 0.9)
	var parquet: = Tex.pbr("parquet", Vector3(1.6, 1.6, 1.6), Tex.tiles(Color(0.6, 0.42, 0.28), Color(0.55, 0.38, 0.25)), 1.0)
	var rose: = Tex.color_mat(Color(0.75, 0.42, 0.5), 0.95)
	var cream: = Tex.color_mat(Color(0.95, 0.9, 0.8), 0.95)
	var wood: = Tex.color_mat(Color(0.4, 0.25, 0.15), 0.55)
	var rug: = Tex.color_mat(Color(0.5, 0.15, 0.2), 0.95)
	var lace: = Tex.color_mat(Color(0.98, 0.98, 0.95, 0.85), 0.9)
	w.box(Vector3(8.4, 0.2, 6.4), o + Vector3(0, -0.1, 0), parquet)
	w.box(Vector3(8.4, 0.6, 6.4), o + Vector3(0, H + 0.3, 0), paint, true)
	for seg in [[Vector3(-4, 0, -3), Vector3(4, 0, -3)], [Vector3(-4, 0, 3), Vector3(4, 0, 3)], [Vector3(-4, 0, -3), Vector3(-4, 0, 3)], [Vector3(4, 0, -3), Vector3(4, 0, 3)]]:
		InteriorBuilder.wall(w, o + seg[0], o + seg[1], H, paint)
	w.box(Vector3(4.0, 0.012, 2.6), o + Vector3(-0.5, 0.007, -0.6), rug, false)
	InteriorBuilder.sofa(w, o + Vector3(-0.8, 0, -2.4), 2.4, true, Vector3(0, 0, 1), rose, cream)
	InteriorBuilder.sofa(w, o + Vector3(-3.4, 0, -0.4), 1.6, false, Vector3(1, 0, 0), rose, cream)
	w.seats.append([o + Vector3(-1.4, 0, -2.3), 0.0, "hirtiye_ev"])
	w.seats.append([o + Vector3(-0.2, 0, -2.3), 0.0, "hirtiye_ev"])
	w.seats.append([o + Vector3(-3.3, 0, -0.4), PI * 0.5, "hirtiye_ev"])

	w.box(Vector3(1.2, 0.42, 0.7), o + Vector3(-0.8, 0.21, -1.0), wood)
	for k in 3:
		w.cylinder(0.04, 0.09, o + Vector3(-1.2 + k * 0.38, 0.47, -1.0), Tex.color_mat(Color(0.6, 0.15, 0.05, 0.85), 0.1))
	w.cylinder(0.14, 0.03, o + Vector3(-0.8, 0.44, -0.85), Tex.color_mat(Color(0.9, 0.9, 0.88), 0.3))

	w.box(Vector3(1.4, 1.9, 0.45), o + Vector3(3.2, 0.95, -2.6), wood)
	w.box(Vector3(1.3, 1.6, 0.02), o + Vector3(3.2, 1.05, -2.36), Tex.color_mat(Color(0.75, 0.85, 0.9, 0.35), 0.05), false)
	w.box(Vector3(1.0, 0.6, 0.4), o + Vector3(1.4, 0.3, 2.6), wood)
	w.box(Vector3(1.0, 0.62, 0.08), o + Vector3(1.4, 0.95, 2.62), Tex.color_mat(Color(0.03, 0.03, 0.04), 0.2), false)
	w.box(Vector3(1.0, 0.7, 0.03), o + Vector3(-1.0, 1.8, -2.96), cream, false)
	w.label("Ev Tatlı Ev", o + Vector3(-1.0, 1.8, -2.93), 26, Color(0.75, 0.2, 0.35), 0.0, 0)

	w.box(Vector3(1.6, 1.2, 0.04), o + Vector3(-3.97, 1.5, 1.4), Tex.emissive_mat(Color(0.75, 0.86, 1.0), 0.8), false)
	w.box(Vector3(0.03, 1.5, 1.8), o + Vector3(-3.92, 1.45, 1.4), lace, false)
	w.box(Vector3(0.9, 2.1, 0.05), o + Vector3(3.0, 1.05, 2.96), wood, false)
	InteriorBuilder.omni(w, o + Vector3(0, H - 0.3, 0), 7.0, 1.0, Color(1, 0.88, 0.7))
	w.sphere(0.2, o + Vector3(0, H - 0.35, 0), Tex.emissive_mat(Color(1, 0.9, 0.7), 1.2))
	w.points["hirtiye_in_spawn"] = o + Vector3(2.8, 0.2, 2.0)
	w.points["hirtiye_in_exit"] = o + Vector3(3.0, 0, 2.6)
	w.points["hirtiye_in_seat"] = o + Vector3(-0.2, 0, -2.3)
	w.points["hirtiye_in_mother"] = o + Vector3(-3.3, 0, -0.4)


static func build_bedri_corner(w: WorldBuilder) -> void :
	var p: = Vector3(-42.6, 0, 21.4)
	var tarp: = Tex.color_mat(Color(0.12, 0.25, 0.4), 0.95)
	var wood: = Tex.color_mat(Color(0.45, 0.33, 0.2), 0.8)
	var metal: Material = w.m_metal
	w.box(Vector3(2.2, 0.9, 0.8), p + Vector3(1.6, 0.45, 1.0), wood)
	w.box(Vector3(2.3, 0.05, 0.9), p + Vector3(1.6, 0.92, 1.0), metal, false)
	w.box(Vector3(1.2, 0.7, 0.7), p + Vector3(-0.6, 0.35, 1.1), wood)
	w.box(Vector3(1.35, 0.25, 0.85), p + Vector3(-0.6, 0.78, 1.1), tarp, false)
	w.box(Vector3(0.5, 0.08, 0.15), p + Vector3(1.2, 0.98, 1.0), Tex.color_mat(Color(0.08, 0.08, 0.09), 0.4, 0.7), false)
	w.box(Vector3(0.12, 0.12, 0.12), p + Vector3(2.0, 0.98, 1.0), Tex.color_mat(Color(0.75, 0.6, 0.2), 0.4, 0.7), false)
	w.label("HURDA ALINIR", p + Vector3(0.4, 2.3, 1.5), 34, Color(0.9, 0.8, 0.5), PI, 4)
	InteriorBuilder.omni(w, p + Vector3(0.6, 2.2, 0.6), 4.0, 0.5, Color(1, 0.8, 0.5))
	w.points["bedri"] = p



static func build_district_shops(w: WorldBuilder) -> void :
	var specs: = [
		["YOKUŞ BAKKALİYESİ", Vector3(6.5, 0, 131.0), Color(0.45, 0.35, 0.1), "ybakkal"], 
		["BERBER ŞÜKRÜ", Vector3(6.5, 0, 139.6), Color(0.55, 0.12, 0.12), "yberber"], 
	]
	var rust: = Tex.pbr("rust", Vector3(2, 2, 2), null, 1.0)
	var briket: = Tex.pbr("briket", Vector3(2, 2, 2), null, 1.0)
	var wood: = Tex.color_mat(Color(0.45, 0.32, 0.2), 0.8)
	for sp in specs:
		var c: Vector3 = sp[1]
		var col: Color = sp[2]

		w.box(Vector3(5.0, 3.4, 0.25), c + Vector3(2.5, 1.7, -2.5), briket)
		w.box(Vector3(5.0, 3.4, 0.25), c + Vector3(2.5, 1.7, 2.5), briket)
		w.box(Vector3(0.25, 3.4, 5.0), c + Vector3(5.0, 1.7, 0), briket)
		w.box(Vector3(5.6, 0.15, 5.6), c + Vector3(2.5, 3.45, 0), rust, false)

		w.box(Vector3(0.25, 3.4, 1.3), c + Vector3(0, 1.7, -1.85), briket)
		w.box(Vector3(0.25, 3.4, 1.3), c + Vector3(0, 1.7, 1.85), briket)
		w.box(Vector3(0.25, 1.1, 2.4), c + Vector3(0, 2.85, 0), briket, false)
		if DemoGate.enabled() and sp[3] == "yberber":
			w.box(Vector3(0.16, 2.3, 2.4), c + Vector3(-0.08, 1.15, 0), Tex.pbr("shutter", Vector3(2, 2, 2), Tex.shutter(), 1.0))
		w.box(Vector3(0.1, 0.7, 4.6), c + Vector3(-0.2, 3.0, 0), Tex.color_mat(col, 0.6), false)
		w.label(sp[0], c + Vector3(-0.27, 3.0, 0), 44, Color(1, 0.95, 0.85), - PI * 0.5, 6)
		w.box(Vector3(4.2, 0.05, 4.2), c + Vector3(2.5, 0.03, 0), Tex.color_mat(Color(0.45, 0.42, 0.38), 0.9), false)
		if sp[3] == "ybakkal":
			for k in 3:
				w.box(Vector3(0.5, 1.8, 3.6), c + Vector3(4.4, 0.9, 0), wood)
				for r in 4:
					w.box(Vector3(0.4, 0.18, 0.25), c + Vector3(4.3, 0.4 + r * 0.42, -1.4 + k * 1.3), Tex.color_mat(Color.from_hsv(randf(), 0.6, 0.8), 0.6), false)
			w.box(Vector3(1.0, 1.0, 2.2), c + Vector3(2.0, 0.5, -1.1), wood)

			for k in 3:
				w.box(Vector3(0.5, 0.3, 0.7), c + Vector3(-0.7, 0.15, -1.6 + k * 0.8), wood)
				w.sphere(0.2, c + Vector3(-0.7, 0.38, -1.6 + k * 0.8), Tex.color_mat([Color(0.8, 0.15, 0.1), Color(0.9, 0.6, 0.1), Color(0.3, 0.6, 0.15)][k], 0.7))
		else:
			w.box(Vector3(0.6, 1.2, 0.6), c + Vector3(3.2, 0.6, -1.0), Tex.color_mat(Color(0.6, 0.1, 0.1), 0.4))
			w.box(Vector3(0.05, 1.2, 1.6), c + Vector3(4.86, 1.6, -1.0), Tex.color_mat(Color(0.8, 0.88, 0.92), 0.04, 0.9), false)

			w.cylinder(0.1, 1.2, c + Vector3(-0.35, 1.6, 2.1), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.4))
			for k in 3:
				w.cylinder(0.105, 0.12, c + Vector3(-0.35, 1.2 + k * 0.35, 2.1), Tex.color_mat(Color(0.8, 0.1, 0.1), 0.4))
		InteriorBuilder.omni(w, c + Vector3(2.5, 3.0, 0), 5.0, 0.7, Color(1, 0.85, 0.6))
		w.points[sp[3]] = c + Vector3(2.6, 0, 0.0)
		w.shop_labels[str(sp[0]).capitalize()] = c




static func build_sanayi_kose(w: WorldBuilder) -> void :


	w.begin_flip(Vector2(-45.75, 0.0))
	_sanayi_kose(w)
	w.end_flip()

static func _sanayi_kose(w: WorldBuilder) -> void :
	var x0: = -63.5
	var x1: = -46.5
	var z0: = WorldBuilder.MAIN_HALF + WorldBuilder.WALK
	var z1: = z0 + 12.0
	var cx: = (x0 + x1) * 0.5
	var cz: = (z0 + z1) * 0.5
	var oily: = Tex.pbr("dirt", Vector3(4, 4, 4), null, 1.0)
	var briket: = Tex.pbr("briket", Vector3(2, 2, 2), null, 1.0)
	var rust: = Tex.pbr("rust", Vector3(2, 2, 2), null, 1.0)
	var tire: = Tex.color_mat(Color(0.06, 0.06, 0.065), 0.85)
	var wood: = Tex.color_mat(Color(0.5, 0.36, 0.22), 0.9)
	var crate: = Tex.color_mat(Color(0.75, 0.2, 0.12), 0.6)
	w.box(Vector3(x1 - x0, 0.05, z1 - z0), Vector3(cx, 0.025, cz), oily, false)

	w.box(Vector3(x1 - x0, 2.6, 0.3), Vector3(cx, 1.3, z1 - 0.15), briket)
	w.box(Vector3(0.3, 1.6, z1 - z0), Vector3(x0 + 0.15, 0.8, cz), briket)
	w.label("SANAYİ KÖŞESİ", Vector3(cx - 4.0, 1.95, z1 - 0.33), 70, Color(0.95, 0.75, 0.15), PI, 10)
	w.graffiti_piece(GraffitiAtlas.index_of("HIRTLAR"), Vector3(x0 + 0.32, 1.05, cz - 2.0), PI * 0.5, 2.6)

	var cp: = Vector3(x0 + 4.2, 0, cz + 2.0)
	for o in [Vector3(-1.4, 0, -0.7), Vector3(1.4, 0, -0.7), Vector3(-1.4, 0, 0.7), Vector3(1.4, 0, 0.7)]:
		w.box(Vector3(0.4, 0.35, 0.4), cp + o + Vector3(0, 0.17, 0), briket)
	w.box(Vector3(4.2, 0.65, 1.7), cp + Vector3(0, 0.68, 0), Tex.color_mat(Color(0.55, 0.6, 0.62), 0.45, 0.3))
	w.box(Vector3(2.2, 0.55, 1.55), cp + Vector3(-0.2, 1.28, 0), Tex.color_mat(Color(0.55, 0.6, 0.62), 0.45, 0.3), false)
	w.box(Vector3(2.0, 0.45, 1.58), cp + Vector3(-0.2, 1.3, 0), Tex.color_mat(Color(0.12, 0.15, 0.18, 0.85), 0.05), false)
	w.box(Vector3(0.9, 0.05, 1.5), cp + Vector3(1.55, 1.02, 0), rust, false)

	for st in [Vector3(x1 - 1.3, 0, z1 - 1.3), Vector3(x1 - 2.6, 0, z1 - 1.2), Vector3(x0 + 1.2, 0, z1 - 1.4)]:
		for k in 3 + (1 if st.x > cx else 0):
			w.cylinder(0.36, 0.24, st + Vector3(randf_range(-0.05, 0.05), 0.12 + k * 0.24, 0), tire, k == 0)

	var fp: = Vector3(cx + 1.5, 0, cz - 0.5)
	w.cylinder(0.3, 0.9, fp + Vector3(0, 0.45, 0), rust, true)
	w.box(Vector3(0.42, 0.25, 0.42), fp + Vector3(0, 1.0, 0), Tex.emissive_mat(Color(1.0, 0.5, 0.15), 3.0), false)
	var fl: = OmniLight3D.new()
	fl.position = w.fp(fp + Vector3(0, 1.4, 0))
	fl.omni_range = 7.0
	fl.light_energy = 1.4
	fl.light_color = Color(1.0, 0.55, 0.2)
	w.geo_root.add_child(fl)
	w.fire_lights.append(fl)
	for k in 6:
		var a: = k * TAU / 6.0 + 0.3
		var sp: = fp + Vector3(cos(a) * 1.7, 0, sin(a) * 1.7)
		var yaw: = atan2(fp.x - sp.x, fp.z - sp.z)
		w.box(Vector3(0.45, 0.42, 0.45), sp + Vector3(0, 0.21, 0), crate if k % 2 == 0 else wood, false, yaw)
		w.seats.append([w.fp(sp), w.fyaw(yaw), "sanayi_kose"])

	var shelter_x0: = -56.6
	var shelter_x1: = -50.0
	var scx: = (shelter_x0 + shelter_x1) * 0.5
	var post_m: = Tex.color_mat(Color(0.3, 0.3, 0.32), 0.5, 0.6)
	var tin: = Tex.color_mat(Color(0.55, 0.6, 0.62), 0.45, 0.5)
	for px in [shelter_x0 + 0.1, shelter_x1 - 0.1]:
		w.box(Vector3(0.12, 2.7, 0.12), Vector3(px, 1.35, z1 - 2.25), post_m)
	w.box(Vector3(shelter_x1 - shelter_x0 + 0.4, 0.06, 2.5), Vector3(scx, 2.78, z1 - 1.3), tin, false)
	w.box(Vector3(shelter_x1 - shelter_x0 + 0.4, 0.18, 0.06), Vector3(scx, 2.7, z1 - 2.55), Tex.color_mat(Color(0.95, 0.75, 0.15), 0.6), false)
	w.label("BEKLEME YERİ", Vector3(scx, 2.7, z1 - 2.6), 26, Color(0.1, 0.1, 0.1), PI, 0)
	w.box(Vector3(shelter_x1 - shelter_x0 - 0.2, 0.012, 2.2), Vector3(scx, 0.056, z1 - 1.3), Tex.color_mat(Color(0.32, 0.3, 0.28), 0.95), false)
	for bc in [scx - 1.6, scx + 1.6]:
		w.box(Vector3(2.7, 0.08, 0.5), Vector3(bc, 0.47, z1 - 0.75), wood)
		w.box(Vector3(2.7, 0.45, 0.06), Vector3(bc, 0.78, z1 - 0.47), wood, false)
		for lx in [-1.2, 1.2]:
			w.box(Vector3(0.08, 0.45, 0.42), Vector3(bc + lx, 0.22, z1 - 0.75), post_m, false)
		for sx in [-0.85, 0.0, 0.85]:
			w.seats.append([w.fp(Vector3(bc + sx, 0, z1 - 0.95)), w.fyaw(PI), "sanayi_kose"])

	w.box(Vector3(1.6, 0.8, 0.6), Vector3(x1 - 2.2, 0.4, cz - 2.5), wood)
	w.box(Vector3(0.5, 0.04, 0.35), Vector3(x1 - 2.4, 0.82, cz - 2.5), Tex.color_mat(Color(0.35, 0.18, 0.08), 0.6), false)
	for k in 3:
		w.cylinder(0.035, 0.08, Vector3(x1 - 1.8 + k * 0.12, 0.84, cz - 2.4), Tex.color_mat(Color(0.6, 0.15, 0.05, 0.85), 0.1))
	w.points["sanayi_kose"] = w.fp(Vector3(cx - 1.0, 0, cz - 3.0))
	w.shop_labels["Sanayi Köşesi"] = w.fp(Vector3(cx, 0, z0))
	w.hangouts.append(w.fp(Vector3(cx, 0, cz - 2.0)))
	w.building_rects.append(w.frect(Rect2(x0, z1 - 0.3, x1 - x0, 0.3)))
