extends Node


signal money_changed(value: int)
signal reputation_changed(mahalle: int, sokak: int)
signal wanted_changed(level: int)
signal notify(text: String)
signal outfit_changed(outfit_id: String)
signal stamina_changed(value: float)

const SAVE_PATH: = "user://hirt_save.json"
const MAX_WANTED: = 5

var money: int = 220
var rep_mahalle: int = 0
var rep_sokak: int = 0
var wanted: int = 0
var stamina: float = 100.0
var health: float = 100.0
var inventory: Dictionary = {}
var equipped: String = ""
var zones: Dictionary = {}
var crew_ids: Array = []
signal inventory_changed
signal zones_changed



var hotbar: Array = ["", "", "", "", ""]
var hot_sel: int = -1
var held: String = ""
const HOT_TYPES: = ["silah", "ates", "tuketim"]

func hot_ok(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id]["tur"] in HOT_TYPES

func hot_assign(slot: int, id: String) -> void :
	if slot < 0 or slot >= hotbar.size() or (id != "" and not hot_ok(id)):
		return
	var cur_id: String = hotbar[hot_sel] if hot_sel >= 0 else ""
	for i in hotbar.size():
		if hotbar[i] == id:
			hotbar[i] = ""
	hotbar[slot] = id
	hot_sel = hotbar.find(cur_id) if cur_id != "" else -1
	_hot_apply()


func hot_auto(id: String) -> void :
	if not hot_ok(id) or hotbar.has(id):
		return
	var i: = hotbar.find("")
	if i >= 0:
		hotbar[i] = id
	elif str(ITEMS[id]["tur"]) in ["silah", "ates"]:

		for k in hotbar.size():
			if k != hot_sel and hotbar[k] != "" and ITEMS.has(hotbar[k]) and str(ITEMS[hotbar[k]]["tur"]) == "tuketim":
				hotbar[k] = id
				return


func hot_swap(a: int, b: int) -> void :
	if a < 0 or b < 0 or a >= hotbar.size() or b >= hotbar.size() or a == b:
		return
	var cur_id: String = hotbar[hot_sel] if hot_sel >= 0 else ""
	var t: String = hotbar[a]
	hotbar[a] = hotbar[b]
	hotbar[b] = t
	hot_sel = hotbar.find(cur_id) if cur_id != "" else -1
	_hot_apply()

func hot_select(slot: int) -> void :
	if slot < 0 or slot >= hotbar.size() or slot == hot_sel:
		hot_sel = -1
	else:
		hot_sel = slot
	_hot_apply()

func _hot_apply() -> void :
	var id: String = hotbar[hot_sel] if hot_sel >= 0 else ""
	if id != "" and not has_item(id):
		hotbar[hot_sel] = ""
		id = ""
	equipped = id if (id != "" and ITEMS[id]["tur"] in ["silah", "ates"]) else ""
	held = id if (id != "" and ITEMS[id]["tur"] == "tuketim") else ""
	inventory_changed.emit()


func hot_migrate() -> void :
	hotbar = ["", "", "", "", ""]
	for pass_tur in [["silah", "ates"], ["tuketim"]]:
		for id in inventory:
			if ITEMS.has(id) and ITEMS[id]["tur"] in pass_tur and int(inventory[id]) > 0:
				hot_auto(id)
	hot_sel = hotbar.find(equipped) if equipped != "" else -1
	held = ""


