extends RefCounted
## v0.22.8: Doğu Otoparkı baştan. Rampalar binanın İÇİNDE, doğu kenarında iki kapalı şerit:
##   A şeridi (x 147.7–152.2): zemin → P2 ve P3 → P4 (güneyden kuzeye çıkar)
##   B şeridi (x 152.4–157): P2 → P3 (kuzeyden güneye çıkar)
## Her katın kuzey ve güney ucunda rampaya açılan 10 m'lik manevra sahanlığı var; şeritler 4,4 m.
## Zemin döşemesi yolla aynı hizada (eskiden 9 cm yüksekti; arabanın çarpışma kutusu kenara takılıyordu).
## Girişte bariyer, gişe, bilet makinesi, yükseklik barı; katlarda dokulu beton, park yerleri, takozlar, oklar,
## kolon bantları, floresanlar, asansör/merdiven çekirdeği.

const X0 := 108.0
const X1 := 160.0
const Z0 := -76.0
const Z1 := -28.0
const CX := 134.0
const CZ := -52.0
const H := 3.4
const FLOORS := 4
const STRIP := 147.5         # rampa bölgesinin batı sınırı
const LANE_A := 149.9        # 147.65..152.15
const LANE_B := 154.7        # 152.45..156.95
const LANE_W := 4.4
const WALL_AB := 152.3
const WALL_E := 157.1
const RAMP_S := -66.0
const RAMP_N := -38.0

static func _top(i: int) -> float:
	return i * H

