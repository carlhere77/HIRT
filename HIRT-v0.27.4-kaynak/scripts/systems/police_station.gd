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
var hq: StationHQ   # v0.44.0
const O: = InteriorBuilder.PD_O

## v0.44.5: giriş katı yeniden tasarlandı; personel yeni plana göre yerleşti. Kapıdaki Memur Sinan kaldırıldı,
## yerine emanet memuru (silahlarımızı korur) ve nezarethane nöbetçisi geldi.
const STAFF: = {
	"nobetci": {"ad": "Nöbetçi Memur Kadir", "kind": "devriye", "pos": Vector3(0.0, 0, -1.75), "yaw": 0.0, "pose": ""},
	"yazici": {"ad": "Memur Gül (Gişe 1)", "kind": "devriye", "pos": Vector3(-7.4, 0, -2.1), "yaw": 0.0, "pose": "sit_hold", "female": true},
	"hakan": {"ad": "Memur Hakan (Gişe 2)", "kind": "devriye", "pos": Vector3(6.6, 0, -1.75), "yaw": 0.0, "pose": ""},
	"ic_devriye": {"ad": "Komiser Yardımcısı Okan", "kind": "sivil", "pos": Vector3(-10.0, 0, -3.4), "yaw": PI * 0.5, "pose": "",
		"route": [Vector3(-10.0, 0, -3.4), Vector3(10.6, 0, -3.4), Vector3(10.6, 0, -2.2), Vector3(-10.0, 0, -3.4)]},
	"komiser": {"ad": "Komiser Ahmet Sancak", "kind": "komiser", "pos": Vector3(9.0, 0, -8.85), "yaw": 0.0, "pose": "sit_hold"},
	"cevdet": {"ad": "Sarhoş Cevdet", "kind": "sivil_mahkum", "pos": Vector3(16.5, 0, 9.5), "yaw": PI, "pose": "sit"},
	"tayfur": {"ad": "Çakal Tayfur", "kind": "cakal_mahkum", "pos": Vector3(19.5, 0, 7.6), "yaw": PI, "pose": ""},
	"nezaret": {"ad": "Nezarethane Nöbetçisi Memur Kenan", "kind": "devriye", "pos": Vector3(13.8, 0, 1.9), "yaw": 0.0, "pose": "sit_hold"},
	"eda": {"ad": "Teknisyen Eda (kamera kayıt)", "kind": "sivil", "pos": Vector3(15.5, 0, -0.3), "yaw": 0.0, "pose": "sit_hold", "female": true},
	"murat": {"ad": "Komiser Yardımcısı Murat", "kind": "sivil", "pos": Vector3(18.4, 0, -7.0), "yaw": - PI * 0.5, "pose": ""},
	"ferdi": {"ad": "Yankesici Ferdi (şüpheli)", "kind": "sivil_mahkum", "pos": Vector3(14.5, 0, -7.6), "yaw": 0.0, "pose": "sit"},
	"zeynep": {"ad": "K-9 Polisi Zeynep", "kind": "devriye", "pos": Vector3(21.2, 0, -1.8), "yaw": PI * 0.5, "pose": "", "female": true},
	"bayram": {"ad": "Kantinci Bayram", "kind": "kantinci", "pos": Vector3(-20.5, 0, -9.2), "yaw": 0.0, "pose": ""},
	"selda": {"ad": "Komiser Yardımcısı Selda (TDP)", "kind": "sivil", "pos": Vector3(-14.5, 0, -8.6), "yaw": 0.0, "pose": "sit_hold", "female": true},
	"seda": {"ad": "Avukat Seda Kaya", "kind": "avukat", "pos": Vector3(-16.0, 0, 1.7), "yaw": - PI * 0.5, "pose": "sit", "female": true},
	"aysel": {"ad": "Aysel Teyze", "kind": "teyze", "pos": Vector3(-16.0, 0, 2.9), "yaw": - PI * 0.5, "pose": "sit", "female": true},
	"nuran": {"ad": "Temizlikçi Nuran", "kind": "temizlik", "pos": Vector3(-8.0, 0, 4.4), "yaw": PI * 0.5, "pose": "", "female": true,
		"route": [Vector3(-8.0, 0, 4.4), Vector3(8.0, 0, 4.4), Vector3(8.0, 0, 1.0), Vector3(-8.0, 0, 1.0)]},
	"ibrahim": {"ad": "İbrahim Amca", "kind": "vatandas_yasli", "pos": Vector3(-19.0, 0, 4.1), "yaw": - PI * 0.5, "pose": "sit"},
	"melek": {"ad": "Melek (şikâyetçi)", "kind": "vatandas_genc", "pos": Vector3(-19.0, 0, 6.5), "yaw": - PI * 0.5, "pose": "sit", "female": true},
	"cengiz": {"ad": "Memur Cengiz (dosyalar)", "kind": "devriye", "pos": Vector3(-6.0, 0, -3.4), "yaw": PI * 0.5, "pose": "",
		"route": [Vector3(-6.0, 0, -3.4), Vector3(10.6, 0, -3.4), Vector3(11.0, 0, -2.6), Vector3(13.0, 0, -2.6), Vector3(20.0, 0, -2.6), Vector3(13.0, 0, -2.6), Vector3(11.0, 0, -2.6), Vector3(10.6, 0, -3.4)]},
	"xray": {"ad": "Güvenlik Memuru Nazlı (X-ray)", "kind": "devriye", "pos": Vector3(-3.45, 0, 8.2), "yaw": PI * 0.5, "pose": "sit_hold", "female": true},
	"emanetci": {"ad": "Emanet Memuru Rıza", "kind": "devriye", "pos": Vector3(3.0, 0, 8.5), "yaw": - PI * 0.5, "pose": ""},
	"tolga": {"ad": "Muhabir Tolga", "kind": "muhabir", "pos": Vector3(-6.0, 0, 5.4), "yaw": PI * 0.5, "pose": ""},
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
	for pair in [["pd_kamera", "Kamera kayıtları / operasyon ekranı"], ["pd_gozlem", "Aynalı camdan sorguyu izle"], ["pd_cephanelik", "Gişe 2 · silah ruhsatı başvurusu"],
			["pd_delil", "Delil odası"], ["pd_k9", "Karabaş'ı sev"], ["pd_sira", "Sıra numarası al"], ["pd_pano", "Duyuru panosunu oku"]]:
		if P.has(pair[0]):
			Interactable.create(main, P[pair[0]] + Vector3(0, 1, 0), 1.3, pair[1], pair[0])
	set_door(true)
	# v0.44.0: yeni katlar (otopark, müdürlük, operasyon merkezi)
	hq = StationHQ.new()
	hq.name = "EmniyetKatlari"
	add_child(hq)
	hq.setup(main, self)

func _on_said(who: IndoorPerson, t: String) -> void :
	if main._started and absf(who.global_position.y - main.player.global_position.y) < 3.0 and who.global_position.distance_to(main.player.global_position) < 12.0:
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
		"kantinci":
			lk = {"style": "shirt", "top": Color(0.95, 0.95, 0.93), "bottom": Color(0.2, 0.2, 0.22), "apron": true, "hair": "kasket", "pala": true,
				"hair_col": Color(0.3, 0.28, 0.26), "age": "yasli", "build": 1.15, "belly": 0.5, "shoes": "dress", "nose": 1.4}
		"avukat":
			lk = {"style": "suit", "top": Color(0.12, 0.12, 0.14), "bottom": Color(0.12, 0.12, 0.14), "hair": "topuz", "hair_col": Color(0.25, 0.15, 0.08),
				"age": "orta", "build": 0.95, "shoes": "dress", "glasses": "read", "accent": Color(0.85, 0.85, 0.88)}
		"teyze":
			lk = {"style": "coat", "top": Color(0.45, 0.3, 0.38), "bottom": Color(0.25, 0.2, 0.22), "hair": "scarf", "hair_col": Color(0.6, 0.55, 0.5),
				"age": "yasli", "build": 1.1, "skirt": true, "shoes": "dress", "accent": Color(0.75, 0.6, 0.3), "tesbih": true}
		"muhabir":
			lk = {"style": "puffer", "top": Color(0.2, 0.35, 0.3), "bottom": Color(0.18, 0.2, 0.3), "hair": "undercut", "hair_col": Color(0.1, 0.07, 0.05),
				"stubble": true, "age": "genc", "build": 1.0, "shoes": "sneaker", "glasses": "read"}
		"temizlik":
			lk = {"style": "shirt", "top": Color(0.45, 0.65, 0.8), "bottom": Color(0.2, 0.25, 0.4), "apron": true, "hair": "scarf", "hair_col": Color(0.3, 0.22, 0.15),
				"age": "orta", "build": 1.05, "shoes": "sneaker", "accent": Color(0.5, 0.7, 0.85)}
		"vatandas_yasli":
			lk = {"style": "coat", "top": Color(0.32, 0.3, 0.26), "bottom": Color(0.22, 0.22, 0.24), "hair": "kasket", "hair_col": Color(0.7, 0.7, 0.68),
				"age": "yasli", "build": 1.05, "shoes": "dress", "beard": false, "stubble": true, "tesbih": true, "nose": 1.3}
		"vatandas_genc":
			lk = {"style": "sweater", "top": Color(0.7, 0.3, 0.38), "bottom": Color(0.15, 0.18, 0.3), "hair": "long", "hair_col": Color(0.2, 0.12, 0.07),
				"age": "genc", "build": 0.95, "shoes": "sneaker"}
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
		"nezaret": return ["Hücre üç, sessiz ol!", "Su isteyen?", "Kamera her şeyi kaydediyor."]
		"emanetci": return ["Emanetler güvende.", "Fiş numaranı unutma.", "Dolap on dört dolu."]
		"yazici": return ["Tutanak tutanak tutanak...", "Bu yazıcı yine kâğıt sıkıştırdı!", "Adı, soyadı, baba adı..."]
		"ic_devriye": return ["Kamera kayıtları geldi mi?", "Sanayideki olayın dosyası nerede?", "Çakalların ulakları yine görülmüş."]
		"komiser": return ["Hmm...", "Bu dosyayı kim kapattı?", "Çayımı tazeleyin."]
		"cevdet": return ["Ben bir şey yapmadım memur bey! Sadece şarkı söylüyordum...", "Hık! Ev nerede, burası neresi?", "Annem beni bekler..."]
		"tayfur": return ["Necmi abi beni buradan çıkarır, görürsün.", "Ne bakıyorsun lan?", "Yokuşbaşı'nın çocuğuyum ben!"]
		"hakan": return ["Gişe ikiye buyurun.", "Kimlik fotokopisi lazım.", "Buluntu eşya defteri nerede?"]
		"bayram": return ["Çaylar taze!", "Tost isteyen?", "Komiserim'in çayı demlendi mi?", "Ayranlar soğuk."]
		"selda": return ["Okul ziyaretine yarın gidiyoruz.", "KADES'i indirin, bir tuşla polis gelir.", "Çocuk köşesindeki oyuncakları kim dağıttı?"]
		"seda": return ["Müvekkilim ifadeye avukatsız alınmaz.", "Dosya hâlâ savcılıkta.", "Hukuk herkes için, memur bey."]
		"aysel": return ["Torunum içeride mi acaba...", "Ah benim deli oğlum...", "Bir çay alayım dedim, param yetmedi."]
		"nuran": return ["Basmayın, yeni sildim!", "Bu çamuru kim getirdi içeri?", "Ayakkabınızı silin evladım."]
		"ibrahim": return ["Üç saattir bekliyorum, sıra gelmedi.", "Bizim zamanımızda böyle miydi...", "Tesbihim olmasa çıldıracağım."]
		"melek": return ["Telefonumu çaldılar, ifade vereceğim.", "Numaram 47, daha 39'dayız...", "Annemi arasam mı acaba?"]
		"cengiz": return ["Dosyalar operasyona!", "Yolu açın, yolu.", "Bu kâğıtlar hiç bitmiyor."]
		"xray": return ["Tepsiye lütfen.", "Kemer, anahtar, telefon...", "Sıradaki, geçebilirsiniz."]
		"tolga": return ["Bu sefer manşet sağlam.", "Bir açıklama alabilir miyim?", "Çakallarla Kartallar... herkes bu haberi istiyor."]
	return []


func inside() -> bool:
	# v0.35.0: halk kanadı (x -24…-12) ve operasyon kanadı (x 12…23.4) dahil bütün bina
	var p: Vector3 = main.player.global_position
	return (p.x - O.x > -24.6 and p.x - O.x < 23.8 and absf(p.z - O.z) < 10.4 and p.y - O.y > -2.0 and p.y - O.y < 36.0) or StationFloors.in_garage(p)

func _local(p: Vector3) -> Vector3:
	return p - O

func set_door(open: bool) -> void :
	if door == null:
		return
	for c in door.get_children():
		if c is CollisionShape3D:
			c.disabled = open
	var base: Vector3 = door.get_meta("closed_pos", door.position)
	var target: = base + (Vector3(1.2, 0, -0.15) if open else Vector3.ZERO)
	if door.is_inside_tree() and DisplayServer.get_name() != "headless":
		door.create_tween().tween_property(door, "position", target, 0.8)
	else:
		door.position = target


func enter() -> void :
	# v0.44.1: girişte güvenlik kontrolü — silahlar X-ray tepsisine konup emanete bırakılır
	var guns: = _carried_weapons()
	if not guns.is_empty() and Game.wanted == 0:
		var names: PackedStringArray = []
		for id in guns:
			names.append("%s ×%d" % [tr(str(Game.ITEMS[id].get("ad", id))), int(guns[id])])
		main.hud.show_dialog(tr("Güvenlik Kontrolü — X-Ray"), tr("Güvenlik Memuru Nazlı: \"Üzerinde silah var mı? Tepsiye koy, X-ray'den geçir. Çıkarken emanetten geri alırsın.\"\n\nÜzerindekiler: %s") % ", ".join(names), [
			["Silahları tepsiye koy ve içeri gir", func():
				_deposit(guns)
				_do_enter()],
			["Vazgeç, girme", Callable()]])
		return
	_do_enter()

func _carried_weapons() -> Dictionary:
	var out: = {}
	for id in Game.inventory:
		if Game.ITEMS.has(id) and str(Game.ITEMS[id].get("tur", "")) in ["silah", "ates"] and int(Game.inventory[id]) > 0:
			out[id] = int(Game.inventory[id])
	return out

func _emanetci(p: IndoorPerson) -> void:
	var em: Dictionary = Game.flags.get("pd_emanet", {})
	if em.is_empty():
		main.hud.show_dialog(p.display_name, ["Emanette eşyan yok. Silahla gelirsen tepsiye koyarsın, ben de burada beklerim.", "Bu dolaplara benden izinsiz kimse dokunamaz.", "Yirmi dolap, yirmi fiş. Hepsi kayıtlı."].pick_random(), [])
		return
	var names: PackedStringArray = []
	for id in em:
		names.append("%s ×%d" % [tr(str(Game.ITEMS.get(id, {}).get("ad", id))), int(em[id])])
	main.hud.show_dialog(p.display_name, tr("Eşyaların bende, kilitli dolapta: %s\nÇıkarken kapıda sana geri veririm, merak etme.") % ", ".join(names), [])

func _deposit(guns: Dictionary) -> void:
	var em: Dictionary = Game.flags.get("pd_emanet", {})
	for id in guns:
		em[id] = int(em.get(id, 0)) + int(guns[id])
		Game.remove_item(id, int(guns[id]))
	Game.flags["pd_emanet"] = em
	Game.equip("")
	Sfx.play("click", -4.0, 0.8)
	main.hud.show_notify("Silahların tepsiye kondu; Emanet Memuru Rıza kilitli dolapta koruyor. Çıkarken geri alacaksın.")

func _return_weapons() -> void:
	var em: Dictionary = Game.flags.get("pd_emanet", {})
	if em.is_empty():
		return
	for id in em:
		Game.add_item(str(id), int(em[id]), true)
	Game.flags.erase("pd_emanet")
	main.hud.show_notify("Emanet Memuru Rıza silahlarını geri verdi.")

func _do_enter() -> void :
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
	_return_weapons()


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
	var k: IndoorPerson = staff["nezaret"]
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
		# v0.44.1: binadan başka yoldan (otopark rampası) çıkıldıysa emanet yine iade edilir
		if Game.flags.has("pd_emanet"):
			_return_weapons()
		return
	# v0.44.0: üst katlarda (müdürlük, operasyon, otopark) giriş katının personel alanı kuralı işlemez
	if StationFloors.floor_of(main.player.global_position) != "giris":
		_restrict_t = 0.0
		_warned = false
		return
	_board_t -= delta
	if _board_t <= 0.0:
		_board_t = 2.0
		_refresh_board()
	# v0.44.3: personel alanı kısıtı kaldırıldı — oyuncu binanın her yerine serbestçe girebilir
	_restrict_t = 0.0
	_warned = false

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
		"nezaret": main.hud.show_dialog(p.display_name, ["Dört hücre, hepsi dolu sayılır. Cevdet her gece şarkı söylüyor.", "Geçen hafta biri buraya bıçakla girmeye çalıştı, X-ray öttü. Şimdi hücre ikide.", "Ziyaret saati yok, avukat hariç."].pick_random(), [])
		"emanetci": _emanetci(p)
		"yazici": main.hud.show_dialog(p.display_name, ["Dilekçe mi vereceksin? Önce danışmadan sıra numarası al.", "Mahallenizden her gün üç tutanak geliyor, yoruldum artık.", "Sen o Sanayi'deki çocuklardan değil misin? Hmm..."].pick_random(), [])
		"ic_devriye": main.hud.show_dialog(p.display_name, ["Seni tanıyorum. Kara Cemil'in yanında dolaşan çocuk. Ayağını denk al.", "Sivil ekiplerimiz mahallede. Göremezsin ama onlar seni görür.", "Bir gün sen de bu koridordan kelepçeyle geçeceksin, bak gör."].pick_random(), [])
		"eda": _cameras()
		"hakan": _hakan(p)
		"bayram": _bayram(p)
		"selda": _selda(p)
		"seda": _seda(p)
		"aysel": _aysel(p)
		"tolga": _tolga(p)
		"xray": main.hud.show_dialog(p.display_name, ["Silahlar emanette kalır, çıkışta kapıda geri verilir. Kural bu.", "Geçen hafta biri tepsiye pala koydu, inanır mısın?", "Ekranda her şey görünür. Cebindeki sakızı bile."].pick_random(), [])
		"murat": main.hud.show_dialog(p.display_name, ["Ferdi üç gündür aynı hikâyeyi anlatıyor. Ama arada bir doğru laf kaçırıyor.", "Aynalı cam, abi. O bizi görmüyor, biz onu görüyoruz.", "Kartallarla Çakallar arasındaki her kavga buraya dosya olarak gelir."].pick_random(), [])
		"ferdi": main.hud.show_dialog(p.display_name, ["Ben bir şey yapmadım amirim! Cüzdan yerdeydi!", "Avukatım gelmeden konuşmam.", "Sen polis değilsin... Ne bakıyorsun?"].pick_random(), [])
		"zeynep": main.hud.show_dialog(p.display_name, ["Karabaş geçen ay Yokuşbaşı'nda iki kilo şey buldu, söylemeyeyim.", "Köpeğe yemek vermeyin lütfen, diyette.", "K-9 birimi mahallede devriyede; çanta taşıyanlara dikkat ederiz."].pick_random(), [])
		"cevdet": main.hud.show_dialog(p.display_name, ["Kardeşim bir sigaran var mı? Yok mu... Peki, peki.", "Dün gece düğündeydim... Davul vardı... Sonra burası.", "Memur bey beni bırakın, karım beni zaten öldürecek!"].pick_random(), [])
		"nuran": main.hud.show_dialog(p.display_name, ["Oğlum çamurlu ayakkabıyla girme, şimdi sildim! ...Neyse, gel gel.", "Otuz yıldır bu binayı siliyorum. Kim gelmiş kim geçmiş, hepsini bilirim.", "Komiser bey çaysız duramaz, kantinciye söyle demlesin."].pick_random(), [])
		"ibrahim": main.hud.show_dialog(p.display_name, ["Komşunun ağacı bizim duvara yıkıldı evladım, tutanak tutturacağım. Üç saattir sıradayım.", "Bizim zamanımızda mahallenin büyüğü vardı, kavga bile saygılı edilirdi.", "Sen Hüsamettin'in tanıdığı değil misin? Yüzün tanıdık geldi."].pick_random(), [])
		"melek": main.hud.show_dialog(p.display_name, ["Metroda telefonumu kaptılar, ifade vermeye geldim. Sıra numaram 47, daha 39'dayız...", "Kapüşonlu biriydi, çarşıya doğru koştu. Görürsen haber ver.", "Annem merak etmiştir, şarjım da bitmek üzere."].pick_random(), [])
		"cengiz": main.hud.show_dialog(p.display_name, ["Yolu açar mısın, bu dosyalar operasyona yetişecek.", "Her kavga üç dosya demek. Siz kavga ettikçe ben taşıyorum.", "Koridorda koşma, dosyalar uçuşuyor."].pick_random(), [])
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
	if Game.wanted == 0:
		# v0.35.0: ruhsat bürosu ve operasyon kanadı personel alanında; ziyaretçi kartıyla 2,5 dk girilebilir
		ch.append(["Ziyaretçi kartı al (ruhsat bürosu / operasyon kanadı, 2,5 dk)", func():
			_pass_t = 150.0
			_restrict_t = 0.0
			_warned = false
			main.hud.show_dialog(n.display_name, "Al şu kartı, yakana tak. Ruhsat bürosu koridorun sonunda, cephanelikte. İki buçuk dakika, sonra danışmaya dön.", [])])
	ch.append(["Kayıp ilanı / bilgi", func():
		main.hud.show_dialog(n.display_name, ["Kayıp kedi mi? Panoda \"Pamuk\" diye bir ilan var, çarşı tarafında görülmüş.", "Mahallede bir sorun olursa 155'i ara. Ama sen arama, sen sorunun kendisisin.", "Müdürlük ikinci katta, operasyon merkezi üçüncüde. Asansör sağ tarafta, otopark zemin katta."].pick_random(), [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(n.display_name, text, ch)

# ------------------------------------------------------------------ v0.26 operasyon kanadı
func ops(action: String) -> void :
	match action:
		"pd_kamera": _cameras()
		"pd_gozlem": _interrogation()
		"pd_cephanelik": _armory()
		"pd_delil": main.hud.show_dialog("Delil Odası", "Numaralı dolaplarda poşetlenmiş bıçaklar, sopalar, bir çanta dolusu sahte saat... Emanetteki eşyalarını almak istiyorsan nöbetçi memura git.", [])
		"pd_sira":
			var no: = 48 + int(Game.day_time * 7.0) % 40
			Sfx.play("click", -6.0)
			main.hud.show_dialog("Sıra Makinesi", "Fişiniz: %03d\nSizden önce %d kişi var. Tahmini bekleme: %d dakika.\n\nGİŞE 1: Danışma / Nöbetçi Amirlik\nGİŞE 2: Kayıp eşya, dilekçe, buluntu\nTDP: Aile, çocuk, yaşlı ve mahalle güvenliği" % [no, 2 + no % 5, (2 + no % 5) * 4], [])
		"pd_pano":
			var lines: Array = ["KAYIP KEDİ \"Pamuk\": beyaz, sol kulağı siyah. Çarşı civarı. Bulana ödül.",
				"Mahalle muhtarlığı ile ortak 'Güvenli Sokaklar' toplantısı Cuma 19:00.",
				"Ruhsatlı silah başvuruları operasyon kanadındaki Ruhsat Bürosu'na yapılır.",
				"KADES: Kadın Destek Uygulaması — tek tuşla ihbar.",
				"Bisiklet çalanlar 'Ferdi' takma adlı şüpheliyle bağlantılı. Bilgisi olan Gişe 2'ye."]
			if Game.zones.get("Yokuşbaşı", "") == "cakal":
				lines.append("ARANIYOR: 'Çakal Necmi' lakaplı şahıs. Gasp, yaralama, haraç.")
			if Game.zones.get("Çarşıbaşı", "") == "kartal":
				lines.append("DUYURU: Çarşıbaşı esnafına haraç şikâyetleri için TDP masasına başvurun.")
			main.hud.show_dialog("Duyuru Panosu", "• " + "\n• ".join(lines), [])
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
	var text: = "Gişe 2'de silah taşıma ruhsatı başvurusu alınıyor (tabanca ve altıpatlar için)."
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


# ------------------------------------------------------------------ v0.28.1 halk kanadı diyalogları
func _once_today(key: String) -> bool:
	if int(Game.flags.get(key, -1)) == Game.day:
		return false
	Game.flags[key] = Game.day
	return true

func _hakan(p: IndoorPerson) -> void:
	var hud: HUD = main.hud
	hud.show_dialog(p.display_name, "Gişe iki. Kayıp eşya, buluntu, dilekçe... Hangisi?", [
		["Kayıp bir eşyam var, bakabilir misiniz?", func():
			if _once_today("pd_kayip") and randf() < 0.35:
				Game.add_money(40, "Buluntu eşya")
				hud.show_dialog(p.display_name, "Bak şansına... Adına kayıtlı bir zarf gelmiş: içinde 40 ₺ ve bir anahtarlık. Şuraya imza.", [])
			else:
				hud.show_dialog(p.display_name, ["Deftere baktım, sana ait bir şey yok. Yarın yine uğra.", "Telefon mu? Bu hafta on iki telefon geldi, hiçbiri senin tarifine uymuyor.", "Buluntu deposu doldu, belediyeye gönderiyoruz. Kısmetse çıkar."].pick_random(), [])],
		["Dilekçe vereceğim: mahallemize daha çok devriye istiyoruz.", func():
			if _once_today("pd_dilekce"):
				Game.change_rep(2, 0)
				hud.show_dialog(p.display_name, "Dilekçeni aldım, evrak numarası 2026/%d. Mahalleli imza toplamış, iyi. Amirliğe ileteceğim. (Mahalle itibarı +2)" % (1000 + Game.day * 7), [])
			else:
				hud.show_dialog(p.display_name, "Bugün bir dilekçe verdin zaten. Aynı konuda ikincisini kabul edemem.", [])],
		["Silah ruhsatı nereden alınır?", func():
			hud.show_dialog(p.display_name, "Operasyon kanadında, cephaneliğin yanındaki Ruhsat Bürosu. Sicilin temiz olacak, harcı yatıracaksın. Aranıyorsan hiç gitme, oradan kelepçeyle çıkarsın.", [])],
		["Yok bir şey, sağ ol.", Callable()]])

func _bayram(p: IndoorPerson) -> void:
	var hud: HUD = main.hud
	var stage: = int(Game.flags.get("m_stage", 0))
	var gossip: Array = ["Komiser Ahmet bey çayını tavşan kanı ister, açık verirsen geri yollar.",
		"Hücredeki Cevdet her hafta gelir, düğünden düğüne. Karısı onu almaya gelmiyor artık.",
		"Muhabir Tolga sabahtan beri bekliyor, herkese aynı soruyu soruyor."]
	if stage < 15:
		gossip.append("Necmi'nin adamları dün akşam Yokuşbaşı'nda kavga çıkarmış. Memurlar bütün gece rapor yazdı.")
	else:
		gossip.append("Necmi gitti, şimdi herkes Kartalları konuşuyor. Rıfat denen adam çok kurnaz, diyorlar.")
	hud.show_dialog(p.display_name, "Hoş geldin evlat. Burada herkes çay içer; polis de, mahkûm da, avukat da. Ne alırsın?", [
		["Çay (5 ₺)", func():
			if Game.spend(5):
				Game.regen_stamina(12.0)
				Sfx.play("tea", -6.0)
				hud.show_dialog(p.display_name, "Al bakalım, tavşan kanı. Afiyet olsun. " + str(gossip.pick_random()), [])],
		["Tost ve ayran (35 ₺)", func():
			if Game.spend(35):
				Game.regen_stamina(35.0)
				Game.health = minf(100.0, Game.health + 6.0)
				hud.show_dialog(p.display_name, "Kaşarlı, sucuklu, ayranı da köpüklü. Polis tostu derler buna, bol malzemeli.", [])],
		["Ne var ne yok Bayram abi?", func():
			hud.show_dialog(p.display_name, str(gossip.pick_random()), [])],
		["Sonra.", Callable()]])

func _selda(p: IndoorPerson) -> void:
	var hud: HUD = main.hud
	var po: Node = main.police
	hud.show_dialog(p.display_name, "Toplum Destekli Polislik. Biz okullara gideriz, yaşlılara bakarız, mahalleyle konuşuruz. Seni de tanıyorum aslında... Ne için geldin?", [
		["Mahalle gençlerine halı saha turnuvası düzenleyelim, bağış yaparım (200 ₺).", func():
			if int(Game.flags.get("tdp_turnuva", -10)) > Game.day - 3:
				hud.show_dialog(p.display_name, "Turnuva hazırlığı zaten sürüyor, sağ ol. Birkaç gün sonra yine konuşalım.", [])
				return
			if Game.spend(200):
				Game.flags["tdp_turnuva"] = Game.day
				Game.change_rep(5, 0)
				po.suspicion = maxf(0.0, po.suspicion - 10.0)
				hud.show_dialog(p.display_name, "Formaları bundan alırız, kupayı da. Çocuklar sokakta değil sahada olsun. Bunu unutmayacağım. (Mahalle itibarı +5, polis şüphesi azaldı.)", [])],
		["Çakallar esnaftan haraç topluyor, bilgi vermek istiyorum.", func():
			if not _once_today("tdp_ihbar"):
				hud.show_dialog(p.display_name, "Bugün verdiğin bilgiyi ekiplere ilettim. Bir anda çok gelirse dikkat çeker.", [])
				return
			po.suspicion = maxf(0.0, po.suspicion - 15.0)
			Game.change_rep(0, -3)
			hud.show_dialog(p.display_name, "Not aldım; adını hiçbir tutanağa yazmayacağım. Ama sokak kulaklıdır, dikkat et. (Polis şüphesi azaldı, sokak itibarı -3.)", [])],
		["Aile ve çocuk masası ne iş yapar?", func():
			hud.show_dialog(p.display_name, "Aile içi şiddet, kaybolan çocuk, yalnız yaşayan yaşlı... Buraya gelen kimse geri çevrilmez. KADES uygulamasından tek tuşla ihbar da yapılabilir. Annene, ablana söyle.", [])],
		["Hiç, geçiyordum.", Callable()]])

func _seda(p: IndoorPerson) -> void:
	var hud: HUD = main.hud
	var has: bool = Game.flags.get("avukat", false)
	var text: = "Avukat Seda Kaya. Bir müvekkilimi bekliyorum. Senin gibi gençleri çok görüyorum bu salonda."
	if has:
		text = "Vekâletin bende, merak etme. Gözaltına alınırsan ilk telefonun bana olsun; cezayı ve bekleme süreni kısaltırım."
	var ch: Array = []
	if not has:
		ch.append(["Avukatım olur musunuz? (600 ₺ vekâlet — bir sonraki gözaltında ceza ve süre azalır)", func():
			if Game.spend(600):
				Game.flags["avukat"] = true
				hud.show_dialog(p.display_name, "Vekâletnameyi imzaladık. Unutma: gözaltında avukatın gelmeden ifade verme. (Bir sonraki gözaltında ceza ve süre %40 azalır.)", [])])
	ch.append(["Gözaltında haklarım neler?", func():
		hud.show_dialog(p.display_name, "Susma hakkın var. Avukat isteme hakkın var. Yakınına haber verilmesini isteyebilirsin. Kimse seni zorla konuşturamaz; ifaden avukatsız alınırsa hükümsüzdür.", [])])
	ch.append(["Kimi bekliyorsunuz?", func():
		hud.show_dialog(p.display_name, "Mesleki sır. Ama şu kadarını söyleyeyim: bu hafta Yokuşbaşı'ndan üç dosya geldi, hepsinde aynı isim geçiyor.", [])])
	ch.append(["Kolay gelsin.", Callable()])
	hud.show_dialog(p.display_name, text, ch)

func _aysel(p: IndoorPerson) -> void:
	var hud: HUD = main.hud
	if Game.flags.get("aysel_tamam", false):
		hud.show_dialog(p.display_name, "Emre seninle konuştuktan sonra Çakallardan uzak duruyor evladım. Allah senden razı olsun. Gel bir gün, sana börek açarım.", [])
		return
	hud.show_dialog(p.display_name, "Evladım... Torunum Emre'yi almışlar. On yedi yaşında, Yokuşbaşı'ndaki o adamların peşine takılmış. Babası yok, ben bakıyorum. Ne yapacağım ben?", [
		["Merak etme teyze, çıkınca onunla ben konuşurum. O yollar çıkmaz.", func():
			Game.flags["aysel_tamam"] = true
			Game.change_rep(3, 0)
			hud.show_dialog(p.display_name, "Sen dedenin torunu musun? Hırt Hasan'ın? Allah razı olsun... O da hep böyle derdi. (Mahalle itibarı +3)", [])],
		["Avukat Seda Hanım'la konuştunuz mu?", func():
			hud.show_dialog(p.display_name, "Konuştum evladım, ama ben ona nasıl para vereyim? Emekli maaşım kirayı ancak çıkarıyor.", [])],
		["Kolay gelsin teyze.", Callable()]])

func _tolga(p: IndoorPerson) -> void:
	var hud: HUD = main.hud
	if not _once_today("tolga_roportaj"):
		hud.show_dialog(p.display_name, "Bugünkü açıklaman yeter, haber yarın çıkıyor. Sayfa üç, fotoğraflı.", [])
		return
	hud.show_dialog(p.display_name, "Muhabir Tolga, Mahalle Postası. Hırt Çay Ocağı'nın yeni sahibi sensin, değil mi? Mahalledeki çete savaşı hakkında bir açıklaman var mı?", [
		["\"Bu mahalleyi biz koruyoruz. Esnafa kimse haraç kesemez.\"", func():
			Game.change_rep(3, 2)
			main.police.suspicion = minf(100.0, main.police.suspicion + 6.0)
			hud.show_dialog(p.display_name, "Güçlü bir manşet! \"Çay ocağının genç sahibi meydan okudu.\" Polis de okuyacak ama, haberin olsun. (İtibar arttı, polis şüphesi biraz arttı.)", [])],
		["\"Ben esnafım; çay satarım, ekmeğimi kazanırım.\"", func():
			main.police.suspicion = maxf(0.0, main.police.suspicion - 8.0)
			hud.show_dialog(p.display_name, "Hmm, sıkıcı ama temiz. \"Mahallenin çaycısı: tek derdim ekmek parası.\" (Polis şüphesi azaldı.)", [])],
		["\"Yorum yok.\"", func():
			hud.show_dialog(p.display_name, "Herkes böyle diyor. Sonra herkes manşette.", [])]])
