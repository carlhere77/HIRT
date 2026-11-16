class_name CrewTalk
extends Node





var main: Node

const PERSONAS: = {
	"sakaci": {
		"ad": "Şakacı", 
		"selam": ["Abi! Yine ne iş var, ben hazırım. Ama önce bir çay?", "Geldi mahallenin yakışıklısı! Ben değil, sen. Şaka şaka, ben.", "Abi bugün bir rüya gördüm, Çakallar bize haraç veriyordu. Hayırdır inşallah."], 
		"sohbet": ["Geçen gün Çakal Murat'ı gördüm, beni görünce telefonla konuşuyormuş gibi yaptı. Telefonu ters tutuyordu abi.", "Annem diyor ki bu çocuklarla takılma. Ben de diyorum ana, o çocuklar benim.", "Abi bir gün film çekecekler bizim hakkımızda. Beni Kıvanç oynasın.", "Kemal Usta'nın arabasını yıkadım, üç lira verdi. Üç lira abi! Simit bile alamıyorsun.", "Bizim mahallede kedi bile Çakallardan korkmuyor. Ben de korkmuyorum. Kediden biraz korkuyorum ama."], 
		"hikaye": "Babam pazarda limon satardı, ben de yanında bağırırdım: 'Limon var, limon!' Sesim oradan kaldı. Sonra pazarı Kartallar bastı, babam tezgâhı kapattı. Ben gülmeyi bırakmadım ama. Gülmezsen yerler adamı abi.", 
		"kavga": ["Gel bakalım, gülümse!", "Bu da benden hediye!", "Abi bak, bak nasıl yatırdım!", "Hop! Yere öp!"], 
		"yarali": ["Abi biraz acıdı ama şaka yapacak kadar iyiyim.", "Kafam dönüyor, çay söyle bana."], 
		"gece": ["Gece oldu abi, Çakallar uyuyor mu acaba? Uyusunlar, rüyalarında beni görsünler."], 
		"ovgu": ["Abi bugün efsaneydin. Ben de fena değildim ama."], 
	}, 
	"sert": {
		"ad": "Sert", 
		"selam": ["Söyle abi.", "Ne lazımsa.", "Kimi indiriyoruz?"], 
		"sohbet": ["Lafı uzatmayı sevmem abi. Sen söyle, ben yaparım.", "Çakal Necmi'nin adamlarından biri kardeşime el kaldırdı. Unutmadım.", "Bu mahallede saygıyı yumrukla kazanırsın. Başka yolu yok.", "Antrenmana gidiyorum her sabah. Parkta barfiks. Sen de gel.", "Korkan kaybeder. Ben korkmam."], 
		"hikaye": "On beşimde babam evi terk etti. Annemle kardeşime ben baktım. İnşaatta çalıştım, kum taşıdım. Ellerim bu yüzden böyle. Kimseye boyun eğmedim, eğmem de.", 
		"kavga": ["Yere!", "Kalk da gel!", "Bitti sen!", "Sıradaki!"], 
		"yarali": ["Bir şey olmaz. Devam.", "Kanıyor. Önemli değil."], 
		"gece": ["Gece daha iyi. Kimse görmez."], 
		"ovgu": ["İyi iş abi. Saygı."], 
	}, 
	"sessiz": {
		"ad": "Sessiz", 
		"selam": ["...Abi.", "(başını sallar)", "Buradayım."], 
		"sohbet": ["(bir süre susar) ...Kitap okuyorum son zamanlarda. Suç ve Ceza. Anlatsam uzun.", "Herkes çok konuşuyor abi. Ben izliyorum. Kim nereye gidiyor, kim kimle konuşuyor.", "Çakalların gözcüsü her sabah yedide parktaki banka oturur. Biliyorum.", "Kuşları seviyorum. Çatıda güvercin besliyorum. Kimseye söyleme.", "...İyi ki seninleyim abi."], 
		"hikaye": "(uzun bir sessizlik) Okulda konuşmadığım için dalga geçerlerdi. Bir gün biri çok ileri gitti. O günden sonra kimse dalga geçmedi. Konuşmama gerek kalmadı.", 
		"kavga": ["...", "(sessizce saldırır)", "Hm."], 
		"yarali": ["...İyiyim.", "(eliyle iyi olduğunu gösterir)"], 
		"gece": ["Gece sessiz. Severim."], 
		"ovgu": ["...Güzeldi."], 
	}, 
	"hesapci": {
		"ad": "Hesapçı", 
		"selam": ["Abi bu işten ne çıkıyor, onu konuşalım önce.", "Selam reis. Bugün kasada ne kadar var?", "Abi hesap kitap bende. Ne yapıyoruz?"], 
		"sohbet": ["Bak abi, Çarşı'dan haftalık haraç 180 eder. Bir de Pazaryeri'ni alırsak... düşün.", "Kemal Usta'nın teslimatları iyi para. Biz de bir oto galeri açsak mı?", "Kira 1250, senin payın 300. Annene söyle, yetmezse ben de koyarım.", "Rıza berber üç aydır borç ödemiyor. Not aldım.", "Para konuşur abi. Gerisi gürültü."], 
		"hikaye": "Babam esnaftı, bakkal. Veresiye defteri tutardı; kimse ödemedi, dükkân battı. O defteri hâlâ saklıyorum. Ben veresiye yazmam abi, ben tahsil ederim.", 
		"kavga": ["Bu sana pahalıya patladı!", "Faiziyle al!", "Hesap kapandı!", "Borç ödendi!"], 
		"yarali": ["Hastane masrafını kim ödeyecek şimdi?", "Bu yara bana iş kaybı abi."], 
		"gece": ["Gece mesai, gündüz maaşın iki katı. Hesap bu."], 
		"ovgu": ["Bugün iyi kazandık abi. Kasaya yazdım."], 
	}, 
	"asik": {
		"ad": "Aşık", 
		"selam": ["Abi, Zeynep bugün bana baktı. Kesin baktı.", "Of abi, gönül işleri... Neyse, ne yapıyoruz?", "Abi sence çiçek mi alayım çikolata mı?"], 
		"sohbet": ["Pazaryeri'nde maydanoz satan bir kız var abi. Her gün maydanoz alıyorum. Annem bıktı.", "Ona şiir yazdım. Dinlemek ister misin? ...İstemezsin, biliyorum.", "Abi bu kavgalar biterse evlenmeyi düşünüyorum. Sağdıcım olur musun?", "Ona Çakallardan biri laf atmış. O Çakal'ı bulacağım.", "Aşk acıtır abi. Ama Çakal yumruğu kadar değil."], 
		"hikaye": "Lisede bir kıza aşık oldum, ailesi taşındı. Bir daha göremedim. O günden beri mahalleden çıkmıyorum; belki döner diye. Saçma değil mi abi?", 
		"kavga": ["Bu, onun için!", "Aşkımıza laf yok!", "Kalbim kırık, yumruğum değil!", "Gel lan buraya!"], 
		"yarali": ["Abi bu yara iz kalırsa o beğenir mi?", "Hiç acımıyor. Kalbim daha çok acıyor."], 
		"gece": ["Gece yıldızlar çıktı abi. O da bakıyordur belki."], 
		"ovgu": ["Abi bugünkü kavgayı ona anlatacağım. Kahraman gibiydik."], 
	}, 
	"futbolcu": {
		"ad": "Futbolcu", 
		"selam": ["Abi akşam maç var, izler misin? Önce iş tabii.", "Kaptan! Taktik ne?", "Abi ısınmam lazım, sonra hazırım."], 
		"sohbet": ["Amatör ligde oynuyorum abi, sol bek. Geçen hafta gol attım, kimse görmedi.", "Çakal Necmi'nin adamları sahaya gelip maçı bastı. Topumuzu aldılar abi, top!", "Bu mahalleden bir milli oyuncu çıkar, göreceksin. Ben olmasam bile.", "Antrenör diyor ki çok sert giriyorsun. Ben diyorum hocam mahalle böyle.", "Parktaki sahayı geri alalım abi, gençler orada oynasın."], 
		"hikaye": "Altyapıya seçmeye gitmiştim. Menajer para istedi, babam veremedi. Alamadılar beni. Ama topu bırakmadım. Mahallenin çocuklarına antrenman yaptırıyorum şimdi.", 
		"kavga": ["Faul değil bu!", "Kırmızı kart!", "Gooool!", "Çalım attım, düştü!"], 
		"yarali": ["Sakatlandım ama oyundan çıkmam.", "Masaj lazım abi, buz koyalım."], 
		"gece": ["Gece maçı gibi abi, ışıklar yanıyor."], 
		"ovgu": ["Abi bugün maçın adamı sendin."], 
	}, 
}
const KEYS: = ["sakaci", "sert", "sessiz", "hesapci", "asik", "futbolcu"]

