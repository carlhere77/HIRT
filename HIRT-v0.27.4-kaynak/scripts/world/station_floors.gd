class_name StationFloors
extends RefCounted
## v0.44.0: Emniyet Müdürlüğü artık 4 katlı bir bina.
##   Zemin kat  — kapalı otopark: ekip araçları, zırhlılar, Özel Harekât birimi
##   1. kat     — giriş: danışma, ihbar, şikâyet, kayıp (eski PD_O katı, InteriorBuilder kurar)
##   2. kat     — müdürlük: Emniyet Müdürü, Müdür Yardımcısı, Başkomiser ve ekipleri
##   3. kat     — operasyon merkezi: video duvarı, konsollar, takip odası, brifing, telsiz
## Katlar dünyada aynı x,z üzerinde, aralarında 10 m boşlukla üst üste kurulu kapalı kutular (ışıklar
## birbirine sızmasın diye). Katlar arasında asansörle (ışınlanma) geçilir; asansörler kat planında
## güney duvarında, kapıları kuzeye bakar.

const O: = InteriorBuilder.PD_O
const FLOOR_Y: = {"garaj": 30.0, "giris": 0.0, "mudurluk": 10.0, "operasyon": 20.0}
const ORDER: = ["garaj", "giris", "mudurluk", "operasyon"]
const FLOOR_NAME: = {"garaj": "Zemin Kat — Otopark · Özel Harekât", "giris": "1. Kat — Giriş · Danışma · İhbar · Kayıp",
	"mudurluk": "2. Kat — Müdürlük", "operasyon": "3. Kat — Operasyon Merkezi"}
const FLOOR_UPPER: = {"garaj": "ZEMİN KAT — OTOPARK · ÖZEL HAREKÂT", "giris": "1. KAT — GİRİŞ", "mudurluk": "2. KAT — MÜDÜRLÜK", "operasyon": "3. KAT — OPERASYON MERKEZİ"}
const FLOOR_SHORT: = {"garaj": "Z", "giris": "1", "mudurluk": "2", "operasyon": "3"}

## v0.44.1: zemin kat otoparkı artık gerçek bir yeraltı katı: binanın sağ tarafındaki rampadan araçla inilip
## çıkılır. Yerel düzen eskisiyle aynı (x −21…21, z −10…9); kuzey duvarındaki rampa ağzı binanın altına bakar.
const GARAGE_F: = Vector3(63.9, -5.4, 39.3)
const RAMP_X0: = 77.2          # rampa şeridi (dünya) x 77.2…83.7
const RAMP_X1: = 83.7
const RAMP_Z0: = 9.5           # kaldırım bitişi (zemin seviyesi)
const RAMP_Z1: = 29.3          # otopark kuzey duvarı (−5.4)

static func floor_origin(key: String) -> Vector3:
	if key == "dis":
		return Vector3.ZERO
	if key == "garaj":
		return GARAGE_F
	return O + Vector3(0, FLOOR_Y[key], 0)

static func in_garage(p: Vector3) -> bool:
	var l: = p - GARAGE_F
	return l.y > -1.0 and l.y < 5.0 and l.x > -21.5 and l.x < 21.5 and l.z > -10.5 and l.z < 9.5

## Asansörden inen oyuncunun durduğu yer (yerel) ve bakış yönü; giriş katında asansör x=4 duvarında
static func arrive_point(key: String) -> Array:
	if key == "giris":
		return [O + Vector3(10.9, 0.05, 7.6), - PI * 0.5]
	return [floor_origin(key) + Vector3(0, 0.05, 6.3), PI]

static func call_point(key: String) -> Vector3:
	if key == "giris":
		return O + Vector3(11.3, 0, 7.6)
	return floor_origin(key) + Vector3(0, 0, 6.85)

static func floor_of(p: Vector3) -> String:
	if in_garage(p):
		return "garaj"
	var dy: = p.y - O.y
	if dy < 6.0:
		return "giris"
	if dy < 16.0:
		return "mudurluk"
	if dy < 26.0:
		return "operasyon"
	return "garaj"


# ------------------------------------------------------------------ yardımcılar
static func _wall(w: WorldBuilder, a: Vector3, b: Vector3, y0: float, h: float, mat: Material, gaps: Array = [], t: float = 0.2, dh: float = 2.25) -> void:
	var along_x: = absf(b.x - a.x) > absf(b.z - a.z)
	var length: = absf(b.x - a.x) if along_x else absf(b.z - a.z)
	var dir: = (b - a).normalized()
	var cuts: Array = [0.0]
	var sg: = gaps.duplicate()
	sg.sort_custom(func(x, y): return x[0] < y[0])
	for g in sg:
		cuts.append(g[0])
		cuts.append(g[1])
	cuts.append(length)
	for i in range(0, cuts.size(), 2):
		var s0: float = cuts[i]
		var s1: float = cuts[i + 1]
		if s1 - s0 < 0.02:
			continue
		var mid: Vector3 = a + dir * ((s0 + s1) * 0.5)
		w.box(Vector3(s1 - s0, h, t) if along_x else Vector3(t, h, s1 - s0), Vector3(mid.x, y0 + h * 0.5, mid.z), mat)
	for g in sg:
		var gl: float = g[1] - g[0]
		var m: Vector3 = a + dir * ((g[0] + g[1]) * 0.5)
		var lh: = h - dh
		if lh > 0.02:
			w.box(Vector3(gl, lh, t) if along_x else Vector3(t, lh, gl), Vector3(m.x, y0 + dh + lh * 0.5, m.z), mat)

## Kapı kasası (ve istenirse açık duran kanat)
static func _frame(w: WorldBuilder, a: Vector3, b: Vector3, s0: float, s1: float, y0: float, trim: Material, t: float = 0.2, dh: float = 2.25) -> void:
	var along_x: = absf(b.x - a.x) > absf(b.z - a.z)
	var dir: = (b - a).normalized()
	var dep: = t + 0.06
	for sv in [s0 + 0.04, s1 - 0.04]:
		var c: Vector3 = a + dir * sv
		w.box(Vector3(0.08, dh, dep) if along_x else Vector3(dep, dh, 0.08), Vector3(c.x, y0 + dh * 0.5, c.z), trim, false)
	var m: Vector3 = a + dir * ((s0 + s1) * 0.5)
	w.box(Vector3(s1 - s0, 0.1, dep) if along_x else Vector3(dep, 0.1, s1 - s0), Vector3(m.x, y0 + dh - 0.05, m.z), trim, false)

## Cam bölme: dikmeler, ortada buzlu bant, üstte duvar rengi başlık; gaps = kapı boşlukları
static func _glass_wall(w: WorldBuilder, a: Vector3, b: Vector3, y0: float, h: float, top_mat: Material, gaps: Array = [], dh: float = 2.4) -> void:
	var glass: = Tex.color_mat(Color(0.7, 0.82, 0.88, 0.22), 0.03, 0.2)
	var frost: = Tex.color_mat(Color(0.92, 0.95, 0.97, 0.75), 0.4)
	var mull: = Tex.color_mat(Color(0.18, 0.19, 0.21), 0.35, 0.7)
	var along_x: = absf(b.x - a.x) > absf(b.z - a.z)
	var length: = absf(b.x - a.x) if along_x else absf(b.z - a.z)
	var dir: = (b - a).normalized()
	var cuts: Array = [0.0]
	var sg: = gaps.duplicate()
	sg.sort_custom(func(x, y): return x[0] < y[0])
	for g in sg:
		cuts.append(g[0])
		cuts.append(g[1])
	cuts.append(length)
	for i in range(0, cuts.size(), 2):
		var s0: float = cuts[i]
		var s1: float = cuts[i + 1]
		if s1 - s0 < 0.05:
			continue
		var mid: Vector3 = a + dir * ((s0 + s1) * 0.5)
		var L: = s1 - s0
		w.box(Vector3(L, dh, 0.03) if along_x else Vector3(0.03, dh, L), Vector3(mid.x, y0 + dh * 0.5, mid.z), glass)
		w.box(Vector3(L, 0.35, 0.035) if along_x else Vector3(0.035, 0.35, L), Vector3(mid.x, y0 + 1.25, mid.z), frost, false)
		var n: = maxi(1, int(round(L / 1.2)))
		for k in n + 1:
			var p: Vector3 = a + dir * (s0 + L * k / n)
			w.box(Vector3(0.05, dh, 0.07) if along_x else Vector3(0.07, dh, 0.05), Vector3(p.x, y0 + dh * 0.5, p.z), mull, false)
	w.box(Vector3(length, 0.06, 0.08) if along_x else Vector3(0.08, 0.06, length), (a + b) * 0.5 + Vector3(0, y0 + 0.03 - a.y, 0), mull, false)
	var lh: = h - dh
	var mm: = (a + b) * 0.5
	w.box(Vector3(length, lh, 0.16) if along_x else Vector3(0.16, lh, length), Vector3(mm.x, y0 + dh + lh * 0.5, mm.z), top_mat)

## Dış duvarın iç yüzünde pencereler (gün ışığı panelleri, kasa, denizlik, yarı inik jaluzi)
static func _windows(w: WorldBuilder, a: Vector3, b: Vector3, y0: float, n_in: Vector3, segs: Array, sky: Material, frame: Material) -> void:
	var along_x: = absf(b.x - a.x) > absf(b.z - a.z)
	var dir: = (b - a).normalized()
	var blind: = Tex.color_mat(Color(0.86, 0.87, 0.86), 0.6)
	for sg in segs:
		var s0: float = sg[0]
		var s1: float = sg[1]
		var n: = maxi(1, int((s1 - s0) / 2.2))
		var step: = (s1 - s0) / n
		for k in n:
			var c: Vector3 = a + dir * (s0 + step * (k + 0.5)) + n_in * 0.11
			var wd: = step - 0.5
			var sz: = Vector3(wd, 1.75, 0.02) if along_x else Vector3(0.02, 1.75, wd)
			w.box(sz, Vector3(c.x, y0 + 1.85, c.z), sky, false)
			var fz: = Vector3(wd + 0.12, 0.08, 0.06) if along_x else Vector3(0.06, 0.08, wd + 0.12)
			w.box(fz, Vector3(c.x, y0 + 2.75, c.z) + n_in * 0.02, frame, false)
			w.box(Vector3(wd + 0.2, 0.05, 0.22) if along_x else Vector3(0.22, 0.05, wd + 0.2), Vector3(c.x, y0 + 0.95, c.z) + n_in * 0.08, frame, false)
			for sv in [-wd * 0.5, 0.0, wd * 0.5]:
				var p: Vector3 = c + dir * sv + n_in * 0.02
				w.box(Vector3(0.06, 1.8, 0.06), Vector3(p.x, y0 + 1.85, p.z), frame, false)
			# jaluzi üst üçte bir
			for j in 6:
				w.box(Vector3(wd, 0.035, 0.05) if along_x else Vector3(0.05, 0.035, wd), Vector3(c.x, y0 + 2.62 - j * 0.09, c.z) + n_in * 0.05, blind, false)

## Kabuk: döşeme, tavan, dış duvarlar ve tavandaki ışık panelleri
static func _shell(w: WorldBuilder, F: Vector3, x0: float, x1: float, z0: float, z1: float, H: float, floor_m: Material, wall_m: Material, ceil_m: Material, north_gaps: Array = [], gap_h: float = 2.25) -> void:
	var cx: = (x0 + x1) * 0.5
	var cz: = (z0 + z1) * 0.5
	w.box(Vector3(x1 - x0 + 0.6, 0.3, z1 - z0 + 0.6), F + Vector3(cx, -0.15, cz), floor_m)
	w.box(Vector3(x1 - x0 + 0.6, 0.3, z1 - z0 + 0.6), F + Vector3(cx, H + 0.15, cz), ceil_m)
	_wall(w, F + Vector3(x0, 0, z0), F + Vector3(x1, 0, z0), F.y, H, wall_m, north_gaps, 0.3, gap_h)
	for seg in [[Vector3(x0, 0, z1), Vector3(x1, 0, z1)], [Vector3(x0, 0, z0), Vector3(x0, 0, z1)], [Vector3(x1, 0, z0), Vector3(x1, 0, z1)]]:
		_wall(w, F + seg[0], F + seg[1], F.y, H, wall_m, [], 0.3)

static func _ceiling_lights(w: WorldBuilder, F: Vector3, x0: float, x1: float, z0: float, z1: float, H: float, step: float = 3.0, col: Color = Color(1.0, 0.98, 0.94)) -> void:
	var lm: = Tex.emissive_mat(col, 1.5)
	var x: = x0 + step * 0.5
	while x < x1:
		var z: = z0 + step * 0.5
		while z < z1:
			w.box(Vector3(0.6, 0.03, 0.6), F + Vector3(x, H - 0.015, z), lm, false)
			z += step
		x += step

static func _light(w: WorldBuilder, p: Vector3, rng_m: float = 6.0, e: float = 0.9, col: Color = Color(1.0, 0.95, 0.88)) -> void:
	InteriorBuilder.omni(w, p, rng_m, e, col)

static func _rot(yaw: float, v: Vector3) -> Vector3:
	return Basis(Vector3.UP, yaw) * v

## Ofis koltuğu (yaw: oturanın baktığı yön; 0 = +z)
static func _chair(w: WorldBuilder, p: Vector3, yaw: float, fabric: Material, exec: bool = false) -> void:
	var metal: = Tex.color_mat(Color(0.2, 0.2, 0.22), 0.35, 0.7)
	var sh: = 1.25 if exec else 1.0
	w.box(Vector3(0.5, 0.08, 0.48), p + Vector3(0, 0.46, 0), fabric, false, yaw)
	w.box(Vector3(0.48, 0.55 * sh, 0.07), p + _rot(yaw, Vector3(0, 0.0, -0.24)) + Vector3(0, 0.78 + 0.13 * (sh - 1.0), 0), fabric, false, yaw)
	if exec:
		w.box(Vector3(0.3, 0.14, 0.08), p + _rot(yaw, Vector3(0, 0, -0.25)) + Vector3(0, 1.22, 0), fabric, false, yaw)
		for s in [-1.0, 1.0]:
			w.box(Vector3(0.06, 0.05, 0.36), p + _rot(yaw, Vector3(s * 0.27, 0, -0.02)) + Vector3(0, 0.66, 0), metal, false, yaw)
	w.cylinder(0.03, 0.36, p + Vector3(0, 0.25, 0), metal)
	w.box(Vector3(0.56, 0.04, 0.06), p + Vector3(0, 0.06, 0), metal, false, yaw + 0.3)
	w.box(Vector3(0.56, 0.04, 0.06), p + Vector3(0, 0.06, 0), metal, false, yaw + 1.9)
	InteriorBuilder._collider(w, Vector3(0.5, 0.9, 0.5), p + Vector3(0, 0.45, 0))

