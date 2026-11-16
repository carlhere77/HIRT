extends RefCounted
class_name BusinessDecor
## v0.40.0: oyuncunun kurabildiği işletmelerin iç dekoru (oyunda başka yerde olmayan türler).
## v0.41.0: süpermarket baştan — reyon reyon gerçek ürünler (şişe, kutu, konserve, cips, ekmek, meyve kasaları),
## soğutucu dolaplar, şarküteri vitrini, fırın köşesi, kasa bantları ve POS ekranları, tavandan sarkan reyon
## tabelaları, fiyat etiketleri, sepet ve arabalar, güvenlik aynası/kamera; seviye arttıkça dondurucu adası,
## promosyon standı ve self-servis kasa eklenir.
## ShopInteriors._theme buradan çağırır; oda 10 x 8 m, tezgâh arka duvarın önünde (z = -HD + 1.9), kapı +z'de.

const HW := 5.0
const HD := 4.0
const H := 3.2

static var level: int = 1
static var camera: bool = false

static func _m(c: Color, r: float = 0.6, met: float = 0.0) -> Material:
	return Tex.color_mat(c, r, met)

static func theme(w, o: Vector3, kind: String, fy: float, i: int) -> void:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 7700 + i
	match kind:
		"supermarket": _supermarket(w, o, fy, i, rng)
		"yedekparca": _yedek(w, o, fy, rng)
		"eticaret": _depo(w, o, fy, rng)
		"kitapci": _kitapci(w, o, fy, rng)
		"oyuncak": _oyuncak(w, o, fy, rng)
		"petshop": _petshop(w, o, fy, rng)
		"elektronik": _elektronik(w, o, fy, rng)
	_common(w, o, fy, kind)

## her işletmede: güvenlik aynası, kamera (alındıysa), yangın tüpü, çöp kovası, kapı paspası, "AÇIK" saatleri
static func _common(w, o: Vector3, fy: float, kind: String) -> void:
	w.sphere(0.18, o + Vector3(-HW + 0.3, H - 0.3, -HD + 0.3), _m(Color(0.8, 0.82, 0.85), 0.05, 1.0))
	if camera:
		for cp in [Vector3(HW - 0.25, H - 0.25, -HD + 0.25), Vector3(-HW + 0.25, H - 0.25, HD - 0.25)]:
			w.box(Vector3(0.12, 0.12, 0.22), o + cp, _m(Color(0.95, 0.95, 0.95), 0.4), false)
			w.box(Vector3(0.03, 0.03, 0.03), o + cp + Vector3(0, -0.02, 0.13 * (1.0 if cp.z < 0 else -1.0)), Tex.emissive_mat(Color(1, 0.1, 0.1), 2.0), false)
	w.cylinder(0.09, 0.5, o + Vector3(HW - 0.2, 0.25 + fy, -HD + 0.5), _m(Color(0.85, 0.1, 0.08), 0.4, 0.3), false)
	w.cylinder(0.2, 0.55, o + Vector3(-HW + 0.3, 0.28 + fy, HD - 0.5), _m(Color(0.25, 0.27, 0.3), 0.6, 0.3), false)
	w.box(Vector3(1.4, 0.015, 0.8), o + Vector3(0, 0.008 + fy, HD - 0.55), _m(Color(0.18, 0.17, 0.16), 0.95), false)

# ------------------------------------------------------------------ ürün yardımcıları
## kutu ürün (makarna, deterjan, bisküvi): dikey kutu + etiket bandı
static func _box_item(w, p: Vector3, size: Vector3, col: Color, label_col: Color = Color(1, 1, 1)) -> void:
	w.box(size, p + Vector3(0, size.y * 0.5, 0), _m(col, 0.55), false)
	w.box(Vector3(size.x * 0.8, size.y * 0.3, 0.005), p + Vector3(0, size.y * 0.55, size.z * 0.5 + 0.003), _m(label_col, 0.6), false)

## şişe (su, gazoz, süt): gövde + boyun + kapak
static func _bottle(w, p: Vector3, h: float, r: float, col: Color, cap: Color) -> void:
	w.cylinder(r, h * 0.72, p + Vector3(0, h * 0.36, 0), _m(col, 0.15, 0.1), false)
	w.cylinder(r * 0.55, h * 0.2, p + Vector3(0, h * 0.82, 0), _m(col, 0.15, 0.1), false)
	w.cylinder(r * 0.5, h * 0.08, p + Vector3(0, h * 0.96, 0), _m(cap, 0.5), false)

## konserve / kutu içecek
static func _can(w, p: Vector3, h: float, r: float, col: Color) -> void:
	w.cylinder(r, h, p + Vector3(0, h * 0.5, 0), _m(col, 0.35, 0.6), false)
	w.cylinder(r * 0.98, 0.006, p + Vector3(0, h + 0.003, 0), _m(Color(0.8, 0.8, 0.82), 0.25, 0.9), false)

## cips / çerez poşeti: hafif eğik ince kutu
static func _bag(w, p: Vector3, col: Color, yaw: float) -> void:
	w.box(Vector3(0.16, 0.26, 0.05), p + Vector3(0, 0.13, 0), _m(col, 0.4, 0.2), false, yaw)

## kavanoz: cam gövde + metal kapak
static func _jar(w, p: Vector3, col: Color) -> void:
	w.cylinder(0.05, 0.13, p + Vector3(0, 0.065, 0), _m(col, 0.1), false)
	w.cylinder(0.052, 0.025, p + Vector3(0, 0.142, 0), _m(Color(0.85, 0.75, 0.3), 0.4, 0.7), false)

## raf kenarı fiyat etiketi şeridi (beyaz) ve ara sıra kırmızı indirim etiketi
static func _price_strip(w, p: Vector3, length: float, along_x: bool, rng: RandomNumberGenerator) -> void:
	var sz: = Vector3(length, 0.035, 0.008) if along_x else Vector3(0.008, 0.035, length)
	w.box(sz, p, _m(Color(0.97, 0.97, 0.95), 0.7), false)
	var n: = int(length / 0.5)
	for k in n:
		if rng.randf() < 0.3:
			var off: = -length * 0.5 + 0.25 + k * 0.5
			var tp: = p + (Vector3(off, 0.035, 0.004) if along_x else Vector3(0.004, 0.035, off))
			w.box(Vector3(0.1, 0.07, 0.006) if along_x else Vector3(0.006, 0.07, 0.1), tp, _m(Color(0.9, 0.1, 0.08), 0.6), false)

