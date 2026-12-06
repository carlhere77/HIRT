class_name Sea
extends Node
## v0.84.0: Yapay deniz — Yeni Doğu Bölgesi'ne giden Bağlantı Yolu'nun iki yanı, bölgenin çevresi ve haritanın doğusundaki
## tüm boşluk denizle dolar.
##  * Su yüzeyi: y = −0,9. Normal/köpük dokusu (assets/tex/deniz_n.png) Tessendorf okyanus spektrumuyla (Blender'ın Ocean
##    değiştiricisiyle aynı yöntem, FFT) üretildi: dikişsiz, rüzgâr yönlü dalga deseni + dalga tepelerinde köpük.
##  * Oyuncunun çevresinde 320 m'lik ince örgülü yama Gerstner dalgalarıyla gerçekten dalgalanır (yüzerken iner çıkar),
##    ötesinde dev düz yüzey aynı gölgelendiriciyle ufka kadar uzanır. x < 200 (şehir altı, yeraltı otoparkı) çizilmez.
##  * Deniz tabanı y = −7 (çarpışmalı, kum). Kıyılar: beton rıhtım duvarı + dalgakıran kayaları + korkuluk + merdivenler,
##    Bağlantı Yolu'nun güneyinde kumsal (şemsiye, şezlong, cankurtaran kulesi, şamandıra hattı) ve ahşap iskele.
##  * Yüzme: oyuncu suya girince yüzer (player.gd _swim); merdivenlerden ya da kumsaldan çıkılır. Suya giren araç batar.

const Y: = -0.9
const FLOOR: = -7.0
const MIN_X: = 200.0
const NEAR: = 320.0

static var active: Sea = null
static var _water_mat: ShaderMaterial = null
static var _far_mat: ShaderMaterial = null

var main: Node
var near_mi: MeshInstance3D
var far_mi: MeshInstance3D

## suyun içinde mi (ayaklar yüzeyin 1,1 m altında). Doğudaki tüm kara yüzeyleri y ≥ −0,1.
static func in_water(p: Vector3) -> bool:
	return p.x > MIN_X - 1.0 and p.y < Y - 1.1 and p.y > FLOOR - 3.0

## dalga yüksekliği (gölgelendiricideki Gerstner ile aynı) — yüzerken baş suyun üstünde kalsın
static func wave_h(x: float, z: float, t: float) -> float:
	var h: = 0.0
	h += 0.16 * sin(0.21 * (x * 0.94 + z * 0.34) + t * 1.45)
	h += 0.09 * sin(0.37 * (x * -0.42 + z * 0.91) + t * 1.9)
	h += 0.05 * sin(0.71 * (x * 0.7 + z * -0.71) + t * 2.6)
	return h