const ITEMS: = {
	"bicak": {"ad": "Çakı Bıçak", "tur": "silah", "fiyat": 150, "hasar": 38.0, "menzil": 1.45, "bekleme": 0.42, "olumcul": true, 
		"aciklama": "Kısa, sessiz. Fark edilmeden arkadan yaklaşınca tek hamlede indirir."}, 
	"sopa": {"ad": "Beyzbol Sopası", "tur": "silah", "fiyat": 100, "hasar": 40.0, "menzil": 1.95, "bekleme": 0.6, "olumcul": true, 
		"aciklama": "Uzun menzil, ağır darbe. Savur, ters savur, tepeden indir; basılı tutarak tam güç vur — rakibi sersemletir."}, 
	"musta": {"ad": "Muşta", "tur": "pasif", "fiyat": 80, "aciklama": "Yumrukların %60 daha sert vurur (ölümcül değil)."}, 
	"gecis_karti": {"ad": "Yokuşbaşı Geçiş Kartı", "tur": "gorev", "fiyat": 0, "aciklama": "Kapıdaki nöbetçiler içeri alır — silahını kuşanmamış ve ekipsizsen."}, 
	"defter": {"ad": "Necmi'nin Defteri", "tur": "gorev", "fiyat": 0, "aciklama": "Kimin kime borçlu olduğu, Çakalların nerede durduğu... Hepsi burada."}, 
	"simit": {"ad": "Simit", "tur": "tuketim", "fiyat": 10, "can": 12.0, "dayaniklilik": 30.0, "aciklama": "+12 can, +30 dayanıklılık"}, 
	"ayran": {"ad": "Ayran", "tur": "tuketim", "fiyat": 8, "can": 5.0, "dayaniklilik": 100.0, "aciklama": "Dayanıklılığı doldurur"}, 
	"bira": {"ad": "Bira", "tur": "tuketim", "fiyat": 90, "can": 0.0, "dayaniklilik": 15.0, "alkol": 0.15, "aciklama": "Soğuk bira. Keyif verir, fazlası başı döndürür."}, 
	"raki": {"ad": "Rakı (duble)", "tur": "tuketim", "fiyat": 160, "can": 0.0, "dayaniklilik": 10.0, "alkol": 0.3, "aciklama": "Buzlu, sulu duble rakı."}, 
	"viski": {"ad": "Viski", "tur": "tuketim", "fiyat": 280, "can": 0.0, "dayaniklilik": 10.0, "alkol": 0.35, "aciklama": "Buzlu viski."}, 
	"kokteyl": {"ad": "Kokteyl", "tur": "tuketim", "fiyat": 220, "can": 0.0, "dayaniklilik": 20.0, "alkol": 0.2, "aciklama": "Meyveli kokteyl."}, 
	"bandaj": {"ad": "Sargı Bezi", "tur": "tuketim", "fiyat": 40, "can": 45.0, "dayaniklilik": 0.0, "aciklama": "+45 can"}, 
	"cicek": {"ad": "Kırmızı Gül", "tur": "hediye", "fiyat": 30, "aciklama": "Bir dal gül. Birine hediye etmek için."}, 
	"cikolata": {"ad": "Fındıklı Çikolata", "tur": "hediye", "fiyat": 25, "aciklama": "Tatlı bir hediye."}, 

	"tabanca": {"ad": "Kırat 9 Tabanca", "tur": "ates", "fiyat": 1500, "hasar": 34.0, "sarjor": 12, "kalibre": "9mm", "atis": 0.2, 
		"dagilim": 1.1, "menzil": 70.0, "dolum": 1.35, "ses": "pistol", "otomatik": false, "sacma": 1, "geri": 0.035, "tepme": "recoil", 
		"aciklama": "12'lik şarjör. Dengeli, isabetli, hızlı doldurulur."}, 
	"altipatlar": {"ad": "Toros Altıpatlar", "tur": "ates", "fiyat": 2200, "hasar": 64.0, "sarjor": 6, "kalibre": "38", "atis": 0.55, 
		"dagilim": 0.6, "menzil": 85.0, "dolum": 2.3, "ses": "revolver", "otomatik": false, "sacma": 1, "geri": 0.085, "tepme": "recoil_big", 
		"aciklama": "6 fişek, çok sert vurur. Yavaş doldurulur, sert teper."}, 
	"pompali": {"ad": "Kartal Pompalı", "tur": "ates", "fiyat": 3200, "hasar": 15.0, "sarjor": 6, "kalibre": "12", "atis": 0.9, 
		"dagilim": 4.8, "menzil": 32.0, "dolum": 2.7, "ses": "shotgun", "otomatik": false, "sacma": 8, "geri": 0.13, "tepme": "recoil_shotgun", 
		"aciklama": "8 saçma. Yakında yıkıcı, uzakta etkisiz."}, 
	"tarama": {"ad": "Akrep Makineli", "tur": "ates", "fiyat": 5200, "hasar": 20.0, "sarjor": 30, "kalibre": "9mm", "atis": 0.085, 
		"dagilim": 2.4, "menzil": 55.0, "dolum": 2.0, "ses": "smg", "otomatik": true, "sacma": 1, "geri": 0.024, "tepme": "recoil_smg", 
		"aciklama": "Seri atış, 30'luk şarjör. Mermiyi çabuk bitirir, dağılır."}, 
	"piyade": {"ad": "Demir Kartal Piyade Tüfeği", "tur": "ates", "fiyat": 7800, "hasar": 28.0, "sarjor": 30, "kalibre": "556", "atis": 0.11, 
		"dagilim": 1.5, "menzil": 110.0, "dolum": 2.4, "ses": "smg", "otomatik": true, "sacma": 1, "geri": 0.032, "tepme": "recoil_smg", 
		"aciklama": "Uzun menzilli otomatik tüfek. Güçlü ve gürültülü, ağır taşınır."}, 
	"mpt55": {"ad": "MPT-55 Piyade Tüfeği", "tur": "ates", "fiyat": 11500, "hasar": 30.0, "sarjor": 30, "kalibre": "556", "atis": 0.085, 
		"dagilim": 1.2, "menzil": 125.0, "dolum": 2.3, "ses": "smg", "otomatik": true, "sacma": 1, "geri": 0.03, "tepme": "recoil_smg", 
		"aciklama": "Yerli modern tüfek. Hızlı, isabetli, 30'luk şarjör."}, 
	"bora": {"ad": "Bora Keskin Nişancı Tüfeği", "tur": "ates", "fiyat": 19500, "hasar": 140.0, "sarjor": 5, "kalibre": "338", "atis": 1.35, 
		"dagilim": 0.3, "menzil": 320.0, "dolum": 3.4, "ses": "shotgun", "otomatik": false, "sacma": 1, "geri": 0.12, "tepme": "recoil_shotgun", 
		"durbun": true, "aciklama": "Dürbünlü ağır tüfek. Nişan alınca yakınlaştırır, tek atışta durdurur."}, 
	"mermi_338": {"ad": ".338 Mermi (10'luk kutu)", "tur": "mermi", "kalibre": "338", "adet": 10, "fiyat": 550, "aciklama": "Bora için."}, 
	"mermi_556": {"ad": "5.56 Mermi (30'luk kutu)", "tur": "mermi", "kalibre": "556", "adet": 30, "fiyat": 260, "aciklama": "Piyade tüfeği için."}, 
	"mermi_9": {"ad": "9 mm Mermi (30'luk kutu)", "tur": "mermi", "kalibre": "9mm", "adet": 30, "fiyat": 150, "aciklama": "Tabanca ve makineli için."}, 
	"mermi_38": {"ad": ".38 Fişek (18'lik kutu)", "tur": "mermi", "kalibre": "38", "adet": 18, "fiyat": 180, "aciklama": "Altıpatlar için."}, 
	"fisek_12": {"ad": "12 Kalibre Fişek (12'lik kutu)", "tur": "mermi", "kalibre": "12", "adet": 12, "fiyat": 200, "aciklama": "Pompalı için."}, 

	"ekmek": {"ad": "Taze Ekmek", "tur": "tuketim", "fiyat": 6, "can": 6.0, "dayaniklilik": 20.0, "aciklama": "+6 can, +20 dayanıklılık. Fırından sıcak."}, 
	"pogaca": {"ad": "Peynirli Poğaça", "tur": "tuketim", "fiyat": 12, "can": 15.0, "dayaniklilik": 25.0, "aciklama": "+15 can, +25 dayanıklılık"}, 
	"elma": {"ad": "Amasya Elması", "tur": "tuketim", "fiyat": 4, "can": 6.0, "dayaniklilik": 12.0, "aciklama": "+6 can, +12 dayanıklılık. Pazardan."}, 

	"kofte_ekmek": {"ad": "Köfte Ekmek", "tur": "tuketim", "fiyat": 60, "can": 45.0, "dayaniklilik": 50.0, "aciklama": "+45 can, +50 dayanıklılık. Yarım ekmek arası ızgara köfte, domates, biber, soğan."}, 
	"su_boregi": {"ad": "Su Böreği", "tur": "tuketim", "fiyat": 40, "can": 30.0, "dayaniklilik": 35.0, "aciklama": "+30 can, +35 dayanıklılık. Kat kat haşlanmış yufka, beyaz peynir, maydanoz."}, 
	"kiymali_borek": {"ad": "Kıymalı Kol Böreği", "tur": "tuketim", "fiyat": 45, "can": 35.0, "dayaniklilik": 35.0, "aciklama": "+35 can, +35 dayanıklılık. Susamlı, çörek otlu, kıymalı."}, 
	"peynirli_borek": {"ad": "Peynirli Muska Böreği", "tur": "tuketim", "fiyat": 35, "can": 25.0, "dayaniklilik": 30.0, "aciklama": "+25 can, +30 dayanıklılık. Üç muska, beyaz peynirli."}, 
	"ispanakli_borek": {"ad": "Ispanaklı Börek", "tur": "tuketim", "fiyat": 40, "can": 30.0, "dayaniklilik": 35.0, "aciklama": "+30 can, +35 dayanıklılık. Ispanaklı, peynirli tepsi böreği."}, 
	"cikolatali_dilim": {"ad": "Çikolatalı Dilim Pasta", "tur": "tuketim", "fiyat": 45, "can": 15.0, "dayaniklilik": 35.0, "aciklama": "+15 can, +35 dayanıklılık. Kakaolu pandispanya, krema, vişne."}, 
	"cilekli_dilim": {"ad": "Çilekli Dilim Pasta", "tur": "tuketim", "fiyat": 45, "can": 15.0, "dayaniklilik": 35.0, "aciklama": "+15 can, +35 dayanıklılık. Taze çilekli, kremalı."}, 
	"zeytinli_pogaca": {"ad": "Zeytinli Poğaça", "tur": "tuketim", "fiyat": 12, "can": 15.0, "dayaniklilik": 25.0, "aciklama": "+15 can, +25 dayanıklılık. Siyah zeytinli."}, 
	"kasarli_pogaca": {"ad": "Kaşarlı Poğaça", "tur": "tuketim", "fiyat": 14, "can": 17.0, "dayaniklilik": 25.0, "aciklama": "+17 can, +25 dayanıklılık. Üstü eriyen kaşarlı."}, 

	"bafra_pidesi": {"ad": "Bafra Pidesi", "tur": "tuketim", "fiyat": 120, "can": 55.0, "dayaniklilik": 50.0, "aciklama": "+55 can, +50 dayanıklılık. İnce uzun, kapalı, kıymalı; üstü tereyağlı, dilimli."}, 
	"kiymali_pide": {"ad": "Kıymalı Pide", "tur": "tuketim", "fiyat": 110, "can": 50.0, "dayaniklilik": 45.0, "aciklama": "+50 can, +45 dayanıklılık. Kıyma, domates, biber."}, 
	"kasarli_pide": {"ad": "Kaşarlı Pide", "tur": "tuketim", "fiyat": 100, "can": 45.0, "dayaniklilik": 45.0, "aciklama": "+45 can, +45 dayanıklılık. Eriyen kaşar, ortası yumurtalı."}, 
	"kusbasili_pide": {"ad": "Kuşbaşılı Pide", "tur": "tuketim", "fiyat": 140, "can": 60.0, "dayaniklilik": 50.0, "aciklama": "+60 can, +50 dayanıklılık. Kuşbaşı et, biber, domates."}, 
	"karisik_pide": {"ad": "Karışık Pide", "tur": "tuketim", "fiyat": 135, "can": 58.0, "dayaniklilik": 50.0, "aciklama": "+58 can, +50 dayanıklılık. Kaşar, sucuk, kıyma, yumurta."}, 
	"boks_eldiveni": {"ad": "Boks Eldiveni", "tur": "pasif", "fiyat": 250, "aciklama": "Ellerine birebir oturur. Takılıyken torba ve ring idmanında isabet bölgesi geniş; sokakta yumruk %20 hafif vurur. Envanterden tak/çıkar."}, 
	"el_sargisi": {"ad": "El Sargısı", "tur": "pasif", "fiyat": 60, "aciklama": "Bilek ve boğumları sarar: yumruklar %10 daha sert. Envanterden tak/çıkar."}, 
	"durum": {"ad": "Döner Dürüm", "tur": "tuketim", "fiyat": 45, "can": 40.0, "dayaniklilik": 50.0, "aciklama": "+40 can, +50 dayanıklılık. Halil usta acılı sarar."}, 
	"enerji": {"ad": "Enerji İçeceği", "tur": "tuketim", "fiyat": 20, "can": 0.0, "dayaniklilik": 100.0, "aciklama": "Dayanıklılığı anında doldurur."}, 
	"agri_kesici": {"ad": "Ağrı Kesici", "tur": "tuketim", "fiyat": 35, "can": 30.0, "dayaniklilik": 10.0, "aciklama": "+30 can"}, 
	"maymuncuk": {"ad": "Maymuncuk", "tur": "pasif", "fiyat": 150, "aciklama": "Kilitli bir aracı açar. Her araçta bir tane kırılır (KaranlıkAğ)."}, 
	"ilk_yardim": {"ad": "İlk Yardım Çantası", "tur": "tuketim", "fiyat": 120, "can": 100.0, "dayaniklilik": 30.0, "aciklama": "Canı tamamen doldurur."}, 
	"et": {"ad": "Kuzu Eti (1 kg)", "tur": "aile", "fiyat": 120, "aciklama": "Babana götür: akşama mangal yakar, çok sevinir. Aile +6."}, 
	"kolye": {"ad": "Altın Kolye", "tur": "hediye", "fiyat": 900, "aciklama": "22 ayar, ince zincir. Hırtiye'ye hediye: sevgi +15."}, 
	"yuzuk": {"ad": "Tektaş Yüzük", "tur": "hediye", "fiyat": 2500, "aciklama": "Kuyumcu Zafer'in en iyisi. Sevgiliysen Hırtiye'ye evlilik teklifi et."}, 
	"canta": {"ad": "Sırt Çantası", "tur": "pasif", "fiyat": 350, "aciklama": "Çanta yuvası 16'dan 24'e çıkar."}, 
	"buket": {"ad": "Mevsim Çiçeği Buketi", "tur": "hediye", "fiyat": 85, "aciklama": "Çiçekçiden renkli buket. Hediye edilebilir."}, 
	"saksi": {"ad": "Seramik Saksıda Çiçek", "tur": "koleksiyon", "fiyat": 130, "aciklama": "Çiçekçiden alınmış canlı saksı çiçeği."}, 
	"vazo": {"ad": "Cam Vazo", "tur": "aile", "fiyat": 180, "aciklama": "Züccaciyeden el yapımı cam vazo. Annene hediye et: Aile +4."}, 
	"fincan": {"ad": "Porselen Fincan Takımı", "tur": "aile", "fiyat": 220, "aciklama": "Altı parçalık porselen takım. Annene hediye et: Aile +5."}, 
	"cay_takimi": {"ad": "Çay Takımı", "tur": "aile", "fiyat": 260, "aciklama": "Tepsi, çaydanlık ve ince belli bardaklar. Annene hediye et: Aile +6."}, 
	"sekerlik": {"ad": "Kristal Şekerlik", "tur": "aile", "fiyat": 140, "aciklama": "Misafir sofrası için kristal şekerlik. Annene hediye et: Aile +3."}, 
	"okul_defteri": {"ad": "Okul Defteri", "tur": "hediye", "fiyat": 15, "aciklama": "Çizgili okul defteri. Çınaraltı İlkokulu öğrencilerine hediye et."}, 
	"kursun_kalem": {"ad": "Kurşun Kalem", "tur": "hediye", "fiyat": 8, "aciklama": "Silgili kurşun kalem. Öğrencilere hediye et."}, 
	"not_defteri": {"ad": "Cep Defteri", "tur": "koleksiyon", "fiyat": 35, "aciklama": "Kırtasiyeden küçük çizgili defter."}, 
	"kalem_seti": {"ad": "Kalem Seti", "tur": "koleksiyon", "fiyat": 60, "aciklama": "Kutulu yazı kalemi seti."}, 
	"kulaklik": {"ad": "Kablosuz Kulaklık", "tur": "koleksiyon", "fiyat": 240, "aciklama": "Telefoncudan alınmış kulaklık."}, 
	"telefon_kilifi": {"ad": "Telefon Kılıfı", "tur": "koleksiyon", "fiyat": 95, "aciklama": "Darbeye dayanıklı telefon kılıfı."}, 
	"usd": {"ad": "Amerikan Doları", "tur": "doviz", "fiyat": 50, "aciklama": "Döviz bürosundan alınan 1 USD. Bürodaki alış kuru 45 ₺."}, 
	"eur": {"ad": "Avro", "tur": "doviz", "fiyat": 58, "aciklama": "Döviz bürosundan alınan 1 EUR. Bürodaki alış kuru 52 ₺."}, 
	"auction_clock": {"ad": "Osmanlı Masa Saati", "tur": "koleksiyon", "fiyat": 650, "aciklama": "Pirinç gövdeli, çalışan antika saat. Açık artırmadan alındı."}, 
	"auction_ruby": {"ad": "Yakut Yüzük", "tur": "koleksiyon", "fiyat": 1350, "aciklama": "Kırmızı taşlı, altın montürlü koleksiyon yüzüğü."}, 
	"auction_cup": {"ad": "Altın Kupa", "tur": "koleksiyon", "fiyat": 900, "aciklama": "İşlemeli, çift kulplu eski kupa."}, 
	"auction_vase": {"ad": "Nadir Seramik Vazo", "tur": "koleksiyon", "fiyat": 580, "aciklama": "Mavi sırlı, eski usta işi seramik."}, 
	"auction_record": {"ad": "İmzalı Plak", "tur": "koleksiyon", "fiyat": 480, "aciklama": "Koleksiyonluk imzalı plak ve kılıfı."}, 
	"auction_painting": {"ad": "Yağlı Boya Tablo", "tur": "koleksiyon", "fiyat": 1050, "aciklama": "Altın varak çerçeveli manzara resmi."}, 
	"meyve_sepeti": {"ad": "Meyve Sepeti", "tur": "aile", "fiyat": 90, "aciklama": "Manavdan seçme meyveler. Annene götür. Aile +4."}, 
	"baklava_kutu": {"ad": "Kutu Baklava", "tur": "aile", "fiyat": 140, "aciklama": "Fıstıklı, bir kilo. Annene götür. Aile +5."}, 
	"pasta": {"ad": "Yaş Pasta", "tur": "hediye", "fiyat": 160, "aciklama": "Çikolatalı, mumlu. Hırtiye'ye doğum günü sürprizi."}, 
	"parfum": {"ad": "Parfüm", "tur": "hediye", "fiyat": 350, "aciklama": "Kuyumcu vitrininden şık bir şişe."}, 
	"auction_gramofon": {"ad": "Antika Gramofon", "tur": "koleksiyon", "fiyat": 720, "aciklama": "Pirinç borulu, kurmalı; hâlâ çalıyor."}, 
	"auction_kilic": {"ad": "Osmanlı Yatağanı", "tur": "koleksiyon", "fiyat": 1500, "aciklama": "Fildişi kabzalı, gümüş işlemeli tören kılıcı."}, 
	"auction_semaver": {"ad": "Gümüş Semaver", "tur": "koleksiyon", "fiyat": 820, "aciklama": "Kömürlü, gümüş kaplama; elli kişilik çay demler."}, 
	"auction_hali": {"ad": "El Dokuma Hereke Halı", "tur": "koleksiyon", "fiyat": 1700, "aciklama": "İpek, çift düğüm; yüz yıllık desen."}, 
	"auction_heykel": {"ad": "Bronz At Heykeli", "tur": "koleksiyon", "fiyat": 1250, "aciklama": "Mermer kaide üstünde şaha kalkan at."}, 
	"auction_daktilo": {"ad": "Antika Daktilo", "tur": "koleksiyon", "fiyat": 540, "aciklama": "Gazeteci dedelerin kullandığı siyah emektar."}, 
	"auction_kamera": {"ad": "Eski Film Kamerası", "tur": "koleksiyon", "fiyat": 900, "aciklama": "Yeşilçam setlerinden kalma makaralı kamera."}, 
	"auction_satranc": {"ad": "Fildişi Satranç Takımı", "tur": "koleksiyon", "fiyat": 980, "aciklama": "Abanoz tahta, el oyması taşlar."}, 
	"auction_pusula": {"ad": "Gemici Pusulası", "tur": "koleksiyon", "fiyat": 460, "aciklama": "Pirinç kasalı, ahşap kutulu kaptan pusulası."}, 
	"auction_tespih": {"ad": "Kehribar Tespih", "tur": "koleksiyon", "fiyat": 620, "aciklama": "Damla kehribar, otuz üç tane; elde ısınır."}, 
	"auction_mucevher": {"ad": "Mücevher Kutusu", "tur": "koleksiyon", "fiyat": 2100, "aciklama": "Deri kutuda zümrüt ve yakut taşlı gerdanlık."}, 

	"su": {"ad": "Su (0,5 L)", "tur": "tuketim", "fiyat": 5, "can": 0.0, "dayaniklilik": 40.0, "aciklama": "+40 dayanıklılık. Buz gibi."}, 
	"kola": {"ad": "Kola", "tur": "tuketim", "fiyat": 15, "can": 2.0, "dayaniklilik": 50.0, "aciklama": "+50 dayanıklılık. Şekerli, gazlı."}, 
	"cips": {"ad": "Cips", "tur": "tuketim", "fiyat": 18, "can": 8.0, "dayaniklilik": 15.0, "aciklama": "+8 can, +15 dayanıklılık. Yanında kola iyi gider."}, 
	"dondurma": {"ad": "Külah Dondurma", "tur": "tuketim", "fiyat": 25, "can": 6.0, "dayaniklilik": 40.0, "aciklama": "+6 can, +40 dayanıklılık. Çikolatalı ve çilekli."}, 
	"kurabiye": {"ad": "Kurabiye Kutusu", "tur": "tuketim", "fiyat": 20, "can": 10.0, "dayaniklilik": 20.0, "aciklama": "+10 can, +20 dayanıklılık. Damla çikolatalı."}, 
	"vitamin": {"ad": "C Vitamini", "tur": "tuketim", "fiyat": 30, "can": 10.0, "dayaniklilik": 60.0, "aciklama": "+10 can, +60 dayanıklılık. Eczaneden efervesan tablet."}, 
	"lahmacun": {"ad": "Lahmacun", "tur": "tuketim", "fiyat": 30, "can": 25.0, "dayaniklilik": 30.0, "aciklama": "+25 can, +30 dayanıklılık. Limonlu, maydanozlu."}, 
	"tost": {"ad": "Kaşarlı Tost", "tur": "tuketim", "fiyat": 40, "can": 25.0, "dayaniklilik": 25.0, "aciklama": "+25 can, +25 dayanıklılık. Bol kaşarlı."}, 
	"muz": {"ad": "Muz", "tur": "tuketim", "fiyat": 6, "can": 8.0, "dayaniklilik": 15.0, "aciklama": "+8 can, +15 dayanıklılık."}, 
	"portakal": {"ad": "Portakal", "tur": "tuketim", "fiyat": 5, "can": 6.0, "dayaniklilik": 15.0, "aciklama": "+6 can, +15 dayanıklılık. Finike'den."}, 
	"kolonya": {"ad": "Limon Kolonyası", "tur": "hediye", "fiyat": 25, "aciklama": "80 derece limon kolonyası. Hediye edilebilir."}, 
	"orkide": {"ad": "Saksıda Orkide", "tur": "koleksiyon", "fiyat": 220, "aciklama": "Beyaz saksıda mor orkide. Evine koy ya da hediye et."}, 
	"ajanda": {"ad": "Deri Ajanda", "tur": "koleksiyon", "fiyat": 90, "aciklama": "Kahverengi deri kaplı 2026 ajandası."}, 
	"bilezik": {"ad": "Altın Bilezik", "tur": "hediye", "fiyat": 1800, "aciklama": "22 ayar burgu bilezik. Hırtiye'ye hediye: sevgi +18."}, 
	"kol_saati": {"ad": "Kol Saati", "tur": "hediye", "fiyat": 650, "aciklama": "Çelik kasalı, deri kordonlu klasik saat."}, 
	"ceyrek": {"ad": "Çeyrek Altın", "tur": "doviz", "fiyat": 400, "aciklama": "Yastık altı birikim. Kuyumcuya geri satılabilir."}, 
	"auction_fener": {"ad": "Antika Gemi Feneri", "tur": "koleksiyon", "fiyat": 380, "aciklama": "Pirinç ve cam; eski bir şilepten sökülmüş."}, 
}

