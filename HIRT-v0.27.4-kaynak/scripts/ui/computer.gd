class_name RoomComputer
extends CanvasLayer












var main: Node
var active: = false
var _estate_terminal: = false
var _estate_camera: Camera3D
var _estate_status: = ""
var _estate_sun_was: = true
var cam: Camera3D
var root: Control
var win: Panel
var desk: Control
var task_lbl: Label
var body: VBoxContainer
var title_lbl: Label
var _app: = ""
var _snake: Dictionary = {}
var _snake_t: = 0.0
var _grid: Control
var _hud_was: = true

const ITEMS_SHOP: = ["ilk_yardim", "bandaj", "agri_kesici", "enerji", "durum", "simit", "ayran", "cikolata"]
const APPS: = [["haber", "Mahalle Postası", Color(0.75, 0.2, 0.18)], ["forum", "Mahalle Forumu", Color(0.25, 0.5, 0.85)], ["eposta", "E-Posta", Color(0.2, 0.6, 0.75)], 
	["market", "Online Market", Color(0.95, 0.55, 0.12)], ["tv", "Mahalle TV", Color(0.45, 0.2, 0.7)], ["hava", "Hava Durumu", Color(0.25, 0.6, 0.95)], 
	["not", "Not Defteri", Color(0.85, 0.7, 0.15)], ["yilan", "Yılan", Color(0.2, 0.62, 0.3)], ["mayin", "Mayın Tarlası", Color(0.5, 0.5, 0.55)], 
	["muzik", "Mahalle FM", Color(0.9, 0.3, 0.6)], ["store", "Hırt Store", Color(0.1, 0.62, 0.55)]]

## v0.26: iş odaklı uygulamalar (ofiste masaüstünün başında, oyunlar gizli)
const BIZ_APPS: = [["isler", "İşler Paneli", Color(0.15, 0.45, 0.3)], ["isletme", "İşletmelerim", Color(0.85, 0.35, 0.1)], ["ihale", "İhaleler", Color(0.6, 0.35, 0.1)],
	["muhasebe", "Muhasebe", Color(0.25, 0.3, 0.45)], ["ekip", "Ekip", Color(0.5, 0.15, 0.2)]]
const OFFICE_HIDE: = ["yilan", "mayin", "tv", "muzik"]

const STORE_APPS: = [
	["vpn", "Hırt VPN", Color(0.15, 0.35, 0.8), 150, "Bağlantını gizler. Açıkken polis izini daha çabuk kaybeder, Darkweb'e girebilirsin."], 
	["darkweb", "Darkweb", Color(0.12, 0.12, 0.14), 0, "Gizli pazar: silah, mermi, sahte kimlik, muhbir bilgisi. VPN açık olmadan girme!"], 
	["cmd", "Cmd", Color(0.05, 0.05, 0.05), 50, "Komut satırı. 'yardim' yaz. Hacker'lığa meraklıysan..."], 
	["emlakci", "Emlakçı Nihat", Color(0.12, 0.35, 0.55), 0, "Satılık evleri gör, internetten tapu al, kira gelirini izle."], 
	["coin", "HırtCoin", Color(0.85, 0.6, 0.1), 0, "Mahallenin kripto parası. Fiyatı her gün değişir: ucuzken al, pahalıyken sat."], 
	["cctv", "Mahalle Kameraları", Color(0.3, 0.32, 0.36), 300, "Semtin güvenlik kameraları: hangi bölgede kaç Çakal, kaç polis var."], 
]
const DARK_ITEMS: = [["tabanca", 1.15], ["altipatlar", 1.15], ["pompali", 1.1], ["tarama", 1.05], ["piyade", 1.0], ["mermi_9", 1.3], ["mermi_556", 1.3], ["mermi_38", 1.3], ["fisek_12", 1.3]]
var _cmd_log: RichTextLabel
var _cmd_in: LineEdit
var appwin: Panel
var icons_box: GridContainer
var win_icon: IconArt
var tab_lbl: Label
var sky: Control
var _tv_t: = 0.0
var _tv: Control
var _mines: Dictionary = {}
## v0.42.0: yeni arayüz parçaları
var widgets: Control
var _titlebar: Panel
var _brand: Label
var _led: ColorRect
var _pins: HBoxContainer
var _tray: Control
var _start: Panel
var _maxed: = true   # v0.63.0: uygulamalar varsayılan olarak tam ekran açılır
var _clock_lbl: Label
var _date_lbl: Label

func _ready() -> void :
	layer = 34
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	win = Panel.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.02, 0.025)
	sb.set_corner_radius_all(14)
	sb.border_width_left = 12
	sb.border_width_right = 12
	sb.border_width_top = 12
	sb.border_width_bottom = 30
	sb.border_color = Color(0.075, 0.078, 0.085)
	sb.shadow_color = Color(0, 0, 0, 0.65)
	sb.shadow_size = 28
	sb.anti_aliasing = true
	win.add_theme_stylebox_override("panel", sb)
	win.theme = _make_theme()
	root.add_child(win)
	# v0.42.0: monitör çenesi — marka ve güç ışığı
	_brand = Label.new()
	_brand.text = "H I R T"
	_brand.add_theme_font_size_override("font_size", 11)
	_brand.add_theme_color_override("font_color", Color(0.55, 0.57, 0.6, 0.8))
	_brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	win.add_child(_brand)
	_led = ColorRect.new()
	_led.color = Color(0.25, 0.85, 0.45)
	_led.size = Vector2(5, 5)
	win.add_child(_led)
	desk = Control.new()
	desk.clip_contents = true
	win.add_child(desk)
	sky = Control.new()
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.draw.connect(_draw_wallpaper)
	desk.add_child(sky)
	widgets = Control.new()
	widgets.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desk.add_child(widgets)

	icons_box = GridContainer.new()
	icons_box.columns = 2
	icons_box.position = Vector2(12, 14)
	icons_box.add_theme_constant_override("h_separation", 6)
	icons_box.add_theme_constant_override("v_separation", 4)
	desk.add_child(icons_box)
	_rebuild_icons()

	appwin = Panel.new()
	var ws: = StyleBoxFlat.new()
	ws.bg_color = Color(0.085, 0.09, 0.105, 0.985)
	ws.set_corner_radius_all(10)
	ws.set_border_width_all(1)
	ws.border_color = Color(1, 1, 1, 0.1)
	ws.shadow_color = Color(0, 0, 0, 0.55)
	ws.shadow_size = 24
	ws.shadow_offset = Vector2(0, 6)
	ws.anti_aliasing = true
	appwin.add_theme_stylebox_override("panel", ws)
	desk.add_child(appwin)
	_titlebar = Panel.new()
	_titlebar.anchor_right = 1
	_titlebar.offset_bottom = 38
	_titlebar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	appwin.add_child(_titlebar)
	_set_titlebar(Color(0.3, 0.3, 0.35))
	win_icon = IconArt.make("haber", Color(0.3, 0.3, 0.35), 22.0, 6.0)
	win_icon.position = Vector2(12, 8)
	appwin.add_child(win_icon)
	title_lbl = Label.new()
	title_lbl.add_theme_font_size_override("font_size", 15)
	title_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	title_lbl.position = Vector2(44, 9)
	appwin.add_child(title_lbl)
	# pencere düğmeleri: küçült (masaüstüne), büyüt, kapat
	var wb: = [["—", func(): _show(""), Color(1, 1, 1, 0.12)], ["▢", func():
		_maxed = not _maxed
		_layout(), Color(1, 1, 1, 0.12)], ["✕", func(): _show(""), Color(0.85, 0.2, 0.18)]]
	for k in 3:
		var xb: = Button.new()
		xb.text = wb[k][0]
		xb.anchor_left = 1
		xb.anchor_right = 1
		xb.offset_left = -46 * (3 - k)
		xb.offset_right = -46 * (2 - k) - 2
		xb.offset_top = 2
		xb.offset_bottom = 36
		xb.focus_mode = Control.FOCUS_NONE
		xb.add_theme_font_size_override("font_size", 14)
		var hn: = StyleBoxFlat.new()
		hn.bg_color = Color(0, 0, 0, 0)
		var hh: = StyleBoxFlat.new()
		hh.bg_color = wb[k][2]
		hh.set_corner_radius_all(6)
		xb.add_theme_stylebox_override("normal", hn)
		xb.add_theme_stylebox_override("hover", hh)
		xb.add_theme_stylebox_override("pressed", hh)
		xb.add_theme_color_override("font_color", Color(0.85, 0.87, 0.9))
		xb.add_theme_color_override("font_hover_color", Color.WHITE)
		xb.pressed.connect(wb[k][1])
		appwin.add_child(xb)
	var sc: = ScrollContainer.new()
	sc.anchor_right = 1
	sc.anchor_bottom = 1
	sc.offset_left = 16
	sc.offset_top = 48
	sc.offset_right = -12
	sc.offset_bottom = -12
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	appwin.add_child(sc)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	sc.add_child(body)

	var bar: = Panel.new()
	var bs: = StyleBoxFlat.new()
	bs.bg_color = Color(0.055, 0.06, 0.075, 0.86)
	bs.border_width_top = 1
	bs.border_color = Color(1, 1, 1, 0.09)
	bar.add_theme_stylebox_override("panel", bs)
	bar.anchor_left = 0
	bar.anchor_right = 1
	bar.anchor_top = 1
	bar.anchor_bottom = 1
	bar.offset_top = -44
	desk.add_child(bar)
	var sb2: = Button.new()
	sb2.text = "      Başlat"
	sb2.add_theme_font_size_override("font_size", 14)
	sb2.anchor_top = 1
	sb2.anchor_bottom = 1
	sb2.offset_top = -40
	sb2.offset_bottom = -4
	sb2.offset_left = 6
	sb2.offset_right = 112
	sb2.focus_mode = Control.FOCUS_NONE
	sb2.pressed.connect(_toggle_start)
	desk.add_child(sb2)
	var emb: = Control.new()
	emb.custom_minimum_size = Vector2(22, 22)
	emb.size = Vector2(22, 22)
	emb.position = Vector2(10, 7)
	emb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emb.draw.connect(func(): _draw_emblem(emb, 22.0))
	sb2.add_child(emb)
	_pins = HBoxContainer.new()
	_pins.add_theme_constant_override("separation", 4)
	_pins.anchor_top = 1
	_pins.anchor_bottom = 1
	_pins.offset_top = -40
	_pins.offset_bottom = -4
	_pins.offset_left = 124
	desk.add_child(_pins)
	tab_lbl = Label.new()
	tab_lbl.add_theme_font_size_override("font_size", 13)
	tab_lbl.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0, 0.85))
	tab_lbl.anchor_top = 1
	tab_lbl.anchor_bottom = 1
	tab_lbl.offset_top = -31
	tab_lbl.offset_left = 470
	tab_lbl.visible = false
	desk.add_child(tab_lbl)
	task_lbl = Label.new()
	task_lbl.add_theme_font_size_override("font_size", 13)
	task_lbl.add_theme_color_override("font_color", Color(0.88, 0.9, 0.94))
	task_lbl.anchor_left = 0
	task_lbl.anchor_right = 1
	task_lbl.anchor_top = 1
	task_lbl.anchor_bottom = 1
	task_lbl.offset_top = -40
	task_lbl.offset_bottom = -4
	task_lbl.offset_left = 12
	task_lbl.offset_right = -14
	task_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	task_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	desk.add_child(task_lbl)
	_tray = Control.new()
	_tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tray.anchor_left = 1
	_tray.anchor_right = 1
	_tray.anchor_top = 1
	_tray.anchor_bottom = 1
	_tray.offset_left = -320
	_tray.offset_right = -230
	_tray.offset_top = -40
	_tray.offset_bottom = -4
	_tray.draw.connect(_draw_tray)
	desk.add_child(_tray)
	_build_start_menu()
	root.visible = false


func _rebuild_icons() -> void :
	for c in icons_box.get_children():
		icons_box.remove_child(c)
		c.queue_free()
	var list: Array = []
	for ap in APPS:
		if _office and ap[0] in OFFICE_HIDE:
			continue
		if ap[0] == "store":
			list.push_front(ap)
		else:
			list.append(ap)
	if _office:
		list = BIZ_APPS + list
	else:
		list.append(BIZ_APPS[0])
	for sa in STORE_APPS:
		if installed(sa[0]):
			list.append([sa[0], sa[1], sa[2]])
	_icon_count = list.size()
	for ap in list:
		var id: String = ap[0]
		var b: = Button.new()
		b.custom_minimum_size = Vector2(88, 88)
		b.focus_mode = Control.FOCUS_NONE
		var bn: = StyleBoxFlat.new()
		bn.bg_color = Color(0, 0, 0, 0)
		var bh: = StyleBoxFlat.new()
		bh.bg_color = Color(1, 1, 1, 0.14)
		bh.set_corner_radius_all(8)
		bh.set_border_width_all(1)
		bh.border_color = Color(1, 1, 1, 0.18)
		b.add_theme_stylebox_override("normal", bn)
		b.add_theme_stylebox_override("hover", bh)
		b.add_theme_stylebox_override("pressed", bh)
		var vb: = VBoxContainer.new()
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.add_child(vb)
		var ic: = IconArt.make(id, ap[2], 44.0, 12.0)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		vb.add_child(ic)
		var nl: = Label.new()
		nl.text = ap[1]
		nl.add_theme_font_size_override("font_size", 11)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.max_lines_visible = 2
		nl.custom_minimum_size = Vector2(86, 0)
		nl.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
		nl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
		nl.add_theme_constant_override("shadow_offset_x", 1)
		nl.add_theme_constant_override("shadow_offset_y", 1)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(nl)
		b.pressed.connect( func():
			Sfx.play("click", -12.0, 1.3)
			_show(id))
		icons_box.add_child(b)

## v0.63.0: simgeler görev çubuğunun altına taşmasın — sütun sayısı ekran yüksekliğine göre
var _icon_count: = 0
func _fit_icons() -> void:
	var rows: = maxi(1, int((desk.size.y - 70.0) / 94.0))
	var cols: = maxi(1, int(ceil(float(_icon_count) / float(rows))))
	if icons_box.columns != cols:
		icons_box.columns = cols
	icons_box.size = Vector2.ZERO

static func installed(id: String) -> bool:
	return (Game.flags.get("pc_apps", []) as Array).has(id)

func setup(m: Node) -> void :
	main = m

func is_open() -> bool:
	return active

func _layout() -> void :
	var vs: Vector2 = root.get_viewport_rect().size
	# v0.63.0: ekran daha büyük — uygulamalar fotoğraflı ve geniş
	var w: = minf(vs.x * 0.92, 1560.0)
	var h: = minf(vs.y * 0.9, 900.0)
	win.position = Vector2((vs.x - w) * 0.5, (vs.y - h) * 0.42)
	win.size = Vector2(w, h)
	desk.position = Vector2(12, 12)
	desk.size = Vector2(w - 24, h - 42)
	_brand.position = Vector2(0, h - 26)
	_brand.size = Vector2(w, 20)
	_led.position = Vector2(w - 40, h - 18)
	var ix: float = icons_box.size.x + 26.0
	_fit_icons()
	if _maxed:
		appwin.position = Vector2(8, 8)
		appwin.size = Vector2(desk.size.x - 16, desk.size.y - 60)
	else:
		appwin.position = Vector2(ix, 14)
		appwin.size = Vector2(desk.size.x - ix - 14, desk.size.y - 70)
	if widgets:
		widgets.position = Vector2(desk.size.x - 300, 16)
		widgets.size = Vector2(284, desk.size.y - 70)
	if _start:
		_start.position = Vector2(6, desk.size.y - 50 - _start.size.y)


## v0.23.2: aynı bilgisayar evde ve çay ocağındaki ofiste açılır (koltuk yönüne göre)
var _seat: = Vector3.INF
var _office: = false
var _seat_yaw: = 0.0
func _rot(v: Vector3) -> Vector3:
	return v.rotated(Vector3.UP, _seat_yaw)

func sit(seat_at: Vector3 = Vector3.INF, yaw: float = 0.0) -> void :
	if active:
		return
	_estate_sun_was = main.sun.visible
	_office = seat_at != Vector3.INF
	_seat = seat_at if seat_at != Vector3.INF else main.world.points["home_pc"]
	_seat_yaw = yaw if seat_at != Vector3.INF else 0.0
	var seat: Vector3 = _seat
	main.player.teleport(seat + _rot(Vector3(0, 0.05, 0.12)), _seat_yaw)
	main.player.model.set_pose("sit")
	main.player.model.look_at_point(seat + _rot(Vector3(0, 1.0, 0.7)))
	active = true
	if cam == null:
		cam = Camera3D.new()
		cam.fov = 58.0
		main.add_child(cam)
	cam.global_position = seat + _rot(Vector3(1.05, 1.75, -1.25))
	cam.look_at(seat + _rot(Vector3(-0.1, 0.95, 0.55)), Vector3.UP)
	cam.make_current()
	_hud_was = main.hud.visible
	main.hud.visible = false
	root.visible = true
	_rebuild_icons()
	_layout()
	_show("")
	Sfx.play("click", -6.0, 0.8)
	await main.get_tree().process_frame
	if active:
		main.get_tree().paused = true

func open_estate() -> void :
	if DemoGate.enabled():
		main.hud.show_notify(DemoGate.message("Emlakçı Nihat"))
		return
	if active:
		return
	_estate_sun_was = main.sun.visible
	main.hud.hide_dialog()
	_estate_terminal = true
	active = true
	_hud_was = main.hud.visible
	main.hud.visible = false
	root.visible = true
	_rebuild_icons()
	_layout()
	_show("emlakci")
	await main.get_tree().process_frame
	if active:
		main.get_tree().paused = true

func stand() -> void :
	if not active:
		return
	_clear()
	active = false
	root.visible = false
	_snake = {}
	main.get_tree().paused = false
	main.hud.visible = _hud_was
	if _estate_terminal:
		_estate_terminal = false
		_clear()
		return
	main.player.model.set_pose("")
	main.player.model.look_at_point(null)
	var seat: Vector3 = _seat if _seat != Vector3.INF else main.world.points["home_pc"]
	main.player.teleport(seat + _rot(Vector3(0.6, 0.2, -0.3)), _seat_yaw + PI)
	if main.cam and main.cam.camera:
		main.cam.camera.make_current()
		main.cam.snap_behind(0.0)

func _process(delta: float) -> void :
	if not active:
		return
	_layout()
	var t: float = Game.day_time
	task_lbl.text = tr("%02d:%02d\nGün %d") % [int(t), int(fmod(t, 1.0) * 60.0), Game.day]
	if _clock_lbl and is_instance_valid(_clock_lbl) and widgets.visible:
		_clock_lbl.text = "%02d:%02d" % [int(t), int(fmod(t, 1.0) * 60.0)]
	if _app == "tv" and _tv != null and is_instance_valid(_tv):
		_tv_t += delta
		_tv.queue_redraw()
	if _app == "yilan" and not _snake.is_empty():
		_snake_t += delta
		if _snake_t > maxf(0.06, 0.14 - _snake["len"] * 0.002):
			_snake_t = 0.0
			_snake_step()

func _unhandled_input(event: InputEvent) -> void :
	if not active:
		return
	if event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and event.physical_keycode == KEY_BACKSPACE):
		get_viewport().set_input_as_handled()
		if _app != "":
			_show("")
		else:
			stand()
		return
	if _app == "yilan" and event is InputEventKey and event.pressed and not _snake.is_empty():
		if _snake["dead"] and event.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_E]:
			_show("yilan")
			get_viewport().set_input_as_handled()
			return
		var d: Vector2i = _snake["dir"]
		var nd: = d
		match event.physical_keycode:
			KEY_W, KEY_UP: nd = Vector2i(0, -1)
			KEY_S, KEY_DOWN: nd = Vector2i(0, 1)
			KEY_A, KEY_LEFT: nd = Vector2i(-1, 0)
			KEY_D, KEY_RIGHT: nd = Vector2i(1, 0)
		if nd != - d:
			_snake["next"] = nd
			_snake["go"] = true
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact"):
		var f: = root.get_viewport().gui_get_focus_owner()
		if f is Button:
			(f as Button).pressed.emit()
			get_viewport().set_input_as_handled()


func _clear() -> void :
	if is_instance_valid(_estate_camera):
		main.sun.visible = _estate_sun_was
	_estate_camera = null
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()

func _text(t: String, size: int = 16, col: Color = Color(0.92, 0.94, 0.97)) -> Label:
	var l: = Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(l)
	return l

func _box(t: String, size: int = 15, bgc: Color = Color(1, 1, 1, 0.06)) -> Label:
	var pc: = PanelContainer.new()
	var s: = StyleBoxFlat.new()
	s.bg_color = bgc
	s.set_corner_radius_all(10)
	s.set_border_width_all(1)
	s.border_color = Color(1, 1, 1, 0.06)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	pc.add_theme_stylebox_override("panel", s)
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l: = Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	pc.add_child(l)
	body.add_child(pc)
	return l

func _btn(parent: Node, t: String, cb: Callable) -> Button:
	var b: = Button.new()
	b.text = t
	b.add_theme_font_size_override("font_size", 15)
	b.custom_minimum_size = Vector2(0, 36)
	b.pressed.connect( func():
		Sfx.play("click", -12.0, 1.3)
		cb.call())
	parent.add_child(b)
	return b

func _show(app: String) -> void :
	_app = app
	_snake = {}
	_tv = null
	_clear()
	appwin.visible = app != ""
	widgets.visible = app == ""
	icons_box.visible = app == "" or not _maxed
	if _start:
		_start.visible = false
	tab_lbl.text = "▣ Masaüstü" if app == "" else "▣ " + _app_name(app)
	if app != "":
		win_icon.icon_id = app
		win_icon.base = _app_col(app)
		win_icon.queue_redraw()
		_set_titlebar(_app_col(app))
	_rebuild_pins()
	sky.queue_redraw()
	match app:
		"": _desktop()
		"haber": _news2()
		"forum": _forum2()
		"eposta": _mail2()
		"market": _market2()
		"yilan": _snake_app()
		"muzik": _music2()
		"tv": _tv_app2()
		"hava": _weather2()
		"not": _notes2()
		"mayin": _mines_app()
		"store": _store2()
		"vpn": _vpn_app2()
		"darkweb": _darkweb2()
		"cmd": _cmd_app()
		"emlakci":
			if DemoGate.enabled():
				_text(DemoGate.message("Emlakçı Nihat"), 24)
			else:
				_emlak2()
		"coin": _coin2()
		"cctv": _cctv2()
		"isler": _biz2()
		"isletme": _isl_list()
		"ihale": _tenders2()
		"muhasebe": _ledger2()
		"ekip": _crew2()
	sky.queue_redraw()
	var bs: Array = (body if app != "" else icons_box).find_children("*", "Button", true, false)
	if not bs.is_empty():
		var fb: Button = bs[0]
		( func(): if is_instance_valid(fb) and fb.is_inside_tree(): fb.grab_focus()).call_deferred()

func _app_name(id: String) -> String:
	for ap in APPS + STORE_APPS + BIZ_APPS:
		if ap[0] == id:
			return ap[1]
	return id

func _app_col(id: String) -> Color:
	for ap in APPS + STORE_APPS + BIZ_APPS:
		if ap[0] == id:
			return ap[2]
	return Color(0.3, 0.3, 0.35)

func _desktop() -> void :
	title_lbl.text = "Hırt Holding · Ofis" if _office else "Masaüstü"
	_build_widgets()


