class_name Territory
extends Node



signal zone_captured(name: String)

const BASE_COUNT: = {"Çarşı": 6, "Park": 3, "Doğu Yakası": 3, "Kuzey Yokuşu": 4, "Güney Sokakları": 3, "Yokuşbaşı": 7, 
	"Pazaryeri": 3, "Kavaklık": 3, "Çarşıbaşı": 5, "Yeşilevler": 5}

const KARTAL_NAMES: = ["Kartal Sinan", "Gaga Mesut", "Pençe Orhan", "Doğan Rıza", "Atmaca Ercan", "Şahin Bekir", "Kanat Yılmaz", 
	"Tüy Faruk", "Yırtıcı Cemal", "Kartal Nusret", "Akbaba Kenan", "Çaylak Onur", "Sert Ziya", "Pala Necdet", "Kara Kartal Ufuk"]
const KARTAL_TOPS: = [Color(0.65, 0.05, 0.08), Color(0.92, 0.92, 0.94), Color(0.1, 0.1, 0.12), Color(0.5, 0.05, 0.06)]
const NAMES: = ["Çakal Murat", "Topal Sedat", "Kıvırcık Ferhat", "Bıçkın Okan", "Sarı Erol", "Deli Cengiz", "Kel Tayfun", 
	"Kara Volkan", "Sinsi Ramazan", "Uzun Cevat", "Çekiç Hakan", "Fare Selçuk", "Zehir Ümit", "Kurt Levent", "Tilki Adnan"]
const GLOSS: = [Color(0.04, 0.04, 0.05), Color(0.3, 0.06, 0.12), Color(0.2, 0.24, 0.12), Color(0.55, 0.04, 0.05), Color(0.06, 0.1, 0.3)]

var main: Node
var members: Array = []
var war_zone: = ""
var war_waves: = 0
var _war_out_t: = 0.0
var war_wave_no: = 0
var _wave_gap_t: = 0.0
var _tokens: Dictionary = {}
var _name_i: = 0
var _kname_i: = 0
var _spawn_seq: = 0

var courier: GangMember = null
var _courier_respawn: = -1.0
var _alarm_out_t: = 0.0
var _warned: = false

func setup(m: Node) -> void :
	main = m

func clear_all() -> void :
	for g in members.duplicate():
		if is_instance_valid(g):
			main.remove_npc(g)
	members.clear()
	_tokens.clear()
	mission_waves.clear()
	war_zone = ""
	courier = null
	_courier_respawn = -1.0
	Game.flags["yokus_alarm"] = false


func reset_or_populate() -> void :
	var ok: bool = not members.is_empty() and not (int(Game.flags.get("m_stage", 0)) in [5, 8, 9, 13, 14]) and int(Game.flags.get("m_stage", 0)) < 12
	for g in members:
		if not is_instance_valid(g) or g.is_neutralized() or g.is_lookout or g.is_boss:
			ok = false
			break
	if not ok:
		populate()
		return
	_tokens.clear()
	mission_waves.clear()
	war_zone = ""
	for g in members:
		g.alerted = false
		g.detect = 0.0
		g.always_hostile = false
		g.health = 100.0
		g.last_known = Vector3.INF
		g._fight_target = null
		g.global_position = g.post + Vector3(0, 0.1, 0)
		g.set_state(NPC.S.AT_PLACE)


func populate() -> void :
	clear_all()
	_carsi_i = 0
	for z in BASE_COUNT:
		var owner: String = Game.zones.get(z, Game.START_ZONES.get(z, "cakal"))
		if owner == "cakal" or owner == "kartal":
			for i in BASE_COUNT[z]:
				spawn_member(z, _zone_point(z), false)
	if Game.zones.get("Yokuşbaşı", "cakal") == "cakal" and not Game.flags.get("gate_open", false):
		spawn_gate_guards()
	var st: = int(Game.flags.get("m_stage", 0))
	if st == 14 and not Game.flags.get("hakim", false):
		spawn_boss()
	if st == 9 and not Game.has_item("gecis_karti"):
		spawn_courier()
	if st == 5 and not Game.flags.get("m5_done", false):
		spawn_lieutenant("haydar", false)
	if st == 8 and not Game.flags.get("m8_done", false):
		spawn_lieutenant("remzi", false)
	if st == 13:
		for id in ["haydar", "remzi"]:
			if not Game.flags.get("m13_" + id, false):
				spawn_lieutenant(id, true)
	if main.get("missions") != null:
		main.missions.on_populate()
	main.world.set_gate_open(Game.flags.get("gate_open", false))



const CARSI_SPOTS: = [Vector3(35.0, 0, 8.5), Vector3(31.5, 0, 8.4), Vector3(38.5, 0, 8.4), Vector3(35.0, 0, 12.5), 
	Vector3(28.0, 0, 8.4), Vector3(42.0, 0, 8.4), Vector3(35.0, 0, 16.0), Vector3(24.5, 0, 8.3), Vector3(45.5, 0, 8.3)]
const CARSI_REINF: = [Vector3(35.0, 0, 26.0), Vector3(35.0, 0, 32.0), Vector3(35.0, 0, 38.0), Vector3(35.0, 0, 21.0)]
var _carsi_i: = 0
var _war_hunt_t: = 0.0
const WAR_WAVES: = 1   # dalga 1 = bölgedeki adamlar, dalga 2 = tek takviye
const WAVE_SIZE: = 5

func outdoor_clear(p: Vector3) -> bool:
	for rect in main.world.building_rects:
		if (rect as Rect2).grow(0.5).has_point(Vector2(p.x, p.z)):
			return false
	if p.y <= -1.0 or p.y >= 2.0:
		return false
	# iç mekânlar dünyada x≥284, z>-8 bölgesinde ve x≥400'de duruyor; oralara kimse doğmasın
	if p.x >= 400.0 or (p.x >= 284.0 and p.z > 8.0) or p.z > 112.0 and p.x >= 100.0:
		return false
	var shape: = CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.55
	var query: = PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform.origin = Vector3(p.x, 0.98, p.z)
	query.collision_mask = 1
	return main.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func safe_spawn(pos: Vector3, zone: String = "") -> Vector3:
	if outdoor_clear(pos):
		return Vector3(pos.x, 0.12, pos.z)
	var best: = Vector3.INF
	var distance: = INF
	for id in main.pednav.astar.get_point_ids():
		var p: Vector3 = main.pednav.astar.get_point_position(id)
		if (zone != "" and Game.zone_at(p) != zone) or not outdoor_clear(p):
			continue
		var d: = p.distance_squared_to(pos)
		if d < distance:
			distance = d
			best = p
	if best == Vector3.INF and zone != "":
		return safe_spawn(pos)
	return best + Vector3(0, 0.12, 0) if best != Vector3.INF else Vector3(0, 0.12, 0)

