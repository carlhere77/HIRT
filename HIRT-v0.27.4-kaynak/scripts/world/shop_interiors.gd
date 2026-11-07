extends RefCounted
## v0.27.1: Apartman altı dükkânların iç mekânları (dünyanın doğusunda, x 620+ / z 300+ ızgarasında).
## Kapıdan "Gir" deyince oyuncu buraya ışınlanır; tezgâhtaki esnafla konuşulur, kapıdan çıkılır.
## Her dükkân türünün kendi dekoru var (döner ocağı, buzdolapları, eczane rafları, berber koltukları...).

const GX := 620.0
const GZ := 300.0
const SX := 16.0
const SZ := 14.0
const HW := 5.0     # yarım genişlik (x)
const HD := 4.0     # yarım derinlik (z)
const H := 3.2

static func origin(i: int) -> Vector3:
	return Vector3(GX + (i % 6) * SX, 0, GZ + (i / 6) * SZ)

static func build(w) -> void:
	for i in w.street_shops.size():
		var s: Dictionary = w.street_shops[i]
		var kind: String = StreetShops.kind_of(str(s["title"]))
		var o := origin(i)
		_room(w, o, kind, str(s["title"]), i)
		s["inside"] = o + Vector3(0, 0.1, HD - 1.0)
		s["exit"] = o + Vector3(0, 0, HD - 0.5)
		s["keeper"] = o + Vector3(0, 0, -HD + 1.0)
		s["counter"] = o + Vector3(0, 0, -HD + 2.3)

static func _m(c: Color, r: float = 0.6, met: float = 0.0) -> Material:
	return Tex.color_mat(c, r, met)

