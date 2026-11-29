class_name KidsPlay
extends Node
## v0.27.4: Mahalle çocukları.
##  * Halı sahalarda (world meta "kid_pitches") iki takım 4'er çocuk top oynar: kaleci kalesinde,
##    topa en yakın oyuncu topa koşar ve rakip kaleye vurur, diğerleri topun gerisinde pozisyon alır.
##    Gol olunca sevinirler, skor tabelası güncellenir, top ortaya gelir. Oyuncu da topa vurabilir.
##  * Parklarda (world meta "kid_parks") ikişer-üçer çocuk koşturur, kovalamaca oynar.
##  * Gündüz (08:00–20:00) dışarıdalar; oyuncu uzaktayken hiç işlem yapılmaz ve gizlenirler.
##  * v0.63.0: maç günde bir kez, 10:00–12:00. 09:30'dan itibaren çocuklar, antrenörler ve seyirciler
##    evlerinden (yaya ağı üzerinden) yürüyerek gelir; 12:00'de son düdük, herkes yürüyerek evine dağılır.
##    Konumlar saatten hesaplanır: oyuncu geç gelse de herkes olması gereken yerde olur.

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
	var P: = {"center": c, "L": L, "W": float(pd["W"]), "goals": pd["goals"], "kids": [], "vel": Vector3.ZERO, "score": [0, 0], "cele_t": 0.0, "kick_cd": 0.0, "active": false,
		"gate": pd.get("gate", c + Vector3(0, 0, float(pd["W"]) * 0.5 + 2.7)), "stand": pd.get("stand", {}), "phase": "", "day": -1, "paths_ok": false,
		"club": int(pd.get("club", _pitches.size())), "saha": str(pd.get("saha", "ana")), "sess": {}, "skey": "", "sday": -1, "slist": [], "ta": T_ARRIVE, "tk": T_KICK, "te": T_END, "tg": T_GONE}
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
		if team == 0:
			# v0.78.0: baş antrenörle konuşulur (kulüp programı, fikstür, sonuçlar)
			P["coach_ia"] = Interactable.create(ch, Vector3(0, 1.0, 0), 2.2, "Hocayla konuş", "kulup", _pitches.size())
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
	if pd.has("board"):
		# v0.78.0: yazı Blender'da modellenen skor tabelasının ekranında
		lb.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		lb.font_size = 40
		lb.pixel_size = 0.0045
		lb.global_position = pd["board"]
		lb.rotation.y = - PI * 0.5
		lb.visibility_range_end = 70.0
		lb.no_depth_test = false
	P["label"] = lb
	# antrenman konileri (slalom istasyonu) — yalnız antrenmanda görünür
	P["cones"] = []
	var cm: ArrayMesh = ShopInteriors.glb_mesh("res://assets/models/kulup/koni.glb")
	if cm != null:
		for lane in [-1.0, 1.0]:
			var x: = - L * 0.3
			while x <= L * 0.3 + 0.01:
				var cmi: = MeshInstance3D.new()
				cmi.mesh = cm
				main.add_child(cmi)
				cmi.global_position = c + Vector3(x, 0.13, lane * float(pd["W"]) * 0.22)
				cmi.visible = false
				P["cones"].append(cmi)
				x += 2.0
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

## v0.63.0: günlük program — 09:30 gelme, 10:00–12:00 maç, 12:00–12:45 evlere dağılma
const T_ARRIVE: = 9.5
const T_KICK: = 10.0
const T_END: = 12.0
const T_GONE: = 12.75

func _match_time() -> bool:
	return Game.day_time >= T_KICK and Game.day_time < T_END

func _phase(t: float) -> String:
	if t < T_ARRIVE or t >= T_GONE:
		return "off"
	if t < T_KICK:
		return "arrive"
	if t < T_END:
		return "match"
	return "leave"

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

