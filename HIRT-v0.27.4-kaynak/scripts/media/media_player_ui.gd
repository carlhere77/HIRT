class_name MediaPlayerUI
extends CanvasLayer
## v0.62.0: YouTube oynatıcı arayüzü (MediaPlayerUI.tscn).
## Ortada tarayıcının görüntüsü (resmî YouTube sayfası / oynatıcısı) olduğu gibi, üstünde hiçbir öğe yok;
## denetimler görüntünün üstündeki ve altındaki çubuklarda. Fare ve klavye görüntü alanından tarayıcıya iletilir.
## Esc: arayüzü kapat (video ekranda sürer). "Kapat": televizyonu / ekranı kapatır.

@onready var _title: Label = %Baslik
@onready var _search: LineEdit = %Arama
@onready var _btn_search: Button = %AraBtn
@onready var _btn_home: Button = %AnaBtn
@onready var _btn_back: Button = %GeriBtn
@onready var _video: TextureRect = %Goruntu
@onready var _btn_play: Button = %OynatBtn
@onready var _vol: HSlider = %Ses
@onready var _time: Label = %Sure
@onready var _btn_screen: Button = %EkranBtn
@onready var _btn_off: Button = %KapatBtn
@onready var _note: Label = %Not

func _ready() -> void:
	layer = 36
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_btn_search.pressed.connect(_do_search)
	_search.text_submitted.connect(func(_t: String) -> void: _do_search())
	_btn_home.pressed.connect(func() -> void: MediaManager.go_home())
	_btn_back.pressed.connect(func() -> void: MediaManager.go_back())
	_btn_play.pressed.connect(func() -> void: MediaManager.toggle_play())
	_vol.value = MediaManager.user_volume
	_vol.value_changed.connect(func(v: float) -> void: MediaManager.set_user_volume(int(v)))
	_btn_screen.pressed.connect(func() -> void: MediaManager.close_ui())
	_btn_off.pressed.connect(func() -> void: MediaManager.end_session())
	_video.gui_input.connect(_on_video_input)
	_video.mouse_filter = Control.MOUSE_FILTER_STOP
	_video.focus_mode = Control.FOCUS_CLICK
	MediaManager.state_changed.connect(_refresh)

func open_for(title: String) -> void:
	_title.text = "YouTube — %s" % tr(title)
	_video.texture = MediaManager.viewport_texture()
	visible = true
	_refresh()

func close() -> void:
	visible = false
	_search.release_focus()

func _do_search() -> void:
	MediaManager.search(_search.text)
	_video.grab_focus()

func _refresh() -> void:
	if not is_node_ready():
		return
	var vid: bool = MediaManager.mode == "video"
	_btn_play.disabled = not vid
	_btn_play.text = tr("Duraklat") if MediaManager.is_playing() else tr("Oynat")
	_btn_back.text = tr("Sonuçlara dön") if vid else tr("Geri")
	_note.text = tr("Videoya tıkla: resmî YouTube oynatıcısında açılır.") if not vid else ""

func _process(_d: float) -> void:
	if not visible:
		return
	if MediaManager.mode == "video" and MediaManager.duration > 0.0:
		_time.text = "%s / %s" % [_fmt(MediaManager.cur_time), _fmt(MediaManager.duration)]
	else:
		_time.text = ""

static func _fmt(s: float) -> String:
	var t: = int(s)
	if t >= 3600:
		return "%d:%02d:%02d" % [t / 3600, (t / 60) % 60, t % 60]
	return "%d:%02d" % [t / 60, t % 60]

## Görüntünün ekranda çizildiği dikdörtgen (oran korunarak ortalanmış)
func _drawn_rect() -> Rect2:
	var sz: = _video.size
	var vs: = Vector2(MediaManager.view_size)
	var k: = minf(sz.x / vs.x, sz.y / vs.y)
	var dsz: = vs * k
	return Rect2((sz - dsz) * 0.5, dsz)

func _map(p: Vector2) -> Vector2:
	var r: = _drawn_rect()
	return (p - r.position) / r.size * Vector2(MediaManager.view_size)

func _on_video_input(ev: InputEvent) -> void:
	if ev is InputEventMouse:
		var e: InputEventMouse = ev.duplicate()
		e.position = _map((ev as InputEventMouse).position)
		e.global_position = e.position
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			_video.grab_focus()
		MediaManager.forward_input(e)
		_video.accept_event()

func _input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventKey and (ev as InputEventKey).pressed and (ev as InputEventKey).keycode == KEY_ESCAPE:
		MediaManager.close_ui()
		get_viewport().set_input_as_handled()
		return
	# görüntü alanı odaktayken klavye tarayıcıya gider (YouTube'un arama kutusu, boşluk tuşu vb.)
	if ev is InputEventKey and _video.has_focus():
		MediaManager.forward_input(ev)
		get_viewport().set_input_as_handled()
