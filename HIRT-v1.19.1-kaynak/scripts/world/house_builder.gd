class_name HouseBuilder
extends RefCounted




const BASE: = Vector3(500, 0, 0)
const STEP: = 34.0
const H: = 2.8



const SPECS: = [
	{"id": "bodrum", "ad": "Bodrum Kat 1+0", "desc": "Mahallenin batısında, tek odalı küçük bir bodrum katı. Ucuz ama senin.", 
		"fiyat": 3000, "kira": 40, "hedef": Vector3(-60, 0, 60), "w": 7.0, "d": 5.5, "oda": 0, "banyo": false, "lux": 0, "bolge": "Mahalle"}, 
	{"id": "daire11", "ad": "Çarşı Arkası 1+1", "desc": "Çarşı'nın arka sokağında, salon ve bir yatak odası.", 
		"fiyat": 7500, "kira": 90, "hedef": Vector3(30, 0, 40), "w": 9.0, "d": 7.0, "oda": 1, "banyo": true, "lux": 1, "bolge": "Çarşı"}, 
	{"id": "daire21", "ad": "Park Manzaralı 2+1", "desc": "Parka bakan, aile için geniş daire. Mutfak ayrı, iki yatak odası.", 
		"fiyat": 14000, "kira": 160, "hedef": Vector3(-10, 0, -40), "w": 11.0, "d": 8.5, "oda": 2, "banyo": true, "lux": 1, "bolge": "Park"}, 
	{"id": "mustakil", "ad": "Bahçeli Müstakil Ev", "desc": "Doğu yakasında şömineli, bahçeli müstakil ev. Kendi kapın, kendi bahçen.", 
		"fiyat": 22000, "kira": 240, "hedef": Vector3(78, 0, 58), "w": 12.0, "d": 9.0, "oda": 2, "banyo": true, "lux": 2, "bolge": "Doğu Yakası"}, 
	{"id": "kavaklik31", "ad": "Kavaklık 3+1", "desc": "Kavaklık'ın düzenli apartmanlarında ferah, üç yatak odalı daire.", 
		"fiyat": 30000, "kira": 320, "hedef": Vector3(60, 0, -140), "w": 13.0, "d": 10.0, "oda": 3, "banyo": true, "lux": 2, "bolge": "Kavaklık"}, 
	{"id": "dubleks", "ad": "Yeşilevler Lüks Dubleks", "desc": "Bekçili sitede, mermer salonlu, bar köşeli lüks dubleks. Mahallenin hâkimine yakışır.", 
		"fiyat": 50000, "kira": 520, "hedef": Vector3(-35, 0, -273), "w": 15.0, "d": 11.0, "oda": 3, "banyo": true, "lux": 3, "bolge": "Yeşilevler"}, 

	{"id": "villa", "ad": "Tepe Villası (Havuzlu)", "desc": "Kuzey Tepesi'nde cam cepheli modern villa: havuz, şezlonglar, garaj ve bahçe. Mahalle ayağının altında.", 
		"fiyat": 85000, "kira": 850, "hedef": Vector3(5.5, 0, 83), "dis": "villa", "w": 16.0, "d": 12.0, "oda": 3, "banyo": true, "lux": 3, "bolge": "Kuzey Tepesi"}, 
	{"id": "konak", "ad": "Tarihi Ahşap Konak", "desc": "1897'den kalma, cumbalı Osmanlı konağı. Avluda şadırvan, çınar gölgesi. Dedenin hayaliydi.", 
		"fiyat": 120000, "kira": 1200, "hedef": Vector3(-5.5, 0, 83), "dis": "konak", "w": 16.0, "d": 12.0, "oda": 3, "banyo": true, "lux": 3, "bolge": "Kuzey Tepesi"}, 
	{"id": "malikane", "ad": "Hırt Malikânesi", "desc": "Sütunlu revak, çeşmeli giriş, yan bahçede havuz. Semtin en büyük evi: mahallenin hâkimine yakışır.", 
		"fiyat": 200000, "kira": 2000, "hedef": Vector3(63.5, 0, 83), "dis": "malikane", "w": 16.0, "d": 12.0, "oda": 3, "banyo": true, "lux": 3, "bolge": "Kuzey Tepesi"}, 
]

static func origin(i: int) -> Vector3:
	return BASE + Vector3(0, 0, i * STEP)

static func build_all(w: WorldBuilder) -> void :
	for i in SPECS.size():
		_build(w, i, SPECS[i])

