extends RefCounted
class_name StreetShops
## v0.26: Apartmanların altındaki dekor dükkânlar faaliyette.
## Dünya kurulurken her vitrin kendini world.street_shops listesine yazar ({"title", "pos"});
## burada tabeladaki isme göre dükkân türü bulunur, kapının önüne etkileşim konur.

var main: Node

const OPEN_H: = 8.0
const CLOSE_H: = 22.0   # v0.60.1: esnaf 08–22

func setup(m: Node) -> void :
	main = m
	var list: Array = main.world.get("street_shops") if main.world.get("street_shops") != null else []
	for s in list:
		var title: String = s["title"]
		s["kind"] = kind_of(title)
		if s.get("walkin", false) and str(s["kind"]) == "dovus":
			# v0.78.1: dövüş salonunda satıcı yok — ringde antrenör, torbalar, koşu bandı, ekipman rafı (DovusSalonu)
			DovusSalonu.setup(main, s, self)
			continue
		if s.get("walkin", false):
			# v0.27.6: bağımsız dükkân — kapı açık, dışarıda etkileşim yok; içeri yürüyüp tezgâhta esnafla konuşulur
			var lbl: = "Esnaf: %s" % _keeper_name(s) if str(s["kind"]) != "yikama" else "Oto yıkama: %s" % _keeper_name(s)
			Interactable.create(main, (s["counter"] as Vector3) + Vector3(0, 1.0, 0), 1.4, lbl, "street_shop", s)
			var pw: = IndoorPerson.new()
			pw.setup("esnaf_%d" % list.find(s), _keeper_name(s), _keeper_look(str(s["kind"]), list.find(s), str(s["title"])), {"main": {"pos": s["keeper"], "yaw": float(s.get("keeper_yaw", 0.0)), "pose": ""}}, _keeper_sched(str(s["kind"])))
			pw.player = main.player
			pw.mumbles = ["Hoş geldiniz, buyurun.", "Bakmak serbest abi.", "Bugün mallar taze.", "Kasaya buyurun."] if str(s["kind"]) != "yikama" else ["Arabayı içeri çek abi.", "Köpüklü yıkama, cila dahil.", "Jantlar da parlıyor."]
			main.add_child(pw)
			pw.update_schedule(Game.day_time, true)
			_keepers.append(pw)
			continue
		# v0.27.1: dışarıda yalnızca kapı; alışveriş içeride, tezgâhtaki esnafla
		Interactable.create(main, (s["pos"] as Vector3) + Vector3(0, 1.0, 0), 1.3, "%s — içeri gir" % pretty(title), "street_shop_door", s)
		if s.has("inside"):
			Interactable.create(main, (s["exit"] as Vector3) + Vector3(0, 1.0, 0), 1.0, "Dışarı çık", "street_shop_exit", s)
			Interactable.create(main, (s["counter"] as Vector3) + Vector3(0, 1.0, 0), 1.2, "Tezgâh: %s" % _keeper_name(s), "street_shop", s)
			var p: = IndoorPerson.new()
			p.setup("esnaf_%d" % list.find(s), _keeper_name(s), _keeper_look(str(s["kind"]), list.find(s), str(s["title"])), {"main": {"pos": s["keeper"], "yaw": 0.0, "pose": ""}}, _keeper_sched(str(s["kind"])))
			p.player = main.player
			p.mumbles = ["Hoş geldiniz, buyurun.", "Bakmak serbest abi.", "Bugün mallar taze.", "Kasaya buyurun."]
			main.add_child(p)
			p.update_schedule(Game.day_time, true)
			_keepers.append(p)

## v0.60.1: esnaf 08:00'de dükkânı açar, 22:00'de kapatıp eve gider (nöbetçi eczane hariç)
var _keepers: Array = []
static func _keeper_sched(kind: String) -> Array:
	if kind == "eczane":
		return [[0.0, "main"]]
	var hh: = hours(kind)
	return [[0.0, "away"], [float(hh[0]), "main"], [float(hh[1]), "away"]]

