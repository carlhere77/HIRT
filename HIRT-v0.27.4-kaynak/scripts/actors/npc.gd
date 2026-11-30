class_name NPC
extends CharacterBody3D



enum S{ROUTINE, AT_PLACE, CHAT, DIALOG, WATCH, FLEE, CALL, CONFRONT, FIGHT, INTERVENE, DOWN, HOME, TAUNT, SURRENDER, DEAD, FOLLOW, ALERT, HELP}
const STATE_NAMES: = ["Rutin", "Mekânda", "Sohbet", "Konuşma", "İzliyor", "Kaçıyor", "Polisi arıyor", "Üstüne geliyor", 
	"Kavga", "Araya giriyor", "Yerde", "Evde", "Sataşıyor", "Teslim", "Ölü", "Ekipte", "Arıyor"]


var npc_id: = ""
var npc_name: = "Komşu"
var role: = "evhanimi"
var group: = "sakinler"
var story_action: = ""
var traits: = {"cesaret": 0.5, "saldirganlik": 0.3, "sabir": 0.5, "sosyal": 0.5}
var wealth: = 0.5
var friends: Array = []
var home: Vector3 = Vector3.ZERO
var work: Vector3 = Vector3.INF
var work_yaw: = 0.0
var schedule: Array = []


var moral: = 60.0
var korku: = 10.0
var ofke: = 5.0
var guven: = 45.0
var saygi: = 40.0
var memory: Array = []
var gave_money_day: = -1
var asked_today: = 0
var last_social_day: = -1
var hostile_to_player: = false
# v0.45.0: günlük ruh hali (her gün yeniden belirlenir, Neighborhood atar) ve bize bakış
var ruh: = "huzurlu"
var base_speed: = -1.0
var recent_lines: Array = []


var state: int = S.ROUTINE
var state_t: = 0.0
var model: HumanModel
var player: Node3D
var main: Node
var interact: Interactable
var bubble: Label3D
var health: = 100.0
var lod: = 0
var visible_on_screen: = true
var _path: PackedVector3Array = PackedVector3Array()
var _path_i: = 0
var _place: = ""
var _seat: Variant = null
var _sense_t: = 0.0
var _stuck_t: = 0.0
var _side_t: = 0.0
var _last_pos: = Vector3.ZERO
var _chat_with: NPC = null
var _chat_cd: = 0.0
var _greet_cd: = 0.0
var _flee_from: = Vector3.ZERO
var _attack_cd: = 1.0
var _windup: = -1.0
var _punch_i: = randi() % 4
var _block_t: = 0.0
var _call_event: Dictionary = {}
var _fight_target: Node3D = null
var _surrender_t: = 0.0
var _speed: = 1.3
var _seated: = false

var weapon: = ""
var is_crew: = false
var crew_gun: = ""   # ekip üyesine verilen silah (Necmi çatışması)
var crew_ammo: = -1
var riding: Node3D = null   # v0.28.0: oyuncunun arabasında yolcu
var sag_kol: = false  # v0.27.9: -1 sınırsız; Yokuşbaşı kapısında 100 mermi
var _cg_aim: = -1.0
var _cg_cd: = 0.5
var dormant: = false


var crew_hosp: = -1.0
const CREW_DOWN_T: = 4.0
const CREW_HOSP_T: = 50.0
var faction: = ""
var _dead_t: = 0.0
var _crew_slot: = 0
var crew_hold: = Vector3.INF
var crew_stance: = "saldir"

var _dodge_t: = 0.0
var _side_sign: = 1.0
var _stuck_n: = 0
var _knock: = Vector3.ZERO
# v0.64.0: gelişmiş dövüş — bölgesel yaralanma, geçici yere düşme, yakalanma
var inj: = StaminaSystem.new()
var _floor_t: = 0.0
var _floor_total: = 0.0
var _held_by: Node3D = null
var _held_t: = 0.0
var _move: Dictionary = {}
var _dodge_dir: = Vector3.ZERO
var _strafe: = 1.0
var _strafe_t: = 0.0
var _was_blocking: = false
var _flee_planned: = false
var _cower_t: = 0.0
var _rage: = false
# v0.46.1: dövüş derinliği — denge (poise), sersemleme, seri vuruş, aldatma, ceza, savunma okuma
var poise: = 100.0
var _poise_t: = 0.0
var stun_t: = 0.0
var _stun_lbl: Label3D = null
var _chain_left: = 0
var _feint: = false
var _heavy_next: = false
var _watch_block: = 0.0
var _punish_cd: = 0.0
var _read: = 0.0
var _retreat_t: = 0.0
var _retarget_c: = 0.0
var _chain_n: = 0
var _car_check: = 0.0
# v0.74.0: kaza/olay tepkileri
## v0.75.0: ekip üyeleri her darbeden yarım hasar alır = canları iki katı dayanır
const CREW_DMG_MULT: = 0.5
const ACCIDENT_TYPES: = ["arac_carp", "kaza", "arac_kaza"]
var _help_target: Node3D = null
var _help_role: = 0   # 0 bakıyor, 1 ambulans arıyor, 2 başında çömelmiş
var _help_arrived: = false
var _hit_by_ai: = false
var _point_cd: = 0.0
var _crime_seen_day: = -10
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

signal said(npc: NPC, text: String)
const GENC_SELAM: = ["Selam abi!", "Naber reis?", "Abi Köşe'ye gel, çay demledik.", "Eyvallah abi, mahalle sağlam.", 
	"Hırt abi geldi lan, kalkın!", "Abi bir işin olursa ıslık çal yeter.", "Abi Çakallar'dan biri bizim sokağa girdi, haberin olsun.", 
	"Reis, akşam Köşe'de ateş yakıyoruz.", "Abi ekibe ne zaman alıyorsun beni?"]

func setup_identity(d: Dictionary, appearance: Dictionary) -> void :
	for k in d:
		set(k, d[k])
	model = HumanModel.new()
	add_child(model)
	model.setup_appearance(appearance)

	guven = 40.0 + traits["sosyal"] * 20.0
	saygi = 35.0 + (1.0 - traits["saldirganlik"]) * 10.0
	if group == "gencler":

		guven = 58.0 + traits["sosyal"] * 18.0
		saygi = 52.0 + traits["cesaret"] * 10.0
	korku = 5.0 + (1.0 - traits["cesaret"]) * 10.0
	_speed = randf_range(1.15, 1.5) * (0.75 if appearance.get("age", "") == "yasli" else 1.0)

func _ready() -> void :

	_skip_n = randi() % 4
	_anim_phase = randi() % 2
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	collision_layer = 1 << 3
	collision_mask = 1 | (1 << 1) | (1 << 3)
	var cs: = CollisionShape3D.new()
	var cap: = CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.75
	cs.shape = cap
	cs.position = Vector3(0, 0.88, 0)
	add_child(cs)
	bubble = Label3D.new()
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.font_size = 30
	bubble.pixel_size = 0.0075
	bubble.outline_size = 10
	bubble.position = Vector3(0, 2.45, 0)
	bubble.modulate = Color(1, 1, 1, 0)
	bubble.no_depth_test = false
	bubble.width = 380
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	bubble.visibility_range_end = 45.0
	bubble.visible = false
	bubble.visibility_range_begin = 3.6
	bubble.visibility_range_begin_margin = 1.2
	bubble.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_child(bubble)
	var vis: = VisibleOnScreenNotifier3D.new()
	vis.aabb = AABB(Vector3(-0.5, 0, -0.5), Vector3(1, 2.2, 1))
	vis.screen_entered.connect( func(): visible_on_screen = true)
	vis.screen_exited.connect( func(): visible_on_screen = false)
	add_child(vis)
	_last_pos = global_position


func personality_class() -> String:
	if traits["cesaret"] < 0.35:
		return "korkak"
	if traits["saldirganlik"] > 0.6:
		return "sert"
	if traits["sabir"] > 0.65:
		return "sakin"
	return "normal"

func mood_class() -> String:
	if ofke > 55.0:
		return "ofkeli"
	if korku > 55.0:
		return "tedirgin"
	if guven > 60.0:
		return "dostane"
	return "notr"

func mood_text() -> String:
	match mood_class():
		"ofkeli": return "Öfkeli görünüyor"
		"tedirgin": return "Tedirgin görünüyor"
		"dostane": return "Samimi davranıyor"
	return "Mesafeli"

const RUH_TEXT: = {"neseli": "Neşeli", "huzurlu": "Huzurlu", "keyifsiz": "Keyifsiz", "yorgun": "Yorgun", "endiseli": "Endişeli",
	"sinirli": "Sinirli", "huzunlu": "Hüzünlü", "heyecanli": "Heyecanlı"}

func ruh_text() -> String:
	return RUH_TEXT.get(ruh, "Huzurlu")

## Oyuncuya bakış puanı (0…100): güven ve saygı artırır, öfke ve korku düşürür, mahalle itibarı az etkiler
func attitude_score() -> float:
	var a: = guven * 0.55 + saygi * 0.45 - ofke * 0.6 - korku * 0.12 + float(Game.rep_mahalle) * 0.12
	if hostile_to_player:
		a -= 25.0
	return clampf(a, 0.0, 100.0)

## v0.47.0: hikâyenin ana karakterleri (Kara Cemil, Çakal Necmi) ruh hali/bakış sistemine girmez
func no_mood() -> bool:
	return npc_id in ["cemil", "necmi"] or npc_name in ["Kara Cemil", "Çakal Necmi"]

func attitude_class() -> String:
	if no_mood():
		return "mesafeli"
	var a: = attitude_score()
	if a < 18.0:
		return "dusman"
	if a < 34.0:
		return "soguk"
	if a < 52.0:
		return "mesafeli"
	if a < 68.0:
		return "sicak"
	return "hayran"

func attitude_text() -> String:
	return {"dusman": "Düşmanca", "soguk": "Soğuk", "mesafeli": "Mesafeli", "sicak": "Sıcak", "hayran": "Hayran"}[attitude_class()]

func role_text() -> String:
	return {"esnaf": "Esnaf", "emekli": "Emekli", "genc": "Genç", "isci": "İşçi", "ogrenci": "Öğrenci", 
		"evhanimi": "Ev hanımı", "polis": "Polis"}.get(role, role)

func is_busy() -> bool:
	return state in [S.DIALOG, S.FIGHT, S.DOWN, S.HOME, S.FLEE, S.CALL, S.SURRENDER, S.DEAD, S.FOLLOW, S.ALERT]

func is_alive() -> bool:
	return state != S.DEAD

func is_neutralized() -> bool:
	return state == S.DEAD or state == S.DOWN

func is_available_for_talk() -> bool:
	return state != S.HOME and state != S.DOWN and state != S.DEAD and visible


func change(k: float, o: float, g: float, s: float, m: float = 0.0) -> void :
	korku = clampf(korku + k, 0.0, 100.0)
	ofke = clampf(ofke + o, 0.0, 100.0)
	guven = clampf(guven + g, 0.0, 100.0)
	saygi = clampf(saygi + s, 0.0, 100.0)
	moral = clampf(moral + m, 0.0, 100.0)

	if k > 0.0:
		guven = clampf(guven - k * 0.3, 0.0, 100.0)
	if ofke > 70.0 and traits["saldirganlik"] > 0.5:
		hostile_to_player = true

func remember(t: String, w: float, heard: bool = false) -> void :
	for m in memory:
		if m["t"] == t and m["d"] == Game.day:
			m["w"] = minf(3.0, m["w"] + w)
			return
	memory.append({"t": t, "d": Game.day, "w": w, "h": heard})
	if memory.size() > 12:
		memory.sort_custom( func(a, b): return a["w"] > b["w"])
		memory.resize(12)

func strongest_memory() -> Dictionary:
	var best: Dictionary = {}
	for m in memory:
		if best.is_empty() or m["w"] > best["w"]:
			best = m
	return best


func daily_decay() -> void :
	for m in memory:
		m["w"] *= 0.8
	memory = memory.filter( func(m): return m["w"] >= 0.15)
	korku = lerpf(korku, 5.0 + (1.0 - traits["cesaret"]) * 10.0, 0.3)
	ofke = lerpf(ofke, 5.0, 0.35)
	moral = lerpf(moral, 60.0, 0.3)
	asked_today = 0
	if ofke < 40.0:
		hostile_to_player = false

func to_dict() -> Dictionary:
	return {"moral": moral, "korku": korku, "ofke": ofke, "guven": guven, "saygi": saygi, "memory": memory, 
		"gave": gave_money_day, "hostile": hostile_to_player, "health": health}