const SHADER: = """
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_always, specular_schlick_ggx;
uniform sampler2D wave_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 deep_col : source_color = vec4(0.008, 0.06, 0.11, 1.0);
uniform vec4 mid_col : source_color = vec4(0.02, 0.17, 0.24, 1.0);
uniform vec4 foam_col : source_color = vec4(0.92, 0.95, 0.96, 1.0);
uniform float min_x = 200.0;
uniform bool waves = false;
uniform vec2 near_center = vec2(0.0);
uniform float near_half = 0.0;
varying vec3 wpos;
varying float crest;
varying vec3 wnrm;

float edge_fade(vec2 p) {
	vec2 d = abs(p - near_center) / max(near_half, 1.0);
	return clamp((1.0 - max(d.x, d.y)) * 4.0, 0.0, 1.0);
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME;
	float h = 0.0;
	vec2 g = vec2(0.0);
	if (waves) {
		float f = edge_fade(w.xz);
		vec2 d1 = vec2(0.94, 0.34); vec2 d2 = vec2(-0.42, 0.91); vec2 d3 = vec2(0.7, -0.71);
		float p1 = 0.21 * dot(w.xz, d1) + t * 1.45;
		float p2 = 0.37 * dot(w.xz, d2) + t * 1.9;
		float p3 = 0.71 * dot(w.xz, d3) + t * 2.6;
		h = (0.16 * sin(p1) + 0.09 * sin(p2) + 0.05 * sin(p3)) * f;
		g = (0.16 * 0.21 * cos(p1) * d1 + 0.09 * 0.37 * cos(p2) * d2 + 0.05 * 0.71 * cos(p3) * d3) * f;
		VERTEX.y += h;
	}
	crest = h;
	wnrm = normalize(vec3(-g.x, 1.0, -g.y));
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (wpos.x < min_x) { discard; }
	if (!waves && near_half > 0.0) {
		vec2 d = abs(wpos.xz - near_center);
		if (max(d.x, d.y) < near_half - 1.0) { discard; }   // v0.86.0: üst üste binme şeridi 6 m → 1 m (titreme)
	}
	float t = TIME;
	vec2 uv1 = wpos.xz / 38.0 + vec2(0.021, 0.008) * t;
	vec2 uv2 = mat2(vec2(0.8, -0.6), vec2(0.6, 0.8)) * (wpos.xz / 13.0) + vec2(-0.012, 0.03) * t;
	vec2 uv3 = wpos.xz / 160.0 + vec2(0.004, 0.002) * t;
	vec3 a = texture(wave_tex, uv1).rgb;
	vec3 b = texture(wave_tex, uv2).rgb;
	vec3 c = texture(wave_tex, uv3).rgb;
	vec2 s = (a.rg * 2.0 - 1.0) * 1.0 + (b.rg * 2.0 - 1.0) * 0.7 + (c.rg * 2.0 - 1.0) * 0.8;
	float dist = length(wpos - (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
	s *= mix(1.0, 0.35, clamp(dist / 900.0, 0.0, 1.0));
	vec3 n = normalize(vec3(s.x, 1.0, s.y) + vec3(wnrm.x, 0.0, wnrm.z) * 2.0);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	float foam = clamp(a.b * 0.55 + b.b * 0.25 + smoothstep(0.19, 0.28, crest) * 0.45, 0.0, 1.0);
	foam *= mix(1.0, 0.2, clamp(dist / 400.0, 0.0, 1.0));
	vec3 col = mix(deep_col.rgb, mid_col.rgb, clamp(0.35 + crest * 1.5 + s.x * 0.15, 0.0, 1.0));
	ALBEDO = mix(col, foam_col.rgb, foam * 0.6);
	ROUGHNESS = mix(0.035, 0.6, foam);
	METALLIC = 0.0;
	SPECULAR = 0.65;
	ALPHA = clamp(0.9 + fres * 0.1 + foam * 0.2, 0.0, 1.0);
}
"""

static func material(waves: bool) -> ShaderMaterial:
	if waves and _water_mat != null:
		return _water_mat
	if not waves and _far_mat != null:
		return _far_mat
	var sh: = Shader.new()
	sh.code = SHADER
	var m: = ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("wave_tex", load("res://assets/tex/deniz_n.png"))
	m.set_shader_parameter("min_x", MIN_X)
	m.set_shader_parameter("waves", waves)
	if waves:
		_water_mat = m
	else:
		_far_mat = m
	return m

