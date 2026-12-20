class_name Askeriye
extends Node
## Sahilkent Garnizon Komutanlığı: nizamiye (emanet), yasak bölgeler, alarm,
## askerler (rütbeli), askere yazılma / terfi / görevler, devriye cipi.
## Dünya geometrisi AskeriyeBuilder'da; burası oyun mantığı. Kayıt: Game.flags.

const RUTBE: = [
	["Er", ["serit", 0]], ["Onbaşı", ["serit", 1]], ["Çavuş", ["serit", 2]], ["Uzman Çavuş", ["serit", 3]],
	["Astsubay Çavuş", ["astsubay", 1]], ["Asteğmen", ["yildiz", 1]], ["Teğmen", ["yildiz", 2]],
	["Üsteğmen", ["yildiz", 3]], ["Yüzbaşı", ["yildiz", 3]], ["Binbaşı", ["general", 1]], ["Yarbay", ["general", 2]],
	["Albay", ["general", 3]], ["Tuğgeneral", ["general", 1]]]
## Oyuncunun ulaşabileceği rütbeler için gereken tecrübe puanı (Er..Yüzbaşı)
const XP_ESIK: = [0, 120, 300, 550, 850, 1250, 1750, 2400, 3200]
const MAAS_TABAN: = 320
const MAAS_ARTIS: = 140
const METAL_EK: = ["musta", "maymuncuk", "anahtar", "cekic", "tornavida", "bijon", "kaynak", "zimpara", "boya_tab"]
const ISIMLER: = ["Mehmet Yılmaz", "Ahmet Kaya", "Mustafa Demir", "Emre Şahin", "Burak Çelik", "Yusuf Aydın", "Hasan Öztürk",
	"Murat Arslan", "Ali Doğan", "Serkan Kılıç", "Oğuz Aslan", "Fatih Koç", "Kerem Kurt", "Tolga Özdemir", "Cem Polat",
	"Barış Erdoğan", "Volkan Yıldız", "Uğur Çetin", "Halil Kara", "Onur Güneş", "İbrahim Tekin", "Yasin Bulut",
	"Furkan Akın", "Eren Taş", "Sinan Korkmaz", "Gökhan Uçar", "Tamer Ateş", "Erkan Bozkurt", "Selim Sarı", "Kadir Ekinci"]

var main: Node
var P: Dictionary = {}
var members: Array = []          # silahlı Asker'ler (GangMember tabanlı)
var people: Array = []           # IndoorPerson (bina içi, tören, poligon)
var war_zone: = ""
var _tokens: Dictionary = {}
var _spawned: = false
var _check_t: = 0.0
var _warn_t: = -1.0
var _warn_zone: = ""
var _alarm_until: = 0.0
var _gate_k: = 0.0
var _jeep: AnimatableBody3D
var _jeep_path: Array = []
var _jeep_i: = 0
var _jeep_wait: = 0.0
var _name_i: = 0
var _task_marker: Label3D
var _last_mag: = -1
var _last_eq: = ""
var _parkur_t: = -1.0
var _nobet_t: = 0.0
var _clerk: IndoorPerson
var _girdi: = false
var _gorev_lbl: Label
var kacakcilar: Array = []
var _warn_zone_enl: = ""
var _albay: IndoorPerson

# ---------------------------------------------------------------- kurulum
func setup(m: Node) -> void :
	main = m
	P = main.world.points.get("askeriye", {})
	if P.is_empty():
		set_process(false)
		return
	_task_marker = Label3D.new()
	_task_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_task_marker.font_size = 64
	_task_marker.pixel_size = 0.012
	_task_marker.outline_size = 14
	_task_marker.modulate = Color(1.0, 0.85, 0.2)
	_task_marker.no_depth_test = true
	_task_marker.visible = false
	main.add_child(_task_marker)
	_gorev_lbl = Label.new()
	_gorev_lbl.add_theme_font_size_override("font_size", 20)
	_gorev_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	_gorev_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_gorev_lbl.add_theme_constant_override("outline_size", 6)
	_gorev_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gorev_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gorev_lbl.visible = false
	main.hud.root.add_child(_gorev_lbl)
	HUD.place(_gorev_lbl, 0.5, 0.0, -420, 128, 840, 30)
	var gate: Vector3 = P["kapi"]
	var kp: = Node3D.new()
	kp.name = "NizamiyeKontrol"
	main.world.geo_root.add_child(kp)
	kp.global_position = Vector3(gate.x - 3.2, 0, float(P["yol_z"]) - float(P["kapi_yari"]) - 1.2)
	Interactable.create(kp, Vector3(0, 1.0, 0), 2.2, "Nizamiye: kimlik kontrolü", "askeriye", ["kapi"])
	var kp2: = Node3D.new()
	main.world.geo_root.add_child(kp2)
	kp2.global_position = Vector3(gate.x - 3.2, 0, float(P["yol_z"]) + float(P["kapi_yari"]) + 1.2)
	Interactable.create(kp2, Vector3(0, 1.0, 0), 2.2, "Nizamiye: kimlik kontrolü", "askeriye", ["kapi"])

func _now() -> float:
	return Time.get_ticks_msec() / 1000.0

func st() -> Dictionary:
	return Game.flags.get("asker", {})

func enlisted() -> bool:
	return not st().is_empty()

func rank() -> int:
	return int(st().get("r", -1)) if enlisted() else -1

func rank_name(r: int = -1) -> String:
	if r < 0:
		r = rank()
	return str(RUTBE[clampi(r, 0, RUTBE.size() - 1)][0])

func visiting() -> bool:
	return bool(Game.flags.get("askeriye_icerde", false))

func alarm_on() -> bool:
	return _alarm_until > _now()

func inside_base(p: Vector3) -> bool:
	var c: Rect2 = P["alan"]
	return c.has_point(Vector2(p.x, p.z))

# ---------------------------------------------------------------- görünüm
static func asker_look(r: int, seed_i: int, bas: String = "", yelek: bool = false) -> Dictionary:
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_i * 7919 + 13
	var skins: = [Color(0.86, 0.66, 0.5), Color(0.78, 0.58, 0.42), Color(0.7, 0.52, 0.38), Color(0.9, 0.72, 0.56)]
	var lk: = {"gender": "m", "age": "orta" if r >= 8 else "genc", "hair_col": Color(0.06, 0.05, 0.04),
		"stubble": false, "mustache": r >= 8 and rng.randf() < 0.6, "beard": false, "build": rng.randf_range(1.05, 1.25),
		"height": rng.randf_range(0.98, 1.05), "shoes": "dress", "shoe_col": Color(0.04, 0.04, 0.04), "skinny": false,
		"skin": skins[rng.randi() % skins.size()], "nose": rng.randf_range(1.0, 1.35), "rutbe": RUTBE[r][1]}
	if r >= 5:
		# subaylar: hizmet üniforması + kep (Kling referansı); üst subay/general kırmızı bantlı
		lk["style"] = "suit"
		lk["subay"] = true
		lk["top"] = Color(0.17, 0.21, 0.12)
		lk["bottom"] = Color(0.16, 0.19, 0.11)
		lk["accent"] = Color(0.28, 0.28, 0.17)
		lk["hair"] = "asker_kep" if bas == "" or bas == "asker_kep" else bas
		lk["kep_band"] = Color(0.6, 0.05, 0.07) if r >= 9 else Color(0.13, 0.16, 0.09)
		lk["general"] = r >= 12
		lk["madalya"] = clampi(r - 4, 1, 7)
	else:
		lk["style"] = "uniform"
		lk["kamuflaj"] = true
		lk["top"] = Color(0.33, 0.36, 0.2)
		lk["bottom"] = Color(0.33, 0.36, 0.2)
		lk["accent"] = Color(0.2, 0.24, 0.14)
		lk["hair"] = bas if bas != "" else ("asker_bere" if r >= 2 else "asker_kask")
		lk["bere_col"] = Color(0.12, 0.2, 0.1)
		lk["yelek_takt"] = yelek
	return lk

## Oyuncu askere yazılıyken üniforma (Player._look_for çağırır)
static func uniforma_uygula(lk: Dictionary) -> void :
	var r: int = int(Game.flags.get("asker", {}).get("r", Game.flags.get("yukumlu", {}).get("r", 0)))
	var u: = asker_look(clampi(r, 0, RUTBE.size() - 1), 1, "", r < 4)
	for k in ["style", "subay", "kamuflaj", "top", "bottom", "accent", "hair", "bere_col", "kep_band", "general", "madalya", "yelek_takt", "rutbe", "shoes", "shoe_col"]:
		if u.has(k):
			lk[k] = u[k]
	lk["uniforma"] = true
	lk["skinny"] = false
	lk["mask"] = false

func _refresh_player_look() -> void :
	if main.player and main.player.has_method("_on_outfit"):
		main.player._on_outfit(Game.outfit)

# ---------------------------------------------------------------- askerler
func _next_name() -> String:
	_name_i += 1
	return ISIMLER[(_name_i * 7) % ISIMLER.size()]