## bölüm ürünleri: shelf satırı boyunca (uzunluk L, z ekseninde) belirli tipte ürün dizer
static func _fill_shelf(w, start: Vector3, length: float, kind: String, rng: RandomNumberGenerator, side: float) -> void:
	var z: = 0.0
	var pal: = {
		"gida": [Color(0.15, 0.4, 0.8), Color(0.9, 0.75, 0.1), Color(0.8, 0.15, 0.1), Color(0.95, 0.95, 0.9), Color(0.2, 0.6, 0.3)],
		"konserve": [Color(0.85, 0.2, 0.15), Color(0.25, 0.55, 0.25), Color(0.9, 0.7, 0.2), Color(0.75, 0.75, 0.78)],
		"icecek": [Color(0.2, 0.5, 0.9, 0.85), Color(0.95, 0.5, 0.1, 0.85), Color(0.3, 0.8, 0.35, 0.85), Color(0.9, 0.9, 0.95, 0.75)],
		"kola": [Color(0.8, 0.08, 0.08), Color(0.1, 0.1, 0.4), Color(0.95, 0.6, 0.1), Color(0.3, 0.3, 0.3)],
		"temizlik": [Color(0.1, 0.5, 0.9), Color(0.95, 0.95, 0.95), Color(0.2, 0.75, 0.4), Color(0.95, 0.4, 0.6), Color(0.95, 0.85, 0.2)],
		"cips": [Color(0.95, 0.75, 0.1), Color(0.85, 0.15, 0.1), Color(0.2, 0.6, 0.2), Color(0.95, 0.5, 0.1), Color(0.5, 0.2, 0.6)],
		"kavanoz": [Color(0.75, 0.15, 0.1, 0.9), Color(0.9, 0.6, 0.15, 0.9), Color(0.5, 0.7, 0.2, 0.9), Color(0.95, 0.9, 0.7, 0.9)],
		"sut": [Color(0.95, 0.96, 0.98), Color(0.9, 0.93, 0.98), Color(0.98, 0.95, 0.9)],
	}
	var cols: Array = pal.get(kind, pal["gida"])
	while z < length - 0.08:
		var c: Color = cols[rng.randi() % cols.size()]
		var p: = start + Vector3(0, 0, z)
		match kind:
			"gida":
				var sz: = Vector3(rng.randf_range(0.1, 0.16), rng.randf_range(0.18, 0.3), 0.07)
				_box_item(w, p + Vector3(0, 0, sz.x * 0.5), Vector3(0.07, sz.y, sz.x), c)
				z += sz.x + 0.02
			"konserve":
				_can(w, p + Vector3(0, 0, 0.045), 0.11, 0.04, c)
				z += 0.095
			"icecek":
				_bottle(w, p + Vector3(0, 0, 0.05), rng.randf_range(0.24, 0.32), 0.04, c, Color(0.2, 0.3, 0.8) if c.b > 0.7 else Color(0.9, 0.9, 0.9))
				z += 0.11
			"kola":
				_can(w, p + Vector3(0, 0, 0.035), 0.12, 0.03, c)
				z += 0.075
			"temizlik":
				var hgt: = rng.randf_range(0.22, 0.32)
				w.box(Vector3(0.08, hgt, 0.11), p + Vector3(0, hgt * 0.5, 0.06), _m(c, 0.35), false)
				w.cylinder(0.02, 0.05, p + Vector3(0, hgt + 0.025, 0.06), _m(c.darkened(0.3), 0.4), false)
				z += 0.13
			"cips":
				_bag(w, p + Vector3(0, 0, 0.1), c, side * rng.randf_range(-0.25, 0.25) + PI * 0.5)
				z += 0.2
			"kavanoz":
				_jar(w, p + Vector3(0, 0, 0.055), c)
				z += 0.12
			"sut":
				w.box(Vector3(0.07, 0.2, 0.07), p + Vector3(0, 0.1, 0.045), _m(c, 0.5), false)
				w.box(Vector3(0.07, 0.03, 0.005), p + Vector3(0, 0.14, 0.083), _m([Color(0.1, 0.4, 0.8), Color(0.8, 0.1, 0.1), Color(0.2, 0.6, 0.2)][rng.randi() % 3], 0.5), false)
				z += 0.09
			_:
				z += 0.2

## iki yüzlü market gondolu (z ekseni boyunca). sections: [sol yüz tipi, sağ yüz tipi]
static func _gondola(w, p: Vector3, length: float, sections: Array, rng: RandomNumberGenerator) -> void:
	var metal: = _m(Color(0.88, 0.89, 0.9), 0.35, 0.5)
	var base: = _m(Color(0.35, 0.36, 0.38), 0.6, 0.4)
	w.box(Vector3(0.9, 0.12, length), p + Vector3(0, 0.06, 0), base)
	w.box(Vector3(0.08, 1.75, length), p + Vector3(0, 0.95, 0), metal)
	ShopInteriors._collider_box(w, Vector3(0.9, 1.8, length), p + Vector3(0, 0.9, 0))
	for lv in 4:
		var y: = 0.3 + lv * 0.4
		w.box(Vector3(0.88, 0.025, length), p + Vector3(0, y, 0), metal, false)
		for side in [-1.0, 1.0]:
			var kind: String = sections[0 if side < 0 else 1]
			_fill_shelf(w, p + Vector3(side * 0.26, y + 0.013, -length * 0.5 + 0.04), length - 0.08, kind, rng, side)
			_price_strip(w, p + Vector3(side * 0.44, y - 0.02, 0), length, false, rng)
	# gondol başı: üst kenar şerit ve raf sonu tabelası
	w.box(Vector3(0.92, 0.1, length + 0.02), p + Vector3(0, 1.85, 0), _m(Color(0.85, 0.15, 0.12), 0.5), false)

## tavandan sarkan reyon tabelası
static func _hang_sign(w, p: Vector3, text: String, col: Color, yaw: float = 0.0) -> void:
	for sx in [-0.5, 0.5]:
		w.cylinder(0.008, 0.35, p + Vector3(sx, H - 0.18, 0), _m(Color(0.6, 0.6, 0.62), 0.4, 0.8), false)
	w.box(Vector3(1.3, 0.32, 0.03), p + Vector3(0, H - 0.5, 0), _m(col, 0.5), false, yaw)
	w.label(text, p + Vector3(0, H - 0.5, 0.02), 22, Color.WHITE, yaw, 2)
	w.label(text, p + Vector3(0, H - 0.5, -0.02), 22, Color.WHITE, yaw + PI, 2)

## dik soğutucu dolap (cam kapılı), içinde ürünler
static func _cooler(w, p: Vector3, kind: String, rng: RandomNumberGenerator) -> void:
	var body: = _m(Color(0.9, 0.91, 0.93), 0.3, 0.4)
	w.box(Vector3(0.75, 2.1, 1.1), p + Vector3(0, 1.05, 0), body)
	w.box(Vector3(0.7, 1.9, 1.0), p + Vector3(0.05, 1.1, 0), Tex.emissive_mat(Color(0.82, 0.93, 1.0), 0.55), false)
	for lv in 4:
		var y: = 0.35 + lv * 0.42
		w.box(Vector3(0.55, 0.02, 0.95), p + Vector3(0.08, y, 0), _m(Color(0.75, 0.77, 0.8), 0.3, 0.6), false)
		_fill_shelf(w, p + Vector3(0.2, y + 0.01, -0.46), 0.92, kind, rng, 1.0)
	w.box(Vector3(0.02, 1.9, 1.0), p + Vector3(0.385, 1.1, 0), _m(Color(0.75, 0.88, 0.95, 0.25), 0.05, 0.4), false)
	w.box(Vector3(0.03, 1.9, 0.04), p + Vector3(0.39, 1.1, 0.49), _m(Color(0.2, 0.2, 0.22), 0.4, 0.6), false)
	w.box(Vector3(0.03, 0.3, 0.03), p + Vector3(0.41, 1.1, 0.4), _m(Color(0.2, 0.2, 0.22), 0.4, 0.6), false)
	w.box(Vector3(0.75, 0.25, 1.1), p + Vector3(0, 2.2, 0), _m(Color(0.15, 0.4, 0.75), 0.5), false)

