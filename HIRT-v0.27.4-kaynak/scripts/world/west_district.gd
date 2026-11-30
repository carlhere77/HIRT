extends RefCounted
## v0.24: Batı Tepesi — haritanın batısında (x -300..-100) yeni bölge.
## Bulvar Çayhanesi (babalar, dayılar, kumar masaları), rakiplerin malikaneleri, galerileri, evleri, arsaları.
## Ana yol (z=0) ve Bulvar (z=-200) batıya uzar; kuzey-güney bağlantı yolu x=-200.

const X0: = -300.0
const X1: = -100.0
const Z0: = -262.0
const Z1: = 62.0

## Mülkler: id, ad, tür, sahip, açılış aşaması, günlük gelir
const ESTATES: = [
	{"id": "necmi_galeri", "ad": "Necmi Oto Galeri", "tur": "Galeri", "sahip": "Çakal Necmi", "asama": 15, "gelir": 900, "bolge": "Çakal Yamacı (kuzey)"},
	{"id": "remzi_ev", "ad": "Tilki Remzi'nin Evi", "tur": "Ev", "sahip": "Tilki Remzi", "asama": 15, "gelir": 300, "bolge": "Çakal Yamacı (kuzey)"},
	{"id": "haydar_ev", "ad": "Kasap Haydar'ın Evi", "tur": "Ev", "sahip": "Kasap Haydar", "asama": 15, "gelir": 250, "bolge": "Çakal Yamacı (kuzey)"},
	{"id": "necmi_arsa", "ad": "Çakal Necmi'nin Arsası", "tur": "Arsa", "sahip": "Çakal Necmi", "asama": 15, "gelir": 400, "bolge": "Çakal Yamacı (kuzey)"},
	{"id": "rifat_malikane", "ad": "Kartal Rıfat'ın Malikanesi", "tur": "Malikane", "sahip": "Kartal Rıfat", "asama": 25, "gelir": 1500, "bolge": "Batı Tepesi"},
	{"id": "rifat_arsa", "ad": "Kartal Rıfat'ın Arsası", "tur": "Arsa", "sahip": "Kartal Rıfat", "asama": 25, "gelir": 500, "bolge": "Batı Tepesi"},
	{"id": "yasar_ev", "ad": "Bıçkın Yaşar'ın Evi", "tur": "Ev", "sahip": "Bıçkın Yaşar", "asama": 25, "gelir": 300, "bolge": "Batı Tepesi"},
	{"id": "kenan_kosk", "ad": "Kurt Kenan'ın Köşkü", "tur": "Malikane", "sahip": "Kurt Kenan", "asama": 36, "gelir": 1200, "bolge": "Kurt Tepesi (doğu)"},
	{"id": "kenan_galeri", "ad": "Kenan Motors", "tur": "Galeri", "sahip": "Kurt Kenan", "asama": 36, "gelir": 900, "bolge": "Kurt Tepesi (doğu)"},
	{"id": "kenan_arsa", "ad": "Kurt Kenan'ın Arsası", "tur": "Arsa", "sahip": "Kurt Kenan", "asama": 36, "gelir": 500, "bolge": "Kurt Tepesi (doğu)"},
	{"id": "necmi_malikane", "ad": "Çakal Necmi'nin Malikanesi", "tur": "Malikane", "sahip": "Çakal Necmi", "asama": 50, "gelir": 2500, "bolge": "Çakal Yamacı (kuzey)"},
	{"id": "sedat_ev", "ad": "Topal Sedat'ın Evi", "tur": "Ev", "sahip": "Topal Sedat", "asama": 50, "gelir": 250, "bolge": "Güney Yamacı"},
]

## Çayhanedeki babalar: [ad, masa, koltuk(0-3), görünüm]
const BABALAR: = [
	["Koca Reis Haşmet", 0, 0, {"age": "yasli", "style": "suit", "top": Color(0.12, 0.12, 0.14), "hair": "bald", "beard": true, "hair_col": Color(0.85, 0.85, 0.83), "build": 1.4}],
	["Kabadayı Rasim", 0, 1, {"age": "orta", "style": "coat", "top": Color(0.3, 0.2, 0.12), "hair": "short", "stubble": true, "hair_col": Color(0.1, 0.08, 0.06), "build": 1.35}],
	["Dayı Ziya", 0, 2, {"age": "yasli", "style": "shirt", "top": Color(0.85, 0.82, 0.75), "hair": "kasket", "hair_col": Color(0.75, 0.75, 0.72), "build": 1.15}],
	["Kel Ferhat", 0, 3, {"age": "orta", "style": "suit", "top": Color(0.25, 0.27, 0.32), "hair": "bald", "stubble": true, "build": 1.25}],
	["Tespihçi Halil", 1, 0, {"age": "yasli", "style": "coat", "top": Color(0.18, 0.22, 0.18), "hair": "kasket", "beard": true, "hair_col": Color(0.6, 0.6, 0.58), "build": 1.1}],
	["Kumarbaz Orhan", 1, 1, {"age": "orta", "style": "suit", "top": Color(0.45, 0.12, 0.1), "hair": "fade", "hair_col": Color(0.08, 0.06, 0.05), "build": 1.05}],
	["Baba Cevdet", 1, 3, {"age": "yasli", "style": "suit", "top": Color(0.35, 0.33, 0.3), "hair": "short", "hair_col": Color(0.9, 0.9, 0.88), "beard": false, "stubble": true, "build": 1.2}],
	["Bıyıklı Necdet", 2, 0, {"age": "orta", "style": "shirt", "top": Color(0.2, 0.3, 0.45), "hair": "short", "stubble": true, "hair_col": Color(0.15, 0.1, 0.08), "build": 1.3}],
	["Çolak Sami", 2, 1, {"age": "orta", "style": "coat", "top": Color(0.15, 0.15, 0.15), "hair": "cap", "stubble": true, "build": 1.2}],
	["Kara Mehmet Dayı", 2, 2, {"age": "yasli", "style": "coat", "top": Color(0.1, 0.1, 0.1), "hair": "kasket", "beard": true, "hair_col": Color(0.3, 0.3, 0.3), "build": 1.3}],
]

const CAY_TABLES: = [Vector3(-162.0, 0, -177.0), Vector3(-150.0, 0, -177.0), Vector3(-138.0, 0, -177.0)]
const SEAT_OFF: = [Vector3(-0.85, 0, 0), Vector3(0.85, 0, 0), Vector3(0, 0, -0.85), Vector3(0, 0, 0.85)]

static func seat(table: int, k: int) -> Array:
	var c: Vector3 = CAY_TABLES[table]
	var o: Vector3 = SEAT_OFF[k]
	var p: = c + o
	var yaw: = atan2(-o.x, -o.z)   # masaya bak
	return [p, yaw]

static func build(w) -> void:
	_ground(w)
	_roads(w)
	_boundary(w)
	var signs: = {}
	_cayhane(w)
	# v0.24.2: mülkler haritanın dört bir yanına dağıtıldı (bkz. estate_regions.gd).
	# Batı Tepesi'nde yalnızca Kartal Rıfat'ın mülkleri ve Bıçkın Yaşar'ın evi kaldı.
	_mansion(w, signs, "rifat_malikane", -296.0, -262.0, 11.0, 56.0, Color(0.85, 0.82, 0.74), Color(0.9, 0.88, 0.8))
	_house(w, signs, "yasar_ev", -262.0, -244.0, -12.0, 11.0, 1.0, Color(0.8, 0.78, 0.6))
	_arsa(w, signs, "rifat_arsa", Rect2(-284, -112, 66, 40))
	# boşalan yerler: tepe parkı (kuzey sıra) ve apartman/dükkân sırası (güney sıra)
	_park(w, Rect2(-254, 14, 46, 42), 4401)
	_pitch(w, Rect2(-190, 14, 82, 42), 4402)   # v0.27.4: park yerine çocuk halı sahası
	# v0.27.6: Bulvar mahallesine iki mini halı saha (Bulvar'ın kuzeyindeki boş çimenlik)
	_pitch(w, Rect2(-284, -178, 34, 30), 4403)
	_pitch(w, Rect2(-248, -178, 34, 30), 4404)
	_row_south(w)
	_shops_south(w)
	_greenery(w)
	SchoolBuilder.build(w)   # v0.60.0: Çınaraltı İlkokulu
	load("res://scripts/world/estate_regions.gd").build(w, signs)
	w.set_meta("estate_signs", signs)
	w.points["cayhane"] = Vector3(-150.0, 0, -192.0)
	w.points["bati_giris"] = Vector3(-110.0, 0, 0)


# ------------------------------------------------------------------ ortak malzemeler ve küçük yardımcılar
static var _mats: Dictionary = {}
static func M(key: String) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material
	match key:
		"rooftile": m = Tex.pbr("rooftile", Vector3(2, 2, 2), null, 0.9)
		"brick": m = Tex.pbr("brick", Vector3(2.2, 2.2, 2.2), null, 1.0)
		"stonewall":
			m = Tex.pbr("briket", Vector3(1.4, 1.4, 1.4), null, 1.0).duplicate()
			m.albedo_color = Color(0.86, 0.82, 0.74)
		"concrete": m = Tex.pbr("concrete", Vector3(3, 3, 3), null, 1.0)
		"parquet": m = Tex.pbr("parquet", Vector3(1.6, 1.6, 1.6), null, 0.8)
		"tiles": m = Tex.pbr("tiles", Vector3(1.2, 1.2, 1.2), null, 0.5)
		"pavement": m = Tex.pbr("pavement", Vector3(2.5, 2.5, 2.5), null, 1.0)
		"dirt": m = Tex.pbr("dirt", Vector3(4, 4, 4), null, 1.0)
		"winglass": m = Tex.pbr("winglass", Vector3(1.4, 1.4, 1.4), null, 0.2)
		"rust": m = Tex.pbr("rust", Vector3(2, 2, 2), null, 0.9)
		"frame": m = Tex.color_mat(Color(0.16, 0.13, 0.11), 0.5)
		"white": m = Tex.color_mat(Color(0.95, 0.94, 0.9), 0.6)
		"iron": m = Tex.color_mat(Color(0.07, 0.07, 0.08), 0.4, 0.8)
		"hedge": m = Tex.color_mat(Color(0.16, 0.34, 0.15), 0.95)
		"wood": m = Tex.color_mat(Color(0.38, 0.23, 0.12), 0.6)
		"darkwood": m = Tex.color_mat(Color(0.2, 0.12, 0.07), 0.55)
		"water": m = Tex.color_mat(Color(0.12, 0.5, 0.75, 0.85), 0.03, 0.2)
		"glow": m = Tex.emissive_mat(Color(1.0, 0.82, 0.55), 0.45)
		"orange": m = Tex.color_mat(Color(0.95, 0.45, 0.08), 0.6)
		"sand": m = Tex.color_mat(Color(0.82, 0.72, 0.5), 1.0)
		_: m = Tex.color_mat(Color(1, 0, 1))
	_mats[key] = m
	return m

## Üçgen prizma (beşik çatı): uzunluk boyunca sırt
static func _prism(w, center: Vector3, width: float, height: float, length: float, mat: Material, ridge_along_x: bool) -> void:
	var mi: = MeshInstance3D.new()
	var pm: = PrismMesh.new()
	pm.size = Vector3(width, height, length)
	mi.mesh = pm
	mi.material_override = mat
	mi.position = center
	if ridge_along_x:
		mi.rotation.y = PI * 0.5
	w.geo_root.add_child(mi)

