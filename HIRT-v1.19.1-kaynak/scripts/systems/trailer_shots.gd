class_name TrailerShots
extends RefCounted






static func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)

static func yaw_to(a: Vector3, b: Vector3) -> float:
	return atan2(b.x - a.x, b.z - a.z)

static func look_of(d, id: String) -> Dictionary:
	var n: NPC = d.main.npc_by_id(id)
	if n != null and n.model != null:
		return (n.model.look as Dictionary).duplicate(true)
	return {}

static func list() -> Array:
	return [

		{"id": "01_kus_bakisi", "dur": 5.0, "hour": 7.4, "setup": TrailerShots.s_atmos, "handheld": 0.0, 
			"cam": [[0.0, V(-98, 36, 52), V(-31, 0, 8), 50.0], [1.0, V(-56, 17, 30), V(-32, 2, 8), 48.0]]}, 
		{"id": "02_cay_ocagi", "dur": 3.6, "hour": 8.3, "setup": TrailerShots.s_cay, 
			"cam": [[0.0, V(-24.2, 1.5, 11.0), V(-33, 1.15, 19.0), 52.0], [1.0, V(-26.6, 1.38, 12.3), V(-33.5, 1.2, 19.5), 46.0]]}, 
		{"id": "03_minare", "dur": 3.4, "hour": 17.6, "setup": TrailerShots.s_atmos, 
			"cam": [[0.0, V(21, 3.0, -97), V(43, 19, -118), 50.0], [1.0, V(23, 2.6, -99), V(36, 4.5, -122), 50.0]]}, 

		{"id": "04_hirt_yuruyus", "clear": [V(-50, 0, 6), 22.0], "clear_npc": true, "dur": 4.8, "hour": 17.9, "setup": TrailerShots.s_walk, "update": TrailerShots.u_walk, "handheld": 0.015, 

			"cam": [[0.0, V(-1.1, 0.8, 3.8), V(0.0, 1.35, 0.0), 42.0], [1.0, V(0.8, 0.66, 3.0), V(0.0, 1.62, 0.0), 39.0]]}, 
		{"id": "05_necmi", "dur": 4.2, "hour": 17.85, "exposure": 1.15, "setup": TrailerShots.s_necmi, 
			"cam": [[0.0, V(-27.5, 0.55, 2.8), V(-22, 1.55, 6.6), 40.0], [1.0, V(-25.2, 0.7, 4.2), V(-22, 1.65, 6.6), 30.0]]}, 

		{"id": "06_dovus", "clear": [V(-12, 0, 3), 20.0], "dur": 7.0, "hour": 17.95, "exposure": 1.3, "setup": TrailerShots.s_fight, "update": TrailerShots.u_fight, 
			"slow": [3.1, 4.3, 0.3], "shake": 0.01, "follow_yaw": false, 

			"cam": [[0.0, V(3.6, 1.05, -1.2), V(0, 1.15, 1.1), 48.0], [0.5, V(3.1, 0.85, -0.7), V(0, 1.2, 1.2), 42.0], [1.0, V(-3.4, 1.55, -2.8), V(0, 1.1, 1.0), 46.0]]}, 
		{"id": "07_silah", "clear": [V(-12, 0, -3), 22.0], "dur": 4.2, "hour": 18.05, "exposure": 1.3, "setup": TrailerShots.s_guns, "update": TrailerShots.u_guns, "shake": 0.015, 

			"cam": [[0.0, V(-9.2, 1.2, -6.9), V(-4.4, 1.4, -4.4), 38.0], [1.0, V(-8.6, 1.05, -7.6), V(-4.4, 1.4, -4.5), 33.0]]}, 

		{"id": "08_kovalamaca", "clear": [V(-30, 0, 0), 130.0], "dur": 5.4, "hour": 20.3, "setup": TrailerShots.s_chase, "update": TrailerShots.u_chase, "ease": false, "handheld": 0.03, 


			"cam": [[0.0, V(-3.0, 1.0, -8.0), V(0, 0.9, 5.0), 48.0], [0.5, V(-3.3, 1.25, -3.8), V(0, 0.95, 3.0), 50.0], [1.0, V(-2.05, 1.2, -0.5), V(-0.3, 1.0, 0.25), 52.0]]}, 
		{"id": "09_kovalamaca_on", "clear": [V(50, 0, 0), 60.0], "dur": 3.4, "hour": 20.3, "setup": TrailerShots.s_chase2, "update": TrailerShots.u_chase2, "handheld": 0.04, 
			"cam": [[0.0, V(48, 0.45, 1.8), V(20, 0.9, -3), 50.0], [1.0, V(48, 0.45, 1.8), V(78, 0.8, -3), 46.0]]}, 

		{"id": "10_agir_yumruk", "clear": [V(-12, 0, 2), 15.0], "dur": 2.6, "hour": 21.0, "setup": TrailerShots.s_haymaker, "update": TrailerShots.u_haymaker, 
			"slow": [0.9, 2.0, 0.25], "shake": 0.0, 
			"follow_yaw": false, 

			"cam": [[0.0, V(2.4, 1.0, -0.7), V(0, 1.25, -0.6), 40.0], [1.0, V(2.0, 0.85, -1.3), V(0, 1.25, -0.6), 34.0]]}, 
		{"id": "11_drift", "dur": 2.4, "hour": 17.7, "exposure": 1.05, "setup": TrailerShots.s_drift, "update": TrailerShots.u_drift, "handheld": 0.035, 

			"cam": [[0.0, V(306.0, 0.75, -11.0), V(0, 0.5, 0), 34.0], [1.0, V(304.6, 0.6, -11.6), V(0, 0.5, 0), 44.0]]}, 
		{"id": "12_ekip", "clear": [V(-10, 0, 7), 16.0], "clear_npc": true, "dur": 3.0, "hour": 21.6, "setup": TrailerShots.s_crew, "update": TrailerShots.u_crew, 

			"cam": [[0.0, V(-6.2, 0.6, 6.4), V(-13.5, 1.55, 8.0), 40.0], [1.0, V(-5.2, 0.55, 6.5), V(-10.5, 1.6, 8.0), 34.0]]}, 

		{"id": "13_final", "clear": [V(-33, 0, 8), 16.0], "clear_npc": true, "dur": 4.0, "hour": 21.4, "exposure": 1.1, "setup": TrailerShots.s_final, 

			"cam": [[0.0, V(-31.2, 0.75, 2.6), V(-33, 2.1, 8.4), 50.0], [1.0, V(-32.5, 0.95, 5.9), V(-33, 1.75, 8.4), 32.0]]}, 


		{"id": "14_sahilkent_hava", "dur": 6.0, "hour": 16.6, "setup": TrailerShots.s_atmos, 
			"cam": [[0.0, V(610, 58, -440), V(820, 0, -200), 48.0], [1.0, V(690, 30, -375), V(845, 2, -160), 44.0]]}, 

		{"id": "15_fener_gecis", "clear": [V(180, 0, -212), 40.0], "dur": 5.0, "hour": 17.65, "setup": TrailerShots.s_fener, "update": TrailerShots.u_fener, 
			"cam": [[0.0, V(176.0, 1.1, -229.0), V(178.0, 2.4, -204.0), 46.0], [1.0, V(175.0, 2.6, -232.0), V(178.5, 4.5, -211.5), 52.0]]}, 

		{"id": "16_sahil_yolu", "clear": [V(270, 0, -232), 90.0], "dur": 5.0, "hour": 16.8, "setup": TrailerShots.s_sahil, "update": TrailerShots.u_sahil, "ease": false, "handheld": 0.01, 
			"cam": [[0.0, V(9.0, 1.9, 3.0), V(0.0, 0.8, -0.8), 44.0], [1.0, V(8.4, 3.4, -3.2), V(0.0, 0.7, 0.4), 42.0]]}, 

		{"id": "17_sk_kapi", "dur": 4.5, "hour": 19.15, "setup": TrailerShots.s_atmos, 
			"cam": [[0.0, V(512, 1.6, -237.5), V(564, 7, -232), 42.0], [1.0, V(522, 2.4, -238.5), V(564, 8, -232), 36.0]]}, 

		{"id": "18_iskele", "dur": 5.0, "hour": 17.0, "setup": TrailerShots.s_iskele, 
			"cam": [[0.0, V(397.7, 1.6, -287.3), V(397.0, 1.5, -296.0), 38.0], [1.0, V(398.4, 2.6, -282.5), V(397.0, 1.1, -300.0), 44.0]]}, 

		{"id": "19_sanayi_gece", "clear": [V(-30, 0, 27.6), 22.0], "clear_npc": true, "dur": 4.0, "hour": 21.5, "exposure": 1.2, "setup": TrailerShots.s_sanayi, "update": TrailerShots.u_sanayi, 
			"cam": [[0.0, V(-24.0, 0.55, 26.4), V(-33.0, 1.55, 27.8), 40.0], [1.0, V(-23.0, 0.5, 26.6), V(-29.0, 1.6, 27.8), 34.0]]}, 

		{"id": "20_gece_sehir", "dur": 6.0, "hour": 22.0, "exposure": 1.45, "setup": TrailerShots.s_atmos, 
			"cam": [[0.0, V(-150, 55, 150), V(-40, 0, 10), 38.0], [1.0, V(-120, 52, 165), V(10, 0, -10), 36.0]]}, 

		{"id": "22_islik", "clear": [V(-11.4, 0, 8), 20.0], "clear_npc": true, "dur": 5.0, "hour": 16.4, "exposure": 1.0, "setup": TrailerShots.s_islik, "update": TrailerShots.u_islik, "handheld": 0.012, "follow_yaw": false, 
			"cam": [[0.0, V(-12.2, 1.75, 1.6), V(-11.4, 1.15, 8.0), 58.0], [1.0, V(-11.9, 1.5, 3.4), V(-11.4, 1.2, 8.0), 48.0]]}, 

		{"id": "23_lunapark", "dur": 6.0, "hour": 16.6, "exposure": 1.05, "handheld": 0.004, "follow_yaw": false, 
			"cam": [[0.0, V(890.0, 2.2, -332.0), V(890.0, 4.0, -380.0), 55.0], [1.0, V(890.0, 22.0, -350.0), V(890.0, 2.0, -420.0), 58.0]]}, 

		{"id": "24_cami", "dur": 5.5, "hour": 12.9, "exposure": 1.0, "handheld": 0.004, "follow_yaw": false, "setup": TrailerShots.s_cami, 
			"cam": [[0.0, V(0, 2, 0), V(0, 1, 0), 50.0], [1.0, V(0, 2, 0), V(0, 1, 0), 50.0]]}, 

		{"id": "21_yakin_plan", "clear": [V(-40, 0, 8), 10.0], "clear_npc": true, "dur": 4.0, "hour": 17.8, "exposure": 1.1, "setup": TrailerShots.s_yakin, 
			"cam": [[0.0, V(-41.2, 1.62, 9.9), V(-40.0, 1.6, 8.0), 20.0], [1.0, V(-38.7, 1.58, 9.8), V(-40.0, 1.62, 8.0), 17.0]]}, 
	]


