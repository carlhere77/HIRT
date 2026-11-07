class_name PoliceStation
extends Node




var main: Node
var staff: Dictionary = {}
var door: StaticBody3D
var board: Label3D
var locked: = false
var _release_t: = -1.0
var _pass_t: = 0.0
var _restrict_t: = 0.0
var _warned: = false
var _board_t: = 0.0
const O: = InteriorBuilder.PD_O

const STAFF: = {
	"nobetci": {"ad": "Nöbetçi Memur Kadir", "kind": "devriye", "pos": Vector3(-3.0, 0, 1.15), "yaw": 0.0, "pose": ""}, 
	"kapi": {"ad": "Memur Sinan", "kind": "devriye", "pos": Vector3(2.55, 0, 0.6), "yaw": 0.0, "pose": ""}, 
	"yazici": {"ad": "Memur Gül", "kind": "devriye", "pos": Vector3(-4.0, 0, -0.42), "yaw": PI, "pose": "sit_hold", "female": true}, 
	"ic_devriye": {"ad": "Başkomiser Yardımcısı Okan", "kind": "sivil", "pos": Vector3(-2.0, 0, -3.4), "yaw": - PI * 0.5, "pose": "", 
		"route": [Vector3(-2.0, 0, -3.4), Vector3(-8.5, 0, -3.4), Vector3(-8.5, 0, 0.2), Vector3(-2.0, 0, 0.2)]}, 
	"komiser": {"ad": "Komiser Ahmet Sancak", "kind": "komiser", "pos": Vector3(8.0, 0, -7.45), "yaw": 0.0, "pose": "sit_hold"}, 
	"cevdet": {"ad": "Sarhoş Cevdet", "kind": "sivil_mahkum", "pos": Vector3(10.7, 0, 8.45), "yaw": PI, "pose": "sit"}, 
	"tayfur": {"ad": "Çakal Tayfur", "kind": "cakal_mahkum", "pos": Vector3(8.1, 0, 4.0), "yaw": PI, "pose": ""}, 
	# v0.26 operasyon kanadı
	"eda": {"ad": "Teknisyen Eda", "kind": "sivil", "pos": Vector3(14.3, 0, 5.1), "yaw": - PI * 0.5, "pose": "sit_hold", "female": true},
	"murat": {"ad": "Komiser Yardımcısı Murat", "kind": "sivil", "pos": Vector3(19.2, 0, -4.4), "yaw": - PI * 0.5, "pose": ""},
	"ferdi": {"ad": "Yankesici Ferdi (şüpheli)", "kind": "sivil_mahkum", "pos": Vector3(14.8, 0, -6.15), "yaw": 0.0, "pose": "sit"},
	"zeynep": {"ad": "K-9 Polisi Zeynep", "kind": "devriye", "pos": Vector3(21.6, 0, -0.7), "yaw": PI * 0.5, "pose": "", "female": true},
}

func setup(m: Node) -> void :
	main = m
	door = main.world.get_meta("cell_door")
	board = main.world.get_meta("wanted_board")
	for pid in STAFF:
		var d: Dictionary = STAFF[pid]
		var look: = _look(str(d["kind"]), d.get("female", false))
		var spot: = {"pos": O + d["pos"], "yaw": d["yaw"], "pose": d["pose"]}
		if d.has("route"):
			spot["route"] = (d["route"] as Array).map( func(p): return O + p)
		var p: = IndoorPerson.new()
		p.setup(pid, d["ad"], look, {"main": spot}, [[0.0, "main"]])
		p.player = main.player
		p.mumbles = _mumbles(pid)
		main.add_child(p)
		p.interact = Interactable.create(p, Vector3(0, 1.0, 0), 1.4, "Konuş: " + str(d["ad"]), "indoor", p)
		p.update_schedule(0.0, true)
		p.said.connect( func(who, t): _on_said(who, t))
		staff[pid] = p
	Interactable.create(main, main.world.points["pd_desk"] + Vector3(0, 1, 0), 1.3, "Nöbetçi memurla konuş", "pd_desk")
	Interactable.create(main, main.world.points["pd_exit"] + Vector3(0, 1, 0), 1.3, "Dışarı çık", "pd_exit")
	Interactable.create(main, main.world.points["pd_door_out"] + Vector3(0, 1, 0), 1.6, "Emniyet Müdürlüğü'ne gir", "pd_enter")
	var P: Dictionary = main.world.points
	for pair in [["pd_kamera", "Kamera kayıtları / operasyon ekranı"], ["pd_gozlem", "Aynalı camdan sorguyu izle"], ["pd_cephanelik", "Cephanelik · ruhsat bürosu"],
			["pd_delil", "Delil odası"], ["pd_k9", "Karabaş'ı sev"]]:
		if P.has(pair[0]):
			Interactable.create(main, P[pair[0]] + Vector3(0, 1, 0), 1.3, pair[1], pair[0])
	set_door(true)

