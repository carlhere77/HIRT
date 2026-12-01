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
	w.points["deli_hastanesi"] = {"balmis": [O + Vector3(0, 0.03, -3.4), PI], "giris": O + Vector3(0, 0, -12.0),
		"hemsire": [O + Vector3(-17.8, 0.03, 7.4), PI], "resepsiyon": [O + Vector3(0, 0.03, 15.0), PI]}
	w.shop_labels["Deliler Hastanesi"] = O + Vector3(0, 0, 10)

static func _labels(w) -> void:
	w.label("DELİLER HASTANESİ", O + Vector3(0, 8.62, -0.32), 120, Color(1, 1, 1), PI, 8).visibility_range_end = 600.0
	w.label("Kurucu ve Sahibi: DELİ BALMİS", O + Vector3(0, 8.0, -0.32), 34, Color(1.0, 0.92, 0.96), PI, 4).visibility_range_end = 200.0
	w.label("♥ HOŞ GELDİNİZ ♥", O + Vector3(0, 4.45, -0.4), 48, Color(0.95, 0.45, 0.6), PI, 4).visibility_range_end = 120.0
	# iç tabelalar
	var tab: = [["KURUCU ODASI", Vector3(-26.5, 2.75, 17.8), 0.0], ["HEMŞİRE · İLAÇ", Vector3(-17.5, 2.75, 17.8), 0.0],
		["YEMEKHANE", Vector3(23.0, 2.95, 17.8), 0.0], ["KOĞUŞ A · ERKEK", Vector3(-22.0, 2.85, 21.8), PI],
		["ETKİNLİK SALONU", Vector3(-4.0, 3.15, 21.8), PI], ["TERAPİ", Vector3(10.0, 2.75, 21.8), PI],
		["KOĞUŞ B · KADIN", Vector3(24.0, 2.85, 21.8), PI], ["YASTIKLI ODALAR · SESSİZ OLUN", Vector3(-4.0, 2.6, 37.8), PI],
		["MUAYENE", Vector3(10.0, 2.75, 35.2), 0.0], ["DANIŞMA", Vector3(0, 1.75, 12.2), PI],
		["KURUCUMUZ DELİ BALMİS", Vector3(0, 4.75, 17.7), PI]]
	for t in tab:
		w.label(t[0], O + (t[1] as Vector3), 30, Color(0.12, 0.2, 0.18), t[2], 0).visibility_range_end = 45.0
	w.label("← KURUCU ODASI · HEMŞİRE     YEMEKHANE →", O + Vector3(0, 3.6, 17.7), 26, Color(0.12, 0.2, 0.18), PI, 0).visibility_range_end = 40.0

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
		w.box(Vector3(84.0, 0.006, 0.12), Vector3(650.0, 0.043, -223.0 + k * 2.0), stone_d, false)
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