static func _build(w: WorldBuilder, i: int, sp: Dictionary) -> void :
	var o: = origin(i)
	var W: float = sp["w"]
	var D: float = sp["d"]
	var lux: int = sp["lux"]
	var hw: = W * 0.5
	var hd: = D * 0.5
	var floor_col: Color = [Color(0.5, 0.42, 0.34), Color(0.55, 0.38, 0.25), Color(0.6, 0.42, 0.28), Color(0.88, 0.86, 0.82)][lux]
	var floor_col2: Color = floor_col.darkened(0.08)
	var floor_mat: = Tex.pbr("parquet" if lux < 3 else "marble", Vector3(1.6, 1.6, 1.6), Tex.tiles(floor_col, floor_col2), 1.0)
	var paint: = Tex.pbr("plaster0", Vector3(3, 3, 3), null, 0.9, 0.25) if lux >= 2 else Tex.color_mat([Color(0.82, 0.8, 0.74), Color(0.93, 0.89, 0.8), Color(0.92, 0.88, 0.82), Color(0.96, 0.95, 0.93)][lux], 0.9)
	w.box(Vector3(W + 0.2, 0.2, D + 0.2), o + Vector3(0, -0.1, 0), floor_mat)
	w.box(Vector3(W + 0.2, 0.6, D + 0.2), o + Vector3(0, H + 0.3, 0), paint, true)

	var door_z: = - hd * 0.35
	InteriorBuilder.wall(w, o + Vector3( - hw, 0, - hd), o + Vector3(hw, 0, - hd), H, paint)
	InteriorBuilder.wall(w, o + Vector3( - hw, 0, hd), o + Vector3(hw, 0, hd), H, paint)
	InteriorBuilder.wall(w, o + Vector3( - hw, 0, - hd), o + Vector3( - hw, 0, hd), H, paint)
	InteriorBuilder.wall(w, o + Vector3(hw, 0, - hd), o + Vector3(hw, 0, hd), H, paint)
	var dark_wood: = Tex.color_mat(Color(0.28, 0.17, 0.1), 0.55)
	w.box(Vector3(0.08, 2.15, 1.0), o + Vector3(hw - 0.06, 1.075, door_z), dark_wood, false)
	w.box(Vector3(0.9, 0.01, 0.6), o + Vector3(hw - 0.6, 0.012, door_z), Tex.color_mat(Color(0.35, 0.22, 0.12), 1.0), false)
	var nb: int = sp["oda"]
	var split: = - hd + D * (0.55 if nb > 0 else 1.0)
	var living: = Rect2( - hw, - hd, W, split + hd)
	if nb == 0:

		_kitchen(w, o, Rect2(hw - 3.2, - hd, 3.2, 1.6), lux)
		_living(w, o, Rect2( - hw, - hd, W - 3.4, D * 0.55), lux, false)
		var bed: = _bedroom(w, o, Rect2( - hw, - hd + D * 0.5, W * 0.6, D * 0.5), false, lux, false)
		w.points["house_%d_bed" % i] = bed
		w.points["house_%d_wardrobe" % i] = o + Vector3(hw - 1.2, 0, hd - 0.9)
		w.box(Vector3(1.3, 2.1, 0.6), o + Vector3(hw - 1.2, 1.05, hd - 0.35), dark_wood)
	else:
		_kitchen(w, o, Rect2(hw - 3.6, - hd, 3.6, minf(2.0, living.size.y * 0.45)), lux)
		var lr: = Rect2( - hw, - hd, W - 3.8, living.size.y)
		match str(sp.get("dis", "")):
			"villa": _living_villa(w, o, lr)
			"konak": _living_konak(w, o, lr)
			"malikane": _living_malikane(w, o, lr)
			_: _living(w, o, lr, lux, lux >= 2)

		var bath_w: = 2.2 if sp["banyo"] else 0.0
		var rooms_w: = W - bath_w
		var rw: = rooms_w / nb
		var gaps: Array = []
		for k in nb:
			var rx0: = - hw + k * rw
			gaps.append([rx0 + rw * 0.5 - 0.45 + hw, rx0 + rw * 0.5 + 0.45 + hw])
		if bath_w > 0.0:
			gaps.append([W - bath_w * 0.5 - 0.4, W - bath_w * 0.5 + 0.4])
		InteriorBuilder.wall(w, o + Vector3( - hw, 0, split), o + Vector3(hw, 0, split), H, paint, gaps)
		for k in nb:
			var rx0: = - hw + k * rw
			if k > 0:
				InteriorBuilder.wall(w, o + Vector3(rx0, 0, split), o + Vector3(rx0, 0, hd), H, paint)
			var master: = k == 0
			var r: = Rect2(rx0, split, rw, hd - split)
			var bed: = _bedroom(w, o, r, master, lux, true)
			if master:
				w.points["house_%d_bed" % i] = bed
				w.points["house_%d_wardrobe" % i] = o + Vector3(rx0 + rw - 0.95, 0, split + 1.0)
			w.label("YATAK ODASI" if master else "ODA", o + Vector3(rx0 + rw * 0.5, 2.35, split - 0.09), 18, Color(1, 0.88, 0.6), PI, 4)
		if bath_w > 0.0:
			var bx0: = hw - bath_w
			InteriorBuilder.wall(w, o + Vector3(bx0, 0, split), o + Vector3(bx0, 0, hd), H, paint)
			_bath(w, o, Rect2(bx0, split, bath_w, hd - split), lux)
			w.label("BANYO", o + Vector3(bx0 + bath_w * 0.5, 2.35, split - 0.09), 18, Color(1, 0.88, 0.6), PI, 4)
	match str(sp.get("dis", "")):
		"villa": _whole_villa(w, o, W, D)
		"konak": _whole_konak(w, o, W, D)
		"malikane": _whole_malikane(w, o, W, D, door_z)
	w.label(str(sp["ad"]).to_upper(), o + Vector3(hw - 0.09, 2.35, door_z), 22, Color(1, 0.85, 0.45), - PI * 0.5, 5)
	w.points["house_%d_in" % i] = o + Vector3(hw - 0.9, 0.2, door_z)
	w.points["house_%d_exit" % i] = o + Vector3(hw - 0.4, 0, door_z)
	w.safe_zones.append([o, maxf(W, D) * 0.6])


