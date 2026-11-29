class_name DistrictBuilder
extends RefCounted





const RECT: = Rect2(-64, 114, 128, 126)
const STRIP_Z0: = 100.5
const WALL_Z: = 114.0
const BACK_Z: = 240.0
const HOLE_X: = -48.3
const BLOCKS: = [Rect2(-62, 116, 55.5, 39), Rect2(6.5, 116, 55.5, 39), Rect2(-62, 165, 55.5, 35), 
	Rect2(6.5, 165, 55.5, 35), Rect2(-62, 210, 55.5, 28), Rect2(6.5, 210, 55.5, 28)]
const ROADS: = [Rect2(-4, 100.5, 8, 139.5), Rect2(-64, 156.5, 128, 7), Rect2(-64, 201.5, 128, 7)]
const TAGS: = ["ÇAKALLAR", "YOKUŞBAŞI", "Ç.N.", "BURASI BİZİM", "GİRMEK YASAK", "SANAYİCİLER ÖLÜ", "ÇAKAL"]

## v0.24.2: duvar boşlukları — delik (HOLE_X) ve Çakal Yamacı'na açılan yan kapılar (x=±70)
const GAPS: = [[-48.3, 0.75], [-70.0, 4.5], [70.0, 4.5]]

static func _split(a: float, b: float) -> Array:
	var out: Array = [[a, b]]
	for g in GAPS:
		var nxt: Array = []
		for pc in out:
			var g0: float = g[0] - g[1]
			var g1: float = g[0] + g[1]
			if pc[0] < g0 and pc[1] > g1:
				nxt.append([pc[0], g0])
				nxt.append([g1, pc[1]])
			else:
				nxt.append(pc)
		out = nxt
	return out

