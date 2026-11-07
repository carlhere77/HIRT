class_name Kit
extends RefCounted








const PAL: = {
	"steel": [Color(0.62, 0.64, 0.67), 0.32, 0.85], "chrome": [Color(0.86, 0.87, 0.89), 0.1, 1.0], "alu": [Color(0.74, 0.76, 0.78), 0.35, 0.8], 
	"dark_steel": [Color(0.18, 0.18, 0.2), 0.45, 0.75], "iron": [Color(0.26, 0.26, 0.27), 0.7, 0.6], "black": [Color(0.04, 0.04, 0.045), 0.6, 0.1], 
	"rubber": [Color(0.05, 0.05, 0.055), 0.92, 0.0], "tire": [Color(0.045, 0.045, 0.05), 0.88, 0.0], "plastic_black": [Color(0.07, 0.07, 0.08), 0.55, 0.0], 
	"red": [Color(0.72, 0.08, 0.06), 0.4, 0.15], "red_dark": [Color(0.45, 0.05, 0.04), 0.45, 0.1], "yellow": [Color(0.95, 0.72, 0.08), 0.45, 0.1], 
	"blue": [Color(0.12, 0.3, 0.68), 0.4, 0.15], "green": [Color(0.13, 0.42, 0.2), 0.45, 0.1], "orange": [Color(0.95, 0.45, 0.06), 0.45, 0.1], 
	"white": [Color(0.92, 0.92, 0.9), 0.5, 0.0], "cream": [Color(0.9, 0.86, 0.76), 0.7, 0.0], "grey": [Color(0.5, 0.51, 0.53), 0.6, 0.1], 
	"wood": [Color(0.5, 0.35, 0.2), 0.75, 0.0], "wood_dark": [Color(0.3, 0.19, 0.1), 0.7, 0.0], "wood_light": [Color(0.72, 0.56, 0.36), 0.7, 0.0], 
	"brass": [Color(0.82, 0.64, 0.28), 0.3, 0.9], "copper": [Color(0.75, 0.42, 0.25), 0.35, 0.9], "oil": [Color(0.08, 0.05, 0.02), 0.1, 0.0], 
	"concrete": [Color(0.7, 0.7, 0.68), 0.9, 0.0], "terracotta": [Color(0.72, 0.36, 0.2), 0.85, 0.0], "soil": [Color(0.24, 0.16, 0.1), 1.0, 0.0], 
	"leaf": [Color(0.2, 0.42, 0.15), 0.7, 0.0], "leaf_dark": [Color(0.12, 0.3, 0.1), 0.75, 0.0], "fabric_blue": [Color(0.15, 0.22, 0.4), 0.95, 0.0], 
	"cardboard": [Color(0.66, 0.5, 0.3), 0.95, 0.0], "paper": [Color(0.94, 0.93, 0.88), 0.9, 0.0], "lamp": [Color(1.0, 0.97, 0.9), 0.2, 0.0], 
}

var _v: = PackedVector3Array()
var _n: = PackedVector3Array()
var _c: = PackedColorArray()
var _u2: = PackedVector2Array()
var _i: = PackedInt32Array()
var _extra: Dictionary = {}
var _xf: = Transform3D.IDENTITY
var _stack: Array = []

static var _cache: Dictionary = {}
static var _vc_mat: ShaderMaterial
static var _emit_mat: ShaderMaterial
static var _glass_mat: StandardMaterial3D


static func cached(id: String, build: Callable) -> ArrayMesh:
	if _cache.has(id):
		return _cache[id]
	var k: = Kit.new()
	build.call(k)
	var m: = k.mesh()
	_cache[id] = m
	return m

static func vc_material() -> ShaderMaterial:
	if _vc_mat == null:
		_vc_mat = ShaderMaterial.new()
		_vc_mat.shader = load("res://shaders/vertex_pbr.gdshader")
	return _vc_mat

static func emit_material() -> ShaderMaterial:
	if _emit_mat == null:
		_emit_mat = ShaderMaterial.new()
		_emit_mat.shader = load("res://shaders/vertex_emit.gdshader")
	return _emit_mat

