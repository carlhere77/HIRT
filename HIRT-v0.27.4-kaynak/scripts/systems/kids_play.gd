class_name KidsPlay
extends Node
## v0.27.4: Mahalle çocukları.
##  * Halı sahalarda (world meta "kid_pitches") iki takım 4'er çocuk top oynar: kaleci kalesinde,
##    topa en yakın oyuncu topa koşar ve rakip kaleye vurur, diğerleri topun gerisinde pozisyon alır.
##    Gol olunca sevinirler, skor tabelası güncellenir, top ortaya gelir. Oyuncu da topa vurabilir.
##  * Parklarda (world meta "kid_parks") ikişer-üçer çocuk koşturur, kovalamaca oynar.
##  * Gündüz (08:00–20:00) dışarıdalar; oyuncu uzaktayken hiç işlem yapılmaz ve gizlenirler.

var main: Node
var _pitches: Array = []   # {center, L, W, goals, kids:[{m, team, role, home}], ball, vel, score:[a,b], label, cele_t}
var _parks: Array = []     # {rect, kids:[{m, tgt, spd}]}
var _rng: = RandomNumberGenerator.new()
var _vis_t: = 0.0

const TEAM_COLS := [[Color(0.85, 0.12, 0.1), Color(0.95, 0.95, 0.95)], [Color(0.1, 0.3, 0.8), Color(0.95, 0.85, 0.1)]]
const ACTIVE_RANGE := 75.0
const CHEERS := ["GOOOL!", "Gol gol gol!", "Kaleci uyudu!", "Bir daha!", "Pas ver ya!", "Faul o!", "Ofsayt!"]

func setup(m: Node) -> void:
	main = m
	_rng.seed = 2704
	var w = main.world
	if w.has_meta("kid_pitches"):
		for pd in w.get_meta("kid_pitches"):
			_make_pitch(pd)
	if w.has_meta("kid_parks"):
		var i: = 0
		for r in w.get_meta("kid_parks"):
			_make_park(r, i)
			i += 1

func _kid_look(top: Color, shorts: Color, i: int) -> Dictionary:
	var girl: = i % 4 == 3
	return {"gender": "f" if girl else "m", "age": "genc", "style": "shirt", "top": top, "bottom": shorts,
		"hair": "long" if girl else ["short", "fade", "buzz", "short"][i % 4], "hair_col": [Color(0.1, 0.07, 0.05), Color(0.35, 0.22, 0.1), Color(0.05, 0.04, 0.03)][i % 3],
		"height": 0.6 + float(i % 4) * 0.035, "build": 0.85, "child": true, "skinny": true,
		"shoe_col": [Color(0.9, 0.9, 0.9), Color(0.1, 0.1, 0.1), Color(0.9, 0.2, 0.2)][i % 3], "skin": People.SKINS[(i * 5 + 2) % People.SKINS.size()]}

func _spawn_kid(look: Dictionary, pos: Vector3) -> HumanModel:
	var hm: = HumanModel.new()
	main.add_child(hm)
	hm.setup_appearance(look)
	hm.global_position = pos
	return hm

func _make_pitch(pd: Dictionary) -> void:
	var c: Vector3 = pd["center"]
	var L: float = pd["L"]
	var P: = {"center": c, "L": L, "W": float(pd["W"]), "goals": pd["goals"], "kids": [], "vel": Vector3.ZERO, "score": [0, 0], "cele_t": 0.0, "kick_cd": 0.0, "active": false}
	for team in 2:
		var sgn: = -1.0 if team == 0 else 1.0    # takım 0 sol kaleyi korur, sağa hücum eder
		var homes: = [Vector3(sgn * (L * 0.5 - 1.0), 0, 0), Vector3(sgn * L * 0.28, 0, -3.5), Vector3(sgn * L * 0.28, 0, 3.5), Vector3(sgn * L * 0.08, 0, 0)]
		for k in 4:
			var look: = _kid_look(TEAM_COLS[team][0] if k > 0 else Color(0.1, 0.1, 0.1), TEAM_COLS[team][1] if k > 0 else Color(0.2, 0.2, 0.2), team * 4 + k)
			var hm: = _spawn_kid(look, c + homes[k] + Vector3(0, 0.13, 0))
			P["kids"].append({"m": hm, "team": team, "role": "kaleci" if k == 0 else "oyuncu", "home": homes[k], "spd": 0.0, "say_t": _rng.randf_range(3, 12)})
	# top
	var ball: = MeshInstance3D.new()
	var sm: = SphereMesh.new()
	sm.radius = 0.11
	sm.height = 0.22
	ball.mesh = sm
	var bm: = StandardMaterial3D.new()
	bm.albedo_color = Color(0.96, 0.96, 0.96)
	bm.roughness = 0.5
	ball.material_override = bm
	main.add_child(ball)
	ball.global_position = c + Vector3(0, 0.24, 0)
	P["ball"] = ball
	# skor tabelası
	var lb: = Label3D.new()
	lb.font_size = 56
	lb.outline_size = 10
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.modulate = Color(1, 0.95, 0.6)
	lb.visibility_range_end = 50.0
	main.add_child(lb)
	lb.global_position = c + Vector3(0, 3.6, -float(pd["W"]) * 0.5 - 1.5)
	P["label"] = lb
	_pitches.append(P)
	_update_score(P)