static func s_atmos(d) -> void :
	d.hide_player()

static func s_cay(d) -> void :
	d.hide_player()
	var c: NPC = d.main.npc_by_id("cemil")
	if c != null:
		d.freeze(c)
		d.place(c, V(-31.0, 0, 21.7), yaw_to(V(-31.0, 0, 21.7), V(-26, 0, 12)))

	var guests: = [[V(-30.65, 0, 13.6), - PI * 0.5, Color(0.32, 0.27, 0.22)], [V(-32.15, 0, 13.6), PI * 0.5, Color(0.2, 0.24, 0.3)], 
		[V(-35.85, 0, 17.6), - PI * 0.5, Color(0.45, 0.42, 0.38)], [V(-28.6, 0, 12.85), 0.0, Color(0.15, 0.15, 0.17)]]
	for g in guests:
		var m: HumanModel = d.actor({"top": g[2]}, g[0], g[1])
		m.set_pose("sit")

static func s_walk(d) -> void :
	d.hide_player()
	var hl: Dictionary = d.main.player.model.look.duplicate(true)
	var h: HumanModel = d.actor(hl, V(-58, 0, 8.0), PI * 0.5)
	var c: HumanModel = d.actor(look_of(d, "cemil"), V(-59.6, 0, 7.1), PI * 0.5)
	var n: HumanModel = d.actor(look_of(d, "necati"), V(-60.0, 0, 8.9), PI * 0.5)
	d.set_meta("walkers", [[h, -58.0, 8.0], [c, -59.6, 7.1], [n, -60.0, 8.9]])
	d.cur["follow_node"] = h

