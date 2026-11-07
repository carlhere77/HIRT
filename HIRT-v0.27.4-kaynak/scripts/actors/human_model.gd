class_name HumanModel
extends Node3D











var look: Dictionary = {}
var _hip_l: Node3D
var _hip_r: Node3D
var _kn_l: Node3D
var _kn_r: Node3D
var _sh_l: Node3D
var _sh_r: Node3D
var _el_l: Node3D
var _el_r: Node3D
var _torso: Node3D
var _head: Node3D
var _mats: Dictionary = {}
var _buf: Dictionary = {}
var _phase: = 0.0
var knocked: = false
var pose: = ""
var _pose_t: = -1.0
var _look_target: Variant = null
var _base_hunch: = 0.0
var _seat_drop: = 0.0
var crouch: = false
var cover_crouch: = false
var hand_r: Node3D
var weapon_id: = ""

var _lids: Array = []
var _jaw: Node3D
var _uzi_face: MeshInstance3D
var _an_l: Node3D
var _an_r: Node3D
var _blink_t: = 2.0
var _blink: = 0.0
var _talk_t: = 0.0
var _breath: = 0.0
var _idle_t: = 0.0
var _glance_t: = 2.0
var _glance: = Vector2.ZERO
var _sh_base_y: = 0.47
var _base_meshes: Array = []
var _shadows: = true

var _act: = ""
var _act_t: = 0.0
var _act_dur: = 0.0
var _act_mirror: = false
var aim_pitch: = 0.0
var muzzle: Marker3D = null

const DETAIL_RANGE: = 30.0
const FAR_RANGE: = 120.0
const IMP_RANGE: = 36.0



const ACTIONS: = {
	"jab": [[0.0, {}], 
		[0.28, {"sr": Vector3(-0.95, 0, 0.42), "er": Vector3(-2.25, 0, 0), "sl": Vector3(-1.35, 0, 0.25), "el": Vector3(-2.2, 0, 0), "torso": Vector3(0.1, 0.32, 0)}], 
		[0.46, {"sr": Vector3(-1.62, 0, -0.12), "er": Vector3(-0.04, 0, 0), "sl": Vector3(-1.2, 0, 0.3), "el": Vector3(-2.3, 0, 0), "torso": Vector3(0.2, -0.48, 0), "lunge": 0.16, "hl": Vector3(-0.35, 0, 0), "kl": Vector3(0.35, 0, 0)}], 
		[0.62, {"sr": Vector3(-1.55, 0, -0.1), "er": Vector3(-0.15, 0, 0), "torso": Vector3(0.18, -0.4, 0), "lunge": 0.12}], 
		[1.0, {}]], 
	"hook": [[0.0, {}], 
		[0.3, {"sr": Vector3(-1.25, 0, 0.95), "er": Vector3(-1.7, 0, 0), "torso": Vector3(0.06, 0.6, 0), "kl": Vector3(0.35, 0, 0), "kr": Vector3(0.35, 0, 0)}], 
		[0.5, {"sr": Vector3(-1.48, 0, -0.42), "er": Vector3(-1.45, 0, 0), "torso": Vector3(0.16, -0.8, 0), "lunge": 0.22, "hl": Vector3(-0.3, 0, 0), "kl": Vector3(0.4, 0, 0)}], 
		[0.68, {"sr": Vector3(-1.35, 0, -0.75), "er": Vector3(-1.5, 0, 0), "torso": Vector3(0.12, -0.95, 0), "lunge": 0.16}], 
		[1.0, {}]], 
	"uppercut": [[0.0, {}], 
		[0.32, {"sr": Vector3(-0.35, 0, 0.25), "er": Vector3(-2.35, 0, 0), "torso": Vector3(0.36, 0.25, 0), "kl": Vector3(0.7, 0, 0), "kr": Vector3(0.7, 0, 0), "hl": Vector3(-0.45, 0, 0), "hr": Vector3(-0.45, 0, 0)}], 
		[0.52, {"sr": Vector3(-2.25, 0, -0.12), "er": Vector3(-1.55, 0, 0), "torso": Vector3(-0.16, -0.45, 0), "lunge": 0.18, "kl": Vector3(0.1, 0, 0), "kr": Vector3(0.1, 0, 0)}], 
		[0.7, {"sr": Vector3(-2.1, 0, -0.1), "er": Vector3(-1.4, 0, 0), "torso": Vector3(-0.1, -0.4, 0)}], 
		[1.0, {}]], 

	"body": [[0.0, {}], 
		[0.3, {"sr": Vector3(-0.55, 0, 0.7), "er": Vector3(-1.9, 0, 0), "sl": Vector3(-1.25, 0, 0.25), "el": Vector3(-2.2, 0, 0), "torso": Vector3(0.38, 0.45, 0), "kl": Vector3(0.6, 0, 0), "kr": Vector3(0.6, 0, 0), "hl": Vector3(-0.4, 0, 0), "hr": Vector3(-0.4, 0, 0)}], 
		[0.5, {"sr": Vector3(-1.0, 0, -0.35), "er": Vector3(-1.35, 0, 0), "torso": Vector3(0.45, -0.6, 0), "lunge": 0.18, "kl": Vector3(0.55, 0, 0), "kr": Vector3(0.55, 0, 0), "hl": Vector3(-0.4, 0, 0), "hr": Vector3(-0.4, 0, 0)}], 
		[0.7, {"sr": Vector3(-0.95, 0, -0.5), "er": Vector3(-1.4, 0, 0), "torso": Vector3(0.35, -0.7, 0), "lunge": 0.12, "kl": Vector3(0.4, 0, 0), "kr": Vector3(0.4, 0, 0)}], 
		[1.0, {}]], 

	"haymaker": [[0.0, {}], 
		[0.36, {"sr": Vector3(-1.05, 0, 1.35), "er": Vector3(-1.2, 0, 0), "sl": Vector3(-1.4, 0, 0.2), "el": Vector3(-2.2, 0, 0), "torso": Vector3(-0.05, 0.95, 0), "kr": Vector3(0.45, 0, 0), "kl": Vector3(0.2, 0, 0), "lunge": -0.06}], 
		[0.56, {"sr": Vector3(-1.55, 0, -0.55), "er": Vector3(-1.1, 0, 0), "sl": Vector3(-1.2, 0, 0.35), "torso": Vector3(0.22, -1.05, 0), "lunge": 0.32, "hl": Vector3(-0.4, 0, 0), "kl": Vector3(0.5, 0, 0)}], 
		[0.74, {"sr": Vector3(-1.3, 0, -1.0), "er": Vector3(-1.2, 0, 0), "torso": Vector3(0.18, -1.2, 0), "lunge": 0.24}], 
		[1.0, {}]], 
	"stab": [[0.0, {}], 
		[0.28, {"sr": Vector3(-0.45, 0, 0.38), "er": Vector3(-1.95, 0, 0), "sl": Vector3(-1.45, 0, 0.18), "el": Vector3(-0.45, 0, 0), "torso": Vector3(0.08, 0.32, 0)}], 
		[0.44, {"sr": Vector3(-1.48, 0, -0.14), "er": Vector3(-0.12, 0, 0), "sl": Vector3(-1.3, 0, 0.25), "el": Vector3(-0.7, 0, 0), "torso": Vector3(0.28, -0.42, 0), "lunge": 0.26, "hl": Vector3(-0.42, 0, 0), "kl": Vector3(0.42, 0, 0)}], 
		[0.6, {"sr": Vector3(-1.42, 0, -0.04), "er": Vector3(-0.22, 0, 0), "torso": Vector3(0.3, -0.62, 0), "lunge": 0.26}], 
		[0.8, {"sr": Vector3(-0.85, 0, 0.32), "er": Vector3(-1.55, 0, 0), "torso": Vector3(0.12, 0.05, 0), "lunge": 0.05}], 
		[1.0, {}]], 
	"takedown": [[0.0, {}], 
		[0.16, {"sl": Vector3(-1.75, 0, -0.55), "el": Vector3(-1.35, 0, 0), "sr": Vector3(-0.55, 0, 0.35), "er": Vector3(-1.7, 0, 0), "torso": Vector3(0.22, 0.15, 0), "lunge": 0.28}], 
		[0.32, {"sr": Vector3(-1.15, 0, -0.35), "er": Vector3(-0.3, 0, 0), "torso": Vector3(0.26, -0.2, 0), "lunge": 0.3}], 
		[0.46, {"sr": Vector3(-0.55, 0, 0.35), "er": Vector3(-1.7, 0, 0), "lunge": 0.3}], 
		[0.6, {"sr": Vector3(-1.15, 0, -0.35), "er": Vector3(-0.3, 0, 0), "torso": Vector3(0.26, -0.2, 0), "lunge": 0.3}], 
		[0.82, {"sl": Vector3(-1.2, 0, -0.3), "el": Vector3(-1.0, 0, 0), "sr": Vector3(-0.6, 0, 0.2), "er": Vector3(-1.2, 0, 0), "lunge": 0.15}], 
		[1.0, {}]], 
	"chop": [[0.0, {}], 
		[0.35, {"sr": Vector3(-2.5, 0, 0.25), "er": Vector3(-1.1, 0, 0), "sl": Vector3(-1.6, 0, -0.5), "el": Vector3(-1.2, 0, 0), "lunge": 0.25}], 
		[0.55, {"sr": Vector3(-1.25, 0, -0.25), "er": Vector3(-0.25, 0, 0), "torso": Vector3(0.3, -0.25, 0), "lunge": 0.3}], 
		[1.0, {}]], 
	"swing": [[0.0, {}], 
		[0.36, {"sr": Vector3(-2.6, 0, 0.62), "er": Vector3(-1.0, 0, 0), "sl": Vector3(-2.2, 0, -0.2), "el": Vector3(-1.4, 0, 0), "torso": Vector3(-0.06, 0.68, 0), "kr": Vector3(0.3, 0, 0)}], 
		[0.54, {"sr": Vector3(-1.4, 0, -0.9), "er": Vector3(-0.15, 0, 0), "sl": Vector3(-1.2, 0, -0.62), "el": Vector3(-0.55, 0, 0), "torso": Vector3(0.18, -0.75, 0), "lunge": 0.2, "hl": Vector3(-0.35, 0, 0), "kl": Vector3(0.4, 0, 0)}], 
		[0.74, {"sr": Vector3(-1.05, 0, -1.35), "er": Vector3(-0.3, 0, 0), "sl": Vector3(-0.9, 0, -0.95), "torso": Vector3(0.14, -1.05, 0), "lunge": 0.12}], 
		[1.0, {}]], 
	"recoil": [[0.0, {}], 
		[0.12, {"sr": Vector3(-1.85, 0, -0.05), "er": Vector3(-0.35, 0, 0), "sl": Vector3(-1.75, 0, 0.38), "el": Vector3(-0.55, 0, 0), "torso": Vector3(-0.07, 0, 0), "lunge": -0.05}], 
		[1.0, {}]], 
	"recoil_big": [[0.0, {}], 
		[0.12, {"sr": Vector3(-2.05, 0, -0.05), "er": Vector3(-0.55, 0, 0), "sl": Vector3(-1.95, 0, 0.42), "el": Vector3(-0.8, 0, 0), "torso": Vector3(-0.16, 0.12, 0), "lunge": -0.1}], 
		[1.0, {}]], 
	"reload": [[0.0, {}], 
		[0.15, {"sr": Vector3(-0.95, 0, 0.12), "er": Vector3(-1.3, 0, 0), "sl": Vector3(-0.75, 0, 0.32), "el": Vector3(-1.55, 0, 0), "torso": Vector3(0.12, 0, 0)}], 
		[0.38, {"sr": Vector3(-0.95, 0, 0.12), "er": Vector3(-1.3, 0, 0), "sl": Vector3(-0.15, 0, 0.35), "el": Vector3(-0.7, 0, 0), "torso": Vector3(0.1, 0, 0)}], 
		[0.62, {"sr": Vector3(-0.95, 0, 0.12), "er": Vector3(-1.3, 0, 0), "sl": Vector3(-0.75, 0, 0.32), "el": Vector3(-1.6, 0, 0)}], 
		[0.78, {"sr": Vector3(-1.0, 0, 0.12), "er": Vector3(-1.35, 0, 0), "sl": Vector3(-1.0, 0, 0.2), "el": Vector3(-1.9, 0, 0)}], 
		[1.0, {}]], 
	"hit_head": [[0.0, {}], 
		[0.16, {"torso": Vector3(-0.32, 0.2, 0.05), "head": Vector3(-0.5, 0.35, 0), "sl": Vector3(-0.6, 0, -0.5), "sr": Vector3(-0.4, 0, 0.5), "el": Vector3(-0.9, 0, 0), "er": Vector3(-0.7, 0, 0), "lunge": -0.12, "kl": Vector3(0.3, 0, 0)}], 
		[0.45, {"torso": Vector3(-0.18, 0.1, 0), "head": Vector3(-0.2, 0.15, 0), "lunge": -0.06}], 
		[1.0, {}]], 
	"hit_body": [[0.0, {}], 
		[0.2, {"torso": Vector3(0.52, 0, 0), "head": Vector3(0.25, 0, 0), "sl": Vector3(-0.8, 0, 0.45), "el": Vector3(-1.7, 0, 0), "sr": Vector3(-0.8, 0, -0.45), "er": Vector3(-1.7, 0, 0), "kl": Vector3(0.45, 0, 0), "kr": Vector3(0.45, 0, 0), "lunge": -0.08}], 
		[0.5, {"torso": Vector3(0.3, 0, 0), "kl": Vector3(0.3, 0, 0), "kr": Vector3(0.3, 0, 0)}], 
		[1.0, {}]], 
	"hit_side": [[0.0, {}], 
		[0.18, {"torso": Vector3(-0.1, 0.55, 0.22), "head": Vector3(-0.15, 0.6, 0.15), "sl": Vector3(-0.3, 0, -0.7), "sr": Vector3(-0.5, 0, 0.6), "lunge": -0.06}], 
		[0.5, {"torso": Vector3(-0.05, 0.25, 0.1), "head": Vector3(0, 0.25, 0)}], 
		[1.0, {}]], 
}