static func _living(w: WorldBuilder, o: Vector3, r: Rect2, lux: int, fireplace: bool) -> void :
	var c: = o + Vector3(r.get_center().x, 0, r.get_center().y)
	var fabric: = Tex.color_mat([Color(0.45, 0.4, 0.32), Color(0.22, 0.32, 0.22), Color(0.3, 0.22, 0.35), Color(0.85, 0.83, 0.78)][lux], 0.95)
	var pillow: = Tex.color_mat([Color(0.6, 0.5, 0.3), Color(0.75, 0.6, 0.3), Color(0.8, 0.7, 0.4), Color(0.2, 0.2, 0.22)][lux], 0.95)
	var dark: = Tex.color_mat(Color(0.25, 0.16, 0.1), 0.55)
	var x0: = o.x + r.position.x
	var z0: = o.z + r.position.y

	var slen: = minf(r.size.y - 1.0, 3.6)
	InteriorBuilder.sofa(w, Vector3(x0 + 0.55, 0, c.z), slen, false, Vector3(1, 0, 0), fabric, pillow)
	if lux >= 1:
		InteriorBuilder.sofa(w, Vector3(c.x - 0.2, 0, z0 + 0.55), minf(r.size.x - 2.0, 2.6), true, Vector3(0, 0, 1), fabric, pillow)

	var rug: = Tex.color_mat([Color(0.45, 0.3, 0.2), Color(0.55, 0.1, 0.1), Color(0.15, 0.2, 0.4), Color(0.9, 0.88, 0.84)][lux], 0.95)
	w.box(Vector3(minf(3.4, r.size.x - 1.4), 0.012, minf(2.6, r.size.y - 1.2)), Vector3(c.x - 0.3, 0.01, c.z), rug, false)
	w.box(Vector3(1.0, 0.06, 0.6), Vector3(c.x - 0.6, 0.42, c.z), dark, true)
	w.cylinder(0.035, 0.08, Vector3(c.x - 0.7, 0.49, c.z), Tex.color_mat(Color(0.62, 0.18, 0.06, 0.85), 0.05))

	var tvx: = x0 + r.size.x - 0.4
	w.box(Vector3(0.5, 0.5, 1.8), Vector3(tvx, 0.25, c.z), dark)
	var tvw: float = [0.9, 1.2, 1.4, 1.9][lux]
	w.box(Vector3(0.06, tvw * 0.58, tvw), Vector3(tvx + 0.05, 1.05, c.z), Tex.color_mat(Color(0.03, 0.03, 0.035), 0.15, 0.3), false)
	w.box(Vector3(0.01, tvw * 0.52, tvw - 0.08), Vector3(tvx - 0.0, 1.05, c.z), Tex.emissive_mat(Color(0.35, 0.5, 0.75), 0.6), false)
	w.tv_spots.append({"c": Vector3(tvx - 0.005, 1.05, c.z), "n": Vector3(-1, 0, 0), "size": Vector2(tvw - 0.08, tvw * 0.52), "ad": "Salon televizyonu"})

	var window_mat: = Tex.emissive_mat(Color(0.75, 0.86, 1.0), 0.9)
	w.box(Vector3(1.8, 1.3, 0.04), Vector3(c.x - 0.5, 1.55, z0 + 0.05), window_mat, false)
	for sx in [-1.15, 1.15]:
		w.box(Vector3(0.45, 2.3, 0.05), Vector3(c.x - 0.5 + sx, 1.3, z0 + 0.15), Tex.color_mat([Color(0.5, 0.4, 0.3), Color(0.5, 0.12, 0.14), Color(0.3, 0.2, 0.4), Color(0.85, 0.82, 0.75)][lux], 0.9), false)

	w.cylinder(0.18, 0.35, Vector3(x0 + 0.5, 0.17, z0 + 0.5), Tex.color_mat(Color(0.65, 0.32, 0.18)), true)
	for k in 6:
		var a: = k * TAU / 6.0
		w.box(Vector3(0.06, 0.6, 0.16), Vector3(x0 + 0.5 + cos(a) * 0.08, 0.6, z0 + 0.5 + sin(a) * 0.08), Tex.color_mat(Color(0.15, 0.45, 0.18)), false, a)
	if fireplace:

		var fx: = c.x + 0.6
		w.box(Vector3(1.4, 1.2, 0.5), Vector3(fx, 0.6, z0 + 0.3), Tex.color_mat(Color(0.55, 0.5, 0.45), 0.9))
		w.box(Vector3(0.8, 0.55, 0.05), Vector3(fx, 0.45, z0 + 0.56), Tex.emissive_mat(Color(1.0, 0.5, 0.15), 1.8), false)
		w.box(Vector3(1.6, 0.08, 0.6), Vector3(fx, 1.24, z0 + 0.32), Tex.color_mat(Color(0.35, 0.25, 0.18), 0.6), false)
		InteriorBuilder.omni(w, Vector3(fx, 0.8, z0 + 1.0), 4.0, 0.9, Color(1.0, 0.6, 0.3))
	if lux >= 3:

		w.box(Vector3(0.6, 1.05, 2.0), Vector3(c.x + r.size.x * 0.25, 0.52, c.z + r.size.y * 0.3), Tex.color_mat(Color(0.1, 0.1, 0.12), 0.3, 0.4))
		for k in 3:
			w.cylinder(0.18, 0.04, Vector3(c.x + r.size.x * 0.25 - 0.6, 0.75, c.z + r.size.y * 0.3 - 0.6 + k * 0.6), Tex.color_mat(Color(0.75, 0.6, 0.3), 0.3, 0.8))

	w.sphere(0.22, Vector3(c.x - 0.3, H - 0.45, c.z), Tex.emissive_mat(Color(1.0, 0.88, 0.65), 1.3))
	InteriorBuilder.omni(w, Vector3(c.x - 0.3, H - 0.6, c.z), maxf(r.size.x, r.size.y) * 0.8, 1.15)

