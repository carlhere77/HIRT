extends Node
## v0.24: Rakip mülkleri (malikane, galeri, ev, arsa) ve Bulvar Çayhanesi'ndeki kumar masası.
## v0.24.2: mülkler haritanın dört yanına dağıldı: Batı Tepesi, Çakal Yamacı (kuzey), Kurt Tepesi (doğu), Güney Yamacı.
## Hikâyede bir rakip düştüğünde onun mülklerinin tapusu devralınabilir; her mülk günlük gelir getirir.

const WD = preload("res://scripts/world/west_district.gd")

var main: Node
var _signs: Dictionary = {}

func setup(m: Node) -> void:
	main = m
	var W = main.world
	_signs = W.get_meta("estate_signs", {}) if W.has_meta("estate_signs") else {}
	for e in WD.ESTATES:
		var id: String = e["id"]
		if W.points.has("estate_" + id):
			Interactable.create(main, W.points["estate_" + id] + Vector3(0, 1, 0), 2.6, "%s · %s" % [e["tur"], e["ad"]], "rival_estate", id)
	if W.points.has("kumar_masa"):
		Interactable.create(main, W.points["kumar_masa"] + Vector3(0, 1, 0), 1.6, "Kumar masası · otur, oyna", "kumar_masa")
	refresh()

func _estate(id: String) -> Dictionary:
	for e in WD.ESTATES:
		if e["id"] == id:
			return e
	return {}

func owned() -> Array:
	return Game.flags.get("rakip_mulkler", [])

func is_owned(id: String) -> bool:
	return owned().has(id)

func unlocked(e: Dictionary) -> bool:
	if main.get("missions") == null:
		return false
	return main.missions.stage() >= int(e["asama"])

func refresh() -> void:
	for e in WD.ESTATES:
		var id: String = e["id"]
		if not _signs.has(id):
			continue
		var l: Label3D = _signs[id]
		if is_owned(id):
			l.text = "HIRT · %s" % str(e["tur"]).to_upper()
			l.modulate = Color(0.6, 1.0, 0.65)
		elif unlocked(e):
			l.text = "%s\nTAPU SAHİPSİZ" % str(e["ad"]).to_upper()
			l.modulate = Color(1.0, 0.85, 0.3)
		else:
			l.text = str(e["ad"]).to_upper()
			l.modulate = Color(1, 0.9, 0.6)

func daily_income() -> int:
	var t: = 0
	for e in WD.ESTATES:
		if is_owned(e["id"]):
			t += int(e["gelir"])
	return t

func on_new_day() -> void:
	refresh()
	var inc: = daily_income()
	if inc > 0:
		Game.add_money(inc, "Rakip mülk gelirleri")
		if main.phone:
			main.phone.send("Kara Cemil", "Dört yandaki mülklerden bugün %d ₺ geldi. Galeriler, kiralar, arsa payları... Hepsi sayıldı." % inc, false)

## Mülk kapısında etkileşim
func door(id: String) -> void:
	var e: = _estate(id)
	var hud: HUD = main.hud
	if e.is_empty():
		return
	if is_owned(id):
		hud.show_dialog(str(e["ad"]), "Tapu senin adına. %s artık Hırt'ın.\nBölge: %s\n\nGünlük gelir: %d ₺\nTüm mülklerden toplam günlük gelirin: %d ₺" % [e["tur"], e.get("bolge", ""), e["gelir"], daily_income()], [["Tamam", Callable()]])
		return
	if not unlocked(e):
		var lines: = {"Malikane": "Kapıdaki iki iri adam önünü kesiyor: \"Burası %s'in malikanesi. Patron misafir sevmez. Yolunu bil.\"",
			"Galeri": "Vitrin camının ardından bir tezgâhtar el sallıyor: \"%s abinin galerisi burası. Satılık araba yok, sana yok.\"",
			"Ev": "Kapıda bir bekçi: \"%s'in evi. Burada ne arıyorsun?\"",
			"Arsa": "Tabelada büyük harflerle yazıyor: \"%s'in arsasıdır. Girmek yasaktır.\""}
		hud.show_dialog(str(e["ad"]), (str(lines.get(e["tur"], "%s'in mülkü.")) % e["sahip"]) + "\n\nBölge: %s\n(%s hikâyede düştüğünde bu mülkün tapusunu devralabilirsin.)" % [e.get("bolge", ""), e["sahip"]], [["Tamam", Callable()]])
		return
	hud.show_dialog(str(e["ad"]), "%s artık bu %s'e sahip çıkamaz. Kara Cemil noterle konuşmuş; tapu senin adına çıkarılabilir.\n\nGünlük gelir: %d ₺" % [e["sahip"], str(e["tur"]).to_lower(), e["gelir"]], [
		["Tapuyu devral", func():
			var o: Array = owned().duplicate()
			o.append(id)
			Game.flags["rakip_mulkler"] = o
			Game.change_rep(4, 3)
			refresh()
			hud.show_notify("%s artık senin! Günlük gelir: %d ₺ (toplam %d ₺/gün)" % [e["ad"], e["gelir"], daily_income()])
			main.call_deferred("autosave")],
		["Şimdi değil", Callable()]])