func _spawn_all() -> void :
	_spawned = true
	var gate: Vector3 = P["kapi"]
	var gz: float = P["yol_z"]
	var gh: float = P["kapi_yari"]
	# nizamiye nöbetçileri
	_soldier(Vector3(gate.x - 5.0, 0, gz - gh - 1.4), - PI * 0.5, 0, "mpt55", "Nizamiye nöbetçisi")
	_soldier(Vector3(gate.x - 5.0, 0, gz + gh + 1.4), - PI * 0.5, 1, "mpt55", "Nizamiye nöbetçisi")
	_soldier(Vector3(gate.x + 6.0, 0, gz - 9.0), - PI * 0.5, 2, "mpt55", "Kapı tim komutanı")
	# kuleler
	var kh: float = P["kule_h"]
	var ci: Rect2 = P["alan"]
	for t in P["kuleler"]:
		var tp: = Vector3(t.x, kh + 0.2, t.y)
		var out: = (tp - Vector3(ci.get_center().x, tp.y, ci.get_center().y)).normalized()
		_soldier(tp, atan2(out.x, out.z), 0, "bora", "Kule nöbetçisi")
	# cephanelik ve karargâh girişi
	var ar: Rect2 = P["cephanelik"]
	_soldier(Vector3(ar.get_center().x - 5.0, 0, ar.position.y - 9.5), PI, 1, "mpt55", "Cephanelik nöbetçisi")
	_soldier(Vector3(ar.get_center().x + 2.0, 0, ar.position.y - 2.0), PI, 2, "mpt55", "Cephanelik nöbetçisi")
	var hq: Rect2 = P["hq"]
	for s in [-1.0, 1.0]:
		_soldier(Vector3(1350.0 + s * 5.5, 0, hq.end.y + 3.0), 0.0, 0, "mpt55", "Karargâh nöbetçisi")
	# devriyeler
	var a: = _soldier(Vector3(ci.position.x + 8.0, 0, ci.position.y + 20.0), 0.0, 1, "mpt55", "Devriye", false)
	var b: = _soldier(Vector3(ci.end.x - 8.0, 0, ci.end.y - 20.0), PI, 0, "mpt55", "Devriye", false)
	a.set_meta("rota", [Vector3(ci.position.x + 8.0, 0, ci.position.y + 10.0), Vector3(ci.position.x + 8.0, 0, gz - 14.0),
		Vector3(ci.position.x + 30.0, 0, ci.position.y + 10.0)])
	b.set_meta("rota", [Vector3(ci.end.x - 8.0, 0, ci.end.y - 10.0), Vector3(ci.end.x - 8.0, 0, ci.position.y + 60.0),
		Vector3(ci.end.x - 30.0, 0, ci.end.y - 10.0)])
	_spawn_people()
	_spawn_jeep()
	_spawn_vehicles()

func _soldier(pos: Vector3, yaw: float, r: int, gun: String, gorev: String, fixed: bool = true) -> Asker:
	var g: = Asker.new()
	var nm: String = "%s %s" % [rank_name(r), _next_name()]
	g.askeriye = self
	g.rutbe = r
	g.gorev = gorev
	g.gang = "asker"
	g.npc_id = "asker_%d" % _name_i
	g.setup_identity({"npc_name": nm, "role": "asker", "group": "askerler",
		"traits": {"cesaret": 0.95, "saldirganlik": 0.55, "sabir": 0.8, "sosyal": 0.5},
		"wealth": 0.4, "home": pos, "schedule": []}, asker_look(r, _name_i, "asker_kask", true))
	g.weapon = ""
	g.gun = gun
	g.health = 160.0
	g.post = pos
	g.post_yaw = yaw
	g.fixed_post = fixed
	g.zone = "Askeriye"
	g.territory = self
	g.player = main.player
	g.main = main
	main.add_child(g)
	g.global_position = pos + Vector3(0, 0.1, 0)
	g.model.set_weapon(gun)
	g.model.rotation.y = yaw
	g.set_state(NPC.S.AT_PLACE)
	g.interact = Interactable.create(g, Vector3(0, 1, 0), 1.3, "Konuş: " + nm, "askeriye", ["asker", g])
	g.said.connect(main._on_npc_said)
	members.append(g)
	main.npcs.append(g)
	return g

func _person(id: String, r: int, pos: Vector3, yaw: float, pose: String, lines: Array, gun: String = "", route: Array = [], bas: String = "", act: String = "asker_ic") -> IndoorPerson:
	var p: = IndoorPerson.new()
	var nm: String = "%s %s" % [rank_name(r), _next_name()]
	var spot: = {"pos": pos, "yaw": yaw, "pose": pose}
	if not route.is_empty():
		spot["route"] = route
	p.setup("ask_" + id, nm, asker_look(r, _name_i + 100, bas, gun != ""), {"main": spot}, [[0.0, "main"]])
	p.player = main.player
	p.mumbles = lines
	main.add_child(p)
	p.update_schedule(0.0, true)
	if gun != "":
		p.model.set_weapon(gun)
	p.interact = Interactable.create(p, Vector3(0, 1.0, 0), 1.4, "Konuş: " + nm, "askeriye", [act, p, r])
	people.append(p)
	return p

func _spawn_people() -> void :
	if main.get("yukumlu") != null:
		main.yukumlu.spawn_people(self)
	var rooms: Dictionary = P["odalar"]
	var fh: float = P["kat_h"]
	# içtima: 2 sıra x 5 er + çavuş
	var pr: Rect2 = P["ictima"]
	for row in 2:
		for k in 5:
			_person("ict_%d_%d" % [row, k], 0, Vector3(1344.0 + k * 1.6, 0.08, pr.position.y + 20.0 + row * 1.8), PI, "", [], "mpt55")
	_person("ict_cavus", 2, Vector3(1347.2, 0.08, pr.position.y + 15.5), 0.0, "point", ["Hazır ol!", "Sağdan say!", "Rahat!", "Bölük, dikkat!"])
	# poligon: atış yapan erler
	var hat: Vector3 = P["atis_hatti"]
	for k in 3:
		_person("pol_%d" % k, 0, Vector3(hat.x + 2.0, 0.15, hat.z + 5.4 * (k * 2 + 1)), PI * 0.5, "aim", [], "mpt55")
	_person("pol_cavus", 3, Vector3(hat.x - 1.0, 0.15, hat.z + 12.0), PI * 0.5, "", ["Şarjör değiştir!", "Nefesini tut, tetiği sık.", "Atış serbest!"], "", [], "", "asker_poligon")
	# bina içi
	for key in rooms:
		var rm: Dictionary = rooms[key]
		var r: Rect2 = rm["rect"]
		var y: float = rm["y"]
		var c: = Vector3(r.get_center().x, y, r.get_center().y)
		var north: bool = rm["kuzey"]
		var far_z: = r.position.y + 0.4 if north else r.end.y - 0.4
		var fz: = far_z + (1.6 if north else -1.6)
		var desk_yaw: = PI if north else 0.0
		var sg: = 1.0 if north else -1.0
		var fzw: = (r.position.y + 0.45) if north else (r.end.y - 0.45)   # pencere tarafı (builder ile aynı)
		var nzw: = (r.end.y - 0.45) if north else (r.position.y + 0.45)   # koridor tarafı
		var x0: = r.position.x + 0.15
		var face_door: = 0.0 if north else PI
		var face_win: = PI if north else 0.0
		match str(rm["tur"]):
			"personel":
				_clerk = _person("personel", 4, Vector3(c.x + 0.4, y, c.z - sg * 1.0), face_door, "",
					["Sıradaki!", "Evrakların tam mı?", "Askere alma masası burası."], "", [], "", "asker_personel")
			"komutan":
				_albay = _person("albay", 11, Vector3(c.x, y, fzw + sg * 0.7), face_door, "sit",
					["Garnizonda disiplin her şeydir.", "Raporları masama bırakın."], "", [], "asker_kep", "asker_albay")
				_albay.set_meta("komutan", "albay")
			"makam":
				var kp: = _person("makam_%s" % key, 8 if int(rm["kat"]) == 2 else 10, Vector3(c.x, y, fzw + sg * 0.7), face_door, "sit", ["Bölük hazır mı?"], "", [], "", "asker_komutan")
				kp.set_meta("komutan", "yuzbasi" if int(rm["kat"]) == 2 else "yarbay")
			"ofis":
				_person("ofis_%s" % key, 6, Vector3(c.x, y, fzw + sg * 0.7), face_door, "sit", ["Nöbet çizelgesi hazır.", "Telsiz kontrol."], "", [], "", "asker_amir")
			"mutfak":
				for k in 2:
					_person("asci_%d" % k, 0, Vector3(x0 + 2.0 + k * 1.35, y, fzw + sg * 1.25), face_win, "cook", ["Kuru fasulye pilav, bugün de!", "Kazan kaynıyor."])
			"yemekhane":
				var spots: = [[0, 0, -1.0], [0, 0, 1.0], [1, 1, -1.0], [1, 2, 1.0]]
				for k in spots.size():
					var sp: Array = spots[k]
					var tx: = x0 + 4.2 + int(sp[0]) * 8.0 - 0.5 + k * 0.3
					var tz: = fzw + sg * (1.6 + int(sp[1]) * 2.4) + float(sp[2]) * 0.62
					_person("yemek_%d" % k, 0, Vector3(tx, y, tz), 0.0 if float(sp[2]) < 0 else PI, "sit_eat", [])
				_person("yemek_dagit", 1, Vector3(x0 + 5.5, y, nzw - sg * 0.05), face_win, "", ["Afiyet olsun asker!"], "", [], "", "asker_yemek")
			"revir":
				_person("doktor", 7, Vector3(r.end.x - 2.8, y, c.z), - PI * 0.5, "", ["Revir açık.", "Ateşin var mı?"], "", [], "asker_bere", "asker_revir")
			"berber":
				_person("berber", 1, Vector3(x0 + 2.1, y, fzw + sg * 2.0), - PI * 0.5, "", ["Asker tıraşı, sıfır numara!"], "", [], "", "asker_berber")
			"kantin":
				_person("kantinci", 1, Vector3(c.x - 1.0, y, nzw - sg * 0.05), face_win, "", ["Çay taze!", "Kantin açık."], "", [], "", "asker_kantin")
			"kogus":
				_person("kogus_%s" % key, 0, Vector3(x0 + 0.95, y + 0.5, fzw + sg * 1.02), 0.0, "bed", [])
				_person("kogus2_%s" % key, 0, Vector3(x0 + 5.0, y, c.z + sg * 0.6), randf() * TAU, "phone", ["Annemle konuşuyorum, rahat bırak.", "Şafak sayıyorum: 212!"])
			"derslik":
				_person("hoca", 6, Vector3(r.end.x - 1.5, y, c.z + 0.9), - PI * 0.5, "point", ["Taktik bir: arazi kullanımı.", "Soru olan?"])
				for k in 4:
					_person("ogr_%d" % k, 0, Vector3(x0 + 2.0 + k * 2.6, y, c.z + (1 - 1.5) * 1.7), PI * 0.5, "sit", [])
			"spor":
				_person("spor_%s" % key, 1, Vector3(c.x, y, c.z), 0.0, "guard", ["Bir, iki! Bir, iki!"])
			"harekat":
				for k in 3:
					_person("hrk_%d" % k, 6 + k, Vector3(x0 + 3.0 + k * 5.5, y, fzw + sg * 1.35), face_win, "sit", ["Sektör üç temiz.", "Koordinatları teyit et."])
				var hp: = _person("hrk_amir", 9, Vector3(c.x, y, c.z + sg * 1.9), face_win, "point", ["Planı sahaya indirin."], "", [], "asker_kep", "asker_komutan")
				hp.set_meta("komutan", "binbasi")
			"muhabere":
				_person("muh", 2, Vector3(c.x, y, c.z + sg * 1.75), face_win, "sit", ["Merkez, burası Kartal-1, tamam."])
			"silahbakim":
				_person("bakim", 3, Vector3(x0 + 2.2, y, c.z - 0.9), 0.0, "", ["Namlu temizliği şart."])
			"brifing":
				_person("brf", 8, Vector3(x0 + 0.9, y, c.z), PI * 0.5, "point", ["Hedef bölge kıyı şeridi."])