static func _kitchen(w: WorldBuilder, o: Vector3, r: Rect2, lux: int) -> void :
	var x0: = o.x + r.position.x
	var z0: = o.z + r.position.y
	var cab: = Tex.color_mat([Color(0.8, 0.76, 0.66), Color(0.9, 0.86, 0.78), Color(0.75, 0.55, 0.38), Color(0.12, 0.12, 0.13)][lux], 0.5)
	var top: = Tex.color_mat(Color(0.86, 0.85, 0.82) if lux < 3 else Color(0.95, 0.95, 0.95), 0.2)
	var metal: = Tex.color_mat(Color(0.75, 0.76, 0.78), 0.25, 0.8)
	var klen: = r.size.x - 0.4
	w.box(Vector3(klen - 0.8, 0.86, 0.6), Vector3(x0 + (klen - 0.8) * 0.5 + 0.1, 0.43, z0 + 0.4), cab)
	w.box(Vector3(klen - 0.7, 0.04, 0.64), Vector3(x0 + (klen - 0.8) * 0.5 + 0.1, 0.88, z0 + 0.42), top, false)
	w.box(Vector3(0.62, 0.02, 0.5), Vector3(x0 + 0.8, 0.9, z0 + 0.42), Tex.color_mat(Color(0.05, 0.05, 0.05), 0.2), false)
	w.cylinder(0.11, 0.17, Vector3(x0 + 0.7, 1.0, z0 + 0.35), metal)
	w.box(Vector3(0.6, 0.05, 0.42), Vector3(x0 + 1.9, 0.885, z0 + 0.42), metal, false)
	w.box(Vector3(0.7, 1.85, 0.66), Vector3(x0 + klen - 0.25, 0.925, z0 + 0.4), Tex.color_mat(Color(0.95, 0.95, 0.93) if lux < 3 else Color(0.7, 0.72, 0.74), 0.4, 0.3 if lux >= 3 else 0.0))
	w.box(Vector3(klen - 0.8, 0.6, 0.35), Vector3(x0 + (klen - 0.8) * 0.5 + 0.1, 1.95, z0 + 0.25), cab, false)
	InteriorBuilder.omni(w, Vector3(x0 + klen * 0.5, H - 0.4, z0 + 1.0), 3.5, 0.8, Color(1.0, 0.96, 0.9))


static func _bedroom(w: WorldBuilder, o: Vector3, r: Rect2, double: bool, lux: int, walls_room: bool) -> Vector3:
	var x0: = o.x + r.position.x
	var z0: = o.z + r.position.y
	var x1: = x0 + r.size.x
	var z1: = z0 + r.size.y
	var dark: = Tex.color_mat(Color(0.28, 0.17, 0.1), 0.55)
	var bw: = 1.55 if double else 1.0
	var bx: = x0 + 0.25 + bw * 0.5
	var bz: = z1 - 1.15
	w.box(Vector3(bw, 0.36, 2.0), Vector3(bx, 0.18, bz), dark)
	w.box(Vector3(bw - 0.05, 0.16, 1.95), Vector3(bx, 0.44, bz), Tex.color_mat(Color(0.96, 0.95, 0.93)), false)
	var quilt: Color = [Color(0.35, 0.3, 0.25), Color(0.1, 0.12, 0.28), Color(0.45, 0.15, 0.25), Color(0.85, 0.8, 0.7)][lux]
	w.box(Vector3(bw - 0.02, 0.08, 1.35), Vector3(bx, 0.55, bz - 0.3), Tex.color_mat(quilt, 0.95), false)
	w.box(Vector3(bw - 0.3, 0.13, 0.34), Vector3(bx, 0.58, bz + 0.75), Tex.color_mat(Color(0.95, 0.94, 0.9)), false)
	w.box(Vector3(bw + 0.1, 0.9, 0.08), Vector3(bx, 0.6, z1 - 0.1), dark, false)
	w.box(Vector3(0.42, 0.5, 0.38), Vector3(bx + bw * 0.5 + 0.3, 0.25, z1 - 0.3), dark)
	w.cylinder(0.08, 0.28, Vector3(bx + bw * 0.5 + 0.3, 0.64, z1 - 0.3), Tex.color_mat(Color(0.95, 0.85, 0.6), 0.6))
	if walls_room:
		w.box(Vector3(0.6, 2.1, 1.2), Vector3(x1 - 0.4, 1.05, z0 + 1.0), dark)
	w.box(Vector3(minf(2.0, r.size.x - 0.8), 0.012, 1.2), Vector3((x0 + x1) * 0.5, 0.01, z0 + 1.2), Tex.color_mat(Color(0.75, 0.6, 0.45), 0.95), false)
	w.box(Vector3(1.0, 1.0, 0.04), Vector3((x0 + x1) * 0.5, 1.75, z1 - 0.03), Tex.emissive_mat(Color(0.75, 0.86, 1.0), 0.9), false)
	InteriorBuilder.omni(w, Vector3((x0 + x1) * 0.5, H - 0.4, (z0 + z1) * 0.5), maxf(r.size.x, r.size.y) * 0.9, 0.75)
	return Vector3(bx + bw * 0.5 + 0.55, 0, bz - 0.5)