# ------------------------------------------------------------------ kumar
const SUITS: = ["♠", "♥", "♦", "♣"]
const RANKS: = {11: "Vale", 12: "Kız", 13: "Papaz", 14: "As"}
const BABA_WIN: = ["Koca Reis: \"Masa benim evlat, alışırsın.\"", "Kabadayı Rasim: \"Hah! Cebine bak, boş!\"", "Kumarbaz Orhan: \"Talih bu, bugün benden yana.\"", "Dayı Ziya: \"Gençler hep acele eder.\""]
const BABA_LOSE: = ["Koca Reis: \"Hasan'ın torunu, eli de hafif değilmiş.\"", "Kel Ferhat: \"Kartları kim karıştırdı ulan!\"", "Tespihçi Halil: \"Tespihim bugün uğursuz.\"", "Baba Cevdet: \"Al bakalım, helal olsun.\""]

func _card_name(v: int) -> String:
	return "%s %s" % [SUITS[randi() % 4], RANKS.get(v, str(v))]

func kumar() -> void:
	var hud: HUD = main.hud
	var bets: Array = []
	for b in [100, 500, 2000, 10000]:
		if Game.money >= b:
			bets.append(["%d ₺ ortaya koy" % b, func(): _play(b)])
	bets.append(["Kalk", Callable()])
	var intro: = "Koca Reis Haşmet kartları karıştırıyor: \"Bulvar'da kural basit: herkes bir kart çeker, yüksek olan alır. Eşitse paralar yerinde kalır. Otur bakalım, Hasan'ın torunu.\"\n\nCebindeki: %d ₺" % Game.money
	if bets.size() == 1:
		intro += "\n\n(Masaya oturmak için en az 100 ₺ lazım.)"
	hud.show_dialog("Bulvar Çayhanesi · Kumar Masası", intro, bets)

func _play(bet: int) -> void:
	var hud: HUD = main.hud
	if Game.money < bet:
		hud.show_notify("Cebinde o kadar yok.")
		return
	var me: = randi_range(2, 14)
	var him: = randi_range(2, 14)
	var res: String
	if me > him:
		Game.add_money(bet, "Kumar kazancı")
		res = "KAZANDIN! +%d ₺\n\n%s" % [bet, BABA_LOSE.pick_random()]
		Game.flags["kumar_kazanc"] = int(Game.flags.get("kumar_kazanc", 0)) + bet
	elif me < him:
		Game.add_money(-bet, "Kumar kaybı")
		res = "KAYBETTİN! -%d ₺\n\n%s" % [bet, BABA_WIN.pick_random()]
		Game.flags["kumar_kazanc"] = int(Game.flags.get("kumar_kazanc", 0)) - bet
	else:
		res = "BERABERE. Paralar yerinde kaldı.\n\nDayı Ziya: \"Bir el daha, bir el daha!\""
	var again: Array = []
	if Game.money >= bet:
		again.append(["Bir el daha (%d ₺)" % bet, func(): _play(bet)])
	again.append(["Bahsi değiştir", func(): kumar()])
	again.append(["Kalk", Callable()])
	hud.show_dialog("Kumar Masası", "Senin kartın: %s\nKoca Reis'in kartı: %s\n\n%s\n\nCebindeki: %d ₺" % [_card_name(me), _card_name(him), res, Game.money], again)

## Babalarla sohbet
const BABA_LINES: = {
	"baba_0": ["Bu çayhanede elli yıldır oturan kim varsa ya mahalle aldı ya mahalle verdi. Sen alanlardansın, belli.", "Rakipler şehrin dört bir yanına yuva kurdu: Necmi kuzeyde Yokuşbaşı'nın yamacında, Kenan doğuda Kurt Tepesi'nde, Rıfat burada, tepede. Necmi'nin galerisi bile malikânesinin dibinde. Biri düşerse tapusu boşa çıkar... Akıllı olan sahip çıkar.", "Hasan'la bu masada otuz yıl kâğıt oynadık. Bir kere bile hile yapmadı. Sen de yapma."],
	"baba_1": ["Kabadayılık yumrukla olmaz evlat, bakışla olur.", "Bir el oynasana, korkuyor musun?"],
	"baba_2": ["Benim zamanımda haraç alınmazdı, rica edilirdi.", "Çayımı tazeleyen yok mu bu çayhanede!"],
	"baba_3": ["Kartları kim karıştırdıysa elini kıracağım.", "Kel kafama bakma, şansım saçlarımla gitti."],
	"baba_4": ["Tespihi çekerken düşünürüm. Düşünen adam kaybetmez... genelde.", "Necmi'yi çocukken bilirim. Hep kaybederdi, hep masayı devirirdi."],
	"baba_5": ["Bugün kazanırım, hissediyorum.", "Galeriler, arsalar... Ben bunları kumarda kazandım, kumarda kaybettim."],
	"baba_6": ["Otur evlat, kalk evlat... Buranın düzeni bu.", "Kartal Rıfat'ın malikanesinde bir gece kaldım. Havuzu var ama huzuru yok."],
	"baba_7": ["Bıyığıma dokunan pişman olur.", "Kurt Kenan'ın doğudaki arsasını kimseye satmazdı. Şimdi kime kalacak bakalım."],
	"baba_8": ["Tek elle kart dağıtırım, iki elle de ödeşirim.", "Bir el daha, son el. Hep son el."],
	"baba_9": ["Kara Mehmet dayın burada. Bir derdin olursa söyle.", "Bu masada büyük babalar oturur. Sen de oturabilirsin artık."],
}

func talk_baba(pid: String) -> void:
	var idx: = int(pid.get_slice("_", 1))
	var nm: String = WD.BABALAR[idx][0] if idx < WD.BABALAR.size() else "Baba"
	main.hud.show_dialog(nm, BABA_LINES.get(pid, ["..."]).pick_random(), [["Eyvallah.", Callable()], ["Kumar masasına otur", func(): kumar()]])
