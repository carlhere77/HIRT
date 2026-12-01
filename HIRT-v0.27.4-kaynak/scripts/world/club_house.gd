class_name ClubHouse
extends RefCounted
## v0.82.0: Kulüp evi — Blender'da modellenen bina ve iç donanım (anim_blender/kulup_evi_kur.py →
## assets/models/kulup_evi/*.glb). "ke_renk" / "ke_renk2" malzemeleri kulübün iki rengine boyanır.
## Kapıdan (rampa ve saçaklı giriş) ortadaki koridora girilir; koridorun iki yanında:
##   sol ön  : KANTİN — mermer tezgâh, soğuk teşhir vitrini (poğaça/simit/tost), kasa, semaver, içecek dolabı,
##             atıştırmalık rafları, televizyon, dört sandalyeli masalar
##   sol arka: SOYUNMA ODASI — numaralı dolaplar, bank (ayakkabılık, çanta), askıda formalar, iki bölmeli duş, lavabo-ayna
##   sağ ön  : TAKTİK ODASI — sahası çizili taktik tahtası (4-4-2 mıknatısları, pas okları), sandalye sıraları, kürsü, TV
##   sağ arka: BAŞKAN ODASI (makam masası, deri koltuklar, kupa dolabı, arma) ve TEKNİK DİREKTÖR ODASI
##             (dizüstü + monitörlü masa, ekipman rafı, küçük taktik tahtası, kanepe ve sehpa)
## Dışarıda: taş kaplama, kulüp renginde bant, çatıda güneş enerjili su ısıtıcısı, klima üniteleri, bank, saksılar, bayrak.
## Kişiler ve etkileşimler: ClubHouses (çalışma anı). Yazılar (tabela, oda adları, menü, dolap/forma numaraları) Label3D.

const HW: = 9.0
const HD: = 6.5
const H: = 3.2
const CW: = 1.1
const FL: = 0.2
const DIR: = "res://assets/models/kulup_evi/"

static var _w
static var _o: Vector3
static var _yaw: float
static var _cache: Dictionary = {}

static func L(v: Vector3) -> Vector3:
	return _o + v.rotated(Vector3.UP, _yaw)

## kulüp renklerine boyanmış model (ad + kulüp başına önbellekli)
static func model(nm: String, kc: Color, kc2: Color) -> ArrayMesh:
	var key: = "%s_%s_%s" % [nm, kc.to_html(false), kc2.to_html(false)]
	if _cache.has(key):
		return _cache[key]
	var path: = DIR + nm + ".glb" if not nm.begins_with("res://") else nm
	var src: ArrayMesh = ShopInteriors.glb_mesh(path)
	if src == null:
		return null
	var am: ArrayMesh = src
	var copied: = false
	for si in src.get_surface_count():
		var mt: Material = src.surface_get_material(si)
		if mt == null or not (mt is BaseMaterial3D):
			continue
		var base: String = mt.resource_name.get_slice(".", 0)
		var col: = Color(0, 0, 0, 0)
		if base in ["ke_altin", "ke_gumus", "ke_bronz"]:
			# iç mekânda yansıyacak ortam az: tam metal griye döner; yarı metal + renkli kalsın
			if not copied:
				am = src.duplicate()
				copied = true
			var mg: = (mt as BaseMaterial3D).duplicate() as BaseMaterial3D
			mg.metallic = 0.55
			mg.roughness = 0.3
			mg.metallic_specular = 0.8
			am.surface_set_material(si, mg)
			continue
		if base == "ke_renk" or base == "y_koltuk":
			col = kc
		elif base == "ke_renk2":
			col = kc2
		if col.a > 0.0:
			if not copied:
				am = src.duplicate()
				copied = true
			var m2: = (mt as BaseMaterial3D).duplicate() as BaseMaterial3D
			m2.albedo_color = col
			am.surface_set_material(si, m2)
	_cache[key] = am
	return am

