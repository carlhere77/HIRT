class_name StationHQ
extends Node
## v0.44.0: Emniyet Müdürlüğü'nün yeni katları — asansör, katlardaki personel ve etkileşimler.
## Giriş katı (danışma, ihbar, kayıp, nezarethane) PoliceStation'da kaldı; bu sınıf zemin kat otoparkı,
## 2. kat müdürlüğü ve 3. kat operasyon merkezini canlandırır. Personel "owner" metasıyla buraya bağlanır.

var main: Node
var station: Node
var staff: Dictionary = {}
var _greeted: Dictionary = {}


## pos: kat içi yerel konum (kat yüksekliği eklenir)
const STAFF: = {
	# ---- 2. kat: müdürlük
	"mudur": {"ad": "Emniyet Müdürü Kemal Akın", "kind": "mudur", "floor": "mudurluk", "pos": Vector3(-10.0, 0, -7.55), "yaw": 0.0, "pose": "sit_hold"},
	"mudur_yrd": {"ad": "Müdür Yardımcısı Serpil Aydın", "kind": "amir", "floor": "mudurluk", "pos": Vector3(10.0, 0, -7.55), "yaw": 0.0, "pose": "sit_hold", "female": true},
	"baskomiser": {"ad": "Başkomiser Orhan Yılmaz", "kind": "amir", "floor": "mudurluk", "pos": Vector3(-12.0, 0, 7.4), "yaw": PI, "pose": "sit_hold"},
	"sekreter": {"ad": "Sekreter Burcu", "kind": "sekreter", "floor": "mudurluk", "pos": Vector3(-3.55, 0, 4.6), "yaw": PI * 0.5, "pose": "sit_hold", "female": true},
	"buro": {"ad": "Büro Amiri Komiser Levent", "kind": "sivil", "floor": "mudurluk", "pos": Vector3(-8.1, 0, 4.5), "yaw": PI * 0.5, "pose": "sit_hold"},
	"ekip_deniz": {"ad": "Komiser Yardımcısı Deniz", "kind": "operator", "floor": "mudurluk", "pos": Vector3(6.6, 0, 4.3), "yaw": PI, "pose": "sit_hold", "female": true},
	"ekip_yusuf": {"ad": "Polis Memuru Yusuf", "kind": "operator", "floor": "mudurluk", "pos": Vector3(9.5, 0, 6.9), "yaw": 0.0, "pose": "sit_hold"},
	"ekip_kerem": {"ad": "Polis Memuru Kerem", "kind": "devriye", "floor": "mudurluk", "pos": Vector3(12.4, 0, 4.3), "yaw": PI, "pose": "sit_hold"},
	"ekip_amiri": {"ad": "Ekip Amiri Komiser Halil", "kind": "devriye", "floor": "mudurluk", "pos": Vector3(-12.0, 0, 0.5), "yaw": PI * 0.5, "pose": "",
		"route": [Vector3(-12.0, 0, 0.5), Vector3(12.0, 0, 0.5), Vector3(12.0, 0, 5.6), Vector3(6.0, 0, 5.6), Vector3(5.6, 0, 0.5)]},
	# ---- 3. kat: operasyon merkezi
	"op_sef": {"ad": "Operasyon Şube Müdürü Cem Taşkın", "kind": "amir", "floor": "operasyon", "pos": Vector3(-5.0, 0, -7.45), "yaw": 0.0, "pose": "talk"},
	"vardiya": {"ad": "Vardiya Amiri Komiser Nilgün", "kind": "operator", "floor": "operasyon", "pos": Vector3(-10.5, 0.2, 1.5), "yaw": PI, "pose": "sit_hold", "female": true},
	"op1": {"ad": "Operatör Ece", "kind": "operator", "floor": "operasyon", "pos": Vector3(-12.4, 0, -5.05), "yaw": PI, "pose": "sit_hold", "female": true},
	"op2": {"ad": "Operatör Barış", "kind": "operator", "floor": "operasyon", "pos": Vector3(-5.95, 0, -5.05), "yaw": PI, "pose": "sit_hold"},
	"op3": {"ad": "Operatör Mert", "kind": "operator", "floor": "operasyon", "pos": Vector3(0.5, 0, -5.05), "yaw": PI, "pose": "sit_hold"},
	"op4": {"ad": "Operatör Gizem", "kind": "operator", "floor": "operasyon", "pos": Vector3(-10.25, 0, -2.55), "yaw": PI, "pose": "sit_hold", "female": true},
	"op5": {"ad": "Operatör Can", "kind": "operator", "floor": "operasyon", "pos": Vector3(-3.8, 0, -2.55), "yaw": PI, "pose": "sit_hold"},
	"op6": {"ad": "Operatör Tuncay", "kind": "operator", "floor": "operasyon", "pos": Vector3(2.65, 0, -2.55), "yaw": PI, "pose": "sit_hold"},
	"op7": {"ad": "Operatör Aslı", "kind": "operator", "floor": "operasyon", "pos": Vector3(-8.1, 0, -0.05), "yaw": PI, "pose": "sit_hold", "female": true},
	"analist": {"ad": "Komiser Yardımcısı Sibel (analist)", "kind": "sivil", "floor": "operasyon", "pos": Vector3(10.0, 0, -2.25), "yaw": PI, "pose": "point", "female": true},
	"takip": {"ad": "Teknik Takip — Memur Onur", "kind": "operator", "floor": "operasyon", "pos": Vector3(6.4, 0, -8.35), "yaw": 0.0, "pose": "sit_hold"},
	"brifingci": {"ad": "Komiser Sinan Öztürk (brifing)", "kind": "amir", "floor": "operasyon", "pos": Vector3(-14.25, 0, 3.2), "yaw": PI * 0.5, "pose": "talk"},
	"dinleyici1": {"ad": "Polis Memuru Tarık", "kind": "devriye", "floor": "operasyon", "pos": Vector3(-11.6, 0, 4.45), "yaw": - PI * 0.5, "pose": "sit"},
	"dinleyici2": {"ad": "Polis Memuru Elif", "kind": "devriye", "floor": "operasyon", "pos": Vector3(-10.0, 0, 6.75), "yaw": - PI * 0.5, "pose": "sit", "female": true},
	"dinleyici3": {"ad": "ÖH Polisi Volkan", "kind": "ozel_kasksiz", "floor": "operasyon", "pos": Vector3(-8.4, 0, 3.3), "yaw": - PI * 0.5, "pose": "sit"},
	"telsiz1": {"ad": "Telsiz Operatörü Hülya", "kind": "operator", "floor": "operasyon", "pos": Vector3(6.0, 0, 7.55), "yaw": 0.0, "pose": "sit_hold", "female": true},
	"telsiz2": {"ad": "Telsiz Operatörü Ramazan", "kind": "operator", "floor": "operasyon", "pos": Vector3(10.8, 0, 7.55), "yaw": 0.0, "pose": "sit_hold"},
	"op_kapi": {"ad": "Güvenlik — Memur Fatih", "kind": "devriye", "floor": "operasyon", "pos": Vector3(2.8, 0, 3.3), "yaw": - PI * 0.5, "pose": ""},
	# ---- zemin kat: otopark ve Özel Harekât
	"oh_lider": {"ad": "ÖH Tim Lideri Bora", "kind": "ozel_kasksiz", "floor": "garaj", "pos": Vector3(18.4, 0, 4.1), "yaw": - PI * 0.5, "pose": "talk"},
	"oh1": {"ad": "Özel Harekât Polisi", "kind": "ozel", "floor": "garaj", "pos": Vector3(15.4, 0, 4.9), "yaw": PI * 0.5, "pose": ""},
	"oh2": {"ad": "Özel Harekât Polisi", "kind": "ozel", "floor": "garaj", "pos": Vector3(16.2, 0, 5.6), "yaw": PI * 0.5, "pose": ""},
	"oh3": {"ad": "Özel Harekât Polisi", "kind": "ozel", "floor": "garaj", "pos": Vector3(15.6, 0, 6.2), "yaw": PI * 0.6, "pose": ""},
	"oh4": {"ad": "Özel Harekât Polisi", "kind": "ozel_kasksiz", "floor": "garaj", "pos": Vector3(19.6, 0, 5.4), "yaw": - PI * 0.5, "pose": "sit"},
	"oh5": {"ad": "Özel Harekât Polisi", "kind": "ozel", "floor": "garaj", "pos": Vector3(8.2, 0, 4.2), "yaw": PI, "pose": ""},
	"cevik1": {"ad": "Çevik Kuvvet Polisi Emre", "kind": "cevik", "floor": "garaj", "pos": Vector3(-12.8, 0, 2.6), "yaw": - PI * 0.5, "pose": ""},
	"bakim": {"ad": "Araç Bakım Memuru Necati", "kind": "bakim", "floor": "garaj", "pos": Vector3(-12.0, 0, -1.0), "yaw": PI * 0.5, "pose": "",
		"route": [Vector3(-12.0, 0, -1.0), Vector3(2.0, 0, -1.0), Vector3(2.0, 0, -3.8), Vector3(-17.0, 0, -3.8), Vector3(-17.0, 0, -1.0)]},
	"garaj_guvenlik": {"ad": "Otopark Güvenliği Memur Selim", "kind": "devriye", "floor": "dis", "pos": Vector3(78.2, 0, 8.4), "yaw": PI, "pose": ""},
	"nobet_garaj": {"ad": "Garaj Nöbetçisi Memur İlker", "kind": "devriye", "floor": "garaj", "pos": Vector3(20.3, 0, -6.0), "yaw": - PI * 0.5, "pose": ""},
}


