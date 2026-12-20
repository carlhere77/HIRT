class_name RelationsPanel
extends CanvasLayer



var main: Node
var panel: PanelContainer
var body: VBoxContainer
const GROUP_NAMES: = {"esnaf": "Esnaf", "emekliler": "Emekliler", "gencler": "Bizim Gençler (Köşe)", "sakinler": "Mahalle sakinleri"}

func _ready() -> void :
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", HUD.panel_style(0.93))
	add_child(panel)
	HUD.place(panel, 0.5, 0.5, -480, -320, 960, 640)
	var sc: = ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(sc)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	sc.add_child(body)
	panel.visible = false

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

func _lbl(parent: Node, t: String, size: int, col: Color = Color.WHITE) -> Label:
	var l: = Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _meter(parent: Node, label: String, v: float, col: Color, w: float = 120) -> void :
	var h: = HBoxContainer.new()
	parent.add_child(h)
	var l: = _lbl(h, label, 15, Color(0.85, 0.85, 0.9))
	l.custom_minimum_size = Vector2(60, 0)
	var b: = ProgressBar.new()
	b.custom_minimum_size = Vector2(w, 12)
	b.show_percentage = false
	b.value = v
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var f: = StyleBoxFlat.new()
	f.bg_color = col
	b.add_theme_stylebox_override("fill", f)
	h.add_child(b)

func refresh() -> void :
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	_lbl(body, "Mahalle", 34, HUD.ACCENT)
	var esnaf_trust: = _group_avg("esnaf", "guven")
	var g: = GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 40)
	body.add_child(g)
	for row in [["Mahalle itibarı", "%d  (−100..100)" % Game.rep_mahalle], ["Sokak şöhreti", "%d / 100" % Game.rep_sokak], 
			["Polis şüphesi", "%d / 100" % int(main.police.suspicion)], ["Esnafın güveni", "%d / 100" % int(esnaf_trust)], 
			["Unvan", Game.rep_title()], ["Aranma", "★".repeat(Game.wanted) if Game.wanted > 0 else "Yok"]]:
		_lbl(g, row[0], 18, Color(0.85, 0.85, 0.9))
		_lbl(g, row[1], 18)
	_lbl(body, "Gruplarla ilişkiler", 24, HUD.ACCENT)
	var gg: = GridContainer.new()
	gg.columns = 4
	gg.add_theme_constant_override("h_separation", 24)
	body.add_child(gg)
	for k in GROUP_NAMES:
		_lbl(gg, GROUP_NAMES[k], 17)
		_meter(gg, "Güven", _group_avg(k, "guven"), Color(0.3, 0.75, 0.4))
		_meter(gg, "Korku", _group_avg(k, "korku"), Color(0.6, 0.4, 0.9))
		_meter(gg, "Saygı", _group_avg(k, "saygi"), Color(0.95, 0.75, 0.2))
	_lbl(body, "Tanıdıkların", 24, HUD.ACCENT)
	var known: Array = []
	for n in main.npcs:
		if is_instance_valid(n) and n.role != "polis" and (n.story_action != "" or not n.memory.is_empty() or n.last_social_day >= 0):
			known.append(n)
	if known.is_empty():
		_lbl(body, "Henüz kimseyle tanışmadın.", 17, Color(1, 1, 1, 0.6))
	for n in known:
		var box: = HBoxContainer.new()
		box.add_theme_constant_override("separation", 14)
		body.add_child(box)
		var nm: = _lbl(box, "%s\n%s · %s" % [n.npc_name, n.role_text(), n.mood_text()], 16)
		nm.custom_minimum_size = Vector2(210, 0)
		var col1: = VBoxContainer.new()
		box.add_child(col1)
		_meter(col1, "Güven", n.guven, Color(0.3, 0.75, 0.4), 90)
		_meter(col1, "Saygı", n.saygi, Color(0.95, 0.75, 0.2), 90)
		var col2: = VBoxContainer.new()
		box.add_child(col2)
		_meter(col2, "Korku", n.korku, Color(0.6, 0.4, 0.9), 90)
		_meter(col2, "Öfke", n.ofke, Color(0.9, 0.25, 0.2), 90)
		var col3: = VBoxContainer.new()
		box.add_child(col3)
		_meter(col3, "Moral", n.moral, Color(0.35, 0.6, 0.95), 90)
		var m: Dictionary = n.strongest_memory()
		var mem: String = "Hatırladığı: " + (DialogueDB.EVENT_TEXT.get(m["t"], m["t"]) + (" (duymuş)" if m.get("h", false) else "") if not m.is_empty() else "—")
		var ml: = _lbl(box, mem, 14, Color(1, 1, 1, 0.65))
		ml.custom_minimum_size = Vector2(200, 0)
		ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl(body, "\nTab ile kapat", 15, Color(1, 1, 1, 0.5))

func _group_avg(group: String, key: String) -> float:
	var total: = 0.0
	var count: = 0
	for n in main.npcs:
		if is_instance_valid(n) and n.group == group:
			total += float(n.get(key))
			count += 1
	return total / count if count > 0 else 0.0

func _unhandled_input(event: InputEvent) -> void :
	if panel.visible and (event.is_action_pressed("relations") or event.is_action_pressed("pause")):
		toggle()
		get_viewport().set_input_as_handled()
