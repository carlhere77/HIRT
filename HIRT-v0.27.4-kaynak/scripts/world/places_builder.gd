class_name PlacesBuilder
extends RefCounted







const HOSP_O: = Vector3(300, 0, 160)
const HIRT_O: = Vector3(300, 0, 230)


## v0.58.0: hastane dışı baştan — büyük cam blok ve ambulans kalktı. Yerine iki katlı, krem-mint renkli,
## kiremit çatılı küçük ve sevimli bir "şifa evi": önde yuvarlak cam girişli kule (konik çatı, tepesinde
## kalpli kırmızı haç), kemerli pencereler, çiçekli pencere saksıları, çizgili kapı tentesi, ön bahçede
## çiçek tarhları, küçük süs havuzu ve banklar; yanda küçük "ACİL" kapısı. Kapı, güvenli bölge ve nokta adları aynı.
static func build_hospital_exterior(w: WorldBuilder) -> void :
	var zf: = WorldBuilder.MAIN_HALF + WorldBuilder.WALK
	var x0: = -97.5
	var x1: = -76.5
	var depth: = 20.0
	var cx: = -87.0
	var wdt: = x1 - x0
	var bx0: = -95.0                 # gövde x −95…−79, önü zf+1.6 (önünde bahçe şeridi)
	var bx1: = -79.0
	var bz0: = zf + 1.6
	var bz1: = zf + depth - 1.0
	var bzc: = (bz0 + bz1) * 0.5
	var fh: = 3.6                    # kat yüksekliği
	var top: = fh * 2.0 + 0.4
	var cream: = Tex.color_mat(Color(1.0, 0.92, 0.78), 0.75)
	var mint: = Tex.color_mat(Color(0.52, 0.8, 0.72), 0.65)
	var mint_d: = Tex.color_mat(Color(0.3, 0.6, 0.53), 0.6)
	var white: = Tex.color_mat(Color(0.98, 0.98, 0.97), 0.45)
	var tile: = Tex.color_mat(Color(0.83, 0.38, 0.25), 0.8)
	var tile_d: = Tex.color_mat(Color(0.66, 0.27, 0.17), 0.85)
	var glass: = Tex.color_mat(Color(0.55, 0.75, 0.82, 0.55), 0.04, 0.4)
	var glass_w: = Tex.emissive_mat(Color(1.0, 0.93, 0.78), 0.45)
	var wood: = Tex.color_mat(Color(0.56, 0.38, 0.24), 0.6)
	var red_e: = Tex.emissive_mat(Color(0.95, 0.12, 0.15), 1.5)
	var soil: = Tex.color_mat(Color(0.3, 0.21, 0.14), 0.95)
	var leaf: = Tex.color_mat(Color(0.28, 0.5, 0.22), 0.9)
	var leaf2: = Tex.color_mat(Color(0.36, 0.58, 0.26), 0.9)
	var flowers: = [Color(0.95, 0.3, 0.4), Color(1.0, 0.82, 0.2), Color(0.95, 0.55, 0.75), Color(0.98, 0.98, 0.95), Color(0.6, 0.4, 0.9)]
	# --- gövde ve kaide/kat şeritleri
	w.box(Vector3(bx1 - bx0, top, bz1 - bz0), Vector3(cx, top * 0.5, bzc), cream)
	w.box(Vector3(bx1 - bx0 + 0.12, 0.7, bz1 - bz0 + 0.12), Vector3(cx, 0.35, bzc), mint_d, false)
	w.box(Vector3(bx1 - bx0 + 0.16, 0.28, bz1 - bz0 + 0.16), Vector3(cx, fh + 0.1, bzc), mint, false)
	w.box(Vector3(bx1 - bx0 + 0.3, 0.3, bz1 - bz0 + 0.3), Vector3(cx, top - 0.05, bzc), white, false)
	w.building_rects.append(Rect2(x0, zf, wdt, depth))
	var occ: = OccluderInstance3D.new()
	var bo: = BoxOccluder3D.new()
	bo.size = Vector3(bx1 - bx0 - 0.3, top - 0.3, bz1 - bz0 - 0.3)
	occ.occluder = bo
	occ.position = w.fp(Vector3(cx, top * 0.5, bzc))
	w.geo_root.add_child(occ)
	# köşelerde beyaz pilastrlar
	for px in [bx0 + 0.15, bx1 - 0.15]:
		w.box(Vector3(0.5, top, 0.5), Vector3(px, top * 0.5, bz0 - 0.05), white, false)
	# --- kiremit beşik çatı (mahyası x boyunca) ve iki küçük çatı penceresi
	var roof: = PrismMesh.new()
	roof.size = Vector3(bz1 - bz0 + 1.4, 2.6, bx1 - bx0 + 1.0)
	_hmesh(w, roof, Basis(Vector3.UP, PI * 0.5), Vector3(cx, top + 1.3, bzc), tile)
	w.box(Vector3(bx1 - bx0 + 1.1, 0.16, 0.2), Vector3(cx, top + 2.62, bzc), tile_d, false)
	for dx in [-4.6, 4.6]:
		var dz: = bz0 + 1.6
		w.box(Vector3(1.6, 1.3, 1.4), Vector3(cx + dx, top + 0.85, dz), cream, false)
		w.box(Vector3(1.0, 0.8, 0.04), Vector3(cx + dx, top + 0.85, dz - 0.71), glass_w, false)
		var dr: = PrismMesh.new()
		dr.size = Vector3(1.9, 0.75, 1.6)
		_hmesh(w, dr, Basis.IDENTITY, Vector3(cx + dx, top + 1.86, dz), tile)
	# baca
	w.box(Vector3(0.7, 1.6, 0.7), Vector3(bx0 + 2.5, top + 2.0, bzc + 3.0), Tex.color_mat(Color(0.7, 0.42, 0.33), 0.8), false)
	# --- kemerli pencereler (iki kat) + çiçekli saksılar
	var arch: = CylinderMesh.new()
	arch.top_radius = 0.6
	arch.bottom_radius = 0.6
	arch.height = 0.06
	arch.radial_segments = 16
	var arch_f: = CylinderMesh.new()
	arch_f.top_radius = 0.72
	arch_f.bottom_radius = 0.72
	arch_f.height = 0.05
	arch_f.radial_segments = 16
	var rx: = Basis(Vector3.RIGHT, PI * 0.5)
	var wx: Array = [bx0 + 1.6, bx0 + 3.8, bx1 - 3.8, bx1 - 1.6]
	for fl in 2:
		var y0: = 0.9 + fl * fh
		for k in wx.size():
			var x: float = wx[k]
			w.box(Vector3(1.44, 1.6, 0.05), Vector3(x, y0 + 0.8, bz0 - 0.03), white, false)
			_hmesh(w, arch_f, rx, Vector3(x, y0 + 1.6, bz0 - 0.03), white)
			w.box(Vector3(1.2, 1.5, 0.04), Vector3(x, y0 + 0.78, bz0 - 0.06), glass_w if (k + fl) % 2 == 0 else glass, false)
			_hmesh(w, arch, rx, Vector3(x, y0 + 1.53, bz0 - 0.065), glass_w if (k + fl) % 2 == 0 else glass)
			w.box(Vector3(0.05, 1.5, 0.05), Vector3(x, y0 + 0.78, bz0 - 0.1), white, false)
			w.box(Vector3(1.2, 0.05, 0.05), Vector3(x, y0 + 0.95, bz0 - 0.1), white, false)
			# mint panjur kanatları
			for sx in [-0.95, 0.95]:
				w.box(Vector3(0.45, 1.7, 0.06), Vector3(x + sx, y0 + 0.85, bz0 - 0.06), mint, false)
			# saksı + çiçek
			w.box(Vector3(1.4, 0.28, 0.36), Vector3(x, y0 - 0.06, bz0 - 0.2), Tex.color_mat(Color(0.72, 0.4, 0.26), 0.8), false)
			for j in 5:
				w.sphere(0.13, Vector3(x - 0.52 + j * 0.26, y0 + 0.14, bz0 - 0.22), Tex.color_mat(flowers[(j + k + fl) % flowers.size()], 0.8))
	# --- giriş kulesi: yuvarlak, altı cam, konik kiremit çatı, tepesinde kalpli haç
	var tr_: = 2.6
	var tz: = bz0 + 0.2
	w.cylinder(tr_, top + 1.0, Vector3(cx, (top + 1.0) * 0.5 + 3.1, tz), cream, false)
	w.cylinder(tr_ + 0.06, 0.3, Vector3(cx, fh + 0.1 + 0.0, tz), mint, false)
	w.cylinder(tr_ + 0.1, 0.3, Vector3(cx, top + 3.95, tz), white, false)
	# alt kat: cam silindir (lobi) ve içindeki sıcak ışık
	w.cylinder(tr_, 3.1, Vector3(cx, 1.55, tz), glass, false)
	w.cylinder(tr_ - 0.15, 3.0, Vector3(cx, 1.5, tz), glass_w, false)
	_hosp_collider(w, Vector3(tr_ * 1.6, 3.1, tr_ * 1.6), Vector3(cx, 1.55, tz))
	for k in 10:
		var a: = PI + (k - 4.5) * 0.3
		w.box(Vector3(0.08, 3.1, 0.08), Vector3(cx + sin(a) * (tr_ + 0.03), 1.55, tz + cos(a) * (tr_ + 0.03)), white, false)
	w.cylinder(tr_ + 0.12, 0.25, Vector3(cx, 3.2, tz), white, false)
	# kulenin üst kat yuvarlak pencereleri
	for k in 3:
		var a: = PI + (k - 1) * 0.62
		var wp: = Vector3(cx + sin(a) * (tr_ + 0.02), fh + 1.9, tz + cos(a) * (tr_ + 0.02))
		_hmesh(w, arch_f, Basis(Vector3.UP, a) * rx, wp, white)
		_hmesh(w, arch, Basis(Vector3.UP, a) * rx, wp + Vector3(sin(a), 0, cos(a)) * 0.03, glass_w)
	var cone: = CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = tr_ + 0.5
	cone.height = 2.8
	cone.radial_segments = 20
	var ty: = top + 4.1
	_hmesh(w, cone, Basis.IDENTITY, Vector3(cx, ty + 1.4, tz), tile)
	# tepede beyaz disk üstünde kırmızı haç + kalp
	var sy: = ty + 3.3
	var disc: = CylinderMesh.new()
	disc.top_radius = 0.95
	disc.bottom_radius = 0.95
	disc.height = 0.12
	disc.radial_segments = 24
	_hmesh(w, disc, rx, Vector3(cx, sy, tz - 0.2), Tex.emissive_mat(Color(1, 1, 1), 0.6))
	w.box(Vector3(0.36, 1.2, 0.08), Vector3(cx, sy, tz - 0.29), red_e, false)
	w.box(Vector3(1.2, 0.36, 0.08), Vector3(cx, sy, tz - 0.29), red_e, false)
	w.cylinder(0.05, 0.9, Vector3(cx, sy - 0.95, tz - 0.1), white, false)
	# --- kapı: çift kanat cam, çizgili tente, basamak
	var dz: = tz - tr_ - 0.02
	w.box(Vector3(2.0, 2.5, 0.12), Vector3(cx, 1.25, dz + 0.1), white, false)
	for sx in [-0.48, 0.48]:
		w.box(Vector3(0.88, 2.3, 0.04), Vector3(cx + sx, 1.2, dz), Tex.color_mat(Color(0.7, 0.86, 0.9, 0.45), 0.05, 0.3), false)
		w.box(Vector3(0.04, 0.5, 0.06), Vector3(cx + sx * 0.25, 1.1, dz - 0.04), wood, false)
	for k in 7:
		var m: Material = Tex.color_mat(Color(0.92, 0.25, 0.28), 0.7) if k % 2 == 0 else white
		w.box(Vector3(0.42, 0.06, 1.5), Vector3(cx - 1.26 + k * 0.42, 2.95, dz - 0.7), m, false)
	w.box(Vector3(3.0, 0.22, 0.06), Vector3(cx, 2.86, dz - 1.45), Tex.color_mat(Color(0.92, 0.25, 0.28), 0.7), false)
	w.box(Vector3(3.2, 0.12, 1.4), Vector3(cx, 0.06, dz - 0.6), Tex.color_mat(Color(0.86, 0.84, 0.8), 0.7), false)
	w.box(Vector3(2.0, 0.015, 0.9), Vector3(cx, 0.125, dz - 0.5), Tex.color_mat(Color(0.3, 0.55, 0.5), 0.95), false)
	# tabela: kulenin iki yanında
	w.box(Vector3(5.2, 0.85, 0.12), Vector3(cx - 5.2, fh - 0.15, bz0 - 0.08), mint_d, false)
	w.label("ŞİFA HASTANESİ", Vector3(cx - 5.2, fh - 0.15, bz0 - 0.16), 54, Color(1, 1, 1), PI, 4)
	w.box(Vector3(5.2, 0.85, 0.12), Vector3(cx + 5.2, fh - 0.15, bz0 - 0.08), mint_d, false)
	w.label("MAHALLE SAĞLIK EVİ", Vector3(cx + 5.2, fh - 0.15, bz0 - 0.16), 40, Color(1, 1, 1), PI, 4)
	# --- ön bahçe şeridi: çiçek tarhları, çit, küçük havuz
	for side in [-1.0, 1.0]:
		var gx0: float = cx + side * (tr_ + 0.6)
		var gx1: float = bx1 - 0.3 if side > 0 else bx0 + 0.3
		var gc: = (gx0 + gx1) * 0.5
		var gw: = absf(gx1 - gx0)
		w.box(Vector3(gw, 0.25, 1.3), Vector3(gc, 0.125, zf + 0.85), Tex.color_mat(Color(0.95, 0.94, 0.9), 0.6), false)
		w.box(Vector3(gw - 0.2, 0.06, 1.1), Vector3(gc, 0.27, zf + 0.85), soil, false)
		var n: = int(gw / 0.45)
		for j in n:
			var fx: = minf(gx0, gx1) + 0.25 + j * 0.45
			w.sphere(0.2, Vector3(fx, 0.42, zf + 1.05), leaf if j % 2 == 0 else leaf2)
			w.sphere(0.11, Vector3(fx + 0.1, 0.5, zf + 0.62), Tex.color_mat(flowers[j % flowers.size()], 0.8))
		# beyaz çit
		var m: = int(gw / 0.3)
		for j in m:
			w.box(Vector3(0.07, 0.55, 0.05), Vector3(minf(gx0, gx1) + 0.15 + j * 0.3, 0.37, zf + 0.18), white, false)
		w.box(Vector3(gw, 0.06, 0.05), Vector3(gc, 0.52, zf + 0.16), white, false)
	# kaldırımda iki yuvarlak ağaç, banklar ve küçük süs havuzu
	for px in [bx0 + 0.9, bx1 - 0.9]:
		w.cylinder(0.55, 0.5, Vector3(px, 0.25, zf - 1.1), Tex.color_mat(Color(0.72, 0.4, 0.26), 0.8), true)
		w.cylinder(0.07, 1.5, Vector3(px, 1.2, zf - 1.1), wood, false)
		w.sphere(0.85, Vector3(px, 2.3, zf - 1.1), leaf)
		w.sphere(0.5, Vector3(px + 0.4, 2.0, zf - 0.9), leaf2)
	for bxp in [cx - 3.8, cx + 3.8]:
		w.box(Vector3(1.7, 0.08, 0.45), Vector3(bxp, 0.46, zf - 1.7), wood, false)
		w.box(Vector3(1.7, 0.4, 0.06), Vector3(bxp, 0.72, zf - 1.48), wood, false)
		for sx in [-0.7, 0.7]:
			w.box(Vector3(0.07, 0.45, 0.45), Vector3(bxp + sx, 0.22, zf - 1.7), Tex.color_mat(Color(0.2, 0.35, 0.32), 0.5, 0.5), false)
	# --- yan acil kapısı (batı yüzü): küçük kırmızı tabelalı kapı, ambulans yok
	w.box(Vector3(0.12, 2.4, 1.6), Vector3(bx0 - 0.06, 1.2, bz0 + 3.0), white, false)
	w.box(Vector3(0.06, 2.2, 1.3), Vector3(bx0 - 0.12, 1.1, bz0 + 3.0), Tex.color_mat(Color(0.7, 0.86, 0.9, 0.5), 0.05, 0.3), false)
	w.box(Vector3(0.12, 0.6, 1.9), Vector3(bx0 - 0.1, 2.75, bz0 + 3.0), red_e, false)
	w.label("ACİL", Vector3(bx0 - 0.18, 2.75, bz0 + 3.0), 60, Color(1, 1, 1), -PI * 0.5, 0)
	w.label("ACİL ←", Vector3(bx0 + 0.6, 1.5, bz0 - 0.08), 26, Color(0.85, 0.1, 0.12), PI, 2)
	# ışıklar
	var l: = OmniLight3D.new()
	l.position = w.fp(Vector3(cx, 2.8, dz - 1.2))
	l.omni_range = 8.0
	l.light_energy = 0.9
	l.light_color = Color(1.0, 0.95, 0.85)
	w.geo_root.add_child(l)
	w.points["hastane"] = Vector3(cx, 0.3, 5.0)
	w.points["hosp_door_out"] = Vector3(cx, 0, dz - 0.9)
	w.points["hosp_parking"] = [Vector3(x0 + 3.0, 0.3, 5.6), PI * 0.5]
	w.shop_labels["Hastane"] = Vector3(cx, 0, zf)
	w.safe_zones.append([Vector3(cx, 0, zf), 7.5])