func setup(m: Node, st: Node) -> void:
	main = m
	station = st
	for pid in STAFF:
		var d: Dictionary = STAFF[pid]
		var look: = _look(str(d["kind"]), d.get("female", false))
		var base: = StationFloors.floor_origin(d["floor"])
		var spot: = {"pos": base + d["pos"], "yaw": d["yaw"], "pose": d["pose"]}
		if d.has("route"):
			spot["route"] = (d["route"] as Array).map(func(p): return base + p)
		var p: = IndoorPerson.new()
		p.setup(pid, d["ad"], look, {"main": spot}, [[0.0, "main"]])
		p.player = main.player
		p.mumbles = _mumbles(pid)
		p.set_meta("owner", self)
		main.add_child(p)
		p.interact = Interactable.create(p, Vector3(0, 1.0, 0), 1.4, "Konuş: " + str(d["ad"]), "indoor", p)
		p.update_schedule(0.0, true)
		p.said.connect(func(who, t): _on_said(who, t))
		staff[pid] = p
	# asansörler (her katta)
	for key in StationFloors.ORDER:
		Interactable.create(main, StationFloors.call_point(key) + Vector3(0, 1, 0), 1.3, "Asansör — kat seç", "pd_hq", "lift")
	var Fm: = StationFloors.floor_origin("mudurluk")
	var Fo: = StationFloors.floor_origin("operasyon")
	var Fg: = StationFloors.floor_origin("garaj")
	for it in [
			[Fm + Vector3(0, 0, -2.4), "Asayiş raporunu oku", "rapor"],
			[Fm + Vector3(-9.8, 0, 5.2), "Vaka panosuna bak", "vaka"],
			[Fo + Vector3(-8.6, 0, -7.4), "Video duvarını izle", "vidiwall"],
			[Fo + Vector3(10.0, 0, -5.6), "Harita masasına bak", "harita"],
			[Fo + Vector3(14.2, 0, -4.5), "Kanıt panosunu incele", "kanit"],
			[Fo + Vector3(-12.6, 0, 5.5), "Brifing ekranını oku", "brifing"],
			[Fo + Vector3(8.4, 0, 6.6), "Telsiz trafiğini dinle", "telsiz"],
			[Fg + Vector3(19.9, 0, 7.4), "ÖH dolaplarına bak", "dolap"],
			[Fg + Vector3(17.5, 0, 6.1), "Silah deposu", "depo"],
			[Fg + Vector3(-10.0, 0, -3.8), "Ekip araçlarına bak", "araclar"]]:
		Interactable.create(main, it[0] + Vector3(0, 1, 0), 1.3, it[1], "pd_hq", it[2])