const BASE_SLOTS: = 16
const BAG_SLOTS: = 24
const STACK: = {"tuketim": 10, "hediye": 5, "aile": 5, "silah": 1, "ates": 1, "koleksiyon": 1, "doviz": 20}

func slots_max() -> int:
	return BAG_SLOTS if has_item("canta") else BASE_SLOTS

func _slots_for(id: String, n: int) -> int:
	var tur: String = ITEMS[id]["tur"]
	if not STACK.has(tur) or n <= 0:
		return 0
	return int(ceil(float(n) / float(STACK[tur])))

func slots_used() -> int:
	var u: = 0
	for id in inventory:
		if ITEMS.has(id):
			u += _slots_for(id, int(inventory[id]))
	return u

func can_add(id: String, n: int = 1) -> bool:
	var have: = int(inventory.get(id, 0))
	return slots_used() - _slots_for(id, have) + _slots_for(id, have + n) <= slots_max()


func stamina_mult() -> float:
	return (1.0 - 0.08 * int(flags.get("kondisyon", 0))) * (1.0 + 0.7 * yag())

func power_mult() -> float:
	return (1.0 + 0.06 * int(flags.get("guc", 0))) * (1.0 + 0.45 * kas())

# ---------------------------------------------------------------- vücut (yağ / kas)
signal body_changed
const ZAYIF_YIYECEK: = ["elma", "muz", "portakal", "su"]
const ABUR_CUBUR: = ["cips", "kola", "dondurma", "kurabiye", "cikolatali_dilim", "cilekli_dilim", "cikolata"]
const ILAC: = ["bandaj", "agri_kesici", "ilk_yardim", "vitamin", "enerji"]