# Bölge arayüzü (GangMember'ın beklediği "territory" yöntemleri)
func request_token(target: Node3D, who: Node) -> bool:
	var key: = target.get_instance_id()
	var arr: Array = _tokens.get(key, [])
	arr = arr.filter( func(a): return is_instance_valid(a) and a.state == NPC.S.FIGHT and a._fight_target == target)
	if arr.has(who):
		_tokens[key] = arr
		return true
	if arr.size() < 3:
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
	return float(maxi(0, ring.find(who))) / maxf(1.0, float(ring.size())) * TAU

func alert(pos: Vector3, target: Node3D, radius: float, src: Node) -> void :
	for g in members:
		if is_instance_valid(g) and g != src and g.state not in [NPC.S.DEAD, NPC.S.DOWN, NPC.S.FIGHT] and g.global_position.distance_to(pos) < radius * 2.0 and g.hostile_now():
			g.last_known = target.global_position
			g.detect = 1.0
			g.alerted = true
			g.start_fight(target)

func nearest_threat(_g: Node) -> Node3D:
	return null

func on_member_down(g: Node, by: Node3D) -> void :
	if g in kacakcilar:
		kacakcilar.erase(g)
		_kacakci_dustu()
		return
	if by == main.player:
		Game.add_wanted(2, "Asker yaraladın")
		raise_alarm("Asker vuruldu")
	members.erase(g)

func district_hostile() -> bool:
	return alarm_on()

func player_permitted() -> bool:
	return not alarm_on()

func raise_district_alarm(_t: String) -> void :
	raise_alarm("Alarm")

func gate_line() -> String:
	return "Dur! Kimlik kontrolü."

func courier_escaped(_g: Node) -> void :
	pass

func safe_spawn(p: Vector3, _z: String = "") -> Vector3:
	return p

# ---------------------------------------------------------------- alarm
func raise_alarm(why: String) -> void :
	var was: = alarm_on()
	_alarm_until = _now() + 120.0
	if was:
		return
	main.hud.show_notify("⚠ GARNİZONDA ALARM! (%s) Askerler ateş açacak!" % why)
	Game.add_wanted(3, "Askeri yasak bölge")
	if enlisted():
		Game.flags.erase("asker")
		Game.flags.erase("asker_uniforma")
		_refresh_player_look()
		main.hud.show_notify("Ordudan ihraç edildin.")
	for g in members:
		if is_instance_valid(g) and g.state not in [NPC.S.DEAD, NPC.S.DOWN]:
			g.provoke(120.0)
			if g.global_position.distance_to(main.player.global_position) < 80.0:
				g.last_known = main.player.global_position
				g.become_alert(main.player)

# ---------------------------------------------------------------- yasak bölgeler
## Oyuncunun bulunduğu yer için gereken en düşük rütbe ve bölge adı. -1: ziyaretçi serbest.
func zone_rule(p: Vector3) -> Array:
	var v: = Vector2(p.x, p.z)
	var kh: float = P["kule_h"]
	for t in P["kuleler"]:
		if v.distance_to(t) < 2.6 and p.y > 1.5:
			return [99, "Nöbet kulesi"]
	var ar: Rect2 = P["cephanelik"]
	if ar.grow_individual(5.0, 7.0, 1.5, 1.5).has_point(v):
		return [4, "Cephanelik"]
	var hq: Rect2 = P["hq"]
	if hq.has_point(v):
		var fh: float = P["kat_h"]
		if p.y > fh * 3.0 - 0.6:
			return [0, "Komutanlık katı"]
		if p.y > 1.2:
			return [0, "Karargâh üst katları"]
		if v.x < 1318.0 and v.y < -130.0:
			return [0, "Karargâh merdiveni"]
		return [-1, ""]
	var pol: Rect2 = P["poligon"]
	if pol.has_point(v) and v.x > pol.position.x + 9.5:
		return [0, "Atış sahası"]
	for key in ["otopark", "parkur"]:
		if (P[key] as Rect2).has_point(v):
			return [0, "Motorlu araç parkı" if key == "otopark" else "Engel parkuru"]
	return [-1, ""]

func _check_zones(delta: float) -> void :
	var pl: Node3D = main.player
	var pos: = pl.global_position
	if not inside_base(pos):
		_warn_t = -1.0
		return
	if alarm_on():
		_alarm_until = maxf(_alarm_until, _now() + 30.0)
		return
	var yuk: bool = main.yukumlu != null and main.yukumlu.aktif()
	var allowed_in: = visiting() or enlisted() or yuk
	var rule: = zone_rule(pos)
	var need: int = rule[0]
	if enlisted() or yuk:
		# askerler garnizonun her yerine girebilir; yalnızca cephanelik/kule rütbe ister, ihlalde sadece uyarı (alarm yok)
		_warn_t = -1.0
		var rr: int = rank() if enlisted() else main.yukumlu.rank()
		if need > rr and str(rule[1]) != _warn_zone_enl:
			_warn_zone_enl = str(rule[1])
			main.hud.show_notify("%s: bu bölge için rütben yetmiyor. Nöbetçiler seni geri gönderir." % _warn_zone_enl)
		elif need <= rr:
			_warn_zone_enl = ""
		return
	var bad: = not allowed_in or rank() < need
	if visiting() and not enlisted() and need >= 0:
		bad = true
	if not bad:
		_warn_t = -1.0
		return
	if _warn_t < 0.0:
		_warn_t = 6.0
		_warn_zone = str(rule[1]) if allowed_in else "Garnizon alanı"
	var before: = ceili(_warn_t)
	_warn_t -= delta
	if ceili(_warn_t) != before:
		main.hud.show_notify("⚠ DUR! %s — YASAK BÖLGE. Geri çekil! (%d)" % [_warn_zone, maxi(0, ceili(_warn_t))])
		var g: = _nearest_soldier(pos)
		if g:
			g.say(["Dur! Yasak bölge!", "Orada dur! Geri çekil!", "Bir adım daha atarsan ateş ederim!"].pick_random(), 2.0)
			g.model.look_at_point(pos + Vector3(0, 1.6, 0))
	if _warn_t <= 0.0:
		_warn_t = -1.0
		raise_alarm(_warn_zone)

func _nearest_soldier(p: Vector3) -> Asker:
	var best: Asker = null
	var bd: = 40.0
	for g in members:
		if is_instance_valid(g) and g.state not in [NPC.S.DEAD, NPC.S.DOWN]:
			var d: float = g.global_position.distance_to(p)
			if d < bd:
				bd = d
				best = g
	return best

# ---------------------------------------------------------------- nizamiye / emanet
func _metal(id: String) -> bool:
	if not Game.ITEMS.has(id):
		return id in METAL_EK
	return str(Game.ITEMS[id]["tur"]) in ["ates", "silah", "mermi"] or id in METAL_EK

func _deposit() -> Array:
	var items: = {}
	for id in Game.inventory.keys():
		if _metal(id):
			items[id] = int(Game.inventory[id])
	for id in items:
		Game.remove_item(id, int(items[id]))
	var em: = {"items": items, "ammo": Game.ammo.duplicate(), "mag": Game.mag.duplicate()}
	Game.ammo.clear()
	Game.mag.clear()
	Game.equipped = ""
	Game.flags["askeriye_emanet"] = em
	Game.inventory_changed.emit()
	var names: = []
	for id in items:
		names.append("%s ×%d" % [Game.ITEMS[id]["ad"] if Game.ITEMS.has(id) else id, items[id]])
	return names

