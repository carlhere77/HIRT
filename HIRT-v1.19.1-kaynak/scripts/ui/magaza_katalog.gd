class_name MagazaKatalog
extends CanvasLayer





const C_BG: = Color(0.07, 0.075, 0.09, 0.97)
const C_CARD: = Color(0.13, 0.135, 0.16)
const C_CARD_H: = Color(0.19, 0.2, 0.24)
const C_SEL: = Color(0.95, 0.75, 0.25)
const C_GOLD: = Color(1.0, 0.82, 0.35)
const C_TXT: = Color(0.93, 0.93, 0.95)
const C_DIM: = Color(0.62, 0.64, 0.7)
const C_OK: = Color(0.35, 0.85, 0.45)


const NUR_TABS: = [["forma", "Formalar"], ["ceket", "Ceketler"], ["ust", "Üst giyim"], ["alt", "Pantolon & Eşofman"], ["takim", "Takımlar"]]
const CEKET_IDS: = ["ust_kot_ceket", "ust_bomber", "ust_kaban"]
const FORMA_IDS: = ["ust_forma"]

var main: Node
var _mode: = ""
var _tab: = ""
var _sel: = ""
var _root: Control
var _title: Label
var _sub: Label
var _money: Label
var _tabs: HBoxContainer
var _grid: GridContainer
var _scroll: ScrollContainer
var _d_img: TextureRect
var _d_name: Label
var _d_price: Label
var _d_info: Label
var _d_btns: VBoxContainer
var _cards: Dictionary = {}
var _tex_cache: Dictionary = {}
var _on_talk: Callable

func setup(m: Node) -> void :
	main = m
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_root.visible = false

func is_open() -> bool:
	return _root != null and _root.visible


func open_nur(on_talk: Callable) -> void :
	_mode = "nur"
	_on_talk = on_talk
	_title.text = "Tezgâhtar Nur · Giyim Mağazası"
	_sub.text = "Hoş geldiniz! Yeni sezon geldi. Beğendiğine tıkla, büyük fotoğrafına bak, kabinde dene."
	_make_tabs(NUR_TABS)
	_open_common("forma")

func open_ayakkabi(on_talk: Callable) -> void :
	_mode = "ayakkabi"
	_on_talk = on_talk
	_title.text = "Ayakkabıcı Orhan"
	_sub.text = "Spor, klasik, bot, terlik... Ayağına göre bir çift seçelim."
	_make_tabs([["ayak", "Ayakkabılar"], ["renk", "Klasik modeller"]])
	_open_common("ayak")

func _open_common(tab: String) -> void :
	_root.visible = true
	get_tree().paused = true
	_show_tab(tab)
	Sfx.ui_click()

func close() -> void :
	if not is_open():
		return
	_root.visible = false
	get_tree().paused = false



func _items(tab: String) -> Array:
	var out: Array = []
	match tab:
		"takim":
			for id in Game.OUTFITS:
				var o: Dictionary = Game.OUTFITS[id]
				if o.get("brand", "") != "" or int(o.get("fiyat", 0)) <= 0 and not Game.owned_outfits.has(id):
					continue
				var rz: = ""
				if Game.outfit == id and Game.giyili.is_empty():
					rz = "ÜSTÜNDE"
				elif Game.owned_outfits.has(id):
					rz = "SENDE"
				out.append({"id": id, "tur": "takim", "ad": o["ad"], "fiyat": int(o["fiyat"]), "foto": "res://assets/giyim_urun/takim_%s.jpg" % id, "rozet": rz})
		"renk":
			var owned: Array = Game.flags.get("shoe_owned", [])
			for e in [["Beyaz sneaker", Color(0.94, 0.94, 0.92), 160], ["Siyah sneaker", Color(0.06, 0.06, 0.07), 180], ["Kahverengi deri", Color(0.29, 0.16, 0.1), 240]]:
				var code: String = (e[1] as Color).to_html(false)
				var rz2: = ""
				if Game.flags.get("shoe_color", "") == code and not Game.giyili.has("ayak"):
					rz2 = "AYAĞINDA"
				elif owned.has(code):
					rz2 = "SENDE"
				out.append({"id": code, "tur": "renk", "ad": e[0], "fiyat": int(e[2]), "renk": e[1], "rozet": rz2})
		_:
			for id in Game.PARCALAR:
				if _tab_of(id) != tab:
					continue
				var it: Dictionary = Game.PARCALAR[id]
				var rz3: = ""
				if Game.giyili.get(it["kat"], "") == id:
					rz3 = "ÜSTÜNDE"
				elif Game.owned_parcalar.has(id):
					rz3 = "SENDE"
				out.append({"id": id, "tur": "parca", "ad": it["ad"], "fiyat": int(it["fiyat"]), "foto": "res://assets/giyim_urun/%s.jpg" % id, "rozet": rz3})
	return out

