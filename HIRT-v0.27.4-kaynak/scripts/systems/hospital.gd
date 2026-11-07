class_name Hospital
extends Node







var main: Node
var staff: Dictionary = {}
var patients: Dictionary = {}
const NAMES: = {"haydar": "Kasap Haydar", "remzi": "Tilki Remzi", "necmi": "Çakal Necmi", "yasar": "Bıçkın Yaşar", "rifat": "Kartal Rıfat", 
	"selim": "Drift Selim", "harun": "Sessiz Harun", "kenan": "Kurt Kenan", "necati": "Çaycı Necati", "sedat": "Topal Sedat", "necmi2": "Çakal Necmi"}
const BED_OF: = {"haydar": 2, "remzi": 4, "necmi": 5, "yasar": 1, "rifat": 3, 
	"selim": 0, "harun": 1, "kenan": 2, "necati": 0, "sedat": 4, "necmi2": 5}
const FOREVER: = ["necmi", "rifat", "kenan", "necmi2"]
const BILL: = 250

func setup(m: Node) -> void :
	main = m
	var P: Dictionary = main.world.points
	var nurse: = _person("hemsire", "Hemşire Songül", {"gender": "f", "style": "coat", "top": Color(0.92, 0.94, 0.96), "bottom": Color(0.85, 0.88, 0.9), 
		"hair": "long", "hair_col": Color(0.25, 0.15, 0.08), "accent": Color(0.3, 0.6, 0.75), "build": 0.95, "shoes": "sneaker", "shoe_col": Color(0.95, 0.95, 0.95)}, 
		{"main": {"pos": P["hosp_nurse"], "yaw": 0.0, "pose": ""}})
	nurse.mumbles = ["Sıradaki hasta!", "Kimlik kartınızı alayım.", "Lütfen sırada bekleyin.", "Doktor Bey şu an serviste."]
	var doc: = _person("doktor", "Doktor Ferit", {"gender": "m", "style": "coat", "top": Color(0.97, 0.97, 0.97), "bottom": Color(0.2, 0.22, 0.28), 
		"hair": "short", "hair_col": Color(0.4, 0.38, 0.36), "age": "orta", "beard": false, "stubble": true, "build": 1.05, "shoes": "dress", "nose": 1.1}, 
		{"main": {"pos": P["hosp_doctor"], "yaw": PI, "pose": "", 
			"route": [P["hosp_doctor"], P["hosp_doctor"] + Vector3(-14.0, 0, -0.2), P["hosp_doctor"] + Vector3(-14.0, 0, 1.2)]}})
	doc.mumbles = ["Serumu kontrol edin.", "Tansiyon normal.", "Bu mahallede bıçak yarası eksik olmuyor...", "Röntgen sonucu geldi mi?"]
	Interactable.create(main, P["hosp_door_out"] + Vector3(0, 1, 0), 1.6, "Hastaneye gir", "hosp_enter")
	Interactable.create(main, P["hosp_exit"] + Vector3(0, 1, 0), 1.4, "Dışarı çık", "hosp_exit")
	Interactable.create(main, P["hosp_desk"] + Vector3(0, 1, 0), 1.3, "Danışma / vezne", "hosp_desk")
	refresh()

func _person(pid: String, nm: String, look: Dictionary, spots: Dictionary) -> IndoorPerson:
	var p: = IndoorPerson.new()
	look["skin"] = look.get("skin", People.SKINS[absi(hash(pid)) % People.SKINS.size()])
	p.setup(pid, nm, look, spots, [[0.0, "main"]])
	p.player = main.player
	p.set_meta("owner", self)
	main.add_child(p)
	p.interact = Interactable.create(p, Vector3(0, 1.0, 0), 1.5, "Konuş: " + nm, "indoor", p)
	p.update_schedule(0.0, true)
	p.said.connect( func(who, t):
		if main._started and who.global_position.distance_to(main.player.global_position) < 12.0:
			main.hud.show_subtitle(who.display_name, t))
	staff[pid] = p
	return p

func inside() -> bool:
	var p: Vector3 = main.player.global_position
	return absf(p.x - PlacesBuilder.HOSP_O.x) < 13.0 and absf(p.z - PlacesBuilder.HOSP_O.z) < 9.0


func hosp() -> Dictionary:
	if not Game.flags.has("hosp"):
		Game.flags["hosp"] = {}
	return Game.flags["hosp"]

func is_in(id: String) -> bool:
	return int(hosp().get(id, -1)) > Game.day or (int(hosp().get(id, -1)) == Game.day and Game.day_time < 10.0)


func admit(id: String, days: int) -> void :
	# aynı yatakta yatan başka biri varsa (FOREVER değilse) taburcu et: iki kişi tek yatağa düşmesin
	for o in BED_OF:
		if o != id and BED_OF[o] == BED_OF.get(id, -1) and hosp().has(o):
			hosp().erase(o)
	hosp()[id] = Game.day + days
	refresh()

func discharge(id: String) -> void :
	hosp().erase(id)
	refresh()

