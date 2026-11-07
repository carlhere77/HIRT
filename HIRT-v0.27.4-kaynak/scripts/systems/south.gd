class_name SouthDistrict
extends Node





var main: Node
var people: Dictionary = {}
var _t: = 0.0

const SELLERS: = [
	["hatice", "Pazarcı Hatice", "f", 7], ["pazar_1", "Domatesçi Cafer", "m", 2], ["pazar_2", "Peynirci Melahat", "f", 12], 
	["pazar_3", "Meyveci Nazım", "m", 15], ["pazar_4", "Zeytinci Ferhunde", "f", 19], 
]

func setup(m: Node) -> void :
	main = m
	var P: Dictionary = main.world.points
	var looks: = {
		"kasap": {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.95, 0.95, 0.95), "apron": true, "hair": "bald", "beard": true, "build": 1.35, "hair_col": Color(0.15, 0.1, 0.08)}, 
		"firin": {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.95, 0.93, 0.88), "apron": true, "hair": "short", "stubble": true, "build": 1.15}, 
		"eczane": {"gender": "f", "age": "genc", "style": "coat", "top": Color(0.96, 0.96, 0.97), "hair": "long", "hair_col": Color(0.3, 0.18, 0.08), "build": 0.95}, 
		"kuyumcu": {"gender": "m", "age": "yasli", "style": "suit", "top": Color(0.3, 0.3, 0.34), "hair": "short", "hair_col": Color(0.7, 0.7, 0.68), "beard": false, "stubble": true, "build": 1.0, "nose": 1.3}, 
		"kahve": {"gender": "m", "age": "yasli", "style": "shirt", "top": Color(0.45, 0.35, 0.25), "hair": "kasket", "beard": true, "hair_col": Color(0.65, 0.65, 0.62), "build": 1.15}, 
		"market": {"gender": "f", "age": "genc", "style": "shirt", "top": Color(0.15, 0.35, 0.7), "hair": "long", "hair_col": Color(0.08, 0.05, 0.04), "build": 0.95}, 
		"kebap": {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.95, 0.95, 0.95), "apron": true, "hair": "short", "beard": true, "build": 1.3}, 
		"spor": {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.1, 0.1, 0.12), "hair": "bald", "beard": true, "build": 1.45, "height": 1.04}, 
		"emlak": {"gender": "m", "age": "orta", "style": "suit", "top": Color(0.15, 0.2, 0.32), "hair": "short", "hair_col": Color(0.2, 0.15, 0.1), "beard": false, "stubble": true, "build": 1.1, "nose": 1.1}, 
		"gng": {"gender": "m", "age": "genc", "style": "short_sleeve", "top": Color(0.06, 0.06, 0.07), "hair": "fade", "beard": true, "build": 1.05}, 
		"cicekci": {"gender": "f", "age": "orta", "style": "shirt", "top": Color(0.48, 0.19, 0.32), "hair": "long", "apron": true, "build": 0.95}, 
		"terzi": {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.24, 0.29, 0.46), "hair": "short", "stubble": true, "build": 1.0}, 
		"ayakkabi": {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.42, 0.26, 0.17), "hair": "short", "beard": true, "build": 1.1}, 
		"sigorta": {"gender": "f", "age": "genc", "style": "suit", "top": Color(0.18, 0.29, 0.45), "hair": "long", "build": 0.94}, 
		"zuccaciye": {"gender": "f", "age": "orta", "style": "shirt", "top": Color(0.33, 0.43, 0.47), "hair": "scarf", "build": 1.03}, 
		"bufe": {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.59, 0.37, 0.17), "hair": "short", "apron": true, "build": 1.12}, 
		"nalbur": {"gender": "m", "age": "yasli", "style": "shirt", "top": Color(0.32, 0.37, 0.26), "hair": "kasket", "beard": true, "build": 1.14}, 
		"kirtasiye": {"gender": "f", "age": "genc", "style": "shirt", "top": Color(0.35, 0.36, 0.62), "hair": "long", "build": 0.92}, 
		"telefoncu": {"gender": "m", "age": "genc", "style": "shirt", "top": Color(0.13, 0.31, 0.48), "hair": "fade", "stubble": true, "build": 0.98}, 
		"doviz": {"gender": "m", "age": "orta", "style": "suit", "top": Color(0.2, 0.27, 0.21), "hair": "short", "build": 1.02}, 
	}
	for kind in SouthBuilder.SHOPS:
		if DemoGate.locked_shop(kind) or not main.world.shops.has(kind):
			continue
		var sd: Dictionary = main.world.shops[kind]
		var h: Array = sd["hours"]
		var sched: Array = [[0.0, "away"], [float(h[0]), "main"]]
		if float(h[1]) < 24.0:
			sched.append([float(h[1]), "away"])
		var ip: = _person(kind, SouthBuilder.KEEPERS[kind], looks[kind], {"main": {"pos": P["k_" + kind], "yaw": P["ky_" + kind], "pose": ""}}, sched)
		ip.mumbles = _mumbles(kind)

	var stalls: Array = P.get("pazar_stalls", [])
	for sdef in SELLERS:
		var si: int = mini(int(sdef[3]), stalls.size() - 1)
		var sp: Vector3 = stalls[si] + Vector3(0, 0, -1.25)
		var female: bool = sdef[2] == "f"
		var lk: = {"gender": sdef[2], "age": "orta" if sdef[0] != "pazar_3" else "yasli", "style": "coat", 
			"top": [Color(0.55, 0.25, 0.3), Color(0.3, 0.4, 0.3), Color(0.5, 0.42, 0.3), Color(0.35, 0.3, 0.45)][si % 4], 
			"hair": "scarf" if female else "kasket", "skirt": female, "build": 1.15, "beard": not female and si % 2 == 0, "apron": true}
		var ip2: = _person(sdef[0], sdef[1], lk, {"main": {"pos": sp, "yaw": 0.0, "pose": ""}}, [[0.0, "away"], [7.5, "main"], [19.0, "away"]] if sdef[0] != "hatice" else [[0.0, "main"]])
		ip2.mumbles = ["Domates, biber, patlıcaaan!", "Gel abla gel, tazeee!", "Kilosu on lira, on!", "Bak bak, sadece bakmak bedava!", "Ayvalık zeytini, sızma yağı!"]

	var gate: Vector3 = P.get("site_gate_1", Vector3(-35, 0, -255))
	var nuri: = _person("bekci", "Bekçi Nuri", {"gender": "m", "age": "yasli", "style": "coat", "top": Color(0.15, 0.2, 0.35), "hair": "kasket", "beard": true, "build": 1.1, "hair_col": Color(0.6, 0.6, 0.58)}, 
		{"main": {"pos": gate + Vector3(4.2, 0, -2.0), "yaw": 0.0, "pose": ""}}, [[0.0, "main"]])
	nuri.mumbles = ["Site sakinleri dışında giriş yok... Şaka şaka, gir.", "Gece yine top oynamışlar, cam kırık.", "Rıfat'ın adamları B kapısından girer çıkar, hiç selam vermezler."]

