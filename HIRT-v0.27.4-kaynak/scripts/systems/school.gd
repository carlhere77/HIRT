class_name SchoolLife
extends Node
## v0.60.0: Çınaraltı İlkokulu'nun günlük hayatı.
##  * Hafta içi 07:00'den itibaren 12 öğrenci (6 kız, 6 erkek) Ev Sokağı'ndaki evlerinden kaldırımdan
##    yürüyerek okula gelir, sınıfa girip sırasına oturur; iki öğretmen de gelir.
##  * 08:30–10:00, 10:45–12:30, 13:30–15:00 ders: öğretmen tahtanın önünde anlatır, tahtada dersin konusu
##    yazar, çocuklar cevap verir. Teneffüslerde bahçede halka olup oynarlar, kovalamaca yaparlar.
##  * 15:00'ten sonra evlerine dağılırlar.
##  * Konumlar saatten hesaplanır (uyuyup uyanınca da herkes olması gereken yerde olur).
##  * Kırtasiyeden alınan okul defteri / kurşun kalem öğrencilere verilebilir; ihtiyacı olana verince
##    daha çok sevinir. Kırtasiyeden okula hayır kolisi gönderilirse ertesi gün koli gelir, pankart asılır.

const STUDENTS: = [
	["Elif", true], ["Yusuf", false], ["Zeynep", true], ["Emir", false], ["Ayşe", true], ["Ömer", false],
	["Defne", true], ["Mert", false], ["Ecrin", true], ["Kerem", false], ["Nisa", true], ["Eymen", false]]
const TEACHERS: = [["Sevgi Öğretmen", true], ["Hüseyin Hoca", false]]
## kaldırımdaki evlerin önü (z=-50 yolunun iki yanı)
const HOMES: = [
	Vector3(-92.0, 0.1, -44.6), Vector3(-88.0, 0.1, -55.4), Vector3(-84.0, 0.1, -44.6), Vector3(-78.0, 0.1, -55.4),
	Vector3(-60.0, 0.1, -44.6), Vector3(-56.0, 0.1, -55.4), Vector3(-48.0, 0.1, -44.6), Vector3(-42.0, 0.1, -55.4),
	Vector3(-36.0, 0.1, -44.6), Vector3(-30.0, 0.1, -55.4), Vector3(-24.0, 0.1, -44.6), Vector3(-18.0, 0.1, -55.4)]
const SUBJECTS: = [
	["Türkçe", "Türkçe\nOkuma — Yazma\n«Ali, topu Ayşe'ye at.»",
		["Hadi bakalım, Zeynep okusun: «Ali, topu Ayşe'ye at.»", "Cümlenin sonuna ne koyuyoruz çocuklar?", "Defterlerinize üç satır güzel yazı yazın."],
		["Nokta öğretmenim!", "Ben okuyabilir miyim?", "Bitirdim öğretmenim!"]],
	["Matematik", "Matematik\n7 × 8 = 56\n9 × 6 = 54\n12 − 5 = ?",
		["Yedi kere sekiz kaç eder?", "On iki eksi beş? Parmak kaldırın!", "Çarpım tablosunu yarın sözlü soracağım."],
		["Elli altı!", "Yedi öğretmenim!", "Öğretmenim ben biliyorum!"]],
	["Hayat Bilgisi", "Hayat Bilgisi\nMevsimler:\nİlkbahar · Yaz · Sonbahar · Kış",
		["Şimdi hangi mevsimdeyiz bakalım?", "Sonbaharda yapraklar neden sararır?", "Komşularımıza nasıl davranmalıyız?"],
		["Sonbahar öğretmenim!", "Selam veririz!", "Yaşlılara yardım ederiz!"]],
	["Fen Bilimleri", "Fen Bilimleri\nSu döngüsü:\nBuharlaşma → Bulut → Yağmur",
		["Deniz suyu ısınınca ne olur?", "Bulutlar nereden gelir?", "Yarın deney yapacağız, unutmayın."],
		["Buharlaşır!", "Sudan öğretmenim!", "Oley, deney!"]],
	["Müzik", "Müzik\nDo · Re · Mi · Fa · Sol · La · Si",
		["Hep beraber: Do, re, mi...", "Ritim tutalım, alkışlayın!", "Gelecek hafta flüt getirin."],
		["Fa, sol, la, si!", "Tak, tak, tak!", "Benim flütüm var!"]],
]

## ders saatleri (oyun saati)
const T_COME: = 7.0
const T_L1: = 8.5
const B1: = [10.0, 10.75]
const B2: = [12.5, 13.5]
const T_END: = 15.0
const T_GONE: = 16.6
const CENTER: = Vector3(-112.0, 0, -52.0)
const ACTIVE_R: = 165.0

