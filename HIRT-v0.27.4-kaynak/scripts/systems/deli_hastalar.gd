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
	"s_kapi": Vector2(-4, 22.6), "s_ic": Vector2(-4, 24.5), "s_arka": Vector2(-3, 36.4), "s_bati": Vector2(-6.5, 36.7),
	"h1_kapi": Vector2(-10, 37.1), "h1_ic": Vector2(-10, 40.2), "h3_kapi": Vector2(-2, 37.2), "h3_ic": Vector2(-2, 40.2),
	"b_kapi": Vector2(24, 22.6), "b_ic": Vector2(23.5, 26.8)}
const EDGES: = [["giris", "lobi_on"], ["lobi_on", "lobi_sol"], ["lobi_sol", "lobi_arka"], ["lobi_arka", "lobi_kapi"], ["lobi_kapi", "kor_s"],
	["kor_s", "kor_a"], ["kor_s", "kor_b"], ["kor_a", "a_kapi"], ["a_kapi", "a_ic"], ["kor_s", "s_kapi"], ["s_kapi", "s_ic"],
	["s_ic", "s_arka"], ["s_arka", "s_bati"], ["s_bati", "h1_kapi"], ["h1_kapi", "h1_ic"], ["s_arka", "h3_kapi"], ["h3_kapi", "h3_ic"],
	["kor_b", "b_kapi"], ["b_kapi", "b_ic"]]

const ODALAR: = {
	"a": {"dugum": "a_ic", "nokta": [Vector2(-26, 25), Vector2(-18, 25), Vector2(-26, 33), Vector2(-18, 33), Vector2(-26, 42), Vector2(-18, 42), Vector2(-22, 37)]},
	"b": {"dugum": "b_ic", "nokta": [Vector2(20, 27.5), Vector2(28.5, 27), Vector2(19.5, 34), Vector2(28.5, 34), Vector2(19.5, 42.5), Vector2(28, 42.5), Vector2(24, 38)]},
	"s": {"dugum": "s_ic", "nokta": [Vector2(-2.5, 24), Vector2(-2.5, 35.5), Vector2(-6.5, 36.3), Vector2(-6.5, 29.6), Vector2(-2.5, 29.6)]},
	"h1": {"dugum": "h1_ic", "nokta": [Vector2(-10.6, 39.6), Vector2(-9.3, 39.6), Vector2(-10.6, 42.6), Vector2(-9.3, 42.4)]},
	"h3": {"dugum": "h3_ic", "nokta": [Vector2(-2.6, 39.6), Vector2(-1.4, 39.6), Vector2(-2.6, 42.6), Vector2(-1.4, 42.4)]}}

