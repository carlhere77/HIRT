class_name HUD
extends CanvasLayer


signal abandon_pressed

var root: Control
var money_lbl: Label
var rep_lbl: Label
var time_lbl: Label
var wanted_lbl: Label
var objective_lbl: Label
var prompt_lbl: Label
var notify_box: VBoxContainer
var stamina_bar: ProgressBar
var minimap: Minimap
var abandon_btn: Button
var speed_lbl: Label
var nav_lbl: Label
var fps_lbl: Label
var hint_lbl: Label
var health_bar: ProgressBar
var suspicion_lbl: Label
var subtitle_lbl: Label
var status_lbl: Label
var zone_lbl: Label
var war_lbl: Label
var top_box: VBoxContainer
var stealth_lbl: Label
var dmg_rect: ColorRect
var side_lbl: Label
var _sub_t: = 0.0
var suspicion: = 0.0

var dialog_panel: PanelContainer
var dialog_title: Label
var dialog_text: Label
var dialog_product_image: TextureRect
var dialog_choices: VBoxContainer
var _dialog_callbacks: Array = []

const ACCENT: = Color(1.0, 0.78, 0.25)


class Crosshair extends Control:
	var spread: = 6.0
	var hit: = 0.0
	var head: = false
	var kill: = 0.0
	var target_on: = false
	var reloading: = false
	func _draw() -> void :
		var c: = get_viewport_rect().size * 0.5 - global_position
		var g: = 4.0 + spread * 3.2
		var col: = Color(1, 0.35, 0.3, 0.95) if target_on else Color(1, 1, 1, 0.9)
		var sh: = Color(0, 0, 0, 0.6)
		for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			draw_line(c + d * g + Vector2(1, 1), c + d * (g + 12.0) + Vector2(1, 1), sh, 4.0)
			draw_line(c + d * g, c + d * (g + 12.0), col, 2.5)
		draw_circle(c, 1.6, col)
		if hit > 0.0:
			var hc: = Color(1, 0.85, 0.2, clampf(hit * 6.0, 0, 1)) if head else Color(1, 0.25, 0.2, clampf(hit * 6.0, 0, 1))
			for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
				draw_line(c + d * 6.0, c + d * (16.0 if head else 13.0), hc, 3.5 if head else 2.5)
		if kill > 0.0:
			var kc: = Color(1, 0.15, 0.1, clampf(kill * 3.0, 0, 1))
			for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
				draw_line(c + d * 9.0, c + d * 22.0, kc, 4.0)
		if reloading:
			draw_arc(c, 18.0, 0, TAU, 32, Color(1, 0.85, 0.3, 0.8), 2.0)

var crosshair: Crosshair
var scope_ov: ScopeOverlay
var ammo_lbl: Label