static func build(w: WorldBuilder) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = 777
	var m_dirt: = Tex.pbr("dirt", Vector3(6, 6, 6), null, 1.0)
	# v0.58.0: Yokuşbaşı baştan — tozlu toprak ve molozlu yollar yerine düzgün asfalt, parke kaldırım, bakımlı
	# bahçeler ve sıra sıra renkli sıvalı, kiremit çatılı iki katlı mahalle evleri
	var m_yard: = Tex.color_mat(Color(0.34, 0.52, 0.25), 0.95)   # v0.59.1: lekeli çimen dokusu yerine düz bakımlı çimen
	var m_old: = Tex.pbr("asphalt", Vector3(8, 8, 8), Tex.asphalt(), 1.0)
	var m_walk: = Tex.pbr("pavement", Vector3(2.0, 2.0, 2.0), Tex.pavement(), 1.0)
	var m_curb: = Tex.color_mat(Color(0.72, 0.72, 0.7), 0.85)
	var m_line: = Tex.color_mat(Color(0.95, 0.95, 0.92), 0.6)
	var m_briket: = Tex.pbr("briket", Vector3(2, 2, 2), null, 1.0)
	var m_brick: = Tex.pbr("brick", Vector3(2, 2, 2), null, 1.0)
	var m_rust: = Tex.pbr("rust", Vector3(2, 2, 2), null, 1.0)
	var gk: Array = []
	for i in 4:
		gk.append(Tex.pbr("gk%d" % i, Vector3(4, 2.9, 4), null, 1.0))
	gk.append(m_brick)
	var wire: = Tex.color_mat(Color(0.12, 0.12, 0.12), 0.5, 0.6)


	var cs: = CollisionShape3D.new()
	var sh: = BoxShape3D.new()
	sh.size = Vector3(220, 1.0, 160)
	cs.shape = sh
	cs.position = Vector3(0, -0.5, 175)
	w._static_body.add_child(cs)
	for cx in range(-2, 2):
		for cz in [0, 1, 2]:
			var c: = Vector3((cx + 0.5) * 55.0, -0.48, 125.0 + cz * 50.0)
			w.box(Vector3(55, 1.0, 50), c, m_walk, false)

	for r in ROADS:
		var horizontal: bool = r.size.x > r.size.y
		var n: = int(ceil((r.size.x if horizontal else r.size.y) / 45.0))
		for i in n:
			var a: = float(i) / n
			var b: = float(i + 1) / n
			if horizontal:
				var x0: float = r.position.x + r.size.x * a
				var x1: float = r.position.x + r.size.x * b
				w.box(Vector3(x1 - x0, 0.04, r.size.y), Vector3((x0 + x1) * 0.5, 0.02, r.get_center().y), m_old, false)   # v0.59.1: kavşakta iki asfalt 4 mm arayla titriyordu
			else:
				var z0: float = r.position.y + r.size.y * a
				var z1: float = r.position.y + r.size.y * b
				w.box(Vector3(r.size.x, 0.04, z1 - z0), Vector3(r.get_center().x, 0.04, (z0 + z1) * 0.5), m_old, false)

		# orta şerit (kesik beyaz çizgi)
		var ln: float = r.size.x if horizontal else r.size.y
		var k: = 0
		while k * 4.0 + 2.0 < ln:
			var t0: float = k * 4.0 + 1.0
			if horizontal:
				var lx: float = r.position.x + t0 + 1.0
				if absf(lx) > 6.0:
					w.box(Vector3(2.0, 0.012, 0.14), Vector3(lx, 0.05, r.get_center().y), m_line, false)   # v0.78.0: asfalttan 1 mm yukarıdaydı, titriyordu
			else:
				var lz: float = r.position.y + t0 + 1.0
				if absf(lz - 160.0) > 6.0 and absf(lz - 205.0) > 6.0:
					w.box(Vector3(0.14, 0.01, 2.0), Vector3(r.get_center().x, 0.066, lz), m_line, false)
			k += 1


	var wall_h: = 3.2
	var front_segments: = [[-100.0, -6.0], [6.0, 100.0]]
	for seg in front_segments:
		var a: float = seg[0]
		var b: float = seg[1]
		var pieces: = _split(a, b)
		for pc in pieces:
			var l: float = pc[1] - pc[0]
			w.box(Vector3(l, wall_h, 0.4), Vector3((pc[0] + pc[1]) * 0.5, wall_h * 0.5, WALL_Z), m_briket)
			w.box(Vector3(l, 0.05, 0.05), Vector3((pc[0] + pc[1]) * 0.5, wall_h + 0.25, WALL_Z), wire, false)
			w.box(Vector3(l, 0.05, 0.05), Vector3((pc[0] + pc[1]) * 0.5, wall_h + 0.45, WALL_Z), wire, false)

	w.box(Vector3(1.5, 1.1, 0.4), Vector3(HOLE_X, wall_h - 0.55, WALL_Z), m_briket)
	for k in 4:
		rng.randf(); rng.randf(); rng.randf()   # v0.59.1: delik önündeki yerde duran briket parçaları kaldırıldı (tohum düzeni korunuyor)
	for side in [-1.0, 1.0]:
		w.box(Vector3(0.4, wall_h, BACK_Z - WALL_Z), Vector3(side * 64.0, wall_h * 0.5, (WALL_Z + BACK_Z) * 0.5), m_briket)
		w.box(Vector3(0.05, 0.05, BACK_Z - WALL_Z), Vector3(side * 64.0, wall_h + 0.3, (WALL_Z + BACK_Z) * 0.5), wire, false)

		w.box(Vector3(0.4, wall_h, WALL_Z - STRIP_Z0), Vector3(side * 100.2, wall_h * 0.5, (WALL_Z + STRIP_Z0) * 0.5), m_briket)
	w.box(Vector3(128.4, wall_h, 0.4), Vector3(0, wall_h * 0.5, BACK_Z), m_briket)


	for b in [[Vector3(0, 10, WALL_Z), Vector3(200, 20, 0.4)], [Vector3(-64, 10, 177), Vector3(0.4, 20, 126)], [Vector3(64, 10, 177), Vector3(0.4, 20, 126)], [Vector3(0, 10, BACK_Z), Vector3(128, 20, 0.4)]]:
		var size: Vector3 = b[1]
		var pos: Vector3 = b[0]
		if size.x > 150.0:

			for seg2 in _split(-100.0, -6.0) + _split(6.0, 100.0):
				var c2: = CollisionShape3D.new()
				var s2: = BoxShape3D.new()
				s2.size = Vector3(seg2[1] - seg2[0], 16, 0.4)
				c2.shape = s2
				c2.position = Vector3((seg2[0] + seg2[1]) * 0.5, wall_h + 8.0, WALL_Z)
				w._static_body.add_child(c2)
			continue

		var bc: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = size
		bc.shape = bs
		bc.position = pos
		w._static_body.add_child(bc)


	for side in [-1.0, 1.0]:
		w.box(Vector3(0.8, 3.8, 0.8), Vector3(side * 6.0, 1.9, WALL_Z), Tex.color_mat(Color(0.55, 0.55, 0.53), 0.9))
	var booth: = Vector3(-9.5, 0, 110.5)
	w.box(Vector3(2.4, 2.6, 2.4), booth + Vector3(0, 1.3, 0), m_brick)
	w.box(Vector3(2.8, 0.15, 2.8), booth + Vector3(0, 2.68, 0), m_rust, false)
	w.box(Vector3(1.4, 0.8, 0.05), booth + Vector3(0, 1.6, 1.22), w.m_glass, false)
	w.label("KONTROL", booth + Vector3(0, 2.3, 1.24), 32, Color(0.9, 0.9, 0.9), 0.0, 4)
	w.box(Vector3(8.0, 1.2, 0.08), Vector3(0, wall_h + 0.9, WALL_Z - 0.3), Tex.color_mat(Color(0.12, 0.12, 0.13), 0.7), false)
	w.label("YOKUŞBAŞI\nİZİNSİZ GİRİLMEZ", Vector3(0, wall_h + 0.9, WALL_Z - 0.36), 54, Color(0.9, 0.2, 0.15), PI, 6)

	# v0.59.1: bariyer yerine demir sürgülü kapı — iki yanından geçilemez; kartla gelene açılır (Territory)
	var gate: = Node3D.new()
	gate.name = "SurguluKapi"
	gate.position = Vector3(-6.0, 0.0, WALL_Z - 0.55)
	w.geo_root.add_child(gate)
	gate.set_meta("base_x", -6.0)
	var iron: = Tex.color_mat(Color(0.13, 0.14, 0.15), 0.45, 0.75)
	var iron2: = Tex.color_mat(Color(0.32, 0.18, 0.1), 0.8, 0.4)
	var gw: = 12.0
	var gh: = 2.9
	var parts: Array = []
	parts.append([Vector3(gw, 0.14, 0.12), Vector3(gw * 0.5, 0.12, 0), iron])
	parts.append([Vector3(gw, 0.12, 0.12), Vector3(gw * 0.5, gh * 0.5, 0), iron])
	parts.append([Vector3(gw, 0.14, 0.12), Vector3(gw * 0.5, gh, 0), iron])
	for k in 49:
		parts.append([Vector3(0.05, gh, 0.05), Vector3(0.12 + k * (gw - 0.24) / 48.0, gh * 0.5, 0), iron])
		parts.append([Vector3(0.05, 0.22, 0.05), Vector3(0.12 + k * (gw - 0.24) / 48.0, gh + 0.18, 0), iron])
	for k in 6:
		parts.append([Vector3(1.9, 1.0, 0.03), Vector3(1.0 + k * 2.0, 0.75, 0.04), iron2])
	for k in 5:
		parts.append([Vector3(0.12, gh, 0.14), Vector3(k * 3.0, gh * 0.5, 0), iron])
	parts.append([Vector3(0.12, gh, 0.14), Vector3(gw, gh * 0.5, 0), iron])
	for pp in parts:
		var mi: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = pp[0]
		mi.mesh = bm
		mi.position = pp[1]
		mi.material_override = pp[2]
		gate.add_child(mi)
	# tekerlekler
	for k in 3:
		var wm: = MeshInstance3D.new()
		var cm: = CylinderMesh.new()
		cm.top_radius = 0.09
		cm.bottom_radius = 0.09
		cm.height = 0.06
		wm.mesh = cm
		wm.rotation.x = PI * 0.5
		wm.position = Vector3(1.0 + k * 5.0, 0.06, 0)
		wm.material_override = iron
		gate.add_child(wm)
	var lbl: = Label3D.new()
	lbl.text = "ÖZEL MÜLK · GİRMEK YASAKTIR"
	lbl.font_size = 40
	lbl.outline_size = 6
	lbl.modulate = Color(0.95, 0.85, 0.2)
	lbl.position = Vector3(gw * 0.5, 1.2, -0.08)
	lbl.rotation.y = PI
	gate.add_child(lbl)
	var gbody: = StaticBody3D.new()
	gbody.collision_layer = 1
	var gcs: = CollisionShape3D.new()
	var gsh: = BoxShape3D.new()
	gsh.size = Vector3(gw, 4.0, 0.4)
	gcs.shape = gsh
	gcs.position = Vector3(gw * 0.5, 2.0, 0)
	gbody.add_child(gcs)
	gate.add_child(gbody)
	w.gate_node = gate
	w.gate_body = gbody
	# ray (kapının kaydığı demir hat) ve sağdaki kapı cebi
	w.box(Vector3(26.0, 0.04, 0.16), Vector3(6.0, 0.02, WALL_Z - 0.55), iron, false)
	# v0.59.1: duvardaki delik — kapalı (sac levha + çivili tahta); yalnız defter görevinde açılır
	var hole: = Node3D.new()
	hole.name = "DelikKapagi"
	hole.position = Vector3(HOLE_X, 0, WALL_Z)
	w.geo_root.add_child(hole)
	for hp in [[Vector3(1.6, 2.15, 0.06), Vector3(0, 1.075, -0.24), Tex.color_mat(Color(0.45, 0.28, 0.16), 0.9, 0.3)],
			[Vector3(1.7, 0.16, 0.08), Vector3(0, 1.6, -0.3), Tex.color_mat(Color(0.5, 0.36, 0.2), 0.9)],
			[Vector3(1.7, 0.16, 0.08), Vector3(0, 0.6, -0.3), Tex.color_mat(Color(0.5, 0.36, 0.2), 0.9)],
			[Vector3(1.6, 2.15, 0.06), Vector3(0, 1.075, 0.24), Tex.color_mat(Color(0.45, 0.28, 0.16), 0.9, 0.3)]]:
		var mi2: = MeshInstance3D.new()
		var bm2: = BoxMesh.new()
		bm2.size = hp[0]
		mi2.mesh = bm2
		mi2.position = hp[1]
		mi2.material_override = hp[2]
		hole.add_child(mi2)
	var hbody: = StaticBody3D.new()
	var hcs: = CollisionShape3D.new()
	var hsh: = BoxShape3D.new()
	hsh.size = Vector3(1.6, 3.0, 0.6)
	hcs.shape = hsh
	hcs.position = Vector3(0, 1.5, 0)
	hbody.add_child(hcs)
	hole.add_child(hbody)
	w.hole_node = hole

	var green: = Tex.color_mat(Color(0.18, 0.32, 0.2), 0.6, 0.4)
	# v0.27.7: konteynerler duvara 0.6 m yakındı (oyuncu 0.64 m) — arkalarından geçilemiyordu. Duvardan 1.3 m açıldı,
	# iki yandan girilip delikten geçilebiliyor.
	for k in 3:
		w.box(Vector3(1.9, 1.35, 1.2), Vector3(HOLE_X - 2.2 + k * 2.1, 0.68, WALL_Z - 2.1), green)
	w.label("YOKUŞBAŞI ↑", Vector3(5.5, 2.2, 104), 40, Color(1, 1, 1), PI * 0.5, 6)
	w.cylinder(0.05, 2.2, Vector3(5.5, 1.1, 104), wire, false)
	var planted: = 0
	while planted < 10:
		var tx: = rng.randf_range(-95, 95)
		if absf(tx) < 10.0 or absf(tx - HOLE_X) < 5.0:
			continue
		w.tree(Vector3(tx, 0, rng.randf_range(103, 110)), rng.randf_range(0.7, 1.0))
		planted += 1


	# v0.58.0: renk paleti (sıva tonları) ve kiremit
	var plaster: Array = []
	for c in [Color(0.98, 0.9, 0.78), Color(0.96, 0.82, 0.72), Color(0.85, 0.92, 0.86), Color(0.88, 0.9, 0.97), Color(0.99, 0.95, 0.88), Color(0.95, 0.86, 0.9), Color(0.93, 0.93, 0.86)]:
		var pm: StandardMaterial3D = Tex.pbr("plaster0", Vector3(3, 3, 3), null, 0.9, 0.25).duplicate()
		pm.albedo_color = c
		plaster.append(pm)
	var roofm: = Tex.pbr("rooftile", Vector3(2, 2, 2), null, 0.85)
	var tree_spots: Array = []
	for bi in BLOCKS.size():
		var r: Rect2 = BLOCKS[bi]
		var inner: = r.grow(-2.5)
		var lp: = r.grow(-1.0)
		w.sidewalk_loops.append(PackedVector3Array([
			Vector3(lp.position.x, 0, lp.position.y), Vector3(lp.end.x, 0, lp.position.y), 
			Vector3(lp.end.x, 0, lp.end.y), Vector3(lp.position.x, 0, lp.end.y)]))
		# bloğun içi bakımlı çimen (kaldırımdan alçak bordürle ayrılır)
		w.box(Vector3(inner.size.x, 0.06, inner.size.y), Vector3(inner.get_center().x, 0.03, inner.get_center().y), m_yard, false)
		# parke kaldırım + bordür (bloğun dört kenarı)
		# v0.78.0: kaldırım parkesi bordürün içinden başlar — dış yüzleri bordürle aynı düzlemdeydi, kenarda beyaz çizgi titriyordu
		for e in [[Vector3(r.get_center().x, 0, r.position.y + 1.33), Vector3(r.size.x - 0.32, 0, 2.34)], [Vector3(r.get_center().x, 0, r.end.y - 1.33), Vector3(r.size.x - 0.32, 0, 2.34)],
				[Vector3(r.position.x + 1.33, 0, r.get_center().y), Vector3(2.34, 0, r.size.y - 5.0)], [Vector3(r.end.x - 1.33, 0, r.get_center().y), Vector3(2.34, 0, r.size.y - 5.0)]]:
			var c: Vector3 = e[0]
			var sz: Vector3 = e[1]
			w.box(Vector3(sz.x, 0.1, sz.z), c + Vector3(0, 0.05, 0), m_walk, false)
		for e in [[Vector3(r.get_center().x, 0, r.position.y + 0.08), Vector3(r.size.x, 0, 0.16)], [Vector3(r.get_center().x, 0, r.end.y - 0.08), Vector3(r.size.x, 0, 0.16)],
				[Vector3(r.position.x + 0.08, 0, r.get_center().y), Vector3(0.16, 0, r.size.y - 0.34)], [Vector3(r.end.x - 0.08, 0, r.get_center().y), Vector3(0.16, 0, r.size.y - 0.34)]]:
			w.box(Vector3((e[1] as Vector3).x, 0.16, (e[1] as Vector3).z), (e[0] as Vector3) + Vector3(0, 0.08, 0), m_curb, false)
		# kaldırım ağaçları: ana yola bakan kenarda
		var road_edge_x: float = r.end.x - 1.2 if r.end.x < 0.0 else r.position.x + 1.2
		var tz: float = r.position.y + 6.0
		while tz < r.end.y - 4.0:
			tree_spots.append(Vector3(road_edge_x, 0, tz))
			tz += 11.0
		for edge in [[inner.position.y, -1.0], [inner.end.y, 1.0]]:
			var zf: float = edge[0]
			var facing: float = edge[1]
			# eşit genişlikte, eşit aralıklı, ortalanmış sıra evler
			var hw: = 8.0
			var gap: = 1.2
			var n: = int((inner.size.x + gap) / (hw + gap))
			var x: float = inner.position.x + (inner.size.x - (n * hw + (n - 1) * gap)) * 0.5
			for hi in n:
				var xe: = x + hw
				var skip: = false
				if bi == 0 and facing < 0.0 and xe > HOLE_X - 4.0 and x < HOLE_X + 4.0:
					skip = true
				if bi == 3 and facing > 0.0 and xe > 10.0 and x < 26.0:
					skip = true
				if bi == 2 and facing < 0.0 and xe > -44.0 and x < -26.0:
					skip = true
				if not skip:
					var floors: = 2 if (hi + bi) % 4 != 3 else 1
					_ev(w, rng, x, xe, zf, 7.5, floors, facing, plaster[(hi * 3 + bi * 2 + int(facing > 0.0)) % plaster.size()], roofm, m_rust)
				x = xe + gap

	for tp in tree_spots:
		w.box(Vector3(1.1, 0.12, 1.1), tp + Vector3(0, 0.06, 0), m_curb, false)
		w.box(Vector3(0.9, 0.04, 0.9), tp + Vector3(0, 0.12, 0), m_dirt, false)
		w.tree(tp, 0.8)

	_kiraathane(w, rng, Vector3(18, 0, 197.5), m_brick, m_rust)

	_depo(w, Vector3(-35, 0, 167.5), m_rust, m_briket)

	var fire_mat: = Tex.emissive_mat(Color(1.0, 0.5, 0.15), 3.0)
	for fp in [Vector3(-5.6, 0, 151.0), Vector3(5.6, 0, 212.0), Vector3(-30, 0, 211.2), Vector3(5.4, 0, 121.0)]:
		w.cylinder(0.32, 0.9, fp + Vector3(0, 0.45, 0), m_rust, true)
		w.box(Vector3(0.45, 0.25, 0.45), fp + Vector3(0, 1.0, 0), fire_mat, false)
		var fl: = OmniLight3D.new()
		fl.position = fp + Vector3(0, 1.4, 0)
		fl.omni_range = 7.0
		fl.light_energy = 1.6
		fl.light_color = Color(1.0, 0.55, 0.2)
		fl.distance_fade_enabled = true
		fl.distance_fade_begin = 50.0
		fl.distance_fade_length = 10.0
		w.geo_root.add_child(fl)
		w.fire_lights.append(fl)
	var pole: = Tex.color_mat(Color(0.16, 0.22, 0.2), 0.5, 0.5)
	for li in 10:
		var lz: float = 124.0 + (li >> 1) * 23.0
		var lsx: = 1.0 if li % 2 == 0 else -1.0
		if absf(lz - 160.0) < 5.0 or absf(lz - 205.0) < 5.0:
			lz += 6.0
		w.cylinder(0.08, 5.0, Vector3(lsx * 4.8, 2.5, lz), pole, true)
		w.box(Vector3(0.9, 0.06, 0.06), Vector3(lsx * 4.4, 4.9, lz), pole, false)
		w.box(Vector3(0.35, 0.1, 0.25), Vector3(lsx * 4.0, 4.85, lz), w.bulb_mat, false)
		if li % 2 == 1:
			continue
		var l: = SpotLight3D.new()
		l.position = Vector3(4.2, 4.85, lz)
		l.rotation = Vector3( - PI * 0.5, 0, 0)
		l.spot_range = 11.0
		l.spot_angle = 58.0
		l.light_energy = 0.0
		l.light_color = Color(1.0, 0.7, 0.4)
		l.distance_fade_enabled = true
		l.distance_fade_begin = 60.0
		l.distance_fade_length = 12.0
		w.geo_root.add_child(l)
		w.night_lights.append(l)

	for k in 26:
		var p: = Vector3.ZERO
		if k < 10:
			p = Vector3(-74.0 - rng.randf() * 10.0, 0, 118.0 + k * 13.0)
		elif k < 20:
			p = Vector3(74.0 + rng.randf() * 10.0, 0, 118.0 + (k - 10) * 13.0)
		else:
			p = Vector3(-55.0 + (k - 20) * 22.0, 0, 250.0 + rng.randf() * 6.0)
		var hh: = rng.randf_range(4.0, 9.0) + float(p.z - 114.0) * 0.03
		if k < 20:
			continue   # v0.24.2: yan şeritler artık Çakal Yamacı (mülkler) — dolgu kutuları kaldırıldı
		w.box(Vector3(9, hh, 9), p + Vector3(0, hh * 0.5, 0), gk[k % gk.size()], false)

	w.points["gate"] = Vector3(0, 0, 110.5)
	w.points["gate_in"] = Vector3(0, 0, 118.5)
	w.points["hole_out"] = Vector3(HOLE_X, 0, 113.1)
	w.points["hole_in"] = Vector3(HOLE_X, 0, 117.0)
	w.points["kiraathane"] = Vector3(18, 0, 199.5)
	w.points["depo"] = Vector3(-35, 0, 165.8)
	w.shop_labels["Yokuşbaşı"] = Vector3(0, 0, 160)
	w.shop_labels["Kıraathane"] = Vector3(18, 0, 195)
	w.shop_labels["Depo"] = Vector3(-35, 0, 172)
	for r in ROADS:
		w.roads.append(r)

	# v0.59.1: kapı sürgülü ve kapalı — yayalar kapının önüne kadar gelir, delik kapalı
	w.ped_chains.append([Vector3(5.2, 0, 98.8), Vector3(5.0, 0, 106.0), Vector3(7.5, 0, 111.4)])
	w.ped_chains.append([Vector3(5.0, 0, 106.0), Vector3(-20.0, 0, 106.0), Vector3(HOLE_X - 4.0, 0, 106.0), Vector3(HOLE_X - 4.0, 0, 111.0)])



