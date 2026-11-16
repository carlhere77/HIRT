class_name HirtiyeSystem
extends Node







var main: Node
var her: IndoorPerson
var mother: IndoorPerson
var _greet_cd: = 0.0
var _msg_t: = 30.0
const NAME: = "Hırtiye"


func _out() -> Vector3:
	return main.world.points.get("hirtiye_out", Vector3(0, 0, -1))


func F(v: Vector3) -> Vector3:
	return Vector3( - v.x, v.y, - v.z) if _out().z > 0.0 else v

func _oyaw(y: float) -> float:
	return y + PI if _out().z > 0.0 else y

func setup(m: Node) -> void :
	main = m
	var P: Dictionary = main.world.points
	if DemoGate.enabled():
		Interactable.create(main, P["hirtiye_door"] + F(Vector3(0, 0, 0.6)) + Vector3(0, 1, 0), 1.7, DemoGate.message("Hırtiye'nin evi"), "demo_full", "Hırtiye'nin evi")
		return
	her = IndoorPerson.new()
	var look: = {"gender": "f", "style": "coat", "top": Color(0.78, 0.36, 0.52), "bottom": Color(0.16, 0.18, 0.3), "hair": "long", 
		"hair_col": Color(0.2, 0.11, 0.06), "skin": Color(0.9, 0.74, 0.6), "build": 0.9, "height": 0.97, "shoes": "sneaker", 
		"shoe_col": Color(0.95, 0.95, 0.95), "accent": Color(0.95, 0.85, 0.6), "nose": 0.85, "age": "genc"}

	var walk_z: float = P["hirtiye_gate"].z + _out().z * 0.5
	her.setup("hirtiye", NAME, look, {
		"bahce": {"pos": P["hirtiye_garden"], "yaw": _oyaw(PI), "pose": "cook"}, 
		"kapi": {"pos": P["hirtiye_door"] + F(Vector3(0.9, 0, -0.2)), "yaw": _oyaw(PI), "pose": "phone"}, 
		"kaldirim": {"pos": P["hirtiye_gate"] + F(Vector3(-1.5, 0, -0.6)), "yaw": _oyaw(PI * 0.5), "pose": "", 
			"route": [P["hirtiye_gate"] + F(Vector3(-1.5, 0, -0.6)), Vector3(-30.0, 0, walk_z), Vector3(-30.0, 0, walk_z)]}, 
		"salon": {"pos": P["hirtiye_in_seat"], "yaw": 0.0, "pose": "sit_hold"}, 
	}, [])
	her.player = main.player
	her.set_meta("owner", self)
	her.mumbles = ["Bu güller bu yıl çok güzel açtı...", "Of, yine ödev var.", "Hırt bugün geçmedi mi buradan?", "Annem çay demlemiştir."]
	main.add_child(her)
	her.interact = Interactable.create(her, Vector3(0, 1.0, 0), 1.6, "Konuş: " + NAME, "indoor", her)
	her.said.connect(_on_said)
	mother = IndoorPerson.new()
	mother.setup("nermin", "Nermin Teyze (Hırtiye'nin annesi)", {"gender": "f", "style": "coat", "top": Color(0.35, 0.3, 0.42), "bottom": Color(0.25, 0.22, 0.28), 
		"hair": "scarf", "accent": Color(0.92, 0.9, 0.85), "skirt": true, "age": "orta", "build": 1.1, "shoes": "dress"}, 
		{"salon": {"pos": P["hirtiye_in_mother"], "yaw": PI * 0.5, "pose": "sit_hold"}}, [[0.0, "salon"]])
	mother.player = main.player
	mother.set_meta("owner", self)
	mother.mumbles = ["Şeker alır mısın oğlum?", "Kızım bir çay daha koy.", "Bu dizi de hiç bitmiyor..."]
	main.add_child(mother)
	mother.interact = Interactable.create(mother, Vector3(0, 1.0, 0), 1.4, "Konuş: Nermin Teyze", "indoor", mother)
	mother.update_schedule(0.0, true)
	mother.said.connect(_on_said)
	Interactable.create(main, P["hirtiye_door"] + F(Vector3(0, 0, 0.6)) + Vector3(0, 1, 0), 1.3, "Hırtiye'nin kapısı", "hirtiye_enter")
	Interactable.create(main, P["hirtiye_in_exit"] + Vector3(0, 1, 0), 1.3, "Kapıdan çık", "hirtiye_exit")
	ensure_flags()
	refresh(true)

