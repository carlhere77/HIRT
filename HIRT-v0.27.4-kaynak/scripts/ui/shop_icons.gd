class_name ShopIcons
extends RefCounted
## v0.58.0: Tuncay Modifiye menülerinde her ürünün küçük resmi (kodla çizilir, önbelleğe alınır).
## Renk örnekleri, kaplama desenleri (gerçek doku), jant çizimleri, parça ve kategori simgeleri.

const N: = 72
static var _cache: Dictionary = {}

static func _img(bg: Color = Color(0.1, 0.11, 0.13)) -> Image:
	var im: = Image.create(N, N, false, Image.FORMAT_RGBA8)
	im.fill(Color(0, 0, 0, 0))
	_rrect(im, Rect2(1, 1, N - 2, N - 2), 12.0, bg)
	return im

static func _tex(key: String, im: Image) -> ImageTexture:
	var t: = ImageTexture.create_from_image(im)
	_cache[key] = t
	return t

static func _rrect(im: Image, r: Rect2, rad: float, c: Color) -> void:
	for y in range(int(r.position.y), int(r.end.y)):
		for x in range(int(r.position.x), int(r.end.x)):
			var dx: = maxf(maxf(r.position.x + rad - x, x - (r.end.x - rad)), 0.0)
			var dy: = maxf(maxf(r.position.y + rad - y, y - (r.end.y - rad)), 0.0)
			if dx * dx + dy * dy <= rad * rad:
				_blend(im, x, y, c)

static func _blend(im: Image, x: int, y: int, c: Color) -> void:
	if x < 0 or y < 0 or x >= N or y >= N:
		return
	if c.a >= 0.999:
		im.set_pixel(x, y, c)
	else:
		im.set_pixel(x, y, im.get_pixel(x, y).blend(c))

static func _circle(im: Image, cx: float, cy: float, r: float, c: Color, r_in: float = -1.0) -> void:
	for y in range(int(cy - r - 1), int(cy + r + 2)):
		for x in range(int(cx - r - 1), int(cx + r + 2)):
			var d: = Vector2(x + 0.5 - cx, y + 0.5 - cy).length()
			if d <= r and d >= r_in:
				_blend(im, x, y, c)

static func _rect(im: Image, x0: float, y0: float, w: float, h: float, c: Color) -> void:
	for y in range(int(y0), int(y0 + h)):
		for x in range(int(x0), int(x0 + w)):
			_blend(im, x, y, c)

static func _line(im: Image, a: Vector2, b: Vector2, w: float, c: Color) -> void:
	var n: = int(maxf(2.0, a.distance_to(b) * 1.5))
	for i in n + 1:
		var p: = a.lerp(b, float(i) / n)
		_circle(im, p.x, p.y, w * 0.5, c)