func _zone_point(z: String, avoid: Vector3 = Vector3.INF, min_d: float = 0.0) -> Vector3:
	if z == "Çarşı":
		var list: Array = CARSI_REINF if avoid != Vector3.INF else CARSI_SPOTS
		var cp: Vector3 = list[_carsi_i % list.size()]
		_carsi_i += 1
		return cp + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.3, 0.3))
	var r: Rect2 = Game.ZONES[z]
	var best: = Vector3(r.get_center().x, 0, r.get_center().y)
	for i in 30:
		var p: Vector3 = main.pednav.random_point_in(r)
		if outdoor_clear(p) and (avoid == Vector3.INF or p.distance_to(avoid) > min_d):
			return p
	return safe_spawn(best, z)

func spawn_member(z: String, pos: Vector3, attack: bool, weapon_override: String = "", gang_override: String = "") -> GangMember:
	pos = safe_spawn(pos, z)
	var g: = GangMember.new()
	_spawn_seq += 1
	var gang: String = gang_override if gang_override != "" else ("kartal" if Game.SOUTH_ZONES.has(z) else "cakal")
	g.gang = gang
	g.npc_id = ("kartal_%d" if gang == "kartal" else "cakal_%d") % _spawn_seq
	var nm: String
	if gang == "kartal":
		nm = KARTAL_NAMES[_kname_i % KARTAL_NAMES.size()]
		_kname_i += 1
	else:
		nm = NAMES[_name_i % NAMES.size()]
		_name_i += 1
	var w: String = weapon_override
	if w == "":
		var r: = randf()
		w = "bicak" if r < 0.3 else ("sopa" if r < 0.6 else "")
	var look: Dictionary
	if gang == "kartal":
		var top: Color = KARTAL_TOPS[randi() % KARTAL_TOPS.size()]
		look = {"top": top, "bottom": Color(0.08, 0.08, 0.1) if top.v > 0.5 else Color(0.92, 0.92, 0.94), "hair_col": Color(0.06, 0.05, 0.04), 
			"skin": [Color(0.84, 0.64, 0.48), Color(0.74, 0.55, 0.4), Color(0.9, 0.73, 0.58)][randi() % 3], 
			"gender": "m", "hair": ["short", "bald", "fade"][randi() % 3], "beard": randf() < 0.45, "stubble": true, "style": "shirt" if randf() < 0.5 else "puffer", 
			"skinny": false, "shoes": "sneaker", "shoe_col": Color(0.95, 0.95, 0.95), "accent": Color(0.85, 0.1, 0.1), 
			"nose": randf_range(1.0, 1.4), "build": randf_range(1.05, 1.3)}
	else:
		look = {"top": GLOSS[randi() % GLOSS.size()], "bottom": Color(0.05, 0.05, 0.06), "hair_col": Color(0.06, 0.05, 0.04), 
			"skin": [Color(0.84, 0.64, 0.48), Color(0.74, 0.55, 0.4), Color(0.9, 0.73, 0.58)][randi() % 3], 
			"gender": "m", "hair": "fade" if randf() < 0.6 else "cap", "stubble": true, "style": "puffer", "skinny": true, 
			"shoes": "sneaker", "shoe_col": Color(0.08, 0.08, 0.08) if randf() < 0.5 else Color(0.95, 0.95, 0.95), 
			"accent": Color(0.08, 0.08, 0.1), "nose": randf_range(1.0, 1.35), "build": randf_range(0.95, 1.2)}
	g.setup_identity({"npc_name": nm, "role": "genc", "group": "kartallar" if gang == "kartal" else "cakallar", 
		"traits": {"cesaret": randf_range(0.65, 0.95), "saldirganlik": randf_range(0.6, 0.95), "sabir": randf_range(0.1, 0.4), "sosyal": 0.4}, 
		"wealth": 0.3, "home": pos, "schedule": []}, look)
	g.weapon = w
	if z == "Yokuşbaşı" and Game.guns_unlocked() and randf() < 0.35:
		g.gun = "tabanca"
	if gang == "kartal" and Game.guns_unlocked() and z in ["Çarşıbaşı", "Yeşilevler"] and randf() < 0.3:
		g.gun = "tabanca"
	if gang == "kartal":
		g.health = 115.0
	g.post = pos
	g.post_yaw = randf() * TAU if z != "Çarşı" else PI + randf_range(-0.9, 0.9)
	g.zone = z
	g.territory = self
	g.player = main.player
	g.main = main
	main.add_child(g)
	g.global_position = pos + Vector3(0, 0.1, 0)
	g.model.set_weapon(w)
	g.set_state(NPC.S.AT_PLACE)
	g.interact = Interactable.create(g, Vector3(0, 1, 0), 1.3, nm + " ile konuş", "npc", g)
	g.said.connect(main._on_npc_said)
	members.append(g)
	main.npcs.append(g)
	if attack:
		g.detect = 1.0
		g.alerted = true
		g.last_known = main.player.global_position
		g.start_fight(main.player)
	return g

func spawn_lookout() -> GangMember:
	var pc: Vector2 = main.world.park_rect.get_center()
	var g: = spawn_member("Park", Vector3(pc.x + 14, 0, pc.y - 6), false, "bicak")
	g.npc_name = "Gözcü Fikret"
	g.is_lookout = true
	g.always_hostile = true
	g.post_yaw = PI
	g.health = 80.0
	return g

func spawn_boss() -> GangMember:
	for g in members:
		if is_instance_valid(g) and g.boss_id == "necmi" and not g.is_neutralized():
			return g
	var hq: Vector3 = main.world.points["kiraathane"] + Vector3(0, 0, -5.0)
	var b: = spawn_member("Yokuşbaşı", hq, false, "bicak")
	b.npc_name = "Çakal Necmi"
	b.boss_id = "necmi"
	b.gun = "altipatlar"
	b.is_boss = true
	b.always_hostile = true
	b.health = 230.0
	b.post_yaw = 0.0
	b.traits["cesaret"] = 1.0
	b.model.setup_appearance(boss_look("necmi"))
	b.model.set_weapon("bicak")
	for off in [Vector3(-3, 0, 0.5), Vector3(3, 0, 0.5)]:
		var gd: = spawn_member("Yokuşbaşı", hq + off, false, "sopa")
		gd.always_hostile = true
		gd.post_yaw = 0.0
		gd.gun = "tabanca"
	final_zone = "Yokuşbaşı"
	final_left = maxi(0, FINAL_MAX - zone_alive("Yokuşbaşı").size())
	start_mission_waves("boss_necmi", "Yokuşbaşı", "cakal", _near_members(hq, 6.0, b), b)
	return b


