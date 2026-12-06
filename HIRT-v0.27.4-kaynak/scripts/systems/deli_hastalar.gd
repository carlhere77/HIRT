class_name DeliHastalar
extends Node
## v0.89.0: Deliler Hastanesi'nin 5 hamamböceği hastası + gezici Deli Balmis.
## Balmis artık girişte sabit durmaz: koridorlardan geçip hastaların odalarına gider, yanlarına yaklaşır,
## sorular sorarak "seans" yapar (soru → hamamböceğinin aklına göre cevap → yorum), hastanın akıl puanını yükseltir.
## Sırayla en kötü durumdaki hastaya gider; hepsini gezince girişe dönüp ziyaretçileri karşılar, sonra yeniden tur.
## Oyuncu Balmis'le konuşursa durur, konuşma bitince kaldığı yerden devam eder.

const O: = Vector3(648.0, 0.0, -206.0)     # DeliHastanesi.O — hastane yerel koordinatlarının kökü

# yürüme ağı (hastane yerel x, z): koridorlar ve kapılar duvarlardan geçmeyecek şekilde seçildi
const NODES: = {
	"giris": Vector2(0, -3.4), "lobi_on": Vector2(0, 1.5), "lobi_sol": Vector2(-5, 9), "lobi_arka": Vector2(-4.5, 15.8),
	"lobi_kapi": Vector2(-3.5, 18.0), "kor_s": Vector2(-4, 19.8), "kor_a": Vector2(-22, 19.8), "kor_b": Vector2(24, 19.8),
	"a_kapi": Vector2(-22, 22.6), "a_ic": Vector2(-22, 25.5),
	"s_kapi": Vector2(-4, 22.6), "s_ic": Vector2(-4, 24.5), "s_arka": Vector2(-3, 32.4), "s_bati": Vector2(-6.5, 32.7),
	"h1_kapi": Vector2(-10, 33.1), "h1_ic": Vector2(-8, 40.5), "h3_kapi": Vector2(-2, 33.2), "h3_ic": Vector2(0, 40.5),
	"b_kapi": Vector2(24, 22.6), "b_ic": Vector2(23.5, 26.8)}
const EDGES: = [["giris", "lobi_on"], ["lobi_on", "lobi_sol"], ["lobi_sol", "lobi_arka"], ["lobi_arka", "lobi_kapi"], ["lobi_kapi", "kor_s"],
	["kor_s", "kor_a"], ["kor_s", "kor_b"], ["kor_a", "a_kapi"], ["a_kapi", "a_ic"], ["kor_s", "s_kapi"], ["s_kapi", "s_ic"],
	["s_ic", "s_arka"], ["s_arka", "s_bati"], ["s_bati", "h1_kapi"], ["h1_kapi", "h1_ic"], ["s_arka", "h3_kapi"], ["h3_kapi", "h3_ic"],
	["kor_b", "b_kapi"], ["b_kapi", "b_ic"]]

const ODALAR: = {
	"a": {"dugum": "a_ic", "nokta": [Vector2(-26, 25), Vector2(-18, 25), Vector2(-26, 33), Vector2(-18, 33), Vector2(-26, 42), Vector2(-18, 42), Vector2(-22, 37)]},
	"b": {"dugum": "b_ic", "nokta": [Vector2(20, 27.5), Vector2(28.5, 27), Vector2(19.5, 34), Vector2(28.5, 34), Vector2(19.5, 42.5), Vector2(28, 42.5), Vector2(24, 38)]},
	# v0.93.0: salon terapiyle birleşti (x −12…16), yastıklı hücreler 8×13.85
	"s": {"dugum": "s_ic", "nokta": [Vector2(-2.5, 24), Vector2(-2.5, 31.5), Vector2(-6.5, 32.5), Vector2(-6.5, 29.6), Vector2(1.5, 27.5),
		Vector2(6.0, 24.5), Vector2(10.5, 27.0), Vector2(12.0, 24.0), Vector2(6.5, 33.0)]},
	"h1": {"dugum": "h1_ic", "nokta": [Vector2(-10.5, 37.0), Vector2(-5.5, 37.0), Vector2(-8.0, 40.5), Vector2(-10.5, 43.5), Vector2(-5.5, 43.0), Vector2(-8.0, 46.0)]},
	"h3": {"dugum": "h3_ic", "nokta": [Vector2(-2.5, 37.0), Vector2(2.5, 37.0), Vector2(0.0, 40.5), Vector2(-2.5, 43.5), Vector2(2.5, 43.0), Vector2(0.0, 46.0)]}}

