extends RefCounted
## v0.23: Üçüncü Perde "Doğu'nun Kurtları" (görev 25–36) ve Dördüncü Perde "Son Hesap" (görev 37–50).
## mission_manager.gd bu dosyayı yükler; aşama numaraları m_stage bayrağının devamıdır.

var mm: Node
var main: Node

const ACT3_START: = 25
const ACT4_START: = 37
const END_STAGE: = 50

const RACE_LIMIT: = 80.0                       # Selim'in tur süresi; altında bitirirsen kazanırsın
const ROOF_C: = Vector3(144.0, 10.25, -38.0)   # otopark çatısı (4. kat)
const KONSER_MEYDAN: = Vector3(236.0, 0, -84.0)
const DOGU_PARK: = Vector3(236.0, 0, -45.0)
const HARUN_POS: = Vector3(226.0, 0, -3.0)
const SELIM_POS: = Vector3(306.0, 0, -26.0)
const KENAN_POS: = Vector3(305.0, 0, -86.0)
const SEDAT_POS: = Vector3(0.0, 0, 77.0)

const TITLES: = {
	25: "Doğu'dan Haber", 26: "Mezat Tahsildarları", 27: "Pist Bahsi", 28: "Kötü Kaybeden", 29: "Selim'in İtirafı",
	30: "Çatı Katı", 31: "Konser Gecesi", 32: "Doğu Parkı", 33: "Sessiz Harun", 34: "Harun Konuşuyor",
	35: "Kurt Kenan", 36: "Doğu'nun Hâkimi", 37: "Firar", 38: "Ocak Baskını", 39: "Necati",
	40: "Depoya Dönüş", 41: "Defterin Son Sayfası", 42: "Pazar Kuşatması", 43: "Haydar'ın Borcu", 44: "Kuyumcuda İkinci Gece",
	45: "Topal Sedat", 46: "Sedat'ın Sırrı", 47: "Dedenin İkinci Emaneti", 48: "Son Toplantı", 49: "Çakal'ın Dönüşü", 50: "Şehrin Hâkimi"}

const SMS: = {
	25: ["Kara Cemil", "Ocağa gel. Doğu'dan, mezat salonundan haber var."],
	27: ["Mezatçı Fikret", "Selim pistin paddock'unda. Bahsi kabul edersen ben de oynarım."],
	29: ["Kara Cemil", "Selim hastanede. Konuştur onu; para nereden geçiyor?"],
	30: ["Kara Cemil", "Otoparkın çatısı. Gece. Çanta el değiştirmeden orada ol."],
	31: ["Organizasyon Şefi Selin", "Kurtlar konser gecesi kapıdan pay istiyor. Bir uğrar mısın?"],
	32: ["Kara Cemil", "Doğu Parkı'nda Kurtlar toplanıyor. Esnaf korkuyor."],
	33: ["Kara Cemil", "Kenan'ın sağ kolu Sessiz Harun dükkânların önünde. Konuşmaz ama vurur."],
	35: ["Kara Cemil", "Kenan pistin kontrol kulesinin dibinde. Son kurt o."],
	36: ["Kara Cemil", "Ocağa gel. Konuşmamız lazım. Kötü haber."],
	38: ["Kara Cemil", "Ocağa dön! Çakallar kapıda!"],
	39: ["Hemşire Songül", "Çaycı Necati 1. yatakta. Sizi sayıklıyor."],
	40: ["Kara Cemil", "Yokuşbaşı deposunda toplanıyorlar. Temizle."],
	41: ["Kara Cemil", "Defterin son sayfasında Pazaryeri yazıyor. Hatice'ye haber ver."],
	43: ["Pazarcı Hatice", "Parkta biri seni soruyor. Eski bir tanıdık, kocaman bir adam..."],
	44: ["Kasap Haydar", "Bu gece kuyumcu. 21'den sonra. Ben söylemedim."],
	45: ["Kara Cemil", "Topal Sedat Kuzey Yokuşu'nda. Necati'yi vuran o."],
	46: ["Kara Cemil", "Sedat hastanede. Necmi'nin yerini o biliyor."],
	47: ["Hüsamettin Amca", "Ofisinde bekliyorum evlat. Hasan'ın son emaneti bende."],
	48: ["Kara Cemil", "Ekibini topla, ocağa gel. Son toplantı."],
}

func _init(manager: Node) -> void:
	mm = manager
	main = manager.main

func s() -> int:
	return mm.stage()

func f(k: String) -> bool:
	return Game.flags.get(k, false)

func set_stage(n: int) -> void:
	Game.flags["m_stage"] = n
	if TITLES.has(n):
		main.hud.show_notify("Görev: " + TITLES[n])
	if main.get("phone") != null and SMS.has(n):
		main.phone.send(SMS[n][0], SMS[n][1])
	mm.refresh_hint()
	main.call_deferred("autosave")

func _night() -> bool:
	return Game.day_time >= 21.0 or Game.day_time < 4.0

func _pp() -> Vector3:
	return main.player.global_position if main.player.vehicle == null else main.player.vehicle.global_position

func _P(k: String, def: Vector3 = Vector3.ZERO) -> Vector3:
	return main.world.points.get(k, def)

func _kuyumcu_out() -> Vector3:
	var door: Vector3 = main.world.shops["kuyumcu"]["door_out"]
	return Vector3(door.x, 0, door.z + (-6.0 if door.z > -200.0 else 6.0))

func _alive(tag: String) -> int:
	return main.territory.squad_alive(tag)

