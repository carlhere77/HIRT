class_name SouthBuilder
extends RefCounted







const BULVAR_Z: = -200.0


## v0.60.1: esnaf 08:00–22:00 (kahvehane ve nöbetçi eczane hariç)
const SHOPS: = {
	"kasap": ["KASAP BÜLENT", Color(0.6, 0.08, 0.08), [8.0, 22.0]], 
	"firin": ["FIRIN", Color(0.65, 0.4, 0.1), [8.0, 22.0]], 
	"eczane": ["ECZANE", Color(0.1, 0.5, 0.25), [8.5, 22.0]], 
	"kuyumcu": ["KUYUMCU ZAFER", Color(0.55, 0.42, 0.08), [8.0, 22.0]], 
	"kahve": ["BULVAR KAHVEHANESİ", Color(0.3, 0.18, 0.1), [7.0, 24.0]], 
	"market": ["BULVAR MARKET", Color(0.12, 0.3, 0.6), [8.0, 22.0]], 
	"kebap": ["KEBAPÇI HALİL", Color(0.7, 0.25, 0.05), [8.0, 22.0]], 
	"spor": ["DEMİR SPOR SALONU", Color(0.15, 0.15, 0.18), [8.0, 22.0]], 
	"emlak": ["EMLAKÇI NİHAT", Color(0.12, 0.35, 0.55), [8.0, 22.0]], 
	"gng": ["GNG STÜDYO", Color(0.08, 0.08, 0.1), [8.0, 22.0]], 
	"cicekci": ["ÇİÇEKÇİ", Color(0.54, 0.19, 0.36), [8.0, 22.0]], 
	"terzi": ["TERZİ", Color(0.2, 0.27, 0.48), [8.0, 22.0]], 
	"ayakkabi": ["AYAKKABICI", Color(0.48, 0.25, 0.12), [8.0, 22.0]], 
	"sigorta": ["SİGORTACI", Color(0.18, 0.37, 0.49), [8.0, 22.0]], 
	"zuccaciye": ["ZÜCCACİYE", Color(0.22, 0.42, 0.48), [8.0, 22.0]], 
	"bufe": ["BÜFE", Color(0.57, 0.35, 0.12), [8.0, 22.0]], 
	"nalbur": ["NALBUR", Color(0.34, 0.38, 0.24), [8.0, 22.0]], 
	"kirtasiye": ["KIRTASİYE", Color(0.29, 0.32, 0.59), [8.0, 22.0]], 
	"telefoncu": ["TELEFONCU", Color(0.14, 0.43, 0.58), [8.0, 22.0]], 
	"doviz": ["DÖVİZ", Color(0.32, 0.41, 0.17), [8.0, 22.0]], 
}
const KEEPERS: = {
	"kasap": "Kasap Bülent", "firin": "Fırıncı Sabri", "eczane": "Eczacı Leyla", "kuyumcu": "Kuyumcu Zafer", 
	"kahve": "Kahveci Rasim", "market": "Kasiyer Gizem", "kebap": "Kebapçı Halil", "spor": "Hoca Tarık", "emlak": "Emlakçı Nihat", "gng": "GNG Tezgâhtarı", 
	"cicekci": "Çiçekçi Aylin", "terzi": "Terzi Mehmet", "ayakkabi": "Ayakkabıcı Orhan", "sigorta": "Sigortacı Ece", "zuccaciye": "Züccaciyeci Nermin", 
	"bufe": "Büfeci Metin", "nalbur": "Nalbur İsmail", "kirtasiye": "Kırtasiyeci Derya", "telefoncu": "Telefoncu Baran", "doviz": "Dövizci Selçuk", 
}

const ROWS: = [
	[1, 2, ["kasap", "emlak", "firin", "terzi", "eczane"]], 
	[2, 2, ["kuyumcu", "kahve", "kirtasiye", "telefoncu", "@KİRALIK"]],   # v0.78.0: spor giyim mağazası kaldırıldı, 
	[1, 1, ["market", "cicekci", "kebap", "ayakkabi", "sigorta"]], 
	[2, 1, ["spor", "zuccaciye", "bufe", "nalbur", "doviz"]], 
]

static var _glow: StandardMaterial3D
static var _gold: StandardMaterial3D
static var _fridge: StandardMaterial3D


static func blocks_lamp(rz: float, side: float, x: float) -> bool:
	return false

static func build_block(w: WorldBuilder, i: int, j: int, r: Rect2) -> void :
	if _glow == null:
		_glow = Tex.emissive_mat(Color(1.0, 0.92, 0.75), 0.8)
		_gold = Tex.color_mat(Color(0.95, 0.75, 0.2), 0.25, 0.9)
		_fridge = Tex.emissive_mat(Color(0.75, 0.9, 1.0), 0.35)
	var inner: = r.grow( - WorldBuilder.WALK)
	match j:
		3:
			if i == 1:
				pazaryeri(w, r)
			elif i == 2:
				kavaklik(w, r)
			else:
				regular(w, r, [])
		2, 1:
			if i == 1 or i == 2:
				carsi_block(w, i, j, r)
			else:
				regular(w, r, [])
		0:
			if i == 1 or i == 2:
				site(w, i, r)
			else:

				w._fill_row(inner.position.x, inner.end.x, inner.end.y, 11.0, 1.0, [])


static func regular(w: WorldBuilder, r: Rect2, skip_n: Array) -> void :
	var inner: = r.grow( - WorldBuilder.WALK)
	w._fill_row(inner.position.x, inner.end.x, inner.position.y, 11.0, -1.0, [])
	w._fill_row(inner.position.x, inner.end.x, inner.end.y, 11.0, 1.0, skip_n)


static func carsi_block(w: WorldBuilder, i: int, j: int, r: Rect2) -> void :
	var inner: = r.grow( - WorldBuilder.WALK)
	var units: Array = []
	for row in ROWS:
		if row[0] == i and row[1] == j:
			units = row[2]


	var facing: = -1.0 if j == 2 else 1.0
	var zf: float = inner.position.y if j == 2 else inner.end.y
	var x0: = inner.position.x
	var L: = inner.size.x
	var gap: = 1.2
	var uw: = (L - gap * (units.size() - 1)) / units.size()
	var back_skip: Array = []
	for k in units.size():
		var ux0: = x0 + k * (uw + gap)
		var u: String = units[k]
		if u.begins_with("@"):
			storefront(w, ux0, ux0 + uw, zf, 10.0, facing, u.substr(1), k + i * 7 + j)
		else:
			var d: Array = SHOPS[u]
			shop(w, ux0, ux0 + uw, zf, 30.0 if u == "kahve" else 22.0 if u == "gng" else 11.0, facing, d[0], d[1], u, 2 + (k % 2), d[2])
			if u in ["kahve", "gng"]:
				back_skip.append([ux0, ux0 + uw])
		if k < units.size() - 1:

			var gx: = ux0 + uw + gap * 0.5
			w.box(Vector3(gap, 0.6, 0.4), Vector3(gx, 0.3, zf - facing * 0.4), w._hedge_mat if w._hedge_mat else w.m_concrete)
			w.box(Vector3(gap, 2.2, 0.2), Vector3(gx, 1.1, zf - facing * 9.6), w.m_concrete)

	s_hang(w, Vector3(inner.end.x - 1.0, 0, zf + facing * 1.4))

	var back_z: float = inner.end.y if j == 2 else inner.position.y
	w._fill_row(inner.position.x, inner.end.x, back_z, 11.0, - facing, back_skip)


static func storefront(w: WorldBuilder, x0: float, x1: float, zf: float, depth: float, facing: float, title: String, seed_i: int) -> void :
	var cx: = (x0 + x1) * 0.5
	w.points["storefront_" + title] = Vector3(x0 + 0.9, 0, zf + facing * 1.0)
	var bw: = x1 - x0
	var zc: = zf - facing * depth * 0.5
	var floors: = 2 + seed_i % 3
	var h: = 4.0 + floors * 3.0
	var fac: Material = w.m_facades[seed_i % w.m_facades.size()]
	w.box(Vector3(bw, h, depth), Vector3(cx, h * 0.5, zc), fac)
	w.building_rects.append(Rect2(x0, minf(zf, zf - facing * depth), bw, depth))
	w.box(Vector3(bw + 0.4, 0.5, depth + 0.4), Vector3(cx, h + 0.25, zc), w.m_roof, false)
	w.box(Vector3(bw + 0.1, 4.0, depth + 0.1), Vector3(cx, 2.0, zc), w.m_concrete, false)
	var yaw: = PI if facing < 0 else 0.0

	w.box(Vector3(bw - 2.4, 2.2, 0.04), Vector3(cx + 0.6, 1.6, zf + facing * 0.11), _glow, false)
	w.box(Vector3(bw - 2.3, 2.3, 0.03), Vector3(cx + 0.6, 1.6, zf + facing * 0.16), w.m_glass, false)
	w.box(Vector3(1.1, 2.3, 0.1), Vector3(x0 + 0.9, 1.15, zf + facing * 0.11), w.m_door, false)

	var sc: = Color.from_hsv(fmod(seed_i * 0.137, 1.0), 0.55, 0.45)
	w.box(Vector3(bw - 0.6, 0.7, 0.12), Vector3(cx, 3.4, zf + facing * 0.12), Tex.color_mat(sc, 0.5), false)
	w.label(title, Vector3(cx, 3.4, zf + facing * 0.2), 64, Color(1, 1, 0.95), yaw)
	w.box(Vector3(bw - 0.4, 0.08, 1.3), Vector3(cx, 2.95, zf + facing * 0.65), Tex.color_mat(sc.lightened(0.2), 0.9), false)


static func shop(w: WorldBuilder, x0: float, x1: float, zf: float, depth: float, facing: float, title: String, sign_col: Color, 
		kind: String, upper_floors: int, hours: Array) -> void :
	var height: = 4.0
	var zb: = zf - facing * depth
	var cx: = (x0 + x1) * 0.5
	var cz: = (zf + zb) * 0.5
	var bw: = x1 - x0
	var t: = 0.3
	var yaw_out: = PI if facing < 0 else 0.0
	var m_wall: Material = w.m_facades[2]
	var m_in: = Tex.color_mat(Color(0.93, 0.91, 0.86))
	if kind in ["kasap", "eczane"]:
		m_in = Tex.color_mat(Color(0.96, 0.97, 0.97))
	elif kind in ["kahve", "kebap"]:
		m_in = Tex.color_mat(Color(0.85, 0.78, 0.62))
	elif kind == "spor":
		m_in = Tex.color_mat(Color(0.3, 0.32, 0.36))
	var rect: = Rect2(x0, minf(zf, zb), bw, depth)
	w.building_rects.append(rect)
	var floor_mat: = Tex.pbr("tiles", Vector3(1.2, 1.2, 1.2), Tex.tiles(Color(0.85, 0.83, 0.78), Color(0.7, 0.68, 0.64)), 1.0)
	if kind == "spor":
		floor_mat = Tex.color_mat(Color(0.12, 0.12, 0.13), 0.95)
	elif kind in ["kahve", "kebap"]:
		floor_mat = w.m_wood
	w.box(Vector3(bw, 0.05, depth), Vector3(cx, 0.03, cz), floor_mat, false)
	w.box(Vector3(bw, height, t), Vector3(cx, height * 0.5, zb + facing * t * 0.5), m_in)
	w.box(Vector3(t, height, depth), Vector3(x0 + t * 0.5, height * 0.5, cz), m_in)
	w.box(Vector3(t, height, depth), Vector3(x1 - t * 0.5, height * 0.5, cz), m_in)
	w.box(Vector3(0.05, height, depth), Vector3(x0 - 0.03, height * 0.5, cz), m_wall, false)
	w.box(Vector3(0.05, height, depth), Vector3(x1 + 0.03, height * 0.5, cz), m_wall, false)
	var door_w: = 2.6
	var dl: = cx - door_w * 0.5
	var dr: = cx + door_w * 0.5
	for seg in [[x0, dl], [dr, x1]]:
		var sw: float = seg[1] - seg[0]
		if sw < 0.2:
			continue
		var sc: float = (seg[0] + seg[1]) * 0.5
		w.box(Vector3(sw, 0.8, t), Vector3(sc, 0.4, zf - facing * t * 0.5), m_wall)
		w.box(Vector3(sw, 2.3, 0.06), Vector3(sc, 1.95, zf - facing * 0.15), w.m_glass)
		w.box(Vector3(0.12, 2.3, 0.12), Vector3(seg[0] + 0.06, 1.95, zf - facing * 0.15), w.m_metal, false)
		w.box(Vector3(0.12, 2.3, 0.12), Vector3(seg[1] - 0.06, 1.95, zf - facing * 0.15), w.m_metal, false)
	var door_top: = 3.1
	w.box(Vector3(bw, height - door_top, t), Vector3(cx, (height + door_top) * 0.5, zf - facing * t * 0.5), m_wall)
	if kind != "gng":
		w.box(Vector3(bw, 0.2, depth), Vector3(cx, height + 0.1, cz), m_in, false)
	w.box(Vector3(bw - 0.6, 0.75, 0.12), Vector3(cx, door_top + 0.45, zf + facing * 0.08), Tex.color_mat(sign_col, 0.5), false)
	w.label(title, Vector3(cx, door_top + 0.45, zf + facing * 0.16), 64 if title.length() < 14 else 50, Color(1, 1, 0.95), yaw_out)
	if (absi(hash(title)) % 3) != 0:
		# v0.43.0: dükkânların çoğunda eğimli kumaş tente; kalanında eski düz metal saçak
		Awning.build(w, x0 + 0.25, x1 - 0.25, zf + facing * 0.03, facing, door_top + 0.02, 1.3, 0.48, sign_col.lightened(0.12), Color(0.95, 0.94, 0.9) if sign_col.v < 0.75 else sign_col.darkened(0.35))
	else:
		w.box(Vector3(bw - 0.4, 0.08, 1.4), Vector3(cx, door_top - 0.05, zf + facing * 0.7), Tex.color_mat(sign_col.lightened(0.15), 0.9), false)
	if kind == "gng":
		_gng_upper(w, x0, x1, zf, depth, facing)
	elif upper_floors > 0:
		var uh: = upper_floors * 3.0
		w.box(Vector3(bw, uh, depth), Vector3(cx, height + 0.2 + uh * 0.5, cz), w.m_facades[(int(absf(x0)) + kind.length()) % w.m_facades.size()])
		w.box(Vector3(bw + 0.4, 0.5, depth + 0.4), Vector3(cx, height + 0.2 + uh + 0.25, cz), w.m_roof, false)
	var light: = OmniLight3D.new()
	light.position = Vector3(cx, height - 0.6, cz)
	light.omni_range = maxf(bw, depth) * 0.8
	light.light_energy = 1.1
	light.light_color = Color(1.0, 0.93, 0.82)
	light.shadow_enabled = false
	light.distance_fade_enabled = true
	light.distance_fade_begin = 60.0
	light.distance_fade_length = 10.0
	w.geo_root.add_child(light)
	w.box(Vector3(1.2, 0.05, 0.3), Vector3(cx, height - 0.05, cz), w.bulb_mat, false)
	w.shop_labels[title] = Vector3(cx, 0, zf + facing * 1.0)
	w.interiors.append(rect)

	var sh: = MeshInstance3D.new()
	var sm: = BoxMesh.new()
	sm.size = Vector3(bw - 0.2, door_top - 0.05, 0.08)
	sh.mesh = sm
	sh.material_override = Tex.pbr("shutter", Vector3(2, 2, 2), Tex.shutter(), 1.0)
	sh.position = Vector3(cx, door_top * 0.5, zf + facing * 0.25)
	w.geo_root.add_child(sh)
	var sb: = StaticBody3D.new()
	var scs: = CollisionShape3D.new()
	var sbs: = BoxShape3D.new()
	sbs.size = Vector3(bw - 0.2, door_top, 0.2)
	scs.shape = sbs
	scs.disabled = true
	sb.add_child(scs)
	sb.position = Vector3(cx, door_top * 0.5, zf + facing * 0.25)
	w.geo_root.add_child(sb)
	w.shops[kind] = {"title": title, "door_out": Vector3(cx, 0, zf + facing * 1.3), "inside": Vector3(cx, 0, zf - facing * 2.2), 
		"rect": rect, "hours": hours, "shutter": sh, "shutter_shape": scs, "door_top": door_top, "open": true, "south": true}
	interior(w, kind, x0, x1, zf, zb, facing)