func _on_said(who: IndoorPerson, t: String) -> void :
	if main._started and who.global_position.distance_to(main.player.global_position) < 11.0:
		main.hud.show_subtitle(who.display_name, t)

func ensure_flags() -> void :
	if not Game.flags.has("hirt_sevgi"):
		Game.flags["hirt_sevgi"] = 38

func love() -> int:
	return int(Game.flags.get("hirt_sevgi", 38))

func change_love(d: int) -> void :
	var before: = love()
	Game.flags["hirt_sevgi"] = clampi(love() + d, 0, 100)
	# v0.28.1: ilişki değişimini anında göster
	if main != null and main.get("hud") != null and love() != before:
		main.hud.show_notify("%s Hırtiye %+d  —  %s" % ["♥" if d > 0 else "♡", love() - before, love_bar()])

## v0.28.1: ilişki barı (10 kalp kutusu + seviye adı)
func love_bar() -> String:
	var l: = love()
	var n: = int(round(l / 10.0))
	return "[%s%s] %d/100 · %s" % ["♥".repeat(n), "♡".repeat(10 - n), l, _stage_name()]

func _stage_name() -> String:
	var l: = love()
	if Game.flags.get("nisanli", false):
		return "Nişanlı"
	if is_partner():
		return "Sevgili"
	if Game.flags.get("hirt_friend", false):
		return "Arkadaş"
	if l >= 70:
		return "Âşık"
	if l >= 50:
		return "Hoşlanıyor"
	if l >= 30:
		return "Yakın"
	if l >= 15:
		return "Kırgın"
	return "Küs"

func is_partner() -> bool:
	return bool(Game.flags.get("sevgili", false))

func love_text() -> String:
	var l: = love()
	if is_partner():
		return "Sevgilin (%d)" % l
	if l >= 70:
		return "Sana deli gibi âşık (%d)" % l
	if l >= 50:
		return "Senden çok hoşlanıyor (%d)" % l
	if l >= 30:
		return "Gizlice seni seviyor (%d)" % l
	return "Sana kırgın (%d)" % l


func _schedule() -> Array:
	if Game.flags.get("hirt_visit", false):
		return [[0.0, "salon"]]
	return [[0.0, "away"], [8.5, "bahce"], [11.5, "kaldirim"], [13.0, "away"], [17.0, "kapi"], [20.5, "bahce"], [22.0, "away"]]

func refresh(force: bool = false) -> void :
	if DemoGate.enabled():
		return
	her.schedule = _schedule()
	her.update_schedule(Game.day_time, force)

func process(delta: float) -> void :
	if DemoGate.enabled():
		return
	_greet_cd -= delta
	_msg_t -= delta
	if fmod(Time.get_ticks_msec() / 1000.0, 1.0) < delta:
		refresh()

	if her.is_present() and _greet_cd <= 0.0 and main.player.vehicle == null and not main.hud.dialog_open():
		var d: = her.global_position.distance_to(main.player.global_position)
		if d < 9.0 and d > 2.5 and int(Game.flags.get("hirt_greet_day", -1)) != Game.day:
			Game.flags["hirt_greet_day"] = Game.day
			_greet_cd = 30.0
			her.face_player(4.0)
			her.say(_greeting(), 3.5)

	if _msg_t <= 0.0:
		_msg_t = randf_range(240.0, 420.0)
		if is_partner() and main._started and int(Game.flags.get("hirt_msg_day", -1)) != Game.day:
			Game.flags["hirt_msg_day"] = Game.day
			main.hud.show_notify("Hırtiye'den mesaj: " + _message())

func on_new_day() -> void :
	if DemoGate.enabled():
		return
	Game.flags["hirt_visit"] = false

	var last: = int(Game.flags.get("hirt_talk_day", Game.day))
	if Game.day - last >= 3:
		change_love(-4 if is_partner() else -2)
	refresh(true)