const DEFAULT: = {
	"top": Color(0.2, 0.25, 0.5), "bottom": Color(0.15, 0.15, 0.2), "hair_col": Color(0.07, 0.05, 0.04), 
	"skin": Color(0.85, 0.66, 0.5), "gender": "m", "hair": "short", "beard": false, "stubble": false, "mole": false, 
	"height": 1.0, "build": 1.0, "age": "genc", "skirt": false, "accent": Color(0.6, 0.15, 0.15), 
	"style": "shirt", "skinny": false, "shoes": "sneaker", "nose": 1.0, "apron": false, 
	"child": false, "vest": false, "shield": false, 
}

static var _tex_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}
const IRIS: = [Color(0.22, 0.12, 0.06), Color(0.16, 0.09, 0.05), Color(0.3, 0.2, 0.1), Color(0.25, 0.3, 0.15), Color(0.2, 0.32, 0.45)]

func setup(p_top: Color, p_bottom: Color, p_hair: Color, p_skin: Color = Color(0.85, 0.66, 0.5)) -> void :
	setup_appearance({"top": p_top, "bottom": p_bottom, "hair_col": p_hair, "skin": p_skin})

func setup_appearance(a: Dictionary) -> void :
	look = DEFAULT.duplicate()
	for k in a:
		look[k] = a[k]
	_build()


func apply_outfit(changes: Dictionary) -> void :
	for k in changes:
		look[k] = changes[k]
	var p: = pose
	_build()
	pose = p



func _mat(key: String, c: Color, kind: String = "cloth") -> StandardMaterial3D:
	var ck: = "%s_%s" % [kind, c.to_html()]
	if _mat_cache.has(ck):
		_mats[key] = _mat_cache[ck]
		return _mat_cache[ck]
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	match kind:
		"skin":
			m.roughness = 0.5
			m.subsurf_scatter_enabled = true
			m.subsurf_scatter_strength = 0.3
			m.subsurf_scatter_skin_mode = true
			m.rim_enabled = true
			m.rim = 0.25
			m.rim_tint = 0.6
			_detail(m, "skin_n", 16.0, 0.35)
			var sr: = Tex.file_tex("skin_r")
			if sr != null:
				m.roughness_texture = sr
				m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
				m.roughness = 0.9
		"gloss":
			m.roughness = 0.16
			m.metallic = 0.12
			m.metallic_specular = 0.8
			m.clearcoat_enabled = true
			m.clearcoat = 0.7
			m.clearcoat_roughness = 0.1
		"metal":
			m.roughness = 0.25
			m.metallic = 0.9
		"hair":
			m.roughness = 0.6
			m.metallic_specular = 0.6
			m.anisotropy_enabled = true
			m.anisotropy = 0.5
		"denim":
			m.roughness = 0.95
			var da: = Tex.file_tex("denim_a")
			if da != null:
				m.albedo_texture = da
				m.uv1_triplanar = true
				m.uv1_scale = Vector3(9, 9, 9)
			_detail(m, "denim_n", 9.0, 0.6)
		"glass":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.roughness = 0.05
			m.metallic_specular = 0.9
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"eye":
			m.roughness = 0.04
			m.metallic_specular = 1.0
			m.clearcoat_enabled = true
			m.clearcoat = 1.0
			m.clearcoat_roughness = 0.02
		_:
			m.roughness = 0.82
			_detail(m, "fabric_n", 12.0, 0.45)
	_mat_cache[ck] = m
	_mats[key] = m
	return m

static func _detail(m: StandardMaterial3D, tex: String, sc: float, strength: float) -> void :
	var n: = Tex.file_tex(tex)
	if n == null:
		return
	m.normal_enabled = true
	m.normal_texture = n
	m.normal_scale = strength
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(sc, sc, sc)

func _alpha_mat(key: String, tex: Texture2D, c: Color) -> StandardMaterial3D:
	var ck: = "alpha_%s_%s" % [key, c.to_html()]
	if _mat_cache.has(ck):
		_mats[key] = _mat_cache[ck]
		return _mat_cache[ck]
	var m: = StandardMaterial3D.new()
	_mat_cache[ck] = m
	m.albedo_texture = tex
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.85
	m.cull_mode = BaseMaterial3D.CULL_BACK
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mats[key] = m
	return m


static func _soft_noise(n: int, cells: int, seed_v: int) -> PackedFloat32Array:
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	var g: = PackedFloat32Array()
	g.resize(cells * cells)
	for i in g.size():
		g[i] = rng.randf()
	var out: = PackedFloat32Array()
	out.resize(n * n)
	for y in n:
		for x in n:
			var fx: = float(x) / n * cells
			var fy: = float(y) / n * cells
			var x0: = int(fx) % cells
			var y0: = int(fy) % cells
			var x1: = (x0 + 1) % cells
			var y1: = (y0 + 1) % cells
			var tx: = fx - floorf(fx)
			var ty: = fy - floorf(fy)
			tx = tx * tx * (3.0 - 2.0 * tx)
			ty = ty * ty * (3.0 - 2.0 * ty)
			var a: = lerpf(g[y0 * cells + x0], g[y0 * cells + x1], tx)
			var b: = lerpf(g[y1 * cells + x0], g[y1 * cells + x1], tx)
			out[y * n + x] = lerpf(a, b, ty)
	return out


static func _fade_tex() -> Texture2D:
	if _tex_cache.has("fade"):
		return _tex_cache["fade"]
	var pre: = Tex.file_tex("hair_fade")
	if pre != null:
		_tex_cache["fade"] = pre
		return pre
	var n: = 256
	var nz: = _soft_noise(n, 96, 77)
	var nz2: = _soft_noise(n, 24, 78)
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var u: = float(x) / n
			var v: = float(y) / n
			var du: = minf(u, 1.0 - u)
			var a: = 1.0
			if v > 0.34:
				a = clampf(1.0 - (v - 0.34) / 0.3, 0.0, 1.0)
				a = a * a
			if du < 0.13 and v > 0.2:
				a = 0.0
			elif du < 0.18 and v > 0.3:
				a *= 0.45
			var grain: = 0.55 + 0.45 * nz[y * n + x] + 0.15 * (nz2[y * n + x] - 0.5)
			var alpha: = clampf(a * (0.75 + 0.6 * grain) - (1.0 - a) * 0.1, 0.0, 1.0)
			var shade: = 0.8 + 0.4 * nz[y * n + x]
			img.set_pixel(x, y, Color(shade, shade, shade, alpha))
	img.generate_mipmaps()
	var t: = ImageTexture.create_from_image(img)
	_tex_cache["fade"] = t
	return t


static func _stubble_tex() -> Texture2D:
	if _tex_cache.has("stubble"):
		return _tex_cache["stubble"]
	var pre: = Tex.file_tex("stubble")
	if pre != null:
		_tex_cache["stubble"] = pre
		return pre
	var n: = 256
	var nz: = _soft_noise(n, 128, 13)
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var v: = float(y) / n
			var u: = float(x) / n
			var du: = minf(u, 1.0 - u)
			var d: = 0.0
			if v > 0.46:
				d = clampf((v - 0.46) * 5.0, 0.0, 1.0) * 0.7
			if du > 0.3:
				d *= 0.35
			var alpha: = clampf(d * (0.45 + 0.8 * nz[y * n + x]), 0.0, 0.85)
			img.set_pixel(x, y, Color(1, 1, 1, alpha))
	img.generate_mipmaps()
	var t: = ImageTexture.create_from_image(img)
	_tex_cache["stubble"] = t
	return t


func _add(pivot: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, detail: bool = false) -> void :
	if not _buf.has(pivot):
		_buf[pivot] = {"base": {}, "detail": {}}
	var grp: Dictionary = _buf[pivot]["detail" if detail else "base"]
	var key: = mat.get_instance_id()
	if not grp.has(key):
		grp[key] = [mat, []]
	var b: = Basis.from_euler(rot).scaled(scl)
	grp[key][1].append([mesh, Transform3D(b, pos)])

func _flush() -> void :
	for pivot in _buf:
		for kind in ["base", "detail"]:
			var grp: Dictionary = _buf[pivot][kind]
			if grp.is_empty():
				continue

			var sig: Array = [kind]
			for key in grp:
				sig.append(key)
				for item in grp[key][1]:
					sig.append((item[0] as Resource).get_instance_id())
					sig.append(item[1])
			var sh: = sig.hash()
			var am: ArrayMesh = _merged.get(sh)
			if am == null:
				am = ArrayMesh.new()
				var mats: Array = []
				for key in grp:
					var st: = SurfaceTool.new()
					st.begin(Mesh.PRIMITIVE_TRIANGLES)
					for item in grp[key][1]:
						st.append_from(item[0], 0, item[1])
					st.commit(am)
					mats.append(grp[key][0])
				for i in mats.size():
					am.surface_set_material(i, mats[i])
				if _merged.size() < 4000:
					_merged[sh] = am
			var mi: = MeshInstance3D.new()
			mi.mesh = am
			if kind == "base":
				_base_meshes.append(mi)

				mi.visibility_range_end = FAR_RANGE
				mi.visibility_range_end_margin = 10.0
				mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			if kind == "detail":
				mi.visibility_range_end = DETAIL_RANGE
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pivot.add_child(mi)
	_buf.clear()