func _person(pid: String, nm: String, look: Dictionary, spots: Dictionary, sched: Array) -> IndoorPerson:
	var p: = IndoorPerson.new()
	look["skin"] = look.get("skin", People.SKINS[absi(hash(pid)) % People.SKINS.size()])
	p.setup(pid, nm, look, spots, sched)
	p.player = main.player
	p.set_meta("owner", self)
	main.add_child(p)
	p.interact = Interactable.create(p, Vector3(0, 1.0, 0), 2.0, "Konuş: " + nm, "indoor", p)
	p.update_schedule(Game.day_time, true)
	p.said.connect( func(who, t):
		if main._started and who.global_position.distance_to(main.player.global_position) < 10.0:
			main.hud.show_subtitle(who.display_name, t))
	people[pid] = p
	return p

func person_pos(pid: String) -> Vector3:
	if people.has(pid):
		return people[pid].global_position
	if main.world.shops.has(pid):
		return main.world.shops[pid]["door_out"]
	return main.world.points.get("pazar", Vector3(-35, 0, -125))

func _mumbles(kind: String) -> Array:
	match kind:
		"kasap": return ["Kuzu but, taze taze!", "Kıyma çektireyim mi?", "Kartallar bu ay da haraç istedi... Allah'tan bul."]
		"firin": return ["Ekmekler sıcak, yeni çıktı!", "Poğaçalar bitmeden yetiş!", "Saat dörtte kalkıyorum ben, dört!"]
		"eczane": return ["Reçeteniz var mı?", "Bu ilaç aç karnına içilmez.", "Nöbetçi eczane yarın biziz."]
		"kuyumcu": return ["Gram altın bugün yine çıktı...", "Ayar damgasına bakın, bizde sahte yok.", "Kapıyı kilitleyeyim de..."]
		"kahve": return ["Çaylar tazelendi!", "Tavla oynayacak var mı?", "Maç kaç kaç?", "Ocak yandı, çay demlendi!"]
		"market": return ["Kasaya geçebilirsiniz.", "Poşet ister misiniz?", "Bugün çikolatada indirim var."]
		"kebap": return ["Acılı mı olsun abi?", "Döner yeni döndü, taze!", "Ayran yanında bedava!"]
		"spor": return ["Bir set daha! Bir set daha!", "Nefes al, nefes ver.", "Kas yapmak sabır ister evlat."]
		"emlak": return ["Kavaklık'ta bir 3+1 var, kaçmaz!", "Tapu temiz, iskân var.", "Yeşilevler'de dubleks... Kral gibi yaşarsın.", "Kiracın hazır, sen sadece imzala."]
		"telefoncu": return ["Kılıf ve kulaklık yeni geldi!", "Harita paketini yükleyelim mi?"]
		"zuccaciye": return ["Fincanlara bakın, kırılmadan!", "Vazolar el yapımı."]
		"doviz": return ["Alış ve satış kuru tabelada.", "Dolar mı avro mu bozduracaksınız?"]
	return []