static func build(w, asphalt: Material, paint: Material, metal: Material) -> void:
	var conc: StandardMaterial3D = Tex.pbr("concrete", Vector3(3, 3, 3), null, 0.9).duplicate()
	conc.albedo_color = Color(0.72, 0.72, 0.7)
	var deck: StandardMaterial3D = Tex.pbr("concrete", Vector3(5, 5, 5), null, 0.8).duplicate()
	deck.albedo_color = Color(0.5, 0.52, 0.54)
	var white := Tex.color_mat(Color(0.92, 0.92, 0.88), 0.7)
	var yellow := Tex.color_mat(Color(0.96, 0.74, 0.13), 0.6)
	var black := Tex.color_mat(Color(0.05, 0.05, 0.05), 0.6)
	var red := Tex.color_mat(Color(0.75, 0.08, 0.06), 0.5)
	var steel := Tex.color_mat(Color(0.6, 0.62, 0.65), 0.35, 0.85)
	var tube := Tex.emissive_mat(Color(0.88, 0.94, 1.0), 2.2)
	var green := Tex.emissive_mat(Color(0.1, 0.85, 0.35), 1.6)

	# zemin döşemesi: üstü yolla aynı hizada (y = 0); giriş yolu çarpışmalı ve aynı hizada
	# v0.27.6: zemin, bölgenin 100x100 zemin plakasıyla aynı yükseklikteydi (y=0) → titreşen/karışan zemin (z-fighting).
	# Otopark döşemesi 1 cm yükseltildi; zemin kat çizgileri ve renkli alanlar da üstüne kaldırıldı.
	w.box(Vector3(52, 0.2, 48), Vector3(CX, -0.09, CZ), asphalt)
	w.box(Vector3(9, 0.04, 29), Vector3(134, 0.005, -13.5), asphalt, false)
	w.roads.append(Rect2(129.5, -29, 9, 29))
	w.building_rects.append(Rect2(108, -76, 58, 48))

	for fi in FLOORS:
		var y := fi * H
		var top := _top(fi)
		var mk: = top + (0.012 if fi == 0 else 0.0)
		if fi > 0:
			# ana döşeme + rampa bölgesinin yalnız iki ucundaki sahanlıklar (orta kısım rampalara açık)
			w.box(Vector3(STRIP - X0, 0.3, 48), Vector3((X0 + STRIP) * 0.5, top - 0.15, CZ), deck)
			w.box(Vector3(X1 - STRIP, 0.3, RAMP_S - Z0), Vector3((STRIP + X1) * 0.5, top - 0.15, (Z0 + RAMP_S) * 0.5), deck)
			w.box(Vector3(X1 - STRIP, 0.3, Z1 - RAMP_N), Vector3((STRIP + X1) * 0.5, top - 0.15, (RAMP_N + Z1) * 0.5), deck)
		# kolonlar: sarı-siyah dip bandı, kat numarası
		for x in [110.0, 136.0, 158.6]:
			for z in [-73.0, -52.0, -31.0]:
				if x == 136.0 and z == -31.0:
					continue
				w.box(Vector3(0.6, H - 0.3, 0.6), Vector3(x, y + H * 0.5 - 0.15, z), conc)
				w.box(Vector3(0.64, 0.45, 0.64), Vector3(x, top + 0.225, z), yellow, false)
				w.box(Vector3(0.65, 0.12, 0.65), Vector3(x, top + 0.3, z), black, false)
				if x == 136.0:
					w.label("P%d" % (fi + 1), Vector3(x, top + 1.9, z + 0.31), 40, Color(1, 0.84, 0.22), 0.0, 6)
					w.label("P%d" % (fi + 1), Vector3(x, top + 1.9, z - 0.31), 40, Color(1, 0.84, 0.22), PI, 6)
		# park yerleri: batı sırası tam boy, doğu sırası rampa sahanlıklarına yol bırakır
		for row in [[116.5, 121.5, 116.9, -72.5, 15], [141.5, 146.5, 146.1, -66.5, 11]]:
			var rx0: float = row[0]
			var rx1: float = row[1]
			var z_first: float = row[3]
			var nl: int = row[4]
			for k in nl:
				var lz := z_first + k * 3.0
				w.box(Vector3(rx1 - rx0, 0.012, 0.12), Vector3((rx0 + rx1) * 0.5, mk + 0.006, lz), white, false)
			var span := (nl - 1) * 3.0
			w.box(Vector3(0.12, 0.012, span), Vector3(rx1 if rx0 < 130 else rx0, mk + 0.006, z_first + span * 0.5), white, false)
			for k in nl - 1:
				w.box(Vector3(0.25, 0.12, 1.6), Vector3(row[2], top + 0.06, z_first + 1.5 + k * 3.0), conc, false)
		# sürüş okları ve orta kesik çizgi; rampa yönü okları
		for k in 8:
			w.box(Vector3(0.12, 0.012, 2.0), Vector3(131.5, mk + 0.006, -70.0 + k * 5.5), yellow, false)
		for az in [-62.0, -42.0]:
			for side in [-1.0, 1.0]:
				var ax: float = 131.5 + side * 4.0
				w.box(Vector3(0.35, 0.012, 2.4), Vector3(ax, mk + 0.006, az), white, false)
				w.box(Vector3(1.2, 0.012, 0.3), Vector3(ax, mk + 0.006, az + side * 1.1), white, false, side * 0.6)
				w.box(Vector3(1.2, 0.012, 0.3), Vector3(ax, mk + 0.006, az + side * 1.1), white, false, -side * 0.6)
		# tavan: floresanlar, boru hatları, iki lamba
		var ceil_y := (fi + 1) * H - 0.32 if fi < FLOORS - 1 else 13.55
		for lx in [119.0, 131.5, 144.0]:
			for k in 6:
				w.box(Vector3(0.18, 0.06, 2.2), Vector3(lx, ceil_y, -70.0 + k * 8.0), tube, false)
		for lz in [-64.0, -40.0]:
			var l := OmniLight3D.new()
			l.position = Vector3(131.5, ceil_y - 0.4, lz)
			l.omni_range = 18.0
			l.light_energy = 0.9
			l.light_color = Color(0.85, 0.92, 1.0)
			l.distance_fade_enabled = true
			l.distance_fade_begin = 55.0
			l.distance_fade_length = 10.0
			w.geo_root.add_child(l)
		w.box(Vector3(0.22, 0.22, 46.0), Vector3(126.0, ceil_y - 0.1, CZ), Tex.color_mat(Color(0.7, 0.15, 0.12), 0.5), false)
		w.box(Vector3(0.5, 0.35, 46.0), Vector3(138.0, ceil_y - 0.15, CZ), steel, false)
		# dış korkuluklar: batı, güney, doğu (prekast panel + sarı şerit)
		for pr in [[Vector3(0.3, 1.0, 48), Vector3(X0, top + 0.5, CZ)], [Vector3(52, 1.0, 0.3), Vector3(CX, top + 0.5, Z0)], [Vector3(0.3, 1.0, 48), Vector3(X1, top + 0.5, CZ)]]:
			w.box(pr[0], pr[1], conc)
			w.box(pr[0] + Vector3(0.04, -0.92, 0.04), pr[1] + Vector3(0, 0.54, 0), yellow, false)
		# ön cephe (kuzey): katlarda tam panel, zeminde giriş boşluğu
		if fi == 0:
			for seg in [[X0, 129.0], [139.0, X1]]:
				w.box(Vector3(seg[1] - seg[0], 0.9, 0.3), Vector3((seg[0] + seg[1]) * 0.5, top + 0.45, Z1 - 0.15), conc)
		else:
			w.box(Vector3(52, 1.05, 0.3), Vector3(CX, top + 0.52, Z1 - 0.15), conc)
			w.box(Vector3(52, 0.1, 0.34), Vector3(CX, top + 1.08, Z1 - 0.15), yellow, false)
		# rampa ağızlarına tabela (kuzey ucu kuzeyden, güney ucu güneyden okunur)
		if fi < FLOORS - 1:
			var up_lane: float = LANE_B if fi == 1 else LANE_A
			var north_up := fi == 1
			var uz: float = RAMP_N if north_up else RAMP_S
			var ud: float = 1.0 if north_up else -1.0
			w.box(Vector3(3.6, 0.5, 0.1), Vector3(up_lane, top + 2.75, uz + ud * 0.05), green, false)
			w.label("↑ P%d" % (fi + 2), Vector3(up_lane, top + 2.75, uz + ud * 0.12), 34, Color.WHITE, 0.0 if north_up else PI, 4)
		if fi > 0:
			var dn_lane: float = LANE_B if fi == 2 else LANE_A
			var north_dn := fi != 2
			var dz: float = RAMP_N if north_dn else RAMP_S
			var dd: float = 1.0 if north_dn else -1.0
			w.box(Vector3(3.6, 0.5, 0.1), Vector3(dn_lane, top + 2.75, dz + dd * 0.05), Tex.emissive_mat(Color(0.95, 0.55, 0.1), 1.4), false)
			w.label("↓ ÇIKIŞ", Vector3(dn_lane, top + 2.75, dz + dd * 0.12), 30, Color.WHITE, 0.0 if north_dn else PI, 4)
		# rampaya bağlanmayan şerit ağızları kapalı (düşmeyi önler)
		var valid := {"0AS": true, "1AN": true, "1BN": true, "2BS": true, "2AS": true, "3AN": true}
		for ln in [["A", LANE_A], ["B", LANE_B]]:
			for en in [["S", RAMP_S], ["N", RAMP_N]]:
				if valid.has("%d%s%s" % [fi, ln[0], en[0]]):
					continue
				var ez: float = en[1]
				var inward: float = 0.15 if en[0] == "S" else -0.15
				w.box(Vector3(LANE_W + 0.2, 1.0, 0.3), Vector3(ln[1], top + 0.5, ez + inward), conc)
				w.box(Vector3(LANE_W + 0.24, 0.1, 0.34), Vector3(ln[1], top + 1.04, ez + inward), yellow, false)
				if fi == 0:
					w.label("GİRİLMEZ", Vector3(ln[1], top + 1.35, ez + (-0.2 if en[0] == "S" else 0.2)), 28, Color(1, 0.3, 0.2), PI if en[0] == "S" else 0.0, 4)
		# yangın dolabı, çıkış tabelası, kat etiketi
		w.box(Vector3(0.7, 0.9, 0.2), Vector3(112.0, top + 1.3, Z0 + 0.25), red, false)
		w.label("YANGIN", Vector3(112.0, top + 1.95, Z0 + 0.36), 22, Color.WHITE, 0.0, 4)
		w.box(Vector3(1.4, 0.4, 0.08), Vector3(112.5, ceil_y - 0.45, -66.0), green, false)
		w.label("← ÇIKIŞ", Vector3(112.5, ceil_y - 0.45, -65.94), 26, Color.WHITE, 0.0, 3)
		w.label("P%d" % (fi + 1), Vector3(111.5, top + 2.1, Z1 + 0.02), 48, Color(1, 0.84, 0.22), 0.0, 7)
		# park noktaları: batı sırası eskisi gibi; doğu sırası rampa sahanlıklarından uzak
		for z in [-68.0, -56.0, -44.0, -32.0]:
			if fi == 0 or z in [-68.0, -44.0]:
				w.parking_spots.append([Vector3(119, y + 0.35, z), PI * 0.5])
		for z in [-62.0, -56.0, -44.0, -38.0]:
			if fi == 0 or z in [-62.0, -44.0]:
				w.parking_spots.append([Vector3(144, y + 0.35, z), - PI * 0.5])

	# rampa bölgesi: tam boy üç duvar (batı, şeritler arası, doğu); B şeridinin zemini kapalı
	var rz := (RAMP_S + RAMP_N) * 0.5
	var rl := RAMP_N - RAMP_S
	for wx in [STRIP, WALL_AB, WALL_E]:
		w.box(Vector3(0.3, 13.6, rl), Vector3(wx, 6.8, rz), conc)
		for fi in FLOORS:
			w.box(Vector3(0.34, 0.12, rl), Vector3(wx, fi * H + 2.6, rz), yellow, false)
			for k in 4:
				w.box(Vector3(0.36, 0.06, 1.8), Vector3(wx, fi * H + 3.0, RAMP_S + 4.0 + k * 8.0), tube, false)
	_ramp(w, Vector3(LANE_A, _top(0), RAMP_S), Vector3(LANE_A, _top(1), RAMP_N), deck)
	_ramp(w, Vector3(LANE_B, _top(1), RAMP_N), Vector3(LANE_B, _top(2), RAMP_S), deck)
	_ramp(w, Vector3(LANE_A, _top(2), RAMP_S), Vector3(LANE_A, _top(3), RAMP_N), deck)
	for r in [[LANE_A, 0, 1, RAMP_S, RAMP_N], [LANE_B, 1, 2, RAMP_N, RAMP_S], [LANE_A, 2, 3, RAMP_S, RAMP_N]]:
		var lx: float = r[0]
		var dirz: float = signf(float(r[4]) - float(r[3]))
		for t in [0.2, 0.5, 0.8]:
			var p: Vector3 = Vector3(lx, 0, 0) + (Vector3(0, _top(r[1]), r[3])).lerp(Vector3(0, _top(r[2]), r[4]), t)
			w.box(Vector3(0.3, 0.02, 1.8), p + Vector3(0, 0.03, 0), white, false)
			w.box(Vector3(1.0, 0.02, 0.26), p + Vector3(0.3, 0.03, dirz * 0.85), white, false, 0.65)
			w.box(Vector3(1.0, 0.02, 0.26), p + Vector3(-0.3, 0.03, dirz * 0.85), white, false, -0.65)
	# asansör / merdiven çekirdeği (güneybatı köşesi)
	var core := Tex.color_mat(Color(0.62, 0.6, 0.56), 0.85)
	w.box(Vector3(5.0, 13.6, 0.25), Vector3(111.5, 6.8, -70.7), core)
	w.box(Vector3(0.25, 13.6, 5.0), Vector3(114.0, 6.8, -73.2), core)
	for fi in FLOORS:
		var top := _top(fi)
		w.box(Vector3(1.1, 2.1, 0.06), Vector3(111.5, top + 1.05, -70.55), steel, false)
		w.label("ASANSÖR · MERDİVEN", Vector3(111.5, top + 2.45, -70.5), 22, Color(0.95, 0.95, 0.95), 0.0, 4)
	w.box(Vector3(52, 0.35, 48), Vector3(CX, 13.75, CZ), w.m_roof, false)

	# giriş: kalkık bariyerler, bilet makinesi, gişe, yükseklik barı, tabelalar, hız kesici
	for lane in [[131.75, "GİRİŞ"], [136.25, "ÇIKIŞ"]]:
		var lx: float = lane[0]
		var post_x := 129.3 if lane[1] == "GİRİŞ" else 138.7
		w.box(Vector3(0.35, 1.05, 0.35), Vector3(post_x, 0.52, -27.0), Tex.color_mat(Color(0.9, 0.75, 0.1), 0.5))
		for k in 8:
			w.box(Vector3(0.09, 0.42, 0.09), Vector3(post_x, 1.25 + k * 0.42, -27.0), red if k % 2 == 0 else white, false)
		w.box(Vector3(2.8, 0.5, 0.12), Vector3(lx, 4.7, Z1 + 0.05), green if lane[1] == "GİRİŞ" else Tex.emissive_mat(Color(0.9, 0.15, 0.1), 1.4), false)
		w.label(lane[1] + (" ↓" if lane[1] == "GİRİŞ" else " ↑"), Vector3(lx, 4.7, Z1 + 0.13), 34, Color.WHITE, 0.0, 4)
	w.box(Vector3(0.6, 1.5, 0.5), Vector3(128.9, 0.75, -26.5), Tex.color_mat(Color(0.2, 0.25, 0.3), 0.4, 0.4))
	w.box(Vector3(0.36, 0.26, 0.03), Vector3(128.9, 1.16, -26.24), Tex.emissive_mat(Color(0.3, 0.6, 1.0), 1.2), false)
	w.box(Vector3(0.2, 0.05, 0.06), Vector3(128.9, 0.86, -26.23), black, false)
	w.label("BİLET AL", Vector3(128.9, 1.63, -26.23), 18, Color.WHITE, 0.0, 3)
	var gx := 141.2
	w.box(Vector3(2.4, 0.9, 2.0), Vector3(gx, 0.45, -25.5), Tex.color_mat(Color(0.85, 0.85, 0.82), 0.6))
	w.box(Vector3(2.4, 1.4, 2.0), Vector3(gx, 1.6, -25.5), Tex.color_mat(Color(0.35, 0.5, 0.6, 0.45), 0.1), false)
	w.box(Vector3(2.7, 0.2, 2.3), Vector3(gx, 2.4, -25.5), Tex.color_mat(Color(0.12, 0.13, 0.15), 0.5))
	w.label("GİŞE · 15 ₺/SAAT", Vector3(gx, 2.75, -24.3), 24, Color(1, 0.86, 0.3), 0.0, 4)
	w.box(Vector3(9.4, 0.25, 0.18), Vector3(134.0, 2.75, -25.2), yellow, false)
	for k in 9:
		w.box(Vector3(0.5, 0.26, 0.19), Vector3(130.0 + k * 1.0, 2.75, -25.2), black, false)
	for x in [129.6, 138.4]:
		w.box(Vector3(0.03, 0.9, 0.03), Vector3(x, 3.25, -25.2), steel, false)
		w.box(Vector3(0.25, 3.9, 0.25), Vector3(x - (0.35 if x < 134 else -0.35), 1.95, -25.2), steel)
	w.box(Vector3(9.4, 0.16, 0.16), Vector3(134.0, 3.75, -25.2), steel, false)
	w.label("MAX 2,60 m", Vector3(134.0, 2.75, -25.08), 26, Color.WHITE, 0.0, 4)
	for k in 9:
		w.box(Vector3(1.0, 0.05, 0.6), Vector3(130.0 + k * 1.0, 0.025, -21.0), yellow if k % 2 == 0 else black, false)
	w.box(Vector3(19, 1.0, 0.25), Vector3(134, 12.8, -28.1), metal, false)
	w.label("DOĞU OTOPARKI · 4 KAT", Vector3(134, 12.8, -27.9), 58, Color(1, 0.9, 0.45), 0.0, 8)
	w.box(Vector3(10.0, 0.9, 0.25), Vector3(134, 3.95, -27.9), Tex.color_mat(Color(0.08, 0.2, 0.55), 0.5), false)
	w.label("P  OTOPARK", Vector3(134, 3.95, -27.75), 46, Color.WHITE, 0.0, 5)
	var el := OmniLight3D.new()
	el.position = Vector3(134, 3.4, -25.0)
	el.omni_range = 12.0
	el.light_energy = 1.2
	el.light_color = Color(1.0, 0.9, 0.7)
	el.distance_fade_enabled = true
	el.distance_fade_begin = 60.0
	el.distance_fade_length = 10.0
	w.geo_root.add_child(el)
	w.points["dogu_otopark"] = Vector3(134, 0, -27)
	w.shop_labels["Doğu Otoparkı"] = w.points["dogu_otopark"]
	_details(w, conc, white, yellow, steel, green)

