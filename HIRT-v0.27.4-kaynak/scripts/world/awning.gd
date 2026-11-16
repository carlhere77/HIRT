extends RefCounted
class_name Awning
## v0.43.0: eğimli, çizgili kumaş tente — duvardan öne ve aşağı iner, önünde dalgalı sarkan saçak, iki yanında
## üçgen yan kapaklar, altta katlanır kollar. Eskiden yatay kutu şeritlerdi (havada duran tahta gibi görünüyordu).
## Köşe renkli tek ağ (vertex color) olarak WorldBuilder.prop ile toplu çizilir; iki yüzlü.

static var _cache: Dictionary = {}

static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, rm: Vector2) -> void:
	var n: = (b - a).cross(d - a).normalized()
	for side in [1.0, -1.0]:
		var verts: Array = [a, b, c, a, c, d] if side > 0.0 else [a, c, b, a, d, c]
		for v in verts:
			st.set_color(col if side > 0.0 else col.darkened(0.25))
			st.set_uv2(rm)
			st.set_normal(n * side)
			st.add_vertex(v)

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color, rm: Vector2) -> void:
	var n: = (b - a).cross(c - a).normalized()
	for side in [1.0, -1.0]:
		var verts: Array = [a, b, c] if side > 0.0 else [a, c, b]
		for v in verts:
			st.set_color(col if side > 0.0 else col.darkened(0.25))
			st.set_uv2(rm)
			st.set_normal(n * side)
			st.add_vertex(v)

## Yerel uzay: duvar z = 0, tente +z yönüne çıkar, genişlik x boyunca ortalanmış.
static func mesh(width: float, depth: float, drop: float, c1: Color, c2: Color, stripe_w: float = 0.45, valance: float = 0.24) -> ArrayMesh:
	var key: = "%.2f|%.2f|%.2f|%s|%s|%.2f|%.2f" % [width, depth, drop, c1.to_html(), c2.to_html(), stripe_w, valance]
	if _cache.has(key):
		return _cache[key]
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rm: = Vector2(0.85, 0.0)
	var n: = maxi(2, int(round(width / stripe_w)))
	var sw: = width / n
	var x0: = -width * 0.5
	var sag: = 0.03   # kumaş hafif sarkar: orta çizgi biraz aşağıda
	for i in n:
		var xa: = x0 + i * sw
		var xb: = xa + sw
		var col: Color = c1 if i % 2 == 0 else c2
		# iki parçalı eğim (sarkma için ortada bir kırık)
		var p0a: = Vector3(xa, 0, 0)
		var p0b: = Vector3(xb, 0, 0)
		var p1a: = Vector3(xa, -drop * 0.5 - sag, depth * 0.5)
		var p1b: = Vector3(xb, -drop * 0.5 - sag, depth * 0.5)
		var p2a: = Vector3(xa, -drop, depth)
		var p2b: = Vector3(xb, -drop, depth)
		_quad(st, p0a, p1a, p1b, p0b, col, rm)
		_quad(st, p1a, p2a, p2b, p1b, col, rm)
		# saçak: dikey şerit + dalgalı alt kenar (her şeritte bir yarım dalga)
		var v0a: = p2a
		var v0b: = p2b
		var v1a: = p2a + Vector3(0, -valance, 0)
		var v1b: = p2b + Vector3(0, -valance, 0)
		var vm: = Vector3((xa + xb) * 0.5, -drop - valance - 0.07, depth)
		_quad(st, v0a, v1a, v1b, v0b, col, rm)
		_tri(st, v1a, vm, v1b, col, rm)
	# yan kapaklar
	for xe in [x0, -x0]:
		var a: = Vector3(xe, 0, 0)
		var b: = Vector3(xe, -drop, depth)
		var c: = Vector3(xe, -drop - valance, depth)
		_tri(st, a, b, Vector3(xe, -drop * 0.98, 0.02), c1, rm)
		_quad(st, Vector3(xe, -drop, depth), c, Vector3(xe, -drop - valance, depth - 0.01), Vector3(xe, -drop, depth - 0.01), c1, rm)
	# katlanır kollar (metal): duvardan saçak köşesine iki ince çubuk + ortada dirsek
	var mc: = Color(0.55, 0.56, 0.58)
	var mrm: = Vector2(0.35, 0.8)
	for xe in [x0 + 0.06, -x0 - 0.06]:
		var w0: = Vector3(xe, -drop - 0.55, 0.0)
		var el: = Vector3(xe, -drop * 0.75 - 0.25, depth * 0.55)
		var tip: = Vector3(xe, -drop - 0.02, depth - 0.03)
		for seg in [[w0, el], [el, tip]]:
			var a: Vector3 = seg[0]
			var b: Vector3 = seg[1]
			var t: = 0.018
			_quad(st, a + Vector3(-t, 0, 0), b + Vector3(-t, 0, 0), b + Vector3(t, 0, 0), a + Vector3(t, 0, 0), mc, mrm)
			_quad(st, a + Vector3(0, -t, 0), b + Vector3(0, -t, 0), b + Vector3(0, t, 0), a + Vector3(0, t, 0), mc, mrm)
	# duvardaki kasnak kutusu
	var bx: = Vector3(width * 0.5 + 0.03, 0.09, 0.14)
	for f in [[Vector3(-bx.x, 0.1, bx.z), Vector3(-bx.x, 0.0, bx.z), Vector3(bx.x, 0.0, bx.z), Vector3(bx.x, 0.1, bx.z)],
			[Vector3(-bx.x, 0.1, 0), Vector3(-bx.x, 0.1, bx.z), Vector3(bx.x, 0.1, bx.z), Vector3(bx.x, 0.1, 0)]]:
		_quad(st, f[0], f[1], f[2], f[3], c1.darkened(0.3), Vector2(0.5, 0.2))
	st.index()
	var m: = st.commit()
	m.surface_set_material(0, Kit.vc_material())
	_cache[key] = m
	return m

## Dünyaya koy: x0..x1 genişlik, z: duvar düzlemi, facing: tentenin çıktığı yön (+1 / −1), top_y: duvardaki üst kenar
static func build(w, x0: float, x1: float, z: float, facing: float, top_y: float, depth: float, drop: float, c1: Color, c2: Color, stripe_w: float = 0.45) -> void:
	var wd: = absf(x1 - x0)
	if wd < 0.4:
		return
	var m: = mesh(wd, depth, drop, c1, c2, stripe_w)
	var yaw: = 0.0 if facing > 0.0 else PI
	w.prop(m, Transform3D(Basis(Vector3.UP, yaw), Vector3((x0 + x1) * 0.5, top_y, z)))