func _make_park(r: Rect2, idx: int) -> void:
	var n: = 2 + idx % 2
	var K: = {"rect": r, "kids": [], "active": false}
	for k in n:
		var look: = _kid_look(Color.from_hsv(_rng.randf(), 0.6, 0.8), Color(0.15, 0.17, 0.25), idx * 3 + k + 1)
		var p: = Vector3(_rng.randf_range(r.position.x + 3, r.end.x - 3), 0.05, _rng.randf_range(r.position.y + 3, r.end.y - 3))
		var hm: = _spawn_kid(look, p)
		K["kids"].append({"m": hm, "tgt": p, "spd": 0.0, "wait": _rng.randf_range(0, 3), "say_t": _rng.randf_range(4, 15)})
	_parks.append(K)

func _daytime() -> bool:
	return Game.day_time >= 8.0 and Game.day_time < 20.0

func _update_score(P: Dictionary) -> void:
	(P["label"] as Label3D).text = "KIRMIZI  %d - %d  MAVİ" % [P["score"][0], P["score"][1]]

func _say(hm: HumanModel, text: String) -> void:
	var lb: = Label3D.new()
	lb.text = text
	lb.font_size = 40
	lb.outline_size = 8
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.visibility_range_end = 30.0
	hm.add_child(lb)
	lb.position = Vector3(0, 1.55, 0)
	hm.talk(1.5)
	var tw: = lb.create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(lb, "modulate:a", 0.0, 0.4)
	tw.tween_callback(lb.queue_free)

func _set_vis(arr: Array, on: bool) -> void:
	for k in arr:
		(k["m"] as Node3D).visible = on

func _process(delta: float) -> void:
	if main == null or main.player == null or not main.get("_started"):
		return
	var pp: Vector3 = main.player.global_position
	var day: = _daytime()
	_vis_t -= delta
	if _vis_t <= 0.0:
		_vis_t = 1.0
		for P in _pitches:
			var on: bool = day and (P["center"] as Vector3).distance_to(pp) < ACTIVE_RANGE + 40.0
			if on != P["active"]:
				P["active"] = on
				_set_vis(P["kids"], on)
				(P["ball"] as Node3D).visible = on
				(P["label"] as Node3D).visible = on
		for K in _parks:
			var rc: Rect2 = K["rect"]
			var on2: bool = day and Vector3(rc.get_center().x, 0, rc.get_center().y).distance_to(pp) < ACTIVE_RANGE + 30.0
			if on2 != K["active"]:
				K["active"] = on2
				_set_vis(K["kids"], on2)
	delta = minf(delta, 0.05)
	for P in _pitches:
		if P["active"]:
			_tick_pitch(P, delta, pp)
	for K in _parks:
		if K["active"]:
			_tick_park(K, delta)

func _move_kid(hm: HumanModel, to: Vector3, max_spd: float, cur: float, delta: float) -> float:
	var d: = to - hm.global_position
	d.y = 0
	var dist: = d.length()
	var spd: = move_toward(cur, minf(max_spd, dist * 2.5), delta * 6.0)
	if dist > 0.05:
		hm.global_position += d / dist * minf(spd * delta, dist)
		hm.rotation.y = lerp_angle(hm.rotation.y, atan2(d.x, d.z), minf(1.0, delta * 8.0))
	hm.animate(spd, delta)
	return spd