static func u_walk(d, t: float) -> void :
	for w in d.get_meta("walkers", []):
		var m: HumanModel = w[0]
		var x: float = float(w[1]) + 1.45 * t
		m.global_position = V(x, d.ground(V(x, 0, w[2])), w[2])
		m.rotation.y = PI * 0.5
		d.walk[m] = 1.45

static func s_necmi(d) -> void :
	d.hide_player()
	var car: Car = d.car(V(-20.5, 0, 4.3), - PI * 0.5, "civil", Color(0.05, 0.05, 0.06), "bavyera")
	car.mode = Car.Mode.PARKED
	var b: GangMember = d.main.territory.spawn_boss()
	if b != null:
		d.freeze(b)
		d.place(b, V(-22, 0, 6.6), yaw_to(V(-22, 0, 6.6), V(-27, 0, 2.8)))
		b.model.set_weapon("")
	for k in 2:
		var g: GangMember = d.main.territory.spawn_member("Yokuşbaşı", V(-23.6 + k * 3.2, 0, 7.2), false, "tabanca")
		d.spawned.append(g)
		d.freeze(g)
		d.place(g, V(-23.8 + k * 3.6, 0, 7.4), yaw_to(V(-23.8 + k * 3.6, 0, 7.4), V(-27, 0, 2.8)))

