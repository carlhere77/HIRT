extends RefCounted
## v0.24.2: Rakip mülkleri haritanın dört bir yanına dağıtıldı.
##  * Batı  — Batı Tepesi (west_district.gd): Kartal Rıfat'ın malikanesi + arsası, Bıçkın Yaşar'ın evi, Bulvar Çayhanesi
##  * Kuzey — Çakal Yamacı: Yokuşbaşı'nın iki yanındaki şeritler (x -100..-64 ve 64..100, z 114..240).
##            Batı şeritte Çakal Necmi'nin malikanesi, doğu şeritte Tilki Remzi'nin ve Kasap Haydar'ın evleri.
##            Girişler x=-70 ve x=70 yollarının kuzey ucunda, Yokuşbaşı duvarındaki kapılardan.
##  * Doğu  — Kurt Tepesi: doğu yakasında otoparkla konser alanı arasındaki boş blok (x 104..175, z -216..-90).
##            Kurt Kenan'ın köşkü, Kenan Motors ve Kenan'ın arsası. Giriş konser yolunun (x=180) güneye uzantısından.
##  * Güney — Güney Yamacı: haritanın güney sınırının ötesinde yeni şerit (x -100..100, z -366..-301).
##            Necmi Oto Galeri, Çakal Necmi'nin arsası ve Topal Sedat'ın evi. Giriş x=0 yolunun güney ucundan.

const WD = preload("res://scripts/world/west_district.gd")

const SOUTH_Z0: = -366.0          # güney yamacının dış duvarı
const NORTH_GATES: = [-70.0, 70.0]  # Yokuşbaşı duvarındaki yan kapılar (x)

static func build(w, signs: Dictionary) -> void:
	_north(w, signs)
	_east(w, signs)
	_south(w, signs)

# ------------------------------------------------------------------ ortak
static func _collider(w, size: Vector3, pos: Vector3) -> void:
	var cs: = CollisionShape3D.new()
	var sh: = BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = pos
	w._static_body.add_child(cs)

static func _gate_sign(w, p: Vector3, yaw: float, title: String, sub: String, col: Color) -> void:
	# iki taş ayak üstünde kemer tabela
	var r: = Vector3(cos(yaw), 0, -sin(yaw))
	for s in [-1.0, 1.0]:
		w.box(Vector3(0.9, 4.6, 0.9), p + r * s * 4.6 + Vector3(0, 2.3, 0), WD.M("stonewall"))
		w.box(Vector3(1.1, 0.2, 1.1), p + r * s * 4.6 + Vector3(0, 4.7, 0), WD.M("white"), false)
		w.sphere(0.28, p + r * s * 4.6 + Vector3(0, 5.05, 0), w.bulb_mat)
	w.box(Vector3(9.6, 1.3, 0.25), p + Vector3(0, 4.3, 0), WD.M("darkwood"), false, yaw)
	w.box(Vector3(9.9, 1.5, 0.12), p + Vector3(0, 4.3, 0) - Basis(Vector3.UP, yaw).z * 0.1, Tex.color_mat(col, 0.4, 0.6), false, yaw)
	var f: = Basis(Vector3.UP, yaw).z
	w.label(title, p + Vector3(0, 4.5, 0) + f * 0.15, 44, Color(1, 0.92, 0.6), yaw, 6)
	w.label(sub, p + Vector3(0, 3.95, 0) + f * 0.15, 24, Color(1, 1, 1), yaw, 4)
	w.label(title, p + Vector3(0, 4.5, 0) - f * 0.15, 44, Color(1, 0.92, 0.6), yaw + PI, 6)

static func _parked(w, p: Vector3, yaw: float, k: int) -> void:
	var cols: = [Color(0.06, 0.06, 0.07), Color(0.85, 0.85, 0.88), Color(0.5, 0.08, 0.08), Color(0.12, 0.2, 0.4)]
	WD._car(w, p, yaw, cols[k % cols.size()])

static func _lamps_along(w, a: Vector3, b: Vector3, step: float, arm: Vector3) -> void:
	var n: = int(a.distance_to(b) / step)
	for k in n + 1:
		WD._lamp(w, a.lerp(b, float(k) / maxf(1.0, n)), arm)

