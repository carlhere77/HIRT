class_name CamiTex
extends RefCounted
## v0.49.0: Kavaklık Camii için kod ile üretilen dokular (dosya gerektirmez, ilk kullanımda bir kez çizilir).
##  • seccade: saf çizgili, mihrap kemerli kırmızı halı deseni (bir doku = bir kişilik yer, 0,95 × 1,45 m)
##  • cini: İznik tarzı beyaz zeminli mavi-turkuaz yıldız çini (0,5 m kare)
##  • bordur / kusak: çini kuşağı bordürü ve kubbe altı mavi-altın geometrik kuşak
##  • kubbe: kalem işi kubbe içi (merkez madalyon, 16 dilimli göbek, kuşaklar) — kubbe kabuğunun UV'sine göre
##  • vitray: kurşun çıtalı renkli cam
##  • kafes: minber ve kürsü yan panolarındaki geometrik ahşap kafes
##  • kesme_tas: dış duvarların kesme taş örgüsü
##  • mermer: zemin mermer karoları

static var _c: Dictionary = {}

static func _hash(x: int, y: int, s: int) -> float:
	var h: = (x * 374761393 + y * 668265263 + s * 2147483647) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h % 10007) / 10007.0

static func _fin(img: Image, noise: float, seed_v: int) -> ImageTexture:
	if noise > 0.0:
		for y in img.get_height():
			for x in img.get_width():
				var c: = img.get_pixel(x, y)
				var n: = (_hash(x, y, seed_v) - 0.5) * 2.0 * noise
				img.set_pixel(x, y, Color(clampf(c.r + n, 0, 1), clampf(c.g + n, 0, 1), clampf(c.b + n, 0, 1), c.a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

## Sivri kemer içinde mi? (cx: orta, ys: üzengi hattı, hw: yarı genişlik, apex: tepe yüksekliği — y aşağı doğru artar)
static func _in_arch(x: float, y: float, cx: float, ys: float, hw: float, rise: float) -> bool:
	var dx: = absf(x - cx)
	if dx > hw:
		return false
	if y >= ys:
		return true
	var dy: = ys - y
	if dy > rise:
		return false
	var a: = (rise * rise - hw * hw) / (2.0 * hw)   # yay merkezi karşı tarafta, üzengi hattında
	var r: = hw + a
	return (dx + a) * (dx + a) + dy * dy <= r * r

static func mat(key: String, rough: float = 0.85) -> StandardMaterial3D:
	var k: = "m_" + key + "_%.2f" % rough
	if _c.has(k):
		return _c[k]
	var m: = StandardMaterial3D.new()
	m.albedo_texture = tex(key)
	m.roughness = rough
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_c[k] = m
	return m

## Işık almayan (kendi parlayan) dokulu malzeme: vitray, kubbe içi
static func flat_mat(key: String, energy: float = 1.0, cull_off: bool = false) -> StandardMaterial3D:
	var k: = "f_" + key + "_%.2f_%s" % [energy, str(cull_off)]
	if _c.has(k):
		return _c[k]
	var m: = StandardMaterial3D.new()
	m.albedo_texture = tex(key)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(energy, energy, energy)
	m.disable_receive_shadows = true
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if cull_off:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_c[k] = m
	return m

## Dünya koordinatına göre döşenen (üç düzlemli) dokulu malzeme
static func world_mat(key: String, tile: Vector3, rough: float = 0.85) -> StandardMaterial3D:
	var k: = "w_" + key + str(tile) + "_%.2f" % rough
	if _c.has(k):
		return _c[k]
	var m: = Tex.world_mat(tex(key), tile, rough)
	_c[k] = m
	return m

static func tex(key: String) -> Texture2D:
	if _c.has(key):
		return _c[key]
	var t: Texture2D
	match key:
		"seccade": t = _seccade(false)
		"seccade_imam": t = _seccade(true)
		"cini": t = _cini()
		"bordur": t = _bordur()
		"kusak": t = _kusak()
		"kubbe": t = _kubbe()
		"vitray": t = _vitray()
		"kafes": t = _kafes()
		"kesme_tas": t = _kesme_tas()
		"mermer": t = _mermer()
		"mihrap_ic": t = _mihrap_ic()
		_: t = _mermer()
	_c[key] = t
	return t

# ---------------------------------------------------------------- seccade (halı)
static func _seccade(imam: bool) -> ImageTexture:
	var W: = 96
	var H: = 144
	var img: = Image.create(W, H, false, Image.FORMAT_RGBA8)
	var base: = Color(0.08, 0.32, 0.2) if imam else Color(0.58, 0.07, 0.08)
	var niche: = Color(0.05, 0.22, 0.14) if imam else Color(0.42, 0.04, 0.06)
	var navy: = Color(0.1, 0.13, 0.3)
	var gold: = Color(0.86, 0.68, 0.32)
	var cream: = Color(0.92, 0.86, 0.7)
	var cx: = W * 0.5
	for y in H:
		for x in W:
			var c: = base
			# kıble tarafında (üst kenar) koyu lacivert saf çizgisi, iki ince altın hatla
			if y < 10:
				c = navy
				if y == 2 or y == 7:
					c = gold
			elif y >= H - 3:
				c = base.darkened(0.25)
			else:
				# seccadeleri ayıran ince kenar
				if x < 2 or x >= W - 2:
					c = base.darkened(0.35)
				elif x < 5 or x >= W - 5:
					c = cream.darkened(0.15) if (y / 4) % 2 == 0 else base.darkened(0.1)
				else:
					var ys: = 78.0
					var hw: = 34.0
					var rise: = 54.0
					var fx: = float(x) + 0.5
					var fy: = float(y) + 0.5
					var inn: = _in_arch(fx, fy, cx, ys, hw, rise) and fy < 128.0
					var inn2: = _in_arch(fx, fy, cx, ys, hw - 3.0, rise - 3.5) and fy < 125.0
					var inn3: = _in_arch(fx, fy, cx, ys, hw - 5.0, rise - 6.0) and fy < 123.0
					if inn and not inn2:
						c = gold
					elif inn2 and not inn3:
						c = navy
					elif inn3:
						c = niche
						# asma kandil motifi
						var ldx: = absf(fx - cx)
						if fy > 40.0 and fy < 44.0 and ldx < 1.2:
							c = gold
						elif absf(fy - 52.0) + ldx * 1.3 < 8.0:
							c = gold if absf(fy - 52.0) + ldx * 1.3 > 5.5 else cream
						# göbek madalyonu
						var md: = absf(fy - 98.0) + absf(fx - cx) * 1.15
						if md < 16.0:
							c = navy
							if md > 13.0:
								c = gold
							elif md < 6.0:
								c = gold if md > 4.0 else Color(0.9, 0.25, 0.18)
					else:
						# kemer dışı köşe dolguları ve alt kuşak
						if fy > 130.0:
							c = cream.darkened(0.2) if (x + y) % 6 < 2 else base.darkened(0.05)
						elif fy < 40.0 and ((x + y / 2) % 9 == 0):
							c = gold.darkened(0.3)
			img.set_pixel(x, y, c)
	return _fin(img, 0.04, 11 if imam else 7)

# ---------------------------------------------------------------- İznik çini
static func _cini() -> ImageTexture:
	var N: = 128
	var img: = Image.create(N, N, false, Image.FORMAT_RGBA8)
	var white: = Color(0.95, 0.96, 0.97)
	var blue: = Color(0.1, 0.27, 0.62)
	var turq: = Color(0.15, 0.6, 0.62)
	var red: = Color(0.75, 0.18, 0.15)
	for y in N:
		for x in N:
			var px: = float(x) - N * 0.5 + 0.5
			var py: = float(y) - N * 0.5 + 0.5
			var c: = white
			var sq: = maxf(absf(px), absf(py))
			var dm: = (absf(px) + absf(py)) / 1.4142
			var star: = minf(sq, dm)   # sekiz köşeli yıldız mesafesi
			if star < 40.0:
				c = blue
			if star < 34.0:
				c = white
			if star < 30.0:
				c = turq
			var r: = sqrt(px * px + py * py)
			if r < 14.0:
				c = white
			if r < 10.0:
				c = red
			if r < 4.0:
				c = white
			# yıldızın kolları arasında lale yaprağı benzeri damlalar
			var ang: = atan2(py, px)
			var petal: = absf(sin(ang * 4.0 + PI * 0.25))
			if star < 30.0 and star > 16.0 and petal < 0.12:
				c = blue
			# köşelerde çeyrek rozetler
			var cxr: = float(mini(x, N - 1 - x))
			var cyr: = float(mini(y, N - 1 - y))
			var cr: = sqrt(cxr * cxr + cyr * cyr)
			if cr < 22.0:
				c = turq if cr > 12.0 else (red if cr > 6.0 else blue)
				if absf(cr - 22.0) < 1.6:
					c = blue
			# derz
			if x == 0 or y == 0:
				c = Color(0.78, 0.8, 0.82)
			img.set_pixel(x, y, c)
	return _fin(img, 0.012, 3)

static func _bordur() -> ImageTexture:
	var W: = 128
	var H: = 32
	var img: = Image.create(W, H, false, Image.FORMAT_RGBA8)
	var blue: = Color(0.09, 0.22, 0.55)
	var white: = Color(0.95, 0.95, 0.96)
	var red: = Color(0.75, 0.18, 0.15)
	var turq: = Color(0.15, 0.6, 0.62)
	for y in H:
		for x in W:
			var c: = blue
			if y < 3 or y >= H - 3:
				c = turq
			else:
				var wy: = H * 0.5 + sin(float(x) / W * TAU * 2.0) * 7.0
				if absf(float(y) - wy) < 2.0:
					c = white
				var lx: = fmod(float(x), 32.0) - 16.0
				var ly: = float(y) - H * 0.5
				if lx * lx + ly * ly < 12.0:
					c = red
			img.set_pixel(x, y, c)
	return _fin(img, 0.015, 5)

static func _kusak() -> ImageTexture:
	var W: = 256
	var H: = 48
	var img: = Image.create(W, H, false, Image.FORMAT_RGBA8)
	var navy: = Color(0.07, 0.15, 0.4)
	var gold: = Color(0.88, 0.7, 0.3)
	for y in H:
		for x in W:
			var c: = navy
			if y < 4 or y >= H - 4:
				c = gold.darkened(0.15)
			else:
				# örgülü geometrik bant: iki zikzak birbirini keser, aralarda yıldızlar
				var u: = fmod(float(x), 48.0)
				var tri: = absf(u - 24.0) / 24.0 * (H - 12.0) + 6.0
				var tri2: = H - tri
				if absf(float(y) - tri) < 1.6 or absf(float(y) - tri2) < 1.6:
					c = gold
				var sx: = fmod(float(x) + 24.0, 48.0) - 24.0
				var sy: = float(y) - H * 0.5
				var st: = minf(maxf(absf(sx), absf(sy)), (absf(sx) + absf(sy)) / 1.4142)
				if st < 5.0:
					c = gold
				elif st < 7.0 and st >= 5.0:
					c = Color(0.75, 0.2, 0.17)
			img.set_pixel(x, y, c)
	return _fin(img, 0.015, 9)

# ---------------------------------------------------------------- kubbe içi (u: çevre, v: etek → tepe)
static func _kubbe() -> ImageTexture:
	var W: = 384
	var H: = 192
	var img: = Image.create(W, H, false, Image.FORMAT_RGBA8)
	var cream: = Color(0.93, 0.89, 0.8)
	var navy: = Color(0.08, 0.17, 0.42)
	var gold: = Color(0.87, 0.68, 0.3)
	var red: = Color(0.66, 0.15, 0.12)
	var turq: = Color(0.18, 0.55, 0.58)
	for y in H:
		var v: = 1.0 - float(y) / (H - 1)      # 0 etek, 1 tepe
		for x in W:
			var u: = float(x) / W
			var c: = cream
			var seg16: = fmod(u * 16.0, 1.0)      # 16 dilim
			var segc: = absf(seg16 - 0.5) * 2.0   # dilim ortası 0, kenar 1
			if v < 0.07:
				c = navy
				var zz: = absf(fmod(u * 64.0, 1.0) - 0.5) * 2.0
				if absf(v / 0.07 - zz) < 0.18:
					c = gold
			elif v < 0.09:
				c = gold
			elif v < 0.56:
				# dilim çizgileri ve her dilimde damla (palmet) motifi
				if segc > 0.96:
					c = red.darkened(0.2)
				var pv: = (v - 0.09) / 0.47
				var pw: = sin(pv * PI) * 0.55
				if segc < pw and pv > 0.15 and pv < 0.95:
					c = navy
					if segc > pw - 0.07:
						c = gold
					elif segc < pw * 0.45 and pv > 0.35 and pv < 0.75:
						c = turq if segc < pw * 0.25 else cream
				elif pv < 0.12 and segc < 0.5:
					c = red if fmod(u * 128.0, 1.0) < 0.5 else cream
			elif v < 0.6:
				c = red
				if fmod(u * 96.0, 1.0) < 0.25:
					c = cream
			elif v < 0.62:
				c = gold
			elif v < 0.84:
				c = navy
				var sv: = (v - 0.62) / 0.22
				var su: = fmod(u * 32.0, 1.0)
				var d: = absf(su - 0.5) + absf(sv - 0.5) * 0.7
				if d < 0.16:
					c = gold
				elif d < 0.2:
					c = turq
			elif v < 0.86:
				c = gold
			else:
				# merkez madalyon: halkalar ve 16 yapraklı gül
				var rv: = (1.0 - v) / 0.14        # 1 kenar, 0 merkez
				var pet: = 0.55 + 0.35 * absf(sin(u * PI * 16.0))
				c = navy
				if rv < pet:
					c = gold
				if rv < pet * 0.7:
					c = red
				if rv < 0.3:
					c = gold
				if rv < 0.14:
					c = navy
			img.set_pixel(x, y, c)
	return _fin(img, 0.015, 13)

# ---------------------------------------------------------------- vitray
static func _vitray() -> ImageTexture:
	var W: = 64
	var H: = 128
	var img: = Image.create(W, H, false, Image.FORMAT_RGBA8)
	var pal: = [Color(0.15, 0.35, 0.85), Color(0.2, 0.7, 0.72), Color(0.85, 0.2, 0.15), Color(0.95, 0.75, 0.25), Color(0.25, 0.65, 0.3), Color(0.92, 0.94, 0.9), Color(0.92, 0.94, 0.9)]
	var lead: = Color(0.12, 0.1, 0.08)
	for y in H:
		for x in W:
			# eşkenar dörtgen ızgara
			var a: = (float(x) + float(y)) / 16.0
			var b: = (float(x) - float(y)) / 16.0 + 100.0
			var fa: = fmod(a, 1.0)
			var fb: = fmod(b, 1.0)
			var c: Color
			if fa < 0.08 or fb < 0.08:
				c = lead
			else:
				var cell: = _hash(int(floor(a)), int(floor(b)), 77)
				c = pal[int(cell * pal.size()) % pal.size()]
				# camın ortası daha parlak
				var e: = minf(minf(fa, 1.0 - fa), minf(fb, 1.0 - fb))
				c = c.lightened(clampf(e * 0.8, 0.0, 0.3))
			# kenar çerçevesi
			if x < 3 or x >= W - 3:
				c = lead
			img.set_pixel(x, y, c)
	return _fin(img, 0.02, 21)

# ---------------------------------------------------------------- ahşap kafes (geometrik, üç yönlü)
static func _kafes() -> ImageTexture:
	var N: = 128
	var img: = Image.create(N, N, false, Image.FORMAT_RGBA8)
	var bar: = Color(0.5, 0.31, 0.15)
	var gap: = Color(0.1, 0.06, 0.035)
	var dirs: = [Vector2(1, 0), Vector2(0.5, 0.866), Vector2(-0.5, 0.866)]
	for y in N:
		for x in N:
			var p: = Vector2(float(x), float(y) * 0.866 * 2.0 / 1.732)
			var on: = false
			for d in dirs:
				var pr: = fmod(absf(p.dot(d)) / 21.333, 1.0)
				if pr < 0.12:
					on = true
			var c: = bar if on else gap
			if on:
				c = c.lightened(0.08 * sin(float(x + y) * 0.3))
			img.set_pixel(x, y, c)
	return _fin(img, 0.03, 31)

# ---------------------------------------------------------------- kesme taş (2 sıra × 2 blok)
static func _kesme_tas() -> ImageTexture:
	var W: = 256
	var H: = 128
	var img: = Image.create(W, H, false, Image.FORMAT_RGBA8)
	var base: = Color(0.86, 0.83, 0.76)
	var mortar: = Color(0.7, 0.67, 0.6)
	for y in H:
		var row: = y / 64
		for x in W:
			var xx: = (x + (64 if row % 2 == 1 else 0)) % W
			var blk: = xx / 128
			var c: = base
			var tint: = (_hash(blk, row, 5) - 0.5) * 0.08
			c = Color(c.r + tint, c.g + tint, c.b + tint * 0.6)
			var ey: = y % 64
			var ex: = xx % 128
			if ey < 2 or ex < 2:
				c = mortar
			elif ey < 4 or ex < 4:
				c = c.darkened(0.06)
			elif ey > 60 or ex > 124:
				c = c.lightened(0.04)
			img.set_pixel(x, y, c)
	return _fin(img, 0.03, 41)

static func _mermer() -> ImageTexture:
	var N: = 128
	var img: = Image.create(N, N, false, Image.FORMAT_RGBA8)
	for y in N:
		for x in N:
			var t: = (x / 64 + y / 64) % 2
			var c: = Color(0.92, 0.91, 0.88) if t == 0 else Color(0.84, 0.83, 0.8)
			var vein: = sin(float(x) * 0.08 + sin(float(y) * 0.11) * 2.5 + float(t) * 2.0)
			if absf(vein) < 0.05:
				c = c.darkened(0.12)
			if x % 64 == 0 or y % 64 == 0:
				c = Color(0.62, 0.6, 0.57)
			img.set_pixel(x, y, c)
	return _fin(img, 0.015, 51)

## Mihrap nişinin iç yüzü: krem zeminde mavi çizgili geometrik desen
static func _mihrap_ic() -> ImageTexture:
	var N: = 128
	var img: = Image.create(N, N, false, Image.FORMAT_RGBA8)
	var cream: = Color(0.9, 0.86, 0.76)
	var blue: = Color(0.12, 0.28, 0.6)
	var gold: = Color(0.85, 0.66, 0.3)
	for y in N:
		for x in N:
			var px: = fmod(float(x), 32.0) - 16.0
			var py: = fmod(float(y), 32.0) - 16.0
			var st: = minf(maxf(absf(px), absf(py)), (absf(px) + absf(py)) / 1.4142)
			var c: = cream
			if absf(st - 11.0) < 2.2:
				c = blue
			elif st < 4.5:
				c = gold
			img.set_pixel(x, y, c)
	return _fin(img, 0.015, 61)