func _greeting() -> String:
	if Game.wanted > 0:
		return "Hırt! Polis seni arıyormuş, saklan biraz!"
	if Game.health < 50.0:
		return "Aman Allahım, yüzün gözün kan! Gel buraya!"
	if is_partner():
		return ["Aşkım! Gel bir dakika!", "Hırt! Seni bekliyordum!", "Yine mi geç kaldın? Gel hadi."].pick_random()
	if love() >= 55:
		return ["Hırt! ...Şey, merhaba. Bugün buradan geçeceğini biliyordum.", "Hırt, bir dakika gelsene!"].pick_random()
	return ["Merhaba Hırt...", "İyi günler. ...Hırt, değil mi?"].pick_random()

func _message() -> String:
	if Game.wanted > 0:
		return "\"Polis arabaları mahallede dönüyor. Lütfen dikkat et. ❤\""
	return ["\"Annem dolma yaptı, sana da ayırdım ❤\"", "\"Bugün terzide seni düşündüm, iğneyi parmağıma batırdım :(\"", 
		"\"Akşam bahçede çay içelim mi?\"", "\"Kavga etme ne olur. Seni hastanede görmek istemiyorum.\"", "\"İyi geceler hırtım ❤\""].pick_random()


func talk(pid: String) -> void :
	if DemoGate.enabled():
		main.hud.show_notify(DemoGate.message("Hırtiye"))
		return
	if pid == "nermin":
		_mother()
		return
	her.face_player(6.0)
	var first: bool = int(Game.flags.get("hirt_talk_day", -1)) != Game.day
	var text: = _opening() + "\n\n" + love_bar()
	var ch: Array = []
	ch.append(["Sohbet et (konu seç)", func():
		if first:
			change_love(2)
		Game.flags["hirt_talk_day"] = Game.day
		_topics()])
	ch.append(["Laflamak", func():
		main.hud.show_dialog(NAME, _chat_line(), [["...", func(): talk("hirtiye")]])])
	if int(Game.flags.get("hirt_compl_day", -1)) != Game.day:
		ch.append(["İltifat et", func(): _compliment()])
	var gifts: Array = []
	for id in ["cicek", "cikolata", "kolye", "buket", "parfum", "bilezik", "kolonya", "orkide", "kol_saati", "saksi"]:
		if Game.has_item(id):
			gifts.append(id)
	if Game.has_item("yuzuk") and Game.flags.get("sevgili", false) and not Game.flags.get("nisanli", false):
		ch.append(["Diz çök, yüzüğü çıkar: \"Benimle evlenir misin?\"", func(): _propose()])
	if not gifts.is_empty() and int(Game.flags.get("hirt_gift_day", -1)) != Game.day:
		for id in gifts:
			ch.append(["Hediye ver: " + Game.ITEMS[id]["ad"], func(): _gift(id)])
	if Game.health < 70.0 and int(Game.flags.get("hirt_heal_day", -1)) != Game.day and love() >= 45:
		ch.append(["\"Biraz hırpalandım...\"", func():
			Game.flags["hirt_heal_day"] = Game.day
			Game.health = minf(100.0, Game.health + 45.0)
			change_love(1)
			main.hud.show_dialog(NAME, "Otur şuraya. ...Kıpırdama! Oksijenli su biraz yakar. Tamam, bitti. Bir daha bu hâlde gelirsen seninle konuşmam! (Şaka, konuşurum.)\n\n(+45 can)", [])])
	var hour: = Game.day_time
	if love() >= 45 and hour >= 10.0 and hour < 21.0 and int(Game.flags.get("hirt_date_day", -1)) != Game.day:
		ch.append(["\"Biraz yürüyelim mi? Parka, çay bahçesine...\"", func(): _date()])
	if love() >= 55 and hour >= 14.0 and hour < 21.5 and not Game.flags.get("hirt_visit", false):
		ch.append(["\"Annene bir hoş geldin diyeyim mi?\" (eve misafir ol)", func(): visit_home(true)])
	if not is_partner() and love() >= 70 and not Game.flags.get("hirt_friend", false):
		ch.append(["\"Hırtiye... Ben seninle ciddiyim. Sevgilim olur musun?\"", func(): _ask_out()])
	if not is_partner() and love() >= 60 and not Game.flags.get("hirt_friend", false):
		ch.append(["\"Biz iyi arkadaş kalalım.\"", func(): _friendzone()])
	if is_partner():
		ch.append(["\"Seni özledim.\"", func():
			if first:
				change_love(2)
			Game.flags["hirt_talk_day"] = Game.day
			main.hud.show_dialog(NAME, ["Ben de seni... Hem de çok. Bir gün bu mahalleden gideriz, değil mi? Deniz kenarına...", 
				"Annem senin için \"delikanlı ama başı belada\" diyor. Ben sadece \"delikanlı\" kısmını duyuyorum.", 
				"Sustur şu telefonu, Cemil yine arıyor. Beş dakika benimle ol."].pick_random(), [])])
		ch.append(["\"Ayrılalım.\"", func(): _break_up()])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(NAME, text, ch)

