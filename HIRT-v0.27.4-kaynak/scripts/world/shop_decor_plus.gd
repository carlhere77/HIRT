extends RefCounted
class_name ShopDecorPlus
## v0.42.0: mahalledeki esnaf dükkânlarının iç donanımı — eskisinin yerine birebir düzenler.
## Oda 10 x 8 m (HW 5, HD 4), tezgâh z = -2.1 (x -2..2), kapı +z ortada; koridor (x -1..1) boş bırakılır.
## life(): her dükkânda süpürgelik, duvar saati, çerçeveli fotoğraf, klima, yangın tüpü, tezgâh üstü POS ve poşetler, paspas.

const HW := 5.0
const HD := 4.0
const H := 3.2
const CZ := -2.1   # tezgâh merkezi z
const BIZ := ["supermarket", "yedekparca", "eticaret", "kitapci", "oyuncak", "petshop", "elektronik"]

static func _m(c: Color, r: float = 0.6, met: float = 0.0) -> Material:
	return Tex.color_mat(c, r, met)

static func _em(c: Color, e: float = 1.0) -> Material:
	return Tex.emissive_mat(c, e)

# ------------------------------------------------------------------ ortak yaşam detayları
static func life(w, o: Vector3, fy: float, kind: String, rng: RandomNumberGenerator) -> void:
	var trim: = _m(Color(0.32, 0.22, 0.14), 0.6)
	# süpürgelik
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.02, 0.1, HD * 2 - 0.2), o + Vector3(sx * (HW - 0.01), 0.05 + fy, 0), trim, false)
	w.box(Vector3(HW * 2 - 0.2, 0.1, 0.02), o + Vector3(0, 0.05 + fy, -HD + 0.01), trim, false)
	# duvar saati (sağ duvar)
	var cp: = o + Vector3(HW - 0.03, 2.55, 2.6)
	_rc(w, 0.17, 0.03, cp, _m(Color(0.95, 0.95, 0.94), 0.4), Vector3(0, 0, PI * 0.5))
	w.box(Vector3(0.005, 0.11, 0.012), cp + Vector3(-0.02, 0.04, 0), _m(Color(0.05, 0.05, 0.05)), false)
	w.box(Vector3(0.005, 0.012, 0.08), cp + Vector3(-0.02, 0, 0.03), _m(Color(0.05, 0.05, 0.05)), false)
	# klima (arka duvar üst sol)
	w.box(Vector3(0.9, 0.28, 0.2), o + Vector3(-3.4, H - 0.35, -HD + 0.12), _m(Color(0.94, 0.95, 0.96), 0.35))
	w.box(Vector3(0.84, 0.03, 0.02), o + Vector3(-3.4, H - 0.47, -HD + 0.22), _m(Color(0.7, 0.72, 0.75), 0.4), false)
	w.box(Vector3(0.04, 0.015, 0.01), o + Vector3(-3.0, H - 0.3, -HD + 0.225), _em(Color(0.3, 0.9, 0.5), 1.5), false)
	var biz: bool = kind in BIZ
	if biz:
		biz_extra(w, o, fy, kind, rng)
	# yangın tüpü ve askısı (ön sol köşe)
	if not biz:
		_extinguisher(w, o, fy)
	# çerçeveli fotoğraf ve ruhsat (arka duvar, tezgâh arkası)
	_frames(w, o)
	# tezgâh üstü: kart cihazı, poşet askısı, kalem, küçük bitki
	_pos(w, o)
	if not biz and kind != "pastane":
		_counter_bits(w, o)
	if not biz:
		w.box(Vector3(1.6, 0.012, 0.9), o + Vector3(0, 0.006 + fy, HD - 0.6), _m(Color(0.16, 0.15, 0.14), 0.95), false)

static func _extinguisher(w, o: Vector3, fy: float) -> void:
	w.cylinder(0.08, 0.48, o + Vector3(-HW + 0.18, 0.5 + fy, 3.3), _m(Color(0.85, 0.08, 0.06), 0.35, 0.3), false)
	w.cylinder(0.03, 0.06, o + Vector3(-HW + 0.18, 0.77 + fy, 3.3), _m(Color(0.1, 0.1, 0.1), 0.4), false)
	w.box(Vector3(0.02, 0.3, 0.22), o + Vector3(-HW + 0.03, 1.3, 3.3), _m(Color(0.85, 0.1, 0.08), 0.5), false)
	w.label("YANGIN\nTÜPÜ", o + Vector3(-HW + 0.045, 1.3, 3.3), 10, Color.WHITE, PI * 0.5, 1)

static func _frames(w, o: Vector3) -> void:
	for k in 2:
		var fp: = o + Vector3(2.6 + k * 0.7, 1.9 + k * 0.08, -HD + 0.03)
		w.box(Vector3(0.5, 0.38, 0.025), fp, _m(Color(0.55, 0.4, 0.2), 0.4, 0.3), false)
		w.box(Vector3(0.42, 0.3, 0.005), fp + Vector3(0, 0, 0.014), _m([Color(0.95, 0.93, 0.85), Color(0.45, 0.55, 0.6)][k], 0.7), false)
	w.label("İŞYERİ RUHSATI", o + Vector3(2.6, 2.0, -HD + 0.05), 5, Color(0.25, 0.2, 0.15), 0.0, 1)

static func _pos(w, o: Vector3) -> void:
	w.box(Vector3(0.09, 0.03, 0.16), o + Vector3(0.75, 1.06, CZ + 0.12), _m(Color(0.12, 0.12, 0.13), 0.4), false, 0.3)
	w.box(Vector3(0.06, 0.004, 0.04), o + Vector3(0.75, 1.077, CZ + 0.15), _em(Color(0.4, 0.8, 1.0), 1.0), false, 0.3)

static func _counter_bits(w, o: Vector3) -> void:
	for k in 3:
		w.box(Vector3(0.3, 0.008, 0.4), o + Vector3(-1.5, 1.05 + k * 0.009, CZ - 0.05), _m(Color(0.96, 0.96, 0.96, 0.95), 0.4), false)
	w.cylinder(0.05, 0.08, o + Vector3(-1.75, 1.08, CZ + 0.2), _m(Color(0.75, 0.45, 0.3), 0.8), false)
	for k in 5:
		w.sphere(0.04, o + Vector3(-1.75 + cos(k * 1.3) * 0.03, 1.15 + (k % 2) * 0.02, CZ + 0.2 + sin(k * 1.3) * 0.03), _m(Color(0.2, 0.5, 0.2), 0.8))