func refresh() -> void :
	var beds: Array = main.world.points["hosp_beds"]
	for id in NAMES:
		var want: = is_in(id)
		if want and not patients.has(id):
			var b: Array = beds[BED_OF[id]]
			var look: Dictionary = Territory.boss_look(id)
			var p: = IndoorPerson.new()
			p.setup(id, NAMES[id], look, {"yatak": {"pos": b[0], "yaw": 0.0, "pose": "bed"}}, [[0.0, "yatak"]])
			p.player = main.player
			p.set_meta("owner", self)
			p.mumbles = ["Ahh... kaburgam...", "Hemşire! Hemşire!", "Bu iş burada bitmedi...", "Su... biraz su..."]
			main.add_child(p)
			p.interact = Interactable.create(p, Vector3(0, 0.3, 0), 1.6, "Konuş: " + NAMES[id] + " (hasta)", "indoor", p)
			p.update_schedule(0.0, true)
			p.model.set_knocked(true)
			p.said.connect( func(who, t):
				if main._started and who.global_position.distance_to(main.player.global_position) < 10.0:
					main.hud.show_subtitle(who.display_name, t))
			patients[id] = p
		elif not want and patients.has(id):
			(patients[id] as Node).queue_free()
			patients.erase(id)

func on_new_day() -> void :
	for id in hosp().keys():
		if int(hosp()[id]) <= Game.day and not FOREVER.has(id):
			hosp().erase(id)
			main.missions.on_discharged(id)
	refresh()


func enter() -> void :
	Sfx.play("door", -6.0)
	main.player.teleport(main.world.points["hosp_spawn"], PI)
	main.cam.snap_behind(0.0)
	refresh()
	if Game.is_gun(Game.equipped) or Game.equipped != "":
		Game.equip("")
		main.hud.show_notify("Hastanede silah taşınmaz. Silahını çantana koydun.")

func exit_hospital() -> void :
	Sfx.play("door", -6.0)
	main.player.teleport(main.world.points["hosp_door_out"] + Vector3(0, 0.2, -1.2), PI)
	main.cam.snap_behind(PI)


func wake_player() -> void :
	var paid: = mini(BILL, Game.money)
	Game.money -= paid
	Game.log_money( - paid, "Hastane")
	Game.money_changed.emit(Game.money)
	Game.health = 100.0
	Game.stamina = 100.0
	Game.stamina_changed.emit(100.0)
	Game.day_time = fmod(Game.day_time + 6.0, 24.0)
	Game.flags["last_hosp_day"] = Game.day
	main.family.change_aile(-5)
	main.player.teleport(main.world.points["hosp_wake"], 0.0)
	main.cam.snap_behind(PI)
	refresh()
	var who: = "Annen ve baban koridorda bekliyor; annen ağlamaktan gözleri şişmiş." if main.family.aile() >= 30 else "Kimse gelmemiş. Telefonunda Kara Cemil'den bir cevapsız arama var."
	var bill: = "Hastane masrafı %d ₺ kesildi." % paid if paid >= BILL else "Masrafın %d ₺'sini ödeyebildin, gerisini Doktor Ferit üstlendi." % paid
	if Game.flags.get("sevgili", false) and not DemoGate.enabled():
		who += " Hırtiye başucunda; elinde bir kap çorba var."
		main.hirtiye.change_love(3)
	main.hud.show_dialog("Mahalle Devlet Hastanesi — ACİL", "Gözlerini hastanede açtın. Yaraların dikilmiş, kolunda serum var.\n\n" + who + "\n\n" + bill, [["Kalk", Callable()]])


func desk() -> void :
	var ch: Array = []
	if Game.health < 100.0:
		ch.append(["Pansuman ve ağrı kesici (60 ₺) — can dolar", func():
			if Game.spend(60):
				Game.health = 100.0
				main.hud.show_dialog("Hemşire Songül", "Geçmiş olsun. Pansumanı yaptık; iki gün yarayı ıslatma. Bir daha bu hâlde gelme.", [])])
	if Game.inventory.get("bandaj", 0) < 3:
		ch.append(["Sargı bezi al (40 ₺)", func(): Game.buy_item("bandaj")])
	var lines: = []
	for id in NAMES:
		if is_in(id):
			lines.append("%s — %d. yatakta, %s" % [NAMES[id], BED_OF[id] + 1, "taburcu: %d. gün" % int(hosp()[id]) if not FOREVER.has(id) else "polis gözetiminde"])
	ch.append(["Kapat", Callable()])
	var text: = "Hoş geldiniz. Sıra numaranızı aldınız mı? Acil değilse beklemeniz lazım."
	if not lines.is_empty():
		text += "\n\nServiste yatanlar:\n" + "\n".join(lines)
	main.hud.show_dialog("Hemşire Songül", text, ch)

func talk(pid: String) -> void :
	var p: IndoorPerson = staff.get(pid, patients.get(pid))
	if p == null:
		return
	if pid != "haydar" and pid != "remzi" and pid != "necmi":
		p.face_player(4.0)
	match pid:
		"hemsire": desk()
		"doktor":
			var t: String = ["Bu ay üçüncü bıçak yarası. Gençler birbirini yiyor, biz dikiyoruz.", 
				"Kasap Haydar'ın kaburgaları kırık ama sapasağlam; o adamı tank ezse bir şey olmaz.", 
				"Kurşun yarası polise bildirilir, bunu biliyorsun değil mi?", 
				"Sigarayı bırak, koşarken nefesin yetmiyor diye duydum."].pick_random()
			if int(Game.flags.get("last_hosp_day", -10)) >= Game.day - 1:
				t = "Şanslısın. Bıçak iki santim yukarıda olsaydı seni değil, anneni teselli ediyor olurdum. Dinlen."
			main.hud.show_dialog("Doktor Ferit", t, [])
		_:
			main.missions.talk_patient(pid)