# ====================================================================== dünya kurulumu (WorldBuilder aşamasında)
static func build(w) -> void:
	var t0: = Time.get_ticks_msec()
	var concrete: = Tex.pbr("concrete", Vector3(3, 3, 3), null, 0.95)
	var cap: = Tex.color_mat(Color(0.72, 0.71, 0.68), 0.85)
	var sand: = Tex.pbr("kum", Vector3(5, 5, 5), null, 1.0)
	var wet: = Tex.color_mat(Color(0.55, 0.47, 0.36), 0.35)
	var floor_m: = Tex.color_mat(Color(0.42, 0.38, 0.3), 1.0)
	# deniz tabanı (görünür kum + çarpışma)
	w.box(Vector3(4400.0, 0.4, 4400.0), Vector3(MIN_X + 2200.0, FLOOR - 0.2, -200.0), floor_m, false)
	_col(w, Vector3(4400.0, 2.0, 4400.0), Vector3(MIN_X + 2200.0, FLOOR - 1.0, -200.0))
	# iç mekân adacığı (ev, evler, hastane, Hırtiye iç mekânları denizin ortasında asılı kalmasın): kara parçası
	var dirt: = Tex.pbr("dirt", Vector3(10, 10, 10), null, 1.0)
	for r in [Rect2(398.0, -45.0, 147.0, 350.0), Rect2(320.0, 110.0, 78.0, 195.0)]:
		w.box(Vector3(r.size.x, 7.0, r.size.y), Vector3(r.get_center().x, -3.55, r.get_center().y), dirt, false)
	# ---------------------------------------------------------------- kıyılar (rıhtım duvarı + kaya + korkuluk + merdiven)
	var gx0: = YeniBolge.X0 - 12.0
	var gx1: = YeniBolge.X1 + 12.0
	var gz0: = YeniBolge.Z0 - 12.0
	var gz1: = YeniBolge.Z1 + 12.0
	# [başlangıç, bitiş, denize bakan yön]
	var edges: Array = [
		[Vector3(200.0, 0, -248.0), Vector3(300.0, 0, -248.0), Vector3(0, 0, -1)],
		[Vector3(400.0, 0, -248.0), Vector3(gx0, 0, -248.0), Vector3(0, 0, -1)],
		[Vector3(400.0, 0, -221.0), Vector3(gx0, 0, -221.0), Vector3(0, 0, 1)],
		[Vector3(gx0, 0, gz0), Vector3(gx0, 0, -248.0), Vector3(-1, 0, 0)],
		[Vector3(gx0, 0, -221.0), Vector3(gx0, 0, gz1), Vector3(-1, 0, 0)],
		[Vector3(gx0, 0, gz1), Vector3(gx1, 0, gz1), Vector3(0, 0, 1)],
		[Vector3(gx1, 0, gz0), Vector3(gx1, 0, gz1), Vector3(1, 0, 0)],
		# v0.91.0: güney rıhtımı lunapark iskelesinin bağlandığı yerde (x 800–980) açık
		[Vector3(gx0, 0, gz0), Vector3(LunaparkBuilder.X0, 0, gz0), Vector3(0, 0, -1)],
		[Vector3(LunaparkBuilder.X1, 0, gz0), Vector3(gx1, 0, gz0), Vector3(0, 0, -1)]]
	var rng: = RandomNumberGenerator.new()
	rng.seed = 8821
	var rocks: Array = [_rock_mesh(1), _rock_mesh(2), _rock_mesh(3)]
	var ladders: Array = []
	for e in edges:
		var a: Vector3 = e[0]
		var b: Vector3 = e[1]
		var out: Vector3 = e[2]
		var len_: = a.distance_to(b)
		var along: = (b - a) / len_
		var mid: = (a + b) * 0.5
		var horizontal: bool = absf(along.x) > 0.5
		# beton rıhtım yüzü: kenardan denize 0,5 m
		var wc: = mid + out * 0.5 + Vector3(0, (0.1 + FLOOR) * 0.5, 0)
		var wsz: = Vector3(len_, 0.1 - FLOOR, 1.0) if horizontal else Vector3(1.0, 0.1 - FLOOR, len_)
		w.box(wsz, wc, concrete, false)
		_col(w, wsz, wc)
		var csz: = Vector3(len_, 0.18, 1.2) if horizontal else Vector3(1.2, 0.18, len_)
		w.box(csz, mid + out * 0.45 + Vector3(0, 0.15, 0), cap, false)
		# su hizasında yosunlu koyu bant
		var bsz: = Vector3(len_, 0.6, 0.02) if horizontal else Vector3(0.02, 0.6, len_)
		w.box(bsz, mid + out * 1.01 + Vector3(0, Y - 0.1, 0), Tex.color_mat(Color(0.16, 0.2, 0.15), 0.7), false)
		# korkuluk: 2 m arayla dikme + iki boru (çarpışma 1,15 m)
		_railing(w, a + out * 0.25, b + out * 0.25, along)
		var rsz: = Vector3(len_, 1.15, 0.12) if horizontal else Vector3(0.12, 1.15, len_)
		_col(w, rsz, mid + out * 0.25 + Vector3(0, 0.15 + 0.575, 0))
		# dalgakıran kayaları (su hizasında, duvarın dibinde)
		var d: = 0.0
		while d < len_:
			var p: = a + along * d + out * rng.randf_range(1.5, 3.2)
			var sc: = rng.randf_range(0.8, 1.9)
			var xf: = Transform3D(Basis(Vector3(rng.randf(), rng.randf(), rng.randf()).normalized(), rng.randf_range(0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.6, 0.95), sc)), p + Vector3(0, Y - 0.35 * sc + rng.randf_range(-0.2, 0.25), 0))
			w.inst("deniz_kaya_%d" % (int(d) % 3), rocks[int(d) % 3], xf, 240.0, false, Color.WHITE, 100.0)
			d += rng.randf_range(1.6, 2.8)
		# merdivenler: 90 m arayla
		var md: = 30.0
		while md < len_ - 10.0:
			var lp: = a + along * md
			_ladder(w, lp, out, along)
			ladders.append({"su": lp + out * 1.3 + Vector3(0, Y, 0), "ust": lp - out * 1.2 + Vector3(0, 0.3, 0)})
			md += 90.0
	# ---------------------------------------------------------------- kumsal (Bağlantı Yolu'nun güneyi, x 300–394)
	var bx0: = 300.0
	var bx1: = 394.0
	var bang: = atan2(0.12 - FLOOR, 62.0)
	var blen: = sqrt(62.0 * 62.0 + pow(0.12 - FLOOR, 2.0))
	var bc: = Vector3((bx0 + bx1) * 0.5, (0.12 + FLOOR) * 0.5 - 0.25, -248.0 - 31.0)
	var bxf: = Transform3D(Basis(Vector3.RIGHT, -bang), bc)
	_slope_box(w, Vector3(bx1 - bx0, 0.5, blen), bxf, sand)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(bx1 - bx0, 0.5, blen)
	cs.shape = bs
	cs.transform = bxf
	w._static_body.add_child(cs)
	# ıslak kum bandı (su çizgisi) ve kumsal yan duvarları
	var zw: = -248.0 - (0.12 - Y) / tan(bang)
	_slope_box(w, Vector3(bx1 - bx0, 0.02, 5.0), Transform3D(Basis(Vector3.RIGHT, -bang), Vector3((bx0 + bx1) * 0.5, Y + 0.02, zw + 0.5)), wet)
	for sx in [bx0, bx1]:
		if sx == bx1:
			# v0.88.0: doğu duvarı iskelenin hemen yanında; kum suya girdikten sonra duvar su altında kalır
			# (yoksa iskelenin T başını kesen gri bir set gibi denize uzanıyordu)
			var zc: = zw - 2.0
			var lw: = -248.0 - zc
			w.box(Vector3(1.0, 0.1 - FLOOR, lw), Vector3(sx + 0.5, (0.1 + FLOOR) * 0.5, -248.0 - lw * 0.5), concrete, false)
			_col(w, Vector3(1.0, 0.1 - FLOOR, lw), Vector3(sx + 0.5, (0.1 + FLOOR) * 0.5, -248.0 - lw * 0.5))
			var top: = Y - 0.6
			w.box(Vector3(1.0, top - FLOOR, 62.0 - lw), Vector3(sx + 0.5, (top + FLOOR) * 0.5, zc - (62.0 - lw) * 0.5), concrete, false)
			continue
		w.box(Vector3(1.0, 0.1 - FLOOR, 62.0), Vector3(sx + (-0.5 if sx == bx0 else 0.5), (0.1 + FLOOR) * 0.5, -279.0), concrete, false)
		_col(w, Vector3(1.0, 0.1 - FLOOR, 62.0), Vector3(sx + (-0.5 if sx == bx0 else 0.5), (0.1 + FLOOR) * 0.5, -279.0))
	# kumsal donatısı: şemsiye + iki şezlong, cankurtaran kulesi, şamandıra hattı
	var cols: = [Color(0.85, 0.15, 0.12), Color(0.1, 0.35, 0.75), Color(0.98, 0.75, 0.1), Color(0.1, 0.6, 0.45)]
	for k in 6:
		var x: = bx0 + 10.0 + k * 13.0
		var z: = -252.0 - (k % 2) * 4.0
		var y0: = _beach_y(z, bang)
		w.cylinder(0.035, 2.3, Vector3(x, y0 + 1.15, z), Tex.color_mat(Color(0.9, 0.9, 0.88), 0.4), false)
		w.cylinder(1.25, 0.45, Vector3(x, y0 + 2.2, z), Tex.color_mat(cols[k % 4], 0.6), false, 0.03)
		for sx in [-0.6, 0.6]:
			var sp: = Vector3(x + sx, y0 + 0.28, z - 0.4)
			w.box(Vector3(0.6, 0.06, 1.8), sp, Tex.color_mat(Color(0.95, 0.95, 0.93), 0.5), false)
			w.box(Vector3(0.6, 0.06, 0.6), sp + Vector3(0, 0.25, -0.75), Tex.color_mat(Color(0.95, 0.95, 0.93), 0.5), false, 0.0)
			w.box(Vector3(0.62, 0.2, 1.7), sp + Vector3(0, -0.15, 0.0), Tex.color_mat(cols[(k + 1) % 4], 0.6), false)
	var tw: = Vector3(bx0 + 47.0, _beach_y(-262.0, bang), -262.0)
	var wood: = Tex.color_mat(Color(0.95, 0.95, 0.94), 0.5)
	for sx in [-0.9, 0.9]:
		for sz in [-0.9, 0.9]:
			w.box(Vector3(0.12, 3.0, 0.12), tw + Vector3(sx, 1.5, sz), wood, true)
	w.box(Vector3(2.2, 0.1, 2.2), tw + Vector3(0, 3.0, 0), wood, true)
	w.box(Vector3(2.2, 1.6, 2.2), tw + Vector3(0, 3.85, 0), Tex.color_mat(Color(0.85, 0.12, 0.1), 0.6), false)
	w.box(Vector3(2.5, 0.12, 2.5), tw + Vector3(0, 4.7, 0), wood, false)
	w.label("CANKURTARAN", tw + Vector3(0, 3.9, 1.12), 26, Color(1, 1, 1), 0.0, 4)
	w.cylinder(0.03, 2.0, tw + Vector3(1.1, 5.6, 1.1), wood, false)
	w.box(Vector3(0.7, 0.45, 0.02), tw + Vector3(1.45, 6.3, 1.1), Tex.color_mat(Color(0.95, 0.2, 0.1), 0.6), false)
	var bz: = -300.0
	var x: = bx0 + 4.0
	while x < bx1 - 2.0:
		w.cylinder(0.22, 0.4, Vector3(x, Y + 0.05, bz), Tex.color_mat(Color(1.0, 0.45, 0.05), 0.5), false)
		x += 4.0
	w.box(Vector3(bx1 - bx0 - 6.0, 0.03, 0.03), Vector3((bx0 + bx1) * 0.5, Y + 0.1, bz), Tex.color_mat(Color(0.9, 0.9, 0.85), 0.6), false)
	w.label("YÜZME ALANI · Kıyıdan uzaklaşmayınız", Vector3(bx0 + 20.0, 2.6, -249.0), 22, Color(1, 0.95, 0.6), PI, 6)
	# ahşap iskele (kumsalın doğu ucunda, x 395–399)
	# v0.88.0: iskele tamamlandı: kaldırımdan (z −240) iskeleye taş döşeli yol + giriş kemeri, tahta tahta güverte,
	# iki yanda ahşap korkuluk, fenerler, uçta 14 × 7 m T başı (banklar, can simidi, dürbün), T başının ucunda merdiven
	_iskele(w, ladders)
	w.points["deniz_merdivenler"] = ladders
	if OS.has_environment("HIRT_BOOT_PROBE") or OS.has_environment("HIRT_SCEN"):
		print("DENIZ merdiven=%d (%d ms)" % [ladders.size(), Time.get_ticks_msec() - t0])