func process(delta: float) -> void :
	_t -= delta
	if _t > 0.0:
		return
	_t = 2.0
	for pid in people:
		(people[pid] as IndoorPerson).update_schedule(Game.day_time)


func talk(pid: String) -> void :
	if DemoGate.locked_shop(pid):
		main.hud.show_notify(DemoGate.message(str(SouthBuilder.SHOPS[pid][0])))
		return
	var ip: IndoorPerson = people.get(pid)
	if ip:
		ip.face_player(5.0)
	if pid == "hatice":
		main.missions.talk_hatice()
	elif pid == "kuyumcu":
		main.missions.talk_zafer()
	elif pid.begins_with("pazar_"):
		main.hud.show_dialog(ip.display_name if ip else "Pazarcı", ["Gel abla gel! Bak şu elmalara!", "Kilosu on lira, sana dokuz.", "Kartallar gelmeden alışverişini yap evladım."].pick_random(), pazar_menu(pid))
	elif pid == "bekci":
		_bekci()
	else:
		shop_menu(pid)

func _price(base: int, kind: String) -> int:
	var p: = float(base)
	if kind == "kuyumcu" and Game.flags.get("zafer_indirim", false):
		p *= 0.8
	return int(round(p))

func _buy_line(id: String, kind: String, extra: String = "") -> Array:
	var it: Dictionary = Game.ITEMS[id]
	var price: = _price(int(it["fiyat"]), kind)
	return ["%s — %d ₺%s" % [it["ad"], price, extra], func():
		if not Game.can_add(id):
			main.hud.show_notify("Çantan dolu! (%d/%d yuva)" % [Game.slots_used(), Game.slots_max()])
			return
		if Game.spend(price):
			Game.add_item(id)
			main.hud.show_notify(str(it["ad"]) + " alındı.")
		shop_menu(kind)]

func _harac(ch: Array, kind: String, who: String) -> void :
	var zone: = Game.zone_at(main.world.shops[kind]["door_out"]) if main.world.shops.has(kind) else ""
	if zone != "" and Game.zones.get(zone, "") == "biz" and int(Game.flags.get("harac_s_" + kind, -1)) != Game.day:
		ch.insert(0, ["Haraç al (70 ₺)", func():
			Game.flags["harac_s_" + kind] = Game.day
			Game.add_money(70, "Çarşıbaşı haracı")
			main.hud.show_notify("%s haracı ödedi." % who)])

