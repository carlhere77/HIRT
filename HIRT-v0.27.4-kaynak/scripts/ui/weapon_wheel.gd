class_name WeaponWheel
extends Control
## v0.64.0: silah çarkı — TAB basılı tutulur, fareyi (ya da sağ çubuğu) yöne çevir, bırakınca seçilir.
## Çarkta yumruk + kutucuklardaki silahlar bulunur. 1-5 hızlı seçim ve X (kılıfla) yine çalışır.

var _items: Array = []     # [{"hot": int (-1 yumruk), "ad": String}]
var _sel: = 0
var _vec: = Vector2.ZERO
var _active: = false
var _prev_scale: = 1.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS

func open() -> void:
	_items = [{"hot": -1, "ad": "Yumruk"}]
	for i in Game.hotbar.size():
		var wid: String = Game.hotbar[i]
		if wid != "" and Game.has_item(wid) and str(Game.ITEMS[wid]["tur"]) in ["silah", "ates"]:
			_items.append({"hot": i, "ad": str(Game.ITEMS[wid]["ad"])})
	_sel = 0
	for k in _items.size():
		if int(_items[k]["hot"]) == Game.hot_sel and Game.equipped != "":
			_sel = k
	_vec = Vector2.ZERO
	_active = true
	visible = true
	# kontrollü yavaşlatma: dünyayı biraz yavaşlat (gerçek zamanlı kapanır)
	CombatCamera.slowmo(get_tree(), 0.25, 60.0)
	queue_redraw()

func close(apply: bool) -> void:
	if not _active:
		return
	_active = false
	visible = false
	CombatCamera.release_slowmo()
	if apply and _items.size() > 0:
		var it: Dictionary = _items[_sel]
		Game.hot_sel = int(it["hot"])
		Game._hot_apply()
		Sfx.play("click", -10.0, 1.1)

func is_open() -> bool:
	return _active

func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventMouseMotion:
		_vec += (event as InputEventMouseMotion).relative * 0.6
		_vec = _vec.limit_length(120.0)
	elif event is InputEventJoypadMotion:
		var jm: = event as InputEventJoypadMotion
		if jm.axis == JOY_AXIS_RIGHT_X:
			_vec.x = jm.axis_value * 100.0
		elif jm.axis == JOY_AXIS_RIGHT_Y:
			_vec.y = jm.axis_value * 100.0
	if _vec.length() > 30.0 and _items.size() > 1:
		var ang: = fposmod(_vec.angle() + PI * 0.5, TAU)
		_sel = clampi(int(round(ang / (TAU / _items.size()))) % _items.size(), 0, _items.size() - 1)
	queue_redraw()

func _draw() -> void:
	if not _active:
		return
	var c: = size * 0.5
	draw_circle(c, 150.0, Color(0, 0, 0, 0.45))
	var n: = _items.size()
	var f: = ThemeDB.fallback_font
	for k in n:
		var a: = TAU * k / n - PI * 0.5
		var p: = c + Vector2(cos(a), sin(a)) * 105.0
		var on: = k == _sel
		draw_circle(p, 34.0 if on else 28.0, Color(1.0, 0.8, 0.25, 0.85) if on else Color(0.2, 0.2, 0.22, 0.85))
		var txt: String = str(_items[k]["ad"])
		var w: = f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_string(f, p + Vector2(-w * 0.5, 4), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.BLACK if on else Color.WHITE)
	draw_line(c, c + _vec, Color(1, 1, 1, 0.8), 2.0)