## v0.28.1: kepenkler — kapanışta iner, açılışta kalkar (içeride oyuncu varken beklenir)
var _shut_t: = 0.0
var _ks_t: = 0.0
func tick(delta: float) -> void:
	_shut_t -= delta
	_ks_t -= delta
	if _ks_t <= 0.0:
		_ks_t = 1.0
		for kp in _keepers:
			if is_instance_valid(kp):
				(kp as IndoorPerson).update_schedule(Game.day_time)
	var list: Array = main.world.get("street_shops") if main.world.get("street_shops") != null else []
	var pp: Vector3 = main.player.global_position
	for s in list:
		if not s.has("shutter"):
			continue
		var body: Node3D = s["shutter"]
		if not is_instance_valid(body):
			continue
		var want: = 0.0 if _open(str(s.get("kind", "genel"))) else 1.0
		var inside: bool = (s["room"] as Rect2).has_point(Vector2(pp.x, pp.z))
		if want > 0.5 and inside:
			want = 0.0
		var f: float = float(s.get("sf", want if not s.has("sf_init") else 0.0))
		if not s.has("sf_init"):
			s["sf_init"] = true
			f = want   # ilk karede saate göre anında
		if absf(f - want) < 0.001:
			s["sf"] = want
			continue
		var near: bool = body.global_position.distance_to(pp) < 25.0
		if near and not s.get("sf_snd", false):
			s["sf_snd"] = true
			Sfx.play("skid", -14.0, 0.42)
		f = move_toward(f, want, delta / 3.2)
		if absf(f - want) < 0.001:
			s["sf_snd"] = false
			if near and want > 0.5:
				Sfx.play("impact", -12.0, 0.6)
		s["sf"] = f
		ShopInteriors.set_shutter(body, f)

static func _keeper_name(s: Dictionary) -> String:
	if str(s["title"]).to_upper().contains("PİDE"):
		return "Bafra Pidesi Rana"   # v0.78.0
	if str(s.get("kind", "")) in ["spor", "dovus"]:
		return "Hoca Kaan" if s.get("kind") == "spor" else "Antrenör Cüneyt"
	var t: = pretty(str(s["title"]))
	var parts: = t.split(" ")
	if parts.size() >= 2 and not parts[1].is_valid_int() and str(s.get("kind", "")) in ["pastane", "eczane", "cicek", "kirtasiye"]:
		return parts[1] + " Hanım"
	if parts.size() >= 2 and not parts[1].is_valid_int():
		return parts[1] + " Usta" if str(s.get("kind", "")) in ["yemek", "berber", "terzi", "yikama"] else parts[1] + (" Hanım" if parts[1].ends_with("a") or parts[1] in ["Nur", "Gül", "Melek"] else " Bey")
	return {"bufe": "Büfeci Cengiz", "eczane": "Eczacı Selin Hanım", "kafe": "Kafeci Emre", "pastane": "Pastacı Nesrin", "manav": "Manav Kemal", "cicek": "Çiçekçi Aylin",
		"kirtasiye": "Kırtasiyeci Ayten", "yikama": "Yıkamacı Hüseyin", "spor": "Hoca Kaan", "emlak": "Emlakçı Murat", "kuyumcu": "Kuyumcu Levent", "yemek": "Usta"}.get(str(s.get("kind", "")), "Esnaf")

## v0.78.0: yemek dükkânının alt türü (tabeladan): köfte, börek, pide, döner
static func food_sub(title: String) -> String:
	var u: = title.to_upper()
	for pair in [["KÖFTE", "kofte"], ["BÖREK", "borek"], ["PİDE", "pide"], ["DÖNER", "doner"]]:
		if u.contains(pair[0]):
			return pair[1]
	return ""

static func _keeper_look(kind: String, i: int, title: String = "") -> Dictionary:
	var female: = kind in ["eczane", "pastane", "cicek", "kirtasiye"] or i % 5 == 3 or title.to_upper().contains("PİDE")
	var tops: = {"yemek": Color(0.95, 0.95, 0.95), "eczane": Color(0.97, 0.97, 0.97), "kuyumcu": Color(0.12, 0.12, 0.15), "spor": Color(0.15, 0.15, 0.18)}
	return {"gender": "f" if female else "m", "age": ["genc", "orta", "yasli"][i % 3], "style": "suit" if kind in ["kuyumcu", "emlak"] else ("coat" if kind == "eczane" else "shirt"),
		"top": tops.get(kind, Color.from_hsv(fmod(i * 0.17, 1.0), 0.4, 0.55)), "bottom": Color(0.15, 0.15, 0.18), "apron": kind in ["yemek", "manav", "pastane", "cicek"],
		"hair": "long" if female else ["short", "fade", "bald", "kasket"][i % 4], "hair_col": Color(0.12, 0.08, 0.05), "stubble": not female and i % 2 == 0,
		"beard": not female and i % 3 == 1, "build": 1.0 + (i % 3) * 0.08, "skin": People.SKINS[i % People.SKINS.size()]}

