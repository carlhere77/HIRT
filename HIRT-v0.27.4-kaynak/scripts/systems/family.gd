class_name Family
extends Node





var main: Node
var people: Dictionary = {}
const O: = InteriorBuilder.HOME_O
const KIRA_PAY: = 300
const KIRA_TOPLAM: = 1250
const FIRST_DUE: = 4
var _t: = 0.0

const SPOTS: = {
	"baba": {
		"kahvalti": {"pos": Vector3(4.2, 0, -1.72), "yaw": PI, "pose": "sit"}, 
		"salon": {"pos": Vector3(-5.9, 0, -2.6), "yaw": PI * 0.5, "pose": "sit_hold"}, 
	}, 
	"anne": {
		"mutfak": {"pos": Vector3(3.85, 0, -4.05), "yaw": PI, "pose": "cook"}, 
		"salon": {"pos": Vector3(-3.6, 0, -4.4), "yaw": 0.0, "pose": "sit_hold"}, 
		"kahvalti": {"pos": Vector3(2.88, 0, -2.45), "yaw": PI * 0.5, "pose": "sit"}, 
	}, 
	"kardes": {
		"kahvalti": {"pos": Vector3(3.0, 0, -1.72), "yaw": PI, "pose": "sit"}, 
		"oda": {"pos": Vector3(0.9, 0, 2.3), "yaw": PI * 0.5, "pose": "sit_hold"}, 
		"hali": {"pos": Vector3(-3.0, 0, -1.3), "yaw": PI * 0.5, "pose": "floor"}, 
	}, 
	"bekir": {
		"kapi": {"pos": Vector3(4.6, 0, 0.2), "yaw": - PI * 0.5, "pose": ""}, 
		"salon": {"pos": Vector3(-5.9, 0, -0.85), "yaw": PI * 0.5, "pose": "sit"}, 
	}, 
}
const FAREWELL: = {"baba": "Ben dolmuşa çıkıyorum. Akşam görüşürüz, başını belaya sokma!", "anne": "Ben yatıyorum, sen de geç kalma yavrum.", 
	"kardes": "Okula gidiyorum abi! Akşam maç var, unutma!", "bekir": "Ben gidiyorum ama yine gelirim, haberiniz olsun."}
const NAMES: = {"baba": "Babam (Rıfat)", "anne": "Annem (Sevim)", "kardes": "Kardeşim Efe", "bekir": "Ev Sahibi Hacı Bekir"}