static func _gng_upper(w: WorldBuilder, x0: float, x1: float, zf: float, depth: float, facing: float) -> void :
	var bw: = x1 - x0
	var cx: = (x0 + x1) * 0.5
	var cz: = zf - facing * depth * 0.5
	var Z: = func(d: float) -> float: return zf - facing * d
	var wall: = Tex.color_mat(Color(0.39, 0.39, 0.41), 0.8)
	var floor_mat: Material = w.m_wood
	var trim: = Tex.color_mat(Color(0.8, 0.68, 0.43), 0.55)
	var glass: = Tex.color_mat(Color(0.17, 0.26, 0.31, 0.45), 0.2)
	var sofa: = Tex.color_mat(Color(0.07, 0.075, 0.085), 0.8)
	var bedding: = Tex.color_mat(Color(0.9, 0.88, 0.83), 0.85)

	w.box(Vector3(bw - 2.55, 0.22, depth), Vector3(x0 + 2.55 + (bw - 2.55) * 0.5, 4.12, cz), floor_mat)
	w.box(Vector3(2.55, 0.22, 9.5), Vector3(x0 + 1.275, 4.12, Z.call(4.75)), floor_mat)
	w.box(Vector3(3.4, 0.22, 2.8), Vector3(x0 + 1.7, 4.12, Z.call(depth - 1.6)), floor_mat)
	w.box(Vector3(bw, 4.2, 0.28), Vector3(cx, 6.3, Z.call(depth) - facing * 0.12), wall)
	for x in [x0, x1]:
		w.box(Vector3(0.28, 4.2, depth), Vector3(x, 6.3, cz), wall)
	w.box(Vector3(bw, 0.8, 0.28), Vector3(cx, 4.6, zf + facing * 0.12), wall)
	w.box(Vector3(bw, 0.7, 0.28), Vector3(cx, 7.9, zf + facing * 0.12), wall)
	w.box(Vector3(bw - 0.6, 2.5, 0.08), Vector3(cx, 6.4, zf + facing * 0.15), glass, false)
	for x in [x0 + 0.3, cx, x1 - 0.3]:
		w.box(Vector3(0.11, 2.6, 0.14), Vector3(x, 6.4, zf + facing * 0.18), trim, false)
	w.box(Vector3(bw + 0.5, 0.38, depth + 0.5), Vector3(cx, 8.58, cz), w.m_roof, false)
	w.label("GNG · YAŞAM / KAYIT", Vector3(cx, 7.3, zf + facing * 0.25), 39, Color(1, 0.9, 0.58), PI if facing < 0 else 0, 6)

	var a: = Vector3(x0 + 1.25, 0.15, Z.call(10.0))
	var b: = Vector3(x0 + 1.25, 4.22, Z.call(depth - 1.8))
	var dz: = absf(b.z - a.z)
	var slope: = - atan2(b.y - a.y, dz)
	var basis: = Basis(Vector3.UP, PI if b.z < a.z else 0.0) * Basis(Vector3.RIGHT, slope)
	var xf: = Transform3D(basis, (a + b) * 0.5)
	var mesh: = BoxMesh.new()
	mesh.size = Vector3(1.8, 0.2, a.distance_to(b))
	w._batch(mesh, xf, w.m_concrete)
	var cs: = CollisionShape3D.new()
	var shape: = BoxShape3D.new()
	shape.size = mesh.size
	cs.shape = shape
	cs.transform = xf
	w._static_body.add_child(cs)
	for i in 13:
		var t: = float(i) / 13.0
		var p: = a.lerp(b, t)
		w.box(Vector3(1.85, 0.04, 0.08), p + Vector3(0, 0.15, 0), trim, false)

	w.box(Vector3(2.7, 0.55, 1.25), Vector3(x1 - 2.2, 4.57, Z.call(5.0)), sofa)
	w.box(Vector3(1.1, 0.45, 0.7), Vector3(x1 - 2.2, 4.45, Z.call(7.0)), trim)
	w.box(Vector3(2.7, 0.9, 0.65), Vector3(x0 + 4.0, 4.65, Z.call(depth - 2.0)), wall)
	w.box(Vector3(2.2, 0.08, 0.6), Vector3(x0 + 4.0, 5.15, Z.call(depth - 2.0)), trim, false)
	w.box(Vector3(2.5, 0.45, 1.4), Vector3(x1 - 2.0, 4.45, Z.call(depth - 3.5)), sofa)
	w.box(Vector3(2.3, 0.18, 1.25), Vector3(x1 - 2.0, 4.76, Z.call(depth - 3.5)), bedding, false)
	w.box(Vector3(0.8, 0.16, 0.5), Vector3(x1 - 2.0, 4.92, Z.call(depth - 3.0)), bedding, false)
	w.box(Vector3(1.3, 2.0, 0.7), Vector3(x1 - 0.95, 5.2, Z.call(depth - 0.8)), wall)
	w.box(Vector3(bw - 3.4, 0.03, 5.0), Vector3(cx + 1.2, 4.25, Z.call(10.0)), Tex.color_mat(Color(0.4, 0.32, 0.29), 0.9), false)
	w.box(Vector3(2.5, 1.25, 0.45), Vector3(x1 - 1.2, 4.84, Z.call(10.0)), sofa)
	w.box(Vector3(1.2, 0.65, 0.65), Vector3(x0 + 4.2, 4.58, Z.call(7.5)), trim)
	for i in 4:
		w.box(Vector3(0.6, 0.55, 0.38), Vector3(x0 + 3.1 + i * 1.0, 5.5, Z.call(depth - 0.3)), trim, false)
	w.box(Vector3(3.8, 1.7, 0.1), Vector3(cx + 1.0, 6.2, Z.call(depth - 0.21)), sofa, false)
	w.label("KAYIT STÜDYOSU", Vector3(cx + 1.0, 6.2, Z.call(depth - 0.13)), 38, Color(1.0, 0.84, 0.5), 0, 5)
	for x in [cx - 1.8, cx + 1.8]:
		w.box(Vector3(1.2, 0.08, 0.4), Vector3(x, 8.1, Z.call(11.0)), w.bulb_mat, false)
	var upper_light: = OmniLight3D.new()
	upper_light.position = Vector3(cx, 7.0, cz)
	upper_light.omni_range = 13.0
	upper_light.light_energy = 1.7
	upper_light.light_color = Color(1.0, 0.85, 0.68)
	upper_light.distance_fade_enabled = true
	upper_light.distance_fade_begin = 55.0
	upper_light.distance_fade_length = 10.0
	w.geo_root.add_child(upper_light)
	w.points["gng_upper"] = Vector3(cx, 4.4, Z.call(12.0))