static func s_fight(d) -> void :
	var p: Player = d.main.player
	p.visible = true
	p.frozen = false
	p.global_position = V(-12, d.ground(V(-12, 0, 2.5)) + 0.05, 2.5)
	d.cur["follow_node"] = p
	p.velocity = Vector3.ZERO
	p.model.rotation.y = 0.0
	Game.equipped = ""
	p.model.set_weapon("")
	var foes: Array = []
	for off in [V(0, 0, 1.7), V(1.9, 0, 2.6), V(-2.0, 0, 2.9)]:
		var g: GangMember = d.main.territory.spawn_member("Yokuşbaşı", V(-12, 0, 2.5) + off, true, "")
		d.spawned.append(g)
		foes.append(g)
	d.set_meta("foes", foes)
	d.set_meta("seq_i", 0)
	d.set_meta("seq_t", 0.35)

static func _nearest_foe(d) -> Node3D:
	var p: Player = d.main.player
	var best: Node3D = null
	var bd: = 1000000000.0
	for g in d.get_meta("foes", []):
		if is_instance_valid(g) and g.state != NPC.S.DOWN:
			var dd: float = (g as Node3D).global_position.distance_to(p.global_position)
			if dd < bd:
				bd = dd
				best = g
	return best

static func u_fight(d, t: float) -> void :
	var p: Player = d.main.player
	Game.health = 100.0
	Game.stamina = 100.0
	var f: Node3D = _nearest_foe(d)
	if f != null:
		var to: = f.global_position - p.global_position
		to.y = 0.0
		p.model.rotation.y = atan2(to.x, to.z)
		if to.length() > 1.25:
			p.global_position += to.normalized() * minf(to.length() - 1.2, 0.06)
	var seq: = ["L", "L", "HK", "UC", "H", "L", "HK", "K", "L", "UC", "H"]
	var nt: float = d.get_meta("seq_t")
	if d.gt >= nt:
		var i: int = d.get_meta("seq_i")
		p.melee._request(seq[i % seq.size()])
		d.set_meta("seq_i", i + 1)
		d.set_meta("seq_t", nt + (0.62 if seq[i % seq.size()] in ["H", "UC"] else 0.42))
		if seq[i % seq.size()] in ["H", "UC"]:
			d.kick(0.05)

static func s_guns(d) -> void :
	d.hide_player()
	var car: Car = d.car(V(-4.6, 0, -1.4), PI * 0.5, "civil", Color(0.55, 0.05, 0.05), "anka")
	car.mode = Car.Mode.PARKED
	var c: HumanModel = d.actor(look_of(d, "cemil"), V(-5.2, 0, -4.4), - PI * 0.5)
	var n: HumanModel = d.actor(look_of(d, "necati"), V(-3.6, 0, -4.6), - PI * 0.5)
	for m in [c, n]:
		m.set_weapon("tabanca")
		m.set_pose("aim")
	var foes: Array = []
	for k in 3:
		var g: HumanModel = d.actor({"top": Color(0.15, 0.15, 0.16)}, V(-24 - k * 2.2, 0, -2.0 + k * 1.8), PI * 0.5)
		g.set_weapon("tabanca")
		g.set_pose("aim")
		foes.append(g)
	d.set_meta("gun_us", [c, n])
	d.set_meta("gun_them", foes)
	d.set_meta("gun_t", 0.2)