static func _tab_of(id: String) -> String:
	var it: Dictionary = Game.PARCALAR[id]
	var g: String = str(it.get("grup", it["kat"]))
	if g == "forma" or id in FORMA_IDS:
		return "forma"
	if g == "ceket" or id in CEKET_IDS:
		return "ceket"
	return g

func _tex(path: String) -> Texture2D:
	if path == "":
		return null
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex_cache[path]


func _build() -> void :
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var dim: = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var panel: = PanelContainer.new()
	panel.anchor_left = 0.05
	panel.anchor_right = 0.95
	panel.anchor_top = 0.06
	panel.anchor_bottom = 0.94
	panel.add_theme_stylebox_override("panel", _box(C_BG, 14, C_GOLD.darkened(0.45), 2))
	_root.add_child(panel)
	var mg: = MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		mg.add_theme_constant_override("margin_" + s, 18)
	panel.add_child(mg)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	mg.add_child(v)

	var head: = HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	v.add_child(head)
	var hv: = VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hv)
	_title = _lbl("", 30, C_GOLD)
	hv.add_child(_title)
	_sub = _lbl("", 17, C_DIM)
	hv.add_child(_sub)
	_money = _lbl("", 24, C_OK)
	_money.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(_money)
	var talk: = _btn("Esnafla konuş", func():
		var cb: = _on_talk
		close()
		if cb.is_valid():
			cb.call())
	talk.custom_minimum_size = Vector2(170, 46)
	head.add_child(talk)
	var x: = _btn("✕  Kapat (Esc)", func(): close())
	x.custom_minimum_size = Vector2(170, 46)
	head.add_child(x)

	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 8)
	v.add_child(_tabs)

	var body: = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	v.add_child(body)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_stretch_ratio = 1.9
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	_scroll.add_child(_grid)
	var det: = PanelContainer.new()
	det.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det.add_theme_stylebox_override("panel", _box(C_CARD, 12))
	body.add_child(det)
	var dm: = MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		dm.add_theme_constant_override("margin_" + s, 14)
	det.add_child(dm)
	var dv: = VBoxContainer.new()
	dv.add_theme_constant_override("separation", 8)
	dm.add_child(dv)
	var frame: = PanelContainer.new()
	frame.add_theme_stylebox_override("panel", _box(Color(0.9, 0.89, 0.87), 10))
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dv.add_child(frame)
	_d_img = TextureRect.new()
	_d_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_d_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_d_img.custom_minimum_size = Vector2(0, 150)
	frame.add_child(_d_img)
	_d_name = _lbl("", 25, C_TXT)
	_d_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dv.add_child(_d_name)
	_d_price = _lbl("", 23, C_GOLD)
	dv.add_child(_d_price)
	_d_info = _lbl("", 16, C_DIM)
	_d_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dv.add_child(_d_info)
	_d_btns = VBoxContainer.new()
	_d_btns.add_theme_constant_override("separation", 6)
	dv.add_child(_d_btns)

func _make_tabs(list: Array) -> void :
	for c in _tabs.get_children():
		c.queue_free()
	for t in list:
		var key: String = t[0]
		var b: = _btn(str(t[1]), func(): _show_tab(key))
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(190, 44)
		b.set_meta("tab", key)
		_tabs.add_child(b)

func _show_tab(tab: String) -> void :
	_tab = tab
	for b in _tabs.get_children():
		if b.has_meta("tab"):
			(b as Button).button_pressed = str(b.get_meta("tab")) == tab
	for c in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	_cards.clear()
	var items: = _items(tab)
	for it in items:
		_grid.add_child(_card(it))
	_scroll.scroll_vertical = 0
	_money.text = "%d ₺" % Game.money
	_sel = ""
	if not items.is_empty():
		_select(items[0])
	else:
		_d_img.texture = null
		_d_name.text = "Bu reyon şimdilik boş."
		_d_price.text = ""
		_d_info.text = ""
		for c in _d_btns.get_children():
			c.queue_free()
	if not items.is_empty() and _cards.has(str(items[0]["id"])):
		HUD.safe_focus.call_deferred(_cards[str(items[0]["id"])])

