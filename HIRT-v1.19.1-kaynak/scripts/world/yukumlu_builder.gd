class_name YukumluBuilder
extends RefCounted
## Yükümlü Er Bölüğü: garnizon içinde telli çitle ayrılmış alan, tek katlı koğuş binası
## (koğuş, yemekhane, tuvalet/lavabo), içtima alanı, bando alanı, komutan aracı parkı, nöbet kulübesi.
## Bina kabuğu ve yeni parçalar Blender'da (Kling referanslı) modellendi: assets/models/yukumlu/*.res
## Çarpışmalar buradaki yerleşim sabitlerinden kurulur (model yoksa aynı kutular görünür olur).
## Mantık: scripts/systems/yukumlu.gd

const AREA: = Rect2(1312.0, -41.0, 74.0, 49.0)        # telli çitin çevrelediği alan
const GATE_X: = 1349.0                                 # çit kapısı (kuzey kenar, ana yola bakar)
const GATE_W: = 6.0
const BINA: = Rect2(1316.0, -12.0, 44.0, 14.0)         # koğuş binası (kapılar kuzey cephede)
const BINA_H: = 3.6
const DUVAR: = 0.25
const ODA_X: = [1336.0, 1350.0]                        # iç bölmeler: koğuş | yemekhane | tuvalet
const KAPI_X: = [1326.0, 1343.0, 1355.0]               # kuzey cephe kapı merkezleri
const KAPI_W: = 1.3
const ICTIMA: = Rect2(1316.0, -36.0, 46.0, 18.0)
const PARK: = Rect2(1366.0, -37.0, 17.0, 13.0)
const BANDO: = Rect2(1366.0, -19.0, 17.0, 22.0)
const KULUBE: = Vector3(1355.5, 0.0, -38.6)
const MDIR: = "res://assets/models/yukumlu/%s.res"

static var _cache: Dictionary = {}

static func _mesh(id: String) -> Mesh:
	if not _cache.has(id):
		var p: = MDIR % id
		_cache[id] = load(p) if ResourceLoader.exists(p) else null
	return _cache[id]

## Model yerleştir (yoksa false döner). col: AABB kutu çarpışması.
static func _y(w, id: String, p: Vector3, yaw: float, col: bool = true, vis: float = 60.0) -> bool:
	var m: = _mesh(id)
	if m == null:
		return false
	var xf: = Transform3D(Basis(Vector3.UP, yaw), p)
	w.inst("yuk_" + id, m, xf, vis, true)
	if col:
		var bb: = m.get_aabb()
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = Vector3(maxf(bb.size.x - 0.04, 0.05), maxf(bb.size.y, 0.05), maxf(bb.size.z - 0.04, 0.05))
		cs.shape = bs
		cs.transform = Transform3D(xf.basis, xf * bb.get_center())
		w._static_body.add_child(cs)
	return true

static func build(w) -> void :
	var t0: = Time.get_ticks_msec()
	var M: Dictionary = AskeriyeBuilder.M
	_zemin(w, M)
	_cit(w, M)
	_bina(w, M)
	_ic(w, M)
	_avlu(w, M)
	_noktalar(w)
	if OS.has_environment("HIRT_BOOT_PROBE") or OS.has_environment("HIRT_SCEN"):
		print("YUKUMLU kuruldu (%d ms) model=%s" % [Time.get_ticks_msec() - t0, str(_mesh("yukumlu_bina") != null)])

