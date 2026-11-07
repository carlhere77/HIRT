class_name PhoneUI
extends CanvasLayer





var main: Node
var root: Control
var body: Panel
var screen: Control
var wall: TextureRect
var status_lbl: Label
var status_r: Label
var content: VBoxContainer
var title_lbl: Label
var back_btn: Button
var _app: = ""
var _stack: Array = []
var _call: Dictionary = {}
var _call_i: = 0
var _typing: = 0.0
var _call_text: Label
var _photo_t: = -1.0
var _flash: ColorRect
var _sel_wall: = 0
var _anim: = 0.0
var _opening: = false
var _was_paused: = false
var _toast: PanelContainer
var _toast_lbl: Label
var _toast_t: = 0.0
var _deco: Control
var _calc: = {"shown": "0", "acc": 0.0, "op": "", "fresh": true}


func _draw_deco() -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = 77 + _sel_wall * 31
	var sz: = _deco.size
	var hi: Color = WALLS[_sel_wall][1]
	for k in 14:
		var p: = Vector2(r.randf() * sz.x, r.randf() * sz.y)
		var rad: = r.randf_range(8.0, 46.0)
		_deco.draw_circle(p, rad, Color(hi.lightened(0.4).r, hi.lightened(0.4).g, hi.lightened(0.4).b, r.randf_range(0.04, 0.12)))
	for k in 3:
		var pts: = PackedVector2Array()
		var y0: = sz.y * (0.55 + k * 0.12)
		for x in range(0, int(sz.x) + 10, 10):
			pts.append(Vector2(x, y0 + sin(x * 0.03 + k * 1.7) * 14.0))
		_deco.draw_polyline(pts, Color(1, 1, 1, 0.07), 2.0)

const W: = 330.0
const H: = 640.0
const WALLS: = [
	[Color(0.1, 0.12, 0.3), Color(0.55, 0.12, 0.35)], 
	[Color(0.03, 0.2, 0.22), Color(0.1, 0.55, 0.45)], 
	[Color(0.2, 0.08, 0.04), Color(0.85, 0.45, 0.12)], 
	[Color(0.06, 0.06, 0.08), Color(0.25, 0.25, 0.32)], 
	[Color(0.02, 0.05, 0.16), Color(0.05, 0.3, 0.6)], 
	[Color(0.25, 0.02, 0.06), Color(0.95, 0.35, 0.25)], 
	[Color(0.05, 0.12, 0.05), Color(0.55, 0.75, 0.2)], 
]
const APPS: = [
	["mesaj", "Mesajlar", "M", Color(0.2, 0.75, 0.35)], 
	["rehber", "Rehber", "R", Color(0.2, 0.55, 0.95)], 
	["harita", "Harita", "H", Color(0.95, 0.55, 0.15)], 
	["cuzdan", "Cüzdan", "₺", Color(0.15, 0.65, 0.55)], 
	["gorev", "Görevler", "G", Color(0.85, 0.25, 0.25)], 
	["mahalle", "Mahalle", "Mh", Color(0.55, 0.35, 0.85)], 
	["taksi", "Taksi", "T", Color(0.95, 0.8, 0.1)], 
	["muzik", "Müzik", "♪", Color(0.9, 0.3, 0.6)], 
	["kamera", "Kamera", "K", Color(0.35, 0.35, 0.4)], 
	["galeri", "Galeri", "Ga", Color(0.95, 0.45, 0.35)], 
	["gram", "Mahallegram", "Mg", Color(0.85, 0.25, 0.55)], 
	["hava", "Hava", "Hv", Color(0.25, 0.6, 0.95)], 
	["hesap", "Hesap", "=", Color(0.3, 0.3, 0.34)], 
	["ayarlar", "Ayarlar", "A", Color(0.5, 0.5, 0.55)], 
]
const DAYS: = ["Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"]

func _ready() -> void :
	layer = 35
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	body = Panel.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.04, 0.05)
	sb.set_corner_radius_all(42)
	sb.set_border_width_all(3)
	sb.border_color = Color(0.32, 0.33, 0.36)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 18
	body.add_theme_stylebox_override("panel", sb)
	body.size = Vector2(W, H)
	root.add_child(body)

	screen = Control.new()
	screen.position = Vector2(12, 12)
	screen.size = Vector2(W - 24, H - 24)
	screen.clip_contents = true
	body.add_child(screen)
	wall = TextureRect.new()
	wall.set_anchors_preset(Control.PRESET_FULL_RECT)
	wall.stretch_mode = TextureRect.STRETCH_SCALE
	wall.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	screen.add_child(wall)
	_deco = Control.new()
	_deco.set_anchors_preset(Control.PRESET_FULL_RECT)
	_deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_deco.draw.connect(_draw_deco)
	screen.add_child(_deco)
	var dim: = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.18)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(dim)

	var notch: = Panel.new()
	var nsb: = StyleBoxFlat.new()
	nsb.bg_color = Color(0.02, 0.02, 0.02)
	nsb.set_corner_radius_all(10)
	notch.add_theme_stylebox_override("panel", nsb)
	notch.position = Vector2((W - 24) * 0.5 - 45, 6)
	notch.size = Vector2(90, 20)
	screen.add_child(notch)
	status_lbl = _lbl(screen, "", 14, Color(1, 1, 1, 0.95))
	status_lbl.position = Vector2(18, 6)
	status_lbl.size = Vector2(80, 20)
	status_r = _lbl(screen, "", 13, Color(1, 1, 1, 0.95))
	status_r.position = Vector2(W - 24 - 118, 7)
	status_r.size = Vector2(100, 20)
	status_r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	back_btn = Button.new()
	back_btn.text = "‹ Geri"
	back_btn.flat = true
	back_btn.add_theme_font_size_override("font_size", 15)
	back_btn.add_theme_color_override("font_color", Color(0.55, 0.8, 1.0))
	back_btn.position = Vector2(8, 32)
	back_btn.size = Vector2(70, 28)
	back_btn.pressed.connect(back)
	screen.add_child(back_btn)
	title_lbl = _lbl(screen, "", 18, Color(1, 1, 1))
	title_lbl.position = Vector2(70, 33)
	title_lbl.size = Vector2(W - 24 - 140, 26)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sc: = ScrollContainer.new()
	sc.position = Vector2(10, 66)
	sc.size = Vector2(W - 44, H - 24 - 66 - 30)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	screen.add_child(sc)
	content = VBoxContainer.new()
	content.custom_minimum_size = Vector2(W - 50, 0)
	content.add_theme_constant_override("separation", 8)
	sc.add_child(content)

	var bar: = Button.new()
	bar.flat = true
	bar.position = Vector2((W - 24) * 0.5 - 60, H - 24 - 22)
	bar.size = Vector2(120, 16)
	var bsb: = StyleBoxFlat.new()
	bsb.bg_color = Color(1, 1, 1, 0.75)
	bsb.set_corner_radius_all(4)
	bsb.content_margin_top = 2
	bar.add_theme_stylebox_override("normal", bsb)
	bar.add_theme_stylebox_override("hover", bsb)
	bar.add_theme_stylebox_override("pressed", bsb)
	bar.custom_minimum_size = Vector2(120, 6)
	bar.focus_mode = Control.FOCUS_NONE
	bar.pressed.connect( func(): open_app(""))
	screen.add_child(bar)
	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1, 0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_flash)

	_toast = PanelContainer.new()
	var tsb: = HUD.panel_style(0.88)
	tsb.set_corner_radius_all(14)
	tsb.content_margin_left = 14
	tsb.content_margin_right = 14
	tsb.content_margin_top = 8
	tsb.content_margin_bottom = 8
	_toast.add_theme_stylebox_override("panel", tsb)
	_toast_lbl = _lbl(_toast, "", 16, Color(1, 1, 1))
	_toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_lbl.custom_minimum_size = Vector2(300, 0)
	_toast.visible = false
	root.add_child(_toast)
	_set_wall(int(Game.flags.get("tel_wall", 0)))
	body.visible = false

