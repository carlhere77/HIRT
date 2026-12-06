extends RefCounted

const ConcertDecor = preload("res://scripts/world/concert_decor.gd")
const ParkingGarage = preload("res://scripts/world/parking_garage.gd")
const EastDistrict = preload("res://scripts/world/east_district.gd")


static func build(w) -> void :
	var asphalt: Material = w.m_asphalt
	var paint: = Tex.color_mat(Color(0.94, 0.9, 0.73), 0.7)
	var concrete: Material = w.m_concrete
	var metal: Material = w.m_metal
	var dark: = Tex.color_mat(Color(0.11, 0.13, 0.16), 0.9)
	var wood: Material = w.m_wood

	# v0.25.2: zemin 2 cm aşağıda; eskiden üst yüzü ev/karakol iç mekân zeminiyle aynı seviyedeydi (y=0) ve titreşiyordu
	w.box(Vector3(300.0, 1.0, 335.0), Vector3(250.0, -0.52, -52.5), w.m_pave)
	# v0.22.8: ana yol x 284'te biter (eskiden ev iç mekânının içinden geçiyordu); oradan paddock yolu
	w.box(Vector3(184.0, 0.05, 14.0), Vector3(192.0, 0.025, 0.0), asphalt, false)
	w.roads.append(Rect2(100, -7, 184, 14))
	w.box(Vector3(1.0, 4.2, 335.0), Vector3(400.0, 2.1, -52.5), concrete)
	w.box(Vector3(300.0, 4.2, 1.0), Vector3(250.0, 2.1, 115.0), concrete)
	# v0.83.0: güney duvarında x 175–185 yolunun ucunda Yeni Doğu Bölgesi'ne kapı (x 173…187)
	w.box(Vector3(73.0, 4.2, 1.0), Vector3(136.5, 2.1, -220.0), concrete)
	w.box(Vector3(213.0, 4.2, 1.0), Vector3(293.5, 2.1, -220.0), concrete)
	if DemoGate.no_sahilkent():
		# v0.94.1: demo — Sahilkent yolu kapalı: kapı ağzı duvarla örülür, üstünde tabela
		w.box(Vector3(14.2, 4.2, 1.0), Vector3(180.0, 2.1, -220.0), concrete)
		for sgn in [1.0, -1.0]:
			w.label("SAHİL YOLU KAPALI", Vector3(180.0, 2.9, -220.0 + sgn * 0.56), 40, Color(1, 0.85, 0.3), 0.0 if sgn > 0 else PI, 6)
			w.label("Sahilkent — Tam sürümde", Vector3(180.0, 2.3, -220.0 + sgn * 0.56), 26, Color(1, 1, 1), 0.0 if sgn > 0 else PI, 4)
	w.label("OTOPARK · KONSER · YARIŞ / DRİFT · AÇIK ARTIRMA", Vector3(107, 4.5, -8.0), 26, Color(1, 0.82, 0.25), PI, 10)
	_build_parking(w, asphalt, paint, metal)
	_build_track(w, asphalt, paint, dark)
	_build_concert(w, concrete, metal, dark)
	_build_auction(w, concrete, metal, wood, paint)
	EastDistrict.build_surroundings(w)
	# v0.42.2: z = 9 duvar ağzının (−8,5…8,5) dışında kalıyordu, yayalar sınır duvarına yürüyordu
	w.ped_chains.append(PackedVector3Array([Vector3(97, 0, 7.6), Vector3(115, 0, 7.6), Vector3(135, 0, 17), Vector3(135, 0, 25)]))
	# v0.42.2: zincirler birbirine ancak duvar/bina içinden geçen uzun bağlarla tutunuyordu; artık ilk noktaları bir önceki
	# zincirin noktasıyla çakışıyor (yol karşıdan karşıya), konser zinciri de kapı ağzının ortasından (x = 236) giriyor
	w.ped_chains.append(PackedVector3Array([Vector3(115, 0, 7.6), Vector3(115, 0, -9), Vector3(130, 0, -21), Vector3(130, 0, -38)]))
	w.ped_chains.append(PackedVector3Array([Vector3(115, 0, -9), Vector3(150, 0, -9.4), Vector3(178, 0, -9.4), Vector3(178, 0, -79), Vector3(236, 0, -79), Vector3(236, 0, -101)]))
	w.ped_chains.append(PackedVector3Array([Vector3(178, 0, -9.4), Vector3(250, 0, -9.4), Vector3(282, 0, -9.4), Vector3(288, 0, -14), Vector3(288, 0, -23), Vector3(304, 0, -23)]))

static func _build_parking(w, asphalt: Material, paint: Material, metal: Material) -> void :
	ParkingGarage.build(w, asphalt, paint, metal)

static func _parking_ramp(w, a: Vector3, b: Vector3, mat: Material) -> void :
	var dz: = absf(b.z - a.z)
	var slope: = - atan2(b.y - a.y, dz)
	var basis: = Basis(Vector3.UP, PI if b.z < a.z else 0.0) * Basis(Vector3.RIGHT, slope)
	var length: = a.distance_to(b)
	var xf: = Transform3D(basis, (a + b) * 0.5)
	var mesh: = BoxMesh.new()
	mesh.size = Vector3(6.0, 0.25, length)
	w._batch(mesh, xf, mat)
	var shape: = CollisionShape3D.new()
	var box_shape: = BoxShape3D.new()
	box_shape.size = mesh.size
	shape.shape = box_shape
	shape.transform = xf
	w._static_body.add_child(shape)

static func _build_track(w, asphalt: Material, paint: Material, dark: Material) -> void :
	EastDistrict.build_track(w, asphalt, paint, dark)

