class_name Dokunmatik
extends CanvasLayer






const YAYA: = [
	["vur", "Vur", "attack", Vector2(-1.7, -1.7), 1.3], 
	["zipla", "Zıpla", "jump", Vector2(-4.3, -1.1), 1.0], 
	["etk", "Kullan", "interact", Vector2(-4.1, -3.6), 1.0], 
	["nisan", "Nişan", "block", Vector2(-1.5, -4.4), 1.0], 
	["arac", "Araç", "vehicle", Vector2(-6.7, -1.1), 0.85], 
	["islik", "Islık", "whistle", Vector2(-6.5, -3.3), 0.85], 
	["silah", "Silah", "weapon_next", Vector2(-3.7, -6.0), 0.8], 
	["sarjor", "Şarjör", "reload", Vector2(-1.4, -6.8), 0.8], 
]
const ARAC: = [
	["fren", "El freni", "brake", Vector2(-1.7, -1.7), 1.3], 
	["korna", "Korna", "horn", Vector2(-4.3, -1.1), 1.0], 
	["in", "İn", "vehicle", Vector2(-4.1, -3.6), 1.0], 
	["kamera", "Kamera", "camera_mode", Vector2(-1.5, -4.4), 0.9], 
]
const KASA: = [
	["okut", "Okut", "#okut", Vector2(-1.8, -1.8), 1.4], 
	["cevir", "Çevir", "#cevir", Vector2(-4.6, -1.2), 1.0], 
	["cik", "Çık", "#cik", Vector2(-4.3, -3.9), 0.9], 
]
const UST: = [

	["menu", "Menü", "pause", Vector2(-5.2, 1.0), 0.7], 
	["harita", "Harita", "map", Vector2(-6.9, 1.0), 0.7], 
	["tel", "Telefon", "phone", Vector2(-8.6, 1.0), 0.7], 
	["canta", "Çanta", "inventory", Vector2(-10.3, 1.0), 0.7], 
]

var main: Node
var aktif: = false
var _kat: Control
var _r: = 40.0
var _W: = 1280.0
var _H: = 720.0
var _dugmeler: Array = []
var _dokunus: Dictionary = {}
var _basili: Dictionary = {}
var _joy_merkez: = Vector2.ZERO
var _joy_vek: = Vector2.ZERO
var _joy_aktif: = false
var _kosuyor: = false

func setup(m: Node) -> void :
	main = m
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	_kat = Control.new()
	_kat.set_anchors_preset(Control.PRESET_FULL_RECT)
	_kat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kat.draw.connect(_ciz)
	add_child(_kat)
	visible = false


func _mod() -> String:
	if main.kasa_modu != null and main.kasa_modu.aktif:
		return "kasa"
	if main.player != null and main.player.get("vehicle") != null:
		return "arac"
	return "yaya"

func _gorunur() -> bool:
	if not Settings.dokunmatik_aktif():
		return false
	if main.kasa_modu != null and main.kasa_modu.aktif:
		return true
	return main.has_method("oyun_girdisi") and main.oyun_girdisi()

func _process(_delta: float) -> void :
	var g: = _gorunur()
	if g != visible:
		visible = g
		if not g:
			_hepsini_birak()
	if not g:
		return
	var vs: = get_viewport().get_visible_rect().size
	_W = vs.x
	_H = vs.y
	_r = clampf(minf(_W, _H) * 0.075, 26.0, 62.0)
	var mod: = _mod()
	var set_: Array = KASA if mod == "kasa" else (ARAC if mod == "arac" else YAYA)
	_dugmeler.clear()
	for d in set_:
		if mod == "kasa" and d[0] != "cik" and main.kasa_modu.odemede():
			continue
		_dugmeler.append([d[0], d[1], d[2], Vector2(_W, _H) + (d[3] as Vector2) * _r, _r * float(d[4])])
	if mod != "kasa":
		for d in UST:
			_dugmeler.append([d[0], d[1], d[2], Vector2(_W, 0) + (d[3] as Vector2) * _r * Vector2(1, 1), _r * float(d[4])])

	if mod == "kasa":
		_joy_ayarla(Vector2.ZERO)
	_kat.queue_redraw()

func _joy_ayarla(v: Vector2) -> void :
	_joy_vek = v
	_eksen("move_right", maxf(0.0, v.x))
	_eksen("move_left", maxf(0.0, - v.x))
	_eksen("move_back", maxf(0.0, v.y))
	_eksen("move_forward", maxf(0.0, - v.y))
	var kos: = v.length() > 0.93 and _mod() == "yaya"
	if kos != _kosuyor:
		_kosuyor = kos
		_eylem("run", kos)

func _eksen(a: String, g: float) -> void :
	if g > 0.08:
		Input.action_press(a, clampf(g, 0.0, 1.0))
	else:
		Input.action_release(a)

func _eylem(a: String, basili: bool) -> void :
	if not InputMap.has_action(a):
		return
	var ev: = InputEventAction.new()
	ev.action = a
	ev.pressed = basili
	ev.strength = 1.0 if basili else 0.0
	Input.parse_input_event(ev)

