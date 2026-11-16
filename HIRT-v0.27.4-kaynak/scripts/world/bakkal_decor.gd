extends RefCounted
class_name BakkalDecor
## v0.30.0: Bakkal ve marketlerin üst düzey iç dekoru.
## 22 ürün tipi (makarna, çay, bakliyat, konserve, salça, kavanoz, baharat, yağ, su, gazoz, kutu kola, süt, deterjan,
## şampuan, sabun, tuvalet kâğıdı, cips, bisküvi, gevrek, lokum, un, şeker) raflarda bölüm bölüm dizilir;
## buzdolabı, dondurma sandığı, şarküteri vitrini, asılı sucuk, ekmek dolabı, manav tezgâhı, açık bakliyat çuvalları,
## tüp, damacana, gazete standı, sigara dolabı, tezgâh takımı (terazi, şeker kavanozları, veresiye defteri),
## tavandan asılı kova-süpürge ve tabelalar. Her dükkân kendi düzeninde ve kendi renk temasında kurulur.
## Bütün küçük parçalar opak renk malzemesiyle WorldBuilder'ın parça birleştiricisine gider (çizim çağrısı artmaz,
## 60 m ötede çizilmez).

class Fr:
	var w
	var o: Vector3
	var yaw: float
	var ax: Vector3
	var az: Vector3
	var fy: float
	func _init(w_, o_: Vector3, yaw_: float, fy_: float = 0.0) -> void:
		w = w_
		o = o_
		yaw = yaw_
		fy = fy_
		var b: = Basis(Vector3.UP, yaw)
		ax = b.x
		az = b.z
	## yerel nokta: x yana, y yukarı, z arka duvara doğru
	func p(x: float, y: float, z: float) -> Vector3:
		return o + ax * x + Vector3(0, y + fy, 0) + az * z
	func local(world: Vector3) -> Vector3:
		var d: = world - o
		return Vector3(d.dot(ax), d.y, d.dot(az))

# ------------------------------------------------------------------ temel parçalar
static var _mesh_cache: Dictionary = {}

static func _cyl_mesh(r: float, h: float, seg: int, top: float) -> Mesh:
	var k: = "c%.3f_%.3f_%d_%.3f" % [r, h, seg, top]
	if not _mesh_cache.has(k):
		var c: = CylinderMesh.new()
		c.bottom_radius = r
		c.top_radius = r if top < 0.0 else top
		c.height = h
		c.radial_segments = seg
		c.rings = 1
		_mesh_cache[k] = c
	return _mesh_cache[k]

static func _sph_mesh(r: float) -> Mesh:
	var k: = "s%.3f" % r
	if not _mesh_cache.has(k):
		var s: = SphereMesh.new()
		s.radius = r
		s.height = r * 2.0
		s.radial_segments = 7
		s.rings = 4
		_mesh_cache[k] = s
	return _mesh_cache[k]

static func M(c: Color, r: float = 0.6, met: float = 0.0) -> Material:
	return Tex.color_mat(c, r, met)

static func B(f: Fr, size: Vector3, x: float, y: float, z: float, mat: Material, collide: bool = false, dy: float = 0.0) -> void:
	f.w.box(size, f.p(x, y, z), mat, collide, f.yaw + dy)

## y = silindirin merkezi
static func C(f: Fr, r: float, h: float, x: float, y: float, z: float, mat: Material, seg: int = 8, top: float = -1.0) -> void:
	f.w._batch(_cyl_mesh(r, h, seg, top), Transform3D(Basis.IDENTITY, f.w.fp(f.p(x, y, z))), mat)

static func S(f: Fr, r: float, x: float, y: float, z: float, mat: Material) -> void:
	f.w._batch(_sph_mesh(r), Transform3D(Basis.IDENTITY, f.w.fp(f.p(x, y, z))), mat)

## face_dy: PI = arka duvardaki yazı (içeriden okunur), PI/2 = sol duvar, -PI/2 = sağ duvar, 0 = ön duvar
static func L(f: Fr, text: String, x: float, y: float, z: float, size: int, col: Color, face_dy: float = PI, outline: int = 2) -> void:
	f.w.label(text, f.p(x, y, z), size, col, f.yaw + face_dy, outline)

## birden çok renk kutusu için: yerel (sx,sz) boyutu raf yönüne göre döner
static func _sz(along_x: bool, wd: float, h: float, dp: float) -> Vector3:
	return Vector3(wd, h, dp) if along_x else Vector3(dp, h, wd)

# ------------------------------------------------------------------ ürünler
## [şekil, en, boy, derinlik/çap, renkler, bant rengi (yoksa null), yığın]
const PROD: = {
	"makarna": ["box", 0.11, 0.2, 0.05, [Color(0.1, 0.25, 0.65), Color(0.95, 0.78, 0.12), Color(0.8, 0.15, 0.1)], Color(0.95, 0.95, 0.9), 1],
	"cay": ["box", 0.1, 0.15, 0.07, [Color(0.75, 0.1, 0.08), Color(0.08, 0.08, 0.08), Color(0.1, 0.4, 0.2), Color(0.8, 0.6, 0.15)], Color(0.92, 0.85, 0.55), 1],
	"bakliyat": ["box", 0.13, 0.22, 0.07, [Color(0.95, 0.95, 0.92), Color(0.85, 0.68, 0.32), Color(0.85, 0.42, 0.2), Color(0.93, 0.85, 0.6)], Color(0.15, 0.5, 0.2), 1],
	"un": ["box", 0.14, 0.24, 0.08, [Color(0.96, 0.96, 0.94)], Color(0.15, 0.35, 0.75), 1],
	"seker": ["box", 0.12, 0.18, 0.06, [Color(0.97, 0.97, 0.97)], Color(0.2, 0.3, 0.7), 1],
	"gevrek": ["box", 0.15, 0.25, 0.055, [Color(0.95, 0.55, 0.1), Color(0.95, 0.8, 0.15), Color(0.75, 0.15, 0.1), Color(0.45, 0.28, 0.15)], Color(0.97, 0.97, 0.95), 1],
	"biskuvi": ["box", 0.2, 0.055, 0.07, [Color(0.15, 0.3, 0.75), Color(0.8, 0.12, 0.12), Color(0.45, 0.25, 0.12), Color(0.95, 0.75, 0.15)], null, 3],
	"lokum": ["box", 0.2, 0.06, 0.13, [Color(0.95, 0.6, 0.7), Color(0.98, 0.95, 0.9)], Color(0.8, 0.15, 0.3), 2],
	"sabun": ["box", 0.09, 0.045, 0.06, [Color(0.96, 0.96, 0.96), Color(0.4, 0.75, 0.4), Color(0.95, 0.65, 0.75), Color(0.45, 0.65, 0.9)], null, 3],
	"deterjan": ["jug", 0.13, 0.27, 0.09, [Color(0.15, 0.35, 0.85), Color(0.95, 0.5, 0.1), Color(0.2, 0.65, 0.3), Color(0.55, 0.25, 0.65), Color(0.95, 0.45, 0.6)], Color(0.95, 0.95, 0.95), 1],
	"tuvalet": ["box", 0.26, 0.24, 0.13, [Color(0.97, 0.97, 0.97)], Color(0.35, 0.55, 0.9), 1],
	"sut": ["box", 0.07, 0.19, 0.07, [Color(0.97, 0.97, 0.97)], Color(0.2, 0.45, 0.85), 1],
	"konserve": ["can", 0.085, 0.075, 0.042, [Color(0.8, 0.15, 0.1), Color(0.2, 0.55, 0.2), Color(0.95, 0.8, 0.15), Color(0.95, 0.5, 0.1)], null, 2],
	"salca": ["can", 0.13, 0.085, 0.065, [Color(0.82, 0.1, 0.06)], null, 2],
	"kola": ["can", 0.07, 0.12, 0.033, [Color(0.85, 0.08, 0.08), Color(0.78, 0.78, 0.8), Color(0.15, 0.55, 0.2), Color(0.95, 0.55, 0.1), Color(0.1, 0.2, 0.6)], null, 1],
	"su": ["bottle", 0.075, 0.22, 0.035, [Color(0.72, 0.86, 0.96)], Color(0.1, 0.35, 0.8), 1],
	"gazoz": ["bottle", 0.08, 0.2, 0.038, [Color(0.22, 0.08, 0.05), Color(0.12, 0.5, 0.18), Color(0.95, 0.5, 0.1), Color(0.85, 0.93, 0.88)], Color(0.85, 0.1, 0.1), 1],
	"yag": ["bottle", 0.095, 0.26, 0.045, [Color(0.95, 0.8, 0.2), Color(0.55, 0.6, 0.15)], Color(0.15, 0.5, 0.2), 1],
	"sampuan": ["bottle", 0.07, 0.2, 0.03, [Color(0.95, 0.55, 0.7), Color(0.3, 0.5, 0.9), Color(0.96, 0.96, 0.96), Color(0.4, 0.75, 0.45)], Color(0.97, 0.97, 0.97), 1],
	"kavanoz": ["jar", 0.09, 0.1, 0.042, [Color(0.7, 0.08, 0.1), Color(0.85, 0.55, 0.1), Color(0.3, 0.38, 0.12), Color(0.9, 0.85, 0.72)], Color(0.8, 0.65, 0.2), 1],
	"baharat": ["jar", 0.055, 0.075, 0.024, [Color(0.75, 0.12, 0.05), Color(0.45, 0.28, 0.12), Color(0.25, 0.5, 0.2), Color(0.9, 0.7, 0.1), Color(0.1, 0.1, 0.1)], Color(0.95, 0.95, 0.95), 1],
	"cips": ["bag", 0.16, 0.23, 0.07, [Color(0.95, 0.8, 0.1), Color(0.85, 0.12, 0.1), Color(0.2, 0.6, 0.2), Color(0.15, 0.35, 0.8), Color(0.5, 0.2, 0.6)], null, 1],
}

