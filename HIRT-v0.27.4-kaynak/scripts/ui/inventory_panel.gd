class_name InventoryPanel
extends CanvasLayer







const TABS: = [["Tümü", ""], ["Silahlar", "silah"], ["Yiyecek · İlaç", "tuketim"], ["Hediye", "hediye"], ["Görev · Koleksiyon", "diger"], ["Durum", "durum"]]
const TYPE_NAME: = {"silah": "Yakın dövüş silahı", "ates": "Ateşli silah", "tuketim": "Tüketilebilir", "hediye": "Hediye", 
	"gorev": "Görev eşyası", "pasif": "Pasif eşya", "aile": "Aileye götürülür", "mermi": "Mermi", "koleksiyon": "Koleksiyon eseri", "doviz": "Döviz"}
const TYPE_COL: = {"silah": Color(0.95, 0.55, 0.3), "ates": Color(1.0, 0.35, 0.3), "tuketim": Color(0.45, 0.9, 0.5), "hediye": Color(1.0, 0.55, 0.75), 
	"gorev": Color(1.0, 0.85, 0.3), "pasif": Color(0.6, 0.8, 1.0), "aile": Color(1.0, 0.75, 0.45), "koleksiyon": Color(1.0, 0.78, 0.25), "doviz": Color(0.55, 0.94, 0.55)}

var panel: PanelContainer
var tab_bar: HBoxContainer
var grid: GridContainer
var detail: VBoxContainer
var header_lbl: Label
var footer_lbl: Label
var status_box: ScrollContainer
var status_body: VBoxContainer
var grid_scroll: ScrollContainer
var _tab: = 0
var _sel: = ""
var _icons: Dictionary = {}
var _tab_btns: Array = []
var _slot_btns: Array = []
## v0.63.0: çantanın altındaki 5'li hızlı kullanım şeridi (ana ekrandaki 1-5 kutucuklarının aynısı)
var hot_row: HBoxContainer
var _hot_slots: Array = []   # [PanelContainer, TextureRect, Label ad, Label sayı]
var _hot_hint: Label

func _ready() -> void :
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", HUD.panel_style(0.95))
	add_child(panel)
	HUD.place(panel, 0.5, 0.5, -500, -370, 1000, 740)
	var root: = VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	panel.add_child(root)

	var top: = HBoxContainer.new()
	root.add_child(top)
	var t: = _lbl(top, "ÇANTA", 30, Color(1, 0.8, 0.3), false)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_lbl = _lbl(top, "", 18, Color(0.85, 0.9, 1), false)
	header_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	tab_bar = HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 6)
	root.add_child(tab_bar)
	for i in TABS.size():
		var b: = Button.new()
		b.text = TABS[i][0]
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(120, 34)
		b.add_theme_font_size_override("font_size", 16)
		var idx: = i
		b.pressed.connect( func():
			Sfx.ui_click()
			_set_tab(idx))
		tab_bar.add_child(b)
		_tab_btns.append(b)

	var body: = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	root.add_child(body)
	grid_scroll = ScrollContainer.new()
	grid_scroll.custom_minimum_size = Vector2(610, 470)
	grid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(grid_scroll)
	grid = GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid_scroll.add_child(grid)
	status_box = ScrollContainer.new()
	status_box.custom_minimum_size = Vector2(610, 470)
	status_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	status_box.visible = false
	body.add_child(status_box)
	status_body = VBoxContainer.new()
	status_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_body.add_theme_constant_override("separation", 8)
	status_box.add_child(status_body)
	var dpanel: = PanelContainer.new()
	var ds: = StyleBoxFlat.new()
	ds.bg_color = Color(1, 1, 1, 0.04)
	ds.set_corner_radius_all(8)
	ds.content_margin_left = 14
	ds.content_margin_right = 14
	ds.content_margin_top = 12
	ds.content_margin_bottom = 12
	dpanel.add_theme_stylebox_override("panel", ds)
	dpanel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dpanel.custom_minimum_size = Vector2(300, 0)
	body.add_child(dpanel)
	detail = VBoxContainer.new()
	detail.add_theme_constant_override("separation", 8)
	dpanel.add_child(detail)
	_build_hot_row(root)
	footer_lbl = _lbl(root, "", 14, Color(0.7, 0.72, 0.78), false)
	panel.visible = false
	Game.inventory_changed.connect( func():
		if panel.visible:
			refresh())

func is_open() -> bool:
	return panel.visible

