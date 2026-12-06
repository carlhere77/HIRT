class_name Minimap
extends Control



var world: WorldBuilder
var player: Player
var police: Array = []
var gangs: Array = []   # v0.27.9: KaranlıkAğ kamera erişimi
var target: Variant = null


var waypoint: = Vector3.INF
var route: = PackedVector3Array()
var route_dest: = Vector3.INF
var _route_t: = 0.0
var _route_vehicle: = false
var guidance: = ""
var pednav: PedNav
var _t: = 0.0
var big: = false
var _small_rect: = Rect2()
var _scale: = 0.95
const SCALE: = 0.95
const WORLD_BOUNDS: = Rect2(-310, -372, 1520, 627)   # v0.83.0: Yeni Doğu Bölgesi → v0.86.0 Sahilkent (x 1200'e kadar)

func _ready() -> void :
	clip_contents = true


func toggle_big() -> void :
	big = not big
	mouse_filter = Control.MOUSE_FILTER_STOP if big else Control.MOUSE_FILTER_IGNORE
	if get_tree():
		get_tree().paused = big
	_route_t = 0.0
	if big:

		_small_rect = Rect2(Vector2(offset_left, offset_top), Vector2(offset_right - offset_left, offset_bottom - offset_top))
		anchor_left = 0.0;anchor_right = 1.0;anchor_top = 0.0;anchor_bottom = 1.0
		offset_left = 60;offset_right = -60;offset_top = 40;offset_bottom = -40
		var pp: = _player_pos()
		_big_center = Vector3(pp.x, 0, pp.z) if (pp.x < 400.0 or pp.x > 560.0 or pp.z < -200.0) else Vector3(WORLD_BOUNDS.get_center().x, 0, 0)
		_big_zoom = 2.2
		move_to_front()
	else:
		anchor_left = 1.0;anchor_right = 1.0;anchor_top = 0.0;anchor_bottom = 0.0
		offset_left = _small_rect.position.x;offset_top = _small_rect.position.y
		offset_right = _small_rect.position.x + _small_rect.size.x;offset_bottom = _small_rect.position.y + _small_rect.size.y

var _big_center: = Vector3.ZERO
var _big_zoom: = 1.0
var _drag_from: = Vector2.INF
var _dragged: = false

func _focus() -> Vector3:
	if big:
		return _big_center
	if player:
		return player.vehicle.global_position if player.vehicle != null else player.global_position
	return Vector3.ZERO
const SHORT: = {"BAKKAL": "Bk", "BERBER": "Br", "HIRT ÇAY OCAĞI": "Ç", "GİYİM": "G", "ÇARŞI FIRINI": "F", 
	"Ev": "Ev", "Park": "P", "Karakol": "Pol", "Köşe": "Kö", "Ayşe Teyze": "A", "Yokuşbaşı": "Y", "Kıraathane": "Kh", "Depo": "D", 
	"KASAP BÜLENT": "Ks", "EMLAKÇI NİHAT": "Em", "FIRIN": "F", "ECZANE": "Ec", "KUYUMCU ZAFER": "Ku", "BULVAR KAHVEHANESİ": "Kv", "BULVAR MARKET": "M", 
	"KEBAPÇI HALİL": "Kb", "DEMİR SPOR SALONU": "Sp", "Pazaryeri": "Pz", "Cami": "C", "Site A": "SA", "Site B": "SB"}

var _redraw_t: = 0.0
func _process(delta: float) -> void :
	_t += delta
	_update_route(delta)

	_redraw_t -= delta
	if _redraw_t <= 0.0 or big:
		_redraw_t = 0.05
		queue_redraw()


func _visible(r: Rect2) -> bool:
	if big:
		return true
	var mr: = _rect(r)
	return mr.end.x >= 0.0 and mr.end.y >= 0.0 and mr.position.x <= size.x and mr.position.y <= size.y


func _m2w(mp: Vector2) -> Vector3:
	var c: = size * 0.5
	var f: = _focus()
	var d: = (mp - c) / _scale
	return Vector3(f.x - d.x, 0, f.z - d.y)