func setup(m: Node) -> void :
	main = m

func _lbl(parent: Node, text: String, size: int, col: Color = Color.WHITE) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func _set_wall(i: int) -> void :
	_sel_wall = posmod(i, WALLS.size())
	var g: = Gradient.new()
	g.set_color(0, WALLS[_sel_wall][0])
	g.set_color(1, WALLS[_sel_wall][1])
	var gt: = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0.4, 1)
	gt.width = 64
	gt.height = 128
	wall.texture = gt
	if _deco:
		_deco.queue_redraw()

func is_open() -> bool:
	return body.visible

func can_open() -> bool:
	if main == null or not main._started or main.player == null:
		return false
	if main.hud.dialog_open() or main.menus.is_open() or (main.cutscene != null and main.cutscene.active) or main.player.down:
		return false
	if main.player.vehicle != null and absf(main.player.vehicle.speed) > 3.0:
		main.hud.show_notify("Araç kullanırken telefona bakılmaz. Önce dur.")
		return false
	return not main.get_tree().paused

func toggle() -> void :
	if is_open():
		close()
	elif can_open():
		open()

func open(app: String = "") -> void :
	_was_paused = main.get_tree().paused
	body.visible = true
	_anim = 0.0
	_layout()
	_stack.clear()
	open_app(app)
	Sfx.play("click", -10.0, 1.4)
	if main.player.vehicle == null:
		main.player.model.set_pose("phone")

	await main.get_tree().process_frame
	if is_open():
		main.get_tree().paused = true

func close() -> void :
	if not is_open() or not _call.is_empty():
		return
	body.visible = false
	main.hud.prompt_lbl.visible = not main.hud.dialog_open()
	if main.player and main.player.model.pose == "phone":
		main.player.model.set_pose("")
	if not _was_paused:
		main.get_tree().paused = false
	Sfx.play("click", -12.0, 1.1)

func _layout() -> void :
	var vs: Vector2 = root.get_viewport_rect().size
	var s: = clampf(vs.y / 820.0, 0.62, 1.25)
	body.scale = Vector2(s, s)
	var tx: = vs.x - W * s - 36.0
	var ty: = vs.y - H * s * minf(1.0, _anim) - 18.0 + (1.0 - minf(1.0, _anim)) * 40.0
	body.position = Vector2(tx, ty)

func _process(delta: float) -> void :
	if _toast_t > 0.0:
		_toast_t -= delta
		var vs: Vector2 = root.get_viewport_rect().size
		_toast.position = Vector2(vs.x - _toast.size.x - 24, vs.y - _toast.size.y - 150)
		_toast.modulate.a = clampf(_toast_t * 2.0, 0.0, 1.0)
		if _toast_t <= 0.0:
			_toast.visible = false
	if _photo_t >= 0.0:
		_photo_t += delta
		if _photo_t > 0.12 and _photo_t < 1.0:
			_take_photo()
			_photo_t = 1.0
		elif _photo_t > 1.0:
			_flash.color.a = maxf(0.0, _flash.color.a - delta * 3.0)
			if _flash.color.a <= 0.0:
				_photo_t = -1.0
				body.visible = true
				main.hud.visible = true
				open_app("galeri")
	if not is_open():
		return
	if main.hud.prompt_lbl.visible:
		main.hud.prompt_lbl.visible = false
	_anim = minf(1.0, _anim + delta * 6.0)
	_layout()
	var t: float = Game.day_time
	status_lbl.text = "%02d:%02d" % [int(t), int(fmod(t, 1.0) * 60.0)]
	status_r.text = "%s  ▮▮▮ %d%%" % ["4.5G", 100 - int(fmod(float(Game.day) * 7.0 + t, 70.0))]
	if not _call.is_empty() and _call.get("accepted", false):
		_typing += delta
		var full: String = _call["lines"][_call_i]
		var n: = mini(full.length(), int(_typing * 55.0))
		if _call_text and _call_text.visible_characters != n:
			_call_text.visible_characters = n