static var _prim: Dictionary = {}
static var _merged: Dictionary = {}




static func clear_caches() -> void :
	_prim.clear()
	_merged.clear()

func _cyl(rt: float, rb: float, h: float, seg: int = 14) -> CylinderMesh:
	var k: = "c%.4f|%.4f|%.4f|%d" % [rt, rb, h, seg]
	if _prim.has(k):
		return _prim[k]
	var c: = CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	_prim[k] = c
	return c

func _sph(r: float, h: float = -1.0, seg: int = 14, rings: int = 8) -> SphereMesh:
	var k: = "s%.4f|%.4f|%d|%d" % [r, h, seg, rings]
	if _prim.has(k):
		return _prim[k]
	var s: = SphereMesh.new()
	s.radius = r
	s.height = r * 2.0 if h < 0 else h
	s.radial_segments = seg
	s.rings = rings
	_prim[k] = s
	return s

func _box(s: Vector3) -> BoxMesh:
	var k: = "b%.4f|%.4f|%.4f" % [s.x, s.y, s.z]
	if _prim.has(k):
		return _prim[k]
	var b: = BoxMesh.new()
	b.size = s
	_prim[k] = b
	return b

func _cap(r: float, h: float) -> CapsuleMesh:
	var k: = "p%.4f|%.4f" % [r, h]
	if _prim.has(k):
		return _prim[k]
	var c: = CapsuleMesh.new()
	c.radius = r
	c.height = h
	c.radial_segments = 10
	c.rings = 3
	_prim[k] = c
	return c