func _update_score(P: Dictionary) -> void:
	var sn: Dictionary = P.get("sess", {})
	var nm: Array = P.get("names", ["KIRMIZI", "MAVİ"])
	if str(sn.get("tur", "")) in ["antrenman", "secme"]:
		(P["label"] as Label3D).text = "%s\nÇİFT KALE  %d - %d" % [str(sn.get("baslik", "")), P["score"][0], P["score"][1]]
	elif sn.is_empty():
		(P["label"] as Label3D).text = "KIRMIZI  %d - %d  MAVİ" % [P["score"][0], P["score"][1]]
	else:
		(P["label"] as Label3D).text = "%s %s\n%s  %d - %d  %s" % [str(sn.get("grup", "")), "DERBİ" if sn.get("tur") == "derbi" else ("ŞENLİK" if sn.get("tur") == "senlik" else "LİG"), nm[0], P["score"][0], P["score"][1], nm[1]]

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
	var t: float = Game.day_time
	_vis_t -= delta
	if _vis_t <= 0.0:
		_vis_t = 1.0
		for K in _parks:
			var rc: Rect2 = K["rect"]
			var on2: bool = day and Vector3(rc.get_center().x, 0, rc.get_center().y).distance_to(pp) < ACTIVE_RANGE + 30.0
			if on2 != K["active"]:
				K["active"] = on2
				_set_vis(K["kids"], on2)
	delta = minf(delta, 0.05)
	for P in _pitches:
		var near: bool = (P["center"] as Vector3).distance_to(pp) < ACTIVE_RANGE + 40.0
		var ph: = _session_phase(P, t) if near else "off"
		_pitch_phase(P, ph, t, delta, pp)
	for K in _parks:
		if K["active"]:
			_tick_park(K, delta)

## tüm saha kalabalığı (çocuklar, antrenörler, seyirciler)
func _crowd(P: Dictionary) -> Array:
	return P["kids"] + P["coaches"] + P["fans"]

func _pitch_phase(P: Dictionary, ph: String, t: float, delta: float, pp: Vector3) -> void:
	var prev: String = P["phase"]
	P["phase"] = ph
	if ph == "off":
		if prev != "off":
			_set_vis(_crowd(P), false)
			(P["ball"] as Node3D).visible = false
			(P["label"] as Node3D).visible = false
			P["active"] = false
		return
	_ensure_paths(P)
	var ball: Node3D = P["ball"]
	var lb: Label3D = P["label"]
	lb.visible = true
	if int(P["day"]) != Game.day:
		P["day"] = Game.day
		P["score"] = [0, 0]
	match ph:
		"arrive":
			ball.visible = true
			ball.global_position = (P["center"] as Vector3) + Vector3(0, 0.24, 0)
			var sn: Dictionary = P["sess"]
			lb.text = "%s\n%s'DA BAŞLIYOR" % [str(sn.get("baslik", "")), FootballClubs.fmt_t(float(P["tk"]))]
			var cere: bool = str(sn.get("tur", "")) in ["mac", "derbi", "senlik"] and t >= float(P["tk"]) - 0.08
			if cere:
				lb.text = "%s\nEV SAHİBİ KONUĞUNU KARŞILIYOR" % str(sn.get("baslik", ""))
			for e in _crowd(P):
				if e.get("off", false):
					(e["m"] as Node3D).visible = false
					continue
				if cere and e.has("role"):
					_lineup(P, e, delta)
					continue
				_walk_actor(e, e["in"], float(P["ta"]) + float(e["dt"]) * 0.6, float(P["tk"]) - 0.02, t, delta, true)
		"match":
			if prev != "match":
				_kickoff(P, prev == "arrive")
			P["active"] = true
			if str((P["sess"] as Dictionary).get("tur", "")) in ["antrenman", "secme"]:
				_tick_training(P, delta, pp, t)
			else:
				_tick_pitch(P, delta, pp)
		"leave":
			if prev == "match":
				_final_whistle(P, true)
			elif prev != "leave":
				_final_whistle(P, false)
			ball.visible = false
			for c2 in P["cones"]:
				(c2 as Node3D).visible = false
			for e in _crowd(P):
				if e.get("off", false):
					(e["m"] as Node3D).visible = false
					continue
				_walk_actor(e, e["out"], float(P["te"]) + 0.02 + float(e["dt"]) * 0.4, float(P["tg"]) - 0.02, t, delta, false)