static func u_guns(d, t: float) -> void :
	var nt: float = d.get_meta("gun_t")
	if t < nt:
		return
	var us: Array = d.get_meta("gun_us")
	var them: Array = d.get_meta("gun_them")
	var k: = int(nt * 10.0)
	if k % 3 == 0:
		var a: HumanModel = us[k % us.size()]
		d.shoot(a, (them[k % them.size()] as Node3D).global_position + V(0, 1.3, 0), -3.0)
	else:
		var b: HumanModel = them[k % them.size()]
		d.shoot(b, (us[k % us.size()] as Node3D).global_position + V(0.6, 1.1, 0), -9.0)
	d.set_meta("gun_t", nt + randf_range(0.16, 0.34))

static func s_chase(d) -> void :
	d.hide_player()
	var hero: Car = d.car(V(-90, 0, -3), - PI * 0.5, "civil", Color(0.12, 0.12, 0.13), "mrc_c63")
	hero.mode = Car.Mode.PARKED
	var drv: = HumanModel.new()
	d.main.add_child(drv)
	drv.setup_appearance(d.main.player.model.look)
	d.spawned.append(drv)
	CarSeats.seat(hero, drv, 0)
	drv.set_pose("drive")
	d.anim.append(drv)
	var cops: Array = []
	for k in 2:
		var pc: Car = d.car(V(-102 - k * 11, 0, -3 + (k * 2 - 1) * 1.4), - PI * 0.5, "police", Color(0.95, 0.95, 0.97), "polis")
		pc.mode = Car.Mode.PARKED
		var cop: = HumanModel.new()
		d.main.add_child(cop)
		cop.setup_appearance({"top": Color(0.1, 0.14, 0.3), "bottom": Color(0.08, 0.1, 0.2)})
		d.spawned.append(cop)
		CarSeats.seat(pc, cop, 0)
		cop.set_pose("drive")
		d.anim.append(cop)
		cops.append(pc)
	d.set_meta("hero", hero)
	d.set_meta("cops", cops)
	d.cur["follow_node"] = hero
	Sfx.play("skid", -8.0)

static func u_chase(d, t: float) -> void :
	var hero: Car = d.get_meta("hero")
	var x: = -90.0 + 23.0 * t
	d.drive(hero, V(x, 0, -3.0 + sin(t * 1.3) * 0.6), - PI * 0.5 - cos(t * 1.3) * 0.05)
	var k: = 0
	for pc in d.get_meta("cops"):
		var lag: = 9.0 + k * 8.0 - t * 0.5
		d.drive(pc, V(x - lag, 0, -3.0 + (k * 2 - 1) * 1.3 + sin(t * 1.1 + k) * 0.4), - PI * 0.5)
		d.siren(pc, true)
		k += 1

static func s_chase2(d) -> void :
	s_chase(d)
	d.cur.erase("follow_node")

static func u_chase2(d, t: float) -> void :
	var hero: Car = d.get_meta("hero")
	var x: = 10.0 + 24.0 * t
	d.drive(hero, V(x, 0, -3.0), - PI * 0.5)
	var k: = 0
	for pc in d.get_meta("cops"):
		d.drive(pc, V(x - 9.0 - k * 9.0, 0, -3.0 + (k * 2 - 1) * 0.9), - PI * 0.5)
		d.siren(pc, true)
		k += 1

static func s_haymaker(d) -> void :
	var p: Player = d.main.player
	p.visible = true
	p.frozen = false
	p.global_position = V(-12, d.ground(V(-12, 0, 2.5)) + 0.05, 2.5)
	d.cur["follow_node"] = p
	p.velocity = Vector3.ZERO
	p.model.rotation.y = PI
	var g: GangMember = d.main.territory.spawn_member("Yokuşbaşı", V(-12, 0, 1.3), false, "")
	d.spawned.append(g)
	d.set_meta("foes", [g])
	d.set_meta("hm_done", false)