static func interior(w: WorldBuilder, kind: String, x0: float, x1: float, zf: float, zb: float, facing: float) -> void :
	var cx: = (x0 + x1) * 0.5
	var depth: = absf(zb - zf)
	var Z: = func(d: float) -> float: return zf - facing * d
	var r: = RandomNumberGenerator.new()
	r.seed = int(absf(cx) * 13.0 + depth)
	var yaw_in: = PI if facing < 0 else 0.0
	var counter_d: = depth - 2.4
	var keeper: = Vector3(cx + 1.2, 0, Z.call(depth - 1.3))
	var wood: Material = w.m_wood
	var white: = Tex.color_mat(Color(0.95, 0.95, 0.95), 0.4)
	match kind:
		"cicekci", "terzi", "ayakkabi", "sigorta", "zuccaciye", "bufe", "nalbur", "kirtasiye", "telefoncu", "doviz":
			_retail_interior(w, kind, x0, x1, zf, depth, facing)
		"emlak":
			w.points["emlak_pc"] = Vector3(cx + 0.9, 0, Z.call(counter_d - 0.8))

			w.box(Vector3(2.2, 0.75, 0.9), Vector3(cx + 0.6, 0.38, Z.call(counter_d)), wood)
			w.box(Vector3(2.3, 0.05, 1.0), Vector3(cx + 0.6, 0.78, Z.call(counter_d)), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.4), false)
			w.box(Vector3(0.45, 0.32, 0.05), Vector3(cx + 0.9, 0.98, Z.call(counter_d + 0.25)), Tex.color_mat(Color(0.08, 0.08, 0.09), 0.3), false)
			for sx in [-0.2, 0.9]:
				w.box(Vector3(0.45, 0.05, 0.45), Vector3(cx + sx, 0.46, Z.call(counter_d - 0.9)), Tex.color_mat(Color(0.15, 0.25, 0.4), 0.8), false)
			var bz: float = Z.call(depth - 0.33)
			w.box(Vector3(3.6, 1.6, 0.04), Vector3(cx - 0.3, 1.8, bz), Tex.color_mat(Color(0.75, 0.6, 0.4), 0.9), false)
			for k in 6:
				var px: = cx - 1.6 + (k % 3) * 1.3
				var py: = 2.2 - (k / 3) * 0.75
				w.box(Vector3(1.05, 0.62, 0.02), Vector3(px, py, bz - facing * 0.03), Tex.color_mat(Color.from_hsv(0.08 + k * 0.1, 0.25, 0.85), 0.8), false)
				w.label(["BODRUM\n3.000 ₺", "1+1\n7.500 ₺", "2+1\n14.000 ₺", "MÜSTAKİL\n22.000 ₺", "3+1\n30.000 ₺", "DUBLEKS\n50.000 ₺"][k], Vector3(px, py, bz - facing * 0.05), 18, Color(0.15, 0.1, 0.05), yaw_in, 0)
			w.label("SATILIK · KİRALIK", Vector3(cx - 0.3, 2.85, bz - facing * 0.04), 26, Color(0.1, 0.25, 0.5), yaw_in, 4)
			w.box(Vector3(0.6, 1.4, 0.5), Vector3(x0 + 0.6, 0.7, Z.call(depth - 0.6)), Tex.color_mat(Color(0.55, 0.57, 0.6), 0.4, 0.6))
			_dress_common(w, "emlak", x0, x1, zf, depth, facing, 0.6, r)
			_dress_trade(w, "emlak", x0, x1, zf, depth, facing)
		"gng":
			var black: = Tex.color_mat(Color(0.055, 0.055, 0.065), 0.85)
			var white_gng: = Tex.color_mat(Color(0.92, 0.91, 0.88), 0.75)
			var acoustic: = Tex.color_mat(Color(0.11, 0.12, 0.14), 0.95)
			var studio_floor: = Tex.color_mat(Color(0.25, 0.2, 0.17), 0.8)
			for side in [-1.0, 1.0]:
				var rack_x: float = x0 + 0.65 if side < 0 else x1 - 0.65
				w.box(Vector3(0.06, 0.06, 5.2), Vector3(rack_x, 2.0, Z.call(4.2)), w.m_metal, false)
				for k in 6:
					var d: = 2.0 + k * 0.84
					w.box(Vector3(0.35, 0.65, 0.08), Vector3(rack_x, 1.57, Z.call(d)), black if (k + int(side)) % 2 == 0 else white_gng, false)

			w.box(Vector3(2.5, 0.9, 0.75), Vector3(cx + 1.8, 0.45, Z.call(5.8)), black)
			w.points["gng_counter"] = Vector3(cx + 1.8, 0, Z.call(4.5))
			keeper = Vector3(cx + 1.8, 0, Z.call(6.6))
			w.label("GNG · KAYIT STÜDYOSU", Vector3(cx, 2.8, Z.call(8.7)), 34, Color(0.95, 0.95, 0.95), yaw_in, 0)
			for side in [-1.0, 1.0]:
				var wall_x: float = (x0 + cx - 1.2) * 0.5 if side < 0 else (x1 + cx + 1.2) * 0.5
				var wall_w: float = cx - 1.2 - x0 if side < 0 else x1 - cx - 1.2
				w.box(Vector3(wall_w, 3.2, 0.16), Vector3(wall_x, 1.6, Z.call(8.4)), acoustic)
				w.box(Vector3(0.08, 2.4, 4.0), Vector3(x0 + 0.35 if side < 0 else x1 - 0.35, 1.6, Z.call(12.2)), acoustic, false)
				w.box(Vector3(1.6, 0.08, 0.2), Vector3(cx + side * 2.6, 1.35, Z.call(12.5)), w.m_metal, false)
				w.box(Vector3(0.48, 0.85, 0.22), Vector3(cx + side * 2.6, 0.94, Z.call(12.5)), black, false)
				w.box(Vector3(0.2, 0.55, 0.2), Vector3(cx + side * 1.3, 1.25, Z.call(13.4)), w.m_metal, false)
			w.box(Vector3(x1 - x0 - 0.7, 0.05, depth - 9.0), Vector3(cx, 0.04, Z.call((depth + 9.0) * 0.5)), studio_floor, false)
			w.box(Vector3(2.6, 0.75, 1.0), Vector3(cx, 0.38, Z.call(13.8)), black)
			w.box(Vector3(1.35, 0.1, 0.55), Vector3(cx, 0.85, Z.call(13.8)), w.m_metal, false)
			w.box(Vector3(0.45, 0.36, 0.05), Vector3(cx, 1.12, Z.call(14.1)), Tex.emissive_mat(Color(0.2, 0.5, 0.8), 0.45), false)
			w.box(Vector3(2.2, 0.45, 1.1), Vector3(x0 + 1.9, 0.25, Z.call(18.5)), black)
			w.box(Vector3(2.5, 0.48, 1.1), Vector3(x1 - 2.1, 0.29, Z.call(18.5)), black)
			w.box(Vector3(1.0, 1.7, 0.55), Vector3(x1 - 1.0, 0.85, Z.call(20.8)), black)
			w.points["gng_studio"] = Vector3(cx - 0.5, 0, Z.call(11.0))
			w.points["gng_bed"] = Vector3(x1 - 3.7, 4.4, Z.call(18.5))
		"kasap":

			w.box(Vector3(4.2, 1.0, 0.9), Vector3(cx, 0.5, Z.call(counter_d)), white)
			w.box(Vector3(4.0, 0.5, 0.75), Vector3(cx, 1.25, Z.call(counter_d)), w.m_glass, false)
			for k in 7:
				w.box(Vector3(0.45, 0.12, 0.35), Vector3(cx - 1.6 + k * 0.53, 1.07, Z.call(counter_d)), Tex.color_mat(Color(0.7, 0.12, 0.12) if k % 2 == 0 else Color(0.85, 0.35, 0.3), 0.6), false)
			w.box(Vector3(bw_of(x0, x1) - 1.0, 0.05, 0.05), Vector3(cx, 2.6, Z.call(depth - 0.6)), w.m_metal, false)
			for k in 5:
				w.box(Vector3(0.3, 0.7, 0.25), Vector3(cx - 2.0 + k * 1.0, 2.15, Z.call(depth - 0.6)), Tex.color_mat(Color(0.65, 0.15, 0.12), 0.7), false)
			w.cylinder(0.45, 0.85, Vector3(x0 + 1.0, 0.43, Z.call(depth - 1.4)), wood, true)
			w.label("TAZE KUZU", Vector3(cx, 3.2, Z.call(depth - 0.33)), 40, Color(0.75, 0.1, 0.1), yaw_in, 0)
			_dress_common(w, "kasap", x0, x1, zf, depth, facing, 0.0, r)
			_dress_trade(w, "kasap", x0, x1, zf, depth, facing)
		"firin":

			w.box(Vector3(3.2, 2.6, 1.6), Vector3(cx - 1.2, 1.3, Z.call(depth - 0.9)), Tex.pbr("briket", Vector3(1, 1, 1), null, 1.0))
			w.box(Vector3(1.0, 0.6, 0.05), Vector3(cx - 1.2, 1.0, Z.call(depth - 1.72)), Tex.emissive_mat(Color(1.0, 0.45, 0.1), 2.5), false)
			for lvl in 3:
				w.box(Vector3(0.5, 0.05, 3.0), Vector3(x1 - 0.6, 0.7 + lvl * 0.55, Z.call(depth * 0.5)), wood, false)
				for k in 6:
					w.box(Vector3(0.22, 0.16, 0.42), Vector3(x1 - 0.6, 0.81 + lvl * 0.55, Z.call(depth * 0.5 - 1.25 + k * 0.5)), Tex.color_mat(Color(0.8, 0.55, 0.22), 0.8), false)
			w.box(Vector3(3.0, 1.0, 0.8), Vector3(cx + 0.8, 0.5, Z.call(counter_d)), wood)
			for k in 8:
				w.sphere(0.13, Vector3(cx - 0.3 + k * 0.3, 1.1, Z.call(counter_d)), Tex.color_mat(Color(0.85, 0.6, 0.25), 0.8))
			_dress_common(w, "firin", x0, x1, zf, depth, facing, 0.8, r)
			_dress_trade(w, "firin", x0, x1, zf, depth, facing)
		"eczane":
			w._shelf(x0 + 0.65, Z.call(depth * 0.5), depth - 3.0, false, r)
			w._shelf(x1 - 0.65, Z.call(depth * 0.5), depth - 3.0, false, r)
			w.box(Vector3(3.4, 1.0, 0.7), Vector3(cx, 0.5, Z.call(counter_d)), white)
			w.box(Vector3(0.9, 0.9, 0.12), Vector3(x0 + 1.0, 4.75, zf + facing * 0.1), Tex.emissive_mat(Color(0.1, 0.85, 0.3), 1.6), false)
			w.label("+", Vector3(x0 + 1.0, 4.75, zf + facing * 0.17), 120, Color(1, 1, 1), PI if facing < 0 else 0.0, 0)
			_dress_common(w, "eczane", x0, x1, zf, depth, facing, 0.0, r)
			_dress_trade(w, "eczane", x0, x1, zf, depth, facing)
		"kuyumcu":
			for side in [-1.0, 1.0]:
				var sx: float = x0 + 0.7 if side < 0 else x1 - 0.7
				w.box(Vector3(0.9, 0.95, depth - 3.5), Vector3(sx, 0.48, Z.call(depth * 0.5)), Tex.color_mat(Color(0.12, 0.1, 0.1), 0.3))
				w.box(Vector3(0.85, 0.35, depth - 3.6), Vector3(sx, 1.12, Z.call(depth * 0.5)), w.m_glass, false)
				# v0.45.1: vitrin içi kadife zemin, daha çok ve çeşitli altın (bilezik, kolye, gram altın)
				w.box(Vector3(0.8, 0.02, depth - 3.7), Vector3(sx, 0.965, Z.call(depth * 0.5)), Tex.color_mat(Color(0.32, 0.05, 0.08), 0.95), false)
				for k in 14:
					var gz: float = Z.call(2.1 + k * (depth - 4.2) / 14.0)
					match k % 3:
						0: w.cylinder(0.07, 0.03, Vector3(sx - 0.15, 0.99, gz), _gold, false)
						1: w.box(Vector3(0.26, 0.015, 0.05), Vector3(sx, 0.982, gz), _gold, false)
						_: w.box(Vector3(0.09, 0.02, 0.13), Vector3(sx + 0.17, 0.985, gz), _gold, false)
			w.box(Vector3(2.8, 1.0, 0.7), Vector3(cx, 0.5, Z.call(counter_d)), Tex.color_mat(Color(0.12, 0.1, 0.1), 0.3))
			w.box(Vector3(1.0, 1.4, 0.8), Vector3(x0 + 1.0, 0.7, Z.call(depth - 0.7)), Tex.color_mat(Color(0.25, 0.27, 0.3), 0.4, 0.7))
			w.label("ALTIN", Vector3(cx, 2.9, Z.call(depth - 0.33)), 44, Color(0.95, 0.75, 0.2), yaw_in, 2)
			_dress_common(w, "kuyumcu", x0, x1, zf, depth, facing, 0.0, r)
			_dress_trade(w, "kuyumcu", x0, x1, zf, depth, facing)
		"kahve":
			counter_d = 13.2
			for k in 3:
				for row in 4:
					var tp: = Vector3(x0 + 1.9 + k * 2.6, 0, Z.call(2.6 + row * 2.8))
					w.box(Vector3(0.9, 0.05, 0.9), tp + Vector3(0, 0.74, 0), wood, false)
					w.box(Vector3(0.1, 0.72, 0.1), tp + Vector3(0, 0.36, 0), w.m_metal, true)
					w.box(Vector3(0.5, 0.02, 0.3), tp + Vector3(0, 0.775, 0), Tex.color_mat(Color(0.35, 0.18, 0.08), 0.6), false)
					for s in [-0.75, 0.75]:
						w.box(Vector3(0.4, 0.45, 0.4), tp + Vector3(s, 0.22, 0), wood, false)
						w.seats.append([tp + Vector3(s, 0, 0), PI * 0.5 if s < 0 else - PI * 0.5, "kahve"])
			# v0.78.0: kaba dayıların masaları — iki okey masası (dört kişi, ıstakalar, taşlar), bir çay masası
			var dayi: Array = []
			var tile_m: = Tex.color_mat(Color(0.96, 0.94, 0.86), 0.4)
			var rack_m: = Tex.color_mat(Color(0.42, 0.24, 0.1), 0.6)
			var tile_cols: = [Color(0.8, 0.1, 0.1), Color(0.1, 0.2, 0.7), Color(0.05, 0.05, 0.05), Color(0.85, 0.6, 0.05)]
			for td in [[0, 1, true], [2, 2, true], [1, 3, false]]:
				var tp3: = Vector3(x0 + 1.9 + int(td[0]) * 2.6, 0, Z.call(2.6 + int(td[1]) * 2.8))
				var offs: Array = [Vector3(-0.75, 0, 0), Vector3(0.75, 0, 0)]
				if td[2]:
					offs += [Vector3(0, 0, 0.75), Vector3(0, 0, -0.75)]
					for oz in [0.75, -0.75]:
						w.box(Vector3(0.38, 0.45, 0.38), tp3 + Vector3(0, 0.22, oz), wood, false)
					# okey: yeşil çuha, her oyuncunun önünde ıstaka ve dizili taşlar, ortada deste ve gösterge
					w.box(Vector3(0.84, 0.006, 0.84), tp3 + Vector3(0, 0.768, 0), Tex.color_mat(Color(0.08, 0.32, 0.16), 0.9), false)
					for o in offs:
						var ov: Vector3 = o
						var along: = Vector3(0, 0, 1) if absf(ov.x) > 0.1 else Vector3(1, 0, 0)
						var rp: = tp3 + ov.normalized() * 0.33 + Vector3(0, 0.8, 0)
						w.box(Vector3(0.05, 0.05, 0.5) if absf(ov.x) > 0.1 else Vector3(0.5, 0.05, 0.05), rp, rack_m, false)
						for q in 9:
							var tpos: = rp + along * (-0.2 + q * 0.05) + Vector3(0, 0.035, 0) - ov.normalized() * 0.012
							w.box(Vector3(0.012, 0.045, 0.032) if absf(ov.x) > 0.1 else Vector3(0.032, 0.045, 0.012), tpos, tile_m, false)
							w.box(Vector3(0.013, 0.012, 0.012) if absf(ov.x) > 0.1 else Vector3(0.012, 0.012, 0.013), tpos + Vector3(0, 0.005, 0) - ov.normalized() * 0.001, Tex.color_mat(tile_cols[(q + int(td[0])) % 4], 0.5), false)
					for q in 6:
						w.box(Vector3(0.032, 0.012, 0.045), tp3 + Vector3(-0.06 + (q % 3) * 0.04, 0.777 + (q / 3) * 0.012, -0.05), tile_m, false)
					w.box(Vector3(0.032, 0.045, 0.012), tp3 + Vector3(0.06, 0.8, 0.05), tile_m, false)
				for o in offs:
					var ov2: Vector3 = o
					dayi.append([tp3 + ov2, atan2(- ov2.x, - ov2.z), bool(td[2])])
				# çay bardakları
				for o in offs:
					w.cylinder(0.025, 0.07, tp3 + (o as Vector3) * 0.45 + Vector3(0.12, 0.81, 0.0), Tex.color_mat(Color(0.6, 0.15, 0.05, 0.85), 0.1), false)
			w.points["kahve_dayilar"] = dayi
			for dd in dayi:
				for si in range(w.seats.size() - 1, -1, -1):
					if (w.seats[si][0] as Vector3).distance_to(dd[0]) < 0.2:
						w.seats.remove_at(si)
			w.box(Vector3(3.0, 1.0, 0.7), Vector3(cx, 0.5, Z.call(counter_d + 0.6)), wood)
			w.cylinder(0.25, 0.7, Vector3(cx - 0.8, 1.35, Z.call(counter_d + 0.6)), Tex.color_mat(Color(0.75, 0.6, 0.3), 0.3, 0.8))
			w.box(Vector3(1.4, 0.8, 0.06), Vector3(x1 - 0.34, 2.3, Z.call(depth * 0.5)), Tex.emissive_mat(Color(0.3, 0.55, 0.35), 0.6), false)

			var back_d: = 17.0
			for seg in [[x0, cx - 1.25], [cx + 1.25, x1]]:
				var seg_w: float = seg[1] - seg[0]
				# v0.78.0: bölme duvarı tavana kadar — eskiden 3 m'de bitiyordu, üstteki 1 m boşluktan arka oda görünüyordu
				w.box(Vector3(seg_w, 4.0, 0.18), Vector3((seg[0] + seg[1]) * 0.5, 2.0, Z.call(back_d)), w.m_wood)
			w.box(Vector3(2.5, 1.3, 0.18), Vector3(cx, 3.35, Z.call(back_d)), w.m_wood)
			var secret: = StaticBody3D.new()
			secret.name = "KahveGizliKapi"
			secret.position = Vector3(cx, 1.35, Z.call(back_d))
			var secret_shape: = CollisionShape3D.new()
			var secret_box: = BoxShape3D.new()
			secret_box.size = Vector3(2.5, 2.7, 0.25)
			secret_shape.shape = secret_box
			secret.add_child(secret_shape)
			var secret_mesh: = MeshInstance3D.new()
			var secret_panel: = BoxMesh.new()
			secret_panel.size = secret_box.size
			secret_mesh.mesh = secret_panel
			secret_mesh.material_override = w.m_wood
			secret.add_child(secret_mesh)
			var handle: = MeshInstance3D.new()
			var handle_box: = BoxMesh.new()
			handle_box.size = Vector3(0.12, 0.36, 0.08)
			handle.mesh = handle_box
			handle.material_override = w.m_metal
			handle.position = Vector3(0.95, -0.2, facing * 0.18)
			secret.add_child(handle)
			w.geo_root.add_child(secret)
			w.shops["kahve"]["secret_door"] = secret
			w.shops["kahve"]["secret_door_shape"] = secret_shape
			w.points["kahve_gizli_kapi"] = Vector3(cx, 0, Z.call(back_d - 1.1))
			var shadow_wood: = Tex.color_mat(Color(0.12, 0.09, 0.075), 0.82)
			for sx in [x0 + 0.34, x1 - 0.34]:
				w.box(Vector3(0.06, 3.15, depth - back_d), Vector3(sx, 1.575, Z.call((depth + back_d) * 0.5)), shadow_wood, false)
			w.box(Vector3(x1 - x0 - 0.55, 3.15, 0.06), Vector3(cx, 1.575, Z.call(depth - 0.35)), shadow_wood, false)
			w.box(Vector3(x1 - x0, 0.05, depth - back_d), Vector3(cx, 3.93, Z.call((depth + back_d) * 0.5)), shadow_wood, false)
			var felt: = Tex.color_mat(Color(0.045, 0.2, 0.11), 0.88)
			for row in 2:
				for tx in [cx - 2.4, cx + 2.4]:
					var tp2: = Vector3(tx, 0, Z.call(21.0 + row * 4.4))
					w.box(Vector3(2.3, 0.1, 1.5), tp2 + Vector3(0, 0.76, 0), felt)
					w.box(Vector3(0.14, 0.7, 0.14), tp2 + Vector3(0, 0.37, 0), wood)
					for sx in [-0.95, 0.95]:
						w.box(Vector3(0.48, 0.5, 0.48), tp2 + Vector3(sx, 0.25, 1.1), wood, false)
						w.seats.append([tp2 + Vector3(sx, 0, 1.1), PI, "kahve_kumar"])
					for chip in 5:
						w.cylinder(0.07, 0.025, tp2 + Vector3((chip - 2) * 0.22, 0.84, 0), Tex.color_mat(Color(0.8, 0.12, 0.1) if chip % 2 == 0 else Color(0.9, 0.8, 0.2), 0.5), false)
					w.box(Vector3(0.5, 0.1, 0.5), tp2 + Vector3(0, 3.65, 0), Tex.emissive_mat(Color(0.9, 0.67, 0.25), 1.0), false)
			for lx in [cx - 3.1, cx + 3.1]:
				var lamp: = OmniLight3D.new()
				lamp.position = Vector3(lx, 3.25, Z.call(23.5))
				lamp.omni_range = 7.5
				lamp.light_energy = 0.6
				lamp.light_color = Color(1.0, 0.7, 0.36)
				lamp.shadow_enabled = false
				w.geo_root.add_child(lamp)
			w.box(Vector3(1.6, 0.8, 0.06), Vector3(cx, 2.25, Z.call(depth - 0.39)), w.m_metal, false)
			w.label("KARTLAR AÇIK", Vector3(cx, 2.25, Z.call(depth - 0.46)), 30, Color(0.9, 0.75, 0.42), yaw_in, 4)
			w.points["kahve_arka_oda"] = Vector3(cx, 0, Z.call(23.5))
			keeper = Vector3(cx + 0.9, 0, Z.call(14.0))
		"market":
			# v0.30.0: zincir market düzeni (BakkalDecor)
			BakkalDecor.bulvar_market(w, x0, x1, zf, depth, facing)
			keeper = Vector3(x1 - 2.2, 0, Z.call(2.6))
		"kebap":
			w.box(Vector3(3.6, 1.0, 0.8), Vector3(cx, 0.5, Z.call(counter_d)), Tex.color_mat(Color(0.6, 0.6, 0.62), 0.3, 0.7))
			w.cylinder(0.25, 1.1, Vector3(cx - 1.0, 1.55, Z.call(counter_d + 0.9)), Tex.color_mat(Color(0.55, 0.3, 0.12), 0.8))
			w.box(Vector3(0.6, 1.3, 0.2), Vector3(cx - 1.0, 1.6, Z.call(counter_d + 1.3)), Tex.emissive_mat(Color(1.0, 0.4, 0.1), 1.4), false)
			for k in 3:
				var tp2: = Vector3(x0 + 1.9 + k * 2.6, 0, Z.call(3.0))
				w.box(Vector3(0.9, 0.05, 0.9), tp2 + Vector3(0, 0.74, 0), white, false)
				w.box(Vector3(0.1, 0.72, 0.1), tp2 + Vector3(0, 0.36, 0), w.m_metal, true)
				for s in [-0.7, 0.7]:
					w.box(Vector3(0.4, 0.45, 0.4), tp2 + Vector3(s, 0.22, 0), Tex.color_mat(Color(0.75, 0.15, 0.1), 0.6), false)
					w.seats.append([tp2 + Vector3(s, 0, 0), PI * 0.5 if s < 0 else - PI * 0.5, "kebap"])
				# v0.28.1: kırmızı-beyaz örtü, sos şişeleri, peçetelik
				w.box(Vector3(0.92, 0.01, 0.92), tp2 + Vector3(0, 0.77, 0), Tex.color_mat(Color(0.85, 0.12, 0.1), 0.8), false)
				w.cylinder(0.025, 0.14, tp2 + Vector3(0.15, 0.85, 0.1), Tex.color_mat(Color(0.8, 0.1, 0.05), 0.3), false)
				w.cylinder(0.025, 0.14, tp2 + Vector3(0.22, 0.85, -0.05), Tex.color_mat(Color(0.95, 0.8, 0.15), 0.3), false)
				w.box(Vector3(0.12, 0.1, 0.06), tp2 + Vector3(-0.1, 0.83, 0), w.m_metal, false)
			# v0.28.1: davlumbaz, kömürlü mangal ateşi, ışıklı menü, içecek dolabı, lavabo, çini bant
			var steel2: = Tex.color_mat(Color(0.78, 0.79, 0.82), 0.2, 0.9)
			w.box(Vector3(2.4, 0.5, 1.0), Vector3(cx + 0.8, 2.6, Z.call(counter_d + 1.1)), steel2, false)
			w.box(Vector3(1.6, 0.04, 0.5), Vector3(cx + 0.8, 1.03, Z.call(counter_d + 0.0)), Tex.emissive_mat(Color(1.0, 0.3, 0.05), 1.6), false)
			for k in 7:
				w.box(Vector3(0.14, 0.04, 0.06), Vector3(cx + 0.25 + k * 0.18, 1.07, Z.call(counter_d)), Tex.color_mat(Color(0.45, 0.22, 0.1), 0.8), false)
			w.box(Vector3(3.6, 0.8, 0.06), Vector3(cx, 2.55, Z.call(depth - 0.3)), Tex.color_mat(Color(0.08, 0.08, 0.09), 0.5), false)
			w.label("ADANA 220 ₺ · URFA 220 ₺ · BEYTİ 260 ₺\nLAHMACUN 60 ₺ · AYRAN 20 ₺ · KÜNEFE 120 ₺", Vector3(cx, 2.55, Z.call(depth - 0.34)), 22, Color(1, 0.85, 0.4), 0.0 if facing > 0 else PI, 1)
			w.box(Vector3(0.9, 2.0, 0.6), Vector3(x1 - 0.6, 1.0, Z.call(depth - 0.6)), Tex.color_mat(Color(0.75, 0.1, 0.1), 0.4))
			w.box(Vector3(0.75, 1.6, 0.02), Vector3(x1 - 0.6, 1.05, Z.call(depth - 0.92)), Tex.emissive_mat(Color(0.75, 0.9, 1.0), 0.5), false)
			w.box(Vector3(0.45, 0.85, 0.4), Vector3(x0 + 0.35, 0.42, Z.call(depth - 1.2)), Tex.color_mat(Color(0.95, 0.95, 0.94), 0.4))
			w.box(Vector3((x1 - x0) - 0.4, 1.0, 0.03), Vector3(cx, 0.55, Z.call(depth - 0.17)), Tex.color_mat(Color(0.75, 0.12, 0.1), 0.35), false)
		"spor":
			keeper = _gym_interior(w, x0, x1, zf, depth, facing)
	w.points["k_" + kind] = keeper
	w.points["ky_" + kind] = yaw_in