func toggle() -> void :
	if panel.visible:
		panel.visible = false
		get_tree().paused = false
	else:
		refresh()
		panel.visible = true
		get_tree().paused = true
		_focus_selected()

func _icon(id: String) -> Texture2D:
	if not _icons.has(id):
		var path: = "res://assets/icons/%s.png" % id
		_icons[id] = load(path) if ResourceLoader.exists(path) else null
	return _icons[id]

func _lbl(parent: Node, text: String, size: int, col: Color = Color.WHITE, wrap: bool = true) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 120
	parent.add_child(l)
	return l

func _btn(parent: Node, text: String, cb: Callable, col: Color = Color(1, 1, 1)) -> Button:
	var b: = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(0, 38)
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_color_override("font_color", col)
	b.pressed.connect( func():
		Sfx.ui_click()
		cb.call())
	parent.add_child(b)
	return b

func _set_tab(i: int) -> void :
	_tab = i
	refresh()
	_focus_selected()


func _items_for_tab() -> Array:
	var f: String = TABS[_tab][1]
	var out: Array = []
	if f == "" or f == "silah":
		out.append("yumruk")
	for id in Game.ITEMS:
		if not Game.has_item(id):
			continue
		var tur: String = Game.ITEMS[id]["tur"]
		var ok: = false
		match f:
			"": ok = true
			"silah": ok = tur in ["silah", "ates"]
			"tuketim": ok = tur == "tuketim"
			"hediye": ok = tur in ["hediye", "aile"]
			"diger": ok = tur in ["gorev", "pasif", "koleksiyon", "doviz"]
		if ok:
			out.append(id)
	return out

func refresh() -> void :
	for i in _tab_btns.size():
		(_tab_btns[i] as Button).button_pressed = i == _tab
	header_lbl.text = "%d ₺    Can %d    Yuva %d/%d    Kuşanılan: %s" % [Game.money, int(Game.health), Game.slots_used(), Game.slots_max(), Game.weapon_stats()["ad"]]
	var am: Array = []
	for k in Game.ammo:
		if int(Game.ammo[k]) > 0:
			am.append("%s: %d" % [k, int(Game.ammo[k])])
	footer_lbl.text = ("Mermi — " + "   ".join(am) + "      " if not am.is_empty() else "") + "Oklar: gez   E/Enter: kullan · kuşan   1-5: hızlı kutucuğa koy   X: at   Tab: sekme   I/Esc: kapat"
	_refresh_hot_row()
	var is_status: bool = TABS[_tab][1] == "durum"
	grid_scroll.visible = not is_status
	status_box.visible = is_status
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	_slot_btns.clear()
	if is_status:
		_fill_status()
		_show_detail("")
		return
	var items: = _items_for_tab()
	if not items.has(_sel):
		_sel = items[0] if not items.is_empty() else ""
	for id in items:
		_slot(id)

	if TABS[_tab][1] == "":
		var used: = Game.slots_used()
		for k in maxi(0, Game.slots_max() - used):
			var e: = Panel.new()
			e.custom_minimum_size = Vector2(92, 92)
			var es: = StyleBoxFlat.new()
			es.bg_color = Color(1, 1, 1, 0.03)
			es.border_color = Color(1, 1, 1, 0.08)
			es.set_border_width_all(1)
			es.set_corner_radius_all(8)
			e.add_theme_stylebox_override("panel", es)
			e.set_drag_forwarding(Callable(), _can_drop_back, _drop_back)
			grid.add_child(e)
	_show_detail(_sel)