# ------------------------------------------------------------------ v0.44.2: otopark kepengi (sensörlü)
var _shut: Node3D
var _shut_base: = Vector3.ZERO
var _shut_open: = 0.0
var _shut_want: = false
var _guard_t: = 0.0

func _process(delta: float) -> void:
	if main == null or not main._started or main.player == null:
		return
	if _shut == null:
		if not main.world.has_meta("garage_shutter"):
			return
		_shut = main.world.get_meta("garage_shutter")
		_shut_base = _shut.position
	# v0.44.5: kepenk yalnızca içeriden (rampa/otopark) çıkanlar için açılır. Dışarıdan araç asla giremez;
	# yetkili kartı (Emniyet Müdürü'nden ziyaretçi kartı) olan oyuncu yaya olarak kapıya yaklaşırsa açılır.
	var pl: Node3D = main.player
	var veh: Node3D = pl.get("vehicle")
	var p: Vector3 = veh.global_position if veh != null else pl.global_position
	var hd: = Vector2(p.x - _shut_base.x, p.z - _shut_base.z).length()
	var inside_side: bool = StationFloors.in_garage(p) or (p.z > _shut_base.z + 0.25 and absf(p.x - _shut_base.x) < 3.6 and p.y < 4.5 and p.z < StationFloors.RAMP_Z1 + 0.5)
	var near: = false
	if inside_side:
		near = hd < 26.0
	elif hd < 4.5 and absf(p.y) < 3.0:
		near = veh == null and bool(Game.flags.get("pd_kart", false))
		_guard_t -= delta
		if not near and _guard_t <= 0.0 and staff.has("garaj_guvenlik"):
			_guard_t = 6.0
			var g: IndoorPerson = staff["garaj_guvenlik"]
			g.face_player(3.0)
			g.say("Dışarıdan araç girişi yok! Burası yalnızca çıkış." if veh != null else "Burası personel çıkışı. Kartın yoksa giremezsin.", 3.0)
	if near != _shut_want:
		_shut_want = near
		if p.distance_to(_shut_base) < 30.0:
			Sfx.play("door", -10.0, 0.55)
	_shut_open = move_toward(_shut_open, 1.0 if near else 0.0, delta / 1.6)
	_shut.position.y = _shut_base.y + _shut_open * 3.5
	for c in _shut.get_children():
		if c is CollisionShape3D:
			c.disabled = _shut_open > 0.5


