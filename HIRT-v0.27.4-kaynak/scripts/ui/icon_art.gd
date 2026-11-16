class_name IconArt
extends Control



var icon_id: = ""
var base: = Color(0.3, 0.3, 0.35)
var radius: = 14.0
var badge: = 0

static func make(id: String, col: Color, size: float, r: float = 14.0) -> IconArt:
	var ic: = IconArt.new()
	ic.icon_id = id
	ic.base = col
	ic.radius = r
	ic.custom_minimum_size = Vector2(size, size)
	ic.size = Vector2(size, size)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return ic

func _draw() -> void :
	var s: = size
	var sb: = StyleBoxFlat.new()
	sb.bg_color = base
	sb.set_corner_radius_all(int(radius))
	draw_style_box(sb, Rect2(Vector2.ZERO, s))

	var hb: = StyleBoxFlat.new()
	hb.bg_color = Color(1, 1, 1, 0.14)
	hb.corner_radius_top_left = int(radius)
	hb.corner_radius_top_right = int(radius)
	draw_style_box(hb, Rect2(Vector2.ZERO, Vector2(s.x, s.y * 0.48)))
	var c: = s * 0.5
	var u: = s.x / 64.0
	var W: = Color(1, 1, 1)
	var D: = base.darkened(0.35)
	match icon_id:
		"mesaj", "forum":
			_round(Rect2(c + Vector2(-20, -16) * u, Vector2(40, 26) * u), 9 * u, W)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-10, 8) * u, c + Vector2(-2, 8) * u, c + Vector2(-14, 18) * u]), W)
			if icon_id == "forum":
				_round(Rect2(c + Vector2(-6, -24) * u, Vector2(30, 18) * u), 7 * u, Color(1, 1, 1, 0.55))
			for k in 3:
				draw_circle(c + Vector2(-9 + k * 9, -3) * u, 2.6 * u, base)
		"rehber":
			draw_circle(c + Vector2(0, -8) * u, 9 * u, W)
			draw_colored_polygon(_arc_poly(c + Vector2(0, 20) * u, 17 * u, PI, TAU), W)
		"harita":
			draw_circle(c + Vector2(0, -6) * u, 13 * u, W)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-11, 0) * u, c + Vector2(11, 0) * u, c + Vector2(0, 22) * u]), W)
			draw_circle(c + Vector2(0, -6) * u, 5 * u, base)
		"cuzdan":
			_round(Rect2(c + Vector2(-20, -13) * u, Vector2(40, 28) * u), 5 * u, W)
			_round(Rect2(c + Vector2(4, -5) * u, Vector2(18, 12) * u), 4 * u, D)
			draw_circle(c + Vector2(11, 1) * u, 2.5 * u, W)
		"gorev":
			_round(Rect2(c + Vector2(-16, -20) * u, Vector2(32, 40) * u), 4 * u, W)
			for k in 3:
				var y: = -10 + k * 10
				draw_polyline(PackedVector2Array([c + Vector2(-11, y) * u, c + Vector2(-8, y + 3) * u, c + Vector2(-3, y - 3) * u]), base, 2.4 * u)
				draw_line(c + Vector2(1, y) * u, c + Vector2(11, y) * u, D, 2.4 * u)
		"mahalle":
			for b in [[-20, -6, 12, 28], [-6, -18, 14, 40], [10, -10, 11, 32]]:
				draw_rect(Rect2(c + Vector2(b[0], b[1]) * u, Vector2(b[2], b[3]) * u), W)
				for wy in range(int(b[1]) + 4, int(b[1] + b[3]) - 4, 7):
					draw_rect(Rect2(c + Vector2(b[0] + 3, wy) * u, Vector2(b[2] - 6, 3) * u), base)
		"taksi":
			_round(Rect2(c + Vector2(-20, -4) * u, Vector2(40, 14) * u), 4 * u, W)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -4) * u, c + Vector2(-7, -14) * u, c + Vector2(8, -14) * u, c + Vector2(13, -4) * u]), W)
			draw_circle(c + Vector2(-11, 11) * u, 5 * u, D)
			draw_circle(c + Vector2(11, 11) * u, 5 * u, D)
			draw_rect(Rect2(c + Vector2(-4, -20) * u, Vector2(8, 5) * u), W)
		"muzik":
			draw_rect(Rect2(c + Vector2(-2, -20) * u, Vector2(4, 30) * u), W)
			draw_rect(Rect2(c + Vector2(14, -24) * u, Vector2(4, 30) * u), W)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-2, -20) * u, c + Vector2(18, -24) * u, c + Vector2(18, -16) * u, c + Vector2(-2, -12) * u]), W)
			draw_circle(c + Vector2(-7, 11) * u, 7 * u, W)
			draw_circle(c + Vector2(9, 7) * u, 7 * u, W)
		"kamera":
			_round(Rect2(c + Vector2(-22, -12) * u, Vector2(44, 30) * u), 6 * u, W)
			draw_rect(Rect2(c + Vector2(-8, -18) * u, Vector2(16, 7) * u), W)
			draw_circle(c + Vector2(0, 3) * u, 10 * u, D)
			draw_circle(c + Vector2(0, 3) * u, 6 * u, W)
		"galeri":
			_round(Rect2(c + Vector2(-20, -16) * u, Vector2(40, 32) * u), 5 * u, W)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, 12) * u, c + Vector2(-4, -2) * u, c + Vector2(4, 6) * u, c + Vector2(10, 0) * u, c + Vector2(16, 12) * u]), base)
			draw_circle(c + Vector2(9, -8) * u, 4 * u, Color(1, 0.8, 0.2))
		"ayarlar":
			for k in 8:
				var a: = k * TAU / 8.0
				draw_rect(Rect2(c + Vector2(cos(a), sin(a)) * 16 * u - Vector2(4, 4) * u, Vector2(8, 8) * u), W)
			draw_circle(c, 15 * u, W)
			draw_circle(c, 6 * u, base)
		"ezan":
			# hilal ve yıldız, altta kubbe ile minare
			draw_circle(c + Vector2(-3, -6) * u, 14 * u, Color(1, 0.86, 0.4))
			draw_circle(c + Vector2(3, -9) * u, 12 * u, base)
			draw_circle(c + Vector2(12, -12) * u, 2.6 * u, Color(1, 0.86, 0.4))
			draw_circle(c + Vector2(-4, 22) * u, 9 * u, W)
			draw_rect(Rect2(c + Vector2(-13, 21) * u, Vector2(18, 6) * u), W)
			draw_rect(Rect2(c + Vector2(10, 4) * u, Vector2(4, 23) * u), W)
			draw_colored_polygon(PackedVector2Array([c + Vector2(9, 4) * u, c + Vector2(15, 4) * u, c + Vector2(12, -2) * u]), W)
		"hava":
			draw_circle(c + Vector2(-7, -7) * u, 11 * u, Color(1, 0.85, 0.25))
			for k in 8:
				var a2: = k * TAU / 8.0
				draw_line(c + Vector2(-7, -7) * u + Vector2(cos(a2), sin(a2)) * 14 * u, c + Vector2(-7, -7) * u + Vector2(cos(a2), sin(a2)) * 19 * u, Color(1, 0.85, 0.25), 2.5 * u)
			draw_circle(c + Vector2(2, 9) * u, 9 * u, W)
			draw_circle(c + Vector2(13, 7) * u, 7 * u, W)
			draw_rect(Rect2(c + Vector2(-6, 9) * u, Vector2(24, 8) * u), W)
		"gram":
			_round(Rect2(c + Vector2(-20, -20) * u, Vector2(40, 40) * u), 11 * u, Color(1, 1, 1, 0))
			draw_arc(c, 18 * u, 0, TAU, 32, W, 3.5 * u)
			draw_arc(c, 8 * u, 0, TAU, 24, W, 3.5 * u)
			draw_circle(c + Vector2(11, -11) * u, 2.6 * u, W)
		"karanlik":
			draw_circle(c, 18 * u, Color(0.18, 0.9, 0.4))
			draw_circle(c, 14 * u, base)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10) * u, c + Vector2(9, 0) * u, c + Vector2(0, 10) * u, c + Vector2(-9, 0) * u]), Color(0.18, 0.9, 0.4))
		"hesap":
			_round(Rect2(c + Vector2(-15, -21) * u, Vector2(30, 42) * u), 5 * u, W)
			draw_rect(Rect2(c + Vector2(-11, -17) * u, Vector2(22, 9) * u), D)
			for k in 9:
				draw_rect(Rect2(c + Vector2(-11 + (k % 3) * 8, -4 + (k / 3) * 8) * u, Vector2(6, 6) * u), base)
		"haber":
			_round(Rect2(c + Vector2(-20, -18) * u, Vector2(40, 36) * u), 3 * u, W)
			draw_rect(Rect2(c + Vector2(-16, -14) * u, Vector2(14, 12) * u), base)
			for k in 5:
				draw_line(c + Vector2(1 if k < 2 else -16, -12 + k * 6) * u, c + Vector2(16, -12 + k * 6) * u, D, 2 * u)
		"eposta":
			draw_rect(Rect2(c + Vector2(-20, -13) * u, Vector2(40, 26) * u), W)
			draw_polyline(PackedVector2Array([c + Vector2(-20, -13) * u, c + Vector2(0, 3) * u, c + Vector2(20, -13) * u]), D, 3 * u)
		"market":
			draw_polyline(PackedVector2Array([c + Vector2(-22, -16) * u, c + Vector2(-15, -16) * u, c + Vector2(-9, 8) * u, c + Vector2(15, 8) * u, c + Vector2(19, -8) * u, c + Vector2(-12, -8) * u]), W, 3.5 * u)
			draw_circle(c + Vector2(-6, 15) * u, 4 * u, W)
			draw_circle(c + Vector2(12, 15) * u, 4 * u, W)
		"yilan":
			draw_polyline(PackedVector2Array([c + Vector2(-18, 12) * u, c + Vector2(-6, 12) * u, c + Vector2(-6, -2) * u, c + Vector2(8, -2) * u, c + Vector2(8, -14) * u]), W, 7 * u)
			draw_circle(c + Vector2(8, -16) * u, 5 * u, W)
			draw_rect(Rect2(c + Vector2(13, 6) * u, Vector2(6, 6) * u), Color(1, 0.3, 0.25))
		"tv":
			_round(Rect2(c + Vector2(-21, -14) * u, Vector2(42, 30) * u), 4 * u, W)
			_round(Rect2(c + Vector2(-17, -10) * u, Vector2(34, 22) * u), 2 * u, D)
			draw_line(c + Vector2(-8, -22) * u, c + Vector2(0, -14) * u, W, 2.5 * u)
			draw_line(c + Vector2(8, -22) * u, c + Vector2(0, -14) * u, W, 2.5 * u)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-4, -6) * u, c + Vector2(6, 1) * u, c + Vector2(-4, 8) * u]), W)
		"not":
			_round(Rect2(c + Vector2(-16, -20) * u, Vector2(32, 40) * u), 3 * u, Color(1, 0.95, 0.6))
			for k in 5:
				draw_line(c + Vector2(-11, -12 + k * 6) * u, c + Vector2(11, -12 + k * 6) * u, Color(0.5, 0.45, 0.3), 1.6 * u)
		"mayin":
			draw_circle(c + Vector2(0, 3) * u, 14 * u, D.darkened(0.4))
			for k in 8:
				var a3: = k * TAU / 8.0
				draw_line(c + Vector2(0, 3) * u, c + Vector2(0, 3) * u + Vector2(cos(a3), sin(a3)) * 19 * u, D.darkened(0.4), 3 * u)
			draw_circle(c + Vector2(-5, -2) * u, 3.5 * u, W)
		"store":
			_round(Rect2(c + Vector2(-17, -10) * u, Vector2(34, 30) * u), 4 * u, W)
			draw_arc(c + Vector2(0, -10) * u, 9 * u, PI, TAU, 16, W, 3.5 * u)
			draw_string(ThemeDB.fallback_font, c + Vector2(-7, 15) * u, "H", HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 * u), base)
		"vpn":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -22) * u, c + Vector2(18, -14) * u, c + Vector2(15, 8) * u, c + Vector2(0, 22) * u, c + Vector2(-15, 8) * u, c + Vector2(-18, -14) * u]), W)
			_round(Rect2(c + Vector2(-7, -2) * u, Vector2(14, 12) * u), 2 * u, base)
			draw_arc(c + Vector2(0, -3) * u, 5 * u, PI, TAU, 12, base, 2.5 * u)
		"darkweb":
			draw_circle(c + Vector2(0, -3) * u, 15 * u, Color(0.85, 0.85, 0.85))
			draw_rect(Rect2(c + Vector2(-9, 8) * u, Vector2(18, 10) * u), Color(0.85, 0.85, 0.85))
			draw_circle(c + Vector2(-6, -4) * u, 4.5 * u, base)
			draw_circle(c + Vector2(6, -4) * u, 4.5 * u, base)
			for k in 3:
				draw_line(c + Vector2(-5 + k * 5, 10) * u, c + Vector2(-5 + k * 5, 18) * u, base, 1.6 * u)
		"cmd":
			_round(Rect2(c + Vector2(-21, -16) * u, Vector2(42, 32) * u), 3 * u, Color(0.2, 0.2, 0.22))
			draw_polyline(PackedVector2Array([c + Vector2(-14, -7) * u, c + Vector2(-6, 0) * u, c + Vector2(-14, 7) * u]), Color(0.6, 1, 0.6), 3 * u)
			draw_line(c + Vector2(-2, 8) * u, c + Vector2(12, 8) * u, Color(0.6, 1, 0.6), 3 * u)
		"emlakci":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-20, -2) * u, c + Vector2(0, -20) * u, c + Vector2(20, -2) * u]), W)
			draw_rect(Rect2(c + Vector2(-14, -3) * u, Vector2(28, 22) * u), W)
			draw_rect(Rect2(c + Vector2(-4, 7) * u, Vector2(8, 12) * u), base)
		"coin":
			draw_circle(c, 19 * u, Color(1, 0.85, 0.3))
			draw_arc(c, 15 * u, 0, TAU, 28, base.darkened(0.2), 2 * u)
			draw_string(ThemeDB.fallback_font, c + Vector2(-8, 9) * u, "H", HORIZONTAL_ALIGNMENT_LEFT, -1, int(24 * u), base.darkened(0.35))
		"cctv":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-18, -10) * u, c + Vector2(10, -16) * u, c + Vector2(14, -4) * u, c + Vector2(-14, 2) * u]), W)
			draw_circle(c + Vector2(10, -10) * u, 3.5 * u, Color(1, 0.25, 0.2))
			draw_line(c + Vector2(-6, 0) * u, c + Vector2(-8, 18) * u, W, 3 * u)
			draw_line(c + Vector2(-16, 18) * u, c + Vector2(0, 18) * u, W, 3 * u)
		"isler":
			for k in 4:
				var hh: float = [10.0, 18.0, 14.0, 26.0][k]
				draw_rect(Rect2(c + Vector2(-18 + k * 10, 16 - hh) * u, Vector2(7, hh) * u), W)
			draw_line(c + Vector2(-20, 17) * u, c + Vector2(20, 17) * u, W, 2 * u)
		"ihale":
			_round(Rect2(c + Vector2(-15, -19) * u, Vector2(30, 38) * u), 3 * u, W)
			for k in 4:
				draw_line(c + Vector2(-9, -10 + k * 7) * u, c + Vector2(9, -10 + k * 7) * u, D, 1.8 * u)
			draw_circle(c + Vector2(9, 13) * u, 6 * u, Color(0.9, 0.2, 0.2))
		"muhasebe":
			_round(Rect2(c + Vector2(-15, -19) * u, Vector2(30, 38) * u), 4 * u, W)
			draw_rect(Rect2(c + Vector2(-11, -15) * u, Vector2(22, 9) * u), D)
			for k in 9:
				draw_rect(Rect2(c + Vector2(-11 + (k % 3) * 8, -2 + (k / 3) * 7) * u, Vector2(6, 5) * u), D)
		"ekip":
			for k in 3:
				var px: float = -13.0 + k * 13.0
				draw_circle(c + Vector2(px, -6) * u, 5.5 * u, W)
				draw_rect(Rect2(c + Vector2(px - 6, 1) * u, Vector2(12, 13) * u), W)
		"sevkiyat":
			draw_rect(Rect2(c + Vector2(-20, -8) * u, Vector2(24, 18) * u), W)
			draw_colored_polygon(PackedVector2Array([c + Vector2(4, -2) * u, c + Vector2(14, -2) * u, c + Vector2(20, 5) * u, c + Vector2(20, 10) * u, c + Vector2(4, 10) * u]), W)
			draw_circle(c + Vector2(-12, 13) * u, 4.5 * u, D)
			draw_circle(c + Vector2(13, 13) * u, 4.5 * u, D)
		"fener":
			_round(Rect2(c + Vector2(-7, -4) * u, Vector2(14, 24) * u), 3 * u, W)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -14) * u, c + Vector2(12, -14) * u, c + Vector2(7, -4) * u, c + Vector2(-7, -4) * u]), W)
			for k in 3:
				draw_line(c + Vector2(-10 + k * 10, -18) * u, c + Vector2(-14 + k * 14, -26) * u, W, 2.0 * u)
		"navi":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -20) * u, c + Vector2(15, 18) * u, c + Vector2(0, 9) * u, c + Vector2(-15, 18) * u]), W)
		"uydu":
			draw_circle(c, 17 * u, Color(0.35, 0.6, 0.95))
			draw_arc(c, 17 * u, 0, TAU, 32, W, 2.0 * u)
			draw_line(c + Vector2(-17, 0) * u, c + Vector2(17, 0) * u, Color(1, 1, 1, 0.6), 1.5 * u)
			draw_arc(c, 9 * u, -PI * 0.5, PI * 0.5, 16, Color(1, 1, 1, 0.6), 1.5 * u)
			draw_arc(c, 9 * u, PI * 0.5, PI * 1.5, 16, Color(1, 1, 1, 0.6), 1.5 * u)
		_:
			draw_circle(c, 14 * u, W)
	if badge > 0:
		draw_circle(Vector2(s.x - 7 * u, 7 * u), 9 * u, Color(0.92, 0.2, 0.18))
		draw_string(ThemeDB.fallback_font, Vector2(s.x - 11 * u, 11.5 * u), str(mini(badge, 9)), HORIZONTAL_ALIGNMENT_LEFT, -1, int(12 * u), W)

func _round(r: Rect2, rad: float, col: Color) -> void :
	var sb: = StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(int(rad))
	draw_style_box(sb, r)

func _arc_poly(center: Vector2, r: float, a0: float, a1: float) -> PackedVector2Array:
	var pts: = PackedVector2Array()
	for k in 17:
		var a: = lerpf(a0, a1, k / 16.0)
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	return pts