static func glass_material() -> StandardMaterial3D:
	if _glass_mat == null:
		_glass_mat = StandardMaterial3D.new()
		_glass_mat.vertex_color_use_as_albedo = true
		_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		_glass_mat.roughness = 0.05
		_glass_mat.metallic = 0.3
		_glass_mat.metallic_specular = 0.9
	return _glass_mat


func push(xf: Transform3D) -> void :
	_stack.append(_xf)
	_xf = _xf * xf

func pop() -> void :
	_xf = _stack.pop_back()

static func T(pos: Vector3, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> Transform3D:
	return Transform3D(Basis.from_euler(rot).scaled(scl), pos)



func _resolve(mat) -> Array:
	if mat is Color:
		return [mat, 0.6, 0.0]
	if mat is Array:
		return mat
	return PAL.get(mat, [Color(1, 0, 1), 0.5, 0.0])


func _target(surf: String) -> Dictionary:
	if surf == "":
		return {}
	if not _extra.has(surf):
		_extra[surf] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "u": PackedVector2Array(), "u2": PackedVector2Array(), "i": PackedInt32Array()}
	return _extra[surf]


var per_tri: = false
func _emit(verts: PackedVector3Array, norms: PackedVector3Array, tris: PackedInt32Array, mat, surf: String = "", uvs: PackedVector2Array = PackedVector2Array()) -> void :
	var r: = _resolve(mat)
	var col: Color = r[0]
	var rm: = Vector2(r[1], r[2])
	var nb: = _xf.basis.inverse().transposed()
	var tv: PackedVector3Array
	var tn: PackedVector3Array
	var tc: PackedColorArray
	var tu2: PackedVector2Array
	var ti: PackedInt32Array
	var tu: PackedVector2Array
	var e: Dictionary = _target(surf)
	if e.is_empty():
		tv = _v;tn = _n;tc = _c;tu2 = _u2;ti = _i
	else:
		tv = e["v"];tn = e["n"];tc = e["c"];tu2 = e["u2"];ti = e["i"];tu = e["u"]
	var base: = tv.size()
	var cnt: = verts.size()
	tv.resize(base + cnt);tn.resize(base + cnt);tc.resize(base + cnt);tu2.resize(base + cnt)
	if not e.is_empty():
		tu.resize(base + cnt)
	for k in cnt:
		tv[base + k] = _xf * verts[k]
		tn[base + k] = (nb * norms[k]).normalized()
		tc[base + k] = col
		tu2[base + k] = rm
		if not e.is_empty():
			tu[base + k] = uvs[k] if k < uvs.size() else Vector2.ZERO
	var ib: = ti.size()
	ti.resize(ib + tris.size())


	var flip_all: = false
	if not per_tri:
		var vote: = 0.0
		for k in range(0, tris.size(), 3):
			var a0: = tris[k] + base
			var cr0: = (tv[tris[k + 1] + base] - tv[a0]).cross(tv[tris[k + 2] + base] - tv[a0])
			vote += cr0.dot(tn[a0] + tn[tris[k + 1] + base] + tn[tris[k + 2] + base])
		flip_all = vote > 0.0
	for k in range(0, tris.size(), 3):
		var a: = tris[k] + base
		var b: = tris[k + 1] + base
		var c: = tris[k + 2] + base
		var flip: = flip_all
		if per_tri:
			var cr: = (tv[b] - tv[a]).cross(tv[c] - tv[a])
			flip = cr.dot(tn[a] + tn[b] + tn[c]) > 0.0
		if flip:
			ti[ib + k] = a;ti[ib + k + 1] = c;ti[ib + k + 2] = b
		else:
			ti[ib + k] = a;ti[ib + k + 1] = b;ti[ib + k + 2] = c
	if e.is_empty():
		_v = tv;_n = tn;_c = tc;_u2 = tu2;_i = ti
	else:
		e["v"] = tv;e["n"] = tn;e["c"] = tc;e["u2"] = tu2;e["i"] = ti;e["u"] = tu