## ------------------------------------------------------------------ v0.42.0: masaüstü tasarımı
func _make_theme() -> Theme:
	var th: = Theme.new()
	var acc: = Color(0.95, 0.55, 0.2)
	var mk: = func(bg: Color, border: Color, bw: int = 1) -> StyleBoxFlat:
		var sb: = StyleBoxFlat.new()
		sb.bg_color = bg
		sb.set_corner_radius_all(7)
		sb.set_border_width_all(bw)
		sb.border_color = border
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		sb.anti_aliasing = true
		return sb
	th.set_stylebox("normal", "Button", mk.call(Color(1, 1, 1, 0.07), Color(1, 1, 1, 0.09)))
	th.set_stylebox("hover", "Button", mk.call(Color(acc.r, acc.g, acc.b, 0.22), Color(acc.r, acc.g, acc.b, 0.55)))
	th.set_stylebox("pressed", "Button", mk.call(Color(acc.r, acc.g, acc.b, 0.4), acc))
	th.set_stylebox("disabled", "Button", mk.call(Color(1, 1, 1, 0.025), Color(1, 1, 1, 0.04)))
	th.set_stylebox("focus", "Button", mk.call(Color(0, 0, 0, 0), Color(acc.r, acc.g, acc.b, 0.7), 2))
	th.set_color("font_color", "Button", Color(0.92, 0.93, 0.96))
	th.set_color("font_hover_color", "Button", Color(1, 1, 1))
	th.set_color("font_pressed_color", "Button", Color(1, 1, 1))
	th.set_color("font_disabled_color", "Button", Color(1, 1, 1, 0.3))
	th.set_color("font_color", "Label", Color(0.9, 0.92, 0.95))
	var le: StyleBoxFlat = mk.call(Color(0, 0, 0, 0.35), Color(1, 1, 1, 0.12))
	th.set_stylebox("normal", "LineEdit", le)
	th.set_stylebox("focus", "LineEdit", mk.call(Color(0, 0, 0, 0.45), acc))
	var sbg: = StyleBoxFlat.new()
	sbg.bg_color = Color(1, 1, 1, 0.03)
	sbg.set_corner_radius_all(4)
	var sgr: = StyleBoxFlat.new()
	sgr.bg_color = Color(1, 1, 1, 0.22)
	sgr.set_corner_radius_all(4)
	var sgh: = sgr.duplicate()
	sgh.bg_color = Color(acc.r, acc.g, acc.b, 0.7)
	for sbn in ["VScrollBar", "HScrollBar"]:
		th.set_stylebox("scroll", sbn, sbg)
		th.set_stylebox("grabber", sbn, sgr)
		th.set_stylebox("grabber_highlight", sbn, sgh)
		th.set_stylebox("grabber_pressed", sbn, sgh)
	return th

func _set_titlebar(col: Color) -> void:
	var tb: = StyleBoxFlat.new()
	tb.bg_color = col.darkened(0.62)
	tb.bg_color.a = 0.98
	tb.corner_radius_top_left = 10
	tb.corner_radius_top_right = 10
	tb.border_width_bottom = 2
	tb.border_color = col.lightened(0.05)
	tb.anti_aliasing = true
	_titlebar.add_theme_stylebox_override("panel", tb)

## HIRT logosu: yuvarlatılmış kare içinde stilize "H" ve çay bardağı kıvrımı
func _draw_emblem(c: Control, s: float) -> void:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.92, 0.38, 0.12)
	sb.set_corner_radius_all(int(s * 0.28))
	sb.anti_aliasing = true
	c.draw_style_box(sb, Rect2(Vector2.ZERO, Vector2(s, s)))
	var w: = s * 0.13
	c.draw_rect(Rect2(s * 0.27, s * 0.22, w, s * 0.56), Color.WHITE)
	c.draw_rect(Rect2(s * 0.6, s * 0.22, w, s * 0.56), Color.WHITE)
	c.draw_rect(Rect2(s * 0.27, s * 0.45, s * 0.46, w), Color.WHITE)
	c.draw_arc(Vector2(s * 0.5, s * 0.82), s * 0.14, PI, TAU, 10, Color(1, 1, 1, 0.75), 1.5)

func _draw_tray() -> void:
	var t: = _tray
	var y: = t.size.y * 0.5
	# Wi-Fi yayları
	var c: = Vector2(10, y + 6)
	for k in 3:
		t.draw_arc(c, 4.0 + k * 4.0, -PI * 0.75, -PI * 0.25, 10, Color(0.9, 0.92, 0.95, 0.9 - k * 0.15), 1.6, true)
	t.draw_circle(c, 1.6, Color(0.9, 0.92, 0.95))
	# hoparlör
	var sx: = 34.0
	t.draw_rect(Rect2(sx, y - 3, 4, 6), Color(0.9, 0.92, 0.95))
	t.draw_colored_polygon(PackedVector2Array([Vector2(sx + 4, y - 3), Vector2(sx + 9, y - 7), Vector2(sx + 9, y + 7), Vector2(sx + 4, y + 3)]), Color(0.9, 0.92, 0.95))
	for k in 2:
		t.draw_arc(Vector2(sx + 10, y), 3.5 + k * 3.5, -PI * 0.3, PI * 0.3, 8, Color(0.9, 0.92, 0.95, 0.8 - k * 0.25), 1.4, true)
	# bakiye
	t.draw_string(ThemeDB.fallback_font, Vector2(58, y + 5), "%s ₺" % _money_str(Game.money), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.55, 0.9, 0.55))

func _money_str(v: int) -> String:
	var s: = str(absi(v))
	var out: = ""
	while s.length() > 3:
		out = "." + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if v < 0 else "") + s + out

func _rebuild_pins() -> void:
	if _pins == null:
		return
	for c in _pins.get_children():
		_pins.remove_child(c)
		c.queue_free()
	var ids: Array = (["isletme", "isler", "muhasebe"] if _office else ["haber", "eposta", "market"]) + ["muzik", "tv"]
	if _app != "" and not ids.has(_app):
		ids.append(_app)
	for id in ids:
		var b: = Button.new()
		b.custom_minimum_size = Vector2(40, 36)
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = _app_name(id)
		var n: = StyleBoxFlat.new()
		n.bg_color = Color(1, 1, 1, 0.1) if id == _app else Color(0, 0, 0, 0)
		n.set_corner_radius_all(6)
		var h: = StyleBoxFlat.new()
		h.bg_color = Color(1, 1, 1, 0.14)
		h.set_corner_radius_all(6)
		b.add_theme_stylebox_override("normal", n)
		b.add_theme_stylebox_override("hover", h)
		b.add_theme_stylebox_override("pressed", h)
		var ic: = IconArt.make(id, _app_col(id), 24.0, 6.0)
		ic.position = Vector2(8, 6)
		b.add_child(ic)
		if id == _app:
			var ul: = ColorRect.new()
			ul.color = Color(0.95, 0.55, 0.2)
			ul.position = Vector2(12, 32)
			ul.size = Vector2(16, 3)
			b.add_child(ul)
		var iid: String = id
		b.pressed.connect(func():
			Sfx.play("click", -12.0, 1.3)
			_show(iid))
		_pins.add_child(b)

func _build_start_menu() -> void:
	_start = Panel.new()
	var ss: = StyleBoxFlat.new()
	ss.bg_color = Color(0.07, 0.075, 0.09, 0.97)
	ss.set_corner_radius_all(12)
	ss.set_border_width_all(1)
	ss.border_color = Color(1, 1, 1, 0.1)
	ss.shadow_color = Color(0, 0, 0, 0.5)
	ss.shadow_size = 20
	_start.add_theme_stylebox_override("panel", ss)
	_start.size = Vector2(360, 420)
	_start.visible = false
	desk.add_child(_start)

func _toggle_start() -> void:
	Sfx.play("click", -10.0, 1.1)
	if _start.visible:
		_start.visible = false
		return
	for c in _start.get_children():
		_start.remove_child(c)
		c.queue_free()
	var vb: = VBoxContainer.new()
	vb.position = Vector2(16, 14)
	vb.size = Vector2(328, 392)
	vb.add_theme_constant_override("separation", 10)
	_start.add_child(vb)
	# kullanıcı başlığı
	var hb: = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	vb.add_child(hb)
	var av: = Control.new()
	av.custom_minimum_size = Vector2(40, 40)
	av.draw.connect(func():
		av.draw_circle(Vector2(20, 20), 20, Color(0.92, 0.38, 0.12))
		av.draw_string(ThemeDB.fallback_font, Vector2(0, 28), "H", HORIZONTAL_ALIGNMENT_CENTER, 40, 22, Color.WHITE))
	hb.add_child(av)
	var nl: = Label.new()
	nl.text = "Hırt\n%s" % tr("Hırt Holding · yönetici" if _office else "Ev bilgisayarı")
	nl.add_theme_font_size_override("font_size", 14)
	hb.add_child(nl)
	var sep: = HSeparator.new()
	vb.add_child(sep)
	var lab: = Label.new()
	lab.text = "Tüm uygulamalar"
	lab.add_theme_font_size_override("font_size", 12)
	lab.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
	vb.add_child(lab)
	var sc: = ScrollContainer.new()
	sc.custom_minimum_size = Vector2(328, 250)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var gr: = GridContainer.new()
	gr.columns = 4
	gr.add_theme_constant_override("h_separation", 6)
	gr.add_theme_constant_override("v_separation", 6)
	sc.add_child(gr)
	var list: Array = (BIZ_APPS if _office else [BIZ_APPS[0]]) + APPS
	for sa in STORE_APPS:
		if installed(sa[0]):
			list.append(sa)
	for ap in list:
		var id: String = ap[0]
		var b: = Button.new()
		b.custom_minimum_size = Vector2(76, 70)
		b.focus_mode = Control.FOCUS_NONE
		var n: = StyleBoxFlat.new()
		n.bg_color = Color(0, 0, 0, 0)
		var h: = StyleBoxFlat.new()
		h.bg_color = Color(1, 1, 1, 0.1)
		h.set_corner_radius_all(8)
		b.add_theme_stylebox_override("normal", n)
		b.add_theme_stylebox_override("hover", h)
		var ic: = IconArt.make(id, ap[2], 32.0, 9.0)
		ic.position = Vector2(22, 6)
		b.add_child(ic)
		var l: = Label.new()
		l.text = ap[1]
		l.add_theme_font_size_override("font_size", 10)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.clip_text = true
		l.position = Vector2(0, 44)
		l.size = Vector2(76, 18)
		b.add_child(l)
		b.pressed.connect(func():
			Sfx.play("click", -12.0, 1.3)
			_show(id))
		gr.add_child(b)
	var pw: = Button.new()
	pw.text = "⏻  Bilgisayardan kalk"
	pw.focus_mode = Control.FOCUS_NONE
	pw.pressed.connect(func(): stand())
	vb.add_child(pw)
	_start.visible = true
	_layout()

## masaüstü pencereleri (widget): saat, hava, kasa, işletmeler, gelen kutusu
func _build_widgets() -> void:
	for c in widgets.get_children():
		widgets.remove_child(c)
		c.queue_free()
	var vb: = VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 10)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	widgets.add_child(vb)
	var card: = func(h: float) -> PanelContainer:
		var pc: = PanelContainer.new()
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color(0.04, 0.05, 0.07, 0.55)
		sb.set_corner_radius_all(14)
		sb.set_border_width_all(1)
		sb.border_color = Color(1, 1, 1, 0.12)
		sb.content_margin_left = 16
		sb.content_margin_right = 16
		sb.content_margin_top = 12
		sb.content_margin_bottom = 12
		sb.anti_aliasing = true
		pc.add_theme_stylebox_override("panel", sb)
		pc.custom_minimum_size = Vector2(0, h)
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(pc)
		return pc
	var t: float = Game.day_time
	# saat
	var c1: PanelContainer = card.call(0)
	var v1: = VBoxContainer.new()
	v1.add_theme_constant_override("separation", 0)
	c1.add_child(v1)
	_clock_lbl = Label.new()
	_clock_lbl.text = "%02d:%02d" % [int(t), int(fmod(t, 1.0) * 60.0)]
	_clock_lbl.add_theme_font_size_override("font_size", 52)
	_clock_lbl.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
	v1.add_child(_clock_lbl)
	var gun: String = ["Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"][(Game.day - 1) % 7]
	_date_lbl = Label.new()
	_date_lbl.text = tr("%s · Gün %d") % [tr(gun), Game.day]
	_date_lbl.add_theme_font_size_override("font_size", 15)
	_date_lbl.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	v1.add_child(_date_lbl)
	# hava
	var c2: PanelContainer = card.call(0)
	var h2: = HBoxContainer.new()
	h2.add_theme_constant_override("separation", 12)
	c2.add_child(h2)
	var wic: = Control.new()
	wic.custom_minimum_size = Vector2(46, 46)
	var night: = t < 6.5 or t > 19.5
	wic.draw.connect(func():
		if night:
			wic.draw_circle(Vector2(22, 22), 15, Color(0.95, 0.93, 0.8))
			wic.draw_circle(Vector2(29, 17), 13, Color(0.08, 0.1, 0.16))
		else:
			for k in 8:
				var a: = k * TAU / 8.0
				wic.draw_line(Vector2(20, 20) + Vector2(cos(a), sin(a)) * 15, Vector2(20, 20) + Vector2(cos(a), sin(a)) * 20, Color(1, 0.8, 0.3), 2.0, true)
			wic.draw_circle(Vector2(20, 20), 11, Color(1, 0.82, 0.3))
			wic.draw_circle(Vector2(30, 32), 9, Color(1, 1, 1, 0.95))
			wic.draw_circle(Vector2(38, 30), 7, Color(1, 1, 1, 0.95))
			wic.draw_rect(Rect2(26, 32, 18, 8), Color(1, 1, 1, 0.95)))
	h2.add_child(wic)
	var r: = RandomNumberGenerator.new()
	r.seed = Game.day * 31
	var temp: = r.randi_range(9, 24) - (5 if night else 0)
	var wl: = Label.new()
	wl.text = tr("%d°  %s\nMahalle · nem %%%d") % [temp, tr("Açık hava" if night else ["Güneşli", "Parçalı bulutlu", "Hafif rüzgârlı"][Game.day % 3]), r.randi_range(45, 78)]
	wl.add_theme_font_size_override("font_size", 15)
	h2.add_child(wl)
	# kasa ve işletmeler
	var c3: PanelContainer = card.call(0)
	var v3: = VBoxContainer.new()
	c3.add_child(v3)
	var ml: = Label.new()
	ml.text = "KASA"
	ml.add_theme_font_size_override("font_size", 11)
	ml.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
	v3.add_child(ml)
	var mv: = Label.new()
	mv.text = "%s ₺" % _money_str(Game.money)
	mv.add_theme_font_size_override("font_size", 26)
	mv.add_theme_color_override("font_color", Color(0.55, 0.92, 0.6))
	v3.add_child(mv)
	if main and main.get("business") != null and not main.business.all().is_empty():
		var bl: = Label.new()
		var lines: PackedStringArray = []
		for id in main.business.all():
			var b: Dictionary = main.business.all()[id]
			var e: int = main.business.daily_estimate(b)
			lines.append("%s   %s%d ₺" % [b["ad"], "+" if e >= 0 else "", e])
		bl.text = "\n".join(lines)
		bl.add_theme_font_size_override("font_size", 13)
		bl.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
		v3.add_child(bl)
	# hızlı erişim
	var c4: PanelContainer = card.call(0)
	var v4: = VBoxContainer.new()
	v4.add_theme_constant_override("separation", 6)
	c4.add_child(v4)
	var ql: = Label.new()
	ql.text = "HIZLI ERİŞİM"
	ql.add_theme_font_size_override("font_size", 11)
	ql.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
	v4.add_child(ql)
	var qh: = HBoxContainer.new()
	qh.add_theme_constant_override("separation", 8)
	v4.add_child(qh)
	for id in (["isletme", "isler", "ihale"] if _office else ["isler", "eposta", "haber"]):
		var b: = Button.new()
		b.custom_minimum_size = Vector2(70, 58)
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = _app_name(id)
		var ic: = IconArt.make(id, _app_col(id), 30.0, 8.0)
		ic.position = Vector2(20, 6)
		b.add_child(ic)
		var l: = Label.new()
		l.text = _app_name(id)
		l.add_theme_font_size_override("font_size", 9)
		l.clip_text = true
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, 38)
		l.size = Vector2(70, 16)
		b.add_child(l)
		var iid: String = id
		b.pressed.connect(func(): _show(iid))
		qh.add_child(b)

## duvar kağıdı: günün saatine göre gökyüzü, deniz kıyısında mahalle siluetleri, cami kubbeleri ve minareler
func _draw_wallpaper() -> void:
	var sz: = sky.size
	if sz.x < 10:
		return
	var t: float = Game.day_time
	var night: = t < 6.0 or t > 20.0
	var dusk: = (t >= 17.5 and t <= 20.0) or (t >= 6.0 and t < 7.5)
	var top: Color
	var mid: Color
	var hor: Color
	if night:
		top = Color(0.02, 0.03, 0.08); mid = Color(0.05, 0.07, 0.16); hor = Color(0.14, 0.12, 0.22)
	elif dusk:
		top = Color(0.12, 0.14, 0.32); mid = Color(0.62, 0.34, 0.42); hor = Color(1.0, 0.62, 0.34)
	else:
		top = Color(0.18, 0.42, 0.78); mid = Color(0.45, 0.66, 0.9); hor = Color(0.86, 0.9, 0.95)
	var hy: = sz.y * 0.64
	# gökyüzü degradesi
	var steps: = 24
	for k in steps:
		var a: = float(k) / steps
		var b: = float(k + 1) / steps
		var ca: Color = top.lerp(mid, a * 2.0) if a < 0.5 else mid.lerp(hor, (a - 0.5) * 2.0)
		var cb: Color = top.lerp(mid, b * 2.0) if b < 0.5 else mid.lerp(hor, (b - 0.5) * 2.0)
		sky.draw_polygon(PackedVector2Array([Vector2(0, hy * a), Vector2(sz.x, hy * a), Vector2(sz.x, hy * b), Vector2(0, hy * b)]), PackedColorArray([ca, ca, cb, cb]))
	var r: = RandomNumberGenerator.new()
	r.seed = 4321
	# yıldızlar / güneş / ay
	var sun: = Vector2(sz.x * 0.68, hy * (0.82 if dusk else 0.3))
	if night:
		for k in 120:
			var p: = Vector2(r.randf() * sz.x, r.randf() * hy * 0.85)
			sky.draw_circle(p, r.randf_range(0.5, 1.4), Color(1, 1, 1, r.randf_range(0.25, 0.9)))
		var mp: = Vector2(sz.x * 0.74, hy * 0.25)
		for g in 6:
			sky.draw_circle(mp, 22.0 + g * 9.0, Color(0.85, 0.88, 1.0, 0.035))
		sky.draw_circle(mp, 20, Color(0.96, 0.95, 0.88))
		sky.draw_circle(mp + Vector2(8, -5), 18, top.lerp(mid, 0.4))
	else:
		for g in 10:
			sky.draw_circle(sun, 18.0 + g * 14.0, Color(1, 0.9, 0.6, 0.06 if dusk else 0.045))
		sky.draw_circle(sun, 22, Color(1, 0.93, 0.7) if not dusk else Color(1, 0.75, 0.45))
		# bulutlar: üst üste binen yumuşak elipsler
		for k in 6:
			var cx: = r.randf_range(0.0, 1.0) * sz.x
			var cy: = r.randf_range(0.1, 0.45) * hy
			var cw: = r.randf_range(60, 140)
			var cc: = Color(1, 1, 1, 0.18) if not dusk else Color(1, 0.8, 0.7, 0.22)
			for j in 7:
				var ox: = (float(j) / 6.0 - 0.5) * cw
				var oy: = -sin(float(j) / 6.0 * PI) * cw * 0.12
				sky.draw_circle(Vector2(cx + ox, cy + oy), cw * (0.14 + 0.05 * sin(j * 1.7)), cc)
	# uzak tepeler
	for layer in 2:
		var pts: = PackedVector2Array()
		pts.append(Vector2(0, hy))
		var x: = 0.0
		var lc: = hor.lerp(top, 0.55 + layer * 0.15).darkened(0.25 + layer * 0.15)
		while x <= sz.x + 20:
			pts.append(Vector2(x, hy - 18 - layer * 10 - 22 * (0.5 + 0.5 * sin(x * 0.006 + layer * 2.0)) - 10 * sin(x * 0.021 + layer)))
			x += 20
		pts.append(Vector2(sz.x, hy))
		sky.draw_colored_polygon(pts, lc)
	# siluet: binalar, kubbeler, minareler
	var sil: = Color(0.04, 0.05, 0.08) if night else (Color(0.16, 0.12, 0.2) if dusk else Color(0.24, 0.3, 0.42))
	var winc: = Color(1.0, 0.82, 0.45, 0.85)
	var x2: = 0.0
	var mosque_x: = sz.x * 0.36
	while x2 < sz.x:
		var bw: = r.randf_range(26, 64)
		var bh: = r.randf_range(0.06, 0.2) * sz.y
		if absf(x2 - mosque_x) < 120:
			bh *= 0.5
		var by: = hy - bh
		sky.draw_rect(Rect2(x2, by, bw - 2, bh), sil)
		if r.randf() < 0.4:
			sky.draw_colored_polygon(PackedVector2Array([Vector2(x2 - 2, by), Vector2(x2 + bw * 0.5 - 1, by - 10), Vector2(x2 + bw, by)]), sil)
		if night or dusk:
			var wy: = by + 6.0
			while wy < hy - 6:
				var wx: = x2 + 4.0
				while wx < x2 + bw - 8:
					if r.randf() < (0.4 if night else 0.18):
						sky.draw_rect(Rect2(wx, wy, 3, 4), winc)
					wx += 7
				wy += 8
		x2 += bw
	# cami: ana kubbe, yarım kubbeler, dört minare
	var mb: = hy - sz.y * 0.07
	sky.draw_rect(Rect2(mosque_x - 70, mb, 140, hy - mb), sil)
	sky.draw_circle(Vector2(mosque_x, mb), 46, sil)
	sky.draw_rect(Rect2(mosque_x - 1.5, mb - 62, 3, 18), sil)
	for sd in [-1.0, 1.0]:
		sky.draw_circle(Vector2(mosque_x + sd * 52, mb + 6), 24, sil)
		for mi in [72.0, 96.0]:
			var mx: float = mosque_x + sd * mi
			sky.draw_rect(Rect2(mx - 3, mb - 70, 6, hy - mb + 70), sil)
			sky.draw_rect(Rect2(mx - 5, mb - 40, 10, 3), sil)
			sky.draw_colored_polygon(PackedVector2Array([Vector2(mx - 3.5, mb - 70), Vector2(mx, mb - 92), Vector2(mx + 3.5, mb - 70)]), sil)
	# kule
	var tx: = sz.x * 0.82
	sky.draw_rect(Rect2(tx - 12, hy - sz.y * 0.2, 24, sz.y * 0.2), sil)
	sky.draw_colored_polygon(PackedVector2Array([Vector2(tx - 15, hy - sz.y * 0.2), Vector2(tx, hy - sz.y * 0.27), Vector2(tx + 15, hy - sz.y * 0.2)]), sil)
	if night or dusk:
		for k in 3:
			sky.draw_rect(Rect2(tx - 8 + k * 6, hy - sz.y * 0.17, 3, 5), winc)
	# deniz ve yansımalar
	var sea_top: = hor.lerp(top, 0.5).darkened(0.35)
	var sea_bot: = top.darkened(0.55)
	sky.draw_polygon(PackedVector2Array([Vector2(0, hy), Vector2(sz.x, hy), Vector2(sz.x, sz.y), Vector2(0, sz.y)]), PackedColorArray([sea_top, sea_top, sea_bot, sea_bot]))
	var refl: = Color(1, 0.85, 0.55, 0.35) if not night else Color(0.9, 0.9, 1.0, 0.22)
	var rx: float = sun.x if not night else sz.x * 0.74
	for k in 28:
		var yy: = hy + 4 + k * (sz.y - hy) / 28.0
		var wdt: = r.randf_range(8, 46) * (1.0 - float(k) / 40.0)
		sky.draw_rect(Rect2(rx - wdt * 0.5 + r.randf_range(-14, 14), yy, wdt, 1.5), refl)
	if night or dusk:
		for k in 60:
			var px: = r.randf() * sz.x
			sky.draw_rect(Rect2(px, hy + 3 + r.randf() * 30, r.randf_range(2, 6), 1), Color(winc.r, winc.g, winc.b, 0.3))
	# vapur
	var fx: = sz.x * 0.2
	var fy: = hy + (sz.y - hy) * 0.35
	sky.draw_colored_polygon(PackedVector2Array([Vector2(fx - 34, fy), Vector2(fx + 34, fy), Vector2(fx + 28, fy + 8), Vector2(fx - 28, fy + 8)]), sil)
	sky.draw_rect(Rect2(fx - 20, fy - 8, 40, 8), Color(0.9, 0.9, 0.88) if not night else sil.lightened(0.1))
	sky.draw_rect(Rect2(fx + 4, fy - 15, 5, 7), Color(0.12, 0.12, 0.14))
	if night or dusk:
		for k in 6:
			sky.draw_rect(Rect2(fx - 17 + k * 6, fy - 6, 3, 3), winc)
	# kenar karartma (vinyet)
	for k in 10:
		var a: = 0.035
		var m: = k * 6.0
		sky.draw_rect(Rect2(m, m, sz.x - m * 2, sz.y - m * 2), Color(0, 0, 0, a), false, 6.0)

