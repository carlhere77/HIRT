class_name DeliHastanesi
extends RefCounted
## v0.87.0: DELİLER HASTANESİ — Sahilkent'e girişte, Bağlantı Yolu'nun hemen kuzeyinde (Çınar Sk.–Lale Sk. adası).
## Bina ve tüm iç dekor Blender'da modellendi (anim_blender/hastane_kur.py). Zemin kat iç alanı 64×48 m = 3072 m²
## (Şifa Hastanesi'nin 384 m² iç alanının tam 8 katı); 3 katlı tuğla bina, saat kulesi, 6 sütunlu revak,
## ön cephede 20 m genişliğinde anıtsal giriş açıklığı. Yerleşim, çarpışma kutuları ve ışıklar Blender'ın yazdığı
## assets/models/hastane/duzen.json'dan okunur (tek kaynak).
## Ada: x 605…695, z −227…−145. Bina x 616…680, z −206…−158 (v0.87.1: pembe-lila masal şatosu, külahlı kuleler); kaldırım hattında 22 m'lik
## çiçek saksılı kolonsuz "DELİLER HASTANESİ" kemeri. Kapıda sahibi Deli Balmis bekler (Sahilkent runtime'ı doğurur).
const DIR: = "res://assets/models/hastane/"
const O: = Vector3(648.0, 0.0, -206.0)
const ADA: = Rect2(605.0, -227.0, 90.0, 82.0)
const HL_TAVAN: = 9.0     # lobi tavanı (asılı danışma tabelası buradan sarkar)

static var _mesh: Dictionary = {}

static func mesh(nm: String) -> ArrayMesh:
	if not _mesh.has(nm):
		_mesh[nm] = ShopInteriors.glb_mesh(DIR + nm + ".glb") if ResourceLoader.exists(DIR + nm + ".glb") else null
	return _mesh[nm]

static func build(w) -> void:
	var js = JSON.parse_string(FileAccess.get_file_as_string(DIR + "duzen.json"))
	if not (js is Dictionary):
		push_warning("Deliler Hastanesi: duzen.json okunamadı")
		return
	# --- kabuk (dış cephe + iç duvarlar + döşeme + tavan)
	var shell: = MeshInstance3D.new()
	shell.mesh = mesh("hastane_kabuk")
	shell.position = O
	shell.visibility_range_end = 1400.0
	w.geo_root.add_child(shell)
	# --- çarpışma: duvarlar, sütunlar
	for b in js["duvar"]:
		YeniBolge._col(w, Vector3(b[3], b[4], b[5]), O + Vector3(b[0], b[1], b[2]))
	# --- eşyalar (MultiMesh), katı olanlara dönük kutu çarpışması
	var sizes: Dictionary = js["boyut"]
	for e in js["esya"]:
		var nm: String = e[0]
		var m: = mesh(nm)
		if m == null:
			continue
		var yaw: float = e[4]
		var p: = O + Vector3(e[1], e[2] + (0.027 if nm.begins_with("hali") else 0.0), e[3])
		var big: bool = nm in ["avize", "resepsiyon", "cesme", "tablo_kurucu"]
		w.inst("dh_" + nm, m, Transform3D(Basis(Vector3.UP, yaw), p), 260.0 if big else 120.0, big, Color.WHITE, 40.0)
		var bb: Array = sizes.get(nm, [])
		if bb.size() >= 7 and int(bb[6]) == 1 and e[2] < 0.5:
			var c: = Vector3(bb[3], bb[4], bb[5]).rotated(Vector3.UP, yaw)
			YeniBolge._col(w, Vector3(maxf(0.1, bb[0] - 0.06), bb[1], maxf(0.1, bb[2] - 0.06)), p + c, yaw)
	# --- iç ışıklar (gölgesiz, uzakta söner)
	for l in js["isik"]:
		var ol: = OmniLight3D.new()
		ol.position = O + Vector3(l[0], l[1], l[2])
		ol.omni_range = l[3]
		ol.light_energy = l[4]
		ol.light_color = Color(1.0, 0.95, 0.86)
		ol.shadow_enabled = false
		ol.distance_fade_enabled = true
		ol.distance_fade_begin = 70.0
		ol.distance_fade_length = 20.0
		w.geo_root.add_child(ol)
	_labels(w)
	_meydan(w)
	# v0.93.0: Deli Balmis kendi ofisinde (Kurucu Odası) masasının arkasında oturur
	w.points["deli_hastanesi"] = {"balmis": [O + Vector3(-26.5, 0.03, 5.8), 0.0], "giris": O + Vector3(0, 0, -12.0),
		"hemsire": [O + Vector3(-17.8, 0.03, 7.4), PI], "resepsiyon": [O + Vector3(0, 0.03, 15.0), PI]}
	w.shop_labels["Deliler Hastanesi"] = O + Vector3(0, 0, 10)