## maç başlıyor: herkes yerine (oyuncu sonradan geldiyse de)
func _kickoff(P: Dictionary, watched: bool) -> void:
	var sc: Array = P["score"]
	var keep: = [int(sc[0]), int(sc[1])]
	_reset_pitch(P)
	P["score"] = keep
	_update_score(P)
	_set_vis(_crowd(P), true)
	for f in P["fans"]:
		if f.get("off", false):
			(f["m"] as Node3D).visible = false
	(P["ball"] as Node3D).visible = true
	P["drill"] = ""
	if watched:
		Sfx.play("whistle", -6.0)
		if str((P["sess"] as Dictionary).get("tur", "")) == "derbi":
			for f in P["fans"]:
				if not f.get("off", false) and _rng.randf() < 0.4:
					(f["m"] as HumanModel).set_pose("hands_up", 2.0)

## 12:00 son düdük: skor tabelası, kazananlar sevinir, sonra eve dönüş
func _final_whistle(P: Dictionary, watched: bool) -> void:
	var sc: Array = P["score"]
	var nm: Array = P.get("names", ["KIRMIZI", "MAVİ"])
	var training: bool = str((P["sess"] as Dictionary).get("tur", "")) in ["antrenman", "secme"]
	var res: = "BERABERE" if sc[0] == sc[1] else ("%s KAZANDI" % nm[0] if sc[0] > sc[1] else "%s KAZANDI" % nm[1])
	if training:
		(P["label"] as Label3D).text = "%s\nANTRENMAN BİTTİ" % str((P["sess"] as Dictionary).get("baslik", ""))
	else:
		(P["label"] as Label3D).text = "MAÇ BİTTİ  %s %d - %d %s\n%s" % [nm[0], sc[0], sc[1], nm[1], res]
	if not watched:
		return
	Sfx.play("whistle", -4.0)
	var win: = -1 if sc[0] == sc[1] else (0 if sc[0] > sc[1] else 1)
	for k in P["kids"]:
		if int(k["team"]) == win and _rng.randf() < 0.5:
			_say(k["m"], ["Kazandıııık!", "Şampiyon biziz!", "Yarın rövanş!"][_rng.randi() % 3])
		elif win >= 0 and _rng.randf() < 0.3:
			_say(k["m"], ["Yarın görürsünüz!", "Hakem yedi bizi!", "Annem çağırıyor, eve gidiyorum."][_rng.randi() % 3])

## yürüyüş: yolu [t0, t1] aralığında tamamlar; bitince (gelişte) yerinde durur, (dönüşte) evine girip kaybolur
func _walk_actor(e: Dictionary, path: Array, t0: float, t1: float, t: float, delta: float, arriving: bool) -> void:
	var hm: HumanModel = e["m"]
	if t < t0:
		# henüz yola çıkmadı: gelişte evde (görünmez), dönüşte yerinde
		hm.visible = not arriving
		if not arriving:
			_hold_spot(e, hm, delta)
		return
	var L: float = e.get("L_in" if arriving else "L_out", -1.0)
	if L < 0.0:
		L = SchoolLife._path_len(path)
		e["L_in" if arriving else "L_out"] = L
	var win: = (t1 - t0) * Settings.day_length_sec() / 24.0
	var v: = maxf(1.3 if e.has("seat") else 1.45, L / maxf(0.1, win * 0.9))
	var s: = (t - t0) * Settings.day_length_sec() / 24.0 * v
	var r: Array = SchoolLife._along(path, s)
	if r[2]:
		if arriving:
			hm.visible = true
			_hold_spot(e, hm, delta)
		else:
			hm.visible = false
		return
	hm.visible = true
	if hm.pose == "sit":
		hm.set_pose("")
	var d: Vector3 = r[1]
	hm.global_position = r[0]
	if Vector2(d.x, d.z).length() > 0.01:
		hm.rotation.y = lerp_angle(hm.rotation.y, atan2(d.x, d.z), minf(1.0, delta * 8.0))
	hm.animate(v, delta)

