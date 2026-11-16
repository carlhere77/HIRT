extends RefCounted
class_name SchoolBuilder
## v0.60.0: Çınaraltı İlkokulu — Batı Tepesi'nin doğu ucunda, Ev Sokağı'nın z=-50 yolunun bittiği yerde.
## Mahalle duvarında okul kapısı açıldı; yol doğruca okul bahçesine çıkar.
## Bahçe (bayrak direği, basket potası, seksek, banklar, çınar), iki katlı bina:
## zemin katta sınıf (sıralar, yazı tahtası, öğretmen masası), koridor ve öğretmenler odası.
## Okul hayatı (öğrenciler, öğretmenler, ders saatleri) scripts/systems/school.gd'de.

const X0: = -147.0
const X1: = -103.0
const Z0: = -88.0
const Z1: = -26.0
const GATE_Z: = -50.0
## bina: ön cephe doğuda (x = BX1)
const BX0: = -145.0
const BX1: = -127.0
const BZ0: = -78.0
const BZ1: = -34.0
const FLOOR_H: = 3.4
const WT: = 0.3
## sınıf A (güney), koridor, öğretmenler odası (kuzey)
const CA_Z1: = -58.3
const CB_Z0: = -53.7
const DOOR_X: = -130.2   # iç kapıların ortası
const DESK_X: = [-140.5, -136.0, -131.5]
const DESK_Z: = [-71.0, -68.4, -65.8, -63.2]
const AISLE_X: = [-142.7, -138.25, -133.75, -129.3]

static var _m: Dictionary = {}

static func _mat(key: String) -> Material:
	if _m.has(key):
		return _m[key]
	var m: Material
	match key:
		"plaster": m = Tex.color_mat(Color(0.93, 0.85, 0.66), 0.92)
		"facade_lo":
			m = Tex.pbr("plaster1", Vector3(3.0, 3.0, 3.0), null, 0.95).duplicate()
			(m as StandardMaterial3D).albedo_color = Color(1.0, 0.9, 0.84)
		"facade_up":
			m = Tex.pbr("plaster0", Vector3(3.0, 3.0, 3.0), null, 0.95).duplicate()
			(m as StandardMaterial3D).albedo_color = Color(1.0, 0.95, 0.8)
		"stone":
			m = Tex.pbr("concrete", Vector3(1.5, 1.5, 1.5), null, 1.0).duplicate()
			(m as StandardMaterial3D).albedo_color = Color(0.82, 0.8, 0.76)
		"quoin": m = Tex.color_mat(Color(0.88, 0.85, 0.78), 0.85)
		"pilaster": m = Tex.color_mat(Color(0.96, 0.93, 0.85), 0.85)
		"sill": m = Tex.color_mat(Color(0.78, 0.76, 0.72), 0.6)
		"frame_w": m = Tex.color_mat(Color(0.97, 0.97, 0.96), 0.4)
		"skirting": m = Tex.color_mat(Color(0.35, 0.24, 0.15), 0.5)
		"ceiling": m = Tex.emissive_mat(Color(0.97, 0.97, 0.95), 0.55)
		"lamp_frame": m = Tex.color_mat(Color(0.85, 0.86, 0.88), 0.4, 0.5)
		"curtain": m = Tex.color_mat(Color(0.86, 0.72, 0.42), 0.95)
		"room_dark": m = Tex.color_mat(Color(0.24, 0.22, 0.2), 1.0)
		"gutter": m = Tex.color_mat(Color(0.45, 0.47, 0.5), 0.5, 0.5)
		"band": m = Tex.color_mat(Color(0.78, 0.36, 0.22), 0.85)
		"base": m = Tex.color_mat(Color(0.55, 0.52, 0.48), 0.95)
		"inner_low": m = Tex.color_mat(Color(0.5, 0.7, 0.6), 0.35)
		"inner_up":
			m = Tex.pbr("plaster4", Vector3(2.5, 2.5, 2.5), null, 0.95).duplicate()
			(m as StandardMaterial3D).albedo_color = Color(1.0, 0.99, 0.95)
		"floor": m = Tex.pbr("parquet", Vector3(1.6, 1.6, 1.6), null, 0.8)
		"tiles": m = Tex.pbr("tiles", Vector3(1.2, 1.2, 1.2), null, 0.5)
		"yard": m = Tex.pbr("pavement", Vector3(2.5, 2.5, 2.5), null, 1.0)
		"court": m = Tex.color_mat(Color(0.32, 0.44, 0.62), 0.9)
		"white": m = Tex.color_mat(Color(0.95, 0.95, 0.92), 0.7)
		"wood": m = Tex.color_mat(Color(0.62, 0.42, 0.24), 0.6)
		"desk_top": m = Tex.color_mat(Color(0.82, 0.68, 0.46), 0.5)
		"metal": m = Tex.color_mat(Color(0.2, 0.32, 0.48), 0.5, 0.4)
		"iron": m = Tex.color_mat(Color(0.12, 0.14, 0.16), 0.45, 0.7)
		"board": m = Tex.color_mat(Color(0.1, 0.24, 0.16), 0.9)
		"frame": m = Tex.color_mat(Color(0.45, 0.3, 0.16), 0.6)
		"glass":
			var g: = StandardMaterial3D.new()
			g.albedo_color = Color(0.62, 0.78, 0.86, 0.32)
			g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			g.roughness = 0.08
			g.metallic = 0.2
			m = g
		"glass_dark": m = Tex.color_mat(Color(0.2, 0.28, 0.34), 0.15, 0.3)
		"roof": m = Tex.pbr("rooftile", Vector3(2, 2, 2), null, 0.9)
		"brick": m = Tex.pbr("brick", Vector3(2.2, 2.2, 2.2), null, 1.0)
		"stonewall":
			m = Tex.pbr("briket", Vector3(1.4, 1.4, 1.4), null, 1.0).duplicate()
			(m as StandardMaterial3D).albedo_color = Color(0.86, 0.82, 0.74)
		"red": m = Tex.color_mat(Color(0.82, 0.16, 0.14), 0.7)
		"yellow": m = Tex.color_mat(Color(0.98, 0.8, 0.18), 0.7)
		"green": m = Tex.color_mat(Color(0.25, 0.6, 0.3), 0.8)
		"paper": m = Tex.color_mat(Color(0.98, 0.97, 0.92), 0.9)
		"cork": m = Tex.color_mat(Color(0.7, 0.52, 0.32), 1.0)
		_: m = Tex.color_mat(Color(1, 0, 1))
	_m[key] = m
	return m

static func build(w) -> void:
	_yard(w)
	_fence(w)
	_building(w)
	_classroom(w)
	_teachers_room(w)
	_yard_props(w)
	_wall_gate(w)
	w.interiors.append(Rect2(BX0, BZ0, BX1 - BX0, BZ1 - BZ0))
	var seats: Array = []
	for i in 12:
		var col: = (i / 2) % 3
		var row: = i / 6
		var side: = -1.0 if i % 2 == 0 else 1.0
		var sx: float = DESK_X[col] + side * 0.34
		var aisle: float = AISLE_X[col] if side < 0.0 else AISLE_X[col + 1]
		seats.append({"pos": Vector3(sx, 0.08, DESK_Z[row] + 0.62), "aisle": aisle})
	var meta: = {
		"rect": Rect2(X0, Z0, X1 - X0, Z1 - Z0),
		"bld": Rect2(BX0, BZ0, BX1 - BX0, BZ1 - BZ0),
		"wall_gap": Vector3(-100.8, 0.1, GATE_Z),
		"gate": Vector3(X1 - 1.2, 0.07, GATE_Z),
		"door_out": Vector3(BX1 + 1.4, 0.07, -56.0),
		"door_in": Vector3(BX1 - 1.4, 0.08, -56.0),
		"hall": Vector3(DOOR_X, 0.08, -56.0),
		"class_door": Vector3(DOOR_X, 0.08, CA_Z1 - 0.9),
		"room_door": Vector3(DOOR_X, 0.08, CB_Z0 + 0.9),
		"front_z": CA_Z1 - 2.2,
		"seats": seats,
		"teach": Vector3(-136.0, 0.08, BZ0 + 1.9),
		"room_seats": [Vector3(-138.0, 0.08, -46.0), Vector3(-135.0, 0.08, -46.0)],
		"yard": Rect2(-123.0, -84.0, 17.0, 54.0),
		"ring": [Vector3(-116.0, 0.07, -40.0), Vector3(-114.0, 0.07, -64.0)],
		"court": Vector3(-112.0, 0.07, -78.0),
		"duty": Vector3(-121.0, 0.07, -52.0),
	}
	meta["board"] = _board_label
	meta["banner"] = _banner
	w.set_meta("school", meta)
	w.points["okul"] = Vector3(X1 + 1.5, 0, GATE_Z)