static func _build_concert(w, concrete: Material, metal: Material, dark: Material) -> void :
	var x0: = 190.0
	var x1: = 282.0
	var z0: = -207.0
	var z1: = -89.0
	var cx: = 236.0
	var cz: = -148.0
	var wall: = Tex.color_mat(Color(0.16, 0.18, 0.22), 0.85)
	var floor_mat: = Tex.color_mat(Color(0.11, 0.12, 0.14), 0.96)
	var gold: = Tex.color_mat(Color(0.88, 0.66, 0.18), 0.65)
	var red: = Tex.color_mat(Color(0.38, 0.07, 0.12), 0.8)
	var screen: = Tex.emissive_mat(Color(0.22, 0.44, 0.76), 0.75)
	w.box(Vector3(10, 0.06, 82), Vector3(180, 0.04, -48), w.m_asphalt, false)
	w.box(Vector3(56, 0.06, 10), Vector3(208, 0.04, -83), w.m_asphalt, false)
	w.roads.append(Rect2(175, -89, 10, 89))
	w.roads.append(Rect2(180, -88, 56, 10))
	w.box(Vector3(92, 0.22, 118), Vector3(cx, 0.02, cz), floor_mat)
	w.building_rects.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	w.interiors.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	for x in [x0, x1]:
		w.box(Vector3(0.6, 11.4, 118), Vector3(x, 5.7, cz), wall)
	# v0.22.8: arka duvarda sahne arkasına (VIP) açılan kapı: x 276–279.5
	w.box(Vector3(276.0 - x0, 11.4, 0.6), Vector3((x0 + 276.0) * 0.5, 5.7, z0), wall)
	w.box(Vector3(x1 - 279.5, 11.4, 0.6), Vector3((279.5 + x1) * 0.5, 5.7, z0), wall)
	w.box(Vector3(3.5, 8.2, 0.6), Vector3(277.75, 7.3, z0), wall)
	for side in [-1.0, 1.0]:
		var fx: float = x0 - 0.34 if side < 0 else x1 + 0.34
		w.box(Vector3(0.1, 1.0, 118), Vector3(fx, 9.5, cz), gold, false)
		for z in [-193.0, -164.0, -135.0, -106.0]:
			w.box(Vector3(0.12, 6.0, 3.0), Vector3(fx, 5.4, z), screen, false)
			w.box(Vector3(0.16, 6.4, 0.18), Vector3(fx, 5.4, z - 1.65), gold, false)
			w.box(Vector3(0.16, 6.4, 0.18), Vector3(fx, 5.4, z + 1.65), gold, false)
	w.label("DOĞU KONSER", Vector3(x1 + 0.48, 9.3, -145), 84, Color(1.0, 0.84, 0.46), PI * 0.5, 10)
	for side in [-1.0, 1.0]:
		w.box(Vector3(40, 11.4, 0.6), Vector3(cx + side * 26, 5.7, z1), wall)
		w.box(Vector3(8, 3.0, 0.2), Vector3(cx + side * 6, 9.9, z1 - 0.2), metal, false)
		w.box(Vector3(18, 0.35, 118), Vector3(cx + side * 37, 11.6, cz), metal, false)
		for z in [-197.0, -167.0, -137.0, -107.0]:
			w.box(Vector3(0.6, 11.4, 0.6), Vector3(cx + side * 43, 5.7, z), concrete)
			w.box(Vector3(0.2, 5.0, 0.08), Vector3(cx + side * 41.5, 6.0, z - 8), screen, false)

	w.box(Vector3(92, 0.35, 25), Vector3(cx, 11.65, -194.5), w.m_roof, false)
	w.box(Vector3(92, 0.35, 25), Vector3(cx, 11.65, -101.5), w.m_roof, false)
	for z in [-176.0, -156.0, -136.0, -116.0]:
		w.box(Vector3(92, 0.32, 0.45), Vector3(cx, 11.6, z), metal, false)
	for x in [208.0, 224.0, 240.0, 256.0, 272.0]:
		w.box(Vector3(0.35, 0.3, 69), Vector3(x, 11.6, -148), metal, false)
	w.box(Vector3(12, 0.16, 8), Vector3(cx, 0.16, -94), red, false)
	w.box(Vector3(24, 1.15, 0.3), Vector3(cx, 10.2, z1 - 0.8), dark, false)
	w.box(Vector3(24, 0.35, 4.0), Vector3(cx, 8.15, z1 + 1.7), gold, false)
	w.label("DOĞU KONSER SALONU", Vector3(cx, 10.2, z1 + 0.55), 82, Color(1.0, 0.84, 0.46), 0.0, 10)
	w.label("PERŞEMBE · PAZAR  18.00–23.00", Vector3(cx, 8.8, z1 + 0.55), 38, Color(0.95, 0.96, 1.0), 0.0, 6)

	for side in [-1.0, 1.0]:
		var poster_x: float = cx + side * 29.0
		w.box(Vector3(12.0, 7.0, 0.13), Vector3(poster_x, 5.0, z1 + 0.42), dark, false)
		w.box(Vector3(11.3, 6.3, 0.04), Vector3(poster_x, 5.0, z1 + 0.52), screen, false)
		w.label("BULVAR ORKESTRASI\nCANLI SAHNE", Vector3(poster_x, 5.0, z1 + 0.64), 62, Color(1, 0.91, 0.68), 0.0, 8)
		for x in [poster_x - 6.5, poster_x + 6.5]:
			w.box(Vector3(0.38, 8.8, 0.5), Vector3(x, 5.0, z1 + 0.55), gold, false)
	w.label("GİRİŞ · BİLET KONTROL", Vector3(cx, 7.3, z1 + 0.55), 44, Color.WHITE, 0.0, 6)

	var foyer: = Tex.color_mat(Color(0.28, 0.3, 0.34), 0.8)
	w.box(Vector3(58, 0.25, 21), Vector3(cx, 4.45, -99.5), foyer, false)
	w.box(Vector3(58, 0.06, 21), Vector3(cx, 0.16, -99.5), Tex.color_mat(Color(0.23, 0.25, 0.29), 0.9), false)
	for x in [211.0, 223.0, 249.0, 261.0]:
		w.box(Vector3(0.35, 4.2, 0.35), Vector3(x, 2.1, -109.5), gold, false)
	for seg in [[207.0, 224.0], [248.0, 265.0]]:
		w.box(Vector3(seg[1] - seg[0], 4.2, 0.24), Vector3((seg[0] + seg[1]) * 0.5, 2.1, -110), foyer)
	w.box(Vector3(24, 0.65, 0.3), Vector3(cx, 4.05, -110), gold, false)
	w.label("SALON · SAHNE", Vector3(cx, 4.05, -109.8), 53, Color(1, 0.91, 0.65), 0.0, 7)
	for x in [215.0, 236.0, 257.0]:
		w.box(Vector3(7.0, 0.06, 0.65), Vector3(x, 4.25, -97), w.bulb_mat, false)
		var foyer_light: = OmniLight3D.new()
		foyer_light.position = Vector3(x, 3.8, -98)
		foyer_light.omni_range = 16.0
		foyer_light.light_energy = 1.8
		foyer_light.light_color = Color(1.0, 0.88, 0.68)
		foyer_light.distance_fade_enabled = true
		foyer_light.distance_fade_begin = 60.0
		foyer_light.distance_fade_length = 12.0
		w.geo_root.add_child(foyer_light)

	for side in [-1.0, 1.0]:
		w.box(Vector3(5.0, 1.15, 1.2), Vector3(cx + side * 12, 0.58, -99), metal)
		w.box(Vector3(3.8, 0.07, 0.95), Vector3(cx + side * 12, 1.2, -99), gold, false)
		w.label("BİLET", Vector3(cx + side * 12, 2.3, -99.7), 31, Color.WHITE, PI, 5)
		for i in 3:
			w.box(Vector3(0.12, 1.0, 2.0), Vector3(cx + side * (3.0 + i * 1.5), 0.5, -101), metal, false)

	for gate_x in [232.5, 239.5]:
		for offset in [-1.3, 1.3]:
			w.box(Vector3(0.23, 2.65, 0.55), Vector3(gate_x + offset, 1.33, -103.6), metal)
			w.box(Vector3(0.09, 1.6, 0.06), Vector3(gate_x + offset, 1.35, -103.2), screen, false)
		w.box(Vector3(2.85, 0.26, 0.56), Vector3(gate_x, 2.73, -103.6), metal, false)
		w.box(Vector3(0.32, 0.16, 0.22), Vector3(gate_x, 2.58, -103.24), Tex.emissive_mat(Color(0.16, 0.9, 0.42), 1.2), false)
		w.box(Vector3(2.5, 0.03, 2.8), Vector3(gate_x, 0.17, -103.6), red, false)
	w.box(Vector3(3.4, 0.8, 1.2), Vector3(218, 0.52, -104), metal)
	w.box(Vector3(3.0, 0.08, 0.9), Vector3(218, 0.97, -104), dark, false)
	w.box(Vector3(0.6, 1.2, 0.55), Vector3(220.2, 0.72, -104), metal)
	w.box(Vector3(0.48, 0.4, 0.07), Vector3(220.2, 1.25, -103.69), screen, false)
	w.label("GÜVENLİK", Vector3(218, 2.3, -105.1), 35, Color(0.85, 0.92, 1), 0, 6)

	var tile: = Tex.pbr("tiles", Vector3(1.2, 1.2, 1.2), Tex.tiles(Color(0.88, 0.89, 0.86), Color(0.71, 0.75, 0.75)), 1.0)
	w.box(Vector3(14.0, 0.05, 26.0), Vector3(198, 0.15, -117), tile, false)
	w.box(Vector3(14.0, 0.18, 26.0), Vector3(198, 3.83, -117), concrete, false)
	for z in [-104.0, -117.0, -130.0]:
		w.box(Vector3(14.0, 3.7, 0.25), Vector3(198, 1.85, z), concrete)
	for seg in [[-104.0, -107.0], [-110.0, -120.0], [-123.0, -130.0]]:
		var zc: float = (seg[0] + seg[1]) * 0.5
		w.box(Vector3(0.25, 3.7, absf(seg[1] - seg[0])), Vector3(205, 1.85, zc), concrete)
	for i in 2:
		var room_z: = -110.5 - i * 13.0
		w.label("WC " + ("KADIN" if i == 0 else "ERKEK"), Vector3(205.22, 3.1, room_z), 30, Color(0.18, 0.3, 0.42), PI * 0.5, 5)
		for stall in 3:
			var sz: = room_z - 3.0 + stall * 2.9
			w.box(Vector3(4.2, 2.2, 0.12), Vector3(193.6, 1.1, sz + 1.25), metal)
			w.box(Vector3(1.0, 0.55, 0.9), Vector3(193.5, 0.42, sz), concrete)
			w.cylinder(0.34, 0.15, Vector3(193.5, 0.76, sz), tile, false)
		for sink_i in 2:
			var sink_z: = room_z - 2.0 + sink_i * 2.4
			w.box(Vector3(0.75, 0.25, 0.8), Vector3(202.5, 0.92, sink_z), tile)
			w.box(Vector3(0.08, 1.1, 1.0), Vector3(204.5, 1.8, sink_z), w.m_glass, false)
		var wc_light: = OmniLight3D.new()
		wc_light.position = Vector3(198, 3.2, room_z)
		wc_light.omni_range = 11.0
		wc_light.light_energy = 1.45
		wc_light.light_color = Color(0.85, 0.92, 1.0)
		wc_light.distance_fade_enabled = true
		wc_light.distance_fade_begin = 55.0
		wc_light.distance_fade_length = 10.0
		w.geo_root.add_child(wc_light)

	w.box(Vector3(14.0, 0.06, 28), Vector3(274, 0.16, -118), w.m_wood, false)
	w.box(Vector3(14.0, 0.18, 28), Vector3(274, 3.83, -118), dark, false)
	for z in [-104.0, -132.0]:
		w.box(Vector3(14.0, 3.7, 0.25), Vector3(274, 1.85, z), wall)
	for seg in [[-104.0, -113.0], [-117.0, -132.0]]:
		w.box(Vector3(0.25, 3.7, absf(seg[1] - seg[0])), Vector3(267, 1.85, (seg[0] + seg[1]) * 0.5), wall)
	w.box(Vector3(7.0, 0.03, 9.0), Vector3(275, 0.2, -122), red, false)
	for z in [-111.0, -125.0]:
		w.box(Vector3(4.8, 0.3, 1.3), Vector3(274, 0.34, z), dark)
		w.box(Vector3(4.4, 0.85, 0.4), Vector3(274, 0.62, z + 0.7), dark)
		for x in [272.4, 274.0, 275.6]:
			w.box(Vector3(1.25, 0.15, 1.1), Vector3(x, 0.565, z), Tex.color_mat(Color(0.62, 0.59, 0.55), 0.9), false)
		w.box(Vector3(4.6, 0.1, 0.11), Vector3(274, 1.0, z + 0.9), gold, false)
	w.box(Vector3(2.0, 0.55, 1.15), Vector3(274, 0.45, -118), gold)
	w.box(Vector3(4.2, 2.4, 0.12), Vector3(274, 2.1, -131.7), screen, false)
	w.label("BEKLEME SALONU", Vector3(274, 0.95, -131.2), 24, Color(1.0, 0.88, 0.58), 0.0, 6)
	w.box(Vector3(4.6, 0.18, 0.65), Vector3(274, 0.95, -131.3), gold, false)
	for x in [269.0, 279.0]:
		w.box(Vector3(0.12, 2.6, 0.12), Vector3(x, 1.7, -131.4), gold, false)
		w.box(Vector3(1.0, 0.12, 0.12), Vector3(x, 3.0, -131.4), gold, false)
	for x in [268.7, 279.3]:
		w.cylinder(0.45, 0.8, Vector3(x, 0.53, -127.5), Tex.color_mat(Color(0.43, 0.27, 0.18), 0.85), true)
		w.sphere(0.65, Vector3(x, 1.22, -127.5), Tex.color_mat(Color(0.13, 0.34, 0.2), 0.9))
	for z in [-108.0, -112.0, -116.0]:
		w.box(Vector3(0.55, 0.06, 1.5), Vector3(280.8, 1.1, z), gold, false)
		for x in [280.5, 281.1]:
			w.cylinder(0.12, 0.42, Vector3(x, 1.34, z), Tex.color_mat(Color(0.66, 0.23, 0.19), 0.35), false)
	w.box(Vector3(4.0, 0.08, 0.6), Vector3(274, 3.55, -117), w.bulb_mat, false)
	w.label("BEKLEME SALONU", Vector3(266.72, 3.1, -115), 30, Color(1, 0.83, 0.43), - PI * 0.5, 6)
	var vip_light: = OmniLight3D.new()
	vip_light.position = Vector3(274, 3.1, -118)
	vip_light.omni_range = 13.0
	vip_light.light_energy = 1.5
	vip_light.light_color = Color(1.0, 0.74, 0.44)
	vip_light.distance_fade_enabled = true
	vip_light.distance_fade_begin = 55.0
	vip_light.distance_fade_length = 10.0
	w.geo_root.add_child(vip_light)

	for side in [-1.0, 1.0]:
		var bx: float = cx + side * 36.0
		w.box(Vector3(8.0, 1.2, 16), Vector3(bx, 0.6, -139), metal)
		w.box(Vector3(8.4, 0.12, 16.4), Vector3(bx, 1.27, -139), gold, false)
		for i in 5:
			w.cylinder(0.35, 0.9, Vector3(bx - side * 5.2, 0.45, -145 + i * 3.0), red, true)
		w.label("BAR", Vector3(bx, 3.5, -148), 38, Color(1.0, 0.82, 0.28), PI, 6)

	w.box(Vector3(62, 1.45, 19), Vector3(cx, 0.75, -194), concrete)
	w.box(Vector3(62, 0.18, 0.5), Vector3(cx, 1.52, -184.5), gold, false)
	w.box(Vector3(58, 7.2, 0.18), Vector3(cx, 6.0, -205.8), screen, false)
	var stage_ink: = Tex.color_mat(Color(0.025, 0.032, 0.075), 0.8)
	var stage_pink: = Tex.emissive_mat(Color(0.72, 0.06, 0.34), 1.5)
	for side in [-1.0, 1.0]:
		w.box(Vector3(13.0, 6.7, 0.05), Vector3(cx + side * 20.8, 6.0, -205.63), stage_ink, false)
		for stripe in 3:
			w.box(Vector3(0.25, 6.4, 0.06), Vector3(cx + side * (15.0 + stripe * 2.6), 6.0, -205.57), stage_pink, false)
	w.box(Vector3(58.0, 0.35, 0.14), Vector3(cx, 9.7, -205.52), gold, false)
	w.box(Vector3(58.0, 0.28, 0.14), Vector3(cx, 2.3, -205.52), stage_pink, false)
	w.label("DOĞU KONSER", Vector3(cx, 6.6, -205.25), 132, Color(1.0, 0.95, 0.75), 0.0, 12)
	w.label("BULVAR ORKESTRASI · CANLI", Vector3(cx, 8.2, -205.25), 50, Color(1.0, 0.89, 0.7), 0.0, 8)
	for side in [-1.0, 1.0]:
		var sx: float = cx + side * 26.0
		w.box(Vector3(2.0, 8.3, 2.0), Vector3(sx, 5.55, -186.5), dark)
		for y in [3.3, 5.7, 8.0]:
			w.box(Vector3(2.3, 1.7, 0.2), Vector3(sx, y, -185.3), metal, false)
		w.box(Vector3(2.0, 4.5, 0.12), Vector3(cx + side * 30.0, 5.0, -205.4), screen, false)
	w.box(Vector3(66, 0.4, 0.4), Vector3(cx, 9.9, -183), metal, false)

	w.box(Vector3(66, 0.16, 0.16), Vector3(cx, 10.65, -183), metal, false)
	for tx in range(204, 269, 3):
		w.box(Vector3(0.13, 0.75, 0.13), Vector3(tx, 10.25, -183), metal, false)
		w.box(Vector3(0.65, 0.5, 0.8), Vector3(tx, 9.4, -183), dark, false)
		w.box(Vector3(0.44, 0.23, 0.03), Vector3(tx, 9.3, -182.58), screen, false)
	for sx in [218.0, 229.0, 243.0, 254.0]:
		w.box(Vector3(1.6, 0.65, 1.1), Vector3(sx, 1.9, -185.7), dark)
		for line in 5:
			w.box(Vector3(1.4, 0.035, 0.025), Vector3(sx, 1.65 + line * 0.12, -185.13), metal, false)

	for side in [-1.0, 1.0]:
		for fold in 12:
			w.cylinder(0.35, 8.8, Vector3(cx + side * (32.0 + fold * 0.45), 5.0, -203), red, false)
		for panel_z in [-175.0, -165.0, -155.0]:
			for slat in 7:
				w.box(Vector3(0.2, 5.8, 0.2), Vector3(cx + side * 44.5, 4.2, panel_z + slat * 0.6), w.m_wood, false)

	w.box(Vector3(5, 1.1, 2), Vector3(cx, 0.6, -120), dark)
	for mx in [234.4, 236.0, 237.6]:
		w.box(Vector3(1.1, 0.75, 0.12), Vector3(mx, 1.7, -120.6), metal, false)
		w.box(Vector3(0.95, 0.58, 0.03), Vector3(mx, 1.7, -120.51), screen, false)
	for knob in 18:
		w.cylinder(0.045, 0.08, Vector3(234 + knob * 0.23, 1.2, -119.5), gold, false)
	w.box(Vector3(24, 1.5, 0.12), Vector3(cx, 10.2, -88.7), dark, false)
	for x in [209.0, 226.0, 246.0, 263.0]:
		var lamp: = OmniLight3D.new()
		lamp.position = Vector3(x, 8.7, -184)
		lamp.omni_range = 28.0
		lamp.light_energy = 1.7
		lamp.light_color = Color(0.2, 0.5, 1.0) if int(x) % 2 == 0 else Color(1.0, 0.25, 0.48)
		lamp.distance_fade_enabled = true
		lamp.distance_fade_begin = 75.0
		lamp.distance_fade_length = 15.0
		lamp.add_to_group("concert_lights")
		w.geo_root.add_child(lamp)
	for z in [-166.0, -131.0, -105.0]:
		for x in [212.0, 236.0, 260.0]:
			var hall_light: = OmniLight3D.new()
			hall_light.position = Vector3(x, 8.2, z)
			hall_light.omni_range = 31.0
			hall_light.light_energy = 1.9
			hall_light.light_color = Color(0.9, 0.78, 0.64)
			hall_light.distance_fade_enabled = true
			hall_light.distance_fade_begin = 75.0
			hall_light.distance_fade_length = 15.0
			hall_light.add_to_group("concert_lights")
			w.geo_root.add_child(hall_light)
	for x in [cx - 17.0, cx + 17.0]:
		var entry_light: = OmniLight3D.new()
		entry_light.position = Vector3(x, 6.5, z1 + 1.3)
		entry_light.omni_range = 16.0
		entry_light.light_energy = 1.4
		entry_light.light_color = Color(1.0, 0.78, 0.4)
		entry_light.distance_fade_enabled = true
		entry_light.distance_fade_begin = 65.0
		entry_light.distance_fade_length = 15.0
		w.geo_root.add_child(entry_light)

	for x in [203.0, 216.0, 229.0, 243.0, 256.0, 269.0]:
		w.box(Vector3(11, 1.05, 0.18), Vector3(x, 0.55, -181.5), metal)
	for side in [-1.0, 1.0]:
		w.box(Vector3(0.18, 0.9, 54), Vector3(cx + side * 5, 0.48, -147), metal, false)
	w.points["konser_giris"] = Vector3(cx, 0, -97)
	w.points["konser_kontrol"] = Vector3(cx, 0, -103)
	w.points["konser_sef"] = Vector3(262, 0, -108)
	w.points["konser_vip"] = Vector3(274, 0, -116)
	w.points["konser_wc_kadin"] = Vector3(202, 0, -109)
	w.points["konser_wc_erkek"] = Vector3(202, 0, -122)
	w.points["konser_sahne"] = Vector3(cx, 1.6, -194)
	w.points["konser_seyirci"] = Vector3(cx, 0, -143)
	w.shop_labels["Doğu Konser Salonu"] = Vector3(cx, 0, -94)
	ConcertDecor.build(w, cx, x0, x1, z0, z1)

