class_name IsletmeVeri
extends RefCounted



const ODA_X: = 4.8
const ODA_Z: = 3.8
const KAPI_ALAN: = Rect2(-1.3, 2.4, 2.6, 1.6)
const IZGARA: = 0.25


const SAKLAMA_AD: = {"normal": "Raf", "soguk": "Soğutucu", "donuk": "Dondurucu", "tezgah": "Manav tezgâhı", "vitrin": "Cam vitrin", 
	"kitap": "Kitaplık", "akvaryum": "Akvaryum", "tv": "TV duvarı", "lastik": "Lastik standı"}


const URUNLER: = {
	"supermarket": {
		"ekmek": ["Somun ekmek", 4, 8, ["normal"], "urun_ekmek", Color(0.85, 0.65, 0.35), 1.6, true], 
		"sut": ["Süt (1 L)", 18, 32, ["soguk"], "urun_sise", Color(0.95, 0.95, 0.97), 1.3, true], 
		"peynir": ["Beyaz peynir", 60, 105, ["soguk"], "urun_kavanoz", Color(0.97, 0.96, 0.9), 0.9, true], 
		"yumurta": ["Yumurta (10'lu)", 30, 55, ["normal", "soguk"], "urun_kutu", Color(0.92, 0.85, 0.7), 1.0, true], 
		"domates": ["Domates (kg)", 12, 25, ["tezgah"], "urun_meyve", Color(0.85, 0.12, 0.08), 1.1, true], 
		"muz": ["Muz (kg)", 28, 50, ["tezgah"], "urun_meyve", Color(0.95, 0.85, 0.2), 0.8, true], 
		"ayran": ["Ayran", 6, 12, ["soguk"], "urun_sise", Color(0.95, 0.97, 1.0), 1.1, false], 
		"kola": ["Kola (1 L)", 14, 28, ["soguk", "normal"], "urun_sise", Color(0.55, 0.08, 0.06), 1.0, false], 
		"su": ["Su (1,5 L)", 3, 8, ["normal", "soguk"], "urun_sise", Color(0.55, 0.75, 0.95), 1.2, false], 
		"makarna": ["Makarna", 9, 18, ["normal"], "urun_kutu", Color(0.15, 0.3, 0.7), 0.9, false], 
		"pirinc": ["Pirinç (1 kg)", 25, 45, ["normal"], "urun_poset", Color(0.92, 0.92, 0.88), 0.6, false], 
		"deterjan": ["Çamaşır deterjanı", 70, 130, ["normal"], "urun_kutu", Color(0.1, 0.55, 0.85), 0.5, false], 
		"cips": ["Cips", 10, 22, ["normal"], "urun_poset", Color(0.95, 0.75, 0.1), 0.9, false], 
		"cikolata": ["Çikolata", 8, 18, ["normal"], "urun_kutu", Color(0.4, 0.2, 0.1), 0.9, false], 
		"dondurma": ["Dondurma", 14, 30, ["donuk"], "urun_kutu", Color(0.95, 0.6, 0.75), 0.7, false], 
	}, 
	"yedekparca": {
		"balata": ["Fren balatası", 220, 420, ["normal"], "urun_parca", Color(0.75, 0.2, 0.1), 1.1, false], 
		"disk": ["Fren diski", 380, 690, ["normal"], "urun_disk", Color(0.5, 0.5, 0.55), 0.6, false], 
		"buji": ["Buji (4'lü)", 120, 240, ["normal", "vitrin"], "urun_kutu", Color(0.95, 0.75, 0.1), 1.0, false], 
		"aku": ["Akü", 1100, 1850, ["normal"], "urun_aku", Color(0.12, 0.12, 0.14), 0.5, false], 
		"yag": ["Motor yağı (4 L)", 420, 720, ["normal"], "urun_yag", Color(0.95, 0.65, 0.05), 1.3, false], 
		"antifriz": ["Antifriz", 90, 170, ["normal"], "urun_sise", Color(0.2, 0.75, 0.3), 0.9, false], 
		"filtre": ["Yağ filtresi", 80, 160, ["normal"], "urun_parca", Color(0.1, 0.3, 0.7), 1.0, false], 
		"ampul": ["Far ampulü", 45, 95, ["normal", "vitrin"], "urun_kutu", Color(0.9, 0.9, 0.95), 0.9, false], 
		"silecek": ["Silecek takımı", 110, 210, ["normal"], "urun_kutu", Color(0.15, 0.15, 0.17), 0.7, false], 
		"lastik": ["Kış lastiği", 1400, 2300, ["lastik", "normal"], "urun_lastik", Color(0.08, 0.08, 0.09), 0.4, false], 
	}, 
	"eticaret": {
		"kulaklik": ["Bluetooth kulaklık", 250, 480, ["normal"], "urun_kulaklik", Color(0.1, 0.1, 0.12), 1.2, false], 
		"kablo": ["Şarj kablosu", 35, 90, ["normal"], "urun_kutu", Color(0.95, 0.95, 0.95), 1.4, false], 
		"sweat": ["Kapüşonlu sweatshirt", 180, 360, ["normal"], "urun_poset", Color(0.3, 0.32, 0.4), 1.0, false], 
		"corap": ["Spor çorap (3'lü)", 30, 75, ["normal"], "urun_poset", Color(0.95, 0.95, 0.95), 1.2, false], 
		"bardak": ["Çay bardağı seti", 90, 180, ["normal"], "urun_kutu", Color(0.9, 0.3, 0.2), 0.7, false], 
		"nevresim": ["Nevresim takımı", 260, 520, ["normal"], "urun_poset", Color(0.6, 0.75, 0.9), 0.6, false], 
		"parfum": ["Parfüm", 300, 650, ["normal"], "urun_kutu", Color(0.65, 0.2, 0.55), 0.8, false], 
		"krem": ["Nemlendirici krem", 70, 150, ["normal"], "urun_kavanoz", Color(0.95, 0.9, 0.85), 0.9, false], 
		"roman": ["Roman", 60, 120, ["normal"], "urun_kitap", Color(0.2, 0.35, 0.6), 0.8, false], 
		"powerbank": ["Powerbank", 220, 430, ["normal"], "urun_kargo", Color(0.15, 0.15, 0.2), 0.9, false], 
	}, 
	"kitapci": {
		"polisiye": ["Polisiye roman", 55, 110, ["kitap", "normal"], "urun_kitap", Color(0.12, 0.12, 0.15), 1.2, false], 
		"ask": ["Aşk romanı", 50, 100, ["kitap", "normal"], "urun_kitap", Color(0.85, 0.3, 0.45), 1.1, false], 
		"masal": ["Masal kitabı", 40, 85, ["kitap", "normal"], "urun_kitap", Color(0.95, 0.75, 0.2), 1.0, false], 
		"boyama": ["Boyama kitabı", 25, 55, ["kitap", "normal"], "urun_kitap", Color(0.3, 0.7, 0.35), 0.9, false], 
		"soru": ["Soru bankası", 90, 170, ["kitap", "normal"], "urun_kitap", Color(0.15, 0.4, 0.75), 1.3, false], 
		"sozluk": ["İngilizce sözlük", 110, 210, ["kitap", "normal"], "urun_kitap2", Color(0.75, 0.15, 0.15), 0.5, false], 
		"tarih": ["Tarih kitabı", 70, 140, ["kitap", "normal"], "urun_kitap2", Color(0.5, 0.35, 0.2), 0.7, false], 
		"biyografi": ["Biyografi", 65, 130, ["kitap", "normal"], "urun_kitap2", Color(0.85, 0.82, 0.75), 0.6, false], 
		"kalem": ["Dolma kalem", 120, 260, ["vitrin", "normal"], "urun_kutu", Color(0.1, 0.1, 0.12), 0.5, false], 
		"ajanda": ["Ajanda", 45, 95, ["normal", "kitap"], "urun_kutu", Color(0.45, 0.1, 0.15), 0.8, false], 
	}, 
	"oyuncak": {
		"ayi": ["Peluş ayı", 120, 240, ["normal"], "urun_ayi", Color(0.6, 0.4, 0.25), 1.2, false], 
		"tavsan": ["Peluş tavşan", 100, 200, ["normal"], "urun_ayi", Color(0.95, 0.85, 0.9), 0.9, false], 
		"rcaraba": ["Uzaktan kumandalı araba", 380, 720, ["normal"], "urun_araba", Color(0.85, 0.15, 0.1), 1.0, false], 
		"kamyon": ["Oyuncak kamyon", 160, 320, ["normal"], "urun_araba", Color(0.95, 0.7, 0.1), 0.8, false], 
		"yapboz": ["1000 parça yapboz", 140, 280, ["normal"], "urun_kutu", Color(0.25, 0.5, 0.8), 0.8, false], 
		"kutuoyun": ["Kutu oyunu", 260, 480, ["normal"], "urun_oyuncak", Color(0.2, 0.6, 0.3), 0.9, false], 
		"bebek": ["Bebek", 180, 350, ["normal"], "urun_oyuncak", Color(0.95, 0.5, 0.7), 1.1, false], 
		"lego": ["Yapı seti", 420, 790, ["normal"], "urun_oyuncak", Color(0.95, 0.85, 0.15), 0.9, false], 
		"top": ["Futbol topu", 120, 230, ["normal"], "urun_top", Color(0.95, 0.95, 0.95), 1.0, false], 
		"ucurtma": ["Uçurtma", 60, 130, ["normal"], "urun_poset", Color(0.2, 0.75, 0.85), 0.6, false], 
	}, 
	"petshop": {
		"kedimama": ["Kedi maması", 180, 330, ["normal"], "urun_mama", Color(0.85, 0.45, 0.15), 1.5, false], 
		"kum": ["Kedi kumu", 90, 170, ["normal"], "urun_mama", Color(0.75, 0.75, 0.7), 1.1, false], 
		"kopekmama": ["Köpek maması", 260, 470, ["normal"], "urun_mama", Color(0.6, 0.3, 0.15), 1.2, false], 
		"tasma": ["Köpek tasması", 70, 150, ["normal"], "urun_kutu", Color(0.15, 0.35, 0.7), 0.6, false], 
		"balikyem": ["Akvaryum yemi", 35, 75, ["normal"], "urun_teneke", Color(0.95, 0.65, 0.1), 0.8, false], 
		"balik": ["Japon balığı", 25, 60, ["akvaryum"], "urun_meyve", Color(1.0, 0.5, 0.1), 0.7, true], 
		"kusyem": ["Muhabbet kuşu yemi", 30, 65, ["normal"], "urun_poset", Color(0.95, 0.85, 0.3), 0.8, false], 
		"kafes": ["Kuş kafesi", 260, 520, ["normal"], "urun_kafes", Color(0.85, 0.85, 0.88), 0.3, false], 
		"canta": ["Taşıma çantası", 220, 430, ["normal"], "urun_oyuncak", Color(0.3, 0.3, 0.35), 0.4, false], 
		"tirmalama": ["Tırmalama tahtası", 150, 290, ["normal"], "urun_kutu", Color(0.7, 0.55, 0.35), 0.5, false], 
	}, 
	"elektronik": {
		"tv": ["55 inç televizyon", 9500, 15500, ["tv"], "urun_tv", Color(0.08, 0.08, 0.1), 0.4, false], 
		"ses": ["Ses sistemi", 2200, 3900, ["normal", "tv"], "urun_elektronik", Color(0.12, 0.12, 0.14), 0.4, false], 
		"laptop": ["Dizüstü bilgisayar", 12000, 19500, ["vitrin", "normal"], "urun_laptop", Color(0.7, 0.72, 0.75), 0.35, false], 
		"telefon": ["Akıllı telefon", 7000, 11900, ["vitrin"], "urun_telefon", Color(0.95, 0.95, 0.97), 0.6, false], 
		"fare": ["Oyun faresi", 300, 650, ["normal", "vitrin"], "urun_kutu", Color(0.1, 0.1, 0.12), 0.9, false], 
		"supurge": ["Elektrikli süpürge", 1800, 3200, ["normal"], "urun_elektronik", Color(0.75, 0.15, 0.2), 0.4, false], 
		"tost": ["Tost makinesi", 650, 1200, ["normal"], "urun_elektronik", Color(0.85, 0.85, 0.88), 0.6, false], 
		"kulaklik": ["Kablosuz kulaklık", 600, 1200, ["normal", "vitrin"], "urun_kulaklik", Color(0.95, 0.95, 0.95), 1.0, false], 
		"kablo": ["Uzatma kablosu", 90, 190, ["normal"], "urun_kutu", Color(0.95, 0.95, 0.95), 1.1, false], 
		"powerbank": ["Powerbank", 350, 690, ["normal", "vitrin"], "urun_kutu", Color(0.15, 0.15, 0.2), 0.9, false], 
	}, 
}