func _surf_of(mat) -> String:
	if mat is String:
		if mat == "glass":
			return "glass"
		if (mat as String).begins_with("emit"):
			return "emit"
	return ""

func _mat_of(mat):
	if mat is String and (mat as String).begins_with("emit:"):

		var parts: = (mat as String).split(":")
		return [Color.html(parts[1]), float(parts[2]) if parts.size() > 2 else 1.5, 0.0]
	if mat is String and mat == "glass":
		return Color(0.08, 0.1, 0.12, 0.55)
	return mat



func box(size: Vector3, pos: Vector3, mat, rot: Vector3 = Vector3.ZERO) -> void :
	push(T(pos, rot))
	var h: = size * 0.5
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var t: = PackedInt32Array()
	var faces: = [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.LEFT, Vector3.UP, Vector3.FORWARD], [Vector3.UP, Vector3.BACK, Vector3.RIGHT], 
		[Vector3.DOWN, Vector3.FORWARD, Vector3.RIGHT], [Vector3.BACK, Vector3.UP, Vector3.LEFT], [Vector3.FORWARD, Vector3.UP, Vector3.RIGHT]]
	for f in faces:
		var nn: Vector3 = f[0]
		var a: Vector3 = f[1]
		var b: Vector3 = f[2]
		var c: = nn * h
		var ea: = a * h
		var eb: = b * h
		var s: = v.size()
		v.append_array([c - ea - eb, c + ea - eb, c + ea + eb, c - ea + eb])
		n.append_array([nn, nn, nn, nn])
		t.append_array([s, s + 1, s + 2, s, s + 2, s + 3])
	per_tri = true
	_emit(v, n, t, _mat_of(mat), _surf_of(mat))
	per_tri = false
	pop()


func rbox(size: Vector3, pos: Vector3, mat, roundness: float = 0.15, rot: Vector3 = Vector3.ZERO, seg: int = 10) -> void :
	push(T(pos, rot))
	var e: = clampf(roundness, 0.025, 1.0)
	var h: = size * 0.5
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var t: = PackedInt32Array()
	var nu: = seg * 2
	var nv: = seg
	for j in nv + 1:
		var phi: = - PI * 0.5 + PI * j / nv
		for i in nu + 1:
			var th: = - PI + TAU * i / nu
			var cp: = _z(cos(phi)); var sp: = _z(sin(phi)); var ct: = _z(cos(th)); var st: = _z(sin(th))
			var x: = signf(cp) * pow(absf(cp), e) * signf(ct) * pow(absf(ct), e)
			var y: = signf(sp) * pow(absf(sp), e)
			var z: = signf(cp) * pow(absf(cp), e) * signf(st) * pow(absf(st), e)
			v.append(Vector3(x * h.x, y * h.y, z * h.z))

			var nx: = signf(cp) * pow(absf(cp), 2.0 - e) * signf(ct) * pow(absf(ct), 2.0 - e) / maxf(h.x, 0.001)
			var ny: = signf(sp) * pow(absf(sp), 2.0 - e) / maxf(h.y, 0.001)
			var nz: = signf(cp) * pow(absf(cp), 2.0 - e) * signf(st) * pow(absf(st), 2.0 - e) / maxf(h.z, 0.001)
			var nn: = Vector3(nx, ny, nz)
			n.append(nn.normalized() if nn.length() > 0.0001 else Vector3(0, signf(sp), 0))
	for j in nv:
		for i in nu:
			var a: = j * (nu + 1) + i
			var b: = a + 1
			var c: = a + nu + 1
			var d: = c + 1
			t.append_array([a, c, b, b, c, d])
	_emit(v, n, t, _mat_of(mat), _surf_of(mat))
	pop()


static func _z(v: float) -> float:
	return 0.0 if absf(v) < 1e-06 else v


func cyl(r: float, h: float, pos: Vector3, mat, seg: int = 16, rot: Vector3 = Vector3.ZERO, r2: float = -1.0, caps: bool = true) -> void :
	var rt: = r if r2 < 0.0 else r2
	var prof: Array = []
	if caps:
		prof.append(Vector2(0.0, - h * 0.5))
	prof.append(Vector2(r, - h * 0.5))
	prof.append(Vector2(rt, h * 0.5))
	if caps:
		prof.append(Vector2(0.0, h * 0.5))
	lathe(prof, pos, mat, seg, rot, true)



