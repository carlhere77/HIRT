class_name Business
extends Node







var main: Node
var slots: Array = []
var _vis: Dictionary = {}
var _front_ia: Dictionary = {}
var _t: = 0.0
var _force_open: Dictionary = {}

const OPEN_H: = 8.0
const CLOSE_H: = 22.0
const LEVEL_F: = [1.0, 1.35, 1.75]
const MAX_ISLETME: = 4

const TYPES: = {
	"supermarket": {"ad": "Süpermarket", "kurulum": 15000, "ciro": 4200, "mal": 0.55, "gider": 260, "ihtiyac": 3, "kadro": 4, 
		"col": Color(0.85, 0.15, 0.12), "isimler": ["HIRT MARKET", "MAHALLE SÜPERMARKET", "EKONOMİ MARKET"], 
		"aciklama": "Yüksek ciro, düşük kâr payı. Kalabalık kadro ister; hafta sonları dolup taşar."}, 
	"yedekparca": {"ad": "Yedek Parça Dükkânı", "kurulum": 12000, "ciro": 3000, "mal": 0.5, "gider": 180, "ihtiyac": 2, "kadro": 3, 
		"col": Color(0.15, 0.3, 0.6), "isimler": ["HIRT OTO YEDEK PARÇA", "SANAYİ PARÇA", "MOTOR YEDEK PARÇA"], 
		"aciklama": "Sanayinin ustaları müşterin olur. Usta çalışan işi büyütür."}, 
	"eticaret": {"ad": "E-Ticaret Mağazası", "kurulum": 14000, "ciro": 3600, "mal": 0.55, "gider": 300, "ihtiyac": 2, "kadro": 4, 
		"col": Color(0.95, 0.5, 0.1), "isimler": ["HIRTSEPETİ", "MAHALLE KARGO", "HIZLI SİPARİŞ"], 
		"aciklama": "Dükkân depo olur, siparişler internetten gelir. Reklamdan en çok bu iş etkilenir; bölge ve hafta sonu fark etmez."}, 
	"kitapci": {"ad": "Kitapçı", "kurulum": 8000, "ciro": 1700, "mal": 0.5, "gider": 120, "ihtiyac": 1, "kadro": 2, 
		"col": Color(0.35, 0.2, 0.45), "isimler": ["HIRT KİTABEVİ", "SAHAF HASAN", "OKUMA KÖŞESİ"], 
		"aciklama": "Küçük ama sakin bir iş. Tek çalışanla döner, mahallede itibarını artırır."}, 
	"oyuncak": {"ad": "Oyuncakçı", "kurulum": 9000, "ciro": 2200, "mal": 0.5, "gider": 140, "ihtiyac": 2, "kadro": 3, 
		"col": Color(0.95, 0.3, 0.6), "isimler": ["OYUNCAK DÜNYASI", "MİNİK ADIMLAR OYUNCAK", "HIRT OYUNCAK"], 
		"aciklama": "Bayramlarda ve hafta sonlarında satış patlar; mahalle çocukları sever."}, 
	"petshop": {"ad": "Pet Shop", "kurulum": 10000, "ciro": 2400, "mal": 0.48, "gider": 160, "ihtiyac": 2, "kadro": 3, 
		"col": Color(0.1, 0.55, 0.45), "isimler": ["PATİ PET SHOP", "HIRT PET", "MİNNOŞ PET"], 
		"aciklama": "Mama ve aksesuar satışı. Kâr payı yüksek, müşteri sadık."}, 
	"elektronik": {"ad": "Elektronik Mağazası", "kurulum": 20000, "ciro": 6000, "mal": 0.68, "gider": 320, "ihtiyac": 3, "kadro": 4, 
		"col": Color(0.1, 0.3, 0.7), "isimler": ["HIRT ELEKTRONİK", "TEKNO MAHALLE", "BEYAZ EŞYA DÜNYASI"], 
		"aciklama": "Büyük para döner ama mal pahalı. Hırsızlığa karşı kamera şart."}, 
}


const SUPPLIERS: = {
	"ucuz": {"ad": "Ucuz toptancı", "carpan": 0.82, "memnun": -6.0, "aciklama": "En düşük mal maliyeti; ara sıra bozuk/kusurlu parti gelir, müşteri memnuniyeti düşer."}, 
	"normal": {"ad": "Bölge toptancısı", "carpan": 1.0, "memnun": 0.0, "aciklama": "Dengeli fiyat ve kalite."}, 
	"premium": {"ad": "Premium tedarikçi", "carpan": 1.22, "memnun": 7.0, "aciklama": "Kaliteli, markalı mal; müşteri memnuniyeti ve 'pahalı' fiyatla kâr artar."}, 
}
const CAMPAIGNS: = {
	"brosur": {"ad": "Mahalle broşürü", "fiyat": 200, "gun": 2, "carpan": 1.1, "aciklama": "Kapı kapı broşür. Ucuz, kısa süreli."}, 
	"fm": {"ad": "Mahalle FM reklamı", "fiyat": 450, "gun": 3, "carpan": 1.22, "aciklama": "Radyo spotu; tüm mahalle duyar."}, 
	"sosyal": {"ad": "Sosyal medya kampanyası", "fiyat": 700, "gun": 4, "carpan": 1.32, "aciklama": "Influencer ve reklam; e-ticarette en etkilisi."}, 
}
const DUTIES: = ["Kasa", "Reyon", "Depo", "Müşteri hizmetleri"]
const TRAITS: = {
	"caliskan": {"ad": "Çalışkan", "guc": 0.15, "memnun": 0.0, "ogrenme": 0.0}, 
	"guleryuz": {"ad": "Güler yüzlü", "guc": 0.0, "memnun": 3.0, "ogrenme": 0.0}, 
	"dikkatli": {"ad": "Dikkatli", "guc": 0.0, "memnun": 1.0, "ogrenme": 0.0}, 
	"hevesli": {"ad": "Hevesli", "guc": 0.0, "memnun": 0.0, "ogrenme": 0.05}, 
	"dalgin": {"ad": "Dalgın", "guc": -0.05, "memnun": -2.0, "ogrenme": 0.0}, 
	"tembel": {"ad": "Tembel", "guc": -0.15, "memnun": 0.0, "ogrenme": -0.02}, 
}
const ROLES: = {"cirak": {"ad": "Çırak", "maas": 150, "guc": 0.6}, "kalfa": {"ad": "Kalfa", "maas": 300, "guc": 1.0}, "usta": {"ad": "Usta", "maas": 500, "guc": 1.3}}
const ERKEK: = ["Ahmet", "Mehmet", "Mustafa", "Emre", "Burak", "Can", "Murat", "Serkan", "Oğuz", "Kerem", "Yusuf", "Onur", "Tolga", "Barış", "Ali", "Furkan", "Enes", "Berk", "Umut", "Sinan"]
const KADIN: = ["Ayşe", "Fatma", "Zeynep", "Elif", "Merve", "Esra", "Büşra", "Selin", "Derya", "Gizem", "Ceren", "Ebru", "Tuğba", "Seda", "Nur"]
const SOYAD: = ["Yılmaz", "Kaya", "Demir", "Şahin", "Çelik", "Yıldız", "Aydın", "Öztürk", "Arslan", "Doğan", "Kılıç", "Aslan", "Koç", "Kurt", "Özdemir"]