func _tick_pitch(P: Dictionary, delta: float, pp: Vector3) -> void:
	var c: Vector3 = P["center"]
	var L: float = P["L"]
	var W: float = P["W"]
	var ball: Node3D = P["ball"]
	var bp: = ball.global_position
	var vel: Vector3 = P["vel"]
	P["kick_cd"] = float(P["kick_cd"]) - delta
	# gol sevinci: top ortaya gelene kadar oyuncular yerine döner
	if float(P["cele_t"]) > 0.0:
		P["cele_t"] = float(P["cele_t"]) - delta
		for k in P["kids"]:
			k["spd"] = _move_kid(k["m"], c + (k["home"] as Vector3) + Vector3(0, 0.13, 0), 3.0, k["spd"], delta)
		if float(P["cele_t"]) <= 0.0:
			ball.global_position = c + Vector3(0, 0.24, 0)
			P["vel"] = Vector3.ZERO
		return
	# top fiziği: sürtünme, kenar ve çitlerden sekme
	bp += vel * delta
	vel *= maxf(0.0, 1.0 - delta * 0.9)
	var lx: = bp.x - c.x
	var lz: = bp.z - c.z
	if absf(lz) > W * 0.5 + 1.2:
		lz = signf(lz) * (W * 0.5 + 1.2)
		vel.z = -vel.z * 0.6
	if absf(lx) > L * 0.5:
		if absf(lz) < 1.45:
			# GOL
			var scorer: = 0 if lx > 0 else 1
			P["score"][scorer] += 1
			_update_score(P)
			P["cele_t"] = 3.5
			for k in P["kids"]:
				if k["team"] == scorer and _rng.randf() < 0.6:
					_say(k["m"], CHEERS[_rng.randi() % 3])
					break
			lx = signf(lx) * (L * 0.5 + 0.6)
			vel = Vector3.ZERO
		elif absf(lx) > L * 0.5 + 1.2:
			lx = signf(lx) * (L * 0.5 + 1.2)
			vel.x = -vel.x * 0.6
	bp = Vector3(c.x + lx, c.y + 0.24, c.z + lz)
	ball.global_position = bp
	if vel.length() > 0.2:
		ball.rotate(Vector3(vel.z, 0, -vel.x).normalized(), vel.length() * delta / 0.11)
	# oyuncu topa vurabilir
	if main.player.get("vehicle") == null:
		var dp: = Vector3(pp.x - bp.x, 0, pp.z - bp.z)
		if dp.length() < 0.7:
			var fwd: = Vector3(bp.x - pp.x, 0, bp.z - pp.z).normalized()
			if fwd.length() > 0.1:
				vel = fwd * 9.0
				if P["kick_cd"] < -0.3:
					Sfx.play_at("punch", bp, main, -16.0)
					P["kick_cd"] = 0.0
	# her takımdan topa en yakın saha oyuncusu topa koşar
	var chaser: = [null, null]
	var best: = [INF, INF]
	for k in P["kids"]:
		if k["role"] == "kaleci":
			continue
		var d: float = (k["m"] as Node3D).global_position.distance_to(bp)
		if d < best[k["team"]]:
			best[k["team"]] = d
			chaser[k["team"]] = k
	for k in P["kids"]:
		var hm: HumanModel = k["m"]
		var team: int = k["team"]
		var atk: = 1.0 if team == 0 else -1.0
		var tgt: Vector3
		var mx: = 3.6
		if k["role"] == "kaleci":
			var gx: = c.x - atk * (L * 0.5 - 0.6)
			tgt = Vector3(gx, 0, clampf(bp.z, c.z - 1.3, c.z + 1.3))
			mx = 2.6
			if hm.global_position.distance_to(bp) < 1.6 and absf(bp.x - gx) < 2.5:
				tgt = bp
		elif k == chaser[team]:
			# topun arkasına geç (rakip kale yönünün tersinden yaklaş) ve vur
			var goal: = Vector3(c.x + atk * L * 0.5, 0, c.z)
			var dirg: = (goal - bp)
			dirg.y = 0
			dirg = dirg.normalized()
			tgt = bp - dirg * 0.35
			mx = 4.6
		else:
			# pozisyon: kendi yarı sahasındaki yeri, topa doğru kayar
			var h: Vector3 = c + (k["home"] as Vector3)
			tgt = h.lerp(Vector3(bp.x, 0, bp.z), 0.35) + Vector3(atk * 2.0, 0, 0)
			mx = 3.0
		tgt.y = c.y + 0.13
		k["spd"] = _move_kid(hm, tgt, mx, k["spd"], delta)
		# vuruş
		if float(P["kick_cd"]) <= 0.0 and hm.global_position.distance_to(Vector3(bp.x, hm.global_position.y, bp.z)) < 0.55:
			var goal2: = Vector3(c.x + atk * (L * 0.5 + 0.5), 0, c.z + _rng.randf_range(-2.4, 2.4))
			var kick_dir: = Vector3(goal2.x - bp.x, 0, goal2.z - bp.z)
			var far: = kick_dir.length() > 12.0
			if far and _rng.randf() < 0.55:
				# uzaksa pas/dripling: kısa vuruş ileri
				kick_dir = kick_dir.normalized().rotated(Vector3.UP, _rng.randf_range(-0.5, 0.5))
				vel = kick_dir * _rng.randf_range(3.5, 5.5)
			else:
				vel = kick_dir.normalized() * _rng.randf_range(7.0, 11.0)
			P["kick_cd"] = 0.35
		k["say_t"] = float(k["say_t"]) - delta
		if float(k["say_t"]) <= 0.0:
			k["say_t"] = _rng.randf_range(10.0, 25.0)
			if hm.global_position.distance_to(pp) < 15.0:
				_say(hm, ["Pas ver!", "Bana at!", "Abi topu atar mısın?", "Kaleci elle tutamaz!", "Son gol kazanır!", "Annem çağırıyor, 5 dakika daha!"][_rng.randi() % 6])
	P["vel"] = vel

