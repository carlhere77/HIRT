extends Node
## v0.62.0: MediaManager (autoload) — oyundaki bütün YouTube oynatımını yönetir.
##
## Tek bir gömülü tarayıcı (godot_cef eklentisinin CefTexture düğümü, 1280x720) bir SubViewport içinde çalışır.
## Aynı anda yalnız bir ekran (televizyon ya da araç ekranı) etkin olur — YouTube kuralı: bir görünümde birden
## fazla kendiliğinden oynayan oynatıcı olmaz. SubViewport'un dokusu etkin 3D ekrana ve oynatıcı arayüzüne verilir.
##
## Akış: arayüzde arama → YouTube'un kendi arama sayfası açılır → videoya tıklanınca adres değişir → video kimliği
## alınır → resmî IFrame oynatıcı sayfası (YouTubeService) yüklenir. Oynat/duraklat/ses yalnız IFrame API ile.
##
## Eklenti yoksa (oyun klasöründe godot_cef dosyaları bulunmuyorsa) oyun bozulmaz; televizyon bunu bildirir.

signal session_started(owner: Object)
signal session_ended(owner: Object)
signal state_changed()

## Tarayıcı görüntüsünün piksel boyutu — Windows ekran ölçeğine (DPI) göre _pick_view_size() seçer
var view_size: = Vector2i(1280, 720)
const UI_SCENE: = "res://scenes/media/MediaPlayerUI.tscn"

## YT.PlayerState
const ST_ENDED: = 0
const ST_PLAYING: = 1
const ST_PAUSED: = 2
const ST_BUFFERING: = 3

var main: Node = null
var yt: YouTubeService
var _vp: SubViewport
var _browser: Control
var _ui: CanvasLayer
var _owner: Object = null
var _screen: MediaScreen3D = null
var mode: = "idle"          # idle | browse | video
var player_state: = -1
var user_volume: = 80
var video_title: = ""
var cur_time: = 0.0
var duration: = 0.0
var _last_browse_url: = ""
var _auto_paused: = false
var _blocked: = false
var _unseen_t: = 0.0
var _tick: = 0.0
var _last_vol: = -1
var _last_url: = ""
var _paused_tree_by_ui: = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	yt = YouTubeService.new()

## main.gd kurulumda çağırır
func setup(p_main: Node) -> void:
	main = p_main

func available() -> bool:
	return ClassDB.class_exists("CefTexture")

func active_owner() -> Object:
	return _owner if _owner != null and is_instance_valid(_owner) else null

func ui_open() -> bool:
	return _ui != null and _ui.visible

func is_playing() -> bool:
	return player_state == ST_PLAYING or player_state == ST_BUFFERING

func notify(text: String) -> void:
	if main != null and main.get("hud") != null:
		main.hud.show_notify(text)

func notify_unavailable() -> void:
	notify("YouTube oynatıcısı için godot_cef eklentisi gerekli — oyun klasöründe bulunamadı.")

# ---------------------------------------------------------------- tarayıcı
func _ensure_browser() -> bool:
	if _browser != null and is_instance_valid(_browser):
		return true
	if not available():
		return false
	yt.start()
	view_size = _pick_view_size()
	_vp = SubViewport.new()
	_vp.name = "MedyaTarayici"
	_vp.size = view_size
	_vp.disable_3d = true
	_vp.transparent_bg = false
	_vp.gui_embed_subwindows = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	_browser = ClassDB.instantiate("CefTexture") as Control
	_browser.name = "YouTube"
	# v0.62.1: önce çapa + ayrıca size verilince kenar boşluğu 1280 px kalıyor, denetim 2560x1440 oluyordu;
	# tarayıcı sayfayı iki kat genişlikte çizip yalnız sol üst çeyreği gösteriyordu (görüntü sağa kaymış gibi).
	# Çapalar ve boşluklar birlikte ayarlanır: denetim SubViewport'u tam olarak kaplar.
	_browser.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_browser.focus_mode = Control.FOCUS_ALL
	# v0.62.1: GPU paylaşımlı doku yolu, ekran ölçeği %125/%150 gibi değerlerdeyken çerçeve boyutu dokudan
	# 1 piksel farklı geldiğinde satırlar kayıyor, görüntü sağa doğru eğik çıkıyordu. Yazılım yolu her karede
	# gerçek çerçeve boyutunu kullanır; boyut da ölçeğe tam bölünecek şekilde seçilir (_pick_view_size).
	_browser.set("enable_accelerated_osr", false)
	_browser.set("background_color", Color(0, 0, 0, 1))
	_browser.set("popup_policy", 1)          # açılır pencereler aynı tarayıcıda açılır
	_browser.set("url", YouTubeService.BLANK_URL)
	_vp.add_child(_browser)
	for sig in [["url_changed", _on_url_changed], ["ipc_message", _on_ipc], ["title_changed", _on_title]]:
		if _browser.has_signal(sig[0]):
			_browser.connect(sig[0], sig[1])
	return true