## Hastane cephesi için döndürülmüş tekil mesh (kemer, konik çatı, prizma çatı)
static func _hmesh(w: WorldBuilder, mesh: Mesh, basis: Basis, pos: Vector3, mat: Material) -> void:
	w._batch(mesh, Transform3D(Basis(Vector3.UP, w.fyaw(0.0)) * basis, w.fp(pos)), mat)

static func _hosp_collider(w: WorldBuilder, size: Vector3, c: Vector3) -> void:
	InteriorBuilder._collider(w, size, c)

## Kutu modelli ambulans (yaw 0: burun −z)
static func _ambulance(w: WorldBuilder, p: Vector3, yaw: float) -> void:
	var wht: = Tex.color_mat(Color(0.97, 0.97, 0.96), 0.35, 0.2)
	var red: = Tex.color_mat(Color(0.85, 0.08, 0.08), 0.4)
	var ylw: = Tex.color_mat(Color(0.95, 0.85, 0.1), 0.4)
	var glass: = Tex.color_mat(Color(0.1, 0.13, 0.17, 0.9), 0.05, 0.5)
	var dark: = Tex.color_mat(Color(0.05, 0.05, 0.06), 0.4)
	var b: = Basis(Vector3.UP, yaw)
	var P: = func(v: Vector3) -> Vector3: return p + b * v
	w.box(Vector3(2.05, 2.3, 3.6), P.call(Vector3(0, 1.55, 0.75)), wht, true, yaw)          # kasa
	w.box(Vector3(1.95, 1.2, 1.6), P.call(Vector3(0, 1.0, -1.85)), wht, true, yaw)          # kabin alt
	w.box(Vector3(1.9, 0.55, 1.0), P.call(Vector3(0, 1.85, -1.45)), wht, false, yaw)        # kabin üst
	w.box(Vector3(1.8, 0.6, 0.06), P.call(Vector3(0, 1.85, -1.96)), glass, false, yaw)      # ön cam
	w.box(Vector3(1.86, 0.45, 0.04), P.call(Vector3(0, 0.75, -2.66)), dark, false, yaw)     # ızgara
	w.box(Vector3(1.97, 0.06, 1.62), P.call(Vector3(0, 1.62, -1.85)), wht, false, yaw)
	w.box(Vector3(2.08, 0.28, 3.62), P.call(Vector3(0, 1.0, 0.75)), red, false, yaw)        # kırmızı şerit
	w.box(Vector3(2.08, 0.12, 3.62), P.call(Vector3(0, 1.22, 0.75)), ylw, false, yaw)
	w.box(Vector3(1.98, 0.28, 1.62), P.call(Vector3(0, 1.0, -1.85)), red, false, yaw)
	for s in [-1.0, 1.0]:
		w.box(Vector3(0.04, 0.5, 0.75), P.call(Vector3(s * 0.96, 1.85, -1.6)), glass, false, yaw)
		w.label("112", P.call(Vector3(s * 1.045, 1.85, 0.6)), 70, Color(0.85, 0.08, 0.08), yaw + s * PI * 0.5, 0)
		w.label("AMBULANS", P.call(Vector3(s * 1.045, 1.0, 0.75)), 34, Color(1, 1, 1), yaw + s * PI * 0.5, 0)
		w.box(Vector3(0.34, 0.12, 0.05), P.call(Vector3(s * 0.7, 0.85, -2.66)), Tex.emissive_mat(Color(1.0, 0.97, 0.88), 0.6), false, yaw)
		w.box(Vector3(0.3, 0.12, 0.3), P.call(Vector3(s * 0.62, 2.76, -0.95)), Tex.emissive_mat(Color(0.1, 0.3, 1.0), 2.0), false, yaw)
		for wz in [-1.8, 1.6]:
			w.box(Vector3(0.26, 0.74, 0.74), P.call(Vector3(s * 0.95, 0.37, wz)), dark, false, yaw)
			w.box(Vector3(0.05, 0.38, 0.38), P.call(Vector3(s * 1.08, 0.37, wz)), Tex.color_mat(Color(0.75, 0.75, 0.78), 0.2, 0.9), false, yaw)
	w.box(Vector3(1.6, 0.12, 0.3), P.call(Vector3(0, 2.76, -0.95)), dark, false, yaw)
	w.label("AMBULANS", P.call(Vector3(0, 1.35, -2.68)), 30, Color(0.85, 0.08, 0.08), yaw + PI, 0)
	w.label("112 ACİL", P.call(Vector3(0, 1.8, 2.57)), 40, Color(0.85, 0.08, 0.08), yaw, 0)