## yatay dondurucu adası (seviye 2+)
static func _freezer_island(w, p: Vector3, rng: RandomNumberGenerator) -> void:
	w.box(Vector3(2.2, 0.85, 0.9), p + Vector3(0, 0.425, 0), _m(Color(0.93, 0.94, 0.96), 0.3, 0.4))
	w.box(Vector3(2.1, 0.02, 0.8), p + Vector3(0, 0.86, 0), _m(Color(0.8, 0.9, 0.98, 0.5), 0.05, 0.3), false)
	for k in 10:
		w.box(Vector3(0.18, 0.08, 0.26), p + Vector3(-0.9 + (k % 5) * 0.42, 0.74, -0.2 + (k / 5) * 0.4), _m([Color(0.95, 0.95, 0.95), Color(0.3, 0.6, 0.9), Color(0.9, 0.3, 0.3), Color(0.95, 0.75, 0.2)][rng.randi() % 4], 0.5), false)
	w.label("DONDURULMUŞ", p + Vector3(0, 0.6, 0.46), 16, Color(0.1, 0.35, 0.7), 0.0, 1)

## kasa bandı: tezgâh, konveyör, POS ekranı, kasiyer koltuğu, poşet askısı, numara tabelası
static func _checkout(w, p: Vector3, n: int, fy: float) -> void:
	var dark: = _m(Color(0.15, 0.15, 0.17), 0.5)
	w.box(Vector3(1.9, 0.9, 0.7), p + Vector3(0, 0.45, 0), _m(Color(0.82, 0.83, 0.85), 0.4, 0.3))
	w.box(Vector3(1.1, 0.02, 0.5), p + Vector3(-0.3, 0.92, 0), _m(Color(0.1, 0.1, 0.1), 0.8), false)   # bant
	w.box(Vector3(0.02, 0.1, 0.5), p + Vector3(0.28, 0.97, 0), dark, false)   # ayraç
	w.box(Vector3(0.35, 0.28, 0.04), p + Vector3(0.65, 1.3, -0.2), dark, false)   # POS ekranı
	w.box(Vector3(0.3, 0.22, 0.01), p + Vector3(0.65, 1.3, -0.175), Tex.emissive_mat(Color(0.4, 0.8, 1.0), 0.9), false)
	w.box(Vector3(0.04, 0.35, 0.04), p + Vector3(0.65, 1.0, -0.2), dark, false)
	w.box(Vector3(0.3, 0.12, 0.3), p + Vector3(0.65, 0.96, 0.1), dark, false)   # kasa çekmecesi
	w.box(Vector3(0.14, 0.09, 0.07), p + Vector3(0.35, 0.95, -0.22), _m(Color(0.9, 0.9, 0.92), 0.4), false)   # kart cihazı
	w.cylinder(0.22, 0.05, p + Vector3(0.65, 0.5 + fy, 0.75), dark, false)   # koltuk
	w.cylinder(0.03, 0.45, p + Vector3(0.65, 0.25 + fy, 0.75), dark, false)
	w.box(Vector3(0.4, 0.35, 0.05), p + Vector3(0.65, 0.8 + fy, 0.95), dark, false)
	w.cylinder(0.012, 1.6, p + Vector3(0.9, 0.8 + fy, 0.0), _m(Color(0.6, 0.6, 0.62), 0.3, 0.8), false)
	w.box(Vector3(0.26, 0.26, 0.02), p + Vector3(0.9, 1.75, 0.0), Tex.emissive_mat(Color(0.2, 0.75, 0.3), 1.0), false)
	w.label(str(n), p + Vector3(0.9, 1.75, 0.02), 28, Color.WHITE, 0.0, 2)
	for k in 3:
		w.box(Vector3(0.1, 0.25, 0.01), p + Vector3(-0.9, 0.85 + k * 0.02, 0.2 + k * 0.03), _m(Color(0.95, 0.95, 0.95, 0.9), 0.3), false)   # poşetler
	ShopInteriors._collider_box(w, Vector3(1.9, 1.0, 0.7), p + Vector3(0, 0.5, 0))

