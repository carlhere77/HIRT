class_name StationGround
extends RefCounted
## v0.44.5: Emniyet giriş katı (1. kat) baştan. Plan (yerel, PD_O'ya göre, x −24…24, z −10…10):
##   güney şerit (z 6.5…10)  : giriş kapısı (x 0), X-ray ve kapı dedektörü, emanet odası (silahlar burada), asansör
##   lobi (x −12…12, z −1…6.5): geniş ve ferah danışma salonu; kuzeyde üç gişeli uzun banko
##   bankonun arkası (z −4…−1): personel çalışma alanı; kuzeyde arşiv, komiser yrd., ifade odası, komiser odası
##   batı (x −24…−12)        : 6 m genişliğinde açık girişli bekleme salonu, kantin, toplum destekli polislik
##   doğu (x 12…24)          : büyütülmüş nezarethane (4 hücre + nöbetçi masası), sorgu, gözlem, delil, K-9
## Eski cephanelik kaldırıldı; ruhsat başvurusu Gişe 2'ye taşındı.

const O: = InteriorBuilder.PD_O
const H: = 3.4
const SF: = preload("res://scripts/world/station_floors.gd")

static func build(w: WorldBuilder) -> void:
	var o: = O
	var terrazzo: = Tex.pbr("tiles", Vector3(1.2, 1.2, 1.2), Tex.tiles(Color(0.9, 0.9, 0.88), Color(0.84, 0.84, 0.82)), 0.5)
	var wall_m: = Tex.color_mat(Color(0.95, 0.95, 0.93), 0.85)
	var navy: = Tex.color_mat(Color(0.07, 0.16, 0.42), 0.45)
	var ceil_m: = Tex.color_mat(Color(0.97, 0.97, 0.96), 0.9)
	var wood: = Tex.color_mat(Color(0.5, 0.36, 0.23), 0.5)
	var white_lam: = Tex.color_mat(Color(0.9, 0.9, 0.88), 0.5)
	var grey_body: = Tex.color_mat(Color(0.35, 0.36, 0.38), 0.5)
	var fabric: = Tex.color_mat(Color(0.15, 0.17, 0.22), 0.85)
	var steel: = Tex.color_mat(Color(0.7, 0.72, 0.75), 0.25, 0.85)
	var dark: = Tex.color_mat(Color(0.08, 0.08, 0.09), 0.4)
	var trim: = Tex.color_mat(Color(0.3, 0.31, 0.34), 0.5, 0.3)
	var conc: = Tex.pbr("concrete", Vector3(3, 3, 3), null, 0.9)
	var sky: = Tex.emissive_mat(Color(0.78, 0.87, 0.97), 0.65)
	var wframe: = Tex.color_mat(Color(0.25, 0.26, 0.28), 0.4, 0.6)
	SF._shell(w, o, -24, 24, -10, 10, H, terrazzo, wall_m, ceil_m)
	# lacivert duvar dibi bandı (lobi ve bekleme salonu)
	for seg in [[Vector3(-11.88, 0, 8.0), Vector3(0.02, 0.9, 4.0)], [Vector3(-23.88, 0, 3.5), Vector3(0.02, 0.9, 13.0)], [Vector3(11.88, 0, 0.0), Vector3(0.02, 0.9, 2.0)],
			[Vector3(-18.0, 0, 9.88), Vector3(12.0, 0.9, 0.02)], [Vector3(-7.75, 0, 9.88), Vector3(8.3, 0.9, 0.02)], [Vector3(8.0, 0, 9.88), Vector3(8.0, 0.9, 0.02)]]:
		w.box(seg[1], o + seg[0] + Vector3(0, 0.45, 0), navy, false)
	# ---------------------------------------------------------------- duvarlar
	SF._wall(w, o + Vector3(-12, 0, -10), o + Vector3(-12, 0, 10), o.y, H, wall_m, [[10.0, 16.0]], 0.2, 3.0)   # bekleme salonu: 6 m açık giriş
	SF._wall(w, o + Vector3(-24, 0, -3), o + Vector3(-12, 0, -3), o.y, H, wall_m, [[2.0, 5.0], [8.3, 9.9]])      # kantin (geniş), TDP
	SF._wall(w, o + Vector3(-17, 0, -10), o + Vector3(-17, 0, -3), o.y, H, wall_m)
	SF._wall(w, o + Vector3(-12, 0, -4), o + Vector3(12, 0, -4), o.y, H, wall_m, [[2.3, 3.7], [8.3, 9.7], [14.3, 15.7], [20.3, 21.9]])
	for px in [-6.0, 0.0, 6.0]:
		SF._wall(w, o + Vector3(px, 0, -10), o + Vector3(px, 0, -4), o.y, H, wall_m)
	SF._wall(w, o + Vector3(12, 0, -10), o + Vector3(12, 0, 10), o.y, H, wall_m, [[6.4, 8.4], [12.6, 14.6]])
	SF._wall(w, o + Vector3(12, 0, 1), o + Vector3(24, 0, 1), o.y, H, wall_m)
	SF._wall(w, o + Vector3(12, 0, -4), o + Vector3(24, 0, -4), o.y, H, wall_m, [[2.0, 3.4], [6.0, 7.2], [9.6, 10.8]])
	SF._wall(w, o + Vector3(17, 0, -10), o + Vector3(17, 0, -4), o.y, H, wall_m, [[1.5, 4.5]], 0.2, 2.2)       # gözlem camı boşluğu
	SF._wall(w, o + Vector3(20, 0, -10), o + Vector3(20, 0, -4), o.y, H, wall_m)
	for d in [[Vector3(-24, 0, -3), Vector3(-12, 0, -3), 8.3, 9.9], [Vector3(-12, 0, -4), Vector3(12, 0, -4), 2.3, 3.7], [Vector3(-12, 0, -4), Vector3(12, 0, -4), 8.3, 9.7],
			[Vector3(-12, 0, -4), Vector3(12, 0, -4), 14.3, 15.7], [Vector3(-12, 0, -4), Vector3(12, 0, -4), 20.3, 21.9], [Vector3(12, 0, -10), Vector3(12, 0, 10), 6.4, 8.4],
			[Vector3(12, 0, -10), Vector3(12, 0, 10), 12.6, 14.6], [Vector3(12, 0, -4), Vector3(24, 0, -4), 2.0, 3.4], [Vector3(12, 0, -4), Vector3(24, 0, -4), 6.0, 7.2], [Vector3(12, 0, -4), Vector3(24, 0, -4), 9.6, 10.8]]:
		SF._frame(w, o + d[0], o + d[1], d[2], d[3], o.y, trim)
	# bekleme salonu girişi: geniş açıklığa iki yanda lacivert pilastr ve üstte ışıklı başlık
	for pz in [0.0, 6.0]:
		w.box(Vector3(0.5, 3.0, 0.5), o + Vector3(-12, 1.5, pz), navy)
	w.box(Vector3(0.36, 0.4, 6.0), o + Vector3(-12, 3.2, 3.0), navy, false)
	w.label("BEKLEME SALONU", o + Vector3(-11.8, 3.2, 3.0), 30, Color(1, 1, 1), PI * 0.5, 0)
	w.label("BEKLEME SALONU", o + Vector3(-12.2, 3.2, 3.0), 30, Color(1, 1, 1), - PI * 0.5, 0)
	# pencereler (dış duvarlar)
	SF._windows(w, o + Vector3(-24, 0, -10), o + Vector3(24, 0, -10), o.y, Vector3(0, 0, 1), [[0.6, 6.4], [8.6, 11.4], [20.6, 23.4], [26.6, 29.4], [32.6, 34.4]], sky, wframe)
	SF._windows(w, o + Vector3(-24, 0, -10), o + Vector3(-24, 0, 10), o.y, Vector3(1, 0, 0), [[2.0, 6.4]], sky, wframe)
	SF._windows(w, o + Vector3(24, 0, -10), o + Vector3(24, 0, 10), o.y, Vector3(-1, 0, 0), [[6.6, 10.4]], sky, wframe)

	_entrance(w, o, navy, dark, steel, white_lam, grey_body, fabric)
	_lobby(w, o, navy, wood, dark, steel)
	_counter(w, o, navy, wood, white_lam, grey_body, fabric, dark)
	_offices(w, o, wood, white_lam, grey_body, fabric, navy)
	_waiting(w, o, navy, wood, steel, fabric, white_lam, grey_body)
	_east(w, o, conc, steel, dark, white_lam, grey_body, fabric, wood, navy)
	_signs(w, o)
	# tavan ışıkları
	SF._ceiling_lights(w, o, -12, 12, -1, 10, H, 2.6)
	SF._ceiling_lights(w, o, -24, -12, -3, 10, H, 3.0)
	SF._ceiling_lights(w, o, -12, 12, -10, -1, H, 3.0)
	SF._ceiling_lights(w, o, 12, 24, -10, 10, H, 3.0)
	SF._ceiling_lights(w, o, -24, -12, -10, -3, H, 3.5)
	for lp in [Vector3(-6, H - 0.4, 2.5), Vector3(6, H - 0.4, 2.5), Vector3(0, H - 0.4, 8.0), Vector3(-18, H - 0.4, 3.5), Vector3(-18, H - 0.4, -6.5),
			Vector3(-6, H - 0.4, -6.5), Vector3(6, H - 0.4, -6.5), Vector3(18, H - 0.4, 5.5), Vector3(18, H - 0.4, -1.5), Vector3(16, H - 0.4, -7.0), Vector3(0, H - 0.4, -2.5)]:
		SF._light(w, o + lp, 7.5, 0.9, Color(0.95, 0.97, 1.0))

	w.points["pd_spawn"] = o + Vector3(0, 0.2, 6.4)
	w.points["pd_exit"] = o + Vector3(0, 0, 9.35)
	w.points["pd_desk"] = o + Vector3(0, 0, -0.05)
	w.points["pd_cell"] = o + Vector3(13.5, 0.2, 8.6)
	w.points["pd_kamera"] = o + Vector3(15.5, 0, -0.9)
	w.points["pd_gozlem"] = o + Vector3(18.6, 0, -6.0)
	w.points["pd_cephanelik"] = o + Vector3(6.0, 0, -0.05)
	w.points["pd_delil"] = o + Vector3(22.2, 0, -3.3)
	w.points["pd_k9"] = o + Vector3(21.8, 0, -1.4)
	w.points["pd_sira"] = o + Vector3(-13.2, 0, 7.4)
	w.points["pd_pano"] = o + Vector3(-18.0, 0, 9.3)