func _return_items() -> void :
	# zimmetli silahları geri al
	for id in ["mpt55", "bora"]:
		if Game.flags.get("asker_zimmet", []).has(id) and Game.has_item(id):
			Game.remove_item(id, int(Game.inventory.get(id, 0)))
	Game.flags.erase("asker_zimmet")
	var em: Dictionary = Game.flags.get("askeriye_emanet", {})
	Game.ammo.clear()
	Game.mag.clear()
	if not em.is_empty():
		for id in em.get("items", {}):
			Game.add_item(id, int(em["items"][id]), true)
		for k in em.get("ammo", {}):
			Game.ammo[k] = int(em["ammo"][k])
		for k in em.get("mag", {}):
			Game.mag[k] = int(em["mag"][k])
	Game.flags.erase("askeriye_emanet")
	Game.equipped = ""
	Game.inventory_changed.emit()

func gate_talk() -> void :
	var nm: = "Nizamiye Nöbetçisi"
	if alarm_on():
		main.hud.show_dialog(nm, "Garnizonda alarm var! Uzaklaş, yoksa ateş açarız!", [])
		return
	if main.player.vehicle != null:
		main.hud.show_dialog(nm, "Sivil araçlar garnizona giremez. Aracını dışarıda bırak.", [])
		return
	var yk: Yukumlu = main.yukumlu
	if yk != null and yk.aktif():
		main.hud.show_dialog(nm, "Sen yükümlü ersin, izin belgen yok. Birliğine dön!", [])
		return
	if yk != null and yk.celp_bekliyor() and not visiting():
		var kc: = str(Game.flags["celp"].get("durum", "")) == "kacak"
		main.hud.show_dialog(nm, "Celp belgeni göster." + (" Asker kaçağısın — teslim olursan hizmetine 1 gün eklenecek." if kc else ""), [
			["Celp belgemle teslim oluyorum (yükümlü er)", func(): yk.teslim()], ["Sonra geleceğim", Callable()]])
		return
	if visiting() or Game.flags.has("askeriye_gorevde"):
		main.hud.show_dialog(nm, "İçeri giriş kaydın var. Çıkarken emanetlerin otomatik geri verilecek.", [["Tamam", Callable()]])
		return
	if Game.wanted > 0:
		main.hud.show_dialog(nm, "Hakkında arama kaydı var (aranma seviyesi %d). Garnizona giremezsin. Uzaklaş!" % Game.wanted, [])
		return
	var ch: Array = []
	if enlisted():
		ch.append(["Göreve başla (%s)" % rank_name(), func(): _enter(true)])
	else:
		ch.append(["Ziyaretçi olarak gir (silah ve metal eşyaları teslim et)", func(): _enter(false)])
		ch.append(["Askere yazılmak istiyorum", func(): main.hud.show_dialog(nm, "Askere alma işlemleri karargâh zemin kattaki Personel Bürosu'nda. Önce ziyaretçi olarak içeri gir.", [["Ziyaretçi olarak gir", func(): _enter(false)], ["Vazgeç", Callable()]])])
	ch.append(["Vazgeç", Callable()])
	var t: = "Dur! Burası askeri bölge. Kimlik lütfen.\nSilah, bıçak, muşta, mermi ve metal aletler nizamiyede emanete alınır."
	if enlisted():
		t = "Hoş geldin %s. Kişisel eşyalarını emanete bırak, zimmetini cephanelikten al." % rank_name()
	main.hud.show_dialog(nm, t, ch)

func _enter(duty: bool) -> void :
	var names: = _deposit()
	var t: = "Emanete alınanlar: " + (", ".join(names) if not names.is_empty() else "yok") + "."
	if duty:
		Game.flags["askeriye_gorevde"] = true
		Game.flags["asker_uniforma"] = true
		var z: = ["mpt55"]
		Game.add_item("mpt55", 1, true)
		Game.mag["mpt55"] = 30
		Game.ammo["556"] = 120
		if rank() >= 4:
			Game.add_item("bora", 1, true)
			Game.mag["bora"] = 5
			Game.ammo["338"] = 20
			z.append("bora")
		Game.flags["asker_zimmet"] = z
		Game.inventory_changed.emit()
		_refresh_player_look()
		t += "\nÜniformanı giydin. Zimmet: MPT-55" + (" ve Bora" if z.size() > 1 else "") + ". Görevler için Nöbetçi Amirliği'ne uğra."
	else:
		Game.flags["askeriye_icerde"] = true
		t += "\nZiyaretçi kartın verildi. Karargâh zemin kat, içtima alanı ve poligon seyir yeri serbest; diğer yerler yasak bölge."
	main.hud.show_dialog("Nizamiye", t, [["Tamam", Callable()]])

func _leave() -> void :
	var duty: = Game.flags.has("askeriye_gorevde")
	_return_items()
	Game.flags.erase("askeriye_icerde")
	Game.flags.erase("askeriye_gorevde")
	Game.flags.erase("asker_gorev")
	_task_marker.visible = false
	if Game.flags.has("asker_uniforma"):
		Game.flags.erase("asker_uniforma")
		_refresh_player_look()
	main.hud.show_notify("Nizamiye: emanetlerin iade edildi." + (" Zimmetin teslim alındı." if duty else ""))

func _update_gate(delta: float) -> void :
	var gb: StaticBody3D = main.world.get_meta("askeriye_bariyer") if main.world.has_meta("askeriye_bariyer") else null
	if gb == null or not is_instance_valid(gb):
		return
	var pl: Node3D = main.player
	var near: = pl.global_position.distance_to(P["kapi"]) < 18.0
	var in_mil: bool = pl.vehicle != null and str(pl.vehicle.get("kind")) == "askeri"
	var yuk_sofor: bool = main.yukumlu != null and main.yukumlu.sofor_aktif()
	var ok: = (visiting() or Game.flags.has("askeriye_gorevde") or (in_mil and (enlisted() or yuk_sofor))) and not alarm_on() and (pl.vehicle == null or in_mil)
	var open: = ok and near
	_gate_k = move_toward(_gate_k, 1.0 if open else 0.0, delta * 1.5)
	gb.collision_layer = 0 if _gate_k > 0.7 else 1
	for k in 2:
		var h: = gb.get_node_or_null("Kol%d" % k) as Node3D
		if h:
			h.rotation.x = (1.0 if k == 0 else -1.0) * _gate_k * 1.45

# ---------------------------------------------------------------- etkileşim
func on_interact(data: Array) -> void :
	var kind: String = data[0]
	match kind:
		"kapi":
			gate_talk()
		"asker":
			_talk_soldier(data[1])
		"asker_ic", "asker_amir", "asker_personel", "asker_albay", "asker_komutan", "asker_yemek", "asker_revir", "asker_berber", "asker_kantin", "asker_poligon":
			var p: IndoorPerson = data[1]
			if is_instance_valid(p):
				p.face_player(4.0)
			match kind:
				"asker_personel":
					_personel(p)
				"asker_amir":
					_amir(p)
				"asker_albay", "asker_komutan":
					_komutan_talk(p)
				"asker_yemek":
					_yemek(p)
				"asker_revir":
					_revir(p)
				"asker_berber":
					_berber(p)
				"asker_kantin":
					_kantin(p)
				"asker_poligon":
					_poligon_talk(p)
				_:
					var lines: = ["Rahat asker.", "Komutanım, emredin!", "Şafak sayıyorum.", "Burada her şey kurallı."] if enlisted() else ["Ziyaretçi misiniz? Kartınız görünür olsun.", "Buyurun, yardımcı olabilir miyim?", "Yasak bölgelere girmeyin lütfen."]
					main.hud.show_dialog(p.display_name, lines.pick_random(), [])

func _talk_soldier(g: Asker) -> void :
	if not is_instance_valid(g):
		return
	g.model.look_at_point(main.player.global_position + Vector3(0, 1.6, 0))
	var t: String
	if enlisted():
		if rank() > g.rutbe:
			t = ["Emret komutanım!", "Komutanım, %s, nöbet yerinde, durum normal!" % g.gorev, "Sağ ol komutanım!"].pick_random()
		else:
			t = ["Sağ ol asker. Nöbetine dikkat et.", "Görevine dön, %s." % rank_name()].pick_random()
	else:
		t = ["Burası %s. Uzak durun." % g.gorev.to_lower(), "Ziyaretçi alanından çıkmayın.", "Kartınızı görebilir miyim?", "Askeri bölgede fotoğraf çekmek yasaktır."].pick_random()
	main.hud.show_dialog(g.npc_name, t, [])

func _personel(p: IndoorPerson) -> void :
	var nm: = p.display_name if is_instance_valid(p) else "Personel"
	if not enlisted():
		var ch: = [["Askere yazıl (Er rütbesiyle başla)", func(): _enlist(nm)], ["Şartları anlat", func():
			main.hud.show_dialog(nm, "Sözleşmeli erlik: günlük maaş %d ₺ (rütbeyle artar). Görevler: nöbet, içtima, atış eğitimi ve engel parkuru. Tecrübe topladıkça terfi edersin: Er → Onbaşı → Çavuş → ... → Yüzbaşı. Yasak bölge ihlali ya da askere saldırı ihraç sebebidir." % MAAS_TABAN, [["Askere yazıl", func(): _enlist(nm)], ["Vazgeç", Callable()]])], ["Vazgeç", Callable()]]
		main.hud.show_dialog(nm, "Askerlik şubesine hoş geldin. Sözleşmeli er alımı açık.", ch)
		return
	var s: = st()
	var r: = rank()
	var nxt: = "En yüksek rütbedesin." if r >= XP_ESIK.size() - 1 else "Sonraki rütbe (%s) için %d puan." % [rank_name(r + 1), XP_ESIK[r + 1] - int(s.get("xp", 0))]
	var t: = "Rütbe: %s · Tecrübe: %d · Günlük maaş: %d ₺\n%s" % [rank_name(), int(s.get("xp", 0)), maas(), nxt]
	main.hud.show_dialog(nm, t, [["Tamam", Callable()], ["Terhis ol (askerliği bırak)", func():
		main.hud.show_dialog(nm, "Emin misin? Rütben ve tecrüben silinir.", [["Evet, terhis ol", func(): _discharge(nm)], ["Hayır", Callable()]])]])