func vucut() -> Dictionary:
	if not flags.has("vucut"):
		flags["vucut"] = {"yag": 0.18, "kas": 0.2, "kova": "", "gun": day}
	return flags["vucut"]

func yag() -> float:
	return float(vucut().get("yag", 0.18))

func kas() -> float:
	return float(vucut().get("kas", 0.2))

## Görünüm kademesi (model yalnızca kademe değişince yeniden kurulur)
func vucut_kova() -> String:
	return "%d_%d" % [int(yag() * 10.0), int(kas() * 10.0)]

func vucut_tanim() -> String:
	var y: = yag()
	var k: = kas()
	var t: = "Normal"
	if y >= 0.75:
		t = "Obez"
	elif y >= 0.5:
		t = "Fazla kilolu"
	elif y < 0.1:
		t = "Çok zayıf"
	if k >= 0.75 and y < 0.5:
		t = "Kaslı (vücut geliştirmeci)" if k >= 0.9 else "Kaslı"
	elif k >= 0.5 and y < 0.5:
		t = "Atletik"
	return t

func vucut_ekle(dy: float, dk: float, sebep: String = "") -> void :
	var v: = vucut()
	var old_t: = vucut_tanim()
	var old_k: = vucut_kova()
	v["yag"] = clampf(float(v["yag"]) + dy, 0.02, 1.0)
	v["kas"] = clampf(float(v["kas"]) + dk, 0.0, 1.0)
	flags["vucut"] = v
	var nt: = vucut_tanim()
	if nt != old_t:
		notify.emit("Vücudun değişti: %s (yağ %%%d, kas %%%d)" % [nt, int(yag() * 100), int(kas() * 100)])
	if vucut_kova() != old_k:
		body_changed.emit()

## Zaman geçtikçe metabolizma yağ yakar, kullanılmayan kas azalır (dh: oyun saati).
func vucut_zaman(dh: float) -> void :
	if dh <= 0.0 or dh > 2.0:
		return
	vucut_ekle(-0.0035 * dh, -0.0005 * dh)

func _yemek_kalori(id: String) -> void :
	if id in ILAC or not ITEMS.has(id):
		return
	var it: Dictionary = ITEMS[id]
	var c: = float(it.get("can", 0.0)) + float(it.get("dayaniklilik", 0.0)) * 0.25
	if it.has("alkol"):
		c = 18.0
	var k: = 1.0
	if id in ZAYIF_YIYECEK:
		k = 0.25
	elif id in ABUR_CUBUR:
		k = 1.6
	# tok karnına yemek daha çok yağ yapar
	var tok: = 1.0 + clampf((health - 80.0) / 20.0, 0.0, 1.0) * 0.8
	vucut_ekle(c * 0.0011 * k * tok, 0.0)
const GUNS: = ["tabanca", "altipatlar", "pompali", "tarama", "piyade", "mpt55", "bora"]
var ammo: Dictionary = {}
var mag: Dictionary = {}

func is_gun(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id]["tur"] == "ates"

func reserve(id: String) -> int:
	if not is_gun(id):
		return 0
	return int(ammo.get(ITEMS[id]["kalibre"], 0))

func mag_of(id: String) -> int:
	return int(mag.get(id, 0))


func add_ammo(kalibre: String, n: int) -> void :
	ammo[kalibre] = int(ammo.get(kalibre, 0)) + n
	inventory_changed.emit()


func reload_gun(id: String) -> int:
	if not is_gun(id):
		return 0
	var cap: = int(ITEMS[id]["sarjor"])
	var need: = cap - mag_of(id)
	var k: String = ITEMS[id]["kalibre"]
	var take: = mini(need, int(ammo.get(k, 0)))
	if take <= 0:
		return 0
	ammo[k] = int(ammo.get(k, 0)) - take
	mag[id] = mag_of(id) + take
	inventory_changed.emit()
	return take

func use_round(id: String) -> void :
	mag[id] = maxi(0, mag_of(id) - 1)
	inventory_changed.emit()


func guns_unlocked() -> bool:
	return bool(flags.get("silah_acik", false))

func has_item(id: String) -> bool:
	return int(inventory.get(id, 0)) > 0

func add_item(id: String, n: int = 1, force: bool = false) -> bool:
	if ITEMS.has(id) and not force and not can_add(id, n):
		notify.emit("Çantan dolu! (%d/%d yuva) Envanterden bir şey at ya da Bulvar Market'ten sırt çantası al." % [slots_used(), slots_max()])
		return false
	inventory[id] = int(inventory.get(id, 0)) + n
	hot_auto(id)
	inventory_changed.emit()
	return true

func remove_item(id: String, n: int = 1) -> void :
	inventory[id] = maxi(0, int(inventory.get(id, 0)) - n)
	if inventory[id] == 0:
		inventory.erase(id)
		if equipped == id:
			equipped = ""
		if held == id:
			held = ""
		var hi: = hotbar.find(id)
		if hi >= 0:
			hotbar[hi] = ""
			if hot_sel == hi:
				hot_sel = -1
	inventory_changed.emit()