func _unhandled_input(event: InputEvent) -> void :
	if not is_open():
		return
	if event.is_action_pressed("phone"):
		get_viewport().set_input_as_handled()
		if _call.is_empty():
			close()
		return
	if event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and event.physical_keycode == KEY_BACKSPACE)\
	or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT):
		get_viewport().set_input_as_handled()
		back()
		return

	var dir: = ""
	if event.is_action_pressed("move_forward"):
		dir = "ui_up"
	elif event.is_action_pressed("move_back"):
		dir = "ui_down"
	elif event.is_action_pressed("move_left"):
		dir = "ui_left"
	elif event.is_action_pressed("move_right"):
		dir = "ui_right"
	if dir != "" and not (event is InputEventKey and event.physical_keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]):
		var a: = InputEventAction.new()
		a.action = dir
		a.pressed = true
		Input.parse_input_event(a)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		var f: = root.get_viewport().gui_get_focus_owner()
		if f is Button:
			(f as Button).pressed.emit()
			get_viewport().set_input_as_handled()

func back() -> void :
	if not _call.is_empty():
		if not _call.get("accepted", false) and not _call.get("forced", false):
			_end_call(false)
		return
	if _app == "":
		close()
	elif not _stack.is_empty():
		var prev: Array = _stack.pop_back()
		_show(prev[0], prev[1], false)
	else:
		open_app("")


func open_app(app: String) -> void :
	_stack.clear()
	_show(app, null, false)

func _push(app: String, arg: Variant) -> void :
	_stack.append([_app, null])
	_show(app, arg, true)

func _clear() -> void :
	for c in content.get_children():
		content.remove_child(c)
		c.queue_free()

func _show(app: String, arg: Variant, _pushed: bool) -> void :
	_app = app
	_clear()
	back_btn.visible = app != ""
	title_lbl.text = ""
	match app:
		"": _home()
		"mesaj": _app_messages()
		"sohbet": _app_thread(str(arg))
		"rehber": _app_contacts()
		"harita": _app_map()
		"cuzdan": _app_wallet()
		"gorev": _app_missions()
		"mahalle": _app_hood()
		"taksi": _app_taxi()
		"muzik": _app_music()
		"kamera": _app_camera()
		"galeri": _app_gallery()
		"ayarlar": _app_settings()
		"gram": _app_gram()
		"hava": _app_weather()
		"hesap": _app_calc()
		"cagri": _app_call_screen()
	_focus_first.call_deferred()

func _focus_first() -> void :
	for c in _all_buttons(content):
		if c.visible and not c.disabled:
			c.grab_focus()
			return

func _all_buttons(n: Node) -> Array:
	var out: Array = []
	for c in n.get_children():
		if c is Button:
			out.append(c)
		out.append_array(_all_buttons(c))
	return out

func _btn(parent: Node, text: String, cb: Callable, col: Color = Color(0.16, 0.17, 0.2, 0.92), h: float = 44.0) -> Button:
	var b: = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, h)
	b.add_theme_font_size_override("font_size", 15)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	for st in ["normal", "hover", "pressed", "focus"]:
		var s: = StyleBoxFlat.new()
		s.bg_color = col if st == "normal" else (col.lightened(0.15) if st != "pressed" else col.darkened(0.2))
		s.set_corner_radius_all(12)
		s.content_margin_left = 12
		s.content_margin_right = 10
		if st == "focus":
			s.bg_color = Color(0, 0, 0, 0)
			s.set_border_width_all(2)
			s.border_color = Color(0.55, 0.8, 1.0)
		b.add_theme_stylebox_override(st, s)
	b.pressed.connect( func():
		Sfx.play("click", -14.0, 1.5)
		cb.call())
	parent.add_child(b)
	return b

func _card(text: String, size: int = 15, col: Color = Color(1, 1, 1)) -> Label:
	var pc: = PanelContainer.new()
	var s: = StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0.42)
	s.set_corner_radius_all(12)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	pc.add_theme_stylebox_override("panel", s)
	var l: = _lbl(pc, text, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(W - 80, 0)
	content.add_child(pc)
	return l


func _home() -> void :
	var t: float = Game.day_time
	var clock: = _lbl(content, "%02d:%02d" % [int(t), int(fmod(t, 1.0) * 60.0)], 56, Color(1, 1, 1))
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.4))
	clock.add_theme_constant_override("outline_size", 4)
	var dl: = _lbl(content, "%s · Gün %d  ·  %s" % [DAYS[(Game.day - 1) % 7], Game.day, "Gece" if Game.is_night() else "Gündüz"], 15, Color(1, 1, 1, 0.85))
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var unread: = unread_count()
	if unread > 0:
		_btn(content, "  %d okunmamış mesaj — %s" % [unread, _last_from()], func(): _push("mesaj", null), Color(0.15, 0.55, 0.3, 0.92), 38)
	var grid: = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 12)
	content.add_child(grid)
	for a in APPS:
		var v: = VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		v.custom_minimum_size = Vector2(88, 0)
		var b: = Button.new()
		b.custom_minimum_size = Vector2(62, 62)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		for st in ["normal", "hover", "pressed", "focus"]:
			var s: = StyleBoxFlat.new()
			s.bg_color = Color(0, 0, 0, 0) if st != "pressed" else Color(0, 0, 0, 0.25)
			s.set_corner_radius_all(16)
			if st == "focus" or st == "hover":
				s.set_border_width_all(3 if st == "focus" else 2)
				s.border_color = Color(1, 1, 1, 0.9 if st == "focus" else 0.4)
			b.add_theme_stylebox_override(st, s)
		var ic: = IconArt.make(a[0], a[3], 62.0, 16.0)
		if a[0] == "mesaj":
			ic.badge = unread
		b.add_child(ic)
		var id: String = a[0]
		b.pressed.connect( func():
			Sfx.play("click", -14.0, 1.5)
			_push(id, null))
		v.add_child(b)
		var nm: = _lbl(v, a[1] + ((" (%d)" % unread) if id == "mesaj" and unread > 0 else ""), 12, Color(1, 1, 1))
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(v)


func msgs() -> Array:
	if not Game.flags.has("tel_msgs"):
		Game.flags["tel_msgs"] = []
	return Game.flags["tel_msgs"]

