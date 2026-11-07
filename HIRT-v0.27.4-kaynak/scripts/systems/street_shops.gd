extends RefCounted
class_name StreetShops
## v0.26: Apartmanların altındaki dekor dükkânlar faaliyette.
## Dünya kurulurken her vitrin kendini world.street_shops listesine yazar ({"title", "pos"});
## burada tabeladaki isme göre dükkân türü bulunur, kapının önüne etkileşim konur.

var main: Node

const OPEN_H: = 8.0
const CLOSE_H: = 23.0

func setup(m: Node) -> void :
	main = m
	var list: Array = main.world.get("street_shops") if main.world.get("street_shops") != null else []
	for s in list:
		var title: String = s["title"]
		s["kind"] = kind_of(title)
		# v0.27.1: dışarıda yalnızca kapı; alışveriş içeride, tezgâhtaki esnafla
		Interactable.create(main, (s["pos"] as Vector3) + Vector3(0, 1.0, 0), 1.3, "%s — içeri gir" % pretty(title), "street_shop_door", s)
		if s.has("inside"):
			Interactable.create(main, (s["exit"] as Vector3) + Vector3(0, 1.0, 0), 1.0, "Dışarı çık", "street_shop_exit", s)
			Interactable.create(main, (s["counter"] as Vector3) + Vector3(0, 1.0, 0), 1.2, "Tezgâh: %s" % _keeper_name(s), "street_shop", s)
			var p: = IndoorPerson.new()
			p.setup("esnaf_%d" % list.find(s), _keeper_name(s), _keeper_look(str(s["kind"]), list.find(s)), {"main": {"pos": s["keeper"], "yaw": 0.0, "pose": ""}}, [[0.0, "main"]])
			p.player = main.player
			p.mumbles = ["Hoş geldiniz, buyurun.", "Bakmak serbest abi.", "Bugün mallar taze.", "Kasaya buyurun."]
			main.add_child(p)
			p.update_schedule(0.0, true)

static func _keeper_name(s: Dictionary) -> String:
	var t: = pretty(str(s["title"]))
	var parts: = t.split(" ")
	if parts.size() >= 2 and not parts[1].is_valid_int():
		return parts[1] + " Usta" if str(s.get("kind", "")) in ["yemek", "berber", "terzi", "yikama"] else parts[1] + (" Hanım" if parts[1].ends_with("a") or parts[1] in ["Nur", "Gül", "Melek"] else " Bey")
	return {"bufe": "Büfeci Cengiz", "eczane": "Eczacı Selin Hanım", "kafe": "Kafeci Emre", "pastane": "Pastacı Nesrin", "manav": "Manav Kemal", "cicek": "Çiçekçi Aylin",
		"kirtasiye": "Kırtasiyeci Ayten", "yikama": "Yıkamacı Hüseyin", "spor": "Hoca Kaan", "emlak": "Emlakçı Murat", "kuyumcu": "Kuyumcu Levent", "yemek": "Usta"}.get(str(s.get("kind", "")), "Esnaf")

static func _keeper_look(kind: String, i: int) -> Dictionary:
	var female: = kind in ["eczane", "pastane", "cicek", "kirtasiye"] or i % 5 == 3
	var tops: = {"yemek": Color(0.95, 0.95, 0.95), "eczane": Color(0.97, 0.97, 0.97), "kuyumcu": Color(0.12, 0.12, 0.15), "spor": Color(0.15, 0.15, 0.18)}
	return {"gender": "f" if female else "m", "age": ["genc", "orta", "yasli"][i % 3], "style": "suit" if kind in ["kuyumcu", "emlak"] else ("coat" if kind == "eczane" else "shirt"),
		"top": tops.get(kind, Color.from_hsv(fmod(i * 0.17, 1.0), 0.4, 0.55)), "bottom": Color(0.15, 0.15, 0.18), "apron": kind in ["yemek", "manav", "pastane", "cicek"],
		"hair": "long" if female else ["short", "fade", "bald", "kasket"][i % 4], "hair_col": Color(0.12, 0.08, 0.05), "stubble": not female and i % 2 == 0,
		"beard": not female and i % 3 == 1, "build": 1.0 + (i % 3) * 0.08, "skin": People.SKINS[i % People.SKINS.size()]}