## ---------------------------------------------------------------- ipuçları
func hint() -> bool:
	var st: = s()
	if st < ACT3_START:
		return false
	var P: Dictionary = main.world.points
	match st:
		25:
			mm._set_target(P["cemil"], "Kara Cemil seni çağırıyor: Doğu'dan, mezat salonundan haber var.")
		26:
			if f("a26_done"):
				mm._set_target(_fikret_pos(), "Tahsildarlar yerde. Mezatçı Fikret'e dön.")
			elif f("a26_spawned"):
				mm._set_target(_P("acik_artirma"), "Mezat salonunun önündeki Kurt tahsildarlarını indir — kalan %d" % _alive("mezat"))
			else:
				mm._set_target(_fikret_pos(), "Doğu'daki Mezat Salonu'na git, Mezatçı Fikret'le konuş (ana yolun güneyi).")
		27:
			if f("a27_won"):
				mm._set_target(Vector3(309.0, 0, -20.0), "Selim'i yendin! Paddock'ta Drift Selim'le konuş.")
			elif f("a27_talked") and main.get("_race_armed") and main.player.vehicle == null and int(main._race_checkpoint) == 0:
				var rc: Variant = main.race_car_target()
				mm._set_target(rc if rc != null else _P("drift_alan"), "Arabana bin: start çizgisinin gerisindeki sarı pist arabası. Selim'in süresi: %d sn." % int(RACE_LIMIT))
			elif f("a27_talked") and main.get("_race_armed"):
				mm._set_target(main.RACE_GATES[mini(int(main._race_checkpoint), main.RACE_GATES.size() - 1)], "Yarıştasın! Sarı oku ve ışık sütununu takip et; dört kapıdan geçip start çizgisine dön. Selim'in süresi: %d sn." % int(RACE_LIMIT))
			elif f("a27_talked"):
				mm._set_target(_P("drift_alan"), "Bir araçla paddock'taki yarış noktasından tura katıl. Selim'in süresi: %d sn — daha hızlı bitir." % int(RACE_LIMIT))
			else:
				mm._set_target(Vector3(309.0, 0, -20.0), "Doğu Pisti paddock'u: Drift Selim'le konuş (ana yolun sonu, kuzeydeki paddock yolu).")
		28:
			var bp: Variant = mm._boss_pos("selim")
			mm._set_target(bp if bp != null else SELIM_POS, "Selim kaybetmeyi sindiremedi! Drift Selim'i ve adamlarını indir.")
		29:
			mm._set_target(P["hosp_door_out"], "Hastaneye git: 1. yatakta yatan Drift Selim'le konuş.")
		30:
			if f("a30_spawned"):
				mm._set_target(ROOF_C, "Otopark çatısı: çantayı taşıyan Kurtları indir — kalan %d" % _alive("cati"))
			elif _night():
				mm._set_target(ROOF_C, "Doğu Otoparkı'nın en üst katına çık (rampalar binanın içinde). Çanta el değiştirmek üzere.")
			else:
				mm._set_target(ROOF_C, "Gece (21:00 sonrası) Doğu Otoparkı'nın çatısında ol. Para çantası orada el değiştirecek.")
		31:
			if f("a31_done"):
				mm._set_target(_P("konser_sef"), "Kapı temiz. Organizasyon Şefi Selin'e dön.")
			elif f("a31_spawned"):
				mm._set_target(KONSER_MEYDAN, "Konser meydanındaki Kurtları indir — kalan %d" % _alive("konser"))
			else:
				mm._set_target(_P("konser_sef"), "Konser salonu: Organizasyon Şefi Selin'le konuş (girişten sonra sağda).")
		32:
			mm._set_target(DOGU_PARK, "Doğu Parkı'nı Kurtlardan temizle%s" % (" — kalan %d" % _alive("dpark") if f("a32_spawned") else "."))
		33:
			var hp: Variant = mm._boss_pos("harun")
			mm._set_target(hp if hp != null else HARUN_POS, "Kenan'ın sağ kolu Sessiz Harun, dükkânların önünde. Harun'u indir!")
		34:
			mm._set_target(P["hosp_door_out"], "Hastaneye git: 2. yatakta yatan Sessiz Harun'u konuştur.")
		35:
			var kp: Variant = mm._boss_pos("kenan")
			mm._set_target(kp if kp != null else KENAN_POS, "Kurt Kenan pistin kontrol kulesinin dibinde. Önce bütün adamları (dalga 1), sonra takviye (dalga 2). Kenan'ı indir!")
		36:
			mm._set_target(P["cemil"], "Doğu senin. Kara Cemil ocakta bekliyor — kötü bir haber var.")
		37:
			mm._set_target(P["bedri"], "Kör Bedri'ye git (hurdacı). Necmi'nin adamlarının ne aldığını o bilir.")
		38:
			mm._set_target(P["cemil"], "Ocağa dön! Çakallar ocağı basıyor%s" % (" — kalan %d" % _alive("ocak") if f("a38_spawned") else "."))
		39:
			mm._set_target(P["hosp_door_out"], "Hastaneye git: Çaycı Necati 1. yatakta.")
		40:
			mm._set_target(P["depo"], "Yokuşbaşı deposu: Necmi'nin adamlarını temizle%s" % (" — kalan %d" % _alive("depo") if f("a40_spawned") else "."))
		41:
			mm._set_target(mm._south_pos("hatice"), "Pazarcı Hatice'yi uyar: Defterin son sayfasında Pazaryeri yazıyor.")
		42:
			if f("a42_done"):
				mm._set_target(mm._south_pos("hatice"), "Pazar kurtuldu. Hatice'ye dön.")
			else:
				mm._set_target(mm._south_pos("hatice"), "Pazar kuşatması: saldıranları indir — kalan %d" % _alive("kusatma"))
		43:
			mm._set_target(_haydar_pos(), "Parkta seni bekleyen eski tanıdık: Kasap Haydar. Konuş.")
		44:
			if f("a44_spawned"):
				mm._set_target(_kuyumcu_out(), "Kuyumcuyu basanları indir — kalan %d" % _alive("kuyumcu2"))
			else:
				mm._set_target(main.world.shops["kuyumcu"]["door_out"], "Gece (21:00 sonrası) Kuyumcu Zafer'in önünde bekle. Necmi'nin adamları kasayı istiyor.")
		45:
			var sp: Variant = mm._boss_pos("sedat")
			mm._set_target(sp if sp != null else SEDAT_POS, "Necati'yi vuran Topal Sedat Kuzey Yokuşu'nda. Sedat'ı indir!")
		46:
			mm._set_target(P["hosp_door_out"], "Hastaneye git: 5. yatakta yatan Topal Sedat'ı konuştur.")
		47:
			mm._set_target(P.get("ofis_pc", P["cemil"]), "Çay ocağındaki ofisine git: Hüsamettin Amca dedenin ikinci emanetini getirdi.")
		48:
			if main.crew_size() >= 3:
				mm._set_target(P["cemil"], "Ekip hazır. Ocağa, Kara Cemil'e git.")
			else:
				mm._set_target(P["sanayi_kose"], "Ekibini topla: en az 3 kişi (ıslık %s) — %d/3" % [Settings.key_name("whistle"), main.crew_size()])
		49:
			var np: Variant = mm._boss_pos("necmi2")
			mm._set_target(np if np != null else P["kiraathane"], "Son hesap: Yokuşbaşı Kıraathanesi. Önce bütün Çakallar (dalga 1), sonra takviye (dalga 2), sonra Necmi!")
		_:
			mm._set_target(null, "")
	return true

