class_name LoadingScreen
extends CanvasLayer




var bg: TextureRect
var bar_bg: Panel
var bar_fill: Panel
var pct_lbl: Label
var step_lbl: Label
var tip_lbl: Label
var _value: = 0.0
var _shown: = 0.0
var _closing: = false
var root: Control

const TIPS: = [
	"İpucu: P tuşuyla telefonu aç. Kara Cemil'in mesajları orada.", 
	"İpucu: Q ile ıslık çal; tanıdık gençler nereden olursa gelir.", 
	"İpucu: Odandaki bilgisayara oturup Online Market'ten iyileştirici alabilirsin.", 
	"İpucu: Ekip arkadaşına \"burada bekle\" diyebilirsin.", 
	"İpucu: Bölge savaşı yalnızca görevde başlar ve 2 dalgadır: 1. dalga bölgedeki tüm adamlar, 2. dalga 5 kişilik takviye.", 
	"İpucu: Sanayi ustalarından günde bir ek iş alabilirsin (25 ₺): lastik, yağ, kaporta, boya, motor.", 
	"İpucu: Taksi uygulamasıyla haritadaki işarete hızlıca gidersin.", 
	"İpucu: KİRALIK / SATILIK dükkânları satın alıp süpermarket, yedek parça, e-ticaret gibi işletmeler kurabilirsin; ofisteki \"İşletmelerim\"den yönet.", 
]

func _ready() -> void :
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	var dark: = ColorRect.new()
	dark.color = Color(0.06, 0.06, 0.08)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dark)
	bg = TextureRect.new()
	bg.texture = load("res://assets/splash.png")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	root.add_child(bg)
	bar_bg = Panel.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.1)
	sb.set_corner_radius_all(6)
	bar_bg.add_theme_stylebox_override("panel", sb)
	root.add_child(bar_bg)
	bar_fill = Panel.new()
	var sf: = StyleBoxFlat.new()
	sf.bg_color = Color(0.98, 0.82, 0.2)
	sf.set_corner_radius_all(6)
	bar_fill.add_theme_stylebox_override("panel", sf)
	bar_bg.add_child(bar_fill)
	pct_lbl = _lbl(22, Color(1, 1, 1))
	step_lbl = _lbl(17, Color(0.85, 0.85, 0.9))
	tip_lbl = _lbl(15, Color(1, 1, 1, 0.55))
	tip_lbl.text = TIPS[randi() % TIPS.size()]
	_layout()

func _lbl(size: int, col: Color) -> Label:
	var l: = Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(l)
	return l

func _layout() -> void :
	var vs: Vector2 = root.get_viewport_rect().size
	var w: = minf(vs.x * 0.42, 560.0)
	var y: = vs.y * 0.81
	bar_bg.position = Vector2((vs.x - w) * 0.5, y)
	bar_bg.size = Vector2(w, 12)
	bar_fill.position = Vector2.ZERO
	bar_fill.size = Vector2(maxf(12.0, w * clampf(_shown, 0.0, 1.0)), 12)
	pct_lbl.position = Vector2(0, y - 40)
	pct_lbl.size = Vector2(vs.x, 30)
	step_lbl.position = Vector2(0, y + 22)
	step_lbl.size = Vector2(vs.x, 26)
	tip_lbl.position = Vector2(0, vs.y - 48)
	tip_lbl.size = Vector2(vs.x, 24)


func set_progress(v: float, step: String = "") -> void :
	_value = clampf(maxf(v, _value), 0.0, 1.0)
	_shown = _value
	if step != "":
		step_lbl.text = step
	pct_lbl.text = "Yükleniyor... %%%d" % int(round(_value * 100.0))
	_layout()

func _process(delta: float) -> void :
	_layout()
	if _closing:
		root.modulate.a = maxf(0.0, root.modulate.a - delta * 3.0)
		if root.modulate.a <= 0.0:
			queue_free()


func become_backdrop() -> void :
	layer = -10
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in [bar_bg, pct_lbl, step_lbl, tip_lbl]:
		c.visible = false

func finish() -> void :
	set_progress(1.0, "Hazır")
	_closing = true
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