func _tv_app() -> void :
	title_lbl.text = "Mahalle TV — Canlı"
	_tv = Control.new()
	_tv.custom_minimum_size = Vector2(0, 300)
	_tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tv.draw.connect(_draw_tv)
	body.add_child(_tv)
	var st: int = int(Game.flags.get("m_stage", 0))
	_text("Yayın akışı: 18:00 Mahalle Haberleri · 19:30 Amatör Lig Özeti · 21:00 Gece Yarısı Sohbetleri", 13, Color(1, 1, 1, 0.6))
	_text("Bugünün manşeti: " + ("Bulvar'ın güneyinde gerginlik" if st >= 16 else ("Çarşı'da yeni dönem" if st >= 5 else "Çakallar yine sokakta")), 14)

func _draw_tv() -> void :
	var sz: = _tv.size
	var t: = _tv_t
	_tv.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.08, 0.1, 0.18))

	_tv.draw_rect(Rect2(sz.x * 0.05, sz.y * 0.08, sz.x * 0.9, sz.y * 0.55), Color(0.12, 0.2, 0.38))
	for k in 12:
		var bx: = sz.x * 0.06 + k * sz.x * 0.075
		var bh: = 30.0 + fmod(k * 37.0, 70.0)
		_tv.draw_rect(Rect2(bx, sz.y * 0.63 - bh, sz.x * 0.06, bh), Color(0.08, 0.12, 0.25))
	var cx: = sz.x * 0.5
	var breath: = sin(t * 2.0) * 2.0
	_tv.draw_circle(Vector2(cx, sz.y * 0.36 + breath), 26, Color(0.85, 0.66, 0.5))
	_tv.draw_rect(Rect2(cx - 22, sz.y * 0.36 + 10 + breath, 44, 10 + absf(sin(t * 9.0)) * 5), Color(0.6, 0.2, 0.2))
	_tv.draw_rect(Rect2(cx - 50, sz.y * 0.46 + breath, 100, 80), Color(0.15, 0.18, 0.3))
	_tv.draw_rect(Rect2(sz.x * 0.2, sz.y * 0.62, sz.x * 0.6, 30), Color(0.55, 0.12, 0.12))

	_tv.draw_rect(Rect2(10, 10, 92, 26), Color(0.85, 0.15, 0.15))
	_tv.draw_string(ThemeDB.fallback_font, Vector2(16, 29), "MHL TV ● CANLI", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1))
	_tv.draw_rect(Rect2(0, sz.y - 32, sz.x, 32), Color(0.9, 0.75, 0.1))
	var news: = "SON DAKİKA: Sanayi Sitesi açıldı · Çay ocağında fiyatlar sabit · Amatör ligde derbi heyecanı · Kayıp kedi Pamuk bulundu · "
	var off: = fmod(t * 80.0, 900.0)
	_tv.draw_string(ThemeDB.fallback_font, Vector2(sz.x - off, sz.y - 10), news + news, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.08, 0.08, 0.1))

func _weather() -> void :
	title_lbl.text = "Hava Durumu — Mahalle"
	var r: = RandomNumberGenerator.new()
	var days: = ["Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"]
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	for i in 5:
		r.seed = (Game.day + i) * 7919
		var hi: = r.randi_range(12, 26)
		var desc: String = ["Güneşli", "Parçalı bulutlu", "Bulutlu", "Hafif yağmur", "Rüzgârlı"][r.randi() % 5]
		var pc: = PanelContainer.new()
		var st: = StyleBoxFlat.new()
		st.bg_color = Color(0.2, 0.45, 0.8, 0.25 if i > 0 else 0.5)
		st.set_corner_radius_all(10)
		st.content_margin_left = 10
		st.content_margin_right = 10
		st.content_margin_top = 8
		st.content_margin_bottom = 8
		pc.add_theme_stylebox_override("panel", st)
		var vb: = VBoxContainer.new()
		pc.add_child(vb)
		var dl: = Label.new()
		dl.text = days[(Game.day - 1 + i) % 7]
		vb.add_child(dl)
		var ic: = IconArt.make("hava", Color(0, 0, 0, 0), 54.0, 0.0)
		vb.add_child(ic)
		var tl: = Label.new()
		tl.text = "%d° / %d°\n%s" % [hi, hi - r.randi_range(5, 10), desc]
		vb.add_child(tl)
		row.add_child(pc)
	_box("Bugün nem %%%d, rüzgâr %d km/sa. Akşam serin, montunu al." % [40 + (Game.day * 13) % 40, 5 + (Game.day * 7) % 20], 15)

func _notes() -> void :
	title_lbl.text = "Not Defteri — notlar.txt"
	var te: = TextEdit.new()
	te.custom_minimum_size = Vector2(0, 340)
	te.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	te.text = str(Game.flags.get("pc_notlar", "Kira günü: annemi ara.\nRüstem'e borç: yok.\nÇakallar parkta toplanıyor, dikkat.\n"))
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	te.text_changed.connect( func(): Game.flags["pc_notlar"] = te.text)
	body.add_child(te)
	_text("Yazdıkların oyunla birlikte kaydedilir.", 12, Color(1, 1, 1, 0.5))


func _mines_app() -> void :
	title_lbl.text = "Mayın Tarlası"
	if _mines.is_empty() or _mines.get("over", false) and _mines.get("restart", false):
		_mines_new()
	var grid: = GridContainer.new()
	grid.columns = 9
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)
	body.add_child(grid)
	var m: Dictionary = _mines
	for i in 81:
		var idx: = i
		var b: = Button.new()
		b.custom_minimum_size = Vector2(34, 34)
		b.focus_mode = Control.FOCUS_ALL
		var opened: bool = (m["open"] as Array)[i]
		var sbn: = StyleBoxFlat.new()
		sbn.set_corner_radius_all(4)
		sbn.bg_color = Color(0.22, 0.26, 0.34) if opened else Color(0.42, 0.5, 0.66)
		if opened and (m["mine"] as Array)[i]:
			sbn.bg_color = Color(0.75, 0.2, 0.18)
		var sbh: = sbn.duplicate()
		sbh.bg_color = sbn.bg_color.lightened(0.18)
		b.add_theme_stylebox_override("normal", sbn)
		b.add_theme_stylebox_override("hover", sbh)
		b.add_theme_stylebox_override("focus", sbh)
		b.add_theme_stylebox_override("pressed", sbn)
		b.add_theme_stylebox_override("disabled", sbn)
		b.add_theme_font_size_override("font_size", 17)
		var ncol: = [Color.WHITE, Color(0.5, 0.75, 1), Color(0.5, 1, 0.5), Color(1, 0.5, 0.45), Color(0.8, 0.55, 1), Color(1, 0.75, 0.3), Color(0.4, 1, 1), Color.WHITE, Color.WHITE]
		b.add_theme_color_override("font_disabled_color", ncol[(m["count"] as Array)[i]])
		if opened:
			var n: int = (m["count"] as Array)[i]
			b.text = "✹" if (m["mine"] as Array)[i] else ("" if n == 0 else str(n))
			b.disabled = true
		elif (m["flag"] as Array)[i]:
			b.text = "⚑"
		b.pressed.connect( func(): _mine_click(idx, false))
		b.gui_input.connect( func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
				_mine_click(idx, true))
		grid.add_child(b)
	var status: = "Sol tık: aç · Sağ tık: bayrak"
	if m["over"]:
		status = "BOOM! Mayına bastın." if not m["won"] else "Tebrikler, tarlayı temizledin! (Rekor: %d sn)" % int(Game.flags.get("mayin_rekor", 0))
	_text(status, 14)
	_btn(body, "Yeni oyun", func():
		_mines_new()
		_show("mayin"))

func _mines_new() -> void :
	var mine: Array = []
	mine.resize(81)
	mine.fill(false)
	var k: = 0
	while k < 10:
		var p: = randi() % 81
		if not mine[p]:
			mine[p] = true
			k += 1
	var cnt: Array = []
	cnt.resize(81)
	for i in 81:
		var n: = 0
		for dy in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var x: int = i % 9 + dx
				var y: int = i / 9 + dy
				if (dx != 0 or dy != 0) and x >= 0 and y >= 0 and x < 9 and y < 9 and mine[y * 9 + x]:
					n += 1
		cnt[i] = n
	var op: Array = []
	op.resize(81)
	op.fill(false)
	var fl: Array = []
	fl.resize(81)
	fl.fill(false)
	_mines = {"mine": mine, "count": cnt, "open": op, "flag": fl, "over": false, "won": false, "t0": Time.get_ticks_msec()}

func _mine_click(i: int, flag: bool) -> void :
	var m: = _mines
	if m["over"]:
		return
	if flag:
		m["flag"][i] = not m["flag"][i]
	elif not m["flag"][i]:
		if m["mine"][i]:
			m["over"] = true
			for j in 81:
				if m["mine"][j]:
					m["open"][j] = true
			Sfx.play("punch", -6.0, 0.5)
		else:
			_flood(i)
			var closed: = 0
			for j in 81:
				if not m["open"][j]:
					closed += 1
			if closed == 10:
				m["over"] = true
				m["won"] = true
				var secs: = int((Time.get_ticks_msec() - int(m["t0"])) / 1000)
				var best: = int(Game.flags.get("mayin_rekor", 0))
				if best == 0 or secs < best:
					Game.flags["mayin_rekor"] = secs
				Sfx.play("cash", -8.0)
	_show("mayin")

func _flood(i: int) -> void :
	var stack: = [i]
	while not stack.is_empty():
		var c: int = stack.pop_back()
		if _mines["open"][c] or _mines["flag"][c]:
			continue
		_mines["open"][c] = true
		if _mines["count"][c] == 0:
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var x: int = c % 9 + dx
					var y: int = c / 9 + dy
					if x >= 0 and y >= 0 and x < 9 and y < 9:
						stack.append(y * 9 + x)

func _back() -> void :
	pass


func _news() -> void :
	title_lbl.text = "Mahalle Postası — mahallepostasi.com.tr"
	_back()
	var st: int = int(Game.flags.get("m_stage", 0))
	var ours: = 0
	for z in Game.zones:
		if Game.zones[z] == "biz":
			ours += 1
	var heads: Array = []
	if st >= 25:
		heads.append(["SEMTİN YENİ HÂKİMİ", "Bulvar Kartalları dağıldı. Esnaf bu sabah kepenkleri korkusuzca açtı. 'Kimin sayesinde?' sorusuna herkes aynı cevabı veriyor ama kimse ismini yazdırmıyor."])
	elif st >= 16:
		heads.append(["BULVAR'IN GÜNEYİ KARIŞIK", "Pazaryeri'nde tezgâhlar devrildi, Çarşıbaşı'nda kepenkler erken iniyor. Kartallar ile kuzeyin yeni çetesi arasında gerginlik büyüyor."])
	elif st >= 15:
		heads.append(["ÇAKAL NECMİ GÖZALTINDA", "Yokuşbaşı'nın yıllardır konuşulan ismi hastaneden çıkar çıkmaz tutuklanacak. Mahallede yeni bir dönem başladı."])
	elif st >= 5:
		heads.append(["ÇARŞI'DA SAVAŞ", "Çakallar Çarşı'dan çekildi. Fırıncı Bayram: 'Sabah camımı kimse kırmadı, uzun zamandır ilk kez.'"])
	else:
		heads.append(["ÇAKALLAR YİNE SOKAKTA", "Yokuşbaşı çetesi dün akşam Çarşı'da bir bakkalın camını indirdi. Esnaf tedirgin, polis 'inceleme sürüyor' dedi."])
	heads.append(["BÖLGE HARİTASI", "Muhabirimizin derlediği bilgiye göre semtin %d bölgesinden %d tanesi 'yeni gençlerin' kontrolünde. Çakallar ve Kartallar geri adım atıyor." % [Game.zones.size(), ours]])
	if Game.wanted > 0:
		heads.append(["POLİS ARIYOR", "Emniyet, mahallede olaylara karışan bir genci arıyor. Tanıklar %s giydiğini söylüyor." % Game.OUTFITS.get(Game.outfit, {}).get("ad", "mont")])
	heads.append(["SPOR: AMATÖR LİGDE DERBİ", "Mahalle Gençlikspor, Bulvarspor'u 2-1 yendi. Galibiyet golü sol bekten geldi; tribünde 12 kişi vardı."])
	heads.append(["HAVA", "Hafta boyunca parçalı bulutlu. Akşamları serin, montunuzu alın."])
	heads.append(["İLAN", "Kayıp kedi: Pamuk. Sarı-beyaz, tasmasız. Bulana Ayşe Teyze'den kek."])
	for h in heads:
		_box("%s\n%s" % [h[0], h[1]], 15)


func _forum() -> void :
	title_lbl.text = "Mahalle Forumu — Konu: Son günlerde olanlar"
	_back()
	var rep: int = Game.rep_mahalle
	var posts: Array = [
		["ayse_teyze_58", "Çocuklar artık parkta rahat oynuyor. Allah razı olsun kimse ondan." if rep >= 0 else "Bu yeni gençler de Çakallardan farksız. Dün akşam bağırış çağırış uyuyamadım."], 
		["firinci_bayram", "Fırının önünde artık kavga yok. Ekmeğimi de bedava alan yok, onu da söyleyeyim."], 
		["muhtar_resmi", "Sayın komşular, sokak lambaları yenilenecektir. Gece dışarıda gereksiz dolaşmayın."], 
		["kemal_oto", "Fren balatası, yağ değişimi, kaporta. Mahalleliye indirim. Hırt Çay Ocağı, Kemal Usta."], 
	]
	if Game.rep_sokak >= 40:
		posts.append(["anonim_genc", "Hırt abi var ya, Çakal Murat'ı tek yumrukta yatırmış diyorlar. Ben görmedim ama inanıyorum."])
	if int(Game.flags.get("m_stage", 0)) >= 16:
		posts.append(["pazarci_hatice", "Kartallar tezgâhımı devirdi. Kim bunlara dur diyecek? Dua ediyorum."])
	posts.append(["efe_2015", "abim en iyisi. ama annem kızıyor geç geliyor diye."])
	for p in posts:
		_box("@%s\n%s" % [p[0], p[1]], 15, Color(0.3, 0.6, 1.0, 0.08))


func _mail() -> void :
	title_lbl.text = "E-Posta — hirt@mahallemail.com"
	_back()
	var st: int = int(Game.flags.get("m_stage", 0))
	var mails: Array = [["Mahalle Gençlik Merkezi", "Boks kursu kayıtları başladı. Ücretsiz. Pazartesi ve perşembe 18:00."], 
		["Banka", "Değerli müşterimiz, hesabınızda %d ₺ bulunmaktadır. Kredi kartı başvurunuz değerlendirmeye alınamamıştır." % Game.money]]
	if st >= 1:
		mails.push_front(["Kara Cemil", "Telefonda konuşmayı sevmem, buraya yazıyorum. %s" % (main.hud.objective_lbl.text if main.hud.objective_lbl.text != "" else "Şimdilik sakin.")])
	if st >= 10:
		mails.append(["Bilinmeyen", "Defteri aldığını biliyoruz. Arkana bak. — Y."])
	mails.append(["Okul Müdürlüğü", "Devamsızlığınız sınıra ulaşmıştır. Velinizin okula gelmesi rica olunur."])
	for m in mails:
		_box("Kimden: %s\n%s" % [m[0], m[1]], 15)


func _market() -> void :
	title_lbl.text = "Online Market — kapına gelir (%20 servis)"
	_back()
	_text("Sipariş envanterine hemen eklenir (kurye kapıya bıraktı). Çantanda yer olmalı.", 14, Color(1, 1, 1, 0.6))
	for id in ITEMS_SHOP:
		if not Game.ITEMS.has(id):
			continue
		var it: Dictionary = Game.ITEMS[id]
		var price: int = int(ceil(float(it.get("fiyat", 20)) * 1.2))
		_btn(body, "%s — %d ₺   (%s)" % [it["ad"], price, it.get("aciklama", "")], func():
			if not Game.can_add(id):
				main.hud.show_notify("Çantanda yer yok.")
				return
			if Game.spend(price, "Online market: " + it["ad"]):
				Game.add_item(id, 1)
				Sfx.play("cash", -8.0)
				_show("market"))


func _music() -> void :
	title_lbl.text = "Mahalle FM"
	_back()
	var on: bool = Game.flags.get("tel_muzik", false)
	_box("Şu an: %s" % ("Arabesk Gece — Hırt Remix" if on else "kapalı"), 18)
	_btn(body, "Durdur" if on else "Çal", func():
		Game.flags["tel_muzik"] = not on
		Sfx.set_music( not on, -8.0)
		_show("muzik"))


const SG: = Vector2i(26, 15)
func _snake_app() -> void :
	title_lbl.text = "Yılan — yön tuşları / WASD"
	_back()
	_grid = Control.new()
	_grid.custom_minimum_size = Vector2(SG.x * 22, SG.y * 22)
	_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_grid.draw.connect(_draw_snake)
	body.add_child(_grid)
	var mid: = Vector2i(SG.x / 2, SG.y / 2)
	_snake = {"body": [mid, mid - Vector2i(1, 0), mid - Vector2i(2, 0)], "dir": Vector2i(1, 0), "next": Vector2i(1, 0), "food": Vector2i(3, 3), "len": 3, "dead": false, "score": 0, "go": false}
	_place_food()
	_text("Rekor: %d" % int(Game.flags.get("yilan_rekor", 0)), 14, Color(1, 1, 1, 0.6))

func _place_food() -> void :
	for i in 100:
		var f: = Vector2i(randi() % SG.x, randi() % SG.y)
		if not (_snake["body"] as Array).has(f):
			_snake["food"] = f
			return

func _snake_step() -> void :
	if _snake["dead"] or not _snake["go"]:
		return
	_snake["dir"] = _snake["next"]
	var b: Array = _snake["body"]
	var h: Vector2i = b[0] + _snake["dir"]
	if h.x < 0 or h.y < 0 or h.x >= SG.x or h.y >= SG.y or b.has(h):
		_snake["dead"] = true
		var sc: int = _snake["score"]
		if sc > int(Game.flags.get("yilan_rekor", 0)):
			Game.flags["yilan_rekor"] = sc
		Sfx.play("punch", -10.0, 0.6)
		_grid.queue_redraw()
		return
	b.push_front(h)
	if h == _snake["food"]:
		_snake["score"] = int(_snake["score"]) + 10
		_snake["len"] = int(_snake["len"]) + 1
		Sfx.play("click", -10.0, 1.8)
		_place_food()
	else:
		b.pop_back()
	_grid.queue_redraw()

func _draw_snake() -> void :
	if _snake.is_empty():
		return
	var c: = 22.0
	_grid.draw_rect(Rect2(Vector2.ZERO, Vector2(SG) * c), Color(0.02, 0.05, 0.03))
	var f: Vector2i = _snake["food"]
	_grid.draw_rect(Rect2(Vector2(f) * c + Vector2(4, 4), Vector2(c - 8, c - 8)), Color(0.95, 0.25, 0.2))
	var i: = 0
	for p in _snake["body"]:
		_grid.draw_rect(Rect2(Vector2(p) * c + Vector2(1, 1), Vector2(c - 2, c - 2)), Color(0.35, 0.95, 0.4) if i == 0 else Color(0.2, 0.7, 0.3))
		i += 1
	_grid.draw_string(ThemeDB.fallback_font, Vector2(8, 20), "Skor: %d%s" % [_snake["score"], "   —   OYUN BİTTİ  (Boşluk: tekrar, Esc: çık)" if _snake["dead"] else ("" if _snake["go"] else "   —   başlamak için bir yön tuşuna bas")], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.85))


func _store() -> void :
	title_lbl.text = "Hırt Store — uygulama mağazası"
	_text("Uygulamayı yükle, masaüstünde simgesi çıksın. Ücretli uygulamalar bakiyenden düşer.", 14, Color(1, 1, 1, 0.6))
	for sa in STORE_APPS:
		var id: String = sa[0]
		var row: = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var ic: = IconArt.make(id, sa[2], 48.0, 11.0)
		row.add_child(ic)
		var info: = Label.new()
		info.text = "%s   %s\n%s" % [sa[1], ("ÜCRETSİZ" if int(sa[3]) == 0 else "%d ₺" % int(sa[3])), sa[4]]
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_font_size_override("font_size", 14)
		row.add_child(info)
		var b: = Button.new()
		b.custom_minimum_size = Vector2(110, 38)
		b.add_theme_font_size_override("font_size", 15)
		if installed(id):
			b.text = "Aç"
			b.pressed.connect( func(): _show(id))
		else:
			b.text = "Yükle" if int(sa[3]) == 0 else "Satın al"
			b.pressed.connect( func():
				if install(id):
					_show("store"))
		row.add_child(b)
		body.add_child(row)


func install(id: String) -> bool:
	if installed(id):
		return true
	var price: = 0
	for sa in STORE_APPS:
		if sa[0] == id:
			price = int(sa[3])
	if price > 0 and not Game.spend(price, "Hırt Store: " + _app_name(id)):
		main.hud.show_notify("Bakiyen yetmiyor.")
		return false
	var l: Array = (Game.flags.get("pc_apps", []) as Array).duplicate()
	l.append(id)
	Game.flags["pc_apps"] = l
	Sfx.play("cash", -8.0)
	_rebuild_icons()
	_layout()
	return true

static func vpn_on() -> bool:
	return installed("vpn") and Game.flags.get("vpn_on", false)