func setup(m: Node) -> void :
	main = m


func persona(n: NPC) -> String:
	var forced: String = n.get_meta("persona", "")
	if forced != "":
		return forced
	var h: = 0
	for c in n.npc_id:
		h = (h * 31 + c.unicode_at(0)) % 100003
	return KEYS[h % KEYS.size()]

func _p(n: NPC) -> Dictionary:
	return PERSONAS[persona(n)]

func record(n: NPC) -> Dictionary:
	var all: Dictionary = Game.flags.get("ekip_kayit", {})
	if not all.has(n.npc_id):
		var h: = _hash(n.npc_id)
		var pk: = persona(n)
		all[n.npc_id] = {"gun": Game.day, "dov": 0, "soh": 0, 
			"moral": 55 + (h % 21) + (8 if pk in ["sakaci", "futbolcu"] else 0) - (6 if pk == "sessiz" else 0), 
			"para": [5, 15, 40, 70, 120][h % 5] + (60 if pk == "hesapci" else 0), 
			"caki": pk in ["sert", "hesapci"] or (h % 3 == 0)}
		Game.flags["ekip_kayit"] = all
	var r: Dictionary = all[n.npc_id]

	if not r.has("moral"):
		r["moral"] = 60
		r["para"] = 30
		r["caki"] = _hash(n.npc_id) % 3 == 0
	return r