func unread_count() -> int:
	var n: = 0
	for m in msgs():
		if not m.get("r", false):
			n += 1
	return n

func _last_from() -> String:
	var ms: = msgs()
	return str(ms[ms.size() - 1]["f"]) if not ms.is_empty() else ""


func send(from: String, text: String, quiet: bool = false) -> void :
	var ms: = msgs()
	ms.append({"f": from, "t": text, "d": Game.day, "h": snappedf(Game.day_time, 0.01), "r": false})
	while ms.size() > 80:
		ms.pop_front()
	if quiet:
		return
	if Game.flags.get("tel_sessiz", false):
		return
	Sfx.play("click", -6.0, 0.55)
	Sfx.play("click", -8.0, 0.6)
	if not is_open():
		_toast_lbl.text = "%s\n%s" % [from, text if text.length() < 90 else text.substr(0, 88) + "…"]
		_toast.visible = true
		_toast.reset_size()
		_toast_t = 6.0
	elif _app == "" or _app == "mesaj":
		_show(_app, null, false)

func _app_messages() -> void :
	title_lbl.text = "Mesajlar"
	var by: Dictionary = {}
	var order: Array = []
	for m in msgs():
		var f: String = m["f"]
		if not by.has(f):
			order.append(f)
		by[f] = m
	order.sort_custom( func(a, b): return _msg_key(by[a]) > _msg_key(by[b]))
	if order.is_empty():
		_card("Henüz mesaj yok.", 15, Color(1, 1, 1, 0.7))
	for f in order:
		var m: Dictionary = by[f]
		var un: = 0
		for x in msgs():
			if x["f"] == f and not x.get("r", false):
				un += 1
		var prev: String = m["t"]
		if prev.length() > 34:
			prev = prev.substr(0, 33) + "…"
		var b: = _btn(content, "%s%s\n%s" % [f, ("   (%d yeni)" % un) if un > 0 else "", prev], func(): _push("sohbet", f), Color(0.16, 0.17, 0.2, 0.92) if un == 0 else Color(0.12, 0.38, 0.22, 0.95), 56)
		b.add_theme_font_size_override("font_size", 14)

func _msg_key(m: Dictionary) -> float:
	return float(m["d"]) * 24.0 + float(m["h"])

func _app_thread(f: String) -> void :
	title_lbl.text = f
	for m in msgs():
		if m["f"] != f:
			continue
		m["r"] = true
		var l: = _card("%s\n%s" % [m["t"], "Gün %d, %02d:%02d" % [m["d"], int(m["h"]), int(fmod(float(m["h"]), 1.0) * 60.0)]], 15)
		l.get_parent().get_theme_stylebox("panel").bg_color = Color(0.1, 0.32, 0.2, 0.85)
	var c: Dictionary = _contact(f)
	if not c.is_empty():
		_btn(content, "Ara: " + f, func(): call_contact(f), Color(0.15, 0.5, 0.25, 0.95))


func contacts() -> Array:
	var out: Array = []
	out.append({"n": "Kara Cemil", "d": "Abi. İşleri o verir."})
	out.append({"n": "Annem", "d": "Sevim. Evi o çeviriyor."})
	out.append({"n": "Usta Kemal", "d": "Sanayi Sitesi'nde çalışır. Araba, boya."})
	if int(Game.flags.get("m_stage", 0)) >= 1:
		out.append({"n": "Hırt Rüstem", "d": "Ara sokağın bıçakçısı."})
	out.append({"n": "Ekip", "d": "Tanıdık gençler: çağırınca gelirler."})
	out.append({"n": "Mahalle Taksi", "d": "Nereye istersen. Ücretli."})
	out.append({"n": "Muhbir Selim", "d": "Bilgi satar."})
	return out

func _contact(n: String) -> Dictionary:
	for c in contacts():
		if c["n"] == n:
			return c
	return {}

func _app_contacts() -> void :
	title_lbl.text = "Rehber"
	for c in contacts():
		var nm: String = c["n"]
		var b: = _btn(content, "%s\n%s" % [nm, c["d"]], func(): call_contact(nm), Color(0.16, 0.17, 0.2, 0.92), 54)
		b.add_theme_font_size_override("font_size", 14)


func call_contact(n: String) -> void :
	var lines: Array = []
	var after: = Callable()
	var st: int = int(Game.flags.get("m_stage", 0))
	match n:
		"Kara Cemil":
			var hint: String = main.hud.objective_lbl.text
			lines = ["Söyle aslanım.", ("Ne yapacağını biliyorsun: " + hint) if hint != "" else "Şimdilik sakin. Mahallede dolaş, gözün kulağın açık olsun.", 
				["Ekibini yanında tut, tek başına dalma.", "Çakallar boş durmaz, dikkat et.", "Paran azsa sanayide Kemal'e uğra, iş verir."].pick_random()]
		"Annem":
			var fam = main.get("family")
			var owe: int = fam.kira_owed() if fam else 0
			var dr: int = fam.days_to_rent() if fam else 9
			lines = ["Oğlum neredesin? Yemeğin soğudu.", 
				("Kira günü yaklaştı, %d gün kaldı. Senin payın %d lira, unutma." % [dr, owe]) if owe > 0 else "Babanın dolmuşu yine bozuldu, ama idare ediyoruz.", 
				"Geç kalma. Çakallarla da uğraşma, ne olur."]
		"Usta Kemal":
			var today: bool = int(Game.flags.get("kemal_araba_gun", -1)) == Game.day
			if today:
				lines = ["Bugün bir araba verdim ya delikanlı. Yarın ara."]
			elif main.player.global_position.x > 200.0:
				lines = ["Neredesin sen? Sokağa çık da araba getireyim."]
			else:
				lines = ["Kemal. Araba mı lazım? 120 lira, kapına getiriyorum.", "Çizdirme ama, müşterinin arabası."]
				after = func(): _offer_car()
		"Hırt Rüstem":
			lines = ["Rüstem. Bıçak mı lazım, iş mi?", "Ara sokağa gel, yüz yüze konuşalım. Telefonda iş konuşulmaz."]
		"Ekip":
			lines = ["Abi! Söyle.", "Tamam, geliyoruz. Neredeysen oraya!"]
			after = func(): main.whistle()
		"Mahalle Taksi":
			lines = ["Mahalle Taksi, buyurun.", "Haritadan nereye gideceğinizi söyleyin."]
			after = func(): _push("taksi", null)
		"Muhbir Selim":
			if int(Game.flags.get("reveal_day", -1)) >= Game.day:
				lines = ["Bugünlük bilgiyi verdim abi, haritana bak."]
			else:
				lines = ["Selim. 60 lira gönder, Çakalların yerini haritana düşeyim. Bir gün geçerli."]
				after = func(): _offer_info()
		_:
			lines = ["Ulaşılamıyor."]
	incoming_call(n, lines, after, true)