func _vpn_app() -> void :
	title_lbl.text = "Hırt VPN"
	var on: = vpn_on()
	_box("Durum: %s\nSunucu: %s" % ["BAĞLI 🔒" if on else "bağlı değil", "Reykjavik #4 (gizli)" if on else "—"], 20, Color(0.2, 0.6, 0.3, 0.25) if on else Color(0.6, 0.2, 0.2, 0.2))
	_text("Bağlıyken: polis izini %%30 daha çabuk kaybeder, Darkweb ve Cmd'deki riskli işler iz bırakmaz.", 14, Color(1, 1, 1, 0.65))
	_btn(body, "Bağlantıyı kes" if on else "Bağlan", func():
		Game.flags["vpn_on"] = not on
		Sfx.play("click", -8.0, 0.9)
		_show("vpn"))


func _darkweb() -> void :
	title_lbl.text = "Darkweb — h1rtp4z4r.onion"
	if not vpn_on():
		_box("⚠ BAĞLANTIN İZLENİYOR\nVPN olmadan bu siteye girersen siber birimin radarına düşersin. Önce Hırt VPN'e bağlan.", 17, Color(0.7, 0.1, 0.1, 0.3))
		if not installed("vpn"):
			_btn(body, "Hırt Store'da VPN'e bak", func(): _show("store"))
		else:
			_btn(body, "VPN'i aç", func(): _show("vpn"))
		return
	_text("Kargo gizli paketle eve gelir. Sorulmaz, söylenmez.", 14, Color(0.6, 1.0, 0.6, 0.7))
	for di in DARK_ITEMS:
		var id: String = di[0]
		if not Game.ITEMS.has(id):
			continue
		var it: Dictionary = Game.ITEMS[id]
		var price: = int(ceil(float(it.get("fiyat", 100)) * float(di[1])))
		var owned: bool = it.get("tur", "") == "ates" and Game.has_item(id)
		var b: = _btn(body, "%s — %d ₺%s" % [it["ad"], price, "   (sende var)" if owned else ""], func():
			if dark_buy(id, price):
				_show("darkweb"))
		b.disabled = owned
	var w: int = Game.wanted
	var kb: = _btn(body, "Sahte kimlik + kayıt silme — 900 ₺  (aranman sıfırlanır)" + ("" if w > 0 else "   (aranmıyorsun)"), func():
		if Game.wanted > 0 and Game.spend(900, "Darkweb: kayıt silme"):
			Game.set_wanted(0)
			main.hud.show_notify("Kayıtların silindi. Polis aramayı bıraktı.")
			_show("darkweb"))
	kb.disabled = w <= 0
	_btn(body, "Çakalların yerleri (1 gün haritada) — 45 ₺", func():
		if Game.spend(45, "Darkweb: konum bilgisi"):
			Game.flags["reveal_day"] = Game.day + 1
			main.hud.show_notify("Çakalların yerleri haritana düştü.")
			_show("darkweb"))

func dark_buy(id: String, price: int) -> bool:
	var it: Dictionary = Game.ITEMS[id]
	if it.get("tur", "") != "mermi" and not Game.can_add(id):
		main.hud.show_notify("Çantanda yer yok.")
		return false
	if not Game.spend(price, "Darkweb: " + str(it["ad"])):
		main.hud.show_notify("Bakiyen yetmiyor.")
		return false
	Game.add_item(id, 1)
	Sfx.play("cash", -8.0)
	main.hud.show_notify("Paket geldi: %s" % it["ad"])
	return true


func _cmd_app() -> void :
	title_lbl.text = "Cmd — C:\\Users\\Hirt>"
	var pc: = PanelContainer.new()
	var st: = StyleBoxFlat.new()
	st.bg_color = Color(0, 0, 0)
	st.content_margin_left = 10
	st.content_margin_top = 8
	st.content_margin_right = 10
	st.content_margin_bottom = 8
	pc.add_theme_stylebox_override("panel", st)
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(pc)
	_cmd_log = RichTextLabel.new()
	_cmd_log.fit_content = true
	_cmd_log.scroll_active = false
	_cmd_log.add_theme_font_size_override("normal_font_size", 14)
	_cmd_log.add_theme_color_override("default_color", Color(0.75, 1.0, 0.75))
	_cmd_log.custom_minimum_size = Vector2(0, 260)
	pc.add_child(_cmd_log)
	var hist: String = str(Game.get_meta("cmd_hist", "HIRT OS [Sürüm 10.0.1923]\n(c) Hırt Yazılım. Tüm hakları mahalleye aittir.\n'yardim' yazarak komutları gör.\n"))
	_cmd_log.text = hist
	_cmd_in = LineEdit.new()
	_cmd_in.placeholder_text = "komut yaz, Enter'a bas"
	_cmd_in.add_theme_font_size_override("font_size", 15)
	_cmd_in.text_submitted.connect( func(t: String):
		_cmd_in.text = ""
		cmd_run(t)
		_cmd_in.grab_focus.call_deferred())
	body.add_child(_cmd_in)
	_cmd_in.grab_focus.call_deferred()

func _cmd_out(t: String) -> void :
	var h: String = str(Game.get_meta("cmd_hist", "")) + t + "\n"
	var lines: = h.split("\n")
	if lines.size() > 40:
		h = "\n".join(lines.slice(lines.size() - 40))
	Game.set_meta("cmd_hist", h)
	if _cmd_log != null and is_instance_valid(_cmd_log):
		_cmd_log.text = h


func cmd_run(raw: String) -> String:
	var t: = raw.strip_edges().to_lower()
	var args: = t.split(" ", false)
	var c: String = args[0] if args.size() > 0 else ""
	var out: = ""
	match c:
		"":
			out = ""
		"yardim", "help", "?":
			out = "Komutlar: yardim, kim, tarih, dir, ipconfig, ping <adres>, tracert necmi, bakiye, hack atm, vpn, cls, cikis"
		"kim", "whoami":
			out = "hirt-pc\\%s" % Game.rep_title().to_lower().replace(" ", "_")
		"tarih", "date", "time":
			out = "Gün %d, saat %02d:%02d" % [Game.day, int(Game.day_time), int(fmod(Game.day_time, 1.0) * 60.0)]
		"dir", "ls":
			out = " Klasör: C:\\Users\\Hirt\n  dedemin_fotolari\\\n  defter_kopyasi.txt\n  necmi_dosyasi.zip   (şifreli)\n  mahalle_fm.mp3"
		"ipconfig":
			out = "IPv4 Adresi: %s\nAğ geçidi: 192.168.1.1 (Mahalle Wi-Fi)" % ("185.12.44.%d (VPN)" % (Game.day % 200 + 10) if vpn_on() else "88.240.17.66 (ev)")
		"ping":
			var host: String = args[1] if args.size() > 1 else "mahallepostasi.com.tr"
			out = "%s pingleniyor... yanıt: süre=%dms TTL=54" % [host, 18 + (host.length() * 7) % 60]
		"tracert":
			if args.size() > 1 and args[1] == "necmi":
				var st: int = int(Game.flags.get("m_stage", 0))
				out = "Necmi'nin telefonu izleniyor...\n 1  Mahalle Wi-Fi\n 2  Bulvar baz istasyonu\n 3  %s" % ("Yokuşbaşı — Necmi'nin karargâhı" if st < 15 else "Hastane güvenlik ağı (tutuklu)")
			else:
				out = "Kullanım: tracert necmi"
		"bakiye":
			out = "Hesap bakiyesi: %d ₺" % Game.money
		"vpn":
			out = "VPN: %s" % ("BAĞLI" if vpn_on() else ("bağlı değil" if installed("vpn") else "yüklü değil (Hırt Store)"))
		"hack":
			out = _hack(args[1] if args.size() > 1 else "")
		"cls", "clear":
			Game.set_meta("cmd_hist", "")
			if _cmd_log != null and is_instance_valid(_cmd_log):
				_cmd_log.text = ""
			return ""
		"cikis", "exit":
			_show("")
			return ""
		_:
			out = "'%s' iç ya da dış komut, çalıştırılabilir program veya toplu iş dosyası olarak tanınmıyor." % c
	_cmd_out("C:\\Users\\Hirt> " + raw + ("\n" + out if out != "" else ""))
	return out


func _hack(target: String) -> String:
	if target != "atm":
		return "Kullanım: hack atm"
	if int(Game.flags.get("hack_day", -1)) == Game.day:
		return "ATM ağı bugün alarmda. Yarın tekrar dene."
	Game.flags["hack_day"] = Game.day
	var amt: = randi_range(120, 260)
	Game.add_money(amt, "ATM açığı")
	var res: = "Bağlanılıyor... şifre kırılıyor... ████████ %%100\n%d ₺ hesabına aktarıldı." % amt
	if not vpn_on() and randf() < 0.5:
		Game.add_wanted(1, "Siber birim ATM saldırısını sana bağladı!")
		res += "\n⚠ İZ BIRAKTIN! Siber birim IP adresini tespit etti."
	return res


func _emlak_app() -> void :
	title_lbl.text = "NİHAT EMLAK | Satılık evler"
	var re = main.realestate
	_box("Bakiyen: %d ₺  ·  Evlerin: %d  ·  Kira: %d ₺ / gün" % [Game.money, re.owned().size(), re.daily_income()], 16, Color(0.12, 0.35, 0.55, 0.35))
	_text("Evin dışını, salonunu ve odalarını gör; karar verdiğinde tapunu al.", 14)
	for i in HouseBuilder.SPECS.size():
		var sp: Dictionary = HouseBuilder.SPECS[i]
		var own: bool = re.is_owned(i)
		_box("%s\n%s · %d yatak odası + salon · Yaklaşık %d m²\n%d ₺  ·  %d ₺ / gün kira%s" % [sp["ad"], sp["bolge"], sp["oda"], int(float(sp["w"]) * float(sp["d"])), sp["fiyat"], sp["kira"], " · TAPUSU SENDE" if own else ""], 16, Color(0.2, 0.6, 0.3, 0.18) if own else Color(1, 1, 1, 0.06))
		_btn(body, "Görüntüler ve ev detayları →", func(): _estate_detail(i))

func _estate_detail(i: int) -> void :
	_clear()
	var sp: Dictionary = HouseBuilder.SPECS[i]
	title_lbl.text = str(sp["ad"])
	_btn(body, "← Bütün ilanlar", func(): _show("emlakci"))
	_box("%d ₺  ·  %s  ·  %d m²  ·  %d yatak odası + salon" % [sp["fiyat"], sp["bolge"], int(float(sp["w"]) * float(sp["d"])), sp["oda"]], 17, Color(0.12, 0.35, 0.55, 0.35))
	var gallery: = HFlowContainer.new()
	body.add_child(gallery)
	_btn(gallery, "Dış cephe", func(): _estate_view(i, "outside"))
	_btn(gallery, "Salon / mutfak", func(): _estate_view(i, "living"))
	for room in int(sp["oda"]):
		_btn(gallery, "Oda %d" % (room + 1), func(): _estate_view(i, "room", room))
	if sp["banyo"]:
		_btn(gallery, "Banyo", func(): _estate_view(i, "bath"))
	var frame: = SubViewportContainer.new()
	frame.custom_minimum_size = Vector2(0, 280)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.stretch = true
	body.add_child(frame)
	var vp: = SubViewport.new()
	vp.size = Vector2i(640, 360)
	vp.world_3d = main.get_world_3d()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_2X
	frame.add_child(vp)
	_estate_camera = Camera3D.new()
	_estate_camera.near = 0.05
	_estate_camera.far = 100.0
	vp.add_child(_estate_camera)
	_estate_camera.current = true
	_estate_view(i, "outside")
	_text(str(sp["desc"]), 15)
	_text("Görüntüler oyundaki evden canlı gösterilir. Günlük kira: %d ₺. Yatak, gardırop%s." % [sp["kira"], ", mutfak ve banyo" if sp["banyo"] else " ve mutfak"], 14)
	if _estate_status != "":
		_box(_estate_status, 16)
	var row: = HFlowContainer.new()
	body.add_child(row)
	if main.realestate.is_owned(i):
		_text("Bu evin tapusu sende.", 17, Color(0.5, 0.9, 0.6))
	else:
		var buy_btn: = _btn(row, "Satın al — %d ₺" % sp["fiyat"], func(): _estate_confirm(i))
		buy_btn.disabled = Game.money < int(sp["fiyat"])
		if buy_btn.disabled:
			_text("Bu ev için %d ₺ daha gerekiyor." % (int(sp["fiyat"]) - Game.money), 14)
	_btn(row, "Haritada işaretle", func():
		main.realestate._mark(i)
		_estate_status = "Evin konumu haritana eklendi."
		_estate_detail(i))

func _estate_confirm(i: int) -> void :
	_clear()
	var sp: Dictionary = HouseBuilder.SPECS[i]
	_box("Tapu onayı — %s" % sp["ad"], 20)
	_text("Fiyat: %d ₺\nMevcut bakiye: %d ₺\nSatın aldıktan sonra: %d ₺\nGünlük kira geliri: %d ₺" % [sp["fiyat"], Game.money, Game.money - int(sp["fiyat"]), sp["kira"]], 17)
	_btn(body, "Onayla ve tapuyu al", func():
		_estate_status = "Hayırlı olsun! Tapu senin. Ev haritada işaretlendi." if main.realestate.buy(i, true) else "Satın alma tamamlanamadı; bakiye ve tapu durumunu kontrol et."
		_estate_detail(i))
	_btn(body, "Vazgeç, eve dön", func(): _estate_detail(i))

func _estate_view(i: int, kind: String, room: int = 0) -> void :
	if not is_instance_valid(_estate_camera):
		return
	main.sun.visible = kind == "outside"
	var sp: Dictionary = HouseBuilder.SPECS[i]
	var origin: = HouseBuilder.origin(i)
	var hw: = float(sp["w"]) * 0.5
	var hd: = float(sp["d"]) * 0.5
	var from: Vector3
	var target: Vector3
	_estate_camera.fov = 75.0
	if kind == "outside":
		var door: Dictionary = main.realestate.doors[i]
		var facing: Vector3 = door["dir"]
		var right: = Vector3(facing.z, 0, - facing.x)
		if sp.has("dis"):
			var plot: Array = VillaBuilder.PLOTS[sp["dis"]]
			origin = plot[0]
			from = origin + facing * 22.0 + right * 7.5 + Vector3(0, 9, 0)
			target = origin + Vector3(0, 2.5, 0) - facing * 2.5
		else:
			from = door["out"] + facing * 8.0 + right * 2.0 + Vector3(0, 3.2, 0)
			target = door["out"] - facing * 1.5 + Vector3(0, 2.5, 0)
	elif kind == "living":
		from = origin + Vector3(maxf( - hw + 1.0, hw - 4.5), 2.15, -0.1)
		target = origin + Vector3( - hw * 0.55, 0.9, - hd * 0.7)
	else:
		var split: = - hd + float(sp["d"]) * 0.55
		var bath_w: = 2.2 if sp["banyo"] else 0.0
		var rw: = (float(sp["w"]) - bath_w) / maxf(1.0, float(sp["oda"]))
		var x0: = hw - bath_w if kind == "bath" else - hw + room * rw
		var width: = bath_w if kind == "bath" else rw
		from = origin + Vector3(x0 + width * 0.5, 2.0, split + 0.25)
		target = origin + Vector3(x0 + width * 0.48, 0.85, hd - 0.6)
	_estate_camera.global_position = from
	_estate_camera.look_at(target, Vector3.UP)


static func coin_price(day: int) -> int:
	var r: = RandomNumberGenerator.new()
	var p: = 100.0
	for d in range(1, day + 1):
		r.seed = 7919 * d + 17
		p = clampf(p * (1.0 + r.randf_range(-0.22, 0.25)), 35.0, 420.0)
	return int(p)

func _coin_app() -> void :
	title_lbl.text = "HırtCoin — borsa"
	var price: = coin_price(Game.day)
	var prev: = coin_price(Game.day - 1) if Game.day > 1 else price
	var have: int = int(Game.flags.get("coin", 0))
	var ch: = (float(price) / float(prev) - 1.0) * 100.0
	_box("1 HRT = %d ₺   (%s%.1f%% dün)\nCüzdan: %d HRT  ≈ %d ₺" % [price, "+" if ch >= 0 else "", ch, have, have * price], 18, Color(0.85, 0.6, 0.1, 0.2))
	var hist: = ""
	for d in range(maxi(1, Game.day - 6), Game.day + 1):
		hist += "Gün %d: %d ₺   " % [d, coin_price(d)]
	_text(hist, 13, Color(1, 1, 1, 0.55))
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)
	for n in [1, 5, 10]:
		_btn(row, "%d al" % n, func():
			if coin_trade(n):
				_show("coin")
			else:
				main.hud.show_notify("Bakiyen yetmiyor."))
	var row2: = HBoxContainer.new()
	row2.add_theme_constant_override("separation", 8)
	body.add_child(row2)
	for n in [1, 5, 10]:
		_btn(row2, "%d sat" % n, func():
			if coin_trade( - n):
				_show("coin"))
	_text("Uyarı: fiyat her gün değişir. Mahallede kimse zengin olmadı ama herkes 'bu sefer olacak' diyor.", 13, Color(1, 1, 1, 0.45))


func coin_trade(n: int) -> bool:
	var price: = coin_price(Game.day)
	var have: int = int(Game.flags.get("coin", 0))
	if n > 0:
		if not Game.spend(price * n, "HırtCoin alımı"):
			return false
		Game.flags["coin"] = have + n
	else:
		var k: = mini( - n, have)
		if k <= 0:
			return false
		Game.flags["coin"] = have - k
		Game.add_money(price * k, "HırtCoin satışı")
	Sfx.play("cash", -10.0)
	return true


func _cctv_app() -> void :
	title_lbl.text = "Mahalle Kameraları — canlı"
	var counts: = {}
	var pol: = {}
	for n in main.npcs:
		if not is_instance_valid(n) or not n.is_alive():
			continue
		var z: String = Game.zone_at(n.global_position)
		if z == "":
			continue
		if n is GangMember:
			counts[z] = int(counts.get(z, 0)) + 1
		elif n.role == "polis":
			pol[z] = int(pol.get(z, 0)) + 1
	for z in Game.ZONES:
		var o: String = Game.zones.get(z, Game.START_ZONES.get(z, "cakal"))
		var tag: String = {"biz": "Hırt Ekibi", "cakal": "Çakallar", "kartal": "Kartallar"}.get(o, o)
		_box("📹 %s  (%s)\nÇete: %d kişi   ·   Polis: %d" % [z, tag, int(counts.get(z, 0)), int(pol.get(z, 0))], 14, Color(0.6, 0.15, 0.15, 0.18) if int(counts.get(z, 0)) > 0 else Color(1, 1, 1, 0.05))


# ================================================================== v0.26 iş uygulamaları
func _zone_income() -> int:
	var t: = 0
	for z in Game.zones:
		if Game.zones[z] == "biz" and not Game.START_ZONES.get(z, "") == "biz":
			t += 90
	return t

func _biz_dashboard() -> void :
	title_lbl.text = "İşler Paneli — Hırt Holding"
	var zi: = _zone_income()
	var ki: int = main.realestate.daily_income() if main.get("realestate") != null else 0
	var ri: int = main.rivals.daily_income() if main.get("rivals") != null else 0
	var kredi: = 0
	if typeof(Game.flags.get("kredi", null)) == TYPE_DICTIONARY:
		kredi = int(Game.flags["kredi"].get("gunluk", 0))
	var inv: Array = Game.flags.get("yatirimlar", [])
	var net: = zi + ki + ri - kredi
	_box("Kasa: %d ₺\nGünlük tahmini gelir: %d ₺   ·   gider: %d ₺   ·   NET: %s%d ₺" % [Game.money, zi + ki + ri, kredi, "+" if net >= 0 else "", net], 18, Color(0.15, 0.45, 0.3, 0.25))
	var owned_z: PackedStringArray = []
	for z in Game.zones:
		if Game.zones[z] == "biz":
			owned_z.append(z)
	_box("BÖLGE HARACI  %d ₺/gün\n%s" % [zi, ", ".join(owned_z) if not owned_z.is_empty() else "Henüz bölge yok."], 14)
	var props: PackedStringArray = []
	if main.get("realestate") != null:
		for i in HouseBuilder.SPECS.size():
			if main.realestate.is_owned(i):
				props.append("%s (%d ₺/gün)" % [HouseBuilder.SPECS[i]["ad"], int(HouseBuilder.SPECS[i]["kira"])])
	if main.get("rivals") != null:
		for e in load("res://scripts/world/west_district.gd").ESTATES:
			if main.rivals.is_owned(e["id"]):
				props.append("%s (%d ₺/gün)" % [e["ad"], int(e["gelir"])])
	_box("MÜLKLER  %d ₺/gün\n%s" % [ki + ri, "\n".join(props) if not props.is_empty() else "Mülk yok. Emlakçı Nihat'tan ya da rakiplerden mülk al."], 14)
	if not inv.is_empty():
		var lines: PackedStringArray = []
		for v in inv:
			lines.append("%s — %d ₺ yatırıldı, sonuç Gün %d" % [v["ad"], v["yatirim"], v["gun"]])
		_box("SÜREN İHALELER\n" + "\n".join(lines), 14, Color(0.6, 0.35, 0.1, 0.2))
	if main.get("business") != null and not main.business.all().is_empty():
		var bl: PackedStringArray = []
		for id in main.business.all():
			var bb: Dictionary = main.business.all()[id]
			bl.append("%s (dün net %s%d ₺)" % [bb["ad"], "+" if main.business.daily_estimate(bb) >= 0 else "", main.business.daily_estimate(bb)])
		_box(tr("İŞLETMELER  %d ₺/gün\n%s") % [main.business.daily_income(), "\n".join(bl)], 14, Color(0.85, 0.35, 0.1, 0.18))
	if kredi > 0:
		_box("ARAÇ KREDİSİ: kalan %d ₺, günlük %d ₺" % [int(Game.flags["kredi"]["kalan"]), kredi], 14, Color(0.6, 0.15, 0.15, 0.2))
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)
	_btn(row, "İşletmelerim", func(): _show("isletme"))
	_btn(row, "İhaleler", func(): _show("ihale"))
	_btn(row, "Muhasebe", func(): _show("muhasebe"))
	_btn(row, "Ekip", func(): _show("ekip"))

const TENDERS: = [
	["Belediye kaldırım onarım ihalesi", 800, 0.65, 1.55, ""],
	["Doğu Konser Salonu güvenlik sözleşmesi", 1200, 0.75, 1.45, ""],
	["Sanayi Sitesi yedek parça tedariki", 600, 0.7, 1.5, ""],
	["Pazaryeri tezgâh kiralama hakkı", 500, 0.85, 1.35, "Pazaryeri"],
	["Doğu Pisti kantin işletmesi", 900, 0.6, 1.7, ""],
	["Düğün salonu organizasyonu", 700, 0.7, 1.6, ""],
	["Hurda metal ihracatı (Hurdacı Bedri ile)", 1500, 0.5, 1.9, ""],
	["Taksi durağı hissesi", 1000, 0.8, 1.4, ""],
	["Hırt Çay Ocağı 2. şube", 2000, 0.75, 1.65, "Çarşı"],
	["Çarşıbaşı esnafına toptan çay-şeker", 650, 0.8, 1.4, "Çarşıbaşı"],
	["Oto galeri filo alımı (Şahin Motors)", 2500, 0.55, 1.8, ""],
	["Kahvehane tavla turnuvası sponsorluğu", 400, 0.7, 1.6, ""],
]