func update_gun(player: Node) -> void :
	var hs: = "%d|%s" % [Game.hot_sel, ",".join(PackedStringArray(Game.hotbar))]
	for hg in Game.hotbar:
		if hg != "" and Game.is_gun(hg):
			hs += "|%d/%d" % [Game.mag_of(hg), Game.reserve(hg)]
	if hs != _hot_sig:
		_hot_sig = hs
		refresh_hotbar()
	var gun: bool = Game.is_gun(Game.equipped) and player.vehicle == null and not dialog_open()
	crosshair.visible = gun and _started_view()
	var sc: bool = gun and crosshair.visible and player.main.cam.scoped
	scope_ov.visible = sc
	if sc:
		crosshair.visible = false
		var wd: Dictionary = Game.ITEMS[Game.equipped]
		var cam3: Camera3D = player.main.cam.camera
		var mr: float = float(wd["menzil"])
		var qq: = PhysicsRayQueryParameters3D.create(cam3.global_position, cam3.global_position - cam3.global_transform.basis.z * mr * 2.0, 1 | (1 << 2) | (1 << 3))
		qq.exclude = [player.get_rid()]
		var hh: Dictionary = player.get_world_3d().direct_space_state.intersect_ray(qq)
		scope_ov.range_m = -1.0 if hh.is_empty() else cam3.global_position.distance_to(hh["position"])
		scope_ov.max_range = mr
		scope_ov.mag = float(CameraRig.SCOPE_MAGS[player.main.cam.scope_idx])
		var tt: = Time.get_ticks_msec() / 1000.0
		var sway: = 0.0 if player.crouching else 1.0
		scope_ov.breath = Vector2(sin(tt * 0.9), sin(tt * 1.7) * 0.5) * 3.0 * sway
		scope_ov.queue_redraw()
	ammo_lbl.visible = crosshair.visible
	if not gun:
		return
	var w: Dictionary = Game.ITEMS[Game.equipped]
	var moving: bool = Vector2(player.velocity.x, player.velocity.z).length() > 1.0
	crosshair.spread = float(w["dagilim"]) * (1.0 if player.aiming else 2.3) * (1.7 if moving else 1.0) * player.melee.vit.aim_spread_mult() + player._bloom
	crosshair.hit = player.last_hit_marker
	crosshair.head = player.last_hit_head
	crosshair.kill = player.last_kill_marker
	crosshair.target_on = player.aim_on_enemy
	player.last_hit_marker = maxf(0.0, player.last_hit_marker - get_process_delta_time())
	player.last_kill_marker = maxf(0.0, player.last_kill_marker - get_process_delta_time())
	crosshair.reloading = player.is_reloading()
	crosshair.modulate.a = 1.0 if player.aiming else 0.55
	crosshair.queue_redraw()
	ammo_lbl.text = "%s   %d / %d" % [w["ad"], Game.mag_of(Game.equipped), Game.reserve(Game.equipped)]
	ammo_lbl.add_theme_color_override("font_color", Color(1, 0.4, 0.3) if Game.mag_of(Game.equipped) == 0 else Color(1, 1, 1))

func _started_view() -> bool:
	return root.visible

func _ready() -> void :
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_build_info()
	scope_ov = ScopeOverlay.new()
	scope_ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	scope_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scope_ov.visible = false
	root.add_child(scope_ov)
	crosshair = Crosshair.new()
	crosshair.set_anchors_preset(Control.PRESET_FULL_RECT)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crosshair.visible = false
	root.add_child(crosshair)
	ammo_lbl = _label(root, 26, Color(1, 1, 1))
	ammo_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ammo_lbl.position = Vector2(-470, -150)
	ammo_lbl.size = Vector2(440, 40)
	ammo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo_lbl.anchor_left = 1.0
	ammo_lbl.anchor_top = 1.0
	ammo_lbl.anchor_right = 1.0
	ammo_lbl.anchor_bottom = 1.0
	ammo_lbl.offset_left = -470
	ammo_lbl.offset_top = -150
	ammo_lbl.offset_right = -30
	ammo_lbl.offset_bottom = -110
	ammo_lbl.visible = false
	_build_dialog()
	Game.money_changed.connect( func(v): money_lbl.text = "%d ₺" % v)
	Game.reputation_changed.connect( func(_a, _b): _update_rep())
	Game.body_changed.connect(_update_rep)
	Game.wanted_changed.connect(_on_wanted)
	Game.notify.connect(show_notify)
	Game.stamina_changed.connect( func(v): stamina_bar.value = v)
	Settings.applied.connect(_apply_settings)
	money_lbl.text = "%d ₺" % Game.money
	_update_rep()
	_on_wanted(Game.wanted)
	_apply_settings()

func _bar(parent: Control, col: Color, h: float) -> ProgressBar:
	var b: = ProgressBar.new()
	b.custom_minimum_size = Vector2(220, h)
	b.show_percentage = false
	b.max_value = 100
	b.value = 100
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill: = StyleBoxFlat.new()
	fill.bg_color = col
	fill.set_corner_radius_all(4)
	var bg: = StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.55)
	bg.set_corner_radius_all(4)
	b.add_theme_stylebox_override("fill", fill)
	b.add_theme_stylebox_override("background", bg)
	parent.add_child(b)
	return b

func show_subtitle(speaker: String, text: String) -> void :
	if not Settings.get_v("subtitles"):
		return
	subtitle_lbl.text = "%s: %s" % [speaker, text]
	subtitle_lbl.add_theme_font_size_override("font_size", [18, 22, 28][clampi(int(Settings.get_v("subtitle_size")), 0, 2)])
	_sub_t = 3.5