static func boss_look(id: String) -> Dictionary:
	match id:
		"haydar":
			return {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.9, 0.88, 0.84), "bottom": Color(0.15, 0.15, 0.17), 
				"hair": "bald", "beard": true, "hair_col": Color(0.12, 0.1, 0.08), "build": 1.4, "height": 1.04, "apron": true, 
				"skin": Color(0.8, 0.6, 0.45), "nose": 1.45, "shoes": "dress", "accent": Color(0.55, 0.05, 0.05)}
		"remzi":
			return {"gender": "m", "age": "orta", "style": "coat", "top": Color(0.36, 0.2, 0.1), "bottom": Color(0.1, 0.1, 0.12), 
				"hair": "short", "hair_col": Color(0.05, 0.04, 0.03), "stubble": true, "build": 0.9, "height": 1.03, "skinny": true, 
				"skin": Color(0.86, 0.68, 0.52), "nose": 1.2, "mole": true, "shoes": "dress", "accent": Color(0.85, 0.7, 0.2)}
		"yasar":
			return {"gender": "m", "age": "genc", "style": "puffer", "top": Color(0.65, 0.05, 0.08), "bottom": Color(0.92, 0.92, 0.94), 
				"hair": "fade", "hair_col": Color(0.05, 0.04, 0.03), "stubble": true, "build": 1.2, "height": 1.05, "skinny": false, 
				"skin": Color(0.8, 0.6, 0.45), "nose": 1.35, "shoes": "sneaker", "shoe_col": Color(0.95, 0.95, 0.95), "accent": Color(0.95, 0.95, 0.95), "mole": true}
		"selim":
			return {"gender": "m", "age": "genc", "style": "puffer", "top": Color(0.95, 0.45, 0.05), "bottom": Color(0.1, 0.1, 0.12), 
				"hair": "fade", "hair_col": Color(0.1, 0.08, 0.06), "stubble": true, "build": 1.0, "height": 1.02, "skinny": true, 
				"skin": Color(0.86, 0.68, 0.52), "nose": 1.15, "shoes": "sneaker", "shoe_col": Color(0.95, 0.95, 0.95), "accent": Color(0.1, 0.1, 0.1)}
		"harun":
			return {"gender": "m", "age": "orta", "style": "coat", "top": Color(0.14, 0.15, 0.13), "bottom": Color(0.12, 0.12, 0.12), 
				"hair": "bald", "beard": true, "hair_col": Color(0.2, 0.18, 0.16), "build": 1.35, "height": 1.06, 
				"skin": Color(0.78, 0.58, 0.43), "nose": 1.35, "shoes": "boot", "accent": Color(0.95, 0.5, 0.1)}
		"kenan":
			return {"gender": "m", "age": "yasli", "style": "suit", "top": Color(0.3, 0.32, 0.3), "bottom": Color(0.2, 0.2, 0.2), 
				"hair": "short", "hair_col": Color(0.82, 0.82, 0.8), "beard": true, "build": 1.2, "height": 1.04, 
				"skin": Color(0.82, 0.63, 0.48), "nose": 1.45, "shoes": "dress", "accent": Color(0.95, 0.5, 0.1)}
		"sedat":
			return {"gender": "m", "age": "orta", "style": "puffer", "top": Color(0.05, 0.05, 0.06), "bottom": Color(0.05, 0.05, 0.06), 
				"hair": "cap", "hair_col": Color(0.06, 0.05, 0.04), "stubble": true, "build": 1.15, "height": 0.98, 
				"skin": Color(0.8, 0.6, 0.45), "nose": 1.5, "shoes": "sneaker", "accent": Color(0.6, 0.05, 0.05), "mole": true}
		"necati":
			return {"gender": "m", "age": "genc", "style": "shirt", "top": Color(0.92, 0.9, 0.84), "bottom": Color(0.2, 0.2, 0.22), 
				"hair": "short", "hair_col": Color(0.1, 0.08, 0.06), "stubble": true, "build": 0.95, "apron": true, 
				"skin": Color(0.86, 0.68, 0.52), "nose": 1.2, "shoes": "sneaker"}
		"necmi2":
			return boss_look("necmi")
		"rifat":
			return {"gender": "m", "age": "orta", "style": "suit", "top": Color(0.12, 0.12, 0.14), "bottom": Color(0.1, 0.1, 0.12), 
				"hair": "short", "hair_col": Color(0.55, 0.55, 0.55), "beard": true, "build": 1.3, "height": 1.04, "skin": Color(0.82, 0.62, 0.47), 
				"nose": 1.4, "shoes": "dress", "accent": Color(0.85, 0.1, 0.1)}
		_:
			return {"gender": "m", "age": "orta", "style": "suit", "top": Color(0.62, 0.64, 0.68), "bottom": Color(0.2, 0.2, 0.22), 
				"hair": "short", "hair_col": Color(0.3, 0.3, 0.3), "beard": true, "build": 1.25, "skin": Color(0.78, 0.6, 0.45), 
				"nose": 1.3, "shoes": "dress", "accent": Color(0.6, 0.1, 0.1)}



