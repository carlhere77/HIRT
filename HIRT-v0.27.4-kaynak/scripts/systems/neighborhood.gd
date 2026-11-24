class_name Neighborhood
extends Node
## v0.45.0: mahalle hayatı.
##  • Her NPC'nin her gün yeni bir ruh hali var (neşeli, yorgun, sinirli, hüzünlü...). Ruh hali yürüyüşünü,
##    lafını ve günlük planını etkiler.
##  • Bize bakış (düşmanca → hayran): selamlaşmalar, esnafın fiyatı, sohbetin tonu buna göre değişir.
##  • Mahalle sakinlerinin günlük yaşamı her gün farklı: arkadaş ziyareti, çarşı/pazar, kahve, Cuma namazı,
##    pazar günü işçilerin izni; yorgun olan erken eve döner, hüzünlü olan parka gider.
##  • Esnaf arası ilişkiler: dostluk, küslük, düşmanlık. Gün içinde iyilik (simit, çay götürme) ya da
##    atışma → kavga olur; oyuncu kavgayı ayırabilir, esnafa sorup aralarını bulabilir.

var main: Node
var rel: Dictionary = {}
var plan: Array = []
var ev: Dictionary = {}
var _tick: = 0.0
var _day: = -1
var _greet: Dictionary = {}
var _idle_t: = 6.0
var _marker: Node3D = null

const ESNAF: = ["hasan", "riza", "necati", "bayram", "nur", "kemal"]
## tezgâh arkasında çalışan esnafın dükkân kapısı (olayda dışarı çıkarlar, sonra yerlerine dönerler)
const DOOR: = {"hasan": "bakkal", "riza": "berber", "bayram": "carsi_firin", "nur": "giyim", "necati": "cay"}
var _ret: Array = []
## [a, b, başlangıç ilişkisi, sebep]
const SEED: = [
	["hasan", "bayram", -40.0, "ekmek fiyatı yüzünden"],
	["riza", "necati", 50.0, "çocukluk arkadaşı"],
	["nur", "riza", -25.0, "dükkân önüne konan askılık yüzünden"],
	["kemal", "necati", 30.0, "her akşam tavla oynarlar"],
	["hasan", "necati", 20.0, "eski komşu"],
	["bayram", "nur", 15.0, "aynı köyden"],
	["hasan", "kemal", -18.0, "ödenmeyen veresiye yüzünden"],
	["bayram", "kemal", 5.0, ""],
	["nur", "necati", 10.0, ""],
	["riza", "kemal", 15.0, ""],
	["hasan", "riza", 5.0, ""],
	["hasan", "nur", 0.0, ""],
	["bayram", "riza", -8.0, "eski bir futbol iddiası yüzünden"],
	["bayram", "necati", 10.0, ""],
	["nur", "kemal", -10.0, "park yeri yüzünden"],
]

const MOOD_SPEED: = {"neseli": 1.05, "huzurlu": 1.0, "keyifsiz": 0.92, "yorgun": 0.8, "endiseli": 1.08, "sinirli": 1.12, "huzunlu": 0.85, "heyecanli": 1.15}
const MOOD_LINES: = {
	"neseli": ["Ne güzel bir gün be!", "Bugün içimden şarkı söylemek geliyor.", "Keyfim yerinde, çaylar benden!"],
	"huzurlu": ["Şöyle sakin bir gün iyi geliyor.", "Hamdolsun, bugün her şey yolunda."],
	"keyifsiz": ["Of, hiç keyfim yok bugün...", "Bir şeyler ters gidiyor bugün."],
	"yorgun": ["Ayakta uyuyorum valla.", "Bu gece erken yatacağım.", "Belim tutuldu yine..."],
	"endiseli": ["Bu çeteler yüzünden gece sokağa çıkamaz olduk.", "Kira yine arttı, ne yapacağız?", "Çocuk okuldan dönmedi daha..."],
	"sinirli": ["Bugün kimse bana bulaşmasın!", "Sinirim tepemde, sorma.", "Bu ne trafik, bu ne gürültü!"],
	"huzunlu": ["Rahmetli babam olsa şimdi...", "Eski mahalle nerede, şimdiki nerede.", "İçim sıkılıyor biraz."],
	"heyecanli": ["Akşam maç var, kaçırmam!", "Bugün büyük gün!", "Yerimde duramıyorum!"],
}
const GREET: = {
	"dusman": ["Hıh.", "Yine mi sen...", "Uzak dur benden.", "Bakışına bak hele."],
	"soguk": ["...", "Hm.", "İyi günler. (soğuk)", "Ne bakıyorsun?"],
	"mesafeli": ["Merhaba.", "Kolay gelsin.", "Günaydın."],
	"sicak": ["Selamün aleyküm delikanlı!", "Hoş geldin evladım!", "Ooo, nasılsın?", "Çay içmeye bekleriz!"],
	"hayran": ["Mahallenin yüz akı geldi!", "Allah razı olsun senden evlat!", "Sen olmasan bu mahalle ne yapardı!", "Gel bir sarılayım sana!"],
}