func _today_tenders() -> Array:
	var rng: = RandomNumberGenerator.new()
	rng.seed = Game.day * 1543 + 7
	var idx: Array = range(TENDERS.size())
	var out: Array = []
	while out.size() < 4:
		var k: int = idx[rng.randi() % idx.size()]
		if not out.has(k):
			out.append(k)
	return out

func _tenders() -> void :
	title_lbl.text = "İhaleler — bugünün iş teklifleri"
	var inv: Array = Game.flags.get("yatirimlar", [])
	var taken: Array = Game.flags.get("ihale_alinan_%d" % Game.day, [])
	_text("Her ihaleye bir kez girebilirsin. Sonuç ertesi sabah belli olur; risk yüksekse kazanç da yüksektir. Aynı anda en çok 3 ihale.", 14, Color(1, 1, 1, 0.6))
	for k in _today_tenders():
		var t: Array = TENDERS[k]
		var need_zone: String = t[4]
		var risk: = int(round((1.0 - float(t[2])) * 100.0))
		var lo: int = int(t[1])
		var line: = "%s\nYatırım: %d ₺   ·   Beklenen dönüş: %d–%d ₺   ·   Risk: %%%d%s" % [t[0], lo, int(t[1] * 1.15), int(t[1] * t[3]), risk, ("   ·   Şart: %s bizim olmalı" % need_zone) if need_zone != "" else ""]
		_box(line, 14, Color(0.6, 0.35, 0.1, 0.15))
		var ok_zone: bool = need_zone == "" or Game.zones.get(need_zone, "") == "biz"
		var kk: int = k
		if taken.has(k):
			_text("   ✓ Teklif verildi", 13, Color(0.5, 1, 0.6))
		elif not ok_zone:
			_text("   Bu ihaleye girmek için bölge şartı sağlanmıyor.", 13, Color(1, 0.6, 0.5))
		else:
			_btn(body, "Teklif ver (%d ₺)" % lo, func():
				if inv.size() >= 3:
					main.hud.show_notify("Aynı anda en çok 3 ihale yürütebilirsin.")
					return
				if not Game.spend(lo, "İhale: %s" % t[0]):
					return
				var rng2: = RandomNumberGenerator.new()
				rng2.seed = Game.day * 97 + kk * 13 + int(Game.money)
				var win: bool = rng2.randf() < float(t[2])
				var back: = int(float(lo) * rng2.randf_range(1.15, float(t[3]))) if win else int(float(lo) * rng2.randf_range(0.0, 0.4))
				inv.append({"ad": t[0], "yatirim": lo, "donus": back, "gun": Game.day + 1})
				Game.flags["yatirimlar"] = inv
				taken.append(kk)
				Game.flags["ihale_alinan_%d" % Game.day] = taken
				main.hud.show_notify("İhaleye girildi. Sonuç yarın sabah.")
				_show("ihale"))
	_btn(body, "← İşler Paneli", func(): _show("isler"))

## Yeni günde ihale sonuçları (main gün döngüsünden çağrılır)
func on_new_day() -> void :
	var inv: Array = Game.flags.get("yatirimlar", [])
	if inv.is_empty():
		return
	var keep: Array = []
	var msgs: PackedStringArray = []
	for v in inv:
		if int(v["gun"]) <= Game.day:
			var back: int = int(v["donus"])
			if back > 0:
				Game.add_money(back, "İhale geliri: %s" % v["ad"])
			var diff: = back - int(v["yatirim"])
			msgs.append("%s: %s%d ₺" % [v["ad"], "+" if diff >= 0 else "", diff])
		else:
			keep.append(v)
	Game.flags["yatirimlar"] = keep
	for k in Game.flags.keys():
		if str(k).begins_with("ihale_alinan_") and str(k) != "ihale_alinan_%d" % Game.day:
			Game.flags.erase(k)
	if not msgs.is_empty():
		main.hud.show_notify("İhale sonuçları — " + " · ".join(msgs))

func _ledger() -> void :
	title_lbl.text = "Muhasebe — cüzdan hareketleri"
	var lg: Array = Game.flags.get("cuzdan", [])
	var inc_today: = 0
	var exp_today: = 0
	var cats: = {}
	for e in lg:
		var amt: int = int(e[0])
		if int(e[2]) == Game.day:
			if amt > 0:
				inc_today += amt
			else:
				exp_today += - amt
		var key: String = str(e[1]).get_slice(":", 0)
		cats[key] = int(cats.get(key, 0)) + amt
	_box("Bugün  gelir: +%d ₺   ·   gider: -%d ₺   ·   kasa: %d ₺" % [inc_today, exp_today, Game.money], 17, Color(0.25, 0.3, 0.45, 0.3))
	var top: Array = cats.keys()
	top.sort_custom( func(a, b): return absi(int(cats[a])) > absi(int(cats[b])))
	var cl: PackedStringArray = []
	for k in top.slice(0, 6):
		cl.append("%s: %s%d ₺" % [k, "+" if int(cats[k]) >= 0 else "", int(cats[k])])
	if not cl.is_empty():
		_box("Kalem bazında (son 40 hareket)\n" + "\n".join(cl), 14)
	var n: = 0
	for i in range(lg.size() - 1, -1, -1):
		var e: Array = lg[i]
		var amt2: int = int(e[0])
		var h: = float(e[3])
		_text("Gün %d %02d:%02d   %s%d ₺   %s" % [int(e[2]), int(h), int(fmod(h, 1.0) * 60.0), "+" if amt2 >= 0 else "", amt2, e[1]], 13, Color(0.55, 1.0, 0.6) if amt2 >= 0 else Color(1.0, 0.6, 0.55))
		n += 1
		if n >= 18:
			break
	_btn(body, "← İşler Paneli", func(): _show("isler"))

func _crew_app() -> void :
	title_lbl.text = "Ekip — adamların"
	var crew: Array = main.crew_members()
	if crew.is_empty():
		_box("Yanında adam yok. Kara Cemil'le konuş ya da ıslıkla çağır; ekibin burada listelenir.", 15)
	else:
		for n in crew:
			var hp: = int(n.health) if n.get("health") != null else 100
			_box("%s   ·   can %d   ·   %s" % [n.npc_name, hp, "silahlı" if str(n.get("crew_gun")) != "" else "silahsız"], 14)
		var cost: = 100 * crew.size()
		_btn(body, "Ekibe prim dağıt (%d ₺) — moral ve sokak ünü" % cost, func():
			if int(Game.flags.get("prim_gun", -1)) == Game.day:
				main.hud.show_notify("Bugün prim zaten dağıtıldı.")
				return
			if Game.spend(cost, "Ekip primi"):
				Game.flags["prim_gun"] = Game.day
				Game.change_rep(1, 2)
				main.hud.show_notify("Prim dağıtıldı. Adamların keyifli.")
				_show("ekip"))
	_text("Günlük ekip gideri: ortalama %d ₺ (yemek, benzin, telefon)." % (40 * crew.size()), 13, Color(1, 1, 1, 0.5))
	_btn(body, "← İşler Paneli", func(): _show("isler"))


# ------------------------------------------------------------------ v0.40.0 / v0.41.0: İşletmelerim (yönetim paketi)
var _isl_msg: = ""
var _isl_tab: = "ozet"

func _row() -> HBoxContainer:
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)
	return row

## KPI kutucukları: [[başlık, değer, renk], ...]
func _tiles(items: Array) -> void:
	var row: = _row()
	for it in items:
		var pc: = PanelContainer.new()
		var sb: = StyleBoxFlat.new()
		sb.bg_color = (it[2] as Color).darkened(0.55)
		sb.bg_color.a = 0.85
		sb.set_corner_radius_all(8)
		sb.set_border_width_all(1)
		sb.border_color = (it[2] as Color).lightened(0.1)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		pc.add_theme_stylebox_override("panel", sb)
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var vb: = VBoxContainer.new()
		var l1: = Label.new()
		l1.text = str(it[0])
		l1.add_theme_font_size_override("font_size", 11)
		l1.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
		var l2: = Label.new()
		l2.text = str(it[1])
		l2.add_theme_font_size_override("font_size", 20)
		l2.add_theme_color_override("font_color", (it[2] as Color).lightened(0.35))
		vb.add_child(l1)
		vb.add_child(l2)
		pc.add_child(vb)
		row.add_child(pc)