func setup(m: Node) -> void :
	main = m
	var looks: = {
		"baba": {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.42, 0.45, 0.5), "bottom": Color(0.22, 0.22, 0.25), 
			"hair": "short", "hair_col": Color(0.3, 0.28, 0.26), "beard": false, "stubble": true, "build": 1.2, "shoes": "dress", 
			"skin": Color(0.8, 0.62, 0.47), "nose": 1.25, "mole": true}, 
		"anne": {"gender": "f", "age": "orta", "style": "coat", "top": Color(0.45, 0.25, 0.35), "bottom": Color(0.25, 0.22, 0.3), 
			"hair": "scarf", "accent": Color(0.85, 0.8, 0.72), "skirt": true, "build": 1.1, "shoes": "dress", "skin": Color(0.86, 0.68, 0.53), 
			"apron": true}, 
		"kardes": {"gender": "m", "age": "genc", "style": "shirt", "top": Color(0.2, 0.45, 0.85), "bottom": Color(0.12, 0.14, 0.25), 
			"hair": "short", "hair_col": Color(0.1, 0.07, 0.05), "height": 0.66, "build": 0.85, "child": true, "skinny": true, 
			"shoe_col": Color(0.9, 0.2, 0.2), "skin": Color(0.86, 0.68, 0.53), "nose": 0.85}, 
		"bekir": {"gender": "m", "age": "yasli", "style": "coat", "top": Color(0.28, 0.25, 0.22), "bottom": Color(0.22, 0.2, 0.18), 
			"hair": "kasket", "accent": Color(0.2, 0.18, 0.16), "beard": true, "hair_col": Color(0.75, 0.75, 0.73), "build": 1.25, "shoes": "dress"}, 
	}
	var lay: Dictionary = InteriorBuilder.home_layout().get("family", {}) if ResourceLoader.exists(InteriorBuilder.HOME_GLB) else {}
	for pid in ["baba", "anne", "kardes", "bekir"]:
		var sp: Dictionary = {}
		for k in SPOTS[pid]:
			var d: Dictionary = (SPOTS[pid][k] as Dictionary).duplicate()
			# v0.72.0: Blender evinde oturma/durma noktaları yerleşim dosyasından ([x, z, yaw])
			if lay.has(pid) and (lay[pid] as Dictionary).has(k):
				var v: Array = lay[pid][k]
				d["pos"] = Vector3(v[0], 0, v[1])
				d["yaw"] = float(v[2])
			d["pos"] = O + d["pos"]
			sp[k] = d
		var p: = IndoorPerson.new()
		p.setup(pid, NAMES[pid], looks[pid], sp, [])
		p.player = main.player
		p.mumbles = _mumbles(pid)
		main.add_child(p)
		p.interact = Interactable.create(p, Vector3(0, 0.9, 0), 1.4, "Konuş: " + NAMES[pid], "indoor", p)
		p.said.connect( func(who, t):
			if main._started and who.global_position.distance_to(main.player.global_position) < 10.0:
				main.hud.show_subtitle(who.display_name, t))
		people[pid] = p
	ensure_flags()
	refresh(true)

func ensure_flags() -> void :
	if not Game.flags.has("aile"):
		Game.flags["aile"] = 60
	if not Game.flags.has("kira_due"):
		Game.flags["kira_due"] = FIRST_DUE
	if not Game.flags.has("kira_paid"):
		Game.flags["kira_paid"] = 0
	if not Game.flags.has("kira_debt"):
		Game.flags["kira_debt"] = 0

func aile() -> int:
	return int(Game.flags.get("aile", 60))

func change_aile(d: int) -> void :
	Game.flags["aile"] = clampi(aile() + d, 0, 100)

func aile_text() -> String:
	var a: = aile()
	if a >= 80: return "Seninle gurur duyuyorlar"
	if a >= 60: return "Huzurlu"
	if a >= 40: return "Endişeli"
	if a >= 20: return "Kırgın"
	return "Küs"


func kira_owed() -> int:
	return maxi(0, KIRA_PAY + int(Game.flags.get("kira_debt", 0)) - int(Game.flags.get("kira_paid", 0)))

func days_to_rent() -> int:
	return int(Game.flags.get("kira_due", FIRST_DUE)) - Game.day

func weekend() -> bool:
	return Game.day % 7 in [6, 0]

func landlord_waiting() -> bool:
	return int(Game.flags.get("kira_debt", 0)) > 0 and int(Game.flags.get("bekir_grace", -1)) < Game.day


func _schedule(pid: String) -> Array:
	var we: = weekend()
	match pid:
		"baba":
			if we:
				return [[0.0, "away"], [8.5, "kahvalti"], [10.0, "salon"], [13.0, "away"], [16.0, "salon"], [23.5, "away"]]
			return [[0.0, "away"], [7.0, "kahvalti"], [_leave_hour(8.25), "away"], [18.5, "salon"], [23.5, "away"]]
		"anne":
			return [[0.0, "away"], [6.8, "mutfak"], [7.6, "kahvalti"], [8.6, "mutfak"], [11.0, "salon"], [16.5, "mutfak"], [19.5, "salon"], [23.5, "away"]]
		"kardes":
			if we:
				return [[0.0, "away"], [8.6, "kahvalti"], [9.6, "hali"], [13.0, "oda"], [16.0, "hali"], [22.0, "away"]]
			return [[0.0, "away"], [7.3, "kahvalti"], [_leave_hour(8.2), "away"], [15.5, "oda"], [19.0, "hali"], [22.0, "away"]]
		"bekir":
			if landlord_waiting():
				return [[0.0, "away"], [10.0, "salon"], [20.0, "away"]]
			return [[0.0, "away"]]
	return [[0.0, "away"]]