## v0.36.0: hastane içi yeniden — açık renk modern lobi (ahşap kaplamalı danışma, sıramatik, bekleme
## koltukları, eczane penceresi, yönlendirme çizgileri), hemşire istasyonu, perdeli 6 yataklı gözlem
## servisi (başucu panelleri, dolaplar, refakatçi koltukları) ve acil müdahale köşesi. Yatak sırası ve
## görev noktaları aynı kaldı.
static func build_hospital_interior(w: WorldBuilder) -> void :
	var o: = HOSP_O
	var H: = 3.1
	var floor_m: = Tex.pbr("tiles", Vector3(0.6, 0.6, 0.6), Tex.tiles(Color(0.9, 0.91, 0.92), Color(0.82, 0.84, 0.86)), 1.0)
	var upper: = Tex.color_mat(Color(0.97, 0.97, 0.98), 0.9)
	var lower: = Tex.color_mat(Color(0.36, 0.62, 0.66), 0.7)
	var white: = Tex.color_mat(Color(0.97, 0.97, 0.97), 0.5)
	var sheet: = Tex.color_mat(Color(0.95, 0.97, 0.99), 0.95)
	var metal: = Tex.color_mat(Color(0.74, 0.76, 0.78), 0.3, 0.8)
	var wood: = Tex.color_mat(Color(0.72, 0.55, 0.38), 0.55)
	var teal: = Tex.color_mat(Color(0.08, 0.5, 0.48), 0.45)
	var seat: = Tex.color_mat(Color(0.18, 0.42, 0.62), 0.5)
	var dark: = Tex.color_mat(Color(0.08, 0.09, 0.1), 0.3)
	var trim: = Tex.color_mat(Color(0.75, 0.77, 0.8), 0.4, 0.4)
	w.box(Vector3(24.4, 0.2, 16.4), o + Vector3(0, -0.1, 0), floor_m)
	w.box(Vector3(24.4, 0.6, 16.4), o + Vector3(0, H + 0.3, 0), upper, true)
	for seg in [[Vector3(-12, 0, -8), Vector3(12, 0, -8)], [Vector3(-12, 0, 8), Vector3(12, 0, 8)], [Vector3(-12, 0, -8), Vector3(-12, 0, 8)], [Vector3(12, 0, -8), Vector3(12, 0, 8)]]:
		InteriorBuilder.wall(w, o + seg[0], o + seg[1], H, upper, [], 0.3)
		var a: Vector3 = seg[0]
		var b: Vector3 = seg[1]
		var mid: = (a + b) * 0.5
		var inward: = - mid.normalized() * 0.16
		var along_x: = absf(b.x - a.x) > 0.1
		var sz: = Vector3(absf(b.x - a.x), 1.0, 0.02) if along_x else Vector3(0.02, 1.0, absf(b.z - a.z))
		w.box(sz, o + mid + Vector3(inward.x if not along_x else 0.0, 0.5, inward.z if along_x else 0.0), lower, false)
		var sz2: = Vector3(absf(b.x - a.x), 0.05, 0.03) if along_x else Vector3(0.03, 0.05, absf(b.z - a.z))
		w.box(sz2, o + mid + Vector3(inward.x if not along_x else 0.0, 1.02, inward.z if along_x else 0.0), trim, false)
	# servis / acil ayrımı ve kapı kasaları
	InteriorBuilder.wall(w, o + Vector3(-12, 0, 0), o + Vector3(12, 0, 0), H, upper, [[4.5, 6.5], [17.5, 19.5]])
	InteriorBuilder.door_frame(w, o + Vector3(-12, 0, 0), o + Vector3(12, 0, 0), 4.5, 6.5, 0.15, trim)
	InteriorBuilder.door_frame(w, o + Vector3(-12, 0, 0), o + Vector3(12, 0, 0), 17.5, 19.5, 0.15, trim)
	# v0.37.0: alt şerit kapı boşluklarından geçmesin (boşlukta asılı panel titriyordu) — yalnız duvar parçalarında, iki yüzde
	for seg2 in [[-12.0, -7.5], [-5.5, 5.5], [7.5, 12.0]]:
		for zs in [-0.09, 0.09]:
			w.box(Vector3(seg2[1] - seg2[0], 1.0, 0.02), o + Vector3((seg2[0] + seg2[1]) * 0.5, 0.5, zs), lower, false)
	w.box(Vector3(2.4, 0.42, 0.06), o + Vector3(-6.5, 2.6, 0.12), Tex.emissive_mat(Color(0.08, 0.5, 0.48), 1.1), false)
	w.label("GÖZLEM SERVİSİ", o + Vector3(-6.5, 2.6, 0.16), 26, Color(1, 1, 1), PI, 0)
	w.box(Vector3(2.4, 0.42, 0.06), o + Vector3(6.5, 2.6, 0.12), Tex.emissive_mat(Color(0.85, 0.08, 0.08), 1.2), false)
	w.label("ACİL SERVİS", o + Vector3(6.5, 2.6, 0.16), 26, Color(1, 1, 1), PI, 0)
	# giriş: kayar cam kapı
	w.box(Vector3(3.0, 2.6, 0.08), o + Vector3(0, 1.3, 7.84), dark, false)
	for sx in [-0.72, 0.72]:
		w.box(Vector3(0.7, 2.45, 0.03), o + Vector3(sx, 1.25, 7.78), Tex.color_mat(Color(0.55, 0.75, 0.8, 0.5), 0.05, 0.3), false)
	w.box(Vector3(2.4, 0.015, 1.4), o + Vector3(0, 0.008, 7.0), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.95), false)
	# yönlendirme çizgileri: yeşil → servis, kırmızı → acil
	w.box(Vector3(0.12, 0.004, 6.0), o + Vector3(-0.3, 0.003, 4.0), Tex.color_mat(Color(0.1, 0.55, 0.35), 0.6), false)
	w.box(Vector3(6.2, 0.004, 0.12), o + Vector3(-3.4, 0.003, 1.0), Tex.color_mat(Color(0.1, 0.55, 0.35), 0.6), false)
	w.box(Vector3(0.12, 0.004, 6.0), o + Vector3(0.3, 0.003, 4.0), Tex.color_mat(Color(0.85, 0.15, 0.12), 0.6), false)
	w.box(Vector3(6.2, 0.004, 0.12), o + Vector3(3.4, 0.003, 1.3), Tex.color_mat(Color(0.85, 0.15, 0.12), 0.6), false)
	# danışma — vezne: ahşap kaplama ön yüz, beyaz tezgâh, cam bölme, ekranlar
	w.box(Vector3(4.6, 1.05, 0.7), o + Vector3(-6.5, 0.525, 3.0), wood)
	w.box(Vector3(4.8, 0.06, 0.85), o + Vector3(-6.5, 1.08, 3.0), white, false)
	w.box(Vector3(4.6, 0.04, 0.04), o + Vector3(-6.5, 0.2, 3.37), teal, false)
	w.box(Vector3(4.4, 0.5, 0.02), o + Vector3(-6.5, 1.36, 3.18), Tex.color_mat(Color(0.8, 0.9, 0.95, 0.35), 0.05), false)
	for mx in [-7.6, -5.4]:
		w.box(Vector3(0.5, 0.32, 0.04), o + Vector3(mx, 1.32, 2.75), dark, false)
		w.box(Vector3(0.46, 0.28, 0.01), o + Vector3(mx, 1.32, 2.73), Tex.emissive_mat(Color(0.3, 0.55, 0.8), 0.6), false)
	w.box(Vector3(3.0, 0.45, 0.05), o + Vector3(-6.5, 2.55, 3.0), Tex.emissive_mat(Color(0.08, 0.5, 0.48), 1.0), false)
	w.label("DANIŞMA · VEZNE", o + Vector3(-6.5, 2.55, 3.04), 26, Color(1, 1, 1), 0.0, 0)
	w.label("DANIŞMA · VEZNE", o + Vector3(-6.5, 2.55, 2.96), 26, Color(1, 1, 1), PI, 0)
	# sıramatik
	w.box(Vector3(0.5, 1.4, 0.4), o + Vector3(-3.4, 0.7, 5.6), white)
	w.box(Vector3(0.36, 0.3, 0.02), o + Vector3(-3.4, 1.15, 5.81), Tex.emissive_mat(Color(0.2, 0.55, 0.9), 0.9), false)
	w.label("SIRA ALINIZ", o + Vector3(-3.4, 1.55, 5.82), 14, Color(0.06, 0.4, 0.38), 0.0, 0)
	# bekleme koltukları (oturma noktaları aynı)
	for row in 3:
		var z: = 3.4 + row * 1.5
		w.box(Vector3(2.7, 0.06, 0.08), o + Vector3(2.93, 0.4, z), metal, false)
		for leg in [1.7, 4.15]:
			w.box(Vector3(0.06, 0.4, 0.4), o + Vector3(leg, 0.2, z), metal, false)
		for k in 4:
			var p: = o + Vector3(2.0 + k * 0.62, 0, z)
			w.box(Vector3(0.5, 0.07, 0.46), p + Vector3(0, 0.46, 0), seat, false)
			w.box(Vector3(0.5, 0.48, 0.06), p + Vector3(0, 0.72, 0.22), seat, false)
			w.box(Vector3(0.04, 0.2, 0.36), p + Vector3(0.29, 0.6, 0.02), metal, false)
			w.seats.append([p, PI, "hastane"])
	# sıra ekranı ve TV
	w.box(Vector3(1.3, 0.45, 0.08), o + Vector3(3.0, 2.4, 0.2), dark, false)
	w.label("SIRA: 047", o + Vector3(3.0, 2.4, 0.26), 34, Color(1, 0.3, 0.2), PI, 0)
	w.box(Vector3(1.4, 0.8, 0.06), o + Vector3(9.0, 2.0, 0.2), dark, false)
	w.box(Vector3(1.32, 0.72, 0.01), o + Vector3(9.0, 2.0, 0.24), Tex.emissive_mat(Color(0.35, 0.6, 0.75), 0.8), false)
	w.label("Sağlıklı yaşam\nhaftası", o + Vector3(9.0, 2.0, 0.26), 18, Color(1, 1, 1), PI, 2)
	# eczane penceresi (doğu duvarı)
	w.box(Vector3(0.1, 1.8, 2.6), o + Vector3(11.8, 1.6, 3.4), dark, false)
	w.box(Vector3(0.03, 1.0, 2.3), o + Vector3(11.74, 1.6, 3.4), Tex.color_mat(Color(0.8, 0.92, 0.95, 0.35), 0.05), false)
	for r in 3:
		for k in 6:
			w.box(Vector3(0.05, 0.16, 0.22), o + Vector3(11.79, 1.25 + r * 0.32, 2.5 + k * 0.36), Tex.color_mat(Color.from_hsv(fmod(r * 0.27 + k * 0.13, 1.0), 0.5, 0.85)), false)
	w.box(Vector3(0.5, 0.06, 2.6), o + Vector3(11.55, 1.0, 3.4), white, false)
	w.box(Vector3(0.06, 0.4, 1.6), o + Vector3(11.8, 2.75, 3.4), Tex.emissive_mat(Color(0.08, 0.5, 0.48), 1.0), false)
	w.label("ECZANE", o + Vector3(11.75, 2.75, 3.4), 26, Color(1, 1, 1), - PI * 0.5, 0)
	# su sebili, bitkiler, tekerlekli sandalye, dezenfektan, afişler
	w.box(Vector3(0.35, 1.1, 0.35), o + Vector3(11.4, 0.55, 6.6), white)
	w.cylinder(0.14, 0.4, o + Vector3(11.4, 1.3, 6.6), Tex.color_mat(Color(0.6, 0.8, 1.0, 0.5), 0.05))
	for pp in [Vector3(-11.3, 0, 7.3), Vector3(-11.3, 0, 0.8), Vector3(8.2, 0, 7.3), Vector3(-1.6, 0, 0.75)]:
		InteriorBuilder._plant(w, o + pp, pp.x > 0.0)
	var wc: = o + Vector3(-2.4, 0, 7.2)
	w.box(Vector3(0.5, 0.06, 0.45), wc + Vector3(0, 0.5, 0), Tex.color_mat(Color(0.15, 0.15, 0.17), 0.6), false)
	w.box(Vector3(0.5, 0.45, 0.05), wc + Vector3(0, 0.75, 0.22), Tex.color_mat(Color(0.15, 0.15, 0.17), 0.6), false)
	for sx2 in [-0.28, 0.28]:
		w.box(Vector3(0.03, 0.56, 0.56), wc + Vector3(sx2, 0.3, 0.05), metal, false)
		w.box(Vector3(0.05, 0.44, 0.44), wc + Vector3(sx2, 0.3, 0.05), Tex.color_mat(Color(0.12, 0.12, 0.13), 0.7), false)
	for dp in [Vector3(-5.2, 1.3, 0.17), Vector3(7.8, 1.3, 0.17), Vector3(-1.7, 1.3, 7.83)]:
		w.box(Vector3(0.14, 0.24, 0.1), o + dp, white, false)
		w.box(Vector3(0.1, 0.06, 0.02), o + dp + Vector3(0, -0.05, 0.06 if dp.z < 1 else -0.06), Tex.color_mat(Color(0.2, 0.55, 0.85)), false)
	var inZ: = Vector3(0, 0, -1)
	InteriorBuilder._wall_sign(w, o + Vector3(-9.0, 1.7, 7.83), inZ, 0.7, 0.95, Tex.color_mat(Color(0.2, 0.55, 0.85)), "ELLERİNİZİ\nYIKAYIN", 15, Color(1, 1, 1), 0.0, 2)
	InteriorBuilder._wall_sign(w, o + Vector3(5.0, 1.7, 7.83), inZ, 0.8, 0.95, Tex.color_mat(Color(0.97, 0.97, 0.95)), "SİGARA\nİÇMEK\nYASAKTIR", 15, Color(0.8, 0.07, 0.08), 0.0, 0)
	InteriorBuilder._wall_sign(w, o + Vector3(-11.83, 1.7, 5.0), Vector3(1, 0, 0), 0.9, 0.7, Tex.color_mat(Color(0.97, 0.97, 0.95)), "Acil durumda\n112", 16, Color(0.08, 0.5, 0.48), 0.0, 0)
	InteriorBuilder._clock(w, o + Vector3(0.0, 2.65, 7.82), inZ)
	# hemşire istasyonu (servis ile acil arası)
	w.box(Vector3(2.6, 1.05, 0.6), o + Vector3(-1.0, 0.525, -1.4), teal)
	w.box(Vector3(2.8, 0.06, 0.75), o + Vector3(-1.0, 1.08, -1.4), white, false)
	w.box(Vector3(0.45, 0.3, 0.04), o + Vector3(-0.5, 1.3, -1.6), dark, false)
	w.box(Vector3(0.41, 0.26, 0.01), o + Vector3(-0.5, 1.3, -1.58), Tex.emissive_mat(Color(0.3, 0.75, 0.55), 0.6), false)
	w.box(Vector3(2.4, 0.38, 0.05), o + Vector3(-1.0, 2.6, -1.4), Tex.emissive_mat(Color(0.08, 0.5, 0.48), 1.0), false)
	w.label("HEMŞİRE İSTASYONU", o + Vector3(-1.0, 2.6, -1.36), 20, Color(1, 1, 1), 0.0, 0)
	# gözlem servisi: 6 yatak (YATAK 1–6 sırası korunur)
	var beds: Array = []
	var blankets: = [Color(0.45, 0.62, 0.78), Color(0.4, 0.68, 0.64)]
	for i in 6:
		var bx: = -10.0 + i * 3.8
		var bp: = o + Vector3(bx + 0.9, 0, -6.2)
		# başucu paneli (gaz çıkışları, okuma lambası)
		w.box(Vector3(1.6, 0.32, 0.06), bp + Vector3(0, 1.45, -1.72), Tex.color_mat(Color(0.88, 0.9, 0.92), 0.5), false)
		for gx in [-0.5, -0.3, 0.3]:
			w.box(Vector3(0.08, 0.08, 0.02), bp + Vector3(gx, 1.45, -1.68), Tex.color_mat([Color(0.2, 0.6, 0.3), Color(0.9, 0.9, 0.9), Color(0.2, 0.4, 0.85)][int(gx * 10 + 5) % 3]), false)
		w.box(Vector3(0.3, 0.05, 0.12), bp + Vector3(0.5, 1.63, -1.66), Tex.emissive_mat(Color(1, 0.97, 0.9), 1.2), false)
		# yatak: çerçeve, kenar korkulukları, şilte, battaniye, yastık, başlık
		w.box(Vector3(1.0, 0.5, 2.1), bp + Vector3(0, 0.45, 0), metal)
		w.box(Vector3(0.95, 0.14, 2.0), bp + Vector3(0, 0.77, 0), sheet, false)
		w.box(Vector3(0.97, 0.06, 1.3), bp + Vector3(0, 0.86, 0.35), Tex.color_mat(blankets[i % 2], 0.95), false)
		w.box(Vector3(0.6, 0.12, 0.35), bp + Vector3(0, 0.9, -0.78), white, false)
		w.box(Vector3(1.0, 0.8, 0.05), bp + Vector3(0, 0.9, -1.05), Tex.color_mat(Color(0.82, 0.84, 0.86), 0.4), false)
		for sx3 in [-0.52, 0.52]:
			w.box(Vector3(0.03, 0.18, 0.9), bp + Vector3(sx3, 0.98, -0.3), metal, false)
		# serum askısı, monitör
		w.cylinder(0.02, 1.9, bp + Vector3(0.75, 0.95, -0.7), metal)
		w.box(Vector3(0.12, 0.2, 0.05), bp + Vector3(0.75, 1.8, -0.7), Tex.color_mat(Color(0.85, 0.92, 1.0, 0.6), 0.05), false)
		w.box(Vector3(0.35, 0.28, 0.2), bp + Vector3(-0.75, 1.3, -0.9), dark, false)
		w.box(Vector3(0.28, 0.2, 0.01), bp + Vector3(-0.75, 1.3, -0.79), Tex.emissive_mat(Color(0.2, 0.9, 0.4), 0.8), false)
		# komodin + su şişesi, refakatçi koltuğu
		w.box(Vector3(0.45, 0.7, 0.45), bp + Vector3(-0.85, 0.35, -0.1), white)
		w.cylinder(0.035, 0.22, bp + Vector3(-0.8, 0.81, -0.1), Tex.color_mat(Color(0.6, 0.8, 0.95, 0.6), 0.05))
		if i % 2 == 0:
			w.sphere(0.07, bp + Vector3(-0.95, 0.82, -0.2), Tex.color_mat(Color(0.9, 0.3, 0.4), 0.7))
		w.box(Vector3(0.6, 0.12, 0.55), bp + Vector3(1.05, 0.42, 0.85), seat, false)
		w.box(Vector3(0.6, 0.55, 0.1), bp + Vector3(1.05, 0.7, 1.1), seat, false)
		# tavan rayı ve perde
		w.box(Vector3(0.04, 0.04, 2.6), o + Vector3(bx + 2.8, H - 0.12, -6.2), metal, false)
		if i < 5:
			w.box(Vector3(0.03, 2.1, 2.4), o + Vector3(bx + 2.8, 1.18, -6.2), Tex.color_mat(Color(0.55, 0.78, 0.82, 0.88), 0.9), false)
		beds.append([bp + Vector3(0, 0.7, 0.85), 0.0])
		w.label("YATAK %d" % (i + 1), bp + Vector3(0, 2.2, -1.07), 24, Color(0.08, 0.5, 0.48), 0.0, 3)
	# acil müdahale köşesi: sedye, ilaç dolabı, kırmızı acil arabası, defibrilatör, oksijen tüpü, ameliyat lambası
	w.box(Vector3(0.7, 0.8, 2.0), o + Vector3(8.0, 0.4, -2.0), metal)
	w.box(Vector3(0.7, 0.1, 1.9), o + Vector3(8.0, 0.85, -2.0), sheet, false)
	w.box(Vector3(1.6, 2.0, 0.45), o + Vector3(10.8, 1.0, -1.0), white)
	w.box(Vector3(1.5, 1.8, 0.02), o + Vector3(10.8, 1.0, -0.77), Tex.color_mat(Color(0.7, 0.85, 0.9, 0.4), 0.05), false)
	w.box(Vector3(0.6, 0.95, 0.45), o + Vector3(9.6, 0.475, -3.4), Tex.color_mat(Color(0.8, 0.1, 0.1), 0.4, 0.2))
	for dy in [0.3, 0.55, 0.8]:
		w.box(Vector3(0.62, 0.02, 0.47), o + Vector3(9.6, dy, -3.4), metal, false)
	w.box(Vector3(0.35, 0.22, 0.25), o + Vector3(9.6, 1.06, -3.4), Tex.color_mat(Color(0.95, 0.75, 0.1), 0.5), false)
	w.cylinder(0.11, 1.1, o + Vector3(6.6, 0.55, -3.6), Tex.color_mat(Color(0.15, 0.55, 0.3), 0.4, 0.3))
	w.cylinder(0.35, 0.08, o + Vector3(8.0, H - 0.25, -2.0), Tex.emissive_mat(Color(1, 1, 0.97), 1.6))
	w.label("ACİL MÜDAHALE", o + Vector3(8.0, 2.55, -7.82), 24, Color(0.85, 0.08, 0.08), 0.0, 3)
	# tavan panel ışıkları
	for x in [-9.0, -3.0, 3.0, 9.0]:
		for zz in [-4.0, 4.0]:
			w.box(Vector3(1.2, 0.04, 0.6), o + Vector3(x, H - 0.03, zz), Tex.emissive_mat(Color(1, 1, 0.98), 1.4), false)
			w.box(Vector3(1.26, 0.03, 0.66), o + Vector3(x, H - 0.01, zz), trim, false)
			InteriorBuilder.omni(w, o + Vector3(x, H - 0.4, zz), 6.5, 0.75, Color(0.97, 1.0, 1.0))
	w.points["hosp_beds"] = beds
	w.points["hosp_spawn"] = o + Vector3(0, 0.2, 6.3)
	w.points["hosp_exit"] = o + Vector3(0, 0, 7.3)
	w.points["hosp_desk"] = o + Vector3(-6.5, 0, 3.8)
	w.points["hosp_wake"] = o + Vector3(-8.2, 0.2, -4.6)
	w.points["hosp_nurse"] = o + Vector3(-6.5, 0, 2.3)
	w.points["hosp_doctor"] = o + Vector3(6.5, 0, -2.5)