func _gui_input(event: InputEvent) -> void :
	if not big:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_at(event.position, 1.2)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_at(event.position, 1.0 / 1.2)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_drag_from = event.position
				_dragged = false
			else:
				if not _dragged:
					set_waypoint(_m2w(event.position))
				_drag_from = Vector2.INF
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			clear_waypoint()
		accept_event()
	elif event is InputEventMouseMotion and _drag_from != Vector2.INF and (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		if event.position.distance_to(_drag_from) > 6.0:
			_dragged = true
		if _dragged:
			var d: Vector2 = event.relative / _scale
			_big_center += Vector3(d.x, 0, d.y)
			_clamp_center()
		accept_event()

func _zoom_at(mp: Vector2, k: float) -> void :
	var before: = _m2w(mp)
	_big_zoom = clampf(_big_zoom * k, 1.0, 6.0)
	_scale = _big_base_scale() * _big_zoom
	var after: = _m2w(mp)
	_big_center += before - after
	_clamp_center()

func _big_base_scale() -> float:
	return minf(size.y / WORLD_BOUNDS.size.y, size.x / WORLD_BOUNDS.size.x)

func _clamp_center() -> void :
	_big_center.x = clampf(_big_center.x, WORLD_BOUNDS.position.x, WORLD_BOUNDS.end.x)
	_big_center.z = clampf(_big_center.z, WORLD_BOUNDS.position.y, WORLD_BOUNDS.end.y)

func _unhandled_input(event: InputEvent) -> void :
	if not big:
		return
	if event.is_action_pressed("map") or event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		toggle_big()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") and target != null:
		set_waypoint(target)
		get_viewport().set_input_as_handled()

func set_waypoint(p: Vector3) -> void :

	p.x = clampf(p.x, -298.0, 398.0)
	p.z = clampf(p.z, -364.0, 238.0)
	if pednav != null:
		var id: int = pednav.astar.get_closest_point(p)
		var q: Vector3 = pednav.astar.get_point_position(id)
		if q.distance_to(p) < 12.0:
			p = q
	waypoint = p
	Game.flags["waypoint"] = [p.x, p.z]
	_route_t = 0.0
	Sfx.ui_click()

func clear_waypoint() -> void :
	waypoint = Vector3.INF
	Game.flags.erase("waypoint")
	_route_t = 0.0

func _player_pos() -> Vector3:
	if player == null:
		return Vector3.ZERO
	return player.vehicle.global_position if player.vehicle != null else player.global_position


func _update_route(delta: float) -> void :
	if waypoint == Vector3.INF and Game.flags.has("waypoint"):
		var wp: Array = Game.flags["waypoint"]
		waypoint = Vector3(wp[0], 0, wp[1])
	var dest: Vector3 = waypoint if waypoint != Vector3.INF else (target if target != null else Vector3.INF)
	var pp: = _player_pos()
	var in_car: bool = player != null and player.vehicle != null
	if waypoint != Vector3.INF and pp.distance_to(waypoint) < 7.0:
		clear_waypoint()
		Game.notify.emit("İşaretlediğin yere vardın.")
		dest = target if target != null else Vector3.INF
	_route_t -= delta
	if dest == Vector3.INF or WorldBuilder.is_far_interior(pp) or WorldBuilder.is_far_interior(dest as Vector3):
		route = PackedVector3Array()
		route_dest = Vector3.INF
		guidance = ""
		return
	if _route_t <= 0.0 or dest.distance_to(route_dest) > 1.0 or in_car != _route_vehicle:
		_route_t = 1.0
		route_dest = dest
		_route_vehicle = in_car
		var pts: = PackedVector3Array()
		# v0.94.0: arabada ve Sahilkent tarafındaki (x > 190) yaya rotalarında GPS yol grafiği: rota denizin üstünden
		# düz çizgi çekmez, şehir kapısı → Bağlantı Yolu → Sahilkent sokaklarından gider
		var east: bool = (dest as Vector3).x > 190.0 or pp.x > 190.0
		if (in_car or east) and world:
			pts = world.gps_path(pp, dest)
		elif pednav != null:
			pts = _ped_route(pp, dest)
		route = PackedVector3Array([pp])

		var start: = 0
		if pts.size() >= 2 and pp.distance_to(pts[1]) < pts[0].distance_to(pts[1]):
			start = 1
		for i in range(start, pts.size()):
			route.append(pts[i])
		route.append(dest)
	elif route.size() > 0:
		route[0] = pp

		while route.size() > 2 and pp.distance_to(route[1]) < (9.0 if in_car else 2.5):
			route.remove_at(1)
	guidance = _guidance(pp, in_car)


## v0.44.6: yaya rotasının son düğümü hedefe en yakın düğüm değil, hedefi duvar arkasından görmeyen (görüş hattı
## açık) en yakın düğüm seçilir. Eskiden duvarlı bölgelerdeki (Yokuşbaşı, Çakal Yamacı, depo, kıraathane) hedeflerde
## rota duvarın öbür yanındaki yola gidip bitiyordu; harita hedefi başka yerde gösteriyormuş gibi görünüyordu.
func _ped_route(pp: Vector3, dest: Vector3) -> PackedVector3Array:
	var a: AStar3D = pednav.astar
	var sa: = a.get_closest_point(pp)
	var best: = a.get_closest_point(dest)
	if player != null and player.is_inside_tree():
		var space: = player.get_world_3d().direct_space_state
		var cands: Array = []
		for id in a.get_point_ids():
			var q: = a.get_point_position(id)
			var d: = Vector2(q.x - dest.x, q.z - dest.z).length()
			if d < 60.0:
				cands.append([d, id])
		cands.sort_custom(func(x, y): return x[0] < y[0])
		var tries: = 0
		for c in cands:
			tries += 1
			if tries > 30:
				break
			var q: = a.get_point_position(c[1])
			var rq: = PhysicsRayQueryParameters3D.create(q + Vector3(0, 1.3, 0), Vector3(dest.x, q.y + 1.3, dest.z), 1)
			if space.intersect_ray(rq).is_empty():
				best = c[1]
				break
	var out: = PackedVector3Array(a.get_point_path(sa, best))
	out.append(Vector3(dest.x, 0, dest.z))
	return out


func _guidance(pp: Vector3, in_car: bool) -> String:
	if route.size() < 2:
		return ""
	var total: = 0.0
	for i in route.size() - 1:
		total += Vector2(route[i].x, route[i].z).distance_to(Vector2(route[i + 1].x, route[i + 1].z))
	var dist_txt: = "%d m" % int(total) if total < 1000.0 else "%.1f km" % (total / 1000.0)
	var head: Vector3
	if in_car:
		head = player.vehicle.forward()
	else:
		head = Vector3(sin(player.model.rotation.y), 0, cos(player.model.rotation.y))
	var turn: = ""
	var acc: = 0.0
	for i in range(1, route.size() - 1):
		var a: Vector3 = route[i] - route[i - 1]
		var b: Vector3 = route[i + 1] - route[i]
		acc += Vector2(a.x, a.z).length()
		if a.length() < 0.5 or b.length() < 0.5:
			continue
		var ang: = Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z))
		if absf(ang) > 0.6:

			var side: = "sağa" if ang > 0.0 else "sola"
			turn = "%d m sonra %s dön" % [int(acc), side] if acc > 4.0 else "Şimdi %s dön" % side
			break
	if turn == "":
		var to: = route[route.size() - 1] - pp
		to.y = 0
		var rel: = Vector2(head.x, head.z).angle_to(Vector2(to.x, to.z))
		turn = "Düz devam et" if absf(rel) < 0.5 else ("Hedef sağında" if rel > 0.0 else "Hedef solunda")
	var who: = "İşaret" if waypoint != Vector3.INF else "Görev"
	return "%s: %s — %s" % [who, dist_txt, turn]

