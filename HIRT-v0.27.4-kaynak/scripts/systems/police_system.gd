class_name PoliceSystem
extends Node



var main: Node
var cars: Array = []
var officers: Array = []
var incidents: Array = []
var suspicion: = 0.0
var last_seen: = Vector3.INF
var last_seen_t: = 0.0
var seen_now: = false
var suspect_outfit: = ""
var _not_seen_t: = 0.0
var _bust_t: = 0.0
var _check_t: = 0.0
var _arrest_flag: = 0.0
var last_vel: = Vector3.ZERO
var _brandish_t: = 0.0
var _brandish_warned: = false

var traffic_cops: Array = []
var _traffic_t: = 0.0


const LOOKS: = {
	"devriye": {"top": Color(0.55, 0.66, 0.82), "bottom": Color(0.08, 0.1, 0.2), "hair": "police_cap", "accent": Color(0.06, 0.09, 0.22), 
		"hair_col": Color(0.08, 0.06, 0.05), "build": 1.08, "style": "uniform", "shoes": "dress", "stubble": true}, 
	"sivil": {"top": Color(0.16, 0.11, 0.08), "bottom": Color(0.1, 0.12, 0.2), "hair": "short", "hair_col": Color(0.07, 0.05, 0.04), 
		"build": 1.05, "style": "coat", "shoes": "dress", "stubble": true, "beard": false}, 
	"cevik": {"top": Color(0.1, 0.13, 0.22), "bottom": Color(0.08, 0.09, 0.14), "hair": "helmet", "accent": Color(0.07, 0.08, 0.12), 
		"hair_col": Color(0.08, 0.06, 0.05), "build": 1.2, "style": "riot", "shoes": "dress", "shield": true}, 
	"trafik": {"top": Color(0.55, 0.66, 0.82), "bottom": Color(0.08, 0.1, 0.2), "hair": "police_cap", "accent": Color(0.92, 0.92, 0.94), 
		"hair_col": Color(0.08, 0.06, 0.05), "build": 1.0, "style": "uniform", "shoes": "dress", "vest": true}, 
}
const NAMES: = {"devriye": "Polis Memuru", "sivil": "Sivil Polis", "cevik": "Çevik Kuvvet", "trafik": "Trafik Polisi"}

const TRAFFIC_POSTS: = [[Vector3(-5.3, 0, -8.3), PI * 0.75], [Vector3(65.2, 0, 8.3), - PI * 0.25]]

func setup(m: Node) -> void :
	main = m
	var pc: Car = main.spawn_car(main.world.points["karakol"] + Vector3(-12, 0, 0), PI * 0.5, "police", Color(0.12, 0.2, 0.5), "Polis Aracı")
	_register_car(pc)

	for k in main.world.points.get("pd_parking", []):
		var dc: Car = main.spawn_car(k[0], k[1], "police", Color(0.12, 0.2, 0.5), "", k[2])
		dc.mode = Car.Mode.PARKED

func _register_car(c: Car) -> void :
	c.mode = Car.Mode.POLICE
	c.police_sys = self
	cars.append(c)






var _shield_t: = -1.0
var _shield: = false
var _shield_was: = false
func mission_shield() -> bool:
	var now: = float(Engine.get_physics_frames())
	if now == _shield_t:
		return _shield
	_shield_t = now
	_shield = _compute_shield()
	return _shield

func _compute_shield() -> bool:
	if main == null:
		return false
	if main.cutscene != null and main.cutscene.active:
		return true
	var t = main.territory
	if t == null:
		return false
	if t.war_zone != "":
		return true
	var pp: = _player_pos()
	if t.district_hostile() and Game.zones.get("Yokuşbaşı", "") == "cakal" and Game.zone_at(pp) == "Yokuşbaşı":
		return true
	for g in t.members:
		if is_instance_valid(g) and g.state in [NPC.S.FIGHT, NPC.S.ALERT] and not g.is_neutralized() and g.global_position.distance_to(pp) < 45.0:
			return true
	return false


func is_mission_event(e: Dictionary) -> bool:
	var v = e.get("victim")
	if v != null and is_instance_valid(v) and v is GangMember:
		return true
	return mission_shield()


func _stand_down() -> void :
	if Game.wanted > 0:
		Game.wanted = 0
		Game.wanted_changed.emit(0)
		main.hud.show_notify("Polis çete hesaplaşmasına karışmıyor. Aranman düştü.")
	last_seen = Vector3.INF
	_bust_t = 0.0
	for c in cars:
		if is_instance_valid(c):
			c.investigate_pos = Vector3.INF
	for o in officers:
		if is_instance_valid(o) and o.omode in [Officer.O.CHASE, Officer.O.ARREST]:
			o.omode = Officer.O.RETURN