func _on_said(who: IndoorPerson, t: String) -> void :
	if main._started and who.global_position.distance_to(main.player.global_position) < 12.0:
		main.hud.show_subtitle(who.display_name, t)

func _look(kind: String, female: bool) -> Dictionary:
	var lk: Dictionary
	match kind:
		"komiser":
			lk = {"style": "suit", "top": Color(0.14, 0.15, 0.19), "bottom": Color(0.14, 0.15, 0.19), "accent": Color(0.45, 0.08, 0.1), 
				"hair": "short", "hair_col": Color(0.42, 0.4, 0.38), "stubble": false, "beard": false, "age": "orta", "build": 1.12, "shoes": "dress", "nose": 1.15}
		"sivil_mahkum":
			lk = {"style": "coat", "top": Color(0.35, 0.3, 0.22), "bottom": Color(0.2, 0.2, 0.22), "hair": "bald", "beard": true, 
				"hair_col": Color(0.35, 0.3, 0.28), "age": "orta", "build": 1.2, "shoes": "dress", "nose": 1.35}
		"cakal_mahkum":
			lk = {"style": "puffer", "top": Color(0.85, 0.75, 0.1), "bottom": Color(0.05, 0.05, 0.06), "hair": "fade", "stubble": true, 
				"hair_col": Color(0.07, 0.05, 0.04), "skinny": true, "build": 1.0}
		_:
			lk = (PoliceSystem.LOOKS.get(kind, PoliceSystem.LOOKS["devriye"]) as Dictionary).duplicate()
	if female:
		lk["gender"] = "f"
		lk["stubble"] = false
		lk["build"] = 0.95
	lk["skin"] = People.SKINS[absi(hash(kind + str(female))) % People.SKINS.size()]
	return lk

func _mumbles(pid: String) -> Array:
	match pid:
		"nobetci": return ["Sıradaki!", "Dilekçeler sağdaki masaya.", "Abi telsiz çekmiyor yine...", "Merkez, merkez, anlaşıldı."]
		"kapi": return ["Personel dışında girilmez.", "Cebindekileri tepsiye koy.", "Kemer, anahtar, telefon..."]
		"yazici": return ["Tutanak tutanak tutanak...", "Bu yazıcı yine kâğıt sıkıştırdı!", "Adı, soyadı, baba adı..."]
		"ic_devriye": return ["Kamera kayıtları geldi mi?", "Sanayideki olayın dosyası nerede?", "Çakalların ulakları yine görülmüş."]
		"komiser": return ["Hmm...", "Bu dosyayı kim kapattı?", "Çayımı tazeleyin."]
		"cevdet": return ["Ben bir şey yapmadım memur bey! Sadece şarkı söylüyordum...", "Hık! Ev nerede, burası neresi?", "Annem beni bekler..."]
		"tayfur": return ["Necmi abi beni buradan çıkarır, görürsün.", "Ne bakıyorsun lan?", "Yokuşbaşı'nın çocuğuyum ben!"]
	return []


func inside() -> bool:
	var p: Vector3 = main.player.global_position
	return absf(p.x - O.x) < 13.0 and absf(p.z - O.z) < 10.0

func _local(p: Vector3) -> Vector3:
	return p - O

func set_door(open: bool) -> void :
	if door == null:
		return
	for c in door.get_children():
		if c is CollisionShape3D:
			c.disabled = open
	var target: = O + Vector3(5.5 + (1.2 if open else 0.0), 1.6, 3.5 + (-0.15 if open else 0.0))
	if door.is_inside_tree() and DisplayServer.get_name() != "headless":
		door.create_tween().tween_property(door, "position", target, 0.8)
	else:
		door.position = target