## manav tezgâhı: eğik kasalarda meyve-sebze
static func _produce(w, p: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	var wood: = _m(Color(0.6, 0.42, 0.25), 0.8)
	w.box(Vector3(2.6, 0.75, 1.1), p + Vector3(0, 0.375 + fy, 0), _m(Color(0.25, 0.45, 0.25), 0.7))
	var fruits: = [Color(0.85, 0.1, 0.1), Color(0.95, 0.6, 0.1), Color(0.95, 0.85, 0.2), Color(0.3, 0.7, 0.2), Color(0.55, 0.2, 0.5), Color(0.9, 0.4, 0.3)]
	for k in 6:
		var cp: = p + Vector3(-1.05 + (k % 3) * 1.05, 0.78 + fy, -0.3 + (k / 3) * 0.6)
		w.box(Vector3(0.9, 0.18, 0.5), cp, wood, false)
		var fc: Color = fruits[k]
		for f in 12:
			var r: = 0.045 + rng.randf() * 0.02
			w.sphere(r, cp + Vector3(-0.35 + (f % 4) * 0.23 + rng.randf_range(-0.03, 0.03), 0.1 + r + (f / 4) * 0.015, -0.14 + (f / 4) * 0.14), _m(fc, 0.45))
		w.box(Vector3(0.18, 0.1, 0.005), cp + Vector3(0, 0.2, 0.26), _m(Color(0.1, 0.1, 0.1), 0.6), false)
		w.label("%d ₺" % [15 + k * 5], cp + Vector3(0, 0.2, 0.27), 10, Color(0.98, 0.9, 0.2), 0.0, 1)
	w.cylinder(0.06, 1.0, p + Vector3(-1.2, 1.25 + fy, 0.5), _m(Color(0.6, 0.6, 0.62), 0.3, 0.8), false)
	w.box(Vector3(0.3, 0.3, 0.2), p + Vector3(-1.2, 1.9 + fy, 0.5), _m(Color(0.9, 0.9, 0.92), 0.4), false)   # terazi
	w.label("MANAV", p + Vector3(0, 1.05 + fy, 0.56), 18, Color(0.95, 0.95, 0.9), 0.0, 1)

## şarküteri vitrini: cam, içinde peynir kalıpları, sucuk, zeytin kapları
static func _deli(w, p: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	w.box(Vector3(2.4, 0.9, 0.8), p + Vector3(0, 0.45 + fy, 0), _m(Color(0.93, 0.93, 0.93), 0.4))
	w.box(Vector3(2.4, 0.5, 0.8), p + Vector3(0, 1.15 + fy, 0), _m(Color(0.8, 0.9, 0.95, 0.3), 0.05, 0.3), false)
	w.box(Vector3(2.3, 0.02, 0.7), p + Vector3(0, 0.92 + fy, 0), Tex.emissive_mat(Color(0.95, 0.9, 0.85), 0.5), false)
	for k in 5:
		var cp: = p + Vector3(-0.95 + k * 0.48, 0.93 + fy, 0.05)
		match k % 3:
			0: w.box(Vector3(0.3, 0.14, 0.3), cp + Vector3(0, 0.07, 0), _m(Color(0.98, 0.97, 0.9), 0.5), false)   # peynir
			1:
				for s in 3:
					w.cylinder(0.035, 0.32, cp + Vector3(-0.08 + s * 0.08, 0.035, 0), _m(Color(0.5, 0.12, 0.1), 0.6), false)   # sucuk
			2:
				w.cylinder(0.14, 0.1, cp + Vector3(0, 0.05, 0), _m(Color(0.9, 0.9, 0.92), 0.4), false)   # zeytin kabı
				for s in 8:
					w.sphere(0.018, cp + Vector3(cos(s) * 0.08, 0.11, sin(s) * 0.08), _m(Color(0.1, 0.1, 0.08), 0.4))
	w.label("ŞARKÜTERİ", p + Vector3(0, 0.6 + fy, 0.41), 18, Color(0.5, 0.12, 0.1), 0.0, 1)
	ShopInteriors._collider_box(w, Vector3(2.4, 1.4, 0.8), p + Vector3(0, 0.7, 0))

## fırın köşesi: ekmek rafı, somunlar, simitler, poğaça tepsisi
static func _bakery(w, p: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	var wood: = _m(Color(0.55, 0.38, 0.2), 0.8)
	w.box(Vector3(0.6, 2.0, 1.8), p + Vector3(0, 1.0 + fy, 0), wood)
	for lv in 4:
		var y: = 0.45 + lv * 0.45 + fy
		for k in 7:
			var bp: = p + Vector3(0.1, y, -0.75 + k * 0.25)
			if lv == 3:
				w.cylinder(0.09, 0.03, bp, _m(Color(0.75, 0.5, 0.25), 0.8), false)   # simit
				w.cylinder(0.035, 0.035, bp, wood, false)
			elif lv == 2:
				w.sphere(0.07, bp + Vector3(0, 0.05, 0), _m(Color(0.85, 0.65, 0.35), 0.8))   # poğaça
			else:
				w.box(Vector3(0.14, 0.11, 0.22), bp + Vector3(0, 0.055, 0), _m(Color(0.78, 0.55, 0.3), 0.85), false)   # ekmek
	w.box(Vector3(0.62, 0.3, 1.82), p + Vector3(0, 2.15 + fy, 0), _m(Color(0.6, 0.25, 0.1), 0.6), false)
	w.label("FIRIN", p + Vector3(-0.32, 2.15 + fy, 0), 22, Color(1, 0.9, 0.7), -PI * 0.5, 2)
	w.label("TAZE EKMEK", p + Vector3(-0.32, 1.95 + fy, 0), 12, Color(1, 0.95, 0.85), -PI * 0.5, 1)

static func _baskets(w, p: Vector3, fy: float) -> void:
	for k in 6:
		w.box(Vector3(0.42, 0.06, 0.3), p + Vector3(0, 0.06 + k * 0.06 + fy, 0), _m(Color(0.85, 0.15, 0.12), 0.5), false)
	w.box(Vector3(0.44, 0.02, 0.32), p + Vector3(0, 0.42 + fy, 0), _m(Color(0.85, 0.15, 0.12), 0.5), false)
	ShopInteriors._collider_box(w, Vector3(0.5, 0.5, 0.4), p + Vector3(0, 0.25, 0))

static func _cart(w, p: Vector3, fy: float, yaw: float) -> void:
	var chrome: = _m(Color(0.78, 0.79, 0.81), 0.3, 0.85)
	w.box(Vector3(0.55, 0.45, 0.85), p + Vector3(0, 0.75 + fy, 0), chrome, false, yaw)
	w.box(Vector3(0.5, 0.02, 0.8), p + Vector3(0, 0.53 + fy, 0), chrome, false, yaw)
	w.box(Vector3(0.6, 0.03, 0.03), p + Vector3(0, 1.0 + fy, -0.45), _m(Color(0.85, 0.15, 0.12), 0.5), false, yaw)
	for k in 4:
		w.cylinder(0.04, 0.03, p + Vector3(-0.22 + (k % 2) * 0.44, 0.04 + fy, -0.35 + (k / 2) * 0.7), _m(Color(0.1, 0.1, 0.1), 0.8), false)
	w.cylinder(0.03, 0.45, p + Vector3(-0.22, 0.3 + fy, -0.35), chrome, false)
	w.cylinder(0.03, 0.45, p + Vector3(0.22, 0.3 + fy, 0.35), chrome, false)

static func _promo_stand(w, p: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	w.box(Vector3(0.8, 0.3, 0.8), p + Vector3(0, 0.15 + fy, 0), _m(Color(0.55, 0.4, 0.25), 0.85))
	for k in 12:
		_can(w, p + Vector3(-0.27 + (k % 3) * 0.27, 0.3 + fy + (k / 9) * 0.13, -0.27 + ((k / 3) % 3) * 0.27), 0.12, 0.05, Color(0.85, 0.1, 0.1))
	w.cylinder(0.015, 1.3, p + Vector3(0, 0.95 + fy, 0), _m(Color(0.6, 0.6, 0.62), 0.3, 0.8), false)
	w.box(Vector3(0.6, 0.4, 0.02), p + Vector3(0, 1.75 + fy, 0), _m(Color(0.95, 0.85, 0.1), 0.6), false)
	w.label("3 AL 2 ÖDE", p + Vector3(0, 1.75 + fy, 0.02), 16, Color(0.8, 0.05, 0.05), 0.0, 1)
	w.label("3 AL 2 ÖDE", p + Vector3(0, 1.75 + fy, -0.02), 16, Color(0.8, 0.05, 0.05), PI, 1)

static func _self_checkout(w, p: Vector3, fy: float) -> void:
	var dark: = _m(Color(0.15, 0.15, 0.17), 0.5)
	w.box(Vector3(0.9, 0.95, 0.6), p + Vector3(0, 0.475 + fy, 0), _m(Color(0.88, 0.89, 0.9), 0.4, 0.3))
	w.box(Vector3(0.4, 0.3, 0.04), p + Vector3(0, 1.35 + fy, -0.1), dark, false)
	w.box(Vector3(0.36, 0.26, 0.01), p + Vector3(0, 1.35 + fy, -0.075), Tex.emissive_mat(Color(0.35, 0.9, 0.5), 0.9), false)
	w.box(Vector3(0.05, 0.4, 0.05), p + Vector3(0, 1.1 + fy, -0.1), dark, false)
	w.box(Vector3(0.3, 0.02, 0.3), p + Vector3(0, 0.96 + fy, 0.1), _m(Color(0.3, 0.3, 0.33), 0.3, 0.6), false)
	w.label("SELF-SERVİS", p + Vector3(0, 1.65 + fy, 0), 12, Color(0.1, 0.5, 0.25), 0.0, 1)
	ShopInteriors._collider_box(w, Vector3(0.9, 1.0, 0.6), p + Vector3(0, 0.5, 0))

# ------------------------------------------------------------------ SÜPERMARKET
static func _supermarket(w, o: Vector3, fy: float, i: int, rng: RandomNumberGenerator) -> void:
	# üç gondol (z boyunca), kapıdan tezgâha koridor açık
	var gl: = 3.0
	_gondola(w, o + Vector3(-1.7, fy, 0.7), gl, ["gida", "kavanoz"], rng)
	_gondola(w, o + Vector3(1.0, fy, 0.7), gl, ["konserve", "cips"], rng)
	_gondola(w, o + Vector3(3.5, fy, 0.7), gl, ["temizlik", "kola"], rng)
	_hang_sign(w, o + Vector3(-0.35, 0, 1.8), "1 · GIDA", Color(0.15, 0.45, 0.8))
	_hang_sign(w, o + Vector3(2.25, 0, 1.8), "2 · ATIŞTIRMALIK", Color(0.85, 0.45, 0.1))
	_hang_sign(w, o + Vector3(4.2, 0, 1.8), "3 · TEMİZLİK", Color(0.2, 0.6, 0.35))
	# sol duvar: soğutucular (süt, içecek), önlerine manav
	_cooler(w, o + Vector3(-HW + 0.42, fy, -2.9), "sut", rng)
	_cooler(w, o + Vector3(-HW + 0.42, fy, -1.75), "sut", rng)
	_cooler(w, o + Vector3(-HW + 0.42, fy, -0.6), "icecek", rng)
	_cooler(w, o + Vector3(-HW + 0.42, fy, 0.55), "icecek", rng)
	_hang_sign(w, o + Vector3(-4.0, 0, -1.2), "SÜT · İÇECEK", Color(0.15, 0.4, 0.75), PI * 0.5)
	_produce(w, o + Vector3(-3.5, 0, 2.6), fy, rng)
	# arka duvar: tezgâhın solunda sigara/çay rafı, sağında şarküteri
	w.box(Vector3(2.2, 1.6, 0.3), o + Vector3(-3.4, 1.8 + fy, -HD + 0.18), _m(Color(0.42, 0.27, 0.15), 0.55))
	for lv in 3:
		for k in 9:
			w.box(Vector3(0.18, 0.28, 0.1), o + Vector3(-4.35 + k * 0.24, 1.2 + lv * 0.45 + fy, -HD + 0.3), _m([Color(0.8, 0.1, 0.1), Color(0.95, 0.85, 0.2), Color(0.2, 0.5, 0.2), Color(0.9, 0.9, 0.88)][(k + lv) % 4], 0.6), false)
	w.label("ÇAY · KAHVE", o + Vector3(-3.4, 2.7 + fy, -HD + 0.36), 18, Color(1, 0.95, 0.8), 0.0, 1)
	_deli(w, o + Vector3(3.5, 0, -HD + 0.6), fy, rng)
	# sağ duvar arka: fırın köşesi
	_bakery(w, o + Vector3(HW - 0.32, 0, -1.5), fy, rng)
	# kasalar (ön sağ), sepet ve arabalar (giriş)
	_checkout(w, o + Vector3(2.9, fy, 3.0), 1, fy)
	if level >= 2:
		_checkout(w, o + Vector3(2.9, fy, 2.0), 2, fy)
	_baskets(w, o + Vector3(-1.2, 0, 3.5), fy)
	_cart(w, o + Vector3(1.3, 0, 3.4), fy, 0.1)
	_cart(w, o + Vector3(1.9, 0, 3.45), fy, -0.05)
	# vitrin afişleri ve duvar panoları
	for k in 2:
		w.box(Vector3(1.1, 0.5, 0.02), o + Vector3(-1.5 + k * 3.0, 2.55, -HD + 0.04), _m(Color(0.95, 0.85, 0.1), 0.6), false)
		w.label("İNDİRİM", o + Vector3(-1.5 + k * 3.0, 2.55, -HD + 0.06), 28, Color(0.8, 0.05, 0.05), 0.0, 1)
	w.box(Vector3(1.6, 0.55, 0.02), o + Vector3(HW - 0.04, 2.5, 1.2), _m(Color(0.95, 0.95, 0.92), 0.7), false)
	w.label("HAFTANIN ÜRÜNLERİ", o + Vector3(HW - 0.06, 2.6, 1.2), 14, Color(0.1, 0.1, 0.1), -PI * 0.5, 1)
	w.label("Süt 32 ₺ · Yumurta 65 ₺ · Ekmek 10 ₺", o + Vector3(HW - 0.06, 2.42, 1.2), 10, Color(0.6, 0.1, 0.1), -PI * 0.5, 1)
	# zemin: koridor yön çizgileri
	for k in 3:
		w.box(Vector3(0.06, 0.004, 3.0), o + Vector3(-0.35 + k * 2.6 - (0.0 if k < 2 else 0.65), 0.004 + fy, 0.7), _m(Color(0.95, 0.8, 0.1), 0.9), false)
	# seviye 2: dondurucu adası + promosyon; seviye 3: self-servis kasa + ikinci promosyon
	if level >= 2:
		_freezer_island(w, o + Vector3(-0.3, fy, -1.6), rng)
		_promo_stand(w, o + Vector3(-0.5, 0, 3.2), fy, rng)
	if level >= 3:
		_self_checkout(w, o + Vector3(4.3, 0, 3.0), fy)
		_promo_stand(w, o + Vector3(4.4, 0, -1.6), fy, rng)
		_hang_sign(w, o + Vector3(2.0, 0, -2.6), "KASALAR →", Color(0.2, 0.65, 0.3), PI * 0.5)

# ------------------------------------------------------------------ diğer işletmeler
static func _rack(w, p: Vector3, length: float, depth: float, levels: int, mat: Material) -> void:
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			w.box(Vector3(0.06, 2.4, 0.06), p + Vector3(sx * (length * 0.5 - 0.03), 1.2, sz * (depth * 0.5 - 0.03)), mat, false)
	for lv in levels:
		w.box(Vector3(length, 0.04, depth), p + Vector3(0, 0.15 + lv * (2.2 / levels), 0), mat, false)
	ShopInteriors._collider_box(w, Vector3(length, 2.4, depth), p + Vector3(0, 1.2, 0))

static func _yedek(w, o: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	var steel: = _m(Color(0.25, 0.4, 0.7), 0.4, 0.6)
	var orange: = _m(Color(0.9, 0.45, 0.1), 0.5, 0.3)
	for side in [-1.0, 1.0]:
		for k in 2:
			var rp: = o + Vector3(side * (HW - 0.45), fy, -1.2 + k * 2.4)
			_rack(w, rp, 0.8, 2.2, 4, steel)
			for lv in 4:
				for b in 4:
					var h: = rng.randf_range(0.18, 0.32)
					_box_item(w, rp + Vector3(0, 0.17 + lv * 0.55, -0.8 + b * 0.53), Vector3(0.5, h, 0.42), [Color(0.75, 0.6, 0.4), Color(0.85, 0.2, 0.1), Color(0.15, 0.3, 0.6), Color(0.9, 0.9, 0.85)][rng.randi() % 4])
			_price_strip(w, rp + Vector3(-side * 0.41, 1.25, 0), 2.2, false, rng)
	for t in 5:
		w.cylinder(0.34, 0.22, o + Vector3(2.4, 0.11 + t * 0.23 + fy, 2.4), _m(Color(0.08, 0.08, 0.09), 0.9), t == 0)
	for t in 4:
		w.cylinder(0.34, 0.22, o + Vector3(1.6, 0.11 + t * 0.23 + fy, 2.6), _m(Color(0.08, 0.08, 0.09), 0.9), t == 0)
	w.box(Vector3(3.6, 1.2, 0.05), o + Vector3(-2.6, 2.2, -HD + 0.05), _m(Color(0.85, 0.85, 0.82), 0.7), false)
	for k in 6:
		w.cylinder(0.14, 0.03, o + Vector3(-3.9 + k * 0.5, 2.3, -HD + 0.1), _m(Color(0.55, 0.56, 0.58), 0.3, 0.9), false)
	for k in 6:
		w.box(Vector3(0.22, 0.32, 0.12), o + Vector3(-1.0 + k * 0.28, 1.2, -HD + 1.75), orange, false)
	for k in 3:
		w.box(Vector3(0.35, 0.22, 0.2), o + Vector3(-2.6 + k * 0.45, 0.11 + fy, 2.8), _m(Color(0.1, 0.1, 0.12), 0.5), false)
		w.box(Vector3(0.05, 0.04, 0.05), o + Vector3(-2.7 + k * 0.45, 0.24 + fy, 2.8), _m(Color(0.85, 0.1, 0.1), 0.4), false)
	# seviye 2+: orta gondol (yağ bidonları, filtreler), seviye 3: parça katalog bilgisayarı
	if level >= 2:
		_gondola(w, o + Vector3(-0.6, fy, 0.9), 2.6, ["temizlik", "konserve"], rng)
		_hang_sign(w, o + Vector3(-0.6, 0, 2.5), "YAĞ · FİLTRE", Color(0.9, 0.45, 0.1))
	if level >= 3:
		w.box(Vector3(0.9, 1.0, 0.6), o + Vector3(-3.0, 0.5 + fy, 1.6), _m(Color(0.85, 0.85, 0.83), 0.4))
		w.box(Vector3(0.5, 0.35, 0.03), o + Vector3(-3.0, 1.25 + fy, 1.5), _m(Color(0.05, 0.05, 0.06), 0.3), false)
		w.box(Vector3(0.45, 0.3, 0.01), o + Vector3(-3.0, 1.25 + fy, 1.52), Tex.emissive_mat(Color(0.4, 0.75, 1.0), 0.9), false)
		w.label("PARÇA KATALOĞU", o + Vector3(-3.0, 1.55 + fy, 1.55), 12, Color(0.1, 0.1, 0.1), 0.0, 1)
	w.label("YEDEK PARÇA · YAĞ · AKÜ", o + Vector3(0, 2.6, -HD + 0.06), 24, Color(0.9, 0.45, 0.1), 0.0, 2)

static func _depo(w, o: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	var steel: = _m(Color(0.95, 0.55, 0.1), 0.5, 0.4)
	var card: = [Color(0.72, 0.55, 0.36), Color(0.78, 0.62, 0.42), Color(0.66, 0.5, 0.32)]
	for k in 2 + (1 if level >= 2 else 0):
		var rp: = o + Vector3(-HW + 0.55, fy, -2.6 + k * 2.2)
		_rack(w, rp, 0.9, 2.0, 3, steel)
		for lv in 3:
			for b in 4:
				var s: = rng.randf_range(0.3, 0.5)
				w.box(Vector3(s, s * 0.8, s), rp + Vector3(0, 0.19 + lv * 0.73 + s * 0.4, -0.75 + b * 0.5), _m(card[rng.randi() % 3], 0.9), false)
		w.label("RAF %s" % ["A", "B", "C"][k], rp + Vector3(0.47, 2.5, 0), 18, Color(0.95, 0.55, 0.1), PI * 0.5, 1)
	for k in 2:
		var tp: = o + Vector3(0.3 + k * 2.4, fy, 0.9)
		w.box(Vector3(1.8, 0.06, 0.9), tp + Vector3(0, 0.88, 0), _m(Color(0.85, 0.85, 0.83), 0.4))
		for lx in [-0.8, 0.8]:
			w.box(Vector3(0.05, 0.86, 0.8), tp + Vector3(lx, 0.43, 0), _m(Color(0.3, 0.3, 0.32), 0.4, 0.6), false)
		w.box(Vector3(0.55, 0.35, 0.03), tp + Vector3(-0.4, 1.15, -0.3), _m(Color(0.05, 0.05, 0.06), 0.3), false)
		w.box(Vector3(0.5, 0.3, 0.01), tp + Vector3(-0.4, 1.15, -0.28), Tex.emissive_mat(Color(0.4, 0.75, 1.0), 0.9), false)
		w.box(Vector3(0.45, 0.3, 0.35), tp + Vector3(0.4, 1.06, 0.1), _m(card[k], 0.9), false)
		w.cylinder(0.08, 0.05, tp + Vector3(0.05, 0.94, 0.25), _m(Color(0.75, 0.6, 0.35), 0.3), false)
		w.box(Vector3(0.35, 0.05, 0.35), tp + Vector3(0.75, 0.94, 0.2), _m(Color(0.6, 0.62, 0.65), 0.3, 0.8), false)
		w.box(Vector3(0.3, 0.2, 0.2), tp + Vector3(-0.8, 1.0, 0.25), _m(Color(0.2, 0.2, 0.22), 0.4), false)   # barkod yazıcı
	for k in 7:
		var s: = rng.randf_range(0.35, 0.55)
		w.box(Vector3(s, s * 0.8, s), o + Vector3(HW - 0.9 + (k % 2) * 0.5, s * 0.4 + fy + (k / 3) * 0.02, 1.8 + (k % 3) * 0.6), _m(card[k % 3], 0.9), false)
	if level >= 2:
		# palet transpaleti ve kargo rulo bandı
		w.box(Vector3(0.6, 0.08, 1.2), o + Vector3(3.6, 0.1 + fy, -2.4), _m(Color(0.95, 0.55, 0.1), 0.5, 0.4), false)
		w.box(Vector3(0.1, 0.9, 0.1), o + Vector3(3.6, 0.55 + fy, -3.0), _m(Color(0.15, 0.15, 0.17), 0.5), false)
		w.box(Vector3(1.0, 0.8, 0.5), o + Vector3(3.6, 0.5 + fy, -1.0), _m(Color(0.55, 0.57, 0.6), 0.4, 0.5))
		for r in 8:
			w.cylinder(0.04, 0.48, o + Vector3(3.15 + r * 0.13, 0.92 + fy, -1.0), _m(Color(0.3, 0.3, 0.33), 0.3, 0.7), false)
	if level >= 3:
		w.box(Vector3(2.0, 1.2, 0.05), o + Vector3(1.5, 2.1, -HD + 0.05), _m(Color(0.05, 0.05, 0.06), 0.3), false)
		w.box(Vector3(1.9, 1.1, 0.01), o + Vector3(1.5, 2.1, -HD + 0.08), Tex.emissive_mat(Color(0.2, 0.9, 0.5), 0.6), false)
		w.label("CANLI SİPARİŞ PANOSU", o + Vector3(1.5, 2.45, -HD + 0.1), 14, Color(0.05, 0.1, 0.05), 0.0, 1)
	w.label("KARGO ÇIKIŞ →", o + Vector3(HW - 0.06, 2.4, 2.2), 26, Color(0.95, 0.55, 0.1), -PI * 0.5, 2)
	w.label("SİPARİŞ HAZIRLAMA", o + Vector3(1.5, 2.6, -HD + 0.06), 26, Color(0.2, 0.2, 0.25), 0.0, 2)

static func _bookwall(w, p: Vector3, length: float, yaw_side: float, rng: RandomNumberGenerator) -> void:
	var wood: = _m(Color(0.35, 0.22, 0.12), 0.6)
	w.box(Vector3(0.4, 2.4, length), p + Vector3(0, 1.2, 0), wood)
	for lv in 5:
		var z: = -length * 0.5 + 0.05
		while z < length * 0.5 - 0.06:
			var t: = rng.randf_range(0.04, 0.09)
			var h: = rng.randf_range(0.24, 0.36)
			w.box(Vector3(0.28, h, t), p + Vector3(yaw_side * 0.22, 0.22 + lv * 0.45 + h * 0.5, z + t * 0.5),
				_m(Color.from_hsv(rng.randf(), rng.randf_range(0.3, 0.8), rng.randf_range(0.35, 0.85)), 0.8), false)
			z += t + 0.01

static func _kitapci(w, o: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	_bookwall(w, o + Vector3(-HW + 0.2, fy, 0.0), 6.5, 1.0, rng)
	_bookwall(w, o + Vector3(HW - 0.2, fy, 0.0), 6.5, -1.0, rng)
	w.box(Vector3(2.2, 0.8, 1.0), o + Vector3(0, 0.4 + fy, 1.2), _m(Color(0.42, 0.27, 0.15), 0.55))
	for k in 8:
		w.box(Vector3(0.22, 0.04, 0.3), o + Vector3(-0.85 + k * 0.24, 0.83 + fy, 1.2 + (k % 2) * 0.1), _m(Color.from_hsv(k * 0.13, 0.6, 0.8), 0.7), false)
	w.label("ÇOK SATANLAR", o + Vector3(0, 1.1, 1.71), 18, Color(0.15, 0.1, 0.05), 0.0, 1)
	w.box(Vector3(0.9, 0.45, 0.8), o + Vector3(-2.6, 0.22 + fy, 2.6), _m(Color(0.55, 0.15, 0.12), 0.8))
	w.box(Vector3(0.9, 0.6, 0.15), o + Vector3(-2.6, 0.7 + fy, 2.95), _m(Color(0.55, 0.15, 0.12), 0.8), false)
	w.cylinder(0.25, 0.5, o + Vector3(-1.7, 0.25 + fy, 2.6), _m(Color(0.42, 0.27, 0.15), 0.55))
	if level >= 2:
		_bookwall(w, o + Vector3(2.4, fy, -1.0), 2.4, -1.0, rng)
		_bookwall(w, o + Vector3(2.0, fy, -1.0), 2.4, 1.0, rng)
		_hang_sign(w, o + Vector3(2.2, 0, 0.6), "ÇOCUK · TARİH", Color(0.35, 0.2, 0.45))
	if level >= 3:
		# kafe köşesi: espresso makinesi ve iki masa
		w.box(Vector3(1.4, 0.95, 0.6), o + Vector3(3.6, 0.475 + fy, 2.8), _m(Color(0.42, 0.27, 0.15), 0.55))
		w.box(Vector3(0.45, 0.4, 0.4), o + Vector3(3.6, 1.15 + fy, 2.8), _m(Color(0.75, 0.76, 0.78), 0.3, 0.8), false)
		w.label("KİTAP KAFE", o + Vector3(3.6, 1.6 + fy, 2.5), 14, Color(0.95, 0.9, 0.8), 0.0, 1)

static func _oyuncak(w, o: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	var bright: = [Color(0.95, 0.2, 0.2), Color(0.98, 0.8, 0.1), Color(0.2, 0.55, 0.95), Color(0.3, 0.8, 0.35), Color(0.85, 0.35, 0.85), Color(1.0, 0.55, 0.15)]
	for side in [-1.0, 1.0]:
		w.box(Vector3(0.6, 2.2, 6.0), o + Vector3(side * (HW - 0.32), 1.1 + fy, 0.2), _m(Color(0.98, 0.95, 0.88), 0.6))
		for lv in 4:
			for k in 9:
				var c: Color = bright[(k + lv) % bright.size()]
				var bp: = o + Vector3(side * (HW - 0.65), 0.35 + lv * 0.5 + fy, -2.6 + k * 0.65)
				if (k + lv) % 3 == 0:
					w.sphere(0.13, bp + Vector3(0, 0.13, 0), _m(c, 0.5))
				else:
					_box_item(w, bp, Vector3(0.22, 0.3, 0.4), c, Color(1, 1, 1, 0.9))
	for k in 3:
		var bp: = o + Vector3(-1.2 + k * 1.2, 0.8 + fy, 1.3)
		w.box(Vector3(0.9, 0.8, 0.9), bp + Vector3(0, -0.4, 0), _m(Color(0.95, 0.95, 0.95), 0.6))
		w.sphere(0.22, bp + Vector3(0, 0.22, 0), _m(Color(0.6, 0.4, 0.22), 0.9))
		w.sphere(0.15, bp + Vector3(0, 0.55, 0), _m(Color(0.6, 0.4, 0.22), 0.9))
		for ex in [-0.1, 0.1]:
			w.sphere(0.06, bp + Vector3(ex, 0.68, 0), _m(Color(0.5, 0.32, 0.18), 0.9))
	w.box(Vector3(0.9, 0.35, 0.5), o + Vector3(2.4, 0.3 + fy, 2.8), _m(Color(0.9, 0.1, 0.1), 0.3, 0.3))
	for wx in [-0.3, 0.3]:
		for wz in [-0.25, 0.25]:
			w.cylinder(0.11, 0.08, o + Vector3(2.4 + wx, 0.11 + fy, 2.8 + wz), _m(Color(0.05, 0.05, 0.05), 0.8), false)
	if level >= 2:
		# top havuzu
		w.box(Vector3(1.6, 0.5, 1.2), o + Vector3(-2.6, 0.25 + fy, -1.6), _m(Color(0.2, 0.55, 0.95), 0.5))
		for b in 30:
			w.sphere(0.07, o + Vector3(-3.3 + rng.randf() * 1.4, 0.5 + fy + rng.randf() * 0.08, -2.1 + rng.randf() * 1.0), _m(bright[b % bright.size()], 0.5))
	if level >= 3:
		_hang_sign(w, o + Vector3(0, 0, -0.5), "YENİ GELENLER", Color(0.95, 0.3, 0.6))
		w.box(Vector3(1.2, 0.9, 0.6), o + Vector3(2.6, 0.45 + fy, -0.9), _m(Color(0.98, 0.8, 0.1), 0.5))
		for k in 4:
			_box_item(w, o + Vector3(2.15 + k * 0.3, 0.9 + fy, -0.9), Vector3(0.24, 0.32, 0.3), bright[k], Color(1, 1, 1, 0.9))
	w.label("OYUNCAK DÜNYASI", o + Vector3(0, 2.6, -HD + 0.06), 30, Color(0.95, 0.3, 0.6), 0.0, 2)

static func _petshop(w, o: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	for k in 3:
		var ap: = o + Vector3(-HW + 0.45, 1.3 + fy, -1.8 + k * 1.4)
		w.box(Vector3(0.6, 0.9, 0.04), ap + Vector3(0, -0.75, 0), _m(Color(0.15, 0.15, 0.16), 0.5))
		w.box(Vector3(0.55, 0.6, 1.2), ap, Tex.emissive_mat(Color(0.2, 0.6, 0.85), 0.9), false)
		for f in 3:
			w.sphere(0.04, ap + Vector3(0.28, rng.randf_range(-0.2, 0.2), rng.randf_range(-0.45, 0.45)), _m([Color(1, 0.5, 0.1), Color(1, 0.9, 0.2), Color(0.9, 0.2, 0.3)][f], 0.4))
	for k in 3:
		var cp: = o + Vector3(HW - 0.6, fy, -1.6 + k * 1.3)
		w.box(Vector3(0.8, 0.05, 1.0), cp + Vector3(0, 0.9, 0), _m(Color(0.75, 0.75, 0.77), 0.3, 0.8))
		for g in 5:
			w.box(Vector3(0.015, 0.6, 1.0), cp + Vector3(-0.4 + g * 0.2, 1.2, 0), _m(Color(0.75, 0.75, 0.77), 0.3, 0.8), false)
		w.box(Vector3(0.8, 0.9, 1.0), cp + Vector3(0, 0.45, 0), _m(Color(0.55, 0.4, 0.25), 0.7))
	for k in 4:
		_box_item(w, o + Vector3(-1.5 + k * 0.55, fy, 2.8), Vector3(0.45, 0.6, 0.25), [Color(0.8, 0.2, 0.15), Color(0.15, 0.4, 0.75), Color(0.25, 0.6, 0.3), Color(0.9, 0.7, 0.1)][k])
	w.cylinder(0.1, 1.6, o + Vector3(1.8, 0.8 + fy, 1.5), _m(Color(0.75, 0.62, 0.42), 0.95))
	for k in 3:
		w.cylinder(0.3, 0.06, o + Vector3(1.8, 0.4 + k * 0.55 + fy, 1.5), _m(Color(0.55, 0.45, 0.6), 0.95), false)
	if level >= 2:
		_gondola(w, o + Vector3(-0.8, fy, 0.6), 2.4, ["konserve", "gida"], rng)
		_hang_sign(w, o + Vector3(-0.8, 0, 2.1), "MAMA · AKSESUAR", Color(0.1, 0.55, 0.45))
	if level >= 3:
		# kuaför köşesi (yıkama küveti)
		w.box(Vector3(1.2, 0.8, 0.7), o + Vector3(3.6, 0.4 + fy, 2.6), _m(Color(0.9, 0.9, 0.92), 0.3, 0.3))
		w.box(Vector3(1.0, 0.3, 0.5), o + Vector3(3.6, 0.95 + fy, 2.6), _m(Color(0.85, 0.9, 0.95, 0.5), 0.1), false)
		w.label("PET KUAFÖR", o + Vector3(3.6, 1.5 + fy, 2.25), 14, Color(0.1, 0.55, 0.45), 0.0, 1)
	w.label("PET SHOP", o + Vector3(0, 2.6, -HD + 0.06), 32, Color(0.1, 0.55, 0.45), 0.0, 2)

static func _elektronik(w, o: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	for k in 6:
		var tp: = o + Vector3(-HW + 0.06, 1.2 + (k / 3) * 0.95, -1.8 + (k % 3) * 1.6)
		w.box(Vector3(0.06, 0.8, 1.4), tp, _m(Color(0.05, 0.05, 0.06), 0.3))
		w.box(Vector3(0.01, 0.72, 1.3), tp + Vector3(0.04, 0, 0), Tex.emissive_mat(Color.from_hsv(k * 0.16, 0.5, 1.0), 0.8), false)
	for k in 2:
		var tp: = o + Vector3(0.0 + k * 2.4, fy, 0.8)
		w.box(Vector3(1.8, 0.85, 0.8), tp + Vector3(0, 0.42, 0), _m(Color(0.95, 0.95, 0.96), 0.3))
		for l in 3:
			w.box(Vector3(0.34, 0.02, 0.24), tp + Vector3(-0.6 + l * 0.6, 0.87, 0.05), _m(Color(0.6, 0.62, 0.65), 0.3, 0.9), false)
			w.box(Vector3(0.34, 0.22, 0.01), tp + Vector3(-0.6 + l * 0.6, 0.98, -0.07), Tex.emissive_mat(Color(0.5, 0.75, 1.0), 0.7), false)
	for k in 2:
		w.box(Vector3(0.7, 1.8, 0.7), o + Vector3(HW - 0.45, 0.9 + fy, -1.4 + k * 0.85), _m(Color(0.92, 0.93, 0.95), 0.3, 0.4))
	for k in 2:
		w.box(Vector3(0.65, 0.85, 0.6), o + Vector3(HW - 0.45, 0.42 + fy, 0.6 + k * 0.8), _m(Color(0.95, 0.95, 0.96), 0.3, 0.3))
		w.cylinder(0.2, 0.02, o + Vector3(HW - 0.77, 0.45 + fy, 0.6 + k * 0.8), _m(Color(0.25, 0.3, 0.35), 0.1, 0.5), false)
	if level >= 2:
		# telefon vitrini (cam masa, 6 telefon)
		w.box(Vector3(1.6, 0.9, 0.7), o + Vector3(-2.0, 0.45 + fy, 2.6), _m(Color(0.95, 0.95, 0.96), 0.3))
		w.box(Vector3(1.5, 0.3, 0.6), o + Vector3(-2.0, 1.05 + fy, 2.6), _m(Color(0.8, 0.9, 0.95, 0.3), 0.05, 0.3), false)
		for k in 6:
			w.box(Vector3(0.08, 0.01, 0.16), o + Vector3(-2.6 + k * 0.24, 0.92 + fy, 2.6), _m(Color(0.05, 0.05, 0.06), 0.2, 0.6), false)
			w.box(Vector3(0.07, 0.005, 0.14), o + Vector3(-2.6 + k * 0.24, 0.93 + fy, 2.6), Tex.emissive_mat(Color.from_hsv(k * 0.15, 0.4, 1.0), 0.8), false)
		w.label("AKILLI TELEFON", o + Vector3(-2.0, 1.3 + fy, 2.97), 12, Color(0.1, 0.3, 0.7), 0.0, 1)
	if level >= 3:
		_hang_sign(w, o + Vector3(-2.4, 0, 0.0), "OYUN KONSOLU", Color(0.1, 0.3, 0.7))
		w.box(Vector3(1.2, 0.5, 0.5), o + Vector3(-2.4, 0.25 + fy, -0.8), _m(Color(0.1, 0.1, 0.12), 0.4))
		w.box(Vector3(0.9, 0.5, 0.05), o + Vector3(-2.4, 0.8 + fy, -1.0), _m(Color(0.05, 0.05, 0.06), 0.3), false)
		w.box(Vector3(0.85, 0.45, 0.01), o + Vector3(-2.4, 0.8 + fy, -0.97), Tex.emissive_mat(Color(0.9, 0.4, 0.9), 0.9), false)
	w.label("ELEKTRONİK · BEYAZ EŞYA", o + Vector3(0, 2.6, -HD + 0.06), 26, Color(0.1, 0.3, 0.7), 0.0, 2)
