extends RefCounted
## v0.22.8: Doğu bölgesi baştan.
##  * Doğu Pisti: eski küçük elips (ana yolun üstündeydi) yerine x 300–398 alanını kaplayan gerçek bir pist:
##    uzun start düzlüğü, güney firketesi, şikan, kuzey firketesi; kerbler, çakıl kaçış alanları, lastik
##    bariyerler, bariyer (armco), start-finiş köprüsü ve ışıkları, grid çizgileri, tribün, pit garajları,
##    yarış kontrol kulesi, reklam panoları, ışık kuleleri. Ana yol pist girişinde (x 300) biter.
##  * Boş beton alanlar dolduruldu: yolun iki yanında dükkânlı apartman sıraları, konserle yol arasında park,
##    güneyde apartman blokları, avlular, çocuk parkı, açık artırma salonunun arkasında yeşil alan, sokak ağaçları.

## Oyunun iç mekânları dünyada bu alanlarda kurulu (InteriorBuilder): ev (HOME_O) ve karakol (PD_O).
## Pist, çimen, yollar ve süslemeler bu alanlara girmez; dışlarına birer bina kabuğu konur.
const HOME_ZONE := Rect2(288.6, -6.0, 18.8, 12.0)
const PD_ZONE := Rect2(275.0, 70.0, 49.0, 20.0)   # v0.28.1: batı halk kanadı için genişledi
const CTRL := [
	Vector2(320, 40), Vector2(320, -20), Vector2(320, -80), Vector2(320, -130), Vector2(326, -172), Vector2(344, -196),
	Vector2(368, -196), Vector2(382, -176), Vector2(380, -134), Vector2(366, -108), Vector2(380, -82), Vector2(384, -30),
	Vector2(374, 20), Vector2(382, 58), Vector2(372, 92), Vector2(352, 100), Vector2(338, 86), Vector2(330, 62)]
const START_Z := -10.0

static func _in_reserved(p: Vector2, margin: float) -> bool:
	return HOME_ZONE.grow(margin).has_point(p) or PD_ZONE.grow(margin).has_point(p)
const TRACK_W := 12.0

static func _cr(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)

## Kapalı Catmull-Rom eğrisinden ~3 m aralıklı merkez çizgisi
static func centerline() -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := CTRL.size()
	for i in n:
		var p0: Vector2 = CTRL[(i - 1 + n) % n]
		var p1: Vector2 = CTRL[i]
		var p2: Vector2 = CTRL[(i + 1) % n]
		var p3: Vector2 = CTRL[(i + 2) % n]
		var steps := maxi(2, int(p1.distance_to(p2) / 3.0))
		for s in steps:
			out.append(_cr(p0, p1, p2, p3, float(s) / steps))
	return out

static func race_gates() -> Array:
	return [Vector3(320, 0, START_Z), Vector3(345, 0, -196), Vector3(373, 0, -100), Vector3(352, 0, 99), Vector3(320, 0, START_Z)]

## İç mekânların dışına kabuk bina (dışarıdan bakınca havada kutu görünmesin; içeriden görünmez)
static func _shell(w, r: Rect2, h: float, title: String) -> void:
	var wall: StandardMaterial3D = Tex.pbr("plaster2", Vector3(3, 3, 3), null, 0.9)
	var rr := r.grow(0.45)
	var c := rr.get_center()
	for zz in [rr.position.y, rr.end.y]:
		w.box(Vector3(rr.size.x + 0.3, h, 0.3), Vector3(c.x, h * 0.5, zz), wall)
	for xx in [rr.position.x, rr.end.x]:
		w.box(Vector3(0.3, h, rr.size.y), Vector3(xx, h * 0.5, c.y), wall)
	w.box(Vector3(rr.size.x + 0.6, 0.3, rr.size.y + 0.6), Vector3(c.x, h + 0.15, c.y), w.m_roof, false)
	w.box(Vector3(rr.size.x + 0.4, 0.5, 0.35), Vector3(c.x, 0.25, rr.position.y), w.m_stone, false)
	w.box(Vector3(rr.size.x + 0.4, 0.5, 0.35), Vector3(c.x, 0.25, rr.end.y), w.m_stone, false)
	w.label(title, Vector3(c.x, h - 0.8, rr.end.y + 0.17), 46, Color(1, 0.85, 0.3), 0.0, 6)
	w.label(title, Vector3(c.x, h - 0.8, rr.position.y - 0.17), 46, Color(1, 0.85, 0.3), PI, 6)
	w.building_rects.append(rr)