# ---------------------------------------------------------------- zemin
static func _zemin(w, M: Dictionary) -> void :
	var a: = AREA
	w.box(Vector3(a.size.x, 0.04, a.size.y), Vector3(a.get_center().x, 0.02, a.get_center().y), M["toprak"], false)
	var r: = ICTIMA
	w.box(Vector3(r.size.x, 0.07, r.size.y), Vector3(r.get_center().x, 0.035, r.get_center().y), M["beton"], false)
	# içtima çizgileri (sıra yerleri)
	for k in 5:
		w.box(Vector3(r.size.x - 8.0, 0.012, 0.12), Vector3(r.get_center().x, 0.076, r.position.y + 5.0 + k * 2.2), M["beyaz"], false)
	# binaya ve kapıya giden yol
	AskeriyeBuilder._road(w, Rect2(GATE_X - 3.0, a.position.y, 6.0, r.position.y - a.position.y))
	AskeriyeBuilder._road(w, Rect2(r.end.x, -36.0, 22.0, 6.0))
	w.box(Vector3(BINA.size.x + 2.0, 0.12, 2.4), Vector3(BINA.get_center().x, 0.06, BINA.position.y - 1.2), M["mozaik"], false)
	w.box(Vector3(BINA.size.x + 2.0, 0.6, 1.6), Vector3(BINA.get_center().x, 0.06, r.end.y + 1.0), M["pave"], false)
	var b: = BANDO
	w.box(Vector3(b.size.x, 0.06, b.size.y), Vector3(b.get_center().x, 0.03, b.get_center().y), M["pave"], false)
	# park çizgileri
	var pk: = PARK
	w.box(Vector3(pk.size.x, 0.06, pk.size.y), Vector3(pk.get_center().x, 0.03, pk.get_center().y), M["asfalt"], false)
	for k in 4:
		w.box(Vector3(0.12, 0.01, 5.0), Vector3(pk.position.x + 1.0 + k * 5.0, 0.065, pk.position.y + 3.0), M["beyaz"], false)

# ---------------------------------------------------------------- telli çit + kapı
static func _cit(w, M: Dictionary) -> void :
	var a: = AREA
	var h: = 2.7
	var g0: = GATE_X - GATE_W * 0.5
	var g1: = GATE_X + GATE_W * 0.5
	var segs: = [
		[Vector2(a.position.x, a.position.y), Vector2(g0, a.position.y)],
		[Vector2(g1, a.position.y), Vector2(a.end.x, a.position.y)],
		[Vector2(a.end.x, a.position.y), Vector2(a.end.x, a.end.y)],
		[Vector2(a.end.x, a.end.y), Vector2(a.position.x, a.end.y)],
		[Vector2(a.position.x, a.end.y), Vector2(a.position.x, a.position.y)]]
	var has_model: = _mesh("tel_cit") != null
	for sg in segs:
		var p0: Vector2 = sg[0]
		var p1: Vector2 = sg[1]
		var d: = p1 - p0
		var ln: = d.length()
		var yaw: = atan2(d.x, d.y) - PI * 0.5      # parçanın yerel +x ekseni segment boyunca
		var n: = maxi(1, int(round(ln / 4.0)))
		var step: = ln / n
		for i in n:
			var c: = p0 + d.normalized() * (step * (i + 0.5))
			var sc: = step / 4.0
			if has_model:
				var xf: = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc, 1, 1)), Vector3(c.x, 0, c.y))
				w.inst("yuk_tel_cit", _mesh("tel_cit"), xf, 90.0, false)
			else:
				w.box(Vector3(step, h, 0.04), Vector3(c.x, h * 0.5, c.y), M["celik"], false, yaw)
		# çarpışma: tek ince duvar
		var cc: = (p0 + p1) * 0.5
		AskeriyeBuilder._col(w, Vector3(ln, 3.4, 0.2), Vector3(cc.x, 1.7, cc.y), yaw)
	# kapı direkleri ve sürgülü kapı kanadı (gövde yukumlu.gd'de açılır/kapanır)
	for x in [g0, g1]:
		AskeriyeBuilder._b(w, Vector3(0.22, h + 0.4, 0.22), Vector3(x, (h + 0.4) * 0.5, a.position.y), "celik")
	var kb: = StaticBody3D.new()
	kb.name = "YukumluKapi"
	kb.position = w.fp(Vector3(GATE_X, 0, a.position.y))
	w.geo_root.add_child(kb)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(GATE_W, 3.0, 0.25)
	cs.shape = bs
	cs.position = Vector3(0, 1.5, 0)
	kb.add_child(cs)
	var kanat: = Node3D.new()
	kanat.name = "Kanat"
	kb.add_child(kanat)
	if _mesh("tel_kapi") != null:
		var mi: = MeshInstance3D.new()
		mi.mesh = _mesh("tel_kapi")
		mi.visibility_range_end = 120.0
		kanat.add_child(mi)
	else:
		var mi2: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(GATE_W, h, 0.08)
		mi2.mesh = bm
		mi2.material_override = M["celik"]
		mi2.position = Vector3(0, h * 0.5, 0)
		kanat.add_child(mi2)
	w.set_meta("yukumlu_kapi", kb)
	# kapı tabelası
	w.label("YÜKÜMLÜ ER BÖLÜĞÜ", Vector3(GATE_X, h + 0.75, a.position.y - 0.15), 40, Color(1, 1, 1), PI, 6)
	w.label("Geçiş yalnızca ONBAŞI ve üstü rütbeler içindir", Vector3(GATE_X, h + 0.35, a.position.y - 0.15), 22, Color(1, 0.85, 0.3), PI, 4)
	AskeriyeBuilder._b(w, Vector3(GATE_W + 0.4, 0.75, 0.06), Vector3(GATE_X, h + 0.6, a.position.y - 0.08), "kirmizi", false)
	# nöbet kulübesi
	if not _y(w, "nobet_kulubesi", KULUBE, PI):
		AskeriyeBuilder._b(w, Vector3(1.6, 2.5, 1.6), KULUBE + Vector3(0, 1.25, 0), "haki")

