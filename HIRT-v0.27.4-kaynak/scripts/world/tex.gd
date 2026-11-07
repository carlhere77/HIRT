class_name Tex
extends RefCounted


static var _cache: Dictionary = {}

static func _noise(img: Image, amount: float, seed_val: int) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_val
	for y in img.get_height():
		for x in img.get_width():
			var c: = img.get_pixel(x, y)
			var n: = rng.randf_range( - amount, amount)
			img.set_pixel(x, y, Color(clampf(c.r + n, 0, 1), clampf(c.g + n, 0, 1), clampf(c.b + n, 0, 1), c.a))

static func _tex(img: Image) -> ImageTexture:
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func facade(wall: Color, variant: int) -> Texture2D:
	var key: = "facade_%s_%d" % [wall.to_html(), variant]
	if _cache.has(key):
		return _cache[key]
	var w: = 64
	var h: = 48
	var img: = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(wall)
	_noise(img, 0.035, variant * 13 + 7)

	for x in w:
		for y in range(0, 3):
			img.set_pixel(x, y, wall.darkened(0.18))
	var wx0: = 18
	var wx1: = 46
	var wy0: = 12
	var wy1: = 38
	var glass: = Color(0.22, 0.3, 0.38)
	var frame: = Color(0.92, 0.92, 0.9)
	if variant % 3 == 1:
		frame = Color(0.35, 0.22, 0.14)
	for y in range(wy0 - 2, wy1 + 2):
		for x in range(wx0 - 2, wx1 + 2):
			img.set_pixel(x, y, frame)
	for y in range(wy0, wy1):
		for x in range(wx0, wx1):
			var g: = glass.lightened(0.25 * float(wy1 - y) / float(wy1 - wy0))
			if x == (wx0 + wx1) / 2:
				g = frame
			img.set_pixel(x, y, g)

	for y in range(wy1 + 2, wy1 + 4):
		for x in range(wx0 - 4, wx1 + 4):
			img.set_pixel(x, y, Color(0.8, 0.8, 0.78))

	if variant % 4 == 2:
		for y in range(wy0, wy1):
			for x in range(wx0 - 9, wx0 - 3):
				img.set_pixel(x, y, Color(0.45, 0.3, 0.2) if y % 3 != 0 else Color(0.35, 0.22, 0.15))
	if variant % 4 == 3:
		for y in range(26, 34):
			for x in range(50, 61):
				img.set_pixel(x, y, Color(0.93, 0.93, 0.93) if y != 33 else Color(0.6, 0.6, 0.6))

	var rr: = RandomNumberGenerator.new()
	rr.seed = variant * 97 + 3
	for k in 3:
		var sx: = rr.randi_range(wx0, wx1 - 2)
		for y in range(wy1 + 4, mini(h, wy1 + 4 + rr.randi_range(4, 10))):
			for x in range(sx, sx + 2):
				img.set_pixel(x, y, img.get_pixel(x, y).darkened(0.12 * (1.0 - float(y - wy1 - 4) / 10.0)))
	for k in 2:
		var px: = rr.randi_range(0, w - 8)
		var py: = rr.randi_range(4, h - 8)
		var tint: = 0.06 if k == 0 else -0.06
		for y in range(py, py + rr.randi_range(3, 7)):
			for x in range(px, px + rr.randi_range(4, 9)):
				var c: = img.get_pixel(x % w, y % h)
				if c.b > glass.b + 0.3 or true:
					img.set_pixel(x % w, y % h, c.lightened(tint) if tint > 0 else c.darkened( - tint))
	var t: = _tex(img)
	_cache[key] = t
	return t