func _casino_access_menu() -> void :
	if bool(Game.flags.get("kahve_izin", false)):
		main.hud.show_dialog("Kahveci Rasim", "Arka kapı sana açık. Gördüklerini de dışarıda anlatma.", [])
		return
	if Game.wanted >= 2:
		main.hud.show_dialog("Kahveci Rasim", "Polis peşindeyken seni arka tarafa alamam. Önce ortalık sakinleşsin.", [])
		return
	if Game.rep_mahalle >= 25 or Game.zones.get("Çarşıbaşı", "") == "biz":
		_grant_casino_access()
		return
	main.hud.show_dialog("Kahveci Rasim", "Ön tarafta çay herkese var. Arka tarafta ise yalnızca tanıdıklar oturur. Seni tanımadığım için 120 ₺ giriş payı isterim.", [
		["120 ₺ giriş payı ver", func():
			if Game.spend(120, "Rasim'e giriş payı"):
				_grant_casino_access()], 
		["Vazgeç", Callable()]])

func _grant_casino_access() -> void :
	Game.flags["kahve_izin"] = true
	main._set_casino_door(true)
	main.hud.show_dialog("Kahveci Rasim", "Tamam, seni tanıyorum. Arkadaki ahşap kapı artık açık. İçeride adımı anma.", [])