# ------------------------------------------------------------------ ECZANE
static func eczane(w, o: Vector3, fy: float, rng: RandomNumberGenerator, white: Material) -> void:
	var shelf: = _m(Color(0.97, 0.97, 0.98), 0.35)
	var cols: = [Color(0.95, 0.95, 0.95), Color(0.3, 0.6, 0.9), Color(0.9, 0.3, 0.3), Color(0.4, 0.8, 0.5), Color(0.95, 0.8, 0.3), Color(0.6, 0.4, 0.8)]
	# arka duvar: ilaç çekmeceli dolap + raflar (tezgâhın arkası)
	w.box(Vector3(6.0, 2.4, 0.45), o + Vector3(0, 1.2 + fy, -HD + 0.25), shelf)
	for row in 5:
		for k in 18:
			var dp: = o + Vector3(-2.75 + k * 0.32, 0.3 + row * 0.22 + fy, -HD + 0.48)
			w.box(Vector3(0.28, 0.18, 0.01), dp, _m(Color(0.92, 0.93, 0.95), 0.4), false)
			w.box(Vector3(0.06, 0.012, 0.012), dp + Vector3(0, 0.0, 0.01), _m(Color(0.6, 0.62, 0.65), 0.3, 0.8), false)
	for lv in 2:
		var y: = 1.55 + lv * 0.42 + fy
		w.box(Vector3(6.0, 0.02, 0.4), o + Vector3(0, y, -HD + 0.3), shelf, false)
		var x: = -2.9
		while x < 2.9:
			BusinessDecor._box_item(w, o + Vector3(x + 0.05, y + 0.01, -HD + 0.35), Vector3(0.09, rng.randf_range(0.1, 0.18), 0.12), cols[rng.randi() % cols.size()], Color(1, 1, 1))
			x += 0.12
	# yan duvarlar: kozmetik ve bebek ürünleri rafları
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.45, 2.0, 4.6), o + Vector3(sx * (HW - 0.25), 1.0 + fy, 0.8), shelf)
		for lv in 4:
			var y: = 0.35 + lv * 0.42 + fy
			var z: = -1.4
			while z < 3.0:
				var c: Color = cols[rng.randi() % cols.size()]
				if rng.randf() < 0.5:
					BusinessDecor._bottle(w, o + Vector3(sx * (HW - 0.52), y, z), rng.randf_range(0.16, 0.24), 0.03, c, Color(0.95, 0.95, 0.95))
					z += 0.09
				else:
					BusinessDecor._box_item(w, o + Vector3(sx * (HW - 0.52), y, z + 0.06), Vector3(0.1, rng.randf_range(0.12, 0.22), 0.12), c)
					z += 0.15
			BusinessDecor._price_strip(w, o + Vector3(sx * (HW - 0.47), y - 0.02, 0.8), 4.6, false, rng)
	w.label("DERMOKOZMETİK", o + Vector3(-HW + 0.48, 2.25, 0.8), 18, Color(0.1, 0.5, 0.35), PI * 0.5, 1)
	w.label("ANNE · BEBEK", o + Vector3(HW - 0.48, 2.25, 0.8), 18, Color(0.85, 0.3, 0.5), -PI * 0.5, 1)
	# yeşil haç tabelası ve nöbetçi panosu
	w.box(Vector3(0.6, 0.6, 0.06), o + Vector3(-2.4, 2.1, -HD + 0.5), _em(Color(0.1, 0.85, 0.3), 2.0), false)
	w.box(Vector3(0.2, 0.6, 0.07), o + Vector3(-2.4, 2.1, -HD + 0.52), white, false)
	w.box(Vector3(0.6, 0.2, 0.07), o + Vector3(-2.4, 2.1, -HD + 0.52), white, false)
	# tansiyon ölçüm köşesi ve tartı
	w.box(Vector3(0.5, 0.75, 0.5), o + Vector3(3.6, 0.375 + fy, 2.4), _m(Color(0.9, 0.92, 0.95), 0.4))
	w.box(Vector3(0.3, 0.15, 0.2), o + Vector3(3.6, 0.82 + fy, 2.4), _m(Color(0.95, 0.95, 0.97), 0.3), false)
	w.box(Vector3(0.14, 0.08, 0.01), o + Vector3(3.6, 0.85 + fy, 2.505), _em(Color(0.4, 0.9, 0.6), 1.0), false)
	w.box(Vector3(0.45, 0.05, 0.35), o + Vector3(2.8, 0.025 + fy, 2.8), _m(Color(0.85, 0.87, 0.9), 0.3, 0.5), false)
	w.box(Vector3(0.06, 1.0, 0.06), o + Vector3(2.8, 0.55 + fy, 2.62), _m(Color(0.85, 0.87, 0.9), 0.3, 0.5), false)
	w.box(Vector3(0.3, 0.25, 0.08), o + Vector3(2.8, 1.1 + fy, 2.62), _m(Color(0.95, 0.95, 0.97), 0.3), false)
	w.label("TANSİYON · KİLO", o + Vector3(3.2, 1.45 + fy, 2.9), 12, Color(0.1, 0.5, 0.35), 0.0, 1)
	# tezgâh: hesap makinesi, reçete kâğıtları, şeker kavanozu
	w.box(Vector3(0.12, 0.02, 0.17), o + Vector3(-0.6, 1.055, CZ + 0.1), _m(Color(0.2, 0.2, 0.22), 0.4), false)
	for k in 4:
		w.box(Vector3(0.15, 0.003, 0.21), o + Vector3(-0.15 + k * 0.01, 1.047 + k * 0.003, CZ + 0.05), _m(Color(0.98, 0.98, 0.95), 0.9), false, k * 0.1)
	BusinessDecor._jar(w, o + Vector3(0.3, 1.045, CZ + 0.2), Color(0.95, 0.7, 0.7, 0.9))

# ------------------------------------------------------------------ KAFE
static func kafe(w, o: Vector3, fy: float, rng: RandomNumberGenerator, wood: Material, dark: Material) -> void:
	var cream: = _m(Color(0.93, 0.9, 0.84), 0.6)
	# arka duvar: kahve makinesi, değirmen, bardak rafı, ışıklı menü
	w.box(Vector3(0.65, 0.5, 0.45), o + Vector3(-1.0, 1.3, CZ - 0.05), _m(Color(0.75, 0.76, 0.78), 0.2, 0.9), false)
	w.box(Vector3(0.6, 0.06, 0.3), o + Vector3(-1.0, 1.58, CZ - 0.05), _m(Color(0.15, 0.15, 0.16), 0.4), false)
	for k in 2:
		w.cylinder(0.025, 0.08, o + Vector3(-1.15 + k * 0.3, 1.12, CZ + 0.12), _m(Color(0.1, 0.1, 0.1), 0.3, 0.6), false)
		w.cylinder(0.035, 0.06, o + Vector3(-1.15 + k * 0.3, 1.075, CZ + 0.15), _m(Color(0.97, 0.97, 0.96), 0.3), false)
	w.box(Vector3(0.18, 0.4, 0.2), o + Vector3(-0.45, 1.25, CZ - 0.1), _m(Color(0.12, 0.12, 0.13), 0.3, 0.4), false)
	w.cylinder(0.08, 0.15, o + Vector3(-0.45, 1.52, CZ - 0.1), _m(Color(0.6, 0.45, 0.3, 0.7), 0.1), false)
	w.box(Vector3(3.2, 0.03, 0.3), o + Vector3(-0.5, 2.0, -HD + 0.16), wood, false)
	for k in 14:
		w.cylinder(0.035, 0.09, o + Vector3(-2.0 + k * 0.22, 2.06, -HD + 0.16), _m(Color(0.97, 0.97, 0.96), 0.3), false)
	w.box(Vector3(1.7, 0.95, 0.04), o + Vector3(3.05, 1.85, -HD + 0.04), _m(Color(0.08, 0.08, 0.08), 0.8), false)
	var menu: = ["TÜRK KAHVESİ ....... 45", "ESPRESSO ............ 55", "LATTE ............... 75", "FİLTRE KAHVE ........ 60", "ÇAY ................. 15", "CHEESECAKE .......... 90"]
	for k in menu.size():
		w.label(menu[k], o + Vector3(3.05, 2.2 - k * 0.13, -HD + 0.07), 11, Color(0.95, 0.93, 0.85), 0.0, 1)
	# pasta vitrini (tezgâhın sağı)
	w.box(Vector3(0.7, 0.36, 0.5), o + Vector3(0.2, 1.2, CZ), _m(Color(0.85, 0.92, 0.95, 0.3), 0.05, 0.3), false)
	for k in 3:
		w.cylinder(0.09, 0.08, o + Vector3(-0.02 + k * 0.22, 1.06, CZ), _m([Color(0.95, 0.85, 0.7), Color(0.35, 0.2, 0.1), Color(0.95, 0.5, 0.55)][k], 0.6), false)
	# masalar: 2 kişilik yuvarlak masalar (sandalyeli), duvar boyu sedir minderli
	for tp in [Vector3(-3.4, 0, 0.0), Vector3(-3.4, 0, 2.4), Vector3(3.3, 0, 0.6), Vector3(3.3, 0, 2.8)]:
		var p: Vector3 = o + tp + Vector3(0, fy, 0)
		w.cylinder(0.38, 0.04, p + Vector3(0, 0.75, 0), _m(Color(0.95, 0.94, 0.92), 0.25, 0.1), false)
		w.cylinder(0.04, 0.72, p + Vector3(0, 0.37, 0), dark, true)
		w.cylinder(0.22, 0.02, p + Vector3(0, 0.01, 0), dark, false)
		for a in [0.0, PI]:
			var c: Vector3 = p + Vector3(cos(a) * 0.62, 0, 0)
			w.box(Vector3(0.4, 0.04, 0.4), c + Vector3(0, 0.46, 0), wood, false)
			for lx in [-0.16, 0.16]:
				for lz in [-0.16, 0.16]:
					w.box(Vector3(0.03, 0.45, 0.03), c + Vector3(lx, 0.225, lz), dark, false)
			w.box(Vector3(0.04, 0.4, 0.38), c + Vector3(cos(a) * 0.19, 0.68, 0), wood, false)
		w.cylinder(0.035, 0.08, p + Vector3(0.12, 0.81, 0.05), _m(Color(0.97, 0.97, 0.96), 0.3), false)
		w.cylinder(0.06, 0.008, p + Vector3(0.12, 0.775, 0.05), _m(Color(0.97, 0.97, 0.96), 0.3), false)
		w.cylinder(0.03, 0.1, p + Vector3(-0.1, 0.82, -0.08), _m(Color(0.3, 0.6, 0.35), 0.7), false)
	# duvar dekoru: kahve çekirdeği posterleri, sarkıt lambalar, saksı
	for k in 3:
		var fp: = o + Vector3(-HW + 0.03, 1.8, -0.6 + k * 1.3)
		w.box(Vector3(0.02, 0.55, 0.42), fp, _m(Color(0.1, 0.08, 0.06), 0.5), false)
		w.box(Vector3(0.005, 0.48, 0.35), fp + Vector3(0.012, 0, 0), _m([Color(0.55, 0.35, 0.2), Color(0.85, 0.75, 0.55), Color(0.25, 0.4, 0.3)][k], 0.8), false)
	for lp in [Vector3(-3.4, 0, 0.0), Vector3(-3.4, 0, 2.4), Vector3(3.3, 0, 0.6), Vector3(3.3, 0, 2.8)]:
		w.cylinder(0.005, 0.8, o + lp + Vector3(0, H - 0.4, 0), dark, false)
		w.cylinder(0.12, 0.14, o + lp + Vector3(0, H - 0.85, 0), _m(Color(0.1, 0.1, 0.1), 0.4, 0.5), false)
		w.sphere(0.05, o + lp + Vector3(0, H - 0.95, 0), _em(Color(1.0, 0.82, 0.55), 3.0))
	w.cylinder(0.22, 0.5, o + Vector3(-HW + 0.4, 0.25 + fy, -1.6), _m(Color(0.85, 0.85, 0.82), 0.6), false)
	for k in 7:
		w.sphere(0.16, o + Vector3(-HW + 0.4 + cos(k) * 0.12, 0.75 + (k % 3) * 0.15 + fy, -1.6 + sin(k) * 0.12), _m(Color(0.18, 0.45, 0.2), 0.85))

