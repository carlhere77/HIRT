class_name IsletmeGrafik
extends Control


var tur: = "cizgi"
var seriler: Array = []
var etiketler: Array = []
var baslik: = ""
var birim: = " ₺"
var _font: Font

func _init(p_tur: String = "cizgi", h: float = 220.0) -> void :
	tur = p_tur
	custom_minimum_size = Vector2(0, h)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

func ayarla(p_seriler: Array, p_etiket: Array, p_baslik: String = "") -> void :
	seriler = p_seriler
	etiketler = p_etiket
	baslik = p_baslik
	queue_redraw()

func _draw() -> void :
	_font = get_theme_default_font()
	var r: = Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(0.1, 0.105, 0.125), true)
	draw_rect(r, Color(0.25, 0.26, 0.3), false, 1.0)
	if baslik != "":
		draw_string(_font, Vector2(12, 22), baslik, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.85, 0.86, 0.9))
	var top: = 34.0
	var alan: = Rect2(56, top, size.x - 70, size.y - top - 26)
	match tur:
		"pay":
			_pay(Rect2(12, top, size.x - 24, size.y - top - 8))
			return
	var mn: = 0.0
	var mx: = 1.0
	for s in seriler:
		for v in (s[2] as PackedFloat32Array):
			mn = minf(mn, v)
			mx = maxf(mx, v)
	if mx - mn < 1.0:
		mx = mn + 1.0
	var span: = mx - mn

	for k in 5:
		var v: = mn + span * k / 4.0
		var y: = alan.end.y - alan.size.y * k / 4.0
		draw_line(Vector2(alan.position.x, y), Vector2(alan.end.x, y), Color(1, 1, 1, 0.06), 1.0)
		draw_string(_font, Vector2(4, y + 5), _kisa(v), HORIZONTAL_ALIGNMENT_LEFT, 50, 12, Color(0.6, 0.62, 0.68))
	if mn < 0.0:
		var y0: = alan.end.y - alan.size.y * (0.0 - mn) / span
		draw_line(Vector2(alan.position.x, y0), Vector2(alan.end.x, y0), Color(1, 1, 1, 0.25), 1.0)
	var n: = 0
	for s in seriler:
		n = maxi(n, (s[2] as PackedFloat32Array).size())
	if n == 0:
		draw_string(_font, alan.get_center() - Vector2(60, 0), "Henüz veri yok", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.6, 0.62, 0.68))
		return
	var dx: = alan.size.x / maxf(1.0, n)
	for i in n:
		if i < etiketler.size() and (n <= 16 or i % 2 == 0):
			draw_string(_font, Vector2(alan.position.x + dx * (i + 0.5) - 14, alan.end.y + 18), str(etiketler[i]), HORIZONTAL_ALIGNMENT_LEFT, 40, 12, Color(0.6, 0.62, 0.68))
	if tur == "sutun":
		var ns: = seriler.size()
		for si in ns:
			var s: Array = seriler[si]
			var arr: PackedFloat32Array = s[2]
			var bw: = dx * 0.7 / ns
			for i in arr.size():
				var v: float = arr[i]
				var y0b: = alan.end.y - alan.size.y * (0.0 - mn) / span
				var y1: = alan.end.y - alan.size.y * (v - mn) / span
				var x: = alan.position.x + dx * (i + 0.15) + bw * si
				var c: Color = s[1] if v >= 0.0 else Color(0.85, 0.3, 0.25)
				draw_rect(Rect2(x, minf(y0b, y1), bw - 2.0, absf(y1 - y0b)), c, true)
	else:
		for s in seriler:
			var arr2: PackedFloat32Array = s[2]
			var pts: = PackedVector2Array()
			for i in arr2.size():
				pts.append(Vector2(alan.position.x + dx * (i + 0.5), alan.end.y - alan.size.y * (arr2[i] - mn) / span))
			if pts.size() >= 2:
				draw_polyline(pts, s[1], 2.5, true)
			for p in pts:
				draw_circle(p, 3.5, s[1])

	var lx: = size.x - 12.0
	for si in range(seriler.size() - 1, -1, -1):
		var nm: String = seriler[si][0]
		var w: = _font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		lx -= w + 24
		draw_rect(Rect2(lx, 12, 12, 12), seriler[si][1], true)
		draw_string(_font, Vector2(lx + 16, 23), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.8, 0.82, 0.86))

func _pay(alan: Rect2) -> void :

	var n: = seriler.size()
	if n == 0:
		return
	var h: = minf(30.0, alan.size.y / n - 8)
	for i in n:
		var s: Array = seriler[i]
		var v: float = (s[2] as PackedFloat32Array)[0]
		var y: = alan.position.y + i * (h + 8)
		draw_string(_font, Vector2(alan.position.x, y + h * 0.7), str(s[0]), HORIZONTAL_ALIGNMENT_LEFT, 170, 14, Color(0.85, 0.86, 0.9))
		var bx: = alan.position.x + 180
		var bw: = alan.size.x - 250
		draw_rect(Rect2(bx, y, bw, h), Color(1, 1, 1, 0.06), true)
		draw_rect(Rect2(bx, y, bw * clampf(v, 0.0, 1.0), h), s[1], true)
		draw_string(_font, Vector2(bx + bw + 10, y + h * 0.7), "%%%d" % int(round(v * 100.0)), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.9, 0.9, 0.92))

func _kisa(v: float) -> String:
	if absf(v) >= 10000.0:
		return "%dk" % int(v / 1000.0)
	return str(int(v))