const CAT_GIDA: = ["makarna", "bakliyat", "un", "seker", "cay", "konserve", "salca", "kavanoz", "baharat", "yag", "biskuvi", "gevrek"]
const CAT_TEMIZLIK: = ["deterjan", "tuvalet", "sabun", "sampuan"]
const CAT_ATISTIRMA: = ["cips", "biskuvi", "lokum", "kola", "gevrek"]
const CAT_ICECEK: = ["su", "gazoz", "kola", "sut"]

## Bir ürün; (x,z) tabanın ortası, y raf yüzeyi. along_x: ürün sırası yerel x boyunca dizilir.
static func product(f: Fr, t: String, x: float, y: float, z: float, along_x: bool, rng: RandomNumberGenerator) -> float:
	var d: Array = PROD[t]
	var shape: String = d[0]
	var wd: float = d[1]
	var h: float = d[2]
	var cols: Array = d[4]
	var col: Color = cols[rng.randi() % cols.size()]
	var band = d[5]
	var stack: int = d[6]
	match shape:
		"box", "bag", "jug":
			var dp: float = d[3]
			for s in stack:
				var yy: = y + h * 0.5 + s * h
				var dy: = rng.randf_range(-0.12, 0.12) if shape == "bag" else 0.0
				B(f, _sz(along_x, wd, h, dp), x, yy, z, M(col, 0.55), false, dy)
				if band != null:
					B(f, _sz(along_x, wd + 0.004, h * 0.22, dp + 0.004), x, yy + h * 0.12, z, M(band, 0.5))
			if shape == "jug":
				C(f, 0.018, 0.03, x + (wd * 0.25 if along_x else 0.0), y + h + 0.015, z + (0.0 if along_x else wd * 0.25), M(Color(0.95, 0.95, 0.95), 0.4), 6)
		"can":
			var r: float = d[3]
			for s in stack:
				var yy: = y + h * 0.5 + s * (h + 0.002)
				C(f, r, h, x, yy, z, M(col, 0.35, 0.3), 8)
				C(f, r * 0.96, 0.006, x, yy + h * 0.5 + 0.003, z, M(Color(0.75, 0.76, 0.78), 0.25, 0.8), 8)
		"bottle":
			var r: float = d[3]
			C(f, r, h * 0.72, x, y + h * 0.36, z, M(col, 0.15, 0.1), 8)
			C(f, r, h * 0.16, x, y + h * 0.8, z, M(col, 0.15, 0.1), 8, r * 0.42)
			C(f, r * 0.45, h * 0.12, x, y + h * 0.94, z, M(band if band != null else col, 0.4), 6)
			C(f, r * 1.02, h * 0.18, x, y + h * 0.42, z, M(col.lightened(0.35), 0.5), 8)
		"jar":
			var r: float = d[3]
			C(f, r, h, x, y + h * 0.5, z, M(col, 0.2, 0.05), 8)
			C(f, r * 1.06, 0.018, x, y + h + 0.009, z, M(band if band != null else Color.WHITE, 0.35, 0.6), 8)
	return wd

## Rafın bir katını tek bir kategoriyle doldurur (gerçek bakkalda olduğu gibi ürün ürün yan yana, arada az boşluk).
static func fill_row(f: Fr, t: String, x0: float, x1: float, y: float, zc: float, along_x: bool, rng: RandomNumberGenerator, rows: int = 2, row_dz: float = 0.13, max_h: float = 0.4) -> void:
	var d: Array = PROD[t]
	var wd: float = d[1]
	if float(d[2]) * float(d[6]) > max_h:
		t = "baharat" if max_h < 0.12 else "konserve"
		wd = PROD[t][1]
	var step: = wd + 0.018
	var n: = int((x1 - x0) / step)
	if n <= 0:
		return
	var start: = x0 + ((x1 - x0) - n * step) * 0.5 + step * 0.5
	for r in rows:
		for k in n:
			if rng.randf() < 0.07:
				continue   # satılmış, boş yer
			var a: = start + k * step
			var b: = zc + (r - (rows - 1) * 0.5) * row_dz
			if along_x:
				product(f, t, a, y, b, true, rng)
			else:
				product(f, t, b, y, a, false, rng)

# ------------------------------------------------------------------ mobilyalar
## Duvar rafı. along_x: raf yerel x boyunca uzanır. face: ürünlerin baktığı yön (+1/-1, rafın dik ekseninde).
## Ölçüler: derinlik 0.45, boy h. cats: katlara dağıtılacak kategoriler (her 1 m'de bir kategori değişir).
static func wall_shelf(f: Fr, c0: float, c1: float, perp: float, along_x: bool, face: float, levels: int, h: float, cats: Array, rng: RandomNumberGenerator, frame: Material, board: Material, strip: Color) -> void:
	var L_: = c1 - c0
	var mid: = (c0 + c1) * 0.5
	var dp: = 0.45
	var back: = perp - face * (dp * 0.5 - 0.02)
	_pbox(f, along_x, Vector2(L_, 0.03), h, mid, back, h * 0.5, frame, true)   # arka pano
	var nu: = maxi(2, int(L_ / 1.0) + 1)
	for k in nu:
		var a: = c0 + 0.02 + (L_ - 0.04) * float(k) / float(nu - 1)
		_pbox(f, along_x, Vector2(0.04, dp), h, a, perp, h * 0.5, frame)
	_pbox(f, along_x, Vector2(L_, dp), 0.1, mid, perp, 0.05, frame)   # tekme tahtası
	var gap: = (h - 0.25) / float(levels)
	for lv in levels:
		var y: = 0.12 + lv * gap
		_pbox(f, along_x, Vector2(L_, dp), 0.025, mid, perp, y, board)
		_pbox(f, along_x, Vector2(L_, 0.012), 0.04, mid, perp + face * dp * 0.5, y - 0.005, M(strip, 0.5))   # fiyat şeridi
		var seg: = 0
		var a0: = c0 + 0.06
		while a0 < c1 - 0.15:
			var a1: = minf(a0 + rng.randf_range(0.8, 1.2), c1 - 0.06)
			var t: String = cats[(lv * 3 + seg + rng.randi() % 2) % cats.size()]
			fill_row(f, t, a0, a1, y + 0.013, perp + face * 0.04, along_x, rng, 2, 0.15, gap - 0.06)
			a0 = a1 + 0.03
			seg += 1
	# tepe başlığı
	_pbox(f, along_x, Vector2(L_, 0.05), 0.22, mid, perp + face * 0.2, h + 0.11, M(strip, 0.5))