# ---------------------------------------------------------------- bina
static func _bina(w, M: Dictionary) -> void :
	var b: = BINA
	var t: = DUVAR
	var h: = BINA_H
	var model: = _y(w, "yukumlu_bina", Vector3(b.get_center().x, 0, b.get_center().y), 0.0, false, 220.0)
	var vis: = not model
	# zemin döşemesi (0.12)
	_wall(w, M, Vector3(b.size.x, 0.12, b.size.y), Vector3(b.get_center().x, 0.06, b.get_center().y), "mozaik", true, vis)
	# kuzey cephe (kapı boşluklu)
	var xs: = [b.position.x]
	for kx in KAPI_X:
		xs.append(kx - KAPI_W * 0.5)
		xs.append(kx + KAPI_W * 0.5)
	xs.append(b.end.x)
	var i: = 0
	while i < xs.size():
		var a0: float = xs[i]
		var a1: float = xs[i + 1]
		_wall(w, M, Vector3(a1 - a0, h, t), Vector3((a0 + a1) * 0.5, h * 0.5, b.position.y + t * 0.5), "cephe", true, vis)
		i += 2
	for kx in KAPI_X:
		_wall(w, M, Vector3(KAPI_W, h - 2.3, t), Vector3(kx, 2.3 + (h - 2.3) * 0.5, b.position.y + t * 0.5), "cephe", true, vis)
		AskeriyeBuilder._m(w, "kapi_kasasi", Vector3(kx, 0.12, b.position.y + t * 0.5), 0.0, false)
	# güney, batı, doğu
	_wall(w, M, Vector3(b.size.x, h, t), Vector3(b.get_center().x, h * 0.5, b.end.y - t * 0.5), "cephe", true, vis)
	_wall(w, M, Vector3(t, h, b.size.y), Vector3(b.position.x + t * 0.5, h * 0.5, b.get_center().y), "cephe", true, vis)
	_wall(w, M, Vector3(t, h, b.size.y), Vector3(b.end.x - t * 0.5, h * 0.5, b.get_center().y), "cephe", true, vis)
	# iç bölmeler (kapısız; her odaya dışarıdan girilir)
	for x in ODA_X:
		_wall(w, M, Vector3(0.15, h, b.size.y - t * 2.0), Vector3(x, h * 0.5, b.get_center().y), "ic", true, vis)
	if vis:
		w.box(Vector3(b.size.x + 1.2, 0.3, b.size.y + 1.2), Vector3(b.get_center().x, h + 0.15, b.get_center().y), M["cati"], false)
	# çatı çarpışması (kamera binaya girmesin diye üst kapak)
	AskeriyeBuilder._col(w, Vector3(b.size.x, 0.3, b.size.y), Vector3(b.get_center().x, h + 0.15, b.get_center().y))
	# saçak sütunları
	for k in 6:
		var cx: = b.position.x + 3.0 + k * 7.6
		AskeriyeBuilder._col(w, Vector3(0.3, 3.2, 0.3), Vector3(cx, 1.6, b.position.y - 2.0))
		if vis:
			w.box(Vector3(0.3, 3.2, 0.3), Vector3(cx, 1.6, b.position.y - 2.0), M["beyaz"], false)
	# oda tabelaları
	var ad: = ["KOĞUŞ", "YEMEKHANE", "TUVALET · LAVABO"]
	for k in 3:
		w.label(ad[k], Vector3(KAPI_X[k], 2.75, b.position.y - 0.05), 34, Color(0.1, 0.14, 0.08), PI, 0)
	AskeriyeBuilder._tabela(w, Vector3(b.get_center().x - 8.0, 2.95, b.position.y - 0.03), PI, 4.0, "YÜKÜMLÜ ER KOĞUŞU", "1. BÖLÜK")
	# iç ışıklar
	for cx in [1326.0, 1343.0, 1355.0]:
		AskeriyeBuilder._omni(w, Vector3(cx, h - 0.5, b.get_center().y), 11.0, 1.0)
		AskeriyeBuilder._b(w, Vector3(1.2, 0.04, 0.3), Vector3(cx, h - 0.12, b.get_center().y), "tavan_isik", false)