static func _iskele(w, ladders: Array) -> void:
	var plank_a: = Tex.color_mat(Color(0.52, 0.37, 0.22), 0.75)
	var plank_b: = Tex.color_mat(Color(0.46, 0.32, 0.19), 0.75)
	var pile_m: = Tex.color_mat(Color(0.3, 0.21, 0.12), 0.85)
	var rail_m: = Tex.color_mat(Color(0.93, 0.92, 0.88), 0.55)
	var stone: = Tex.pbr("pavement", Vector3(1.5, 1.5, 1.5), null, 0.9)
	var curb: = Tex.color_mat(Color(0.72, 0.71, 0.68), 0.85)
	var X: = 397.0
	var ZA: = -240.0        # kaldırım kenarı
	var ZQ: = -248.5        # rıhtım çizgisi / güverte başı
	var ZT0: = -283.5       # T başı başlangıcı
	var ZT1: = -290.5       # T başı ucu
	var TX: = 7.0           # T başı yarı genişliği
	# --- kaldırımdan iskeleye yol (yüzey 0,1 = güverte hizası) + bordür taşları
	w.box(Vector3(4.0, 0.1, ZA - ZQ), Vector3(X, 0.05, (ZA + ZQ) * 0.5), stone, false)
	_col(w, Vector3(4.0, 0.1, ZA - ZQ), Vector3(X, 0.05, (ZA + ZQ) * 0.5))
	for sx in [-2.1, 2.1]:
		w.box(Vector3(0.2, 0.16, ZA - ZQ), Vector3(X + sx, 0.08, (ZA + ZQ) * 0.5), curb, false)
	# giriş kemeri: iki beyaz direk + ahşap kiriş + tabela
	for sx in [-2.35, 2.35]:
		w.box(Vector3(0.35, 3.6, 0.35), Vector3(X + sx, 1.8, -241.0), rail_m, true)
		w.box(Vector3(0.5, 0.25, 0.5), Vector3(X + sx, 3.72, -241.0), plank_b, false)
	w.box(Vector3(5.4, 0.6, 0.18), Vector3(X, 3.3, -241.0), Tex.color_mat(Color(0.1, 0.32, 0.6), 0.5), false)
	w.label("SAHİLKENT İSKELESİ", Vector3(X, 3.32, -240.9), 30, Color(1, 1, 1), 0.0, 4).visibility_range_end = 120.0
	w.label("SAHİLKENT İSKELESİ", Vector3(X, 3.32, -241.1), 30, Color(1, 1, 1), PI, 4).visibility_range_end = 120.0
	# --- güverte: 0,5 m'lik tahtalar, iki ton, aralarında 4 cm boşluk (tek çarpışma kutusu)
	var z: = ZQ
	var k: = 0
	while z > ZT0 + 0.01:
		w.box(Vector3(4.0, 0.2, 0.46), Vector3(X, 0.0, z - 0.25), plank_a if k % 3 != 1 else plank_b, false)
		z -= 0.5
		k += 1
	_col(w, Vector3(4.0, 0.2, ZQ - ZT0), Vector3(X, 0.0, (ZQ + ZT0) * 0.5))
	# altta iki boyuna kiriş
	for sx in [-1.6, 1.6]:
		w.box(Vector3(0.22, 0.3, ZQ - ZT0), Vector3(X + sx, -0.25, (ZQ + ZT0) * 0.5), pile_m, false)
	# kazıklar
	var zz: = ZQ - 1.5
	while zz > ZT1:
		for sx in [-1.8, 1.8]:
			w.box(Vector3(0.28, 7.2, 0.28), Vector3(X + sx, -3.5, zz), pile_m, false)
		zz -= 4.0
	# --- T başı
	z = ZT0
	k = 0
	while z > ZT1 + 0.01:
		w.box(Vector3(TX * 2.0, 0.2, 0.46), Vector3(X, 0.0, z - 0.25), plank_a if k % 3 != 1 else plank_b, false)
		z -= 0.5
		k += 1
	_col(w, Vector3(TX * 2.0, 0.2, ZT0 - ZT1), Vector3(X, 0.0, (ZT0 + ZT1) * 0.5))
	for px in [-6.5, -3.0, 3.0, 6.5]:
		for pz in [ZT0 - 0.6, ZT1 + 0.6]:
			w.box(Vector3(0.3, 7.2, 0.3), Vector3(X + px, -3.5, pz), pile_m, false)
	# --- korkuluklar (beyaz ahşap, 1 m; çarpışma 1,1 m). Merdiven ağzı T ucunun ortasında açık.
	var runs: Array = [
		[Vector3(X - 2.0, 0, ZQ), Vector3(X - 2.0, 0, ZT0)], [Vector3(X + 2.0, 0, ZQ), Vector3(X + 2.0, 0, ZT0)],
		[Vector3(X - TX, 0, ZT0), Vector3(X - 2.0, 0, ZT0)], [Vector3(X + 2.0, 0, ZT0), Vector3(X + TX, 0, ZT0)],
		[Vector3(X - TX, 0, ZT0), Vector3(X - TX, 0, ZT1)], [Vector3(X + TX, 0, ZT0), Vector3(X + TX, 0, ZT1)],
		[Vector3(X - TX, 0, ZT1), Vector3(X - 0.6, 0, ZT1)], [Vector3(X + 0.6, 0, ZT1), Vector3(X + TX, 0, ZT1)]]
	for r in runs:
		var a: Vector3 = r[0]
		var b: Vector3 = r[1]
		var L: = a.distance_to(b)
		var along: = (b - a) / L
		var mid: = (a + b) * 0.5
		var hz: bool = absf(along.x) > 0.5
		for hgt in [0.55, 1.0]:
			w.box(Vector3(L, 0.08, 0.08) if hz else Vector3(0.08, 0.08, L), mid + Vector3(0, 0.1 + hgt, 0), rail_m, false)
		var d: = 0.0
		while d <= L + 0.01:
			w.box(Vector3(0.12, 1.05, 0.12), a + along * d + Vector3(0, 0.1 + 0.52, 0), rail_m, false)
			d += 2.0 if L > 4.0 else L
		_col(w, Vector3(L, 1.1, 0.15) if hz else Vector3(0.15, 1.1, L), mid + Vector3(0, 0.1 + 0.55, 0))
	# --- fenerler (iki yanda 10 m arayla; T başı köşelerinde)
	for lz in [ZQ - 4.0, ZQ - 14.0, ZQ - 24.0, ZQ - 34.0]:
		for sx in [-1.0, 1.0]:
			_fener(w, Vector3(X + sx * 2.0, 0.1, lz))
	for c in [Vector3(X - TX, 0.1, ZT1), Vector3(X + TX, 0.1, ZT1)]:
		_fener(w, c)
	# --- T başı donatısı: 4 bank (denize bakar), can simidi panosu, dürbün
	for bx in [-5.0, -2.2, 2.2, 5.0]:
		YeniBolge._put(w, "kent_banki", Vector3(X + bx, 0.1, ZT1 + 1.6), PI, 80.0)
		YeniBolge._col(w, Vector3(1.8, 0.5, 0.5), Vector3(X + bx, 0.35, ZT1 + 1.6), PI)
	var ring_m: = Tex.color_mat(Color(0.95, 0.35, 0.1), 0.5)
	for sx in [-1.0, 1.0]:
		var rp: = Vector3(X + sx * (TX - 0.05), 1.05, ZT0 - 3.5)
		w.box(Vector3(0.06, 0.9, 0.9), rp, rail_m, false)
		w.cylinder(0.33, 0.1, rp + Vector3(-sx * 0.06, 0, 0), ring_m, false)
	var scope: = Tex.color_mat(Color(0.2, 0.42, 0.4), 0.4, 0.6)
	w.cylinder(0.07, 1.1, Vector3(X + 3.8, 0.65, ZT1 + 0.7), scope, true)
	w.box(Vector3(0.22, 0.22, 0.5), Vector3(X + 3.8, 1.3, ZT1 + 0.6), scope, false)
	w.label("Lütfen iskeleden atlamayınız", Vector3(X, 1.55, ZT0 + 0.08), 18, Color(1, 0.95, 0.6), 0.0, 4).visibility_range_end = 40.0
	# --- merdiven (T başının ucunda, ortada)
	_ladder(w, Vector3(X, 0, ZT1), Vector3(0, 0, -1), Vector3(1, 0, 0))
	ladders.append({"su": Vector3(X, Y, ZT1 - 1.3), "ust": Vector3(X, 0.4, ZT1 + 2.0)})