func _build() -> void :
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_mats.clear()
	_buf.clear()
	_lids.clear()
	_uzi_face = null
	_base_meshes.clear()
	_shadows = true
	_imp = null
	_imp_on = false
	var female: bool = look["gender"] == "f"
	var b: float = look["build"]
	var style: String = look["style"]
	var skinny: bool = look["skinny"]
	var m_skin: = _mat("skin", look["skin"], "skin")
	var top_kind: = "gloss" if style == "puffer" else "cloth"
	var m_top: = _mat("top", look["top"], top_kind)
	var m_bot: = _mat("bottom", look["bottom"], "denim")
	var m_hair: = _mat("hair", look["hair_col"], "hair")
	var m_acc: = _mat("accent", look["accent"])
	var m_dark: = _mat("dark", Color(0.05, 0.05, 0.06))
	var m_white: = _mat("white", Color(0.93, 0.93, 0.92))
	var m_metal: = _mat("metal", Color(0.75, 0.75, 0.78), "metal")
	scale = Vector3.ONE * float(look["height"])
	_base_hunch = 0.16 if look["age"] == "yasli" else 0.0


	var hip_x: = (0.085 if female else 0.095) * b
	_hip_l = Node3D.new();_hip_l.position = Vector3( - hip_x, 0.93, 0);add_child(_hip_l)
	_hip_r = Node3D.new();_hip_r.position = Vector3(hip_x, 0.93, 0);add_child(_hip_r)
	_kn_l = Node3D.new();_kn_l.position = Vector3(0, -0.45, 0);_hip_l.add_child(_kn_l)
	_kn_r = Node3D.new();_kn_r.position = Vector3(0, -0.45, 0);_hip_r.add_child(_kn_r)
	var th_t: = (0.074 if skinny else 0.088) * b
	var th_b: = 0.053 if skinny else 0.064
	var cf_t: = 0.05 if skinny else 0.058
	var cf_b: = 0.037 if skinny else 0.05
	var m_shoe: = _mat("shoe_up", look.get("shoe_col", Color(0.92, 0.92, 0.92)), "cloth")
	for pair in [[_hip_l, _kn_l], [_hip_r, _kn_r]]:
		var hip: Node3D = pair[0]
		var kn: Node3D = pair[1]
		_add(hip, _cyl(th_t, th_b, 0.46), Vector3(0, -0.225, 0), m_bot)
		_add(hip, _sph(th_b), Vector3(0, -0.45, 0.005), m_skin if look.get("gng_short", false) else m_bot)
		_add(kn, _cyl(cf_t, cf_b, 0.42), Vector3(0, -0.21, 0), m_skin if look.get("gng_short", false) else m_bot)

		var an: = Node3D.new()
		an.position = Vector3(0, -0.42, 0)
		kn.add_child(an)
		if kn == _kn_l:
			_an_l = an
		else:
			_an_r = an
		if look["shoes"] == "sneaker":
			_add(an, _box(Vector3(0.105, 0.035, 0.27)), Vector3(0, -0.045, 0.045), m_white)
			_add(an, _box(Vector3(0.095, 0.065, 0.22)), Vector3(0, 0.0, 0.03), m_shoe)
			_add(an, _sph(0.048, 0.08), Vector3(0, -0.01, 0.15), m_shoe, Vector3.ZERO, Vector3(1.0, 0.8, 1.0))
		else:
			_add(an, _box(Vector3(0.1, 0.075, 0.26)), Vector3(0, -0.02, 0.04), m_dark)

	var pel: = Node3D.new()
	pel.position = Vector3(0, 0.95, 0)
	add_child(pel)
	_add(pel, _cyl(0.145 * b, (0.16 if female else 0.15) * b, 0.17), Vector3.ZERO, m_bot, Vector3.ZERO, Vector3(1, 1, 0.68))
	if look["skirt"]:
		_add(pel, _cyl(0.17 * b, 0.27 * b, 0.62), Vector3(0, -0.36, 0), m_bot, Vector3.ZERO, Vector3(1, 1, 0.8))


	_torso = Node3D.new()
	_torso.position = Vector3(0, 0.98, 0)
	add_child(_torso)
	var sh_r: = (0.165 if female else 0.19) * b
	var waist: = (0.13 if female else 0.15) * b
	if b > 1.15:
		waist *= 1.12
	_add(_torso, _cyl(waist * 1.03, waist, 0.24), Vector3(0, 0.1, 0), m_top, Vector3.ZERO, Vector3(1, 1, 0.68))
	_add(_torso, _cyl(sh_r, waist * 1.03, 0.3), Vector3(0, 0.37, 0), m_top, Vector3.ZERO, Vector3(1, 1, 0.62))
	_add(_torso, _sph(0.07 * b), Vector3( - sh_r + 0.02, 0.48, 0), m_skin if style == "tank_top" else m_top)
	_add(_torso, _sph(0.07 * b), Vector3(sh_r - 0.02, 0.48, 0), m_skin if style == "tank_top" else m_top)
	if true:
		_add(_torso, _cyl(0.048, 0.054, 0.12), Vector3(0, 0.57, 0), m_skin)
	if female and style != "puffer":
		_add(_torso, _sph(0.06), Vector3(-0.065, 0.36, 0.08), m_top, Vector3.ZERO, Vector3(1, 0.85, 0.8))
		_add(_torso, _sph(0.06), Vector3(0.065, 0.36, 0.08), m_top, Vector3.ZERO, Vector3(1, 0.85, 0.8))
	match style:
		"puffer":

			var bands: = 6
			for i in bands:
				var y0: = 0.0 + i * 0.09
				var t: = float(i) / (bands - 1)
				var r: = lerpf(waist * 1.02, sh_r * 0.97, clampf(t * 1.15, 0, 1)) + 0.026

				_add(_torso, _sph(r, 0.125, 18, 8), Vector3(0, y0 + 0.055, 0), m_top, Vector3.ZERO, Vector3(1, 1, 0.72))
			_add(_torso, _cyl(sh_r * 0.9, waist, 0.5, 14), Vector3(0, 0.27, 0), m_top, Vector3.ZERO, Vector3(1, 1, 0.66))
			_add(_torso, _cyl(0.085, 0.1, 0.09, 14), Vector3(0, 0.56, 0), m_top)
			var m_zip: = _mat("zip", (look["top"] as Color).darkened(0.5), "metal")
			_add(_torso, _box(Vector3(0.008, 0.5, 0.01)), Vector3(0, 0.29, sh_r * 0.72 + 0.022), m_zip, Vector3(-0.1, 0, 0), Vector3.ONE, true)
			_add(_torso, _box(Vector3(0.016, 0.03, 0.008)), Vector3(0, 0.5, sh_r * 0.7 + 0.03), m_metal, Vector3.ZERO, Vector3.ONE, true)
		"coat":
			_add(_torso, _cyl(waist * 1.12, waist * 1.35, 0.5), Vector3(0, -0.2, 0), m_top, Vector3.ZERO, Vector3(1, 1, 0.75))
			_add(_torso, _box(Vector3(0.16, 0.06, 0.05)), Vector3(0, 0.53, 0.09), m_top)
		"suit":
			_add(_torso, _box(Vector3(0.08, 0.26, 0.01)), Vector3(0, 0.39, sh_r * 0.62 + 0.005), m_white, Vector3(-0.12, 0, 0), Vector3.ONE, true)
			_add(_torso, _box(Vector3(0.03, 0.24, 0.012)), Vector3(0, 0.36, sh_r * 0.62 + 0.012), m_acc, Vector3(-0.12, 0, 0), Vector3.ONE, true)
		"uniform":
			_add(_torso, _box(Vector3(0.06, 0.04, 0.01)), Vector3(-0.08, 0.42, sh_r * 0.62 + 0.004), m_metal, Vector3.ZERO, Vector3.ONE, true)
			_add(_torso, _cyl(waist * 1.06, waist * 1.06, 0.05), Vector3(0, -0.01, 0), m_dark, Vector3.ZERO, Vector3(1, 1, 0.7))
		"riot":

			var m_arm: = _mat("armor", (look["top"] as Color).darkened(0.35), "gloss")
			_add(_torso, _cyl(sh_r * 1.08, waist * 1.12, 0.46), Vector3(0, 0.27, 0), m_arm, Vector3.ZERO, Vector3(1, 1, 0.78))
			_add(_torso, _sph(0.095 * b), Vector3( - sh_r - 0.01, 0.49, 0), m_arm, Vector3.ZERO, Vector3(1.1, 0.8, 1.0))
			_add(_torso, _sph(0.095 * b), Vector3(sh_r + 0.01, 0.49, 0), m_arm, Vector3.ZERO, Vector3(1.1, 0.8, 1.0))
			_add(_torso, _cyl(waist * 1.1, waist * 1.1, 0.06), Vector3(0, -0.01, 0), m_dark, Vector3.ZERO, Vector3(1, 1, 0.75))
			_add(_torso, _box(Vector3(0.2, 0.05, 0.01)), Vector3(0, 0.36, sh_r * 0.78 + 0.02), m_white, Vector3.ZERO, Vector3.ONE, true)
	if look.get("vest", false):

		var m_vest: = _mat("vest", Color(0.85, 0.95, 0.1), "cloth")
		var m_refl: = _mat("refl", Color(0.92, 0.92, 0.95), "metal")
		_add(_torso, _cyl(sh_r * 0.98 + 0.012, waist * 1.04 + 0.012, 0.44), Vector3(0, 0.28, 0), m_vest, Vector3.ZERO, Vector3(1, 1, 0.66))
		for yy in [0.16, 0.3]:
			_add(_torso, _cyl(lerpf(waist, sh_r, yy) * 1.05 + 0.016, lerpf(waist, sh_r, yy) * 1.05 + 0.016, 0.03), Vector3(0, yy, 0), m_refl, Vector3.ZERO, Vector3(1, 1, 0.68))
	if look["apron"]:
		_add(_torso, _box(Vector3(0.3, 0.5, 0.02)), Vector3(0, 0.08, waist * 0.68 + 0.01), m_white)
	if style == "hoodie":
		_add(_torso, _sph(0.115, -1, 18, 10), Vector3(0, 0.55, -0.06), m_top, Vector3.ZERO, Vector3(1.35, 0.82, 0.65))
		_add(_torso, _box(Vector3(0.2, 0.1, 0.012)), Vector3(0, 0.12, sh_r * 0.67 + 0.01), m_top, Vector3.ZERO, Vector3.ONE, true)
	var gng_id: String = str(look.get("gng_code", ""))
	if gng_id == "gng_kan2":
		var splatter: = Sprite3D.new()
		splatter.texture = null
		splatter.pixel_size = 0.0002
		splatter.position = Vector3(0, 0.19, sh_r * 0.67 + 0.03)
		splatter.no_depth_test = false
		_torso.add_child(splatter)
		for sx in [-1.0, 1.0]:
			_add(_torso, _box(Vector3(0.029, 0.12, 0.018)), Vector3(sx * 0.11, 0.46, sh_r * 0.36), m_top, Vector3.ZERO, Vector3.ONE, true)
	elif gng_id != "":
		var mark: = Label3D.new()
		mark.text = "GHETTO\nNEED\nGANGSTAZ" if gng_id.begins_with("gng010") else "GHETTO\nNEED" if gng_id.begins_with("gng011") else "G" if gng_id == "gng012" else "GNG TECH" if gng_id.begins_with("gng015") else "G" if gng_id.begins_with("gng009") else "GNG"
		mark.font_size = 22 if mark.text.length() > 5 else 28
		mark.pixel_size = 0.0013
		mark.position = Vector3(0, 0.38, sh_r * 0.67 + 0.025)
		mark.modulate = Color(0.02, 0.72, 0.26) if gng_id.begins_with("gng010") else Color(0.98, 0.44, 0.04) if gng_id.begins_with("gng011") else Color(0.85, 0.18, 0.08) if gng_id == "gng012" else Color(0.08, 0.08, 0.08) if (look["top"] as Color).v > 0.5 else Color(0.96, 0.96, 0.96)
		mark.no_depth_test = false
		_torso.add_child(mark)


	_sh_base_y = 0.47
	_sh_l = Node3D.new();_sh_l.position = Vector3( - sh_r - 0.01, 0.47, 0);_torso.add_child(_sh_l)
	_sh_r = Node3D.new();_sh_r.position = Vector3(sh_r + 0.01, 0.47, 0);_torso.add_child(_sh_r)
	_el_l = Node3D.new();_el_l.position = Vector3(0, -0.29, 0);_sh_l.add_child(_el_l)
	_el_r = Node3D.new();_el_r.position = Vector3(0, -0.29, 0);_sh_r.add_child(_el_r)
	var sleeve: = m_skin if style in ["short_sleeve", "tank_top"] else m_top
	for pair in [[_sh_l, _el_l, -1.0], [_sh_r, _el_r, 1.0]]:
		var sh: Node3D = pair[0]
		var el: Node3D = pair[1]
		var side: float = pair[2]
		if style == "puffer":
			_add(sh, _cap(0.064 * b, 0.33), Vector3(0, -0.14, 0), m_top)
			for yy in [-0.06, -0.16, -0.25]:
				_add(sh, _sph(0.07 * b, 0.1, 12, 6), Vector3(0, yy, 0), m_top)
			_add(el, _cap(0.056 * b, 0.27), Vector3(0, -0.12, 0), m_top)
			for yy in [-0.06, -0.16]:
				_add(el, _sph(0.061 * b, 0.1, 12, 6), Vector3(0, yy, 0), m_top)
			_add(el, _cyl(0.045, 0.045, 0.04), Vector3(0, -0.25, 0), m_dark)
		else:
			if style == "short_sleeve":
				_add(sh, _cyl(0.056 * b, 0.05 * b, 0.15), Vector3(0, -0.075, 0), m_top)
				_add(sh, _cyl(0.052 * b, 0.044 * b, 0.15), Vector3(0, -0.225, 0), m_skin)
				_add(sh, _cyl(0.054 * b, 0.054 * b, 0.015), Vector3(0, -0.153, 0), m_top)
			elif style == "tank_top":
				_add(sh, _cyl(0.052 * b, 0.044 * b, 0.3), Vector3(0, -0.145, 0), m_skin)
			else:
				_add(sh, _cyl(0.052 * b, 0.044 * b, 0.3), Vector3(0, -0.145, 0), sleeve)
			_add(el, _cyl(0.043, 0.036, 0.26), Vector3(0, -0.13, 0), m_top if style in ["coat", "suit", "uniform", "shirt", "hoodie", "riot"] else m_skin)
		_add(el, _sph(0.044), Vector3(0, 0.0, 0), sleeve)

		_add(el, _sph(0.034, -1, 10, 6), Vector3(0, -0.302, 0), m_skin, Vector3.ZERO, Vector3(0.95, 1.2, 0.62))
		var fcap: = _cap(0.0125, 0.066)
		_add(el, fcap, Vector3(0, -0.345, 0.006), m_skin, Vector3(0, 0, PI * 0.5), Vector3(1, 1, 1.15))
		for fx in [-0.0225, -0.0075, 0.0075, 0.0225]:
			_add(el, _sph(0.0105, -1, 8, 5), Vector3(fx, -0.35, -0.004), m_skin, Vector3.ZERO, Vector3(1, 0.9, 1), true)
		_add(el, _cap(0.0105, 0.05), Vector3(side * -0.03, -0.318, 0.016), m_skin, Vector3(0.5, 0, side * 0.55))

	hand_r = Node3D.new()
	hand_r.position = Vector3(0, -0.33, 0.01)
	_el_r.add_child(hand_r)
	if look.get("shield", false):

		var m_sh: = _mat("shield", Color(0.7, 0.78, 0.85, 0.4), "glass")
		_add(_el_l, _box(Vector3(0.5, 0.85, 0.02)), Vector3(0.05, -0.2, 0.1), m_sh, Vector3(0, 0.25, 0))
		_add(_el_l, _box(Vector3(0.3, 0.06, 0.022)), Vector3(0.05, 0.0, 0.11), m_dark, Vector3(0, 0.25, 0), Vector3.ONE, true)

	_head = Node3D.new()
	_head.position = Vector3(0, 0.615, 0)
	_head.scale = Vector3.ONE * (1.32 if look.get("child", false) else 1.08)
	_torso.add_child(_head)
	if false and look.get("portrait_sanayi", false):
		_build_uzi_head()
	else:
		var nose: float = look["nose"]
		_add(_head, _sph(0.105, 0.25, 16, 10), Vector3(0, 0.12, 0), m_skin, Vector3.ZERO, Vector3(0.88, 1.0, 0.98))
		_add(_head, _sph(0.085, -1, 14, 8), Vector3(0, 0.05, 0.025), m_skin, Vector3.ZERO, Vector3(0.86, 0.72, 0.92))
		_add(_head, _sph(0.03), Vector3(-0.093, 0.115, -0.005), m_skin, Vector3.ZERO, Vector3(0.45, 1.0, 0.7))
		_add(_head, _sph(0.03), Vector3(0.093, 0.115, -0.005), m_skin, Vector3.ZERO, Vector3(0.45, 1.0, 0.7))



		_add(_head, _cyl(0.01, 0.017 * nose, 0.07 * nose, 10), Vector3(0, 0.118, 0.096 + 0.014 * nose), m_skin, Vector3(-0.5, 0, 0), Vector3(0.9, 1, 1))
		_add(_head, _sph(0.0155 * nose, -1, 10, 6), Vector3(0, 0.086, 0.104 + 0.02 * nose), m_skin, Vector3.ZERO, Vector3(1.0, 0.85, 1.0))
		_add(_head, _sph(0.0105, -1, 8, 5), Vector3(-0.016, 0.084, 0.097 + 0.012 * nose), m_skin)
		_add(_head, _sph(0.0105, -1, 8, 5), Vector3(0.016, 0.084, 0.097 + 0.012 * nose), m_skin)

		var m_eyew: = _mat("eyew", Color(0.86, 0.84, 0.8), "eye")
		var ih: = absi(hash(str(look["skin"]) + str(look["hair_col"]) + str(look["top"])))
		var m_iris: = _mat("iris", IRIS[ih % IRIS.size()], "eye")
		var m_pupil: = _mat("pupil", Color(0.01, 0.01, 0.01), "eye")
		for sx in [-0.036, 0.036]:
			_add(_head, _sph(0.014, -1, 12, 8), Vector3(sx, 0.135, 0.086), m_eyew, Vector3.ZERO, Vector3(1.2, 0.72, 0.62), true)
			_add(_head, _sph(0.0074, -1, 12, 6), Vector3(sx, 0.1345, 0.0935), m_iris, Vector3.ZERO, Vector3(1, 1, 0.45), true)
			_add(_head, _sph(0.0034, -1, 8, 5), Vector3(sx, 0.1345, 0.097), m_pupil, Vector3.ZERO, Vector3(1, 1, 0.5), true)

			_add(_head, _sph(0.0155, -1, 12, 6), Vector3(sx, 0.1255, 0.0855), m_skin, Vector3.ZERO, Vector3(1.2, 0.45, 0.7), true)

			var lid: = Node3D.new()
			lid.position = Vector3(sx, 0.1485, 0.088)
			lid.scale = Vector3(1, 0.42, 1)
			_head.add_child(lid)
			_add(lid, _sph(0.0172, -1, 12, 6), Vector3(0, -0.0125, 0.001), m_skin, Vector3.ZERO, Vector3(1.22, 0.95, 0.72), true)
			_lids.append(lid)
			var sgn: = -1.0 if sx < 0 else 1.0
			_add(_head, _sph(0.012, -1, 10, 6), Vector3(sx - sgn * 0.008, 0.1535, 0.0925), m_hair, Vector3(0, 0, sgn * -0.1), Vector3(1.5, 0.3, 0.5), true)
			_add(_head, _sph(0.01, -1, 10, 6), Vector3(sx + sgn * 0.011, 0.151, 0.0895), m_hair, Vector3(0, 0, sgn * -0.28), Vector3(1.45, 0.26, 0.45), true)
		var m_lip: = _mat("lip", (look["skin"] as Color).darkened(0.18).lerp(Color(0.62, 0.32, 0.3), 0.18), "skin")
		_add(_head, _sph(0.011, -1, 12, 6), Vector3(0, 0.0625, 0.0955), m_lip, Vector3.ZERO, Vector3(2.0, 0.3, 0.5), true)
		_add(_head, _box(Vector3(0.032, 0.011, 0.004)), Vector3(0, 0.0575, 0.094), _mat("mouth", Color(0.16, 0.04, 0.04)), Vector3.ZERO, Vector3.ONE, true)
		_jaw = Node3D.new()
		_jaw.position = Vector3(0, 0.056, 0.097)
		_head.add_child(_jaw)
		_add(_jaw, _sph(0.0105, -1, 12, 6), Vector3(0, 0.0005, -0.0015), m_lip, Vector3.ZERO, Vector3(1.8, 0.4, 0.55), true)
		if look["mole"]:
			_add(_head, _sph(0.0065, -1, 6, 4), Vector3(-0.04, 0.098, 0.092), m_dark, Vector3.ZERO, Vector3.ONE, true)

		if look["beard"]:
			_add(_head, _sph(0.089, -1, 14, 8), Vector3(0, 0.045, 0.03), m_hair, Vector3.ZERO, Vector3(0.88, 0.72, 0.93))
			_add(_head, _box(Vector3(0.06, 0.014, 0.016)), Vector3(0, 0.07, 0.102), m_hair, Vector3.ZERO, Vector3.ONE, true)
		elif look.get("goatee", false):
			# v0.27.2: keçi sakal + bıyık
			_add(_head, _box(Vector3(0.06, 0.014, 0.016)), Vector3(0, 0.07, 0.102), m_hair, Vector3.ZERO, Vector3.ONE, true)
			_add(_head, _sph(0.018, -1, 10, 6), Vector3(0, 0.034, 0.091), m_hair, Vector3.ZERO, Vector3(1.1, 1.2, 0.55), true)
		elif look.get("mustache", false):
			_add(_head, _box(Vector3(0.068, 0.016, 0.018)), Vector3(0, 0.071, 0.102), m_hair, Vector3.ZERO, Vector3.ONE, true)
			for sgn in [-1.0, 1.0]:
				_add(_head, _box(Vector3(0.014, 0.024, 0.014)), Vector3(sgn * 0.036, 0.06, 0.098), m_hair, Vector3.ZERO, Vector3.ONE, true)
		elif look["stubble"]:
			var sm: = _alpha_mat("stubble", _stubble_tex(), (look["hair_col"] as Color).lerp(look["skin"], 0.25))
			_add(_head, _sph(0.0865, -1, 16, 10), Vector3(0, 0.05, 0.025), sm, Vector3.ZERO, Vector3(0.87, 0.73, 0.93), true)

		match str(look["hair"]):
			"dense_curls":

				var side_fade: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.107, 0.19, 18, 10), Vector3(0, 0.135, -0.005), side_fade, Vector3.ZERO, Vector3(0.95, 1.0, 1.0))
				_add(_head, _sph(0.104, 0.1, 16, 8), Vector3(0, 0.215, -0.006), m_hair, Vector3.ZERO, Vector3(1.08, 0.8, 1.08))
				var curl_rng: = RandomNumberGenerator.new()
				curl_rng.seed = 82741
				for i in 56:
					var angle: = curl_rng.randf() * TAU
					var radius: = sqrt(curl_rng.randf()) * 0.103
					var px: = cos(angle) * radius
					var pz: = sin(angle) * radius - 0.004
					var py: = 0.235 + 0.072 * (1.0 - radius / 0.103) + curl_rng.randf_range(-0.008, 0.012)
					_add(_head, _sph(curl_rng.randf_range(0.024, 0.035), -1, 8, 5), Vector3(px, py, pz), m_hair)
			"fade":
				var fm: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.252, 20, 12), Vector3(0, 0.12, 0), fm, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
				var rng: = RandomNumberGenerator.new()
				rng.seed = int((look["hair_col"] as Color).r * 1000.0) + 7
				for i in 22:
					var ang: = rng.randf() * TAU
					var rad: = sqrt(rng.randf()) * 0.07
					var px: = cos(ang) * rad * 0.9
					var pz: = sin(ang) * rad - 0.005
					var py: = 0.12 + sqrt(maxf(0.0, 0.0145 - px * px - pz * pz)) * 0.98 + 0.005
					_add(_head, _sph(rng.randf_range(0.026, 0.034), -1, 8, 5), Vector3(px, py, pz), m_hair)
			"short":
				_add(_head, _sph(0.11, 0.15, 14, 6), Vector3(0, 0.18, -0.01), m_hair, Vector3.ZERO, Vector3(0.92, 1.0, 1.02))
			"long":
				_add(_head, _sph(0.112, 0.16, 14, 6), Vector3(0, 0.18, -0.012), m_hair, Vector3.ZERO, Vector3(0.94, 1.0, 1.02))
				_add(_head, _box(Vector3(0.2, 0.32, 0.07)), Vector3(0, 0.0, -0.085), m_hair)
				_add(_head, _box(Vector3(0.05, 0.22, 0.08)), Vector3(-0.085, 0.05, -0.02), m_hair)
				_add(_head, _box(Vector3(0.05, 0.22, 0.08)), Vector3(0.085, 0.05, -0.02), m_hair)
			"cap":
				_add(_head, _sph(0.112, 0.13, 14, 6), Vector3(0, 0.2, -0.005), m_acc, Vector3.ZERO, Vector3(0.95, 1.0, 1.05))
				_add(_head, _box(Vector3(0.16, 0.012, 0.11)), Vector3(0, 0.2, 0.135), m_acc, Vector3(0.1, 0, 0))
				if look.get("stubble", false):
					var fm2: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
					_add(_head, _sph(0.106, 0.252, 20, 12), Vector3(0, 0.12, 0), fm2, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
			"kasket":
				_add(_head, _cyl(0.118, 0.112, 0.055, 16), Vector3(0, 0.215, 0.012), m_acc, Vector3(0.12, 0, 0), Vector3(0.95, 1, 1.05))
				_add(_head, _box(Vector3(0.15, 0.012, 0.07)), Vector3(0, 0.2, 0.12), m_acc, Vector3(0.2, 0, 0))
				_add(_head, _sph(0.104, 0.12, 12, 5), Vector3(0, 0.1, -0.03), m_hair, Vector3.ZERO, Vector3(0.9, 1, 0.9))
			"police_cap":
				_add(_head, _cyl(0.125, 0.11, 0.07, 16), Vector3(0, 0.24, 0), m_acc)
				_add(_head, _cyl(0.13, 0.13, 0.012, 16), Vector3(0, 0.275, 0), m_acc)
				_add(_head, _box(Vector3(0.15, 0.01, 0.07)), Vector3(0, 0.21, 0.12), m_dark, Vector3(0.2, 0, 0))
				_add(_head, _box(Vector3(0.03, 0.03, 0.01)), Vector3(0, 0.245, 0.122), m_metal, Vector3.ZERO, Vector3.ONE, true)
			"helmet":

				_add(_head, _sph(0.135, 0.2, 16, 8), Vector3(0, 0.16, -0.01), m_acc, Vector3.ZERO, Vector3(0.95, 1.0, 1.05))
				_add(_head, _cyl(0.137, 0.137, 0.03, 16), Vector3(0, 0.12, -0.01), m_dark, Vector3.ZERO, Vector3(0.95, 1, 1.05))
				var m_visor: = _mat("visor", Color(0.55, 0.65, 0.75, 0.35), "glass")
				_add(_head, _box(Vector3(0.22, 0.14, 0.012)), Vector3(0, 0.12, 0.135), m_visor, Vector3(-0.15, 0, 0))
				_add(_head, _box(Vector3(0.04, 0.025, 0.01)), Vector3(0, 0.2, 0.13), m_white, Vector3(-0.3, 0, 0), Vector3.ONE, true)
			"scarf":
				_add(_head, _sph(0.13, 0.29, 16, 9), Vector3(0, 0.12, -0.045), m_acc)
				_add(_head, _cyl(0.1, 0.13, 0.12, 14), Vector3(0, -0.01, -0.02), m_acc, Vector3.ZERO, Vector3(1, 1, 0.9))
			# --- v0.27.2: yeni saç modelleri
			"buzz":
				var bzm: = _mat("buzz", (look["hair_col"] as Color).lerp(look["skin"], 0.35), "hair")
				_add(_head, _sph(0.106, 0.15, 14, 6), Vector3(0, 0.165, -0.012), bzm, Vector3.ZERO, Vector3(0.93, 0.95, 1.02))
			"undercut":
				var uf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.252, 20, 12), Vector3(0, 0.12, 0), uf, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
				_add(_head, _sph(0.085, 0.2, 14, 8), Vector3(0.012, 0.215, 0.005), m_hair, Vector3(0, 0, -0.18), Vector3(1.05, 0.55, 1.15))
				_add(_head, _sph(0.04, -1, 10, 6), Vector3(0.045, 0.235, 0.06), m_hair, Vector3(0, 0, -0.4), Vector3(1.6, 0.6, 1.1))
			"pompadour":
				var pf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.252, 20, 12), Vector3(0, 0.12, 0), pf, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
				_add(_head, _sph(0.082, 0.22, 14, 8), Vector3(0, 0.22, -0.01), m_hair, Vector3.ZERO, Vector3(1.0, 0.6, 1.15))
				_add(_head, _sph(0.042, -1, 12, 8), Vector3(0, 0.232, 0.06), m_hair, Vector3(-0.3, 0, 0), Vector3(1.7, 0.75, 1.1))
			"slick":
				_add(_head, _sph(0.111, 0.16, 16, 8), Vector3(0, 0.175, -0.012), m_hair, Vector3.ZERO, Vector3(0.93, 0.92, 1.05))
				_add(_head, _sph(0.1, 0.2, 14, 6), Vector3(0, 0.17, -0.03), m_hair, Vector3(0.25, 0, 0), Vector3(0.95, 0.9, 1.05))
			"mohawk":
				var mf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.2, 18, 10), Vector3(0, 0.12, 0), mf, Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
				for k in 6:
					_add(_head, _box(Vector3(0.034, 0.08 + (0.025 if k in [2, 3] else 0.0), 0.036)), Vector3(0, 0.275 - absf(k - 2.5) * 0.012, 0.075 - k * 0.034), m_hair, Vector3(-0.25 + k * 0.1, 0, 0))
			"topuz":
				_add(_head, _sph(0.11, 0.16, 14, 6), Vector3(0, 0.18, -0.012), m_hair, Vector3.ZERO, Vector3(0.93, 1.0, 1.02))
				_add(_head, _sph(0.042, -1, 12, 8), Vector3(0, 0.24, -0.09), m_hair)
			"afro":
				_add(_head, _sph(0.145, -1, 18, 12), Vector3(0, 0.235, -0.04), m_hair, Vector3.ZERO, Vector3(1.0, 0.78, 0.95))
			"kivircik":
				var kf: = _alpha_mat("fade", _fade_tex(), look["hair_col"])
				_add(_head, _sph(0.106, 0.2, 18, 10), Vector3(0, 0.125, 0), kf, Vector3.ZERO, Vector3(0.92, 1.0, 1.0))
				var kr: = RandomNumberGenerator.new()
				kr.seed = 5150
				for i in 34:
					var a2: = kr.randf() * TAU
					var r2: = sqrt(kr.randf()) * 0.085
					_add(_head, _sph(kr.randf_range(0.022, 0.03), -1, 8, 5), Vector3(cos(a2) * r2, 0.215 + 0.04 * (1.0 - r2 / 0.085), sin(a2) * r2 - 0.005), m_hair)
			_:
				pass
	if false and look.get("portrait_sanayi", false):
		_build_sanayi_portrait()
	_flush()
	if weapon_id != "":
		var w: = weapon_id
		weapon_id = ""
		set_weapon(w)