func _card(it: Dictionary) -> Button:
	var b: = Button.new()
	b.custom_minimum_size = Vector2(200, 268)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_stylebox_override("normal", _box(C_CARD, 10))
	b.add_theme_stylebox_override("hover", _box(C_CARD_H, 10, C_GOLD.darkened(0.3), 2))
	b.add_theme_stylebox_override("focus", _box(C_CARD_H, 10, C_SEL, 3))
	b.add_theme_stylebox_override("pressed", _box(C_CARD_H, 10, C_SEL, 3))
	var v: = VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 8
	v.offset_right = -8
	v.offset_top = 8
	v.offset_bottom = -8
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 4)
	b.add_child(v)
	var ph: = PanelContainer.new()
	ph.add_theme_stylebox_override("panel", _box(Color(0.9, 0.89, 0.87), 8))
	ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ph.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(ph)
	if it["tur"] == "renk":
		var sw: = ColorRect.new()
		sw.color = it["renk"]
		sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var cc: = CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sw.custom_minimum_size = Vector2(110, 70)
		cc.add_child(sw)
		ph.add_child(cc)
	else:
		var tr: = TextureRect.new()
		tr.texture = _tex(str(it.get("foto", "")))
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.custom_minimum_size = Vector2(0, 150)
		ph.add_child(tr)
	var nm: = _lbl(str(it["ad"]), 16, C_TXT)
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.custom_minimum_size = Vector2(0, 42)
	nm.max_lines_visible = 2
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(nm)
	var row: = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(row)
	var pr: = _lbl(("%d ₺" % int(it["fiyat"])) if int(it["fiyat"]) > 0 else "Ücretsiz", 18, C_GOLD)
	pr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pr)
	if str(it["rozet"]) != "":
		var rz: = _lbl(str(it["rozet"]), 13, Color(0.05, 0.05, 0.06))
		rz.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rp: = PanelContainer.new()
		rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rp.add_theme_stylebox_override("panel", _box(C_OK if str(it["rozet"]) != "SENDE" else C_GOLD, 6, Color(0, 0, 0, 0), 0, 6))
		rp.add_child(rz)
		row.add_child(rp)
	b.pressed.connect( func(): _select(it))
	b.focus_entered.connect( func(): _select(it))
	b.mouse_entered.connect(Sfx.ui_hover)
	_cards[str(it["id"])] = b
	return b