## iskele feneri: ince siyah direk + fener başlığı + gece ışığı
static func _fener(w, p: Vector3) -> void:
	var m: = Tex.color_mat(Color(0.12, 0.13, 0.14), 0.45, 0.6)
	w.cylinder(0.06, 3.0, p + Vector3(0, 1.5, 0), m, false)
	w.box(Vector3(0.36, 0.08, 0.36), p + Vector3(0, 3.05, 0), m, false)
	w.box(Vector3(0.28, 0.42, 0.28), p + Vector3(0, 3.3, 0), w.bulb_mat, false)
	w.box(Vector3(0.4, 0.06, 0.4), p + Vector3(0, 3.55, 0), m, false)
	var l: = OmniLight3D.new()
	l.position = p + Vector3(0, 3.3, 0)
	l.omni_range = 7.0
	l.light_energy = 0.0
	l.light_color = Color(1.0, 0.86, 0.62)
	l.shadow_enabled = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.0
	l.distance_fade_length = 15.0
	w.geo_root.add_child(l)
	w.night_lights.append(l)

static func _beach_y(z: float, bang: float) -> float:
	return 0.12 - (-248.0 - z) * tan(bang)

static func _col(w, size: Vector3, center: Vector3) -> void:
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = center
	w._static_body.add_child(cs)