# ---------------------------------------------------------------- giriş: güvenlik, emanet, asansör
static func _entrance(w: WorldBuilder, o: Vector3, navy: Material, dark: Material, steel: Material, white_lam: Material, grey_body: Material, fabric: Material) -> void:
	# giriş kapısı (görsel) ve paspas
	w.box(Vector3(2.4, 2.7, 0.08), o + Vector3(0, 1.35, 9.86), Tex.color_mat(Color(0.2, 0.25, 0.3, 0.85), 0.05, 0.3), false)
	w.box(Vector3(0.06, 2.7, 0.1), o + Vector3(0, 1.35, 9.84), steel, false)
	w.box(Vector3(2.4, 0.015, 1.4), o + Vector3(0, 0.008, 9.2), Tex.color_mat(Color(0.18, 0.18, 0.2), 0.95), false)
	w.box(Vector3(0.7, 0.2, 0.04), o + Vector3(0, 2.9, 9.86), Tex.emissive_mat(Color(0.1, 0.75, 0.3), 1.4), false)
	w.label("ÇIKIŞ", o + Vector3(0, 2.9, 9.83), 13, Color(1, 1, 1), PI, 0)
	# kapı dedektörü
	for sx in [-0.55, 0.55]:
		w.box(Vector3(0.12, 2.1, 0.45), o + Vector3(sx, 1.05, 8.2), Tex.color_mat(Color(0.8, 0.8, 0.78), 0.5))
	w.box(Vector3(1.22, 0.15, 0.45), o + Vector3(0, 2.15, 8.2), Tex.color_mat(Color(0.8, 0.8, 0.78), 0.5), false)
	w.box(Vector3(0.3, 0.05, 0.05), o + Vector3(0, 2.1, 7.97), Tex.emissive_mat(Color(0.2, 1.0, 0.3), 1.5), false)
	# X-ray bagaj makinesi (dedektörün solunda) ve operatör masası
	var c: = o + Vector3(-1.6, 0, 8.4)
	var body: = Tex.color_mat(Color(0.82, 0.83, 0.85), 0.4, 0.3)
	var tray: = Tex.color_mat(Color(0.45, 0.47, 0.5), 0.6)
	w.box(Vector3(0.8, 0.72, 2.4), c + Vector3(0, 0.36, 0), body)
	w.box(Vector3(0.62, 0.02, 2.4), c + Vector3(0, 0.73, 0), Tex.color_mat(Color(0.08, 0.08, 0.09), 0.85), false)
	w.box(Vector3(0.9, 0.78, 1.0), c + Vector3(0, 1.13, 0), body, false)
	for zz in [0.51, -0.51]:
		w.box(Vector3(0.6, 0.5, 0.02), c + Vector3(0, 0.98, zz), dark, false)
	w.box(Vector3(0.92, 0.12, 0.3), c + Vector3(0, 1.4, 0), navy, false)
	w.label("X-RAY", c + Vector3(0.47, 1.4, 0), 14, Color(1, 1, 1), PI * 0.5, 0)
	for tz in [0.85, -0.85]:
		w.box(Vector3(0.48, 0.07, 0.38), c + Vector3(0, 0.775, tz), tray, false)
	SF._desk(w, o + Vector3(-2.85, 0, 8.2), PI * 0.5, white_lam, grey_body, 151, 1, 1.0, 0.6)
	SF._chair(w, o + Vector3(-3.45, 0, 8.2), PI * 0.5, fabric)
	w.box(Vector3(3.0, 0.55, 0.04), o + Vector3(-1.0, 2.75, 6.9), Tex.color_mat(Color(0.95, 0.75, 0.1), 0.5), false)
	w.label("GÜVENLİK KONTROLÜ\nSilah ve kesici aletleri tepsiye koyunuz", o + Vector3(-1.0, 2.75, 6.93), 14, Color(0.08, 0.08, 0.09), 0.0, 0)
	for sx in [-1.3, 1.3]:
		w.box(Vector3(0.015, 0.4, 0.015), o + Vector3(-1.0 + sx, 3.2, 6.9), dark, false)
	# emanet odası (x 2…6, z 7…10): cam bankolu, içinde numaralı dolaplar ve silah rafı
	var gl: = Tex.color_mat(Color(0.7, 0.82, 0.88, 0.25), 0.03, 0.2)
	SF._wall(w, o + Vector3(2, 0, 7), o + Vector3(6, 0, 7), o.y, H, Tex.color_mat(Color(0.95, 0.95, 0.93), 0.85), [[3.0, 3.9]])
	SF._wall(w, o + Vector3(2, 0, 10), o + Vector3(2, 0, 7), o.y, H, Tex.color_mat(Color(0.95, 0.95, 0.93), 0.85), [[0.5, 2.5]], 0.2, 2.3)
	w.box(Vector3(0.6, 1.05, 2.0), o + Vector3(2.0, 0.525, 8.5), Tex.color_mat(Color(0.5, 0.36, 0.23), 0.5))
	w.box(Vector3(0.75, 0.05, 2.1), o + Vector3(2.0, 1.07, 8.5), Tex.color_mat(Color(0.25, 0.25, 0.27), 0.4), false)
	w.box(Vector3(0.03, 1.2, 2.0), o + Vector3(2.0, 1.7, 8.5), gl, false)
	w.box(Vector3(0.04, 0.2, 0.5), o + Vector3(1.95, 1.2, 8.5), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.4), false)   # evrak gözü
	for r in 4:
		for k in 5:
			var lp: = o + Vector3(5.7, 0.45 + r * 0.5, 7.5 + k * 0.48)
			w.box(Vector3(0.4, 0.46, 0.44), lp, Tex.color_mat(Color(0.55, 0.58, 0.62), 0.35, 0.6), false)
			w.box(Vector3(0.01, 0.06, 0.08), lp + Vector3(-0.205, 0.12, 0.1), Tex.color_mat(Color(0.95, 0.95, 0.9)), false)
			w.label(str(r * 5 + k + 1), lp + Vector3(-0.207, -0.05, 0), 9, Color(0.1, 0.1, 0.1), - PI * 0.5, 0)
	InteriorBuilder._collider(w, Vector3(0.45, 2.0, 2.5), o + Vector3(5.7, 1.0, 8.5))
	w.box(Vector3(1.6, 1.4, 0.3), o + Vector3(3.8, 0.9, 9.75), Tex.color_mat(Color(0.25, 0.27, 0.3), 0.5, 0.5), true)
	for k in 5:
		w.box(Vector3(0.06, 0.8, 0.05), o + Vector3(3.2 + k * 0.3, 1.0, 9.58), dark, false)
	w.label("EMANET", o + Vector3(3.8, 1.75, 9.58), 14, Color(0.95, 0.85, 0.5), PI, 0)
	# v0.44.6: asansör girişten sonra sağda — lobinin doğu duvarında (x = 12, z 7.6), kapısı batıya bakar
	var ac: = o + Vector3(11.88, 0, 7.6)
	w.box(Vector3(0.06, 2.42, 1.4), ac + Vector3(0, 1.21, 0), steel, false)
	w.box(Vector3(0.02, 2.22, 1.18), ac + Vector3(-0.04, 1.12, 0), Tex.color_mat(Color(0.62, 0.64, 0.67), 0.18, 0.95), false)
	w.box(Vector3(0.025, 2.22, 0.012), ac + Vector3(-0.05, 1.12, 0), dark, false)
	w.box(Vector3(0.03, 0.16, 0.36), ac + Vector3(-0.03, 2.58, 0), dark, false)
	w.label("1 ▲▼", ac + Vector3(-0.05, 2.58, 0), 11, Color(1.0, 0.55, 0.15), - PI * 0.5, 0)
	w.box(Vector3(0.025, 0.3, 0.14), ac + Vector3(-0.02, 1.15, -0.95), steel, false)
	for by in [1.21, 1.09]:
		w.box(Vector3(0.02, 0.04, 0.04), ac + Vector3(-0.04, by, -0.95), Tex.emissive_mat(Color(1.0, 0.95, 0.85), 0.8), false)
	w.box(Vector3(0.9, 0.015, 1.4), o + Vector3(11.3, 0.008, 7.6), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.9), false)
	SF._plate(w, o + Vector3(11.86, 2.98, 7.6), Vector3(-1, 0, 0), "ASANSÖR", 1.3, 15)
	SF._directory(w, o + Vector3(11.86, 1.7, 9.3), Vector3(-1, 0, 0))