# ------------------------------------------------------------------ PASTANE
static func pastane(w, o: Vector3, fy: float, rng: RandomNumberGenerator, white: Material, wood: Material) -> void:
	var cakes: = [Color(0.98, 0.92, 0.85), Color(0.4, 0.22, 0.12), Color(0.95, 0.55, 0.6), Color(0.98, 0.96, 0.9), Color(0.85, 0.6, 0.25), Color(0.6, 0.8, 0.4)]
	# tezgâh üstü camlı soğuk teşhir dolabı (kasa sağda kalır)
	var dc: = o + Vector3(-0.45, 1.0, CZ)
	w.box(Vector3(2.9, 0.04, 0.62), dc + Vector3(0, 0.02, 0), _m(Color(0.92, 0.9, 0.87), 0.35), false)
	w.box(Vector3(2.9, 0.62, 0.62), dc + Vector3(0, 0.35, 0), _m(Color(0.85, 0.92, 0.95, 0.22), 0.05, 0.3), false)
	w.box(Vector3(2.86, 0.012, 0.56), dc + Vector3(0, 0.36, 0), _m(Color(0.85, 0.92, 0.95, 0.4), 0.05), false)
	w.box(Vector3(2.86, 0.01, 0.56), dc + Vector3(0, 0.655, 0), _em(Color(1.0, 0.95, 0.88), 0.9), false)
	# v0.78.0: vitrinde ve rafta yalnız pastalar ve poğaçalar (Blender modelleri: assets/models/yemek)
	var slices: = ["cikolatali_dilim", "cilekli_dilim"]
	for lv in 2:
		for k in 6:
			var cp: = dc + Vector3(-1.2 + k * 0.48, 0.045 + lv * 0.32, 0)
			if (k + lv) % 3 == 0:
				ShopInteriors.food_model(w, "yas_pasta", cp, 0.4 * k, 0.95)
			elif lv == 0:
				for q in 2:
					ShopInteriors.food_model(w, slices[(k + q) % 2], cp + Vector3(-0.09 + q * 0.18, 0, 0), PI * 0.5 + q * 0.3, 0.9)
			else:
				for q in 6:
					ShopInteriors.food_model(w, ["pogaca_tepsi", "zeytinli_pogaca", "kasarli_pogaca"][k % 3], cp + Vector3(-0.1 + (q % 3) * 0.1, 0, -0.06 + (q / 3) * 0.12), q * 0.9, 0.9)
			w.box(Vector3(0.07, 0.035, 0.004), cp + Vector3(0, 0.02, 0.29), _m(Color(0.98, 0.98, 0.98), 0.6), false)
	# arka duvar: poğaça tepsileri (alt raf), bütün pastalar (üst raf)
	w.box(Vector3(4.6, 0.03, 0.4), o + Vector3(0, 1.5, -HD + 0.22), wood, false)
	w.box(Vector3(4.6, 0.03, 0.4), o + Vector3(0, 1.95, -HD + 0.22), wood, false)
	for k in 4:
		var tp: = o + Vector3(-1.7 + k * 1.15, 1.52, -HD + 0.22)
		w.cylinder(0.24, 0.03, tp, _m(Color(0.75, 0.6, 0.3), 0.3, 0.8), false)
		for b in 7:
			var a: = b * TAU / 7.0
			var off: = Vector3.ZERO if b == 6 else Vector3(cos(a) * 0.14, 0, sin(a) * 0.14)
			ShopInteriors.food_model(w, ["pogaca_tepsi", "zeytinli_pogaca", "kasarli_pogaca", "pogaca_tepsi"][k], tp + Vector3(0, 0.015, 0) + off, a, 0.85)
	for k in 5:
		ShopInteriors.food_model(w, "yas_pasta", o + Vector3(-2.0 + k * 1.0, 1.965, -HD + 0.22), k * 0.7, 0.9)
	# masa ve sandalyeler, pasta kutuları yığını
	for tp in [Vector3(-3.4, 0, 1.4), Vector3(3.4, 0, 1.4), Vector3(-3.4, 0, 3.0)]:
		ShopInteriors._table(w, o + tp + Vector3(0, fy, 0), white, _m(Color(0.85, 0.75, 0.6), 0.6))
		w.cylinder(0.08, 0.01, o + tp + Vector3(0.1, 0.78 + fy, 0), _m(Color(0.98, 0.98, 0.98), 0.3), false)
		ShopInteriors.food_model(w, slices[int(tp.x + 5) % 2], o + tp + Vector3(0.1, 0.785 + fy, 0), 1.2, 0.7)
	for k in 5:
		w.box(Vector3(0.3, 0.12, 0.3), o + Vector3(3.8, 0.06 + k * 0.12 + fy, 3.2), _m(Color(0.98, 0.95, 0.9) if k % 2 == 0 else Color(0.95, 0.75, 0.8), 0.6), false, k * 0.08)
	w.label("TAZE PASTA · POĞAÇA", o + Vector3(0, 2.45, -HD + 0.04), 20, Color(0.6, 0.25, 0.3), 0.0, 1)

# ------------------------------------------------------------------ MANAV
static func manav(w, o: Vector3, fy: float, rng: RandomNumberGenerator, wood: Material) -> void:
	var crate: = _m(Color(0.62, 0.45, 0.26), 0.85)
	var fruits: = [[Color(0.85, 0.1, 0.1), "Elma"], [Color(0.95, 0.6, 0.1), "Portakal"], [Color(0.95, 0.85, 0.2), "Limon"], [Color(0.3, 0.7, 0.2), "Salatalık"],
		[Color(0.85, 0.15, 0.12), "Domates"], [Color(0.5, 0.15, 0.45), "Patlıcan"], [Color(0.95, 0.75, 0.2), "Muz"], [Color(0.25, 0.55, 0.2), "Biber"]]
	# kademeli tezgâhlar: iki yan duvar boyunca eğimli kasa sıraları
	for sx in [-1.0, 1.0]:
		for k in 4:
			for tier in 2:
				var cp: = o + Vector3(sx * (HW - 0.45 - tier * 0.55), 0.55 + tier * 0.25 + fy, -1.6 + k * 1.15)
				w.box(Vector3(0.5, 0.18, 1.0), cp, crate, false)
				var f: Array = fruits[(k * 2 + tier + (0 if sx < 0 else 4)) % fruits.size()]
				var fc: Color = f[0]
				for n in 14:
					var r: = 0.045 + rng.randf() * 0.02
					w.sphere(r, cp + Vector3(rng.randf_range(-0.18, 0.18), 0.1 + r + rng.randf() * 0.03, rng.randf_range(-0.42, 0.42)), _m(fc.lightened(rng.randf_range(-0.08, 0.08)), 0.45))
				if tier == 0:
					w.box(Vector3(0.005, 0.1, 0.18), cp + Vector3(-sx * 0.26, 0.15, 0.3), _m(Color(0.1, 0.1, 0.1), 0.6), false)
					w.label("%s\n%d ₺" % [f[1], 15 + (k * 7) % 30], cp + Vector3(-sx * 0.267, 0.15, 0.3), 9, Color(0.98, 0.9, 0.2), PI * 0.5 * -sx, 1)
			w.box(Vector3(1.1, 0.5, 1.0), o + Vector3(sx * (HW - 0.72), 0.25 + fy, -1.6 + k * 1.15), wood)
	# orta ada: karpuz ve kavun yığını, patates-soğan çuvalları
	for k in 7:
		w.sphere(0.17, o + Vector3(-2.9 + (k % 4) * 0.3, 0.17 + (k / 4) * 0.27 + fy, 1.6 + (k % 2) * 0.05), _m(Color(0.15, 0.45, 0.15), 0.4))
	for k in 3:
		w.box(Vector3(0.4, 0.55, 0.3), o + Vector3(1.8 + k * 0.45, 0.275 + fy, 2.6), _m(Color(0.75, 0.62, 0.42), 0.95), false, k * 0.1)
		for p in 5:
			w.sphere(0.04, o + Vector3(1.8 + k * 0.45 + cos(p) * 0.1, 0.58 + fy, 2.6 + sin(p) * 0.08), _m([Color(0.7, 0.55, 0.3), Color(0.85, 0.75, 0.55), Color(0.6, 0.25, 0.35)][k], 0.8))
	# terazi, kese kâğıtları, tavandan sarkan sarımsak ve biber dizileri
	w.box(Vector3(0.35, 0.08, 0.3), o + Vector3(-0.8, 1.08, CZ + 0.05), _m(Color(0.9, 0.9, 0.92), 0.3), false)
	w.box(Vector3(0.3, 0.02, 0.28), o + Vector3(-0.8, 1.13, CZ + 0.05), _m(Color(0.75, 0.76, 0.78), 0.2, 0.9), false)
	w.box(Vector3(0.12, 0.08, 0.01), o + Vector3(-0.8, 1.1, CZ + 0.205), _em(Color(0.3, 1.0, 0.4), 1.2), false)
	for k in 4:
		w.box(Vector3(0.2, 0.002, 0.3), o + Vector3(0.2, 1.05 + k * 0.003, CZ), _m(Color(0.75, 0.6, 0.4), 0.95), false)
	for k in 5:
		var hp: = o + Vector3(-2.0 + k * 1.0, 0, -HD + 1.0)
		w.cylinder(0.005, 0.5, hp + Vector3(0, H - 0.25, 0), _m(Color(0.6, 0.5, 0.35), 0.9), false)
		for n in 6:
			w.sphere(0.035, hp + Vector3(0, H - 0.55 - n * 0.06, 0), _m(Color(0.95, 0.92, 0.85) if k % 2 == 0 else Color(0.75, 0.1, 0.05), 0.6))
	w.label("TAZE MEYVE · SEBZE", o + Vector3(0, 2.45, -HD + 0.04), 24, Color(0.2, 0.5, 0.2), 0.0, 1)