func _opening() -> String:
	if int(Game.flags.get("last_hosp_day", -10)) >= Game.day - 1:
		return "Hastaneye kaldırıldığını duydum... Bütün gece uyuyamadım. Bir daha olmasın, söz ver bana!"
	if Game.wanted > 0:
		return "Hırt, sokakta polis arabaları dolaşıyor. Senin için mi? Ne yaptın yine?"
	if Game.flags.get("hakim", false) and is_partner():
		return "Mahallenin hâkimi... Herkes senden korkuyor. Ama ben senin, çay demlerken şeker kavanozunu deviren hâlini biliyorum."
	if is_partner():
		return ["Aşkım! Bugün nasıl geçti?", "Geldin mi? Ben de tam seni düşünüyordum.", "Gözlerin yorgun... Yine Cemil'le mi uğraştın?"].pick_random()
	var l: = love()
	if l >= 70:
		return "Hırt... *yanakları kızarıyor* Her gün buradan geçmeni bekliyorum, biliyor musun?"
	if l >= 50:
		return "Merhaba Hırt. Annem senin için börek yaptı... Yani, misafir gelir diye yaptı. Sen gelirsin diye değil. Yani..."
	if l >= 30:
		return "Ah, merhaba! Ben de tam... çiçekleri suluyordum. Nasılsın?"
	return "Ne istiyorsun Hırt? Geçen gün beni görmezden geldin."

func _chat_line() -> String:
	var lines: = ["Açıköğretimde çocuk gelişimi okuyorum. Bir gün kendi kreşimi açacağım; adı \"Minik Adımlar\" olacak.", 
		"Öğleden sonraları Nazife Hanım'ın terzisinde çalışıyorum. Geçen hafta bir gelinlik diktik, öyle güzel oldu ki...", 
		"Babam ben küçükken gitti. Annemle ikimiz kaldık. Sanayi'nin gürültüsüne alıştım artık, horultu gibi geliyor.", 
		"Sen küçükken de böyleydin. Parkta herkesle kavga ederdin ama benim düşen dondurmamı sen almıştın, hatırlıyor musun?", 
		"Usta Kemal her sabah 'kızım bu gürültü için kusura bakma' diyor. Hiç bakmıyorum ki.", 
		"Mahallenin kızları sana 'Hırt' diyor. Ben senin adını biliyorum ama... söylemem, sır olsun."]
	if main.crew_size() > 0:
		lines.append("Arkandaki çocuklar kim? Ekibin mi? ...Bana öyle bakmasınlar ama.")
	if Game.owns_car:
		lines.append("Arabanla bir gün beni sahile götürür müsün? Annemden izin alırım, söz.")
	if Game.guns_unlocked() and Game.GUNS.any( func(g): return Game.has_item(g)):
		lines.append("Belindeki şey... Silah mı o? Hırt, ne olur dikkat et. Ben seni kaybetmek istemiyorum.")
	return lines.pick_random()