# ---------------------------------------------------------------- lobi (danışma salonu)
static func _lobby(w: WorldBuilder, o: Vector3, navy: Material, wood: Material, dark: Material, steel: Material) -> void:
	# zemin amblemi: lacivert halka, altın yıldız
	w.cylinder(1.8, 0.012, o + Vector3(0, 0.007, 2.8), navy)
	w.cylinder(1.6, 0.014, o + Vector3(0, 0.008, 2.8), Tex.color_mat(Color(0.93, 0.93, 0.9), 0.5))
	w.cylinder(1.3, 0.016, o + Vector3(0, 0.009, 2.8), navy)
	var lb: = w.label("★", o + Vector3(0, 0.025, 2.8), 260, Color(0.9, 0.76, 0.35), 0.0, 0)
	lb.rotation.x = - PI * 0.5
	# yönlendirme şeritleri (girişten gişelere)
	w.box(Vector3(0.12, 0.004, 5.0), o + Vector3(-0.9, 0.004, 4.0), Tex.color_mat(Color(0.95, 0.75, 0.1), 0.6), false)
	w.box(Vector3(0.12, 0.004, 5.0), o + Vector3(0.9, 0.004, 4.0), Tex.color_mat(Color(0.2, 0.45, 0.9), 0.6), false)
	# saksılar ve bank grupları (duvar diplerinde, yol açık)
	for pp in [Vector3(-11.3, 0, 6.2), Vector3(-11.3, 0, -0.3), Vector3(11.3, 0, 5.4), Vector3(11.3, 0, -0.3), Vector3(-4.5, 0, 6.6), Vector3(4.5, 0, 6.6)]:
		InteriorBuilder._plant(w, o + pp)
	for bx in [-7.5, 7.5]:
		w.box(Vector3(2.6, 0.08, 0.55), o + Vector3(bx, 0.45, 6.3), wood, true)
		w.box(Vector3(2.6, 0.5, 0.08), o + Vector3(bx, 0.75, 6.6), wood, false)
		for lx in [-1.1, 1.1]:
			w.box(Vector3(0.08, 0.44, 0.5), o + Vector3(bx + lx, 0.22, 6.3), steel, false)
		for k in 3:
			w.seats.append([o + Vector3(bx - 0.8 + k * 0.8, 0, 6.25), 0.0 + PI, "pd_lobby"])
	# aranlar panosu (batı duvarının güney parçası) ve duyuru ekranı
	w.box(Vector3(0.04, 1.3, 2.4), o + Vector3(-11.86, 1.65, 8.0), Tex.color_mat(Color(0.55, 0.42, 0.28), 0.9), false)
	w.label("ARANANLAR", o + Vector3(-11.83, 2.15, 8.0), 30, Color(0.75, 0.08, 0.08), PI * 0.5, 3)
	var wanted_lbl: = w.label("—", o + Vector3(-11.83, 1.5, 8.0), 18, Color(0.1, 0.1, 0.1), PI * 0.5, 0)
	wanted_lbl.width = 220
	wanted_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	w.set_meta("wanted_board", wanted_lbl)
	SF._screen(w, o + Vector3(8.6, 2.0, 9.86), Vector3(0, 0, -1), 1.6, 0.9, Color(0.1, 0.2, 0.42), "155 POLİS İMDAT\nKADES — tek tuşla yardım\nDolandırıcılara dikkat:\npolis sizden para istemez", 12)
	InteriorBuilder._clock(w, o + Vector3(4.0, 2.75, 9.86), Vector3(0, 0, -1))
	InteriorBuilder._extinguisher(w, o + Vector3(-11.75, 0, 9.5))
	InteriorBuilder._extinguisher(w, o + Vector3(11.75, 0, 2.1))
	# su sebili
	w.box(Vector3(0.35, 1.2, 0.35), o + Vector3(11.6, 0.6, 1.2), Tex.color_mat(Color(0.92, 0.92, 0.9)), true)
	w.cylinder(0.14, 0.4, o + Vector3(11.6, 1.4, 1.2), Tex.color_mat(Color(0.5, 0.7, 0.95, 0.6), 0.05))