# ------------------------------------------------------------------ ÇİÇEKÇİ
static func cicek(w, o: Vector3, fy: float, rng: RandomNumberGenerator) -> void:
	var bright: = [Color(0.85, 0.1, 0.15), Color(0.98, 0.6, 0.75), Color(0.98, 0.92, 0.3), Color(0.95, 0.95, 0.95), Color(0.6, 0.3, 0.75), Color(0.98, 0.5, 0.15)]
	# kademeli ahşap merdiven raf: kovalarda kesme çiçekler
	for sx in [-1.0, 1.0]:
		for tier in 3:
			var tz: = -1.4
			while tz < 2.8:
				var bp: = o + Vector3(sx * (HW - 0.35 - tier * 0.45), 0.2 + tier * 0.3 + fy, tz)
				w.box(Vector3(0.42, 0.04, 0.5), bp + Vector3(0, -0.02, 0), _m(Color(0.55, 0.38, 0.22), 0.8), false)
				w.cylinder(0.13, 0.3, bp + Vector3(0, 0.15, 0), _m(Color(0.3, 0.32, 0.35), 0.4, 0.6), false)
				var c: Color = bright[rng.randi() % bright.size()]
				for f in 7:
					var a: = f * TAU / 7.0 + rng.randf() * 0.4
					var rr: = 0.04 + rng.randf() * 0.06
					var sp: = bp + Vector3(cos(a) * rr, 0.6 + rng.randf() * 0.2, sin(a) * rr)
					w.cylinder(0.005, 0.35, sp + Vector3(0, -0.18, 0), _m(Color(0.2, 0.5, 0.2), 0.8), false)
					w.sphere(0.035 + rng.randf() * 0.015, sp, _m(c.lightened(rng.randf_range(-0.1, 0.1)), 0.6))
				tz += 0.55
	# ortada büyük saksı bitkileri (monstera, ficus)
	for k in 3:
		var pp: Vector3 = o + [Vector3(-2.6, fy, 0.4), Vector3(2.6, fy, 0.4), Vector3(2.6, fy, 2.2)][k]
		w.cylinder(0.25, 0.45, pp + Vector3(0, 0.225, 0), _m([Color(0.85, 0.82, 0.78), Color(0.25, 0.25, 0.27), Color(0.75, 0.45, 0.3)][k], 0.6), false)
		w.cylinder(0.02, 0.6, pp + Vector3(0, 0.75, 0), _m(Color(0.35, 0.25, 0.15), 0.9), false)
		for l in 9:
			var a: = l * 0.9
			w.sphere(0.13, pp + Vector3(cos(a) * 0.2, 0.9 + (l % 3) * 0.18, sin(a) * 0.2), _m(Color(0.15, 0.45, 0.18).lightened((l % 3) * 0.05), 0.75))
	# tezgâh: buket sarma kâğıtları, kurdele makarası, makas; arka duvarda soğutma dolabı
	for k in 3:
		w.box(Vector3(0.5, 0.002, 0.4), o + Vector3(-0.5 + k * 0.02, 1.05 + k * 0.003, CZ), _m([Color(0.95, 0.9, 0.85), Color(0.85, 0.75, 0.85), Color(0.7, 0.55, 0.4)][k], 0.9), false, k * 0.15)
	_rc(w, 0.06, 0.04, o + Vector3(0.3, 1.07, CZ + 0.15), _m(Color(0.85, 0.15, 0.25), 0.4), Vector3(PI * 0.5, 0, 0))
	BusinessDecor._cooler(w, o + Vector3(-3.2, fy, -HD + 0.6), "sut", rng)
	w.label("BUKET · SAKSI · ORGANİZASYON", o + Vector3(1.0, 2.45, -HD + 0.04), 18, Color(0.75, 0.2, 0.45), 0.0, 1)

# ------------------------------------------------------------------ KIRTASİYE
static func kirtasiye(w, o: Vector3, fy: float, rng: RandomNumberGenerator, wood: Material) -> void:
	var bright: = [Color(0.85, 0.15, 0.1), Color(0.95, 0.75, 0.1), Color(0.15, 0.45, 0.85), Color(0.2, 0.65, 0.3), Color(0.95, 0.95, 0.9), Color(0.6, 0.2, 0.6)]
	# sol: defter ve kitap duvarı
	ShopInteriors._shelf_wall(w, o, -1.0, wood, bright, rng)
	# sağ: kalem standı, boya setleri, okul çantaları askıda
	w.box(Vector3(0.4, 2.2, 5.0), o + Vector3(HW - 0.22, 1.1 + fy, 0.6), _m(Color(0.95, 0.95, 0.93), 0.5))
	for row in 6:
		for k in 16:
			var hp: = o + Vector3(HW - 0.45, 0.5 + row * 0.28 + fy, -1.6 + k * 0.28)
			w.box(Vector3(0.02, 0.03, 0.02), hp + Vector3(0.02, 0.05, 0), _m(Color(0.6, 0.6, 0.62), 0.3, 0.8), false)
			if rng.randf() < 0.8:
				w.box(Vector3(0.015, 0.2, 0.12), hp + Vector3(-0.01, -0.06, 0), _m(bright[(row + k) % bright.size()], 0.5), false)
	for k in 3:
		var bp: = o + Vector3(1.6 + k * 0.7, 1.7 + fy, -HD + 0.3)
		w.box(Vector3(0.38, 0.45, 0.18), bp, _m([Color(0.15, 0.3, 0.75), Color(0.85, 0.2, 0.35), Color(0.2, 0.6, 0.3)][k], 0.7), false)
		w.box(Vector3(0.3, 0.12, 0.02), bp + Vector3(0, -0.05, 0.1), _m(Color(0.1, 0.1, 0.12), 0.6), false)
		w.box(Vector3(0.04, 0.2, 0.02), bp + Vector3(0, 0.3, -0.05), _m(Color(0.1, 0.1, 0.12), 0.6), false)
	w.label("OKUL ÇANTALARI", o + Vector3(2.3, 2.15 + fy, -HD + 0.04), 14, Color(0.15, 0.3, 0.6), 0.0, 1)
	# orta: fotokopi makinesi, kâğıt yığınları, kalemlik masası
	w.box(Vector3(0.9, 1.0, 0.65), o + Vector3(-2.2, 0.5 + fy, 1.6), _m(Color(0.88, 0.88, 0.86), 0.4))
	w.box(Vector3(0.85, 0.12, 0.6), o + Vector3(-2.2, 1.06 + fy, 1.6), _m(Color(0.25, 0.25, 0.27), 0.4), false)
	w.box(Vector3(0.25, 0.1, 0.01), o + Vector3(-1.95, 0.95 + fy, 1.93), _em(Color(0.4, 0.8, 1.0), 1.0), false)
	for k in 4:
		w.box(Vector3(0.3, 0.06, 0.21), o + Vector3(-2.5, 1.15 + k * 0.06 + fy, 1.55), _m(Color(0.98, 0.98, 0.97), 0.8), false, k * 0.05)
	w.label("FOTOKOPİ · ÇIKTI · CİLT", o + Vector3(-2.2, 1.45 + fy, 1.94), 14, Color(0.1, 0.1, 0.1), 0.0, 1)
	w.box(Vector3(1.2, 0.8, 0.7), o + Vector3(2.4, 0.4 + fy, 1.8), wood)
	for k in 12:
		w.cylinder(0.04, 0.12, o + Vector3(1.9 + (k % 6) * 0.2, 0.86 + fy, 1.65 + (k / 6) * 0.3), _m(Color(0.25, 0.25, 0.28), 0.4, 0.4), false)
		for p in 4:
			w.cylinder(0.004, 0.15, o + Vector3(1.9 + (k % 6) * 0.2 + (p - 1.5) * 0.012, 0.95 + fy, 1.65 + (k / 6) * 0.3), _m(bright[(k + p) % bright.size()], 0.4), false)
	w.label("LOTO · İDDAA · GAZETE", o + Vector3(-1.2, 2.45, -HD + 0.04), 16, Color(0.2, 0.2, 0.25), 0.0, 1)