static func _slope_box(w, size: Vector3, xf: Transform3D, mat: Material) -> void:
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.transform = xf
	w.geo_root.add_child(mi)

static func _railing(w, a: Vector3, b: Vector3, along: Vector3) -> void:
	var steel: = Tex.color_mat(Color(0.75, 0.77, 0.8), 0.3, 0.8)
	var len_: = a.distance_to(b)
	var mid: = (a + b) * 0.5
	var horizontal: bool = absf(along.x) > 0.5
	for hgt in [0.65, 1.15]:
		w.box(Vector3(len_, 0.05, 0.05) if horizontal else Vector3(0.05, 0.05, len_), mid + Vector3(0, 0.24 + hgt, 0), steel, false)
	var d: = 0.0
	while d <= len_:
		w.box(Vector3(0.06, 1.15, 0.06), a + along * d + Vector3(0, 0.24 + 0.575, 0), steel, false)
		d += 2.0

static func _ladder(w, p: Vector3, out: Vector3, along: Vector3) -> void:
	var steel: = Tex.color_mat(Color(0.7, 0.72, 0.74), 0.35, 0.8)
	var base: = p + out * 1.08
	for s in [-0.25, 0.25]:
		w.box(Vector3(0.05, 3.0, 0.05), base + along * s + Vector3(0, -1.2, 0), steel, false)
		# üstte tutamak yayları
		w.box(Vector3(0.05, 0.9, 0.05), p + out * 0.75 + along * s + Vector3(0, 0.75, 0), steel, false)
	var y: = 0.0
	while y > Y - 2.0:
		w.box(Vector3(0.5, 0.04, 0.04) if absf(along.x) > 0.5 else Vector3(0.04, 0.04, 0.5), base + Vector3(0, y, 0), steel, false)
		y -= 0.3