func door(s: Dictionary) -> void :
	var kind: String = s.get("kind", "genel")
	if not _open(kind):
		main.hud.show_notify("%s kapalı. Açılış 08:00, kapanış 23:00." % pretty(str(s["title"])))
		return
	if not s.has("inside"):
		enter(s)
		return
	Sfx.play("door", -8.0, 1.2)
	main.player.teleport(s["inside"], PI)

func leave(s: Dictionary) -> void :
	Sfx.play("door", -8.0, 1.2)
	var out: Vector3 = s["pos"]
	var away: = 0.0 if out.z > 0.0 and false else 0.0
	main.player.teleport(out + Vector3(0, 0.1, 0), away)

static func pretty(t: String) -> String:
	var out: PackedStringArray = []
	for w in t.split(" ", false):
		var rest: String = w.substr(1).replace("İ", "i").replace("I", "ı").to_lower()
		out.append(w.substr(0, 1) + rest)
	return " ".join(out)

static func kind_of(t: String) -> String:
	var u: = t.to_upper()
	for pair in [["DÖNER", "yemek"], ["KÖFTE", "yemek"], ["PİDE", "yemek"], ["BÖREK", "yemek"], ["BÜFE", "bufe"], ["TEKEL", "bufe"],
			["BAKKAL", "bufe"], ["ECZANE", "eczane"], ["KAFE", "kafe"], ["KIRAATHANE", "kafe"], ["BERBER", "berber"], ["KUAFÖR", "berber"],
			["PASTANE", "pastane"], ["MANAV", "manav"], ["ÇİÇEK", "cicek"], ["KIRTASİYE", "kirtasiye"], ["YIKAMA", "yikama"],
			["SPOR", "spor"], ["EMLAK", "emlak"], ["NOTER", "emlak"], ["TERZİ", "terzi"], ["KUYUMCU", "kuyumcu"]]:
		if u.contains(pair[0]):
			return pair[1]
	return "genel"

func _open(kind: String) -> bool:
	if kind in ["bufe", "eczane"]:
		return true   # 24 saat / nöbetçi
	return Game.day_time >= OPEN_H and Game.day_time < CLOSE_H

