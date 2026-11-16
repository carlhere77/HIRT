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
	# v0.28.0: tribünde seyirciler (veliler ve çocuklar), kenarda iki antrenör
	P["fans"] = []
	P["coaches"] = []
	if pd.has("stand"):
		var st: Dictionary = pd["stand"]
		var ri: = 0
		for row in st["rows"]:
			var n: = 5 - ri
			for k in n:
				var fx: float = float(st["x"]) - float(st["len"]) * 0.5 + 1.0 + (float(k) + _rng.randf_range(0.0, 0.7)) * (float(st["len"]) - 2.0) / float(n)
				var kidf: = _rng.randf() < 0.35
				var look: Dictionary = _kid_look(Color.from_hsv(_rng.randf(), 0.55, 0.75), Color(0.15, 0.17, 0.25), ri * 7 + k) if kidf else People.appearance(_rng, ["esnaf", "evhanimi", "isci", "genc"][(ri + k) % 4], (ri + k) % 3 == 1)
				# v0.28.1: oturma pozu kalçayı kökten 0.46 m yukarı koyar → kök, oturak yüzeyinin 0.46 altına (havada süzülme hatası)
				var seat_y: float = float(row[1])
				var hm: = _spawn_kid(look, Vector3(fx, seat_y - 0.46, float(row[0])))
				hm.rotation.y = 0.0
				hm.set_pose("sit")
				P["fans"].append({"m": hm, "cheer_t": _rng.randf_range(4.0, 14.0), "kid": kidf, "seat": Vector3(fx, seat_y, float(row[0]))})
			ri += 1
	for team in 2:
		var sgn2: = -1.0 if team == 0 else 1.0
		var cl: Dictionary = People.appearance(_rng, "esnaf", false)
		cl.merge({"style": "puffer", "top": TEAM_COLS[team][0].darkened(0.3), "bottom": Color(0.1, 0.1, 0.12), "age": "orta"}, true)
		var ch: = _spawn_kid(cl, c + Vector3(sgn2 * 5.0, 0.13, float(pd["W"]) * 0.5 + 0.9))
		P["coaches"].append({"m": ch, "team": team, "spd": 0.0, "say_t": _rng.randf_range(5, 12), "x": sgn2 * 5.0})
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

## v0.28.1: halı sahada maç saatleri 10:00–22:00; bitince tribün ve saha dağılır
func _match_time() -> bool:
	return Game.day_time >= 10.0 and Game.day_time < 22.0

func _reset_pitch(P: Dictionary) -> void:
	var c: Vector3 = P["center"]
	P["score"] = [0, 0]
	P["play_t"] = 0.0
	P["cele_t"] = 0.0
	_update_score(P)
	for k in P["kids"]:
		(k["m"] as Node3D).global_position = c + (k["home"] as Vector3) + Vector3(0, 0.13, 0)
		k["spd"] = 0.0
	for f in P["fans"]:
		var hm: HumanModel = f["m"]
		var st: Vector3 = f["seat"]
		hm.global_position = st - Vector3(0, 0.46, 0)
		hm.rotation.y = 0.0
		hm.set_pose("sit")
	for co in P["coaches"]:
		(co["m"] as Node3D).global_position = c + Vector3(float(co["x"]), 0.13, float(P["W"]) * 0.5 + 0.9)
	(P["ball"] as Node3D).global_position = c + Vector3(0, 0.24, 0)
	P["vel"] = Vector3.ZERO

