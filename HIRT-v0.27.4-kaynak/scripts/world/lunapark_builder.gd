class_name LunaparkBuilder
extends RefCounted
## v0.91.0: HIRT LUNAPARK — Sahilkent'in güney rıhtımından (z −352) denize uzanan 180 × 120 m'lik ahşap iskele üstünde
## sahil lunaparkı. Doğu Bulvarı'nın (x 890) tam ucunda; bulvardan bakınca giriş kapısı ve arkasında dev dönme dolap görünür.
## Yerleşim (Godot dünya koordinatı, güverte üstü y = 0.12):
##   giriş kapısı (890, −356.5) · fıskiye meydanı (890, −400) · dönme dolap (890, −455)
##   batı: atlıkarınca (848, −384), çarpışan arabalar (838, −428), zincirli salıncak (845, −458), Deniz Kafe (813, −392)
##   doğu: korsan gemisi (936, −382), mini hız treni "Deniz Ejderi" (944, −436), oyun standları (912–950, −391)
##   ana aks (x 890) iki yanında: pamuk şeker, dondurma, mısır arabası / oyuncakçı, hediyelik, fotoğraf alanı
## Modeller ve animasyonlar Blender'da üretildi (anim_blender/lp_*.py → assets/models/lunapark/*.glb);
## binme, kamera, ışık, ses ve ziyaretçi yaşamı Lunapark (scripts/systems/lunapark.gd) çalışma zamanında yönetilir.

const X0: = 800.0
const X1: = 980.0
const Z0: = -472.0     # güney (deniz) ucu
const Z1: = -352.0     # rıhtım
const Y: = 0.12        # güverte üstü
const GATE: = Vector3(890.0, Y, -356.5)
const DIR: = "res://assets/models/lunapark/"

## alet → [glb, konum, yaw]
const RIDES: = {
	"dolap": ["ferris_wheel", Vector3(890.0, Y, -455.0), 0.0],
	"atli": ["carousel", Vector3(848.0, Y, -384.0), PI],
	"carpisan": ["bumper_pavilion", Vector3(838.0, Y, -428.0), 0.0],
	"salincak": ["swing_ride", Vector3(845.0, Y, -458.0), 0.0],
	"korsan": ["pirate_ship", Vector3(936.0, Y, -382.0), PI],
	"tren": ["mini_coaster", Vector3(944.0, Y, -436.0), 0.0],
	"giris": ["gate", GATE, 0.0],
}

## [glb, konum, yaw, çarpışma kutusu boyutu (yerel), kutu merkezi (yerel)]
const STANDS: = [
	["pamuk_seker", Vector3(879.0, Y, -368.0), PI * 0.5, Vector3(2.6, 2.4, 1.4), Vector3(0, 1.2, 0)],
	["dondurma", Vector3(879.5, Y, -380.0), PI * 0.5, Vector3(2.7, 2.7, 2.3), Vector3(0, 1.35, 0)],
	["misir_arabasi", Vector3(880.5, Y, -391.0), PI * 0.5, Vector3(1.6, 1.9, 1.1), Vector3(0, 0.95, 0)],
	["oyuncakci", Vector3(902.5, Y, -368.0), - PI * 0.5, Vector3(5.1, 3.5, 3.7), Vector3(0, 1.75, 0)],
	["hediyelik", Vector3(902.5, Y, -380.0), - PI * 0.5, Vector3(5.1, 3.5, 3.7), Vector3(0, 1.75, 0)],
	["foto_alani", Vector3(899.0, Y, -391.5), - PI * 0.5, Vector3(3.2, 0.4, 1.6), Vector3(0, 0.2, 0)],
	["oyun_balon", Vector3(912.0, Y, -391.0), PI, Vector3(3.5, 3.3, 2.2), Vector3(0, 1.6, 0)],
	["oyun_halka", Vector3(918.5, Y, -391.0), PI, Vector3(3.5, 3.3, 2.2), Vector3(0, 1.6, 0)],
	["oyun_ordek", Vector3(951.0, Y, -391.0), PI, Vector3(3.5, 3.3, 2.2), Vector3(0, 1.6, 0)],
	["kafe", Vector3(814.0, Y, -392.0), - PI * 0.5, Vector3(4.1, 3.0, 3.1), Vector3(0, 1.5, 0)],
	["cesme", Vector3(890.0, Y, -400.0), 0.0, Vector3(6.6, 0.6, 6.6), Vector3(0, 0.3, 0)],
]