static func _bath(w: WorldBuilder, o: Vector3, r: Rect2, lux: int) -> void :
	var x0: = o.x + r.position.x
	var z0: = o.z + r.position.y
	var x1: = x0 + r.size.x
	var z1: = z0 + r.size.y
	var white: = Tex.color_mat(Color(0.96, 0.96, 0.95), 0.3)
	var tile: = Tex.color_mat([Color(0.75, 0.82, 0.86), Color(0.82, 0.9, 0.95), Color(0.9, 0.85, 0.75), Color(0.2, 0.22, 0.25)][lux], 0.3)
	w.box(Vector3(r.size.x - 0.1, 0.012, r.size.y - 0.1), Vector3((x0 + x1) * 0.5, 0.008, (z0 + z1) * 0.5), tile, false)
	w.box(Vector3(0.4, 0.42, 0.55), Vector3(x1 - 0.35, 0.21, z0 + 0.8), white)
	w.box(Vector3(0.45, 0.15, 0.38), Vector3(x1 - 0.3, 0.82, z0 + 1.8), white, false)
	w.box(Vector3(0.02, 0.6, 0.45), Vector3(x1 - 0.09, 1.45, z0 + 1.8), Tex.color_mat(Color(0.8, 0.88, 0.92), 0.04, 0.9), false)
	if lux >= 2:
		w.box(Vector3(0.75, 0.55, 1.6), Vector3(x0 + 0.5, 0.27, z1 - 0.9), white)
	else:
		w.box(Vector3(0.85, 0.08, 0.85), Vector3(x0 + 0.5, 0.04, z1 - 0.55), white, false)
	InteriorBuilder.omni(w, Vector3((x0 + x1) * 0.5, H - 0.4, (z0 + z1) * 0.5), 3.0, 0.7, Color(0.95, 0.98, 1.0))




static func _living_villa(w: WorldBuilder, o: Vector3, r: Rect2) -> void :
	var x0: = o.x + r.position.x
	var z0: = o.z + r.position.y
	var c: = o + Vector3(r.get_center().x, 0, r.get_center().y)
	var white: = Tex.color_mat(Color(0.94, 0.94, 0.93), 0.85)
	var grey: = Tex.color_mat(Color(0.35, 0.36, 0.38), 0.9)
	var black: = Tex.color_mat(Color(0.06, 0.06, 0.07), 0.3, 0.3)
	var glass: = Tex.color_mat(Color(0.7, 0.85, 0.9, 0.45), 0.05, 0.2)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	w.box(Vector3(r.size.x - 0.4, 2.3, 0.04), Vector3(c.x, 1.3, z0 + 0.05), Tex.emissive_mat(Color(0.72, 0.85, 1.0), 1.1), false)
	for k in 5:
		w.box(Vector3(0.05, 2.4, 0.06), Vector3(x0 + 0.2 + k * (r.size.x - 0.4) / 4.0, 1.3, z0 + 0.08), black, false)

	InteriorBuilder.sofa(w, Vector3(c.x - 0.4, 0, c.z + 0.9), 3.4, true, Vector3(0, 0, -1), white, grey)
	InteriorBuilder.sofa(w, Vector3(c.x - 2.5, 0, c.z - 0.3), 2.0, false, Vector3(1, 0, 0), white, grey)
	w.box(Vector3(1.2, 0.04, 0.7), Vector3(c.x - 0.4, 0.4, c.z - 0.3), glass, true)
	w.box(Vector3(3.6, 0.01, 2.6), Vector3(c.x - 0.6, 0.012, c.z - 0.1), Tex.color_mat(Color(0.55, 0.55, 0.57), 1.0), false)

	var tvx: = x0 + r.size.x - 0.15
	w.box(Vector3(0.1, 2.2, 3.0), Vector3(tvx, 1.3, c.z - 0.3), Tex.color_mat(Color(0.25, 0.18, 0.12), 0.6), false)
	w.box(Vector3(0.06, 1.15, 2.0), Vector3(tvx - 0.08, 1.35, c.z - 0.3), black, false)
	w.box(Vector3(0.01, 1.05, 1.9), Vector3(tvx - 0.12, 1.35, c.z - 0.3), Tex.emissive_mat(Color(0.3, 0.55, 0.8), 0.7), false)
	w.tv_spots.append({"c": Vector3(tvx - 0.125, 1.35, c.z - 0.3), "n": Vector3(-1, 0, 0), "size": Vector2(1.9, 1.05), "ad": "Salon televizyonu"})
	w.box(Vector3(0.45, 0.4, 2.6), Vector3(tvx - 0.3, 0.2, c.z - 0.3), white)

	var ix: = x0 + r.size.x - 1.2
	var iz: = z0 + 3.0
	w.box(Vector3(0.9, 0.92, 2.2), Vector3(ix, 0.46, iz), white)
	w.box(Vector3(1.0, 0.05, 2.3), Vector3(ix, 0.94, iz), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.15, 0.5), false)
	for k in 3:
		w.cylinder(0.2, 0.05, Vector3(ix - 0.75, 0.72, iz - 0.7 + k * 0.7), black)
		w.cylinder(0.03, 0.7, Vector3(ix - 0.75, 0.35, iz - 0.7 + k * 0.7), black)
		w.cylinder(0.12, 0.25, Vector3(ix, 2.35, iz - 0.7 + k * 0.7), Tex.emissive_mat(Color(1.0, 0.85, 0.6), 1.6), false, 0.05)

	for p in [Vector3(x0 + 0.5, 0, z0 + 0.6), Vector3(x0 + 0.5, 0, z0 + r.size.y - 0.6)]:
		w.cylinder(0.28, 0.5, p + Vector3(0, 0.25, 0), white, true)
		w.sphere(0.5, p + Vector3(0, 1.05, 0), Tex.color_mat(Color(0.15, 0.42, 0.18), 0.9))
	for k in 2:
		w.box(Vector3(0.04, 1.0, 1.4), Vector3(x0 + 0.04, 1.6, c.z - 1.2 + k * 1.8), Tex.color_mat([Color(0.85, 0.3, 0.2), Color(0.2, 0.4, 0.75)][k], 0.8), false)
	InteriorBuilder.omni(w, Vector3(c.x, H - 0.5, c.z), maxf(r.size.x, r.size.y) * 0.8, 1.25, Color(1.0, 0.97, 0.92))