## Pencere: çerçeve + cam + denizlik (+ isteğe bağlı panjur). n: dış normal (±x veya ±z)
static func _window(w, c: Vector3, n: Vector3, ww: float, hh: float, shutters: bool = false, lit: bool = true) -> void:
	var yaw: = 0.0 if absf(n.z) > 0.5 else PI * 0.5
	w.box(Vector3(ww + 0.2, hh + 0.2, 0.08), c + n * 0.03, M("frame"), false, yaw)
	w.box(Vector3(ww, hh, 0.04), c + n * 0.07, M("glow") if lit else M("winglass"), false, yaw)
	w.box(Vector3(0.05, hh, 0.05), c + n * 0.09, M("frame"), false, yaw)
	w.box(Vector3(ww + 0.35, 0.08, 0.22), c + n * 0.1 + Vector3(0, -hh * 0.5 - 0.1, 0), M("white"), false, yaw)
	if shutters:
		var side: = Vector3(-n.z, 0, n.x)
		for s in [-1.0, 1.0]:
			w.box(Vector3(ww * 0.45, hh + 0.1, 0.05), c + n * 0.08 + side * s * (ww * 0.5 + ww * 0.25 + 0.12), Tex.color_mat(Color(0.2, 0.32, 0.22), 0.7), false, yaw)

static func _lamp(w, p: Vector3, arm_dir: Vector3) -> void:
	w.cylinder(0.09, 5.2, p + Vector3(0, 2.6, 0), M("iron"), true)
	w.cylinder(0.16, 0.5, p + Vector3(0, 0.25, 0), M("iron"), false)
	w.box(Vector3(0.08, 0.08, 1.2), p + Vector3(0, 5.1, 0) + arm_dir * 0.55, M("iron"), false, atan2(arm_dir.x, arm_dir.z))
	w.box(Vector3(0.42, 0.16, 0.6), p + Vector3(0, 5.0, 0) + arm_dir * 1.1, M("iron"), false, atan2(arm_dir.x, arm_dir.z))
	w.box(Vector3(0.34, 0.04, 0.5), p + Vector3(0, 4.9, 0) + arm_dir * 1.1, w.bulb_mat, false, atan2(arm_dir.x, arm_dir.z))

## v0.78.0: kulüp tesisi modeli (assets/models/kulup/<ad>.glb); "y_koltuk" malzemesi kulüp rengine boyanır
static func _club_model(w, nm: String, pos: Vector3, yaw: float, col: Color) -> void:
	var src: ArrayMesh = ShopInteriors.glb_mesh("res://assets/models/kulup/%s.glb" % nm)
	if src == null:
		return
	var am: ArrayMesh = src
	for si in src.get_surface_count():
		var mt: Material = src.surface_get_material(si)
		if mt != null and mt.resource_name.get_slice(".", 0) == "y_koltuk":
			am = src.duplicate()
			var m2: = (mt as BaseMaterial3D).duplicate() as BaseMaterial3D
			m2.albedo_color = col
			am.surface_set_material(si, m2)
			break
	var mi: = MeshInstance3D.new()
	mi.mesh = am
	mi.position = w.fp(pos)
	mi.rotation.y = yaw
	mi.visibility_range_end = 90.0
	w.geo_root.add_child(mi)

static func _bench(w, p: Vector3, yaw: float) -> void:
	var f: = Vector3(sin(yaw), 0, cos(yaw))
	w.box(Vector3(1.8, 0.06, 0.45), p + Vector3(0, 0.45, 0), M("wood"), true, yaw)
	w.box(Vector3(1.8, 0.4, 0.06), p + Vector3(0, 0.72, 0) - f * 0.22, M("wood"), false, yaw)
	for s in [-0.8, 0.8]:
		w.box(Vector3(0.06, 0.45, 0.45), p + Vector3(cos(yaw) * s, 0.22, -sin(yaw) * s), M("iron"), false, yaw)

static func _bin(w, p: Vector3) -> void:
	w.cylinder(0.25, 0.85, p + Vector3(0, 0.43, 0), Tex.color_mat(Color(0.2, 0.32, 0.22), 0.6, 0.3), true)
	w.cylinder(0.27, 0.06, p + Vector3(0, 0.88, 0), M("iron"), false)

static func _hedge(w, a: Vector2, b: Vector2, h: float = 1.1) -> void:
	var mid: = (a + b) * 0.5
	var len: = a.distance_to(b)
	if absf(a.x - b.x) > absf(a.y - b.y):
		w.box(Vector3(len, h, 0.7), Vector3(mid.x, h * 0.5, mid.y), M("hedge"), true)
	else:
		w.box(Vector3(0.7, h, len), Vector3(mid.x, h * 0.5, mid.y), M("hedge"), true)

static func _awning(w, x0: float, x1: float, z: float, facing: float, c1: Color, c2: Color, h: float = 3.0) -> void:
	# v0.43.0: eğimli kumaş tente (eskiden üç kat yatay kutu)
	Awning.build(w, x0, x1, z + facing * 0.05, facing, h, 1.5, 0.55, c1, c2, 0.5)

static func _string_lights(w, a: Vector3, b: Vector3, n: int) -> void:
	for k in n + 1:
		var t: = float(k) / n
		var p: = a.lerp(b, t) + Vector3(0, -0.35 * sin(t * PI), 0)
		w.sphere(0.07, p, w.bulb_mat)

# ------------------------------------------------------------------ zemin, yollar, sınır
static func _ground(w) -> void:
	var cs: = CollisionShape3D.new()
	var sh: = BoxShape3D.new()
	sh.size = Vector3(X1 - X0 + 24.0, 1.0, Z1 - Z0 + 24.0)
	cs.shape = sh
	cs.position = Vector3((X0 + X1) * 0.5 - 10.0, -0.5, (Z0 + Z1) * 0.5)
	w._static_body.add_child(cs)
	w.box(Vector3(X1 - X0 + 4.0, 1.0, Z1 - Z0 + 4.0), Vector3((X0 + X1) * 0.5, -0.5, (Z0 + Z1) * 0.5), M("pavement"), false)
	for r in [Rect2(-298, 11.5, 196, 49), Rect2(-298, -189, 196, 177), Rect2(-298, -260, 196, 32)]:
		w.box(Vector3(r.size.x, 0.04, r.size.y), Vector3(r.get_center().x, 0.02, r.get_center().y), w.m_grass, false)

static func _asphalt(w, r: Rect2) -> void:
	w.box(Vector3(r.size.x, 0.06, r.size.y), Vector3(r.get_center().x, 0.03, r.get_center().y), w.m_asphalt, false)
	w.roads.append(r)
	var horizontal: bool = r.size.x > r.size.y
	var line: = Tex.color_mat(Color(0.95, 0.95, 0.9), 0.6)
	var edge: = Tex.color_mat(Color(0.92, 0.92, 0.88), 0.6)
	if horizontal:
		var x: float = r.position.x + 3.0
		while x < r.end.x - 3.0:
			if absf(x + 200.0) > 6.0:
				w.box(Vector3(2.5, 0.02, 0.15), Vector3(x, 0.07, r.get_center().y), line, false)
			x += 6.0
		for zz in [r.position.y + 0.35, r.end.y - 0.35]:
			w.box(Vector3(r.size.x, 0.02, 0.12), Vector3(r.get_center().x, 0.07, zz), edge, false)
		for s in [-1.0, 1.0]:
			var zz: float = r.get_center().y + s * (r.size.y * 0.5 + 1.25)
			w.box(Vector3(r.size.x, 0.1, 2.5), Vector3(r.get_center().x, 0.05, zz), M("pavement"), false)
			w.box(Vector3(r.size.x, 0.14, 0.18), Vector3(r.get_center().x, 0.07, r.get_center().y + s * (r.size.y * 0.5 + 0.09)), w.m_stone, false)
	else:
		var z: float = r.position.y + 3.0
		while z < r.end.y - 3.0:
			w.box(Vector3(0.15, 0.02, 2.5), Vector3(r.get_center().x, 0.07, z), line, false)
			z += 6.0
		for s in [-1.0, 1.0]:
			w.box(Vector3(0.18, 0.14, r.size.y), Vector3(r.get_center().x + s * (r.size.x * 0.5 + 0.09), 0.07, r.get_center().y), w.m_stone, false)

static func _crosswalk(w, c: Vector3, along_x: bool, width: float) -> void:
	var stripe: = Tex.color_mat(Color(0.95, 0.95, 0.92), 0.6)
	var n: = int(width / 1.0)
	for k in n:
		var off: = (k - (n - 1) * 0.5) * 1.0
		if along_x:
			w.box(Vector3(3.0, 0.02, 0.5), c + Vector3(0, 0.075, off), stripe, false)
		else:
			w.box(Vector3(0.5, 0.02, 3.0), c + Vector3(off, 0.075, 0), stripe, false)

static func _roads(w) -> void:
	_asphalt(w, Rect2(-300, -7, 200.5, 14))
	_asphalt(w, Rect2(-300, -207, 200.5, 14))
	_asphalt(w, Rect2(-204, -193, 8, 186))
	_asphalt(w, Rect2(-204, 7, 8, 50))
	_asphalt(w, Rect2(-204, -255, 8, 48))
	_crosswalk(w, Vector3(-209.0, 0, 0), false, 12.0)
	_crosswalk(w, Vector3(-191.0, 0, 0), false, 12.0)
	_crosswalk(w, Vector3(-209.0, 0, -200), false, 12.0)
	_crosswalk(w, Vector3(-191.0, 0, -200), false, 12.0)
	_crosswalk(w, Vector3(-150.0, 0, -200), false, 12.0)
	# yön tabelaları (direkli)
	for t in [["BATI TEPESİ · MALİKANELER →", Vector3(-104.0, 0, -11.0)], ["BULVAR ÇAYHANESİ →", Vector3(-104.0, 0, -211.0)]]:
		var p: Vector3 = t[1]
		w.cylinder(0.08, 3.4, p + Vector3(0, 1.7, 0), M("iron"), true)
		w.box(Vector3(0.08, 0.7, 3.4), p + Vector3(0, 3.0, 0), Tex.color_mat(Color(0.1, 0.32, 0.6), 0.5), false)
		w.label(t[0], p + Vector3(0.06, 3.0, 0), 30, Color(1, 1, 1), PI * 0.5, 2)
	w.label("← MAHALLE", Vector3(-106.0, 3.2, 9.6), 32, Color(1, 0.92, 0.6), PI * 0.5, 8)

static func _boundary(w) -> void:
	var wall: = M("stonewall")
	w.box(Vector3(1.0, 4.2, Z1 - Z0 + 2.0), Vector3(X0 - 0.75, 2.1, (Z0 + Z1) * 0.5), wall)
	w.box(Vector3(X1 - X0 + 1.5, 4.2, 1.0), Vector3((X0 + X1) * 0.5, 2.1, Z1 + 0.5), wall)
	w.box(Vector3(X1 - X0 + 1.5, 4.2, 1.0), Vector3((X0 + X1) * 0.5, 2.1, Z0 - 0.5), wall)
	# sınırın ardında uzak tepeler ve servi sırası (ufuk)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 2424
	var z: = Z0 + 6.0
	while z < Z1:
		w.tree(Vector3(X0 - 6.0, 0, z), rng.randf_range(1.1, 1.6), "servi")
		z += rng.randf_range(7.0, 11.0)
	for k in 7:
		var hz: = Z0 + 20.0 + k * 48.0
		var hill: = MeshInstance3D.new()
		var sm: = SphereMesh.new()
		sm.radius = 40.0
		sm.height = 36.0
		hill.mesh = sm
		hill.material_override = Tex.color_mat(Color(0.32, 0.42, 0.28).lerp(Color(0.45, 0.5, 0.42), rng.randf()), 1.0)
		hill.position = Vector3(X0 - 70.0 - rng.randf() * 30.0, -6.0, hz)
		hill.scale = Vector3(1.0, rng.randf_range(0.6, 1.0), 1.4)
		w.geo_root.add_child(hill)