## Raf ekseninde kutu: a = raf boyunca konum, b = dik eksende konum
static func _pbox(f: Fr, along_x: bool, wd: Vector2, h: float, a: float, b: float, y: float, mat: Material, collide: bool = false) -> void:
	if along_x:
		B(f, Vector3(wd.x, h, wd.y), a, y, b, mat, collide)
	else:
		B(f, Vector3(wd.y, h, wd.x), b, y, a, mat, collide)

## Çift taraflı orta reyon; uçta kampanya yığını.
static func gondola(f: Fr, c0: float, c1: float, perp: float, along_x: bool, levels: int, h: float, cats_a: Array, cats_b: Array, rng: RandomNumberGenerator, frame: Material, board: Material, strip: Color, endcap: bool = true) -> void:
	var L_: = c1 - c0
	var mid: = (c0 + c1) * 0.5
	_pbox(f, along_x, Vector2(L_, 0.08), h, mid, perp, h * 0.5, frame, false)   # orta pano
	_pbox(f, along_x, Vector2(L_, 0.96), 0.1, mid, perp, 0.05, frame, false)   # taban
	_pbox(f, along_x, Vector2(L_, 0.2), 0.18, mid, perp, h + 0.09, M(strip, 0.5))   # başlık
	_collide_box(f, along_x, Vector2(L_, 0.9), h, mid, perp)
	for side in [-1.0, 1.0]:
		var pp: float = perp + side * 0.28
		var cats: Array = cats_a if side < 0 else cats_b
		var gap: = (h - 0.2) / float(levels)
		for lv in levels:
			var y: = 0.12 + lv * gap
			_pbox(f, along_x, Vector2(L_, 0.42), 0.025, mid, pp, y, board)
			_pbox(f, along_x, Vector2(L_, 0.012), 0.04, mid, pp + side * 0.21, y - 0.005, M(strip, 0.5))
			var a0: = c0 + 0.06
			var seg: = 0
			while a0 < c1 - 0.15:
				var a1: = minf(a0 + rng.randf_range(0.7, 1.1), c1 - 0.06)
				fill_row(f, cats[(lv * 2 + seg + rng.randi() % 2) % cats.size()], a0, a1, y + 0.013, pp, along_x, rng, 2, 0.13, gap - 0.06)
				a0 = a1 + 0.03
				seg += 1
	if endcap:
		for e in [c0 - 0.42, c1 + 0.42]:
			var t: String = ["konserve", "salca", "kola", "su"][rng.randi() % 4]
			_pbox(f, along_x, Vector2(0.7, 0.8), 0.12, e, perp, 0.06, board)
			for lv in 3:
				var cnt: = 4 - lv
				for i in cnt:
					for j in cnt:
						var a: float = e + (i - (cnt - 1) * 0.5) * 0.15
						var b: float = perp + (j - (cnt - 1) * 0.5) * 0.15
						var yy: = 0.12 + lv * (float(PROD[t][2]) * float(PROD[t][6]) + 0.01)
						if along_x:
							product(f, t, a, yy, b, true, rng)
						else:
							product(f, t, b, yy, a, false, rng)

static func _collide_box(f: Fr, along_x: bool, wd: Vector2, h: float, a: float, b: float) -> void:
	var sz: = Vector3(wd.x, h, wd.y) if along_x else Vector3(wd.y, h, wd.x)
	var cp: = f.p(a, h * 0.5, b) if along_x else f.p(b, h * 0.5, a)
	var sb: = StaticBody3D.new()
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	sb.add_child(cs)
	sb.position = f.w.fp(cp)
	sb.rotation.y = f.yaw
	f.w.geo_root.add_child(sb)

## Camlı içecek dolabı (n kapı). Duvara sırtını verir; face yönüne bakar.
static func fridge(f: Fr, c0: float, perp: float, along_x: bool, face: float, n: int, rng: RandomNumberGenerator, title: String = "SOĞUK İÇECEK") -> void:
	var dw: = 0.72
	var L_: = n * dw
	var mid: = c0 + L_ * 0.5
	var body: = M(Color(0.88, 0.89, 0.91), 0.3, 0.4)
	_pbox(f, along_x, Vector2(L_, 0.05), 2.05, mid, perp - face * 0.335, 1.025, body)   # sırt
	_pbox(f, along_x, Vector2(L_, 0.72), 0.16, mid, perp, 1.97, body)   # tavan
	_pbox(f, along_x, Vector2(L_, 0.72), 0.18, mid, perp, 0.09, body)   # kaide
	for e in [c0 + 0.025, c0 + L_ - 0.025]:
		_pbox(f, along_x, Vector2(0.05, 0.72), 2.05, e, perp, 1.025, body)
	_collide_box(f, along_x, Vector2(L_, 0.72), 2.05, mid, perp)
	_pbox(f, along_x, Vector2(L_ - 0.1, 0.01), 1.7, mid, perp - face * 0.3, 1.05, Tex.emissive_mat(Color(0.8, 0.93, 1.0), 0.8))
	var cats: = CAT_ICECEK
	for k in n:
		var a0: = c0 + k * dw + 0.05
		var a1: = a0 + dw - 0.1
		for lv in 5:
			var y: = 0.25 + lv * 0.34
			_pbox(f, along_x, Vector2(dw - 0.06, 0.55), 0.015, (a0 + a1) * 0.5, perp, y, M(Color(0.8, 0.82, 0.85), 0.3, 0.6))
			fill_row(f, cats[(k + lv) % cats.size()], a0, a1, y + 0.008, perp + face * 0.05, along_x, rng, 2, 0.14, 0.3)
		# kapı kasası ve kulp
		_pbox(f, along_x, Vector2(0.04, 0.04), 1.85, c0 + k * dw + 0.02, perp + face * 0.37, 1.05, M(Color(0.2, 0.2, 0.22), 0.4, 0.6))
		_pbox(f, along_x, Vector2(0.025, 0.04), 0.45, c0 + (k + 1) * dw - 0.08, perp + face * 0.39, 1.1, M(Color(0.7, 0.7, 0.72), 0.2, 0.9))
	_pbox(f, along_x, Vector2(L_, 0.02), 1.85, mid, perp + face * 0.365, 1.05, _glass())
	_pbox(f, along_x, Vector2(L_, 0.05), 0.28, mid, perp + face * 0.34, 2.18, Tex.emissive_mat(Color(0.15, 0.4, 0.85), 1.0))
	var lp: = f.p(mid, 2.18, perp + face * 0.375) if along_x else f.p(perp + face * 0.375, 2.18, mid)
	var fd: float
	if along_x:
		fd = PI if face < 0.0 else 0.0
	else:
		fd = -PI * 0.5 if face < 0.0 else PI * 0.5
	f.w.label(title, lp, 20, Color(1, 1, 1), f.yaw + fd, 2)

