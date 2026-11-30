class_name DovusSalonu
extends RefCounted
## v0.78.1: Dövüş salonu (eski küçük spor salonu). Satıcı yok:
##  * ringde Antrenör Cüneyt — v0.80.0: gerçek 1'e 1 ring maçı (RingMatch: 3 raunt × 30 sn, imleç yok) ve dövüş dersleri,
##  * tavan rayında üç ağır torba (HeavyBag: kendi sarkaç fiziği; yumrukla, tekmeyle, idmanla sallanır) — salondaki tek idman aleti,
##  * eldiven ve sargı rafı: ücret güven kutusuna; alınan eldiven/sargı ellere birebir oturur, tak/çıkar.
## Donanım ShopDecorPlus.dovus'ta kurulur (Blender modelleri: anim_blender/dovus_kur.py).

const COACH: = "Antrenör Cüneyt"
static var _sites: Array = []        # {info, coach: IndoorPerson, shop}
static var _ring: Dictionary = {}    # etkin ring idmanı: {site, t}

static func _site_for(main: Node, s: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var bd: = INF
	for inf in main.world.points.get("dovus_sites", []):
		var d: float = (inf["o"] as Vector3).distance_to(s["pos"])
		if d < bd:
			bd = d
			best = inf
	return best

static func setup(main: Node, s: Dictionary, shops) -> void:
	var inf: = _site_for(main, s)
	if inf.is_empty():
		return
	var bag_mesh: ArrayMesh = ShopInteriors.glb_mesh("res://assets/models/dovus/agir_torba.glb")
	for hook in inf["bags"]:
		HeavyBag.create(main, hook, bag_mesh, main.player)
	var ip: = IndoorPerson.new()
	var look: = {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.08, 0.08, 0.09), "bottom": Color(0.55, 0.05, 0.05),
		"hair": "buzz", "beard": true, "build": 1.3, "nose": 1.45, "scar": true, "shoes": "sneaker", "shoe_col": Color(0.9, 0.9, 0.9),
		"skin": People.SKINS[3 % People.SKINS.size()]}
	ip.setup("dovus_hoca_%d" % _sites.size(), COACH, look, {"main": {"pos": inf["coach_idle"], "yaw": inf["coach_idle_yaw"], "pose": "guard"}}, StreetShops._keeper_sched("dovus"))
	ip.player = main.player
	ip.mumbles = ["Gardını düşürme!", "Nefes al, nefes ver.", "Torbaya değil, torbanın arkasına vur.", "Ayaklar! Ayaklar hep hareket halinde.", "Burada para yok, ter var."]
	main.add_child(ip)
	ip.interact = Interactable.create(ip, Vector3(0, 1.0, 0), 2.4, "%s ile konuş" % COACH, "dovus_hoca", s)
	ip.update_schedule(Game.day_time, true)
	shops._keepers.append(ip)
	ip.set_meta("dovus_site", inf)
	Interactable.create(main, (inf["raf"] as Vector3) + Vector3(0, 1.0, 0), 1.4, "Ekipman rafı: boks eldiveni, el sargısı", "dovus_raf", s)
	_sites.append({"info": inf, "coach": ip, "shop": s, "look": look})

static func _coach_of(s: Dictionary) -> IndoorPerson:
	for e in _sites:
		if e["shop"] == s:
			return e["coach"]
	return null

static func _site_of_full(full_id: String) -> Dictionary:
	var site: = full_id.split("@")[1] if full_id.contains("@") else ""
	for e in _sites:
		if str(e["info"]["site"]) == site:
			return e
	return {}