func from_dict(d: Dictionary) -> void :
	moral = float(d.get("moral", moral));korku = float(d.get("korku", korku));ofke = float(d.get("ofke", ofke))
	guven = float(d.get("guven", guven));saygi = float(d.get("saygi", saygi))
	memory = d.get("memory", [])
	gave_money_day = int(d.get("gave", -1))
	hostile_to_player = bool(d.get("hostile", false))
	health = maxf(60.0, float(d.get("health", 100.0)))


func say(text: String, dur: float = 3.2) -> void :
	if Engine.has_meta("hirt_trailer"):
		return
	# v0.76.0: ölü ya da baygın yatan konuşmaz (eskiden cesetten balon ve mırıltı sesi çıkıyordu)
	if state == S.DEAD or (state == S.DOWN and model.knocked):
		return
	# v0.69.0: sinematik sırasında sokaktaki insanların konuşma balonu ekrana çıkmaz
	if main != null and main.get("intro") != null and main.intro.active:
		return
	if main != null and main.get("cutscene") != null and main.cutscene.active:
		return
	bubble.text = text
	bubble.modulate = Color(1, 1, 1, 1)
	bubble.visible = true
	var tw: = bubble.create_tween()
	tw.tween_interval(dur)
	tw.tween_property(bubble, "modulate:a", 0.0, 0.5)
	tw.tween_callback( func(): if bubble.modulate.a < 0.05: bubble.visible = false)
	if model.pose == "":
		model.set_pose("talk", minf(dur, 2.0))
	model.talk(minf(dur, 2.5))
	if lod == 0 and is_inside_tree():
		Sfx.babble_at(global_position, self, look_female())
	said.emit(self, text)

func look_female() -> bool:
	return model != null and model.look.get("gender", "m") == "f"


func set_state(s: int) -> void :
	if riding != null and s != S.FOLLOW:
		_get_out()
	if crew_hosp >= 0.0 and s != S.DOWN:

		crew_hosp = -1.0
		health = maxf(health, 60.0)
		_show(true)
	if state == S.HOME and s != S.HOME:
		_show(true)
	if state in [S.DOWN, S.DEAD] and s not in [S.DOWN, S.DEAD]:
		_get_up()
	if state == S.HELP and s != S.HELP:
		model.crouch = false
		if model.pose == "phone":
			model.set_pose("")
	state = s
	state_t = 0.0
	if s == S.FIGHT:
		if not _fighters.has(self):
			_fighters.append(self)
	else:
		_fighters.erase(self)
	if s != S.FIGHT:
		_windup = -1.0
	if s in [S.FLEE, S.FIGHT, S.CONFRONT, S.WATCH, S.CALL, S.INTERVENE, S.TAUNT, S.HELP]:
		_release_seat()
		if model.pose == "sit":
			model.set_pose("")




func _get_up() -> void :
	model.set_knocked(false)
	if model.pose == "down":
		model.set_pose("")
	model.rotation.x = 0.0
	model.position.y = 0.0
	health = maxf(health, 35.0)
	collision_mask = 1 | (1 << 1) | (1 << 3)
	if visible:
		collision_layer = 1 << 3
		if interact:
			interact.enabled = true

func _show(v: bool) -> void :
	visible = v
	collision_layer = (1 << 3) if v else 0
	if interact:
		interact.enabled = v
	set_physics_process(true)

func _release_seat() -> void :
	_seated = false
	if _seat != null and main:
		main.release_seat(_seat)
	_seat = null


func current_place() -> String:
	if dormant and not is_crew:
		return "home"
	var h: = Game.day_time
	var place: = "home"
	for item in schedule:
		if h >= float(item[0]):
			place = item[1]

	if schedule.size() > 0 and h < float(schedule[0][0]):
		place = schedule[schedule.size() - 1][1]
	return place

func _place_target(place: String) -> Vector3:
	match place:
		"home": return home
		"work": return work if work != Vector3.INF else home
		"wander": return main.pednav.random_point() if main else home
		"alley", "hangout":
			var hp: Vector3 = main.world.hangouts.pick_random()
			return hp + Vector3(randf_range(-1.8, 1.8), 0, randf_range(-1.8, 1.8))
		"kose":
			var ks = main.claim_seat("kose", global_position, self)
			if ks != null:
				_seat = ks
				return ks[0]
			var kc: Vector3 = main.world.points.get("kose", home)
			return kc + Vector3(randf_range(-3.0, 3.0), 0, randf_range(-3.5, 2.5))
		"sanayi_mola":

			for tag in ["sanayi_bekle", "sanayi_cay"]:
				var ms = main.claim_seat(tag, global_position, self)
				if ms != null:
					_seat = ms
					return ms[0]
			return work if work != Vector3.INF else home
		"sanayi_kose":
			var ss = main.claim_seat("sanayi_kose", global_position, self)
			if ss != null:
				_seat = ss
				return ss[0]
			var sc: Vector3 = main.world.points.get("sanayi_kose", home)
			return sc + Vector3(randf_range(-4.0, 4.0), 0, randf_range(-2.5, 2.5))
		"pazar", "kahve", "site_bank", "cami", "kebap":

			var gs = main.claim_seat(place, global_position, self)
			if gs != null:
				_seat = gs
				return gs[0]
			match place:
				"pazar":
					var stalls: Array = main.world.points.get("pazar_stalls", [])
					if not stalls.is_empty():
						return stalls.pick_random() + Vector3(randf_range(-1.2, 1.2), 0, 1.6)
				"kahve", "kebap":
					if main.world.shops.has(place):
						return main.world.shops[place]["door_out"] + Vector3(randf_range(-2.0, 2.0), 0, 0)
			return home
		"market":
			if main.world.shops.has("market"):
				return main.world.shops["market"]["inside"] + Vector3(randf_range(-1.2, 1.2), 0, 0)
			return home
		"hangout_s":
			var hs: Array = main.world.points.get("s_hangouts", [])
			if not hs.is_empty():
				return hs.pick_random() + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.5, 1.5))
			return home
		"cay", "park", "cay_dis":
			var seat = main.claim_seat(place, global_position, self)
			if seat != null:
				_seat = seat
				return seat[0]
			if place == "park":
				var pc: Vector2 = main.world.park_rect.get_center()
				return Vector3(pc.x + randf_range(-10, 10), 0, pc.y + randf_range(-6, 6))

			return main.world.shops["cay"]["inside"] + Vector3(randf_range(-1.6, 1.6), 0, randf_range(-1.2, 1.2))
		"bakkal": return main.world.shops["bakkal"]["inside"] + Vector3(randf_range(-1.5, 1.5), 0, 1.0)
	# v0.45.0: günlük işler — arkadaş ziyareti ve dükkân önü
	if place.begins_with("visit:") and main:
		var f: NPC = main.npc_by_id(place.substr(6))
		if f != null and is_instance_valid(f) and f.visible:
			return f.global_position + Vector3(randf_range(-1.2, 1.2), 0, randf_range(-1.2, 1.2))
		return home
	if place.begins_with("door:") and main:
		var k: = place.substr(5)
		if main.world.shops.has(k):
			return main.world.shops[k]["door_out"] + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-0.4, 0.4))
		return home
	return home

func go_to(p: Vector3) -> void :
	if main == null:
		return
	_path = main.pednav.path(global_position, p)
	_path_i = 0


func update_routine(force: bool = false) -> void :
	if state not in [S.ROUTINE, S.AT_PLACE, S.HOME] and not force:
		return
	if has_meta("nb_busy") and not force:
		return   # v0.45.0: mahalle olayında (kavga/iyilik), programı bekler
	var place: = current_place()
	# v0.60.1: esnaf mesai saatinde dükkânından uzak kaldıysa (kavga, kaçış, yolda takılma) oyuncu
	# görmüyorken tezgâhına döner — dükkân açıkken esnaf hep yerinde olur
	if role == "esnaf" and work != Vector3.INF and place == "work" and not force and state in [S.ROUTINE, S.AT_PLACE] \
			and global_position.distance_to(work) > 2.5 and player != null \
			and player.global_position.distance_to(global_position) > 40.0 and player.global_position.distance_to(work) > 22.0:
		_place = "work"
		_release_seat()
		_path = PackedVector3Array()
		global_position = work + Vector3(0, 0.1, 0)
		_show(true)
		_arrive()
		return
	if place == _place and not force:
		return
	_place = place
	_release_seat()
	if model.pose == "sit":
		model.set_pose("")
	if state == S.HOME:
		global_position = home + Vector3(0, 0.1, 0)
	set_state(S.ROUTINE)
	go_to(_place_target(place))


func place_now() -> void :
	if state == S.DEAD:
		return
	if is_crew:
		if crew_hosp >= 0.0:
			return

		_release_seat()
		if model.pose in ["sit", "sit_hold", "floor"]:
			model.set_pose("")
		set_state(S.FOLLOW)
		return
	_place = current_place()
	var t: = _place_target(_place)
	global_position = t + Vector3(0, 0.1, 0)
	_path = PackedVector3Array()
	if _place == "home":
		set_state(S.HOME)
		_show(false)
	else:
		_arrive()

func _arrive() -> void :
	set_state(S.AT_PLACE)
	if _place == "home":
		set_state(S.HOME)
		_show(false)
		return
	if _place == "work" and work != Vector3.INF:
		model.rotation.y = work_yaw
	if _seat != null:
		var fwd: = Vector3(sin(_seat[1]), 0, cos(_seat[1]))
		global_position = _seat[0] + fwd * 0.12
		model.rotation.y = _seat[1]
		model.set_pose("sit")
		_seated = true
	if _place == "wander":
		state_t = - randf_range(2.0, 6.0)


var _ip_last: = Vector3.ZERO
var _skip_acc: = 0.0
var _skip_n: = 0
var _anim_acc: = 0.0
var _anim_phase: = 0
var _batched: = false

var _settled: = false
var _settle_t: = 0.0

func _physics_process(delta: float) -> void :
	if global_position.distance_to(_ip_last) > 4.0:
		reset_physics_interpolation()
	_ip_last = global_position
	if state == S.HOME:
		return
	if has_meta("cami_bekle"):
		# v0.58.3: ekipteki kadın oyuncu camideyken kapının dışında bekler
		velocity = Vector3.ZERO
		model.animate(0.0, delta)
		return
	if has_meta("namaz"):
		# v0.48.0: imama uymuş ekip üyesi — yerinden kıpırdamaz, pozu CamiSystem verir
		velocity = Vector3.ZERO
		model.animate(0.0, delta)
		return


	if (lod >= 2 or (lod >= 1 and not visible_on_screen)) and state not in [S.FIGHT, S.FLEE, S.ALERT, S.DOWN, S.FOLLOW]:
		_skip_acc += delta
		_skip_n += 1
		if _skip_n < (4 if lod >= 2 else 2):
			return
		delta = _skip_acc
		_skip_acc = 0.0
		_skip_n = 0
		_batched = true
	else:
		_batched = false
	if state == S.DEAD:
		_dead_t += delta
		_settle_body(delta)
		model.animate(0.0, delta)
		# v0.27.4: cesetler hemen silinmesin — 10 dk sonra, oyuncu uzaktaysa ve ekranda değilse
		if _dead_t > 600.0 and not visible_on_screen and main and (player == null or global_position.distance_to(player.global_position) > 40.0):
			main.remove_npc(self)
		return
	if _floor_t > 0.0 or _held_t > 0.0:
		if _combat_floor(delta):
			return
	state_t += delta
	_combat_tick(delta)
	inj.tick(delta, state == S.FIGHT, 60.0)
	_chat_cd -= delta
	_greet_cd -= delta
	_attack_cd -= delta
	_block_t -= delta
	_sense_t -= delta
	var interval: float = [0.25, 1.0, 3.0][lod]
	if _sense_t <= 0.0:
		_sense_t = interval * randf_range(0.8, 1.2)
		_sense()
	var hv: = _brain(delta)
	if state == S.FIGHT and lod < 2:
		hv = _fight_spacing(hv)
	if not inj.inj.is_empty():
		hv *= inj.speed_mult()

	if _seated and hv.length() < 0.01:
		global_position.y = 0.0
	elif _batched or (lod >= 2 and not visible_on_screen) or (lod >= 1 and state == S.ROUTINE and _knock.length_squared() < 0.01):




		var mv: = hv * delta
		if state == S.ROUTINE or (is_crew and crew_mode in [CM.GO_TO_INDUSTRIAL_AREA, CM.RETURN_TO_PLAYER]) or mv.length_squared() < 1e-06 or not test_move(global_transform, mv):
			global_position += mv
		global_position.y = 0.05
	elif hv.length_squared() < 0.0001 and is_on_floor() and _knock.length_squared() < 0.01:
		pass
	else:
		if not is_on_floor():
			velocity.y -= gravity * delta
		else:
			velocity.y = -0.2

		velocity.x = hv.x + _knock.x
		velocity.z = hv.z + _knock.z
		_knock = _knock.move_toward(Vector3.ZERO, delta * 14.0)
		move_and_slide()

		if (global_position.y > 2.2 and not has_meta("elevated")) or global_position.y < -3.0 or velocity.y > 6.0:
			velocity = Vector3.ZERO
			global_position.y = 0.1
			global_position += Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6))
	if hv.length() > 0.2:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(hv.x, hv.z), minf(1.0, delta * 8.0))
	if visible_on_screen and lod < 2 and not model.imp_frozen:
		_anim_acc += delta

		if lod == 0 or (Engine.get_physics_frames() + _anim_phase) % 2 == 0:
			model.animate(hv.length(), _anim_acc)
			_anim_acc = 0.0