## yolcu taşıyan aletlerin çarpışma kutuları (yerel): [boyut, merkez]
const RIDE_COL: = {
	"dolap": [[Vector3(7.0, 1.4, 5.6), Vector3(0, 0.7, 0)], [Vector3(2.2, 2.6, 2.0), Vector3(5.6, 1.3, -3.2)],
		[Vector3(1.8, 3.0, 1.8), Vector3(-8.6, 1.5, -4.9)], [Vector3(1.8, 3.0, 1.8), Vector3(8.6, 1.5, -4.9)],
		[Vector3(1.8, 3.0, 1.8), Vector3(-8.6, 1.5, 4.9)], [Vector3(1.8, 3.0, 1.8), Vector3(8.6, 1.5, 4.9)]],
	"atli": [[Vector3(16.0, 1.2, 16.0), Vector3(0, 0.6, 0)]],     # alçak: kamera kolu tavana takılmasın
	"salincak": [[Vector3(2.0, 8.0, 2.0), Vector3(0, 4.0, 0)], [Vector3(12.0, 1.1, 0.3), Vector3(0, 0.55, -7.0)]],
	"korsan": [[Vector3(13.0, 1.0, 7.6), Vector3(0, 0.5, 0)], [Vector3(1.4, 4.0, 1.4), Vector3(-6.8, 2.0, -4.4)],
		[Vector3(1.4, 4.0, 1.4), Vector3(6.8, 2.0, -4.4)], [Vector3(1.4, 4.0, 1.4), Vector3(-6.8, 2.0, 4.4)],
		[Vector3(1.4, 4.0, 1.4), Vector3(6.8, 2.0, 4.4)], [Vector3(2.0, 2.4, 1.8), Vector3(7.8, 1.2, -3.5)]],
	"tren": [[Vector3(3.4, 1.2, 22.0), Vector3(-23.2, 0.6, 2.5)], [Vector3(54.0, 1.2, 0.3), Vector3(0, 0.6, -21.0)],
		[Vector3(0.3, 1.2, 42.0), Vector3(27.0, 0.6, 0)], [Vector3(0.3, 1.2, 42.0), Vector3(-27.0, 0.6, 0)],
		[Vector3(48.0, 1.2, 0.3), Vector3(3.0, 0.6, 21.0)]],
	"giris": [[Vector3(3.6, 9.0, 3.6), Vector3(-7.0, 4.5, 0)], [Vector3(3.6, 9.0, 3.6), Vector3(7.0, 4.5, 0)],
		[Vector3(0.3, 1.1, 1.1), Vector3(-3.0, 0.55, 0)], [Vector3(0.3, 1.1, 1.1), Vector3(-1.0, 0.55, 0)],
		[Vector3(0.3, 1.1, 1.1), Vector3(1.0, 0.55, 0)], [Vector3(0.3, 1.1, 1.1), Vector3(3.0, 0.55, 0)],
		[Vector3(0.3, 1.1, 2.4), Vector3(-5.0, 0.55, 0)], [Vector3(0.3, 1.1, 2.4), Vector3(5.0, 0.55, 0)]],
}

static var _scenes: Dictionary = {}

static func scene(nm: String) -> PackedScene:
	if not _scenes.has(nm):
		var p: String = DIR + nm + ".glb"
		_scenes[nm] = load(p) if ResourceLoader.exists(p) else null
	return _scenes[nm]

static func _put(w, nm: String, p: Vector3, yaw: float, vis: float = 260.0) -> Node3D:
	var ps: = scene(nm)
	if ps == null:
		push_warning("Lunapark: model yok %s" % nm)
		return null
	var n: Node3D = ps.instantiate()
	n.position = p
	n.rotation.y = yaw
	w.geo_root.add_child(n)
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).visibility_range_end = vis
	return n

