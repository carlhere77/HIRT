class_name ClubHouses
extends Node
## v0.80.0: Kulüp evlerinin içindeki insanlar ve etkileşimler (bina: ClubHouse.build).
##  * Kantinci (08–22): kantin tezgâhı — çay, tost, simit, poğaça, ayran, kola, su, cips, çikolata
##  * Kulüp başkanı (10–18): kulüp tarihi, fikstür, forma bağışı
##  * Teknik direktör: sabah ofisinde, 13–14 taktik odasında maç planı toplantısı, A takımı antrenmanında sahada
##  * Soyunma odasında iki sporcu (antrenman saatlerinde), duş alıp dinlenme
##  * Taktik tahtası: haftanın maç planı ve dizilişi

const KANTIN: = ["tost", "simit", "kasarli_pogaca", "ayran", "kola", "su", "cips", "cikolata", "enerji"]
const BASKAN: = ["Başkan Hüsnü Karaca", "Başkan Ferit Aslan", "Başkan Nihat Özdemir"]
const KANTINCI: = ["Kantinci Remzi", "Kantinci Şükrü", "Kantinci Melahat"]

var main: Node
var houses: Array = []       # {info, people: {rol: IndoorPerson}}
var _t: = 0.0

func setup(m: Node) -> void:
	main = m
	for inf in main.world.points.get("kulup_evleri", []):
		var e: = {"info": inf, "people": {}}
		houses.append(e)
		_people(e)
		Interactable.create(main, inf["taktik_tahta"], 1.6, "Taktik tahtası: maç planı", "kulup_evi", {"k": "tahta", "i": houses.size() - 1})
		Interactable.create(main, inf["soyunma"] + Vector3(0, 0.9, 0), 1.6, "Soyunma odası: duş al, dinlen", "kulup_evi", {"k": "dus", "i": houses.size() - 1})
		Interactable.create(main, inf["kantin_tezgah"], 1.5, "Kantin tezgâhı", "kulup_evi", {"k": "kantin", "i": houses.size() - 1})

func _look(seed_v: int, top: Color, bottom: Color, age: String, gender: String = "m", extra: Dictionary = {}) -> Dictionary:
	var lk: = {"gender": gender, "age": age, "style": "shirt", "top": top, "bottom": bottom,
		"hair": ["short", "buzz", "fade"][seed_v % 3], "beard": seed_v % 2 == 0, "shoes": "sneaker",
		"skin": People.SKINS[seed_v % People.SKINS.size()]}
	for k in extra:
		lk[k] = extra[k]
	return lk

func _person(e: Dictionary, rol: String, nm: String, look: Dictionary, spots: Dictionary, sched: Array, lines: Array) -> IndoorPerson:
	var ip: = IndoorPerson.new()
	var ci: int = int(e["info"]["club"])
	ip.setup("kulup_%d_%s" % [ci, rol], nm, look, spots, sched)
	ip.player = main.player
	ip.mumbles = lines
	ip.set_meta("owner", self)
	main.add_child(ip)
	ip.interact = Interactable.create(ip, Vector3(0, 1.0, 0), 2.0, "%s ile konuş" % nm, "indoor", ip)
	ip.update_schedule(Game.day_time, true)
	(e["people"] as Dictionary)[rol] = ip
	return ip