func _fikret_pos() -> Vector3:
	return _P("acik_artirma") + Vector3(-3.5, 0, -2.0)

func _haydar_pos() -> Vector3:
	return _P("park") + Vector3(4.0, 0, 3.0)

## ---------------------------------------------------------------- Kara Cemil
func talk_cemil() -> bool:
	var st: = s()
	if st < ACT3_START:
		return false
	var hud: HUD = main.hud
	match st:
		25:
			hud.show_dialog("Kara Cemil", "Hâkim, otur. Bulvar sakinleşti ama para hiç durmaz, yer değiştirir. Doğu'da, yeni yolların, pistin, konser salonunun olduğu yerde bir çete türedi: Doğu Kurtları. Başlarında Kurt Kenan diye ihtiyar bir kurt var. Rıfat'a borç verenler de onlarmış. Mezat salonundan haraç alıyor, pistte bahis döndürüyor, otoparktan para taşıyorlar. Mezatçı Fikret eski dostumdur; git bir dinle.", [
				["Doğu'ya gidiyorum.", func(): set_stage(26)]])
		36:
			hud.show_dialog("Kara Cemil", "Kenan kelepçeli, Kurtlar dağıldı. Doğu da senin artık... Ama otur, kötü haber var. Necmi'yi dün cezaevine sevk ederken araç yolda kaza yapmış. Necmi yok. Firar etmiş. Yokuşbaşı'nın çocukları onu bekliyormuş; Komiser Sancak bütün semti arıyor. Necmi geri gelecek, biliyorum. Silahını alacağı tek bir yer var bu semtte: Kör Bedri'ye git. Kimin ne aldığını o bilir.", [
				["Necmi'yi bu sefer ben bulacağım.", func():
					Game.flags["dogu_hakimi"] = true
					main.hospital.discharge("necmi")
					Game.add_money(2000, "Doğu'nun ilk haraçları")
					Game.change_rep(4, 10)
					set_stage(37)]])
		38:
			hud.show_dialog("Kara Cemil", "Ne duruyorsun, kapıdalar!", [])
		48:
			if main.crew_size() >= 3:
				hud.show_dialog("Kara Cemil", "Bak hele... Dedenin masasında şimdi senin ekibin oturuyor. Hasan Abi görseydi... Dinle: Necmi kıraathanede, Yokuşbaşı'nın bütün kalıntısıyla. Kurtların ve Kartalların artıkları da yanında. Önce adamları gelecek, hepsi birden. Onlar düşünce son takviyesini yollar. En sonunda da kendisi. Çocuklardan ikisine Bedri'nin tabancalarını verdim; arkanı kollasınlar. Git, dedenin ocağına sıkılan kurşunun hesabını sor.", [
					["Bu gece bitiyor.", func():
						set_stage(49)
						_spawn_necmi2()]])
			else:
				hud.show_dialog("Kara Cemil", "Tek başına gidersen geri gelmezsin. En az üç kişi topla. Sanayi Köşesi'nin çocukları seni bekliyor.", [])
		_:
			if st >= END_STAGE:
				hud.show_dialog("Kara Cemil", ["Şehrin Hâkimi... Hasan Abi bu kadarını hayal etmemişti. Ocak da semt de emin ellerde.",
					"Necati yine çay demliyor, bak. Kolu sarılı ama kimseye bırakmıyor demliği.",
					"Komiser Sancak dün uğradı. Çay içti, bir şey demedi. O da bir şey bu devirde."].pick_random(), [])
			else:
				var lines: = {26: "Fikret mezat salonunda. Kurtlar ona nefes aldırmıyor.", 27: "Pistte bahis dönüyor dedi Fikret. Selim'i yarışta yen, gururunu kır.",
					28: "Selim kaybetmeyi bilmez. Dikkat et.", 29: "Yatan adam konuşur. Selim'e git.", 30: "Gece, otoparkın çatısı. Çanta el değiştirmeden yetiş.",
					31: "Konser salonunun şefi Selin seni bekliyor.", 32: "Doğu Parkı'nı temizle; esnaf rahat etsin.", 33: "Harun konuşmaz, vurur. Mesafe koru.",
					34: "Harun'u konuştur, Kenan'ın yerini öğren.", 35: "Kenan son kurt. Bitir bu işi.", 37: "Bedri'ye git, kim ne aldı öğren.",
					39: "Necati hastanede. Git yanında ol.", 40: "Depo, Yokuşbaşı'nın batısında. Kalabalık git.", 41: "Hatice'yi uyar.",
					42: "Pazar kuşatma altında!", 43: "Parkta seni bekleyen biri varmış.", 44: "Bu gece kuyumcunun önünde ol.",
					45: "Sedat Kuzey Yokuşu'nda.", 46: "Sedat'ı konuştur.", 47: "Hüsamettin Amca ofiste seni bekliyor.", 49: "Kıraathane. Son hesap."}
				hud.show_dialog("Kara Cemil", lines.get(st, "Yolun açık olsun."), [])
	return true

