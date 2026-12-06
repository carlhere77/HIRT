class_name Sahilkent
extends Node
## v0.86.0: SAHİLKENT (Kıyı Eyaleti) girişlerindeki emniyet kontrol noktalarının insanları, aracı ve sorgulaması.
## Dünya parçaları YeniBolge._checkpoint (Sahilkent kapısı) ve _checkpoint_sahil_yolu (şehirden denizli yola çıkış) içinde.
## Her noktada: iki trafik polisi, kulübede nöbetçi, park etmiş ekip aracı.
## v0.86.3: yaya ya da araçla sorgu alanına girince polis durdurur: kimlik, nereye gidiyorsun, gerekirse üst/bagaj
## araması. Aranıyorsan (yıldız) kontrol noktası alarm verir. Aynı noktada 2 dakika içinde tekrar durdurulmazsın.
var main: Node
var people: Dictionary = {}
var points: Array = []      # [{id, ad, alan: Rect2, polis: id, cd: float, icerde: bool}]
var _busy: = false
var hastalar: DeliHastalar
var _cur: Dictionary = {}

const LINES_TRAFIK: = ["Yavaş, yavaş! Kontrol noktası.", "Ehliyet ruhsat hazır olsun.", "Kıyı Eyaleti'ne hoş geldiniz.", "Şeridini koru kardeşim."]
const LINES_NOBET: = ["Kıyı Eyaleti emniyeti, buyurun.", "Bu akşam sahilde kalabalık olur.", "Kemerinizi takın."]
const SELAM: = ["İyi günler. Kıyı Eyaleti kontrol noktası.", "Merhaba, rutin kontrol.", "Durun lütfen. Kimlik kontrolü."]

func setup(m: Node) -> void:
	main = m
	_kur("sk", "Sahilkent Kontrol Noktası", main.world.points.get("sahilkent_kontrol", {}))
	_hastane(main.world.points.get("deli_hastanesi", {}))

func _kur(pre: String, ad: String, P: Dictionary) -> void:
	if P.is_empty():
		return
	var tl: Dictionary = PoliceSystem.LOOKS["trafik"].duplicate()
	var dl: Dictionary = PoliceSystem.LOOKS["devriye"].duplicate()
	var i: = 0
	for t in P["trafik"]:
		var lk: = tl.duplicate()
		lk["skin"] = People.SKINS[(i * 3 + 1 + pre.length()) % People.SKINS.size()]
		lk["stubble"] = i == 0
		_person("%s_trafik_%d" % [pre, i], "Trafik Polisi", lk, t[0], t[1], "whistle" if i == 0 else "guard", LINES_TRAFIK)
		i += 1
	dl["skin"] = People.SKINS[(2 + pre.length()) % People.SKINS.size()]
	var n: Array = P["nobetci"]
	_person("%s_nobetci" % pre, "Nöbetçi Polis", dl, n[0], n[1], "", LINES_NOBET)
	var a: Array = P["arac"]
	var c: Car = main.spawn_car(a[0], float(a[1]), "police", Color(0.12, 0.2, 0.5), "Kontrol Noktası Aracı")
	c.mode = Car.Mode.PARKED
	if P.has("alan"):
		points.append({"id": pre, "ad": ad, "alan": P["alan"], "polis": "%s_trafik_0" % pre, "cd": 0.0, "icerde": false})

func _person(id: String, nm: String, look: Dictionary, pos: Vector3, yaw: float, pose: String, lines: Array) -> void:
	var ip: = IndoorPerson.new()
	ip.setup(id, nm, look, {"main": {"pos": pos, "yaw": yaw, "pose": pose}}, [[0.0, "main"]])
	ip.player = main.player
	ip.mumbles = lines
	ip.set_meta("owner", self)
	main.add_child(ip)
	ip.interact = Interactable.create(ip, Vector3(0, 1.0, 0), 2.2, "%s ile konuş" % nm, "indoor", ip)
	ip.update_schedule(0.0, true)
	people[id] = ip