func _w2m(p: Vector3) -> Vector2:
	var c: = size * 0.5
	var f: = _focus()

	return c + Vector2( - (p.x - f.x), - (p.z - f.z)) * _scale


## ---------------------------------------------------------------- v0.88.2: Sahilkent katmanı
func _sk() -> Dictionary:
	return world.points.get("sk_harita", {}) if world else {}

func _sk_base() -> void:
	var d: = _sk()
	if d.is_empty():
		return
	var zr: Rect2 = d["zemin"]
	if not _visible(zr):
		return
	draw_rect(_rect(zr), Color(0.19, 0.24, 0.19, 0.96))
	for r in d["bos"]:
		if _visible(r):
			draw_rect(_rect(r), Color(0.4, 0.33, 0.22, 0.9))
			draw_rect(_rect(r), Color(0.75, 0.62, 0.4, 0.6), false, 1.0)
	for r in d["dolu"]:
		if _visible(r):
			draw_rect(_rect(r), Color(0.26, 0.42, 0.24, 0.95))
	for r in d["park"]:
		if _visible(r):
			draw_rect(_rect(r), Color(0.18, 0.5, 0.22, 0.95))
			if _scale > 1.3:
				var c: = (r as Rect2).get_center()
				for k in 6:
					var a: = k * TAU / 6.0
					draw_circle(_w2m(Vector3(c.x + cos(a) * 9.0, 0, c.y + sin(a) * 9.0)), maxf(2.0, 1.6 * _scale), Color(0.1, 0.36, 0.14))
	var hr: Rect2 = d["hastane"]
	if _visible(hr):
		draw_rect(_rect(hr), Color(0.86, 0.5, 0.72, 0.95))
		draw_rect(_rect(hr.grow(-14.0)), Color(0.95, 0.68, 0.84, 1.0))
		draw_rect(_rect(hr), Color(1, 0.85, 0.95, 0.9), false, 2.0)
	var hc: = Color(0.93, 0.85, 0.72, 1.0)
	var ho: = Color(0.25, 0.2, 0.16, 0.9)
	for r in d["evler"]:
		if _visible(r):
			var mr: = _rect(r)
			draw_rect(mr, hc)
			if _scale > 1.2:
				draw_rect(mr, ho, false, 1.0)
	_lunapark_layer()