func _look(kind: String, female: bool) -> Dictionary:
	var lk: Dictionary
	match kind:
		"mudur":
			lk = {"style": "suit", "top": Color(0.1, 0.12, 0.2), "bottom": Color(0.1, 0.12, 0.2), "accent": Color(0.55, 0.08, 0.1),
				"hair": "short", "hair_col": Color(0.55, 0.54, 0.52), "stubble": false, "beard": false, "mustache": true, "age": "orta",
				"build": 1.1, "shoes": "dress", "glasses": "read", "nose": 1.2}
		"amir":
			lk = {"style": "suit", "top": Color(0.16, 0.17, 0.2), "bottom": Color(0.16, 0.17, 0.2), "accent": Color(0.12, 0.22, 0.5),
				"hair": "short", "hair_col": Color(0.2, 0.16, 0.12), "stubble": true, "age": "orta", "build": 1.08, "shoes": "dress"}
		"sekreter":
			lk = {"style": "shirt", "top": Color(0.92, 0.9, 0.95), "bottom": Color(0.15, 0.15, 0.2), "hair": "long", "hair_col": Color(0.3, 0.18, 0.1),
				"skirt": true, "age": "genc", "build": 0.95, "shoes": "dress"}
		"operator":
			lk = {"style": "uniform", "top": Color(0.55, 0.66, 0.82), "bottom": Color(0.08, 0.1, 0.2), "hair": "short", "accent": Color(0.06, 0.09, 0.22),
				"hair_col": Color(0.1, 0.07, 0.05), "build": 1.0, "shoes": "dress", "stubble": true}
		"ozel":
			lk = {"style": "riot", "top": Color(0.08, 0.09, 0.08), "bottom": Color(0.07, 0.07, 0.08), "hair": "helmet", "accent": Color(0.06, 0.06, 0.07),
				"hair_col": Color(0.08, 0.06, 0.05), "build": 1.22, "shoes": "dress", "mask": true}
		"ozel_kasksiz":
			lk = {"style": "riot", "top": Color(0.08, 0.09, 0.08), "bottom": Color(0.07, 0.07, 0.08), "hair": "buzz", "accent": Color(0.06, 0.06, 0.07),
				"hair_col": Color(0.08, 0.06, 0.05), "build": 1.2, "shoes": "dress", "beard": true}
		"bakim":
			lk = {"style": "shirt", "top": Color(0.2, 0.25, 0.4), "bottom": Color(0.2, 0.25, 0.4), "hair": "kasket", "hair_col": Color(0.3, 0.28, 0.26),
				"age": "orta", "build": 1.1, "shoes": "dress", "mustache": true}
		_:
			lk = station._look(kind, false)
	if female:
		lk["gender"] = "f"
		lk["stubble"] = false
		lk["beard"] = false
		lk["mustache"] = false
		lk["build"] = 0.95
		if str(lk.get("hair", "")) in ["short", "buzz", "kasket"]:
			lk["hair"] = "topuz"
	lk["skin"] = People.SKINS[absi(hash(kind + str(female) + str(lk.get("hair", "")))) % People.SKINS.size()]
	return lk


