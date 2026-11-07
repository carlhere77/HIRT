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
const BIZ_APPS: = [["isler", "İşler Paneli", Color(0.15, 0.45, 0.3)], ["ihale", "İhaleler", Color(0.6, 0.35, 0.1)],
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
const DARK_ITEMS: = [["tabanca", 1.15], ["altipatlar", 1.15], ["pompali", 1.1], ["tarama", 1.05], ["mermi_9", 1.3], ["mermi_38", 1.3], ["fisek_12", 1.3]]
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

func _ready() -> void :
	layer = 34
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	win = Panel.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.03, 0.035)
	sb.set_corner_radius_all(10)
	sb.set_border_width_all(14)
	sb.border_color = Color(0.09, 0.09, 0.1)
	sb.shadow_color = Color(0, 0, 0, 0.6)
	sb.shadow_size = 22
	win.add_theme_stylebox_override("panel", sb)
	root.add_child(win)
	desk = Control.new()
	desk.clip_contents = true
	win.add_child(desk)
	var bg: = TextureRect.new()
	var g: = Gradient.new()
	g.set_color(0, Color(0.05, 0.22, 0.32))
	g.set_color(1, Color(0.02, 0.06, 0.12))
	var gt: = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(1, 1)
	bg.texture = gt
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	desk.add_child(bg)

	sky = Control.new()
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.draw.connect(_draw_sky)
	desk.add_child(sky)
	var logo: = Label.new()
	logo.text = "HIRT OS"
	logo.add_theme_font_size_override("font_size", 64)
	logo.add_theme_color_override("font_color", Color(1, 1, 1, 0.08))
	logo.set_anchors_preset(Control.PRESET_CENTER)
	logo.position = Vector2(-90, -120)
	desk.add_child(logo)

	icons_box = GridContainer.new()
	icons_box.columns = 2
	icons_box.position = Vector2(14, 12)
	icons_box.add_theme_constant_override("h_separation", 6)
	icons_box.add_theme_constant_override("v_separation", 4)
	desk.add_child(icons_box)
	_rebuild_icons()

	appwin = Panel.new()
	var ws: = StyleBoxFlat.new()
	ws.bg_color = Color(0.07, 0.08, 0.1, 0.97)
	ws.set_corner_radius_all(8)
	ws.set_border_width_all(1)
	ws.border_color = Color(1, 1, 1, 0.12)
	ws.shadow_color = Color(0, 0, 0, 0.5)
	ws.shadow_size = 14
	appwin.add_theme_stylebox_override("panel", ws)
	desk.add_child(appwin)
	var tb: = ColorRect.new()
	tb.color = Color(0.13, 0.15, 0.2)
	tb.anchor_right = 1
	tb.offset_bottom = 34
	appwin.add_child(tb)
	win_icon = IconArt.make("haber", Color(0.3, 0.3, 0.35), 24.0, 6.0)
	win_icon.position = Vector2(8, 5)
	appwin.add_child(win_icon)
	title_lbl = Label.new()
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.position = Vector2(40, 7)
	appwin.add_child(title_lbl)
	var xb: = Button.new()
	xb.text = "✕"
	xb.anchor_left = 1
	xb.anchor_right = 1
	xb.offset_left = -40
	xb.offset_right = -4
	xb.offset_top = 3
	xb.offset_bottom = 31
	xb.focus_mode = Control.FOCUS_NONE
	xb.pressed.connect( func(): _show(""))
	appwin.add_child(xb)
	var sc: = ScrollContainer.new()
	sc.anchor_right = 1
	sc.anchor_bottom = 1
	sc.offset_left = 14
	sc.offset_top = 42
	sc.offset_right = -14
	sc.offset_bottom = -10
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	appwin.add_child(sc)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	sc.add_child(body)

	var bar: = ColorRect.new()
	bar.color = Color(0.02, 0.02, 0.03, 0.94)
	bar.anchor_left = 0
	bar.anchor_right = 1
	bar.anchor_top = 1
	bar.anchor_bottom = 1
	bar.offset_top = -34
	desk.add_child(bar)
	var sb2: = Button.new()
	sb2.text = " HIRT  ⏻ Kalk"
	sb2.add_theme_font_size_override("font_size", 14)
	sb2.anchor_top = 1
	sb2.anchor_bottom = 1
	sb2.offset_top = -31
	sb2.offset_bottom = -3
	sb2.offset_left = 4
	sb2.offset_right = 118
	sb2.focus_mode = Control.FOCUS_NONE
	sb2.pressed.connect( func(): stand())
	desk.add_child(sb2)
	tab_lbl = Label.new()
	tab_lbl.add_theme_font_size_override("font_size", 14)
	tab_lbl.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	tab_lbl.anchor_top = 1
	tab_lbl.anchor_bottom = 1
	tab_lbl.offset_top = -27
	tab_lbl.offset_left = 132
	desk.add_child(tab_lbl)
	task_lbl = Label.new()
	task_lbl.add_theme_font_size_override("font_size", 14)
	task_lbl.anchor_left = 0
	task_lbl.anchor_right = 1
	task_lbl.anchor_top = 1
	task_lbl.anchor_bottom = 1
	task_lbl.offset_top = -28
	task_lbl.offset_left = 12
	task_lbl.offset_right = -12
	task_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	desk.add_child(task_lbl)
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
	icons_box.columns = 3
	for ap in list:
		var id: String = ap[0]
		var b: = Button.new()
		b.custom_minimum_size = Vector2(66, 68)
		b.flat = true
		var vb: = VBoxContainer.new()
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.add_child(vb)
		var ic: = IconArt.make(id, ap[2], 38.0, 10.0)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		vb.add_child(ic)
		var nl: = Label.new()
		nl.text = ap[1]
		nl.add_theme_font_size_override("font_size", 10)
		nl.clip_text = true
		nl.custom_minimum_size = Vector2(66, 0)
		nl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
		nl.add_theme_constant_override("outline_size", 4)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(nl)
		b.pressed.connect( func():
			Sfx.play("click", -12.0, 1.3)
			_show(id))
		icons_box.add_child(b)

