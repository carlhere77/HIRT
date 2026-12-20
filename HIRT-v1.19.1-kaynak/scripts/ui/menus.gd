class_name Menus
extends CanvasLayer



signal request(action: String, arg: Variant)

const ACCENT: = Color(1.0, 0.78, 0.25)
const VERSION: = "v1.19.1 • Windows"
const VERSION_MOBIL: = "v1.16.0 • Mobil"
const TIPS: = [
	"Kılık değiştirmek (giyim mağazası ya da berber) aranma seviyeni bir yıldız düşürür.", 
	"Evin güvenli bölgedir; polis seni orada daha çabuk unutur.", 
	"Sanayi Sitesi'ndeki Usta Kemal, polis yakında değilse aracını boyayıp aranmanı sıfırlar.", 
	"Her görevi bırakabilirsin. Her işin şiddetle bitmesi gerekmez.", 
	"Mahalle itibarın yüksekse insanlar seni dinler; Selim de borcunu öder.", 
	"Çay ocağında çay içmek hem dayanıklılık verir hem de mahallede gönül kazandırır.", 
	"Arabayı kimse görmeden alırsan polis peşine düşmez.", 
]

var mode: = "hidden"
var screen: = "root"
var root: Control
var backdrop: ColorRect
var side_shade: TextureRect
var container: Control
var fade: ColorRect
var fade_lbl: Label
var confirm_layer: Control
var _capture_action: = ""
var _capture_btn: Button
var _rng: = RandomNumberGenerator.new()

func _ready() -> void :
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	backdrop = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.02, 0.04, 0.6)
	root.add_child(backdrop)
	side_shade = TextureRect.new()
	var g: = Gradient.new()
	g.set_color(0, Color(0.02, 0.02, 0.04, 0.92))
	g.set_color(1, Color(0.02, 0.02, 0.04, 0.0))
	var gt: = GradientTexture2D.new()
	gt.gradient = g
	gt.width = 256
	gt.height = 4
	side_shade.texture = gt
	side_shade.stretch_mode = TextureRect.STRETCH_SCALE
	side_shade.anchor_bottom = 1.0
	side_shade.offset_right = 900
	side_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(side_shade)
	container = Control.new()
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(container)
	confirm_layer = Control.new()
	confirm_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_layer.visible = false
	root.add_child(confirm_layer)
	fade = ColorRect.new()
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.color = Color(0, 0, 0, 0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)
	fade_lbl = Label.new()
	fade_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fade_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fade_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fade_lbl.add_theme_font_size_override("font_size", 24)
	fade_lbl.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	fade_lbl.modulate.a = 0.0
	fade.add_child(fade_lbl)
	root.visible = false

func is_open() -> bool:
	return root.visible


func show_notice(text: String) -> void :
	var l: = _lbl(root, text, 18, Color(1, 0.9, 0.6))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HUD.place(l, 0.5, 1.0, -420, -90, 840, 50)
	var tw: = l.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_interval(7.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(l.queue_free)


func _clear() -> void :
	for c in container.get_children():
		container.remove_child(c)
		c.queue_free()

func _lbl(parent: Node, text: String, size: int, col: Color = Color.WHITE) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 4)
	parent.add_child(l)
	return l

func _menu_btn(parent: Node, text: String, cb: Callable, enabled: bool = true, size: int = 30) -> Button:
	var b: = Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", size)
	b.custom_minimum_size = Vector2(380, size + 26)
	b.disabled = not enabled
	var n: = StyleBoxFlat.new()
	n.bg_color = Color(0, 0, 0, 0)
	n.content_margin_left = 18
	var h: = StyleBoxFlat.new()
	h.bg_color = Color(1, 0.78, 0.25, 0.14)
	h.border_color = ACCENT
	h.border_width_left = 5
	h.content_margin_left = 26
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("focus", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("disabled", n)
	b.add_theme_color_override("font_color", Color(0.92, 0.92, 0.94))
	b.add_theme_color_override("font_hover_color", ACCENT)
	b.add_theme_color_override("font_focus_color", ACCENT)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.28))
	b.mouse_entered.connect( func():
		if not b.disabled:
			Sfx.ui_hover()
			HUD.safe_focus(b))
	b.pressed.connect( func():
		Sfx.ui_click()
		cb.call())
	parent.add_child(b)
	return b

func _small_btn(parent: Node, text: String, cb: Callable, minw: float = 160) -> Button:
	var b: = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(minw, 44)
	b.add_theme_font_size_override("font_size", 19)
	b.mouse_entered.connect( func():
		Sfx.ui_hover()
		if not b.disabled:
			HUD.safe_focus(b))
	b.pressed.connect( func():
		Sfx.ui_click()
		cb.call())
	parent.add_child(b)
	return b

func _panel(w: float, h: float) -> VBoxContainer:
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", HUD.panel_style(0.94))
	container.add_child(p)
	HUD.place(p, 0.5, 0.5, - w * 0.5, - h * 0.5, w, h)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	return v