func door(s: Dictionary) -> void :
	var kind: String = s.get("kind", "genel")
	if not _open(kind):
		main.hud.show_notify("%s kapalı. %s" % [pretty(str(s["title"])), hours_text(kind)])
		return
	if not s.has("inside"):
		enter(s)
		return
	Sfx.play("door", -8.0, 1.2)
	main.player.teleport(s["inside"], PI)

func leave(s: Dictionary) -> void :
	Sfx.play("door", -8.0, 1.2)
	var out: Vector3 = s["pos"]
	var away: = 0.0 if out.z > 0.0 and false else 0.0
	main.player.teleport(out + Vector3(0, 0.1, 0), away)

static func pretty(t: String) -> String:
	var out: PackedStringArray = []
	for w in t.split(" ", false):
		var rest: String = w.substr(1).replace("İ", "i").replace("I", "ı").to_lower()
		out.append(w.substr(0, 1) + rest)
	return " ".join(out)

static func kind_of(t: String) -> String:
	var u: = t.to_upper()
	for pair in [["DÖVÜŞ", "dovus"], ["DÖNER", "yemek"], ["KÖFTE", "yemek"], ["PİDE", "yemek"], ["BÖREK", "yemek"], ["BÜFE", "bufe"], ["TEKEL", "bufe"],
			["BAKKAL", "bufe"], ["ECZANE", "eczane"], ["KAFE", "kafe"], ["KIRAATHANE", "kafe"], ["BERBER", "berber"], ["KUAFÖR", "berber"],
			["PASTANE", "pastane"], ["MANAV", "manav"], ["ÇİÇEK", "cicek"], ["KIRTASİYE", "kirtasiye"], ["YIKAMA", "yikama"],
			["SPOR", "spor"], ["EMLAK", "emlak"], ["NOTER", "emlak"], ["TERZİ", "terzi"], ["KUYUMCU", "kuyumcu"]]:
		if u.contains(pair[0]):
			return pair[1]
	return "genel"

func _open(kind: String) -> bool:
	if kind == "eczane":
		return true   # nöbetçi
	var hh: Array = hours(kind)
	var o: float = hh[0]
	var c: float = hh[1]
	if c > o:
		return Game.day_time >= o and Game.day_time < c
	return Game.day_time >= o or Game.day_time < c   # gece yarısını geçen

## v0.28.1: büfe/tekel/bakkal 07:00–02:00, diğerleri 08:00–23:00
static func hours(kind: String) -> Array:
	return [OPEN_H, CLOSE_H]

static func hours_text(kind: String) -> String:
	var hh: Array = hours(kind)
	return "Açılış %02d:00, kapanış %02d:00." % [int(hh[0]), int(hh[1])]