static func build_hirtiye_exterior(w: WorldBuilder) -> void :


	w.begin_flip(Vector2(-17.0, 26.5))
	_hirtiye_exterior(w)
	w.end_flip()

static func _hirtiye_exterior(w: WorldBuilder) -> void :
	var zf: = WorldBuilder.MAIN_HALF + WorldBuilder.WALK + 3.0
	var x0: = -21.0
	var x1: = -13.0
	var cx: = (x0 + x1) * 0.5
	var depth: = 9.0
	var zc: = zf + depth * 0.5
	var plaster: = Tex.color_mat(Color(0.93, 0.8, 0.62), 0.9)
	var trim: = Tex.color_mat(Color(0.95, 0.94, 0.9), 0.6)
	var tile_roof: = Tex.color_mat(Color(0.62, 0.24, 0.14), 0.8)
	var green: = Tex.color_mat(Color(0.2, 0.4, 0.22), 0.8)
	var wood: = Tex.color_mat(Color(0.42, 0.26, 0.14), 0.6)
	var glass: = Tex.color_mat(Color(0.55, 0.7, 0.8, 0.7), 0.05, 0.3)
	var lace: = Tex.color_mat(Color(0.98, 0.98, 0.95, 0.85), 0.9)
	w.box(Vector3(x1 - x0, 6.2, depth), Vector3(cx, 3.1, zc), plaster)
	w.box(Vector3(x1 - x0 + 0.1, 0.25, depth + 0.1), Vector3(cx, 3.05, zc), trim, false)

	for sgn in [-1.0, 1.0]:
		var rb: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(x1 - x0 + 0.8, 0.2, depth * 0.58)
		rb.mesh = bm
		rb.material_override = tile_roof
		rb.position = w.fp(Vector3(cx, 7.05, zc + sgn * depth * 0.25))
		rb.rotation.x = sgn * 0.5 * (-1.0 if w._flip else 1.0)
		w.geo_root.add_child(rb)
	w.building_rects.append(w.frect(Rect2(x0, zf, x1 - x0, depth)))

	for fy in [1.6, 4.6]:
		for wx in [x0 + 1.6, x1 - 1.6]:
			if fy < 2.0 and absf(wx - cx) < 2.5 and wx > cx:
				pass
			w.box(Vector3(1.3, 1.3, 0.06), Vector3(wx, fy, zf - 0.03), glass, false)
			w.box(Vector3(1.2, 1.2, 0.02), Vector3(wx, fy, zf + 0.02), lace, false)
			w.box(Vector3(1.5, 0.08, 0.3), Vector3(wx, fy - 0.72, zf - 0.15), trim, false)
			for k in 3:
				w.sphere(0.13, Vector3(wx - 0.4 + k * 0.4, fy - 0.55, zf - 0.17), Tex.color_mat(Color.from_hsv(0.95 - k * 0.12, 0.75, 0.9), 0.8))

	# v0.30.0: dış kapı menteşeli, girerken içeri açılır (arkasında karanlık antre)
	w.box(Vector3(1.1, 2.2, 0.01), Vector3(cx, 1.1, zf - 0.005), Tex.color_mat(Color(0.07, 0.06, 0.05), 0.9), false)
	for sx in [-0.6, 0.6]:
		w.box(Vector3(0.1, 2.3, 0.12), Vector3(cx + sx, 1.15, zf - 0.06), trim, false)
	w.box(Vector3(1.3, 0.1, 0.12), Vector3(cx, 2.3, zf - 0.06), trim, false)
	var door_out: = door_leaf(w, w.fp(Vector3(cx + 0.55, 0, zf - 0.04)), w.fyaw(0.0), 1.1, 2.2, 0.08, wood, -1.0)
	w.set_meta("hirtiye_door_out", door_out)
	w.box(Vector3(1.8, 0.16, 0.8), Vector3(cx, 0.08, zf - 0.4), w.m_concrete)
	w.label("No: 7", Vector3(cx, 2.45, zf - 0.08), 26, Color(0.25, 0.2, 0.15), PI, 0)
	InteriorBuilder.omni(w, Vector3(cx, 2.6, zf - 0.5), 4.0, 0.6, Color(1, 0.85, 0.6))

	w.box(Vector3(3.2, 0.15, 1.0), Vector3(cx, 3.4, zf - 0.5), w.m_concrete, false)
	w.box(Vector3(3.2, 0.9, 0.05), Vector3(cx, 3.9, zf - 0.98), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.4, 0.6), false)

	var gz0: = WorldBuilder.MAIN_HALF + WorldBuilder.WALK
	w.box(Vector3(x1 - x0, 0.02, 3.0), Vector3(cx, 0.015, gz0 + 1.5), green, false)
	for seg in [[x0, cx - 0.7], [cx + 0.7, x1]]:
		var sw: float = seg[1] - seg[0]
		w.box(Vector3(sw, 0.7, 0.18), Vector3((seg[0] + seg[1]) * 0.5, 0.35, gz0 + 0.1), trim)
	w.box(Vector3(0.18, 0.7, 3.0), Vector3(x0 + 0.09, 0.35, gz0 + 1.5), trim)
	w.box(Vector3(0.18, 0.7, 3.0), Vector3(x1 - 0.09, 0.35, gz0 + 1.5), trim)

	w.flower_bed(Vector3(x0 + 1.8, 0.03, gz0 + 1.2), 2.0, 1.0, "gul")
	for sx in [cx - 1.0, cx + 1.0]:
		w.pot(w.fp(Vector3(sx, 0.0, zf - 0.6)), 1.3)
	w.tree(Vector3(x1 - 1.4, 0, gz0 + 1.6), 0.8, "kiraz")
	w.label("HIRTİYE", Vector3(cx, 3.6, zf - 1.05), 40, Color(0.95, 0.4, 0.55), PI, 6)
	w.points["hirtiye_door"] = w.fp(Vector3(cx, 0, zf - 1.0))
	w.points["hirtiye_garden"] = w.fp(Vector3(cx - 1.8, 0, gz0 + 1.6))
	w.points["hirtiye_gate"] = w.fp(Vector3(cx, 0, gz0 - 0.6))
	w.points["hirtiye_out"] = w.fp(Vector3(cx, 0, zf - 1.0) + Vector3(0, 0, -1)) - w.points["hirtiye_door"]
	w.shop_labels["Hırtiye"] = w.fp(Vector3(cx, 0, gz0))