## doğal kaya: gürültüyle bozulmuş küre, köşe renkli
static func _rock_mesh(seed_v: int) -> ArrayMesh:
	var sm: = SphereMesh.new()
	sm.radius = 0.6
	sm.height = 1.2
	sm.radial_segments = 10
	sm.rings = 6
	var arr: = sm.get_mesh_arrays()
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: = FastNoiseLite.new()
	n.seed = seed_v * 97
	n.frequency = 1.6
	var cols: = PackedColorArray()
	cols.resize(vs.size())
	for i in vs.size():
		var v: = vs[i]
		var k: = 1.0 + n.get_noise_3dv(v * 1.3) * 0.35
		vs[i] = Vector3(v.x * k, v.y * k * 0.85, v.z * k)
		var g: = 0.38 + n.get_noise_3dv(v * 4.0) * 0.08 + v.y * 0.08
		cols[i] = Color(g, g * 0.97, g * 0.9)
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for i in idx:
		st.add_vertex(vs[i])
	st.generate_normals()
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.19, 0.17) if seed_v != 2 else Color(0.25, 0.23, 0.2)
	m.roughness = 0.92
	var am: = st.commit()
	am.surface_set_material(0, m)
	return am

# ====================================================================== çalışma anı
func setup(m: Node) -> void:
	main = m
	active = self
	near_mi = MeshInstance3D.new()
	var pm: = PlaneMesh.new()
	pm.size = Vector2(NEAR, NEAR)
	pm.subdivide_width = 140
	pm.subdivide_depth = 140
	near_mi.mesh = pm
	near_mi.material_override = material(true)
	near_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	near_mi.extra_cull_margin = 4.0
	add_child(near_mi)
	far_mi = MeshInstance3D.new()
	var fm: = PlaneMesh.new()
	fm.size = Vector2(9000, 9000)
	far_mi.mesh = fm
	far_mi.material_override = material(false)
	far_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	far_mi.position = Vector3(2000.0, Y - 0.08, -200.0)   # v0.86.0: yakın yamaçla eş düzlem olmasın
	add_child(far_mi)
	for l in main.world.points.get("deniz_merdivenler", []):
		Interactable.create(main, l["su"] + Vector3(0, -0.6, 0), 2.4, "Merdivenden çık", "deniz_merdiven", l["ust"])
	_follow()

