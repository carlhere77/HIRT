class_name MPSohbet
extends Control
## Çok oyunculu sohbet kutusu: Enter ile yaz, Enter gönder, Esc kapat. Son mesajlar sol altta solarak durur.

var main: Node
var _liste: VBoxContainer
var _satir: LineEdit
var _acik: = false
var _mouse_once: = Input.MOUSE_MODE_CAPTURED

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_liste = VBoxContainer.new()
	_liste.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_liste.alignment = BoxContainer.ALIGNMENT_END
	add_child(_liste)
	HUD.place(_liste, 0.0, 1.0, 16, -360, 520, 200)
	_satir = LineEdit.new()
	_satir.placeholder_text = "Mesaj yaz (Enter gönder, Esc kapat)"
	_satir.max_length = 140
	_satir.add_theme_font_size_override("font_size", 18)
	_satir.visible = false
	add_child(_satir)
	HUD.place(_satir, 0.0, 1.0, 16, -152, 520, 38)
	_satir.text_submitted.connect(_gonder)
	MP.sohbet_geldi.connect(_mesaj)
	_mesaj("", "Çok oyunculu oturum başladı. Sohbet için Enter.")

func _mesaj(kimden: String, t: String) -> void :
	var l: = Label.new()
	l.text = (kimden + ": " if kimden != "" else "") + t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(510, 0)
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0) if kimden != "" else Color(1, 0.85, 0.4))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	_liste.add_child(l)
	while _liste.get_child_count() > 7:
		_liste.get_child(0).queue_free()
		_liste.remove_child(_liste.get_child(0))
	var tw: = l.create_tween()
	tw.tween_interval(12.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.5)

func _unhandled_input(e: InputEvent) -> void :
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var k: int = (e as InputEventKey).keycode
	if not _acik and (k == KEY_ENTER or k == KEY_KP_ENTER):
		if main == null or not main.get("_started") or main.hud.dialog_open() or main.menus.is_open():
			return
		_ac()
		get_viewport().set_input_as_handled()
	elif _acik and k == KEY_ESCAPE:
		_kapat()
		get_viewport().set_input_as_handled()

func _ac() -> void :
	_acik = true
	_mouse_once = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	_satir.visible = true
	_satir.text = ""
	_satir.grab_focus()

func _kapat() -> void :
	_acik = false
	_satir.visible = false
	_satir.release_focus()
	get_tree().paused = false
	Input.mouse_mode = _mouse_once

func _gonder(t: String) -> void :
	MP.sohbet(t)
	_kapat()