func enter(s: Dictionary) -> void :
	var kind: String = s.get("kind", "genel")
	var name: = pretty(str(s["title"]))
	if not _open(kind):
		main.hud.show_notify("%s kapalı. Açılış 08:00, kapanış 23:00." % name)
		return
	match kind:
		"berber":
			main._shop_berber()
			return
		"emlak":
			if main.get("realestate") != null:
				main.realestate.agent_menu()
				return
		"terzi":
			if main.get("south") != null:
				main.south.shop_menu("terzi")
				return
	var text: = ""
	var ch: Array = []
	match kind:
		"yemek":
			text = "Buyur abi, ocak sıcak. Ne yersin?"
			ch.append(_meal("Porsiyon ye — 60 ₺ (+50 can, +30 dayanıklılık)", 60, 50.0, 30.0, s))
			ch.append(_meal("Yarım porsiyon — 35 ₺ (+25 can)", 35, 25.0, 10.0, s))
			ch.append(_item("durum", s))
			ch.append(_item("ayran", s))
			ch.append(["Ustayla sohbet et (mahalle dedikodusu)", func(): _gossip(s)])
		"bufe":
			text = "Gece gündüz açığız. Ne lazım?"
			for id in ["simit", "ayran", "enerji", "cikolata", "bira"]:
				ch.append(_item(id, s))
			ch.append(["Kazı kazan — 15 ₺", func(): _scratch(s)])
			ch.append(["Gazete — 5 ₺", func(): _gazete(s)])
		"eczane":
			text = "Geçmiş olsun. Yaralandıysan sargı bezi ya da ilk yardım çantası vereyim."
			for id in ["bandaj", "agri_kesici", "ilk_yardim"]:
				ch.append(_item(id, s))
			ch.append(_meal("Pansuman yaptır — 50 ₺ (+40 can)", 50, 40.0, 0.0, s, "Eczacı yaranı temizleyip sardı."))
			ch.append(["Tansiyon ölçtür (ücretsiz)", func(): main.hud.show_dialog(pretty(str(s["title"])), "Tansiyon 12'ye 8, nabız %d. Can: %d/100, dayanıklılık: %d/100. %s" % [70 + randi() % 20, int(Game.health), int(Game.stamina), "Biraz dinlen evladım." if Game.health < 50 else "Turp gibisin maşallah."], [["Teşekkürler", func(): enter(s)]])])
			ch.append(_meal("Vitamin iğnesi — 80 ₺ (+20 can, +60 dayanıklılık)", 80, 20.0, 60.0, s, "Kolun biraz sızladı ama dinçleştin."))
		"kafe":
			text = "Hoş geldin. Çay mı, kahve mi?"
			ch.append(_meal("Çay — 10 ₺ (+35 dayanıklılık)", 10, 0.0, 35.0, s, "Tavşan kanı çay, ince belli bardakta."))
			ch.append(_meal("Türk kahvesi — 30 ₺ (+5 can, +70 dayanıklılık)", 30, 5.0, 70.0, s, "Bol köpüklü kahve; yanında lokum."))
			ch.append(_meal("Tost ve ayran — 45 ₺ (+30 can, +30 dayanıklılık)", 45, 30.0, 30.0, s))
			ch.append(["Tavla oyna — 20 ₺ bahis", func(): _tavla(s, 20)])
			ch.append(["Tavla oyna — 100 ₺ bahis", func(): _tavla(s, 100)])
		"pastane":
			text = "Baklava yeni çıktı, dondurma da var."
			ch.append(_meal("Baklava ye — 50 ₺ (+30 can, +20 dayanıklılık)", 50, 30.0, 20.0, s, "Fıstıklı baklava; şerbeti tam kıvamında."))
			ch.append(_item("pogaca", s))
			ch.append(_item("cikolata", s))
			ch.append(_item("baklava_kutu", s))
			ch.append(_item("pasta", s))
		"manav":
			text = "Meyveler taze, sabah halden geldi."
			ch.append(_item("elma", s))
			ch.append(_item("meyve_sepeti", s))
			ch.append(_meal("Meyve tabağı ye — 25 ₺ (+15 can, +25 dayanıklılık)", 25, 15.0, 25.0, s))
		"cicek":
			text = "Birine götüreceksen buket yapayım."
			for id in ["cicek", "buket", "saksi"]:
				ch.append(_item(id, s))
		"kirtasiye":
			text = "Defter, kalem, gazete, piyango... Hepsi var."
			for id in ["not_defteri", "kalem_seti"]:
				ch.append(_item(id, s))
			ch.append(["Gazete — 5 ₺", func(): _gazete(s)])
			ch.append(["Piyango bileti — 20 ₺", func(): _piyango(s)])
		"yikama":
			text = "Köpüklü yıkama, iç temizlik, cila. Araban nerede?"
			ch.append(["Arabanı yıkat — 60 ₺", func(): _wash(s)])
			ch.append(["İç temizlik + parfüm — 90 ₺ (mahallede itibar)", func():
				if not Game.owns_car:
					main.hud.show_notify("Araban yok.")
					return
				if Game.spend(90, "Oto yıkama iç temizlik"):
					Game.change_rep(1, 0)
					main.hud.show_notify("Arabanın içi mis gibi kokuyor.")])
		"spor":
			text = "Burası küçük salon; ağır aletler Çarşıbaşı'ndaki Demir Spor Salonu'nda ve orası ücretsiz. Burada hızlı kardiyo yapabilirsin."
			ch.append(_meal("Hızlı kardiyo — 15 ₺ (dayanıklılık dolar)", 15, 0.0, 100.0, s, "Yirmi dakika koşu bandı; nefesin açıldı."))
			ch.append(["Boks dersi — 60 ₺ (Güç antrenmanı +1)", func(): _lesson(s, "guc", 60, "Hoca pençeyi tuttu, sen vurdun. Bir saat sonra kolların kurşun gibi.")])
			ch.append(["Kondisyon dersi — 50 ₺ (Kondisyon antrenmanı +1)", func(): _lesson(s, "kondisyon", 50, "İp, şınav, mekik... Ders bitti, sen de bittin.")])
		"kuyumcu":
			text = "Bilezik, kolye, yüzük... Hediyelik bir şey mi bakıyorsun?"
			for id in ["kolye", "yuzuk", "parfum"]:
				ch.append(_item(id, s))
			ch.append(["Eşya sat (koleksiyon, mücevher, döviz)", func(): _sell_menu(s)])
		_:
			text = "Hoş geldin, buyur."
			for id in ["simit", "ayran", "cikolata"]:
				ch.append(_item(id, s))
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(name, text, ch)