func _hepsini_birak() -> void :
	for id in _basili.keys():
		for d in YAYA + ARAC + UST:
			if d[0] == id and not str(d[2]).begins_with("#"):
				_eylem(str(d[2]), false)
	_basili.clear()
	_dokunus.clear()
	_joy_aktif = false
	_joy_ayarla(Vector2.ZERO)


func _input(event: InputEvent) -> void :
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_bas(event.index, event.position)
		else:
			_birak(event.index)
		_engelle(event.position)
	elif event is InputEventScreenDrag:
		_surukle(event.index, event.position, event.relative)
		_engelle(event.position)


func _engelle(p: Vector2) -> void :
	if main.kasa_modu != null and main.kasa_modu.aktif and main.kasa_modu.odemede():
		return
	get_viewport().set_input_as_handled()

func _bas(i: int, p: Vector2) -> void :
	for d in _dugmeler:
		if p.distance_to(d[3]) <= float(d[4]) * 1.08:
			_dokunus[i] = {"tur": "btn", "id": d[0], "eylem": d[2]}
			_basili[d[0]] = true
			_dugme_bas(str(d[2]))
			return
	var mod: = _mod()
	if mod != "kasa" and p.x < _W * 0.42 and p.y > _H * 0.3 and not _joy_aktif:
		_dokunus[i] = {"tur": "joy"}
		_joy_aktif = true
		_joy_merkez = p
		_joy_ayarla(Vector2.ZERO)
		return
	_dokunus[i] = {"tur": "bak"}

func _surukle(i: int, p: Vector2, rel: Vector2) -> void :
	if not _dokunus.has(i):
		return
	var t: Dictionary = _dokunus[i]
	if t["tur"] == "joy":
		var R: = _r * 1.6
		var v: = (p - _joy_merkez) / R
		if v.length() > 1.0:

			_joy_merkez = p - v.normalized() * R
			v = v.normalized()
		_joy_ayarla(v)
	elif t["tur"] == "bak":
		if main.kasa_modu != null and main.kasa_modu.aktif:
			main.kasa_modu.touch_bak(rel)
		elif main.get("cam") != null:
			main.cam.look(rel * 1.1)

func _birak(i: int) -> void :
	if not _dokunus.has(i):
		return
	var t: Dictionary = _dokunus[i]
	_dokunus.erase(i)
	if t["tur"] == "joy":
		_joy_aktif = false
		_joy_ayarla(Vector2.ZERO)
	elif t["tur"] == "btn":
		_basili.erase(t["id"])
		if not str(t["eylem"]).begins_with("#"):
			_eylem(str(t["eylem"]), false)

func _dugme_bas(a: String) -> void :
	match a:
		"#okut":
			main.kasa_modu.tetik()
		"#cevir":
			main.kasa_modu.touch_cevir()
		"#cik":
			main.kasa_modu.cik()
		_:
			_eylem(a, true)


func _ciz() -> void :
	var f: Font = ThemeDB.fallback_font

	var R: = _r * 1.6
	if _mod() != "kasa":
		var jm: = _joy_merkez if _joy_aktif else Vector2(_r * 2.6, _H - _r * 2.6)
		var a0: = 0.32 if _joy_aktif else 0.14
		_kat.draw_circle(jm, R, Color(0.05, 0.06, 0.1, a0))
		_kat.draw_arc(jm, R, 0, TAU, 48, Color(1, 1, 1, a0 + 0.1), 2.0, true)
		_kat.draw_circle(jm + _joy_vek * R, _r * 0.62, Color(1, 1, 1, 0.55 if _joy_aktif else 0.22))
		if not _joy_aktif:
			_yazi(f, "Yürü", jm + Vector2(0, R + 18), 15, Color(1, 1, 1, 0.45))
	for d in _dugmeler:
		var c: Vector2 = d[3]
		var rr: float = d[4]
		var bas: bool = _basili.has(d[0])
		var ana: bool = str(d[0]) in ["vur", "fren", "okut"]
		var dolgu: = Color(1.0, 0.55, 0.2, 0.78) if (ana and bas) else (Color(1, 1, 1, 0.42) if bas else (Color(0.95, 0.45, 0.15, 0.42) if ana else Color(0.05, 0.06, 0.1, 0.42)))
		_kat.draw_circle(c, rr, dolgu)
		_kat.draw_arc(c, rr, 0, TAU, 40, Color(1, 1, 1, 0.55), 2.0, true)
		_yazi(f, str(d[1]), c, int(clampf(rr * 0.42, 12, 22)), Color(1, 1, 1, 0.95))

func _yazi(f: Font, t: String, c: Vector2, fs: int, col: Color) -> void :
	var w: = f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_kat.draw_string_outline(f, c + Vector2( - w * 0.5, fs * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.6))
	_kat.draw_string(f, c + Vector2( - w * 0.5, fs * 0.35), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