func enter() -> void :
	Sfx.play("door", -6.0)
	main.player.teleport(main.world.points["pd_spawn"], PI)
	main.cam.snap_behind(0.0)
	_refresh_board()
	if Game.equipped != "":
		Game.equip("")
		main.hud.show_notify("Güvenlik: silahını X-ray'den geçirip çantana koydun.")
	if Game.wanted > 0:
		var n: IndoorPerson = staff["nobetci"]
		n.face_player(6.0)
		n.say("Dur! Sen arananlar listesindesin!", 3.0)
		main.hud.show_dialog(n.display_name, "Fotoğrafın panoda asılı delikanlı. Ya şimdi teslim olursun, cezan da yarı yarıya iner... ya da kapıdan çıkarsın, peşine bütün ekipleri takarım.", [
			["Teslim ol (ceza ve süre yarıya iner, silahına el konmaz)", func(): main.police.arrest_player(null, true)], 
			["Kaç! (aranma artar)", func():
				exit_station()
				Game.add_wanted(1, "Emniyetten kaçtın!")
				main.police.last_seen = main.player.global_position
				main.police.last_seen_t = 0.0]])

func exit_station() -> void :
	Sfx.play("door", -6.0)
	main.player.teleport(main.world.points["pd_door_out"] + Vector3(0, 0.2, -0.6), PI)
	main.cam.snap_behind(0.0)
	_restrict_t = 0.0
	_warned = false


func lock_in_cell(text: String) -> void :
	locked = true
	set_door(false)
	main.player.teleport(main.world.points["pd_cell"], PI)
	main.cam.snap_behind(0.0)
	_release_t = 2.5
	_refresh_board()
	main.hud.show_dialog("Gözaltı — Nezarethane", text + "\n\nDemir kapı arkandan kilitlendi. Yan hücreden biri horluyor...", [["Bekle...", Callable()]])

func release() -> void :
	main.police.clear_arrest_state()
	_restrict_t = 0.0
	_warned = false
	locked = false
	_release_t = -1.0
	set_door(true)
	_pass_t = 90.0
	Sfx.play("door", -4.0, 0.7)
	var k: IndoorPerson = staff["kapi"]
	k.say("Çık bakalım, serbestsin. Bir daha burada görmeyeyim seni!", 3.5)
	main.hud.show_notify("Hücre kapısı açıldı. Danışmadan geçip dışarı çıkabilirsin.")


func process(delta: float) -> void :
	if locked:
		if not main.hud.dialog_open():
			_release_t -= delta
			if _release_t <= 0.0:
				release()
		return
	if not inside():
		return
	_board_t -= delta
	if _board_t <= 0.0:
		_board_t = 2.0
		_refresh_board()
	_pass_t -= delta
	var lp: = _local(main.player.global_position)
	var in_lobby: = InteriorBuilder.PD_LOBBY.has_point(Vector2(lp.x, lp.z))
	if in_lobby or _pass_t > 0.0 or main.hud.dialog_open():
		_restrict_t = maxf(0.0, _restrict_t - delta)
		if _restrict_t <= 0.0:
			_warned = false
		return
	_restrict_t += delta
	if not _warned:
		_warned = true
		var g: IndoorPerson = staff["kapi"]
		g.face_player(3.0)
		g.say("Hop! Personel dışında giremezsin, geri çık!", 3.0)
		main.hud.show_notify("Personel alanı! Hemen danışmaya dön yoksa gözaltına alınırsın.")
	if _restrict_t > 4.0:
		_restrict_t = 0.0
		Game.add_wanted(1, "Emniyette izinsiz alana girdin!")
		main.police.arrest_player(null)

func _refresh_board() -> void :
	if board == null:
		return
	var lines: Array = []
	var po: Node = main.police
	if Game.wanted > 0 or (po.suspect_outfit != "" and po.suspicion > 10.0):
		var od: String = Game.OUTFITS.get(po.suspect_outfit if po.suspect_outfit != "" else Game.outfit, {"ad": "?"})["ad"]
		lines.append("ŞÜPHELİ: %s giyen genç erkek. %s" % [od, "ARANIYOR ★%d" % Game.wanted if Game.wanted > 0 else "Şüphe: %%%d" % int(po.suspicion)])
	if Game.zones.get("Yokuşbaşı", "") == "cakal":
		lines.append("ÇAKAL NECMİ — Yokuşbaşı. Gasp, yaralama.")
	lines.append("KAYIP KEDİ \"Pamuk\" — çarşı civarı.")
	board.text = "\n\n".join(lines)