func _people(e: Dictionary) -> void:
	var inf: Dictionary = e["info"]
	var ci: int = int(inf["club"])
	var club: Dictionary = FootballClubs.CLUBS[ci]
	var kc: Color = club["ev"][0]
	var kc2: Color = club["ev"][1]
	_person(e, "kantinci", KANTINCI[ci % 3], _look(ci * 3 + 1, Color(0.95, 0.95, 0.93), Color(0.2, 0.2, 0.22), "orta", "f" if ci == 2 else "m", {"style": "short_sleeve", "apron": true}),
		{"main": {"pos": inf["kantinci"], "yaw": inf["kantinci_yaw"], "pose": ""}}, [[0.0, "away"], [8.0, "main"], [22.0, "away"]],
		["Çaylar taze, demli!", "Tost makinesi ısındı.", "Maçtan önce ağır yemek yok çocuklar!", "Ayran soğuk, buyur."])
	_person(e, "baskan", BASKAN[ci % 3], _look(ci * 5 + 2, Color(0.15, 0.15, 0.18), Color(0.15, 0.15, 0.18), "yasli", "m", {"style": "suit", "beard": false}),
		{"main": {"pos": inf["baskan"], "yaw": inf["baskan_yaw"], "pose": ""}}, [[0.0, "away"], [10.0, "main"], [18.0, "away"]],
		["Bu kulüp benim ikinci evim.", "Bütçe dar ama yürek büyük.", "Altyapı bizim geleceğimiz."])
	var a: Array = club["saat"]["A"]
	_person(e, "td", str(club["hocalar"]["A"]), _look(ci * 7 + 3, kc, Color(0.12, 0.12, 0.14), "orta", "m", {"style": "hoodie"}),
		{"main": {"pos": inf["td"], "yaw": inf["td_yaw"], "pose": ""}, "taktik": {"pos": inf["taktik_hoca"], "yaw": inf["taktik_hoca_yaw"], "pose": "talk"}},
		[[0.0, "away"], [9.0, "main"], [13.0, "taktik"], [14.0, "main"], [float(a[0]) - 0.4, "away"]],
		["Önde baskı, arkada disiplin.", "Kanat bekler bindirecek!", "Duran topta adam adama."])
	# soyunma odasında iki sporcu (forma ve şortla)
	for k in 2:
		var p: Vector3 = (inf["soyunma"] as Vector3) + Vector3(0.9 * (k * 2 - 1), 0, 0).rotated(Vector3.UP, float(inf["yaw"])) + Vector3(0, 0, 0)
		_person(e, "sporcu%d" % k, ["Kaptan Emre", "Forvet Serkan", "Kaleci Tolga", "Stoper Ozan", "Kanat Burak", "Libero Cem"][(ci * 2 + k) % 6],
			_look(ci * 11 + k, kc, kc2, "genc", "m", {"style": "short_sleeve", "shorts": true}),
			{"main": {"pos": p, "yaw": float(inf["yaw"]) + PI * (0.5 if k == 0 else -0.5), "pose": "talk" if k == 0 else ""}}, [[0.0, "away"], [9.0, "main"], [21.0, "away"]],
			["Bugün kramponu değiştirdim.", "Hoca bizi koşudan öldürecek.", "Pazar maçına hazırız!", "Dolabın anahtarı kimde?"])

func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 3.0
	for e in houses:
		for rol in e["people"]:
			var ip: IndoorPerson = e["people"][rol]
			if is_instance_valid(ip):
				ip.update_schedule(Game.day_time)

func _club_of(pid: String) -> int:
	return int(pid.split("_")[1]) if pid.begins_with("kulup_") else 0

## main → "indoor" etkileşimi (meta owner)
func talk(pid: String) -> void:
	var ci: = _club_of(pid)
	var e: Dictionary = houses[0]
	for h in houses:
		if int(h["info"]["club"]) == ci:
			e = h
	var club: Dictionary = FootballClubs.CLUBS[ci]
	var rol: = pid.substr(("kulup_%d_" % ci).length())
	var ip: IndoorPerson = e["people"].get(rol)
	if ip:
		ip.face_player(5.0)
	var hud = main.hud
	match rol:
		"kantinci":
			kantin(ci)
		"baskan":
			var txt: = "Hoş geldin evlat. %s %d'de kuruldu; mahallenin çocukları burada top koşturup adam oldu. Kantinden soyunma odasına kadar her şey üyelerin aidatıyla, esnafın desteğiyle yapıldı." % [club["ad"], club["kurulus"]]
			hud.show_dialog(ip.display_name if ip else "Başkan", txt + "\n\n" + FootballClubs.program_text(ci, Game.day, "ana"), [
				["Kulübe forma bağışı yap — 300 ₺", func():
					if int(Game.flags.get("kulup_bagis_%d" % ci, -1)) == Game.day / 7:
						hud.show_notify("Bu hafta zaten bağış yaptın. Eksik olma!")
						return
					if Game.spend(300, "%s forma bağışı" % club["kisa"]):
						Game.flags["kulup_bagis_%d" % ci] = Game.day / 7
						Game.change_rep(2, 0)
						hud.show_dialog(ip.display_name if ip else "Başkan", "Sağ ol! Adını kulüp evinin panosuna yazdıracağım.", [["Rica ederim başkanım", Callable()]])],
				["Eyvallah başkanım", Callable()]])
		"td":
			hud.show_dialog(ip.display_name if ip else "Teknik Direktör", _plan_text(ci, true), [["Taktik tahtasına bak", func(): _board(ci)], ["Kolay gelsin hocam", Callable()]])
		_:
			var lines: = ["Hocam bugün çift antrenman diyor, bacaklar kopacak.", "Pazar maçında gol atarsam sana forma hediye!", "Kantinin tostu efsane, mutlaka ye.", "Soyunma odasında müzik açmak yasak, hoca kızıyor."]
			hud.show_dialog(ip.display_name if ip else "Sporcu", lines[randi() % lines.size()], [["Kolay gelsin", Callable()]])