func shop_menu(kind: String) -> void :
	if DemoGate.locked_shop(kind):
		main.hud.show_notify(DemoGate.message(str(SouthBuilder.SHOPS[kind][0])))
		return
	if kind == "emlak" and main.get("realestate") != null:
		main.realestate.agent_menu()
		return
	if kind == "gng":
		main._shop_gng()
		return
	var who: String = SouthBuilder.KEEPERS.get(kind, "Esnaf")
	var hud: HUD = main.hud
	var ch: Array = []
	var text: = ""
	var kartal_held: bool = Game.zones.get("Çarşıbaşı", "") == "kartal"
	match kind:
		"kasap":
			text = "Hoş geldin delikanlı. Kuzu eti tazedir, sabah kesildi. Annene götür, dua alırsın."
			ch.append(_buy_line("et", kind))
			ch.append(["Köfte porsiyonu ye — 55 ₺ (+45 can)", func():
				if Game.spend(55):
					Game.health = minf(100.0, Game.health + 45.0)
					hud.show_dialog(who, "Izgaradan yeni indi, közlenmiş biberiyle. Afiyet olsun!\n\n(+45 can)", [])])
		"firin":
			text = "Ekmekler sıcak! Simit de var, poğaça da. Kartalların adamları da buradan alır ama parasını vermez..."
			for id in ["ekmek", "simit", "pogaca"]:
				ch.append(_buy_line(id, kind))
		"eczane":
			text = "Buyurun. Yine mi yara bere? Bu semtte en çok sargı bezi satıyorum, inanın."
			for id in ["bandaj", "agri_kesici", "ilk_yardim"]:
				ch.append(_buy_line(id, kind))
			ch.append(["Pansuman yaptır — 50 ₺ (can dolar)", func():
				if Game.health >= 100.0:
					hud.show_notify("Yaran yok, sağlığın yerinde.")
				elif Game.spend(50):
					Game.health = 100.0
					hud.show_dialog(who, "Kıpırdama... Tamam. Dikiş gerekmez, ama bir hafta yumruk yok, anlaştık mı?\n\n(Can doldu)", [])])
		"kuyumcu":
			text = "Hoş geldiniz. Altın hep altındır, delikanlı." + ("  (Sana %20 indirim.)" if Game.flags.get("zafer_indirim", false) else "")
			ch.append(_buy_line("kolye", kind))
			ch.append(_buy_line("yuzuk", kind))
		"kahve":
			text = "Otur bakalım. Çay, tavla, dedikodu... Hepsi bizde."
			ch.append(["Arka taraftaki özel oda hakkında konuş", _casino_access_menu])
			ch.append(["Çay iç — 5 ₺ (dayanıklılık dolar)", func():
				if Game.spend(5):
					Game.stamina = 100.0
					Game.stamina_changed.emit(100.0)
					hud.show_notify("İnce belli bardakta tavşan kanı çay...")])
			ch.append(["Tavla oyna — 50 ₺ bahis", func(): _tavla(who)])
			ch.append(["Kulak misafiri ol (Kartal dedikodusu) — 15 ₺", func():
				if Game.spend(15):
					hud.show_dialog(who, ["Bıçkın Yaşar her akşam şuradaki masada oturur, sırtını duvara verir.", 
						"Kartal Rıfat sitenin yönetim binasından çıkmaz; adamları B kapısından girer.", 
						"Kuyumcu Zafer'e göz koymuşlar. Gece soyacaklarmış, Zafer polise gidemiyor.", 
						"Pazarcılar haraçtan bıktı. Biri çıksa da Kartallara dur dese...", 
						"Rıfat'ın pompalısı var. Saçması yakında insanı ikiye böler, uzakta işe yaramaz."].pick_random(), [])])
		"market":
			text = "Hoş geldiniz! Kasaya geçebilirsiniz."
			for id in ["simit", "ayran", "enerji", "cikolata", "canta"]:
				if id == "canta" and Game.has_item("canta"):
					continue
				ch.append(_buy_line(id, kind))
		"kebap":
			text = "Abi hoş geldin! Acılı dürüm mü, porsiyon mu?"
			ch.append(_buy_line("durum", kind, "  (paket)"))
			ch.append(["Oturup porsiyon ye — 80 ₺ (can ve dayanıklılık dolar)", func():
				if Game.spend(80):
					Game.health = 100.0
					Game.stamina = 100.0
					Game.stamina_changed.emit(100.0)
					hud.show_dialog(who, "Pilav üstü döner, yanında közlenmiş domates. Ayran benden!\n\n(Can ve dayanıklılık doldu)", [])])
		"spor":
			# v0.24.3: salon ücretsiz; antrenman aletlerin başında yapılır (gym.gd)
			if main.get("gym") != null:
				main.gym.keeper_talk()
				return
			text = "Burada kas satılmaz, kazanılır."
		"cicekci":
			text = "Taze çiçekler geldi. Birine götürmek istersen buket yapayım."
			for id in ["cicek", "buket", "saksi"]:
				ch.append(_buy_line(id, kind))
		"terzi":
			text = "Ölçüne göre ceket ve takım diktim. Satın alınca hemen giyebilirsin."
			for id in ["terzi_gri", "terzi_kahve", "takim"]:
				var outfit_id: String = id
				var outfit: Dictionary = Game.OUTFITS[id]
				ch.append(["%s — %s" % [outfit["ad"], "dolabında" if Game.owned_outfits.has(id) else "%d ₺" % int(outfit["fiyat"])], func():
					if Game.buy_outfit(outfit_id):
						hud.show_notify("%s giyildi." % outfit["ad"])
						shop_menu(kind)])
		"ayakkabi":
			text = "Yeni ayakkabılar geldi. Aldığın rengi sonra ücretsiz değiştirebilirsin."
			ch.append(["Ayakkabılara bak", func(): _shoe_menu()])
		"sigorta":
			var days_left: = maxi(0, int(Game.flags.get("roadside_until", 0)) - Game.day + 1)
			text = "Yol yardım poliçesi, Kemal'den günlük araç çağırma ücretini karşılar. %s" % ("Kalan %d gün." % days_left if days_left > 0 else "Şu an poliçen yok.")
			ch.append(["7 günlük yol yardım sigortası — 300 ₺", func():
				if Game.spend(300, "Yol yardım sigortası"):
					Game.flags["roadside_until"] = maxi(Game.day - 1, int(Game.flags.get("roadside_until", 0))) + 7
					hud.show_notify("Yol yardım poliçen başladı. Kemal'in araç çağırma ücreti karşılanacak.")
					shop_menu(kind)])
		"zuccaciye":
			text = "Cam ve porselenler vitrinde. Taşıması dikkat ister."
			for id in ["vazo", "fincan"]:
				ch.append(_buy_line(id, kind))
		"bufe":
			text = "Sıcak simit, soğuk ayran, enerji içeceği... Ne alırsın?"
			for id in ["simit", "ayran", "enerji", "cikolata"]:
				ch.append(_buy_line(id, kind))
		"nalbur":
			text = "Alet, sopa, çanta... İşe yarayacak ne varsa var."
			ch.append(_buy_line("sopa", kind))
			if not Game.has_item("canta"):
				ch.append(_buy_line("canta", kind))
		"kirtasiye":
			text = "Defter ve kalemler rafta. İstersen mahalle haritasını da işaretleyeyim."
			for id in ["not_defteri", "kalem_seti"]:
				ch.append(_buy_line(id, kind))
			ch.append(["İşaretli mahalle haritası — 80 ₺ (bugünlük)", func(): _retail_map(80, kind)])
		"telefoncu":
			var tier: = int(Game.flags.get("phone_tier", 0))
			text = "Teşhirde iki telefon var. Kılıf, kulaklık ve harita veri paketi de satıyoruz. %s" % ("Telefonun: Nova Pro." if tier == 2 else "Telefonun: Nova X." if tier == 1 else "Yeni telefonun yok.")
			for model in [["Nova X", 1, 650], ["Nova Pro", 2, 1200]]:
				var phone_name: String = model[0]
				var level: int = model[1]
				var price: int = model[2]
				ch.append(["%s — %s (harita paketi +%d gün)" % [phone_name, "sende" if tier >= level else "%d ₺" % price, level], func():
					if int(Game.flags.get("phone_tier", 0)) >= level:
						hud.show_notify("Bu telefon sende.")
					elif Game.spend(price, "Telefoncu: " + phone_name):
						Game.flags["phone_tier"] = level
						hud.show_notify("%s etkinleştirildi." % phone_name)
						shop_menu(kind)])
			for id in ["telefon_kilifi", "kulaklik"]:
				ch.append(_buy_line(id, kind))
			ch.append(["Telefon harita paketi — 100 ₺ (%d gün)" % (2 + tier), func(): _retail_map(100, kind, 1 + tier)])
		"doviz":
			text = "Kur tabelada sabit: USD satış 50 / alış 45, EUR satış 58 / alış 52 ₺."
			for id in ["usd", "eur"]:
				ch.append(_buy_line(id, kind))
				var money_id: String = id
				var value: = 45 if id == "usd" else 52
				ch.append(["1 %s bozdur — %d ₺" % ["USD" if id == "usd" else "EUR", value], func():
					if not Game.has_item(money_id):
						hud.show_notify("Çantanda bu döviz yok.")
						return
					Game.remove_item(money_id)
					Game.add_money(value, "Döviz bozdurma")
					shop_menu(kind)])
	if kartal_held and kind != "spor":
		text += "\n\n(Kısık sesle) Kartallar her hafta uğruyor... Sen Cemil'in adamısın değil mi? Bir şey yapın artık."
	_harac(ch, kind, who)
	ch.append(["Kapat", Callable()])
	hud.show_dialog(who, text, ch)

