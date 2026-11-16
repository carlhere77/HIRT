extends RefCounted
class_name BerberDecor
## v0.60.1: Berber Rıza'nın dükkânı baştan — eski düzen 10x8 m'lik kalıba göre kurulmuştu,
## 11x10 m'lik dükkâna oturmuyordu (eşyalar bir köşede, Rıza koltuğun içinde, dama zeminde titreme).
## Yeni düzen dükkânın gerçek ölçülerinden kurulur:
##  doğu duvarı: üç aynalı tıraş istasyonu (lambalı ayna, mermer tezgâh, hidrolik koltuk)
##  arka duvar: iki yıkama lavabosu, havlu rafı, ürün rafı, fiyat panosu, TV
##  batı duvarı: bekleme koltuğu, sehpa, dergiler, saç modeli tabloları, saksı
##  ön: kasa tezgâhı, portmanto. Zemin siyah-beyaz dama, duvarlarda beyaz fayans lambri.

static var _mats: Dictionary = {}

static func _m(key: String) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material
	match key:
		"checker":
			var img: = Image.create(2, 2, false, Image.FORMAT_RGB8)
			img.set_pixel(0, 0, Color(0.93, 0.93, 0.91))
			img.set_pixel(1, 1, Color(0.93, 0.93, 0.91))
			img.set_pixel(1, 0, Color(0.08, 0.08, 0.09))
			img.set_pixel(0, 1, Color(0.08, 0.08, 0.09))
			var sm: = StandardMaterial3D.new()
			sm.albedo_texture = ImageTexture.create_from_image(img)
			sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			sm.uv1_triplanar = true
			sm.uv1_world_triplanar = true
			sm.uv1_scale = Vector3(1, 1, 1)
			sm.roughness = 0.25
			m = sm
		"tile_wall":
			var tm: = Tex.pbr("tiles", Vector3(0.6, 0.6, 0.6), null, 0.3).duplicate() as StandardMaterial3D
			tm.albedo_color = Color(1.0, 1.0, 1.0)
			m = tm
		"paint": m = Tex.color_mat(Color(0.86, 0.84, 0.8), 0.9)
		"accent": m = Tex.color_mat(Color(0.13, 0.27, 0.24), 0.8)
		"marble": m = Tex.color_mat(Color(0.93, 0.92, 0.9), 0.15)
		"marble_dk": m = Tex.color_mat(Color(0.18, 0.18, 0.2), 0.2, 0.1)
		"wood": m = Tex.color_mat(Color(0.42, 0.27, 0.15), 0.5)
		"wood_lt": m = Tex.color_mat(Color(0.62, 0.45, 0.28), 0.5)
		"mirror": m = Tex.color_mat(Color(0.8, 0.88, 0.94), 0.02, 1.0)
		"chrome": m = Tex.color_mat(Color(0.82, 0.83, 0.86), 0.15, 0.95)
		"leather": m = Tex.color_mat(Color(0.5, 0.06, 0.06), 0.35)
		"leather_bk": m = Tex.color_mat(Color(0.12, 0.11, 0.11), 0.4)
		"white": m = Tex.color_mat(Color(0.96, 0.96, 0.95), 0.35)
		"black": m = Tex.color_mat(Color(0.06, 0.06, 0.07), 0.4)
		"bulb": m = Tex.emissive_mat(Color(1.0, 0.95, 0.82), 2.2)
		"screen": m = Tex.emissive_mat(Color(0.25, 0.45, 0.6), 0.8)
		"towel_w": m = Tex.color_mat(Color(0.97, 0.97, 0.98), 0.95)
		"towel_r": m = Tex.color_mat(Color(0.75, 0.12, 0.12), 0.95)
		"plant": m = Tex.color_mat(Color(0.18, 0.45, 0.2), 0.9)
		"pot": m = Tex.color_mat(Color(0.65, 0.35, 0.2), 0.8)
		"hair": m = Tex.color_mat(Color(0.07, 0.05, 0.04), 0.9)
		"shade": m = Tex.color_mat(Color(0.1, 0.1, 0.1), 0.5, 0.6)
		_: m = Tex.color_mat(Color(1, 0, 1))
	_mats[key] = m
	return m