func setup(m: Node) -> void:
	main = m
	rel = Game.flags.get("esnaf_rel", {}).duplicate()
	for s in SEED:
		var k: = key(s[0], s[1])
		if not rel.has(k):
			rel[k] = float(s[2])
	Game.flags["esnaf_rel"] = rel

static func key(a: String, b: String) -> String:
	return a + "|" + b if a < b else b + "|" + a

func get_rel(a: String, b: String) -> float:
	return float(rel.get(key(a, b), 0.0))

func add_rel(a: String, b: String, d: float) -> void:
	rel[key(a, b)] = clampf(get_rel(a, b) + d, -100.0, 100.0)
	Game.flags["esnaf_rel"] = rel

func reason(a: String, b: String) -> String:
	for s in SEED:
		if key(s[0], s[1]) == key(a, b):
			return str(s[3])
	return ""

func rel_label(r: float) -> String:
	if r > 40.0:
		return "can ciğer"
	if r > 15.0:
		return "arası iyi"
	if r > -15.0:
		return "normal"
	if r > -40.0:
		return "arası bozuk"
	return "düşman"

func _npc(id: String) -> NPC:
	return main.npc_by_id(id)

func _news(text: String, args: Array = []) -> void:
	var nl: Array = Game.flags.get("mahalle_haber", [])
	var plain: Array = []
	for x in args:
		plain.append(str(x))
	nl.append([Game.day, text, plain])
	while nl.size() > 6:
		nl.pop_front()
	Game.flags["mahalle_haber"] = nl

## Sohbet açılışı için son mahalle haberi (son 2 gün)
func recent_news() -> String:
	var nl: Array = Game.flags.get("mahalle_haber", [])
	for i in range(nl.size() - 1, -1, -1):
		if Game.day - int(nl[i][0]) <= 2:
			var args: Array = []
			for x in (nl[i][2] if nl[i].size() > 2 else []):
				args.append(tr(x))
			return tr(str(nl[i][1])) % args if not args.is_empty() else tr(str(nl[i][1]))
	return ""


# ---------------------------------------------------------------- günlük
func new_day() -> void:
	_day = Game.day
	for n in main.npcs:
		if not is_instance_valid(n) or n.is_crew or n.state == NPC.S.DEAD or n.no_mood():
			continue
		var rng: = RandomNumberGenerator.new()
		rng.seed = hash(n.npc_id + "|" + str(Game.day))
		n.ruh = _pick_mood(n, rng)
		if n.base_speed < 0.0:
			n.base_speed = n._speed
		n._speed = n.base_speed * float(MOOD_SPEED.get(n.ruh, 1.0))
		if _is_resident(n):
			if not n.has_meta("base_sched"):
				n.set_meta("base_sched", n.schedule.duplicate(true))
			n.schedule = _day_schedule(n, rng)
	_plan()

func _is_resident(n: NPC) -> bool:
	return (n.npc_id.begins_with("sakin_") or n.npc_id.begins_with("ssakin")) and n.story_action == "" and n.schedule.size() >= 2

func _pick_mood(n: NPC, rng: RandomNumberGenerator) -> String:
	var t: Dictionary = n.traits
	var wd: = (maxi(1, Game.day) - 1) % 7
	var w: = {
		"neseli": 0.4 + n.moral / 150.0 + t["sosyal"] * 0.4 + (0.3 if wd >= 5 else 0.0),
		"huzurlu": 0.3 + t["sabir"] * 0.7,
		"keyifsiz": 0.15 + (100.0 - n.moral) / 160.0,
		"yorgun": 0.15 + (0.45 if n.role in ["isci", "esnaf"] else 0.1) + (0.2 if wd == 4 else 0.0),
		"endiseli": 0.1 + n.korku / 70.0 + (0.35 if _gang_near(n) else 0.0),
		"sinirli": 0.08 + t["saldirganlik"] * 0.6 + n.ofke / 90.0,
		"huzunlu": 0.12 + (0.25 if n.role == "emekli" else 0.0),
		"heyecanli": 0.08 + (0.5 if n.role in ["genc", "ogrenci"] else 0.0) + (0.2 if wd == 5 else 0.0),
	}
	# oyuncunun yakın zamandaki iyiliği/kötülüğü
	var m: = n.strongest_memory()
	if not m.is_empty():
		if m["t"] in ["yardim", "borc_odedi"]:
			w["neseli"] += 0.6 * float(m["w"])
		elif m["t"] in ["tehdit", "gasp", "kavga", "nakavt"]:
			w["endiseli"] += 0.5 * float(m["w"])
			w["sinirli"] += 0.3 * float(m["w"])
	var tot: = 0.0
	for k in w:
		tot += float(w[k])
	var r: = rng.randf() * tot
	for k in w:
		r -= float(w[k])
		if r <= 0.0:
			return k
	return "huzurlu"