## v0.26: Otopark yeniden giydirildi — dış cephede alüminyum dikey lameller ve renkli kat bantları,
## köşede cam merdiven kulesi, kat renk kodları, park etmiş araçlar, şarj istasyonları, engelli yerleri,
## ödeme makineleri, güvenlik kameraları, dönüş aynaları, bisiklet/motosiklet alanı, saksılar ve yaya geçidi.
const LEVEL_COLS := [Color(0.15, 0.45, 0.85), Color(0.15, 0.65, 0.3), Color(0.95, 0.55, 0.1), Color(0.55, 0.2, 0.7)]
const LEVEL_NAMES := ["MAVİ", "YEŞİL", "TURUNCU", "MOR"]
const PARKED := ["anka", "pirpir", "kartal", "volk_gti", "atlas", "tofik", "bavyera", "rongo_x90", "auda_rs6"]

static func _details(w, conc: Material, white: Material, yellow: Material, steel: Material, green: Material) -> void:
	var alu := Tex.color_mat(Color(0.78, 0.8, 0.83), 0.3, 0.7)
	var dark := Tex.color_mat(Color(0.16, 0.17, 0.19), 0.5)
	var glass := Tex.color_mat(Color(0.35, 0.5, 0.6, 0.35), 0.05, 0.5)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	# v0.27.3: dış lameller, cam merdiven kulesi ve renkli cephe bantları kaldırıldı (normal otopark cephesi)
	# --- kat renk kodu tabelaları ve kat zemininde büyük kat yazısı
	for fi in FLOORS:
		var top := _top(fi)
		var lc := Tex.color_mat(LEVEL_COLS[fi], 0.5)
		for cx2 in [110.0, 158.6]:
			for cz2 in [-73.0, -52.0, -31.0]:
				w.box(Vector3(0.66, 0.5, 0.66), Vector3(cx2, top + 2.1, cz2), lc, false)
		# ödeme makinesi (merdiven çekirdeği önünde)
		w.box(Vector3(0.7, 1.6, 0.5), Vector3(116.0, top + 0.8, -70.2), Tex.color_mat(Color(0.2, 0.24, 0.3), 0.4, 0.4))
		w.box(Vector3(0.45, 0.3, 0.02), Vector3(116.0, top + 1.25, -69.94), Tex.emissive_mat(Color(0.3, 0.8, 0.5), 1.2), false)
		w.label("ÖDEME", Vector3(116.0, top + 1.7, -69.94), 20, Color.WHITE, 0.0, 3)
		# güvenlik kameraları ve dönüş aynaları
		var ceil_y := (fi + 1) * H - 0.45 if fi < FLOORS - 1 else 13.4
		for cp in [Vector3(110.5, ceil_y, -30.0), Vector3(146.5, ceil_y, -74.5), Vector3(130.0, ceil_y, -52.0)]:
			w.box(Vector3(0.16, 0.14, 0.32), cp, Tex.color_mat(Color(0.92, 0.92, 0.92), 0.4), false)
			w.sphere(0.04, cp + Vector3(0, -0.02, 0.17), Tex.emissive_mat(Color(1.0, 0.1, 0.1), 2.0))
		for mp in [Vector3(146.8, top + 2.3, -66.8), Vector3(146.8, top + 2.3, -37.2)]:
			w.cylinder(0.4, 0.05, mp, Tex.color_mat(Color(0.85, 0.9, 0.95), 0.05, 0.9))
			w.box(Vector3(0.05, 1.2, 0.05), mp + Vector3(0, -0.9, 0), Tex.color_mat(Color(0.95, 0.5, 0.05), 0.5), false)
	# --- park etmiş araçlar (trafikte kullanılan park noktalarından uzak)
	var used: Array = []
	for sp in w.parking_spots:
		used.append(sp[0])
	for fi in FLOORS:
		var top := _top(fi)
		for k in 14:
			var z := -71.0 + k * 3.0
			if rng.randf() < 0.45:
				continue
			_maybe_car(w, Vector3(119.0, top, z), PI * 0.5, used, rng)
		for k in 10:
			var z := -65.0 + k * 3.0
			if rng.randf() < 0.5:
				continue
			_maybe_car(w, Vector3(144.0, top, z), - PI * 0.5, used, rng)
	# --- zemin kat: engelli yerleri, elektrikli araç şarjı, motosiklet/bisiklet alanı
	var blue := Tex.color_mat(Color(0.12, 0.35, 0.8), 0.6)
	for z in [-71.0, -68.0]:
		w.box(Vector3(4.6, 0.01, 2.6), Vector3(119.0, 0.017, z), blue, false)
		w.label("ENGELLİ", Vector3(119.0, 0.02, z), 60, Color.WHITE, PI * 0.5, 0).rotation.x = - PI * 0.5
	for k in 2:
		var ez := -36.0 + k * 3.0
		w.box(Vector3(0.45, 1.5, 0.35), Vector3(116.2, 0.75, ez), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.4))
		w.box(Vector3(0.3, 0.25, 0.02), Vector3(116.2, 1.15, ez + 0.18), Tex.emissive_mat(Color(0.1, 0.9, 0.4), 1.5), false)
		w.label("ŞARJ", Vector3(116.2, 1.62, ez + 0.18), 18, Color(0.1, 0.6, 0.2), 0.0, 2)
		w.box(Vector3(4.6, 0.01, 2.6), Vector3(119.0, 0.017, ez), Tex.color_mat(Color(0.1, 0.55, 0.25), 0.6), false)
	# bisiklet park demiri ve motosiklet alanı (giriş yanında, dışarıda)
	for k in 6:
		w.box(Vector3(0.05, 0.8, 0.7), Vector3(110.5 + k * 0.8, 0.4, -26.0), steel, false)
		w.box(Vector3(0.05, 0.05, 0.7), Vector3(110.5 + k * 0.8, 0.8, -26.0), steel, false)
	w.label("BİSİKLET", Vector3(112.5, 1.2, -25.6), 24, Color.WHITE, 0.0, 3)
	for k in 4:
		w.box(Vector3(1.2, 0.014, 2.2), Vector3(152.0 + k * 1.4, 0.03, -24.0), white, false)
	w.label("MOTOSİKLET", Vector3(154.0, 0.05, -22.6), 40, Color.WHITE, 0.0, 0).rotation.x = - PI * 0.5
	# saksılar, yaya geçidi, kaldırım
	for px in [124.0, 144.0, 148.0, 120.0]:
		w.box(Vector3(1.2, 0.6, 1.2), Vector3(px, 0.3, -25.0), conc)
		w.sphere(0.6, Vector3(px, 0.95, -25.0), Tex.color_mat(Color(0.18, 0.42, 0.16), 0.9))
	for k in 6:
		w.box(Vector3(0.5, 0.012, 4.0), Vector3(124.0 - k * 1.0, 0.03, -21.0), white, false)