func _offer_car() -> void :
	open_app("")
	_clear()
	title_lbl.text = "Usta Kemal"
	var covered: = int(Game.flags.get("roadside_until", 0)) >= Game.day
	var price: = 0 if covered else 120
	_card("Araba kapına gelsin mi? %s" % ("Yol yardım sigortan karşılıyor." if covered else "120 ₺"))
	_btn(content, "Evet, gönder (%d ₺)" % price, func():
		if Game.spend(price, "Kemal'den araba"):
			Game.flags["kemal_araba_gun"] = Game.day
			_deliver_car()
			close()
		else:
			_card("Paran yetmiyor.", 15, Color(1, 0.6, 0.5)), Color(0.15, 0.5, 0.25, 0.95))
	_btn(content, "Vazgeç", func(): open_app(""))

var _kemal_car: Node = null
func _deliver_car() -> void :
	if _kemal_car != null and is_instance_valid(_kemal_car) and main.player.vehicle != _kemal_car:
		main.remove_car(_kemal_car)
	var g: AStar3D = main.world.graph
	var pp: Vector3 = main.player.global_position
	var p: Vector3 = g.get_point_position(g.get_closest_point(pp))
	var models: = ["anka", "bavyera", "tofik", "kartal", "volk_gti", "rongo_x90"]
	_kemal_car = main.spawn_car(p + Vector3(0, 0.4, 0), 0.0, "mission", Color(0.55, 0.05, 0.06), "Kemal'in emanet arabası", models.pick_random())
	main.hud.show_notify("Usta Kemal arabayı yakındaki yola bıraktı (kırmızı). Haritada işaretli.")
	main.hud.minimap.set_waypoint(p)

func _offer_info() -> void :
	open_app("")
	_clear()
	title_lbl.text = "Muhbir Selim"
	_card("Çakalların yerini bir gün boyunca haritanda gör: 60 ₺")
	_btn(content, "Gönder (60 ₺)", func():
		if Game.spend(60, "Muhbir Selim"):
			Game.flags["reveal_day"] = Game.day + 1
			main.hud.show_notify("Selim: Yerlerini haritana düştüm.")
			open_app("harita")
		else:
			_card("Paran yetmiyor.", 15, Color(1, 0.6, 0.5)), Color(0.15, 0.5, 0.25, 0.95))
	_btn(content, "Vazgeç", func(): open_app(""))




func incoming_call(from: String, lines: Array, on_done: Callable = Callable(), outgoing: bool = false, forced: bool = false, reply: String = "") -> void :
	_call = {"from": from, "lines": lines, "done": on_done, "accepted": outgoing, "forced": forced, "out": outgoing, "reply": reply}
	_call_i = 0
	_typing = 0.0
	if not is_open():
		body.visible = true
		_anim = 0.0
		_was_paused = main.get_tree().paused
		if main.player.vehicle == null:
			main.player.model.set_pose("phone")
	_show("cagri", null, false)
	if not outgoing:
		Sfx.play("click", -4.0, 0.5)
	await main.get_tree().process_frame
	if is_open():
		main.get_tree().paused = true

func _app_call_screen() -> void :
	back_btn.visible = false
	title_lbl.text = ""
	var who: = _lbl(content, str(_call.get("from", "")), 30, Color(1, 1, 1))
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var avatar: = PanelContainer.new()
	var asb: = StyleBoxFlat.new()
	asb.bg_color = Color(0.25, 0.3, 0.4)
	asb.set_corner_radius_all(48)
	avatar.add_theme_stylebox_override("panel", asb)
	avatar.custom_minimum_size = Vector2(96, 96)
	avatar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(avatar)
	var ini: = _lbl(avatar, str(_call.get("from", "?")).substr(0, 1), 44, Color(1, 1, 1))
	ini.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ini.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if not _call.get("accepted", false):
		var st: = _lbl(content, "arıyor…", 16, Color(1, 1, 1, 0.8))
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var sp: = Control.new()
		sp.custom_minimum_size = Vector2(0, 110)
		content.add_child(sp)
		_btn(content, "      Aç", func():
			_call["accepted"] = true
			_typing = 0.0
			_show("cagri", null, false), Color(0.15, 0.6, 0.3, 0.97), 52)
		if not _call.get("forced", false):
			_btn(content, "      Reddet", func(): _end_call(false), Color(0.75, 0.15, 0.15, 0.97), 52)
		return
	var st2: = _lbl(content, "%s  •  %s" % ["arıyorsun" if _call.get("out", false) else "görüşme", "00:%02d" % mini(59, 4 + _call_i * 6)], 14, Color(0.6, 1, 0.7))
	st2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_call_text = _card(str(_call["lines"][_call_i]), 17)
	_call_text.visible_characters = 0
	_typing = 0.0
	var last: bool = _call_i >= (_call["lines"] as Array).size() - 1
	var txt: String = ("Devam" if not last else (str(_call["reply"]) if str(_call.get("reply", "")) != "" else "Kapat"))
	_btn(content, "      " + txt, func():
		var full: String = _call["lines"][_call_i]
		if _call_text.visible_characters < full.length():
			_typing = 999.0
			_call_text.visible_characters = full.length()
			return
		if last:
			_end_call(true)
		else:
			_call_i += 1
			_show("cagri", null, false), Color(0.15, 0.5, 0.25, 0.95) if not last else Color(0.75, 0.15, 0.15, 0.97), 50)

