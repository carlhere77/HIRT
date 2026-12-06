class_name MissionCutscene
extends Node







var main: Node
var active: = false
var cam: Camera3D
var _layer: CanvasLayer
var _top: ColorRect
var _bot: ColorRect
var _title: Label
var _sub: Label
var _speaker: Label
var _line: Label
var _skip: Label
var _shots: Array = []
var _i: = -1
var _t: = 0.0
var _total: = 0.0
var _on_done: Callable
var _hud_was: = true
var _bars: = 0.0
var _ending: = false
var _hidden: Array = []

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS

func setup(m: Node) -> void :
	main = m

func _build_ui() -> void :
	_layer = CanvasLayer.new()
	_layer.layer = 40
	add_child(_layer)
	_top = ColorRect.new()
	_top.color = Color.BLACK
	_bot = ColorRect.new()
	_bot.color = Color.BLACK
	for r in [_top, _bot]:
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer.add_child(r)
	_title = _mk_label(64, Color(0.95, 0.2, 0.12))
	_title.add_theme_constant_override("outline_size", 10)
	_sub = _mk_label(24, Color(0.95, 0.92, 0.85))
	_speaker = _mk_label(19, Color(1.0, 0.75, 0.2))
	_line = _mk_label(21, Color(1, 1, 1))
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_skip = _mk_label(16, Color(1, 1, 1, 0.55))
	_skip.text = "Geç: [E] / [Boşluk]"
	_skip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func _mk_label(size: int, col: Color) -> Label:
	var l: = Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(l)
	return l

func _layout() -> void :
	var vs: Vector2 = _layer.get_viewport().get_visible_rect().size
	var h: = vs.y * 0.14 * _bars
	_top.position = Vector2(0, 0)
	_top.size = Vector2(vs.x, h)
	_bot.position = Vector2(0, vs.y - h)
	_bot.size = Vector2(vs.x, h)
	_title.position = Vector2(0, vs.y * 0.22)
	_title.size = Vector2(vs.x, 80)
	_sub.position = Vector2(0, vs.y * 0.22 + 84)
	_sub.size = Vector2(vs.x, 34)
	_speaker.position = Vector2(vs.x * 0.12, vs.y - h + 6)
	_speaker.size = Vector2(vs.x * 0.76, 26)
	_line.position = Vector2(vs.x * 0.12, vs.y - h + 32)
	_line.size = Vector2(vs.x * 0.76, maxf(h - 36, 30))
	_skip.position = Vector2(vs.x - 260, h - 30)
	_skip.size = Vector2(240, 24)


func play(title: String, subtitle: String, shots: Array, on_done: Callable) -> void :
	if active:
		return
	if _layer == null:
		_build_ui()
	active = true
	_ending = false
	Game.set_meta("cutscene", true)
	_shots = shots
	_on_done = on_done
	_i = -1
	_t = 0.0
	_total = 0.0
	_bars = 0.0
	_title.text = title
	_sub.text = subtitle
	_title.modulate.a = 0.0
	_sub.modulate.a = 0.0
	_speaker.text = ""
	_line.text = ""
	_layer.visible = true
	if cam == null:
		cam = Camera3D.new()
		cam.fov = 55.0
		cam.far = 400.0
		main.add_child(cam)
	cam.make_current()
	if main.player:
		if main.get("lunapark") != null:
			main.lunapark.force_exit()   # v0.91.0: ara sahne başlarken lunaparktaki aletten güvenle in
		main.player.frozen = true
		main.player.velocity = Vector3.ZERO
	_hud_was = main.hud.visible
	main.hud.visible = false
	_hidden.clear()
	for n in [main.missions.marker if main.missions else null, main.get("_wp_beam")]:
		if n != null and is_instance_valid(n) and n.visible:
			n.visible = false
			_hidden.append(n)
	_next_shot()

func _next_shot() -> void :
	_i += 1
	_t = 0.0
	if _i >= _shots.size():
		_finish()
		return
	var s: Dictionary = _shots[_i]
	_speaker.text = str(s.get("name", ""))
	_line.text = str(s.get("line", ""))
	var who: Variant = s.get("who", null)
	if who != null and is_instance_valid(who) and s.get("line", "") != "":

		if who.get("model") != null:
			who.model.talk(minf(float(s.get("dur", 3.0)), 2.5))
			Sfx.babble_at(who.global_position, who, false)
		if s.has("pose") and who.get("model") != null:
			who.model.set_pose(str(s["pose"]), float(s.get("dur", 3.0)))
	_apply_cam(0.0)

func _apply_cam(k: float) -> void :
	var s: Dictionary = _shots[_i]
	var e: = k * k * (3.0 - 2.0 * k)
	var from: Vector3 = s["from"]
	var to: Vector3 = s.get("to", from)
	var look: Vector3 = s["look"]
	var look2: Vector3 = s.get("look_to", look)
	cam.global_position = from.lerp(to, e)
	var lp: = look.lerp(look2, e)
	if cam.global_position.distance_to(lp) > 0.05:
		cam.look_at(lp, Vector3.UP)

func _process(delta: float) -> void :
	if not active and not _ending:
		return
	_total += delta
	_bars = minf(1.0, _bars + delta * 2.5) if not _ending else maxf(0.0, _bars - delta * 3.0)
	_layout()
	if _ending:
		if _bars <= 0.0:
			_layer.visible = false
			_ending = false
		return

	var ta: = clampf((_total - 0.4) * 2.0, 0.0, 1.0) * clampf((3.6 - _total) * 1.5, 0.0, 1.0)
	_title.modulate.a = ta
	_sub.modulate.a = ta
	if _i < 0 or _i >= _shots.size():
		return
	var s: Dictionary = _shots[_i]
	var dur: float = float(s.get("dur", 3.0))
	_t += delta
	_apply_cam(clampf(_t / dur, 0.0, 1.0))
	if _t >= dur:
		_next_shot()

func _unhandled_input(event: InputEvent) -> void :
	if not active:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("pause") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		skip()

func skip() -> void :
	if active:
		_finish()

func _finish() -> void :
	_ending = true
	active = false
	_speaker.text = ""
	_line.text = ""
	_title.modulate.a = 0.0
	_sub.modulate.a = 0.0
	Game.remove_meta("cutscene")
	if main.player:
		main.player.frozen = false
	main.hud.visible = _hud_was
	for n in _hidden:
		if is_instance_valid(n):
			n.visible = true
	_hidden.clear()
	if main.cam and main.cam.camera:
		main.cam.camera.make_current()

	set_process(true)
	if _on_done.is_valid():
		_on_done.call()


static func running() -> bool:
	return Game.has_meta("cutscene")