static func _retail_interior(w: WorldBuilder, kind: String, x0: float, x1: float, zf: float, depth: float, facing: float) -> void :
	var cx: = (x0 + x1) * 0.5
	var Z: = func(d: float) -> float: return zf - facing * d
	var counter: = depth - 2.4
	var dark: = Tex.color_mat(Color(0.16, 0.18, 0.21), 0.6)
	var pale: = Tex.color_mat(Color(0.89, 0.87, 0.82), 0.55)
	var accent: Color = SHOPS[kind][1]
	var bright: = Tex.color_mat(accent.lightened(0.28), 0.55)
	w.box(Vector3(2.9, 0.85, 0.85), Vector3(cx + 0.9, 0.43, Z.call(counter)), dark)
	w.box(Vector3(3.0, 0.07, 0.9), Vector3(cx + 0.9, 0.89, Z.call(counter)), bright, false)
	w.box(Vector3(0.95, 1.7, 0.55), Vector3(x1 - 0.85, 0.85, Z.call(depth - 0.7)), pale)
	w.label(SHOPS[kind][0], Vector3(cx, 2.9, Z.call(depth - 0.33)), 38, accent, PI if facing < 0 else 0.0, 2)
	for side in [-1.0, 1.0]:
		if (side < 0.0 and kind in ["sigorta", "bufe"]) or kind == "terzi":
			continue   # v0.42.2: bu dükkânlarda duvar dibinde dolap/buzdolabı/askı var, raf onların içinden geçiyordu
		var sx: float = x0 + 0.75 if side < 0 else x1 - 0.75
		for level in 3:
			w.box(Vector3(0.65, 0.06, depth - 3.0), Vector3(sx, 0.65 + level * 0.62, Z.call(depth * 0.52)), dark, false)
		# v0.42.2: raflar duvardan 0,4 m açıkta havada duruyordu — arka pano, yan dikmeler, alt baza ve üst kapak eklendi
		var back_x: float = sx + side * 0.31   # v0.45.1: pano duvar tarafında olmalı (önceden rafların önünü kapatıyordu)
		var mid_z: float = Z.call(depth * 0.52)
		var half_l: = (depth - 3.0) * 0.5
		w.box(Vector3(0.03, 2.25, depth - 3.0), Vector3(back_x, 1.125, mid_z), pale, false)
		w.box(Vector3(0.65, 0.14, depth - 3.0), Vector3(sx, 0.07, mid_z), dark, false)
		w.box(Vector3(0.65, 0.04, depth - 3.0), Vector3(sx, 2.23, mid_z), dark, false)
		for e in [-1.0, 1.0]:
			w.box(Vector3(0.65, 2.25, 0.04), Vector3(sx, 1.125, mid_z + e * (half_l - 0.02)), dark, false)
		ShopInteriors._collider_box(w, Vector3(0.65, 2.25, depth - 3.0), Vector3(sx, 1.125, mid_z))
	match kind:
		"cicekci":
			for i in 10:
				var px: = x0 + 1.4 if i < 5 else x1 - 1.4
				var pz: float = Z.call(2.0 + (i % 5) * 1.25)
				w.cylinder(0.2, 0.3, Vector3(px, 0.34, pz), pale)
				w.cylinder(0.025, 0.55, Vector3(px, 0.72, pz), Tex.color_mat(Color(0.12, 0.35, 0.13), 0.85))
				w.sphere(0.15, Vector3(px, 1.0, pz), Tex.color_mat(Color.from_hsv(fmod(i * 0.13, 1.0), 0.75, 0.82), 0.7))
		"terzi":
			for side in [-1.0, 1.0]:
				var sx: float = x0 + 1.1 if side < 0 else x1 - 1.1
				w.box(Vector3(0.06, 0.06, 5.0), Vector3(sx, 2.15, Z.call(4.3)), w.m_metal, false)
				for i in 7:
					w.box(Vector3(0.7, 0.9, 0.12), Vector3(sx, 1.5, Z.call(1.5 + i * 0.75)), Tex.color_mat(Color.from_hsv(fmod(i * 0.12 + 0.5, 1.0), 0.25, 0.52), 0.9), false)
			w.box(Vector3(0.7, 0.25, 0.32), Vector3(cx + 0.7, 1.15, Z.call(counter)), pale, false)
		"ayakkabi":
			pass   # v0.59.0: raflar _dress_retail'de dolduruluyor
		"sigorta":
			for i in 3:
				w.box(Vector3(0.7, 1.5, 0.8), Vector3(x0 + 1.1, 0.75, Z.call(2.0 + i * 1.5)), dark)
			w.box(Vector3(0.55, 0.42, 0.07), Vector3(cx + 0.9, 1.15, Z.call(counter)), Tex.emissive_mat(Color(0.23, 0.65, 0.93), 0.45), false)
		"zuccaciye":
			pass
		"bufe":
			w.box(Vector3(1.35, 1.9, 0.8), Vector3(x0 + 1.15, 0.95, Z.call(4.5)), pale)
			w.box(Vector3(1.2, 1.45, 0.04), Vector3(x0 + 1.15, 1.0, Z.call(4.5) - facing * 0.42), w.m_glass, false)
		"nalbur":
			pass
		"kirtasiye":
			pass
		"telefoncu":
			w.box(Vector3(2.3, 0.85, 2.5), Vector3(cx - 2.6, 0.43, Z.call(4.0)), dark)
			w.box(Vector3(2.4, 0.08, 2.6), Vector3(cx - 2.6, 0.9, Z.call(4.0)), bright, false)
			for j in 2:
				for k in 3:
					var px: = cx - 3.35 + k * 0.75
					var pz: float = Z.call(3.35 + j * 1.1)
					w.box(Vector3(0.3, 0.57, 0.045), Vector3(px, 1.25, pz), dark, false)
					w.box(Vector3(0.25, 0.46, 0.012), Vector3(px, 1.25, pz + facing * 0.03), Tex.emissive_mat(Color(0.12 + k * 0.1, 0.48 + j * 0.12, 0.81), 0.32), false)
					w.box(Vector3(0.36, 0.03, 0.22), Vector3(px, 0.98, pz), w.m_metal, false)
		"doviz":
			w.box(Vector3(3.2, 1.55, 0.08), Vector3(cx - 1.0, 2.2, Z.call(depth - 0.34)), dark, false)
			w.label("USD  AL 45  / SAT 50\nEUR  AL 52  / SAT 58", Vector3(cx - 1.0, 2.2, Z.call(depth - 0.42)), 34, Color(0.75, 1.0, 0.55), PI if facing < 0 else 0.0, 2)
	_dress_retail(w, kind, x0, x1, zf, depth, facing)

