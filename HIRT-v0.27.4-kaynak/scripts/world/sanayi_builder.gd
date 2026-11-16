class_name SanayiBuilder








const KINDS: = [
	["lastikci", "LASTİKÇİ", Color(0.95, 0.55, 0.1)], 
	["yagci", "YAĞ DEĞİŞİM", Color(0.2, 0.62, 0.25)], 
	["kaportaci", "KAPORTA", Color(0.18, 0.4, 0.8)], 
	["boyaci", "OTO BOYA", Color(0.7, 0.15, 0.55)], 
	["tamirci", "MOTOR TAMİR", Color(0.82, 0.14, 0.12)], 
	["elektrikci", "OTO ELEKTRİK", Color(0.95, 0.75, 0.08)], 
]

const ROWS: = [[-64.0, -22.6, 6]]
const ZF: = 31.5
const ZB: = 43.5
const STREET_Z: = 27.6
const STREET_HW: = 2.6
const STREET_X0: = -66.0
const STREET_X1: = -4.0
const GAP: = 0.6
const CAR_DZ: = 3.4

static func spans() -> Array:
	var out: Array = []
	for r in ROWS:
		var cnt: int = r[2]
		var sw: float = (float(r[1]) - float(r[0]) - GAP * (cnt - 1)) / cnt
		for k in cnt:
			var x0: float = float(r[0]) + k * (sw + GAP)
			out.append([x0, x0 + sw])
	return out