func _gang_near(n: NPC) -> bool:
	var z: String = Game.zone_at(n.home)
	return Game.zones.get(z, "") in ["cakal", "kartal"]

## Sakinin bugünkü programı: temel program ± sapma, haftanın günü, ruh hali ve 0–2 rastgele iş
func _day_schedule(n: NPC, rng: RandomNumberGenerator) -> Array:
	var base: Array = n.get_meta("base_sched")
	var out: Array = []
	for it in base:
		out.append([clampf(float(it[0]) + rng.randf_range(-0.5, 0.5), 0.0, 23.9), str(it[1])])
	out.sort_custom(func(a, b): return a[0] < b[0])
	var wd: = (maxi(1, Game.day) - 1) % 7
	if wd == 6 and n.role == "isci":
		var off: String = ["park", "kahve", "pazar", "cay"][rng.randi() % 4]
		for it in out:
			if it[1] in ["work", "sanayi_mola"]:
				it[1] = off
	if wd == 4 and n.role in ["emekli", "isci"] and not n.look_female() and rng.randf() < 0.7 and _near(n, "cami"):
		_insert(out, 12.6 + rng.randf_range(0.0, 0.2), 1.0, "cami")
	match n.ruh:
		"yorgun":
			var cut: = 17.0 + rng.randf_range(0.0, 1.0)
			out = out.filter(func(it): return it[0] < cut or it[1] == "home")
			out.append([cut, "home"])
			out.sort_custom(func(a, b): return a[0] < b[0])
		"huzunlu":
			if _near(n, "park"):
				_insert(out, rng.randf_range(10.0, 16.0), 1.2, "park")
		"neseli":
			_errand(n, out, rng, true)
		"heyecanli":
			if n.role in ["genc", "ogrenci"]:
				_insert(out, rng.randf_range(15.0, 19.0), 1.0, "hangout")
	for i in rng.randi_range(0, 2):
		_errand(n, out, rng, false)
	return out

func _errand(n: NPC, out: Array, rng: RandomNumberGenerator, social: bool) -> void:
	var opts: Array = []
	for f in n.friends:
		var fn: NPC = _npc(f)
		if fn != null and fn.home.distance_to(n.home) < 140.0:
			opts.append("visit:" + f)
			opts.append("visit:" + f)
	if not social:
		for p in ["bakkal", "market", "pazar", "kahve", "park", "door:kebap"]:
			if _near(n, p):
				opts.append(p)
	elif _near(n, "kahve"):
		opts.append("kahve")
	if opts.is_empty():
		return
	_insert(out, rng.randf_range(9.5, 18.5), rng.randf_range(0.6, 1.3), opts[rng.randi() % opts.size()])

func _near(n: NPC, place: String) -> bool:
	var p: = _place_pos(place)
	return p != Vector3.INF and p.distance_to(n.home) < 160.0

func _place_pos(place: String) -> Vector3:
	var W = main.world
	if place.begins_with("door:"):
		var k: = place.substr(5)
		return W.shops[k]["door_out"] if W.shops.has(k) else Vector3.INF
	match place:
		"bakkal", "market", "kahve", "kebap":
			return W.shops[place]["door_out"] if W.shops.has(place) else Vector3.INF
		"park":
			var pc: Vector2 = W.park_rect.get_center()
			return Vector3(pc.x, 0, pc.y)
		"pazar":
			var st: Array = W.points.get("pazar_stalls", [])
			return st[0] if not st.is_empty() else Vector3.INF
		"cami":
			for s in W.seats:
				if s[2] == "cami":
					return s[0]
			return Vector3.INF
	return Vector3.INF

static func _place_at(out: Array, h: float) -> String:
	var p: String = str(out[out.size() - 1][1]) if out.size() > 0 else "home"
	for it in out:
		if float(it[0]) <= h:
			p = it[1]
	return p