func _brain(delta: float) -> Vector3:
	_point_cd -= delta
	if _dodge_t > 0.0:
		_dodge_t -= delta
		if state in [S.ROUTINE, S.AT_PLACE, S.CHAT, S.WATCH, S.FLEE, S.FOLLOW, S.HELP]:
			return _dodge_dir
	if state in [S.ROUTINE, S.AT_PLACE, S.CHAT, S.WATCH, S.HELP, S.FLEE]:
		var cv: = _check_cars(delta)
		if cv != Vector3.ZERO:
			_release_seat()
			if state == S.AT_PLACE and model.pose in ["sit", "sit_hold"]:
				model.set_pose("")
			return cv
	match state:
		S.ROUTINE:
			var v: = _follow(delta, _speed)
			if v == Vector3.ZERO and _path_i >= _path.size():
				_arrive()
			return v
		S.AT_PLACE:
			if _place == "wander" and state_t > 0.0:
				update_routine(true)
			if player and global_position.distance_to(player.global_position) < 4.0 and model.pose != "sit":
				model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
			else:
				model.look_at_point(null)
			return Vector3.ZERO
		S.CHAT:
			if _chat_with == null or not is_instance_valid(_chat_with) or state_t > 10.0:
				_end_chat()
				return Vector3.ZERO
			_face(_chat_with.global_position, delta)
			model.look_at_point(_chat_with.global_position + Vector3(0, 1.6, 0))
			if has_meta("ev_chat"):
				return Vector3.ZERO
			if fmod(state_t, 3.4) < delta and npc_id < _chat_with.npc_id:
				var talker: NPC = self if int(state_t / 3.4) % 2 == 0 else _chat_with
				talker.say(DialogueDB.line("npc_sohbet", talker), 2.6)
			return Vector3.ZERO
		S.DIALOG:
			if player:
				_face(player.global_position, delta)
				model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
			return Vector3.ZERO
		S.WATCH:
			_face(_flee_from, delta)
			model.look_at_point(_flee_from + Vector3(0, 1.4, 0))
			if state_t > 6.0:
				if not _call_event.is_empty():
					set_state(S.CALL)
				else:
					_resume()
			return Vector3.ZERO
		S.CALL:
			model.set_pose("phone")
			if state_t > 4.0:
				model.set_pose("")
				if main and not _call_event.is_empty():
					main.police.report_incident(_call_event, false, self)
					var ct: String = str(_call_event.get("type", ""))
					if ct == "cinayet":
						say(["Alo 155? Burada adam öldürdüler!", "Alo polis! Biri vuruldu, yerde yatıyor!"].pick_random(), 2.5)
					elif ct == "ates":
						say("Alo 155? Silah sesleri var, çabuk gelin!", 2.5)
					else:
						say(DialogueDB.line("tanik_ara", self), 2.5)
				_call_event = {}
				_resume()
			return Vector3.ZERO
		S.FLEE:
			var away: = global_position - _flee_from
			away.y = 0

			if _cower_t > 0.0:
				_cower_t -= delta
				model.set_pose("cower")
				if _cower_t <= 0.0:
					model.set_pose("")
				return Vector3.ZERO
			if away.length() > 28.0 or state_t > 14.0:
				_flee_planned = false
				if not _call_event.is_empty():
					set_state(S.CALL)
				else:
					_resume()
				return Vector3.ZERO
			if away.length() < 0.1:
				away = Vector3(randf() - 0.5, 0, randf() - 0.5)

			if not _flee_planned and main and lod == 0:
				_flee_planned = true
				_plan_flee()
			if fmod(state_t, 2.0) < delta:
				model.look_at_point(_flee_from + Vector3(0, 1.4, 0))
			if _path_i < _path.size():
				var fv: = _follow(delta, 5.0)
				if fv != Vector3.ZERO:
					return fv
			return _avoid(away.normalized() * 4.8)
		S.TAUNT:
			if player == null:
				_resume()
				return Vector3.ZERO
			var d: = global_position.distance_to(player.global_position)
			_face(player.global_position, delta)
			model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
			if state_t > 7.0:
				say(DialogueDB.line("satasma_yatis", self), 2.5)
				_resume()
				return Vector3.ZERO
			if d > 1.8:
				return (player.global_position - global_position).normalized() * 1.6 * Vector3(1, 0, 1)
			return Vector3.ZERO
		S.CONFRONT:
			if _fight_target == null or not is_instance_valid(_fight_target):
				_resume()
				return Vector3.ZERO
			var to: = _fight_target.global_position - global_position
			to.y = 0
			if to.length() < 1.6:
				start_fight(_fight_target)
				return Vector3.ZERO
			if state_t > 12.0:
				_resume()
				return Vector3.ZERO
			return to.normalized() * 4.0
		S.FIGHT:
			return _fight(delta)
		S.INTERVENE:
			var p: = _flee_from
			var to2: = p - global_position
			to2.y = 0
			if state_t > 8.0:
				_resume()
				return Vector3.ZERO
			if to2.length() > 2.5:
				return to2.normalized() * 3.2
			_face(p, delta)
			if fmod(state_t, 2.5) < delta:
				say(DialogueDB.line("arabulucu", self), 2.2)
				if main:
					main.calm_fight_near(p, self)
			return Vector3.ZERO
		S.DOWN:
			if crew_hosp >= 0.0:
				_crew_hospital_tick()
				return Vector3.ZERO
			if state_t > 9.0:
				model.set_knocked(false)
				collision_layer = 1 << 3
				health = 35.0
				if interact:
					interact.enabled = true
				if is_crew:

					say(["Toparlandım abi, devam!", "Of... İyiyim, iyiyim.", "Kafam döndü ama buradayım."].pick_random(), 2.0)
					_resume()
					return Vector3.ZERO
				if _hit_by_ai:
					# v0.74.0: başka bir arabanın çarptığı yaya — kalkınca söylenir, topallayarak yoluna devam eder
					_hit_by_ai = false
					say(["Ah belim... Kör müsün kardeşim!", "Of... Ehliyeti kim verdi buna?", "Allah'tan hafif sıyırdı..."].pick_random(), 2.6)
					inj.injure(["sag_bacak", "sol_bacak"].pick_random(), 30.0)
					_resume()
					return Vector3.ZERO
				_flee_from = player.global_position if player else global_position
				set_state(S.FLEE)
			return Vector3.ZERO
		S.FOLLOW:
			return _crew_follow(delta)
		S.HELP:
			return _help_tick(delta)
		S.SURRENDER:
			model.set_pose("hands_up")
			if player:
				_face(player.global_position, delta)
			if state_t > 3.0:
				model.set_pose("")
				if is_crew:

					say(["Toparlandım abi, devam!", "Of... İyiyim, iyiyim.", "Kafam döndü ama buradayım."].pick_random(), 2.0)
					_resume()
					return Vector3.ZERO
				_flee_from = player.global_position if player else global_position
				set_state(S.FLEE)
			return Vector3.ZERO
	return Vector3.ZERO


func _plan_flee() -> void :
	var best: = Vector3.INF
	var best_sc: = - INF
	var away: = (global_position - _flee_from)
	away.y = 0
	away = away.normalized() if away.length() > 0.1 else Vector3.FORWARD
	for k in 6:
		var pt: Vector3 = main.pednav.random_point()
		var to: = pt - global_position
		to.y = 0
		var dl: = to.length()
		if dl < 8.0 or dl > 45.0:
			continue
		var sc: = pt.distance_to(_flee_from) + away.dot(to.normalized()) * 15.0 - dl * 0.2
		if sc > best_sc:
			best_sc = sc
			best = pt
	if best != Vector3.INF:
		_path = main.pednav.path(global_position, best)
		_path_i = 0


func _check_cars(delta: float) -> Vector3:
	# v0.74.0: zaman tahminli kaçış — aracın gidiş çizgisine 2.2 m'den yakın ve 1.6 sn içinde
	# ulaşacaksa yana atla (eskiden yalnız 9 m'de ve tam önündeyse tepki veriyordu, çoğu yaya geç kalıyordu)
	_car_check -= delta
	if _car_check > 0.0 or main == null or lod > 0:
		return Vector3.ZERO
	_car_check = 0.15
	for c in main.cars:
		if not is_instance_valid(c):
			continue
		var spd: float = absf(c.speed)
		if spd < 3.5:
			continue
		var to: Vector3 = global_position - c.global_position
		to.y = 0
		var d: = to.length()
		if d > 18.0:
			continue
		var fwd: Vector3 = c.forward() * signf(c.speed)
		var along: = to.dot(fwd)
		if along < 0.5:
			continue
		var side: = fwd.cross(Vector3.UP).normalized()
		var lat: = to.dot(side)
		if absf(lat) > 2.3:
			continue
		var tta: = along / spd
		if tta > 1.6:
			continue
		var away: = side if lat >= 0.0 else - side
		# kenara en yakın taraf kapalıysa (duvar) öbür yana
		if main.has_method("has_los") and not main.has_los(global_position + Vector3(0, 0.6, 0), global_position + away * 2.5 + Vector3(0, 0.6, 0)):
			away = - away
		_dodge_t = clampf(0.35 + (2.4 - absf(lat)) * 0.12, 0.35, 0.65)
		_dodge_dir = away * (6.0 if tta < 0.8 else 4.5)
		if _dodge_t > 0.0 and randf() < 0.7:
			say(["Hoop! Kör müsün?!", "Yavaş lan!", "Ay! Az kalsın!", "Ezecektin beni!", "Dikkat etsene!"].pick_random(), 1.6)
		korku = minf(100.0, korku + 8.0)
		return _dodge_dir
	return Vector3.ZERO


## v0.76.0: olaya tanık olanların hepsi aynı anda bağırmasın — her olayda en fazla iki kişi konuşur
## ve söz olayın türüne uyar (cinayette "kavga var" denmez)
const WITNESS_LINES: = {
	"cinayet": [["Adam öldü!", "Vurdular adamı!", "Polis çağırın!", "Katil! Kaçın!"], ["Allah'ım... Kıpırdamıyor.", "Ne yaptın sen?!", "Biri ambulans çağırsın!"]],
	"ates": [["Silah! Kaçın!", "Yere yatın!"], ["Silah sesi mi o?"]],
	"kavga": [["Kavga var!", "Ayırın şunları!"], ["Yapmayın!", "Bırak adamı!"]],
	"nakavt": [["Bayıldı adam!", "Ayırın şunları!"], ["Yazık, yere serildi.", "Su getirin!"]],
}
func _witness_say(e: Dictionary, fleeing: bool) -> void:
	var n: int = int(e.get("speakers", 0))
	if n >= 2 or lod > 0:
		return
	e["speakers"] = n + 1
	var t: String = str(e.get("type", ""))
	if WITNESS_LINES.has(t):
		say((WITNESS_LINES[t][0 if fleeing else 1] as Array).pick_random(), 2.2)
	else:
		say(DialogueDB.line("tanik_kac" if fleeing else "tanik_izle", self), 2.2)