var main: Node
var M: Dictionary = {}
var kids: Array = []
var teachers: Array = []
var _rng: = RandomNumberGenerator.new()
var _active: = false
var _need_day: = -1
var _needs: Array = []
var _chat_t: = 6.0
var _lesson_shown: = ""
var _pi_t: = 0.0

func setup(m: Node) -> void:
	main = m
	if not main.world.has_meta("school"):
		return
	M = main.world.get_meta("school")
	_rng.seed = 6060
	for i in STUDENTS.size():
		var girl: bool = STUDENTS[i][1]
		var hm: = _spawn(_kid_look(i, girl))
		var bag: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(0.3, 0.36, 0.14)
		bag.mesh = bm
		bag.material_override = Tex.color_mat([Color(0.9, 0.25, 0.45), Color(0.2, 0.45, 0.85), Color(0.95, 0.65, 0.15), Color(0.3, 0.7, 0.4), Color(0.6, 0.3, 0.75), Color(0.85, 0.2, 0.2)][i % 6], 0.8)
		bag.position = Vector3(0, 0.78, -0.17)
		hm.add_child(bag)
		var ia: = Interactable.create(hm, Vector3(0, 0.8, 0), 1.3, "", "okul_ogrenci", i)
		var k: = {"m": hm, "ia": ia, "name": STUDENTS[i][0], "girl": girl, "bag": bag, "i": i, "segs": [], "last": Vector3.INF, "face_t": 0.0, "hop_t": 0.0, "pose": "", "is_kid": true}
		k["segs"] = _kid_plan(i)
		kids.append(k)
	for j in TEACHERS.size():
		var hm2: = _spawn(_teacher_look(j))
		var ia2: = Interactable.create(hm2, Vector3(0, 1.0, 0), 1.4, "", "okul_ogretmen", j)
		var tch: = {"m": hm2, "ia": ia2, "name": TEACHERS[j][0], "girl": TEACHERS[j][1], "i": j, "segs": _teacher_plan(j), "last": Vector3.INF, "face_t": 0.0, "hop_t": 0.0, "pose": "", "is_kid": false}
		teachers.append(tch)
	_set_all_visible(false)

func _spawn(look: Dictionary) -> HumanModel:
	var hm: = HumanModel.new()
	main.add_child(hm)
	hm.setup_appearance(look)
	hm.global_position = Vector3(-120, 0.1, -50)
	return hm

func _kid_look(i: int, girl: bool) -> Dictionary:
	var tops: = [Color(0.18, 0.32, 0.62), Color(0.2, 0.36, 0.66)]   # okul forması: lacivert
	return {"gender": "f" if girl else "m", "age": "genc", "style": "shirt", "top": tops[i % 2], "bottom": Color(0.22, 0.24, 0.3) if not girl else Color(0.3, 0.2, 0.32),
		"hair": ["long", "long", "short"][i % 3] if girl else ["short", "fade", "buzz", "short"][i % 4],
		"hair_col": [Color(0.1, 0.07, 0.05), Color(0.35, 0.22, 0.1), Color(0.05, 0.04, 0.03), Color(0.55, 0.38, 0.18)][i % 4],
		"height": 0.6 + float((i * 7) % 5) * 0.025, "build": 0.85, "child": true, "skinny": true,
		"shoe_col": [Color(0.9, 0.9, 0.9), Color(0.1, 0.1, 0.1), Color(0.85, 0.2, 0.25)][i % 3], "skin": People.SKINS[(i * 5 + 1) % People.SKINS.size()]}

func _teacher_look(j: int) -> Dictionary:
	if j == 0:
		return {"gender": "f", "age": "orta", "style": "coat", "top": Color(0.62, 0.22, 0.28), "bottom": Color(0.15, 0.15, 0.2), "hair": "long", "hair_col": Color(0.3, 0.18, 0.1), "build": 0.95, "skin": People.SKINS[2 % People.SKINS.size()]}
	return {"gender": "m", "age": "orta", "style": "suit", "top": Color(0.3, 0.34, 0.4), "bottom": Color(0.2, 0.22, 0.26), "hair": "short", "hair_col": Color(0.4, 0.38, 0.36), "stubble": true, "build": 1.1, "skin": People.SKINS[4 % People.SKINS.size()]}

# ------------------------------------------------------------------ plan: zaman dilimleri
## segment: {t0, t1, k:"walk"/"stay"/"ring"/"pace", ...}
func _seat_path(i: int) -> Array:
	var st: Dictionary = (M["seats"] as Array)[i]
	var sp: Vector3 = st["pos"]
	var ax: float = st["aisle"]
	var cd: Vector3 = M["class_door"]
	return [M["door_out"], M["door_in"], M["hall"], cd, Vector3(ax, 0.08, cd.z - 0.8), Vector3(ax, 0.08, sp.z), sp]