func _hash(id: String) -> int:
	var h: = 7
	for c in id:
		h = (h * 131 + c.unicode_at(0)) % 1000003
	return h


func moral(n: NPC) -> int:
	return int(record(n)["moral"])

func change_moral(n: NPC, d: int) -> void :
	var r: = record(n)
	r["moral"] = clampi(int(r["moral"]) + d, 0, 100)

static func moral_text(m: int) -> String:
	if m >= 80:
		return "Coşkulu"
	if m >= 60:
		return "İyi"
	if m >= 40:
		return "Fena değil"
	if m >= 20:
		return "Morali bozuk"
	return "Çok kırgın"


func attack_mult(n: NPC) -> float:
	var m: = moral(n)
	return 0.8 if m >= 75 else (1.3 if m < 25 else 1.0)


func on_join(n: NPC) -> void :
	var r: = record(n)
	if r["caki"] and n.weapon == "":
		n.set_meta("w0", n.weapon)
		n.weapon = "bicak"
		n.model.set_weapon("bicak")

func on_leave(n: NPC) -> void :
	if n.has_meta("w0"):
		n.weapon = str(n.get_meta("w0"))
		n.model.set_weapon(n.weapon)
		n.remove_meta("w0")


func on_crew_down(n: NPC) -> void :
	if n.is_crew:
		change_moral(n, -10)

func on_zone_captured() -> void :
	for n in main.crew_members():
		change_moral(n, 10)

func on_new_day() -> void :
	var all: Dictionary = Game.flags.get("ekip_kayit", {})
	for id in all:
		var r: Dictionary = all[id]
		if not r.has("moral"):
			continue
		var m: int = int(r["moral"])
		m += signi(55 - m) * mini(5, absi(55 - m))
		if int(r["para"]) < 20:
			m -= 3
		r["moral"] = clampi(m, 0, 100)
		r["para"] = maxi(0, int(r["para"]) - 8)


