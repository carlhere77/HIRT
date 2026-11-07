class_name SideMissions
extends Node





var main: Node
var active: = ""
var _timer: = 0.0
var _car: Car = null
var _debtor: NPC = null
var _debtor_fear0: = 0.0
var debt_paid: = false
var marker: MeshInstance3D
const DROP: = Vector3(70.0, 0.3, -82.0)
const HARAC_SHOPS: = {"hasan": "Bakkal Hasan", "riza": "Berber Rıza", "bayram": "Fırıncı Bayram"}

func _ready() -> void :
	marker = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 40
	cm.radial_segments = 16
	cm.cap_top = false
	cm.cap_bottom = false
	marker.mesh = cm
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 1.0, 0.45, 0.18)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	marker.material_override = m
	marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marker.visible = false
	main.add_child(marker)

func stage() -> int:
	return int(Game.flags.get("m_stage", 0))


func harac_available() -> bool:
	return active == "" and stage() >= 5 and Game.zones.get("Çarşı", "") == "biz" and int(Game.flags.get("harac_done_day", -1)) != Game.day

func teslimat_available() -> bool:
	return active == "" and stage() >= 2 and int(Game.flags.get("teslimat_day", -1)) != Game.day

func alacak_available() -> bool:
	return active == "" and stage() >= 3 and not Game.flags.get("alacak_done", false)

func harac_pending(id: String) -> bool:
	return active == "harac" and not (Game.flags.get("harac_got", []) as Array).has(id)


func start_harac() -> void :
	active = "harac"
	Game.flags["harac_got"] = []
	main.hud.show_notify("Yan iş: Haraç Turu — Bakkal, berber ve fırıncıdan Cemil'in payını topla.")
	_update_text()

func collect_harac(id: String) -> void :
	if not harac_pending(id):
		return
	var got: Array = Game.flags.get("harac_got", [])
	got.append(id)
	Game.flags["harac_got"] = got
	Game.add_money(60, "Haraç: " + HARAC_SHOPS[id])
	Game.change_rep(-2, 2)
	var n: NPC = main.npc_by_id(id)
	if n:
		n.change(10.0, 6.0, -8.0, 4.0)
	if got.size() >= HARAC_SHOPS.size():
		Game.add_money(80, "Haraç turu tamam (Cemil'in primi)")
		Game.flags["harac_done_day"] = Game.day
		_finish("Haraç turu tamam: 260 ₺ kasada.")
	else:
		_update_text()


func start_teslimat() -> void :
	if main.player.vehicle != null:
		main.hud.show_notify("Önce araçtan in.")
		return
	active = "teslimat"
	Game.flags["teslimat_day"] = Game.day

	var sp: = Vector3(-27.0, 0.3, 5.6)
	for c in main.cars:
		if is_instance_valid(c) and c.mode == Car.Mode.PARKED and c.global_position.distance_to(sp) < 5.0:
			main.remove_car(c)
	_car = main.spawn_car(sp, PI * 0.5, "mission", Color(0.08, 0.1, 0.18), "Kemal'in BWM F30'u", "bavyera")
	_timer = 0.0
	main.hud.show_notify("Yan iş: Teslimat — Sanayinin önündeki lacivert BWM F30'a bin, Güney Sokakları'ndaki alıcıya götür. Süre arabaya binince başlar (120 sn).")
	_update_text()


func start_alacak() -> void :
	var best_d: = INF
	for n in main.npcs:
		if is_instance_valid(n) and n is NPC and not (n is GangMember) and n.role in ["isci", "esnaf", "genc"] and n.story_action == "" and not n.is_crew and n.is_alive() and n.state not in [NPC.S.HOME, NPC.S.DOWN, NPC.S.DEAD] and n.global_position.x < 200.0:
			var d: float = n.global_position.distance_to(main.player.global_position)
			if d > 25.0 and d < best_d:
				best_d = d
				_debtor = n
	if _debtor == null:
		main.hud.show_notify("Rüstem: Bugün borçluyu kimse görmemiş.")
		return
	active = "alacak"
	debt_paid = false
	_debtor_fear0 = _debtor.korku
	main.hud.show_notify("Yan iş: Alacak — %s, Rüstem'e 300 ₺ borçlu. Yeşil işarette. Konuş ve parayı iste; vermezse yere ser." % _debtor.npc_name)
	_update_text()