func lathe(profile: Array, pos: Vector3, mat, seg: int = 18, rot: Vector3 = Vector3.ZERO, hard: bool = false, arc: float = TAU) -> void :
	push(T(pos, rot))
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var t: = PackedInt32Array()
	var full: = absf(arc - TAU) < 0.001
	var cols: = seg if full else seg + 1
	var edges: Array = []
	for k in profile.size() - 1:
		edges.append([profile[k], profile[k + 1]])

	var area: = 0.0
	var poly: Array = profile.duplicate()
	poly.append(Vector2(0.0, (profile[profile.size() - 1] as Vector2).y))
	poly.append(Vector2(0.0, (profile[0] as Vector2).y))
	for k in poly.size():
		var a2: Vector2 = poly[k]
		var b2: Vector2 = poly[(k + 1) % poly.size()]
		area += a2.x * b2.y - b2.x * a2.y
	var osign: = 1.0 if area > 0.0 else -1.0
	var out_n: = func(d: Vector2) -> Vector2:
		return Vector2(d.y, - d.x).normalized() * osign
	if hard:
		for ed in edges:
			var p0: Vector2 = ed[0]
			var p1: Vector2 = ed[1]
			if p0.distance_to(p1) < 1e-05:
				continue
			var en: Vector2 = out_n.call(p1 - p0)
			var s: = v.size()
			for i in cols:
				var a: = arc * i / seg
				var ca: = cos(a); var sa: = sin(a)
				v.append(Vector3(p0.x * ca, p0.y, p0.x * sa))
				v.append(Vector3(p1.x * ca, p1.y, p1.x * sa))
				var nn: = Vector3(en.x * ca, en.y, en.x * sa)
				n.append(nn);n.append(nn)
			for i in seg:
				var i2: = (i + 1) % cols if full else i + 1
				var a0: = s + i * 2; var a1: = a0 + 1
				var b0: = s + i2 * 2; var b1: = b0 + 1
				t.append_array([a0, b0, a1, a1, b0, b1])
	else:

		var pn: Array = []
		for k in profile.size():
			var acc: = Vector2.ZERO
			for ed_i in [k - 1, k]:
				if ed_i >= 0 and ed_i < edges.size():
					var d2: Vector2 = (edges[ed_i][1] as Vector2) - (edges[ed_i][0] as Vector2)
					if d2.length() > 1e-05:
						acc += out_n.call(d2)
			pn.append(acc.normalized() if acc.length() > 0.0001 else Vector2(1, 0))
		var rows: = profile.size()
		for i in cols:
			var a: = arc * i / seg
			var ca: = cos(a); var sa: = sin(a)
			for k in rows:
				var p: Vector2 = profile[k]
				var q: Vector2 = pn[k]
				v.append(Vector3(p.x * ca, p.y, p.x * sa))
				n.append(Vector3(q.x * ca, q.y, q.x * sa))
		for i in seg:
			var i2: = (i + 1) % cols if full else i + 1
			for k in rows - 1:
				var a0: = i * rows + k
				var b0: = i2 * rows + k
				t.append_array([a0, b0, a0 + 1, a0 + 1, b0, b0 + 1])
	_emit(v, n, t, _mat_of(mat), _surf_of(mat))
	pop()

func sphere(r: float, pos: Vector3, mat, seg: int = 12, scl: Vector3 = Vector3.ONE, rot: Vector3 = Vector3.ZERO) -> void :
	push(T(pos, rot, scl))
	var prof: Array = []
	for k in seg + 1:
		var a: = - PI * 0.5 + PI * k / seg
		prof.append(Vector2(cos(a) * r, sin(a) * r))
	lathe(prof, Vector3.ZERO, mat, seg * 2, Vector3.ZERO, false)
	pop()