func _build_uzi_head() -> void :
	var skin: = _mat("uzi_skin", look["skin"], "skin")
	var recess: = _mat("uzi_recess", (look["skin"] as Color).darkened(0.32))
	var hair: = _mat("uzi_hair", Color(0.055, 0.041, 0.033))
	hair = hair.duplicate()
	hair.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add_uzi_head_surface()
	_jaw = null
	for side in [-1.0, 1.0]:

		_add(_head, _sph(0.026, -1, 24, 16), Vector3(side * 0.096, 0.125 + side * 0.001, -0.012), skin, Vector3(0, 0, side * 0.12), Vector3(0.4, 1.0, 0.53))
		_add(_head, _sph(0.014, -1, 20, 12), Vector3(side * 0.101, 0.126, -0.001), recess, Vector3.ZERO, Vector3(0.2, 0.88, 0.3), true)
		_add(_head, _sph(0.008, -1, 16, 10), Vector3(side * 0.099, 0.11, 0.001), skin, Vector3.ZERO, Vector3(0.44, 0.9, 0.5), true)

	var strands: = SurfaceTool.new()
	strands.begin(Mesh.PRIMITIVE_TRIANGLES)
	strands.set_material(hair)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 215042
	for n in 1800:
		var theta: = rng.randf_range(0.04, 1.39)
		var phi: = rng.randf_range( - PI, PI)
		var center: = Vector3(0.091 * sin(theta) * sin(phi), 0.174 + 0.086 * cos(theta), 0.083 * sin(theta) * cos(phi))
		var normal: = Vector3(center.x / 0.091, (center.y - 0.174) / 0.086, center.z / 0.083).normalized()
		var tangent: = normal.cross(Vector3.UP).normalized()
		if tangent.length() < 0.1:
			tangent = Vector3.RIGHT
		var bitangent: = normal.cross(tangent).normalized()
		var radius: = rng.randf_range(0.0015, 0.003)
		var phase: = rng.randf_range(0, TAU)
		var points: Array[Vector3] = []
		for k in 9:
			var t: = float(k) / 8.0
			var aa: = phase + t * 4.7
			points.append(center + tangent * cos(aa) * radius + bitangent * sin(aa) * radius + normal * (0.003 + sin(t * PI) * 0.002))
		for k in 8:
			var direction: = (points[k + 1] - points[k]).normalized()
			var axis: = direction.cross(normal).normalized() * 0.00035
			for v in [points[k] - axis, points[k] + axis, points[k + 1] - axis, points[k + 1] - axis, points[k] + axis, points[k + 1] + axis]:
				strands.set_normal(normal)
				strands.add_vertex(v)
	var curls: = MeshInstance3D.new()
	curls.name = "FineCurlyHair"
	curls.mesh = strands.commit()
	curls.visibility_range_end = 24.0
	_head.add_child(curls)