## model yerleştir: p yerel konum (taban), y yerel dönüş; col: çarpışma kutusu boyutu (yerel, tabandan yukarı) ya da ZERO
static func put(nm: String, kc: Color, kc2: Color, p: Vector3, y: float, col: Vector3 = Vector3.ZERO, sc: Vector3 = Vector3.ONE, vis: float = 45.0) -> MeshInstance3D:
	var am: = model(nm, kc, kc2)
	if am == null:
		return null
	var mi: = MeshInstance3D.new()
	mi.mesh = am
	mi.position = _w.fp(L(p))
	mi.rotation.y = _w.fyaw(_yaw + y)
	mi.scale = sc
	if vis > 0.0:
		mi.visibility_range_end = vis
		mi.visibility_range_end_margin = 4.0
	_w.geo_root.add_child(mi)
	if col != Vector3.ZERO:
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = col
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, _yaw + y), _w.fp(L(p + Vector3(0, col.y * 0.5, 0))))
		_w._static_body.add_child(cs)
	return mi

## modelin kendi noktası → evin yerel ekseni
static func at(p: Vector3, y: float, q: Vector3) -> Vector3:
	return p + q.rotated(Vector3.UP, y)

static func lbl(text: String, c: Vector3, size: int, col: Color, y: float = 0.0, outline: int = 6) -> Label3D:
	var l: Label3D = _w.label(text, L(c), size, col, _yaw + y, outline)
	l.visibility_range_end = 40.0
	return l

static func light(c: Vector3, rng_m: float = 6.5, e: float = 1.0) -> void:
	var l: = InteriorBuilder.omni(_w, L(c), rng_m, e, Color(1.0, 0.96, 0.88))
	if l:
		l.distance_fade_enabled = true
		l.distance_fade_begin = 40.0
		l.distance_fade_length = 10.0
		l.shadow_enabled = false

static func crest(club: Dictionary, c: Vector3, y: float, px: float) -> void:
	var sp: = Sprite3D.new()
	sp.texture = load("res://assets/models/kulup/arma_%s.png" % club["id"])
	sp.pixel_size = px
	sp.double_sided = false
	sp.position = _w.fp(L(c))
	sp.rotation.y = _w.fyaw(_yaw + y)
	sp.visibility_range_end = 60.0
	_w.geo_root.add_child(sp)

static func _cbox(size: Vector3, c: Vector3, pitch: float = 0.0) -> void:
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, _w.fyaw(_yaw)) * Basis(Vector3.RIGHT, pitch), _w.fp(L(c)))
	_w._static_body.add_child(cs)

## v0.84.0: bina çarpışması sade kutularla (eski üçgen örgü kapı pervazlarında, zemin kaplaması eklerinde ve
## koridor şeritlerinde takılıyordu): tek parça zemin (y 0,2), giriş sahanlığı + rampa, duvarlar yalnız kapı boşluklu.
static func _shell_collision() -> void:
	const WT: = 0.24
	const IT: = 0.12
	const TOP: = 3.5
	# tek parça zemin: ev + giriş sahanlığı (pürüzsüz, ek yeri yok)
	_cbox(Vector3(2 * HW + 0.6, 0.2, 2 * HD + 0.6 + 0.9), Vector3(0, 0.1, 0.45))
	# rampa: sahanlık ucundan (z HD+1,2, y 0,2) yere (z HD+3,25, y 0)
	var ang: = atan2(0.2, 2.05)
	_cbox(Vector3(3.5, 0.2, 2.1), Vector3(0, 0.1 - 0.1 / cos(ang), HD + 2.22), ang)
	# dış duvarlar (pencereler geçilmez; yalnız ön kapı boşluğu x −0,75…0,75)
	_cbox(Vector3(HW - 0.75 + WT * 0.5, TOP, WT), Vector3(-(0.75 + HW + WT * 0.5) * 0.5, TOP * 0.5, HD))
	_cbox(Vector3(HW - 0.75 + WT * 0.5, TOP, WT), Vector3((0.75 + HW + WT * 0.5) * 0.5, TOP * 0.5, HD))
	_cbox(Vector3(2 * HW + WT, TOP, WT), Vector3(0, TOP * 0.5, -HD))
	_cbox(Vector3(WT, TOP, 2 * HD), Vector3(-HW, TOP * 0.5, 0))
	_cbox(Vector3(WT, TOP, 2 * HD), Vector3(HW, TOP * 0.5, 0))
	# iç duvarlar: kapı boşlukları 1,0 m (pervazın iç yüzü ile aynı)
	var walls: = [["z", -CW, -HD, HD, [3.0, -3.5]], ["z", CW, -HD, HD, [3.0, -4.6, -1.4]],
		["x", 0.0, -HW, -CW, []], ["x", 0.0, CW, HW, []], ["x", -3.0, CW, HW, []]]
	for wl in walls:
		var holes: Array = (wl[4] as Array).duplicate()
		holes.sort()
		var a0: float = wl[2]
		for hc in holes:
			var e: float = float(hc) - 0.5
			if e > a0 + 0.02:
				_wseg(wl[0], wl[1], a0, e, IT)
			a0 = float(hc) + 0.5
		if float(wl[3]) > a0 + 0.02:
			_wseg(wl[0], wl[1], a0, wl[3], IT)

