class_name IsletmeHarita
extends Control


var world: WorldBuilder
var hedef: = Vector3.ZERO
var oyuncu: = Vector3.INF
var olcek: = 0.55

func _ready() -> void :
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _w2m(p: Vector3) -> Vector2:
	return size * 0.5 + Vector2(p.x - hedef.x, p.z - hedef.z) * olcek

func _r(r: Rect2) -> Rect2:
	var a: = _w2m(Vector3(r.position.x, 0, r.position.y))
	return Rect2(a, r.size * olcek)

func _gorunur(r: Rect2) -> bool:
	var rr: = _r(r)
	return rr.intersects(Rect2(Vector2(-4, -4), size + Vector2(8, 8)))

func _draw() -> void :
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.12, 0.14, 0.13))
	if world == null:
		return
	if _gorunur(world.park_rect):
		draw_rect(_r(world.park_rect), Color(0.2, 0.4, 0.2))
	for r in world.building_rects:
		if _gorunur(r):
			draw_rect(_r(r), Color(0.34, 0.34, 0.37))
	for r in world.roads:
		if _gorunur(r):
			draw_rect(_r(r), Color(0.62, 0.62, 0.64))
	if oyuncu != Vector3.INF:
		var op: = _w2m(oyuncu)
		op = op.clamp(Vector2(6, 6), size - Vector2(6, 6))
		draw_circle(op, 5.0, Color(0.1, 0.1, 0.1))
		draw_circle(op, 3.6, Color(0.35, 1.0, 0.45))

	var c: = size * 0.5
	draw_circle(c, 13.0, Color(0.95, 0.25, 0.2, 0.25))
	draw_line(c, c - Vector2(0, 16), Color(0.1, 0.1, 0.1), 3.0)
	draw_circle(c - Vector2(0, 18), 7.0, Color(0.1, 0.1, 0.1))
	draw_circle(c - Vector2(0, 18), 5.5, Color(0.95, 0.22, 0.18))
	draw_circle(c - Vector2(0, 18), 2.0, Color(1, 1, 1))
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.18), false, 1.0)