## Beş meşhur deli. Replikler internetteki yapay zekâ hamamböceği videolarının dilinden esinlenildi:
## "Doktor yok mu doktor, adam ölüyor!", "Düktür yok mu düktür", uzun "lülülülü / hülülülü" feryadı,
## "Lüüü lüüü, adam nişanlanıyor!", sohbete "HALAY / HORON" yazınca halaya katılan böcekler.
const HASTALAR: = [
	{"id": "rıza", "ses_id": "lululu", "ad": "Lülülü Kanka", "oda": "h1", "giysi": "bornoz", "aks": ["takke"], "akil": 18.0,
	 "feryat": ["Lülülülülülülülülüüüüüüüüüüüü!"],
	 "mirilti_deli": ["Lü... lü... lülülü...", "Duvarlar da lülülü diyor, duyuyor musun?"], "mirilti_orta": ["Bugün sadece iki kere lülüledim.", "Lü... yok, yok, tuttum kendimi."], "mirilti_iyi": ["Sessizlik ne güzelmiş.", "Bir bardak su içsem iyi olacak."],
	 "selam_deli": ["Hülülülü! Sen de mi lülülücüsün?", "Lülülü! Kimsin sen?"], "selam_orta": ["Merhaba... lü... pardon. Merhaba.", "Hoş geldin, sakın bağırma, bulaşıcı."], "selam_iyi": ["İyi günler! Bugün hiç lülülemedim.", "Selam! Takkemi beğendin mi?"],
	 "cevap_deli": ["Hülülülülülüüü! ... Soru neydi?", "Lülülü! Annem de lülülerdi, babam da lülülerdi!", "Lü-lü-lü! Cevabım bu!"], "cevap_orta": ["Lülülü demek içimi rahatlatıyor doktor hanım... yani Balmis Hanım.", "Bazen gece kendiliğinden geliyor, lü... lü...", "Takkemi çıkarınca daha az lülülüyorum."], "cevap_iyi": ["Artık lülülü yerine şarkı söylüyorum.", "Sanırım korkunca bağırıyormuşum, şimdi daha iyiyim.", "Teşekkür ederim, kendimi böcek değil Rıza gibi hissediyorum."],
	 "oyuncu_deli": "Duktur benim! Dilini çıkar, aaa de... Tamam, sende de hülülülü var. Hülülülülülü!", "oyuncu_orta": "Lü... yok. Tuttum. Gördün mü, tuttum! Balmis Hanım sayesinde.", "oyuncu_iyi": "Merhaba. Uzun zamandır lülülemiyorum. Hatta biraz özledim.",
	 "sakin": ["Sakin... sakin... lü... sakin. Tamam.", "Sesin güzelmiş. Lülülü gibi değil."], "balmis": ["Balmis Hanım her gün geliyor, soru soruyor, ben lülülüyorum. Bence ilerliyoruz.", "O kadın deli! ... Ama iyi bir deli."]},
	{"id": "cemil", "ses_id": "duktur_yok_mu", "ad": "Duktur Yok Mu Kanka", "oda": "s", "giysi": "bayrak", "aks": ["sargi"], "akil": 25.0,
	 "feryat": ["Aaaaaa! A*ına koyim! Doktur yok mu? Doktur! Adam ölüyor!"],
	 "mirilti_deli": ["Başım... sargım... doktor...", "Ölüyorum galiba. Yine."], "mirilti_orta": ["Belki ölmüyorumdur. Belki.", "Sargımı değiştirsinler bari."], "mirilti_iyi": ["Bugün ölmedim. Dün de ölmemiştim.", "Doktora gerek yokmuş, düşündüm de."],
	 "selam_deli": ["Sen doktor musun?! Doktor yok mu?!", "Adam ölüyor! Ben! Ben ölüyorum!"], "selam_orta": ["Doktor değilsin, değil mi? Olsun, merhaba.", "Ölmüyorum, sadece selam vereyim dedim."], "selam_iyi": ["Merhaba! Hiç bu kadar sağlıklı hissetmemiştim.", "Selam, başım bile ağrımıyor bugün."],
	 "cevap_deli": ["Doktor yok mu doktor?! Siz doktor musunuz?! Adam ölüyor!", "Ölüyorum! Bunu yazın! Düktür!", "Soru sormayın, doktor getirin!"], "cevap_orta": ["Siz doktor değilsiniz ama... iyi geliyorsunuz.", "Bazen ölmediğimi fark ediyorum, şaşırıyorum.", "Sargıyı ben kendim sarmıştım, itiraf ediyorum."], "cevap_iyi": ["Sanırım hiç ölmüyormuşum, sadece korkuyormuşum.", "Artık 'doktor yok mu' yerine 'günaydın' diyorum.", "Sargıyı çıkarmaya hazırım Balmis Hanım."],
	 "oyuncu_deli": "Duktur musun?! Değil misin?! O zaman duktur bul! Duktur yok mu duktur, adam ölüyor! Hülülülülü!", "oyuncu_orta": "Sen doktor değilsin ama yüzün doktor yüzü. Biraz ölüyorum, az.", "oyuncu_iyi": "Hiç ölmedim biliyor musun? Bunca bağırdım, bir kere bile ölmedim.",
	 "sakin": ["Ölmüyor muyum? Emin misin? ... Peki.", "Tamam, nefes alıyorum. Nefes alan ölmez, değil mi?"], "balmis": ["Balmis Hanım doktor değil ama doktordan iyi.", "Bana 'Cemil, ölmüyorsun' dedi. İnanmak istiyorum."]},
	{"id": "necmi", "ses_id": "nisanlanan", "ad": "Nişanlanan Kanka", "oda": "a", "sabit": true, "nokta": Vector2(-22.0, 38.3), "giysi": "damat", "aks": ["papyon"], "akil": 35.0,
	 "feryat": ["Lüüü lüüü, duktur yok mu, adam nişanlanıyor!", "Lülülülülü! Yüzükler takılsın!", "Hülülülü! Kayınvalide geliyor!", "Duktur yok mu duktur! Adam nişanlanıyor!"],
	 "mirilti_deli": ["Gelin nerede? Gelin mutfağa kaçtı!", "Yüzük... yüzük kayboldu..."], "mirilti_orta": ["Belki nişan acele oldu.", "Papyonum yamuk mu?"], "mirilti_iyi": ["Önce kendimi tanımalıyım, sonra nişan.", "Papyon bana yakışıyor ama."],
	 "selam_deli": ["Nişanıma geldin! Lülülülü!", "Sen kız tarafı mısın, oğlan tarafı mı?"], "selam_orta": ["Merhaba, nişan ertelendi, haberin olsun.", "Hoş geldin, papyonum nasıl?"], "selam_iyi": ["Selam! Nişanı iptal ettim, kendime odaklanıyorum.", "Merhaba, bugün kimseyle nişanlanmadım."],
	 "cevap_deli": ["Lüüü lüüü! Adam nişanlanıyor, soru mu sorulur!", "Nişanlım bir terlik! Hayır, terliğin altındaki gölge!", "Yüzükleri getirin! Lülülülü!"], "cevap_orta": ["Galiba yalnız kalmaktan korkuyorum.", "Her gördüğüme evlenme teklif ediyorum, bu normal değil mi?", "Papyonu annem bağlamıştı."], "cevap_iyi": ["Önce kendimle nişanlanmam gerek, Balmis Hanım.", "Artık herkese değil, sadece hoşlandığıma teklif edeceğim.", "Teşekkür ederim, düğünüme sizi de çağıracağım."],
	 "oyuncu_deli": "Lüüü lüüü, duktur yok mu, adam nişanlanıyor! Sen de gel, yüzük var, gelin yok!", "oyuncu_orta": "Nişan biraz ertelendi. Gelin mutfağa kaçtı, ışık açılınca.", "oyuncu_iyi": "Artık acelem yok. Önce iyileşeceğim, sonra düğün.",
	 "sakin": ["Haklısın, gelin kaçmaz. Kaçar mı?", "Tamam, papyonu gevşettim. Nefes alıyorum."], "balmis": ["Balmis Hanım nikâh memuru olsa ne güzel olurdu.", "Bana 'Necmi, önce kendini sev' dedi."]},
	{"id": "husnu", "ses_id": "makarayiz", "ad": "Makarayız Abi", "oda": "h3", "giysi": "yoresel", "aks": [], "mendil": true, "akil": 40.0,
	 "feryat": ["Makarayız abi, o*çuz abi, piçiz abi, komiğiz abi, böceğiz abi."],
	 "mirilti_deli": ["Sağa iki, sola bir... sağa iki...", "Bu oda halay için dar!"], "mirilti_orta": ["Yastıklı duvara halay çekiyorum, ses yapmıyor.", "Biraz yavaş halay da olur."], "mirilti_iyi": ["Halay sağlıklı bir spor aslında.", "Mendilimi yıkatsam iyi olacak."],
	 "selam_deli": ["HALAYA GEL! Mendili tut!", "Sen de mi halaycısın?! HORON!"], "selam_orta": ["Merhaba, halay saati değil ama elimi tutabilirsin.", "Selam, mendilim temiz."], "selam_iyi": ["Merhaba! Akşam salonda halay var, sakin bir halay.", "Selam, artık sadece düğünlerde oynuyorum."],
	 "cevap_deli": ["HALAY! Soruya halayla cevap veriyorum!", "Mendilimi elimden alırsanız ölürüm!", "Sağa iki sola bir, sağa iki sola bir!"], "cevap_orta": ["Halay çekmezsem yalnız hissediyorum.", "Böcekler hep birlikte oynar, ben yalnız kaldım.", "Yastıklı duvar iyi ama ritim yok."], "cevap_iyi": ["Halayı seviyorum ama ona bağımlı değilim artık.", "Sanırım kalabalık özlüyormuşum.", "Sizi de halaya bekliyorum Balmis Hanım, sakin bir halay."],
	 "oyuncu_deli": "HALAY! HORON! Böcek düğünü var! Mendili tut, sağa iki sola bir! Hülülülülü!", "oyuncu_orta": "Halay çekmek iyi geliyor. Burada duvarlar yumuşak, düşsem de bir şey olmuyor.", "oyuncu_iyi": "Artık yalnız halay çekmiyorum. Bir gün sen de gel, salon büyük.",
	 "sakin": ["Peki, yavaş halay. Çok yavaş.", "Tamam, mendili indirdim. Biraz."], "balmis": ["Balmis Hanım halay çekmiyor ama mendilimi tutmama izin veriyor.", "Bana müzik terapisi önerdi! Zurna!"]},
	{"id": "tayfun", "ses_id": "lamba", "ad": "Lamba Kanka", "oda": "a", "sabit": true, "nokta": Vector2(-22.0, 36.0), "giysi": "deli_gomlegi", "aks": ["folyo"], "akil": 10.0, "doner": true,
	 "feryat": ["Lülülü! Lülülü! Lülülü!", "Lülülü! Hareket etmezsem lamba söner!", "Lülülülülü! Işık gitmesin!"],
	 "mirilti_deli": ["Folyo şapka terlik dalgalarını engeller.", "Terliğin gölgesi... görüyorum..."], "mirilti_orta": ["Bugün hiç terlik görmedim. Bu iyi bir şey.", "Belki folyo gereksizdir... yok, kalsın."], "mirilti_iyi": ["Terlik sadece bir ayakkabı. Ayakkabı.", "Gömleği gevşetebilirler artık."],
	 "selam_deli": ["Ayakkabın ne?! Terlik mi?! UZAK DUR!", "Folyo şapkan yok mu?! Tehlikedesin!"], "selam_orta": ["Merhaba. Terlik giymiyorsun, değil mi?", "Selam... ayaklarını görebilir miyim? Tamam."], "selam_iyi": ["Merhaba! Terliğe bakabiliyorum artık, uzaktan.", "Selam, folyo şapkamı yeniledim, moda için."],
	 "cevap_deli": ["TERLİK! Her soru bir terlik!", "Işık açılınca ruhum kaçıyor! Mutfağa!", "Folyo dalgaları kesiyor, sizi duyamıyorum!"], "cevap_orta": ["Çocukken üstüme terlik fırlattılar Balmis Hanım...", "Belki terlik de benden korkuyordur.", "Işık açılınca kaçmak... bir refleks sanırım."], "cevap_iyi": ["Terlik sadece bir ayakkabı, onu bana fırlatan el korkutucuydu.", "Işıkta durabiliyorum artık, bakın!", "Gömleğimi çıkarmayı düşünebiliriz bence."],
	 "oyuncu_deli": "İyiyim kanka, grip olmuşum herhalde. Bu gömlek mi? Grip için. Folyo da grip için.", "oyuncu_orta": "Merhaba. Bu gömlek rahat aslında. Terlikten koruyor.", "oyuncu_iyi": "Bir terliğe dokundum dün. Hayatta kaldım. Balmis Hanım'a borçluyum.",
	 "sakin": ["Burada terlik yok... burada terlik yok... tamam.", "Folyo şapkam yerinde mi? Evet. Sakinim."], "balmis": ["Balmis Hanım terlik giymiyor, ona güveniyorum.", "Gömleği o bağlamadı, o çözecek."]}]