func _end_call(ok: bool) -> void :
	var cb: Callable = _call.get("done", Callable())
	_call = {}
	_call_text = null
	if ok and cb.is_valid():
		cb.call()
	if _app == "cagri":
		if is_open() and _stack.is_empty() and main.get_tree().paused:
			close()
		elif is_open():
			open_app("")


func _app_map() -> void :
	close()
	main.hud.minimap.toggle_big()


func _app_wallet() -> void :
	title_lbl.text = "Cüzdan"
	var l: = _card("Bakiye\n%d ₺" % Game.money, 26, Color(0.6, 1, 0.75))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var fam = main.get("family")
	if fam:
		var owe: int = fam.kira_owed()
		_card(("Kira payın: %d ₺ — %d gün kaldı" % [owe, fam.days_to_rent()]) if owe > 0 else "Kira bu hafta ödendi.", 14, Color(1, 0.9, 0.6))
	var lg: Array = Game.flags.get("cuzdan", [])
	if lg.is_empty():
		_card("Henüz hareket yok.", 14, Color(1, 1, 1, 0.7))
	for i in range(lg.size() - 1, maxi(-1, lg.size() - 16), -1):
		var e: Array = lg[i]
		var amt: int = e[0]
		_card("%s%d ₺   %s\nGün %d, %02d:%02d" % ["+" if amt >= 0 else "", amt, e[1], e[2], int(e[3]), int(fmod(float(e[3]), 1.0) * 60.0)], 14, Color(0.7, 1, 0.75) if amt >= 0 else Color(1, 0.7, 0.65))


func _app_missions() -> void :
	title_lbl.text = "Görevler"
	var st: int = int(Game.flags.get("m_stage", 0))
	var titles: Array = MissionManager.TITLES
	_card("Hikâye — %d. bölüm\n%s" % [st + 1, titles[mini(st, titles.size() - 1)]], 18, Color(1, 0.85, 0.5))
	var hint: String = main.hud.objective_lbl.text
	if hint != "":
		_card(hint, 15)
	if main.missions.target != null:
		_btn(content, "Görev hedefini haritada işaretle", func():
			main.hud.minimap.set_waypoint(main.missions.target)
			main.hud.show_notify("Görev hedefi işaretlendi.")
			close(), Color(0.6, 0.15, 0.15, 0.95))
	var side = main.side
	var sl: Array = []
	if side.active != "":
		sl.append("Süren yan iş: " + {"harac": "Haraç Turu", "teslimat": "Teslimat", "alacak": "Alacak"}.get(side.active, side.active))
	if side.harac_available():
		sl.append("Haraç Turu — Kara Cemil (günde bir)")
	if side.teslimat_available():
		sl.append("Teslimat — Usta Kemal, sanayi (günde bir)")
	if side.alacak_available():
		sl.append("Alacak — Hırt Rüstem")
	_card("Yan işler\n" + ("\n".join(sl.map( func(x): return "• " + x)) if not sl.is_empty() else "Şu an açık yan iş yok."), 14, Color(0.7, 1, 0.75))
	var done: Array = []
	for i in mini(st, titles.size()):
		done.append(titles[i])
	if not done.is_empty():
		_card("Tamamlananlar\n" + ", ".join(done), 13, Color(1, 1, 1, 0.65))


func _app_hood() -> void :
	title_lbl.text = "Mahalle"
	_card("Mahalle itibarın: %d\nSokak itibarın: %d\nAranma: %s" % [Game.rep_mahalle, Game.rep_sokak, "yok" if Game.wanted == 0 else "★".repeat(Game.wanted)], 15)
	var ours: = 0
	var lines: Array = []
	for z in Game.zones:
		var o: String = Game.zones[z]
		if o == "biz":
			ours += 1
		lines.append("%s  —  %s" % [z, {"biz": "Bizim", "cakal": "Çakallar", "kartal": "Kartallar"}.get(o, o)])
	_card("Bölgeler (%d/%d bizim)\n%s" % [ours, Game.zones.size(), "\n".join(lines)], 14)
	_card("Ekip: %d/4%s" % [main.crew_size(), ("\n" + ", ".join(main.crew_members().map( func(n): return n.npc_name))) if main.crew_size() > 0 else ""], 14, Color(0.75, 0.9, 1))


func taxi_cost(to: Vector3) -> int:
	var from: Vector3 = main.player.global_position
	if from.x > 200.0:
		from = main.world.points.get("home_spawn", Vector3.ZERO)
	return clampi(30 + int(from.distance_to(to) * 0.5), 30, 260)

func _app_taxi() -> void :
	title_lbl.text = "Mahalle Taksi"
	var dests: Array = []
	var wp: Vector3 = main.hud.minimap.waypoint
	if wp != Vector3.INF:
		dests.append(["Haritadaki işaret", wp])
	if main.missions.target != null:
		dests.append(["Görev hedefi", main.missions.target])
	var pts: Dictionary = main.world.points
	for d in [["Ev", "home_spawn"], ["Sanayi", "sanayi_kose"], ["Park", "park"], ["Hastane", "hastane"], ["Pazaryeri", "pazar"], ["Yeşilevler (Site)", "site_office"]]:
		if pts.has(d[1]) and pts[d[1]] is Vector3:
			dests.append([d[0], pts[d[1]]])
	if Game.wanted > 0:
		_card("Aranıyorsun. Taksi seni almaz.", 15, Color(1, 0.6, 0.5))
		return
	if main.territory.war_zone != "":
		_card("Bölge savaşı sürüyor. Taksi buraya girmiyor.", 15, Color(1, 0.6, 0.5))
		return
	_card("Nereye? Ücret mesafeye göre.", 14, Color(1, 1, 1, 0.8))
	for d in dests:
		var to: Vector3 = d[1]
		var cost: = taxi_cost(to)
		_btn(content, "%s   —   %d ₺" % [d[0], cost], func(): ride(to, cost), Color(0.45, 0.38, 0.05, 0.95))