func _player_pos() -> Vector3:
	var p: Player = main.player
	return p.vehicle.global_position if p.vehicle != null else p.global_position

func unit_sees_player(unit: Node3D, rng: float) -> bool:
	var pp: = _player_pos()
	if pp.x > 200.0:
		return false
	var from: = unit.global_position + Vector3(0, 1.4, 0)
	if from.distance_to(pp) > rng:
		return false
	return main.has_los(from, pp + Vector3(0, 1.0, 0))

func player_matches_suspect() -> bool:
	return suspect_outfit != "" and Game.outfit == suspect_outfit


func predicted_point() -> Vector3:
	if last_seen == Vector3.INF:
		return _player_pos()
	var t: = clampf(last_seen_t, 0.0, 4.0)
	return last_seen + (last_vel * t).limit_length(18.0)

func on_unit_spotted(_unit: Node3D) -> void :
	seen_now = true
	var p: Player = main.player
	last_vel = (p.vehicle.forward() * p.vehicle.speed) if p.vehicle != null else Vector3(p.velocity.x, 0, p.velocity.z)
	last_seen = _player_pos()
	last_seen_t = 0.0



func _check_brandish() -> void :
	var p: Player = main.player
	var licensed: bool = bool(Game.flags.get("ruhsat", false)) and Game.equipped in ["tabanca", "altipatlar"]   # v0.26: silah taşıma ruhsatı
	if licensed or Game.wanted > 0 or not Game.is_gun(Game.equipped) or p.vehicle != null or p.global_position.x > 200.0 or mission_shield():
		_brandish_t = maxf(0.0, _brandish_t - 0.3)
		if _brandish_t <= 0.0:
			_brandish_warned = false
		return
	var gun: bool = Game.is_gun(Game.equipped)
	var rng: = 32.0 if gun else 16.0
	var seer: Node3D = null
	for u in officers + cars:
		if is_instance_valid(u) and unit_sees_player(u, rng):
			seer = u
			break
	if seer == null:
		_brandish_t = maxf(0.0, _brandish_t - 0.3)
		return
	_brandish_t += 0.3
	if not _brandish_warned:
		_brandish_warned = true
		if seer is Officer:
			seer.say("Sen! Elindekini indir!" if not gun else "SİLAH! Silahını bırak!", 2.5)
		main.hud.show_notify("Polis elindeki silahı gördü! İndir (1) yoksa aranırsın.")
	if _brandish_t > 3.0:
		_brandish_t = 0.0
		Game.add_wanted(1, "Polisin önünde silahla dolaştın!")
		last_seen = _player_pos()
		last_seen_t = 0.0

func _max_open_sev() -> float:
	var m: = 0.0
	for i in incidents:
		if i["day"] >= Game.day - 1:
			m = maxf(m, i["sev"])
	return m


func check_direct_witness(e: Dictionary) -> void :
	var pos: Vector3 = e["pos"]
	for u in cars + officers:
		if is_instance_valid(u) and u.global_position.distance_to(pos) < 32.0 and main.has_los(u.global_position + Vector3(0, 1.4, 0), pos + Vector3(0, 1.0, 0)):
			report_incident(e, true, u)
			return


func report_incident(e: Dictionary, direct: bool, _reporter: Node) -> void :
	if e.get("actor") != main.player:
		return
	if is_mission_event(e):
		return
	var sev: float = e["sev"]
	var inc: = {"pos": e["pos"], "sev": sev, "type": e["type"], "outfit": e.get("outfit", Game.outfit), 
		"day": Game.day, "time": Game.day_time, "investigated": false, "direct": direct}
	incidents.append(inc)
	if incidents.size() > 20:
		incidents.pop_front()
	suspect_outfit = inc["outfit"]
	var masked: bool = bool(Game.OUTFITS.get(str(inc["outfit"]), {}).get("maske", false))
	if direct:
		# v0.27.9: hırsız maskesiyle yüzün tanınmaz — şüphe yarı, en fazla 1 yıldız
		suspicion = minf(100.0, suspicion + sev * (4.0 if masked else 8.0))
		Game.add_wanted(1 if masked else (2 if sev >= 4.0 else 1), "Polis olayı gördü: " + WorldEvents.CRIME_NAMES.get(e["type"], e["type"]))
		last_seen = _player_pos()
		last_seen_t = 0.0
		return

	suspicion = minf(100.0, suspicion + sev * 5.0)
	if sev >= 4.0:
		main.hud.show_notify("Biri polise ihbarda bulundu: " + WorldEvents.CRIME_NAMES.get(e["type"], e["type"]))
		Game.add_wanted(maxi(0, 1 - Game.wanted), "Cinayet ihbarı! Tanıklar seni tarif etti.")
		_dispatch(inc)
		return
	if sev >= 2.5:
		_dispatch(inc)