func spawn_lieutenant(id: String, armed: bool) -> GangMember:
	for g in members:
		if is_instance_valid(g) and g.boss_id == id and not g.is_neutralized():
			return g
	var pos: Vector3
	var z: String
	if armed:
		pos = main.world.points["kiraathane"] + Vector3(-5.0 if id == "haydar" else 5.0, 0, -9.0)
		z = "Yokuşbaşı"
	elif id == "haydar":
		var pc: Vector2 = main.world.park_rect.get_center()
		pos = Vector3(pc.x - 12.0, 0, pc.y + 8.0)
		z = "Park"
	else:
		# v0.27.1: Remzi, Çakal Yamacı'ndaki Necmi Oto Galeri'nin önünde (galeri görevi)
		pos = main.world.points.get("estate_necmi_galeri", Vector3(-84.5, 0, 129)) + Vector3(2.2, 0, 0)
		z = "Çakal Yamacı"
	var b: = spawn_member(z, pos, false, "bicak")
	b.npc_name = "Kasap Haydar" if id == "haydar" else "Tilki Remzi"
	b.boss_id = id
	b.is_boss = true
	b.always_hostile = true
	b.health = 190.0 if id == "haydar" else 160.0
	b.traits["cesaret"] = 1.0
	b.traits["saldirganlik"] = 0.95 if id == "haydar" else 0.75
	b.model.setup_appearance(boss_look(id))
	if armed:
		b.gun = "pompali" if id == "haydar" else "tabanca"
	b.model.set_weapon(b.weapon)
	b.post_yaw = PI if not armed else 0.0
	var n_guards: = 3 if not armed else 2
	for k in n_guards:
		var a: = k * TAU / n_guards
		var off: = Vector3(cos(a), 0, sin(a)) * 3.0
		if z == "Çakal Yamacı":
			off = [Vector3(0.6, 0, -3.2), Vector3(0.6, 0, 3.2), Vector3(2.4, 0, 0)][k % 3]
		var gd: = spawn_member(z, pos + off, false, "sopa" if k % 2 == 0 else "bicak")
		gd.always_hostile = true
		if armed and k == 0:
			gd.gun = "tabanca"
	start_mission_waves("boss_" + id + ("_son" if armed else ""), z, "cakal", _near_members(pos, 5.0, b), b)
	return b


func spawn_kartal_boss(id: String) -> GangMember:
	for g in members:
		if is_instance_valid(g) and g.boss_id == id and not g.is_neutralized():
			return g
	var P: Dictionary = main.world.points
	var pos: Vector3
	var z: String
	if id == "yasar":
		var kd: Vector3 = main.world.shops["kahve"]["door_out"]
		pos = kd + Vector3(0, 0, -3.0 if kd.z > -200.0 else 3.0)
		z = "Çarşıbaşı"
	else:
		pos = P["site_office"] + Vector3(0, 0, 1.5)
		z = "Yeşilevler"
	var b: = spawn_member(z, pos, false, "bicak" if id == "yasar" else "sopa", "kartal")
	b.npc_name = "Bıçkın Yaşar" if id == "yasar" else "Kartal Rıfat"
	b.boss_id = id
	b.is_boss = true
	b.always_hostile = true
	b.health = 210.0 if id == "yasar" else 200.0
	b.traits["cesaret"] = 1.0
	b.traits["saldirganlik"] = 0.95
	b.model.setup_appearance(boss_look(id))
	b.gun = "tabanca" if id == "yasar" else "pompali"
	b.model.set_weapon(b.weapon)
	b.post_yaw = 0.0
	var n_guards: = 4 if id == "yasar" else 3
	for k in n_guards:
		var a: = k * TAU / n_guards + 0.4
		var gd: = spawn_member(z, pos + Vector3(cos(a), 0, sin(a)) * 3.2, false, "sopa" if k % 2 == 0 else "bicak", "kartal")
		gd.always_hostile = true
		if k == 0:
			gd.gun = "tabanca"
	if id == "rifat":
		final_zone = "Yeşilevler"
		final_left = maxi(0, FINAL_MAX - zone_alive("Yeşilevler").size())
	start_mission_waves("boss_" + id, z, "kartal", _near_members(pos, 5.0, b), b)
	return b


## v0.23: Üçüncü/Dördüncü perde için hikâye düşmanları (Doğu Kurtları, Necmi'nin kalıntıları)
const KURT_NAMES: = ["Kurt Erkan", "Bozkurt Cemal", "Kara Tilki Okan", "Pençe Selçuk", "Yeleli Burak", "Gri Kaya", "Sırtlan Emre", "Ulumacı Taner", 
	"Kurt Levent", "Diş Mert", "Çakır Sinan", "Kır Kurt Ozan"]
var _kurt_i: = 0

func _kurt_look() -> Dictionary:
	var tops: = [Color(0.3, 0.33, 0.24), Color(0.42, 0.42, 0.44), Color(0.18, 0.2, 0.16), Color(0.55, 0.5, 0.4)]
	return {"top": tops[randi() % tops.size()], "bottom": Color(0.16, 0.17, 0.15), "hair_col": Color(0.08, 0.06, 0.05), 
		"skin": [Color(0.84, 0.64, 0.48), Color(0.74, 0.55, 0.4), Color(0.9, 0.73, 0.58)][randi() % 3], 
		"gender": "m", "hair": ["short", "fade", "cap"][randi() % 3], "beard": randf() < 0.5, "stubble": true, "style": "coat" if randf() < 0.5 else "puffer", 
		"skinny": false, "shoes": "boot" if randf() < 0.5 else "sneaker", "shoe_col": Color(0.2, 0.16, 0.12), "accent": Color(0.95, 0.5, 0.1), 
		"nose": randf_range(1.0, 1.4), "build": randf_range(1.05, 1.3)}

## Hikâye düşmanı: konum zorla korunur (safe_spawn'a takılmaz), çete "kurt", "cakal" ya da "kartal".
func spawn_story_member(z: String, pos: Vector3, attack: bool, weapon: String, gang: String) -> GangMember:
	if pos.y < 2.0 and not outdoor_clear(pos):
		pos = safe_spawn(pos, z if Game.ZONES.has(z) else "")
	var g: = spawn_member(z, pos, false, weapon, gang)
	g.global_position = pos + Vector3(0, 0.12, 0)
	g.post = pos
	g.reset_physics_interpolation()
	if gang == "kurt":
		g.npc_name = KURT_NAMES[_kurt_i % KURT_NAMES.size()]
		_kurt_i += 1
		g.model.setup_appearance(_kurt_look())
		g.model.set_weapon(weapon)
		g.health = 115.0
	g.always_hostile = true
	if pos.y > 2.0:
		g.set_meta("elevated", true)
	if attack:
		g.detect = 1.0
		g.alerted = true
		g.last_known = main.player.global_position
		g.start_fight(main.player)
	return g

func spawn_story_squad(z: String, center: Vector3, n: int, tag: String, guns: int, gang: String, attack: bool = true, waves: bool = true) -> Array:
	var out: Array = []
	for k in n:
		var a: = k * TAU / n
		var w: String = ["sopa", "bicak", ""][k % 3]
		var g: = spawn_story_member(z, center + Vector3(cos(a), 0, sin(a)) * 2.6, attack, w, gang)
		g.set_meta("squad", tag)
		if k < guns:
			g.gun = "tabanca"
		out.append(g)
	if waves:
		start_mission_waves("squad_" + tag, z, gang, out, null, tag)
	return out