## Ekran: duvara bakan yöne n, genişlik wd, yükseklik ht; içerik rengi ve yazı
static func _screen(w: WorldBuilder, c: Vector3, n: Vector3, wd: float, ht: float, col: Color, text: String = "", fs: int = 14, energy: float = 1.0) -> void:
	var along_x: = absf(n.z) > 0.5
	var bez: = Tex.color_mat(Color(0.04, 0.04, 0.05), 0.3, 0.3)
	w.box(Vector3(wd + 0.06, ht + 0.06, 0.05) if along_x else Vector3(0.05, ht + 0.06, wd + 0.06), c, bez, false)
	w.box(Vector3(wd, ht, 0.01) if along_x else Vector3(0.01, ht, wd), c + n * 0.03, Tex.emissive_mat(col, energy), false)
	if text != "":
		w.label(text, c + n * 0.045, fs, Color(1, 1, 1), atan2(n.x, n.z), 2)

## Masa üstü monitör (yaw: ekranın baktığı yön)
static func _monitor(w: WorldBuilder, p: Vector3, yaw: float, col: Color = Color(0.25, 0.45, 0.7), wide: float = 0.56) -> void:
	var dark: = Tex.color_mat(Color(0.06, 0.06, 0.07), 0.35, 0.3)
	w.box(Vector3(0.2, 0.015, 0.16), p + Vector3(0, 0.008, 0), dark, false, yaw)
	w.box(Vector3(0.04, 0.24, 0.03), p + _rot(yaw, Vector3(0, 0, -0.04)) + Vector3(0, 0.13, 0), dark, false, yaw)
	w.box(Vector3(wide, 0.34, 0.03), p + Vector3(0, 0.38, 0), dark, false, yaw)
	w.box(Vector3(wide - 0.04, 0.3, 0.005), p + _rot(yaw, Vector3(0, 0, 0.018)) + Vector3(0, 0.38, 0), Tex.emissive_mat(col, 0.9), false, yaw)
	w.box(Vector3(0.44, 0.02, 0.15), p + _rot(yaw, Vector3(0, 0, 0.28)) + Vector3(0, 0.01, 0), dark, false, yaw)

## Çalışma masası: tabla, ayak panelleri, monitör, klavye, evrak; yaw = masada oturanın baktığı yön
static func _desk(w: WorldBuilder, c: Vector3, yaw: float, top: Material, body: Material, seed_v: int, monitors: int = 1, length: float = 1.5, depth: float = 0.75) -> void:
	w.box(Vector3(length, 0.04, depth), c + Vector3(0, 0.74, 0), top, false, yaw)
	for s in [-1.0, 1.0]:
		w.box(Vector3(0.04, 0.72, depth - 0.05), c + _rot(yaw, Vector3(s * (length * 0.5 - 0.03), 0, 0)) + Vector3(0, 0.36, 0), body, false, yaw)
	w.box(Vector3(length - 0.08, 0.4, 0.03), c + _rot(yaw, Vector3(0, 0, depth * 0.5 - 0.05)) + Vector3(0, 0.5, 0), body, false, yaw)
	InteriorBuilder._collider(w, Vector3(length, 0.76, depth) if absf(sin(yaw)) < 0.5 else Vector3(depth, 0.76, length), c + Vector3(0, 0.38, 0))
	var mon_y: = c + Vector3(0, 0.76, 0)
	var cols: = [Color(0.25, 0.45, 0.7), Color(0.2, 0.55, 0.45), Color(0.55, 0.5, 0.35), Color(0.3, 0.35, 0.55)]
	for k in monitors:
		var off: = (k - (monitors - 1) * 0.5) * 0.6
		_monitor(w, mon_y + _rot(yaw, Vector3(off, 0, depth * 0.5 - 0.2)), yaw + PI + (0.0 if monitors == 1 else -off * 0.35), cols[(seed_v + k) % cols.size()])
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	var paper: = Tex.color_mat(Color(0.96, 0.96, 0.93))
	for k in rng.randi_range(1, 3):
		w.box(Vector3(0.22, 0.006, 0.3), mon_y + _rot(yaw, Vector3(rng.randf_range(-0.6, -0.35) * length / 1.5, 0.003 + k * 0.006, rng.randf_range(-0.15, 0.1))), paper, false, yaw + rng.randf_range(-0.4, 0.4))
	w.cylinder(0.04, 0.09, mon_y + _rot(yaw, Vector3(length * 0.38, 0, -0.1)) + Vector3(0, 0.045, 0), Tex.color_mat(Color.from_hsv(rng.randf(), 0.4, 0.85), 0.4))

## Makam masası: kalın ahşap tabla, ön panel, deri sümen, isimlik, bayrak
static func _exec_desk(w: WorldBuilder, c: Vector3, yaw: float, wood: Material, leather: Material, title: String) -> void:
	var dark: = Tex.color_mat(Color(0.08, 0.06, 0.05), 0.4)
	w.box(Vector3(2.4, 0.07, 1.05), c + Vector3(0, 0.76, 0), wood, false, yaw)
	w.box(Vector3(2.3, 0.72, 0.06), c + _rot(yaw, Vector3(0, 0, 0.46)) + Vector3(0, 0.36, 0), wood, false, yaw)
	for s in [-1.0, 1.0]:
		w.box(Vector3(0.55, 0.72, 0.95), c + _rot(yaw, Vector3(s * 0.9, 0, 0)) + Vector3(0, 0.36, 0), wood, false, yaw)
		for d in 3:
			w.box(Vector3(0.12, 0.02, 0.02), c + _rot(yaw, Vector3(s * 0.9, 0, -0.485)) + Vector3(0, 0.15 + d * 0.22, 0), Tex.color_mat(Color(0.75, 0.62, 0.3), 0.3, 0.8), false, yaw)
	InteriorBuilder._collider(w, Vector3(2.4, 0.8, 1.05) if absf(sin(yaw)) < 0.5 else Vector3(1.05, 0.8, 2.4), c + Vector3(0, 0.4, 0))
	var top: = c + Vector3(0, 0.8, 0)
	w.box(Vector3(0.9, 0.008, 0.55), top + _rot(yaw, Vector3(0, 0, -0.12)), leather, false, yaw)
	_monitor(w, top + _rot(yaw, Vector3(0.6, 0, 0.2)), yaw + PI - 0.35, Color(0.3, 0.42, 0.62))
	# isimlik
	w.box(Vector3(0.5, 0.1, 0.06), top + _rot(yaw, Vector3(0, 0, 0.42)) + Vector3(0, 0.05, 0), dark, false, yaw)
	w.label(title, top + _rot(yaw, Vector3(0, 0, 0.452)) + Vector3(0, 0.05, 0), 9, Color(0.95, 0.82, 0.45), yaw, 0)
	# masa bayrağı
	w.cylinder(0.006, 0.32, top + _rot(yaw, Vector3(-0.85, 0, 0.3)) + Vector3(0, 0.16, 0), Tex.color_mat(Color(0.75, 0.62, 0.3), 0.3, 0.8))
	w.box(Vector3(0.2, 0.13, 0.005), top + _rot(yaw, Vector3(-0.75, 0, 0.3)) + Vector3(0, 0.26, 0), Tex.color_mat(Color(0.82, 0.05, 0.08), 0.8), false, yaw + PI * 0.5)
	# kalemlik, telefon, dosyalar
	w.cylinder(0.04, 0.1, top + _rot(yaw, Vector3(-0.5, 0, 0.25)) + Vector3(0, 0.05, 0), dark)
	w.box(Vector3(0.2, 0.06, 0.22), top + _rot(yaw, Vector3(-0.95, 0, -0.2)) + Vector3(0, 0.03, 0), dark, false, yaw)
	for k in 3:
		w.box(Vector3(0.24, 0.02, 0.32), top + _rot(yaw, Vector3(0.95, 0.01 + k * 0.02, -0.25)), Tex.color_mat(Color.from_hsv(0.08 * k + 0.55, 0.5, 0.6)), false, yaw + 0.1 * k)

## Ayaklı bayrak (yalnız ±z'ye bakan): direk, altın tepelik, dökümlü bayrak
static func _flag_stand(w: WorldBuilder, p: Vector3, turk: bool, face_z: float) -> void:
	var gold: = Tex.color_mat(Color(0.8, 0.66, 0.3), 0.3, 0.85)
	w.cylinder(0.18, 0.05, p + Vector3(0, 0.025, 0), gold)
	w.cylinder(0.022, 2.3, p + Vector3(0, 1.17, 0), Tex.color_mat(Color(0.35, 0.25, 0.15), 0.5))
	w.sphere(0.05, p + Vector3(0, 2.35, 0), gold)
	var col: = Color(0.82, 0.05, 0.08) if turk else Color(0.06, 0.18, 0.5)
	var fm: = Tex.color_mat(col, 0.8)
	# dökümlü kumaş: üç dikey kıvrım
	for k in 3:
		w.box(Vector3(0.24, 1.15, 0.03), p + Vector3(0.14 + k * 0.2, 1.62 - k * 0.03, (0.03 if k % 2 == 0 else -0.03)), fm, false, (0.25 if k % 2 == 0 else -0.25))
	var fz: = 0.06 * face_z
	if turk:
		InteriorBuilder.rot_x_disc(w, 0.12, p + Vector3(0.28, 1.75, fz), Tex.color_mat(Color(0.98, 0.98, 0.98), 0.8), 0.004)
		InteriorBuilder.rot_x_disc(w, 0.1, p + Vector3(0.31, 1.75, fz + 0.004 * face_z), fm, 0.004)
		w.label("★", p + Vector3(0.43, 1.75, fz + 0.006 * face_z), 20, Color(1, 1, 1), 0.0 if face_z > 0 else PI, 0)
	else:
		w.label("★\nPOLİS", p + Vector3(0.34, 1.7, fz), 14, Color(1, 1, 1), 0.0 if face_z > 0 else PI, 0)

## Kitaplık / dosya dolabı: yaw = ön yüzün baktığı yön
static func _shelf(w: WorldBuilder, c: Vector3, yaw: float, length: float, wood: Material, files: bool = false) -> void:
	w.box(Vector3(length, 2.1, 0.4), c + Vector3(0, 1.05, 0), wood, true, yaw)
	var rng: = RandomNumberGenerator.new()
	rng.seed = int(absf(c.x * 31.0 + c.z * 17.0))
	for r in 4:
		var x: = - length * 0.5 + 0.1
		while x < length * 0.5 - 0.12:
			var bw: = rng.randf_range(0.04, 0.09) if not files else 0.08
			var bh: = rng.randf_range(0.24, 0.36) if not files else 0.32
			var col: Color = Color.from_hsv(rng.randf(), rng.randf_range(0.3, 0.6), rng.randf_range(0.35, 0.7)) if not files else [Color(0.15, 0.3, 0.6), Color(0.75, 0.2, 0.15), Color(0.2, 0.5, 0.3), Color(0.85, 0.75, 0.2)][rng.randi() % 4]
			w.box(Vector3(bw, bh, 0.26), c + _rot(yaw, Vector3(x + bw * 0.5, 0, 0.08)) + Vector3(0, 0.3 + r * 0.5 + bh * 0.5, 0), Tex.color_mat(col, 0.7), false, yaw)
			x += bw + 0.008
			if rng.randf() < 0.08:
				x += 0.2

## Kadife halı / koşucu
static func _rug(w: WorldBuilder, c: Vector3, size: Vector2, col: Color, border: Color) -> void:
	# v0.44.1: parkenin (y 0…0.012) üstünde dursun; aynı yükseklikteydi, makam odalarında titreşiyordu
	w.box(Vector3(size.x, 0.01, size.y), c + Vector3(0, 0.019, 0), Tex.color_mat(border, 0.95), false)
	w.box(Vector3(size.x - 0.3, 0.01, size.y - 0.3), c + Vector3(0, 0.026, 0), Tex.color_mat(col, 0.95), false)

## İki nokta arası ince çubuk (kanıt panosundaki ip, boru vb.)
static func _seg(w: WorldBuilder, a: Vector3, b: Vector3, th: float, mat: Material) -> void:
	var d: = b - a
	var L: = d.length()
	if L < 0.01:
		return
	var up: = Vector3.UP if absf(d.normalized().dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var bs: = Basis.looking_at(d.normalized(), up)
	w._batch(w._box_mesh(Vector3(th, th, L)), Transform3D(bs, (a + b) * 0.5), mat)

## Asansör çekirdeği (güney duvarı, x −2.6…2.6, z 7.4…9) — iki kabin kapısı, kat göstergesi, çağırma butonu
static func _lift_core(w: WorldBuilder, F: Vector3, H: float, key: String) -> void:
	var clad: = Tex.color_mat(Color(0.32, 0.33, 0.36), 0.35, 0.3)
	var steel: = Tex.color_mat(Color(0.72, 0.74, 0.77), 0.22, 0.9)
	var dark: = Tex.color_mat(Color(0.05, 0.05, 0.06), 0.3)
	w.box(Vector3(5.2, H, 1.6), F + Vector3(0, H * 0.5, 8.2), clad)
	for dx in [-1.3, 1.3]:
		w.box(Vector3(1.36, 2.4, 0.06), F + Vector3(dx, 1.2, 7.38), steel, false)
		w.box(Vector3(1.16, 2.22, 0.02), F + Vector3(dx, 1.12, 7.34), Tex.color_mat(Color(0.62, 0.64, 0.67), 0.18, 0.95), false)
		w.box(Vector3(0.012, 2.22, 0.025), F + Vector3(dx, 1.12, 7.33), dark, false)
		w.box(Vector3(0.36, 0.16, 0.03), F + Vector3(dx, 2.58, 7.36), dark, false)
		w.label(FLOOR_SHORT[key] + " ▲▼", F + Vector3(dx, 2.58, 7.34), 11, Color(1.0, 0.55, 0.15), PI, 0)
	w.box(Vector3(0.14, 0.3, 0.025), F + Vector3(0, 1.15, 7.37), steel, false)
	for by in [1.21, 1.09]:
		w.cylinder(0.022, 0.02, F + Vector3(0, by, 7.355), Tex.emissive_mat(Color(1.0, 0.95, 0.85), 0.8))
	w.label(FLOOR_UPPER[key], F + Vector3(0, 2.9, 7.36), 15, Color(0.95, 0.95, 0.97), PI, 2)
	w.label("ASANSÖR", F + Vector3(0, 1.55, 7.36), 9, Color(0.9, 0.9, 0.95), PI, 0)
	w.box(Vector3(5.2, 0.015, 0.9), F + Vector3(0, 0.008, 6.95), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.9), false)