## v0.91.0: HIRT Lunapark — iskele, aletler ve ad
func _lunapark_layer() -> void:
	var lp: Dictionary = world.points.get("lunapark", {}) if world else {}
	if lp.is_empty():
		return
	var lr: Rect2 = lp["rect"]
	if not _visible(lr):
		return
	draw_rect(_rect(lr), Color(0.72, 0.55, 0.38, 0.97))
	draw_rect(_rect(lr), Color(1.0, 0.7, 0.8, 0.95), false, 2.0)
	var cols: = {"dolap": Color(1.0, 0.62, 0.75), "atli": Color(0.98, 0.82, 0.35), "carpisan": Color(0.35, 0.8, 0.82),
		"salincak": Color(0.7, 0.6, 0.95), "korsan": Color(0.9, 0.3, 0.3), "tren": Color(0.45, 0.85, 0.6), "giris": Color(1, 1, 1)}
	var rad: = {"dolap": 10.0, "atli": 9.0, "carpisan": 0.0, "salincak": 7.0, "korsan": 0.0, "tren": 0.0, "giris": 0.0}
	for id in lp["rides"]:
		var n: Node3D = lp["rides"][id]
		var c: Vector2 = _w2m(n.global_position)
		var col: Color = cols.get(id, Color.WHITE)
		match id:
			"carpisan":
				draw_rect(_rect(Rect2(n.global_position.x - 16.5, n.global_position.z - 11.5, 33.0, 23.0)), col)
			"korsan":
				draw_rect(_rect(Rect2(n.global_position.x - 7.0, n.global_position.z - 4.0, 14.0, 8.0)), col)
			"tren":
				draw_rect(_rect(Rect2(n.global_position.x - 27.0, n.global_position.z - 21.0, 54.0, 42.0)), Color(col, 0.55))
				draw_rect(_rect(Rect2(n.global_position.x - 27.0, n.global_position.z - 21.0, 54.0, 42.0)), col, false, 1.5)
			"giris":
				draw_rect(_rect(Rect2(n.global_position.x - 8.0, n.global_position.z - 2.0, 16.0, 4.0)), Color(1.0, 0.65, 0.78))
			_:
				draw_circle(c, maxf(2.0, float(rad[id]) * _scale), col)
	if _scale > 0.5:
		_txt(_w2m(Vector3(lr.get_center().x, 0, lr.position.y + lr.size.y * 0.5)), "LUNAPARK", int(clampf(10.0 + _scale * 4.0, 11.0, 22.0)), Color(1.0, 0.85, 0.92))

func _txt(p: Vector2, t: String, fs: int, col: Color, ang: float = 0.0, outline: int = 4) -> void:
	var font: = ThemeDB.fallback_font
	var w: float = font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_set_transform(p, ang, Vector2.ONE)
	var o: = Vector2(-w * 0.5, fs * 0.35)
	draw_string_outline(font, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, outline, Color(0, 0, 0, 0.85))
	draw_string(font, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _on_screen(p: Vector2, m: float = 40.0) -> bool:
	return p.x > -m and p.y > -m and p.x < size.x + m and p.y < size.y + m

func _sk_labels() -> void:
	var d: = _sk()
	if d.is_empty():
		return
	var zr: Rect2 = d["zemin"]
	var fs: = clampi(int(4.0 + 4.0 * _scale), 10, 18)
	# bölge adı (uzak bakışta)
	if big and _scale < 1.3:
		var rc: = _w2m(Vector3(845.0, 0, 92.0))
		_txt(rc, "SAHİLKENT", 34, Color(1, 0.88, 0.55, 0.8), 0.0, 7)
		_txt(rc + Vector2(0, 26), "Kıyı Eyaleti", 16, Color(1, 1, 1, 0.75))
	# hastane
	var hr: Rect2 = d["hastane"]
	var hp: = _w2m(Vector3(hr.get_center().x, 0, hr.get_center().y))
	if _on_screen(hp):
		draw_circle(hp, 7.0, Color(0.95, 0.3, 0.55))
		draw_string(ThemeDB.fallback_font, hp + Vector2(-4, 5), "H", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1))
		if big or _scale > 0.8:
			_txt(hp + Vector2(0, 16), "DELİLER HASTANESİ", fs, Color(1, 0.86, 0.95))
	# sokak adları — her yol parçasının ortasına (kavşak aralarında)
	var xs: Array = [float(d["xr"][0])]
	var zs: Array = [float(d["zr"][0])]
	for sk in d["sokak"]:
		if sk[1]:
			xs.append(float(sk[2]))
		else:
			zs.append(float(sk[2]))
	xs.append(float(d["xr"][1]))
	zs.append(float(d["zr"][1]))
	xs.sort()
	zs.sort()
	var col: = Color(1, 1, 1, 0.95)
	var every: = 1 if _scale > 1.25 else 2
	for sk in d["sokak"]:
		var nm: String = sk[0]
		var main_rd: bool = float(sk[3]) > 12.0
		if big and _scale < 1.0 and not main_rd:
			continue
		var c: = Color(1, 0.88, 0.5) if main_rd else col
		var segs: Array = zs if sk[1] else xs
		for i in range(segs.size() - 1):
			if i % every != (0 if every == 1 else 1):
				continue
			var m: = (float(segs[i]) + float(segs[i + 1])) * 0.5
			var wp: = Vector3(float(sk[2]), 0, m) if sk[1] else Vector3(m, 0, float(sk[2]))
			var sp: = _w2m(wp)
			if not _on_screen(sp):
				continue
			_txt(sp, nm, fs + (1 if main_rd else 0), c, -PI * 0.5 if sk[1] else 0.0, 3)
	var bp: = _w2m(Vector3(380.0, 0, -232.0))
	if _on_screen(bp):
		_txt(bp, "Bağlantı Yolu → Sahilkent", fs, Color(1, 0.88, 0.5), 0.0, 3)
	# geçiş noktaları: bariyer çizgisi + polis rozeti + ad
	for g in d["gecis"]:
		_gate_icon(g)

