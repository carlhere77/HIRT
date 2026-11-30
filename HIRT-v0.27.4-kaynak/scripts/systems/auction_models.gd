class_name AuctionModels
extends RefCounted
## v0.26: Müzayede eşyalarının 3B modelleri (sahnede ve vitrinlerde çalışma anında kurulur).
## Her model yerden ~0 yüksekliğinden başlar, yaklaşık 1 m'lik bir kutuya sığar.

static var _m: Dictionary = {}

static func mat(key: String) -> StandardMaterial3D:
	if _m.has(key):
		return _m[key]
	var m: StandardMaterial3D
	match key:
		"gold": m = Tex.color_mat(Color(0.78, 0.56, 0.16), 0.22, 0.95)
		"silver": m = Tex.color_mat(Color(0.82, 0.83, 0.86), 0.18, 0.95)
		"bronze": m = Tex.color_mat(Color(0.48, 0.3, 0.14), 0.35, 0.85)
		"brass": m = Tex.color_mat(Color(0.7, 0.52, 0.2), 0.3, 0.85)
		"wood": m = Tex.color_mat(Color(0.36, 0.2, 0.1), 0.55)
		"darkwood": m = Tex.color_mat(Color(0.18, 0.1, 0.05), 0.45)
		"marble": m = Tex.color_mat(Color(0.88, 0.87, 0.82), 0.2)
		"black": m = Tex.color_mat(Color(0.03, 0.03, 0.035), 0.3)
		"ivory": m = Tex.color_mat(Color(0.93, 0.9, 0.8), 0.35)
		"ruby": m = Tex.color_mat(Color(0.65, 0.02, 0.08), 0.08, 0.2)
		"emerald": m = Tex.color_mat(Color(0.05, 0.5, 0.25), 0.08, 0.2)
		"amber": m = Tex.color_mat(Color(0.85, 0.45, 0.05, 0.9), 0.15)
		"ceramic": m = Tex.color_mat(Color(0.12, 0.33, 0.6), 0.15)
		"white": m = Tex.color_mat(Color(0.95, 0.95, 0.93), 0.3)
		"red": m = Tex.color_mat(Color(0.55, 0.06, 0.06), 0.8)
		"steel": m = Tex.color_mat(Color(0.7, 0.72, 0.75), 0.2, 0.9)
		"leather": m = Tex.color_mat(Color(0.3, 0.16, 0.08), 0.7)
		"glass": m = Tex.color_mat(Color(0.75, 0.85, 0.9, 0.35), 0.05, 0.3)
		"canvas": m = Tex.color_mat(Color(0.28, 0.45, 0.58), 0.8)
		"carpet": m = Tex.color_mat(Color(0.55, 0.1, 0.12), 0.95)
		"carpet2": m = Tex.color_mat(Color(0.1, 0.18, 0.4), 0.95)
		_: m = Tex.color_mat(Color(0.5, 0.5, 0.5), 0.5)
	_m[key] = m
	return m