## v0.93.0: hamamböceği doktorlar (yapay zekâ böcek videolarındaki doktor tipi): beyaz önlük, steteskop, kafa aynası,
## gözlük, pano. Hasta değil: Balmis seansına girmez, durum listesinde yok. Sesleri yok (yazı + mırıltı).
const DOKTORLAR: = [
	{"id": "dr_salon", "ad": "Doktor Böcek", "oda": "s", "giysi": "doktor", "aks": ["steteskop", "kafa_aynasi", "gozluk"], "pano": true,
	 "akil": 95.0, "doktor": true, "doner": false, "nokta": Vector2(5.8, 24.2),
	 "kosma": ["Geldim geldim! Kim ölüyor?", "Doktor burada! Dilini çıkar, aaa de.", "Sakin! Doktor geldi, kimse ölmüyor.", "Yine mi sen? Nabzın gayet normal kanka."],
	 "feryat": ["Hemşire! Sakinleştirici!", "Bu salonda kimse ölmeyecek!"],
	 "mirilti_iyi": ["Hmm... antenler titriyor, tansiyon olabilir.", "Panoya yazdım: hasta bağırıyor, doktor yorgun.", "Kafa aynamı kim aldı?"],
	 "selam_iyi": ["Merhaba, randevunuz var mıydı?", "Hoş geldiniz. Sakın 'doktor yok mu' diye bağırmayın."],
	 "oyuncu_iyi": "Ben bu salonun doktoruyum. Arkadaş her gün 'Doktor yok mu?' diye bağırıyor, ben de her gün geliyorum. Teşhis: alışkanlık.",
	 "sakin": ["Ben sakinim, asıl hastaya söyle.", "Sağ ol, nöbet uzun."], "balmis": ["Balmis Hanım ofisinden çıkmıyor, işi bize bıraktı.", "Patron o, doktor biz."],
	 "cevap_iyi": ["Durumu stabil.", "Bir hafta daha gözlem."]},
	{"id": "dr_kogus", "ad": "Doktor Böcek (Koğuş)", "oda": "a", "giysi": "doktor", "aks": ["steteskop", "kafa_aynasi", "gozluk"], "pano": true,
	 "akil": 95.0, "doktor": true, "doner": false, "sabit": true, "nokta": Vector2(-24.3, 37.1),
	 "feryat": ["Hemşire! Bu koğuşa ampul değil sakinleştirici lazım!"],
	 "mirilti_iyi": ["Hareket sensörlü lamba... kim taktı bunu?", "Panoya not: hasta zıplıyor, lamba yanıyor.", "Teşhis kolay, tedavi zor."],
	 "selam_iyi": ["Merhaba. Lambaya dikkat, bazen söner.", "Koğuş A'ya hoş geldiniz."],
	 "oyuncu_iyi": "Bu ikisini izliyorum. Biri zıplamazsa lamba sönüyor, öbürü neden diye soruyor. Bilim insanı olarak çok etkilendim.",
	 "sakin": ["Sakinim, sadece not alıyorum.", "Teşekkürler."], "balmis": ["Balmis Hanım 'lambayı değiştirmeyin' dedi, deney devam."],
	 "cevap_iyi": ["Gözlemdeyiz.", "Lamba stabil."]}]