# ------------------------------------------------------------------ sorgu alanı denetimi
func _process(delta: float) -> void:
	if main == null or main.player == null or points.is_empty():
		return
	var pl: Node3D = main.player
	var pv: Vector3 = pl.vehicle.global_position if pl.vehicle != null else pl.global_position
	for cp in points:
		cp["cd"] = maxf(0.0, float(cp["cd"]) - delta)
		var r: Rect2 = cp["alan"]
		var inside: = r.has_point(Vector2(pv.x, pv.z)) and pv.y > -0.6 and pv.y < 3.0
		if inside and not cp["icerde"] and not _busy and float(cp["cd"]) <= 0.0 and not main.hud.dialog_open():
			_durdur(cp)
		cp["icerde"] = inside

func _durdur(cp: Dictionary) -> void:
	_cur = cp
	var pol: IndoorPerson = people.get(cp["polis"])
	if pol:
		pol.face_player(6.0)
	if Game.wanted > 0:
		# aranan kişi: kontrol noktası alarm verir
		cp["cd"] = 60.0
		Game.add_wanted(1, "Kontrol noktası: arama kaydı")
		main.hud.show_notify("POLİS: \"Dur! Aranıyorsun! Ellerini göster!\" · Kontrol noktası alarm verdi")
		Sfx.play_at("whistle", pol.global_position if pol else main.player.global_position, main, -2.0, 1.0)
		return
	_busy = true
	_hold(true)
	var arac: bool = main.player.vehicle != null
	var txt: String = SELAM.pick_random() + (" Aracı kenara çekin, ehliyet ve kimlik lütfen." if arac else " Kimliğinizi alabilir miyim?") + " Nereye gidiyorsunuz?"
	main.hud.show_dialog("%s · Polis" % cp["ad"], txt, [
		["Kimliğimi uzat: Sahilkent'e, arsalara bakmaya", _cevap.bind("arsa")],
		["Denize, sahile gidiyorum", _cevap.bind("deniz")],
		["İşim var, mahalleye dönüyorum", _cevap.bind("donus")],
		["Sana ne memur bey?", _cevap.bind("kaba")]])

func _cevap(ne: String) -> void:
	var arac: bool = main.player.vehicle != null
	var t: String
	var ara: = randf() < (0.6 if ne == "kaba" else 0.22)
	match ne:
		"arsa":
			t = "Hmm... Kıyı Eyaleti kaydında sorun yok. Sahilkent yeni imara açıldı, arsalar tabelalı. "
		"deniz":
			t = "Rıhtım derin, çıkarken merdivenleri kullanın. Kumsal Bağlantı Yolu'nun güneyinde. "
		"donus":
			t = "Peki. Mahallede adınız çok geçiyor, başınızı belaya sokmayın. "
		_:
			t = "Kabalaşma! Burada kurallar var. "
	if ara:
		t += ("Bagajı açın, bir bakacağım." if arac else "Kollarınızı açın, üst araması yapacağım.")
		main.hud.show_dialog("%s · Polis" % _cur["ad"], t, [["Tamam, buyurun", _arama.bind(ne)]])
	else:
		t += "Geçebilirsiniz, iyi yolculuklar."
		main.hud.show_dialog("%s · Polis" % _cur["ad"], t, [["Kolay gelsin", _birak]])

func _arama(ne: String) -> void:
	var t: String
	if Game.equipped != "" and Game.is_gun(Game.equipped):
		t = "Bu silahın ruhsatı var mı? ...Neyse, gözüm üstünde. Ceza: ₺400 (ruhsatsız silahı açıkta taşımak)."
		Game.spend(mini(400, Game.money), "Kontrol noktası cezası")
	elif ne == "kaba":
		t = "Temiz çıktın. Ama kabalık için tutanak: ₺150. Bir dahakine dilini tut."
		Game.spend(mini(150, Game.money), "Kontrol noktası cezası")
	else:
		t = "Temiz. Teşekkürler, geçebilirsiniz."
	main.hud.show_dialog("%s · Polis" % _cur["ad"], t, [["Kolay gelsin", _birak]])