func on_crew_takedown(n: NPC) -> void :
	if n == null or not n.is_crew:
		return
	var r: = record(n)
	r["dov"] = int(r["dov"]) + 1
	r["moral"] = clampi(int(r["moral"]) + 4, 0, 100)

func fight_line(n: NPC) -> String:
	return (_p(n)["kavga"] as Array).pick_random()


func open(n: NPC) -> void :
	n.set_state(NPC.S.DIALOG)
	var p: = _p(n)
	var r: = record(n)
	var days: int = maxi(0, Game.day - int(r["gun"]))
	var opener: String
	var mo: = int(r["moral"])
	if mo < 25:
		opener = ["Abi bugün hiç havamda değilim.", "Sorma abi... Kafam bozuk.", "Bir şey yok, idare ediyorum."].pick_random()
	elif n.health < 50.0:
		opener = (p["yarali"] as Array).pick_random()
	elif Game.is_night() and randf() < 0.4:
		opener = (p["gece"] as Array).pick_random()
	elif int(r["dov"]) >= 3 and randf() < 0.35:
		opener = (p["ovgu"] as Array).pick_random()
	else:
		opener = (p["selam"] as Array).pick_random()
	var info: = "%s · %s · ekipte %s · %d rakip indirdi · can %d\nMoral: %s (%d) · Cebinde: %d ₺ · Silahı: %s" % [p["ad"], ("bekliyor" if n.crew_hold != Vector3.INF else "seni takip ediyor"), 
		("bugün katıldı" if days == 0 else "%d gündür" % days), int(r["dov"]), int(n.health), 
		moral_text(mo), mo, int(r["para"]), (str(Game.ITEMS.get(n.crew_gun, {}).get("ad", n.crew_gun)) if n.crew_gun != "" else ("Çakı" if n.weapon == "bicak" else ("Sopa" if n.weapon == "sopa" else "Yumruk")))]
	var ch: Array = []
	ch.append(["Sohbet et  ▸", func(): _talk_menu(n)])
	ch.append(["Ona bir şey ver  ▸", func(): _give_menu(n)])
	if n.crew_hold == Vector3.INF:
		ch.append(["Burada bekle", func():
			n.crew_hold = n.global_position
			_end(n, ["Tamam abi, buradayım.", "Burada bekliyorum.", "Bir yere kıpırdamam."].pick_random())])
	else:
		ch.append(["Benimle gel", func():
			n.crew_hold = Vector3.INF
			_end(n, ["Geliyorum!", "Arkandayım abi.", "Hadi!"].pick_random())])
	if n.crew_stance == "saldir":
		ch.append(["Sakin ol: sadece bize saldıranla dövüş", func():
			n.crew_stance = "savun"
			_end(n, "Tamam, kimseye bulaşmam. Ama bize uzanan eli kırarım.")])
	else:
		ch.append(["Gözünü dört aç: gördüğün Çakal'a dal", func():
			n.crew_stance = "saldir"
			_end(n, "Anlaşıldı. Gördüğüm her Çakal benim.")])
	# v0.28.0: sağ kol + emanet silah
	if not n.sag_kol:
		ch.append(["Sağ kolum ol  ★", func():
			main.set_sag_kol(n)
			_end(n, ["Abi... Başımın üstünde. Sırtını bana ver.", "Sağ kolun benim artık. Sözüm söz.", "Bu güveni boşa çıkarmam reis."].pick_random())])
	else:
		if n.crew_gun == "":
			for gid in Game.ITEMS.keys():
				if str(Game.ITEMS[gid].get("tur", "")) == "ates" and Game.has_item(gid):
					var g2: String = gid
					ch.append(["Silahımı ona ver: %s" % Game.ITEMS[gid]["ad"], func():
						main.give_sag_kol_gun(n, g2)
						_end(n, "Emanetin bende abi. Gerekmedikçe çekmem.")])
		else:
			ch.append(["Silahı geri al (%s)" % Game.ITEMS.get(n.crew_gun, {}).get("ad", n.crew_gun), func():
				main.take_sag_kol_gun(n)
				_end(n, "Al abi, emanetin.")])
	ch.append(["Ekipten çıkar: \"Eve git, dinlen.\"", func():
		_close(n)
		n.leave_crew()
		main._update_crew_ids()
		main.hud.show_notify("%s ekipten ayrıldı. Islık çalınca yine gelir." % n.npc_name)])
	ch.append(["Kapat", func(): _close(n)])
	main.hud.show_dialog(n.npc_name + ("  ★ Sağ Kol" if n.sag_kol else ""), "%s\n\n(%s)" % [opener, info], ch)