const MOBILYA: = {
	"raf_duvar": {"ad": "Duvar rafı (gondol)", "fiyat": 1800, "w": 2.0, "d": 0.5, "h": 2.0, "saklama": ["normal", "kitap"], "kap": 160, "elek": 4, "cazibe": 0.5, "kat": "Raflar"}, 
	"raf_ada": {"ad": "Ada rafı (çift yüz)", "fiyat": 2400, "w": 2.0, "d": 0.9, "h": 1.5, "saklama": ["normal", "kitap"], "kap": 200, "elek": 2, "cazibe": 0.6, "kat": "Raflar"}, 
	"kitaplik": {"ad": "Ahşap kitaplık", "fiyat": 1500, "w": 1.8, "d": 0.4, "h": 2.1, "saklama": ["kitap"], "kap": 240, "elek": 0, "cazibe": 1.0, "kat": "Raflar"}, 
	"buzdolabi": {"ad": "Camlı soğutucu dolap", "fiyat": 6500, "w": 1.4, "d": 0.75, "h": 2.05, "saklama": ["soguk"], "kap": 120, "elek": 38, "cazibe": 1.2, "kat": "Soğutma"}, 
	"dondurucu": {"ad": "Sandık dondurucu", "fiyat": 5200, "w": 1.8, "d": 0.9, "h": 0.9, "saklama": ["donuk"], "kap": 90, "elek": 32, "cazibe": 0.8, "kat": "Soğutma"}, 
	"manav_tezgah": {"ad": "Manav tezgâhı", "fiyat": 2100, "w": 1.8, "d": 1.0, "h": 0.95, "saklama": ["tezgah"], "kap": 120, "elek": 0, "cazibe": 1.5, "kat": "Tezgâhlar"}, 
	"vitrin": {"ad": "Cam vitrin tezgâh", "fiyat": 3400, "w": 1.6, "d": 0.6, "h": 1.0, "saklama": ["vitrin"], "kap": 40, "elek": 6, "cazibe": 1.6, "kat": "Tezgâhlar"}, 
	"akvaryum": {"ad": "Akvaryum ünitesi", "fiyat": 4200, "w": 1.6, "d": 0.55, "h": 1.6, "saklama": ["akvaryum"], "kap": 40, "elek": 12, "cazibe": 3.0, "kat": "Özel"}, 
	"tv_duvar": {"ad": "TV teşhir duvarı", "fiyat": 5800, "w": 2.0, "d": 0.45, "h": 2.1, "saklama": ["tv"], "kap": 12, "elek": 20, "cazibe": 3.0, "kat": "Özel"}, 
	"kasa": {"ad": "Kasa bankosu (bant + okuyucu)", "fiyat": 4800, "w": 2.4, "d": 0.9, "h": 0.95, "saklama": [], "kap": 0, "elek": 6, "cazibe": 0.5, "kat": "Kasa", "kasa": true}, 
	"promo_stand": {"ad": "Kampanya standı", "fiyat": 900, "w": 0.9, "d": 0.9, "h": 1.45, "saklama": ["normal"], "kap": 40, "elek": 0, "cazibe": 2.0, "kat": "Pazarlama", "promo": true}, 
	"guvenlik_kapisi": {"ad": "Hırsızlık alarm kapısı", "fiyat": 3900, "w": 1.1, "d": 0.35, "h": 1.55, "saklama": [], "kap": 0, "elek": 5, "cazibe": 0.0, "kat": "Güvenlik", "guvenlik": true, "gecis": true}, 
	"saksi_bitki": {"ad": "Büyük saksı bitkisi", "fiyat": 450, "w": 0.6, "d": 0.6, "h": 1.4, "saklama": [], "kap": 0, "elek": 0, "cazibe": 1.5, "kat": "Dekor"}, 

	"lastik_standi": {"ad": "Lastik standı", "fiyat": 1900, "w": 1.6, "d": 0.6, "h": 1.6, "saklama": ["lastik"], "kap": 30, "elek": 0, "cazibe": 1.2, "kat": "Raflar"}, 
	"parca_rafi": {"ad": "Endüstriyel parça rafı", "fiyat": 2600, "w": 2.0, "d": 0.6, "h": 2.2, "saklama": ["normal"], "kap": 220, "elek": 0, "cazibe": 0.8, "kat": "Raflar"}, 
	"kitap_masasi": {"ad": "Yeni çıkanlar masası", "fiyat": 1700, "w": 1.6, "d": 0.9, "h": 0.8, "saklama": ["kitap", "normal"], "kap": 110, "elek": 0, "cazibe": 2.2, "kat": "Tezgâhlar"}, 
	"oyuncak_kule": {"ad": "Oyuncak kulesi", "fiyat": 2300, "w": 1.2, "d": 1.2, "h": 1.6, "saklama": ["normal"], "kap": 60, "elek": 0, "cazibe": 2.6, "kat": "Özel"}, 
	"kafes_standi": {"ad": "Kafes ve aksesuar standı", "fiyat": 2000, "w": 1.8, "d": 0.6, "h": 1.8, "saklama": ["normal"], "kap": 90, "elek": 0, "cazibe": 1.4, "kat": "Özel"}, 
	"telefon_masasi": {"ad": "Telefon deneme masası", "fiyat": 4600, "w": 1.8, "d": 0.9, "h": 0.95, "saklama": ["vitrin"], "kap": 30, "elek": 9, "cazibe": 2.8, "kat": "Tezgâhlar"}, 
	"ekmek_rafi": {"ad": "Ahşap ekmek rafı", "fiyat": 1300, "w": 1.4, "d": 0.5, "h": 1.7, "saklama": ["normal"], "kap": 90, "elek": 0, "cazibe": 1.6, "kat": "Raflar"}, 
	"depo_rafi": {"ad": "Depo rafı (+300 depo)", "fiyat": 1600, "w": 2.0, "d": 0.6, "h": 2.2, "saklama": [], "kap": 0, "elek": 0, "cazibe": -0.5, "kat": "Depo", "depo": 300}, 
}