## Kat rehberi levhası (asansör yanında)
static func _directory(w: WorldBuilder, c: Vector3, n: Vector3) -> void:
	var lines: = "KAT REHBERİ\n3  OPERASYON MERKEZİ\n2  MÜDÜRLÜK\n1  GİRİŞ · DANIŞMA · İHBAR · KAYIP\nZ  OTOPARK · ÖZEL HAREKÂT"
	InteriorBuilder._wall_sign(w, c, n, 1.25, 0.8, Tex.color_mat(Color(0.08, 0.16, 0.42), 0.4), lines, 10, Color(1, 1, 1), 0.0, 0)

## v0.44.1: kapı/oda isim levhası (lacivert zemin, beyaz yazı); n = levhanın baktığı yön
## v0.44.5: tabela — gümüş çerçeve, lacivert zemin, beyaz yazı, solda yıldız rozeti
static func _plate(w: WorldBuilder, c: Vector3, n: Vector3, text: String, wd: float = 1.5, fs: int = 15) -> void:
	var along_x: = absf(n.z) > 0.5
	var side: = Vector3(n.z, 0, - n.x)   # tabelaya bakana göre SOL yön
	var frame: = Tex.color_mat(Color(0.78, 0.8, 0.83), 0.25, 0.85)
	var body: = Tex.color_mat(Color(0.06, 0.14, 0.38), 0.4)
	w.box(Vector3(wd + 0.06, 0.38, 0.02) if along_x else Vector3(0.02, 0.38, wd + 0.06), c, frame, false)
	w.box(Vector3(wd, 0.32, 0.02) if along_x else Vector3(0.02, 0.32, wd), c + n * 0.012, body, false)
	w.box(Vector3(0.012, 0.32, 0.005) if along_x else Vector3(0.005, 0.32, 0.012), c + n * 0.024 + side * (wd * 0.5 - 0.3), frame, false)
	var yaw: = atan2(n.x, n.z)
	w.label("★", c + n * 0.03 + side * (wd * 0.5 - 0.15), 16, Color(0.9, 0.78, 0.4), yaw, 0)
	w.label(text, c + n * 0.03 - side * 0.12, fs, Color(1, 1, 1), yaw, 0)

## v0.44.1: oda içi büyük başlık (duvara yazı)
static func _title(w: WorldBuilder, c: Vector3, n: Vector3, text: String, col: Color = Color(0.1, 0.2, 0.5), fs: int = 26) -> void:
	w.label(text, c + n * 0.03, fs, col, atan2(n.x, n.z), 2)