## çubuk grafik: series = [[ad, renk, [değerler]], ...], labels = x etiketleri
func _chart(series: Array, labels: PackedStringArray, height: float = 150.0) -> void:
	var c: = Control.new()
	c.custom_minimum_size = Vector2(0, height)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.draw.connect(func():
		var sz: = c.size
		var pad: = Vector2(46, 18)
		var font: Font = ThemeDB.fallback_font
		c.draw_rect(Rect2(Vector2.ZERO, sz), Color(1, 1, 1, 0.04))
		var vmax: = 1.0
		var vmin: = 0.0
		for sr in series:
			for v in sr[2]:
				vmax = maxf(vmax, float(v))
				vmin = minf(vmin, float(v))
		var rng_v: = vmax - vmin
		var y_of: = func(v: float) -> float: return sz.y - pad.y - (v - vmin) / rng_v * (sz.y - pad.y * 2.0)
		for g in 4:
			var gv: = vmin + rng_v * g / 3.0
			var gy: float = y_of.call(gv)
			c.draw_line(Vector2(pad.x, gy), Vector2(sz.x - 6, gy), Color(1, 1, 1, 0.08))
			c.draw_string(font, Vector2(2, gy + 4), _short_num(gv), HORIZONTAL_ALIGNMENT_LEFT, pad.x - 4, 10, Color(1, 1, 1, 0.55))
		var zy: float = y_of.call(0.0)
		c.draw_line(Vector2(pad.x, zy), Vector2(sz.x - 6, zy), Color(1, 1, 1, 0.3))
		var n: = labels.size()
		if n == 0:
			return
		# az veri varken (yeni oyun) tek dev çubuk olmasın: dilim genişliği sınırlı
		var slot_w: = minf((sz.x - pad.x - 8) / n, 70.0)
		var bw: = slot_w / (series.size() + 1)
		for i in n:
			var x0: = pad.x + i * slot_w + bw * 0.5
			for si in series.size():
				var vals: Array = series[si][2]
				if i >= vals.size():
					continue
				var v: = float(vals[i])
				var y1: float = y_of.call(v)
				var r: = Rect2(Vector2(x0 + si * bw, minf(y1, zy)), Vector2(bw - 2, absf(zy - y1)))
				c.draw_rect(r, (series[si][1] as Color) if v >= 0 else Color(0.85, 0.25, 0.2))
			c.draw_string(font, Vector2(pad.x + i * slot_w, sz.y - 4), labels[i], HORIZONTAL_ALIGNMENT_CENTER, slot_w, 10, Color(1, 1, 1, 0.6))
		var lx: = pad.x + 4
		for sr in series:
			c.draw_rect(Rect2(Vector2(lx, 4), Vector2(10, 10)), sr[1])
			c.draw_string(font, Vector2(lx + 14, 13), str(sr[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, 0.8))
			lx += 20 + str(sr[0]).length() * 7)
	body.add_child(c)

func _short_num(v: float) -> String:
	if absf(v) >= 1000.0:
		return "%.1fk" % (v / 1000.0)
	if absf(v - roundf(v)) > 0.01:
		return "%.1f" % v
	return str(int(v))

func _bar(label: String, frac: float, col: Color, right: String = "") -> void:
	var c: = Control.new()
	c.custom_minimum_size = Vector2(0, 22)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.draw.connect(func():
		var sz: = c.size
		var font: Font = ThemeDB.fallback_font
		c.draw_string(font, Vector2(0, 15), label, HORIZONTAL_ALIGNMENT_LEFT, 150, 12, Color(1, 1, 1, 0.85))
		var bx: = 156.0
		var bwid: = sz.x - bx - 70
		c.draw_rect(Rect2(Vector2(bx, 5), Vector2(bwid, 12)), Color(1, 1, 1, 0.08))
		c.draw_rect(Rect2(Vector2(bx, 5), Vector2(bwid * clampf(frac, 0.0, 1.0), 12)), col)
		c.draw_string(font, Vector2(sz.x - 66, 15), right, HORIZONTAL_ALIGNMENT_RIGHT, 64, 12, Color(1, 1, 1, 0.85)))
	body.add_child(c)

func _tabs(id: String, cur: String) -> void:
	var row: = _row()
	for tb in [["ozet", "Özet"], ["personel", "Personel"], ["stok", "Stok ve Tedarik"], ["pazarlama", "Pazarlama"], ["finans", "Finans"], ["olaylar", "Olaylar"]]:
		var tid: String = tb[0]
		var b: = _btn(row, tb[1], func():
			_isl_tab = tid
			_isl_detail(id))
		b.disabled = tid == cur
		b.add_theme_font_size_override("font_size", 14)
		b.custom_minimum_size = Vector2(0, 30)

func _isl_list() -> void:
	_clear()
	title_lbl.text = "İşletmelerim — Hırt Holding"
	var B = main.business
	if _isl_msg != "":
		_box(_isl_msg, 15, Color(0.2, 0.5, 0.3, 0.3))
		_isl_msg = ""
	var mine: Dictionary = B.all()
	K.hero(body, K.place("carsi_firin"), "HIRT HOLDING · İŞLETMELER", "İşletmelerim", "Boş dükkânları al, içine istediğin işletmeyi kur; maaşlar, stok ve kâr burada.", Color(0.85, 0.35, 0.1), 170.0)
	# holding özeti
	var tot_ciro: = 0
	var tot_net: = 0
	var tot_staff: = 0
	var tot_val: = 0
	var days: = 0
	for id in mine:
		var b: Dictionary = mine[id]
		tot_staff += (b["calisanlar"] as Array).size()
		tot_val += int(B.value(b))
		for r in b.get("gecmis", []).slice(-7):
			tot_ciro += int(r["ciro"])
			tot_net += int(r["net"])
		days = maxi(days, (b.get("gecmis", []) as Array).size())
	_tiles([["İşletme", "%d / %d" % [mine.size(), B.MAX_ISLETME], Color(0.85, 0.35, 0.1)], ["7 günlük ciro", "%d ₺" % tot_ciro, Color(0.2, 0.55, 0.85)],
		["7 günlük net", "%s%d ₺" % ["+" if tot_net >= 0 else "", tot_net], Color(0.2, 0.7, 0.35) if tot_net >= 0 else Color(0.85, 0.25, 0.2)],
		["Çalışan", str(tot_staff), Color(0.6, 0.4, 0.8)], ["Portföy değeri", "%d ₺" % tot_val, Color(0.85, 0.7, 0.2)]])
	if mine.is_empty():
		_box("Boş dükkânları al, içine istediğin işletmeyi kur. Her gün ciro, mal alımı, dükkân gideri ve maaşlar hesaplanır; net kâr kasana girer, zarar kasandan çıkar. Tezgâha geçip kendin de çalışabilirsin.", 14)
		_text("Henüz işletmen yok.", 16, Color(1, 0.85, 0.5))
	else:
		# holding grafiği: işletme başına günlük net (son 7 gün)
		var series: Array = []
		var cols: = [Color(0.85, 0.35, 0.1), Color(0.2, 0.55, 0.85), Color(0.2, 0.7, 0.35), Color(0.6, 0.4, 0.8)]
		var labels: PackedStringArray = []
		var ci: = 0
		for id in mine:
			var b: Dictionary = mine[id]
			var vals: Array = []
			for r in b.get("gecmis", []).slice(-7):
				vals.append(int(r["net"]))
				if labels.size() < vals.size():
					labels.append("G%d" % int(r["gun"]))
			series.append([str(b["ad"]), cols[ci % cols.size()], vals])
			ci += 1
		if not labels.is_empty():
			_text("GÜNLÜK NET KÂR (son 7 gün)", 13, Color(1, 1, 1, 0.7))
			_chart(series, labels, 140)
	for id in mine:
		var b: Dictionary = mine[id]
		var t: Dictionary = B.TYPES[str(b["tur"])]
		var hist: Array = b.get("gecmis", [])
		var st: = "Tadilatta — Gün %d açılıyor" % int(b["acilis"]) if int(b.get("acilis", 0)) > Game.day else ("Açık" if B.is_open_now(id) else "Kapalı")
		var last: = "Henüz gün sonu raporu yok."
		if not hist.is_empty():
			var r: Dictionary = hist[hist.size() - 1]
			last = "Dün (Gün %d): ciro %d ₺ · net %s%d ₺" % [r["gun"], r["ciro"], "+" if int(r["net"]) >= 0 else "", r["net"]]
		var warn: = ""
		if (b["calisanlar"] as Array).is_empty():
			warn = "  ⚠ çalışan yok"
		elif B.stock_avg(b) < 35.0:
			warn = "  ⚠ raflar boşalıyor"
		elif float(b.get("memnun", 55)) < 35.0:
			warn = "  ⚠ memnuniyet düşük"
		_box("%s — %s · %s\n%s · seviye %d · çalışan %d/%d · memnuniyet %d/100 · raf %%%d%s\n%s" % [b["ad"], t["ad"], B.place_name(id), st, int(b.get("seviye", 1)),
			(b["calisanlar"] as Array).size(), int(t["ihtiyac"]), int(float(b.get("memnun", 55))), int(B.stock_avg(b)), warn, last], 15, Color(0.85, 0.35, 0.1, 0.15))
		var row: = _row()
		var iid: String = id
		_btn(row, "Yönet", func():
			_isl_tab = "ozet"
			_isl_detail(iid))
		_btn(row, "Haritada göster", func():
			B.mark(iid)
			_isl_msg = "Konum haritana eklendi."
			_isl_list())
	_text("SATILIK / KİRALIK DÜKKÂNLAR", 18, Color(1, 0.85, 0.5))
	var any: = false
	for sl in B.slots:
		var sid: String = sl["id"]
		if mine.has(sid):
			continue
		any = true
		_box("%s — %s · fiyat %d ₺" % [StreetShops.pretty(str(sl["title"])), B.place_name(sid), B.shop_price(sid)], 14)
		var row2: = _row()
		_btn(row2, "İşletme kur", func(): _isl_buy(sid))
		_btn(row2, "Haritada göster", func():
			B.mark(sid)
			_isl_msg = "Dükkân haritana eklendi."
			_isl_list())
	if not any:
		_text("Boş dükkân kalmadı.", 14)

func _isl_buy(sid: String) -> void:
	_clear()
	var B = main.business
	title_lbl.text = "Yeni işletme"
	if B.all().size() >= B.MAX_ISLETME:
		_box("Şimdilik en fazla %d işletme yönetebilirsin." % B.MAX_ISLETME, 16)
		_btn(body, "← İşletmelerim", func(): _show("isletme"))
		return
	var price: int = B.shop_price(sid)
	_box("Dükkân: %s · %d ₺   ·   Bakiye: %d ₺\nKuracağın işletmeyi ve adını seç." % [B.place_name(sid), price, Game.money], 16)
	for t in B.TYPES:
		var td: Dictionary = B.TYPES[t]
		var tot: = price + int(td["kurulum"])
		var dm: float = B.demand({"tur": t})
		_box("%s — kurulum %d ₺ (toplam %d ₺)\n%s\nTahmini ciro ~%d ₺/gün · mal %%%d · gider %d ₺/gün · çalışan %d · bu hafta talep ×%.2f" % [td["ad"], td["kurulum"], tot, td["aciklama"], td["ciro"],
			int(float(td["mal"]) * 100.0), td["gider"], td["ihtiyac"], dm], 14, Color(1, 1, 1, 0.07))
		var row: = _row()
		for nm in td["isimler"]:
			var tt: String = t
			var nn: String = nm
			var bb: = _btn(row, nn, func():
				if B.buy(sid, tt, nn):
					_isl_msg = "%s kuruldu! Yarın 08:00'de açılıyor. Şimdi çalışan al." % nn
					_isl_tab = "personel"
					_isl_detail(sid)
				else:
					_isl_msg = "Yeterli paran yok."
					_isl_list())
			bb.disabled = Game.money < tot
	_btn(body, "← İşletmelerim", func(): _show("isletme"))

func _isl_detail(id: String) -> void:
	_clear()
	var B = main.business
	var b: Dictionary = B.get_b(id)
	if b.is_empty():
		_show("isletme")
		return
	var t: Dictionary = B.TYPES[str(b["tur"])]
	title_lbl.text = "%s — %s" % [b["ad"], {"ozet": "özet", "personel": "personel", "stok": "stok ve tedarik", "pazarlama": "pazarlama", "finans": "finans", "olaylar": "olaylar"}.get(_isl_tab, "")]
	if _isl_msg != "":
		_box(_isl_msg, 15, Color(0.2, 0.5, 0.3, 0.3))
		_isl_msg = ""
	_tabs(id, _isl_tab)
	match _isl_tab:
		"personel": _isl_staff(id, b, B)
		"stok": _isl_stock(id, b, B)
		"pazarlama": _isl_marketing(id, b, B)
		"finans": _isl_finance(id, b, B)
		"olaylar": _isl_events(id, b, B)
		_: _isl_summary(id, b, B, t)
	_btn(body, "← İşletmelerim", func(): _show("isletme"))

func _isl_summary(id: String, b: Dictionary, B, t: Dictionary) -> void:
	var lv: = int(b.get("seviye", 1))
	var hist: Array = b.get("gecmis", [])
	var last: Dictionary = hist[hist.size() - 1] if not hist.is_empty() else {}
	var net7: = 0
	for r in hist.slice(-7):
		net7 += int(r["net"])
	_tiles([["Dünkü ciro", "%d ₺" % int(last.get("ciro", 0)), Color(0.2, 0.55, 0.85)], ["Dünkü net", "%s%d ₺" % ["+" if int(last.get("net", 0)) >= 0 else "", int(last.get("net", 0))], Color(0.2, 0.7, 0.35) if int(last.get("net", 0)) >= 0 else Color(0.85, 0.25, 0.2)],
		["7 günlük net", "%s%d ₺" % ["+" if net7 >= 0 else "", net7], Color(0.2, 0.7, 0.35) if net7 >= 0 else Color(0.85, 0.25, 0.2)],
		["Memnuniyet", "%d/100" % int(float(b.get("memnun", 55))), Color(0.85, 0.7, 0.2)], ["Raf doluluğu", "%%%d" % int(B.stock_avg(b)), Color(0.6, 0.4, 0.8)]])
	var status: = "Tadilatta — Gün %d açılıyor" % int(b["acilis"]) if int(b.get("acilis", 0)) > Game.day else ("Şu an AÇIK" if B.is_open_now(id) else "Şu an kapalı")
	_box("%s · %s · seviye %d/3 · değer %d ₺ · %s%s\nÇalışan %d (gereken %d, kadro %d) · günlük maaş %d ₺ · bu hafta talep: %s (×%.2f)\nFiyat: %s · Tedarikçi: %s · Kampanya: %s · Sadakat kartı: %s · Kamera: %s" % [
		t["ad"], B.place_name(id), lv, B.value(b), status, "  ·  SEN KAPATTIN" if bool(b.get("kapali", false)) else "",
		(b["calisanlar"] as Array).size(), int(t["ihtiyac"]), int(t["kadro"]) + lv - 1, B.wages(b), B.demand_label(b), B.demand(b),
		B.price_label(str(b.get("fiyat", "normal"))), B.SUPPLIERS[str(b.get("tedarikci", "normal"))]["ad"],
		(B.CAMPAIGNS[B.campaign_active(b)]["ad"] + " (Gün %d'e kadar)" % int(b["kampanya"]["bitis"])) if B.campaign_active(b) != "" else "yok",
		"var" if bool(b.get("sadakat", false)) else "yok", "var" if bool(b.get("kamera", false)) else "yok"], 14, Color(0.85, 0.35, 0.1, 0.15))
	if hist.size() >= 2:
		var labels: PackedStringArray = []
		var ciro: Array = []
		var net: Array = []
		for r in hist.slice(-7):
			labels.append("G%d" % int(r["gun"]))
			ciro.append(int(r["ciro"]))
			net.append(int(r["net"]))
		_text("CİRO VE NET (son 7 gün)", 13, Color(1, 1, 1, 0.7))
		_chart([["Ciro", Color(0.2, 0.55, 0.85), ciro], ["Net", Color(0.2, 0.7, 0.35), net]], labels, 150)
	# uyarılar ve öneriler
	var tips: PackedStringArray = []
	if (b["calisanlar"] as Array).is_empty():
		tips.append("• Çalışan yok: dükkân açılmıyor. Personel sekmesinden aday al.")
	elif B.staff_eff(b) < float(t["ihtiyac"]):
		tips.append("• Kadro eksik (%.1f / %d): ciro kapasitenin altında." % [B.staff_eff(b), int(t["ihtiyac"])])
	if B.duty_count(b, "Kasa") == 0 and not (b["calisanlar"] as Array).is_empty():
		tips.append("• Kasada kimse yok: kuyruk oluşuyor, memnuniyet düşüyor. Personel → görev.")
	if B.stock_avg(b) < 40.0:
		tips.append("• Raflar boşalıyor (%%%d): Stok sekmesinden sipariş ver ya da otomatik siparişi aç." % int(B.stock_avg(b)))
	if float(b.get("memnun", 55)) < 40.0:
		tips.append("• Memnuniyet düşük: fiyatı ucuzlat, müşteri hizmetlerine adam ver, premium tedarikçiye geç.")
	if B.campaign_active(b) == "" and not hist.is_empty():
		tips.append("• Kampanya yok: Pazarlama sekmesinden 2–4 günlük kampanya başlat.")
	for c in b["calisanlar"]:
		if B.can_promote(c):
			tips.append("• %s terfiye hazır." % c["ad"])
		if float(c["moral"]) < 30.0:
			tips.append("• %s'in morali çok düşük, istifa edebilir (prim ver)." % c["ad"])
	if not tips.is_empty():
		_box("YÖNETİCİ NOTLARI\n" + "\n".join(tips), 13, Color(0.85, 0.7, 0.2, 0.15))
	var row: = _row()
	var ub: = _btn(row, "Mağazayı büyüt (%d ₺)" % B.level_cost(b) if lv < 3 else "En büyük seviye", func():
		_isl_msg = B.upgrade(id)
		_isl_detail(id))
	ub.disabled = lv >= 3
	var kb: = _btn(row, "Kamera kur (800 ₺)", func():
		_isl_msg = B.buy_camera(id)
		_isl_detail(id))
	kb.disabled = bool(b.get("kamera", false))
	_btn(row, "Dükkânı kapat" if not bool(b.get("kapali", false)) else "Dükkânı aç", func():
		_isl_msg = B.toggle_closed(id)
		_isl_detail(id))
	_btn(row, "İşletmeyi sat (%d ₺)" % B.value(b), func(): _isl_sell(id))

func _isl_staff(id: String, b: Dictionary, B) -> void:
	var cs: Array = b["calisanlar"]
	var t: Dictionary = B.TYPES[str(b["tur"])]
	var lv: = int(b.get("seviye", 1))
	_tiles([["Kadro", "%d / %d" % [cs.size(), int(t["kadro"]) + lv - 1], Color(0.6, 0.4, 0.8)], ["İş gücü", "%.1f / %d" % [B.staff_eff(b), int(t["ihtiyac"])], Color(0.2, 0.55, 0.85)],
		["Günlük maaş", "%d ₺" % B.wages(b), Color(0.85, 0.25, 0.2)], ["Ort. beceri", "%.1f / 5" % B.avg_skill(b), Color(0.85, 0.7, 0.2)]])
	var dut: PackedStringArray = []
	for d in B.DUTIES:
		dut.append("%s: %d" % [d, B.duty_count(b, d)])
	_box("GÖREV DAĞILIMI  ·  " + "   ".join(dut) + "\nKasa: en az 1 kişi şart (yoksa kuyruk). Reyon: her kişi fireyi %1 azaltır. Depo: sipariş maliyeti -%4 (en fazla 2). Müşteri hizmetleri: memnuniyet +3/kişi.", 13)
	if cs.is_empty():
		_text("Çalışan yok: dükkân açılmaz. Aşağıdan aday seç.", 14, Color(1, 0.6, 0.5))
	for k in cs.size():
		var p: Dictionary = cs[k]
		var tr: Dictionary = B.TRAITS.get(str(p.get("ozellik", "")), {"ad": "-"})
		var days: = Game.day - int(p.get("giris", Game.day))
		_box("%s — %s · %s · %d gündür burada\nBeceri %.1f/5 · moral %d/100 · %d ₺/gün · görev: %s%s" % [p["ad"], B.ROLES[str(p["rol"])]["ad"], tr["ad"], days, p["beceri"], int(float(p["moral"])), p["maas"], str(p.get("gorev", "Reyon")),
			"   ★ terfiye hazır" if B.can_promote(p) else ""], 14, Color(0.6, 0.4, 0.8, 0.12))
		_bar("   beceri", float(p["beceri"]) / 5.0, Color(0.85, 0.7, 0.2), "%.1f" % p["beceri"])
		_bar("   moral", float(p["moral"]) / 100.0, Color(0.2, 0.7, 0.35) if float(p["moral"]) >= 40.0 else Color(0.85, 0.25, 0.2), "%d" % int(float(p["moral"])))
		var row: = _row()
		var kk: = k
		for d in B.DUTIES:
			var dd: String = d
			var db: = _btn(row, dd, func():
				B.set_duty(id, kk, dd)
				_isl_msg = "%s artık %s görevinde." % [p["ad"], dd]
				_isl_detail(id))
			db.disabled = str(p.get("gorev", "Reyon")) == d
			db.add_theme_font_size_override("font_size", 13)
		var row2: = _row()
		_btn(row2, "Kursa gönder (300 ₺)", func():
			_isl_msg = B.train(id, kk)
			_isl_detail(id))
		var pb: = _btn(row2, "Terfi ettir", func():
			_isl_msg = B.promote(id, kk)
			_isl_detail(id))
		pb.disabled = not B.can_promote(p)
		_btn(row2, "İşten çıkar", func():
			_isl_msg = B.fire(id, kk)
			_isl_detail(id))
	var rowb: = _row()
	_btn(rowb, "Herkese prim (100 ₺/kişi)", func():
		_isl_msg = B.bonus(id)
		_isl_detail(id))
	_text("BUGÜNÜN ADAYLARI", 17, Color(1, 0.85, 0.5))
	var cand: Array = B.candidates(id)
	if cand.is_empty():
		_text("Bugün başka aday yok. Yarın yenileri gelir.", 14)
	for k in cand.size():
		var c: Dictionary = cand[k]
		var tr2: Dictionary = B.TRAITS.get(str(c.get("ozellik", "")), {"ad": "-"})
		var row3: = _row()
		var kk3: = k
		_btn(row3, "İşe al: %s — %s · %s · beceri %.1f · %d ₺/gün" % [c["ad"], B.ROLES[str(c["rol"])]["ad"], tr2["ad"], c["beceri"], c["maas"]], func():
			_isl_msg = B.hire(id, kk3)
			_isl_detail(id))

func _isl_stock(id: String, b: Dictionary, B) -> void:
	var st: Dictionary = B.stock(b)
	var sup: Dictionary = B.SUPPLIERS[str(b.get("tedarikci", "normal"))]
	_tiles([["Raf doluluğu", "%%%d" % int(B.stock_avg(b)), Color(0.6, 0.4, 0.8)], ["Sipariş tutarı", "%d ₺" % B.order_cost(b), Color(0.85, 0.25, 0.2)],
		["Birim maliyet", "%.0f ₺/puan" % B.unit_cost(b), Color(0.2, 0.55, 0.85)], ["Oto. sipariş", "açık" if bool(b.get("oto_siparis", true)) else "KAPALI", Color(0.2, 0.7, 0.35) if bool(b.get("oto_siparis", true)) else Color(0.85, 0.25, 0.2)]])
	_text("REYON DOLULUĞU", 13, Color(1, 1, 1, 0.7))
	for r in st:
		var v: = float(st[r])
		_bar(str(r), v / 100.0, Color(0.2, 0.7, 0.35) if v > 50.0 else (Color(0.85, 0.7, 0.2) if v > 25.0 else Color(0.85, 0.25, 0.2)), "%%%d" % int(v))
	_box("Raf doluluğu %35'in altına inen reyon satış kaybeder; %10'un altı boş sayılır ve memnuniyeti düşürür. Satılan malın maliyeti her gün 'mal' kalemine yazılır; sipariş rafları 100'e tamamlar.", 13)
	var row: = _row()
	_btn(row, "Şimdi sipariş ver (%d ₺)" % B.order_cost(b), func():
		_isl_msg = B.order_now(id)
		_isl_detail(id))
	_btn(row, "Otomatik siparişi %s" % ("kapat" if bool(b.get("oto_siparis", true)) else "aç"), func():
		_isl_msg = B.toggle_auto_order(id)
		_isl_detail(id))
	_text("TEDARİKÇİ  ·  şu an: %s" % sup["ad"], 17, Color(1, 0.85, 0.5))
	for sk in B.SUPPLIERS:
		var sd: Dictionary = B.SUPPLIERS[sk]
		_box("%s — mal maliyeti ×%.2f · memnuniyet %s%d\n%s" % [sd["ad"], sd["carpan"], "+" if float(sd["memnun"]) >= 0 else "", int(sd["memnun"]), sd["aciklama"]], 13, Color(1, 1, 1, 0.07))
		var ssk: String = sk
		var sb: = _btn(body, "Bu tedarikçiye geç", func():
			_isl_msg = B.set_supplier(id, ssk)
			_isl_detail(id))
		sb.disabled = str(b.get("tedarikci", "normal")) == sk

func _isl_marketing(id: String, b: Dictionary, B) -> void:
	var camp: String = B.campaign_active(b)
	_tiles([["Memnuniyet", "%d/100" % int(float(b.get("memnun", 55))), Color(0.85, 0.7, 0.2)], ["Fiyat", B.price_label(str(b.get("fiyat", "normal"))).split(" ")[0], Color(0.2, 0.55, 0.85)],
		["Kampanya", B.CAMPAIGNS[camp]["ad"] if camp != "" else "yok", Color(0.85, 0.35, 0.1)], ["Sadakat kartı", "var" if bool(b.get("sadakat", false)) else "yok", Color(0.2, 0.7, 0.35)]])
	_bar("Müşteri memnuniyeti", float(b.get("memnun", 55)) / 100.0, Color(0.85, 0.7, 0.2), "%d" % int(float(b.get("memnun", 55))))
	_text("FİYAT POLİTİKASI", 17, Color(1, 0.85, 0.5))
	_box("Ucuz: müşteri ×1.18, kâr payı ×0.88, memnuniyet +10. Normal: dengeli. Pahalı: müşteri ×0.8, kâr payı ×1.15, memnuniyet -10 (premium tedarikçiyle dengelenir).", 13)
	var row: = _row()
	for pr in ["ucuz", "normal", "pahali"]:
		var ppr: String = pr
		var fb: = _btn(row, B.price_label(pr), func():
			B.set_price(id, ppr)
			_isl_msg = "Fiyat politikası: " + B.price_label(ppr)
			_isl_detail(id))
		fb.disabled = str(b.get("fiyat", "normal")) == pr
	_text("KAMPANYALAR" + ("  ·  yayında: %s, Gün %d'e kadar" % [B.CAMPAIGNS[camp]["ad"], int(b["kampanya"]["bitis"])] if camp != "" else ""), 17, Color(1, 0.85, 0.5))
	for ck in B.CAMPAIGNS:
		var cd: Dictionary = B.CAMPAIGNS[ck]
		_box("%s — %d ₺ · %d gün · müşteri ×%.2f%s\n%s" % [cd["ad"], cd["fiyat"], cd["gun"], cd["carpan"], " (e-ticarette ×%.2f)" % (float(cd["carpan"]) + 0.13) if ck == "sosyal" else "", cd["aciklama"]], 13, Color(1, 1, 1, 0.07))
		var cck: String = ck
		var cb: = _btn(body, "Başlat (%d ₺)" % int(cd["fiyat"]), func():
			_isl_msg = B.advertise(id, cck)
			_isl_detail(id))
		cb.disabled = camp != ""
	_text("SADAKAT PROGRAMI", 17, Color(1, 0.85, 0.5))
	_box("Sadakat kartı (tek seferlik 1500 ₺): müşteriler geri gelir; ciro ×1.06 ve memnuniyet +8, kalıcı.", 13)
	var lb: = _btn(body, "Sadakat kartı programı başlat (1500 ₺)", func():
		_isl_msg = B.buy_loyalty(id)
		_isl_detail(id))
	lb.disabled = bool(b.get("sadakat", false))

func _isl_finance(id: String, b: Dictionary, B) -> void:
	var hist: Array = b.get("gecmis", [])
	var sum: = {"ciro": 0, "mal": 0, "gider": 0, "maas": 0, "net": 0}
	for r in hist:
		for k in sum:
			sum[k] += int(r[k])
	var n: = maxi(1, hist.size())
	_tiles([["Toplam ciro (%d gün)" % hist.size(), "%d ₺" % sum["ciro"], Color(0.2, 0.55, 0.85)], ["Toplam net", "%s%d ₺" % ["+" if sum["net"] >= 0 else "", sum["net"]], Color(0.2, 0.7, 0.35) if sum["net"] >= 0 else Color(0.85, 0.25, 0.2)],
		["Günlük ort. net", "%s%d ₺" % ["+" if sum["net"] >= 0 else "", sum["net"] / n], Color(0.85, 0.7, 0.2)], ["Yatırım", "%d ₺" % int(b.get("yatirim", 0)), Color(0.6, 0.4, 0.8)],
		["Geri ödeme", ("%d gün" % int(ceil(float(b.get("yatirim", 0)) / maxf(1.0, float(sum["net"]) / n)))) if sum["net"] > 0 else "—", Color(0.85, 0.35, 0.1)]])
	if sum["ciro"] > 0:
		_text("GİDER DAĞILIMI (cironun payı)", 13, Color(1, 1, 1, 0.7))
		_bar("Mal alımı", float(sum["mal"]) / sum["ciro"], Color(0.85, 0.35, 0.1), "%%%d" % int(100.0 * sum["mal"] / sum["ciro"]))
		_bar("Dükkân gideri", float(sum["gider"]) / sum["ciro"], Color(0.6, 0.4, 0.8), "%%%d" % int(100.0 * sum["gider"] / sum["ciro"]))
		_bar("Maaşlar", float(sum["maas"]) / sum["ciro"], Color(0.85, 0.25, 0.2), "%%%d" % int(100.0 * sum["maas"] / sum["ciro"]))
		_bar("Net kâr", maxf(0.0, float(sum["net"])) / sum["ciro"], Color(0.2, 0.7, 0.35), "%%%d" % int(100.0 * sum["net"] / sum["ciro"]))
	if not hist.is_empty():
		var labels: PackedStringArray = []
		var sm: Array = []
		var sg: Array = []
		var sn: Array = []
		for r in hist.slice(-7):
			labels.append("G%d" % int(r["gun"]))
			sm.append(int(r["mal"]))
			sg.append(int(r["gider"]) + int(r["maas"]))
			sn.append(int(r["net"]))
		_text("GİDERLER VE NET (son 7 gün)", 13, Color(1, 1, 1, 0.7))
		_chart([["Mal", Color(0.85, 0.35, 0.1), sm], ["Gider+maaş", Color(0.6, 0.4, 0.8), sg], ["Net", Color(0.2, 0.7, 0.35), sn]], labels, 150)
		var lines: PackedStringArray = ["GÜN      CİRO     MAL   GİDER    MAAŞ      NET   MEMN  TALEP"]
		for r in hist:
			lines.append("G%-4d %7d %7d %7d %7d %s%7d   %3d  ×%.2f" % [r["gun"], r["ciro"], r["mal"], r["gider"], r["maas"], "+" if int(r["net"]) >= 0 else "", r["net"], int(r.get("memnun", 0)), float(r.get("talep", 1.0))])
		_box("\n".join(lines), 12)
	else:
		_text("Henüz gün sonu raporu yok.", 14)

func _isl_events(id: String, b: Dictionary, B) -> void:
	var lg: Array = b.get("olaylar", [])
	if lg.is_empty():
		_text("Henüz olay kaydı yok.", 14)
	for i in range(lg.size() - 1, -1, -1):
		var e: Array = lg[i]
		_box("Gün %d — %s" % [int(e[0]), str(e[1])], 13, Color(1, 1, 1, 0.06))

func _isl_sell(id: String) -> void:
	_clear()
	var B = main.business
	var b: Dictionary = B.get_b(id)
	_box("%s satılsın mı? Eline %d ₺ geçer (yatırımının %%70'i). Çalışanların işten ayrılır, dükkân yeniden boşalır." % [b["ad"], B.value(b)], 16)
	var row: = _row()
	_btn(row, "Evet, sat", func():
		B.sell(id)
		_isl_msg = "İşletme satıldı."
		_show("isletme"))
	_btn(row, "Vazgeç", func(): _isl_detail(id))


# ================================================================== v0.63.0: fotoğraflı yeni tasarım
const K = preload("res://scripts/ui/pc_kit.gd")
const RED: = Color(0.86, 0.22, 0.2)
const BLUE: = Color(0.25, 0.52, 0.95)
const GREEN: = Color(0.2, 0.68, 0.42)
const GOLD: = Color(0.95, 0.68, 0.18)
const DAYS_TR: = ["Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"]
var _mail_sel: = 0
var _tv_ch: = 0
var _vpn_srv: = 0

func _tl(v: int) -> String:
	return _money_str(v) + " ₺"

func _today_str() -> String:
	return "%s · Gün %d · %02d:%02d" % [DAYS_TR[(Game.day - 1) % 7], Game.day, int(Game.day_time), int(fmod(Game.day_time, 1.0) * 60.0)]

## bölge adı → fotoğraf
const ZONE_PHOTO: = {"Sanayi": "sanayi", "Ev Sokağı": "home_door", "Çarşı": "carsi_firin", "Park": "park", "Doğu Yakası": "dogu_otopark",
	"Kuzey Yokuşu": "bolge_kuzey", "Güney Sokakları": "kose", "Pazaryeri": "pazar", "Çarşıbaşı": "giyim", "Bulvar": "cayhane",
	"Kavaklık": "okul", "Yokuşbaşı": "gate", "Batı Tepesi": "kiraathane", "Konser": "konser_sahne"}
static func _zone_photo(z: String) -> Texture2D:
	return K.place(str(ZONE_PHOTO.get(z, "park")))

# ------------------------------------------------------------------ Mahalle Postası
func _news2() -> void:
	title_lbl.text = "Mahalle Postası — mahallepostasi.com.tr"
	var st: int = int(Game.flags.get("m_stage", 0))
	var ours: = 0
	for z in Game.zones:
		if Game.zones[z] == "biz":
			ours += 1
	var heads: Array = []   # [kategori, başlık, metin, fotoğraf]
	if st >= 25:
		heads.append(["GÜNDEM", "SEMTİN YENİ HÂKİMİ", "Bulvar Kartalları dağıldı. Esnaf bu sabah kepenkleri korkusuzca açtı. 'Kimin sayesinde?' sorusuna herkes aynı cevabı veriyor ama kimse ismini yazdırmıyor.", "cay"])
	elif st >= 16:
		heads.append(["GÜNDEM", "BULVAR'IN GÜNEYİ KARIŞIK", "Pazaryeri'nde tezgâhlar devrildi, Çarşıbaşı'nda kepenkler erken iniyor. Kartallar ile kuzeyin yeni çetesi arasında gerginlik büyüyor.", "pazar"])
	elif st >= 15:
		heads.append(["ASAYİŞ", "ÇAKAL NECMİ GÖZALTINDA", "Yokuşbaşı'nın yıllardır konuşulan ismi hastaneden çıkar çıkmaz tutuklanacak. Mahallede yeni bir dönem başladı.", "karakol"])
	elif st >= 5:
		heads.append(["ÇARŞI", "ÇARŞI'DA SAVAŞ", "Çakallar Çarşı'dan çekildi. Fırıncı Bayram: 'Sabah camımı kimse kırmadı, uzun zamandır ilk kez.'", "carsi_firin"])
	else:
		heads.append(["ASAYİŞ", "ÇAKALLAR YİNE SOKAKTA", "Yokuşbaşı çetesi dün akşam Çarşı'da bir bakkalın camını indirdi. Esnaf tedirgin, polis 'inceleme sürüyor' dedi.", "gate"])
	heads.append(["HARİTA", "Semtin %d bölgesinden %d tanesi el değiştirdi" % [Game.zones.size(), ours], "Muhabirimizin derlediği bilgiye göre bölgelerin bir kısmı artık 'yeni gençlerin' kontrolünde. Çakallar ve Kartallar geri adım atıyor.", "park"])
	if Game.wanted > 0:
		heads.append(["POLİS", "Emniyet bir genci arıyor", "Mahallede olaylara karışan genç için çalışma sürüyor. Tanıklar %s giydiğini söylüyor." % Game.OUTFITS.get(Game.outfit, {}).get("ad", "mont"), "karakol"])
	heads.append(["SPOR", "Mahallenin üç kulübü sahada", "Batıtepe Gençlerbirliği, Bulvar Gücü ve Çınaraltı SK'nın altyapıları (U14–U18) ve A takımları her gün ayrı saatlerde antrenmanda. Hafta sonu lig maçları, Çarşamba akşamı derbi var.", "saha"])
	heads.append(["EKONOMİ", "Sanayi Sitesi'nde iş yoğun", "Usta Kemal: 'Kış lastiği, fren, kaporta... Sıra bekleyen araç var.' Esnaf, mahallede güvenliğin işleri açtığını söylüyor.", "sanayi"])
	heads.append(["KÜLTÜR", "Konser alanında hazırlık", "Doğu'daki konser alanında sahne ve ışıklar kuruluyor. Bilet satışları kapıda.", "konser_sahne"])
	heads.append(["SAĞLIK", "Mahalle Hastanesi'nde nöbet", "Acil servis gece boyunca açık. Başhekim: 'Kavga edip gelenler de dahil, herkese bakıyoruz.'", "hastane"])
	heads.append(["HAYAT", "Ezan vakitleri ve cami kursu", "Mahalle Camii'nin Kur'an kursuna kayıtlar sürüyor. Vakit çizelgesi cami panosunda.", "cami_center"])
	heads.append(["İLAN", "Kayıp kedi: Pamuk", "Sarı-beyaz, tasmasız. Bulana Ayşe Teyze'den ev yapımı kek.", "home_door"])
	K.hero(body, K.place(heads[0][3]), heads[0][0] + " · " + _today_str(), heads[0][1], heads[0][2], RED, 260.0)
	K.section(body, "Son haberler", "mahallepostasi.com.tr")
	var g: = K.grid(body, 3, 14)
	for h in heads.slice(1):
		var v: = K.card_tile(g, K.place(h[3]), h[1], h[2], 140.0)
		v.move_child(K.pill(v, h[0], RED, 11), 1)

# ------------------------------------------------------------------ Forum
func _forum2() -> void:
	title_lbl.text = "Mahalle Forumu — Konu: Son günlerde olanlar"
	var rep: int = Game.rep_mahalle
	var posts: Array = [
		["ayse_teyze_58", "Çocuklar artık parkta rahat oynuyor. Allah razı olsun kimse ondan." if rep >= 0 else "Bu yeni gençler de Çakallardan farksız. Dün akşam bağırış çağırış uyuyamadım.", "park"],
		["firinci_bayram", "Fırının önünde artık kavga yok. Ekmeğimi de bedava alan yok, onu da söyleyeyim.", "carsi_firin"],
		["muhtar_resmi", "Sayın komşular, sokak lambaları yenilenecektir. Gece dışarıda gereksiz dolaşmayın.", ""],
		["kemal_oto", "Fren balatası, yağ değişimi, kaporta. Mahalleliye indirim. Sanayi Sitesi, Kemal Usta.", "sanayi"],
		["sahaci_veli", "Salı sabahı U14 seçmeleri var, çocuğunu getiren hocaya yazdırsın. Velilere duyurulur: tribünde çekirdek kabuğu bırakmayın!", "saha"],
	]
	if Game.rep_sokak >= 40:
		posts.append(["anonim_genc", "Hırt abi var ya, Çakal Murat'ı tek yumrukta yatırmış diyorlar. Ben görmedim ama inanıyorum.", ""])
	if int(Game.flags.get("m_stage", 0)) >= 16:
		posts.append(["pazarci_hatice", "Kartallar tezgâhımı devirdi. Kim bunlara dur diyecek? Dua ediyorum.", "pazar"])
	posts.append(["efe_2015", "abim en iyisi. ama annem kızıyor geç geliyor diye.", ""])
	K.hero(body, K.place("cayhane"), "FORUM · %d mesaj" % posts.size(), "Son günlerde olanlar", "Mahalle sakinlerinin yazdıkları — açık konu, herkes yazabilir.", BLUE, 170.0)
	var i: = 0
	for p in posts:
		var pc: = K.panel(body, K.CARD, 14.0, 14.0)
		var h: = K.hbox(pc, 14)
		var av: = K.avatar(K.portrait_for(p[0]), 52.0)
		av.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		h.add_child(av)
		var v: = K.vbox(h, 5)
		var top: = K.hbox(v, 8)
		K.label(top, "@" + p[0], 15, BLUE.lightened(0.35), false)
		K.label(top, "· %d dk önce" % (7 + i * 23), 12, K.MUTED, false)
		K.label(v, p[1], 15, K.INK)
		if p[2] != "":
			v.add_child(K.photo(K.place(p[2]), Vector2(340, 170), 10.0))
		var foot: = K.hbox(v, 16)
		K.label(foot, "♥ %d" % (3 + (i * 7) % 19), 12, Color(1, 0.55, 0.6), false)
		K.label(foot, "💬 %d yanıt" % ((i * 5) % 9), 12, K.MUTED, false)
		i += 1

# ------------------------------------------------------------------ E-Posta
func _mail2() -> void:
	title_lbl.text = "E-Posta — hirt@mahallemail.com"
	var st: int = int(Game.flags.get("m_stage", 0))
	var mails: Array = []   # [kimden, konu, metin, foto]
	if st >= 1:
		mails.append(["Kara Cemil", "İş hakkında", "Telefonda konuşmayı sevmem, buraya yazıyorum. %s" % (main.hud.objective_lbl.text if main.hud.objective_lbl.text != "" else "Şimdilik sakin."), "cay"])
	mails.append(["Mahalle Gençlik Merkezi", "Boks kursu kayıtları başladı", "Boks kursu kayıtları başladı. Ücretsiz. Pazartesi ve perşembe 18:00. Eldivenleri biz veriyoruz.", "park"])
	mails.append(["Banka", "Hesap özeti", "Değerli müşterimiz, hesabınızda %d ₺ bulunmaktadır. Kredi kartı başvurunuz değerlendirmeye alınamamıştır." % Game.money, ""])
	if st >= 10:
		mails.append(["Bilinmeyen", "Arkana bak", "Defteri aldığını biliyoruz. Arkana bak. — Y.", "alley"])
	mails.append(["Okul Müdürlüğü", "Devamsızlık bildirimi", "Devamsızlığınız sınıra ulaşmıştır. Velinizin okula gelmesi rica olunur.", "okul"])
	mails.append(["Nihat Emlak", "Yeni ilanlar", "Bu hafta satılık evlerde fırsatlar var. Emlakçı Nihat uygulamasından bakabilirsin.", "home_door"])
	_mail_sel = clampi(_mail_sel, 0, mails.size() - 1)
	var split: = K.hbox(body, 14)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left: = K.panel(split, Color(0.1, 0.11, 0.135), 12.0, 8.0)
	left.size_flags_horizontal = Control.SIZE_FILL
	left.custom_minimum_size = Vector2(360, 0)
	var lv: = K.vbox(left, 4)
	K.label(lv, "Gelen Kutusu  (%d)" % mails.size(), 16, Color.WHITE)
	for i in mails.size():
		var m: Array = mails[i]
		var b: = Button.new()
		b.custom_minimum_size = Vector2(0, 64)
		b.focus_mode = Control.FOCUS_ALL
		var nb: = K.style(Color(1, 1, 1, 0.1) if i == _mail_sel else Color(0, 0, 0, 0), 10.0, Color(1, 1, 1, 0.0), 8.0)
		b.add_theme_stylebox_override("normal", nb)
		b.add_theme_stylebox_override("hover", K.style(Color(1, 1, 1, 0.07), 10.0, Color(1, 1, 1, 0.0), 8.0))
		b.add_theme_stylebox_override("pressed", nb)
		b.add_theme_stylebox_override("focus", K.style(Color(1, 1, 1, 0.1), 10.0, Color(1, 1, 1, 0.5), 8.0))
		var row: = HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 8
		row.add_theme_constant_override("separation", 10)
		b.add_child(row)
		var av: = K.avatar(K.portrait_for(m[0]), 42.0)
		av.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(av)
		var tv: = VBoxContainer.new()
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(tv)
		var a: = K.label(tv, m[0], 14, Color.WHITE, false)
		a.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s2: = K.label(tv, m[1], 12, K.MUTED, false)
		s2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s2.clip_text = true
		var ii: = i
		b.pressed.connect(func() -> void:
			_mail_sel = ii
			_show("eposta"))
		lv.add_child(b)
	var sel: Array = mails[_mail_sel]
	var right: = K.panel(split, K.CARD, 12.0, 18.0)
	var rv: = K.vbox(right, 10)
	var hd: = K.hbox(rv, 14)
	hd.add_child(K.avatar(K.portrait_for(sel[0]), 64.0))
	var hv: = K.vbox(hd, 2)
	K.label(hv, sel[1], 22, Color.WHITE)
	K.label(hv, "Kimden: %s  ·  Kime: hirt@mahallemail.com" % sel[0], 13, K.MUTED)
	K.label(hv, _today_str(), 12, K.MUTED)
	var sep: = ColorRect.new()
	sep.color = K.LINE
	sep.custom_minimum_size = Vector2(0, 1)
	rv.add_child(sep)
	K.label(rv, "Merhaba,\n\n%s\n\nSaygılarımla,\n%s" % [sel[2], sel[0]], 16, K.INK)
	if sel[3] != "":
		rv.add_child(K.photo(K.place(sel[3]), Vector2(10, 220), 12.0))
		K.label(rv, "📎 ek: fotograf_%d.jpg" % (_mail_sel + 1), 12, K.MUTED)

# ------------------------------------------------------------------ Online Market
func _market2() -> void:
	title_lbl.text = "Online Market — kapına gelir (%20 servis)"
	K.hero(body, K.place("bakkal"), "KAPINA GELİR · 30 DK", "Mahalle Market", "Sipariş envanterine hemen eklenir (kurye kapıya bıraktı). Çantanda yer olmalı.  ·  Bakiye: %s" % _tl(Game.money), GREEN, 180.0)
	K.section(body, "Ürünler", "%d ürün" % ITEMS_SHOP.size())
	var g: = K.grid(body, 4, 14)
	for id in ITEMS_SHOP:
		if not Game.ITEMS.has(id):
			continue
		var it: Dictionary = Game.ITEMS[id]
		var price: int = int(ceil(float(it.get("fiyat", 20)) * 1.2))
		var v: = K.card_tile(g, K.tex(id), str(it["ad"]), str(it.get("aciklama", "")), 120.0, K.CARD, true)
		var row: = K.hbox(v, 8)
		K.label(row, "%d ₺" % price, 20, GREEN.lightened(0.3), false)
		var have: = int(Game.inventory.get(id, 0))
		if have > 0:
			K.pill(row, "çantada %d" % have, BLUE, 11)
		var iid: String = id
		K.button(v, "Satın al", func() -> void:
			if not Game.can_add(iid):
				main.hud.show_notify("Çantanda yer yok.")
				return
			if Game.spend(price, "Online market: " + str(it["ad"])):
				Game.add_item(iid, 1)
				Sfx.play("cash", -8.0)
				main.hud.show_notify("%s kapına geldi." % it["ad"])
				_show("market"), GREEN)

# ------------------------------------------------------------------ Mahalle TV
const TV_CH: = [["Haber", "Çarşı'dan canlı yayın", "carsi_firin"], ["Spor", "Amatör lig · halı saha", "saha"], ["Belgesel", "Mahallenin camileri", "cami_center"],
	["Magazin", "Konser alanından", "konser_sahne"], ["Trafik", "Doğu otoparkı kavşağı", "dogu_otopark"], ["Yaşam", "Pazaryeri'nde bugün", "pazar"]]
func _tv_app2() -> void:
	title_lbl.text = "Mahalle TV — Canlı"
	var ch: Array = TV_CH[_tv_ch % TV_CH.size()]
	var split: = K.hbox(body, 14)
	var screen: = Control.new()
	screen.custom_minimum_size = Vector2(0, 400)
	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(screen)
	var ph: = K.photo(K.place(ch[2]), Vector2(10, 400), 12.0)
	ph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(ph)
	_tv = Control.new()
	_tv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tv.draw.connect(_draw_tv2.bind(ch))
	screen.add_child(_tv)
	var side: = K.vbox(split, 8)
	side.size_flags_horizontal = Control.SIZE_FILL
	side.custom_minimum_size = Vector2(300, 0)
	K.label(side, "Kanallar", 17, Color.WHITE)
	for i in TV_CH.size():
		var c: Array = TV_CH[i]
		var b: = Button.new()
		b.custom_minimum_size = Vector2(0, 66)
		var on: = i == _tv_ch % TV_CH.size()
		b.add_theme_stylebox_override("normal", K.style(Color(0.45, 0.2, 0.7, 0.35) if on else K.CARD, 10.0, Color(1, 1, 1, 0.25) if on else K.LINE, 6.0))
		b.add_theme_stylebox_override("hover", K.style(K.CARD2, 10.0, Color(1, 1, 1, 0.2), 6.0))
		b.add_theme_stylebox_override("pressed", K.style(K.CARD2, 10.0, Color(1, 1, 1, 0.2), 6.0))
		var row: = HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 6
		row.offset_top = 6
		row.offset_bottom = -6
		row.add_theme_constant_override("separation", 10)
		b.add_child(row)
		row.add_child(K.photo(K.place(c[2]), Vector2(96, 54), 8.0))
		var tv: = VBoxContainer.new()
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(tv)
		var l1: = K.label(tv, "%d · %s" % [i + 1, c[0]], 14, Color.WHITE, false)
		l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l2: = K.label(tv, c[1], 12, K.MUTED, false)
		l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ii: = i
		b.pressed.connect(func() -> void:
			_tv_ch = ii
			_show("tv"))
		side.add_child(b)
	var st: int = int(Game.flags.get("m_stage", 0))
	_kit_note(_kit_label("Yayın akışı:  18:00 Mahalle Haberleri  ·  19:30 Amatör Lig Özeti  ·  21:00 Gece Yarısı Sohbetleri\nBugünün manşeti: " + ("Bulvar'ın güneyinde gerginlik" if st >= 16 else ("Çarşı'da yeni dönem" if st >= 5 else "Çakallar yine sokakta")), 14))

func _kit_note(l: Label) -> void:
	K.panel(body, K.CARD, 12.0, 12.0).add_child(l)

func _kit_label(t: String, size: int) -> Label:
	var l: = Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", K.INK)
	return l

func _draw_tv2(ch: Array) -> void:
	var sz: = _tv.size
	var f: = ThemeDB.fallback_font
	_tv.draw_rect(Rect2(14, 14, 132, 30), Color(0.85, 0.15, 0.15))
	var blink: = 0.55 + 0.45 * absf(sin(_tv_t * 3.0))
	_tv.draw_circle(Vector2(28, 29), 5, Color(1, 1, 1, blink))
	_tv.draw_string(f, Vector2(40, 35), "MHL TV · CANLI", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	_tv.draw_rect(Rect2(sz.x - 120, 14, 106, 30), Color(0, 0, 0, 0.55))
	_tv.draw_string(f, Vector2(sz.x - 108, 35), "%02d:%02d" % [int(Game.day_time), int(fmod(Game.day_time, 1.0) * 60.0)], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	_tv.draw_rect(Rect2(0, sz.y - 86, sz.x * 0.62, 46), Color(0.08, 0.1, 0.2, 0.9))
	_tv.draw_rect(Rect2(0, sz.y - 86, 8, 46), Color(0.95, 0.75, 0.1))
	_tv.draw_string(f, Vector2(20, sz.y - 57), str(ch[0]).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.8, 0.3))
	_tv.draw_string(f, Vector2(20, sz.y - 46 + 2), str(ch[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	_tv.draw_rect(Rect2(0, sz.y - 36, sz.x, 36), Color(0.95, 0.78, 0.12))
	_tv.draw_rect(Rect2(0, sz.y - 36, 120, 36), Color(0.75, 0.1, 0.1))
	_tv.draw_string(f, Vector2(12, sz.y - 12), "SON DAKİKA", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	var news: = "Hafta sonu kulüplerin lig maçları · Çarşamba 20:00 derbi · Sanayi Sitesi'nde yoğunluk · Çay ocağında fiyatlar sabit · Konser alanında hazırlık · Kayıp kedi Pamuk aranıyor ·   "
	var off: = fmod(_tv_t * 80.0, 1400.0)
	_tv.draw_string(f, Vector2(sz.x - off, sz.y - 11), news + news, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.08, 0.08, 0.1))

# ------------------------------------------------------------------ Hava Durumu
func _weather2() -> void:
	title_lbl.text = "Hava Durumu — Mahalle"
	var r: = RandomNumberGenerator.new()
	r.seed = Game.day * 7919
	var hi0: = r.randi_range(12, 26)
	var desc0: String = ["Güneşli", "Parçalı bulutlu", "Bulutlu", "Hafif yağmur", "Rüzgârlı"][r.randi() % 5]
	K.hero(body, K.place("cami_center"), "ŞU AN · " + _today_str(), "%d°  %s" % [hi0 - (0 if Game.day_time > 11 and Game.day_time < 17 else 4), desc0], "Nem %%%d · Rüzgâr %d km/sa · Akşam serin, montunu al." % [40 + (Game.day * 13) % 40, 5 + (Game.day * 7) % 20], BLUE, 240.0)
	K.section(body, "5 günlük tahmin")
	var row: = K.grid(body, 5, 12)
	for i in 5:
		r.seed = (Game.day + i) * 7919
		var hi: = r.randi_range(12, 26)
		var desc: String = ["Güneşli", "Parçalı bulutlu", "Bulutlu", "Hafif yağmur", "Rüzgârlı"][r.randi() % 5]
		var pc: = K.panel(row, Color(0.2, 0.45, 0.8, 0.3 if i == 0 else 0.16), 14.0, 12.0)
		var vb: = K.vbox(pc, 4)
		K.label(vb, "Bugün" if i == 0 else DAYS_TR[(Game.day - 1 + i) % 7], 15, Color.WHITE)
		var ic: = IconArt.make("hava", Color(0, 0, 0, 0), 60.0, 0.0)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		vb.add_child(ic)
		K.label(vb, "%d° / %d°" % [hi, hi - r.randi_range(5, 10)], 20, Color.WHITE)
		K.label(vb, desc, 13, K.MUTED)
	K.section(body, "Ayrıntılar")
	_tiles([["Gün doğumu", "06:4%d" % (Game.day % 10), GOLD], ["Gün batımı", "19:1%d" % (Game.day % 10), Color(0.9, 0.45, 0.2)], ["Hava kalitesi", "İyi", GREEN], ["UV indeksi", "%d" % (2 + Game.day % 5), Color(0.7, 0.4, 0.9)]])

# ------------------------------------------------------------------ Mahalle FM
func _music2() -> void:
	title_lbl.text = "Mahalle FM"
	var on: bool = Game.flags.get("tel_muzik", false)
	var top: = K.panel(body, Color(0.35, 0.1, 0.25, 0.45), 16.0, 18.0)
	var h: = K.hbox(top, 20)
	h.add_child(K.photo(K.place("konser_sahne"), Vector2(220, 220), 14.0))
	var v: = K.vbox(h, 8)
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	K.pill(v, "● CANLI" if on else "KAPALI", Color(0.95, 0.3, 0.55) if on else Color(0.5, 0.5, 0.55), 12)
	K.label(v, "Arabesk Gece — Hırt Remix", 28, Color.WHITE)
	K.label(v, "Mahalle FM 98.4 · Gece programı · DJ Cevdet", 15, K.MUTED)
	var bar: = ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 8)
	bar.value = fmod(Game.day_time * 37.0, 100.0)
	v.add_child(bar)
	K.button(v, "■  Durdur" if on else "▶  Çal", func() -> void:
		Game.flags["tel_muzik"] = not on
		Sfx.set_music(not on, -8.0)
		_show("muzik"), Color(0.9, 0.3, 0.55))
	K.section(body, "Program akışı")
	var g: = K.grid(body, 3, 12)
	for p in [["08:00", "Sabah Çayı", "cay"], ["12:00", "Öğle Arası Türküleri", "kiraathane"], ["16:00", "Sanayi Saatleri", "sanayi"], ["19:00", "Akşam Haberleri", "carsi_firin"], ["21:00", "Arabesk Gece", "konser_sahne"], ["00:00", "Gece Yarısı Sohbetleri", "cayhane"]]:
		K.card_tile(g, K.place(p[2]), p[1], p[0], 110.0)

# ------------------------------------------------------------------ Hırt Store
func _store2() -> void:
	title_lbl.text = "Hırt Store — uygulama mağazası"
	K.hero(body, K.place("cay"), "UYGULAMA MAĞAZASI", "Hırt Store", "Uygulamayı yükle, masaüstünde simgesi çıksın. Ücretli uygulamalar bakiyenden düşer.  ·  Bakiye: %s" % _tl(Game.money), Color(0.1, 0.62, 0.55), 170.0)
	var g: = K.grid(body, 3, 14)
	for sa in STORE_APPS:
		var id: String = sa[0]
		var pc: = K.panel(g, K.CARD, 14.0, 14.0)
		var v: = K.vbox(pc, 8)
		var h: = K.hbox(v, 12)
		h.add_child(IconArt.make(id, sa[2], 64.0, 16.0))
		var hv: = K.vbox(h, 2)
		hv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		K.label(hv, sa[1], 18, Color.WHITE)
		K.pill(hv, "ÜCRETSİZ" if int(sa[3]) == 0 else "%d ₺" % int(sa[3]), GREEN if int(sa[3]) == 0 else GOLD, 11)
		K.label(v, sa[4], 13, K.MUTED)
		if installed(id):
			K.button(v, "Aç", func() -> void: _show(id), sa[2].lightened(0.1))
		else:
			K.button(v, "Yükle" if int(sa[3]) == 0 else "Satın al", func() -> void:
				if install(id):
					_show("store"), sa[2].lightened(0.1))

# ------------------------------------------------------------------ VPN
const VPN_SRV: = [["Reykjavik #4", "İzlanda", 38], ["Zürih #2", "İsviçre", 24], ["Panama #7", "Panama", 61]]
func _vpn_app2() -> void:
	title_lbl.text = "Hırt VPN"
	var on: = vpn_on()
	var pc: = K.panel(body, Color(0.12, 0.42, 0.25, 0.4) if on else Color(0.45, 0.12, 0.12, 0.35), 18.0, 22.0)
	var h: = K.hbox(pc, 22)
	h.add_child(IconArt.make("vpn", Color(0.15, 0.35, 0.8), 110.0, 26.0))
	var v: = K.vbox(h, 6)
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	K.label(v, "BAĞLI — bağlantın gizli" if on else "Bağlı değil", 28, Color.WHITE)
	var srv: Array = VPN_SRV[_vpn_srv % VPN_SRV.size()]
	K.label(v, ("Sunucu: %s (%s) · %d ms" % srv) if on else "Gerçek IP adresin görünüyor.", 15, K.MUTED)
	K.button(v, "Bağlantıyı kes" if on else "Bağlan", func() -> void:
		Game.flags["vpn_on"] = not on
		Sfx.play("click", -8.0, 0.9)
		_show("vpn"), GREEN if not on else RED)
	K.section(body, "Sunucular")
	var g: = K.grid(body, 3, 12)
	for i in VPN_SRV.size():
		var s2: Array = VPN_SRV[i]
		var c: = K.panel(g, Color(0.15, 0.35, 0.8, 0.3) if i == _vpn_srv else K.CARD, 12.0, 12.0)
		var cv: = K.vbox(c, 4)
		K.label(cv, s2[0], 16, Color.WHITE)
		K.label(cv, "%s · %d ms" % [s2[1], s2[2]], 13, K.MUTED)
		var ii: = i
		K.button(cv, "Seçili" if i == _vpn_srv else "Seç", func() -> void:
			_vpn_srv = ii
			_show("vpn"), BLUE, i != _vpn_srv)
	_kit_note(_kit_label("Bağlıyken: polis izini %30 daha çabuk kaybeder, Darkweb ve Cmd'deki riskli işler iz bırakmaz.", 14))

# ------------------------------------------------------------------ Darkweb
func _darkweb2() -> void:
	title_lbl.text = "Darkweb — h1rtp4z4r.onion"
	if not vpn_on():
		var pc: = K.panel(body, Color(0.5, 0.06, 0.06, 0.4), 16.0, 22.0)
		var v: = K.vbox(pc, 10)
		K.label(v, "⚠  BAĞLANTIN İZLENİYOR", 26, Color(1, 0.75, 0.7))
		K.label(v, "VPN olmadan bu siteye girersen siber birimin radarına düşersin. Önce Hırt VPN'e bağlan.", 16, K.INK)
		if not installed("vpn"):
			K.button(v, "Hırt Store'da VPN'e bak", func() -> void: _show("store"), RED)
		else:
			K.button(v, "VPN'i aç", func() -> void: _show("vpn"), RED)
		return
	var head: = K.panel(body, Color(0.03, 0.05, 0.04), 12.0, 16.0, Color(0.2, 0.9, 0.4, 0.25))
	var hv: = K.vbox(head, 4)
	K.label(hv, "h1rt_p4z4r // gizli pazar", 24, Color(0.4, 1.0, 0.55))
	K.label(hv, "Kargo gizli paketle eve gelir. Sorulmaz, söylenmez.  ·  Bakiye: %s" % _tl(Game.money), 14, Color(0.5, 0.85, 0.55, 0.8))
	K.section(body, "Ürünler")
	var g: = K.grid(body, 4, 12)
	for di in DARK_ITEMS:
		var id: String = di[0]
		if not Game.ITEMS.has(id):
			continue
		var it: Dictionary = Game.ITEMS[id]
		var price: = int(ceil(float(it.get("fiyat", 100)) * float(di[1])))
		var owned: bool = it.get("tur", "") == "ates" and Game.has_item(id)
		var v2: = K.card_tile(g, K.tex(id), str(it["ad"]), "%d ₺" % price, 110.0, Color(0.06, 0.08, 0.07), true)
		var iid: = id
		var b: = K.button(v2, "Sende var" if owned else "Sipariş ver", func() -> void:
			if dark_buy(iid, price):
				_show("darkweb"), Color(0.15, 0.55, 0.3))
		b.disabled = owned
	K.section(body, "Hizmetler")
	var g2: = K.grid(body, 2, 12)
	var w: int = Game.wanted
	var sv1: = K.card_row(g2, K.tex("dw_kimlik"), "Sahte kimlik + kayıt silme", "900 ₺", "Aranman sıfırlanır." + ("" if w > 0 else " (Şu an aranmıyorsun.)"), Vector2(120, 80), Color(0.4, 1.0, 0.55))
	var kb: = K.button(sv1, "Satın al", func() -> void:
		if Game.wanted > 0 and Game.spend(900, "Darkweb: kayıt silme"):
			Game.set_wanted(0)
			main.hud.show_notify("Kayıtların silindi. Polis aramayı bıraktı.")
			_show("darkweb"), Color(0.15, 0.55, 0.3))
	kb.disabled = w <= 0
	var sv2: = K.card_row(g2, K.place("gate"), "Çakalların yerleri", "45 ₺", "Bir gün boyunca haritanda görünürler.", Vector2(120, 80), Color(0.4, 1.0, 0.55))
	K.button(sv2, "Satın al", func() -> void:
		if Game.spend(45, "Darkweb: konum bilgisi"):
			Game.flags["reveal_day"] = Game.day + 1
			main.hud.show_notify("Çakalların yerleri haritana düştü.")
			_show("darkweb"), Color(0.15, 0.55, 0.3))

# ------------------------------------------------------------------ Emlakçı
func _emlak2() -> void:
	title_lbl.text = "NİHAT EMLAK | Satılık evler"
	var re = main.realestate
	K.hero(body, K.place("home_door"), "NİHAT EMLAK · %d İLAN" % HouseBuilder.SPECS.size(), "Mahallede satılık evler", "Bakiyen: %s  ·  Evlerin: %d  ·  Kira gelirin: %d ₺ / gün" % [_tl(Game.money), re.owned().size(), re.daily_income()], Color(0.12, 0.45, 0.75), 200.0)
	var g: = K.grid(body, 2, 14)
	for i in HouseBuilder.SPECS.size():
		var sp: Dictionary = HouseBuilder.SPECS[i]
		var own: bool = re.is_owned(i)
		var pc: = K.panel(g, Color(0.12, 0.25, 0.16) if own else K.CARD, 14.0, 12.0)
		var v: = K.vbox(pc, 6)
		var phc: = Control.new()
		phc.custom_minimum_size = Vector2(0, 190)
		v.add_child(phc)
		var ph: = K.photo(K.tex("ev_%s_dis" % sp["id"]), Vector2(10, 190), 10.0)
		ph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		phc.add_child(ph)
		var inn: = K.photo(K.tex("ev_%s_salon" % sp["id"]), Vector2(120, 68), 8.0)
		inn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		inn.offset_left = -132
		inn.offset_top = -80
		inn.offset_right = -12
		inn.offset_bottom = -12
		phc.add_child(inn)
		var top: = K.hbox(v, 8)
		K.label(top, str(sp["ad"]), 18, Color.WHITE)
		if own:
			K.pill(top, "TAPU SENDE", GREEN, 11)
		K.label(v, "%s · %d yatak odası + salon · ~%d m²" % [sp["bolge"], sp["oda"], int(float(sp["w"]) * float(sp["d"]))], 13, K.MUTED)
		var pr: = K.hbox(v, 8)
		K.label(pr, _tl(int(sp["fiyat"])), 20, Color(0.55, 0.85, 1.0), false)
		K.label(pr, "·  %d ₺ / gün kira" % int(sp["kira"]), 13, K.MUTED, false)
		var ii: = i
		K.button(v, "Görüntüler ve ev detayları →", func() -> void: _estate_detail(ii), Color(0.12, 0.45, 0.75))

# ------------------------------------------------------------------ HırtCoin
func _coin2() -> void:
	title_lbl.text = "HırtCoin — borsa"
	var price: = coin_price(Game.day)
	var prev: = coin_price(Game.day - 1) if Game.day > 1 else price
	var have: int = int(Game.flags.get("coin", 0))
	var ch: = (float(price) / float(prev) - 1.0) * 100.0
	var pc: = K.panel(body, Color(0.4, 0.28, 0.05, 0.45), 16.0, 20.0)
	var h: = K.hbox(pc, 22)
	h.add_child(IconArt.make("coin", Color(0.85, 0.6, 0.1), 96.0, 48.0))
	var v: = K.vbox(h, 4)
	K.label(v, "1 HRT = %d ₺" % price, 32, Color.WHITE)
	K.label(v, "%s%.1f%% (dün)" % ["▲ +" if ch >= 0 else "▼ ", ch], 18, GREEN.lightened(0.3) if ch >= 0 else Color(1, 0.5, 0.45))
	K.label(v, "Cüzdan: %d HRT ≈ %s" % [have, _tl(have * price)], 15, K.MUTED)
	var vals: Array = []
	var labs: PackedStringArray = []
	for d in range(maxi(1, Game.day - 13), Game.day + 1):
		vals.append(coin_price(d))
		labs.append("G%d" % d)
	K.section(body, "Son 14 gün")
	_chart([["HRT", GOLD, vals]], labs, 170.0)
	var row: = K.hbox(body, 10)
	for n in [1, 5, 10]:
		var nn: int = n
		K.button(row, "%d al" % n, func() -> void:
			if coin_trade(nn):
				_show("coin")
			else:
				main.hud.show_notify("Bakiyen yetmiyor."), GREEN)
	for n in [1, 5, 10]:
		var nn2: int = n
		K.button(row, "%d sat" % n, func() -> void:
			if coin_trade(-nn2):
				_show("coin"), RED)
	K.label(body, "Uyarı: fiyat her gün değişir. Mahallede kimse zengin olmadı ama herkes 'bu sefer olacak' diyor.", 13, K.MUTED)

# ------------------------------------------------------------------ Kameralar
func _cctv2() -> void:
	title_lbl.text = "Mahalle Kameraları — canlı"
	var counts: = {}
	var pol: = {}
	for n in main.npcs:
		if not is_instance_valid(n) or not n.is_alive():
			continue
		var z: String = Game.zone_at(n.global_position)
		if z == "":
			continue
		if n is GangMember:
			counts[z] = int(counts.get(z, 0)) + 1
		elif n.role == "polis":
			pol[z] = int(pol.get(z, 0)) + 1
	var g: = K.grid(body, 3, 12)
	var k: = 1
	for z in Game.ZONES:
		var o: String = Game.zones.get(z, Game.START_ZONES.get(z, "cakal"))
		var tag: String = {"biz": "Hırt Ekibi", "cakal": "Çakallar", "kartal": "Kartallar"}.get(o, o)
		var gang: = int(counts.get(z, 0))
		var pc: = K.panel(g, Color(0.05, 0.06, 0.07), 10.0, 8.0, Color(0.9, 0.2, 0.2, 0.5) if gang > 0 else K.LINE)
		var v: = K.vbox(pc, 6)
		var feed: = Control.new()
		feed.custom_minimum_size = Vector2(0, 150)
		v.add_child(feed)
		var ph: = K.photo(_zone_photo(z), Vector2(10, 150), 6.0)
		ph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ph.modulate = Color(0.72, 0.86, 0.78)
		feed.add_child(ph)
		var osd: = Label.new()
		osd.text = "● REC  CAM %02d  %02d:%02d" % [k, int(Game.day_time), int(fmod(Game.day_time, 1.0) * 60.0)]
		osd.add_theme_font_size_override("font_size", 12)
		osd.add_theme_color_override("font_color", Color(1, 0.35, 0.3))
		osd.add_theme_constant_override("outline_size", 4)
		osd.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		osd.position = Vector2(8, 6)
		feed.add_child(osd)
		var top: = K.hbox(v, 6)
		K.label(top, z, 15, Color.WHITE, false)
		K.pill(top, tag, GREEN if o == "biz" else (RED if o == "cakal" else GOLD), 11)
		K.label(v, "Çete: %d kişi  ·  Polis: %d" % [gang, int(pol.get(z, 0))], 13, Color(1, 0.6, 0.55) if gang > 0 else K.MUTED)
		k += 1

# ------------------------------------------------------------------ İşler Paneli
func _biz2() -> void:
	title_lbl.text = "İşler Paneli — Hırt Holding"
	var zi: = _zone_income()
	var ki: int = main.realestate.daily_income() if main.get("realestate") != null else 0
	var ri: int = main.rivals.daily_income() if main.get("rivals") != null else 0
	var bi: int = main.business.daily_income() if main.get("business") != null else 0
	var kredi: = 0
	if typeof(Game.flags.get("kredi", null)) == TYPE_DICTIONARY:
		kredi = int(Game.flags["kredi"].get("gunluk", 0))
	var net: = zi + ki + ri - kredi
	K.hero(body, K.place("cay"), "HIRT HOLDING · " + _today_str(), "Kasa: %s" % _tl(Game.money), "Günlük tahmini gelir %s · gider %s · net %s%s" % [_tl(zi + ki + ri), _tl(kredi), "+" if net >= 0 else "", _tl(net)], GREEN, 210.0)
	_tiles([["Bölge haracı", "%d ₺/gün" % zi, GREEN], ["Mülkler", "%d ₺/gün" % (ki + ri), BLUE], ["İşletmeler", "%d ₺/gün" % bi, Color(0.85, 0.35, 0.1)], ["Kredi", "%d ₺/gün" % kredi, RED]])
	K.section(body, "Uygulamalar")
	var g: = K.grid(body, 4, 12)
	for a in [["isletme", "İşletmelerim", "Dükkânlar, personel, stok", "carsi_firin"], ["ihale", "İhaleler", "Bugünün iş teklifleri", "sanayi"], ["muhasebe", "Muhasebe", "Cüzdan hareketleri", "bakkal"], ["ekip", "Ekip", "Adamların ve primler", "cayhane"]]:
		var v: = K.card_tile(g, K.place(a[3]), a[1], a[2], 110.0)
		var aid: String = a[0]
		K.button(v, "Aç", func() -> void: _show(aid), GREEN)
	var owned_z: PackedStringArray = []
	for z in Game.zones:
		if Game.zones[z] == "biz":
			owned_z.append(z)
	K.section(body, "Bölgelerimiz", "%d bölge" % owned_z.size())
	if owned_z.is_empty():
		K.label(body, "Henüz bölge yok.", 14, K.MUTED)
	else:
		var gz: = K.grid(body, 4, 10)
		for z in owned_z:
			K.card_tile(gz, _zone_photo(z), z, "+90 ₺ / gün haraç", 90.0)
	var props: Array = []
	if main.get("realestate") != null:
		for i in HouseBuilder.SPECS.size():
			if main.realestate.is_owned(i):
				props.append([HouseBuilder.SPECS[i]["ad"], int(HouseBuilder.SPECS[i]["kira"]), K.tex("ev_%s_dis" % HouseBuilder.SPECS[i]["id"])])
	if main.get("rivals") != null:
		for e in load("res://scripts/world/west_district.gd").ESTATES:
			if main.rivals.is_owned(e["id"]):
				props.append([e["ad"], int(e["gelir"]), K.place("bolge_kuzey")])
	K.section(body, "Mülkler", "%d ₺ / gün" % (ki + ri))
	if props.is_empty():
		K.label(body, "Mülk yok. Emlakçı Nihat'tan ya da rakiplerden mülk al.", 14, K.MUTED)
	else:
		var gp: = K.grid(body, 3, 10)
		for p in props:
			K.card_tile(gp, p[2], p[0], "%d ₺ / gün" % p[1], 100.0)
	var inv: Array = Game.flags.get("yatirimlar", [])
	if not inv.is_empty():
		K.section(body, "Süren ihaleler")
		for v2 in inv:
			K.card_row(body, _tender_photo(str(v2["ad"])), str(v2["ad"]), "Sonuç Gün %d" % int(v2["gun"]), "%s yatırıldı." % _tl(int(v2["yatirim"])), Vector2(120, 70), GOLD)
	if kredi > 0:
		K.card_row(body, K.place("galeri"), "Araç kredisi", "günlük %d ₺" % kredi, "Kalan borç: %s" % _tl(int(Game.flags["kredi"]["kalan"])), Vector2(120, 70), RED)

static func _tender_photo(ad: String) -> Texture2D:
	var m: = {"kaldırım": "kose", "Konser": "konser_sahne", "Sanayi": "sanayi", "Pazaryeri": "pazar", "Pisti": "drift_alan", "Düğün": "kiraathane",
		"Hurda": "hurdaci", "Taksi": "dogu_otopark", "Çay Ocağı": "cay", "çay-şeker": "bakkal", "galeri": "galeri", "tavla": "kiraathane"}
	for key in m:
		if ad.contains(key):
			return K.place(m[key])
	return K.place("sanayi")

# ------------------------------------------------------------------ İhaleler
func _tenders2() -> void:
	title_lbl.text = "İhaleler — bugünün iş teklifleri"
	var inv: Array = Game.flags.get("yatirimlar", [])
	var taken: Array = Game.flags.get("ihale_alinan_%d" % Game.day, [])
	K.hero(body, K.place("sanayi"), "İHALE · " + _today_str(), "Bugünün iş teklifleri", "Her ihaleye bir kez girebilirsin. Sonuç ertesi sabah belli olur; risk yüksekse kazanç da yüksektir. Aynı anda en çok 3 ihale (şu an %d)." % inv.size(), GOLD, 190.0)
	var g: = K.grid(body, 2, 14)
	for k in _today_tenders():
		var t: Array = TENDERS[k]
		var need_zone: String = t[4]
		var risk: = int(round((1.0 - float(t[2])) * 100.0))
		var lo: int = int(t[1])
		var pc: = K.panel(g, K.CARD, 14.0, 12.0)
		var v: = K.vbox(pc, 6)
		v.add_child(K.photo(_tender_photo(str(t[0])), Vector2(10, 150), 10.0))
		K.label(v, str(t[0]), 17, Color.WHITE)
		var pr: = K.hbox(v, 6)
		K.pill(pr, "Yatırım %s" % _tl(lo), BLUE, 11)
		K.pill(pr, "Dönüş %d–%d ₺" % [int(t[1] * 1.15), int(t[1] * t[3])], GREEN, 11)
		K.pill(pr, "Risk %%%d" % risk, RED if risk >= 35 else GOLD, 11)
		if need_zone != "":
			K.label(v, "Şart: %s bizim olmalı" % need_zone, 13, K.MUTED)
		var ok_zone: bool = need_zone == "" or Game.zones.get(need_zone, "") == "biz"
		var kk: int = k
		if taken.has(k):
			K.label(v, "✓ Teklif verildi — sonuç yarın", 14, GREEN.lightened(0.3))
		elif not ok_zone:
			K.label(v, "Bu ihaleye girmek için bölge şartı sağlanmıyor.", 13, Color(1, 0.6, 0.5))
		else:
			K.button(v, "Teklif ver (%s)" % _tl(lo), func() -> void:
				if inv.size() >= 3:
					main.hud.show_notify("Aynı anda en çok 3 ihale yürütebilirsin.")
					return
				if not Game.spend(lo, "İhale: %s" % t[0]):
					return
				var rng2: = RandomNumberGenerator.new()
				rng2.seed = Game.day * 97 + kk * 13 + int(Game.money)
				var win: bool = rng2.randf() < float(t[2])
				var back: = int(float(lo) * rng2.randf_range(1.15, float(t[3]))) if win else int(float(lo) * rng2.randf_range(0.0, 0.4))
				inv.append({"ad": t[0], "yatirim": lo, "donus": back, "gun": Game.day + 1})
				Game.flags["yatirimlar"] = inv
				taken.append(kk)
				Game.flags["ihale_alinan_%d" % Game.day] = taken
				main.hud.show_notify("İhaleye girildi. Sonuç yarın sabah.")
				_show("ihale"), GOLD.darkened(0.15))
	K.button(body, "← İşler Paneli", func() -> void: _show("isler"), GREEN, false)

# ------------------------------------------------------------------ Muhasebe
func _ledger2() -> void:
	title_lbl.text = "Muhasebe — cüzdan hareketleri"
	var lg: Array = Game.flags.get("cuzdan", [])
	var inc_today: = 0
	var exp_today: = 0
	var cats: = {}
	var by_day: = {}
	for e in lg:
		var amt: int = int(e[0])
		var dd: int = int(e[2])
		if dd == Game.day:
			if amt > 0:
				inc_today += amt
			else:
				exp_today += -amt
		var key: String = str(e[1]).get_slice(":", 0)
		cats[key] = int(cats.get(key, 0)) + amt
		var bd: Array = by_day.get(dd, [0, 0])
		if amt > 0:
			bd[0] += amt
		else:
			bd[1] += -amt
		by_day[dd] = bd
	_tiles([["Bugün gelir", "+%s" % _tl(inc_today), GREEN], ["Bugün gider", "-%s" % _tl(exp_today), RED], ["Kasa", _tl(Game.money), BLUE]])
	var inc: Array = []
	var exp: Array = []
	var labs: PackedStringArray = []
	for d in range(maxi(1, Game.day - 6), Game.day + 1):
		var bd2: Array = by_day.get(d, [0, 0])
		inc.append(bd2[0])
		exp.append(bd2[1])
		labs.append("Gün %d" % d)
	K.section(body, "Son 7 gün")
	_chart([["Gelir", GREEN, inc], ["Gider", RED, exp]], labs, 160.0)
	var top: Array = cats.keys()
	top.sort_custom(func(a, b): return absi(int(cats[a])) > absi(int(cats[b])))
	if not top.is_empty():
		K.section(body, "Kalem bazında")
		var tot: = 1
		for kk in top.slice(0, 6):
			tot = maxi(tot, absi(int(cats[kk])))
		for kk in top.slice(0, 6):
			var val: int = int(cats[kk])
			_bar(str(kk), float(absi(val)) / float(tot), GREEN if val >= 0 else RED, "%s%s" % ["+" if val >= 0 else "-", _tl(absi(val))])
	K.section(body, "Hareketler")
	var tbl: = K.panel(body, K.CARD, 12.0, 10.0)
	var tv: = K.vbox(tbl, 2)
	var n: = 0
	for i in range(lg.size() - 1, -1, -1):
		var e2: Array = lg[i]
		var amt2: int = int(e2[0])
		var hh: = float(e2[3])
		var row: = K.hbox(tv, 12)
		var dl: = K.label(row, "Gün %d  %02d:%02d" % [int(e2[2]), int(hh), int(fmod(hh, 1.0) * 60.0)], 13, K.MUTED, false)
		dl.custom_minimum_size.x = 120
		K.label(row, str(e2[1]), 14, K.INK)
		var al: = K.label(row, "%s%s" % ["+" if amt2 >= 0 else "-", _tl(absi(amt2))], 14, GREEN.lightened(0.3) if amt2 >= 0 else Color(1, 0.55, 0.5), false)
		al.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		al.custom_minimum_size.x = 120
		n += 1
		if n >= 20:
			break
	if n == 0:
		K.label(tv, "Henüz hareket yok.", 14, K.MUTED)
	K.button(body, "← İşler Paneli", func() -> void: _show("isler"), GREEN, false)

# ------------------------------------------------------------------ Ekip
func _crew2() -> void:
	title_lbl.text = "Ekip — adamların"
	var crew: Array = main.crew_members()
	K.hero(body, K.place("cayhane"), "EKİP · %d / 3" % crew.size(), "Adamların", "Günlük ekip gideri: ortalama %d ₺ (yemek, benzin, telefon)." % (40 * crew.size()), Color(0.6, 0.15, 0.2), 170.0)
	if crew.is_empty():
		K.card_row(body, K.portrait_for("Kara Cemil"), "Yanında adam yok", "Kara Cemil", "Kara Cemil'le konuş ya da ıslıkla çağır; ekibin burada listelenir.", Vector2(90, 90), RED)
	else:
		var g: = K.grid(body, 3, 12)
		for n in crew:
			var hp: = int(n.health) if n.get("health") != null else 100
			var pc: = K.panel(g, K.CARD, 14.0, 14.0)
			var v: = K.vbox(pc, 6)
			var av: = K.avatar(K.portrait_for(str(n.npc_name)), 96.0)
			av.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			v.add_child(av)
			var nl: = K.label(v, str(n.npc_name), 18, Color.WHITE)
			nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			var bar: = ProgressBar.new()
			bar.value = hp
			bar.show_percentage = false
			bar.custom_minimum_size = Vector2(0, 8)
			v.add_child(bar)
			var il: = K.label(v, "Can %d  ·  %s" % [hp, "silahlı" if str(n.get("crew_gun")) != "" else "silahsız"], 13, K.MUTED)
			il.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var cost: = 100 * crew.size()
		K.button(body, "Ekibe prim dağıt (%d ₺) — moral ve sokak ünü" % cost, func() -> void:
			if int(Game.flags.get("prim_gun", -1)) == Game.day:
				main.hud.show_notify("Bugün prim zaten dağıtıldı.")
				return
			if Game.spend(cost, "Ekip primi"):
				Game.flags["prim_gun"] = Game.day
				Game.change_rep(1, 2)
				main.hud.show_notify("Prim dağıtıldı. Adamların keyifli.")
				_show("ekip"), Color(0.6, 0.15, 0.2))
	K.button(body, "← İşler Paneli", func() -> void: _show("isler"), GREEN, false)

# ------------------------------------------------------------------ Not Defteri
func _notes2() -> void:
	title_lbl.text = "Not Defteri — notlar.txt"
	var pc: = K.panel(body, Color(0.98, 0.95, 0.82), 12.0, 18.0, Color(0, 0, 0, 0.1))
	var v: = K.vbox(pc, 6)
	K.label(v, "Notlarım · " + _today_str(), 15, Color(0.35, 0.28, 0.12))
	var te: = TextEdit.new()
	te.custom_minimum_size = Vector2(0, 420)
	te.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	te.text = str(Game.flags.get("pc_notlar", "Kira günü: annemi ara.\nRüstem'e borç: yok.\nÇakallar parkta toplanıyor, dikkat.\n"))
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	te.add_theme_color_override("font_color", Color(0.15, 0.13, 0.1))
	te.add_theme_color_override("caret_color", Color(0.2, 0.2, 0.2))
	te.add_theme_font_size_override("font_size", 17)
	var ts: = StyleBoxFlat.new()
	ts.bg_color = Color(1, 0.98, 0.88)
	ts.content_margin_left = 12
	ts.content_margin_top = 8
	te.add_theme_stylebox_override("normal", ts)
	te.add_theme_stylebox_override("focus", ts)
	te.text_changed.connect(func() -> void: Game.flags["pc_notlar"] = te.text)
	v.add_child(te)
	K.label(v, "Yazdıkların oyunla birlikte kaydedilir.", 12, Color(0.45, 0.4, 0.3))