static func _wall(w, M: Dictionary, size: Vector3, c: Vector3, m: String, col: bool, vis: bool) -> void :
	if vis:
		w.box(size, c, M[m], col)
	elif col:
		AskeriyeBuilder._col(w, size, c)

# ---------------------------------------------------------------- iç düzen
static func _ic(w, M: Dictionary) -> void :
	var b: = BINA
	var fy: = 0.12
	# KOĞUŞ (x 1316..1336): iki sıra ranza, dolaplar
	var x: = b.position.x + 1.1
	while x < ODA_X[0] - 0.6:
		AskeriyeBuilder._m(w, "ranza", Vector3(x, fy, b.end.y - 0.25 - 1.08), PI)
		if absf(x - KAPI_X[0]) > 1.4:
			AskeriyeBuilder._m(w, "ranza", Vector3(x, fy, b.position.y + 0.25 + 1.08), 0.0)
		x += 1.65
	for k in 3:
		AskeriyeBuilder._m(w, "dolap", Vector3(b.position.x + 0.55, fy, -6.4 + k * 0.95), PI * 0.5)
	AskeriyeBuilder._m(w, "pano", Vector3(ODA_X[0] - 0.09, fy + 1.6, -5.0), - PI * 0.5, false)
	AskeriyeBuilder._m(w, "yangin_tupu", Vector3(b.position.x + 0.15, fy + 1.0, -9.0), PI * 0.5, false)
	# YEMEKHANE (x 1336..1350): servis tezgâhı güney duvarda, masalar
	for k in 3:
		AskeriyeBuilder._m(w, "servis_tezgahi", Vector3(1339.4 + k * 2.1, fy, b.end.y - 1.55), PI)
	for row in 2:
		for col in 2:
			var c: = Vector3(1339.6 + col * 6.2, fy, -8.8 + row * 3.4)
			AskeriyeBuilder._m(w, "yemek_masasi", c, 0.0)
			for s in [-1.0, 1.0]:
				for e in [-0.6, 0.6]:
					AskeriyeBuilder._m(w, "sandalye", c + Vector3(e, 0, s * 0.72), PI if s > 0 else 0.0, false)
	AskeriyeBuilder._m(w, "cop_kovasi", Vector3(ODA_X[1] - 0.5, fy, b.position.y + 0.8), 0.0, false)
	# TUVALET · LAVABO (x 1350..1360)
	var tx0: = ODA_X[1]
	for k in 4:
		var z: = -9.6 + k * 1.15
		AskeriyeBuilder._m(w, "lavabo", Vector3(tx0 + 0.32, fy, z), PI * 0.5)
		AskeriyeBuilder._m(w, "ayna", Vector3(tx0 + 0.09, fy + 1.55, z), PI * 0.5, false)
	for k in 4:
		var kx: = tx0 + 1.4 + k * 1.35
		if not _y(w, "tuvalet_kabin", Vector3(kx, fy, b.end.y - 0.25), PI, true):
			_wall(w, M, Vector3(0.05, 2.0, 1.5), Vector3(kx - 0.65, 1.0 + fy, b.end.y - 1.0), "beyaz", true, true)
	for k in 3:
		_y(w, "pisuvar", Vector3(b.end.x - 0.25, fy, -9.4 + k * 1.0), - PI * 0.5, false)
	_y(w, "paspas_kova", Vector3(tx0 + 0.7, fy, b.position.y + 0.9), 0.3, false)