func buy_item(id: String, mult: float = 1.0) -> bool:
	if ITEMS[id]["tur"] != "mermi" and not can_add(id):
		notify.emit("Çantan dolu! (%d/%d yuva)" % [slots_used(), slots_max()])
		return false
	if not spend(maxi(1, int(round(float(ITEMS[id]["fiyat"]) * mult)))):
		return false
	if ITEMS[id]["tur"] == "mermi":
		add_ammo(ITEMS[id]["kalibre"], int(ITEMS[id]["adet"]))
		notify.emit(ITEMS[id]["ad"] + " alındı.")
		return true
	add_item(id)
	if is_gun(id) and not mag.has(id):
		mag[id] = int(ITEMS[id]["sarjor"])
	notify.emit(ITEMS[id]["ad"] + " alındı.")
	return true

func use_item(id: String) -> bool:
	if not has_item(id) or ITEMS[id]["tur"] != "tuketim":
		return false
	var it: Dictionary = ITEMS[id]
	_yemek_kalori(id)
	health = minf(100.0, health + float(it.get("can", 0.0)))
	stamina = minf(100.0, stamina + float(it.get("dayaniklilik", 0.0)))
	stamina_changed.emit(stamina)
	remove_item(id)
	if it.has("alkol"):
		notify.emit(it["ad"] + " içildi.")
		DrunkFx.drink(float(it["alkol"]))
		return true
	notify.emit(it["ad"] + " kullanıldı.")
	return true



func best_heal() -> String:
	var miss: = 100.0 - health
	var best: = ""
	var best_v: = 0.0
	var cover: = ""
	var cover_v: = 1000000000.0
	for id in inventory:
		if not ITEMS.has(id) or ITEMS[id]["tur"] != "tuketim" or int(inventory[id]) <= 0:
			continue
		var c: = float(ITEMS[id].get("can", 0.0))
		if miss > 1.0:
			if c >= miss and c < cover_v:
				cover = id
				cover_v = c
			if c > best_v:
				best = id
				best_v = c
		elif float(ITEMS[id].get("dayaniklilik", 0.0)) > best_v and stamina < 99.0:
			best = id
			best_v = float(ITEMS[id].get("dayaniklilik", 0.0))
	return cover if cover != "" else best

func heal_count() -> int:
	var n: = 0
	for id in inventory:
		if ITEMS.has(id) and ITEMS[id]["tur"] == "tuketim":
			n += int(inventory[id])
	return n

func equip(id: String) -> void :
	if id == "" or (has_item(id) and ITEMS[id]["tur"] in ["silah", "ates"]):
		equipped = id
		held = ""
		if id != "":
			hot_auto(id)
		hot_sel = hotbar.find(id) if id != "" else -1
		inventory_changed.emit()


func glove_mult() -> float:
	var m: = 1.0
	if flags.get("eldiven_takili", false) and has_item("boks_eldiveni"):
		m *= 0.8
	if flags.get("sargi_takili", false) and has_item("el_sargisi"):
		m *= 1.1
	return m

func weapon_stats() -> Dictionary:
	if equipped != "" and ITEMS.has(equipped):
		return ITEMS[equipped]
	var mult: = (1.6 if has_item("musta") else 1.0) * glove_mult()
	return {"ad": "Muşta" if mult > 1.0 else "Yumruk", "hasar": 14.0 * mult, "menzil": 1.8, "bekleme": 0.32, "olumcul": false}


const ZONES: = {
	"Sanayi": Rect2(-100, 7, 96, 39), "Ev Sokağı": Rect2(-100, -46, 96, 39), 
	"Çarşı": Rect2(4, 7, 62, 39), "Park": Rect2(4, -46, 62, 39), "Doğu Yakası": Rect2(74, -46, 26, 92), 
	"Kuzey Yokuşu": Rect2(-100, 54, 200, 46), "Güney Sokakları": Rect2(-100, -96, 200, 42), 
	"Yokuşbaşı": Rect2(-64, 114, 128, 126), 

	"Pazaryeri": Rect2(-100, -146, 96, 42), "Kavaklık": Rect2(4, -146, 96, 42), 
	"Çarşıbaşı": Rect2(-100, -246, 200, 92), "Yeşilevler": Rect2(-100, -300, 200, 46), 
}
const START_ZONES: = {"Sanayi": "biz", "Ev Sokağı": "biz", "Çarşı": "cakal", "Park": "cakal", 
	"Doğu Yakası": "cakal", "Kuzey Yokuşu": "cakal", "Güney Sokakları": "cakal", "Yokuşbaşı": "cakal", 
	"Pazaryeri": "kartal", "Kavaklık": "kartal", "Çarşıbaşı": "kartal", "Yeşilevler": "kartal"}
const SOUTH_ZONES: = ["Pazaryeri", "Kavaklık", "Çarşıbaşı", "Yeşilevler"]

func zone_at(p: Vector3) -> String:
	for z in ZONES:
		if (ZONES[z] as Rect2).has_point(Vector2(p.x, p.z)):
			return z
	return ""

func owned_count() -> int:
	var n: = 0
	for z in zones:
		if zones[z] == "biz":
			n += 1
	return n

func set_zone(z: String, owner: String) -> void :
	zones[z] = owner
	zones_changed.emit()
var state_provider: Callable
var loaded_world: Dictionary = {}
var owned_outfits: Array = ["esofman"]
var outfit: String = "esofman"
var hair_color: Color = Color(0.12, 0.08, 0.05)
var owns_car: bool = false
var car_model: = "tofik"
var car_color: = Color(0.55, 0.12, 0.45)
var flags: Dictionary = {}
var day_time: float = 8.0
var day: int = 1
var last_tea_day: int = 0

const OUTFITS: = {
	"hirsiz": {"ad": "Hırsız Maskesi & Siyah Kıyafet", "fiyat": 600, "ust": Color(0.03, 0.03, 0.035), "alt": Color(0.035, 0.035, 0.04), "style": "puffer", "shoe": Color(0.05, 0.05, 0.05), "brand": "DARK", "maske": true}, 
	"esofman": {"ad": "Siyah Parlak Mont", "fiyat": 0, "ust": Color(0.04, 0.04, 0.05), "alt": Color(0.1, 0.12, 0.2), "style": "puffer", "shoe": Color(0.95, 0.95, 0.95)}, 
	"lacivert": {"ad": "Lacivert Parlak Mont", "fiyat": 150, "ust": Color(0.06, 0.1, 0.3), "alt": Color(0.07, 0.07, 0.08), "style": "puffer", "shoe": Color(0.95, 0.95, 0.95)}, 
	"kot": {"ad": "Kırmızı Parlak Mont", "fiyat": 200, "ust": Color(0.6, 0.04, 0.05), "alt": Color(0.06, 0.06, 0.07), "style": "puffer", "shoe": Color(0.1, 0.1, 0.1)}, 
	"haki": {"ad": "Haki Parlak Mont", "fiyat": 300, "ust": Color(0.2, 0.24, 0.12), "alt": Color(0.15, 0.17, 0.25), "style": "puffer", "shoe": Color(0.95, 0.95, 0.95)}, 
	"deri": {"ad": "Gümüş Parlak Mont", "fiyat": 500, "ust": Color(0.62, 0.64, 0.68), "alt": Color(0.06, 0.06, 0.07), "style": "puffer", "shoe": Color(0.1, 0.1, 0.1)}, 
	"takim": {"ad": "Takım Elbise", "fiyat": 1200, "ust": Color(0.12, 0.13, 0.16), "alt": Color(0.12, 0.13, 0.16), "style": "suit", "shoe": Color(0.05, 0.05, 0.05)}, 
	"terzi_gri": {"ad": "Terzi Gri Ceket", "fiyat": 420, "ust": Color(0.43, 0.44, 0.47), "alt": Color(0.15, 0.17, 0.22), "style": "shirt", "shoe": Color(0.12, 0.12, 0.13)}, 
	"terzi_kahve": {"ad": "Terzi Kahverengi Takım", "fiyat": 680, "ust": Color(0.34, 0.24, 0.19), "alt": Color(0.26, 0.2, 0.17), "style": "suit", "shoe": Color(0.18, 0.12, 0.09)}, 
}