const KATLAR: = {
	"raf_duvar": [[0.137, 0.02, 1, 2], [0.537, 0.02, 1, 2], [0.937, 0.02, 1, 2], [1.337, 0.02, 1, 2], [1.737, 0.02, 1, 2]], 
	"raf_ada": [[0.137, 0.22, 1, 1], [0.525, 0.22, 1, 1], [0.905, 0.22, 1, 1], [1.265, 0.22, 1, 1], 
		[0.137, -0.22, -1, 1], [0.525, -0.22, -1, 1], [0.905, -0.22, -1, 1], [1.265, -0.22, -1, 1]], 
	"kitaplik": [[0.11, 0.0, 1, 1], [0.53, 0.0, 1, 1], [0.93, 0.0, 1, 1], [1.33, 0.0, 1, 1], [1.73, 0.0, 1, 1]], 
	"buzdolabi": [[0.367, 0.0, 1, 2], [0.737, 0.0, 1, 2], [1.117, 0.0, 1, 2], [1.497, 0.0, 1, 2]], 
	"dondurucu": [[0.79, 0.0, 1, 3]], 
	"manav_tezgah": [[0.62, 0.3, 1, 1], [0.77, 0.0, 1, 1], [0.92, -0.3, 1, 1]], 
	"vitrin": [[0.4, 0.0, 1, 1], [0.69, 0.0, 1, 1]], 
	"promo_stand": [[0.37, 0.0, 1, 2], [0.72, 0.0, 1, 1], [1.02, 0.0, 1, 1]], 

	"lastik_standi": [[0.1, 0.0, 1, 1], [0.65, 0.0, 1, 1], [1.2, 0.0, 1, 1]], 
	"parca_rafi": [[0.155, 0.02, 1, 2], [0.705, 0.02, 1, 2], [1.255, 0.02, 1, 2], [1.805, 0.02, 1, 2]], 
	"kitap_masasi": [[0.81, 0.2, 1, 1], [0.81, -0.2, -1, 1], [0.255, 0.0, 1, 1]], 
	"oyuncak_kule": [[0.2, 0.42, 1, 1, 0.7], [0.2, -0.42, -1, 1, 0.7], [0.6, 0.3, 1, 1, 0.5], [0.6, -0.3, -1, 1, 0.5], [1.0, 0.18, 1, 1, 0.3], [1.0, -0.18, -1, 1, 0.3]], 
	"kafes_standi": [[0.08, 0.0, 1, 1], [0.74, 0.0, 1, 1], [1.42, 0.0, 1, 1]], 
	"telefon_masasi": [[0.955, 0.25, 1, 1], [0.955, -0.25, -1, 1]], 
	"ekmek_rafi": [[0.17, 0.02, 1, 1], [0.57, 0.02, 1, 1], [0.97, 0.02, 1, 1], [1.37, 0.02, 1, 1]], 
}

