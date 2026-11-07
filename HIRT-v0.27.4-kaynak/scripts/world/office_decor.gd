extends RefCounted
## v0.23.2: Hırt Çay Ocağı'nın arka sol köşesinde bize ait ofis.
## Duvarda Atatürk portresi ve Türk bayrağı, dedenin masası ve bilgisayar,
## karşıda iki misafir sandalyesi, küçük sehpa ve ikramlar.

const X0: = -44.7      # iç batı duvarı yüzü
const X1: = -35.5      # ofisin doğu bölmesi
const Z0: = 19.2       # ofisin ön (güney) bölmesi
const Z1: = 23.2       # iç arka duvar yüzü
const H: = 4.6
const DOOR_A: = -37.5
const DOOR_B: = -36.2
const SEAT: = Vector3(-43.4, 0.0, 21.2)        # bizim koltuk (yüzü +x'e)
const GUEST_A: = Vector3(-40.3, 0.0, 20.35)    # misafir sandalyeleri (yüzü -x'e)
const GUEST_B: = Vector3(-40.3, 0.0, 22.05)

static func build(w) -> void:
	var wall: = Tex.color_mat(Color(0.86, 0.8, 0.68), 0.85)
	var wood: = Tex.color_mat(Color(0.34, 0.2, 0.1), 0.55)
	var dark: = Tex.color_mat(Color(0.2, 0.12, 0.07), 0.5)
	var leather: = Tex.color_mat(Color(0.32, 0.12, 0.08), 0.45)
	var brass: = Tex.color_mat(Color(0.85, 0.65, 0.28), 0.25, 0.9)
	var gold: = Tex.color_mat(Color(0.78, 0.6, 0.25), 0.3, 0.85)
	# bölmeler: ön duvar (kapı doğu ucunda) ve doğu duvarı
	for seg in [[X0, DOOR_A], [DOOR_B, X1 + 0.06]]:
		var sw: float = seg[1] - seg[0]
		w.box(Vector3(sw, H, 0.14), Vector3((seg[0] + seg[1]) * 0.5, H * 0.5, Z0), wall)
	w.box(Vector3(DOOR_B - DOOR_A, H - 2.25, 0.14), Vector3((DOOR_A + DOOR_B) * 0.5, (H + 2.25) * 0.5, Z0), wall)
	w.box(Vector3(0.14, H, Z1 - Z0 + 0.3), Vector3(X1, H * 0.5, (Z0 + Z1) * 0.5 + 0.15), wall)
	# kapı kasası ve tabela
	for x in [DOOR_A, DOOR_B]:
		w.box(Vector3(0.08, 2.25, 0.2), Vector3(x, 1.125, Z0), dark, false)
	w.box(Vector3(DOOR_B - DOOR_A + 0.16, 0.1, 0.2), Vector3((DOOR_A + DOOR_B) * 0.5, 2.27, Z0), dark, false)
	w.box(Vector3(1.0, 0.28, 0.04), Vector3((DOOR_A + DOOR_B) * 0.5, 2.6, Z0 - 0.09), brass, false)
	w.label("OFİS", Vector3((DOOR_A + DOOR_B) * 0.5, 2.6, Z0 - 0.12), 26, Color(0.18, 0.1, 0.04), PI, 0)
	# zemin: halı ve ahşap lambri
	w.box(Vector3(X1 - X0 - 0.1, 0.02, Z1 - Z0 - 0.1), Vector3((X0 + X1) * 0.5, 0.065, (Z0 + Z1) * 0.5), Tex.color_mat(Color(0.45, 0.08, 0.07), 0.95), false)
	w.box(Vector3(5.0, 0.021, 2.6), Vector3(-41.6, 0.077, 21.2), Tex.color_mat(Color(0.62, 0.42, 0.18), 0.95), false)
	w.box(Vector3(X1 - X0, 1.0, 0.03), Vector3((X0 + X1) * 0.5, 0.5, Z1 - 0.02), wood, false)
	w.box(Vector3(0.03, 1.0, Z1 - Z0), Vector3(X0 + 0.02, 0.5, (Z0 + Z1) * 0.5), wood, false)

	# dedenin masası ve koltuk
	w.box(Vector3(0.85, 0.06, 1.7), Vector3(-42.55, 0.76, SEAT.z), wood, false)
	w.box(Vector3(0.8, 0.7, 0.08), Vector3(-42.55, 0.38, SEAT.z - 0.78), dark)
	w.box(Vector3(0.8, 0.7, 0.08), Vector3(-42.55, 0.38, SEAT.z + 0.78), dark)
	w.box(Vector3(0.06, 0.6, 1.5), Vector3(-42.15, 0.43, SEAT.z), dark, false)
	w.box(Vector3(0.55, 0.1, 0.55), SEAT + Vector3(-0.05, 0.46, 0), leather, false)
	w.box(Vector3(0.1, 0.75, 0.55), SEAT + Vector3(-0.32, 0.88, 0), leather, false)
	w.cylinder(0.05, 0.4, SEAT + Vector3(-0.05, 0.2, 0), Tex.color_mat(Color(0.1, 0.1, 0.1), 0.4), false)
	# bilgisayar
	w.box(Vector3(0.06, 0.42, 0.68), Vector3(-42.3, 1.05, SEAT.z), Tex.color_mat(Color(0.05, 0.05, 0.06), 0.3), false)
	w.box(Vector3(0.01, 0.36, 0.62), Vector3(-42.335, 1.05, SEAT.z), Tex.emissive_mat(Color(0.25, 0.5, 0.85), 0.9), false)
	w.box(Vector3(0.12, 0.2, 0.08), Vector3(-42.3, 0.86, SEAT.z), Tex.color_mat(Color(0.05, 0.05, 0.06), 0.3), false)
	w.box(Vector3(0.16, 0.02, 0.48), Vector3(-42.75, 0.8, SEAT.z), Tex.color_mat(Color(0.1, 0.1, 0.11), 0.5), false)
	w.box(Vector3(0.1, 0.02, 0.07), Vector3(-42.72, 0.8, SEAT.z + 0.38), Tex.color_mat(Color(0.1, 0.1, 0.11), 0.5), false)
	# masa üstü: dedenin fotoğrafı, masa bayrağı, çay, isimlik
	w.box(Vector3(0.03, 0.26, 0.2), Vector3(-42.3, 0.92, SEAT.z - 0.62), gold, false)
	w.box(Vector3(0.01, 0.2, 0.15), Vector3(-42.32, 0.92, SEAT.z - 0.62), Tex.color_mat(Color(0.55, 0.45, 0.32), 0.9), false)
	w.label("DEDEM", Vector3(-42.33, 0.76 + 0.06, SEAT.z - 0.62), 10, Color(0.95, 0.85, 0.55), - PI * 0.5, 2)
	w.cylinder(0.008, 0.38, Vector3(-42.3, 0.98, SEAT.z + 0.62), brass, false)
	_flag_quad(w, Vector3(-42.3, 1.08, SEAT.z + 0.71), Vector2(0.18, 0.12), - PI * 0.5)
	w.cylinder(0.035, 0.09, Vector3(-42.7, 0.835, SEAT.z - 0.45), Tex.color_mat(Color(0.7, 0.22, 0.08, 0.85), 0.1), false)
	w.box(Vector3(0.05, 0.08, 0.36), Vector3(-42.18, 0.83, SEAT.z), brass, false)
	w.label("HIRT", Vector3(-42.15, 0.83, SEAT.z), 14, Color(0.15, 0.08, 0.02), PI * 0.5, 0)

	# misafir sandalyeleri, küçük sehpa ve ikramlar
	for g in [GUEST_A, GUEST_B]:
		w.box(Vector3(0.5, 0.08, 0.5), g + Vector3(0.0, 0.46, 0), leather, false)
		w.box(Vector3(0.08, 0.6, 0.5), g + Vector3(0.24, 0.8, 0), leather, false)
		for dx in [-0.2, 0.2]:
			for dz in [-0.2, 0.2]:
				w.box(Vector3(0.04, 0.42, 0.04), g + Vector3(dx, 0.21, dz), dark, false)
	var tc: = Vector3(-40.35, 0, SEAT.z)
	w.cylinder(0.32, 0.04, tc + Vector3(0, 0.52, 0), wood, false)
	w.cylinder(0.04, 0.5, tc + Vector3(0, 0.25, 0), dark, true)
	w.cylinder(0.2, 0.012, tc + Vector3(0, 0.548, 0), Tex.color_mat(Color(0.82, 0.62, 0.3), 0.25, 0.9), false)
	for k in 2:
		w.cylinder(0.03, 0.08, tc + Vector3(-0.08, 0.59, -0.08 + k * 0.16), Tex.color_mat(Color(0.7, 0.22, 0.08, 0.85), 0.1), false)
	for k in 5:
		w.box(Vector3(0.035, 0.035, 0.035), tc + Vector3(0.07 + (k % 2) * 0.05, 0.575, -0.06 + k * 0.03), Tex.color_mat(Color(0.95, 0.55, 0.65) if k % 2 == 0 else Color(0.97, 0.95, 0.9), 0.7), false)
	w.cylinder(0.08, 0.025, tc + Vector3(0.12, 0.57, 0.12), Tex.color_mat(Color(0.75, 0.48, 0.2), 0.8), false)

	# arka duvar: Türk bayrağı; batı duvarı (koltuğun arkası): Atatürk portresi
	w.box(Vector3(1.66, 1.16, 0.03), Vector3(-40.6, 2.4, Z1 - 0.03), dark, false)
	_flag_quad(w, Vector3(-40.6, 2.4, Z1 - 0.05), Vector2(1.5, 1.0), PI)
	w.box(Vector3(0.04, 1.4, 1.08), Vector3(X0 + 0.04, 2.3, SEAT.z), gold, false)
	var por: = MeshInstance3D.new()
	var qm: = QuadMesh.new()
	qm.size = Vector2(0.94, 1.267)
	por.mesh = qm
	var pm: = StandardMaterial3D.new()
	# v0.23.2: kullanıcının verdiği Atatürk fotoğrafı (Wikimedia Commons, kamu malı); yoksa çizim
	var photo: Texture2D = load("res://assets/ofis/ataturk.jpg") if ResourceLoader.exists("res://assets/ofis/ataturk.jpg") else null
	pm.albedo_texture = photo if photo != null else ImageTexture.create_from_image(_portrait_image())
	pm.roughness = 0.8
	por.material_override = pm
	por.position = Vector3(X0 + 0.065, 2.3, SEAT.z)
	por.rotation.y = PI * 0.5
	por.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.geo_root.add_child(por)
	w.box(Vector3(0.03, 0.12, 0.8), Vector3(X0 + 0.06, 1.5, SEAT.z), brass, false)
	w.label("Mustafa Kemal ATATÜRK", Vector3(X0 + 0.085, 1.5, SEAT.z), 14, Color(0.12, 0.08, 0.02), PI * 0.5, 0)
	# dolap, kasa, saksı
	w.box(Vector3(0.45, 2.0, 1.1), Vector3(-36.1, 1.0, 22.5), wood)
	for k in 3:
		w.box(Vector3(0.02, 0.05, 1.0), Vector3(-36.34, 0.6 + k * 0.6, 22.5), dark, false)
	w.box(Vector3(0.55, 0.6, 0.5), Vector3(-44.2, 0.3, 22.7), Tex.color_mat(Color(0.18, 0.2, 0.2), 0.35, 0.7))
	w.cylinder(0.04, 0.03, Vector3(-43.92, 0.38, 22.7), brass, false)
	w.cylinder(0.2, 0.4, Vector3(-44.2, 0.2, 19.6), Tex.color_mat(Color(0.5, 0.3, 0.18), 0.8), false)
	w.sphere(0.35, Vector3(-44.2, 0.75, 19.6), Tex.color_mat(Color(0.18, 0.4, 0.2), 0.9))
	# ışık
	w.box(Vector3(0.5, 0.05, 0.5), Vector3(-41.6, H - 0.05, SEAT.z), Tex.emissive_mat(Color(1.0, 0.92, 0.75), 1.2), false)
	InteriorBuilder.omni(w, Vector3(-41.6, H - 0.6, SEAT.z), 7.0, 1.1, Color(1.0, 0.9, 0.72))
	w.points["ofis_pc"] = SEAT
	w.points["ofis_misafir"] = GUEST_A
	w.points["ofis_kapi"] = Vector3((DOOR_A + DOOR_B) * 0.5, 0, Z0 - 1.0)