func _uzi_head_vertex(st: SurfaceTool, ring: Array, angle: float) -> void :
	var yy: float = ring[0]
	var rx: float = ring[1]
	var rz: float = ring[2]
	var center_z: float = ring[3] if ring.size() > 3 else 0.0
	var x: = rx * sin(angle)
	x += 0.0016 * exp( - pow((yy - 0.1) / 0.06, 2.0)) * maxf(0.0, cos(angle))
	var cs: = cos(angle)
	var z: = rz * cs + center_z - 0.004
	if cs > 0:
		var front: = smoothstep(0.2, 0.8, cs)
		var bridge: = exp( - pow(x / 0.01, 2.0) - pow((yy - 0.121) / 0.033, 2.0))
		var tip: = exp( - pow(x / 0.017, 2.0) - pow((yy - 0.092) / 0.014, 2.0))
		var wings: = exp( - pow((absf(x) - 0.014) / 0.007, 2.0) - pow((yy - 0.086) / 0.007, 2.0))
		var socket: = exp( - pow((absf(x) - 0.037) / 0.02, 2.0) - pow((yy - 0.14) / 0.011, 2.0))
		var brow: = exp( - pow((absf(x) - 0.037) / 0.027, 2.0) - pow((yy - 0.158) / 0.008, 2.0))
		var cheek: = exp( - pow((absf(x) - 0.063) / 0.021, 2.0) - pow((yy - 0.115) / 0.024, 2.0))
		var lip_width: = exp( - pow(x / 0.025, 4.0))
		var upper: = lip_width * exp( - pow((yy - 0.062) / 0.0045, 2.0))
		var lower: = lip_width * exp( - pow((yy - 0.051) / 0.005, 2.0))
		var seam: = lip_width * exp( - pow((yy - 0.057) / 0.0015, 2.0))
		var chin: = exp( - pow(x / 0.03, 2.0) - pow((yy - 0.022) / 0.015, 2.0))
		var face_side: = 1.0 + signf(x) * 0.035
		z += front * (bridge * 0.012 + tip * 0.02 + wings * 0.01 - socket * 0.006 * face_side + brow * 0.005 * face_side + cheek * 0.005 * face_side + upper * 0.008 + lower * 0.01 - seam * 0.002 + chin * 0.006)
	st.set_uv(Vector2((angle + PI) / TAU, (0.275 - yy) / 0.35))
	st.add_vertex(Vector3(x, yy, z))

func _uzi_smooth(a: float, b: float, c: float, d: float, t: float) -> float:
	var t2: = t * t
	var t3: = t2 * t
	return 0.5 * (2.0 * b + ( - a + c) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t2 + ( - a + 3.0 * b - 3.0 * c + d) * t3)

func _add_uzi_head_surface() -> void :
	var shader: = Shader.new()
	shader.code = "shader_type spatial;\r\nrender_mode cull_disabled;\r\nuniform vec4 skin_color : source_color;\r\nuniform vec4 hair_color : source_color;\r\nuniform sampler2D face_albedo : source_color, filter_linear_mipmap, repeat_disable;\r\nvarying vec3 p;\r\nvoid vertex() { p = VERTEX; }\r\nfloat span(float v,float a,float b,float c,float d) { return mix(c,d,smoothstep(a,b,v)); }\r\nvoid fragment() {\r\n float y=p.y; float v=0.0;\r\n if(y>0.193) { v=mix(0.13,0.0,clamp((y-0.193)/0.068,0.0,1.0)); }\r\n else if(y>0.163) { v=mix(0.25,0.13,(y-0.163)/0.030); }\r\n else if(y>0.140) { v=mix(0.338,0.25,(y-0.140)/0.023); }\r\n else if(y>0.092) { v=mix(0.50,0.338,(y-0.092)/0.048); }\r\n else if(y>0.056) { v=mix(0.65,0.50,(y-0.056)/0.036); }\r\n else if(y>0.010) { v=mix(0.86,0.65,(y-0.010)/0.046); }\r\n else { v=mix(1.0,0.86,clamp((y+0.075)/0.085,0.0,1.0)); }\r\n vec2 uv=vec2(0.5+p.x/mix(0.14,0.264,smoothstep(-0.005,0.015,y)),v);\r\n vec3 detail=texture(face_albedo,uv).rgb;\r\n float front=smoothstep(-0.015,0.040,p.z)*(1.0-smoothstep(0.083,0.105,abs(p.x)));\r\n float side_beard=(1.0-smoothstep(0.09,0.13,y))*smoothstep(-0.01,0.02,y);\r\n vec3 base=mix(skin_color.rgb,hair_color.rgb,side_beard*0.88);\r\n float scalp=smoothstep(0.168,0.195,y);\r\n base=mix(base,hair_color.rgb,scalp);\r\n ALBEDO=mix(base,detail,front);\r\n ROUGHNESS=mix(0.80,0.61,front); SPECULAR=0.22;\r\n}"


























	var material: = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("skin_color", look["skin"])
	material.set_shader_parameter("face_albedo", null)
	material.set_shader_parameter("hair_color", look["hair_col"])
	var rings: = [
		[-0.075, 0.052, 0.048, -0.017], [-0.025, 0.052, 0.05, -0.017], 
		[-0.005, 0.052, 0.06, -0.01], [0.01, 0.058, 0.072, 0.0], 
		[0.03, 0.068, 0.078, 0.0], [0.055, 0.08, 0.078], 
		[0.08, 0.085, 0.081], [0.105, 0.091, 0.085], [0.125, 0.094, 0.088], 
		[0.145, 0.093, 0.09], [0.17, 0.092, 0.087], [0.195, 0.09, 0.082], 
		[0.22, 0.079, 0.073], [0.24, 0.06, 0.057], [0.255, 0.033, 0.034], 
		[0.261, 0.005, 0.006]
	]
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	var smooth_rings: Array = []
	for i in rings.size() - 1:
		var previous: Array = rings[maxi(0, i - 1)]
		var current: Array = rings[i]
		var following: Array = rings[i + 1]
		var after: Array = rings[mini(rings.size() - 1, i + 2)]
		for step in 10:
			var t: = float(step) / 10.0
			var sy: = lerpf(float(current[0]), float(following[0]), t)
			var sr: = maxf(0.005, _uzi_smooth(float(previous[1]), float(current[1]), float(following[1]), float(after[1]), t))
			var sz: = maxf(0.005, _uzi_smooth(float(previous[2]), float(current[2]), float(following[2]), float(after[2]), t))
			var so: = _uzi_smooth(float(previous[3]) if previous.size() > 3 else 0.0, 
				float(current[3]) if current.size() > 3 else 0.0, 
				float(following[3]) if following.size() > 3 else 0.0, 
				float(after[3]) if after.size() > 3 else 0.0, t)
			smooth_rings.append([sy, sr, sz, so])
	smooth_rings.append(rings[-1])
	for row in smooth_rings.size() - 1:
		for col in 128:
			var a0: = - PI + float(col) * TAU / 128.0
			var a1: = - PI + float(col + 1) * TAU / 128.0
			_uzi_head_vertex(st, smooth_rings[row], a0)
			_uzi_head_vertex(st, smooth_rings[row + 1], a0)
			_uzi_head_vertex(st, smooth_rings[row], a1)
			_uzi_head_vertex(st, smooth_rings[row], a1)
			_uzi_head_vertex(st, smooth_rings[row + 1], a0)
			_uzi_head_vertex(st, smooth_rings[row + 1], a1)
	st.generate_normals()
	_uzi_face = MeshInstance3D.new()
	_uzi_face.mesh = st.commit()
	_uzi_face.visibility_range_end = FAR_RANGE
	_head.add_child(_uzi_face)

func _build_sanayi_portrait() -> void :


	var ink: = _mat("portrait_ink", Color(0.12, 0.15, 0.16), "cloth")
	for sx in [-1.0, 1.0]:
		var sh: = _sh_l if sx < 0.0 else _sh_r
		var el: = _el_l if sx < 0.0 else _el_r
		for i in 5:
			_add(sh, _sph(0.012, -1, 8, 5), Vector3(sx * 0.036, -0.19 - float(i) * 0.021, 0.032), ink, Vector3.ZERO, Vector3(0.5, 0.8, 0.16), true)
		for i in 7:
			var yy: = -0.035 - float(i) * 0.028
			_add(el, _box(Vector3(0.022, 0.009, 0.003)), Vector3(sx * 0.022, yy, 0.035), ink, Vector3(0, 0, sx * (0.2 if i % 2 == 0 else -0.23)), Vector3.ONE, true)