static func build(w: WorldBuilder) -> void :
	var conc: = Tex.pbr("concrete", Vector3(3, 3, 3), null, 1.0)
	var bri: = Tex.pbr("briket", Vector3(2, 2, 2), null, 1.0)
	var rust: = Tex.pbr("rust", Vector3(2, 2, 2), null, 1.0)
	var shutter: = Tex.pbr("shutter", Vector3(2, 2, 2), null, 1.0)
	var steel: = Tex.color_mat(Color(0.55, 0.57, 0.6), 0.35, 0.8)
	var dark: = Tex.color_mat(Color(0.09, 0.09, 0.1), 0.6, 0.4)
	var tire: = Tex.color_mat(Color(0.07, 0.07, 0.075), 0.9)
	var wood: = Tex.color_mat(Color(0.5, 0.37, 0.22), 0.85)
	var board: = Tex.color_mat(Color(0.55, 0.45, 0.32), 0.9)
	var tube: = Tex.emissive_mat(Color(0.92, 0.96, 1.0), 2.2)
	var yellow: = Tex.color_mat(Color(0.95, 0.75, 0.1), 0.6, 0.2)
	var red: = Tex.color_mat(Color(0.75, 0.12, 0.1), 0.5, 0.3)
	var blue: = Tex.color_mat(Color(0.15, 0.3, 0.65), 0.5, 0.3)
	var green: = Tex.color_mat(Color(0.15, 0.45, 0.2), 0.5, 0.3)
	var plastic: = Tex.color_mat(Color(0.92, 0.94, 0.95, 0.55), 0.3)
	plastic.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var n: = KINDS.size()
	var sp: = spans()
	var shops: Array = []

	for pz in [[-64.8, ZF - 1.2, "SANAYİ SİTESİ", "LASTİK · YAĞ · KAPORTA · BOYA · MOTOR · ELEKTRİK"], [-64.8, 8.6, "SANAYİ SİTESİ", "↑ ARKA SOKAKTA · 6 USTA · HURDACI"]]:
		var px: float = pz[0]
		var pzz: float = pz[1]
		w.box(Vector3(0.3, 5.2, 0.3), Vector3(px, 2.6, pzz), steel)
		w.box(Vector3(0.25, 1.2, 3.6), Vector3(px, 5.4, pzz), Tex.color_mat(Color(0.12, 0.14, 0.2), 0.6))
		for yy in [[PI * 0.5, 0.14], [ - PI * 0.5, -0.14]]:
			w.label(pz[2], Vector3(px + yy[1], 5.62, pzz), 50, Color(1, 0.82, 0.2), yy[0], 9)
			w.label(pz[3], Vector3(px + yy[1], 5.12, pzz), 18, Color(0.9, 0.9, 0.95), yy[0], 5)
	w.shop_labels["Sanayi Sitesi"] = Vector3(-43.0, 0, ZF)
	for i in n:
		var x0: float = sp[i][0]
		var x1: float = sp[i][1]
		var sw: float = x1 - x0
		var cx: = (x0 + x1) * 0.5
		var cz: = (ZF + ZB) * 0.5
		var kind: String = KINDS[i][0]
		var col: Color = KINDS[i][2]
		var H: = 4.6
		var bz: = ZF + 6.6

		w.box(Vector3(sw, 0.05, ZB - ZF), Vector3(cx, 0.025, cz), conc, false)
		w.box(Vector3(sw + 0.3, H, 0.3), Vector3(cx, H * 0.5, ZB + 0.15), bri)
		for sx in [x0 - 0.15, x1 + 0.15]:
			w.box(Vector3(0.3, H, ZB - ZF + 0.3), Vector3(sx, H * 0.5, cz + 0.15), bri)
		w.box(Vector3(sw + 0.6, 0.3, ZB - ZF + 0.6), Vector3(cx, H + 0.15, cz), rust)
		w.box(Vector3(sw + 0.6, 0.12, 1.0), Vector3(cx, H - 0.2, ZF - 0.5), rust, false)

		w.box(Vector3(sw, 0.9, 0.3), Vector3(cx, H - 0.45, ZF - 0.15), bri)
		w.box(Vector3(sw - 0.2, 0.5, 0.45), Vector3(cx, H - 1.15, ZF - 0.28), shutter, false)
		w.box(Vector3(sw * 0.86, 0.9, 0.12), Vector3(cx, H + 0.75, ZF - 0.3), Tex.color_mat(col.darkened(0.25), 0.6))
		w.box(Vector3(sw * 0.86 + 0.2, 0.08, 0.16), Vector3(cx, H + 1.22, ZF - 0.3), steel, false)
		w.label(KINDS[i][1], Vector3(cx, H + 0.78, ZF - 0.38), 64 if sw > 6.0 else 52, Color(1, 1, 1), PI, 10)
		w.label("Usta No: %d" % (12 + i), Vector3(x1 - 0.7, 2.0, ZF - 0.33), 22, Color(0.95, 0.9, 0.8), PI, 4)

		for k in 4:
			w.box(Vector3(w.rng.randf_range(0.5, 1.3), 0.01, w.rng.randf_range(0.4, 1.0)), Vector3(cx + w.rng.randf_range( - sw * 0.3, sw * 0.3), 0.055, cz + w.rng.randf_range(-4.5, 4.5)), dark, false, w.rng.randf() * PI)
		w.box(Vector3(sw - 1.0, 0.012, 0.25), Vector3(cx, 0.056, ZF + 0.6), steel, false)

		for fz in [ZF + 3.0, ZF + 8.5]:
			w.box(Vector3(0.12, 0.06, 2.4), Vector3(cx, H - 0.1, fz), tube, false)
		var l: = InteriorBuilder.omni(w, Vector3(cx, H - 0.6, cz), 10.0, 1.25, Color(0.92, 0.96, 1.0))
		l.shadow_enabled = false

		var P: = func(id: String, pos: Vector3, yaw: float = 0.0, col: Vector3 = Vector3.ZERO, col_off: Vector3 = Vector3.ZERO) -> void :
			w.prop(Props.get_mesh(id), Transform3D(Basis(Vector3.UP, yaw), pos), col, col_off)

		for fz in [ZF + 3.0, ZF + 8.5]:
			P.call("fluorescent", Vector3(cx, H - 0.2, fz), PI * 0.5)
		P.call("workbench", Vector3(x1 - 1.4, 0, ZB - 0.45), 0.0, Vector3(2.4, 0.95, 0.76), Vector3(0, 0.47, 0))
		P.call("radio", Vector3(x1 - 2.3, 0.94, ZB - 0.3), 0.3)
		P.call("tea_set", Vector3(x1 - 1.75, 0.94, ZB - 0.35), 0.0)
		P.call("pegboard", Vector3(x0 + 0.03, 1.35, ZB - 2.4), - PI * 0.5)
		P.call("tool_chest", Vector3(x1 - 0.35, 0, ZB - 2.3), PI * 0.5, Vector3(0.6, 1.5, 0.8), Vector3(0, 0.75, 0))

		P.call("fire_ext", Vector3(x0 + 0.25, 0, ZF + 0.45), PI * 0.5)
		P.call("trash_barrel", Vector3(x0 + 0.4, 0, ZF + 1.3), 0.0, Vector3(0.48, 0.75, 0.48), Vector3(0, 0.37, 0))
		P.call("wall_clock", Vector3(cx, 3.3, ZB - 0.02), 0.0)
		w.box(Vector3(0.6, 0.85, 0.02), Vector3(x0 + 0.02, 2.0, ZB - 5.2), Tex.color_mat(Color(0.95, 0.94, 0.9), 0.9), false)
		w.label("OTO YEDEK\nPARÇA\n2026", Vector3(x0 + 0.04, 2.05, ZB - 5.2), 18, Color(0.75, 0.1, 0.08), PI * 0.5, 0)
		P.call("hose_reel", Vector3(x1 - 0.02, 2.4, ZF + 4.6), PI * 0.5)
		P.call("bucket_broom", Vector3(x0 + 0.35, 0, ZB - 1.4), PI * 0.5)

		P.call("stool", Vector3(x0 + 0.7, 0, ZB - 0.6), 0.0)
		var car: = Vector3(cx, 0, ZF + CAR_DZ)
		var info: = {"kind": kind, "title": KINDS[i][1], "x0": x0, "x1": x1, "zf": ZF, "zb": ZB, "cx": cx, "cz": cz, 
			"car": car, "bench": Vector3(x1 - 1.5, 0, ZB - 1.6), "tea": Vector3(x0 + 0.7, 0, ZB - 1.3), 
			"door": Vector3(cx, 0, ZF - 1.0), "cabinet": Vector3(x1 - 1.0, 0, ZB - 2.3)}
		match kind:
			"lastikci":

				var mp: = Vector3(x1 - 0.8, 0, bz + 0.6)
				P.call("tire_changer", mp, PI * 0.5, Vector3(1.0, 1.0, 0.8), Vector3(0, 0.5, 0))
				var bp: = Vector3(x1 - 0.7, 0, bz + 2.4)
				P.call("wheel_balancer", bp, 0.0, Vector3(0.62, 0.9, 0.58), Vector3(0, 0.45, 0))
				P.call("tire_rack", Vector3(x0 + 0.35, 0, bz + 1.5), PI * 0.5, Vector3(0.5, 1.9, 1.85), Vector3(0, 0.95, 0))
				P.call("compressor", Vector3(x1 - 0.6, 0, ZF + 1.0), PI * 0.5, Vector3(0.5, 0.8, 1.0), Vector3(0, 0.4, 0))
				P.call("tire_stack", Vector3(x0 + 0.6, 0, ZF - 1.4), 0.3)
				P.call("tire_stack", Vector3(x0 + 1.35, 0, ZF - 1.45), 1.1)

				P.call("floor_jack", car + Vector3(0, 0, -2.35), PI)
				P.call("axle_stand", car + Vector3(-1.2, 0, -1.6), 0.4)
				info["machine"] = mp + Vector3(-0.85, 0, 0)
				info["machine_top"] = mp + Vector3(0, 1.0, 0)
				info["balance"] = bp + Vector3(-1.05, 0, 0)
				info["balance_top"] = bp + Vector3(-0.55, 0.7, 0)
				info["stack"] = Vector3(x0 + 1.9, 0, bz + 0.8)
			"yagci":

				P.call("lift_post", car + Vector3(-1.45, 0, -2.0), - PI * 0.5, Vector3(0.34, 2.9, 0.3), Vector3(0, 1.45, 0))
				P.call("lift_post_motor", car + Vector3(-1.45, 0, 2.0), - PI * 0.5, Vector3(0.34, 2.9, 0.3), Vector3(0, 1.45, 0))
				var drums: = ["oil_drum_rust", "oil_drum", "oil_drum_red", "oil_drum_green"]
				for k in 4:
					P.call(drums[k], Vector3(x1 - 0.45 - (k % 2) * 0.65, 0, bz + 0.5 + (k / 2) * 0.7), k * 0.7, Vector3(0.58, 0.9, 0.58), Vector3(0, 0.45, 0))
				P.call("shelf", Vector3(x0 + 0.28, 0, bz + 1.6), - PI * 0.5, Vector3(0.45, 1.9, 1.2), Vector3(0, 0.95, 0))
				w.label("MOTOR YAĞI · FİLTRE", Vector3(x0 + 0.04, 2.2, bz + 1.6), 22, Color(0.95, 0.85, 0.2), PI * 0.5, 4)
				P.call("oil_caddy", Vector3(x1 - 0.55, 0, ZF + 1.6), 0.0, Vector3(0.5, 0.9, 0.5), Vector3(0, 0.45, 0))
				w.label("ATIK YAĞ", Vector3(x1 - 0.79, 0.55, ZF + 1.6), 18, Color(0.1, 0.1, 0.1), - PI * 0.5, 0)
				P.call("jug_single", Vector3(x1 - 1.2, 0, ZB - 3.2), 0.4)
				info["drum"] = Vector3(x1 - 1.75, 0, bz + 0.85)
				info["shelf"] = Vector3(x0 + 1.0, 0, bz + 1.6)
				info["filter"] = Vector3(x0 + 1.0, 0, bz + 2.4)
			"kaportaci":
				P.call("parts_corner", Vector3(x0 + 0.3, 0, bz + 1.4), 0.0)
				P.call("hood_stand", Vector3(x1 - 0.9, 0, bz + 0.9), PI * 0.5, Vector3(0.9, 1.0, 0.9), Vector3(0, 0.5, 0))
				P.call("welder", Vector3(x1 - 0.5, 0, bz + 3.0), PI * 0.5, Vector3(0.6, 1.0, 0.8), Vector3(0, 0.5, 0))
				P.call("anvil", Vector3(x0 + 1.6, 0, bz + 3.6), 0.3, Vector3(0.5, 0.8, 0.5), Vector3(0, 0.4, 0))
				P.call("compressor", Vector3(x0 + 0.6, 0, ZF + 1.0), - PI * 0.5, Vector3(0.5, 0.8, 1.0), Vector3(0, 0.4, 0))
				info["hood_stand"] = Vector3(x1 - 1.75, 0, bz + 0.9)
				info["welder"] = Vector3(x1 - 1.3, 0, bz + 2.8)
				info["anvil"] = Vector3(x0 + 1.6, 0, bz + 3.0)
				info["panels"] = Vector3(x0 + 1.0, 0, bz + 1.5)
			"boyaci":

				for sx in [-2.1, 2.1]:
					w.box(Vector3(0.03, 3.4, 5.6), car + Vector3(sx, 1.7, 0), plastic, false)
					for lz in [-1.6, 1.6]:
						P.call("fluorescent", car + Vector3(sx * 0.98, 2.4, lz), 0.0)
				P.call("exhaust_fan", Vector3(cx, 2.6, bz - 0.05), 0.0)
				w.label("BOYA KABİNİ", Vector3(cx, 3.6, bz - 0.27), 30, Color(1, 1, 1), PI, 6)
				P.call("paint_shelf", Vector3(x1 - 0.25, 0, bz + 1.5), PI * 0.5, Vector3(0.4, 1.8, 1.1), Vector3(0, 0.9, 0))
				P.call("mix_table", Vector3(x0 + 0.65, 0, bz + 1.4), - PI * 0.5, Vector3(0.65, 0.9, 1.0), Vector3(0, 0.45, 0))
				P.call("ir_dryer", car + Vector3(2.0, 0, -2.6), PI * 0.75)
				P.call("masking_stand", Vector3(x0 + 0.6, 0, ZF + 0.9), 0.0)
				info["shelf"] = Vector3(x1 - 0.95, 0, bz + 1.5)
				info["mix"] = Vector3(x0 + 0.8, 0, bz + 2.1)
				info["dryer"] = car + Vector3(2.0, 0, -2.6)
			"tamirci", "elektrikci":

				var hp: = Vector3(x1 - 1.3, 0, bz + 1.0)
				P.call("engine_crane", hp, PI * 0.5)
				P.call("engine_hung", hp + Vector3(-0.82, 0.92, 0), PI * 0.5)
				P.call("engine", Vector3(x0 + 0.9, 0, bz + 0.9), - PI * 0.5, Vector3(0.8, 0.9, 0.9), Vector3(0, 0.45, 0))
				P.call("shelf", Vector3(x0 + 0.28, 0, bz + 3.0), - PI * 0.5, Vector3(0.45, 1.9, 1.2), Vector3(0, 0.95, 0))
				P.call("battery_charger", Vector3(x1 - 0.35, 0, ZF + 1.0), PI * 0.5)
				P.call("car_battery", Vector3(x1 - 0.4, 0, ZF + 1.6), 0.2)
				var dg: = Vector3(x1 - 0.6, 0, ZF + 2.4)
				P.call("diag_cart", dg, PI * 0.5, Vector3(0.6, 1.1, 0.5), Vector3(0, 0.55, 0))
				w.label("ARIZA TESPİT", dg + Vector3(-0.3, 0.32, 0), 14, Color(1, 1, 1), - PI * 0.5, 2)
				P.call("creeper", Vector3(x0 + 0.5, 0, ZF + 3.2), 0.0)
				info["engine_stand"] = Vector3(x0 + 1.75, 0, bz + 0.9)
				info["diag"] = dg + Vector3(-0.7, 0, 0)
				info["parts"] = Vector3(x0 + 1.0, 0, bz + 3.0)
				info["hoist"] = hp + Vector3(-1.4, 0, -0.6)
				if kind == "elektrikci":

					for k in 3:
						w.box(Vector3(0.5, 0.06, 1.2), Vector3(x0 + 0.3, 0.5 + k * 0.55, bz + 4.6), wood, false)
						for a in 3:
							w.box(Vector3(0.3, 0.22, 0.18), Vector3(x0 + 0.3, 0.64 + k * 0.55, bz + 4.2 + a * 0.38), Tex.color_mat(Color(0.08, 0.08, 0.09), 0.4), false)
					for k in 3:
						w.cylinder(0.22, 0.18, Vector3(x1 - 0.5, 0.11 + k * 0.2, ZB - 3.8), Tex.color_mat([Color(0.85, 0.1, 0.1), Color(0.1, 0.1, 0.1), Color(0.95, 0.75, 0.1)][k], 0.6), false)
					w.box(Vector3(0.02, 0.9, 1.4), Vector3(x1 - 0.02, 2.1, bz + 4.0), Tex.color_mat(Color(0.95, 0.94, 0.9), 0.9), false)
					w.label("AKÜ · MARŞ · ŞARJ DİNAMOSU\nFAR · KORNA · ALARM", Vector3(x1 - 0.04, 2.15, bz + 4.0), 16, Color(0.1, 0.15, 0.5), - PI * 0.5, 0)
					w.label("⚡", Vector3(cx, H + 1.35, ZF - 0.35), 40, Color(1, 0.85, 0.2), PI, 6)

		var cs: = CollisionShape3D.new()
		var sh: = BoxShape3D.new()
		sh.size = Vector3(1.8, 1.25, 4.2)
		cs.shape = sh
		cs.position = car + Vector3(0, 0.75, 0)
		w._static_body.add_child(cs)
		w.building_rects.append(Rect2(x0, ZF, sw, ZB - ZF))
		shops.append(info)
	w.points["sanayi_sitesi"] = shops

	var kemal_span: Array = sp[3]
	w.points["sanayi"] = Vector3((float(kemal_span[0]) + float(kemal_span[1])) * 0.5, 0, ZF - 1.2)
	w.label("USTA KEMAL · GALERİ · BOYA", Vector3(w.points["sanayi"].x, 3.1, ZF - 0.42), 23, Color(1.0, 0.85, 0.25), PI, 5)
	_build_back_street(w, conc, rust, steel, tire, wood, dark)