static func _insert(out: Array, h: float, dur: float, place: String) -> void:
	var after: = _place_at(out, h + dur)
	var keep: Array = out.filter(func(it): return float(it[0]) < h or float(it[0]) > h + dur)
	out.clear()
	out.append_array(keep)
	out.append([h, place])
	out.append([h + dur, after])
	out.sort_custom(func(a, b): return a[0] < b[0])


# ---------------------------------------------------------------- esnaf olayları
func _plan() -> void:
	plan.clear()
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash("esnaf|" + str(Game.day))
	var pairs: Array = []
	for i in ESNAF.size():
		for j in range(i + 1, ESNAF.size()):
			if _npc(ESNAF[i]) != null and _npc(ESNAF[j]) != null:
				pairs.append([ESNAF[i], ESNAF[j]])
	for i in range(pairs.size() - 1, 0, -1):
		var j: = rng.randi() % (i + 1)
		var tmp = pairs[i]
		pairs[i] = pairs[j]
		pairs[j] = tmp
	var fight: = false
	var good: = 0
	for p in pairs:
		var a: NPC = _npc(p[0])
		var b: NPC = _npc(p[1])
		var r: = get_rel(p[0], p[1])
		var angry: = a.ruh == "sinirli" or b.ruh == "sinirli"
		if r < -20.0 and not fight:
			var ch: = 0.35 + (0.25 if angry else 0.0) + (-r - 20.0) / 200.0
			if rng.randf() < ch:
				var ag: NPC = a if (a.ruh == "sinirli" or (b.ruh != "sinirli" and rng.randf() < 0.5)) else b
				plan.append({"h": rng.randf_range(10.0, 18.5), "t": "kavga", "a": ag.npc_id, "b": (b if ag == a else a).npc_id, "tries": 0})
				fight = true
		elif r > 12.0 and good < 2 and rng.randf() < 0.4:
			var giver: NPC = a if rng.randf() < 0.5 else b
			plan.append({"h": rng.randf_range(8.5, 17.5), "t": "iyilik", "a": giver.npc_id, "b": (b if giver == a else a).npc_id, "tries": 0})
			good += 1
		elif r < -10.0 and r > -45.0 and rng.randf() < 0.1:
			add_rel(p[0], p[1], 8.0)
			_news("%s ile %s barışmaya başlamış, dün birlikte çay içmişler.", [a.npc_name, b.npc_name])

func _process(delta: float) -> void:
	if main == null or not main._started or get_tree().paused or main.player == null:
		return
	if _day != Game.day:
		new_day()
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.25
	if ev.is_empty():
		for e in plan:
			if not e.get("done", false) and Game.day_time >= float(e["h"]):
				_start(e)
				break
	else:
		_run(0.25)
	if not _ret.is_empty():
		_returns()
	_greetings()
	_idle_t -= 0.25
	if _idle_t <= 0.0:
		_idle_t = randf_range(18.0, 35.0)
		_idle_line()

func _free(n: NPC) -> bool:
	return n != null and is_instance_valid(n) and n.visible and n.state in [NPC.S.ROUTINE, NPC.S.AT_PLACE, NPC.S.CHAT]

func _start(e: Dictionary) -> void:
	var a: = _npc(e["a"])
	var b: = _npc(e["b"])
	if not _free(a) or not _free(b):
		e["tries"] = int(e["tries"]) + 1
		e["h"] = float(e["h"]) + 0.5
		if int(e["tries"]) > 3:
			e["done"] = true
		return
	e["done"] = true
	var pp: Vector3 = main.player.global_position
	if b.global_position.distance_to(pp) > 90.0 and a.global_position.distance_to(pp) > 90.0:
		_resolve_far(e, a, b)
		return
	ev = e.duplicate()
	ev["phase"] = "walk"
	ev["t"] = e["t"]
	ev["pt"] = 0.0
	ev["line_t"] = 0.0
	ev["n"] = 0
	ev["repath"] = 0.0
	a._release_seat()
	if a.model.pose in ["sit", "sit_hold"]:
		a.model.set_pose("")
	a._place = "olay"
	a.set_meta("nb_busy", true)
	b.set_meta("nb_busy", true)
	_step_out(a)
	a.set_state(NPC.S.ROUTINE)
	_walk(a, _meet(b))