static var _board_label: Label3D
static var _banner: Node3D

# ------------------------------------------------------------------ bahçe zemini
static func _yard(w) -> void:
	w.box(Vector3(X1 - X0, 0.05, Z1 - Z0), Vector3((X0 + X1) * 0.5, 0.035, (Z0 + Z1) * 0.5), _mat("yard"), false)
	# okul kapısından duvar kapısına yürüyüş yolu
	w.box(Vector3(3.0, 0.05, 8.0), Vector3(-101.9, 0.035, GATE_Z), _mat("yard"), false)
	# basket sahası
	var cc: = Vector3(-112.0, 0, -78.0)
	w.box(Vector3(14.0, 0.02, 15.0), cc + Vector3(0, 0.07, 0), _mat("court"), false)
	for e in [[Vector3(14.0, 0.01, 0.1), Vector3(0, 0, -7.45)], [Vector3(14.0, 0.01, 0.1), Vector3(0, 0, 7.45)], [Vector3(0.1, 0.01, 15.0), Vector3(-6.95, 0, 0)], [Vector3(0.1, 0.01, 15.0), Vector3(6.95, 0, 0)], [Vector3(14.0, 0.01, 0.1), Vector3(0, 0, 0)]]:
		w.box(e[0], cc + e[1] + Vector3(0, 0.085, 0), _mat("white"), false)
	w.cylinder(1.8, 0.012, cc + Vector3(0, 0.086, 0), _mat("white"), false)
	w.cylinder(1.68, 0.014, cc + Vector3(0, 0.087, 0), _mat("court"), false)
	# seksek
	var hp: = Vector3(-118.0, 0.075, -36.0)
	var cells: = [[0, 0], [0, 1], [-0.5, 2], [0.5, 2], [0, 3], [-0.5, 4], [0.5, 4], [0, 5]]
	var cols: = [Color(0.95, 0.4, 0.4), Color(0.98, 0.8, 0.2), Color(0.3, 0.7, 0.95), Color(0.4, 0.85, 0.45)]
	for k in cells.size():
		var c: Array = cells[k]
		w.box(Vector3(0.95, 0.008, 0.95), hp + Vector3(float(c[0]) * 1.0, 0.0, -float(c[1]) * 1.0), Tex.color_mat(cols[k % 4], 0.9), false)
	w.label("1  2  3  4  5  6  7  8", hp + Vector3(0, 0.02, -2.5), 18, Color(1, 1, 1), 0.0, 2).rotation.x = -PI * 0.5

# ------------------------------------------------------------------ çit: alçak duvar + demir parmaklık
static func _fence(w) -> void:
	var segs: Array = [
		[Vector3(X0, 0, Z0), Vector3(X1, 0, Z0)],
		[Vector3(X0, 0, Z1), Vector3(X1, 0, Z1)],
		[Vector3(X0, 0, Z0), Vector3(X0, 0, Z1)],
		[Vector3(X1, 0, Z0), Vector3(X1, 0, GATE_Z - 3.5)],
		[Vector3(X1, 0, GATE_Z + 3.5), Vector3(X1, 0, Z1)],
	]
	for s in segs:
		var a: Vector3 = s[0]
		var b: Vector3 = s[1]
		var along_x: bool = absf(b.x - a.x) > absf(b.z - a.z)
		var L: = a.distance_to(b)
		var c: = (a + b) * 0.5
		var sz: = Vector3(L, 0.7, 0.32) if along_x else Vector3(0.32, 0.7, L)
		w.box(sz, c + Vector3(0, 0.35, 0), _mat("stonewall"), false)
		var cap: = Vector3(L, 0.08, 0.4) if along_x else Vector3(0.4, 0.08, L)
		w.box(cap, c + Vector3(0, 0.74, 0), _mat("white"), false)
		# görünmez çarpışma (2 m)
		var cs: = CollisionShape3D.new()
		var sh: = BoxShape3D.new()
		sh.size = Vector3(L, 2.2, 0.4) if along_x else Vector3(0.4, 2.2, L)
		cs.shape = sh
		cs.position = c + Vector3(0, 1.1, 0)
		w._static_body.add_child(cs)
		for yy in [1.25, 1.95]:
			w.box(Vector3(L, 0.05, 0.05) if along_x else Vector3(0.05, 0.05, L), c + Vector3(0, yy, 0), _mat("iron"), false)
		var n: = int(L / 0.32)
		for k in n + 1:
			var p: = a.lerp(b, float(k) / float(maxi(1, n)))
			w.box(Vector3(0.035, 1.35, 0.035), p + Vector3(0, 1.45, 0), _mat("iron"), false)
		var m: = int(L / 4.0)
		for k in m + 1:
			var p2: = a.lerp(b, float(k) / float(maxi(1, m)))
			w.box(Vector3(0.45, 2.3, 0.45), p2 + Vector3(0, 1.15, 0), _mat("brick"), false)
	# kapı: iki kanat açık (içe dönük), üstte kemer ve tabela
	for s2: float in [-1.0, 1.0]:
		var pz: float = GATE_Z + s2 * 3.5
		w.box(Vector3(0.7, 3.0, 0.7), Vector3(X1, 1.5, pz), _mat("brick"), true)
		w.box(Vector3(0.85, 0.12, 0.85), Vector3(X1, 3.06, pz), _mat("white"), false)
		# açık kanat (duvara yaslı)
		var leaf: = Vector3(X1 - 1.6, 0, pz - s2 * 0.25)
		w.box(Vector3(3.2, 0.05, 0.05), leaf + Vector3(0, 0.25, 0), _mat("iron"), false)
		w.box(Vector3(3.2, 0.05, 0.05), leaf + Vector3(0, 1.85, 0), _mat("iron"), false)
		for k in 11:
			w.box(Vector3(0.03, 1.6, 0.03), leaf + Vector3(-1.55 + k * 0.31, 1.05, 0), _mat("iron"), false)
	w.box(Vector3(0.3, 0.5, 7.7), Vector3(X1, 3.4, GATE_Z), Tex.color_mat(Color(0.12, 0.3, 0.55), 0.6), false)
	w.label("ÇINARALTI İLKOKULU", Vector3(X1 + 0.17, 3.4, GATE_Z), 46, Color(1, 1, 1), PI * 0.5, 6)
	w.label("ÇINARALTI İLKOKULU", Vector3(X1 - 0.17, 3.4, GATE_Z), 46, Color(1, 1, 1), -PI * 0.5, 6)
	# teşekkür pankartı (kırtasiye yardımından sonra görünür, bkz. school.gd)
	var ban: = Node3D.new()
	ban.name = "OkulPankart"
	ban.position = Vector3(X1 + 0.3, 0, GATE_Z - 6.4)
	w.geo_root.add_child(ban)
	var cloth: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(0.04, 0.9, 4.2)
	cloth.mesh = bm
	cloth.material_override = _mat("paper")
	cloth.position = Vector3(0, 1.45, 0)
	ban.add_child(cloth)
	var bl: = Label3D.new()
	bl.text = "TEŞEKKÜRLER!\nKırtasiye yardımı için\nmahallemizin delikanlısına"
	bl.font_size = 30
	bl.outline_size = 0
	bl.modulate = Color(0.75, 0.12, 0.12)
	bl.position = Vector3(0.03, 1.45, 0)
	bl.rotation.y = PI * 0.5
	ban.add_child(bl)
	ban.visible = false
	_banner = ban