## v0.59.0: Çarşıbaşı dükkânları bomboştu (çıplak raflar, beyaz duvar). Ortak dekor: renkli lambri ve duvar bandı,
## sarkıt lambalar, orta halı, tezgâhta POS-kasa-poşet, saksı, saat, çerçeveler; raflar türüne göre dolu;
## ortada türüne özgü teşhir adası.
static func _dress_retail(w: WorldBuilder, kind: String, x0: float, x1: float, zf: float, depth: float, facing: float) -> void:
	var cx: = (x0 + x1) * 0.5
	var bw: = x1 - x0
	var Z: = func(d: float) -> float: return zf - facing * d
	var P: = func(x: float, y: float, d: float) -> Vector3: return Vector3(cx + x, y, Z.call(d))
	var rng: = RandomNumberGenerator.new()
	rng.seed = int(absf(cx) * 7.0 + depth * 3.0) + kind.hash()
	var yaw_in: = PI if facing < 0 else 0.0
	var accent: Color = SHOPS[kind][1]
	var acc: = Tex.color_mat(accent, 0.6)
	var acc_l: = Tex.color_mat(accent.lightened(0.55), 0.8)
	var wood: = Tex.color_mat(Color(0.5, 0.33, 0.18), 0.55)
	var dark: = Tex.color_mat(Color(0.14, 0.15, 0.17), 0.5)
	var white: = Tex.color_mat(Color(0.95, 0.95, 0.94), 0.4)
	var metal: = Tex.color_mat(Color(0.75, 0.76, 0.78), 0.25, 0.85)
	var counter: = depth - 2.4
	_dress_common(w, kind, x0, x1, zf, depth, facing, 0.9, rng)
	# raflar: türüne göre dolu
	var skip_l: bool = kind in ["sigorta", "bufe", "terzi"]
	var skip_r: bool = kind == "terzi"
	for side in [-1.0, 1.0]:
		if (side < 0 and skip_l) or (side > 0 and skip_r):
			continue
		var sx: float = x0 + 0.75 if side < 0 else x1 - 0.75
		var n: = int((depth - 3.4) / 0.36)
		for level in 3:
			var y0: = 0.68 + level * 0.62
			for i in n:
				var d: = 1.7 + i * 0.36 + 0.18
				var p: = Vector3(sx, y0, Z.call(d))
				_shelf_item(w, kind, p, rng, i + level * 7 + (0 if side < 0 else 3))
	# ortada türüne özgü teşhir adası
	var ic: Vector3 = P.call(-0.4, 0.0, 4.6)
	var iw: = minf(bw - 3.4, 2.6)
	match kind:
		"cicekci":
			for k in 6:
				var bp: = ic + Vector3(-iw * 0.5 + 0.3 + (k % 3) * (iw - 0.6) / 2.0, 0, -0.45 + (k / 3) * 0.9)
				w.cylinder(0.2, 0.42, bp + Vector3(0, 0.21, 0), metal, k == 0)
				for f in 7:
					var a: = f * 0.9
					w.cylinder(0.012, 0.5, bp + Vector3(cos(a) * 0.08, 0.6, sin(a) * 0.08), Tex.color_mat(Color(0.2, 0.45, 0.18), 0.8), false)
					w.sphere(0.07, bp + Vector3(cos(a) * 0.1, 0.88, sin(a) * 0.1), Tex.color_mat(Color.from_hsv(fmod(k * 0.17 + f * 0.02, 1.0), 0.7, 0.92), 0.7))
		"ayakkabi":
			w.box(Vector3(iw, 0.42, 1.0), ic + Vector3(0, 0.21, 0), acc_l)
			for k in 4:
				_shoe(w, ic + Vector3(-iw * 0.5 + 0.35 + k * (iw - 0.7) / 3.0, 0.42, 0), [Color(0.95, 0.95, 0.93), Color(0.1, 0.1, 0.11), Color(0.35, 0.2, 0.12), Color(0.85, 0.15, 0.15)][k])
			w.box(Vector3(0.5, 1.8, 0.06), P.call(bw * 0.5 - 1.3, 1.0, 1.2), Tex.color_mat(Color(0.78, 0.86, 0.92), 0.02, 1.0), false)
			w.box(Vector3(0.58, 1.88, 0.04), P.call(bw * 0.5 - 1.3, 1.0, 1.23), dark, false)
		"sigorta":
			for k in 2:
				var dp: = ic + Vector3(-0.8 + k * 1.8, 0, 0.3)
				w.box(Vector3(1.3, 0.05, 0.7), dp + Vector3(0, 0.75, 0), wood, false)
				for sx2 in [-0.55, 0.55]:
					w.box(Vector3(0.05, 0.75, 0.6), dp + Vector3(sx2, 0.37, 0), dark, true)
				w.box(Vector3(0.5, 0.32, 0.03), dp + Vector3(0, 1.0, -facing * 0.2), dark, false)
				w.box(Vector3(0.45, 0.27, 0.01), dp + Vector3(0, 1.0, -facing * 0.18), Tex.emissive_mat(Color(0.3, 0.6, 0.95), 0.6), false)
				w.box(Vector3(0.45, 0.06, 0.45), dp + Vector3(0, 0.46, facing * 0.6), acc, false)
				w.box(Vector3(0.45, 0.45, 0.05), dp + Vector3(0, 0.7, facing * 0.82), acc, false)
			w.box(Vector3(0.4, 1.4, 0.3), P.call(bw * 0.5 - 1.3, 0.7, 1.5), acc_l)
			for k in 4:
				w.box(Vector3(0.3, 0.2, 0.02), P.call(bw * 0.5 - 1.3, 0.5 + k * 0.28, 1.5 - 0.16 * facing / absf(facing)), Tex.color_mat(Color.from_hsv(0.55 + k * 0.05, 0.5, 0.9), 0.8), false)
		"zuccaciye":
			w.box(Vector3(iw, 0.8, 1.0), ic + Vector3(0, 0.4, 0), white)
			w.box(Vector3(iw + 0.06, 0.03, 1.06), ic + Vector3(0, 0.81, 0), Tex.color_mat(Color(0.8, 0.92, 0.98, 0.5), 0.05, 0.3), false)
			for k in 5:
				var tp: = ic + Vector3(-iw * 0.5 + 0.3 + k * (iw - 0.6) / 4.0, 0.83, 0)
				w.cylinder(0.14, 0.02, tp + Vector3(0, 0.01, 0.2), white, false)
				w.cylinder(0.05, 0.08, tp + Vector3(0, 0.06, 0.2), white, false)
				w.cylinder(0.07, 0.26 + (k % 2) * 0.1, tp + Vector3(0, 0.15, -0.22), Tex.color_mat(Color.from_hsv(0.5 + k * 0.08, 0.4, 0.85, 0.75), 0.05, 0.3), false)
		"bufe":
			w.box(Vector3(1.6, 1.0, 0.5), P.call(bw * 0.5 - 1.1, 0.5, 1.7), Tex.color_mat(Color(0.85, 0.2, 0.15), 0.4))
			w.label("SOĞUK İÇECEK", P.call(bw * 0.5 - 1.1, 0.75, 1.7) - Vector3(0, 0, facing * 0.26), 18, Color(1, 1, 1), yaw_in, 2)
			for k in 3:
				w.box(Vector3(0.44, 0.3, 0.5), ic + Vector3(-0.6 + k * 0.6, 0.15, 0), Tex.color_mat(Color.from_hsv(0.08 * k, 0.7, 0.85), 0.7))
		"nalbur":
			w.box(Vector3(iw, 1.6, 0.06), ic + Vector3(0, 1.1, 0), Tex.color_mat(Color(0.75, 0.6, 0.4), 0.9))
			for k in 18:
				w.box(Vector3(0.05, 0.3, 0.04), ic + Vector3(-iw * 0.5 + 0.25 + (k % 6) * (iw - 0.5) / 5.0, 0.6 + (k / 6) * 0.45, 0.05), Tex.color_mat([Color(0.85, 0.15, 0.1), Color(0.2, 0.2, 0.22), Color(0.95, 0.75, 0.1)][k % 3], 0.4, 0.3), false)
			w.box(Vector3(iw, 0.3, 0.6), ic + Vector3(0, 0.15, 0), dark)
			for k in 6:
				w.cylinder(0.13, 0.22, ic + Vector3(-0.6 + (k % 3) * 0.6, 0.41 + (k / 3) * 0.23, -0.15 * facing), Tex.color_mat(Color.from_hsv(k * 0.15, 0.6, 0.85), 0.4, 0.4), false)
		"kirtasiye":
			w.box(Vector3(iw, 0.8, 1.0), ic + Vector3(0, 0.4, 0), wood)
			for k in 12:
				var hp: = ic + Vector3(-iw * 0.5 + 0.25 + (k % 6) * (iw - 0.5) / 5.0, 0.8, -0.25 + (k / 6) * 0.5)
				for j in 1 + k % 4:
					w.box(Vector3(0.26, 0.04, 0.34), hp + Vector3(0, 0.02 + j * 0.042, 0), Tex.color_mat(Color.from_hsv(fmod(k * 0.11 + j * 0.3, 1.0), 0.6, 0.85), 0.8), false)
			w.cylinder(0.02, 0.25, ic + Vector3(iw * 0.5 - 0.25, 0.92, 0), dark, false)
			w.sphere(0.17, ic + Vector3(iw * 0.5 - 0.25, 1.15, 0), Tex.color_mat(Color(0.3, 0.55, 0.85), 0.5))
		"telefoncu":
			for k in 4:
				w.box(Vector3(0.9, 0.6, 0.03), P.call(bw * 0.5 - 0.33, 1.9, 2.0 + k * 1.2), Tex.emissive_mat(Color.from_hsv(0.55 + k * 0.08, 0.6, 0.9), 0.35), false)
		"doviz":
			w.box(Vector3(bw - 1.0, 0.04, 0.04), P.call(0, 1.0, counter - 1.0), metal, false)
			for k in 4:
				w.cylinder(0.04, 1.0, P.call(-bw * 0.5 + 0.6 + k * (bw - 1.2) / 3.0, 0.5, counter - 1.0), metal, false)
			w.box(Vector3(2.6, 1.1, 0.03), P.call(0.9, 1.55, counter - 0.38), Tex.color_mat(Color(0.75, 0.88, 0.95, 0.35), 0.05, 0.3), false)
			w.box(Vector3(0.8, 1.2, 0.7), P.call(bw * 0.5 - 0.7, 0.6, depth - 0.6), Tex.color_mat(Color(0.3, 0.32, 0.35), 0.3, 0.7))
			w.cylinder(0.1, 0.03, P.call(bw * 0.5 - 0.7, 0.75, depth - 0.95), metal, false)
			for k in 3:
				w.box(Vector3(0.45, 0.45, 0.45), P.call(-bw * 0.5 + 0.8, 0.22, 2.0 + k * 0.6), acc, false)
		"terzi":
			for k in 3:
				var mp: = ic + Vector3(-0.9 + k * 0.9, 0, 0)
				w.cylinder(0.02, 1.0, mp + Vector3(0, 0.5, 0), dark, false)
				w.cylinder(0.17, 0.62, mp + Vector3(0, 1.3, 0), Tex.color_mat([Color(0.25, 0.27, 0.35), Color(0.45, 0.33, 0.25), Color(0.6, 0.6, 0.62)][k], 0.8), false)
				w.sphere(0.07, mp + Vector3(0, 1.67, 0), dark)
			w.box(Vector3(1.2, 0.05, 0.6), P.call(-bw * 0.5 + 1.3, 0.78, counter), wood, false)
			w.box(Vector3(0.45, 0.28, 0.2), P.call(-bw * 0.5 + 1.3, 0.95, counter), white, false)
	if kind in ["telefoncu", "terzi"]:
		pass

## v0.59.0: dükkânların ortak süsü (lambri, bant, halı, sarkıt lamba, tezgâh üstü, saat, çerçeve, saksı)
static func _dress_common(w: WorldBuilder, kind: String, x0: float, x1: float, zf: float, depth: float, facing: float, counter_x: float, rng: RandomNumberGenerator) -> void:
	var cx: = (x0 + x1) * 0.5
	var bw: = x1 - x0
	var Z: = func(d: float) -> float: return zf - facing * d
	var P: = func(x: float, y: float, d: float) -> Vector3: return Vector3(cx + x, y, Z.call(d))
	var accent: Color = SHOPS[kind][1]
	var acc: = Tex.color_mat(accent, 0.6)
	var acc_l: = Tex.color_mat(accent.lightened(0.55), 0.8)
	var wood: = Tex.color_mat(Color(0.5, 0.33, 0.18), 0.55)
	var dark: = Tex.color_mat(Color(0.14, 0.15, 0.17), 0.5)
	var white: = Tex.color_mat(Color(0.95, 0.95, 0.94), 0.4)
	var counter: = depth - 2.4
	# lambri + bant (yan duvarlar ve arka duvar)
	for side in [-1.0, 1.0]:
		var wx: float = x0 + 0.32 if side < 0 else x1 - 0.32
		w.box(Vector3(0.03, 0.9, depth - 0.8), Vector3(wx, 0.45, Z.call(depth * 0.5)), acc_l, false)
		w.box(Vector3(0.04, 0.06, depth - 0.8), Vector3(wx, 0.92, Z.call(depth * 0.5)), acc, false)
		w.box(Vector3(0.03, 0.16, depth - 0.8), Vector3(wx, 2.75, Z.call(depth * 0.5)), acc, false)
	w.box(Vector3(bw - 0.7, 0.9, 0.03), P.call(0, 0.45, depth - 0.32), acc_l, false)
	w.box(Vector3(bw - 0.7, 0.16, 0.04), P.call(0, 2.75, depth - 0.32), acc, false)
	# orta halı (koşucu)
	w.box(Vector3(1.6, 0.012, depth - 4.5), P.call(0, 0.012, (depth - 2.6) * 0.5 + 0.4), acc, false)
	w.box(Vector3(1.3, 0.014, depth - 4.8), P.call(0, 0.014, (depth - 2.6) * 0.5 + 0.4), acc_l, false)
	# sarkıt lambalar
	for k in 2:
		var lp: Vector3 = P.call(0, 0, 2.2 + k * (depth * 0.5 - 1.6))
		w.box(Vector3(0.02, 0.6, 0.02), lp + Vector3(0, 2.95, 0), dark, false)
		w.cylinder(0.24, 0.2, lp + Vector3(0, 2.58, 0), acc, false)
		w.sphere(0.09, lp + Vector3(0, 2.46, 0), Tex.emissive_mat(Color(1, 0.92, 0.75), 2.0))
	# tezgâh üstü: POS, kasa ekranı, poşet rulosu, kartvizitlik
	var cpos: Vector3 = P.call(counter_x, 0.0, counter)
	w.box(Vector3(0.36, 0.22, 0.3), cpos + Vector3(-1.0, 1.04, 0), dark, false)
	w.box(Vector3(0.3, 0.2, 0.02), cpos + Vector3(-1.0, 1.24, facing * 0.12), Tex.emissive_mat(Color(0.25, 0.9, 0.5), 0.8), false)
	w.box(Vector3(0.1, 0.03, 0.16), cpos + Vector3(-0.55, 0.94, 0), dark, false)
	w.cylinder(0.08, 0.25, cpos + Vector3(0.9, 1.05, 0), white, false)
	w.box(Vector3(0.16, 0.08, 0.1), cpos + Vector3(0.3, 0.97, 0), acc, false)
	# arka duvar: saat, iki çerçeve, köşede saksı
	w.cylinder(0.2, 0.04, P.call(-bw * 0.32, 2.3, depth - 0.34), white, false)
	w.box(Vector3(0.02, 0.14, 0.02), P.call(-bw * 0.32, 2.35, depth - 0.37), dark, false)
	for k in 2:
		var fx: float = -bw * 0.32 + 0.8 + k * 0.7
		w.box(Vector3(0.55, 0.42, 0.03), P.call(fx, 1.9, depth - 0.33), wood, false)
		w.box(Vector3(0.45, 0.32, 0.02), P.call(fx, 1.9, depth - 0.35), Tex.color_mat(Color.from_hsv(rng.randf(), 0.35, 0.85), 0.8), false)
	var pot: Vector3 = P.call(-bw * 0.5 + 0.8, 0.0, 1.0)
	w.cylinder(0.22, 0.45, pot + Vector3(0, 0.23, 0), Tex.color_mat(Color(0.75, 0.4, 0.25), 0.8), true)
	w.sphere(0.42, pot + Vector3(0, 0.85, 0), Tex.color_mat(Color(0.25, 0.5, 0.22), 0.9))
	w.sphere(0.3, pot + Vector3(0.15, 1.15, 0.1), Tex.color_mat(Color(0.32, 0.58, 0.26), 0.9))