const PARCALAR: = {
	"ust_kot_ceket": {"kat": "ust", "ad": "Kot Ceket", "fiyat": 450, "renk": {"kot": Color(0.2, 0.3, 0.48), "ikinci": Color(0.14, 0.2, 0.34), "detay": Color(0.85, 0.55, 0.2), "metal": Color(0.75, 0.72, 0.6)}, "taban": "shirt", "ana_renk": "kot"}, 
	"ust_bomber": {"kat": "ust", "ad": "Bomber Ceket (Haki)", "fiyat": 520, "renk": {"ana": Color(0.24, 0.27, 0.16), "ikinci": Color(0.1, 0.1, 0.11), "metal": Color(0.75, 0.75, 0.78)}, "taban": "shirt"}, 
	"ust_kapusonlu": {"kat": "ust", "ad": "Fermuarlı Kapüşonlu (Gri)", "fiyat": 300, "renk": {"ana": Color(0.45, 0.46, 0.48), "ikinci": Color(0.32, 0.33, 0.35), "detay": Color(0.95, 0.95, 0.95), "metal": Color(0.75, 0.75, 0.78)}, "taban": "shirt"}, 
	"ust_polo": {"kat": "ust", "ad": "Polo Tişört (Bordo)", "fiyat": 220, "renk": {"ana": Color(0.42, 0.07, 0.1), "detay": Color(0.92, 0.9, 0.85)}, "taban": "short_sleeve"}, 
	"ust_forma": {"kat": "ust", "ad": "Çizgili Forma (Sarı-Lacivert)", "fiyat": 350, "renk": {"ana": Color(0.95, 0.75, 0.1), "ikinci": Color(0.08, 0.12, 0.35), "detay": Color(0.95, 0.95, 0.95)}, "taban": "short_sleeve"}, 
	"ust_ekose": {"kat": "ust", "ad": "Ekose Oduncu Gömlek", "fiyat": 280, "renk": {"ekose": Color(0.55, 0.08, 0.07), "detay": Color(0.9, 0.88, 0.8)}, "taban": "shirt", "ana_renk": "ekose"}, 
	"ust_yelek": {"kat": "ust", "ad": "Kazak + Şişme Yelek", "fiyat": 600, "renk": {"ana": Color(0.07, 0.07, 0.08), "ikinci": Color(0.58, 0.52, 0.42), "metal": Color(0.75, 0.75, 0.78)}, "taban": "shirt", "ana_renk": "ikinci"}, 
	"ust_kaban": {"kat": "ust", "ad": "Kemerli Uzun Kaban (Deve Tüyü)", "fiyat": 950, "renk": {"ana": Color(0.62, 0.47, 0.3), "ikinci": Color(0.25, 0.17, 0.1)}, "taban": "shirt"}, 
	"alt_kot_dar": {"kat": "alt", "ad": "Dar Kot Pantolon", "fiyat": 260, "renk": {"kot": Color(0.16, 0.24, 0.42), "detay": Color(0.85, 0.55, 0.2)}, "ana_renk": "kot"}, 
	"alt_kargo": {"kat": "alt", "ad": "Kargo Pantolon (Haki)", "fiyat": 280, "renk": {"ana": Color(0.3, 0.3, 0.2), "ikinci": Color(0.22, 0.22, 0.14), "metal": Color(0.7, 0.7, 0.65)}}, 
	"alt_esofman": {"kat": "alt", "ad": "Şeritli Eşofman Altı (Siyah)", "fiyat": 180, "renk": {"ana": Color(0.06, 0.06, 0.08), "ikinci": Color(0.06, 0.06, 0.08), "detay": Color(0.95, 0.95, 0.95), "metal": Color(0.75, 0.75, 0.78)}}, 
	"alt_jogger": {"kat": "alt", "ad": "Jogger (Antrasit)", "fiyat": 200, "renk": {"ana": Color(0.22, 0.23, 0.25), "ikinci": Color(0.15, 0.15, 0.17), "detay": Color(0.95, 0.95, 0.95), "metal": Color(0.75, 0.75, 0.78)}}, 
	"alt_kumas": {"kat": "alt", "ad": "Kumaş Pantolon (Lacivert)", "fiyat": 340, "renk": {"ana": Color(0.1, 0.12, 0.22), "ikinci": Color(0.07, 0.08, 0.16)}}, 
	"alt_yirtik": {"kat": "alt", "ad": "Yırtık Kot", "fiyat": 300, "renk": {"kot": Color(0.42, 0.52, 0.66), "detay": Color(0.85, 0.55, 0.2), "bagcik": Color(0.9, 0.9, 0.88)}, "ana_renk": "kot"}, 
	"alt_bermuda": {"kat": "alt", "ad": "Bermuda Şort (Bej)", "fiyat": 160, "renk": {"ana": Color(0.68, 0.6, 0.45), "ikinci": Color(0.55, 0.48, 0.35)}, "kisa": true}, 
	"alt_kadife": {"kat": "alt", "ad": "Kadife Pantolon (Kahve)", "fiyat": 320, "renk": {"ana": Color(0.35, 0.22, 0.13)}}, 
	"ayak_spor": {"kat": "ayak", "ad": "Beyaz Spor Ayakkabı", "fiyat": 400, "renk": {"ana": Color(0.95, 0.95, 0.94), "ikinci": Color(0.12, 0.12, 0.13), "taban": Color(0.97, 0.97, 0.96), "bagcik": Color(0.98, 0.98, 0.98)}}, 
	"ayak_basket": {"kat": "ayak", "ad": "Basketbol Botu (Kırmızı)", "fiyat": 650, "renk": {"ana": Color(0.75, 0.08, 0.08), "ikinci": Color(0.95, 0.95, 0.95), "detay": Color(0.06, 0.06, 0.06), "taban": Color(0.96, 0.96, 0.95), "bagcik": Color(0.98, 0.98, 0.98)}}, 
	"ayak_klasik": {"kat": "ayak", "ad": "Klasik Deri Ayakkabı", "fiyat": 550, "renk": {"deri": Color(0.08, 0.05, 0.04), "taban": Color(0.06, 0.05, 0.05), "bagcik": Color(0.04, 0.04, 0.04)}}, 
	"ayak_chelsea": {"kat": "ayak", "ad": "Chelsea Bot (Taba)", "fiyat": 600, "renk": {"deri": Color(0.45, 0.27, 0.14), "ikinci": Color(0.08, 0.08, 0.08), "taban": Color(0.1, 0.08, 0.06)}}, 
	"ayak_kosu": {"kat": "ayak", "ad": "Koşu Ayakkabısı (Mavi)", "fiyat": 450, "renk": {"ana": Color(0.1, 0.35, 0.75), "ikinci": Color(0.95, 0.6, 0.1), "detay": Color(0.95, 0.6, 0.1), "taban": Color(0.96, 0.96, 0.95), "bagcik": Color(0.98, 0.98, 0.98)}}, 
	"ayak_terlik": {"kat": "ayak", "ad": "Terlik (Siyah)", "fiyat": 60, "renk": {"ana": Color(0.06, 0.06, 0.07), "ikinci": Color(0.95, 0.95, 0.95), "taban": Color(0.08, 0.08, 0.09)}}, 
	"ayak_kanvas": {"kat": "ayak", "ad": "Kanvas Ayakkabı (Siyah)", "fiyat": 220, "renk": {"ana": Color(0.06, 0.06, 0.07), "ikinci": Color(0.05, 0.05, 0.05), "detay": Color(0.95, 0.95, 0.95), "taban": Color(0.94, 0.93, 0.9), "bagcik": Color(0.97, 0.97, 0.97)}}, 
	"ayak_isbotu": {"kat": "ayak", "ad": "İş Botu (Nubuk)", "fiyat": 700, "renk": {"deri": Color(0.6, 0.42, 0.22), "ikinci": Color(0.85, 0.65, 0.25), "taban": Color(0.15, 0.1, 0.07), "bagcik": Color(0.3, 0.18, 0.1)}}, 

	"ust_varsity": {"kat": "ust", "grup": "ceket", "ad": "Kolej Ceketi (Bordo-Krem)", "fiyat": 780, "renk": {"ana": Color(0.42, 0.06, 0.1), "ikinci": Color(0.42, 0.06, 0.1), "detay": Color(0.92, 0.88, 0.78), "ucuncu": Color(0.95, 0.75, 0.2), "metal": Color(0.8, 0.78, 0.7)}, "taban": "shirt"}, 
	"ust_saten": {"kat": "ust", "grup": "ceket", "ad": "İşlemeli Saten Ceket (Lacivert)", "fiyat": 900, "renk": {"saten": Color(0.06, 0.09, 0.25), "ikinci": Color(0.05, 0.05, 0.06), "isleme": Color(0.92, 0.75, 0.3), "isleme2": Color(0.82, 0.12, 0.14), "detay": Color(0.95, 0.95, 0.95), "metal": Color(0.8, 0.78, 0.7)}, "ana_renk": "saten", "taban": "shirt"}, 
	"ust_ruzgarlik": {"kat": "ust", "grup": "ceket", "ad": "Renk Bloklu Rüzgarlık", "fiyat": 550, "renk": {"ana": Color(0.08, 0.1, 0.2), "ikinci": Color(0.9, 0.35, 0.08), "ucuncu": Color(0.15, 0.55, 0.55), "detay": Color(0.95, 0.95, 0.95), "reflektif": Color(0.85, 0.85, 0.85), "metal": Color(0.75, 0.75, 0.78)}, "taban": "shirt"}, 
	"ust_pilot": {"kat": "ust", "grup": "ceket", "ad": "Kürk Yakalı Pilot Ceketi", "fiyat": 1150, "renk": {"deri": Color(0.3, 0.17, 0.09), "kurk": Color(0.88, 0.8, 0.66), "metal": Color(0.75, 0.72, 0.62)}, "ana_renk": "deri", "taban": "shirt"}, 
	"forma_tr": {"kat": "ust", "grup": "forma", "ad": "Türkiye Forması", "fiyat": 400, "renk": {"ana": Color(0.82, 0.05, 0.08), "ikinci": Color(0.95, 0.95, 0.95), "detay": Color(0.95, 0.95, 0.95), "bayrak1": Color(0.82, 0.05, 0.08), "bayrak2": Color(0.95, 0.95, 0.95), "bayrak3": Color(0.95, 0.95, 0.95), "numara": Color(0.95, 0.95, 0.95)}, "taban": "short_sleeve"}, 
	"forma_br": {"kat": "ust", "grup": "forma", "ad": "Brezilya Forması", "fiyat": 400, "renk": {"ana": Color(0.98, 0.85, 0.1), "ikinci": Color(0.0, 0.55, 0.25), "detay": Color(0.0, 0.55, 0.25), "bayrak1": Color(0.0, 0.55, 0.25), "bayrak2": Color(0.1, 0.2, 0.6), "bayrak3": Color(0.98, 0.85, 0.1), "numara": Color(0.0, 0.45, 0.2)}, "taban": "short_sleeve"}, 
	"forma_ar": {"kat": "ust", "grup": "forma", "ad": "Arjantin Forması", "fiyat": 400, "renk": {"ana": Color(0.97, 0.97, 0.97), "ikinci": Color(0.45, 0.72, 0.92), "detay": Color(0.05, 0.05, 0.12), "bayrak1": Color(0.45, 0.72, 0.92), "bayrak2": Color(0.95, 0.95, 0.95), "bayrak3": Color(0.98, 0.78, 0.1), "numara": Color(0.05, 0.05, 0.12)}, "taban": "short_sleeve"}, 
	"forma_de": {"kat": "ust", "grup": "forma", "ad": "Almanya Forması", "fiyat": 400, "renk": {"ana": Color(0.97, 0.97, 0.97), "ikinci": Color(0.08, 0.08, 0.08), "detay": Color(0.08, 0.08, 0.08), "bayrak1": Color(0.08, 0.08, 0.08), "bayrak2": Color(0.85, 0.1, 0.1), "bayrak3": Color(0.98, 0.8, 0.1), "numara": Color(0.08, 0.08, 0.08)}, "taban": "short_sleeve"}, 
	"forma_fr": {"kat": "ust", "grup": "forma", "ad": "Fransa Forması", "fiyat": 400, "renk": {"ana": Color(0.07, 0.1, 0.3), "ikinci": Color(0.05, 0.07, 0.22), "detay": Color(0.95, 0.95, 0.95), "bayrak1": Color(0.1, 0.2, 0.65), "bayrak2": Color(0.95, 0.95, 0.95), "bayrak3": Color(0.85, 0.1, 0.12), "numara": Color(0.95, 0.95, 0.95)}, "taban": "short_sleeve"}, 
	"forma_it": {"kat": "ust", "grup": "forma", "ad": "İtalya Forması", "fiyat": 400, "renk": {"ana": Color(0.1, 0.38, 0.78), "ikinci": Color(0.08, 0.3, 0.65), "detay": Color(0.95, 0.95, 0.95), "bayrak1": Color(0.0, 0.55, 0.3), "bayrak2": Color(0.95, 0.95, 0.95), "bayrak3": Color(0.85, 0.1, 0.12), "numara": Color(0.95, 0.95, 0.95)}, "taban": "short_sleeve"}, 
}
const PARCA_KAT: = {"ust": "Üst giyim", "alt": "Alt giyim", "ayak": "Ayakkabı"}
const PARCA_GRUP: = {"ust": "Üst giyim", "ceket": "Özel tasarım ceketler", "forma": "Ülke formaları", "alt": "Alt giyim", "ayak": "Ayakkabı"}
var owned_parcalar: Array = []
var giyili: Dictionary = {}

