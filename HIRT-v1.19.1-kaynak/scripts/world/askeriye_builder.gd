class_name AskeriyeBuilder
extends RefCounted
## Sahilkent'in doğusundaki dolgu arazide Türk Silahlı Kuvvetleri garnizonu.
## Karargâh binası (4 kat, 76 x 24 m ≈ 15 ev), nizamiye, 4 nöbet kulesi, otopark,
## cephanelik, atış poligonu, içtima alanı, engel parkuru ve odaların tamamı burada kurulur.
## Oyun mantığı (kapı, emanet, yasak bölge, askerler, askere yazılma) Askeriye sisteminde.

# Dolgu arazi (deniz duvarları Sea tarafından bu dikdörtgenin kenarlarına çekilir)
const LAND: = Rect2(1202.0, -162.0, 240.0, 234.0)
# Duvarla çevrili garnizon alanı
const C: = Rect2(1236.0, -152.0, 194.0, 214.0)
const ROAD_Z: = -50.0
const GATE: = Vector3(1236.0, 0, -50.0)
const GATE_HALF: = 6.0

# Karargâh binası
const HQ: = Rect2(1312.0, -140.0, 76.0, 24.0)
const FH: = 3.6
const FLOORS: = 4
const COR_Z0: = -129.5
const COR_Z1: = -126.5
const CORE_X1: = 1318.0

const ARMORY: = Rect2(1398.0, -42.0, 26.0, 18.0)
const RANGE: = Rect2(1316.0, 10.0, 108.0, 46.0)
const PARK: = Rect2(1244.0, -30.0, 58.0, 86.0)
const PARADE: = Rect2(1312.0, -104.0, 76.0, 38.0)
const OBSTACLE: = Rect2(1396.0, -104.0, 30.0, 50.0)
const NIZAMIYE: = Rect2(1240.0, -72.0, 13.0, 10.0)
const TOWERS: = [Vector2(1241.0, -147.0), Vector2(1425.0, -147.0), Vector2(1425.0, 57.0), Vector2(1241.0, 57.0)]
const TOWER_H: = 6.2

# Odalar: [kat, x0, x1, kuzey mü?, ad, tür]
const ROOMS: = [
	[0, 1318.0, 1332.0, false, "KANTİN", "kantin"], [0, 1332.0, 1344.0, false, "NÖBETÇİ AMİRLİĞİ", "ofis"],
	[0, 1344.0, 1356.0, false, "KARARGÂH GİRİŞİ", "lobi"], [0, 1356.0, 1376.0, false, "YEMEKHANE", "yemekhane"],
	[0, 1376.0, 1388.0, false, "PERSONEL BÜROSU", "personel"],
	[0, 1318.0, 1330.0, true, "REVİR", "revir"], [0, 1330.0, 1342.0, true, "BERBERHANE", "berber"],
	[0, 1342.0, 1362.0, true, "MUTFAK", "mutfak"], [0, 1362.0, 1376.0, true, "ERZAK DEPOSU", "depo"],
	[0, 1376.0, 1388.0, true, "ÇAMAŞIRHANE", "camasir"],
	[1, 1318.0, 1340.0, false, "1. BÖLÜK KOĞUŞU", "kogus"], [1, 1340.0, 1362.0, false, "2. BÖLÜK KOĞUŞU", "kogus"],
	[1, 1362.0, 1388.0, false, "3. BÖLÜK KOĞUŞU", "kogus"],
	[1, 1318.0, 1332.0, true, "DUŞ / LAVABO", "dus"], [1, 1332.0, 1354.0, true, "4. BÖLÜK KOĞUŞU", "kogus"],
	[1, 1354.0, 1376.0, true, "5. BÖLÜK KOĞUŞU", "kogus"], [1, 1376.0, 1388.0, true, "BÖLÜK DEPOSU", "depo"],
	[2, 1318.0, 1336.0, false, "DERSLİK", "derslik"], [2, 1336.0, 1360.0, false, "SPOR SALONU", "spor"],
	[2, 1360.0, 1374.0, false, "KÜTÜPHANE", "kutuphane"], [2, 1374.0, 1388.0, false, "BÖLÜK KOMUTANI", "makam"],
	[2, 1318.0, 1340.0, true, "6. BÖLÜK KOĞUŞU", "kogus"], [2, 1340.0, 1362.0, true, "7. BÖLÜK KOĞUŞU", "kogus"],
	[2, 1362.0, 1376.0, true, "SİLAH BAKIM ODASI", "silahbakim"], [2, 1376.0, 1388.0, true, "DUŞ / LAVABO", "dus"],
	[3, 1318.0, 1340.0, false, "BRİFİNG SALONU", "brifing"], [3, 1340.0, 1356.0, false, "EMİR SUBAYI", "ofis"],
	[3, 1356.0, 1376.0, false, "GARNİZON KOMUTANI", "komutan"], [3, 1376.0, 1388.0, false, "KURMAY BAŞKANI", "makam"],
	[3, 1318.0, 1342.0, true, "HAREKÂT MERKEZİ", "harekat"], [3, 1342.0, 1356.0, true, "MUHABERE", "muhabere"],
	[3, 1356.0, 1368.0, true, "ARŞİV", "arsiv"], [3, 1368.0, 1388.0, true, "İSTİHBARAT", "istihbarat"]]

static var M: Dictionary = {}

static func _mats() -> void :
	if not M.is_empty():
		return
	M["beton"] = Tex.pbr("concrete", Vector3(3, 3, 3), null, 0.95).duplicate()
	(M["beton"] as StandardMaterial3D).albedo_color = Color(0.62, 0.62, 0.6)
	M["duvar"] = Tex.pbr("plaster2", Vector3(3, 3, 3), null, 0.9)
	M["cephe"] = Tex.color_mat(Color(0.78, 0.74, 0.62), 0.85)
	M["cephe2"] = Tex.color_mat(Color(0.47, 0.5, 0.36), 0.85)
	M["ic"] = Tex.color_mat(Color(0.88, 0.87, 0.82), 0.9)
	M["ic_alt"] = Tex.color_mat(Color(0.42, 0.47, 0.36), 0.8)
	M["zemin"] = Tex.pbr("tiles", Vector3(1.6, 1.6, 1.6), null, 0.6)
	M["mozaik"] = Tex.color_mat(Color(0.62, 0.6, 0.55), 0.55)
	M["asfalt"] = Tex.pbr("asphalt", Vector3(6, 6, 6), null, 0.95)
	M["pave"] = Tex.pbr("pavement", Vector3(2, 2, 2), null, 0.9)
	M["toprak"] = Tex.pbr("dirt", Vector3(8, 8, 8), null, 1.0)
	M["cim"] = Tex.pbr("grass", Vector3(6, 6, 6), null, 1.0)
	M["kum"] = Tex.pbr("kum", Vector3(6, 6, 6), null, 1.0)
	M["cati"] = Tex.color_mat(Color(0.32, 0.33, 0.32), 0.9)
	M["cam"] = Tex.color_mat(Color(0.18, 0.26, 0.3), 0.08, 0.3)
	M["cerceve"] = Tex.color_mat(Color(0.86, 0.86, 0.84), 0.5)
	M["haki"] = Tex.color_mat(Color(0.27, 0.3, 0.17), 0.8)
	M["haki_k"] = Tex.color_mat(Color(0.16, 0.18, 0.1), 0.8)
	M["celik"] = Tex.color_mat(Color(0.5, 0.52, 0.54), 0.4, 0.8)
	M["siyah"] = Tex.color_mat(Color(0.05, 0.05, 0.06), 0.6)
	M["beyaz"] = Tex.color_mat(Color(0.93, 0.93, 0.91), 0.6)
	M["kirmizi"] = Tex.color_mat(Color(0.72, 0.05, 0.06), 0.6)
	M["sari"] = Tex.color_mat(Color(0.95, 0.75, 0.1), 0.6)
	M["ahsap"] = Tex.color_mat(Color(0.42, 0.28, 0.16), 0.7)
	M["ahsap_a"] = Tex.color_mat(Color(0.62, 0.48, 0.3), 0.7)
	M["kumas_y"] = Tex.color_mat(Color(0.2, 0.25, 0.14), 0.95)
	M["carsaf"] = Tex.color_mat(Color(0.9, 0.9, 0.88), 0.95)
	M["battaniye"] = Tex.color_mat(Color(0.33, 0.27, 0.2), 0.95)
	M["inox"] = Tex.color_mat(Color(0.72, 0.73, 0.74), 0.3, 0.9)
	M["ekran"] = Tex.emissive_mat(Color(0.25, 0.6, 0.55), 1.4)
	M["ekran2"] = Tex.emissive_mat(Color(0.3, 0.5, 0.95), 1.2)
	M["led"] = Tex.emissive_mat(Color(0.3, 1.0, 0.3), 2.0)
	M["led_k"] = Tex.emissive_mat(Color(1.0, 0.2, 0.15), 2.0)
	M["tavan_isik"] = Tex.emissive_mat(Color(1.0, 0.98, 0.92), 1.5)
	M["harita"] = Tex.color_mat(Color(0.55, 0.62, 0.45), 0.8)
	M["mavi"] = Tex.color_mat(Color(0.15, 0.3, 0.55), 0.6)
	M["dikenli"] = Tex.color_mat(Color(0.55, 0.56, 0.58), 0.35, 0.85)
	M["hedef"] = Tex.color_mat(Color(0.92, 0.88, 0.75), 0.9)
	M["kum_torba"] = Tex.color_mat(Color(0.58, 0.5, 0.36), 1.0)
	M["lastik"] = Tex.color_mat(Color(0.04, 0.04, 0.04), 0.9)

# ---------------------------------------------------------------- yardımcılar
static func _b(w, size: Vector3, c: Vector3, m: String, col: bool = true, yaw: float = 0.0) -> void :
	w.box(size, c, M[m], col, yaw)

static func _col(w, size: Vector3, c: Vector3, yaw: float = 0.0) -> void :
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, yaw), c)
	w._static_body.add_child(cs)

## Eğik kutu (rampa). pitch: x ekseni etrafında.
static func _tilt(w, size: Vector3, c: Vector3, m: String, pitch: float, col: bool = true) -> void :
	var xf: = Transform3D(Basis(Vector3.RIGHT, pitch), c)
	w._batch(w._box_mesh(size), xf, M[m])
	if col:
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		cs.transform = xf
		w._static_body.add_child(cs)

## X yönünde uzanan duvar; gaps = [[x0, x1, üst_y], ...] boşluk (kapı) aralıkları.
static func _wall_x(w, x0: float, x1: float, z: float, y0: float, h: float, t: float, m: String, gaps: Array = []) -> void :
	var cuts: Array = gaps.duplicate()
	cuts.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	var x: = x0
	for g in cuts:
		var a: float = g[0]
		var b2: float = g[1]
		var top: float = g[2]
		if a > x + 0.01:
			_b(w, Vector3(a - x, h, t), Vector3((a + x) * 0.5, y0 + h * 0.5, z), m)
		if top < h - 0.01:
			_b(w, Vector3(b2 - a, h - top, t), Vector3((a + b2) * 0.5, y0 + top + (h - top) * 0.5, z), m)
		x = b2
	if x1 > x + 0.01:
		_b(w, Vector3(x1 - x, h, t), Vector3((x1 + x) * 0.5, y0 + h * 0.5, z), m)

static func _wall_z(w, z0: float, z1: float, x: float, y0: float, h: float, t: float, m: String, gaps: Array = []) -> void :
	var cuts: Array = gaps.duplicate()
	cuts.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	var z: = z0
	for g in cuts:
		var a: float = g[0]
		var b2: float = g[1]
		var top: float = g[2]
		if a > z + 0.01:
			_b(w, Vector3(t, h, a - z), Vector3(x, y0 + h * 0.5, (a + z) * 0.5), m)
		if top < h - 0.01:
			_b(w, Vector3(t, h - top, b2 - a), Vector3(x, y0 + top + (h - top) * 0.5, (a + b2) * 0.5), m)
		z = b2
	if z1 > z + 0.01:
		_b(w, Vector3(t, h, z1 - z), Vector3(x, y0 + h * 0.5, (z1 + z) * 0.5), m)