static func _box_col(w, n: Node3D, size: Vector3, center: Vector3) -> void:
	YeniBolge._col(w, size, n.to_global(center), n.rotation.y)

static func build(w) -> void:
	var t0: = Time.get_ticks_msec()
	var deck: = Tex.pbr("lp_tahta", Vector3(1.6, 1.6, 1.6), null, 1.0)
	var karo: = Tex.pbr("lp_karo", Vector3(2.0, 2.0, 2.0), null, 1.0)
	var white: = Tex.color_mat(Color(0.95, 0.95, 0.93), 0.45)
	var pile: = Tex.pbr("concrete", Vector3(2, 2, 2), null, 1.0)
	var fascia: = Tex.color_mat(Color(0.98, 0.66, 0.74), 0.5)
	var cx: = (X0 + X1) * 0.5
	var cz: = (Z0 + Z1) * 0.5
	# --- güverte (çarpışmalı) + kenar kuşağı + kazıklar
	w.box(Vector3(X1 - X0, 0.4, Z1 - Z0), Vector3(cx, Y - 0.2, cz), deck, true)
	w.box(Vector3(X1 - X0 + 0.3, 0.45, 0.15), Vector3(cx, Y - 0.3, Z0 - 0.08), fascia, false)
	w.box(Vector3(0.15, 0.45, Z1 - Z0), Vector3(X0 - 0.08, Y - 0.3, cz), fascia, false)
	w.box(Vector3(0.15, 0.45, Z1 - Z0), Vector3(X1 + 0.08, Y - 0.3, cz), fascia, false)
	var x: = X0 + 2.0
	while x <= X1 - 1.0:
		w.cylinder(0.38, Y - 0.5 - Sea.FLOOR, Vector3(x, (Y - 0.5 + Sea.FLOOR) * 0.5, Z0 + 1.0), pile)
		x += 8.0
	var z: = Z0 + 9.0
	while z < Z1 - 2.0:
		for sx in [X0 + 1.0, X1 - 1.0]:
			w.cylinder(0.38, Y - 0.5 - Sea.FLOOR, Vector3(sx, (Y - 0.5 + Sea.FLOOR) * 0.5, z), pile)
		z += 8.0
	# --- yürüyüş yolları (pastel karo, güvertenin 1 cm üstü)
	var py: = Y + 0.012
	w.box(Vector3(10.0, 0.025, 92.0), Vector3(890.0, py, -398.0), karo, false)            # ana aks (kapı → dolap meydanı)
	w.box(Vector3(160.0, 0.025, 8.0), Vector3(890.0, py, -400.0), karo, false)            # doğu-batı aks
	w.box(Vector3(40.0, 0.025, 14.0), Vector3(890.0, py, -360.0), karo, false)            # giriş meydanı
	w.box(Vector3(48.0, 0.025, 10.0), Vector3(890.0, py, -440.0), karo, false)            # dolap meydanı
	w.box(Vector3(5.0, 0.025, 46.0), Vector3(861.0, py, -423.0), karo, false)             # salıncak yolu (pistin doğusundan)
	w.box(Vector3(14.0, 0.025, 4.0), Vector3(853.0, py, -447.5), karo, false)
	w.box(Vector3(160.0, 0.025, 5.0), Vector3(890.0, py, -468.0), karo, false)            # deniz kıyısı gezinti şeridi
	w.cylinder(9.0, 0.03, Vector3(890.0, py + 0.004, -400.0), karo)                      # fıskiye meydanı
	# --- korkuluk: batı, güney, doğu kenarları (beyaz ahşap, 1.1 m, çarpışmalı)
	_railing(w, Vector3(X0 + 0.3, Y, Z1 - 1.0), Vector3(X0 + 0.3, Y, Z0 + 0.3), white)
	_railing(w, Vector3(X0 + 0.3, Y, Z0 + 0.3), Vector3(X1 - 0.3, Y, Z0 + 0.3), white)
	_railing(w, Vector3(X1 - 0.3, Y, Z0 + 0.3), Vector3(X1 - 0.3, Y, Z1 - 1.0), white)
	# --- rıhtım tarafı pastel çit (kapı ağzı x 882–898 açık)
	var cit: = Tex.color_mat(Color(0.62, 0.86, 0.85), 0.5)
	for seg in [[X0 + 0.3, 882.0], [898.0, X1 - 0.3]]:
		_railing(w, Vector3(seg[0], Y, Z1 - 1.0), Vector3(seg[1], Y, Z1 - 1.0), cit)
	# --- aletler
	var rides: = {}
	for id in RIDES:
		var r: Array = RIDES[id]
		var n: = _put(w, str(r[0]), r[1], r[2], 700.0 if id in ["dolap", "giris"] else 320.0)
		if n == null:
			continue
		n.name = "LP_" + str(id)
		_static_pbr(n)
		rides[id] = n
		for c in RIDE_COL.get(id, []):
			_box_col(w, n, c[0], c[1])
	# --- standlar
	var stands: = {}
	for s in STANDS:
		var n: = _put(w, str(s[0]), s[1], s[2], 220.0)
		if n == null:
			continue
		_box_col(w, n, s[3], s[4])
		stands[str(s[0])] = n
	# --- dekor: banklar, lambalar, palmiyeler, saksılar, çöp kutuları, balon demetleri
	var benches: Array = []        # [oturma noktası, yaw] — ziyaretçiler oturur
	var lamps: Array = []
	# deniz kıyısı (güney) — denize bakan banklar
	for bx in [808.0, 818.0, 828.0, 862.0, 872.0, 908.0, 918.0, 958.0, 968.0]:
		var bp: = Vector3(bx, Y, -469.6)
		_deco(w, "bank", bp, PI, Vector3(1.9, 0.9, 0.7))
		benches.append([bp + Vector3(0, 0, 0.0), PI])
	# batı ve doğu kenarı — denize bakan banklar
	for bz in [-372.0, -410.0, -418.0, -446.0]:
		_deco(w, "bank", Vector3(801.8, Y, bz), - PI * 0.5, Vector3(1.9, 0.9, 0.7))
		benches.append([Vector3(801.8, Y, bz), - PI * 0.5])
	for bz in [-366.0, -372.0, -462.0]:
		_deco(w, "bank", Vector3(978.2, Y, bz), PI * 0.5, Vector3(1.9, 0.9, 0.7))
		benches.append([Vector3(978.2, Y, bz), PI * 0.5])
	# fıskiye meydanı çevresi
	for k in 6:
		var a: = TAU * (k + 0.5) / 6.0
		var bp: = Vector3(890.0 + cos(a) * 7.6, Y, -400.0 + sin(a) * 7.6)
		if absf(sin(a)) > 0.5 and absf(cos(a)) < 0.6:
			continue
		var yaw: = atan2(cos(a), sin(a)) + PI
		_deco(w, "bank", bp, yaw, Vector3(1.9, 0.9, 0.7))
		benches.append([bp, yaw])
	# lambalar: ana aks iki yanı, doğu-batı aks, kenarlar
	for lz in [-364.0, -378.0, -392.0, -410.0, -424.0, -436.0]:
		for lx in [884.6, 895.4]:
			lamps.append(Vector3(lx, Y, lz))
	for lx in [812.0, 826.0, 840.0, 856.0, 870.0, 910.0, 924.0, 938.0, 952.0, 966.0]:
		lamps.append(Vector3(lx, Y, -395.4))
		lamps.append(Vector3(lx, Y, -404.6))
	for lx in [814.0, 838.0, 864.0, 916.0, 942.0, 966.0]:
		lamps.append(Vector3(lx, Y, -466.0))
	for lp in lamps:
		_deco(w, "lamba", lp, 0.0, Vector3(0.5, 4.2, 0.5))
	# palmiyeler: kapı iki yanı, kıyı şeridi, köşeler
	for pp in [Vector3(876.0, Y, -359.0), Vector3(904.0, Y, -359.0), Vector3(804.0, Y, -356.0), Vector3(976.0, Y, -356.0),
			Vector3(804.0, Y, -467.0), Vector3(976.0, Y, -467.0), Vector3(852.0, Y, -466.0), Vector3(928.0, Y, -466.0),
			Vector3(872.0, Y, -440.0), Vector3(908.0, Y, -440.0), Vector3(806.0, Y, -430.0), Vector3(974.0, Y, -405.0)]:
		_deco(w, "palmiye", pp, randf_range(0, TAU), Vector3(1.3, 6.0, 1.3))
	# saksılar + çöp kutuları + balon demetleri
	for sp in [Vector3(881.0, Y, -361.0), Vector3(899.0, Y, -361.0), Vector3(884.0, Y, -406.0), Vector3(896.0, Y, -406.0),
			Vector3(884.0, Y, -394.0), Vector3(896.0, Y, -394.0), Vector3(860.0, Y, -397.0), Vector3(920.0, Y, -397.0)]:
		_deco(w, "saksi", sp, 0.0, Vector3(1.3, 1.0, 1.3))
	for cp in [Vector3(884.8, Y, -372.0), Vector3(895.2, Y, -386.0), Vector3(866.0, Y, -403.8), Vector3(914.0, Y, -396.2),
			Vector3(823.0, Y, -469.0), Vector3(913.0, Y, -469.0), Vector3(802.6, Y, -414.0), Vector3(977.4, Y, -369.0)]:
		_deco(w, "cop_kutusu", cp, 0.0, Vector3(0.6, 1.1, 0.6))
	# çiçek bahçeleri / dinlenme alanları (boş kalan güverte bölümleri): çim yatak + beyaz bordür + saksılar + palmiye + bank
	var border: = Tex.color_mat(Color(0.96, 0.95, 0.92), 0.5)
	for g in [[Vector3(822.0, Y, -368.0), Vector2(24.0, 12.0)], [Vector3(868.0, Y, -425.0), Vector2(12.0, 22.0)],
			[Vector3(908.0, Y, -423.0), Vector2(9.0, 22.0)], [Vector3(962.0, Y, -364.0), Vector2(26.0, 10.0)]]:
		var gc: Vector3 = g[0]
		var gs: Vector2 = g[1]
		w.box(Vector3(gs.x, 0.1, gs.y), gc + Vector3(0, 0.05, 0), w.m_grass, false)
		for e in [[Vector3(gs.x + 0.3, 0.22, 0.25), Vector3(0, 0.11, gs.y * 0.5)], [Vector3(gs.x + 0.3, 0.22, 0.25), Vector3(0, 0.11, - gs.y * 0.5)],
				[Vector3(0.25, 0.22, gs.y), Vector3(gs.x * 0.5, 0.11, 0)], [Vector3(0.25, 0.22, gs.y), Vector3(- gs.x * 0.5, 0.11, 0)]]:
			w.box(e[0], gc + e[1], border, false)
		var n_s: = int(maxf(gs.x, gs.y) / 5.0)
		for k in n_s:
			var u: = (k + 0.5) / n_s - 0.5
			var sp: = gc + (Vector3(u * gs.x * 0.85, 0.1, 0) if gs.x > gs.y else Vector3(0, 0.1, u * gs.y * 0.85))
			_deco(w, "saksi" if k % 2 == 0 else "palmiye", sp, randf_range(0, TAU), Vector3(1.0, 1.0, 1.0) if k % 2 == 0 else Vector3(1.0, 5.0, 1.0))
		var along_x: = gs.x > gs.y
		for sgn in [-1.0, 1.0]:
			var bp2: = gc + (Vector3(sgn * gs.x * 0.22, 0, gs.y * 0.5 + 1.0) if along_x else Vector3(gs.x * 0.5 + 1.0, 0, sgn * gs.y * 0.22))
			var by: = 0.0 if along_x else PI * 0.5
			_deco(w, "bank", bp2, by, Vector3(1.9, 0.9, 0.7))
			benches.append([bp2, by])
	var balloons: Array = []
	for bp in [Vector3(886.0, Y, -362.0), Vector3(894.0, Y, -362.0), Vector3(896.5, Y, -389.0), Vector3(858.0, Y, -376.0)]:
		var bn: = _deco(w, "balon_demeti", bp, randf_range(0, TAU), Vector3.ZERO)
		if bn:
			balloons.append(bn)
	# --- gece ışıkları (alet başına bir sıcak nokta ışık; ampuller kendi malzemesiyle parlar). Lunapark kendisi yakar
	#     (sokak lambası gücü 13 bu pastel alanı patlatırdı).
	var lights: Array = []
	for lp2 in [Vector3(890, 8, -446), Vector3(848, 6, -384), Vector3(838, 5, -428), Vector3(845, 6, -458),
			Vector3(936, 6, -382), Vector3(930, 5, -430), Vector3(890, 6, -362), Vector3(890, 4, -400), Vector3(814, 4, -392)]:
		var ol: = OmniLight3D.new()
		ol.position = lp2 + Vector3(0, Y, 0)
		ol.omni_range = 16.0
		ol.light_energy = 0.0
		ol.light_color = Color(1.0, 0.82, 0.62)
		ol.visible = false
		ol.shadow_enabled = false
		w.geo_root.add_child(ol)
		lights.append(ol)
	w.points["lunapark"] = {"rides": rides, "stands": stands, "benches": benches, "lamps": lamps, "balloons": balloons, "lights": lights,
		"rect": Rect2(X0, Z0, X1 - X0, Z1 - Z0), "gate": GATE}
	w.shop_labels["HIRT Lunapark"] = Vector3(890.0, 0, -410.0)
	if w.points.has("sk_harita"):
		(w.points["sk_harita"] as Dictionary)["lunapark"] = Rect2(X0, Z0, X1 - X0, Z1 - Z0)
	if OS.has_environment("HIRT_BOOT_PROBE") or OS.has_environment("HIRT_SCEN"):
		print("LUNAPARK alet=%d stand=%d (%d ms)" % [rides.size(), stands.size(), Time.get_ticks_msec() - t0])