## ---------------------------------------------------------------- hikâye kişileri
func talk(pid: String) -> void:
	var hud: HUD = main.hud
	var st: = s()
	match pid:
		"act_fikret":
			if st == 26 and not f("a26_spawned"):
				hud.show_dialog("Mezatçı Fikret", "Cemil'in çocuğu musun? Gel, gel... Otuz yıldır bu mezatta tokmak sallarım. Kurtlar geldi geleli her satıştan yüzde yirmi alıyorlar. Vermeyince salonun camını indirdiler. İşte yine geldiler, kapının önündeler! Dört kişiler!", [
					["Sen içeride kal Fikret Abi.", func():
						Game.flags["a26_spawned"] = true
						main.territory.spawn_story_squad("Doğu", _P("acik_artirma") + Vector3(3.0, 0, -6.0), 4, "mezat", 0, "kurt", true, false)
						mm.refresh_hint()]])
			elif st == 26 and f("a26_done"):
				hud.show_dialog("Mezatçı Fikret", "Allah senden razı olsun. Dinle: Kurtların asıl parası mezattan değil, pistten. Drift Selim diye bir velet var, Kenan'ın yeğeni. Paddock'ta bahis döndürüyor; kim yarışırsa onun arabası kazanıyor, para Kenan'a gidiyor. Onu kendi oyununda yenersen bütün Doğu gülmekten kırılır. Al şu harçlığı, benzinin olsun.", [
					["Selim'i pistte yenerim.", func():
						Game.add_money(400, "Mezatçı Fikret")
						Game.change_rep(4, 4)
						set_stage(27)]])
			elif st == 26:
				hud.show_dialog("Mezatçı Fikret", "Kapının önündeler! Ne duruyorsun!", [])
			else:
				hud.show_dialog("Mezatçı Fikret", ["Bugünkü mezatta eski bir Murat 131 var, kaçırma.", "Kurtlar gitti, salon yine dolu. Sağ ol evlat.", "Tokmak elimde oldukça bu salonda haraç yok."].pick_random(), [])
		"act_selim":
			if st == 27 and f("a27_won"):
				hud.show_dialog("Drift Selim", "Hile yaptın! Pistin kenarını kestin, gördüm! ...Bana bak, Kenan dayım bunu duyarsa beni pistin ortasına gömer. Ya paranı geri verirsin ya da... Çocuklar! Gelin buraya!", [
					["\"Kaybetmeyi öğren Selim.\"", func():
						set_stage(28)
						_spawn_selim()]])
			elif st == 27:
				Game.flags["a27_talked"] = true
				IntroVoice.play(main, "selim_1")
				hud.show_dialog("Drift Selim", "Mahallenin yeni ağası mı? Hah! Burası pist, sokak değil. Bir tur at; benim rekorum %d saniye. Altına inersen bahsi sen alırsın, inemezsen arabanı bana bırakırsın. Paddock'taki yarış noktasından başla." % int(RACE_LIMIT), [
					["Bahse varım.", func(): main._race_begin()]])
			else:
				hud.show_dialog("Drift Selim", "Ne bakıyorsun?", [])
		"act_husamettin":
			talk_husamettin()
		"act_haydar":
			if st == 43:
				hud.show_dialog("Kasap Haydar", "Şaşırdın mı? Ben de şaşırdım... Memlekete gittim, döndüm. Satırı bıraktım, kasap dükkânında çalışıyorum artık. Necmi geçen hafta beni çağırdı, 'yine yanıma gel' dedi. Gitmedim. Ama kulağım hâlâ sokakta: Bu gece kuyumcuya girecekler, kasayı boşaltıp Necmi'nin kaçış parasını yapacaklar. Sonra da Topal Sedat... Necati'yi o vurdu. Kuzey Yokuşu'nda saklanıyor. Bu borcumu ödesin, sana iki kere yenildim.", [
					["\"Borç ödendi Haydar Abi.\"", func():
						Game.change_rep(4, 4)
						set_stage(44)]])
			else:
				hud.show_dialog("Kasap Haydar", ["Kasap dükkânına uğra, en iyi kıymayı sana ayırırım.", "Satırı bıraktım. Bir daha da almam.", "Necmi'nin sonu da benim gibi olmasın, olur mu? ...Yok, olsun."].pick_random(), [])