static func _labels(w) -> void:
	w.label("DELİLER HASTANESİ", O + Vector3(0, 8.62, -0.32), 120, Color(1, 1, 1), PI, 8).visibility_range_end = 600.0
	w.label("♥ HOŞ GELDİNİZ ♥", O + Vector3(0, 4.45, -0.4), 48, Color(0.95, 0.45, 0.6), PI, 4).visibility_range_end = 120.0
	# v0.87.3: iç yazılar artık gerçek tabela: kapı üstlerinde altın çerçeveli koyu yeşil duvar panoları, koridorda
	# tavandan zincirle asılı çift yüzlü yön tabelaları, danışmanın üstünde büyük bilgi tabelası (modeller Blender'da).
	# [yazı, konum, yazının baktığı yön (yaw), tür]
	var tab: = [
		["KURUCU ODASI", Vector3(-26.5, 2.95, 18.19), 0.0, "duvar"], ["HEMŞİRE · İLAÇ", Vector3(-17.5, 2.95, 18.19), 0.0, "duvar"],
		["YEMEKHANE", Vector3(23.0, 3.15, 18.19), 0.0, "duvar"],
		["KOĞUŞ A · ERKEK", Vector3(-22.0, 3.05, 21.81), PI, "duvar"], ["ERGOTERAPİ SALONU", Vector3(-4.0, 3.35, 21.81), PI, "duvar"],
		["TERAPİ", Vector3(10.0, 2.95, 21.81), PI, "duvar"], ["KOĞUŞ B · KADIN", Vector3(24.0, 3.05, 21.81), PI, "duvar"],
		["HEMŞİRE · İLAÇ", Vector3(-13.81, 3.55, 9.0), PI * 0.5, "duvar"], ["YEMEKHANE", Vector3(13.81, 3.75, 9.0), -PI * 0.5, "duvar"],
		["YASTIKLI ODALAR", Vector3(-4.0, 2.85, 33.81), PI, "duvar"], ["MUAYENE", Vector3(10.0, 2.95, 34.81), PI, "duvar"],
		["DANIŞMA", Vector3(0, HL_TAVAN, 13.2), PI, "danisma"],
		["← KOĞUŞ A · ERGOTERAPİ    TERAPİ · KOĞUŞ B →", Vector3(0, 5.0, 18.6), PI, "asili"],
		["KOĞUŞ A · KURUCU · HEMŞİRE", Vector3(-20.0, 5.0, 20.0), PI * 0.5, "asili"],
		["KOĞUŞ B · TERAPİ · YEMEK", Vector3(20.0, 5.0, 20.0), -PI * 0.5, "asili"]]
	var txt_col: = Color(1.0, 0.93, 0.78)
	# v0.88.0: yazı tabelaya sığsın: yazının gerçek genişliği ölçülür; pano o kadar genişletilir (koridora/duvara
	# sığacak kadar), yine de sığmazsa yazı küçültülür. [boş alan genişliği (m), yazı boyu, en çok genişleme]
	var fit: = {"duvar": [1.6, 34, 1.5], "asili": [2.3, 22, 1.3], "danisma": [2.4, 58, 1.25]}
	for t in tab:
		var ly: float = t[2]
		var p: Vector3 = O + (t[1] as Vector3)
		var kind: String = t[3]
		var room: float = fit[kind][0]
		var fs: int = fit[kind][1]
		var tw: float = _text_w(t[0], fs)
		var sx: float = clampf((tw + 0.12) / room, 1.0, float(fit[kind][2]))
		if tw > room * sx - 0.08:
			fs = maxi(12, int(floor(fs * (room * sx - 0.08) / tw)))
		var mi: = MeshInstance3D.new()
		mi.mesh = mesh("tabela_" + kind)
		mi.position = p
		mi.rotation.y = ly + PI      # modelin ön yüzü −z; yazı +z'ye bakar
		mi.scale = Vector3(sx, 1, 1)
		mi.visibility_range_end = 70.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.geo_root.add_child(mi)
		var fwd: = Vector3(0, 0, 1).rotated(Vector3.UP, ly)
		match kind:
			"duvar":
				var l: Label3D = w.label(t[0], p + fwd * 0.062 + Vector3(0, -0.005, 0), fs, txt_col, ly, 0)
				l.visibility_range_end = 45.0
			"asili":
				for sgn in [1.0, -1.0]:
					var l2: Label3D = w.label(t[0], p + Vector3(0, -1.15, 0) + fwd * sgn * 0.042, fs, txt_col, ly if sgn > 0 else ly + PI, 0)
					l2.visibility_range_end = 50.0
			"danisma":
				for sgn in [1.0, -1.0]:
					var side: Vector3 = Vector3(1, 0, 0).rotated(Vector3.UP, ly)   # bilgi rozeti bu yönde; yazı karşı yana kayar
					var l3: Label3D = w.label(t[0], p + Vector3(0, -1.95, 0) + fwd * sgn * 0.052 - side * 0.42 * sx, fs, txt_col, ly if sgn > 0 else ly + PI, 0)
					l3.visibility_range_end = 60.0