## v0.74.0: kaza tepkisi — cesur ve sosyal olanlar yaralının başına koşar (biri ambulans arar, biri çömelir),
## meraklılar uzaktan bakar, ürkekler çığlık atıp uzaklaşır. Oyuncunun yaptığı kazada biri polisi de arar.
func _react_accident(e: Dictionary, d: float, by_player: bool) -> void:
	var victim = e.get("victim")
	var vpos: Vector3 = e["pos"]
	if victim is Node3D and is_instance_valid(victim):
		vpos = (victim as Node3D).global_position
	_flee_from = vpos
	_flee_planned = false
	var c: float = traits["cesaret"]
	var so: float = traits["sosyal"]
	if e.get("crime", false) and by_player and randf() < so * 0.7:
		_call_event = e.duplicate()
	if (d < 5.0 and (korku > 55.0 or c < 0.3)) or c < 0.18:
		_cower_t = randf_range(0.5, 1.1)
		if int(e.get("speakers", 0)) < 2:
			e["speakers"] = int(e.get("speakers", 0)) + 1
			say(["Aaaa!", "Allahım!", "Ezildi adam!", "Yardım edin!"].pick_random(), 1.8)
		set_state(S.FLEE)
		return
	var helpers: = 0
	var caller: = false
	if victim is NPC:
		for n in main.npcs:
			if n != self and is_instance_valid(n) and n is NPC and n.state == S.HELP and n._help_target == victim:
				helpers += 1
				if n._help_role == 1:
					caller = true
	if victim is NPC and d < 24.0 and helpers < 3 and c > 0.4 and (so > 0.35 or helpers == 0):
		_help_target = victim
		_help_role = 1 if not caller else (2 if helpers < 2 else 0)
		_help_arrived = false
		say(["Kaza var! Yardım edin!", "Abi iyi misin?!", "Ambulans çağırın!", "Kıpırdatmayın onu!"].pick_random(), 2.0)
		set_state(S.HELP)
		return
	if int(e.get("speakers", 0)) < 2:
		e["speakers"] = int(e.get("speakers", 0)) + 1
		say(["Vay be, ne oldu?", "Gördün mü? Çarptı!", "Yazık oldu...", "Herkes dikkat etsin şu yolda."].pick_random(), 2.2)
	set_state(S.WATCH)


func _help_tick(delta: float) -> Vector3:
	var tgt: Vector3 = _flee_from
	var alive_v: = _help_target != null and is_instance_valid(_help_target)
	if alive_v:
		tgt = _help_target.global_position
	if state_t > 22.0 or (alive_v and _help_target is NPC and (_help_target as NPC).state not in [S.DOWN, S.DEAD] and _help_arrived):
		if alive_v and _help_target is NPC and (_help_target as NPC).state not in [S.DOWN, S.DEAD]:
			say(["Geçmiş olsun, dikkat et.", "İyisin değil mi? Hadi bakalım.", "Şükür ayağa kalktı."].pick_random(), 2.2)
		_help_target = null
		_resume()
		return Vector3.ZERO
	var to: = tgt - global_position
	to.y = 0
	var stop_d: = 1.3 if _help_role == 2 else (2.6 if _help_role == 1 else 3.6)
	if to.length() > stop_d:
		model.look_at_point(tgt + Vector3(0, 0.4, 0))
		return _avoid(to.normalized() * (4.2 if to.length() > 6.0 else 2.4))
	_face(tgt, delta)
	model.look_at_point(tgt + Vector3(0, 0.3, 0))
	if not _help_arrived:
		_help_arrived = true
		match _help_role:
			1:
				model.set_pose("phone")
				say(["Alo, 112? Kaza var, adam yerde yatıyor!", "Ambulans lazım, hemen! Adam yaralı!", "Alo acil mi? Araba çarptı birine!"].pick_random(), 3.2)
			2:
				model.crouch = true
				say(["Abi beni duyuyor musun?", "Kıpırdama, ambulans geliyor.", "Nefes alıyor, sakin olun!"].pick_random(), 2.8)
			_:
				say(["Geri çekilin, hava alsın!", "Kimse dokunmasın!"].pick_random(), 2.2)
	elif _help_role == 1 and state_t > 9.0 and model.pose == "phone":
		model.set_pose("")
	return Vector3.ZERO


func _point_out_player() -> void :
	if _point_cd > 0.0 or main == null or _crime_seen_day < Game.day - 1 or Game.wanted > 0:
		return
	var pd: = global_position.distance_to(player.global_position)
	if pd > 18.0 or not main.has_los(global_position + Vector3(0, 1.6, 0), player.global_position + Vector3(0, 1.2, 0)):
		return
	for u in main.police.officers:
		if is_instance_valid(u) and u.global_position.distance_to(global_position) < 16.0:
			_point_cd = 60.0
			model.set_pose("point", 1.8)
			_face(player.global_position, 1.0)
			say(["Memur bey! İşte o! O yaptı!", "Bakın, şu montlu! O dövdü adamı!", "Polis bey, o adam!"].pick_random(), 2.5)

			main.police.suspicion = minf(100.0, main.police.suspicion + 10.0)
			return

func _resume() -> void :
	if state == S.DEAD or crew_hosp >= 0.0:
		return
	if is_crew:
		model.set_pose("")
		_fight_target = null
		set_state(S.FOLLOW)
		return
	model.set_pose("")
	model.look_at_point(null)
	_fight_target = null
	_place = ""
	set_state(S.ROUTINE)
	update_routine(true)

func _face(p: Vector3, delta: float) -> void :
	var to: = p - global_position
	if to.length() > 0.1:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), minf(1.0, delta * 6.0))

func _follow(delta: float, spd: float) -> Vector3:
	if _path.is_empty() or _path_i >= _path.size():
		return Vector3.ZERO
	var wp: = _path[_path_i]
	var to: = wp - global_position
	to.y = 0
	if to.length() < 0.6:
		_path_i += 1
		return _follow(delta, spd) if _path_i < _path.size() else Vector3.ZERO

	if global_position.distance_to(_last_pos) < spd * delta * 0.25:
		_stuck_t += delta
	else:
		_stuck_t = maxf(0.0, _stuck_t - delta)
	_last_pos = global_position
	if _stuck_t > 5.0 and not visible_on_screen:
		global_position = wp + Vector3(0, 0.1, 0)
		_stuck_t = 0.0
	var v: = to.normalized() * spd
	if _stuck_t > 1.2:

		_side_t = 0.6
		_stuck_t = 0.4
		_side_sign = - _side_sign
		_stuck_n += 1
		if _stuck_n >= 3:
			_stuck_n = 0
			if _path_i < _path.size() - 1:
				_path_i += 1
	elif _stuck_t <= 0.0:
		_stuck_n = 0
	if _side_t > 0.0:
		_side_t -= delta
		v = (v.rotated(Vector3.UP, PI * 0.5 * _side_sign) + v * 0.3).normalized() * spd
	return v

# ------------------------------------------------------------------ v0.80.0: kavgada aralık ve hedef dağılımı
## Dövüşenler birbirinin içine girmesin: iki gövde yarıçapı + 3 cm aralık. Aynı kişiye saldıranlar hedefin
## çevresine yayılır (biri önden, öbürü yandan), başkasıyla dövüşen birinin üstüne yürünmez.
static var _fighters: Array = []
const BODY_R: = 0.3
const GAP: = 0.03

func _exit_tree() -> void:
	_fighters.erase(self)

func _fight_spacing(hv: Vector3) -> Vector3:
	var me: = global_position
	var push: = Vector3.ZERO
	var tg: Node3D = _fight_target
	var i: = 0
	while i < _fighters.size():
		var f = _fighters[i]
		if not is_instance_valid(f) or f.state != S.FIGHT:
			_fighters.remove_at(i)
			continue
		i += 1
		if f == self or f == tg:
			continue
		var o: Vector3 = me - f.global_position
		o.y = 0.0
		var d: = o.length()
		if d > 1.6 or absf(f.global_position.y - me.y) > 1.5:
			continue
		if d < 0.001:
			o = Vector3(randf() - 0.5, 0, randf() - 0.5)
			d = 0.001
		var dir: = o / d
		var want: = BODY_R * 2.0 + GAP
		var shared: bool = tg != null and f._fight_target == tg
		if shared:
			want = 1.15   # aynı hedefe saldıranlar omuz omuza değil, hedefin çevresine dağılır
		if d < want:
			push += dir * (want - d) / want * 5.0
			if shared and is_instance_valid(tg):
				# hedefin çevresinde yana kay (yay boyunca)
				var tt: = tg.global_position - me
				tt.y = 0.0
				if tt.length() > 0.05:
					var side: = tt.normalized().cross(Vector3.UP)
					push += side * (1.6 if side.dot(dir) >= 0.0 else -1.6)
	# hedefim olmayan oyuncunun da üstüne yürüme
	if player != null and tg != player:
		var op: Vector3 = me - player.global_position
		op.y = 0.0
		var dp: = op.length()
		var wantp: = BODY_R + 0.32 + GAP
		if dp < wantp and dp > 0.001:
			push += op / dp * (wantp - dp) / wantp * 5.0
	if push == Vector3.ZERO:
		return hv
	# itme, yaklaşma isteğinin o yöndeki bileşenini iptal eder (iç içe girmeye çalışmasın)
	var pn: = push.normalized()
	var into: = hv.dot(-pn)
	if into > 0.0:
		hv += pn * into
	return (hv + push).limit_length(5.5)

func _avoid(v: Vector3) -> Vector3:
	if global_position.distance_to(_last_pos) < 0.01:
		_stuck_t += 0.1
	_last_pos = global_position
	if _stuck_t > 1.0:
		_stuck_t = 0.0
		return v.rotated(Vector3.UP, PI * 0.5 * (1 if randf() < 0.5 else -1))
	return v


func _sense() -> void :
	if state in [S.DOWN, S.HOME, S.DIALOG, S.DEAD] or player == null or is_crew:
		return
	var pd: = global_position.distance_to(player.global_position)
	var on_foot: bool = player.get("vehicle") == null

	if state in [S.ROUTINE, S.AT_PLACE]:
		update_routine()
	if not on_foot or state not in [S.AT_PLACE, S.ROUTINE]:
		_try_chat()
		return
	_point_out_player()

	if pd < 5.0 and _greet_cd <= 0.0 and main and main.events.recent_violence(global_position, 30.0, 25.0):
		_greet_cd = 20.0   # v0.76.0: az önce yanında biri öldü/dövüldü — "Günaydın" demesin
	if pd < 5.0 and _greet_cd <= 0.0:
		_greet_cd = randf_range(18.0, 30.0)
		var m: = strongest_memory()
		if not m.is_empty() and m["w"] > 0.5 and DialogueDB.has_category("tanidik", m["t"]):
			say(DialogueDB.line_for_memory(m["t"], self), 3.0)
			if korku > 60.0 and m["t"] in ["tehdit", "gasp", "kavga", "nakavt"]:
				_flee_from = player.global_position
				set_state(S.FLEE)
				return
		elif Game.rep_mahalle <= -50 and not is_crew:
			say(["Yolumu değiştiriyorum.", "Senden uzak durayım.", "Mahallede yaptıklarını biliyoruz."].pick_random(), 2.8)
			if traits["cesaret"] < 0.35:
				_flee_from = player.global_position
				set_state(S.FLEE)
				return
		elif Game.rep_mahalle >= 60 and not hostile_to_player:
			say(["Hoş geldin Hırt!", "Mahalle seni seviyor.", "İyi ki buradasın."].pick_random(), 2.6)
			if model.pose == "":
				model.set_pose("talk", 1.2)
		elif group == "gencler" and guven > 45.0 and not hostile_to_player:
			say(GENC_SELAM.pick_random(), 2.5)
			if model.pose == "":
				model.set_pose("whistle" if randf() < 0.3 else "talk", 1.2)
		elif guven > 65.0 and randf() < 0.5:
			say(DialogueDB.line("selam", self), 2.5)

	if pd < 5.0 and state in [S.AT_PLACE, S.ROUTINE] and main and main.can_be_taunted():
		var chance: = 0.0
		if role == "genc" and group != "gencler" and traits["saldirganlik"] > 0.55:
			chance = 0.04 + (0.08 if saygi < 35.0 else 0.0)
		if hostile_to_player:
			chance += 0.1
		if Game.rep_sokak >= 50:
			chance *= 0.3
		if randf() < chance:
			set_state(S.TAUNT)
			say(DialogueDB.line("satasma", self), 4.0)
			main.offer_taunt_response(self)
			return
	_try_chat()

func _try_chat() -> void :
	if state != S.AT_PLACE or _chat_cd > 0.0 or main == null or lod > 0:
		return
	_chat_cd = randf_range(25.0, 50.0)
	for n in main.npcs:
		if n != self and is_instance_valid(n) and n.state == S.AT_PLACE and n._chat_cd <= 0.0 and n.role != "polis":
			if n.global_position.distance_to(global_position) < 3.0:
				_chat_with = n
				n._chat_with = self
				set_state(S.CHAT)
				n.set_state(S.CHAT)
				n._chat_cd = _chat_cd
				return

func _end_chat() -> void :
	var other: = _chat_with
	_chat_with = null
	if other != null and is_instance_valid(other):

		gossip_to(other)
		other.gossip_to(self)
		other._chat_with = null
		if other.state == S.CHAT:
			other.set_state(S.AT_PLACE)
	set_state(S.AT_PLACE)