func enter(s: Dictionary) -> void :
	var kind: String = s.get("kind", "genel")
	var name: = pretty(str(s["title"]))
	if not _open(kind):
		main.hud.show_notify("%s kapalı. %s" % [name, hours_text(kind)])
		return
	match kind:
		"berber":
			main._shop_berber()
			return
		"emlak":
			if main.get("realestate") != null:
				main.realestate.agent_menu()
				return
		"terzi":
			if main.get("south") != null:
				main.south.shop_menu("terzi")
				return
	var text: = ""
	var ch: Array = []
	var back: = func(): enter(s)
	# v0.59.0: bütün ürünler resimli — listeden seçince fotoğraflı ürün sayfası açılır
	match kind:
		"yemek" when food_sub(str(s["title"])) == "kofte":
			# v0.78.0: köfteci yalnız köfte çeşitleri ve içecek
			text = "Hoş geldin! Köfteler mangalda, közde. Ekmek arası mı, porsiyon mu?"
			ch.append(_item("kofte_ekmek", s))
			ch.append(_meal("Izgara köfte porsiyon", 120, 55.0, 40.0, s, "Közlenmiş biber, domates ve pilavla. Köfteler ağızda dağıldı.", "m_izgara_kofte", "Altı köfte, pilav, köz biber ve domates. +55 can, +40 dayanıklılık"))
			ch.append(_meal("Kaşarlı köfte", 140, 60.0, 40.0, s, "Kaşar köftenin üstünde eridi; tabağı ekmekle sildin.", "m_kasarli_kofte", "Üstünde eriyen kaşarla dört köfte. +60 can, +40 dayanıklılık"))
			ch.append(_meal("İnegöl köfte", 130, 55.0, 45.0, s, "Parmak parmak İnegöl köftesi, sumaklı soğanla.", "m_inegol_kofte", "On parmak köfte, sumaklı soğan, domates. +55 can, +45 dayanıklılık"))
			for id in ["ayran", "kola", "su"]:
				ch.append(_item(id, s))
		"yemek" when food_sub(str(s["title"])) == "pide":
			# v0.78.1: pide salonu — pide çeşitleri, ayran, kola (modeller Blender'da)
			text = "Hoş geldin! Fırın taş fırın, pideler sıcak sıcak. Bafra pidemiz meşhurdur."
			for id in ["bafra_pidesi", "kiymali_pide", "kasarli_pide", "kusbasili_pide", "karisik_pide", "ayran", "kola"]:
				ch.append(_item(id, s))
		"yemek" when food_sub(str(s["title"])) == "borek":
			# v0.78.0: börekçi yalnız börek çeşitleri ve içecek
			text = "Börekler sabah fırından çıktı, daha sıcak. Hangisinden olsun?"
			for id in ["su_boregi", "kiymali_borek", "peynirli_borek", "ispanakli_borek", "ayran", "kola", "su"]:
				ch.append(_item(id, s))
		"yemek":
			text = "Buyur abi, ocak sıcak. Ne yersin?"
			ch.append(_meal("Porsiyon ye", 60, 50.0, 30.0, s, "", "m_porsiyon", "Pilav üstü, közlenmiş biber ve domatesle. +50 can, +30 dayanıklılık"))
			ch.append(_meal("Yarım porsiyon", 35, 25.0, 10.0, s, "", "m_yarim", "Az yiyene. +25 can, +10 dayanıklılık"))
			for id in ["durum", "lahmacun", "ayran", "kola", "su"]:
				ch.append(_item(id, s))
			ch.append(["Ustayla sohbet et (mahalle dedikodusu)", func(): _gossip(s), ProductArt.icon("m_sohbet")])
		"bufe":
			text = "Gece gündüz açığız. Ne lazım?"
			for id in ["tost", "simit", "ayran", "su", "kola", "enerji", "cips", "cikolata", "dondurma", "bira"]:
				ch.append(_item(id, s))
			ch.append(["Kazı kazan — 15 ₺", func(): _scratch(s), ProductArt.icon("m_kazi")])
			ch.append(["Gazete — 5 ₺", func(): _gazete(s), ProductArt.icon("m_gazete")])
		"eczane":
			text = "Geçmiş olsun. Yaralandıysan sargı bezi ya da ilk yardım çantası vereyim."
			for id in ["bandaj", "agri_kesici", "ilk_yardim", "vitamin", "kolonya"]:
				ch.append(_item(id, s))
			ch.append(_meal("Pansuman yaptır", 50, 40.0, 0.0, s, "Eczacı yaranı temizleyip sardı.", "m_pansuman", "Yaranı temizler, sarar. +40 can"))
			ch.append(_meal("Vitamin iğnesi", 80, 20.0, 60.0, s, "Kolun biraz sızladı ama dinçleştin.", "m_vitamin", "+20 can, +60 dayanıklılık"))
			ch.append(["Tansiyon ölçtür (ücretsiz)", func(): main.hud.show_product_dialog(pretty(str(s["title"])), "Tansiyon 12'ye 8, nabız %d. Can: %d/100, dayanıklılık: %d/100. %s" % [70 + randi() % 20, int(Game.health), int(Game.stamina), "Biraz dinlen evladım." if Game.health < 50 else "Turp gibisin maşallah."], ProductArt.photo("m_tansiyon"), [["Teşekkürler", func(): enter(s)]]), ProductArt.icon("m_tansiyon")])
		"kafe":
			text = "Hoş geldin. Çay mı, kahve mi?"
			ch.append(_meal("Çay", 10, 0.0, 35.0, s, "Tavşan kanı çay, ince belli bardakta.", "m_cay", "+35 dayanıklılık"))
			ch.append(_meal("Türk kahvesi", 30, 5.0, 70.0, s, "Bol köpüklü kahve; yanında lokum.", "m_kahve", "Yanında lokumla. +5 can, +70 dayanıklılık"))
			ch.append(_meal("Tost ve ayran", 45, 30.0, 30.0, s, "", "m_tost_ayran", "Kaşarlı tost, köpüklü ayran. +30 can, +30 dayanıklılık"))
			ch.append(_meal("Dilim pasta", 40, 15.0, 30.0, s, "Çikolatalı yaş pasta; çatalı bırakamadın.", "pasta", "+15 can, +30 dayanıklılık"))
			for id in ["kurabiye", "kola"]:
				ch.append(_item(id, s))
			ch.append(["Tavla oyna — 20 ₺ bahis", func(): _tavla(s, 20), ProductArt.icon("m_tavla")])
			ch.append(["Tavla oyna — 100 ₺ bahis", func(): _tavla(s, 100), ProductArt.icon("m_tavla")])
		"pastane":
			# v0.78.0: pastanede yalnız pastalar ve poğaçalar
			text = "Pastalar soğuk dolapta, poğaçalar fırından yeni çıktı."
			for id in ["pasta", "cikolatali_dilim", "cilekli_dilim", "pogaca", "zeytinli_pogaca", "kasarli_pogaca"]:
				ch.append(_item(id, s))
		"manav":
			text = "Meyveler taze, sabah halden geldi."
			for id in ["elma", "muz", "portakal", "meyve_sepeti"]:
				ch.append(_item(id, s))
			ch.append(_meal("Meyve tabağı ye", 25, 15.0, 25.0, s, "", "m_meyve_tabagi", "Dilim dilim mevsim meyvesi. +15 can, +25 dayanıklılık"))
		"cicek":
			text = "Birine götüreceksen buket yapayım." + ("\nHırtiye için mi? Kırmızı gülü çok sever." if Game.flags.get("sevgili", false) else "")
			for id in ["cicek", "buket", "saksi", "orkide"]:
				ch.append(_item(id, s))
		"kirtasiye":
			text = "Defter, kalem, gazete, piyango... Hepsi var. Çınaraltı İlkokulu'nun çocukları da buradan alır; çoğunun defteri kalemi eksik."
			for id in ["okul_defteri", "kursun_kalem", "not_defteri", "kalem_seti", "ajanda"]:
				ch.append(_item(id, s))
			if main.get("south") != null:
				ch.append(["Hayır gönder (okula, hastaneye)", func(): main.south.hayir_menu(name, func(): enter(s)), ProductArt.icon("m_hayir")])
			ch.append(["Gazete — 5 ₺", func(): _gazete(s), ProductArt.icon("m_gazete")])
			ch.append(["Piyango bileti — 20 ₺", func(): _piyango(s), ProductArt.icon("m_piyango")])
		"yikama":
			text = "Köpüklü yıkama, iç temizlik, cila. Araban nerede?"
			ch.append(["Arabanı yıkat — 60 ₺", func(): ProductArt.page(main.hud, pretty(str(s["title"])), "m_yikama", "Köpüklü yıkama + cila", 60, "Dış yıkama, jant temizliği ve cila.", func(): _wash(s), back), ProductArt.icon("m_yikama")])
			ch.append(["İç temizlik + parfüm — 90 ₺ (mahallede itibar)", func(): ProductArt.page(main.hud, pretty(str(s["title"])), "m_ic_temizlik", "İç temizlik + parfüm", 90, "Koltuklar, paspaslar, torpido. Mahallede itibar +1.", func():
				if not Game.owns_car:
					main.hud.show_notify("Araban yok.")
					return
				if Game.spend(90, "Oto yıkama iç temizlik"):
					Game.change_rep(1, 0)
					main.hud.show_notify("Arabanın içi mis gibi kokuyor."), back), ProductArt.icon("m_ic_temizlik")])
		"spor":
			# v0.78.0: Demir Spor Salonu düzeni — üyelik yok, aletler ücretsiz, hocadan dövüş dersi
			if main.get("gym") != null:
				main.gym.keeper_talk(_keeper_name(s), true)
				return
			text = "Aletler serbest, ücretsiz çalış."
		"kuyumcu":
			text = "Bilezik, kolye, yüzük... Hediyelik bir şey mi bakıyorsun?"
			for id in ["kolye", "bilezik", "yuzuk", "kol_saati", "ceyrek", "parfum"]:
				ch.append(_item(id, s))
			ch.append(["Eşya sat (koleksiyon, mücevher, döviz)", func(): _sell_menu(s), ProductArt.icon("m_sat")])
		_:
			text = "Hoş geldin, buyur."
			for id in ["simit", "ayran", "su", "kola", "cips", "cikolata"]:
				ch.append(_item(id, s))
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(name, text, ch)