## v0.26: ana yolun (x 284'te biten) devamı: eski depo yerinden pist start düzlüğüne giriş
static func _track_entrance(w, asphalt: Material, white: Material, steel: Material) -> void:
	var x0 := 284.0
	var x1 := 314.2
	w.box(Vector3(x1 - x0, 0.05, 14.0), Vector3((x0 + x1) * 0.5, 0.025, 0.0), asphalt, false)
	w.roads.append(Rect2(x0, -7.0, x1 - x0, 14.0))
	# orta şerit ve kenar çizgileri
	for k in int((x1 - x0) / 4.0):
		w.box(Vector3(2.0, 0.012, 0.15), Vector3(x0 + 2.0 + k * 4.0, 0.056, 0.0), white, false)
	for zz in [-6.6, 6.6]:
		w.box(Vector3(x1 - x0, 0.012, 0.15), Vector3((x0 + x1) * 0.5, 0.056, zz), white, false)
	# giriş kapısı (portal) ve tabela
	for zz in [-7.6, 7.6]:
		w.box(Vector3(0.5, 6.0, 0.5), Vector3(300.0, 3.0, zz), steel)
	w.box(Vector3(0.6, 1.4, 15.8), Vector3(300.0, 6.4, 0.0), Tex.color_mat(Color(0.08, 0.09, 0.11), 0.5), false)
	w.label("DOĞU PİSTİ · GİRİŞ", Vector3(299.68, 6.4, 0.0), 64, Color(1, 0.82, 0.2), -PI * 0.5, 6)
	w.label("İYİ YARIŞLAR", Vector3(300.32, 6.4, 0.0), 64, Color(1, 1, 1), PI * 0.5, 6)
	w.shop_labels["Doğu Pisti Girişi"] = Vector3(296.0, 0, 0.0)

static func _near_track(p: Vector2, cl: PackedVector2Array, dist: float) -> bool:
	for c in cl:
		if c.distance_squared_to(p) < dist * dist:
			return true
	return false

