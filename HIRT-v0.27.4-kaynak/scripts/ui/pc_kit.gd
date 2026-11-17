class_name PcKit
extends RefCounted
## v0.63.0: ofis/ev bilgisayarı uygulamalarının ortak tasarım parçaları.
## Fotoğraflar oyun dünyasından çekilmiş karelerdir (assets/pc_photos: yer_*.jpg mekânlar, kisi_*.jpg portreler);
## ürün görselleri assets/products, eşya simgeleri assets/icons. Köşeler bir kırpma gölgelendiricisiyle yuvarlanır.

const PHOTO_DIR: = "res://assets/pc_photos/"
const INK: = Color(0.93, 0.95, 0.98)
const MUTED: = Color(0.66, 0.7, 0.78)
const CARD: = Color(0.12, 0.13, 0.155)
const CARD2: = Color(0.155, 0.165, 0.195)
const LINE: = Color(1, 1, 1, 0.07)

static var _cache: Dictionary = {}
static var _mask_shader: Shader

## yer_<ad>, kisi_<n>, ürün ya da simge kimliğinden doku
static func tex(name: String) -> Texture2D:
	if name == "":
		return null
	if _cache.has(name):
		return _cache[name]
	var t: Texture2D = null
	for p in [PHOTO_DIR + name + ".jpg", "res://assets/products/%s.png" % name, "res://assets/icons/%s.png" % name]:
		if ResourceLoader.exists(p):
			t = load(p)
			break
	_cache[name] = t
	return t

static func place(id: String) -> Texture2D:
	return tex("yer_" + id)

## ada göre hep aynı portre (forum takma adları, e-posta göndericileri, ekip)
static func portrait_for(key: String) -> Texture2D:
	var h: = absi(hash(key)) % 16
	return tex("kisi_%02d" % h)

static func _shader() -> Shader:
	if _mask_shader == null:
		_mask_shader = Shader.new()
		_mask_shader.code = """shader_type canvas_item;
uniform float radius = 12.0;
uniform vec2 box = vec2(100.0, 100.0);
uniform bool circle = false;
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	vec2 p = UV * box;
	float a = 1.0;
	if (circle) {
		vec2 d = UV - vec2(0.5);
		a = 1.0 - smoothstep(0.49, 0.5, length(d));
	} else {
		vec2 q = abs(p - box * 0.5) - (box * 0.5 - vec2(radius));
		float dist = length(max(q, 0.0)) - radius;
		a = 1.0 - smoothstep(-1.0, 0.5, dist);
	}
	COLOR = vec4(c.rgb, c.a * a);
}"""
	return _mask_shader

## kapak fotoğrafı (alanı doldurur, taşan kırpılır), yuvarlak köşeli
static func photo(t: Texture2D, size: Vector2, radius: float = 12.0, circle: bool = false) -> TextureRect:
	var r: = TextureRect.new()
	r.texture = t
	r.custom_minimum_size = size
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m: = ShaderMaterial.new()
	m.shader = _shader()
	m.set_shader_parameter("radius", radius)
	m.set_shader_parameter("box", size)
	m.set_shader_parameter("circle", circle)
	r.material = m
	r.resized.connect(func() -> void: m.set_shader_parameter("box", r.size))
	if t == null:
		r.texture = _placeholder()
	return r

static func _placeholder() -> Texture2D:
	if _cache.has("__ph"):
		return _cache["__ph"]
	var g: = Gradient.new()
	g.set_color(0, Color(0.2, 0.24, 0.32))
	g.set_color(1, Color(0.1, 0.11, 0.14))
	var gt: = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(1, 1)
	_cache["__ph"] = gt
	return gt

static func style(bg: Color, radius: float = 12.0, border: Color = LINE, pad: float = 14.0) -> StyleBoxFlat:
	var s: = StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(int(radius))
	s.set_border_width_all(1)
	s.border_color = border
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad * 0.8
	s.content_margin_bottom = pad * 0.8
	s.anti_aliasing = true
	return s

static func panel(parent: Node, bg: Color = CARD, radius: float = 12.0, pad: float = 14.0, border: Color = LINE) -> PanelContainer:
	var pc: = PanelContainer.new()
	pc.add_theme_stylebox_override("panel", style(bg, radius, border, pad))
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(pc)
	return pc

static func label(parent: Node, t: String, size: int = 15, col: Color = INK, wrap: bool = true, bold: bool = false) -> Label:
	var l: = Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if bold:
		l.add_theme_constant_override("outline_size", 1)
		l.add_theme_color_override("font_outline_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l

static func vbox(parent: Node, sep: int = 6) -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(v)
	return v

static func hbox(parent: Node, sep: int = 10) -> HBoxContainer:
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(h)
	return h

static func grid(parent: Node, cols: int, sep: int = 12) -> GridContainer:
	var g: = GridContainer.new()
	g.columns = cols
	g.add_theme_constant_override("h_separation", sep)
	g.add_theme_constant_override("v_separation", sep)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(g)
	return g

static func pill(parent: Node, t: String, col: Color, size: int = 12) -> Label:
	var l: = Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col.lightened(0.35))
	var s: = StyleBoxFlat.new()
	s.bg_color = Color(col.r, col.g, col.b, 0.22)
	s.set_corner_radius_all(10)
	s.content_margin_left = 9
	s.content_margin_right = 9
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	l.add_theme_stylebox_override("normal", s)
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(l)
	return l