const DR_TEPKI: = "Hmm... hareket sensörü. Teşhis: lamba. Tedavi: zıplamaya devam."

const SORULAR: = ["Bugün kendini nasıl hissediyorsun?", "Annenle ilişkin nasıldı, anlat bakalım.", "Işık açılınca neden kaçıyorsun?",
	"Gece mutfağa inmeyi bırakabildin mi?", "Rüyanda yine terliği mi gördün?", "Bağırmak sana ne hissettiriyor?",
	"Kendini bir insan olarak hayal edebiliyor musun?", "Bu hafta kaç kere lülüledin?", "Seni en çok ne sakinleştiriyor?",
	"Bir böcek olarak en büyük korkun ne?", "Kalabalıkta mı daha iyisin, yalnızken mi?", "Antenlerin titriyor, neden gerginsin?"]
const YORUM_DELI: = ["Hmm... not alıyorum: hâlâ tam deli. Çok güzel!", "Yarın aynı saatte. Bağırmaya devam, ben dinliyorum.", "Bu vaka beni bile şaşırttı. Harika."]
const YORUM_ORTA: = ["İlerliyoruz! Yarın bir adım daha.", "Gördün mü? Bağırmadan da konuşabiliyorsun.", "Bugün iyiydin. Ödül olarak bir papatya çayı."]
const YORUM_IYI: = ["Neredeyse taburcu! Ama acele etme, burası güzel.", "Seninle gurur duyuyorum. Gerçekten.", "Bu gidişle beni işsiz bırakacaksın!"]