static func build_track(w, asphalt: Material, paint: Material, dark: Material) -> void:
	var grass: Material = w.m_grass
	var white := Tex.color_mat(Color(0.94, 0.94, 0.92), 0.6)
	var red := Tex.color_mat(Color(0.82, 0.08, 0.07), 0.6)
	var gravel: StandardMaterial3D = Tex.pbr("dirt", Vector3(4, 4, 4), null, 1.0).duplicate()
	gravel.albedo_color = Color(0.86, 0.76, 0.58)
	var tire := Tex.color_mat(Color(0.05, 0.05, 0.055), 0.85)
	var steel := Tex.color_mat(Color(0.72, 0.74, 0.77), 0.3, 0.85)
	var conc := Tex.color_mat(Color(0.66, 0.66, 0.64), 0.85)
	var track_asph: StandardMaterial3D = Tex.pbr("asphalt", Vector3(6, 6, 6), null, 0.85).duplicate()
	track_asph.albedo_color = Color(0.55, 0.56, 0.58)
	# zemin: pist alanı çimen, paddock asfalt
	for gr in [Rect2(326, -214, 72, 326), Rect2(300, -214, 26, 206), Rect2(309, -8, 17, 16), Rect2(300, 8, 26, 60), Rect2(300, 92, 26, 20)]:
		w.box(Vector3(gr.size.x, 0.02, gr.size.y), Vector3(gr.get_center().x, 0.012, gr.get_center().y), grass, false)
	# ana yoldan paddock'a giriş yolu (ev iç mekânının kuzeyinden dolaşır) ve paddock
	w.box(Vector3(8.0, 0.05, 22.0), Vector3(288.0, 0.025, -17.0), asphalt, false)
	w.box(Vector3(17.0, 0.05, 10.0), Vector3(296.5, 0.025, -23.0), asphalt, false)
	w.box(Vector3(13.0, 0.05, 20.0), Vector3(306.5, 0.03, -23.0), asphalt, false)
	w.roads.append(Rect2(284, -28, 8, 21))
	w.roads.append(Rect2(284, -28, 29, 10))
	# v0.26: PİST DEPOSU kaldırıldı (ev iç mekânı x 440'a taşındı). Ana yol buradan doğrudan piste girer.
	_track_entrance(w, asphalt, white, steel)
	_shell(w, PD_ZONE, 4.3, "PİST HİZMET BİNASI")
	var cl := centerline()
	var n := cl.size()
	# dönüş açısı (köşe tespiti) ve yön
	var turn := PackedFloat32Array()
	turn.resize(n)
	for i in n:
		var a := (cl[i] - cl[(i - 1 + n) % n]).normalized()
		var b := (cl[(i + 1) % n] - cl[i]).normalized()
		turn[i] = atan2(a.x * b.y - a.y * b.x, a.dot(b))
	for i in n:
		var p := cl[i]
		var q := cl[(i + 1) % n]
		var d := q - p
		var ln := d.length()
		var mid := (p + q) * 0.5
		var yaw := atan2(-d.y, d.x)
		var nrm := Vector2(-d.y, d.x) / ln
		w.box(Vector3(ln + 0.8, 0.06, TRACK_W), Vector3(mid.x, 0.04, mid.y), track_asph, false, yaw)
		for side in [-1.0, 1.0]:
			var e: Vector2 = mid + nrm * side * (TRACK_W * 0.5 - 0.35)
			w.box(Vector3(ln + 0.1, 0.012, 0.2), Vector3(e.x, 0.076, e.y), white, false, yaw)
		# köşelerde kerb ve dış tarafta çakıl kaçış alanı
		var bend: float = absf(turn[i]) + absf(turn[(i + 1) % n]) * 0.5 + absf(turn[(i - 1 + n) % n]) * 0.5
		if bend > 0.09:
			for side in [-1.0, 1.0]:
				var k: Vector2 = mid + nrm * side * (TRACK_W * 0.5 + 0.45)
				w.box(Vector3(ln * 0.5, 0.05, 0.9), Vector3(k.x, 0.065, k.y) + Vector3(d.x, 0, d.y) / ln * (-ln * 0.25), red, false, yaw)
				w.box(Vector3(ln * 0.5, 0.05, 0.9), Vector3(k.x, 0.065, k.y) + Vector3(d.x, 0, d.y) / ln * (ln * 0.25), white, false, yaw)
			var outer := -signf(turn[i]) if absf(turn[i]) > 0.001 else 1.0
			var gv := mid + nrm * outer * (TRACK_W * 0.5 + 5.5)
			if not _near_track(gv, cl, TRACK_W * 0.5 + 4.0) and not _in_reserved(gv, 5.0):
				w.box(Vector3(ln + 1.0, 0.03, 8.0), Vector3(gv.x, 0.03, gv.y), gravel, false, yaw)
	# bariyerler: pistten 11 m uzakta; başka bir pist parçasına yakın düşen noktalar atlanır
	for i in n:
		if i % 2 != 0:
			continue
		var p := cl[i]
		var q := cl[(i + 2) % n]
		var d := q - p
		var ln := d.length()
		if ln < 0.1:
			continue
		var nrm := Vector2(-d.y, d.x) / ln
		var yaw := atan2(-d.y, d.x)
		var bend: float = absf(turn[i]) + absf(turn[(i + 1) % n])
		for side in [-1.0, 1.0]:
			var b: Vector2 = (p + q) * 0.5 + nrm * side * 12.5
			if _near_track(b, cl, 11.0) or b.x < 301.0 or b.x > 397.0 or b.y < -214.0 or b.y > 111.0:
				continue
			if b.x < 313.0 and b.y > -78.0 and b.y < 60.0:
				continue   # tribün, pit, kule tarafı: orada beton duvar var
			if _in_reserved(b, 2.0):
				continue
			if bend > 0.09:
				# lastik bariyer: iki sıra üst üste lastik
				for k in 3:
					var tp: Vector2 = b + d / ln * (-ln * 0.33 + k * ln * 0.33)
					for h in 2:
						w.cylinder(0.42, 0.3, Vector3(tp.x, 0.16 + h * 0.3, tp.y), tire, h == 0)
			else:
				w.box(Vector3(ln + 0.2, 0.36, 0.12), Vector3(b.x, 0.62, b.y), steel, true, yaw)
				w.box(Vector3(0.12, 0.7, 0.12), Vector3(b.x, 0.35, b.y), steel, false, yaw)
	# seyirci/pit duvarı (start düzlüğünün batısı), paddock girişinde boşluk
	for seg in [[-78.0, -31.0], [-15.0, -8.0], [8.0, 50.0]]:
		var zc: float = (seg[0] + seg[1]) * 0.5
		w.box(Vector3(0.4, 1.1, seg[1] - seg[0]), Vector3(312.8, 0.55, zc), conc)
		w.box(Vector3(0.12, 1.6, seg[1] - seg[0]), Vector3(312.8, 1.9, zc), Tex.color_mat(Color(0.4, 0.42, 0.45, 0.35), 0.4, 0.6), false)
	# start-finiş: dama çizgi, grid, köprü (portal) ve start ışıkları
	# v0.77.2: start çizgisi yenilendi — pistin tam genişliğinde üç sıra dama bant, iki yanında beyaz şerit,
	# asfalta boyalı START yazısı ve çizgiye bakan direklerde dama bayraklar
	var blk := Tex.color_mat(Color(0.04, 0.04, 0.04), 0.6)
	for k in 28:
		for r in 3:
			w.box(Vector3(0.5, 0.014, 0.5), Vector3(313.25 + k * 0.5, 0.08, START_Z - 0.5 + r * 0.5), white if (k + r) % 2 == 0 else blk, false)
	for zz in [START_Z - 0.85, START_Z + 0.85]:
		w.box(Vector3(14.0, 0.014, 0.18), Vector3(320.0, 0.081, zz), white, false)
	var st_lbl: Label3D = w.label("START", Vector3(320.0, 0.09, START_Z + 3.4), 220, Color(1, 1, 1, 0.92), 0.0, 0)
	st_lbl.rotation.x = -PI * 0.5
	for px2 in [312.2, 327.8]:
		for k in 4:
			for r in 3:
				w.box(Vector3(0.05, 0.3, 0.3), Vector3(px2 + (0.38 if px2 < 320.0 else -0.38), 5.3 - r * 0.3, START_Z + 0.3 + k * 0.3), white if (k + r) % 2 == 0 else blk, false)
	for g in 8:
		var gz := START_Z + 6.0 + g * 6.0
		var gx := 317.0 if g % 2 == 0 else 323.0
		w.box(Vector3(2.4, 0.014, 0.15), Vector3(gx, 0.08, gz), white, false)
		w.box(Vector3(0.15, 0.014, 1.2), Vector3(gx - 1.15, 0.08, gz + 0.6), white, false)
		w.box(Vector3(0.15, 0.014, 1.2), Vector3(gx + 1.15, 0.08, gz + 0.6), white, false)
		w.label("%d" % (g + 1), Vector3(gx, 0.09, gz + 1.0), 60, Color(1, 1, 1), 0.0, 0).rotation.x = -PI * 0.5
	for px in [312.2, 327.8]:
		w.box(Vector3(0.7, 7.0, 0.7), Vector3(px, 3.5, START_Z), steel)
	w.box(Vector3(16.3, 1.4, 0.8), Vector3(320.0, 7.4, START_Z), Tex.color_mat(Color(0.08, 0.09, 0.11), 0.5), false)
	w.label("START · FİNİŞ", Vector3(320.0, 7.4, START_Z + 0.42), 70, Color(1, 1, 1), 0.0, 6)
	w.label("DOĞU PİSTİ", Vector3(320.0, 7.4, START_Z - 0.42), 70, Color(1, 0.82, 0.2), PI, 6)
	for k in 5:
		w.sphere(0.22, Vector3(317.6 + k * 1.2, 6.45, START_Z + 0.45), Tex.emissive_mat(Color(1.0, 0.1, 0.06), 2.0))
	# tribün (start düzlüğünün batısında): basamaklı oturma, çatı
	var seat_cols := [Color(0.75, 0.1, 0.1), Color(0.12, 0.25, 0.65), Color(0.95, 0.95, 0.95)]
	for t in 6:
		var tx := 310.0 - t * 1.2
		var th := 0.5 + t * 0.55
		w.box(Vector3(1.2, th, 30.0), Vector3(tx, th * 0.5, -49.0), conc)
		for k in 15:
			w.box(Vector3(0.5, 0.35, 1.6), Vector3(tx + 0.1, th + 0.18, -62.6 + k * 1.95), Tex.color_mat(seat_cols[(k / 4 + t) % 3], 0.6), false)
	for k in 3:
		w.box(Vector3(0.3, 7.5, 0.3), Vector3(302.6, 3.75, -63.0 + k * 14.0), steel)
	w.box(Vector3(9.5, 0.25, 32.0), Vector3(307.0, 7.6, -49.0), Tex.color_mat(Color(0.85, 0.86, 0.88), 0.5, 0.3), false)
	w.label("DOĞU PİSTİ · TRİBÜN", Vector3(311.8, 6.8, -49.0), 60, Color(1, 0.82, 0.2), PI * 0.5, 8)
	w.building_rects.append(Rect2(302.0, -64.0, 10.0, 30.0))
	# pit garajları (start düzlüğünün kuzeyinde, batıda)
	for g in 4:
		var gz := 16.0 + g * 7.0
		w.box(Vector3(8.0, 4.0, 0.3), Vector3(306.0, 2.0, gz - 3.35), conc)
		w.box(Vector3(0.3, 4.0, 7.0), Vector3(302.15, 2.0, gz), conc)
		w.box(Vector3(8.2, 0.3, 7.2), Vector3(306.0, 4.15, gz), Tex.color_mat(Color(0.2, 0.22, 0.25), 0.5), false)
		w.box(Vector3(0.06, 3.2, 6.0), Vector3(310.1, 1.6, gz), Tex.color_mat(Color(0.55, 0.57, 0.6), 0.5, 0.5))   # v0.42.2: kepenkten geçiliyordu
		w.box(Vector3(0.08, 0.5, 3.0), Vector3(310.15, 3.6, gz), Tex.emissive_mat(Color(0.95, 0.75, 0.2), 1.0), false)
		w.label("PIT %d" % (g + 1), Vector3(310.22, 3.6, gz), 34, Color(0.05, 0.05, 0.05), PI * 0.5, 0)
	w.box(Vector3(8.0, 4.0, 0.3), Vector3(306.0, 2.0, 40.65), conc)
	w.building_rects.append(Rect2(302.0, 12.6, 8.0, 28.0))
	# yarış kontrol kulesi
	w.box(Vector3(5.0, 9.0, 5.0), Vector3(306.0, 4.5, -71.0), conc)
	w.box(Vector3(6.0, 2.4, 6.0), Vector3(306.0, 10.2, -71.0), Tex.color_mat(Color(0.3, 0.5, 0.6, 0.55), 0.1, 0.4), false)
	w.box(Vector3(6.4, 0.3, 6.4), Vector3(306.0, 11.55, -71.0), Tex.color_mat(Color(0.12, 0.13, 0.15), 0.5), false)
	w.label("YARIŞ KONTROL", Vector3(309.05, 8.3, -71.0), 40, Color(1, 1, 1), PI * 0.5, 6)
	w.building_rects.append(Rect2(303.5, -73.5, 5.0, 5.0))
	# reklam panoları (start düzlüğünün doğusunda) — kurgusal firmalar
	var ads := [["BULVAR MARKET", Color(0.1, 0.45, 0.2)], ["MAHALLE FM", Color(0.75, 0.15, 0.4)], ["HIRT ÇAY OCAĞI", Color(0.6, 0.12, 0.08)],
		["DOĞU OTOPARKI", Color(0.1, 0.25, 0.6)], ["USTA KEMAL KAPORTA", Color(0.85, 0.55, 0.05)], ["DOĞU KONSER", Color(0.15, 0.12, 0.3)]]
	for k in ads.size():
		var az := 30.0 - k * 26.0
		var ap := Vector2(339.0, az)
		if _near_track(ap, cl, 10.0):
			continue
		w.box(Vector3(0.3, 2.6, 9.0), Vector3(ap.x, 1.9, ap.y), Tex.color_mat(ads[k][1], 0.6))
		for s in [-1.0, 1.0]:
			w.label(ads[k][0], Vector3(ap.x + s * 0.17, 1.9, ap.y), 50, Color(1, 1, 1), s * PI * 0.5, 4)
		w.box(Vector3(0.15, 0.6, 0.15), Vector3(ap.x, 0.3, ap.y - 4.0), steel, false)
		w.box(Vector3(0.15, 0.6, 0.15), Vector3(ap.x, 0.3, ap.y + 4.0), steel, false)
	# ışık kuleleri (projektör başlıkları)
	for lp in [Vector2(334, -140), Vector2(352, -150), Vector2(352, 40), Vector2(334, 70), Vector2(398 - 5, -60), Vector2(358, -60)]:
		if _near_track(lp, cl, 9.0):
			continue
		w.box(Vector3(0.5, 14.0, 0.5), Vector3(lp.x, 7.0, lp.y), steel)
		w.box(Vector3(2.4, 1.2, 0.5), Vector3(lp.x, 14.4, lp.y), Tex.color_mat(Color(0.15, 0.15, 0.17), 0.5), false)
		for k in 6:
			w.box(Vector3(0.32, 0.32, 0.06), Vector3(lp.x - 0.9 + (k % 3) * 0.9, 14.2 + (k / 3) * 0.45, lp.y + 0.27), Tex.emissive_mat(Color(1.0, 0.95, 0.85), 2.5), false)
	# görevli kulübeleri (köşelerde)
	for mp in [Vector2(350, -206), Vector2(393, -105), Vector2(358, 109), Vector2(395, 30)]:
		if _near_track(mp, cl, 9.0):
			continue
		w.box(Vector3(2.0, 2.4, 2.0), Vector3(mp.x, 1.2, mp.y), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.6))
		w.box(Vector3(2.2, 0.15, 2.2), Vector3(mp.x, 2.48, mp.y), red, false)
	# paddock tabelası
	w.box(Vector3(0.3, 1.6, 10.4), Vector3(297.0, 5.2, -23.0), Tex.color_mat(Color(0.08, 0.09, 0.11), 0.5), false)
	w.label("DOĞU PİSTİ · PADDOCK", Vector3(296.82, 5.2, -23.0), 50, Color(1, 0.82, 0.2), -PI * 0.5, 6)
	for z in [-17.7, -28.3]:
		w.box(Vector3(0.35, 6.0, 0.35), Vector3(297.0, 3.0, z), steel)
	w.points["drift_alan"] = Vector3(306.0, 0, -23.0)
	w.shop_labels["Yarış ve Drift Alanı"] = w.points["drift_alan"]