static func _wseg(axis: String, fixed: float, a0: float, a1: float, t: float) -> void:
	if axis == "z":
		_cbox(Vector3(t, 3.1, a1 - a0), Vector3(fixed, 0.2 + 1.55, (a0 + a1) * 0.5))
	else:
		_cbox(Vector3(a1 - a0, 3.1, t), Vector3((a0 + a1) * 0.5, 0.2 + 1.55, fixed))

static func build(w, ci: int, o: Vector3, yaw: float) -> void:
	_w = w
	_o = o
	_yaw = yaw
	var club: Dictionary = FootballClubs.CLUBS[ci]
	var kc: Color = club["ev"][0]
	var kc2: Color = club["ev"][1]
	var info: = {"club": ci, "o": o, "yaw": yaw}
	# ---------------------------------------------------------------- bina kabuğu (çarpışma: üçgen örgü)
	var shell: = put("kulup_evi_kabuk", kc, kc2, Vector3.ZERO, 0.0, Vector3.ZERO, Vector3.ONE, 0.0)
	if shell == null:
		push_warning("kulüp evi modeli bulunamadı")
		return
	_shell_collision()
	# tabela (saçak alnı) ve armalar
	lbl("%s KULÜP EVİ" % club["kisa"], Vector3(0, 2.84, HD + 2.27), 30, Color(1, 1, 1), 0.0, 8).visibility_range_end = 90.0
	lbl("Kuruluş %d" % club["kurulus"], Vector3(0, 2.52, HD + 2.28), 14, kc2, 0.0, 4).visibility_range_end = 60.0
	for sx in [-2.55, 2.55]:
		crest(club, Vector3(sx, 2.05, HD + 0.16), 0.0, 0.0017)
	put("kulup_bayragi", kc, kc2, Vector3(-HW - 1.6, 0, HD + 1.2), 0.0, Vector3(0.5, 6.6, 0.5), Vector3.ONE, 120.0)
	# oda tabelaları (koridor duvarlarında, kapıların üstünde)
	lbl("KANTİN", Vector3(-CW + 0.07, 2.45, 3.0), 20, kc, PI * 0.5)
	lbl("SOYUNMA ODASI", Vector3(-CW + 0.07, 2.45, -3.5), 20, kc, PI * 0.5)
	lbl("TAKTİK ODASI", Vector3(CW - 0.07, 2.45, 3.0), 20, kc, -PI * 0.5)
	lbl("KULÜP BAŞKANI", Vector3(CW - 0.07, 2.45, -1.4), 18, kc, -PI * 0.5)
	lbl("TEKNİK DİREKTÖR", Vector3(CW - 0.07, 2.45, -4.6), 18, kc, -PI * 0.5)
	# koridor sonu: kupa vitrini ve başlık
	put("kupa_dolabi", kc, kc2, Vector3(0, FL, -HD + 0.36), 0.0, Vector3(2.0, 1.8, 0.42), Vector3(0.9, 0.9, 0.9))
	lbl("ŞAMPİYONLUKLARIMIZ", Vector3(0, 2.25, -HD + 0.14), 16, kc)
	for z in [0.0, 4.2, -4.2]:
		light(Vector3(0, 2.9, z), 4.5, 0.7)
	_kantin(info, club, kc, kc2)
	_soyunma(info, club, kc, kc2)
	_taktik(info, club, kc, kc2)
	_ofisler(info, club, kc, kc2)
	info["kapi"] = L(Vector3(0, 0.1, HD + 1.0))
	if not w.points.has("kulup_evleri"):
		w.points["kulup_evleri"] = []
	(w.points["kulup_evleri"] as Array).append(info)