## v0.59.0: kasap / fırın / eczane / kuyumcu / emlak — türüne özgü ek dekor
static func _dress_trade(w: WorldBuilder, kind: String, x0: float, x1: float, zf: float, depth: float, facing: float) -> void:
	var cx: = (x0 + x1) * 0.5
	var bw: = x1 - x0
	var Z: = func(d: float) -> float: return zf - facing * d
	var P: = func(x: float, y: float, d: float) -> Vector3: return Vector3(cx + x, y, Z.call(d))
	var yaw_in: = PI if facing < 0 else 0.0
	var white: = Tex.color_mat(Color(0.95, 0.95, 0.94), 0.4)
	var dark: = Tex.color_mat(Color(0.14, 0.15, 0.17), 0.5)
	var wood: = Tex.color_mat(Color(0.5, 0.33, 0.18), 0.55)
	var metal: = Tex.color_mat(Color(0.75, 0.76, 0.78), 0.25, 0.85)
	var gold: = Tex.color_mat(Color(0.95, 0.75, 0.25), 0.25, 0.9)
	var counter: = depth - 2.4
	match kind:
		"kasap":
			# soğuk dolap (sol duvar), terazi, et kütüğü bıçakları, "HELAL" tabelası, beyaz-kırmızı fayans bandı
			var fx: = x0 + 0.75
			w.box(Vector3(0.8, 2.0, 2.4), Vector3(fx, 1.0, Z.call(3.2)), white)
			w.box(Vector3(0.02, 1.6, 2.2), Vector3(fx + 0.41, 1.05, Z.call(3.2)), Tex.emissive_mat(Color(0.85, 0.95, 1.0), 0.5), false)
			for k in 12:
				w.box(Vector3(0.3, 0.1, 0.32), Vector3(fx + 0.1, 0.5 + (k / 4) * 0.5, Z.call(2.3 + (k % 4) * 0.6)), Tex.color_mat([Color(0.72, 0.12, 0.14), Color(0.86, 0.36, 0.32), Color(0.95, 0.85, 0.8)][k % 3], 0.6), false)
			w.box(Vector3(0.36, 0.08, 0.3), P.call(-1.4, 1.04, counter), metal, false)
			w.box(Vector3(0.3, 0.2, 0.04), P.call(-1.4, 1.2, counter - 0.15), Tex.emissive_mat(Color(1.0, 0.3, 0.2), 0.8), false)
			for k in 3:
				w.box(Vector3(0.03, 0.3, 0.08), Vector3(x0 + 1.0 + (k - 1) * 0.1, 1.05, Z.call(depth - 1.4)), metal, false)
			w.box(Vector3(1.0, 0.4, 0.04), P.call(bw * 0.3, 2.55, depth - 0.33), Tex.color_mat(Color(0.1, 0.45, 0.2), 0.6), false)
			w.label("HELAL", P.call(bw * 0.3, 2.55, depth - 0.36), 30, Color(1, 1, 1), yaw_in, 0)
		"firin":
			# önde iki masa + sandalye, un çuvalları, simit sepeti
			for k in 2:
				var tp: Vector3 = P.call(-bw * 0.25 + k * bw * 0.35, 0, 2.6)
				w.cylinder(0.4, 0.05, tp + Vector3(0, 0.74, 0), wood, false)
				w.cylinder(0.05, 0.72, tp + Vector3(0, 0.36, 0), dark, true)
				w.cylinder(0.03, 0.12, tp + Vector3(0.1, 0.82, 0), Tex.color_mat(Color(0.7, 0.2, 0.05, 0.85), 0.1), false)
				for a in [0.0, PI]:
					var c: = tp + Vector3(cos(a) * 0.65, 0, sin(a) * 0.65)
					w.box(Vector3(0.38, 0.05, 0.38), c + Vector3(0, 0.45, 0), wood, false)
					w.box(Vector3(0.04, 0.45, 0.04), c + Vector3(0, 0.22, 0), dark, false)
			for k in 3:
				w.box(Vector3(0.5, 0.65, 0.35), Vector3(x0 + 0.5, 0.33, Z.call(depth - 1.2 - k * 0.45)), Tex.color_mat(Color(0.92, 0.9, 0.82), 0.95), false)
			w.cylinder(0.35, 0.18, P.call(1.8, 1.1, counter), Tex.color_mat(Color(0.65, 0.45, 0.22), 0.8), false)
			for k in 6:
				w.cylinder(0.12, 0.03, P.call(1.8 + cos(k) * 0.15, 1.22 + k * 0.025, counter + sin(k) * 0.15), Tex.color_mat(Color(0.82, 0.55, 0.25), 0.8), false)
		"eczane":
			# arka duvarda ilaç çekmeceleri, tezgâhta terazi, yeşil ışıklı haç, bekleme koltukları
			for k in 24:
				w.box(Vector3(0.36, 0.22, 0.04), P.call(-1.5 + (k % 8) * 0.42, 1.0 + (k / 8) * 0.3, depth - 0.33), white, false)
				w.box(Vector3(0.08, 0.02, 0.02), P.call(-1.5 + (k % 8) * 0.42, 1.0 + (k / 8) * 0.3, depth - 0.36), metal, false)
			w.box(Vector3(0.6, 0.6, 0.06), P.call(1.8, 2.3, depth - 0.33), Tex.emissive_mat(Color(0.1, 0.85, 0.3), 1.2), false)
			w.label("+", P.call(1.8, 2.3, depth - 0.37), 80, Color(1, 1, 1), yaw_in, 0)
			for k in 3:
				w.box(Vector3(0.5, 0.45, 0.5), P.call(-bw * 0.5 + 1.4 + k * 0.6, 0.22, 1.6), Tex.color_mat(Color(0.2, 0.55, 0.45), 0.7), false)
				w.box(Vector3(0.5, 0.45, 0.08), P.call(-bw * 0.5 + 1.4 + k * 0.6, 0.6, 1.4), Tex.color_mat(Color(0.2, 0.55, 0.45), 0.7), false)
		"kuyumcu":
			# arka duvar mücevher panosu, avize, kırmızı halı, tezgâh önünde iki tabure
			w.box(Vector3(2.6, 1.3, 0.06), P.call(0, 1.75, depth - 0.33), Tex.color_mat(Color(0.25, 0.05, 0.08), 0.9), false)
			for k in 10:
				var hx: = -1.1 + k * 0.245
				w.cylinder(0.006, 0.4, P.call(hx, 2.15, depth - 0.37), gold, false)
				w.sphere(0.04, P.call(hx, 1.93, depth - 0.37), Tex.color_mat(Color.from_hsv(k * 0.1, 0.7, 0.9), 0.1, 0.4))
			for k in 6:
				w.cylinder(0.07, 0.02, P.call(-1.0 + k * 0.4, 1.45, depth - 0.37), gold, false)
			w.cylinder(0.02, 0.5, P.call(0, 2.95, depth * 0.5), gold, false)
			w.cylinder(0.35, 0.12, P.call(0, 2.65, depth * 0.5), gold, false)
			for k in 8:
				w.sphere(0.05, P.call(cos(k * 0.785) * 0.38, 2.55, depth * 0.5 + sin(k * 0.785) * 0.38), Tex.emissive_mat(Color(1, 0.95, 0.8), 1.5))
			w.box(Vector3(2.0, 0.012, depth - 5.0), P.call(0, 0.016, depth * 0.5 - 0.6), Tex.color_mat(Color(0.5, 0.06, 0.08), 0.95), false)
			for sx in [-0.7, 0.7]:
				w.cylinder(0.2, 0.05, P.call(sx, 0.62, counter - 0.75), Tex.color_mat(Color(0.45, 0.05, 0.08), 0.6), false)
				w.cylinder(0.03, 0.6, P.call(sx, 0.3, counter - 0.75), gold, false)
		"emlak":
			for k in 2:
				w.box(Vector3(0.5, 0.45, 0.5), P.call(-bw * 0.5 + 1.0 + k * 0.6, 0.22, 1.6), Tex.color_mat(Color(0.15, 0.25, 0.4), 0.7), false)
			w.box(Vector3(1.6, 1.0, 0.03), Vector3(x1 - 0.33, 1.7, Z.call(3.0)), Tex.color_mat(Color(0.92, 0.9, 0.82), 0.9), false)
			for k in 6:
				w.box(Vector3(0.02, 0.22, 0.3), Vector3(x1 - 0.35, 1.45 + (k / 3) * 0.4, Z.call(2.5 + (k % 3) * 0.5)), Tex.color_mat(Color.from_hsv(0.3 + k * 0.08, 0.35, 0.8), 0.8), false)

## raf ürünü — türüne göre küçük model
static func _shelf_item(w: WorldBuilder, kind: String, p: Vector3, rng: RandomNumberGenerator, i: int) -> void:
	var c: = Color.from_hsv(fmod(i * 0.137 + rng.randf() * 0.05, 1.0), 0.6, 0.85)
	match kind:
		"cicekci":
			w.cylinder(0.1, 0.16, p + Vector3(0, 0.08, 0), Tex.color_mat(Color(0.75, 0.42, 0.25), 0.8), false)
			w.sphere(0.12, p + Vector3(0, 0.26, 0), Tex.color_mat(Color(0.25, 0.52, 0.22), 0.9))
			w.sphere(0.06, p + Vector3(0.03, 0.34, 0.02), Tex.color_mat(c, 0.7))
		"ayakkabi":
			_shoe(w, p, [Color(0.95, 0.95, 0.93), Color(0.1, 0.1, 0.11), Color(0.35, 0.2, 0.12), c][i % 4], 0.8)
		"zuccaciye":
			if i % 3 == 0:
				w.cylinder(0.12, 0.02, p + Vector3(0, 0.01, 0), Tex.color_mat(Color(0.97, 0.97, 0.96), 0.3), false)
				w.cylinder(0.12, 0.02, p + Vector3(0, 0.04, 0), Tex.color_mat(Color(0.97, 0.97, 0.96), 0.3), false)
			else:
				w.cylinder(0.05, 0.16 + (i % 2) * 0.1, p + Vector3(0, 0.1, 0), Tex.color_mat(Color(c.r, c.g, c.b, 0.7) if i % 2 == 0 else Color(0.85, 0.92, 0.97, 0.6), 0.05, 0.3), false)
		"nalbur":
			match i % 3:
				0: w.cylinder(0.08, 0.14, p + Vector3(0, 0.07, 0), Tex.color_mat(c, 0.5, 0.4), false)
				1: w.box(Vector3(0.22, 0.12, 0.26), p + Vector3(0, 0.06, 0), Tex.color_mat(Color(0.66, 0.47, 0.2), 0.85), false)
				_: w.box(Vector3(0.05, 0.05, 0.3), p + Vector3(0, 0.03, 0), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.4, 0.6), false)
		"kirtasiye":
			for j in 3:
				w.box(Vector3(0.24, 0.3, 0.04), p + Vector3(0, 0.15, -0.08 + j * 0.06), Tex.color_mat(Color.from_hsv(fmod(i * 0.11 + j * 0.31, 1.0), 0.55, 0.8), 0.8), false)
		"telefoncu":
			w.box(Vector3(0.12, 0.2, 0.05), p + Vector3(0, 0.1, 0), Tex.color_mat(c.darkened(0.3), 0.3), false)
		"bufe":
			w.cylinder(0.035, 0.16, p + Vector3(-0.06, 0.08, 0), Tex.color_mat(c, 0.3), false)
			w.cylinder(0.035, 0.16, p + Vector3(0.06, 0.08, 0), Tex.color_mat(c.lightened(0.2), 0.3), false)
		"doviz":
			if i % 6 == 0:
				w.box(Vector3(0.3, 0.26, 0.3), p + Vector3(0, 0.13, 0), Tex.color_mat(Color(0.3, 0.32, 0.35), 0.3, 0.7), false)
			else:
				w.box(Vector3(0.24, 0.3, 0.07), p + Vector3(0, 0.15, -0.05), Tex.color_mat([Color(0.15, 0.3, 0.55), Color(0.6, 0.12, 0.12), Color(0.2, 0.45, 0.25)][i % 3], 0.7), false)
				w.box(Vector3(0.24, 0.3, 0.07), p + Vector3(0, 0.15, 0.05), Tex.color_mat([Color(0.85, 0.75, 0.3), Color(0.15, 0.3, 0.55), Color(0.5, 0.5, 0.52)][i % 3], 0.7), false)
		"sigorta":
			w.box(Vector3(0.08, 0.28, 0.24), p + Vector3(0, 0.14, 0), Tex.color_mat(Color.from_hsv(0.58 + (i % 3) * 0.05, 0.5, 0.75), 0.8), false)
		_:
			w.box(Vector3(0.22, 0.2, 0.22), p + Vector3(0, 0.1, 0), Tex.color_mat(c, 0.7), false)

static func _shoe(w: WorldBuilder, p: Vector3, c: Color, s: float = 1.0) -> void:
	var m: = Tex.color_mat(c, 0.6)
	w.box(Vector3(0.11, 0.035, 0.28) * s, p + Vector3(0, 0.018, 0) * s, Tex.color_mat(Color(0.92, 0.92, 0.9), 0.7), false)
	w.box(Vector3(0.1, 0.07, 0.26) * s, p + Vector3(0, 0.07, 0.01) * s, m, false)
	w.box(Vector3(0.1, 0.07, 0.12) * s, p + Vector3(0, 0.13, -0.07) * s, m, false)

static func s_hang(w: WorldBuilder, p: Vector3) -> void :
	if not w.points.has("s_hangouts"):
		w.points["s_hangouts"] = []
	w.points["s_hangouts"].append(p)

static func bw_of(x0: float, x1: float) -> float:
	return x1 - x0