func _kid_plan(i: int) -> Array:
	var home: Vector3 = HOMES[i]
	var gz: float = clampf(home.z, -53.0, -47.0) * 0.4 + (-50.0) * 0.6
	var street: Array = [home, Vector3(-97.0, 0.1, home.z), Vector3(-101.2, 0.1, gz), Vector3(-104.6, 0.07, gz), Vector3(-116.0, 0.07, -52.0 - 2.0 + float(i % 5))]
	var seat_path: = _seat_path(i)
	var come: Array = street + seat_path
	var go: Array = come.duplicate()
	go.reverse()
	var sp: Vector3 = (M["seats"] as Array)[i]["pos"]
	var segs: Array = []
	var dep: = T_COME + float(i) * 0.06
	segs.append({"t0": dep, "t1": T_L1 - 0.05, "k": "walk", "path": come, "end_yaw": PI, "end_pose": "sit"})
	segs.append({"t0": T_L1 - 0.05, "t1": B1[0], "k": "stay", "pos": sp, "yaw": PI, "pose": "sit"})
	for b in [B1, B2]:
		var b0: float = b[0]
		var b1: float = b[1]
		var bl: = b1 - b0
		var ring: Vector3 = (M["ring"] as Array)[i % 2]
		var rad: = 2.4 if i % 2 == 0 else 4.2
		var a0: = float(i / 2) * TAU / 6.0
		var entry: = ring + Vector3(cos(a0), 0, sin(a0)) * rad
		var out_p: Array = seat_path.duplicate()
		out_p.reverse()
		out_p.append(Vector3(-118.0, 0.07, -55.0 + float(i % 4)))
		out_p.append(entry)
		var back_p: Array = out_p.duplicate()
		back_p.reverse()
		segs.append({"t0": b0, "t1": b0 + bl * 0.25, "k": "walk", "path": out_p, "base_v": 2.6})
		segs.append({"t0": b0 + bl * 0.25, "t1": b0 + bl * 0.75, "k": "ring", "c": ring, "r": rad, "a0": a0, "laps": 3 if i % 2 == 0 else 2, "dir": 1.0 if i % 2 == 0 else -1.0})
		segs.append({"t0": b0 + bl * 0.75, "t1": b1, "k": "walk", "path": back_p, "base_v": 2.2, "end_yaw": PI, "end_pose": "sit"})
		var nxt: float = B2[0] if b0 == B1[0] else T_END
		segs.append({"t0": b1, "t1": nxt, "k": "stay", "pos": sp, "yaw": PI, "pose": "sit"})
	var leave: = T_END + float(i) * 0.05
	if leave > T_END:
		segs.append({"t0": T_END, "t1": leave, "k": "stay", "pos": sp, "yaw": PI, "pose": "sit"})
	segs.append({"t0": leave, "t1": T_GONE, "k": "walk", "path": go})
	return segs