## dükkân: x0..x1, zf (cam ön) .. zb (arka). Döner: Rıza'nın durduğu yer
static func build(w, x0: float, x1: float, zf: float, zb: float) -> Vector3:
	var t: = 0.3
	var ix0: = x0 + t
	var ix1: = x1 - t
	var iz0: = zf + t
	var iz1: = zb - t
	var cx: = (ix0 + ix1) * 0.5
	var cz: = (iz0 + iz1) * 0.5
	var fy: = 0.065
	# zemin: siyah-beyaz dama (taban karonun 1 cm üstünde)
	w.box(Vector3(ix1 - ix0, 0.01, zb - zf - 0.32), Vector3(cx, 0.06, (zf + 0.02 + iz1) * 0.5), _m("checker"), false)
	# duvarlar: alt 1.3 m beyaz fayans, üstü boya; tıraş duvarı koyu yeşil
	for wl in [[true, iz1, -1.0, ix0, ix1], [false, ix0, 1.0, iz0, iz1], [false, ix1, -1.0, iz0, iz1]]:
		var ax: bool = wl[0]
		var face: float = wl[1]
		var inn: float = wl[2]
		var a: float = wl[3]
		var b: float = wl[4]
		var ln: = b - a
		var mid: = (a + b) * 0.5
		var upper: Material = _m("accent") if (not ax and face == ix1) else _m("paint")
		w.box(Vector3(ln, 1.3, 0.012) if ax else Vector3(0.012, 1.3, ln), Vector3(mid, 0.7, face + inn * 0.006) if ax else Vector3(face + inn * 0.006, 0.7, mid), _m("tile_wall"), false)
		w.box(Vector3(ln, 2.6, 0.012) if ax else Vector3(0.012, 2.6, ln), Vector3(mid, 2.65, face + inn * 0.006) if ax else Vector3(face + inn * 0.006, 2.65, mid), upper, false)
		w.box(Vector3(ln, 0.06, 0.03) if ax else Vector3(0.03, 0.06, ln), Vector3(mid, 1.36, face + inn * 0.015) if ax else Vector3(face + inn * 0.015, 1.36, mid), _m("wood"), false)
		w.box(Vector3(ln, 0.1, 0.02) if ax else Vector3(0.02, 0.1, ln), Vector3(mid, fy + 0.05, face + inn * 0.016) if ax else Vector3(face + inn * 0.016, fy + 0.05, mid), _m("black"), false)
	# ---- doğu duvarı: üç tıraş istasyonu
	var st_z: = [iz0 + 2.3, iz0 + 4.7, iz0 + 7.1]
	for k in st_z.size():
		var z: float = st_z[k]
		# lambalı ayna
		w.box(Vector3(0.05, 1.45, 1.9), Vector3(ix1 - 0.03, 1.85, z), _m("wood"), false)
		w.box(Vector3(0.02, 1.3, 1.75), Vector3(ix1 - 0.065, 1.85, z), _m("mirror"), false)
		for b in 5:
			w.sphere(0.045, Vector3(ix1 - 0.09, 2.62, z - 0.8 + b * 0.4), _m("bulb"))
		# mermer tezgâh ve dolap
		w.box(Vector3(0.5, 0.8, 1.9), Vector3(ix1 - 0.26, fy + 0.4, z), _m("wood"), true)
		w.box(Vector3(0.56, 0.05, 2.0), Vector3(ix1 - 0.28, fy + 0.83, z), _m("marble"), false)
		for d in 2:
			w.box(Vector3(0.01, 0.3, 0.8), Vector3(ix1 - 0.515, fy + 0.5, z - 0.45 + d * 0.9), _m("wood_lt"), false)
		# aletler: kolonya, sprey, makas, tarak, tıraş makinesi, fırça
		var cols: = [Color(0.95, 0.85, 0.3), Color(0.3, 0.6, 0.9), Color(0.85, 0.3, 0.25), Color(0.2, 0.55, 0.3)]
		for q in 4:
			w.cylinder(0.035, 0.2 + (q % 2) * 0.05, Vector3(ix1 - 0.15, fy + 0.95 + (q % 2) * 0.025, z - 0.75 + q * 0.12), Tex.color_mat(cols[q], 0.2), false)
		w.box(Vector3(0.16, 0.015, 0.05), Vector3(ix1 - 0.38, fy + 0.86, z + 0.2), _m("chrome"), false, 0.4)
		w.box(Vector3(0.2, 0.01, 0.035), Vector3(ix1 - 0.36, fy + 0.86, z + 0.45), _m("black"), false, -0.3)
		w.box(Vector3(0.07, 0.05, 0.17), Vector3(ix1 - 0.32, fy + 0.88, z + 0.7), _m("black"), false)
		w.cylinder(0.04, 0.12, Vector3(ix1 - 0.2, fy + 0.92, z + 0.75), _m("white"), false)
		# hidrolik koltuk (aynaya, doğuya dönük)
		_chair(w, Vector3(ix1 - 1.7, fy, z))
		# önlük askısı
		w.box(Vector3(0.02, 0.6, 0.4), Vector3(ix1 - 0.06, 1.35, z + 1.05), _m("towel_w"), false)
		# yerde kesilmiş saç
		var r: = RandomNumberGenerator.new()
		r.seed = 9100 + k
		for hc in 14:
			w.box(Vector3(0.05, 0.003, 0.02), Vector3(ix1 - 1.7 + r.randf_range(-0.7, 0.5), fy + 0.004, z + r.randf_range(-0.6, 0.6)), _m("hair"), false, r.randf() * PI)
		# sarkıt lamba
		w.cylinder(0.008, 1.0, Vector3(ix1 - 1.4, 3.5, z), _m("black"), false)
		w.cylinder(0.2, 0.18, Vector3(ix1 - 1.4, 2.95, z), _m("shade"), false)
		w.sphere(0.07, Vector3(ix1 - 1.4, 2.86, z), _m("bulb"))
	# ---- arka duvar: yıkama lavaboları, havlu rafı, ürün rafı, fiyat panosu, TV
	for k2 in 2:
		var lx: = ix1 - 1.4 - k2 * 1.5
		w.box(Vector3(0.9, 0.85, 0.55), Vector3(lx, fy + 0.42, iz1 - 0.3), _m("black"), true)
		w.box(Vector3(0.6, 0.18, 0.45), Vector3(lx, fy + 0.95, iz1 - 0.3), _m("white"), false)
		w.box(Vector3(0.44, 0.04, 0.3), Vector3(lx, fy + 1.02, iz1 - 0.32), _m("marble_dk"), false)
		w.cylinder(0.015, 0.25, Vector3(lx, fy + 1.15, iz1 - 0.08), _m("chrome"), false)
		# yatar yıkama koltuğu (lavaboya sırtı dönük)
		w.box(Vector3(0.6, 0.12, 0.6), Vector3(lx, fy + 0.5, iz1 - 1.0), _m("leather_bk"), false)
		w.box(Vector3(0.6, 0.6, 0.12), Vector3(lx, fy + 0.82, iz1 - 0.68), _m("leather_bk"), false, 0.0)
		w.box(Vector3(0.5, 0.42, 0.5), Vector3(lx, fy + 0.22, iz1 - 1.0), _m("chrome"), false)
	var shx: = ix1 - 4.7
	w.box(Vector3(1.4, 0.04, 0.35), Vector3(shx, 1.45, iz1 - 0.18), _m("wood"), false)
	w.box(Vector3(1.4, 0.04, 0.35), Vector3(shx, 1.95, iz1 - 0.18), _m("wood"), false)
	for q2 in 6:
		w.box(Vector3(0.2, 0.12, 0.3), Vector3(shx - 0.55 + q2 * 0.22, 1.53, iz1 - 0.18), _m("towel_w") if q2 % 2 == 0 else _m("towel_r"), false)
	for q3 in 7:
		w.cylinder(0.04, 0.18, Vector3(shx - 0.6 + q3 * 0.2, 2.06, iz1 - 0.18), Tex.color_mat(Color.from_hsv(q3 * 0.13, 0.5, 0.8), 0.25), false)
	w.box(Vector3(1.7, 1.0, 0.04), Vector3(ix0 + 1.6, 2.3, iz1 - 0.03), _m("black"), false)
	w.box(Vector3(1.8, 1.1, 0.03), Vector3(ix0 + 1.6, 2.3, iz1 - 0.015), _m("wood"), false)
	w.label("FİYAT LİSTESİ\nSaç ........ 150 ₺\nSakal ....... 80 ₺\nSaç+Sakal .. 200 ₺\nÇocuk ...... 100 ₺\nYıkama ...... 40 ₺", Vector3(ix0 + 1.6, 2.3, iz1 - 0.06), 16, Color(1, 0.92, 0.6), PI, 0)
	w.box(Vector3(1.3, 0.75, 0.06), Vector3(ix0 + 3.9, 2.55, iz1 - 0.04), _m("black"), false)
	w.box(Vector3(1.2, 0.66, 0.01), Vector3(ix0 + 3.9, 2.55, iz1 - 0.075), _m("screen"), false)
	w.cylinder(0.17, 0.03, Vector3(cx + 0.2, 3.0, iz1 - 0.02), _m("white"), false)
	# ---- batı duvarı: bekleme köşesi
	var sz0: = iz0 + 2.2
	w.box(Vector3(0.7, 0.42, 3.4), Vector3(ix0 + 0.4, fy + 0.21, sz0 + 1.7), _m("leather_bk"), true)
	w.box(Vector3(0.2, 0.55, 3.4), Vector3(ix0 + 0.12, fy + 0.65, sz0 + 1.7), _m("leather_bk"), false)
	for e in [0.0, 3.4]:
		w.box(Vector3(0.7, 0.62, 0.15), Vector3(ix0 + 0.4, fy + 0.31, sz0 + e), _m("leather_bk"), false)
	w.box(Vector3(0.6, 0.04, 1.0), Vector3(ix0 + 1.35, fy + 0.42, sz0 + 1.7), _m("wood_lt"), false)
	for lg in [[-0.25, -0.45], [0.25, -0.45], [-0.25, 0.45], [0.25, 0.45]]:
		w.box(Vector3(0.04, 0.4, 0.04), Vector3(ix0 + 1.35 + float(lg[0]), fy + 0.2, sz0 + 1.7 + float(lg[1])), _m("black"), false)
	for q4 in 3:
		w.box(Vector3(0.22, 0.012, 0.3), Vector3(ix0 + 1.3 + q4 * 0.05, fy + 0.45 + q4 * 0.012, sz0 + 1.5 + q4 * 0.12), Tex.color_mat([Color(0.9, 0.2, 0.2), Color(0.2, 0.4, 0.9), Color(0.95, 0.85, 0.2)][q4], 0.8), false, q4 * 0.3)
	# saç modeli tabloları
	for q5 in 3:
		var pz: = sz0 + 0.6 + q5 * 1.1
		w.box(Vector3(0.03, 0.62, 0.48), Vector3(ix0 + 0.03, 1.95, pz), _m("wood"), false)
		w.box(Vector3(0.02, 0.54, 0.4), Vector3(ix0 + 0.05, 1.95, pz), Tex.color_mat(Color(0.88, 0.85, 0.78), 0.9), false)
		w.sphere(0.1, Vector3(ix0 + 0.07, 2.0, pz), Tex.color_mat(Color(0.2, 0.15, 0.12), 0.8))
		w.box(Vector3(0.01, 0.12, 0.2), Vector3(ix0 + 0.065, 1.83, pz), Tex.color_mat(Color(0.25, 0.25, 0.3), 0.8), false)
	# saksılar
	for pp in [Vector3(ix0 + 0.35, 0, iz1 - 0.4), Vector3(ix0 + 0.35, 0, iz0 + 1.3)]:
		w.cylinder(0.2, 0.42, pp + Vector3(0, fy + 0.21, 0), _m("pot"), false)
		w.sphere(0.38, pp + Vector3(0, fy + 0.8, 0), _m("plant"))
		w.sphere(0.28, pp + Vector3(0.1, fy + 1.1, 0.05), _m("plant"))
	# ---- ön: kasa tezgâhı ve portmanto
	var kp: = Vector3(ix0 + 1.3, 0, iz0 + 0.7)
	w.box(Vector3(1.6, 1.0, 0.5), kp + Vector3(0, fy + 0.5, 0), _m("wood"), true)
	w.box(Vector3(1.7, 0.04, 0.6), kp + Vector3(0, fy + 1.02, 0), _m("marble_dk"), false)
	w.box(Vector3(0.35, 0.18, 0.3), kp + Vector3(0.4, fy + 1.13, 0), _m("black"), false)
	w.box(Vector3(0.3, 0.12, 0.02), kp + Vector3(0.4, fy + 1.27, -0.1), _m("screen"), false)
	w.cylinder(0.025, 1.75, Vector3(ix0 + 2.6, fy + 0.88, iz0 + 0.4), _m("wood"), false)
	for hk in 4:
		var ang: = hk * PI * 0.5
		w.box(Vector3(0.18, 0.02, 0.02), Vector3(ix0 + 2.6 + cos(ang) * 0.08, fy + 1.7, iz0 + 0.4 + sin(ang) * 0.08), _m("wood"), false, -ang)
	# Rıza: birinci koltuğun arkasında, aynaya dönük
	return Vector3(ix1 - 2.55, 0, st_z[0])