func _item(id: String, s: Dictionary) -> Array:
	var it: Dictionary = Game.ITEMS[id]
	var price: = int(it["fiyat"])
	return ["%s — %d ₺  (%s)" % [it["ad"], price, it.get("aciklama", "")], func():
		if Game.buy_item(id):
			main.hud.show_notify(str(it["ad"]) + " alındı.")
		enter(s)]

func _meal(label: String, price: int, can: float, stam: float, s: Dictionary, msg: String = "") -> Array:
	return [label, func():
		if not Game.spend(price, pretty(str(s["title"]))):
			return
		Game.health = minf(100.0, Game.health + can)
		Game.stamina = minf(100.0, Game.stamina + stam)
		Game.stamina_changed.emit(Game.stamina)
		Game.day_time = minf(Game.day_time + 0.25, 23.95)
		main.hud.show_notify(msg if msg != "" else "Afiyet olsun!")]

const HEADLINES: = [
	"Mahalle esnafı: \"Hırt Çay Ocağı'nın çayı yine en iyisi.\"",
	"Doğu Pisti hafta sonu yarışlarına kayıtlar sürüyor; giriş artık ana yoldan.",
	"Bulvar'da kepenkler erken iniyor; esnaf huzur istiyor.",
	"Demir Spor Salonu gençlere ücretsiz kapılarını açtı.",
	"Emlak piyasası hareketli: Kuzey Tepesi'nde konak fiyatları uçtu.",
	"Belediye Doğu Parkı'na yeni banklar koydu.",
]

func _gazete(s: Dictionary) -> void :
	if not Game.spend(5, "Gazete"):
		return
	main.hud.show_dialog("Günün Gazetesi", HEADLINES[(Game.day + randi()) % HEADLINES.size()], [["Katla", func(): enter(s)]])

func _piyango(s: Dictionary) -> void :
	if int(Game.flags.get("piyango_gun", -1)) == Game.day:
		main.hud.show_notify("Bugünlük bilet aldın. Yarın yine gel.")
		return
	if not Game.spend(20, "Piyango"):
		return
	Game.flags["piyango_gun"] = Game.day
	var r: = randf()
	if r < 0.03:
		Game.add_money(1000, "Piyango ikramiyesi")
		main.hud.show_dialog(pretty(str(s["title"])), "Vay be! Büyük ikramiye: 1000 ₺!", [])
	elif r < 0.2:
		Game.add_money(50, "Piyango amorti")
		main.hud.show_notify("Amorti çıktı: 50 ₺.")
	else:
		main.hud.show_notify("Boş çıktı. Yarın şansını yine dene.")

func _wash(s: Dictionary) -> void :
	if not Game.owns_car:
		main.hud.show_notify("Arabın yok ki yıkatasın.")
		return
	if int(Game.flags.get("yikama_gun", -1)) == Game.day:
		main.hud.show_notify("Araban bugün zaten yıkandı, pırıl pırıl.")
		return
	if not Game.spend(60, "Oto yıkama"):
		return
	Game.flags["yikama_gun"] = Game.day
	Game.day_time = minf(Game.day_time + 0.5, 23.95)
	main.hud.show_notify("Araban köpüklendi, cilalandı. Pırıl pırıl!")


# ------------------------------------------------------------------ v0.26 ek etkinlikler
const GOSSIP: = [
	"Usta: \"Müzayedede geçen hafta Kartal Rıfat bir halıya servet saydı, duydun mu?\"",
	"Usta: \"Şahin Motors'ta krediyle araba veriyorlarmış; gecikirsen arabayı çekerler ama.\"",
	"Usta: \"Tuncay'ın atölyesinde arabaya ne yazı istersen yazıyor, neon da var.\"",
	"Usta: \"Emniyet'te ruhsat bürosu açılmış; sicili temiz olana tabanca ruhsatı veriyorlar.\"",
	"Usta: \"Bulvar'daki kuyumcu antika eşyayı iyi fiyata alıyor.\"",
	"Usta: \"Gece yarısından sonra pistte yarışlar oluyormuş, bahisler havada uçuşuyor.\"",
]

func _gossip(s: Dictionary) -> void :
	main.hud.show_dialog(pretty(str(s["title"])), GOSSIP[(Game.day + int(Game.day_time * 3.0)) % GOSSIP.size()], [["Eyvallah", func(): enter(s)]])