# ------------------------------------------------------------------ v0.28.1: konu konu kapsamlı sohbet
## her konu günde bir kez; cevabın onun gönlünü kazandırır ya da kırar
const TOPICS: = {
	"hayal": ["Hayallerini sor", "Kreşimi açınca duvarlarını kendim boyayacağım. Bir köşeye de kitaplık... Sence saçma mı? Mahallede kimse bu işi ciddiye almıyor.", [
		["\"Saçma değil. Açtığın gün ilk tabelayı ben asarım.\"", 5, "Gerçekten mi? *gözleri parlıyor* O zaman tabela senden, boya benden. Anlaştık!"],
		["\"Kreşten para çıkmaz ki, terzide kal.\"", -4, "Hep böylesiniz... Para para para. Ben çocuklar için istiyorum, para için değil."],
		["\"Adını Minik Adımlar koyacaktın, değil mi? Unutmadım.\"", 6, "Hatırlıyorsun! Kimse hatırlamaz benim lafımı... Sen hatırlıyorsun."]]],
	"anne": ["Annesini sor", "Annem bel fıtığından şikâyetçi ama yine de her sabah beşte kalkıp ekmek yapıyor. Ben yardım edeyim diyorum, \"sen dersine bak\" diyor.", [
		["\"Nermin teyzeyi bir doktora götürelim, ben ayarlarım.\"", 5, "Sen mi? ...Hırt, sen bazen beni şaşırtıyorsun. Annem duysa ağlar. Sağ ol."],
		["\"Anneler hep böyle, alışır.\"", -2, "Alışmak mı? Her gün inleyerek kalkıyor... Neyse, boş ver."],
		["\"Ekmeğini bir gün ben de yemek isterim.\"", 3, "*gülüyor* Kahvaltıya gel o zaman. Ama önce annemin gözüne girmen lazım, o kolay değil!"]]],
	"mahalle": ["Mahalleyi konuş", "Eskiden akşamları kapı önünde otururduk, çocuklar top oynardı. Şimdi Çakallar yüzünden annem beni dokuzdan sonra dışarı çıkarmıyor.", [
		["\"Söz veriyorum, o günler geri gelecek. Sokaklar yine sizin olacak.\"", 4, "Bunu dedenin sesiyle söyledin... Hırt Hasan da hep böyle derdi. İnanmak istiyorum."],
		["\"Ben Çakalları hallederim, sen merak etme.\"", 1, "\"Hallederim\"... Bu kelimeden korkuyorum Hırt. Halledeyim derken sana bir şey olursa?"],
		["\"Herkes kendi derdine baksın, bana ne.\"", -5, "Sana ne mi? Burası senin de mahallen! Deden duysa..."]]],
	"savas": ["Dertleş: çete savaşı", "Dün gece silah sesleri geldi. Annem pencereden çekti beni. Hırt... sen o işlerin içinde misin? Bana doğruyu söyle.", [
		["\"Doğruyu söyleyeyim: evet. Ama dedemin ocağı için.\"", 3, "*uzun süre susuyor* ...En azından yalan söylemedin. Kendine dikkat et, olur mu? Her gece mesaj at."],
		["\"Hayır, ben sadece çay ocağını işletiyorum.\"", -3, "Hırt, belindeki şeyi görmeyecek kadar saf değilim. Yalan söyleme bana."],
		["\"Bu konuyu konuşmayalım.\"", 0, "Peki... Ama bir gün konuşacağız. Kaçamazsın."]]],
	"anilar": ["Çocukluk anılarını aç", "Hatırlıyor musun, on yaşındayken parktaki dut ağacına çıkmıştın, inemedin. Ben de itfaiyeyi aramıştım! Bütün mahalle seyretti.", [
		["\"Hatırlamaz olur muyum, beni kurtaran kahramansın.\"", 4, "*kahkaha atıyor* Kahraman! Sonra iki hafta benimle konuşmamıştın ama, utancından."],
		["\"O ben değildim, yanlış hatırlıyorsun.\"", -1, "Tabii tabii... Fotoğrafı bile var, annemde duruyor. Göstereyim mi?"],
		["\"Dut yine olgunlaşınca beraber çıkalım mı?\"", 5, "Ağaca mı? Bu yaşta? ...Olur. Ama bu sefer itfaiyeyi sen ararsın!"]]],
	"gelecek": ["Geleceği konuş", "Bazen düşünüyorum... On yıl sonra nerede olacağız? Sen yine bu çay ocağında mısın, ben kreşte mi?", [
		["\"Ben nerede olursam ol, yanımda sen olacaksın.\"", 6, "*yanakları kızarıyor* Böyle şeyleri birden söyleme! ...Ama söyle. Arada bir söyle."],
		["\"Bilmiyorum, belki hapiste.\"", -4, "Şaka bile olsa söyleme bunu. Bir daha duymayayım."],
		["\"Deniz kenarında bir ev, bahçesinde güller.\"", 4, "Güller mi? Benim güllerim gibi mi? ...Hırt, sen beni dinliyormuşsun."]]],
}