static func _flag_quad(w, pos: Vector3, size: Vector2, yaw: float) -> void:
	var mi: = MeshInstance3D.new()
	var qm: = QuadMesh.new()
	qm.size = size
	mi.mesh = qm
	var m: = StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(_flag_image())
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.position = pos
	mi.rotation.y = yaw
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.geo_root.add_child(mi)

static var _flag_cache: Image
## Türk bayrağı (Türk Bayrağı Kanunu oranları: G = en; boy 1.5G; hilal dış çapı 0.5G, merkezi
## gönderden 0.5G; iç çap 0.4G, merkezler arası 1/16 G; yıldız çevrel çapı 0.25G)
static func _flag_image() -> Image:
	if _flag_cache != null:
		return _flag_cache
	var G: = 240
	var W: = int(G * 1.5)
	var img: = Image.create(W, G, false, Image.FORMAT_RGB8)
	var red: = Color8(227, 10, 23)
	var white: = Color(1, 1, 1)
	var oc: = Vector2(0.5 * G, 0.5 * G)
	var ro: = 0.25 * G
	var ic: = Vector2(0.5625 * G, 0.5 * G)
	var ri: = 0.2 * G
	var sc: = Vector2(0.8333 * G, 0.5 * G)
	var sr: = 0.125 * G
	var star: = PackedVector2Array()
	for k in 10:
		var a: = PI + k * TAU / 10.0
		var r: = sr if k % 2 == 0 else sr * 0.382
		star.append(sc + Vector2(cos(a), sin(a)) * r)
	for y in G:
		for x in W:
			var p: = Vector2(x + 0.5, y + 0.5)
			var c: = red
			if (p.distance_to(oc) <= ro and p.distance_to(ic) > ri) or Geometry2D.is_point_in_polygon(p, star):
				c = white
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	_flag_cache = img
	return img