# ---------------------------------------------------------------- çevre: binalar, dükkânlar, park, ağaçlar
# v0.36.0: mahallede zaten olan dükkânların kopyaları (eczane, berber, tekel, oto yıkama, çiçekçi, emlak) boş dükkâna çevrildi
const SHOPS_N := [["DÖNERCİ HALİL", Color(0.75, 0.2, 0.08)], ["BÜFE 24", Color(0.12, 0.4, 0.75)], ["KİRALIK", Color(0.5, 0.5, 0.5)],
	["KAFE DOĞU", Color(0.35, 0.22, 0.12)], ["DEVREN KİRALIK", Color(0.5, 0.5, 0.5)], ["SATILIK", Color(0.5, 0.5, 0.5)], ["KUAFÖR NUR", Color(0.7, 0.2, 0.5)]]
const SHOPS_S := [["PİDE SALONU", Color(0.7, 0.35, 0.05)], ["KIRTASİYE", Color(0.2, 0.45, 0.7)], ["KİRALIK", Color(0.5, 0.5, 0.5)],
	["MANAV", Color(0.25, 0.55, 0.15)], ["DÖVÜŞ SALONU", Color(0.55, 0.06, 0.06)], ["DEVREN KİRALIK", Color(0.5, 0.5, 0.5)], ["KİRALIK", Color(0.5, 0.5, 0.5)], ["PASTANE", Color(0.75, 0.55, 0.3)]]