## maç bitti: herkes kalkar, sahanın iki ucundan dışarı yürür
func _tick_leave(P: Dictionary, delta: float) -> void:
	var c: Vector3 = P["center"]
	var Lh: float = float(P["L"]) * 0.5 + 6.0
	var all: Array = []
	for k in P["kids"]:
		all.append(k)
	for co in P["coaches"]:
		all.append(co)
	for f in P["fans"]:
		var hm: HumanModel = f["m"]
		if hm.pose == "sit":
			hm.set_pose("")
			hm.global_position = f["seat"]
		all.append(f)
	for e in all:
		var hm2: HumanModel = e["m"]
		var gp: = hm2.global_position
		var side: = -1.0 if gp.x < c.x else 1.0
		var tgt: = Vector3(c.x + side * Lh, gp.y, gp.z)
		var d: = tgt - gp
		d.y = 0.0
		if d.length() > 0.3:
			var v: = d.normalized() * 1.5 * delta
			if e.has("seat"):
				v.y = move_toward(gp.y, c.y + 0.05, delta * 0.5) - gp.y   # basamaklardan iner
			hm2.global_position += v
			hm2.rotation.y = atan2(d.x, d.z)
			hm2.animate(1.5, delta)
		else:
			hm2.visible = false
	(P["ball"] as Node3D).visible = false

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
			var near: bool = (P["center"] as Vector3).distance_to(pp) < ACTIVE_RANGE + 40.0
			var on: bool = _match_time() and near
			if P["active"] and not on and near and float(P.get("leave_t", 0.0)) <= 0.0 and not P.get("left", false):
				P["leave_t"] = 10.0   # oyuncu görüyor: dağılmayı izlet
				continue
			if float(P.get("leave_t", 0.0)) > 0.0:
				continue
			if float(P.get("rest_t", 0.0)) > 0.0:
				continue   # maç bitti, saha boş; ara sürüyor
			if on and not P["active"]:
				P["left"] = false
				_reset_pitch(P)
			if on != P["active"]:
				P["active"] = on
				_set_vis(P["kids"], on)
				_set_vis(P["fans"], on)
				_set_vis(P["coaches"], on)
				(P["ball"] as Node3D).visible = on
				(P["label"] as Node3D).visible = on
		for K in _parks:
			var rc: Rect2 = K["rect"]
			var on2: bool = day and Vector3(rc.get_center().x, 0, rc.get_center().y).distance_to(pp) < ACTIVE_RANGE + 30.0
			if on2 != K["active"]:
				K["active"] = on2
				_set_vis(K["kids"], on2)
	for P in _pitches:
		if float(P.get("rest_t", 0.0)) > 0.0:
			P["rest_t"] = float(P["rest_t"]) - delta
	delta = minf(delta, 0.05)
	for P in _pitches:
		if float(P.get("leave_t", 0.0)) > 0.0:
			P["leave_t"] = float(P["leave_t"]) - delta
			_tick_leave(P, delta)
			if float(P["leave_t"]) <= 0.0:
				P["left"] = true
				P["active"] = false
				_set_vis(P["kids"], false)
				_set_vis(P["fans"], false)
				_set_vis(P["coaches"], false)
				(P["ball"] as Node3D).visible = false
				(P["label"] as Node3D).visible = false
			continue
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

## v0.36.0: maç sonu — 5 gole ulaşan ya da 4 dakika dolunca maç biter; düdük, son skor, sonra
## oyuncular, antrenörler ve seyirciler sahayı terk edip kaybolur. Yeni maç ~3 dakika sonra.
const MATCH_GOALS: = 5
const MATCH_LEN: = 240.0
const REST_LEN: = 180.0
func _end_match(P: Dictionary, near: bool) -> void:
	var sc: Array = P["score"]
	var res: = "BERABERE" if sc[0] == sc[1] else ("KIRMIZI KAZANDI" if sc[0] > sc[1] else "MAVİ KAZANDI")
	(P["label"] as Label3D).text = "MAÇ BİTTİ  %d - %d\n%s" % [sc[0], sc[1], res]
	P["rest_t"] = REST_LEN
	P["play_t"] = 0.0
	if near:
		Sfx.play("whistle", -4.0)
		var win: = -1 if sc[0] == sc[1] else (0 if sc[0] > sc[1] else 1)
		for k in P["kids"]:
			if int(k["team"]) == win and _rng.randf() < 0.5:
				_say(k["m"], ["Kazandıııık!", "Şampiyon biziz!", "Yarın rövanş!"][_rng.randi() % 3])
		P["leave_t"] = 10.0
	else:
		P["left"] = true
		P["active"] = false
		_set_vis(P["kids"], false)
		_set_vis(P["fans"], false)
		_set_vis(P["coaches"], false)
		(P["ball"] as Node3D).visible = false
		(P["label"] as Node3D).visible = false