func spawn_story_boss(id: String, nm: String, z: String, pos: Vector3, melee: String, gun: String, hp: float, n_guards: int, guard_guns: int, gang: String, cap: bool = false) -> GangMember:
	for g in members:
		if is_instance_valid(g) and g.boss_id == id and not g.is_neutralized():
			return g
	var b: = spawn_story_member(z, pos, false, melee, gang)
	b.npc_name = nm
	b.boss_id = id
	b.is_boss = true
	b.health = hp
	b.traits["cesaret"] = 1.0
	b.traits["saldirganlik"] = 0.9
	b.model.setup_appearance(boss_look(id))
	b.gun = gun
	b.model.set_weapon(melee)
	for k in n_guards:
		var a: = k * TAU / maxi(1, n_guards) + 0.4
		var gd: = spawn_story_member(z, pos + Vector3(cos(a), 0, sin(a)) * 3.2, false, "sopa" if k % 2 == 0 else "bicak", gang)
		if k < guard_guns:
			gd.gun = "tabanca"
	if cap:
		final_zone = z
		final_left = maxi(0, FINAL_MAX - zone_alive(z).size())
	start_mission_waves("boss_" + id, z, gang, _near_members(pos, 5.0, b), b)
	return b

func spawn_kartal_squad(z: String, center: Vector3, n: int, tag: String, guns: int = 0, attack: bool = true) -> Array:
	var out: Array = []
	for k in n:
		var a: = k * TAU / n
		var g: = spawn_member(z, center + Vector3(cos(a), 0, sin(a)) * 2.5, attack, "", "kartal")
		g.always_hostile = attack
		g.set_meta("squad", tag)
		if k < guns:
			g.gun = "tabanca"
		out.append(g)
	start_mission_waves("squad_" + tag, z, "kartal", out, null, tag)
	return out

func squad_alive(tag: String) -> int:
	var n: = 0
	for g in members:
		if is_instance_valid(g) and g.has_meta("squad") and g.get_meta("squad") == tag and not g.is_neutralized():
			n += 1
	return n





## Boss çatışmalarında (Necmi, Kartal Rıfat) toplam düşman sınırı: boss + korumalar + bölge + takviye en fazla 20.
const FINAL_MAX: = 20
var final_left: = -1
var final_zone: = ""

func _final_cap(n: int, z: String) -> int:
	if final_left < 0 or z != final_zone:
		return n
	var k: = mini(n, final_left)
	final_left -= k
	return k

var mission_waves: Array = []
var _mw_t: = 0.0

func _near_members(c: Vector3, r: float, except: Node) -> Array:
	return members.filter( func(g): return is_instance_valid(g) and g != except and not g.is_neutralized() and g.global_position.distance_to(c) < r)

func start_mission_waves(key: String, z: String, gang: String, group: Array, anchor: GangMember = null, squad: String = "") -> void :
	if Game.flags.get("mw_" + key, false):
		return
	for e in mission_waves:
		if e["key"] == key:
			e["group"].append_array(group)
			return
	mission_waves.append({"key": key, "zone": z, "gang": gang, "group": group.duplicate(), "anchor": anchor, "squad": squad, 
		"left": WAR_WAVES, "engaged": false, "n": 0})

func mission_wave_active() -> bool:
	for e in mission_waves:
		if e["engaged"]:
			return true
	return false

func process_mission_waves(delta: float) -> void :
	if mission_waves.is_empty():
		return
	_mw_t -= delta
	if _mw_t > 0.0:
		return
	_mw_t = 0.5
	var pp: Vector3 = main.player.global_position
	for e in mission_waves.duplicate():
		var grp: Array = (e["group"] as Array).filter( func(g): return is_instance_valid(g) and not g.is_neutralized())
		e["group"] = grp
		var anchor = e["anchor"]
		var boss_alive: bool = anchor != null and is_instance_valid(anchor) and not anchor.is_neutralized()
		if anchor != null and not boss_alive:
			mission_waves.erase(e)
			Game.flags["mw_" + e["key"]] = true
			continue
		if not e["engaged"]:
			var all: Array = grp.duplicate()
			if boss_alive:
				all.append(anchor)
			for g in all:
				if (g.alerted or g.state in [NPC.S.FIGHT, NPC.S.ALERT]) and g.global_position.distance_to(pp) < 45.0:
					e["engaged"] = true
					break
			if not e["engaged"]:
				continue
			if anchor != null:
				for g in zone_alive(e["zone"]):
					if g != anchor and not grp.has(g) and not g.disband:
						g.always_hostile = true
						if not g.alerted:
							g.become_alert(main.player)
						grp.append(g)
				if war_zone == e["zone"]:
					war_waves = 0
			main.hud.show_notify("Dalga 1/2: %d kişi. Hepsini indir, sonra takviye gelecek." % (grp.size() + (1 if boss_alive else 0)))
		if grp.is_empty() and int(e["left"]) > 0:
			e["left"] = int(e["left"]) - 1
			e["n"] = int(e["n"]) + 1
			var wn: = _final_cap(WAVE_SIZE, e["zone"])
			if wn <= 0:
				continue
			main.hud.show_notify("Dalga 2/2: takviye geliyor! %d kişi" % wn)
			Sfx.play("alarm_shout", -4.0)
			for i in wn:
				var g: GangMember = spawn_story_member(e["zone"], _wave_point(pp), true, ["sopa", "bicak", ""][i % 3], "kurt") if e["gang"] == "kurt" else spawn_member(e["zone"], _wave_point(pp), true, "", e["gang"])
				g.always_hostile = true
				if e["squad"] != "":
					g.set_meta("squad", e["squad"])
				if Game.guns_unlocked() and i == 0:
					g.gun = "tabanca"
				grp.append(g)
		elif grp.is_empty() and int(e["left"]) <= 0 and not boss_alive:
			mission_waves.erase(e)
			Game.flags["mw_" + e["key"]] = true


func _wave_point(pp: Vector3) -> Vector3:
	var a: AStar3D = main.pednav.astar
	var cands: Array = []
	for id in a.get_point_ids():
		var p: = a.get_point_position(id)
		var d: = Vector2(p.x - pp.x, p.z - pp.z).length()
		if d > 14.0 and d < 32.0 and outdoor_clear(p):
			cands.append(p)
	if cands.is_empty():
		return safe_spawn(pp + Vector3(18, 0, 0))
	return cands.pick_random()