static func button(parent: Node, t: String, cb: Callable, accent: Color = Color(0.25, 0.5, 0.95), primary: bool = true) -> Button:
	var b: = Button.new()
	b.text = t
	b.add_theme_font_size_override("font_size", 14)
	b.custom_minimum_size = Vector2(0, 36)
	var n: = StyleBoxFlat.new()
	n.bg_color = accent if primary else Color(1, 1, 1, 0.07)
	n.set_corner_radius_all(9)
	n.content_margin_left = 16
	n.content_margin_right = 16
	n.border_color = Color(1, 1, 1, 0.0) if primary else Color(1, 1, 1, 0.12)
	n.set_border_width_all(1)
	var h: = n.duplicate() as StyleBoxFlat
	h.bg_color = n.bg_color.lightened(0.15) if primary else Color(1, 1, 1, 0.14)
	var dsb: = n.duplicate() as StyleBoxFlat
	dsb.bg_color = Color(1, 1, 1, 0.05)
	var f: = h.duplicate() as StyleBoxFlat
	f.border_color = Color(1, 1, 1, 0.7)
	f.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("focus", f)
	b.add_theme_stylebox_override("disabled", dsb)
	b.add_theme_color_override("font_color", Color.WHITE if primary else INK)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
	b.pressed.connect(func() -> void:
		Sfx.play("click", -12.0, 1.3)
		cb.call())
	parent.add_child(b)
	return b

## fotoğraflı büyük başlık: görselin üstünde koyulaşan geçiş ve yazılar
static func hero(parent: Node, t: Texture2D, kicker: String, title: String, sub: String, accent: Color, h: float = 230.0) -> Control:
	var box: = Control.new()
	box.custom_minimum_size = Vector2(0, h)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(box)
	var ph: = photo(t, Vector2(10, h), 14.0)
	ph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_child(ph)
	var g: = Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.0))
	g.set_color(1, Color(0.02, 0.03, 0.05, 0.88))
	var gt: = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0.25)
	gt.fill_to = Vector2(0, 1)
	var shade: = photo(gt, Vector2(10, h), 14.0)
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_child(shade)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	v.offset_left = 22
	v.offset_right = -22
	v.offset_top = -h * 0.62
	v.offset_bottom = -16
	v.alignment = BoxContainer.ALIGNMENT_END
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(v)
	if kicker != "":
		pill(v, kicker, accent, 12)
	var tl: = label(v, title, 28, Color.WHITE)
	tl.add_theme_constant_override("outline_size", 6)
	tl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.35))
	if sub != "":
		label(v, sub, 15, Color(0.92, 0.94, 0.97, 0.92))
	return box

## yatay kart: solda fotoğraf, sağda başlık / üst bilgi / metin; dönen VBox'a düğme eklenebilir
static func card_row(parent: Node, t: Texture2D, title: String, meta: String, text: String, img: Vector2 = Vector2(190, 120), accent: Color = Color(0.3, 0.55, 1.0)) -> VBoxContainer:
	var pc: = panel(parent, CARD, 14.0, 12.0)
	var h: = hbox(pc, 16)
	if t != null or img.x > 0:
		h.add_child(photo(t, img, 10.0))
	var v: = vbox(h, 4)
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if meta != "":
		label(v, meta, 12, accent.lightened(0.3))
	label(v, title, 18, Color.WHITE)
	if text != "":
		label(v, text, 14, MUTED)
	return v

## dikey kart (ızgara için): üstte görsel, altta yazılar
static func card_tile(parent: Node, t: Texture2D, title: String, sub: String, img_h: float = 130.0, bg: Color = CARD, contain: bool = false) -> VBoxContainer:
	var pc: = panel(parent, bg, 14.0, 10.0)
	pc.size_flags_vertical = Control.SIZE_FILL
	var v: = vbox(pc, 6)
	var ph: = photo(t, Vector2(10, img_h), 10.0)
	if contain:
		ph.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v.add_child(ph)
	label(v, title, 16, Color.WHITE)
	if sub != "":
		label(v, sub, 13, MUTED)
	return v

static func section(parent: Node, title: String, sub: String = "") -> void:
	var h: = hbox(parent, 10)
	var bar: = ColorRect.new()
	bar.color = Color(1, 0.75, 0.3)
	bar.custom_minimum_size = Vector2(4, 22)
	h.add_child(bar)
	label(h, title, 19, Color.WHITE, false)
	if sub != "":
		var s: = label(h, sub, 13, MUTED, false)
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

static func avatar(t: Texture2D, d: float = 46.0) -> TextureRect:
	return photo(t, Vector2(d, d), d * 0.5, true)

static func spacer(parent: Node, h: float = 4.0) -> void:
	var c: = Control.new()
	c.custom_minimum_size = Vector2(0, h)
	parent.add_child(c)