## v0.58.0: düzenli mahalle evi — renkli sıva, beyaz söveli pencereler, yeşil panjur, üst katta küçük balkon,
## kemerli saçaklı kapı, kapı önünde saksılar, kiremit beşik çatı, bacası. (ön yüz z_front, dışa bakış yönü facing)
static func _ev(w: WorldBuilder, rng: RandomNumberGenerator, x0: float, x1: float, z_front: float, depth: float, floors: int, facing: float, wall: Material, roofm: Material, m_rust: Material) -> void:
	var fh: = 3.0
	var h: = floors * fh + 0.3
	var z_back: = z_front - facing * depth
	var zc: = (z_front + z_back) * 0.5
	var cx: = (x0 + x1) * 0.5
	var wd: = x1 - x0
	var white: = Tex.color_mat(Color(0.97, 0.97, 0.95), 0.5)
	var shutter: = Tex.color_mat([Color(0.25, 0.45, 0.35), Color(0.45, 0.28, 0.2), Color(0.25, 0.35, 0.55)][int(absf(cx)) % 3], 0.6)
	var glass: = Tex.color_mat(Color(0.18, 0.24, 0.3, 0.92), 0.08, 0.6)
	var warm: = Tex.emissive_mat(Color(1.0, 0.85, 0.6), 0.4)
	var wood: = Tex.color_mat(Color(0.45, 0.28, 0.16), 0.6)
	var base: = Tex.color_mat(Color(0.55, 0.52, 0.48), 0.85)
	var o: = facing   # dış normal
	w.box(Vector3(wd, h, depth), Vector3(cx, h * 0.5, zc), wall)
	w.building_rects.append(Rect2(x0, minf(z_front, z_back), wd, depth))
	var occ: = OccluderInstance3D.new()
	var bo: = BoxOccluder3D.new()
	bo.size = Vector3(wd - 0.3, h - 0.2, depth - 0.3)
	occ.occluder = bo
	occ.position = Vector3(cx, h * 0.5, zc)
	w.geo_root.add_child(occ)
	# taş kaide, kat silmesi, saçak altı silmesi
	w.box(Vector3(wd + 0.06, 0.6, depth + 0.06), Vector3(cx, 0.3, zc), base, false)
	if floors > 1:
		w.box(Vector3(wd + 0.1, 0.16, 0.12), Vector3(cx, fh + 0.05, z_front + o * 0.06), white, false)
	w.box(Vector3(wd + 0.2, 0.2, depth + 0.2), Vector3(cx, h - 0.1, zc), white, false)
	# kiremit çatı
	var roof: = PrismMesh.new()
	roof.size = Vector3(depth + 0.9, 1.7, wd + 0.5)
	w._batch(roof, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(cx, h + 0.85, zc)), roofm)
	w.box(Vector3(0.55, 1.3, 0.55), Vector3(x0 + 1.2 + rng.randf() * (wd - 2.4), h + 1.3, zc - o * 1.2), Tex.color_mat(Color(0.62, 0.4, 0.32), 0.85), false)
	# kapı: ortada, kemerli saçak, iki basamak, iki saksı
	var dx: = cx
	w.box(Vector3(1.3, 2.35, 0.08), Vector3(dx, 1.18 + 0.3, z_front + o * 0.04), white, false)
	w.box(Vector3(1.05, 2.15, 0.06), Vector3(dx, 1.08 + 0.3, z_front + o * 0.08), wood, false)
	w.box(Vector3(0.05, 0.05, 0.06), Vector3(dx + 0.35, 1.3, z_front + o * 0.13), Tex.color_mat(Color(0.85, 0.7, 0.3), 0.3, 0.8), false)
	w.box(Vector3(1.8, 0.08, 0.9), Vector3(dx, 2.95, z_front + o * 0.45), roofm, false)
	for sx in [-0.8, 0.8]:
		w.box(Vector3(0.06, 0.4, 0.06), Vector3(dx + sx, 2.75, z_front + o * 0.82), wood, false)
	w.box(Vector3(1.8, 0.15, 0.6), Vector3(dx, 0.08, z_front + o * 0.3), base, false)
	w.box(Vector3(1.6, 0.15, 0.35), Vector3(dx, 0.23, z_front + o * 0.15), base, false)
	for sx in [-1.25, 1.25]:
		w.cylinder(0.22, 0.4, Vector3(dx + sx, 0.2, z_front + o * 0.3), Tex.color_mat(Color(0.72, 0.4, 0.26), 0.8), false, 0.26)
		w.sphere(0.26, Vector3(dx + sx, 0.55, z_front + o * 0.3), Tex.color_mat(Color(0.3, 0.52, 0.24), 0.9))
		w.sphere(0.09, Vector3(dx + sx + 0.1, 0.72, z_front + o * 0.2), Tex.color_mat([Color(0.95, 0.3, 0.4), Color(1.0, 0.8, 0.2), Color(0.95, 0.6, 0.8)][rng.randi() % 3], 0.8))
	# pencereler
	var win_x: Array = []
	for fl in floors:
		var y0: = 0.9 + fl * fh + (0.3 if fl == 0 else 0.0)
		win_x = [x0 + 1.45, x1 - 1.45] if fl == 0 else [x0 + 1.45, cx, x1 - 1.45]
		for k in win_x.size():
			var wx: float = win_x[k]
			var lit: bool = rng.randf() < 0.35
			w.box(Vector3(1.2, 1.45, 0.06), Vector3(wx, y0 + 0.72, z_front + o * 0.03), white, false)
			w.box(Vector3(1.0, 1.25, 0.04), Vector3(wx, y0 + 0.72, z_front + o * 0.06), warm if lit else glass, false)
			w.box(Vector3(0.05, 1.25, 0.05), Vector3(wx, y0 + 0.72, z_front + o * 0.09), white, false)
			w.box(Vector3(1.35, 0.08, 0.2), Vector3(wx, y0 - 0.02, z_front + o * 0.1), white, false)
			for sx in [-0.78, 0.78]:
				w.box(Vector3(0.36, 1.4, 0.05), Vector3(wx + sx, y0 + 0.72, z_front + o * 0.05), shutter, false)
			# üst katta ortadaki pencerenin önünde küçük balkon
			if fl == 1 and k == 1:
				w.box(Vector3(2.2, 0.12, 0.8), Vector3(wx, y0 - 0.1, z_front + o * 0.4), white, false)
				w.box(Vector3(2.2, 0.05, 0.05), Vector3(wx, y0 + 0.8, z_front + o * 0.78), Tex.color_mat(Color(0.12, 0.12, 0.12), 0.4, 0.6), false)
				for q in 9:
					w.box(Vector3(0.025, 0.85, 0.025), Vector3(wx - 1.05 + q * 0.2625, y0 + 0.38, z_front + o * 0.78), Tex.color_mat(Color(0.12, 0.12, 0.12), 0.4, 0.6), false)
				w.box(Vector3(1.6, 0.18, 0.2), Vector3(wx, y0 + 0.12, z_front + o * 0.68), Tex.color_mat(Color(0.72, 0.4, 0.26), 0.8), false)
				for q in 5:
					w.sphere(0.1, Vector3(wx - 0.6 + q * 0.3, y0 + 0.28, z_front + o * 0.68), Tex.color_mat([Color(0.95, 0.3, 0.4), Color(1.0, 0.82, 0.2), Color(0.98, 0.98, 0.95)][q % 3], 0.8))
	# yan duvarda yağmur borusu
	w.cylinder(0.045, h, Vector3(x1 - 0.1, h * 0.5, z_front + o * 0.08), Tex.color_mat(Color(0.6, 0.6, 0.58), 0.5, 0.3))
	if rng.randf() < 0.3:
		w.inst("sat_dish", Bldg.sat_dish(), Transform3D(Basis(Vector3.UP, 0.0 if facing > 0 else PI), Vector3(x1 - 0.9, h - 0.6, z_front + o * 0.25)), 160.0, false)
	# kapı numarası
	w.label(str(int(absf(cx * 1.7 + zc)) % 97 + 1), Vector3(dx + 0.95, 2.45, z_front + o * 0.05), 22, Color(0.15, 0.25, 0.5), 0.0 if facing > 0 else PI, 3)