func _carry_to_hospital(g: GangMember) -> void :
	main.hud.show_notify("%s ağır yaralı! Ambulans çağrıldı." % g.npc_name)
	get_tree().create_timer(9.0).timeout.connect( func():
		if is_instance_valid(g):
			main.hud.show_notify("Ambulans %s'ı hastaneye kaldırdı." % g.npc_name)
			members.erase(g)
			main.remove_npc(g))


func request_token(target: Node3D, who: Node) -> bool:
	var key: = target.get_instance_id()
	var arr: Array = _tokens.get(key, [])
	arr = arr.filter( func(a): return is_instance_valid(a) and a.state == NPC.S.FIGHT and a._fight_target == target)
	if arr.has(who):
		_tokens[key] = arr
		return true
	var limit: = 3 if target != main.player else 2
	if arr.size() < limit:
		arr.append(who)
		_tokens[key] = arr
		return true
	_tokens[key] = arr
	return false

func release_token(who: Node) -> void :
	for key in _tokens:
		(_tokens[key] as Array).erase(who)

func slot_angle(who: Node, target: Node3D) -> float:
	var ring: Array = []
	for g in members:
		if is_instance_valid(g) and g.state == NPC.S.FIGHT and g._fight_target == target:
			ring.append(g)
	var i: = maxi(0, ring.find(who))
	return float(i) / maxf(1.0, float(ring.size())) * TAU + target.get_instance_id() % 7


func alert(pos: Vector3, target: Node3D, radius: float, src: Node) -> void :
	for g in members:
		if is_instance_valid(g) and g != src and g.state not in [NPC.S.DEAD, NPC.S.DOWN, NPC.S.FIGHT] and g.global_position.distance_to(pos) < radius and g.mission_target():
			g.last_known = target.global_position
			g.detect = 1.0
			g.alerted = true
			g.start_fight(target)

func nearest_threat(g: GangMember) -> Node3D:
	var best: Node3D = null
	var bd: = 18.0
	for n in main.npcs:
		if is_instance_valid(n) and n is NPC and n.is_crew and n.is_alive() and n.state != NPC.S.DOWN:
			var d: float = n.global_position.distance_to(g.global_position)
			if d < bd:
				bd = d
				best = n
	return best


func find_enemy_for(crew: NPC) -> Node3D:
	var best: Node3D = null
	var bd: = 20.0
	for n in main.npcs:
		if not is_instance_valid(n) or n == crew or not (n is NPC) or not n.is_alive() or n.state == NPC.S.DOWN or n.is_crew:
			continue
		if n is GangMember and not n.mission_target():
			continue
		var hostile: bool = (n is GangMember and (n.alerted or n.state == NPC.S.FIGHT)) or (n.state == NPC.S.FIGHT and (n._fight_target == main.player or (n._fight_target is NPC and n._fight_target.is_crew)))
		if not hostile:
			continue
		var d: float = n.global_position.distance_to(crew.global_position)
		if d < bd:
			bd = d
			best = n
	return best


func zone_alive(z: String) -> Array:
	return members.filter( func(g): return is_instance_valid(g) and g.zone == z and not g.is_neutralized())

func on_member_down(g: GangMember, by: Node3D) -> void :
	main.missions.on_member_down(g)
	if by is NPC and by.is_crew and main.get("crew_talk") != null:
		main.crew_talk.on_crew_takedown(by)
	if g.boss_id != "":
		_carry_to_hospital(g)
		main.missions.on_boss_down(g.boss_id)
		return
	if g.is_courier:
		courier = null
		return
	if by == main.player or (by is NPC and by.is_crew):
		Game.rep_sokak = mini(100, Game.rep_sokak + 2)
		Game.reputation_changed.emit(Game.rep_mahalle, Game.rep_sokak)
		var owner: String = Game.zones.get(g.zone, "")
		var war_on: bool = Game.flags.get("savas", false) if g.gang == "cakal" else Game.flags.get("kartal_savas", false)
		if war_zone == "" and war_on and owner == g.gang:
			start_war(g.zone)

func gang_title(z: String) -> String:
	return "Kartallar" if Game.zones.get(z, "") == "kartal" else "Çakallar"

func start_war(z: String) -> void :
	var owner: String = Game.zones.get(z, "")
	if war_zone != "" or (owner != "cakal" and owner != "kartal"):
		return
	if z == "Yokuşbaşı" and not Game.flags.get("gate_open", false):
		return
	war_zone = z
	war_waves = WAR_WAVES
	war_wave_no = 0
	_wave_gap_t = 0.0
	_war_out_t = 0.0
	for e in mission_waves:
		if e["zone"] == z:
			war_waves = 0
	main.hud.show_notify("BÖLGE SAVAŞI: %s! Dalga 1/2: %d kişi. %s temizle." % [z, zone_alive(z).size(), "Kartalları" if owner == "kartal" else "Çakalları"])
	Sfx.play("alarm", -2.0, 0.8)
	for g in zone_alive(z):
		g.always_hostile = true
		if not g.alerted:
			g.become_alert(main.player)

## Necmi çatışmasında ekipten 2 kişiye tabanca; çatışma bitince geri alınır.
var _cg_t: = 0.0
func _sync_crew_guns(delta: float) -> void :
	_cg_t -= delta
	if _cg_t > 0.0:
		return
	_cg_t = 1.0
	var st: int = main.missions.stage()
	var active: bool = (st == 14 and not Game.flags.get("mw_boss_necmi", false)) or (st == 49 and not Game.flags.get("mw_boss_necmi2", false))
	var crew: Array = main.crew_members()
	var armed: = 0
	for n in crew:
		if n.crew_gun != "":
			if active and armed < 2:
				armed += 1
			else:
				n.crew_gun = ""
				n.model.set_weapon(n.weapon)
	if not active:
		return
	var given: Array = []
	for n in crew:
		if armed >= 2:
			break
		if n.crew_gun == "":
			n.crew_gun = "tabanca"
			n.model.set_weapon("tabanca")
			armed += 1
			given.append(n.npc_name)
	if not given.is_empty():
		main.hud.show_notify("Necmi'ye karşı tabanca verildi: %s" % ", ".join(given))