# ------------------------------------------------------------------ giriş katı (1. kat) ekleri
# ------------------------------------------------------------------ 2. kat — müdürlük
static func build_mudurluk(w: WorldBuilder) -> void:
	var F: = O + Vector3(0, FLOOR_Y["mudurluk"], 0)
	var H: = 3.4
	var marble: = Tex.pbr("tiles", Vector3(1.2, 1.2, 1.2), Tex.tiles(Color(0.9, 0.89, 0.86), Color(0.84, 0.83, 0.8)), 0.5)
	var parquet: = Tex.pbr("parquet", Vector3(1.6, 1.6, 1.6), Tex.tiles(Color(0.6, 0.42, 0.28), Color(0.55, 0.38, 0.25)), 1.0)
	var wall_m: = Tex.color_mat(Color(0.93, 0.92, 0.89), 0.9)
	var panel: = Tex.color_mat(Color(0.42, 0.28, 0.18), 0.55)   # ceviz lambri
	var ceil_m: = Tex.color_mat(Color(0.96, 0.96, 0.95), 0.9)
	var walnut: = Tex.color_mat(Color(0.36, 0.22, 0.13), 0.45)
	var oak: = Tex.color_mat(Color(0.62, 0.46, 0.3), 0.55)
	var white_lam: = Tex.color_mat(Color(0.9, 0.9, 0.88), 0.5)
	var grey_body: = Tex.color_mat(Color(0.35, 0.36, 0.38), 0.5)
	var leather: = Tex.color_mat(Color(0.12, 0.08, 0.06), 0.45)
	var fabric: = Tex.color_mat(Color(0.18, 0.2, 0.26), 0.85)
	var navy: = Tex.color_mat(Color(0.08, 0.16, 0.42), 0.5)
	var trim: = Tex.color_mat(Color(0.3, 0.2, 0.12), 0.5)
	var sky: = Tex.emissive_mat(Color(0.78, 0.87, 0.97), 0.7)
	var wframe: = Tex.color_mat(Color(0.25, 0.26, 0.28), 0.4, 0.6)
	_shell(w, F, -15, 15, -9, 9, H, marble, wall_m, ceil_m)
	# pencereler: kuzey (makam odaları), güney (başkomiser, büro, ekip), doğu/batı
	_windows(w, F + Vector3(-15, 0, -9), F + Vector3(15, 0, -9), F.y, Vector3(0, 0, 1), [[0.6, 9.6], [10.4, 19.6], [20.4, 29.4]], sky, wframe)
	_windows(w, F + Vector3(-15, 0, 9), F + Vector3(15, 0, 9), F.y, Vector3(0, 0, -1), [[0.6, 10.6], [19.4, 29.4]], sky, wframe)
	_windows(w, F + Vector3(-15, 0, -9), F + Vector3(-15, 0, 9), F.y, Vector3(1, 0, 0), [[0.6, 7.6], [11.4, 17.4]], sky, wframe)
	_windows(w, F + Vector3(15, 0, -9), F + Vector3(15, 0, 9), F.y, Vector3(-1, 0, 0), [[0.6, 7.6], [11.4, 17.4]], sky, wframe)
	# parke: makam odaları ve ofisler
	for r in [Rect2(-15, -9, 10, 8), Rect2(5, -9, 10, 8), Rect2(-15, 2, 6, 7), Rect2(-9, 2, 5, 7), Rect2(4, 2, 11, 7), Rect2(-5, -9, 10, 8)]:
		w.box(Vector3(r.size.x - 0.2, 0.012, r.size.y - 0.2), F + Vector3(r.get_center().x, 0.006, r.get_center().y), parquet, false)
	# koridor (z −1…2) duvarları
	_wall(w, F + Vector3(-15, 0, -1), F + Vector3(-5, 0, -1), F.y, H, wall_m, [[7.5, 9.1]])      # müdür kapısı x −7.5…−5.9
	_wall(w, F + Vector3(5, 0, -1), F + Vector3(15, 0, -1), F.y, H, wall_m, [[0.9, 2.5]])        # müdür yrd kapısı x 5.9…7.5
	_glass_wall(w, F + Vector3(-5, 0, -1), F + Vector3(5, 0, -1), F.y, H, wall_m, [[4.2, 5.8]])  # toplantı salonu
	_wall(w, F + Vector3(-5, 0, -9), F + Vector3(-5, 0, -1), F.y, H, wall_m)
	_wall(w, F + Vector3(5, 0, -9), F + Vector3(5, 0, -1), F.y, H, wall_m)
	_wall(w, F + Vector3(-15, 0, 2), F + Vector3(-4, 0, 2), F.y, H, wall_m, [[2.4, 3.8], [7.6, 9.0]])
	_glass_wall(w, F + Vector3(4, 0, 2), F + Vector3(15, 0, 2), F.y, H, wall_m, [[1.0, 2.6]])
	_wall(w, F + Vector3(-9, 0, 2), F + Vector3(-9, 0, 9), F.y, H, wall_m)
	_wall(w, F + Vector3(-4, 0, 2), F + Vector3(-4, 0, 9), F.y, H, wall_m)
	_wall(w, F + Vector3(4, 0, 2), F + Vector3(4, 0, 9), F.y, H, wall_m)
	for d in [[Vector3(-15, 0, -1), Vector3(-5, 0, -1), 7.5, 9.1], [Vector3(5, 0, -1), Vector3(15, 0, -1), 0.9, 2.5],
			[Vector3(-15, 0, 2), Vector3(-4, 0, 2), 2.4, 3.8], [Vector3(-15, 0, 2), Vector3(-4, 0, 2), 7.6, 9.0]]:
		_frame(w, F + d[0], F + d[1], d[2], d[3], F.y, trim)
	# makam kapıları: koyu ceviz çift kanat (aralık)
	for dc in [Vector3(-6.7, 0, -1), Vector3(6.7, 0, -1)]:
		for s in [-1.0, 1.0]:
			var leaf: Vector3 = F + dc + Vector3(s * 0.62, 1.1, -0.42)
			w.box(Vector3(0.05, 2.15, 0.72), leaf, walnut, false, s * 0.25)
	# v0.44.5: kapı tabelaları (koridor tarafında)
	_plate(w, F + Vector3(-6.7, 2.62, -0.87), Vector3(0, 0, 1), "EMNİYET MÜDÜRÜ", 1.9, 16)
	_plate(w, F + Vector3(6.7, 2.62, -0.87), Vector3(0, 0, 1), "MÜDÜR YARDIMCISI", 1.9, 16)
	_plate(w, F + Vector3(0, 2.62, -0.88), Vector3(0, 0, 1), "TOPLANTI SALONU", 1.9, 16)
	_plate(w, F + Vector3(-11.9, 2.62, 1.87), Vector3(0, 0, -1), "BAŞKOMİSER ODASI", 1.9, 15)
	_plate(w, F + Vector3(-6.7, 2.62, 1.87), Vector3(0, 0, -1), "BÜRO AMİRLİĞİ", 1.7, 15)
	_plate(w, F + Vector3(5.8, 2.62, 1.87), Vector3(0, 0, -1), "ASAYİŞ EKİPLERİ", 1.7, 15)

	# ---- lobi ve sekreterlik (x −4…4, z 2…9)
	_lift_core(w, F, H, "mudurluk")
	_rug(w, F + Vector3(0, 0, 4.4), Vector2(5.5, 3.6), Color(0.1, 0.18, 0.4), Color(0.7, 0.58, 0.3))
	_desk(w, F + Vector3(-2.9, 0, 4.6), PI * 0.5, walnut, walnut, 21, 1, 1.9, 0.8)
	_chair(w, F + Vector3(-3.55, 0, 4.6), PI * 0.5, leather)
	w.box(Vector3(0.04, 0.32, 1.4), F + Vector3(-2.45, 0.95, 4.6), Tex.color_mat(Color(0.75, 0.62, 0.3), 0.3, 0.8), false)
	w.label("SEKRETERLİK", F + Vector3(-2.42, 0.96, 4.6), 10, Color(0.08, 0.06, 0.05), PI * 0.5, 0)
	InteriorBuilder.sofa(w, F + Vector3(3.35, 0, 4.6), 2.4, false, Vector3(-1, 0, 0), leather, Tex.color_mat(Color(0.55, 0.45, 0.3), 0.8))
	w.box(Vector3(0.7, 0.04, 1.2), F + Vector3(2.3, 0.42, 4.6), Tex.color_mat(Color(0.15, 0.15, 0.17, 0.85), 0.1, 0.3), false)
	w.box(Vector3(0.6, 0.38, 1.0), F + Vector3(2.3, 0.2, 4.6), walnut, true)
	_flag_stand(w, F + Vector3(-3.5, 0, 6.5), true, -1.0)
	_flag_stand(w, F + Vector3(-3.5, 0, 2.8), false, -1.0)
	InteriorBuilder._plant(w, F + Vector3(3.5, 0, 6.8))
	InteriorBuilder._plant(w, F + Vector3(3.5, 0, 2.5))
	# lobide doğu duvarı: kurum amblemi (genel yıldız) ve plaket
	w.box(Vector3(0.04, 1.6, 3.2), F + Vector3(3.88, 1.85, 4.6), panel, false)
	w.label("★", F + Vector3(3.84, 2.2, 4.6), 120, Color(0.85, 0.7, 0.3), - PI * 0.5, 4)
	w.label("EMNİYET MÜDÜRLÜĞÜ", F + Vector3(3.84, 1.45, 4.6), 26, Color(0.92, 0.85, 0.65), - PI * 0.5, 2)
	_directory(w, F + Vector3(-3.88, 1.7, 7.0), Vector3(1, 0, 0))
	_title(w, F + Vector3(-3.88, 2.85, 4.6), Vector3(1, 0, 0), "MÜDÜRLÜK SEKRETERLİĞİ", Color(0.85, 0.7, 0.35), 20)
	_light(w, F + Vector3(0, H - 0.4, 4.5), 7.0, 1.0)

	# ---- koridor (x −15…15, z −1…2)
	w.box(Vector3(29.4, 0.012, 1.4), F + Vector3(0, 0.007, 0.5), Tex.color_mat(Color(0.1, 0.16, 0.36), 0.95), false)
	for px in [-14.5, 14.5]:
		InteriorBuilder._plant(w, F + Vector3(px, 0, 0.5))
	for k in 4:
		var ax: float = [-12.0, -9.0, 9.0, 12.0][k]
		w.box(Vector3(1.0, 0.7, 0.03), F + Vector3(ax, 1.65, -0.88), Tex.color_mat(Color(0.75, 0.62, 0.3), 0.3, 0.8), false)
		w.box(Vector3(0.9, 0.6, 0.01), F + Vector3(ax, 1.65, -0.86), Tex.color_mat(Color.from_hsv(0.08 + k * 0.15, 0.35, 0.55), 0.7), false)
	w.label("ŞEHİTLERİMİZİ RAHMETLE ANIYORUZ", F + Vector3(-10.5, 2.35, -0.86), 14, Color(0.2, 0.15, 0.1), PI, 0)
	InteriorBuilder._extinguisher(w, F + Vector3(14.75, 0, 1.6))
	InteriorBuilder._extinguisher(w, F + Vector3(-14.75, 0, 1.6))
	_light(w, F + Vector3(-9, H - 0.4, 0.5), 6.0, 0.7)
	_light(w, F + Vector3(9, H - 0.4, 0.5), 6.0, 0.7)
	_ceiling_lights(w, F, -15, 15, -1, 2, H, 3.0)

	# ---- Emniyet Müdürü makamı (x −15…−5, z −9…−1)
	_rug(w, F + Vector3(-10, 0, -5.2), Vector2(6.0, 4.2), Color(0.45, 0.08, 0.1), Color(0.75, 0.6, 0.3))
	_exec_desk(w, F + Vector3(-10, 0, -6.6), 0.0, walnut, leather, "EMNİYET MÜDÜRÜ")
	_chair(w, F + Vector3(-10, 0, -7.55), 0.0, leather, true)
	for gx in [-10.7, -9.3]:
		_chair(w, F + Vector3(gx, 0, -5.2), PI, leather)
	_flag_stand(w, F + Vector3(-12.0, 0, -8.55), true, 1.0)
	_flag_stand(w, F + Vector3(-8.4, 0, -8.55), false, 1.0)
	_shelf(w, F + Vector3(-13.9, 0, -8.6), 0.0, 1.9, walnut)
	_shelf(w, F + Vector3(-6.1, 0, -8.6), 0.0, 1.9, walnut)
	w.box(Vector3(0.04, 2.4, 7.6), F + Vector3(-5.12, 1.3, -5.0), panel, false)   # lambri duvar
	for k in 3:
		w.box(Vector3(0.03, 0.42, 0.55), F + Vector3(-5.16, 1.75, -7.0 + k * 1.0), Tex.color_mat(Color(0.75, 0.62, 0.3), 0.3, 0.8), false)
		w.box(Vector3(0.01, 0.36, 0.48), F + Vector3(-5.18, 1.75, -7.0 + k * 1.0), Tex.color_mat(Color(0.96, 0.95, 0.9)), false)
	w.label("TAKDİR BELGELERİ", F + Vector3(-5.18, 2.15, -6.0), 9, Color(0.95, 0.85, 0.5), - PI * 0.5, 0)
	InteriorBuilder.sofa(w, F + Vector3(-14.4, 0, -3.6), 2.6, false, Vector3(1, 0, 0), leather, Tex.color_mat(Color(0.55, 0.45, 0.3), 0.8))
	for az in [-5.6, -1.7]:
		w.box(Vector3(0.8, 0.42, 0.8), F + Vector3(-13.0, 0.21, az), leather)
		w.box(Vector3(0.8, 0.45, 0.16), F + Vector3(-13.0, 0.64, az + (-0.32 if az < -3 else 0.32)), leather, false)
	w.box(Vector3(1.0, 0.04, 1.4), F + Vector3(-13.0, 0.44, -3.6), Tex.color_mat(Color(0.15, 0.15, 0.17, 0.85), 0.1, 0.3), false)
	w.box(Vector3(0.9, 0.4, 1.2), F + Vector3(-13.0, 0.2, -3.6), walnut, true)
	w.cylinder(0.12, 0.2, F + Vector3(-13.0, 0.56, -3.6), Tex.color_mat(Color(0.9, 0.9, 0.92), 0.2, 0.5))
	InteriorBuilder._plant(w, F + Vector3(-14.4, 0, -8.5))
	_tv(w, F + Vector3(-14.82, 1.9, -3.6), Vector3(1, 0, 0), "Mahallede asayiş toplantısı")
	_title(w, F + Vector3(-10.0, 3.05, -8.85), Vector3(0, 0, 1), "EMNİYET MÜDÜRÜ MAKAMI", Color(0.75, 0.6, 0.3), 22)
	_light(w, F + Vector3(-10, H - 0.4, -5), 7.0, 1.0)
	_ceiling_lights(w, F, -15, -5, -9, -1, H, 3.3, Color(1.0, 0.93, 0.82))

	# ---- toplantı salonu (x −5…5, z −9…−1)
	w.box(Vector3(6.4, 0.06, 1.6), F + Vector3(0, 0.76, -5.2), walnut, false)
	w.box(Vector3(5.8, 0.72, 0.5), F + Vector3(0, 0.37, -5.2), Tex.color_mat(Color(0.2, 0.18, 0.16), 0.5))
	for k in 6:
		var tx: = -2.75 + k * 1.1
		_chair(w, F + Vector3(tx, 0, -6.4), 0.0, leather)
		_chair(w, F + Vector3(tx, 0, -4.0), PI, leather)
		w.box(Vector3(0.3, 0.006, 0.22), F + Vector3(tx, 0.795, -5.75), Tex.color_mat(Color(0.96, 0.96, 0.93)), false)
		w.box(Vector3(0.3, 0.006, 0.22), F + Vector3(tx, 0.795, -4.65), Tex.color_mat(Color(0.96, 0.96, 0.93)), false)
	_chair(w, F + Vector3(-3.7, 0, -5.2), PI * 0.5, leather, true)
	_screen(w, F + Vector3(0, 1.8, -8.82), Vector3(0, 0, 1), 3.2, 1.8, Color(0.12, 0.22, 0.42), "HAFTALIK ASAYİŞ RAPORU\n\nHırsızlık  ▼ %12      Yaralama  ▲ %4\nÇete olayları  ▲ %18\nÖncelik: Yokuşbaşı · Çarşıbaşı · Sanayi", 16)
	_flag_stand(w, F + Vector3(-4.3, 0, -8.5), true, 1.0)
	_flag_stand(w, F + Vector3(4.0, 0, -8.5), false, 1.0)
	w.box(Vector3(2.4, 0.8, 0.45), F + Vector3(3.2, 0.4, -1.5), walnut, true)
	w.cylinder(0.12, 0.3, F + Vector3(2.6, 0.95, -1.5), Tex.color_mat(Color(0.75, 0.75, 0.78), 0.2, 0.9))
	for k in 5:
		w.cylinder(0.035, 0.07, F + Vector3(3.0 + k * 0.15, 0.84, -1.5), Tex.color_mat(Color(0.65, 0.22, 0.08, 0.85), 0.1))
	_light(w, F + Vector3(0, H - 0.4, -5), 7.0, 1.0)
	_ceiling_lights(w, F, -5, 5, -9, -1, H, 2.7)

	# ---- Müdür Yardımcısı (x 5…15, z −9…−1)
	_rug(w, F + Vector3(10, 0, -5.2), Vector2(5.0, 3.6), Color(0.12, 0.2, 0.4), Color(0.7, 0.58, 0.3))
	_exec_desk(w, F + Vector3(10, 0, -6.6), 0.0, oak, leather, "MÜDÜR YRD.")
	_chair(w, F + Vector3(10, 0, -7.55), 0.0, leather, true)
	for gx in [9.3, 10.7]:
		_chair(w, F + Vector3(gx, 0, -5.2), PI, fabric)
	_flag_stand(w, F + Vector3(8.0, 0, -8.55), true, 1.0)
	_shelf(w, F + Vector3(13.6, 0, -8.6), 0.0, 2.2, oak, true)
	_title(w, F + Vector3(9.0, 3.05, -8.85), Vector3(0, 0, 1), "MÜDÜR YARDIMCISI", Color(0.75, 0.6, 0.3), 22)
	_shelf(w, F + Vector3(14.6, 0, -4.0), - PI * 0.5, 2.6, oak, true)
	InteriorBuilder.sofa(w, F + Vector3(5.5, 0, -4.4), 2.4, false, Vector3(1, 0, 0), fabric, Tex.color_mat(Color(0.6, 0.6, 0.62), 0.8))
	w.box(Vector3(0.04, 1.2, 2.2), F + Vector3(5.12, 1.6, -7.2), Tex.color_mat(Color(0.97, 0.97, 0.95), 0.3), false)
	w.label("İLÇE SUÇ HARİTASI\n● Çarşıbaşı  ● Yokuşbaşı\n● Sanayi  ● Yeşilevler", F + Vector3(5.15, 1.6, -7.2), 11, Color(0.1, 0.2, 0.5), PI * 0.5, 0)
	_light(w, F + Vector3(10, H - 0.4, -5), 7.0, 1.0)
	_ceiling_lights(w, F, 5, 15, -9, -1, H, 3.3, Color(1.0, 0.95, 0.86))

	# ---- Başkomiser (x −15…−9, z 2…9)
	_desk(w, F + Vector3(-12, 0, 6.6), PI, oak, grey_body, 31, 2, 1.8, 0.85)
	_chair(w, F + Vector3(-12, 0, 7.4), PI, leather, true)
	for gx in [-12.6, -11.4]:
		_chair(w, F + Vector3(gx, 0, 5.2), 0.0, fabric)
	for k in 3:
		w.box(Vector3(0.5, 1.3, 0.62), F + Vector3(-14.55, 0.65, 3.0 + k * 0.65), grey_body, true)
		for d in 4:
			w.box(Vector3(0.02, 0.02, 0.18), F + Vector3(-14.29, 0.2 + d * 0.3, 3.0 + k * 0.65), Tex.color_mat(Color(0.75, 0.75, 0.78), 0.3, 0.8), false)
	# v0.44.1: vaka panosu kapının önündeydi; odanın doğu duvarına taşındı
	w.box(Vector3(0.04, 1.3, 2.6), F + Vector3(-9.13, 1.7, 5.2), Tex.color_mat(Color(0.65, 0.48, 0.32), 0.9), false)
	w.label("VAKA PANOSU", F + Vector3(-9.16, 2.25, 5.2), 14, Color(0.1, 0.1, 0.1), - PI * 0.5, 0)
	for k in 7:
		w.box(Vector3(0.01, 0.26, 0.2), F + Vector3(-9.16, 1.6 + (k % 2) * 0.25, 6.2 - k * 0.33), Tex.color_mat(Color(0.95, 0.95, 0.92)), false)
	for e in [[0, 2], [1, 4], [2, 5], [3, 6]]:
		_seg(w, F + Vector3(-9.17, 1.75 + (e[0] % 2) * 0.25, 6.2 - e[0] * 0.33), F + Vector3(-9.17, 1.75 + (e[1] % 2) * 0.25, 6.2 - e[1] * 0.33), 0.008, Tex.color_mat(Color(0.8, 0.05, 0.05), 0.6))
	_flag_stand(w, F + Vector3(-13.6, 0, 8.55), true, -1.0)
	_title(w, F + Vector3(-12.0, 3.05, 8.85), Vector3(0, 0, -1), "BAŞKOMİSERLİK", Color(0.1, 0.2, 0.5), 22)
	InteriorBuilder._plant(w, F + Vector3(-9.5, 0, 8.5), false)
	_light(w, F + Vector3(-12, H - 0.4, 5.5), 6.0, 0.9)
	_ceiling_lights(w, F, -15, -9, 2, 9, H, 3.0)

	# ---- Büro Amirliği (x −9…−4, z 2…9)
	_desk(w, F + Vector3(-7.4, 0, 4.5), PI * 0.5, white_lam, grey_body, 41, 1)
	_chair(w, F + Vector3(-8.1, 0, 4.5), PI * 0.5, fabric)
	_desk(w, F + Vector3(-7.4, 0, 7.4), PI * 0.5, white_lam, grey_body, 42, 1)
	_chair(w, F + Vector3(-8.1, 0, 7.4), PI * 0.5, fabric)
	_shelf(w, F + Vector3(-4.35, 0, 5.5), - PI * 0.5, 2.6, grey_body, true)
	_title(w, F + Vector3(-6.5, 3.05, 8.85), Vector3(0, 0, -1), "BÜRO AMİRLİĞİ", Color(0.1, 0.2, 0.5), 20)
	w.box(Vector3(0.55, 0.45, 0.5), F + Vector3(-5.0, 0.6, 8.4), Tex.color_mat(Color(0.85, 0.85, 0.83), 0.5), true)
	w.box(Vector3(0.45, 0.04, 0.3), F + Vector3(-5.0, 0.85, 8.4), Tex.color_mat(Color(0.2, 0.2, 0.22)), false)
	w.label("YAZICI", F + Vector3(-5.0, 0.6, 8.14), 8, Color(0.2, 0.2, 0.22), PI, 0)
	w.cylinder(0.15, 1.0, F + Vector3(-8.5, 0.5, 8.5), Tex.color_mat(Color(0.9, 0.9, 0.92), 0.4))
	w.cylinder(0.14, 0.38, F + Vector3(-8.5, 1.19, 8.5), Tex.color_mat(Color(0.5, 0.7, 0.95, 0.6), 0.1))
	_light(w, F + Vector3(-6.5, H - 0.4, 5.5), 5.5, 0.8)
	_ceiling_lights(w, F, -9, -4, 2, 9, H, 2.5)

	# ---- Asayiş Ekipleri açık ofis (x 4…15, z 2…9): iki sıra masa, aralarında geçiş koridoru
	for row in 2:
		for k in 3:
			var dx: = 6.6 + k * 2.9
			var yaw: = PI if row == 0 else 0.0
			_desk(w, F + Vector3(dx, 0, 3.6 if row == 0 else 7.6), yaw, white_lam, grey_body, 50 + row * 3 + k, 2, 1.6, 0.75)
			_chair(w, F + Vector3(dx, 0, 4.3 if row == 0 else 6.9), yaw, fabric)
	w.box(Vector3(0.04, 1.3, 2.8), F + Vector3(14.86, 1.6, 4.4), Tex.color_mat(Color(0.97, 0.97, 0.95), 0.3), false)
	w.label("VARDİYA ÇİZELGESİ\n08–16  Ekip 1 · Ekip 3\n16–24  Ekip 2 · Ekip 4\n24–08  Ekip 5 (nöbet)\n\nÖNCELİK: Çarşıbaşı haraç dosyası", F + Vector3(14.83, 1.6, 4.4), 11, Color(0.1, 0.15, 0.35), - PI * 0.5, 0)
	_tv(w, F + Vector3(14.82, 2.1, 7.6), Vector3(-1, 0, 0), "Mahallede kavga: 3 gözaltı")
	_shelf(w, F + Vector3(9.5, 0, 8.6), PI, 3.0, grey_body, true)
	_title(w, F + Vector3(9.5, 3.05, 8.85), Vector3(0, 0, -1), "ASAYİŞ EKİPLERİ", Color(0.1, 0.2, 0.5), 22)
	InteriorBuilder._plant(w, F + Vector3(4.5, 0, 8.5), false)
	_light(w, F + Vector3(7, H - 0.4, 5.5), 6.0, 0.9)
	_light(w, F + Vector3(12, H - 0.4, 5.5), 6.0, 0.9)
	_ceiling_lights(w, F, 4, 15, 2, 9, H, 2.75)