# ------------------------------------------------------------------ EMLAK / OTO YIKAMA OFİSİ
static func emlak(w, o: Vector3, fy: float, rng: RandomNumberGenerator, wood: Material, dark: Material, wash: bool) -> void:
	# iki çalışma masası (monitör, telefon, dosyalar), müşteri koltukları
	for k in 2:
		var dx: = -2.8 + k * 5.6
		var dp: = o + Vector3(dx, fy, 0.6)
		w.box(Vector3(1.5, 0.05, 0.75), dp + Vector3(0, 0.76, 0), wood, true)
		for lx in [-0.7, 0.7]:
			w.box(Vector3(0.04, 0.74, 0.7), dp + Vector3(lx, 0.37, 0), dark, false)
		DeskSetup.build(w, dp + Vector3(0, 0.785, 0), 0.0, 0.75, 1.5, true)
		DeskSetup.chair(w, dp + Vector3(0, 0, -0.65), 0.0, Color(0.15, 0.15, 0.17))
		for c in 2:
			var cp: = dp + Vector3(-0.35 + c * 0.7, 0, 1.0)
			w.box(Vector3(0.48, 0.42, 0.48), cp + Vector3(0, 0.21, 0), _m(Color(0.3, 0.2, 0.15), 0.6))
			w.box(Vector3(0.48, 0.4, 0.08), cp + Vector3(0, 0.62, 0.2), _m(Color(0.3, 0.2, 0.15), 0.6), false)
	# vitrin panosu: ilanlar (ev fotoğrafı + fiyat)
	for k in 8:
		var ap: = o + Vector3(-HW + 0.03, 1.2 + (k / 4) * 0.7, -2.4 + (k % 4) * 0.9)
		w.box(Vector3(0.01, 0.6, 0.75), ap, _m(Color(0.97, 0.97, 0.95), 0.7), false)
		w.box(Vector3(0.005, 0.32, 0.6), ap + Vector3(0.008, 0.08, 0), _m(Color.from_hsv(0.08 + k * 0.07, 0.35, 0.7), 0.8), false)
		if not wash:
			w.label("%s+1  ·  %d.000 ₺" % [str(1 + k % 4), 3 + k * 4], ap + Vector3(0.012, -0.18, 0), 10, Color(0.6, 0.1, 0.1), PI * 0.5, 1)
	# dosya dolabı, kahve köşesi, saksı
	w.box(Vector3(0.5, 1.3, 0.6), o + Vector3(HW - 0.35, 0.65 + fy, -2.6), _m(Color(0.55, 0.57, 0.6), 0.4, 0.5))
	for d in 4:
		w.box(Vector3(0.01, 0.02, 0.2), o + Vector3(HW - 0.61, 0.25 + d * 0.3 + fy, -2.6), _m(Color(0.75, 0.75, 0.78), 0.3, 0.8), false)
	w.box(Vector3(0.6, 0.85, 0.45), o + Vector3(HW - 0.35, 0.425 + fy, 2.6), wood)
	w.box(Vector3(0.25, 0.3, 0.25), o + Vector3(HW - 0.35, 1.0 + fy, 2.6), _m(Color(0.1, 0.1, 0.11), 0.3, 0.5), false)
	for k in 3:
		w.cylinder(0.03, 0.07, o + Vector3(HW - 0.45 + k * 0.08, 0.89 + fy, 2.4), _m(Color(0.97, 0.97, 0.96), 0.3), false)
	w.cylinder(0.2, 0.45, o + Vector3(-HW + 0.35, 0.225 + fy, 2.3), _m(Color(0.85, 0.82, 0.78), 0.6), false)
	for l in 8:
		w.sphere(0.15, o + Vector3(-HW + 0.35 + cos(l) * 0.12, 0.7 + (l % 3) * 0.16 + fy, 2.3 + sin(l) * 0.12), _m(Color(0.18, 0.45, 0.2), 0.85))
	w.label("OTO YIKAMA · RANDEVU" if wash else "SATILIK · KİRALIK · TAPU İŞLEMLERİ", o + Vector3(0, 2.45, -HD + 0.04), 18, Color(0.2, 0.25, 0.4), 0.0, 1)

# ------------------------------------------------------------------ SPOR SALONU
static func spor(w, o: Vector3, fy: float, rng: RandomNumberGenerator, dark: Material) -> void:
	var rubber: = _m(Color(0.12, 0.12, 0.13), 0.95)
	var steel: = _m(Color(0.6, 0.62, 0.65), 0.3, 0.85)
	var red: = _m(Color(0.75, 0.1, 0.1), 0.5)
	w.box(Vector3(HW * 2 - 0.2, 0.02, 5.4), o + Vector3(0, 0.01 + fy, 1.0), rubber, false)
	# ayna duvarı (arka)
	w.box(Vector3(5.6, 1.8, 0.03), o + Vector3(-1.6, 1.4, -HD + 0.03), _m(Color(0.8, 0.88, 0.92), 0.02, 1.0), false)
	# koşu bandı x2
	for k in 2:
		var tp: = o + Vector3(-3.8, fy, -0.6 + k * 1.3)
		w.box(Vector3(0.7, 0.18, 1.7), tp + Vector3(0, 0.09, 0), _m(Color(0.15, 0.15, 0.16), 0.5))
		w.box(Vector3(0.55, 0.01, 1.5), tp + Vector3(0, 0.185, 0), rubber, false)
		for sx in [-0.32, 0.32]:
			w.box(Vector3(0.05, 1.1, 0.05), tp + Vector3(sx, 0.7, -0.75), steel, false)
		w.box(Vector3(0.7, 0.3, 0.12), tp + Vector3(0, 1.3, -0.78), _m(Color(0.15, 0.15, 0.16), 0.5), false)
		w.box(Vector3(0.3, 0.18, 0.01), tp + Vector3(0, 1.32, -0.715), _em(Color(0.3, 0.7, 1.0), 1.0), false)
	# bench press + bar + plakalar
	var bp: = o + Vector3(1.9, fy, 1.2)
	w.box(Vector3(0.35, 0.08, 1.2), bp + Vector3(0, 0.45, 0), red)
	w.box(Vector3(0.06, 0.42, 0.06), bp + Vector3(0, 0.21, -0.4), steel, false)
	w.box(Vector3(0.06, 0.42, 0.06), bp + Vector3(0, 0.21, 0.4), steel, false)
	for sx in [-0.55, 0.55]:
		w.box(Vector3(0.05, 1.2, 0.05), bp + Vector3(sx, 0.6, -0.5), steel, false)
	_rc(w, 0.015, 1.9, bp + Vector3(0, 1.1, -0.5), steel, Vector3(0, 0, PI * 0.5))
	for sx in [-0.8, -0.73, 0.73, 0.8]:
		_rc(w, 0.2, 0.05, bp + Vector3(sx, 1.1, -0.5), rubber, Vector3(0, 0, PI * 0.5))
	# dambıl rafı (sağ duvar)
	w.box(Vector3(0.5, 0.7, 2.6), o + Vector3(HW - 0.35, 0.35 + fy, 0.4), _m(Color(0.15, 0.15, 0.16), 0.5))
	for k in 10:
		var dz: = -0.75 + k * 0.25
		var r: = 0.05 + k * 0.006
		for tier in 2:
			var dp: = o + Vector3(HW - 0.35, 0.72 + fy - tier * 0.35, dz)
			_rc(w, r, 0.05, dp + Vector3(-0.12, 0, 0), rubber, Vector3(0, 0, PI * 0.5))
			_rc(w, r, 0.05, dp + Vector3(0.12, 0, 0), rubber, Vector3(0, 0, PI * 0.5))
			_rc(w, 0.015, 0.22, dp, steel, Vector3(0, 0, PI * 0.5))
	# boks torbası, kettlebell, minder, havlu
	w.cylinder(0.25, 1.1, o + Vector3(-1.8, 1.6, 2.6), red)
	w.box(Vector3(0.04, 1.0, 0.04), o + Vector3(-1.8, 2.65, 2.6), dark, false)
	for k in 4:
		w.sphere(0.1 + k * 0.015, o + Vector3(2.2 + k * 0.35, 0.12 + k * 0.015 + fy, 3.1), _m(Color(0.15, 0.15, 0.16), 0.4, 0.4))
	w.box(Vector3(1.8, 0.04, 0.6), o + Vector3(2.2, 0.03 + fy, 2.5), _m(Color(0.15, 0.3, 0.6), 0.9), false)
	w.label("NO PAIN NO GAIN", o + Vector3(-1.6, 2.42, -HD + 0.06), 22, Color(0.85, 0.15, 0.1), 0.0, 2)
	# v0.78.0: bu salonun aletleri de Demir Spor Salonu gibi çalışır (GymSystem: "<alet>@<salon>")
	var site: = "s%d_%d" % [int(round(o.x)), int(round(o.z))]
	var st: = {
		"kosu": [o + Vector3(-3.8, fy + 0.19, -0.6 + 0.15), PI],
		"bench": [bp + Vector3(0, 0, 0.75), PI],
		"dambil": [o + Vector3(HW - 1.05, fy, 0.4), PI * 0.5],
		"torba": [o + Vector3(-1.8, fy, 1.95), 0.0],
	}
	if not w.points.has("gym_sites"):
		w.points["gym_sites"] = []
	for id in st:
		var full: String = id + "@" + site
		w.points["gym_" + full] = st[id][0]
		w.points["gymy_" + full] = st[id][1]
		(w.points["gym_sites"] as Array).append(full)
	w.points["gymm_bench@" + site] = bp + Vector3(0, 0, -0.1)
	w.points["gymmy_bench@" + site] = PI