static func gecekondu(w: WorldBuilder, rng: RandomNumberGenerator, x0: float, x1: float, z_front: float, depth: float, floors: int, facing: float, mat: Material, m_briket: Material, m_rust: Material) -> void :
	var h: = floors * 2.9
	var z_back: = z_front + depth * ( - facing)
	var zc: = (z_front + z_back) * 0.5
	var cx: = (x0 + x1) * 0.5
	var wd: = x1 - x0
	w.box(Vector3(wd, h, depth), Vector3(cx, h * 0.5, zc), mat)
	w.building_rects.append(Rect2(x0, minf(z_front, z_back), wd, depth))
	var occ: = OccluderInstance3D.new()
	var bo: = BoxOccluder3D.new()
	bo.size = Vector3(maxf(0.5, wd - 0.3), h - 0.2, maxf(0.5, depth - 0.3))
	occ.occluder = bo
	occ.position = Vector3(cx, h * 0.5, zc)
	w.geo_root.add_child(occ)
	w.box(Vector3(wd + 0.3, 0.25, depth + 0.3), Vector3(cx, h + 0.12, zc), w.m_concrete, false)

	var roll: = rng.randf()
	if roll < 0.5:
		var dark: = Tex.color_mat(Color(0.25, 0.2, 0.17), 0.6, 0.6)
		for k in 6:
			var px: = x0 + 0.4 + (wd - 0.8) * (float(k % 3) / 2.0)
			var pz: = zc + (depth * 0.4) * (-1.0 if k < 3 else 1.0)
			w.cylinder(0.025, 1.3, Vector3(px, h + 0.9, pz), dark)
	elif roll < 0.8:
		w.cylinder(0.55, 1.1, Vector3(cx + rng.randf_range( - wd * 0.25, wd * 0.25), h + 0.8, zc), Tex.color_mat(Color(0.08, 0.08, 0.08), 0.5))
	else:
		w.box(Vector3(wd * 0.5, 1.0, depth * 0.5), Vector3(cx, h + 0.75, zc), m_rust, false)

	var dx: = cx + rng.randf_range( - wd * 0.25, wd * 0.25)
	w.box(Vector3(1.0, 2.1, 0.1), Vector3(dx, 1.05, z_front + facing * 0.05), m_rust, false)
	w.box(Vector3(1.4, 0.18, 0.7), Vector3(dx, 0.09, z_front + facing * 0.35), w.m_concrete, false)
	# v0.43.0: kapı kasası ve üst saçak, köşede yağmur borusu, elektrik sayacı panosu, çatı kenarında saçak,
	# çatıda su deposu / çanak anten / AC — gecekondular çıplak kutu gibi duruyordu
	var dark_m: = Tex.color_mat(Color(0.2, 0.18, 0.16), 0.6, 0.4)
	for sx in [-0.56, 0.56]:
		w.box(Vector3(0.08, 2.2, 0.12), Vector3(dx + sx, 1.1, z_front + facing * 0.06), dark_m, false)
	w.box(Vector3(1.2, 0.08, 0.12), Vector3(dx, 2.18, z_front + facing * 0.06), dark_m, false)
	w.box(Vector3(1.6, 0.05, 0.7), Vector3(dx, 2.42, z_front + facing * 0.35), m_rust, false)
	for sx in [-0.7, 0.7]:
		w.box(Vector3(0.03, 0.3, 0.03), Vector3(dx + sx, 2.3, z_front + facing * 0.62), dark_m, false)
	var pipe_x: = x1 - 0.12 if dx < cx else x0 + 0.12
	w.cylinder(0.045, h + 0.1, Vector3(pipe_x, h * 0.5, z_front + facing * 0.08), Tex.color_mat(Color(0.55, 0.55, 0.53), 0.5, 0.3))
	w.box(Vector3(0.22, 0.12, 0.35), Vector3(pipe_x, 0.06, z_front + facing * 0.25), Tex.color_mat(Color(0.55, 0.55, 0.53), 0.5, 0.3), false)
	var mx: = dx + (0.95 if dx < cx else -0.95)
	if absf(mx - cx) < wd * 0.45:
		w.box(Vector3(0.32, 0.42, 0.14), Vector3(mx, 1.65, z_front + facing * 0.07), Tex.color_mat(Color(0.82, 0.82, 0.8), 0.5), false)
		w.box(Vector3(0.12, 0.1, 0.01), Vector3(mx, 1.7, z_front + facing * 0.145), Tex.color_mat(Color(0.15, 0.2, 0.22), 0.2), false)
		w.box(Vector3(0.02, 0.8, 0.02), Vector3(mx + 0.1, 2.25, z_front + facing * 0.05), dark_m, false)
	w.box(Vector3(wd + 0.3, 0.06, 0.25), Vector3(cx, h + 0.27, z_front + facing * 0.1), w.m_concrete, false)
	var extra: = rng.randf()
	if extra < 0.35:
		w.inst("water_tank", Bldg.water_tank(), Transform3D(Basis.IDENTITY, Vector3(x0 + 1.4, h + 0.25, zc)), 200.0, true)
	elif extra < 0.65:
		w.inst("sat_dish", Bldg.sat_dish(), Transform3D(Basis(Vector3.UP, 0.0 if facing > 0 else PI), Vector3(x1 - 1.0, h + 0.25, z_front - facing * 0.6)), 160.0, false)
	if rng.randf() < 0.3:
		var bas: = Basis(Vector3.UP, 0.0 if facing > 0 else PI)
		w.inst("ac_unit", Bldg.ac_unit(), Transform3D(bas, Vector3(x0 + 0.8, 2.0, z_front + facing * 0.02)), 110.0, false)

	if rng.randf() < 0.35:
		# v0.42.2: duvar kaldırım hattının tam üstündeydi (yayalar içine yürüyordu) — binaya yaklaştırıldı
		w.box(Vector3(wd * 0.45, 1.2, 0.25), Vector3(x0 + wd * 0.22, 0.6, z_front + facing * 0.95), m_briket)

	if rng.randf() < 0.4:
		var tag: String = TAGS[rng.randi() % TAGS.size()]
		var lx: = cx + (wd * 0.27 if dx < cx else - wd * 0.27)
		w.graffiti_piece(GraffitiAtlas.index_of(tag), Vector3(lx, 1.4, z_front + facing * 0.02), 0.0 if facing > 0 else PI, wd * 0.4)

	if rng.randf() < 0.3:
		var wire: = Tex.color_mat(Color(0.2, 0.2, 0.2))
		w.box(Vector3(wd * 0.7, 0.015, 0.015), Vector3(cx, 2.3, z_front + facing * 0.8), wire, false)
		for q in 4:
			w.box(Vector3(0.4, 0.5, 0.02), Vector3(x0 + wd * 0.2 + q * wd * 0.17, 2.0, z_front + facing * 0.8), Tex.color_mat(Color.from_hsv(rng.randf(), 0.55, 0.8), 0.95), false)