static func _whole_villa(w: WorldBuilder, o: Vector3, W: float, D: float) -> void :
	w.box(Vector3(W - 0.1, 0.006, D - 0.1), o + Vector3(0, 0.004, 0), Tex.pbr("concrete", Vector3(2.5, 2.5, 2.5), null, 0.65, 0.25), false)
	w.label("TEPE VİLLASI", o + Vector3( - W * 0.5 + 0.08, 2.4, - D * 0.25), 30, Color(0.2, 0.2, 0.22), PI * 0.5, 0)



static func _living_konak(w: WorldBuilder, o: Vector3, r: Rect2) -> void :
	var x0: = o.x + r.position.x
	var z0: = o.z + r.position.y
	var c: = o + Vector3(r.get_center().x, 0, r.get_center().y)
	var wood: = Tex.color_mat(Color(0.36, 0.22, 0.12), 0.7)
	var cushion: = Tex.color_mat(Color(0.62, 0.12, 0.1), 0.95)
	var pillow: = Tex.color_mat(Color(0.85, 0.65, 0.25), 0.95)
	var brass: = Tex.color_mat(Color(0.85, 0.65, 0.28), 0.25, 0.9)

	var sl: = r.size.x - 2.0
	w.box(Vector3(sl, 0.35, 0.85), Vector3(x0 + sl * 0.5 + 0.1, 0.175, z0 + 0.55), wood)
	w.box(Vector3(sl, 0.12, 0.8), Vector3(x0 + sl * 0.5 + 0.1, 0.41, z0 + 0.55), cushion, false)
	for k in int(sl / 0.9):
		w.box(Vector3(0.7, 0.45, 0.16), Vector3(x0 + 0.55 + k * 0.9, 0.7, z0 + 0.2), pillow if k % 2 == 0 else cushion, false)
	var sl2: = r.size.y - 1.6
	w.box(Vector3(0.85, 0.35, sl2), Vector3(x0 + 0.55, 0.175, z0 + 1.0 + sl2 * 0.5), wood)
	w.box(Vector3(0.8, 0.12, sl2), Vector3(x0 + 0.55, 0.41, z0 + 1.0 + sl2 * 0.5), cushion, false)
	for k in int(sl2 / 0.9):
		w.box(Vector3(0.16, 0.45, 0.7), Vector3(x0 + 0.2, 0.7, z0 + 1.45 + k * 0.9), pillow if k % 2 == 1 else cushion, false)

	for kk in 2:
		var kc: = Vector3(c.x - 1.2 + kk * 2.6, 0.012, c.z)
		w.box(Vector3(2.4, 0.01, 3.2), kc, Tex.color_mat(Color(0.6, 0.15, 0.12), 0.95), false)
		w.box(Vector3(2.0, 0.012, 2.8), kc, Tex.color_mat(Color(0.15, 0.2, 0.4), 0.95), false)
		w.box(Vector3(1.2, 0.014, 1.8), kc, Tex.color_mat(Color(0.85, 0.7, 0.35), 0.95), false)

	w.cylinder(0.55, 0.05, Vector3(c.x - 1.0, 0.35, c.z), brass, true)
	w.cylinder(0.08, 0.32, Vector3(c.x - 1.0, 0.16, c.z), wood)
	w.cylinder(0.16, 0.42, Vector3(c.x - 1.0, 0.59, c.z), brass)
	w.cylinder(0.07, 0.1, Vector3(c.x - 1.0, 0.85, c.z), brass)
	for k in 4:
		var a: = k * TAU / 4.0
		w.cylinder(0.03, 0.08, Vector3(c.x - 1.0 + cos(a) * 0.35, 0.42, c.z + sin(a) * 0.35), Tex.color_mat(Color(0.65, 0.2, 0.06, 0.85), 0.05))

	var tx: = c.x + 1.6
	w.box(Vector3(0.8, 0.05, 0.8), Vector3(tx, 0.62, c.z + 0.8), wood, true)
	w.box(Vector3(0.7, 0.06, 0.5), Vector3(tx, 0.66, c.z + 0.8), Tex.color_mat(Color(0.55, 0.35, 0.18), 0.6), false)
	for sx in [-0.7, 0.7]:
		w.box(Vector3(0.4, 0.42, 0.4), Vector3(tx + sx, 0.21, c.z + 0.8), wood, true)

	w.box(Vector3(1.6, 1.4, 0.04), Vector3(c.x + 1.0, 1.6, z0 + 0.05), Tex.emissive_mat(Color(0.95, 0.85, 0.6), 0.8), false)
	for k in 6:
		w.box(Vector3(0.03, 1.4, 0.05), Vector3(c.x + 0.25 + k * 0.3, 1.6, z0 + 0.09), wood, false)
		w.box(Vector3(1.6, 0.03, 0.05), Vector3(c.x + 1.0, 0.95 + k * 0.26, z0 + 0.09), wood, false)
	var ex: = x0 + r.size.x - 0.06
	w.box(Vector3(0.05, 1.0, 0.8), Vector3(ex, 1.7, c.z - 0.9), Tex.color_mat(Color(0.45, 0.33, 0.15), 0.5, 0.4), false)
	w.box(Vector3(0.02, 0.85, 0.65), Vector3(ex - 0.03, 1.7, c.z - 0.9), Tex.color_mat(Color(0.55, 0.5, 0.45), 0.9), false)
	w.label("Hırt Hasan\n1938–2026", Vector3(ex - 0.05, 1.12, c.z - 0.9), 14, Color(0.95, 0.9, 0.8), - PI * 0.5, 3)
	for yy in 3:
		for zz in 4:
			w.box(Vector3(0.02, 0.3, 0.3), Vector3(ex - 0.01, 1.3 + yy * 0.32, c.z + 0.5 + zz * 0.32), Tex.color_mat([Color(0.15, 0.4, 0.75), Color(0.9, 0.92, 0.95), Color(0.1, 0.55, 0.6)][(yy + zz) % 3], 0.3), false)
	InteriorBuilder.omni(w, Vector3(c.x - 2.0, H - 0.6, c.z), maxf(r.size.x, r.size.y) * 0.75, 1.45, Color(1.0, 0.85, 0.6))
	InteriorBuilder.omni(w, Vector3(c.x + 2.5, H - 0.6, c.z), maxf(r.size.x, r.size.y) * 0.6, 1.2, Color(1.0, 0.85, 0.6))

	for lx in [-2.0, 2.5]:
		w.cylinder(0.01, 0.5, Vector3(c.x + lx, H - 0.35, c.z), Tex.color_mat(Color(0.2, 0.2, 0.2), 0.5))
		w.sphere(0.16, Vector3(c.x + lx, H - 0.7, c.z), Tex.emissive_mat(Color(1.0, 0.8, 0.5), 1.8))