func torus(R: float, r: float, pos: Vector3, mat, seg: int = 20, tseg: int = 8, rot: Vector3 = Vector3.ZERO, arc: float = TAU) -> void :
	var prof: Array = []
	for k in tseg + 1:
		var a: = TAU * k / tseg
		prof.append(Vector2(R + cos(a) * r, sin(a) * r))
	push(T(pos, rot))

	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var t: = PackedInt32Array()
	var full: = absf(arc - TAU) < 0.001
	var cols: = seg if full else seg + 1
	for i in cols:
		var a: = arc * i / seg
		var ca: = cos(a); var sa: = sin(a)
		for k in tseg + 1:
			var b: = TAU * k / tseg
			var rr: = R + cos(b) * r
			v.append(Vector3(rr * ca, sin(b) * r, rr * sa))
			n.append(Vector3(cos(b) * ca, sin(b), cos(b) * sa))
	var rows: = tseg + 1
	for i in seg:
		var i2: = (i + 1) % cols if full else i + 1
		for k in tseg:
			var a0: = i * rows + k
			var b0: = i2 * rows + k
			t.append_array([a0, b0, a0 + 1, a0 + 1, b0, b0 + 1])
	_emit(v, n, t, _mat_of(mat), _surf_of(mat))
	pop()


func tube(pts: Array, radius, mat, seg: int = 8, cap: bool = true) -> void :
	if pts.size() < 2:
		return
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var t: = PackedInt32Array()
	var prev_side: = Vector3.ZERO
	for k in pts.size():
		var p: Vector3 = pts[k]
		var dir: Vector3
		if k == 0:
			dir = (pts[1] as Vector3) - p
		elif k == pts.size() - 1:
			dir = p - (pts[k - 1] as Vector3)
		else:
			dir = (pts[k + 1] as Vector3) - (pts[k - 1] as Vector3)
		dir = dir.normalized()
		var side: = prev_side
		if side == Vector3.ZERO or absf(side.dot(dir)) > 0.95:
			side = dir.cross(Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT).normalized()
		else:
			side = (side - dir * side.dot(dir)).normalized()
		prev_side = side
		var up: = side.cross(dir).normalized()
		var rr: float = radius[k] if radius is Array else float(radius)
		for i in seg:
			var a: = TAU * i / seg
			var off: = side * cos(a) + up * sin(a)
			v.append(p + off * rr)
			n.append(off)
	for k in pts.size() - 1:
		for i in seg:
			var i2: = (i + 1) % seg
			var a0: = k * seg + i
			var b0: = k * seg + i2
			t.append_array([a0, b0, a0 + seg, a0 + seg, b0, b0 + seg])
	_emit(v, n, t, _mat_of(mat), _surf_of(mat))
	if cap:
		for end in [0, pts.size() - 1]:
			var p2: Vector3 = pts[end]
			var r2: float = radius[end] if radius is Array else float(radius)
			if r2 < 0.004:
				continue
			var d2: Vector3 = ((pts[1] as Vector3) - (pts[0] as Vector3)) if end == 0 else ((pts[end] as Vector3) - (pts[end - 1] as Vector3))
			d2 = d2.normalized() * (-1.0 if end == 0 else 1.0)
			var cv: = PackedVector3Array([p2])
			var cn: = PackedVector3Array([d2])
			var ct: = PackedInt32Array()
			for i in seg:
				cv.append(v[end * seg + i])
				cn.append(d2)
			for i in seg:
				ct.append_array([0, 1 + i, 1 + (i + 1) % seg])
			_emit_raw(cv, cn, ct, mat)

func _emit_raw(v: PackedVector3Array, n: PackedVector3Array, t: PackedInt32Array, mat) -> void :

	var keep: = _xf
	_xf = Transform3D.IDENTITY
	var inv: = keep.affine_inverse()
	var lv: = PackedVector3Array()
	for p in v:
		lv.append(inv * p)
	var ln: = PackedVector3Array()
	var nb: = keep.basis.transposed()
	for q in n:
		ln.append((nb * q).normalized())
	_xf = keep
	per_tri = true
	_emit(lv, ln, t, _mat_of(mat), _surf_of(mat))
	per_tri = false