static func _storefront(w, x0: float, x1: float, z_front: float, facing: float, title: String, col: Color) -> void:
	# v0.27.4: temiz dükkân cephesi (WorldBuilder.shopfront); apartmanın zemin kat penceresi yok
	# v0.27.6: apartman altı değil, bağımsız ve içine yürüyerek girilen dükkân
	ShopInteriors.build_street(w, x0, x1, z_front, facing, title, col)

static func _row(w, x0: float, x1: float, z_front: float, depth: float, facing: float, shops: Array, floors_min: int, floors_max: int, rng: RandomNumberGenerator) -> void:
	var gap := 3.0
	var bw := 13.0
	var n := int((x1 - x0 + gap) / (bw + gap))
	var k := 0
	for i in n:
		var bx0 := x0 + i * (bw + gap)
		var bx1 := bx0 + bw
		var fl_n: = rng.randi_range(floors_min, floors_max)
		var var_n: = rng.randi() % 6
		if shops.is_empty():
			w.apartment(bx0, bx1, z_front, depth, fl_n, facing, var_n, true, false)
		else:
			var s: Array = shops[k % shops.size()]
			_storefront(w, bx0 + 0.4, bx1 - 0.4, z_front, facing, s[0], s[1])
			k += 1
		if i < n - 1:
			w._side_garden(bx1, bx1 + gap, z_front, depth, facing)