# ------------------------------------------------------------------ KANTİN (x -9..-1.1, z 0..6.5)
static func _kantin(info: Dictionary, club: Dictionary, kc: Color, kc2: Color) -> void:
	var cz: = 1.35
	put("kantin_tezgah", kc, kc2, Vector3(-5.6, FL, cz), 0.0, Vector3(4.66, 1.0, 0.7))
	put("semaver", kc, kc2, Vector3(-3.75, FL + 1.01, cz - 0.05), 0.0)
	put("buzdolabi", kc, kc2, Vector3(-8.35, FL, 0.45), 0.0, Vector3(0.8, 1.95, 0.65))
	put("atistirmalik_rafi", kc, kc2, Vector3(-6.4, FL, 0.21), 0.0)
	put("duvar_tv", kc, kc2, Vector3(-HW + 0.13, FL + 1.85, 1.9), PI * 0.5)
	for p in [Vector3(-7.3, FL, 3.5), Vector3(-5.0, FL, 4.9), Vector3(-2.9, FL, 5.3)]:
		put("kantin_masa", kc, kc2, p, 0.25 if p.x > -6.0 else 0.0, Vector3(0.9, 0.76, 0.9))
	# menü panosu (yazı: Label3D) tezgâhın sağında duvarda
	var mb: = Vector3(-2.35, 1.95, 0.08)
	_w.box(Vector3(1.5, 1.05, 0.04), L(mb), Tex.color_mat(Color(0.1, 0.1, 0.11), 0.6), false, _yaw)
	_w.box(Vector3(1.56, 0.08, 0.05), L(mb + Vector3(0, 0.55, 0)), Tex.color_mat(kc, 0.5), false, _yaw)
	lbl("KANTİN", mb + Vector3(0, 0.38, 0.03), 18, kc2, 0.0, 4)
	lbl("Çay ........ 5 ₺\nTost · Simit · Poğaça\nAyran · Kola · Su\nCips · Çikolata · Enerji", mb + Vector3(0, -0.08, 0.03), 13, Color(1, 0.95, 0.78), 0.0, 3)
	light(Vector3(-6.6, 2.9, 3.2), 6.0, 1.0)
	light(Vector3(-3.4, 2.9, 3.2), 6.0, 0.9)
	info["kantinci"] = L(Vector3(-4.45, FL, 0.85))
	info["kantinci_yaw"] = _yaw
	info["kantin_tezgah"] = L(Vector3(-5.6, 1.0, cz + 0.75))
	info["kantin_masalar"] = [L(Vector3(-7.3, FL, 4.1)), L(Vector3(-5.0, FL, 5.5)), L(Vector3(-2.9, FL, 5.9))]

# ------------------------------------------------------------------ SOYUNMA ODASI (x -9..-1.1, z -6.5..0)
static func _soyunma(info: Dictionary, club: Dictionary, kc: Color, kc2: Color) -> void:
	var sy: = 0.93   # dolaplar arka duvardaki yüksek pencerenin altında kalsın
	for k in 2:
		var p: = Vector3(-7.25 + k * 3.05, FL, -HD + 0.38)
		put("dolap_sirasi", kc, kc2, p, 0.0, Vector3(3.0, 2.05, 0.5), Vector3(1, sy, 1))
		for j in 5:
			lbl(str(k * 5 + j + 1), p + Vector3(-1.2 + j * 0.6, (0.12 + 1.95 * 0.78) * sy, 0.25), 16, Color(0.1, 0.1, 0.1), 0.0, 0)
	put("soyunma_banki", kc, kc2, Vector3(-4.8, FL, -3.5), 0.0, Vector3(2.4, 0.5, 0.42))
	put("dus_bolmesi", kc, kc2, Vector3(-HW + 1.02, FL, -4.25), PI * 0.5, Vector3.ZERO, Vector3(1, 0.92, 1))
	put("lavabo_ayna", kc, kc2, Vector3(-CW - 0.32, FL, -1.6), -PI * 0.5, Vector3(1.6, 0.9, 0.5))
	var jp: = Vector3(-5.0, FL, -0.1)
	put("forma_askisi", kc, kc2, jp, PI)
	var nums: = [10, 4, 7, 0, 9, 1]
	for k in 6:
		if nums[k] == 0:
			continue
		lbl(str(nums[k]), at(jp, PI, Vector3(-1.25 + k * 0.5, 1.72, 0.095)), 20, kc2, PI, 4)
	lbl("Kazanırsak hep beraber, kaybedersek hep beraber!", Vector3(-5.0, 2.62, -0.08), 14, kc, PI, 4)
	light(Vector3(-6.6, 2.9, -3.2), 6.0, 1.0)
	light(Vector3(-3.4, 2.9, -3.2), 6.0, 0.9)
	info["soyunma"] = L(Vector3(-5.0, FL, -2.4))