static func _build_auction(w, concrete: Material, metal: Material, wood: Material, paint: Material) -> void :
	var x0: = 111.0
	var x1: = 158.0
	var z0: = 20.0
	var z1: = 68.0
	var cx: = (x0 + x1) * 0.5
	var cz: = (z0 + z1) * 0.5
	var hall: = Tex.color_mat(Color(0.77, 0.72, 0.63), 0.8)
	var glass: = Tex.color_mat(Color(0.28, 0.47, 0.55, 0.42), 0.2, 0.75)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var trim: = Tex.color_mat(Color(0.2, 0.23, 0.27), 0.4)
	var carpet: = Tex.color_mat(Color(0.28, 0.045, 0.07), 0.92)
	var brass: = Tex.color_mat(Color(0.72, 0.5, 0.16), 0.3, 0.85)
	w.box(Vector3(x1 - x0, 0.12, z1 - z0), Vector3(cx, 0.06, cz), concrete, false)
	w.box(Vector3(5.0, 0.025, 31.0), Vector3(cx, 0.14, 37.5), carpet, false)
	for xx in [cx - 2.6, cx + 2.6]:
		w.box(Vector3(0.09, 0.03, 31.0), Vector3(xx, 0.17, 37.5), brass, false)
	for x in [x0, x1]:
		w.box(Vector3(0.6, 7.0, z1 - z0), Vector3(x, 3.5, cz), hall)
	w.box(Vector3(x1 - x0, 7.0, 0.6), Vector3(cx, 3.5, z1), hall)
	for seg in [[x0, cx - 3.5], [cx + 3.5, x1]]:
		var sw: float = seg[1] - seg[0]
		var sx: float = (seg[0] + seg[1]) * 0.5
		w.box(Vector3(sw, 1.25, 0.6), Vector3(sx, 0.625, z0), hall)
		w.box(Vector3(sw, 1.6, 0.6), Vector3(sx, 6.2, z0), hall)
		w.box(Vector3(sw - 1.0, 3.3, 0.07), Vector3(sx, 3.55, z0 - 0.32), glass, false)
		w.box(Vector3(sw, 0.16, 0.25), Vector3(sx, 1.25, z0 - 0.4), trim, false)
		w.box(Vector3(sw, 0.16, 0.25), Vector3(sx, 5.2, z0 - 0.4), trim, false)
		for px in [seg[0] + 0.5, seg[1] - 0.5]:
			w.box(Vector3(0.4, 5.6, 0.65), Vector3(px, 2.8, z0 - 0.45), trim, false)
	w.box(Vector3(7, 3.0, 0.6), Vector3(cx, 5.5, z0), hall)
	w.box(Vector3(x1 - x0 + 1, 0.5, z1 - z0 + 1), Vector3(cx, 7.25, cz), w.m_roof)
	for side in [-1.0, 1.0]:
		var wx: float = x0 + 0.7 if side < 0 else x1 - 0.7
		for k in 6:
			var wz: = 25.0 + k * 7.3
			w.box(Vector3(0.18, 5.5, 0.18), Vector3(wx, 3.0, wz), brass, false)
			w.box(Vector3(0.12, 0.16, 6.8), Vector3(wx, 5.75, wz + 2.8), brass, false)
			w.box(Vector3(0.16, 0.13, 0.7), Vector3(wx - side * 0.1, 4.8, wz + 3.0), brass, false)
	for zz in [29.0, 43.0, 57.0]:
		w.box(Vector3(11.0, 0.12, 0.12), Vector3(cx, 6.8, zz), brass, false)
		var chandelier: = OmniLight3D.new()
		chandelier.position = Vector3(cx, 5.8, zz)
		chandelier.omni_range = 19.0
		chandelier.light_energy = 2.2
		chandelier.light_color = Color(1.0, 0.87, 0.68)
		chandelier.shadow_enabled = false
		w.geo_root.add_child(chandelier)
		w.cylinder(0.48, 0.12, Vector3(cx, 6.0, zz), brass)
		for side in [-1.0, 1.0]:
			w.sphere(0.21, Vector3(cx + side * 3.4, 5.95, zz), Tex.emissive_mat(Color(1.0, 0.86, 0.56), 2.0))
	w.box(Vector3(10.0, 0.25, 5.0), Vector3(cx, 3.4, z0 - 2.5), trim, false)
	for px in [cx - 4.2, cx + 4.2]:
		w.box(Vector3(0.28, 3.3, 0.28), Vector3(px, 1.65, z0 - 4.2), metal, false)
	for x in [x0 + 0.5, x1 - 0.5]:
		w.box(Vector3(0.2, 0.2, z1 - z0), Vector3(x, 6.1, cz), trim, false)
	for z in [z0 + 0.5, z1 - 0.5]:
		w.box(Vector3(x1 - x0, 0.22, 0.3), Vector3(cx, 6.1, z), trim, false)
	w.box(Vector3(36, 0.25, 11), Vector3(cx, 0.16, 59), wood)
	w.box(Vector3(36, 4.2, 0.12), Vector3(cx, 3.1, z1 - 0.7), Tex.color_mat(Color(0.36, 0.08, 0.12), 0.9), false)
	w.box(Vector3(22.0, 0.16, 0.14), Vector3(cx, 5.15, z1 - 0.79), brass, false)
	w.label("MÜZAYEDE · SEÇKİN KOLEKSİYON", Vector3(cx, 4.25, z1 - 0.86), 88, Color(1, 0.86, 0.52), PI, 8)
	w.box(Vector3(2.0, 1.3, 1.0), Vector3(cx, 0.65, 56), wood)
	w.box(Vector3(0.6, 0.75, 0.35), Vector3(cx, 1.6, 56), metal, false)

	var gold: = Tex.color_mat(Color(0.75, 0.52, 0.13), 0.24, 0.95)
	var marble: = Tex.color_mat(Color(0.85, 0.84, 0.78), 0.2)
	var velvet: = Tex.color_mat(Color(0.19, 0.035, 0.06), 0.95)
	for side in [-1.0, 1.0]:
		var gx: float = cx + side * 18.0
		w.box(Vector3(4.5, 0.18, 30.0), Vector3(gx, 0.18, 43), marble, false)
		for k in 3:
			var gz: = 33.0 + k * 10.0
			w.box(Vector3(2.5, 0.95, 2.5), Vector3(gx, 0.58, gz), velvet)
			w.box(Vector3(2.65, 0.09, 2.65), Vector3(gx, 1.1, gz), gold, false)
			_build_auction_object(w, gx, gz, k + (0 if side < 0 else 3), gold, marble, metal)
			w.label(["OSMANLI SAATİ", "YAKUT YÜZÜK", "ALTIN KUPA", "NADİR VAZO", "İMZALI PLAK", "YAĞLI BOYA TABLO"][k + (0 if side < 0 else 3)], Vector3(gx, 1.35, gz - 1.38), 24, Color(1, 0.86, 0.48), PI, 2)
	for i in 2:
		var px: = cx + (-10.0 if i == 0 else 10.0)
		var pz: = 59.8
		w.box(Vector3(8.0, 0.22, 6.2), Vector3(px, 0.43, pz), trim, false)
		w.box(Vector3(8.1, 0.05, 6.3), Vector3(px, 0.57, pz), gold, false)
		_build_auction_car(w, "tofik" if i == 0 else "bavyera", Vector3(px, 0.37, pz), Color(0.67, 0.08, 0.07) if i == 0 else Color(0.09, 0.12, 0.19))
		w.label("TOFİK ŞAHAN · KLASİK" if i == 0 else "BWM F30 · SPOR", Vector3(px, 1.0, pz - 3.35), 28, Color(1, 0.86, 0.48), PI, 2)
	w.label("ÇARŞAMBA + CUMARTESİ  12.00–18.00", Vector3(cx, 4.7, z1 - 0.82), 46, Color(1, 0.86, 0.48), 0, 4)
	# v0.26: oturma düzeni yeniden: halının iki yanında 5 sıra × 4 koltuk (vitrinlerle çakışmaz), sahneye bakar
	var seats: Array = []
	var seat_frame: = Tex.color_mat(Color(0.12, 0.09, 0.06), 0.45)
	for row in 5:
		var sz: = 37.0 + row * 2.4
		for side in [-1.0, 1.0]:
			for col in 4:
				var sx: float = cx + side * (4.0 + col * 1.9)
				w.box(Vector3(1.0, 0.12, 0.9), Vector3(sx, 0.58, sz), velvet, false)
				w.box(Vector3(1.0, 0.85, 0.12), Vector3(sx, 0.98, sz - 0.42), velvet, false)
				w.box(Vector3(1.04, 0.06, 0.16), Vector3(sx, 1.42, sz - 0.42), gold, false)
				for s2 in [-1.0, 1.0]:
					w.box(Vector3(0.08, 0.46, 0.08), Vector3(sx + s2 * 0.44, 0.35, sz + 0.34), seat_frame, false)
					w.box(Vector3(0.08, 0.46, 0.08), Vector3(sx + s2 * 0.44, 0.35, sz - 0.38), seat_frame, false)
					w.box(Vector3(0.1, 0.06, 0.8), Vector3(sx + s2 * 0.52, 0.82, sz), wood, false)
				seats.append(Vector3(sx, 0.12, sz + 0.05))
		# sıra numarası (halı kenarında pirinç levha)
		w.label("%d" % (row + 1), Vector3(cx - 2.8, 0.2, sz), 30, Color(1, 0.85, 0.45), 0.0, 0).rotation.x = - PI * 0.5
	# ön sıradaki sol koltuk oyuncunun
	var pseat: Vector3 = seats[3]
	seats.erase(pseat)
	seats.insert(0, pseat)
	w.points["auction_seats"] = seats
	w.points["auction_join"] = Vector3(cx - 2.0, 0, 35.6)
	# sahnede döner kaide ve lot panosu
	var pcx: = cx + 3.6
	w.cylinder(0.62, 0.12, Vector3(pcx, 0.35, 57.5), gold)
	w.cylinder(0.5, 0.9, Vector3(pcx, 0.8, 57.5), marble)
	w.cylinder(0.62, 0.06, Vector3(pcx, 1.27, 57.5), gold)
	w.points["auction_pedestal"] = Vector3(pcx, 1.3, 57.5)
	w.box(Vector3(5.2, 2.2, 0.15), Vector3(cx - 7.5, 3.2, 64.2), Tex.color_mat(Color(0.05, 0.05, 0.06), 0.4), false)
	w.box(Vector3(5.4, 0.1, 0.2), Vector3(cx - 7.5, 4.35, 64.15), gold, false)
	w.label("LOT PANOSU", Vector3(cx - 7.5, 4.0, 64.1), 40, Color(1, 0.85, 0.45), PI, 4)
	w.label("Her tekliften sonra 10 saniye", Vector3(cx - 7.5, 3.3, 64.1), 30, Color(1, 1, 1), PI, 2)
	w.label("Çekiç düşerse lot satılır", Vector3(cx - 7.5, 2.75, 64.1), 30, Color(1, 1, 1), PI, 2)
	# çekiç ve ses bloğu kürsünün üstünde
	w.box(Vector3(0.3, 0.06, 0.3), Vector3(cx + 0.3, 1.33, 56), wood, false)
	w.cylinder(0.04, 0.22, Vector3(cx - 0.2, 1.34, 56), wood)
	w.box(Vector3(0.22, 0.1, 0.1), Vector3(cx - 0.2, 1.46, 56), darkwood_mat(), false)
	# perdeler ve sahne ışıkları
	for side in [-1.0, 1.0]:
		w.box(Vector3(2.2, 6.2, 0.2), Vector3(cx + side * 17.0, 3.4, 63.6), Tex.color_mat(Color(0.42, 0.05, 0.08), 0.95), false)
		w.box(Vector3(0.3, 0.3, 0.3), Vector3(cx + side * 6.0, 6.6, 53.0), Tex.color_mat(Color(0.1, 0.1, 0.1), 0.4), false)
	# girişte bugünün lotlarının ön izleme vitrinleri (eşyalar çalışma anında konur)
	var prev: Array = []
	for px in [cx - 11.0, cx - 7.0, cx + 7.0, cx + 11.0]:
		w.box(Vector3(1.2, 1.0, 1.2), Vector3(px, 0.62, 27.0), velvet)
		w.box(Vector3(1.3, 0.06, 1.3), Vector3(px, 1.15, 27.0), gold, false)
		var gl: = Tex.color_mat(Color(0.8, 0.9, 0.95, 0.18), 0.05, 0.2)
		gl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		w.box(Vector3(1.15, 1.1, 1.15), Vector3(px, 1.75, 27.0), gl, false)
		prev.append(Vector3(px, 1.18, 27.0))
	w.points["auction_preview"] = prev
	w.label("BUGÜNÜN LOTLARI", Vector3(cx - 9.0, 2.6, 26.4), 34, Color(1, 0.85, 0.45), PI, 4)
	w.label("BUGÜNÜN LOTLARI", Vector3(cx + 9.0, 2.6, 26.4), 34, Color(1, 0.85, 0.45), PI, 4)
	# saksı bitkileri ve kordon direkleri
	for pp in [Vector3(x0 + 1.4, 0, 22.0), Vector3(x1 - 1.4, 0, 22.0), Vector3(x0 + 1.4, 0, 66.5), Vector3(x1 - 1.4, 0, 66.5)]:
		w.cylinder(0.35, 0.6, pp + Vector3(0, 0.42, 0), Tex.color_mat(Color(0.75, 0.72, 0.65), 0.6))
		w.sphere(0.6, pp + Vector3(0, 1.2, 0), Tex.color_mat(Color(0.15, 0.4, 0.15), 0.9))
	for k in 6:
		var kz: = 36.0 + k * 2.0
		for side in [-1.0, 1.0]:
			w.cylinder(0.05, 0.9, Vector3(cx + side * 2.75, 0.6, kz), gold)
	w.box(Vector3(x1 - x0 - 1, 1.2, 0.2), Vector3(cx, 7.8, z0 - 0.4), metal, false)
	w.label("AÇIK ARTIRMA SALONU", Vector3(cx, 8.0, z0 - 0.55), 105, Color(1, 0.85, 0.34), PI, 22)
	w.label("MÜZAYEDE", Vector3(cx, 6.65, z0 - 0.55), 55, Color.WHITE, PI, 12)
	for lx in [cx - 12.0, cx, cx + 12.0]:
		var lamp: = OmniLight3D.new()
		lamp.position = Vector3(lx, 5.8, 45)
		lamp.omni_range = 16.0
		lamp.light_energy = 1.2
		lamp.light_color = Color(1.0, 0.91, 0.72)
		lamp.shadow_enabled = false
		w.geo_root.add_child(lamp)
	w.building_rects.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	w.interiors.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	w.points["acik_artirma"] = Vector3(cx, 0, z0 - 2)
	w.points["acik_artirma_salon"] = Vector3(cx, 0, 52)
	w.points["muzayede_mudur"] = Vector3(cx - 3.0, 0, 55.3)
	w.points["muzayede_yardimci"] = Vector3(cx + 5.0, 0, 25.5)
	w.shop_labels["Açık Artırma Salonu"] = w.points["acik_artirma"]