static func build_hirtiye_interior(w: WorldBuilder) -> void :
	var o: = HIRT_O
	var H: = 2.7
	var paint: = Tex.color_mat(Color(0.96, 0.9, 0.88), 0.9)
	var parquet: = Tex.pbr("parquet", Vector3(1.6, 1.6, 1.6), Tex.tiles(Color(0.6, 0.42, 0.28), Color(0.55, 0.38, 0.25)), 1.0)
	var rose: = Tex.color_mat(Color(0.75, 0.42, 0.5), 0.95)
	var cream: = Tex.color_mat(Color(0.95, 0.9, 0.8), 0.95)
	var wood: = Tex.color_mat(Color(0.4, 0.25, 0.15), 0.55)
	var rug: = Tex.color_mat(Color(0.5, 0.15, 0.2), 0.95)
	var lace: = Tex.color_mat(Color(0.98, 0.98, 0.95, 0.85), 0.9)
	w.box(Vector3(8.4, 0.2, 6.4), o + Vector3(0, -0.1, 0), parquet)
	w.box(Vector3(8.4, 0.6, 6.4), o + Vector3(0, H + 0.3, 0), paint, true)
	for seg in [[Vector3(-4, 0, -3), Vector3(4, 0, -3)], [Vector3(-4, 0, 3), Vector3(4, 0, 3)], [Vector3(-4, 0, -3), Vector3(-4, 0, 3)], [Vector3(4, 0, -3), Vector3(4, 0, 3)]]:
		InteriorBuilder.wall(w, o + seg[0], o + seg[1], H, paint)
	w.box(Vector3(4.0, 0.012, 2.6), o + Vector3(-0.5, 0.007, -0.6), rug, false)
	InteriorBuilder.sofa(w, o + Vector3(-0.8, 0, -2.4), 2.4, true, Vector3(0, 0, 1), rose, cream)
	InteriorBuilder.sofa(w, o + Vector3(-3.4, 0, -0.4), 1.6, false, Vector3(1, 0, 0), rose, cream)
	w.seats.append([o + Vector3(-1.4, 0, -2.3), 0.0, "hirtiye_ev"])
	w.seats.append([o + Vector3(-0.2, 0, -2.3), 0.0, "hirtiye_ev"])
	w.seats.append([o + Vector3(-3.3, 0, -0.4), PI * 0.5, "hirtiye_ev"])

	w.box(Vector3(1.2, 0.42, 0.7), o + Vector3(-0.8, 0.21, -1.0), wood)
	for k in 3:
		w.cylinder(0.04, 0.09, o + Vector3(-1.2 + k * 0.38, 0.47, -1.0), Tex.color_mat(Color(0.6, 0.15, 0.05, 0.85), 0.1))
	w.cylinder(0.14, 0.03, o + Vector3(-0.8, 0.44, -0.85), Tex.color_mat(Color(0.9, 0.9, 0.88), 0.3))

	w.box(Vector3(1.4, 1.9, 0.45), o + Vector3(3.2, 0.95, -2.6), wood)
	w.box(Vector3(1.3, 1.6, 0.02), o + Vector3(3.2, 1.05, -2.36), Tex.color_mat(Color(0.75, 0.85, 0.9, 0.35), 0.05), false)
	w.box(Vector3(1.0, 0.6, 0.4), o + Vector3(1.4, 0.3, 2.6), wood)
	w.box(Vector3(1.0, 0.62, 0.08), o + Vector3(1.4, 0.95, 2.62), Tex.color_mat(Color(0.03, 0.03, 0.04), 0.2), false)
	w.box(Vector3(1.0, 0.7, 0.03), o + Vector3(-1.0, 1.8, -2.96), cream, false)
	w.label("Ev Tatlı Ev", o + Vector3(-1.0, 1.8, -2.93), 26, Color(0.75, 0.2, 0.35), 0.0, 0)

	w.box(Vector3(1.6, 1.2, 0.04), o + Vector3(-3.97, 1.5, 1.4), Tex.emissive_mat(Color(0.75, 0.86, 1.0), 0.8), false)
	w.box(Vector3(0.03, 1.5, 1.8), o + Vector3(-3.92, 1.45, 1.4), lace, false)
	# v0.30.0: giriş kapısı artık görünüyor (eskiden duvarın içinde kalıyordu): kasa, menteşeli kapı, antre,
	# ayakkabılık, terlikler, askılık, paspas. Çıkarken kapı açılır.
	w.box(Vector3(0.92, 2.12, 0.006), o + Vector3(3.0, 1.06, 2.915), Tex.color_mat(Color(0.07, 0.06, 0.05), 0.9), false)
	for sx in [-0.5, 0.5]:
		w.box(Vector3(0.08, 2.2, 0.06), o + Vector3(3.0 + sx, 1.1, 2.9), cream, false)
	w.box(Vector3(1.08, 0.08, 0.06), o + Vector3(3.0, 2.16, 2.9), cream, false)
	var door_in: = door_leaf(w, o + Vector3(3.45, 0, 2.88), 0.0, 0.9, 2.1, 0.05, wood, 1.0)
	w.set_meta("hirtiye_door_in", door_in)
	w.box(Vector3(1.0, 0.015, 0.6), o + Vector3(3.0, 0.008, 2.5), Tex.color_mat(Color(0.45, 0.3, 0.2), 0.95), false)   # paspas
	w.box(Vector3(0.38, 0.9, 0.36), o + Vector3(3.72, 0.45, 2.72), wood)   # ayakkabılık
	w.box(Vector3(0.4, 0.03, 0.38), o + Vector3(3.72, 0.915, 2.72), cream, false)
	for k in 2:
		w.box(Vector3(0.11, 0.03, 0.26), o + Vector3(3.6 + k * 0.16, 0.015, 2.32), Tex.color_mat([Color(0.85, 0.35, 0.5), Color(0.3, 0.35, 0.6)][k], 0.8), false)
	w.box(Vector3(0.36, 0.05, 0.05), o + Vector3(3.72, 1.75, 2.9), wood, false)   # askılık
	w.box(Vector3(0.3, 0.75, 0.12), o + Vector3(3.68, 1.35, 2.84), Tex.color_mat(Color(0.55, 0.2, 0.25), 0.9), false)   # asılı hırka
	w.box(Vector3(0.14, 0.08, 0.06), o + Vector3(3.72, 0.95, 2.74), Tex.color_mat(Color(0.95, 0.85, 0.35), 0.5), false)   # anahtar tabağı
	InteriorBuilder.omni(w, o + Vector3(0, H - 0.3, 0), 7.0, 1.0, Color(1, 0.88, 0.7))
	w.sphere(0.2, o + Vector3(0, H - 0.35, 0), Tex.emissive_mat(Color(1, 0.9, 0.7), 1.2))
	w.points["hirtiye_in_spawn"] = o + Vector3(2.8, 0.2, 2.0)
	w.points["hirtiye_in_exit"] = o + Vector3(3.0, 0, 2.6)
	w.points["hirtiye_in_seat"] = o + Vector3(-0.2, 0, -2.3)
	w.points["hirtiye_in_mother"] = o + Vector3(-3.3, 0, -0.4)