static func _kiraathane(w: WorldBuilder, rng: RandomNumberGenerator, front: Vector3, m_brick: Material, m_rust: Material) -> void :

	var x0: = front.x - 7.0
	var x1: = front.x + 7.0
	var zb: = front.z - 9.0
	var h: = 3.6
	w.box(Vector3(14, h, 0.3), Vector3(front.x, h * 0.5, zb), m_brick)
	w.box(Vector3(0.3, h, 9), Vector3(x0, h * 0.5, front.z - 4.5), m_brick)
	w.box(Vector3(0.3, h, 9), Vector3(x1, h * 0.5, front.z - 4.5), m_brick)
	w.box(Vector3(14.4, 0.25, 9.4), Vector3(front.x, h + 0.12, front.z - 4.5), w.m_concrete, false)
	w.box(Vector3(4.5, 0.9, 0.3), Vector3(x0 + 2.4, 0.45, front.z), m_brick)
	w.box(Vector3(4.5, 0.9, 0.3), Vector3(x1 - 2.4, 0.45, front.z), m_brick)
	w.box(Vector3(14, 0.9, 0.3), Vector3(front.x, h - 0.45, front.z), m_brick)
	w.box(Vector3(14, 0.05, 9), Vector3(front.x, 0.03, front.z - 4.5), w.m_wood, false)
	w.box(Vector3(10, 0.8, 0.12), Vector3(front.x, h + 0.65, front.z + 0.1), Tex.color_mat(Color(0.35, 0.08, 0.06), 0.5), false)
	w.label("YOKUŞBAŞI KIRAATHANESİ", Vector3(front.x, h + 0.65, front.z + 0.18), 56, Color(1, 0.92, 0.7), 0.0, 6)
	w.box(Vector3(14.5, 0.08, 2.4), Vector3(front.x, h - 0.2, front.z + 1.2), m_rust, false)
	var tbl: = Tex.color_mat(Color(0.9, 0.9, 0.88), 0.5)
	for k in 4:
		var tp: = Vector3(front.x - 5.0 + k * 3.3, 0, front.z + 2.2)
		w.cylinder(0.4, 0.04, tp + Vector3(0, 0.72, 0), tbl, false)
		w.cylinder(0.04, 0.72, tp + Vector3(0, 0.36, 0), w.m_metal, true)
		for s in [-0.7, 0.7]:
			# v0.42.2: tabureler havada asılı duran oturaklardı — ayak ve sırt eklendi
			_chair(w, tp + Vector3(s, 0, 0), -s, Tex.color_mat(Color(0.5, 0.3, 0.15), 0.8), w.m_metal)
	w.building_rects.append(Rect2(x0, zb, 14, 9))
	# v0.42.2: içerisi bomboştu (Necmi'nin mekânı) — ocak tezgâhı, masalar, arka oda; çeteler içeride doğabilsin
	w.walkin_rects.append(Rect2(x0, zb, 14, 9))
	_kiraathane_interior(w, rng, front, m_brick, h)
	var l: = OmniLight3D.new()
	l.position = front + Vector3(0, 2.8, -4.0)
	l.omni_range = 9.0
	l.light_energy = 1.2
	l.light_color = Color(1.0, 0.75, 0.45)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 50.0
	l.distance_fade_length = 10.0
	w.geo_root.add_child(l)

