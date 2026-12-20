class_name SahneShots
extends RefCounted





static func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)

static func list() -> Array:
	return [
		{"id": "sahne_hastane_1_kogus", "dur": 4.5, "hour": 13.0, "setup": SahneShots.s_kogus, 
			"cam": [[0.0, V(629.2, 2.2, -178.5), V(626.5, 2.6, -169.5), 58.0], [1.0, V(628.6, 1.8, -175.8), V(626.4, 2.9, -169.5), 54.0]]}, 
		{"id": "sahne_hastane_2_lamba", "dur": 34.5, "hour": 13.0, "ease": false, "handheld": 0.012, "setup": SahneShots.s_lamba, "update": SahneShots.u_lamba, 
			"cam": [
				[0.0, V(628.9, 1.75, -175.2), V(626.6, 2.4, -169.2), 56.0], 
				[0.08, V(628.6, 1.6, -173.8), V(626.8, 1.7, -168.6), 48.0], 
				[0.22, V(629.3, 1.2, -171.8), V(627.6, 1.3, -169.1), 42.0], 
				[0.36, V(628.8, 1.3, -172.6), V(626.3, 4.3, -170.0), 50.0], 
				[0.47, V(628.4, 2.2, -172.9), V(626.2, 4.6, -170.0), 46.0], 
				[0.62, V(629.1, 1.35, -172.4), V(627.4, 1.4, -169.2), 44.0], 
				[0.82, V(628.9, 1.9, -174.6), V(626.6, 3.0, -169.4), 54.0], 
				[1.0, V(628.3, 1.65, -173.4), V(626.1, 1.7, -167.9), 46.0]]}, 
		{"id": "sahne_hastane_3_duktur", "dur": 11.5, "hour": 13.0, "setup": SahneShots.s_duktur, "update": SahneShots.u_krizi.bind("cemil"), "follow_yaw": false, 

			"cam": [[0.0, V(2.6, 1.55, 3.6), V(0.0, 0.95, 0.0), 50.0], [0.45, V(1.7, 1.25, 2.4), V(0.0, 0.9, 0.0), 42.0], 
				[1.0, V(3.6, 1.75, 3.4), V(2.2, 0.9, 0.0), 54.0]]}, 
		{"id": "sahne_hastane_4_makara", "dur": 9.5, "hour": 13.0, "setup": SahneShots.s_oda.bind("husnu"), "update": SahneShots.u_krizi.bind("husnu"), "follow_yaw": false, 
			"cam": [[0.0, V(2.0, 1.45, 3.0), V(0.0, 1.0, 0.0), 50.0], [1.0, V(1.3, 1.2, 2.0), V(0.0, 0.95, 0.0), 40.0]]}, 
		{"id": "sahne_hastane_5_lululu", "dur": 4.5, "hour": 13.0, "setup": SahneShots.s_oda.bind("rıza"), "update": SahneShots.u_krizi.bind("rıza"), "follow_yaw": false, 
			"cam": [[0.0, V(2.0, 1.4, 3.0), V(0.0, 1.0, 0.0), 48.0], [1.0, V(1.2, 1.15, 1.9), V(0.0, 0.95, 0.0), 38.0]]}, 
	]

static func _dh(d) -> DeliHastalar:
	return d.main.sahilkent.hastalar if d.main.get("sahilkent") != null and d.main.sahilkent.get("hastalar") != null else null

static func _bocek(d, id: String) -> Hamambocegi:
	var dh: = _dh(d)
	if dh == null:
		return null
	for h in dh.hastalar + dh.doktorlar:
		if h.data["id"] == id:
			return h
	return null


static func _hazirla(d, yakin: Vector3) -> void :
	d.main.player.teleport(yakin)
	d.main.player.visible = false
	Hamambocegi.sahne = true
	Hamambocegi._ses_sahibi = null

static func s_kogus(d) -> void :
	_hazirla(d, V(623.5, 0.1, -177.5))
	await d.get_tree().create_timer(0.3).timeout

static func s_lamba(d) -> void :
	_hazirla(d, V(623.5, 0.1, -176.5))
	var dh: = _dh(d)
	if dh:
		dh._diy_t = -1.0
		dh._diy_cd = 999.0
	await d.get_tree().create_timer(0.3).timeout
	d.cur["_basladi"] = false

static func u_lamba(d, t: float) -> void :
	var dh: = _dh(d)
	if dh == null or d.cur.get("_basladi", false) or t < 0.6:
		return
	d.cur["_basladi"] = true
	Hamambocegi.sahne = false
	dh._diy_cd = 0.0


static func _yerles(d, id: String) -> Hamambocegi:
	var h: = _bocek(d, id)
	if h == null:
		return null
	var pts: Array = h.points
	var p0: Vector3 = pts[0] if not pts.is_empty() else h.global_position
	h.global_position = p0
	h.state = "dur"
	h.set("_st", 60.0)
	d.cur["follow_node"] = h
	return h

static func s_duktur(d) -> void :
	_hazirla(d, V(652.5, 0.1, -174.5))
	_yerles(d, "cemil")
	var dr: = _bocek(d, "dr_salon")
	if dr:
		dr.global_position = V(653.8, 0.03, -181.8)
		dr.state = "dur"
	await d.get_tree().create_timer(0.3).timeout
	d.cur["_basladi"] = false

static func s_oda(d, id: String) -> void :
	var h: = _yerles(d, id)
	var p: Vector3 = h.global_position if h else V(640, 0, -165)
	_hazirla(d, p + V(3.0, 0.1, 6.0))
	await d.get_tree().create_timer(0.3).timeout
	d.cur["_basladi"] = false


static func u_krizi(d, t: float, id: String) -> void :
	if d.cur.get("_basladi", false) or t < 0.5:
		return
	d.cur["_basladi"] = true
	var h: = _bocek(d, id)
	if h:
		Hamambocegi._ses_sahibi = null
		h.state = "dur"
		h.kriz()