func _slot(id: String) -> void :
	var b: = Button.new()
	b.custom_minimum_size = Vector2(92, 92)
	b.focus_mode = Control.FOCUS_ALL
	b.toggle_mode = true
	b.button_pressed = id == _sel
	b.icon = _icon(id)
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.tooltip_text = "Yumruk" if id == "yumruk" else str(Game.ITEMS[id]["ad"])
	var tur: String = "silah" if id == "yumruk" else str(Game.ITEMS[id]["tur"])
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.13, 0.13, 0.16, 1)
	sb.border_color = TYPE_COL.get(tur, Color(0.6, 0.6, 0.6)).darkened(0.35)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	var sel: = sb.duplicate() as StyleBoxFlat
	sel.border_color = Color(1, 0.8, 0.3)
	sel.set_border_width_all(3)
	sel.bg_color = Color(0.22, 0.2, 0.14, 1)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", sel)
	b.add_theme_stylebox_override("pressed", sel)
	b.add_theme_stylebox_override("focus", sel)
	var equipped: bool = (id == "yumruk" and Game.equipped == "") or Game.equipped == id
	if equipped:
		var eq: = Label.new()
		eq.text = "ELDE"
		eq.add_theme_font_size_override("font_size", 12)
		eq.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		eq.position = Vector2(6, 2)
		b.add_child(eq)
	var n: = int(Game.inventory.get(id, 0))
	if n > 1:
		var cl: = Label.new()
		cl.text = "×%d" % n
		cl.add_theme_font_size_override("font_size", 16)
		cl.add_theme_color_override("font_color", Color(1, 1, 1))
		cl.add_theme_constant_override("outline_size", 6)
		cl.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		cl.position = Vector2(56, 64)
		b.add_child(cl)
	var hk: = Game.hotbar.find(id) if id != "yumruk" else -1
	if hk >= 0:
		var hb: = Label.new()
		hb.text = str(hk + 1)
		hb.add_theme_font_size_override("font_size", 14)
		hb.add_theme_color_override("font_color", Color(0.1, 0.08, 0.02))
		var hs: = StyleBoxFlat.new()
		hs.bg_color = Color(1, 0.8, 0.3)
		hs.set_corner_radius_all(9)
		hs.content_margin_left = 6
		hs.content_margin_right = 6
		hb.add_theme_stylebox_override("normal", hs)
		hb.position = Vector2(68, 4)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(hb)
	b.set_drag_forwarding(func(_at: Vector2) -> Variant: return _drag_data(id, -1, b) if id != "yumruk" else null,
		_can_drop_back, _drop_back)
	if Game.is_gun(id):
		var ml: = Label.new()
		ml.text = "%d/%d" % [Game.mag_of(id), Game.reserve(id)]
		ml.add_theme_font_size_override("font_size", 12)
		ml.add_theme_color_override("font_color", Color(1, 0.85, 0.5))
		ml.position = Vector2(6, 70)
		b.add_child(ml)
	b.pressed.connect( func():
		Sfx.ui_click()
		_sel = id
		for o in _slot_btns:
			o.button_pressed = o == b
		_show_detail(id))
	b.focus_entered.connect( func():
		if _sel != id:
			_sel = id
			for o in _slot_btns:
				o.button_pressed = o == b
			_show_detail(id))
	grid.add_child(b)
	_slot_btns.append(b)

