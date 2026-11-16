class_name CarWraps
extends RefCounted
## v0.53.0: Tuncay Modifiye kaplama desenleri — kod ile üretilen, kenarları birleşen (dikişsiz) dokular.
## Boya malzemesine üç düzlemli (aracın kendi ekseninde) uygulanır; desen araçla birlikte hareket eder.

const KINDS: = [
	["kamuflaj", "Kamuflaj"], ["dijital", "Dijital kamuflaj"], ["karbon", "Karbon fiber"], ["alev", "Alev"],
	["damali", "Damalı (yarış)"], ["kaplan", "Kaplan çizgisi"], ["simsek", "Şimşek"], ["petek", "Petek (altıgen)"],
]
## desen başına doku tekrarı (metre başına)
const SCALE: = {"kamuflaj": 0.45, "dijital": 0.6, "karbon": 3.0, "alev": 0.42, "damali": 1.4, "kaplan": 0.5, "simsek": 0.5, "petek": 1.6}

static var _cache: Dictionary = {}

static func texture(kind: String, c1: Color, c2: Color) -> ImageTexture:
	var key: = "%s_%s_%s" % [kind, c1.to_html(false), c2.to_html(false)]
	if _cache.has(key):
		return _cache[key]
	var N: = 256
	var img: = Image.create(N, N, false, Image.FORMAT_RGBA8)
	match kind:
		"kamuflaj":
			var nz: = FastNoiseLite.new()
			nz.seed = 17
			nz.frequency = 0.012
			nz.fractal_octaves = 3
			var a: Image = nz.get_seamless_image(N, N)
			var nz2: = FastNoiseLite.new()
			nz2.seed = 91
			nz2.frequency = 0.016
			var b: Image = nz2.get_seamless_image(N, N)
			var c3: = c1.lerp(c2, 0.5).darkened(0.25)
			var c4: = c1.lightened(0.18)
			for y in N:
				for x in N:
					var v: = a.get_pixel(x, y).r
					var w2: = b.get_pixel(x, y).r
					var c: = c1
					if v > 0.58:
						c = c2
					elif v < 0.36:
						c = c3
					if w2 > 0.66:
						c = c4
					img.set_pixel(x, y, c)
		"dijital":
			var nz3: = FastNoiseLite.new()
			nz3.seed = 5
			nz3.frequency = 0.02
			var d: Image = nz3.get_seamless_image(N, N)
			var c5: = c1.lerp(c2, 0.5)
			for y in N:
				for x in N:
					var px: = (x / 8) * 8
					var py: = (y / 8) * 8
					var v2: = d.get_pixel(px, py).r
					img.set_pixel(x, y, c2 if v2 > 0.6 else (c5 if v2 < 0.38 else c1))
		"karbon":
			for y in N:
				for x in N:
					var cx: = x / 16
					var cy: = y / 16
					var fx: = float(x % 16) / 16.0
					var fy: = float(y % 16) / 16.0
					var horiz: = (cx + cy) % 2 == 0
					var t: = fy if horiz else fx
					var sh: = 0.55 + 0.45 * sin(t * PI)
					var base: = c1.darkened(0.15)
					var c6: = base.lerp(c2, 0.18 * sh)
					c6 = c6.lightened(0.12 * sh)
					img.set_pixel(x, y, c6)
		"alev":
			# yatay tekrar eden alev dilleri: alt kenardan yükselir; sarı göbek, turuncu, kırmızı kenar
			for y in N:
				var v3: = 1.0 - float(y) / N      # 0 alt, 1 üst
				for x in N:
					var u: = float(x) / N
					var h: = 0.35 + 0.22 * sin(u * TAU * 3.0) + 0.12 * sin(u * TAU * 7.0 + 1.3) + 0.06 * sin(u * TAU * 13.0)
					var c7: = c1
					if v3 < h:
						var k: = v3 / maxf(0.01, h)
						if k > 0.86:
							c7 = c2.darkened(0.3)
						elif k > 0.62:
							c7 = c2
						elif k > 0.3:
							c7 = Color(1.0, 0.55, 0.08)
						else:
							c7 = Color(1.0, 0.88, 0.2)
					img.set_pixel(x, y, c7)
		"damali":
			for y in N:
				for x in N:
					img.set_pixel(x, y, c1 if ((x / 32) + (y / 32)) % 2 == 0 else c2)
		"kaplan":
			for y in N:
				for x in N:
					var u2: = float(x) / N
					var v4: = float(y) / N
					var stripe: = sin((u2 * 6.0 + 0.12 * sin(v4 * TAU * 2.0 + u2 * 9.0)) * TAU)
					var thick: = 0.55 + 0.35 * sin(v4 * TAU)
					img.set_pixel(x, y, c2 if stripe > thick else c1)
		"simsek":
			img.fill(c1)
			var rng: = RandomNumberGenerator.new()
			rng.seed = 33
			for bolt in 3:
				var bx: = float(bolt) * N / 3.0 + 20.0
				var by: = 0.0
				while by < N:
					var nx: = bx + rng.randf_range(-26.0, 26.0)
					var ny: = by + rng.randf_range(18.0, 36.0)
					var steps: = 30
					for s in steps + 1:
						var f: = float(s) / steps
						var px2: = lerpf(bx, nx, f)
						var py2: = lerpf(by, ny, f)
						for ox in range(-3, 4):
							var xx: = int(posmod(int(px2) + ox, N))
							var yy: = int(clampi(int(py2), 0, N - 1))
							img.set_pixel(xx, yy, c2 if absi(ox) < 2 else c2.lightened(0.4))
					bx = nx
					by = ny
		"petek":
			for y in N:
				for x in N:
					# altıgen ızgara: üç yönde çizgi
					var p: = Vector2(float(x), float(y)) / 32.0
					var on: = false
					for dir in [Vector2(1, 0), Vector2(0.5, 0.866), Vector2(-0.5, 0.866)]:
						var pr: = fmod(absf(p.dot(dir)) + 0.5, 1.0)
						if pr < 0.07:
							on = true
					img.set_pixel(x, y, c2 if on else c1)
		_:
			img.fill(c1)
	img.generate_mipmaps()
	var tex: = ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

## Boya malzemesine deseni uygula (kind "" → desensiz düz boya)
static func apply_to(m: StandardMaterial3D, kind: String, c1: Color, c2: Color) -> void:
	if kind == "":
		m.albedo_texture = null
		m.uv1_triplanar = false
		return
	m.albedo_texture = texture(kind, c1, c2)
	m.albedo_color = Color(1, 1, 1)
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	var sc: float = SCALE.get(kind, 1.0)
	m.uv1_scale = Vector3(sc, sc, sc)
	m.uv1_triplanar_sharpness = 4.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