func _dispatch(inc: Dictionary, force_new: bool = false) -> void :
	var best: Car = null
	var bd: = INF
	for c in ([] if force_new else cars):
		if is_instance_valid(c) and c.investigate_pos == Vector3.INF:
			var d: float = c.global_position.distance_to(inc["pos"])
			if d < bd:
				bd = d
				best = c
	if best == null:
		best = _spawn_police(Color(0.12, 0.2, 0.5), "Polis Aracı")
		_register_car(best)
	best.investigate_pos = inc["pos"]
	inc["investigated"] = true


func car_arrived(c: Car) -> void :
	var pos: Vector3 = c.investigate_pos
	c.investigate_pos = Vector3.INF
	c.parked_until = 30.0
	_deploy_officer(c, pos, 25.0)

func max_officers() -> int:
	return 4 + maxi(0, Game.wanted - 3)


static func unit_kind_for(c: Node) -> String:
	if c is Car:
		match c.model_id:
			"sivil_polis": return "sivil"
			"zirhli": return "cevik"
	return "devriye"

func make_officer(kind: String) -> Officer:
	var o: = Officer.new()
	o.kind = kind
	o.npc_id = "polis_%d" % randi()
	o.npc_name = NAMES.get(kind, "Polis Memuru")
	o.police_sys = self
	var look: Dictionary = LOOKS.get(kind, LOOKS["devriye"]).duplicate()
	look["skin"] = People.SKINS[randi() % People.SKINS.size()]
	o.setup_identity({"role": "polis", "group": "polis"}, look)
	o.player = main.player
	o.main = main
	return o

func _deploy_officer(c: Car, search_at: Vector3, dur: float) -> Officer:
	if officers.size() >= max_officers():
		return null
	var o: = make_officer(unit_kind_for(c))
	o.car = c
	main.add_child(o)
	o.global_position = c.global_position - c.global_transform.basis.x * 2.0 + Vector3(0, 0.2, 0)
	o.begin_search(search_at, dur)
	officers.append(o)
	main.npcs.append(o)
	return o

func officer_gone(o: Officer) -> void :
	officers.erase(o)
	traffic_cops.erase(o)
	main.npcs.erase(o)



func _process_traffic(delta: float) -> void :
	_traffic_t -= delta
	if _traffic_t > 0.0:
		return
	_traffic_t = 3.0
	traffic_cops = traffic_cops.filter( func(o): return is_instance_valid(o) and o.is_alive())
	var duty: = Game.day_time >= 8.0 and Game.day_time < 20.0
	if not duty:
		for o in traffic_cops.duplicate():
			if o.omode == Officer.O.TRAFFIC and ( not o.visible_on_screen or o.global_position.distance_to(main.player.global_position) > 40.0):
				o.queue_free_safe()
		return
	for post in TRAFFIC_POSTS:
		var taken: = false
		for o in traffic_cops:
			if o.post == post[0]:
				taken = true
		if taken or main.player.global_position.distance_to(post[0]) < 25.0:
			continue
		var o: = make_officer("trafik")
		o.post = post[0]
		o.post_yaw = post[1]
		main.add_child(o)
		o.global_position = post[0] + Vector3(0, 0.1, 0)
		o.omode = Officer.O.TRAFFIC
		o.model.rotation.y = post[1]
		traffic_cops.append(o)
		main.npcs.append(o)

func on_officer_assaulted(o: Officer) -> void :
	Game.add_wanted(3, "Polise saldırdın!")
	report_incident({"type": "polis_saldiri", "actor": main.player, "pos": o.global_position, "sev": 3.0, "outfit": Game.outfit}, true, o)