func gossip_to(other: NPC) -> void :
	var m: = strongest_memory()
	if m.is_empty() or m["w"] < 0.4 or m["h"]:
		return
	other.remember(m["t"], m["w"] * 0.5, true)
	var sev: = float(m["w"]) * 0.5
	match m["t"]:
		"tehdit", "gasp", "kavga", "nakavt", "hirsizlik", "arac_carp":
			other.change(sev * 4.0, sev * 2.0, - sev * 5.0, - sev * 2.0)
		"yardim", "borc_odedi":
			other.change(0, - sev * 2.0, sev * 5.0, sev * 3.0)
	if lod == 0 and randf() < 0.6:
		say(DialogueDB.line("dedikodu", self, {"oyuncu": "o yeni çocuk", "olay": DialogueDB.EVENT_TEXT.get(m["t"], "bir şey yapmış")}), 3.0)



func witness(e: Dictionary) -> void :
	if state in [S.DOWN, S.HOME, S.DEAD] or e.get("victim") == self or e.get("actor") == self or is_crew:
		return
	var pos: Vector3 = e["pos"]
	var d: = global_position.distance_to(pos)
	var sev: float = e["sev"]
	var radius: = 12.0 + sev * 6.0
	if e.get("quiet", false):
		radius = 9.0
	var gunfire: bool = e["type"] == "ates"
	if gunfire:
		radius = 45.0
	if d > radius:
		return
	if not gunfire and d > 9.0 and main and not main.has_los(global_position + Vector3(0, 1.6, 0), pos + Vector3(0, 1.2, 0)):
		return
	var by_player: bool = e.get("actor") == player
	if gunfire and not is_busy() and state != S.FIGHT:
		remember("ates", 1.5)
		change(25.0, 0.0, -8.0, 0.0, -6.0)
		if by_player:
			_crime_seen_day = Game.day
		_flee_from = pos
		_flee_planned = false
		_cower_t = randf_range(0.8, 1.6) if d < 12.0 else 0.0
		if randf() < traits["sosyal"] * 0.6:
			_call_event = e.duplicate()
		_witness_say(e, true)
		set_state(S.FLEE)
		return
	var near: = 1.0 if d < 10.0 else 0.6
	if by_player:
		remember(e["type"], sev * 0.5 * near)
		if e.get("crime", false) and sev >= 1.5:
			_crime_seen_day = Game.day
		var c: float = traits["cesaret"]
		var resp_delta: = sev * 3.0 if group == "gencler" else - sev * 3.0
		if e["type"] in ["yardim", "borc_odedi"]:
			change(0, - sev * 3.0, sev * 6.0, sev * 4.0, 2.0)
			return
		change(sev * 8.0 * (1.0 - c) * near, sev * 4.0 * traits["saldirganlik"], - sev * 6.0 * near, resp_delta, - sev * 3.0)
	if e["type"] in ACCIDENT_TYPES and not is_busy() and state not in [S.FIGHT, S.CONFRONT, S.FLEE, S.HELP, S.FOLLOW]:
		_react_accident(e, d, by_player)
		return
	if not e.get("crime", false) or is_busy() or state == S.CONFRONT:
		return
	_flee_from = pos
	_flee_planned = false
	var victim = e.get("victim")
	var friend_hurt: = victim is NPC and friends.has(victim.npc_id)
	if friend_hurt and by_player and traits["cesaret"] > 0.5 and traits["saldirganlik"] > 0.45:
		say(DialogueDB.line("arkadas_savun", self), 2.5)
		ofke = minf(100.0, ofke + 25.0)
		_fight_target = player
		set_state(S.CONFRONT)
		return
	if e["type"] in ["kavga", "nakavt"] and traits["sabir"] > 0.62 and traits["cesaret"] > 0.45 and d < 16.0:
		set_state(S.INTERVENE)
		return
	var call_p: float = traits["sosyal"] * sev / 3.0
	if randf() < call_p:
		_call_event = e.duplicate()
	if traits["cesaret"] < 0.4 or korku > 60.0 or sev >= 2.5:
		_witness_say(e, true)
		set_state(S.FLEE)
	else:
		_witness_say(e, false)
		set_state(S.WATCH)


func start_fight(target: Node3D) -> void :
	_fight_target = target
	hostile_to_player = target == player
	set_state(S.FIGHT)
	model.set_pose("guard")
	_attack_cd = randf_range(0.6, 1.2)
	say(DialogueDB.line("kavga_bas", self), 2.0)

func _fight(delta: float) -> Vector3:
	var t: = _fight_target
	if t == null or not is_instance_valid(t) or (t == player and (player.vehicle != null or player.is_down())) or (t is NPC and t.is_neutralized()):
		_resume()
		return Vector3.ZERO
	var to: = t.global_position - global_position
	to.y = 0
	var d: = to.length()
	_face(t.global_position, delta * 2.0)
	model.look_at_point(t.global_position + Vector3(0, 1.6, 0))


	if d > (26.0 if is_crew else 14.0) or state_t > 40.0:
		_resume()
		return Vector3.ZERO
	# v0.46.1: sersemlemişken saldıramaz, savunamaz; sendeler
	if stun_t > 0.0:
		_windup = -1.0
		_block_t = 0.0
		if model.pose != "stagger":
			model.set_pose("stagger", stun_t)
		return to.normalized().rotated(Vector3.UP, PI * 0.5) * sin(state_t * 5.0) * 0.6 - to.normalized() * 0.3
	if is_crew:
		# ağır yaralanan ekip üyesi geri çekilir, toparlanınca döner
		if health < 28.0 and _retreat_t <= 0.0:
			_retreat_t = 7.0
			say(["Abi yaralandım, bir nefes alayım!", "Geri çekiliyorum, kollayın beni!", "Biraz toparlanayım abi!"].pick_random(), 2.2)
			_resume()
			return Vector3.ZERO
		# patrona saldıran varsa önce ona dön
		_retarget_c -= delta
		if _retarget_c <= 0.0 and main:
			_retarget_c = 1.2
			var e: Node3D = main.find_enemy_for(self)
			if e != null and e != t and e.get("_fight_target") == player and t.get("_fight_target") != player:
				_fight_target = e
				return Vector3.ZERO

	if not is_crew and NpcCombatAI.decide(self, t):
		_windup = -1.0
		return Vector3.ZERO
	if is_crew and crew_gun != "" and t != player and d > 3.0 and d < 24.0:
		_cg_cd -= delta
		var eye: = global_position + Vector3(0, 1.5, 0)
		if main.has_los(eye, t.global_position + Vector3(0, 1.2, 0)):
			model.set_weapon(crew_gun)
			if _cg_aim < 0.0 and _cg_cd <= 0.0:
				_cg_aim = 0.0
			if _cg_aim >= 0.0:
				_cg_aim += delta
				model.set_pose("aim")
				if _cg_aim > 0.6:
					_cg_aim = -1.0
					_cg_cd = randf_range(1.0, 1.8)
					npc_fire(t, crew_gun, 0.75, float(Game.ITEMS[crew_gun]["hasar"]) * 0.6)
					if crew_ammo > 0:
						crew_ammo -= 1
						if crew_ammo == 0:
							crew_gun = ""
							set_meta("gun_spent", true)
							model.set_weapon(weapon)
							say("Mermim bitti abi!", 2.0)
				return Vector3.ZERO
			return to.normalized().rotated(Vector3.UP, PI * 0.5) * 1.0 * sin(state_t)
		_cg_aim = -1.0

	if health < 30.0 and not _rage:
		_rage = true
		_attack_cd = minf(_attack_cd, 0.3)
		if not is_crew:
			say(["Bitmedi daha!", "Gel lan, gel!", "Düşmeden bırakmam!"].pick_random(), 2.0)

	if _dodge_t > 0.0:
		_dodge_t -= delta
		return _dodge_dir

	var threat_wind: bool = t.has_method("is_winding_up") and t.is_winding_up()
	if threat_wind and d < 2.3 and _block_t <= 0.0 and _windup < 0.0:
		# v0.46.1: uzun dövüşte rakibini okur (_read) — hep aynı şekilde vuran oyuncuya karşı daha çok savunur
		var defend: float = (traits["cesaret"] * 0.5 + (0.25 if health < 50.0 else 0.0) + (0.15 if traits["sabir"] > 0.5 else 0.0) + _read * 0.3) * NpcCombatAI.block_scale(self)
		var heavy_in: bool = t == player and (player.get("_charge_t") >= 0.16 or player.get("_punch_heavy"))
		var r: = randf()
		if heavy_in and r < defend:
			# ağır vuruş geliyor: bloklamak yerine geri kaçar, sonra karşılık verir
			var back0: = - to.normalized()
			_dodge_dir = (back0 + back0.cross(Vector3.UP) * _strafe).normalized() * 5.8
			_dodge_t = 0.34
			_attack_cd = minf(_attack_cd, 0.2)
			model.play_action("hit_side", 0.3, 0.0, _strafe < 0.0)
			return _dodge_dir
		if r < defend * 0.55:
			_block_t = 0.6
			model.set_pose("block", 0.6)
		elif r < defend:

			var back: = - to.normalized()
			_dodge_dir = (back + back.cross(Vector3.UP) * _strafe * 0.8).normalized() * 5.5
			_dodge_t = 0.32
			_attack_cd = minf(_attack_cd, 0.18)   # kaçtıktan hemen sonra karşı saldırı
			model.play_action("hit_side", 0.3, 0.0, _strafe < 0.0)
			return _dodge_dir
	# v0.46.1: rakip boşa vurup toparlanırken ya da nefesi tükenmişken cezalandır
	if t == player and d < 1.9 and _windup < 0.0 and _punish_cd <= 0.0 and _block_t <= 0.0:
		if (float(player.get("_attack_cd")) > 0.28 and float(player.get("_windup")) < 0.0) or Game.stamina < 12.0:
			_attack_cd = 0.0
			_punish_cd = 2.6
	# sürekli bloklayan rakibe ağır, savunma sarsan vuruş
	if t.get("blocking") == true or (t is NPC and t.is_blocking()):
		_watch_block += delta
	else:
		_watch_block = maxf(0.0, _watch_block - delta * 2.0)

	if _was_blocking and _block_t <= 0.0:
		_attack_cd = minf(_attack_cd, 0.12)
	_was_blocking = _block_t > 0.0

	_strafe_t -= delta
	if _strafe_t <= 0.0:
		_strafe_t = randf_range(0.8, 2.2)
		_strafe = - _strafe if randf() < 0.6 else _strafe
	if _windup >= 0.0:
		var before: = _windup
		_windup += delta
		if _feint and _windup >= 0.2:
			# aldatma: savurur gibi yapıp vazgeçer, hemen ardından gerçek vuruş
			_feint = false
			_windup = -1.0
			model.set_pose("guard")
			_attack_cd = 0.22
			return - to.normalized() * 0.8
		var hit_at: = 0.62 if _heavy_next else 0.45
		var anim_at: = 0.42 if _heavy_next else 0.27
		if _heavy_next and before < anim_at and _windup >= anim_at:
			model.set_pose("")
			model.play_action("haymaker" if weapon == "" else ("bat_power" if weapon == "sopa" else "lunge_stab"), 0.45, 0.3)
		elif not _heavy_next and before < anim_at and _windup >= anim_at:
			model.set_pose("")
			match weapon:
				"bicak":
					_punch_i = (_punch_i + 1) % 3
					model.play_action(["slash", "backslash", "thrust"][_punch_i], 0.4)
				"sopa":
					_punch_i = (_punch_i + 1) % 3
					model.play_action(["swing", "swing_back", "bat_chop"][_punch_i], 0.42)
				_:
					if _move.is_empty():
						_move = NpcCombatAI.pick_move(self, d, false)
					model.play_action(str(_move["anim"]), float(_move["dur"]), 0.0, bool(_move["mirror"]))
		if _windup > hit_at:
			_windup = -1.0
			var heavy_hit: = _heavy_next
			_heavy_next = false
			var reach: = (1.7 if weapon != "sopa" else 2.1) + (0.25 if heavy_hit else 0.0)
			if weapon == "" and not _move.is_empty():
				reach = maxf(reach, float(_move["reach"]))
				heavy_hit = heavy_hit or bool(_move["heavy"])
			if d < reach and to.normalized().dot(Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))) > 0.5:
				var dmg: float = randf_range(7.0, 12.0) * (0.75 + traits["saldirganlik"] * 0.5)
				if weapon == "bicak":
					dmg = randf_range(15.0, 22.0)
				elif weapon == "sopa":
					dmg = randf_range(15.0, 22.0)
				if _chain_left < _chain_n:
					dmg *= 0.7   # seri vuruşun devamı daha hafif
				if heavy_hit:
					dmg *= 1.3
				if weapon == "" and not _move.is_empty():
					dmg *= float(_move["mult"])
				if t.has_method("take_hit"):
					t.take_hit(self, dmg, weapon == "sopa" or heavy_hit, weapon != "")
			else:
				_chain_left = 0   # ıskaladı, seri bozulur
			if _chain_left > 0 and stun_t <= 0.0:
				# v0.46.1: seri vuruş — kısa aralıkla devam eder
				_chain_left -= 1
				_windup = 0.12
				return to.normalized() * 1.2
			_move = {}
			NpcCombatAI.release_token(self, t)
			_attack_cd = randf_range(0.9, 1.7) * (1.3 - traits["saldirganlik"] * 0.5) * (0.7 if _rage else 1.0) * (1.0 + 0.25 * _chain_n) * NpcCombatAI.cd_scale(self)
			if t == player and Game.stamina < 15.0:
				_attack_cd *= 0.7   # nefesi kesilen oyuncuya yüklenir
			if is_crew and main and main.get("crew_talk") != null:
				_attack_cd *= main.crew_talk.attack_mult(self)

			if randf() < traits["saldirganlik"] * 0.4:
				_attack_cd = 0.22
		return Vector3.ZERO
	if model.pose == "" or model.pose == "talk":
		model.set_pose("knife_guard" if weapon == "bicak" else ("bat_guard" if weapon == "sopa" else "guard"))
	if d > 1.35:
		var app: = to.normalized() * (3.8 if d > 3.0 else 2.2)
		return _avoid(app) if is_crew else app
	if d < 0.9:
		return - to.normalized() * 1.5
	if _attack_cd <= 0.0 and _block_t <= 0.0 and not is_crew and not NpcCombatAI.request_token(self, t):
		# sıra bende değil: dışarıda dolaş, arkadaşı saldırırken bekle
		_attack_cd = 0.25
		var ring: = to.normalized().rotated(Vector3.UP, PI * 0.5) * _strafe * 1.4
		return ring - to.normalized() * (0.8 if d < 2.6 else -0.3)
	if _attack_cd <= 0.0 and _block_t <= 0.0:
		_windup = 0.0
		_heavy_next = _watch_block > 0.9 and randf() < 0.75
		_feint = not is_crew and not _heavy_next and t == player and randf() < 0.1 + traits["sabir"] * 0.15
		var mx: int = 1 if is_crew else (1 + int(traits["saldirganlik"] > 0.55) + int(_rage))
		_chain_n = 0 if (_heavy_next or randf() < 0.45) else randi_range(1, mini(2, mx))
		_chain_left = _chain_n
		model.set_pose("swing_up" if weapon == "sopa" else ("windup" if not _heavy_next else "swing_up"), 0.7 if _heavy_next else 0.5)

	var side_v: = to.normalized().rotated(Vector3.UP, PI * 0.5) * _strafe * 1.1
	if health < 40.0 and not is_crew:
		side_v -= to.normalized() * 0.6
	return side_v


