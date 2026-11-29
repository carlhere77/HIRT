class_name CarWraps
extends RefCounted
## v0.53.0: Tuncay Modifiye kaplama desenleri.
## v0.79.0: desenler Blender'da üretilen 1024 px dikişsiz maskeler (anim_blender/mod_kur.py → assets/models/modifiye/desen_*.png).
## Maske 0 → aracın boyası, 1 → kaplama rengi, 0,5 → iki rengin arası. Araçta boya malzemesinin "detay" katmanıyla
## (maske + ikinci renk) üç düzlemli uygulanır: tam çözünürlük, işlemci maliyeti yok, desen araçla birlikte hareket eder.

const KINDS: = [
	["kamuflaj", "Kamuflaj"], ["dijital", "Dijital kamuflaj"], ["karbon", "Karbon fiber"], ["alev", "Alev"],
	["damali", "Damalı (yarış)"], ["kaplan", "Kaplan çizgisi"], ["simsek", "Şimşek ağı"], ["petek", "Petek (altıgen)"],
	["kilim", "Kilim motifi"], ["dalga", "Dalga"], ["mermer", "Mermer"], ["ejderha", "Ejderha pulu"],
	["zebra", "Zebra"], ["leopar", "Leopar"], ["sicrama", "Boya sıçraması"], ["puantiye", "Puantiye"],
	["geometrik", "Geometrik üçgen"], ["neon_izgara", "Neon ızgara"],
]
## desen başına doku tekrarı (metre başına)
const SCALE: = {"kamuflaj": 0.32, "dijital": 0.4, "karbon": 0.9, "alev": 0.38, "damali": 0.6, "kaplan": 0.35, "simsek": 0.35, "petek": 0.55,
	"kilim": 0.45, "dalga": 0.4, "mermer": 0.3, "ejderha": 0.7, "zebra": 0.35, "leopar": 0.4, "sicrama": 0.32, "puantiye": 0.6,
	"geometrik": 0.5, "neon_izgara": 0.6}

static var _cache: Dictionary = {}
static var _mask_cache: Dictionary = {}

static func mask(kind: String) -> Texture2D:
	if _mask_cache.has(kind):
		return _mask_cache[kind]
	var path: = "res://assets/models/modifiye/desen_%s.png" % kind
	var t: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_mask_cache[kind] = t
	return t

## Renkli küçük doku (menü simgeleri ve karbon parçalar için): maskeden işlemcide boyanır, 256 px
static func texture(kind: String, c1: Color, c2: Color) -> ImageTexture:
	var key: = "%s_%s_%s" % [kind, c1.to_html(false), c2.to_html(false)]
	if _cache.has(key):
		return _cache[key]
	var N: = 256
	var img: = Image.create(N, N, false, Image.FORMAT_RGBA8)
	var mt: = mask(kind)
	if mt == null:
		img.fill(c1)
	else:
		var m: Image = mt.get_image().duplicate()
		if m.is_compressed():
			m.decompress()
		if m.has_mipmaps():
			m.clear_mipmaps()
		m.convert(Image.FORMAT_L8)
		m.resize(N, N, Image.INTERPOLATE_BILINEAR)
		var src: PackedByteArray = m.get_data()
		var dst: = PackedByteArray()
		dst.resize(N * N * 4)
		var r1: = int(c1.r8)
		var g1: = int(c1.g8)
		var b1: = int(c1.b8)
		var dr: = int(c2.r8) - r1
		var dg: = int(c2.g8) - g1
		var db: = int(c2.b8) - b1
		for i in N * N:
			var t: = src[i]
			dst[i * 4] = r1 + dr * t / 255
			dst[i * 4 + 1] = g1 + dg * t / 255
			dst[i * 4 + 2] = b1 + db * t / 255
			dst[i * 4 + 3] = 255
		img = Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, dst)
	img.generate_mipmaps()
	var tex: = ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func _solid(c: Color) -> ImageTexture:
	var key: = "solid_" + c.to_html(false)
	if _cache.has(key):
		return _cache[key]
	var im: = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	im.fill(c)
	var t: = ImageTexture.create_from_image(im)
	_cache[key] = t
	return t

## Boya malzemesine deseni uygula (kind "" → desensiz düz boya)
static func apply_to(m: StandardMaterial3D, kind: String, c1: Color, c2: Color) -> void:
	m.albedo_texture = null
	if kind == "" or mask(kind) == null:
		m.detail_enabled = false
		m.uv1_triplanar = false
		return
	m.albedo_color = c1
	m.detail_enabled = true
	m.detail_mask = mask(kind)
	m.detail_albedo = _solid(c2)
	m.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	m.detail_uv_layer = BaseMaterial3D.DETAIL_UV_1
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	var sc: float = SCALE.get(kind, 0.5)
	m.uv1_scale = Vector3(sc, sc, sc)
	m.uv1_triplanar_sharpness = 6.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