## gelmiş biri yerinde: seyirci oturur, çocuklar ve antrenörler sahaya bakarak bekler
func _hold_spot(e: Dictionary, hm: HumanModel, delta: float) -> void:
	if e.has("seat"):
		var st: Vector3 = e["seat"]
		if hm.pose != "sit" and hm.pose != "hands_up":
			hm.set_pose("sit")
		hm.global_position = st - Vector3(0, 0.46, 0)
		hm.rotation.y = 0.0
	else:
		hm.global_position = e["spot"]
		var to: Vector3 = (e["face"] as Vector3) - hm.global_position
		hm.rotation.y = lerp_angle(hm.rotation.y, atan2(to.x, to.z), minf(1.0, delta * 5.0))
	hm.animate(0.0, delta)

## herkese bir ev (yaya ağında, sahadan 25–90 m uzakta) ve sahaya gidiş/dönüş yolu
func _ensure_paths(P: Dictionary) -> void:
	if P["paths_ok"]:
		return
	P["paths_ok"] = true
	var c: Vector3 = P["center"]
	var gate: Vector3 = P["gate"]
	var nav: PedNav = main.get("pednav")
	var homes: Array = []
	if nav != null:
		for i in 60:
			var hp: Vector3 = nav.random_point()
			var dd: = Vector2(hp.x - c.x, hp.z - c.z).length()
			if dd > 25.0 and dd < 95.0:
				homes.append(hp)
	var st: Dictionary = P["stand"]
	var i: = 0
	for e in _crowd(P):
		var home: Vector3 = homes[(i * 7 + 3) % homes.size()] if not homes.is_empty() else gate + Vector3(_rng.randf_range(-20, 20), 0, 25.0)
		home += Vector3(_rng.randf_range(-1.5, 1.5), 0, _rng.randf_range(-1.5, 1.5))
		var street: Array = []
		var entry: Vector3
		var tail: Array = []
		if e.has("seat"):
			# seyirci: tribünün yakın ucundan basamaklara çıkar, sırasına oturur
			var seat: Vector3 = e["seat"]
			var sx: float = float(st.get("x", c.x))
			var half: float = float(st.get("len", 10.0)) * 0.5 + 0.9
			var side: = -1.0 if seat.x < sx else 1.0
			entry = Vector3(sx + side * half, c.y + 0.05, seat.z)
			tail = [entry, Vector3(sx + side * (half - 0.9), seat.y, seat.z), Vector3(seat.x, seat.y, seat.z)]
		else:
			var spot: Vector3
			if e.has("team") and e.has("role"):
				spot = c + (e["home"] as Vector3) + Vector3(0, 0.13, 0)
				e["face"] = c + Vector3(0, 0.13, 0)
			else:
				spot = c + Vector3(float(e["x"]), 0.13, float(P["W"]) * 0.5 + 0.9)
				e["face"] = c + Vector3(float(e["x"]), 0.13, 0)
			e["spot"] = spot
			entry = Vector3(gate.x, c.y + 0.1, gate.z)
			tail = [entry, Vector3(gate.x, c.y + 0.13, c.z + float(P["W"]) * 0.5 + 0.5), spot]
		if nav != null:
			for q in nav.path(home, entry):
				street.append(q)
		var pin: Array = [home] + street + tail
		var pout: Array = pin.duplicate()
		pout.reverse()
		e["in"] = pin
		e["out"] = pout
		e["dt"] = _rng.randf_range(0.0, 0.16)
		i += 1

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
	P["play_t"] = float(P.get("play_t", 0.0)) + delta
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
	var marked: Array = []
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
			# v0.63.0: her savunmacı ayrı bir rakibi tutar (eskiden ikisi aynı rakibi tutup yan yana duruyordu)
			var mark: Variant = null
			var md: = INF
			for o in P["kids"]:
				if o["team"] == team or o["role"] == "kaleci" or o == chaser[1 - team]:
					continue
				if marked.has(o):
					continue
				var od: float = (o["m"] as Node3D).global_position.distance_to(hm.global_position)
				if od < md:
					md = od
					mark = o
			if mark != null:
				marked.append(mark)
			if mark != null:
				var mp: Vector3 = (mark["m"] as Node3D).global_position
				tgt = mp.lerp(my_goal, 0.25)
			else:
				tgt = (c + (k["home"] as Vector3)).lerp(Vector3(bp.x, 0, bp.z), 0.3)
			mx = 3.4
		tgt.y = c.y + 0.13
		# v0.63.0: takım arkadaşlarıyla üst üste binmesinler — 1,4 m'den yakınsa birbirlerinden uzaklaşırlar
		if k != chaser[team]:
			for o in P["kids"]:
				if o == k or o["team"] != team:
					continue
				var op: Vector3 = (o["m"] as Node3D).global_position
				var away: = Vector3(tgt.x - op.x, 0, tgt.z - op.z)
				var dd: = away.length()
				if dd < 1.4:
					tgt += (away / dd if dd > 0.01 else Vector3(0, 0, 1.0 if (k["home"] as Vector3).z >= 0.0 else -1.0)) * (1.4 - dd)
			tgt.x = clampf(tgt.x, c.x - L * 0.5 + 0.4, c.x + L * 0.5 - 0.4)
			tgt.z = clampf(tgt.z, c.z - W * 0.5 + 0.3, c.z + W * 0.5 - 0.3)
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
		if f.get("off", false):
			continue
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
				var drill: String = str(P.get("drill", ""))
				if drill == "isinma":
					_say(hm2, ["Tempo! Dizler yukarı!", "Yan adım, sonra geri koşu!", "Nefes düzenli, konuşmayın!", "Bir tur daha!"][_rng.randi() % 4])
				elif drill == "slalom":
					_say(hm2, ["Koniye değme!", "Top ayağından uzaklaşmasın!", "Sağ ayak, sol ayak, sağ ayak!", "Sıradaki hazır olsun!"][_rng.randi() % 4])
				else:
					_say(hm2, ["Pas ver, tek başına olmaz!", "Savunmaya dön!", "Boş adamı gör!", "Aferin, böyle devam!", "Kaleci, çık topa!", "Geniş açılın!"][_rng.randi() % 6])