# ------------------------------------------------------------------ duvar: pencere/kapı boşluklu
## eksen boyunca (x ya da z) duvar; açıklıklar: [orta, genişlik, alt, üst] (alt/üst y0'a göre)
## t: kalınlık; collide=false ise yalnız görüntü (iç kaplama, boya bandı için)
static func _wall(w, along_x: bool, fixed: float, a: float, b: float, y0: float, h: float, holes: Array, mat_out: Material, glass: bool = true, t: float = WT, collide: bool = true) -> void:
	holes = holes.duplicate()
	holes.sort_custom(func(p, q): return float(p[0]) < float(q[0]))
	var cur: = a
	var spans: Array = []
	for hd in holes:
		var h0: float = maxf(a, float(hd[0]) - float(hd[1]) * 0.5)
		var h1: float = minf(b, float(hd[0]) + float(hd[1]) * 0.5)
		if h1 <= a or h0 >= b:
			continue
		if h0 > cur:
			spans.append([cur, h0, y0, y0 + h])
		var lo: float = clampf(float(hd[2]), 0.0, h)
		var hi: float = clampf(float(hd[3]), 0.0, h)
		if lo > 0.001:
			spans.append([h0, h1, y0, y0 + lo])
		if hi < h - 0.001:
			spans.append([h0, h1, y0 + hi, y0 + h])
		if glass and lo > 0.05:
			var gc: = (h0 + h1) * 0.5
			var gp: = Vector3(fixed, y0 + (lo + hi) * 0.5, gc) if not along_x else Vector3(gc, y0 + (lo + hi) * 0.5, fixed)
			var gs: = Vector3(0.03, hi - lo, h1 - h0) if not along_x else Vector3(h1 - h0, hi - lo, 0.03)
			w.box(gs, gp, _mat("glass"), true)
			# kasa: orta dikme, vasistas kaydı ve dört kenar
			var fw: = 0.07
			for fr in [[gc, y0 + (lo + hi) * 0.5, fw, hi - lo], [gc, y0 + lo + (hi - lo) * 0.72, h1 - h0, fw],
					[h0 + fw * 0.5, y0 + (lo + hi) * 0.5, fw, hi - lo], [h1 - fw * 0.5, y0 + (lo + hi) * 0.5, fw, hi - lo],
					[gc, y0 + hi - fw * 0.5, h1 - h0, fw], [gc, y0 + lo + fw * 0.5, h1 - h0, fw]]:
				var fp: = Vector3(fixed, float(fr[1]), float(fr[0])) if not along_x else Vector3(float(fr[0]), float(fr[1]), fixed)
				var fsz: = Vector3(0.09, float(fr[3]), float(fr[2])) if not along_x else Vector3(float(fr[2]), float(fr[3]), 0.09)
				w.box(fsz, fp, _mat("frame_w"), false)
			# pencere içi yüzler (söve): beyaz kaplama, dış sıva iç mekâna taşmasın
			for side in [h0 + 0.01, h1 - 0.01]:
				var rp: = Vector3(fixed, y0 + (lo + hi) * 0.5, side) if not along_x else Vector3(side, y0 + (lo + hi) * 0.5, fixed)
				var rs: = Vector3(t + 0.01, hi - lo, 0.02) if not along_x else Vector3(0.02, hi - lo, t + 0.01)
				w.box(rs, rp, _mat("white"), false)
			for yy in [y0 + lo + 0.01, y0 + hi - 0.01]:
				var rp2: = Vector3(fixed, yy, (h0 + h1) * 0.5) if not along_x else Vector3((h0 + h1) * 0.5, yy, fixed)
				var rs2: = Vector3(t + 0.01, 0.02, h1 - h0) if not along_x else Vector3(h1 - h0, 0.02, t + 0.01)
				w.box(rs2, rp2, _mat("white"), false)
		cur = h1
	if cur < b:
		spans.append([cur, b, y0, y0 + h])
	for sp in spans:
		var s0: float = sp[0]
		var s1: float = sp[1]
		var yy0: float = sp[2]
		var yy1: float = sp[3]
		if s1 - s0 < 0.01 or yy1 - yy0 < 0.01:
			continue
		var cen: = (s0 + s1) * 0.5
		var sz: = Vector3(t, yy1 - yy0, s1 - s0) if not along_x else Vector3(s1 - s0, yy1 - yy0, t)
		var pos: = Vector3(fixed, (yy0 + yy1) * 0.5, cen) if not along_x else Vector3(cen, (yy0 + yy1) * 0.5, fixed)
		w.box(sz, pos, mat_out, collide)

## dış pencere süsü: söve, lento ve denizlik (dış yüzde, out = dışa doğru işaret)
static func _trim(w, along_x: bool, face: float, out: float, c: float, wd: float, ylo: float, yhi: float) -> void:
	var m: = _mat("white")
	var pr: = 0.06
	var fz: = face + out * pr * 0.5
	for side in [c - wd * 0.5 - 0.07, c + wd * 0.5 + 0.07]:
		w.box(Vector3(pr, yhi - ylo, 0.14) if not along_x else Vector3(0.14, yhi - ylo, pr), Vector3(fz, (ylo + yhi) * 0.5, side) if not along_x else Vector3(side, (ylo + yhi) * 0.5, fz), m, false)
	# lento (biraz taşkın) ve denizlik
	var lz: = face + out * 0.05
	w.box(Vector3(0.1, 0.2, wd + 0.42) if not along_x else Vector3(wd + 0.42, 0.2, 0.1), Vector3(lz, yhi + 0.1, c) if not along_x else Vector3(c, yhi + 0.1, lz), m, false)
	var sz: = face + out * 0.08
	w.box(Vector3(0.16, 0.07, wd + 0.34) if not along_x else Vector3(wd + 0.34, 0.07, 0.16), Vector3(sz, ylo - 0.035, c) if not along_x else Vector3(c, ylo - 0.035, sz), _mat("sill"), false)

## iç kaplama + yağlı boya bandı + süpürgelik (iç yüze, inn = içe doğru işaret)
static func _lining(w, along_x: bool, face: float, inn: float, a: float, b: float, holes: Array, h: float = FLOOR_H) -> void:
	_wall(w, along_x, face + inn * 0.006, a, b, 0.0, h - 0.02, holes, _mat("inner_up"), false, 0.012, false)
	var bh: Array = []
	for hd in holes:
		bh.append([hd[0], hd[1], float(hd[2]) - 0.1, float(hd[3]) - 0.1])
	_wall(w, along_x, face + inn * 0.017, a, b, 0.1, 1.0, bh, _mat("inner_low"), false, 0.01, false)
	var sk: Array = []
	for hd in holes:
		sk.append([hd[0], hd[1], float(hd[2]), float(hd[3])])
	_wall(w, along_x, face + inn * 0.025, a, b, 0.08, 0.12, sk, _mat("skirting"), false, 0.02, false)
	# bant üstü ince çıta
	_wall(w, along_x, face + inn * 0.024, a, b, 1.1, 0.04, bh.map(func(x): return [x[0], x[1], float(x[2]) - 1.0, float(x[3]) - 1.0]), _mat("white"), false, 0.02, false)

# ------------------------------------------------------------------ bina
const GF_FRONT: = [-75.0, -71.5, -68.0, -64.5, -61.0, -51.0, -47.5, -44.0, -40.5, -37.0]
const GF_BACK: = [-74.0, -69.0, -64.0, -50.0, -45.0, -40.0]
const GF_NORTH: = [-138.0, -132.0]
const UF_FRONT: = [-75.0, -71.5, -68.0, -64.5, -61.0, -56.0, -51.0, -47.5, -44.0, -40.5, -37.0]
const UF_BACK: = [-74.0, -69.0, -64.0, -56.0, -50.0, -45.0, -40.0]
const UF_SIDE: = [-140.0, -136.0, -132.0]
const WIN_W: = 2.0
const WIN_LO: = 0.95
const WIN_HI: = 2.6