## v0.92.0: Koğuş A'daki "Bu neden tavanda asılı?" sahnesi — kullanıcının verdiği ses kaydından iki böceğe ayrılmış
## replikler, kayıttaki zamanlamasıyla (sn). "a" = soran (Nişanlanan Kanka), "b" = zıplayan (Lamba Kanka).
## Tavandaki hareket sensörlü lamba: zıplayan böcek ~2.4 sn kıpırdamazsa söner, kıpırdayınca yanar.
const LAMBA_DIYALOG: = [
	[0.0, "b", "Lülülü!", "tavan_b_0.ogg"],
	[0.95, "a", "Bu neden tavanda asılı duruyor?", "tavan_a_0.ogg"],
	[3.35, "b", "Lülülü! Lülülü! O ampul! Lülülü! Lülülü!", "tavan_b_1.ogg"],
	[10.75, "a", "Durabilir misin? Sen neden zıplayıp duruyorsun?", "tavan_a_1.ogg"],
	[22.0, "b", "O*ospu evladı! Ben hareket etmeyince lamba sönüyor!", "tavan_b_2.ogg"]]
const LAMBA_ZIPLA: = [[0.0, true], [15.6, false], [22.0, true], [29.1, false]]   # zıplayan böceğin hareketi
const LAMBA_SURE: = 29.6
const LAMBA_POS: = Vector2(-22.0, 36.0)
const LAMBA_SONME: = 2.4