static func u_haymaker(d, t: float) -> void :
	Game.health = 100.0
	Game.stamina = 100.0
	var p: Player = d.main.player
	var f: Node3D = _nearest_foe(d)
	if f != null:
		var to: = f.global_position - p.global_position
		p.model.rotation.y = atan2(to.x, to.z)
	if t > 0.55 and not d.get_meta("hm_done"):
		d.set_meta("hm_done", true)
		p.melee._request("H")
		d.kick(0.08)

static func s_drift(d) -> void :
	d.hide_player()
	var c: Car = d.car(V(306, 0, -23), 0.0, "civil", Color(0.9, 0.55, 0.05), "toro")
	c.mode = Car.Mode.PARKED
	var drv: = HumanModel.new()
	d.main.add_child(drv)
	drv.setup_appearance(d.main.player.model.look)
	d.spawned.append(drv)
	CarSeats.seat(c, drv, 0)
	drv.set_pose("drive")
	d.anim.append(drv)
	d.set_meta("drift", c)
	d.cur["look_node"] = c
	Sfx.play("skid", -4.0)

static func u_drift(d, t: float) -> void :

	var c: Car = d.get_meta("drift")
	var a: = - PI * 0.22 + t * 1.55
	var ctr: = V(306, 0, -23)
	var p: = ctr + V(cos(a) * 7.0, 0, sin(a) * 7.0)
	var slide: = 0.62 + sin(t * 2.3) * 0.08
	d.drive(c, p, PI - a - slide)
	var vel: = V( - sin(a), 0, cos(a)) * 10.8
	var b: Basis = c.global_transform.basis
	for sx in [-0.8, 0.8]:
		var rw: Vector3 = c.global_position + b * V(sx, 0.05, 1.25)
		d.main.fx.skid(rw + V(0, 0.03, 0), vel.normalized(), 1.0)
		d.main.fx.tire_smoke(rw + V(0, 0.2, 0), - vel * 0.12 + V(0, 0.5, 0))
	if fmod(t, 0.6) < 0.04:
		Sfx.play("skid", -6.0)

static func s_crew(d) -> void :
	d.hide_player()
	var h: HumanModel = d.actor(d.main.player.model.look.duplicate(true), V(-14.5, 0, 8.0), PI * 0.5)
	var c: HumanModel = d.actor(look_of(d, "cemil"), V(-15.6, 0, 7.0), PI * 0.5)
	var n: HumanModel = d.actor(look_of(d, "necati"), V(-15.9, 0, 9.0), PI * 0.5)
	d.set_meta("walkers", [[h, -14.5, 8.0], [c, -15.6, 7.0], [n, -15.9, 9.0]])

static func u_crew(d, t: float) -> void :
	u_walk(d, t)

const ISLIK_P: = Vector3(-11.4, 0, 8.0)
const ISLIK_HEDEF: = [[Vector3(-19.5, 0, 4.0), Vector3(-12.6, 0, 7.1)], [Vector3(-4.0, 0, 3.5), Vector3(-10.2, 0, 7.0)], [Vector3(-17.5, 0, 11.5), Vector3(-11.6, 0, 9.4)]]
static func s_islik(d) -> void :
	d.hide_player()
	var h: HumanModel = d.actor(d.main.player.model.look.duplicate(true), ISLIK_P, yaw_to(ISLIK_P, V(-11.9, 0, 2.0)))
	d.set_meta("islik_h", h)
	var cols: = [Color(0.12, 0.13, 0.15), Color(0.55, 0.1, 0.08), Color(0.2, 0.3, 0.45)]
	var crew: Array = []
	for i in 3:
		var a: Vector3 = ISLIK_HEDEF[i][0]
		var m: HumanModel = d.actor({"top": cols[i]}, a, yaw_to(a, ISLIK_HEDEF[i][1]))
		crew.append(m)
	d.set_meta("islik_c", crew)

static func u_islik(d, t: float) -> void :
	var h: HumanModel = d.get_meta("islik_h")
	if t > 0.35 and not d.has_meta("islik_calindi"):
		d.set_meta("islik_calindi", true)
		h.set_pose("whistle", 1.0)
		Sfx.play("whistle", -2.0)
	var crew: Array = d.get_meta("islik_c")
	for i in crew.size():
		var m: HumanModel = crew[i]
		var a: Vector3 = ISLIK_HEDEF[i][0]
		var b: Vector3 = ISLIK_HEDEF[i][1]
		var t0: = 0.6 + i * 0.2
		var k: = clampf((t - t0) / 2.6, 0.0, 1.0)
		var p: = a.lerp(b, 1.0 - pow(1.0 - k, 1.6))
		m.global_position = V(p.x, d.ground(p), p.z)
		if k < 1.0 and t > t0:
			m.rotation.y = yaw_to(a, b)
			d.walk[m] = 5.2 * (1.0 - k * 0.6)
		else:
			d.walk[m] = 0.0
			m.rotation.y = yaw_to(m.global_position, h.global_position)