func _focus_first(parent: Node) -> void :
	for c in parent.get_children():
		if c is Button and not c.disabled:
			HUD.safe_focus.call_deferred(c)
			return
		if c.get_child_count() > 0:
			for cc in c.get_children():
				if cc is Button and not cc.disabled:
					HUD.safe_focus.call_deferred(cc)
					return


func show_main() -> void :
	mode = "main"
	root.visible = true
	backdrop.visible = false
	side_shade.visible = true
	_show_root()

func show_pause() -> void :
	mode = "pause"
	root.visible = true
	backdrop.visible = true
	side_shade.visible = true
	get_tree().paused = true
	_show_root()

func hide_all() -> void :
	mode = "hidden"
	root.visible = false
	confirm_layer.visible = false
	_capture_action = ""

func _show_root() -> void :
	screen = "root"
	_clear()
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	container.add_child(v)
	HUD.place(v, 0.0, 0.5, 90, -300, 520, 600)
	if mode == "main":
		_lbl(v, "HIRT", 120, ACCENT)
		var sub: = _lbl(v, "MAHALLENİN HÂKİMİ", 30, Color(0.95, 0.95, 0.95))
		sub.add_theme_constant_override("outline_size", 6)
		var sp: = Control.new()
		sp.custom_minimum_size = Vector2(0, 24)
		v.add_child(sp)
		var latest: = Game.latest_slot()
		var cont_text: = "Devam Et"
		if latest >= 0:
			var info: = Game.slot_info(latest)
			cont_text = "Devam Et   (Gün %d, %s)" % [int(info.get("day", 1)), str(info.get("title", ""))]
		_menu_btn(v, cont_text, func(): _go("continue", latest), latest >= 0)
		_menu_btn(v, "Yeni Oyun", _new_game)
		_menu_btn(v, "Oyun Yükle", func(): _show_slots(false), latest >= 0)

		var ob: = _menu_btn(v, "Online", func(): pass, false)
		ob.tooltip_text = "Online mod çok yakında!"
		ob.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN
		var badge: = PanelContainer.new()
		var bs: = StyleBoxFlat.new()
		bs.bg_color = Color(0.9, 0.18, 0.2, 0.92)
		bs.set_corner_radius_all(8)
		bs.content_margin_left = 10
		bs.content_margin_right = 10
		bs.content_margin_top = 2
		bs.content_margin_bottom = 2
		badge.add_theme_stylebox_override("panel", bs)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bl: = Label.new()
		bl.text = "ÇOK YAKINDA"
		bl.add_theme_font_size_override("font_size", 16)
		bl.add_theme_color_override("font_color", Color(1, 1, 1))
		badge.add_child(bl)
		ob.add_child(badge)
		var tw: float = ob.get_theme_font("font").get_string_size(tr(ob.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		badge.position = Vector2(18.0 + tw + 18.0, (ob.custom_minimum_size.y - 26) * 0.5)
		var fb: = _menu_btn(v, "Arkadaşlarınla Oyna", _show_lobi_giris, true)
		fb.tooltip_text = "Oda kur ya da arkadaşının odasına katıl (2-4 kişi)"
		var badge2: = badge.duplicate()
		(badge2.get_child(0) as Label).text = "YENİ"
		var bs2: = bs.duplicate()
		bs2.bg_color = Color(0.2, 0.7, 0.3, 0.95)
		badge2.add_theme_stylebox_override("panel", bs2)
		fb.add_child(badge2)
		badge2.reset_size()
		badge2.call_deferred("reset_size")
		var tw2: float = fb.get_theme_font("font").get_string_size(tr(fb.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		badge2.position = Vector2(18.0 + tw2 + 18.0, (fb.custom_minimum_size.y - 26) * 0.5)
		_menu_btn(v, "Ayarlar", _show_settings)
		_menu_btn(v, "Kontroller", _show_controls)

		var lb: = _menu_btn(v, "🌐  " + _lang_label(), func():
			Settings.set_v("language", I18n.LANGS[(I18n.LANGS.find(I18n.lang) + 1) % I18n.LANGS.size()])
			Settings.save()
			_show_root(), true, 24)
		lb.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_menu_btn(v, "Masaüstüne Çık", func(): _confirm("Oyundan çıkmak istediğine emin misin?", func(): request.emit("quit", null)))
		var ver: = _lbl(container, (VERSION_MOBIL if OS.has_feature("mobil") else VERSION) + (" • DEMO" if DemoGate.enabled() else ""), 16, Color(1, 1, 1, 0.45))
		HUD.place(ver, 1.0, 1.0, -260, -36, 240, 24)
		ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	else:
		_lbl(v, "DURAKLATILDI", 56, ACCENT)
		_lbl(v, Game.time_string() + "   •   " + Game.rep_title() + "   •   " + Game.slot_name(Game.current_slot), 20, Color(0.85, 0.85, 0.9))
		var sp2: = Control.new()
		sp2.custom_minimum_size = Vector2(0, 18)
		v.add_child(sp2)
		_menu_btn(v, "Devam Et", func(): request.emit("resume", null))
		var reason: = _save_block_reason()
		var save_btn: = _menu_btn(v, "Oyunu Kaydet" + ("" if reason == "" else "   (" + reason + ")"), func(): _show_slots(true), reason == "")
		save_btn.tooltip_text = reason
		_menu_btn(v, "Oyun Yükle", func(): _show_slots(false), Game.has_save())
		_menu_btn(v, "Ayarlar", _show_settings)
		_menu_btn(v, "Kontroller", _show_controls)
		_menu_btn(v, "Ana Menüye Dön", func(): _confirm("Ana menüye dönülsün mü?\nKaydedilmemiş ilerleme kaybolur.", func(): request.emit("main_menu", null)))
		_menu_btn(v, "Masaüstüne Çık", func(): _confirm("Oyundan çıkılsın mı?\nKaydedilmemiş ilerleme kaybolur.", func(): request.emit("quit", null)))
	_focus_first(v)

var save_blocker: Callable
func _save_block_reason() -> String:
	return save_blocker.call() if save_blocker.is_valid() else ""

func _new_game() -> void :
	if Game.has_save():
		_confirm("Yeni bir oyun başlatılsın mı?\nKayıtların silinmez; yeni oyunu istediğin yuvaya kaydedebilirsin.", func(): _go("new_game", null))
	else:
		_go("new_game", null)

func _go(action: String, arg: Variant) -> void :
	request.emit(action, arg)

func back() -> void :
	if confirm_layer.visible:
		confirm_layer.visible = false
		return
	if screen == "settings":
		Settings.save()
	if screen == "lobi":
		MP.ayril()
		_show_lobi_giris()
		return
	if screen == "lobi_giris":
		MP.kesif_durdur()
	if screen != "root":
		_show_root()
	elif mode == "pause":
		request.emit("resume", null)


func _confirm(text: String, yes: Callable) -> void :
	for c in confirm_layer.get_children():
		c.queue_free()
	var dim: = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_layer.add_child(dim)
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", HUD.panel_style(0.97))
	confirm_layer.add_child(p)
	HUD.place(p, 0.5, 0.5, -260, -110, 520, 0)
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	p.add_child(v)
	var l: = _lbl(v, text, 22)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(470, 0)
	var h: = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 20)
	v.add_child(h)
	var yes_btn: = _small_btn(h, "Evet", func():
		confirm_layer.visible = false
		yes.call())
	_small_btn(h, "Hayır", func(): confirm_layer.visible = false)
	confirm_layer.visible = true
	HUD.safe_focus.call_deferred(yes_btn)


## Tek düğmeli bilgi penceresi ("Tamam").
func _confirm_info(text: String) -> void :
	for c in confirm_layer.get_children():
		c.queue_free()
	var dim: = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_layer.add_child(dim)
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", HUD.panel_style(0.97))
	confirm_layer.add_child(p)
	HUD.place(p, 0.5, 0.5, -260, -110, 520, 0)
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	p.add_child(v)
	var l: = _lbl(v, text, 22)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(470, 0)
	var h: = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	var ok: = _small_btn(h, "Tamam", func(): confirm_layer.visible = false)
	confirm_layer.visible = true
	HUD.safe_focus.call_deferred(ok)

func _show_slots(saving: bool) -> void :
	screen = "slots"
	_clear()
	var v: = _panel(760, 560)
	_lbl(v, "Oyunu Kaydet" if saving else "Oyun Yükle", 36, ACCENT)
	var first: = 1 if saving else 0
	for slot in range(first, Game.SLOT_COUNT):
		var info: = Game.slot_info(slot)
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		v.add_child(h)
		var desc: = "— Boş —"
		if not info.is_empty():
			desc = "Gün %d  %02d:%02d   •   %d ₺   •   %s\n%s" % [int(info.get("day", 1)), int(info.get("day_time", 8.0)), 
				int(fmod(float(info.get("day_time", 8.0)), 1.0) * 60.0), int(info.get("money", 0)), str(info.get("title", "")), 
				str(info.get("saved_text", "")).replace("T", "  ")]
		var b: = Button.new()
		b.text = "%s\n%s" % [Game.slot_name(slot), desc]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(560, 84)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 19)
		b.disabled = ( not saving and info.is_empty())
		b.mouse_entered.connect(Sfx.ui_hover)
		var s: = slot
		b.pressed.connect( func():
			Sfx.ui_click()
			if saving:
				if info.is_empty():
					request.emit("save", s)
					_show_slots(true)
				else:
					_confirm("%s üzerine yazılsın mı?" % Game.slot_name(s), func():
						request.emit("save", s)
						_show_slots(true))
			else:
				var go: = func(): request.emit("load", s)
				if mode == "pause":
					_confirm("Kayıt yüklensin mi?\nKaydedilmemiş ilerleme kaybolur.", go)
				else:
					go.call())
		h.add_child(b)
		if not info.is_empty():
			var del: = _small_btn(h, "Sil", func():
				_confirm("%s kalıcı olarak silinsin mi?" % Game.slot_name(s), func():
					Game.delete_slot(s)
					_show_slots(saving)), 90)
			del.custom_minimum_size.y = 84
	var sp: = Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	_small_btn(v, "Geri", back)
	_focus_first(v)


func _show_controls() -> void :
	screen = "controls"
	_clear()
	var v: = _panel(860, 700)
	_lbl(v, "Kontroller", 28, ACCENT)
	var grid: = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", 1)
	v.add_child(grid)
	for hdr in ["Eylem", "Klavye / Fare", "Oyun Kolu"]:
		_lbl(grid, hdr, 20, ACCENT)
	var pad: = {"move_forward": "Sol çubuk", "move_back": "Sol çubuk", "move_left": "Sol çubuk", "move_right": "Sol çubuk", 
		"run": "B / L3", "jump": "A", "brake": "A", "interact": "X", "vehicle": "Y", "horn": "R3", "camera_mode": "Back", "relations": "—", 
		"attack": "RB", "block": "LB", "crouch": "D-Pad aşağı", "whistle": "D-Pad yukarı", "inventory": "D-Pad sağ", "phone": "D-Pad sol"}
	for a in Settings.REBINDABLE:
		_lbl(grid, Settings.REBINDABLE[a], 15)
		_lbl(grid, Settings.key_name(a), 15, Color(0.9, 0.9, 1))
		_lbl(grid, pad.get(a, "—"), 15, Color(0.8, 0.8, 0.85))
	for row in [["Yumruk kombosu (sol-sağ-sol-sağ)", "Vur'a art arda dokun", "RB art arda"], ["Ağır savurma", "Vur'u basılı tut", "RB basılı"], 
			["Gövdeye yumruk", "Çömel + vur", "D-Pad aşağı + RB"], ["Karşı vuruş", "Bloktan hemen sonra vur", "LB → RB"], 
			["Kamera", "Fare", "Sağ çubuk"], ["Yakınlaştır", "Fare tekerleği", "—"], ["Menü", "Esc", "Start"], 
			["Diyalog seçimi", "Fare / 1-9", "D-Pad + A"], ["Tam ekran / FPS sayacı", "F11 / F3", "—"], ["Ekran görüntüsü", "F12", "—"]]:
		_lbl(grid, row[0], 15)
		_lbl(grid, row[1], 15, Color(0.9, 0.9, 1))
		_lbl(grid, row[2], 15, Color(0.8, 0.8, 0.85))
	var tip: = _lbl(v, "Tuşları değiştirmek için: Ayarlar → Kontroller", 17, Color(1, 1, 1, 0.6))
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var sp: = Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	_small_btn(v, "Geri", back)
	_focus_first(v)


func _show_credits() -> void :
	screen = "credits"
	_clear()
	var v: = _panel(700, 520)
	_lbl(v, "Yapımcılar", 36, ACCENT)
	var t: = _lbl(v, "HIRT: Mahallenin Hâkimi\n\nOyun tasarımı, programlama, prosedürel grafik ve ses:\nClaude (Anthropic) ile birlikte geliştirildi\n\nTüm karakterler, mekânlar ve olaylar kurgusaldır.\nGerçek kişi ve işletmelerle benzerlik tesadüftür.\n\nMüzik: Hicaz makamında, koddan sentezlenmiş saz ve darbuka.\n\nYıldırım Konsept araç modeli: \"Car Concept\" — Eric Chadwick, Darmstadt Graphics Group (Khronos glTF örnekleri), CC BY 4.0; oyun için uyarlandı.\n\nGömülü tarayıcı: Godot CEF — Delton Ding (MIT) ve Chromium Embedded Framework (BSD). YouTube içerikleri resmî YouTube oynatıcısıyla oynatılır; YouTube, Google LLC'nin markasıdır.", 20)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(650, 0)
	var sp: = Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	_small_btn(v, "Geri", back)
	_focus_first(v)


var _tab_index: = 0

func _show_settings() -> void :
	screen = "settings"
	_clear()
	var v: = _panel(940, 640)
	_lbl(v, "Ayarlar", 36, ACCENT)
	var tabs: = TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_theme_font_size_override("font_size", 20)
	v.add_child(tabs)


	var builders: = [_tab_display, _tab_audio, _tab_controls, _tab_game]
	var names: = ["Görüntü", "Ses", "Kontroller", "Oyun"]
	_tab_index = clampi(_tab_index, 0, builders.size() - 1)
	for i in builders.size():

		var holder: = MarginContainer.new()
		holder.name = names[i]
		tabs.add_child(holder)
		if i == _tab_index:
			holder.add_child((builders[i] as Callable).call())
		else:
			holder.set_meta("lazy", i)
	tabs.current_tab = _tab_index
	tabs.tab_changed.connect( func(i):
		_tab_index = i
		Sfx.ui_click()
		var h2: Control = tabs.get_child(i)
		if h2 != null and h2.has_meta("lazy"):
			h2.remove_meta("lazy")
			h2.add_child((builders[i] as Callable).call()))
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	v.add_child(h)
	_small_btn(h, "Geri", back)
	var sp: = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sp)
	_small_btn(h, "Varsayılana Dön", func(): _confirm("Tüm ayarlar varsayılana dönsün mü?", func():
		Settings.reset_to_defaults()
		_show_settings()), 220)

func _tab(name: String) -> VBoxContainer:
	var sc: = ScrollContainer.new()
	sc.name = name
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v: = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	sc.add_child(v)
	return v

func _row(parent: Node, text: String, ctrl: Control) -> void :
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	parent.add_child(h)
	var l: = _lbl(h, text, 19)
	l.custom_minimum_size = Vector2(330, 0)
	ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(ctrl)


func _hover_focus(c: Control) -> void :
	c.mouse_entered.connect( func():
		if c.focus_mode != Control.FOCUS_NONE:
			HUD.safe_focus(c))

func _opt(items: Array, key: String) -> OptionButton:
	var o: = OptionButton.new()
	_hover_focus(o)
	for it in items:
		o.add_item(str(it))
	o.selected = clampi(int(Settings.get_v(key)), 0, items.size() - 1)
	o.add_theme_font_size_override("font_size", 18)
	o.item_selected.connect( func(i):
		Sfx.ui_click()
		if key in HEAVY_KEYS:
			_heavy_apply(key, i)
		else:
			Settings.set_v(key, i))
	return o

func _check(key: String) -> CheckButton:
	var c: = CheckButton.new()
	_hover_focus(c)
	c.button_pressed = bool(Settings.get_v(key))
	c.toggled.connect( func(on):
		Sfx.ui_click()
		if key in HEAVY_KEYS:
			_heavy_apply(key, on)
		else:
			Settings.set_v(key, on))
	return c

func _slider(key: String, mn: float, mx: float, stp: float, fmt: Callable) -> HBoxContainer:
	var h: = HBoxContainer.new()
	var s: = HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = stp
	s.value = float(Settings.get_v(key))
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.scrollable = false
	s.custom_minimum_size = Vector2(0, 28)
	_hover_focus(s)
	var l: = Label.new()
	l.custom_minimum_size = Vector2(80, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.add_theme_font_size_override("font_size", 18)
	l.text = fmt.call(s.value)
	s.value_changed.connect( func(val):
		l.text = fmt.call(val)

		Settings.set_v(key, val, false)
		_schedule_apply())
	h.add_child(s)
	h.add_child(l)
	return h

func _lang_label() -> String:
	return "Dil / Language: " + I18n.LANG_NAMES[maxi(0, I18n.LANGS.find(I18n.lang))] + "  ▸"

func _pct(v: float) -> String:
	return "%d%%" % int(round(v * 100.0))

func _tab_display() -> Control:
	var v: = _tab("Görüntü")
	_row(v, "Ekran modu", _opt(Settings.WINDOW_MODES, "window_mode"))
	var res_names: Array = []
	for r in Settings.RESOLUTIONS:
		res_names.append("%d × %d" % [r.x, r.y])
	var res: = _opt(res_names, "resolution")
	res.tooltip_text = "Pencere modunda geçerlidir."
	_row(v, "Pencere çözünürlüğü", res)
	_row(v, "Dikey eşitleme (V-Sync)", _check("vsync"))
	var fps_names: Array = []
	for f in Settings.FPS_LIMITS:
		fps_names.append("Sınırsız" if f == 0 else str(f))
	_row(v, "Kare hızı sınırı", _opt(fps_names, "fps_limit"))
	var q: = _opt(Settings.PROFILE_NAMES, "profile")
	q.item_selected.connect( func(_i): get_tree().create_timer(0.4, true).timeout.connect( func():
		if screen == "settings":
			_show_settings()))
	_row(v, "Grafik profili", q)
	var rec: = Button.new()
	rec.text = "Bilgisayarıma göre öner (kısa ölçüm)"
	rec.add_theme_font_size_override("font_size", 16)
	_hover_focus(rec)
	rec.pressed.connect( func():
		Sfx.ui_click()
		request.emit("recommend_profile", null))
	_row(v, "   Otomatik öneri", rec)
	_row(v, "   NPC yoğunluğu", _opt(Settings.NPC_DENSITY_NAMES, "npc_density"))
	_row(v, "   Efekt kalitesi (kıvılcım, duman, kan)", _opt(Settings.FX_NAMES, "fx_q"))
	_row(v, "   Gölge kalitesi", _opt(["Kapalı", "Düşük", "Orta", "Yüksek"], "shadow_q"))
	_row(v, "   Ayrıntı seviyesi (LOD)", _opt(["Düşük", "Orta", "Yüksek"], "lod"))
	_row(v, "   Doku filtreleme", _opt(["2x", "4x", "16x"], "aniso"))
	_row(v, "   Ekran alanı yansımaları", _check("ssr"))
	_row(v, "   Alan derinliği", _check("dof"))
	_row(v, "Görüntü ölçeği", _slider("render_scale", 0.5, 1.0, 0.05, _pct))
	_row(v, "   Dinamik çözünürlük (kasınca otomatik düşer)", _check("dyn_res"))
	_row(v, "Telefon performans modu (yeniden başlatınca)", _opt(["Otomatik (telefon/tablet)", "Açık", "Kapalı"], "mobil_mod"))
	_row(v, "   Telefon FPS hedefi (yeniden başlatınca)", _opt(["30 FPS (pil tasarrufu)", "60 FPS"], "mobil_fps"))
	_row(v, "   Ölçekleme yöntemi", _opt(["Çift doğrusal", "AMD FSR 1.0 (keskin)", "AMD FSR 2.2 (en kaliteli)"], "upscale"))
	_row(v, "Görüş alanı (FOV)", _slider("fov", 55.0, 100.0, 1.0, func(x): return "%d°" % int(x)))
	_row(v, "Parlaklık", _slider("brightness", 0.6, 1.4, 0.02, _pct))
	_row(v, "Görüş mesafesi", _opt(["Kısa", "Orta", "Uzun"], "view_distance"))
	_row(v, "FPS göstergesi", _check("show_fps"))
	return v.get_parent()

func _tab_audio() -> Control:
	var v: = _tab("Ses")
	_row(v, "Ana ses", _slider("vol_master", 0.0, 1.0, 0.01, _pct))
	_row(v, "Müzik (menü ve araç radyosu)", _slider("vol_music", 0.0, 1.0, 0.01, _pct))
	_row(v, "Efektler", _slider("vol_sfx", 0.0, 1.0, 0.01, _pct))
	_row(v, "Ortam sesi", _slider("vol_ambient", 0.0, 1.0, 0.01, _pct))
	_row(v, "Oyun arka plandayken sessize al", _check("mute_unfocused"))
	return v.get_parent()

func _tab_controls() -> Control:
	var v: = _tab("Kontroller")
	var mh: = _lbl(v, "Fare", 20, ACCENT)
	mh.custom_minimum_size.y = 30
	_row(v, "Fare hassasiyeti", _slider("mouse_sens", 0.1, 4.0, 0.05, func(x): return "%.2f" % x))
	_row(v, "Araçta fare hassasiyeti", _slider("vehicle_sens", 0.3, 2.0, 0.05, func(x): return "%.2f" % x))
	_row(v, "Fare yumuşatma", _slider("mouse_smooth", 0.0, 0.85, 0.05, func(x): return "Kapalı" if x < 0.01 else "%d%%" % int(x * 100.0)))
	_row(v, "Dikey ekseni ters çevir", _check("invert_y"))
	_row(v, "Yatay ekseni ters çevir", _check("invert_x"))
	_row(v, "Tekerlek ile kamera yakınlaştır", _check("zoom_wheel"))
	_row(v, "Menülerde imleci pencerede tut", _check("confine_mouse"))
	_row(v, "Dokunmatik kontroller", _opt(["Otomatik (telefon/tablet)", "Açık", "Kapalı"], "dokunmatik"))
	var ph: = _lbl(v, "Oyun kolu", 20, ACCENT)
	ph.custom_minimum_size.y = 30
	_row(v, "Oyun kolu kamera hassasiyeti", _slider("pad_sens", 0.2, 3.0, 0.05, func(x): return "%.2f" % x))
	var hdr: = _lbl(v, "Tuş atamaları — tıkla, sonra bir tuşa ya da fare tuşuna bas (Esc: iptal)", 18, ACCENT)
	hdr.custom_minimum_size.y = 34
	for a in Settings.REBINDABLE:
		var b: = Button.new()
		b.text = Settings.key_name(a)
		b.add_theme_font_size_override("font_size", 18)
		_hover_focus(b)
		var act: String = a
		b.pressed.connect( func():
			Sfx.ui_click()
			if _capture_btn and is_instance_valid(_capture_btn):
				_capture_btn.text = Settings.key_name(_capture_action)
			_capture_action = act
			_capture_btn = b
			b.text = "… tuşa ya da fare tuşuna bas …"
			_capture_armed = false
			get_tree().create_timer(0.15, true).timeout.connect( func(): _capture_armed = true))
		_row(v, Settings.REBINDABLE[a], b)
	return v.get_parent()

func _tab_game() -> Control:
	var v: = _tab("Oyun")
	_row(v, "Mini harita", _check("show_minimap"))
	_row(v, "Görev ipuçları", _check("show_hints"))
	_row(v, "Karakter isimleri", _check("show_names"))
	_row(v, "Gün uzunluğu", _opt(["Kısa (12 dk)", "Normal (24 dk)", "Uzun (48 dk)"], "day_length"))
	_row(v, "Kamera modu", _opt(["Uzak", "Omuz üstü"], "camera_mode"))
	_row(v, "Kamera mesafesi (uzak mod)", _slider("cam_distance", 3.0, 8.0, 0.1, func(x): return "%.1f m" % x))
	_row(v, "Kan efektleri", _opt(["Kapalı", "Az", "Normal"], "blood"))
	var lo: = OptionButton.new()
	_hover_focus(lo)
	lo.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	for nm in I18n.LANG_NAMES:
		lo.add_item(nm)
	lo.selected = maxi(0, I18n.LANGS.find(I18n.lang))
	lo.add_theme_font_size_override("font_size", 18)
	lo.item_selected.connect( func(i):
		Sfx.ui_click()
		Settings.set_v("language", I18n.LANGS[i]))
	_row(v, "Dil / Language", lo)
	_row(v, "Altyazılar", _check("subtitles"))
	_row(v, "Yeni oyunda defter açılışı", _check("intro_defter"))
	_row(v, "Altyazı boyutu", _opt(["Küçük", "Orta", "Büyük"], "subtitle_size"))
	_row(v, "Pencere odak kaybedince duraklat", _check("pause_unfocused"))
	var info: = _lbl(v, "Kayıtlar ve ayarlar: " + ProjectSettings.globalize_path("user://"), 15, Color(1, 1, 1, 0.5))
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(800, 0)
	return v.get_parent()


var _capture_armed: = false

func _input(event: InputEvent) -> void :
	if not root.visible:
		return
	if _capture_action != "" and event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if event.physical_keycode != KEY_ESCAPE:
			Settings.rebind(_capture_action, event.physical_keycode)
			Sfx.ui_click()
		_end_capture()
		return

	if _capture_action != "" and _capture_armed and event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		Settings.rebind(_capture_action, "mouse:%d" % event.button_index)
		Sfx.ui_click()
		_end_capture()
		return
	if event.is_action_pressed("pause") or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B):
		get_viewport().set_input_as_handled()
		back()

func _end_capture() -> void :
	_capture_action = ""

	if screen == "settings":
		call_deferred("_show_settings")



const HEAVY_KEYS: = ["profile", "quality", "shadow_q", "ssr", "dof", "window_mode", "resolution", "vsync", "upscale", "aniso"]
var _apply_timer: SceneTreeTimer
var _heavy_busy: = false

func _schedule_apply() -> void :
	if _apply_timer != null and _apply_timer.time_left > 0.0:
		_apply_timer.time_left = 0.3
		return
	_apply_timer = get_tree().create_timer(0.3, true)
	_apply_timer.timeout.connect( func():
		Settings.apply()
		Settings.save())

func _heavy_apply(key: String, val: Variant) -> void :
	if _heavy_busy:
		Settings.set_v(key, val)
		return
	_heavy_busy = true
	fade_lbl.text = "Grafik ayarları uygulanıyor..."
	fade_lbl.modulate.a = 1.0
	fade.color.a = 0.75
	await get_tree().process_frame
	await get_tree().process_frame
	Settings.set_v(key, val)
	Settings.save()
	for i in 4:
		await get_tree().process_frame
	fade.color.a = 0.0
	fade_lbl.modulate.a = 0.0
	fade_lbl.text = ""
	_heavy_busy = false




var transitioning: = false
func transition(mid_cb: Callable, show_tip: bool = true) -> void :
	if transitioning:
		return
	transitioning = true
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tips: = TIPS.slice(1) if DemoGate.enabled() else TIPS
	fade_lbl.text = ("Yükleniyor...\n\nİpucu: " + tips[_rng.randi() % tips.size()]) if show_tip else ""
	var tw: = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(fade, "color:a", 1.0, 0.25)
	tw.parallel().tween_property(fade_lbl, "modulate:a", 1.0, 0.25)
	tw.tween_callback(mid_cb)
	tw.tween_interval(0.15)
	tw.tween_property(fade, "color:a", 0.0, 0.35)
	tw.parallel().tween_property(fade_lbl, "modulate:a", 0.0, 0.3)
	tw.tween_callback( func():
		fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		transitioning = false)

func fade_in_from_black(dur: float = 0.8) -> void :
	fade.color.a = 1.0
	var tw: = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(fade, "color:a", 0.0, dur)


# ================================================================ ARKADAŞLARINLA OYNA (lobi)
var _mp_bagli: = false
var _mp_durum_lbl: Label
var _mp_ad: LineEdit
var _mp_oda_liste: VBoxContainer

func _mp_baglan() -> void :
	if _mp_bagli:
		return
	_mp_bagli = true
	MP.lobi_degisti.connect( func():
		if screen == "lobi" and not MP.aktif:
			_show_lobi_giris()
		elif screen == "lobi" or (screen == "lobi_giris" and MP.aktif and not MP.oyuncular.is_empty()):
			_show_lobi())
	MP.oda_listesi_degisti.connect( func():
		if screen == "lobi_giris":
			_mp_oda_listesi())
	MP.durum_mesaji.connect( func(t: String):
		if is_instance_valid(_mp_durum_lbl):
			_mp_durum_lbl.text = t
		elif t != "":
			_confirm_info(t))

func _mp_kayitli_ad() -> String:
	var cf: = ConfigFile.new()
	if cf.load("user://mp.cfg") == OK:
		return str(cf.get_value("mp", "ad", ""))
	return ""

func _mp_ad_kaydet(t: String) -> void :
	var cf: = ConfigFile.new()
	cf.load("user://mp.cfg")
	cf.set_value("mp", "ad", t)
	cf.save("user://mp.cfg")

func _mp_satir(parent: Node, ph: String, txt: String = "", w: float = 300) -> LineEdit:
	var le: = LineEdit.new()
	le.placeholder_text = ph
	le.text = txt
	le.custom_minimum_size = Vector2(w, 42)
	le.add_theme_font_size_override("font_size", 20)
	parent.add_child(le)
	return le

func _show_lobi_giris() -> void :
	_mp_baglan()
	screen = "lobi_giris"
	_clear()
	MP.kesif_baslat()
	var v: = _panel(620, 560)
	_lbl(v, "ARKADAŞLARINLA OYNA", 34, ACCENT)
	var h0: = HBoxContainer.new()
	v.add_child(h0)
	_lbl(h0, "Adın:", 20)
	var kad: = _mp_kayitli_ad()
	_mp_ad = _mp_satir(h0, "Oyuncu adın", kad if kad != "" else "Hırt", 260)
	_small_btn(v, "Oda Kur", func():
		_mp_ad_kaydet(_mp_ad.text)
		if MP.oda_kur("", _mp_ad.text):
			_show_lobi(), 580)
	_lbl(v, "Odaya Katıl", 24, ACCENT)
	var h2: = HBoxContainer.new()
	h2.add_theme_constant_override("separation", 10)
	v.add_child(h2)
	var kod: = _mp_satir(h2, "Oda kodu", "", 360)
	kod.max_length = 15
	var katil: = func():
		_mp_ad_kaydet(_mp_ad.text)
		if MP.katil(kod.text, _mp_ad.text):
			_show_lobi()
	kod.text_submitted.connect( func(_t: String): katil.call())
	_small_btn(h2, "Katıl", katil, 200)
	_mp_oda_liste = VBoxContainer.new()
	_mp_oda_liste.custom_minimum_size = Vector2(0, 90)
	v.add_child(_mp_oda_liste)
	_mp_oda_listesi()
	_mp_durum_lbl = _lbl(v, MP.son_mesaj, 17, Color(1, 0.7, 0.5))
	_mp_durum_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mp_durum_lbl.custom_minimum_size = Vector2(580, 0)
	MP.son_mesaj = ""
	_small_btn(v, "Geri", func():
		MP.kesif_durdur()
		_show_root())

func _mp_oda_listesi() -> void :
	if not is_instance_valid(_mp_oda_liste):
		return
	for c in _mp_oda_liste.get_children():
		c.queue_free()
	for k in MP.lan_odalar:
		var o: Dictionary = MP.lan_odalar[k]
		var ip: String = o["ip"]
		var b: = _small_btn(_mp_oda_liste, "▶  %s   (%d/%d)" % [o["ad"], int(o["n"]), int(o["max"])], func():
			_mp_ad_kaydet(_mp_ad.text)
			if MP.katil(ip, _mp_ad.text):
				_show_lobi(), 580)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = int(o["n"]) >= int(o["max"])

func _show_lobi() -> void :
	_mp_baglan()
	screen = "lobi"
	_clear()
	var v: = _panel(620, 560)
	if MP.host:
		_lbl(v, "ODA KODU", 22, Color(0.8, 0.8, 0.85))
		var hk: = HBoxContainer.new()
		hk.add_theme_constant_override("separation", 18)
		v.add_child(hk)
		_lbl(hk, MP.kod.substr(0, 3) + " " + MP.kod.substr(3), 64, ACCENT)
		_small_btn(hk, "Kopyala", func(): DisplayServer.clipboard_set(MP.kod), 150)
	else:
		_lbl(v, MP.oda_adi if MP.oda_adi != "" else "ODA", 30, ACCENT)
	_lbl(v, "Oyuncular (%d/%d)" % [MP.oyuncular.size(), MP.MAX_OYUNCU], 24, ACCENT)
	var ids: = MP.oyuncular.keys()
	ids.sort()
	for id in ids:
		_lbl(v, ("👑 " if int(id) == 1 else "•  ") + str(MP.oyuncular[id]["ad"]) + ("  (sen)" if int(id) == MP.benim_id() else ""), 22)
	var ust: = ""
	if MP.host and MP.hazirlaniyor:
		ust = "Oda hazırlanıyor…"
	elif MP.host:
		ust = MP.upnp_durum
	elif MP.oyuncular.is_empty():
		ust = MP.son_mesaj if MP.son_mesaj != "" else "Bağlanılıyor…"
	_mp_durum_lbl = _lbl(v, ust, 17, Color(1, 0.75, 0.5))
	_mp_durum_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mp_durum_lbl.custom_minimum_size = Vector2(580, 0)
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	v.add_child(h)
	if MP.host:
		var bb: = _small_btn(h, "Başlat", func(): MP.baslat(), 220)
		bb.disabled = not MP.baslatilabilir()
	elif not MP.oyuncular.is_empty():
		_lbl(v, "Kurucunun başlatması bekleniyor…", 18, Color(0.75, 0.9, 0.75))
	_small_btn(h, "Odadan Ayrıl", func():
		MP.ayril()
		_show_lobi_giris(), 220)