# ------------------------------------------------------------------ v0.78.0: kulüp programı
const T_PRE: = 0.25
const T_POST: = 0.25

## o anki oturum (antrenman / maç / derbi / seçme / şenlik) ve evresi: arrive, match (oturum), leave, off
func _session_phase(P: Dictionary, t: float) -> String:
	if int(P["sday"]) != Game.day:
		P["sday"] = Game.day
		P["slist"] = FootballClubs.sessions(int(P["club"]) % FootballClubs.CLUBS.size(), Game.day, str(P["saha"]))
	for sn in P["slist"]:
		var t0: float = sn["t0"]
		var t1: float = sn["t1"]
		if t >= t0 - T_PRE and t < t1 + T_POST:
			var key: = "%d_%s_%s" % [Game.day, sn["grup"], sn["tur"]]
			if key != str(P["skey"]):
				P["skey"] = key
				P["sess"] = sn
				P["ta"] = t0 - T_PRE
				P["tk"] = t0
				P["te"] = t1
				P["tg"] = t1 + T_POST
				P["score"] = [0, 0]
				_dress(P, sn)
			if t < t0:
				return "arrive"
			if t < t1:
				return "match"
			return "leave"
	return "off"

## oturuma göre formalar, yaş grubunun boyu, antrenörler ve tribündeki kalabalık
func _dress(P: Dictionary, sn: Dictionary) -> void:
	var g: String = sn["grup"]
	var body: Array = FootballClubs.GROUP_BODY[g]
	var ev: Dictionary = sn["ev"]
	var kn: Dictionary = sn["konuk"]
	var training: bool = str(sn["tur"]) in ["antrenman", "secme"]
	var i: = 0
	for k in P["kids"]:
		var team: int = k["team"]
		var kit: Array = ev["forma"] if team == 0 else kn["forma"]
		var top: Color = kit[0]
		var bot: Color = kit[1]
		if training and team == 1:
			top = Color(0.72, 0.95, 0.12)   # antrenman yeleği
			bot = (ev["forma"] as Array)[1]
		if k["role"] == "kaleci":
			top = Color(0.12, 0.12, 0.12) if team == 0 else Color(0.95, 0.55, 0.08)
			bot = Color(0.15, 0.15, 0.15)
		var child: bool = body[1]
		(k["m"] as HumanModel).apply_outfit({"top": top, "bottom": bot, "gender": "m", "hair": ["short", "fade", "buzz", "short"][i % 4],
			"height": float(body[0]) + float(i % 3) * 0.015, "child": child, "skinny": child, "build": 0.85 if child else 1.0 + float(i % 3) * 0.05,
			"stubble": not child and g == "A" and i % 2 == 0})
		i += 1
	var names: = [str(ev["hoca"]), "Yardımcı Antrenör" if training else str(kn["hoca"])]
	for co in P["coaches"]:
		var team2: int = co["team"]
		var col: Color = ((ev["forma"] as Array)[0] as Color).darkened(0.35) if (team2 == 0 or training) else ((kn["forma"] as Array)[0] as Color).darkened(0.35)
		(co["m"] as HumanModel).apply_outfit({"top": col, "style": "puffer"})
		co["name"] = names[team2]
	if P.has("coach_ia") and is_instance_valid(P["coach_ia"]):
		(P["coach_ia"] as Interactable).prompt = "Konuş: %s (%s)" % [names[0], ev["kisa"]]
	P["names"] = [str(ev["kisa"]), str(kn["kisa"])]
	# tribün: antrenmanda birkaç veli, seçmede aileler, maçta dolu, derbide tıklım tıklım
	var nf: int = {"antrenman": 3, "secme": 7, "mac": 99, "derbi": 99, "senlik": 99}.get(str(sn["tur"]), 99)
	var fi: = 0
	for f in P["fans"]:
		f["off"] = fi >= nf
		fi += 1
	_update_score(P)