func _apply_settings() -> void :
	minimap.visible = Settings.get_v("show_minimap")
	fps_lbl.visible = Settings.get_v("show_fps")

func _process(delta: float) -> void :
	if fps_lbl.visible:
		fps_lbl.text = "%d FPS" % Engine.get_frames_per_second()
	health_bar.value = Game.health
	if _sub_t > 0.0:
		_sub_t -= delta
		subtitle_lbl.modulate.a = clampf(_sub_t * 2.0, 0.0, 1.0)
	var sus: = int(suspicion / 20.0)
	suspicion_lbl.text = ("Polis şüphesi " + "▮".repeat(sus) + "▯".repeat(5 - sus)) if suspicion >= 5.0 and Game.wanted == 0 else ""

func _label(parent: Control, size_px: int, col: Color = Color.WHITE) -> Label:
	var l: = Label.new()
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

static func panel_style(alpha: float = 0.85) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.07, 0.09, alpha)
	sb.border_color = Color(1, 0.78, 0.25, 0.8)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	return sb

static func place(c: Control, ax: float, ay: float, ox: float, oy: float, w: float, h: float) -> void :
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = ox
	c.offset_top = oy
	c.offset_right = ox + w
	c.offset_bottom = oy + h

func _build_info() -> void :
	var tl: = VBoxContainer.new()
	tl.position = Vector2(18, 12)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tl)
	money_lbl = _label(tl, 34, Color(0.55, 1.0, 0.5))
	rep_lbl = _label(tl, 18)
	time_lbl = _label(tl, 18, Color(0.85, 0.85, 0.9))
	health_bar = _bar(tl, Color(0.9, 0.22, 0.2), 14)
	stamina_bar = ProgressBar.new()
	stamina_bar.custom_minimum_size = Vector2(170, 10)
	stamina_bar.show_percentage = false
	stamina_bar.max_value = 100
	stamina_bar.value = 100
	stamina_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill: = StyleBoxFlat.new()
	fill.bg_color = Color(0.3, 0.75, 1.0)
	fill.set_corner_radius_all(4)
	var bg: = StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.5)
	bg.set_corner_radius_all(4)
	stamina_bar.add_theme_stylebox_override("fill", fill)
	stamina_bar.add_theme_stylebox_override("background", bg)
	tl.add_child(stamina_bar)

	wanted_lbl = _label(root, 40, Color(1, 0.85, 0.2))
	place(wanted_lbl, 0.5, 0.0, -120, 4, 240, 50)
	wanted_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	suspicion_lbl = _label(root, 16, Color(0.6, 0.75, 1.0))
	place(suspicion_lbl, 0.5, 0.0, -140, 48, 280, 22)
	suspicion_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_lbl = _label(root, 22, Color(1, 1, 0.92))
	place(subtitle_lbl, 0.5, 1.0, -450, -200, 900, 60)
	subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_lbl = _label(root, 22, Color(1, 0.92, 0.6))
	place(objective_lbl, 0.5, 0.0, -300, 70, 600, 60)
	objective_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objective_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	notify_box = VBoxContainer.new()
	notify_box.mouse_filter = Control.MOUSE_FILTER_IGNORE

	top_box = VBoxContainer.new()
	top_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_box.add_theme_constant_override("separation", 4)
	place(top_box, 0.5, 0.0, -320, 70, 640, 0)
	root.add_child(top_box)
	objective_lbl.reparent(top_box, false)
	top_box.add_child(notify_box)

	prompt_lbl = _label(root, 26, Color(1, 1, 1))
	place(prompt_lbl, 0.5, 1.0, -350, -130, 700, 40)
	prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	speed_lbl = _label(root, 30, Color(0.9, 0.95, 1))
	place(speed_lbl, 1.0, 1.0, -240, -70, 220, 50)
	speed_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	fps_lbl = _label(root, 16, Color(0.6, 1.0, 0.6))
	place(fps_lbl, 0.0, 1.0, 14, -30, 120, 24)

	hint_lbl = _label(root, 15, Color(1, 1, 1, 0.55))
	place(hint_lbl, 0.0, 1.0, 14, -54, 700, 24)
	hint_lbl.text = "Esc: Menü  P: Telefon  M: Harita  I: Envanter  X: İyileş"
	_build_hotbar()

	status_lbl = _label(root, 20, Color(1, 1, 1))
	place(status_lbl, 0.0, 1.0, 14, -112, 520, 56)
	status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	zone_lbl = _label(root, 18, Color(1, 1, 1))
	place(zone_lbl, 1.0, 0.0, -460, 214, 445, 26)
	zone_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	war_lbl = _label(root, 24, Color(1, 0.45, 0.35))
	war_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	war_lbl.visible = false
	war_lbl.reparent(top_box, false)
	top_box.move_child(war_lbl, 1)
	stealth_lbl = _label(root, 20, Color(1, 1, 1))
	place(stealth_lbl, 0.5, 1.0, -200, -170, 400, 30)
	stealth_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side_lbl = _label(root, 18, Color(0.55, 1.0, 0.6))
	place(side_lbl, 0.0, 0.0, 18, 160, 520, 30)
	dmg_rect = ColorRect.new()
	dmg_rect.color = Color(0.7, 0.0, 0.0, 0.0)
	dmg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dmg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dmg_rect)
	root.move_child(dmg_rect, 0)

	minimap = Minimap.new()
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(minimap)
	place(minimap, 1.0, 0.0, -215, 12, 200, 200)
	nav_lbl = _label(root, 16, Color(1, 0.9, 0.55))
	place(nav_lbl, 1.0, 0.0, -425, 240, 410, 24)
	nav_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	abandon_btn = Button.new()
	abandon_btn.text = "Görevi Bırak"
	abandon_btn.focus_mode = Control.FOCUS_NONE
	abandon_btn.add_theme_font_size_override("font_size", 18)
	abandon_btn.visible = false
	abandon_btn.pressed.connect( func():
		Sfx.ui_click()
		abandon_pressed.emit())
	root.add_child(abandon_btn)
	place(abandon_btn, 1.0, 0.0, -215, 220, 200, 40)