func talk_patient(id: String) -> bool:
	var hud: HUD = main.hud
	var st: = s()
	match id:
		"selim":
			if st == 29:
				hud.show_dialog("Drift Selim (hasta)", "Tamam abi, tamam! Ben sadece yarışırım, gerisini dayım bilir. Bahis paraları her gece otoparkın çatısında toplanıyor; Kenan'ın adamları çantayı orada el değiştiriyor, sonra mezattan aklanıyor. Bu gece de olacak. Çatı katı, en üst. ...Dayıma ben söyledim deme.", [
					["\"Geçmiş olsun Selim.\"", func(): set_stage(30)]])
			else:
				hud.show_dialog("Drift Selim (hasta)", ["Arabam... arabam nerede?", "Bir dahaki yarışta görüşürüz.", "Hemşire, telefonumu verir misiniz?"].pick_random(), [])
			return true
		"harun":
			if st == 34:
				hud.show_dialog("Sessiz Harun (hasta)", "...", [
					["Bekle.", func():
						hud.show_dialog("Sessiz Harun (hasta)", "...Kenan beni bıraktı. Ambulansı Fikret çağırdı, biliyor musun? Mezatçı. Hıh. Kenan pistin kontrol kulesinin dibinde. Bütün adamları orada, ikisi silahlı. Kaçmaya hazırlanıyor. Git.", [
							["\"Sağ ol Harun.\"", func():
								set_stage(35)
								_spawn_kenan()]])]])
			else:
				hud.show_dialog("Sessiz Harun (hasta)", "...", [])
			return true
		"kenan":
			IntroVoice.play(main, "kenan_1")
			hud.show_dialog("Kurt Kenan (hasta, kelepçeli)", "Kırk yıl bu şehrin doğusunda kurt oldum. Yeni yollar geldi, pist geldi, konser geldi; ben hep oradaydım. Sen de bir gün eskiyeceksin evlat. Yeni yollar hep yeni kurtlar getirir.", [["\"O gün gelince görürüz.\"", Callable()]])
			return true
		"necati":
			if st == 39:
				hud.show_dialog("Çaycı Necati (hasta)", "Abi... Ocak nasıl? Demlik? Ben iyiyim, omzumdan sıyırdı. Yüzünü gördüm: Topal Sedat'tı, Necmi'nin eski şoförü. Giderken bağırdılar: 'Depoda toplanıyoruz, Necmi abi gelince hepsini yakacağız' diye. Yokuşbaşı'ndaki eski depo abi. Git ama dikkat et.", [
					["\"Sen dinlen Necati, ocağa ben bakarım.\"", func(): set_stage(40)]])
			else:
				hud.show_dialog("Çaycı Necati (hasta)", ["Demliği kimseye verme abi, ben gelince alırım.", "Hemşire hanım çay bilmiyor, söyleyin şuna.", "Omzum iyi, yarın çıkarım."].pick_random(), [])
			return true
		"sedat":
			if st == 46:
				hud.show_dialog("Topal Sedat (hasta)", "Beni vursan da Necmi abiyi bulamazsın... Ah! Tamam! Kıraathane. Yokuşbaşı Kıraathanesi, yine aynı yer. 'Hırt'ın torunu oraya gelmeye cesaret edemez' diyor. Bütün Yokuşbaşı orada, Kartalların, Kurtların artıkları da. Kaç silahlı var bilmiyorum. Çok.", [
					["\"Cesaretimi o zaman görecek.\"", func(): set_stage(47)]])
			else:
				hud.show_dialog("Topal Sedat (hasta)", ["Bacağım zaten topaldı, şimdi iki oldu...", "Necmi abi gelecek, görürsün.", "Beni polise vermeyin..."].pick_random(), [])
			return true
		"necmi2":
			hud.show_dialog("Çakal Necmi (hasta, iki polis kapıda)", "İki kere... İki kere aynı kıraathanenin önünde yere serildim. Hasan Abi'nin torunu... Dedene benzemişsin. O da beni bir kere dövmüştü, ben on beş yaşındayken. Ocağın önünde. ...Bitti. Mahalle de, semt de, şehir de senin.", [["\"Dedemin ocağına bir daha kurşun sıkılmayacak.\"", Callable()]])
			return true
	return false

func talk_bedri() -> bool:
	var st: = s()
	var hud: HUD = main.hud
	if st == 37:
		hud.show_dialog("Kör Bedri", "Necmi kaçtı ha... Biliyordum. İki gece önce biri sandığa geldi; ayak sesinden tanıdım, topal biri. Altı tabanca istedi, para peşin. Vermedim; ben silah satmam artık. Güldü, 'başka yerden buluruz, ocağın sahibine selam' dedi. Evlat, ocağa dön. Hemen. Bu gece ocağı basacaklar.", [
			["Ocağa koşuyorum!", func(): set_stage(38)]])
		return true
	return false

## Hüsamettin Amca: dedenin kırk yıllık arkadaşı. Ofise gelip dedenin sakladığı silahları teslim eder.
func talk_husamettin() -> void:
	var hud: HUD = main.hud
	var st: = s()
	if st == 11 and not f("m11_done"):
		hud.show_dialog("Hüsamettin Amca", "Otur evlat, otur, kalkma... Şu odaya bak. Atatürk'ün resmi, bayrak, Hasan'ın masası... Deden görse gözleri dolardı. Biz onunla bu mahallede kırk yıl çay içtik; ben saatçiydim, o ocakçı. Akşamları tam bu sandalyede tavla oynardık.", [
			["\"Dedemi anlat Hüsamettin Amca.\"", func():
				hud.show_dialog("Hüsamettin Amca", "Hasan kavgayı sevmezdi ama kavgadan da kaçmazdı. Necmi on beş yaşındayken ocağın önünde bir çırağa el kaldırmıştı; Hasan onu kulağından tutup mahalleden çıkardı. Ölmeden üç ay önce bana bu paketi verdi. 'Hüsamettin,' dedi, 'torunum bir gün bu ocağı korumak zorunda kalırsa, Cemil hazır derse, bunu ona ver. Silah satın alıp eline silah alan adam olmasın; dedesinin emaneti olsun.' Cemil dün aradı. 'Hazır' dedi.", [
					["Paketi aç", func():
						IntroVoice.play(main, "husamettin_1")
						hud.show_dialog("Hüsamettin Amca", "Dedenin tabancası. Kırk yıl çekmecede yağlanıp durdu, bir kere bile ateşlenmedi. Yanında üç kutu mermi. Hasan'ın şartı şu, bana kelimesi kelimesine söyletti: 'Kadına, çocuğa, polise, masuma doğrultmayacak. Sözle bitecek işi kurşunla bitirmeyecek. Silah son çaredir.' Söz ver bana.", [
							["\"Söz veriyorum Hüsamettin Amca.\"", func():
								if not Game.has_item("tabanca"):
									Game.add_item("tabanca", 1, true)
								Game.add_item("mermi_9", 36, true)
								Game.equip("tabanca")
								Game.flags["husamettin_1"] = true
								main.hud.show_notify("Hüsamettin Amca'dan: dedenin tabancası ve 36 mermi. Nişan: sağ tık, ateş: sol tık, doldur: %s" % Settings.key_name("reload"))
								hud.show_dialog("Hüsamettin Amca", "Aferin. Mermi biterse Kör Bedri'ye git; o silah satmaz artık, Hasan'a söz verdi, ama mermisi olur. Hadi, Cemil seni bekliyor. Allah'a emanet ol evlat.", [["Allah'a emanet amca.", Callable()]])]])]])]])
		return
	if st == 47:
		hud.show_dialog("Hüsamettin Amca", "Yine ben geldim evlat... Necmi'yle son hesaba gidiyormuşsun, Cemil söyledi. Hasan'ın bir emaneti daha vardı. 'İş büyürse, torunum bütün mahalleyi arkasına alıp bir kapıya yürürse, bunu da ver' demişti. Hiç vermek istemezdim.", [
			["Ne var içinde?", func():
				hud.show_dialog("Hüsamettin Amca", "Bir makineli. Akrep derler. Hasan bunu bir kere bile eline almadı; 'Allah göstermesin' der dururdu. Yanında mermisi. Şart aynı: kadına, çocuğa, polise, masuma yok. Bir de... Sağ dön evlat. Hasan'ın torununu da toprağa vermeyeyim, ben bu yaşta.", [
					["\"Sağ döneceğim amca. Söz.\"", func():
						if not Game.has_item("tarama"):
							Game.add_item("tarama", 1, true)
						Game.add_item("mermi_9", 60, true)
						main.hud.show_notify("Hüsamettin Amca'dan: Akrep Makineli ve 60 mermi")
						set_stage(48)]])]])
		return
	hud.show_dialog("Hüsamettin Amca", ["Hasan'la bu masada kırk yıl tavla oynadık. Hep o yenerdi, hileci.", "Saatçi dükkânını kapattım ama saatler hâlâ kafamda tıkırdıyor.", "Bayrağı düzgün asmışsın, aferin. Hasan da her sabah bakardı ona."].pick_random(), [])

