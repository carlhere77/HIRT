class_name SahilkentYasam
extends Node










const CARSI: = {

	"E-3b": {"face": 1.0, "shops": [["MARTI KAFE", Color(0.12, 0.45, 0.6)], ["DENİZ ECZANESİ", Color(0.1, 0.55, 0.3)], ["KÖRFEZ DÖNER", Color(0.8, 0.3, 0.08)]]}, 
	"E-3d": {"face": 1.0, "shops": [["SAHİL BAKKAL", Color(0.75, 0.12, 0.12)], ["LİMAN BERBER", Color(0.15, 0.25, 0.55)], ["YEŞİL MANAV", Color(0.3, 0.55, 0.15)]]}, 
	"E-1b": {"face": 1.0, "shops": [["MİSSS BÜFE", Color(0.85, 0.35, 0.55)], ["KUM PİDE SALONU", Color(0.7, 0.45, 0.12)], ["DALGA PASTANE", Color(0.85, 0.45, 0.55)]]}, 
	"D-3c": {"face": -1.0, "shops": [["MERCAN KUYUMCU", Color(0.45, 0.1, 0.15)], ["SAHİL KIRTASİYE", Color(0.2, 0.35, 0.65)], ["LALE ÇİÇEKÇİ", Color(0.75, 0.25, 0.45)]]}, 
}


const ESNAF: = {"MARTI KAFE": "Kafeci Deniz", "DENİZ ECZANESİ": "Eczacı Zehra Hanım", "KÖRFEZ DÖNER": "Dönerci Rıfat Usta", 
	"SAHİL BAKKAL": "Bakkal Sevim Hanım", "LİMAN BERBER": "Berber Orhan", "YEŞİL MANAV": "Manav Şükrü", "MİSSS BÜFE": "Büfeci Tarık", 
	"KUM PİDE SALONU": "Pideci Nermin", "DALGA PASTANE": "Pastacı Feride", "MERCAN KUYUMCU": "Kuyumcu Saffet", 
	"SAHİL KIRTASİYE": "Kırtasiyeci Gülten", "LALE ÇİÇEKÇİ": "Çiçekçi Lale"}

const SCHED: = {
	"emekli": [[8.0, "sk_park"], [11.0, "sk_carsi"], [13.0, "sk_park"], [17.0, "sk_sahil"], [19.5, "home"]], 
	"genc": [[10.0, "sk_carsi"], [13.0, "wander"], [16.0, "sk_sahil"], [19.0, "sk_carsi"], [22.5, "home"]], 
	"evhanimi": [[9.0, "sk_carsi"], [11.0, "sk_park"], [13.0, "wander"], [15.0, "sk_park"], [18.0, "home"]], 
	"ogrenci": [[8.0, "wander"], [13.0, "sk_park"], [16.0, "sk_carsi"], [19.0, "home"]], 
	"isci": [[7.5, "wander"], [12.0, "sk_carsi"], [13.0, "wander"], [18.0, "sk_sahil"], [20.0, "home"]], 
}
const NUFUS: = [["emekli", 10], ["genc", 12], ["evhanimi", 10], ["ogrenci", 8], ["isci", 8]]
const TRAFIK_N: = 14


class SkNav extends PedNav:
	func random_point() -> Vector3:
		var ids: = astar.get_point_ids()
		if ids.is_empty():
			return Vector3(890, 0, -50)
		return astar.get_point_position(ids[randi() % ids.size()])

var main: Node
var nav: SkNav
var graph: AStar3D
var residents: Array = []
var traffic: Array = []
var parked: Array = []
var _carsi_pts: Array = []
var _park_pts: Array = []
var _sahil_pts: Array = []


static func build_carsi(w, pid: String, r: Rect2) -> void :
	var cfg: Dictionary = CARSI[pid]
	var face: float = cfg["face"]
	var shops: Array = cfg["shops"]
	var g: = r.grow(-0.12)
	w.box(Vector3(g.size.x, 0.03, g.size.y), Vector3(g.get_center().x, 0.015, g.get_center().y), w.m_grass, false)
	var zf: float = r.end.y if face > 0.0 else r.position.y
	var slot: float = (r.size.x - 1.2) / shops.size()
	var used: Array = []
	var dep: = ShopInteriors.HD * 2.0 + 0.4
	for k in shops.size():
		var x0: float = r.position.x + 0.6 + k * slot + 0.3
		var x1: float = x0 + slot - 0.6
		ShopInteriors.build_street(w, x0, x1, zf, face, str(shops[k][0]), shops[k][1])
		var fr: = Rect2(x0, minf(zf, zf - face * dep), x1 - x0, dep)
		used.append(fr.grow(1.5))
		SahilkentEvler._hm(w, "evler").append(fr)
		(w.points.get_or_add("sk_carsi", []) as Array).append(Vector3((x0 + x1) * 0.5, 0, zf + face * 1.6))

	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(pid) + 1300
	used.append(Rect2(r.position.x, zf - 2.0 if face > 0.0 else zf, r.size.x, 2.0))
	SahilkentEvler._garden(w, r, r.grow(-0.8), used, rng, 9)
	SahilkentEvler._hm(w, "dolu").append(r)
	if not w.shop_labels.has("Sahil Çarşısı"):
		w.shop_labels["Sahil Çarşısı"] = Vector3(941.0, 0, -150.0)