## Kahvehane sandalyesi: oturak, dört ayak, sırt. face: oturanın baktığı yön (+1 = +x)
static func _chair(w: WorldBuilder, p: Vector3, face: float, seat: Material, leg: Material, along_z: bool = false) -> void:
	w.box(Vector3(0.4, 0.04, 0.4), p + Vector3(0, 0.45, 0), seat, false)
	for lx in [-0.17, 0.17]:
		for lz in [-0.17, 0.17]:
			w.box(Vector3(0.03, 0.44, 0.03), p + Vector3(lx, 0.22, lz), leg, false)
	if along_z:
		w.box(Vector3(0.38, 0.42, 0.03), p + Vector3(0, 0.69, -face * 0.19), seat, false)
	else:
		w.box(Vector3(0.03, 0.42, 0.38), p + Vector3(-face * 0.19, 0.69, 0), seat, false)

## v0.42.2: Yokuşbaşı Kıraathanesi'nin içi — sağda çay ocağı, iki yanda okey/tavla masaları, ortada boş koridor
## (boss ve korumalar burada doğar), arkada bölmeli "özel oda": Necmi'nin masası, kasası, kanepesi.
static func _kiraathane_interior(w: WorldBuilder, rng: RandomNumberGenerator, front: Vector3, m_brick: Material, h: float) -> void:
	var cx: = front.x
	var x0: = cx - 6.85
	var x1: = cx + 6.85
	var zb: = front.z - 8.85          # arka duvarın iç yüzü
	var zp: = front.z - 5.7           # bölme duvarı
	var wood: = Tex.color_mat(Color(0.36, 0.22, 0.12), 0.55)
	var dark_wood: = Tex.color_mat(Color(0.2, 0.12, 0.07), 0.5)
	var green_felt: = Tex.color_mat(Color(0.1, 0.35, 0.2), 0.9)
	var cream: = Tex.color_mat(Color(0.93, 0.88, 0.76), 0.7)
	var glass_t: = Tex.color_mat(Color(0.75, 0.35, 0.15, 0.85), 0.1)
	var steel: = Tex.color_mat(Color(0.72, 0.73, 0.75), 0.3, 0.85)
	var plaster: = Tex.color_mat(Color(0.86, 0.8, 0.66), 0.85)
	# duvarların iç yüzü: alt lambri, üstte krem sıva
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.02, 1.1, 8.6), Vector3(cx + sx * 6.84, 0.55, front.z - 4.5), wood, false)
		w.box(Vector3(0.02, h - 1.1, 8.6), Vector3(cx + sx * 6.84, 1.1 + (h - 1.1) * 0.5, front.z - 4.5), plaster, false)
	w.box(Vector3(13.6, h, 0.02), Vector3(cx, h * 0.5, zb + 0.01), plaster, false)
	w.box(Vector3(13.6, 0.04, 8.8), Vector3(cx, h - 0.02, front.z - 4.5), Tex.color_mat(Color(0.75, 0.72, 0.66), 0.9), false)
	# bölme duvarı (kapı boşluğu ortada, 2 m)
	for seg in [[x0, cx - 1.0], [cx + 1.0, x1]]:
		var sw: float = seg[1] - seg[0]
		w.box(Vector3(sw, h, 0.2), Vector3((seg[0] + seg[1]) * 0.5, h * 0.5, zp), plaster)
		w.box(Vector3(sw, 1.1, 0.03), Vector3((seg[0] + seg[1]) * 0.5, 0.55, zp + 0.115), wood, false)
	w.box(Vector3(2.0, h - 2.3, 0.2), Vector3(cx, 2.3 + (h - 2.3) * 0.5, zp), plaster, false)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.08, 2.3, 0.26), Vector3(cx + sx * 1.0, 1.15, zp), dark_wood, false)
	w.box(Vector3(2.16, 0.1, 0.26), Vector3(cx, 2.33, zp), dark_wood, false)
	for k in 14:
		w.box(Vector3(0.012, 2.15, 0.012), Vector3(cx - 0.9 + k * 0.138, 1.17, zp + 0.06), Tex.color_mat(Color.from_hsv(0.05 + (k % 3) * 0.03, 0.6, 0.55), 0.4), false)
	w.label("ÖZEL", Vector3(cx, 2.55, zp + 0.12), 22, Color(0.95, 0.85, 0.6), 0.0, 2)
	# --- ana salon ---
	# çay ocağı tezgâhı (sağ duvar boyunca): gövde, tezgâh, semaver, demlikler, bardak rafı
	var ox: = x1 - 0.55
	w.box(Vector3(1.0, 1.0, 3.6), Vector3(ox, 0.5, front.z - 3.4), wood)
	w.box(Vector3(1.1, 0.05, 3.7), Vector3(ox, 1.025, front.z - 3.4), Tex.color_mat(Color(0.82, 0.8, 0.76), 0.35), false)
	w.cylinder(0.17, 0.5, Vector3(ox, 1.3, front.z - 4.6), steel)
	w.cylinder(0.1, 0.12, Vector3(ox, 1.61, front.z - 4.6), steel)
	w.cylinder(0.02, 0.18, Vector3(ox - 0.18, 1.2, front.z - 4.6), steel)
	for k in 3:
		var tp: = Vector3(ox + 0.1, 1.05, front.z - 3.8 + k * 0.45)
		w.cylinder(0.09, 0.16, tp + Vector3(0, 0.08, 0), steel)
		w.cylinder(0.065, 0.12, tp + Vector3(0, 0.22, 0), Tex.color_mat(Color(0.85, 0.85, 0.82), 0.3, 0.6))
	for r in 2:
		w.box(Vector3(0.3, 0.03, 3.0), Vector3(x1 - 0.17, 1.65 + r * 0.42, front.z - 3.4), dark_wood, false)
		for k in 16:
			w.cylinder(0.025, 0.08, Vector3(x1 - 0.17, 1.705 + r * 0.42, front.z - 4.75 + k * 0.18), glass_t)
	w.box(Vector3(0.03, 0.5, 1.4), Vector3(x1 - 0.03, 2.65, front.z - 3.4), Tex.color_mat(Color(0.12, 0.12, 0.12), 0.8), false)
	w.label("ÇAY 10\nOKEY 1 SAAT 40\nTAVLA 30", Vector3(x1 - 0.05, 2.65, front.z - 3.4), 12, Color(0.95, 0.95, 0.9), -PI * 0.5, 0)
	# masalar: iki yanda ikişer kare masa, dört sandalye; üstte okey ıstakası, tavla, çay bardakları
	var seat: = Tex.color_mat(Color(0.55, 0.33, 0.16), 0.75)
	for tp in [Vector3(cx - 4.8, 0, front.z - 4.1), Vector3(cx - 4.8, 0, front.z - 1.5), Vector3(cx + 3.6, 0, front.z - 4.1), Vector3(cx + 3.6, 0, front.z - 1.5)]:
		w.box(Vector3(0.9, 0.04, 0.9), tp + Vector3(0, 0.74, 0), green_felt, false)
		w.box(Vector3(0.94, 0.05, 0.94), tp + Vector3(0, 0.71, 0), dark_wood, false)
		for lx in [-0.4, 0.4]:
			for lz in [-0.4, 0.4]:
				w.box(Vector3(0.05, 0.7, 0.05), tp + Vector3(lx, 0.35, lz), dark_wood, false)
		ShopInteriors._collider_box(w, Vector3(0.94, 0.76, 0.94), tp + Vector3(0, 0.38, 0))
		_chair(w, tp + Vector3(-0.68, 0, 0), 1.0, seat, dark_wood)
		_chair(w, tp + Vector3(0.68, 0, 0), -1.0, seat, dark_wood)
		_chair(w, tp + Vector3(0, 0, -0.68), 1.0, seat, dark_wood, true)
		_chair(w, tp + Vector3(0, 0, 0.68), -1.0, seat, dark_wood, true)
		if rng.randf() < 0.55:
			for k in 4:
				var a: = k * PI * 0.5
				w.box(Vector3(0.34, 0.04, 0.05), tp + Vector3(cos(a) * 0.3, 0.78, sin(a) * 0.3), cream, false, a + PI * 0.5)
			w.box(Vector3(0.12, 0.03, 0.08), tp + Vector3(0.05, 0.775, -0.05), cream, false)
		else:
			w.box(Vector3(0.5, 0.03, 0.36), tp + Vector3(0, 0.775, 0), wood, false)
			w.box(Vector3(0.48, 0.005, 0.34), tp + Vector3(0, 0.793, 0), cream, false)
		for k in 2:
			w.cylinder(0.025, 0.08, tp + Vector3(-0.28 + k * 0.56, 0.8, 0.3), glass_t)
	# TV (bölme duvarında, salona dönük) ve duvar saati, futbol atkısı, çerçeveli manzara
	w.box(Vector3(1.3, 0.75, 0.06), Vector3(cx - 4.2, 2.45, zp + 0.14), Tex.color_mat(Color(0.03, 0.03, 0.04), 0.3), false)
	w.box(Vector3(1.22, 0.67, 0.01), Vector3(cx - 4.2, 2.45, zp + 0.175), Tex.emissive_mat(Color(0.2, 0.45, 0.25), 0.8), false)
	w.tv_spots.append({"c": Vector3(cx - 4.2, 2.45, zp + 0.18), "n": Vector3(0, 0, 1), "size": Vector2(1.22, 0.67), "ad": "Kahvehane televizyonu"})
	w.box(Vector3(0.34, 0.34, 0.03), Vector3(cx + 4.0, 2.6, zp + 0.115), cream, false)
	w.box(Vector3(0.012, 0.13, 0.01), Vector3(cx + 4.0, 2.64, zp + 0.135), dark_wood, false)
	w.box(Vector3(2.2, 0.22, 0.02), Vector3(cx - 6.82, 2.5, front.z - 3.0), Tex.color_mat(Color(0.75, 0.1, 0.12), 0.8), false, PI * 0.5)
	w.box(Vector3(0.02, 0.6, 0.9), Vector3(cx - 6.82, 2.0, front.z - 1.4), Tex.color_mat(Color(0.45, 0.3, 0.15), 0.5), false)
	w.box(Vector3(0.01, 0.5, 0.8), Vector3(cx - 6.81, 2.0, front.z - 1.4), Tex.color_mat(Color(0.45, 0.6, 0.7), 0.8), false)
	# soba ve borusu (sol ön köşe)
	w.cylinder(0.28, 0.75, Vector3(x0 + 0.5, 0.38, front.z - 0.6), Tex.color_mat(Color(0.15, 0.15, 0.16), 0.5, 0.5), true)
	w.cylinder(0.07, h - 0.8, Vector3(x0 + 0.5, 0.75 + (h - 0.8) * 0.5, front.z - 0.6), Tex.color_mat(Color(0.25, 0.25, 0.27), 0.4, 0.6))
	# tavan lambaları
	for lz in [front.z - 4.1, front.z - 1.5]:
		for lx in [cx - 4.8, cx + 3.6]:
			w.cylinder(0.006, 0.6, Vector3(lx, h - 0.3, lz), dark_wood)
			w.cylinder(0.16, 0.12, Vector3(lx, h - 0.66, lz), Tex.color_mat(Color(0.9, 0.85, 0.7), 0.6))
			w.sphere(0.05, Vector3(lx, h - 0.74, lz), Tex.emissive_mat(Color(1.0, 0.85, 0.6), 2.5))
	# --- arka oda: Necmi'nin masası, koltuğu, kasası, kanepe, halı ---
	w.box(Vector3(5.0, 0.01, 2.2), Vector3(cx, 0.06, zb + 1.5), Tex.color_mat(Color(0.5, 0.1, 0.1), 0.95), false)
	w.box(Vector3(1.8, 0.05, 0.8), Vector3(cx, 0.78, zb + 1.05), dark_wood, false)
	w.box(Vector3(1.7, 0.73, 0.7), Vector3(cx, 0.375, zb + 1.05), wood)
	w.box(Vector3(0.3, 0.02, 0.22), Vector3(cx + 0.4, 0.815, zb + 1.05), cream, false)
	w.box(Vector3(0.18, 0.05, 0.12), Vector3(cx - 0.5, 0.83, zb + 1.0), Tex.color_mat(Color(0.75, 0.62, 0.3), 0.3, 0.8), false)
	DeskSetup.chair(w, Vector3(cx, 0.0, zb + 0.42), 0.0, Color(0.12, 0.08, 0.06))
	w.box(Vector3(0.8, 1.1, 0.7), Vector3(x1 - 0.55, 0.55, zb + 0.5), Tex.color_mat(Color(0.25, 0.27, 0.3), 0.3, 0.8))
	w.box(Vector3(0.22, 0.22, 0.04), Vector3(x1 - 0.55, 0.7, zb + 0.87), Tex.color_mat(Color(0.75, 0.65, 0.3), 0.2, 0.9), false)
	w.box(Vector3(0.04, 0.3, 0.05), Vector3(x1 - 0.85, 0.55, zb + 0.87), Tex.color_mat(Color(0.75, 0.65, 0.3), 0.2, 0.9), false)
	w.box(Vector3(0.85, 0.42, 2.2), Vector3(x0 + 0.55, 0.21, zb + 1.5), Tex.color_mat(Color(0.3, 0.12, 0.08), 0.8))
	w.box(Vector3(0.2, 0.5, 2.2), Vector3(x0 + 0.22, 0.65, zb + 1.5), Tex.color_mat(Color(0.3, 0.12, 0.08), 0.8), false)
	w.box(Vector3(1.0, 0.7, 0.03), Vector3(cx, 2.1, zb + 0.03), Tex.color_mat(Color(0.5, 0.38, 0.18), 0.4, 0.4), false)
	w.box(Vector3(0.9, 0.6, 0.01), Vector3(cx, 2.1, zb + 0.05), Tex.color_mat(Color(0.35, 0.45, 0.35), 0.8), false)
	var bl: = OmniLight3D.new()
	bl.position = Vector3(cx, h - 0.5, zb + 1.5)
	bl.omni_range = 5.0
	bl.light_energy = 0.9
	bl.light_color = Color(1.0, 0.7, 0.4)
	bl.distance_fade_enabled = true
	bl.distance_fade_begin = 40.0
	bl.distance_fade_length = 10.0
	w.geo_root.add_child(bl)