# ---------------------------------------------------------------- banko ve personel alanı
static func _counter(w: WorldBuilder, o: Vector3, navy: Material, wood: Material, white_lam: Material, grey_body: Material, fabric: Material, dark: Material) -> void:
	var x0: = -10.5
	var x1: = 10.0
	var cz: = -1.0
	var cx: = (x0 + x1) * 0.5
	w.box(Vector3(x1 - x0, 1.05, 0.7), o + Vector3(cx, 0.525, cz), Tex.color_mat(Color(0.92, 0.92, 0.9), 0.4))
	w.box(Vector3(x1 - x0 + 0.05, 0.2, 0.72), o + Vector3(cx, 0.1, cz), navy, false)
	w.box(Vector3(x1 - x0 + 0.1, 0.05, 0.85), o + Vector3(cx, 1.08, cz), wood, false)
	w.box(Vector3(x1 - x0, 0.75, 0.03), o + Vector3(cx, 1.5, cz - 0.15), Tex.color_mat(Color(0.7, 0.82, 0.88, 0.22), 0.03, 0.2), false)
	for gx in [-3.6, 3.4]:
		w.box(Vector3(0.06, 0.8, 0.86), o + Vector3(gx, 1.47, cz), Tex.color_mat(Color(0.25, 0.26, 0.28), 0.4, 0.5), false)
	# gişe başlıkları (tavandan asılı)
	for gs in [[-7.0, "GİŞE 1 — İHBAR · ŞİKÂYET", Color(0.95, 0.75, 0.1)], [0.0, "DANIŞMA — NÖBETÇİ AMİRİ", Color(1, 1, 1)], [6.7, "GİŞE 2 — KAYIP · DİLEKÇE · RUHSAT", Color(0.55, 0.8, 1.0)]]:
		var gx: float = gs[0]
		w.box(Vector3(5.6 if gx != 0.0 else 4.8, 0.5, 0.06), o + Vector3(gx, 2.75, cz + 0.1), navy, false)
		w.label(gs[1], o + Vector3(gx, 2.75, cz + 0.14), 26, gs[2], 0.0, 0)
		for sx in [-2.0, 2.0]:
			w.box(Vector3(0.015, 0.4, 0.015), o + Vector3(gx + sx, 3.2, cz + 0.1), dark, false)
	# banko arkasında masalar ve monitörler
	for k in 6:
		var dx: = -9.0 + k * 3.4
		SF._desk(w, o + Vector3(dx, 0, -2.75), PI, white_lam, grey_body, 300 + k, 1, 1.4, 0.65)
		SF._chair(w, o + Vector3(dx, 0, -2.1), PI, fabric)
	w.box(Vector3(0.5, 1.3, 0.6), o + Vector3(-11.6, 0.65, -3.5), grey_body, true)
	w.box(Vector3(0.55, 0.45, 0.5), o + Vector3(11.2, 0.6, -3.5), Tex.color_mat(Color(0.85, 0.85, 0.83), 0.5), true)
	w.box(Vector3(0.45, 0.04, 0.3), o + Vector3(11.2, 0.85, -3.5), dark, false)