func _follow() -> void:
	var c: Vector3 = main.cam.camera.global_position if main.get("cam") and main.cam.camera else main.player.global_position
	var sn: = Vector3(snappedf(c.x, 4.0), Y, snappedf(c.z, 4.0))
	near_mi.position = sn
	_water_mat.set_shader_parameter("near_center", Vector2(sn.x, sn.z))
	_water_mat.set_shader_parameter("near_half", NEAR * 0.5)
	_far_mat.set_shader_parameter("near_center", Vector2(sn.x, sn.z))
	_far_mat.set_shader_parameter("near_half", NEAR * 0.5)
	# şehrin içindeyken (x < 150) deniz hiç çizilmesin
	var vis: = c.x > 120.0 or c.z < -200.0
	near_mi.visible = vis and c.x > 40.0
	far_mi.visible = vis

func _process(_delta: float) -> void:
	_follow()

func _physics_process(delta: float) -> void:
	# suya düşen araç: motor susar, yavaşça batar; içindeki oyuncu yüzerek çıkar
	for c in Car.all_cars:
		if not is_instance_valid(c):
			continue
		var p: Vector3 = c.global_position
		if p.x > MIN_X and p.y < Y - 0.5:
			if c.linear_damp < 2.5:
				c.linear_damp = 2.6
				c.angular_damp = 3.0
				Sfx.play_at("impact", p, main, -2.0, 0.6)
			if main.player.vehicle == c:
				main.player.exit_vehicle(Vector3(p.x, Y - 1.3, p.z))
				main.hud.show_notify("Araç denize gömüldü! Yüzerek kıyıya çık.")