func _mumbles(pid: String) -> Array:
	match pid:
		"mudur": return ["Ankara'ya rapor bu akşam gidecek.", "Bu mahallenin huzuru benim boynumun borcu.", "Bana dosyayı getirin."]
		"mudur_yrd": return ["Toplantı saat üçte, unutmayın.", "Çarşıbaşı esnafıyla görüşme ayarlandı.", "İmza bekleyen evrak var mı?"]
		"baskomiser": return ["Ekipler sahada mı?", "Bu tutanakta imza eksik!", "Yokuşbaşı dosyası masama."]
		"sekreter": return ["Müdür bey toplantıda.", "Randevunuz var mıydı?", "Hemen bağlıyorum efendim."]
		"buro": return ["Gelen evrak, giden evrak...", "Bu dilekçenin sayısı yok.", "Arşive kim indi?"]
		"ekip_amiri": return ["Ekip iki, toplanın!", "Araçlar yakıt aldı mı?", "Vardiya devri on dakikaya."]
		"op_sef": return ["Kamera on biri büyütün.", "Ekip üç, konum bildir.", "Şafak operasyonu planlandığı gibi."]
		"vardiya": return ["Çağrı kuyruğu dört.", "Ekip bir olay yerine yönlendirildi.", "Kayıtları arşive alın."]
		"op1", "op2", "op3", "op4", "op5", "op6", "op7": return ["Merkez, anlaşıldı.", "Plaka sorguluyorum...", "Kamera görüntüsü geliyor.", "Ekip yönlendirildi.", "Çarşıbaşı'nda hareketlilik var."]
		"analist": return ["Bu iki numara aynı gece aynı baz istasyonunda.", "Para trafiği Sanayi'ye çıkıyor.", "Ulak bu yoldan geçiyor."]
		"takip": return ["Sinyal kayboldu... buldum.", "Kayıt cihazı dolmak üzere.", "Araç Yeşilevler'e döndü."]
		"brifingci": return ["Sorusu olan?", "Kapı kıranlar önde, kalkanlar arkada.", "Sivil kayıp istemiyorum."]
		"telsiz1", "telsiz2": return ["Merkezden tüm ekiplere...", "Tekrar edin, anlaşılmadı.", "Kod 4, durum normal."]
		"op_kapi": return ["Sakin ol, kimse ısırmaz.", "Operasyon katına hoş geldin.", "Asansör arkanda."]
		"oh_lider": return ["Teçhizat kontrolü!", "Tim bir, beş dakikada araçta.", "Nefesinizi kontrol edin."]
		"oh1", "oh2", "oh3", "oh5": return ["...", "Hazırız.", "Emredersiniz."]
		"oh4": return ["Botların bağı yine koptu.", "Atış poligonu yarın mı?", "Uykusuz üçüncü gece..."]
		"cevik1": return ["Kalkanlar araca.", "Bugün maç var, hazır olun.", "Zırhlının lastiği indi yine."]
		"bakim": return ["Bu aracın balatası bitmiş.", "Kim bu kadar çamurla getirdi bunu!", "Yağ değişimi perşembe."]
		"garaj_guvenlik": return ["Araç çıkışı, dikkat!", "Kapının önünde durma.", "Giriş ana kapıdan."]
		"nobet_garaj": return ["Rampadan çıkarken yavaş, yukarısı kaldırım.", "Plaka defterine yaz.", "Sivil araç giremez."]
		"ekip_deniz", "ekip_yusuf", "ekip_kerem": return ["Tutanak yazılıyor.", "Kamera kaydı istedik.", "Mahalle muhtarı aradı."]
		"dinleyici1", "dinleyici2", "dinleyici3": return ["Hı hı.", "Anlaşıldı amirim.", "Saat kaçta toplanıyoruz?"]
	return []


func _on_said(who: IndoorPerson, t: String) -> void:
	if main._started and absf(who.global_position.y - main.player.global_position.y) < 3.0 and who.global_position.distance_to(main.player.global_position) < 10.0:
		main.hud.show_subtitle(who.display_name, t)