## Yol: geride kalan (ör. dükkânın içindeki) ilk düğümleri atla
func _walk(n: NPC, dest: Vector3) -> void:
	n.go_to(dest)
	var here: = Vector3(n.global_position.x, 0, n.global_position.z)
	while n._path_i < n._path.size() - 1:
		var wp: Vector3 = n._path[n._path_i]
		var nx: Vector3 = n._path[n._path_i + 1]
		if wp.distance_to(dest) > here.distance_to(dest) - 0.5 or here.distance_to(nx) < wp.distance_to(nx):
			n._path_i += 1
		else:
			break

## Dükkân kapısının önü (esnaf değilse kendi konumu)
func _front(n: NPC) -> Vector3:
	var k: String = DOOR.get(n.npc_id, "")
	if k != "" and main.world.shops.has(k):
		return main.world.shops[k]["door_out"]
	return n.global_position

func _meet(b: NPC) -> Vector3:
	return _front(b) + Vector3(1.2, 0, -0.6)

## Tezgâh arkasındaki esnaf kapının önüne çıkar
func _step_out(n: NPC) -> void:
	if not DOOR.has(n.npc_id) or n.global_position.distance_to(_front(n)) < 2.5:
		return
	n._release_seat()
	n.global_position = _front(n) + Vector3(0, 0.1, 0)
	n.velocity = Vector3.ZERO
	n.set_meta("nb_out", true)
	_ret.erase(n.npc_id)

## Olay bitince dükkânına dönen esnaf: kapıdan girince ya da görünmüyorken tezgâhına geçer
func _returns() -> void:
	for id in _ret.duplicate():
		var n: = _npc(id)
		if n == null or not is_instance_valid(n) or n.state not in [NPC.S.ROUTINE, NPC.S.AT_PLACE] or not (n._place in ["", "olay", "work"]):
			_ret.erase(id)
			continue
		if n._place != "work":
			continue
		var inside: Vector3 = main.world.shops[DOOR[id]]["inside"]
		var flat: = Vector3(n.global_position.x, 0, n.global_position.z)
		if flat.distance_to(inside) < 1.6 or flat.distance_to(Vector3(n.work.x, 0, n.work.z)) < 7.0 or not n.visible_on_screen:
			n.global_position = n.work + Vector3(0, 0.1, 0)
			n.velocity = Vector3.ZERO
			n._path = PackedVector3Array()
			n._path_i = 0
			n._arrive()
			_ret.erase(id)

func _resolve_far(e: Dictionary, a: NPC, b: NPC) -> void:
	if e["t"] == "kavga":
		add_rel(a.npc_id, b.npc_id, -10.0)
		a.ruh = "sinirli"
		b.ruh = "sinirli"
		_news("%s ile %s dün yine kavga etmiş, %s.", [a.npc_name, b.npc_name, reason(a.npc_id, b.npc_id) if reason(a.npc_id, b.npc_id) != "" else "laf lafı açmış"])
	else:
		add_rel(a.npc_id, b.npc_id, 5.0)
		_news("%s taze simitle çay götürmüş, alan da %s. Araları iyi.", [a.npc_name, b.npc_name])