# ---------------------------------------------------------------- arka ofisler (arşiv, komiser yrd., ifade, komiser)
static func _offices(w: WorldBuilder, o: Vector3, wood: Material, white_lam: Material, grey_body: Material, fabric: Material, navy: Material) -> void:
	var parquet: = Tex.pbr("parquet", Vector3(1.6, 1.6, 1.6), Tex.tiles(Color(0.6, 0.42, 0.28), Color(0.55, 0.38, 0.25)), 1.0)
	for r in [Rect2(-6, -10, 6, 6), Rect2(0, -10, 6, 6), Rect2(6, -10, 6, 6)]:
		w.box(Vector3(r.size.x - 0.2, 0.012, r.size.y - 0.2), o + Vector3(r.get_center().x, 0.006, r.get_center().y), parquet, false)
	# arşiv
	for sx in [-10.8, -8.9]:
		SF._shelf(w, o + Vector3(sx, 0, -9.6), 0.0, 1.8, grey_body, true)
	SF._shelf(w, o + Vector3(-11.6, 0, -6.6), PI * 0.5, 2.6, grey_body, true)
	SF._shelf(w, o + Vector3(-6.4, 0, -6.6), - PI * 0.5, 2.6, grey_body, true)
	SF._title(w, o + Vector3(-9.0, 2.95, -9.82), Vector3(0, 0, 1), "ARŞİV", Color(0.1, 0.2, 0.5), 22)
	# komiser yardımcısı odası
	SF._desk(w, o + Vector3(-3.0, 0, -8.4), 0.0, wood, wood, 401, 1, 1.6, 0.8)
	SF._chair(w, o + Vector3(-3.0, 0, -9.15), 0.0, fabric, true)
	SF._chair(w, o + Vector3(-3.5, 0, -7.2), PI, fabric)
	SF._shelf(w, o + Vector3(-5.6, 0, -6.6), PI * 0.5, 2.0, wood)
	w.box(Vector3(0.04, 1.2, 2.0), o + Vector3(-0.12, 1.65, -7.0), Tex.color_mat(Color(0.97, 0.97, 0.95), 0.3), false)
	w.label("ÇAKALLAR\nYokuşbaşı\n\nNECMİ?", o + Vector3(-0.15, 1.65, -7.0), 16, Color(0.75, 0.1, 0.1), - PI * 0.5, 0)
	SF._title(w, o + Vector3(-3.0, 2.95, -9.82), Vector3(0, 0, 1), "KOMİSER YARDIMCISI", Color(0.1, 0.2, 0.5), 20)
	# ifade / tutanak odası
	w.box(Vector3(1.6, 0.05, 0.9), o + Vector3(3.0, 0.75, -7.2), white_lam, false)
	w.box(Vector3(1.5, 0.72, 0.8), o + Vector3(3.0, 0.36, -7.2), grey_body, true)
	SF._chair(w, o + Vector3(3.0, 0, -8.2), 0.0, fabric)
	SF._chair(w, o + Vector3(3.0, 0, -6.2), PI, fabric)
	SF._monitor(w, o + Vector3(2.6, 0.775, -7.4), 0.4)
	w.box(Vector3(0.3, 0.004, 0.22), o + Vector3(3.3, 0.78, -7.0), Tex.color_mat(Color(0.96, 0.96, 0.93)), false)
	SF._title(w, o + Vector3(3.0, 2.95, -9.82), Vector3(0, 0, 1), "İFADE ODASI", Color(0.1, 0.2, 0.5), 20)
	# komiser odası
	SF._rug(w, o + Vector3(9.0, 0, -7.0), Vector2(4.0, 3.4), Color(0.45, 0.08, 0.1), Color(0.75, 0.6, 0.3))
	SF._exec_desk(w, o + Vector3(9.0, 0, -7.9), 0.0, wood, Tex.color_mat(Color(0.12, 0.08, 0.06), 0.45), "KOMİSER")
	SF._chair(w, o + Vector3(9.0, 0, -8.85), 0.0, Tex.color_mat(Color(0.12, 0.08, 0.06), 0.45), true)
	for gx in [8.3, 9.7]:
		SF._chair(w, o + Vector3(gx, 0, -6.5), PI, fabric)
	SF._flag_stand(w, o + Vector3(6.6, 0, -9.55), true, 1.0)
	SF._shelf(w, o + Vector3(11.6, 0, -7.0), - PI * 0.5, 2.4, wood)
	SF._title(w, o + Vector3(9.0, 2.95, -9.82), Vector3(0, 0, 1), "KOMİSER ODASI", Color(0.1, 0.2, 0.5), 20)