const SHIFT: = {
	"supermarket": {"reyon": ["Manav", "Şarküteri", "İçecek", "Temizlik", "Atıştırmalık"], "fiyat": [25, 160], 
		"urun": [["Domates", 0], ["Muz", 0], ["Beyaz peynir", 1], ["Sucuk", 1], ["Ayran", 2], ["Maden suyu", 2], ["Çamaşır deterjanı", 3], ["Bulaşık süngeri", 3], ["Cips", 4], ["Bisküvi", 4]]}, 
	"yedekparca": {"reyon": ["Fren", "Motor", "Elektrik", "Lastik", "Yağ ve sıvılar"], "fiyat": [120, 900], 
		"urun": [["Fren balatası", 0], ["Fren diski", 0], ["Triger kayışı", 1], ["Buji", 1], ["Akü", 2], ["Far ampulü", 2], ["Kış lastiği", 3], ["Jant kapağı", 3], ["Motor yağı", 4], ["Antifriz", 4]]}, 
	"eticaret": {"reyon": ["A rafı (elektronik)", "B rafı (giyim)", "C rafı (ev)", "D rafı (kozmetik)", "E rafı (kitap)"], "fiyat": [90, 600], 
		"urun": [["Bluetooth kulaklık", 0], ["Şarj kablosu", 0], ["Kapüşonlu sweatshirt", 1], ["Spor çorap", 1], ["Çay bardağı seti", 2], ["Nevresim takımı", 2], ["Parfüm", 3], ["Nemlendirici krem", 3], ["Roman", 4], ["Boyama kitabı", 4]]}, 
	"kitapci": {"reyon": ["Roman", "Çocuk kitapları", "Ders kitapları", "Tarih", "Kırtasiye"], "fiyat": [40, 220], 
		"urun": [["Polisiye roman", 0], ["Aşk romanı", 0], ["Masal kitabı", 1], ["Boyama kitabı", 1], ["Matematik soru bankası", 2], ["İngilizce sözlük", 2], ["Osmanlı tarihi", 3], ["Atatürk biyografisi", 3], ["Dolma kalem", 4], ["Ajanda", 4]]}, 
	"oyuncak": {"reyon": ["Peluş", "Arabalar", "Yapboz ve oyunlar", "Bebekler", "Dış mekân"], "fiyat": [60, 450], 
		"urun": [["Peluş ayı", 0], ["Peluş tavşan", 0], ["Uzaktan kumandalı araba", 1], ["Oyuncak kamyon", 1], ["1000 parça yapboz", 2], ["Kutu oyunu", 2], ["Bebek", 3], ["Bebek arabası", 3], ["Futbol topu", 4], ["Uçurtma", 4]]}, 
	"petshop": {"reyon": ["Kedi", "Köpek", "Balık", "Kuş", "Aksesuar"], "fiyat": [50, 500], 
		"urun": [["Kedi maması", 0], ["Kedi kumu", 0], ["Köpek maması", 1], ["Köpek tasması", 1], ["Akvaryum yemi", 2], ["Japon balığı", 2], ["Muhabbet kuşu yemi", 3], ["Kuş kafesi", 3], ["Taşıma çantası", 4], ["Tırmalama tahtası", 4]]}, 
	"elektronik": {"reyon": ["Televizyon", "Bilgisayar", "Beyaz eşya", "Küçük ev aletleri", "Aksesuar"], "fiyat": [300, 4000], 
		"urun": [["55 inç televizyon", 0], ["Ses sistemi", 0], ["Dizüstü bilgisayar", 1], ["Oyun faresi", 1], ["Buzdolabı", 2], ["Çamaşır makinesi", 2], ["Elektrikli süpürge", 3], ["Tost makinesi", 3], ["Kablosuz kulaklık", 4], ["Uzatma kablosu", 4]]}, 
}

var canli: IsletmeCanli

func setup(m: Node) -> void :
	main = m
	canli = IsletmeCanli.new()
	canli.name = "IsletmeCanli"
	add_child(canli)
	canli.setup(self)
	var W: WorldBuilder = main.world
	slots = W.get_meta("vacant_shops") if W.has_meta("vacant_shops") else []
	for s in slots:
		var id: String = s["id"]
		var ia: = Interactable.create(main, (s["pos"] as Vector3) + Vector3(0, 1.0, 0), 1.4, "", "isletme_kapi", id)
		_front_ia[id] = ia
		_refresh_prompt(id)


func refresh() -> void :
	_force_open.clear()
	Game.flags["isl_son_saat"] = Game.day * 24 + int(Game.day_time)
	for s in slots:
		var id: String = s["id"]
		if all().has(id):
			IsletmeSim.hazirla(all()[id])
			_build(id)
		else:
			_unbuild(id)
		s["sf"] = 1.0
		ShopInteriors.set_shutter(s["shutter"], 1.0)
		_refresh_prompt(id)


func all() -> Dictionary:
	if typeof(Game.flags.get("isletmeler", null)) != TYPE_DICTIONARY:
		Game.flags["isletmeler"] = {}
	return Game.flags["isletmeler"]

func get_b(id: String) -> Dictionary:
	return all().get(id, {})

func slot(id: String) -> Dictionary:
	for s in slots:
		if s["id"] == id:
			return s
	return {}

func shop_price(id: String) -> int:
	var s: = slot(id)
	var h: = absi(hash(id)) % 7
	var base: = 9000 + h * 1000
	if place_name(id) in ["Bulvar", "Doğu caddesi"]:
		base += 2500
	return base

func place_name(id: String) -> String:
	var s: = slot(id)
	var p: Vector3 = s.get("pos", Vector3.ZERO)
	var z: = Game.zone_at(p) if not s.is_empty() else ""
	if z != "":
		return z
	if p.x > 150.0:
		return "Doğu caddesi"
	if p.z < -150.0:
		return "Bulvar"
	return "Ana yol (batı)"

func staff_eff(b: Dictionary) -> float:
	var e: = 0.0
	for c in b.get("calisanlar", []):
		e += float(ROLES[str(c["rol"])]["guc"]) + float(TRAITS.get(str(c.get("ozellik", "")), {}).get("guc", 0.0))
	return e

func wages(b: Dictionary) -> int:
	var w: = 0
	for c in b.get("calisanlar", []):
		w += int(c.get("maas", ROLES[str(c["rol"])]["maas"]))
	return w

func avg_skill(b: Dictionary) -> float:
	var cs: Array = b.get("calisanlar", [])
	if cs.is_empty():
		return 1.0
	var s: = 0.0
	for c in cs:
		s += float(c["beceri"])
	return s / cs.size()

func is_open_now(id: String) -> bool:
	var b: = get_b(id)
	if b.is_empty() or int(b.get("acilis", 0)) > Game.day:
		return false
	if (b.get("calisanlar", []) as Array).is_empty() or bool(b.get("kapali", false)):
		return false
	return Game.day_time >= OPEN_H and Game.day_time < CLOSE_H

func level_cost(b: Dictionary) -> int:
	return int(TYPES[str(b["tur"])]["kurulum"] * (0.6 if int(b.get("seviye", 1)) == 1 else 0.9))

func value(b: Dictionary) -> int:
	return int(float(b.get("yatirim", 0)) * 0.7)

func price_label(p: String) -> String:
	return {"ucuz": "Ucuz (müşteri çok, kâr az)", "normal": "Normal", "pahali": "Pahalı (müşteri az, kâr çok)"}.get(p, "Normal")

func sections(b: Dictionary) -> Array:
	return SHIFT[str(b["tur"])]["reyon"]


func stock(b: Dictionary) -> Dictionary:
	if typeof(b.get("stok", null)) != TYPE_DICTIONARY:
		var st: = {}
		for r in sections(b):
			st[r] = 100.0
		b["stok"] = st
	return b["stok"]

func stock_avg(b: Dictionary) -> float:
	if b.has("urunler"):
		var t0: = 0.0
		var n0: = 0
		for sku in b["urunler"]:
			var cap: = IsletmeSim.raf_kap(b, sku)
			if cap > 0:
				t0 += clampf(float(b["urunler"][sku]["raf"]) / cap, 0.0, 1.0)
				n0 += 1
		return 100.0 * t0 / maxf(1.0, n0)
	var st: = stock(b)
	var t: = 0.0
	for r in st:
		t += float(st[r])
	return t / maxf(1.0, st.size())


func unit_cost(b: Dictionary) -> float:
	var t: Dictionary = TYPES[str(b["tur"])]
	var lv: = clampi(int(b.get("seviye", 1)), 1, 3)
	return float(t["ciro"]) * float(LEVEL_F[lv - 1]) * float(t["mal"]) / 100.0 * float(SUPPLIERS[str(b.get("tedarikci", "normal"))]["carpan"])

