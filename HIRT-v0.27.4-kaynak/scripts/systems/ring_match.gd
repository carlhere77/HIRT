class_name RingMatch
extends Node
## v0.80.0: Dövüş salonunda Antrenör Cüneyt'le gerçek ring maçı — 3 raunt × 30 saniye, raunt arası 8 sn dinlenme.
## Ritim çubuğu/imleç yok: antrenör oyundaki gerçek NPC dövüş yapay zekâsıyla (NPC._fight: blok, kaçış, seri vuruş,
## aldatma) dövüşür, oyuncu kendi yumruk/tekme/blok/kaçış tuşlarıyla. Hasar gerçek ama idman güvenli:
##  * antrenörün vuruşları %45 hafif, oyuncunun canı 25'in altına inmez (inerse nakavt sayılır, maç biter);
##  * antrenörün canı 12'nin altına inmez (inerse oyuncu nakavtla kazanır);
##  * suç, tanık, polis, ekip müdahalesi yok (meta "sparring" — npc.gd/player.gd/events.gd/territory.gd).
## Ring görünmez iplerle çevrilir; maç bitince antrenör eski yerine döner.

const ROUNDS: = 3
const ROUND_T: = 30.0
const REST_T: = 8.0
const PLAYER_FLOOR: = 25.0
const COACH_FLOOR: = 12.0

static var active: RingMatch = null

var main: Node
var site: Dictionary          # DovusSalonu._sites girdisi
var inf: Dictionary
var npc: NPC
var walls: StaticBody3D
var phase: = "intro"          # intro / round / rest / end
var t: = 0.0
var rnd: = 0
var dealt: = [0.0, 0.0, 0.0]  # oyuncunun raunt başına verdiği hasar
var taken: = [0.0, 0.0, 0.0]  # antrenörün raunt başına verdiği hasar
var hits_p: = 0
var hits_c: = 0
var ko: = ""                  # "" / "oyuncu" (oyuncu kazandı) / "hoca"
var _obj_before: = ""
var _hp_start: = 100.0

static func begin(m: Node, e: Dictionary) -> void:
	if active != null and is_instance_valid(active):
		return
	if m.player.vehicle != null or m.player.is_down():
		return
	var rm: = RingMatch.new()
	rm.main = m
	rm.site = e
	rm.inf = e["info"]
	m.add_child(rm)
	active = rm
	rm._start()

func _start() -> void:
	var ip: IndoorPerson = site["coach"]
	# antrenör: sahnedeki IndoorPerson gizlenir, aynı görünümde dövüşebilen bir NPC gelir
	ip.visible = false
	ip.process_mode = Node.PROCESS_MODE_DISABLED
	if ip.interact:
		ip.interact.enabled = false
	ip._set_collision(false)
	npc = NPC.new()
	npc.npc_id = "ring_hoca_%d" % Time.get_ticks_msec()
	npc.setup_identity({"npc_name": DovusSalonu.COACH, "role": "antrenor", "group": "esnaf", "story_action": "",
		"traits": {"cesaret": 0.95, "saldirganlik": 0.55, "sabir": 0.75, "sosyal": 0.7}, "wealth": 0.4,
		"home": inf["ring_coach"], "work": inf["ring_coach"], "work_yaw": float(inf["ring_coach_yaw"]),
		"schedule": [], "friends": []}, site.get("look", {}))
	npc.set_meta("sparring", self)
	npc.set_meta("dovus_stil", "boks")
	npc.set_meta("dovus_kisilik", "experienced")
	npc.set_meta("elevated", true)
	npc.player = main.player
	npc.main = main
	main.add_child(npc)
	npc.global_position = inf["ring_coach"] + Vector3(0, 0.05, 0)
	npc.model.rotation.y = float(inf["ring_coach_yaw"])
	main.npcs.append(npc)
	_ropes(true)
	_hp_start = Game.health
	Game.health = maxf(Game.health, 70.0)
	Game.stamina = maxf(Game.stamina, 80.0)
	Game.stamina_changed.emit(Game.stamina)
	if Game.equipped != "":
		Game.equip("")
	_obj_before = main.hud.objective_base
	_corners()
	phase = "intro"
	t = 3.0
	main.hud.show_banner("RİNG MAÇI", "Antrenör Cüneyt · 3 raunt × 30 saniye")
	npc.say("Gardını al evlat. Üç raunt — acımam!", 2.6)