func ride(to: Vector3, cost: int) -> void :
	if not Game.spend(cost, "Taksi"):
		_card("Paran yetmiyor.", 15, Color(1, 0.6, 0.5))
		return
	if main.player.vehicle != null:
		main.exit_vehicle_forced()
	var dest: Vector3 = main.pednav.nearest(to) if main.pednav else to
	var mins: = clampf(main.player.global_position.distance_to(dest) / 9.0, 2.0, 25.0)
	_call = {}
	body.visible = false
	main.get_tree().paused = false

	_flash.color = Color(0, 0, 0, 0)
	var tw: = create_tween()
	tw.tween_property(_flash, "color:a", 1.0, 0.35)
	await tw.finished
	Sfx.play("door", -8.0, 1.2)
	main.player.teleport(dest + Vector3(0, 0.2, 0))
	main.cam.snap_behind(main.player.model.rotation.y + PI)
	Game.day_time = fmod(Game.day_time + mins / 60.0, 24.0)
	if main.player.model.pose == "phone":
		main.player.model.set_pose("")
	await main.get_tree().create_timer(0.35).timeout
	var tw2: = create_tween()
	tw2.tween_property(_flash, "color:a", 0.0, 0.45)
	tw2.tween_callback( func(): _flash.color = Color(1, 1, 1, 0))
	for c in main.crew_members():
		c.global_position = dest + Vector3(randf_range(-1.5, 1.5), 0.1, randf_range(-1.5, 1.5))
	main.hud.show_notify("Taksi seni bıraktı. %d ₺ ödedin." % cost)


func _app_music() -> void :
	title_lbl.text = "Müzik"
	var on: bool = Game.flags.get("tel_muzik", false)
	_card("Mahalle FM\n%s" % ("Çalıyor: Arabesk Gece — Hırt Remix" if on else "Kapalı"), 18, Color(1, 0.75, 0.9))
	_btn(content, "Durdur" if on else "Çal", func():
		Game.flags["tel_muzik"] = not on
		Sfx.set_music( not on, -8.0)
		_show("muzik", null, false), Color(0.6, 0.15, 0.4, 0.95))
	_card("Kulaklık takılı değil: müziği etraf da duyar.", 12, Color(1, 1, 1, 0.6))


func _app_camera() -> void :
	title_lbl.text = "Kamera"
	_card("Fotoğraf çekince telefon ve ekran yazıları bir anlığına gizlenir; fotoğraf Galeri'ye kaydedilir.", 14)
	_btn(content, "Fotoğraf çek", func():
		body.visible = false
		main.hud.visible = false
		_photo_t = 0.0, Color(0.3, 0.3, 0.35, 0.95), 52)

func _take_photo() -> void :
	var dir: = "user://ekran_goruntuleri"
	DirAccess.make_dir_recursive_absolute(dir)
	var stamp: = Time.get_datetime_string_from_system(false, true).replace(":", "-").replace("T", "_").replace(" ", "_")
	var img: = root.get_viewport().get_texture().get_image()
	if img:
		img.save_png("%s/HIRT_foto_%s.png" % [dir, stamp])
	_flash.color.a = 0.9
	Sfx.play("click", -2.0, 0.7)
	Game.flags["tel_foto"] = int(Game.flags.get("tel_foto", 0)) + 1

func _app_gallery() -> void :
	title_lbl.text = "Galeri"
	var dir: = "user://ekran_goruntuleri"
	var files: Array = []
	var da: = DirAccess.open(dir)
	if da:
		for f in da.get_files():
			if f.ends_with(".png"):
				files.append(f)
	files.sort()
	files.reverse()
	if files.is_empty():
		_card("Henüz fotoğraf yok. Kamera'dan çekebilirsin.", 14, Color(1, 1, 1, 0.7))
		return
	_card("%d fotoğraf\n%s" % [files.size(), ProjectSettings.globalize_path(dir)], 12, Color(1, 1, 1, 0.7))
	var grid: = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	content.add_child(grid)
	for i in mini(6, files.size()):
		var img: = Image.load_from_file("%s/%s" % [dir, files[i]])
		if img == null:
			continue
		img.resize(136, int(136.0 * img.get_height() / maxf(1.0, img.get_width())), Image.INTERPOLATE_BILINEAR)
		var tr: = TextureRect.new()
		tr.texture = ImageTexture.create_from_image(img)
		tr.custom_minimum_size = Vector2(136, 77)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		grid.add_child(tr)


func _app_settings() -> void :
	title_lbl.text = "Ayarlar"
	var quiet: bool = Game.flags.get("tel_sessiz", false)
	_btn(content, "Bildirim sesi: " + ("Kapalı" if quiet else "Açık"), func():
		Game.flags["tel_sessiz"] = not quiet
		_show("ayarlar", null, false))
	_btn(content, "Duvar kâğıdı değiştir (%d/%d)" % [_sel_wall + 1, WALLS.size()], func():
		_set_wall(_sel_wall + 1)
		Game.flags["tel_wall"] = _sel_wall
		_show("ayarlar", null, false))
	_btn(content, "Tüm mesajları okundu say", func():
		for m in msgs():
			m["r"] = true
		_show("ayarlar", null, false))
	_card("HIRT OS 2.4\nTelefon: P tuşu  •  Geri: Esc / sağ tık", 12, Color(1, 1, 1, 0.6))


func on_new_day() -> void :
	var fam = main.get("family")
	if fam and fam.kira_owed() > 0 and fam.days_to_rent() <= 1:
		send("Annem", "Oğlum yarın kira günü. Senin payın %d lira, unutma. Hacı Bekir yine kapıya dayanmasın." % fam.kira_owed())
	if main.side.teslimat_available() and Game.day % 2 == 0:
		send("Usta Kemal", "Delikanlı, bugün götürülecek bir araba var. Sanayiye uğra, 250 lira.")
	if main.side.harac_available() and Game.day % 3 == 0:
		send("Kara Cemil", "Bugün haraç günü. Gel, turu sen at.")


func refresh_from_save() -> void :
	_set_wall(int(Game.flags.get("tel_wall", 0)))