func order_cost(b: Dictionary) -> int:
	var st: = stock(b)
	var deficit: = 0.0
	for r in st:
		deficit += 100.0 - float(st[r])
	return int(round(deficit * unit_cost(b) * (1.0 - 0.04 * mini(2, duty_count(b, "Depo")))))

func order_now(id: String) -> String:
	var b: = get_b(id)
	var c: = order_cost(b)
	if c <= 0:
		return "Raflar zaten dolu."
	if not Game.spend(c, "Mal alımı: " + str(b["ad"])):
		return "Sipariş için %d ₺ lazım." % c
	var st: = stock(b)
	for r in st:
		st[r] = 100.0
	_log(b, "Toptancıdan mal geldi: %d ₺." % c)
	return "Sipariş verildi, raflar doldu (%d ₺)." % c

func duty_count(b: Dictionary, duty: String) -> int:
	var n: = 0
	for c in b.get("calisanlar", []):
		if str(c.get("gorev", "Reyon")) == duty:
			n += 1
	return n

func set_duty(id: String, k: int, duty: String) -> void :
	var cs: Array = get_b(id)["calisanlar"]
	if k >= 0 and k < cs.size() and duty in DUTIES:
		cs[k]["gorev"] = duty


func demand(b: Dictionary, d: int = -1) -> float:
	if d < 0:
		d = Game.day
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(str(b["tur"]) + "_w" + str(d / 7))
	return snappedf(rng.randf_range(0.85, 1.2), 0.01)

func demand_label(b: Dictionary) -> String:
	var dm: = demand(b)
	return "yüksek" if dm > 1.1 else ("düşük" if dm < 0.95 else "normal")

func campaign_active(b: Dictionary, d: int = -1) -> String:
	if d < 0:
		d = Game.day
	var k: Variant = b.get("kampanya", null)
	if typeof(k) == TYPE_DICTIONARY and int(k.get("bitis", -1)) >= d:
		return str(k["tur"])
	return ""

func _log(b: Dictionary, text: String) -> void :
	var lg: Array = b.get("olaylar", [])
	lg.append([Game.day, text])
	while lg.size() > 20:
		lg.pop_front()
	b["olaylar"] = lg

func daily_estimate(b: Dictionary) -> int:
	var hist: Array = b.get("gecmis", [])
	if hist.is_empty():
		return 0
	return int(hist[hist.size() - 1]["net"])

func daily_income() -> int:
	var t: = 0
	for id in all():
		t += daily_estimate(all()[id])
	return t


func front_interact(id: String) -> void :
	var b: = get_b(id)
	if b.is_empty():
		_offer(id)
		return
	if int(b.get("acilis", 0)) > Game.day:
		main.hud.show_dialog(str(b["ad"]), "Usta ekip içeride tadilat yapıyor: raflar kuruluyor, tabela asılıyor. İşletme yarın sabah 08:00'de açılacak.", [])
		return

	_force_open[id] = 90.0
	Sfx.play("door", -8.0, 1.0)
	main.hud.show_notify("%s: kepengi açtın." % str(b["ad"]))

func _offer(id: String) -> void :
	var s: = slot(id)
	var price: = shop_price(id)
	var n: = all().size()
	var txt: = "%s — %s\nBoş dükkân, 80 m², vitrinli, depolu. Sahibinden satılık.\n\nDükkân fiyatı: %d ₺\nCebinde: %d ₺" % [str(s["title"]), place_name(id), price, Game.money]
	if n >= MAX_ISLETME:
		main.hud.show_dialog("Boş dükkân", txt + "\n\nŞimdilik en fazla %d işletme yönetebilirsin." % MAX_ISLETME, [])
		return
	main.hud.show_dialog("Boş dükkân", txt + "\n\nAlırsan içine istediğin işletmeyi kurarsın; ofisteki bilgisayardan ya da tezgâhtan yönetirsin.", [
		["Dükkânı satın al (%d ₺)" % price, func(): _choose_type(id)], 
		["Haritada işaretle", func(): mark(id)], 
		["Vazgeç", Callable()]])


const KIRA_AYLIK: = 3000
const KIRA_GUN: = 30
var _kirala: = false

func _choose_type(id: String) -> void :

	if main.get("isletme_app") != null and all().size() < MAX_ISLETME:
		main.isletme_app._tur_slot = id
		main.isletme_app.ac("", "tursec")
		return
	var price: = shop_price(id)
	main.hud.show_dialog("Boş dükkân", "Bu dükkânı satın alabilir ya da kiralayabilirsin.\nSatın al: %d ₺ (tapu senin, kira yok).\nKirala: ayda %d ₺ (ilk ay peşin, sonra her %d günde bir otomatik ödenir).\nCebinde: %d ₺" % [price, KIRA_AYLIK, KIRA_GUN, Game.money], [
		["Satın al — %d ₺" % price, func():
			_kirala = false
			_choose_type2(id)], 
		["Kirala — aylık %d ₺" % KIRA_AYLIK, func():
			_kirala = true
			_choose_type2(id)], 
		["Vazgeç", Callable()]])

func _choose_type2(id: String) -> void :
	var price: = KIRA_AYLIK if _kirala else shop_price(id)
	var ch: Array = []
	for t in TYPES:
		var td: Dictionary = TYPES[t]
		var tid: String = t
		ch.append(["%s — kurulum %d ₺ (toplam %d ₺)" % [td["ad"], td["kurulum"], price + int(td["kurulum"])], func(): _type_info(id, tid)])
	ch.append(["Vazgeç", Callable()])
	main.hud.show_dialog("Hangi işletmeyi kuracaksın?", "%s: %d ₺. Kurulum: raflar, tezgâh, ilk mal, tabela. Cebinde: %d ₺" % ["İlk ayın kirası" if _kirala else "Dükkân", price, Game.money], ch)

func _type_info(id: String, t: String) -> void :
	var td: Dictionary = TYPES[t]
	var txt: = "%s\n%s\n\nGünlük tahmini ciro: ~%d ₺ (tam kadro)\nMal maliyeti: cironun %%%d'i · Dükkân gideri: %d ₺/gün\nGereken çalışan: %d (en fazla %d)" % [
		td["ad"], td["aciklama"], td["ciro"], int(float(td["mal"]) * 100.0), td["gider"], td["ihtiyac"], td["kadro"]]
	var ch: Array = []
	for nm in td["isimler"]:
		var nn: String = nm
		ch.append(["Adı: %s" % nn, func(): buy(id, t, nn)])
	ch.append(["Başka tür seç", func(): _choose_type2(id)])
	main.hud.show_dialog(str(td["ad"]), txt, ch)

func buy(id: String, t: String, nm: String) -> bool:
	if all().has(id) or all().size() >= MAX_ISLETME:
		return false
	var kiralik: = _kirala
	var total: = (KIRA_AYLIK if kiralik else shop_price(id)) + int(TYPES[t]["kurulum"])
	if not Game.spend(total, "İşletme kurulumu: " + nm):
		main.hud.show_notify("Yeterli paran yok (%d ₺ gerekli)." % total)
		return false
	all()[id] = {"tur": t, "ad": nm, "seviye": 1, "fiyat": "normal", "memnun": 55.0, "reklam": 0, "kamera": false, 
		"calisanlar": [], "adaylar": [], "aday_gun": -1, "gecmis": [], "vardiya_gun": -1, "vardiya_n": 0, "ek_ciro": 0, 
		"acilis": Game.day + 1, "yatirim": total, "kuruldu": Game.day, "tedarikci": "normal", "oto_siparis": true, "sadakat": false, "olaylar": []}
	if kiralik:
		all()[id]["kiralik"] = true
		all()[id]["kira_gun"] = Game.day
		all()[id]["yatirim"] = int(TYPES[t]["kurulum"])
	_kirala = false
	IsletmeSim.hazirla(all()[id])
	_log(all()[id], "%s %s (%d ₺)." % [nm, "kiralandı ve kuruldu" if kiralik else "kuruldu", total])
	_build(id)
	_refresh_prompt(id)
	Game.change_rep(2, 1)
	main.hud.show_dialog(nm, ("Kira sözleşmesi imzalandı (ayda %d ₺, her %d günde bir otomatik)! Tadilat" % [KIRA_AYLIK, KIRA_GUN] if kiralik else "Tapu ve ruhsat senin! Tadilat") + " bu gece bitecek, %s yarın sabah 08:00'de açılıyor.\n\nŞimdi çalışan bul: ofisteki bilgisayarda \"İşletmelerim\" ya da buradaki tezgâh. Çalışan yoksa dükkân açılmaz." % nm, [])
	return true