func talk(pid: String) -> void :
	var p: IndoorPerson = staff.get(pid)
	if p == null:
		return
	p.face_player(5.0)
	match pid:
		"nobetci": desk()
		"komiser": _komiser()
		"kapi": main.hud.show_dialog(p.display_name, ["Turnikeden geçmek yok. İşin varsa danışmaya.", "Geçen hafta biri buraya bıçakla girmeye çalıştı, X-ray öttü. Hâlâ içeride.", "Komiser bey toplantıda, rahatsız etme."].pick_random(), [])
		"yazici": main.hud.show_dialog(p.display_name, ["Dilekçe mi vereceksin? Önce danışmadan sıra numarası al.", "Mahallenizden her gün üç tutanak geliyor, yoruldum artık.", "Sen o Sanayi'deki çocuklardan değil misin? Hmm..."].pick_random(), [])
		"ic_devriye": main.hud.show_dialog(p.display_name, ["Seni tanıyorum. Kara Cemil'in yanında dolaşan çocuk. Ayağını denk al.", "Sivil ekiplerimiz mahallede. Göremezsin ama onlar seni görür.", "Bir gün sen de bu koridordan kelepçeyle geçeceksin, bak gör."].pick_random(), [])
		"eda": _cameras()
		"murat": main.hud.show_dialog(p.display_name, ["Ferdi üç gündür aynı hikâyeyi anlatıyor. Ama arada bir doğru laf kaçırıyor.", "Aynalı cam, abi. O bizi görmüyor, biz onu görüyoruz.", "Kartallarla Çakallar arasındaki her kavga buraya dosya olarak gelir."].pick_random(), [])
		"ferdi": main.hud.show_dialog(p.display_name, ["Ben bir şey yapmadım amirim! Cüzdan yerdeydi!", "Avukatım gelmeden konuşmam.", "Sen polis değilsin... Ne bakıyorsun?"].pick_random(), [])
		"zeynep": main.hud.show_dialog(p.display_name, ["Karabaş geçen ay Yokuşbaşı'nda iki kilo şey buldu, söylemeyeyim.", "Köpeğe yemek vermeyin lütfen, diyette.", "K-9 birimi mahallede devriyede; çanta taşıyanlara dikkat ederiz."].pick_random(), [])
		"cevdet": main.hud.show_dialog(p.display_name, ["Kardeşim bir sigaran var mı? Yok mu... Peki, peki.", "Dün gece düğündeydim... Davul vardı... Sonra burası.", "Memur bey beni bırakın, karım beni zaten öldürecek!"].pick_random(), [])
		"tayfur":
			var t: = "Gülme lan! Necmi abi bizi buradan bir gecede çıkarır."
			if Game.flags.get("hakim", false):
				t = "Necmi abiyi devirmişsin ha... Yokuşbaşı sana kalmaz. Ben çıkınca görüşeceğiz."
			elif int(Game.flags.get("m_stage", 0)) >= 9:
				t = "Ulakları sen mi indiriyorsun? Kapıdaki çocuklar seni bekliyor, haberin olsun."
			main.hud.show_dialog(p.display_name, t, [])