static func pazaryeri(w: WorldBuilder, r: Rect2) -> void :
	var inner: = r.grow( - WorldBuilder.WALK)
	var c: = inner.get_center()
	var pave: = Tex.pbr("pavement", Vector3(1.8, 1.8, 1.8), Tex.pavement(), 1.0)
	pave.albedo_color = Color(0.82, 0.76, 0.68)
	w.box(Vector3(inner.size.x, 0.05, inner.size.y), Vector3(c.x, 0.025, c.y), pave, false)
	w.points["pazar"] = Vector3(c.x, 0, c.y)
	w.shop_labels["Pazaryeri"] = Vector3(c.x, 0, c.y)

	var arch: = Tex.color_mat(Color(0.18, 0.35, 0.22), 0.5, 0.4)
	for side in [-1.0, 1.0]:
		var az: float = inner.end.y if side > 0 else inner.position.y
		for ax in [c.x - 3.5, c.x + 3.5]:
			w.box(Vector3(0.3, 4.2, 0.3), Vector3(ax, 2.1, az), arch)
		w.box(Vector3(7.6, 0.9, 0.25), Vector3(c.x, 4.3, az), arch, false)
		w.label("PAZARYERİ", Vector3(c.x, 4.3, az + side * 0.14), 70, Color(1, 0.92, 0.6), 0.0 if side > 0 else PI, 6)

	var tent_cols: = [Color(0.85, 0.15, 0.12), Color(0.15, 0.4, 0.75), Color(0.95, 0.75, 0.1), Color(0.2, 0.6, 0.3)]
	var produce: = [Color(0.85, 0.12, 0.08), Color(0.95, 0.55, 0.05), Color(0.35, 0.6, 0.15), Color(0.5, 0.15, 0.45), Color(0.95, 0.85, 0.2), Color(0.75, 0.35, 0.15)]
	var stalls: Array = []
	for row in 4:
		var rz: = inner.position.y + 6.0 + row * 8.4
		for k in 6:
			var sx: = inner.position.x + 5.5 + k * 9.3
			if absf(sx - c.x) < 4.0 or (k == 5 and row < 2):
				continue
			var sp: = Vector3(sx, 0, rz)
			stalls.append(sp)
			var tc: Color = tent_cols[(row + k) % tent_cols.size()]
			w.box(Vector3(3.0, 0.85, 1.1), sp + Vector3(0, 0.43, 0), w.m_wood)
			for q in 5:
				var pc: Color = produce[(row * 3 + k + q) % produce.size()]
				w.box(Vector3(0.5, 0.18, 0.75), sp + Vector3(-1.15 + q * 0.58, 0.95, 0), Tex.color_mat(pc, 0.7), false)
			for px in [-1.5, 1.5]:
				for pz in [-0.9, 0.9]:
					w.box(Vector3(0.06, 2.3, 0.06), sp + Vector3(px, 1.15, pz), w.m_metal, false)
			w.box(Vector3(3.4, 0.06, 2.2), sp + Vector3(0, 2.32, 0), Tex.color_mat(tc, 0.9), false)
			w.box(Vector3(3.4, 0.35, 0.03), sp + Vector3(0, 2.15, -1.1), Tex.color_mat(tc.darkened(0.15), 0.9), false)
			w.box(Vector3(3.4, 0.35, 0.03), sp + Vector3(0, 2.15, 1.1), Tex.color_mat(tc.darkened(0.15), 0.9), false)
	w.points["pazar_stalls"] = stalls

	for k in 4:
		var tp: = Vector3(inner.end.x - 4.0, 0, inner.position.y + 4.0 + k * 3.0)
		w.cylinder(0.45, 0.05, tp + Vector3(0, 0.74, 0), w.m_wood)
		w.cylinder(0.06, 0.74, tp + Vector3(0, 0.37, 0), w.m_metal, true)
		for s in [-0.75, 0.75]:
			w.box(Vector3(0.38, 0.45, 0.38), tp + Vector3(s, 0.22, 0), w.m_wood, false)
			w.seats.append([tp + Vector3(s, 0, 0), PI * 0.5 if s < 0 else - PI * 0.5, "pazar"])

	var chain: Array = []
	var z: = inner.end.y + 1.3
	while z > inner.position.y - 1.4:
		chain.append(Vector3(c.x, 0, z))
		z -= 6.0
	chain.append(Vector3(c.x, 0, inner.position.y - 1.3))
	w.ped_chains.append(chain)
	for row in 4:
		var az2: = inner.position.y + 6.0 + row * 8.4 + 4.2
		w.ped_chains.append([Vector3(inner.position.x + 2.0, 0, az2), Vector3(c.x - 8.0, 0, az2), Vector3(c.x, 0, az2), Vector3(c.x + 8.0, 0, az2), Vector3(inner.end.x - 2.0, 0, az2)])
	s_hang(w, Vector3(c.x + 2.0, 0, inner.end.y - 3.0))


static func kavaklik(w: WorldBuilder, r: Rect2) -> void :
	var inner: = r.grow( - WorldBuilder.WALK)
	var mx: = inner.get_center().x

	regular(w, r, [[mx - 13.0, mx + 13.0]])
	var zf: = inner.end.y
	var stone: Material = CamiTex.world_mat("kesme_tas", Vector3(2.4, 1.2, 2.4), 0.85)   # v0.49.0: kesme taş örgü
	var dome: = Tex.color_mat(Color(0.42, 0.48, 0.52), 0.5, 0.4)
	var cz: = zf - 14.0
	# v0.52.0: avlu taşı caminin altına girmiyor — iç mermer zeminle aynı yükseklikte üst üste binip girişte titriyordu
	var pav: = Tex.pbr("pavement", Vector3(2.0, 2.0, 2.0), Tex.pavement(), 1.0)
	var mz0: = cz - 10.0          # cami zn
	var mz1: = cz + 4.0           # cami zs
	w.box(Vector3(24.0, 0.06, zf - mz1), Vector3(mx, 0.03, (zf + mz1) * 0.5), pav, false)
	for sxp in [-1.0, 1.0]:
		w.box(Vector3(5.0, 0.06, mz1 - (zf - 24.0)), Vector3(mx + sxp * 9.5, 0.03, (mz1 + zf - 24.0) * 0.5), pav, false)
	if mz0 > zf - 24.0:
		w.box(Vector3(14.0, 0.06, mz0 - (zf - 24.0)), Vector3(mx, 0.03, (mz0 + zf - 24.0) * 0.5), pav, false)
	# v0.46.2: cami artık içi dolu bir kutu değil — içine girilebilen, döşenmiş tek kubbeli cami
	w.building_rects.append(Rect2(mx - 7.0, cz - 10.0, 14.0, 14.0))
	CamiInterior.build(w, mx, cz, stone, dome, _gold)

	# v0.48.0: dış görünüş yeniden modellendi (minare, son cemaat yeri, şadırvan, avlu duvarı)
	CamiExterior.build(w, mx, cz, zf, stone, dome, _gold)
	w.shop_labels["Cami"] = Vector3(mx, 0, zf)
	for k in 3:
		var bp: = Vector3(mx + 4.0 + k * 2.6, 0, zf - 2.2)
		w.box(Vector3(2.0, 0.1, 0.5), bp + Vector3(0, 0.46, 0), w.m_wood)
		w.seats.append([bp + Vector3(-0.45, 0, 0), PI, "cami"])
		w.seats.append([bp + Vector3(0.45, 0, 0), PI, "cami"])

	var leaf: = Tex.color_mat(Color(0.2, 0.38, 0.16), 0.9)
	var x: = r.position.x + 3.0
	while x < r.end.x - 2.0:
		poplar(w, Vector3(x, 0, r.position.y + 0.45), leaf)
		x += 7.0
	s_hang(w, Vector3(mx + 6.0, 0, zf + 1.2))

static func poplar(w: WorldBuilder, p: Vector3, leaf: Material) -> void :
	w.cylinder(0.14, 2.6, p + Vector3(0, 1.3, 0), w.m_wood, false)
	w.cylinder(0.95, 7.5, p + Vector3(0, 6.0, 0), leaf, false, 0.2)


static func site(w: WorldBuilder, i: int, r: Rect2) -> void :
	var inner: = r.grow( - WorldBuilder.WALK)
	var c: = inner.get_center()
	var grass: Material = w.m_grass
	w.box(Vector3(inner.size.x, 0.05, inner.size.y), Vector3(c.x, 0.03, c.y), grass, false)
	var wall_m: = Tex.color_mat(Color(0.86, 0.84, 0.78), 0.85)
	var rail: = Tex.color_mat(Color(0.12, 0.3, 0.18), 0.5, 0.5)
	var gate_x: = c.x
	var zf: = inner.end.y

	var segs: = [[inner.position.x, gate_x - 3.5], [gate_x + 3.5, inner.end.x]]
	for sg in segs:
		var L: float = sg[1] - sg[0]
		w.box(Vector3(L, 1.2, 0.3), Vector3((sg[0] + sg[1]) * 0.5, 0.6, zf), wall_m)
		w.box(Vector3(L, 0.6, 0.06), Vector3((sg[0] + sg[1]) * 0.5, 1.5, zf), rail, false)
	w.box(Vector3(inner.size.x, 2.2, 0.3), Vector3(c.x, 1.1, inner.position.y), wall_m)
	for sx in [inner.position.x, inner.end.x]:
		w.box(Vector3(0.3, 2.2, inner.size.y), Vector3(sx, 1.1, c.y), wall_m)

	for gx in [gate_x - 3.6, gate_x + 3.6]:
		w.box(Vector3(0.6, 2.6, 0.6), Vector3(gx, 1.3, zf), wall_m)
	var title: = "YEŞİLEVLER SİTESİ  A" if i == 1 else "YEŞİLEVLER SİTESİ  B"
	w.box(Vector3(7.8, 0.7, 0.2), Vector3(gate_x, 3.0, zf), Tex.color_mat(Color(0.12, 0.4, 0.2), 0.5), false)
	w.label(title, Vector3(gate_x, 3.0, zf + 0.12), 46, Color(1, 1, 0.9), 0.0, 4)
	w.box(Vector3(2.0, 2.5, 2.0), Vector3(gate_x + 5.6, 1.25, zf - 1.6), Tex.color_mat(Color(0.95, 0.95, 0.92), 0.6))
	w.box(Vector3(1.4, 0.8, 0.05), Vector3(gate_x + 5.6, 1.6, zf - 0.58), w.m_glass, false)
	w.box(Vector3(5.6, 0.1, 0.1), Vector3(gate_x + 0.4, 1.0, zf + 0.4), Tex.color_mat(Color(0.9, 0.15, 0.1), 0.5), false)
	w.points["site_gate_%d" % i] = Vector3(gate_x, 0, zf + 1.3)
	w.shop_labels["Site " + ("A" if i == 1 else "B")] = Vector3(gate_x, 0, zf)

	var path_m: = Tex.pbr("pavement", Vector3(1.6, 1.6, 1.6), Tex.pavement(), 1.0)
	var path_z: = zf - 16.0
	w.box(Vector3(3.0, 0.06, 16.0), Vector3(gate_x, 0.04, zf - 8.0), path_m, false)
	w.box(Vector3(inner.size.x - 4.0, 0.06, 3.0), Vector3(c.x, 0.04, path_z), path_m, false)

	var tower_xs: = [c.x - 19.0, c.x, c.x + 19.0]
	var chains: Array = []
	for k in 3:
		var tx: float = tower_xs[k]
		var front: = path_z - 2.2
		w.apartment(tx - 6.5, tx + 6.5, front, 12.0, 8, 1.0, 1 + k + i, false)
		w.box(Vector3(1.6, 2.4, 0.12), Vector3(tx, 1.2, front + 0.07), w.m_door, false)
		w.box(Vector3(2.6, 0.15, 1.2), Vector3(tx, 2.7, front + 0.6), w.m_concrete, false)
		w.label("%s%d BLOK" % ["A" if i == 1 else "B", k + 1], Vector3(tx, 3.15, front + 0.08), 34, Color(0.95, 0.95, 0.9), 0.0, 4)
		w.box(Vector3(2.4, 0.06, 2.2), Vector3(tx, 0.045, front + 1.1), path_m, false)
		var door_out: = Vector3(tx, 0, front + 1.3)
		w.doors.append({"out": door_out, "facing": 1.0})
		chains.append([Vector3(gate_x, 0, zf + 1.3), Vector3(gate_x, 0, zf - 1.5), Vector3(gate_x, 0, path_z), Vector3(tx, 0, path_z), door_out])
	for ch in chains:
		w.ped_chains.append(ch)

	var px: = inner.position.x + 8.0 if i == 1 else inner.end.x - 8.0
	if i == 1:
		var pg: = Vector3(px, 0, zf - 7.0)
		w.box(Vector3(9.0, 0.04, 7.0), pg + Vector3(0, 0.07, 0), Tex.color_mat(Color(0.75, 0.35, 0.25), 0.95), false)
		for sx2 in [-1.6, 1.6]:
			w.box(Vector3(0.12, 2.5, 0.12), pg + Vector3(sx2 - 1.0, 1.25, 0), Tex.color_mat(Color(0.2, 0.5, 0.9)))
		w.box(Vector3(3.3, 0.12, 0.12), pg + Vector3(-1.0, 2.5, 0), Tex.color_mat(Color(0.2, 0.5, 0.9)), false)
		w.box(Vector3(0.9, 1.6, 2.6), pg + Vector3(2.8, 0.8, 0), Tex.color_mat(Color(0.95, 0.75, 0.1)))
		for k in 3:
			var bp: = pg + Vector3(-3.0 + k * 3.0, 0, -4.2)
			w.box(Vector3(2.0, 0.1, 0.5), bp + Vector3(0, 0.46, 0), w.m_wood)
			w.seats.append([bp + Vector3(-0.45, 0, 0), PI, "site_bank"])
			w.seats.append([bp + Vector3(0.45, 0, 0), PI, "site_bank"])
		w.ped_chains.append([Vector3(gate_x, 0, zf - 5.0), pg + Vector3(0, 0, -3.2)])
	else:

		var op: = Vector3(px, 0, zf - 8.0)
		w.box(Vector3(9.0, 3.4, 6.5), op + Vector3(0, 1.7, -1.0), Tex.color_mat(Color(0.9, 0.88, 0.82), 0.7))
		w.building_rects.append(Rect2(op.x - 4.5, op.z - 4.25, 9.0, 6.5))
		w.box(Vector3(9.4, 0.3, 6.9), op + Vector3(0, 3.55, -1.0), w.m_roof, false)
		w.box(Vector3(1.4, 2.3, 0.1), op + Vector3(0, 1.15, 2.27), w.m_door, false)
		w.box(Vector3(3.0, 1.2, 0.05), op + Vector3(-2.8, 1.8, 2.27), w.m_glass, false)
		w.label("SİTE YÖNETİMİ", op + Vector3(0, 2.9, 2.3), 40, Color(0.12, 0.3, 0.18), 0.0, 0)
		w.points["site_office"] = op + Vector3(0, 0, 3.8)
		w.ped_chains.append([Vector3(gate_x, 0, zf - 5.0), op + Vector3(0, 0, 3.8)])
		for k in 3:
			var bp2: = op + Vector3(-3.0 + k * 3.0, 0, 6.0)
			w.box(Vector3(2.0, 0.1, 0.5), bp2 + Vector3(0, 0.46, 0), w.m_wood)
			w.seats.append([bp2 + Vector3(-0.45, 0, 0), 0.0, "site_bank"])
			w.seats.append([bp2 + Vector3(0.45, 0, 0), 0.0, "site_bank"])

	var leaf: = Tex.color_mat(Color(0.2, 0.38, 0.16), 0.9)
	for k in 6:
		var tp: = Vector3(inner.position.x + 4.0 + k * (inner.size.x - 8.0) / 5.0, 0, inner.position.y + 3.0)
		poplar(w, tp, leaf)
	w.points["site_%d" % i] = Vector3(gate_x, 0, path_z)