static func _whole_konak(w: WorldBuilder, o: Vector3, W: float, D: float) -> void :
	var dark: = Tex.color_mat(Color(0.33, 0.2, 0.11), 0.75)
	var plank: = Tex.color_mat(Color(0.45, 0.29, 0.15), 0.8)
	w.box(Vector3(W - 0.1, 0.006, D - 0.1), o + Vector3(0, 0.004, 0), plank, false)
	var x: = - W * 0.5 + 0.8
	while x < W * 0.5:
		w.box(Vector3(0.18, 0.22, D - 0.2), o + Vector3(x, H - 0.11, 0), dark, false)
		x += 1.6
	for zz in [ - D * 0.5 + 0.04, D * 0.5 - 0.04]:
		w.box(Vector3(W - 0.2, 0.9, 0.03), o + Vector3(0, 0.45, zz), dark, false)
	w.box(Vector3(0.03, 0.9, D - 0.2), o + Vector3( - W * 0.5 + 0.04, 0.45, 0), dark, false)



static func _living_malikane(w: WorldBuilder, o: Vector3, r: Rect2) -> void :
	var x0: = o.x + r.position.x
	var z0: = o.z + r.position.y
	var c: = o + Vector3(r.get_center().x, 0, r.get_center().y)
	var marble: = Tex.color_mat(Color(0.93, 0.92, 0.9), 0.15, 0.1)
	var gold: = Tex.color_mat(Color(0.85, 0.68, 0.25), 0.2, 0.9)
	var velvet: = Tex.color_mat(Color(0.45, 0.06, 0.1), 0.95)
	var black: = Tex.color_mat(Color(0.03, 0.03, 0.035), 0.08, 0.3)

	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var p: = Vector3(c.x + sx * (r.size.x * 0.32), 0, c.z + sz * (r.size.y * 0.3))
			w.cylinder(0.22, H, p + Vector3(0, H * 0.5, 0), marble, true)
			w.box(Vector3(0.55, 0.15, 0.55), p + Vector3(0, H - 0.08, 0), gold, false)
			w.box(Vector3(0.55, 0.15, 0.55), p + Vector3(0, 0.08, 0), marble, false)

	InteriorBuilder.sofa(w, Vector3(c.x - 0.6, 0, z0 + 0.6), 3.0, true, Vector3(0, 0, 1), velvet, gold)
	InteriorBuilder.sofa(w, Vector3(x0 + 0.6, 0, c.z), 2.2, false, Vector3(1, 0, 0), velvet, gold)
	w.box(Vector3(1.3, 0.06, 0.8), Vector3(c.x - 0.6, 0.45, c.z - 0.6), marble, true)
	w.box(Vector3(4.0, 0.012, 3.0), Vector3(c.x - 0.6, 0.012, c.z - 0.4), Tex.color_mat(Color(0.5, 0.08, 0.1), 0.95), false)
	w.box(Vector3(3.6, 0.014, 2.6), Vector3(c.x - 0.6, 0.013, c.z - 0.4), Tex.color_mat(Color(0.82, 0.68, 0.35), 0.9), false)
	w.box(Vector3(3.4, 0.016, 2.4), Vector3(c.x - 0.6, 0.014, c.z - 0.4), Tex.color_mat(Color(0.5, 0.08, 0.1), 0.95), false)

	var px: = c.x + r.size.x * 0.18
	var pz: = c.z + r.size.y * 0.22
	w.box(Vector3(1.5, 0.3, 1.0), Vector3(px, 0.8, pz), black, true)
	w.box(Vector3(1.4, 0.04, 0.9), Vector3(px + 0.1, 1.2, pz - 0.2), black, false, 0.35)
	for lx in [-0.6, 0.6]:
		w.cylinder(0.05, 0.65, Vector3(px + lx, 0.33, pz), black)
	w.box(Vector3(1.4, 0.06, 0.25), Vector3(px, 0.96, pz + 0.55), Tex.color_mat(Color(0.95, 0.95, 0.92), 0.3), false)
	w.box(Vector3(0.8, 0.5, 0.4), Vector3(px, 0.25, pz + 1.0), black, true)

	var fx: = c.x + 1.4
	w.box(Vector3(1.8, 1.3, 0.5), Vector3(fx, 0.65, z0 + 0.3), marble)
	w.box(Vector3(1.0, 0.65, 0.05), Vector3(fx, 0.5, z0 + 0.56), Tex.emissive_mat(Color(1.0, 0.5, 0.15), 1.8), false)
	w.box(Vector3(2.0, 0.08, 0.6), Vector3(fx, 1.34, z0 + 0.32), gold, false)
	w.box(Vector3(1.4, 1.0, 0.04), Vector3(fx, 2.0, z0 + 0.06), Tex.color_mat(Color(0.8, 0.85, 0.88), 0.03, 0.9), false)
	w.box(Vector3(1.55, 1.15, 0.03), Vector3(fx, 2.0, z0 + 0.04), gold, false)
	InteriorBuilder.omni(w, Vector3(fx, 0.8, z0 + 1.1), 4.0, 0.9, Color(1.0, 0.6, 0.3))

	for k in 2:
		var tz: = c.z - 1.6 + k * 3.0
		w.box(Vector3(0.04, 1.1, 1.4), Vector3(x0 + 0.04, 1.65, tz), gold, false)
		w.box(Vector3(0.02, 0.95, 1.25), Vector3(x0 + 0.07, 1.65, tz), Tex.color_mat([Color(0.25, 0.35, 0.2), Color(0.3, 0.25, 0.4)][k], 0.9), false)
	w.cylinder(0.3, 1.0, Vector3(x0 + r.size.x - 0.7, 0.5, z0 + 0.7), marble, true)
	w.sphere(0.25, Vector3(x0 + r.size.x - 0.7, 1.35, z0 + 0.7), marble)

	var ac: = Vector3(c.x - 0.6, H - 0.7, c.z - 0.4)
	w.cylinder(0.02, 0.5, ac + Vector3(0, 0.45, 0), gold)
	w.cylinder(0.55, 0.06, ac, gold)
	for k in 10:
		var a: = k * TAU / 10.0
		w.sphere(0.09, ac + Vector3(cos(a) * 0.5, -0.15, sin(a) * 0.5), Tex.emissive_mat(Color(1.0, 0.92, 0.75), 2.0))
	w.sphere(0.18, ac + Vector3(0, -0.3, 0), Tex.emissive_mat(Color(1.0, 0.95, 0.85), 2.2))
	InteriorBuilder.omni(w, ac + Vector3(0, -0.4, 0), maxf(r.size.x, r.size.y) * 0.9, 1.35, Color(1.0, 0.92, 0.8))


static func _whole_malikane(w: WorldBuilder, o: Vector3, W: float, D: float, door_z: float) -> void :
	w.box(Vector3(5.0, 0.016, 1.3), o + Vector3(W * 0.5 - 2.6, 0.016, door_z), Tex.color_mat(Color(0.55, 0.06, 0.08), 0.95), false)
	var gold: = Tex.color_mat(Color(0.85, 0.68, 0.25), 0.2, 0.9)
	for zz in [ - D * 0.5 + 0.03, D * 0.5 - 0.03]:
		w.box(Vector3(W - 0.2, 0.12, 0.03), o + Vector3(0, 0.06, zz), gold, false)
