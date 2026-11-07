extends Control

var menus: Menus
var _progress_label: Label
var _prepared_assets: Array[Resource] = []
var _lobby_progress: = 0.25
var _lobby_ready: = false
var _starting: = false

func _ready() -> void :
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var image: = TextureRect.new()
	image.set_anchors_preset(Control.PRESET_FULL_RECT)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.texture = load("res://assets/menu_background.png")
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(image)
	menus = Menus.new()
	add_child(menus)
	menus.request.connect(_on_request)
	menus.show_main()
	_progress_label = Label.new()
	_progress_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_progress_label.position = Vector2(-205, -43)
	_progress_label.size = Vector2(185, 26)
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_progress_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_label.add_theme_font_size_override("font_size", 15)
	_progress_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	_progress_label.text = "Hazırlık %25"
	var overlay: = CanvasLayer.new()
	overlay.layer = 21
	add_child(overlay)
	overlay.add_child(_progress_label)
	call_deferred("_prepare_lobby")
	if OS.has_environment("HIRT_DEMO_CHECK"):
		print("DEMO_ACTIVE ", DemoGate.enabled())
	if OS.has_environment("HIRT_FAST_BOOT_PROBE"):
		print("FAST_BOOT_MENU %d ms" % Time.get_ticks_msec())

func _on_request(action: String, value: Variant) -> void :
	match action:
		"new_game": _start("new")
		"continue", "load": _start("load:%d" % int(value))
		"quit":
			Settings.save()
			get_tree().quit()
		"recommend_profile":
			menus.show_notice("Grafik önerisi oyuna girdikten sonra ölçülebilir.")

func _start(pending: String) -> void :
	if _starting:
		return
	_starting = true
	_enter_when_ready(pending)

func _enter_when_ready(pending: String) -> void :
	while not _lobby_ready:
		_progress_label.text = "Yeni oyun hazırlanıyor: %%%d" % int(round(_lobby_progress * 100.0))
		await get_tree().process_frame
		if not is_inside_tree():
			return
	menus.transition( func():
		Game.set_meta("pending", pending)

		Game.set_meta("boot_assets", _prepared_assets)
		get_tree().change_scene_to_file("res://scenes/main.tscn"))

func _prepare_lobby() -> void :
	var paths: Array[String] = []
	for model_id in CarModels.ALL_MODELS:
		paths.append("res://assets/baked_cars/%s.res" % model_id)
	for index in paths.size():
		var path: String = paths[index]
		if ResourceLoader.exists(path) and ResourceLoader.load_threaded_request(path) == OK:
			while true:
				var fraction: Array = []
				var status: = ResourceLoader.load_threaded_get_status(path, fraction)
				if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
					if status == ResourceLoader.THREAD_LOAD_LOADED:
						var resource: = ResourceLoader.load_threaded_get(path)
						if resource:
							_prepared_assets.append(resource)
					break
				_lobby_progress = 0.25 + 0.25 * (float(index) + float(fraction[0]) if not fraction.is_empty() else float(index)) / float(paths.size())
				_update_lobby_progress()
				await get_tree().process_frame
				if not is_inside_tree():
					return
		_lobby_progress = 0.25 + 0.25 * float(index + 1) / float(paths.size())
		_update_lobby_progress()
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_lobby_ready = true
	_lobby_progress = 0.5
	_update_lobby_progress()
	if OS.has_environment("HIRT_FAST_BOOT_PROBE"):
		print("FAST_BOOT_LOBBY_READY %d ms" % Time.get_ticks_msec())

func _update_lobby_progress() -> void :
	if not _starting:
		_progress_label.text = "Hazırlık %%%d" % int(round(_lobby_progress * 100.0))

func _unhandled_input(event: InputEvent) -> void :
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		menus.back()
		get_viewport().set_input_as_handled()