static func darkwood_mat() -> Material:
	return Tex.color_mat(Color(0.18, 0.1, 0.05), 0.45)

static func _build_auction_object(w, x: float, z: float, index: int, gold: Material, marble: Material, metal: Material) -> void :
	var p: = Vector3(x, 1.18, z)
	match index:
		0:
			w.box(Vector3(0.95, 0.12, 0.45), p + Vector3(0, 0, 0), gold, false)
			w.cylinder(0.38, 0.12, p + Vector3(0, 0.56, 0), gold)
			w.cylinder(0.3, 0.05, p + Vector3(0, 0.56, -0.07), marble)
			for a in 12:
				var angle: = TAU * a / 12.0
				w.sphere(0.025, p + Vector3(sin(angle) * 0.25, 0.56 + cos(angle) * 0.25, -0.11), metal)
			w.box(Vector3(0.025, 0.2, 0.025), p + Vector3(0, 0.63, -0.12), metal, false, -0.35)
		1:
			w.cylinder(0.42, 0.05, p + Vector3(0, 0.08, 0), marble)
			w.cylinder(0.15, 0.08, p + Vector3(0, 0.26, 0), gold)
			w.sphere(0.13, p + Vector3(0, 0.35, -0.04), Tex.color_mat(Color(0.6, 0.01, 0.06), 0.1, 0.2))
		2:
			w.cylinder(0.25, 0.08, p + Vector3(0, 0.05, 0), gold)
			w.cylinder(0.07, 0.31, p + Vector3(0, 0.24, 0), gold)
			w.cylinder(0.3, 0.43, p + Vector3(0, 0.52, 0), gold, false, 0.17)
			for side in [-1.0, 1.0]:
				w.sphere(0.15, p + Vector3(side * 0.32, 0.52, 0), gold)
		3:
			var ceramic: = Tex.color_mat(Color(0.15, 0.36, 0.58), 0.18)
			w.cylinder(0.24, 0.08, p + Vector3(0, 0.07, 0), ceramic)
			w.sphere(0.34, p + Vector3(0, 0.35, 0), ceramic)
			w.cylinder(0.14, 0.36, p + Vector3(0, 0.7, 0), ceramic, false, 0.18)
			w.cylinder(0.2, 0.05, p + Vector3(0, 0.9, 0), gold)
		4:
			var dark: = Tex.color_mat(Color(0.025, 0.025, 0.03), 0.22)
			w.box(Vector3(0.82, 0.82, 0.06), p + Vector3(0, 0.5, 0.1), marble, false)
			w.cylinder(0.35, 0.025, p + Vector3(0, 0.5, 0.05), dark)
			w.cylinder(0.07, 0.03, p + Vector3(0, 0.5, 0.02), gold)
		5:
			var art: = Tex.color_mat(Color(0.26, 0.42, 0.54), 0.75)
			w.box(Vector3(1.2, 0.9, 0.08), p + Vector3(0, 0.54, 0), gold, false)
			w.box(Vector3(1.02, 0.72, 0.01), p + Vector3(0, 0.54, -0.05), art, false)
			w.sphere(0.14, p + Vector3(0.22, 0.65, -0.07), gold)
			w.box(Vector3(0.8, 0.15, 0.02), p + Vector3(0, 0.3, -0.08), Tex.color_mat(Color(0.12, 0.3, 0.2), 0.9), false)

static func _build_auction_car(w, id: String, pos: Vector3, col: Color) -> void :
	var d: Dictionary = CarModels.def(id)
	var display: = Node3D.new()
	display.position = pos
	display.rotation.y = PI * 0.5
	w.geo_root.add_child(display)
	var body: = MeshInstance3D.new()
	body.mesh = CarModels.body_mesh(id)
	body.set_surface_override_material(0, CarModels.paint_mat(col))
	body.set_surface_override_material(6, CarModels.head_mat())
	body.set_surface_override_material(7, CarModels.tail_mat())
	body.position.y = 0.0   # v0.63.0: kaide üstünde havada durmasın (gövde ağı gc'yi zaten içerir)
	display.add_child(body)
	var wheel: = CarModels.wheel_mesh(id)
	var wx: float = float(d["W"]) * 0.5 - 0.15
	var zf: float = - float(d["L"]) * 0.5 + float(d["foh"])
	for sx in [-1.0, 1.0]:
		for zz in [zf, zf + float(d["wb"])]:
			var wm: = MeshInstance3D.new()
			wm.mesh = wheel
			wm.position = Vector3(sx * wx, float(d["wr"]), zz)
			wm.rotation.y = PI if sx < 0 else 0.0
			display.add_child(wm)