static func _build_back_street(w: WorldBuilder, conc: Material, rust: Material, steel: Material, tire: Material, wood: Material, dark: Material) -> void :
	var asph: = Tex.color_mat(Color(0.2, 0.2, 0.22), 0.95)
	var line: = Tex.color_mat(Color(0.85, 0.82, 0.6), 0.8)
	var r: = Rect2(STREET_X0, STREET_Z - STREET_HW, STREET_X1 - STREET_X0, STREET_HW * 2.0)
	w.roads.append(r)
	var n: = 6
	for k in n:
		var x: = STREET_X0 + (k + 0.5) * r.size.x / n
		w.box(Vector3(r.size.x / n, 0.04, r.size.y), Vector3(x, 0.022, STREET_Z), asph, false)
	var x: = STREET_X0 + 4.0
	while x < STREET_X1 - 3.0:
		w.box(Vector3(2.0, 0.02, 0.12), Vector3(x, 0.045, STREET_Z), line, false)
		x += 5.0
	for k in 14:
		w.box(Vector3(w.rng.randf_range(0.6, 1.6), 0.01, w.rng.randf_range(0.4, 1.0)), Vector3(w.rng.randf_range(STREET_X0 + 2, STREET_X1 - 2), 0.05, STREET_Z + w.rng.randf_range(-2.2, 2.2)), dark, false, w.rng.randf() * PI)
	w.points["sanayi_sokak"] = Vector3(-43.0, 0, STREET_Z)

	var P: = func(id: String, pos: Vector3, yaw: float = 0.0, col: Vector3 = Vector3.ZERO, col_off: Vector3 = Vector3.ZERO) -> void :
		w.prop(Props.get_mesh(id), Transform3D(Basis(Vector3.UP, yaw), pos), col, col_off)
	var sz: = STREET_Z - STREET_HW - 0.75
	for st in [-61.0, -52.5, -40.0, -31.0, -19.5]:
		P.call("tire_stack", Vector3(st, 0, sz + 0.1), w.rng.randf() * TAU)
		P.call("tire_stack", Vector3(st + 0.8, 0, sz + 0.05), w.rng.randf() * TAU)
	for dr in [[-57.0, "oil_drum_rust"], [-56.3, "oil_drum"], [-35.5, "oil_drum_red"], [-26.0, "oil_drum_rust"]]:
		P.call(dr[1], Vector3(dr[0], 0, sz + 0.1), w.rng.randf() * TAU, Vector3(0.58, 0.9, 0.58), Vector3(0, 0.45, 0))

	for jc in [[-49.5, 0.15, Color(0.45, 0.2, 0.12)], [-14.5, -0.1, Color(0.3, 0.35, 0.4)]]:
		var jx: float = jc[0]
		var body: = Tex.color_mat(jc[2], 0.9, 0.2)
		w.box(Vector3(4.0, 0.9, 1.8), Vector3(jx, 0.55, sz - 1.4), body, true, jc[1])
		w.box(Vector3(2.0, 0.6, 1.6), Vector3(jx - 0.2, 1.3, sz - 1.4), body, false, jc[1])
		w.box(Vector3(1.9, 0.5, 1.5), Vector3(jx - 0.2, 1.32, sz - 1.4), Tex.color_mat(Color(0.1, 0.12, 0.12, 0.8), 0.2), false, jc[1])
		w.box(Vector3(0.5, 0.1, 0.5), Vector3(jx + 1.4, 0.06, sz + 0.2), rust, false)

	var tx: = -33.0
	w.box(Vector3(3.0, 0.9, 0.8), Vector3(tx, 0.45, sz - 0.05), wood)
	w.box(Vector3(0.1, 2.4, 0.1), Vector3(tx - 1.45, 1.2, sz + 0.2), steel, false)
	w.box(Vector3(0.1, 2.4, 0.1), Vector3(tx + 1.45, 1.2, sz + 0.2), steel, false)
	w.box(Vector3(3.2, 0.06, 1.2), Vector3(tx, 2.42, sz + 0.1), Tex.color_mat(Color(0.2, 0.35, 0.6), 0.8), false)
	w.label("ÇIKMA PARÇA · YEDEK PARÇA", Vector3(tx, 2.75, sz + 0.72), 26, Color(1, 0.9, 0.4), 0.0, 5)
	for k in 4:
		w.cylinder(0.3, 0.2, Vector3(tx - 1.0 + k * 0.65, 1.0, sz - 0.05), steel, false)
	w.box(Vector3(0.9, 1.1, 0.08), Vector3(tx + 2.2, 0.55, sz + 0.1), Tex.color_mat(Color(0.6, 0.12, 0.1), 0.6), false, 0.2)
	w.points["cikma_parca"] = Vector3(tx, 0, sz + 0.7)

	var hx0: = -11.5
	var hx1: = -5.7   # v0.42.2: −5.0'te çit kaldırım hattına (x = −5,2) değiyordu, yayalar çite sürtüp takılıyordu
	var hz0: = ZF
	var hz1: = ZB
	var fence: = Tex.color_mat(Color(0.6, 0.62, 0.64, 0.22), 0.4, 0.6)
	fence.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	w.box(Vector3(hx1 - hx0, 2.2, 0.06), Vector3((hx0 + hx1) * 0.5, 1.1, hz1), fence)
	w.box(Vector3(0.06, 2.2, hz1 - hz0), Vector3(hx0, 1.1, (hz0 + hz1) * 0.5), fence)
	w.box(Vector3(0.06, 2.2, hz1 - hz0), Vector3(hx1, 1.1, (hz0 + hz1) * 0.5), fence)
	w.box(Vector3(2.0, 2.2, 0.06), Vector3(hx0 + 1.0, 1.1, hz0), fence)
	w.box(Vector3(2.0, 2.2, 0.06), Vector3(hx1 - 1.0, 1.1, hz0), fence)
	w.box(Vector3(hx1 - hx0, 0.04, hz1 - hz0), Vector3((hx0 + hx1) * 0.5, 0.02, (hz0 + hz1) * 0.5), Tex.color_mat(Color(0.35, 0.3, 0.25), 1.0), false)

	var xs: = hx0
	while xs <= hx1 + 0.01:
		w.box(Vector3(0.07, 2.3, 0.07), Vector3(xs, 1.15, hz0), steel, false)
		w.box(Vector3(0.07, 2.3, 0.07), Vector3(xs, 1.15, hz1), steel, false)
		xs += 1.6
	var zs2: = hz0
	while zs2 <= hz1 + 0.01:
		w.box(Vector3(0.07, 2.3, 0.07), Vector3(hx0, 1.15, zs2), steel, false)
		w.box(Vector3(0.07, 2.3, 0.07), Vector3(hx1, 1.15, zs2), steel, false)
		zs2 += 1.6
	for zz in [hz0, hz1]:
		w.box(Vector3(hx1 - hx0, 0.05, 0.05), Vector3((hx0 + hx1) * 0.5, 2.22, zz), steel, false)
	w.box(Vector3(hx1 - hx0 + 0.4, 1.0, 0.1), Vector3((hx0 + hx1) * 0.5, 2.7, hz0), Tex.color_mat(Color(0.15, 0.15, 0.17), 0.7), false)
	w.label("HURDACI BEDRİ · HER TÜRLÜ HURDA ALINIR", Vector3((hx0 + hx1) * 0.5, 2.72, hz0 - 0.08), 22, Color(1, 0.6, 0.15), PI, 5)
	for k in 3:
		var jz: = hz0 + 2.8 + k * 3.3
		var jcol: = Tex.color_mat([Color(0.5, 0.25, 0.1), Color(0.35, 0.38, 0.32), Color(0.55, 0.5, 0.4)][k], 0.9, 0.2)
		w.box(Vector3(1.8, 0.9, 4.0), Vector3(-8.2, 0.45 + (0.9 if k == 1 else 0.0), jz), jcol, true, 0.1 * k)
		w.box(Vector3(1.6, 0.55, 2.0), Vector3(-8.2, 1.15 + (0.9 if k == 1 else 0.0), jz - 0.2), jcol, false, 0.1 * k)
	w.box(Vector3(1.8, 0.9, 4.0), Vector3(-8.2, 0.45, hz0 + 6.1), Tex.color_mat(Color(0.25, 0.25, 0.28), 0.9, 0.2), true)
	for k in 6:
		P.call("tire_stack", Vector3(hx0 + 0.8, 0, hz0 + 1.2 + k * 1.6), w.rng.randf() * TAU)
	w.building_rects.append(Rect2(hx0, hz0, hx1 - hx0, hz1 - hz0))
	w.shop_labels["Hurdacı Bedri"] = Vector3(-8.2, 0, hz0 - 1.0)
	w.points["hurdaci"] = Vector3((hx0 + hx1) * 0.5, 0, hz0 - 1.2)