## CEF sayfayı "mantıksal piksel" (DIP) ölçüsünde dizer: genişlik = görüntü / ekran ölçeği. Ölçek 1,25 ya da 1,5
## iken 1280 / 1,5 = 853,3 gibi kesirli değerler yuvarlanınca çizilen kare dokuyla aynı boyda olmuyordu. Burada
## hem mantıksal hem gerçek boyut tam sayı olacak şekilde 16:9 bir boyut seçilir (gerçek genişlik ~1280 px).
func _pick_view_size() -> Vector2i:
	var dpi: = 96
	if OS.get_name() == "Windows":
		dpi = maxi(96, DisplayServer.screen_get_dpi())
	else:
		dpi = int(round(96.0 * maxf(1.0, DisplayServer.screen_get_scale())))
	var g: = 96 / _gcd(dpi, 96)     # mantıksal boyut g'nin katı olursa gerçek boyut tam sayı olur
	var s: = float(dpi) / 96.0
	var m: = maxi(1, int(round((1280.0 / s) / (16.0 * g))))
	var dip: = Vector2i(16 * m * g, 9 * m * g)
	var px: = Vector2i(dip.x * dpi / 96, dip.y * dpi / 96)
	if px.x > 2048 or px.x < 640:
		return Vector2i(1280, 720)
	return px

static func _gcd(a: int, b: int) -> int:
	while b != 0:
		var t: = a % b
		a = b
		b = t
	return a

func viewport_texture() -> Texture2D:
	return _vp.get_texture() if _vp != null else null

func _navigate(u: String) -> void:
	if _browser != null:
		_browser.set("url", u)

func _eval(js: String) -> void:
	if _browser != null and _browser.has_method("eval"):
		_browser.call("eval", js)

## Arayüzdeki video alanına gelen girdi, tarayıcının görüntü koordinatlarına çevrilmiş olarak buraya gelir
func forward_input(ev: InputEvent) -> void:
	if _vp == null:
		return
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and _browser != null:
		_browser.grab_focus()
	_vp.push_input(ev, true)

# ---------------------------------------------------------------- oturum
func start_session(owner: Object, screen: MediaScreen3D) -> void:
	if not _ensure_browser():
		notify_unavailable()
		return
	if active_owner() != null and _owner != owner:
		end_session()
	_owner = owner
	_screen = screen
	_blocked = false
	_auto_paused = false
	_unseen_t = 0.0
	mode = "browse"
	player_state = -1
	video_title = ""
	_last_browse_url = YouTubeService.HOME_URL
	_navigate(YouTubeService.HOME_URL)
	_screen.show_video(viewport_texture())
	session_started.emit(owner)
	open_ui()

## Televizyon kapatıldı / araçtan inildi / başka ekran açıldı: video ve ses durur, tarayıcı boş sayfaya geçer
func end_session() -> void:
	var o: = active_owner()
	if mode == "video":
		_eval(YouTubeService.js_stop())
	_navigate(YouTubeService.BLANK_URL)
	mode = "idle"
	player_state = -1
	video_title = ""
	_owner = null
	if _screen != null and is_instance_valid(_screen):
		_screen.show_off()
	_screen = null
	close_ui()
	if o != null and o.has_method("on_session_ended"):
		o.call("on_session_ended")
	session_ended.emit(o)
	state_changed.emit()

func search(query: String) -> void:
	if not _ensure_browser() or active_owner() == null:
		return
	var u: = YouTubeService.search_url(query)
	_last_browse_url = u
	mode = "browse"
	player_state = -1
	_navigate(u)
	state_changed.emit()

func go_home() -> void:
	search("")

## Videodan arama sonuçlarına (ya da tarayıcı geçmişinde bir geri) dön
func go_back() -> void:
	if mode == "video":
		mode = "browse"
		player_state = -1
		_navigate(_last_browse_url)
	elif _browser != null and _browser.has_method("can_go_back") and bool(_browser.call("can_go_back")):
		_browser.call("go_back")
	state_changed.emit()

func toggle_play() -> void:
	if mode != "video":
		return
	if is_playing():
		pause()
	else:
		play()

func play() -> void:
	if mode != "video":
		return
	var o: = active_owner()
	if o != null and not bool(o.call("can_play")):
		notify(str(o.call("blocked_text")).get_slice("\n", 0))
		return
	_auto_paused = false
	_eval(YouTubeService.js_play())

func pause() -> void:
	if mode == "video":
		_eval(YouTubeService.js_pause())

func set_user_volume(v: int) -> void:
	user_volume = clampi(v, 0, 100)
	_last_vol = -1   # bir sonraki tikte uygulanır