func talk_hatice() -> bool:
	var st: = s()
	var hud: HUD = main.hud
	if st == 41:
		hud.show_dialog("Pazarcı Hatice", "Pazaryeri mi yazıyormuş? Ay ben bunu biliyordum, sabahtan beri Kavaklık tarafında yabancı yüzler dolaşıyor... İşte! Geliyorlar! Hem de kalabalık!", [
			["Tezgâhın arkasına geç abla!", func():
				Game.flags["a42_spawned"] = true
				main.territory.spawn_story_squad("Pazaryeri", mm._south_pos("hatice") + Vector3(0, 0, 5.0), 6, "kusatma", 1, "kartal", true, true)
				set_stage(42)]])
		return true
	if st == 42:
		if f("a42_done"):
			hud.show_dialog("Pazarcı Hatice", "İki kere kurtardın bu pazarı, evladım. Bak, sana bir şey söyleyeyim: parkta biri seni soruyordu. Kocaman bir adam, eli satır tutmuş gibi duruyor ama gözleri yumuşamış. 'Hırt'ın torununa söyle, parkta bekliyorum' dedi.", [
				["Parka gidiyorum.", func():
					Game.add_money(300, "Pazarcıların topladığı para")
					Game.change_rep(6, 4)
					set_stage(43)]])
		else:
			hud.show_dialog("Pazarcı Hatice", "Ne duruyorsun, arkanda!", [])
		return true
	return false

func talk_chief() -> bool:
	var st: = s()
	var hud: HUD = main.hud
	if st != 31:
		return false
	if f("a31_done"):
		hud.show_dialog("Organizasyon Şefi Selin", "Kapı temiz, seyirci içeride, kimse kimseye pay vermiyor. Bunu unutmayacağım. Al, bu kart VIP odasına açılıyor; bu gece de, ondan sonraki gecelerde de.", [
			["\"Sahnenin tadını çıkarın.\"", func():
				Game.flags["concert_vip_pass"] = true
				Game.flags["concert_vip_day"] = Game.day
				Game.add_money(800, "Konser organizasyonu")
				Game.change_rep(5, 6)
				set_stage(32)]])
	elif f("a31_spawned"):
		hud.show_dialog("Organizasyon Şefi Selin", "Meydandalar! Seyirciyi içeri aldık, ama kapıyı kırarlarsa...", [])
	else:
		hud.show_dialog("Organizasyon Şefi Selin", "Sen Cemil Abi'nin söylediği kişisin, değil mi? Kurtlar bu gece kapıdan pay istiyor: bilet başına on lira. Vermezsek salonu basacaklarmış. Meydanda toplanıyorlar şu an. Güvenlik ekibim iyi ama kavga için değil, kontrol için.", [
			["Meydanı ben temizlerim.", func():
				Game.flags["a31_spawned"] = true
				main.territory.spawn_story_squad("Doğu", KONSER_MEYDAN, 5, "konser", 1, "kurt", true, true)
				mm.refresh_hint()]])
	return true

## ---------------------------------------------------------------- boss/yarış olayları
func _spawn_selim() -> void:
	main.territory.spawn_story_boss("selim", "Drift Selim", "Doğu", SELIM_POS, "bicak", "tabanca", 170.0, 3, 0, "kurt")

func _spawn_harun() -> void:
	main.territory.spawn_story_boss("harun", "Sessiz Harun", "Doğu", HARUN_POS, "sopa", "", 230.0, 3, 1, "kurt")

func _spawn_kenan() -> void:
	main.territory.spawn_story_boss("kenan", "Kurt Kenan", "Doğu", KENAN_POS, "bicak", "pompali", 210.0, 4, 2, "kurt", true)

func _spawn_sedat() -> void:
	main.territory.spawn_story_boss("sedat", "Topal Sedat", "Kuzey Yokuşu", SEDAT_POS, "bicak", "tabanca", 190.0, 3, 1, "cakal")

func _spawn_necmi2() -> void:
	var hq: Vector3 = _P("kiraathane") + Vector3(0, 0, -5.0)
	var b: GangMember = main.territory.spawn_story_boss("necmi2", "Çakal Necmi", "Yokuşbaşı", hq, "bicak", "altipatlar", 230.0, 4, 2, "cakal", false)
	# Necmi'nin etrafına kıraathane önünde Yokuşbaşı kalıntıları: hepsi birlikte dalga 1
	if not f("a49_crowd"):
		Game.flags["a49_crowd"] = true
	# v0.42.2: grup binanın arkasında (duvarın öbür yanında) doğuyordu; yorumda yazdığı gibi kıraathanenin önüne alındı
	main.territory.spawn_story_squad("Yokuşbaşı", hq + Vector3(0, 0, 9.0), 5, "kiraathane", 1, "cakal", false, false)
	main.territory.final_zone = "Yokuşbaşı"
	main.territory.final_left = maxi(0, main.territory.FINAL_MAX - main.territory.zone_alive("Yokuşbaşı").size())
	if b != null:
		b.say("Hırt'ın torunu! Gel bakalım!", 2.5)