func mark(id: String) -> void :
	var s: = slot(id)
	if s.is_empty():
		return
	main.hud.minimap.waypoint = s["pos"]
	main.hud.show_notify("Dükkân haritada işaretlendi.")

func sell(id: String) -> void :
	var b: = get_b(id)
	if b.is_empty():
		return
	var v: = value(b)
	Game.add_money(v, "İşletme satışı: " + str(b["ad"]))
	all().erase(id)
	_unbuild(id)
	_refresh_prompt(id)


func _rand_person(rng: RandomNumberGenerator, rol: String) -> Dictionary:
	var f: = rng.randf() < 0.35
	var ad: String = (KADIN[rng.randi() % KADIN.size()] if f else ERKEK[rng.randi() % ERKEK.size()]) + " " + SOYAD[rng.randi() % SOYAD.size()]
	var sk: float = {"cirak": rng.randf_range(1.0, 1.6), "kalfa": rng.randf_range(2.2, 3.2), "usta": rng.randf_range(3.8, 4.6)}[rol]
	var maas: int = int(round(float(ROLES[rol]["maas"]) * rng.randf_range(0.9, 1.15) / 10.0) * 10)
	var tr: Array = TRAITS.keys()
	return {"ad": ad, "rol": rol, "beceri": snappedf(sk, 0.1), "moral": 70.0, "maas": maas, "f": f, "egitim": -1, "seed": rng.randi() % 1000, 
		"ozellik": tr[rng.randi() % tr.size()], "gorev": {"cirak": "Reyon", "kalfa": "Kasa", "usta": "Müşteri hizmetleri"}[rol], "giris": -1}

func candidates(id: String) -> Array:
	var b: = get_b(id)
	if int(b.get("aday_gun", -1)) != Game.day:
		var rng: = RandomNumberGenerator.new()
		rng.seed = hash(id + str(Game.day))
		var c: Array = []
		for k in 3:
			var r: = rng.randf()
			c.append(_rand_person(rng, "cirak" if r < 0.55 else ("kalfa" if r < 0.88 else "usta")))
		b["adaylar"] = c
		b["aday_gun"] = Game.day
	return b["adaylar"]

func hire(id: String, k: int) -> String:
	var b: = get_b(id)
	var c: Array = candidates(id)
	if k < 0 or k >= c.size():
		return ""
	var t: Dictionary = TYPES[str(b["tur"])]
	if (b["calisanlar"] as Array).size() >= int(t["kadro"]) + int(b.get("seviye", 1)) - 1:
		return "Kadro dolu. Mağazayı büyütürsen daha çok çalışan alabilirsin."
	var p: Dictionary = c[k]
	c.remove_at(k)
	p["giris"] = Game.day
	if duty_count(b, "Kasa") == 0:
		p["gorev"] = "Kasa"
	(b["calisanlar"] as Array).append(p)
	_spawn_staff(id)
	_log(b, "%s işe alındı (%s)." % [p["ad"], ROLES[str(p["rol"])]["ad"]])
	return "%s işe başladı (%s, günlük %d ₺)." % [p["ad"], ROLES[str(p["rol"])]["ad"], p["maas"]]

func fire(id: String, k: int) -> String:
	var b: = get_b(id)
	var cs: Array = b["calisanlar"]
	if k < 0 or k >= cs.size():
		return ""
	var p: Dictionary = cs[k]
	cs.remove_at(k)
	for o in cs:
		o["moral"] = maxf(0.0, float(o["moral"]) - 6.0)
	if duty_count(b, "Kasa") == 0 and not cs.is_empty():
		cs[0]["gorev"] = "Kasa"
	_spawn_staff(id)
	return "%s ile yollar ayrıldı. Diğer çalışanların morali biraz düştü." % p["ad"]

func train(id: String, k: int) -> String:
	var b: = get_b(id)
	var cs: Array = b["calisanlar"]
	if k < 0 or k >= cs.size():
		return ""
	var p: Dictionary = cs[k]
	if int(p.get("egitim", -1)) == Game.day:
		return "%s bugün zaten kursa gitti. Yarın tekrar." % p["ad"]
	if float(p["beceri"]) >= 5.0:
		return "%s işinde zirvede, öğrenecek bir şey kalmadı." % p["ad"]
	if not Game.spend(300, "Çalışan eğitimi"):
		return "Eğitim için 300 ₺ lazım."
	p["egitim"] = Game.day
	p["beceri"] = minf(5.0, snappedf(float(p["beceri"]) + 0.5, 0.1))
	p["moral"] = minf(100.0, float(p["moral"]) + 8.0)
	return "%s kursa gitti: beceri %.1f/5. Morali yükseldi." % [p["ad"], p["beceri"]]

func can_promote(p: Dictionary) -> bool:
	return (str(p["rol"]) == "cirak" and float(p["beceri"]) >= 2.5) or (str(p["rol"]) == "kalfa" and float(p["beceri"]) >= 4.0)

func promote(id: String, k: int) -> String:
	var b: = get_b(id)
	var cs: Array = b["calisanlar"]
	if k < 0 or k >= cs.size():
		return ""
	var p: Dictionary = cs[k]
	if not can_promote(p):
		return "%s henüz terfiye hazır değil (çırak 2.5, kalfa 4.0 beceri ister)." % p["ad"]
	p["rol"] = "kalfa" if str(p["rol"]) == "cirak" else "usta"
	p["maas"] = int(ROLES[str(p["rol"])]["maas"])
	p["moral"] = minf(100.0, float(p["moral"]) + 25.0)
	_spawn_staff(id)
	_log(b, "%s %s oldu." % [p["ad"], ROLES[str(p["rol"])]["ad"]])
	return "Tebrikler! %s artık %s. Yeni maaşı %d ₺/gün." % [p["ad"], ROLES[str(p["rol"])]["ad"], p["maas"]]

func bonus(id: String) -> String:
	var b: = get_b(id)
	var cs: Array = b["calisanlar"]
	if cs.is_empty():
		return "Çalışan yok."
	var tot: = 100 * cs.size()
	if not Game.spend(tot, "Çalışan primi"):
		return "Prim için %d ₺ lazım." % tot
	for p in cs:
		p["moral"] = minf(100.0, float(p["moral"]) + 15.0)
	return "Herkese 100 ₺ prim verdin. Ekibin morali yükseldi."


func set_price(id: String, p: String) -> void :
	get_b(id)["fiyat"] = p

func advertise(id: String, kind: String = "fm") -> String:
	var b: = get_b(id)
	if not CAMPAIGNS.has(kind):
		return ""
	var c: Dictionary = CAMPAIGNS[kind]
	if campaign_active(b) != "":
		return "Bir kampanya zaten yayında (Gün %d'e kadar)." % int(b["kampanya"]["bitis"])
	if not Game.spend(int(c["fiyat"]), "Kampanya: " + str(b["ad"])):
		return "Kampanya için %d ₺ lazım." % int(c["fiyat"])
	b["kampanya"] = {"tur": kind, "bitis": Game.day + int(c["gun"]) - 1}
	_log(b, "%s başladı (%d gün)." % [c["ad"], c["gun"]])
	return "%s başladı: %d gün boyunca müşteri artacak." % [c["ad"], c["gun"]]

func set_supplier(id: String, sup: String) -> String:
	var b: = get_b(id)
	if not SUPPLIERS.has(sup):
		return ""
	b["tedarikci"] = sup
	_log(b, "Tedarikçi: %s." % SUPPLIERS[sup]["ad"])
	return "Tedarikçi değişti: %s. Yeni siparişlerden itibaren geçerli." % SUPPLIERS[sup]["ad"]