# ------------------------------------------------------------------ v0.78.1: DÖVÜŞ SALONU
## Satıcısız dövüş salonu: ring (1'e 1 idman), tavan rayında üç ağır torba (sarkaç fiziği: HeavyBag),
## iki koşu bandı, hız topu, ayna, eldiven/sargı rafı. Bütün donanım Blender'da (anim_blender/dovus_kur.py).
## Noktalar dünya uzayında (ters çevrilmiş dükkânlarda w.fp/w.fyaw ile) yazılır; DovusSalonu çalışma anında kurar.
static func _dmodel(w, nm: String, pos: Vector3, yaw: float) -> void:
	var am: ArrayMesh = ShopInteriors.glb_mesh("res://assets/models/dovus/%s.glb" % nm)
	if am == null:
		return
	var mi: = MeshInstance3D.new()
	mi.mesh = am
	mi.position = w.fp(pos)
	mi.rotation.y = w.fyaw(yaw)
	mi.visibility_range_end = 45.0
	w.geo_root.add_child(mi)

static func _ramp(w, center: Vector3, size: Vector3, tilt: float, yaw: float) -> void:
	var sb: = StaticBody3D.new()
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	sb.add_child(cs)
	sb.transform = Transform3D(Basis(Vector3.UP, w.fyaw(yaw)) * Basis(Vector3.RIGHT, tilt), w.fp(center))
	w.geo_root.add_child(sb)

static func dovus(w, o: Vector3, fy: float) -> void:
	var rubber: = _m(Color(0.1, 0.1, 0.11), 0.95)
	var red: = _m(Color(0.5, 0.05, 0.05), 0.9)
	w.box(Vector3(HW * 2 - 0.2, 0.02, HD * 2 - 0.2), o + Vector3(0, 0.01 + fy, 0), rubber, false)
	w.box(Vector3(3.0, 0.022, 5.6), o + Vector3(3.4, 0.012 + fy, -1.0), red, false)        # torba alanı minderi
	# ring (sol arka): platform çarpışması + merdivene görünmez rampa
	var rc: = o + Vector3(-2.45, fy, -1.7)
	_dmodel(w, "ring", rc, 0.0)
	ShopInteriors._collider_box(w, Vector3(4.4, 0.5, 4.4), rc + Vector3(0, 0.25, 0))
	_ramp(w, rc + Vector3(1.73, 0.24, 2.48), Vector3(0.66, 0.06, 0.78), 0.72, 0.0)
	# köşe direkleri
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			ShopInteriors._collider_box(w, Vector3(0.12, 1.3, 0.12), rc + Vector3(sx * 2.08, 1.15, sz * 2.08))
	InteriorBuilder.omni(w, rc + Vector3(0, 2.9, 0), 6.0, 1.3, Color(1.0, 0.96, 0.88))
	# tavan rayı ve torbalar (sağ)
	_dmodel(w, "torba_rayi", o + Vector3(3.55, H, -1.3), PI * 0.5)
	var site: = "d%d_%d" % [int(round(w.fp(o).x)), int(round(w.fp(o).z))]
	var info: = {"o": w.fp(o), "bags": [], "kosu": [], "site": site}
	if not w.points.has("gym_sites"):
		w.points["gym_sites"] = []
	var bz: = [-3.0, -1.4, 0.2]
	for k in 3:
		(info["bags"] as Array).append(w.fp(o + Vector3(3.55, H - 0.12, bz[k])))
		var full: = "torba@%s_%d" % [site, k]
		w.points["gym_" + full] = w.fp(o + Vector3(2.75, fy, bz[k]))
		w.points["gymy_" + full] = w.fyaw(PI * 0.5)
		(w.points["gym_sites"] as Array).append(full)
	# koşu bantları (sol ön, koşucu arkaya bakar)
	for k in 2:
		var tp: = o + Vector3(-4.15 + k * 1.15, fy, 2.6)
		_dmodel(w, "kosu_bandi", tp, 0.0)
		ShopInteriors._collider_box(w, Vector3(0.78, 0.2, 1.85), tp + Vector3(0, 0.1, 0))
		var full2: = "kosu@%s_%d" % [site, k]
		w.points["gym_" + full2] = w.fp(tp + Vector3(0, 0.19, 0.15))
		w.points["gymy_" + full2] = w.fyaw(PI)
		(w.points["gym_sites"] as Array).append(full2)
	# hız topu (arka duvar), ayna, yazılar
	_dmodel(w, "hiz_topu", o + Vector3(1.4, fy, - HD + 0.02), 0.0)
	var fullh: = "hiztopu@%s" % site
	w.points["gym_" + fullh] = w.fp(o + Vector3(1.4, fy, - HD + 0.95))
	w.points["gymy_" + fullh] = w.fyaw(PI)
	(w.points["gym_sites"] as Array).append(fullh)
	w.box(Vector3(1.6, 1.7, 0.02), o + Vector3(3.3, 1.45, - HD + 0.03), _m(Color(0.8, 0.88, 0.92), 0.02, 1.0), false)
	w.label("DİSİPLİN · SABIR · SAYGI", o + Vector3(1.0, 2.75, - HD + 0.05), 20, Color(0.85, 0.15, 0.1), 0.0, 2)
	# ring: idman noktaları (oyuncu ve antrenör karşılıklı)
	var fullr: = "ring@%s" % site
	w.points["gym_" + fullr] = w.fp(rc + Vector3(0, 0.5, 0.75))
	w.points["gymy_" + fullr] = w.fyaw(PI)
	(w.points["gym_sites"] as Array).append(fullr)
	info["ring_coach"] = w.fp(rc + Vector3(0, 0.5, -0.55))
	info["ring_coach_yaw"] = w.fyaw(0.0)
	info["coach_idle"] = w.fp(rc + Vector3(0.9, 0.5, 0.2))
	info["coach_idle_yaw"] = w.fyaw(0.0)
	# eldiven ve sargı rafı (sağ ön duvar): ücret güven kutusuna
	_dmodel(w, "eldiven_rafi", o + Vector3(HW - 0.12, fy, 2.6), - PI * 0.5)
	info["raf"] = w.fp(o + Vector3(HW - 0.75, fy, 2.6))
	# bekleme bankı (ön sağ)
	w.box(Vector3(1.4, 0.06, 0.4), o + Vector3(2.0, 0.45 + fy, HD - 0.4), _m(Color(0.42, 0.27, 0.15), 0.6))
	if not w.points.has("dovus_sites"):
		w.points["dovus_sites"] = []
	(w.points["dovus_sites"] as Array).append(info)

# ------------------------------------------------------------------ TERZİ
static func terzi(w, o: Vector3, fy: float, rng: RandomNumberGenerator, wood: Material, dark: Material) -> void:
	var bright: = [Color(0.2, 0.25, 0.45), Color(0.55, 0.15, 0.15), Color(0.3, 0.3, 0.32), Color(0.75, 0.65, 0.5), Color(0.15, 0.35, 0.25)]
	# mankenler (gövde + boyun + sehpa), üzerinde ceket
	for k in 3:
		var mp: = o + Vector3(-3.6 + k * 1.1, fy, 1.6)
		w.cylinder(0.18, 0.03, mp + Vector3(0, 0.02, 0), dark, false)
		w.cylinder(0.02, 0.9, mp + Vector3(0, 0.47, 0), dark, false)
		w.cylinder(0.16, 0.55, mp + Vector3(0, 1.2, 0), _m(bright[k], 0.85), false)
		w.sphere(0.17, mp + Vector3(0, 1.45, 0), _m(bright[k], 0.85))
		w.cylinder(0.05, 0.1, mp + Vector3(0, 1.62, 0), _m(Color(0.9, 0.85, 0.75), 0.6), false)
		w.box(Vector3(0.02, 0.4, 0.01), mp + Vector3(0, 1.25, 0.16), _m(Color(0.95, 0.95, 0.95), 0.6), false)
	# kumaş topları duvarı
	w.box(Vector3(0.08, 2.2, 3.8), o + Vector3(HW - 0.05, 1.1 + fy, 0.2), wood)
	for row in 4:
		w.box(Vector3(0.5, 0.03, 3.8), o + Vector3(HW - 0.3, 0.31 + row * 0.5 + fy, 0.2), wood, false)
		for k in 8:
			_rc(w, 0.08, 0.45, o + Vector3(HW - 0.32, 0.405 + row * 0.5 + fy, -1.4 + k * 0.45), _m(Color.from_hsv(rng.randf(), rng.randf_range(0.2, 0.6), rng.randf_range(0.3, 0.8)), 0.9), Vector3(0, 0, PI * 0.5))
	# dikiş makinesi masası ve ütü masası
	var sm: = o + Vector3(-3.8, fy, -0.6)
	w.box(Vector3(1.2, 0.05, 0.6), sm + Vector3(0, 0.75, 0), wood, true)
	for lx in [-0.55, 0.55]:
		w.box(Vector3(0.04, 0.74, 0.55), sm + Vector3(lx, 0.37, 0), dark, false)
	w.box(Vector3(0.45, 0.25, 0.18), sm + Vector3(0, 0.9, 0), _m(Color(0.1, 0.1, 0.11), 0.3, 0.3), false)
	w.box(Vector3(0.12, 0.35, 0.18), sm + Vector3(0.18, 1.0, 0), _m(Color(0.1, 0.1, 0.11), 0.3, 0.3), false)
	w.box(Vector3(0.3, 0.12, 0.18), sm + Vector3(0.0, 1.13, 0), _m(Color(0.1, 0.1, 0.11), 0.3, 0.3), false)
	w.label("DİKİŞ", sm + Vector3(0, 0.92, 0.095), 10, Color(0.85, 0.7, 0.3), 0.0, 1)
	var ib: = o + Vector3(2.4, fy, 2.6)
	w.box(Vector3(1.3, 0.04, 0.35), ib + Vector3(0, 0.85, 0), _m(Color(0.75, 0.75, 0.78), 0.8), false)
	w.box(Vector3(0.03, 0.85, 0.3), ib + Vector3(-0.4, 0.42, 0), dark, false, 0.0)
	w.box(Vector3(0.03, 0.85, 0.3), ib + Vector3(0.4, 0.42, 0), dark, false, 0.0)
	w.box(Vector3(0.22, 0.1, 0.12), ib + Vector3(0.4, 0.92, 0), _m(Color(0.85, 0.85, 0.88), 0.3, 0.6), false)
	# askılık: takım elbiseler
	w.box(Vector3(2.4, 0.03, 0.03), o + Vector3(-1.2, 1.9, -HD + 0.35), _m(Color(0.6, 0.62, 0.65), 0.3, 0.85), false)
	for k in 8:
		w.box(Vector3(0.05, 0.85, 0.45), o + Vector3(-2.2 + k * 0.28, 1.45, -HD + 0.35), _m(bright[k % bright.size()].darkened(0.2), 0.9), false)
	# tezgâh: makas, mezura, iğnelik
	w.box(Vector3(0.18, 0.01, 0.06), o + Vector3(-0.5, 1.055, CZ), _m(Color(0.75, 0.76, 0.78), 0.2, 0.9), false, 0.5)
	w.cylinder(0.04, 0.02, o + Vector3(0.0, 1.06, CZ + 0.1), _m(Color(0.95, 0.85, 0.2), 0.5), false)
	w.sphere(0.04, o + Vector3(0.3, 1.08, CZ - 0.1), _m(Color(0.85, 0.15, 0.2), 0.7))
	w.label("TADİLAT · DİKİM · KURU TEMİZLEME", o + Vector3(1.6, 2.45, -HD + 0.04), 16, Color(0.2, 0.2, 0.3), 0.0, 1)