func on_race_done(t: float) -> void:
	if s() != 27 or not f("a27_talked") or f("a27_won"):
		return
	if t <= RACE_LIMIT:
		Game.flags["a27_won"] = true
		Game.add_money(600, "Selim'le bahis")
		main.hud.show_notify("Selim'in rekorunu kırdın (%.1f sn)! Paddock'ta Selim'le konuş." % t)
	else:
		main.hud.show_notify("%.1f sn. Selim'in süresi %d sn — tekrar dene." % [t, int(RACE_LIMIT)])
	mm.refresh_hint()

func on_boss_down(id: String) -> bool:
	match id:
		"selim":
			main.hospital.admit("selim", 3)
			if s() == 28:
				Game.change_rep(0, 8)
				Game.add_money(500, "Selim'in cebinden")
				set_stage(29)
			return true
		"harun":
			main.hospital.admit("harun", 3)
			if s() == 33:
				Game.change_rep(0, 10)
				set_stage(34)
			return true
		"kenan":
			main.hospital.admit("kenan", 9999)
			if s() == 35:
				_disband("kurt", "Kenan düştü! Dağılın!")
				Game.add_money(2500, "Kurt Kenan'ın kasası")
				Game.change_rep(6, 20)
				main.territory.final_left = -1
				set_stage(36)
				main.hud.show_dialog("Doğu'nun Hâkimi", "Kurt Kenan kontrol kulesinin dibinde yere serildi. Pompalısı pistin asfaltında kaldı. Mezat salonu, pist, otopark, konser meydanı... Doğu Kurtları dağıldı.\n\nAma Kara Cemil seni ocağa çağırıyor. Sesi hiç iyi gelmiyor.", [["Ocağa gidiyorum.", Callable()]])
			return true
		"sedat":
			main.hospital.admit("sedat", 3)
			if s() == 45:
				Game.change_rep(0, 10)
				set_stage(46)
			return true
		"necmi2":
			main.hospital.admit("necmi2", 9999)
			if s() == 49:
				_finale3()
			return true
	return false

func _disband(gang: String, line: String) -> void:
	for g in main.territory.members.duplicate():
		if is_instance_valid(g) and not g.is_neutralized() and g.boss_id == "" and g.gang == gang:
			g.say(line, 2.0)
			g.disband = true
			g._flee_from = main.player.global_position
			g.set_state(NPC.S.FLEE)
			g.always_hostile = false

func _finale3() -> void:
	Game.flags["sehir_hakimi"] = true
	main.territory.final_left = -1
	for z in Game.zones:
		Game.zones[z] = "biz"
	Game.zones_changed.emit()
	_disband("cakal", "Necmi abi düştü! Kaçın!")
	_disband("kartal", "Bitti! Dağılın!")
	_disband("kurt", "Bitti! Dağılın!")
	Game.add_money(5000, "Necmi'nin kaçış parası")
	Game.change_rep(10, 30)
	Game.flags["m_stage"] = END_STAGE
	mm.refresh_hint()
	main.hud.show_dialog("Şehrin Hâkimi", "Çakal Necmi ikinci kez kıraathanenin önünde yere serildi. Bu sefer ambulansın önünde iki polis arabası vardı; Komiser Sancak kelepçeyi kendi taktı.\n\nOcakta Necati, kolu sarılı, ilk çayı dedenin masasına koydu. Kara Cemil masanın başında, kırmızı montuyla, hiçbir şey demeden uzun uzun baktı.\n\nMahalle, Bulvar, Doğu... Sokaklar artık tek bir adı biliyor, ama o ad artık haraç değil, söz demek:\n\nHırt. Şehrin Hâkimi.", [["Ocak bizim. Şehir bizim.", Callable()]])
	main.call_deferred("autosave")