func blocked_by_target() -> void :
	_attack_cd = maxf(_attack_cd, randf_range(0.7, 1.1))
	_windup = -1.0
	if model:
		model.set_pose("stagger", 0.45)
	var back: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)) * -1.0 if model else Vector3.ZERO
	_dodge_dir = back * 2.5
	_dodge_t = 0.18

func is_blocking() -> bool:
	return _block_t > 0.0 and stun_t <= 0.0

func is_stunned() -> bool:
	return stun_t > 0.0

## v0.46.1: her karede — denge yenilenir, sersemleme ve sayaçlar azalır
func _combat_tick(delta: float) -> void:
	_poise_t += delta
	if _poise_t > 1.3 and poise < 100.0:
		poise = minf(100.0, poise + delta * 32.0)
	_punish_cd -= delta
	_read = maxf(0.0, _read - delta * 0.02)
	if _retreat_t > 0.0:
		_retreat_t -= delta
	if stun_t > 0.0:
		stun_t -= delta
		if _stun_lbl:
			_stun_lbl.rotation.y += delta * 4.0
		if stun_t <= 0.0:
			stun_t = 0.0
			if _stun_lbl:
				_stun_lbl.visible = false
			if model.pose == "stagger":
				model.set_pose("")

## v0.46.1: denge — darbeler dengeyi bozar; ağır vuruş savunmayı daha çabuk kırar (hasar uygulandıktan sonra çağrılır)
func _poise_hit(attacker: Node3D, dmg: float, heavy: bool, was_block: bool) -> void:
	_poise_t = 0.0
	if attacker == player:
		_read = minf(1.0, _read + 0.07)
	var pd: = dmg * (2.4 if heavy else 1.6) / (0.3 if was_block else 1.0) * (0.9 if was_block else 1.0)
	if was_block and not heavy:
		pd *= 0.55
	poise -= pd
	if poise <= 0.0 and stun_t <= 0.0 and health > 0.0 and state != S.SURRENDER:
		_stun(attacker)
		if was_block and attacker == player and main:
			main.hud.show_notify(tr("Savunmasını kırdın!"))

## v0.46.1: denge bitti — sersemler (savunması kırılır), bitirici darbeye açık kalır
func _stun(attacker: Node3D) -> void:
	stun_t = 1.0 if is_crew else 1.6
	poise = 100.0
	_windup = -1.0
	_block_t = 0.0
	_chain_left = 0
	_attack_cd = maxf(_attack_cd, 0.6)
	model.set_pose("stagger", stun_t)
	if _stun_lbl == null:
		_stun_lbl = Label3D.new()
		_stun_lbl.text = "* * *"
		_stun_lbl.font_size = 64
		_stun_lbl.pixel_size = 0.004
		_stun_lbl.modulate = Color(1.0, 0.86, 0.2)
		_stun_lbl.outline_size = 10
		_stun_lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		_stun_lbl.position = Vector3(0, 2.15, 0)
		_stun_lbl.no_depth_test = false
		add_child(_stun_lbl)
	_stun_lbl.visible = true
	if attacker == player and main and not Game.flags.get("tip_stun", false):
		Game.flags["tip_stun"] = true
		main.hud.show_notify(tr("Rakibin sersemledi! Hemen vur: bitirici darbe."))

func is_winding_up() -> bool:
	return _windup >= 0.0


func _hit_fx(attacker: Node3D, dmg: float, heavy: bool, lethal: bool) -> void :
	if attacker == null:
		return
	var from: = attacker.global_position - global_position
	from.y = 0
	model.set_pose("")
	model.play_hit(from.normalized() if from.length() > 0.01 else Vector3.FORWARD, heavy)
	if main == null or main.fx == null:
		return
	var dir: = - from.normalized()
	if lethal and dmg > 10.0:
		main.fx.blood(global_position + Vector3(0, 1.2, 0), dir, clampf(dmg / 40.0, 0.3, 1.2), global_position.y)
		if health < 50.0:
			main.fx.drip(self, 10.0)
	elif heavy and randf() < 0.5:
		main.fx.blood(global_position + Vector3(0, 1.6, 0), dir, 0.2, global_position.y)


func take_bullet(attacker: Node3D, dmg: float, dir: Vector3, head: bool) -> void :
	_block_t = 0.0
	take_hit(attacker, dmg, true, true)
	if is_alive() and state != S.DOWN:
		model.play_hit( - dir, head)
		_knock = Vector3(dir.x, 0, dir.z) * 2.5



func npc_fire(target: Node3D, gun_id: String, acc: float, dmg: float) -> void :
	if main == null or target == null:
		return
	model.set_weapon(gun_id)
	var w: Dictionary = Game.ITEMS.get(gun_id, Game.ITEMS["tabanca"])
	var muzzle: = model.muzzle_pos()
	var aim: = target.global_position + Vector3(0, 1.15, 0)
	var dist: = muzzle.distance_to(aim)
	var chance: = clampf(acc - dist / 45.0, 0.08, 0.92)
	if target == player:
		if player.velocity.length() > 4.0:
			chance *= 0.55
		if player.crouching:
			chance *= 0.75
		if player.in_cover_from(muzzle):
			chance *= 0.35   # v0.64.0: alçak siperin arkasında
		if player.aiming:
			chance *= 1.1
	var los: bool = main.has_los(muzzle, aim)
	if not los:
		chance = 0.0
	var hit: = randf() < chance
	var end: = aim
	if not hit:
		var miss: = Vector3(randf_range(-1, 1), randf_range(-0.4, 0.8), randf_range(-1, 1)).normalized() * randf_range(0.6, 1.8)
		var dir: = (aim + miss - muzzle).normalized()
		var q: = PhysicsRayQueryParameters3D.create(muzzle, muzzle + dir * 60.0, 1 | (1 << 2))
		var res: = get_world_3d().direct_space_state.intersect_ray(q)
		end = res["position"] if not res.is_empty() else muzzle + dir * 60.0
		if not res.is_empty():
			main.fx.impact(res["position"], res["normal"], false)
	main.fx.muzzle(muzzle, gun_id in ["pompali", "altipatlar"])
	main.fx.tracer(muzzle, end)
	if gun_id != "altipatlar":
		main.fx.shell(muzzle, Vector3(cos(model.rotation.y), 0, - sin(model.rotation.y)), global_position.y)
	Sfx.play_at(str(w.get("ses", "pistol")), muzzle, get_parent(), 2.0, randf_range(0.95, 1.05))
	model.play_action(str(w.get("tepme", "recoil")), 0.2)
	main.on_gunshot(global_position, self)
	if hit and target.has_method("take_hit"):
		target.take_hit(self, dmg, false, true)


func hear(_pos: Vector3, _source: Node3D, _loud: float, _kind: String = "ses") -> void :
	pass

func take_hit(attacker: Node3D, dmg: float, heavy: bool, lethal: bool = false) -> void :
	if state == S.DOWN or state == S.HOME or state == S.DEAD:
		return
	var was_block: = is_blocking()
	if was_block:
		dmg *= 0.3
	if has_meta("sparring"):
		# v0.80.0: ring maçı — gerçek vuruş ama suç/hafıza/kaçış yok, can 12'nin altına inmez
		health = maxf(RingMatch.COACH_FLOOR, health - dmg)
		_poise_hit(attacker, dmg, heavy, was_block)
		Sfx.play_at("punch", global_position + Vector3(0, 1.4, 0), get_parent(), -2.0, randf_range(0.85, 1.15))
		_hit_fx(attacker, dmg, heavy, false)
		_knock = ((global_position - attacker.global_position) * Vector3(1, 0, 1)).normalized() * (3.0 if heavy else 1.5)
		_windup = -1.0
		var rm = get_meta("sparring")
		if is_instance_valid(rm):
			rm.on_coach_hit(dmg)
		return
	if is_crew:
		dmg *= CREW_DMG_MULT   # v0.75.0: ekip üyelerinin canı 2 kat
	health -= dmg
	_poise_hit(attacker, dmg, heavy, was_block)
	Sfx.play_at("stab" if lethal and dmg > 14.0 else "punch", global_position + Vector3(0, 1.4, 0), get_parent(), -2.0, randf_range(0.85, 1.15))
	_hit_fx(attacker, dmg, heavy, lethal)
	_knock = ((global_position - attacker.global_position) * Vector3(1, 0, 1)).normalized() * (4.0 if heavy else 2.0)
	_windup = -1.0
	var by_player: = attacker == player
	if by_player:
		change(12.0 * (1.0 - traits["cesaret"]), 14.0 * (0.4 + traits["saldirganlik"]), -10.0, -2.0, -6.0)
		remember("kavga", 1.0)
	if health <= 0.0:
		health = 0.0
		if lethal:
			die(attacker)
		else:
			knock_out(attacker)
		return
	if is_crew:
		if state != S.FIGHT and attacker != player:
			start_fight(attacker)
		return
	if state == S.SURRENDER and by_player and main:
		main.events.report("zulum", player, self, global_position, 3.0, true)
	if state != S.FIGHT and state != S.SURRENDER:
		if main:
			main.on_npc_attacked(self, attacker)
		if traits["cesaret"] > 0.45 or traits["saldirganlik"] > 0.6:
			start_fight(attacker)
		else:
			say(DialogueDB.line("kavga_yardim", self), 2.0)
			if main:
				main.call_friends(self, attacker)
			_flee_from = attacker.global_position
			set_state(S.FLEE)