func _teacher_plan(j: int) -> Array:
	var segs: Array = []
	var street: Array = [Vector3(-46.0, 0.1, -44.6), Vector3(-97.0, 0.1, -44.6), Vector3(-101.2, 0.1, -48.6), Vector3(-104.6, 0.07, -48.6), Vector3(-118.0, 0.07, -54.0)]
	if j == 0:
		var teach: Vector3 = M["teach"]
		var to_class: Array = street + [M["door_out"], M["door_in"], M["hall"], M["class_door"], Vector3(-130.0, 0.08, -73.5), teach]
		var from_class: Array = to_class.duplicate()
		from_class.reverse()
		var duty: Vector3 = M["duty"]
		var to_duty: Array = [teach, Vector3(-130.0, 0.08, -73.5), M["class_door"], M["hall"], M["door_in"], M["door_out"], duty]
		var back: Array = to_duty.duplicate()
		back.reverse()
		segs.append({"t0": 7.3, "t1": T_L1 - 0.05, "k": "walk", "path": to_class, "end_yaw": 0.0})
		segs.append({"t0": T_L1 - 0.05, "t1": B1[0], "k": "pace", "c": teach, "yaw": 0.0})
		for b in [B1, B2]:
			var b0: float = b[0]
			var b1: float = b[1]
			segs.append({"t0": b0, "t1": b0 + (b1 - b0) * 0.2, "k": "walk", "path": to_duty, "end_yaw": PI * 0.5})
			segs.append({"t0": b0 + (b1 - b0) * 0.2, "t1": b1 - (b1 - b0) * 0.15, "k": "stay", "pos": duty, "yaw": PI * 0.5, "pose": ""})
			segs.append({"t0": b1 - (b1 - b0) * 0.15, "t1": b1, "k": "walk", "path": back, "end_yaw": 0.0, "base_v": 2.0})
			segs.append({"t0": b1, "t1": B2[0] if b0 == B1[0] else T_END + 0.2, "k": "pace", "c": teach, "yaw": 0.0})
		segs.append({"t0": T_END + 0.2, "t1": T_GONE, "k": "walk", "path": from_class})
	else:
		var gate_spot: = Vector3(-106.0, 0.07, -46.0)
		var seat: = Vector3(-137.5, 0.08, -44.75)
		var to_gate: Array = street.slice(0, 4) + [gate_spot]
		var to_room: Array = [gate_spot, Vector3(-118.0, 0.07, -54.0), M["door_out"], M["door_in"], M["hall"], M["room_door"], Vector3(-131.5, 0.08, -44.75), seat]
		var room_back: Array = to_room.duplicate()
		room_back.reverse()
		var court: Vector3 = M["court"]
		var to_court: Array = [seat, Vector3(-131.5, 0.08, -44.75), M["room_door"], M["hall"], M["door_in"], M["door_out"], court + Vector3(-6.0, 0, 0)]
		var court_back: Array = to_court.duplicate()
		court_back.reverse()
		segs.append({"t0": 6.85, "t1": 7.35, "k": "walk", "path": to_gate, "end_yaw": PI * 0.5})
		segs.append({"t0": 7.35, "t1": T_L1, "k": "stay", "pos": gate_spot, "yaw": PI * 0.5, "pose": ""})
		segs.append({"t0": T_L1, "t1": T_L1 + 0.3, "k": "walk", "path": to_room, "end_yaw": PI, "end_pose": "sit"})
		segs.append({"t0": T_L1 + 0.3, "t1": B1[0], "k": "stay", "pos": seat, "yaw": PI, "pose": "sit"})
		for b in [B1, B2]:
			var b0: float = b[0]
			var b1: float = b[1]
			segs.append({"t0": b0, "t1": b0 + (b1 - b0) * 0.2, "k": "walk", "path": to_court, "end_yaw": -PI * 0.5})
			segs.append({"t0": b0 + (b1 - b0) * 0.2, "t1": b1 - (b1 - b0) * 0.15, "k": "stay", "pos": court + Vector3(-6.0, 0, 0), "yaw": PI * 0.5, "pose": ""})
			segs.append({"t0": b1 - (b1 - b0) * 0.15, "t1": b1, "k": "walk", "path": court_back, "end_yaw": PI, "end_pose": "sit", "base_v": 2.0})
			segs.append({"t0": b1, "t1": B2[0] if b0 == B1[0] else T_END + 0.4, "k": "stay", "pos": seat, "yaw": PI, "pose": "sit"})
		var out_p: Array = room_back.slice(0, room_back.size() - 1) + [Vector3(-104.6, 0.07, -48.6), Vector3(-101.2, 0.1, -48.6), Vector3(-97.0, 0.1, -44.6), Vector3(-40.0, 0.1, -44.6)]
		segs.append({"t0": T_END + 0.4, "t1": T_GONE, "k": "walk", "path": out_p})
	return segs

# ------------------------------------------------------------------ zaman → konum
func _sph() -> float:
	return Settings.day_length_sec() / 24.0

func school_day() -> bool:
	return not (Game.day % 7 in [6, 0])

func in_lesson(t: float = -1.0) -> bool:
	if t < 0.0:
		t = Game.day_time
	return school_day() and ((t >= T_L1 and t < B1[0]) or (t >= B1[1] and t < B2[0]) or (t >= B2[1] and t < T_END))

func lesson_index(t: float) -> int:
	if t >= T_L1 and t < B1[0]:
		return 0
	if t >= B1[1] and t < B2[0]:
		return 1
	if t >= B2[1] and t < T_END:
		return 2
	return -1

func subject(t: float) -> Array:
	var li: = lesson_index(t)
	if li < 0:
		return []
	return SUBJECTS[(Game.day * 3 + li) % SUBJECTS.size()]

static func _path_len(p: Array) -> float:
	var L: = 0.0
	for n in range(1, p.size()):
		L += (p[n] as Vector3).distance_to(p[n - 1])
	return L

static func _along(p: Array, s: float) -> Array:
	for n in range(1, p.size()):
		var a: Vector3 = p[n - 1]
		var b: Vector3 = p[n]
		var l: = a.distance_to(b)
		if s <= l or n == p.size() - 1:
			var f: = clampf(s / maxf(l, 0.001), 0.0, 1.0)
			return [a.lerp(b, f), b - a, f >= 1.0 and n == p.size() - 1]
		s -= l
	return [p[p.size() - 1], Vector3.ZERO, true]