func _retail_map(price: int, kind: String, extra_days: int = 0) -> void :
	if int(Game.flags.get("reveal_day", -1)) >= Game.day + extra_days:
		main.hud.show_notify("Harita paketin zaten etkin.")
		return
	if Game.spend(price, "Mahalle harita paketi"):
		Game.flags["reveal_day"] = Game.day + extra_days
		main.hud.show_notify("Mahalle bilgileri haritana işlendi.")
		shop_menu(kind)

func _shoe_menu() -> void :
	var ch: Array = []
	var owned: Array = Game.flags.get("shoe_owned", [])
	for entry in [["Beyaz sneaker", Color(0.94, 0.94, 0.92), 160], ["Siyah sneaker", Color(0.06, 0.06, 0.07), 180], ["Kahverengi deri", Color(0.29, 0.16, 0.1), 240]]:
		var name: String = entry[0]
		var color: Color = entry[1]
		var price: int = entry[2]
		var code: = color.to_html(false)
		ch.append(["%s — %s" % [name, "sende" if owned.has(code) else "%d ₺" % price], func():
			if not owned.has(code):
				if not Game.spend(price, "Ayakkabıcı: " + name):
					return
				owned.append(code)
				Game.flags["shoe_owned"] = owned
			Game.flags["shoe_color"] = code
			Game.outfit_changed.emit(Game.outfit)
			main.hud.show_notify("%s giyildi." % name)
			_shoe_menu()])
	ch.append(["Geri", func(): shop_menu("ayakkabi")])
	main.hud.show_dialog("Ayakkabıcı Orhan", "Numarana göre üç model var. Bir kez aldığın rengi tekrar giyebilirsin.", ch)