func desk() -> void :
	var n: IndoorPerson = staff["nobetci"]
	n.face_player(6.0)
	var po: Node = main.police
	var text: = "Buyur, ne istiyorsun? İfade, dilekçe, kayıp... Sıra var, kısa kes."
	if Game.wanted > 0:
		text = "Sen aranıyorsun! Elleri görebileceğim yerde tut."
	elif po.suspicion >= 30.0:
		text = "Senin adın bugün telsizde birkaç kez geçti. Anlatacağın bir şey var mı?"
	var ch: Array = []
	if Game.wanted > 0:
		ch.append(["Teslim ol (ceza ve süre yarıya iner)", func(): po.arrest_player(null, true)])
	elif po.suspicion >= 10.0 or po.suspect_outfit != "":
		ch.append(["İfade ver, adını temize çıkar (100 ₺ harç)", func():
			if Game.spend(100):
				po.suspicion = maxf(0.0, po.suspicion - 50.0)
				po.suspect_outfit = ""
				po.incidents = po.incidents.filter( func(i): return i["day"] >= Game.day)
				Game.day_time = fmod(Game.day_time + 1.0, 24.0)
				main.hud.show_dialog(n.display_name, "Bir saat ifade verdin. Tutanağı imzaladın; şimdilik şüpheli değilsin. (Polis şüphesi azaldı.)", [])])
	var em: Array = Game.flags.get("emanet", [])
	if not em.is_empty():
		var cost: = 80 * em.size()
		ch.append(["Emanetteki eşyalarımı istiyorum (%d ₺)" % cost, func():
			if Game.wanted > 0:
				return
			if Game.spend(cost):
				for id in em:
					Game.add_item(id, 1, true)
				Game.flags["emanet"] = []
				main.hud.show_dialog(n.display_name, "İmzala şurayı. %s. Bir daha ruhsatsız bir şeyle yakalanırsan hâkim karşısına çıkarsın." % ", ".join(em.map( func(i): return Game.ITEMS[i]["ad"])), [])])
	ch.append(["Kayıp ilanı / bilgi", func():
		main.hud.show_dialog(n.display_name, ["Kayıp kedi mi? Panoda \"Pamuk\" diye bir ilan var, çarşı tarafında görülmüş.", "Mahallede bir sorun olursa 155'i ara. Ama sen arama, sen sorunun kendisisin.", "Ehliyet işleri ikinci katta... Asansör bozuk."].pick_random(), [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(n.display_name, text, ch)

# ------------------------------------------------------------------ v0.26 operasyon kanadı
func ops(action: String) -> void :
	match action:
		"pd_kamera": _cameras()
		"pd_gozlem": _interrogation()
		"pd_cephanelik": _armory()
		"pd_delil": main.hud.show_dialog("Delil Odası", "Numaralı dolaplarda poşetlenmiş bıçaklar, sopalar, bir çanta dolusu sahte saat... Emanetteki eşyalarını almak istiyorsan nöbetçi memura git.", [])
		"pd_k9":
			Game.regen_stamina(5.0)
			main.hud.show_notify("Karabaş kuyruğunu salladı. Zeynep: \"Isırmaz, ama koklarsa bilir.\"")

func _cameras() -> void :
	var po: Node = main.police
	var lines: PackedStringArray = []
	lines.append("Aranma seviyesi: %s" % ("★".repeat(Game.wanted) if Game.wanted > 0 else "yok"))
	lines.append("Senin hakkındaki şüphe: %%%d" % int(po.suspicion))
	if po.suspect_outfit != "":
		lines.append("Kameralarda tarif edilen kıyafet: %s" % Game.OUTFITS.get(po.suspect_outfit, {"ad": "?"})["ad"])
	var today: int = po.incidents.filter( func(i): return int(i.get("day", -1)) == Game.day).size()
	lines.append("Bugün kayda giren olay: %d" % today)
	var owners: = {"biz": [], "cakal": [], "kartal": []}
	for z in Game.zones:
		var ow: String = Game.zones[z]
		if owners.has(ow):
			(owners[ow] as Array).append(z)
	lines.append("Suç haritası — Hırt: %s · Çakallar: %s · Kartallar: %s" % [", ".join(owners["biz"]) if not owners["biz"].is_empty() else "-", ", ".join(owners["cakal"]) if not owners["cakal"].is_empty() else "-", ", ".join(owners["kartal"]) if not owners["kartal"].is_empty() else "-"])
	var ch: Array = []
	if po.suspect_outfit != "":
		ch.append(["Eda'ya sor: \"Bu görüntüler kimde?\"", func(): main.hud.show_dialog("Teknisyen Eda", "Kıyafet tarifi tüm ekiplerde. Benden duymadın ama... üstünü değiştiren adamı kamera tanımaz.", [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog("Operasyon Merkezi · Kamera Duvarı", "\n".join(lines), ch)

const RUMORS: = [
	"Ferdi: \"Kartalların kasası Yeşilevler'deki yönetim binasında, yemin ederim!\"",
	"Ferdi: \"Müzayedeye Rıfat'ın adamları gelir, fiyatı kasten şişirirler.\"",
	"Ferdi: \"Sanayi'de Kemal usta boyadığı arabayı polise söylemez, herkes bilir.\"",
	"Ferdi: \"Doğu Pisti'nde gece yarışları var, bahisler büyük oynanıyor.\"",
	"Ferdi: \"Kuyumcu Zafer'in kasası gece 23'te kapanır, ondan sonra kimse yok.\"",
	"Ferdi: \"Hastanede yatan başkanların adamları başsız kalır, kolay dağılır.\"",
	"Ferdi: \"Şahin Motors kredide üç gün geciken arabayı çeker, acımaz.\"",
]

func _interrogation() -> void :
	var tip: String = RUMORS[(Game.day * 3 + int(Game.day_time)) % RUMORS.size()]
	var extra: = ""
	var terr = main.get("territory")
	if terr != null:
		for z in Game.zones:
			if Game.zones[z] in ["cakal", "kartal"]:
				extra = "\nMurat (not alırken): \"%s'da şu an %d adam var diyor. Doğru mu, bakacağız.\"" % [z, terr.zone_alive(z).size()]
				break
	main.hud.show_dialog("Gözlem Odası", "Aynalı camın arkasında Komiser Yardımcısı Murat, sorgudaki Yankesici Ferdi'yi dinliyor.\n\n%s%s" % [tip, extra], [])

func _armory() -> void :
	var has: = bool(Game.flags.get("ruhsat", false))
	var text: = "Cephanelik yetkisize kapalı. Yandaki büroda silah taşıma ruhsatı başvurusu alınıyor (tabanca ve altıpatlar için)."
	if has:
		text = "Ruhsatın var. Tabancanı ya da altıpatlarını taşıyabilirsin; ama ateş edersen ruhsat seni kurtarmaz."
	var ch: Array = []
	if not has:
		ch.append(["Ruhsat başvurusu yap (2500 ₺)", func(): _apply_license()])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog("Ruhsat Bürosu", text, ch)

func _apply_license() -> void :
	var po: Node = main.police
	var arrests: = int(Game.flags.get("arrests", 0))
	if Game.wanted > 0 or po.suspicion >= 10.0 or arrests >= 2:
		main.hud.show_dialog("Ruhsat Bürosu", "Sicilin temiz değil (aranma: %d, şüphe: %%%d, gözaltı: %d). Başvurun reddedildi." % [Game.wanted, int(po.suspicion), arrests], [])
		return
	if not Game.spend(2500, "Silah ruhsatı"):
		return
	Game.flags["ruhsat"] = true
	main.hud.show_dialog("Ruhsat Bürosu", "Parmak izin alındı, psikoteknik raporun dosyaya kondu. Ruhsatın onaylandı: artık tabanca ve altıpatları polis görse de taşıyabilirsin.", [])

func _komiser() -> void :
	var k: IndoorPerson = staff["komiser"]
	var st: = int(Game.flags.get("m_stage", 0))
	var text: = "Otur bakalım. Gençsin, önünde uzun bir yol var. Kara Cemil gibilerin peşine takılırsan o yol buradan geçer."
	if Game.flags.get("hakim", false):
		text = "Necmi'nin düştüğünü duydum. Mahallede artık senin sözün geçiyormuş... Benim de gözüm üzerinde. Kanun her zaman en son kazanır."
	elif st >= 11:
		text = "Kör Bedri'nin çay ocağının arkasında silah sattığını duydum. Ateşli silahla yakalanırsan seni kimse kurtaramaz, bilmiş ol."
	elif st >= 9:
		text = "Yokuşbaşı'nda bir şeyler kaynıyor. Çakalların ulakları geçiş kartı taşıyormuş. Biz de biliyoruz, merak etme."
	elif st >= 6:
		text = "Kasap Haydar hastanede, kaburgaları kırık. Şikâyetçi olmadı ama ben kimin yaptığını biliyorum."
	elif st >= 4:
		text = "Çarşıda kavga eksik olmuyor. Kim olduğunu biliyorum. Seni bir kere daha burada görmeyeyim."
	if int(Game.flags.get("arrests", 0)) >= 3:
		text += "\n\nDosyan kabardı: %d gözaltı. Bir sonrakinde savcılığa sevk ederim." % int(Game.flags.get("arrests", 0))
	var ch: Array = []
	var any_cakal: = false
	for z in Game.zones:
		if Game.zones[z] == "cakal":
			any_cakal = true
	if any_cakal and int(Game.flags.get("muhbir_day", -1)) != Game.day:
		ch.append(["Çakalları ihbar et (muhbirlik: şüphe sıfırlanır, sokak ünü düşer)", func():
			Game.flags["muhbir_day"] = Game.day
			main.police.suspicion = 0.0
			main.police.suspect_outfit = ""
			Game.change_rep(3, -4)
			main.hud.show_dialog(k.display_name, "Not aldım. Yokuşbaşı'na bir ekip gönderirim... Bu konuşma hiç olmadı, anlaşıldı mı? Sokakta duyulursa sana \"muhbir\" derler.", [])])
	ch.append(["Torpil iste: \"Abi dosyamı bir kapatsan...\" (500 ₺)", func():
		main.police.suspicion = minf(100.0, main.police.suspicion + 20.0)
		main.hud.show_dialog(k.display_name, "Rüşvet mi teklif ediyorsun bana? Çık dışarı! Bunu da dosyana yazıyorum. (Polis şüphesi arttı.)", [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(k.display_name, text, ch)