func _show_detail(id: String) -> void :
	for c in detail.get_children():
		detail.remove_child(c)
		c.queue_free()
	if id == "":
		if TABS[_tab][1] != "durum":
			_lbl(detail, "Bu sekmede eşya yok.", 18, Color(0.7, 0.7, 0.75))
		else:
			_lbl(detail, "Mahalle, ekip, aile ve antrenman durumun.", 16, Color(0.75, 0.75, 0.8))
		return
	var tex: = _icon(id)
	if tex:
		var tr: = TextureRect.new()
		tr.texture = tex
		tr.custom_minimum_size = Vector2(110, 110)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		detail.add_child(tr)
	if id == "yumruk":
		_lbl(detail, "Yumruk" + ("  (Muşta takılı)" if Game.has_item("musta") else ""), 24, Color(1, 0.9, 0.6))
		_lbl(detail, "Yakın dövüş silahı", 14, TYPE_COL["silah"])
		_lbl(detail, "Her zaman elinde. Bayıltır, öldürmez. Kombo için art arda vur.", 16, Color(0.8, 0.8, 0.85))
		var ws: Dictionary = Game.weapon_stats() if Game.equipped == "" else {"hasar": 14.0 * (1.6 if Game.has_item("musta") else 1.0)}
		_lbl(detail, "Hasar: %d   (Güç antrenmanı: %d. seviye)" % [int(float(ws["hasar"]) * Game.power_mult()), int(Game.flags.get("guc", 0))], 15, Color(0.85, 0.85, 0.9))
		if Game.equipped != "":
			_btn(detail, "Kuşan (E)", func(): Game.equip(""))
		return
	var it: Dictionary = Game.ITEMS[id]
	var tur: String = it["tur"]
	_lbl(detail, str(it["ad"]) + ("  ×%d" % int(Game.inventory[id]) if int(Game.inventory.get(id, 0)) > 1 else ""), 24, Color(1, 0.9, 0.6))
	_lbl(detail, TYPE_NAME.get(tur, tur), 14, TYPE_COL.get(tur, Color.WHITE))
	_lbl(detail, str(it["aciklama"]), 16, Color(0.8, 0.8, 0.85))
	var stats: Array = []
	match tur:
		"silah":
			stats.append("Hasar %d · Menzil %.1f m · Bekleme %.2f sn" % [int(float(it["hasar"]) * Game.power_mult()), float(it["menzil"]), float(it["bekleme"])])
		"ates":
			stats.append("Hasar %d · Şarjör %d/%d · Yedek %d" % [int(it["hasar"]), Game.mag_of(id), int(it["sarjor"]), Game.reserve(id)])
			stats.append("Kalibre %s · Menzil %d m · Doldurma %.1f sn" % [it["kalibre"], int(it["menzil"]), float(it["dolum"])])
		"tuketim":
			stats.append("+%d can · +%d dayanıklılık" % [int(it.get("can", 0)), int(it.get("dayaniklilik", 0))])
	var stack: int = Game.STACK.get(tur, 0)
	if stack > 0:
		stats.append("Yığın: en fazla %d / yuva" % stack)
	else:
		stats.append("Yuva kaplamaz")
	for st in stats:
		_lbl(detail, st, 15, Color(0.85, 0.85, 0.9))
	var acts: = HBoxContainer.new()
	acts.add_theme_constant_override("separation", 8)
	detail.add_child(acts)
	match tur:
		"silah", "ates":
			if Game.equipped != id:
				_btn(acts, "Kuşan (E)", func(): Game.equip(id))
			else:
				_btn(acts, "Bırak (E)", func(): Game.equip(""))
		"tuketim":
			_btn(acts, "Kullan (E)", func(): Game.use_item(id))
		"hediye":
			if id in ["okul_defteri", "kursun_kalem"]:
				_lbl(detail, "Çınaraltı İlkokulu'ndaki öğrencilerle konuşunca hediye edebilirsin.", 14, Color(1, 0.7, 0.8))
			else:
				_lbl(detail, "Hırtiye'yle konuşurken hediye edebilirsin.", 14, Color(1, 0.7, 0.8))
		"aile":
			_lbl(detail, "Evde babanla konuşunca verebilirsin." if id == "et" else "Evde annenle konuşunca verebilirsin.", 14, Color(1, 0.8, 0.55))
	if id in ["boks_eldiveni", "el_sargisi"]:
		# v0.78.1: tak / çıkar (ellerde görünür)
		var fk: = "eldiven_takili" if id == "boks_eldiveni" else "sargi_takili"
		var on: bool = Game.flags.get(fk, false)
		_btn(acts, "Çıkar" if on else "Tak", func():
			Game.flags[fk] = not on
			Game.notify.emit("%s %s." % [str(Game.ITEMS[id]["ad"]), "çıkarıldı" if on else "takıldı"])
			_show_detail(id))
	if tur not in ["gorev", "pasif"]:
		_btn(acts, "At (X)", func(): _drop(id), Color(1, 0.6, 0.55))
	# v0.31.0: ana ekrandaki 5 kutucuktan birine ata
	if Game.hot_ok(id):
		var cur: = Game.hotbar.find(id)
		_lbl(detail, "Hızlı kutucuk: " + ("%d. kutucukta" % (cur + 1) if cur >= 0 else "atanmamış") + "  (oyunda 1-5 tuşları)", 14, Color(1, 0.85, 0.4))
		var hb: = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		detail.add_child(hb)
		for k in 5:
			var occ: String = Game.hotbar[k]
			var t: = str(k + 1) + (" ✓" if occ == id else ("" if occ == "" else " •"))
			_btn(hb, t, func():
				Game.hot_assign(k, id)
				_show_detail(id), Color(1.0, 0.85, 0.4) if occ == id else Color(1, 1, 1))
		if cur >= 0:
			_btn(hb, "Çıkar", func():
				Game.hot_assign(cur, "")
				_show_detail(id), Color(1, 0.6, 0.55))

func _drop(id: String) -> void :
	if not Game.ITEMS.has(id) or Game.ITEMS[id]["tur"] in ["gorev", "pasif"]:
		return
	Game.remove_item(id, 1)
	Game.notify.emit(str(Game.ITEMS[id]["ad"]) + " atıldı.")

func _primary(id: String) -> void :
	if id == "yumruk":
		Game.equip("")
		return
	if not Game.ITEMS.has(id):
		return
	match Game.ITEMS[id]["tur"]:
		"silah", "ates":
			Game.equip("" if Game.equipped == id else id)
		"tuketim":
			Game.use_item(id)

func _focus_selected() -> void :
	for b in _slot_btns:
		if b.button_pressed:
			HUD.safe_focus.call_deferred(b)
			return
	if not _slot_btns.is_empty():
		HUD.safe_focus.call_deferred(_slot_btns[0])