static func _chair(w, p: Vector3) -> void:
	# taban, piston, oturak, sırt, kafalık, kolçaklar, ayaklık — oturan aynaya (+x) bakar
	w.cylinder(0.3, 0.04, p + Vector3(0, 0.02, 0), _m("chrome"), true)
	w.cylinder(0.07, 0.36, p + Vector3(0, 0.22, 0), _m("chrome"), false)
	w.box(Vector3(0.6, 0.13, 0.58), p + Vector3(0, 0.46, 0), _m("leather"), false)
	w.box(Vector3(0.12, 0.72, 0.56), p + Vector3(-0.3, 0.86, 0), _m("leather"), false)
	w.box(Vector3(0.09, 0.2, 0.3), p + Vector3(-0.34, 1.33, 0), _m("leather"), false)
	w.box(Vector3(0.05, 0.03, 0.25), p + Vector3(-0.34, 1.21, 0), _m("chrome"), false)
	for sz in [-0.33, 0.33]:
		w.box(Vector3(0.5, 0.06, 0.08), p + Vector3(0.0, 0.7, sz), _m("leather"), false)
		w.box(Vector3(0.05, 0.2, 0.05), p + Vector3(0.18, 0.6, sz), _m("chrome"), false)
	w.box(Vector3(0.1, 0.04, 0.42), p + Vector3(0.45, 0.17, 0), _m("chrome"), false)
	w.box(Vector3(0.3, 0.03, 0.04), p + Vector3(0.32, 0.2, 0), _m("chrome"), false)