const MODEL_W: = {"urun_kutu": 0.16, "urun_sise": 0.08, "urun_teneke": 0.075, "urun_kavanoz": 0.1, "urun_poset": 0.19, "urun_kitap": 0.04, 
	"urun_oyuncak": 0.26, "urun_mama": 0.26, "urun_elektronik": 0.44, "urun_parca": 0.23, "urun_lastik": 0.22, "urun_meyve": 0.24, 
	"urun_aku": 0.27, "urun_disk": 0.29, "urun_yag": 0.18, "urun_kitap2": 0.06, "urun_ayi": 0.2, "urun_top": 0.23, "urun_araba": 0.25, 
	"urun_telefon": 0.09, "urun_laptop": 0.35, "urun_kulaklik": 0.2, "urun_kafes": 0.3, "urun_ekmek": 0.27, "urun_tv": 0.62, "urun_kargo": 0.23}


const YERLESIM: = {
	"supermarket": [["raf_duvar", -3.8, -3.5, 0.0], ["raf_duvar", -1.7, -3.5, 0.0], ["buzdolabi", 0.3, -3.4, 0.0], ["buzdolabi", 1.8, -3.4, 0.0], 
		["ekmek_rafi", -4.5, -0.9, PI * 0.5], ["manav_tezgah", -4.2, 1.4, PI * 0.5], ["raf_ada", -1.0, -0.9, 0.0], ["dondurucu", 2.6, -1.0, 0.0], 
		["kasa", 3.2, 2.2, - PI * 0.5], ["saksi_bitki", 4.3, -3.4, 0.0]], 
	"yedekparca": [["parca_rafi", -3.8, -3.45, 0.0], ["parca_rafi", -1.7, -3.45, 0.0], ["raf_duvar", 0.4, -3.5, 0.0], ["lastik_standi", -4.45, -0.9, PI * 0.5], 
		["raf_ada", -1.0, -0.9, 0.0], ["vitrin", 2.4, -1.0, 0.0], ["kasa", 3.2, 2.2, - PI * 0.5], ["depo_rafi", 2.6, -3.4, 0.0]], 
	"eticaret": [["depo_rafi", -3.8, -3.4, 0.0], ["depo_rafi", -1.7, -3.4, 0.0], ["depo_rafi", 0.4, -3.4, 0.0], ["raf_duvar", -4.5, -0.9, PI * 0.5], 
		["raf_ada", -1.0, -0.9, 0.0], ["raf_ada", -1.0, 1.0, 0.0], ["kasa", 3.2, 2.2, - PI * 0.5]], 
	"kitapci": [["kitaplik", -3.9, -3.6, 0.0], ["kitaplik", -2.0, -3.6, 0.0], ["kitaplik", -0.1, -3.6, 0.0], ["kitaplik", 1.8, -3.6, 0.0], 
		["kitaplik", -4.6, -1.2, PI * 0.5], ["kitap_masasi", -1.0, -0.7, 0.0], ["vitrin", 2.4, -1.0, 0.0], ["kasa", 3.2, 2.2, - PI * 0.5], ["saksi_bitki", 4.3, -3.4, 0.0]], 
	"oyuncak": [["raf_duvar", -3.8, -3.5, 0.0], ["raf_duvar", -1.7, -3.5, 0.0], ["raf_duvar", 0.4, -3.5, 0.0], ["raf_duvar", -4.5, -0.9, PI * 0.5], 
		["oyuncak_kule", -1.0, -0.7, 0.0], ["promo_stand", 2.4, -1.0, 0.0], ["kasa", 3.2, 2.2, - PI * 0.5], ["saksi_bitki", 4.3, -3.4, 0.0]], 
	"petshop": [["raf_duvar", -3.8, -3.5, 0.0], ["raf_duvar", -1.7, -3.5, 0.0], ["akvaryum", 0.6, -3.5, 0.0], ["kafes_standi", -4.45, -0.9, PI * 0.5], 
		["raf_ada", -1.0, -0.9, 0.0], ["kasa", 3.2, 2.2, - PI * 0.5], ["saksi_bitki", 4.3, -3.4, 0.0]], 
	"elektronik": [["tv_duvar", -3.8, -3.55, 0.0], ["tv_duvar", -1.7, -3.55, 0.0], ["raf_duvar", 0.4, -3.5, 0.0], ["raf_duvar", -4.5, -0.9, PI * 0.5], 
		["vitrin", -1.0, -0.9, 0.0], ["telefon_masasi", -1.0, 0.9, 0.0], ["raf_ada", 1.6, -0.9, PI * 0.5], ["kasa", 3.2, 2.2, - PI * 0.5], ["guvenlik_kapisi", 0.0, 3.3, 0.0]], 
}