# ------------------------------------------------------------------ TAKTİK ODASI (x 1.1..9, z 0..6.5)
static func _taktik(info: Dictionary, club: Dictionary, kc: Color, kc2: Color) -> void:
	put("taktik_tahtasi", kc, kc2, Vector3(HW - 0.14, FL, 3.2), -PI * 0.5)
	lbl("MAÇ PLANI · 4-4-2 · KANATLARDAN BİNDİR · ÖNDE BASKI", Vector3(HW - 0.15, 2.72, 3.2), 13, kc, -PI * 0.5, 4)
	for r in 3:
		for g in 2:
			put("sandalye_sirasi", kc, kc2, Vector3(3.6 + r * 1.15, FL, 2.25 + g * 1.9), PI * 0.5, Vector3(0.5, 0.9, 1.6))
	put("kursu", kc, kc2, Vector3(7.95, FL, 5.6), -PI * 0.5, Vector3(0.5, 1.1, 0.6))
	put("duvar_tv", kc, kc2, Vector3(6.9, FL + 1.85, 0.12), 0.0)
	light(Vector3(3.4, 2.9, 3.2), 6.0, 1.0)
	light(Vector3(6.6, 2.9, 3.2), 6.0, 1.0)
	info["taktik_tahta"] = L(Vector3(HW - 1.0, 1.0, 3.2))
	info["taktik_hoca"] = L(Vector3(7.7, FL, 2.4))
	info["taktik_hoca_yaw"] = _yaw - PI * 0.5

# ------------------------------------------------------------------ BAŞKAN (z -3..0) ve TEKNİK DİREKTÖR (z -6.5..-3)
static func _ofisler(info: Dictionary, club: Dictionary, kc: Color, kc2: Color) -> void:
	put("baskan_masasi", kc, kc2, Vector3(6.4, FL, -1.5), -PI * 0.5, Vector3(0.95, 0.78, 1.9))
	for z in [-2.1, -0.9]:
		put("berjer", kc, kc2, Vector3(4.75, FL, z), PI * 0.5, Vector3(0.8, 0.9, 0.8))
	put("kupa_dolabi", kc, kc2, Vector3(3.2, FL, -3.0 + 0.3), 0.0, Vector3(2.2, 2.0, 0.45))
	crest(club, Vector3(6.4, 2.05, -0.08), PI, 0.0016)
	lbl("%s\nKuruluş %d" % [club["ad"], club["kurulus"]], Vector3(6.4, 1.32, -0.08), 13, kc, PI, 4)
	light(Vector3(5.0, 2.9, -1.5), 5.5, 1.0)
	info["baskan"] = L(Vector3(7.25, FL, -1.5))
	info["baskan_yaw"] = _yaw - PI * 0.5
	put("td_masasi", kc, kc2, Vector3(5.0, FL, -5.0), 0.0, Vector3(1.6, 0.78, 0.8))
	put("ekipman_rafi", kc, kc2, Vector3(HW - 0.38, FL, -3.95), -PI * 0.5, Vector3(1.45, 1.9, 0.5))
	put("taktik_tahtasi", kc, kc2, Vector3(HW - 0.14, FL + 0.74, -5.7), -PI * 0.5, Vector3.ZERO, Vector3(0.5, 0.5, 1.0))
	put("kanepe_sehpa", kc, kc2, Vector3(2.5, FL, -5.95), 0.0, Vector3(2.3, 0.9, 0.9))
	light(Vector3(5.0, 2.9, -4.8), 5.5, 1.0)
	info["td"] = L(Vector3(5.0, FL, -5.65))
	info["td_yaw"] = _yaw