static func _poly(im: Image, pts: PackedVector2Array, c: Color) -> void:
	var r: = Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	for y in range(int(r.position.y), int(r.end.y) + 1):
		for x in range(int(r.position.x), int(r.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pts):
				_blend(im, x, y, c)

## Renk örneği (boya, jant/kaliper rengi, yazı, LED...)
static func swatch(hex: String, metallic: bool = false) -> ImageTexture:
	var key: = "sw_" + hex + str(metallic)
	if _cache.has(key):
		return _cache[key]
	var im: = _img()
	var c: = Color.html(hex) if hex != "" and hex != "carbon" else Color(0.12, 0.12, 0.13)
	_circle(im, N * 0.5, N * 0.5, N * 0.36, Color(1, 1, 1, 0.85))
	_circle(im, N * 0.5, N * 0.5, N * 0.33, c)
	if hex == "carbon":
		for y in range(12, N - 12, 6):
			for x in range(12, N - 12, 6):
				if Vector2(x - N * 0.5, y - N * 0.5).length() < N * 0.31 and (x / 6 + y / 6) % 2 == 0:
					_rect(im, x, y, 6, 6, Color(0.24, 0.24, 0.26))
	if metallic or hex == "carbon":
		_circle(im, N * 0.42, N * 0.4, N * 0.1, Color(1, 1, 1, 0.35))
	return _tex(key, im)

## Kaplama deseni: gerçek desen dokusu, aracın boyası + ikinci renk
static func wrap(kind: String, c1: Color, c2hex: String = "") -> ImageTexture:
	var key: = "wr_%s_%s_%s" % [kind, c1.to_html(false), c2hex]
	if _cache.has(key):
		return _cache[key]
	var c2: = Color.html(c2hex) if c2hex != "" else Color(0.95, 0.75, 0.1)
	var src: Image = CarWraps.texture(kind, c1, c2).get_image()
	src = src.duplicate()
	if src.has_mipmaps():
		src.clear_mipmaps()
	src.resize(N - 8, N - 8, Image.INTERPOLATE_BILINEAR)
	var im: = _img()
	for y in N - 8:
		for x in N - 8:
			var dx: = maxf(maxf(10.0 - x, x - (N - 18.0)), 0.0)
			var dy: = maxf(maxf(10.0 - y, y - (N - 18.0)), 0.0)
			if dx * dx + dy * dy <= 100.0:
				im.set_pixel(x + 4, y + 4, src.get_pixel(x, y))
	return _tex(key, im)

## Jant çizimi: lastik, jant dudağı, kollar (stile göre), göbek, kaliper
static func rim(style: String, hex: String = "", caliper: String = "") -> ImageTexture:
	var key: = "rim_%s_%s_%s" % [style, hex, caliper]
	if _cache.has(key):
		return _cache[key]
	var im: = _img()
	var c: = N * 0.5
	var rc: Color = Color.html(hex) if hex != "" else {"silver": Color(0.82, 0.83, 0.86), "dark": Color(0.16, 0.16, 0.18), "steel": Color(0.55, 0.56, 0.58),
		"sport5": Color(0.8, 0.81, 0.84), "mesh": Color(0.78, 0.79, 0.82), "deep": Color(0.85, 0.86, 0.88)}.get(style, Color(0.8, 0.8, 0.82))
	_circle(im, c, c, 31.0, Color(0.05, 0.05, 0.05))
	_circle(im, c, c, 30.0, Color(0.13, 0.13, 0.14), 27.0)
	_circle(im, c, c, 24.0, Color(0.04, 0.04, 0.05))
	if caliper != "":
		_poly(im, PackedVector2Array([Vector2(c + 6, c - 20), Vector2(c + 19, c - 10), Vector2(c + 16, c - 4), Vector2(c + 5, c - 13)]), Color.html(caliper))
	match style:
		"steel":
			_circle(im, c, c, 24.0, rc)
			for k in 8:
				var a: = TAU * k / 8.0
				_circle(im, c + cos(a) * 15.0, c + sin(a) * 15.0, 3.2, Color(0.08, 0.08, 0.09))
			_circle(im, c, c, 9.0, rc.lightened(0.25))
		"deep":
			_circle(im, c, c, 24.0, rc, 19.0)
			for k in 5:
				var a: = TAU * k / 5.0 - PI * 0.5
				_line(im, Vector2(c, c), Vector2(c + cos(a) * 19.0, c + sin(a) * 19.0), 5.0, rc.darkened(0.15))
		"mesh":
			_circle(im, c, c, 24.0, rc, 21.5)
			for k in 20:
				var a: = TAU * k / 20.0
				_line(im, Vector2(c + cos(a) * 6.0, c + sin(a) * 6.0), Vector2(c + cos(a + 0.6) * 22.0, c + sin(a + 0.6) * 22.0), 1.4, rc)
				_line(im, Vector2(c + cos(a) * 6.0, c + sin(a) * 6.0), Vector2(c + cos(a - 0.6) * 22.0, c + sin(a - 0.6) * 22.0), 1.4, rc)
		_:
			var n: int = {"silver": 10, "dark": 6, "sport5": 5}.get(style, 6)
			var w: float = {"silver": 2.4, "dark": 4.0, "sport5": 6.0}.get(style, 4.0)
			_circle(im, c, c, 24.0, rc, 21.0)
			for k in n:
				var a: = TAU * k / n - PI * 0.5
				_line(im, Vector2(c, c), Vector2(c + cos(a) * 22.0, c + sin(a) * 22.0), w, rc)
	_circle(im, c, c, 6.0, rc.lightened(0.2))
	_circle(im, c, c, 2.5, Color(0.1, 0.1, 0.1))
	return _tex(key, im)

## Yan görünüş araba silueti; vurgulanan parça sarı
static func car_part(part: String) -> ImageTexture:
	var key: = "cp_" + part
	if _cache.has(key):
		return _cache[key]
	var im: = _img()
	var body: = Color(0.62, 0.64, 0.68)
	var hi: = Color(1.0, 0.78, 0.15)
	_poly(im, PackedVector2Array([Vector2(6, 46), Vector2(8, 36), Vector2(22, 32), Vector2(30, 22), Vector2(48, 22), Vector2(56, 32), Vector2(66, 35), Vector2(66, 46)]), body)
	_poly(im, PackedVector2Array([Vector2(31, 24), Vector2(39, 24), Vector2(39, 32), Vector2(25, 32)]), Color(0.3, 0.42, 0.52))
	_poly(im, PackedVector2Array([Vector2(41, 24), Vector2(47, 24), Vector2(53, 32), Vector2(41, 32)]), Color(0.3, 0.42, 0.52))
	for wx in [18.0, 54.0]:
		_circle(im, wx, 47.0, 8.0, Color(0.06, 0.06, 0.06))
		_circle(im, wx, 47.0, 4.0, Color(0.75, 0.76, 0.78))
	match part:
		"lip": _rect(im, 2, 46, 14, 4, hi)
		"skirt": _rect(im, 26, 48, 22, 4, hi)
		"diffuser":
			_rect(im, 58, 44, 12, 5, hi)
			for k in 3: _rect(im, 60 + k * 3, 49, 1.5, 3, hi)
		"scoop": _poly(im, PackedVector2Array([Vector2(12, 33), Vector2(22, 31), Vector2(22, 29), Vector2(14, 30)]), hi)
		"vent":
			for k in 3: _rect(im, 11 + k * 4, 33, 2.5, 2, hi)
		"kuyruk": _poly(im, PackedVector2Array([Vector2(58, 33), Vector2(67, 33), Vector2(68, 29)]), hi)
		"gt":
			_rect(im, 60, 24, 10, 3, hi)
			_rect(im, 63, 27, 2, 7, hi)
		"yuksek":
			_rect(im, 56, 14, 14, 3, hi)
			_rect(im, 60, 17, 2, 16, hi)
			_rect(im, 66, 17, 2, 16, hi)
	return _tex(key, im)

## Kova koltuk (renkli)
static func seat(hex: String) -> ImageTexture:
	var key: = "seat_" + hex
	if _cache.has(key):
		return _cache[key]
	var im: = _img()
	var c: = Color.html(hex)
	_poly(im, PackedVector2Array([Vector2(24, 10), Vector2(44, 10), Vector2(46, 44), Vector2(22, 44)]), c)
	_rect(im, 18, 44, 34, 9, c.darkened(0.15))
	_rect(im, 30, 14, 8, 10, Color(0.05, 0.05, 0.05))
	_rect(im, 26, 26, 3, 18, c.lightened(0.2))
	_rect(im, 39, 26, 3, 18, c.lightened(0.2))
	_rect(im, 32, 53, 4, 10, Color(0.3, 0.3, 0.32))
	return _tex(key, im)

## Performans ve iç tasarım simgeleri
static func glyph(kind: String) -> ImageTexture:
	var key: = "gl_" + kind
	if _cache.has(key):
		return _cache[key]
	var im: = _img()
	var w: = Color(0.92, 0.92, 0.94)
	var y: = Color(1.0, 0.78, 0.15)
	var c: = N * 0.5
	match kind:
		"motor":
			_rect(im, 16, 24, 38, 24, w)
			_rect(im, 24, 16, 22, 8, w)
			_rect(im, 54, 30, 6, 12, w)
			_rect(im, 10, 30, 6, 12, w)
			for k in 3: _rect(im, 22 + k * 10, 30, 6, 12, Color(0.2, 0.2, 0.22))
		"turbo":
			_circle(im, c, c, 22.0, w, 15.0)
			for k in 8:
				var a: = TAU * k / 8.0
				_line(im, Vector2(c, c), Vector2(c + cos(a) * 14.0, c + sin(a) * 14.0), 3.0, y)
			_circle(im, c, c, 4.0, w)
		"egzoz":
			_rect(im, 8, 30, 36, 8, w)
			_circle(im, 50, 34, 10.0, w)
			_circle(im, 50, 34, 6.0, Color(0.05, 0.05, 0.05))
			_circle(im, 62, 26, 3.0, Color(0.6, 0.6, 0.62, 0.7))
		"sanziman":
			for k in 3:
				_line(im, Vector2(20 + k * 16, 18), Vector2(20 + k * 16, 54), 4.0, w)
			_line(im, Vector2(20, 36), Vector2(52, 36), 4.0, w)
			_circle(im, 36, 36, 7.0, y)
		"fren":
			_circle(im, c, c, 24.0, Color(0.55, 0.56, 0.58))
			_circle(im, c, c, 8.0, Color(0.1, 0.1, 0.1))
			for k in 10:
				var a: = TAU * k / 10.0
				_circle(im, c + cos(a) * 16.0, c + sin(a) * 16.0, 1.8, Color(0.15, 0.15, 0.16))
			_poly(im, PackedVector2Array([Vector2(c + 8, c - 26), Vector2(c + 26, c - 10), Vector2(c + 20, c - 2), Vector2(c + 4, c - 18)]), Color(0.8, 0.1, 0.1))
		"suspansiyon":
			for k in 7:
				_line(im, Vector2(24, 16 + k * 6), Vector2(48, 19 + k * 6), 3.0, y)
			_rect(im, 33, 8, 6, 56, w)
		"lastik":
			_circle(im, c, c, 26.0, Color(0.06, 0.06, 0.06))
			for k in 16:
				var a: = TAU * k / 16.0
				_line(im, Vector2(c + cos(a) * 20.0, c + sin(a) * 20.0), Vector2(c + cos(a) * 26.0, c + sin(a) * 26.0), 2.0, Color(0.2, 0.2, 0.2))
			_circle(im, c, c, 14.0, Color(0.7, 0.71, 0.74))
		"direksiyon":
			_circle(im, c, c, 24.0, w, 19.0)
			_line(im, Vector2(c - 20, c), Vector2(c + 20, c), 5.0, w)
			_line(im, Vector2(c, c), Vector2(c, c + 20), 5.0, w)
			_circle(im, c, c, 7.0, y)
		"led":
			_rect(im, 10, 44, 52, 6, Color(0.25, 0.8, 1.0))
			_rect(im, 6, 38, 60, 18, Color(0.25, 0.8, 1.0, 0.25))
		"kafes":
			_line(im, Vector2(14, 56), Vector2(22, 16), 4.0, w)
			_line(im, Vector2(58, 56), Vector2(50, 16), 4.0, w)
			_line(im, Vector2(22, 16), Vector2(50, 16), 4.0, w)
			_line(im, Vector2(18, 36), Vector2(54, 36), 3.0, w)
		"nazar":
			_circle(im, c, c, 20.0, Color(0.1, 0.3, 0.85))
			_circle(im, c, c, 13.0, Color(1, 1, 1))
			_circle(im, c, c, 8.0, Color(0.4, 0.75, 1.0))
			_circle(im, c, c, 4.0, Color(0.05, 0.05, 0.1))
		"tespih":
			for k in 14:
				var a: = TAU * k / 14.0
				_circle(im, c + cos(a) * 18.0, c - 4 + sin(a) * 14.0, 4.0, Color(0.85, 0.5, 0.1))
			_line(im, Vector2(c, c + 10), Vector2(c, c + 26), 2.0, Color(0.85, 0.5, 0.1))
		"cam":
			_poly(im, PackedVector2Array([Vector2(c, 10), Vector2(c + 18, 34), Vector2(c + 8, 34), Vector2(c + 20, 54), Vector2(c - 20, 54), Vector2(c - 8, 34), Vector2(c - 18, 34)]), Color(0.15, 0.6, 0.25))
		"yazi":
			_rect(im, 10, 26, 52, 20, Color(0.95, 0.95, 0.95))
			for k in 4: _rect(im, 14 + k * 12, 32, 8, 8, Color(0.1, 0.1, 0.12))
		"plaka":
			_rect(im, 8, 26, 56, 20, Color(0.95, 0.95, 0.95))
			_rect(im, 8, 26, 8, 20, Color(0.1, 0.25, 0.75))
			for k in 4: _rect(im, 22 + k * 10, 32, 6, 8, Color(0.1, 0.1, 0.12))
		"film":
			_poly(im, PackedVector2Array([Vector2(14, 50), Vector2(24, 18), Vector2(48, 18), Vector2(58, 50)]), Color(0.08, 0.1, 0.12))
			_line(im, Vector2(28, 24), Vector2(22, 44), 2.0, Color(1, 1, 1, 0.35))
		"neon":
			_rect(im, 8, 30, 56, 14, Color(0.4, 0.42, 0.46))
			_rect(im, 4, 46, 64, 8, Color(1.0, 0.2, 0.8, 0.55))
			_rect(im, 8, 46, 56, 3, Color(1.0, 0.3, 0.85))
		"krom":
			_circle(im, c, c, 22.0, Color(0.85, 0.86, 0.9))
			_circle(im, c - 7, c - 7, 7.0, Color(1, 1, 1, 0.8))
		"sok":
			_line(im, Vector2(18, 18), Vector2(54, 54), 6.0, Color(0.9, 0.25, 0.2))
			_line(im, Vector2(54, 18), Vector2(18, 54), 6.0, Color(0.9, 0.25, 0.2))
		"boya":
			_rect(im, 16, 28, 28, 30, w)
			_rect(im, 22, 20, 16, 8, w)
			_line(im, Vector2(44, 36), Vector2(60, 24), 4.0, y)
			_circle(im, 60, 22, 4.0, Color(0.85, 0.15, 0.1))
		"kaplama":
			for k in 4:
				_rect(im, 10 + k * 13, 12, 12, 48, [Color(0.9, 0.2, 0.2), Color(0.95, 0.8, 0.1), Color(0.15, 0.5, 0.9), Color(0.2, 0.75, 0.3)][k])
		_:
			_circle(im, c, c, 16.0, w)
	return _tex(key, im)