static var _glass_m: StandardMaterial3D
static func _glass() -> Material:
	if _glass_m == null:
		_glass_m = StandardMaterial3D.new()
		_glass_m.albedo_color = Color(0.75, 0.88, 0.95, 0.18)
		_glass_m.roughness = 0.05
		_glass_m.metallic = 0.2
		_glass_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return _glass_m

## Dondurma sandığı (camlı kapak, içinde renkli kutular)
static func freezer(f: Fr, x: float, z: float, along_x: bool, rng: RandomNumberGenerator) -> void:
	var sz: = _sz(along_x, 1.3, 0.85, 0.68)
	B(f, sz, x, 0.425, z, M(Color(0.96, 0.96, 0.97), 0.35), true)
	B(f, _sz(along_x, 1.32, 0.12, 0.7), x, 0.18, z, M(Color(0.15, 0.35, 0.8), 0.5))
	for k in 14:
		var a: = -0.52 + (k % 7) * 0.17
		var b: = -0.14 + (k / 7) * 0.28
		var cx: = x + (a if along_x else b)
		var cz: = z + (b if along_x else a)
		B(f, _sz(along_x, 0.15, 0.06, 0.24), cx, 0.82, cz, M([Color(0.95, 0.85, 0.3), Color(0.55, 0.3, 0.15), Color(0.95, 0.55, 0.65), Color(0.4, 0.75, 0.4), Color(0.97, 0.97, 0.97)][rng.randi() % 5], 0.5), false, rng.randf_range(-0.2, 0.2))
	B(f, _sz(along_x, 1.26, 0.02, 0.64), x, 0.86, z, _glass())

## Şarküteri vitrini: zeytin tepsileri, beyaz peynir, kaşar tekerleri, sucuk ve pastırma; üstünde terazi.
static func deli(f: Fr, c0: float, c1: float, perp: float, along_x: bool, face: float, rng: RandomNumberGenerator) -> void:
	var L_: = c1 - c0
	var mid: = (c0 + c1) * 0.5
	_pbox(f, along_x, Vector2(L_, 0.75), 0.9, mid, perp, 0.45, M(Color(0.92, 0.92, 0.93), 0.35, 0.3), true)
	_pbox(f, along_x, Vector2(L_, 0.78), 0.06, mid, perp, 0.88, M(Color(0.65, 0.66, 0.68), 0.25, 0.8))
	_pbox(f, along_x, Vector2(L_ + 0.02, 0.02), 0.32, mid, perp + face * 0.38, 1.06, _glass())
	_pbox(f, along_x, Vector2(L_, 0.5), 0.02, mid, perp + face * 0.1, 1.23, _glass())
	_pbox(f, along_x, Vector2(L_ - 0.1, 0.012), 0.03, mid, perp + face * 0.36, 1.21, Tex.emissive_mat(Color(1, 0.96, 0.85), 1.4))
	var items: = [["tray", Color(0.08, 0.07, 0.07)], ["tray", Color(0.35, 0.42, 0.12)], ["peynir", Color(0.97, 0.96, 0.92)], ["kasar", Color(0.95, 0.78, 0.3)],
		["sucuk", Color(0.45, 0.1, 0.06)], ["tray", Color(0.55, 0.15, 0.1)], ["peynir", Color(0.93, 0.9, 0.8)], ["pastirma", Color(0.6, 0.18, 0.1)]]
	var n: = int(L_ / 0.42)
	for k in n:
		var a: = c0 + 0.21 + k * (L_ - 0.42) / maxf(n - 1, 1)
		var it: Array = items[(k + rng.randi() % 2) % items.size()]
		var b: = perp + face * 0.05
		match it[0]:
			"tray":
				_pbox(f, along_x, Vector2(0.34, 0.3), 0.04, a, b, 0.93, M(Color(0.95, 0.95, 0.95), 0.4))
				for s in 10:
					var sa: = a + rng.randf_range(-0.13, 0.13)
					var sb: = b + rng.randf_range(-0.11, 0.11)
					S(f, 0.022, sa if along_x else sb, 0.97, sb if along_x else sa, M(it[1], 0.25))
			"peynir":
				for s in 3:
					_pbox(f, along_x, Vector2(0.11, 0.14), 0.08, a - 0.12 + s * 0.12, b, 0.95, M(it[1], 0.7))
			"kasar":
				C(f, 0.14, 0.09, (a if along_x else b), 0.96, (b if along_x else a), M(it[1], 0.6), 10)
				C(f, 0.1, 0.09, (a if along_x else b), 1.05, (b if along_x else a), M(it[1].darkened(0.05), 0.6), 10)
			"sucuk", "pastirma":
				for s in 4:
					_pbox(f, along_x, Vector2(0.32, 0.045), 0.045, a, b - 0.1 + s * 0.065, 0.94, M(it[1], 0.5))
	# terazi
	var ta: = c1 - 0.3
	var tb: = perp - face * 0.27
	_pbox(f, along_x, Vector2(0.3, 0.2), 0.08, ta, tb, 0.95, M(Color(0.85, 0.85, 0.86), 0.3, 0.6))
	C(f, 0.12, 0.015, (ta if along_x else tb), 1.0, (tb if along_x else ta), M(Color(0.8, 0.8, 0.82), 0.2, 0.9), 12)
	_pbox(f, along_x, Vector2(0.14, 0.015), 0.06, ta, tb + face * 0.1, 1.0, Tex.emissive_mat(Color(0.3, 1.0, 0.45), 1.5))

## Tavandaki çubuğa asılı kangal sucuk ve pastırma
static func hanging_sucuk(f: Fr, c0: float, c1: float, perp: float, along_x: bool, y: float, rng: RandomNumberGenerator) -> void:
	_pbox(f, along_x, Vector2(c1 - c0, 0.03), 0.03, (c0 + c1) * 0.5, perp, y, M(Color(0.7, 0.7, 0.72), 0.2, 0.9))
	var a: = c0 + 0.1
	while a < c1 - 0.05:
		var ln: = rng.randf_range(0.35, 0.55)
		C(f, 0.022, ln, (a if along_x else perp), y - ln * 0.5 - 0.03, (perp if along_x else a), M(Color(0.42, 0.09, 0.05).lightened(rng.randf() * 0.1), 0.45), 6)
		a += rng.randf_range(0.09, 0.14)

## Camlı ekmek dolabı
static func bread(f: Fr, x: float, z: float, along_x: bool, rng: RandomNumberGenerator) -> void:
	B(f, _sz(along_x, 1.0, 1.3, 0.5), x, 0.65, z, M(Color(0.55, 0.36, 0.2), 0.55), true)
	for lv in 3:
		var y: = 0.42 + lv * 0.32
		for k in 4:
			var a: = -0.36 + k * 0.24
			B(f, _sz(along_x, 0.2, 0.1, 0.36), x + (a if along_x else 0.0), y, z + (0.0 if along_x else a), M(Color(0.85, 0.6, 0.3).darkened(rng.randf() * 0.15), 0.75), false, rng.randf_range(-0.1, 0.1))
	B(f, _sz(along_x, 1.0, 0.18, 0.52), x, 1.38, z, M(Color(0.8, 0.55, 0.15), 0.5))