func maas() -> int:
	return int(st().get("maas_taban", MAAS_TABAN)) + MAAS_ARTIS * maxi(0, rank())

func _enlist(nm: String) -> void :
	if main.yukumlu != null and main.yukumlu.aktif():
		main.hud.show_dialog(nm, "Yükümlü askerliğin sürüyor. Terhiste sözleşmeli erliğe geçebilirsin.", [])
		return
	if Game.wanted > 0:
		main.hud.show_dialog(nm, "Arama kaydın var. Önce adli durumunu düzelt.", [])
		return
	Game.flags["asker"] = {"r": 0, "xp": 0, "gun": Game.day, "maas_gun": Game.day, "ictima_gun": -1}
	if main.yukumlu != null and main.yukumlu.celp_bekliyor():
		Game.flags["celp"]["durum"] = "muaf"   # sözleşmeli erlik askerlik yükümlülüğünü karşılar
	if visiting():
		Game.flags.erase("askeriye_icerde")
		Game.flags["askeriye_gorevde"] = true
		Game.flags["asker_uniforma"] = true
		Game.add_item("mpt55", 1, true)
		Game.mag["mpt55"] = 30
		Game.ammo["556"] = 120
		Game.flags["asker_zimmet"] = ["mpt55"]
		Game.inventory_changed.emit()
	_refresh_player_look()
	main.hud.show_dialog(nm, "Hayırlı olsun, Er! Üniformanı ve MPT-55 zimmetini teslim aldın.\nGörevler için Nöbetçi Amirliği'ne, maaş durumun için bana uğra. Her sabah 08:00'de içtima var.", [["Emredersiniz!", Callable()]])

func _discharge(nm: String) -> void :
	Game.flags.erase("asker")
	main.hud.show_dialog(nm, "Terhis işlemin tamamlandı. Yolun açık olsun.", [])
	if Game.flags.has("askeriye_gorevde"):
		Game.flags.erase("askeriye_gorevde")
		Game.flags["askeriye_icerde"] = true
		for id in Game.flags.get("asker_zimmet", []):
			if Game.has_item(id):
				Game.remove_item(id, 1)
		Game.flags.erase("asker_zimmet")
		Game.ammo.clear()
		Game.mag.clear()
	Game.flags.erase("asker_uniforma")
	_refresh_player_look()

func add_xp(n: int, why: String) -> void :
	if not enlisted():
		return
	var s: Dictionary = st()
	s["xp"] = int(s.get("xp", 0)) + n
	var r: = int(s.get("r", 0))
	var promoted: = false
	while r < XP_ESIK.size() - 1 and int(s["xp"]) >= XP_ESIK[r + 1]:
		r += 1
		promoted = true
	s["r"] = r
	Game.flags["asker"] = s
	main.hud.show_notify("+%d tecrübe (%s)" % [n, why])
	if promoted:
		_refresh_player_look()
		main.hud.show_dialog("Garnizon Komutanı", "Dikkat! %s rütbesine terfi ettin. Tebrikler, şerefle taşı.\nYeni günlük maaşın: %d ₺." % [rank_name(r), maas()], [["Sağ olun komutanım!", Callable()]])

func _amir(p: IndoorPerson) -> void :
	var nm: = p.display_name if is_instance_valid(p) else "Nöbetçi Amiri"
	if not enlisted():
		main.hud.show_dialog(nm, "Burası nöbetçi amirliği. Ziyaretçiler zemin katta kalsın.", [])
		return
	var cur: Dictionary = Game.flags.get("asker_gorev", {})
	if not cur.is_empty():
		main.hud.show_dialog(nm, "Önce mevcut görevini bitir: %s." % cur.get("ad", ""), [["Görevi bırak", func():
			Game.flags.erase("asker_gorev")
			_task_marker.visible = false], ["Tamam", Callable()]])
		return
	var ch: = [
		["Nöbet tut (90 sn) · +45 puan, 150 ₺", func(): _start_task("nobet")],
		["Atış eğitimi (10 isabet) · +60 puan", func(): _start_task("atis")],
		["Engel parkuru (45 sn'de bitir) · +35 puan", func(): _start_task("parkur")]]
	ch.append(["Sonra", Callable()])
	main.hud.show_dialog(nm, "%s, görev listesi hazır. Her sabah 08:00-09:00 içtima alanında yoklama var (+25 puan)." % rank_name(), ch)

func _start_task(kind: String) -> void :
	var g: = {}
	match kind:
		"nobet":
			var posts: = [Vector3(1350.0 - 5.5, 0, (P["hq"] as Rect2).end.y + 3.0), Vector3((P["kapi"] as Vector3).x + 6.0, 0, float(P["yol_z"]) + 9.0)]
			if rank() >= 4:
				posts.append(Vector3((P["cephanelik"] as Rect2).get_center().x + 5.0, 0, (P["cephanelik"] as Rect2).position.y - 9.0))
			g = {"tur": "nobet", "ad": "Nöbet", "pos": posts.pick_random(), "kalan": 90.0}
		"atis":
			g = {"tur": "atis", "ad": "Atış eğitimi", "pos": P["atis_hatti"] + Vector3(0, 0, 10.0), "isabet": 0}
		"parkur":
			var r: Rect2 = P["parkur"]
			g = {"tur": "parkur", "ad": "Engel parkuru", "pos": Vector3(r.get_center().x, 0, r.position.y + 1.5)}
	Game.flags["asker_gorev"] = g
	_task_marker.text = "▼ " + str(g["ad"]).to_upper()
	_task_marker.global_position = (g["pos"] as Vector3) + Vector3(0, 3.2, 0)
	_task_marker.visible = true
	main.hud.show_notify("Görev: %s — işaretli yere git." % g["ad"])

func _albay_talk(p: IndoorPerson) -> void :
	var nm: = p.display_name if is_instance_valid(p) else "Albay"
	if enlisted():
		main.hud.show_dialog(nm, "%s! Garnizon senin gibi askerlerle ayakta. Görevlerine devam et, terfin yakındır." % rank_name(), [["Sağ olun komutanım!", Callable()]])
	else:
		main.hud.show_dialog(nm, "Bu kata nasıl girdiniz? Derhal aşağı inin!", [])

func _yemek(p: IndoorPerson) -> void :
	var nm: = p.display_name if is_instance_valid(p) else "Yemekhane"
	if enlisted():
		var tok: = Game.health > 90.0
		Game.health = 100.0
		Game.stamina = 100.0
		Game.vucut_ekle(0.05 if tok else 0.025, 0.0)
		main.hud.show_dialog(nm, "Bugün kuru fasulye, pilav, cacık. Afiyet olsun! (Can ve dayanıklılık doldu.)" + ("\nTok karnına yedin; kilo alıyorsun." if tok else ""), [])
	else:
		main.hud.show_dialog(nm, "Yemekhane personel içindir. Kantine buyurun.", [])

func _revir(p: IndoorPerson) -> void :
	var nm: = p.display_name if is_instance_valid(p) else "Revir"
	if Game.health >= 99.0:
		main.hud.show_dialog(nm, "Sapasağlamsın. İstirahat yok!", [])
		return
	var price: = 0 if enlisted() else 120
	main.hud.show_dialog(nm, "Pansuman yapalım." + (" Sivil muayene ücreti %d ₺." % price if price > 0 else ""), [["Tedavi ol", func():
		if price > 0 and not Game.spend(price, "Revir"):
			return
		Game.health = 100.0
		main.hud.show_notify("Revir: yaraların sarıldı, can doldu.")], ["Vazgeç", Callable()]])

func _berber(p: IndoorPerson) -> void :
	var nm: = p.display_name if is_instance_valid(p) else "Berber"
	main.hud.show_dialog(nm, "Asker tıraşı ister misin? Sıfır numara, sakal yok.", [["Tıraş ol (" + ("ücretsiz" if enlisted() else "40 ₺") + ")", func():
		if not enlisted() and not Game.spend(40, "Asker tıraşı"):
			return
		Game.flags["sac_modeli"] = "buzz"
		Game.flags["sakal"] = ""
		_refresh_player_look()
		main.hud.show_notify("Asker tıraşı oldun.")], ["Vazgeç", Callable()]])

func _kantin(p: IndoorPerson) -> void :
	var nm: = p.display_name if is_instance_valid(p) else "Kantin"
	var ch: Array = []
	for it in [["cay", "Çay", 5], ["ayran", "Ayran", 10], ["cikolata", "Çikolata", 15]]:
		if Game.ITEMS.has(it[0]):
			var id: String = it[0]
			var fy: int = it[2]
			ch.append(["%s (%d ₺)" % [it[1], fy], func():
				if Game.spend(fy, "Kantin"):
					Game.add_item(id, 1)])
	ch.append(["Vazgeç", Callable()])
	main.hud.show_dialog(nm, "Kantin fiyatları askerî, hesaplı!", ch)