func set_weapon(id: String) -> void :
	if id == weapon_id or hand_r == null:
		return
	weapon_id = id
	for c in hand_r.get_children():
		hand_r.remove_child(c)
		c.queue_free()
	muzzle = null
	var muz: = Vector3.INF
	var wm: Dictionary = WeaponModels.get_model(id)
	if not wm.is_empty():
		var mi: = MeshInstance3D.new()
		mi.mesh = wm["mesh"]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 45.0
		if wm["frame"] == "gun":

			var xf: = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.01, 0.0))
			mi.transform = xf
			if wm["muzzle"] != Vector3.INF:
				muz = xf * (wm["muzzle"] as Vector3)
		hand_r.add_child(mi)
	if muz != Vector3.INF:
		muzzle = Marker3D.new()
		muzzle.position = muz
		hand_r.add_child(muzzle)


func muzzle_pos() -> Vector3:
	if muzzle != null and is_instance_valid(muzzle) and muzzle.is_inside_tree():
		return muzzle.global_position
	return global_position + Vector3(0, 1.4, 0) + global_transform.basis.z * 0.5

func set_colors(p_top: Color, p_bottom: Color, p_hair: Color) -> void :
	apply_outfit({"top": p_top, "bottom": p_bottom, "hair_col": p_hair})


func set_pose(p: String, dur: float = -1.0) -> void :
	pose = p
	_pose_t = dur
	if p == "phone" or _phone_prop != null:
		_show_phone(p == "phone")


var _phone_prop: MeshInstance3D = null
func _show_phone(on: bool) -> void :
	if hand_r == null:
		return
	if _phone_prop == null:
		if not on:
			return
		_phone_prop = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(0.075, 0.15, 0.012)
		_phone_prop.mesh = bm
		var m: = StandardMaterial3D.new()
		m.albedo_color = Color(0.05, 0.05, 0.06)
		m.metallic = 0.4
		m.roughness = 0.3
		m.emission_enabled = true
		m.emission = Color(0.2, 0.35, 0.6)
		m.emission_energy_multiplier = 0.4
		_phone_prop.material_override = m
		_phone_prop.position = Vector3(0, -0.06, 0.03)
		_phone_prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hand_r.add_child(_phone_prop)
	_phone_prop.visible = on


func play_action(a: String, dur: float, start_u: float = 0.0, mirror: bool = false) -> void :
	if not ACTIONS.has(a):
		return
	_act = a
	_act_dur = maxf(0.05, dur)
	_act_t = start_u * _act_dur
	_act_mirror = mirror

func action() -> String:
	return _act


func play_hit(from_dir: Vector3, heavy: bool) -> void :
	if knocked:
		return
	var local: = global_transform.basis.inverse() * from_dir
	var side: = local.x
	var a: = "hit_head" if (heavy or randf() < 0.45) else "hit_body"
	if absf(side) > 0.6 and randf() < 0.5:
		a = "hit_side"
	play_action(a, 0.42 if not heavy else 0.6, 0.0, side < 0.0)

func look_at_point(p: Variant) -> void :
	_look_target = p


func _animate_face(delta: float) -> void :
	_blink_t -= delta
	if _blink_t <= 0.0:
		_blink_t = randf_range(2.0, 5.5)
		_blink = 0.14
	var closed: = knocked
	if _blink > 0.0:
		_blink -= delta
		closed = true
	for lid in _lids:
		var n3: Node3D = lid
		n3.scale.y = lerpf(n3.scale.y, 1.0 if closed else 0.42, minf(1.0, delta * 30.0))
	if _jaw:
		var open: = 0.0
		if _talk_t > 0.0:
			_talk_t -= delta
			open = absf(sin(Time.get_ticks_msec() * 0.019)) * 0.009 + absf(sin(Time.get_ticks_msec() * 0.031)) * 0.004
		_jaw.position.y = lerpf(_jaw.position.y, 0.056 - open, minf(1.0, delta * 20.0))


var _imp: MeshInstance3D = null
var _imp_on: = false
var imp_frozen: = false
static var _imp_frame: = -1
static var _imp_budget: = 0


func can_impostor() -> bool:
	return not knocked and not crouch and _act == "" and pose in ["", "talk", "phone", "point", "guard", "whistle"]



func use_impostor(on: bool) -> void :
	if on == _imp_on:
		return
	if on and _imp == null:
		var f: = Engine.get_process_frames()
		if f != _imp_frame:
			_imp_frame = f
			_imp_budget = 0
		if _imp_budget >= 6:
			return
		_imp_budget += 1
		_build_impostor()
		if _imp == null:
			return
	_imp_on = on
	for mi in _base_meshes:
		if is_instance_valid(mi):
			(mi as MeshInstance3D).visibility_range_end = IMP_RANGE if on else FAR_RANGE
	if _imp != null:
		_imp.visible = on


func prebuild_impostor() -> void :
	if _imp == null and can_impostor():
		_build_impostor()

func _build_impostor() -> void :
	var sts: = {}
	var order: Array = []
	for mi in _base_meshes:
		if not is_instance_valid(mi) or (mi as MeshInstance3D).mesh == null:
			continue
		var xf: = Transform3D.IDENTITY
		var n: Node = mi
		while n != null and n != self:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		if n == null:
			return
		var m: Mesh = (mi as MeshInstance3D).mesh
		for si in m.get_surface_count():
			var mat: Material = m.surface_get_material(si)
			if not sts.has(mat):
				var st: = SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				sts[mat] = st
				order.append(mat)
			(sts[mat] as SurfaceTool).append_from(m, si, xf)
	if order.is_empty():
		return
	var am: = ArrayMesh.new()
	for mat in order:
		(sts[mat] as SurfaceTool).commit(am)
		am.surface_set_material(am.get_surface_count() - 1, mat)
	_imp = MeshInstance3D.new()
	_imp.mesh = am
	_imp.visibility_range_begin = IMP_RANGE
	_imp.visibility_range_end = FAR_RANGE
	_imp.visibility_range_end_margin = 10.0
	_imp.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	_imp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_imp.visible = false
	add_child(_imp)


func set_shadows(on: bool) -> void :
	if on == _shadows:
		return
	_shadows = on
	for mi in _base_meshes:
		if is_instance_valid(mi):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func talk(dur: float) -> void :
	_talk_t = maxf(_talk_t, dur)

func set_knocked(v: bool) -> void :
	knocked = v

func _approach(n: Node3D, target: Vector3, k: float) -> void :
	n.rotation = n.rotation.lerp(target, k)

var bed_lift: = 0.36
var bed_head_tilt: = 0.4
var bed_head_turn: = 0.0