func _topics() -> void:
	var ch: Array = []
	for id in TOPICS:
		var t: Array = TOPICS[id]
		if int(Game.flags.get("hirt_topic_" + id, -1)) == Game.day:
			continue
		if id == "savas" and int(Game.flags.get("m_stage", 0)) < 3:
			continue
		ch.append([str(t[0]), func(): _topic(id)])
	if ch.is_empty():
		main.hud.show_dialog(NAME, "Bugün her şeyi konuştuk galiba... Yarın yine gel, sana anlatacak yeni şeylerim olur. " + love_bar(), [["Tamam.", func(): talk("hirtiye")]])
		return
	ch.append(["Geri", func(): talk("hirtiye")])
	main.hud.show_dialog(NAME, "Neyi konuşalım? " + love_bar(), ch)

func _topic(id: String) -> void:
	var t: Array = TOPICS[id]
	Game.flags["hirt_topic_" + id] = Game.day
	var ch: Array = []
	for r in t[2]:
		var reply: Array = r
		ch.append([str(reply[0]), func():
			change_love(int(reply[1]))
			main.hud.show_dialog(NAME, str(reply[2]) + "\n\n" + love_bar(), [["Başka bir şey konuşalım", func(): _topics()], ["Kapat", Callable()]])])
	main.hud.show_dialog(NAME, str(t[1]), ch)

func _compliment() -> void :
	main.hud.show_dialog(NAME, "(Ne diyeceksin?)", [
		["\"Bugün çok güzel görünüyorsun.\"", func(): _compl_result(3, "*gülümsüyor* Sadece bugün mü? ...Şaka şaka. Teşekkür ederim.")], 
		["\"Senin güllerin bütün mahalleden güzel kokuyor.\"", func(): _compl_result(4, "Onlara her sabah türkü söylüyorum, ondan. Sana da söylerim istersen... Yok, utanırım.")], 
		["\"Gülüşün... neyse, boş ver.\"", func(): _compl_result(5 if love() >= 40 else 1, "Gülüşüm ne? Söylesene! ...Hırt! Kızardım şimdi.")], 
		["\"Sen de bayağı tombullaşmışsın ha.\"", func(): _compl_result(-8, "NE?! Sen... Sen tam bir HIRTSIN! Git buradan!")]])

func _compl_result(d: int, t: String) -> void :
	Game.flags["hirt_compl_day"] = Game.day
	change_love(d)
	main.hud.show_dialog(NAME, t, [])

func _gift(id: String) -> void :
	Game.remove_item(id)
	Game.flags["hirt_gift_day"] = Game.day
	change_love({"cicek": 7, "cikolata": 5, "kolye": 15, "buket": 9, "parfum": 12, "bilezik": 18, "kolonya": 3, "orkide": 10, "kol_saati": 8, "saksi": 4}.get(id, 5))
	var t: = "Gül mü?! Kırmızı gül... *koklar* Bunu kurutup defterimin arasına koyacağım." if id == "cicek" else "Fındıklı çikolata! En sevdiğim! Nereden bildin? ...Yarısını sana ayırıyorum ama, al."
	match id:
		"buket": t = "Bu kadar çiçek benim için mi? Çiçekçi olduğumu unuttun galiba... Ama başkasından çiçek almak çok güzelmiş. *kokluyor*"
		"parfum": t = "Parfüm! *bileğine sıkar* Mmm... Bunu sürünce aklına ben geleceğim, ona göre."
		"bilezik": t = "Bilezik mi?! Hırt, annem görse 'kız istemeye mi geliyor bu' der. *koluna takar* ...Çok yakıştı ama, değil mi?"
		"kolonya": t = "Limon kolonyası! Bayram gibi oldu. *ellerine döker* Ama bu sefer sen de koklayacaksın, gel."
		"orkide": t = "Orkide... Bunu yaşatmak zordur, bilirsin. Ama ben bakarım, merak etme. Her baktığımda seni hatırlarım."
		"saksi": t = "Saksıda menekşe! Kesme çiçek üç günde solar ama bu yaşar. Pencerenin önüne koyacağım, her sabah sularken seni düşüneceğim."
		"kol_saati": t = "Saat mi? Ne yani, randevulara geç kalıyorum demek istiyorsun? ...Şaka şaka, çok güzel. Hep takacağım."
	if id == "kolye":
		t = "Bu... altın mı?! Hırt, sen deli misin? ...Tak bakalım boynuma. *aynaya bakar* Ölene kadar çıkarmayacağım. Ama annem sorarsa pazardan aldım, tamam mı?"
	main.hud.show_dialog(NAME, t, [])