static func installed(id: String) -> bool:
	return (Game.flags.get("pc_apps", []) as Array).has(id)

func setup(m: Node) -> void :
	main = m

func is_open() -> bool:
	return active

func _layout() -> void :
	var vs: Vector2 = root.get_viewport_rect().size
	var w: = minf(vs.x * 0.74, 1100.0)
	var h: = minf(vs.y * 0.74, 660.0)
	win.position = Vector2((vs.x - w) * 0.5, (vs.y - h) * 0.42)
	win.size = Vector2(w, h)
	desk.position = Vector2(14, 14)
	desk.size = Vector2(w - 28, h - 28)
	var ix: float = 236.0
	appwin.position = Vector2(ix, 14)
	appwin.size = Vector2(desk.size.x - ix - 14, desk.size.y - 62)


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
	task_lbl.text = "%s  ·  Bakiye %d ₺  ·  %s  %02d:%02d" % ["Wi-Fi ▮▮▮", Game.money, "Gün %d" % Game.day, int(t), int(fmod(t, 1.0) * 60.0)]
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
	s.set_corner_radius_all(8)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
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
	b.add_theme_font_size_override("font_size", 16)
	b.custom_minimum_size = Vector2(0, 38)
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
	tab_lbl.text = "▣ Masaüstü" if app == "" else "▣ " + _app_name(app)
	if app != "":
		win_icon.icon_id = app
		win_icon.base = _app_col(app)
		win_icon.queue_redraw()
	match app:
		"": _desktop()
		"haber": _news()
		"forum": _forum()
		"eposta": _mail()
		"market": _market()
		"yilan": _snake_app()
		"muzik": _music()
		"tv": _tv_app()
		"hava": _weather()
		"not": _notes()
		"mayin": _mines_app()
		"store": _store()
		"vpn": _vpn_app()
		"darkweb": _darkweb()
		"cmd": _cmd_app()
		"emlakci":
			if DemoGate.enabled():
				_text(DemoGate.message("Emlakçı Nihat"), 24)
			else:
				_emlak_app()
		"coin": _coin_app()
		"cctv": _cctv_app()
		"isler": _biz_dashboard()
		"ihale": _tenders()
		"muhasebe": _ledger()
		"ekip": _crew_app()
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


func _draw_sky() -> void :
	var sz: = sky.size
	var t: float = Game.day_time
	var night: = t < 6.5 or t > 19.5
	var r: = RandomNumberGenerator.new()
	r.seed = 4321
	if night:
		for k in 70:
			sky.draw_circle(Vector2(r.randf() * sz.x, r.randf() * sz.y * 0.55), r.randf_range(0.6, 1.6), Color(1, 1, 1, r.randf_range(0.3, 0.9)))
		sky.draw_circle(Vector2(sz.x * 0.82, sz.y * 0.18), 26, Color(0.95, 0.95, 0.85, 0.9))
		sky.draw_circle(Vector2(sz.x * 0.82 + 10, sz.y * 0.18 - 6), 24, Color(0.05, 0.12, 0.2))
	else:
		sky.draw_circle(Vector2(sz.x * 0.8, sz.y * 0.2), 34, Color(1, 0.85, 0.4, 0.85))
		for k in 5:
			var cx: = r.randf_range(0.1, 0.7) * sz.x
			var cy: = r.randf_range(0.08, 0.3) * sz.y
			for j in 4:
				sky.draw_circle(Vector2(cx + j * 22, cy + sin(j) * 6), 18 + j % 2 * 6, Color(1, 1, 1, 0.16))
	var x: = 0.0
	while x < sz.x:
		var bw: = r.randf_range(40, 90)
		var bh: = r.randf_range(0.18, 0.45) * sz.y
		var by: = sz.y - 34 - bh
		sky.draw_rect(Rect2(x, by, bw - 4, bh), Color(0.03, 0.05, 0.09, 0.92))
		var wy: = by + 8.0
		while wy < sz.y - 44:
			var wx: = x + 6.0
			while wx < x + bw - 14:
				if r.randf() < (0.45 if night else 0.12):
					sky.draw_rect(Rect2(wx, wy, 6, 8), Color(1, 0.8, 0.4, 0.75))
				wx += 12
			wy += 14
		x += bw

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
		var tag: String = {"biz": "Bizim", "cakal": "Çakallar", "kartal": "Kartallar"}.get(o, o)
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
	if kredi > 0:
		_box("ARAÇ KREDİSİ: kalan %d ₺, günlük %d ₺" % [int(Game.flags["kredi"]["kalan"]), kredi], 14, Color(0.6, 0.15, 0.15, 0.2))
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)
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
	["Hurda metal ihracatı (Hurdacı Rıza ile)", 1500, 0.5, 1.9, ""],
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