## v0.24.3: Demir Spor Salonu — ücretsiz, tam donanımlı. Her istasyon için w.points["gym_<id>"] (durma yeri)
## ve w.points["gymy_<id>"] (bakış yönü) yazılır; GymSystem bunlara etkileşim koyar.
static func _gym_interior(w: WorldBuilder, x0: float, x1: float, zf: float, depth: float, facing: float) -> Vector3:
	var cx: = (x0 + x1) * 0.5
	var Z: = func(d: float) -> float: return zf - facing * d
	var black: = Tex.color_mat(Color(0.07, 0.07, 0.08), 0.6)
	var steel: = Tex.color_mat(Color(0.75, 0.76, 0.78), 0.25, 0.9)
	var red: = Tex.color_mat(Color(0.7, 0.08, 0.08), 0.6)
	var pad: = Tex.color_mat(Color(0.12, 0.12, 0.14), 0.8)
	var rubber: = Tex.color_mat(Color(0.16, 0.17, 0.18), 0.95)
	var screen: = Tex.emissive_mat(Color(0.2, 0.7, 1.0), 0.9)
	var lx: = x0 + 1.25      # sol sıra 1
	var lx2: = x0 + 2.85     # sol sıra 2
	var rx: = x1 - 1.6       # sağ sıra
	var fy: = 0.0 if facing > 0 else PI   # içeri bakan yön (ön camdan arkaya)
	var st: = func(id: String, stand: Vector3, look: Vector3) -> void:
		w.points["gym_" + id] = stand
		w.points["gymy_" + id] = atan2(look.x - stand.x, look.z - stand.z)
	# v0.28.1: antrenman sırasında aletin ÜSTÜNDEKİ duruş (konum + bakış yönü)
	var mp: = func(id: String, pos: Vector3, dir: Vector3) -> void:
		w.points["gymm_" + id] = pos
		w.points["gymmy_" + id] = atan2(dir.x, dir.z)
	# zemin: kauçuk paspas alanları, duvar boyunca ayna, kırmızı bant ve yazılar
	w.box(Vector3(3.6, 0.03, depth - 1.4), Vector3(x0 + 2.1, 0.07, Z.call(depth * 0.5 + 0.3)), rubber, false)
	w.box(Vector3(3.4, 0.03, depth - 1.4), Vector3(x1 - 2.0, 0.07, Z.call(depth * 0.5 + 0.3)), rubber, false)
	w.box(Vector3(0.04, 2.0, depth - 3.0), Vector3(x1 - 0.33, 1.4, Z.call(depth * 0.5 + 0.6)), Tex.color_mat(Color(0.8, 0.88, 0.92), 0.04, 0.9), false)
	w.box(Vector3(bw_of(x0, x1) - 0.7, 0.3, 0.03), Vector3(cx, 2.75, Z.call(depth - 0.34)), red, false)
	w.label("DEMİR SPOR · ÜCRETSİZ", Vector3(cx, 3.25, Z.call(depth - 0.36)), 34, Color(1, 0.9, 0.85), fy, 4)
	w.label("TER DÖKMEDEN KAS OLMAZ", Vector3(x0 + 0.36, 2.9, Z.call(depth * 0.5)), 26, Color(1, 1, 1), fy + PI * 0.5 * facing, 4)
	# 1) koşu bandı (sol ön)
	var tb: = Vector3(lx, 0, Z.call(2.3))
	w.box(Vector3(0.8, 0.22, 1.9), tb + Vector3(0, 0.11, 0), black, false)
	w.box(Vector3(0.62, 0.02, 1.6), tb + Vector3(0, 0.23, 0), rubber, false)
	for s in [-0.36, 0.36]:
		w.box(Vector3(0.05, 1.2, 0.05), tb + Vector3(s, 0.7, -facing * 0.85), steel, false)
	w.box(Vector3(0.8, 0.3, 0.12), tb + Vector3(0, 1.35, -facing * 0.85), black, false)
	w.box(Vector3(0.36, 0.16, 0.02), tb + Vector3(0, 1.38, -facing * 0.78), screen, false)
	st.call("kosu", tb + Vector3(0, 0, facing * 0.4), tb + Vector3(0, 0, -facing * 3.0))
	mp.call("kosu", tb + Vector3(0, 0.24, facing * 0.1), Vector3(0, 0, -facing))
	# 2) kondisyon bisikleti
	var bk: = Vector3(lx2, 0, Z.call(2.3))
	w.box(Vector3(0.3, 0.1, 1.2), bk + Vector3(0, 0.05, 0), black, false)
	w.box(Vector3(0.08, 0.75, 0.08), bk + Vector3(0, 0.45, facing * 0.25), steel, false)
	w.box(Vector3(0.28, 0.08, 0.32), bk + Vector3(0, 0.86, facing * 0.25), pad, false)
	w.box(Vector3(0.08, 1.0, 0.08), bk + Vector3(0, 0.55, -facing * 0.4), steel, false)
	w.box(Vector3(0.5, 0.05, 0.05), bk + Vector3(0, 1.08, -facing * 0.45), black, false)
	w.box(Vector3(0.07, 0.44, 0.44), bk + Vector3(0, 0.35, -facing * 0.1), red, false)
	w.box(Vector3(0.22, 0.14, 0.02), bk + Vector3(0, 1.15, -facing * 0.38), screen, false)
	st.call("bisiklet", bk + Vector3(0, 0, facing * 0.7), bk + Vector3(0, 0, -facing * 3.0))
	mp.call("bisiklet", bk + Vector3(0, 0.42, facing * 0.3), Vector3(0, 0, -facing))
	# 3) kürek makinesi
	var rw: = Vector3(lx, 0, Z.call(4.9))
	w.box(Vector3(0.3, 0.18, 2.2), rw + Vector3(0, 0.09, 0), steel, false)
	w.box(Vector3(0.36, 0.08, 0.4), rw + Vector3(0, 0.26, facing * 0.4), pad, false)
	w.cylinder(0.3, 0.2, rw + Vector3(0, 0.38, -facing * 1.0), black, false)
	w.box(Vector3(0.5, 0.04, 0.04), rw + Vector3(0, 0.5, -facing * 0.6), black, false)
	st.call("kurek", rw + Vector3(0.7, 0, facing * 0.2), rw)
	mp.call("kurek", rw + Vector3(0, -0.12, facing * 0.45), Vector3(0, 0, -facing))
	# 4) atlama ipi ve step alanı
	var ip: = Vector3(lx2, 0, Z.call(4.9))
	w.box(Vector3(1.0, 0.04, 1.4), ip + Vector3(0, 0.08, 0), Tex.color_mat(Color(0.15, 0.3, 0.6), 0.9), false)
	w.box(Vector3(0.8, 0.12, 0.35), ip + Vector3(0, 0.15, facing * 0.3), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.7), false)
	w.cylinder(0.015, 0.9, Vector3(x0 + 0.42, 1.6, Z.call(4.4)), red, false)
	w.cylinder(0.015, 0.9, Vector3(x0 + 0.42, 1.6, Z.call(4.6)), Tex.color_mat(Color(0.1, 0.4, 0.8), 0.6), false)
	st.call("ip", ip, ip + Vector3(0, 0, -facing * 2.0))
	# 5) kum torbası ve 6) hız topu (sol arka)
	var bag: = Vector3(lx, 0, Z.call(7.6))
	w.box(Vector3(0.05, 0.7, 0.05), bag + Vector3(0, 3.45, 0), steel, false)
	w.cylinder(0.27, 1.15, bag + Vector3(0, 2.45, 0), red, false)
	w.cylinder(0.28, 0.06, bag + Vector3(0, 3.05, 0), black, false)
	st.call("torba", bag + Vector3(0.95, 0, 0), bag)
	var sp: = Vector3(x0 + 0.5, 0, Z.call(9.3))
	w.box(Vector3(0.12, 0.08, 0.7), sp + Vector3(0.0, 2.1, 0), Tex.color_mat(Color(0.35, 0.22, 0.12), 0.7), false)
	w.box(Vector3(0.7, 0.06, 0.7), sp + Vector3(0.35, 2.15, 0), Tex.color_mat(Color(0.35, 0.22, 0.12), 0.7), false)
	w.sphere(0.14, sp + Vector3(0.4, 1.85, 0), Tex.color_mat(Color(0.75, 0.1, 0.08), 0.5))
	st.call("hiztopu", sp + Vector3(1.2, 0, 0), sp + Vector3(0.4, 0, 0))
	# 7) dambıl rafı (sol arka duvar)
	var dr: = Vector3(x0 + 2.6, 0, Z.call(depth - 0.75))
	w.box(Vector3(2.4, 0.06, 0.5), dr + Vector3(0, 0.45, 0), steel, false)
	w.box(Vector3(2.4, 0.06, 0.5), dr + Vector3(0, 0.85, 0), steel, false)
	for s in [-1.15, 1.15]:
		w.box(Vector3(0.06, 0.9, 0.5), dr + Vector3(s, 0.45, 0), steel, false)
	for k in 8:
		var dp: = dr + Vector3(-1.0 + (k % 4) * 0.65, 0.55 + (k / 4) * 0.4, 0)
		var rr: = 0.06 + (k % 4) * 0.012
		w.box(Vector3(0.3, 0.03, 0.03), dp, steel, false)
		for e2 in [-0.14, 0.14]:
			w.cylinder(rr, 0.08, dp + Vector3(e2, 0, 0), black, false)
	st.call("dambil", dr + Vector3(0, 0, facing * 1.1), dr)
	# 8) bench press (sağ ön)
	var bp: = Vector3(rx, 0, Z.call(2.4))
	w.box(Vector3(0.36, 0.42, 1.3), bp + Vector3(0, 0.21, 0), pad, false)
	for s in [-0.55, 0.55]:
		w.box(Vector3(0.06, 1.2, 0.06), bp + Vector3(s, 0.6, -facing * 0.55), steel, false)
	w.box(Vector3(1.9, 0.035, 0.035), bp + Vector3(0, 1.05, -facing * 0.55), steel, false)
	_plates(w, bp + Vector3(0, 1.05, -facing * 0.55), 0.85, black)
	st.call("bench", bp + Vector3(-1.0, 0, 0), bp)
	mp.call("bench", bp + Vector3(0, 0, facing * 1.15), Vector3(0, 0, facing))   # kök ayak ucunda: yatınca baş bara gelir
	# 9) squat kafesi
	var sq: = Vector3(rx, 0, Z.call(5.0))
	for sx in [-0.65, 0.65]:
		for sz2 in [-0.6, 0.6]:
			w.box(Vector3(0.07, 2.3, 0.07), sq + Vector3(sx, 1.15, sz2), black, false)
	for sz2 in [-0.6, 0.6]:
		w.box(Vector3(1.37, 0.07, 0.07), sq + Vector3(0, 2.3, sz2), black, false)
	w.box(Vector3(2.0, 0.035, 0.035), sq + Vector3(0, 1.4, 0), steel, false)
	_plates(w, sq + Vector3(0, 1.4, 0), 0.9, red)
	w.box(Vector3(1.3, 0.03, 1.2), sq + Vector3(0, 0.08, 0), Tex.color_mat(Color(0.4, 0.28, 0.16), 0.8), false)
	st.call("squat", sq + Vector3(-1.1, 0, 0), sq)
	mp.call("squat", sq + Vector3(0, 0.08, facing * 0.12), Vector3(0, 0, facing))
	# 10) lat pulldown / kablo istasyonu
	var lp: = Vector3(rx + 0.2, 0, Z.call(7.4))
	w.box(Vector3(0.9, 2.3, 0.5), lp + Vector3(0, 1.15, facing * 0.0), black, false)
	w.box(Vector3(0.5, 0.9, 0.08), lp + Vector3(0, 0.6, facing * 0.28), steel, false)
	w.box(Vector3(0.05, 1.0, 0.05), lp + Vector3(-0.55, 1.7, 0), steel, false)
	w.box(Vector3(1.1, 0.04, 0.04), lp + Vector3(-0.55, 1.2, 0), steel, false)
	w.box(Vector3(0.45, 0.08, 0.45), lp + Vector3(-0.65, 0.48, 0), pad, false)
	st.call("lat", lp + Vector3(-1.2, 0, 0), lp)
	mp.call("lat", lp + Vector3(-0.68, 0.02, 0), Vector3(1, 0, 0))
	# 11) leg press (sağ arka)
	var lg: = Vector3(rx, 0, Z.call(depth - 1.4))
	w.box(Vector3(0.8, 0.35, 1.8), lg + Vector3(0, 0.18, 0), black, false)
	w.box(Vector3(0.6, 0.6, 0.1), lg + Vector3(0, 0.75, facing * 0.8), steel, false)
	w.box(Vector3(0.55, 0.1, 0.7), lg + Vector3(0, 0.45, -facing * 0.4), pad, false)
	w.box(Vector3(0.55, 0.6, 0.1), lg + Vector3(0, 0.75, -facing * 0.75), pad, false)
	st.call("leg", lg + Vector3(-1.0, 0, 0), lg)
	mp.call("leg", lg + Vector3(0, 0.05, -facing * 0.35), Vector3(0, 0, facing))
	# 12) barfiks barı (orta koridorun üstünde)
	var pb: = Vector3(cx, 0, Z.call(6.3))
	for s in [-1.1, 1.1]:
		w.box(Vector3(0.08, 2.5, 0.08), pb + Vector3(s, 1.25, 0), black, false)
	w.box(Vector3(2.3, 0.05, 0.05), pb + Vector3(0, 2.4, 0), steel, false)
	w.label("BARFİKS", pb + Vector3(0, 2.7, 0), 24, Color(1, 1, 1), fy, 4)
	st.call("barfiks", pb, pb + Vector3(0, 0, -facing * 2.0))
	mp.call("barfiks", pb, Vector3(0, 0, -facing))
	# su sebili, havlu askısı, tabure
	w.box(Vector3(0.35, 1.1, 0.35), Vector3(x1 - 0.6, 0.55, Z.call(0.9)), Tex.color_mat(Color(0.9, 0.92, 0.95), 0.4), false)
	w.cylinder(0.14, 0.4, Vector3(x1 - 0.6, 1.3, Z.call(0.9)), Tex.color_mat(Color(0.4, 0.7, 0.95), 0.05), false)
	for k in 3:
		w.box(Vector3(0.4, 0.04, 0.03), Vector3(x0 + 0.5, 1.4, Z.call(0.9 + k * 0.4)), Tex.color_mat([Color(0.9, 0.9, 0.9), Color(0.8, 0.2, 0.2), Color(0.2, 0.4, 0.8)][k], 0.9), false)
	return Vector3(cx, 0, Z.call(depth - 2.2))

static func _plates(w: WorldBuilder, c: Vector3, half: float, mat: Material) -> void:
	for s in [-1.0, 1.0]:
		for k in 2:
			var pm: = MeshInstance3D.new()
			var cm: = CylinderMesh.new()
			cm.top_radius = 0.22 - k * 0.05
			cm.bottom_radius = cm.top_radius
			cm.height = 0.05
			pm.mesh = cm
			pm.material_override = mat
			pm.position = c + Vector3(s * (half - k * 0.06), 0, 0)
			pm.rotation.z = PI * 0.5
			w.geo_root.add_child(pm)