static func _box(p: Node3D, size: Vector3, pos: Vector3, m: String, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat(m)
	p.add_child(mi)
	return mi

static func _cyl(p: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, m: String, rot: Vector3 = Vector3.ZERO, seg: int = 24) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = seg
	mi.mesh = cm
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat(m)
	p.add_child(mi)
	return mi

static func _sph(p: Node3D, r: float, pos: Vector3, m: String, scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var sm: = SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	mi.mesh = sm
	mi.position = pos
	mi.scale = scale
	mi.material_override = mat(m)
	p.add_child(mi)
	return mi

static func _torus(p: Node3D, inner: float, outer: float, pos: Vector3, m: String, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var tm: = TorusMesh.new()
	tm.inner_radius = inner
	tm.outer_radius = outer
	mi.mesh = tm
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat(m)
	p.add_child(mi)
	return mi

static func build(id: String) -> Node3D:
	var n: = Node3D.new()
	n.name = "Lot_" + id
	match id:
		"auction_clock":
			_box(n, Vector3(0.7, 0.08, 0.35), Vector3(0, 0.04, 0), "gold")
			_box(n, Vector3(0.5, 0.6, 0.28), Vector3(0, 0.38, 0), "darkwood")
			_cyl(n, 0.2, 0.2, 0.04, Vector3(0, 0.45, 0.15), "gold", Vector3(PI / 2, 0, 0))
			_cyl(n, 0.17, 0.17, 0.02, Vector3(0, 0.45, 0.17), "white", Vector3(PI / 2, 0, 0))
			for a in 12:
				var ang: = TAU * a / 12.0
				_sph(n, 0.012, Vector3(sin(ang) * 0.14, 0.45 + cos(ang) * 0.14, 0.185), "black")
			_box(n, Vector3(0.015, 0.12, 0.01), Vector3(0, 0.49, 0.19), "black")
			_box(n, Vector3(0.09, 0.012, 0.01), Vector3(0.04, 0.45, 0.19), "black")
			_sph(n, 0.07, Vector3(0, 0.74, 0), "gold")
			for sx in [-1.0, 1.0]:
				_sph(n, 0.04, Vector3(sx * 0.22, 0.7, 0), "gold")
		"auction_ruby":
			_cyl(n, 0.2, 0.24, 0.12, Vector3(0, 0.06, 0), "black")
			_cyl(n, 0.12, 0.14, 0.05, Vector3(0, 0.145, 0), "red")
			_torus(n, 0.06, 0.08, Vector3(0, 0.25, 0), "gold", Vector3(PI / 2, 0, 0))
			_sph(n, 0.05, Vector3(0, 0.34, 0), "ruby", Vector3(1, 0.8, 1))
		"auction_cup":
			_cyl(n, 0.16, 0.2, 0.06, Vector3(0, 0.03, 0), "gold")
			_cyl(n, 0.04, 0.06, 0.28, Vector3(0, 0.2, 0), "gold")
			_cyl(n, 0.24, 0.1, 0.36, Vector3(0, 0.52, 0), "gold")
			for sx in [-1.0, 1.0]:
				_torus(n, 0.06, 0.09, Vector3(sx * 0.27, 0.55, 0), "gold", Vector3(0, 0, PI / 2))
		"auction_vase":
			_cyl(n, 0.12, 0.16, 0.08, Vector3(0, 0.04, 0), "ceramic")
			_sph(n, 0.26, Vector3(0, 0.34, 0), "ceramic", Vector3(1, 1.1, 1))
			_cyl(n, 0.09, 0.12, 0.3, Vector3(0, 0.7, 0), "ceramic")
			_cyl(n, 0.14, 0.1, 0.05, Vector3(0, 0.86, 0), "gold")
			_torus(n, 0.25, 0.27, Vector3(0, 0.38, 0), "gold")
		"auction_record":
			_box(n, Vector3(0.62, 0.62, 0.03), Vector3(0, 0.33, -0.05), "red")
			_cyl(n, 0.29, 0.29, 0.01, Vector3(0, 0.33, 0.0), "black", Vector3(PI / 2, 0, 0))
			_cyl(n, 0.09, 0.09, 0.012, Vector3(0, 0.33, 0.006), "gold", Vector3(PI / 2, 0, 0))
			_box(n, Vector3(0.5, 0.06, 0.25), Vector3(0, 0.03, 0), "darkwood")
		"auction_painting":
			_box(n, Vector3(0.95, 0.75, 0.06), Vector3(0, 0.55, 0), "gold")
			_box(n, Vector3(0.82, 0.62, 0.01), Vector3(0, 0.55, 0.035), "canvas")
			_sph(n, 0.1, Vector3(0.2, 0.68, 0.04), "gold", Vector3(1, 1, 0.1))
			_box(n, Vector3(0.82, 0.18, 0.012), Vector3(0, 0.33, 0.04), "emerald")
			_box(n, Vector3(0.6, 0.06, 0.4), Vector3(0, 0.03, 0.1), "darkwood")
			_box(n, Vector3(0.05, 0.6, 0.05), Vector3(0, 0.3, -0.12), "darkwood", Vector3(-0.3, 0, 0))
		"auction_gramofon":
			_box(n, Vector3(0.45, 0.2, 0.45), Vector3(0, 0.1, 0), "wood")
			_cyl(n, 0.19, 0.19, 0.015, Vector3(0, 0.21, 0), "black")
			_cyl(n, 0.015, 0.015, 0.35, Vector3(0.14, 0.38, -0.1), "brass")
			_cyl(n, 0.32, 0.03, 0.45, Vector3(0.05, 0.62, 0.05), "brass", Vector3(-0.9, 0, 0.3))
		"auction_kilic":
			_box(n, Vector3(0.9, 0.06, 0.3), Vector3(0, 0.03, 0), "darkwood")
			_box(n, Vector3(0.05, 0.2, 0.05), Vector3(-0.3, 0.13, 0), "darkwood")
			_box(n, Vector3(0.05, 0.2, 0.05), Vector3(0.3, 0.13, 0), "darkwood")
			_box(n, Vector3(0.75, 0.035, 0.012), Vector3(0.1, 0.25, 0), "steel", Vector3(0, 0, 0.06))
			_box(n, Vector3(0.03, 0.12, 0.05), Vector3(-0.29, 0.24, 0), "gold")
			_cyl(n, 0.018, 0.022, 0.16, Vector3(-0.38, 0.235, 0), "ivory", Vector3(0, 0, PI / 2 + 0.06))
		"auction_semaver":
			_cyl(n, 0.12, 0.16, 0.08, Vector3(0, 0.04, 0), "silver")
			_cyl(n, 0.18, 0.2, 0.42, Vector3(0, 0.29, 0), "silver")
			_sph(n, 0.18, Vector3(0, 0.5, 0), "silver", Vector3(1, 0.5, 1))
			_cyl(n, 0.07, 0.09, 0.08, Vector3(0, 0.6, 0), "silver")
			_cyl(n, 0.08, 0.05, 0.16, Vector3(0, 0.72, 0), "white")
			_cyl(n, 0.015, 0.015, 0.12, Vector3(0.22, 0.2, 0), "brass", Vector3(0, 0, PI / 2))
			for sx in [-1.0, 1.0]:
				_torus(n, 0.04, 0.055, Vector3(sx * 0.21, 0.42, 0), "black", Vector3(0, 0, PI / 2))
		"auction_hali":
			_cyl(n, 0.13, 0.13, 0.9, Vector3(0, 0.13, 0), "carpet", Vector3(0, 0, PI / 2))
			_box(n, Vector3(0.9, 0.012, 0.7), Vector3(0, 0.006, 0.42), "carpet")
			_box(n, Vector3(0.7, 0.014, 0.5), Vector3(0, 0.008, 0.42), "carpet2")
			_box(n, Vector3(0.3, 0.016, 0.2), Vector3(0, 0.01, 0.42), "gold")
		"auction_heykel":
			_box(n, Vector3(0.5, 0.12, 0.3), Vector3(0, 0.06, 0), "marble")
			_sph(n, 0.17, Vector3(0, 0.42, 0), "bronze", Vector3(1.6, 0.9, 0.8))
			for lx in [-0.18, 0.18]:
				for lz in [-0.06, 0.06]:
					_cyl(n, 0.025, 0.02, 0.25, Vector3(lx, 0.24, lz), "bronze")
			_cyl(n, 0.06, 0.08, 0.22, Vector3(0.25, 0.58, 0), "bronze", Vector3(0, 0, -0.6))
			_sph(n, 0.07, Vector3(0.33, 0.68, 0), "bronze", Vector3(1.5, 0.8, 0.8))
			_box(n, Vector3(0.18, 0.04, 0.03), Vector3(-0.3, 0.45, 0), "bronze", Vector3(0, 0, 0.7))
		"auction_daktilo":
			_box(n, Vector3(0.5, 0.12, 0.38), Vector3(0, 0.06, 0), "black")
			_box(n, Vector3(0.46, 0.16, 0.18), Vector3(0, 0.18, -0.08), "black", Vector3(0.5, 0, 0))
			_cyl(n, 0.04, 0.04, 0.5, Vector3(0, 0.3, -0.14), "black", Vector3(0, 0, PI / 2))
			_box(n, Vector3(0.34, 0.25, 0.005), Vector3(0, 0.42, -0.16), "white", Vector3(-0.2, 0, 0))
			for r in 3:
				for k in 9:
					_cyl(n, 0.013, 0.013, 0.02, Vector3(-0.16 + k * 0.04, 0.13 + r * 0.02, 0.07 + r * 0.04), "white")
		"auction_kamera":
			_cyl(n, 0.02, 0.02, 0.4, Vector3(0, 0.2, 0), "black")
			_box(n, Vector3(0.26, 0.2, 0.36), Vector3(0, 0.5, 0), "black")
			_cyl(n, 0.05, 0.06, 0.15, Vector3(0, 0.5, 0.25), "steel", Vector3(PI / 2, 0, 0))
			for zz in [-0.1, 0.12]:
				_cyl(n, 0.11, 0.11, 0.03, Vector3(0, 0.72, zz), "black", Vector3(0, 0, PI / 2))
		"auction_satranc":
			_box(n, Vector3(0.6, 0.05, 0.6), Vector3(0, 0.025, 0), "darkwood")
			for i in 8:
				for j in 8:
					if (i + j) % 2 == 0:
						_box(n, Vector3(0.065, 0.006, 0.065), Vector3(-0.2275 + i * 0.065, 0.053, -0.2275 + j * 0.065), "ivory")
			for k in 8:
				_cyl(n, 0.015, 0.02, 0.06, Vector3(-0.2275 + k * 0.065, 0.085, -0.1625), "ivory")
				_cyl(n, 0.015, 0.02, 0.06, Vector3(-0.2275 + k * 0.065, 0.085, 0.1625), "black")
			_cyl(n, 0.018, 0.025, 0.12, Vector3(0.0325, 0.115, -0.2275), "ivory")
			_cyl(n, 0.018, 0.025, 0.12, Vector3(0.0325, 0.115, 0.2275), "black")
		"auction_pusula":
			_box(n, Vector3(0.36, 0.14, 0.36), Vector3(0, 0.07, 0), "wood")
			_cyl(n, 0.14, 0.14, 0.02, Vector3(0, 0.15, 0), "brass")
			_cyl(n, 0.12, 0.12, 0.005, Vector3(0, 0.162, 0), "white")
			_box(n, Vector3(0.02, 0.004, 0.2), Vector3(0, 0.167, 0), "ruby", Vector3(0, 0.4, 0))
			_cyl(n, 0.13, 0.13, 0.01, Vector3(0, 0.168, 0), "glass")
		"auction_tespih":
			_cyl(n, 0.2, 0.22, 0.05, Vector3(0, 0.025, 0), "red")
			for k in 33:
				var ang: = TAU * k / 33.0
				_sph(n, 0.022, Vector3(cos(ang) * 0.15, 0.07, sin(ang) * 0.1), "amber")
			_cyl(n, 0.018, 0.022, 0.07, Vector3(0, 0.07, 0.15), "amber", Vector3(PI / 2, 0, 0))
		"auction_mucevher":
			_box(n, Vector3(0.4, 0.18, 0.28), Vector3(0, 0.09, 0), "leather")
			_box(n, Vector3(0.4, 0.2, 0.02), Vector3(0, 0.27, -0.14), "leather", Vector3(-0.4, 0, 0))
			_box(n, Vector3(0.36, 0.02, 0.24), Vector3(0, 0.181, 0), "red")
			_torus(n, 0.07, 0.08, Vector3(0, 0.2, 0), "gold")
			for k in 5:
				_sph(n, 0.022, Vector3(-0.08 + k * 0.04, 0.2, 0.06), ["emerald", "ruby", "white", "ruby", "emerald"][k])
		"auction_fener":
			_cyl(n, 0.1, 0.13, 0.05, Vector3(0, 0.025, 0), "brass")
			_cyl(n, 0.11, 0.11, 0.32, Vector3(0, 0.22, 0), "glass")
			_cyl(n, 0.03, 0.03, 0.18, Vector3(0, 0.18, 0), "amber")
			_cyl(n, 0.04, 0.13, 0.1, Vector3(0, 0.43, 0), "brass")
			_torus(n, 0.05, 0.065, Vector3(0, 0.52, 0), "brass", Vector3(PI / 2, 0, 0))
			for k in 4:
				var ang: = TAU * k / 4.0
				_cyl(n, 0.008, 0.008, 0.32, Vector3(cos(ang) * 0.11, 0.22, sin(ang) * 0.11), "brass")
		_:
			_box(n, Vector3(0.4, 0.4, 0.4), Vector3(0, 0.2, 0), "gold")
	# v0.81.0: ince ayrıntılı (yüksek çözünürlüklü küre/simit) eşyalar uzaktan çizilmez
	for c in n.find_children("*", "MeshInstance3D", true, false):
		(c as MeshInstance3D).visibility_range_end = 35.0
	return n