# ------------------------------------------------------------------ Bulvar Çayhanesi
static func _cayhane(w) -> void:
	var x0: = -172.0
	var x1: = -128.0
	var zf: = -191.0
	var zb: = -163.0
	var cx: = (x0 + x1) * 0.5
	var wall_m: Material = w.m_plaster[0]
	var dark: = M("darkwood")
	var cloth: = Tex.color_mat(Color(0.12, 0.38, 0.18), 0.95)
	var brass: = Tex.color_mat(Color(0.85, 0.65, 0.28), 0.25, 0.9)
	var glass_c: = Tex.color_mat(Color(0.7, 0.22, 0.08, 0.85), 0.1)
	# zemin: parke içeride, taş karo terasta
	w.box(Vector3(x1 - x0, 0.06, zb - zf - 6.0), Vector3(cx, 0.03, zb - (zb - zf - 6.0) * 0.5), M("parquet"), false)
	w.box(Vector3(x1 - x0, 0.06, 6.0), Vector3(cx, 0.03, zf + 3.0), M("tiles"), false)
	# duvarlar: arka + yanlar (sıvalı, taş etekli)
	w.box(Vector3(x1 - x0, 4.6, 0.35), Vector3(cx, 2.3, zb), wall_m)
	w.box(Vector3(x1 - x0, 0.9, 0.4), Vector3(cx, 0.45, zb), M("stonewall"), false)
	for x in [x0, x1]:
		w.box(Vector3(0.35, 4.6, zb - zf - 8.0), Vector3(x, 2.3, zb - (zb - zf - 8.0) * 0.5), wall_m)
		w.box(Vector3(0.4, 0.9, zb - zf - 8.0), Vector3(x, 0.45, zb - (zb - zf - 8.0) * 0.5), M("stonewall"), false)
		for k in 3:
			_window(w, Vector3(x, 2.4, zb - 3.5 - k * 6.0), Vector3(1 if x > cx else -1, 0, 0), 1.4, 1.6, true, true)
	# kiremit beşik çatı (sırt x boyunca), saçak ve ahşap kirişler
	_prism(w, Vector3(cx, 4.6 + 1.6, (zf + zb) * 0.5), zb - zf + 2.6, 3.2, x1 - x0 + 2.0, M("rooftile"), true)
	w.box(Vector3(x1 - x0 + 2.0, 0.25, zb - zf + 2.6), Vector3(cx, 4.55, (zf + zb) * 0.5), dark, false)
	var bx: = x0
	while bx <= x1 + 0.1:
		w.box(Vector3(0.22, 0.3, zb - zf), Vector3(bx, 4.3, (zf + zb) * 0.5), dark, false)
		bx += 4.0
	var px: = x0
	while px <= x1 + 0.1:
		w.box(Vector3(0.4, 4.4, 0.4), Vector3(px, 2.2, zf), dark, true)
		w.box(Vector3(0.6, 0.3, 0.6), Vector3(px, 0.15, zf), M("stonewall"), false)
		px += 11.0
	# sarmaşık saksıları ve ip lambalar
	for k in 5:
		var vx: = x0 + k * 11.0
		w.sphere(0.45, Vector3(vx + 0.6, 0.55, zf - 0.3), M("hedge"))
		w.box(Vector3(0.12, 3.6, 0.12), Vector3(vx + 0.25, 2.3, zf - 0.25), M("hedge"), false)
	for k in 4:
		_string_lights(w, Vector3(x0 + k * 11.0, 4.0, zf - 0.1), Vector3(x0 + (k + 1) * 11.0, 4.0, zf - 0.1), 12)
	# tabela
	w.box(Vector3(18.0, 1.1, 0.2), Vector3(cx, 5.3, zf - 1.2), dark, false)
	w.box(Vector3(18.4, 0.08, 0.25), Vector3(cx, 5.88, zf - 1.2), brass, false)
	w.label("BULVAR ÇAYHANESİ · 1961", Vector3(cx, 5.3, zf - 1.33), 64, Color(1.0, 0.85, 0.45), PI, 10)
	w.label("KUMAR BURADA KONUŞULMAZ, OYNANIR", Vector3(cx, 3.4, zb - 0.2), 30, Color(0.95, 0.85, 0.6), PI, 4)
	# duvar süsleri
	var frame_m: = Tex.color_mat(Color(0.6, 0.45, 0.2), 0.4, 0.6)
	var photo_m: = Tex.color_mat(Color(0.55, 0.48, 0.38), 0.9)
	for k in 7:
		var fx: = x0 + 4.0 + k * 5.5
		if absf(fx - cx) < 3.0:
			continue
		w.box(Vector3(1.0, 1.3, 0.06), Vector3(fx, 2.6, zb - 0.22), frame_m, false)
		w.box(Vector3(0.84, 1.1, 0.02), Vector3(fx, 2.6, zb - 0.26), photo_m, false)
	w.box(Vector3(3.0, 1.5, 0.05), Vector3(cx, 2.4, zb - 0.22), Tex.color_mat(Color(0.75, 0.82, 0.85), 0.05, 0.9), false)
	w.box(Vector3(3.2, 1.7, 0.04), Vector3(cx, 2.4, zb - 0.2), frame_m, false)
	w.box(Vector3(10.0, 0.012, 6.0), Vector3(cx, 0.07, -177.0), Tex.color_mat(Color(0.55, 0.12, 0.1), 0.95), false)
	w.box(Vector3(9.0, 0.013, 5.0), Vector3(cx, 0.075, -177.0), Tex.color_mat(Color(0.75, 0.55, 0.2), 0.95), false)
	w.box(Vector3(2.4, 1.4, 0.1), Vector3(x0 + 0.3, 2.8, -184.0), Tex.color_mat(Color(0.05, 0.05, 0.06), 0.3), false, PI * 0.5)
	w.box(Vector3(2.2, 1.25, 0.02), Vector3(x0 + 0.37, 2.8, -184.0), Tex.emissive_mat(Color(0.2, 0.55, 0.3), 0.8), false, PI * 0.5)
	# tezgâh, semaver, bardak rafı
	w.box(Vector3(6.0, 1.1, 0.8), Vector3(-131.5, 0.55, -166.0), M("wood"))
	w.box(Vector3(6.2, 0.06, 0.9), Vector3(-131.5, 1.12, -166.0), M("stonewall"), false)
	w.cylinder(0.25, 0.6, Vector3(-132.5, 1.45, -166.0), brass)
	w.cylinder(0.12, 0.25, Vector3(-132.5, 1.88, -166.0), brass)
	for k in 8:
		w.cylinder(0.035, 0.09, Vector3(-130.8 + k * 0.17, 1.2, -165.9), glass_c)
	for h in [1.8, 2.4]:
		w.box(Vector3(5.0, 0.05, 0.3), Vector3(-131.5, h, zb - 0.35), M("wood"), false)
		for k in 14:
			w.cylinder(0.035, 0.1, Vector3(-133.6 + k * 0.3, h + 0.08, zb - 0.35), glass_c)
	# kumar masaları
	for ti in CAY_TABLES.size():
		var c: Vector3 = CAY_TABLES[ti]
		w.box(Vector3(1.3, 0.06, 1.3), c + Vector3(0, 0.78, 0), M("wood"), true)
		w.box(Vector3(1.2, 0.012, 1.2), c + Vector3(0, 0.817, 0), cloth, false)
		w.cylinder(0.06, 0.76, c + Vector3(0, 0.38, 0), dark, false)
		w.box(Vector3(0.07, 0.03, 0.1), c + Vector3(0, 0.84, 0), M("white"), false)
		w.box(Vector3(0.012, 1.6, 0.012), c + Vector3(0, 3.5, 0), dark, false)
		w.cylinder(0.3, 0.22, c + Vector3(0, 2.62, 0), Tex.color_mat(Color(0.25, 0.4, 0.25), 0.4), false)
		w.box(Vector3(0.12, 0.06, 0.12), c + Vector3(0, 2.48, 0), w.bulb_mat, false)
		for k in 4:
			var o: Vector3 = SEAT_OFF[k]
			w.box(Vector3(0.48, 0.06, 0.48), c + o + Vector3(0, 0.45, 0), M("wood"), false)
			w.box(Vector3(0.48, 0.6, 0.06) if absf(o.z) > 0.1 else Vector3(0.06, 0.6, 0.48), c + o * 1.28 + Vector3(0, 0.75, 0), M("wood"), false)
			var front: Vector3 = c + o * 0.48
			w.box(Vector3(0.18, 0.006, 0.12), front + Vector3(0, 0.825, 0), Tex.color_mat(Color(0.98, 0.97, 0.94), 0.5), false, randf() * 0.6)
			w.box(Vector3(0.14, 0.04, 0.07), front + (Vector3(0.18, 0.84, 0.0) if absf(o.z) > 0.1 else Vector3(0, 0.84, 0.18)), Tex.color_mat(Color(0.3, 0.55, 0.3), 0.8), false)
			w.cylinder(0.03, 0.08, front + Vector3(-0.15, 0.86, 0.1), glass_c)
	# dış teras masaları
	for tx in [-167.0, -155.5, -133.5]:
		var tp: = Vector3(tx, 0, -188.0)
		w.cylinder(0.42, 0.05, tp + Vector3(0, 0.74, 0), M("wood"), false)
		w.cylinder(0.05, 0.74, tp + Vector3(0, 0.37, 0), dark, true)
		for s in [-0.75, 0.75]:
			w.box(Vector3(0.42, 0.45, 0.42), tp + Vector3(s, 0.225, 0), Tex.color_mat(Color(0.75, 0.6, 0.35), 0.8), true)
		w.cylinder(0.03, 0.08, tp + Vector3(0.1, 0.81, 0), glass_c)
	for k in 4:
		InteriorBuilder.omni(w, Vector3(-165.0 + k * 10.0, 3.8, -175.0), 9.0, 1.0, Color(1.0, 0.85, 0.6))
	for pp in [Vector3(x0 + 1.0, 0, zb - 1.0), Vector3(x1 - 1.0, 0, zb - 1.0)]:
		w.cylinder(0.3, 0.6, pp + Vector3(0, 0.3, 0), Tex.color_mat(Color(0.55, 0.3, 0.18), 0.8))
		w.sphere(0.55, pp + Vector3(0, 1.1, 0), M("hedge"))
	w.building_rects.append(Rect2(x0, zf, x1 - x0, zb - zf))
	w.points["kumar_masa"] = CAY_TABLES[1] + SEAT_OFF[2]
	w.points["cayci_ramiz"] = Vector3(-131.5, 0, -165.0)