func _select(it: Dictionary) -> void :
	if _sel == str(it["id"]):
		return
	_sel = str(it["id"])
	_d_name.text = str(it["ad"])
	_d_price.text = ("%d ₺" % int(it["fiyat"])) if int(it["fiyat"]) > 0 else "Ücretsiz"
	for c in _d_btns.get_children():
		_d_btns.remove_child(c)
		c.queue_free()
	var info: PackedStringArray = []
	match str(it["tur"]):
		"parca":
			_d_img.texture = _tex(str(it["foto"]))
			var p: Dictionary = Game.PARCALAR[it["id"]]
			var kat: String = p["kat"]
			info.append({"ust": "Üst giyim", "alt": "Alt giyim", "ayak": "Ayakkabı"}.get(kat, kat) + " · tek parça, takımının üstüne giyilir")
			var owned: bool = Game.owned_parcalar.has(it["id"])
			var worn: bool = Game.giyili.get(kat, "") == it["id"]
			if str(it["id"]).begins_with("forma_"):
				var fb: Dictionary = Game.forma_bilgi(it["id"])
				info.append("Sırt yazısı: %d%s" % [fb["no"], (" · " + str(fb["ad"])) if str(fb["ad"]) != "" else ""] if owned else "Satın alınca sırtına numara ve isim yazdırabilirsin.")
			info.append("Gardırobunda" if owned else "Mağazada")
			if worn:
				_d_btns.add_child(_btn("Çıkar", func():
					Game.cikar_parca(kat)
					main.hud.show_notify("%s çıkarıldı." % it["ad"])
					_refresh()))
			else:
				_d_btns.add_child(_btn("Giy" if owned else "Satın al ve giy — %d ₺" % int(it["fiyat"]), func(): _buy_parca(it), true))
			if owned and str(it["id"]).begins_with("forma_"):
				_d_btns.add_child(_btn("Numara ve isim yazdır", func():
					close()
					main._forma_yazi_menu(it["id"])))
		"takim":
			_d_img.texture = _tex(str(it["foto"]))
			info.append("Takım · baştan aşağı tek seferde giyilir")
			info.append("Kılık değiştirmek polisin seni tanımasını zorlaştırır.")
			var own2: bool = Game.owned_outfits.has(it["id"])
			info.append("Gardırobunda" if own2 else "Mağazada")
			_d_btns.add_child(_btn("Giy" if own2 else "Satın al ve giy — %d ₺" % int(it["fiyat"]), func():
				if Game.buy_outfit(it["id"]):
					for k in Game.giyili.keys():
						Game.cikar_parca(k)
					main.hud.show_notify(str(it["ad"]) + " giyildi.")
				else:
					main.hud.show_notify("Paran yetmiyor.")
				_refresh(), true))
		"renk":
			_d_img.texture = null
			info.append("Klasik model · rengi ayakkabına uygulanır")
			var owned3: Array = Game.flags.get("shoe_owned", [])
			var code: String = it["id"]
			_d_btns.add_child(_btn("Giy" if owned3.has(code) else "Satın al ve giy — %d ₺" % int(it["fiyat"]), func():
				if not owned3.has(code):
					if not Game.spend(int(it["fiyat"]), "Ayakkabıcı: " + str(it["ad"])):
						main.hud.show_notify("Paran yetmiyor.")
						return
					owned3.append(code)
					Game.flags["shoe_owned"] = owned3
				Game.cikar_parca("ayak")
				Game.flags["shoe_color"] = code
				Game.outfit_changed.emit(Game.outfit)
				main.hud.show_notify(str(it["ad"]) + " ayağında.")
				_refresh(), true))
	_d_info.text = "\n".join(info)

func _buy_parca(it: Dictionary) -> void :
	var id: String = it["id"]
	var had: bool = Game.owned_parcalar.has(id)
	if Game.buy_parca(id):
		main.hud.show_notify(str(it["ad"]) + " giyildi.")
		if id.begins_with("forma_") and not had and not Game.forma_yazi.has(id):
			close()
			main._forma_yazi_menu(id)
			return
	else:
		main.hud.show_notify("Paran yetmiyor.")
	_refresh()

func _refresh() -> void :
	var keep: = _sel
	_show_tab(_tab)
	for it in _items(_tab):
		if str(it["id"]) == keep:
			_sel = ""
			_select(it)
			if _cards.has(keep):
				HUD.safe_focus.call_deferred(_cards[keep])

func _unhandled_input(event: InputEvent) -> void :
	if not is_open():
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and (event as InputEventKey).physical_keycode == KEY_ESCAPE):
		close()
		get_viewport().set_input_as_handled()


func _lbl(t: String, size: int, col: Color) -> Label:
	var l: = Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

func _btn(t: String, cb: Callable, primary: bool = false) -> Button:
	var b: = Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(0, 46)
	b.add_theme_font_size_override("font_size", 18)
	b.focus_mode = Control.FOCUS_ALL
	if primary:
		b.add_theme_stylebox_override("normal", _box(Color(0.75, 0.55, 0.12), 8))
		b.add_theme_stylebox_override("hover", _box(Color(0.88, 0.66, 0.18), 8))
		b.add_theme_stylebox_override("focus", _box(Color(0.88, 0.66, 0.18), 8, C_SEL, 2))
		b.add_theme_color_override("font_color", Color(0.05, 0.05, 0.06))
		b.add_theme_color_override("font_hover_color", Color(0.05, 0.05, 0.06))
		b.add_theme_color_override("font_focus_color", Color(0.05, 0.05, 0.06))
	b.pressed.connect( func():
		Sfx.ui_click()
		cb.call())
	return b

func _box(c: Color, r: int, border: Color = Color(0, 0, 0, 0), bw: int = 0, pad: int = 0) -> StyleBoxFlat:
	var s: = StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	if bw > 0:
		s.border_color = border
		s.set_border_width_all(bw)
	if pad > 0:
		s.content_margin_left = pad
		s.content_margin_right = pad
		s.content_margin_top = 2
		s.content_margin_bottom = 2
	return s