static func _room(w, o: Vector3, kind: String, title: String, i: int) -> void:
	var floor_cols := {"yemek": Color(0.6, 0.45, 0.3), "bufe": Color(0.75, 0.75, 0.72), "eczane": Color(0.9, 0.9, 0.9), "kafe": Color(0.42, 0.28, 0.18),
		"berber": Color(0.12, 0.12, 0.13), "pastane": Color(0.88, 0.82, 0.75), "manav": Color(0.55, 0.5, 0.42), "cicek": Color(0.7, 0.72, 0.65),
		"kirtasiye": Color(0.7, 0.7, 0.74), "kuyumcu": Color(0.15, 0.12, 0.1), "spor": Color(0.2, 0.2, 0.22), "emlak": Color(0.5, 0.42, 0.35), "terzi": Color(0.55, 0.45, 0.35)}
	var wall_cols := {"yemek": Color(0.92, 0.85, 0.7), "eczane": Color(0.95, 0.97, 0.95), "kafe": Color(0.8, 0.7, 0.55), "berber": Color(0.85, 0.88, 0.9),
		"pastane": Color(0.98, 0.9, 0.9), "kuyumcu": Color(0.35, 0.1, 0.12), "spor": Color(0.5, 0.52, 0.56), "cicek": Color(0.9, 0.95, 0.88)}
	var fl: Material = Tex.pbr("tiles", Vector3(1, 1, 1), Tex.tiles(floor_cols.get(kind, Color(0.7, 0.7, 0.7)), (floor_cols.get(kind, Color(0.7, 0.7, 0.7)) as Color).darkened(0.12)), 0.6)
	var wl: Material = _m(wall_cols.get(kind, Color(0.9, 0.88, 0.84)), 0.9)
	var wood := _m(Color(0.42, 0.27, 0.15), 0.55)
	var dark := _m(Color(0.1, 0.1, 0.11), 0.5)
	var white := _m(Color(0.95, 0.95, 0.94), 0.4)
	var glass := _m(Color(0.7, 0.85, 0.9, 0.3), 0.05, 0.3)
	(glass as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# kabuk
	w.box(Vector3(HW * 2 + 0.4, 0.2, HD * 2 + 0.4), o + Vector3(0, -0.1, 0), fl)
	w.box(Vector3(HW * 2 + 0.4, 0.3, HD * 2 + 0.4), o + Vector3(0, H + 0.15, 0), white)
	w.box(Vector3(HW * 2 + 0.4, H, 0.2), o + Vector3(0, H * 0.5, -HD - 0.1), wl)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.2, H, HD * 2 + 0.4), o + Vector3(sx * (HW + 0.1), H * 0.5, 0), wl)
	# ön duvar: ortada cam kapı (kapalı, çıkış etkileşimi)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(HW - 0.8, H, 0.2), o + Vector3(sx * (HW + 0.8) * 0.5, H * 0.5, HD + 0.1), wl)
	w.box(Vector3(1.6, 0.9, 0.2), o + Vector3(0, H - 0.45, HD + 0.1), wl)
	w.box(Vector3(1.6, H - 0.9, 0.06), o + Vector3(0, (H - 0.9) * 0.5, HD + 0.1), glass)
	w.box(Vector3(0.05, 0.4, 0.05), o + Vector3(0.6, 1.1, HD), _m(Color(0.75, 0.75, 0.77), 0.2, 0.9), false)
	# vitrin camları (dışarısı aydınlık görünsün)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(2.4, 1.6, 0.04), o + Vector3(sx * 3.2, 1.6, HD - 0.02), Tex.emissive_mat(Color(0.75, 0.85, 0.95), 0.6), false)
	# tabela (içeriden)
	w.label(title, o + Vector3(0, H - 0.4, -HD + 0.02), 46, Color(0.15, 0.12, 0.1) if kind != "kuyumcu" else Color(1, 0.85, 0.4), 0.0, 2)
	# tezgâh
	var counter_mat: Material = wood
	if kind in ["eczane", "kirtasiye", "emlak"]:
		counter_mat = white
	elif kind == "kuyumcu":
		counter_mat = _m(Color(0.12, 0.1, 0.08), 0.3)
	w.box(Vector3(4.0, 1.0, 0.7), o + Vector3(0, 0.5, -HD + 1.9), counter_mat)
	w.box(Vector3(4.1, 0.05, 0.8), o + Vector3(0, 1.02, -HD + 1.9), _m(Color(0.85, 0.85, 0.82), 0.2))
	w.box(Vector3(0.35, 0.25, 0.3), o + Vector3(1.3, 1.17, -HD + 1.9), dark, false)   # yazar kasa
	w.box(Vector3(0.3, 0.06, 0.02), o + Vector3(1.3, 1.25, -HD + 2.06), Tex.emissive_mat(Color(0.3, 1.0, 0.5), 1.2), false)
	_theme(w, o, kind, wood, dark, white, glass, i)
	# ışık
	for lx in [-2.5, 2.5]:
		w.box(Vector3(1.4, 0.04, 0.3), o + Vector3(lx, H - 0.03, 0), Tex.emissive_mat(Color(1, 0.97, 0.9), 1.6), false)
	InteriorBuilder.omni(w, o + Vector3(0, H - 0.5, 0), 9.0, 1.15, Color(1.0, 0.95, 0.85))
	w.interiors.append(Rect2(o.x - HW, o.z - HD, HW * 2, HD * 2))

static func _shelf_wall(w, o: Vector3, side: float, wood: Material, cols: Array, rng: RandomNumberGenerator) -> void:
	var x := side * (HW - 0.35)
	w.box(Vector3(0.6, 2.2, HD * 2 - 2.0), o + Vector3(x, 1.1, 0.4), wood)
	for lvl in 4:
		for k in 14:
			var z := -HD + 1.8 + k * 0.42
			if rng.randf() < 0.15:
				continue
			var hh := rng.randf_range(0.18, 0.32)
			w.box(Vector3(0.28, hh, 0.3), o + Vector3(x - side * 0.32, 0.35 + lvl * 0.5 + hh * 0.5, z), Tex.color_mat(cols[rng.randi() % cols.size()], 0.6), false)

static func _table(w, p: Vector3, top: Material, leg: Material, chairs: bool = true) -> void:
	w.cylinder(0.45, 0.05, p + Vector3(0, 0.75, 0), top, false)
	w.cylinder(0.05, 0.74, p + Vector3(0, 0.37, 0), leg, true)
	if chairs:
		for a in [0.0, PI]:
			var c := p + Vector3(cos(a) * 0.75, 0, sin(a) * 0.75)
			w.box(Vector3(0.42, 0.05, 0.42), c + Vector3(0, 0.45, 0), leg, false)
			w.box(Vector3(0.42, 0.45, 0.05), c + Vector3(cos(a) * 0.2, 0.7, sin(a) * 0.2), leg, false, a + PI * 0.5)