static func s_cami(d) -> void :
	d.hide_player()
	var c = d.main.get("cami")
	var rows: Array = d.main.world.points.get("cami_rows", [])
	if c == null or rows.size() < 2:
		return
	c._fill_cemaat()
	var guard: = 0
	while not c._spawn_queue.is_empty() and guard < 600:
		guard += 1
		await d.get_tree().process_frame
	var r0: Array = rows[0]
	var rl: Array = rows[mini(rows.size() - 1, 4)]
	var f0: Vector3 = (r0[0] + r0[r0.size() - 1]) * 0.5
	var fl: Vector3 = (rl[0] + rl[rl.size() - 1]) * 0.5
	var back: = (fl - f0).normalized()
	var imam: Vector3 = c._imam_spot
	d.cur["cam"] = [[0.0, fl + back * 1.2 + Vector3.UP * 2.1, imam + Vector3.UP * 1.0, 52.0], 
		[1.0, fl + back * 2.6 + Vector3.UP * 2.6, imam + Vector3.UP * 0.9, 56.0]]

static func s_final(d) -> void :
	d.hide_player()
	var h: HumanModel = d.actor(d.main.player.model.look.duplicate(true), V(-33, 0, 8.4), PI)
	h.set_pose("guard")



static func _driver_car(d, p: Vector3, yaw: float, col: Color, model: String) -> Car:
	var c: Car = d.car(p, yaw, "civil", col, model)
	c.mode = Car.Mode.PARKED
	var drv: = HumanModel.new()
	d.main.add_child(drv)
	drv.setup_appearance(d.main.player.model.look)
	d.spawned.append(drv)
	CarSeats.seat(c, drv, 0)
	drv.set_pose("drive")
	d.anim.append(drv)
	return c

static func s_fener(d) -> void :
	d.hide_player()
	d.set_meta("fcar", _driver_car(d, V(177.5, 0, -192.0), 0.0, Color(0.75, 0.08, 0.06), "mrc_c63"))

static func u_fener(d, t: float) -> void :

	var z: = -192.0 - (9.0 * t - 0.25 * t * t)
	d.drive(d.get_meta("fcar"), V(177.5, 0, z), 0.0)

static func s_sahil(d) -> void :
	d.hide_player()
	var c: Car = _driver_car(d, V(215, 0, -234.5), - PI * 0.5, Color(0.92, 0.92, 0.95), "toro")
	d.set_meta("scar", c)
	d.cur["follow_node"] = c

static func u_sahil(d, t: float) -> void :
	d.drive(d.get_meta("scar"), V(215.0 + 16.0 * t, 0, -234.5), - PI * 0.5)

static func s_iskele(d) -> void :
	d.hide_player()
	var h: HumanModel = d.actor(d.main.player.model.look.duplicate(true), V(397.0, 0.1, -289.4), PI)
	h.set_pose("")

static func s_sanayi(d) -> void :
	d.hide_player()
	var h: HumanModel = d.actor(d.main.player.model.look.duplicate(true), V(-34.0, 0, 27.6), PI * 0.5)
	var c: HumanModel = d.actor(look_of(d, "cemil"), V(-35.2, 0, 26.5), PI * 0.5)
	var n: HumanModel = d.actor(look_of(d, "necati"), V(-35.4, 0, 28.7), PI * 0.5)
	d.set_meta("walkers", [[h, -34.0, 27.6], [c, -35.2, 26.5], [n, -35.4, 28.7]])

static func u_sanayi(d, t: float) -> void :
	u_walk(d, t)

static func s_yakin(d) -> void :
	d.hide_player()
	var h: HumanModel = d.actor(d.main.player.model.look.duplicate(true), V(-40.0, 0, 8.0), 0.0)
	h.set_pose("")
	d.set_meta("yakin", h)
