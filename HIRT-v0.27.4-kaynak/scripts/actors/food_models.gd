extends RefCounted
class_name FoodModels
## v0.31.0: elde tutulan yiyecek, içecek ve ilaç modelleri (küçük, basit şekillerden).
## El yerel ekseni: -y parmaklara doğru, +z avuç içi.

static var _mats: Dictionary = {}

static func _m(c: Color, rough: float = 0.6, metal: float = 0.0) -> StandardMaterial3D:
	var k: = "%s_%.2f_%.2f" % [c.to_html(), rough, metal]
	if not _mats.has(k):
		var m: = StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = rough
		m.metallic = metal
		if c.a < 0.99:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mats[k] = m
	return _mats[k]

static func _add(root: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> void:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 40.0
	root.add_child(mi)

static func _cyl(r: float, h: float, top: float = -1.0, seg: int = 10) -> CylinderMesh:
	var c: = CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if top < 0.0 else top
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	return c

static func _box(s: Vector3) -> BoxMesh:
	var b: = BoxMesh.new()
	b.size = s
	return b

static func _sph(r: float, h: float = -1.0) -> SphereMesh:
	var sp: = SphereMesh.new()
	sp.radius = r
	sp.height = r * 2.0 if h < 0.0 else h
	sp.radial_segments = 10
	sp.rings = 5
	return sp

## yeme türü: "eat", "drink" ya da "bandage"
static func kind(id: String) -> String:
	if id in ["ayran", "bira", "raki", "viski", "kokteyl", "enerji", "agri_kesici", "oralet"]:
		return "drink"
	if id in ["bandaj", "ilk_yardim"]:
		return "bandage"
	return "eat"

static func duration(id: String) -> float:
	match kind(id):
		"drink": return 1.6
		"bandage": return 2.3
	return 2.0

static func build(id: String) -> Node3D:
	var n: = Node3D.new()
	# v0.67.0: nesne kıvrılan parmakların arasına, avuç tarafına oturur (eskiden parmakların önünde havada kalıyordu)
	n.position = Vector3(-0.034, -0.062, -0.004)
	if HandRig.available():
		n.position = Vector3(-0.048, -0.035, -0.004)   # v0.73.0: iskeletli elin kavrama merkezi (Blender'daki bardak/yiyecek konumu)
	match id:
		"simit":
			var t: = TorusMesh.new()
			t.inner_radius = 0.035
			t.outer_radius = 0.07
			t.rings = 12
			t.ring_segments = 6
			_add(n, t, Vector3(0, -0.03, 0), _m(Color(0.62, 0.38, 0.14), 0.8), Vector3(PI * 0.5, 0, 0))
		"ekmek":
			_add(n, _sph(0.05, 0.08), Vector3(0, -0.04, 0), _m(Color(0.8, 0.58, 0.28), 0.85), Vector3(0, 0, 0))
			n.get_child(0).scale = Vector3(1.0, 2.0, 0.9)
		"pogaca":
			_add(n, _sph(0.045, 0.06), Vector3(0, -0.01, 0.01), _m(Color(0.85, 0.62, 0.25), 0.8))
		"elma":
			_add(n, _sph(0.04), Vector3(0, -0.01, 0.01), _m(Color(0.8, 0.12, 0.1), 0.35))
			_add(n, _cyl(0.004, 0.02), Vector3(0, 0.035, 0.01), _m(Color(0.3, 0.2, 0.1)))
		"durum":
			_add(n, _cyl(0.032, 0.2), Vector3(0, -0.02, 0.01), _m(Color(0.9, 0.82, 0.62), 0.9))
			_add(n, _cyl(0.034, 0.1), Vector3(0, 0.03, 0.01), _m(Color(0.96, 0.96, 0.94), 0.7))
			_add(n, _cyl(0.028, 0.012), Vector3(0, -0.122, 0.01), _m(Color(0.5, 0.25, 0.12), 0.9))
		"ayran":
			_add(n, _cyl(0.03, 0.11, 0.036), Vector3(0, -0.01, 0.01), _m(Color(0.96, 0.96, 0.97), 0.5), Vector3(PI, 0, 0))
			_add(n, _cyl(0.037, 0.006), Vector3(0, -0.067, 0.01), _m(Color(0.15, 0.4, 0.8), 0.4, 0.6))
		"enerji":
			_add(n, _cyl(0.028, 0.13), Vector3(0, -0.02, 0.01), _m(Color(0.1, 0.25, 0.75), 0.25, 0.8))
			_add(n, _cyl(0.029, 0.03), Vector3(0, -0.02, 0.01), _m(Color(0.85, 0.85, 0.2), 0.3, 0.6))
		"bira":
			_add(n, _cyl(0.03, 0.14), Vector3(0, 0.0, 0.01), _m(Color(0.35, 0.18, 0.05), 0.15, 0.1))
			_add(n, _cyl(0.03, 0.05, 0.012), Vector3(0, -0.095, 0.01), _m(Color(0.35, 0.18, 0.05), 0.15, 0.1), Vector3(PI, 0, 0))
			_add(n, _cyl(0.013, 0.05), Vector3(0, -0.14, 0.01), _m(Color(0.35, 0.18, 0.05), 0.15, 0.1))
			_add(n, _cyl(0.031, 0.05), Vector3(0, 0.0, 0.01), _m(Color(0.9, 0.8, 0.3), 0.6))
		"raki", "viski", "kokteyl":
			var liq: Color = {"raki": Color(0.95, 0.96, 0.97, 0.85), "viski": Color(0.75, 0.45, 0.12, 0.85), "kokteyl": Color(0.95, 0.4, 0.5, 0.85)}[id]
			var tall: = 0.12 if id != "viski" else 0.08
			_add(n, _cyl(0.028, tall), Vector3(0, -0.01, 0.01), _m(Color(0.85, 0.92, 0.95, 0.3), 0.05))
			_add(n, _cyl(0.025, tall * 0.65), Vector3(0, -0.01 + tall * 0.15, 0.01), _m(liq, 0.1))
		"oralet":
			# v0.50.0: ince belli çay bardağında sıcak oralet — portakal renkli içecek, altın yaldızlı ağız, altında küçük tabak yok (elde gezdiriliyor)
			var gl: = _m(Color(0.92, 0.96, 0.98, 0.28), 0.04)
			var liq: = _m(Color(0.98, 0.48, 0.06, 0.92), 0.12)
			var gold: = _m(Color(0.9, 0.72, 0.3), 0.25, 0.8)
			_add(n, _cyl(0.024, 0.006, 0.026, 14), Vector3(0, -0.058, 0.012), gl)                 # dip
			_add(n, _cyl(0.025, 0.042, 0.0175, 14), Vector3(0, -0.034, 0.012), gl)               # alt hazne (aşağı genişler)
			_add(n, _cyl(0.0175, 0.05, 0.029, 14), Vector3(0, 0.012, 0.012), gl)                 # bel → ağız
			_add(n, _cyl(0.022, 0.038, 0.0155, 14), Vector3(0, -0.035, 0.012), liq)
			_add(n, _cyl(0.0155, 0.04, 0.026, 14), Vector3(0, 0.004, 0.012), liq)
			_add(n, _cyl(0.0295, 0.004, 0.0295, 14), Vector3(0, 0.036, 0.012), gold)            # yaldızlı ağız
			_add(n, _cyl(0.0185, 0.003, 0.0185, 14), Vector3(0, -0.013, 0.012), gold)           # bel halkası
		"agri_kesici":
			_add(n, _box(Vector3(0.05, 0.075, 0.02)), Vector3(0, -0.01, 0.01), _m(Color(0.96, 0.96, 0.96), 0.6))
			_add(n, _box(Vector3(0.052, 0.02, 0.022)), Vector3(0, -0.02, 0.01), _m(Color(0.2, 0.5, 0.85), 0.6))
		"bandaj":
			_add(n, _cyl(0.032, 0.06), Vector3(0, -0.01, 0.01), _m(Color(0.95, 0.94, 0.9), 0.95), Vector3(0, 0, PI * 0.5))
		"ilk_yardim":
			_add(n, _box(Vector3(0.15, 0.11, 0.05)), Vector3(0, -0.06, 0.0), _m(Color(0.82, 0.1, 0.1), 0.5))
			_add(n, _box(Vector3(0.06, 0.018, 0.052)), Vector3(0, -0.06, 0.0), _m(Color(0.97, 0.97, 0.97), 0.5))
			_add(n, _box(Vector3(0.018, 0.06, 0.052)), Vector3(0, -0.06, 0.0), _m(Color(0.97, 0.97, 0.97), 0.5))
		_:
			# v0.78.0: Blender'da modellenen yiyecekler (köfte ekmek, börekler, dilim pasta, poğaçalar)
			var fm: ArrayMesh = ShopInteriors.food_mesh(id)
			if fm != null:
				var mi: = MeshInstance3D.new()
				mi.mesh = fm
				mi.scale = Vector3.ONE * (0.55 if id == "kofte_ekmek" else 0.8)
				mi.rotation = Vector3(PI * 0.5, 0, 0)
				mi.position = Vector3(0, -0.03, 0.03)
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				n.add_child(mi)
			else:
				_add(n, _box(Vector3(0.06, 0.06, 0.04)), Vector3(0, -0.01, 0.01), _m(Color(0.8, 0.7, 0.5)))
	return n