## maç öncesi karşılama: iki takım orta çizgide yan yana dizilir, tribüne döner
func _lineup(P: Dictionary, e: Dictionary, delta: float) -> void:
	var c: Vector3 = P["center"]
	var team: int = e["team"]
	var q: = 0
	for k in P["kids"]:
		if k == e:
			break
		if k["team"] == team:
			q += 1
	var sgn: = -1.0 if team == 0 else 1.0
	var spot: = c + Vector3(sgn * (0.9 + q * 0.85), 0.13, 1.2)
	var hm: HumanModel = e["m"]
	hm.visible = true
	if hm.global_position.distance_to(spot) > 0.15:
		e["spd"] = _move_kid(hm, spot, 2.4, float(e.get("spd", 0.0)), delta)
	else:
		hm.rotation.y = lerp_angle(hm.rotation.y, PI, minf(1.0, delta * 4.0))
		hm.animate(0.0, delta)

## antrenman: ısınma koşusu → koni slalomu → çift kale maç (hoca kenarda talimat verir)
func _tick_training(P: Dictionary, delta: float, pp: Vector3, t: float) -> void:
	var f: = clampf((t - float(P["tk"])) / maxf(0.1, float(P["te"]) - float(P["tk"])), 0.0, 1.0)
	var drill: = "isinma" if f < 0.22 else ("slalom" if f < 0.5 else "oyun")
	var c: Vector3 = P["center"]
	var L: float = P["L"]
	var W: float = P["W"]
	var ball: Node3D = P["ball"]
	if drill != str(P.get("drill", "")):
		P["drill"] = drill
		P["play_t"] = 0.0
		for cn in P["cones"]:
			(cn as Node3D).visible = drill == "slalom"
		if drill == "oyun":
			ball.global_position = c + Vector3(0, 0.24, 0)
			P["vel"] = Vector3.ZERO
			P["score"] = [0, 0]
			_update_score(P)
		else:
			(P["label"] as Label3D).text = "%s\n%s" % [str((P["sess"] as Dictionary).get("baslik", "")), "ISINMA" if drill == "isinma" else "KONİ SLALOMU"]
		if main.player.global_position.distance_to(c) < 40.0:
			Sfx.play("whistle", -10.0)
	if drill == "oyun":
		_tick_pitch(P, delta, pp)
		return
	P["play_t"] = float(P.get("play_t", 0.0)) + delta
	var pt: float = P["play_t"]
	var kids: Array = P["kids"]
	if drill == "isinma":
		# sahanın çevresinde tek sıra koşu
		var hx: = L * 0.5 - 1.0
		var hz: = W * 0.5 - 1.0
		var per: = 4.0 * (hx + hz)
		for i in kids.size():
			var s: = fposmod(pt * 2.1 + float(i) * 1.5, per)
			var p: Vector3
			if s < 2.0 * hx:
				p = Vector3(-hx + s, 0, hz)
			elif s < 2.0 * hx + 2.0 * hz:
				p = Vector3(hx, 0, hz - (s - 2.0 * hx))
			elif s < 4.0 * hx + 2.0 * hz:
				p = Vector3(hx - (s - 2.0 * hx - 2.0 * hz), 0, -hz)
			else:
				p = Vector3(-hx, 0, -hz + (s - 4.0 * hx - 2.0 * hz))
			var k: Dictionary = kids[i]
			k["spd"] = _move_kid(k["m"], c + p + Vector3(0, 0.13, 0), 3.0, k["spd"], delta)
		ball.visible = false
	else:
		# iki sıra: her takım kendi koni şeridinde sırayla slalom yapar, dışarıdan başa döner
		ball.visible = false
		var qn: = [0, 0]
		for k in kids:
			var team: int = k["team"]
			var q: int = qn[team]
			qn[team] += 1
			var lane: = (-1.0 if team == 0 else 1.0) * W * 0.22
			var T: = 10.0
			var u: = fposmod(pt + q * T / 4.0, T) / T
			var p2: Vector3
			if u < 0.62:
				var x: = lerpf(- L * 0.34, L * 0.34, u / 0.62)
				p2 = Vector3(x, 0, lane + sin((x + L * 0.3) / 2.0 * PI) * 0.55)
			else:
				var x2: = lerpf(L * 0.34, - L * 0.34, (u - 0.62) / 0.38)
				p2 = Vector3(x2, 0, lane + signf(lane) * 1.7)
			k["spd"] = _move_kid(k["m"], c + p2 + Vector3(0, 0.13, 0), 3.6 if u < 0.62 else 2.6, k["spd"], delta)
	_tick_side(P, delta, (P["center"] as Vector3) + Vector3(0, 0.24, 0), pp)

