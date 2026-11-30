class_name ClubHouse
extends RefCounted
## v0.80.0: Kulüp evi — her futbol kulübünün ana sahasının yanında kendine ait, içine girilen tek katlı bir ev.
## Kapıdan ortadaki koridora girilir; koridorun iki yanında:
##   sol ön  : KANTİN — tezgâh, camlı vitrin, buzdolabı, semaver, menü panosu, masalar ve sandalyeler (kantinci satış yapar)
##   sol arka: SOYUNMA ODASI — kulüp renginde dolaplar, ortada bank, askıda formalar, duş bölmesi, ayna
##   sağ ön  : TAKTİK ODASI — sahası çizili taktik tahtası (diziliş, oklar), sandalye sıraları, televizyon (maç planı konuşulur)
##   sağ arka: BAŞKAN ODASI ve TEKNİK DİREKTÖR ODASI — masalar, kupa dolabı, arma, bayrak, koltuklar
## Hepsi Godot'da kod ile kurulur (bu sürümde Blender köprüsü bağlı değildi). Kişiler ve etkileşimler: ClubHouses (çalışma anı).

const HW: = 9.0        # yarı genişlik (x)
const HD: = 6.5        # yarı derinlik (z) — kapı +z yüzünde
const H: = 3.2         # tavan
const CW: = 1.1        # koridor yarı genişliği
const T: = 0.16        # duvar kalınlığı
const DOOR_W: = 1.15
const DOOR_H: = 2.2

static var _w
static var _o: Vector3
static var _yaw: float

static func _m(c: Color, r: float = 0.7, met: float = 0.0) -> Material:
	return Tex.color_mat(c, r, met)

static func L(v: Vector3) -> Vector3:
	return _o + v.rotated(Vector3.UP, _yaw)

static func bx(size: Vector3, c: Vector3, mat: Material, collide: bool = true, y: float = 0.0) -> void:
	_w.box(size, L(c), mat, collide, _yaw + y)

static func cyl(r: float, h: float, c: Vector3, mat: Material, collide: bool = false, top_r: float = -1.0) -> void:
	_w.cylinder(r, h, L(c), mat, collide, top_r)

static func lbl(text: String, c: Vector3, size: int, col: Color, y: float = 0.0, outline: int = 6) -> Label3D:
	var l: Label3D = _w.label(text, L(c), size, col, _yaw + y, outline)
	return l

## x ekseni boyunca duvar (z sabit), açıklıklar: [[merkez_x, genişlik], ...]
static func wall_x(x0: float, x1: float, z: float, mat: Material, holes: Array = [], h: float = H, inner: Material = null) -> void:
	var cuts: Array = []
	for hl in holes:
		cuts.append([float(hl[0]) - float(hl[1]) * 0.5, float(hl[0]) + float(hl[1]) * 0.5])
	cuts.sort_custom(func(a, b): return a[0] < b[0])
	var x: = x0
	for c in cuts:
		if c[0] > x + 0.01:
			bx(Vector3(c[0] - x, h, T), Vector3((x + c[0]) * 0.5, h * 0.5, z), mat)
		# lento (kapı üstü)
		bx(Vector3(c[1] - c[0], h - DOOR_H, T), Vector3((c[0] + c[1]) * 0.5, DOOR_H + (h - DOOR_H) * 0.5, z), mat, false)
		x = c[1]
	if x1 > x + 0.01:
		bx(Vector3(x1 - x, h, T), Vector3((x + x1) * 0.5, h * 0.5, z), mat)

## z ekseni boyunca duvar (x sabit)
static func wall_z(z0: float, z1: float, x: float, mat: Material, holes: Array = [], h: float = H) -> void:
	var cuts: Array = []
	for hl in holes:
		cuts.append([float(hl[0]) - float(hl[1]) * 0.5, float(hl[0]) + float(hl[1]) * 0.5])
	cuts.sort_custom(func(a, b): return a[0] < b[0])
	var z: = z0
	for c in cuts:
		if c[0] > z + 0.01:
			bx(Vector3(T, h, c[0] - z), Vector3(x, h * 0.5, (z + c[0]) * 0.5), mat)
		bx(Vector3(T, h - DOOR_H, c[1] - c[0]), Vector3(x, DOOR_H + (h - DOOR_H) * 0.5, (c[0] + c[1]) * 0.5), mat, false)
		z = c[1]
	if z1 > z + 0.01:
		bx(Vector3(T, h, z1 - z), Vector3(x, h * 0.5, (z + z1) * 0.5), mat)