static func _theme(w, o: Vector3, kind: String, wood: Material, dark: Material, white: Material, glass: Material, i: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 991 + i
	var bright := [Color(0.85, 0.15, 0.1), Color(0.95, 0.75, 0.1), Color(0.15, 0.45, 0.85), Color(0.2, 0.65, 0.3), Color(0.95, 0.95, 0.9), Color(0.6, 0.2, 0.6)]
	match kind:
		"yemek":
			# döner ocağı, ızgara, masalar, menü panosu
			w.box(Vector3(1.2, 1.6, 0.5), o + Vector3(-3.2, 0.8, -HD + 0.4), _m(Color(0.7, 0.72, 0.75), 0.3, 0.8))
			w.box(Vector3(0.9, 0.9, 0.05), o + Vector3(-3.2, 1.4, -HD + 0.67), Tex.emissive_mat(Color(1.0, 0.4, 0.1), 1.8), false)
			w.cylinder(0.22, 1.0, o + Vector3(-3.2, 1.5, -HD + 1.05), _m(Color(0.5, 0.28, 0.12), 0.7))
			w.box(Vector3(1.6, 0.9, 0.6), o + Vector3(3.2, 0.45, -HD + 0.6), _m(Color(0.25, 0.25, 0.27), 0.4, 0.6))
			w.box(Vector3(2.4, 1.0, 0.04), o + Vector3(0, 2.3, -HD + 0.03), dark, false)
			w.label("DÖNER · DÜRÜM · AYRAN", o + Vector3(0, 2.45, -HD + 0.06), 30, Color(1, 0.85, 0.3), 0.0, 2)
			w.label("PORSİYON 60 ₺", o + Vector3(0, 2.1, -HD + 0.06), 26, Color(1, 1, 1), 0.0, 2)
			for tp in [Vector3(-3.0, 0, 1.2), Vector3(3.0, 0, 1.2), Vector3(-3.0, 0, -0.6), Vector3(3.0, 0, -0.6)]:
				_table(w, o + tp, white, wood)
		"bufe", "genel":
			_shelf_wall(w, o, -1.0, wood, bright, rng)
			for k in 3:
				var fx := 2.2 + k * 0.9
				w.box(Vector3(0.85, 2.0, 0.7), o + Vector3(fx, 1.0, -HD + 0.45), _m(Color(0.85, 0.87, 0.9), 0.3, 0.4))
				w.box(Vector3(0.75, 1.7, 0.02), o + Vector3(fx, 1.1, -HD + 0.81), Tex.emissive_mat(Color(0.7, 0.9, 1.0), 0.7), false)
			w.box(Vector3(0.8, 1.2, 0.4), o + Vector3(HW - 0.6, 0.6, 1.5), wood)
			w.label("GAZETE", o + Vector3(HW - 0.82, 1.35, 1.5), 22, Color(0.1, 0.1, 0.1), - PI * 0.5, 2)
		"eczane":
			_shelf_wall(w, o, -1.0, white, [Color(0.95, 0.95, 0.95), Color(0.3, 0.6, 0.9), Color(0.9, 0.3, 0.3), Color(0.4, 0.8, 0.5)], rng)
			_shelf_wall(w, o, 1.0, white, [Color(0.95, 0.95, 0.95), Color(0.95, 0.8, 0.3), Color(0.5, 0.5, 0.9)], rng)
			w.box(Vector3(0.6, 0.6, 0.06), o + Vector3(0, 2.3, -HD + 0.04), Tex.emissive_mat(Color(0.1, 0.85, 0.3), 2.0), false)
			w.box(Vector3(0.2, 0.6, 0.07), o + Vector3(0, 2.3, -HD + 0.06), white, false)
			w.box(Vector3(0.6, 0.2, 0.07), o + Vector3(0, 2.3, -HD + 0.06), white, false)
		"kafe":
			for tp in [Vector3(-3.0, 0, 1.4), Vector3(3.0, 0, 1.4), Vector3(-3.0, 0, -0.5), Vector3(3.0, 0, -0.5), Vector3(0, 0, 2.2)]:
				_table(w, o + tp, wood, dark)
				w.box(Vector3(0.5, 0.03, 0.35), o + tp + Vector3(0, 0.79, 0), _m(Color(0.75, 0.55, 0.3), 0.5), false)
			w.cylinder(0.25, 0.6, o + Vector3(-1.4, 1.35, -HD + 1.9), _m(Color(0.8, 0.8, 0.82), 0.2, 0.9))
			w.box(Vector3(1.6, 0.9, 0.06), o + Vector3(3.0, 2.2, -HD + 0.04), Tex.emissive_mat(Color(0.3, 0.6, 0.4), 0.8), false)
		"berber":
			for k in 2:
				var bx := -2.8 + k * 2.4
				w.box(Vector3(0.7, 0.5, 0.7), o + Vector3(bx, 0.55, 0.0), _m(Color(0.6, 0.08, 0.08), 0.4))
				w.box(Vector3(0.7, 0.8, 0.12), o + Vector3(bx, 1.0, 0.35), _m(Color(0.6, 0.08, 0.08), 0.4), false)
				w.cylinder(0.2, 0.3, o + Vector3(bx, 0.15, 0.0), _m(Color(0.8, 0.8, 0.82), 0.2, 0.9))
				w.box(Vector3(1.2, 1.2, 0.04), o + Vector3(bx, 1.6, -HD + 0.04), _m(Color(0.8, 0.88, 0.92), 0.02, 1.0), false)
			w.box(Vector3(0.6, 0.8, 0.5), o + Vector3(HW - 0.5, 0.4, -1.0), white)
			for k in 3:
				w.box(Vector3(0.12, 0.4, 0.12), o + Vector3(HW - 0.15, 1.2 + k * 0.4, 2.0), _m([Color(0.85, 0.1, 0.1), Color(1, 1, 1), Color(0.1, 0.2, 0.8)][k]), false)
		"pastane":
			w.box(Vector3(4.0, 1.0, 0.04), o + Vector3(0, 0.8, -HD + 2.26), glass, false)
			for k in 7:
				w.cylinder(0.16, 0.14 + (k % 3) * 0.05, o + Vector3(-1.6 + k * 0.53, 1.15, -HD + 1.9), _m(bright[k % bright.size()].lightened(0.3), 0.6))
			for tp in [Vector3(-3.0, 0, 1.5), Vector3(3.0, 0, 1.5)]:
				_table(w, o + tp, white, _m(Color(0.85, 0.75, 0.6), 0.6))
		"manav":
			for k in 8:
				var cp := o + Vector3(-4.0 + (k % 4) * 1.0, 0, 0.5 + (k / 4) * 1.4)
				w.box(Vector3(0.8, 0.4, 0.6), cp + Vector3(0, 0.45, 0), wood)
				for f in 6:
					w.sphere(0.09, cp + Vector3(-0.25 + (f % 3) * 0.25, 0.72, -0.12 + (f / 3) * 0.24), _m([Color(0.85, 0.1, 0.1), Color(0.95, 0.6, 0.1), Color(0.95, 0.85, 0.2), Color(0.3, 0.7, 0.2)][k % 4], 0.5))
		"cicek":
			for k in 10:
				var bp := o + Vector3(-4.2 + (k % 5) * 0.8, 0, 0.6 + (k / 5) * 1.6)
				w.cylinder(0.22, 0.45, bp + Vector3(0, 0.23, 0), _m(Color(0.3, 0.32, 0.35), 0.5, 0.5))
				for f in 5:
					w.sphere(0.08, bp + Vector3(cos(f) * 0.12, 0.65 + (f % 2) * 0.1, sin(f) * 0.12), _m(bright[(k + f) % bright.size()], 0.6))
		"kirtasiye":
			_shelf_wall(w, o, -1.0, wood, bright, rng)
			_shelf_wall(w, o, 1.0, wood, [Color(0.2, 0.3, 0.6), Color(0.6, 0.15, 0.15), Color(0.15, 0.45, 0.25), Color(0.9, 0.9, 0.85)], rng)
			w.box(Vector3(0.9, 1.0, 0.6), o + Vector3(-1.5, 0.5, 1.5), _m(Color(0.85, 0.85, 0.82), 0.4))
			w.label("FOTOKOPİ", o + Vector3(-1.5, 1.15, 1.81), 18, Color(0.1, 0.1, 0.1), 0.0, 1)
		"yikama", "emlak":
			for k in 2:
				var dx := -2.5 + k * 5.0
				w.box(Vector3(1.6, 0.06, 0.8), o + Vector3(dx, 0.76, 0.5), wood, true)
				w.box(Vector3(0.45, 0.05, 0.45), o + Vector3(dx, 0.46, 1.3), dark, false)
			for k in 4:
				w.box(Vector3(0.9, 0.7, 0.03), o + Vector3(-HW + 0.05, 1.7, -2.0 + k * 1.3), _m(bright[k], 0.7), false)
			w.box(Vector3(0.6, 1.3, 0.5), o + Vector3(HW - 0.4, 0.65, -2.0), _m(Color(0.55, 0.57, 0.6), 0.4, 0.5))
		"spor":
			w.cylinder(0.25, 1.1, o + Vector3(-3.0, 1.6, 0.5), _m(Color(0.6, 0.1, 0.1), 0.6))
			w.box(Vector3(0.04, 1.0, 0.04), o + Vector3(-3.0, 2.65, 0.5), dark, false)
			w.box(Vector3(3.0, 0.04, 2.0), o + Vector3(1.5, 0.02, 1.0), _m(Color(0.15, 0.3, 0.6), 0.9), false)
			w.box(Vector3(0.8, 0.9, 1.8), o + Vector3(3.6, 0.45, -1.0), dark)
			w.box(Vector3(4.0, 1.6, 0.04), o + Vector3(0, 1.6, -HD + 0.04), _m(Color(0.8, 0.88, 0.92), 0.02, 1.0), false)
		"terzi":
			for k in 3:
				var mp := o + Vector3(-3.5 + k * 1.2, 0, 1.5)
				w.cylinder(0.04, 1.0, mp + Vector3(0, 0.5, 0), dark)
				w.cylinder(0.22, 0.6, mp + Vector3(0, 1.3, 0), _m(bright[k], 0.8))
			for k in 6:
				w.cylinder(0.08, 1.4, o + Vector3(HW - 0.4, 1.0, -2.5 + k * 0.5), _m(bright[k % bright.size()].darkened(0.3), 0.9), false)
			w.box(Vector3(0.6, 0.3, 0.3), o + Vector3(-1.4, 1.18, -HD + 1.9), _m(Color(0.1, 0.1, 0.1), 0.3, 0.6), false)
		"kuyumcu":
			for k in 3:
				var vp := o + Vector3(-3.5 + k * 3.5, 0, 0.8) if k != 1 else o + Vector3(-HW + 0.6, 0, -0.5)
				w.box(Vector3(1.6, 0.9, 0.6), vp + Vector3(0, 0.45, 0), _m(Color(0.12, 0.1, 0.08), 0.3))
				w.box(Vector3(1.6, 0.35, 0.6), vp + Vector3(0, 1.08, 0), glass, false)
				for g in 6:
					w.sphere(0.04, vp + Vector3(-0.6 + g * 0.24, 0.95, 0), Tex.emissive_mat(Color(1.0, 0.8, 0.3), 1.2))
			w.box(Vector3(0.9, 1.2, 0.8), o + Vector3(HW - 0.6, 0.6, -HD + 0.6), _m(Color(0.3, 0.32, 0.35), 0.3, 0.8))
			w.cylinder(0.12, 0.05, o + Vector3(HW - 0.6, 0.8, -HD + 1.02), _m(Color(0.8, 0.7, 0.3), 0.2, 0.9), false)
		_:
			_shelf_wall(w, o, -1.0, wood, bright, rng)