func _run(dt: float) -> void:
	var a: = _npc(ev["a"])
	var b: = _npc(ev["b"])
	if a == null or b == null or not is_instance_valid(a) or not is_instance_valid(b) or a.state == NPC.S.DEAD or b.state == NPC.S.DEAD:
		_end(false)
		return
	ev["pt"] = float(ev["pt"]) + dt
	var mid: = (a.global_position + b.global_position) * 0.5
	if _marker != null:
		_marker.global_position = mid
	match ev["phase"]:
		"walk":
			if a.state not in [NPC.S.ROUTINE, NPC.S.AT_PLACE] or b.state in [NPC.S.FIGHT, NPC.S.DOWN, NPC.S.FLEE, NPC.S.DIALOG] or float(ev["pt"]) > 150.0:
				_end(false)
				return
			ev["repath"] = float(ev["repath"]) - dt
			if float(ev["repath"]) <= 0.0:
				ev["repath"] = 5.0
				if b.has_meta("nb_out") or not DOOR.has(b.npc_id):
					var off: = (a.global_position - b.global_position)
					off.y = 0.0
					_walk(a, b.global_position + (off.normalized() * 1.3 if off.length() > 0.1 else Vector3(1.3, 0, 0)))
				else:
					_walk(a, _meet(b))
				if a.state == NPC.S.AT_PLACE:
					a.set_state(NPC.S.ROUTINE)
			# hedef esnafsa: kapısına gelindiğinde seslenir, o da dışarı çıkar
			if DOOR.has(b.npc_id) and not b.has_meta("nb_out") and a.global_position.distance_to(_front(b)) < 3.5:
				a.say((tr("%s! Çık dışarı, konuşacaklarımız var!") if ev["t"] == "kavga" else tr("%s, bak sana ne getirdim!")) % tr(b.npc_name).split(" ")[-1], 2.4)
				_step_out(b)
				b._place = "olay"
				b.set_state(NPC.S.AT_PLACE)
				ev["repath"] = 0.0
			if a.global_position.distance_to(b.global_position) < 2.2:
				ev["phase"] = "talk"
				ev["pt"] = 0.0
				ev["line_t"] = 0.0
				for n in [a, b]:
					n._release_seat()
					if n.model.pose in ["sit", "sit_hold"]:
						n.model.set_pose("")
					n.set_meta("ev_chat", true)
				a._chat_with = b
				b._chat_with = a
				a.set_state(NPC.S.CHAT)
				b.set_state(NPC.S.CHAT)
				if ev["t"] == "kavga":
					_spawn_marker(mid)
					for w in main.npcs:
						if is_instance_valid(w) and w != a and w != b and w.state in [NPC.S.ROUTINE, NPC.S.AT_PLACE] and w.global_position.distance_to(mid) < 14.0 and randf() < 0.7:
							w._flee_from = mid
							w.set_state(NPC.S.WATCH)
		"talk":
			if a.state != NPC.S.CHAT or b.state != NPC.S.CHAT:
				if a.state == NPC.S.DIALOG or b.state == NPC.S.DIALOG or a.state == NPC.S.FIGHT or b.state == NPC.S.FIGHT:
					_end(false)
					return
			a.state_t = 0.0
			b.state_t = 0.0
			ev["line_t"] = float(ev["line_t"]) - dt
			if float(ev["line_t"]) <= 0.0:
				ev["line_t"] = 2.3
				var i: int = ev["n"]
				var lines: Array = _lines(ev["t"], a, b)
				if i < lines.size():
					var who: NPC = a if i % 2 == 0 else b
					who.say(lines[i], 2.4)
					ev["n"] = i + 1
				else:
					if ev["t"] == "kavga":
						for n in [a, b]:
							n.remove_meta("ev_chat")
						a.start_fight(b)
						b.start_fight(a)
						ev["phase"] = "fight"
						ev["pt"] = 0.0
					else:
						add_rel(a.npc_id, b.npc_id, 6.0)
						_news("%s çay götürdü, alan da %s. Araları iyi.", [a.npc_name, b.npc_name])
						_end(true)
		"fight":
			var over: bool = a.health < 45.0 or b.health < 45.0 or a.state != NPC.S.FIGHT or b.state != NPC.S.FIGHT or float(ev["pt"]) > 22.0
			if over:
				var loser: NPC = a if a.health < b.health else b
				for n in [a, b]:
					if n.state == NPC.S.FIGHT:
						n._resume()
					n.health = maxf(n.health, 35.0)
					n.ruh = "sinirli"
				add_rel(a.npc_id, b.npc_id, -10.0)
				loser.say(["Bunun hesabını soracağım!", "Bitmedi bu iş!", "Allah'ından bul!"].pick_random(), 2.6)
				_news("%s ile %s sokak ortasında kavga etti, %s.", [a.npc_name, b.npc_name, reason(a.npc_id, b.npc_id) if reason(a.npc_id, b.npc_id) != "" else "laf lafı açtı"])
				if main.player.global_position.distance_to(mid) < 30.0:
					main.hud.show_notify(tr("%s ile %s kavga etti. Araları daha da bozuldu.") % [tr(a.npc_name), tr(b.npc_name)])
				_end(true)

func _lines(t: String, a: NPC, b: NPC) -> Array:
	var why: = reason(a.npc_id, b.npc_id)
	if t == "kavga":
		var first: String = (tr("Yine mi sen! Bu meseleyi bugün halledeceğiz: %s!") % tr(why)) if why != "" else tr("Bana bak, dün arkamdan konuşmuşsun!")
		return [first, ["Bağırma bana! Haklıyım ben!", "Senin yüzünden müşteri kaçıyor!", "Git işine bak sen!"].pick_random(),
			["Bak, sabrımı taşırma!", "Yeter artık, her gün aynı terane!", "Mahallenin önünde rezil etme beni!"].pick_random(),
			["Ne yaparsın? Ne yaparsın lan!", "Gel o zaman, gel!", "Çekil önümden!"].pick_random()]
	return [["Taze simit getirdim, çayın yanına.", "Ocaktan çay getirdim sana, demli.", "Akşam tavla var, unutma!"].pick_random(),
		["Eksik olma kardeşim!", "Ne iyi ettin, tam canım çekmişti.", "Allah razı olsun."].pick_random()]