func animate(speed: float, delta: float, airborne: bool = false) -> void :
	if _hip_l == null:
		return
	if _pose_t > 0.0:
		_pose_t -= delta
		if _pose_t <= 0.0:
			pose = ""
	var k: = minf(1.0, delta * 14.0)
	_animate_face(delta)
	if pose == "bed":

		rotation.x = lerpf(rotation.x, - PI * 0.5, minf(1.0, delta * 7.0))
		position.y = lerpf(position.y, bed_lift, minf(1.0, delta * 7.0))
		_approach(_sh_l, Vector3(0.05, 0, -0.12), k)
		_approach(_sh_r, Vector3(0.05, 0, 0.12), k)
		_approach(_kn_l, Vector3.ZERO, k)
		_approach(_kn_r, Vector3.ZERO, k)
		if _hip_l:
			_approach(_hip_l, Vector3.ZERO, k)
			_approach(_hip_r, Vector3.ZERO, k)
		if _head:
			_head.rotation.x = lerpf(_head.rotation.x, bed_head_tilt, k)
			_head.rotation.y = lerpf(_head.rotation.y, bed_head_turn, k)
		return
	if knocked or pose == "down":
		rotation.x = lerpf(rotation.x, - PI * 0.5, minf(1.0, delta * 7.0))
		position.y = lerpf(position.y, 0.17, minf(1.0, delta * 7.0))
		_approach(_sh_l, Vector3(-0.3, 0, -0.6), k)
		_approach(_sh_r, Vector3(-0.3, 0, 0.6), k)
		_approach(_kn_l, Vector3(0.6, 0, 0), k)
		_approach(_kn_r, Vector3(0.2, 0, 0), k)
		return
	rotation.x = lerpf(rotation.x, 0.0, minf(1.0, delta * 6.0))


	var hs: float = scale.y
	var seat: = (0.46 - 0.93 * hs) if pose in ["sit", "sit_hold"] else (-0.52 * hs if crouch and cover_crouch else (-0.3 * hs if crouch else ((0.31 - 0.93 * hs) if pose == "floor" else 0.0)))
	_seat_drop = lerpf(_seat_drop, seat, k)
	position.y = lerpf(position.y, _seat_drop, minf(1.0, delta * 6.0))
	if _look_target != null and _head:
		var to: Vector3 = _look_target - global_position
		var ang: = wrapf(atan2(to.x, to.z) - global_rotation.y, - PI, PI)
		_head.rotation.y = lerpf(_head.rotation.y, clampf(ang, -1.1, 1.1), minf(1.0, delta * 6.0))
	elif _head:

		_glance_t -= delta
		if _glance_t <= 0.0:
			_glance_t = randf_range(2.5, 7.0)
			_glance = Vector2(randf_range(-0.7, 0.7), randf_range(-0.12, 0.1)) if randf() < 0.6 else Vector2.ZERO
		var g: = _glance if speed < 2.5 else Vector2(_glance.x * 0.3, 0.0)
		_head.rotation.y = lerpf(_head.rotation.y, g.x, minf(1.0, delta * 2.5))
		_head.rotation.x = lerpf(_head.rotation.x, g.y, minf(1.0, delta * 2.5))

	var amp: = clampf(speed / 5.0, 0.0, 1.0) * 0.7
	_phase += delta * (4.0 + speed * 1.6)
	var s: = sin(_phase) * amp
	var c: = cos(_phase) * amp

	var hl: = Vector3(s, 0, 0)
	var hr: = Vector3( - s, 0, 0)
	var kl: = Vector3(maxf(0.0, s) * 1.3 + maxf(0.0, - c) * 0.5 + 0.04, 0, 0)
	var kr: = Vector3(maxf(0.0, - s) * 1.3 + maxf(0.0, c) * 0.5 + 0.04, 0, 0)
	var sl: = Vector3( - s * 0.9, 0, -0.07)
	var sr: = Vector3(s * 0.9, 0, 0.07)
	var el: = Vector3(-0.18 - amp * 0.6, 0, 0)
	var er: = Vector3(-0.18 - amp * 0.6, 0, 0)
	var run: = clampf((speed - 3.5) / 3.0, 0.0, 1.0)
	var torso: = Vector3(_base_hunch + amp * 0.08 + run * 0.18, s * 0.12, - c * 0.03 * amp)
	if run > 0.0:
		el = Vector3(-0.18 - amp * 0.6 - run * 0.9, 0, 0)
		er = el
		sl.x *= 1.0 + run * 0.4
		sr.x *= 1.0 + run * 0.4

	if amp < 0.02 and pose in ["", "talk"] and not crouch:
		_idle_t += delta
		var shift: = sin(_idle_t * 0.32)
		hl.z = shift * 0.035
		hr.z = shift * 0.035
		kl.x += maxf(0.0, shift) * 0.14
		kr.x += maxf(0.0, - shift) * 0.14
		torso.z -= shift * 0.03
		var sway: = sin(_idle_t * 0.9) * 0.03
		sl.x += sway
		sr.x -= sway
	else:
		_idle_t = 0.0
	if airborne:
		hl = Vector3(-0.6, 0, 0);hr = Vector3(0.25, 0, 0)
		kl = Vector3(0.9, 0, 0);kr = Vector3(0.4, 0, 0)
		sl = Vector3(-1.2, 0, -0.3);sr = Vector3(-1.2, 0, 0.3)
	if crouch and pose in ["", "talk"]:
		hl = Vector3(-0.85 + s * 0.6, 0, 0);hr = Vector3(-0.85 - s * 0.6, 0, 0)
		kl = Vector3(1.55 + maxf(0.0, s) * 0.4, 0, 0);kr = Vector3(1.55 + maxf(0.0, - s) * 0.4, 0, 0)
		torso = Vector3(0.38, 0, 0)
		sl = Vector3(-0.5, 0, -0.15);sr = Vector3(-0.5, 0, 0.15)
		el = Vector3(-1.1, 0, 0);er = Vector3(-1.1, 0, 0)
	if crouch and cover_crouch:

		hl = Vector3(-1.18, 0.06, -0.1);hr = Vector3(-1.08, -0.08, 0.1)
		kl = Vector3(2.15, 0, 0);kr = Vector3(2.0, 0, 0)
		torso = Vector3(0.48, 0.08, 0)
		sl = Vector3(-0.95, 0, -0.15);sr = Vector3(-0.8, 0, 0.12)
		el = Vector3(-1.65, 0, 0);er = Vector3(-1.5, 0, 0)
	match pose:
		"stab":
			sr = Vector3(-1.45, 0, -0.05);er = Vector3(-0.35, 0, 0)
			sl = Vector3(-0.9, 0, -0.3);el = Vector3(-1.7, 0, 0)
			torso = Vector3(0.22, -0.3, 0)
			hl = Vector3(-0.35, 0, 0);kl = Vector3(0.35, 0, 0)
		"swing_up":
			sr = Vector3(-2.6, 0, 0.6);er = Vector3(-1.0, 0, 0)
			sl = Vector3(-2.2, 0, -0.2);el = Vector3(-1.4, 0, 0)
			torso = Vector3(-0.05, 0.6, 0)
		"swing":
			sr = Vector3(-1.4, 0, -0.9);er = Vector3(-0.2, 0, 0)
			sl = Vector3(-1.2, 0, -0.6);el = Vector3(-0.6, 0, 0)
			torso = Vector3(0.15, -0.7, 0)
		"aim":
			sr = Vector3(-1.5, 0, -0.05);er = Vector3(0, 0, 0)
			sl = Vector3(-1.45, 0, 0.35);el = Vector3(-0.3, 0, 0)
			torso = Vector3(0.04, 0.12, 0)
		"aim2":

			sr = Vector3(-1.2, 0, 0.35);er = Vector3(-1.25, 0, 0)
			sl = Vector3(-1.5, 0, 0.55);el = Vector3(-0.25, 0, 0)
			torso = Vector3(0.06, 0.35, 0)
		"whistle":
			sr = Vector3(-0.9, 0, 0.2);er = Vector3(-2.6, 0, 0)
		"windup":
			sr = Vector3(-0.9, 0, 0.5);er = Vector3(-2.2, 0, 0)
			sl = Vector3(-1.1, 0, -0.2);el = Vector3(-1.9, 0, 0)
			torso = Vector3(0.05, 0.45, 0)
			kl = Vector3(0.25, 0, 0);kr = Vector3(0.25, 0, 0)
		"punch":
			sr = Vector3(-1.55, 0, -0.1);er = Vector3(-0.1, 0, 0)
			sl = Vector3(-1.1, 0, -0.2);el = Vector3(-1.9, 0, 0)
			torso = Vector3(0.15, -0.35, 0)
			hl = Vector3(-0.3, 0, 0);kl = Vector3(0.3, 0, 0)
		"punch_l":
			sl = Vector3(-1.55, 0, 0.1);el = Vector3(-0.1, 0, 0)
			sr = Vector3(-1.1, 0, 0.2);er = Vector3(-1.9, 0, 0)
			torso = Vector3(0.15, 0.35, 0)
			hr = Vector3(-0.3, 0, 0);kr = Vector3(0.3, 0, 0)
		"block", "guard":
			sl = Vector3(-1.3, 0, 0.25);el = Vector3(-2.3, 0, 0)
			sr = Vector3(-1.3, 0, -0.25);er = Vector3(-2.3, 0, 0)
			torso = Vector3(0.12 if pose == "block" else 0.05, 0, 0)
			kl = Vector3(0.25, 0, 0);kr = Vector3(0.25, 0, 0)
		"stagger":
			torso = Vector3(-0.38, 0.2, 0)
			sl = Vector3(0.4, 0, -0.5);sr = Vector3(0.4, 0, 0.5)
			kl = Vector3(0.35, 0, 0)
		"phone":
			sr = Vector3(-0.6, 0, 0.25);er = Vector3(-2.5, 0, 0)
		"talk":
			var g: = sin(Time.get_ticks_msec() * 0.006)
			sr = Vector3(-0.5 - g * 0.25, 0, 0.15);er = Vector3(-1.2 + g * 0.3, 0, 0)
		"point":
			sr = Vector3(-1.45, 0, 0.0);er = Vector3(0, 0, 0)
		"cower":
			torso = Vector3(0.5, 0, 0)
			sl = Vector3(-2.0, 0, 0.3);el = Vector3(-1.8, 0, 0)
			sr = Vector3(-2.0, 0, -0.3);er = Vector3(-1.8, 0, 0)
			hl = Vector3(-0.4, 0, 0);hr = Vector3(-0.4, 0, 0)
			kl = Vector3(0.8, 0, 0);kr = Vector3(0.8, 0, 0)
		"sit":
			hl = Vector3(-1.5, 0, 0);hr = Vector3(-1.5, 0, 0)
			kl = Vector3(1.5, 0, 0);kr = Vector3(1.5, 0, 0)
			sl = Vector3(-0.35, 0, -0.05);sr = Vector3(-0.35, 0, 0.05)
			el = Vector3(-0.9, 0, 0);er = Vector3(-0.9, 0, 0)
			torso = Vector3(-0.05, 0, 0)
		"hands_up":
			sl = Vector3(-2.9, 0, -0.2);sr = Vector3(-2.9, 0, 0.2)
			el = Vector3(-0.2, 0, 0);er = Vector3(-0.2, 0, 0)
		"cook":

			var w: = sin(Time.get_ticks_msec() * 0.004)
			sl = Vector3(-0.75 - w * 0.08, 0, -0.1);el = Vector3(-1.05, 0, 0)
			sr = Vector3(-0.8 + w * 0.12, 0, 0.1);er = Vector3(-1.0 - w * 0.15, 0, 0)
			torso = Vector3(0.18, 0, 0)
		"sit_hold":

			hl = Vector3(-1.5, 0, 0);hr = Vector3(-1.5, 0, 0)
			kl = Vector3(1.5, 0, 0);kr = Vector3(1.5, 0, 0)
			sl = Vector3(-0.55, 0, 0.12);sr = Vector3(-0.55, 0, -0.12)
			el = Vector3(-1.5, 0, 0);er = Vector3(-1.5, 0, 0)
			torso = Vector3(0.08, 0, 0)
		"floor":

			hl = Vector3(-1.45, 0, -0.5);hr = Vector3(-1.45, 0, 0.5)
			kl = Vector3(2.2, 0, 0);kr = Vector3(2.2, 0, 0)
			sl = Vector3(-0.6, 0, 0.1);sr = Vector3(-0.6, 0, -0.1)
			el = Vector3(-1.2, 0, 0);er = Vector3(-1.2, 0, 0)
			torso = Vector3(0.2, 0, 0)

	if pose in ["aim", "aim2"]:
		sr.x -= aim_pitch
		sl.x -= aim_pitch
	var lunge: = 0.0
	var head_rx: = 0.0
	var head_ry: = 0.0
	if _act != "":
		_act_t += delta
		var u: = _act_t / _act_dur
		if u >= 1.0:
			_act = ""
		else:
			var j: = {"sl": sl, "sr": sr, "el": el, "er": er, "hl": hl, "hr": hr, "kl": kl, "kr": kr, "torso": torso, 
				"lunge": 0.0, "head": Vector3.ZERO}
			var r: = _sample_action(_act, u, j)
			sl = r["sl"];sr = r["sr"];el = r["el"];er = r["er"]
			hl = r["hl"];hr = r["hr"];kl = r["kl"];kr = r["kr"];torso = r["torso"]
			lunge = r["lunge"]
			head_rx = (r["head"] as Vector3).x
			head_ry = (r["head"] as Vector3).y
			k = minf(1.0, delta * 30.0)
	_torso.position.z = lerpf(_torso.position.z, lunge, minf(1.0, delta * 22.0))
	if _head and (_act != "" and (head_rx != 0.0 or head_ry != 0.0)):
		_head.rotation.x = lerpf(_head.rotation.x, head_rx, minf(1.0, delta * 30.0))
		_head.rotation.y = lerpf(_head.rotation.y, head_ry, minf(1.0, delta * 30.0))
	_approach(_hip_l, hl, k)
	_approach(_hip_r, hr, k)
	_approach(_kn_l, kl, k)
	_approach(_kn_r, kr, k)
	_approach(_sh_l, sl, k)
	_approach(_sh_r, sr, k)
	_approach(_el_l, el, k)
	_approach(_el_r, er, k)
	_approach(_torso, torso, k)

	if _an_l:
		var al: = Vector3( - (_hip_l.rotation.x + _kn_l.rotation.x) * 0.9 + maxf(0.0, - s) * 0.35, 0, 0)
		var ar: = Vector3( - (_hip_r.rotation.x + _kn_r.rotation.x) * 0.9 + maxf(0.0, s) * 0.35, 0, 0)
		_approach(_an_l, al, k)
		_approach(_an_r, ar, k)

	_breath += delta * (1.5 + amp * 2.5 + run * 2.0)
	var br: = sin(_breath)
	_sh_l.position.y = _sh_base_y + br * 0.005
	_sh_r.position.y = _sh_base_y + br * 0.005
	var bob: = absf(cos(_phase)) * 0.035 * amp
	if amp < 0.02:
		bob = br * 0.004
	_torso.position.y = 0.98 + bob




func _sample_action(a: String, u: float, base: Dictionary) -> Dictionary:
	var keys: Array = ACTIONS[a]
	var i: = 0
	while i < keys.size() - 2 and u > float(keys[i + 1][0]):
		i += 1
	var k0: Array = keys[i]
	var k1: Array = keys[i + 1]
	var span: float = maxf(0.0001, float(k1[0]) - float(k0[0]))
	var f: = clampf((u - float(k0[0])) / span, 0.0, 1.0)
	f = f * f * (3.0 - 2.0 * f)
	var out: = base.duplicate()
	for key in base:
		var a0: Variant = _key_val(k0[1], key, base)
		var a1: Variant = _key_val(k1[1], key, base)
		if a0 is Vector3:
			out[key] = (a0 as Vector3).lerp(a1, f)
		else:
			out[key] = lerpf(float(a0), float(a1), f)
	return out

func _key_val(frame: Dictionary, key: String, base: Dictionary) -> Variant:
	var src: = key
	if _act_mirror:

		var swap: = {"sl": "sr", "sr": "sl", "el": "er", "er": "el", "hl": "hr", "hr": "hl", "kl": "kr", "kr": "kl"}
		src = swap.get(key, key)
		if frame.has(src):
			var v: Variant = frame[src]
			if v is Vector3:
				return Vector3(v.x, - v.y, - v.z)
			return v
		return base[key]
	if frame.has(src):
		return frame[src]
	return base[key]