static func _building(w) -> void:
	var cx: = (BX0 + BX1) * 0.5
	var cz: = (BZ0 + BZ1) * 0.5
	var D: = BX1 - BX0
	var L: = BZ1 - BZ0
	# zemin döşemesi: koridor karo, sınıf ve öğretmenler odası parke
	w.box(Vector3(D, 0.1, L), Vector3(cx, 0.03, cz), _mat("tiles"), false)
	w.box(Vector3(D - 2 * WT, 0.02, CA_Z1 - BZ0 - WT - 0.15), Vector3(cx, 0.085, (BZ0 + WT + CA_Z1 - 0.15) * 0.5), _mat("floor"), false)
	w.box(Vector3(D - 2 * WT, 0.02, BZ1 - WT - CB_Z0 - 0.15), Vector3(cx, 0.085, (CB_Z0 + 0.15 + BZ1 - WT) * 0.5), _mat("floor"), false)
	# giriş: basamaklar, sütunlu saçak, çift kanatlı cam kapı
	w.box(Vector3(1.6, 0.08, 4.4), Vector3(BX1 + 0.8, 0.04, -56.0), _mat("stone"), false)
	w.box(Vector3(0.9, 0.08, 4.0), Vector3(BX1 + 0.45, 0.12, -56.0), _mat("stone"), false)
	w.box(Vector3(2.4, 0.22, 5.0), Vector3(BX1 + 1.2, 3.05, -56.0), _mat("white"), false)
	w.box(Vector3(2.5, 0.06, 5.1), Vector3(BX1 + 1.2, 3.19, -56.0), _mat("sill"), false)
	for sg in [-1.0, 1.0]:
		w.cylinder(0.14, 2.95, Vector3(BX1 + 2.1, 1.55, -56.0 + sg * 2.2), _mat("white"), true)
		w.box(Vector3(0.36, 0.12, 0.36), Vector3(BX1 + 2.1, 0.1, -56.0 + sg * 2.2), _mat("stone"), false)
		w.box(Vector3(0.36, 0.1, 0.36), Vector3(BX1 + 2.1, 2.98, -56.0 + sg * 2.2), _mat("white"), false)
	for sg2 in [-1.0, 1.0]:
		# açık kapı kanatları (içe dönük, duvara yaslı)
		var lp: = Vector3(BX1 - WT - 0.5, 0, -56.0 + sg2 * 1.02)
		w.box(Vector3(0.95, 2.25, 0.05), lp + Vector3(0, 1.2, 0), _mat("frame_w"), false)
		w.box(Vector3(0.75, 1.6, 0.03), lp + Vector3(0, 1.35, 0), _mat("glass"), false)
	# ---- zemin kat dış duvarları (pencereli, yapısal)
	var gf_front: Array = [[-56.0, 2.1, 0.0, 2.4]]
	for zc in GF_FRONT:
		gf_front.append([zc, WIN_W, WIN_LO, WIN_HI])
	var gf_back: Array = []
	for zc2 in GF_BACK:
		gf_back.append([zc2, WIN_W, WIN_LO, WIN_HI])
	var gf_north: Array = []
	for xc in GF_NORTH:
		gf_north.append([xc, WIN_W, WIN_LO, WIN_HI])
	_wall(w, false, BX1 - WT * 0.5, BZ0, BZ1, 0.0, FLOOR_H, gf_front, _mat("facade_lo"))
	_wall(w, false, BX0 + WT * 0.5, BZ0, BZ1, 0.0, FLOOR_H, gf_back, _mat("facade_lo"))
	_wall(w, true, BZ0 + WT * 0.5, BX0 + WT, BX1 - WT, 0.0, FLOOR_H, [], _mat("facade_lo"))
	_wall(w, true, BZ1 - WT * 0.5, BX0 + WT, BX1 - WT, 0.0, FLOOR_H, gf_north, _mat("facade_lo"))
	# iç bölmeler: koridor duvarları, ön tarafta kapı boşluğu
	var door_h: = [[DOOR_X, 1.3, 0.0, 2.2]]
	_wall(w, true, CA_Z1, BX0 + WT, BX1 - WT, 0.0, FLOOR_H, door_h, _mat("inner_up"), false)
	_wall(w, true, CB_Z0, BX0 + WT, BX1 - WT, 0.0, FLOOR_H, door_h, _mat("inner_up"), false)
	# ---- iç kaplamalar (sıva + yağlı boya bandı + süpürgelik); açıklıklar kesilir
	var fi: Array = []
	for hd in gf_front:
		fi.append(hd)
	_lining(w, false, BX1 - WT, -1.0, BZ0 + WT, BZ1 - WT, fi)
	_lining(w, false, BX0 + WT, 1.0, BZ0 + WT, BZ1 - WT, gf_back)
	_lining(w, true, BZ0 + WT, 1.0, BX0 + WT, BX1 - WT, [])
	_lining(w, true, BZ1 - WT, -1.0, BX0 + WT, BX1 - WT, gf_north)
	for pz in [CA_Z1, CB_Z0]:
		_lining(w, true, pz - WT * 0.5, -1.0, BX0 + WT, BX1 - WT, door_h)
		_lining(w, true, pz + WT * 0.5, 1.0, BX0 + WT, BX1 - WT, door_h)
	# iç kapı kasaları ve sınıf kapısı (açık kanat)
	for pz2 in [CA_Z1, CB_Z0]:
		for sx in [DOOR_X - 0.7, DOOR_X + 0.7]:
			w.box(Vector3(0.1, 2.25, WT + 0.06), Vector3(sx, 1.12, pz2), _mat("frame"), false)
		w.box(Vector3(1.5, 0.1, WT + 0.06), Vector3(DOOR_X, 2.25, pz2), _mat("frame"), false)
		var leaf_z: float = pz2 - 0.6 if pz2 == CA_Z1 else pz2 + 0.6
		w.box(Vector3(0.05, 2.15, 1.15), Vector3(DOOR_X + 0.65, 1.12, leaf_z), _mat("frame"), false)
		w.box(Vector3(0.06, 0.4, 0.3), Vector3(DOOR_X + 0.65, 1.7, leaf_z), _mat("glass"), false)
	w.label("2-A", Vector3(DOOR_X + 1.15, 2.0, CA_Z1 + WT * 0.5 + 0.03), 30, Color(0.15, 0.2, 0.45), 0.0, 0)
	w.label("ÖĞRETMENLER\nODASI", Vector3(DOOR_X + 1.35, 2.0, CB_Z0 - WT * 0.5 - 0.03), 18, Color(0.15, 0.2, 0.45), PI, 0)
	# kat arası döşeme / tavan (+ altında hafif ışıklı tavan paneli, aralıklı: z-fight yok)
	w.box(Vector3(D, 0.28, L), Vector3(cx, FLOOR_H + 0.14, cz), _mat("inner_up"), true)
	for rz in [[BZ0 + WT, CA_Z1 - WT * 0.5], [CA_Z1 + WT * 0.5, CB_Z0 - WT * 0.5], [CB_Z0 + WT * 0.5, BZ1 - WT]]:
		w.box(Vector3(D - 2 * WT - 0.04, 0.01, float(rz[1]) - float(rz[0]) - 0.04), Vector3(cx, FLOOR_H - 0.012, (float(rz[0]) + float(rz[1])) * 0.5), _mat("ceiling"), false)
	# ---- üst kat: pencereli duvarlar, perdeler
	var y1: = FLOOR_H + 0.28
	var h1: = 3.2
	var uf_f: Array = []
	for zc3 in UF_FRONT:
		uf_f.append([zc3, WIN_W, 0.85, 2.45])
	var uf_b: Array = []
	for zc4 in UF_BACK:
		uf_b.append([zc4, WIN_W, 0.85, 2.45])
	var uf_s: Array = []
	for xc2 in UF_SIDE:
		uf_s.append([xc2, 1.8, 0.85, 2.45])
	_wall(w, false, BX1 - WT * 0.5, BZ0, BZ1, y1, h1, uf_f, _mat("facade_up"))
	_wall(w, false, BX0 + WT * 0.5, BZ0, BZ1, y1, h1, uf_b, _mat("facade_up"))
	_wall(w, true, BZ0 + WT * 0.5, BX0 + WT, BX1 - WT, y1, h1, uf_s, _mat("facade_up"))
	_wall(w, true, BZ1 - WT * 0.5, BX0 + WT, BX1 - WT, y1, h1, uf_s, _mat("facade_up"))
	# üst kat içi: koyu oda zemini + perdeler (görünmeyen kat boş görünmesin)
	for zc5 in UF_FRONT:
		_curtains(w, false, BX1 - WT - 0.08, -1.0, zc5, y1)
	for zc6 in UF_BACK:
		_curtains(w, false, BX0 + WT + 0.08, 1.0, zc6, y1)
	for xc3 in UF_SIDE:
		_curtains(w, true, BZ0 + WT + 0.08, 1.0, xc3, y1)
		_curtains(w, true, BZ1 - WT - 0.08, -1.0, xc3, y1)
	_wall(w, false, BX1 - WT - 1.4, BZ0 + WT, BZ1 - WT, y1, h1, [], _mat("room_dark"), false, 0.05, false)
	_wall(w, false, BX0 + WT + 1.4, BZ0 + WT, BZ1 - WT, y1, h1, [], _mat("room_dark"), false, 0.05, false)
	_wall(w, true, BZ0 + WT + 1.4, BX0 + WT + 1.4, BX1 - WT - 1.4, y1, h1, [], _mat("room_dark"), false, 0.05, false)
	_wall(w, true, BZ1 - WT - 1.4, BX0 + WT + 1.4, BX1 - WT - 1.4, y1, h1, [], _mat("room_dark"), false, 0.05, false)
	w.box(Vector3(D - 2 * WT, 0.04, L - 2 * WT), Vector3(cx, y1 + h1 - 0.03, cz), _mat("room_dark"), false)
	# ---- dış süslemeler: subasman, kat silmesi, saçak silmesi, köşe taşları, plasterler, pencere söveleri
	var top: = y1 + h1
	for f in [[false, BX1, 1.0, BZ0, BZ1], [false, BX0, -1.0, BZ0, BZ1], [true, BZ0, -1.0, BX0, BX1], [true, BZ1, 1.0, BX0, BX1]]:
		var ax: bool = f[0]
		var face: float = f[1]
		var out: float = f[2]
		var a: float = f[3]
		var b: float = f[4]
		var mid: = (a + b) * 0.5
		var ln: = b - a + 0.16
		# subasman (taş kaplama), kapı önünde kesilir
		var plinth_holes: Array = [[-56.0, 2.1, 0.0, 0.8]] if (not ax and out > 0.0) else []
		_wall(w, ax, face + out * 0.04, a - 0.04, b + 0.04, 0.0, 0.75, plinth_holes, _mat("stone"), false, 0.08, false)
		if plinth_holes.is_empty():
			w.box(Vector3(0.14, 0.06, ln) if not ax else Vector3(ln, 0.06, 0.14), Vector3(face + out * 0.07, 0.78, mid) if not ax else Vector3(mid, 0.78, face + out * 0.07), _mat("sill"), false)
		# kat silmesi ve saçak silmesi
		w.box(Vector3(0.2, 0.32, ln + 0.1) if not ax else Vector3(ln + 0.1, 0.32, 0.2), Vector3(face + out * 0.1, FLOOR_H + 0.12, mid) if not ax else Vector3(mid, FLOOR_H + 0.12, face + out * 0.1), _mat("white"), false)
		w.box(Vector3(0.34, 0.22, ln + 0.4) if not ax else Vector3(ln + 0.4, 0.22, 0.34), Vector3(face + out * 0.17, top + 0.11, mid) if not ax else Vector3(mid, top + 0.11, face + out * 0.17), _mat("white"), false)
		w.box(Vector3(0.22, 0.14, ln + 0.2) if not ax else Vector3(ln + 0.2, 0.14, 0.22), Vector3(face + out * 0.11, top - 0.07, mid) if not ax else Vector3(mid, top - 0.07, face + out * 0.11), _mat("band"), false)
		# diş sırası (saçak altı)
		var nd: = int((b - a) / 0.6)
		for k in nd:
			var dp: = a + 0.3 + k * 0.6
			w.box(Vector3(0.12, 0.1, 0.18) if not ax else Vector3(0.18, 0.1, 0.12), Vector3(face + out * 0.06, top - 0.19, dp) if not ax else Vector3(dp, top - 0.19, face + out * 0.06), _mat("white"), false)
	# subasman üstü denizlik (ön cephe kapı iki yanı)
	for seg in [[BZ0 - 0.08, -57.05], [-54.95, BZ1 + 0.08]]:
		w.box(Vector3(0.14, 0.06, float(seg[1]) - float(seg[0])), Vector3(BX1 + 0.07, 0.78, (float(seg[0]) + float(seg[1])) * 0.5), _mat("sill"), false)
	# köşe taşları
	for cc in [[BX0, BZ0, -1.0, -1.0], [BX1, BZ0, 1.0, -1.0], [BX0, BZ1, -1.0, 1.0], [BX1, BZ1, 1.0, 1.0]]:
		var px: float = cc[0]
		var pzc: float = cc[1]
		var sxo: float = cc[2]
		var szo: float = cc[3]
		var n: = int((top - 0.8) / 0.42)
		for k in n:
			var yy: = 0.8 + k * 0.42 + 0.19
			var long: = k % 2 == 0
			w.box(Vector3(0.06, 0.36, 0.7 if long else 0.42), Vector3(px + sxo * 0.03, yy, pzc - szo * (0.35 if long else 0.21)), _mat("quoin"), false)
			w.box(Vector3(0.42 if long else 0.7, 0.36, 0.06), Vector3(px - sxo * (0.21 if long else 0.35), yy, pzc + szo * 0.03), _mat("quoin"), false)
	# plasterler (ön ve arka cephe, pencere araları)
	for fz in [[BX1, 1.0, GF_FRONT + [-56.0]], [BX0, -1.0, GF_BACK + [-56.0]]]:
		var facex: float = fz[0]
		var o2: float = fz[1]
		var ws: Array = (fz[2] as Array).duplicate()
		ws.sort()
		for k in range(ws.size() - 1):
			var gap: = float(ws[k + 1]) - float(ws[k])
			if gap < 3.0 or gap > 6.0:
				continue
			var pzp: = (float(ws[k]) + float(ws[k + 1])) * 0.5
			w.box(Vector3(0.08, top - 0.8 - 0.32, 0.4), Vector3(facex + o2 * 0.04, 0.8 + (top - 0.8 - 0.32) * 0.5, pzp), _mat("pilaster"), false)
	# pencere söveleri (dış)
	for zc7 in GF_FRONT:
		_trim(w, false, BX1, 1.0, zc7, WIN_W, WIN_LO, WIN_HI)
	for zc8 in GF_BACK:
		_trim(w, false, BX0, -1.0, zc8, WIN_W, WIN_LO, WIN_HI)
	for xc4 in GF_NORTH:
		_trim(w, true, BZ1, 1.0, xc4, WIN_W, WIN_LO, WIN_HI)
	for zc9 in UF_FRONT:
		_trim(w, false, BX1, 1.0, zc9, WIN_W, y1 + 0.85, y1 + 2.45)
	for zc10 in UF_BACK:
		_trim(w, false, BX0, -1.0, zc10, WIN_W, y1 + 0.85, y1 + 2.45)
	for xc5 in UF_SIDE:
		_trim(w, true, BZ0, -1.0, xc5, 1.8, y1 + 0.85, y1 + 2.45)
		_trim(w, true, BZ1, 1.0, xc5, 1.8, y1 + 0.85, y1 + 2.45)
	# kapı söve ve kemer taşı
	for sd in [-57.12, -54.88]:
		w.box(Vector3(0.08, 2.4, 0.18), Vector3(BX1 + 0.04, 1.2, sd), _mat("stone"), false)
	w.box(Vector3(0.1, 0.32, 2.6), Vector3(BX1 + 0.05, 2.56, -56.0), _mat("stone"), false)
	# çatı: saçaklı kırma çatı (iki eğim) + oluk
	w.box(Vector3(D + 0.7, 0.18, L + 0.7), Vector3(cx, top + 0.31, cz), _mat("band"), true)
	var roof: = MeshInstance3D.new()
	var pm: = PrismMesh.new()
	pm.size = Vector3(D + 1.2, 2.8, L + 1.2)
	roof.mesh = pm
	roof.material_override = _mat("roof")
	roof.position = Vector3(cx, top + 0.4 + 1.4, cz)
	w.geo_root.add_child(roof)
	for gx in [BX0 - 0.55, BX1 + 0.55]:
		w.box(Vector3(0.14, 0.14, L + 1.2), Vector3(gx, top + 0.36, cz), _mat("gutter"), false)
		for gz in [BZ0 - 0.4, BZ1 + 0.4]:
			w.cylinder(0.05, top + 0.3, Vector3(gx, (top + 0.3) * 0.5, gz), _mat("gutter"), false)
	# baca
	w.box(Vector3(0.8, 2.2, 0.8), Vector3(cx - 3.0, top + 2.0, BZ0 + 8.0), _mat("brick"), false)
	w.box(Vector3(1.0, 0.12, 1.0), Vector3(cx - 3.0, top + 3.15, BZ0 + 8.0), _mat("stone"), false)
	# cephe yazısı (kat silmesinin üstünde, ayrı tabela)
	w.box(Vector3(0.06, 0.62, 6.4), Vector3(BX1 + 0.13, FLOOR_H + 0.62, -56.0), Tex.color_mat(Color(0.12, 0.3, 0.55), 0.6), false)
	w.label("ÇINARALTI İLKOKULU", Vector3(BX1 + 0.17, FLOOR_H + 0.62, -56.0), 60, Color(1, 1, 1), PI * 0.5, 4)
	# ışıklar
	for lp in [Vector3(-136.0, 3.0, -68.0), Vector3(-136.0, 3.0, -56.0), Vector3(-136.0, 3.0, -44.0)]:
		var ol: = OmniLight3D.new()
		ol.position = lp
		ol.omni_range = 11.0
		ol.light_energy = 0.9
		ol.light_color = Color(1.0, 0.97, 0.9)
		ol.distance_fade_enabled = true
		ol.distance_fade_begin = 50.0
		ol.distance_fade_length = 15.0
		w.geo_root.add_child(ol)
	for lp2 in [Vector3(-139.5, 0, -68.0), Vector3(-132.5, 0, -68.0), Vector3(-139.5, 0, -63.0), Vector3(-132.5, 0, -63.0), Vector3(-139.5, 0, -73.0), Vector3(-132.5, 0, -73.0), Vector3(-136.0, 0, -56.0), Vector3(-138.0, 0, -44.0), Vector3(-133.0, 0, -40.0)]:
		w.box(Vector3(1.25, 0.06, 0.34), Vector3(lp2.x, FLOOR_H - 0.05, lp2.z), _mat("lamp_frame"), false)
		w.box(Vector3(1.15, 0.01, 0.26), Vector3(lp2.x, FLOOR_H - 0.085, lp2.z), Tex.emissive_mat(Color(1.0, 0.98, 0.92), 0.9), false)

