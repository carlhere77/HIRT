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
	var m_old: = Tex.pbr("asphalt", Vector3(8, 8, 8), Tex.asphalt(), 1.0).duplicate()
	m_old.albedo_color = Color(0.82, 0.8, 0.78)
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
			w.box(Vector3(55, 1.0, 50), c, m_dirt, false)

	for r in ROADS:
		var horizontal: bool = r.size.x > r.size.y
		var n: = int(ceil((r.size.x if horizontal else r.size.y) / 45.0))
		for i in n:
			var a: = float(i) / n
			var b: = float(i + 1) / n
			if horizontal:
				var x0: float = r.position.x + r.size.x * a
				var x1: float = r.position.x + r.size.x * b
				w.box(Vector3(x1 - x0, 0.04, r.size.y), Vector3((x0 + x1) * 0.5, 0.012, r.get_center().y), m_old, false)
			else:
				var z0: float = r.position.y + r.size.y * a
				var z1: float = r.position.y + r.size.y * b
				w.box(Vector3(r.size.x, 0.045, z1 - z0), Vector3(r.get_center().x, 0.014, (z0 + z1) * 0.5), m_old, false)

		for k in int(r.size.x * r.size.y / 60.0):
			var p: = Vector3(rng.randf_range(r.position.x + 0.5, r.end.x - 0.5), 0.046, rng.randf_range(r.position.y + 0.5, r.end.y - 0.5))
			w.box(Vector3(rng.randf_range(0.6, 1.8), 0.012, rng.randf_range(0.5, 1.4)), p, m_dirt if k % 3 == 0 else m_briket, false, rng.randf() * PI)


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
		w.box(Vector3(0.4, 0.2, 0.2), Vector3(HOLE_X + rng.randf_range(-1.2, 1.2), 0.1, WALL_Z + rng.randf_range(-1, 1)), m_briket, false, rng.randf() * PI)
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

	var gate: = Node3D.new()
	gate.name = "Bariyer"
	gate.position = Vector3(-4.6, 1.0, WALL_Z - 0.6)
	w.geo_root.add_child(gate)
	for k in 8:
		var mi: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(1.1, 0.12, 0.12)
		mi.mesh = bm
		mi.position = Vector3(0.55 + k * 1.1, 0, 0)
		mi.material_override = Tex.color_mat(Color(0.85, 0.1, 0.08) if k % 2 == 0 else Color(0.95, 0.95, 0.95), 0.5)
		gate.add_child(mi)
	var gbody: = StaticBody3D.new()
	gbody.collision_layer = 1
	var gcs: = CollisionShape3D.new()
	var gsh: = BoxShape3D.new()
	gsh.size = Vector3(8.8, 1.4, 0.3)
	gcs.shape = gsh
	gcs.position = Vector3(4.4, -0.3, 0)
	gbody.add_child(gcs)
	gate.add_child(gbody)
	w.gate_node = gate
	w.gate_body = gbody
	w.box(Vector3(0.3, 1.1, 0.3), Vector3(-4.6, 0.55, WALL_Z - 0.6), Tex.color_mat(Color(0.3, 0.3, 0.3), 0.6, 0.5))


	var green: = Tex.color_mat(Color(0.18, 0.32, 0.2), 0.6, 0.4)
	for k in 3:
		w.box(Vector3(1.9, 1.35, 1.2), Vector3(HOLE_X - 2.2 + k * 2.1, 0.68, WALL_Z - 1.4), green)
	w.label("YOKUŞBAŞI ↑", Vector3(5.5, 2.2, 104), 40, Color(1, 1, 1), PI * 0.5, 6)
	w.cylinder(0.05, 2.2, Vector3(5.5, 1.1, 104), wire, false)
	var planted: = 0
	while planted < 10:
		var tx: = rng.randf_range(-95, 95)
		if absf(tx) < 10.0 or absf(tx - HOLE_X) < 5.0:
			continue
		w.tree(Vector3(tx, 0, rng.randf_range(103, 110)), rng.randf_range(0.7, 1.0))
		planted += 1


	for bi in BLOCKS.size():
		var r: Rect2 = BLOCKS[bi]
		var inner: = r.grow(-2.5)
		var lp: = r.grow(-1.0)
		w.sidewalk_loops.append(PackedVector3Array([
			Vector3(lp.position.x, 0, lp.position.y), Vector3(lp.end.x, 0, lp.position.y), 
			Vector3(lp.end.x, 0, lp.end.y), Vector3(lp.position.x, 0, lp.end.y)]))
		for edge in [[inner.position.y, -1.0], [inner.end.y, 1.0]]:
			var zf: float = edge[0]
			var facing: float = edge[1]
			var x: float = inner.position.x
			while x < inner.end.x - 4.0:
				var wd: = rng.randf_range(6.0, 9.5)
				var xe: = minf(x + wd, inner.end.x)
				var skip: = false

				if bi == 0 and facing < 0.0 and xe > HOLE_X - 4.0 and x < HOLE_X + 4.0:
					skip = true
				if bi == 3 and facing > 0.0 and xe > 10.0 and x < 26.0:
					skip = true
				if bi == 2 and facing < 0.0 and xe > -44.0 and x < -26.0:
					skip = true
				if not skip:
					var floors: = 1 if rng.randf() < 0.45 else 2
					gecekondu(w, rng, x, xe, zf, rng.randf_range(7.0, 9.0), floors, facing, gk[rng.randi() % gk.size()], m_briket, m_rust)
				x = xe + rng.randf_range(0.4, 2.2)

	_kiraathane(w, rng, Vector3(18, 0, 197.5), m_brick, m_rust)

	_depo(w, Vector3(-35, 0, 167.5), m_rust, m_briket)

	var fire_mat: = Tex.emissive_mat(Color(1.0, 0.5, 0.15), 3.0)
	for fp in [Vector3(-6.5, 0, 158.5), Vector3(7.0, 0, 203.5), Vector3(-30, 0, 203.5), Vector3(3.5, 0, 119)]:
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
	var pole: = Tex.color_mat(Color(0.3, 0.28, 0.25), 0.6, 0.4)
	for lz in [135.0, 180.0, 222.0]:
		w.cylinder(0.08, 5.0, Vector3(4.8, 2.5, lz), pole, true)
		w.box(Vector3(0.35, 0.1, 0.25), Vector3(4.2, 4.95, lz), w.bulb_mat, false)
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
	w.points["hole_out"] = Vector3(HOLE_X, 0, 111.6)
	w.points["hole_in"] = Vector3(HOLE_X, 0, 117.0)
	w.points["kiraathane"] = Vector3(18, 0, 199.5)
	w.points["depo"] = Vector3(-35, 0, 165.8)
	w.shop_labels["Yokuşbaşı"] = Vector3(0, 0, 160)
	w.shop_labels["Kıraathane"] = Vector3(18, 0, 195)
	w.shop_labels["Depo"] = Vector3(-35, 0, 172)
	for r in ROADS:
		w.roads.append(r)

	w.ped_chains.append([Vector3(5.2, 0, 98.8), Vector3(5.0, 0, 106.0), Vector3(5.0, 0, 111.6), Vector3(5.0, 0, 117.2)])
	w.ped_chains.append([Vector3(5.0, 0, 106.0), Vector3(-20.0, 0, 106.0), Vector3(HOLE_X, 0, 106.0), Vector3(HOLE_X, 0, 111.6), Vector3(HOLE_X, 0, 117.5)])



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

	if rng.randf() < 0.35:
		w.box(Vector3(wd * 0.45, 1.2, 0.25), Vector3(x0 + wd * 0.22, 0.6, z_front + facing * 1.6), m_briket)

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
			w.box(Vector3(0.38, 0.05, 0.38), tp + Vector3(s, 0.45, 0), Tex.color_mat(Color(0.5, 0.3, 0.15), 0.8), false)
	w.building_rects.append(Rect2(x0, zb, 14, 9))
	var l: = OmniLight3D.new()
	l.position = front + Vector3(0, 2.8, -4.0)
	l.omni_range = 9.0
	l.light_energy = 1.2
	l.light_color = Color(1.0, 0.75, 0.45)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 50.0
	l.distance_fade_length = 10.0
	w.geo_root.add_child(l)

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