static func shutter() -> Texture2D:
	if _cache.has("shutter"):
		return _cache["shutter"]
	var img: = Image.create(16, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		var v: = 0.55 + 0.25 * sin(float(y) / 32.0 * TAU * 4.0)
		for x in 16:
			img.set_pixel(x, y, Color(v, v, v * 1.02))
	var t: = _tex(img)
	_cache["shutter"] = t
	return t

static func asphalt() -> Texture2D:
	if _cache.has("asphalt"):
		return _cache["asphalt"]
	var img: = Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.2, 0.2, 0.21))
	_noise(img, 0.05, 3)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 11
	for i in 40:
		var px: = rng.randi_range(0, 127)
		var py: = rng.randi_range(0, 127)
		img.set_pixel(px, py, Color(0.12, 0.12, 0.12))
	var t: = _tex(img)
	_cache["asphalt"] = t
	return t


static func pavement() -> Texture2D:
	if _cache.has("pavement"):
		return _cache["pavement"]
	var img: = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var bx: = (x + (8 if (y / 16) % 2 == 1 else 0)) % 32
			var by: = y % 16
			var c: = Color(0.62, 0.6, 0.57)
			if ((x + (8 if (y / 16) % 2 == 1 else 0)) / 32 + y / 16) % 3 == 0:
				c = Color(0.58, 0.4, 0.36)
			if bx < 1 or by < 1:
				c = Color(0.35, 0.34, 0.32)
			img.set_pixel(x, y, c)
	_noise(img, 0.03, 5)
	var t: = _tex(img)
	_cache["pavement"] = t
	return t

static func grass() -> Texture2D:
	if _cache.has("grass"):
		return _cache["grass"]
	var img: = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.28, 0.45, 0.2))
	_noise(img, 0.08, 9)
	var t: = _tex(img)
	_cache["grass"] = t
	return t

static func tiles(c1: Color, c2: Color) -> Texture2D:
	var key: = "tiles_%s_%s" % [c1.to_html(), c2.to_html()]
	if _cache.has(key):
		return _cache[key]
	var img: = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			img.set_pixel(x, y, c1 if ((x / 16) + (y / 16)) % 2 == 0 else c2)
	_noise(img, 0.02, 2)
	var t: = _tex(img)
	_cache[key] = t
	return t


static func file_tex(name: String) -> Texture2D:
	var path: = "res://assets/tex/%s.png" % name
	if _cache.has(path):
		return _cache[path]
	var t: Texture2D = null
	if ResourceLoader.exists(path):
		t = load(path)
	_cache[path] = t
	return t



static func pbr(name: String, tile_m: Vector3, fallback: Texture2D = null, rough: float = 1.0, normal_scale: float = 1.0) -> StandardMaterial3D:
	var key: = "pbr_%s_%s_%.2f" % [name, str(tile_m), rough]
	if _cache.has(key):
		return _cache[key]
	var a: = file_tex(name + "_a")
	var m: = world_mat(a if a != null else fallback, tile_m, rough)
	if a != null:
		var n: = file_tex(name + "_n")
		if n != null:
			m.normal_enabled = true
			m.normal_texture = n
			m.normal_scale = normal_scale
		var r: = file_tex(name + "_r")
		if r != null:
			m.roughness_texture = r
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			m.roughness = rough
		var e: = file_tex(name + "_e")
		if e != null:
			m.emission_enabled = true
			m.emission_texture = e
			m.emission = Color(0, 0, 0)
			m.emission_energy_multiplier = 0.0
			m.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
	_cache[key] = m
	return m


static func world_mat(tex: Texture2D, tile_m: Vector3, rough: float = 0.9) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_texture = tex
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(1.0 / tile_m.x, 1.0 / tile_m.y, 1.0 / tile_m.z)
	m.roughness = rough
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

static func color_mat(c: Color, rough: float = 0.8, metal: float = 0.0) -> StandardMaterial3D:
	var key: = "col_%s_%.2f_%.2f" % [c.to_html(), rough, metal]
	if _cache.has(key):
		return _cache[key]
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	else:
		m.set_meta("vc", true)
	_cache[key] = m
	return m



static func emissive_mat(c: Color, energy: float, unique: bool = false) -> StandardMaterial3D:
	var key: = "em_%s_%.2f" % [c.to_html(), energy]
	if not unique and _cache.has(key):
		return _cache[key]
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	if not unique:
		m.set_meta("vce", true)
		_cache[key] = m
	return m