var forma_yazi: Dictionary = {}

static func forma_ad_duzelt(t: String) -> String:

	t = t.strip_edges().replace("i", "İ").replace("ı", "I").to_upper()
	var out: = ""
	for ch in t:
		if ch == " " or ch == "." or ch == "-" or ch.to_upper() != ch.to_lower() or (ch >= "0" and ch <= "9"):
			out += ch
	return out.substr(0, 12)

func forma_bilgi(id: String) -> Dictionary:
	var f: Dictionary = forma_yazi.get(id, {})
	return {"no": clampi(int(f.get("no", 10)), 0, 99), "ad": str(f.get("ad", ""))}

func forma_ayarla(id: String, no: int, ad: String) -> void :
	forma_yazi[id] = {"no": clampi(no, 0, 99), "ad": forma_ad_duzelt(ad)}
	if giyili.get("ust", "") == id:
		outfit_changed.emit(outfit)

func buy_parca(id: String) -> bool:
	if not PARCALAR.has(id):
		return false
	if not owned_parcalar.has(id):
		if not spend(int(PARCALAR[id]["fiyat"])):
			return false
		owned_parcalar.append(id)
	wear_parca(id)
	return true

func wear_parca(id: String) -> void :
	var kat: String = PARCALAR[id]["kat"]
	giyili[kat] = id
	outfit_changed.emit(outfit)
	if wanted > 0:
		add_wanted(-1)
		notify.emit("Kılık değiştirdin, polis seni daha zor tanıyor.")

func cikar_parca(kat: String) -> void :
	giyili.erase(kat)
	outfit_changed.emit(outfit)

var current_slot: int = 1
const SLOT_COUNT: = 4

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS


func add_money(amount: int, reason: String = "") -> void :
	money = max(0, money + amount)
	money_changed.emit(money)
	log_money(amount, reason if reason != "" else ("Gelir" if amount >= 0 else "Gider"))
	if reason != "":
		notify.emit(("+" if amount >= 0 else "") + str(amount) + " ₺  " + reason)


func log_money(amount: int, why: String) -> void :
	if amount == 0:
		return
	var lg: Array = flags.get("cuzdan", [])
	lg.append([amount, why, day, snappedf(day_time, 0.01)])
	while lg.size() > 40:
		lg.pop_front()
	flags["cuzdan"] = lg

func spend(amount: int, reason: String = "Harcama") -> bool:
	if money < amount:
		notify.emit("Yeterli paran yok (" + str(amount) + " ₺ gerekli).")
		return false
	money -= amount
	money_changed.emit(money)
	log_money( - amount, reason)
	return true


func change_rep(mahalle_delta: int, sokak_delta: int) -> void :
	rep_mahalle = clampi(rep_mahalle + mahalle_delta, -100, 100)
	rep_sokak = clampi(rep_sokak + sokak_delta, 0, 100)
	reputation_changed.emit(rep_mahalle, rep_sokak)
	var parts: Array = []
	if mahalle_delta != 0:
		parts.append("Mahalle itibarı " + ("+" if mahalle_delta > 0 else "") + str(mahalle_delta))
	if sokak_delta != 0:
		parts.append("Sokak ünü " + ("+" if sokak_delta > 0 else "") + str(sokak_delta))
	if parts.size() > 0 and (absi(mahalle_delta) >= 3 or absi(sokak_delta) >= 3):
		notify.emit(", ".join(parts))

func rep_title() -> String:
	if flags.get("hakim", false): return "Mahallenin Hâkimi"
	if owned_count() >= 4: return "Bölge Ağası"
	if rep_sokak >= 60: return "Sokakların Hâkimi"
	if rep_sokak >= 30: return "Hırt"
	if rep_mahalle >= 40: return "Mahallenin Delikanlısı"
	if rep_mahalle <= -30: return "Mahallenin Belası"
	return "Yeni Yüz"


func add_wanted(amount: int, reason: String = "") -> void :
	var old: = wanted
	wanted = clampi(wanted + amount, 0, MAX_WANTED)
	if wanted != old:
		wanted_changed.emit(wanted)
		if reason != "" and wanted > old:
			notify.emit("Aranıyorsun! " + reason)

func set_wanted(level: int) -> void :
	level = clampi(level, 0, MAX_WANTED)
	if level != wanted:
		wanted = level
		wanted_changed.emit(wanted)


func use_stamina(amount: float) -> bool:
	if stamina <= 0.0:
		return false
	stamina = max(0.0, stamina - amount * stamina_mult())
	stamina_changed.emit(stamina)
	# efor yağ yakar (koşu, kavga, spor)
	if flags.has("vucut"):
		var v: Dictionary = flags["vucut"]
		v["yag"] = maxf(0.02, float(v["yag"]) - amount * 0.00009)
	return true

func regen_stamina(amount: float) -> void :
	if stamina < 100.0:
		stamina = min(100.0, stamina + amount)
		stamina_changed.emit(stamina)