func setup(m: Node) -> void :
	main = m
	var t0: = Time.get_ticks_msec()
	_build_nav()
	_build_graph()
	_collect_points()
	_add_seats()
	_spawn_people()
	_spawn_cars()
	if OS.has_environment("HIRT_SCEN") or OS.has_environment("HIRT_BOOT_PROBE"):
		print("SK_YASAM nav=%d yol=%d sakin=%d trafik=%d park=%d (%d ms)" % [nav.astar.get_point_count(), graph.get_point_count(), 
			residents.size(), traffic.size(), parked.size(), Time.get_ticks_msec() - t0])


static func blocks() -> Array:
	var xs: Array = [[YeniBolge.X0, 0.0]] + YeniBolge.XR + [[YeniBolge.X1, 0.0]]
	var zs: Array = [[YeniBolge.Z0, 0.0]] + YeniBolge.ZR + [[YeniBolge.Z1, 0.0]]
	var out: Array = []
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			var bx0: float = float(xs[i][0]) + float(xs[i][1]) * 0.5
			var bx1: float = float(xs[i + 1][0]) - float(xs[i + 1][1]) * 0.5
			var bz0: float = float(zs[j][0]) + float(zs[j][1]) * 0.5
			var bz1: float = float(zs[j + 1][0]) - float(zs[j + 1][1]) * 0.5
			if bx1 - bx0 < 8.0 or bz1 - bz0 < 8.0:
				continue

			out.append({"r": Rect2(bx0, bz0, bx1 - bx0, bz1 - bz0), 
				"av": [float(xs[i][1]) > 12.0, float(xs[i + 1][1]) > 12.0, float(zs[j][1]) > 12.0, float(zs[j + 1][1]) > 12.0]})
	return out

func _build_nav() -> void :
	nav = SkNav.new()
	var bl: = blocks()
	var corners: Array = []
	for b in bl:
		var r: Rect2 = b["r"]
		if DeliHastanesi.ADA.has_point(r.get_center()):
			continue
		var av: Array = b["av"]

		var ox0: float = 2.9 if av[0] else 2.5
		var ox1: float = 2.9 if av[1] else 2.5
		var oz0: float = 2.9 if av[2] else 2.5
		var oz1: float = 2.9 if av[3] else 2.5
		var c: = [Vector3(r.position.x + ox0, 0, r.position.y + oz0), Vector3(r.end.x - ox1, 0, r.position.y + oz0), 
			Vector3(r.end.x - ox1, 0, r.end.y - oz1), Vector3(r.position.x + ox0, 0, r.end.y - oz1)]
		var ids: Array = []
		for p in c:
			var id: = nav._add(p)
			ids.append(id)
			corners.append([id, p])
		for k in 4:
			var a: Vector3 = c[k]
			var bb: Vector3 = c[(k + 1) % 4]
			var n: = maxi(1, int(ceil(a.distance_to(bb) / 14.0)))
			var prev: int = ids[k]
			for q in range(1, n):
				var mid: = nav._add(a.lerp(bb, float(q) / n))
				nav._link(prev, mid)
				prev = mid
			nav._link(prev, ids[(k + 1) % 4])

	for i in corners.size():
		for j in range(i + 1, corners.size()):
			var a: Vector3 = corners[i][1]
			var b: Vector3 = corners[j][1]
			if absf(a.x - b.x) > 0.7 and absf(a.z - b.z) > 0.7:
				continue
			var d: = a.distance_to(b)
			if d < 9.0 or d > 21.5:
				continue
			var mid: = (a + b) * 0.5
			var on_block: = false
			for bk in bl:
				if (bk["r"] as Rect2).has_point(Vector2(mid.x, mid.z)):
					on_block = true
					break
			if not on_block:
				nav._link(corners[i][0], corners[j][0])