func _item(id: String, s: Dictionary) -> Array:
	return ProductArt.item_line(main.hud, pretty(str(s["title"])), id, func(): enter(s))

func _meal(label: String, price: int, can: float, stam: float, s: Dictionary, msg: String = "", art: String = "", desc: String = "") -> Array:
	var eat: = func():
		if not Game.spend(price, pretty(str(s["title"]))):
			return
		Game.health = minf(100.0, Game.health + can)
		Game.stamina = minf(100.0, Game.stamina + stam)
		Game.stamina_changed.emit(Game.stamina)
		Game.day_time = minf(Game.day_time + 0.25, 23.95)
		main.hud.show_notify(msg if msg != "" else "Afiyet olsun!")
	if art == "":
		return ["%s — %d ₺" % [label, price], eat]
	return ProductArt.line(main.hud, pretty(str(s["title"])), art, label, price, desc, eat, func(): enter(s))

const HEADLINES: = [
	"Mahalle esnafı: \"Hırt Çay Ocağı'nın çayı yine en iyisi.\"",
	"Doğu Pisti hafta sonu yarışlarına kayıtlar sürüyor; giriş artık ana yoldan.",
	"Bulvar'da kepenkler erken iniyor; esnaf huzur istiyor.",
	"Demir Spor Salonu gençlere ücretsiz kapılarını açtı.",
	"Emlak piyasası hareketli: Kuzey Tepesi'nde konak fiyatları uçtu.",
	"Belediye Doğu Parkı'na yeni banklar koydu.",
]