## görünmez ipler: ring içinde kal, antrenör de dışarı savrulmasın
func _ropes(on: bool) -> void:
	if not on:
		if is_instance_valid(walls):
			walls.queue_free()
		walls = null
		return
	walls = StaticBody3D.new()
	var c: Vector3 = inf["ring_c"]
	var yaw: float = float(inf.get("ring_yaw", 0.0))
	for k in 4:
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = Vector3(4.3, 2.2, 0.12)
		cs.shape = bs
		var a: = yaw + k * PI * 0.5
		cs.transform = Transform3D(Basis(Vector3.UP, a), Vector3(sin(a), 0, cos(a)) * 2.0 + Vector3(0, 1.1, 0))
		walls.add_child(cs)
	main.add_child(walls)
	walls.global_position = c

func _corners() -> void:
	main.player.teleport(inf["ring_p"] + Vector3(0, 0.08, 0), float(inf["ring_p_yaw"]))
	main.player.model.set_pose("guard")
	npc.global_position = inf["ring_coach"] + Vector3(0, 0.05, 0)
	npc.velocity = Vector3.ZERO
	npc.model.rotation.y = float(inf["ring_coach_yaw"])
	npc.reset_physics_interpolation()

func _pause_npc(on: bool) -> void:
	npc.set_physics_process(not on)
	if on:
		npc.state = NPC.S.ROUTINE
		npc._fight_target = null
		npc.hostile_to_player = false
		npc.velocity = Vector3.ZERO
		npc.model.set_pose("guard")

func _process(delta: float) -> void:
	if not is_instance_valid(npc) or npc.state == NPC.S.DEAD:
		_finish(true)
		return
	if main.player.vehicle != null:
		_finish(true)
		return
	if Game.equipped != "":
		Game.equip("")
		main.hud.show_notify("Ringde silah olmaz! Eldivenle dövüş.")
	t -= delta
	match phase:
		"intro":
			_pause_npc(true)
			npc.model.animate(0.0, delta)
			if t <= 0.0:
				_round_start()
		"rest":
			npc.model.animate(0.0, delta)
			Game.stamina = minf(100.0, Game.stamina + delta * 6.0)
			main.hud.set_objective("Dinlenme · %d sn · Sen %d – %d Hoca" % [ceili(maxf(t, 0.0)), _score(true), _score(false)])
			if t <= 0.0:
				_round_start()
		"round":
			# antrenör hep dövüş halinde kalsın (kaçış/teslim yok)
			if npc.state != NPC.S.FIGHT and npc._floor_t <= 0.0 and npc._held_t <= 0.0:
				npc.start_fight(main.player)
				npc.hostile_to_player = false
			main.hud.set_objective("RAUNT %d/%d · 0:%02d · Sen %d – %d Hoca" % [rnd, ROUNDS, ceili(maxf(t, 0.0)), _score(true), _score(false)])
			if ko != "":
				_finish(false)
			elif t <= 0.0:
				_round_end()

func _round_start() -> void:
	rnd += 1
	phase = "round"
	t = ROUND_T
	_corners()
	_pause_npc(false)
	npc.health = maxf(npc.health, 60.0) if rnd > 1 else 100.0
	npc.start_fight(main.player)
	npc.hostile_to_player = false
	npc.say(["Hadi bakalım!", "Gardın yukarıda!", "Son raunt, ne varsa göster!"][mini(rnd - 1, 2)], 1.6)
	main.hud.show_banner("RAUNT %d" % rnd, "Dövüş!")
	Sfx.play("whistle", -4.0, 1.25)

func _round_end() -> void:
	Sfx.play("whistle", -4.0, 1.0)
	if rnd >= ROUNDS:
		_finish(false)
		return
	phase = "rest"
	t = REST_T
	_pause_npc(true)
	_corners()
	var d: float = dealt[rnd - 1]
	var tk: float = taken[rnd - 1]
	var tip: String = "Bu raundu aldın, böyle devam!" if d > tk else ("Çok yedin; blok tut, sonra karşılık ver!" if tk > d + 10.0 else "Başa baş gidiyor, nefesini topla.")
	main.hud.show_banner("RAUNT %d BİTTİ" % rnd, tip, Color(0.8, 0.9, 1.0))
	npc.say(tip, 2.6)