func buy_outfit(id: String) -> bool:
	if owned_outfits.has(id):
		wear_outfit(id)
		return true
	if not spend(OUTFITS[id]["fiyat"]):
		return false
	owned_outfits.append(id)
	wear_outfit(id)
	if id == "takim":
		change_rep(5, 0)
	return true

func wear_outfit(id: String) -> void :
	var was: = outfit
	outfit = id
	outfit_changed.emit(id)
	if was != id and wanted > 0:
		add_wanted(-1)
		notify.emit("Kılık değiştirdin, polis seni daha zor tanıyor.")


const DAY_NAMES: = ["Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"]

func day_name(d: int = -1) -> String:
	if d < 0:
		d = day
	return DAY_NAMES[(maxi(1, d) - 1) % 7]

func time_string() -> String:
	var h: = int(day_time)
	var m: = int((day_time - h) * 60.0)
	return "%s  %02d:%02d  ·  Gün %d" % [day_name(), h, m, day]

func is_night() -> bool:
	return day_time < 6.5 or day_time > 19.5


func slot_path(slot: int) -> String:
	return ("user://demo_kayit_%d.json" if DemoGate.enabled() else "user://kayit_%d.json") % slot


var before_save: Callable

func save_game(player_pos: Vector3, slot: int = -1) -> void :
	if has_meta("mp") and not has_meta("mp_izin"):
		notify.emit("Çok oyunculu: kayıt, oda kurucusu kaydettiğinde yapılır.")
		return

	if Engine.has_meta("hirt_trailer"):
		return
	if slot < 0:
		slot = current_slot
	if before_save.is_valid():
		before_save.call()
	var data: = {
		"money": money, "rep_mahalle": rep_mahalle, "rep_sokak": rep_sokak, 
		"owned_outfits": owned_outfits, "outfit": outfit, "owned_parcalar": owned_parcalar, "giyili": giyili, "forma_yazi": forma_yazi, 
		"hair": [hair_color.r, hair_color.g, hair_color.b], 
		"owns_car": owns_car, "car_model": car_model, "car_color": car_color.to_html(), "flags": flags, "day_time": day_time, "day": day, 
		"pos": [player_pos.x, player_pos.y, player_pos.z], "last_tea_day": last_tea_day, 
		"saved_at": Time.get_unix_time_from_system(), 
		"saved_text": Time.get_datetime_string_from_system(false, true), 
		"title": rep_title(), "health": health, "wanted": wanted, "version": 4, 
		"inventory": inventory, "equipped": equipped, "zones": zones, "crew": crew_ids, "ammo": ammo, "mag": mag, 
		"hotbar": hotbar, "hot_sel": hot_sel, 
	}
	if state_provider.is_valid():
		data["world"] = state_provider.call()

	var path: = slot_path(slot)
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(path + ".bak"))
	var f: = FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
		notify.emit("Oyun kaydedildi (%s)." % slot_name(slot))
		if not has_meta("mp") and get_node_or_null("/root/MP") != null and MP.oyunda and MP.host:
			MP.kurucu_kaydetti()

func slot_name(slot: int) -> String:
	return "Otomatik kayıt" if slot == 0 else "Yuva %d" % slot

func autosave(player_pos: Vector3) -> void :
	save_game(player_pos, 0)


func slot_info(slot: int) -> Dictionary:
	var path: = slot_path(slot)
	if not FileAccess.file_exists(path):
		return {}
	var d: = _read_json(path)
	if d.is_empty():
		var bak: = _read_json(path + ".bak")
		if not bak.is_empty():
			bak["_yedekten"] = true
			return bak
		return {"_bozuk": true}
	return d

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var txt: = f.get_as_text()
	if txt.strip_edges() == "":
		return {}
	var json: = JSON.new()
	if json.parse(txt) != OK:
		return {}
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY or not d.has("money"):
		return {}
	return d

func delete_slot(slot: int) -> void :
	if has_meta("mp"):
		return
	if FileAccess.file_exists(slot_path(slot)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(slot_path(slot)))

func has_save() -> bool:
	return latest_slot() >= 0

func latest_slot() -> int:
	var best: = -1
	var best_t: = -1.0
	for i in SLOT_COUNT:
		var info: = slot_info(i)
		if not info.is_empty() and not info.has("_bozuk") and float(info.get("saved_at", 0)) > best_t:
			best_t = float(info.get("saved_at", 0))
			best = i
	return best

func load_game(slot: int = -1) -> Variant:
	if slot < 0:
		slot = latest_slot()
	var data: = slot_info(slot)
	if data.is_empty() or data.has("_bozuk"):
		notify.emit("Kayıt dosyası okunamadı.")
		return null
	if slot > 0:
		current_slot = slot
	money = int(data.get("money", 120))
	rep_mahalle = int(data.get("rep_mahalle", 0))
	rep_sokak = int(data.get("rep_sokak", 0))
	owned_outfits = data.get("owned_outfits", ["esofman"])
	outfit = str(data.get("outfit", "esofman"))

	owned_outfits = owned_outfits.filter( func(o): return OUTFITS.has(str(o)))
	if not owned_outfits.has("esofman"):
		owned_outfits.append("esofman")
	if not OUTFITS.has(outfit):
		outfit = "esofman"
	owned_parcalar = (data.get("owned_parcalar", []) as Array).filter( func(o): return PARCALAR.has(str(o)))
	giyili = {}
	forma_yazi = {}
	var fy: Dictionary = data.get("forma_yazi", {})
	for k in fy:
		if PARCALAR.has(str(k)) and fy[k] is Dictionary:
			forma_yazi[str(k)] = {"no": clampi(int(fy[k].get("no", 10)), 0, 99), "ad": forma_ad_duzelt(str(fy[k].get("ad", "")))}
	var gy: Dictionary = data.get("giyili", {})
	for k in gy:
		if PARCALAR.has(str(gy[k])) and owned_parcalar.has(str(gy[k])):
			giyili[str(k)] = str(gy[k])
	var h: Array = data.get("hair", [0.12, 0.08, 0.05])
	hair_color = Color(h[0], h[1], h[2])
	owns_car = bool(data.get("owns_car", false))
	car_model = str(data.get("car_model", "tofik"))
	car_color = Color.html(str(data.get("car_color", "8c1f73")))
	flags = data.get("flags", {})

	if int(flags.get("m_stage", 0)) > 12 or bool(flags.get("gate_open", false)):
		flags["darkweb"] = true
	day_time = float(data.get("day_time", 8.0))
	day = int(data.get("day", 1))
	last_tea_day = int(data.get("last_tea_day", 0))
	wanted = clampi(int(data.get("wanted", 0)), 0, MAX_WANTED)
	stamina = 100.0
	health = clampf(float(data.get("health", 100.0)), 30.0, 100.0)
	loaded_world = data.get("world", {})
	inventory = data.get("inventory", {})
	equipped = str(data.get("equipped", ""))
	ammo = data.get("ammo", {})
	mag = data.get("mag", {})
	held = ""
	if data.has("hotbar") and (data["hotbar"] as Array).size() == 5:
		hotbar = []
		for hv in data["hotbar"]:
			hotbar.append(str(hv) if has_item(str(hv)) and hot_ok(str(hv)) else "")
		hot_sel = clampi(int(data.get("hot_sel", -1)), -1, 4)
		if hot_sel >= 0 and (hotbar[hot_sel] == "" or hotbar[hot_sel] != equipped):
			hot_sel = hotbar.find(equipped) if equipped != "" else -1
	else:
		hot_migrate()
	zones = data.get("zones", START_ZONES.duplicate())
	for zk in START_ZONES:
		if not zones.has(zk):
			zones[zk] = START_ZONES[zk]
	crew_ids = data.get("crew", [])
	inventory_changed.emit()
	zones_changed.emit()
	var p: Array = data.get("pos", [0, 0, 0])
	money_changed.emit(money)
	reputation_changed.emit(rep_mahalle, rep_sokak)
	wanted_changed.emit(wanted)
	outfit_changed.emit(outfit)
	return Vector3(p[0], p[1], p[2])

func reset_new_game() -> void :
	money = 220;rep_mahalle = 0;rep_sokak = 0;wanted = 0;stamina = 100.0;health = 100.0
	loaded_world = {}
	inventory = {}
	equipped = ""
	hotbar = ["", "", "", "", ""]
	hot_sel = -1
	held = ""
	ammo = {}
	mag = {}
	zones = START_ZONES.duplicate()
	crew_ids = []
	owned_outfits = ["esofman"];outfit = "esofman";owned_parcalar = [];giyili = {};forma_yazi = {};owns_car = false;car_model = "tofik";car_color = Color(0.55, 0.12, 0.45)
	flags = {};day_time = 8.0;day = 1;last_tea_day = 0

	inventory["maymuncuk"] = 3
	flags["ilk_maymuncuk"] = true
	hair_color = Color(0.12, 0.08, 0.05)