var _empty_zone_t: = 0.0
var _home_fix_t: = 0.0
func process_war(delta: float) -> void :
	_home_fix_t -= delta
	if _home_fix_t <= 0.0:
		_home_fix_t = 1.5
		for g in members:
			if is_instance_valid(g) and g.state == NPC.S.HOME:
				g.set_state(NPC.S.AT_PLACE)   # v0.27.4: gizli kalmış (eve gönderilmiş) çete üyesini geri getir
	_sync_crew_guns(delta)
	process_mission_waves(delta)
	if war_zone == "":
		_check_empty_enemy_zone(delta)
		return
	var pz: = Game.zone_at(main.player.global_position)
	if pz != war_zone:
		_war_out_t += delta

		var limit: = 90.0 if _is_mission_war() else 25.0
		if _war_out_t > limit:
			main.hud.show_notify("Geri çekildin. %s %s elinde kaldı." % [war_zone, gang_title(war_zone)])
			war_zone = ""
			return
	else:
		_war_out_t = 0.0
	var alive: = war_alive()


	_war_hunt_t -= delta
	if _war_hunt_t <= 0.0 and pz == war_zone:
		_war_hunt_t = 2.0
		var pp: Vector3 = main.player.global_position
		for g in alive:
			var previous: Vector3 = g.get_meta("war_previous", g.global_position)
			var stuck: float = float(g.get_meta("war_stuck", 0.0))
			stuck = stuck + 2.0 if g.global_position.distance_to(previous) < 0.6 and g.global_position.distance_to(pp) > 4.0 else 0.0
			g.set_meta("war_previous", g.global_position)
			g.set_meta("war_stuck", stuck)
			if not outdoor_clear(g.global_position) or (stuck >= 10.0 and not g.visible_on_screen):
				g.global_position = safe_spawn(_zone_point(war_zone, pp, 18.0), war_zone)
				g.velocity = Vector3.ZERO
				g._path = PackedVector3Array()
				g.reset_physics_interpolation()
				g._show(true)
				g.set_meta("war_stuck", 0.0)
				g.last_known = pp
				g.set_state(NPC.S.ALERT)
			if g.state in [NPC.S.FIGHT, NPC.S.DIALOG, NPC.S.DOWN, NPC.S.DEAD] or g.disband or g.is_courier:
				continue
			if g.state == NPC.S.ALERT:
				g.last_known = pp
				continue
			g.always_hostile = true
			g.alerted = true
			g.last_known = pp
			g._search_pts.clear()
			g.set_state(NPC.S.ALERT)

			if g.global_position.distance_to(pp) > 60.0 and not g.visible_on_screen:
				g.global_position = _zone_point(war_zone, pp, 22.0) + Vector3(0, 0.1, 0)


	_wave_gap_t = maxf(0.0, _wave_gap_t - delta)
	if war_waves > 0 and alive.is_empty():
		_send_war_wave()
	elif alive.is_empty() and war_waves <= 0:
		capture(war_zone)

## v0.25.5: Savaş açıkken düşman bölgesinde hiç adam kalmadıysa (hepsi önceden indirildi ya da
## yeni gün gelmeden bölge boşaldı) "adamları temizle" hedefi takılı kalıyordu. Oyuncu böyle bir
## bölgeye girince savaş yine başlar: takviye dalgası gelir, o da temizlenince bölge alınır.
func _check_empty_enemy_zone(delta: float) -> void :
	_empty_zone_t -= delta
	if _empty_zone_t > 0.0:
		return
	_empty_zone_t = 2.0
	var pz: = Game.zone_at(main.player.global_position)
	var owner: String = Game.zones.get(pz, "")
	if owner != "cakal" and owner != "kartal":
		return
	var war_on: bool = Game.flags.get("savas", false) if owner == "cakal" else Game.flags.get("kartal_savas", false)
	if not war_on:
		return
	for e in mission_waves:
		if e["zone"] == pz:
			return
	if zone_alive(pz).filter( func(g): return g.gang == owner and not g.is_courier).is_empty():
		start_war(pz)

func _is_mission_war() -> bool:
	return war_zone == "Çarşı" and main.missions.stage() == 4

func _send_war_wave() -> void :
	war_waves -= 1
	war_wave_no += 1
	_wave_gap_t = 4.0
	var n: = _final_cap(WAVE_SIZE, war_zone)
	if n <= 0:
		return
	main.hud.show_notify("Dalga 2/2: takviye geliyor! %d kişi" % n)
	Sfx.play("alarm", -6.0, 1.1)
	var pp: Vector3 = main.player.global_position
	var base: = _zone_point(war_zone, pp, 22.0)
	for i in n:

		var p: = base + Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5))
		if Game.zone_at(p) != war_zone:
			p = base
		var wg: = spawn_member(war_zone, p + Vector3(0, 0.1, 0), true)
		if wg == null:
			continue
		wg.always_hostile = true
		if i == 0 and Game.guns_unlocked() and war_zone in ["Yokuşbaşı", "Çarşıbaşı", "Yeşilevler"]:
			wg.gun = "tabanca"

func war_progress() -> String:
	if war_zone == "":
		return ""
	return "Bölge savaşı: %s — kalan %d · dalga %d/2" % [war_zone, war_alive().size(), war_wave_no + 1]

## Savaşta sayılan adamlar: o bölgenin sahibi çeteden, kurye ya da dağılmış olmayanlar
func war_alive() -> Array:
	var owner: String = Game.zones.get(war_zone, "")
	return zone_alive(war_zone).filter( func(g): return not g.is_courier and not g.disband and (owner == "" or g.gang == owner))

func capture(z: String) -> void :
	war_zone = ""
	Game.set_zone(z, "biz")
	Game.add_money(250, "%s ele geçirildi" % z)
	Game.change_rep(-3, 8)
	main.hud.show_dialog("Bölge Ele Geçirildi", "%s artık bizim. Esnaf haraç verecek, hırtlar sana selam duracak.\nElindeki bölgeler: %d / %d" % [z, Game.owned_count(), Game.ZONES.size()], [])
	for n in main.npcs:
		if is_instance_valid(n) and n is NPC and not (n is GangMember) and Game.zone_at(n.home) == z:
			n.change(10.0, 0.0, -5.0, 15.0)
	zone_captured.emit(z)
	if main.get("crew_talk") != null:
		main.crew_talk.on_zone_captured()
	main.missions.on_zone_captured(z)