var hot_box: HBoxContainer
var _hot_cells: Array = []
var _hot_icons: Dictionary = {}
var _hot_sig: = ""

func _hot_icon(id: String) -> Texture2D:
	if not _hot_icons.has(id):
		var path: = "res://assets/icons/%s.png" % id
		_hot_icons[id] = load(path) if ResourceLoader.exists(path) else null
	return _hot_icons[id]

func _hot_style(sel: bool) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.12, 0.78) if not sel else Color(0.2, 0.17, 0.06, 0.9)
	sb.border_color = Color(1, 1, 1, 0.28) if not sel else Color(1.0, 0.82, 0.25)
	sb.set_border_width_all(2 if not sel else 3)
	sb.set_corner_radius_all(8)
	return sb

func _build_hotbar() -> void :
	hot_box = HBoxContainer.new()
	hot_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hot_box.add_theme_constant_override("separation", 6)
	hot_box.alignment = BoxContainer.ALIGNMENT_CENTER
	hot_box.anchor_left = 0.5
	hot_box.anchor_right = 0.5
	hot_box.anchor_top = 1.0
	hot_box.anchor_bottom = 1.0
	hot_box.offset_left = -178
	hot_box.offset_right = 178
	hot_box.offset_top = -84
	hot_box.offset_bottom = -18
	root.add_child(hot_box)
	for i in 5:
		var cell: = PanelContainer.new()
		cell.custom_minimum_size = Vector2(66, 66)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_theme_stylebox_override("panel", _hot_style(false))
		hot_box.add_child(cell)
		var icon: = TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(icon)
		var name_lbl: = Label.new()
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_lbl.add_theme_font_size_override("font_size", 11)
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cell.add_child(name_lbl)
		var num: = Label.new()
		num.text = str(i + 1)
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		num.add_theme_font_size_override("font_size", 14)
		num.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
		num.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		num.add_theme_constant_override("outline_size", 4)
		num.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		num.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		cell.add_child(num)
		var cnt: = Label.new()
		cnt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt.add_theme_font_size_override("font_size", 15)
		cnt.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		cnt.add_theme_constant_override("outline_size", 5)
		cnt.size_flags_horizontal = Control.SIZE_SHRINK_END
		cnt.size_flags_vertical = Control.SIZE_SHRINK_END
		cell.add_child(cnt)
		_hot_cells.append([cell, icon, name_lbl, cnt])
	Game.inventory_changed.connect(refresh_hotbar)
	refresh_hotbar()