func _propose() -> void :
	if love() < 80:
		main.hud.show_dialog(NAME, "Hırt... Kalk yerden, herkes bakıyor! Bu çok erken. Önce annemin gönlünü kazan, sonra konuşuruz. Yüzüğü de sakla, kaybetme sakın!", [])
		return
	Game.remove_item("yuzuk")
	Game.flags["nisanli"] = true
	change_love(20)
	Game.change_rep(5, 0)
	main.hud.show_dialog(NAME, "...Evet. EVET! Ağlamıyorum, gözüme bir şey kaçtı. Annem bayılacak... Seninkiler de! Söz kesmeye Cuma akşamı gelin. Ve bir daha beni bekletirsen yüzüğü kafana atarım, haberin olsun.\n\n(Hırtiye ile nişanlandın.)", [["Seni seviyorum, Hırtiye.", Callable()]])

func _date() -> void :
	Game.flags["hirt_date_day"] = Game.day
	Game.day_time = fmod(Game.day_time + 1.5, 24.0)
	change_love(8)
	Game.stamina = 100.0
	Game.stamina_changed.emit(100.0)
	var places: = [
		"Parkta yürüdünüz. Bir simitçiden iki simit aldın, martılara attınız. Hırtiye bir martı ekmeğini kapınca kahkahayla güldü; sen de güldün, kavgaları, Çakalları unuttun.", 
		"Çay bahçesine oturdunuz. İki çay, bir tavla... Hırtiye seni üç kere mars etti. \"Mahallenin hâkimi olabilirsin ama tavlada benim yanıma yaklaşamazsın\" dedi.", 
		"Yokuşun başına çıkıp şehrin ışıklarına baktınız. Hırtiye başını omzuna koydu, bir süre hiç konuşmadınız. Gerek yoktu."]
	main.hud.show_dialog(NAME + " ile yürüyüş", places.pick_random() + "\n\n(1,5 saat geçti. Dayanıklılık doldu.)", [])

func _ask_out() -> void :
	Game.flags["sevgili"] = true
	change_love(10)
	Game.change_rep(2, 0)
	main.hud.show_dialog(NAME, "...Hırt. Bunu kaç yıldır bekliyorum biliyor musun? Evet. EVET! *boynuna sarılıyor*\n\nAma bir şartım var: ne yaparsan yap, her akşam bana \"iyi geceler\" diyeceksin. Ve annem öğrenene kadar kimseye söylemiyoruz! ...Tamam, kardeşine söyleyebilirsin.\n\n(Hırtiye artık sevgilin.)", [])

func _friendzone() -> void :
	Game.flags["hirt_friend"] = true
	change_love(-15)
	main.hud.show_dialog(NAME, "...Arkadaş. Tabii. Haklısın, ben de öyle düşünüyordum zaten. *gözleri doluyor ama gülümsüyor*\n\nBen... içeri gireyim. Annem çağırıyor galiba.", [])

func _break_up() -> void :
	main.hud.show_dialog(NAME, "Ne?! Neden? Bir şey mi yaptım?", [
		["\"Bu hayat sana göre değil. Benim yüzümden zarar görmeni istemiyorum.\"", func():
			Game.flags["sevgili"] = false
			Game.flags["hirt_friend"] = true
			change_love(-20)
			main.hud.show_dialog(NAME, "Bunu bana sormadan mı karar verdin? ...Peki. Ama bil ki kapım hep açık. Hep.", [])], 
		["\"Şaka yaptım, gel buraya.\"", func():
			change_love(-2)
			main.hud.show_dialog(NAME, "Kalbim durdu Hırt! Bir daha böyle şaka yaparsan seni Usta Kemal'in krikosuyla döverim!", [])]])