func _tick_pitch(P: Dictionary, delta: float, pp: Vector3) -> void:
	P["play_t"] = float(P.get("play_t", 0.0)) + delta
	if float(P["play_t"]) >= MATCH_LEN and float(P["cele_t"]) <= 0.0:
		_end_match(P, (P["center"] as Vector3).distance_to(pp) < ACTIVE_RANGE + 40.0)
		return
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
			P["poss"] = -1
		_tick_side(P, delta, bp, pp)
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
			if int(P["score"][scorer]) >= MATCH_GOALS:
				_end_match(P, true)
				return
			for f in P["fans"]:
				(f["m"] as HumanModel).set_pose("hands_up", 2.2)
				if _rng.randf() < 0.25:
					_say(f["m"], ["Oleee!", "Golll!", "Aferin oğlum!", "Bravo!"][_rng.randi() % 4])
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
	# v0.28.0: daha akıllı çocuk futbolu — top kimdeyse o takım hücum eder; topçu çocuk sürer, pas verir ya da şut çeker,
	# takım arkadaşları boş alana koşar, savunanlar en yakın rakibi tutar, kaleci açıyı kapatır ve topu uzağa atar
	var poss: int = int(P.get("poss", -1))
	var chaser: = [null, null]
	var best: = [INF, INF]
	for k in P["kids"]:
		if k["role"] == "kaleci":
			continue
		var d: float = (k["m"] as Node3D).global_position.distance_to(bp)
		if d < best[k["team"]]:
			best[k["team"]] = d
			chaser[k["team"]] = k
	if not k_has_pace(P):
		for k in P["kids"]:
			k["pace"] = _rng.randf_range(0.88, 1.12)
	for k in P["kids"]:
		var hm: HumanModel = k["m"]
		var team: int = k["team"]
		var atk: = 1.0 if team == 0 else -1.0
		var my_goal: = Vector3(c.x - atk * L * 0.5, 0, c.z)
		var opp_goal: = Vector3(c.x + atk * L * 0.5, 0, c.z)
		var tgt: Vector3
		var mx: = 3.6
		if k["role"] == "kaleci":
			# top ile kale ortası arasındaki çizgide, kaleden 0.8 m önde
			var to_ball: = Vector3(bp.x - my_goal.x, 0, bp.z - my_goal.z).normalized()
			tgt = my_goal + to_ball * 0.8
			tgt.z = clampf(tgt.z, c.z - 1.35, c.z + 1.35)
			mx = 3.0
			var incoming: bool = vel.length() > 4.0 and signf(vel.x) == -atk
			if incoming:
				# şut geliyor: topun kale çizgisine varacağı noktaya atıl
				var tline: float = (my_goal.x + atk * 0.6 - bp.x) / vel.x if absf(vel.x) > 0.1 else 0.0
				if tline > 0.0:
					tgt.z = clampf(bp.z + vel.z * tline, c.z - 1.45, c.z + 1.45)
					mx = 6.0
			if hm.global_position.distance_to(bp) < 2.0 and absf(bp.x - my_goal.x) < 3.0:
				tgt = bp
				mx = 5.0
		elif k == chaser[team]:
			# topun arkasına geç, rakip kaleye doğru it
			var dirg: = (opp_goal - bp)
			dirg.y = 0
			dirg = dirg.normalized()
			tgt = bp - dirg * 0.35
			mx = 4.7
		elif poss == team:
			# hücumda: boş alana, rakip kaleye doğru açıl (biri kanatta, biri ceza sahası önünde)
			var h: Vector3 = c + (k["home"] as Vector3)
			var lane: float = (k["home"] as Vector3).z
			tgt = Vector3(clampf(bp.x + atk * 5.0, c.x - L * 0.45, c.x + L * 0.45), 0, c.z + (lane if absf(lane) > 0.5 else -signf(bp.z - c.z) * 2.5))
			tgt = tgt.lerp(h, 0.2)
			mx = 3.8
		else:
			# savunmada: en yakın rakip saha oyuncusunu kendi kalesi tarafından tut
			var mark: Variant = null
			var md: = INF
			for o in P["kids"]:
				if o["team"] == team or o["role"] == "kaleci" or o == chaser[1 - team]:
					continue
				var od: float = (o["m"] as Node3D).global_position.distance_to(hm.global_position)
				if od < md:
					md = od
					mark = o
			if mark != null:
				var mp: Vector3 = (mark["m"] as Node3D).global_position
				tgt = mp.lerp(my_goal, 0.25)
			else:
				tgt = (c + (k["home"] as Vector3)).lerp(Vector3(bp.x, 0, bp.z), 0.3)
			mx = 3.4
		tgt.y = c.y + 0.13
		k["spd"] = _move_kid(hm, tgt, mx * float(k.get("pace", 1.0)), k["spd"], delta)
		# topa dokunuş: şut / pas / sürme (kaleci: uzağa degaj)
		if float(P["kick_cd"]) <= 0.0 and hm.global_position.distance_to(Vector3(bp.x, hm.global_position.y, bp.z)) < 0.55:
			P["poss"] = team
			var dgoal: float = Vector3(opp_goal.x - bp.x, 0, opp_goal.z - bp.z).length()
			if k["role"] == "kaleci":
				var mate: Variant = _open_mate(P, k, bp, atk)
				var aim: Vector3 = (mate["m"] as Node3D).global_position if mate != null else bp + Vector3(atk * 12.0, 0, _rng.randf_range(-4, 4))
				vel = Vector3(aim.x - bp.x, 0, aim.z - bp.z).normalized() * _rng.randf_range(8.0, 10.5)
				if _rng.randf() < 0.3:
					_say(hm, "Benim!")
			elif dgoal < 9.0:
				# şut: kalenin boş köşesine
				var gk_z: = c.z
				for o in P["kids"]:
					if o["team"] != team and o["role"] == "kaleci":
						gk_z = (o["m"] as Node3D).global_position.z
				var corner: = c.z + (1.15 if gk_z < c.z else -1.15) + _rng.randf_range(-0.5, 0.5)
				vel = Vector3(opp_goal.x + atk * 0.5 - bp.x, 0, corner - bp.z).normalized() * _rng.randf_range(9.0, 12.5)
			else:
				var pressed: = false
				for o in P["kids"]:
					if o["team"] != team and (o["m"] as Node3D).global_position.distance_to(bp) < 1.8:
						pressed = true
				var mate2: Variant = _open_mate(P, k, bp, atk)
				if mate2 != null and (pressed or _rng.randf() < 0.3):
					# pas: arkadaşın biraz önüne
					var mp2: Vector3 = (mate2["m"] as Node3D).global_position + Vector3(atk * 1.2, 0, 0)
					var pd2: = Vector3(mp2.x - bp.x, 0, mp2.z - bp.z)
					vel = pd2.normalized() * clampf(pd2.length() * 1.15, 4.0, 10.0)
					if _rng.randf() < 0.2:
						_say(mate2["m"], "Bana!")
				else:
					# sürme: rakip kaleye kısa vuruş, önünde rakip varsa yana çal
					var dir: = Vector3(opp_goal.x - bp.x, 0, opp_goal.z - bp.z).normalized()
					if pressed:
						dir = dir.rotated(Vector3.UP, _rng.randf_range(0.6, 1.0) * (1.0 if _rng.randf() < 0.5 else -1.0))
					vel = dir * _rng.randf_range(3.2, 4.6)
			P["kick_cd"] = 0.3
		k["say_t"] = float(k["say_t"]) - delta
		if float(k["say_t"]) <= 0.0:
			k["say_t"] = _rng.randf_range(10.0, 25.0)
			if hm.global_position.distance_to(pp) < 15.0:
				_say(hm, ["Pas ver!", "Bana at!", "Abi topu atar mısın?", "Kaleci elle tutamaz!", "Son gol kazanır!", "Annem çağırıyor, 5 dakika daha!"][_rng.randi() % 6])
	P["vel"] = vel
	_tick_side(P, delta, bp, pp)