func refresh_hotbar() -> void :
	if hot_box == null:
		return
	for i in 5:
		var id: String = Game.hotbar[i]
		var c: Array = _hot_cells[i]
		var sel: bool = Game.hot_sel == i
		(c[0] as PanelContainer).add_theme_stylebox_override("panel", _hot_style(sel))
		var tex: Texture2D = _hot_icon(id) if id != "" else null
		(c[1] as TextureRect).texture = tex
		(c[2] as Label).text = "" if (id == "" or tex != null) else str(Game.ITEMS[id]["ad"])
		var n: = int(Game.inventory.get(id, 0)) if id != "" else 0
		var ct: = ""
		if id != "" and Game.is_gun(id):
			ct = "%d/%d" % [Game.mag_of(id), Game.reserve(id)]
		elif n > 1:
			ct = "x%d" % n
		(c[3] as Label).text = ct

func _update_rep() -> void :
	rep_lbl.text = "%s  |  Mahalle: %d  Sokak: %d" % [Game.rep_title(), Game.rep_mahalle, Game.rep_sokak]

func _on_wanted(level: int) -> void :
	var s: = ""
	for i in Game.MAX_WANTED:
		s += "★" if i < level else "☆"
	wanted_lbl.text = s
	wanted_lbl.modulate = Color(1, 1, 1, 1.0 if level > 0 else 0.35)

func set_time(text: String) -> void :
	time_lbl.text = text

func set_objective(text: String) -> void :
	if text.begins_with("İpucu") and not Settings.get_v("show_hints"):
		text = ""
	objective_base = text
	objective_lbl.text = text
	objective_lbl.visible = text != ""
	abandon_btn.visible = false


var objective_base: = ""
func set_objective_distance(m: float) -> void :
	if objective_base == "" or objective_lbl == null:
		return
	objective_lbl.text = objective_base + ("  ·  %d m" % int(m) if m >= 0.0 else "")


var _banner: Label = null
var _banner_sub: Label = null
func show_banner(top: String, sub: String, col: Color = Color(1.0, 0.82, 0.25)) -> void :
	if root == null:
		return
	if _banner == null:
		_banner = _label(root, 44, col)
		place(_banner, 0.5, 0.3, -500, -40, 1000, 60)
		_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_banner.add_theme_constant_override("outline_size", 10)
		_banner.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
		_banner_sub = _label(root, 24, Color(1, 1, 1))
		place(_banner_sub, 0.5, 0.3, -500, 22, 1000, 40)
		_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_banner_sub.add_theme_constant_override("outline_size", 8)
		_banner_sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_banner.text = tr(top)
	_banner.add_theme_color_override("font_color", col)
	_banner_sub.text = sub
	for l in [_banner, _banner_sub]:
		l.visible = true
		l.modulate.a = 0.0
		var tw: Tween = (l as Label).create_tween()
		tw.tween_property(l, "modulate:a", 1.0, 0.35)
		tw.tween_interval(2.6)
		tw.tween_property(l, "modulate:a", 0.0, 0.6)