## Manav tezgâhı: üç basamak kasa, içlerinde meyve-sebze
static func produce(f: Fr, c0: float, c1: float, perp: float, along_x: bool, face: float, rng: RandomNumberGenerator) -> void:
	var fruit: = [Color(0.85, 0.1, 0.08), Color(0.95, 0.55, 0.08), Color(0.95, 0.85, 0.2), Color(0.35, 0.65, 0.15), Color(0.5, 0.15, 0.35), Color(0.75, 0.55, 0.25), Color(0.2, 0.45, 0.15)]
	var crate: = M(Color(0.65, 0.5, 0.3), 0.85)
	var n: = int((c1 - c0) / 0.55)
	for tier in 3:
		var b: = perp + face * (0.3 - tier * 0.3)
		var yb: = 0.3 + tier * 0.25
		_pbox(f, along_x, Vector2(c1 - c0, 0.3), yb, (c0 + c1) * 0.5, b, yb * 0.5, M(Color(0.35, 0.25, 0.15), 0.8), true)
		for k in n:
			var a: = c0 + 0.275 + k * 0.55
			var col: Color = fruit[(k * 3 + tier) % fruit.size()]
			_pbox(f, along_x, Vector2(0.5, 0.28), 0.12, a, b, yb + 0.06, crate)
			for s in 8:
				var sa: = a + (s % 4 - 1.5) * 0.11
				var sb: = b + (s / 4 - 0.5) * 0.11
				S(f, 0.045, sa if along_x else sb, yb + 0.15 + rng.randf() * 0.02, sb if along_x else sa, M(col, 0.5))

## Açık bakliyat çuvalları (pirinç, bulgur, mercimek, nohut, fasulye), içlerinde kepçe
static func sacks(f: Fr, pts: Array, rng: RandomNumberGenerator) -> void:
	var grain: = [Color(0.96, 0.95, 0.9), Color(0.82, 0.65, 0.3), Color(0.85, 0.38, 0.15), Color(0.9, 0.78, 0.55), Color(0.95, 0.93, 0.85)]
	var burlap: = M(Color(0.62, 0.5, 0.32), 0.95)
	for i in pts.size():
		var pp: Vector2 = pts[i]
		C(f, 0.22, 0.55, pp.x, 0.275, pp.y, burlap, 10, 0.2)
		C(f, 0.24, 0.07, pp.x, 0.56, pp.y, burlap, 10, 0.26)
		C(f, 0.2, 0.02, pp.x, 0.54, pp.y, M(grain[i % grain.size()], 0.9), 10)
		C(f, 0.012, 0.25, pp.x + 0.06, 0.62, pp.y, M(Color(0.75, 0.75, 0.77), 0.2, 0.9), 5)
		B(f, Vector3(0.12, 0.06, 0.02), pp.x, 0.78, pp.y - 0.2, M(Color(0.98, 0.98, 0.95), 0.8))

## Tüp gaz ve damacana su yığını
static func lpg(f: Fr, x: float, z: float, n: int) -> void:
	for k in n:
		var a: = x + (k % 2) * 0.34
		var b: = z + (k / 2) * 0.34
		C(f, 0.15, 0.62, a, 0.31, b, M(Color(0.15, 0.35, 0.65), 0.45, 0.4), 10)
		C(f, 0.1, 0.1, a, 0.67, b, M(Color(0.15, 0.35, 0.65), 0.45, 0.4), 8, 0.06)
		C(f, 0.03, 0.08, a, 0.75, b, M(Color(0.75, 0.6, 0.2), 0.3, 0.8), 6)
		C(f, 0.155, 0.04, a, 0.42, b, M(Color(0.95, 0.95, 0.95), 0.6), 10)

static func damacana(f: Fr, x: float, z: float, n: int) -> void:
	var mat: = M(Color(0.62, 0.8, 0.95), 0.1, 0.1)
	for k in n:
		var a: = x + (k % 2) * 0.3
		var b: = z + ((k / 2) % 2) * 0.3
		var lv: = k / 4
		var y0: = lv * 0.5
		C(f, 0.135, 0.38, a, y0 + 0.19, b, mat, 10)
		C(f, 0.135, 0.07, a, y0 + 0.415, b, mat, 10, 0.05)
		C(f, 0.035, 0.04, a, y0 + 0.47, b, M(Color(0.1, 0.3, 0.8), 0.4), 6)

## Gazete standı
static func newspaper(f: Fr, x: float, z: float, along_x: bool) -> void:
	B(f, _sz(along_x, 0.5, 1.0, 0.32), x, 0.5, z, M(Color(0.25, 0.25, 0.27), 0.5, 0.5), true)
	for k in 6:
		var a: = -0.15 + (k % 2) * 0.3
		var yy: = 0.35 + (k / 2) * 0.25
		B(f, _sz(along_x, 0.22, 0.28, 0.015), x + (a if along_x else 0.0), yy, z + (0.0 if along_x else a), M([Color(0.93, 0.93, 0.9), Color(0.95, 0.9, 0.8), Color(0.9, 0.92, 0.95)][k % 3], 0.9))

## Sigara dolabı (tezgâh arkası duvar)
static func cig_cabinet(f: Fr, c0: float, c1: float, perp: float, along_x: bool, face: float) -> void:
	var L_: = c1 - c0
	var mid: = (c0 + c1) * 0.5
	_pbox(f, along_x, Vector2(L_, 0.3), 1.5, mid, perp, 1.55, M(Color(0.12, 0.12, 0.14), 0.4))
	_pbox(f, along_x, Vector2(L_ - 0.1, 0.01), 1.35, mid, perp + face * 0.15, 1.55, Tex.emissive_mat(Color(0.96, 0.96, 1.0), 0.35))
	var pk: = [Color(0.85, 0.1, 0.1), Color(0.95, 0.95, 0.95), Color(0.1, 0.25, 0.65), Color(0.85, 0.75, 0.2), Color(0.12, 0.45, 0.25), Color(0.05, 0.05, 0.06), Color(0.55, 0.55, 0.6)]
	var n: = int((L_ - 0.1) / 0.2)
	for row in 5:
		for k in n:
			_pbox(f, along_x, Vector2(0.16, 0.05), 0.22, c0 + 0.15 + k * 0.2, perp + face * 0.17, 0.95 + row * 0.27, M(pk[(row * 3 + k) % pk.size()], 0.5))

## Tezgâh üstü takımı: terazi, şeker kavanozları, sakız standı, veresiye defteri ve kalem, poşet tomarı, hesap makinesi
static func counter_kit(f: Fr, a0: float, a1: float, perp: float, along_x: bool, y: float, rng: RandomNumberGenerator, veresiye: bool = true) -> void:
	var a: = a0 + 0.2
	# şeker kavanozları
	for k in 3:
		var aa: = a + k * 0.2
		var px: = aa if along_x else perp
		var pz: = perp if along_x else aa
		C(f, 0.075, 0.2, px, y + 0.1, pz, _glass(), 10)
		for s in 6:
			S(f, 0.02, px + rng.randf_range(-0.04, 0.04), y + 0.03 + s * 0.022, pz + rng.randf_range(-0.04, 0.04), M([Color(0.9, 0.2, 0.2), Color(0.95, 0.8, 0.1), Color(0.2, 0.6, 0.9), Color(0.3, 0.75, 0.3)][(s + k) % 4], 0.3))
		C(f, 0.08, 0.025, px, y + 0.21, pz, M(Color(0.85, 0.15, 0.15), 0.4), 10)
	a += 0.75
	# sakız-çikolata standı
	_pbox(f, along_x, Vector2(0.4, 0.22), 0.18, a, perp, y + 0.09, M(Color(0.9, 0.9, 0.92), 0.3))
	for k in 6:
		_pbox(f, along_x, Vector2(0.05, 0.07), 0.08, a - 0.14 + k * 0.056, perp, y + 0.22, M([Color(0.85, 0.15, 0.1), Color(0.15, 0.4, 0.8), Color(0.95, 0.8, 0.15), Color(0.4, 0.2, 0.1)][k % 4], 0.4))
	a += 0.45
	if veresiye and a < a1 - 0.2:
		# veresiye defteri ve kalem
		_pbox(f, along_x, Vector2(0.24, 0.32), 0.03, a, perp, y + 0.015, M(Color(0.15, 0.2, 0.45), 0.7))
		_pbox(f, along_x, Vector2(0.22, 0.3), 0.012, a, perp, y + 0.035, M(Color(0.96, 0.95, 0.9), 0.9))
		_pbox(f, along_x, Vector2(0.14, 0.01), 0.01, a + 0.03, perp + 0.05, y + 0.045, M(Color(0.1, 0.2, 0.7), 0.4))
		a += 0.35
	if a < a1 - 0.15:
		# hesap makinesi
		_pbox(f, along_x, Vector2(0.1, 0.16), 0.02, a, perp, y + 0.01, M(Color(0.15, 0.15, 0.16), 0.5))
		_pbox(f, along_x, Vector2(0.07, 0.03), 0.005, a, perp - 0.04, y + 0.022, Tex.emissive_mat(Color(0.6, 0.85, 0.5), 0.8))