func _birak() -> void:
	_hold(false)
	_busy = false
	if not _cur.is_empty():
		_cur["cd"] = 120.0
	main.hud.show_notify("Kontrol noktasından geçebilirsin")

func _hold(on: bool) -> void:
	var pl: Node = main.player
	if pl.vehicle != null:
		if on:
			pl.vehicle.set_meta("kontrol_bekle", true)
			pl.vehicle.set("speed", 0.0)
		elif pl.vehicle.has_meta("kontrol_bekle"):
			pl.vehicle.remove_meta("kontrol_bekle")
	pl.frozen = on

# ------------------------------------------------------------------ v0.87.0: Deliler Hastanesi
const BALMIS_LOOK: = {"gender": "f", "skin": Color(0.95, 0.77, 0.66), "bas_y": 0.598, "neck": 0.78, "hair": "balmis", "hair_col": Color(0.02, 0.018, 0.022),
	"top": Color(0.5, 0.05, 0.11), "bottom": Color(0.05, 0.05, 0.06), "style": "shirt", "skirt": false, "shoes": "none",
	"balmis": true, "ozel_bas": "res://assets/models/balmis/balmis_bas.glb", "height": 1.03, "build": 0.95, "nose": 0.72, "lip_col": Color(0.72, 0.05, 0.13), "skinny": true}
const BALMIS_LINES: = ["Hoş geldin! Deliler Hastanesi'ne... kendi isteğinle mi geldin?", "Burada herkes biraz deli, ben biraz daha fazla.",
	"Yastıklı odaları büyüttüm, salonu terapiyle birleştirdim. Bir bak istersen.", "Saat kulesi hep beşi gösterir; burada zaman bizim keyfimize göre.",
	"Kimse bana 'deli' diyemez... Deli Balmis hariç!"]
func _hastane(P: Dictionary) -> void:
	if P.is_empty():
		return
	var b: Array = P["balmis"]
	_person("balmis", "Deli Balmis", BALMIS_LOOK.duplicate(), b[0], b[1], "sit", BALMIS_LINES)
	var bia: Interactable = people["balmis"].interact
	for ch in bia.get_children():
		if ch is CollisionShape3D and ch.shape is SphereShape3D:
			(ch.shape as SphereShape3D).radius = 3.0      # masanın karşısından konuşulabilsin
	# v0.89.0: 5 deli hamamböceği hastası (v0.93.0: Balmis ofisinde oturur, hastaları doktor böcekler bekler)
	hastalar = DeliHastalar.new()
	add_child(hastalar)
	hastalar.setup(main, people["balmis"])
	var nl: = {"gender": "f", "skin": Color(0.86, 0.68, 0.55), "hair": "long", "hair_col": Color(0.3, 0.18, 0.1),
		"top": Color(0.93, 0.95, 0.96), "bottom": Color(0.93, 0.95, 0.96), "style": "uniform", "shoes": "sneaker"}
	var h: Array = P["hemsire"]
	_person("dh_hemsire", "Hemşire Sevim", nl, h[0], h[1], "", ["Sıradaki hasta!", "İlaç saati yaklaşıyor.", "Balmis Hanım her şeyi görür, dikkat."])
	var r: Array = P["resepsiyon"]
	# v0.88.0: danışmada artık "Memur Bey" oturuyor: lacivert memur üniforması, kısa saç, bıyık
	var ml: = {"gender": "m", "skin": Color(0.84, 0.66, 0.52), "hair": "short", "hair_col": Color(0.12, 0.1, 0.09),
		"top": Color(0.2, 0.27, 0.42), "bottom": Color(0.1, 0.12, 0.2), "accent": Color(0.85, 0.7, 0.3), "style": "uniform",
		"shoes": "dress", "mustache": true, "build": 1.1}
	_person("dh_danisma", "Memur Bey", ml, r[0], r[1], "", ["Danışma, buyurun.", "Ziyaret saatleri 10 ile 18 arası.", "Kayıt için kimlik lütfen.", "Sıranızı bekleyin efendim."])