## v0.30.0: Kör Bedri'nin köşesi (hurdacının önü): sandık üstünde eski askeri telsiz ve anteni, satranç tahtası, çay.
static func bedri_kit(w: WorldBuilder) -> void:
	var p: Vector3 = w.points["bedri"]
	var wood: = Tex.color_mat(Color(0.45, 0.33, 0.2), 0.8)
	var olive: = Tex.color_mat(Color(0.28, 0.32, 0.22), 0.7, 0.2)
	var dark: = Tex.color_mat(Color(0.08, 0.08, 0.08), 0.5, 0.4)
	var c: = p + Vector3(0.95, 0, 0.15)
	w.box(Vector3(0.6, 0.5, 0.45), c + Vector3(0, 0.25, 0), wood)
	w.box(Vector3(0.38, 0.2, 0.24), c + Vector3(-0.05, 0.6, 0), olive, false)
	w.box(Vector3(0.3, 0.06, 0.01), c + Vector3(-0.05, 0.64, -0.125), Tex.emissive_mat(Color(1.0, 0.65, 0.2), 1.3), false)
	for k in 3:
		w.cylinder(0.018, 0.02, c + Vector3(-0.17 + k * 0.08, 0.55, -0.125), dark)
	w.cylinder(0.006, 1.0, c + Vector3(0.1, 1.2, 0.08), dark)
	w.box(Vector3(0.14, 0.05, 0.1), c + Vector3(0.2, 0.525, 0.1), dark, false)   # kulaklık
	w.cylinder(0.03, 0.07, c + Vector3(0.22, 0.535, -0.12), Tex.color_mat(Color(0.6, 0.15, 0.05, 0.85), 0.1))   # çay
	# satranç (dokunarak oynar)
	var c2: = p + Vector3(-0.95, 0, 0.15)
	w.box(Vector3(0.5, 0.45, 0.5), c2 + Vector3(0, 0.225, 0), wood)
	w.box(Vector3(0.4, 0.02, 0.4), c2 + Vector3(0, 0.46, 0), Tex.color_mat(Color(0.9, 0.85, 0.7), 0.6), false)
	for i in 4:
		for j in 4:
			w.box(Vector3(0.05, 0.005, 0.05), c2 + Vector3(-0.175 + i * 0.1, 0.472, -0.175 + j * 0.1), dark, false)
			w.box(Vector3(0.05, 0.005, 0.05), c2 + Vector3(-0.125 + i * 0.1, 0.472, -0.125 + j * 0.1), dark, false)
	for k in 6:
		w.cylinder(0.012, 0.05, c2 + Vector3(-0.15 + k * 0.06, 0.5, -0.15 + (k % 2) * 0.3), Tex.color_mat(Color(0.95, 0.93, 0.88) if k % 2 == 0 else Color(0.1, 0.08, 0.06), 0.4))
	w.box(Vector3(0.9, 0.24, 0.03), p + Vector3(0.95, 1.5, 1.33), wood, false)
	w.label("TELSİZ · RADYO TAMİRİ", p + Vector3(0.95, 1.5, 1.31), 18, Color(0.95, 0.85, 0.5), PI, 4)