## {pos, yaw (NAN = hareket yönü), pose} ya da {} (görünmez)
func _eval(a: Dictionary, t: float) -> Dictionary:
	if not school_day():
		return {}
	for sg in a["segs"]:
		var t0: float = sg["t0"]
		var t1: float = sg["t1"]
		if t < t0 or t >= t1:
			continue
		match str(sg["k"]):
			"stay":
				return {"pos": sg["pos"], "yaw": sg["yaw"], "pose": sg["pose"]}
			"walk":
				var path: Array = sg["path"]
				var L: float = sg.get("L", -1.0)
				if L < 0.0:
					L = _path_len(path)
					sg["L"] = L
				var win: = (t1 - t0) * _sph()
				var v: = maxf(float(sg.get("base_v", 1.35 if a["is_kid"] else 1.3)), L / maxf(0.1, win * 0.9))
				var s: = (t - t0) * _sph() * v
				var r: Array = _along(path, s)
				if r[2]:
					return {"pos": r[0], "yaw": sg.get("end_yaw", NAN), "pose": sg.get("end_pose", "")}
				var d: Vector3 = r[1]
				return {"pos": r[0], "yaw": atan2(d.x, d.z) if d.length() > 0.01 else NAN, "pose": ""}
			"ring":
				var u: = (t - t0) / (t1 - t0)
				var ang: float = float(sg["a0"]) + TAU * float(sg["laps"]) * u * float(sg["dir"])
				var c: Vector3 = sg["c"]
				var rad: float = sg["r"]
				var p: = c + Vector3(cos(ang), 0, sin(ang)) * rad
				var tang: = Vector3(-sin(ang), 0, cos(ang)) * float(sg["dir"])
				return {"pos": p, "yaw": atan2(tang.x, tang.z), "pose": ""}
			"pace":
				var c2: Vector3 = sg["c"]
				var sec: = fmod((t - t0) * _sph(), 18.0)
				var x: = 0.0
				var moving: = false
				if sec < 6.0:
					x = -2.0
				elif sec < 9.0:
					x = lerpf(-2.0, 2.0, smoothstep(0.0, 1.0, (sec - 6.0) / 3.0))
					moving = true
				elif sec < 15.0:
					x = 2.0
				else:
					x = lerpf(2.0, -2.0, smoothstep(0.0, 1.0, (sec - 15.0) / 3.0))
					moving = true
				return {"pos": c2 + Vector3(x, 0, 0), "yaw": NAN if moving else float(sg["yaw"]), "pose": ""}
	return {}

# ------------------------------------------------------------------ her kare
func _process(delta: float) -> void:
	if main == null or M.is_empty() or main.player == null or not main.get("_started"):
		return
	var pp: Vector3 = main.player.global_position
	var near: bool = pp.distance_to(CENTER) < ACTIVE_R
	if not near:
		if _active:
			_active = false
			_set_all_visible(false)
		return
	_active = true
	var t: float = Game.day_time
	if _need_day != Game.day:
		_roll_needs()
	for a in kids + teachers:
		_tick_actor(a, t, delta, pp)
	_tick_board(t)
	_tick_chat(t, delta, pp)
	_pi_t -= delta
	if _pi_t <= 0.0:
		_pi_t = 0.5
		_refresh_prompts()

func _tick_actor(a: Dictionary, t: float, delta: float, pp: Vector3) -> void:
	var hm: HumanModel = a["m"]
	var e: = _eval(a, t)
	if e.is_empty():
		if hm.visible:
			hm.visible = false
			(a["ia"] as Interactable).enabled = false
			a["last"] = Vector3.INF
		return
	if not hm.visible:
		hm.visible = true
		(a["ia"] as Interactable).enabled = true
	var pos: Vector3 = e["pos"]
	var last: Vector3 = a["last"]
	var spd: = 0.0
	if last != Vector3.INF and delta > 0.0:
		var dv: = pos - last
		dv.y = 0.0
		spd = dv.length() / delta
		if spd > 9.0:
			spd = 0.0   # zaman atlaması (uyku vb.)
	a["last"] = pos
	var pose: String = e["pose"]
	if pose != a["pose"]:
		a["pose"] = pose
		hm.set_pose(pose)
		if a.has("bag"):
			(a["bag"] as Node3D).visible = pose != "sit"
	var hop: = 0.0
	if float(a["hop_t"]) > 0.0:
		a["hop_t"] = float(a["hop_t"]) - delta
		hop = absf(sin(float(a["hop_t"]) * 9.0)) * 0.22
	hm.global_position = pos + Vector3(0, hop, 0)
	var yaw: float = e["yaw"]
	if float(a["face_t"]) > 0.0:
		a["face_t"] = float(a["face_t"]) - delta
		var d: = pp - pos
		yaw = atan2(d.x, d.z)
	if not is_nan(yaw):
		hm.rotation.y = lerp_angle(hm.rotation.y, yaw, minf(1.0, delta * 8.0))
	if pose == "sit":
		hm.animate(0.0, delta)
	else:
		hm.animate(minf(spd, 4.0), delta)