func _gate_icon(g: Dictionary) -> void:
	if str(g.get("tip", "")) == "fener":
		_fener_icon(g)
		return
	var kp: Vector3 = g["kp"]
	var yatay: bool = g["yatay"]
	var hw: = 5.5
	var a: = _w2m(kp + (Vector3(0, 0, -hw) if yatay else Vector3(-hw, 0, 0)))
	var b: = _w2m(kp + (Vector3(0, 0, hw) if yatay else Vector3(hw, 0, 0)))
	if not _on_screen((a + b) * 0.5, 80.0):
		return
	# geçiş bölgesini öne çıkaran altın hale
	var gm: = (a + b) * 0.5
	var gr: = maxf(18.0, 16.0 * _scale)
	draw_circle(gm, gr, Color(1, 0.8, 0.3, 0.2))
	draw_arc(gm, gr, 0, TAU, 32, Color(1, 0.82, 0.35, 0.85), 2.0)
	# kırmızı-beyaz bariyer
	var n: = 6
	for i in n:
		draw_line(a.lerp(b, float(i) / n), a.lerp(b, float(i + 1) / n), Color(0.95, 0.15, 0.12) if i % 2 == 0 else Color(1, 1, 1), maxf(3.0, 1.2 * _scale))
	# anıtsal kapı (varsa) — iki altın kule
	var gp: Vector3 = g["p"]
	if gp.distance_to(kp) > 1.0:
		for sgn in [-1.0, 1.0]:
			var tp: = _w2m(gp + Vector3(0, 0, sgn * 11.5))
			draw_rect(Rect2(tp - Vector2(3, 3) * maxf(1.0, _scale * 0.8), Vector2(6, 6) * maxf(1.0, _scale * 0.8)), Color(1, 0.8, 0.35))
		draw_line(_w2m(gp + Vector3(0, 0, -11.5)), _w2m(gp + Vector3(0, 0, 11.5)), Color(1, 0.8, 0.35, 0.8), 2.0)
	# yanıp sönen polis rozeti
	var c: = (a + b) * 0.5 + (Vector2(0, -26) if yatay else Vector2(26, 0))
	var r: = 11.0 if big else 9.0
	var flash: = int(_t * 3.0) % 2 == 0
	draw_arc(c, r + 4.0 + sin(_t * 4.0) * 1.5, 0, TAU, 24, Color(1, 0.25, 0.2, 0.8) if flash else Color(0.3, 0.5, 1.0, 0.8), 2.0)
	draw_circle(c, r, Color(0.1, 0.24, 0.6))
	draw_arc(c, r, 0, TAU, 24, Color(1, 0.82, 0.3), 2.0)
	# rozetin içinde küçük kapı simgesi
	var s: = r * 0.55
	draw_rect(Rect2(c + Vector2(-s, -s * 0.2), Vector2(s * 0.45, s * 1.1)), Color(1, 1, 1))
	draw_rect(Rect2(c + Vector2(s * 0.55, -s * 0.2), Vector2(s * 0.45, s * 1.1)), Color(1, 1, 1))
	draw_arc(c + Vector2(0, -s * 0.2), s * 0.78, PI, TAU, 10, Color(1, 1, 1), 2.0)
	if big:
		_txt(c + Vector2(0, -r - 28), str(g["ad"]), 15, Color(1, 0.85, 0.4), 0.0, 5)
		_txt(c + Vector2(0, -r - 12), str(g["alt"]), 12, Color(1, 1, 1, 0.9), 0.0, 4)
	else:
		_txt(c + Vector2(0, r + 9), "KONTROL", 10, Color(1, 0.85, 0.4), 0.0, 3)