# ------------------------------------------------------------------ KUZEY: Çakal Yamacı
static func _north(w, signs: Dictionary) -> void:
	# yan şeritlerin dış duvarları (görsel duvar world_builder'da var; çarpışmayı burada ekliyoruz)
	for s in [-1.0, 1.0]:
		_collider(w, Vector3(0.6, 12.0, 128.0), Vector3(s * 100.45, 6.0, 177.0))
		_collider(w, Vector3(37.0, 12.0, 0.6), Vector3(s * 82.2, 6.0, 240.0))
	for gx in NORTH_GATES:
		var s: float = signf(gx)
		# x=±70 yolu kapıdan geçip yamaca uzar
		WD._asphalt(w, Rect2(gx - 4.0, 100.5, 8.0, 46.0))
		_gate_sign(w, Vector3(gx, 0, 114.0), PI, "ÇAKAL YAMACI", "NECMİ'NİN ADAMLARI · İZİNSİZ GİRİLMEZ", Color(0.6, 0.1, 0.08))
		_lamps_along(w, Vector3(gx - s * 5.2, 0, 120.0), Vector3(gx - s * 5.2, 0, 144.0), 12.0, Vector3(s, 0, 0))
	# batı şerit: Çakal Necmi'nin malikanesi (kapı güneye, yola bakar)
	var ground_nw: = Rect2(-99.6, 114.4, 35.2, 125.2)
	w.box(Vector3(ground_nw.size.x, 0.04, 34.0), Vector3(ground_nw.get_center().x, 0.03, 131.5), WD.M("pavement"), false)
	WD._mansion(w, signs, "necmi_malikane", -99.4, -64.6, 150.0, 206.0, Color(0.55, 0.5, 0.45), Color(0.92, 0.9, 0.86))
	for k in 6:
		w.tree(Vector3(-96.0 + k * 5.5, 0, 225.0), 1.1, "servi" if k % 2 == 0 else "cam")
	# v0.27.1: Necmi Oto Galeri Güney Yamacı'ndan buraya, malikânenin önüne taşındı (küçük galeri)
	_necmi_small_gallery(w, signs)
	# doğu şerit: Tilki Remzi'nin ve Kasap Haydar'ın evleri yan yana (cephe güneye)
	w.box(Vector3(35.2, 0.04, 34.0), Vector3(82.0, 0.03, 131.5), WD.M("pavement"), false)
	WD._house(w, signs, "haydar_ev", 65.0, 81.6, 150.0, 12.0, -1.0, Color(0.7, 0.75, 0.8))
	WD._house(w, signs, "remzi_ev", 82.6, 99.4, 150.0, 12.0, -1.0, Color(0.85, 0.7, 0.55))
	# v0.27.1: Necmi'nin arsası Güney Yamacı'ndan buraya taşındı (adamlarının evlerinin arkası)
	WD._arsa(w, signs, "necmi_arsa", Rect2(65.0, 168.0, 34.6, 40.0))
	for k in 6:
		w.tree(Vector3(67.0 + k * 6.0, 0, 228.0), 1.05, "servi" if k % 2 == 1 else "cam")
	for k in 2:
		_parked(w, Vector3(94.0, 0, 120.0 + k * 6.0), PI * 0.5, k + 2)
	WD._bench(w, Vector3(96.5, 0, 136.0), -PI * 0.5)
	WD._bin(w, Vector3(96.5, 0, 133.5))
	w.points["bolge_kuzey"] = Vector3(-70.0, 0, 120.0)