# ---------------------------------------------------------------- bekleme salonu, kantin, TDP
static func _waiting(w: WorldBuilder, o: Vector3, navy: Material, wood: Material, steel: Material, fabric: Material, white_lam: Material, grey_body: Material) -> void:
	var seat_m: = Tex.color_mat(Color(0.12, 0.3, 0.6), 0.5)
	# oturma sıraları (batıya bakar): iki sıra × 7 koltuk, aralarda geniş geçiş
	for rx in [-19.0, -16.0]:
		w.box(Vector3(0.08, 0.06, 8.4), o + Vector3(rx + 0.15, 0.25, 4.1), steel, false)
		InteriorBuilder._collider(w, Vector3(0.6, 0.5, 8.4), o + Vector3(rx, 0.25, 4.1))
		for k in 7:
			var sz: = 0.5 + k * 1.2
			w.box(Vector3(0.5, 0.06, 0.5), o + Vector3(rx, 0.45, sz), seat_m, false)
			w.box(Vector3(0.06, 0.45, 0.5), o + Vector3(rx + 0.25, 0.72, sz), seat_m, false)
			w.box(Vector3(0.04, 0.4, 0.04), o + Vector3(rx, 0.22, sz), steel, false)
			w.seats.append([o + Vector3(rx, 0, sz), - PI * 0.5, "pd_lobby"])
	# batı duvarı: sıra ekranı ve TV
	SF._screen(w, o + Vector3(-23.85, 2.1, 2.0), Vector3(1, 0, 0), 2.0, 0.9, Color(0.08, 0.1, 0.16), "SIRA NO\nGİŞE 1 → 046     GİŞE 2 → 047", 18)
	InteriorBuilder._tv(w, o + Vector3(-23.86, 2.0, 6.0), Vector3(1, 0, 0), "Mahallede asayiş toplantısı")
	# sıramatik (girişte)
	w.box(Vector3(0.5, 1.35, 0.45), o + Vector3(-13.2, 0.675, 8.2), navy, true)
	w.box(Vector3(0.36, 0.3, 0.02), o + Vector3(-13.2, 1.15, 7.97), Tex.emissive_mat(Color(0.6, 0.85, 1.0), 0.9), false)
	w.label("SIRA\nALINIZ", o + Vector3(-13.2, 0.85, 7.96), 14, Color(1, 1, 1), PI, 0)
	# duyuru panosu (güney duvarı)
	w.box(Vector3(2.4, 1.2, 0.04), o + Vector3(-18.0, 1.6, 9.86), Tex.color_mat(Color(0.62, 0.45, 0.28), 0.95), false)
	w.label("DUYURULAR", o + Vector3(-18.0, 2.05, 9.83), 16, Color(0.1, 0.1, 0.1), PI, 0)
	for k in 5:
		w.box(Vector3(0.36, 0.42, 0.01), o + Vector3(-18.9 + k * 0.45, 1.5 + (k % 2) * 0.1, 9.83), Tex.color_mat(Color.from_hsv(0.1 + k * 0.17, 0.25, 0.95)), false)
	InteriorBuilder._plant(w, o + Vector3(-23.3, 0, 9.3))
	InteriorBuilder._plant(w, o + Vector3(-23.3, 0, -2.3))
	w.box(Vector3(0.35, 1.2, 0.35), o + Vector3(-13.0, 0.6, -2.4), Tex.color_mat(Color(0.92, 0.92, 0.9)), true)
	w.cylinder(0.14, 0.4, o + Vector3(-13.0, 1.4, -2.4), Tex.color_mat(Color(0.5, 0.7, 0.95, 0.6), 0.05))
	# kantin (x −24…−17, z −10…−3)
	w.box(Vector3(4.0, 1.05, 0.7), o + Vector3(-20.5, 0.525, -8.4), wood, true)
	w.box(Vector3(4.1, 0.05, 0.8), o + Vector3(-20.5, 1.07, -8.4), Tex.color_mat(Color(0.85, 0.85, 0.83), 0.3), false)
	w.cylinder(0.18, 0.55, o + Vector3(-21.6, 1.37, -8.4), Tex.color_mat(Color(0.75, 0.75, 0.78), 0.2, 0.9))
	w.box(Vector3(0.75, 1.8, 0.7), o + Vector3(-23.4, 0.9, -9.4), Tex.color_mat(Color(0.65, 0.08, 0.08), 0.4, 0.3), true)
	w.box(Vector3(0.5, 1.1, 0.01), o + Vector3(-23.4, 1.15, -9.04), Tex.emissive_mat(Color(0.95, 0.9, 0.75), 0.8), false)
	for tz in [-5.6, -4.0]:
		w.cylinder(0.45, 0.04, o + Vector3(-20.0, 0.75, tz), white_lam)
		w.cylinder(0.05, 0.75, o + Vector3(-20.0, 0.37, tz), steel)
		for sx in [-0.75, 0.75]:
			SF._chair(w, o + Vector3(-20.0 + sx, 0, tz), - PI * 0.5 if sx > 0 else PI * 0.5, fabric)
	w.label("ÇAY 5 ₺ · TOST 40 ₺ · AYRAN 15 ₺", o + Vector3(-20.5, 2.4, -9.85), 16, Color(0.2, 0.15, 0.1), 0.0, 0)
	SF._title(w, o + Vector3(-20.5, 2.9, -9.82), Vector3(0, 0, 1), "KANTİN", Color(0.1, 0.2, 0.5), 22)
	# toplum destekli polislik (x −17…−12)
	SF._desk(w, o + Vector3(-14.5, 0, -7.8), 0.0, white_lam, grey_body, 501, 1)
	SF._chair(w, o + Vector3(-14.5, 0, -8.6), 0.0, fabric)
	SF._chair(w, o + Vector3(-14.9, 0, -6.6), PI, fabric)
	SF._chair(w, o + Vector3(-14.0, 0, -6.6), PI, fabric)
	w.box(Vector3(1.4, 0.012, 1.4), o + Vector3(-16.0, 0.007, -4.2), Tex.color_mat(Color(0.95, 0.75, 0.2), 0.9), false)
	for k in 5:
		w.box(Vector3(0.2, 0.2, 0.2), o + Vector3(-16.4 + k * 0.2, 0.1, -4.2 + (k % 2) * 0.3), Tex.color_mat(Color.from_hsv(k * 0.2, 0.6, 0.9), 0.6), false)
	w.label("KADES · ÇOCUK · KADIN · YAŞLI", o + Vector3(-14.5, 2.4, -9.85), 14, Color(0.1, 0.2, 0.5), 0.0, 0)
	SF._title(w, o + Vector3(-14.5, 2.9, -9.82), Vector3(0, 0, 1), "TOPLUM DESTEKLİ POLİSLİK", Color(0.1, 0.2, 0.5), 16)