func _tick_park(K: Dictionary, delta: float) -> void:
	var r: Rect2 = K["rect"]
	var kids: Array = K["kids"]
	for i in kids.size():
		var k: Dictionary = kids[i]
		var hm: HumanModel = k["m"]
		k["wait"] = float(k["wait"]) - delta
		var tgt: Vector3 = k["tgt"]
		var mx: = 3.2
		if i == 0 and kids.size() > 1:
			# kovalamaca: ilk çocuk ebe, en yakını kovalar
			var prey: HumanModel = kids[1]["m"]
			tgt = prey.global_position
			mx = 3.4
			if hm.global_position.distance_to(prey.global_position) < 0.6:
				# yakaladı: ebe değişir, kaçan rastgele yere koşar
				kids[0] = kids[1]
				kids[1] = k
				kids[0]["tgt"] = Vector3(_rng.randf_range(r.position.x + 2, r.end.x - 2), 0.05, _rng.randf_range(r.position.y + 2, r.end.y - 2))
				kids[1]["wait"] = 1.5
				if _rng.randf() < 0.5:
					_say(hm, ["Ebe sensin!", "Yakaladım!", "Sobe!"][_rng.randi() % 3])
				continue
			if float(k["wait"]) > 0.0:
				tgt = hm.global_position
		elif hm.global_position.distance_to(tgt) < 0.5 or float(k["wait"]) < -6.0:
			k["tgt"] = Vector3(_rng.randf_range(r.position.x + 2, r.end.x - 2), 0.05, _rng.randf_range(r.position.y + 2, r.end.y - 2))
			k["wait"] = 0.0
			tgt = k["tgt"]
		tgt.y = 0.05
		k["spd"] = _move_kid(hm, tgt, mx, k["spd"], delta)
		k["say_t"] = float(k["say_t"]) - delta
		if float(k["say_t"]) <= 0.0:
			k["say_t"] = _rng.randf_range(12.0, 28.0)
			if hm.global_position.distance_to(main.player.global_position) < 12.0:
				_say(hm, ["Yakalayamazsın!", "Hahaha!", "Abi sen de oyna!", "Saklambaç oynayalım mı?", "Benim sıram!"][_rng.randi() % 5])