func _build_graph() -> void :
	graph = AStar3D.new()
	var xs: Array = YeniBolge.XR.map( func(r): return float(r[0]))
	var zs: Array = YeniBolge.ZR.map( func(r): return float(r[0]))
	var id_of: = func(i: int, j: int) -> int: return i * zs.size() + j
	for i in xs.size():
		for j in zs.size():
			graph.add_point(id_of.call(i, j), Vector3(xs[i], 0, zs[j]))
	for i in xs.size():
		for j in zs.size():
			if i + 1 < xs.size():
				graph.connect_points(id_of.call(i, j), id_of.call(i + 1, j))
			if j + 1 < zs.size():
				graph.connect_points(id_of.call(i, j), id_of.call(i, j + 1))

	Car.extra_junctions.clear()
	for id in graph.get_point_ids():
		if graph.get_point_connections(id).size() >= 3:
			var p: = graph.get_point_position(id)
			var av: bool = absf(p.x - 890.0) < 1.0 or absf(p.z + 50.0) < 1.0
			Car.extra_junctions.append([p, 8.6 if av else 6.8])
	Car._jn_world = null

func _collect_points() -> void :
	var P: Dictionary = main.world.points
	_carsi_pts = P.get("sk_carsi", [])
	var sk: Dictionary = P.get("sk_harita", {})
	for r in sk.get("park", []):
		_park_pts.append(nav.nearest(Vector3((r as Rect2).get_center().x, 0, (r as Rect2).get_center().y)))
	for id in nav.astar.get_point_ids():
		var p: = nav.astar.get_point_position(id)
		if p.z < YeniBolge.Z0 + 4.0:
			_sahil_pts.append(p)


func _add_seats() -> void :
	for b in main.world.points.get("sk_banklar", []):
		var p: Vector3 = b[0]
		var yaw: float = b[1]
		var rt: = Vector3(cos(yaw), 0, - sin(yaw))
		for s in [-0.45, 0.45]:
			main.world.seats.append([Vector3(p.x, 0.0, p.z) + rt * s, yaw, "sk_bank"])


var _wake_t: = 0.0
func _process(delta: float) -> void :
	_wake_t -= delta
	if _wake_t > 0.0 or main == null or main.player == null or Game.has_meta("cutscene"):
		return
	_wake_t = 4.0
	var pp: Vector3 = main.player.global_position
	for n in residents:
		if not is_instance_valid(n) or n.state != NPC.S.HOME or n.dormant:
			continue
		if n.current_place() == "home" or pp.distance_to(n.home) < 25.0:
			continue
		n.update_routine(true)


func place_target(n: NPC, place: String) -> Vector3:
	match place:
		"wander":
			return nav.random_point()
		"sk_park":
			if randf() < 0.6:
				var seat = main.claim_seat("sk_bank", n.global_position, n)
				if seat != null:
					n._seat = seat
					return seat[0]
			if not _park_pts.is_empty():
				return (_park_pts.pick_random() as Vector3) + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.5, 1.5)) * 0.5
			return nav.random_point()
		"sk_carsi":
			if not _carsi_pts.is_empty():
				var c: Vector3 = _carsi_pts.pick_random()
				return c + Vector3(randf_range(-3.5, 3.5), 0, randf_range(-0.4, 0.4))
			return nav.random_point()
		"sk_sahil":
			if not _sahil_pts.is_empty():
				return _sahil_pts.pick_random()
			return nav.random_point()
	return Vector3.INF

func _spawn_people() -> void :
	var doors: Array = (main.world.points.get("sk_harita", {}) as Dictionary).get("kapilar", [])
	if doors.is_empty():
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = 13013
	var used: Dictionary = {}
	var idx: = 0
	var defs: Array = []
	for rr in NUFUS:
		for k in int(rr[1]):
			var role: String = rr[0]
			var female: = false
			match role:
				"emekli", "ogrenci": female = rng.randf() < 0.5
				"genc": female = rng.randf() < 0.3
				"evhanimi": female = true
				"isci": female = rng.randf() < 0.15
			var pool: Array = People.FEMALE if female else People.MALE
			var nm: String = pool[rng.randi() % pool.size()]
			var tries: = 0
			while used.has(nm + role) and tries < 20:
				nm = pool[rng.randi() % pool.size()]
				tries += 1
			used[nm + role] = true
			var title: String = {"emekli": ("%s Teyze" if female else "%s Amca"), "genc": "%s", "isci": "%s Usta" if not female else "%s Hanım", 
				"ogrenci": "%s", "evhanimi": "%s Abla"}[role] %nm
			var tr: Array = People.ROLE_TRAITS[role]
			var home: Vector3 = doors[rng.randi() % doors.size()]
			var sched: Array = []
			for it in SCHED[role]:
				sched.append([clampf(float(it[0]) + rng.randf_range(-0.6, 0.6), 0.0, 23.9), it[1]])
			defs.append({"id": "skn_%02d" % idx, "name": title, "role": role, "group": People.ROLE_GROUP[role], "story_action": "", 
				"traits": {"cesaret": People._range(rng, tr[0]), "saldirganlik": People._range(rng, tr[1]), "sabir": People._range(rng, tr[2]), "sosyal": People._range(rng, tr[3])}, 
				"wealth": People._range(rng, tr[4]), "home": home, "work": Vector3.INF, "work_yaw": 0.0, "schedule": sched, 
				"look": People.appearance(rng, role, female)})
			idx += 1
	for d in defs:
		var same: Array = defs.filter( func(o): return o["group"] == d["group"] and o["id"] != d["id"])
		var fr: Array = []
		for i in mini(2, same.size()):
			fr.append(same[rng.randi() % same.size()]["id"])
		d["friends"] = fr
	for d in defs:
		var n: = NPC.new()
		n.npc_id = d["id"]
		n.nav = nav
		n.setup_identity({"npc_name": d["name"], "role": d["role"], "group": d["group"], "story_action": "", 
			"traits": d["traits"], "wealth": d["wealth"], "home": d["home"], "work": d["work"], "work_yaw": d["work_yaw"], 
			"schedule": d["schedule"], "friends": d["friends"]}, d["look"])
		n.player = main.player
		n.main = main
		main.add_child(n)
		n.global_position = (d["home"] as Vector3) + Vector3(0, 0.1, 0)
		n.interact = Interactable.create(n, Vector3(0, 1, 0), 1.3, n.npc_name + " ile konuş", "npc", n)
		n.said.connect(main._on_npc_said)
		main.npcs.append(n)
		residents.append(n)
	main.apply_npc_density()
	for n in residents:
		n.place_now()