func toggle_auto_order(id: String) -> String:
	var b: = get_b(id)
	b["oto_siparis"] = not bool(b.get("oto_siparis", true))
	return "Otomatik sipariş %s." % ("açık: her gece raflar tamamlanır" if b["oto_siparis"] else "kapalı: siparişi sen vereceksin")

func buy_loyalty(id: String) -> String:
	var b: = get_b(id)
	if bool(b.get("sadakat", false)):
		return "Sadakat kartı programı zaten var."
	if not Game.spend(1500, "Sadakat kartı programı"):
		return "Program için 1500 ₺ lazım."
	b["sadakat"] = true
	b["yatirim"] = int(b.get("yatirim", 0)) + 1500
	_log(b, "Sadakat kartı programı başladı.")
	return "Sadakat kartı başladı: müşteriler geri geliyor, memnuniyet ve ciro kalıcı olarak artar."

func upgrade(id: String) -> String:
	var b: = get_b(id)
	if int(b.get("seviye", 1)) >= 3:
		return "Mağaza zaten en büyük hâlinde."
	var c: = level_cost(b)
	if not Game.spend(c, "Mağaza büyütme"):
		return "Büyütmek için %d ₺ lazım." % c
	b["seviye"] = int(b.get("seviye", 1)) + 1
	b["yatirim"] = int(b.get("yatirim", 0)) + c
	_log(b, "Mağaza büyütüldü: seviye %d." % int(b["seviye"]))
	_build(id)
	return "%s büyüdü (seviye %d): daha çok raf, daha çok ürün, +1 çalışan kadrosu." % [b["ad"], b["seviye"]]

func buy_camera(id: String) -> String:
	var b: = get_b(id)
	if bool(b.get("kamera", false)):
		return "Kamera sistemi zaten kurulu."
	if not Game.spend(800, "Güvenlik kamerası"):
		return "Kamera sistemi 800 ₺."
	b["kamera"] = true
	b["yatirim"] = int(b.get("yatirim", 0)) + 800
	_log(b, "Güvenlik kameraları kuruldu.")
	_build(id)
	return "Güvenlik kameraları kuruldu: hırsızlık riski kalktı."

func toggle_closed(id: String) -> String:
	var b: = get_b(id)
	b["kapali"] = not bool(b.get("kapali", false))
	return "%s %s." % [b["ad"], "bugünden itibaren kapalı (maaşlar yine ödenir)" if b["kapali"] else "yeniden açık"]


func on_new_day() -> void :
	_yakala(Game.day * 24 - 1)
	var rep: PackedStringArray = []
	var total: = 0
	for id in all().keys():
		var b: Dictionary = all()[id]
		if int(b.get("acilis", 0)) > Game.day - 1:
			if int(b.get("acilis", 0)) == Game.day:
				rep.append("%s bugün açılıyor." % b["ad"])
			continue
		var r: = IsletmeSim.gun_sonu(self, id, b, Game.day - 1)
		total += int(r["net"])
		rep.append("%s: %d müşteri, ciro %d ₺, net %s%d ₺%s" % [b["ad"], r["musteri"], r["ciro"], "+" if int(r["net"]) >= 0 else "", r["net"], (" · " + str(r["olay"])) if str(r["olay"]) != "" else ""])
	if not rep.is_empty() and main.get("phone") != null:
		main.phone.send("Hırt Holding · İşletmeler", "Dünün raporu:\n" + "\n".join(rep) + ("\nToplam: %s%d ₺" % ["+" if total >= 0 else "", total] if total != 0 else ""))

func _settle(id: String, b: Dictionary, d: int) -> Dictionary:
	var t: Dictionary = TYPES[str(b["tur"])]
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(id) ^ (d * 2654435761)
	for _k in 3:
		rng.randi()
	var cov: = clampf(staff_eff(b) / float(t["ihtiyac"]), 0.0, 1.0)
	var open: = cov > 0.0 and not bool(b.get("kapali", false))
	var sk: = avg_skill(b)
	var pr: String = str(b.get("fiyat", "normal"))
	var sup: Dictionary = SUPPLIERS[str(b.get("tedarikci", "normal"))]

	var cust_f: float = {"ucuz": 1.25, "normal": 1.0, "pahali": 0.78}.get(pr, 1.0)
	var unit_f: float = {"ucuz": 0.88, "normal": 1.0, "pahali": 1.15}.get(pr, 1.0)
	var price_f: = cust_f * unit_f
	var sat: = float(b.get("memnun", 55.0))
	var lv: = clampi(int(b.get("seviye", 1)), 1, 3)
	var ec: = str(b["tur"]) == "eticaret"
	var camp: = campaign_active(b, d)
	var ad_f: = 1.0
	if camp != "":
		ad_f = float(CAMPAIGNS[camp]["carpan"])
		if ec and camp == "sosyal":
			ad_f += 0.13
	var zone_f: = 1.0
	if not ec:
		var zo: String = str(Game.zones.get(place_name(id), ""))
		zone_f = 1.1 if zo == "biz" else (0.9 if zo in ["cakal", "kartal", "kurt"] else 1.0)
	var wk: = 1.15 if (d % 7) in [5, 6] and not ec else 1.0
	var dm: = demand(b, d)
	var loy: = 1.06 if bool(b.get("sadakat", false)) else 1.0

	var st: = stock(b)
	var stock_f: = 0.0
	for r in st:
		stock_f += clampf(float(st[r]) / 35.0, 0.0, 1.0)
	stock_f /= maxf(1.0, st.size())
	var potential: = float(t["ciro"]) * float(LEVEL_F[lv - 1])
	var ciro: = 0.0
	if open:
		ciro = potential * pow(cov, 0.7) * (0.75 + 0.1 * sk) * price_f * (0.6 + sat / 100.0 * 0.6) * ad_f * zone_f * wk * dm * loy * (0.25 + 0.75 * stock_f) * rng.randf_range(0.9, 1.1)
	ciro += float(b.get("ek_ciro", 0))

	var sold_pts: = ciro / maxf(1.0, potential * unit_f) * 100.0
	var avail: = 0.0
	for r in st:
		avail += float(st[r])
	if sold_pts > avail:
		ciro *= avail / maxf(1.0, sold_pts)
		sold_pts = avail
	var empty_sections: = 0
	var keys: Array = st.keys()
	for k in keys.size():
		var share: = rng.randf_range(0.6, 1.4) / keys.size()
		st[keys[k]] = maxf(0.0, float(st[keys[k]]) - sold_pts * share)
		if float(st[keys[k]]) < 10.0:
			empty_sections += 1

	var waste_rate: = maxf(0.0, 0.05 - 0.01 * duty_count(b, "Reyon"))
	var order: = 0
	if bool(b.get("oto_siparis", true)) and open:
		order = int(round(order_cost(b) * (1.0 + waste_rate)))
		for r in st:
			st[r] = 100.0
	var mal: = float(order)
	var gider: = float(t["gider"]) * (1.0 + 0.3 * (lv - 1))
	var maas: = float(wages(b))
	var olay: = ""
	var olay_tl: = 0.0
	var roll: = rng.randf()
	var theft_risk: = 0.07
	for c in b["calisanlar"]:
		if str(c.get("ozellik", "")) == "dikkatli":
			theft_risk -= 0.015
	if open and roll < theft_risk and not bool(b.get("kamera", false)):
		olay_tl = - float(rng.randi_range(200, 600))
		olay = "Hırsızlık oldu (%d ₺). Kamera kurdurmayı düşün." % int( - olay_tl)
	elif open and roll < 0.11:
		olay_tl = -250.0
		olay = "Belediye denetimi, eksik etiket cezası (250 ₺)."
	elif open and roll < 0.17:
		sat = minf(100.0, sat + 8.0)
		olay = "Bir müşteri sosyal medyada övdü, memnuniyet arttı."
	elif open and roll < 0.24 and str(b.get("tedarikci", "normal")) == "ucuz":
		sat = maxf(0.0, sat - 7.0)
		olay = "Ucuz toptancıdan kusurlu parti geldi; iadeler oldu."
	elif open and roll < 0.27 and lv >= 2:
		olay_tl = float(rng.randi_range(300, 700))
		olay = "Toplu sipariş: bir düğün salonu %d ₺'lik alışveriş yaptı." % int(olay_tl)
	if open and duty_count(b, "Kasa") == 0 and (b["calisanlar"] as Array).size() > 0:
		olay += (" " if olay != "" else "") + "Kasada kimse yok, kuyruklar oluştu."
	if empty_sections > 0 and open:
		olay += (" " if olay != "" else "") + "%d reyon boş kaldı." % empty_sections
	var net: = int(round(ciro - mal - gider - maas + olay_tl))
	var paid: = true
	if net >= 0:
		Game.money += net
		Game.money_changed.emit(Game.money)
		Game.log_money(net, "İşletme: " + str(b["ad"]))
	else:
		if Game.money >= - net:
			Game.spend( - net, "İşletme zararı: " + str(b["ad"]))
		else:
			paid = false
			Game.spend(Game.money, "İşletme zararı: " + str(b["ad"]))

	var trait_sat: = 0.0
	for c in b["calisanlar"]:
		trait_sat += float(TRAITS.get(str(c.get("ozellik", "")), {}).get("memnun", 0.0))
	var target: float = 35.0 + 25.0 * cov + 6.0 * sk + {"ucuz": 10.0, "normal": 0.0, "pahali": -10.0}.get(pr, 0.0) + float(b.get("vardiya_puan", 0)) * 3.0\
	+ float(sup["memnun"]) + 3.0 * duty_count(b, "Müşteri hizmetleri") + trait_sat + (8.0 if bool(b.get("sadakat", false)) else 0.0)\
	- 12.0 * (1.0 - stock_f) - (10.0 if duty_count(b, "Kasa") == 0 else 0.0)
	if not open:
		target = sat - 10.0
	sat = clampf(lerpf(sat, target, 0.3), 0.0, 100.0)
	b["memnun"] = snappedf(sat, 0.1)

	var has_usta: = false
	for c in b["calisanlar"]:
		if str(c["rol"]) == "usta":
			has_usta = true
	var quit: Array = []
	for c in b["calisanlar"]:
		var gain: = 0.05 + (0.08 if has_usta and str(c["rol"]) != "usta" else 0.0) + 0.04 * float(b.get("vardiya_n_dun", 0)) + float(TRAITS.get(str(c.get("ozellik", "")), {}).get("ogrenme", 0.0))
		c["beceri"] = minf(5.0, snappedf(float(c["beceri"]) + gain, 0.01))
		c["moral"] = clampf(float(c["moral"]) + (1.5 if paid else -25.0) + (2.0 if sat > 70.0 else (-2.0 if sat < 35.0 else 0.0)), 0.0, 100.0)
		if float(c["moral"]) < 15.0:
			quit.append(c)
	for c in quit:
		(b["calisanlar"] as Array).erase(c)
		olay += (" " if olay != "" else "") + "%s istifa etti (moral çok düşüktü)." % c["ad"]
	var rec: = {"gun": d, "ciro": int(round(ciro)), "mal": int(round(mal)), "gider": int(round(gider)), "maas": int(maas), "net": net, "olay": olay, "memnun": int(sat), "siparis": order, "talep": dm}
	var hist: Array = b.get("gecmis", [])
	hist.append(rec)
	while hist.size() > 14:
		hist.pop_front()
	b["gecmis"] = hist
	if olay != "":
		_log(b, olay)
	b["ek_ciro"] = 0
	b["vardiya_puan"] = 0
	b["vardiya_n_dun"] = 0
	return rec