## v0.89.0: Sahil Yolu fener kapısı — iki kırmızı-beyaz deniz feneri + dalga kemer, turkuaz rozet
func _fener_icon(g: Dictionary) -> void:
	var kp: Vector3 = g["kp"]
	var m: = _w2m(kp)
	if not _on_screen(m, 80.0):
		return
	var gr: = maxf(18.0, 16.0 * _scale)
	draw_circle(m, gr, Color(0.3, 0.85, 0.95, 0.18))
	draw_arc(m, gr, 0, TAU, 32, Color(0.4, 0.9, 1.0, 0.85), 2.0)
	var ps: Array = []
	for sgn in [-1.0, 1.0]:
		var tp: = _w2m(kp + Vector3(sgn * 7.2, 0, 0))
		ps.append(tp)
		var rr: = maxf(3.0, 1.25 * _scale)
		draw_circle(tp, rr + 1.0, Color(1, 1, 1))
		draw_circle(tp, rr, Color(0.85, 0.12, 0.1))
	draw_line(ps[0], ps[1], Color(0.15, 0.45, 0.95), maxf(2.0, 0.6 * _scale))
	# rozet: turkuaz daire içinde küçük deniz feneri
	var c: = m + Vector2(30, 0)
	var r: = 11.0 if big else 9.0
	var glow: = 0.5 + 0.5 * sin(_t * 3.0)
	draw_arc(c, r + 4.0, 0, TAU, 24, Color(1, 0.85, 0.4, 0.4 + 0.5 * glow), 2.0)
	draw_circle(c, r, Color(0.05, 0.5, 0.62))
	draw_arc(c, r, 0, TAU, 24, Color(1, 1, 1), 2.0)
	var s: = r * 0.6
	draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.45, s), c + Vector2(s * 0.45, s), c + Vector2(s * 0.28, -s * 0.5), c + Vector2(-s * 0.28, -s * 0.5)]), Color(1, 1, 1))
	draw_rect(Rect2(c + Vector2(-s * 0.4, s * 0.1), Vector2(s * 0.8, s * 0.28)), Color(0.85, 0.12, 0.1))
	draw_circle(c + Vector2(0, -s * 0.72), s * 0.3, Color(1, 0.85, 0.3, 0.6 + 0.4 * glow))
	if big:
		_txt(c + Vector2(0, -r - 28), str(g["ad"]), 15, Color(0.6, 0.95, 1.0), 0.0, 5)
		_txt(c + Vector2(0, -r - 12), str(g["alt"]), 12, Color(1, 1, 1, 0.9), 0.0, 4)
	else:
		_txt(c + Vector2(0, r + 9), "SAHİL YOLU", 10, Color(0.6, 0.95, 1.0), 0.0, 3)

func _rect(r: Rect2) -> Rect2:
	var a: = _w2m(Vector3(r.end.x, 0, r.end.y))
	return Rect2(a, r.size * _scale)

## v0.77.2: kendi araban için harita iğnesi — gölgeli yuvarlak rozet, içinde araba silueti, ucu arabanın yerini gösterir
## (eskiden üstünde "A" yazan mavi dikdörtgen + iki daire vardı, yapay duruyordu)
func _draw_car_pin(tip: Vector2, big: bool) -> void:
	var sc: = 1.25 if big else 1.0
	var r: = 9.5 * sc
	var c: = tip + Vector2(0, -r - 6.0 * sc)
	# gölge
	draw_circle(c + Vector2(1.2, 1.6), r + 1.6, Color(0, 0, 0, 0.35))
	# iğne ucu
	var tail: = PackedVector2Array([c + Vector2(-r * 0.55, r * 0.7), c + Vector2(r * 0.55, r * 0.7), tip])
	draw_colored_polygon(tail, Color(1, 1, 1))
	draw_circle(c, r + 1.6, Color(1, 1, 1))
	draw_circle(c, r, Color(0.12, 0.45, 0.95))
	draw_circle(tip, 1.8 * sc, Color(0.12, 0.45, 0.95))
	# araba silueti (yandan): gövde, kabin, camlar, tekerlekler
	var u: = sc
	var body: = PackedVector2Array([
		c + Vector2(-6.6, 1.6) * u, c + Vector2(-6.6, -0.4) * u, c + Vector2(-5.4, -1.2) * u, c + Vector2(-2.8, -1.5) * u,
		c + Vector2(-1.4, -3.6) * u, c + Vector2(2.4, -3.6) * u, c + Vector2(4.0, -1.5) * u, c + Vector2(6.2, -1.0) * u,
		c + Vector2(6.8, 0.0) * u, c + Vector2(6.8, 1.6) * u])
	draw_colored_polygon(body, Color(1, 1, 1))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-1.0, -3.0) * u, c + Vector2(0.4, -3.0) * u, c + Vector2(0.4, -1.6) * u, c + Vector2(-2.1, -1.6) * u]), Color(0.12, 0.45, 0.95))
	draw_colored_polygon(PackedVector2Array([c + Vector2(1.0, -3.0) * u, c + Vector2(2.2, -3.0) * u, c + Vector2(3.3, -1.6) * u, c + Vector2(1.0, -1.6) * u]), Color(0.12, 0.45, 0.95))
	for wx in [-3.9, 3.9]:
		draw_circle(c + Vector2(wx, 1.7) * u, 1.75 * u, Color(0.08, 0.1, 0.14))
		draw_circle(c + Vector2(wx, 1.7) * u, 0.7 * u, Color(0.8, 0.82, 0.86))