func use(d: Dictionary) -> void:
	var i: int = int(d.get("i", 0))
	if i < 0 or i >= houses.size():
		return
	var ci: int = int(houses[i]["info"]["club"])
	match str(d.get("k", "")):
		"kantin":
			var ip: IndoorPerson = houses[i]["people"].get("kantinci")
			if ip and not ip.visible:
				main.hud.show_notify("Kantin kapalı (08:00 – 22:00).")
				return
			kantin(ci)
		"tahta":
			_board(ci)
		"dus":
			if int(Game.flags.get("kulup_dus_gun", -1)) == Game.day:
				main.hud.show_notify("Bugün zaten duş aldın.")
				return
			Game.flags["kulup_dus_gun"] = Game.day
			Game.stamina = 100.0
			Game.stamina_changed.emit(Game.stamina)
			Game.health = minf(100.0, Game.health + 10.0)
			Game.day_time = minf(Game.day_time + 0.25, 23.95)
			Sfx.play("door", -6.0)
			main.hud.show_dialog("Soyunma Odası", "Sıcak bir duş aldın, bankta biraz soluklandın. Dolapların arasında forma kokusu, duvarda \"Kazanırsak hep beraber\" yazısı.\n(Dayanıklılık doldu, can +10)", [["Devam", Callable()]])

func kantin(ci: int) -> void:
	var club: Dictionary = FootballClubs.CLUBS[ci]
	var title: = "%s Kantini" % club["kisa"]
	var back: = func(): kantin(ci)
	var ch: Array = []
	ch.append(["Çay iç — 5 ₺ (dayanıklılık +15)", func():
		if Game.spend(5, "Kulüp kantini çay"):
			Game.stamina = minf(100.0, Game.stamina + 15.0)
			Game.stamina_changed.emit(Game.stamina)
			Sfx.play("tea", -4.0)
			main.hud.show_notify("Tavşan kanı bir çay içtin.")
		kantin(ci)])
	for id in KANTIN:
		if Game.ITEMS.has(id):
			ch.append(ProductArt.item_line(main.hud, title, id, back, 0.9))
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(title, "Kulüp kantininde fiyatlar mahalle esnafından biraz ucuz: üyelere, sporculara ve misafirlere.", ch)

func _plan_text(ci: int, spoken: bool) -> String:
	var club: Dictionary = FootballClubs.CLUBS[ci]
	var wd: = FootballClubs.weekday(Game.day)
	var days_to_sun: = (6 - wd + 7) % 7
	var mday: = Game.day + days_to_sun
	var fx: Dictionary = FootballClubs.league_fixture(ci, "A", mday)
	var opp: Dictionary = fx["opp"]
	var forms: = ["4-4-2", "4-2-3-1", "4-3-3", "3-5-2"]
	var form: String = forms[(FootballClubs.week(mday) + ci) % forms.size()]
	var plan: = ["Önde baskı: rakip kaleci topu aldığında forvetler stoperlere çıkacak.", "Kanat bekler bindirecek, kanat oyuncuları içe kat edecek.",
		"Topu kaybedince beş saniye karşı baskı, sonra çizgiye çekil.", "Duran toplarda adam adama; uzun direğe Ozan gidecek.",
		"Rakibin sol beki çok çıkıyor: arkasına uzun top.", "Orta sahada üçgen kur, topu yatay oynatma — ileri pas!"]
	var p1: String = plan[(mday + ci) % plan.size()]
	var p2: String = plan[(mday + ci + 2) % plan.size()]
	var head: = "Pazar %s %s maçı: %s — %s." % ["iç saha" if fx["home"] else "deplasman", "A takımı", club["kisa"], opp["kisa"]]
	if wd == 6:
		head = "Bugün maç günü! %s — %s (%s)." % [club["kisa"], opp["kisa"], "iç saha" if fx["home"] else "deplasman"]
	var t: = "%s\nDiziliş: %s\n• %s\n• %s" % [head, form, p1, p2]
	if spoken:
		t = "Taktik toplantısını her gün 13:00'te taktik odasında yapıyoruz.\n\n" + t
	return t

func _board(ci: int) -> void:
	main.hud.show_dialog("Taktik Tahtası", _plan_text(ci, false) + "\n\nTahtada sahanın çizimi, kulüp renginde on bir pul ve sarı pas okları var.", [["Tamam", Callable()]])