var _sh: Dictionary = {}

func counter_menu(id: String) -> void :
	var b: = get_b(id)
	if b.is_empty():
		return

	if main.get("isletme_app") != null:
		var ch2: Array = []
		if int(b.get("acilis", 0)) <= Game.day:
			ch2.append(["Kasaya geç: müşterileri sen karşıla (ürün okut, ödeme al)", func(): main.kasa_modu.gir(id)])
			ch2.append(["Tezgâha geç: vardiya çalış (2 saat)", func(): start_shift(id)])
		ch2.append(["Yönetim paneli (stok, personel, finans, rakipler)", func(): main.isletme_app.ac(id)])
		ch2.append(["Tasarım modu (mobilya yerleştir)", func(): main.tasarim.ac(id)])
		ch2.append(["Kapat", Callable()])
		var bg: Dictionary = b.get("bugun", {})
		main.hud.show_dialog(str(b["ad"]), "Bugün: %d müşteri · ciro %d ₺ · memnuniyet %d/100" % [int(bg.get("musteri", 0)), int(float(bg.get("ciro", 0))), int(float(b.get("memnun", 55)))], ch2)
		return
	var t: Dictionary = TYPES[str(b["tur"])]
	var hist: Array = b.get("gecmis", [])
	var last: = ""
	if not hist.is_empty():
		var r: Dictionary = hist[hist.size() - 1]
		last = "\nDün: ciro %d ₺ · mal %d ₺ · gider %d ₺ · maaş %d ₺ · NET %s%d ₺" % [r["ciro"], r["mal"], r["gider"], r["maas"], "+" if int(r["net"]) >= 0 else "", r["net"]]
	var txt: = "%s · %s · seviye %d\nÇalışan: %d/%d · Müşteri memnuniyeti: %d/100 · Fiyat: %s%s\n\nDetaylı yönetim: ofisteki bilgisayarda \"İşletmelerim\"." % [
		t["ad"], place_name(id), int(b.get("seviye", 1)), (b["calisanlar"] as Array).size(), int(t["ihtiyac"]), int(float(b.get("memnun", 55))), price_label(str(b.get("fiyat", "normal"))), last]
	var ch: Array = []
	if int(b.get("acilis", 0)) > Game.day:
		ch.append(["(Tadilat sürüyor — yarın açılış)", Callable()])
	else:
		ch.append(["Tezgâha geç: vardiya çalış (2 saat)", func(): start_shift(id)])
	ch.append(["Toptancıya sipariş ver (%d ₺) — raf doluluğu %%%d" % [order_cost(b), int(stock_avg(b))], func(): main.hud.show_dialog(str(b["ad"]), order_now(id), [["Geri", func(): counter_menu(id)]])])
	ch.append(["Çalışan al (aday görüş)", func(): _dlg_hire(id)])
	ch.append(["Çalışanlarım (eğit / terfi)", func(): _dlg_staff(id)])
	ch.append(["Fiyat politikası", func(): _dlg_price(id)])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(str(b["ad"]), txt, ch)

func _dlg_hire(id: String) -> void :
	var ch: Array = []
	var c: Array = candidates(id)
	for k in c.size():
		var p: Dictionary = c[k]
		var kk: = k
		ch.append(["%s — %s, beceri %.1f, %d ₺/gün" % [p["ad"], ROLES[str(p["rol"])]["ad"], p["beceri"], p["maas"]], func(): main.hud.show_dialog("İşe alım", hire(id, kk), [["Geri", func(): counter_menu(id)]])])
	ch.append(["Geri", func(): counter_menu(id)])
	main.hud.show_dialog("Bugünün adayları", "İş ilanına başvuranlar. Yeni adaylar her gün gelir." if not c.is_empty() else "Bugün başka aday yok, yarın tekrar bak.", ch)

func _dlg_staff(id: String) -> void :
	var b: = get_b(id)
	var cs: Array = b["calisanlar"]
	var ch: Array = []
	for k in cs.size():
		var p: Dictionary = cs[k]
		var kk: = k
		ch.append(["%s — %s, beceri %.1f, moral %d" % [p["ad"], ROLES[str(p["rol"])]["ad"], p["beceri"], int(float(p["moral"]))], func(): _dlg_person(id, kk)])
	ch.append(["Geri", func(): counter_menu(id)])
	main.hud.show_dialog("Çalışanlar", "Çıraklar ustanın yanında ve senin vardiyalarında daha hızlı öğrenir. Beceri 2.5 olan çırak kalfa, 4.0 olan kalfa usta olabilir." if not cs.is_empty() else "Henüz çalışan yok.", ch)