func _gazete(s: Dictionary) -> void :
	if not Game.spend(5, "Gazete"):
		return
	main.hud.show_dialog("Günün Gazetesi", HEADLINES[(Game.day + randi()) % HEADLINES.size()], [["Katla", func(): enter(s)]])

func _piyango(s: Dictionary) -> void :
	if int(Game.flags.get("piyango_gun", -1)) == Game.day:
		main.hud.show_notify("Bugünlük bilet aldın. Yarın yine gel.")
		return
	if not Game.spend(20, "Piyango"):
		return
	Game.flags["piyango_gun"] = Game.day
	var r: = randf()
	if r < 0.03:
		Game.add_money(1000, "Piyango ikramiyesi")
		main.hud.show_dialog(pretty(str(s["title"])), "Vay be! Büyük ikramiye: 1000 ₺!", [])
	elif r < 0.2:
		Game.add_money(50, "Piyango amorti")
		main.hud.show_notify("Amorti çıktı: 50 ₺.")
	else:
		main.hud.show_notify("Boş çıktı. Yarın şansını yine dene.")

func _wash(s: Dictionary) -> void :
	if not Game.owns_car:
		main.hud.show_notify("Arabın yok ki yıkatasın.")
		return
	if int(Game.flags.get("yikama_gun", -1)) == Game.day:
		main.hud.show_notify("Araban bugün zaten yıkandı, pırıl pırıl.")
		return
	if not Game.spend(60, "Oto yıkama"):
		return
	Game.flags["yikama_gun"] = Game.day
	Game.day_time = minf(Game.day_time + 0.5, 23.95)
	main.hud.show_notify("Araban köpüklendi, cilalandı. Pırıl pırıl!")


# ------------------------------------------------------------------ v0.26 ek etkinlikler
const GOSSIP: = [
	"Usta: \"Müzayedede geçen hafta Kartal Rıfat bir halıya servet saydı, duydun mu?\"",
	"Usta: \"Şahin Motors'ta krediyle araba veriyorlarmış; gecikirsen arabayı çekerler ama.\"",
	"Usta: \"Tuncay'ın atölyesinde arabaya ne yazı istersen yazıyor, neon da var.\"",
	"Usta: \"Emniyet'te ruhsat bürosu açılmış; sicili temiz olana tabanca ruhsatı veriyorlar.\"",
	"Usta: \"Bulvar'daki kuyumcu antika eşyayı iyi fiyata alıyor.\"",
	"Usta: \"Gece yarısından sonra pistte yarışlar oluyormuş, bahisler havada uçuşuyor.\"",
]