func _training(ch: Array, key: String, title: String, desc: String) -> void :
	var lvl: = int(Game.flags.get(key, 0))
	if lvl >= 5:
		ch.append(["%s — tamamlandı (5/5)" % title.get_slice(" —", 0), func(): main.hud.show_notify("Bu antrenmanda zirvedesin.")])
		return
	if int(Game.flags.get(key + "_day", -1)) == Game.day:
		ch.append(["%s (%d/5) — bugün yaptın, yarın gel" % [title.get_slice(" —", 0), lvl], func(): main.hud.show_notify("Kasların dinlensin. Yarın gel.")])
		return
	ch.append(["%s  [%d/5]" % [title, lvl], func():
		if Game.spend(80):
			Game.flags[key] = lvl + 1
			Game.flags[key + "_day"] = Game.day
			Game.day_time = fmod(Game.day_time + 1.0, 24.0)
			Game.stamina = 20.0
			Game.stamina_changed.emit(20.0)
			main.hud.show_dialog("Hoca Tarık", "Bir saat ter döktün. %s\n\n(%s: %d/5)" % [desc, "Kondisyon" if key == "kondisyon" else "Güç", lvl + 1], [])])

func _tavla(who: String) -> void :
	if not Game.spend(50):
		return
	var win: = randf() < 0.45 + clampf(Game.rep_sokak / 400.0, 0.0, 0.15)
	if win:
		Game.add_money(100, "Tavla")
		main.hud.show_dialog(who, ["Düşeş! Mars ettin adamı, helal olsun.", "Şeşbeş... Şansın yaver gitti bugün. Al paranı."].pick_random() + "\n\n(+100 ₺)", [])
	else:
		main.hud.show_dialog(who, ["Hep yek geldi, hep yek! Bu zarlar bozuk.", "Mars oldun evlat. Bir daha mı?"].pick_random() + "\n\n(-50 ₺)", [])

func pazar_menu(pid: String) -> Array:
	var ch: Array = []
	ch.append(_pazar_line("elma", pid))
	ch.append(["Mevsim meyvesi tabağı ye — 15 ₺ (+20 dayanıklılık)", func():
		if Game.spend(15):
			Game.regen_stamina(20.0)
			main.hud.show_notify("Mandalina, nar, ayva... Bal gibi.")])
	ch.append(["Kapat", Callable()])
	return ch

func _pazar_line(id: String, pid: String) -> Array:
	var it: Dictionary = Game.ITEMS[id]
	return ["%s ×3 — %d ₺" % [it["ad"], int(it["fiyat"]) * 3], func():
		if not Game.can_add(id, 3):
			main.hud.show_notify("Çantan dolu!")
			return
		if Game.spend(int(it["fiyat"]) * 3):
			Game.add_item(id, 3)
			main.hud.show_notify("Üç elma aldın.")]

func _bekci() -> void :
	var st: int = main.missions.stage()
	var t: = "Hayırlı akşamlar evlat. Site kapısı gece on ikide kilitlenir... Kilitlenmez aslında, kilidi kırık."
	if st >= 22 and st <= 24:
		t = "Cemil'in adamı mısın? Ben bir şey görmedim, duymadım. B kapısı açık. Yönetim binası sağda, en dipte. Allah yardımcın olsun."
	elif Game.zones.get("Yeşilevler", "") == "biz":
		t = "Rıfat gitti, site rahat nefes alıyor. Çocuklar yine top oynuyor, camlar yine kırılıyor. Ama olsun."
	main.hud.show_dialog("Bekçi Nuri", t, [])