func _poligon_talk(p: IndoorPerson) -> void :
	var nm: = p.display_name if is_instance_valid(p) else "Atış Çavuşu"
	var g: Dictionary = Game.flags.get("asker_gorev", {})
	if g.get("tur", "") == "atis":
		main.hud.show_dialog(nm, "İsabet: %d/10. Şeridine geç, nişan al (sağ tık), ateş et." % int(g.get("isabet", 0)), [])
	elif enlisted():
		main.hud.show_dialog(nm, "Atış eğitimi için Nöbetçi Amirliği'nden görev al.", [])
	else:
		main.hud.show_dialog(nm, "Sivillere atış yok. Seyir yerinden izleyebilirsin.", [])

# ---------------------------------------------------------------- görev takibi
func _update_task(delta: float) -> void :
	if not enlisted():
		return
	var pl: Node3D = main.player
	var s: Dictionary = st()
	# günlük maaş
	if int(s.get("maas_gun", Game.day)) < Game.day:
		var gun: = Game.day - int(s.get("maas_gun", Game.day))
		s["maas_gun"] = Game.day
		Game.flags["asker"] = s
		Game.add_money(maas() * gun, "Asker maaşı")
		main.hud.show_notify("Asker maaşı yattı: %d ₺" % (maas() * gun))
	# içtima
	var pr: Rect2 = P["ictima"]
	if Game.day_time >= 8.0 and Game.day_time < 9.0 and int(s.get("ictima_gun", -1)) != Game.day and pr.has_point(Vector2(pl.global_position.x, pl.global_position.z)):
		s["ictima_gun"] = Game.day
		Game.flags["asker"] = s
		add_xp(25, "Sabah içtiması")
	var g: Dictionary = Game.flags.get("asker_gorev", {})
	if g.is_empty():
		_gorev_lbl.visible = false
		return
	if str(g["tur"]) in KOMUTAN_GOREV_TURLERI:
		_update_cmd_mission(g, delta)
		return
	match str(g["tur"]):
		"nobet":
			var d: = Vector2(pl.global_position.x, pl.global_position.z).distance_to(Vector2(g["pos"].x, g["pos"].z))
			if d < 3.0:
				g["kalan"] = float(g["kalan"]) - delta
				_nobet_t -= delta
				if _nobet_t <= 0.0:
					_nobet_t = 15.0
					main.hud.show_notify("Nöbet: %d sn kaldı." % int(g["kalan"]))
				if float(g["kalan"]) <= 0.0:
					_finish_task(45, 150)
					return
			Game.flags["asker_gorev"] = g
		"atis":
			var eq: = Game.equipped
			var m: = Game.mag_of(eq) if Game.is_gun(eq) else -1
			if eq == _last_eq and m >= 0 and _last_mag >= 0 and m < _last_mag:
				if _shot_hits_target():
					g["isabet"] = int(g.get("isabet", 0)) + 1
					main.hud.show_notify("İsabet! %d/10" % int(g["isabet"]))
					Game.flags["asker_gorev"] = g
					if int(g["isabet"]) >= 10:
						_finish_task(60, 0)
			_last_eq = eq
			_last_mag = m
		"parkur":
			var r: Rect2 = P["parkur"]
			var v: = Vector2(pl.global_position.x, pl.global_position.z)
			if _parkur_t < 0.0:
				if r.has_point(v) and v.y < r.position.y + 3.0:
					_parkur_t = 0.0
					main.hud.show_notify("Parkur başladı! 45 saniye içinde sonuna koş.")
			else:
				_parkur_t += delta
				if v.y > r.end.y - 3.0 and r.grow(2.0).has_point(v):
					var ok: = _parkur_t <= 45.0
					main.hud.show_notify("Parkur süresi: %.1f sn" % _parkur_t)
					_parkur_t = -1.0
					if ok:
						_finish_task(35, 0)
					else:
						main.hud.show_notify("Süre aşıldı! Başa dön ve tekrar dene.")
				elif _parkur_t > 90.0 or not r.grow(6.0).has_point(v):
					_parkur_t = -1.0

func _shot_hits_target() -> bool:
	var cam: Camera3D = main.cam.camera
	var from: = cam.global_position
	var dir: = - cam.global_transform.basis.z
	var q: = PhysicsRayQueryParameters3D.create(from, from + dir * 200.0, 1)
	q.exclude = [main.player.get_rid()]
	var hit: Dictionary = main.player.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return false
	var hp: Vector3 = hit["position"]
	for h in AskeriyeBuilder.hedefler():
		var c: Vector3 = h[0]
		if absf(hp.x - c.x) < 0.35 and absf(hp.y - c.y) < 0.6 and absf(hp.z - c.z) < 0.5:
			return true
	return false

func _finish_task(xp: int, money: int) -> void :
	var g: Dictionary = Game.flags.get("asker_gorev", {})
	Game.flags.erase("asker_gorev")
	_task_marker.visible = false
	_gorev_lbl.visible = false
	if money > 0:
		Game.add_money(money, "Askerî görev")
	main.hud.show_notify("Görev tamamlandı: %s" % g.get("ad", ""))
	match str(g.get("tur", "")):
		"parkur":
			Game.vucut_ekle(-0.03, 0.03)
		"nobet":
			Game.vucut_ekle(-0.005, 0.0)
	add_xp(xp, str(g.get("ad", "")))

# ---------------------------------------------------------------- park hâlindeki askerî araçlar
var vehicles: Array = []
func _spawn_vehicles() -> void :
	var pk: Rect2 = P["otopark"]
	var list: = [["askeri_jip", 0], ["askeri_jip", 1], ["askeri_jip", 2], ["askeri_kamyon", 4], ["askeri_kamyon", 6],
		["zirhli_arac", 9], ["zirhli_arac", 11], ["askeri_jip", 13]]
	for it in list:
		var row: int = 0 if int(it[1]) < 8 else 1
		var slot: int = int(it[1]) % 8
		var x: = pk.position.x + 9.0 + row * 38.0
		var z: = pk.position.y + 6.5 + slot * 10.0
		var c: Car = main.spawn_car(Vector3(x, 0.3, z), PI * 0.5, "askeri", Color(0.26, 0.29, 0.16), "", str(it[0]))
		c.mode = Car.Mode.PARKED
		vehicles.append(c)

# ---------------------------------------------------------------- devriye cipi
func _spawn_jeep() -> void :
	var mesh: ArrayMesh = load("res://assets/models/askeri/askeri_jip.res")
	if mesh == null:
		return
	_jeep = AnimatableBody3D.new()
	_jeep.name = "DevriyeCipi"
	_jeep.sync_to_physics = false
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	_jeep.add_child(mi)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(2.0, 1.8, 4.6)
	cs.shape = bs
	cs.position = Vector3(0, 1.0, 0)
	_jeep.add_child(cs)
	var drv: = HumanModel.new()
	_jeep.add_child(drv)
	drv.setup_appearance(asker_look(1, 999, "asker_bere"))
	drv.position = Vector3(-0.42, 0.42, 0.05)
	drv.set_pose("drive")
	var lf: = SpotLight3D.new()
	lf.position = Vector3(0, 0.9, 2.4)
	lf.spot_range = 22.0
	lf.spot_angle = 35.0
	lf.light_energy = 0.0
	_jeep.add_child(lf)
	main.world.night_lights.append(lf)
	var gz: float = P["yol_z"]
	_jeep_path = [Vector3(1306.0, 0, gz + 3.0), Vector3(1306.0, 0, -108.5), Vector3(1392.0, 0, -108.5), Vector3(1392.0, 0, gz - 3.0)]
	main.add_child(_jeep)
	_jeep.global_position = _jeep_path[0]

func _update_jeep(delta: float) -> void :
	if _jeep == null or not is_instance_valid(_jeep):
		return
	var tgt: Vector3 = _jeep_path[_jeep_i % _jeep_path.size()]
	var pos: = _jeep.global_position
	var to: = tgt - pos
	to.y = 0
	if to.length() < 0.5:
		_jeep_i += 1
		_jeep_wait = 2.0
		return
	if _jeep_wait > 0.0:
		_jeep_wait -= delta
	var fwd: = to.normalized()
	var want_yaw: = atan2(fwd.x, fwd.z)
	var yaw: = lerp_angle(_jeep.rotation.y, want_yaw, minf(1.0, delta * 2.5))
	var turning: = absf(angle_difference(_jeep.rotation.y, want_yaw)) > 0.2
	var blocked: bool = main.player.global_position.distance_to(pos + fwd * 4.0) < 3.5 or alarm_on()
	var spd: = 0.0 if (blocked or _jeep_wait > 0.0) else (2.0 if turning else 6.0)
	_jeep.global_transform = Transform3D(Basis(Vector3.UP, yaw), pos + fwd * minf(spd * delta, to.length()))