func extrude(poly: PackedVector2Array, depth: float, pos: Vector3, mat, rot: Vector3 = Vector3.ZERO) -> void :
	var idx: = Geometry2D.triangulate_polygon(poly)
	if idx.is_empty():
		return
	push(T(pos, rot))
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var t: = PackedInt32Array()
	var hz: = depth * 0.5
	for sgn in [-1.0, 1.0]:
		var s: = v.size()
		for p in poly:
			v.append(Vector3(p.x, p.y, sgn * hz))
			n.append(Vector3(0, 0, sgn))
		for k in idx:
			t.append(s + k)
	var m: = poly.size()
	for k in m:
		var p0: = poly[k]
		var p1: = poly[(k + 1) % m]
		var d: = (p1 - p0).normalized()
		var en: = Vector3(d.y, - d.x, 0)
		if Geometry2D.is_polygon_clockwise(poly):
			en = - en
		var s2: = v.size()
		v.append_array([Vector3(p0.x, p0.y, - hz), Vector3(p1.x, p1.y, - hz), Vector3(p1.x, p1.y, hz), Vector3(p0.x, p0.y, hz)])
		n.append_array([en, en, en, en])
		t.append_array([s2, s2 + 1, s2 + 2, s2, s2 + 2, s2 + 3])
	per_tri = true
	_emit(v, n, t, _mat_of(mat), _surf_of(mat))
	per_tri = false
	pop()



func card(w: float, h: float, pos: Vector3, rot: Vector3, surf: String, col: Color = Color.WHITE, uv_rect: Rect2 = Rect2(0, 0, 1, 1), nrm: Vector3 = Vector3.ZERO) -> void :
	push(T(pos, rot))
	var v: = PackedVector3Array([Vector3( - w * 0.5, 0, 0), Vector3(w * 0.5, 0, 0), Vector3(w * 0.5, h, 0), Vector3( - w * 0.5, h, 0)])
	var cn: = Vector3.BACK if nrm == Vector3.ZERO else (_xf.basis.inverse() * nrm).normalized()
	var n: = PackedVector3Array([cn, cn, cn, cn])
	var u: = PackedVector2Array([uv_rect.position + Vector2(0, uv_rect.size.y), uv_rect.position + uv_rect.size, uv_rect.position + Vector2(uv_rect.size.x, 0), uv_rect.position])
	per_tri = true
	_emit(v, n, PackedInt32Array([0, 1, 2, 0, 2, 3]), [col, 0.8, 0.0], surf, u)
	per_tri = false
	pop()



static var surf_mats: Dictionary = {}

func mesh() -> ArrayMesh:
	var am: = ArrayMesh.new()
	if not _v.is_empty():
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = _v
		arr[Mesh.ARRAY_NORMAL] = _n
		arr[Mesh.ARRAY_COLOR] = _c
		arr[Mesh.ARRAY_TEX_UV2] = _u2
		arr[Mesh.ARRAY_INDEX] = _i
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(am.get_surface_count() - 1, vc_material())
	for name in _extra:
		var e: Dictionary = _extra[name]
		if (e["v"] as PackedVector3Array).is_empty():
			continue
		var arr2: = []
		arr2.resize(Mesh.ARRAY_MAX)
		arr2[Mesh.ARRAY_VERTEX] = e["v"]
		arr2[Mesh.ARRAY_NORMAL] = e["n"]
		arr2[Mesh.ARRAY_COLOR] = e["c"]
		arr2[Mesh.ARRAY_TEX_UV] = e["u"]
		arr2[Mesh.ARRAY_TEX_UV2] = e["u2"]
		arr2[Mesh.ARRAY_INDEX] = e["i"]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr2)
		var m: Material
		match name:
			"glass": m = glass_material()
			"emit": m = emit_material()
			_: m = surf_mats.get(name, vc_material())
		am.surface_set_material(am.get_surface_count() - 1, m)
	return am

func vertex_count() -> int:
	var c: = _v.size()
	for name in _extra:
		c += (_extra[name]["v"] as PackedVector3Array).size()
	return c