# ------------------------------------------------------------------ 3. kat — operasyon merkezi
static func build_operasyon(w: WorldBuilder) -> void:
	var F: = O + Vector3(0, FLOOR_Y["operasyon"], 0)
	var H: = 3.6
	var carpet: = Tex.color_mat(Color(0.17, 0.18, 0.21), 0.97)
	var floor_l: = Tex.pbr("tiles", Vector3(1.0, 1.0, 1.0), Tex.tiles(Color(0.78, 0.79, 0.8), Color(0.7, 0.71, 0.73)), 0.6)
	var wall_m: = Tex.color_mat(Color(0.86, 0.87, 0.88), 0.85)
	var wall_d: = Tex.color_mat(Color(0.16, 0.18, 0.22), 0.7)
	var ceil_m: = Tex.color_mat(Color(0.3, 0.31, 0.34), 0.9)
	var desk_top: = Tex.color_mat(Color(0.14, 0.15, 0.17), 0.45, 0.2)
	var desk_body: = Tex.color_mat(Color(0.24, 0.25, 0.28), 0.5, 0.3)
	var fabric: = Tex.color_mat(Color(0.1, 0.1, 0.12), 0.85)
	var blue_led: = Tex.emissive_mat(Color(0.15, 0.45, 1.0), 2.0)
	var white_lam: = Tex.color_mat(Color(0.9, 0.9, 0.88), 0.5)
	var grey_body: = Tex.color_mat(Color(0.35, 0.36, 0.38), 0.5)
	var sky: = Tex.emissive_mat(Color(0.72, 0.82, 0.95), 0.55)
	var wframe: = Tex.color_mat(Color(0.2, 0.21, 0.23), 0.4, 0.6)
	_shell(w, F, -15, 15, -9, 9, H, floor_l, wall_m, ceil_m)
	w.box(Vector3(19.8, 0.012, 10.8), F + Vector3(-5, 0.006, -3.5), carpet, false)
	# pencereler: takip odası (doğu), haberleşme, brifing salonu batıda değil (perde ekranı var)
	_windows(w, F + Vector3(15, 0, -9), F + Vector3(15, 0, 9), F.y, Vector3(-1, 0, 0), [[11.4, 17.4]], sky, wframe)
	_windows(w, F + Vector3(-15, 0, 9), F + Vector3(15, 0, 9), F.y, Vector3(0, 0, -1), [[0.6, 10.6], [19.4, 29.4]], sky, wframe)
	# duvarlar
	_wall(w, F + Vector3(-15, 0, 2), F + Vector3(-4, 0, 2), F.y, H, wall_d)
	_glass_wall(w, F + Vector3(-4, 0, 2), F + Vector3(5, 0, 2), F.y, H, wall_d, [[3.2, 4.8]])
	_wall(w, F + Vector3(5, 0, 2), F + Vector3(15, 0, 2), F.y, H, wall_m, [[7.0, 8.4]])
	_wall(w, F + Vector3(5, 0, -9), F + Vector3(5, 0, 2), F.y, H, wall_d, [[7.0, 8.4]])
	_wall(w, F + Vector3(-4, 0, 2), F + Vector3(-4, 0, 9), F.y, H, wall_m, [[3.0, 4.6]])
	_wall(w, F + Vector3(4, 0, 2), F + Vector3(4, 0, 9), F.y, H, wall_m, [[1.0, 2.4]])
	var trim: = Tex.color_mat(Color(0.2, 0.21, 0.23), 0.4, 0.5)
	for d in [[Vector3(5, 0, 2), Vector3(15, 0, 2), 7.0, 8.4], [Vector3(5, 0, -9), Vector3(5, 0, 2), 7.0, 8.4],
			[Vector3(-4, 0, 2), Vector3(-4, 0, 9), 3.0, 4.6], [Vector3(4, 0, 2), Vector3(4, 0, 9), 1.0, 2.4]]:
		_frame(w, F + d[0], F + d[1], d[2], d[3], F.y, trim)

	# ---- lobi / güvenlik (x −4…4, z 2…9)
	_lift_core(w, F, H, "operasyon")
	w.label("OPERASYON MERKEZİ", F + Vector3(0, 2.95, 2.12), 30, Color(0.85, 0.9, 1.0), 0.0, 4)
	w.box(Vector3(7.9, 0.05, 0.05), F + Vector3(0, 3.2, 2.1), blue_led, false)
	for tx in [-1.15, 1.15]:
		w.box(Vector3(0.22, 1.0, 0.9), F + Vector3(tx, 0.5, 2.6), Tex.color_mat(Color(0.7, 0.72, 0.75), 0.25, 0.85), true)
		w.box(Vector3(0.16, 0.12, 0.1), F + Vector3(tx, 1.06, 2.4), Tex.color_mat(Color(0.05, 0.05, 0.06)), false)
		w.box(Vector3(0.12, 0.05, 0.02), F + Vector3(tx, 1.08, 2.34), Tex.emissive_mat(Color(0.1, 1.0, 0.3), 1.5), false)
	for px in [-3.5, 3.5]:
		InteriorBuilder._plant(w, F + Vector3(px, 0, 2.6))
	# v0.44.1: brifing salonu kapısının önünü kapatan bank kaldırıldı
	_directory(w, F + Vector3(3.88, 1.7, 6.0), Vector3(-1, 0, 0))
	_plate(w, F + Vector3(-3.88, 2.55, 5.8), Vector3(1, 0, 0), "BRİFİNG SALONU")
	_plate(w, F + Vector3(3.88, 2.55, 3.7), Vector3(-1, 0, 0), "HABERLEŞME · TELSİZ")
	_light(w, F + Vector3(0, H - 0.4, 4.6), 6.0, 0.9)
	_ceiling_lights(w, F, -4, 4, 2, 7.4, H, 2.6)

	# ---- operasyon salonu (x −15…5, z −9…2)
	# video duvarı: kuzey duvarı, 6 sütun × 3 sıra, ortada büyük harita
	var vw_cols: = [Color(0.08, 0.2, 0.35), Color(0.12, 0.28, 0.22), Color(0.22, 0.2, 0.12), Color(0.1, 0.16, 0.3)]
	var feeds: = ["KAMERA 01\nÇARŞIBAŞI", "KAMERA 02\nANA CADDE", "KAMERA 07\nPARK", "KAMERA 11\nYOKUŞBAŞI", "KAMERA 14\nSANAYİ", "KAMERA 19\nYEŞİLEVLER",
		"KAMERA 22\nKÖPRÜ", "KAMERA 23\nGARAJ", "MOBESE 31\nHASTANE", "MOBESE 32\nOTOGAR", "PLAKA OKUMA\n3 ALARM", "155 ÇAĞRI\nKUYRUK: 4"]
	w.box(Vector3(18.2, 3.0, 0.12), F + Vector3(-5, 1.85, -8.8), Tex.color_mat(Color(0.03, 0.03, 0.04), 0.3), false)
	var fi: = 0
	for r in 3:
		for c in 6:
			if r < 2 and (c == 2 or c == 3):
				continue
			var sc: = F + Vector3(-12.75 + c * 3.1, 0.92 + r * 0.95, -8.72)
			_screen(w, sc, Vector3(0, 0, 1), 3.0, 0.88, vw_cols[(r + c) % vw_cols.size()], feeds[fi % feeds.size()], 13, 1.1)
			fi += 1
	# büyük harita (ortada 2×2)
	var mp: = F + Vector3(-5, 1.395, -8.71)
	w.box(Vector3(6.1, 1.85, 0.02), mp, Tex.emissive_mat(Color(0.05, 0.12, 0.22), 1.0), false)
	for k in 7:
		w.box(Vector3(6.0, 0.012, 0.005), mp + Vector3(0, -0.85 + k * 0.28, 0.012), Tex.emissive_mat(Color(0.15, 0.35, 0.55), 0.8), false)
		w.box(Vector3(0.012, 1.8, 0.005), mp + Vector3(-2.9 + k * 0.97, 0, 0.012), Tex.emissive_mat(Color(0.15, 0.35, 0.55), 0.8), false)
	for z in [[Vector3(-1.9, 0.35, 0), Color(0.9, 0.25, 0.1), "YOKUŞBAŞI"], [Vector3(0.2, -0.1, 0), Color(0.95, 0.75, 0.1), "ÇARŞIBAŞI"],
			[Vector3(1.9, 0.45, 0), Color(0.25, 0.55, 1.0), "YEŞİLEVLER"], [Vector3(-0.6, -0.6, 0), Color(0.6, 0.6, 0.65), "SANAYİ"], [Vector3(2.2, -0.55, 0), Color(0.3, 0.85, 0.4), "EMNİYET"]]:
		w.box(Vector3(1.2, 0.5, 0.004), mp + z[0] + Vector3(0, 0, 0.018), Tex.emissive_mat(z[1], 0.55), false)
		w.label(z[2], mp + z[0] + Vector3(0, 0, 0.03), 18, Color(1, 1, 1), 0.0, 3)
	w.label("İLÇE CANLI DURUM HARİTASI", mp + Vector3(0, 0.8, 0.03), 20, Color(0.75, 0.9, 1.0), 0.0, 3)
	w.box(Vector3(18.2, 0.04, 0.05), F + Vector3(-5, 3.38, -8.72), blue_led, false)
	w.box(Vector3(18.2, 0.04, 0.05), F + Vector3(-5, 0.34, -8.72), blue_led, false)
	# konsol sıraları (3 sıra, kuzeye bakar)
	var ri: = 0
	for rz in [-5.8, -3.3, -0.8]:
		var y_up: = 0.0
		var x0: = -13.4
		var x1: = 3.4
		w.box(Vector3(x1 - x0, 0.05, 0.9), F + Vector3((x0 + x1) * 0.5, 0.75 + y_up, rz), desk_top, false)
		w.box(Vector3(x1 - x0, 0.7, 0.06), F + Vector3((x0 + x1) * 0.5, 0.37 + y_up, rz - 0.42), desk_body, false)
		w.box(Vector3(x1 - x0, 0.03, 0.03), F + Vector3((x0 + x1) * 0.5, 0.74 + y_up, rz - 0.455), blue_led, false)
		InteriorBuilder._collider(w, Vector3(x1 - x0, 0.78, 0.9), F + Vector3((x0 + x1) * 0.5, 0.39, rz))
		var k: = 0
		var sx: = x0 + 1.0
		while sx < x1 - 0.5:
			for m in 3:
				_monitor(w, F + Vector3(sx + (m - 1) * 0.5, 0.775 + y_up, rz - 0.22), - (m - 1) * 0.25, vw_cols[(k + m + ri) % vw_cols.size()].lightened(0.25), 0.46)
			_chair(w, F + Vector3(sx, 0, rz + 0.75), PI, fabric)
			w.box(Vector3(0.18, 0.04, 0.12), F + Vector3(sx + 0.55, 0.795, rz + 0.15), Tex.color_mat(Color(0.05, 0.05, 0.06)), false)
			sx += 2.15
			k += 1
		ri += 1
	# vardiya amiri kürsüsü (arka)
	w.box(Vector3(4.0, 0.2, 1.6), F + Vector3(-10.5, 0.1, 0.9), Tex.color_mat(Color(0.18, 0.19, 0.22), 0.6), true)
	_desk(w, F + Vector3(-10.5, 0.2, 0.75), PI, desk_top, desk_body, 77, 3, 2.2, 0.8)
	_chair(w, F + Vector3(-10.5, 0.2, 1.5), PI, fabric, true)
	w.label("VARDİYA AMİRİ", F + Vector3(-10.5, 1.3, 1.16), 10, Color(0.75, 0.85, 1.0), PI, 0)
	_title(w, F + Vector3(-10.5, 3.1, 1.85), Vector3(0, 0, -1), "OPERASYON SALONU", Color(0.75, 0.85, 1.0), 26)
	# yan duvar: durum panoları
	_screen(w, F + Vector3(-14.82, 1.8, -4.5), Vector3(1, 0, 0), 3.0, 1.5, Color(0.1, 0.18, 0.3), "AKTİF EKİPLER\nEkip 1 ● devriye · Çarşıbaşı\nEkip 2 ● olay yeri · Park\nEkip 3 ● merkez\nÖH Tim 1 ● hazır", 13)
	_screen(w, F + Vector3(-14.82, 1.8, -0.8), Vector3(1, 0, 0), 2.4, 1.3, Color(0.25, 0.08, 0.08), "ARANANLAR\n—", 14)
	_light(w, F + Vector3(-9, H - 0.5, -3.5), 7.0, 0.55, Color(0.75, 0.85, 1.0))
	_light(w, F + Vector3(-1, H - 0.5, -3.5), 7.0, 0.55, Color(0.75, 0.85, 1.0))
	_light(w, F + Vector3(-5, 2.0, -7.5), 6.0, 0.6, Color(0.45, 0.65, 1.0))
	_ceiling_lights(w, F, -15, 5, -9, 2, H, 3.4, Color(0.85, 0.9, 1.0))

	# ---- takip & harita odası (x 5…15, z −9…2)
	var mt: = F + Vector3(10, 0, -4.0)
	w.box(Vector3(4.2, 0.85, 2.4), mt + Vector3(0, 0.43, 0), desk_body, true)
	w.box(Vector3(4.0, 0.02, 2.2), mt + Vector3(0, 0.87, 0), Tex.emissive_mat(Color(0.06, 0.16, 0.28), 1.1), false)
	for k in 9:
		w.box(Vector3(3.95, 0.004, 0.012), mt + Vector3(0, 0.882, -1.0 + k * 0.25), Tex.emissive_mat(Color(0.2, 0.45, 0.7), 0.9), false)
	for k in 9:
		w.box(Vector3(0.012, 0.004, 2.15), mt + Vector3(-1.9 + k * 0.475, 0.882, 0), Tex.emissive_mat(Color(0.2, 0.45, 0.7), 0.9), false)
	for zz in [[Vector3(-1.2, 0, -0.5), Color(0.95, 0.3, 0.1), "YOKUŞBAŞI"], [Vector3(0.3, 0, 0.3), Color(0.95, 0.8, 0.15), "ÇARŞIBAŞI"], [Vector3(1.3, 0, -0.6), Color(0.3, 0.6, 1.0), "YEŞİLEVLER"]]:
		w.box(Vector3(1.0, 0.004, 0.6), mt + zz[0] + Vector3(0, 0.886, 0), Tex.emissive_mat(zz[1], 0.6), false)
		var lb: = w.label(zz[2], mt + zz[0] + Vector3(0, 0.9, 0), 16, Color(1, 1, 1), 0.0, 3)
		lb.rotation.x = - PI * 0.5
	for k in 6:
		w.cylinder(0.03, 0.08, mt + Vector3(-1.6 + k * 0.62, 0.92, 0.4 - (k % 3) * 0.35), Tex.color_mat(Color(0.9, 0.15, 0.1), 0.4))
	# kanıt panosu (doğu duvarı): fotoğraflar, iplerle bağlantılar
	var eb: = F + Vector3(14.84, 1.65, -4.5)
	w.box(Vector3(0.04, 1.8, 5.2), eb, Tex.color_mat(Color(0.62, 0.45, 0.3), 0.95), false)
	w.label("ÇETE YAPILANMASI — DOSYA 2026/114", eb + Vector3(-0.03, 0.75, 0), 14, Color(0.1, 0.08, 0.06), - PI * 0.5, 0)
	var pins: Array = []
	var names: = ["ÇAKAL\nNECMİ", "TAYFUR", "ULAK", "KARTAL\nRIFAT", "MÜZAYEDE", "?", "KARA\nCEMİL", "SANAYİ\nGARAJ"]
	var pins_pos: = [Vector2(-2.0, 0.25), Vector2(-1.2, -0.35), Vector2(-2.1, -0.5), Vector2(1.7, 0.3), Vector2(1.0, -0.4), Vector2(0.0, 0.35), Vector2(-0.2, -0.3), Vector2(2.0, -0.45)]
	for k in pins_pos.size():
		var pp: Vector2 = pins_pos[k]
		var c: = eb + Vector3(-0.03, pp.y, pp.x)
		w.box(Vector3(0.01, 0.34, 0.28), c, Tex.color_mat(Color(0.95, 0.94, 0.9)), false)
		w.box(Vector3(0.008, 0.2, 0.22), c + Vector3(-0.006, 0.04, 0), Tex.color_mat(Color(0.35 + 0.05 * k, 0.33, 0.3)), false)
		w.label(names[k], c + Vector3(-0.012, -0.12, 0), 8, Color(0.1, 0.1, 0.1), - PI * 0.5, 0)
		w.sphere(0.018, c + Vector3(-0.02, 0.16, 0), Tex.color_mat(Color(0.85, 0.1, 0.1), 0.4))
		pins.append(c + Vector3(-0.025, 0.16, 0))
	var red_s: = Tex.color_mat(Color(0.8, 0.05, 0.05), 0.6)
	for e in [[0, 1], [0, 2], [1, 2], [3, 4], [0, 5], [3, 5], [6, 4], [6, 1], [3, 7]]:
		_seg(w, pins[e[0]], pins[e[1]], 0.008, red_s)
	# beyaz tahta (kuzey duvarı): zaman çizelgesi
	w.box(Vector3(3.6, 1.3, 0.04), F + Vector3(10, 1.7, -8.83), Tex.color_mat(Color(0.97, 0.97, 0.95), 0.25), false)
	w.label("TAKİP ÇİZELGESİ\n21:40  Çakal ulağı Yokuşbaşı kapısında\n22:15  Kartal aracı (siyah) çarşıda\n23:00  Kuyumcu kapanışı — sivil ekip\n00:30  Sanayi garajı — teknik takip", F + Vector3(10, 1.7, -8.8), 12, Color(0.12, 0.15, 0.35), 0.0, 0)
	_desk(w, F + Vector3(6.4, 0, -7.6), 0.0, white_lam, grey_body, 81, 2)
	_chair(w, F + Vector3(6.4, 0, -8.35), 0.0, fabric)
	_desk(w, F + Vector3(13.6, 0, 0.9), PI, white_lam, grey_body, 82, 2)
	_chair(w, F + Vector3(13.6, 0, 1.6), PI, fabric)
	_title(w, F + Vector3(10.0, 3.1, -8.85), Vector3(0, 0, 1), "TAKİP VE HARİTA ODASI", Color(0.1, 0.2, 0.5), 24)
	_plate(w, F + Vector3(4.88, 2.55, -1.3), Vector3(-1, 0, 0), "TAKİP ODASI")
	_plate(w, F + Vector3(12.7, 2.55, 2.12), Vector3(0, 0, 1), "TAKİP ODASI")
	_light(w, F + Vector3(10, H - 0.5, -4), 7.0, 0.9)
	_ceiling_lights(w, F, 5, 15, -9, 2, H, 3.0)

	# ---- brifing salonu (x −15…−4, z 2…9)
	_screen(w, F + Vector3(-14.82, 1.9, 5.5), Vector3(1, 0, 0), 4.0, 2.2, Color(0.1, 0.14, 0.24), "OPERASYON BRİFİNGİ\n\nHedef: Yokuşbaşı çete yapılanması\nEkipler: ÖH Tim 1 · Asayiş 2 · Sivil 3\nSaat: 04:30 · Şafak operasyonu", 18)
	w.box(Vector3(0.6, 1.1, 0.5), F + Vector3(-13.6, 0.55, 3.2), Tex.color_mat(Color(0.32, 0.22, 0.14), 0.5), true)
	w.box(Vector3(0.66, 0.04, 0.56), F + Vector3(-13.6, 1.12, 3.2), Tex.color_mat(Color(0.25, 0.17, 0.1), 0.5), false, 0.3)
	w.label("★", F + Vector3(-13.29, 0.8, 3.2), 30, Color(0.85, 0.7, 0.3), PI * 0.5, 0)
	for r in 4:
		for k in 5:
			_chair(w, F + Vector3(-11.6 + r * 1.6, 0, 3.3 + k * 1.15), - PI * 0.5, fabric)
	_flag_stand(w, F + Vector3(-14.4, 0, 8.4), true, -1.0)
	_title(w, F + Vector3(-9.5, 3.1, 8.85), Vector3(0, 0, -1), "BRİFİNG SALONU", Color(0.1, 0.2, 0.5), 26)
	_light(w, F + Vector3(-9.5, H - 0.5, 5.5), 7.0, 0.8)
	_ceiling_lights(w, F, -15, -4, 2, 9, H, 2.75)

	# ---- haberleşme / telsiz odası (x 4…15, z 2…9)
	for k in 6:
		var rx: = 14.55
		var rz: = 2.8 + k * 0.62
		w.box(Vector3(0.7, 2.1, 0.6), F + Vector3(rx, 1.05, rz), Tex.color_mat(Color(0.08, 0.08, 0.1), 0.4, 0.4), true)
		for led in 8:
			var lc: Color = [Color(0.1, 1.0, 0.3), Color(1.0, 0.6, 0.1), Color(0.2, 0.5, 1.0)][(k + led) % 3]
			w.box(Vector3(0.01, 0.025, 0.025), F + Vector3(rx - 0.355, 0.5 + led * 0.2, rz - 0.15 + (led % 3) * 0.12), Tex.emissive_mat(lc, 2.2), false)
	w.label("SUNUCU · TELSİZ RÖLE", F + Vector3(14.18, 2.25, 4.4), 12, Color(0.75, 0.85, 1.0), - PI * 0.5, 2)
	w.box(Vector3(8.0, 0.05, 0.9), F + Vector3(8.4, 0.75, 8.35), desk_top, false)
	w.box(Vector3(8.0, 0.7, 0.06), F + Vector3(8.4, 0.37, 8.78), desk_body, false)
	InteriorBuilder._collider(w, Vector3(8.0, 0.78, 0.9), F + Vector3(8.4, 0.39, 8.35))
	for k in 3:
		var ox: = 6.0 + k * 2.4
		_monitor(w, F + Vector3(ox - 0.3, 0.775, 8.55), 0.0 + PI, Color(0.2, 0.4, 0.3))
		_monitor(w, F + Vector3(ox + 0.3, 0.775, 8.55), 0.0 + PI, Color(0.25, 0.3, 0.5))
		w.box(Vector3(0.36, 0.14, 0.24), F + Vector3(ox + 0.8, 0.85, 8.4), Tex.color_mat(Color(0.12, 0.12, 0.13), 0.4), false)
		w.box(Vector3(0.2, 0.03, 0.02), F + Vector3(ox + 0.8, 0.88, 8.27), Tex.emissive_mat(Color(1.0, 0.55, 0.1), 1.5), false)
		_chair(w, F + Vector3(ox, 0, 7.55), 0.0, fabric)
	_screen(w, F + Vector3(8.5, 1.9, 2.12), Vector3(0, 0, 1), 3.0, 1.2, Color(0.25, 0.1, 0.1), "155 İHBAR HATTI\nBekleyen çağrı: 4 · Ort. yanıt: 9 sn\nSon: Çarşıbaşı'nda kavga ihbarı", 14)
	_title(w, F + Vector3(9.5, 3.1, 8.85), Vector3(0, 0, -1), "HABERLEŞME · TELSİZ ODASI", Color(0.1, 0.2, 0.5), 22)
	_plate(w, F + Vector3(12.7, 2.55, 1.88), Vector3(0, 0, -1), "HABERLEŞME · TELSİZ")
	_light(w, F + Vector3(9, H - 0.5, 5.5), 6.5, 0.8)
	_ceiling_lights(w, F, 4, 15, 2, 9, H, 2.75)