const WAKE_STAY_SEC: = 90.0
func on_wake() -> void :
	Game.flags["aile_uyanis"] = [Game.day, Game.day_time]
	refresh(true)

func _leave_hour(normal: float) -> float:
	var w: Array = Game.flags.get("aile_uyanis", [])
	if w.size() == 2 and int(w[0]) == Game.day:
		var stay_h: float = WAKE_STAY_SEC * 24.0 / Settings.day_length_sec()
		return maxf(normal, float(w[1]) + stay_h)
	return normal

func refresh(force: bool = false) -> void :
	for pid in people:
		var p: IndoorPerson = people[pid]
		p.schedule = _schedule(pid)
		var next: = p._spot_for(Game.day_time)

		if not force and next == "away" and p.current != "away" and p.current != "" and main._started\
		and p.global_position.distance_to(main.player.global_position) < 14.0:
			if not p.has_meta("leaving"):
				p.set_meta("leaving", true)
				p.say(FAREWELL.get(pid, "Hadi ben çıkıyorum."), 2.5)
				main.get_tree().create_timer(2.6).timeout.connect( func():
					p.remove_meta("leaving")
					p.update_schedule(Game.day_time))
			continue
		p.update_schedule(Game.day_time, force)

func process(delta: float) -> void :
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	refresh()


func on_new_day() -> void :
	ensure_flags()
	if Game.day < int(Game.flags["kira_due"]):
		return
	var owed: = kira_owed()
	if owed <= 0:
		Game.flags["kira_debt"] = 0
		change_aile(5)
		main.hud.show_notify("Kira ödendi. Babanın yüzü gülüyor.")
	else:
		Game.flags["kira_debt"] = owed
		change_aile(-12)
		main.hud.show_notify("Kira günü geçti! %d ₺ eksik kaldı. Ev sahibi Hacı Bekir kapıya dayanacak." % owed)
	Game.flags["kira_paid"] = 0
	Game.flags["kira_due"] = int(Game.flags["kira_due"]) + 7
	refresh(true)

func pay_rent(amount: int) -> bool:
	amount = mini(amount, kira_owed())
	if amount <= 0 or not Game.spend(amount):
		return false
	var debt: = int(Game.flags.get("kira_debt", 0))
	var to_debt: = mini(debt, amount)
	Game.flags["kira_debt"] = debt - to_debt
	Game.flags["kira_paid"] = int(Game.flags.get("kira_paid", 0)) + amount - to_debt
	change_aile(3 + amount / 100)
	Game.change_rep(1, 0)
	if int(Game.flags["kira_debt"]) <= 0 and people.has("bekir"):
		refresh(true)
	return true


func talk(pid: String) -> void :
	var p: IndoorPerson = people.get(pid)
	if p == null:
		return
	p.face_player(5.0)
	match pid:
		"baba": _baba(p)
		"anne": _anne(p)
		"kardes": _kardes(p)
		"bekir": _bekir(p)

func _recent_arrest() -> bool:
	return int(Game.flags.get("last_arrest_day", -10)) >= Game.day - 1