## v0.30.0: menteşeli kapı kanadı (ayrı düğüm; açılıp kapanabilir). hinge: menteşe noktası (zemin), kanat -x yönüne uzanır.
## open_sign: kapının odaya doğru açılması için dönüş yönü.
static func door_leaf(w: WorldBuilder, hinge: Vector3, yaw: float, wd: float, h: float, th: float, mat: Material, open_sign: float) -> Node3D:
	var n: = Node3D.new()
	n.position = hinge
	n.rotation.y = yaw
	n.set_meta("closed_yaw", yaw)
	n.set_meta("open_sign", open_sign)
	var panel: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(wd, h, th)
	panel.mesh = bm
	panel.material_override = mat
	panel.position = Vector3(-wd * 0.5, h * 0.5, 0)
	n.add_child(panel)
	for k in 2:
		var inset: = MeshInstance3D.new()
		var im: = BoxMesh.new()
		im.size = Vector3(wd * 0.62, h * 0.3, th + 0.016)
		inset.mesh = im
		inset.material_override = Tex.color_mat((mat as StandardMaterial3D).albedo_color.darkened(0.18), 0.6)
		inset.position = Vector3(-wd * 0.5, h * (0.3 + k * 0.4), 0)
		n.add_child(inset)
	for sz in [-1.0, 1.0]:
		var knob: = MeshInstance3D.new()
		var km: = BoxMesh.new()
		km.size = Vector3(0.12, 0.03, 0.03)
		knob.mesh = km
		knob.material_override = Tex.color_mat(Color(0.8, 0.65, 0.2), 0.3, 0.9)
		knob.position = Vector3(-wd + 0.12, 1.0, sz * (th * 0.5 + 0.03))
		n.add_child(knob)
	w.geo_root.add_child(n)
	return n

## Kapıyı açıp kapatır (görsel)
static func swing_door(host: Node, door: Node3D, open: bool, t: float = 0.35) -> Tween:
	if door == null or not is_instance_valid(door):
		return null
	var base: float = door.get_meta("closed_yaw", 0.0)
	var sgn: float = door.get_meta("open_sign", 1.0)
	var tw: = host.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)   # diyalog oyunu durdursa da kapı hareketini bitirir
	tw.tween_property(door, "rotation:y", base + (-1.55 * sgn if open else 0.0), t).set_trans(Tween.TRANS_SINE)
	return tw


static func build_bedri_corner(w: WorldBuilder) -> void :
	var p: = Vector3(-42.6, 0, 21.4)
	var tarp: = Tex.color_mat(Color(0.12, 0.25, 0.4), 0.95)
	var wood: = Tex.color_mat(Color(0.45, 0.33, 0.2), 0.8)
	var metal: Material = w.m_metal
	w.box(Vector3(2.2, 0.9, 0.8), p + Vector3(1.6, 0.45, 1.0), wood)
	w.box(Vector3(2.3, 0.05, 0.9), p + Vector3(1.6, 0.92, 1.0), metal, false)
	w.box(Vector3(1.2, 0.7, 0.7), p + Vector3(-0.6, 0.35, 1.1), wood)
	w.box(Vector3(1.35, 0.25, 0.85), p + Vector3(-0.6, 0.78, 1.1), tarp, false)
	w.box(Vector3(0.5, 0.08, 0.15), p + Vector3(1.2, 0.98, 1.0), Tex.color_mat(Color(0.08, 0.08, 0.09), 0.4, 0.7), false)
	w.box(Vector3(0.12, 0.12, 0.12), p + Vector3(2.0, 0.98, 1.0), Tex.color_mat(Color(0.75, 0.6, 0.2), 0.4, 0.7), false)
	w.label("HURDA ALINIR", p + Vector3(0.4, 2.3, 1.5), 34, Color(0.9, 0.8, 0.5), PI, 4)
	InteriorBuilder.omni(w, p + Vector3(0.6, 2.2, 0.6), 4.0, 0.5, Color(1, 0.8, 0.5))
	w.points["bedri"] = p



static func build_district_shops(w: WorldBuilder) -> void :
	var specs: = [
		# v0.42.2: dükkânlar ve kapı önü kasaları kaldırım hattının (x = 7,5) üstündeydi, yayalar içlerine yürüyordu — 2,5 m içeri alındı
		["YOKUŞ BAKKALİYESİ", Vector3(9.0, 0, 131.0), Color(0.45, 0.35, 0.1), "ybakkal"], 
		["BERBER ŞÜKRÜ", Vector3(9.0, 0, 139.6), Color(0.55, 0.12, 0.12), "yberber"], 
	]
	var rust: = Tex.pbr("rust", Vector3(2, 2, 2), null, 1.0)
	var briket: = Tex.pbr("briket", Vector3(2, 2, 2), null, 1.0)
	var wood: = Tex.color_mat(Color(0.45, 0.32, 0.2), 0.8)
	for sp in specs:
		var c: Vector3 = sp[1]
		var col: Color = sp[2]

		w.box(Vector3(5.0, 3.4, 0.25), c + Vector3(2.5, 1.7, -2.5), briket)
		w.box(Vector3(5.0, 3.4, 0.25), c + Vector3(2.5, 1.7, 2.5), briket)
		w.box(Vector3(0.25, 3.4, 5.0), c + Vector3(5.0, 1.7, 0), briket)
		w.box(Vector3(5.6, 0.15, 5.6), c + Vector3(2.5, 3.45, 0), rust, false)

		w.box(Vector3(0.25, 3.4, 1.3), c + Vector3(0, 1.7, -1.85), briket)
		w.box(Vector3(0.25, 3.4, 1.3), c + Vector3(0, 1.7, 1.85), briket)
		w.box(Vector3(0.25, 1.1, 2.4), c + Vector3(0, 2.85, 0), briket, false)
		if DemoGate.enabled() and sp[3] == "yberber":
			w.box(Vector3(0.16, 2.3, 2.4), c + Vector3(-0.08, 1.15, 0), Tex.pbr("shutter", Vector3(2, 2, 2), Tex.shutter(), 1.0))
		w.box(Vector3(0.1, 0.7, 4.6), c + Vector3(-0.2, 3.0, 0), Tex.color_mat(col, 0.6), false)
		w.label(sp[0], c + Vector3(-0.27, 3.0, 0), 44, Color(1, 0.95, 0.85), - PI * 0.5, 6)
		w.box(Vector3(4.2, 0.05, 4.2), c + Vector3(2.5, 0.03, 0), Tex.color_mat(Color(0.45, 0.42, 0.38), 0.9), false)
		if sp[3] == "ybakkal":
			# v0.30.0: dar, eski, tıklım tıklım bakkal (BakkalDecor)
			BakkalDecor.yokus_bakkal(w, c)
		else:
			w.box(Vector3(0.6, 1.2, 0.6), c + Vector3(3.2, 0.6, -1.0), Tex.color_mat(Color(0.6, 0.1, 0.1), 0.4))
			w.box(Vector3(0.05, 1.2, 1.6), c + Vector3(4.86, 1.6, -1.0), Tex.color_mat(Color(0.8, 0.88, 0.92), 0.04, 0.9), false)

			w.cylinder(0.1, 1.2, c + Vector3(-0.35, 1.6, 2.1), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.4))
			for k in 3:
				w.cylinder(0.105, 0.12, c + Vector3(-0.35, 1.2 + k * 0.35, 2.1), Tex.color_mat(Color(0.8, 0.1, 0.1), 0.4))
		InteriorBuilder.omni(w, c + Vector3(2.5, 3.0, 0), 5.0, 0.7, Color(1, 0.85, 0.6))
		w.points[sp[3]] = c + Vector3(2.6, 0, 0.0)
		w.shop_labels[str(sp[0]).capitalize()] = c




static func build_sanayi_kose(w: WorldBuilder) -> void :


	w.begin_flip(Vector2(-45.75, 0.0))
	_sanayi_kose(w)
	w.end_flip()