## Label3D yazısının metre cinsinden genişliği (pixel_size 0.01, varsayılan yazı tipi)
static func _text_w(txt: String, fs: int) -> float:
	var f: Font = ThemeDB.fallback_font
	return f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.01

## önündeki meydan: taş döşeme, iki yanda ağaç sırası ve lambalar, kaldırım hattında 22 m'lik iki pilonlu giriş kapısı
static func _meydan(w) -> void:
	var stone: = Tex.color_mat(Color(0.78, 0.74, 0.66), 0.85)
	var stone_d: = Tex.color_mat(Color(0.55, 0.5, 0.44), 0.85)
	# meydan döşemesi (ada içi, binanın önü ve yanları) — arsa zemininin 4 cm üstü
	# (revak döşemesi binanın kendi mermeri: x 634…662, z −214.4…−206 — üst üste binmesin)
	w.box(Vector3(84.0, 0.04, 9.6), Vector3(650.0, 0.02, -219.2), stone, false)
	w.box(Vector3(25.8, 0.04, 8.4), Vector3(620.9, 0.02, -210.2), stone, false)
	w.box(Vector3(29.8, 0.04, 8.4), Vector3(677.1, 0.02, -210.2), stone, false)
	for k in 5:
		w.box(Vector3(84.0, 0.008, 0.12), Vector3(650.0, 0.046, -223.0 + k * 2.0), stone_d, false)
	w.box(Vector3(6.0, 0.04, 48.0), Vector3(611.0, 0.02, -182.0), stone, false)
	w.box(Vector3(10.0, 0.04, 48.0), Vector3(687.0, 0.02, -182.0), stone, false)
	w.box(Vector3(84.0, 0.04, 10.0), Vector3(650.0, 0.02, -153.0), stone, false)
	for x in [612.0, 620.0, 628.0, 668.0, 676.0, 684.0]:
		YeniBolge._tree(w, Vector3(x, 0, -218.5))
	for x in [624.0, 672.0]:
		YeniBolge._lamp(w, Vector3(x, 0, -216.0), 0.0)
	# v0.87: kolonsuz tatlı giriş kemeri (Blender: hastane_kapi) — 22 m açıklık, iki çiçek saksısından yükselen basık kemer
	var gz: = -224.6
	var gate: = MeshInstance3D.new()
	gate.mesh = mesh("hastane_kapi")
	gate.position = Vector3(648.0, 0.0, gz)
	gate.visibility_range_end = 600.0
	w.geo_root.add_child(gate)
	for s in [-1.0, 1.0]:
		YeniBolge._col(w, Vector3(2.3, 1.3, 2.3), Vector3(648.0 + s * 11.5, 0.65, gz))
	for sgn in [-1.0, 1.0]:
		w.label("DELİLER HASTANESİ", Vector3(648.0, 4.88, gz + sgn * 0.15), 64, Color(1, 1, 1), 0.0 if sgn > 0 else PI, 6).visibility_range_end = 300.0
	for s in [-1.0, 1.0]:
		var l: = OmniLight3D.new()
		l.position = Vector3(648.0 + s * 10.6, 2.1, gz - 0.6)
		l.light_color = Color(1.0, 0.85, 0.65)
		l.light_energy = 0.0
		l.omni_range = 9.0
		l.visible = false
		l.distance_fade_enabled = true
		l.distance_fade_begin = 140.0
		w.geo_root.add_child(l)
		w.night_lights.append(l)