static func coach_talk(main: Node, s: Dictionary) -> void:
	var ip: = _coach_of(s)
	if ip:
		ip.face_player(4.0)
	var site: String = ""
	var se: Dictionary = {}
	for e in _sites:
		if e["shop"] == s:
			site = e["info"]["site"]
			se = e
	var gym = main.get("gym")
	var txt: = "Burada para yok, ter var evlat. Torbalar serbest, günde bir kez çalış. Ringe çıkarsan seninle gerçek maç yaparız: üç raunt, her raunt otuz saniye. Ben de vururum, haberin olsun — gardını al, blokla, kaç, karşılık ver."
	if Game.has_item("boks_eldiveni") and not Game.flags.get("eldiven_takili", false):
		txt += "\nEldivenin var, tak onu! Çıplak elle torba bileği bozar."
	elif not Game.has_item("boks_eldiveni"):
		txt += "\nEldiven ve sargı raftan; parasını güven kutusuna at."
	if gym != null:
		txt += "\n\n" + gym.progress_text()
	var ch: Array = []
	if not se.is_empty():
		ch.append(["Ringe çık: gerçek maç (3 raunt × 30 sn)", func(): RingMatch.begin(main, se)])
	if gym != null and site != "":
		ch.append(["Dövüş dersleri", func():
			gym._coach = COACH
			gym._fight_lessons()])
	if Game.has_item("boks_eldiveni"):
		var on: bool = Game.flags.get("eldiven_takili", false)
		ch.append(["Eldivenleri %s" % ("çıkar" if on else "tak"), func():
			Game.flags["eldiven_takili"] = not on
			main.hud.show_notify("Boks eldiveni %s." % ("çıkarıldı" if on else "takıldı"))])
	ch.append(["Eyvallah hocam", Callable()])
	main.hud.show_dialog(COACH, txt, ch)

static func rack(main: Node, s: Dictionary) -> void:
	var title: = "Ekipman Rafı"
	var back: = func(): rack(main, s)
	var ch: Array = []
	for id in ["boks_eldiveni", "el_sargisi"]:
		ch.append(ProductArt.item_line(main.hud, title, id, back))
	for pair in [["boks_eldiveni", "eldiven_takili", "Boks eldiveni"], ["el_sargisi", "sargi_takili", "El sargısı"]]:
		if Game.has_item(pair[0]):
			var fk: String = pair[1]
			var nm: String = pair[2]
			var on: bool = Game.flags.get(fk, false)
			ch.append(["%s: %s" % [nm, "çıkar" if on else "tak"], func():
				Game.flags[fk] = not on
				main.hud.show_notify("%s %s." % [nm, "çıkarıldı" if on else "takıldı"])
				rack(main, s), ProductArt.icon(pair[0])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(title, "Rafta kırmızı, siyah, mavi ve altın renkli eldivenler; altta sargı ruloları. Kasa yok: ücreti güven kutusuna at, eldiveni al.", ch)

## ring idmanı başlarken antrenör karşına geçer, gardını alır
static func ring_begin(main: Node, full_id: String) -> void:
	var e: = _site_of_full(full_id)
	if e.is_empty():
		return
	var ip: IndoorPerson = e["coach"]
	var inf: Dictionary = e["info"]
	ip.spots["main"] = {"pos": inf["ring_coach"], "yaw": inf["ring_coach_yaw"], "pose": "guard"}
	ip.global_position = inf["ring_coach"]
	ip.model.rotation.y = float(inf["ring_coach_yaw"])
	ip.model.set_pose("guard")
	ip.mumbles = []
	_ring = {"e": e, "n": 0}

## her tekrar: isabetliyse antrenör pençeyle karşılar/sendeler, değilse saldırır ve sen bloklarsın
static func ring_hit(good: bool) -> void:
	if _ring.is_empty():
		return
	var ip: IndoorPerson = _ring["e"]["coach"]
	if not is_instance_valid(ip):
		return
	_ring["n"] = int(_ring["n"]) + 1
	var m: HumanModel = ip.model
	if m.pose == "":
		m.set_pose("guard")
	if good:
		m.set_pose("block", 0.45)
		ip.say(["Güzel! Bir daha!", "İşte bu!", "Sert vur, sert!", "Gardın açık kaldı, kapat!"][randi() % 4], 1.2)
	elif int(_ring["n"]) % 2 == 0 and m.action() == "":
		m.play_action(["jab", "hook", "jab", "body"][int(_ring["n"]) / 2 % 4], 0.5, 0.0, int(_ring["n"]) % 4 == 0)

static func ring_end(main: Node) -> void:
	if _ring.is_empty():
		return
	var ip: IndoorPerson = _ring["e"]["coach"]
	var inf: Dictionary = _ring["e"]["info"]
	_ring = {}
	if is_instance_valid(ip):
		ip.spots["main"] = {"pos": inf["coach_idle"], "yaw": inf["coach_idle_yaw"], "pose": "guard"}
		ip.mumbles = ["Gardını düşürme!", "Nefes al, nefes ver.", "Torbaya değil, torbanın arkasına vur.", "Ayaklar! Ayaklar hep hareket halinde.", "Burada para yok, ter var."]
		ip.global_position = inf["coach_idle"]
		ip.model.rotation.y = float(inf["coach_idle_yaw"])
		ip.model.set_pose("guard")