func _unhandled_input(event: InputEvent) -> void :
	if not panel.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_TAB:
				_set_tab((_tab + (TABS.size() - 1 if event.shift_pressed else 1)) % TABS.size())
				get_viewport().set_input_as_handled()
			KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				if _sel != "":
					_primary(_sel)
					get_viewport().set_input_as_handled()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
				if _sel != "" and _sel != "yumruk":
					_put_hot(int(event.keycode - KEY_1), _sel)
					get_viewport().set_input_as_handled()
			KEY_X, KEY_DELETE:
				if _sel != "":
					_drop(_sel)
					get_viewport().set_input_as_handled()
			KEY_ESCAPE:
				toggle()
				get_viewport().set_input_as_handled()


func _fill_status() -> void :
	for c in status_body.get_children():
		status_body.remove_child(c)
		c.queue_free()
	_lbl(status_body, "Bölgeler: %d/%d bizim" % [Game.owned_count(), Game.ZONES.size()], 20, Color(0.6, 1, 0.6))
	var zs: = ""
	for z in Game.ZONES:
		var o: String = Game.zones.get(z, "")
		zs += "%s %s   " % ["●" if o == "biz" else ("◆" if o == "kartal" else "○"), z]
	_lbl(status_body, zs, 16, Color(0.85, 0.85, 0.85))
	_lbl(status_body, "● Hırt Ekibi (biz + sanayi)   ○ Çakallar   ◆ Bulvar Kartalları", 13, Color(0.65, 0.65, 0.7))
	_lbl(status_body, "Ekip: %d/3  —  %s ıslık çalar, G dağıtır." % [Game.crew_ids.size(), Settings.key_name("whistle")], 16, Color(0.85, 0.85, 0.85))
	if not DemoGate.enabled():
		_lbl(status_body, "Antrenman — Kondisyon: %d/5   Güç: %d/5  (Demir Spor Salonu, Çarşıbaşı)" % [int(Game.flags.get("kondisyon", 0)), int(Game.flags.get("guc", 0))], 16, Color(0.7, 0.85, 1.0))
	var mn = get_tree().current_scene
	if mn and mn.get("family") != null:
		var fam: Family = mn.family
		var debt: = int(Game.flags.get("kira_debt", 0))
		_lbl(status_body, "Aile: %s  —  Kira payın: %d ₺ (%s)%s" % [fam.aile_text(), fam.kira_owed(), 
			"bugün" if fam.days_to_rent() <= 0 else "%d gün kaldı" % fam.days_to_rent(), 
			"  •  Ev sahibine borç: %d ₺" % debt if debt > 0 else ""], 16, Color(1.0, 0.85, 0.6))
	if mn and mn.get("hirtiye") != null and not DemoGate.enabled():
		_lbl(status_body, "Hırtiye: %s\n%s" % [mn.hirtiye.love_text(), mn.hirtiye.love_bar()], 16, Color(1.0, 0.6, 0.75))
	var em: Array = Game.flags.get("emanet", [])
	if not em.is_empty():
		_lbl(status_body, "Emniyette emanette: " + ", ".join(em.map( func(i): return Game.ITEMS[i]["ad"])), 16, Color(0.7, 0.8, 1.0))