func _scratch(s: Dictionary) -> void :
	if not Game.spend(15, "Kazı kazan"):
		return
	var r: = randf()
	if r < 0.02:
		Game.add_money(500, "Kazı kazan")
		main.hud.show_dialog("Kazı Kazan", "Üç tane altın yonca! 500 ₺ kazandın!", [["Bir daha", func(): _scratch(s)], ["Kapat", Callable()]])
	elif r < 0.25:
		Game.add_money(30, "Kazı kazan")
		main.hud.show_dialog("Kazı Kazan", "İki çiçek: 30 ₺. Paranı katladın!", [["Bir daha", func(): _scratch(s)], ["Kapat", Callable()]])
	else:
		main.hud.show_dialog("Kazı Kazan", "Kazıdın kazıdın... boş.", [["Bir daha", func(): _scratch(s)], ["Kapat", Callable()]])

func _tavla(s: Dictionary, bet: int) -> void :
	if Game.money < bet:
		main.hud.show_notify("Bahse yetecek paran yok.")
		return
	var you: = randi_range(1, 6) + randi_range(1, 6)
	var him: = randi_range(1, 6) + randi_range(1, 6)
	var win: = you + randi_range(0, 3) > him + randi_range(0, 3)
	var t: = "Zarlar: sen %d, rakip %d. " % [you, him]
	if win:
		Game.add_money(bet, "Tavla")
		t += "Mars ettin! +%d ₺" % bet
	else:
		Game.spend(bet, "Tavla")
		t += "Rakip kapıları kapattı. -%d ₺" % bet
	Game.day_time = minf(Game.day_time + 0.4, 23.95)
	main.hud.show_dialog("Tavla", t, [["Rövanş (%d ₺)" % bet, func(): _tavla(s, bet)], ["Kalk", func(): enter(s)]])

func _lesson(s: Dictionary, key: String, price: int, msg: String) -> void :
	if int(Game.flags.get("ders_" + key, -1)) == Game.day:
		main.hud.show_notify("Bugünkü dersi aldın. Yarın gel.")
		return
	if Game.stamina < 20.0:
		main.hud.show_notify("Nefesin kesik; önce biraz dinlen.")
		return
	if not Game.spend(price, "Spor dersi"):
		return
	Game.flags["ders_" + key] = Game.day
	Game.stamina = maxf(0.0, Game.stamina - 20.0)
	Game.stamina_changed.emit(Game.stamina)
	Game.day_time = minf(Game.day_time + 1.0, 23.95)
	var lvl: = int(Game.flags.get(key, 0))
	var extra: = ""
	if lvl < 5:
		var p: = int(Game.flags.get(key + "_xp", 0)) + 1
		if p >= 4:
			Game.flags[key] = lvl + 1
			Game.flags[key + "_xp"] = 0
			extra = "\n\nSEVİYE ATLADIN! %s %d/5." % ["Güç" if key == "guc" else "Kondisyon", lvl + 1]
		else:
			Game.flags[key + "_xp"] = p
			extra = "\n\n(%s antrenmanı %d/4)" % ["Güç" if key == "guc" else "Kondisyon", p]
	main.hud.show_dialog(pretty(str(s["title"])), msg + extra, [])

func _sell_menu(s: Dictionary) -> void :
	var ch: Array = []
	for id in Game.inventory.keys():
		if not Game.ITEMS.has(id):
			continue
		var it: Dictionary = Game.ITEMS[id]
		if not str(it["tur"]) in ["koleksiyon", "hediye", "doviz"]:
			continue
		var price: = int(float(it["fiyat"]) * (0.7 if str(it["tur"]) == "koleksiyon" else 0.5))
		var iid: String = id
		ch.append(["%s — %d ₺" % [it["ad"], price], func():
			Game.remove_item(iid, 1)
			Game.add_money(price, "Kuyumcuya satış: %s" % it["ad"])
			main.hud.show_notify("%s satıldı (+%d ₺)." % [it["ad"], price])
			_sell_menu(s)])
	ch.append(["Geri", func(): enter(s)])
	main.hud.show_dialog(pretty(str(s["title"])), "Koleksiyon eserini değerinin %70'ine, takı ve dövizi %50'sine alırım." if ch.size() > 1 else "Satacak bir eşyan yok.", ch)