func _rent_line() -> String:
	var dt: = days_to_rent()
	var debt: = int(Game.flags.get("kira_debt", 0))
	if debt > 0:
		return "Hacı Bekir'e %d lira borcumuz var oğlum. Adam her gün kapıda, komşulara rezil olduk." % debt
	if dt <= 0:
		return "Bugün kira günü. %d lira eksik var, ben denkleştiremedim." % kira_owed()
	if dt <= 2:
		return "Kiraya %d gün kaldı. Toplam %d lira; benim maaş yetmiyor, %d lira da senden bekliyorum." % [dt, KIRA_TOPLAM, kira_owed()]
	if kira_owed() == 0:
		return "Bu haftanın kirası tamam, sağ ol oğlum. Allah razı olsun."
	return "Kira günü yaklaşıyor (%d gün). Senin payın %d lira, unutma." % [dt, kira_owed()]

func _baba(p: IndoorPerson) -> void :
	var lines: Array = []
	if _recent_arrest():
		lines.append("Karakoldan aradılar! Yaşımı başımı almışım, emniyetin kapısında seni bekledim. Bu son olsun!")
	if Game.wanted > 0:
		lines.append("Kapının önünden polis arabası geçti, yine senin için mi? Bu evde polis istemiyorum!")
	if Game.flags.get("hakim", false):
		lines.append("Necmi'yi sen devirmişsin diyorlar... Ben seni böyle mi büyüttüm, yoksa... Neyse. Gözünü dört aç, bu işin sonu yok.")
	if Game.money >= 2000:
		lines.append("Bu kadar para nereden geliyor oğlum? Ben otuz yıl direksiyon salladım, bu kadarını görmedim.")
	if Game.rep_mahalle >= 30:
		lines.append("Kahvede seni övdüler. Hasan Efendi \"oğlun delikanlı adam\" dedi, göğsüm kabardı.")
	elif Game.rep_mahalle <= -20:
		lines.append("Mahallede adın kötüye çıkmış. Selamımı almıyorlar artık, utanıyorum.")
	if Game.flags.get("sevgili", false):
		lines.append("Sanayinin yanındaki Nermin Hanım'ın kızıyla görüşüyormuşsun. Hayırlı bir kız. Ama önce bir iş güç sahibi ol, sonra kız iste!")
	if int(Game.flags.get("last_hosp_day", -10)) >= Game.day - 2:
		lines.append("Hastaneden aradıklarında direksiyonu bırakıp koştum. Bıçak yarası ha? Bu yaşta... Otur karşıma, konuşacağız.")
	if main.crew_size() > 0:
		lines.append("Şu peşindeki çocuklar kim? Kapının önünde toplanmasınlar, annen korkuyor.")
	if p.current == "kahvalti":
		lines.append("Günaydın. Ben dolmuşa çıkıyorum; sen de bir işe yaramaya bak, sokakta sürtme.")
	elif Game.day_time > 21.0:
		lines.append("Haberler başlıyor, sus biraz. ...Yine zam gelmiş, mazot uçmuş.")
	if lines.is_empty():
		lines = ["Dolmuşta bugün yine bir yolcu parayı vermeden indi. Bu memlekette herkes kurnaz.", 
			"Askerdeyken ben senin yaşındaydım. Sorumluluk ne demek bilirdik.", 
			"Çayı tazele de içelim, ayakta durma."]
	var text: String = lines.pick_random() + "\n\n" + _rent_line()
	var ch: Array = []
	var owed: = kira_owed()
	if owed > 0:
		ch.append(["Kiraya katkı: 100 ₺", func(): _rent_pay(p, 100)])
		if owed > 100:
			ch.append(["Payımın tamamını ver: %d ₺" % owed, func(): _rent_pay(p, owed)])
	# v0.60.0: kasaptan alınan et babayı sevindirir
	if Game.has_item("et"):
		ch.append(["Kasaptan aldığın eti ver", func():
			Game.remove_item("et")
			change_aile(6)
			main.hud.show_dialog(p.display_name, ["Kuzu eti mi?! Hah, işte bu! Akşama balkonda mangal yakıyorum, kömürü ben alırım. Aferin oğlum, adam gibi adam oldun.", 
				"Bülent'ten mi aldın? İyi adamdır, tartıda kandırmaz. Gel bir sarılayım... Bu akşam etin başında ben dururum, kimse dokunmasın!", 
				"Oğlum benim! Otuz yıl dolmuşta direksiyon salladım, eve et getirmek ne demek bilirim. Sağ ol, gözlerim doldu valla."].pick_random() + "\n\n(Aile +6)", [])])
	ch.append(["Nasılsın baba?", func():
		main.hud.show_dialog(p.display_name, ["Belim ağrıyor oğlum, otuz yıl direksiyon. Sen benim gibi olma, okusaydın keşke.", 
			"İyiyim iyiyim. Dolmuş hattını belediye değiştirecekmiş, ekmek parası bu...", 
			"Senin yaşında ben iş arıyordum, sen sokakta dolaşıyorsun. Ama... sen de büyüdün işte."].pick_random(), [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(p.display_name, text, ch)

func _rent_pay(p: IndoorPerson, amount: int) -> void :
	if pay_rent(amount):
		var t: = "Sağ ol oğlum. Bu ay da çıkarırız inşallah." if kira_owed() > 0 else "Tamamdır, bu hafta kira tamam! Gel bir sarılayım sana."
		main.hud.show_dialog(p.display_name, t, [])

func _anne(p: IndoorPerson) -> void :
	var lines: Array = []
	var food_ok: = int(Game.flags.get("anne_food_day", -1)) != Game.day
	if Game.health < 55.0:
		lines.append("Ay yüzün gözün ne hâlde! Kim yaptı bunu sana? Gel otur, pansuman yapayım.")
	if _recent_arrest():
		lines.append("Bütün gece ağladım... Emniyete gelecektim, baban bırakmadı. Bir daha olmasın evladım.")
	if Game.wanted > 0:
		lines.append("Kapıya polis gelir mi diye ödüm kopuyor. Ne yaptın yine?")
	if Game.day_time >= 23.0 or Game.day_time < 5.0:
		lines.append("Bu saate kadar neredeydin? Gözüme uyku girmedi!")
	if Game.flags.get("sevgili", false):
		lines.append("Hırtiye'yle görüşüyormuşsun... Nermin Hanım pazarda söyledi, utandım. Neden annene söylemiyorsun? İyi kız, terbiyeli. Bir akşam yemeğe çağıralım.")
	if int(Game.flags.get("last_hosp_day", -10)) >= Game.day - 2:
		lines.append("Hastanede seni o hâlde görünce dünya başıma yıkıldı... Bir daha olmasın evladım, bir daha olmasın.")
	if landlord_waiting():
		lines.append("Hacı Bekir yine geldi... Babanın yüzüne bakamıyorum.")
	if aile() >= 80:
		lines.append("Sen benim aslan oğlumsun. Mahallede herkes senden bahsediyor, nazar değmesin.")
	if lines.is_empty():
		lines = ["Ayşe Teyze'ye uğradın mı? Seni sordu, bir kahve içirmek istiyor.", 
			"Pazardan taze fasulye aldım, akşama zeytinyağlı yapacağım.", 
			"Kardeşin yine maçı dinliyor, dersine bakmıyor. Bir de sen söyle.", 
			"Komşunun kızı nişanlanmış, duydun mu? Senin de vaktin geldi..."]
	var ch: Array = []
	# v0.60.0: et artık babaya; anneye züccaciyeden hediyeler
	for gid in [["meyve_sepeti", 4, "Bu meyveler ne güzel! Manav Kemal'den mi? Akşama hoşaf yaparım."], ["baklava_kutu", 5, "Baklava mı aldın?! Oğlum benim... Komşulara da ikram ederim, herkes duysun."], ["pasta", 5, "Yaş pasta mı?! Pastane Çınar'dan mı aldın? Akşam çayın yanında keseriz, herkes bir dilim."], 
			["cay_takimi", 6, "Çay takımı mı?! İnce belli bardaklar... Eskisinin iki bardağı kırıktı, utanıyordum misafire. Hemen demliyorum, ilk çayı sen içeceksin."], 
			["fincan", 5, "Porselen fincanlar... Ay ne zarif! Bunları vitrine koyacağım, yalnız bayramda çıkarırım. Allah razı olsun yavrum."], 
			["vazo", 4, "Vazo mu? Balkondaki sardunyalardan koparıp koyarım. Evimizin havası değişti, eline sağlık."], 
			["sekerlik", 3, "Kristal şekerlik! Ayşe Teyze gelince lokumları bunda ikram edeceğim, gözü kalsın."]]:
		var gi: String = gid[0]
		var gv: int = gid[1]
		var gt: String = gid[2]
		if Game.has_item(gi):
			ch.append(["%s ver" % Game.ITEMS[gi]["ad"], func():
				Game.remove_item(gi)
				change_aile(gv)
				main.hud.show_dialog(p.display_name, gt + "\n\n(Aile +%d)" % gv, [])])
	if food_ok:
		ch.append(["Sofraya otur (can ve dayanıklılık dolar)" if Game.health >= 55.0 else "Pansuman yap, bir şeyler ye (can dolar)", func():
			Game.flags["anne_food_day"] = Game.day
			Game.health = 100.0
			Game.stamina = 100.0
			Game.stamina_changed.emit(100.0)
			change_aile(2)
			main.hud.show_dialog(p.display_name, ["Mercimek çorbası, yanında taze ekmek... Afiyet olsun yavrum.", 
				"Sarma yaptım, sıcak sıcak ye. Çayını da demledim.", "Menemen yaptım, soğanlı. Sen sevmezsin ama ye işte."].pick_random() + "\n\n(Can ve dayanıklılık doldu.)", [])])
	if Game.money < 40 and int(Game.flags.get("anne_harclik_day", -10)) < Game.day - 2:
		ch.append(["\"Anne, cebimde hiç para kalmadı...\"", func():
			Game.flags["anne_harclik_day"] = Game.day
			Game.add_money(60, "Annenden harçlık")
			change_aile(-1)
			main.hud.show_dialog(p.display_name, "Al şu 60 lirayı, babana söyleme. Ama bir iş bul artık evladım, el açmak sana yakışmaz.", [])])
	ch.append(["Annene sarıl", func():
		if int(Game.flags.get("hug_day", -1)) != Game.day:
			change_aile(1)
		Game.flags["hug_day"] = Game.day
		main.hud.show_dialog(p.display_name, "Aman oğlum, kocaman adam oldun... Annen kurban olsun sana.", [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(p.display_name, lines.pick_random(), ch)

func _kardes(p: IndoorPerson) -> void :
	var lines: Array = []
	if _recent_arrest():
		lines.append("Abi polis seni götürdü diye annem çok ağladı... Sen kötü adam değilsin, değil mi?")
	if Game.rep_sokak >= 40:
		lines.append("Abi okulda herkes senden bahsediyor! Artık kimse bana bulaşamıyor, \"Hırt'ın kardeşi\" diyorlar!")
	if main.crew_size() > 0 or Game.crew_ids.size() > 0:
		lines.append("Abi ben de ekibe girebilir miyim? Islık çalmayı biliyorum, bak: fiyuuuv!")
	if Game.owns_car:
		lines.append("Abi arabanla beni okula bırakır mısın? Herkes bakar!")
	if Game.flags.get("sevgili", false):
		lines.append("Abi Hırtiye ablayla sevgili misiniz? Hırtiye abla bana çikolata verdi, \"abine söyleme\" dedi. Söyledim işte!")
	if Game.GUNS.any( func(g): return Game.has_item(g)):
		lines.append("Abi belindeki o şey ne? ...Tamam tamam, sormadım. Anneme söylemem.")
	if Game.flags.get("hakim", false):
		lines.append("Abi sen artık mahallenin hâkimi misin? Kral gibi bir şey mi bu?")
	if p.current == "oda":
		lines.append("Matematik ödevi var, kesirler... Abi sen biliyor musun kesirleri?")
	if lines.is_empty():
		lines = ["Abi bugün beden dersinde iki gol attım!", "Abi Pamuk diye bir kedi kaybolmuş, çarşıda görürsen söyle.", 
			"Abi büyüyünce ben de senin gibi parlak mont alacağım.", "Annem akşama sarma yapacakmış, sakın geç kalma!"]
	var ch: Array = []
	if int(Game.flags.get("harclik_day", -1)) != Game.day:
		ch.append(["Harçlık ver (20 ₺)", func():
			if Game.spend(20):
				Game.flags["harclik_day"] = Game.day
				change_aile(2)
				main.hud.show_dialog(p.display_name, "Yaşasııın! Okulda kantinden tost alacağım. Sen dünyanın en iyi abisisin!", [])])
	if int(Game.flags.get("ders_day", -1)) != Game.day and Game.day_time < 22.0:
		ch.append(["Dersine yardım et (1 saat geçer)", func():
			Game.flags["ders_day"] = Game.day
			Game.day_time = fmod(Game.day_time + 1.0, 24.0)
			change_aile(3)
			Game.change_rep(1, 0)
			main.hud.show_dialog(p.display_name, "Ha, yani payda aynıysa paylar toplanıyor... Abi sen aslında akıllısın ya! Neden okulu bıraktın?", [])])
	ch.append(["\"Sokaktaki işlerden uzak dur, okuluna bak.\"", func():
		main.hud.show_dialog(p.display_name, "Tamam abi... Ama sen de dikkat et. Söz mü?", [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(p.display_name, lines.pick_random(), ch)

func _bekir(p: IndoorPerson) -> void :
	var debt: = int(Game.flags.get("kira_debt", 0))
	var text: = "Selamünaleyküm evlat. Bak, babanı severim ama %d lira kira borcunuz var. Ben de bu kirayla geçiniyorum, emekli maaşı yetmiyor." % debt
	var ch: Array = []
	ch.append(["Borcu öde (%d ₺)" % debt, func():
		if pay_rent(debt):
			main.hud.show_dialog(p.display_name, "Eyvallah evlat, helal olsun. Babana selam söyle. Gelecek ay geciktirmeyin ama!", [])])
	if not Game.flags.get("bekir_grace_used", false):
		ch.append(["\"Bir hafta süre ver Hacı amca.\"", func():
			Game.flags["bekir_grace_used"] = true
			Game.flags["bekir_grace"] = Game.day + 3
			change_aile(-2)
			refresh(true)
			main.hud.show_dialog(p.display_name, "Peki... Üç gün. Üç gün sonra yine gelirim, gözünü seveyim.", [])])
	ch.append(["Gözdağı ver: \"Bir daha bu kapıyı çalma!\"", func():
		Game.flags["bekir_grace"] = Game.day + 2
		Game.change_rep(-4, 3)
		change_aile(-10)
		refresh(true)
		main.hud.show_dialog(p.display_name, "Vay vay vay... Babanın yüzü suyu hürmetine bir şey demiyorum. Ama borç borçtur, gene gelirim! (Ailen çok utandı.)", [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(p.display_name, text, ch)

func _mumbles(pid: String) -> Array:
	match pid:
		"baba": return ["Kumanda nerede?", "Hıh, yine zam...", "Şu maçın skoru ne oldu?", "Mazot uçmuş..."]
		"anne": return ["Çay demlendi!", "Tuzu az mı oldu?", "Ah belim...", "Efe, dersini yaptın mı?"]
		"kardes": return ["Gooool!", "Abi bak, bu araba uçuyor!", "Of, ödev çok!", "Vıııın!"]
		"bekir": return ["Hıh...", "Kira kira kira...", "Bu evin tavanı aktı mı hiç?"]
	return []