# ---------------------------------------------------------------- doğu: nezarethane, sorgu, gözlem, delil, K-9, kamera
static func _east(w: WorldBuilder, o: Vector3, conc: Material, steel: Material, dark: Material, white_lam: Material, grey_body: Material, fabric: Material, wood: Material, navy: Material) -> void:
	var bars: = Tex.color_mat(Color(0.25, 0.27, 0.3), 0.35, 0.85)
	# nezarethane zemini (beton) ve hücreler: 4 hücre (x 12…24, z 6.6…10)
	w.box(Vector3(11.8, 0.012, 8.8), o + Vector3(18.0, 0.007, 5.5), conc, false)
	for px in [15.0, 18.0, 21.0]:
		SF._wall(w, o + Vector3(px, 0, 6.6), o + Vector3(px, 0, 10), o.y, H, Tex.color_mat(Color(0.75, 0.75, 0.73), 0.9))
	var bz: = 6.6
	var bx: = 12.15
	var door_gaps: = [[12.9, 14.1], [15.9, 17.1], [18.9, 20.1], [21.9, 23.1]]
	while bx < 23.9:
		var in_door: = false
		for g in door_gaps:
			if bx > g[0] - 0.02 and bx < g[1] + 0.02:
				in_door = true
		if not in_door:
			w.cylinder(0.025, H, o + Vector3(bx, H * 0.5, bz), bars)
		bx += 0.16
	w.box(Vector3(11.8, 0.08, 0.08), o + Vector3(18.0, 2.2, bz), bars, false)
	w.box(Vector3(11.8, 0.08, 0.08), o + Vector3(18.0, 0.15, bz), bars, false)
	_bar_collider(w, o, 12.0, 12.9, bz)
	_bar_collider(w, o, 14.1, 24.0, bz)
	for k in 4:
		var cx: = 13.5 + k * 3.0
		w.box(Vector3(2.4, 0.45, 0.7), o + Vector3(cx, 0.225, 9.55), conc)
		w.box(Vector3(0.6, 0.06, 0.32), o + Vector3(cx - 0.7, 0.48, 9.55), Tex.color_mat(Color(0.35, 0.33, 0.3)), false)
		w.box(Vector3(0.4, 0.4, 0.45), o + Vector3(cx + 1.0, 0.2, 7.2), Tex.color_mat(Color(0.85, 0.85, 0.87), 0.2, 0.6), true)
		SF._plate(w, o + Vector3(cx, 2.6, bz - 0.12), Vector3(0, 0, -1), "HÜCRE %d" % (k + 1), 1.1, 14)
	# oyuncunun hücre kapısı (hareketli)
	var door: = StaticBody3D.new()
	door.name = "HucreKapisi"
	door.collision_layer = 1
	var dcs: = CollisionShape3D.new()
	var dsh: = BoxShape3D.new()
	dsh.size = Vector3(1.2, H, 0.12)
	dcs.shape = dsh
	door.add_child(dcs)
	var k2: = 0.0
	while k2 < 1.15:
		var mi: = MeshInstance3D.new()
		var cm: = CylinderMesh.new()
		cm.top_radius = 0.025
		cm.bottom_radius = 0.025
		cm.height = H
		cm.radial_segments = 6
		mi.mesh = cm
		mi.material_override = bars
		mi.position = Vector3(-0.55 + k2, 0, 0)
		door.add_child(mi)
		k2 += 0.16
	var lock: = MeshInstance3D.new()
	var lbm: = BoxMesh.new()
	lbm.size = Vector3(0.18, 0.25, 0.12)
	lock.mesh = lbm
	lock.material_override = steel
	lock.position = Vector3(0.45, -0.4, 0)
	door.add_child(lock)
	door.position = o + Vector3(13.5, H * 0.5, bz)
	door.set_meta("closed_pos", door.position)
	w.geo_root.add_child(door)
	w.set_meta("cell_door", door)
	# diğer hücre kapıları (kapalı, sabit)
	for gx in [16.5, 19.5, 22.5]:
		var kk: = -0.55
		while kk < 0.6:
			w.cylinder(0.025, H, o + Vector3(gx + kk, H * 0.5, bz), bars)
			kk += 0.16
		w.box(Vector3(0.18, 0.25, 0.12), o + Vector3(gx + 0.45, H * 0.5 - 0.4, bz), steel, false)
	# nöbetçi masası, kamera ekranları
	SF._desk(w, o + Vector3(13.8, 0, 2.6), 0.0, white_lam, grey_body, 601, 2, 1.6, 0.7)
	SF._chair(w, o + Vector3(13.8, 0, 1.9), 0.0, fabric)
	for k in 4:
		SF._screen(w, o + Vector3(14.9 + k * 0.9, 2.3, 1.12), Vector3(0, 0, 1), 0.8, 0.5, Color(0.25, 0.32, 0.3), "HÜCRE %d" % (k + 1), 9)
	w.label("NEZARETHANE", o + Vector3(18.0, 3.0, 1.12), 30, Color(0.1, 0.2, 0.5), 0.0, 2)
	# doğu koridoru (z −4…1): kamera kayıt masası, K-9 köşesi
	SF._desk(w, o + Vector3(15.5, 0, 0.35), 0.0, white_lam, grey_body, 611, 3, 2.0, 0.7)
	SF._chair(w, o + Vector3(15.5, 0, -0.3), 0.0, fabric)
	for k in 3:
		SF._screen(w, o + Vector3(14.6 + k * 0.9, 2.1, 0.88), Vector3(0, 0, -1), 0.8, 0.5, Color(0.2, 0.3, 0.45), "KAMERA %d" % (k + 1), 9)
	SF._title(w, o + Vector3(15.5, 2.85, 0.88), Vector3(0, 0, -1), "KAMERA KAYIT", Color(0.1, 0.2, 0.5), 18)
	w.cylinder(0.5, 0.15, o + Vector3(22.3, 0.08, -1.0), Tex.color_mat(Color(0.5, 0.25, 0.15), 0.9))
	_dog(w, o + Vector3(22.3, 0.15, -1.0))
	w.box(Vector3(0.3, 0.1, 0.2), o + Vector3(23.1, 0.05, -1.4), steel, false)
	SF._title(w, o + Vector3(22.3, 2.85, 0.88), Vector3(0, 0, -1), "K-9 BİRİMİ · \"KARABAŞ\"", Color(0.1, 0.2, 0.5), 16)
	# sorgu odası
	w.box(Vector3(1.4, 0.05, 0.8), o + Vector3(14.5, 0.75, -6.8), Tex.color_mat(Color(0.6, 0.6, 0.62), 0.4, 0.5), false)
	w.box(Vector3(1.3, 0.72, 0.7), o + Vector3(14.5, 0.36, -6.8), grey_body, true)
	SF._chair(w, o + Vector3(14.5, 0, -7.6), 0.0, fabric)
	SF._chair(w, o + Vector3(14.5, 0, -6.0), PI, fabric)
	w.cylinder(0.01, 0.6, o + Vector3(14.5, H - 0.3, -6.8), dark)
	w.cylinder(0.2, 0.12, o + Vector3(14.5, H - 0.65, -6.8), Tex.emissive_mat(Color(1.0, 0.92, 0.75), 1.2), false, 0.08)
	SF._title(w, o + Vector3(14.5, 2.85, -9.82), Vector3(0, 0, 1), "SORGU ODASI", Color(0.1, 0.2, 0.5), 18)
	# aynalı cam (x=17, z −8.5…−5.5)
	w.box(Vector3(0.04, 2.2, 3.0), o + Vector3(17.0, 1.1, -7.0), Tex.color_mat(Color(0.45, 0.48, 0.52, 0.95), 0.05, 0.9), false)
	InteriorBuilder._collider(w, Vector3(0.1, 2.2, 3.0), o + Vector3(17.0, 1.1, -7.0))
	# gözlem odası
	w.box(Vector3(0.6, 0.75, 2.4), o + Vector3(17.5, 0.38, -7.0), wood, true)
	SF._monitor(w, o + Vector3(17.5, 0.76, -6.4), PI * 0.5, Color(0.35, 0.55, 0.45))
	SF._title(w, o + Vector3(18.5, 2.85, -9.82), Vector3(0, 0, 1), "GÖZLEM", Color(0.1, 0.2, 0.5), 18)
	# delil odası
	for k in 4:
		w.box(Vector3(0.5, 1.9, 0.5), o + Vector3(23.5, 0.95, -9.2 + k * 0.6), Tex.color_mat(Color(0.55, 0.58, 0.62), 0.35, 0.6), true)
	SF._shelf(w, o + Vector3(22.0, 0, -9.6), 0.0, 2.6, grey_body, true)
	for k in 6:
		w.box(Vector3(0.3, 0.25, 0.22), o + Vector3(20.8 + k * 0.4, 0.9, -5.0), Tex.color_mat(Color(0.75, 0.68, 0.45, 0.9), 0.5), false)
	w.box(Vector3(2.6, 0.75, 0.6), o + Vector3(22.0, 0.38, -5.0), grey_body, true)
	SF._title(w, o + Vector3(22.0, 2.85, -9.82), Vector3(0, 0, 1), "DELİL ODASI", Color(0.1, 0.2, 0.5), 18)