## Tavandan asılı kova, leğen ve süpürgeler
static func hanging_goods(f: Fr, c0: float, c1: float, perp: float, along_x: bool, y: float, rng: RandomNumberGenerator) -> void:
	_pbox(f, along_x, Vector2(c1 - c0, 0.03), 0.03, (c0 + c1) * 0.5, perp, y, M(Color(0.6, 0.6, 0.62), 0.3, 0.8))
	var a: = c0 + 0.2
	var k: = 0
	while a < c1 - 0.1:
		var px: = a if along_x else perp
		var pz: = perp if along_x else a
		var col: Color = [Color(0.85, 0.15, 0.1), Color(0.15, 0.45, 0.85), Color(0.95, 0.75, 0.1), Color(0.2, 0.65, 0.3), Color(0.9, 0.45, 0.65)][k % 5]
		match k % 3:
			0:   # kova
				C(f, 0.005, 0.12, px, y - 0.06, pz, M(Color(0.5, 0.5, 0.5), 0.4, 0.8), 4)
				C(f, 0.14, 0.26, px, y - 0.25, pz, M(col, 0.5), 10, 0.17)
			1:   # süpürge
				C(f, 0.014, 1.0, px, y - 0.52, pz, M(Color(0.55, 0.4, 0.25), 0.7), 5)
				B(f, Vector3(0.28, 0.14, 0.06) if along_x else Vector3(0.06, 0.14, 0.28), px, y - 1.08, pz, M(col, 0.8))
			2:   # leğen
				C(f, 0.005, 0.1, px, y - 0.05, pz, M(Color(0.5, 0.5, 0.5), 0.4, 0.8), 4)
				C(f, 0.2, 0.12, px, y - 0.16, pz, M(col, 0.5), 12, 0.24)
		a += rng.randf_range(0.32, 0.45)
		k += 1

## Tavanda floresan bantlar
static func ceiling_lights(f: Fr, pts: Array, y: float, along_x: bool) -> void:
	for pp in pts:
		var v: Vector2 = pp
		B(f, _sz(along_x, 1.25, 0.05, 0.16), v.x, y, v.y, M(Color(0.9, 0.9, 0.9), 0.4))
		B(f, _sz(along_x, 1.15, 0.02, 0.1), v.x, y - 0.035, v.y, Tex.emissive_mat(Color(1.0, 0.98, 0.92), 2.2))

## Duvar takvimi ve saat
static func wall_bits(f: Fr, x: float, y: float, z: float, face_dy: float) -> void:
	var side: = absf(sin(face_dy)) > 0.5
	B(f, Vector3(0.012, 0.5, 0.36) if side else Vector3(0.36, 0.5, 0.012), x, y, z, M(Color(0.97, 0.97, 0.95), 0.8))
	B(f, Vector3(0.016, 0.12, 0.38) if side else Vector3(0.38, 0.12, 0.016), x, y + 0.2, z, M(Color(0.75, 0.12, 0.1), 0.6))
	L(f, "KASIM", x, y + 0.2, z, 14, Color(1, 1, 1), face_dy, 1)
	L(f, "9", x, y - 0.04, z, 40, Color(0.12, 0.12, 0.12), face_dy, 0)

# ================================================================== DÜKKÂNLAR
## Çarşı'daki Bakkal Hasan (WorldBuilder.shop "bakkal"): eski usul ama dolu dolu mahalle bakkalı.
## İç ölçü x 8.3..17.7, z zf..zb-0.3; kapı önde ortada (3 m). Tezgâh ve Hasan'ın yeri değişmez.
static func bakkal_hasan(w, x0: float, x1: float, zf: float, zb: float) -> void:
	var cx: = (x0 + x1) * 0.5
	var cz: = (zf + zb) * 0.5
	var f: = Fr.new(w, Vector3(cx, 0.055, cz), 0.0)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 7311
	var hw: = (x1 - x0) * 0.5 - 0.3
	var front: = zf - cz
	var back: = zb - 0.3 - cz
	var wood: = M(Color(0.45, 0.3, 0.17), 0.6)
	var board: = M(Color(0.55, 0.38, 0.22), 0.6)
	var strip: = Color(0.95, 0.85, 0.3)
	# sol duvar: boydan boya gıda rafı
	wall_shelf(f, front + 1.35, back - 0.8, -hw + 0.25, false, 1.0, 5, 2.3, CAT_GIDA, rng, wood, board, strip)
	# orta reyon (atıştırmalık / temizlik)
	gondola(f, front + 2.8, front + 6.4, -hw + 2.35, false, 4, 1.55, CAT_ATISTIRMA, ["konserve", "salca", "yag", "kavanoz", "baharat"], rng, wood, board, strip)
	# arka sol: şarküteri ve asılı sucuk
	deli(f, -hw + 0.85, -0.45, back - 0.55, true, -1.0, rng)
	hanging_sucuk(f, -hw + 0.9, -0.6, back - 0.15, true, 2.55, rng)
	L(f, "ŞARKÜTERİ", (-hw + 0.85 - 0.45) * 0.5, 2.85, back - 0.02, 30, Color(0.6, 0.12, 0.08), PI, 2)
	# tezgâh: eski tezgâhın yerine ahşap kaplamalı, mermer üstlü
	B(f, Vector3(3.0, 1.0, 0.8), 1.5, 0.5, back - 1.3, wood, true)
	B(f, Vector3(3.1, 0.05, 0.9), 1.5, 1.02, back - 1.3, M(Color(0.88, 0.87, 0.84), 0.2))
	for k in 5:
		B(f, Vector3(0.5, 0.75, 0.02), 0.3 + k * 0.6, 0.5, back - 1.71, board)
	B(f, Vector3(0.4, 0.3, 0.32), 2.4, 1.2, back - 1.3, M(Color(0.15, 0.15, 0.16), 0.4))
	B(f, Vector3(0.3, 0.06, 0.02), 2.4, 1.3, back - 1.47, Tex.emissive_mat(Color(0.3, 1.0, 0.5), 1.2))
	counter_kit(f, 0.05, 2.1, back - 1.35, true, 1.045, rng)
	cig_cabinet(f, 0.4, 3.4, back - 0.15, true, -1.0)
	L(f, "BAKKAL HASAN · 1987'DEN BERİ", 1.9, 2.75, back - 0.02, 26, Color(0.15, 0.4, 0.2), PI, 2)
	# sağ duvar önde: içecek dolapları, köşede damacana
	fridge(f, front + 1.0, hw - 0.36, false, -1.0, 3, rng)
	damacana(f, hw - 0.45, front + 0.45, 6)
	# sağ duvar arkada: açık çuvallar ve temizlik rafı
	sacks(f, [Vector2(hw - 0.3, front + 3.55), Vector2(hw - 0.3, front + 4.05), Vector2(hw - 0.3, front + 4.55)], rng)
	L(f, "AÇIK BAKLİYAT", hw - 0.02, 1.55, front + 4.05, 22, Color(0.45, 0.25, 0.1), -PI * 0.5, 2)
	wall_shelf(f, front + 5.0, back - 1.9, hw - 0.25, false, -1.0, 5, 2.2, CAT_TEMIZLIK, rng, wood, board, Color(0.4, 0.75, 0.95))
	# önde: manav tezgâhı (solda, vitrin önü), dondurma sandığı (sağda), ekmek dolabı reyon başında
	produce(f, -hw + 0.45, -1.75, front + 0.75, true, 1.0, rng)
	freezer(f, 2.5, front + 0.75, true, rng)
	bread(f, -hw + 2.35, front + 1.7, true, rng)
	L(f, "TAZE EKMEK", -hw + 2.35, 1.38, front + 1.43, 18, Color(0.15, 0.1, 0.05), PI, 0)
	newspaper(f, -0.25, back - 1.1, false)
	lpg(f, -hw + 0.2, back - 0.35, 2)
	# tavandan kova-süpürge, floresanlar
	hanging_goods(f, 0.6, 3.2, front + 3.2, true, 3.75, rng)
	ceiling_lights(f, [Vector2(-1.5, front + 2.5), Vector2(1.5, front + 2.5), Vector2(-1.5, front + 6.5), Vector2(1.5, front + 6.5)], 3.93, true)
	# tabelalar ve duvar
	L(f, "BUGÜN PEŞİN · YARIN VERESİYE", 1.9, 3.15, back - 0.02, 22, Color(0.75, 0.12, 0.1), PI, 2)
	wall_bits(f, -hw + 0.02, 2.75, front + 0.6, PI * 0.5)
	B(f, Vector3(1.2, 0.02, 0.8), 0.0, 0.01, front + 0.6, M(Color(0.25, 0.2, 0.18), 0.95))   # paspas
	S(f, 0.05, 0.0, 2.95, front + 0.35, M(Color(0.1, 0.3, 0.85), 0.2))   # nazar boncuğu
	S(f, 0.03, 0.0, 2.95, front + 0.31, M(Color(0.95, 0.95, 0.95), 0.2))