func _set_all_visible(on: bool) -> void:
	for a in kids + teachers:
		(a["m"] as Node3D).visible = on
		(a["ia"] as Interactable).enabled = on
		a["last"] = Vector3.INF

# ------------------------------------------------------------------ tahta, sınıf sohbeti
func _tick_board(t: float) -> void:
	var bl: Label3D = M.get("board")
	var txt: = ""
	var sj: = subject(t) if school_day() else []
	if not sj.is_empty():
		txt = str(sj[1])
	elif school_day() and t >= T_COME and t < T_END:
		txt = "Teneffüs!\nKoşmayın, düşersiniz."
	else:
		txt = "Çınaraltı İlkokulu\n2-A Sınıfı"
	if txt != _lesson_shown and bl != null and is_instance_valid(bl):
		_lesson_shown = txt
		bl.text = TranslationServer.translate(txt)
	var ban: Node3D = M.get("banner")
	if ban != null and is_instance_valid(ban):
		ban.visible = int(Game.flags.get("okul_bagis", 0)) > 0 and Game.day > int(Game.flags.get("okul_bagis_gun", 999999)) and Game.day <= int(Game.flags.get("okul_bagis_bitis", -1)) + 7

func _tick_chat(t: float, delta: float, pp: Vector3) -> void:
	_chat_t -= delta
	if _chat_t > 0.0:
		return
	_chat_t = _rng.randf_range(7.0, 12.0)
	if teachers.is_empty():
		return
	var tch: Dictionary = teachers[0]
	var tm: HumanModel = tch["m"]
	if in_lesson(t) and tm.visible and tm.global_position.distance_to(pp) < 22.0:
		var sj: = subject(t)
		_say(tm, (sj[2] as Array).pick_random())
		var kid: Dictionary = kids.pick_random()
		var km: HumanModel = kid["m"]
		if km.visible:
			var ans: String = (sj[3] as Array).pick_random()
			get_tree().create_timer(2.2).timeout.connect(func():
				if is_instance_valid(km) and km.visible:
					_say(km, ans))
	elif not in_lesson(t):
		var cands: Array = kids.filter(func(k): return (k["m"] as Node3D).visible and (k["m"] as Node3D).global_position.distance_to(pp) < 18.0)
		if not cands.is_empty():
			var k2: Dictionary = cands.pick_random()
			var lines: = ["Ebe sensin!", "Halka olalım!", "Yağ satarım, bal satarım!", "Benim sıram!", "Teneffüs bitmesin!", "Öğretmenim zil çaldı mı?"] if school_day() and t >= B1[0] and t < T_END else ["Geç kalıyoruz, koş!", "Ödevini yaptın mı?", "Annem simit aldı, yarısı senin.", "Yarın beden dersi var!"]
			_say(k2["m"], lines.pick_random())

func _say(hm: HumanModel, text: String) -> void:
	var lb: = Label3D.new()
	lb.text = TranslationServer.translate(text)
	lb.font_size = 36
	lb.outline_size = 8
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.visibility_range_end = 26.0
	lb.no_depth_test = false   # v0.60.1: duvarın arkasından görünmesin
	hm.add_child(lb)
	lb.position = Vector3(0, 1.6, 0)
	hm.talk(1.5)
	var tw: = lb.create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(lb, "modulate:a", 0.0, 0.4)
	tw.tween_callback(lb.queue_free)

# ------------------------------------------------------------------ ihtiyaçlar ve etkileşim
func _roll_needs() -> void:
	_need_day = Game.day
	_needs.clear()
	var r: = RandomNumberGenerator.new()
	r.seed = Game.day * 7919 + 13
	for i in kids.size():
		_needs.append(["", "", "okul_defteri", "kursun_kalem"][r.randi() % 4])
	if donation_active():
		for i in _needs.size():
			_needs[i] = ""

func donation_active() -> bool:
	return Game.day > int(Game.flags.get("okul_bagis_gun", 999999)) and Game.day <= int(Game.flags.get("okul_bagis_bitis", -1))

func need_of(i: int) -> String:
	if _need_day != Game.day:
		_roll_needs()
	if int(Game.flags.get("okul_ver_%d" % i, -1)) == Game.day:
		return ""
	return _needs[i] if i < _needs.size() else ""