## Beş meşhur deli. Replikler internetteki yapay zekâ hamamböceği videolarının dilinden esinlenildi:
## "Doktor yok mu doktor, adam ölüyor!", "Düktür yok mu düktür", uzun "lülülülü / hülülülü" feryadı,
## "Lüüü lüüü, adam nişanlanıyor!", sohbete "HALAY / HORON" yazınca halaya katılan böcekler.
const HASTALAR: = [
	{"id": "rıza", "ses_id": "duktur_bocek", "ad": "Duktur Böcek", "oda": "a", "giysi": "bornoz", "aks": ["takke"], "akil": 18.0,
	 "feryat": ["Duktur benim! Duktur buradaa! Hülülülülü!", "Hülülülülülülü! Teşhis koydum: grip!", "Lülülülülü! Sıradaki hasta!", "Duktur yok mu duktur? ... Ha, duktur benim."],
	 "mirilti_deli": ["Lü... lü... lülülü...", "Duvarlar da lülülü diyor, duyuyor musun?"], "mirilti_orta": ["Bugün sadece iki kere lülüledim.", "Lü... yok, yok, tuttum kendimi."], "mirilti_iyi": ["Sessizlik ne güzelmiş.", "Bir bardak su içsem iyi olacak."],
	 "selam_deli": ["Hülülülü! Sen de mi lülülücüsün?", "Lülülü! Kimsin sen?"], "selam_orta": ["Merhaba... lü... pardon. Merhaba.", "Hoş geldin, sakın bağırma, bulaşıcı."], "selam_iyi": ["İyi günler! Bugün hiç lülülemedim.", "Selam! Takkemi beğendin mi?"],
	 "cevap_deli": ["Hülülülülülüüü! ... Soru neydi?", "Lülülü! Annem de lülülerdi, babam da lülülerdi!", "Lü-lü-lü! Cevabım bu!"], "cevap_orta": ["Lülülü demek içimi rahatlatıyor doktor hanım... yani Balmis Hanım.", "Bazen gece kendiliğinden geliyor, lü... lü...", "Takkemi çıkarınca daha az lülülüyorum."], "cevap_iyi": ["Artık lülülü yerine şarkı söylüyorum.", "Sanırım korkunca bağırıyormuşum, şimdi daha iyiyim.", "Teşekkür ederim, kendimi böcek değil Rıza gibi hissediyorum."],
	 "oyuncu_deli": "Duktur benim! Dilini çıkar, aaa de... Tamam, sende de hülülülü var. Hülülülülülü!", "oyuncu_orta": "Lü... yok. Tuttum. Gördün mü, tuttum! Balmis Hanım sayesinde.", "oyuncu_iyi": "Merhaba. Uzun zamandır lülülemiyorum. Hatta biraz özledim.",
	 "sakin": ["Sakin... sakin... lü... sakin. Tamam.", "Sesin güzelmiş. Lülülü gibi değil."], "balmis": ["Balmis Hanım her gün geliyor, soru soruyor, ben lülülüyorum. Bence ilerliyoruz.", "O kadın deli! ... Ama iyi bir deli."]},
	{"id": "cemil", "ses_id": "duktur_yok_mu", "ad": "Duktur Yok Mu Kanka", "oda": "b", "giysi": "bayrak", "aks": ["sargi"], "akil": 25.0,
	 "feryat": ["Duktur yok mu duktur! Adam ölüyor!", "Hülülülülülülülülü!", "Doktor yok mu doktor, adam ölüyor!", "Lülülülülülü! Duktuur! Duktur yok mu?!"],
	 "mirilti_deli": ["Başım... sargım... doktor...", "Ölüyorum galiba. Yine."], "mirilti_orta": ["Belki ölmüyorumdur. Belki.", "Sargımı değiştirsinler bari."], "mirilti_iyi": ["Bugün ölmedim. Dün de ölmemiştim.", "Doktora gerek yokmuş, düşündüm de."],
	 "selam_deli": ["Sen doktor musun?! Doktor yok mu?!", "Adam ölüyor! Ben! Ben ölüyorum!"], "selam_orta": ["Doktor değilsin, değil mi? Olsun, merhaba.", "Ölmüyorum, sadece selam vereyim dedim."], "selam_iyi": ["Merhaba! Hiç bu kadar sağlıklı hissetmemiştim.", "Selam, başım bile ağrımıyor bugün."],
	 "cevap_deli": ["Doktor yok mu doktor?! Siz doktor musunuz?! Adam ölüyor!", "Ölüyorum! Bunu yazın! Düktür!", "Soru sormayın, doktor getirin!"], "cevap_orta": ["Siz doktor değilsiniz ama... iyi geliyorsunuz.", "Bazen ölmediğimi fark ediyorum, şaşırıyorum.", "Sargıyı ben kendim sarmıştım, itiraf ediyorum."], "cevap_iyi": ["Sanırım hiç ölmüyormuşum, sadece korkuyormuşum.", "Artık 'doktor yok mu' yerine 'günaydın' diyorum.", "Sargıyı çıkarmaya hazırım Balmis Hanım."],
	 "oyuncu_deli": "Duktur musun?! Değil misin?! O zaman duktur bul! Duktur yok mu duktur, adam ölüyor! Hülülülülü!", "oyuncu_orta": "Sen doktor değilsin ama yüzün doktor yüzü. Biraz ölüyorum, az.", "oyuncu_iyi": "Hiç ölmedim biliyor musun? Bunca bağırdım, bir kere bile ölmedim.",
	 "sakin": ["Ölmüyor muyum? Emin misin? ... Peki.", "Tamam, nefes alıyorum. Nefes alan ölmez, değil mi?"], "balmis": ["Balmis Hanım doktor değil ama doktordan iyi.", "Bana 'Cemil, ölmüyorsun' dedi. İnanmak istiyorum."]},
	{"id": "necmi", "ses_id": "nisanlanan", "ad": "Nişanlanan Kanka", "oda": "s", "giysi": "damat", "aks": ["papyon"], "akil": 35.0,
	 "feryat": ["Lüüü lüüü, duktur yok mu, adam nişanlanıyor!", "Lülülülülü! Yüzükler takılsın!", "Hülülülü! Kayınvalide geliyor!", "Duktur yok mu duktur! Adam nişanlanıyor!"],
	 "mirilti_deli": ["Gelin nerede? Gelin mutfağa kaçtı!", "Yüzük... yüzük kayboldu..."], "mirilti_orta": ["Belki nişan acele oldu.", "Papyonum yamuk mu?"], "mirilti_iyi": ["Önce kendimi tanımalıyım, sonra nişan.", "Papyon bana yakışıyor ama."],
	 "selam_deli": ["Nişanıma geldin! Lülülülü!", "Sen kız tarafı mısın, oğlan tarafı mı?"], "selam_orta": ["Merhaba, nişan ertelendi, haberin olsun.", "Hoş geldin, papyonum nasıl?"], "selam_iyi": ["Selam! Nişanı iptal ettim, kendime odaklanıyorum.", "Merhaba, bugün kimseyle nişanlanmadım."],
	 "cevap_deli": ["Lüüü lüüü! Adam nişanlanıyor, soru mu sorulur!", "Nişanlım bir terlik! Hayır, terliğin altındaki gölge!", "Yüzükleri getirin! Lülülülü!"], "cevap_orta": ["Galiba yalnız kalmaktan korkuyorum.", "Her gördüğüme evlenme teklif ediyorum, bu normal değil mi?", "Papyonu annem bağlamıştı."], "cevap_iyi": ["Önce kendimle nişanlanmam gerek, Balmis Hanım.", "Artık herkese değil, sadece hoşlandığıma teklif edeceğim.", "Teşekkür ederim, düğünüme sizi de çağıracağım."],
	 "oyuncu_deli": "Lüüü lüüü, duktur yok mu, adam nişanlanıyor! Sen de gel, yüzük var, gelin yok!", "oyuncu_orta": "Nişan biraz ertelendi. Gelin mutfağa kaçtı, ışık açılınca.", "oyuncu_iyi": "Artık acelem yok. Önce iyileşeceğim, sonra düğün.",
	 "sakin": ["Haklısın, gelin kaçmaz. Kaçar mı?", "Tamam, papyonu gevşettim. Nefes alıyorum."], "balmis": ["Balmis Hanım nikâh memuru olsa ne güzel olurdu.", "Bana 'Necmi, önce kendini sev' dedi."]},
	{"id": "husnu", "ses_id": "dugun", "ad": "Düğün Böceği", "oda": "h3", "giysi": "yoresel", "aks": [], "mendil": true, "akil": 40.0,
	 "feryat": ["HALAY! HORON! Hülülülülülü!", "Lülülülülü! Davul zurna yok mu, adam oynuyor!", "Mendil nerede mendil?! Halay başı benim!", "Düğün var düğün! Hülülülülü!"],
	 "mirilti_deli": ["Sağa iki, sola bir... sağa iki...", "Bu oda halay için dar!"], "mirilti_orta": ["Yastıklı duvara halay çekiyorum, ses yapmıyor.", "Biraz yavaş halay da olur."], "mirilti_iyi": ["Halay sağlıklı bir spor aslında.", "Mendilimi yıkatsam iyi olacak."],
	 "selam_deli": ["HALAYA GEL! Mendili tut!", "Sen de mi halaycısın?! HORON!"], "selam_orta": ["Merhaba, halay saati değil ama elimi tutabilirsin.", "Selam, mendilim temiz."], "selam_iyi": ["Merhaba! Akşam salonda halay var, sakin bir halay.", "Selam, artık sadece düğünlerde oynuyorum."],
	 "cevap_deli": ["HALAY! Soruya halayla cevap veriyorum!", "Mendilimi elimden alırsanız ölürüm!", "Sağa iki sola bir, sağa iki sola bir!"], "cevap_orta": ["Halay çekmezsem yalnız hissediyorum.", "Böcekler hep birlikte oynar, ben yalnız kaldım.", "Yastıklı duvar iyi ama ritim yok."], "cevap_iyi": ["Halayı seviyorum ama ona bağımlı değilim artık.", "Sanırım kalabalık özlüyormuşum.", "Sizi de halaya bekliyorum Balmis Hanım, sakin bir halay."],
	 "oyuncu_deli": "HALAY! HORON! Böcek düğünü var! Mendili tut, sağa iki sola bir! Hülülülülü!", "oyuncu_orta": "Halay çekmek iyi geliyor. Burada duvarlar yumuşak, düşsem de bir şey olmuyor.", "oyuncu_iyi": "Artık yalnız halay çekmiyorum. Bir gün sen de gel, salon büyük.",
	 "sakin": ["Peki, yavaş halay. Çok yavaş.", "Tamam, mendili indirdim. Biraz."], "balmis": ["Balmis Hanım halay çekmiyor ama mendilimi tutmama izin veriyor.", "Bana müzik terapisi önerdi! Zurna!"]},
	{"id": "tayfun", "ses_id": "grip", "ad": "Grip Kanka", "oda": "h1", "giysi": "deli_gomlegi", "aks": ["folyo"], "akil": 10.0, "doner": true,
	 "feryat": ["İyiyim kanka, grip olmuşum herhalde.", "Lülülü... öhö öhö... iyiyim kanka, grip işte.", "ANNEEE TERLİĞİ GETİR! ... yok yok, iyiyim, grip.", "Hamam böceği nükleer savaştan kurtulur, terlikten kurtulamaz kanka."],
	 "mirilti_deli": ["Folyo şapka terlik dalgalarını engeller.", "Terliğin gölgesi... görüyorum..."], "mirilti_orta": ["Bugün hiç terlik görmedim. Bu iyi bir şey.", "Belki folyo gereksizdir... yok, kalsın."], "mirilti_iyi": ["Terlik sadece bir ayakkabı. Ayakkabı.", "Gömleği gevşetebilirler artık."],
	 "selam_deli": ["Ayakkabın ne?! Terlik mi?! UZAK DUR!", "Folyo şapkan yok mu?! Tehlikedesin!"], "selam_orta": ["Merhaba. Terlik giymiyorsun, değil mi?", "Selam... ayaklarını görebilir miyim? Tamam."], "selam_iyi": ["Merhaba! Terliğe bakabiliyorum artık, uzaktan.", "Selam, folyo şapkamı yeniledim, moda için."],
	 "cevap_deli": ["TERLİK! Her soru bir terlik!", "Işık açılınca ruhum kaçıyor! Mutfağa!", "Folyo dalgaları kesiyor, sizi duyamıyorum!"], "cevap_orta": ["Çocukken üstüme terlik fırlattılar Balmis Hanım...", "Belki terlik de benden korkuyordur.", "Işık açılınca kaçmak... bir refleks sanırım."], "cevap_iyi": ["Terlik sadece bir ayakkabı, onu bana fırlatan el korkutucuydu.", "Işıkta durabiliyorum artık, bakın!", "Gömleğimi çıkarmayı düşünebiliriz bence."],
	 "oyuncu_deli": "İyiyim kanka, grip olmuşum herhalde. Bu gömlek mi? Grip için. Folyo da grip için.", "oyuncu_orta": "Merhaba. Bu gömlek rahat aslında. Terlikten koruyor.", "oyuncu_iyi": "Bir terliğe dokundum dün. Hayatta kaldım. Balmis Hanım'a borçluyum.",
	 "sakin": ["Burada terlik yok... burada terlik yok... tamam.", "Folyo şapkam yerinde mi? Evet. Sakinim."], "balmis": ["Balmis Hanım terlik giymiyor, ona güveniyorum.", "Gömleği o bağlamadı, o çözecek."]}]