func _score(player_side: bool) -> int:
	var s: = 0.0
	for k in 3:
		s += float(dealt[k] if player_side else taken[k])
	return int(round(s))

## npc.gd → antrenör vuruş yedi
func on_coach_hit(dmg: float) -> void:
	if phase != "round":
		return
	dealt[rnd - 1] += dmg
	hits_p += 1
	if npc.health <= COACH_FLOOR + 0.01 and ko == "":
		ko = "oyuncu"

## player.gd → oyuncu vuruş yedi
func on_player_hit(dmg: float) -> void:
	if phase != "round":
		return
	taken[rnd - 1] += dmg
	hits_c += 1
	if Game.health <= PLAYER_FLOOR + 0.01 and ko == "":
		ko = "hoca"

func _finish(aborted: bool) -> void:
	if phase == "end":
		return
	phase = "end"
	active = null
	_ropes(false)
	if is_instance_valid(npc):
		main.remove_npc(npc)
	var ip: IndoorPerson = site["coach"]
	if is_instance_valid(ip):
		ip.process_mode = Node.PROCESS_MODE_INHERIT
		ip.current = ""
		ip.update_schedule(Game.day_time, true)
	main.hud.set_objective(_obj_before)
	main.player.model.set_pose("")
	if aborted:
		main.hud.show_notify("Ring maçı yarıda kaldı.")
		queue_free()
		return
	var ps: = _score(true)
	var cs: = _score(false)
	var won: bool = ko == "oyuncu" or (ko == "" and ps > cs)
	var title: = "RING MAÇI"
	var txt: = ""
	if ko == "oyuncu":
		txt = "NAKAVT! Antrenör Cüneyt dizinin üstüne çöktü, eldiveniyle ringi yokladı:\n\"Tamam tamam... Bugünlük sen kazandın evlat. O sağ kroşe nereden geldi öyle?\""
	elif ko == "hoca":
		txt = "Antrenör seni köşeye sıkıştırdı, dizlerin titredi; hakem olsa sayardı. Cüneyt eldivenini uzatıp kaldırdı seni:\n\"Gardını düşürdün, ben de affetmedim. Toparlan, yarın yine gel.\""
	elif won:
		txt = "Üç raunt bitti, puanla sen kazandın (%d – %d).\n\"Ayakların iyiydi, yumrukların sertti. Böyle devam!\"" % [ps, cs]
	elif ps == cs:
		txt = "Üç raunt bitti, berabere (%d – %d).\n\"Fena değil evlat. Bir dahaki sefere bitir işi.\"" % [ps, cs]
	else:
		txt = "Üç raunt bitti, puanla hoca kazandı (%d – %d).\n\"Çok bekliyorsun. Önce blok, sonra hemen karşı vuruş!\"" % [cs, ps]
	txt += "\n\nİsabet: sen %d · hoca %d" % [hits_p, hits_c]
	# kazanım: güç antrenmanı puanı + dövüş puanı (günde bir kez tam ödül)
	var gym = main.get("gym")
	var today: bool = int(Game.flags.get("gym_ring_gun", -1)) == Game.day
	if not today:
		Game.flags["gym_ring_gun"] = Game.day
		var xp: = 40 if ko == "oyuncu" else (30 if won else 18)
		CombatProgression.add_xp(xp)
		txt += "\nDövüş puanı +%d" % xp
		if gym != null and gym.level("guc") < 5:
			var pnt: int = gym.points("guc") + 1
			if pnt >= gym.PER_LEVEL:
				Game.flags["guc"] = gym.level("guc") + 1
				Game.flags["guc_xp"] = 0
				txt += "\nGÜÇ SEVİYESİ ATLADI! (%d/5)" % gym.level("guc")
			else:
				Game.flags["guc_xp"] = pnt
	else:
		txt += "\n(Bugünün maç ödülünü aldın; yine de iyi idmandı.)"
	Game.day_time = minf(Game.day_time + 0.3, 23.95)
	Game.health = maxf(Game.health, minf(_hp_start, 55.0))
	Game.stamina = maxf(0.0, Game.stamina - 20.0)
	Game.stamina_changed.emit(Game.stamina)
	main.hud.show_dialog(title, txt, [["Rövanş! (yeniden)", func(): RingMatch.begin(main, site)], ["Eyvallah hocam", Callable()]])
	queue_free()