## perdeler: iki yana çekili kumaş + üstte korniş
static func _curtains(w, along_x: bool, plane: float, inn: float, c: float, y1: float) -> void:
	var lo: = y1 + 0.85
	var hi: = y1 + 2.45
	var col: = _mat("curtain")
	for side in [-1.0, 1.0]:
		var cc: float = c + side * 0.72
		w.box(Vector3(0.04, hi - lo + 0.3, 0.55) if not along_x else Vector3(0.55, hi - lo + 0.3, 0.04), Vector3(plane, (lo + hi) * 0.5, cc) if not along_x else Vector3(cc, (lo + hi) * 0.5, plane), col, false)
	w.box(Vector3(0.04, 0.05, 2.4) if not along_x else Vector3(2.4, 0.05, 0.04), Vector3(plane, hi + 0.12, c) if not along_x else Vector3(c, hi + 0.12, plane), _mat("iron"), false)

# ------------------------------------------------------------------ sınıf
static func _classroom(w) -> void:
	# yazı tahtası (güney duvarı)
	var bz: = BZ0 + WT + 0.03
	w.box(Vector3(5.6, 1.5, 0.06), Vector3(-136.0, 1.75, bz), _mat("frame"), false)
	w.box(Vector3(5.4, 1.32, 0.04), Vector3(-136.0, 1.75, bz + 0.03), _mat("board"), false)
	w.box(Vector3(5.4, 0.06, 0.14), Vector3(-136.0, 1.06, bz + 0.08), _mat("frame"), false)
	var bl: = Label3D.new()
	bl.text = "Türkçe\nOkuma — Yazma"
	bl.font_size = 34
	bl.outline_size = 0
	bl.modulate = Color(0.95, 0.95, 0.9)
	bl.position = Vector3(-136.0, 1.8, bz + 0.06)
	bl.width = 480.0
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.visibility_range_end = 35.0
	w.geo_root.add_child(bl)
	_board_label = bl
	# tahtanın üstünde bayrak posteri ve saat
	var fl: = MeshInstance3D.new()
	var qm: = QuadMesh.new()
	qm.size = Vector2(1.2, 0.8)
	fl.mesh = qm
	var fm: = StandardMaterial3D.new()
	fm.albedo_texture = Tex.file_tex("okul_bayrak")
	fm.roughness = 0.9
	fl.material_override = fm
	fl.position = Vector3(-136.0, 2.95, bz + 0.02)
	w.geo_root.add_child(fl)
	w.cylinder(0.22, 0.04, Vector3(-131.0, 2.9, bz + 0.03), _mat("white"), false)
	# öğretmen masası ve sandalyesi
	var td: = Vector3(-132.4, 0, BZ0 + 2.6)
	w.box(Vector3(1.6, 0.06, 0.8), td + Vector3(0, 0.76, 0), _mat("wood"), true)
	w.box(Vector3(1.5, 0.7, 0.05), td + Vector3(0, 0.4, 0.35), _mat("wood"), false)
	for s in [-1.0, 1.0]:
		w.box(Vector3(0.05, 0.73, 0.75), td + Vector3(s * 0.75, 0.37, 0), _mat("wood"), false)
	w.box(Vector3(0.3, 0.04, 0.22), td + Vector3(-0.4, 0.8, 0), _mat("paper"), false)
	w.box(Vector3(0.22, 0.08, 0.16), td + Vector3(0.45, 0.83, 0.1), _mat("red"), false)
	w.box(Vector3(0.45, 0.05, 0.45), td + Vector3(0, 0.46, -0.6), _mat("metal"), false)
	# sıralar: çift kişilik, öğrenciler tahtaya (−z) bakar
	for zi in DESK_Z.size():
		for xi in DESK_X.size():
			var dp: = Vector3(float(DESK_X[xi]), 0, float(DESK_Z[zi]))
			w.box(Vector3(1.3, 0.05, 0.48), dp + Vector3(0, 0.66, 0), _mat("desk_top"), true)
			w.box(Vector3(1.24, 0.3, 0.04), dp + Vector3(0, 0.48, -0.22), _mat("metal"), false)
			for s2 in [-1.0, 1.0]:
				w.box(Vector3(0.04, 0.64, 0.42), dp + Vector3(s2 * 0.6, 0.32, 0), _mat("metal"), false)
			# sıra oturağı (masaya bağlı bank) ve sırtlık
			w.box(Vector3(1.3, 0.05, 0.32), dp + Vector3(0, 0.42, 0.62), _mat("desk_top"), false)
			w.box(Vector3(1.3, 0.38, 0.04), dp + Vector3(0, 0.66, 0.8), _mat("desk_top"), false)
			for s3 in [-1.0, 1.0]:
				w.box(Vector3(0.04, 0.42, 0.04), dp + Vector3(s3 * 0.6, 0.21, 0.62), _mat("metal"), false)
	# arka duvarda pano ve çocuk resimleri
	var pz: = CA_Z1 - 0.2
	w.box(Vector3(4.0, 1.2, 0.04), Vector3(-138.5, 1.75, pz), _mat("cork"), false)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 6001
	for k in 8:
		var pc: = Color.from_hsv(rng.randf(), 0.45, 0.95)
		w.box(Vector3(0.6, 0.45, 0.02), Vector3(-140.0 + (k % 4) * 1.0, 2.05 - (k / 4) * 0.6, pz - 0.03), Tex.color_mat(pc, 0.9), false)
	w.label("ÇALIŞKANLAR PANOSU", Vector3(-138.5, 2.48, pz - 0.05), 22, Color(0.9, 0.2, 0.15), PI, 4)
	# askılık ve çantalar
	for k in 6:
		var hx: = -143.6 + k * 0.5
		w.box(Vector3(0.05, 0.05, 0.12), Vector3(hx, 1.55, pz - 0.06), _mat("iron"), false)
		w.box(Vector3(0.32, 0.4, 0.14), Vector3(hx, 1.25, pz - 0.1), Tex.color_mat(Color.from_hsv(rng.randf(), 0.7, 0.8), 0.8), false)
	# kitaplık (batı duvarı)
	# açık raflı kitaplık: arkalık, yanlar, raflar; kitaplar rafların üstünde
	var bx: = BX0 + WT + 0.05
	w.box(Vector3(0.03, 1.8, 2.4), Vector3(bx + 0.02, 0.98, -61.0), _mat("wood"), false)
	for sd in [-1.2, 1.2]:
		w.box(Vector3(0.38, 1.8, 0.04), Vector3(bx + 0.19, 0.98, -61.0 + sd), _mat("wood"), true)
	for sh in 5:
		w.box(Vector3(0.38, 0.03, 2.4), Vector3(bx + 0.19, 0.1 + sh * 0.42, -61.0), _mat("wood"), false)
	for sh2 in 4:
		var bzk: = -62.1
		while bzk < -59.95:
			var bw: = rng.randf_range(0.04, 0.08)
			var bhh: = rng.randf_range(0.22, 0.32)
			w.box(Vector3(0.24, bhh, bw), Vector3(bx + 0.17, 0.115 + sh2 * 0.42 + bhh * 0.5, bzk + bw * 0.5), Tex.color_mat(Color.from_hsv(float(rng.randi() % 7) / 7.0, 0.6, 0.75), 0.8), false)
			bzk += bw + 0.005
	# Türkiye haritası posteri (batı duvarı) ve çöp kovası
	w.box(Vector3(0.02, 1.0, 1.8), Vector3(BX0 + WT + 0.045, 1.9, -67.5), Tex.color_mat(Color(0.55, 0.75, 0.9), 0.9), false)
	w.box(Vector3(0.025, 0.6, 1.4), Vector3(BX0 + WT + 0.06, 1.9, -67.5), Tex.color_mat(Color(0.85, 0.75, 0.45), 0.9), false)
	w.cylinder(0.18, 0.4, Vector3(-128.2, 0.2, -76.5), _mat("metal"), false)

