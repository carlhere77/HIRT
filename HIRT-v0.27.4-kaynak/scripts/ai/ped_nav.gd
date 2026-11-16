class_name PedNav
extends RefCounted



var astar: = AStar3D.new()
var _next_id: = 0

func _add(p: Vector3) -> int:
	var id: = _next_id
	_next_id += 1
	astar.add_point(id, Vector3(p.x, 0, p.z))
	return id

func _link(a: int, b: int) -> void :
	if a != b and not astar.are_points_connected(a, b):
		astar.connect_points(a, b)

func build(world: WorldBuilder) -> void :
	var corner_ids: Array = []
	var edges: Array = []

	for loop in world.sidewalk_loops:
		var ids: Array = []
		for p in loop:
			var id: = _add(p)
			ids.append(id)
			corner_ids.append([id, p])
		for i in 4:
			edges.append([ids[i], ids[(i + 1) % 4], loop[i], loop[(i + 1) % 4]])

	var pois: Array = []
	for d in world.doors:
		pois.append(d["out"])
	for kind in world.shops:
		pois.append(world.shops[kind]["door_out"])
	for k in ["ayse", "home_door"]:
		if world.points.has(k):
			pois.append(world.points[k])

	var alley_s: = Vector3(35, 0, 8.2)
	var alley_n: = Vector3(35, 0, 44.8)
	pois.append(alley_s)
	pois.append(alley_n)
	var poi_ids: Dictionary = {}
	for e in edges:
		var pa: Vector3 = e[2]
		var pb: Vector3 = e[3]
		var on_edge: Array = []
		for p in pois:
			var t: = _project_t(p, pa, pb)
			if t > 0.0 and t < 1.0 and _seg_dist(p, pa, pb) < 1.6:
				on_edge.append([t, p])
		on_edge.sort_custom( func(x, y): return x[0] < y[0])
		var prev: int = e[0]
		for item in on_edge:
			var q: Vector3 = pa.lerp(pb, item[0])
			var id: = _add(q)
			poi_ids[_key(item[1])] = id
			_link(prev, id)
			prev = id
		_link(prev, e[1])

	for i in corner_ids.size():
		for j in range(i + 1, corner_ids.size()):
			var a: Vector3 = corner_ids[i][1]
			var b: Vector3 = corner_ids[j][1]
			var d: = a.distance_to(b)
			if d > 1.0 and d < 17.0 and (absf(a.x - b.x) < 0.5 or absf(a.z - b.z) < 0.5):
				_link(corner_ids[i][0], corner_ids[j][0])

	for kind in world.shops:
		var sd: Dictionary = world.shops[kind]
		var out_id: int = poi_ids.get(_key(sd["door_out"]), astar.get_closest_point(sd["door_out"]))
		var in_id: = _add(sd["inside"])
		_link(out_id, in_id)
		sd["inside_id"] = in_id
	for seat in world.seats:
		if seat[2] in ["kose", "pd_lobby"]:
			continue
		var sp: Vector3 = seat[0]
		var sid: = _add(sp)
		var near: = _closest_clear(sp, sid, world.building_rects)
		_link(sid, near)

	# v0.42.2: parkın ortasında tek düğüm vardı; kuzey-güney girişleri ona bağlanınca yayalar havuzun (r = 3,2) içinden
	# yürüyordu. Havuzun çevresine 8 düğümlü halka konur, her giriş kendi yönündeki halka düğümüne bağlanır.
	var pc: = world.park_rect.get_center()
	var ring: Array = []
	for k in 8:
		var ra: = k * PI * 0.25
		ring.append(_add(Vector3(pc.x + cos(ra) * 4.4, 0, pc.y + sin(ra) * 4.4)))
	for k in 8:
		_link(ring[k], ring[(k + 1) % 8])
	var entries: = [[Vector3(pc.x, 0, world.park_rect.position.y - 1.3), 6], [Vector3(pc.x, 0, world.park_rect.end.y + 1.3), 2], 
			[Vector3(world.park_rect.position.x - 1.3, 0, pc.y), 4], [Vector3(world.park_rect.end.x + 1.3, 0, pc.y), 0]]
	for e in entries:
		var p: Vector3 = e[0]
		var eid: = _add(p)
		_link(eid, _closest_except(p, eid))
		_link(eid, ring[e[1]])

	var prev_a: int = poi_ids.get(_key(alley_s), astar.get_closest_point(alley_s))
	for h in world.hangouts:
		if absf(h.x - 35.0) < 0.5 and h.z > 8.0 and h.z < 45.0:
			var aid: = _add(h)
			_link(prev_a, aid)
			prev_a = aid
	_link(prev_a, poi_ids.get(_key(alley_n), astar.get_closest_point(alley_n)))
	for h in world.hangouts:
		if absf(h.x - 35.0) < 0.5 and h.z > 8.0 and h.z < 45.0:
			continue
		var hid: = _add(h)
		_link(hid, _closest_clear(h, hid, world.building_rects))

	add_chains(world.ped_chains)
	for seat in world.seats:
		if seat[2] == "kose":
			var kid: = _add(seat[0])
			_link(kid, _closest_clear(seat[0], kid, world.building_rects))