# ---------------------------------------------------------------- arayüz
func open_ui() -> void:
	if active_owner() == null:
		return
	if _ui == null:
		var ps: PackedScene = load(UI_SCENE)
		_ui = ps.instantiate()
		add_child(_ui)
	_ui.call("open_for", str(_owner.get("title")) if _owner.get("title") != null else "")
	if main != null and not main.get_tree().paused:
		main.get_tree().paused = true
		_paused_tree_by_ui = true
	if main != null and main.get("hud") != null:
		main.hud.visible = false
	if _browser != null:
		_browser.grab_focus()
	state_changed.emit()

func close_ui() -> void:
	if _ui == null or not _ui.visible:
		return
	_ui.call("close")
	if _paused_tree_by_ui and main != null:
		main.get_tree().paused = false
	_paused_tree_by_ui = false
	if main != null and main.get("hud") != null:
		main.hud.visible = true
	state_changed.emit()

# ---------------------------------------------------------------- tarayıcı olayları
func _on_url_changed(u: String) -> void:
	_last_url = u
	if yt.is_player_url(u) or u == YouTubeService.BLANK_URL:
		return
	var id: = YouTubeService.video_id_from_url(u)
	if id != "":
		# YouTube sayfasında bir video seçildi → resmî IFrame oynatıcıyla aç
		mode = "video"
		player_state = -1
		cur_time = 0.0
		duration = 0.0
		var o: = active_owner()
		var vol: = int(user_volume * (float(o.call("hear_factor", _listener_pos())) if o != null else 1.0))
		_navigate(yt.player_url(id, vol))
		_last_vol = vol
	else:
		_last_browse_url = u
		if mode != "browse":
			mode = "browse"
			player_state = -1
	state_changed.emit()

func _on_title(t: String) -> void:
	if mode == "browse" and t.ends_with(" - YouTube"):
		video_title = t.trim_suffix(" - YouTube")

func _on_ipc(msg: String) -> void:
	var d: Variant = JSON.parse_string(msg)
	if not (d is Dictionary):
		return
	match str(d.get("t", "")):
		"state":
			player_state = int(d.get("s", -1))
			state_changed.emit()
		"time":
			cur_time = float(d.get("c", 0.0))
			duration = float(d.get("d", 0.0))
		"ready":
			state_changed.emit()
		"error":
			notify("Bu video gömülü oynatıcıda oynatılamıyor (YouTube hata %d)." % int(d.get("c", 0)))

# ---------------------------------------------------------------- her kare
func _listener_pos() -> Vector3:
	if main != null and main.get("player") != null and is_instance_valid(main.player):
		return (main.player as Node3D).global_position + Vector3(0, 1.5, 0)
	return Vector3.ZERO

func _process(delta: float) -> void:
	yt.poll()
	var o: = active_owner()
	if o == null:
		if mode != "idle" and _owner != null:
			end_session()   # ekranın sahibi silindi
		return
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.2
	# araç hareket hâlinde: video duraklar, ekran görüntüsü kapanır, arayüz kapanır
	var can: bool = bool(o.call("can_play"))
	if not can and not _blocked:
		_blocked = true
		pause()
		close_ui()
		if _screen != null and is_instance_valid(_screen):
			_screen.show_standby(str(o.call("blocked_text")))
		state_changed.emit()
	elif can and _blocked:
		_blocked = false
		if _screen != null and is_instance_valid(_screen):
			_screen.show_video(viewport_texture())
		state_changed.emit()
	if _blocked or mode != "video":
		return
	# ses: mesafeye göre, resmî oynatıcının kendi ses ayarı ile
	var hf: float = 1.0 if ui_open() else float(o.call("hear_factor", _listener_pos()))
	var vol: = int(round(user_volume * hf))
	if vol != _last_vol:
		_last_vol = vol
		_eval(YouTubeService.js_volume(vol))
	# görünürlük: arayüz kapalıyken ekran görünmüyorsa ya da çok uzaktaysa duraklat, görününce devam et
	var seen: = true
	if not ui_open() and bool(o.call("must_be_seen")):
		var cam: Camera3D = get_viewport().get_camera_3d()
		seen = hf > 0.0 and _screen != null and _screen.is_seen_by(cam)
	if seen:
		_unseen_t = 0.0
		if _auto_paused:
			_auto_paused = false
			_eval(YouTubeService.js_play())
	else:
		_unseen_t += 0.2
		if _unseen_t >= 1.5 and is_playing() and not _auto_paused:
			_auto_paused = true
			_eval(YouTubeService.js_pause())

func _exit_tree() -> void:
	if yt != null:
		yt.stop()

## Dünyadaki televizyon noktalarından denetleyicileri kurar (main.gd, dünya kurulduktan sonra)
func build_tvs(parent: Node3D, spots: Array) -> int:
	var n: = 0
	for sp in spots:
		TelevisionController.spawn(parent, sp)
		n += 1
	return n