func _heal_item() -> String:
	for id in ["ilk_yardim", "bandaj", "agri_kesici", "durum", "simit", "pogaca", "ekmek", "ayran", "elma"]:
		if Game.ITEMS.has(id) and Game.has_item(id):
			return id
	return ""

func _chat(n: NPC) -> void :
	var p: = _p(n)
	var r: = record(n)
	var lines: Array = p["sohbet"]
	var i: int = int(r.get("soh", 0)) % lines.size()
	r["soh"] = int(r.get("soh", 0)) + 1
	var extra: = ""

	if main.territory.war_zone != "":
		extra = "\n\n(Bölge savaşı sürüyor. Etrafı kolluyor.)"
	elif Game.money < 50 and persona(n) == "hesapci":
		extra = "\n\nAbi cebin boş, farkındayım. Kemal'e uğra, teslimat ver bize."
	main.hud.show_dialog(n.npc_name, lines[i] + extra, [["Devam et", func(): open(n)], ["Kapat", func(): _close(n)]])

func _story(n: NPC) -> void :
	main.hud.show_dialog(n.npc_name, str(_p(n)["hikaye"]), [["Devam et", func(): open(n)], ["Kapat", func(): _close(n)]])

func _end(n: NPC, line: String) -> void :
	_close(n)
	n.say(line, 2.2)

func _close(n: NPC) -> void :
	if is_instance_valid(n) and n.state == NPC.S.DIALOG:
		n._resume()


func _back(n: NPC, text: String) -> void :
	main.hud.show_dialog(n.npc_name, text, [["Başka bir şey", func(): open(n)], ["Kapat", func(): _close(n)]])

func _ask_mood(n: NPC) -> void :
	var r: = record(n)
	var m: = int(r["moral"])
	var pk: = persona(n)
	var t: String
	if m >= 80:
		t = {"sakaci": "Abi süperim! Bugün bana bir Çakal göster, gülerek yatırırım.", "sert": "İyiyim. Hazırım.", "sessiz": "...İyiyim abi. Gerçekten iyiyim.", 
			"hesapci": "Kasa dolu, mahalle bizim. Daha ne isteyeyim?", "asik": "Abi o bana gülümsedi bugün. Dünya benim!", "futbolcu": "Formdayım abi, maçın adamı olurum bugün."}[pk]
	elif m >= 55:
		t = ["Fena değilim abi, seninle olunca iyi.", "Her şey yolunda. Bir çay olsa tadından yenmez.", "İyiyim. Mahalle sakin, biz de sakiniz."].pick_random()
	elif m >= 30:
		t = ["Biraz yorgunum abi. Kavgalar bitmiyor.", "Eh işte. Annemle aram iyi değil bu ara.", "Bilmiyorum abi, bir şeyler eksik gibi."].pick_random()
	else:
		t = ["Abi açık konuşayım, moralim yerlerde. %s" % ("Cebimde para yok, eve ekmek alamadım." if int(r["para"]) < 20 else "Geçen kavgada çok dayak yedim."), 
			"Bazen bırakıp gitmek istiyorum abi. Ama seni yalnız bırakmam."].pick_random()
	if int(r["dov"]) >= 5:
		t += "\n\n(%d rakip indirdi; kendine güveni yerinde.)" % int(r["dov"])
	_back(n, t + "\n\nMoral: %s (%d/100)" % [moral_text(m), m])