func _spawn_marker(p: Vector3) -> void:
	if _marker != null and is_instance_valid(_marker):
		_marker.queue_free()
	_marker = Node3D.new()
	main.add_child(_marker)
	_marker.global_position = p
	Interactable.create(_marker, Vector3(0, 1.0, 0), 3.2, "Kavgayı ayır", "nb_ayir", null)

func _end(_ok: bool) -> void:
	for id in [ev.get("a", ""), ev.get("b", "")]:
		var n: = _npc(id)
		if n != null and is_instance_valid(n) and n.has_meta("nb_busy"):
			n.remove_meta("nb_busy")
		if n != null and is_instance_valid(n) and n.has_meta("nb_out"):
			n.remove_meta("nb_out")
			if not _ret.has(id):
				_ret.append(id)
		if n != null and is_instance_valid(n):
			if n.has_meta("ev_chat"):
				n.remove_meta("ev_chat")
			if n.state == NPC.S.CHAT:
				n._chat_with = null
				n._resume()
			elif n.state in [NPC.S.ROUTINE, NPC.S.AT_PLACE] and n._place == "olay":
				n._resume()
	ev = {}
	if _marker != null and is_instance_valid(_marker):
		_marker.queue_free()
	_marker = null

## Oyuncu kavgayı ayırdı
func separate() -> void:
	if ev.is_empty() or ev["t"] != "kavga" or not (ev["phase"] in ["talk", "fight"]):
		return
	var a: = _npc(ev["a"])
	var b: = _npc(ev["b"])
	for n in [a, b]:
		if n == null:
			continue
		if n.state == NPC.S.FIGHT:
			n._resume()
		n.health = maxf(n.health, 40.0)
		n.change(-5.0, -15.0, 12.0, 10.0, 4.0)
		n.remember("yardim", 1.2)
		n.ruh = "huzurlu"
	add_rel(ev["a"], ev["b"], 12.0)
	Game.change_rep(2, 0)
	if a != null:
		a.say(["Haklısın evlat, değmez...", "Tamam, tamam. Senin hatırına.", "Sağ ol, bir an gözüm döndü."].pick_random(), 2.8)
	if b != null:
		b.say(["Allah razı olsun delikanlı.", "İyi ki geldin, yoksa iş büyüyecekti.", "Eyvallah, sana borcumuz var."].pick_random(), 2.8)
	main.hud.show_notify(tr("Kavgayı ayırdın: %s ve %s sana minnettar, araları biraz yumuşadı.") % [tr(a.npc_name), tr(b.npc_name)])
	_news("Hırt araya girip kavgayı ayırmış: %s ve %s. Helal olsun!", [a.npc_name, b.npc_name])
	_end(true)


# ---------------------------------------------------------------- selamlaşma ve ruh hali lafları
func _greetings() -> void:
	var pl: Node3D = main.player
	if pl.get("vehicle") != null or pl.global_position.x > 200.0:
		return
	var now: = Time.get_ticks_msec() / 1000.0
	for n in main.npcs:
		if not is_instance_valid(n) or n.is_crew or not n.visible or n.lod > 0 or n.no_mood():
			continue
		if not (n.state in [NPC.S.ROUTINE, NPC.S.AT_PLACE]) or n.has_meta("ev_chat"):
			continue
		var d: float = n.global_position.distance_to(pl.global_position)
		if d > 4.5 or d < 1.0:
			continue
		if main.events.recent_violence(n.global_position, 30.0, 30.0):
			continue   # v0.76.0: yanında biri öldü/dövüldü — selam vermez
		if now - float(_greet.get(n.npc_id, -999.0)) < 120.0:
			continue
		_greet[n.npc_id] = now
		if randf() > 0.55:
			continue
		var ac: String = n.attitude_class()
		n.say(GREET[ac].pick_random(), 2.4)
		if ac in ["sicak", "hayran"] or ac == "dusman":
			n.model.look_at_point(pl.global_position + Vector3(0, 1.6, 0))
		break

func _idle_line() -> void:
	var pl: Node3D = main.player
	var best: NPC = null
	var bd: = 16.0
	for n in main.npcs:
		if not is_instance_valid(n) or n.is_crew or not n.visible or n.lod > 0 or n.has_meta("ev_chat") or n.no_mood():
			continue
		if not (n.state in [NPC.S.AT_PLACE, NPC.S.ROUTINE]):
			continue
		var d: float = n.global_position.distance_to(pl.global_position)
		if d < bd and d > 3.0:
			bd = d
			best = n
	if best != null and not main.events.recent_violence(best.global_position, 35.0, 40.0):
		var pool: Array = MOOD_LINES.get(best.ruh, [])
		if not pool.is_empty():
			best.say(pool.pick_random(), 3.0)