# ------------------------------------------------------------------ mülk tabelası
static func _estate_sign(w, signs: Dictionary, id: String, pos: Vector3, yaw: float) -> void:
	var board: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(3.8, 0.85, 0.1)
	board.mesh = bm
	board.material_override = M("darkwood")
	board.position = pos
	board.rotation.y = yaw
	w.geo_root.add_child(board)
	var brim: = MeshInstance3D.new()
	var bm2: = BoxMesh.new()
	bm2.size = Vector3(4.0, 1.0, 0.06)
	brim.mesh = bm2
	brim.material_override = Tex.color_mat(Color(0.8, 0.62, 0.28), 0.3, 0.8)
	brim.position = pos - Basis(Vector3.UP, yaw).z * 0.03
	brim.rotation.y = yaw
	w.geo_root.add_child(brim)
	var e: Dictionary = {}
	for es in ESTATES:
		if es["id"] == id:
			e = es
	var l: Label3D = w.label(str(e.get("ad", id)).to_upper(), pos + Basis(Vector3.UP, yaw).z * 0.07, 26, Color(1, 0.9, 0.6), yaw, 4)
	signs[id] = l

# ------------------------------------------------------------------ malikane
static func _mansion(w, signs: Dictionary, id: String, x0: float, x1: float, z0: float, z1: float, wall_col: Color, house_col: Color) -> void:
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(id)
	var cx: = (x0 + x1) * 0.5
	var gate: = 7.0
	var stone: = M("stonewall")
	var plaster: Material = w.m_plaster[(hash(id) % 6 + 6) % 6]
	# avlu duvarı: taş, üstte ferforje, köşelerde babalar ve fenerler
	for seg in [[x0, cx - gate * 0.5], [cx + gate * 0.5, x1]]:
		w.box(Vector3(seg[1] - seg[0], 1.4, 0.55), Vector3((seg[0] + seg[1]) * 0.5, 0.7, z0), stone)
		w.box(Vector3(seg[1] - seg[0], 0.12, 0.7), Vector3((seg[0] + seg[1]) * 0.5, 1.46, z0), M("white"), false)
		var xx: float = seg[0] + 0.3
		while xx < seg[1] - 0.2:
			w.box(Vector3(0.04, 1.1, 0.04), Vector3(xx, 2.05, z0), M("iron"), false)
			xx += 0.3
		w.box(Vector3(seg[1] - seg[0], 0.05, 0.05), Vector3((seg[0] + seg[1]) * 0.5, 2.58, z0), M("iron"), false)
	w.box(Vector3(x1 - x0, 2.8, 0.55), Vector3(cx, 1.4, z1), stone)
	for x in [x0, x1]:
		w.box(Vector3(0.55, 2.8, z1 - z0), Vector3(x, 1.4, (z0 + z1) * 0.5), stone)
	for p in [Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(cx - gate * 0.5 - 0.5, 0, z0), Vector3(cx + gate * 0.5 + 0.5, 0, z0)]:
		w.box(Vector3(1.0, 3.2, 1.0), p + Vector3(0, 1.6, 0), stone)
		w.box(Vector3(1.2, 0.15, 1.2), p + Vector3(0, 3.25, 0), M("white"), false)
		w.box(Vector3(0.35, 0.5, 0.35), p + Vector3(0, 3.6, 0), M("iron"), false)
		w.box(Vector3(0.25, 0.35, 0.25), p + Vector3(0, 3.6, 0), w.bulb_mat, false)
	# ferforje kapı: v0.27.1 korumalar izin vermeden açılmaz (EstateGuards açıp kapatır)
	var gb: = StaticBody3D.new()
	gb.name = "MalikaneKapi_" + id
	gb.position = Vector3(cx, 0, z0)
	var gcs: = CollisionShape3D.new()
	var gbs: = BoxShape3D.new()
	gbs.size = Vector3(gate, 3.2, 0.5)
	gcs.shape = gbs
	gcs.position = Vector3(0, 1.6, 0)
	gb.add_child(gcs)
	for s in [-1.0, 1.0]:
		var hinge: = Node3D.new()
		hinge.name = "Kanat%d" % (0 if s < 0 else 1)
		hinge.position = Vector3(s * gate * 0.5, 0, 0)
		gb.add_child(hinge)
		var leaf: = MeshInstance3D.new()
		var lm: = BoxMesh.new()
		lm.size = Vector3(gate * 0.5, 2.6, 0.06)
		leaf.mesh = lm
		leaf.material_override = M("iron")
		leaf.position = Vector3(-s * gate * 0.25, 1.3, 0)
		hinge.add_child(leaf)
		for k in 9:
			var bar: = MeshInstance3D.new()
			var bm2: = BoxMesh.new()
			bm2.size = Vector3(0.05, 2.8, 0.1)
			bar.mesh = bm2
			bar.material_override = M("iron")
			bar.position = Vector3(-s * (0.2 + k * (gate * 0.5 - 0.4) / 8.0), 1.4, 0)
			hinge.add_child(bar)
	w.geo_root.add_child(gb)
	w.set_meta("gate_" + id, gb)
	w.box(Vector3(gate + 1.0, 0.25, 0.3), Vector3(cx, 3.4, z0), M("iron"), false)
	_estate_sign(w, signs, id, Vector3(cx, 4.1, z0 - 0.35), PI)
	w.points["estate_" + id] = Vector3(cx, 0, z0 - 1.5)
	# bahçe: çim, taş yol, çit sınırları, çiçek tarhları
	w.box(Vector3(x1 - x0 - 1.0, 0.05, z1 - z0 - 1.0), Vector3(cx, 0.045, (z0 + z1) * 0.5), w.m_grass, false)
	var hz: = z1 - 11.0
	w.box(Vector3(4.0, 0.06, hz - z0 - 8.0), Vector3(cx, 0.07, z0 + (hz - z0 - 8.0) * 0.5 + 0.5), M("pavement"), false)
	_hedge(w, Vector2(x0 + 1.0, z0 + 1.2), Vector2(cx - gate * 0.5 - 1.0, z0 + 1.2), 0.9)
	_hedge(w, Vector2(cx + gate * 0.5 + 1.0, z0 + 1.2), Vector2(x1 - 1.0, z0 + 1.2), 0.9)
	for s in [-1.0, 1.0]:
		w.flower_bed(Vector3(cx + s * 4.0, 0, z0 + 6.0), 2.0, 5.0)
	# havuz (karolu kenar) ve şezlonglar, şemsiye
	var pw: = (x1 - x0) * 0.26
	var pc: = Vector3(x0 + pw * 0.5 + 2.5, 0, z0 + 10.0)
	w.box(Vector3(pw + 2.0, 0.08, 10.0), pc + Vector3(0, 0.05, 0), M("tiles"), false)
	w.box(Vector3(pw, 0.25, 7.5), pc + Vector3(0, 0.13, 0), M("white"))
	w.box(Vector3(pw - 0.5, 0.05, 7.0), pc + Vector3(0, 0.27, 0), M("water"), false)
	for k in 2:
		var lp: = pc + Vector3(pw * 0.5 + 1.8, 0, -1.5 + k * 3.0)
		w.box(Vector3(0.7, 0.3, 1.9), lp + Vector3(0, 0.3, 0), M("white"), false)
		w.box(Vector3(0.7, 0.5, 0.1), lp + Vector3(0, 0.6, -0.9), M("white"), false)
	w.cylinder(0.04, 2.4, pc + Vector3(pw * 0.5 + 1.8, 1.2, 0), M("iron"), false)
	w.cylinder(1.3, 0.12, pc + Vector3(pw * 0.5 + 1.8, 2.4, 0), Tex.color_mat(Color(0.92, 0.88, 0.75), 0.8), false)
	# giriş yolunda havuzlu çeşme ve lüks araba
	var fc: = Vector3(cx, 0, hz - 10.0)
	w.cylinder(1.6, 0.5, fc + Vector3(0, 0.25, 0), M("stonewall"))
	w.cylinder(1.45, 0.05, fc + Vector3(0, 0.48, 0), M("water"), false)
	w.cylinder(0.25, 1.4, fc + Vector3(0, 1.0, 0), M("white"), false)
	w.cylinder(0.6, 0.12, fc + Vector3(0, 1.7, 0), M("white"), false)
	_car(w, Vector3(cx + 4.5, 0, hz - 9.0), 0.2, Color(0.05, 0.05, 0.06) if rng.randf() < 0.5 else Color(0.85, 0.85, 0.88))
	# villa: iki kat, taş zemin kat bandı, sıvalı üst, kiremit beşik çatı, bacalar
	var hw: = (x1 - x0) * 0.66
	var hd: = 12.0
	var front: = hz - hd * 0.5
	w.box(Vector3(hw, 3.6, hd), Vector3(cx, 1.8, hz), plaster)
	w.box(Vector3(hw + 0.2, 1.0, hd + 0.2), Vector3(cx, 0.5, hz), stone, false)
	w.box(Vector3(hw - 4.0, 3.4, hd - 1.5), Vector3(cx, 5.3, hz + 0.25), plaster)
	w.box(Vector3(hw + 0.4, 0.3, hd + 0.4), Vector3(cx, 3.65, hz), M("white"), false)
	w.box(Vector3(hw - 3.6, 0.25, hd - 1.1), Vector3(cx, 7.05, hz + 0.25), M("white"), false)
	_prism(w, Vector3(cx, 7.2 + 1.3, hz + 0.25), hd - 0.6, 2.6, hw - 3.0, M("rooftile"), true)
	for s in [-1.0, 1.0]:
		_prism(w, Vector3(cx + s * (hw * 0.5 - 1.0), 3.8 + 0.6, hz), hd + 0.3, 1.2, 2.4, M("rooftile"), false)
		w.box(Vector3(0.8, 2.0, 0.8), Vector3(cx + s * (hw * 0.5 - 4.0), 8.6, hz + 2.5), M("brick"))
	# giriş: sütunlu revak, merdiven, kapı, balkon korkuluğu
	for k in 4:
		var colx: = cx - 4.5 + k * 3.0
		w.cylinder(0.32, 3.4, Vector3(colx, 1.9, front - 1.8), M("white"), true)
		w.box(Vector3(0.8, 0.25, 0.8), Vector3(colx, 0.32, front - 1.8), M("white"), false)
		w.box(Vector3(0.8, 0.25, 0.8), Vector3(colx, 3.58, front - 1.8), M("white"), false)
	w.box(Vector3(11.0, 0.35, 3.6), Vector3(cx, 3.85, front - 1.6), M("white"), false)
	for k in 3:
		w.box(Vector3(6.0 - k * 0.6, 0.15, 0.5), Vector3(cx, 0.08 + k * 0.15, front - 3.3 + k * 0.45), M("white"), false)
	var bx: = cx - 5.3
	while bx < cx + 5.4:
		w.cylinder(0.05, 0.9, Vector3(bx, 4.45, front - 3.3), M("white"), false)
		bx += 0.35
	w.box(Vector3(11.0, 0.1, 0.15), Vector3(cx, 4.95, front - 3.3), M("white"), false)
	w.box(Vector3(2.2, 2.9, 0.12), Vector3(cx, 1.45, front - 0.02), M("darkwood"), false)
	w.box(Vector3(2.6, 3.2, 0.06), Vector3(cx, 1.6, front + 0.02), M("white"), false)
	w.sphere(0.06, Vector3(cx + 0.7, 1.4, front - 0.1), Tex.color_mat(Color(0.85, 0.65, 0.28), 0.25, 0.9))
	# pencereler (panjurlu)
	for fl in 2:
		var span: float = hw - (0.0 if fl == 0 else 4.0)
		var nwin: = 6 if fl == 0 else 5
		for k in nwin:
			var wx: = cx - span * 0.5 + (k + 0.5) * span / nwin
			if fl == 0 and absf(wx - cx) < 2.0:
				continue
			var wz: float = front if fl == 0 else front + 0.75
			_window(w, Vector3(wx, 2.0 + fl * 3.45, wz), Vector3(0, 0, -1), 1.2, 1.7, true, true)
	for s in [-1.0, 1.0]:
		for k in 3:
			_window(w, Vector3(cx + s * hw * 0.5, 2.0, hz - 3.5 + k * 3.5), Vector3(s, 0, 0), 1.2, 1.7, true, true)
	w.building_rects.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	# ağaçlar: servi sırası arka duvarda, meyve ağaçları yanlarda
	var tz: = z0 + 16.0   # v0.26: ön sağ köşede garaj var
	while tz < z1 - 2.0:
		w.tree(Vector3(x1 - 2.0, 0, tz), rng.randf_range(0.9, 1.2), "servi")
		tz += 4.5
	for k in 3:
		w.tree(Vector3(x0 + 3.0 + k * 3.5, 0, z1 - 3.0), rng.randf_range(0.8, 1.1), ["kiraz", "ihlamur", "cinar"][k])
	for s in [-1.0, 1.0]:
		w.cylinder(0.06, 2.6, Vector3(cx + s * 2.6, 1.3, z0 + 4.0), M("iron"), false)
		w.sphere(0.22, Vector3(cx + s * 2.6, 2.7, z0 + 4.0), w.bulb_mat)
	InteriorBuilder.omni(w, Vector3(cx, 3.0, front - 2.5), 9.0, 0.8, Color(1.0, 0.85, 0.6))
	_mansion_extras(w, id, x0, x1, z0, z1, cx, gate, hz, hw, pw, pc, rng)