# ------------------------------------------------------------------ zemin kat — otopark ve Özel Harekât
static func build_garaj(w: WorldBuilder) -> void:
	var F: = GARAGE_F
	var H: = 4.2
	var conc: = Tex.pbr("concrete", Vector3(3, 3, 3), null, 0.9)
	var wall_m: = Tex.color_mat(Color(0.72, 0.72, 0.7), 0.95)
	var ceil_m: = Tex.color_mat(Color(0.55, 0.55, 0.54), 0.95)
	var yellow: = Tex.color_mat(Color(0.95, 0.75, 0.1), 0.6)
	var white_p: = Tex.color_mat(Color(0.92, 0.92, 0.9), 0.7)
	var black: = Tex.color_mat(Color(0.06, 0.06, 0.07), 0.6)
	var steel: = Tex.color_mat(Color(0.55, 0.57, 0.6), 0.35, 0.8)
	var olive: = Tex.color_mat(Color(0.12, 0.14, 0.12), 0.6)
	var x0: = -21.0
	var x1: = 21.0
	_shell(w, F, x0, x1, -10, 9, H, conc, wall_m, ceil_m, [[RAMP_X0 - F.x - x0, RAMP_X1 - F.x - x0]], 3.6)
	# duvar dibi sarı-siyah bant
	for seg in [[Vector3(x0 + 0.16, 0, -0.5), Vector3(0.02, 0.6, 19.0)], [Vector3(x1 - 0.16, 0, -0.5), Vector3(0.02, 0.6, 19.0)], [Vector3(0, 0, -9.84), Vector3(42.0, 0.6, 0.02)], [Vector3(0, 0, 8.84), Vector3(42.0, 0.6, 0.02)]]:
		w.box(seg[1], F + seg[0] + Vector3(0, 0.3, 0), yellow, false)
	w.label("ZEMİN KAT — OTOPARK", F + Vector3(-10, 3.0, 8.82), 40, Color(0.15, 0.15, 0.17), PI, 0)
	# v0.44.2: yeni düzen — kuzeyde 11 dik park yeri, ortada 9 m'lik çift yönlü ana yol, güney-batıda zırhlı
	# park yerleri, ortada asansör holü, güney-doğuda çitle ayrılmış Özel Harekât birimi; kolonlar park
	# çizgilerinin uçlarında (yola taşmaz), rampa iniş alanı (x 13…20) tamamen boş.
	var col_pos: Array = []
	for cx in [-14.2, -8.4, -2.6, 3.2, 9.0]:
		col_pos.append(Vector3(cx, 0, -4.75))
	for cx in [-16.4, -9.2]:
		col_pos.append(Vector3(cx, 0, 3.55))
	for c in col_pos:
		var cp: Vector3 = F + c
		w.box(Vector3(0.5, H, 0.5), cp + Vector3(0, H * 0.5, 0), wall_m)
		for k in 4:
			w.box(Vector3(0.52, 0.15, 0.52), cp + Vector3(0, 0.08 + k * 0.3, 0), yellow if k % 2 == 0 else black, false)
	var stop_m: = Tex.color_mat(Color(0.85, 0.75, 0.15), 0.7)
	# kuzey sıra: çizgiler, takozlar, numaralar
	for k in 12:
		var lx: = -20.0 + k * 2.9
		w.box(Vector3(0.1, 0.01, 5.2), F + Vector3(lx, 0.012, -7.4), white_p, false)
		if k < 11:
			w.box(Vector3(1.4, 0.1, 0.18), F + Vector3(lx + 1.45, 0.05, -9.35), stop_m, false)
			var txt: = str(k + 1) if k < 8 or k == 10 else "MİSAFİR"
			w.label(txt, F + Vector3(lx + 1.45, 0.03, -5.4), 48 if k < 8 or k == 10 else 30, Color(0.92, 0.92, 0.9), PI, 0).rotation.x = - PI * 0.5
	w.box(Vector3(32.0, 0.01, 0.1), F + Vector3(-4.0, 0.012, -4.8), white_p, false)
	# ana yol: kesik orta çizgi, yön okları, "ÇIKIŞ" yazısı
	var dxl: = -19.0
	while dxl < 12.0:
		w.box(Vector3(1.6, 0.01, 0.12), F + Vector3(dxl, 0.012, -0.6), white_p, false)
		dxl += 3.2
	for ax in [-10.0, 2.0]:
		w.box(Vector3(1.4, 0.01, 0.22), F + Vector3(ax, 0.012, -2.6), white_p, false)
		w.box(Vector3(0.5, 0.01, 0.5), F + Vector3(ax + 0.75, 0.012, -2.6), white_p, false, PI * 0.25)
		w.box(Vector3(1.4, 0.01, 0.22), F + Vector3(ax + 0.8, 0.012, 1.4), white_p, false)
		w.box(Vector3(0.5, 0.01, 0.5), F + Vector3(ax + 0.05, 0.012, 1.4), white_p, false, PI * 0.25)
	w.label("ÇIKIŞ  →", F + Vector3(8.0, 0.03, -2.6), 70, Color(0.95, 0.95, 0.95), PI * 0.5, 0).rotation.x = - PI * 0.5
	# güney-batı: zırhlı/çevik kuvvet park yerleri (geniş)
	for k in 5:
		var lx: = -20.0 + k * 3.6
		w.box(Vector3(0.1, 0.01, 5.4), F + Vector3(lx, 0.012, 6.3), white_p, false)
		if k < 4:
			w.box(Vector3(1.8, 0.1, 0.18), F + Vector3(lx + 1.8, 0.05, 8.4), stop_m, false)
	w.box(Vector3(14.4, 0.01, 0.1), F + Vector3(-12.8, 0.012, 3.6), white_p, false)
	# asansör holüne yaya geçidi
	for k in 6:
		w.box(Vector3(2.2, 0.01, 0.3), F + Vector3(0, 0.012, 3.0 + k * 0.5), white_p, false)
	# ekip araçları — kuzey sıra (burunları duvara)
	var pol: = ["polis", "polis", "polis", "polis", "polis", "sivil_polis", "sivil_polis", "", "", "", "polis"]
	for k in pol.size():
		if pol[k] == "":
			continue
		static_car(w, pol[k], F + Vector3(-18.55 + k * 2.9, 0, -7.3), 0.0, Color(0.12, 0.13, 0.15) if pol[k] == "sivil_polis" else Color(1, 1, 1))
	# güney sıra: zırhlılar ve yedek ekip otoları (burunları duvara)
	static_car(w, "zirhli", F + Vector3(-18.2, 0, 6.2), PI, Color(1, 1, 1))
	static_car(w, "zirhli", F + Vector3(-14.6, 0, 6.2), PI, Color(1, 1, 1))
	static_car(w, "polis", F + Vector3(-11.0, 0, 6.2), PI, Color(1, 1, 1))
	static_car(w, "polis", F + Vector3(-7.4, 0, 6.2), PI, Color(1, 1, 1))
	# kuzey-doğu: rampa ağzı (gerçek rampa, sokağa çıkar) — kepenk yukarıda, bariyer kolu kalkık
	var rx: = (RAMP_X0 + RAMP_X1) * 0.5 - F.x
	w.box(Vector3(6.6, 0.5, 0.25), F + Vector3(rx, 3.85, -9.75), Tex.pbr("shutter", Vector3(2, 2, 2)), false)
	w.label("ÇIKIŞ ▲ RAMPA", F + Vector3(rx, 3.86, -9.6), 26, Color(0.1, 0.1, 0.1), 0.0, 0)
	w.box(Vector3(0.25, 1.0, 0.25), F + Vector3(rx - 3.45, 0.5, -8.9), Tex.color_mat(Color(0.85, 0.85, 0.85), 0.5), true)
	w.box(Vector3(0.08, 3.0, 0.08), F + Vector3(rx - 3.45, 2.5, -8.9), Tex.color_mat(Color(0.85, 0.1, 0.1), 0.5), false)
	for k in 4:
		w.box(Vector3(0.085, 0.35, 0.085), F + Vector3(rx - 3.45, 1.4 + k * 0.7, -8.9), white_p, false)
	for k in 6:
		w.box(Vector3(0.3, 0.012, 1.4), F + Vector3(rx - 2.5 + k, 0.014, -6.2), white_p, false)
	w.label("↑ ÇIKIŞ", F + Vector3(rx, 0.03, -7.6), 90, Color(0.95, 0.95, 0.95), 0.0, 0).rotation.x = - PI * 0.5
	# asansör holü: cam bölme
	_lift_core(w, F, H, "garaj")
	_glass_wall(w, F + Vector3(-3.6, 0, 5.6), F + Vector3(3.6, 0, 5.6), F.y, H, wall_m, [[2.8, 4.4]], 2.6)
	_glass_wall(w, F + Vector3(-3.6, 0, 5.6), F + Vector3(-3.6, 0, 7.4), F.y, H, wall_m, [], 2.6)
	_glass_wall(w, F + Vector3(3.6, 0, 5.6), F + Vector3(3.6, 0, 7.4), F.y, H, wall_m, [], 2.6)
	w.box(Vector3(7.0, 0.012, 1.8), F + Vector3(0, 0.008, 6.5), Tex.pbr("tiles", Vector3(0.8, 0.8, 0.8), Tex.tiles(Color(0.82, 0.83, 0.84), Color(0.66, 0.68, 0.7)), 1.0), false)
	_directory(w, F + Vector3(2.6, 1.7, 7.38), Vector3(0, 0, -1))
	_plate(w, F + Vector3(0, 2.75, 5.55), Vector3(0, 0, -1), "ASANSÖR HOLÜ", 1.6)
	_title(w, F + Vector3(-10.0, 3.2, -9.82), Vector3(0, 0, 1), "EKİP ARAÇLARI", Color(0.15, 0.15, 0.17), 40)
	_title(w, F + Vector3(-16.4, 3.2, 8.82), Vector3(0, 0, -1), "ÇEVİK KUVVET", Color(0.15, 0.15, 0.17), 36)
	_title(w, F + Vector3(-20.82, 2.6, 1.0), Vector3(1, 0, 0), "ARAÇ BAKIM · YIKAMA", Color(0.15, 0.15, 0.17), 26)
	# ---- Özel Harekât birimi (x 4.5…21, z 3.4…9): çitle ayrılmış, iki siyah zırhlı, dolaplar, raf, depo
	w.box(Vector3(16.5, 0.012, 5.6), F + Vector3(12.75, 0.007, 6.2), Tex.color_mat(Color(0.2, 0.22, 0.2), 0.9), false)
	w.box(Vector3(16.5, 0.012, 0.22), F + Vector3(12.75, 0.014, 3.45), yellow, false)
	for k in 3:
		w.box(Vector3(0.1, 0.01, 5.4), F + Vector3(4.6 + k * 3.6, 0.015, 6.3), yellow, false)
	w.label("ÖZEL HAREKÂT", F + Vector3(16.5, 0.03, 2.9), 26, Color(0.95, 0.8, 0.15), 0.0, 0).rotation.x = - PI * 0.5
	static_car(w, "zirhli", F + Vector3(6.4, 0, 6.3), PI, Color(0.07, 0.08, 0.08), "ÖZEL HAREKÂT")
	static_car(w, "zirhli", F + Vector3(10.0, 0, 6.3), PI, Color(0.07, 0.08, 0.08), "ÖZEL HAREKÂT")
	# tel çit (x 12…21, z 3.4) ve yaya kapısı (x 13.4…14.6)
	var fx: = 12.0
	while fx <= 21.0:
		if fx < 13.4 or fx > 14.6:
			w.box(Vector3(0.06, 2.2, 0.06), F + Vector3(fx, 1.1, 3.4), steel, false)
		fx += 1.0
	for seg in [[12.0, 13.4], [14.6, 20.85]]:
		var sa: float = seg[0]
		var sb: float = seg[1]
		for k in 5:
			w.box(Vector3(sb - sa, 0.025, 0.025), F + Vector3((sa + sb) * 0.5, 0.2 + k * 0.48, 3.4), steel, false)
		w.box(Vector3(sb - sa, 1.9, 0.01), F + Vector3((sa + sb) * 0.5, 1.15, 3.4), Tex.color_mat(Color(0.5, 0.52, 0.55, 0.35), 0.4, 0.6), false)
		InteriorBuilder._collider(w, Vector3(sb - sa, 2.2, 0.1), F + Vector3((sa + sb) * 0.5, 1.1, 3.4))
	w.box(Vector3(1.4, 0.3, 0.04), F + Vector3(17.5, 2.45, 3.37), Tex.color_mat(Color(0.12, 0.14, 0.12), 0.6), false)
	w.label("ÖZEL HAREKÂT", F + Vector3(17.5, 2.45, 3.34), 16, Color(0.95, 0.85, 0.55), PI, 0)
	w.box(Vector3(0.05, 1.0, 5.0), F + Vector3(20.82, 3.3, 6.2), olive, false)
	w.label("ÖZEL HAREKÂT ŞUBE", F + Vector3(20.78, 3.4, 6.6), 30, Color(0.92, 0.85, 0.6), - PI * 0.5, 3)
	w.label("★", F + Vector3(20.78, 3.4, 4.2), 50, Color(0.85, 0.7, 0.3), - PI * 0.5, 0)
	# dolaplar (doğu duvarı)
	for k in 9:
		var lp: = F + Vector3(20.55, 0, 3.95 + k * 0.55)
		w.box(Vector3(0.55, 2.0, 0.52), lp + Vector3(0, 1.0, 0), olive, true)
		w.box(Vector3(0.01, 1.9, 0.02), lp + Vector3(-0.28, 1.0, 0.25), black, false)
		for v in 3:
			w.box(Vector3(0.01, 0.02, 0.3), lp + Vector3(-0.28, 1.7 + v * 0.05, 0), black, false)
		w.box(Vector3(0.01, 0.08, 0.1), lp + Vector3(-0.28, 1.1, -0.15), white_p, false)
	# bank (dolapların önünde)
	w.box(Vector3(0.45, 0.06, 2.4), F + Vector3(19.6, 0.45, 5.0), Tex.color_mat(Color(0.4, 0.28, 0.18), 0.6), false)
	for bz in [4.0, 6.0]:
		w.box(Vector3(0.4, 0.44, 0.08), F + Vector3(19.6, 0.22, bz), steel, false)
	InteriorBuilder._collider(w, Vector3(0.45, 0.5, 2.4), F + Vector3(19.6, 0.25, 5.0))
	# teçhizat rafı (güney duvarı): kask, yelek, kalkan
	var rack: = F + Vector3(14.0, 0, 8.55)
	w.box(Vector3(3.2, 2.1, 0.5), rack + Vector3(0, 1.05, 0), Tex.color_mat(Color(0.3, 0.32, 0.3), 0.6, 0.4), true)
	for k in 5:
		w.sphere(0.15, rack + Vector3(-1.25 + k * 0.62, 1.85, -0.2), black)
		w.box(Vector3(0.5, 0.7, 0.08), rack + Vector3(-1.25 + k * 0.62, 1.1, -0.3), olive, false)
		w.box(Vector3(0.46, 0.08, 0.02), rack + Vector3(-1.25 + k * 0.62, 1.2, -0.35), white_p, false)
	w.label("POLİS", rack + Vector3(0, 1.2, -0.37), 10, Color(0.1, 0.1, 0.1), PI, 0)
	for k in 4:
		w.box(Vector3(0.55, 0.95, 0.04), rack + Vector3(-1.0 + k * 0.66, 0.5, -0.36), Tex.color_mat(Color(0.65, 0.72, 0.8, 0.45), 0.1, 0.2), false, 0.1)
	# silah deposu kafesi (x 16.2…18.9, z 6.6…9)
	var cage: = F + Vector3(17.55, 0, 7.8)
	for k in 7:
		w.box(Vector3(0.04, 2.6, 0.04), cage + Vector3(-1.35 + k * 0.45, 1.3, -1.2), steel, false)
	for k in 6:
		w.box(Vector3(2.7, 0.03, 0.03), cage + Vector3(0, 0.2 + k * 0.48, -1.2), steel, false)
	for k in 6:
		w.box(Vector3(0.03, 0.03, 2.4), cage + Vector3(-1.35, 0.2 + k * 0.48, 0), steel, false)
		w.box(Vector3(0.03, 0.03, 2.4), cage + Vector3(1.35, 0.2 + k * 0.48, 0), steel, false)
	InteriorBuilder._collider(w, Vector3(2.7, 2.6, 0.1), cage + Vector3(0, 1.3, -1.2))
	InteriorBuilder._collider(w, Vector3(0.1, 2.6, 2.4), cage + Vector3(-1.35, 1.3, 0))
	InteriorBuilder._collider(w, Vector3(0.1, 2.6, 2.4), cage + Vector3(1.35, 1.3, 0))
	w.box(Vector3(2.4, 1.6, 0.4), cage + Vector3(0, 0.8, 0.95), Tex.color_mat(Color(0.25, 0.27, 0.25), 0.6, 0.5), true)
	for k in 5:
		w.box(Vector3(0.08, 0.9, 0.05), cage + Vector3(-1.0 + k * 0.5, 1.0, 0.73), black, false)
	w.label("SİLAH DEPOSU", cage + Vector3(0, 2.75, -1.22), 20, Color(0.95, 0.2, 0.15), PI, 3)
	# taktik tahta (çitin iç yüzünde)
	w.box(Vector3(2.4, 1.2, 0.04), F + Vector3(16.6, 1.5, 3.47), Tex.color_mat(Color(0.97, 0.97, 0.95), 0.3), false)
	w.label("TİM 1  ● HAZIR\nTİM 2  ● EĞİTİMDE\nTİM 3  ● İZİNLİ\n\nŞafak operasyonu 04:30 — Yokuşbaşı", F + Vector3(16.6, 1.5, 3.5), 12, Color(0.1, 0.15, 0.3), 0.0, 0)
	# akaryakıt / yıkama köşesi (güney batı)
	w.box(Vector3(0.6, 1.6, 0.4), F + Vector3(-20.5, 0.8, 1.0), Tex.color_mat(Color(0.85, 0.12, 0.1), 0.5), true)
	w.label("YIKAMA", F + Vector3(-20.28, 1.3, 1.0), 12, Color(1, 1, 1), PI * 0.5, 0)
	w.cylinder(0.02, 2.0, F + Vector3(-20.2, 1.0, 1.4), black)
	# tavan boruları ve floresanlar
	for pz in [-5.0, 4.4]:
		w.box(Vector3(41.6, 0.25, 0.25), F + Vector3(0, H - 0.3, pz), Tex.color_mat(Color(0.75, 0.2, 0.15), 0.5, 0.3), false)
	for pz in [-6.0, -0.5, 4.0]:
		var x: = x0 + 2.0
		while x < x1 - 1.0:
			w.box(Vector3(1.4, 0.06, 0.15), F + Vector3(x, H - 0.05, pz), Tex.emissive_mat(Color(0.95, 0.98, 1.0), 2.0), false)
			x += 4.0
	for lp in [Vector3(-16, H - 0.6, -5), Vector3(-6, H - 0.6, -5), Vector3(4, H - 0.6, -5), Vector3(-16, H - 0.6, 4), Vector3(-6, H - 0.6, 4), Vector3(6, H - 0.6, 4), Vector3(16.5, H - 0.6, -5), Vector3(17, H - 0.6, 4)]:
		_light(w, F + lp + Vector3(0, -1.2, 0), 5.5, 0.9, Color(0.92, 0.96, 1.0))   # yeraltı: menzil kısa, sokağa sızmasın
	InteriorBuilder._extinguisher(w, F + Vector3(-20.75, 0, -3.0))
	InteriorBuilder._extinguisher(w, F + Vector3(4.0, 0, 8.75))