func process(delta: float) -> void :
	match active:
		"teslimat":
			if _car == null or not is_instance_valid(_car):
				_finish("Teslimat iptal: araba ortada yok.", false)
				return
			if main.player.vehicle != _car and _timer == 0.0:
				_set_marker(_car.global_position)
				main.hud.set_side_objective("Yan iş — Teslimat: sanayinin önündeki BWM F30'a bin")
				return
			if _timer == 0.0:
				_timer = 120.0
			_timer -= delta
			_set_marker(DROP)
			var near: = _car.global_position.distance_to(DROP) < 8.0
			if near and main.player.vehicle == _car and absf(_car.speed) < 3.0:
				Game.add_money(250, "Teslimat")
				Game.change_rep(0, 3)
				if main.player.vehicle == _car:
					main.exit_vehicle_forced()
				var c: = _car
				_car = null
				_finish("Araba teslim edildi: +250 ₺. Alıcı memnun.")
				c.make_parked()
				main.get_tree().create_timer(4.0).timeout.connect( func():
					if is_instance_valid(c) and main.player.vehicle != c:
						main.remove_car(c))
				return
			if _timer <= 0.0:
				var lc: = _car
				_car = null
				_finish("Teslimat başarısız: geç kaldın, alıcı gitti.", false)
				if main.player.vehicle != lc:
					main.remove_car(lc)
				return
			main.hud.set_side_objective("Yan iş — Teslimat: arabayı alıcıya götür (%d sn)" % int(_timer))
		"alacak":
			if _debtor == null or not is_instance_valid(_debtor):
				_finish("Alacak iptal.", false)
				return
			_set_marker(_debtor.global_position)
			if _debtor.state == NPC.S.DEAD:
				Game.flags["alacak_done"] = true
				Game.change_rep(-6, 2)
				_finish("Ölüden alacak alınmaz... Rüstem memnun değil.", false)
			elif debt_paid or _debtor.state == NPC.S.DOWN or _debtor.korku - _debtor_fear0 > 25.0:
				Game.flags["alacak_done"] = true
				Game.add_money(150, "Alacak tahsilatı (Rüstem'in payı düşüldü)")
				Game.change_rep(-2, 5)
				_finish("%s borcunu ödedi: +150 ₺." % _debtor.npc_name)
		"harac":

			var tgt: NPC = null
			var bd: = INF
			for id in HARAC_SHOPS:
				if harac_pending(id):
					var k: NPC = main.npc_by_id(id)
					if k and k.global_position.distance_to(main.player.global_position) < bd:
						bd = k.global_position.distance_to(main.player.global_position)
						tgt = k
			if tgt:
				_set_marker(tgt.global_position)
			else:
				marker.visible = false
	if active == "":
		marker.visible = false

func _set_marker(p: Vector3) -> void :
	marker.visible = true
	marker.global_position = p + Vector3(0, 20, 0)

func _update_text() -> void :
	match active:
		"harac":
			var left: Array = []
			for id in HARAC_SHOPS:
				if harac_pending(id):
					left.append(HARAC_SHOPS[id])
			main.hud.set_side_objective("Yan iş — Haraç Turu: " + ", ".join(left))
		"alacak":
			main.hud.set_side_objective("Yan iş — Alacak: %s'i bul (yeşil işaret)" % _debtor.npc_name)
		_:
			main.hud.set_side_objective("")

func _finish(msg: String, ok: bool = true) -> void :
	active = ""
	_debtor = null
	marker.visible = false
	main.hud.set_side_objective("")
	main.hud.show_notify(msg)
	if ok:
		Sfx.play("cash", -4.0)


func cancel() -> void :
	if active == "sanayi" and main and main.get("sanayi") != null and main.sanayi.jobs:
		main.sanayi.jobs.cancel("")
	if active == "teslimat" and _car != null and is_instance_valid(_car) and main.player.vehicle != _car:
		main.remove_car(_car)
	_car = null
	active = ""
	_debtor = null
	if marker:
		marker.visible = false
	if main and main.hud:
		main.hud.set_side_objective("")


func is_debtor(n: Node) -> bool:
	return active == "alacak" and n == _debtor

func ask_debt(n: NPC) -> void :
	if not is_debtor(n):
		return
	var rep: = Game.rep_sokak / 100.0
	var armed: = Game.equipped != ""
	var chance: float = 0.35 + rep * 0.4 + (0.25 if armed else 0.0) + (0.15 if main.crew_size() > 0 else 0.0) + n.korku / 200.0 - n.traits["cesaret"] * 0.3
	if randf() < chance:
		debt_paid = true
		main.hud.show_dialog(n.npc_name, ["Tamam, tamam! Al işte, Rüstem'e söyle bir daha kapıma gelmesin.", "Bu ay sıkışıktım abi... Al, hepsi bu. Rüstem'e selam söyle.", "Peki... Al. Ama bilsin, bu iş böyle olmaz."].pick_random(), [["(Parayı al)", Callable()]])
	else:
		main.hud.show_dialog(n.npc_name, ["Rüstem'e borcum falan yok! Defol!", "Sen kim oluyorsun da benden para istiyorsun? Gel bakalım!", "Para mı? Al sana para!"].pick_random(), [["...", func(): n.start_fight(main.player)]])