func _balmis_talk() -> void:
	main.hud.show_dialog("Deli Balmis · Deliler Hastanesi'nin sahibi",
		"Ben Deli Balmis. Bu hastane benim: üç kat, saat kulesi, koğuşlar, yastıklı odalar... hepsini ben kurdum. Kapım herkese açık — çıkışı bulabilen herkese!",
		[["Hastaneyi gezebilir miyim?", func(): main.hud.show_dialog("Deli Balmis", "Tabii! Danışmanın arkasındaki koridordan koğuşlara, ergoterapi salonuna ve terapiye geçersin. Yastıklı odalarda bağırmak serbest, piyanoya dokunmak yasak.", [["Teşekkürler", Callable()]])],
		["Neden herkes sana 'Deli' diyor?", func(): main.hud.show_dialog("Deli Balmis", "Bir deliler hastanesini akıllı biri mi açar sanıyordun? Bu şehirde aklı başında olan sokakta kalıyor, deliler sarayda!", [["Haklısın", Callable()]])],
		["Hastaların nasıl?", func(): main.hud.show_dialog("Deli Balmis · Hasta durumu", "Beş hamamböceği, beş ayrı dert. Artık iki doktor böcek bakıyor, ben buradan yönetiyorum:\n" + (hastalar.status_text() if hastalar else ""), [["Kolay gelsin", Callable()]])],
		["Biraz dinlenmem lazım (₺150)", _balmis_tedavi],
		["Görüşürüz", Callable()]])

func _balmis_tedavi() -> void:
	if Game.money < 150:
		main.hud.show_dialog("Deli Balmis", "Paran yok mu? Deli değilsin, sadece züğürtsün. O ayrı servis!", [["Peki", Callable()]])
		return
	Game.spend(150, "Deliler Hastanesi · dinlenme")
	Game.health = 100.0
	main.hud.show_dialog("Deli Balmis", "Bir papatya çayı, biraz piyano, sessiz bir oda... Yeni gibisin. Aklını da buraya bırakmadın umarım!", [["Sağ ol Balmis", Callable()]])

## main → "indoor" etkileşimi
func talk(pid: String) -> void:
	if pid == "balmis":
		var ib: IndoorPerson = people.get(pid)
		if ib:
			ib.face_player(5.0)
		_balmis_talk()
		return
	var ip: IndoorPerson = people.get(pid)
	if ip:
		ip.face_player(4.0)
	if pid == "dh_danisma":
		main.hud.show_dialog("Memur Bey · Danışma", ["Buyurun, kime bakmıştınız? Balmis Hanım girişte, koğuşlar arka koridorda.", "Ziyaret saatleri 10 ile 18 arası. Yastıklı odalara refakatsiz girmek yasak.", "Kimliğinizi görebilir miyim? ... Tamam, geçebilirsiniz."].pick_random(), [["Sağ olun memur bey", Callable()]])
		return
	if pid == "dh_hemsire":
		main.hud.show_dialog("Hemşire Sevim", ["İlaç saati yaklaşıyor, koridorda koşmak yok.", "Balmis Hanım her şeyi görür, dikkat et.", "Sıradaki hasta! ... Sen değil misin? Peki."].pick_random(), [["Kolay gelsin", Callable()]])
		return
	var nm: String = ip.display_name if ip else "Polis"
	var txt: String
	if Game.wanted > 0:
		txt = "Dur bakalım! Senin hakkında arama var. Ellerini görebileceğim yerde tut."
	elif pid.ends_with("_nobetci"):
		txt = "Burası Kıyı Eyaleti'nin girişi; Sahilkent'e giden herkes burada kimlik kontrolünden geçer. Bölge yeni imara açıldı; arsaları ve sahili gezebilirsin. Hız sınırı 30."
	else:
		txt = ["Kontrol noktasındayız, yavaş geç. İyi yolculuklar.", "Sahilkent'e hoş geldin. Denize yaklaşırken dikkat, rıhtım derin.", "Kapının ışıklarını akşam görmelisin, çok güzel oluyor."].pick_random()
	main.hud.show_dialog(nm, txt, [["Kolay gelsin memur bey", Callable()]])