## Hareketsiz araç: gerçek araç gövdesi + tekerlekler + tepe lambası + yan yazı + çarpışma kutusu
static func static_car(w: WorldBuilder, id: String, pos: Vector3, yaw: float, paint: Color, side_text: String = "") -> void:
	var d: = CarModels.def(id)
	var W: float = d["W"]
	var L: float = d["L"]
	var root: = Node3D.new()
	root.position = pos - Vector3(0, float(d["gc"]) + 0.05, 0)   # v0.44.2: gerçek araçla aynı yükseklik; tekerlekler yere değer
	root.rotation.y = yaw
	w.geo_root.add_child(root)
	var vis: = Node3D.new()
	vis.position.y = float(d["gc"]) + 0.05
	root.add_child(vis)
	var body: = MeshInstance3D.new()
	body.mesh = CarModels.body_mesh(id)
	body.set_surface_override_material(0, CarModels.paint_mat(paint))
	body.set_surface_override_material(6, CarModels.head_mat())
	body.set_surface_override_material(7, CarModels.tail_mat())
	body.visibility_range_end = 70.0
	vis.add_child(body)
	var wm: = CarModels.wheel_mesh(id)
	var wr: float = d["wr"]
	var tw: = 0.24
	var wx: = W * 0.5 - tw * 0.5 - 0.03
	var zf: = - L * 0.5 + float(d["foh"])
	var zr: = zf + float(d["wb"])
	for p in [Vector3(- wx, wr, zf), Vector3(wx, wr, zf), Vector3(- wx, wr, zr), Vector3(wx, wr, zr)]:
		var mi: = MeshInstance3D.new()
		mi.mesh = wm
		mi.position = p
		mi.rotation.y = PI if p.x < 0 else 0.0
		mi.visibility_range_end = 50.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		vis.add_child(mi)
	if id in ["polis", "zirhli"]:
		var roof: float = d["cabin"][4]
		var roof_t: float = (float(d["cabin"][1]) + float(d["cabin"][2])) * 0.5
		var roof_z: = - L * 0.5 + roof_t * L
		var bar: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(1.1 if id == "polis" else 1.5, 0.06, 0.26)
		bar.mesh = bm
		bar.material_override = CarModels.shared("trim")
		bar.position = Vector3(0, roof + 0.03, roof_z)
		vis.add_child(bar)
		for s in [-1.0, 1.0]:
			var lb: = MeshInstance3D.new()
			var lm: = BoxMesh.new()
			lm.size = Vector3(0.5, 0.1, 0.22)
			lb.mesh = lm
			lb.material_override = Tex.color_mat(Color(0.8, 0.05, 0.05) if s < 0 else Color(0.05, 0.2, 0.9), 0.1)
			lb.position = Vector3(s * 0.27, roof + 0.1, roof_z)
			vis.add_child(lb)
		var txt: = side_text if side_text != "" else ("POLİS" if id == "polis" else "ÇEVİK KUVVET")
		for sx in [-1.0, 1.0]:
			var lbl: = Label3D.new()
			lbl.text = txt
			lbl.font_size = 38 if id == "polis" else 30
			lbl.pixel_size = 0.01
			var ly: = float(CarModels._interp(d["belt"], 0.5)) - 0.3
			lbl.position = Vector3(sx * (CarModels._side_x(d, 0.52, ly) + 0.012), ly, 0.1)
			lbl.rotation.y = sx * PI * 0.5
			lbl.modulate = Color(1, 1, 1) if side_text == "" else Color(0.95, 0.85, 0.5)
			lbl.outline_size = 0
			vis.add_child(lbl)
	var cs: = CollisionShape3D.new()
	var sh: = BoxShape3D.new()
	sh.size = Vector3(W, 1.5, L)
	cs.shape = sh
	cs.transform = Transform3D(Basis(Vector3.UP, yaw), pos + Vector3(0, 0.8, 0))
	w._static_body.add_child(cs)