static func _maybe_car(w, pos: Vector3, yaw: float, used: Array, rng: RandomNumberGenerator) -> void:
	for u in used:
		if absf((u as Vector3).y - 0.35 - pos.y) < 1.0 and Vector2(u.x, u.z).distance_to(Vector2(pos.x, pos.z)) < 3.2:
			return
	var id: String = PARKED[rng.randi() % PARKED.size()]
	var cols: Array = CarModels.MODELS[id]["colors"] if CarModels.MODELS.has(id) else [Color(0.5, 0.5, 0.5)]
	var col: Color = cols[rng.randi() % cols.size()]
	if rng.randf() < 0.3:
		col = [Color(0.92, 0.92, 0.9), Color(0.05, 0.05, 0.06), Color(0.55, 0.57, 0.6)][rng.randi() % 3]
	load("res://scripts/world/gallery_builder.gd").car_display(w, id, pos, col, yaw + rng.randf_range(-0.04, 0.04))

## Eğimli kutu (rampa): a'dan b'ye, z yönünde
static func _sloped(w, a: Vector3, b: Vector3, size: Vector3, mat: Material, collide: bool) -> void:
	var dz := absf(b.z - a.z)
	var slope := - atan2(b.y - a.y, dz)
	var basis := Basis(Vector3.UP, PI if b.z < a.z else 0.0) * Basis(Vector3.RIGHT, slope)
	var length := a.distance_to(b)
	var xf := Transform3D(basis, (a + b) * 0.5)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, size.y, length)
	w._batch(mesh, xf, mat)
	if collide:
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = mesh.size
		shape.shape = box_shape
		shape.transform = xf
		w._static_body.add_child(shape)

## Rampa: üst yüzü a ve b noktalarında, döşemelerle aynı hizada
static func _ramp(w, a: Vector3, b: Vector3, mat: Material) -> void:
	_sloped(w, a - Vector3(0, 0.15, 0), b - Vector3(0, 0.15, 0), Vector3(LANE_W, 0.3, 0), mat, true)