var main: Node
var balmis: IndoorPerson
var _cift_a: Hamambocegi = null
var _cift_b: Hamambocegi = null
var _diy_t: = -1.0               # <0: diyalog oynamıyor
var _diy_i: = 0
var _diy_z: = 0
var _diy_cd: = 6.0
var _diy_tepki: = false
var _lamba: Node3D
var _lamba_isik: OmniLight3D
var _lamba_mat: StandardMaterial3D
var _lamba_k: = 0.0
var _hareketsiz: = 99.0
var hastalar: Array = []          # Hamambocegi
var doktorlar: Array = []         # v0.93.0: Hamambocegi (doktor)
var _adj: Dictionary = {}
var _path: Array = []             # dünya noktaları
var _state: = "bekle"             # bekle / yuru / yaklas / seans / donus
var _st: = 20.0
var _hedef: Hamambocegi = null
var _visited: Array = []
var _seans_adim: = 0
var _seans_t: = 0.0
var _sorular_bu: Array = []

static func W(v: Vector2) -> Vector3:
	return O + Vector3(v.x, 0.03, v.y)

func setup(m: Node, b: IndoorPerson) -> void:
	main = m
	balmis = b
	for e in EDGES:
		for k in 2:
			var a: String = e[k]
			var c: String = e[1 - k]
			if not _adj.has(a):
				_adj[a] = []
			(_adj[a] as Array).append(c)
	for d in HASTALAR:
		var oda: Dictionary = ODALAR[d["oda"]]
		var pts: Array = []
		if d.has("nokta"):
			pts.append(W(d["nokta"]))
		for p in oda["nokta"]:
			pts.append(W(p))
		var h: = Hamambocegi.new()
		main.add_child(h)
		h.global_position = pts[0]
		h.setup(main, d, pts)
		h.said.connect(_on_said)
		hastalar.append(h)
		if d["id"] == "necmi":
			_cift_a = h
		elif d["id"] == "tayfun":
			_cift_b = h
	for d in DOKTORLAR:
		var pts2: Array = [W(d["nokta"])]
		for p in ODALAR[d["oda"]]["nokta"]:
			pts2.append(W(p))
		var dr: = Hamambocegi.new()
		main.add_child(dr)
		dr.global_position = pts2[0]
		dr.setup(main, d, pts2)
		dr.said.connect(_on_said)
		doktorlar.append(dr)
	# salondaki "Doktor yok mu?" diye bağıran hastaya doktor koşar
	for h in hastalar:
		if h.data["id"] == "cemil":
			h.said.connect(func(_w, t):
				if t in h.data.get("feryat", []) and doktorlar.size() > 0:
					var dr0: Hamambocegi = doktorlar[0]
					dr0.kos(h.global_position, (DOKTORLAR[0]["kosma"] as Array).pick_random()))
	_build_lamba()
	if balmis:
		balmis.said.connect(func(who, t): _on_said(who, t))
		# v0.93.0: Balmis ofisinde oturur (tur atmaz); hastaları doktor böcekler bekler

## tavandan kabloyla sarkan ampul (hareket sensörlü) — Koğuş A, zıplayan böceğin tepesinde
func _build_lamba() -> void:
	_lamba = Node3D.new()
	main.add_child(_lamba)
	_lamba.global_position = O + Vector3(LAMBA_POS.x, 5.0, LAMBA_POS.y)
	var kablo: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 0.012
	cm.bottom_radius = 0.012
	cm.height = 1.45
	kablo.mesh = cm
	kablo.position = Vector3(0, -0.725, 0)
	var km: = StandardMaterial3D.new()
	km.albedo_color = Color(0.08, 0.08, 0.08)
	kablo.material_override = km
	_lamba.add_child(kablo)
	var duy: = MeshInstance3D.new()
	var dm: = CylinderMesh.new()
	dm.top_radius = 0.035
	dm.bottom_radius = 0.045
	dm.height = 0.09
	duy.mesh = dm
	duy.position = Vector3(0, -1.49, 0)
	duy.material_override = km
	_lamba.add_child(duy)
	var amp: = MeshInstance3D.new()
	var sm: = SphereMesh.new()
	sm.radius = 0.075
	sm.height = 0.17
	amp.mesh = sm
	amp.position = Vector3(0, -1.61, 0)
	_lamba_mat = StandardMaterial3D.new()
	_lamba_mat.albedo_color = Color(1.0, 0.97, 0.88)
	_lamba_mat.emission_enabled = true
	_lamba_mat.emission = Color(1.0, 0.86, 0.55)
	_lamba_mat.emission_energy_multiplier = 0.0
	amp.material_override = _lamba_mat
	amp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lamba.add_child(amp)
	_lamba_isik = OmniLight3D.new()
	_lamba_isik.position = Vector3(0, -1.7, 0)
	_lamba_isik.omni_range = 7.0
	_lamba_isik.light_color = Color(1.0, 0.86, 0.6)
	_lamba_isik.light_energy = 0.0
	_lamba_isik.shadow_enabled = false
	_lamba_isik.distance_fade_enabled = true
	_lamba_isik.distance_fade_begin = 40.0
	_lamba_isik.distance_fade_length = 10.0
	_lamba.add_child(_lamba_isik)

