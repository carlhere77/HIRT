class_name ScopeOverlay
extends Control
## Bora gibi dürbünlü silahlarla nişan alınca çizilen dürbün görüntüsü.

var mag: = 8.0
var range_m: = -1.0
var max_range: = 320.0
var breath: = Vector2.ZERO

func _draw() -> void :
	var s: = size
	var c: = s * 0.5 + breath
	var r: = minf(s.x, s.y) * 0.46
	# dış karartma: çemberin dışı siyah (kalın yay)
	var big: = s.length()
	draw_arc(c, r + big * 0.5, 0, TAU, 128, Color(0, 0, 0, 1), big, false)
	# kenar gölgesi
	for k in 10:
		draw_arc(c, r - k * 2.5, 0, TAU, 96, Color(0, 0, 0, 0.55 - k * 0.055), 2.6, true)
	draw_arc(c, r, 0, TAU, 128, Color(0.05, 0.05, 0.05), 6.0, true)
	# nişangah
	var lc: = Color(0.02, 0.02, 0.02, 0.95)
	var gap: = 18.0
	draw_line(Vector2(c.x - r, c.y), Vector2(c.x - gap, c.y), lc, 1.6, true)
	draw_line(Vector2(c.x + gap, c.y), Vector2(c.x + r, c.y), lc, 1.6, true)
	draw_line(Vector2(c.x, c.y - r), Vector2(c.x, c.y - gap), lc, 1.6, true)
	draw_line(Vector2(c.x, c.y + gap), Vector2(c.x, c.y + r), lc, 1.6, true)
	# kalın dış çubuklar
	for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		draw_line(c + d * r * 0.62, c + d * r, lc, 5.0, true)
	# mil noktaları
	var step: = r * 0.085
	for i in range(1, 7):
		for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1)]:
			draw_circle(c + d * (gap + step * i), 2.2 if i % 2 == 0 else 1.5, lc)
	draw_circle(c, 1.6, Color(0.9, 0.15, 0.1, 0.95))
	# bilgiler
	var f: = get_theme_default_font()
	var info: = "%dx" % int(mag)
	draw_string(f, c + Vector2(r * 0.42, r * 0.55), info, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.9, 0.95, 0.85))
	var rt: = "MESAFE: ---" if range_m < 0.0 else "MESAFE: %d m" % int(round(range_m))
	var col: = Color(0.85, 0.95, 0.8) if range_m < 0.0 or range_m <= max_range else Color(1.0, 0.45, 0.35)
	draw_string(f, c + Vector2(-r * 0.55, r * 0.55), rt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col)
	draw_string(f, Vector2(c.x - 220, s.y - 24), "Tekerlek: yakınlaştırma  ·  Etkili menzil %d m" % int(max_range), HORIZONTAL_ALIGNMENT_LEFT, 460, 15, Color(1, 1, 1, 0.55))