# ------------------------------------------------------------------ asansör
func current_floor() -> String:
	return StationFloors.floor_of(main.player.global_position)

func lift() -> void:
	var cur: = current_floor()
	if Game.wanted > 0 and cur == "giris":
		main.hud.show_dialog("Asansör", "Asansör kart okutmadan çalışmıyor. Nöbetçi memur seni gözüyle takip ediyor...", [])
		return
	var ch: Array = []
	for i in range(StationFloors.ORDER.size() - 1, -1, -1):
		var key: String = StationFloors.ORDER[i]
		if key == cur:
			continue
		var k2: = key
		ch.append([StationFloors.FLOOR_NAME[key], func(): go_floor(k2)])
	ch.append(["Vazgeç", Callable()])
	main.hud.show_dialog("Asansör", tr("Bulunduğun kat: %s\nHangi kata çıkmak istiyorsun?") % tr(StationFloors.FLOOR_NAME[cur]), ch)

func go_floor(key: String) -> void:
	var ap: Array = StationFloors.arrive_point(key)
	Sfx.play("click", -4.0, 1.4)
	main.player.teleport(ap[0], ap[1])
	main.cam.snap_behind(float(ap[1]) + PI)
	main.hud.show_notify(tr(StationFloors.FLOOR_NAME[key]))
	if not _greeted.has(key + str(Game.day)):
		_greeted[key + str(Game.day)] = true
		_greet(key)

func _greet(key: String) -> void:
	match key:
		"mudurluk":
			var s: IndoorPerson = staff["sekreter"]
			s.face_player(4.0)
			s.say("Hoş geldiniz. Müdür bey'le randevunuz var mıydı?", 3.5)
		"operasyon":
			var g: IndoorPerson = staff["op_kapi"]
			g.face_player(4.0)
			g.say("Operasyon merkezine hoş geldin. Bir şeye dokunma yeter.", 3.5)
		"garaj":
			var g2: IndoorPerson = staff["nobet_garaj"]
			g2.say("Polis araçlarına dokunma, gerisi serbest.", 3.5)