func die(killer: Node3D) -> void :
	if state == S.DEAD:
		return
	if is_crew:

		health = 0.0
		knock_out(killer)
		return
	if story_action != "":

		health = 0.0
		knock_out(killer)
		return
	_release_seat()
	_end_floor_timer()
	set_state(S.DEAD)
	_dead_t = 0.0
	model.set_pose("")
	model.set_knocked(true)
	model.set_weapon("")
	collision_layer = 0
	collision_mask = 1
	if interact:
		interact.enabled = false
	if main and main.fx:
		main.fx.pool(global_position - Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)) * 0.6, randf_range(1.1, 1.6))
	Sfx.play_at("fall", global_position, get_parent(), -2.0)
	if main:
		main.on_npc_died(self, killer)

## v0.74.0: bayılan/ölen karakter havada kalmasın — yer çekimi, savrulma sönümü, en son çare yere ışın atıp oturtma
func _settle_body(delta: float) -> void:
	if _settled:
		return
	_settle_t += delta
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.2
	_knock = _knock.move_toward(Vector3.ZERO, delta * 9.0)
	velocity.x = _knock.x
	velocity.z = _knock.z
	move_and_slide()
	if is_on_floor() and _knock.length_squared() < 0.01:
		_settled = true
		velocity = Vector3.ZERO
	elif _settle_t > 2.5:
		var sp: = get_world_3d().direct_space_state
		var q: = PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 0.5, 0), global_position + Vector3(0, -30, 0), 1)
		q.exclude = [get_rid()]
		var hit: = sp.intersect_ray(q)
		global_position.y = (hit["position"] as Vector3).y + 0.02 if not hit.is_empty() else 0.05
		velocity = Vector3.ZERO
		_settled = true

## yerdeyken tetiklenen bayılma/ölüm: düşme zamanlayıcısı kalkışı tetiklemesin (eskiden bayılan biri ayakta donuyordu)
func _end_floor_timer() -> void:
	if _floor_t > 0.0:
		_floor_t = 0.0
		RagdollController.active.erase(self)
	_settled = false
	_settle_t = 0.0

func knock_out(attacker: Node3D) -> void :
	_end_floor_timer()
	if is_crew and main and main.get("crew_talk") != null:
		main.crew_talk.on_crew_down(self)
	if is_crew:
		crew_injured()
		return
	set_state(S.DOWN)
	model.set_pose("")
	model.set_knocked(true)
	collision_layer = 0
	if interact:
		interact.enabled = false
	if attacker == player:
		remember("nakavt", 2.0)
		change(60.0, 30.0, -40.0, 0.0, -30.0)
		if main:
			main.events.report("nakavt", player, self, global_position, 3.0, true)


func hit_by_car(car: Node, spd: float) -> void :
	if spd < 2.5 or state in [S.DOWN, S.HOME, S.DEAD]:
		return
	if is_crew:

		health -= spd * (6.0 if spd > 11.0 else 3.0) * CREW_DMG_MULT
		_knock = ((global_position - car.global_position) * Vector3(1, 0, 1)).normalized() * 3.0
		if health <= 0.0:
			health = 0.0
			knock_out(car)
		return
	if spd > 11.0:
		var by_p: bool = car == (player.vehicle if player else null)
		die(player if by_p else car)
		if not by_p and main:
			main.events.report("kaza", car, self, global_position, 2.5, false)
		return
	health -= spd * 3.0
	_end_floor_timer()
	_knock = ((global_position - car.global_position) * Vector3(1, 0, 1)).normalized() * minf(spd * 0.45, 5.0)
	set_state(S.DOWN)
	model.set_knocked(true)
	collision_layer = 0
	if interact:
		interact.enabled = false
	if car == (player.vehicle if player else null):
		remember("arac_carp", 1.5)
		change(30.0, 30.0, -25.0, -5.0, -20.0)
		if main:
			main.events.report("arac_carp", player, self, global_position, 2.0, true)
	else:
		# v0.74.0: trafik/polis aracının çarptığı yaya — suç değil "kaza"; çevredekiler toplanır, ambulans arar
		_hit_by_ai = true
		if main:
			main.events.report("kaza", car, self, global_position, 1.5, false)
	state_t = 4.0



func crew_injured() -> void :
	_release_seat()
	_end_floor_timer()
	_fight_target = null
	health = 0.0
	crew_hosp = CREW_HOSP_T
	set_state(S.DOWN)
	model.set_pose("")
	model.set_knocked(true)
	model.set_weapon("")
	collision_layer = 0
	if interact:
		interact.enabled = false
	say(["Abi... yaralandım...", "Ah! Vuruldum abi...", "Kalkamıyorum..."].pick_random(), 2.0)
	if main and main.get("hud") != null:
		main.hud.show_notify("%s yaralandı! Ambulans hastaneye kaldırıyor; 1 dakika içinde geri döner." % npc_name)

func _crew_hospital_tick() -> void :
	if visible and state_t > CREW_DOWN_T:

		_show(false)
		if main:
			global_position = main.world.points.get("hosp_door_out", home) + Vector3(0, 0.1, 0.0)
		reset_physics_interpolation()
	if state_t >= crew_hosp:
		crew_discharge()


func crew_discharge() -> void :
	crew_hosp = -1.0
	if main:
		global_position = main.world.points.get("hosp_door_out", global_position) + Vector3(randf_range(-1.2, 1.2), 0.1, -1.6)
	reset_physics_interpolation()
	_show(true)
	model.set_knocked(false)
	collision_layer = 1 << 3
	health = 100.0
	if interact:
		interact.enabled = true
	if weapon != "":
		model.set_weapon(weapon)
	if not is_crew:
		set_state(S.ROUTINE)
		return
	say(["Taburcu oldum abi, geliyorum!", "Dikişler tuttu, buradayım.", "Doktor dinlen dedi, ben seni dinlerim abi."].pick_random(), 2.4)
	if main and main.get("hud") != null:
		main.hud.show_notify("%s hastaneden taburcu oldu, yanına geliyor." % npc_name)
	_resume()


func chat_line() -> String:
	return DialogueDB.line("sohbet", self)



func join_crew(slot: int) -> void :

	var tan: Array = Game.flags.get("tanidik", [])
	if not tan.has(npc_id):
		tan.append(npc_id)
		Game.flags["tanidik"] = tan
	if state == S.HOME:
		global_position = home + Vector3(0, 0.1, 0)
	is_crew = true
	_crew_slot = slot
	group = "ekip"
	hostile_to_player = false
	_release_seat()
	if model.pose == "sit":
		model.set_pose("")
	_show(true)
	set_state(S.FOLLOW)
	if main and main.get("crew_talk") != null:
		main.crew_talk.on_join(self)

func _get_in(car: Node3D) -> void:
	riding = car
	visible = false
	# v0.46.0: boş koltuk varsa camdan görünür şekilde oturur
	var si: = CarSeats.free_seat(car)
	if si > 0:
		CarSeats.seat(car, model, si)
	collision_layer = 0
	collision_mask = 0
	if interact:
		interact.enabled = false

func _get_out() -> void:
	var car: = riding
	riding = null
	CarSeats.unseat(model)
	visible = true
	collision_layer = 1 << 3
	collision_mask = 1 | (1 << 1) | (1 << 3)
	if interact:
		interact.enabled = true
	if is_instance_valid(car):
		var side: Vector3 = car.global_transform.basis.x * (2.0 if _crew_slot % 2 == 0 else -2.0)
		global_position = car.global_position + side - car.global_transform.basis.z * (0.6 * float(_crew_slot / 2)) + Vector3(0, 0.15, 0)

func leave_crew() -> void :
	if riding != null:
		_get_out()
	if sag_kol:
		# v0.28.0: sağ kol ekipten çıkınca emanet silahı sahibine döner
		var g: = str(Game.flags.get("sag_kol_gun", ""))
		if g != "":
			Game.add_item(g, 1, true)
			Game.flags.erase("sag_kol_gun")
		Game.flags.erase("sag_kol")
		sag_kol = false
		crew_gun = ""
		model.set_weapon(weapon)
	if crew_hosp >= 0.0:

		crew_hosp = -1.0
		model.set_knocked(false)
		health = 100.0
		_show(true)
	if main and main.get("crew_talk") != null:
		main.crew_talk.on_leave(self)
	is_crew = false
	crew_hold = Vector3.INF
	crew_stance = "saldir"
	group = "gencler"
	_fight_target = null
	set_state(S.ROUTINE)
	_place = ""
	update_routine(true)

var _crew_say_t: = 0.0
var _enemy_scan: = 0.0

# ------------------------------------------------------------------ v0.65: ekip — eve girince Sanayi'de bekleme durum makinesi
enum CM {FOLLOW_PLAYER, GO_TO_INDUSTRIAL_AREA, SIT_AND_WAIT, RETURN_TO_PLAYER}
const CM_NAMES: = ["FOLLOW_PLAYER", "GO_TO_INDUSTRIAL_AREA", "SIT_AND_WAIT", "RETURN_TO_PLAYER"]
var crew_mode: int = CM.FOLLOW_PLAYER
var _cm_path: PackedVector3Array = PackedVector3Array()
var _cm_i: = 0
var _cm_target: = Vector3.INF
var _cm_repath: = 0.0
var _cm_fail: = 0
var _cm_last: = Vector3.INF
var _cm_stuck: = 0.0
var _cm_stuck_flag: = false
var _cm_idle: = 0.0
var _cm_chat: = 0.0

func _cm_set(m: int) -> void :
	if crew_mode == m:
		return
	if OS.has_environment("HIRT_CREW_LOG"):
		print("[EKIP] %s: %s -> %s" % [npc_name, CM_NAMES[crew_mode], CM_NAMES[m]])
	crew_mode = m
	_cm_path = PackedVector3Array()
	_cm_i = 0
	_cm_fail = 0
	_cm_repath = 0.0
	_cm_stuck = 0.0
	_cm_last = Vector3.INF

func _cm_stand() -> void :
	_release_seat()
	if model.pose in ["sit", "sit_hold"]:
		model.set_pose("")
	model.look_at_point(null)

## Hedefe nav ile yürür; takılırsa yeniden yol arar, olmazsa ekran dışındaysa güvenli noktaya taşır. true = vardı.
func _cm_walk(target: Vector3, delta: float, arrive_d: float) -> Variant:
	var flat: = Vector2(target.x - global_position.x, target.z - global_position.z)
	if flat.length() < arrive_d:
		return true
	_cm_repath -= delta
	if _cm_path.size() < 2 or (_cm_repath <= 0.0 and _cm_stuck_flag) or _cm_target.distance_to(target) > 6.0:
		_cm_stuck_flag = false
		_cm_target = target
		_cm_repath = 1.6
		_cm_path = main.pednav.path(global_position, target)
		_cm_i = 0
		if _cm_path.size() < 2 and flat.length() > 6.0:
			_cm_fail += 1
	# takılma: 3 sn'de 0.4 m'den az ilerleme
	_cm_stuck += delta
	if _cm_stuck >= 3.0:
		if _cm_last != Vector3.INF and global_position.distance_to(_cm_last) < 0.4:
			_cm_fail += 1
			_cm_repath = 0.0
			_cm_stuck_flag = true
		_cm_last = global_position
		_cm_stuck = 0.0
	if _cm_fail >= 3:
		# ulaşılamıyor: yalnız ekran dışındaysa hedefin yakınına güvenli nokta (nav doğrulamalı)
		_cm_fail = 0
		if not visible_on_screen:
			var sp: Vector3 = main.territory.safe_spawn(target, "")
			global_position = sp
			_path = PackedVector3Array()
			velocity = Vector3.ZERO
			print("[EKIP] %s hedefe ulaşamadı, güvenli noktaya taşındı: %s" % [npc_name, str(sp)])
			return null
	var wp: Vector3 = target
	if _cm_path.size() >= 2:
		while _cm_i < _cm_path.size() - 1 and Vector2(_cm_path[_cm_i].x - global_position.x, _cm_path[_cm_i].z - global_position.z).length() < 0.9:
			_cm_i += 1
		wp = _cm_path[_cm_i]
	var dv: = wp - global_position
	dv.y = 0
	if dv.length() < 0.05:
		return null
	var spd: = 7.2 if flat.length() > 12.0 else (4.0 if flat.length() > 3.0 else 2.2)
	velocity_cmd = _avoid(dv.normalized() * spd)
	return null

var velocity_cmd: = Vector3.ZERO