## Yokuşbaşı'ndaki Yokuş Bakkaliyesi (5×5, kapı batıda): dar, eski, tıklım tıklım; kaçak çay köşesi, veresiye panosu.
static func yokus_bakkal(w, c: Vector3) -> void:
	var f: = Fr.new(w, c + Vector3(2.5, 0.055, 0), PI * 0.5)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 4402
	var wood: = M(Color(0.38, 0.26, 0.15), 0.75)
	var board: = M(Color(0.48, 0.34, 0.2), 0.75)
	var strip: = Color(0.85, 0.85, 0.82)
	# arka duvar (doğu): tavana kadar gıda rafı
	wall_shelf(f, -2.2, 2.2, 2.1, true, -1.0, 6, 2.6, CAT_GIDA, rng, wood, board, strip)
	# sol duvar (kuzey): temizlik ve konserve
	wall_shelf(f, -1.6, 1.45, -2.08, false, 1.0, 5, 2.2, CAT_TEMIZLIK + ["konserve", "salca"], rng, wood, board, strip)
	# tezgâh (eski yerinde) ve takımı
	B(f, Vector3(2.2, 1.0, 1.0), 1.1, 0.5, -0.5, wood, true)
	B(f, Vector3(2.3, 0.04, 1.08), 1.1, 1.02, -0.5, M(Color(0.6, 0.6, 0.58), 0.3))
	counter_kit(f, 0.1, 1.9, -0.55, true, 1.04, rng)
	B(f, Vector3(0.36, 0.26, 0.3), 1.85, 1.17, -0.4, M(Color(0.2, 0.2, 0.21), 0.5))
	B(f, Vector3(0.24, 0.05, 0.02), 1.85, 1.24, -0.56, Tex.emissive_mat(Color(1.0, 0.6, 0.2), 1.0))
	# tezgâh üstü cips askısı ve sigara dolabı (tezgâhın yanında, yerde)
	for k in 6:
		product(f, "cips", 0.25 + k * 0.28, 1.6, -0.95, true, rng)
	B(f, Vector3(1.8, 0.02, 0.02), 1.0, 1.85, -0.95, M(Color(0.6, 0.6, 0.62), 0.3, 0.8))
	cig_cabinet(f, 0.2, 1.7, 2.22, false, -1.0)
	# kapı yanı: tek içecek dolabı
	fridge(f, -2.3, 1.95, false, -1.0, 1, rng, "İÇECEK")
	# kaçak çay köşesi
	for k in 4:
		B(f, Vector3(0.36, 0.3, 0.26), -1.55 + (k % 2) * 0.38, 0.15 + (k / 2) * 0.31, 1.62, M(Color(0.82, 0.75, 0.55), 0.9))
	B(f, Vector3(0.62, 0.2, 0.01), -1.36, 0.8, 1.47, M(Color(0.95, 0.92, 0.82), 0.9))
	L(f, "RİZE'DEN GELDİ (!)", -1.36, 0.8, 1.462, 6, Color(0.65, 0.08, 0.05), PI, 0)
	sacks(f, [Vector2(-0.6, 1.62)], rng)
	# tavan: kovalar, tek floresan; duvarda veresiye panosu
	hanging_goods(f, -1.4, 0.6, 0.6, true, 3.3, rng)
	ceiling_lights(f, [Vector2(0.0, 0.0)], 3.36, true)
	B(f, Vector3(0.03, 0.6, 0.9), 2.355, 1.9, -0.4, M(Color(0.12, 0.2, 0.15), 0.9))
	L(f, "VERESİYE\nNecmi abi: ∞\nKör Bedri: 0", 2.335, 1.9, -0.4, 14, Color(0.95, 0.95, 0.9), -PI * 0.5, 0)
	wall_bits(f, 2.33, 2.6, -1.6, -PI * 0.5)
	# kapı önü (dışarıda, kapının iki yanında): manav kasaları, tüp ve damacana — kapı boş kalır
	produce(f, 1.3, 2.45, -3.08, true, -1.0, rng)
	lpg(f, -2.2, -2.95, 2)
	damacana(f, -2.2, -3.4, 2)