## v0.26: malikânelere gerçekçi detaylar ve koruma noktaları:
## kapıda koruma kulübesi, interkom, kameralar, projektörler, garaj + iki gerçek model lüks araç,
## havuz merdiveni, havuz içi ışıklar, tramplen, jakuzi, çardak, mangal köşesi, uydu çanağı.
static func _mansion_extras(w, id: String, x0: float, x1: float, z0: float, z1: float, cx: float, gate: float, hz: float, hw: float, pw: float, pc: Vector3, rng: RandomNumberGenerator) -> void:
	var white: Material = M("white")
	var iron: Material = M("iron")
	var dark := Tex.color_mat(Color(0.1, 0.1, 0.11), 0.5)
	# koruma kulübesi (kapının sağında, içeride)
	var bp := Vector3(cx + gate * 0.5 + 2.4, 0, z0 + 2.6)
	w.box(Vector3(2.2, 2.5, 2.2), bp + Vector3(0, 1.25, 0), white)
	w.box(Vector3(2.24, 0.9, 2.24), bp + Vector3(0, 1.65, 0), Tex.color_mat(Color(0.2, 0.3, 0.4, 0.7), 0.05, 0.4), false)
	w.box(Vector3(2.6, 0.2, 2.6), bp + Vector3(0, 2.6, 0), dark, false)
	w.label("GÜVENLİK", bp + Vector3(0, 2.25, -1.13), 22, Color(0.1, 0.1, 0.12), PI, 2)
	# interkom ve uyarı tabelası (kapı dışı)
	w.box(Vector3(0.3, 0.45, 0.1), Vector3(cx - gate * 0.5 - 1.1, 1.4, z0 - 0.35), dark, false)
	w.box(Vector3(0.16, 0.1, 0.02), Vector3(cx - gate * 0.5 - 1.1, 1.5, z0 - 0.41), Tex.emissive_mat(Color(0.3, 0.8, 1.0), 1.2), false)
	w.box(Vector3(1.0, 0.5, 0.04), Vector3(cx + gate * 0.5 + 1.2, 2.2, z0 - 0.34), Tex.color_mat(Color(0.95, 0.8, 0.1), 0.5), false)
	w.label("DİKKAT · KAMERA VE KORUMA", Vector3(cx + gate * 0.5 + 1.2, 2.2, z0 - 0.37), 16, Color(0.05, 0.05, 0.05), PI, 0)
	# köşe kameraları ve projektörler
	for cp in [Vector3(x0 + 0.3, 3.6, z0 + 0.3), Vector3(x1 - 0.3, 3.6, z0 + 0.3), Vector3(x0 + 0.3, 3.0, z1 - 0.3), Vector3(x1 - 0.3, 3.0, z1 - 0.3)]:
		w.box(Vector3(0.18, 0.16, 0.36), cp + Vector3(0, 0.25, 0), Tex.color_mat(Color(0.92, 0.92, 0.92), 0.4), false)
		w.sphere(0.04, cp + Vector3(0, 0.23, 0.19), Tex.emissive_mat(Color(1.0, 0.1, 0.1), 2.0))
		w.box(Vector3(0.4, 0.25, 0.15), cp + Vector3(0, -0.2, 0), Tex.emissive_mat(Color(1.0, 0.97, 0.9), 1.2), false)
	# garaj (sağ ön) ve önünde lüks araç
	var gx := x1 - 5.0
	var gz := z0 + 9.0
	w.box(Vector3(7.5, 3.2, 6.5), Vector3(gx, 1.6, gz + 1.5), M("stonewall"))
	w.box(Vector3(7.9, 0.25, 6.9), Vector3(gx, 3.3, gz + 1.5), dark, false)
	w.box(Vector3(5.6, 2.5, 0.06), Vector3(gx, 1.3, gz - 1.78), Tex.color_mat(Color(0.75, 0.76, 0.78), 0.35, 0.6), false)
	for k in 10:
		w.box(Vector3(5.6, 0.02, 0.07), Vector3(gx, 0.15 + k * 0.25, gz - 1.82), dark, false)
	var lux: Array = [["mrc_c63", Color(0.08, 0.08, 0.09)], ["rongo_x90", Color(0.9, 0.9, 0.9)], ["toro", Color(0.95, 0.5, 0.02)], ["rapida", Color(0.75, 0.03, 0.03)], ["auda_rs6", Color(0.2, 0.22, 0.26)]]
	var c1: Array = lux[rng.randi() % lux.size()]
	var c2: Array = lux[(rng.randi() + 2) % lux.size()]
	var GB = load("res://scripts/world/gallery_builder.gd")
	GB.car_display(w, c1[0], Vector3(gx, 0.05, gz - 4.2), c1[1], PI)
	GB.car_display(w, c2[0], Vector3(cx - 4.5, 0.05, hz - 9.0), c2[1], -0.2)
	w.building_rects.append(Rect2(gx - 3.75, gz - 1.75, 7.5, 6.5))
	# havuz: merdiven, havuz içi ışıklar, tramplen
	var pz0 := pc.z - 3.75
	for s in [-0.25, 0.25]:
		w.box(Vector3(0.05, 0.9, 0.05), Vector3(pc.x + pw * 0.5 - 0.4 + s, 0.6, pz0 + 0.15), Tex.color_mat(Color(0.85, 0.86, 0.88), 0.15, 0.95), false)
	for k in 4:
		var lx: float = pc.x - pw * 0.5 + 0.3 + k * (pw - 0.6) / 3.0
		w.sphere(0.07, Vector3(lx, 0.2, pc.z + 3.5), Tex.emissive_mat(Color(0.6, 0.9, 1.0), 2.5))
	w.box(Vector3(0.6, 0.08, 2.0), Vector3(pc.x, 0.5, pc.z + 4.3), white, false)
	w.box(Vector3(0.6, 0.4, 0.4), Vector3(pc.x, 0.25, pc.z + 5.0), white, false)
	# jakuzi
	var jc := Vector3(pc.x, 0, pc.z + 7.5)
	w.cylinder(1.3, 0.6, jc + Vector3(0, 0.3, 0), M("tiles"))
	w.cylinder(1.1, 0.05, jc + Vector3(0, 0.58, 0), Tex.emissive_mat(Color(0.3, 0.75, 0.95), 0.8), false)
	# çardak ve mangal (sol arka)
	var gp := Vector3(x0 + 3.2, 0, hz - 1.0)
	for dx in [-1.4, 1.4]:
		for dz in [-1.4, 1.4]:
			w.box(Vector3(0.14, 2.6, 0.14), gp + Vector3(dx, 1.3, dz), M("darkwood"), false)
	w.box(Vector3(3.4, 0.15, 3.4), gp + Vector3(0, 2.65, 0), M("darkwood"), false)
	w.box(Vector3(1.4, 0.06, 0.8), gp + Vector3(0, 0.75, 0), M("darkwood"), false)
	w.box(Vector3(1.2, 0.9, 0.6), gp + Vector3(0, 0.45, 3.2), M("brick"))
	w.box(Vector3(1.0, 0.05, 0.45), gp + Vector3(0, 0.92, 3.2), iron, false)
	w.cylinder(0.12, 1.2, gp + Vector3(0.45, 1.5, 3.4), iron, false)
	# uydu çanağı
	w.cylinder(0.6, 0.1, Vector3(cx + hw * 0.25, 7.6, hz + 3.0), Tex.color_mat(Color(0.9, 0.9, 0.92), 0.4), false)
	# koruma noktaları (çalışma anında EstateGuards doldurur)
	w.points["guards_" + id] = {"posts": [[Vector3(cx - gate * 0.5 - 0.9, 0, z0 + 1.4), PI], [Vector3(cx + gate * 0.5 + 0.9, 0, z0 + 1.4), PI],
		[Vector3(cx, 0, hz - 7.5), PI]],
		"route": [Vector3(x0 + 2.5, 0, z0 + 18.0), Vector3(x0 + 2.5, 0, z1 - 3.0), Vector3(x1 - 2.5, 0, z1 - 3.0), Vector3(x1 - 2.5, 0, z0 + 14.0)]}

# ------------------------------------------------------------------ ev
static func _house(w, signs: Dictionary, id: String, x0: float, x1: float, zf: float, depth: float, facing: float, _col: Color) -> void:
	# facing -1: cephe -z'ye bakar ; +1: cephe +z'ye bakar. Bina cepheden 3 m geride (ön bahçe).
	var cx: = (x0 + x1) * 0.5
	var fz: = zf - facing * 3.0
	var variant: = (hash(id) % 6 + 6) % 6
	w.apartment(x0 + 1.0, x1 - 1.0, fz, depth - 3.0, 2, facing, variant)
	var back: = fz - facing * (depth - 3.0)
	_prism(w, Vector3(cx, 6.0 + 1.1, (fz + back) * 0.5), depth - 2.4, 2.2, x1 - x0 - 1.4, M("rooftile"), true)
	# ön bahçe: alçak duvar + demir parmaklık, çiçek tarhı, bahçe kapısı
	var gz: = zf - facing * 0.3
	for seg in [[x0 + 0.3, cx - 0.9], [cx + 0.9, x1 - 0.3]]:
		w.box(Vector3(seg[1] - seg[0], 0.6, 0.3), Vector3((seg[0] + seg[1]) * 0.5, 0.3, gz), M("stonewall"))
		var xx: float = seg[0] + 0.25
		while xx < seg[1]:
			w.box(Vector3(0.035, 0.7, 0.035), Vector3(xx, 0.95, gz), M("iron"), false)
			xx += 0.25
	w.box(Vector3(x1 - x0 - 1.0, 0.04, 2.4), Vector3(cx, 0.05, zf - facing * 1.7), w.m_grass, false)
	w.flower_bed(Vector3(cx - 4.5, 0, zf - facing * 1.7), 3.0, 1.2)
	w.flower_bed(Vector3(cx + 4.5, 0, zf - facing * 1.7), 3.0, 1.2)
	w.box(Vector3(1.6, 0.05, 2.6), Vector3(cx, 0.07, zf - facing * 1.7), M("pavement"), false)
	w.bush(Vector3(x0 + 1.2, 0, zf - facing * 2.4), 0.8)
	w.bush(Vector3(x1 - 1.2, 0, zf - facing * 2.4), 0.8)
	var yaw: = PI if facing < 0 else 0.0
	_estate_sign(w, signs, id, Vector3(cx + 3.2, 1.6, gz + facing * 0.2), yaw)
	w.points["estate_" + id] = Vector3(cx, 0, zf + facing * 1.0)