func _ask_money(n: NPC) -> void :
	var r: = record(n)
	var para: = int(r["para"])
	var pk: = persona(n)
	var t: String
	if para >= 100:
		t = "Durumum iyi abi, %d lira var cebimde. %s" % [para, "Faize de vermedim, hepsi duruyor." if pk == "hesapci" else "Lazım olursa söyle."]
	elif para >= 40:
		t = "%d lira kadar var abi. Sigara, çay, dolmuş... Yetiyor işte." % para
	elif para >= 15:
		t = "Az kaldı abi, %d lira. Hafta sonunu zor çıkarırım." % para
	else:
		t = ["Cebimde %d lira var abi. Utanıyorum söylemeye." % para, "Sıfırı tükettim abi. Annemden istemeye yüzüm yok."].pick_random()
	_back(n, t)

func _give_money(n: NPC, amount: int) -> void :
	if not Game.spend(amount, "Harçlık: " + n.npc_name):
		_back(n, "Abi senin de cebin boş, dert etme. Olunca verirsin.")
		return
	var r: = record(n)
	r["para"] = int(r["para"]) + amount
	var up: = 18 if persona(n) == "hesapci" else (8 if int(r["para"]) > 150 else 12)
	change_moral(n, up)
	_back(n, ["Eksik olma abi! Bunu unutmam.", "Sağ ol abi, annemin ilaç parası çıktı.", "Abi sen adamsın. Ödeşiriz.", "Bu parayla Çakallara meydan okurum!"].pick_random() + "\n\n(Moral +%d · Cebinde: %d ₺)" % [up, int(r["para"])])

func _treat(n: NPC) -> void :
	if not Game.spend(10, "Çay: " + n.npc_name):
		_back(n, "Çay benden olsun abi bugün.")
		return
	change_moral(n, 6)
	n.health = minf(100.0, n.health + 8.0)
	_back(n, ["Ohh, çay gibisi yok abi.", "Necati'nin çayı başka, sağ ol.", "Demli olmuş, tam kıvamında."].pick_random() + "\n\n(Moral +6)")

func _give_knife(n: NPC) -> void :
	if not Game.has_item("bicak"):
		return
	Game.remove_item("bicak")
	if Game.equipped == "bicak" and not Game.has_item("bicak"):
		Game.equip("")
	n.set_meta("w0", n.weapon)
	n.weapon = "bicak"
	n.model.set_weapon("bicak")
	record(n)["caki"] = true
	change_moral(n, 8)
	_back(n, "Abi bu çakı bende emanet. Sırtını bana dayayabilirsin.\n\n(Artık çakıyla dövüşüyor · Moral +8)")

func _talk_menu(n: NPC) -> void :
	main.hud.show_dialog(n.npc_name, "Ne konuşalım?", [
		["Laflayalım (sohbet)", func(): _chat(n)], 
		["Nasılsın, moralin nasıl?", func(): _ask_mood(n)], 
		["Paran var mı? Cebin nasıl?", func(): _ask_money(n)], 
		["Kendini anlat", func(): _story(n)], 
		["‹ Geri", func(): open(n)]])

func _give_menu(n: NPC) -> void :
	var ch: Array = [["Harçlık ver (50 ₺)", func(): _give_money(n, 50)], ["Çay ısmarla (10 ₺)", func(): _treat(n)]]
	if n.weapon != "bicak" and Game.has_item("bicak"):
		ch.append(["Çakını ona ver", func(): _give_knife(n)])
	var heal: = _heal_item()
	if n.health < 95.0 and heal != "":
		ch.append(["%s ver (canı dolsun)" % Game.ITEMS[heal]["ad"], func():
			Game.remove_item(heal)
			n.health = 100.0
			change_moral(n, 4)
			_back(n, ["Sağ ol abi, ilaç gibi geldi.", "Eksik olma.", "Şimdi hazırım."].pick_random())])
	ch.append(["‹ Geri", func(): open(n)])
	main.hud.show_dialog(n.npc_name, "Cebinde %d ₺ var, canı %d." % [int(record(n)["para"]), int(n.health)], ch)
