class_name HasarGostergesi
extends CanvasLayer


var main: Node
var _kutu: PanelContainer
var _motor: ProgressBar
var _govde: ProgressBar
var _uyari: Label
var _t: = 0.0

func setup(m: Node) -> void :
	main = m
	layer = 5
	_kutu = PanelContainer.new()
	_kutu.anchor_left = 1.0
	_kutu.anchor_right = 1.0
	_kutu.anchor_top = 1.0
	_kutu.anchor_bottom = 1.0
	_kutu.offset_left = -250
	_kutu.offset_right = -20
	_kutu.offset_top = -150
	_kutu.offset_bottom = -82
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.05, 0.06, 0.72)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	_kutu.add_theme_stylebox_override("panel", sb)
	add_child(_kutu)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	_kutu.add_child(v)
	_motor = _satir(v, "Motor")
	_govde = _satir(v, "Kaporta")
	_uyari = Label.new()
	_uyari.add_theme_font_size_override("font_size", 15)
	_uyari.add_theme_color_override("font_color", Color(1.0, 0.4, 0.15))
	_uyari.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_uyari)
	_kutu.visible = false

func _satir(v: VBoxContainer, ad: String) -> ProgressBar:
	var h: = HBoxContainer.new()
	var l: = Label.new()
	l.text = ad
	l.custom_minimum_size = Vector2(70, 0)
	l.add_theme_font_size_override("font_size", 14)
	h.add_child(l)
	var pb: = ProgressBar.new()
	pb.max_value = 1.0
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(130, 12)
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bg: = StyleBoxFlat.new()
	bg.bg_color = Color(1, 1, 1, 0.1)
	bg.set_corner_radius_all(3)
	pb.add_theme_stylebox_override("background", bg)
	pb.add_theme_stylebox_override("fill", StyleBoxFlat.new())
	h.add_child(pb)
	v.add_child(h)
	return pb

func _renk(pb: ProgressBar, v: float) -> void :
	pb.value = clampf(v, 0.0, 1.0)
	var f: StyleBoxFlat = pb.get_theme_stylebox("fill")
	f.bg_color = Color(0.35, 0.85, 0.4) if v > 0.6 else (Color(0.95, 0.75, 0.2) if v > 0.3 else Color(0.95, 0.25, 0.2))
	f.set_corner_radius_all(3)

func _process(delta: float) -> void :
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.2
	var c = main.player.vehicle if main.player != null else null
	var h: = AracHasar.varsa(c) if c is Car else null
	if h == null or not h.hasarli() or not main.hud.visible:
		_kutu.visible = false
		return
	_kutu.visible = true
	_renk(_motor, maxf(0.0, h.motor) / 1000.0)
	_renk(_govde, h.govde / 1000.0)
	if h.yanik:
		_uyari.text = "Araç kullanılamaz — çekici çağır"
	elif h.yangin_t >= 0.0:
		_uyari.text = "🔥 MOTOR YANIYOR! İN! (%d)" % int(ceil(h.yangin_t))
		_uyari.visible = int(Time.get_ticks_msec() / 250) % 2 == 0
		return
	elif h.motor < AracHasar.DUMAN_KARA:
		_uyari.text = "Motor ağır hasarlı — Tuncay'a götür"
	else:
		_uyari.text = ""
	_uyari.visible = _uyari.text != ""