# ------------------------------------------------------------------ DOĞU: Kurt Tepesi
static func _east(w, signs: Dictionary) -> void:
	# konser yolunu (x 175..185) güneye uzat, blokun ortasından batıya ara yol
	WD._asphalt(w, Rect2(175.0, -216.0, 10.0, 127.0))
	WD._asphalt(w, Rect2(104.0, -150.0, 71.0, 8.0))
	_gate_sign(w, Vector3(171.0, 0, -146.0), PI * 0.5, "KURT TEPESİ", "KURT KENAN'IN MÜLKLERİ", Color(0.55, 0.35, 0.1))
	# zemin: çimen ve taş
	w.box(Vector3(70.0, 0.04, 56.0), Vector3(139.0, 0.03, -118.0), w.m_grass, false)
	w.box(Vector3(70.0, 0.04, 64.0), Vector3(139.0, 0.03, -186.0), w.m_grass, false)
	# kuzey taraf: Kurt Kenan'ın köşkü (kapı güneye, ara yola bakar)
	WD._mansion(w, signs, "kenan_kosk", 112.0, 160.0, -137.0, -93.0, Color(0.5, 0.52, 0.45), Color(0.82, 0.8, 0.72))
	# güney taraf: Kenan Motors ve arsa (cepheler kuzeye, ara yola bakar)
	WD._gallery(w, signs, "kenan_galeri", 106.0, 139.0, -155.0, Color(0.95, 0.55, 0.1))
	WD._arsa(w, signs, "kenan_arsa", Rect2(141.0, -197.0, 32.0, 42.0))
	WD._park(w, Rect2(106.0, -214.0, 33.0, 30.0), 5201)
	_lamps_along(w, Vector3(108.0, 0, -140.2), Vector3(168.0, 0, -140.2), 15.0, Vector3(0, 0, -1))
	_lamps_along(w, Vector3(186.4, 0, -100.0), Vector3(186.4, 0, -210.0), 22.0, Vector3(-1, 0, 0))
	for k in 5:
		w.tree(Vector3(165.0, 0, -96.0 - k * 9.0), 1.0, "servi")
	w.points["bolge_dogu"] = Vector3(180.0, 0, -146.0)

# ------------------------------------------------------------------ GÜNEY: Güney Yamacı
static func _south(w, signs: Dictionary) -> void:
	var z0: = SOUTH_Z0
	var z1: = -300.0
	# zemin (görsel + çarpışma), dış duvarlar
	w.box(Vector3(204.0, 1.0, z1 - z0 + 5.5), Vector3(0, -0.502, (z0 + z1) * 0.5 - 3.25), WD.M("pavement"), false)
	_collider(w, Vector3(240.0, 1.0, z1 - z0 + 30.0), Vector3(0, -0.5, (z0 + z1) * 0.5 - 10.0))
	var wall: = WD.M("stonewall")
	w.box(Vector3(201.5, 4.2, 1.0), Vector3(0, 2.1, z0 - 0.5), wall)
	for s in [-1.0, 1.0]:
		w.box(Vector3(1.0, 4.2, z1 - z0 + 1.0), Vector3(s * 100.75, 2.1, (z0 + z1) * 0.5), wall)
	# yollar: x=0 yolu sınırdan geçer, yamaçta doğu-batı yol
	WD._asphalt(w, Rect2(-4.0, -306.0, 8.0, 6.0))
	WD._asphalt(w, Rect2(-98.0, -314.0, 196.0, 8.0))
	_gate_sign(w, Vector3(0, 0, -301.5), 0.0, "GÜNEY YAMACI", "KONUTLAR · PARKLAR", Color(0.15, 0.35, 0.55))
	# kuzey kenar (yolun kuzeyi): yeşil şerit ve ağaçlar
	w.box(Vector3(196.0, 0.04, 3.2), Vector3(0, 0.03, -302.2), w.m_grass, false)
	var x: = -94.0
	while x < 96.0:
		if absf(x) > 8.0:
			w.tree(Vector3(x, 0, -302.4), 0.95, "ihlamur" if int(x) % 2 == 0 else "cinar")
		x += 11.0
	# güney taraf: galeri, ev, arsa (cepheler kuzeye, yola bakar)
	w.box(Vector3(196.0, 0.04, 46.0), Vector3(0, 0.03, -341.0), w.m_grass, false)
	# v0.27.1: Necmi'nin galerisi ve arsası Çakal Yamacı'na taşındı; yerlerine park ve çocuk bahçesi
	WD._park(w, Rect2(-94.0, -362.0, 44.0, 40.0), 5304)
	WD._house(w, signs, "sedat_ev", -12.0, 8.0, -318.0, 12.0, 1.0, Color(0.6, 0.6, 0.62))
	WD._pitch(w, Rect2(28.0, -362.0, 66.0, 44.0), 5305)   # v0.27.4: çocuk sahası
	WD._park(w, Rect2(-46.0, -362.0, 28.0, 40.0), 5301)
	WD._park(w, Rect2(12.0, -362.0, 14.0, 26.0), 5302)
	_lamps_along(w, Vector3(-94.0, 0, -315.6), Vector3(94.0, 0, -315.6), 18.0, Vector3(0, 0, 1))
	for k in 3:
		_parked(w, Vector3(-30.0 + k * 3.0, 0, -321.0), 0.0, k)
	# ufuk: duvarın ardında servi sırası ve tepeler
	var rng: = RandomNumberGenerator.new()
	rng.seed = 3030
	var tx: = -96.0
	while tx < 98.0:
		w.tree(Vector3(tx, 0, z0 - 5.0), rng.randf_range(1.1, 1.5), "servi")
		tx += rng.randf_range(7.0, 10.0)
	for k in 5:
		var hill: = MeshInstance3D.new()
		var sm: = SphereMesh.new()
		sm.radius = 40.0
		sm.height = 34.0
		hill.mesh = sm
		hill.material_override = Tex.color_mat(Color(0.32, 0.42, 0.28).lerp(Color(0.45, 0.5, 0.42), rng.randf()), 1.0)
		hill.position = Vector3(-100.0 + k * 50.0, -6.0, z0 - 60.0 - rng.randf() * 25.0)
		hill.scale = Vector3(1.4, rng.randf_range(0.6, 1.0), 1.0)
		w.geo_root.add_child(hill)
	w.points["bolge_guney"] = Vector3(0, 0, -310.0)