## ---------------------------------------------------------------- süreç
var _t: = 0.0
func process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.5
	_sync_people()
	var st: = s()
	if st < ACT3_START or st >= END_STAGE:
		return
	var pp: = _pp()
	var T = main.territory
	match st:
		26:
			if f("a26_spawned") and not f("a26_done") and _alive("mezat") == 0:
				Game.flags["a26_done"] = true
				Game.change_rep(4, 6)
				main.hud.show_notify("Tahsildarlar yerde! Fikret'e dön.")
				mm.refresh_hint()
		30:
			if not f("a30_spawned") and _night() and pp.distance_to(ROOF_C) < 30.0 and pp.y > 6.0:
				Game.flags["a30_spawned"] = true
				var sq: Array = T.spawn_story_squad("Doğu", ROOF_C, 5, "cati", 2, "kurt", true, false)
				main.hud.show_notify("Çanta el değiştiriyor! Kurtları indir!")
				Sfx.play("alarm", -4.0, 0.9)
				mm.refresh_hint()
			elif f("a30_spawned") and _alive("cati") == 0:
				Game.add_money(1500, "Kurtların para çantası")
				Game.change_rep(2, 8)
				main.hud.show_notify("Para çantası senin! (+1500 ₺)")
				set_stage(31)
			elif f("a30_spawned"):
				mm.refresh_hint()
		31:
			if f("a31_spawned") and not f("a31_done") and _alive("konser") == 0:
				Game.flags["a31_done"] = true
				main.hud.show_notify("Meydan temiz! Selin'e dön.")
				mm.refresh_hint()
			elif f("a31_spawned") and not f("a31_done"):
				mm.refresh_hint()
		32:
			if not f("a32_spawned") and pp.distance_to(DOGU_PARK) < 45.0:
				Game.flags["a32_spawned"] = true
				T.spawn_story_squad("Doğu", DOGU_PARK, 6, "dpark", 1, "kurt", true, true)
				mm.refresh_hint()
			elif f("a32_spawned") and _alive("dpark") == 0 and not T.mission_wave_active():
				Game.change_rep(6, 6)
				main.hud.show_notify("Doğu Parkı temiz! Esnaf rahat nefes aldı.")
				set_stage(33)
				_spawn_harun()
			elif f("a32_spawned"):
				mm.refresh_hint()
		33, 35, 45, 49:
			mm.refresh_hint()
		38:
			if not f("a38_spawned") and pp.distance_to(_P("cemil")) < 30.0:
				Game.flags["a38_spawned"] = true
				T.spawn_story_squad("Sanayi", _P("cemil") + Vector3(0, 0, -10.0), 6, "ocak", 2, "cakal", true, true)
				main.hud.show_notify("Çakallar ocağın önünde! Ocağı koru!")
				Sfx.play("alarm", -3.0, 0.9)
				mm.refresh_hint()
			elif f("a38_spawned") and _alive("ocak") == 0 and not T.mission_wave_active():
				main.hospital.admit("necati", 2)
				Game.change_rep(4, 8)
				main.hud.show_dialog("Kara Cemil", "Ocak ayakta... Ama Necati vuruldu. Omzundan. Ambulans aldı, hastanede. Git yanında ol; bir şey görmüş olabilir.", [
					["Hastaneye gidiyorum.", func(): set_stage(39)]])
				Game.flags["m_stage"] = 39
			elif f("a38_spawned"):
				mm.refresh_hint()
		40:
			if not f("a40_spawned") and pp.distance_to(_P("depo")) < 40.0:
				Game.flags["a40_spawned"] = true
				T.spawn_story_squad("Yokuşbaşı", _P("depo") + Vector3(0, 0, -8.0), 6, "depo", 2, "cakal", true, true)
				mm.refresh_hint()
			elif f("a40_spawned") and _alive("depo") == 0 and not T.mission_wave_active():
				Game.add_money(700, "Depodaki sandıklar")
				main.hud.show_dialog("Depo", "Depoda Necmi'nin eski defterinin yırtılmış son sayfası duruyor. Üstünde üç kelime: \"PAZARYERİ — CUMA — HEPSİ\". Kartalların artıkları da onunla.", [
					["Hatice'yi uyarmalıyım.", func(): set_stage(41)]])
				Game.flags["m_stage"] = 41
			elif f("a40_spawned"):
				mm.refresh_hint()
		42:
			if f("a42_spawned") and not f("a42_done") and _alive("kusatma") == 0 and not T.mission_wave_active():
				Game.flags["a42_done"] = true
				main.hud.show_notify("Pazar kurtuldu! Hatice'ye dön.")
				mm.refresh_hint()
			elif not f("a42_done"):
				mm.refresh_hint()
		44:
			var door: Vector3 = main.world.shops["kuyumcu"]["door_out"]
			if not f("a44_spawned") and _night() and pp.distance_to(door) < 35.0:
				Game.flags["a44_spawned"] = true
				T.spawn_story_squad("Çarşıbaşı", _kuyumcu_out(), 5, "kuyumcu2", 2, "cakal", true, false, true)   # v0.65: tam 5 düşman, tek dalga, dağınık güvenli noktalar
				main.hud.show_notify("Necmi'nin adamları kuyumcunun önünde!")
				Sfx.play("alarm", -4.0, 0.9)
				mm.refresh_hint()
			elif f("a44_spawned") and _alive("kuyumcu2") == 0 and not T.mission_wave_active():
				Game.add_money(1000, "Kuyumcu Zafer'in teşekkürü")
				Game.change_rep(6, 6)
				main.hud.show_notify("Kuyumcu kurtuldu! Şimdi sıra Topal Sedat'ta.")
				set_stage(45)
				_spawn_sedat()
			elif f("a44_spawned"):
				mm.refresh_hint()
		48:
			if fmod(Time.get_ticks_msec() / 1000.0, 3.0) < 0.5:
				mm.refresh_hint()

## Hikâye kişilerinin görünürlüğü (Selim yalnız 27'de, Haydar 43'ten sonra parkta)
func _sync_people() -> void:
	var ep: Dictionary = main.extra_people
	var st: = s()
	_show(ep.get("act_selim"), st == 27)
	_show(ep.get("act_haydar"), st >= 43)
	_show(ep.get("act_husamettin"), (st == 11 and not f("m11_done")) or st == 47)

func _show(ip: Node, on: bool) -> void:
	if ip == null or not is_instance_valid(ip):
		return
	if ip.visible != on:
		ip.visible = on
	if ip.get("interact") != null and is_instance_valid(ip.interact):
		ip.interact.enabled = on

## Yükleme sonrası: dövüş aşamasındaysa boss/grupları geri getir
func on_populate() -> void:
	var st: = s()
	match st:
		26:
			if f("a26_spawned") and not f("a26_done"):
				main.territory.spawn_story_squad("Doğu", _P("acik_artirma") + Vector3(3.0, 0, -6.0), 4, "mezat", 0, "kurt", false, false)
		28: _spawn_selim()
		30: Game.flags["a30_spawned"] = false
		31:
			if f("a31_spawned") and not f("a31_done"):
				main.territory.spawn_story_squad("Doğu", KONSER_MEYDAN, 5, "konser", 1, "kurt", false, true)
		32: Game.flags["a32_spawned"] = false
		33: _spawn_harun()
		35: _spawn_kenan()
		38: Game.flags["a38_spawned"] = false
		40: Game.flags["a40_spawned"] = false
		42:
			if f("a42_spawned") and not f("a42_done"):
				main.territory.spawn_story_squad("Pazaryeri", mm._south_pos("hatice") + Vector3(0, 0, 5.0), 6, "kusatma", 1, "kartal", false, true)
		44: Game.flags["a44_spawned"] = false
		45: _spawn_sedat()
		49: _spawn_necmi2()