func set_status(weapon: String, crew: int, zone: String, war: String, crouch: bool, stealth: float) -> void :
	var t: = "Silah: %s" % weapon
	var heal: int = Game.heal_count()
	if heal > 0:
		t += "   İyileştirici: %d" % heal
	t += "\nEkip: %d/3" % crew
	if crouch:
		t += "   [EĞİLİYOR]"
	status_lbl.text = t
	if zone != "":
		var owner: String = Game.zones.get(zone, "")
		var ours: bool = owner == "biz"
		zone_lbl.text = zone + (" · Hırt Ekibi" if ours else (" · Kartallar" if owner == "kartal" else " · Çakallar"))
		zone_lbl.add_theme_color_override("font_color", Color(0.5, 1, 0.55) if ours else (Color(1, 0.65, 0.3) if owner == "kartal" else Color(1, 0.45, 0.4)))
	else:
		zone_lbl.text = ""
	if war_lbl.text != war:
		war_lbl.text = war
		war_lbl.visible = war != ""
	if stealth >= 1.0:
		stealth_lbl.text = "! FARK EDİLDİN !"
		stealth_lbl.add_theme_color_override("font_color", Color(1, 0.25, 0.2))
	elif stealth > 0.15:
		var n: = int(stealth * 10.0)
		stealth_lbl.text = "Şüphe " + "▮".repeat(n) + "▯".repeat(10 - n)
		stealth_lbl.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	elif crouch:
		stealth_lbl.text = "Gizli"
		stealth_lbl.add_theme_color_override("font_color", Color(0.6, 0.85, 1.0))
	else:
		stealth_lbl.text = ""

var uzi_lbl: Label
func set_uzi_objective(text: String) -> void :
	if uzi_lbl == null and side_lbl != null:
		uzi_lbl = _label(side_lbl.get_parent(), 18, Color(0.85, 0.6, 1.0))
		place(uzi_lbl, 0.0, 0.0, 18, 190, 620, 30)
	if uzi_lbl:
		uzi_lbl.text = text


var race_lbl: Label = null
func set_race_info(text: String) -> void :
	if race_lbl == null:
		if text == "" or side_lbl == null:
			return
		race_lbl = _label(side_lbl.get_parent(), 22, Color(1.0, 0.85, 0.2))
		place(race_lbl, 0.0, 0.0, 18, 222, 760, 34)
	race_lbl.text = text
	race_lbl.visible = text != ""

func set_side_objective(text: String) -> void :
	if side_lbl:
		side_lbl.text = text


var _fade_rect: ColorRect
func fade_in(dur: float) -> void :
	if _fade_rect == null:
		_fade_rect = ColorRect.new()
		_fade_rect.color = Color.BLACK
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_fade_rect)
	_fade_rect.visible = true
	_fade_rect.modulate.a = 1.0
	var tw: = _fade_rect.create_tween()
	tw.tween_interval(0.15)
	tw.tween_property(_fade_rect, "modulate:a", 0.0, dur)
	tw.tween_callback( func(): _fade_rect.visible = false)

func flash_damage() -> void :
	dmg_rect.color.a = 0.28
	var tw: = dmg_rect.create_tween()
	tw.tween_property(dmg_rect, "color:a", 0.0, 0.5)

func set_prompt(text: String) -> void :
	prompt_lbl.text = text

func show_notify(text: String) -> void :
	var l: = _label(notify_box, 22, Color(1, 1, 1))
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(600, 0)
	var tw: = l.create_tween()
	tw.tween_interval(3.2)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(l.queue_free)
	var extra: = notify_box.get_child_count() - 4
	for i in maxi(0, extra):
		var old: = notify_box.get_child(0)
		notify_box.remove_child(old)
		old.queue_free()

func set_gameplay_visible(v: bool) -> void :
	root.visible = v


func _build_dialog() -> void :
	dialog_panel = PanelContainer.new()
	dialog_panel.add_theme_stylebox_override("panel", panel_style())
	dialog_panel.custom_minimum_size = Vector2(780, 0)
	dialog_panel.visible = false
	add_child(dialog_panel)
	place(dialog_panel, 0.5, 1.0, -390, -110, 780, 0)
	dialog_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	dialog_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	dialog_panel.add_child(v)
	dialog_title = _label(v, 28, ACCENT)
	dialog_text = _label(v, 22)
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.custom_minimum_size = Vector2(736, 0)
	dialog_product_image = TextureRect.new()
	dialog_product_image.custom_minimum_size = Vector2(736, 240)
	dialog_product_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dialog_product_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dialog_product_image.visible = false
	v.add_child(dialog_product_image)
	dialog_choices = VBoxContainer.new()
	dialog_choices.add_theme_constant_override("separation", 6)
	v.add_child(dialog_choices)