# ------------------------------------------------------------------ KUYUMCU
static func kuyumcu(w, o: Vector3, fy: float, rng: RandomNumberGenerator, glass: Material) -> void:
	var walnut: = _m(Color(0.16, 0.1, 0.06), 0.3)
	var gold: = _m(Color(0.95, 0.75, 0.3), 0.15, 1.0)
	var velvet: = _m(Color(0.1, 0.08, 0.12), 0.9)
	# U şeklinde ışıklı vitrinler
	for vp in [[Vector3(-3.6, 0, 0.6), 0.0], [Vector3(3.6, 0, 0.6), 0.0], [Vector3(-HW + 0.45, 0, -1.0), PI * 0.5]]:
		var p: Vector3 = o + vp[0] + Vector3(0, fy, 0)
		var yaw: float = vp[1]
		w.box(Vector3(1.6, 0.9, 0.6), p + Vector3(0, 0.45, 0), walnut, true, yaw)
		w.box(Vector3(1.55, 0.02, 0.55), p + Vector3(0, 0.91, 0), velvet, false, yaw)
		w.box(Vector3(1.6, 0.32, 0.6), p + Vector3(0, 1.07, 0), glass, false, yaw)
		w.box(Vector3(1.55, 0.01, 0.55), p + Vector3(0, 1.225, 0), _em(Color(1.0, 0.95, 0.85), 1.5), false, yaw)
		for g in 8:
			var gp: = p + Vector3(0, 0.93, 0) + Vector3(-0.65 + g * 0.18, 0, -0.1 + (g % 2) * 0.18).rotated(Vector3.UP, yaw)
			if g % 3 == 0:
				_rc(w, 0.03, 0.006, gp + Vector3(0, 0.03, 0), gold, Vector3(PI * 0.5, 0, 0))   # yüzük
				w.sphere(0.008, gp + Vector3(0, 0.04, 0), _em(Color(0.9, 0.95, 1.0), 2.0))
			elif g % 3 == 1:
				for c in 6:
					w.sphere(0.006, gp + Vector3(cos(c) * 0.04, 0.01, sin(c) * 0.04), gold)   # kolye
			else:
				w.cylinder(0.035, 0.01, gp + Vector3(0, 0.005, 0), gold, false)   # bilezik
	# arka duvar: aynalı panolar ve kolye standları
	w.box(Vector3(4.2, 1.4, 0.03), o + Vector3(0, 1.85, -HD + 0.03), _m(Color(0.25, 0.18, 0.12), 0.3), false)
	for k in 5:
		var sp: = o + Vector3(-1.6 + k * 0.8, 1.7, -HD + 0.12)
		w.box(Vector3(0.22, 0.4, 0.12), sp, velvet, false)
		for c in 9:
			var a: = lerpf(-1.1, 1.1, c / 8.0)
			w.sphere(0.008, sp + Vector3(sin(a) * 0.07, 0.1 - cos(a) * 0.1 + 0.1, 0.065), gold)
	# kasa, altın terazisi, fiyat ekranı
	w.box(Vector3(0.9, 1.2, 0.8), o + Vector3(HW - 0.6, 0.6 + fy, -HD + 0.6), _m(Color(0.3, 0.32, 0.35), 0.3, 0.8))
	_rc(w, 0.12, 0.05, o + Vector3(HW - 0.6, 0.8 + fy, -HD + 1.02), _m(Color(0.8, 0.7, 0.3), 0.2, 0.9), Vector3(PI * 0.5, 0, 0))
	w.box(Vector3(0.25, 0.08, 0.2), o + Vector3(-0.6, 1.08, CZ), _m(Color(0.9, 0.9, 0.92), 0.3), false)
	w.cylinder(0.07, 0.01, o + Vector3(-0.6, 1.13, CZ), gold, false)
	w.box(Vector3(1.3, 0.45, 0.04), o + Vector3(3.2, 1.9, -HD + 0.05), _m(Color(0.05, 0.05, 0.06), 0.3), false)
	w.label("GRAM ALTIN  4.120 ₺\nÇEYREK  6.740 ₺", o + Vector3(3.2, 1.9, -HD + 0.08), 13, Color(1.0, 0.82, 0.35), 0.0, 1)
	w.label("22 AYAR · PIRLANTA · SAAT", o + Vector3(0, 2.4, -HD + 0.06), 16, Color(1, 0.85, 0.4), 0.0, 1)

# ------------------------------------------------------------------ genel dükkân (sınıfsız)
static func genel(w, o: Vector3, fy: float, rng: RandomNumberGenerator, wood: Material) -> void:
	var bright: = [Color(0.85, 0.15, 0.1), Color(0.95, 0.75, 0.1), Color(0.15, 0.45, 0.85), Color(0.2, 0.65, 0.3), Color(0.95, 0.95, 0.9), Color(0.6, 0.2, 0.6)]
	ShopInteriors._shelf_wall(w, o, -1.0, wood, bright, rng)
	BusinessDecor._gondola(w, o + Vector3(2.6, fy, 0.8), 2.6, ["gida", "konserve"], rng)
	for k in 2:
		var fx: = 2.6 + k * 0.9
		w.box(Vector3(0.85, 2.0, 0.7), o + Vector3(fx, 1.0 + fy, -HD + 0.45), _m(Color(0.85, 0.87, 0.9), 0.3, 0.4))
		w.box(Vector3(0.75, 1.7, 0.02), o + Vector3(fx, 1.1 + fy, -HD + 0.81), _em(Color(0.7, 0.9, 1.0), 0.7), false)
		for lv in 4:
			var x: = fx - 0.32
			while x < fx + 0.32:
				BusinessDecor._bottle(w, o + Vector3(x, 0.4 + lv * 0.42 + fy, -HD + 0.6), 0.22, 0.03, Color.from_hsv(rng.randf(), 0.7, 0.8), Color(0.9, 0.9, 0.9))
				x += 0.09

## yatık silindir (kumaş topu, dambıl plakası vb.)
static func _rc(w, r: float, h: float, c: Vector3, mat: Material, rot: Vector3) -> void:
	var m: = CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = h
	m.radial_segments = 12
	m.rings = 1
	w._batch(m, Transform3D(Basis.from_euler(rot), w.fp(c)), mat)