# ------------------------------------------------------------------ öğretmenler odası
static func _teachers_room(w) -> void:
	var c: = Vector3(-136.5, 0, -46.0)
	w.box(Vector3(3.6, 0.06, 1.2), c + Vector3(0, 0.74, 0), _mat("wood"), true)
	for s in [-1.0, 1.0]:
		for k in 2:
			w.box(Vector3(0.06, 0.72, 0.06), c + Vector3(s * 1.7, 0.36, (k * 2 - 1) * 0.5), _mat("wood"), false)
	for p in [Vector3(-137.5, 0, -44.75), Vector3(-135.5, 0, -44.75), Vector3(-137.5, 0, -47.25), Vector3(-135.5, 0, -47.25)]:
		_chair(w, p, 0.0 if p.z < -46.0 else PI)
	# ikinci masa (toplantı), kanepe, su sebili, çay ocağı tezgâhı, saksılar, dolaplar
	var c2: = Vector3(-136.5, 0, -39.0)
	w.box(Vector3(3.0, 0.06, 1.1), c2 + Vector3(0, 0.74, 0), _mat("wood"), true)
	for s in [-1.0, 1.0]:
		w.box(Vector3(0.06, 0.72, 0.9), c2 + Vector3(s * 1.4, 0.36, 0), _mat("wood"), false)
	for k in 3:
		_chair(w, c2 + Vector3(-1.0 + k * 1.0, 0, -0.85), 0.0)
		_chair(w, c2 + Vector3(-1.0 + k * 1.0, 0, 0.85), PI)
	var sofa: = Vector3(BX0 + WT + 0.5, 0, -48.0)
	w.box(Vector3(0.9, 0.42, 2.4), sofa + Vector3(0.1, 0.21, 0), Tex.color_mat(Color(0.45, 0.2, 0.18), 0.9), true)
	w.box(Vector3(0.25, 0.85, 2.4), sofa + Vector3(-0.3, 0.43, 0), Tex.color_mat(Color(0.4, 0.17, 0.15), 0.9), false)
	var counter: = Vector3(-130.0, 0, BZ1 - WT - 0.35)
	w.box(Vector3(2.6, 0.9, 0.6), counter + Vector3(0, 0.45, 0), _mat("white"), true)
	w.box(Vector3(2.6, 0.04, 0.62), counter + Vector3(0, 0.92, 0), Tex.color_mat(Color(0.3, 0.3, 0.32), 0.4), false)
	w.cylinder(0.12, 0.3, counter + Vector3(-0.6, 1.09, 0), Tex.color_mat(Color(0.8, 0.8, 0.85), 0.3, 0.6), false)
	w.cylinder(0.09, 0.2, counter + Vector3(-0.6, 1.33, 0), Tex.color_mat(Color(0.85, 0.85, 0.9), 0.3, 0.6), false)
	for k in 5:
		w.cylinder(0.035, 0.09, counter + Vector3(0.1 + k * 0.15, 0.98, 0.1), _mat("glass"), false)
	var sebil: = Vector3(BX0 + WT + 0.35, 0, -36.0)
	w.box(Vector3(0.4, 1.05, 0.4), sebil + Vector3(0, 0.52, 0), _mat("white"), true)
	w.cylinder(0.16, 0.42, sebil + Vector3(0, 1.26, 0), Tex.color_mat(Color(0.4, 0.65, 0.95, 0.7), 0.1), false)
	for p2 in [Vector3(-128.1, 0, -52.6), Vector3(-144.0, 0, -52.6), Vector3(-128.1, 0, -36.0)]:
		w.cylinder(0.22, 0.4, p2 + Vector3(0, 0.2, 0), Tex.color_mat(Color(0.6, 0.32, 0.18), 0.8), false)
		w.sphere(0.45, p2 + Vector3(0, 0.75, 0), Tex.color_mat(Color(0.2, 0.45, 0.2), 0.9))
	for k in 4:
		w.box(Vector3(0.5, 1.9, 0.5), Vector3(BX0 + WT + 0.25, 0.95, -42.5 + k * 0.52), Tex.color_mat(Color(0.55, 0.6, 0.65), 0.5, 0.4), true)
	w.box(Vector3(0.3, 0.12, 0.2), c + Vector3(-0.8, 0.83, 0.1), _mat("white"), false)
	w.cylinder(0.05, 0.1, c + Vector3(0.4, 0.82, 0.2), Tex.color_mat(Color(0.7, 0.2, 0.1), 0.3), false)
	# dolaplar ve ders programı panosu
	w.box(Vector3(3.0, 2.0, 0.5), Vector3(-136.5, 1.0, BZ1 - WT - 0.25), _mat("wood"), true)
	w.box(Vector3(2.4, 1.2, 0.03), Vector3(-131.0, 1.7, CB_Z0 + 0.18), _mat("cork"), false)
	w.label("DERS PROGRAMI\nPzt · Türkçe  Mat.  Hayat B.\nSalı · Mat.  Türkçe  Beden", Vector3(-131.0, 1.7, CB_Z0 + 0.21), 14, Color(0.15, 0.15, 0.2), 0.0, 0)
	# koridor: okul kupası vitrini
	w.box(Vector3(1.6, 1.4, 0.4), Vector3(-141.0, 0.7, CA_Z1 + 0.35), _mat("wood"), true)
	w.box(Vector3(1.5, 0.8, 0.05), Vector3(-141.0, 1.0, CA_Z1 + 0.56), _mat("glass"), false)
	for k in 3:
		w.cylinder(0.08, 0.25, Vector3(-141.5 + k * 0.5, 0.95, CA_Z1 + 0.35), _mat("yellow"), false)