func show_dialog(title: String, text: String, choices: Array) -> void :
	dialog_title.text = title
	dialog_text.text = text

	var vid: String = DialogVoice.id_for(text)
	if vid != "":
		IntroVoice.play(self, vid)
	dialog_text.add_theme_font_size_override("font_size", 22)
	dialog_product_image.visible = false
	dialog_product_image.texture = null
	for c in dialog_choices.get_children():
		dialog_choices.remove_child(c)
		c.queue_free()
	if choices.is_empty():
		choices = [["Tamam", Callable()]]
	_dialog_callbacks.clear()
	var i: = 0

	var has_icons: = false
	for ch0 in choices:
		if ch0.size() > 2 and ch0[2] is Texture2D:
			has_icons = true
	var holder: Container = dialog_choices
	var cols: = 3 if choices.size() > 9 else 2
	if has_icons and choices.size() > 4:
		var grid: = GridContainer.new()
		grid.columns = cols
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 6)
		dialog_choices.add_child(grid)
		holder = grid
	var first_btn: Button = null
	for ch in choices:
		i += 1
		var b: = Button.new()
		b.text = "%d.  %s" % [i, ch[0]]
		b.focus_mode = Control.FOCUS_ALL
		b.custom_minimum_size = Vector2(0, 46)
		b.add_theme_font_size_override("font_size", 21)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var cb: Callable = ch[1]

		if ch.size() > 2 and ch[2] is Texture2D:
			b.icon = ch[2]
			b.expand_icon = false

			b.add_theme_constant_override("icon_max_width", 56)
			b.custom_minimum_size = Vector2(0, 64)
			b.add_theme_constant_override("h_separation", 12)
		if holder != dialog_choices:
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(370 if cols == 3 else 540, 64 if b.icon != null else 46)
			b.add_theme_font_size_override("font_size", 17)
			b.clip_text = true
		_dialog_callbacks.append(cb)
		var idx: = i - 1
		b.pressed.connect( func(): choose(idx))
		b.mouse_entered.connect(Sfx.ui_hover)
		holder.add_child(b)
		if first_btn == null:
			first_btn = b
	if holder != dialog_choices:
		if cols == 3:
			place(dialog_panel, 0.5, 1.0, -610, -40, 1220, 0)
		else:
			place(dialog_panel, 0.5, 1.0, -560, -60, 1120, 0)
	else:
		place(dialog_panel, 0.5, 1.0, -390, -110, 780, 0)
	dialog_panel.visible = true
	prompt_lbl.visible = false
	if first_btn != null:
		HUD.safe_focus.call_deferred(first_btn as Control)
	get_tree().paused = true

func show_product_dialog(title: String, text: String, image: Texture2D, choices: Array) -> void :
	show_dialog(title, text, choices)
	dialog_text.add_theme_font_size_override("font_size", 22 if image != null else 27)
	dialog_product_image.texture = image
	dialog_product_image.visible = image != null

func choose(idx: int) -> void :
	if not dialog_panel.visible or idx < 0 or idx >= _dialog_callbacks.size():
		return
	Sfx.ui_click()
	var cb: Callable = _dialog_callbacks[idx]
	hide_dialog()
	if cb.is_valid():
		cb.call()

func hide_dialog() -> void :
	dialog_panel.visible = false
	IntroVoice.stop()
	prompt_lbl.visible = true
	get_tree().paused = false

func dialog_open() -> bool:
	return dialog_panel.visible

func _unhandled_input(event: InputEvent) -> void :
	if not dialog_panel.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.physical_keycode
		if k >= KEY_1 and k <= KEY_9:
			choose(k - KEY_1)
			get_viewport().set_input_as_handled()
		elif _dialog_callbacks.size() == 1 and (k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE or k == KEY_E or k == KEY_ESCAPE):
			choose(0)
			get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_A and _dialog_callbacks.size() == 1:
			choose(0)
			get_viewport().set_input_as_handled()


static func safe_focus(c: Variant) -> void :
	if is_instance_valid(c) and c is Control and c.is_inside_tree() and c.is_visible_in_tree() and c.focus_mode != Control.FOCUS_NONE:
		c.grab_focus()