# ------------------------------------------------------------------ etkileşimler
func action(what: String) -> void:
	match what:
		"lift": lift()
		"rapor":
			main.hud.show_dialog("Haftalık Asayiş Raporu", "Hırsızlık olayları %12 azaldı, yaralama %4 arttı.\nÇete bağlantılı olaylarda %18 artış var.\n\nÖncelikli bölgeler: Yokuşbaşı, Çarşıbaşı, Sanayi.\nKarar: Gece devriyeleri ikiye katlanacak, sivil ekipler çarşıda kalacak.", [])
		"vaka":
			var lines: Array = ["Çarşıbaşı haraç şikâyetleri — 3 esnaf ifade verdi.", "Sanayi garajında boyanan çalıntı araçlar — teknik takip sürüyor."]
			if Game.zones.get("Yokuşbaşı", "") == "cakal":
				lines.append("Yokuşbaşı: Çakal Necmi ve adamları — gasp, yaralama.")
			if int(Game.flags.get("arrests", 0)) > 0:
				lines.append(tr("Mahalleden bir genç: %d gözaltı kaydı. \"Takipte kalsın.\"") % int(Game.flags.get("arrests", 0)))
			main.hud.show_dialog("Başkomiser — Vaka Panosu", "• " + "\n• ".join(lines.map(func(x): return tr(x))), [])
		"vidiwall":
			station._cameras()
		"harita":
			var owners: = {"biz": [], "cakal": [], "kartal": []}
			for z in Game.zones:
				var ow: String = Game.zones[z]
				if owners.has(ow):
					(owners[ow] as Array).append(z)
			var t: String = tr("Masadaki dokunmatik haritada bölgeler renkleriyle yanıp sönüyor.\n\n")
			t += tr("Çakallar (kırmızı): %s\n") % (", ".join(owners["cakal"]) if not owners["cakal"].is_empty() else "-")
			t += tr("Kartallar (mavi): %s\n") % (", ".join(owners["kartal"]) if not owners["kartal"].is_empty() else "-")
			t += tr("Kimliği belirsiz yeni grup (sarı): %s") % (", ".join(owners["biz"]) if not owners["biz"].is_empty() else "-")
			main.hud.show_dialog("Takip Odası — Harita Masası", t, [])
		"kanit":
			var t2: String = tr("Fotoğraflar kırmızı iplerle birbirine bağlanmış: Çakal Necmi → Tayfur → ulaklar; Kartal Rıfat → müzayede; ortada bir soru işareti.")
			if Game.flags.get("hakim", false):
				t2 += tr("\n\nNecmi'nin fotoğrafının üstüne kalın bir çarpı atılmış. Soru işaretinin altına biri kurşun kalemle \"Hırt?\" yazmış.")
			elif int(Game.flags.get("m_stage", 0)) >= 9:
				t2 += tr("\n\nSoru işaretinin yanında bulanık bir kamera karesi var. Kapüşonlu bir genç... sana çok benziyor.")
			main.hud.show_dialog("Kanıt Panosu", t2, [])
		"brifing":
			main.hud.show_dialog("Brifing Salonu", "OPERASYON BRİFİNGİ\nHedef: Yokuşbaşı çete yapılanması\nEkipler: ÖH Tim 1 · Asayiş 2 · Sivil 3\nSaat: 04:30 — şafak operasyonu\n\nKomiser Sinan: \"Sivil kayıp istemiyorum. Kapıyı ÖH açar, biz arkadan gireriz.\"", [])
		"telsiz":
			var calls: = ["Merkez, Ekip 2: Çarşıbaşı'nda iki grup arasında arbede, takviye istiyoruz.", "Merkez, Ekip 4: Park çevresinde kontrol tamam, devam ediyoruz.",
				"Merkez, Trafik 1: Ana caddede kaza, yol yarı kapalı.", "Merkez, Sivil 3: Kuyumcu önünde şüpheli araç, plaka sorgulayın.",
				"Merkez, Ekip 1: Sanayi'de yangın ihbarı asılsız çıktı."]
			var c: String = calls[(Game.day * 5 + int(Game.day_time)) % calls.size()]
			if Game.wanted > 0:
				c = "Merkez, tüm ekipler: aranan şahıs mahallede görüldü, dikkatli olun! (Sen buradasın ve kimse fark etmedi...)"
			main.hud.show_dialog("Haberleşme Odası", tr("Hoparlörden cızırtılı bir ses:") + "\n\n\"" + tr(c) + "\"", [])
		"dolap":
			main.hud.show_dialog("Özel Harekât Dolapları", "Kapaklarda isim yok, sadece numaralar. Birinin içinde kask, balistik yelek ve el yazısıyla bir not: \"Anneme söyleme.\"", [])
		"depo":
			main.hud.show_dialog("Silah Deposu", "Kafesli dolap çift kilitli. Kayıt defterinde her silahın kimde olduğu saat saat yazılı. Buradan bir şey çıkmaz.", [])
		"araclar":
			main.hud.show_dialog("Ekip Araçları", "Beş ekip otosu, iki sivil araç, iki çevik kuvvet zırhlısı ve Özel Harekât'ın siyah zırhlıları. Hepsinin anahtarı nöbetçide; rampa kapısı kartla açılıyor.", [])