func _gossip(s: Dictionary) -> void :
	main.hud.show_dialog(pretty(str(s["title"])), GOSSIP[(Game.day + int(Game.day_time * 3.0)) % GOSSIP.size()], [["Eyvallah", func(): enter(s)]])

func _scratch(s: Dictionary) -> void :
	if not Game.spend(15, "Kazı kazan"):
		return
	var r: = randf()
	if r < 0.02:
		Game.add_money(500, "Kazı kazan")
		main.hud.show_dialog("Kazı Kazan", "Üç tane altın yonca! 500 ₺ kazandın!", [["Bir daha", func(): _scratch(s)], ["Kapat", Callable()]])
	elif r < 0.25:
		Game.add_money(30, "Kazı kazan")
		main.hud.show_dialog("Kazı Kazan", "İki çiçek: 30 ₺. Paranı katladın!", [["Bir daha", func(): _scratch(s)], ["Kapat", Callable()]])
	else:
		main.hud.show_dialog("Kazı Kazan", "Kazıdın kazıdın... boş.", [["Bir daha", func(): _scratch(s)], ["Kapat", Callable()]])

func _tavla(s: Dictionary, bet: int) -> void :
	if Game.money < bet:
		main.hud.show_notify("Bahse yetecek paran yok.")
		return
	var you: = randi_range(1, 6) + randi_range(1, 6)
	var him: = randi_range(1, 6) + randi_range(1, 6)
	var win: = you + randi_range(0, 3) > him + randi_range(0, 3)
	var t: = "Zarlar: sen %d, rakip %d. " % [you, him]
	if win:
		Game.add_money(bet, "Tavla")
		t += "Mars ettin! +%d ₺" % bet
	else:
		Game.spend(bet, "Tavla")
		t += "Rakip kapıları kapattı. -%d ₺" % bet
	Game.day_time = minf(Game.day_time + 0.4, 23.95)
	main.hud.show_dialog("Tavla", t, [["Rövanş (%d ₺)" % bet, func(): _tavla(s, bet)], ["Kalk", func(): enter(s)]])

func _lesson(s: Dictionary, key: String, price: int, msg: String) -> void :
	if int(Game.flags.get("ders_" + key, -1)) == Game.day:
		main.hud.show_notify("Bugünkü dersi aldın. Yarın gel.")
		return
	if Game.stamina < 20.0:
		main.hud.show_notify("Nefesin kesik; önce biraz dinlen.")
		return
	if not Game.spend(price, "Spor dersi"):
		return
	Game.flags["ders_" + key] = Game.day
	Game.stamina = maxf(0.0, Game.stamina - 20.0)
	Game.stamina_changed.emit(Game.stamina)
	Game.day_time = minf(Game.day_time + 1.0, 23.95)
	var lvl: = int(Game.flags.get(key, 0))
	var extra: = ""
	if lvl < 5:
		var p: = int(Game.flags.get(key + "_xp", 0)) + 1
		if p >= 4:
			Game.flags[key] = lvl + 1
			Game.flags[key + "_xp"] = 0
			extra = "\n\nSEVİYE ATLADIN! %s %d/5." % ["Güç" if key == "guc" else "Kondisyon", lvl + 1]
		else:
			Game.flags[key + "_xp"] = p
			extra = "\n\n(%s antrenmanı %d/4)" % ["Güç" if key == "guc" else "Kondisyon", p]
	main.hud.show_dialog(pretty(str(s["title"])), msg + extra, [])

func _sell_menu(s: Dictionary) -> void :
	var ch: Array = []
	for id in Game.inventory.keys():
		if not Game.ITEMS.has(id):
			continue
		var it: Dictionary = Game.ITEMS[id]
		if not str(it["tur"]) in ["koleksiyon", "hediye", "doviz"]:
			continue
		var price: = int(float(it["fiyat"]) * (0.7 if str(it["tur"]) == "koleksiyon" else 0.5))
		var iid: String = id
		ch.append(["%s — %d ₺" % [it["ad"], price], func():
			Game.remove_item(iid, 1)
			Game.add_money(price, "Kuyumcuya satış: %s" % it["ad"])
			main.hud.show_notify("%s satıldı (+%d ₺)." % [it["ad"], price])
			_sell_menu(s)])
	ch.append(["Geri", func(): enter(s)])
	main.hud.show_dialog(pretty(str(s["title"])), "Koleksiyon eserini değerinin %70'ine, takı ve dövizi %50'sine alırım." if ch.size() > 1 else "Satacak bir eşyan yok.", ch)