# ------------------------------------------------------------------ oto galeri
## v0.63.0: park etmiş araçlar artık kutu değil, oyundaki gerçek araç modelleri (tekerlekleri yere basar).
## Eskiden gövde kutusu yerden 30 cm yüksekte ve tekerlekler gövdenin altında kaldığından araçlar havada duruyor gibiydi.
const PARKED_MODELS: = ["anka", "bavyera", "volk_gti", "tofik", "minik", "ceylan", "doruk", "kartal", "pirpir", "atlas"]
static func _car(w, p: Vector3, yaw: float, col: Color) -> void:
	var k: = absi(int(p.x * 7.0 + p.z * 13.0)) % PARKED_MODELS.size()
	load("res://scripts/world/gallery_builder.gd").car_display(w, PARKED_MODELS[k], p, col, yaw + PI)

static func _gallery(w, signs: Dictionary, id: String, x0: float, x1: float, zf: float, accent: Color) -> void:
	var cx: = (x0 + x1) * 0.5
	var depth: = 24.0
	var back: = zf - depth
	var acc: = Tex.color_mat(accent, 0.4)
	var sz: = zf - 9.0
	# showroom: karo zemin, beton arka/yan, cam cephe (kayıtlı direkler), çatı ve ışık bandı
	w.box(Vector3(x1 - x0, 0.06, sz - back), Vector3(cx, 0.03, (sz + back) * 0.5), M("tiles"), false)
	w.box(Vector3(x1 - x0, 0.06, zf - sz), Vector3(cx, 0.03, (zf + sz) * 0.5), M("concrete"), false)
	w.box(Vector3(x1 - x0, 6.0, 0.3), Vector3(cx, 3.0, back), M("concrete"))
	for x in [x0, x1]:
		w.box(Vector3(0.3, 6.0, sz - back), Vector3(x, 3.0, (sz + back) * 0.5), M("concrete"))
	w.box(Vector3(x1 - x0, 5.0, 0.05), Vector3(cx, 2.5, sz), M("winglass"))
	var mx: = x0
	while mx <= x1 + 0.1:
		w.box(Vector3(0.18, 5.4, 0.25), Vector3(mx, 2.7, sz), M("iron"), true)
		mx += (x1 - x0) / 6.0
	w.box(Vector3(x1 - x0 + 0.8, 0.7, sz - back + 0.8), Vector3(cx, 6.25, (sz + back) * 0.5), M("iron"), false)
	w.box(Vector3(x1 - x0 + 0.8, 1.4, 0.3), Vector3(cx, 5.6, sz + 0.25), acc, false)
	w.box(Vector3(x1 - x0 + 0.8, 0.08, 0.32), Vector3(cx, 4.88, sz + 0.25), Tex.emissive_mat(Color(1, 1, 1), 0.6), false)
	var e: Dictionary = {}
	for es in ESTATES:
		if es["id"] == id:
			e = es
	w.label(str(e.get("ad", id)).to_upper(), Vector3(cx, 5.6, sz + 0.42), 60, Color(1, 1, 1), 0.0, 8)
	# içeride logo duvarı, satış masası, tavan spotları
	w.box(Vector3(8.0, 2.4, 0.1), Vector3(cx, 3.2, back + 0.25), acc, false)
	w.label(str(e.get("ad", id)).to_upper(), Vector3(cx, 3.2, back + 0.32), 46, Color(1, 1, 1), 0.0, 4)
	w.box(Vector3(3.0, 1.0, 0.8), Vector3(x1 - 4.0, 0.5, back + 3.0), M("white"))
	w.box(Vector3(3.2, 0.06, 1.0), Vector3(x1 - 4.0, 1.03, back + 3.0), M("iron"), false)
	for k in 5:
		w.box(Vector3(0.3, 0.1, 0.3), Vector3(x0 + 4.0 + k * (x1 - x0 - 8.0) / 4.0, 5.85, back + 8.0), Tex.emissive_mat(Color(1, 0.97, 0.9), 1.2), false)
	InteriorBuilder.omni(w, Vector3(cx, 4.5, back + 8.0), 16.0, 1.4, Color(1.0, 0.97, 0.9))
	# arabalar: vitrinde dönerli platform, önde sıra; ön camlarında fiyat kartı
	var cols: = [Color(0.85, 0.1, 0.1), Color(0.06, 0.06, 0.07), Color(0.92, 0.92, 0.9), Color(0.15, 0.25, 0.6), Color(0.6, 0.6, 0.62), Color(0.15, 0.4, 0.25)]
	for k in 3:
		var pp: = Vector3(x0 + 7.0 + k * (x1 - x0 - 14.0) * 0.5, 0, back + 8.5)
		w.cylinder(2.8, 0.15, pp + Vector3(0, 0.08, 0), M("white"), false)
		_car(w, pp + Vector3(0, 0.15, 0), 0.5 - k * 0.5, cols[k])
	for k in 4:
		var op: = Vector3(x0 + 5.0 + k * (x1 - x0 - 10.0) / 3.0, 0, zf - 4.5)
		_car(w, op, PI, cols[(k + 3) % cols.size()])
		w.box(Vector3(0.5, 0.35, 0.02), op + Vector3(0.3, 1.25, -1.05), Tex.color_mat(Color(1, 0.9, 0.1), 0.6), false)
	# bayrak direkleri ve flama ipleri
	for x in [x0 + 1.0, x1 - 1.0]:
		w.cylinder(0.07, 8.0, Vector3(x, 4.0, zf - 0.8), M("white"), false)
		w.box(Vector3(1.6, 1.0, 0.03), Vector3(x + (0.8 if x < cx else -0.8), 7.3, zf - 0.8), acc, false)
	var tri_cols: = [accent, Color(1, 1, 1), Color(0.15, 0.15, 0.15)]
	for k in 24:
		var t: = (k + 0.5) / 24.0
		var p: = Vector3(lerp(x0 + 1.0, x1 - 1.0, t), 6.6 - 0.8 * sin(t * PI), zf - 0.8)
		w.box(Vector3(0.45, 0.4, 0.02), p, Tex.color_mat(tri_cols[k % 3], 0.7), false, 0.0)
	_estate_sign(w, signs, id, Vector3(cx, 2.9, zf - 0.4), 0.0)
	w.points["estate_" + id] = Vector3(cx, 0, zf + 1.0)
	w.building_rects.append(Rect2(x0, back, x1 - x0, sz - back))

# ------------------------------------------------------------------ arsa (inşaat alanı)
static func _arsa(w, signs: Dictionary, id: String, r: Rect2) -> void:
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(id)
	w.box(Vector3(r.size.x, 0.05, r.size.y), Vector3(r.get_center().x, 0.05, r.get_center().y), M("dirt"), false)
	# şantiye paneli çit (sac, alt kısım) + direkler
	var panel: = Tex.color_mat(Color(0.18, 0.32, 0.6), 0.6, 0.3)
	var corners: = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		var mid: = (a + b) * 0.5
		var len: = a.distance_to(b)
		var along_x: = absf(a.x - b.x) > 0.1
		if i == 2:
			# yol tarafı: ortada giriş boşluğu
			var half: = len * 0.5 - 4.0
			for s in [-1.0, 1.0]:
				var c: = mid + Vector2(s * (4.0 + half * 0.5), 0)
				w.box(Vector3(half, 2.2, 0.08), Vector3(c.x, 1.1, c.y), panel, true)
			continue
		w.box(Vector3(len, 2.2, 0.08) if along_x else Vector3(0.08, 2.2, len), Vector3(mid.x, 1.1, mid.y), panel, true)
		var n: = int(len / 3.0)
		for k in n + 1:
			var p: = a.lerp(b, float(k) / maxf(1.0, n))
			w.box(Vector3(0.1, 2.4, 0.1), Vector3(p.x, 1.2, p.y), M("iron"), false)
	w.label("İNŞAAT ALANI · GİRMEK YASAKTIR", Vector3(r.get_center().x - 14.0, 1.6, r.end.y + 0.06), 28, Color(1, 1, 1), 0.0, 3)
	# kum ve mıcır yığınları
	for k in 3:
		var hp: = Vector3(r.position.x + 6.0 + k * 7.0, 0, r.position.y + 7.0)
		var mi: = MeshInstance3D.new()
		var sm: = SphereMesh.new()
		sm.radius = 2.2
		sm.height = 2.4
		mi.mesh = sm
		mi.material_override = M("sand") if k != 1 else Tex.color_mat(Color(0.55, 0.55, 0.55), 1.0)
		mi.position = hp
		mi.scale = Vector3(1.0, 0.55, 1.0)
		w.geo_root.add_child(mi)
	# tuğla paletleri, beton mikseri, şantiye konteyneri, koniler, iskele
	for k in 4:
		var bp: = Vector3(r.end.x - 6.0, 0, r.position.y + 5.0 + k * 2.4)
		w.box(Vector3(1.2, 0.12, 1.0), bp + Vector3(0, 0.06, 0), M("wood"), false)
		w.box(Vector3(1.1, 0.8, 0.9), bp + Vector3(0, 0.52, 0), M("brick"), true)
	var mx: = Vector3(r.get_center().x + 6.0, 0, r.get_center().y)
	w.box(Vector3(1.8, 0.6, 3.2), mx + Vector3(0, 0.5, 0), Tex.color_mat(Color(0.9, 0.65, 0.1), 0.6), true)
	w.cylinder(0.85, 1.6, mx + Vector3(0, 1.6, -0.3), Tex.color_mat(Color(0.85, 0.85, 0.82), 0.5, 0.4), false)
	w.cylinder(0.4, 0.5, mx + Vector3(0, 2.6, -0.3), Tex.color_mat(Color(0.85, 0.85, 0.82), 0.5, 0.4), false)
	var ct: = Vector3(r.position.x + 5.0, 0, r.end.y - 5.0)
	w.box(Vector3(6.0, 2.6, 2.5), ct + Vector3(0, 1.3, 0), Tex.color_mat(Color(0.85, 0.85, 0.82), 0.6, 0.2), true)
	w.box(Vector3(1.4, 0.9, 0.05), ct + Vector3(-1.0, 1.6, 1.27), M("winglass"), false)
	w.box(Vector3(0.9, 2.0, 0.05), ct + Vector3(1.8, 1.0, 1.27), M("iron"), false)
	w.label("ŞANTİYE ŞEFLİĞİ", ct + Vector3(0, 2.3, 1.29), 22, Color(0.1, 0.1, 0.1), 0.0, 0)
	for k in 6:
		var cp: = Vector3(r.get_center().x - 10.0 + k * 1.6, 0, r.end.y - 2.0)
		w.cylinder(0.18, 0.7, cp + Vector3(0, 0.35, 0), M("orange"), false)
		w.cylinder(0.12, 0.1, cp + Vector3(0, 0.45, 0), M("white"), false)
	# v0.27.3: inşaat çalışma anında ilerler (ArsaBuilds: gün 1 temel → gün 10 bitmiş bina, işçiler)
	var fd: = Vector3(r.get_center().x - 8.0, 0, r.get_center().y + 4.0)
	var sites: Array = w.get_meta("arsa_sites") if w.has_meta("arsa_sites") else []
	sites.append({"id": id, "base": fd, "rect": r})
	w.set_meta("arsa_sites", sites)
	# tabela (yol tarafı)
	var sp: = Vector3(r.get_center().x + 9.0, 0, r.end.y + 0.6)
	w.box(Vector3(0.15, 3.0, 0.15), sp + Vector3(-1.7, 1.5, 0), M("iron"), false)
	w.box(Vector3(0.15, 3.0, 0.15), sp + Vector3(1.7, 1.5, 0), M("iron"), false)
	_estate_sign(w, signs, id, sp + Vector3(0, 2.6, 0.1), 0.0)
	w.points["estate_" + id] = sp + Vector3(0, 0, 1.5)