static func _bar_collider(w: WorldBuilder, o: Vector3, xa: float, xb: float, z: float) -> void:
	InteriorBuilder._collider(w, Vector3(xb - xa, H, 0.1), o + Vector3((xa + xb) * 0.5, H * 0.5, z))

static func _dog(w: WorldBuilder, p: Vector3) -> void:
	var fur: = Tex.color_mat(Color(0.12, 0.1, 0.08), 0.9)
	var tan: = Tex.color_mat(Color(0.55, 0.38, 0.2), 0.9)
	w.box(Vector3(0.28, 0.22, 0.62), p + Vector3(0, 0.2, 0), fur, false, 0.4)
	w.sphere(0.13, p + Vector3(0.12, 0.32, 0.3), fur)
	w.box(Vector3(0.09, 0.08, 0.14), p + Vector3(0.17, 0.28, 0.42), tan, false, 0.4)
	for e in [-0.06, 0.06]:
		w.box(Vector3(0.04, 0.09, 0.03), p + Vector3(0.12 + e, 0.45, 0.28), fur, false, 0.4)
	w.box(Vector3(0.05, 0.05, 0.25), p + Vector3(-0.12, 0.28, -0.38), fur, false, 0.4)


# ---------------------------------------------------------------- kapı tabelaları (bütün odalar)
static func _signs(w: WorldBuilder, o: Vector3) -> void:
	var P: = func(c: Vector3, n: Vector3, t: String, wd: float = 1.7) -> void: SF._plate(w, o + c, n, t, wd, 15)
	# arka ofis kapıları (banko tarafı, z = −4 duvarının güney yüzü)
	P.call(Vector3(-9.0, 2.6, -3.87), Vector3(0, 0, 1), "ARŞİV", 1.3)
	P.call(Vector3(-3.0, 2.6, -3.87), Vector3(0, 0, 1), "KOMİSER YARDIMCISI", 2.0)
	P.call(Vector3(3.0, 2.6, -3.87), Vector3(0, 0, 1), "İFADE ODASI", 1.6)
	P.call(Vector3(9.1, 2.6, -3.87), Vector3(0, 0, 1), "KOMİSER ODASI", 1.8)
	# lobi → doğu
	P.call(Vector3(11.87, 2.6, 3.6), Vector3(-1, 0, 0), "NEZARETHANE", 1.7)
	P.call(Vector3(11.87, 2.6, -2.6), Vector3(-1, 0, 0), "SORGU · DELİL · K-9", 2.0)
	# doğu koridoru oda kapıları (z = −4 duvarı, koridor yüzü)
	P.call(Vector3(14.7, 2.6, -3.87), Vector3(0, 0, 1), "SORGU ODASI", 1.6)
	P.call(Vector3(18.6, 2.6, -3.87), Vector3(0, 0, 1), "GÖZLEM", 1.2)
	P.call(Vector3(22.2, 2.6, -3.87), Vector3(0, 0, 1), "DELİL ODASI", 1.5)
	# bekleme salonu kapıları
	P.call(Vector3(-20.5, 2.6, -2.87), Vector3(0, 0, 1), "KANTİN", 1.3)
	P.call(Vector3(-14.9, 2.6, -2.87), Vector3(0, 0, 1), "TOPLUM DESTEKLİ POLİSLİK", 2.6)
	# emanet ve güvenlik
	P.call(Vector3(1.88, 2.62, 8.5), Vector3(-1, 0, 0), "EMANET", 1.3)
	P.call(Vector3(4.0, 2.62, 6.88), Vector3(0, 0, -1), "EMANET · PERSONEL", 1.9)