func _refresh_prompts() -> void:
	for k in kids:
		var nd: = need_of(int(k["i"]))
		var p: String = TranslationServer.translate("%s ile konuş") % k["name"]
		if nd == "okul_defteri":
			p += TranslationServer.translate(" (defteri bitmiş)")
		elif nd == "kursun_kalem":
			p += TranslationServer.translate(" (kalemi yok)")
		(k["ia"] as Interactable).prompt = p
	for tch in teachers:
		(tch["ia"] as Interactable).prompt = TranslationServer.translate("%s ile konuş") % tch["name"]

func talk_student(i: int) -> void:
	if i < 0 or i >= kids.size():
		return
	var k: Dictionary = kids[i]
	k["face_t"] = 5.0
	var nm: String = k["name"]
	var title: = TranslationServer.translate("%s (2-A)") % nm
	var nd: = need_of(i)
	var text: = ""
	if in_lesson():
		text = ["Şşş abi, ders var! Öğretmenim bakıyor...", "Abi sonra konuşalım, öğretmenim kızar!", "Teneffüste gel abi, şimdi yazı yazıyoruz."].pick_random()
	elif donation_active():
		text = ["Abi duydun mu? Biri okula koli göndermiş! Herkese defter, kalem, boya geldi!", "Öğretmenim dedi ki mahallenin bir abisi göndermiş... Sen misin yoksa?", "Yeni defterime adımı en güzel yazımla yazdım, bak!"].pick_random()
	elif nd == "okul_defteri":
		text = ["Defterim bitti abi... Babam ay başında alırım dedi. Arka sayfalara yazıyorum.", "Öğretmenim ödevi deftere yaz dedi ama defterim kalmadı..."].pick_random()
	elif nd == "kursun_kalem":
		text = ["Kalemimi kaybettim abi, arkadaşımdan ödünç alıyorum. O da kızıyor.", "Kalemim o kadar kısaldı ki tutamıyorum artık, bak!"].pick_random()
	else:
		text = ["Abi teneffüste seksek oynuyoruz, sen de gel!", "Matematikten yüz aldım! Annem bana kek yapacak.", "Benim babam şoför. Senin baban ne iş yapıyor?", "Büyüyünce öğretmen olacağım!", "Hüseyin Hoca bugün çok kızdı, Mert camı kırdı.", "Abi sen o kırmızı arabanın sahibi misin?"].pick_random()
	var ch: Array = []
	var given_today: bool = int(Game.flags.get("okul_ver_%d" % i, -1)) == Game.day
	for id in ["okul_defteri", "kursun_kalem"]:
		if Game.has_item(id):
			var iid: String = id
			var lbl: String = TranslationServer.translate("%s ver") % TranslationServer.translate(str(Game.ITEMS[id]["ad"]))
			if nd == id:
				lbl += TranslationServer.translate(" (ihtiyacı var)")
			ch.append([lbl, func(): _give(i, iid, given_today), ProductArt.icon(iid)])
	ch.append(["Derslerin nasıl?", func():
		main.hud.show_dialog(title, ["İyi abi! Türkçede sesli okudum, öğretmenim aferin dedi.", "Matematik zor ama çalışıyorum. Çarpım tablosunu yediye kadar ezberledim!", "Hayat bilgisinde mevsimleri öğrendik. En çok kışı seviyorum, kar yağıyor!"].pick_random(), [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(title, text, ch)

func _give(i: int, id: String, given_today: bool) -> void:
	var k: Dictionary = kids[i]
	var title: = TranslationServer.translate("%s (2-A)") % str(k["name"])
	if given_today:
		main.hud.show_dialog(title, "Sağ ol abi, bugün bana verdin zaten! Başka arkadaşıma ver, onun da yok.", [])
		return
	if not Game.has_item(id):
		return
	var nd: = need_of(i)
	Game.remove_item(id)
	Game.flags["okul_ver_%d" % i] = Game.day
	Game.flags["okul_hediye_toplam"] = int(Game.flags.get("okul_hediye_toplam", 0)) + 1
	# günde en çok 6 itibar
	if int(Game.flags.get("okul_rep_gun", -1)) != Game.day:
		Game.flags["okul_rep_gun"] = Game.day
		Game.flags["okul_rep_n"] = 0
	var gain: = 2 if nd == id else 1
	var room: = maxi(0, 6 - int(Game.flags.get("okul_rep_n", 0)))
	gain = mini(gain, room)
	if gain > 0:
		Game.flags["okul_rep_n"] = int(Game.flags.get("okul_rep_n", 0)) + gain
		Game.change_rep(gain, 0)
	k["hop_t"] = 1.0
	k["face_t"] = 4.0
	var happy: String
	if nd == id:
		happy = ["Gerçekten mi?! Teşekkürler abi! Hemen adımı yazacağım!", "Oley! Yarın ödevimi bununla yapacağım! Allah razı olsun abi!", "Abi sen çok iyisin! Anneme söyleyeceğim!"].pick_random()
	else:
		happy = ["Teşekkürler abi! Yedek olur, kaybedersem kullanırım.", "Bunu sıra arkadaşıma da gösteririm, çok güzel!", "Sağ ol abi! Bunu saklayacağım."].pick_random()
	_say(k["m"], "♥ " + TranslationServer.translate("Teşekkürler abi!"))
	for o in kids:
		if o != k and (o["m"] as Node3D).visible and (o["m"] as Node3D).global_position.distance_to((k["m"] as Node3D).global_position) < 6.0 and _rng.randf() < 0.4:
			var om: HumanModel = o["m"]
			get_tree().create_timer(_rng.randf_range(0.6, 1.4)).timeout.connect(func():
				if is_instance_valid(om) and om.visible:
					_say(om, ["Bana da abi!", "Oley!", "Ne güzel!"].pick_random()))
	main.hud.show_dialog(title, happy, [])
	var tot: = int(Game.flags.get("okul_hediye_toplam", 0))
	if tot == 5 or tot == 15:
		main.hud.show_notify(TranslationServer.translate("Sevgi Öğretmen: \"Çocuklar size dua ediyor. Bu mahallede sizin gibi abiler oldukça bu okul ayakta kalır.\""))

func talk_teacher(j: int) -> void:
	if j < 0 or j >= teachers.size():
		return
	var tch: Dictionary = teachers[j]
	tch["face_t"] = 5.0
	var nm: String = tch["name"]
	var text: = ""
	if j == 0:
		if donation_active() or (int(Game.flags.get("okul_bagis_gun", -10)) == Game.day):
			text = "Kırtasiyeden gelen koliyi siz mi gönderdiniz? Çocuklar sabah açınca çığlık attılar... Bu okulda veli toplantısına gelen yok ama mahallenin delikanlısı kırtasiye gönderiyor. Allah razı olsun."
		elif in_lesson():
			text = "Ders işliyoruz evladım; teneffüste konuşalım. ...Yine de hoş geldin, ayakta kalma, arkaya geç."
		else:
			text = ["Bu sınıfta on iki çocuk var; yarısının babası işsiz. Defteri kalemi olmayana ben alıyorum ama maaş yetmiyor.", "Okulun önünde Çakalların çocukları sigara içiyor, çocuklar korkuyor. Kimse bir şey demiyor...", "Çocuklar seni tanıyor. 'O abi iyidir' diyorlar. Onlara iyi örnek ol, olur mu?"].pick_random()
	else:
		if not school_day() or Game.day_time < T_L1:
			text = "Günaydın! Ben her sabah kapıda dururum; çocuklar güvenle girsin diye. Geçen hafta kapının önünde motosikletle hız yapan çıktı, plakasını aldım."
		else:
			text = ["Beden dersinde basket oynatıyorum ama potanın filesi yırtık. Bütçe yok, ne yapacaksın.", "Bahçedeki çınarı benim dedem dikmiş. Okulun adı oradan gelir.", "Teneffüste koşmasınlar diyorum, dinleyen kim! Hepsi bir yerden düşüp geliyor."].pick_random()
	var ch: Array = []
	ch.append(["Çocukların neye ihtiyacı var?", func(): _needs_report(nm)])
	ch.append(["Okula nasıl yardım edebilirim?", func():
		main.hud.show_dialog(nm, "Kırtasiyeden okula koli gönderebilirsin; bir sınıflık ya da bütün okula. Bir de çocuklara tek tek defter, kalem verirsen... onların yüzündeki sevinci görürsün, o yeter.", [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(nm, text, ch)

func _needs_report(nm: String) -> void:
	if donation_active():
		main.hud.show_dialog(nm, "Şu an kimsenin eksiği yok, gelen koli herkese yetti. Çok sağ ol.", [])
		return
	var defter: Array = []
	var kalem: Array = []
	for i in kids.size():
		var nd: = need_of(i)
		if nd == "okul_defteri":
			defter.append(kids[i]["name"])
		elif nd == "kursun_kalem":
			kalem.append(kids[i]["name"])
	if defter.is_empty() and kalem.is_empty():
		main.hud.show_dialog(nm, "Bugün herkesin defteri kalemi tamam, şükür.", [])
		return
	var t: = ""
	if not defter.is_empty():
		t += TranslationServer.translate("Defteri bitenler: %s.") % ", ".join(defter)
	if not kalem.is_empty():
		t += ("\n" if t != "" else "") + TranslationServer.translate("Kalemi olmayanlar: %s.") % ", ".join(kalem)
	t += "\n" + TranslationServer.translate("Kırtasiyede okul defteri 15, kurşun kalem 8 lira.")
	main.hud.show_dialog(nm, t, [])