static func _deco(w, nm: String, p: Vector3, yaw: float, col: Vector3) -> Node3D:
	var n: = _put(w, nm, p, yaw, 160.0)
	if n == null:
		return null
	if col != Vector3.ZERO:
		YeniBolge._col(w, col, p + Vector3(0, col.y * 0.5, 0), yaw)
	return n

## Statik parçalarda (Static düğümü) ahşap/beton malzemeleri PBR dokulu sürümlerle değiştirilir (dünya-üçlü düzlemli doku
## hareketli parçalarda kayacağı için yalnız Static'e uygulanır).
static func _static_pbr(root: Node3D) -> void:
	var st: = root.find_child("Static", true, false)
	if not (st is MeshInstance3D):
		return
	var mi: MeshInstance3D = st
	for si in mi.mesh.get_surface_count():
		var m: Material = mi.mesh.surface_get_material(si)
		if m == null:
			continue
		match m.resource_name:
			"lp_ahsap", "lp_ahsap_acik":
				var pm: = Tex.pbr("lp_tahta", Vector3(1.2, 1.2, 1.2), null, 1.0)
				mi.set_surface_override_material(si, pm)
			"lp_beton":
				mi.set_surface_override_material(si, Tex.pbr("concrete", Vector3(2, 2, 2), null, 1.0))

static func _railing(w, a: Vector3, b: Vector3, mat: Material) -> void:
	var d: = b - a
	var L: = d.length()
	var dir: = d / L
	var yaw: = atan2(dir.x, dir.z)
	var mid: = (a + b) * 0.5
	w.box(Vector3(0.09, 0.07, L), mid + Vector3(0, 1.05, 0), mat, false, yaw)
	w.box(Vector3(0.06, 0.05, L), mid + Vector3(0, 0.55, 0), mat, false, yaw)
	var n: = int(L / 1.6)
	for k in n + 1:
		var p: = a + dir * (L * k / maxf(1, n))
		w.box(Vector3(0.1, 1.08, 0.1), p + Vector3(0, 0.54, 0), mat, false)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(0.2, 1.4, L)
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, yaw), mid + Vector3(0, 0.7, 0))
	w._static_body.add_child(cs)