func _spawn_cars() -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = 2626

	var slots: Array = []
	var zs: Array = [YeniBolge.Z0] + YeniBolge.ZR.map( func(r): return float(r[0])) + [YeniBolge.Z1]
	var xs: Array = [YeniBolge.X0] + YeniBolge.XR.map( func(r): return float(r[0])) + [YeniBolge.X1]
	for j in zs.size() - 1:
		var za: float = float(zs[j]) + (12.0 if j > 0 else 6.0)
		var zb: float = float(zs[j + 1]) - (12.0 if j + 1 < zs.size() - 1 else 6.0)
		var zm: float = (float(zs[j]) + float(zs[j + 1])) * 0.5
		var z: = za
		while z < zb:
			if j % 2 == 1 and absf(z - zm) < 7.0:
				z += 6.5
				continue
			for s in [-1.0, 1.0]:
				slots.append([Vector3(890.0 + s * 5.9, 0.3, z), 0.0 if s > 0.0 else PI])
			z += 6.5
	for i in xs.size() - 1:
		var xa: float = float(xs[i]) + (12.0 if i > 0 else 6.0)
		var xb: float = float(xs[i + 1]) - (12.0 if i + 1 < xs.size() - 1 else 6.0)
		var xm: float = (float(xs[i]) + float(xs[i + 1])) * 0.5
		var x: = xa
		while x < xb:
			if i % 2 == 1 and absf(x - xm) < 7.0:
				x += 6.5
				continue
			for s in [-1.0, 1.0]:
				slots.append([Vector3(x, 0.3, -50.0 + s * 5.9), - PI * 0.5 if s > 0.0 else PI * 0.5])
			x += 6.5
	for sl in slots:
		if rng.randf() > 0.14:
			continue
		var mid: String = CarModels.random_civil(rng) if rng.randf() > 0.1 else "taksi"
		var c: Car = main.spawn_car(sl[0], float(sl[1]) + rng.randf_range(-0.03, 0.03), "civil", main._model_color(mid, rng), "", mid)
		parked.append(c)

	var tries: = 0
	while traffic.size() < TRAFIK_N and tries < 400:
		tries += 1
		var id: int = graph.get_point_ids()[rng.randi() % graph.get_point_count()]
		var cons: = graph.get_point_connections(id)
		var a: = graph.get_point_position(id)
		var b: = graph.get_point_position(cons[rng.randi() % cons.size()])
		var d: = b - a
		var ln: = d.length()
		if ln < 40.0:
			continue
		d /= ln
		var lane: float = 3.4 if (absf(a.x - 890.0) < 1.0 and absf(b.x - 890.0) < 1.0) or (absf(a.z + 50.0) < 1.0 and absf(b.z + 50.0) < 1.0) else 2.1
		var p: = a + d * rng.randf_range(16.0, ln - 16.0) + d.cross(Vector3.UP) * lane
		p.y = 0.3
		var free: = true
		for o in Car.all_cars:
			if is_instance_valid(o) and (o as Node3D).global_position.distance_to(p) < 14.0:
				free = false
				break
		if not free:
			continue
		var mid2: String = CarModels.random_civil(rng) if rng.randf() > 0.2 else "taksi"
		var c2: Car = main.spawn_car(p, atan2( - d.x, - d.z), "civil", main._model_color(mid2, rng), "", mid2)
		c2.road_graph = graph
		c2.mode = Car.Mode.TRAFFIC
		traffic.append(c2)