const AKIS: = {
	"supermarket": [100, 2, 6, 1.6], "yedekparca": [10, 1, 3, 1.1], "eticaret": [20, 1, 3, 1.4], "kitapci": [22, 1, 3, 1.2], 
	"oyuncak": [14, 1, 2, 1.3], "petshop": [16, 1, 3, 1.0], "elektronik": [5, 1, 2, 1.7]}

const ALIS_ORAN: = {"supermarket": 0.74, "yedekparca": 0.7, "eticaret": 0.72, "kitapci": 0.68, "oyuncak": 0.7, "petshop": 0.67, "elektronik": 0.85}

const SAAT_EGRI: = [0.035, 0.05, 0.065, 0.08, 0.095, 0.09, 0.075, 0.07, 0.075, 0.085, 0.095, 0.085, 0.06, 0.04]

const RAKIP_ADLARI: = {
	"supermarket": ["Ekonomi Market", "Şok Fiyat Market", "Mahalle Gross", "Kardeşler Market"], 
	"yedekparca": ["Usta Oto Parça", "Sanayi Yedek", "Motor Dünyası"], 
	"eticaret": ["HızlıAl", "KapıdaSepet", "Tıkla Gelsin"], 
	"kitapci": ["Kültür Kitabevi", "Sayfa Sahaf", "Okul Kırtasiye"], 
	"oyuncak": ["Neşeli Oyuncak", "Oyuncak Diyarı", "Minik Dünya"], 
	"petshop": ["Mırnav Pet", "Dostum Pet", "Pati Dünyası"], 
	"elektronik": ["TeknoHan", "Volt Elektronik", "Beyaz Ev Market"], 
}