func _draw() -> void :
	_scale = _big_base_scale() * _big_zoom if big else (SCALE * 0.6 if Game.flags.get("tel_uydu", false) else SCALE)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.09, 0.1, 0.985 if big else 0.78))
	if world == null:
		return
	draw_rect(_rect(world.park_rect), Color(0.2, 0.42, 0.2, 0.9))

	var dr: = DistrictBuilder.RECT
	draw_rect(_rect(dr), Color(0.3, 0.24, 0.18, 0.9))
	draw_rect(_rect(dr), Color(0.75, 0.7, 0.6, 0.9), false, 2.0)
	_sk_base()
	for r in world.building_rects:
		if _visible(r):
			draw_rect(_rect(r), Color(0.33, 0.33, 0.35, 0.95))
	for r in world.roads:
		if _visible(r):
			draw_rect(_rect(r), Color(0.6, 0.6, 0.62, 0.95))
	_sk_labels()

	var gp: Vector2 = _w2m(Vector3(0, 0, DistrictBuilder.WALL_Z))
	draw_rect(Rect2(gp - Vector2(6, 2), Vector2(12, 4)), Color(0.3, 1.0, 0.4) if world.gate_open else Color(1.0, 0.25, 0.2))

	for z in Game.ZONES:
		var zr: Rect2 = Game.ZONES[z]
		var zo: String = Game.zones.get(z, "")
		draw_rect(_rect(zr), Color(0.2, 0.9, 0.3, 0.13) if zo == "biz" else (Color(1.0, 0.55, 0.1, 0.13) if zo == "kartal" else Color(1.0, 0.15, 0.1, 0.13)))
		if big:
			draw_string(ThemeDB.fallback_font, _w2m(Vector3(zr.get_center().x, 0, zr.get_center().y)) - Vector2(80, 0), z, HORIZONTAL_ALIGNMENT_CENTER, 160, 14, Color(1, 1, 1, 0.75))
	var font: = ThemeDB.fallback_font
	for k in world.shop_labels:
		var sp: = _w2m(world.shop_labels[k])
		if not big and (sp.x < -10 or sp.y < -10 or sp.x > size.x + 10 or sp.y > size.y + 10):
			continue
		var short: String = SHORT.get(k, k.substr(0, 2))
		draw_circle(sp, 6.0, Color(0.1, 0.45, 0.75))
		draw_string(font, sp + Vector2(-8, 4), short, HORIZONTAL_ALIGNMENT_CENTER, 16, 9, Color(1, 1, 1))
	for z in world.safe_zones:
		var zp: Vector3 = z[0]
		if zp.x < 200:
			draw_arc(_w2m(zp), 6.0, 0, TAU, 16, Color(0.3, 1.0, 0.4), 1.5)
	for g in gangs:
		if is_instance_valid(g):
			draw_circle(_w2m(g.global_position), 2.6, Color(1.0, 0.55, 0.1))
	for p in police:
		if is_instance_valid(p):
			var flash: = int(_t * 6) % 2 == 0
			var ch: bool = p.get("chasing") == true or p is Officer
			draw_circle(_w2m(p.global_position), 3.0 if p is Officer else 4.0, Color(1, 0.2, 0.2) if flash or not ch else Color(0.2, 0.4, 1))

	if Game.wanted > 0 and get_parent() and world:
		var main = get_tree().current_scene
		if main and main.get("police") and main.police.last_seen != Vector3.INF:
			var ls: Vector2 = _w2m(main.police.last_seen)
			draw_arc(ls, 9.0, 0, TAU, 16, Color(1, 0.3, 0.3, 0.7), 1.5)
	var mn = get_tree().current_scene
	if mn and mn.get("territory") != null and mn.territory != null:

		var reveal: bool = int(Game.flags.get("reveal_day", -1)) >= Game.day
		for g in mn.territory.members:
			if is_instance_valid(g) and not g.is_neutralized() and (reveal or g.alerted or g.is_boss or g.global_position.distance_to(player.global_position) < 18.0):
				draw_circle(_w2m(g.global_position), 4.5 if g.is_boss else 3.0, Color(0.95, 0.15, 0.1))
		for n in mn.crew_members():
			draw_circle(_w2m(n.global_position), 3.0, Color(0.3, 1.0, 0.4))

	if route.size() >= 2:
		var rc: = Color(0.75, 0.45, 1.0, 0.95) if waypoint != Vector3.INF else Color(1.0, 0.82, 0.2, 0.95)
		var mpts: = PackedVector2Array()
		for rp in route:
			mpts.append(_w2m(rp))
		draw_polyline(mpts, Color(0, 0, 0, 0.6), 6.0 if big else 5.0, true)
		draw_polyline(mpts, rc, 3.5 if big else 3.0, true)
	if waypoint != Vector3.INF:
		var wpp: = _w2m(waypoint)
		draw_circle(wpp, 7.0, Color(0.75, 0.45, 1.0))
		draw_line(wpp, wpp + Vector2(0, -16), Color(0.75, 0.45, 1.0), 3.0)
		draw_colored_polygon(PackedVector2Array([wpp + Vector2(0, -16), wpp + Vector2(11, -12), wpp + Vector2(0, -8)]), Color(0.95, 0.85, 1.0))
	if target != null:
		var tp: Vector2 = _w2m(target)
		var pr: = 6.0 + sin(_t * 5.0) * 2.0
		draw_circle(tp, pr, Color(1, 0.8, 0.1, 0.5))
		draw_arc(tp, pr, 0, TAU, 20, Color(1, 0.85, 0.2), 2.0)
	# v0.58.0: kendi arabaların haritada (Cemil'in emanet arabası dahil): mavi araba simgesi + "A"
	if mn and mn.get("cars") != null:
		for c in mn.cars:
			if not is_instance_valid(c) or not (c.kind in ["player_owned", "owned_extra"] or c == mn.get("_own_car")):
				continue
			if player and player.vehicle == c:
				continue
			var cp: = _w2m(c.global_position)
			if not big and (cp.x < -8 or cp.y < -8 or cp.x > size.x + 8 or cp.y > size.y + 8):
				continue
			_draw_car_pin(cp, big)
			if big:
				draw_string(font, cp + Vector2(13, -14), tr("Arabam"), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.75, 0.9, 1.0))
	if player:
		var pos: = player.global_position
		var yaw: = player.model.rotation.y
		if player.vehicle != null:
			pos = player.vehicle.global_position
			var f: Vector3 = player.vehicle.forward()
			yaw = atan2(f.x, f.z)
		var c: = _w2m(pos)
		var d: = Vector2( - sin(yaw), - cos(yaw))
		var pts: = PackedVector2Array([c + d * 8.0, c + d.rotated(2.5) * 6.0, c + d.rotated(-2.5) * 6.0])
		draw_colored_polygon(pts, Color(1, 0.95, 0.3))
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), Color(0, 0, 0), 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.3), false, 2.0)
	draw_string(font, Vector2(size.x - 14, 14), "K", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.8))
	if big:
		draw_string(font, Vector2(12, size.y - 12), "Sol tık: işaret koy   Sağ tık: işareti kaldır   Tekerlek: yakınlaş   Sürükle: kaydır   Enter: görev hedefini işaretle   M/Esc: kapat", HORIZONTAL_ALIGNMENT_LEFT, size.x - 24, 14, Color(1, 1, 1, 0.8))
		var lg: = [["Sen", Color(1, 0.95, 0.3)], ["Görev", Color(1, 0.8, 0.1)], ["İşaret", Color(0.75, 0.45, 1.0)], ["Ekip", Color(0.3, 1.0, 0.4)], 
			["Çete", Color(0.95, 0.15, 0.1)], ["Polis", Color(0.2, 0.4, 1.0)], ["Dükkân/yer", Color(0.1, 0.45, 0.75)], ["Arabam", Color(0.25, 0.65, 1.0)],
			["Ev", Color(0.93, 0.85, 0.72)], ["Park", Color(0.18, 0.5, 0.22)], ["Boş arsa", Color(0.4, 0.33, 0.22)], ["Kontrol noktası", Color(0.1, 0.24, 0.6)], ["Sahil Yolu kapısı", Color(0.05, 0.5, 0.62)]]
		for i in lg.size():
			var y: = 22.0 + i * 18.0
			draw_circle(Vector2(18, y - 4), 5.0, lg[i][1])
			draw_string(font, Vector2(28, y), lg[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1, 0.85))
		if guidance != "":
			draw_string(font, Vector2(12, size.y - 32), guidance, HORIZONTAL_ALIGNMENT_LEFT, size.x - 24, 15, Color(1, 0.9, 0.6))