static func _sanayi_kose(w: WorldBuilder) -> void :
	var x0: = -63.5
	var x1: = -46.5
	var z0: = WorldBuilder.MAIN_HALF + WorldBuilder.WALK
	var z1: = z0 + 12.0
	var cx: = (x0 + x1) * 0.5
	var cz: = (z0 + z1) * 0.5
	var oily: = Tex.pbr("dirt", Vector3(4, 4, 4), null, 1.0)
	var briket: = Tex.pbr("briket", Vector3(2, 2, 2), null, 1.0)
	var rust: = Tex.pbr("rust", Vector3(2, 2, 2), null, 1.0)
	var tire: = Tex.color_mat(Color(0.06, 0.06, 0.065), 0.85)
	var wood: = Tex.color_mat(Color(0.5, 0.36, 0.22), 0.9)
	var crate: = Tex.color_mat(Color(0.75, 0.2, 0.12), 0.6)
	w.box(Vector3(x1 - x0, 0.05, z1 - z0), Vector3(cx, 0.025, cz), oily, false)

	w.box(Vector3(x1 - x0, 2.6, 0.3), Vector3(cx, 1.3, z1 - 0.15), briket)
	w.box(Vector3(0.3, 1.6, z1 - z0), Vector3(x0 + 0.15, 0.8, cz), briket)
	w.label("SANAYİ KÖŞESİ", Vector3(cx - 4.0, 1.95, z1 - 0.33), 70, Color(0.95, 0.75, 0.15), PI, 10)
	w.graffiti_piece(GraffitiAtlas.index_of("HIRTLAR"), Vector3(x0 + 0.32, 1.05, cz - 2.0), PI * 0.5, 2.6)

	var cp: = Vector3(x0 + 4.2, 0, cz + 2.0)
	for o in [Vector3(-1.4, 0, -0.7), Vector3(1.4, 0, -0.7), Vector3(-1.4, 0, 0.7), Vector3(1.4, 0, 0.7)]:
		w.box(Vector3(0.4, 0.35, 0.4), cp + o + Vector3(0, 0.17, 0), briket)
	w.box(Vector3(4.2, 0.65, 1.7), cp + Vector3(0, 0.68, 0), Tex.color_mat(Color(0.55, 0.6, 0.62), 0.45, 0.3))
	w.box(Vector3(2.2, 0.55, 1.55), cp + Vector3(-0.2, 1.28, 0), Tex.color_mat(Color(0.55, 0.6, 0.62), 0.45, 0.3), false)
	w.box(Vector3(2.0, 0.45, 1.58), cp + Vector3(-0.2, 1.3, 0), Tex.color_mat(Color(0.12, 0.15, 0.18, 0.85), 0.05), false)
	w.box(Vector3(0.9, 0.05, 1.5), cp + Vector3(1.55, 1.02, 0), rust, false)

	for st in [Vector3(x1 - 1.3, 0, z1 - 1.3), Vector3(x1 - 2.6, 0, z1 - 1.2), Vector3(x0 + 1.2, 0, z1 - 1.4)]:
		for k in 3 + (1 if st.x > cx else 0):
			w.cylinder(0.36, 0.24, st + Vector3(randf_range(-0.05, 0.05), 0.12 + k * 0.24, 0), tire, k == 0)

	var fp: = Vector3(cx + 0.6, 0, cz + 0.2)
	w.cylinder(0.3, 0.9, fp + Vector3(0, 0.45, 0), rust, true)
	w.box(Vector3(0.42, 0.25, 0.42), fp + Vector3(0, 1.0, 0), Tex.emissive_mat(Color(1.0, 0.5, 0.15), 3.0), false)
	var fl: = OmniLight3D.new()
	fl.position = w.fp(fp + Vector3(0, 1.4, 0))
	fl.omni_range = 7.0
	fl.light_energy = 1.4
	fl.light_color = Color(1.0, 0.55, 0.2)
	w.geo_root.add_child(fl)
	w.fire_lights.append(fl)
	for k in 6:
		var a: = k * TAU / 6.0 + 0.3
		var sp: = fp + Vector3(cos(a) * 1.7, 0, sin(a) * 1.7)
		var yaw: = atan2(fp.x - sp.x, fp.z - sp.z)
		w.box(Vector3(0.45, 0.42, 0.45), sp + Vector3(0, 0.21, 0), crate if k % 2 == 0 else wood, false, yaw)
		w.seats.append([w.fp(sp), w.fyaw(yaw), "sanayi_kose"])

	var shelter_x0: = -56.6
	var shelter_x1: = -50.0
	var scx: = (shelter_x0 + shelter_x1) * 0.5
	var post_m: = Tex.color_mat(Color(0.3, 0.3, 0.32), 0.5, 0.6)
	var tin: = Tex.color_mat(Color(0.55, 0.6, 0.62), 0.45, 0.5)
	for px in [shelter_x0 + 0.1, shelter_x1 - 0.1]:
		w.box(Vector3(0.12, 2.7, 0.12), Vector3(px, 1.35, z1 - 2.25), post_m)
	w.box(Vector3(shelter_x1 - shelter_x0 + 0.4, 0.06, 2.5), Vector3(scx, 2.78, z1 - 1.3), tin, false)
	w.box(Vector3(shelter_x1 - shelter_x0 + 0.4, 0.18, 0.06), Vector3(scx, 2.7, z1 - 2.55), Tex.color_mat(Color(0.95, 0.75, 0.15), 0.6), false)
	w.label("BEKLEME YERİ", Vector3(scx, 2.7, z1 - 2.6), 26, Color(0.1, 0.1, 0.1), PI, 0)
	w.box(Vector3(shelter_x1 - shelter_x0 - 0.2, 0.012, 2.2), Vector3(scx, 0.056, z1 - 1.3), Tex.color_mat(Color(0.32, 0.3, 0.28), 0.95), false)
	for bc in [scx - 1.6, scx + 1.6]:
		w.box(Vector3(2.7, 0.08, 0.5), Vector3(bc, 0.47, z1 - 0.75), wood)
		w.box(Vector3(2.7, 0.45, 0.06), Vector3(bc, 0.78, z1 - 0.47), wood, false)
		for lx in [-1.2, 1.2]:
			w.box(Vector3(0.08, 0.45, 0.42), Vector3(bc + lx, 0.22, z1 - 0.75), post_m, false)
		for sx in [-0.85, 0.0, 0.85]:
			w.seats.append([w.fp(Vector3(bc + sx, 0, z1 - 0.95)), w.fyaw(PI), "sanayi_kose"])

	# v0.58.0: masa arka duvara alındı (önde 2 araçlık otopark var)
	w.box(Vector3(1.6, 0.8, 0.6), Vector3(x1 - 2.2, 0.4, z1 - 1.1), wood)
	w.box(Vector3(0.5, 0.04, 0.35), Vector3(x1 - 2.4, 0.82, z1 - 1.1), Tex.color_mat(Color(0.35, 0.18, 0.08), 0.6), false)
	for k in 3:
		w.cylinder(0.035, 0.08, Vector3(x1 - 1.8 + k * 0.12, 0.84, z1 - 1.0), Tex.color_mat(Color(0.6, 0.15, 0.05, 0.85), 0.1))
	# v0.58.0: 2 araçlık otopark — sokağa bakan iki park yeri, beyaz çizgiler, "P" tabelası ve zemin yazıları
	var lw: = Tex.color_mat(Color(0.95, 0.95, 0.92), 0.6)
	var bay_w: = 2.7
	var bay_d: = 5.2
	var bx0: = x1 - 0.6 - bay_w * 2.0
	var bz0: = z0 + 0.5
	var asph: = Tex.pbr("asphalt", Vector3(4, 4, 4), null, 0.9)
	w.box(Vector3(bay_w * 2.0 + 0.3, 0.02, bay_d + 0.2), Vector3(bx0 + bay_w, 0.055, bz0 + bay_d * 0.5), asph, false)
	for k in 3:
		w.box(Vector3(0.12, 0.012, bay_d), Vector3(bx0 + k * bay_w, 0.07, bz0 + bay_d * 0.5), lw, false)
	w.box(Vector3(bay_w * 2.0 + 0.12, 0.012, 0.12), Vector3(bx0 + bay_w, 0.07, bz0 + bay_d), lw, false)
	var bays: Array = []
	for k in 2:
		var bc: = Vector3(bx0 + bay_w * (k + 0.5), 0, bz0 + bay_d * 0.5)
		w.label(str(k + 1), bc + Vector3(0, 0.075, 1.6), 90, Color(0.95, 0.95, 0.92), 0.0, 0).rotation = Vector3(-PI * 0.5, w.fyaw(PI), 0)
		w.box(Vector3(0.18, 0.12, 1.4), bc + Vector3(0, 0.06, bay_d * 0.5 - 0.35), Tex.color_mat(Color(0.9, 0.75, 0.1), 0.7), false, PI * 0.5)
		bays.append(w.fp(bc + Vector3(0, 0.35, -0.2)))
	var pole: = Vector3(bx0 - 0.35, 0, bz0 + 0.4)
	w.box(Vector3(0.08, 2.2, 0.08), pole + Vector3(0, 1.1, 0), Tex.color_mat(Color(0.5, 0.5, 0.52), 0.5, 0.6))
	w.box(Vector3(0.6, 0.6, 0.05), pole + Vector3(0, 2.3, -0.06), Tex.color_mat(Color(0.1, 0.3, 0.75), 0.5), false)
	w.label("P", pole + Vector3(0, 2.3, -0.09), 64, Color(1, 1, 1), PI, 0)
	w.label("ÖZEL OTOPARK", pole + Vector3(0, 1.85, -0.09), 18, Color(1, 1, 1), PI, 3)
	w.points["sanayi_park"] = bays
	w.points["sanayi_park_yaw"] = w.fyaw(PI)
	w.points["sanayi_kose"] = w.fp(Vector3(cx - 1.0, 0, cz - 3.0))
	w.shop_labels["Sanayi Köşesi"] = w.fp(Vector3(cx, 0, z0))
	w.hangouts.append(w.fp(Vector3(cx, 0, cz - 2.0)))
	w.building_rects.append(w.frect(Rect2(x0, z1 - 0.3, x1 - x0, 0.3)))