const SORULAR: = ["Bugün kendini nasıl hissediyorsun?", "Annenle ilişkin nasıldı, anlat bakalım.", "Işık açılınca neden kaçıyorsun?",
	"Gece mutfağa inmeyi bırakabildin mi?", "Rüyanda yine terliği mi gördün?", "Bağırmak sana ne hissettiriyor?",
	"Kendini bir insan olarak hayal edebiliyor musun?", "Bu hafta kaç kere lülüledin?", "Seni en çok ne sakinleştiriyor?",
	"Bir böcek olarak en büyük korkun ne?", "Kalabalıkta mı daha iyisin, yalnızken mi?", "Antenlerin titriyor, neden gerginsin?"]
const YORUM_DELI: = ["Hmm... not alıyorum: hâlâ tam deli. Çok güzel!", "Yarın aynı saatte. Bağırmaya devam, ben dinliyorum.", "Bu vaka beni bile şaşırttı. Harika."]
const YORUM_ORTA: = ["İlerliyoruz! Yarın bir adım daha.", "Gördün mü? Bağırmadan da konuşabiliyorsun.", "Bugün iyiydin. Ödül olarak bir papatya çayı."]
const YORUM_IYI: = ["Neredeyse taburcu! Ama acele etme, burası güzel.", "Seninle gurur duyuyorum. Gerçekten.", "Bu gidişle beni işsiz bırakacaksın!"]

var main: Node
var balmis: IndoorPerson
var hastalar: Array = []          # Hamambocegi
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
		for p in oda["nokta"]:
			pts.append(W(p))
		var h: = Hamambocegi.new()
		main.add_child(h)
		h.global_position = pts[0]
		h.setup(main, d, pts)
		h.said.connect(_on_said)
		hastalar.append(h)
	if balmis:
		balmis.said.connect(func(who, t): _on_said(who, t))
		balmis.ext_hv = 0.0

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

func _process(delta: float) -> void:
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
