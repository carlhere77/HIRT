extends RefCounted
## v0.22.8: Doğu Konser Salonu baştan dekore edildi — cephe kaplaması, LED bantlar, giriş saçağı, afiş kuleleri,
## bilet kuyruğu, grafiti duvarı, yemek kamyoneti; içeride akustik paneller, cilalı beton, truss kuleleri, asılı
## hoparlör dizileri, dev LED ekran, hareketli ışık hüzmeleri (konser saatinde), barlarda ışıklı raflar, merch standı.
## Salonun duvarları, kapıları, odaları ve oyun noktaları (konser_*) değişmez; eklenenlerin çoğu çarpışmasızdır.

const ConcertFx = preload("res://scripts/world/concert_fx.gd")

static var _tex_cache: Dictionary = {}

# ---------------------------------------------------------------- yordamsal dokular
static func _img_tex(img: Image) -> ImageTexture:
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

## Akustik panel: koyu kumaş kareler, aralarında ince derz
static func acoustic_tex() -> Texture2D:
	if _tex_cache.has("acoustic"):
		return _tex_cache["acoustic"]
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7741
	for y in n:
		for x in n:
			var cx := x % 128
			var cy := y % 128
			var seam := cx < 3 or cy < 3
			var tile := (x / 128) + (y / 128) * 2
			var base := Color(0.105, 0.11, 0.13) if tile % 3 != 1 else Color(0.13, 0.115, 0.14)
			var weave := 0.012 * (1.0 if (x + y) % 2 == 0 else -1.0) + rng.randf_range(-0.012, 0.012)
			var c := Color(0.03, 0.03, 0.035) if seam else Color(base.r + weave, base.g + weave, base.b + weave)
			img.set_pixel(x, y, c)
	var t := _img_tex(img)
	_tex_cache["acoustic"] = t
	return t

## Dikey nervürlü metal cephe kaplaması
static func cladding_tex() -> Texture2D:
	if _tex_cache.has("clad"):
		return _tex_cache["clad"]
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5512
	for y in n:
		for x in n:
			var k := float(x % 32) / 32.0
			var rib := 0.5 + 0.5 * cos(k * TAU)
			var v := 0.13 + rib * 0.07 + rng.randf_range(-0.01, 0.01)
			if y % 128 < 2:
				v = 0.06
			img.set_pixel(x, y, Color(v, v * 1.02, v * 1.08))
	var t := _img_tex(img)
	_tex_cache["clad"] = t
	return t

## Cilalı beton zemin (koyu, hafif lekeli, derzli)
static func floor_mat() -> StandardMaterial3D:
	if _tex_cache.has("floor"):
		return _tex_cache["floor"]
	var m: StandardMaterial3D = Tex.pbr("concrete", Vector3(4, 4, 4), null, 0.35).duplicate()
	m.albedo_color = Color(0.36, 0.37, 0.4)
	m.roughness = 0.32
	m.metallic_specular = 0.7
	_tex_cache["floor"] = m
	return m

static func tex_mat(t: Texture2D, tile: Vector3, rough: float, tint: Color = Color.WHITE, metal: float = 0.0) -> StandardMaterial3D:
	var m := Tex.world_mat(t, tile, rough)
	m.albedo_color = tint
	m.metallic = metal
	return m

## Hareketli LED ekran: kayan bantlar, halkalar, nabız; "energy" konser saatinde yükselir
static func led_mat(seed_f: float, scale: Vector2 = Vector2(1, 1)) -> ShaderMaterial:
	var sh: Shader = _tex_cache.get("led_sh")
	if sh == null:
		sh = Shader.new()
		_tex_cache["led_sh"] = sh
	sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float energy = 0.35;