static func _chair(w, p: Vector3, yaw: float) -> void:
	w.box(Vector3(0.44, 0.05, 0.44), p + Vector3(0, 0.46, 0), _mat("metal"), false)
	var back: = Vector3(sin(yaw), 0, cos(yaw)) * -0.2
	w.box(Vector3(0.44, 0.45, 0.04), p + back + Vector3(0, 0.72, 0), _mat("metal"), false, yaw)
	for dx in [-0.19, 0.19]:
		for dz in [-0.19, 0.19]:
			w.box(Vector3(0.03, 0.46, 0.03), p + Vector3(dx, 0.23, dz), _mat("iron"), false)

# ------------------------------------------------------------------ bahçe eşyaları
static func _yard_props(w) -> void:
	# bayrak direği
	var fp: = Vector3(-120.0, 0, -58.0)
	w.cylinder(0.6, 0.3, fp + Vector3(0, 0.15, 0), _mat("stonewall"), true)
	w.cylinder(0.06, 9.0, fp + Vector3(0, 4.6, 0), _mat("white"), true)
	w.sphere(0.1, fp + Vector3(0, 9.15, 0), _mat("yellow"))
	var flag: = MeshInstance3D.new()
	var qm: = QuadMesh.new()
	qm.size = Vector2(2.4, 1.6)
	flag.mesh = qm
	var fm: = StandardMaterial3D.new()
	fm.albedo_texture = Tex.file_tex("okul_bayrak")
	fm.cull_mode = BaseMaterial3D.CULL_DISABLED
	fm.roughness = 0.85
	flag.material_override = fm
	flag.position = fp + Vector3(0, 8.2, 1.25)
	flag.rotation.y = PI * 0.5
	flag.name = "OkulBayrak"
	w.geo_root.add_child(flag)
	# basket potaları
	for s in [-1.0, 1.0]:
		var bp: = Vector3(-112.0, 0, -78.0 + s * 8.2)
		w.cylinder(0.08, 3.05, bp + Vector3(0, 1.52, 0), _mat("iron"), true)
		w.box(Vector3(1.6, 1.05, 0.06), bp + Vector3(0, 3.2, -s * 0.5), _mat("white"), false)
		w.box(Vector3(0.6, 0.45, 0.07), bp + Vector3(0, 3.0, -s * 0.5), _mat("red"), false)
		var ring: = MeshInstance3D.new()
		var tm: = TorusMesh.new()
		tm.inner_radius = 0.2
		tm.outer_radius = 0.23
		ring.mesh = tm
		ring.material_override = Tex.color_mat(Color(0.95, 0.4, 0.1), 0.5, 0.5)
		ring.position = bp + Vector3(0, 3.05, -s * 0.8)
		w.geo_root.add_child(ring)
	# banklar (çit boyunca)
	for p in [Vector3(-124.0, 0, -28.0), Vector3(-114.0, 0, -28.0), Vector3(-124.0, 0, -86.4), Vector3(-104.6, 0, -40.0), Vector3(-104.6, 0, -62.0)]:
		var along_x: = absf(p.z + 28.0) < 0.1 or absf(p.z + 86.4) < 0.1
		w.box(Vector3(2.0, 0.06, 0.45) if along_x else Vector3(0.45, 0.06, 2.0), p + Vector3(0, 0.45, 0), _mat("wood"), true)
		w.box(Vector3(2.0, 0.4, 0.05) if along_x else Vector3(0.05, 0.4, 2.0), p + (Vector3(0, 0.7, 0.2 if p.z > -50.0 else -0.2) if along_x else Vector3(0.2, 0.7, 0)), _mat("wood"), false)
		for k in [-0.85, 0.85]:
			w.box(Vector3(0.06, 0.45, 0.4) if along_x else Vector3(0.4, 0.45, 0.06), p + (Vector3(k, 0.22, 0) if along_x else Vector3(0, 0.22, k)), _mat("iron"), false)
	# büyük çınar ve kenar ağaçları
	w.tree(Vector3(-122.0, 0, -32.0), 1.7, "cinar")
	for p2 in [Vector3(-108.0, 0, -29.5), Vector3(-108.0, 0, -86.0), Vector3(-145.5, 0, -86.0), Vector3(-145.5, 0, -28.0), Vector3(-126.0, 0, -86.0)]:
		w.tree(p2, 1.05, "ihlamur")
	# çeşme, çöp kutuları, bisiklet parkı
	var cp: = Vector3(-124.6, 0, -66.0)
	w.box(Vector3(0.5, 0.95, 1.2), cp + Vector3(0, 0.48, 0), _mat("stonewall"), true)
	w.box(Vector3(0.5, 0.06, 1.0), cp + Vector3(0.15, 0.97, 0), _mat("white"), false)
	for k in 2:
		w.cylinder(0.025, 0.15, cp + Vector3(0.22, 1.05, -0.3 + k * 0.6), _mat("iron"), false)
	for p3 in [Vector3(-104.5, 0, -45.5), Vector3(-104.5, 0, -55.0), Vector3(-126.0, 0, -36.0)]:
		w.cylinder(0.22, 0.75, p3 + Vector3(0, 0.38, 0), _mat("green"), true)
	for k in 5:
		var bx: = Vector3(-140.0 + k * 0.7, 0, -30.0)
		w.box(Vector3(0.05, 0.6, 0.6), bx + Vector3(0, 0.3, 0), _mat("iron"), false)
	# bahçe duvarına çocuk resimleri (iç yüz)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 6002
	for k in 9:
		var pc: = Color.from_hsv(rng.randf(), 0.65, 0.95)
		w.box(Vector3(1.6, 0.45, 0.02), Vector3(-143.0 + k * 2.2, 0.36, Z1 - 0.18), Tex.color_mat(pc, 0.8), false)
	w.label("OKULUMUZ TEMİZ, GELECEĞİMİZ PARLAK", Vector3(-133.0, 0.95, Z1 - 0.2), 28, Color(0.15, 0.35, 0.7), PI, 4)
	# okul önü tabelası (dışarıda, duvar kapısının yanında)
	var sp: = Vector3(-98.6, 0, GATE_Z - 4.6)
	w.cylinder(0.06, 2.4, sp + Vector3(0, 1.2, 0), _mat("iron"), true)
	w.box(Vector3(0.06, 0.7, 1.4), sp + Vector3(0, 2.3, 0), _mat("yellow"), false)
	w.label("DİKKAT\nOKUL BÖLGESİ", sp + Vector3(0.04, 2.3, 0), 22, Color(0.1, 0.1, 0.1), PI * 0.5, 0)

# ------------------------------------------------------------------ mahalle duvarındaki okul kapısı
static func _wall_gate(w) -> void:
	var xw: = -100.75
	for s: float in [-1.0, 1.0]:
		var pz: float = GATE_Z + s * 6.2
		w.box(Vector3(1.0, 4.6, 1.0), Vector3(xw, 2.3, pz), _mat("brick"), true)
		w.box(Vector3(1.2, 0.14, 1.2), Vector3(xw, 4.67, pz), _mat("white"), false)
	w.box(Vector3(0.5, 0.7, 13.4), Vector3(xw, 4.4, GATE_Z), _mat("brick"), false)
	w.label("ÇINARALTI İLKOKULU ←", Vector3(xw + 0.27, 4.4, GATE_Z), 40, Color(1, 0.95, 0.75), PI * 0.5, 6)
