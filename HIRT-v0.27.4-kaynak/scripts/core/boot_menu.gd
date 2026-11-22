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
	if TrailerDirector.requested():
		# v0.70.0: fragman çekim modu — lobide tıklama beklemeden yeni oyuna geç (kayıt yazılmaz, intro yok)
		Engine.set_meta("hirt_trailer", true)
		Settings.set_v("intro_cine", false, false)
		_start.call_deferred("new")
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
		_progress_label.text = "Oyun hazırlanıyor: %%%d" % int(round(_lobby_progress * 100.0))
		await get_tree().process_frame
		if not is_inside_tree():
			return
	menus.transition( func():
		Game.set_meta("pending", pending)

		Game.set_meta("boot_assets", _prepared_assets)
		get_tree().change_scene_to_file("res://scenes/main.tscn"))

# v0.27.7: Lobide beklerken oyunun ağır kısmı önceden yüklenir (oyun sahnesi ve tüm scriptler, dokular, sesler,
# hazır araba modelleri). Devam Et / Yeni Oyun'a basınca yükleme %40'tan başlar; binalar ancak o zaman kurulur.
const LOBBY_START: = 0.25
const LOBBY_END: = 0.40   # v0.29.0: lobide yalnızca %15 (bina kurulmaz, sadece kaynak dosyaları)

func _collect(dir: String, exts: Array, out: Array[String]) -> void:
	var d: = DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		var fn: = f.trim_suffix(".remap").trim_suffix(".import")
		if exts.has(fn.get_extension()) and not out.has(dir + "/" + fn):
			out.append(dir + "/" + fn)

func _prepare_lobby() -> void :
	var paths: Array[String] = ["res://scenes/main.tscn"]
	for model_id in CarModels.ALL_MODELS:
		paths.append("res://assets/baked_cars/%s.res" % model_id)
	_collect("res://assets/tex", ["png", "jpg"], paths)
	_collect("res://assets/icons", ["png"], paths)
	_collect("res://assets/sfx_baked", ["ogg", "wav"], paths)
	_collect("res://assets/sfx_cine", ["ogg", "wav"], paths)
	_collect("res://assets/fx", ["png"], paths)
	var pending: Array[String] = []
	for path in paths:
		if ResourceLoader.exists(path) and ResourceLoader.load_threaded_request(path, "", true) == OK:
			pending.append(path)
	var total: = maxi(1, pending.size())
	while not pending.is_empty():
		var done_sum: = 0.0
		var still: Array[String] = []
		for path in pending:
			var fraction: Array = []
			var status: = ResourceLoader.load_threaded_get_status(path, fraction)
			if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				still.append(path)
				done_sum += float(fraction[0]) if not fraction.is_empty() else 0.0
			else:
				if status == ResourceLoader.THREAD_LOAD_LOADED:
					var resource: = ResourceLoader.load_threaded_get(path)
					if resource:
						_prepared_assets.append(resource)
		pending = still
		var finished: = float(total - pending.size()) + done_sum
		_lobby_progress = LOBBY_START + (LOBBY_END - LOBBY_START) * finished / float(total)
		_update_lobby_progress()
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_lobby_ready = true
	_lobby_progress = LOBBY_END
	_update_lobby_progress()
	if OS.has_environment("HIRT_FAST_BOOT_PROBE"):
		print("FAST_BOOT_LOBBY_READY %d ms (%d kaynak)" % [Time.get_ticks_msec(), _prepared_assets.size()])

func _update_lobby_progress() -> void :
	if not _starting:
		_progress_label.text = "Hazırlık %%%d" % int(round(_lobby_progress * 100.0)) if not _lobby_ready else "Hazır %%%d" % int(round(_lobby_progress * 100.0))

func _unhandled_input(event: InputEvent) -> void :
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		menus.back()
		get_viewport().set_input_as_handled()