## lamba: zıplayan böcek kıpırdadıkça yanar, LAMBA_SONME sn kıpırdamazsa söner; ikili diyaloğun zamanlaması
func _lamba_tick(delta: float) -> void:
	if _lamba == null or _cift_b == null:
		return
	var pd: float = main.player.global_position.distance_to(_lamba.global_position) if main.player else 99.0
	if pd > 60.0:
		return
	_hareketsiz = 0.0 if _cift_b.moving() else _hareketsiz + delta
	var hedef: = 1.0 if _hareketsiz < LAMBA_SONME else 0.0
	# sönerken bir an titrer, yanarken hemen yanar
	_lamba_k = hedef if hedef > _lamba_k else move_toward(_lamba_k, hedef, delta * 6.0)
	_lamba_mat.emission_energy_multiplier = 9.0 * _lamba_k
	_lamba_isik.light_energy = 2.6 * _lamba_k
	_lamba.rotation = Vector3(sin(Time.get_ticks_msec() * 0.0011) * 0.04, 0, sin(Time.get_ticks_msec() * 0.0008) * 0.04)
	_diyalog_tick(delta, pd)

func _diyalog_tick(delta: float, pd: float) -> void:
	if _cift_a == null or _cift_b == null:
		return
	if _diy_t < 0.0:
		_diy_cd -= delta
		var bos: bool = _cift_a.state in ["dur", "gez"] and _cift_b.state in ["dur", "gez"]
		if _diy_cd <= 0.0 and pd < 8.0 and bos and not main.hud.dialog_open() and not Hamambocegi._ses_mesgul():
			_diy_t = 0.0
			_diy_tepki = false
			_diy_i = 0
			_diy_z = 0
			for h in [_cift_a, _cift_b]:
				h.diyalogda = true
			_cift_a.karsi = _cift_b
			_cift_b.karsi = _cift_a
			var drk: = _dr_kogus()
			if drk:
				drk.diyalogda = true
				drk.karsi = _cift_b
		return
	_diy_t += delta
	while _diy_z < LAMBA_ZIPLA.size() and _diy_t >= LAMBA_ZIPLA[_diy_z][0]:
		_cift_b.zipla = LAMBA_ZIPLA[_diy_z][1]
		_diy_z += 1
	while _diy_i < LAMBA_DIYALOG.size() and _diy_t >= LAMBA_DIYALOG[_diy_i][0]:
		var r: Array = LAMBA_DIYALOG[_diy_i]
		var h: Hamambocegi = _cift_a if r[1] == "a" else _cift_b
		var nxt: float = LAMBA_DIYALOG[_diy_i + 1][0] if _diy_i + 1 < LAMBA_DIYALOG.size() else LAMBA_SURE
		h.say(r[2], maxf(1.2, nxt - float(r[0]) - 0.3), r[3], true)
		_diy_i += 1
	if _diy_t >= LAMBA_SURE and not _diy_tepki:
		_diy_tepki = true
		var drk: = _dr_kogus()
		if drk:
			drk.say(DR_TEPKI, 3.6)
	if _diy_t >= LAMBA_SURE + 3.8:
		_diyalog_bitir()

func _dr_kogus() -> Hamambocegi:
	for d in doktorlar:
		if d.data["id"] == "dr_kogus":
			return d
	return null

func _diyalog_bitir() -> void:
	_diy_t = -1.0
	var drk: = _dr_kogus()
	if drk:
		drk.diyalogda = false
		drk.karsi = null
	_diy_cd = randf_range(40.0, 60.0)
	for h in [_cift_a, _cift_b]:
		h.diyalogda = false
		h.karsi = null
	_cift_b.zipla = false

func _on_said(who: Node3D, t: String) -> void:
	if main == null or main.player == null:
		return
	if who.global_position.distance_to(main.player.global_position) < 12.0:
		var nm: String = who.get("display_name") if who.get("display_name") != null else ""
		main.hud.show_subtitle(nm, t)