func talk(pid: String) -> void:
	var p: IndoorPerson = staff.get(pid)
	if p == null:
		return
	p.face_player(5.0)
	match pid:
		"mudur": _mudur(p)
		"mudur_yrd": main.hud.show_dialog(p.display_name, ["Mahalle esnafıyla her ay toplanıyoruz. Haraç veren kimse yalnız değildir, bunu bilsinler.", "Müdür bey yoğun. Ne işin vardı?", "Okullara güvenlik semineri vereceğiz. Sen de gel, belki işine yarar."].pick_random(), [])
		"baskomiser": main.hud.show_dialog(p.display_name, ["Komiser Ahmet aşağıda danışmada mıydı? Söyle, rapor bekliyorum.", "Bu masadan her gün mahallenin bütün kavgaları geçer. Senin adın da geçiyor, haberin olsun.", "Ekiplerim gece gündüz sokakta. Biz uyumayız evlat."].pick_random(), [])
		"sekreter": main.hud.show_dialog(p.display_name, ["Müdür bey şu an toplantıda. Randevu için dilekçe vermeniz gerekiyor.", "Çay mı kahve mi? ...Şaka yaptım, ziyaretçiye ikram yok.", "Asansör sağınızda. Lütfen koridorda dolaşmayın."].pick_random(), [])
		"op_sef": main.hud.show_dialog(p.display_name, ["Burası mahallenin beyni. Hangi sokakta kim yürüyor, bu duvar bilir.", "Kamera her şeyi görür ama yorumlamaz. Onu biz yaparız.", "Sen kimsin? Kim aldı seni bu kata?"].pick_random(), [])
		"oh_lider": main.hud.show_dialog(p.display_name, ["Biz görünmeyiz. Görünüyorsak iş bitmiştir.", "Şafakta kapı çalarsa kaçma. Biz zaten arka kapıdayız.", "Sivil burada ne arıyor? Nöbetçi! ...Neyse, bir şeye dokunma."].pick_random(), [])
		"analist": main.hud.show_dialog(p.display_name, ["Telefonlar, plakalar, para trafiği... Çeteler sandığınızdan daha dağınık.", "Bu harita her gece güncelleniyor. Renkler değiştikçe biz de değişiyoruz.", "Merak etme, sen haritada daha küçük bir noktasın. Şimdilik."].pick_random(), [])
		"garaj_guvenlik":
			if Game.flags.get("pd_kart", false):
				main.hud.show_dialog(p.display_name, "Kartın var, yaya geçebilirsin. Araçla giriş yok ama, orası kesin.", [])
			else:
				main.hud.show_dialog(p.display_name, "Bu kapı yalnızca içeriden çıkan araçlar için açılır. Dışarıdan giriş yok; yetkili personel kartıyla yaya geçilir. Giriş ana kapıdan, sağda.", [])
		"bakim": main.hud.show_dialog(p.display_name, ["Bu zırhlılar savaş görmüş gibi geliyor her seferinde.", "Ekip otoları günde iki yüz kilometre. Lastik dayanmıyor!", "Yağ, fren, akü... Arabanın da canı var evlat."].pick_random(), [])
		"cevik1": main.hud.show_dialog(p.display_name, ["Kalkan yedi kilo, kask iki. Bir gün taşı bakalım.", "Maç günleri burası boşalır, herkes stadyumda.", "Kavgayı ayırmak, kavga etmekten zordur."].pick_random(), [])
		_:
			var lines: Array = _mumbles(pid)
			if lines.is_empty():
				lines = ["Meşgulüm, kusura bakma."]
			main.hud.show_dialog(p.display_name, str(lines.pick_random()), [])

func _mudur(p: IndoorPerson) -> void:
	var st: = int(Game.flags.get("m_stage", 0))
	var text: = "Otur evladım. Bu bina mahallenin güvencesi. Aşağıda dilekçe, burada karar, yukarıda operasyon... Hepsi tek bir şey için: huzur."
	if Game.flags.get("hakim", false):
		text = "Mahallede dengeler değişti, farkındayım. Ama şunu bil: bu binada hiçbir isim kalıcı değildir. Ne Necmi'ninki ne de seninki."
	elif st >= 9:
		text = "Yokuşbaşı'nda çeteler birbirine giriyor. Ben bu kargaşayı seven bir müdür değilim. Kim bu işin içindeyse, sonunda bu masanın önünde durur."
	elif st >= 4:
		text = "Çarşıbaşı'ndaki kavgaların dosyaları masama geliyor. Gençsin; yanlış adamlara bulaşma."
	var ch: Array = []
	if not Game.flags.get("pd_kart", false):
		ch.append(["Ziyaretçi kartı iste (otopark kapısından yaya geçiş)", func():
			var po: Node = main.police
			if Game.wanted > 0 or po.suspicion >= 20.0 or int(Game.flags.get("arrests", 0)) >= 3:
				main.hud.show_dialog(p.display_name, "Sana mı kart vereyim? Dosyan temiz olsun, sonra konuşuruz.", [])
				return
			Game.flags["pd_kart"] = true
			main.hud.show_dialog(p.display_name, "Peki. Sekreterden ziyaretçi kartını al. Otopark kapısından yaya geçebilirsin; araçla giriş yok, bilesin.", [])
			main.hud.show_notify("Emniyet ziyaretçi kartı aldın: otopark kapısı sana da açılır (yaya).")])
	ch.append(["\"Mahalleye daha fazla devriye lazım.\"", func(): main.hud.show_dialog(p.display_name, "Not aldım. Gece devriyeleri artırılacak. Teşekkür ederim, vatandaş duyarlılığı önemli.", [])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(p.display_name, text, ch)