# ---------------------------------------------------------------- esnaf menüsü eklentileri
func price_mult(id: String) -> float:
	var n: = _npc(id)
	if n == null:
		return 1.0
	return {"dusman": 1.25, "soguk": 1.1, "mesafeli": 1.0, "sicak": 0.93, "hayran": 0.85}[n.attitude_class()]

func price(id: String, base: int) -> int:
	return maxi(1, int(round(base * price_mult(id))))

func attitude_note(id: String) -> String:
	var n: = _npc(id)
	if n == null:
		return ""
	var m: = price_mult(id)
	var t: = tr("(%s · bugün %s · sana bakışı: %s") % [tr(n.npc_name), tr(n.ruh_text()).to_lower(), tr(n.attitude_text()).to_lower()]
	if m < 1.0:
		t += tr(" — %%%d indirim") % int(round((1.0 - m) * 100.0))
	elif m > 1.0:
		t += tr(" — fiyatlar %%%d pahalı") % int(round((m - 1.0) * 100.0))
	return t + ")"

func refuses(id: String) -> bool:
	var n: = _npc(id)
	return n != null and n.attitude_class() == "dusman" and n.ofke > 65.0

func add_choices(ch: Array, id: String) -> void:
	if _npc(id) == null:
		return
	var at: = ch.size()
	if at > 0 and str(ch[at - 1][0]) == "Kapat":
		at -= 1
	ch.insert(at, ["Komşularla aran nasıl?", func(): _neighbors_talk(id)])

func _neighbors_talk(id: String) -> void:
	var me: = _npc(id)
	var lines: PackedStringArray = []
	var ch: Array = []
	for o in ESNAF:
		if o == id or _npc(o) == null:
			continue
		var r: = get_rel(id, o)
		var why: = reason(id, o)
		lines.append("• %s — %s%s" % [tr(_npc(o).npc_name), tr(rel_label(r)), (" (" + tr(why) + ")") if why != "" and absf(r) > 12.0 else ""])
		if r < -15.0 and int(Game.flags.get("nb_med_" + key(id, o), -1)) != Game.day:
			var oid: String = o
			ch.append([tr("Aralarını bul: %s") % tr(_npc(o).npc_name), func(): _mediate(id, oid)])
	var head: String = ["Mahallede herkes birbirini bilir evlat. Bak anlatayım:", "Kiminle aram nasıl, merak ettin demek:", "Esnaf dediğin kavga da eder, barışır da:"].pick_random()
	var news: = recent_news()
	ch.append(["Tamam", Callable()])
	main.hud.show_dialog(me.npc_name, tr(head) + "\n\n" + "\n".join(lines) + (("\n\n" + tr("Son haber: ") + news) if news != "" else ""), ch)

func _mediate(a: String, b: String) -> void:
	Game.flags["nb_med_" + key(a, b)] = Game.day
	var na: = _npc(a)
	var nb: = _npc(b)
	var chance: = clampf(0.2 + (na.attitude_score() + nb.attitude_score()) / 200.0 * 0.6 + float(Game.rep_mahalle) / 250.0, 0.1, 0.9)
	if randf() < chance:
		add_rel(a, b, 30.0)
		for n in [na, nb]:
			n.change(0.0, -5.0, 6.0, 6.0, 3.0)
		Game.change_rep(1, 0)
		_news("Hırt araya girmiş, %s ile %s barışmış.", [na.npc_name, nb.npc_name])
		main.hud.show_dialog(na.npc_name, tr(["Haklısın evlat. Yarın gider elini sıkarım. (%s)", "Senin hatırın büyük. Tamam, küslük bitsin. Selam söyle: %s", "Peki... %s ile bir çay içeriz, konuşuruz."].pick_random()) % tr(nb.npc_name), [])
	else:
		add_rel(a, b, -2.0)
		na.change(0.0, 4.0, -2.0, 0.0)
		main.hud.show_dialog(na.npc_name, tr(["Sen bu işlere karışma evlat, %s nasıldır bilmezsin.", "Olmaz! %s önce özür dilesin.", "Bu iş öyle kolay değil. %s ile aramız düzelmez."].pick_random()) % tr(nb.npc_name), [])