## v0.78.0: baş antrenörle konuşma — kulüp programı, fikstür, geçen haftanın sonuçları
func club_talk(pi: int) -> void:
	if pi < 0 or pi >= _pitches.size():
		return
	var P: Dictionary = _pitches[pi]
	var ci: int = int(P["club"]) % FootballClubs.CLUBS.size()
	var club: Dictionary = FootballClubs.CLUBS[ci]
	var sn: Dictionary = P.get("sess", {})
	var who: String = str((P["coaches"][0] as Dictionary).get("name", club["hocalar"]["A"]))
	var hi: = "Hoş geldin. Burası %s; altyapıda U14'ten U18'e beş takım, bir de A takımımız var. Her grubun antrenman saati ayrı." % club["ad"]
	if not sn.is_empty() and str(sn.get("tur", "")) == "secme":
		hi = "Bugün seçme günü! Mahallenin çocukları denemeye geldi; yetenekli olanı U14'e alacağız."
	elif not sn.is_empty() and str(sn.get("tur", "")) in ["mac", "derbi"]:
		hi = "Maç günü evlat, kenardan izle ama sahaya girme. %s" % ("Derbi bu, tribün ayakta!" if sn.get("tur") == "derbi" else "Konuk takıma ayıp olmasın, karşılamayı düzgün yaptık.")
	main.hud.show_dialog(who, hi + "\n\n" + FootballClubs.program_text(ci, Game.day, str(P["saha"])), [
		["Kulübe forma bağışı yap — 300 ₺ (mahalle itibarı)", func():
			if int(Game.flags.get("kulup_bagis_%d" % ci, -1)) == Game.day / 7:
				main.hud.show_notify("Bu hafta zaten bağış yaptın. Eksik olma!")
				return
			if Game.spend(300, "%s forma bağışı" % club["kisa"]):
				Game.flags["kulup_bagis_%d" % ci] = Game.day / 7
				Game.change_rep(2, 0)
				main.hud.show_dialog(who, "Allah razı olsun! Çocuklar yeni formalarla sahaya çıkacak. Adın kulüp panosuna yazılacak.", [["Eyvallah hocam", Callable()]])],
		["Eyvallah hocam", Callable()]])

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