# ---------------------------------------------------------------- avlu: bayrak, bando, park
static func _avlu(w, M: Dictionary) -> void :
	var r: = ICTIMA
	AskeriyeBuilder._flag(w, Vector3(r.get_center().x, 0, r.position.y + 1.2), 9.0, 2.4)
	w.label("İÇTİMA ALANI", Vector3(r.get_center().x, 0.09, r.end.y - 1.2), 64, Color(1, 1, 1, 0.85), 0.0, 0).rotation.x = - PI * 0.5
	# bando: enstrümanlar sırayla (NPC'ler yukumlu.gd'de)
	var bc: = BANDO.get_center()
	var ins: = ["bando_davul", "bando_trampet", "bando_trampet", "trompet_sehpa", "trompet_sehpa", "bando_davul"]
	for k in ins.size():
		var p: = Vector3(BANDO.position.x + 3.0 + (k % 3) * 5.0, 0.06, bc.y - 2.0 + float(k / 3) * 4.0)
		if not _y(w, ins[k], p + Vector3(0, 0, -0.7), 0.0, false):
			w.cylinder(0.35, 0.5, p + Vector3(0, 0.6, -0.7), M["kirmizi"], false)
	w.label("BANDO", Vector3(bc.x, 3.0, BANDO.position.y + 0.4), 56, Color(1, 0.85, 0.3), PI, 6)
	AskeriyeBuilder._b(w, Vector3(5.0, 0.4, 2.2), Vector3(bc.x, 0.2, BANDO.end.y - 1.6), "beton")
	w.label("KOMUTAN ARACI", Vector3(PARK.get_center().x, 2.2, PARK.position.y + 0.3), 38, Color(1, 1, 1), PI, 6)
	# lambalar
	for p in [Vector3(1330.0, 0, -37.5), Vector3(1352.0, 0, -18.5), Vector3(1375.0, 0, -22.0), Vector3(1384.5, 0, 2.0)]:
		YeniBolge._lamp(w, p, 0.0)
	for zz in [-30.0, -20.0, -10.0, 0.0]:
		YeniBolge._tree(w, Vector3(AREA.position.x + 1.5, 0.0, zz))

static func _noktalar(w) -> void :
	var b: = BINA
	w.points["yukumlu"] = {
		"alan": AREA, "kapi": Vector3(GATE_X, 0, AREA.position.y), "kapi_w": GATE_W,
		"ictima": Vector3(ICTIMA.get_center().x, 0.1, ICTIMA.get_center().y - 1.0),
		"bina": b, "kogus": Vector3(KAPI_X[0], 0.12, -5.0), "yemekhane": Vector3(KAPI_X[1], 0.12, -5.0),
		"tezgah": Vector3(1341.5, 0.12, b.end.y - 2.6), "tuvalet": Vector3(KAPI_X[2], 0.12, -9.5),
		"lekeler": [Vector3(1352.3, 0.13, -8.6), Vector3(1356.8, 0.13, -9.6), Vector3(1354.2, 0.13, -4.6), Vector3(1358.0, 0.13, -2.8)],
		"kulube": KULUBE + Vector3(0, 0, 1.6), "bando": Vector3(BANDO.get_center().x, 0.1, BANDO.get_center().y + 3.2),
		"bando_yer": BANDO, "park": PARK, "komutan": Vector3(b.get_center().x - 3.0, 0.12, b.position.y - 3.2),
		"cikis": Vector3(1228.0, 0.3, -50.0)}