func _mother() -> void :
	mother.face_player(4.0)
	var t: = "Hoş geldin evladım. Otur otur, çayını tazeleyeyim. Kızım seni çok anlatıyor... Yani, mahalleyi anlatıyor, sen de mahallede oturuyorsun ya."
	if is_partner():
		t = "Bak oğlum, ben kör değilim. Kızımın gözleri seni görünce parlıyor. Ona iyi bak. Başını belaya sokma, onu da üzme. Yoksa bu evin kapısı sana kapanır."
	elif Game.wanted > 0:
		t = "Kapının önünden polis geçti az önce. Senin peşindeyse burada duramazsın evladım, kızımın adı çıkar."
	main.hud.show_dialog("Nermin Teyze", t, [])


func visit_home(invited: bool = false) -> void :
	if DemoGate.enabled():
		main.hud.show_notify(DemoGate.message("Hırtiye'nin evi"))
		return
	if not invited and not Game.flags.get("hirt_visit", false):
		if love() >= 55 and her.is_present():
			main.hud.show_notify("Önce Hırtiye'yle konuş — davet ederse girersin.")
		else:
			main.hud.show_dialog("Kapı", "Zile bastın. İçeriden Nermin Teyze'nin sesi: \"Kim o? ...Kızım evde değil evladım.\"", [])
		return
	if _door_busy:
		return
	_door_busy = true
	Game.flags["hirt_visit"] = true
	if Game.equipped != "":
		Game.equip("")
	# v0.30.0: dış kapı açılır, içeri girilir, içerideki kapı arkadan kapanır
	Sfx.play("door", -6.0)
	var dout = main.world.get_meta("hirtiye_door_out", null)
	var tw: = PlacesBuilder.swing_door(main, dout, true, 0.3)
	if tw:
		await tw.finished
	refresh(true)
	main.player.teleport(main.world.points["hirtiye_in_spawn"], PI)
	_door_after(dout, main.world.get_meta("hirtiye_door_in", null))
	main.cam.snap_behind(0.0)
	change_love(5)
	Game.day_time = fmod(Game.day_time + 0.5, 24.0)
	main.hud.show_dialog(NAME, "Gel, ayakkabılarını çıkar. Anne, Hırt geldi! ...Otur şuraya, çay getiriyorum. Lokum da var, gül lokumu.", [])

var _door_busy: = false

## Geçilen kapı anında kapanır; varılan taraftaki kapı açık görünür ve arkadan yavaşça kapanır.
func _door_after(passed, arrived) -> void:
	if passed != null and is_instance_valid(passed):
		passed.rotation.y = float(passed.get_meta("closed_yaw", 0.0))
	if arrived != null and is_instance_valid(arrived):
		arrived.rotation.y = float(arrived.get_meta("closed_yaw", 0.0)) - 1.55 * float(arrived.get_meta("open_sign", 1.0))
		await main.get_tree().create_timer(0.35, true).timeout
		var tw: = PlacesBuilder.swing_door(main, arrived, false, 0.45)
		if tw:
			Sfx.play("door", -12.0, 0.9)
			await tw.finished
	_door_busy = false

func leave_home() -> void :
	if DemoGate.enabled():
		return
	if _door_busy:
		return
	_door_busy = true
	# v0.30.0: kapı açılır, kapıdan çıkılır; dışarıda kapı arkadan kapanır
	Sfx.play("door", -6.0)
	var din = main.world.get_meta("hirtiye_door_in", null)
	var tw: = PlacesBuilder.swing_door(main, din, true, 0.3)
	if tw:
		await tw.finished
	Game.flags["hirt_visit"] = false
	refresh(true)
	main.player.teleport(main.world.points["hirtiye_door"] + F(Vector3(0, 0, -0.4)) + Vector3(0, 0.2, 0), _oyaw(PI))
	_door_after(din, main.world.get_meta("hirtiye_door_out", null))
	main.cam.snap_behind(_oyaw(PI))
	if is_partner():
		main.hud.show_notify("Hırtiye kapıda el sallıyor.")