func k_has_pace(P: Dictionary) -> bool:
	return P["kids"].is_empty() or (P["kids"][0] as Dictionary).has("pace")

## önü boş, ileride ve 3-14 m uzaklıktaki takım arkadaşı
func _open_mate(P: Dictionary, me: Dictionary, bp: Vector3, atk: float) -> Variant:
	var bestm: Variant = null
	var bs: = -INF
	for m in P["kids"]:
		if m == me or m["team"] != me["team"] or m["role"] == "kaleci":
			continue
		var mp: Vector3 = (m["m"] as Node3D).global_position
		var d: = Vector3(mp.x - bp.x, 0, mp.z - bp.z).length()
		if d < 3.0 or d > 14.0:
			continue
		var free: = INF
		for o in P["kids"]:
			if o["team"] != me["team"]:
				free = minf(free, (o["m"] as Node3D).global_position.distance_to(mp))
		var sc: float = (mp.x - bp.x) * atk * 0.6 + minf(free, 5.0) - d * 0.15
		if sc > bs:
			bs = sc
			bestm = m
	return bestm

## tribün ve antrenörler
func _tick_side(P: Dictionary, delta: float, bp: Vector3, pp: Vector3) -> void:
	var c: Vector3 = P["center"]
	for f in P["fans"]:
		var hm: HumanModel = f["m"]
		var st: Vector3 = f["seat"]
		if hm.pose == "":
			hm.set_pose("sit")
		# ayağa kalkıp sevinirken kök oturak yüzeyine çıkar, otururken 0.46 aşağı
		hm.global_position.y = st.y if hm.pose == "hands_up" else st.y - 0.46
		f["cheer_t"] = float(f["cheer_t"]) - delta
		if float(f["cheer_t"]) <= 0.0:
			f["cheer_t"] = _rng.randf_range(8.0, 22.0)
			if _rng.randf() < 0.5:
				hm.set_pose("hands_up", 1.2)
			if hm.global_position.distance_to(pp) < 25.0 and _rng.randf() < 0.45:
				_say(hm, (["Hadi aslanım!", "Koş koş!", "Hakem nerede?", "Şut çek!", "Ver şunu!"] if not f["kid"] else ["Abi gol at!", "Ben de oynayabilir miyim?", "Hadi kırmızı!", "Mavi kazanır!"])[_rng.randi() % (5 if not f["kid"] else 4)])
		hm.look_at_point(bp + Vector3(0, 0.3, 0))
		hm.animate(0.0, delta)
	for co in P["coaches"]:
		var hm2: HumanModel = co["m"]
		var team: int = co["team"]
		# kendi yarısında kenar çizgisi boyunca topu takip eder
		var Lh: float = float(P["L"])
		var lo: float = c.x - Lh * 0.4 if team == 0 else c.x + Lh * 0.05
		var hi: float = c.x - Lh * 0.05 if team == 0 else c.x + Lh * 0.4
		var tx: = clampf(bp.x, lo, hi)
		var tgt: = Vector3(tx, c.y + 0.13, c.z + float(P["W"]) * 0.5 + 0.9)
		co["spd"] = _move_kid(hm2, tgt, 1.6, co["spd"], delta)
		if float(co["spd"]) < 0.2:
			hm2.rotation.y = lerp_angle(hm2.rotation.y, atan2(bp.x - hm2.global_position.x, bp.z - hm2.global_position.z), minf(1.0, delta * 4.0))
		co["say_t"] = float(co["say_t"]) - delta
		if float(co["say_t"]) <= 0.0:
			co["say_t"] = _rng.randf_range(6.0, 14.0)
			hm2.set_pose(["point", "whistle", "talk"][_rng.randi() % 3], 1.2)
			if hm2.global_position.distance_to(pp) < 25.0:
				_say(hm2, ["Pas ver, tek başına olmaz!", "Savunmaya dön!", "Boş adamı gör!", "Aferin, böyle devam!", "Kaleci, çık topa!", "Geniş açılın!"][_rng.randi() % 6])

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