## v0.27.1: Çakal Yamacı'nda, Necmi'nin malikânesinin önünde küçük ama dolu bir galeri (cephe doğuya, yola bakar)
static func _necmi_small_gallery(w, signs: Dictionary) -> void:
	var bx0 := -98.5
	var bx1 := -86.0
	var z0 := 117.0
	var z1 := 141.0
	var cz := (z0 + z1) * 0.5
	var red := Tex.color_mat(Color(0.8, 0.12, 0.1), 0.45)
	var conc: Material = WD.M("concrete")
	var tiles: Material = WD.M("tiles")
	var white: Material = WD.M("white")
	var iron: Material = WD.M("iron")
	var glass := Tex.color_mat(Color(0.3, 0.45, 0.55, 0.35), 0.05, 0.6)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var GB = load("res://scripts/world/gallery_builder.gd")
	# showroom kabuğu
	w.box(Vector3(bx1 - bx0, 0.06, z1 - z0), Vector3((bx0 + bx1) * 0.5, 0.04, cz), tiles, false)
	w.box(Vector3(0.3, 4.6, z1 - z0), Vector3(bx0, 2.3, cz), conc)
	for z in [z0, z1]:
		w.box(Vector3(bx1 - bx0, 4.6, 0.3), Vector3((bx0 + bx1) * 0.5, 2.3, z), conc)
	for seg in [[z0, cz - 1.8], [cz + 1.8, z1]]:
		w.box(Vector3(0.06, 4.0, seg[1] - seg[0]), Vector3(bx1, 2.0, (seg[0] + seg[1]) * 0.5), glass)
		var zz: float = seg[0]
		while zz <= seg[1] + 0.05:
			w.box(Vector3(0.18, 4.6, 0.16), Vector3(bx1, 2.3, zz), iron, false)
			zz += (seg[1] - seg[0]) / 3.0
	w.box(Vector3(0.3, 0.6, z1 - z0), Vector3(bx1, 4.3, cz), conc, false)
	w.box(Vector3(bx1 - bx0 + 0.8, 0.4, z1 - z0 + 0.8), Vector3((bx0 + bx1) * 0.5, 4.8, cz), Tex.color_mat(Color(0.12, 0.12, 0.13), 0.5))
	w.box(Vector3(0.3, 1.3, z1 - z0 - 2.0), Vector3(bx1 + 0.2, 5.6, cz), red, false)
	w.label("NECMİ OTO GALERİ", Vector3(bx1 + 0.38, 5.6, cz), 70, Color(1, 1, 1), PI * 0.5, 8)
	# içerisi: iki araç platformda, satış masası, logo duvarı, spotlar
	for k in 2:
		var pz := z0 + 6.0 + k * 12.0
		w.cylinder(2.6, 0.12, Vector3(-92.0, 0.12, pz), white, false)
		GB.car_display(w, ["bavyera", "mrc_c63"][k], Vector3(-92.0, 0.18, pz), [Color(0.05, 0.05, 0.06), Color(0.75, 0.05, 0.05)][k], 0.5 - k)
	w.box(Vector3(0.1, 2.2, 6.0), Vector3(bx0 + 0.22, 2.4, cz), red, false)
	w.label("NECMİ OTO", Vector3(bx0 + 0.3, 2.5, cz), 46, Color(1, 1, 1), PI * 0.5, 4)
	w.box(Vector3(0.9, 1.0, 2.4), Vector3(bx0 + 1.6, 0.5, cz), white)
	w.box(Vector3(1.0, 0.06, 2.6), Vector3(bx0 + 1.6, 1.03, cz), iron, false)
	for k in 3:
		w.box(Vector3(0.3, 0.1, 0.3), Vector3(-92.0, 4.45, z0 + 4.0 + k * 8.0), Tex.emissive_mat(Color(1, 0.97, 0.9), 1.4), false)
	InteriorBuilder.omni(w, Vector3(-92.0, 3.6, cz), 12.0, 1.3, Color(1.0, 0.95, 0.88))
	w.building_rects.append(Rect2(bx0, z0, bx1 - bx0, z1 - z0))
	# ön avlu: iki araç, fiyat levhaları, bayraklar, flama
	# v0.63.0: avlu taşı alttaki zeminle aynı yükseklikteydi (titreşen yüzey) — 2 cm yukarı
	w.box(Vector3(10.0, 0.05, z1 - z0), Vector3(-80.5, 0.05, cz), WD.M("pavement"), false)
	for k in 2:
		var pz2 := z0 + 5.0 + k * 14.0
		GB.car_display(w, ["volk_gti", "rongo_x90"][k], Vector3(-80.5, 0.075, pz2), [Color(0.92, 0.92, 0.9), Color(0.15, 0.25, 0.55)][k], PI * 0.5 + 0.3)
		w.box(Vector3(0.06, 0.6, 1.0), Vector3(-83.6, 0.9, pz2 + 2.6), Tex.color_mat(Color(0.1, 0.1, 0.12), 0.5), false)
		w.label("SATILIK", Vector3(-83.56, 0.95, pz2 + 2.6), 24, Color(1, 0.85, 0.2), PI * 0.5, 2)
	for zf in [z0 + 0.6, z1 - 0.6]:
		w.cylinder(0.06, 7.0, Vector3(-76.0, 3.5, zf), white, false)
		w.box(Vector3(0.03, 1.0, 1.6), Vector3(-76.0, 6.4, zf + (0.8 if zf < cz else -0.8)), red, false)
	var tri := [Color(0.8, 0.12, 0.1), Color(1, 1, 1), Color(0.15, 0.15, 0.15)]
	for k in 20:
		var t := (k + 0.5) / 20.0
		w.box(Vector3(0.02, 0.4, 0.45), Vector3(-76.0, 6.0 - 0.7 * sin(t * PI), lerp(z0 + 0.6, z1 - 0.6, t)), Tex.color_mat(tri[k % 3], 0.7), false)
	WD._estate_sign(w, signs, "necmi_galeri", Vector3(bx1 + 0.4, 2.9, cz - 3.0), PI * 0.5)
	w.points["estate_necmi_galeri"] = Vector3(-84.5, 0, cz)