func _app_gram() -> void :
	title_lbl.text = "Mahallegram"
	var liked: Array = Game.flags.get("gram_like", [])
	var posts: Array = []
	var st: int = int(Game.flags.get("m_stage", 0))
	var ours: = 0
	for z in Game.zones:
		if Game.zones[z] == "biz":
			ours += 1
	posts.append(["@hirt_cay_ocagi", "Hasan Abi'nin ocağında ilk çaylar demlendi. Kapı açık, gel otur. ☕", 34 + Game.day % 9])
	if ours > 0:
		posts.append(["@mahalle_haber", "Semtin %d bölgesi artık 'yeni gençlerin'. Esnaf memnun, Çakallar küplere biniyor." % ours, 120 + ours * 15])
	if main.crew_size() > 0:
		var names: Array = main.crew_members().map( func(n): return n.npc_name)
		posts.append(["@sanayi_kose", "Ekip toplandı: %s. Bugün mahalle bizden sorulur. 💪" % ", ".join(names), 58 + names.size() * 7])
	if st >= 4:
		posts.append(["@hasan_bakkal", "Camı kırılan bakkal benim, ama artık kimse cama dokunmuyor. Sağ olun gençler.", 210])
	if st >= 16:
		posts.append(["@pazarci_hatice", "Kartallar yine tezgâhları devirdi. Bu sefer yalnız değiliz ama!", 88])
	posts.append(["@usta_kemal", "Sanayi Sitesi açıldı: lastik, yağ, kaporta, boya, motor. Hepsi Ana Cadde'de, Hırt Çay Ocağı'nın iki yanında.", 77])
	posts.append(["@efe_2015", "abim yine geç geldi 😴 ama bana çikolata aldı", 12])
	if Game.flags.get("tel_foto", 0) > 0:
		posts.push_front(["@hirt", "Mahalleden bir kare. 📸 (#%d)" % int(Game.flags.get("tel_foto", 0)), 40 + int(Game.flags.get("tel_foto", 0)) * 6])
	for i in posts.size():
		var p: Array = posts[i]
		var key: String = "%s|%s" % [p[0], str(p[1]).substr(0, 18)]
		var is_liked: bool = liked.has(key)
		_card("%s\n%s" % [p[0], p[1]], 14)
		_btn(content, ("♥ %d  Beğendin" if is_liked else "♡ %d  Beğen") % (int(p[2]) + (1 if is_liked else 0)), func():
			var lk: Array = Game.flags.get("gram_like", [])
			if lk.has(key):
				lk.erase(key)
			else:
				lk.append(key)
			Game.flags["gram_like"] = lk
			_show("gram", null, false), Color(0.6, 0.15, 0.35, 0.85) if is_liked else Color(0.16, 0.17, 0.2, 0.85), 30)


func _app_weather() -> void :
	title_lbl.text = "Hava"
	var r: = RandomNumberGenerator.new()
	var days: Array = []
	for i in 5:
		r.seed = (Game.day + i) * 7919
		var hi: = r.randi_range(12, 26)
		days.append([DAYS[(Game.day - 1 + i) % 7], hi, hi - r.randi_range(5, 10), ["Güneşli", "Parçalı bulutlu", "Bulutlu", "Hafif yağmur", "Rüzgârlı"][r.randi() % 5]])
	var t: float = Game.day_time
	var now: int = int(lerpf(days[0][2], days[0][1], clampf(1.0 - absf(t - 14.0) / 10.0, 0.0, 1.0)))
	var top: = HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(top)
	top.add_child(IconArt.make("hava", Color(0.25, 0.6, 0.95, 0.0), 70.0, 0.0))
	var big: = _lbl(top, "%d°" % now, 48, Color(1, 1, 1))
	big.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var l: = _lbl(content, "Mahalle · %s\nEn yüksek %d°  En düşük %d°" % [days[0][3], days[0][1], days[0][2]], 15, Color(1, 1, 1, 0.9))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in range(1, 5):
		var d: Array = days[i]
		_card("%s   %d° / %d°   %s" % [d[0], d[1], d[2], d[3]], 14)
	_card("Gün batımı 19:40 · Nem %%%d · Rüzgâr %d km/sa" % [40 + (Game.day * 13) % 40, 5 + (Game.day * 7) % 20], 12, Color(1, 1, 1, 0.7))


func _app_calc() -> void :
	title_lbl.text = "Hesap Makinesi"
	var disp: = _card(str(_calc["shown"]), 34)
	disp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var grid: = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	content.add_child(grid)
	for k in ["7", "8", "9", "÷", "4", "5", "6", "×", "1", "2", "3", "-", "C", "0", "=", "+"]:
		var key: String = k
		var op: = key in ["÷", "×", "-", "+", "="]
		var b: = _btn(grid, key, func(): _calc_key(key), Color(0.85, 0.5, 0.1, 0.95) if op else (Color(0.5, 0.15, 0.15, 0.95) if key == "C" else Color(0.22, 0.23, 0.27, 0.95)), 52)
		b.custom_minimum_size = Vector2(62, 52)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_font_size_override("font_size", 22)
	_card("Kira payı, borç, haraç... Hesabını bil.", 12, Color(1, 1, 1, 0.6))

func _calc_key(k: String) -> void :
	var c: = _calc
	if k == "C":
		c["shown"] = "0";c["acc"] = 0.0;c["op"] = "";c["fresh"] = true
	elif k in ["÷", "×", "-", "+", "="]:
		var v: = float(c["shown"])
		var acc: float = c["acc"]
		match str(c["op"]):
			"+": acc += v
			"-": acc -= v
			"×": acc *= v
			"÷": acc = acc / v if v != 0.0 else 0.0
			_: acc = v
		c["acc"] = acc
		c["shown"] = str(snappedf(acc, 0.01)).trim_suffix(".0")
		c["op"] = "" if k == "=" else k
		c["fresh"] = true
	else:
		if c["fresh"] or c["shown"] == "0":
			c["shown"] = k
		elif str(c["shown"]).length() < 12:
			c["shown"] = str(c["shown"]) + k
		c["fresh"] = false
	_show("hesap", null, false)