func add_chains(chains: Array) -> void :
	for chain in chains:
		var ids: Array = []
		for p in chain:
			ids.append(_add(p))
		for i in range(1, ids.size()):
			_link(ids[i - 1], ids[i])
		for end in [0, ids.size() - 1]:
			for id in ids:
				astar.set_point_disabled(id, true)
			var c: = astar.get_closest_point(chain[end])
			for id in ids:
				astar.set_point_disabled(id, false)
			if _link_ok(chain[end], astar.get_point_position(c)):
				_link(ids[end], c)

## v0.42.2: zincir uçları en yakın noktaya körlemesine bağlanıyordu; 40–200 m'lik bağlantılar Doğu sınır duvarının
## (x = 100) ve binaların içinden geçiyor, yayalar duvara yürüyordu. Uzak ya da duvarı yol ağzı dışından kesen bağ kurulmaz.
func _link_ok(a: Vector3, b: Vector3) -> bool:
	if Vector2(a.x - b.x, a.z - b.z).length() > 40.0:
		return false
	if (a.x < 100.0) != (b.x < 100.0):
		var t: = (100.0 - a.x) / (b.x - a.x)
		if absf(lerpf(a.z, b.z, t)) > 7.8:
			return false
	return true

## v0.42.2: takılma noktası (hangout) en yakın düğüme körlemesine bağlanınca bağ binaların köşesinden geçiyordu.
## Bina dikdörtgenlerini kesmeyen en yakın düğümü seç; yoksa eskisi gibi en yakını.
func _closest_clear(p: Vector3, except: int, rects: Array) -> int:
	var best: = -1
	var best_d: = INF
	for id in astar.get_point_ids():
		if id == except:
			continue
		var q: = astar.get_point_position(id)
		var d: = Vector2(q.x - p.x, q.z - p.z).length()
		if d >= best_d or d > 40.0:
			continue
		var blocked: = false
		for r in rects:
			if _seg_hits_rect(Vector2(p.x, p.z), Vector2(q.x, q.z), (r as Rect2).grow(-0.3)):
				blocked = true
				break
		if not blocked:
			best = id
			best_d = d
	return best if best >= 0 else _closest_except(p, except)

static func _seg_hits_rect(a: Vector2, b: Vector2, r: Rect2) -> bool:
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return false
	var t0: = 0.0
	var t1: = 1.0
	var d: = b - a
	for k in 2:
		var p0: float = a[k]
		var dk: float = d[k]
		var lo: float = r.position[k]
		var hi: float = r.end[k]
		if absf(dk) < 0.000001:
			if p0 < lo or p0 > hi:
				return false
		else:
			var ta: = (lo - p0) / dk
			var tb: = (hi - p0) / dk
			t0 = maxf(t0, minf(ta, tb))
			t1 = minf(t1, maxf(ta, tb))
			if t0 > t1:
				return false
	return true

func _closest_except(p: Vector3, except: int) -> int:
	astar.set_point_disabled(except, true)
	var c: = astar.get_closest_point(p)
	astar.set_point_disabled(except, false)
	return c

func _key(p: Vector3) -> String:
	return "%d_%d" % [int(round(p.x * 2.0)), int(round(p.z * 2.0))]

func _project_t(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab: = b - a
	var l2: = ab.length_squared()
	if l2 < 0.001:
		return 0.0
	return (p - a).dot(ab) / l2

func _seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var t: = clampf(_project_t(p, a, b), 0.0, 1.0)
	var q: = a.lerp(b, t)
	return Vector2(p.x - q.x, p.z - q.z).length()

func path(from: Vector3, to: Vector3) -> PackedVector3Array:
	var a: = astar.get_closest_point(from)
	var b: = astar.get_closest_point(to)
	var pts: = astar.get_point_path(a, b)
	var out: = PackedVector3Array(pts)
	out.append(Vector3(to.x, 0, to.z))
	return out


func nearest(p: Vector3) -> Vector3:
	return astar.get_point_position(astar.get_closest_point(p))


func random_point() -> Vector3:
	var ids: = astar.get_point_ids()
	for i in 20:
		var p: = astar.get_point_position(ids[randi() % ids.size()])
		if p.z < 99.0:
			return p
	return Vector3(0, 0, 0)


func random_point_in(r: Rect2) -> Vector3:
	var ids: = astar.get_point_ids()
	var cands: Array = []
	for id in ids:
		var p: = astar.get_point_position(id)
		if r.has_point(Vector2(p.x, p.z)):
			cands.append(p)
	if cands.is_empty():
		return Vector3(r.get_center().x, 0, r.get_center().y)
	return cands.pick_random()