## Eğimli kutu (z boyunca a'dan b'ye), üst yüzü a ve b'den geçer
static func _sloped(w: WorldBuilder, a: Vector3, b: Vector3, wd: float, th: float, mat: Material, collide: bool = true) -> void:
	var a2: = a - Vector3(0, th * 0.5, 0)
	var b2: = b - Vector3(0, th * 0.5, 0)
	var slope: = - atan2(b2.y - a2.y, absf(b2.z - a2.z))
	var bs: = Basis(Vector3.UP, PI if b2.z < a2.z else 0.0) * Basis(Vector3.RIGHT, slope)
	var xf: = Transform3D(bs, (a2 + b2) * 0.5)
	var size: = Vector3(wd, th, a2.distance_to(b2))
	w._batch(w._box_mesh(size), xf, mat)
	if collide:
		var cs: = CollisionShape3D.new()
		var sh: = BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		cs.transform = xf
		w._static_body.add_child(cs)

## v0.44.1: binanın sağ tarafından (sokaktan bakınca) yeraltı otoparkına inen araç rampası
static func build_ramp(w: WorldBuilder) -> void:
	var conc: = Tex.pbr("concrete", Vector3(3, 3, 3), null, 0.9)
	var deck: = Tex.color_mat(Color(0.3, 0.31, 0.33), 0.9)
	var stone: = Tex.color_mat(Color(0.87, 0.86, 0.83), 0.65)
	var yellow: = Tex.color_mat(Color(0.95, 0.75, 0.1), 0.6)
	var black: = Tex.color_mat(Color(0.06, 0.06, 0.07), 0.6)
	var white_p: = Tex.color_mat(Color(0.92, 0.92, 0.9), 0.7)
	var led: = Tex.emissive_mat(Color(1.0, 0.98, 0.92), 1.8)
	var gy: = GARAGE_F.y
	var x0: = RAMP_X0
	var x1: = RAMP_X1
	var z0: = RAMP_Z0
	var z1: = RAMP_Z1
	var cx: = (x0 + x1) * 0.5
	var wd: = x1 - x0 - 0.3
	# v0.44.5: üç parçalı profil — üstte ve altta yumuşak geçiş (araç tepede takılmasın)
	var pts: Array = [Vector2(z0, 0.0), Vector2(z0 + 3.0, -0.5), Vector2(z1 - 3.0, gy + 0.5), Vector2(z1, gy)]
	for i in 3:
		_sloped(w, Vector3(cx, pts[i].y, pts[i].x), Vector3(cx, pts[i + 1].y, pts[i + 1].x), wd, 0.4, deck)
	var ry: = func(z: float) -> float:
		for i in 3:
			if z <= pts[i + 1].x:
				return lerpf(pts[i].y, pts[i + 1].y, clampf((z - pts[i].x) / (pts[i + 1].x - pts[i].x), 0.0, 1.0))
		return gy
	# şerit çizgileri (profil boyunca parça parça)
	for i in 3:
		var za: float = pts[i].x
		var zb: float = pts[i + 1].x
		for sx in [-1.0, 1.0]:
			_sloped(w, Vector3(cx + sx * (wd * 0.5 - 0.25), ry.call(za) + 0.035, za), Vector3(cx + sx * (wd * 0.5 - 0.25), ry.call(zb) + 0.035, zb), 0.12, 0.02, white_p, false)
		_sloped(w, Vector3(cx, ry.call(za) + 0.035, za), Vector3(cx, ry.call(zb) + 0.035, zb), 0.1, 0.02, yellow, false)
	for k in 9:
		var z: = z0 + 1.5 + k * 2.0
		_sloped(w, Vector3(cx + 0.03, ry.call(z) + 0.035, z), Vector3(cx + 0.03, ry.call(z + 0.06) + 0.035, z + 0.06), wd - 0.8, 0.02, Tex.color_mat(Color(0.4, 0.41, 0.43), 0.9), false)
	# yan duvarlar: yer altında beton, üstte taş (binanın zemin katı)
	for side in [[x0 - 0.15, 0.3, 76.5, x0 + 0.15], [x1 + 0.15, 0.3, x1 - 0.15, 84.4]]:
		var wxc: float = side[0]
		w.box(Vector3(0.3, -gy + 0.2, z1 - z0), Vector3(wxc, (gy - 0.2) * 0.5, (z0 + z1) * 0.5), conc)
		var sa: float = minf(side[2], side[3])
		var sb: float = maxf(side[2], side[3])
		w.box(Vector3(sb - sa, 4.2, z1 - z0 + 0.18), Vector3((sa + sb) * 0.5, 2.1, (z0 + z1) * 0.5 + 0.11), stone)
		# sarı-siyah tampon bandı ve LED şerit (eğim boyunca)
		var ix: float = wxc + (0.17 if wxc < cx else -0.17)
		_sloped(w, Vector3(ix, 0.35, z0), Vector3(ix, gy + 0.35, z1), 0.04, 0.3, yellow, false)
		_sloped(w, Vector3(ix, 2.2, z0), Vector3(ix, gy + 2.2, z1), 0.03, 0.05, led, false)
	# arka duvar (zemin katında) ve v0.44.2: rampaya paralel eğimli tünel tavanı (kaplama, tepeden alta kesintisiz;
	# eskiden ortada havada asılı bir plaka ve üstünde boşluk vardı)
	w.box(Vector3(x1 - x0 + 0.6, 4.2, 0.2), Vector3(cx, 2.1, z1 + 0.1), stone)
	var CH: = 3.6
	_sloped(w, Vector3(cx, CH + 0.3, z0), Vector3(cx, gy + CH + 0.3, z1), x1 - x0, 0.3, Tex.color_mat(Color(0.6, 0.6, 0.6), 0.9), false)
	_sloped(w, Vector3(cx, CH + 0.0, z0 + 0.4), Vector3(cx, gy + CH + 0.0, z1 - 0.2), 0.4, 0.04, led, false)
	for sx in [-1.0, 1.0]:
		_sloped(w, Vector3(cx + sx * 2.2, CH + 0.12, z0 + 0.2), Vector3(cx + sx * 2.2, gy + CH + 0.12, z1), 0.25, 0.25, Tex.color_mat(Color(0.75, 0.2, 0.15), 0.5, 0.3), false)
	# rampa üstünde trafik levhası ve dışbükey ayna
	w.box(Vector3(2.6, 0.5, 0.06), Vector3(cx, 3.0, z0 + 3.0), Tex.color_mat(Color(0.1, 0.25, 0.7), 0.5), false)
	w.label("↓ OTOPARK  ·  10 km/s", Vector3(cx, 3.0, z0 + 2.96), 22, Color(1, 1, 1), PI, 0)
	w.sphere(0.32, Vector3(x1 - 0.6, gy + 2.7, z1 - 1.0), Tex.color_mat(Color(0.8, 0.85, 0.9), 0.05, 0.95))
	w.box(Vector3(0.5, 0.06, 0.06), Vector3(x1 - 0.3, gy + 2.7, z1 - 1.0), black, false)
	# v0.44.2: kepenk — ağızda, sensörle kendi kendine açılıp kapanır (PoliceStation/StationHQ hareket ettirir)
	var shut: = StaticBody3D.new()
	shut.name = "OtoparkKepengi"
	shut.position = Vector3(cx, 1.8, z0 + 0.35)
	var sm: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(x1 - x0 - 0.3, 3.6, 0.08)
	sm.mesh = bm
	var smat: StandardMaterial3D = Tex.pbr("shutter", Vector3(1.2, 1.2, 1.2)).duplicate()
	smat.albedo_color = Color(0.78, 0.8, 0.83)
	smat.metallic = 0.6
	smat.roughness = 0.45
	sm.material_override = smat
	shut.add_child(sm)
	for k in 2:
		var bar: = MeshInstance3D.new()
		var bb: = BoxMesh.new()
		bb.size = Vector3(x1 - x0 - 0.3, 0.12, 0.12)
		bar.mesh = bb
		bar.position = Vector3(0, -1.74 if k == 0 else 0.0, 0)
		bar.material_override = Tex.color_mat(Color(0.3, 0.31, 0.33), 0.4, 0.7)
		shut.add_child(bar)
	# kepengin üstünde uyarı yazısı (kepenkle birlikte kalkar)
	var warn_bg: = MeshInstance3D.new()
	var wbm: = BoxMesh.new()
	wbm.size = Vector3(3.9, 0.75, 0.02)
	warn_bg.mesh = wbm
	warn_bg.material_override = Tex.color_mat(Color(0.85, 0.1, 0.1), 0.5)
	warn_bg.position = Vector3(0, 0.1, -0.06)
	shut.add_child(warn_bg)
	var warn: = Label3D.new()
	warn.text = "YALNIZCA ÇIKIŞ\nDışarıdan araç girişi yoktur"
	warn.font_size = 26
	warn.pixel_size = 0.01
	warn.outline_size = 0
	warn.position = Vector3(0, 0.1, -0.08)
	warn.rotation.y = PI
	shut.add_child(warn)
	var scs: = CollisionShape3D.new()
	var sbs: = BoxShape3D.new()
	sbs.size = bm.size
	scs.shape = sbs
	shut.add_child(scs)
	w.geo_root.add_child(shut)
	w.set_meta("garage_shutter", shut)
	# v0.44.5: otopark güvenlik kulübesi (kaldırımda, rampanın solunda)
	var booth: = Vector3(76.95, 0, 8.35)
	w.box(Vector3(0.9, 1.0, 1.0), booth + Vector3(0, 0.5, 0), Tex.color_mat(Color(0.87, 0.86, 0.83), 0.65))
	w.box(Vector3(0.92, 1.1, 1.02), booth + Vector3(0, 1.55, 0), Tex.color_mat(Color(0.2, 0.3, 0.4, 0.5), 0.05, 0.4), false)
	w.box(Vector3(1.1, 0.12, 1.2), booth + Vector3(0, 2.16, 0), Tex.color_mat(Color(0.06, 0.15, 0.4), 0.45), false)
	w.label("GÜVENLİK", booth + Vector3(0, 2.16, -0.62), 14, Color(1, 1, 1), PI, 0)
	InteriorBuilder._collider(w, Vector3(0.9, 2.2, 1.0), booth + Vector3(0, 1.1, 0))
	# kepenk rayları ve üst kasa
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.12, 3.6, 0.2), Vector3(cx + sx * (x1 - x0 - 0.2) * 0.5, 1.8, z0 + 0.35), Tex.color_mat(Color(0.3, 0.31, 0.33), 0.4, 0.7), false)
	_light(w, Vector3(cx, 3.2, z0 + 4.0), 7.0, 0.9)
	_light(w, Vector3(cx, ry.call(20.0) + 2.6, 20.0), 5.5, 0.8)
	_light(w, Vector3(cx, gy + 2.8, z1 - 2.0), 5.0, 0.8)


static func _tv(w: WorldBuilder, c: Vector3, n: Vector3, news: String) -> void:
	InteriorBuilder._tv(w, c, n, news)


static func build_all(w: WorldBuilder) -> void:
	build_mudurluk(w)
	build_operasyon(w)
	build_garaj(w)
	build_ramp(w)