## Sepya tonlu, gravür havasında stilize resmi portre (fotoğraf değil, çizim)
static func _portrait_image() -> Image:
	var Wd: = 240
	var Ht: = 315
	var img: = Image.create(Wd, Ht, false, Image.FORMAT_RGB8)
	var bg_top: = Color(0.86, 0.79, 0.64)
	var bg_bot: = Color(0.66, 0.57, 0.42)
	var suit: = Color(0.16, 0.13, 0.1)
	var shirt: = Color(0.93, 0.9, 0.82)
	var skin: = Color(0.86, 0.74, 0.6)
	var hair: = Color(0.78, 0.7, 0.55)
	var ink: = Color(0.22, 0.16, 0.11)
	var fc: = Vector2(120, 128)
	for y in Ht:
		for x in Wd:
			var p: = Vector2(x, y)
			var t: = float(y) / Ht
			var c: Color = bg_top.lerp(bg_bot, t)
			# vinyet
			var dv: float = (p - Vector2(120, 150)).length() / 190.0
			c = c.darkened(clampf(dv - 0.55, 0.0, 0.4))
			# omuzlar ve ceket
			var shoulder_y: float = 222.0 + pow(absf(x - 120.0) / 120.0, 2.0) * 40.0
			if y > shoulder_y:
				c = suit.lightened(0.06 * sin(x * 0.08))
				# yaka ve gömlek V'si
				var vdx: float = absf(x - 120.0)
				if vdx < (y - 212.0) * 0.38 and y < 300:
					c = shirt
					if vdx < 7.0 + (y - 228.0) * 0.06 and y > 228:
						c = Color(0.12, 0.1, 0.09)
				elif vdx < (y - 205.0) * 0.55 and vdx > (y - 212.0) * 0.38:
					c = suit.darkened(0.35)
			# boyun
			if y > 175 and y < 232 and absf(x - 120.0) < 24.0 - (y - 175.0) * 0.05:
				c = skin.darkened(0.12)
			# yüz (oval, çene biraz sivri)
			var q: = p - fc
			var ry: float = 64.0
			var rx: float = 47.0 - maxf(0.0, q.y) * 0.16
			if (q.x * q.x) / (rx * rx) + (q.y * q.y) / (ry * ry) <= 1.0:
				var sh: float = clampf((q.x + 10.0) / 90.0, -0.3, 0.6)
				c = skin.darkened(maxf(0.0, sh) * 0.25)
				# kaşlar (keskin, hafif yukarı kalkık)
				for sgn in [-1.0, 1.0]:
					var ex: float = 120.0 + sgn * 21.0
					var by: float = 110.0 - absf(x - ex) * 0.12 + (sgn * (x - ex)) * 0.1
					if absf(x - ex) < 15.0 and absf(y - by) < 2.2:
						c = ink
					# gözler (açık mavi)
					var ey: float = 121.0
					var e: = Vector2((x - ex) / 9.0, (y - ey) / 4.0)
					if e.length() < 1.0:
						c = Color(0.95, 0.93, 0.88)
						if Vector2(x - ex, y - ey).length() < 3.6:
							c = Color(0.35, 0.5, 0.62)
						if Vector2(x - ex, y - ey).length() < 1.6:
							c = ink
				# burun gölgesi
				if absf(x - 124.0) < 1.6 and y > 124 and y < 148:
					c = c.darkened(0.22)
				if y > 147 and y < 150 and absf(x - 120.0) < 8.0:
					c = c.darkened(0.25)
				# ağız
				if absf(y - 163.0 - pow((x - 120.0) / 14.0, 2.0) * 1.2) < 1.3 and absf(x - 120.0) < 14.0:
					c = c.darkened(0.4)
			# saç: geriye taranmış, açık renk
			var hq: = p - Vector2(120, 112)
			if (hq.x * hq.x) / (52.0 * 52.0) + (hq.y * hq.y) / (66.0 * 66.0) <= 1.0 and y < 88.0 + absf(x - 120.0) * 0.35 and y < 104:
				c = hair.darkened(0.08 * sin(x * 0.5 + y * 0.15) + 0.04)
			# sepya + gravür çizgisi
			var lum: float = c.get_luminance()
			var sep: = Color(lum * 1.07, lum * 0.93, lum * 0.74)
			var hatch: float = 0.035 * sin((x + y) * 0.9)
			img.set_pixel(x, y, sep.darkened(hatch + 0.02))
	img.generate_mipmaps()
	return img