static func _depo(w: WorldBuilder, front: Vector3, m_rust: Material, m_briket: Material) -> void :

	var h: = 4.2
	var zb: = front.z + 10.0
	w.box(Vector3(14, h, 10), Vector3(front.x, h * 0.5, (front.z + zb) * 0.5), m_rust)
	w.box(Vector3(14.6, 0.2, 10.6), Vector3(front.x, h + 0.1, (front.z + zb) * 0.5), m_rust, false)
	w.box(Vector3(4.0, 3.2, 0.12), Vector3(front.x, 1.6, front.z - 0.07), Tex.pbr("shutter", Vector3(2, 2, 2), Tex.shutter(), 1.0), false)
	w.label("DEPO", Vector3(front.x, 3.6, front.z - 0.1), 64, Color(0.95, 0.95, 0.9), PI, 6)
	w.box(Vector3(1.2, 0.9, 0.8), Vector3(front.x - 4.0, 0.45, front.z - 1.2), Tex.color_mat(Color(0.45, 0.32, 0.18), 0.85))
	w.box(Vector3(0.9, 0.8, 0.8), Vector3(front.x - 5.2, 0.4, front.z - 1.0), Tex.color_mat(Color(0.4, 0.28, 0.16), 0.85))
	w.building_rects.append(Rect2(front.x - 7.0, front.z, 14, 10))
	var occ: = OccluderInstance3D.new()
	var bo: = BoxOccluder3D.new()
	bo.size = Vector3(13.6, h - 0.2, 9.6)
	occ.occluder = bo
	occ.position = Vector3(front.x, h * 0.5, (front.z + zb) * 0.5)
	w.geo_root.add_child(occ)