## Bağımsız sokak dükkânı tipi bakkal (ShopInteriors odası, ör. TEPE BAKKALI): temiz, aydınlık mini market.
static func street_bakkal(w, o: Vector3, fy: float, i: int) -> void:
	var f: = Fr.new(w, o, PI, fy)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 5100 + i
	var hw: = ShopInteriors.HW
	var hd: = ShopInteriors.HD
	var frame: = M(Color(0.92, 0.93, 0.94), 0.35, 0.3)
	var board: = M(Color(0.85, 0.86, 0.88), 0.3, 0.5)
	var strip: = Color(0.2, 0.55, 0.3)
	# arka duvar: kasiyerin arkası sigara dolabı, solu lokum-şekerleme rafı
	cig_cabinet(f, -1.6, 1.6, hd - 0.15, true, -1.0)
	wall_shelf(f, -hw + 0.6, -1.9, hd - 0.25, true, -1.0, 5, 2.2, ["lokum", "biskuvi", "cay", "kavanoz", "baharat"], rng, frame, board, strip)
	# sol duvar: gıda
	wall_shelf(f, -hd + 0.8, hd - 1.0, -hw + 0.25, false, 1.0, 5, 2.2, CAT_GIDA, rng, frame, board, strip)
	# sağ duvar: 4 kapılı içecek dolabı, arkada temizlik rafı
	fridge(f, -hd + 0.4, hw - 0.36, false, -1.0, 4, rng)
	wall_shelf(f, -0.65, 1.4, hw - 0.25, false, -1.0, 5, 2.2, CAT_TEMIZLIK, rng, frame, board, Color(0.35, 0.6, 0.9))
	# iki orta reyon
	gondola(f, -2.4, 0.6, -1.95, false, 4, 1.45, CAT_ATISTIRMA, ["makarna", "bakliyat", "un", "seker"], rng, frame, board, strip)
	gondola(f, -2.4, 0.6, 1.3, false, 4, 1.45, ["konserve", "salca", "yag", "kavanoz"], ["su", "kola", "gazoz", "sut"], rng, frame, board, strip)
	# önde: dondurma sandığı ve manav
	freezer(f, -3.1, -hd + 0.55, true, rng)
	produce(f, 1.9, 3.6, -hd + 0.55, true, 1.0, rng)
	# tezgâh yanı: ekmek dolabı; tezgâh üstü takım
	bread(f, -2.95, 2.1, true, rng)
	counter_kit(f, -0.95, 1.9, 2.05, true, 1.045, rng, false)
	B(f, Vector3(0.16, 0.1, 0.09), 1.6, 1.1, 2.0, M(Color(0.12, 0.12, 0.13), 0.4))   # kart makinesi
	ceiling_lights(f, [Vector2(-2.6, -1.0), Vector2(0.0, -1.0), Vector2(2.6, -1.0)], ShopInteriors.H - 0.06, true)
	L(f, "TAZE · UCUZ · GÜLER YÜZ", -hw + 0.02, 2.75, 0.0, 20, Color(0.15, 0.45, 0.25), PI * 0.5, 1)

## Güneydeki Bulvar Market: zincir market düzeni — boydan boya reyonlar, arkada süt-içecek dolapları,
## girişte kasa ve sepetler, tavandan asılı reyon tabelaları.
static func bulvar_market(w, x0: float, x1: float, zf: float, depth: float, facing: float) -> void:
	var cx: = (x0 + x1) * 0.5
	var zc: = zf - facing * depth * 0.5
	var yaw: = PI if facing > 0.0 else 0.0
	var f: = Fr.new(w, Vector3(cx, 0.055, zc), yaw)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 8800
	var hw: = (x1 - x0) * 0.5 - 0.3
	var hd: = depth * 0.5 - 0.3
	var frame: = M(Color(0.93, 0.94, 0.95), 0.35, 0.3)
	var board: = M(Color(0.82, 0.84, 0.86), 0.3, 0.5)
	var strip: = Color(0.12, 0.3, 0.6)
	# kasa: girişte, dünyadaki eski yerinde (x1 - 2.2, Z(1.8))
	var kl: = f.local(Vector3(x1 - 2.2, 0, zf - facing * 1.8))
	B(f, Vector3(2.2, 0.95, 0.8), kl.x, 0.475, kl.z, M(Color(0.95, 0.95, 0.95), 0.4), true)
	B(f, Vector3(1.4, 0.03, 0.5), kl.x - signf(kl.x) * 0.3, 0.96, kl.z, M(Color(0.08, 0.08, 0.09), 0.7))   # bant
	B(f, Vector3(0.4, 0.3, 0.3), kl.x + signf(kl.x) * 0.6, 1.1, kl.z, M(Color(0.15, 0.15, 0.15), 0.4))
	B(f, Vector3(0.32, 0.22, 0.02), kl.x + signf(kl.x) * 0.6, 1.4, kl.z + 0.1, Tex.emissive_mat(Color(0.4, 0.75, 1.0), 1.0))
	# kasa yanı reyonu (sakız, pil, çikolata)
	for k in 4:
		B(f, Vector3(0.5, 0.02, 0.25), kl.x - signf(kl.x) * 1.35, 0.4 + k * 0.32, kl.z, board)
		for s in 4:
			B(f, Vector3(0.09, 0.12, 0.05), kl.x - signf(kl.x) * 1.35 - 0.18 + s * 0.12, 0.47 + k * 0.32, kl.z, M([Color(0.85, 0.12, 0.1), Color(0.45, 0.25, 0.1), Color(0.95, 0.75, 0.1), Color(0.15, 0.35, 0.8)][(k + s) % 4], 0.5))
	L(f, "KASA", kl.x, 2.6, kl.z, 30, Color(1, 1, 1), 0.0, 4)
	L(f, "KASA", kl.x, 2.6, kl.z, 30, Color(1, 1, 1), PI, 4)
	B(f, Vector3(0.7, 0.3, 0.06), kl.x, 2.6, kl.z, M(strip, 0.5))
	# giriş: sepet yığını
	var bx: = signf(kl.x) * 1.7
	for k in 6:
		B(f, Vector3(0.45, 0.06, 0.32), bx, 0.03 + k * 0.07, -hd + 0.4, M(Color(0.85, 0.12, 0.1), 0.5))
	# sol (kasa olmayan) duvar boyunca gıda rafı, karşı duvarda temizlik
	var side_far: = -signf(kl.x)
	wall_shelf(f, -hd + 1.9, hd - 1.2, side_far * (hw - 0.25), false, -side_far, 5, 2.2, CAT_GIDA, rng, frame, board, strip)
	wall_shelf(f, -hd + 3.4, hd - 1.2, -side_far * (hw - 0.25), false, side_far, 5, 2.2, CAT_TEMIZLIK + ["tuvalet"], rng, frame, board, Color(0.3, 0.65, 0.9))
	# arka duvar: süt, su, gazoz dolapları
	var nd: = int((hw * 2.0 - 1.6) / 0.72)
	fridge(f, -nd * 0.36, hd - 0.36, true, -1.0, nd, rng, "SÜT · İÇECEK")
	# reyonlar (girişteki boşluk insanlar için açık kalır)
	var inner: = hw - 0.25 - 0.45 - 1.25
	var ng: = clampi(int((inner * 2.0) / 2.3), 1, 3)
	var cats_list: = [[CAT_ATISTIRMA, ["makarna", "bakliyat", "un", "seker"]], [["konserve", "salca", "yag", "kavanoz", "baharat"], ["cay", "gevrek", "biskuvi", "lokum"]], [["su", "kola", "gazoz"], ["deterjan", "sampuan", "sabun"]]]
	for g in ng:
		var gx: = -inner + (g + 0.5) * (inner * 2.0 / ng)
		gondola(f, -hd + 3.9, hd - 2.0, gx, false, 4, 1.6, cats_list[g % 3][0], cats_list[g % 3][1], rng, frame, board, strip)
	# tavandan asılı reyon tabelaları
	var names: = ["GIDA", "ATIŞTIRMALIK", "İÇECEK", "TEMİZLİK"]
	for g in ng:
		var gx: = -inner + (g + 0.5) * (inner * 2.0 / ng)
		B(f, Vector3(0.04, 0.35, 1.2), gx, 3.0, 0.0, M(strip, 0.5))
		L(f, names[g % names.size()], gx + 0.03, 3.0, 0.0, 22, Color(1, 1, 1), PI * 0.5, 2)
		L(f, names[g % names.size()], gx - 0.03, 3.0, 0.0, 22, Color(1, 1, 1), -PI * 0.5, 2)
	# önde: manav ve dondurma
	produce(f, side_far * (hw - 2.4) - 0.9, side_far * (hw - 2.4) + 0.9, -hd + 0.6, true, 1.0, rng)
	freezer(f, side_far * (hw - 0.6), -hd + 1.0, false, rng)
	var lights: Array = []
	for g in 3:
		lights.append(Vector2(-hw * 0.5 + g * hw * 0.5, -hd * 0.4))
		lights.append(Vector2(-hw * 0.5 + g * hw * 0.5, hd * 0.4))
	ceiling_lights(f, lights, 3.93, false)