uniform float seed = 0.0;
uniform vec2 scale = vec2(1.0);
vec3 pal(float t){ return 0.5 + 0.5 * cos(6.2831 * (vec3(0.95, 0.55, 0.25) * t + vec3(0.0, 0.33, 0.67))); }
void fragment(){
	vec2 uv = UV * scale;
	float t = TIME * 0.6 + seed;
	float bands = sin(uv.x * 9.0 + t * 2.0) * 0.5 + 0.5;
	float ring = sin(length(uv - vec2(0.5 * scale.x, 0.5)) * 22.0 - t * 4.0) * 0.5 + 0.5;
	float beat = pow(abs(sin(t * 3.1416 * 1.17)), 8.0);
	vec3 c = pal(uv.x * 0.25 + uv.y * 0.15 + t * 0.1) * (0.35 + 0.65 * bands * ring);
	c += vec3(1.0, 0.85, 0.6) * beat * 0.35;
	vec2 g = fract(UV * vec2(160.0, 90.0) * scale);
	float px = smoothstep(0.0, 0.18, g.x) * smoothstep(0.0, 0.18, g.y);
	ALBEDO = c * energy * (0.65 + 0.35 * px);
	EMISSION = ALBEDO * 1.6;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("seed", seed_f)
	m.set_shader_parameter("scale", scale)
	return m

## Kayan ışıklı şerit (saçak kenarı, LED bant)
static func chase_mat(col: Color) -> ShaderMaterial:
	var sh: Shader = _tex_cache.get("chase_sh")
	if sh == null:
		sh = Shader.new()
		_tex_cache["chase_sh"] = sh
	sh.code = """shader_type spatial;
render_mode unshaded;
uniform vec4 col : source_color;
uniform float energy = 1.0;
varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){
	float s = wp.x + wp.z;
	float bulb = smoothstep(0.35, 0.0, abs(fract(s * 1.6) - 0.5));
	float chase = 0.45 + 0.55 * step(0.5, fract(s * 0.4 - TIME * 0.9));
	vec3 c = col.rgb * (0.25 + bulb * chase) * energy;
	ALBEDO = c;
	EMISSION = c * 2.0;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("col", col)
	return m

## Işık hüzmesi (yarı saydam, toplamalı koni)
static func beam_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(col.r, col.g, col.b, 0.11)
	m.no_depth_test = false
	return m

# ---------------------------------------------------------------- yardımcılar
static func _node_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

## Kare kesitli alüminyum truss: 4 boru + çapraz bağlar (a'dan b'ye düz parça)
static func truss(w, a: Vector3, b: Vector3, mat: Material, size: float = 0.42) -> void:
	var d := b - a
	var ln := d.length()
	var vertical := absf(d.normalized().y) > 0.9
	var h := size * 0.5
	var offs: Array = [Vector3(-h, 0, -h), Vector3(h, 0, -h), Vector3(-h, 0, h), Vector3(h, 0, h)] if vertical else [Vector3(0, -h, -h), Vector3(0, h, -h), Vector3(0, -h, h), Vector3(0, h, h)]
	var axis_x := absf(d.x) > absf(d.z)
	for o in offs:
		var oo: Vector3 = o
		if not vertical and not axis_x:
			oo = Vector3(o.z, o.y, 0)
		var c: Vector3 = (a + b) * 0.5 + oo
		if vertical:
			w.box(Vector3(0.05, ln, 0.05), c, mat, false)
		elif axis_x:
			w.box(Vector3(ln, 0.05, 0.05), c, mat, false)
		else:
			w.box(Vector3(0.05, 0.05, ln), c, mat, false)
	var steps := int(ln / size)
	for i in steps + 1:
		var p := a + d * (float(i) / maxf(1.0, steps))
		if vertical:
			w.box(Vector3(size, 0.035, 0.035), p + Vector3(0, 0, -h), mat, false)
			w.box(Vector3(size, 0.035, 0.035), p + Vector3(0, 0, h), mat, false)
			w.box(Vector3(0.035, 0.035, size), p + Vector3(-h, 0, 0), mat, false)
			w.box(Vector3(0.035, 0.035, size), p + Vector3(h, 0, 0), mat, false)
		elif axis_x:
			w.box(Vector3(0.035, size, 0.035), p + Vector3(0, 0, -h), mat, false)
			w.box(Vector3(0.035, size, 0.035), p + Vector3(0, 0, h), mat, false)
		else:
			w.box(Vector3(0.035, size, 0.035), p + Vector3(-h, 0, 0), mat, false)
			w.box(Vector3(0.035, size, 0.035), p + Vector3(h, 0, 0), mat, false)

static func _omni(w, pos: Vector3, rng: float, energy: float, col: Color, group: bool = false) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.omni_range = rng
	l.light_energy = energy
	l.light_color = col
	l.distance_fade_enabled = true
	l.distance_fade_begin = 70.0
	l.distance_fade_length = 15.0
	if group:
		l.add_to_group("concert_lights")
	w.geo_root.add_child(l)

# ---------------------------------------------------------------- ana kurulum
static func build(w, cx: float, x0: float, x1: float, z0: float, z1: float) -> void:
	var fx := ConcertFx.new()
	fx.name = "KonserIsiklari"
	w.geo_root.add_child(fx)
	_exterior(w, fx, cx, x0, x1, z0, z1)
	_interior(w, fx, cx, x0, x1, z0, z1)
	_entrance(w, fx, cx, z1)
	_backstage(w, fx, x1, z0)
	_lounge(w)
	w.points["konser_bar_sol"] = Vector3(cx - 36.0 + 4.6, 0, -139.0)
	w.points["konser_bar_sag"] = Vector3(cx + 36.0 - 4.6, 0, -139.0)

## Eğimli kutu (a'dan b'ye, z yönünde)
static func _sloped(w, a: Vector3, b: Vector3, size: Vector3, mat: Material, collide: bool) -> void:
	var dz := absf(b.z - a.z)
	var slope := - atan2(b.y - a.y, dz)
	var basis := Basis(Vector3.UP, PI if b.z < a.z else 0.0) * Basis(Vector3.RIGHT, slope)
	var length := a.distance_to(b)
	var xf := Transform3D(basis, (a + b) * 0.5)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, size.y, length)
	w._batch(mesh, xf, mat)
	if collide:
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = mesh.size
		shape.shape = box_shape
		shape.transform = xf
		w._static_body.add_child(shape)

## Giriş: kapı eşiğine rampa (salon zemini 13 cm yüksek; eskiden zıplamak gerekiyordu), kuyruk şeritleri,
## X-ray çanta tarayıcı, dedektör kapıları, güvenlik tabelası
static func _entrance(w, fx, cx: float, z1: float) -> void:
	var mat_rub := Tex.color_mat(Color(0.09, 0.09, 0.1), 0.95)
	_sloped(w, Vector3(cx, -0.1, z1 + 1.6), Vector3(cx, 0.03, z1 - 0.4), Vector3(12.2, 0.2, 0.0), mat_rub, true)
	var gold := Tex.color_mat(Color(0.88, 0.66, 0.18), 0.35, 0.8)
	var rope := Tex.color_mat(Color(0.55, 0.05, 0.08), 0.6)
	var steel := Tex.color_mat(Color(0.6, 0.62, 0.65), 0.35, 0.85)
	var black := Tex.color_mat(Color(0.04, 0.04, 0.05), 0.5)
	# iç kuyruk şeritleri (iki kapıya iki şerit)
	for lx in [230.6, 234.4, 237.6, 241.4]:
		for k in 5:
			var pz: float = -93.5 - k * 2.0
			w.cylinder(0.04, 0.95, Vector3(lx, 0.6, pz), gold, false)
			w.sphere(0.06, Vector3(lx, 1.1, pz), gold)
			w.cylinder(0.18, 0.04, Vector3(lx, 0.15, pz), steel, false)
			if k < 4:
				w.box(Vector3(0.04, 0.04, 2.0), Vector3(lx, 0.98, pz - 1.0), rope, false)
	# dedektör kapıları: yan panellere LED şerit
	for gate_x in [232.5, 239.5]:
		for off in [-1.18, 1.18]:
			w.box(Vector3(0.06, 2.3, 0.4), Vector3(gate_x + off, 1.3, -103.6), Tex.color_mat(Color(0.75, 0.77, 0.8), 0.3, 0.6), false)
			w.box(Vector3(0.03, 2.0, 0.05), Vector3(gate_x + off * 0.97, 1.35, -103.35), Tex.emissive_mat(Color(0.3, 0.75, 1.0), 1.4), false)
	# X-ray çanta tarayıcı (sol kapının solunda)
	var xr := Vector3(224.0, 0.0, -103.6)
	w.box(Vector3(0.9, 0.75, 3.4), xr + Vector3(0, 0.52, 0), steel)
	w.box(Vector3(1.15, 1.25, 1.3), xr + Vector3(0, 1.2, 0), Tex.color_mat(Color(0.82, 0.83, 0.85), 0.4))
	w.box(Vector3(0.95, 0.75, 0.04), xr + Vector3(0, 1.1, 0.67), black, false)
	for k in 12:
		w.cylinder(0.035, 0.85, xr + Vector3(0, 0.92, -1.6 + k * 0.29), black, false)
	w.box(Vector3(0.12, 1.2, 0.12), xr + Vector3(-0.95, 0.6, -0.8), steel, false)
	w.box(Vector3(0.6, 0.4, 0.05), xr + Vector3(-0.95, 1.35, -0.8), black, false)
	var xs := _node_box(w.geo_root, Vector3(0.5, 0.32, 0.02), xr + Vector3(-0.95, 1.35, -0.77), led_mat(21.0, Vector2(0.3, 0.2)))
	fx.leds.append(xs)
	w.label("X-RAY", xr + Vector3(0, 1.95, 0.0), 26, Color(0.2, 0.25, 0.3), 0.0, 4)
	# güvenlik hattı: uçtan uca bölme (alt dolu, üst cam); salona yalnız iki dedektör kapısından geçilir.
	# Kapı kanallarının yanları da kapalı: dedektörü dolanıp geçmek mümkün değil.
	var panel := Tex.color_mat(Color(0.12, 0.13, 0.15), 0.6)
	var glass := Tex.color_mat(Color(0.35, 0.5, 0.6, 0.35), 0.05, 0.3)
	for seg in [[205.15, 231.2], [233.8, 238.2], [240.8, 266.85]]:
		var sw: float = seg[1] - seg[0]
		var sx: float = (seg[0] + seg[1]) * 0.5
		w.box(Vector3(sw, 1.1, 0.2), Vector3(sx, 0.68, -106.0), panel)
		w.box(Vector3(sw, 3.2, 0.06), Vector3(sx, 2.83, -106.0), glass)
		w.box(Vector3(sw, 0.08, 0.24), Vector3(sx, 4.43, -106.0), panel, false)
		var posts := int(sw / 3.0)
		for k in posts + 1:
			w.box(Vector3(0.08, 3.3, 0.24), Vector3(seg[0] + k * sw / maxf(1.0, posts), 2.75, -106.0), panel, false)
	for fx_x in [231.2, 233.8, 238.2, 240.8]:
		w.box(Vector3(0.15, 2.3, 2.15), Vector3(fx_x, 1.28, -104.95), panel)
	w.label("SALON GİRİŞİ YALNIZ DEDEKTÖRDEN", Vector3(250.0, 3.7, -105.85), 26, Color(1, 0.85, 0.4), 0.0, 4)
	# güvenlik tabelası
	w.box(Vector3(14.0, 0.85, 0.12), Vector3(236.0, 3.55, -102.7), black, false)
	w.box(Vector3(14.0, 0.08, 0.14), Vector3(236.0, 3.14, -102.7), Tex.emissive_mat(Color(0.3, 0.75, 1.0), 1.2), false)
	w.label("GÜVENLİK KONTROLÜ · BİLETİNİ HAZIRLA", Vector3(236.0, 3.58, -102.62), 34, Color(1, 1, 1), 0.0, 4)
	# dışarıda kapı yanında kuyruk tabelası
	w.box(Vector3(1.6, 1.0, 0.08), Vector3(244.6, 1.5, z1 + 1.0), black)
	w.label("BİLET · VIP\nKUYRUĞU →", Vector3(244.6, 1.5, z1 + 1.05), 22, Color(1, 0.86, 0.5), 0.0, 4)

## Bekleme salonu (ön sağdaki eski VIP odası): canlı maç yayını, koltuklar, bar
static func match_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded;
float circ(vec2 p, vec2 c, float r){ return smoothstep(r, r * 0.6, length(p - c)); }
void fragment(){
	vec2 uv = UV;
	vec2 p = vec2(uv.x * 1.8, uv.y);
	float stripe = step(0.5, fract(uv.x * 8.0));
	vec3 col = mix(vec3(0.12, 0.45, 0.16), vec3(0.15, 0.52, 0.19), stripe);
	float lw = 0.006;
	float lines = 0.0;
	lines += step(abs(uv.x - 0.5), lw * 0.6);
	lines += step(abs(uv.y - 0.06), lw) * step(0.03, uv.x) * step(uv.x, 0.97);
	lines += step(abs(uv.y - 0.94), lw) * step(0.03, uv.x) * step(uv.x, 0.97);
	lines += step(abs(uv.x - 0.03), lw * 0.6) * step(0.06, uv.y) * step(uv.y, 0.94);
	lines += step(abs(uv.x - 0.97), lw * 0.6) * step(0.06, uv.y) * step(uv.y, 0.94);
	lines += step(abs(length(p - vec2(0.9, 0.5)) - 0.16), lw);
	lines += step(abs(uv.x - 0.17), lw * 0.6) * step(0.28, uv.y) * step(uv.y, 0.72);
	lines += step(abs(uv.x - 0.83), lw * 0.6) * step(0.28, uv.y) * step(uv.y, 0.72);
	lines += step(abs(uv.y - 0.28), lw) * (step(0.03, uv.x) * step(uv.x, 0.17) + step(0.83, uv.x) * step(uv.x, 0.97));
	lines += step(abs(uv.y - 0.72), lw) * (step(0.03, uv.x) * step(uv.x, 0.17) + step(0.83, uv.x) * step(uv.x, 0.97));
	col = mix(col, vec3(0.95), clamp(lines, 0.0, 1.0));
	float t = TIME * 0.35;
	vec2 ball = vec2(0.5 + 0.38 * sin(t * 1.3) * cos(t * 0.4), 0.5 + 0.32 * sin(t * 0.9 + 1.0));
	for (int i = 0; i < 11; i++) {
		float fi = float(i);
		vec2 home = vec2(0.1 + 0.08 * fi, 0.15 + 0.7 * fract(fi * 0.618));
		vec2 a = mix(home, ball, 0.35 + 0.15 * sin(t * 2.0 + fi)) + 0.03 * vec2(sin(t * 3.0 + fi * 1.7), cos(t * 2.6 + fi));
		vec2 b = mix(vec2(1.0 - home.x, 1.0 - home.y), ball, 0.35 + 0.15 * cos(t * 2.1 + fi)) + 0.03 * vec2(cos(t * 2.8 + fi), sin(t * 3.1 + fi * 1.3));
		col = mix(col, vec3(0.85, 0.1, 0.1), circ(vec2(uv.x * 1.8, uv.y), vec2(a.x * 1.8, a.y), 0.018));
		col = mix(col, vec3(0.1, 0.25, 0.9), circ(vec2(uv.x * 1.8, uv.y), vec2(b.x * 1.8, b.y), 0.018));
	}
	col = mix(col, vec3(1.0), circ(vec2(uv.x * 1.8, uv.y), vec2(ball.x * 1.8, ball.y), 0.011));
	vec2 sb = step(vec2(0.03, 0.03), uv) * step(uv, vec2(0.3, 0.12));
	col = mix(col, vec3(0.03), sb.x * sb.y * 0.85);
	ALBEDO = col;
	EMISSION = col * 0.9;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m

static func _lounge(w) -> void:
	var tv := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(4.0, 2.25)
	tv.mesh = qm
	tv.material_override = match_mat()
	tv.position = Vector3(274.0, 2.1, -131.62)
	tv.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.geo_root.add_child(tv)
	w.label("DOĞUSPOR 1 – 0 MAHALLESPOR", Vector3(272.85, 3.03, -131.58), 18, Color(1, 1, 1), 0.0, 3)
	w.label("CANLI MAÇ", Vector3(274.0, 3.55, -131.58), 30, Color(1, 0.86, 0.4), 0.0, 5)
	w.points["konser_bekleme_koltuk"] = Vector3(274.0, 0, -125.0)
	w.points["konser_bekleme_bar"] = Vector3(279.4, 0, -112.0)

## Sahne arkası: VIP salonu ve sanatçı odası (salonun arka duvarındaki kapıdan: x 276–279.5)
static func _backstage(w, fx, x1: float, z0: float) -> void:
	var bx0 := 212.0
	var bz1 := -219.2
	var wall := Tex.color_mat(Color(0.16, 0.18, 0.22), 0.85)
	var inner := tex_mat(acoustic_tex(), Vector3(2.4, 2.4, 2.4), 0.95, Color(1.0, 0.92, 0.9))
	var gold := Tex.color_mat(Color(0.88, 0.66, 0.18), 0.35, 0.8)
	var black := Tex.color_mat(Color(0.03, 0.03, 0.035), 0.5)
	var leather := Tex.color_mat(Color(0.06, 0.05, 0.05), 0.45)
	var carpet := Tex.color_mat(Color(0.32, 0.04, 0.07), 0.95)
	var cx := (bx0 + x1) * 0.5
	var cz := (z0 + bz1) * 0.5
	var dz := z0 - bz1
	w.building_rects.append(Rect2(bx0, bz1, x1 - bx0, dz))
	w.interiors.append(Rect2(bx0, bz1, x1 - bx0, dz))
	# kabuk: zemin (salonla aynı hizada), duvarlar, çatı
	w.box(Vector3(x1 - bx0, 0.22, dz), Vector3(cx, 0.02, cz), floor_mat())
	w.box(Vector3(x1 - bx0 + 0.6, 4.8, 0.3), Vector3(cx, 2.4, bz1), wall)
	w.box(Vector3(0.3, 4.8, dz), Vector3(bx0, 2.4, cz), wall)
	w.box(Vector3(0.6, 11.4, dz + 0.3), Vector3(x1, 5.7, cz - 0.15), wall)
	w.box(Vector3(x1 - bx0 + 0.6, 0.3, dz + 0.3), Vector3(cx, 4.75, cz), w.m_roof, false)
	w.box(Vector3(x1 - bx0 - 0.4, 3.9, 0.05), Vector3(cx, 2.1, bz1 + 0.18), inner, false)
	# hol tarafında kapı tabelası ve çerçeve
	w.box(Vector3(4.2, 0.7, 0.1), Vector3(277.75, 3.75, z0 + 0.36), black, false)
	w.label("SAHNE ARKASI · VIP", Vector3(277.75, 3.75, z0 + 0.42), 30, Color(1.0, 0.85, 0.45), 0.0, 5)
	for fx_x in [275.95, 279.55]:
		w.box(Vector3(0.12, 3.2, 0.2), Vector3(fx_x, 1.6, z0 + 0.38), gold, false)
	# sanatçı odası (batı) ile VIP salonu arasındaki bölme (kapılı)
	var px := 232.0
	w.box(Vector3(0.25, 3.9, 8.4), Vector3(px, 2.1, bz1 + 4.2 + 0.0), wall)
	w.box(Vector3(0.25, 3.9, dz - 8.4 - 1.6), Vector3(px, 2.1, z0 - (dz - 8.4 - 1.6) * 0.5), wall)
	w.label("SANATÇI ODASI", Vector3(px + 0.15, 3.2, -208.3), 26, Color(1, 0.88, 0.55), PI * 0.5, 4)
	# VIP salonu: halı, koltuklar, sehpalar, bar, LED ekran, fotoğraf panosu, bitkiler, neon
	w.box(Vector3(42.0, 0.02, 9.6), Vector3(255.0, 0.14, cz), carpet, false)
	for sx in [240.0, 252.0]:
		w.box(Vector3(6.0, 0.45, 1.0), Vector3(sx, 0.36, bz1 + 1.1), leather)
		w.box(Vector3(6.0, 0.8, 0.28), Vector3(sx, 0.75, bz1 + 0.6), leather)
		w.box(Vector3(1.0, 0.45, 3.0), Vector3(sx + 2.5, 0.36, bz1 + 3.1), leather)
		w.box(Vector3(0.28, 0.8, 3.0), Vector3(sx + 3.0, 0.75, bz1 + 3.1), leather)
		w.box(Vector3(2.4, 0.06, 1.2), Vector3(sx - 0.5, 0.52, bz1 + 3.0), Tex.color_mat(Color(0.6, 0.7, 0.75, 0.5), 0.05), false)
		w.box(Vector3(2.2, 0.4, 1.0), Vector3(sx - 0.5, 0.33, bz1 + 3.0), gold)
		for k in 3:
			w.cylinder(0.05, 0.2, Vector3(sx - 1.2 + k * 0.6, 0.65, bz1 + 3.0), Tex.emissive_mat(Color.from_hsv(0.08 + k * 0.3, 0.6, 0.9), 0.5), false)
	var stage_feed := _node_box(w.geo_root, Vector3(10.0, 2.6, 0.06), Vector3(258.0, 2.3, bz1 + 0.22), led_mat(31.0, Vector2(1.6, 0.6)))
	fx.leds.append(stage_feed)
	w.box(Vector3(10.4, 3.0, 0.1), Vector3(258.0, 2.3, bz1 + 0.17), black, false)
	w.box(Vector3(10.0, 3.0, 0.08), Vector3(270.0, 1.75, bz1 + 0.22), Tex.color_mat(Color(0.95, 0.95, 0.94), 0.8), false)
	for r in 3:
		for c in 4:
			w.label("DOĞU KONSER", Vector3(266.4 + c * 2.4, 0.75 + r * 0.95, bz1 + 0.28), 22, Color(0.05, 0.05, 0.06), 0.0, 0)
	var neon := _node_box(w.geo_root, Vector3(3.4, 0.08, 0.05), Vector3(258.0, 4.0, bz1 + 0.24), chase_mat(Color(1.0, 0.3, 0.6)))
	fx.chases.append(neon)
	w.label("VIP", Vector3(258.0, 4.25, bz1 + 0.26), 70, Color(1.0, 0.45, 0.75), 0.0, 8)
	# VIP barı (bölme duvarının önünde)
	var bar_x := 235.6
	w.box(Vector3(1.0, 1.1, 6.0), Vector3(bar_x, 0.68, cz), black)
	w.box(Vector3(1.2, 0.06, 6.2), Vector3(bar_x, 1.25, cz), gold, false)
	w.box(Vector3(0.35, 2.4, 6.0), Vector3(px + 0.35, 1.4, cz), black, false)
	for row in 2:
		for k in 14:
			var bc := Color.from_hsv(fmod(k * 0.17 + row * 0.4, 1.0), 0.6, 0.9)
			w.cylinder(0.06, 0.3, Vector3(px + 0.45, 1.25 + row * 0.7, cz - 2.6 + k * 0.4), Tex.emissive_mat(bc, 0.6), false)
	for k in 4:
		w.cylinder(0.25, 0.75, Vector3(bar_x + 1.1, 0.5, cz - 2.1 + k * 1.4), gold, true)
	# bitkiler ve lambalar
	for p in [Vector3(244.5, 0, -208.2), Vector3(272.5, 0, -208.2), Vector3(233.2, 0, -218.3), Vector3(281.0, 0, -218.3)]:
		w.cylinder(0.35, 0.7, p + Vector3(0, 0.48, 0), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.6), true)
		w.sphere(0.6, p + Vector3(0, 1.3, 0), Tex.color_mat(Color(0.12, 0.34, 0.18), 0.9))
	# sanatçı odası: ışıklı aynalar, kıyafet askısı, kanepe
	for k in 3:
		var mx := 215.0 + k * 3.2
		w.box(Vector3(2.4, 0.08, 0.6), Vector3(mx, 0.85, bz1 + 0.6), Tex.color_mat(Color(0.85, 0.85, 0.83), 0.5))
		w.box(Vector3(1.6, 1.1, 0.04), Vector3(mx, 1.75, bz1 + 0.2), Tex.color_mat(Color(0.75, 0.82, 0.88), 0.05, 0.9), false)
		for b in 6:
			w.sphere(0.04, Vector3(mx - 0.85 + (b % 2) * 1.7, 1.3 + (b / 2) * 0.45, bz1 + 0.24), w.bulb_mat)
	w.box(Vector3(0.05, 0.05, 4.0), Vector3(229.0, 1.8, cz), Tex.color_mat(Color(0.7, 0.72, 0.75), 0.3, 0.9), false)
	for k in 8:
		w.box(Vector3(0.05, 0.75, 0.5), Vector3(229.0, 1.35, cz - 1.75 + k * 0.5), Tex.color_mat(Color(0.05, 0.05, 0.06) if k % 2 else Color(0.9, 0.9, 0.88), 0.9), false)
	w.box(Vector3(4.0, 0.45, 1.0), Vector3(220.0, 0.36, -208.2), leather)
	w.box(Vector3(4.0, 0.8, 0.28), Vector3(220.0, 0.75, -207.7), leather)
	_omni(w, Vector3(222.0, 3.8, cz), 13.0, 2.2, Color(1.0, 0.88, 0.75))
	for lx in [240.0, 252.0, 264.0, 276.0]:
		_omni(w, Vector3(lx, 3.9, cz), 14.0, 2.3, Color(1.0, 0.78, 0.58))
	for lx in [244.0, 260.0, 274.0]:
		w.box(Vector3(3.0, 0.05, 0.4), Vector3(lx, 4.55, cz), w.bulb_mat, false)
	# oyun noktaları
	w.points["konser_vip"] = Vector3(268.0, 0, -210.8)
	w.points["konser_vip_host"] = Vector3(257.0, 0.13, -213.6)
	w.points["konser_vip_kapi"] = Vector3(277.75, 0, -205.2)
	w.points["konser_vip_bar"] = Vector3(bar_x + 1.0, 0, cz)
	w.points["konser_vip_barmen"] = Vector3(px + 1.15, 0, cz)

static func _exterior(w, fx, cx: float, x0: float, x1: float, z0: float, z1: float) -> void:
	var clad := tex_mat(cladding_tex(), Vector3(4, 4, 4), 0.45, Color(0.85, 0.88, 0.95), 0.55)
	var black := Tex.color_mat(Color(0.03, 0.03, 0.035), 0.5)
	var gold := Tex.color_mat(Color(0.88, 0.66, 0.18), 0.35, 0.8)
	var steel := Tex.color_mat(Color(0.55, 0.57, 0.6), 0.35, 0.85)
	var zf := z1 + 0.31   # ön cephenin dış yüzü
	# metal kaplama: kapının iki yanında, ön yüzün üzerine ince kabuk
	for side in [-1.0, 1.0]:
		w.box(Vector3(38.5, 7.6, 0.08), Vector3(cx + side * 26.5, 3.8, zf + 0.05), clad, false)
		# dikey ışık çizgileri (kanatlar)
		for i in 9:
			var x: float = cx + side * (9.0 + i * 4.4)
			if absf(x - cx) > 22.0 and absf(x - cx) < 36.0:
				continue   # eski afiş panolarının arkası
			w.box(Vector3(0.12, 7.4, 0.14), Vector3(x, 3.9, zf + 0.12), Tex.emissive_mat(Color(1.0, 0.72, 0.32), 0.9), false)
	# üst LED bant (hareketli) ve kornişler
	var band := _node_box(w.geo_root, Vector3(91.0, 0.55, 0.1), Vector3(cx, 11.0, zf + 0.12), led_mat(3.0, Vector2(16.0, 0.2)))
	fx.leds.append(band)
	w.box(Vector3(92.4, 0.35, 0.6), Vector3(cx, 11.55, zf + 0.2), black, false)
	# giriş saçağı (markiz): ışıklı kenar, altında ampul sıraları
	var cz := z1 + 3.6
	w.box(Vector3(30.0, 0.55, 7.0), Vector3(cx, 4.75, cz), black, false)
	w.box(Vector3(30.4, 0.12, 7.4), Vector3(cx, 5.08, cz), gold, false)
	var edge_m := chase_mat(Color(1.0, 0.78, 0.35))
	for e in [[Vector3(30.2, 0.28, 0.08), Vector3(cx, 4.62, cz + 3.55)], [Vector3(0.08, 0.28, 7.0), Vector3(cx - 15.08, 4.62, cz)], [Vector3(0.08, 0.28, 7.0), Vector3(cx + 15.08, 4.62, cz)]]:
		var mi := _node_box(w.geo_root, e[0], e[1], edge_m)
		fx.chases.append(mi)
	for row in 3:
		for k in 14:
			w.box(Vector3(0.16, 0.06, 0.16), Vector3(cx - 13.0 + k * 2.0, 4.44, cz - 2.2 + row * 2.2), w.bulb_mat, false)
	for side in [-1.0, 1.0]:
		w.box(Vector3(0.3, 4.4, 0.3), Vector3(cx + side * 14.2, 2.2, cz + 3.2), steel, false)
	w.label("BULVAR ORKESTRASI · CANLI", Vector3(cx, 5.75, cz + 3.3), 70, Color(1.0, 0.93, 0.75), 0.0, 8)
	# bilet kuyruğu: direkler + kırmızı ip — yalnız sağda (solda salona giden araç yolu var)
	var rope := Tex.color_mat(Color(0.55, 0.05, 0.08), 0.6)
	w.box(Vector3(12.0, 0.03, 1.2), Vector3(cx, 0.03, z1 + 0.6), Tex.color_mat(Color(0.45, 0.05, 0.08), 0.95), false)
	for lane in 3:
		var lx: float = cx + 7.0 + lane * 1.8
		for k in 6:
			var pz: float = z1 + 1.5 + k * 2.0
			w.cylinder(0.05, 1.0, Vector3(lx, 0.5, pz), gold, false)
			w.sphere(0.07, Vector3(lx, 1.02, pz), gold)
			w.cylinder(0.2, 0.04, Vector3(lx, 0.02, pz), steel, false)
			if k < 5:
				w.box(Vector3(0.04, 0.04, 2.0), Vector3(lx, 0.88, pz + 1.0), rope, false)
	# LED afiş kuleleri (girişin iki yanında)
	for side in [-1.0, 1.0]:
		var px: float = cx + side * 19.5
		var pz2 := z1 + 0.65   # cepheye yaslı (önünden yol geçiyor)
		w.box(Vector3(4.6, 9.4, 0.6), Vector3(px, 4.7, pz2), black)
		var scr := _node_box(w.geo_root, Vector3(4.0, 8.0, 0.06), Vector3(px, 5.0, pz2 + 0.33), led_mat(side * 7.0, Vector2(0.5, 1.0)))
		fx.leds.append(scr)
		w.label("BULVAR\nORKESTRASI\nCANLI", Vector3(px, 5.6, pz2 + 0.4), 58, Color(1, 0.95, 0.8), 0.0, 10)
		w.label("PERŞEMBE · PAZAR\n18.00", Vector3(px, 2.0, pz2 + 0.4), 26, Color(1, 0.86, 0.45), 0.0, 6)
		w.box(Vector3(4.8, 0.2, 0.8), Vector3(px, 9.5, pz2), gold, false)
	# cephe aydınlatması: yerden yukarı spotlar
	for k in 4:
		var sx: float = cx + (-36.0 + k * 24.0)
		w.box(Vector3(0.5, 0.25, 0.4), Vector3(sx, 0.13, zf + 0.3), black, false)
		var sp := SpotLight3D.new()
		sp.position = Vector3(sx, 0.4, zf + 0.4)
		sp.rotation_degrees = Vector3(75, 0, 0)
		sp.spot_range = 14.0
		sp.spot_angle = 28.0
		sp.light_energy = 2.2
		sp.light_color = Color(1.0, 0.55, 0.3) if k % 2 == 0 else Color(0.45, 0.4, 1.0)
		sp.distance_fade_enabled = true
		sp.distance_fade_begin = 80.0
		sp.distance_fade_length = 15.0
		w.geo_root.add_child(sp)
	# saksılar, banklar, çöp kutuları, bisiklet parkı
	var pot := Tex.color_mat(Color(0.2, 0.21, 0.23), 0.7)
	var leaf := Tex.color_mat(Color(0.12, 0.32, 0.16), 0.9)
	for side in [1.0]:
		for k in 3:
			var p := Vector3(cx + side * (25.0 + k * 7.0), 0, z1 + 4.0)
			w.box(Vector3(1.6, 0.8, 1.6), p + Vector3(0, 0.4, 0), pot)
			w.sphere(0.9, p + Vector3(0, 1.5, 0), leaf)
			w.cylinder(0.08, 0.8, p + Vector3(0, 0.95, 0), Tex.color_mat(Color(0.3, 0.2, 0.12)), false)
		var bp := Vector3(cx + side * 28.5, 0, z1 + 8.0)
		w.box(Vector3(3.0, 0.08, 0.6), bp + Vector3(0, 0.48, 0), w.m_wood, false)
		w.box(Vector3(3.0, 0.5, 0.06), bp + Vector3(0, 0.8, -0.28), w.m_wood, false)
		for bx in [-1.3, 1.3]:
			w.box(Vector3(0.08, 0.48, 0.55), bp + Vector3(bx, 0.24, 0), steel, false)
		w.cylinder(0.3, 0.9, Vector3(cx + side * 32.0, 0.45, z1 + 8.0), steel, true)
	# yan duvarda grafiti (dış yüz)
	var graf: StandardMaterial3D = Tex.pbr("graffiti", Vector3(9, 9, 9), null, 0.85)
	w.box(Vector3(0.06, 6.0, 40.0), Vector3(x0 - 0.34, 3.2, -118.0), graf, false)
	# yemek kamyoneti (girişin sağında)
	_food_truck(w, Vector3(cx + 38.0, 0, z1 + 12.0))
	# ip ışıkları: saçaktan direklere
	for side in [-1.0, 1.0]:
		for k in 10:
			var t := float(k) / 9.0
			var p := Vector3(cx + side * (15.0 + t * 14.0), 4.5 - sin(t * PI) * 0.8 - t * 1.2, z1 + 6.0 + t * 1.5)
			w.sphere(0.07, p, w.bulb_mat)
	_omni(w, Vector3(cx, 4.0, z1 + 4.0), 18.0, 1.6, Color(1.0, 0.8, 0.55))

static func _food_truck(w, p: Vector3) -> void:
	var body := Tex.color_mat(Color(0.95, 0.75, 0.12), 0.5)
	var dark := Tex.color_mat(Color(0.08, 0.08, 0.09), 0.6)
	var steel := Tex.color_mat(Color(0.7, 0.72, 0.75), 0.3, 0.9)
	w.box(Vector3(6.4, 2.6, 2.5), p + Vector3(0, 1.75, 0), body)
	w.box(Vector3(2.0, 1.6, 2.4), p + Vector3(-4.1, 1.25, 0), body)
	w.box(Vector3(0.05, 0.8, 2.0), p + Vector3(-5.12, 1.6, 0), Tex.color_mat(Color(0.3, 0.45, 0.55, 0.6), 0.1), false)
	w.box(Vector3(4.2, 1.2, 0.05), p + Vector3(0.4, 2.0, 1.27), dark, false)
	w.box(Vector3(4.6, 0.08, 1.2), p + Vector3(0.4, 3.0, 1.8), body, false)
	w.box(Vector3(4.2, 0.08, 0.5), p + Vector3(0.4, 1.35, 1.5), steel, false)
	w.label("DÖNER · AYRAN", Vector3(0.4, 3.35, 1.3) + p, 40, Color(0.75, 0.08, 0.06), 0.0, 6)
	for wx in [-3.8, 1.8]:
		for wz in [-1.15, 1.15]:
			w.cylinder(0.42, 0.3, p + Vector3(wx, 0.42, wz), dark, false)
	w.box(Vector3(7.6, 0.1, 3.0), p + Vector3(-0.6, 0.45, 0), dark, false)

static func _interior(w, fx, cx: float, x0: float, x1: float, z0: float, z1: float) -> void:
	var acoustic := tex_mat(acoustic_tex(), Vector3(2.4, 2.4, 2.4), 0.95)
	var black := Tex.color_mat(Color(0.025, 0.025, 0.03), 0.55)
	var alu := Tex.color_mat(Color(0.72, 0.74, 0.77), 0.3, 0.9)
	var gold := Tex.color_mat(Color(0.88, 0.66, 0.18), 0.35, 0.8)
	var cz := (z0 + z1) * 0.5
	# zemin: cilalı beton (salon), dans alanı biraz daha koyu
	w.box(Vector3(90.8, 0.02, 69.0), Vector3(cx, 0.142, -147.5), floor_mat(), false)
	# yan duvarlar: akustik paneller (iç yüzler) + yatay LED şeritler
	for side in [-1.0, 1.0]:
		var wx: float = (x0 + 0.33) if side < 0 else (x1 - 0.33)
		w.box(Vector3(0.05, 7.5, 70.0), Vector3(wx, 4.3, -147.0), acoustic, false)
		for y in [0.9, 8.3]:
			var strip := _node_box(w.geo_root, Vector3(0.05, 0.08, 70.0), Vector3(wx - side * 0.04, y, -147.0), chase_mat(Color(0.95, 0.25, 0.55) if y < 2 else Color(0.35, 0.55, 1.0)))
			fx.chases.append(strip)
	w.box(Vector3(275.8 - 190.6, 9.0, 0.05), Vector3((190.6 + 275.8) * 0.5, 5.0, z0 + 0.34), acoustic, false)
	w.box(Vector3(281.4 - 279.7, 9.0, 0.05), Vector3((279.7 + 281.4) * 0.5, 5.0, z0 + 0.34), acoustic, false)
	w.box(Vector3(4.0, 5.6, 0.05), Vector3(277.75, 6.2, z0 + 0.34), acoustic, false)
	# sahne: siyah etek, LED kenar, davul platformu, DJ masası, monitör hoparlörler
	w.box(Vector3(62.2, 1.2, 0.06), Vector3(cx, 0.75, -184.47), black, false)
	var edge := _node_box(w.geo_root, Vector3(62.0, 0.1, 0.08), Vector3(cx, 1.42, -184.42), chase_mat(Color(1.0, 0.85, 0.5)))
	fx.chases.append(edge)
	w.box(Vector3(8.0, 0.6, 5.0), Vector3(cx + 9.0, 1.75, -199.0), black)
	w.box(Vector3(8.2, 0.06, 5.2), Vector3(cx + 9.0, 2.07, -199.0), alu, false)
	_drums(w, Vector3(cx + 9.0, 2.1, -199.0))
	w.box(Vector3(5.0, 1.1, 1.4), Vector3(cx - 9.0, 2.0, -198.0), black)
	var dj := _node_box(w.geo_root, Vector3(4.8, 0.9, 0.04), Vector3(cx - 9.0, 2.0, -197.28), led_mat(11.0, Vector2(2.0, 0.4)))
	fx.leds.append(dj)
	w.box(Vector3(1.2, 0.08, 0.7), Vector3(cx - 10.2, 2.59, -198.0), alu, false)
	w.box(Vector3(1.2, 0.08, 0.7), Vector3(cx - 7.8, 2.59, -198.0), alu, false)
	for k in 6:
		w.box(Vector3(1.0, 0.5, 0.7), Vector3(cx - 15.0 + k * 6.0, 1.7, -185.4), black, false)
	# dev LED ekran (arka duvar) — mevcut düz ekranın önüne
	var wall := _node_box(w.geo_root, Vector3(40.0, 8.4, 0.08), Vector3(cx, 6.6, -205.4), led_mat(0.0, Vector2(4.0, 1.0)))
	fx.leds.append(wall)
	w.box(Vector3(41.0, 0.3, 0.3), Vector3(cx, 10.95, -205.3), black, false)
	w.box(Vector3(41.0, 0.3, 0.3), Vector3(cx, 2.25, -205.3), black, false)
	# yan ekranlar (sahnenin iki yanında, açılı)
	for side in [-1.0, 1.0]:
		var sx: float = cx + side * 36.0
		var scr := _node_box(w.geo_root, Vector3(9.0, 5.2, 0.08), Vector3(sx, 7.2, -188.0), led_mat(side * 5.0, Vector2(1.6, 1.0)))
		scr.rotation.y = -side * 0.35
		fx.leds.append(scr)
		var fr := _node_box(w.geo_root, Vector3(9.4, 5.6, 0.2), Vector3(sx, 7.2, -188.1), black)
		fr.rotation.y = -side * 0.35
	# truss: iki kule + ön ve arka yatay truss
	for side in [-1.0, 1.0]:
		truss(w, Vector3(cx + side * 31.5, 1.45, -186.0), Vector3(cx + side * 31.5, 10.8, -186.0), alu)
		truss(w, Vector3(cx + side * 31.5, 1.45, -201.0), Vector3(cx + side * 31.5, 10.8, -201.0), alu)
		truss(w, Vector3(cx + side * 31.5, 10.8, -186.0), Vector3(cx + side * 31.5, 10.8, -201.0), alu)
	truss(w, Vector3(cx - 31.5, 10.8, -186.0), Vector3(cx + 31.5, 10.8, -186.0), alu)
	truss(w, Vector3(cx - 31.5, 10.8, -201.0), Vector3(cx + 31.5, 10.8, -201.0), alu)
	# asılı hoparlör dizileri (line array)
	for side in [-1.0, 1.0]:
		var ax: float = cx + side * 26.0
		for k in 7:
			var y := 10.0 - k * 0.55
			w.box(Vector3(1.6, 0.48, 0.9), Vector3(ax, y, -183.6 + k * 0.05), black, false)
			w.box(Vector3(1.45, 0.34, 0.02), Vector3(ax, y, -183.13 + k * 0.05), Tex.color_mat(Color(0.12, 0.12, 0.13), 0.9), false)
		w.box(Vector3(0.05, 1.0, 0.05), Vector3(ax, 10.6, -183.6), alu, false)
		# yer subwoofer'ları
		for k in 3:
			w.box(Vector3(1.4, 1.0, 1.0), Vector3(cx + side * (24.5 + k * 1.5), 0.65, -182.9), black)
	# hareketli başlıklar + ışık hüzmeleri (konser saatinde canlanır)
	var cols := [Color(0.25, 0.5, 1.0), Color(1.0, 0.25, 0.55), Color(1.0, 0.8, 0.4), Color(0.35, 1.0, 0.7)]
	for k in 10:
		var hx := cx - 27.0 + k * 6.0
		var head := Node3D.new()
		head.position = Vector3(hx, 10.35, -186.0)
		w.geo_root.add_child(head)
		_node_box(head, Vector3(0.45, 0.5, 0.45), Vector3.ZERO, black)
		var col: Color = cols[k % cols.size()]
		var lens := _node_box(head, Vector3(0.3, 0.05, 0.3), Vector3(0, -0.27, 0), Tex.emissive_mat(col, 3.0))
		var cone := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.12
		cm.bottom_radius = 2.4
		cm.height = 18.0
		cm.radial_segments = 16
		cm.rings = 1
		cm.cap_top = false
		cm.cap_bottom = false
		cone.mesh = cm
		cone.material_override = beam_mat(col)
		cone.position = Vector3(0, -9.2, 0)
		cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		head.add_child(cone)
		fx.heads.append([head, float(k)])
	# tavan: ışık ızgarası (salonun üstünde ince truss'lar)
	for z in [-170.0, -150.0, -130.0]:
		truss(w, Vector3(cx - 40.0, 10.9, z), Vector3(cx + 40.0, 10.9, z), alu, 0.32)
		for k in 9:
			var px: float = cx - 36.0 + k * 9.0
			w.box(Vector3(0.35, 0.4, 0.35), Vector3(px, 10.5, z), black, false)
			w.box(Vector3(0.24, 0.04, 0.24), Vector3(px, 10.29, z), Tex.emissive_mat(Color(1.0, 0.85, 0.65), 2.0), false)
	# barlar: arka raflar, ışıklı şişeler, neon tabela
	for side in [-1.0, 1.0]:
		var bx: float = cx + side * 36.0
		var shelf_x: float = bx + side * 5.6   # barmen için arada 1,4 m
		w.box(Vector3(0.4, 3.0, 14.0), Vector3(shelf_x, 1.5, -139.0), black, false)
		for row in 3:
			w.box(Vector3(0.5, 0.05, 13.6), Vector3(shelf_x - side * 0.1, 1.0 + row * 0.75, -139.0), gold, false)
			for k in 22:
				var bz := -145.5 + k * 0.6
				var bc := Color.from_hsv(fmod(k * 0.137 + row * 0.31, 1.0), 0.65, 0.9)
				w.cylinder(0.07, 0.34, Vector3(shelf_x - side * 0.15, 1.2 + row * 0.75, bz), Tex.emissive_mat(bc, 0.6), false)
		var neon := _node_box(w.geo_root, Vector3(0.06, 0.08, 9.0), Vector3(shelf_x - side * 0.22, 3.2, -139.0), chase_mat(Color(1.0, 0.3, 0.6)))
		fx.chases.append(neon)
		w.label("BAR", Vector3(shelf_x - side * 0.25, 3.7, -139.0), 64, Color(1.0, 0.45, 0.75), side * -PI * 0.5, 8)
	# fuaye: merch standı
	var mx := cx + 20.0
	var mz := -100.0
	w.box(Vector3(6.0, 1.0, 1.2), Vector3(mx, 0.65, mz), black)
	w.box(Vector3(6.2, 0.06, 1.4), Vector3(mx, 1.18, mz), gold, false)
	w.box(Vector3(6.0, 2.6, 0.2), Vector3(mx, 1.45, mz - 2.2), black)   # v0.42.2: panonun içinden geçiliyordu
	for k in 6:
		var shirt := Tex.color_mat(Color(0.92, 0.92, 0.9) if k % 2 == 0 else Color(0.06, 0.06, 0.07), 0.9)
		w.box(Vector3(0.75, 0.85, 0.05), Vector3(mx - 2.25 + k * 0.9, 1.9, mz - 2.08), shirt, false)
	for k in 5:
		w.box(Vector3(0.5, 0.06, 0.4), Vector3(mx - 2.0 + k * 1.0, 1.25, mz), Tex.color_mat(Color(0.06, 0.06, 0.07) if k % 2 else Color(0.9, 0.9, 0.88), 0.9), false)
	w.label("MERCH", Vector3(mx, 3.1, mz - 2.05), 40, Color(1.0, 0.86, 0.5), 0.0, 6)

static func _drums(w, p: Vector3) -> void:
	var shell := Tex.color_mat(Color(0.55, 0.06, 0.08), 0.3, 0.3)
	var chrome := Tex.color_mat(Color(0.8, 0.8, 0.82), 0.2, 1.0)
	var skin := Tex.color_mat(Color(0.9, 0.88, 0.82), 0.8)
	w.cylinder(0.32, 0.5, p + Vector3(0, 0.34, 0.2), shell, false)
	for t in [[-0.45, 0.75, 0.14], [0.4, 0.75, 0.13], [0.75, 0.55, 0.2]]:
		w.cylinder(t[2], 0.22, p + Vector3(t[0], t[1], 0.0), shell, false)
		w.cylinder(t[2] + 0.005, 0.01, p + Vector3(t[0], t[1] + 0.115, 0.0), skin, false)
	for c in [[-0.9, 1.2], [0.95, 1.25], [-0.2, 1.35]]:
		w.cylinder(0.012, c[1], p + Vector3(c[0], c[1] * 0.5, -0.2), chrome, false)
		w.cylinder(0.26, 0.012, p + Vector3(c[0], c[1], -0.2), Tex.color_mat(Color(0.85, 0.7, 0.3), 0.25, 0.9), false)
	w.cylinder(0.2, 0.5, p + Vector3(0, 0.25, -0.8), Tex.color_mat(Color(0.05, 0.05, 0.05), 0.8), false)