# ------------------------------------------------------------------ oyuncunun işletmelerine ek donanım (her seviyede)
static func biz_extra(w, o: Vector3, fy: float, kind: String, rng: RandomNumberGenerator) -> void:
	var steel: = _m(Color(0.6, 0.62, 0.65), 0.3, 0.85)
	var black: = _m(Color(0.08, 0.08, 0.09), 0.5)
	match kind:
		"yedekparca":
			# motor teşhir sehpası: blok, silindir kapağı, kasnak, egzoz manifoldu
			var ep: = o + Vector3(2.6, fy, 0.5)
			w.box(Vector3(0.9, 0.6, 0.7), ep + Vector3(0, 0.3, 0), _m(Color(0.2, 0.2, 0.22), 0.6))
			w.box(Vector3(0.6, 0.38, 0.42), ep + Vector3(0, 0.79, 0), _m(Color(0.45, 0.46, 0.48), 0.45, 0.7), false)
			w.box(Vector3(0.62, 0.08, 0.3), ep + Vector3(0, 1.02, 0), _m(Color(0.75, 0.12, 0.1), 0.4, 0.4), false)
			_rc(w, 0.11, 0.04, ep + Vector3(0.33, 0.78, 0.05), black, Vector3(0, 0, PI * 0.5))
			for k in 4:
				w.box(Vector3(0.04, 0.04, 0.12), ep + Vector3(-0.22 + k * 0.15, 0.8, 0.26), steel, false)
			w.label("MOTOR · AKÜ · BALATA", ep + Vector3(0, 0.45, 0.36), 12, Color(0.95, 0.6, 0.2), 0.0, 1)
			# akü yığını ve yağ bidonu piramidi
			for k in 6:
				var bp: = o + Vector3(-3.3 + (k % 3) * 0.36, 0.12 + (k / 3) * 0.24 + fy, 3.0)
				w.box(Vector3(0.32, 0.22, 0.18), bp, black, false)
				w.box(Vector3(0.32, 0.03, 0.18), bp + Vector3(0, 0.12, 0), _m(Color(0.15, 0.45, 0.85), 0.4), false)
			for row in 3:
				for k in 4 - row:
					var cp: = o + Vector3(1.0 + k * 0.2 + row * 0.1, 0.1 + row * 0.2 + fy, 3.3)
					w.box(Vector3(0.16, 0.2, 0.1), cp, _m([Color(0.95, 0.75, 0.1), Color(0.15, 0.35, 0.75), Color(0.85, 0.15, 0.1)][row], 0.35), false)
		"eticaret":
			# streçlenmiş palet, balonlu naylon rulosu, kargo poşetleri
			var pp: = o + Vector3(-2.4, fy, 2.6)
			for k in 3:
				w.box(Vector3(1.2, 0.04, 1.0), pp + Vector3(0, 0.02 + k * 0.06, 0), _m(Color(0.7, 0.55, 0.35), 0.9), false)
			for b in 8:
				var s: = 0.42
				w.box(Vector3(s, s * 0.8, s), pp + Vector3(-0.3 + (b % 2) * 0.6, 0.35 + (b / 4) * 0.34, -0.22 + ((b / 2) % 2) * 0.44), _m(Color(0.72, 0.56, 0.37), 0.9), false)
			w.box(Vector3(1.22, 0.72, 0.92), pp + Vector3(0, 0.52, 0), _m(Color(0.85, 0.9, 0.95, 0.25), 0.05), false)
			ShopInteriors._collider_box(w, Vector3(1.2, 0.9, 1.0), pp + Vector3(0, 0.45, 0))
			_rc(w, 0.25, 1.1, o + Vector3(-0.9, 0.25 + fy, 3.2), _m(Color(0.9, 0.95, 1.0, 0.6), 0.2), Vector3(0, 0, PI * 0.5))
			for k in 5:
				w.box(Vector3(0.3, 0.4, 0.01), o + Vector3(1.6 + k * 0.05, 1.5, -HD + 0.04 + k * 0.004), _m(Color(0.95, 0.75, 0.15), 0.6), false)
		"oyuncak":
			# tavanda balon demetleri, sallanan at, oyuncak tren rayı
			for bc in [Vector3(-2.6, 0, 2.4), Vector3(2.6, 0, 0.4), Vector3(0, 0, -0.6)]:
				for b in 7:
					var a: = b * 0.9
					var bp: Vector3 = o + bc + Vector3(cos(a) * 0.18, H - 0.45 - (b % 3) * 0.12, sin(a) * 0.18)
					w.sphere(0.11, bp, _m(Color.from_hsv(b * 0.14, 0.75, 0.95), 0.25))
					w.box(Vector3(0.004, 0.25, 0.004), bp + Vector3(0, 0.2, 0), _m(Color(0.9, 0.9, 0.9), 0.5), false)
			var hp: = o + Vector3(-2.8, fy, 2.3)
			w.box(Vector3(0.9, 0.05, 0.12), hp + Vector3(0, 0.04, -0.2), _m(Color(0.75, 0.15, 0.12), 0.5), false)
			w.box(Vector3(0.9, 0.05, 0.12), hp + Vector3(0, 0.04, 0.2), _m(Color(0.75, 0.15, 0.12), 0.5), false)
			w.box(Vector3(0.6, 0.25, 0.25), hp + Vector3(0, 0.45, 0), _m(Color(0.95, 0.9, 0.85), 0.6), false)
			w.box(Vector3(0.14, 0.3, 0.16), hp + Vector3(0.3, 0.68, 0), _m(Color(0.95, 0.9, 0.85), 0.6), false, 0.0)
			w.box(Vector3(0.22, 0.12, 0.14), hp + Vector3(0.4, 0.82, 0), _m(Color(0.95, 0.9, 0.85), 0.6), false)
			for lx in [-0.22, 0.22]:
				for lz in [-0.1, 0.1]:
					w.box(Vector3(0.05, 0.32, 0.05), hp + Vector3(lx, 0.2, lz), _m(Color(0.95, 0.9, 0.85), 0.6), false)
			w.box(Vector3(0.3, 0.04, 0.27), hp + Vector3(-0.05, 0.6, 0), _m(Color(0.2, 0.4, 0.85), 0.6), false)
			for k in 12:
				var a: = k * TAU / 12.0
				w.box(Vector3(0.28, 0.015, 0.05), o + Vector3(2.4 + cos(a) * 0.7, 0.008 + fy, 2.8 + sin(a) * 0.45), _m(Color(0.45, 0.3, 0.2), 0.8), false, -a + PI * 0.5)
		"petshop":
			# köpek yatağı, kafes kuşu, tasma askısı
			var dp: = o + Vector3(-3.0, fy, 2.7)
			w.cylinder(0.42, 0.14, dp + Vector3(0, 0.07, 0), _m(Color(0.55, 0.35, 0.25), 0.95), false)
			w.cylinder(0.32, 0.06, dp + Vector3(0, 0.12, 0), _m(Color(0.9, 0.85, 0.75), 0.95), false)
			w.box(Vector3(0.2, 0.04, 0.05), dp + Vector3(0.1, 0.17, 0.05), _m(Color(0.98, 0.95, 0.9), 0.6), false, 0.6)
			var bc: = o + Vector3(2.8, 0, -0.4)
			w.box(Vector3(0.006, 0.5, 0.006), bc + Vector3(0, H - 0.25, 0), steel, false)
			w.cylinder(0.2, 0.45, bc + Vector3(0, H - 0.75, 0), _m(Color(0.8, 0.8, 0.82, 0.35), 0.3, 0.6), false)
			w.cylinder(0.21, 0.03, bc + Vector3(0, H - 0.99, 0), _m(Color(0.85, 0.75, 0.3), 0.3, 0.7), false)
			w.sphere(0.05, bc + Vector3(0, H - 0.8, 0), _m(Color(0.3, 0.75, 0.3), 0.6))
			w.sphere(0.04, bc + Vector3(0.08, H - 0.78, 0.04), _m(Color(0.95, 0.85, 0.15), 0.6))
			w.box(Vector3(1.0, 0.04, 0.04), o + Vector3(-3.0, 1.75, -HD + 0.05), steel, false)
			for k in 7:
				w.box(Vector3(0.025, 0.45, 0.01), o + Vector3(-3.4 + k * 0.13, 1.5, -HD + 0.07), _m(Color.from_hsv(k * 0.13, 0.7, 0.85), 0.5), false)
		"elektronik":
			# aksesuar panosu, kampanya standı, robot süpürge
			w.box(Vector3(1.6, 1.0, 0.03), o + Vector3(-2.9, 1.75, -HD + 0.03), _m(Color(0.85, 0.86, 0.88), 0.6), false)
			for r in 3:
				for k in 6:
					var cp: = o + Vector3(-3.5 + k * 0.24, 2.1 - r * 0.32, -HD + 0.08)
					w.box(Vector3(0.006, 0.006, 0.06), cp + Vector3(0, 0.09, -0.02), steel, false)
					w.box(Vector3(0.16, 0.22, 0.02), cp, _m(Color(0.95, 0.95, 0.96, 0.8), 0.3), false)
					w.box(Vector3(0.08, 0.1, 0.015), cp + Vector3(0, -0.02, 0.004), _m(Color.from_hsv((r * 6 + k) * 0.09, 0.5, 0.6), 0.4), false)
			w.label("ŞARJ · KABLO · KULAKLIK", o + Vector3(-2.9, 2.4, -HD + 0.05), 12, Color(0.1, 0.3, 0.7), 0.0, 1)
			var sp: = o + Vector3(3.4, fy, 3.1)
			w.box(Vector3(0.5, 0.03, 0.3), sp + Vector3(0, 0.015, 0), black, false)
			w.box(Vector3(0.48, 1.6, 0.01), sp + Vector3(0, 0.85, 0), _m(Color(0.1, 0.3, 0.75), 0.5), false)
			w.label("KASIM\nFIRSATLARI\n%30", sp + Vector3(0, 1.1, 0.01), 16, Color(1, 0.9, 0.3), 0.0, 1)
			w.cylinder(0.17, 0.08, o + Vector3(2.0, 0.04 + fy, 2.4), _m(Color(0.12, 0.12, 0.13), 0.3, 0.3), false)
			w.cylinder(0.04, 0.01, o + Vector3(2.0, 0.085 + fy, 2.4), _em(Color(0.3, 0.8, 1.0), 1.5), false)