func daily_tick() -> void :
	var income: = 0
	for z in Game.zones:
		if Game.zones[z] == "biz" and not Game.START_ZONES.get(z, "") == "biz":
			income += 90
	if income > 0:
		Game.add_money(income, "Bölgelerden haraç")
	members = members.filter( func(g): return is_instance_valid(g))
	for z in BASE_COUNT:
		var zo: String = Game.zones.get(z, "")
		if zo == "cakal" or zo == "kartal":
			var have: = zone_alive(z).size()
			for i in maxi(0, BASE_COUNT[z] - have):
				spawn_member(z, _zone_point(z, main.player.global_position, 30.0), false)



func district_hostile() -> bool:
	return Game.flags.get("yokus_alarm", false) or Game.flags.get("gate_open", false)


func player_permitted() -> bool:
	return Game.has_item("gecis_karti") and Game.equipped == "" and main.crew_size() == 0 and Game.wanted == 0

func gate_line() -> String:
	if player_permitted():
		return ["Kartın var, geç. Ama sorun çıkarma.", "Necmi abinin misafiri misin? Geç bakalım.", "Ellerin görünsün, öyle geç."].pick_random()
	if Game.has_item("gecis_karti"):
		if Game.equipped != "":
			return "Kartın var ama elindekini bırak önce. Silahla giremezsin."
		if main.crew_size() > 0:
			return "Kart tek kişilik. Arkandaki adamları geri gönder."
		if Game.wanted > 0:
			return "Polis peşinde, buraya bela getirme. Defol."
	return ["Dur! Yokuşbaşı'na izinsiz giriş yok.", "Geri dön lan. Burası Çakalların mahallesi.", "Kartın yoksa bir adım daha atma.", "Sanayici kokusu alıyorum... Kaybol."].pick_random()

func gate_guards() -> Array:
	return members.filter( func(g): return is_instance_valid(g) and g.is_gate)

func spawn_gate_guards() -> void :
	for x in [-3.2, 3.2]:
		var g: = spawn_member("Yokuşbaşı", Vector3(x, 0, 111.2), false, "sopa")
		g.is_gate = true
		g.npc_name = "Kapıcı " + str(g.npc_name).get_slice(" ", 1)
		g.post_yaw = PI
		g.model.rotation.y = PI
		g.health = 120.0

func raise_district_alarm(msg: String) -> void :
	if Game.flags.get("yokus_alarm", false) or Game.flags.get("gate_open", false):
		return
	Game.flags["yokus_alarm"] = true
	_alarm_out_t = 0.0
	main.hud.show_notify(msg)
	Sfx.play("alarm", -3.0, 0.7)
	var pp: Vector3 = main.player.global_position
	for g in members.duplicate():
		if is_instance_valid(g) and g.zone == "Yokuşbaşı" and not g.is_neutralized() and not g.alerted and g.global_position.distance_to(pp) < 75.0:
			g.detect = 1.0
			g.alerted = true
			g.last_known = pp
			g.start_fight(main.player)

func _player_pos() -> Vector3:
	var p: Player = main.player
	return p.vehicle.global_position if p.vehicle != null else p.global_position

func process_district(delta: float) -> void :
	var pp: = _player_pos()
	var inside: bool = main.world.in_district(pp)
	var gate_open: bool = Game.flags.get("gate_open", false)

	if inside and not gate_open and not Game.flags.get("yokus_alarm", false) and not player_permitted():
		if absf(pp.x) < 9.0 and pp.z < 121.0:
			for g in gate_guards():
				if not g.is_neutralized():
					g.say("İzinsiz giriş! Çocuklar, dalın!", 2.5)
					raise_district_alarm("Kapıdan izinsiz girdin! Yokuşbaşı ayaklandı.")
					break
	if not inside and not _warned and pp.z > 103.0 and pp.z < 114.0:
		_warned = true
		main.hud.show_notify("Yokuşbaşı: Çakalların mahallesi. Kartın yoksa izinsiz girmek yasak — nöbetçiler alarm verir.")

	if Game.flags.get("yokus_alarm", false) and not gate_open:
		if inside:
			_alarm_out_t = 0.0
		else:
			_alarm_out_t += delta
			if _alarm_out_t > 40.0:
				Game.flags["yokus_alarm"] = false
				for g in members:
					if is_instance_valid(g) and g.zone == "Yokuşbaşı" and not g.is_neutralized():
						g.alerted = false
						g.detect = 0.0
						g._fight_target = null
						release_token(g)
						g.global_position = g.post + Vector3(0, 0.1, 0)
						g.set_state(NPC.S.AT_PLACE)
				main.hud.show_notify("Yokuşbaşı sakinleşti.")

	if not gate_open and int(Game.flags.get("m_stage", 0)) >= 12 and Game.zones.get("Yokuşbaşı", "") == "cakal":
		var guards: = gate_guards()
		var all_down: = true
		for g in guards:
			if not g.is_neutralized():
				all_down = false
		if all_down:
			open_gate()
	if _courier_respawn >= 0.0:
		_courier_respawn -= delta
		if _courier_respawn < 0.0 and int(Game.flags.get("m_stage", 0)) == 9 and not Game.has_item("gecis_karti"):
			spawn_courier()

func open_gate() -> void :
	Game.flags["gate_open"] = true
	main.world.set_gate_open(true)
	Sfx.play("crash", -4.0, 0.8)
	main.hud.show_notify("Kapı düştü! Bariyer kalktı — Yokuşbaşı'na dalın!")
	Game.flags["savas"] = true
	start_war("Yokuşbaşı")
	main.missions.refresh_hint()


func spawn_courier() -> GangMember:
	if courier != null and is_instance_valid(courier) and not courier.is_neutralized():
		return courier
	var start: = Vector3(70 + 5.5, 0, -30)
	var g: = spawn_member("Doğu Yakası", start, false, "")
	g.is_courier = true
	g.npc_name = "Ulak Tayfun"
	g.health = 70.0
	g.weapon = ""
	g.model.apply_outfit({"top": Color(0.95, 0.75, 0.05), "hair": "cap", "accent": Color(0.08, 0.08, 0.1)})
	g.set_state(NPC.S.ROUTINE)
	courier = g
	main.missions.refresh_hint()
	return g

func courier_escaped(g: GangMember) -> void :
	main.hud.show_notify("Ulak kapıdan içeri girdi, kartlar kaçtı! Yenisi birazdan yola çıkar.")
	members.erase(g)
	main.remove_npc(g)
	courier = null
	_courier_respawn = 25.0
	main.missions.refresh_hint()