static func light(c: Vector3, rng_m: float = 6.5, e: float = 1.1) -> void:
	var l: = InteriorBuilder.omni(_w, L(c), rng_m, e, Color(1.0, 0.95, 0.85))
	if l:
		l.distance_fade_enabled = true
		l.distance_fade_begin = 40.0
		l.distance_fade_length = 10.0
		l.shadow_enabled = false
	bx(Vector3(0.9, 0.05, 0.25), c + Vector3(0, 0.06, 0), _m(Color(1, 0.98, 0.9), 0.3), false)

static func chair(c: Vector3, y: float, mat: Material, leg: Material) -> void:
	var f: = Vector3(sin(y), 0, cos(y))
	bx(Vector3(0.42, 0.05, 0.42), c + Vector3(0, 0.46, 0), mat, false, y)
	bx(Vector3(0.42, 0.45, 0.05), c - f * 0.19 + Vector3(0, 0.72, 0), mat, false, y)
	for sx in [-0.17, 0.17]:
		for sz in [-0.17, 0.17]:
			var r: = Vector3(sx, 0, sz).rotated(Vector3.UP, y)
			bx(Vector3(0.035, 0.45, 0.035), c + r + Vector3(0, 0.225, 0), leg, false)

## info: {"club": ci, ...} → world points'e yazılır, ClubHouses çalışma anında okur
static func build(w, ci: int, o: Vector3, yaw: float) -> void:
	_w = w
	_o = o
	_yaw = yaw
	var club: Dictionary = FootballClubs.CLUBS[ci]
	var kc: Color = club["ev"][0]
	var kc2: Color = club["ev"][1]
	var cm: = _m(kc, 0.55)
	var cm2: = _m(kc2, 0.55)
	var plaster: = _m(Color(0.93, 0.9, 0.84), 0.9)
	var inner: = _m(Color(0.95, 0.94, 0.9), 0.9)
	var tile: = _m(Color(0.78, 0.76, 0.72), 0.5)
	var wood: = _m(Color(0.45, 0.29, 0.16), 0.6)
	var dark: = _m(Color(0.13, 0.13, 0.14), 0.5)
	var metal: = _m(Color(0.7, 0.72, 0.74), 0.35, 0.6)
	var glass: = _m(Color(0.75, 0.88, 0.95, 0.14), 0.05)
	(glass as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var white: = _m(Color(0.97, 0.97, 0.96), 0.4)
	# ---------------------------------------------------------------- kabuk
	bx(Vector3(HW * 2 + 0.6, 0.18, HD * 2 + 0.6), Vector3(0, 0.09, 0), _m(Color(0.6, 0.6, 0.58), 0.9))        # temel
	bx(Vector3(HW * 2 - 0.1, 0.03, HD * 2 - 0.1), Vector3(0, 0.195, 0), tile, false)                               # zemin
	bx(Vector3(CW * 2 - 0.1, 0.035, HD * 2 - 0.2), Vector3(0, 0.2, 0), _m(Color(0.35, 0.36, 0.38), 0.6), false)   # koridor yolluğu
	# dış duvarlar (ön yüzde kapı + iki pencere)
	var WIN_Y: = 1.0
	wall_x(-HW, HW, HD, plaster, [[0.0, DOOR_W + 0.3], [-5.0, 2.0], [5.0, 2.0]])
	for wx in [-5.0, 5.0]:
		bx(Vector3(2.0, WIN_Y, T), Vector3(wx, WIN_Y * 0.5, HD), plaster)                       # pencere altı
		bx(Vector3(1.96, DOOR_H - WIN_Y - 0.05, 0.03), Vector3(wx, WIN_Y + (DOOR_H - WIN_Y) * 0.5, HD), glass, false)
		bx(Vector3(2.1, 0.07, 0.3), Vector3(wx, WIN_Y + 0.02, HD + 0.08), white, false)
	wall_x(-HW, HW, -HD, plaster)
	wall_z(-HD, HD, -HW, plaster)
	wall_z(-HD, HD, HW, plaster)
	# kulüp renginde süpürgelik bandı ve çatı korkuluğu
	for s in [-1.0, 1.0]:
		bx(Vector3(HW * 2 + 0.06, 0.6, 0.04), Vector3(0, 0.48, s * (HD + 0.09)), cm, false)
		bx(Vector3(0.04, 0.6, HD * 2 + 0.06), Vector3(s * (HW + 0.09), 0.48, 0), cm, false)
	bx(Vector3(HW * 2 + 0.4, 0.22, HD * 2 + 0.4), Vector3(0, H + 0.11, 0), _m(Color(0.55, 0.55, 0.53), 0.9))     # çatı döşemesi
	bx(Vector3(HW * 2 - 0.1, 0.02, HD * 2 - 0.1), Vector3(0, H - 0.01, 0), inner, false)                           # tavan
	for s in [-1.0, 1.0]:
		bx(Vector3(HW * 2 + 0.4, 0.45, 0.14), Vector3(0, H + 0.44, s * (HD + 0.13)), cm, false)
		bx(Vector3(0.14, 0.45, HD * 2 + 0.4), Vector3(s * (HW + 0.13), H + 0.44, 0), cm, false)
	bx(Vector3(HW * 2 + 0.44, 0.08, 0.16), Vector3(0, H + 0.7, HD + 0.13), cm2, false)
	# giriş saçağı, basamak, kapı kasası
	bx(Vector3(3.2, 0.12, 1.6), Vector3(0, 2.75, HD + 0.8), cm, false)
	for sx in [-1.45, 1.45]:
		bx(Vector3(0.12, 2.6, 0.12), Vector3(sx, 1.4, HD + 1.5), metal, false)
	bx(Vector3(2.0, 0.12, 1.2), Vector3(0, 0.06, HD + 0.75), _m(Color(0.6, 0.6, 0.58), 0.9), false)
	bx(Vector3(0.1, DOOR_H, 0.2), Vector3(-0.72, DOOR_H * 0.5, HD), wood, false)
	bx(Vector3(0.1, DOOR_H, 0.2), Vector3(0.72, DOOR_H * 0.5, HD), wood, false)
	bx(Vector3(1.55, 0.1, 0.2), Vector3(0, DOOR_H, HD), wood, false)
	# tabela ve arma
	bx(Vector3(6.2, 0.7, 0.06), Vector3(0, 2.95 + 0.25, HD + 0.12), cm, false)
	lbl("%s KULÜP EVİ" % club["kisa"], Vector3(0, 3.2, HD + 0.16), 34, Color(1, 1, 1), 0.0, 8)
	lbl("Kuruluş %d" % club["kurulus"], Vector3(0, 2.36, HD + 1.62), 18, kc2, 0.0, 6)
	for sx in [-3.6, 3.6]:
		var crest: = Sprite3D.new()
		crest.texture = load("res://assets/models/kulup/arma_%s.png" % club["id"])
		crest.pixel_size = 0.003
		crest.position = w.fp(L(Vector3(sx, 3.2, HD + 0.14)))
		crest.rotation.y = w.fyaw(_yaw)
		crest.visibility_range_end = 70.0
		w.geo_root.add_child(crest)
	# bayrak direği
	cyl(0.05, 6.0, Vector3(-HW - 1.2, 3.0, HD + 0.5), metal, true)
	bx(Vector3(1.4, 0.9, 0.02), Vector3(-HW - 0.48, 5.4, HD + 0.5), cm, false)
	bx(Vector3(1.4, 0.18, 0.025), Vector3(-HW - 0.48, 5.4, HD + 0.5), cm2, false)
	# ---------------------------------------------------------------- iç duvarlar
	# koridor duvarları: her odaya bir kapı
	wall_z(-HD, HD, -CW, inner, [[3.0, DOOR_W], [-3.5, DOOR_W]])                 # sol: kantin (ön), soyunma (arka)
	wall_z(-HD, HD, CW, inner, [[3.0, DOOR_W], [-4.6, DOOR_W], [-1.4, DOOR_W]])  # sağ: taktik (ön), antrenör/başkan (arka)
	wall_x(-HW, -CW, 0.0, inner)          # kantin | soyunma
	wall_x(CW, HW, 0.0, inner)            # taktik | ofisler
	wall_x(CW, HW, -3.0, inner)           # antrenör odası (arka) | başkan odası (orta)
	# oda tabelaları (koridora bakan)
	lbl("KANTİN", Vector3(-CW - 0.1, 2.5, 3.0), 22, kc, PI * 0.5)
	lbl("SOYUNMA ODASI", Vector3(-CW - 0.1, 2.5, -3.5), 22, kc, PI * 0.5)
	lbl("TAKTİK ODASI", Vector3(CW + 0.1, 2.5, 3.0), 22, kc, -PI * 0.5)
	lbl("KULÜP BAŞKANI", Vector3(CW + 0.1, 2.5, -1.4), 20, kc, -PI * 0.5)
	lbl("TEKNİK DİREKTÖR", Vector3(CW + 0.1, 2.5, -4.6), 20, kc, -PI * 0.5)
	# koridor: kupa vitrini ve takım fotoğrafları, kulüp renkleri
	bx(Vector3(CW * 2 - 0.2, 0.08, 0.4), Vector3(0, 2.0, -HD + 0.3), white, false)
	for k in 3:
		cyl(0.06, 0.32, Vector3(-0.5 + k * 0.5, 2.2, -HD + 0.3), _m(Color(0.9, 0.72, 0.2), 0.25, 0.9), false, 0.11)
	lbl("Şampiyonluklarımız", Vector3(0, 2.62, -HD + 0.1), 16, Color(0.25, 0.2, 0.15))
	for k in 3:
		bx(Vector3(0.8, 0.55, 0.03), Vector3(-CW + 0.1, 1.6, -0.8 + k * 1.1 - 2.0), dark, false, PI * 0.5)
		bx(Vector3(0.7, 0.45, 0.01), Vector3(-CW + 0.12, 1.6, -0.8 + k * 1.1 - 2.0), _m(kc.lerp(Color(0.3, 0.55, 0.3), 0.5), 0.6), false, PI * 0.5)
	light(Vector3(0, H - 0.04, 3.0), 5.0, 0.8)
	light(Vector3(0, H - 0.04, -3.0), 5.0, 0.8)
	var info: = {"club": ci, "o": o, "yaw": yaw}
	_kantin(info, cm, cm2, wood, dark, metal, glass, white)
	_soyunma(info, cm, cm2, wood, dark, metal, glass, white, kc, kc2)
	_taktik(info, cm, cm2, wood, dark, metal, white, kc, kc2)
	_ofisler(info, cm, cm2, wood, dark, metal, glass, white, club)
	info["kapi"] = L(Vector3(0, 0.1, HD + 1.0))
	if not w.points.has("kulup_evleri"):
		w.points["kulup_evleri"] = []
	(w.points["kulup_evleri"] as Array).append(info)

# ------------------------------------------------------------------ KANTİN (x -HW..-CW, z 0..HD)
static func _kantin(info: Dictionary, cm, cm2, wood, dark, metal, glass, white) -> void:
	var x0: = -HW
	var x1: = -CW
	# tezgâh: arka duvar boyunca (pencereye dik), camlı vitrin
	var cz: = 1.35
	bx(Vector3(4.6, 1.0, 0.6), Vector3(-5.6, 0.5 + 0.2, cz), wood)
	bx(Vector3(4.7, 0.05, 0.7), Vector3(-5.6, 1.225, cz), _m(Color(0.85, 0.83, 0.8), 0.25))
	bx(Vector3(4.62, 0.12, 0.62), Vector3(-5.6, 0.26, cz + 0.01), cm, false)
	bx(Vector3(2.0, 0.42, 0.5), Vector3(-6.5, 1.46, cz), glass, false)
	bx(Vector3(2.0, 0.03, 0.5), Vector3(-6.5, 1.67, cz), metal, false)
	# vitrinde tost, poğaça, simit (yemek modelleri)
	var fm: = {"kasarli_pogaca": Vector3(-7.1, 1.3, cz), "zeytinli_pogaca": Vector3(-6.5, 1.3, cz), "kiymali_borek": Vector3(-5.9, 1.3, cz)}
	for id in fm:
		ShopInteriors.food_model(_w, id, L(fm[id]), _yaw, 0.8)
	# kasa, semaver, çay bardakları
	bx(Vector3(0.36, 0.22, 0.3), Vector3(-4.1, 1.36, cz), dark, false)
	cyl(0.16, 0.5, Vector3(-4.8, 1.5, cz + 0.05), metal, false, 0.11)
	cyl(0.07, 0.14, Vector3(-4.8, 1.82, cz + 0.05), _m(Color(0.95, 0.95, 0.96), 0.2))
	for k in 5:
		cyl(0.025, 0.08, Vector3(-5.3 + k * 0.07, 1.29, cz + 0.2), _m(Color(0.65, 0.2, 0.08, 0.8), 0.1))
	# tezgâh arkası: buzdolabı (içecekler), raflar, menü panosu
	var fz: = 0.25
	bx(Vector3(0.85, 1.9, 0.6), Vector3(-8.4, 1.15, fz + 0.3), white)
	bx(Vector3(0.75, 1.6, 0.02), Vector3(-8.4, 1.2, fz + 0.61), glass, false)
	for r in 4:
		for k in 4:
			var cc: Color = [Color(0.85, 0.1, 0.1), Color(0.95, 0.95, 0.95), Color(0.15, 0.45, 0.85), Color(0.95, 0.6, 0.1)][(r + k) % 4]
			cyl(0.04, 0.2, Vector3(-8.68 + k * 0.18, 0.62 + r * 0.38, fz + 0.4), _m(cc, 0.3))
	for r in 2:
		bx(Vector3(2.2, 0.04, 0.32), Vector3(-6.2, 1.55 + r * 0.45, 0.25), wood, false)
		for k in 6:
			bx(Vector3(0.22, 0.28, 0.12), Vector3(-7.1 + k * 0.36, 1.71 + r * 0.45, 0.25), _m(Color.from_hsv(fmod(k * 0.17 + r * 0.4, 1.0), 0.7, 0.85), 0.5), false)
	bx(Vector3(2.4, 1.0, 0.04), Vector3(-6.0, 2.55, 0.12), dark, false)
	var menu: = "KANTİN\nÇay 5 ₺ · Tost · Simit · Poğaça\nAyran · Kola · Su · Cips · Çikolata"
	lbl(menu, Vector3(-6.0, 2.55, 0.15), 16, Color(1, 0.95, 0.75), 0.0, 4)
	# masalar: 3 masa × 4 sandalye
	var tops: = _m(Color(0.92, 0.92, 0.9), 0.4)
	for p in [Vector3(-7.0, 0.2, 4.4), Vector3(-4.6, 0.2, 4.4), Vector3(-2.4, 0.2, 2.6)]:
		bx(Vector3(1.0, 0.04, 1.0), p + Vector3(0, 0.74, 0), tops, true)
		bx(Vector3(0.08, 0.72, 0.08), p + Vector3(0, 0.37, 0), metal, false)
		bx(Vector3(0.5, 0.03, 0.5), p + Vector3(0, 0.015, 0), metal, false)
		for a in 4:
			var y: = a * PI * 0.5
			chair(p + Vector3(sin(y), 0, cos(y)) * -0.7, y, _m(Color(0.75, 0.1, 0.1) if a % 2 == 0 else Color(0.2, 0.2, 0.22), 0.5), metal)
		cyl(0.03, 0.09, p + Vector3(0.15, 0.81, 0.1), _m(Color(0.65, 0.2, 0.08, 0.8), 0.1))
	# duvarda televizyon (maç yayını) ve kulüp atkısı
	bx(Vector3(1.3, 0.75, 0.06), Vector3(-HW + 0.12, 2.2, 3.6), dark, false, PI * 0.5)
	bx(Vector3(1.2, 0.66, 0.01), Vector3(-HW + 0.16, 2.2, 3.6), _m(Color(0.2, 0.55, 0.25), 0.3), false, PI * 0.5)
	bx(Vector3(2.4, 0.18, 0.02), Vector3(-4.0, 2.6, HD - 0.1), cm, false)
	bx(Vector3(0.6, 0.18, 0.025), Vector3(-4.0, 2.6, HD - 0.1), cm2, false)
	light(Vector3(-5.0, H - 0.04, 3.2), 7.0, 1.1)
	info["kantinci"] = L(Vector3(-4.45, 0.2, 0.85))
	info["kantinci_yaw"] = _yaw
	info["kantin_tezgah"] = L(Vector3(-5.6, 1.0, cz + 0.75))
	info["kantin_masalar"] = [L(Vector3(-7.0, 0.2, 5.1)), L(Vector3(-4.6, 0.2, 3.7)), L(Vector3(-2.4, 0.2, 3.3))]

# ------------------------------------------------------------------ SOYUNMA ODASI (x -HW..-CW, z -HD..0)
static func _soyunma(info: Dictionary, cm, cm2, wood, dark, metal, glass, white, kc: Color, kc2: Color) -> void:
	# dolaplar: arka duvar boyunca 10 dolap, numaralı
	for k in 10:
		var x: = -8.55 + k * 0.62
		bx(Vector3(0.58, 1.95, 0.5), Vector3(x, 1.18, -HD + 0.35), cm)
		bx(Vector3(0.5, 0.02, 0.01), Vector3(x, 1.85, -HD + 0.605), dark, false)
		bx(Vector3(0.5, 0.02, 0.01), Vector3(x, 1.8, -HD + 0.605), dark, false)
		bx(Vector3(0.03, 0.14, 0.02), Vector3(x + 0.2, 1.2, -HD + 0.61), metal, false)
		lbl(str(k + 1), Vector3(x, 1.55, -HD + 0.615), 18, kc2, 0.0, 4)
	# karşı duvarda askılar ve formalar
	for k in 6:
		var x: = -8.2 + k * 0.95
		bx(Vector3(0.6, 0.03, 0.1), Vector3(x, 2.05, -0.2), metal, false)
		bx(Vector3(0.52, 0.62, 0.05), Vector3(x, 1.68, -0.25), _m(kc, 0.8), false)
		bx(Vector3(0.18, 0.2, 0.051), Vector3(x, 1.75, -0.25), _m(kc2, 0.8), false)
		lbl(str([1, 4, 5, 8, 10, 9][k]), Vector3(x, 1.62, -0.28), 22, kc2, PI, 4)
	# ortada uzun bank
	bx(Vector3(4.6, 0.06, 0.45), Vector3(-5.6, 0.66, -3.3), wood)
	for x in [-7.6, -5.6, -3.6]:
		bx(Vector3(0.08, 0.44, 0.38), Vector3(x, 0.42, -3.3), metal, false)
	# bankın üstünde çanta ve krampon, yerde top filesi
	bx(Vector3(0.5, 0.28, 0.25), Vector3(-6.6, 0.83, -3.3), _m(kc.darkened(0.3), 0.8), false)
	bx(Vector3(0.28, 0.1, 0.12), Vector3(-4.4, 0.74, -3.25), dark, false)
	for k in 3:
		cyl(0.11, 0.22, Vector3(-2.3 + (k % 2) * 0.2, 0.31 + (k / 2) * 0.2, -1.2 + k * 0.12), white)
	# duş bölmesi (sol ön köşe), fayans, duş başlıkları
	var tilew: = _m(Color(0.82, 0.9, 0.93), 0.25)
	bx(Vector3(0.04, 2.1, 2.2), Vector3(-7.3, 1.25, -1.7), tilew)
	bx(Vector3(1.7, 0.03, 2.2), Vector3(-8.15, 0.215, -1.7), tilew, false)
	for k in 2:
		bx(Vector3(0.04, 0.3, 0.04), Vector3(-HW + 0.2, 2.1, -2.3 + k * 1.2), metal, false)
		cyl(0.08, 0.04, Vector3(-HW + 0.35, 1.95, -2.3 + k * 1.2), metal)
	lbl("DUŞ", Vector3(-7.27, 2.0, -1.2), 18, Color(0.2, 0.35, 0.5), PI * 0.5, 2)
	# ayna ve lavabo (koridor duvarı tarafında)
	bx(Vector3(0.03, 0.8, 1.0), Vector3(-CW - 0.12, 1.6, -1.6), _m(Color(0.8, 0.88, 0.92), 0.02, 1.0), false)
	bx(Vector3(0.45, 0.15, 0.6), Vector3(-CW - 0.35, 0.95, -1.6), white)
	lbl("Kazanırsak hep beraber, kaybedersek hep beraber!", Vector3(-5.0, 2.65, -0.17), 15, kc, PI, 4)
	light(Vector3(-5.0, H - 0.04, -3.2), 7.0, 1.1)
	info["soyunma"] = L(Vector3(-5.6, 0.2, -2.4))

# ------------------------------------------------------------------ TAKTİK ODASI (x CW..HW, z 0..HD)
static func _taktik(info: Dictionary, cm, cm2, wood, dark, metal, white, kc: Color, kc2: Color) -> void:
	# taktik tahtası: dış (sağ) duvarda — çizili saha, diziliş ve oklar
	var bxw: = HW - 0.1
	bx(Vector3(0.06, 1.5, 2.8), Vector3(bxw, 1.65, 3.2), white, false)
	bx(Vector3(0.07, 1.6, 0.05), Vector3(bxw, 1.65, 1.78), metal, false)
	bx(Vector3(0.07, 1.6, 0.05), Vector3(bxw, 1.65, 4.62), metal, false)
	var pf: = bxw - 0.04
	bx(Vector3(0.01, 1.2, 2.4), Vector3(pf, 1.65, 3.2), _m(Color(0.25, 0.55, 0.28), 0.8), false)
	var ln: = _m(Color(1, 1, 1), 0.6)
	bx(Vector3(0.012, 0.025, 2.4), Vector3(pf - 0.003, 2.25, 3.2), ln, false)
	bx(Vector3(0.012, 0.025, 2.4), Vector3(pf - 0.003, 1.05, 3.2), ln, false)
	bx(Vector3(0.012, 1.2, 0.025), Vector3(pf - 0.003, 1.65, 3.2), ln, false)
	bx(Vector3(0.012, 1.2, 0.025), Vector3(pf - 0.003, 1.65, 2.0), ln, false)
	bx(Vector3(0.012, 1.2, 0.025), Vector3(pf - 0.003, 1.65, 4.4), ln, false)
	bx(Vector3(0.012, 0.5, 0.025), Vector3(pf - 0.003, 1.65, 2.35), ln, false)
	bx(Vector3(0.012, 0.5, 0.025), Vector3(pf - 0.003, 1.65, 4.05), ln, false)
	# 4-4-2 dizilişi: kulüp renginde puanlar (bizim yarı), siyah çarpılar (rakip)
	var dots: = [[0.0, 2.15], [-0.4, 2.5], [-0.13, 2.5], [0.13, 2.5], [0.4, 2.5], [-0.4, 2.9], [-0.13, 2.85], [0.13, 2.85], [0.4, 2.9], [-0.15, 3.15], [0.15, 3.15]]
	for dd in dots:
		cyl(0.045, 0.012, Vector3(pf - 0.008, 1.65 + float(dd[0]), float(dd[1])), _m(kc, 0.5))
	for dd in [[-0.3, 3.6], [0.0, 3.5], [0.3, 3.6], [-0.15, 3.9], [0.15, 3.9]]:
		bx(Vector3(0.01, 0.07, 0.015), Vector3(pf - 0.008, 1.65 + float(dd[0]), float(dd[1])), dark, false, 0.0)
	# oklar (pas çizgileri)
	var ar: = _m(Color(0.95, 0.85, 0.1), 0.5)
	bx(Vector3(0.012, 0.02, 0.45), Vector3(pf - 0.01, 1.3, 3.1), ar, false)
	bx(Vector3(0.012, 0.02, 0.45), Vector3(pf - 0.01, 2.0, 3.1), ar, false)
	lbl("MAÇ PLANI: 4-4-2 · KANATLARDAN BİNDİR · ÖNDE BASKI", Vector3(bxw - 0.05, 2.55, 3.2), 14, kc, -PI * 0.5, 4)
	# sandalye sıraları (tahtaya bakar) ve hoca kürsüsü
	for r in 3:
		for k in 4:
			chair(Vector3(3.2 + r * 1.0, 0.2, 1.6 + k * 1.05), PI * 0.5, _m(kc if (r + k) % 2 == 0 else Color(0.2, 0.2, 0.22), 0.6), metal)
	bx(Vector3(0.6, 1.0, 0.5), Vector3(7.4, 0.7, 5.3), wood)
	bx(Vector3(0.65, 0.05, 0.55), Vector3(7.4, 1.22, 5.3), dark, false)
	# televizyon (maç videoları) ön duvarda
	bx(Vector3(1.6, 0.9, 0.06), Vector3(5.0, 2.2, HD - 0.12), dark, false)
	bx(Vector3(1.5, 0.8, 0.01), Vector3(5.0, 2.2, HD - 0.155), _m(Color(0.15, 0.3, 0.5), 0.3), false)
	# masa üstünde konilier ve top
	bx(Vector3(1.4, 0.05, 0.7), Vector3(2.4, 0.95, 5.4), wood)
	bx(Vector3(0.06, 0.75, 0.6), Vector3(1.8, 0.575, 5.4), wood, false)
	bx(Vector3(0.06, 0.75, 0.6), Vector3(3.0, 0.575, 5.4), wood, false)
	for k in 4:
		cyl(0.06, 0.2, Vector3(1.95 + k * 0.16, 1.08, 5.3), _m(Color(1.0, 0.45, 0.05), 0.6), false, 0.01)
	cyl(0.11, 0.22, Vector3(2.8, 1.09, 5.5), white)
	light(Vector3(5.2, H - 0.04, 3.2), 7.0, 1.15)
	info["taktik_tahta"] = L(Vector3(bxw - 1.0, 1.0, 3.2))
	info["taktik_hoca"] = L(Vector3(7.6, 0.2, 2.2))
	info["taktik_hoca_yaw"] = _yaw - PI * 0.5

# ------------------------------------------------------------------ BAŞKAN (x CW..HW, z -3..0) ve TEKNİK DİREKTÖR (z -HD..-3)
static func _ofisler(info: Dictionary, cm, cm2, wood, dark, metal, glass, white, club: Dictionary) -> void:
	var kc: Color = club["ev"][0]
	var leather: = _m(Color(0.25, 0.14, 0.08), 0.45)
	# başkan odası: büyük ceviz masa (kapıya bakar), deri koltuk, misafir koltukları
	bx(Vector3(0.9, 0.78, 1.8), Vector3(6.6, 0.59, -1.5), wood)
	bx(Vector3(1.0, 0.05, 1.95), Vector3(6.6, 1.0, -1.5), _m(Color(0.32, 0.19, 0.1), 0.35))
	bx(Vector3(0.6, 0.6, 0.6), Vector3(7.6, 0.5, -1.5), leather, false)
	bx(Vector3(0.15, 0.85, 0.6), Vector3(7.95, 1.1, -1.5), leather, false)
	for z in [-2.0, -1.0]:
		chair(Vector3(5.5, 0.2, z), -PI * 0.5, leather, metal)
	bx(Vector3(0.28, 0.2, 0.02), Vector3(6.55, 1.13, -1.85), dark, false)           # isimlik
	lbl("BAŞKAN", Vector3(6.15, 1.13, -1.5), 12, Color(0.95, 0.85, 0.5), -PI * 0.5, 2)
	# kupa dolabı (arka duvar ön yüzü = z -3 duvarı başkan tarafı)
	# dolap gövdesi: arka, yanlar, üst ve alt (önü camlı)
	bx(Vector3(2.2, 2.0, 0.04), Vector3(4.2, 1.2, -2.9), wood)
	for sx in [-1.08, 1.08]:
		bx(Vector3(0.04, 2.0, 0.45), Vector3(4.2 + sx, 1.2, -2.7), wood)
	bx(Vector3(2.2, 0.06, 0.45), Vector3(4.2, 2.17, -2.7), wood, false)
	bx(Vector3(2.2, 0.3, 0.45), Vector3(4.2, 0.35, -2.7), wood, false)
	bx(Vector3(2.0, 1.7, 0.02), Vector3(4.2, 1.25, -2.47), glass, false)
	bx(Vector3(1.96, 1.66, 0.02), Vector3(4.2, 1.25, -2.87), _m(Color(0.55, 0.08, 0.08) if kc.r > 0.5 else kc.darkened(0.2), 0.8), false)   # dolap içi kadife
	var gold: = _m(Color(0.92, 0.74, 0.22), 0.22, 0.95)
	for r in 3:
		bx(Vector3(2.0, 0.03, 0.4), Vector3(4.2, 0.55 + r * 0.55, -2.7), glass, false)
		for k in 4:
			cyl(0.05 + (k % 2) * 0.02, 0.28, Vector3(3.5 + k * 0.45, 0.72 + r * 0.55, -2.7), gold, false, 0.1)
	# arma çerçevesi ve kulüp bayrağı
	var crest: = Sprite3D.new()
	crest.texture = load("res://assets/models/kulup/arma_%s.png" % club["id"])
	crest.pixel_size = 0.0022
	crest.position = _w.fp(L(Vector3(HW - 0.12, 1.95, -1.5)))
	crest.rotation.y = _w.fyaw(_yaw - PI * 0.5)
	_w.geo_root.add_child(crest)
	bx(Vector3(0.04, 1.0, 1.0), Vector3(HW - 0.1, 1.95, -1.5), _m(Color(0.85, 0.75, 0.4), 0.3, 0.6), false)
	cyl(0.025, 2.2, Vector3(HW - 0.4, 1.3, -0.4), metal)
	bx(Vector3(0.02, 0.8, 0.9), Vector3(HW - 0.4, 2.0, -0.82), _m(kc, 0.8), false)
	lbl("%s\nKuruluş %d" % [club["ad"], club["kurulus"]], Vector3(CW + 0.12, 2.0, -1.5), 14, kc, PI * 0.5, 4)
	light(Vector3(5.0, H - 0.04, -1.5), 5.5, 1.0)
	info["baskan"] = L(Vector3(7.5, 0.2, -1.5))
	info["baskan_yaw"] = _yaw - PI * 0.5
	# teknik direktör odası: masa, dizüstü bilgisayar, küçük taktik tahtası, raflarda top ve koniler
	bx(Vector3(1.6, 0.76, 0.8), Vector3(5.6, 0.58, -5.6), wood)
	bx(Vector3(1.7, 0.05, 0.85), Vector3(5.6, 0.985, -5.6), dark, false)
	bx(Vector3(0.36, 0.02, 0.26), Vector3(5.4, 1.02, -5.55), metal, false)
	bx(Vector3(0.36, 0.24, 0.02), Vector3(5.4, 1.14, -5.7), dark, false, 0.0)
	bx(Vector3(0.34, 0.2, 0.005), Vector3(5.4, 1.14, -5.685), _m(Color(0.25, 0.55, 0.3), 0.3), false)
	chair(Vector3(5.6, 0.2, -6.1), 0.0, leather, metal)
	chair(Vector3(5.6, 0.2, -4.7), PI, _m(kc, 0.6), metal)
	bx(Vector3(0.05, 1.0, 1.6), Vector3(HW - 0.1, 1.7, -4.6), white, false)
	bx(Vector3(0.01, 0.8, 1.4), Vector3(HW - 0.13, 1.7, -4.6), _m(Color(0.25, 0.55, 0.28), 0.8), false)
	for k in 5:
		cyl(0.03, 0.01, Vector3(HW - 0.14, 1.5 + (k % 2) * 0.3, -5.1 + k * 0.25), _m(kc, 0.5))
	bx(Vector3(0.4, 1.8, 1.4), Vector3(CW + 0.35, 1.1, -5.5), wood)
	for r in 3:
		cyl(0.1, 0.2, Vector3(CW + 0.35, 0.5 + r * 0.6, -5.8), white)
		cyl(0.06, 0.18, Vector3(CW + 0.35, 0.5 + r * 0.6, -5.3), _m(Color(1.0, 0.45, 0.05), 0.6), false, 0.01)
	light(Vector3(5.0, H - 0.04, -4.8), 5.5, 1.0)
	info["td"] = L(Vector3(5.6, 0.2, -6.15))
	info["td_yaw"] = _yaw