## v0.74.0: polis aracı boş bir şeritte, oyuncuya doğru bakarak ve görüş dışında doğar
## (eskiden aynı kavşak noktasına yaw=0 ile doğup üst üste biniyorlardı)
func _spawn_police(col: Color, nm: String, model: String = "") -> Car:
	var pp: = _player_pos()
	var xf: Array = main.free_road_spot(pp, 50.0, 120.0, pp, true)
	if xf.is_empty():
		xf = main.free_road_spot(pp, 40.0, 160.0, pp, false)
	var c: Car
	if xf.is_empty():
		c = main.spawn_car(_spawn_point(), 0.0, "police", col, nm, model)
	else:
		c = main.spawn_car(xf[0], float(xf[1]), "police", col, nm, model)
	c.reset_physics_interpolation()
	return c

func _spawn_point() -> Vector3:
	var best: = Vector3(87, 0.3, 4)
	var pp: = _player_pos()
	var g: AStar3D = main.world.graph
	var cands: Array = []
	for i in g.get_point_count():
		var p: = g.get_point_position(i)
		var d: = p.distance_to(pp)
		if d > 45.0 and d < 120.0:
			cands.append(p)
	if not cands.is_empty():
		best = cands.pick_random() + Vector3(0, 0.3, 0)
	return best



func car_target(c: Car) -> Vector3:
	if last_seen == Vector3.INF:
		return c.global_position
	if c.sees_player:
		var p: Player = main.player
		var pp: = _player_pos()
		# v0.74.0: hız fizik hızından değil sürüş yönünden — çarpışma anındaki ani velocity sıçraması hedefi
		# şehrin öbür ucuna atıyordu; tahmin mesafesi de sınırlı ve yakındayken küçülür
		var vel: Vector3 = (p.vehicle.forward() * float(p.vehicle.speed)) if p.vehicle != null else Vector3(p.velocity.x, 0, p.velocity.z)
		var dist: = c.global_position.distance_to(pp)
		if p.vehicle != null and cars.find(c) == 1 and vel.length() > 6.0 and dist > 25.0:
			return _intersection_ahead(pp, vel)
		var lead: = clampf(dist / 25.0, 0.25, 1.0)
		return pp + (vel * 0.9 * lead).limit_length(14.0)
	return last_seen

func _intersection_ahead(pp: Vector3, vel: Vector3) -> Vector3:
	var g: AStar3D = main.world.graph
	var dir: = vel.normalized()
	var best: = pp + dir * 30.0
	var bs: = - INF
	for i in g.get_point_count():
		var p: = g.get_point_position(i)
		var to: = p - pp
		var d: = to.length()
		if d < 18.0 or d > 75.0:
			continue
		var score: = to.normalized().dot(dir) * 2.0 - d / 75.0
		if score > bs:
			bs = score
			best = p
	return best