static func _sign(w, p: Vector3, yaw: float, l1: String, l2: String = "", red: bool = false, wd: float = 2.6) -> void :
	var f: = Vector3(sin(yaw), 0, cos(yaw))
	var bm: String = "kirmizi" if red else "haki_k"
	_b(w, Vector3(wd, 0.9, 0.06), p, bm, false, yaw)
	_b(w, Vector3(wd + 0.1, 1.0, 0.04), p - f * 0.03, "beyaz", false, yaw)
	w.label(l1, p + f * 0.04 + Vector3(0, 0.15 if l2 != "" else 0.0, 0), 26, Color(1, 1, 1), yaw, 2)
	if l2 != "":
		w.label(l2, p + f * 0.04 + Vector3(0, -0.2, 0), 16, Color(1, 0.95, 0.85), yaw, 2)

## "NE MUTLU TÜRKÜM DİYENE" tabelası: altın çerçeve, kırmızı zemin, beyaz iç bordür, ay-yıldız ve yazı.
## p: tabela yüzünün merkezi, yaw: yüzün baktığı yön, wd: genişlik (yükseklik orantılı).
static func _tabela(w, p: Vector3, yaw: float, wd: float, txt: String = "NE MUTLU TÜRKÜM DİYENE", sub: String = "ATATÜRK") -> void :
	var f: = Vector3(sin(yaw), 0, cos(yaw))
	var r: = Vector3(cos(yaw), 0, - sin(yaw))
	var hh: = wd * 0.2
	_b(w, Vector3(wd + 0.16, hh + 0.16, 0.08), p - f * 0.04, "sari", false, yaw)
	_b(w, Vector3(wd, hh, 0.04), p + f * 0.01, "kirmizi", false, yaw)
	for sy in [-1.0, 1.0]:
		_b(w, Vector3(wd - 0.12, 0.025, 0.01), p + f * 0.035 + Vector3(0, sy * (hh * 0.5 - 0.07), 0), "beyaz", false, yaw)
	for sx in [-1.0, 1.0]:
		_b(w, Vector3(0.025, hh - 0.12, 0.01), p + f * 0.035 + r * sx * (wd * 0.5 - 0.07), "beyaz", false, yaw)
	# sol başta küçük ay-yıldız (bayrak dokusu)
	var q: = PlaneMesh.new()
	q.size = Vector2(hh * 0.9, hh * 0.6)
	q.orientation = PlaneMesh.FACE_Z
	var mi: = MeshInstance3D.new()
	mi.mesh = q
	var fm: = StandardMaterial3D.new()
	fm.albedo_texture = flag_material().get_shader_parameter("tex")
	mi.material_override = fm
	mi.position = p + f * 0.04 - r * (wd * 0.5 - hh * 0.6)
	mi.rotation.y = yaw
	mi.visibility_range_end = 120.0
	w.geo_root.add_child(mi)
	# yazı tabelanın içine sığsın: keskin olsun diye büyük font + küçük piksel
	var tw: = wd - hh * 1.05 - 0.12
	var ps: = 0.0025
	var fs: = int(tw / (txt.length() * 0.6 * ps))
	var l1: Label3D = w.label(txt, p + f * 0.045 + r * (hh * 0.47) + Vector3(0, hh * 0.1 if sub != "" else 0.0, 0), fs, Color(1, 1, 1), yaw, 0)
	l1.pixel_size = ps
	l1.font_size = fs
	if sub != "":
		var l2: Label3D = w.label(sub, p + f * 0.045 + r * (hh * 0.47) - Vector3(0, hh * 0.27, 0), int(fs * 0.55), Color(1, 0.88, 0.45), yaw, 0)
		l2.pixel_size = ps
		l2.font_size = int(fs * 0.55)

static func _omni(w, p: Vector3, rng: float, energy: float = 1.2, col: Color = Color(1.0, 0.95, 0.85)) -> OmniLight3D:
	var l: = OmniLight3D.new()
	l.position = p
	l.omni_range = rng
	l.light_energy = energy
	l.light_color = col
	l.shadow_enabled = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 22.0
	l.distance_fade_length = 8.0
	w.geo_root.add_child(l)
	return l

static func _flag_tex() -> ImageTexture:
	var W: = 192
	var H: = 128
	var img: = Image.create(W, H, false, Image.FORMAT_RGBA8)
	var red: = Color(0.89, 0.04, 0.09)
	var g: = float(H)
	var c1: = Vector2(0.5 * g, 0.5 * g)
	var r1: = 0.25 * g
	var c2: = Vector2(0.5 * g + 0.0625 * g, 0.5 * g)
	var r2: = 0.2 * g
	var sc: = Vector2(0.5 * g + 0.333 * g, 0.5 * g)
	var sr: = 0.125 * g
	var pts: = PackedVector2Array()
	for k in 10:
		var a: = -PI * 0.5 + k * PI / 5.0 + PI * 0.5 * 0.0 - PI * 0.5 + PI * 0.5
		var rr: = sr if k % 2 == 0 else sr * 0.382
		pts.append(sc + Vector2(cos(a + PI), sin(a + PI)) * rr)
	for y in H:
		for x in W:
			var p: = Vector2(x + 0.5, y + 0.5)
			var col: = red
			if p.distance_to(c1) < r1 and p.distance_to(c2) > r2:
				col = Color(1, 1, 1)
			elif Geometry2D.is_point_in_polygon(p, pts):
				col = Color(1, 1, 1)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

static var _flag_mat: ShaderMaterial = null
static func flag_material() -> ShaderMaterial:
	if _flag_mat != null:
		return _flag_mat
	var sh: = Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap;