func _dlg_person(id: String, k: int) -> void :
	var b: = get_b(id)
	var p: Dictionary = b["calisanlar"][k]
	var back: = func(): _dlg_staff(id)
	main.hud.show_dialog(str(p["ad"]), "%s · beceri %.1f/5 · moral %d/100 · maaş %d ₺/gün" % [ROLES[str(p["rol"])]["ad"], p["beceri"], int(float(p["moral"])), p["maas"]], [
		["Kursa gönder (300 ₺, +0.5 beceri)", func(): main.hud.show_dialog(str(p["ad"]), train(id, k), [["Geri", back]])], 
		["Terfi ettir" + (" ✓" if can_promote(p) else " (henüz değil)"), func(): main.hud.show_dialog(str(p["ad"]), promote(id, k), [["Geri", back]])], 
		["İşten çıkar", func(): main.hud.show_dialog("Çalışan", fire(id, k), [["Geri", back]])], 
		["Geri", back]])

func _dlg_price(id: String) -> void :
	var ch: Array = []
	for p in ["ucuz", "normal", "pahali"]:
		var pp: String = p
		ch.append([price_label(pp), func():
			set_price(id, pp)
			counter_menu(id)])
	main.hud.show_dialog("Fiyat politikası", "Ucuz: daha çok müşteri ve memnuniyet, ama kâr payı düşer. Pahalı: kâr payı artar, müşteri azalır.", ch)

func start_shift(id: String) -> void :
	var b: = get_b(id)
	if int(b.get("vardiya_gun", -1)) == Game.day and int(b.get("vardiya_n", 0)) >= 2:
		main.hud.show_dialog(str(b["ad"]), "Bugün iki vardiya çalıştın, yeter. Yarın yine gel.", [])
		return
	if Game.day_time < OPEN_H or Game.day_time >= CLOSE_H - 1.0:
		main.hud.show_dialog(str(b["ad"]), "Mesai 08:00–22:00 arası. Şimdi müşteri gelmez.", [])
		return
	_sh = {"id": id, "i": 0, "n": 5, "ok": 0, "ciro": 0, "rng": RandomNumberGenerator.new()}
	(_sh["rng"] as RandomNumberGenerator).seed = hash(id + str(Game.day) + str(Game.day_time))
	_next_customer()

func _next_customer() -> void :
	var id: String = _sh["id"]
	var b: = get_b(id)
	var sc: Dictionary = SHIFT[str(b["tur"])]
	var rng: RandomNumberGenerator = _sh["rng"]
	if int(_sh["i"]) >= int(_sh["n"]):
		_end_shift()
		return
	_sh["i"] = int(_sh["i"]) + 1
	var it: Array = sc["urun"][rng.randi() % (sc["urun"] as Array).size()]
	var reyon: Array = sc["reyon"]
	var right: int = it[1]
	var opts: Array = [right]
	while opts.size() < 3:
		var r: = rng.randi() % reyon.size()
		if not opts.has(r):
			opts.append(r)
	opts.shuffle()
	var ec: = str(b["tur"]) == "eticaret"
	var q: String = ("Sipariş #%d: %s — hangi raftan alınacak?" % [rng.randi_range(1000, 9999), it[0]]) if ec else ["%s var mı?" % it[0], "%s arıyorum, nerede?" % it[0], "Bana bir %s lazım." % it[0]][rng.randi() % 3]
	var ch: Array = []
	for r in opts:
		var rr: int = r
		ch.append([str(reyon[rr]) + (" reyonu" if not ec else ""), func(): _answer(rr == right, str(it[0]))])
	main.hud.show_dialog("%s · müşteri %d/%d" % [b["ad"], _sh["i"], _sh["n"]], ("Ekranda yeni sipariş: %s" % q) if ec else ("Müşteri: \"%s\"" % q), ch)

func _answer(ok: bool, item: String) -> void :
	var id: String = _sh["id"]
	var b: = get_b(id)
	var sc: Dictionary = SHIFT[str(b["tur"])]
	var rng: RandomNumberGenerator = _sh["rng"]
	if not ok:
		Sfx.play("click", -10.0, 0.7)
		main.hud.show_dialog(str(b["ad"]), "Yanlış yere yönlendirdin. Müşteri bulamadı, söylenerek çıktı." if str(b["tur"]) != "eticaret" else "Yanlış ürün paketlendi; sipariş iade geldi.", [["Sıradaki", _next_customer]])
		return
	var pf: float = {"ucuz": 0.88, "normal": 1.0, "pahali": 1.15}.get(str(b.get("fiyat", "normal")), 1.0)
	var amt: = int(rng.randi_range(int(sc["fiyat"][0]), int(sc["fiyat"][1])) * pf)
	_sh["ok"] = int(_sh["ok"]) + 1
	_sh["ciro"] = int(_sh["ciro"]) + amt
	Sfx.play("cash", -8.0, 1.0)
	var extra: Array = sc["urun"][rng.randi() % (sc["urun"] as Array).size()]
	if str(extra[0]) == item:
		extra = sc["urun"][(sc["urun"] as Array).find(extra) ^ 1]
	var ex_amt: = int(amt * rng.randf_range(0.3, 0.6))
	main.hud.show_dialog(str(b["ad"]), "Satış tamam: %s, %d ₺." % [item, amt], [
		["Yanında %s da öner (ek satış)" % extra[0], func():
			if rng.randf() < 0.5 + 0.1 * float(b.get("memnun", 55)) / 100.0:
				_sh["ciro"] = int(_sh["ciro"]) + ex_amt
				main.hud.show_dialog(str(b["ad"]), "\"Olur, onu da alayım.\" +%d ₺" % ex_amt, [["Sıradaki", _next_customer]])
			else:
				main.hud.show_dialog(str(b["ad"]), "\"Yok, sağ ol. Bu kadarı yeter.\"", [["Sıradaki", _next_customer]])], 
		["Teşekkür et, sıradaki", _next_customer]])

func _end_shift() -> void :
	var id: String = _sh["id"]
	var b: = get_b(id)
	if int(b.get("vardiya_gun", -1)) != Game.day:
		b["vardiya_gun"] = Game.day
		b["vardiya_n"] = 0
	b["vardiya_n"] = int(b["vardiya_n"]) + 1
	b["vardiya_n_dun"] = int(b.get("vardiya_n_dun", 0)) + 1
	b["ek_ciro"] = int(b.get("ek_ciro", 0)) + int(_sh["ciro"])
	b["vardiya_puan"] = int(b.get("vardiya_puan", 0)) + int(_sh["ok"])
	for c in b["calisanlar"]:
		c["moral"] = minf(100.0, float(c["moral"]) + 3.0)
	Game.day_time = minf(Game.day_time + 2.0, 23.9)
	var stf: = (b["calisanlar"] as Array).size()
	main.hud.show_dialog(str(b["ad"]), "Vardiya bitti. %d/%d müşteriyi memnun ettin, kasaya %d ₺ girdi (gün sonu hesabına eklenir).%s" % [
		_sh["ok"], _sh["n"], _sh["ciro"], ("\nÇalışanların seni izledi; yarın daha çok şey bilecekler." if stf > 0 else "")], [])
	_sh = {}


func _build(id: String) -> void :
	_unbuild(id)
	var s: = slot(id)
	var b: = get_b(id)
	if s.is_empty() or b.is_empty():
		return
	var rootn: = Node3D.new()
	rootn.name = "Isletme_" + id
	main.add_child(rootn)
	var rw: = WorldBuilder.new(rootn)
	var o: Vector3 = s["o"]
	var facing: float = s["facing"]
	ShopInteriors._floor_y = 0.06
	BusinessDecor.level = int(b.get("seviye", 1))
	BusinessDecor.camera = bool(b.get("kamera", false))
	if facing < 0.0:
		rw.begin_flip(Vector2(o.x, o.z))

	rw.label(str(b["ad"]), o + Vector3(0, ShopInteriors.H - 0.4, - ShopInteriors.HD + 0.02), 46, Color(0.15, 0.12, 0.1), 0.0, 2)
	if facing < 0.0:
		rw.end_flip()
	ShopInteriors.exterior_dress(rw, float(s["x0"]), float(s["x1"]), float(s["zf"]), facing, str(b["ad"]), TYPES[str(b["tur"])]["col"])
	rw.finalize()
	var poster: Node3D = s.get("poster")
	if is_instance_valid(poster):
		poster.visible = false
	IsletmeSim.hazirla(b)
	canli.kur(id, rootn)
	var cp: = canli.kasa_noktasi(id)
	var ia: = Interactable.create(main, cp, 1.4, "%s — yönet / çalış" % str(b["ad"]), "isletme_tezgah", id)
	_vis[id] = {"root": rootn, "staff": [], "cust": [], "ia": ia}