static func build_surroundings(w) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 22808
	var path_mat: StandardMaterial3D = Tex.pbr("pavement", Vector3(2, 2, 2), null, 0.9)
	# kuzey (konserle yol arası): yola bakan dükkânlı apartman sırası
	_row(w, 190.0, 283.0, -10.5, 12.0, 1.0, SHOPS_N, 4, 6, rng)
	# arkasında park: çim, yollar, çeşme, ağaçlar, banklar, çiçek tarhları
	var pk := Rect2(190.0, -73.0, 92.0, 47.0)
	w.box(Vector3(pk.size.x, 0.03, pk.size.y), Vector3(pk.get_center().x, 0.015, pk.get_center().y), w.m_grass, false)
	w.box(Vector3(pk.size.x, 0.035, 3.0), Vector3(pk.get_center().x, 0.02, pk.get_center().y), path_mat, false)
	w.box(Vector3(3.0, 0.035, pk.size.y), Vector3(pk.get_center().x, 0.02, pk.get_center().y), path_mat, false)
	var fc := Vector3(pk.get_center().x, 0, pk.get_center().y)
	w.cylinder(4.2, 0.6, fc + Vector3(0, 0.3, 0), Tex.color_mat(Color(0.75, 0.74, 0.7), 0.7), true)
	w.cylinder(3.8, 0.05, fc + Vector3(0, 0.58, 0), Tex.color_mat(Color(0.25, 0.45, 0.6, 0.85), 0.05, 0.2))
	w.cylinder(0.5, 2.0, fc + Vector3(0, 1.3, 0), Tex.color_mat(Color(0.75, 0.74, 0.7), 0.7))
	w.cylinder(1.2, 0.25, fc + Vector3(0, 2.35, 0), Tex.color_mat(Color(0.75, 0.74, 0.7), 0.7))
	for k in 40:
		var tp := Vector3(rng.randf_range(pk.position.x + 2, pk.end.x - 2), 0.02, rng.randf_range(pk.position.y + 2, pk.end.y - 2))
		if absf(tp.x - fc.x) < 6.0 or absf(tp.z - fc.z) < 4.0:
			continue
		w.tree(tp, rng.randf_range(0.8, 1.25))
	for k in 8:
		var bp := Vector3(fc.x - 30.0 + k * 8.5, 0, fc.z + (2.6 if k % 2 == 0 else -2.6))
		w.box(Vector3(2.0, 0.08, 0.55), bp + Vector3(0, 0.46, 0), w.m_wood, false)
		w.box(Vector3(2.0, 0.45, 0.06), bp + Vector3(0, 0.75, (0.26 if k % 2 == 0 else -0.26)), w.m_wood, false)
		w.box(Vector3(0.08, 0.44, 0.5), bp + Vector3(-0.9, 0.22, 0), w.m_metal, false)
		w.box(Vector3(0.08, 0.44, 0.5), bp + Vector3(0.9, 0.22, 0), w.m_metal, false)
	for c in [Vector3(fc.x - 14, 0.03, fc.z - 9), Vector3(fc.x + 14, 0.03, fc.z + 9), Vector3(fc.x + 14, 0.03, fc.z - 9), Vector3(fc.x - 14, 0.03, fc.z + 9)]:
		w.flower_bed(c, 4.0, 2.0)
	for k in 6:
		var lp := Vector3(fc.x - 40.0 + k * 16.0, 0, fc.z + 1.8)
		w.cylinder(0.07, 3.6, lp + Vector3(0, 1.8, 0), w.m_metal)
		w.sphere(0.22, lp + Vector3(0, 3.7, 0), w.bulb_mat)
	w.label("DOĞU PARKI", Vector3(fc.x, 3.6, pk.end.y + 0.05), 50, Color(0.95, 0.9, 0.6), 0.0, 6)
	# güney: yola bakan dükkânlı sıra + arkada iki apartman sırası
	# v0.58.0: sıranın ilk iki yeri (salon yolunun ağzı) Şahin Motors ve Tuncay Modifiye
	_row(w, 198.5, 284.0, 10.5, 12.0, -1.0, SHOPS_S, 4, 6, rng)
	_row(w, 166.0, 284.0, 44.0, 12.0, -1.0, [], 5, 7, rng)
	_row(w, 166.0, 284.0, 84.0, 12.0, -1.0, [], 5, 8, rng)
	# sıralar arası: otopark çizgili asfalt, avlu çimenleri, ağaçlar, çocuk parkı
	w.box(Vector3(118.0, 0.03, 9.0), Vector3(225.0, 0.015, 28.0), w.m_asphalt, false)
	for k in 26:
		w.box(Vector3(0.12, 0.012, 4.5), Vector3(168.0 + k * 4.4, 0.04, 28.0), Tex.color_mat(Color(0.92, 0.92, 0.88), 0.7), false)
	w.box(Vector3(108.0, 0.03, 26.0), Vector3(220.0, 0.015, 70.0), w.m_grass, false)   # v0.44.5: x 274 ötesi emniyet iç mekânı (çim ve ağaç girmesin)
	for k in 26:
		var tp := Vector3(rng.randf_range(168.0, 271.0), 0.02, rng.randf_range(60.0, 81.0))
		if tp.x > 222.0 and tp.x < 242.0:
			continue
		w.tree(tp, rng.randf_range(0.8, 1.2))
	_playground(w, Vector3(232.0, 0, 70.0))
	# açık artırma salonunun arkası: yeşil alan ve ağaçlar
	# v0.26: yeşil alanın yerine Şahin Motors galeri + Tuncay Modifiye (bkz. gallery_builder.gd)
	# v0.58.0: galeri yol ağzına taşındı (build_compact); buradaki alan yine yeşil alan ve ağaçlar
	load("res://scripts/world/gallery_builder.gd").build_compact(w)
	w.box(Vector3(58.0, 0.03, 40.0), Vector3(137.0, 0.015, 92.0), w.m_grass, false)
	for k in 34:
		w.tree(Vector3(rng.randf_range(110.0, 164.0), 0.02, rng.randf_range(74.0, 110.0)), rng.randf_range(0.8, 1.25))
	# sokak ağaçları (ana yolun iki yanı)
	for x in range(168, 280, 13):
		for z in [-8.2, 8.4]:
			if z > 0 and x < 198:
				continue   # v0.58.0: Şahin Motors ve Tuncay Modifiye cepheleri
			if z < 0 and x < 194:
				continue   # konser salonu yolu ve yaya güzergâhı
			w.tree(Vector3(float(x), 0.02, z), 0.75)