# ------------------------------------------------------------------ v0.63.0: hızlı kullanım şeridi
func _build_hot_row(root: VBoxContainer) -> void:
	var box: = VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	root.add_child(box)
	var head: = HBoxContainer.new()
	box.add_child(head)
	var t: = _lbl(head, "HIZLI KULLANIM", 16, Color(1, 0.8, 0.3), false)
	t.custom_minimum_size.x = 170
	_hot_hint = _lbl(head, "Sürükle-bırak ya da seçip 1-5 · çantaya geri sürükle: çıkar · sağ tık: boşalt", 13, Color(0.7, 0.72, 0.78), false)
	_hot_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hot_hint.clip_text = true
	hot_row = HBoxContainer.new()
	hot_row.add_theme_constant_override("separation", 10)
	box.add_child(hot_row)
	for k in 5:
		var cell: = PanelContainer.new()
		cell.custom_minimum_size = Vector2(176, 64)
		cell.mouse_filter = Control.MOUSE_FILTER_STOP
		hot_row.add_child(cell)
		var hb: = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(hb)
		var num: = _lbl(hb, str(k + 1), 22, Color(1, 0.85, 0.4), false)
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		num.custom_minimum_size.x = 18
		var icon: = TextureRect.new()
		icon.custom_minimum_size = Vector2(46, 46)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(icon)
		var col: = VBoxContainer.new()
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(col)
		var nm: = _lbl(col, "", 13, Color(0.9, 0.9, 0.95), false)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nm.clip_text = true
		nm.custom_minimum_size.x = 60
		var ct: = _lbl(col, "", 12, Color(0.75, 0.78, 0.85), false)
		ct.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var slot: = k
		cell.set_drag_forwarding(
			func(_at: Vector2) -> Variant: return _drag_data(Game.hotbar[slot], slot, icon) if Game.hotbar[slot] != "" else null,
			func(_at: Vector2, data: Variant) -> bool: return _can_drop_hot(data),
			func(_at: Vector2, data: Variant) -> void: _drop_hot(slot, data))
		cell.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT and Game.hotbar[slot] != "":
				Sfx.ui_click()
				Game.hot_assign(slot, "")
				refresh()
			elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and ev.double_click and _sel != "" and _sel != "yumruk":
				_put_hot(slot, _sel))
		cell.tooltip_text = tr("Sağ tık: kutucuğu boşalt")
		_hot_slots.append([cell, icon, nm, ct])
	# çantaya geri sürükleme: kutucuktaki eşya şeritten çıkar (çantada kalır)
	grid_scroll.set_drag_forwarding(Callable(), _can_drop_back, _drop_back)
	grid.set_drag_forwarding(Callable(), _can_drop_back, _drop_back)

func _can_drop_back(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and int(data.get("from_hot", -1)) >= 0

func _drop_back(_at: Vector2, data: Variant) -> void:
	Sfx.ui_click()
	Game.hot_assign(int(data["from_hot"]), "")
	refresh()

func _hot_style(filled: bool, hover: bool = false) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.16, 0.15, 0.12, 1) if filled else Color(1, 1, 1, 0.03)
	sb.border_color = Color(1, 0.8, 0.3, 0.9 if hover else (0.55 if filled else 0.18))
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(9)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb

func _refresh_hot_row() -> void:
	for k in _hot_slots.size():
		var c: Array = _hot_slots[k]
		var id: String = Game.hotbar[k]
		(c[0] as PanelContainer).add_theme_stylebox_override("panel", _hot_style(id != "", Game.hot_sel == k))
		(c[1] as TextureRect).texture = _icon(id) if id != "" else null
		(c[2] as Label).text = str(Game.ITEMS[id]["ad"]) if id != "" and Game.ITEMS.has(id) else tr("boş")
		var ct: = ""
		if id != "":
			if Game.is_gun(id):
				ct = "%d/%d" % [Game.mag_of(id), Game.reserve(id)]
			elif int(Game.inventory.get(id, 0)) > 1:
				ct = "×%d" % int(Game.inventory[id])
			if Game.hot_sel == k:
				ct += ("  " if ct != "" else "") + tr("elde")
		(c[3] as Label).text = ct

func _drag_data(id: String, from_hot: int, src: Control) -> Variant:
	if id == "" or not Game.hot_ok(id):
		if id != "" and from_hot < 0:
			_hot_hint.text = tr("Yalnız silahlar, yiyecek ve ilaçlar hızlı kutucuğa konur.")
		return null
	var pv: = TextureRect.new()
	pv.texture = _icon(id)
	pv.custom_minimum_size = Vector2(64, 64)
	pv.size = Vector2(64, 64)
	pv.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pv.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pv.modulate = Color(1, 1, 1, 0.85)
	src.set_drag_preview(pv)
	return {"hirt_item": id, "from_hot": from_hot}

func _can_drop_hot(data: Variant) -> bool:
	return data is Dictionary and data.has("hirt_item") and Game.hot_ok(str(data["hirt_item"]))

func _drop_hot(slot: int, data: Variant) -> void:
	var from: = int(data.get("from_hot", -1))
	Sfx.ui_click()
	if from >= 0:
		Game.hot_swap(from, slot)
	else:
		Game.hot_assign(slot, str(data["hirt_item"]))
	refresh()

func _put_hot(slot: int, id: String) -> void:
	if not Game.hot_ok(id):
		Game.notify.emit(tr("Yalnız silahlar, yiyecek ve ilaçlar hızlı kutucuğa konur."))
		return
	Sfx.ui_click()
	if Game.hotbar[slot] == id:
		Game.hot_assign(slot, "")
	else:
		Game.hot_assign(slot, id)
	refresh()