# ---------------------------------------------------------------- döngü
func _process(delta: float) -> void :
	if P.is_empty() or main == null or main.player == null or not main.get("_started"):
		return
	var pl: Node3D = main.player
	var c: Rect2 = P["alan"]
	var dist: = Vector2(pl.global_position.x, pl.global_position.z).distance_to(c.get_center())
	if not _spawned and dist < 260.0:
		_spawn_all()
	elif _spawned and dist > 420.0:
		_despawn()
	# kapıdan çıkınca (ya da garnizondan uzakta yüklenince) emanet iadesi
	var cmd_g: Dictionary = Game.flags.get("asker_gorev", {})
	var cmd_on: bool = not cmd_g.is_empty() and str(cmd_g.get("tur", "")) in KOMUTAN_GOREV_TURLERI
	if cmd_on:
		# komutan görevi dışarıda sürer: kapıdan çıkmak zimmeti bozmaz
		if inside_base(pl.global_position):
			_girdi = true
		if not _spawned:
			_check_t -= delta
			if _check_t <= 0.0:
				_check_t = 0.25
				_update_task(0.25)
			return
	elif visiting() or Game.flags.has("askeriye_gorevde"):
		if inside_base(pl.global_position):
			_girdi = true
		elif (_girdi and pl.global_position.x < float((P["kapi"] as Vector3).x) - 3.0) or dist > 300.0:
			_girdi = false
			_leave()
	if not _spawned:
		return
	_update_gate(delta)
	_update_jeep(delta)
	_check_t -= delta
	if _check_t <= 0.0:
		_check_t = 0.25
		_check_zones(0.25)
		_update_task(0.25)
		_patrols()

func _patrols() -> void :
	for g in members:
		if not is_instance_valid(g) or not g.has_meta("rota") or g.state != NPC.S.AT_PLACE:
			continue
		var rota: Array = g.get_meta("rota")
		var i: int = g.get_meta("ri", 0)
		var tp: Vector3 = rota[i % rota.size()]
		if g.global_position.distance_to(tp) < 2.0:
			g.set_meta("ri", i + 1)
			tp = rota[(i + 1) % rota.size()]
		g.post = tp

func _despawn() -> void :
	for g in members:
		if is_instance_valid(g):
			main.remove_npc(g)
	members.clear()
	for p in people:
		if is_instance_valid(p):
			p.queue_free()
	people.clear()
	for c in vehicles:
		if is_instance_valid(c) and c != main.player.vehicle:
			main.remove_car(c)
	vehicles.clear()
	if _jeep and is_instance_valid(_jeep):
		_jeep.queue_free()
	_jeep = null
	_spawned = false
	_name_i = 0


# ================================================================ KOMUTAN GÖREVLERİ
## Komutanlar oyuncuya rütbesine göre görev verir. Görev durumu Game.flags["asker_gorev"] (kayda girer).
const KOMUTAN_GOREV_TURLERI: = ["devriye", "evrak", "malzeme", "konvoy", "kesif", "kacakci"]
const KOMUTAN_GOREVLER: = {
	"yuzbasi": ["devriye", "malzeme"],
	"albay": ["evrak", "kacakci"],
	"yarbay": ["konvoy"],
	"binbasi": ["kesif", "kacakci"]}
const GOREV_BILGI: = {
	"devriye": {"ad": "Şehir devriyesi", "r": 0, "xp": 70, "para": 350,
		"metin": "Otoparktan bir askerî araç al, Sahilkent'teki 4 kontrol noktasından geç ve garnizona dön."},
	"malzeme": {"ad": "Mühimmat taşıma", "r": 0, "xp": 55, "para": 200,
		"metin": "Cephanelik kapısındaki sandıkları atış poligonuna taşı. Üç sefer."},
	"evrak": {"ad": "Gizli evrak teslimi", "r": 1, "xp": 90, "para": 500,
		"metin": "Mühürlü zarfı Sahilkent'teki irtibat noktasına teslim et, sonra bana rapor ver."},
	"konvoy": {"ad": "Lojistik konvoyu", "r": 2, "xp": 120, "para": 700,
		"metin": "Askerî kamyonla Sahilkent'teki depoya malzeme götür ve 6 dakika içinde otoparka geri getir."},
	"kesif": {"ad": "Sahil keşfi", "r": 1, "xp": 80, "para": 400,
		"metin": "Garnizon kıyısındaki 3 gözetleme noktasına yaya git, her birinde 3 saniye gözetle ve rapor ver."},
	"kacakci": {"ad": "Kaçakçı operasyonu", "r": 2, "xp": 160, "para": 1100,
		"metin": "Güney kıyısına çıkan silahlı kaçakçıları etkisiz hâle getir. Dikkatli ol, ateş açacaklar."}}

func _komutan_talk(p: IndoorPerson) -> void :
	var key: String = p.get_meta("komutan", "albay") if is_instance_valid(p) else "albay"
	var nm: = p.display_name if is_instance_valid(p) else "Komutan"
	if not enlisted():
		if key == "albay":
			main.hud.show_dialog(nm, "Bu kata nasıl girdiniz? Derhal aşağı inin!", [])
		else:
			main.hud.show_dialog(nm, "Sivillerle görev konuşmam. Personel bürosuna buyurun.", [])
		return
	var cur: Dictionary = Game.flags.get("asker_gorev", {})
	if not cur.is_empty():
		var ch0: = [["Emredersiniz, devam ediyorum.", Callable()]]
		if str(cur.get("veren", "")) == key and str(cur.get("tur", "")) == "evrak" and int(cur.get("adim", 0)) == 1:
			ch0 = [["Komutanım, evrak teslim edildi!", func(): _finish_cmd()]]
		ch0.append(["Görevi bırakmak istiyorum", func():
			_cmd_cleanup()
			Game.flags.erase("asker_gorev")
			_task_marker.visible = false
			_gorev_lbl.visible = false
			main.hud.show_notify("Görev iptal edildi.")])
		main.hud.show_dialog(nm, "Önce mevcut görevini bitir asker: %s.\n%s" % [cur.get("ad", ""), _adim_metni(cur)], ch0)
		return
	var ch: Array = []
	for tur in KOMUTAN_GOREVLER.get(key, []):
		var bi: Dictionary = GOREV_BILGI[tur]
		if rank() >= int(bi["r"]):
			var t2: String = tur
			ch.append(["%s · +%d puan, %d ₺" % [bi["ad"], int(bi["xp"]), int(bi["para"])], func(): _brief(nm, key, t2)])
		else:
			ch.append(["(%s — en az %s)" % [bi["ad"], rank_name(int(bi["r"]))], func(): main.hud.show_notify("Bu görev için rütben yetmiyor: en az %s." % rank_name(int(bi["r"])))])
	ch.append(["Sonra komutanım", Callable()])
	var hello: = {"albay": "Rahat, %s. Garnizonun gözü kulağı sizsiniz. Sana uygun bir iş var." % rank_name(),
		"yuzbasi": "%s, bölüğe iş çok. Seç bakalım." % rank_name(),
		"yarbay": "Lojistik planı hazır, %s. Güvenilir bir şoför lazım." % rank_name(),
		"binbasi": "Harekât merkezinden emir var, %s. Dinle." % rank_name()}
	main.hud.show_dialog(nm, hello.get(key, "Emrimi dinle."), ch)

func _brief(nm: String, key: String, tur: String) -> void :
	var bi: Dictionary = GOREV_BILGI[tur]
	main.hud.show_dialog(nm, "%s\n%s" % [str(bi["ad"]).to_upper(), bi["metin"]], [["Emredersiniz komutanım!", func(): _start_cmd_mission(key, tur, nm)], ["Vazgeç", Callable()]])

func _sahil_noktalari() -> Array:
	var out: = []
	for nm in main.world.shop_labels:
		var v: Vector3 = main.world.shop_labels[nm]
		if v.x > 600.0 and v.x < 1180.0 and v.z > -330.0 and v.z < 230.0:
			out.append([str(nm), Vector3(v.x, 0, v.z)])
	return out

func _sahil_yollari() -> Array:
	var out: = []
	for r in main.world.roads:
		var c: Vector2 = (r as Rect2).get_center()
		if c.x > 600.0 and c.x < 1180.0 and c.y > -330.0 and c.y < 230.0 and (r as Rect2).get_area() > 300.0:
			out.append(Vector3(c.x, 0, c.y))
	return out

func _start_cmd_mission(key: String, tur: String, veren_ad: String) -> void :
	var bi: Dictionary = GOREV_BILGI[tur]
	var g: = {"tur": tur, "ad": bi["ad"], "veren": key, "veren_ad": veren_ad, "adim": 0, "xp": bi["xp"], "para": bi["para"]}
	var rng: = RandomNumberGenerator.new()
	rng.randomize()
	var gate: Vector3 = P["kapi"]
	match tur:
		"devriye":
			var yollar: = _sahil_yollari()
			yollar.shuffle()
			var pts: = []
			for k in mini(4, yollar.size()):
				pts.append(yollar[k])
			pts.append(gate + Vector3(14.0, 0, 0))
			g["noktalar"] = pts
		"evrak":
			var yerler: = _sahil_noktalari()
			var y: Array = yerler.pick_random() if not yerler.is_empty() else ["İrtibat noktası", Vector3(900, 0, -40)]
			g["noktalar"] = [y[1]]
			g["yer_ad"] = y[0]
			main.hud.show_notify("Mühürlü zarf sende. Teslim yeri: %s" % y[0])
		"malzeme":
			var ar: Rect2 = P["cephanelik"]
			g["noktalar"] = [Vector3(ar.get_center().x, 0, ar.position.y - 3.5), (P["atis_hatti"] as Vector3) + Vector3(0, 0, 6.0)]
			g["sefer"] = 0
			g["tasiyor"] = false
		"konvoy":
			var yollar2: = _sahil_yollari()
			var far: Vector3 = Vector3(700, 0, 0)
			var best: = 0.0
			for v in yollar2:
				var dd: float = v.distance_to(gate)
				if dd > best and rng.randf() < 0.6:
					best = dd
					far = v
			var pk: Rect2 = P["otopark"]
			g["noktalar"] = [far, Vector3(pk.get_center().x, 0, pk.get_center().y)]
			g["sure"] = 360.0
		"kesif":
			var L: Rect2 = P["kara"]
			g["noktalar"] = [Vector3(L.position.x + 60.0, 0, L.end.y - 2.5), Vector3(L.end.x - 2.5, 0, L.get_center().y), Vector3(L.end.x - 40.0, 0, L.position.y + 2.5)]
			g["bekle"] = 0.0
		"kacakci":
			var L2: Rect2 = P["kara"]
			g["noktalar"] = [Vector3(L2.end.x - 25.0, 0, L2.end.y - 2.5)]
			g["dogdu"] = false
	Game.flags["asker_gorev"] = g
	_point_marker(g)
	main.hud.show_banner("GÖREV: " + str(bi["ad"]).to_upper(), str(bi["metin"]))