func process_police(delta: float) -> void :
	_arrest_flag = maxf(0.0, _arrest_flag - delta)

	suspicion = maxf(0.0, suspicion - delta * 24.0 / Settings.day_length_sec() * 25.0)
	cars = cars.filter( func(c): return is_instance_valid(c))
	officers = officers.filter( func(o): return is_instance_valid(o) and o.is_alive())
	_process_barricades(delta)
	_process_traffic(delta)
	_check_t -= delta
	if _check_t <= 0.0:
		_check_t = 0.3
		seen_now = false
		for c in cars:
			c.sees_player = unit_sees_player(c, 45.0 if Game.wanted > 0 else 30.0)
			if c.sees_player:
				on_unit_spotted(c)
		for o in officers:
			if unit_sees_player(o, 30.0):
				on_unit_spotted(o)
		_check_brandish()
	last_seen_t += delta
	var sh: = mission_shield()
	if sh and ( not _shield_was or Game.wanted > 0):
		_stand_down()
	_shield_was = sh
	if Game.wanted == 0:
		_bust_t = 0.0
		_trim_cars()
		return

	var want: = mini(1 + Game.wanted, 5)
	var has_sivil: = false
	var has_riot: = false
	for c0 in cars:
		if c0.model_id == "sivil_polis":
			has_sivil = true
		elif c0.model_id == "zirhli":
			has_riot = true
	if Game.wanted >= 2 and not has_sivil:
		_register_car(_spawn_police(Color(0.06, 0.06, 0.07), "Sivil Ekip", "sivil_polis"))
		main.hud.show_notify("Sivil ekipler de peşinde! İşaretsiz araçlara dikkat.")
	if Game.wanted >= 4 and not has_riot:
		_register_car(_spawn_police(Color(0.1, 0.15, 0.35), "Çevik Kuvvet", "zirhli"))
		main.hud.show_notify("Çevik kuvvet sahada! Kalkanlı ekipler geliyor.")
	while cars.size() < want:
		var c: Car = _spawn_police(Color(0.12, 0.2, 0.5), "Polis Aracı")
		_register_car(c)

	var p: Player = main.player
	if p.vehicle == null:
		for c in cars:
			if c.sees_player and c.global_position.distance_to(p.global_position) < 20.0 and officers.size() < mini(1 + Game.wanted, max_officers() - 1) and c.parked_until <= 0.0:
				c.parked_until = 20.0
				var o: = _deploy_officer(c, p.global_position, 20.0)
				if o:
					o.omode = Officer.O.CHASE
					o.say(DialogueDB.line("polis_dur", o) if o.kind != "cevik" else ["Kalkanlar önde! İlerle!", "Dağılın! Yere yat!", "Çember daralt!"].pick_random(), 2.0)

					if o.kind == "cevik":
						var o2: = _deploy_officer(c, p.global_position, 20.0)
						if o2:
							o2.omode = Officer.O.CHASE
							o2.global_position += c.global_transform.basis.z * 1.5

	if seen_now:
		_not_seen_t = 0.0
	else:
		_not_seen_t += delta
		var need: = 9.0 + 4.0 * Game.wanted
		if main.in_safe_zone():
			need = 4.0
		if RoomComputer.vpn_on():
			need *= 0.7
		if _not_seen_t > need:
			_not_seen_t = 0.0
			Game.add_wanted(-1)
			main.hud.show_notify("Polis izini kaybediyor..." if Game.wanted > 0 else "Polis aramayı bıraktı.")

	var close: = false
	for c in cars:
		if c.sees_player and c.global_position.distance_to(_player_pos()) < (7.5 if p.vehicle != null else 4.8):
			close = true
	var slow: = p.vehicle == null or absf(p.vehicle.speed) < 2.0
	if close and slow and seen_now:
		_bust_t += delta
		arrest_progress(null, _bust_t / 2.0)
		if _bust_t > 2.0:
			arrest_player(null)
	else:
		_bust_t = maxf(0.0, _bust_t - delta * 0.5)


var barricades: Array = []
var _barricade_cd: = 0.0


func _process_barricades(delta: float) -> void :
	for b in barricades.duplicate():
		b[1] -= delta
		if b[1] <= 0.0 or not is_instance_valid(b[0]):
			barricades.erase(b)
			if is_instance_valid(b[0]):
				cars.erase(b[0])
				main.remove_car(b[0])
	_barricade_cd -= delta
	if Game.wanted < 3 or _barricade_cd > 0.0 or barricades.size() >= 2:
		return
	var p: Player = main.player
	var vel: Vector3 = p.vehicle.velocity if p.vehicle != null else p.velocity
	if vel.length() < 3.0:
		return
	_barricade_cd = 40.0
	var at: = _intersection_ahead(_player_pos(), vel)
	if at.distance_to(_player_pos()) < 25.0 or main.player.global_position.x > 200.0:
		return
	# v0.74.0: barikat noktasında başka araç varsa (trafik/park) barikatı kurma — üst üste doğmasın
	for oc in Car.all_cars:
		if is_instance_valid(oc) and (oc as Node3D).global_position.distance_to(at) < 8.0:
			_barricade_cd = 8.0
			return
	var dir: = vel.normalized()
	var yaw: = atan2(dir.x, dir.z) + PI * 0.5
	var side: = Vector3(dir.z, 0, - dir.x)
	for k in [-1.0, 1.0]:
		var c: Car = main.spawn_car(at + side * 2.4 * k + Vector3(0, 0.3, 0), yaw, "police", Color(0.12, 0.2, 0.5), "Barikat")
		c.mode = Car.Mode.POLICE
		c.police_sys = self
		c.parked_until = 45.0
		barricades.append([c, 45.0])
	main.hud.show_notify("Polis ileride yolu kesti!")

func is_barricade(c: Node) -> bool:
	for b in barricades:
		if b[0] == c:
			return true
	return false

func _trim_cars() -> void :
	if cars.size() <= 1:
		return
	for c in cars.duplicate():
		if cars.size() <= 1:
			break
		if c.investigate_pos == Vector3.INF and c.global_position.distance_to(_player_pos()) > 60.0:
			cars.erase(c)
			main.remove_car(c)