const DEPO_SEV: = [[1, 600, 0], [2, 1200, 6000], [3, 2200, 14000]]
const KREDI: = [[10000, 0.12, 20], [25000, 0.15, 30], [60000, 0.19, 45]]
const SIGORTA_GUN: = 60
const VERGI_ORAN: = 0.2

static func urunler(tur: String) -> Dictionary:
	return URUNLER.get(tur, {})

static func alis(tur: String, sku: String) -> float:
	var d: Array = urun(tur, sku)
	return float(d[2]) * float(ALIS_ORAN.get(tur, 0.7)) if not d.is_empty() else 0.0

static func urun(tur: String, sku: String) -> Array:
	return (URUNLER.get(tur, {}) as Dictionary).get(sku, [])

static func mob(id: String) -> Dictionary:
	return MOBILYA.get(id, {})


static func ayak_izi(m: Array) -> Rect2:
	var d: Dictionary = MOBILYA[str(m[0])]
	var w: float = d["w"]
	var dd: float = d["d"]
	var yaw: float = m[3]
	if absf(sin(yaw)) > 0.7:
		var t: = w
		w = dd
		dd = t
	return Rect2(float(m[1]) - w * 0.5, float(m[2]) - dd * 0.5, w, dd)


static func yer_uygun(liste: Array, m: Array, haric: int = -1) -> bool:
	var r: = ayak_izi(m)
	if r.position.x < - ODA_X - 0.01 or r.end.x > ODA_X + 0.01 or r.position.y < - ODA_Z - 0.01 or r.end.y > ODA_Z + 0.01:
		return false
	if not bool(MOBILYA[str(m[0])].get("gecis", false)) and r.intersects(KAPI_ALAN):
		return false
	for i in liste.size():
		if i == haric:
			continue
		if r.grow(-0.02).intersects(ayak_izi(liste[i])):
			return false
	return true