## Eve girince / çıkınca ekip davranışı. null = normal takip devam etsin, Vector3 = bu karenin hızı.
func _crew_home_logic(delta: float) -> Variant:
	var at_home: bool = main.player_at_home()
	if crew_mode == CM.FOLLOW_PLAYER and not at_home:
		return null
	match crew_mode:
		CM.FOLLOW_PLAYER:
			# oyuncu eve girdi: boş Sanayi oturağını ayır (ayrı ayrı, üst üste binmesin)
			_release_seat()
			var ks = main.claim_seat("sanayi_kose", global_position, self)
			if ks != null:
				_seat = ks
				_cm_target = ks[0]
			else:
				var kc: Vector3 = main.world.points.get("sanayi_kose", global_position)
				_cm_target = main.territory.safe_spawn(kc + Vector3(-2.0 + 1.6 * (_crew_slot % 4), 0, 1.5 * float(_crew_slot / 4)), "")
			_cm_set(CM.GO_TO_INDUSTRIAL_AREA)
			return Vector3.ZERO
		CM.GO_TO_INDUSTRIAL_AREA:
			if not at_home:
				_cm_stand()
				_cm_set(CM.RETURN_TO_PLAYER)
				return Vector3.ZERO
			model.set_pose("")
			var r: Variant = _cm_walk(_cm_target, delta, 0.9)
			if r == true:
				if _seat != null:
					var fwd: = Vector3(sin(_seat[1]), 0, cos(_seat[1]))
					global_position = _seat[0] + fwd * 0.12
					model.rotation.y = _seat[1]
					model.set_pose("sit")
					_seated = true
				_cm_idle = randf_range(3.0, 8.0)
				_cm_chat = randf_range(8.0, 20.0)
				_cm_set(CM.SIT_AND_WAIT)
				return Vector3.ZERO
			return velocity_cmd
		CM.SIT_AND_WAIT:
			if not at_home:
				_cm_stand()
				_cm_set(CM.RETURN_TO_PLAYER)
				return Vector3.ZERO
			if _seat != null and global_position.distance_to(_seat[0]) > 1.6:
				_cm_set(CM.GO_TO_INDUSTRIAL_AREA)
				_cm_target = _seat[0]
				return Vector3.ZERO
			if _seat != null and model.pose != "sit":
				model.set_pose("sit")
				_seated = true
			velocity = Vector3.ZERO
			# doğal boşta davranışı: etrafa bakınma, ara sıra sohbet
			_cm_idle -= delta
			if _cm_idle <= 0.0:
				_cm_idle = randf_range(3.0, 8.0)
				var base_yaw: float = float(_seat[1]) if _seat != null else model.rotation.y
				var tgt: = base_yaw + randf_range(-0.9, 0.9)
				var look: = global_position + Vector3(sin(tgt), 0.0, cos(tgt)) * 4.0 + Vector3(0, 1.5, 0)
				model.look_at_point(look)
			_cm_chat -= delta
			if _cm_chat <= 0.0:
				_cm_chat = randf_range(18.0, 40.0) + float(_crew_slot) * 4.0
				say(["Abi içeride uzun kalır bu.", "Bir çay iyi giderdi.", "Sanayi bu saatte güzel oluyor.", "Beklemeyi severim, huzur var."].pick_random(), 2.4)
			model.animate(0.0, delta)
			return Vector3.ZERO
		CM.RETURN_TO_PLAYER:
			if at_home:
				_cm_stand()
				_cm_set(CM.FOLLOW_PLAYER)
				return null
			var tp: Vector3 = player.global_position
			var r2: Variant = _cm_walk(tp - Vector3(sin(player.model.rotation.y), 0, cos(player.model.rotation.y)) * (2.0 + float(_crew_slot) * 0.8), delta, 2.2)
			if r2 == true:
				_cm_set(CM.FOLLOW_PLAYER)
				return null
			return velocity_cmd
	return null

func _crew_follow(delta: float) -> Vector3:
	_crew_say_t -= delta
	if player == null:
		return Vector3.ZERO
	if crew_hold == Vector3.INF and riding == null and main and main.has_method("player_at_home") and player.vehicle == null:
		var hl: Variant = _crew_home_logic(delta)
		if hl is Vector3:
			return hl
	model.set_pose("")

	_enemy_scan -= delta
	if main and riding == null and _enemy_scan <= 0.0 and health > 30.0:
		_enemy_scan = 0.4
		var enemy: Node3D = main.find_enemy_for(self)
		if enemy != null and crew_stance == "savun":
			var et = enemy.get("_fight_target")
			if not (et == player or (et is NPC and et.is_crew)):
				enemy = null
		if enemy != null and crew_hold != Vector3.INF and enemy.global_position.distance_to(crew_hold) > 12.0:
			enemy = null
		if enemy != null:
			start_fight(enemy)
			if _crew_say_t <= 0.0:
				_crew_say_t = 12.0
				say(main.crew_talk.fight_line(self) if main.get("crew_talk") else "Abi arkandayım!", 1.8)
			return Vector3.ZERO
	if health < 100.0:
		health = minf(100.0, health + delta * (6.0 if _retreat_t > 0.0 else 1.5))   # v0.46.1: geri çekilen hızlı toparlanır
	# v0.28.0: oyuncu arabaya binince yakındaki ekip de biner, inince iner
	if riding != null:
		if not is_instance_valid(riding) or player.vehicle != riding:
			_get_out()
		else:
			global_position = riding.global_position + Vector3(0, 0.3, 0)
			velocity = Vector3.ZERO
			if CarSeats.is_seated(model):
				if model.pose != "ride":
					model.set_pose("ride")
				model.animate(0.0, delta)
			return Vector3.ZERO
	elif player.vehicle != null and crew_hold == Vector3.INF and global_position.distance_to(player.vehicle.global_position) < 22.0:
		_get_in(player.vehicle)
		return Vector3.ZERO
	# v0.35.0: oyuncu evde / özel bir iç mekândaysa ekip içeri girmez, kapının önünde bekler
	if crew_hold == Vector3.INF and main and main.has_method("private_door"):
		var pdoor: Vector3 = main.private_door()
		if pdoor != Vector3.INF:
			var spot: = pdoor + Vector3(-1.2 + (_crew_slot % 3) * 1.2, 0, 0) + Vector3(0, 0, 0.9 * float(_crew_slot / 3))
			var tw: = spot - global_position
			tw.y = 0
			if tw.length() > 30.0:
				global_position = spot + Vector3(0, 0.1, 0)
				_path = PackedVector3Array()
				velocity = Vector3.ZERO
				return Vector3.ZERO
			if tw.length() < 0.7:
				return Vector3.ZERO
			return _avoid(tw.normalized() * (4.0 if tw.length() > 3.0 else 2.0))
	var anchor: Vector3 = player.global_position
	if crew_hold != Vector3.INF:

		var th: = crew_hold - global_position
		th.y = 0
		if th.length() < 0.8:
			model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
			return Vector3.ZERO
		return _avoid(th.normalized() * (4.0 if th.length() > 3.0 else 2.0))
	if player.vehicle != null:
		anchor = player.vehicle.global_position
		if global_position.distance_to(anchor) < 6.0:
			return Vector3.ZERO
	var fwd: = Vector3(sin(player.model.rotation.y), 0, cos(player.model.rotation.y))
	var right: = fwd.cross(Vector3.UP)
	var want: = anchor - fwd * (1.8 + (_crew_slot / 2) * 1.3) + right * (1.0 if _crew_slot % 2 == 0 else -1.0)
	var to: = want - global_position
	to.y = 0
	var d: = to.length()
	if global_position.distance_to(anchor) > 55.0 and not visible_on_screen:
		global_position = anchor - fwd * 3.0 + Vector3(0, 0.1, 0)
		return Vector3.ZERO
	if d < 0.8:
		model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
		return Vector3.ZERO

	var spd: = 7.2 if d > 7.0 else (4.0 if d > 2.5 else 2.2)
	return _avoid(to.normalized() * spd)


# ------------------------------------------------------------------ v0.64.0: gelişmiş dövüş tepkileri
## Yerdeyken / tutulurken her karede. true dönerse bu kare başka iş yapılmaz.
func _combat_floor(delta: float) -> bool:
	if _held_t > 0.0:
		_held_t -= delta
		if _held_by == null or not is_instance_valid(_held_by) or state in [S.DEAD, S.DOWN]:
			released()
			return false
		var fw: = Vector3(sin(_held_by.model.rotation.y), 0, cos(_held_by.model.rotation.y))
		var want: Vector3 = _held_by.global_position + fw * 0.85
		global_position = global_position.lerp(Vector3(want.x, global_position.y, want.z), minf(1.0, delta * 14.0))
		model.rotation.y = lerp_angle(model.rotation.y, _held_by.model.rotation.y + PI, minf(1.0, delta * 10.0))
		velocity = Vector3.ZERO
		_windup = -1.0
		model.animate(0.0, delta)
		if _held_t <= 0.0:
			released()
		return true
	if _floor_t > 0.0:
		var down_now: = RagdollController.tick(self, delta)
		if not is_on_floor():
			velocity.y -= gravity * delta
		else:
			velocity.y = -0.2
		velocity.x = _knock.x
		velocity.z = _knock.z
		_knock = _knock.move_toward(Vector3.ZERO, delta * 9.0)
		move_and_slide()
		model.animate(0.0, delta)
		return down_now
	return false

func grabbed_by(who: Node3D, dur: float) -> void:
	if state in [S.DEAD, S.DOWN] or is_crew:
		return
	_held_by = who
	_held_t = dur
	_windup = -1.0
	_attack_cd = maxf(_attack_cd, dur)
	model.set_pose("")
	model.play_action("hit_body", 0.5)
	if main and who == player:
		remember("kavga", 1.0)
		change(10.0, 16.0, -8.0, -2.0, -4.0)
		if state != S.FIGHT and traits["cesaret"] > 0.45:
			start_fight(who)

func released() -> void:
	_held_by = null
	_held_t = 0.0
	_attack_cd = maxf(_attack_cd, 0.7)

func _floor_up() -> void:
	_attack_cd = maxf(_attack_cd, 0.9)
	_windup = -1.0
	inj.balance = 60.0

## Oyuncu vuruşunun bölgesel etkisi (DamageSystem.melee_hit çağırır)
func combat_effect(info: Dictionary) -> void:
	if state in [S.DEAD, S.DOWN, S.HOME]:
		return
	var a: AttackData = info.get("attack")
	var zone: String = str(info.get("zone", "govde"))
	var dir: Vector3 = info.get("dir", Vector3.FORWARD)
	var dmg: float = float(info.get("dmg", 5.0))
	inj.injure(zone, dmg)
	var eff: = a.effect if a else ""
	var kb: float = a.knockback if a else 2.0
	var poise_k: float = a.poise if a else 1.0
	if is_blocking():
		return
	# tepki animasyonu
	var local: Vector3 = global_transform.basis.inverse() * (-dir)
	var mir: = local.x < 0.0
	if _floor_t <= 0.0:
		if zone.ends_with("bacak"):
			model.play_action("hit_leg", 0.5, 0.0, mir)
		elif eff == "push" or kb >= 4.0:
			model.play_action("hit_knockback", 0.6, 0.0, mir)
		elif zone == "govde" and poise_k >= 1.4:
			model.play_action("hit_gut", 0.5, 0.0, mir)
		elif eff == "stun" or (a and a.heavy):
			model.play_action("hit_spin", 0.55, 0.0, mir)
	if a and (a.heavy or poise_k >= 1.5):
		_windup = -1.0
		_attack_cd = maxf(_attack_cd, 0.5 + poise_k * 0.3)
	# etkiler
	match eff:
		"stun":
			if stun_t <= 0.0:
				_stun(info.get("attacker"))
		"push":
			_knock = dir * kb * 1.5
		"sweep", "knockdown":
			RagdollController.knock_down(self, dir, kb * 1.5, 1.8)
		"throw":
			RagdollController.knock_down(self, dir, kb * 1.4, 2.3)
		"counter":
			_knock = dir * kb * 1.2
	if eff == "" or eff == "push":
		_knock = dir * kb
	# denge ve duvara çarpma
	if _floor_t <= 0.0 and inj.hit_balance(poise_k * 14.0 + dmg * 0.6):
		RagdollController.knock_down(self, dir, kb * 1.2, 1.6)
	if kb >= 3.0 and _floor_t <= 0.0 or eff == "push":
		var kind: = DamageSystem.impact_environment(main, self, dir, kb * 1.5)
		if kind != "":
			health -= DamageSystem.WALL_DMG * (CREW_DMG_MULT if is_crew else 1.0)
			DamageSystem.apply_environment(main, self, kind, global_position + Vector3(0, 1.0, 0) + dir * 0.5)
			RagdollController.knock_down(self, dir * -0.2, 0.5, 1.8)
			if health <= 0.0:
				health = 1.0
				knock_out(info.get("attacker"))