func arrest_progress(_o: Node, f: float) -> void :
	if Game.wanted <= 0 or (main.station != null and main.station.locked):
		return
	_arrest_flag = 0.3
	main.hud.set_prompt("Polis seni yakalamak üzere! Kaç!  %d%%" % int(clampf(f, 0.0, 1.0) * 100.0))

func clear_arrest_state() -> void :
	_arrest_flag = 0.0
	_bust_t = 0.0
	_not_seen_t = 0.0
	_brandish_t = 0.0
	_brandish_warned = false
	seen_now = false
	last_seen = Vector3.INF
	last_vel = Vector3.ZERO
	main.hud.set_prompt("")

func is_arresting() -> bool:
	return Game.wanted > 0 and _arrest_flag > 0.0



func arrest_player(_o: Node, surrender: bool = false) -> void :
	if Game.has_meta("trailer_god"):
		return
	_bust_t = 0.0
	var sev: = maxf(_max_open_sev(), float(Game.wanted))
	var k: = 0.5 if surrender else 1.0
	# v0.28.1: vekâlet verilmiş avukat bir gözaltında ceza ve süreyi %40 düşürür
	if Game.flags.get("avukat", false):
		k *= 0.6
		Game.flags["avukat"] = false
		main.hud.show_notify("Avukat Seda Kaya karakola geldi: ceza ve gözaltı süresi kısaldı.")
	var fine: = mini(Game.money, int((50.0 + 100.0 * sev + Game.money * 0.1) * k))
	var hours: = (2.0 + 2.0 * sev) * k
	var lost: = ""
	var p: Player = main.player
	if p.vehicle != null:
		var car: Car = p.vehicle
		main.exit_vehicle_forced()
		if car.kind in ["stolen", "mission"]:
			lost = " Çaldığın araca el konuldu."
			main.remove_car(car)

	if not surrender and Game.equipped in ["bicak", "sopa"]:
		var w: = Game.equipped
		Game.remove_item(w)
		var em: Array = Game.flags.get("emanet", [])
		em.append(w)
		Game.flags["emanet"] = em
		lost += " %s emanete alındı." % Game.ITEMS[w]["ad"]
	main.missions.on_busted()
	if main.side:
		main.side.cancel()
	Game.set_wanted(0)
	clear_arrest_state()
	Game.equipped = ""
	main.player.model.set_weapon("")
	Game.money -= fine
	Game.log_money( - fine, "Ceza")
	Game.money_changed.emit(Game.money)
	Game.change_rep( - int((3 + sev * 2) * k), int(sev))
	Game.day_time = fmod(Game.day_time + hours, 24.0)
	Game.flags["last_arrest_day"] = Game.day
	Game.flags["arrests"] = int(Game.flags.get("arrests", 0)) + 1
	incidents.clear()
	suspicion = 25.0 if not surrender else 10.0
	suspect_outfit = ""
	last_seen = Vector3.INF
	for o in officers.duplicate():
		o.queue_free_safe()
	for c in cars:
		c.global_position = main.world.points["karakol"] + Vector3(randf_range(-15, 0), 0, 0)
		c.rotation.y = PI * 0.5
		c.speed = 0.0
		c.investigate_pos = Vector3.INF
	Game.health = maxf(Game.health, 60.0)
	var text: = ("Kendin teslim oldun. " if surrender else "Kelepçelendin. ") + "Emniyette %d saat ifade verdin, %d ₺ ceza ödedin.%s Mahalle bu olayı konuşuyor." % [int(round(hours)), fine, lost]
	if main.station:
		main.station.lock_in_cell(text)
	else:
		main.player.teleport(main.world.points["home_spawn"], 0.0)
		main.cam.snap_behind(0.0)
		main.hud.show_dialog("Gözaltı", text, [])

func to_dict() -> Dictionary:
	return {"suspicion": suspicion, "suspect_outfit": suspect_outfit, 
		"incidents": incidents.map( func(i): return {"sev": i["sev"], "type": i["type"], "day": i["day"], "outfit": i["outfit"], "pos": [i["pos"].x, i["pos"].z]})}

func from_dict(d: Dictionary) -> void :
	suspicion = float(d.get("suspicion", 0.0))
	suspect_outfit = str(d.get("suspect_outfit", ""))
	incidents.clear()
	for i in d.get("incidents", []):
		incidents.append({"sev": float(i["sev"]), "type": i["type"], "day": int(i["day"]), "outfit": i["outfit"], 
			"pos": Vector3(i["pos"][0], 0, i["pos"][1]), "investigated": true, "direct": false, "time": 0.0})