func _route(from_v: Vector3, to_node: String) -> Array:
	# en yakın düğümden BFS
	var best: = ""
	var bd: = 1e9
	for k in NODES:
		var d: = W(NODES[k]).distance_to(from_v)
		if d < bd:
			bd = d
			best = k
	var prev: = {best: ""}
	var q: = [best]
	while not q.is_empty():
		var c: String = q.pop_front()
		if c == to_node:
			break
		for n in _adj.get(c, []):
			if not prev.has(n):
				prev[n] = c
				q.append(n)
	var out: Array = []
	var cur: = to_node
	while cur != "" and prev.has(cur):
		out.push_front(W(NODES[cur]))
		cur = prev[cur]
	return out

func _next_patient() -> Hamambocegi:
	var best: Hamambocegi = null
	for h in hastalar:
		if h in _visited:
			continue
		if best == null or h.akil < best.akil:
			best = h
	return best

func status_text() -> String:
	var s: = ""
	for h in hastalar:
		var t: String = {"deli": "tam deli", "orta": "toparlanıyor", "iyi": "neredeyse iyi"}[h.tier()]
		s += "• %s: akıl %%%d (%s)\n" % [h.display_name, int(h.akil), t]
	return s.strip_edges()

const BALMIS_OFIS: = true
func _process(delta: float) -> void:
	_lamba_tick(delta)
	if BALMIS_OFIS:
		return
	if balmis == null or not is_instance_valid(balmis):
		return
	# oyuncu Balmis'le konuşuyorsa bekle
	if balmis._talk_hold > 0.0 or (main.hud.dialog_open() and main.player.global_position.distance_to(balmis.global_position) < 3.0):
		balmis.ext_hv = 0.0
		return
	_st -= delta
	match _state:
		"bekle":
			balmis.ext_hv = 0.0
			if _st <= 0.0:
				_hedef = _next_patient()
				if _hedef == null:
					_visited.clear()
					_hedef = _next_patient()
				_path = _route(balmis.global_position, ODALAR[_hedef.data["oda"]]["dugum"])
				_state = "yuru"
		"yuru", "donus":
			if _path.is_empty():
				if _state == "donus":
					_state = "bekle"
					_st = 40.0
					balmis.model.rotation.y = PI
				else:
					_state = "yaklas"
				return
			if _walk_to(_path[0], delta, 0.25):
				_path.pop_front()
		"yaklas":
			var tp: = _hedef.global_position
			if _walk_to(tp, delta, 1.25):
				if _diy_t >= 0.0 and _hedef in [_cift_a, _cift_b]:
					_diyalog_bitir()
				_hedef.seans_basla(balmis)
				_state = "seans"
				_seans_adim = 0
				_seans_t = 0.6
				_sorular_bu = SORULAR.duplicate()
				_sorular_bu.shuffle()
		"seans":
			balmis.ext_hv = 0.0
			var to: = _hedef.global_position - balmis.global_position
			balmis.model.rotation.y = lerp_angle(balmis.model.rotation.y, atan2(to.x, to.z), minf(1.0, delta * 6.0))
			_seans_t -= delta
			if _seans_t > 0.0:
				return
			_seans_t = 3.6
			var n: = _seans_adim
			_seans_adim += 1
			if n < 6:
				if n % 2 == 0:
					balmis.say(_sorular_bu[n / 2], 3.3)
				else:
					_hedef.say(_hedef.answer(), 3.3)
			elif n == 6:
				var kaz: = randf_range(16.0, 26.0)
				var yeni: = _hedef.akil + kaz
				var yorum: String = (YORUM_DELI if yeni < 40.0 else (YORUM_ORTA if yeni < 75.0 else YORUM_IYI)).pick_random()
				balmis.say(yorum, 3.3)
				_hedef.seans_bitti(kaz)
				_visited.append(_hedef)
			else:
				var nxt: = _next_patient()
				if nxt == null:
					_path = _route(balmis.global_position, "giris")
					_state = "donus"
					_visited.clear()
				else:
					_hedef = nxt
					_path = _route(balmis.global_position, ODALAR[_hedef.data["oda"]]["dugum"])
					_state = "yuru"

func _walk_to(p: Vector3, delta: float, stop: float) -> bool:
	var to: = p - balmis.global_position
	to.y = 0.0
	var d: = to.length()
	if d <= stop:
		balmis.ext_hv = 0.0
		return true
	var v: = 1.25
	balmis.global_position += to / d * minf(v * delta, d - stop + 0.01)
	balmis.model.rotation.y = lerp_angle(balmis.model.rotation.y, atan2(to.x, to.z), minf(1.0, delta * 7.0))
	balmis.ext_hv = v
	return false