# ------------------------------------------------------------------ Bulvar'ın güneyi: apartmanlar ve dükkânlar
static func _shops_south(w) -> void:
	var names: = ["BULVAR KUYUMCUSU", "KİRALIK", "KÖFTECİ HAMDİ", "DEVREN KİRALIK", "SATILIK", "NOTER", "PASTANE ÇINAR"]   # v0.36.0: tekel, berber, kıraathane kopyaları kaldırıldı
	var aw: = [[Color(0.75, 0.1, 0.1), Color(0.95, 0.92, 0.85)], [Color(0.1, 0.35, 0.2), Color(0.95, 0.92, 0.85)], [Color(0.85, 0.5, 0.1), Color(0.95, 0.92, 0.85)],
		[Color(0.15, 0.3, 0.6), Color(0.95, 0.92, 0.85)], [Color(0.45, 0.15, 0.3), Color(0.95, 0.92, 0.85)], [Color(0.3, 0.3, 0.32), Color(0.85, 0.85, 0.85)], [Color(0.85, 0.35, 0.45), Color(0.98, 0.95, 0.9)]]
	var xs: = [[-298.0, -276.0], [-274.0, -252.0], [-250.0, -228.0], [-226.0, -208.0], [-192.0, -170.0], [-168.0, -146.0], [-144.0, -120.0]]
	for k in xs.size():
		var x0: float = xs[k][0]
		var x1: float = xs[k][1]
		var zf: = -211.0
		ShopInteriors.build_street(w, x0 + 0.5, x1 - 0.5, zf, 1.0, names[k], aw[k][0])   # v0.27.6: bağımsız dükkân
		# kaldırım masaları ve saksılar
		if k == 2 or k == 4 or k == 6:
			for t in 2:
				var tp: = Vector3(x0 + 5.0 + t * 8.0, 0, zf + 1.4)
				w.cylinder(0.35, 0.05, tp + Vector3(0, 0.74, 0), M("white"), false)
				w.cylinder(0.04, 0.74, tp + Vector3(0, 0.37, 0), M("iron"), false)
		w.cylinder(0.3, 0.6, Vector3(x1 - 1.2, 0.3, zf + 0.8), Tex.color_mat(Color(0.55, 0.3, 0.18), 0.8))
		w.sphere(0.5, Vector3(x1 - 1.2, 1.0, zf + 0.8), M("hedge"))

# ------------------------------------------------------------------ yeşillik ve sokak mobilyası
static func _greenery(w) -> void:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 777
	# kuzey-güney bulvarı: çift sıra ıhlamur
	var z: = -16.0
	while z > -186.0:
		w.tree(Vector3(-208.6, 0, z), rng.randf_range(0.9, 1.15), "ihlamur")
		w.tree(Vector3(-191.4, 0, z), rng.randf_range(0.9, 1.15), "ihlamur")
		z -= 12.0
	# Bulvar kaldırımı: çınarlar (çayhane önü hariç)
	var x: = -292.0
	while x < -105.0:
		if absf(x + 200.0) > 8.0 and (x < -175.0 or x > -125.0):
			w.tree(Vector3(x, 0, -188.6), rng.randf_range(0.9, 1.2), "cinar")
		x += 14.0
	# sokak lambaları, banklar, çöp kutuları
	x = -290.0
	while x < -105.0:
		if absf(x + 200.0) > 10.0:
			_lamp(w, Vector3(x, 0, -9.6), Vector3(0, 0, 1))
			_lamp(w, Vector3(x, 0, -190.4), Vector3(0, 0, -1))
		x += 24.0
	for p in [Vector3(-180.0, 0, -9.8), Vector3(-230.0, 0, -9.8), Vector3(-270.0, 0, -190.2), Vector3(-185.0, 0, -190.2), Vector3(-120.0, 0, -190.2)]:
		_bench(w, p, PI if p.z > -100.0 else 0.0)
		_bin(w, p + Vector3(1.6, 0, 0))
	# orta bant parkı: çimen, patika, çiçek tarhları, banklar
	for pc in [Vector3(-160.0, 0, -150.0), Vector3(-240.0, 0, -56.0), Vector3(-160.0, 0, -56.0)]:
		w.box(Vector3(2.0, 0.05, 30.0), pc + Vector3(0, 0.07, 0), M("pavement"), false)
		w.box(Vector3(30.0, 0.05, 2.0), pc + Vector3(0, 0.07, 0), M("pavement"), false)
		w.cylinder(2.0, 0.4, pc + Vector3(0, 0.2, 0), M("stonewall"))
		w.cylinder(1.8, 0.05, pc + Vector3(0, 0.38, 0), M("water"), false)
		for k in 4:
			var a: = k * PI * 0.5 + PI * 0.25
			w.flower_bed(pc + Vector3(cos(a), 0, sin(a)) * 6.0, 3.0, 3.0)
			w.tree(pc + Vector3(cos(a), 0, sin(a)) * 11.0, rng.randf_range(0.9, 1.2))
			_bench(w, pc + Vector3(cos(a + PI * 0.25), 0, sin(a + PI * 0.25)) * 3.4, a + PI * 0.25 + PI)
	# çalı ve ağaç serpiştirme (boş çimen alanlarına)
	for k in 40:
		var p: = Vector3(rng.randf_range(-296.0, -104.0), 0, rng.randf_range(-186.0, -40.0))
		var blocked: = false
		for r in [Rect2(-190, -114, 64, 44), Rect2(-286, -114, 70, 44), Rect2(-286, -178, 70, 44), Rect2(-212, -190, 24, 180), Rect2(-176, -192, 52, 31)]:
			if r.grow(2.0).has_point(Vector2(p.x, p.z)):
				blocked = true
		for pc in [Vector2(-160, -150), Vector2(-240, -56), Vector2(-160, -56)]:
			if Vector2(p.x, p.z).distance_to(pc) < 16.0:
				blocked = true
		if blocked:
			continue
		# v0.60.0: okul arsasına ağaç dikilmez (rastgele sıra bozulmasın diye sayı yine çekilir)
		if Rect2(-149.0, -90.0, 49.0, 66.0).has_point(Vector2(p.x, p.z)):
			var _skip: float = rng.randf_range(0.8, 1.3) if k % 3 == 0 else rng.randf_range(0.7, 1.2)
			continue
		if k % 3 == 0:
			w.tree(p, rng.randf_range(0.8, 1.3))
		else:
			w.bush(p, rng.randf_range(0.7, 1.2))

# ------------------------------------------------------------------ v0.24.2: ortak park ve güney apartman sırası
static func _park(w, r: Rect2, seed_v: int) -> void:
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	var c: = Vector3(r.get_center().x, 0, r.get_center().y)
	var kp: Array = w.get_meta("kid_parks") if w.has_meta("kid_parks") else []
	kp.append(r)
	w.set_meta("kid_parks", kp)
	w.box(Vector3(r.size.x, 0.045, r.size.y), Vector3(c.x, 0.04, c.z), w.m_grass, false)
	w.box(Vector3(r.size.x - 2.0, 0.06, 2.4), c + Vector3(0, 0.06, 0), M("pavement"), false)
	w.box(Vector3(2.4, 0.06, r.size.y - 2.0), c + Vector3(0, 0.06, 0), M("pavement"), false)
	w.cylinder(2.4, 0.45, c + Vector3(0, 0.22, 0), M("stonewall"))
	w.cylinder(2.2, 0.05, c + Vector3(0, 0.44, 0), M("water"), false)
	w.cylinder(0.3, 1.6, c + Vector3(0, 1.1, 0), M("white"), false)
	w.cylinder(0.8, 0.12, c + Vector3(0, 1.9, 0), M("white"), false)
	for k in 4:
		var a: = k * PI * 0.5 + PI * 0.25
		var d: = Vector3(cos(a), 0, sin(a))
		w.flower_bed(c + d * 5.5, 2.4, 2.4)
		_bench(w, c + Vector3(cos(a + PI * 0.25), 0, sin(a + PI * 0.25)) * 4.0, a + PI * 0.25 + PI)
	for k in 2:
		_lamp(w, c + Vector3((k * 2 - 1) * (r.size.x * 0.25), 0, 1.6), Vector3(0, 0, -1))
	var n: = int(r.size.x * r.size.y / 70.0)
	for k in n:
		var p: = Vector3(rng.randf_range(r.position.x + 2.0, r.end.x - 2.0), 0, rng.randf_range(r.position.y + 2.0, r.end.y - 2.0))
		if absf(p.x - c.x) < 3.2 or absf(p.z - c.z) < 3.2 or p.distance_to(c) < 9.0:
			continue
		if k % 3 == 0:
			w.bush(p, rng.randf_range(0.7, 1.1))
		else:
			w.tree(p, rng.randf_range(0.85, 1.25), ["cinar", "ihlamur", "kiraz", "cam"][k % 4])
	_hedge(w, Vector2(r.position.x + 0.5, r.position.y + 0.5), Vector2(c.x - 2.0, r.position.y + 0.5), 0.8)
	_hedge(w, Vector2(c.x + 2.0, r.position.y + 0.5), Vector2(r.end.x - 0.5, r.position.y + 0.5), 0.8)

static func _row_south(w) -> void:
	# ana yolun güneyi: eski galeri yerlerinde dükkânlı apartmanlar (v0.26: faaliyette, bkz. street_shops.gd)
	var names: = ["KİRALIK", "SATILIK", "DEVREN KİRALIK", "TERZİ NURİ", "OTO YIKAMA", "BÖREKÇİ"]   # v0.36.0: bakkal, emlak, çiçekçi kopyaları kaldırıldı
	var cols: = [Color(0.2, 0.45, 0.25), Color(0.15, 0.3, 0.6), Color(0.85, 0.35, 0.45), Color(0.45, 0.3, 0.2), Color(0.1, 0.5, 0.7), Color(0.85, 0.55, 0.1)]
	var xs: = [[-240.0, -224.0], [-222.0, -210.0], [-190.0, -172.0], [-170.0, -152.0], [-150.0, -132.0], [-130.0, -112.0]]
	for k in xs.size():
		var x0: float = xs[k][0]
		var x1: float = xs[k][1]
		var zf: = -11.0
		ShopInteriors.build_street(w, x0 + 0.3, x1 - 0.3, zf, 1.0, names[k], cols[k])   # v0.27.6: bağımsız dükkân
		w.cylinder(0.3, 0.6, Vector3(x1 - 1.0, 0.3, zf + 0.8), Tex.color_mat(Color(0.55, 0.3, 0.18), 0.8))
		w.sphere(0.5, Vector3(x1 - 1.0, 1.0, zf + 0.8), M("hedge"))