func _unbuild(id: String) -> void :
	if canli != null:
		canli.sok(id)
	if not _vis.has(id):
		var s0: = slot(id)
		if not s0.is_empty() and is_instance_valid(s0.get("poster")):
			(s0["poster"] as Node3D).visible = true
		return
	var v: Dictionary = _vis[id]
	for n in (v["staff"] as Array) + (v["cust"] as Array):
		if is_instance_valid(n):
			n.queue_free()
	if is_instance_valid(v["ia"]):
		(v["ia"] as Node).queue_free()
	if is_instance_valid(v["root"]):
		(v["root"] as Node).queue_free()
	_vis.erase(id)
	var s: = slot(id)
	if not s.is_empty() and is_instance_valid(s.get("poster")):
		(s["poster"] as Node3D).visible = true

func _local(s: Dictionary, p: Vector3) -> Vector3:
	var f: float = s["facing"]
	return (s["o"] as Vector3) + Vector3(p.x * f, p.y, p.z * f)

const STAFF_SPOTS: = [[0.0, -3.0, 0.0], [-1.6, -3.0, 0.0], [3.2, 0.4, -1.57], [-3.0, 2.2, 1.57], [1.2, 2.6, 3.14]]
const CUST_SPOTS: = [[-2.2, 0.6, -1.57], [2.0, 1.6, 1.0], [-0.6, 2.8, 0.5]]

func _spawn_staff(id: String) -> void :
	if not _vis.has(id) or canli != null:
		return
	var v: Dictionary = _vis[id]
	var s: = slot(id)
	var b: = get_b(id)
	for n in v["staff"]:
		if is_instance_valid(n):
			n.queue_free()
	v["staff"] = []
	var cs: Array = b.get("calisanlar", [])
	for k in mini(cs.size(), STAFF_SPOTS.size()):
		var c: Dictionary = cs[k]
		var sp: Array = STAFF_SPOTS[k]
		var look: = StreetShops._keeper_look(str(b["tur"]) if str(b["tur"]) != "eticaret" else "genel", int(c.get("seed", k)))
		look["gender"] = "f" if bool(c.get("f", false)) else "m"
		if bool(c.get("f", false)):
			look["hair"] = "long"
			look["beard"] = false
			look["stubble"] = false
		look["apron"] = str(b["tur"]) in ["supermarket", "petshop", "yedekparca"]
		look["top"] = TYPES[str(b["tur"])]["col"]
		var p: = IndoorPerson.new()
		p.setup("isl_%s_%d" % [id, k], str(c["ad"]), look, {"main": {"pos": _local(s, Vector3(sp[0], 0.06, sp[1])), "yaw": float(sp[2]) + (0.0 if float(s["facing"]) > 0.0 else PI), "pose": ""}}, 
			[[0.0, "away"], [OPEN_H, "main"], [CLOSE_H, "away"]])
		p.player = main.player
		p.mumbles = {"cirak": ["Usta, bunu nereye koyayım?", "Rafları diziyorum.", "Hoş geldiniz!"], "kalfa": ["Buyurun, yardımcı olayım.", "Stoktan bakıp geliyorum.", "Hoş geldiniz."], 
			"usta": ["Bu işin inceliği var.", "Çırağa bir şey göstereyim.", "Hoş geldiniz, ne lazım?"]}.get(str(c["rol"]), ["Hoş geldiniz."])
		main.add_child(p)
		(v["staff"] as Array).append(p)
	_hour_update(id)

func _hour_update(id: String) -> void :
	if not _vis.has(id) or canli != null:
		return
	var v: Dictionary = _vis[id]
	var open: = is_open_now(id)
	for p in v["staff"]:
		if is_instance_valid(p):
			p.update_schedule(Game.day_time if open else 0.0, true)

	var b: = get_b(id)
	var want: = 0
	if open:
		want = clampi(int(float(b.get("memnun", 55)) / 30.0) + (1 if Game.day_time > 17.0 else 0), 0, CUST_SPOTS.size())
	var cust: Array = v["cust"]
	while cust.size() > want:
		var n = cust.pop_back()
		if is_instance_valid(n):
			n.queue_free()
	var s: = slot(id)
	while cust.size() < want:
		var k: = cust.size()
		var sp: Array = CUST_SPOTS[k]
		var p: = IndoorPerson.new()
		p.setup("isl_m_%s_%d" % [id, k], "Müşteri", StreetShops._keeper_look("genel", randi() % 50), {"main": {"pos": _local(s, Vector3(sp[0], 0.06, sp[1])), "yaw": float(sp[2]) + (0.0 if float(s["facing"]) > 0.0 else PI), "pose": ""}}, [[0.0, "main"]])
		p.player = main.player
		p.mumbles = ["Fiyatlar fena değil.", "Bunu da alayım.", "Burası yeni açılmış, güzel olmuş."]
		main.add_child(p)
		p.update_schedule(0.0, true)
		cust.append(p)

func _refresh_prompt(id: String) -> void :
	var ia: Interactable = _front_ia.get(id)
	if not is_instance_valid(ia):
		return
	var b: = get_b(id)
	var s: = slot(id)
	if b.is_empty():
		ia.prompt = "%s dükkân — incele (%d ₺)" % [StreetShops.pretty(str(s.get("title", "Boş"))), shop_price(id)]
		ia.enabled = true
	elif int(b.get("acilis", 0)) > Game.day:
		ia.prompt = "%s — tadilatta" % str(b["ad"])
		ia.enabled = true
	else:
		ia.prompt = "İşletmen: %s — kepengi aç" % str(b["ad"])
		ia.enabled = not is_open_now(id)


func _yakala(hedef: int) -> void :
	var son: = int(Game.flags.get("isl_son_saat", hedef))
	if hedef <= son:
		return
	son = maxi(son, hedef - 48)
	var simdi: = Game.day * 24 + int(Game.day_time)
	for hh in range(son + 1, hedef + 1):
		var dd: = hh / 24
		var h: = hh % 24
		for id in all().keys():
			var b: Dictionary = all()[id]
			var cn: = hh == simdi and canli.aktif_mi(id)
			var bek: = IsletmeSim.saat(self, id, b, h, cn, dd)
			if cn and not bek.is_empty():
				canli.musteri_ekle(id, bek.size())
	Game.flags["isl_son_saat"] = hedef

var _last_h: = -1
func _process(delta: float) -> void :
	if main == null or slots.is_empty():
		return
	_t -= delta
	for id in _force_open.keys():
		_force_open[id] = float(_force_open[id]) - delta
		if float(_force_open[id]) <= 0.0:
			_force_open.erase(id)
	var pp: Vector3 = main.player.global_position
	for s in slots:
		var id: String = s["id"]
		var body: Node3D = s["shutter"]
		if not is_instance_valid(body):
			continue
		var want: = 1.0
		if all().has(id):
			if is_open_now(id) or _force_open.has(id):
				want = 0.0
			if (s["room"] as Rect2).has_point(Vector2(pp.x, pp.z)):
				want = 0.0
		var f: float = float(s.get("sf", 1.0))
		if absf(f - want) > 0.001:
			f = move_toward(f, want, delta / 3.2)
			s["sf"] = f
			ShopInteriors.set_shutter(body, f)
	if _t <= 0.0:
		_t = 1.0
		var h: = int(Game.day_time)
		_yakala(Game.day * 24 + h)
		for id in _vis:
			if h != _last_h:
				canli.urunleri_guncelle(id)
		for id in _front_ia:
			_refresh_prompt(id)
		_last_h = h