void vertex() {
	float u = UV.x;
	VERTEX.z += sin(TIME * 4.0 - u * 7.0) * 0.18 * u + sin(TIME * 2.3 - u * 3.0 + UV.y * 2.0) * 0.08 * u;
}
void fragment() {
	vec4 c = texture(tex, UV);
	ALBEDO = c.rgb;
	ROUGHNESS = 0.85;
}"""
	_flag_mat = ShaderMaterial.new()
	_flag_mat.shader = sh
	_flag_mat.set_shader_parameter("tex", _flag_tex())
	return _flag_mat

static func _flag(w, base: Vector3, pole_h: float, fw: float, yaw: float = 0.0) -> void :
	w.cylinder(0.09, pole_h, base + Vector3(0, pole_h * 0.5, 0), M["celik"], true, 0.05)
	var s: = SphereMesh.new()
	s.radius = 0.14
	s.height = 0.28
	w._batch(s, Transform3D(Basis.IDENTITY, base + Vector3(0, pole_h + 0.1, 0)), M["sari"])
	var q: = PlaneMesh.new()
	q.size = Vector2(fw, fw * 2.0 / 3.0)
	q.subdivide_width = 18
	q.subdivide_depth = 6
	q.orientation = PlaneMesh.FACE_Z
	var mi: = MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = flag_material()
	mi.position = base + Vector3(0, pole_h - fw * 0.36, 0) + Basis(Vector3.UP, yaw).x * (fw * 0.5 + 0.1)
	mi.rotation.y = yaw
	mi.visibility_range_end = 260.0
	w.geo_root.add_child(mi)

# ---------------------------------------------------------------- ana kurulum
static func build(w) -> void :
	var t0: = Time.get_ticks_msec()
	_mats()
	_ground(w)
	_access_road(w)
	_perimeter(w)
	_gate(w)
	_nizamiye(w)
	_hq(w)
	_parade(w)
	_parking(w)
	_armory(w)
	_range(w)
	_obstacle(w)
	for i in TOWERS.size():
		_tower(w, TOWERS[i], i)
	_details(w)
	_points(w)
	w.shop_labels["Askeriye"] = Vector3(1330.0, 0, -50.0)
	if OS.has_environment("HIRT_BOOT_PROBE") or OS.has_environment("HIRT_SCEN"):
		print("ASKERIYE kuruldu (%d ms)" % (Time.get_ticks_msec() - t0))

static func _ground(w) -> void :
	var L: = LAND
	w.box(Vector3(L.size.x, 0.1, L.size.y), Vector3(L.get_center().x, -0.05, L.get_center().y), M["cim"], false)
	_col(w, Vector3(L.size.x, 1.0, L.size.y), Vector3(L.get_center().x, -0.5, L.get_center().y))
	# kıyı kaldırımı
	w.box(Vector3(L.size.x, 0.08, 5.0), Vector3(L.get_center().x, 0.04, L.position.y + 2.5), M["pave"], false)
	w.box(Vector3(L.size.x, 0.08, 5.0), Vector3(L.get_center().x, 0.04, L.end.y - 2.5), M["pave"], false)
	w.box(Vector3(5.0, 0.08, L.size.y - 10.0), Vector3(L.end.x - 2.5, 0.04, L.get_center().y), M["pave"], false)
	# garnizon içi zemin (beton/asfalt alanlar ayrıca)
	w.box(Vector3(C.size.x, 0.02, C.size.y), Vector3(C.get_center().x, 0.012, C.get_center().y), M["cim"], false)

static func _access_road(w) -> void :
	var line: = Tex.color_mat(Color(0.95, 0.95, 0.9), 0.6)
	YeniBolge._road(w, Rect2(1190.0, ROAD_Z - 7.0, GATE.x - 1190.0 + 2.0, 14.0), line)
	for s in [-1.0, 1.0]:
		w.box(Vector3(GATE.x - 1203.0, 0.12, 3.0), Vector3((GATE.x + 1203.0) * 0.5, 0.06, ROAD_Z + s * 8.5), M["pave"], false)
	# iç ana yol (nizamiye -> karargâh) ve kuzey-güney yolu
	_road(w, Rect2(GATE.x, ROAD_Z - 6.0, 1396.0 - GATE.x, 12.0))
	_road(w, Rect2(1302.0, -112.0, 8.0, 166.0))
	_road(w, Rect2(1310.0, -112.0, 82.0, 7.0))
	_road(w, Rect2(1388.0, -112.0, 8.0, 74.0))

static func _road(w, r: Rect2) -> void :
	w.box(Vector3(r.size.x, 0.06, r.size.y), Vector3(r.get_center().x, 0.03, r.get_center().y), M["asfalt"], false)

static func _perimeter(w) -> void :
	var h: = 2.9
	var segs: Array = [
		[Vector3(C.position.x, 0, C.position.y), Vector3(C.end.x, 0, C.position.y)],
		[Vector3(C.end.x, 0, C.position.y), Vector3(C.end.x, 0, C.end.y)],
		[Vector3(C.position.x, 0, C.end.y), Vector3(C.end.x, 0, C.end.y)],
		[Vector3(C.position.x, 0, C.position.y), Vector3(C.position.x, 0, ROAD_Z - GATE_HALF)],
		[Vector3(C.position.x, 0, ROAD_Z + GATE_HALF), Vector3(C.position.x, 0, C.end.y)]]
	for sg in segs:
		var a: Vector3 = sg[0]
		var b: Vector3 = sg[1]
		var horiz: = absf(b.x - a.x) > absf(b.z - a.z)
		var ln: = a.distance_to(b)
		var mid: = (a + b) * 0.5
		var sz: = Vector3(ln, h, 0.35) if horiz else Vector3(0.35, h, ln)
		w.box(sz, mid + Vector3(0, h * 0.5, 0), M["beton"], false)
		_col(w, Vector3(sz.x, 8.0, sz.z), mid + Vector3(0, 4.0, 0))
		var band: = Vector3(ln, 0.9, 0.37) if horiz else Vector3(0.37, 0.9, ln)
		w.box(band, mid + Vector3(0, 0.45, 0), M["cephe2"], false)
		# dikenli tel: direkler + üç sıra tel + sarmal
		var along: = (b - a) / ln
		var d: = 0.0
		while d <= ln + 0.01:
			var p: = a + along * d
			_b(w, Vector3(0.06, 0.7, 0.06), p + Vector3(0, h + 0.35, 0), "dikenli", false)
			d += 3.0
		for k in 3:
			var tz: = Vector3(ln, 0.02, 0.02) if horiz else Vector3(0.02, 0.02, ln)
			w.box(tz, mid + Vector3(0, h + 0.25 + k * 0.2, 0), M["dikenli"], false)
		var c: = CylinderMesh.new()
		c.top_radius = 0.28
		c.bottom_radius = 0.28
		c.height = ln
		c.radial_segments = 8
		c.rings = 1
		var bas: = Basis(Vector3.FORWARD, PI * 0.5) if horiz else Basis(Vector3.RIGHT, PI * 0.5)
		var wire: = Tex.color_mat(Color(0.55, 0.56, 0.58, 0.55), 0.35, 0.8)
		wire.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		w._batch(c, Transform3D(bas, mid + Vector3(0, h + 0.95, 0)), wire)
		# dış yüzde yasak bölge levhaları
		var outward: = Vector3.ZERO
		if horiz:
			outward = Vector3(0, 0, -1) if a.z < C.get_center().y else Vector3(0, 0, 1)
		else:
			outward = Vector3(-1, 0, 0) if a.x < C.get_center().x else Vector3(1, 0, 0)
		var yaw: = atan2(outward.x, outward.z)
		d = 20.0
		while d < ln - 10.0:
			var p2: = a + along * d + outward * 0.22 + Vector3(0, 1.7, 0)
			_sign(w, p2, yaw, "ASKERİ YASAK BÖLGE", "GİRMEK VE FOTOĞRAF ÇEKMEK YASAKTIR", true, 2.8)
			d += 45.0

static func _gate(w) -> void :
	var x: = GATE.x
	# kapı direkleri ve üst kemer
	for s in [-1.0, 1.0]:
		_b(w, Vector3(1.4, 5.6, 1.4), Vector3(x, 2.8, ROAD_Z + s * (GATE_HALF + 0.7)), "cephe2")
		_b(w, Vector3(1.6, 0.3, 1.6), Vector3(x, 5.75, ROAD_Z + s * (GATE_HALF + 0.7)), "beton")
	_b(w, Vector3(1.0, 1.3, GATE_HALF * 2.0 + 2.8), Vector3(x, 6.0, ROAD_Z), "cephe2", false)
	w.label("T.C.", Vector3(x - 0.52, 6.35, ROAD_Z), 40, Color(1, 1, 1), - PI * 0.5, 4)
	w.label("SAHİLKENT GARNİZON KOMUTANLIĞI", Vector3(x - 0.52, 5.85, ROAD_Z), 44, Color(1, 0.95, 0.75), - PI * 0.5, 4)
	_tabela(w, Vector3(x + 0.55, 6.0, ROAD_Z), PI * 0.5, 9.0)
	_flag(w, Vector3(x - 1.6, 0, ROAD_Z - GATE_HALF - 2.6), 9.0, 2.4, - PI * 0.5)
	# bariyer (Askeriye sistemi açıp kapatır)
	var gb: = StaticBody3D.new()
	gb.name = "AskeriyeBariyer"
	gb.position = Vector3(x + 1.2, 0, ROAD_Z)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(0.6, 3.0, GATE_HALF * 2.0)
	cs.shape = bs
	cs.position = Vector3(0, 1.5, 0)
	gb.add_child(cs)
	for k in 2:
		var hinge: = Node3D.new()
		hinge.name = "Kol%d" % k
		var sz: = (1.0 if k == 0 else -1.0)
		hinge.position = Vector3(0, 1.0, sz * (GATE_HALF - 0.2))
		gb.add_child(hinge)
		var arm: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(0.12, 0.12, GATE_HALF - 0.4)
		arm.mesh = bm
		arm.position = Vector3(0, 0, - sz * (GATE_HALF - 0.4) * 0.5)
		var am: = StandardMaterial3D.new()
		am.albedo_texture = _stripe_tex()
		am.uv1_scale = Vector3(4, 1, 1)
		arm.material_override = am
		hinge.add_child(arm)
		var post: = MeshInstance3D.new()
		var pm: = BoxMesh.new()
		pm.size = Vector3(0.4, 1.1, 0.4)
		post.mesh = pm
		post.position = Vector3(0, 0.45, sz * 0.25) - Vector3(0, 1.0, 0) + Vector3(0, 0.55, 0)
		post.material_override = M["kirmizi"]
		gb.add_child(post)
	w.geo_root.add_child(gb)
	w.set_meta("askeriye_bariyer", gb)
	# kontrol kulübeleri (kırmızı-beyaz)
	for s in [-1.0, 1.0]:
		_booth(w, Vector3(x - 3.2, 0, ROAD_Z + s * (GATE_HALF + 2.4)), PI * 0.5 if s > 0 else PI * 0.5)
	# uyarılar
	_sign(w, Vector3(x - 8.0, 2.0, ROAD_Z - GATE_HALF - 1.0), - PI * 0.5, "DUR! KİMLİK KONTROLÜ", "Ziyaretçiler nizamiyeye başvurur", true, 3.4)
	_sign(w, Vector3(x - 8.0, 2.0, ROAD_Z + GATE_HALF + 1.0), - PI * 0.5, "SİLAH, BIÇAK VE METAL EŞYA", "nizamiyede emanete bırakılır", false, 3.4)
	for s in [-1.0, 1.0]:
		for k in 3:
			_b(w, Vector3(0.6, 0.8, 1.2), Vector3(x - 5.0 - k * 4.0, 0.4, ROAD_Z + s * 2.2 * (1 if k % 2 == 0 else -1)), "beton", true)
	# girişte iki direkli büyük tabela (gelen araçlara bakar)
	for sx in [-1.0, 1.0]:
		_b(w, Vector3(0.25, 4.6, 0.25), Vector3(x - 22.0, 2.3, ROAD_Z - 12.0 + sx * 3.2), "celik")
	_tabela(w, Vector3(x - 22.0, 4.0, ROAD_Z - 12.0), - PI * 0.5, 7.0)
	# hız kesici
	for k in 2:
		_b(w, Vector3(0.5, 0.08, GATE_HALF * 2.0), Vector3(x - 14.0 - k * 1.2, 0.04, ROAD_Z), "sari", false)

static var _stripe: ImageTexture = null
static func _stripe_tex() -> ImageTexture:
	if _stripe != null:
		return _stripe
	var img: = Image.create(32, 4, false, Image.FORMAT_RGB8)
	for x in 32:
		for y in 4:
			img.set_pixel(x, y, Color(0.85, 0.06, 0.06) if (x / 8) % 2 == 0 else Color(0.95, 0.95, 0.95))
	_stripe = ImageTexture.create_from_image(img)
	return _stripe

static func _booth(w, p: Vector3, yaw: float) -> void :
	var st: = StandardMaterial3D.new()
	st.albedo_texture = _stripe_tex()
	st.uv1_triplanar = true
	st.uv1_scale = Vector3(0.35, 0.35, 0.35)
	w.box(Vector3(1.8, 2.4, 1.8), p + Vector3(0, 1.2, 0), st, true, yaw)
	w.box(Vector3(2.2, 0.2, 2.2), p + Vector3(0, 2.5, 0), M["haki_k"], false, yaw)
	var f: = Vector3(sin(yaw), 0, cos(yaw))
	w.box(Vector3(1.2, 0.8, 0.05), p + f * 0.91 + Vector3(0, 1.55, 0), M["cam"], false, yaw)
	_omni(w, p + f * 1.2 + Vector3(0, 2.3, 0), 6.0, 0.8)

static func _nizamiye(w) -> void :
	var r: = NIZAMIYE
	var h: = 3.4
	_b(w, Vector3(r.size.x, 0.12, r.size.y), Vector3(r.get_center().x, 0.06, r.get_center().y), "mozaik")
	_wall_x(w, r.position.x, r.end.x, r.position.y, 0.0, h, 0.25, "cephe")
	_wall_x(w, r.position.x, r.end.x, r.end.y, 0.0, h, 0.25, "cephe", [[r.position.x + 5.0, r.position.x + 7.0, 2.4]])
	_wall_z(w, r.position.y, r.end.y, r.position.x, 0.0, h, 0.25, "cephe", [[r.position.y + 3.0, r.position.y + 7.0, 2.6]])
	_wall_z(w, r.position.y, r.end.y, r.end.x, 0.0, h, 0.25, "cephe")
	_b(w, Vector3(4.0, 1.4, 0.06), Vector3(r.position.x - 0.02, 1.7, r.get_center().y), "cam", false, PI * 0.5)
	_b(w, Vector3(r.size.x + 0.8, 0.3, r.size.y + 0.8), Vector3(r.get_center().x, h + 0.15, r.get_center().y), "cati")
	w.label("NİZAMİYE", Vector3(r.get_center().x, 2.9, r.end.y + 0.14), 52, Color(1, 1, 1), 0.0, 6)
	# iç: tezgâh, X-ray bandı, emanet dolapları
	_m(w, "danisma", Vector3(r.position.x + 2.0, 0.12, r.get_center().y), - PI * 0.5)
	_b(w, Vector3(0.9, 0.9, 2.2), Vector3(r.position.x + 4.2, 0.45, r.position.y + 3.5), "inox")
	_b(w, Vector3(0.7, 0.6, 0.9), Vector3(r.position.x + 4.2, 1.2, r.position.y + 3.5), "siyah")
	_b(w, Vector3(0.4, 0.3, 0.02), Vector3(r.position.x + 3.6, 1.35, r.position.y + 3.5), "ekran", false, PI * 0.5)
	for k in 7:
		_m(w, "dolap", Vector3(r.end.x - 0.4, 0.12, r.position.y + 1.0 + k * 0.93), - PI * 0.5)
	w.label("EMANET", Vector3(r.end.x - 0.72, 2.15, r.position.y + 2.4), 28, Color(1, 0.9, 0.4), - PI * 0.5, 3)
	# metal dedektör kapısı
	for s in [-1.0, 1.0]:
		_b(w, Vector3(0.12, 2.2, 0.5), Vector3(r.position.x + 7.0 + s * 0.55, 1.1, r.end.y - 2.0), "beyaz")
	_b(w, Vector3(1.22, 0.2, 0.5), Vector3(r.position.x + 7.0, 2.25, r.end.y - 2.0), "beyaz")
	_omni(w, Vector3(r.get_center().x, 3.0, r.get_center().y), 9.0, 1.3)
	_b(w, Vector3(2.0, 0.04, 0.4), Vector3(r.get_center().x, 3.36, r.get_center().y), "tavan_isik", false)

# ---------------------------------------------------------------- karargâh
static func _hq(w) -> void :
	var r: = HQ
	var x0: = r.position.x
	var x1: = r.end.x
	var z0: = r.position.y
	var z1: = r.end.y
	var top: = FLOORS * FH
	# döşemeler (merdiven boşluğu hariç)
	for f in FLOORS + 1:
		var y: = f * FH
		var th: = 0.25
		if f == 0:
			_b(w, Vector3(r.size.x, 0.12, r.size.y), Vector3(r.get_center().x, 0.06, r.get_center().y), "mozaik")
			continue
		var mat: = "cati" if f == FLOORS else "mozaik"
		if f == FLOORS:
			_b(w, Vector3(r.size.x, th, r.size.y), Vector3(r.get_center().x, y - th * 0.5 + 0.12, r.get_center().y), mat)
		else:
			# merdiven boşluğu: x0..CORE_X1, z0..-130
			_b(w, Vector3(x1 - CORE_X1, th, r.size.y), Vector3((CORE_X1 + x1) * 0.5, y - th * 0.5 + 0.12, r.get_center().y), mat)
			_b(w, Vector3(CORE_X1 - x0, th, z1 - (-130.0)), Vector3((x0 + CORE_X1) * 0.5, y - th * 0.5 + 0.12, (-130.0 + z1) * 0.5), mat)
		# tavan (alt katın tavanı, açık renk) — merdiven boşluğunda tavan yok (kafadan geçmesin)
		var cy: = y - th + 0.1
		if f == FLOORS:
			w.box(Vector3(r.size.x - 0.6, 0.02, r.size.y - 0.6), Vector3(r.get_center().x, cy, r.get_center().y), M["ic"], false)
		else:
			var ax0: = x0 + 0.3
			var ax1: = x1 - 0.3
			var az0: = z0 + 0.3
			var az1: = z1 - 0.3
			w.box(Vector3(ax1 - CORE_X1, 0.02, az1 - az0), Vector3((CORE_X1 + ax1) * 0.5, cy, (az0 + az1) * 0.5), M["ic"], false)
			w.box(Vector3(CORE_X1 - ax0, 0.02, az1 - (-130.0)), Vector3((ax0 + CORE_X1) * 0.5, cy, (-130.0 + az1) * 0.5), M["ic"], false)
	# dış cephe: her katta pencereli
	for f in FLOORS:
		var y: = f * FH
		_facade_x(w, x0, x1, z1, y, [[1346.4, 1353.6]] if f == 0 else [])
		_facade_x(w, x0, x1, z0, y, [])
		_facade_z(w, z0, z1, x0, y)
		_facade_z(w, z0, z1, x1, y)
	# korkuluk/parapet ve çatı ekipmanı
	_b(w, Vector3(r.size.x + 0.4, 1.0, 0.3), Vector3(r.get_center().x, top + 0.6, z0), "cephe2")
	_b(w, Vector3(r.size.x + 0.4, 1.0, 0.3), Vector3(r.get_center().x, top + 0.6, z1), "cephe2")
	_b(w, Vector3(0.3, 1.0, r.size.y), Vector3(x0, top + 0.6, r.get_center().y), "cephe2")
	_b(w, Vector3(0.3, 1.0, r.size.y), Vector3(x1, top + 0.6, r.get_center().y), "cephe2")
	for k in 4:
		_b(w, Vector3(2.4, 1.6, 1.6), Vector3(1330.0 + k * 14.0, top + 0.9, -134.0), "celik")
	w.cylinder(0.05, 6.0, Vector3(1382.0, top + 3.0, -136.0), M["celik"], false)
	_b(w, Vector3(1.2, 1.2, 0.1), Vector3(1382.0, top + 5.0, -136.0), "beyaz", false)
	# çatı kenarı yazısı ve giriş saçağı
	w.label("TÜRK SİLAHLI KUVVETLERİ", Vector3(1350.0, top - 0.9, z1 + 0.22), 150, Color(1, 1, 1), 0.0, 10)
	_b(w, Vector3(9.0, 0.3, 4.0), Vector3(1350.0, 3.3, z1 + 2.0), "cephe2")
	for s in [-1.0, 1.0]:
		w.cylinder(0.18, 3.2, Vector3(1350.0 + s * 4.2, 1.6, z1 + 3.7), M["beyaz"], true)
	w.label("KARARGÂH", Vector3(1350.0, 3.32, z1 + 4.02), 64, Color(1, 0.92, 0.6), 0.0, 6)
	for k in 4:
		_b(w, Vector3(8.0 - k * 0.0, 0.16, 0.4), Vector3(1350.0, 0.08 + 0.0, z1 + 0.4 + k * 0.4), "beton")
	# iç duvarlar ve odalar
	for f in FLOORS:
		_floor_interior(w, f)
	_stairs(w)
	# pencere storları (iç tarafta, bazıları açık bırakılır)
	for f in FLOORS:
		var yy: = f * FH + 0.95
		var cxw: = x0 + 1.2 + 0.9
		var k: = 0
		while cxw < x1 - 0.5:
			if cxw > CORE_X1 + 0.5:
				if (k * 7 + f * 3) % 10 < 7 and not (f == 0 and cxw > 1345.5 and cxw < 1354.5):
					_m(w, "stor", Vector3(cxw, yy, z1 - 0.17), PI, false, 30.0)
				if (k * 5 + f * 2 + 1) % 10 < 7:
					_m(w, "stor", Vector3(cxw, yy, z0 + 0.17), 0.0, false, 30.0)
			cxw += 3.0
			k += 1
		var czw: = z0 + 1.2 + 0.9
		while czw < z1 - 0.5:
			if absf(czw - (COR_Z0 + COR_Z1) * 0.5) > 1.8:
				_m(w, "stor", Vector3(x1 - 0.17, yy, czw), - PI * 0.5, false, 30.0)
			czw += 3.0

## Uzun cephe (z sabit). Pencere 1.8 m, ayak 1.2 m. doors: [[x0, x1], ...] zemin kapı boşlukları (2.45 m).
static func _facade_x(w, x0: float, x1: float, z: float, y: float, doors: Array) -> void :
	var t: = 0.3
	_b(w, Vector3(x1 - x0 + t, 1.15, t), Vector3((x0 + x1) * 0.5, y + FH - 0.575, z), "cephe")
	var spans: Array = [[x0, x1]]
	for d in doors:
		var ns: Array = []
		for sp in spans:
			var a: float = sp[0]
			var b: float = sp[1]
			if float(d[1]) <= a or float(d[0]) >= b:
				ns.append(sp)
				continue
			if float(d[0]) > a:
				ns.append([a, float(d[0])])
			if float(d[1]) < b:
				ns.append([float(d[1]), b])
		spans = ns
	for sp in spans:
		var a: float = sp[0]
		var b: float = sp[1]
		_b(w, Vector3(b - a, 0.95, t), Vector3((a + b) * 0.5, y + 0.475, z), "cephe")
		var x: = a
		while x < b - 0.01:
			var pw: = minf(1.2, b - x)
			_b(w, Vector3(pw, 1.5, t), Vector3(x + pw * 0.5, y + 1.7, z), "cephe")
			x += pw
			if x >= b - 0.01:
				break
			var ww: = minf(1.8, b - x)
			w.box(Vector3(ww, 1.5, 0.06), Vector3(x + ww * 0.5, y + 1.7, z), M["cam"], true)
			w.box(Vector3(0.06, 1.5, 0.12), Vector3(x + ww * 0.5, y + 1.7, z), M["cerceve"], false)
			w.box(Vector3(ww, 0.08, 0.36), Vector3(x + ww * 0.5, y + 0.95, z), M["beton"], false)
			x += ww
	for d in doors:
		var a2: float = d[0]
		var b2: float = d[1]
		w.box(Vector3(b2 - a2 + 0.3, 0.14, t + 0.08), Vector3((a2 + b2) * 0.5, y + FH - 1.15, z), M["haki_k"], false)
		for xx in [a2, b2]:
			w.box(Vector3(0.14, FH - 1.15, t + 0.08), Vector3(xx, y + (FH - 1.15) * 0.5, z), M["haki_k"], false)

static func _facade_z(w, z0: float, z1: float, x: float, y: float) -> void :
	var t: = 0.3
	_b(w, Vector3(t, 0.95, z1 - z0), Vector3(x, y + 0.475, (z0 + z1) * 0.5), "cephe")
	_b(w, Vector3(t, 1.15, z1 - z0), Vector3(x, y + FH - 0.575, (z0 + z1) * 0.5), "cephe")
	var z: = z0
	while z < z1 - 0.01:
		var pw: = minf(1.2, z1 - z)
		_b(w, Vector3(t, 1.5, pw), Vector3(x, y + 1.7, z + pw * 0.5), "cephe")
		z += pw
		if z >= z1 - 0.01:
			break
		var ww: = minf(1.8, z1 - z)
		w.box(Vector3(0.06, 1.5, ww), Vector3(x, y + 1.7, z + ww * 0.5), M["cam"], true)
		z += ww

static func _floor_interior(w, f: int) -> void :
	var y: = f * FH + 0.12
	var h: = FH - 0.25
	var x0: = HQ.position.x
	var x1: = HQ.end.x
	var z0: = HQ.position.y
	var z1: = HQ.end.y
	var t: = 0.18
	var sdoors: Array = []
	var ndoors: Array = []
	for rm in ROOMS:
		if int(rm[0]) != f:
			continue
		var a: float = rm[1]
		var b: float = rm[2]
		var c: = (a + b) * 0.5
		if bool(rm[3]):
			ndoors.append([c - 0.5, c + 0.5, 2.25])
		elif str(rm[5]) == "lobi":
			sdoors.append([a, b, 2.9])
		else:
			sdoors.append([c - 0.5, c + 0.5, 2.25])
	_wall_x(w, CORE_X1, x1, COR_Z0, y, h, t, "ic", ndoors)
	_wall_x(w, CORE_X1, x1, COR_Z1, y, h, t, "ic", sdoors)
	# kapı kasaları ve açık kapı kanatları (Kling referansı + Blender modeli)
	for g in ndoors:
		_door(w, (float(g[0]) + float(g[1])) * 0.5, COR_Z0, y, true)
	for g in sdoors:
		if float(g[1]) - float(g[0]) < 1.2:
			_door(w, (float(g[0]) + float(g[1])) * 0.5, COR_Z1, y, false)
	# koridor lambrisi: kapı boşluklarında kesilir
	_band(w, CORE_X1, x1, COR_Z0 + 0.1, y, ndoors)
	_band(w, CORE_X1, x1, COR_Z1 - 0.1, y, sdoors)
	# koridor dekoru: yangın tüpleri ve panolar
	var kx: = CORE_X1 + 7.0
	var kk: = 0
	while kx < x1 - 3.0:
		var on_n: = kk % 2 == 0
		var wz: = COR_Z0 + 0.09 if on_n else COR_Z1 - 0.09
		var gaps: Array = ndoors if on_n else sdoors
		var free: = true
		for g in gaps:
			if kx > float(g[0]) - 0.8 and kx < float(g[1]) + 0.8:
				free = false
		if free:
			if kk % 3 == 0:
				_m(w, "pano", Vector3(kx, y + 1.55, wz), 0.0 if on_n else PI, false)
			else:
				_m(w, "yangin_tupu", Vector3(kx, y + 0.85, wz), 0.0 if on_n else PI, false)
		kx += 9.0
		kk += 1
	# merdiven çekirdeği duvarı (oda tarafı)
	_wall_z(w, z0, COR_Z0, CORE_X1, y, h, t, "ic")
	_wall_z(w, -124.0, z1, CORE_X1, y, h, t, "ic")
	# çekirdek güneyi: WC
	_wall_x(w, x0, CORE_X1, -124.0, y, h, t, "ic", [[1314.6, 1315.6, 2.25]])
	_door(w, 1315.1, -124.0, y, false)
	w.label("WC", Vector3(1315.1, y + 2.55, -124.11), 26, Color(0.15, 0.15, 0.15), PI, 0)
	_b(w, Vector3(0.5, 0.45, 0.65), Vector3(1313.0, y + 0.22, -118.0), "beyaz")
	_b(w, Vector3(1.2, 0.85, 0.5), Vector3(1316.5, y + 0.42, -117.0), "beyaz")
	# koridor zemini ve tavan lambaları
	var xx: = CORE_X1 + 4.0
	while xx < x1:
		_b(w, Vector3(1.2, 0.04, 0.3), Vector3(xx, y + h - 0.03, (COR_Z0 + COR_Z1) * 0.5), "tavan_isik", false)
		xx += 8.0
	_omni(w, Vector3(CORE_X1 + 18.0, y + h - 0.4, -128.0), 18.0, 1.0)
	_omni(w, Vector3(CORE_X1 + 52.0, y + h - 0.4, -128.0), 18.0, 1.0)
	w.label("%d. KAT" % f if f > 0 else "ZEMİN KAT", Vector3(CORE_X1 + 0.11, y + 2.3, -128.0), 34, Color(0.2, 0.25, 0.15), PI * 0.5, 0)
	# odalar arası bölme duvarları + içerik
	for rm in ROOMS:
		if int(rm[0]) != f:
			continue
		var a: float = rm[1]
		var b: float = rm[2]
		var north: bool = rm[3]
		var rz0: = z0 if north else COR_Z1
		var rz1: = COR_Z0 if north else z1
		if b < x1 - 0.1:
			_wall_z(w, rz0, rz1, b, y, h, t, "ic")
		# kapı tabelası (koridor tarafı)
		var c: = (a + b) * 0.5
		var lz: = COR_Z0 + 0.11 if north else COR_Z1 - 0.11
		var lyaw: = 0.0 if north else PI
		w.label(str(rm[4]), Vector3(c, y + 2.6, lz), 26, Color(0.95, 0.95, 0.9), lyaw, 6)
		var room: = Rect2(a + 0.15, rz0 + 0.2, b - a - 0.3, rz1 - rz0 - 0.4)
		_room(w, str(rm[5]), room, y, north)
		_b(w, Vector3(1.4, 0.04, 0.5), Vector3(c, y + h - 0.03, (rz0 + rz1) * 0.5), "tavan_isik", false)
		_omni(w, Vector3(c, y + h - 0.5, (rz0 + rz1) * 0.5), maxf(9.0, (b - a) * 0.8), 1.1)

## Kapı: kasa + 90° açık kanat (odanın içine). x: boşluk merkezi, z: duvar, room_neg: oda -z tarafında mı.
static func _door(w, x: float, z: float, y: float, room_neg: bool) -> void :
	_m(w, "kapi_kasasi", Vector3(x, y, z), 0.0, false)
	var hz: = z - 0.13 if room_neg else z + 0.13
	_m(w, "kapi", Vector3(x - 0.48, y, hz), PI * 0.5 if room_neg else - PI * 0.5, false)

## Lambri bandı: kapı boşluklarında kesintili (x yönünde duvar).
static func _band(w, x0: float, x1: float, z: float, y: float, gaps: Array) -> void :
	var cuts: Array = gaps.duplicate()
	cuts.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	var x: = x0
	for g in cuts:
		var a: float = float(g[0]) - 0.12
		if a > x + 0.05:
			w.box(Vector3(a - x, 1.0, 0.02), Vector3((a + x) * 0.5, y + 0.5, z), M["ic_alt"], false)
			w.box(Vector3(a - x, 0.04, 0.035), Vector3((a + x) * 0.5, y + 1.0, z), M["haki_k"], false)
		x = float(g[1]) + 0.12
	if x1 > x + 0.05:
		w.box(Vector3(x1 - x, 1.0, 0.02), Vector3((x1 + x) * 0.5, y + 0.5, z), M["ic_alt"], false)
		w.box(Vector3(x1 - x, 0.04, 0.035), Vector3((x1 + x) * 0.5, y + 1.0, z), M["haki_k"], false)

## Merdivenin çarpışmaları ayrı katmanda (1<<3): oyuncu üstüne basar, kamera takılmaz.
static var _stair_body: StaticBody3D = null
static func _scol(w, size: Vector3, xf: Transform3D) -> void :
	if _stair_body == null or not is_instance_valid(_stair_body):
		_stair_body = StaticBody3D.new()
		_stair_body.name = "MerdivenCarpisma"
		_stair_body.collision_layer = 1 << 3
		_stair_body.collision_mask = 0
		w.geo_root.add_child(_stair_body)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = xf
	_stair_body.add_child(cs)

## Yalnızca kameranın çarptığı gövde (katman 1<<4): oyuncu/NPC/mermi etkilenmez.
## Merdiven boşluğunda kamera üst sahanlığın/kolun içinden geçip "zemin kafadan girmesin" diye.
static var _cam_body: StaticBody3D = null
static func _ccol(w, size: Vector3, xf: Transform3D) -> void :
	if _cam_body == null or not is_instance_valid(_cam_body):
		_cam_body = StaticBody3D.new()
		_cam_body.name = "MerdivenKameraEngel"
		_cam_body.collision_layer = 1 << 4
		_cam_body.collision_mask = 0
		w.geo_root.add_child(_cam_body)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = xf
	_cam_body.add_child(cs)

## Merdiven kolunun alt yüzü için kamera engeli (a alt uç, b üst uç).
static func _ramp_ccol(w, a: Vector3, b: Vector3, wd: float) -> void :
	var d: = b - a
	var ln: = d.length()
	var fwd: = d / ln
	var rt: = Vector3.UP.cross(fwd).normalized()
	var up: = fwd.cross(rt).normalized()
	if up.y < 0.0:
		up = - up
		rt = - rt
	_ccol(w, Vector3(wd, 0.4, ln), Transform3D(Basis(rt, up, fwd), (a + b) * 0.5 - up * 0.32))

## Pürüzsüz rampa çarpışması: a (alt uç) -> b (üst uç), genişlik wd.
static func _ramp_col(w, a: Vector3, b: Vector3, wd: float) -> void :
	var d: = b - a
	var ln: = d.length()
	var fwd: = d / ln
	var rt: = Vector3.UP.cross(fwd).normalized()
	if rt.length() < 0.5:
		rt = Vector3.RIGHT
	var up: = fwd.cross(rt).normalized()
	if up.y < 0.0:
		up = - up
		rt = - rt
	var bas: = Basis(rt, up, fwd)
	var c: = (a + b) * 0.5 - up * 0.1
	_scol(w, Vector3(wd, 0.2, ln + 0.25), Transform3D(bas, c - fwd * 0.12))

## Merdiven (Kling referansı): terrazzo basamaklı iki kol + ara sahanlık, korkuluk ve duvar tırabzanı.
## Kol: 10 basamak (0.36 x 0.18). A kolu kuzeye, B kolu güneye çıkar.
static func _stairs(w) -> void :
	var wx0: = HQ.position.x + 0.15
	var xa: = wx0 + 1.3
	var xdiv: = wx0 + 2.7
	var xb: = xdiv + 1.4
	var run: = 3.6
	var zs: = -130.0
	var ze: = zs - run
	var zland: = ze - 2.2
	for f in FLOORS - 1:
		var y: = f * FH + 0.12
		# A kolu
		_m(w, "merdiven_kol", Vector3(xa, y, zs), 0.0, false, 45.0)
		_ramp_col(w, Vector3(xa, y, zs + 0.05), Vector3(xa, y + 1.8, ze), 2.6)
		_m(w, "merdiven_korkuluk", Vector3(xdiv - 0.02, y, zs), 0.0, false, 40.0)
		_m(w, "duvar_tirabzan", Vector3(wx0, y, zs), 0.0, false, 40.0)
		# ara sahanlık
		var lw: = CORE_X1 - 0.09 - wx0
		w.box(Vector3(lw, 0.2, zs - run - zland), Vector3(wx0 + lw * 0.5, y + 1.7, (ze + zland) * 0.5), M["mozaik"], false)
		_scol(w, Vector3(lw, 0.2, ze - zland), Transform3D(Basis.IDENTITY, Vector3(wx0 + lw * 0.5, y + 1.7, (ze + zland) * 0.5)))
		_ccol(w, Vector3(lw, 0.3, ze - zland), Transform3D(Basis.IDENTITY, Vector3(wx0 + lw * 0.5, y + 1.65, (ze + zland) * 0.5)))
		_ramp_ccol(w, Vector3(xa, y, zs), Vector3(xa, y + 1.8, ze), 2.6)
		_ramp_ccol(w, Vector3(xb, y + 1.8, ze), Vector3(xb, y + 3.6, zs), 2.6)
		# B kolu
		_m(w, "merdiven_kol", Vector3(xb, y + 1.8, ze), PI, false, 45.0)
		_ramp_col(w, Vector3(xb, y + 1.8, ze - 0.05), Vector3(xb, y + 3.6, zs), 2.6)
		_m(w, "merdiven_korkuluk", Vector3(xdiv + 0.02, y + 1.8, ze), PI, false, 40.0)
		_m(w, "duvar_tirabzan", Vector3(CORE_X1 - 0.09, y + 1.8, ze), PI, false, 40.0)
		# kollar arası görünmez bölme (düşmeyi önler; kamera katmanı dışında)
		_scol(w, Vector3(0.12, FH, run - 0.2), Transform3D(Basis.IDENTITY, Vector3(xdiv, y + FH * 0.5 + 0.3, (zs + ze) * 0.5 - 0.1)))
		# sahanlık arkası duvar (boşluğu kapatır)
		_b(w, Vector3(lw, FH, 0.18), Vector3(wx0 + lw * 0.5, y + FH * 0.5 - 0.12, zland - 0.09), "ic")
		w.box(Vector3(lw, 1.0, 0.02), Vector3(wx0 + lw * 0.5, y + 2.2, zland + 0.01), M["ic_alt"], false)
		_b(w, Vector3(1.2, 0.04, 0.3), Vector3(wx0 + lw * 0.5, y + 1.8 + 2.6, (ze + zland) * 0.5), "tavan_isik", false)
		_omni(w, Vector3(wx0 + lw * 0.5, y + 1.8 + 2.2, (ze + zland) * 0.5), 9.0, 1.0)
	# en üst katta boşluğa düşmeyi önleyen korkuluk (A kolunun üstü)
	var ty: = (FLOORS - 1) * FH + 0.12
	_m(w, "sahanlik_korkuluk", Vector3(xa, ty, zs - 0.03), 0.0, false, 40.0)
	_scol(w, Vector3(2.7, 1.2, 0.1), Transform3D(Basis.IDENTITY, Vector3(xa, ty + 0.6, zs - 0.05)))
	# kat göstergeleri
	for f in FLOORS:
		w.label("KAT %d" % f if f > 0 else "ZEMİN", Vector3(CORE_X1 - 0.11, f * FH + 2.3, -127.0), 30, Color(0.2, 0.25, 0.15), - PI * 0.5, 0)

# ---------------------------------------------------------------- oda içerikleri
## Kling referanslarıyla Blender'da modellenen mobilya (assets/models/askeriye_mobilya).
static var _mob_cache: Dictionary = {}
static func _mob(id: String) -> ArrayMesh:
	if not _mob_cache.has(id):
		_mob_cache[id] = load("res://assets/models/askeriye_mobilya/%s.res" % id)
	return _mob_cache[id]

## Mobilya yerleştir: p zemin noktası, yaw ön yönü (+z'yi döndürür). col: çarpışma kutusu.
static func _m(w, id: String, p: Vector3, yaw: float, col: bool = true, vis: float = 38.0) -> void :
	var mesh: = _mob(id)
	if mesh == null:
		return
	var xf: = Transform3D(Basis(Vector3.UP, yaw), p)
	w.inst("mob_" + id, mesh, xf, vis, true)
	if col:
		var bb: = mesh.get_aabb()
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = Vector3(maxf(bb.size.x - 0.04, 0.05), maxf(bb.size.y, 0.05), maxf(bb.size.z - 0.04, 0.05))
		cs.shape = bs
		cs.transform = Transform3D(xf.basis, xf * bb.get_center())
		w._static_body.add_child(cs)

## Silah rafı + içindeki tüfekler (rafın yerel ekseninde).
static func _rack_full(w, p: Vector3, yaw: float) -> void :
	_m(w, "silah_rafi", p, yaw)
	var bas: = Basis(Vector3.UP, yaw)
	for k in 6:
		var id: = "mpt55" if k % 3 != 2 else ("bora" if k == 2 else "piyade")
		var d: Dictionary = WeaponModels.get_model(id)
		if d.is_empty():
			continue
		var local: = Vector3(-0.65 + 0.14 + k * 0.2, 0.5, 0.08)
		var gb: = bas * Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, - PI * 0.5)
		w.inst("ask_silah_" + id, d["mesh"], Transform3D(gb, p + bas * local), 30.0, false)

static func _crates(w, p: Vector3, yaw: float, n: int) -> void :
	for k in n:
		_m(w, "cephane_sandigi", p + Vector3(0, k * 0.41, 0), yaw + (0.04 if k % 2 else -0.03), k == 0)

static func _room(w, kind: String, r: Rect2, y: float, north: bool) -> void :
	var cx: = r.get_center().x
	var cz: = r.get_center().y
	var sgn: = 1.0 if north else -1.0
	var far_z: = r.position.y + 0.25 if north else r.end.y - 0.25
	var near_z: = r.end.y - 0.25 if north else r.position.y + 0.25
	var face_door: = 0.0 if north else PI
	var face_win: = PI if north else 0.0
	var x0: = r.position.x
	var x1: = r.end.x
	match kind:
		"kogus":
			var n: = int((r.size.x - 0.6) / 1.75)
			for i in n:
				var bx: = x0 + 0.95 + i * 1.75
				_m(w, "ranza", Vector3(bx, y, far_z + sgn * 1.02), face_door)
				_m(w, "sandik", Vector3(bx, y, far_z + sgn * 2.35), face_door)
				if absf(bx - cx) > 1.2:
					_m(w, "dolap", Vector3(bx, y, near_z - sgn * 0.3), face_win)
				if i < n - 1:
					_m(w, "komodin", Vector3(bx + 0.875, y, far_z + sgn * 0.25), face_door)
			w.box(Vector3(r.size.x * 0.75, 0.012, 1.6), Vector3(cx, y + 0.006, cz + sgn * 0.6), M["haki_k"], false)
			_m(w, "pano", Vector3(x0 - 0.05, y + 1.6, cz + sgn * 1.0), PI * 0.5, false)
			_m(w, "duvar_saati", Vector3(x1 + 0.05, y + 2.4, cz), - PI * 0.5, false)
		"yemekhane":
			for row in 3:
				for col in 2:
					var tx: = x0 + 4.2 + col * 8.0
					var tz: = far_z + sgn * (1.6 + row * 2.4)
					_m(w, "yemek_masasi", Vector3(tx, y, tz), 0.0)
					_m(w, "bank", Vector3(tx, y, tz - 0.62), 0.0)
					_m(w, "bank", Vector3(tx, y, tz + 0.62), PI)
			for k in 2:
				_m(w, "servis_tezgahi", Vector3(x0 + 5.0 + k * 2.1, y, near_z - sgn * 0.62), face_win)
			_m(w, "duvar_saati", Vector3(x1 + 0.05, y + 2.4, cz), - PI * 0.5, false)
			_m(w, "pano", Vector3(x0 - 0.05, y + 1.6, cz), PI * 0.5, false)
			_m(w, "cop_kovasi", Vector3(x0 + 2.5, y, near_z - sgn * 0.4), 0.0, false)
		"mutfak":
			for k in 3:
				_m(w, "ocak", Vector3(x0 + 2.0 + k * 1.35, y, far_z + sgn * 0.45), face_door)
			_m(w, "calisma_masasi", Vector3(cx - 1.0, y, cz), 0.0)
			_m(w, "calisma_masasi", Vector3(cx + 1.0, y, cz), 0.0)
			_m(w, "calisma_masasi", Vector3(x1 - 4.0, y, far_z + sgn * 0.4), face_door)
			for k in 2:
				_m(w, "buzdolabi", Vector3(x1 - 1.0 - k * 0.9, y, near_z - sgn * 0.42), face_win)
		"revir":
			for k in 3:
				_m(w, "hasta_yatagi", Vector3(x0 + 1.6 + k * 2.6, y, far_z + sgn * 1.05), face_door)
			_m(w, "ilac_dolabi", Vector3(x1 - 0.9, y, near_z - sgn * 0.3), face_win)
			_m(w, "ilac_dolabi", Vector3(x1 - 1.7, y, near_z - sgn * 0.3), face_win)
			_m(w, "lavabo", Vector3(x0 + 1.0, y, near_z - sgn * 0.25), face_win)
			_m(w, "ayna", Vector3(x0 + 1.0, y + 1.55, near_z - sgn * 0.02), face_win, false)
			_m(w, "calisma_masasi", Vector3(cx + 2.0, y, cz + sgn * 1.2), 0.0)
			_m(w, "sandalye", Vector3(cx + 2.0, y, cz + sgn * 1.85), PI if north else 0.0, false)
		"berber":
			for k in 2:
				var bz: = far_z + sgn * (2.0 + k * 2.4)
				_m(w, "berber_koltugu", Vector3(x0 + 1.4, y, bz), - PI * 0.5)
				_m(w, "ayna", Vector3(x0 + 0.06, y + 1.6, bz), PI * 0.5, false)
				_m(w, "lavabo", Vector3(x0 + 0.3, y, bz + sgn * 0.9), PI * 0.5)
			_m(w, "bank", Vector3(x1 - 0.5, y, cz), - PI * 0.5)
			_m(w, "vitrin", Vector3(cx + 1.5, y, near_z - sgn * 0.22), face_win)
		"depo":
			var rows: = int(r.size.x / 3.0)
			for i in rows:
				_shelf(w, Vector3(x0 + 1.5 + i * 3.0, y, cz), r.size.y - 3.0)
			for k in 3:
				_crates(w, Vector3(x0 + 2.0 + k * 1.0, y, near_z - sgn * 0.7), face_win, 3)
			_m(w, "sandik", Vector3(x1 - 1.2, y, near_z - sgn * 0.5), face_win)
		"camasir":
			for k in int((r.size.x - 1.0) / 0.72):
				_m(w, "camasir_makinesi", Vector3(x0 + 0.8 + k * 0.72, y, far_z + sgn * 0.35), face_door)
			_shelf(w, Vector3(x1 - 0.6, y, cz + sgn * 1.0), r.size.y - 4.5)
			_m(w, "calisma_masasi", Vector3(cx, y, cz + sgn * 0.8), 0.0)
		"dus":
			var nd: = int((r.size.x - 0.4) / 1.0)
			for k in nd:
				_m(w, "dus_kabini", Vector3(x0 + 0.65 + k * 1.0, y, far_z + sgn * 0.5), face_door)
			for k in int((r.size.x - 0.6) / 1.1):
				var lx: = x0 + 0.8 + k * 1.1
				if absf(lx - cx) < 1.0:
					continue
				_m(w, "lavabo", Vector3(lx, y, near_z - sgn * 0.25), face_win)
				_m(w, "ayna", Vector3(lx, y + 1.6, near_z - sgn * 0.03), face_win, false)
			w.box(Vector3(r.size.x, 0.012, r.size.y), Vector3(cx, y + 0.006, cz), M["beyaz"], false)
		"derslik":
			for row in 4:
				for col in 4:
					var dx: = x0 + 2.0 + col * 2.6
					var dz: = cz + (row - 1.5) * 1.7
					_m(w, "ogrenci_sirasi", Vector3(dx, y, dz), PI * 0.5)
			_m(w, "yazi_tahtasi", Vector3(x1 - 0.7, y, cz), - PI * 0.5)
			_m(w, "duvar_saati", Vector3(x0 - 0.05, y + 2.4, cz), PI * 0.5, false)
			_m(w, "pano", Vector3(x0 - 0.05, y + 1.5, cz + 2.5), PI * 0.5, false)
			_m(w, "makam_masasi", Vector3(x1 - 2.6, y, cz + sgn * 2.8), - PI * 0.5)
			w.label("HAREKÂT TEKNİĞİ - DERS 4", Vector3(x1 - 0.74, y + 1.45, cz), 18, Color(0.1, 0.15, 0.35), - PI * 0.5, 0)
		"spor":
			for k in 2:
				_m(w, "agirlik_sehpasi", Vector3(x0 + 3.0 + k * 4.5, y, far_z + sgn * 1.6), face_door)
			for k in 2:
				_m(w, "kum_torbasi", Vector3(x1 - 2.0 - k * 2.5, y + 0.85, cz + sgn * 1.0), 0.0, false)
			for k in 3:
				w.box(Vector3(2.0, 0.05, 1.0), Vector3(x0 + 3.0 + k * 4.0, y + 0.025, near_z - sgn * 1.4), M["haki_k"], false)
			_m(w, "bank", Vector3(x1 - 1.6, y, near_z - sgn * 0.3), face_win)
			_m(w, "duvar_saati", Vector3(x0 - 0.05, y + 2.3, cz), PI * 0.5, false)
		"kutuphane":
			for i in int((r.size.x - 0.4) / 1.25):
				_m(w, "kitaplik", Vector3(x0 + 0.8 + i * 1.25, y, far_z + sgn * 0.22), face_door)
			_m(w, "toplanti_masasi", Vector3(cx, y, cz + sgn * 1.4), 0.0)
			for k in 3:
				for s in [-1.0, 1.0]:
					_m(w, "sandalye", Vector3(cx - 1.2 + k * 1.2, y, cz + sgn * 1.4 + s * 0.95), 0.0 if s < 0 else PI, false)
		"makam", "komutan", "ofis", "personel":
			var big: = kind == "komutan"
			var dz: = far_z + sgn * 1.55
			if kind == "personel":
				_m(w, "danisma", Vector3(cx, y, cz - sgn * 0.2), face_door)
				_m(w, "makam_koltugu", Vector3(cx - 0.6, y, cz - sgn * 1.0), face_door, false)
				for k in 3:
					_m(w, "dosya_dolabi", Vector3(x0 + 0.6 + k * 0.55, y, far_z + sgn * 0.35), face_door)
				_m(w, "vitrin", Vector3(x1 - 0.8, y, far_z + sgn * 0.25), face_door)
				for k in 2:
					_m(w, "sandalye", Vector3(cx - 1.9 + k * 3.8, y, near_z - sgn * 1.3), face_win, false)
				w.label("ASKERE ALMA / PERSONEL", Vector3(x0 + 0.1, y + 2.2, cz), 30, Color(0.95, 0.9, 0.6), PI * 0.5, 4)
			else:
				_m(w, "makam_masasi", Vector3(cx, y, dz), face_door)
				_m(w, "makam_koltugu", Vector3(cx, y, dz - sgn * 0.85), face_door, false)
				_m(w, "misafir_koltugu", Vector3(cx - 0.8, y, dz + sgn * 1.55), face_win)
				_m(w, "misafir_koltugu", Vector3(cx + 0.8, y, dz + sgn * 1.55), face_win)
				_m(w, "vitrin", Vector3(x0 + 0.25, y, near_z - sgn * 1.2), PI * 0.5)
				_m(w, "dosya_dolabi", Vector3(x1 - 0.4, y, far_z + sgn * 0.4), - PI * 0.5)
			if big:
				_room_flag(w, Vector3(cx - 1.6, y, far_z + sgn * 0.25))
				_b(w, Vector3(0.04, 0.9, 1.2), Vector3(x0 + 0.04, y + 1.9, dz), "ahsap", false)
				_b(w, Vector3(0.05, 0.75, 1.05), Vector3(x0 + 0.06, y + 1.9, dz), "siyah", false)
				var tz: = near_z - sgn * 2.4
				_m(w, "toplanti_masasi", Vector3(cx + 3.6, y, tz), 0.0)
				for k in 4:
					for s in [-1.0, 1.0]:
						_m(w, "sandalye", Vector3(cx + 2.1 + k * 1.0, y, tz + s * 0.95), 0.0 if s < 0 else PI, false)
				w.box(Vector3(r.size.x - 1.0, 0.012, r.size.y - 1.0), Vector3(cx, y + 0.006, cz), M["kirmizi"], false)
			elif kind == "makam":
				_room_flag(w, Vector3(cx - 1.4, y, far_z + sgn * 0.25))
			# ortak ofis dekoru: saat, tablo, saksı, çöp kovası
			_m(w, "duvar_saati", Vector3(x1 + 0.05, y + 2.3, cz), - PI * 0.5, false)
			if kind != "personel":
				_m(w, "tablo", Vector3(x0 - 0.05, y + 1.75, cz + sgn * 0.6), PI * 0.5, false)
			_m(w, "saksi_bitki", Vector3(x1 - 0.45, y, near_z - sgn * 0.45), 0.0, false)
			_m(w, "cop_kovasi", Vector3(cx + 1.3, y, far_z + sgn * 1.0), 0.0, false)
		"lobi":
			_m(w, "danisma", Vector3(cx, y, cz + 0.4), face_win)
			_m(w, "makam_koltugu", Vector3(cx + 0.6, y, cz - 0.5), face_win, false)
			_room_flag(w, Vector3(cx - 4.2, y, near_z + 0.25))
			_tabela(w, Vector3(cx, y + 2.8, near_z - 0.1), 0.0, 4.0)
			_m(w, "saksi_bitki", Vector3(x0 + 0.5, y, near_z + 0.5), 0.0, false)
			_m(w, "saksi_bitki", Vector3(x1 - 0.5, y, near_z + 0.5), 0.0, false)
			_m(w, "duvar_saati", Vector3(cx + 3.0, y + 2.4, near_z - 0.03), 0.0, false)
			for s in [-1.0, 1.0]:
				_m(w, "misafir_koltugu", Vector3(cx + s * 4.6, y, cz + 2.6), - s * PI * 0.5)
				_m(w, "misafir_koltugu", Vector3(cx + s * 4.6, y, cz + 1.5), - s * PI * 0.5)
		"kantin":
			_m(w, "kantin_tezgahi", Vector3(x0 + 2.6, y, near_z - sgn * 0.75), face_win)
			_m(w, "buzdolabi", Vector3(x0 + 0.6, y, near_z - sgn * 0.42), face_win)
			_m(w, "vitrin", Vector3(x1 - 0.8, y, near_z - sgn * 0.25), face_win)
			_m(w, "cop_kovasi", Vector3(cx + 1.0, y, near_z - sgn * 0.3), 0.0, false)
			_m(w, "saksi_bitki", Vector3(x1 - 0.5, y, far_z + sgn * 0.4), 0.0, false)
			for k in 2:
				var tx: = x0 + 3.0 + k * 6.5
				_m(w, "yemek_masasi", Vector3(tx, y, far_z + sgn * 2.0), 0.0)
				_m(w, "bank", Vector3(tx, y, far_z + sgn * 2.0 - 0.62), 0.0)
				_m(w, "bank", Vector3(tx, y, far_z + sgn * 2.0 + 0.62), PI)
		"silahbakim":
			for k in 3:
				var tx: = x0 + 2.2 + k * 3.6
				_m(w, "calisma_masasi", Vector3(tx, y, cz), 0.0)
				_gun_prop(w, "mpt55", Vector3(tx - 0.4, y + 0.93, cz), PI * 0.5)
				_gun_prop(w, "piyade", Vector3(tx + 0.4, y + 0.93, cz + 0.15), PI * 0.5)
			for k in 2:
				_rack_full(w, Vector3(x0 + 2.0 + k * 1.6, y, far_z + sgn * 0.35), face_door)
			_crates(w, Vector3(x1 - 1.0, y, near_z - sgn * 0.5), face_win, 3)
		"brifing":
			_m(w, "toplanti_masasi", Vector3(cx + 0.6, y, cz), 0.0)
			for k in 5:
				for s in [-1.0, 1.0]:
					_m(w, "sandalye", Vector3(cx - 1.0 + k * 0.8, y, cz + s * 0.95), 0.0 if s < 0 else PI, false)
			_b(w, Vector3(0.06, 2.0, 3.6), Vector3(x0 + 0.1, y + 1.6, cz), "siyah", false)
			_b(w, Vector3(0.04, 1.8, 3.4), Vector3(x0 + 0.14, y + 1.6, cz), "ekran2", false)
			w.label("BÖLGE HAREKÂT PLANI", Vector3(x0 + 0.17, y + 2.3, cz), 26, Color(1, 1, 1), PI * 0.5, 0)
			_m(w, "yazi_tahtasi", Vector3(x0 + 1.0, y, cz + sgn * 3.2), PI * 0.5)
		"harekat":
			_m(w, "harita_masasi", Vector3(cx, y, cz + sgn * 0.6), 0.0)
			for k in 4:
				var sxp: = x0 + 3.0 + k * 5.5
				_m(w, "harekat_konsolu", Vector3(sxp, y, far_z + sgn * 0.6), face_door)
				_m(w, "makam_koltugu", Vector3(sxp, y, far_z + sgn * 1.35), face_win, false)
			_b(w, Vector3(0.05, 1.6, r.size.y - 3.0), Vector3(x0 + 0.05, y + 1.9, cz), "ekran2", false)
			_b(w, Vector3(0.08, 1.7, r.size.y - 2.9), Vector3(x0 + 0.02, y + 1.9, cz), "siyah", false)
		"muhabere":
			for k in int((r.size.x - 0.6) / 0.85):
				_m(w, "telsiz_dolabi", Vector3(x0 + 0.7 + k * 0.85, y, far_z + sgn * 0.35), face_door)
			_m(w, "harekat_konsolu", Vector3(cx, y, cz + sgn * 1.0), face_door)
			_m(w, "makam_koltugu", Vector3(cx, y, cz + sgn * 1.75), face_win, false)
		"arsiv":
			for i in int((r.size.x - 0.6) / 1.6):
				for j in 3:
					_m(w, "dosya_dolabi", Vector3(x0 + 0.9 + i * 1.6, y, far_z + sgn * (0.4 + j * 2.3)), face_door)
					_m(w, "dosya_dolabi", Vector3(x0 + 1.4 + i * 1.6, y, far_z + sgn * (0.4 + j * 2.3)), face_door)
			_m(w, "vitrin", Vector3(x1 - 0.6, y, near_z - sgn * 0.3), face_win)
		"istihbarat":
			for k in 3:
				var dx2: = x0 + 3.0 + k * 6.0
				_m(w, "harekat_konsolu", Vector3(dx2, y, cz), face_win)
				_m(w, "makam_koltugu", Vector3(dx2, y, cz - sgn * 0.75), face_win, false)
			_b(w, Vector3(0.04, 1.4, r.size.y - 3.0), Vector3(x1 - 0.06, y + 1.6, cz), "harita", false)
			w.label("GİZLİ", Vector3(x1 - 0.09, y + 2.55, cz), 40, Color(0.8, 0.05, 0.05), - PI * 0.5, 4)
			for k in 3:
				_m(w, "dosya_dolabi", Vector3(x1 - 0.5 - k * 0.55, y, near_z - sgn * 0.35), face_win)

static func _shelf(w, p: Vector3, depth: float, books: bool = false) -> void :
	for lv in 4:
		_b(w, Vector3(0.5, 0.04, depth), Vector3(p.x, p.y + 0.3 + lv * 0.55, p.z), "celik" if not books else "ahsap", lv == 0)
		var n: = int(depth / 0.6)
		for k in n:
			var c: String = "kum_torba" if not books else ["kirmizi", "mavi", "haki", "ahsap_a"][(k + lv) % 4]
			_b(w, Vector3(0.42, 0.35 if not books else 0.28, 0.45 if not books else 0.5), Vector3(p.x, p.y + 0.5 + lv * 0.55, p.z - depth * 0.5 + 0.35 + k * 0.6), c, false)
	_col(w, Vector3(0.5, 2.3, depth), p + Vector3(0, 1.15, 0))
	for s in [-1.0, 1.0]:
		_b(w, Vector3(0.5, 2.3, 0.04), Vector3(p.x, p.y + 1.15, p.z + s * depth * 0.5), "celik", false)

static func _rack(w, p: Vector3, depth: float) -> void :
	var n: = maxi(1, int(depth / 1.4))
	for k in n:
		_rack_full(w, Vector3(p.x - 0.1, p.y, p.z - depth * 0.5 + 0.7 + k * 1.4), - PI * 0.5)

static func _gun_prop(w, id: String, p: Vector3, yaw: float, standing: bool = false) -> void :
	var d: Dictionary = WeaponModels.get_model(id)
	if d.is_empty():
		return
	var bas: = Basis(Vector3.UP, yaw)
	if standing:
		bas = Basis(Vector3.RIGHT, - PI * 0.5) * Basis(Vector3.FORWARD, PI * 0.5)
	else:
		bas = bas * Basis(Vector3.FORWARD, PI * 0.5)
	w.inst("ask_silah_" + id, d["mesh"], Transform3D(bas, p), 40.0, false)

static func _room_flag(w, p: Vector3) -> void :
	w.cylinder(0.025, 2.4, p + Vector3(0, 1.2, 0), M["sari"], false)
	var q: = PlaneMesh.new()
	q.size = Vector2(0.9, 0.6)
	q.orientation = PlaneMesh.FACE_Z
	var mi: = MeshInstance3D.new()
	mi.mesh = q
	var fm: = StandardMaterial3D.new()
	fm.albedo_texture = flag_material().get_shader_parameter("tex")
	fm.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = fm
	mi.position = p + Vector3(0.47, 2.1, 0)
	mi.visibility_range_end = 40.0
	w.geo_root.add_child(mi)

# ---------------------------------------------------------------- dış alanlar
static func _parade(w) -> void :
	var r: = PARADE
	w.box(Vector3(r.size.x, 0.08, r.size.y), Vector3(r.get_center().x, 0.04, r.get_center().y), M["beton"], false)
	# boya çizgileri (sıra işaretleri)
	for k in 6:
		w.box(Vector3(r.size.x - 10.0, 0.01, 0.12), Vector3(r.get_center().x, 0.085, r.position.y + 8.0 + k * 4.0), M["beyaz"], false)
	_flag(w, Vector3(1350.0, 0, -108.5), 14.0, 4.2, 0.0)
	_b(w, Vector3(3.0, 0.5, 3.0), Vector3(1350.0, 0.25, -108.5), "beton")
	# tören kürsüsü
	_b(w, Vector3(14.0, 0.8, 3.0), Vector3(1350.0, 0.4, -69.0), "cephe2")
	_b(w, Vector3(14.0, 0.15, 3.4), Vector3(1350.0, 3.4, -69.5), "haki_k", false)
	for s in [-1.0, 1.0]:
		_b(w, Vector3(0.2, 2.6, 0.2), Vector3(1350.0 + s * 6.8, 2.1, -70.8), "celik")
	w.label("İÇTİMA ALANI", Vector3(1350.0, 3.15, -70.95), 40, Color(1, 1, 1), PI, 6)
	for sx in [-1.0, 1.0]:
		_b(w, Vector3(0.12, 1.4, 0.12), Vector3(1350.0 + sx * 2.6, 1.5, -70.3), "celik", false)
	_tabela(w, Vector3(1350.0, 2.2, -70.42), PI, 6.0)
	for k in 3:
		_b(w, Vector3(14.0, 0.25, 0.4), Vector3(1350.0, 0.12 + k * 0.0, -67.3 + k * 0.4), "beton")
	# çiçeklik ve ağaçlar
	for k in 8:
		YeniBolge._tree(w, Vector3(r.position.x - 2.0, 0.0, r.position.y + 2.0 + k * 5.0))
		YeniBolge._tree(w, Vector3(r.end.x + 2.0, 0.0, r.position.y + 2.0 + k * 5.0))
	w.label("ŞEHİTLER ÖLMEZ, VATAN BÖLÜNMEZ", Vector3(1350.0, 3.8, -71.32), 44, Color(1, 0.85, 0.3), PI, 6)

static func _parking(w) -> void :
	var r: = PARK
	w.box(Vector3(r.size.x, 0.06, r.size.y), Vector3(r.get_center().x, 0.03, r.get_center().y), M["asfalt"], false)
	# park çizgileri: iki sıra, 4.5 m aralık
	for row in 2:
		var zx: = r.position.x + 9.0 + row * 38.0
		var z: = r.position.y + 4.0
		while z < r.end.y - 2.0:
			w.box(Vector3(10.0, 0.01, 0.12), Vector3(zx, 0.065, z), M["beyaz"], false)
			z += 5.0
	# hangar / sundurma (araç parkı üstü)
	for row in 2:
		var hx: = r.position.x + 9.0 + row * 38.0
		var z0: = r.position.y + 4.0
		var z1: = r.end.y - 4.0
		var zz: = z0
		while zz <= z1 + 0.1:
			for s in [-1.0, 1.0]:
				_b(w, Vector3(0.25, 4.6, 0.25), Vector3(hx + s * 5.6, 2.3, zz), "celik")
			zz += 10.0
		_b(w, Vector3(12.4, 0.2, z1 - z0 + 1.0), Vector3(hx, 4.7, (z0 + z1) * 0.5), "haki", false)
	w.label("MOTORLU ARAÇ PARKI", Vector3(r.position.x + 9.0, 5.1, r.position.y + 3.4), 48, Color(1, 1, 1), PI, 6)
	# akaryakıt istasyonu küçük tank
	w.cylinder(1.4, 5.0, Vector3(r.end.x - 4.0, 2.5, r.position.y + 6.0), M["haki"], true)
	_sign(w, Vector3(r.end.x - 4.0, 1.6, r.position.y + 7.5), 0.0, "AKARYAKIT", "Sigara içmek yasaktır", true, 2.2)

static func _armory(w) -> void :
	var r: = ARMORY
	var h: = 4.0
	# toprak örtülü sığınak
	_b(w, Vector3(r.size.x + 4.0, 0.2, r.size.y + 4.0), Vector3(r.get_center().x, 0.1, r.get_center().y), "beton")
	_wall_x(w, r.position.x, r.end.x, r.position.y, 0.0, h, 0.6, "beton", [[r.get_center().x - 1.6, r.get_center().x + 1.6, 3.0]])
	_wall_x(w, r.position.x, r.end.x, r.end.y, 0.0, h, 0.6, "beton")
	_wall_z(w, r.position.y, r.end.y, r.position.x, 0.0, h, 0.6, "beton")
	_wall_z(w, r.position.y, r.end.y, r.end.x, 0.0, h, 0.6, "beton")
	_b(w, Vector3(r.size.x + 1.0, 0.5, r.size.y + 1.0), Vector3(r.get_center().x, h + 0.25, r.get_center().y), "beton")
	# toprak tepesi
	w.box(Vector3(r.size.x + 6.0, 1.2, r.size.y + 4.0), Vector3(r.get_center().x, h + 1.0, r.get_center().y + 1.0), M["cim"], false)
	w.box(Vector3(r.size.x + 2.0, 0.8, r.size.y), Vector3(r.get_center().x, h + 1.8, r.get_center().y + 1.0), M["cim"], false)
	_b(w, Vector3(r.size.x + 2.0, 1.3, 0.6), Vector3(r.get_center().x, h + 0.9, r.position.y - 0.3), "beton", false)
	w.label("CEPHANELİK", Vector3(r.get_center().x, h + 0.9, r.position.y - 0.62), 60, Color(1, 1, 1), PI, 6)
	_sign(w, Vector3(r.get_center().x + 4.0, 1.8, r.position.y - 0.32), PI, "YASAK BÖLGE", "Yetkisiz giriş: ateş açılır", true, 2.6)
	# çelik kapı çerçevesi
	_b(w, Vector3(3.6, 0.3, 0.7), Vector3(r.get_center().x, 3.15, r.position.y), "celik", false)
	# iç: silah rafları ve cephane sandıkları
	for k in 7:
		_rack_full(w, Vector3(r.position.x + 0.75, 0.2, r.position.y + 2.0 + k * 1.5), PI * 0.5)
		_rack_full(w, Vector3(r.end.x - 0.75, 0.2, r.position.y + 2.0 + k * 1.5), - PI * 0.5)
	for k in 8:
		_crates(w, Vector3(r.get_center().x - 4.2 + k * 1.2, 0.2, r.end.y - 1.0), PI, 3 if k % 3 else 2)
	_m(w, "harita_masasi", Vector3(r.get_center().x, 0.2, r.get_center().y), 0.0)
	_omni(w, Vector3(r.get_center().x, 3.4, r.get_center().y), 14.0, 1.0)
	# iç tel çit
	var fx0: = r.position.x - 5.0
	var fx1: = r.end.x + 1.5
	var fz0: = r.position.y - 7.0
	for seg in [[Vector3(fx0, 0, fz0), Vector3(r.get_center().x - 3.0, 0, fz0)], [Vector3(r.get_center().x + 3.0, 0, fz0), Vector3(fx1, 0, fz0)],
			[Vector3(fx0, 0, fz0), Vector3(fx0, 0, r.end.y + 1.5)]]:
		var a: Vector3 = seg[0]
		var b: Vector3 = seg[1]
		var mid: = (a + b) * 0.5
		var horiz: = absf(b.x - a.x) > 0.1
		var ln: = a.distance_to(b)
		var tel: = Tex.color_mat(Color(0.5, 0.52, 0.5, 0.45), 0.4, 0.7)
		tel.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		w.box(Vector3(ln, 2.4, 0.04) if horiz else Vector3(0.04, 2.4, ln), mid + Vector3(0, 1.2, 0), tel, true)
		var d: = 0.0
		while d <= ln:
			var p: = a + (b - a).normalized() * d
			_b(w, Vector3(0.08, 2.6, 0.08), p + Vector3(0, 1.3, 0), "celik", false)
			d += 3.0
	_booth(w, Vector3(r.get_center().x - 5.0, 0, fz0 - 2.0), PI)

static func _range(w) -> void :
	var r: = RANGE
	w.box(Vector3(r.size.x, 0.04, r.size.y), Vector3(r.get_center().x, 0.02, r.get_center().y), M["toprak"], false)
	# atış hattı sundurması
	var lx: = r.position.x + 6.0
	_b(w, Vector3(6.0, 0.2, r.size.y - 4.0), Vector3(lx, 3.3, r.get_center().y), "haki", false)
	for k in 5:
		_b(w, Vector3(0.2, 3.3, 0.2), Vector3(lx - 2.8, 1.65, r.position.y + 3.0 + k * 10.0), "celik")
		_b(w, Vector3(0.2, 3.3, 0.2), Vector3(lx + 2.8, 1.65, r.position.y + 3.0 + k * 10.0), "celik")
	_b(w, Vector3(6.0, 0.15, r.size.y - 4.0), Vector3(lx, 0.08, r.get_center().y), "beton")
	# şeritler: kum torbası mevzileri ve hedefler
	for k in 8:
		var z: = r.position.y + 4.0 + k * 5.4
		_b(w, Vector3(0.9, 0.7, 1.8), Vector3(lx + 3.6, 0.35, z), "kum_torba")
		w.label(str(k + 1), Vector3(lx + 2.9, 2.9, z), 48, Color(1, 0.9, 0.2), - PI * 0.5, 6)
		var tx: = r.end.x - 10.0 - (k % 3) * 18.0
		_b(w, Vector3(0.1, 1.2, 0.1), Vector3(tx, 0.6, z - 0.35), "ahsap", false)
		_b(w, Vector3(0.1, 1.2, 0.1), Vector3(tx, 0.6, z + 0.35), "ahsap", false)
		_b(w, Vector3(0.05, 1.0, 0.8), Vector3(tx, 1.6, z), "hedef", true)
		w.cylinder(0.2, 0.02, Vector3(tx - 0.03, 1.75, z), M["siyah"], false)
		_b(w, Vector3(0.02, 0.45, 0.3), Vector3(tx - 0.04, 1.35, z), "siyah", false)
		w.label("%d m" % int(tx - lx), Vector3(tx - 0.06, 0.4, z), 22, Color(0.1, 0.1, 0.1), - PI * 0.5, 0)
	# toprak set
	w.box(Vector3(5.0, 4.0, r.size.y), Vector3(r.end.x - 2.5, 2.0, r.get_center().y), M["toprak"], true)
	_sign(w, Vector3(lx - 3.4, 2.2, r.position.y + 1.0), - PI * 0.5, "ATIŞ POLİGONU", "Kırmızı bayrak: atış var", true, 2.8)
	w.cylinder(0.04, 6.0, Vector3(lx - 3.0, 3.0, r.end.y - 1.0), M["celik"], false)
	_b(w, Vector3(0.02, 0.6, 0.9), Vector3(lx - 3.0, 5.6, r.end.y - 0.5), "kirmizi", false)

static func _obstacle(w) -> void :
	var r: = OBSTACLE
	w.box(Vector3(r.size.x, 0.04, r.size.y), Vector3(r.get_center().x, 0.02, r.get_center().y), M["toprak"], false)
	var z: = r.position.y + 5.0
	var k: = 0
	while z < r.end.y - 3.0:
		match k % 4:
			0:
				_b(w, Vector3(r.size.x - 8.0, 1.8, 0.3), Vector3(r.get_center().x, 0.9, z), "ahsap")
			1:
				for i in 6:
					for j in 2:
						w.cylinder(0.4, 0.25, Vector3(r.position.x + 6.0 + i * 3.0, 0.12, z + j * 0.9), M["lastik"], false)
			2:
				for i in 4:
					_b(w, Vector3(0.12, 0.9, 0.12), Vector3(r.position.x + 6.0 + i * 5.0, 0.45, z), "ahsap", false)
				_b(w, Vector3(r.size.x - 10.0, 0.06, 0.06), Vector3(r.get_center().x, 0.85, z), "ahsap", false)
			3:
				_b(w, Vector3(r.size.x - 8.0, 0.8, 0.4), Vector3(r.get_center().x, 0.4, z), "kum_torba")
		z += 6.0
		k += 1
	w.label("ENGEL PARKURU", Vector3(r.get_center().x, 2.6, r.position.y + 1.0), 40, Color(1, 1, 1), PI, 6)

static func _tower(w, p2: Vector2, i: int) -> void :
	var p: = Vector3(p2.x, 0, p2.y)
	var hh: = TOWER_H
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_b(w, Vector3(0.3, hh, 0.3), p + Vector3(sx * 1.4, hh * 0.5, sz * 1.4), "celik", true)
	# çapraz destekler
	for s in [-1.0, 1.0]:
		_b(w, Vector3(0.08, 0.08, 4.2), p + Vector3(s * 1.4, hh * 0.45, 0), "celik", false)
		_b(w, Vector3(4.2, 0.08, 0.08), p + Vector3(0, hh * 0.45, s * 1.4), "celik", false)
	_b(w, Vector3(3.6, 0.25, 3.6), p + Vector3(0, hh, 0), "beton")
	# kabin duvarları (bel hizası) + çatı
	for s in [-1.0, 1.0]:
		_b(w, Vector3(3.6, 1.1, 0.12), p + Vector3(0, hh + 0.65, s * 1.75), "haki")
		_b(w, Vector3(0.12, 1.1, 3.6), p + Vector3(s * 1.75, hh + 0.65, 0), "haki")
		for t in [-1.0, 1.0]:
			_b(w, Vector3(0.12, 1.4, 0.12), p + Vector3(s * 1.75, hh + 1.9, t * 1.75), "celik", false)
	_b(w, Vector3(4.2, 0.2, 4.2), p + Vector3(0, hh + 2.7, 0), "haki_k", false)
	w.box(Vector3(4.3, 0.06, 4.3), p + Vector3(0, hh + 2.82, 0), M["cati"], false)
	# merdiven (görsel)
	for k in int(hh / 0.4):
		_b(w, Vector3(0.6, 0.05, 0.05), p + Vector3(0, 0.3 + k * 0.4, 1.95), "celik", false)
	for s in [-1.0, 1.0]:
		_b(w, Vector3(0.05, hh, 0.05), p + Vector3(s * 0.3, hh * 0.5, 1.95), "celik", false)
	w.label("%d" % (i + 1), p + Vector3(0, hh + 2.5, 1.86), 48, Color(1, 1, 1), 0.0, 6)
	# projektör: içe doğru, gece yanar
	var inward: = (Vector3(C.get_center().x, 0, C.get_center().y) - p).normalized()
	var sp: = SpotLight3D.new()
	sp.position = p + Vector3(0, hh + 2.3, 0) + inward * 1.6
	sp.look_at_from_position(sp.position, p + inward * 30.0, Vector3.UP)
	sp.spot_range = 55.0
	sp.spot_angle = 22.0
	sp.light_energy = 0.0
	sp.light_color = Color(1.0, 0.97, 0.88)
	sp.shadow_enabled = false
	sp.distance_fade_enabled = true
	sp.distance_fade_begin = 140.0
	sp.distance_fade_length = 20.0
	w.geo_root.add_child(sp)
	w.night_lights.append(sp)
	w.cylinder(0.22, 0.4, sp.position, M["siyah"], false)

static func _details(w) -> void :
	# sokak lambaları iç yollar boyunca
	var x: = GATE.x + 10.0
	while x < 1392.0:
		YeniBolge._lamp(w, Vector3(x, 0.0, ROAD_Z - 6.8), 0.0)
		YeniBolge._lamp(w, Vector3(x, 0.0, ROAD_Z + 6.8), PI)
		x += 26.0
	var z: = -100.0
	while z < 50.0:
		YeniBolge._lamp(w, Vector3(1300.8, 0.0, z), PI * 0.5)
		z += 26.0
	# su deposu
	var wt: = Vector3(1420.0, 0, -125.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_b(w, Vector3(0.25, 9.0, 0.25), wt + Vector3(sx * 1.8, 4.5, sz * 1.8), "celik", true)
	w.cylinder(2.6, 3.6, wt + Vector3(0, 10.8, 0), M["haki"], false)
	w.label("SU DEPOSU", wt + Vector3(0, 10.8, -2.62), 40, Color(1, 1, 1), PI, 6)
	# jeneratör binası
	_b(w, Vector3(8.0, 3.2, 6.0), Vector3(1410.0, 1.6, -138.0), "cephe2")
	w.label("JENERATÖR", Vector3(1410.0, 2.6, -134.98), 34, Color(1, 1, 1), 0.0, 4)
	# kum torbası mevzileri kapı arkasında
	for s in [-1.0, 1.0]:
		for k in 5:
			_b(w, Vector3(0.9, 0.35, 0.5), Vector3(GATE.x + 8.0, 0.18 + (k % 2) * 0.35, ROAD_Z + s * 9.0 + (k - 2) * 0.55), "kum_torba")
	# bank, çöp, ağaç sıraları
	var zz: = C.position.y + 8.0
	while zz < C.end.y - 6.0:
		YeniBolge._tree(w, Vector3(C.position.x + 4.0, 0.0, zz))
		zz += 14.0
	_sign(w, Vector3(1300.0, 1.8, -58.0), PI * 0.5, "← KARARGÂH  ·  POLİGON →", "Otopark ↓  Cephanelik →", false, 3.6)

## Atış poligonu hedefleri: [merkez, şerit no]
static func hedefler() -> Array:
	var out: = []
	var r: = RANGE
	for k in 8:
		var z: = r.position.y + 4.0 + k * 5.4
		var tx: = r.end.x - 10.0 - (k % 3) * 18.0
		out.append([Vector3(tx, 1.6, z), k])
	return out

## Askeriye sistemi ve diğer modüllerin kullandığı noktalar.
static func _points(w) -> void :
	var rooms: = {}
	for rm in ROOMS:
		var f: int = rm[0]
		var a: float = rm[1]
		var b: float = rm[2]
		var north: bool = rm[3]
		var rz0: = HQ.position.y if north else COR_Z1
		var rz1: = COR_Z0 if north else HQ.end.y
		rooms["%s_%d_%d" % [rm[5], f, int(a)]] = {"ad": rm[4], "tur": rm[5], "kat": f, "rect": Rect2(a, rz0, b - a, rz1 - rz0), "y": f * FH + 0.12, "kuzey": north}
	w.points["askeriye"] = {
		"alan": C, "kara": LAND, "kapi": GATE, "kapi_yari": GATE_HALF, "yol_z": ROAD_Z,
		"nizamiye": NIZAMIYE, "hq": HQ, "kat_h": FH, "kat_sayi": FLOORS, "cephanelik": ARMORY, "poligon": RANGE,
		"otopark": PARK, "ictima": PARADE, "parkur": OBSTACLE, "kuleler": TOWERS, "kule_h": TOWER_H, "odalar": rooms,
		"kor_z": [COR_Z0, COR_Z1], "atis_hatti": Vector3(RANGE.position.x + 9.6, 0, RANGE.position.y + 4.0),
		"personel_masa": Vector3(1382.0, 0.12, -119.8), "komutan_masa": Vector3(1366.0, FH * 3 + 0.12, -119.4)}