# ------------------------------------------------------------------ v0.27.4: mahalle çocuk sahası (halı saha, kaleler, çocuklar top oynar — KidsPlay)
static func _pitch(w, r: Rect2, seed_v: int) -> void:
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	var c: = Vector3(r.get_center().x, 0, r.get_center().y)
	w.box(Vector3(r.size.x, 0.045, r.size.y), Vector3(c.x, 0.04, c.z), w.m_grass, false)
	var L: = minf(r.size.x - 10.0, 30.0)     # saha boyu (x)
	var Wd: = minf(r.size.y - 10.0, 18.0)    # saha eni (z)
	var turf: = Tex.color_mat(Color(0.2, 0.52, 0.22), 0.95)
	var turf2: = Tex.color_mat(Color(0.23, 0.58, 0.25), 0.95)
	var line: = Tex.color_mat(Color(0.95, 0.95, 0.92), 0.7)
	# çevre beton bordür + suni çim (şerit şerit iki ton)
	w.box(Vector3(L + 3.0, 0.08, Wd + 3.0), c + Vector3(0, 0.06, 0), M("pavement"), false)
	var ns: = 10
	for k in ns:
		w.box(Vector3(L / ns, 0.03, Wd), c + Vector3(-L * 0.5 + (k + 0.5) * L / ns, 0.115, 0), turf if k % 2 == 0 else turf2, false)
	# çizgiler: kenar, orta çizgi, orta yuvarlak, ceza sahaları
	w.box(Vector3(L, 0.012, 0.1), c + Vector3(0, 0.135, Wd * 0.5), line, false)
	w.box(Vector3(L, 0.012, 0.1), c + Vector3(0, 0.135, -Wd * 0.5), line, false)
	for s in [-1.0, 1.0]:
		w.box(Vector3(0.1, 0.012, Wd), c + Vector3(s * L * 0.5, 0.135, 0), line, false)
		w.box(Vector3(0.1, 0.012, 7.0), c + Vector3(s * (L * 0.5 - 4.0), 0.135, 0), line, false)
		w.box(Vector3(4.0, 0.012, 0.1), c + Vector3(s * (L * 0.5 - 2.0), 0.135, 3.5), line, false)
		w.box(Vector3(4.0, 0.012, 0.1), c + Vector3(s * (L * 0.5 - 2.0), 0.135, -3.5), line, false)
		w.cylinder(0.12, 0.012, c + Vector3(s * (L * 0.5 - 3.0), 0.14, 0), line, false)
	w.box(Vector3(0.1, 0.012, Wd), c + Vector3(0, 0.135, 0), line, false)
	for k in 24:
		var a: = k * TAU / 24.0
		w.box(Vector3(0.1, 0.012, 0.6), c + Vector3(cos(a) * 2.5, 0.135, sin(a) * 2.5), line, false, -a)
	# kaleler (3 m x 2 m, beyaz direkler, file)
	var post: = Tex.color_mat(Color(0.96, 0.96, 0.96), 0.4, 0.3)
	var net: = Tex.color_mat(Color(0.9, 0.9, 0.9, 0.35), 0.9)
	net.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net.cull_mode = BaseMaterial3D.CULL_DISABLED
	var goals: Array = []
	for s in [-1.0, 1.0]:
		var gx: float = c.x + s * L * 0.5
		for gz in [-1.5, 1.5]:
			w.box(Vector3(0.1, 2.0, 0.1), Vector3(gx, 1.12, c.z + gz), post)
		w.box(Vector3(0.1, 0.1, 3.1), Vector3(gx, 2.12, c.z), post, false)
		w.box(Vector3(0.02, 2.0, 3.0), Vector3(gx + s * 1.0, 1.12, c.z), net, false)
		w.box(Vector3(1.0, 0.02, 3.0), Vector3(gx + s * 0.5, 2.12, c.z), net, false)
		for gz in [-1.5, 1.5]:
			w.box(Vector3(1.0, 2.0, 0.02), Vector3(gx + s * 0.5, 1.12, c.z + gz), net, false)
		goals.append(Vector3(gx, 0, c.z))
	# alçak çevre çiti (kısa kenarlarda yüksek top filesi), giriş boşluğu güneyde
	var fence: = Tex.color_mat(Color(0.15, 0.35, 0.2), 0.6, 0.5)
	var hx: = L * 0.5 + 1.5
	var hz: = Wd * 0.5 + 1.5
	for s in [-1.0, 1.0]:
		w.box(Vector3(0.06, 3.0, Wd + 3.0), c + Vector3(s * hx, 1.5, 0), net, false)
		w.box(Vector3(0.12, 3.0, 0.12), c + Vector3(s * hx, 1.5, hz), fence, false)
		w.box(Vector3(0.12, 3.0, 0.12), c + Vector3(s * hx, 1.5, -hz), fence, false)
		w.box(Vector3(0.1, 0.1, Wd + 3.0), c + Vector3(s * hx, 3.0, 0), fence, false)
	w.box(Vector3(L + 3.0, 0.9, 0.05), c + Vector3(0, 0.55, -hz), fence, false)
	w.box(Vector3(L * 0.5 - 1.0, 0.9, 0.05), c + Vector3(-L * 0.25 - 1.0, 0.55, hz), fence, false)
	w.box(Vector3(L * 0.5 - 1.0, 0.9, 0.05), c + Vector3(L * 0.25 + 1.0, 0.55, hz), fence, false)
	# v0.78.0: saha bir futbol kulübünün tesisi — kulüp tabelası ve armalar, yedek kulübeleri, skor tabelası, antrenman donanımı
	# (modeller Blender'da: anim_blender/kulup_kur.py)
	# üç yerde üç kulüp: Batı Tepesi → Batıtepe GB; Bulvar'ın kuzeyi → Bulvar Gücü (ana saha + antrenman sahası); Güney Yamacı → Güney Yamacı SK
	var cr: Array = {4402: [0, "ana"], 4403: [1, "ana"], 4404: [1, "antrenman"], 5305: [2, "ana"]}.get(seed_v, [0, "ana"])
	var ci: int = cr[0]
	var club: Dictionary = FootballClubs.CLUBS[ci]
	var kc: Color = club["ev"][0]
	for s in [-1.0, 1.0]:
		_club_model(w, "yedek_kulubesi", c + Vector3(s * 6.0, 0.1, hz + 1.45), 0.0, kc)
	_club_model(w, "top_filesi", c + Vector3(-9.6, 0.1, hz + 1.2), 0.0, kc)
	_club_model(w, "mini_kale", c + Vector3(9.8, 0.1, hz + 1.5), PI, kc)
	_club_model(w, "skor_tabelasi", c + Vector3(hx + 1.9, 0.0, -2.0), PI * 0.5, kc)
	# v0.82.0: tabela iki yüzlü — dışarıya ve sahaya bakan iki ayrı yazı; armalar tek yüzlü (arkadan ayna görüntüsü olmaz)
	var tname: String = str(club["tesis"]) if cr[1] == "ana" else "%s ANTRENMAN SAHASI" % club["kisa"]
	w.label(tname, c + Vector3(0, 2.15, hz + 0.06), 30, Color(1, 1, 1), 0.0, 6)
	w.label(tname, c + Vector3(0, 2.15, hz - 0.02), 30, Color(1, 1, 1), PI, 6)
	w.box(Vector3(6.6, 0.62, 0.06), c + Vector3(0, 2.15, hz + 0.02), Tex.color_mat(kc, 0.5), false)
	w.box(Vector3(6.7, 0.06, 0.08), c + Vector3(0, 2.49, hz + 0.02), Tex.color_mat(club["ev"][1], 0.4), false)
	for s in [-1.0, 1.0]:
		w.box(Vector3(0.08, 2.4, 0.08), c + Vector3(s * 3.2, 1.2, hz + 0.02), M("iron"), false)
		for side in [1.0, -1.0]:
			var crest: = Sprite3D.new()
			crest.texture = load("res://assets/models/kulup/arma_%s.png" % club["id"])
			crest.pixel_size = 0.0034
			crest.double_sided = false
			crest.position = w.fp(c + Vector3(s * 3.75, 2.2, hz + 0.02 + side * 0.05))
			crest.rotation.y = w.fyaw(0.0 if side > 0.0 else PI)
			crest.visibility_range_end = 60.0
			w.geo_root.add_child(crest)
	for k in 4:
		_lamp(w, c + Vector3((k % 2 * 2 - 1) * (hx + 0.8), 0, (k / 2 * 2 - 1) * (hz - 1.0)), Vector3(-(k % 2 * 2 - 1), 0, 0))
	# v0.80.0: kulübün ana sahasının yanında kulüp evi (kantin, soyunma, taktik, başkan ve teknik direktör odaları)
	var house: Array = {4402: [Vector3(-178.5, 0, 35.0), PI * 0.5], 4403: [Vector3(-249.0, 0, -132.0), PI], 5305: [Vector3(36.0, 0, -340.0), PI * 0.5]}.get(seed_v, [])
	if not house.is_empty():
		ClubHouse.build(w, ci, house[0], house[1])
	# kenarlara ağaç ve çalı
	var n: = int(r.size.x * r.size.y / 120.0)
	for k in n:
		var p: = Vector3(rng.randf_range(r.position.x + 1.5, r.end.x - 1.5), 0, rng.randf_range(r.position.y + 1.5, r.end.y - 1.5))
		if absf(p.x - c.x) < hx + 2.5 and absf(p.z - c.z) < hz + 3.0:
			continue
		if not house.is_empty() and absf(p.x - (house[0] as Vector3).x) < 11.5 and absf(p.z - (house[0] as Vector3).z) < 11.5:
			continue
		if k % 3 == 0:
			w.bush(p, rng.randf_range(0.7, 1.1))
		else:
			w.tree(p, rng.randf_range(0.85, 1.2), ["cinar", "ihlamur", "kiraz"][k % 3])
	# v0.28.0: kuzey kenarda 3 sıralı beton tribün (oturaklar ahşap), arkasında korkuluk
	var SL: = minf(L * 0.7, 18.0)
	var conc: = M("pavement")
	var seat: = Tex.color_mat(Color(0.75, 0.2, 0.15), 0.6)
	var rows: Array = []
	for k in 3:
		var rz: = c.z - hz - 0.7 - k * 0.8
		var ry: = 0.42 * (k + 1)
		w.box(Vector3(SL, ry, 0.8), Vector3(c.x, ry * 0.5 + 0.04, rz), conc)
		w.box(Vector3(SL, 0.05, 0.4), Vector3(c.x, ry + 0.065, rz + 0.12), seat if k != 1 else Tex.color_mat(Color(0.95, 0.95, 0.92), 0.6), false)
		rows.append([rz + 0.12, ry + 0.09])
	w.box(Vector3(SL, 0.06, 0.06), Vector3(c.x, 2.3, c.z - hz - 2.65), M("iron"), false)
	for k in 5:
		w.box(Vector3(0.05, 1.0, 0.05), Vector3(c.x - SL * 0.5 + k * SL / 4.0, 1.8, c.z - hz - 2.65), M("iron"), false)
	var kp: Array = w.get_meta("kid_pitches") if w.has_meta("kid_pitches") else []
	# v0.63.0: kapı (güney çitindeki açıklık) — çocuklar ve antrenörler eve gidip gelirken buradan geçer
	kp.append({"center": c, "L": L, "W": Wd, "goals": goals, "stand": {"x": c.x, "len": SL, "rows": rows}, "gate": c + Vector3(0, 0, hz + 1.2), "club": ci, "saha": cr[1],
		"board": c + Vector3(hx + 1.75, 2.9, -2.0)})
	w.set_meta("kid_pitches", kp)