func _hedef(g: Dictionary) -> Vector3:
	var pts: Array = g.get("noktalar", [])
	var i: = int(g.get("adim", 0))
	if str(g["tur"]) == "malzeme":
		return pts[1] if bool(g.get("tasiyor", false)) else pts[0]
	if str(g["tur"]) == "evrak" and i >= 1:
		return _albay.global_position if _albay != null and is_instance_valid(_albay) else (P["komutan_masa"] as Vector3)
	if i < pts.size():
		return pts[i]
	return pts.back() if not pts.is_empty() else main.player.global_position

func _adim_metni(g: Dictionary) -> String:
	var i: = int(g.get("adim", 0))
	match str(g["tur"]):
		"devriye":
			var n: int = (g.get("noktalar", []) as Array).size()
			return "Kontrol noktası %d/%d (askerî araçla)" % [mini(i + 1, n - 1), n - 1] if i < n - 1 else "Garnizona dön"
		"evrak":
			return "Zarfı teslim et: %s" % g.get("yer_ad", "") if i == 0 else "Albaya rapor ver (komutanlık katı)"
		"malzeme":
			return ("Sandığı poligona götür" if bool(g.get("tasiyor", false)) else "Cephanelik kapısından sandık al") + " (%d/3)" % int(g.get("sefer", 0))
		"konvoy":
			return ("Kamyonla depoya git" if i == 0 else "Kamyonu otoparka getir") + " · %d sn" % int(g.get("sure", 0.0))
		"kesif":
			return "Gözetleme noktası %d/3" % mini(i + 1, 3)
		"kacakci":
			return "Kaçakçılar: %d kaldı" % kacakcilar.size() if bool(g.get("dogdu", false)) else "Güney kıyısına git"
	return ""

func _point_marker(g: Dictionary) -> void :
	var h: = _hedef(g)
	_task_marker.text = "▼ " + str(g["ad"]).to_upper()
	_task_marker.global_position = h + Vector3(0, 3.5, 0)
	_task_marker.visible = true

func _update_cmd_mission(g: Dictionary, delta: float) -> void :
	var pl: Node3D = main.player
	var pos: = pl.global_position
	if pl.vehicle != null and is_instance_valid(pl.vehicle):
		pos = (pl.vehicle as Node3D).global_position
	var h: = _hedef(g)
	var d: = Vector2(pos.x, pos.z).distance_to(Vector2(h.x, h.z))
	var veh: Node = pl.vehicle
	var in_mil: bool = veh != null and str(veh.get("kind")) == "askeri"
	var i: = int(g.get("adim", 0))
	match str(g["tur"]):
		"devriye":
			var n: int = (g["noktalar"] as Array).size()
			if d < 9.0:
				if not in_mil:
					if fmod(Time.get_ticks_msec() / 1000.0, 3.0) < 0.26:
						main.hud.show_notify("Devriye askerî araçla yapılır!")
				else:
					g["adim"] = i + 1
					if i + 1 >= n:
						Game.flags["asker_gorev"] = g
						_finish_cmd()
						return
					main.hud.show_notify("Kontrol noktası tamam. Sıradaki noktaya geç.")
		"evrak":
			if i == 0 and d < 7.0:
				g["adim"] = 1
				main.hud.show_notify("Zarf teslim edildi. Albaya rapor ver.")
		"malzeme":
			if d < 3.5 and pl.vehicle == null:
				if not bool(g["tasiyor"]):
					g["tasiyor"] = true
					main.hud.show_notify("Mühimmat sandığını aldın. Poligona götür.")
				else:
					g["tasiyor"] = false
					g["sefer"] = int(g["sefer"]) + 1
					Game.vucut_ekle(-0.008, 0.008)
					if int(g["sefer"]) >= 3:
						Game.flags["asker_gorev"] = g
						_finish_cmd()
						return
					main.hud.show_notify("Sandık teslim (%d/3). Cephaneliğe dön." % int(g["sefer"]))
		"konvoy":
			g["sure"] = float(g["sure"]) - delta
			if float(g["sure"]) <= 0.0:
				_cmd_fail("Süre doldu! Konvoy gecikti.")
				return
			var truck: bool = in_mil and str(veh.get("model_id")) == "askeri_kamyon"
			if d < 10.0:
				if not truck:
					if fmod(Time.get_ticks_msec() / 1000.0, 3.0) < 0.26:
						main.hud.show_notify("Konvoy askerî kamyonla yapılır!")
				elif i == 0:
					g["adim"] = 1
					main.hud.show_notify("Malzeme indirildi. Kamyonu otoparka geri getir.")
				else:
					Game.flags["asker_gorev"] = g
					_finish_cmd()
					return
		"kesif":
			if d < 3.0 and pl.vehicle == null:
				g["bekle"] = float(g["bekle"]) + delta
				if float(g["bekle"]) >= 3.0:
					g["bekle"] = 0.0
					g["adim"] = i + 1
					main.hud.show_notify(["Kıyı temiz, şüpheli hareket yok.", "Ufukta balıkçı teknesi, normal.", "Sahil boş, rapor verildi."][mini(i, 2)])
					if i + 1 >= 3:
						Game.flags["asker_gorev"] = g
						_finish_cmd()
						return
			else:
				g["bekle"] = 0.0
		"kacakci":
			if bool(g["dogdu"]) and kacakcilar.is_empty():
				g["dogdu"] = false   # kayıttan yüklendi: kaçakçılar yeniden çıkar
			if not bool(g["dogdu"]) and d < 110.0:
				g["dogdu"] = true
				_spawn_kacakcilar(h)
				main.hud.show_banner("TEMAS!", "Kaçakçılar seni gördü!", Color(1, 0.35, 0.25))
	Game.flags["asker_gorev"] = g
	if int(g.get("adim", 0)) != i or str(g["tur"]) == "malzeme":
		_point_marker(g)
	_gorev_lbl.text = "★ %s: %s  ·  %d m" % [g["ad"], _adim_metni(g), int(d)]
	_gorev_lbl.visible = true

func _finish_cmd() -> void :
	var g: Dictionary = Game.flags.get("asker_gorev", {})
	_cmd_cleanup()
	main.hud.show_dialog(str(g.get("veren_ad", "Komutan")), "Aferin %s! %s başarıyla tamamlandı. Sicilin işlendi." % [rank_name(), g.get("ad", "Görev")], [["Sağ olun komutanım!", Callable()]])
	_finish_task(int(g.get("xp", 50)), int(g.get("para", 0)))

func _cmd_fail(why: String) -> void :
	_cmd_cleanup()
	Game.flags.erase("asker_gorev")
	_task_marker.visible = false
	_gorev_lbl.visible = false
	main.hud.show_banner("GÖREV BAŞARISIZ", why, Color(1, 0.35, 0.25))

func _cmd_cleanup() -> void :
	for k in kacakcilar:
		if is_instance_valid(k):
			main.remove_npc(k)
	kacakcilar.clear()

func _spawn_kacakcilar(c: Vector3) -> void :
	var guns: = ["tarama", "tabanca", "tarama", "pompali"]
	for k in 4:
		var pos: = c + Vector3(-6.0 + k * 4.0, 0.2, -1.0 + (k % 2) * 1.5)
		var g: = Asker.new()
		g.askeriye = self
		g.dusman = true
		g.gang = "kacakci"
		g.npc_id = "kacakci_%d" % k
		g.setup_identity({"npc_name": "Kaçakçı", "role": "kacakci", "group": "kacakci",
			"traits": {"cesaret": 0.8, "saldirganlik": 0.9, "sabir": 0.4, "sosyal": 0.2},
			"wealth": 0.3, "home": pos, "schedule": []}, {"gender": "m", "top": [Color(0.12, 0.12, 0.13), Color(0.25, 0.2, 0.15), Color(0.18, 0.22, 0.28)][k % 3],
			"bottom": Color(0.16, 0.18, 0.25), "hair": "short", "beard": k % 2 == 0, "build": 1.1})
		g.weapon = ""
		g.gun = guns[k]
		g.health = 110.0
		g.post = pos
		g.fixed_post = false
		g.zone = "Kıyı"
		g.territory = self
		g.player = main.player
		g.main = main
		main.add_child(g)
		g.global_position = pos
		g.model.set_weapon(g.gun)
		g.set_state(NPC.S.AT_PLACE)
		main.npcs.append(g)
		kacakcilar.append(g)
		g.provoke(600.0)

func _kacakci_dustu() -> void :
	var g: Dictionary = Game.flags.get("asker_gorev", {})
	if str(g.get("tur", "")) != "kacakci":
		return
	if kacakcilar.is_empty():
		_finish_cmd()
	else:
		main.hud.show_notify("Kaçakçı etkisiz! %d kaldı." % kacakcilar.size())