static func _playground(w, c: Vector3) -> void:
	var sand: StandardMaterial3D = Tex.pbr("dirt", Vector3(3, 3, 3), null, 1.0).duplicate()
	sand.albedo_color = Color(0.92, 0.82, 0.62)
	var red := Tex.color_mat(Color(0.85, 0.15, 0.1), 0.5)
	var blue := Tex.color_mat(Color(0.15, 0.35, 0.8), 0.5)
	var yellow := Tex.color_mat(Color(0.95, 0.8, 0.15), 0.5)
	w.box(Vector3(18.0, 0.04, 14.0), c + Vector3(0, 0.03, 0), sand, false)
	# salıncak
	for x in [-6.5, -2.5]:
		w.box(Vector3(0.15, 2.6, 0.15), c + Vector3(x, 1.3, -4.0), red)
	w.box(Vector3(4.3, 0.15, 0.15), c + Vector3(-4.5, 2.6, -4.0), red, false)
	for x in [-5.5, -3.5]:
		w.box(Vector3(0.03, 1.9, 0.03), c + Vector3(x, 1.6, -4.0), Tex.color_mat(Color(0.6, 0.6, 0.6), 0.4, 0.8), false)
		w.box(Vector3(0.5, 0.06, 0.25), c + Vector3(x, 0.6, -4.0), blue, false)
	# kaydırak
	w.box(Vector3(1.4, 2.0, 1.4), c + Vector3(4.0, 1.0, -3.0), yellow)
	var sl := BoxMesh.new()
	sl.size = Vector3(0.9, 0.08, 4.0)
	w._batch(sl, Transform3D(Basis(Vector3.RIGHT, -0.5), c + Vector3(4.0, 1.05, -0.9)), blue)
	# tahterevalli, kum havuzu kenarı, banklar
	w.box(Vector3(3.6, 0.12, 0.3), c + Vector3(-3.0, 0.5, 3.5), yellow, false)
	w.box(Vector3(0.3, 0.45, 0.3), c + Vector3(-3.0, 0.22, 3.5), red, false)
	for x in [3.0, 6.0]:
		w.box(Vector3(2.0, 0.08, 0.5), c + Vector3(x, 0.45, 5.5), w.m_wood, false)
	w.label("ÇOCUK PARKI", c + Vector3(0, 2.8, -7.0), 40, Color(1, 0.9, 0.4), PI, 5)
