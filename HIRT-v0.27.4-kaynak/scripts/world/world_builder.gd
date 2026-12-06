class_name WorldBuilder
extends RefCounted
const EastExpansion = preload("res://scripts/world/expansion_builder.gd")



const MAP_HALF: = 100.0
const MAIN_HALF: = 7.0
const SIDE_HALF: = 4.0
const WALK: = 2.5
const CHUNK: = 100.0

const Z_ROADS: = [-250.0, -200.0, -150.0, -100.0, -50.0, 0.0, 50.0]
const MAIN_Z: = [0.0, -200.0]
const X_ROADS: = [-70.0, 0.0, 70.0]
const MAP_Z0: = -300.0
const MAP_Z1: = 100.0

static func road_hw(z: float) -> float:
	return MAIN_HALF if MAIN_Z.has(z) else SIDE_HALF

var root: Node3D
var geo_root: Node3D
var rng: = RandomNumberGenerator.new()


var roads: Array = []
var park_rect: = Rect2()
var building_rects: Array = []
var walkin_rects: Array = []   # v0.42.2: içine girilen binalar (çeteler içeride doğabilir)
var sidewalk_loops: Array = []
var points: Dictionary = {}
## v0.62.0: televizyon ekranları (YouTube) — {c: ekran merkezi, n: baktığı yön, size: Vector2, ad, off}
var tv_spots: Array = []
var parking_spots: Array = []
var graph: = AStar3D.new()
var patrol_route: Array = []
var safe_zones: Array = []
var night_lights: Array = []
var bulb_mat: StandardMaterial3D
var window_glow_mat: StandardMaterial3D
var shop_labels: Dictionary = {}
var street_shops: Array = []   # v0.26: apartman altı dükkânlar [{title, pos}]
var doors: Array = []
var shops: Dictionary = {}
var interiors: Array = []
var seats: Array = []
var hangouts: Array = []
var walls_front: Array = []
var light_mats: Dictionary = {}
var fire_lights: Array = []
var ped_chains: Array = []
var gate_node: Node3D
var hole_node: Node3D
var hole_open: = false
var gate_body: StaticBody3D
var gate_open: = false
var _light_t: = 0.0
const SHOP_HOURS: = {"bakkal": [8.0, 22.0], "berber": [8.0, 22.0], "cay": [8.0, 22.0], "giyim": [8.0, 22.0], "carsi_firin": [8.0, 22.0]}   # v0.60.1: esnaf 08–22

var _batches: Dictionary = {}
var _box_cache: Dictionary = {}
var _static_body: StaticBody3D


var m_asphalt: StandardMaterial3D
var m_pave: StandardMaterial3D
var m_grass: StandardMaterial3D
var m_curb: StandardMaterial3D
var m_line: StandardMaterial3D
var m_roof: StandardMaterial3D
var m_facades: Array = []
var m_plaster: Array = []
var m_band: StandardMaterial3D
var m_stone: StandardMaterial3D
var m_pipe: StandardMaterial3D
var m_door: StandardMaterial3D
var m_metal: StandardMaterial3D
var m_wood: StandardMaterial3D
var m_glass: StandardMaterial3D
var m_concrete: StandardMaterial3D

func _init(p_root: Node3D) -> void :
	root = p_root
	rng.seed = 20261018
	geo_root = Node3D.new()
	geo_root.name = "Mahalle"
	root.add_child(geo_root)
	_static_body = StaticBody3D.new()
	_static_body.name = "Carpismalar"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	geo_root.add_child(_static_body)
	_make_materials()

func _make_materials() -> void :
	m_asphalt = Tex.pbr("asphalt", Vector3(8, 8, 8), Tex.asphalt(), 1.0)
	m_pave = Tex.pbr("pavement", Vector3(2.4, 2.4, 2.4), Tex.pavement(), 1.0)
	m_grass = Tex.pbr("grass", Vector3(5, 5, 5), Tex.grass(), 1.0)
	m_curb = Tex.pbr("concrete", Vector3(1.5, 1.5, 1.5), null, 1.0)
	m_curb.albedo_color = Color(0.95, 0.95, 0.93)
	m_line = Tex.color_mat(Color(0.92, 0.92, 0.88), 0.7)
	m_roof = Tex.pbr("roof", Vector3(4, 4, 4), null, 1.0)
	m_door = Tex.color_mat(Color(0.3, 0.2, 0.13), 0.6)
	m_metal = Tex.color_mat(Color(0.35, 0.36, 0.38), 0.4, 0.7)
	m_wood = Tex.pbr("parquet", Vector3(1.5, 1.5, 1.5), null, 1.0)
	m_glass = Tex.color_mat(Color(0.55, 0.7, 0.8, 0.35), 0.05)
	m_concrete = Tex.pbr("concrete", Vector3(3, 3, 3), null, 1.0)
	m_concrete.albedo_color = Color(0.92, 0.92, 0.9)
	m_band = Tex.pbr("concrete", Vector3(3, 3, 3), null, 1.0, 0.5).duplicate()
	m_band.albedo_color = Color(1.0, 0.98, 0.94)
	m_stone = Tex.pbr("briket", Vector3(1.6, 1.6, 1.6), null, 1.0).duplicate()
	m_stone.albedo_color = Color(0.82, 0.8, 0.76)
	m_pipe = Tex.color_mat(Color(0.62, 0.6, 0.57), 0.5, 0.3)
	for i in 6:
		var fm: = Tex.pbr("facade%d" % i, Vector3(8, 6, 8), null, 1.0)
		if fm.albedo_texture == null:
			var walls: = [Color(0.88, 0.82, 0.68), Color(0.85, 0.66, 0.55), Color(0.78, 0.78, 0.76), 
				Color(0.73, 0.45, 0.33), Color(0.9, 0.86, 0.78), Color(0.62, 0.7, 0.72)]
			fm = Tex.world_mat(Tex.facade(walls[i], i), Vector3(4, 3, 4), 0.92)
		m_facades.append(fm)
		var pm: = Tex.pbr("plaster%d" % i, Vector3(4, 4, 4), null, 1.0)
		m_plaster.append(pm if pm.albedo_texture != null else fm)
	bulb_mat = Tex.emissive_mat(Color(1.0, 0.85, 0.55), 0.2, true)
	window_glow_mat = Tex.emissive_mat(Color(1.0, 0.8, 0.5), 0.0, true)


func set_night_windows(energy: float) -> void :
	Bldg.set_night(energy)
	for fm in m_facades:
		if fm.emission_enabled:
			fm.emission_energy_multiplier = energy


func _chunk_key(p: Vector3) -> String:
	return "%d_%d" % [floori(p.x / CHUNK), floori(p.z / CHUNK)]



func _ckey(p: Vector3, cls: String) -> String:
	if cls == "d":
		return "s%d_%d" % [floori(p.x / 25.0), floori(p.z / 25.0)]
	return _chunk_key(p)




func _batch(mesh: Mesh, xform: Transform3D, mat: Material) -> void :
	var ab: = mesh.get_aabb()
	var sz: = (xform.basis * ab.size).abs()
	var cls: = "n"
	if sz.y < 0.15:
		cls = "f"
	elif maxf(sz.x, maxf(sz.y, sz.z)) < 0.7:
		cls = "d"


	if cls == "n":
		_hlod_note(ab, xform, _mat_col(mat))
	if mat.has_meta("vce") and not Engine.has_meta("zfight_audit"):
		var em: StandardMaterial3D = mat
		var ekey: = "vce@%s" % _chunk_key(xform.origin)
		if not _vc_batches.has(ekey):
			_vc_batches[ekey] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "i": PackedInt32Array(), 
				"u2": PackedVector2Array(), "cls": "f", "emit": true}
		_vc_append(_vc_batches[ekey], mesh, xform, em.albedo_color, Vector2(em.emission_energy_multiplier, 0.0))
		return
	if mat.has_meta("vc") and not Engine.has_meta("zfight_audit"):
		var sm: StandardMaterial3D = mat
		var vkey: = "vc@%s%s" % [_ckey(xform.origin, cls), cls]
		if not _vc_batches.has(vkey):
			_vc_batches[vkey] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "i": PackedInt32Array(), 
				"u2": PackedVector2Array(), "cls": cls}
		_vc_append(_vc_batches[vkey], mesh, xform, sm.albedo_color, Vector2(sm.roughness, sm.metallic))
		return
	var key: = str(mat.get_instance_id()) + "@" + _ckey(xform.origin, cls) + cls
	if not _batches.has(key):
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_batches[key] = {"st": st, "mat": mat, "cls": cls}
	_batches[key]["st"].append_from(mesh, 0, xform)

var _vc_batches: Dictionary = {}
var _vc_mats: Dictionary = {}
static var _arr_cache: Dictionary = {}

func _vc_append(b: Dictionary, mesh: Mesh, xform: Transform3D, col: Color, rm: Vector2) -> void :
	var arr = _arr_cache.get(mesh)
	if arr == null:
		arr = mesh.surface_get_arrays(0)
		_arr_cache[mesh] = arr
	var sv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var sn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var si = arr[Mesh.ARRAY_INDEX]
	var v: PackedVector3Array = b["v"]
	var n: PackedVector3Array = b["n"]
	var c: PackedColorArray = b["c"]
	var ix: PackedInt32Array = b["i"]
	var u2: PackedVector2Array = b["u2"]
	var base: = v.size()
	var nb: = xform.basis.inverse().transposed()
	var cnt: = sv.size()
	v.resize(base + cnt)
	n.resize(base + cnt)
	c.resize(base + cnt)
	u2.resize(base + cnt)
	for k in cnt:
		v[base + k] = xform * sv[k]
		n[base + k] = (nb * sn[k]).normalized()
		c[base + k] = col
		u2[base + k] = rm
	if si != null and (si as PackedInt32Array).size() > 0:
		var pi: PackedInt32Array = si
		var ib: = ix.size()
		ix.resize(ib + pi.size())
		for k in pi.size():
			ix[ib + k] = pi[k] + base
	else:
		var ib2: = ix.size()
		ix.resize(ib2 + cnt)
		for k in cnt:
			ix[ib2 + k] = base + k
	b["v"] = v
	b["n"] = n
	b["c"] = c
	b["i"] = ix
	b["u2"] = u2

static var _vce_shader_mat: ShaderMaterial
func _vce_mat() -> ShaderMaterial:
	if _vce_shader_mat == null:
		_vce_shader_mat = ShaderMaterial.new()
		_vce_shader_mat.shader = load("res://shaders/vertex_emit.gdshader")
	return _vce_shader_mat

static var _vc_shader_mat: ShaderMaterial
func _vc_mat() -> ShaderMaterial:
	if _vc_shader_mat == null:
		_vc_shader_mat = ShaderMaterial.new()
		_vc_shader_mat.shader = load("res://shaders/vertex_pbr.gdshader")
	return _vc_shader_mat




func prop(mesh: ArrayMesh, xform: Transform3D, collide: Vector3 = Vector3.ZERO, collide_off: Vector3 = Vector3.ZERO) -> void :
	if _flip:
		xform = Transform3D(Basis(Vector3.UP, PI) * xform.basis, fp(xform.origin))
	var ab: = xform * mesh.get_aabb()
	var cls: = "n"
	if ab.size.y < 0.15:
		cls = "f"
	elif maxf(ab.size.x, maxf(ab.size.y, ab.size.z)) < 0.7:
		cls = "d"
	if cls == "n" and mesh.get_surface_count() > 0:
		var m0: Material = mesh.surface_get_material(0)
		var pc: Color = _arr_avg_col(_surf_arrays(mesh, 0)) if m0 == Kit.vc_material() else _mat_col(m0)
		_hlod_note(mesh.get_aabb(), xform, pc)
	for si in mesh.get_surface_count():
		var mat: Material = mesh.surface_get_material(si)
		if mat == Kit.vc_material() or mat == Kit.emit_material():
			var emit: = mat == Kit.emit_material()
			var key: = ("vce@%s" if emit else "vc@%s%s") % ([_ckey(xform.origin, cls)] if emit else [_ckey(xform.origin, cls), cls])
			if not _vc_batches.has(key):
				_vc_batches[key] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "i": PackedInt32Array(), 
					"u2": PackedVector2Array(), "cls": "f" if emit else cls, "emit": emit}
			_vc_append_arr(_vc_batches[key], _surf_arrays(mesh, si), xform)
		else:
			var bkey: = str(mat.get_instance_id()) + "@" + _ckey(xform.origin, cls) + cls
			if not _batches.has(bkey):
				var st: = SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				_batches[bkey] = {"st": st, "mat": mat, "cls": cls}
			_batches[bkey]["st"].append_from(mesh, si, xform)
	if collide != Vector3.ZERO:
		var cs: = CollisionShape3D.new()
		var sh: = BoxShape3D.new()
		sh.size = collide
		cs.shape = sh
		cs.transform = Transform3D(xform.basis.orthonormalized(), xform * collide_off)
		_static_body.add_child(cs)

static var _surf_cache: Dictionary = {}
func _surf_arrays(mesh: Mesh, si: int) -> Array:
	var k: = "%d_%d" % [mesh.get_instance_id(), si]
	if not _surf_cache.has(k):
		_surf_cache[k] = mesh.surface_get_arrays(si)
	return _surf_cache[k]

func _vc_append_arr(b: Dictionary, arr: Array, xform: Transform3D) -> void :
	var sv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var sn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var sc: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var su: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2]
	var si: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var v: PackedVector3Array = b["v"]
	var n: PackedVector3Array = b["n"]
	var c: PackedColorArray = b["c"]
	var u2: PackedVector2Array = b["u2"]
	var ix: PackedInt32Array = b["i"]
	var base: = v.size()
	var nb: = xform.basis.inverse().transposed()
	var cnt: = sv.size()
	v.resize(base + cnt);n.resize(base + cnt)
	for k in cnt:
		v[base + k] = xform * sv[k]
		n[base + k] = (nb * sn[k]).normalized()
	c.append_array(sc)
	u2.append_array(su)
	var ib: = ix.size()
	ix.resize(ib + si.size())
	for k in si.size():
		ix[ib + k] = si[k] + base
	b["v"] = v;b["n"] = n;b["c"] = c;b["u2"] = u2;b["i"] = ix


var _inst: Dictionary = {}
func inst(key: String, mesh: Mesh, xform: Transform3D, vis_end: float = 0.0, shadow: bool = true, col: Color = Color.WHITE, chunk: float = 50.0, vis_begin: float = 0.0, custom: Variant = null) -> void :
	if _flip:
		xform = Transform3D(Basis(Vector3.UP, PI) * xform.basis, fp(xform.origin))
	var ck: = "%s@%d_%d" % [key, floori(xform.origin.x / chunk), floori(xform.origin.z / chunk)]
	if not _inst.has(ck):
		_inst[ck] = {"mesh": mesh, "x": [], "c": [], "u": [], "vis": vis_end, "shadow": shadow, "vb": vis_begin}
	_inst[ck]["x"].append(xform)
	_inst[ck]["c"].append(col)
	_inst[ck]["u"].append(custom)

func _finalize_inst() -> void :
	for ck in _inst:
		var d: Dictionary = _inst[ck]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		var us: Array = d["u"]
		var has_custom: bool = us.any( func(u): return u != null)
		mm.use_custom_data = has_custom
		mm.mesh = d["mesh"]
		var xs: Array = d["x"]
		mm.instance_count = xs.size()
		for i in xs.size():
			mm.set_instance_transform(i, xs[i])
			mm.set_instance_color(i, d["c"][i])
			if has_custom:
				mm.set_instance_custom_data(i, us[i] if us[i] != null else Color.WHITE)
		var mi: = MultiMeshInstance3D.new()
		mi.multimesh = mm
		var cab: = AABB((xs[0] as Transform3D).origin, Vector3.ZERO)
		for x in xs:
			cab = cab.expand((x as Transform3D).origin)
		mi.set_meta("c", cab)
		if float(d["vis"]) > 0.0:
			mi.visibility_range_end = d["vis"]
			mi.visibility_range_end_margin = 8.0
			mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		if float(d["vb"]) > 0.0:
			mi.visibility_range_begin = d["vb"]
			mi.visibility_range_begin_margin = 6.0
			mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		if not d["shadow"]:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		geo_root.add_child(mi)
	_inst.clear()

func _box_mesh(size: Vector3) -> BoxMesh:
	var k: = "%.2f_%.2f_%.2f" % [size.x, size.y, size.z]
	if not _box_cache.has(k):
		var b: = BoxMesh.new()
		b.size = size
		_box_cache[k] = b
	return _box_cache[k]

var debug_boxes: Array = []



var _flip: = false
var _flip_c: = Vector2.ZERO
func begin_flip(pivot: Vector2) -> void :
	_flip = true
	_flip_c = pivot
func end_flip() -> void :
	_flip = false
func fp(v: Vector3) -> Vector3:
	return Vector3(2.0 * _flip_c.x - v.x, v.y, 2.0 * _flip_c.y - v.z) if _flip else v
func fyaw(y: float) -> float:
	return y + PI if _flip else y
func frect(r: Rect2) -> Rect2:
	if not _flip:
		return r
	var a: = fp(Vector3(r.position.x, 0, r.position.y))
	var b: = fp(Vector3(r.end.x, 0, r.end.y))
	return Rect2(minf(a.x, b.x), minf(a.z, b.z), absf(a.x - b.x), absf(a.z - b.z))

func box(size: Vector3, center: Vector3, mat: Material, collide: bool = true, yaw: float = 0.0) -> void :
	center = fp(center)
	var xf: = Transform3D(Basis(Vector3.UP, yaw), center)
	if Engine.has_meta("zfight_audit"):
		debug_boxes.append([size.x, size.y, size.z, center.x, center.y, center.z, yaw, mat.get_instance_id(), (mat as BaseMaterial3D).albedo_color.to_html() if mat is BaseMaterial3D else ""])
	_batch(_box_mesh(size), xf, mat)
	_occ_note(size, xf, mat)
	if collide:
		var cs: = CollisionShape3D.new()
		var sh: = BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		cs.transform = xf
		_static_body.add_child(cs)

func cylinder(radius: float, height: float, center: Vector3, mat: Material, collide: bool = false, top_r: float = -1.0) -> void :
	var c: = CylinderMesh.new()
	c.top_radius = radius if top_r < 0 else top_r
	c.bottom_radius = radius
	c.height = height
	c.radial_segments = 10
	c.rings = 1
	center = fp(center)
	_batch(c, Transform3D(Basis.IDENTITY, center), mat)
	if collide:
		var cs: = CollisionShape3D.new()
		var sh: = CylinderShape3D.new()
		sh.radius = radius
		sh.height = height
		cs.shape = sh
		cs.position = center
		_static_body.add_child(cs)

func sphere(radius: float, center: Vector3, mat: Material) -> void :
	var s: = SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.radial_segments = 10
	s.rings = 6
	center = fp(center)
	_batch(s, Transform3D(Basis.IDENTITY, center), mat)

var grass_mmi: MultiMeshInstance3D



## v0.59.1: demir sürgülü kapı — açılınca sağdaki duvarın önüne kayar
var _gate_tw: Tween
func set_gate_open(open: bool, instant: bool = false) -> void :
	gate_open = open
	if gate_node == null:
		return
	var bx: float = float(gate_node.get_meta("base_x", gate_node.position.x))
	var tx: = bx + (12.2 if open else 0.0)
	if _gate_tw != null and _gate_tw.is_valid():
		_gate_tw.kill()
	if instant or not gate_node.is_inside_tree():
		gate_node.position.x = tx
	elif absf(gate_node.position.x - tx) > 0.01:
		_gate_tw = gate_node.create_tween()
		_gate_tw.tween_property(gate_node, "position:x", tx, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		Sfx.play_at("skid", gate_node.global_position + Vector3(6, 1, 0), gate_node.get_parent(), -12.0, 0.35)
	for c in gate_body.get_children():
		if c is CollisionShape3D:
			c.set_deferred("disabled", open)

func gate_moving() -> bool:
	return _gate_tw != null and _gate_tw.is_valid() and _gate_tw.is_running()

## v0.59.1: duvardaki delik (çöp konteynerlerinin arkası) — yalnız defter görevinde açık
func set_hole_open(open: bool) -> void:
	if hole_node == null or hole_open == open:
		return
	hole_open = open
	hole_node.visible = not open
	for c in hole_node.find_children("*", "CollisionShape3D", true, false):
		(c as CollisionShape3D).set_deferred("disabled", open)

func in_district(p: Vector3) -> bool:
	return DistrictBuilder.RECT.has_point(Vector2(p.x, p.z))

func set_detail_quality(q: int) -> void :
	if grass_mmi:
		grass_mmi.visible = q >= 1
		grass_mmi.visibility_range_end = [0.0, 28.0, 40.0, 55.0][clampi(q, 0, 3)]
	if grass_mmi2:
		grass_mmi2.visible = q >= 1
		grass_mmi2.visibility_range_end = [0.0, 28.0, 40.0, 55.0][clampi(q, 0, 3)]



## v0.29.0: ağaç çizim mesafesi görüş ayarına bağlı (düşük 120 / orta 165 / yüksek 230 m)
func tree_range() -> float:
	return [120.0, 165.0, 230.0][clampi(int(Settings.get_v("view_distance")), 0, 2)]

func tree(p: Vector3, sc: float, species: String = "") -> void :
	var was: = _flip
	p = fp(p)
	_flip = false
	_tree_impl(p, sc, species)
	_flip = was

func _tree_impl(p: Vector3, sc: float, species: String = "") -> void :

	var sp: = species if species != "" else Flora.pick_species(rng)
	var v: = rng.randi() % 3
	var mesh: = Flora.tree(sp, v)
	var b: = Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * sc)
	inst("tree_%s_%d" % [sp, v], mesh, Transform3D(b, p), tree_range(), true, Color.WHITE, 100.0)

	var cs: = CollisionShape3D.new()
	var sh: = CylinderShape3D.new()
	sh.radius = 0.26 * sc
	sh.height = 3.0
	cs.shape = sh
	cs.position = p + Vector3(0, 1.5, 0)
	_static_body.add_child(cs)


func flower_bed(c: Vector3, w: float, d: float, kind: String = "") -> void :
	c = fp(c)
	var kinds: = ["lale", "papatya", "sardunya", "gul"]
	var nx: = maxi(1, int(round(w)))
	var nz: = maxi(1, int(round(d)))
	var bm: = Tex.color_mat(Color(0.72, 0.7, 0.66), 0.9)
	var was: = _flip
	_flip = false
	for sgn in [-1.0, 1.0]:
		box(Vector3(nx + 0.24, 0.16, 0.12), c + Vector3(0, 0.08, sgn * (nz * 0.5 + 0.06)), bm, false)
		box(Vector3(0.12, 0.16, nz), c + Vector3(sgn * (nx * 0.5 + 0.06), 0.08, 0), bm, false)
	for i in nx:
		for j in nz:
			var kd: String = kind if kind != "" else kinds[rng.randi() % kinds.size()]
			var v: = rng.randi() % 4
			var pos: = c + Vector3( - nx * 0.5 + 0.5 + i, 0.0, - nz * 0.5 + 0.5 + j)
			inst("fbed_%s_%d" % [kd, v], Flora.flower_bed(kd, v), Transform3D(Basis(Vector3.UP, (rng.randi() % 4) * PI * 0.5), pos), 60.0, false, Color.WHITE, 50.0)
	_flip = was


func pot(p: Vector3, scale: float = 1.0) -> void :
	var v: = rng.randi() % 3
	inst("pot_%d" % v, Flora.pot(v), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * scale), p), 70.0, false)


func bush(p: Vector3, sc: float = 1.0) -> void :
	p = fp(p)
	var v: = rng.randi() % 3
	inst("tree_cali_%d" % v, Flora.tree("cali", v), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.8, 1.1), sc)), p), 140.0, true, Color.WHITE, 100.0)


func _grass_clumps(r: Rect2, c: Vector2) -> void :

	var meshes: = [Flora.grass_tuft(false), Flora.grass_tuft(true)]
	for f in 2:
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[f]
		var pts: Array = []
		for i in (3600 if f == 0 else 800):
			var p: = Vector3(rng.randf_range(r.position.x + 0.3, r.end.x - 0.3), 0.06, rng.randf_range(r.position.y + 0.3, r.end.y - 0.3))
			if absf(p.x - c.x) < 1.6 or absf(p.z - c.y) < 1.6 or Vector2(p.x, p.z).distance_to(c) < 3.6:
				continue
			pts.append(p)
		mm.instance_count = pts.size()
		for i in pts.size():
			var s: = rng.randf_range(0.7, 1.3)
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.3), s)), pts[i]))
		var mmi: = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 45.0
		mmi.visibility_range_end_margin = 8.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		geo_root.add_child(mmi)
		if f == 0:
			grass_mmi = mmi
		else:
			grass_mmi2 = mmi
var grass_mmi2: MultiMeshInstance3D
var _graffiti_mat: StandardMaterial3D



func graffiti_piece(gi: int, c: Vector3, yaw: float, max_w: float) -> MeshInstance3D:
	if _graffiti_mat == null:
		_graffiti_mat = StandardMaterial3D.new()
		_graffiti_mat.albedo_texture = load("res://assets/tex/graffiti_a.png")
		_graffiti_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_graffiti_mat.roughness = 0.85
		_graffiti_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		_graffiti_mat.render_priority = 1
	var row: Array = GraffitiAtlas.ROWS[gi]
	var asp: float = row[5]
	var h: = minf(1.1, max_w / asp)
	var w: = h * asp
	var u0: float = row[1]
	var u1: float = row[2]
	var v0: float = row[3]
	var v1: float = row[4]
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3(0, 0, 1))
	var q: = [[Vector3( - w * 0.5, - h * 0.5, 0), Vector2(u0, v1)], [Vector3(w * 0.5, - h * 0.5, 0), Vector2(u1, v1)], 
		[Vector3(w * 0.5, h * 0.5, 0), Vector2(u1, v0)], [Vector3( - w * 0.5, h * 0.5, 0), Vector2(u0, v0)]]
	for k in [0, 2, 1, 0, 3, 2]:
		st.set_uv(q[k][1])
		st.add_vertex(q[k][0])
	var mi: = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _graffiti_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 80.0
	mi.visibility_range_end_margin = 6.0
	c = fp(c)
	yaw = fyaw(yaw)
	mi.position = c
	mi.rotation.y = yaw
	geo_root.add_child(mi)
	return mi

func label(text: String, pos: Vector3, size: int, color: Color, yaw: float = 0.0, outline: int = 8) -> Label3D:
	pos = fp(pos)
	yaw = fyaw(yaw)
	var l: = Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.01
	l.modulate = color
	l.outline_size = outline
	l.outline_modulate = Color(0, 0, 0, 0.8)


	l.position = pos + Basis(Vector3.UP, yaw).z * 0.012
	l.rotation.y = yaw
	l.double_sided = false
	l.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	l.alpha_scissor_threshold = 0.35
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

	l.visibility_range_end = 45.0 if size <= 34 else (90.0 if size <= 80 else 180.0)
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.visibility_range_end_margin = 6.0
	geo_root.add_child(l)
	return l

func finalize() -> void :
	for key in _batches:
		var b: Dictionary = _batches[key]
		var mesh: ArrayMesh = b["st"].commit()
		if mesh.get_surface_count() == 0:
			continue
		mesh.surface_set_material(0, b["mat"])
		var mi: = MeshInstance3D.new()
		mi.mesh = mesh
		match b["cls"]:
			"n":
				_hlod_detail(mi)
			"f":
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			"d":
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 60.0
				mi.visibility_range_end_margin = 8.0
		geo_root.add_child(mi)
	_batches.clear()
	for key in _vc_batches:
		var vb: Dictionary = _vc_batches[key]
		if (vb["v"] as PackedVector3Array).is_empty():
			continue
		var arrays: = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vb["v"]
		arrays[Mesh.ARRAY_NORMAL] = vb["n"]
		arrays[Mesh.ARRAY_COLOR] = vb["c"]
		arrays[Mesh.ARRAY_TEX_UV2] = vb["u2"]
		arrays[Mesh.ARRAY_INDEX] = vb["i"]
		var am: = ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		am.surface_set_material(0, _vce_mat() if vb.get("emit", false) else _vc_mat())
		var mi2: = MeshInstance3D.new()
		mi2.mesh = am
		match vb["cls"]:
			"n":
				if not vb.get("emit", false):
					_hlod_detail(mi2)
			"f":
				mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			"d":
				mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi2.visibility_range_end = 60.0
				mi2.visibility_range_end_margin = 8.0
		geo_root.add_child(mi2)
	_vc_batches.clear()
	_arr_cache.clear()
	_surf_cache.clear()
	_finalize_inst()
	_finalize_hlod()
	_finalize_occ()


## v0.29.0: dünya parça parça kurulur; her parçadan sonra yükleme ekranı güncellenir (pencere donmaz, çubuk akıcı ilerler)
func build_async(step: Callable) -> void:
	var stages: Array = [
		["_st_roads", "Yollar ve kaldırımlar"], ["_st_shops", "Çarşı dükkânları ve ev"], ["_st_blocks", "Apartmanlar"],
		["_st_street", "Sokak eşyaları"], ["_st_east", "Doğu yakası"], ["_st_west", "Bulvar ve batı mahallesi"],
		["_st_houses", "Evler ve villalar"], ["_st_station", "Emniyet müdürlüğü"], ["_st_places", "Hastane ve Hırtiye'nin evi"],
		["_st_sanayi", "Sanayi sitesi"], ["_st_details", "Detaylar ve trafik ışıkları"], ["_st_district", "Yokuşbaşı"],
		["_st_yeni", "Sahilkent"], ["_st_interiors", "Dükkân içleri"], ["finalize", "Modeller birleştiriliyor"]]
	for i in stages.size():
		call(str(stages[i][0]))
		if step.is_valid():
			await step.call(float(i + 1) / stages.size(), "Mahalle kuruluyor: " + str(stages[i][1]))

func _st_roads() -> void:
	_build_ground_and_roads()
	_build_graph()
func _st_shops() -> void:
	_build_shops()
	_build_home()
	InteriorBuilder.build_station_exterior(self)
func _st_blocks() -> void:
	_build_park()
	_build_blocks()
func _st_street() -> void:
	_build_street_furniture()
	_build_boundary()
func _st_east() -> void:
	EastExpansion.build(self)
func _st_west() -> void:
	load("res://scripts/world/west_district.gd").build(self)
func _st_houses() -> void:
	InteriorBuilder.build_home(self)
	HouseBuilder.build_all(self)
	VillaBuilder.build_all(self)
func _st_station() -> void:
	InteriorBuilder.build_station_interior(self)
	StationFloors.build_all(self)   # v0.44.0: 4 katlı emniyet
	InteriorBuilder.build_kose(self)
func _st_places() -> void:
	PlacesBuilder.build_hospital_exterior(self)
	PlacesBuilder.build_hospital_interior(self)
	PlacesBuilder.build_hirtiye_exterior(self)
	PlacesBuilder.build_hirtiye_interior(self)
func _st_sanayi() -> void:
	PlacesBuilder.build_sanayi_kose(self)
	SanayiBuilder.build(self)
	points["bedri"] = points["hurdaci"] + Vector3(0, 0, -0.2)
	PlacesBuilder.bedri_kit(self)
func _st_details() -> void:
	_build_details()
	_build_traffic_lights()
func _st_district() -> void:
	DistrictBuilder.build(self)
	PlacesBuilder.build_district_shops(self)
func _st_yeni() -> void:
	if DemoGate.no_sahilkent():
		return   # v0.94.1: demo sürümünde Sahilkent, deniz ve lunapark kurulmaz
	YeniBolge.build(self)   # v0.83.0: haritanın alanını ikiye katlayan imar alanı (x 570–1190)
	Sea.build(self)         # v0.84.0: Bağlantı Yolu'nun iki yanı ve bölgenin çevresi deniz
	LunaparkBuilder.build(self)   # v0.91.0: Sahilkent sahil lunaparkı (güney rıhtımından denize uzanan iskele)
func _st_interiors() -> void:
	load("res://scripts/world/shop_interiors.gd").build(self)

func build() -> void :
	_build_ground_and_roads()
	_build_graph()
	_build_shops()
	_build_home()
	InteriorBuilder.build_station_exterior(self)
	_build_park()
	_build_blocks()
	_build_street_furniture()
	_build_boundary()
	EastExpansion.build(self)
	load("res://scripts/world/west_district.gd").build(self)
	InteriorBuilder.build_home(self)
	HouseBuilder.build_all(self)
	VillaBuilder.build_all(self)
	InteriorBuilder.build_station_interior(self)
	StationFloors.build_all(self)   # v0.44.0: 4 katlı emniyet
	InteriorBuilder.build_kose(self)
	PlacesBuilder.build_hospital_exterior(self)
	PlacesBuilder.build_hospital_interior(self)
	PlacesBuilder.build_hirtiye_exterior(self)
	PlacesBuilder.build_hirtiye_interior(self)
	# v0.23.2: Bedri hurdacıya taşındı; ocaktaki eski köşesi artık ofis
	PlacesBuilder.build_sanayi_kose(self)
	SanayiBuilder.build(self)

	points["bedri"] = points["hurdaci"] + Vector3(0, 0, -0.2)
	PlacesBuilder.bedri_kit(self)
	_build_details()
	_build_traffic_lights()
	DistrictBuilder.build(self)
	PlacesBuilder.build_district_shops(self)
	if not DemoGate.no_sahilkent():
		YeniBolge.build(self)
		Sea.build(self)
		LunaparkBuilder.build(self)
	load("res://scripts/world/shop_interiors.gd").build(self)   # v0.27.1
	finalize()


func _blocks() -> Array:
	var xs: = [[-100.0, -70.0 - SIDE_HALF], [-70.0 + SIDE_HALF, - SIDE_HALF], [SIDE_HALF, 70.0 - SIDE_HALF], [70.0 + SIDE_HALF, 100.0]]
	var zs: = []
	var edges: Array = [MAP_Z0] + Z_ROADS + [MAP_Z1]
	for k in edges.size() - 1:
		var a: float = edges[k] + (road_hw(edges[k]) if k > 0 else 0.0)
		var b: float = edges[k + 1] - (road_hw(edges[k + 1]) if k + 1 < edges.size() - 1 else 0.0)
		zs.append([a, b])
	var out: = []
	for i in xs.size():
		for j in zs.size():
			out.append({"i": i, "j": j, "rect": Rect2(xs[i][0], zs[j][0], xs[i][1] - xs[i][0], zs[j][1] - zs[j][0])})
	return out

## v0.44.1: zeminde açık bırakılan dikdörtgenler (yeraltı rampası)
const GROUND_HOLES: = [Rect2(77.05, 9.5, 6.8, 19.8), Rect2(200.0, -520.0, 120.0, 271.0)]   # v0.84.0: Bağlantı Yolu'nun güneyi deniz
## v0.86.0: yalnız görsel zeminde açılan boşluk — genişleme bölgesinin kendi zemini (x 100–400) şehir zeminiyle
## 2 cm arayla üst üste biniyordu; uzaktan bakınca yerde titreşim yapıyordu. Çarpışma aynen kalır.
const VIS_HOLES: = [Rect2(100.0, -220.0, 100.0, 335.0)]
static func _minus_holes(r: Rect2, extra: Array = []) -> Array:
	var out: Array = [r]
	for h in GROUND_HOLES + extra:
		var nxt: Array = []
		for a in out:
			var ra: Rect2 = a
			if not ra.intersects(h):
				nxt.append(ra)
				continue
			var i: = ra.intersection(h)
			if i.position.x > ra.position.x:
				nxt.append(Rect2(ra.position.x, ra.position.y, i.position.x - ra.position.x, ra.size.y))
			if i.end.x < ra.end.x:
				nxt.append(Rect2(i.end.x, ra.position.y, ra.end.x - i.end.x, ra.size.y))
			if i.position.y > ra.position.y:
				nxt.append(Rect2(i.position.x, ra.position.y, i.size.x, i.position.y - ra.position.y))
			if i.end.y < ra.end.y:
				nxt.append(Rect2(i.position.x, i.end.y, i.size.x, ra.end.y - i.end.y))
		out = nxt
	return out

func _build_ground_and_roads() -> void :

	var ground: = Vector3(MAP_HALF * 2 + 40, 1.0, MAP_Z1 - MAP_Z0 + 40)
	for cx in range(-2, 2):
		for cz in range(int(MAP_Z0 / CHUNK), 2):
			# v0.44.1: zemindeki boşluklar (emniyet otoparkı rampası) parçalara bölünerek atlanır
			for r in _minus_holes(Rect2(cx * CHUNK, cz * CHUNK, CHUNK, CHUNK), VIS_HOLES):
				box(Vector3(r.size.x, 1.0, r.size.y), Vector3(r.get_center().x, -0.5, r.get_center().y), m_pave, false)
	var gr: = Rect2(- ground.x * 0.5, (MAP_Z0 + MAP_Z1) * 0.5 - ground.z * 0.5, ground.x, ground.z)
	for r in _minus_holes(gr):
		var cs: = CollisionShape3D.new()
		var sh: = BoxShape3D.new()
		sh.size = Vector3(r.size.x, 1.0, r.size.y)
		cs.shape = sh
		cs.position = Vector3(r.get_center().x, -0.5, r.get_center().y)
		_static_body.add_child(cs)


	for z in Z_ROADS:
		var hw: = road_hw(z)
		roads.append(Rect2( - MAP_HALF, z - hw, MAP_HALF * 2, hw * 2))
	for x in X_ROADS:
		roads.append(Rect2(x - SIDE_HALF, MAP_Z0, SIDE_HALF * 2, MAP_Z1 - MAP_Z0))
	for r in roads:
		_road_surface(r)

	var alley: = Rect2(33, MAIN_HALF + WALK, 4, 50 - SIDE_HALF - MAIN_HALF - WALK)
	roads.append(alley)
	var m_cobble: = Tex.pbr("pavement", Vector3(1.6, 1.6, 1.6), Tex.pavement(), 1.0)
	m_cobble.albedo_color = Color(0.6, 0.58, 0.6)
	for seg in 4:
		var zz: = alley.position.y + alley.size.y * (seg + 0.5) / 4.0
		box(Vector3(4, 0.04, alley.size.y / 4.0), Vector3(35, 0.02, zz), m_cobble, false)
	points["alley"] = Vector3(35, 0, 28)


	for z in Z_ROADS:
		var x: = -96.0
		while x < 96.0:
			if not _near_intersection_x(x):
				box(Vector3(2.5, 0.02, 0.15), Vector3(x, 0.035, z), m_line, false)
			x += 6.0
	for x in X_ROADS:
		var z: = MAP_Z0 + 4.0
		while z < MAP_Z1 - 4.0:
			if not _near_intersection_z(z):
				box(Vector3(0.15, 0.02, 2.5), Vector3(x, 0.035, z), m_line, false)
			z += 6.0

	for mz in MAIN_Z:
		for x in X_ROADS:
			for side in [-1.0, 1.0]:
				var cx: float = x + side * (SIDE_HALF + 2.0)
				var z: float = mz - MAIN_HALF + 0.6
				while z < mz + MAIN_HALF:
					box(Vector3(2.6, 0.02, 0.5), Vector3(cx, 0.036, z), m_line, false)
					z += 1.0

func _near_intersection_x(x: float) -> bool:
	for ix in X_ROADS:
		if absf(x - ix) < 9.0:
			return true
	return false

func _near_intersection_z(z: float) -> bool:
	for iz in Z_ROADS:
		if absf(z - iz) < 11.0:
			return true
	return false

func _road_surface(r: Rect2) -> void :

	var horizontal: = r.size.x > r.size.y
	var n: = int(ceil((r.size.x if horizontal else r.size.y) / CHUNK))
	for i in n:
		var a: = float(i) / n
		var b: = float(i + 1) / n
		if horizontal:
			var x0: = r.position.x + r.size.x * a
			var x1: = r.position.x + r.size.x * b
			box(Vector3(x1 - x0, 0.04, r.size.y), Vector3((x0 + x1) * 0.5, 0.01, r.get_center().y), m_asphalt, false)
		else:
			var z0: = r.position.y + r.size.y * a
			var z1: = r.position.y + r.size.y * b
			box(Vector3(r.size.x, 0.045, z1 - z0), Vector3(r.get_center().x, 0.012, (z0 + z1) * 0.5), m_asphalt, false)

	if horizontal:
		for zz in [r.position.y, r.end.y]:
			var x: = - MAP_HALF
			while x < MAP_HALF:
				var ok: = true
				for ix in X_ROADS:
					if absf(x + 5.0 - ix) < SIDE_HALF + 5.0:
						ok = false
				if ok:
					box(Vector3(10, 0.12, 0.25), Vector3(x + 5.0, 0.06, zz), m_curb, false)
				x += 10.0
	else:
		for xx in [r.position.x, r.end.x]:
			var z: = MAP_Z0
			while z < MAP_Z1:
				var ok2: = true
				for iz in Z_ROADS:
					var hw: = road_hw(iz)
					if absf(z + 5.0 - iz) < hw + 5.0:
						ok2 = false
				if ok2:
					box(Vector3(0.25, 0.12, 10), Vector3(xx, 0.06, z + 5.0), m_curb, false)
				z += 10.0

func _build_graph() -> void :
	var pts: Dictionary = {}
	var add: = func(x: float, z: float) -> int:
		var k: = "%d,%d" % [int(x), int(z)]
		if not pts.has(k):
			var id: = pts.size()
			pts[k] = id
			graph.add_point(id, Vector3(x, 0, z))
		return pts[k]
	var xs: = [-97.0, -70.0, 0.0, 70.0, 97.0]
	var zs: Array = [MAP_Z0 + 3.0] + Z_ROADS + [97.0]
	for z in Z_ROADS:
		for i in xs.size() - 1:
			graph.connect_points(add.call(xs[i], z), add.call(xs[i + 1], z))
	for x in X_ROADS:
		for j in zs.size() - 1:
			graph.connect_points(add.call(x, zs[j]), add.call(x, zs[j + 1]))

	var east: = [Vector3(97, 0, 0), Vector3(118, 0, 0), Vector3(132, 0, 0), Vector3(180, 0, 0), Vector3(250, 0, 0), Vector3(307, 0, 0), Vector3(345, 0, 0), Vector3(382, 0, 0)]
	for i in range(1, east.size()):
		graph.connect_points(add.call(east[i - 1].x, east[i - 1].z), add.call(east[i].x, east[i].z))
	for branch in [[Vector3(132, 0, 0), Vector3(132, 0, -42)], [Vector3(132, 0, 0), Vector3(132, 0, 18)], [Vector3(180, 0, 0), Vector3(180, 0, -83)], [Vector3(180, 0, -83), Vector3(230, 0, -83)], [Vector3(307, 0, 0), Vector3(310, 0, -66)], [Vector3(382, 0, 0), Vector3(380, 0, 70)]]:
		graph.connect_points(add.call(branch[0].x, branch[0].z), add.call(branch[1].x, branch[1].z))

	patrol_route = [Vector3(0, 0, 0), Vector3(70, 0, 0), Vector3(70, 0, 50), 
		Vector3(0, 0, 50), Vector3(0, 0, -50), Vector3(0, 0, -150), Vector3(70, 0, -150), Vector3(70, 0, -200), Vector3(70, 0, -250), Vector3(0, 0, -250), 
		Vector3(-70, 0, -200), Vector3(-70, 0, -100), Vector3(-70, 0, -50), Vector3(0, 0, -50)]
	_build_gps_graph()

func road_path(from: Vector3, to: Vector3) -> PackedVector3Array:
	var a: = graph.get_closest_point(from)
	var b: = graph.get_closest_point(to)
	return graph.get_point_path(a, b)

## v0.94.0: GPS (harita rotası) için ayrı yol grafiği — şehir grafiği + şehrin güney kapısından (x 180) inen yol, denizin
## üstündeki Bağlantı Yolu (z −232), Sahilkent'in 7×7 yol ızgarası ve lunapark iskelesi. Eskiden grafik x 382'de
## bitiyordu; Sahilkent hedeflerinde rota son düğümden hedefe denizin üstünden düz çizgi çekiyordu.
## Trafik / polis araçları eski grafiği kullanmaya devam eder (davranışları değişmez).
var gps_graph: AStar3D = null

func _build_gps_graph() -> void:
	gps_graph = AStar3D.new()
	var keys: Dictionary = {}
	for id in graph.get_point_ids():
		var p: = graph.get_point_position(id)
		gps_graph.add_point(id, p)
		keys["%d,%d" % [int(round(p.x)), int(round(p.z))]] = id
	for id in graph.get_point_ids():
		for c in graph.get_point_connections(id):
			if c > id:
				gps_graph.connect_points(id, c)
	var add: = func(x: float, z: float) -> int:
		var k: = "%d,%d" % [int(round(x)), int(round(z))]
		if not keys.has(k):
			var nid: = gps_graph.get_available_point_id()
			gps_graph.add_point(nid, Vector3(x, 0, z))
			keys[k] = nid
		return keys[k]
	# yol parçalarını ~25 m'lik düğümlerle böl: hedef ada ortasındaysa son düz çizgi kısa kalır
	var link: = func(p0: Vector3, p1: Vector3) -> void:
		var n: = maxi(1, int(ceil(p0.distance_to(p1) / 25.0)))
		var prev: int = add.call(p0.x, p0.z)
		for k in range(1, n + 1):
			var q: = p0.lerp(p1, float(k) / n)
			var cur: int = add.call(q.x, q.z)
			gps_graph.connect_points(prev, cur)
			prev = cur
	if DemoGate.no_sahilkent():
		return
	# şehirden Sahilkent'e: x 180 yolu güney kapısına, Bağlantı Yolu doğuya
	var chain: = [Vector3(180, 0, -83), Vector3(180, 0, -150), Vector3(180, 0, -211.5), Vector3(180, 0, -232), Vector3(300, 0, -232),
		Vector3(420, 0, -232), Vector3(564, 0, -232)]
	for i in range(1, chain.size()):
		link.call(chain[i - 1], chain[i])
	# Sahilkent yol ızgarası
	var xs: Array = []
	var zs: Array = []
	for r in YeniBolge.XR:
		xs.append(float(r[0]))
	for r in YeniBolge.ZR:
		zs.append(float(r[0]))
	for z in zs:
		for i in range(1, xs.size()):
			link.call(Vector3(xs[i - 1], 0, z), Vector3(xs[i], 0, z))
	for x in xs:
		for j in range(1, zs.size()):
			link.call(Vector3(x, 0, zs[j - 1]), Vector3(x, 0, zs[j]))
	link.call(Vector3(564.0, 0, -232.0), Vector3(xs[0], 0, -232.0))
	# Doğu Bulvarı → lunapark giriş kapısı (güney rıhtımı)
	link.call(Vector3(890.0, 0, -300.0), Vector3(890.0, 0, -358.0))

func gps_path(from: Vector3, to: Vector3) -> PackedVector3Array:
	if gps_graph == null:
		return road_path(from, to)
	var a: = gps_graph.get_closest_point(from)
	var b: = gps_graph.get_closest_point(to)
	return gps_graph.get_point_path(a, b)


const LOD_NEAR: = 40.0   # v0.29.0: 55 → 40 (ayrıntılı pencere/balkon modelleri daha yakında devreye girer)
func apartment(x0: float, x1: float, z_front: float, depth: float, floors: int, facing: float, variant: int, door: bool = true, shop: bool = false) -> void :


	var h: = floors * 3.0
	var z_back: = z_front + depth * ( - facing)
	var zc: = (z_front + z_back) * 0.5
	var cx: = (x0 + x1) * 0.5
	var w: = x1 - x0
	var mat: Material = m_plaster[variant % m_plaster.size()]
	box(Vector3(w, h, depth), Vector3(cx, h * 0.5, zc), mat)

	var occ: = OccluderInstance3D.new()
	var bo: = BoxOccluder3D.new()
	bo.size = Vector3(maxf(0.5, w - 0.3), h - 0.2, maxf(0.5, depth - 0.3))
	occ.occluder = bo
	occ.position = fp(Vector3(cx, h * 0.5, zc))
	geo_root.add_child(occ)
	building_rects.append(Rect2(x0, min(z_front, z_back), w, depth))

	box(Vector3(w + 0.1, 0.9, depth + 0.1), Vector3(cx, 0.45, zc), m_stone, false)
	for f in range(1, floors):
		box(Vector3(w + 0.08, 0.14, depth + 0.08), Vector3(cx, f * 3.0 - 0.07, zc), m_band, false)
	box(Vector3(w + 0.2, 0.3, depth + 0.2), Vector3(cx, h - 0.15, zc), m_band, false)

	for px in [x0 + 0.18, x1 - 0.18]:
		cylinder(0.05, h, Vector3(px, h * 0.5, z_front + facing * 0.09), m_pipe)
	var style: = 0 if rng.randf() < 0.55 else (1 if rng.randf() < 0.55 else 2)
	var tint: = Bldg.tint(style)
	var yaw_f: = 0.0 if facing > 0 else PI
	var yaw_b: = PI - yaw_f
	var nb: = maxi(1, int(round(w / 3.3)))
	if nb % 2 == 0:
		nb += 1 if w / (nb + 1) >= 2.3 else -1
	var bay: = w / nb
	var mid: = nb / 2
	var has_balc: = floors >= 3 and nb >= 3 and rng.randf() < 0.8
	var balc_kind: = rng.randi() % 3
	for side in 2:
		var zs: = z_front if side == 0 else z_back
		var out: = facing if side == 0 else - facing
		var yaw: = yaw_f if side == 0 else yaw_b
		var bas: = Basis(Vector3.UP, yaw)
		for f in floors:
			for b in nb:
				if shop and f == 0 and side == 0:
					continue   # v0.27.4: zemin kat ön cephesi dükkân (shopfront)
				var bx: = x0 + bay * (b + 0.5)
				var wall: = Vector3(bx, f * 3.0, zs)
				if b == mid:
					if f == 0 and side == 0 and door:
						inst("entr", Bldg.entrance(), Transform3D(bas, wall), 140.0, true, Color.WHITE, 50.0, 0.0, Bldg.tint(1) if style == 1 else Color(0.72, 0.73, 0.75, 0.8))
					elif f > 0:
						inst("win_stair", Bldg.stair_window(), Transform3D(bas, wall + Vector3(0, -1.2, 0)), 170.0, false, Color(1, 1, 1, 1.0 if rng.randf() < 0.3 else 0.0), 100.0)
					elif side == 1:
						inst("win_stair", Bldg.stair_window(), Transform3D(bas, wall + Vector3(0, 1.4, 0)), 170.0, false, Color(1, 1, 1, 0.0), 100.0)
					continue
				if has_balc and f >= 1 and (b == 0 or b == nb - 1) and (side == 0 or (f + b) % 2 == 0):
					var ex: int = [0, 1, 2, 3][rng.randi() % 4] if balc_kind != 2 else [0, 1][rng.randi() % 2]
					var bl: = Color(1, 1, 1, 1.0 if rng.randf() < 0.45 else 0.0)
					inst("balc_%d" % balc_kind, Bldg.balcony(balc_kind), Transform3D(bas, wall), LOD_NEAR, false, bl, 50.0, 0.0, tint)
					inst("balcx_%d" % ex, Bldg.balcony_extra(ex), Transform3D(bas, wall), LOD_NEAR - 10.0, false, Color.WHITE, 50.0)
					inst("balcf_%d" % balc_kind, Bldg.balcony_far(balc_kind), Transform3D(bas, wall), 180.0, false, bl, 200.0, LOD_NEAR, tint)
					continue
				var det: int = [0, 0, 1, 3][rng.randi() % 4] if style != 1 else [2, 2, 4, 1][rng.randi() % 4]
				var guard: = f == 0
				var wl: = Color(1, 1, 1, 1.0 if rng.randf() < 0.42 else 0.0)
				var wx: = Transform3D(bas, wall + Vector3(0, 0.95, 0))
				inst("win_%d" % det, Bldg.window(det), wx, LOD_NEAR, false, wl, 50.0, 0.0, tint)
				if guard:
					inst("win_guard", Bldg.window_guard(), wx, LOD_NEAR - 15.0, false, Color.WHITE, 50.0)
				inst("winf_%s" % (det == 0 or det == 3), Bldg.window_far(det == 0 or det == 3), wx, 180.0, false, wl, 200.0, LOD_NEAR, tint)
				if f >= 1 and rng.randf() < 0.16:
					inst("ac_unit", Bldg.ac_unit(), Transform3D(bas, wall + bas * Vector3(1.05 if b < mid else -1.05, 1.5, 0)), 110.0, false)

	if depth >= 7.0:
		for sx in [-1.0, 1.0]:
			var bas2: = Basis(Vector3.UP, sx * PI * 0.5)
			for f in range(1, floors):
				var sl: = Color(1, 1, 1, 1.0 if rng.randf() < 0.3 else 0.0)
				var sxf: = Transform3D(bas2, Vector3(cx + sx * w * 0.5, f * 3.0 + 0.95, zc))
				inst("win_1", Bldg.window(1), sxf, LOD_NEAR, false, sl, 50.0, 0.0, tint)
				inst("winf_false", Bldg.window_far(false), sxf, 180.0, false, sl, 200.0, LOD_NEAR, tint)

	if rng.randf() < 0.5:
		var rm: = Bldg.hip_roof(w, depth, minf(w, depth) * 0.28, 0.45)
		_batch(rm, Transform3D(Basis.IDENTITY, fp(Vector3(cx, h, zc))), rm.surface_get_material(0))
		inst("chimney", Bldg.chimney(), Transform3D(Basis.IDENTITY, Vector3(cx + w * 0.22, h + minf(w, depth) * 0.1, zc + 0.6)), 220.0, true)
		if rng.randf() < 0.7:
			inst("tv_antenna", Bldg.tv_antenna(), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(cx - w * 0.15, h + minf(w, depth) * 0.2, zc)), 200.0, false)
	else:
		box(Vector3(w + 0.2, 0.08, depth + 0.2), Vector3(cx, h + 0.04, zc), m_roof, false)
		for sx in [-1.0, 1.0]:
			box(Vector3(0.2, 0.8, depth + 0.2), Vector3(cx + sx * (w * 0.5), h + 0.4, zc), m_band, false)
			box(Vector3(w + 0.2, 0.8, 0.2), Vector3(cx, h + 0.4, zc + sx * depth * 0.5), m_band, false)
		var nsol: = rng.randi_range(1, 3)
		for i in nsol:
			inst("solar", Bldg.solar_heater(), Transform3D(Basis(Vector3.UP, 0.0), Vector3(x0 + 2.0 + i * 2.6, h + 0.08, zc + 0.8)), 230.0, true)
		if rng.randf() < 0.5:
			inst("water_tank", Bldg.water_tank(), Transform3D(Basis.IDENTITY, Vector3(x1 - 1.6, h + 0.08, zc - 1.0)), 200.0, true)
		inst("tv_antenna", Bldg.tv_antenna(), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x1 - 1.0, h + 0.08, zc + 1.5)), 200.0, false)
		if rng.randf() < 0.6:
			inst("sat_dish", Bldg.sat_dish(), Transform3D(Basis(Vector3.UP, yaw_f), Vector3(x1 - 2.5, h + 0.08, z_front - facing * 0.4)), 160.0, false)

	if door and not shop:
		label("No: %d" % (rng.randi_range(1, 60)), Vector3(cx + 1.0, 2.75, z_front + facing * 0.09), 22, Color(0.95, 0.95, 0.95), 0.0 if facing > 0 else PI, 4)
		doors.append({"out": Vector3(cx, 0, z_front + facing * 1.3), "facing": facing})
	walls_front.append([cx, z_front, facing, w])



func _fill_row(x0: float, x1: float, z_front: float, depth: float, facing: float, skip: Array) -> void :
	var segs: Array = [[x0, x1]]
	var sk: = skip.duplicate()
	sk.sort_custom( func(p, q): return p[0] < q[0])
	for sp in sk:
		var out: Array = []
		for sg in segs:
			if sp[1] <= sg[0] or sp[0] >= sg[1]:
				out.append(sg)
				continue
			if sp[0] - 0.5 > sg[0]:
				out.append([sg[0], sp[0] - 0.5])
			if sp[1] + 0.5 < sg[1]:
				out.append([sp[1] + 0.5, sg[1]])
		segs = out
	var base_floors: = rng.randi_range(4, 5)
	var pal: = [rng.randi_range(0, 5), rng.randi_range(0, 5)]
	var k: = 0
	for sg in segs:
		var L: float = sg[1] - sg[0]
		if L < 8.0:
			continue
		var W: = 11.5
		var G: = 3.6
		var n: = maxi(1, int(floor((L + G) / (W + G))))
		var bw: = (L - G * (n - 1)) / n
		if bw > 15.0 and n >= 1:
			n += 1
			bw = (L - G * (n - 1)) / n
		for q in n:
			var bx0: float = sg[0] + q * (bw + G)
			var bx1: float = bx0 + bw
			var fl: = base_floors + (1 if k % 3 == 1 else 0)
			apartment(bx0, bx1, z_front, depth, fl, facing, pal[k % 2])
			k += 1
			if q < n - 1:
				_side_garden(bx1, bx1 + G, z_front, depth, facing)


func _side_garden(gx0: float, gx1: float, z_front: float, depth: float, facing: float) -> void :
	var cx: = (gx0 + gx1) * 0.5
	var zc: = z_front - facing * depth * 0.5
	if _hedge_mat == null:
		_hedge_mat = Tex.color_mat(Color(0.16, 0.32, 0.13), 0.95)
	box(Vector3(gx1 - gx0, 0.05, depth), Vector3(cx, 0.03, zc), m_grass, false)
	box(Vector3(gx1 - gx0, 0.7, 0.45), Vector3(cx, 0.35, z_front - facing * 0.3), _hedge_mat)
	box(Vector3(gx1 - gx0, 1.6, 0.2), Vector3(cx, 0.8, z_front - facing * (depth - 0.2)), m_concrete)

	var gw: = gx1 - gx0
	for i in int(gw / 0.9):
		bush(Vector3(gx0 + 0.45 + i * 0.9, 0.25, z_front - facing * 0.3), 0.7)
	if gw >= 2.6:
		flower_bed(Vector3(cx, 0.05, zc - facing * 0.6), minf(gw - 1.2, 3.0), 1.0)
	bush(Vector3(cx - gw * 0.3, 0.05, zc + facing * 0.9), 1.0)
	bush(Vector3(cx + gw * 0.3, 0.05, zc + facing * 0.9), 0.9)
	if gw >= 3.0 and depth > 6.0:
		tree(Vector3(cx, 0.05, z_front - facing * (depth - 1.4)), 0.65)
var _hedge_mat: StandardMaterial3D

func _build_blocks() -> void :
	for b in _blocks():
		var r: Rect2 = b["rect"]
		var i: int = b["i"]
		var j: int = b["j"]

		var lp: = r.grow(-1.2)
		sidewalk_loops.append(PackedVector3Array([
			Vector3(lp.position.x, 0, lp.position.y), Vector3(lp.end.x, 0, lp.position.y), 
			Vector3(lp.end.x, 0, lp.end.y), Vector3(lp.position.x, 0, lp.end.y)]))
		if j <= 3:
			SouthBuilder.build_block(self, i, j, r)
			continue
		var inner: = r.grow( - WALK)
		var front_skip: Array = []
		var back_skip: Array = []
		if i == 2 and j == 5:
			continue
		if i == 2 and j == 6:
			front_skip = [[4.0, 66.0]]
			back_skip = [[32.5, 37.5]]
		if i == 1 and j == 6:


			front_skip = [[-45.5, -22.5]]
			back_skip = [[-66.0, -4.0]]
		if i == 0 and j == 6:
			front_skip = [[-100.0, -74.0]]
		if i == 1 and j == 5:
			front_skip = [[-27.0, -13.0], [-64.0, -45.5], [-45.5, -27.0]]
		if i == 3 and j == 6:
			front_skip = [[76.0, 98.0]]
		var depth: = 11.0

		var s_skip: Array = front_skip if j >= 6 else (back_skip if j == 5 else [])
		_fill_row(inner.position.x, inner.end.x, inner.position.y, depth, -1.0, s_skip)
		var n_edge: = r.end.y < MAP_Z1 - 1.0
		if n_edge and inner.size.y > depth * 2 + 4:
			var skip_n: Array = front_skip if j == 5 else back_skip
			_fill_row(inner.position.x, inner.end.x, inner.end.y, depth, 1.0, skip_n)

	points["ayse"] = Vector3(30, 0, -55.0)
	shop_labels["Ayşe Teyze"] = points["ayse"]


func shop(x0: float, x1: float, depth: float, title: String, sign_col: Color, kind: String, upper_floors: int, height: float = 4.0, door_w: float = 3.0) -> Vector3:
	var zf: = MAIN_HALF + WALK
	var zb: = zf + depth
	var cx: = (x0 + x1) * 0.5
	var cz: = (zf + zb) * 0.5
	var w: = x1 - x0
	var t: = 0.3
	var m_wall: Material = m_facades[2 if kind != "sanayi" else 2]
	var m_in: = Tex.color_mat(Color(0.92, 0.9, 0.84))
	building_rects.append(Rect2(x0, zf, w, depth))

	var floor_mat: = Tex.pbr("tiles", Vector3(1.2, 1.2, 1.2), Tex.tiles(Color(0.85, 0.83, 0.78), Color(0.7, 0.68, 0.64)), 1.0)
	if kind == "sanayi":
		floor_mat = m_concrete
	box(Vector3(w, 0.05, depth), Vector3(cx, 0.03, cz), floor_mat, false)

	box(Vector3(w, height, t), Vector3(cx, height * 0.5, zb - t * 0.5), m_in)
	box(Vector3(t, height, depth), Vector3(x0 + t * 0.5, height * 0.5, cz), m_in)
	box(Vector3(t, height, depth), Vector3(x1 - t * 0.5, height * 0.5, cz), m_in)

	box(Vector3(0.05, height, depth), Vector3(x0 - 0.02, height * 0.5, cz), m_wall, false)
	box(Vector3(0.05, height, depth), Vector3(x1 + 0.02, height * 0.5, cz), m_wall, false)

	var dl: = cx - door_w * 0.5
	var dr: = cx + door_w * 0.5
	for seg in [[x0, dl], [dr, x1]]:
		var sw: float = seg[1] - seg[0]
		if sw < 0.2:
			continue
		var sc: float = (seg[0] + seg[1]) * 0.5
		box(Vector3(sw, 0.8, t), Vector3(sc, 0.4, zf + t * 0.5), m_wall)
		box(Vector3(sw, 2.3, 0.06), Vector3(sc, 1.95, zf + 0.15), m_glass)
		box(Vector3(0.12, 2.3, 0.12), Vector3(seg[0] + 0.06, 1.95, zf + 0.15), m_metal, false)
		box(Vector3(0.12, 2.3, 0.12), Vector3(seg[1] - 0.06, 1.95, zf + 0.15), m_metal, false)
	var door_top: = 3.1 if kind != "sanayi" else 4.2
	box(Vector3(w, height - door_top, t), Vector3(cx, (height + door_top) * 0.5, zf + t * 0.5), m_wall)

	box(Vector3(w, 0.2, depth), Vector3(cx, height + 0.1, cz), m_in, false)

	box(Vector3(w - 0.6, 0.75, 0.12), Vector3(cx, door_top + 0.45, zf - 0.08), Tex.color_mat(sign_col, 0.5), false)
	label(title, Vector3(cx, door_top + 0.45, zf - 0.16), 72, Color(1, 1, 0.95), PI)
	if kind != "sanayi":
		var awn: = Tex.color_mat(sign_col.lightened(0.15), 0.9)
		box(Vector3(w - 0.4, 0.08, 1.4), Vector3(cx, door_top - 0.05, zf - 0.7), awn, false)

	if upper_floors > 0:
		var uh: = upper_floors * 3.0
		box(Vector3(w, uh, depth), Vector3(cx, height + 0.2 + uh * 0.5, cz), m_facades[(int(x0) & 32767) % m_facades.size()])
		box(Vector3(w + 0.4, 0.5, depth + 0.4), Vector3(cx, height + 0.2 + uh + 0.25, cz), m_roof, false)

	var light: = OmniLight3D.new()
	light.position = Vector3(cx, height - 0.6, cz)
	light.omni_range = maxf(w, depth) * 0.8
	light.light_energy = 1.1
	light.light_color = Color(1.0, 0.93, 0.82)
	light.shadow_enabled = false
	geo_root.add_child(light)
	box(Vector3(1.2, 0.05, 0.3), Vector3(cx, height - 0.05, cz), bulb_mat, false)
	shop_labels[title] = Vector3(cx, 0, zf + 1.0)
	interiors.append(Rect2(x0, zf, w, depth))

	var sh: = MeshInstance3D.new()
	var sm: = BoxMesh.new()
	sm.size = Vector3(w - 0.2, door_top - 0.05, 0.08)
	sh.mesh = sm
	sh.material_override = Tex.pbr("shutter", Vector3(2, 2, 2), Tex.shutter(), 1.0)
	sh.material_override.metallic = 0.6
	sh.position = Vector3(cx, door_top * 0.5, zf - 0.25)
	geo_root.add_child(sh)
	var sb: = StaticBody3D.new()
	var scs: = CollisionShape3D.new()
	var sbs: = BoxShape3D.new()
	sbs.size = Vector3(w - 0.2, door_top, 0.2)
	scs.shape = sbs
	scs.disabled = true
	sb.add_child(scs)
	sb.position = Vector3(cx, door_top * 0.5, zf - 0.25)
	geo_root.add_child(sb)
	shops[kind] = {"title": title, "door_out": Vector3(cx, 0, zf - 1.3), "inside": Vector3(cx, 0, zf + 2.2), 
		"rect": Rect2(x0, zf, w, depth), "hours": SHOP_HOURS.get(kind, [8.0, 20.0]), "shutter": sh, 
		"shutter_shape": scs, "door_top": door_top, "open": true}
	_interior(kind, x0, x1, zf, zb, cx, cz)
	return Vector3(cx, 0, zf)

func shop_is_open(kind: String, hour: float) -> bool:
	if DemoGate.locked_shop(kind):
		return false
	if not shops.has(kind):
		return true
	var h: Array = shops[kind]["hours"]
	return hour >= h[0] and hour < h[1]


func update_shops(hour: float, instant: bool = false) -> Array:
	var changed: Array = []
	for kind in shops:
		var d: Dictionary = shops[kind]
		var open: = shop_is_open(kind, hour)
		if open != d["open"] or instant:
			d["open"] = open
			changed.append(kind)

			var sh: MeshInstance3D = d["shutter"]
			var top: float = d["door_top"]
			var sy: = 0.07 if open else 1.0
			var target: = Vector3(sh.position.x, top - top * sy * 0.5, sh.position.z)
			if instant or not sh.is_inside_tree():
				sh.position = target
				sh.scale.y = sy
			else:
				var tw: = sh.create_tween().set_parallel(true)
				tw.tween_property(sh, "position", target, 1.6)
				tw.tween_property(sh, "scale:y", sy, 1.6)
			(d["shutter_shape"] as CollisionShape3D).set_deferred("disabled", open)
	return changed

## v0.58.4: x > 200 her yer iç mekân sayılıyordu; oysa doğu bölgesi (Şahin/Tuncay'ın ötesi, dükkân sırası, pist)
## açık hava. Gerçek uzak iç mekânlar: x > 400 (ev, evler, dükkân içleri) ve x 200–400 arasında karakol + z > 110
## (hastane, Hırtiye içi).
static func is_far_interior(p: Vector3) -> bool:
	if p.x > 400.0:
		# v0.83.0: x ≥ 560 ve bağlantı yolu (z < −200) açık hava: Yeni Doğu Bölgesi
		return p.x < 560.0 and p.z > -200.0
	if p.x > 200.0:
		return p.z > 110.0 or Rect2(273.0, 68.0, 53.0, 24.0).has_point(Vector2(p.x, p.z))   # karakol (EastDistrict.PD_ZONE)
	return false

func is_inside_interior(p: Vector3) -> bool:
	if is_far_interior(p):
		return true
	for r in interiors:
		if r.has_point(Vector2(p.x, p.z)):
			return true
	return false

func _shelf(x: float, z: float, length: float, along_x: bool, rngc: RandomNumberGenerator) -> void :
	var size: = Vector3(length, 2.0, 0.5) if along_x else Vector3(0.5, 2.0, length)
	box(size, Vector3(x, 1.0, z), m_wood)
	var cols: = [Color(0.85, 0.2, 0.15), Color(0.95, 0.75, 0.15), Color(0.2, 0.5, 0.85), Color(0.95, 0.95, 0.9), Color(0.2, 0.65, 0.3)]
	for lvl in 3:
		var n: = int(length / 0.35)
		for k in n:
			var off: = - length * 0.5 + 0.2 + k * 0.35
			var p: = Vector3(x + (off if along_x else 0.0), 0.55 + lvl * 0.6 + 0.16, z + (0.0 if along_x else off))
			var side: = Vector3(0, 0, 0.3) if along_x else Vector3(0.3, 0, 0)
			box(Vector3(0.24, 0.3, 0.24), p + side, Tex.color_mat(cols[rngc.randi() % cols.size()]), false)
			box(Vector3(0.24, 0.3, 0.24), p - side, Tex.color_mat(cols[rngc.randi() % cols.size()]), false)

func _interior(kind: String, x0: float, x1: float, zf: float, zb: float, cx: float, cz: float) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = int(cx * 10)
	match kind:
		"bakkal":
			# v0.30.0: dolu dolu mahalle bakkalı (BakkalDecor) — gıda rafı, reyon, şarküteri, dolaplar, çuvallar, manav
			BakkalDecor.bakkal_hasan(self, x0, x1, zf, zb)
			points["bakkal"] = Vector3(cx + 1.5, 0, zb - 2.6)
		"berber":
			# v0.28.1: Berber Rıza'nın dükkânı birebir: aynalı mermer tezgâh, iki hidrolik koltuk, lavabo, bekleme sedirleri,
			# fiyat panosu, kolonyalar (ShopInteriors._berber, dükkân arkası +z'de olduğu için 180° çevrilerek)
			# v0.60.1: dükkânın gerçek ölçüsüne göre yeniden döşendi (BerberDecor)
			var riza: = BerberDecor.build(self, x0, x1, zf, zb)
			# v0.58.0: kapı yanındaki berber direği: beyaz gövde, kırmızı-mavi spiral bantlar, krom başlıklar, duvar kolu
			cylinder(0.12, 1.2, Vector3(x0 + 0.5, 2.2, zf - 0.2), Tex.color_mat(Color(0.96, 0.96, 0.96), 0.3))
			for kb in 4:
				box(Vector3(0.26, 0.09, 0.26), Vector3(x0 + 0.5, 1.75 + kb * 0.3, zf - 0.2), Tex.color_mat(Color(0.85, 0.1, 0.1) if kb % 2 == 0 else Color(0.1, 0.25, 0.8), 0.4), false, PI * 0.25 + kb * 0.4)
			for yb in [1.58, 2.82]:
				cylinder(0.15, 0.06, Vector3(x0 + 0.5, yb, zf - 0.2), Tex.color_mat(Color(0.82, 0.83, 0.86), 0.18, 0.95), false)
			box(Vector3(0.06, 0.06, 0.3), Vector3(x0 + 0.5, 2.2, zf - 0.05), m_metal, false)
			# Rıza ilk koltuğun arkasında, koltuğa (doğuya) dönük durur
			points["berber"] = riza
			points["berber_yaw"] = PI * 0.5
		"cay":
			_hirt_cay_interior(x0, x1, zf, zb, cx, cz, r)
		"carsi_firin":
			_firin_interior(x0, x1, zf, zb, cx, cz, r)
		"giyim":
			for k in 3:
				var rx: = x0 + 1.8 + k * 2.4
				box(Vector3(1.8, 0.05, 0.05), Vector3(rx, 1.6, cz), m_metal, false)
				box(Vector3(0.05, 1.6, 0.05), Vector3(rx - 0.85, 0.8, cz), m_metal, false)
				box(Vector3(0.05, 1.6, 0.05), Vector3(rx + 0.85, 0.8, cz), m_metal, false)
				for c in 5:
					box(Vector3(0.08, 0.8, 0.5), Vector3(rx - 0.7 + c * 0.35, 1.15, cz), Tex.color_mat(Color.from_hsv(r.randf(), 0.5, 0.6)), false)
			for k in 2:
				var mx: = x0 + 1.2 + k * (x1 - x0 - 2.4)
				cylinder(0.25, 1.1, Vector3(mx, 1.0, zf + 0.9), Tex.color_mat(Color(0.85, 0.82, 0.78)), true)
				sphere(0.17, Vector3(mx, 1.75, zf + 0.9), Tex.color_mat(Color(0.85, 0.82, 0.78)))
			box(Vector3(2.4, 1.0, 0.7), Vector3(cx + 1.0, 0.5, zb - 1.3), m_wood)
			points["giyim"] = Vector3(cx + 1.0, 0, zb - 2.3)





func _hirt_cay_interior(x0: float, x1: float, zf: float, zb: float, cx: float, cz: float, r: RandomNumberGenerator) -> void :
	var dark_wood: = Tex.color_mat(Color(0.32, 0.2, 0.11), 0.7)
	var brass: = Tex.color_mat(Color(0.85, 0.65, 0.28), 0.25, 0.9)
	var glass_tea: = Tex.color_mat(Color(0.7, 0.22, 0.08, 0.85), 0.1)
	var cloth: = Tex.color_mat(Color(0.12, 0.38, 0.2), 0.95)
	var stool_mat: = Tex.color_mat(Color(0.55, 0.38, 0.2), 0.8)
	var white: = Tex.color_mat(Color(0.95, 0.94, 0.9), 0.8)

	box(Vector3(x1 - x0 - 0.6, 1.1, 0.04), Vector3(cx, 0.55, zb - 0.32), dark_wood, false)
	box(Vector3(0.04, 1.1, zb - zf - 0.6), Vector3(x0 + 0.32, 0.55, cz), dark_wood, false)
	box(Vector3(0.04, 1.1, zb - zf - 0.6), Vector3(x1 - 0.32, 0.55, cz), dark_wood, false)

	var oc: = Vector3(cx + 3.0, 0, zb - 1.8)
	box(Vector3(4.2, 1.0, 0.7), oc + Vector3(0, 0.5, 0), m_wood)
	box(Vector3(4.3, 0.05, 0.8), oc + Vector3(0, 1.02, 0), Tex.color_mat(Color(0.75, 0.74, 0.72), 0.3, 0.6), false)
	cylinder(0.28, 0.75, oc + Vector3(-1.3, 1.42, 0.05), brass)
	cylinder(0.12, 0.12, oc + Vector3(-1.3, 1.86, 0.05), brass)
	cylinder(0.2, 0.3, oc + Vector3(0.2, 1.2, 0.0), Tex.color_mat(Color(0.7, 0.7, 0.72), 0.3, 0.85))
	cylinder(0.13, 0.22, oc + Vector3(0.2, 1.46, 0.0), Tex.color_mat(Color(0.85, 0.85, 0.88), 0.3, 0.85))
	for k in 6:
		cylinder(0.035, 0.09, oc + Vector3(0.8 + k * 0.17, 1.09, -0.2), glass_tea)
	box(Vector3(3.6, 0.05, 0.3), oc + Vector3(0, 2.0, 0.5), m_wood, false)
	box(Vector3(3.6, 0.05, 0.3), oc + Vector3(0, 2.5, 0.5), m_wood, false)
	for k in 2:
		box(Vector3(3.2, 0.1, 0.12), oc + Vector3(0, 2.08 + k * 0.5, 0.5), Tex.color_mat(Color(0.85, 0.9, 0.92, 0.6), 0.05, 0.3), false)
	label("ÇAY 5 ₺ · KAHVE 15 ₺ · OKEY/TAVLA SERBEST", oc + Vector3(0, 3.05, 0.62), 26, Color(0.95, 0.85, 0.55), PI, 6)
	points["cay"] = Vector3(oc.x, 0, zb - 2.55)

	var tables: = [[-39.0, 13.6, "cay"], [-36.6, 13.6, "cay"], [-31.4, 13.6, "cay"], [-28.6, 13.6, "cay"], 
		[-39.0, 17.6, "cay"], [-36.6, 17.6, "cay"], [-31.4, 17.6, "cay"], [-28.6, 17.6, "cay"], 
		[-25.6, 13.6, "sanayi_cay"], [-25.6, 17.6, "sanayi_cay"]]
	# v0.77.0: masalar ayrı düğüm (sinematikte kamera önündeki masalar gizlenebilsin, biri devrilebilsin)
	var masalar: Array = []
	for t in tables:
		var tp: = Vector3(float(t[0]), 0, float(t[1]))
		var mn: = Node3D.new()
		mn.name = "CayMasa"
		geo_root.add_child(mn)
		mn.position = fp(tp)
		var mk: = func(mesh: Mesh, at: Vector3, mat: Material, parent: Node3D = mn) -> MeshInstance3D:
			var mi: = MeshInstance3D.new()
			mi.mesh = mesh
			mi.material_override = mat
			mi.position = at
			parent.add_child(mi)
			return mi
		var top: = CylinderMesh.new()
		top.top_radius = 0.45
		top.bottom_radius = 0.45
		top.height = 0.05
		top.radial_segments = 20
		var pole: = CylinderMesh.new()
		pole.top_radius = 0.06
		pole.bottom_radius = 0.06
		pole.height = 0.75
		pole.radial_segments = 10
		var foot: = CylinderMesh.new()
		foot.top_radius = 0.24
		foot.bottom_radius = 0.26
		foot.height = 0.03
		foot.radial_segments = 16
		var masa: = Node3D.new()
		masa.name = "Masa"
		mn.add_child(masa)
		mk.call(top, Vector3(0, 0.75, 0), m_wood, masa)
		mk.call(pole, Vector3(0, 0.375, 0), m_metal, masa)
		mk.call(foot, Vector3(0, 0.015, 0), m_metal, masa)
		var cs: = CollisionShape3D.new()
		var csh: = CylinderShape3D.new()
		csh.radius = 0.06
		csh.height = 0.75
		cs.shape = csh
		cs.position = fp(tp + Vector3(0, 0.375, 0))
		_static_body.add_child(cs)
		var stools: Array = []
		for sx in [-0.75, 0.75]:
			stools.append(mk.call(_box_mesh(Vector3(0.36, 0.45, 0.36)), Vector3(sx, 0.225, 0), stool_mat))
			seats.append([tp + Vector3(sx, 0, 0), PI * 0.5 if sx < 0 else - PI * 0.5, t[2]])
		var kind: = r.randi() % 3
		if kind == 0:
			mk.call(_box_mesh(Vector3(0.5, 0.05, 0.36)), Vector3(0, 0.8, 0), Tex.color_mat(Color(0.55, 0.3, 0.12), 0.6), masa)
		elif kind == 1:
			mk.call(_box_mesh(Vector3(0.7, 0.012, 0.7)), Vector3(0, 0.785, 0), cloth, masa)
		var gl: = CylinderMesh.new()
		gl.top_radius = 0.035
		gl.bottom_radius = 0.035
		gl.height = 0.09
		mk.call(gl, Vector3(0.18, 0.83, 0.1), glass_tea, masa)
		masalar.append({"node": mn, "masa": masa, "stools": stools, "pos": fp(tp), "cs": cs})
	points["cay_masalari"] = masalar

	var st: = Vector3(-41.8, 0, 17.6)
	cylinder(0.45, 0.05, st + Vector3(0, 0.75, 0), m_wood, false)
	cylinder(0.06, 0.75, st + Vector3(0, 0.375, 0), m_metal, true)
	box(Vector3(0.55, 0.06, 0.4), st + Vector3(0, 0.8, 0), Tex.color_mat(Color(0.55, 0.3, 0.12), 0.6), false)
	box(Vector3(0.36, 0.45, 0.36), st + Vector3(0.75, 0.225, 0), stool_mat, false)
	points["selim"] = st + Vector3(-0.8, 0, 0)

	var cm: = Vector3(x0 + 3.0, 0, zf + 3.7)
	box(Vector3(1.4, 0.75, 0.8), cm + Vector3(0, 0.375, 0), dark_wood)
	box(Vector3(0.5, 0.95, 0.5), cm + Vector3(0, 0.47, 0.75), Tex.color_mat(Color(0.12, 0.08, 0.06), 0.6), false)
	cylinder(0.035, 0.09, cm + Vector3(0.3, 0.8, -0.1), glass_tea)
	box(Vector3(0.18, 0.02, 0.12), cm + Vector3(-0.3, 0.76, 0.0), Tex.color_mat(Color(0.75, 0.6, 0.2), 0.3, 0.9), false)
	points["cemil"] = Vector3(x0 + 3.0, 0, zf + 2.4)
	var pp: = Vector3(x0 + 0.36, 2.3, zf + 3.7)
	box(Vector3(0.06, 1.25, 1.0), pp, dark_wood, false)
	box(Vector3(0.02, 1.05, 0.8), pp + Vector3(0.035, 0, 0), Tex.color_mat(Color(0.82, 0.78, 0.7), 0.9), false)
	label("HIRT HASAN\n1941 – 2026", pp + Vector3(0.06, -0.2, 0), 22, Color(0.12, 0.1, 0.08), PI * 0.5, 0)
	label("☾", pp + Vector3(0.06, 0.22, 0), 40, Color(0.25, 0.2, 0.15), PI * 0.5, 0)
	box(Vector3(0.03, 0.08, 1.15), pp + Vector3(0.04, 0.42, 0), Tex.color_mat(Color(0.03, 0.03, 0.03), 0.5), false)
	label("MEKÂNI CENNET OLSUN", pp + Vector3(0.07, -0.85, 0), 18, Color(0.95, 0.85, 0.55), PI * 0.5, 4)

	box(Vector3(0.12, 0.75, 1.3), Vector3(x1 - 0.4, 3.1, zf + 4.0), Tex.color_mat(Color(0.05, 0.05, 0.06), 0.4), false)
	box(Vector3(0.02, 0.65, 1.18), Vector3(x1 - 0.47, 3.1, zf + 4.0), Tex.emissive_mat(Color(0.25, 0.7, 0.35), 0.8), false)
	label("MAÇ", Vector3(x1 - 0.49, 3.1, zf + 4.0), 30, Color(1, 1, 1), - PI * 0.5, 4)
	cylinder(0.28, 0.04, Vector3(cx - 4.0, 3.2, zb - 0.32), white, false)
	label("HIRT ÇAY OCAĞI · KURULUŞ 1974", Vector3(cx - 4.5, 3.95, zb - 0.33), 40, Color(0.95, 0.82, 0.5), PI, 8)
	if absf(x0 + 45.0) < 0.5 and absf(zb - 23.5) < 0.5:
		load("res://scripts/world/office_decor.gd").build(self)

	for k in 6:
		var ox: float = [-43.6, -41.4, -39.2, -28.8, -26.6, -24.4][k]
		box(Vector3(0.35, 0.4, 0.35), Vector3(ox, 0.2, zf - 0.6), stool_mat, false)
		seats.append([Vector3(ox, 0, zf - 0.6), PI, "cay_dis"])
		if k % 2 == 0:
			box(Vector3(0.45, 0.5, 0.45), Vector3(ox + 1.1, 0.25, zf - 0.6), m_wood, false)
			cylinder(0.035, 0.09, Vector3(ox + 1.1, 0.55, zf - 0.6), glass_tea)
	_hirt_cay_decor(x0, x1, zf, zb, cx, cz, r)

	for lx in [cx - 6.0, cx + 6.0]:
		var fl: = OmniLight3D.new()
		fl.position = Vector3(lx, 3.8, cz)
		fl.omni_range = 8.0
		fl.light_energy = 0.8
		fl.light_color = Color(1.0, 0.86, 0.66)
		fl.shadow_enabled = false
		geo_root.add_child(fl)
		box(Vector3(0.5, 0.05, 0.5), Vector3(lx, 4.5, cz), bulb_mat, false)





func _hirt_cay_decor(x0: float, x1: float, zf: float, zb: float, cx: float, cz: float, r: RandomNumberGenerator) -> void :
	var w: = x1 - x0
	var d: = zb - zf
	var plank: = Tex.color_mat(Color(0.46, 0.3, 0.17), 0.8)
	var plank2: = Tex.color_mat(Color(0.38, 0.24, 0.13), 0.8)
	var paint: = Tex.color_mat(Color(0.86, 0.7, 0.48), 0.9)
	var beam: = Tex.color_mat(Color(0.3, 0.19, 0.1), 0.8)
	var copper: = Tex.color_mat(Color(0.78, 0.42, 0.22), 0.3, 0.85)
	var brass: = Tex.color_mat(Color(0.85, 0.65, 0.28), 0.25, 0.9)
	var dark: = Tex.color_mat(Color(0.08, 0.08, 0.09), 0.5, 0.3)
	var red: = Tex.color_mat(Color(0.62, 0.1, 0.08), 0.85)
	var cream: = Tex.color_mat(Color(0.95, 0.9, 0.78), 0.9)
	var leaf: = Tex.color_mat(Color(0.2, 0.45, 0.18), 0.9)
	var pot_m: = Tex.color_mat(Color(0.62, 0.3, 0.16), 0.9)
	var glass_tea: = Tex.color_mat(Color(0.7, 0.22, 0.08), 0.15)

	var n_pl: = int(w / 0.3)
	for k in n_pl:
		box(Vector3(0.29, 0.012, d - 0.7), Vector3(x0 + 0.3 + k * 0.3 + 0.15, 0.062, cz), plank if k % 2 == 0 else plank2, false)

	for kz in [[-37.8, 15.6], [-30.0, 15.6]]:
		var kp: = Vector3(kz[0], 0.072, kz[1])
		box(Vector3(4.2, 0.008, 5.6), kp, red, false)
		box(Vector3(3.8, 0.008, 5.2), kp + Vector3(0, 0.002, 0), Tex.color_mat(Color(0.12, 0.16, 0.38), 0.9), false)
		box(Vector3(3.3, 0.008, 4.7), kp + Vector3(0, 0.004, 0), Tex.color_mat(Color(0.7, 0.18, 0.1), 0.9), false)
		for m in 4:
			box(Vector3(0.5, 0.008, 0.5), kp + Vector3(0, 0.006, -1.65 + m * 1.1), Tex.color_mat(Color(0.95, 0.82, 0.45), 0.9), false, PI * 0.25)

	box(Vector3(w - 0.7, 3.25, 0.02), Vector3(cx, 2.75, zb - 0.315), paint, false)
	box(Vector3(0.02, 3.25, d - 0.7), Vector3(x0 + 0.315, 2.75, cz), paint, false)
	box(Vector3(0.02, 3.25, d - 0.7), Vector3(x1 - 0.315, 2.75, cz), paint, false)
	var cini: = [Tex.color_mat(Color(0.12, 0.35, 0.65), 0.3), Tex.color_mat(Color(0.94, 0.94, 0.9), 0.3), Tex.color_mat(Color(0.1, 0.55, 0.55), 0.3)]
	var nb: = int((w - 0.8) / 0.26)
	for k in nb:
		box(Vector3(0.24, 0.24, 0.02), Vector3(x0 + 0.5 + k * 0.26, 1.24, zb - 0.335), cini[k % 3], false)
	var ns: = int((d - 0.8) / 0.26)
	for k in ns:
		box(Vector3(0.02, 0.24, 0.24), Vector3(x0 + 0.335, 1.24, zf + 0.5 + k * 0.26), cini[k % 3], false)
		box(Vector3(0.02, 0.24, 0.24), Vector3(x1 - 0.335, 1.24, zf + 0.5 + k * 0.26), cini[(k + 1) % 3], false)

	for k in 6:
		box(Vector3(w - 0.6, 0.22, 0.18), Vector3(cx, 4.47, zf + 1.4 + k * 2.3), beam, false)
	for fx in [-37.5, -30.5]:
		var fp0: = Vector3(fx, 0, cz)
		box(Vector3(0.04, 0.5, 0.04), fp0 + Vector3(0, 4.33, 0), dark, false)
		cylinder(0.14, 0.12, fp0 + Vector3(0, 4.05, 0), brass)
		for b in 4:
			box(Vector3(0.95, 0.015, 0.16), fp0 + Vector3(0, 4.0, 0), Tex.color_mat(Color(0.35, 0.22, 0.12), 0.7), false, b * PI * 0.25 + 0.3)

	var lamp_spots: = [[-39.0, 13.6], [-36.6, 13.6], [-31.4, 13.6], [-28.6, 13.6], [-39.0, 17.6], [-36.6, 17.6], [-31.4, 17.6], 
		[-28.6, 17.6], [-25.6, 13.6], [-25.6, 17.6], [-41.8, 17.6]]
	for ls in lamp_spots:
		var lp: = Vector3(float(ls[0]), 0, float(ls[1]))
		box(Vector3(0.015, 1.9, 0.015), lp + Vector3(0, 3.55, 0), dark, false)
		cylinder(0.11, 0.26, lp + Vector3(0, 2.5, 0), Tex.color_mat(Color(0.82, 0.55, 0.25), 0.3, 0.6), false, 0.15)
		box(Vector3(0.1, 0.06, 0.1), lp + Vector3(0, 2.36, 0), bulb_mat, false)

	var sb: = Vector3(-38.4, 0, 22.75)   # v0.23.2: soba ofisin arka duvarına alındı
	box(Vector3(0.9, 0.75, 0.6), sb + Vector3(0, 0.45, 0), dark)
	box(Vector3(0.95, 0.04, 0.65), sb + Vector3(0, 0.84, 0), Tex.color_mat(Color(0.25, 0.25, 0.27), 0.4, 0.7), false)
	for lg in [[-0.38, -0.24], [0.38, -0.24], [-0.38, 0.24], [0.38, 0.24]]:
		box(Vector3(0.06, 0.1, 0.06), sb + Vector3(lg[0], 0.05, lg[1]), dark, false)
	box(Vector3(0.3, 0.2, 0.02), sb + Vector3(0, 0.45, -0.31), Tex.emissive_mat(Color(1.0, 0.45, 0.12), 1.6), false)
	cylinder(0.08, 3.5, sb + Vector3(0.25, 2.6, 0.1), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.4, 0.6))
	cylinder(0.12, 0.28, sb + Vector3(-0.2, 1.0, 0), Tex.color_mat(Color(0.72, 0.72, 0.75), 0.3, 0.85))
	cylinder(0.09, 0.2, sb + Vector3(-0.2, 1.24, 0), Tex.color_mat(Color(0.82, 0.82, 0.86), 0.3, 0.85))

	var sd: = Vector3(x0 + 0.68, 0, 17.2)
	box(Vector3(0.7, 0.42, 4.4), sd + Vector3(0, 0.21, 0), plank)
	box(Vector3(0.72, 0.1, 4.4), sd + Vector3(0, 0.47, 0), red, false)
	for k in 4:
		box(Vector3(0.14, 0.42, 0.85), sd + Vector3(-0.22, 0.72, -1.6 + k * 1.07), Tex.color_mat([Color(0.7, 0.12, 0.1), Color(0.12, 0.2, 0.45), Color(0.85, 0.6, 0.15), Color(0.15, 0.4, 0.25)][k], 0.9), false)

	for sh in 2:
		var ry: = 2.55 + sh * 0.65
		box(Vector3(0.28, 0.04, 3.6), Vector3(x0 + 0.47, ry, 17.2), plank2, false)
		for k in 6:
			var kz: = 15.75 + k * 0.58
			if (k + sh) % 3 == 0:
				cylinder(0.12, 0.22, Vector3(x0 + 0.47, ry + 0.13, kz), copper)
			elif (k + sh) % 3 == 1:
				cylinder(0.1, 0.16, Vector3(x0 + 0.47, ry + 0.1, kz), Tex.color_mat(Color(0.75, 0.75, 0.78), 0.3, 0.85))
				cylinder(0.075, 0.12, Vector3(x0 + 0.47, ry + 0.24, kz), Tex.color_mat(Color(0.82, 0.82, 0.86), 0.3, 0.85))
			else:
				cylinder(0.11, 0.03, Vector3(x0 + 0.47, ry + 0.035, kz), brass)
				for g in 3:
					cylinder(0.025, 0.07, Vector3(x0 + 0.47, ry + 0.09, kz - 0.05 + g * 0.05), glass_tea)

	var frames: = [[15.0, 3.2, 0.7, 0.55], [16.0, 3.35, 0.5, 0.65], [16.9, 3.15, 0.6, 0.45], [15.5, 2.55, 0.55, 0.42], [16.6, 2.6, 0.75, 0.5], [17.6, 2.8, 0.5, 0.6]]
	for fr in frames:
		var fpz: float = fr[0]
		var fpy: float = fr[1]
		box(Vector3(0.04, float(fr[3]) + 0.08, float(fr[2]) + 0.08), Vector3(x1 - 0.345, fpy, fpz), beam, false)
		box(Vector3(0.02, float(fr[3]), float(fr[2])), Vector3(x1 - 0.37, fpy, fpz), Tex.color_mat(Color(0.62, 0.5, 0.36).lerp(Color(0.85, 0.75, 0.6), r.randf()), 0.9), false)
	label("1974", Vector3(x1 - 0.385, 2.42, 16.6), 18, Color(0.25, 0.17, 0.1), - PI * 0.5, 0)

	box(Vector3(1.5, 1.0, 0.02), Vector3(-25.2, 3.4, zb - 0.335), Tex.color_mat(Color(0.86, 0.06, 0.08), 0.8), false)
	label("☾★", Vector3(-25.35, 3.4, zb - 0.35), 72, Color(1, 1, 1), PI, 0)
	var mb: = Vector3(-27.6, 2.0, zb - 0.34)
	box(Vector3(1.2, 1.4, 0.04), mb, beam, false)
	box(Vector3(1.08, 1.28, 0.02), mb + Vector3(0, 0, -0.025), Tex.color_mat(Color(0.12, 0.16, 0.13), 0.95), false)
	label("ÇAY ........... 5\nOSMANLI KAHVESİ 15\nORALET ........ 5\nSODA ........ 10\nTOST ......... 25", mb + Vector3(0, 0, -0.04), 15, Color(0.95, 0.95, 0.88), PI, 0)

	var gz: = Vector3(-36.9, 0, zf + 0.75)
	box(Vector3(0.6, 1.0, 0.3), gz + Vector3(0, 0.5, 0), plank, false)
	for k in 3:
		box(Vector3(0.5, 0.3, 0.02), gz + Vector3(0, 0.55 + k * 0.22, -0.16 - k * 0.01), cream, false)
	var ak: = Vector3(-31.0, 0, zf + 0.7)
	cylinder(0.03, 1.8, ak + Vector3(0, 0.9, 0), beam)
	cylinder(0.2, 0.03, ak + Vector3(0, 0.02, 0), beam)
	box(Vector3(0.35, 0.6, 0.12), ak + Vector3(0.12, 1.35, 0), Tex.color_mat(Color(0.25, 0.22, 0.2), 0.9), false)
	for pp in [Vector3(x0 + 0.6, 0, zf + 0.6), Vector3(x1 - 0.6, 0, zf + 0.6), Vector3(-35.6, 0, zb - 0.6), Vector3(x1 - 0.6, 0, zb - 3.4)]:
		cylinder(0.22, 0.4, pp + Vector3(0, 0.2, 0), pot_m, false, 0.26)
		for k in 5:
			box(Vector3(0.08, 0.7 + r.randf() * 0.4, 0.22), pp + Vector3(0, 0.75, 0), leaf, false, k * PI / 5.0)
	for nz in [[-36.4, zf + 0.25], [-31.6, zf + 0.25]]:
		box(Vector3(0.008, 0.5, 0.008), Vector3(nz[0], 2.85, nz[1]), dark, false)
		cylinder(0.09, 0.02, Vector3(nz[0], 2.55, nz[1]), Tex.color_mat(Color(0.1, 0.3, 0.8), 0.2))
		cylinder(0.055, 0.025, Vector3(nz[0], 2.55, nz[1]), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.2))
		cylinder(0.025, 0.03, Vector3(nz[0], 2.55, nz[1]), Tex.color_mat(Color(0.05, 0.1, 0.35), 0.2))

	for t in [[-39.0, 13.6], [-31.4, 17.6], [-28.6, 13.6]]:
		box(Vector3(0.8, 0.008, 0.8), Vector3(float(t[0]), 0.782, float(t[1])), Tex.color_mat(Color(0.75, 0.12, 0.1), 0.9), false, PI * 0.25)
	for t in [[-36.6, 13.6], [-36.6, 17.6], [-31.4, 13.6], [-39.0, 17.6], [-28.6, 17.6]]:
		cylinder(0.05, 0.08, Vector3(float(t[0]) - 0.15, 0.82, float(t[1]) - 0.12), cream)

	for k in 26:
		var bx: = x0 + 0.6 + k * (w - 1.2) / 25.0
		box(Vector3(0.06, 0.08, 0.06), Vector3(bx, 2.95 - absf(sin(k * 0.6)) * 0.12, zf - 1.25), bulb_mat, false)
	box(Vector3(w - 1.0, 0.01, 0.01), Vector3(cx, 3.0, zf - 1.25), dark, false)
	var at: = Vector3(-37.4, 0, zf - 1.6)
	box(Vector3(0.6, 0.9, 0.05), at + Vector3(0, 0.45, -0.12), beam, false, 0.0)
	box(Vector3(0.52, 0.8, 0.02), at + Vector3(0, 0.47, -0.15), Tex.color_mat(Color(0.12, 0.16, 0.13), 0.95), false)
	label("TAVŞAN KANI\nÇAY 5 ₺", at + Vector3(0, 0.55, -0.17), 16, Color(1, 0.95, 0.85), PI, 0)
	for pp in [Vector3(-36.6, 0, zf - 0.35), Vector3(-31.4, 0, zf - 0.35)]:
		cylinder(0.25, 0.5, pp + Vector3(0, 0.25, 0), pot_m, false, 0.3)
		sphere(0.35, pp + Vector3(0, 0.75, 0), leaf)


func _firin_interior(x0: float, x1: float, zf: float, zb: float, cx: float, cz: float, r: RandomNumberGenerator) -> void :
	var brick: = Tex.color_mat(Color(0.55, 0.28, 0.18), 0.9)
	var crust: = Tex.color_mat(Color(0.78, 0.5, 0.22), 0.8)
	var simit: = Tex.color_mat(Color(0.62, 0.36, 0.14), 0.7)

	box(Vector3(3.0, 2.2, 1.6), Vector3(x0 + 2.0, 1.1, zb - 1.1), brick)
	box(Vector3(1.2, 0.6, 0.05), Vector3(x0 + 2.0, 1.0, zb - 1.92), Tex.emissive_mat(Color(1.0, 0.45, 0.1), 2.0), false)
	# v0.58.0: havada duran ekmek küreği yerine fırın ağzının önünde ekmek tezgâhı
	box(Vector3(1.4, 0.85, 0.5), Vector3(x0 + 2.0, 0.42, zb - 2.15), m_wood)
	for k in 4:
		box(Vector3(0.28, 0.12, 0.16), Vector3(x0 + 1.5 + k * 0.33, 0.92, zb - 2.15), Tex.color_mat(Color(0.78, 0.5, 0.22), 0.8), false)

	box(Vector3(0.5, 2.0, 4.0), Vector3(x1 - 0.6, 1.0, cz), m_wood)
	for row in 4:
		for k in 5:
			box(Vector3(0.28, 0.14, 0.6), Vector3(x1 - 0.6, 0.45 + row * 0.42, cz - 1.6 + k * 0.8), crust, false)

	box(Vector3(3.0, 1.0, 0.7), Vector3(cx + 1.0, 0.5, zb - 1.3), m_wood)
	for k in 5:
		cylinder(0.12, 0.04, Vector3(cx - 0.1 + k * 0.45, 1.03, zb - 1.3), simit, false)
	# v0.58.0: camlı vitrin kapının önünü kapatıyordu — tezgâhın yanına, aynı hizaya alındı; içinde simit ve poğaçalar
	var vx: = cx - 1.3
	box(Vector3(1.5, 0.9, 0.7), Vector3(vx, 0.45, zb - 1.3), Tex.color_mat(Color(0.85, 0.85, 0.82), 0.4))
	box(Vector3(1.5, 0.45, 0.65), Vector3(vx, 1.13, zb - 1.3), Tex.color_mat(Color(0.85, 0.92, 0.95, 0.35), 0.05, 0.4), false)
	for k in 4:
		cylinder(0.1, 0.035, Vector3(vx - 0.5 + k * 0.33, 0.95, zb - 1.35), simit, false)
		box(Vector3(0.14, 0.07, 0.1), Vector3(vx - 0.5 + k * 0.33, 1.15, zb - 1.3), crust, false)
	label("SICAK SİMİT · POĞAÇA · EKMEK", Vector3(cx, 3.3, zb - 0.18), 30, Color(0.95, 0.75, 0.35), PI, 6)
	# v0.59.0: fırının ortası boştu — çay-simit masaları, un çuvalları, simit sepeti, fiyat panosu
	for k in 2:
		var tp: = Vector3(cx - 1.6 + k * 2.6, 0, cz + 0.6)
		cylinder(0.42, 0.05, tp + Vector3(0, 0.74, 0), m_wood, false)
		cylinder(0.05, 0.72, tp + Vector3(0, 0.36, 0), Tex.color_mat(Color(0.15, 0.15, 0.16), 0.5), true)
		cylinder(0.035, 0.11, tp + Vector3(0.12, 0.82, 0.05), Tex.color_mat(Color(0.7, 0.2, 0.05, 0.85), 0.1), false)
		cylinder(0.1, 0.03, tp + Vector3(-0.12, 0.79, -0.05), simit, false)
		for a in [0.0, PI]:
			var c: = tp + Vector3(cos(a) * 0.68, 0, 0)
			box(Vector3(0.38, 0.05, 0.38), c + Vector3(0, 0.45, 0), m_wood, false)
			box(Vector3(0.05, 0.45, 0.05), c + Vector3(0, 0.22, 0), Tex.color_mat(Color(0.15, 0.15, 0.16), 0.5), false)
			box(Vector3(0.05, 0.42, 0.36), c + Vector3(cos(a) * 0.18, 0.68, 0), m_wood, false)
	for k in 3:
		box(Vector3(0.5, 0.62, 0.36), Vector3(x0 + 0.65, 0.31, cz - 1.0 + k * 0.5), Tex.color_mat(Color(0.93, 0.9, 0.82), 0.95), false)
	label("UN", Vector3(x0 + 0.65, 0.4, cz + 0.32), 20, Color(0.4, 0.3, 0.2), PI, 1)
	box(Vector3(1.4, 0.8, 0.04), Vector3(cx + 1.0, 2.25, zb - 0.2), Tex.color_mat(Color(0.12, 0.1, 0.08), 0.6), false)
	label("SİMİT 10 ₺\nPOĞAÇA 12 ₺\nEKMEK 6 ₺\nKURABİYE 20 ₺", Vector3(cx + 1.0, 2.25, zb - 0.23), 18, Color(1, 0.88, 0.5), PI, 1)
	points["carsi_firin"] = Vector3(cx + 1.0, 0, zb - 2.3)

func _build_shops() -> void :
	shop(8, 18, 10, "BAKKAL", Color(0.15, 0.45, 0.2), "bakkal", 3)
	shop(20, 31, 10, "BERBER", Color(0.12, 0.25, 0.55), "berber", 4)
	shop(38.5, 50, 10, "ÇARŞI FIRINI", Color(0.62, 0.38, 0.1), "carsi_firin", 2)
	shop(52, 64, 10, "GİYİM", Color(0.35, 0.15, 0.4), "giyim", 4)

	shop(-45, -23, 14, "HIRT ÇAY OCAĞI", Color(0.5, 0.1, 0.06), "cay", 0, 4.6, 4.0)
	safe_zones.append([Vector3(-34, 0, 16.5), 0.0])
	safe_zones.clear()

func _build_home() -> void :


	var zf: = - MAIN_HALF - WALK
	apartment(-26, -14, zf, 11, 5, 1.0, 4, false)

	box(Vector3(1.6, 2.4, 0.12), Vector3(-20, 1.2, zf + 0.06), Tex.color_mat(Color(0.45, 0.28, 0.12), 0.5), false)
	box(Vector3(2.4, 0.15, 1.2), Vector3(-20, 2.7, zf + 0.6), m_concrete, false)
	label("EVİN", Vector3(-20, 3.1, zf + 0.2), 48, Color(1, 0.85, 0.3), 0.0)
	points["home_door"] = Vector3(-20, 0, zf + 1.2)
	points["home_spawn"] = Vector3(-20, 0.2, zf + 1.6)
	points["home_parking"] = Vector3(-27, 0.3, -5.6)
	safe_zones.append([Vector3(-20, 0, zf + 1.5), 4.0])
	shop_labels["Ev"] = points["home_door"]

func _build_park() -> void :
	var r: = Rect2(SIDE_HALF + WALK, -50 + SIDE_HALF + WALK, 70 - 2 * SIDE_HALF - 2 * WALK, 50 - SIDE_HALF - MAIN_HALF - 2 * WALK)
	park_rect = r
	var c: = r.get_center()
	box(Vector3(r.size.x, 0.06, r.size.y), Vector3(c.x, 0.03, c.y), m_grass, false)

	box(Vector3(r.size.x, 0.07, 2.4), Vector3(c.x, 0.04, c.y), m_pave, false)
	box(Vector3(2.4, 0.07, r.size.y), Vector3(c.x, 0.04, c.y), m_pave, false)

	cylinder(3.2, 0.6, Vector3(c.x, 0.3, c.y), Tex.color_mat(Color(0.75, 0.73, 0.7)), true)
	cylinder(2.9, 0.05, Vector3(c.x, 0.58, c.y), Tex.color_mat(Color(0.25, 0.45, 0.6, 0.85), 0.05))
	cylinder(0.3, 1.6, Vector3(c.x, 1.1, c.y), Tex.color_mat(Color(0.75, 0.73, 0.7)), false)

	for k in 18:
		var p: = Vector3(rng.randf_range(r.position.x + 2, r.end.x - 2), 0, rng.randf_range(r.position.y + 2, r.end.y - 2))
		if absf(p.x - c.x) < 3.5 or absf(p.z - c.y) < 3.5:
			continue
		tree(p, rng.randf_range(0.85, 1.25))
	_grass_clumps(r, c)

	for q in 4:
		var a: = q * PI * 0.5 + PI * 0.25
		flower_bed(Vector3(c.x + cos(a) * 5.2, 0.06, c.y + sin(a) * 5.2), 2.0, 2.0)
	for sgn in [-1.0, 1.0]:
		flower_bed(Vector3(c.x + sgn * 9.0, 0.06, c.y + 2.0), 4.0, 1.0, "lale")
		flower_bed(Vector3(c.x + sgn * 9.0, 0.06, c.y - 2.0), 4.0, 1.0, "gul" if sgn > 0 else "sardunya")
	for q in 10:
		bush(Vector3(rng.randf_range(r.position.x + 1, r.end.x - 1), 0.06, (r.position.y + 0.8) if q % 2 == 0 else (r.end.y - 0.8)), rng.randf_range(0.9, 1.3))

	for k in 6:
		var bp: = Vector3(c.x - 14 + k * 5.6, 0, c.y + (2.2 if k % 2 == 0 else -2.2))
		if absf(bp.x - c.x) < 4:
			continue
		var yaw: = 0.0 if k % 2 == 0 else PI
		box(Vector3(2.0, 0.1, 0.55), bp + Vector3(0, 0.48, 0), m_wood, true, yaw)
		seats.append([bp + Vector3(-0.45, 0, 0), PI if k % 2 == 0 else 0.0, "park"])
		seats.append([bp + Vector3(0.45, 0, 0), PI if k % 2 == 0 else 0.0, "park"])
		box(Vector3(2.0, 0.5, 0.08), bp + Vector3(0, 0.8, 0.28 if k % 2 == 0 else -0.28), m_wood, false, yaw)
		box(Vector3(0.1, 0.45, 0.5), bp + Vector3(-0.9, 0.22, 0), m_metal, false)
		box(Vector3(0.1, 0.45, 0.5), bp + Vector3(0.9, 0.22, 0), m_metal, false)

	var sw: = Vector3(c.x + 20, 0, c.y - 8)
	box(Vector3(0.12, 2.6, 0.12), sw + Vector3(-1.5, 1.3, 0), Tex.color_mat(Color(0.9, 0.3, 0.1)))
	box(Vector3(0.12, 2.6, 0.12), sw + Vector3(1.5, 1.3, 0), Tex.color_mat(Color(0.9, 0.3, 0.1)))
	box(Vector3(3.1, 0.12, 0.12), sw + Vector3(0, 2.6, 0), Tex.color_mat(Color(0.9, 0.3, 0.1)), false)
	box(Vector3(0.6, 0.06, 0.3), sw + Vector3(-0.6, 0.6, 0), m_wood, false)
	box(Vector3(0.6, 0.06, 0.3), sw + Vector3(0.6, 0.6, 0), m_wood, false)
	points["park"] = Vector3(c.x, 0, c.y + 4)
	shop_labels["Park"] = Vector3(c.x, 0, c.y)

func _build_street_furniture() -> void :

	var pole: = Tex.color_mat(Color(0.25, 0.27, 0.28), 0.5, 0.6)
	for road in [[0.0, MAIN_HALF, [-1.0, 1.0]], [-50.0, SIDE_HALF, [1.0]], [50.0, SIDE_HALF, [-1.0]], 
			[-100.0, SIDE_HALF, [-1.0]], [-150.0, SIDE_HALF, [1.0]], [-200.0, MAIN_HALF, [-1.0, 1.0]], [-250.0, SIDE_HALF, [1.0]]]:
		var rz: float = road[0]
		var hw: float = road[1]
		for side in road[2]:
			var x: = -94.0 + (8.0 if side < 0 else 0.0)
			while x <= 94.0:
				if _near_intersection_x(x) or (rz == 0.0 and side > 0 and x > 34 and x < 36) or SouthBuilder.blocks_lamp(rz, side, x):
					x += 16.0
					continue
				var z: float = rz + side * (hw + 0.6)
				cylinder(0.09, 6.0, Vector3(x, 3.0, z), pole, true)
				box(Vector3(0.1, 0.1, 1.6), Vector3(x, 6.0, z - side * 0.75), pole, false)
				box(Vector3(0.45, 0.12, 0.3), Vector3(x, 5.92, z - side * 1.5), bulb_mat, false)
				var l: = SpotLight3D.new()
				l.position = Vector3(x, 5.8, z - side * 1.5)
				l.rotation = Vector3( - PI * 0.5, 0, 0)
				l.spot_range = 15.0
				l.spot_angle = 62.0
				l.spot_attenuation = 0.8
				l.light_energy = 0.0
				l.light_color = Color(1.0, 0.78, 0.48)
				l.shadow_enabled = false
				l.distance_fade_enabled = true
				l.distance_fade_begin = 70.0
				l.distance_fade_length = 15.0
				geo_root.add_child(l)
				night_lights.append(l)
				x += 16.0

	var red: = Tex.color_mat(Color(0.8, 0.08, 0.08), 0.5)
	for sign_z in MAIN_Z:
		for x in X_ROADS:
			for s in [-1.0, 1.0]:
				var p: = Vector3(x + SIDE_HALF + 0.5, 0, sign_z + s * (MAIN_HALF + 1.2))
				if x == 0.0 and s > 0:
					p.x = x - SIDE_HALF - 0.5
				cylinder(0.05, 2.4, p + Vector3(0, 1.2, 0), pole, true)
				var disc: = CylinderMesh.new()
				disc.top_radius = 0.38
				disc.bottom_radius = 0.38
				disc.height = 0.04
				disc.radial_segments = 8
				var yaw: = 0.0 if s > 0 else PI
				_batch(disc, Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, PI * 0.5).rotated(Vector3.UP, 0), p + Vector3(0, 2.5, 0)), red)
				label("DUR", p + Vector3(0, 2.5, 0.03 * s), 40, Color.WHITE, 0.0 if s > 0 else PI, 0)

	var bin: = Tex.color_mat(Color(0.25, 0.35, 0.3), 0.6)
	for p in [Vector3(-64.9, 0, 30.0), Vector3(-8, 0, -8.6), Vector3(60, 0, -8.6), Vector3(-50, 0, 51 + 5.2), Vector3(40, 0, -48 + 2.2)]:
		box(Vector3(1.6, 1.2, 0.9), p + Vector3(0, 0.6, 0), bin, true)

	parking_spots = [
		[Vector3(-40, 0.3, 5.6), PI * 0.5], [Vector3(12, 0.3, 5.6), PI * 0.5], [Vector3(55, 0.3, -5.6), - PI * 0.5], 
		[Vector3(-60, 0.3, -5.6), - PI * 0.5], [Vector3(-86, 0.3, 5.6), PI * 0.5], [Vector3(30, 0.3, -5.6), - PI * 0.5], 

		[Vector3(-48, 0.3, -194.4), PI * 0.5], [Vector3(25, 0.3, -194.4), PI * 0.5], [Vector3(52, 0.3, -205.6), - PI * 0.5], 
		[Vector3(-22, 0.3, -205.6), - PI * 0.5], [Vector3(-85, 0.3, -194.4), PI * 0.5], 
	]
	points["blue_car"] = Vector3(-92, 0.3, -5.6)
	points["rustem"] = Vector3(-9.5, 0, 8.6)
	points["courier_targets"] = [Vector3(13, 0, 18), Vector3(25.5, 0, 18), Vector3(58, 0, 18), Vector3(-34, 0, 18), Vector3(30, 0, -55)]

func _build_boundary() -> void :

	var cs: = CollisionShape3D.new()
	var sh: = BoxShape3D.new()
	# v0.24.2: güney sınırında x=0 yolunda Güney Yamacı'na kapı
	sh.size = Vector3(MAP_HALF + 2 - 4.5, 20, 1)
	cs.shape = sh
	cs.position = Vector3(-(MAP_HALF + 2 + 4.5) * 0.5, 10, MAP_Z0 - 0.5)
	_static_body.add_child(cs)
	var cs_b: = CollisionShape3D.new()
	cs_b.shape = sh
	cs_b.position = Vector3((MAP_HALF + 2 + 4.5) * 0.5, 10, MAP_Z0 - 0.5)
	_static_body.add_child(cs_b)
	for s in [-1.0, 1.0]:
		# v0.60.0: batı duvarında z=-50 yolunun ucunda okul kapısı (z -56..-44)
		var segments: Array = [[MAP_Z0 - 2.0, -208.5], [-191.5, -56.0], [-44.0, -8.5], [8.5, MAP_Z1 + 2.0]] if s < 0.0 else [[MAP_Z0 - 2.0, -8.5], [8.5, MAP_Z1 + 2.0]]
		for seg in segments:
			var cs2: = CollisionShape3D.new()
			var sh2: = BoxShape3D.new()
			sh2.size = Vector3(1, 20, seg[1] - seg[0])
			cs2.shape = sh2
			cs2.position = Vector3(s * (MAP_HALF + 0.5), 10, (seg[0] + seg[1]) * 0.5)
			_static_body.add_child(cs2)

	var outer: = Tex.pbr("dirt", Vector3(10, 10, 10), null, 1.0)
	for r in _minus_holes(Rect2(-320, -520, 640, 1000)):   # v0.44.1: rampa boşluğu açık kalsın
		box(Vector3(r.size.x, 1.0, r.size.y), Vector3(r.get_center().x, -0.58, r.get_center().y), outer, false)

	var m_bri: = Tex.pbr("briket", Vector3(2, 2, 2), null, 1.0)
	var m_cap: = Tex.color_mat(Color(0.55, 0.55, 0.53), 0.9)
	var m_wire: = Tex.color_mat(Color(0.12, 0.12, 0.12), 0.5, 0.6)
	var wh: = 4.2
	var zlen: = 100.5 - (MAP_Z0 - 1.0)
	var zc: = (100.5 + MAP_Z0 - 1.0) * 0.5
	for sx in [-1.0, 1.0]:
		var x0: float = sx * (MAP_HALF + 0.75)
		var segments: Array = [[MAP_Z0 - 1.0, -208.5], [-191.5, -56.0], [-44.0, -8.5], [8.5, 100.5]] if sx < 0.0 else [[MAP_Z0 - 1.0, -8.5], [8.5, 100.5]]
		for seg in segments:
			var length: float = seg[1] - seg[0]
			var mid: float = (seg[0] + seg[1]) * 0.5
			box(Vector3(0.5, wh, length), Vector3(x0, wh * 0.5, mid), m_bri, false)
			box(Vector3(0.7, 0.18, length), Vector3(x0, wh + 0.09, mid), m_cap, false)
			for hh in [wh + 0.45, wh + 0.75]:
				box(Vector3(0.04, 0.04, length), Vector3(x0, hh, mid), m_wire, false)
		var zz: = MAP_Z0 + 2.0
		while zz < 100.0:
			var on_road: = false
			for rz in Z_ROADS:
				if absf(zz - rz) < road_hw(rz) + 1.5:
					on_road = true
			if not on_road:
				box(Vector3(0.8, wh + 0.2, 0.8), Vector3(x0 - sx * 0.1, (wh + 0.2) * 0.5, zz), m_bri, false)
				box(Vector3(0.08, 1.0, 0.08), Vector3(x0, wh + 0.6, zz), m_wire, false)
			zz += 8.0
	var xl: = MAP_HALF + 1.0 - 4.5
	for sxw in [-1.0, 1.0]:
		var xc: float = sxw * (MAP_HALF + 1.0 + 4.5) * 0.5
		box(Vector3(xl, wh, 0.5), Vector3(xc, wh * 0.5, MAP_Z0 - 0.75), m_bri, false)
		box(Vector3(xl, 0.18, 0.7), Vector3(xc, wh + 0.09, MAP_Z0 - 0.75), m_cap, false)
		for hh in [wh + 0.45, wh + 0.75]:
			box(Vector3(xl, 0.04, 0.04), Vector3(xc, hh, MAP_Z0 - 0.75), m_wire, false)
	var xx: = - MAP_HALF + 2.0
	while xx < MAP_HALF:
		var on_road2: = false
		for rx in X_ROADS:
			if absf(xx - rx) < SIDE_HALF + 1.5:
				on_road2 = true
		if not on_road2:
			box(Vector3(0.8, wh + 0.2, 0.8), Vector3(xx, (wh + 0.2) * 0.5, MAP_Z0 - 0.65), m_bri, false)
			box(Vector3(0.08, 1.0, 0.08), Vector3(xx, wh + 0.6, MAP_Z0 - 0.75), m_wire, false)
		xx += 8.0

	var m_red: = Tex.color_mat(Color(0.85, 0.1, 0.08), 0.6)
	var m_white: = Tex.color_mat(Color(0.95, 0.95, 0.95), 0.6)
	var ends: Array = []
	for rz in Z_ROADS:
		for sx2 in [-1.0, 1.0]:
			if sx2 > 0.0 and rz == 0.0:
				continue
			if sx2 < 0.0 and (rz == 0.0 or rz == -200.0):
				continue   # v0.24: batıya yol devam ediyor (Batı Tepesi)
			if sx2 < 0.0 and rz == -50.0:
				continue   # v0.60.0: yol Çınaraltı İlkokulu'nun kapısına çıkar
			ends.append([Vector3(sx2 * (MAP_HALF - 1.6), 0, rz), PI * 0.5, road_hw(rz) * 2.0, sx2 * (MAP_HALF + 0.45), - sx2 * PI * 0.5])
	for rx in X_ROADS:
		if rx == 0.0:
			continue   # v0.24.2: Güney Yamacı'na yol açık
		ends.append([Vector3(rx, 0, MAP_Z0 + 1.6), 0.0, SIDE_HALF * 2.0, MAP_Z0 - 0.45, 0.0])
	for e in ends:
		var bp: Vector3 = e[0]
		var yaw: float = e[1]
		var wd: float = e[2] - 1.0
		var n: = int(wd / 1.0)
		for i in n:
			var off: = (i - (n - 1) * 0.5) * 1.0
			var lp: = bp + Vector3(cos(yaw), 0, - sin(yaw)) * off
			box(Vector3(1.0, 0.25, 0.12), lp + Vector3(0, 0.95, 0), m_red if i % 2 == 0 else m_white, false, yaw)
		for side in [-0.5, 0.5]:
			box(Vector3(0.12, 1.1, 0.12), bp + Vector3(cos(yaw), 0, - sin(yaw)) * side * wd + Vector3(0, 0.55, 0), m_white, false, yaw)
		var lpos: Vector3 = Vector3(e[3], 2.4, bp.z) if yaw != 0.0 else Vector3(bp.x, 2.4, e[3])
		label("YOL KAPALI", lpos, 64, Color(0.95, 0.85, 0.15), e[4], 10)

	var k: = 0
	var z: = MAP_Z0 - 84.0
	while z < 262.0:
		for sx in [-1.0, 1.0]:
			if sx > 0.0 and z > -228.0 and z < 118.0:
				continue   # v0.42.2: Doğu bölgesi (x≥100, z −220…115) — dolgu binalar parkın ve yolların içinde duruyordu
			if sx < 0.0 and z > -275.0 and z < 75.0:
				continue   # v0.24: Batı Tepesi bölgesi
			var hh: = rng.randf_range(12, 30)
			var p: = Vector3(sx * (MAP_HALF + 18.0), 0, z)
			box(Vector3(14, hh, 14), p + Vector3(0, hh * 0.5, 0), m_facades[k % m_facades.size()], false)
			k += 1
		z += 17.0
	var x: = - MAP_HALF
	while x <= MAP_HALF:
		var hh2: = rng.randf_range(12, 30)
		box(Vector3(14, hh2, 14), Vector3(x, hh2 * 0.5, MAP_Z0 - 86.0), m_facades[k % m_facades.size()], false)   # v0.24.2: Güney Yamacı'nın ardına

		var hh3: = rng.randf_range(10, 24)
		box(Vector3(14, hh3, 14), Vector3(x, hh3 * 0.5, 258.0), m_facades[(k + 3) % m_facades.size()], false)
		k += 1
		x += 17.0

	for sx3 in [-1.0, 1.0]:
		box(Vector3(36.5, wh, 0.5), Vector3(sx3 * 82.2, wh * 0.5, 240.0), m_bri, false)
		box(Vector3(0.5, wh, 126.0), Vector3(sx3 * 100.45, wh * 0.5, 177.0), m_bri, false)


func _build_details() -> void :
	var wood: = Tex.color_mat(Color(0.35, 0.27, 0.2), 0.9)
	var wire: = Tex.color_mat(Color(0.08, 0.08, 0.08), 0.6)

	for x in X_ROADS:
		var px: float = x + SIDE_HALF + 0.5
		var prev: = Vector3.INF
		var z: = MAP_Z0 + 8.0
		while z <= 92.0:
			if _near_intersection_z(z):
				z += 22.0
				continue
			cylinder(0.12, 8.0, Vector3(px, 4.0, z), wood, true, 0.09)
			box(Vector3(1.2, 0.08, 0.08), Vector3(px, 7.6, z), wood, false)
			if prev != Vector3.INF and absf(prev.z - z) < 30.0:
				for off in [-0.5, 0.5]:
					var mid: = Vector3(px + off, 7.5, (prev.z + z) * 0.5)
					box(Vector3(0.02, 0.02, absf(z - prev.z)), mid, wire, false)
			prev = Vector3(px, 0, z)
			z += 22.0



	var posters: = ["KİRALIK DAİRE\nSahibinden", "KAYIP KEDİ\n\"Pamuk\"", "ÖZEL DERS\nMatematik", "DÜĞÜNÜMÜZE\nDAVETLİSİNİZ", "SATILIK\nPiyano"]
	var used: = 0
	var gorder: Array = ["HIRT", "MAHALLE BİZİM", "SUSMA!", "HIRT HASAN ÖLMEZ", "SEVDA SOKAĞI", "GEL GÖR", "ÇAKALLAR DEFOL", 
		"ÇOCUKLAR ŞAD OLSUN", "BİZİM MAHALLE", "HIRT'IN ÇOCUKLARI"].map( func(t): return GraffitiAtlas.index_of(t))
	for wf in walls_front:
		if rng.randf() > 0.3:
			continue
		var cx: float = wf[0]
		var zf: float = wf[1]
		var fc: float = wf[2]
		var w: float = wf[3]
		var yaw: = 0.0 if fc > 0 else PI
		var half: = -1.0 if rng.randf() < 0.5 else 1.0
		if used % 2 == 0:
			var gi: int = gorder[(used / 2) % gorder.size()]
			var gx: = cx + half * w * 0.25
			graffiti_piece(gi, Vector3(gx, 1.5, zf + fc * 0.02), yaw, minf(w * 0.42, 5.2))
		else:
			var gx2: = cx + half * maxf(2.4, w * 0.25)
			var pp: = Vector3(gx2, 1.55, zf + fc * 0.03)
			box(Vector3(0.6, 0.8, 0.01), pp, Tex.color_mat(Color(0.93, 0.92, 0.85)), false)
			label(posters[rng.randi() % posters.size()], pp + Vector3(0, 0, fc * 0.01), 16, Color(0.1, 0.1, 0.1), yaw, 0)
		used += 1

	hangouts = [Vector3(35, 0, 14), Vector3(35, 0, 30), Vector3(35, 0, 42), Vector3(8, 0, -9.2), Vector3(-8, 0, 8.6), 
		Vector3(62, 0, -42), Vector3(-66, 0, 8.6), Vector3(70 - SIDE_HALF - 1.2, 0, 20)]


func _build_traffic_lights() -> void :
	var pole: = Tex.color_mat(Color(0.2, 0.22, 0.24), 0.5, 0.6)
	var housing: = Tex.color_mat(Color(0.08, 0.08, 0.08), 0.6)
	for axis in ["ana", "yan"]:
		for col in ["red", "yellow", "green"]:
			var c: Color = {"red": Color(1, 0.1, 0.05), "yellow": Color(1, 0.75, 0.1), "green": Color(0.1, 1, 0.3)}[col]
			light_mats[axis + "_" + col] = Tex.emissive_mat(c, 0.0, true)
	for ixz in [[-70.0, 0.0], [0.0, 0.0], [70.0, 0.0], [-70.0, -200.0], [0.0, -200.0], [70.0, -200.0]]:
		var ix: float = ixz[0]
		var iz: float = ixz[1]
		var cx: = SIDE_HALF + 0.7
		var cz: = MAIN_HALF + 0.7

		var heads: = [
			[Vector3(ix - cx, 0, iz - cz), PI * 0.5, "ana"], [Vector3(ix + cx, 0, iz + cz), - PI * 0.5, "ana"], 
			[Vector3(ix + cx, 0, iz - cz), PI, "yan"], [Vector3(ix - cx, 0, iz + cz), 0.0, "yan"], 
		]
		for h in heads:
			var base: Vector3 = h[0]
			cylinder(0.07, 3.4, base + Vector3(0, 1.7, 0), pole, true)
			var yaw: float = h[1]
			var fwd: = Vector3(sin(yaw), 0, cos(yaw))
			var head: = base + Vector3(0, 3.0, 0) + fwd * 0.12
			box(Vector3(0.32, 0.95, 0.25), head, housing, false, yaw)
			var ax: String = h[2]
			var i: = 0
			for col in ["red", "yellow", "green"]:
				box(Vector3(0.18, 0.18, 0.04), head + Vector3(0, 0.28 - i * 0.28, 0) + fwd * 0.13, light_mats[ax + "_" + col], false, yaw)
				i += 1


func light_state(axis: String) -> String:
	var t: = fmod(_light_t, 20.0)
	var main_state: = "green" if t < 8.0 else ("yellow" if t < 10.0 else "red")
	var side_state: = "red" if t < 10.0 else ("green" if t < 18.0 else "yellow")
	return main_state if axis == "ana" else side_state

func update_lights(delta: float) -> void :
	_light_t += delta
	for axis in ["ana", "yan"]:
		var st: = light_state(axis)
		for col in ["red", "yellow", "green"]:
			(light_mats[axis + "_" + col] as StandardMaterial3D).emission_energy_multiplier = 3.0 if col == st else 0.05


## v0.27.4: Apartman altı dükkân cephesi — zemin kat baştan sona vitrin: renkli kaplama, ışıklı iç mekân ve raflar,
## cam vitrin + kayıtlar, ortada cam dükkân kapısı, cephe boyu ışıklı tabela, açılır tente; sağ uçta apartman giriş kapısı.
func shopfront(x0: float, x1: float, zf: float, facing: float, title: String, col: Color) -> void:
	var cx: = (x0 + x1) * 0.5
	var wd: = x1 - x0
	var o: = facing
	var yaw: = 0.0 if facing > 0 else PI
	var frame: = Tex.color_mat(Color(0.1, 0.1, 0.11), 0.4, 0.6)
	var clad: = Tex.color_mat(col.darkened(0.55), 0.55)
	var inner: = Tex.emissive_mat(Color(1.0, 0.93, 0.8), 0.35)
	var glass: = Tex.color_mat(Color(0.55, 0.68, 0.75, 0.28), 0.04, 0.3)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var rdx: = x1 - 0.95 if facing > 0 else x0 + 0.95      # apartman kapısı (sokaktan bakınca sağ uç)
	var gx0: = minf(x0, x1) + (0.45 if facing > 0 else 1.85)
	var gx1: = maxf(x0, x1) - (1.85 if facing > 0 else 0.45)
	var gc: = (gx0 + gx1) * 0.5
	var gw: = gx1 - gx0
	# zemin kat kaplaması (sıvanın önünde, taş subasmanın üstünde)
	box(Vector3(wd, 2.45, 0.08), Vector3(cx, 2.12 - 0.6, zf + o * 0.04), clad, false)
	box(Vector3(wd + 0.04, 0.35, 0.12), Vector3(cx, 0.17, zf + o * 0.06), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.6), false)
	# aydınlık iç mekân + raflar ve ürünler (cama derinlik verir)
	box(Vector3(gw, 2.15, 0.02), Vector3(gc, 1.45, zf + o * 0.09), inner, false)
	var prod: = [col.lightened(0.4), Color(0.9, 0.85, 0.7), col.lightened(0.15), Color(0.75, 0.3, 0.2), Color(0.3, 0.55, 0.75)]
	for sh in 3:
		var sy: = 0.75 + sh * 0.55
		for side in [-1.0, 1.0]:
			var sx0: float = gc + side * 0.95
			var sx1: float = (gx0 + 0.15) if side < 0 else (gx1 - 0.15)
			var sw: = absf(sx1 - sx0)
			if sw < 0.4:
				continue
			var smid: = (sx0 + sx1) * 0.5
			box(Vector3(sw, 0.04, 0.12), Vector3(smid, sy, zf + o * 0.13), Tex.color_mat(Color(0.85, 0.85, 0.85), 0.4), false)
			var nprod: = int(sw / 0.32)
			for k in nprod:
				var ph: = 0.18 + float((k * 7 + sh * 3) % 4) * 0.05
				box(Vector3(0.22, ph, 0.08), Vector3(minf(sx0, sx1) + 0.16 + k * 0.32, sy + 0.02 + ph * 0.5, zf + o * 0.13), Tex.color_mat(prod[(k + sh) % prod.size()], 0.6), false)
	# vitrin camı, kayıtlar, alt/üst profil
	box(Vector3(gw, 2.15, 0.03), Vector3(gc, 1.45, zf + o * 0.2), glass, false)
	box(Vector3(gw + 0.1, 0.08, 0.1), Vector3(gc, 0.38, zf + o * 0.2), frame, false)
	box(Vector3(gw + 0.1, 0.08, 0.1), Vector3(gc, 2.52, zf + o * 0.2), frame, false)
	var nm: = maxi(2, int(gw / 1.7))
	for k in nm + 1:
		var mx: = gx0 + gw * float(k) / nm
		box(Vector3(0.07, 2.15, 0.1), Vector3(mx, 1.45, zf + o * 0.2), frame, false)
	# dükkân kapısı (ortada, kapı etkileşimi burada)
	box(Vector3(1.3, 2.2, 0.12), Vector3(cx, 1.1 + 0.3, zf + o * 0.22), frame, false)
	box(Vector3(1.1, 2.0, 0.04), Vector3(cx, 1.3, zf + o * 0.29), Tex.color_mat(Color(0.35, 0.45, 0.5, 0.5), 0.05, 0.4), false)
	box(Vector3(0.04, 0.5, 0.05), Vector3(cx + 0.38, 1.3, zf + o * 0.33), Tex.color_mat(Color(0.8, 0.8, 0.82), 0.2, 0.9), false)
	box(Vector3(0.36, 0.16, 0.01), Vector3(cx, 1.75, zf + o * 0.32), Tex.emissive_mat(Color(0.1, 0.85, 0.3), 1.2), false)
	label("AÇIK", Vector3(cx, 1.75, zf + o * 0.33), 14, Color.WHITE, yaw, 2)
	box(Vector3(1.6, 0.03, 0.9), Vector3(cx, 0.015, zf + o * 0.55), Tex.color_mat(Color(0.15, 0.15, 0.16), 0.9), false)
	# cephe boyu ışıklı tabela
	box(Vector3(wd - 0.2, 0.62, 0.26), Vector3(cx, 2.82, zf + o * 0.17), Tex.color_mat(col, 0.45))
	box(Vector3(wd - 0.3, 0.05, 0.05), Vector3(cx, 2.48, zf + o * 0.3), Tex.emissive_mat(Color(1.0, 0.95, 0.85), 1.6), false)
	label(title, Vector3(cx, 2.82, zf + o * 0.31), 64, Color(1, 1, 1), yaw, 10)
	# tente (dükkân kısmı boyunca)
	# v0.43.0: eğimli kumaş tente (eskiden yatay şerit kutular)
	Awning.build(self, gx0, gx1, zf + o * 0.24, facing, 2.47, 1.15, 0.42, col.lightened(0.18), Color(0.96, 0.95, 0.92))
	# apartman girişi: ahşap kapı, saçak, numara, zil paneli
	box(Vector3(1.25, 2.35, 0.12), Vector3(rdx, 1.17 + 0.3, zf + o * 0.1), Tex.color_mat(Color(0.82, 0.8, 0.76), 0.6), false)
	box(Vector3(1.0, 2.1, 0.05), Vector3(rdx, 1.35, zf + o * 0.17), Tex.color_mat(Color(0.35, 0.22, 0.12), 0.6), false)
	box(Vector3(1.4, 0.08, 0.6), Vector3(rdx, 2.55, zf + o * 0.35), Tex.color_mat(Color(0.25, 0.25, 0.27), 0.4, 0.5), false)
	box(Vector3(0.14, 0.3, 0.03), Vector3(rdx + 0.62 * (1.0 if facing > 0 else -1.0), 1.35, zf + o * 0.12), Tex.color_mat(Color(0.75, 0.72, 0.6), 0.3, 0.8), false)
	label("No: %d" % (rng.randi_range(1, 60)), Vector3(rdx, 2.32, zf + o * 0.2), 18, Color(0.95, 0.95, 0.95), yaw, 3)
	var l: = OmniLight3D.new()
	l.position = Vector3(gc, 1.6, zf + o * 1.0)
	l.omni_range = 4.5
	l.light_energy = 0.5
	l.light_color = Color(1.0, 0.9, 0.75)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 35.0
	l.distance_fade_length = 10.0
	geo_root.add_child(l)


# ====================================================================== v0.81.0: görüş optimizasyonu
## Uzak ayrıntı (HLOD): dikey/büyük geometri (sınıf "n") her 100 m'lik parçada uzak mesafeden sonra çizilmez; yerine
## o parçadaki büyük nesnelerin (duvar, bina gövdesi, çatı, direk…) yönlendirilmiş kutu vekilleri tek bir örgü olarak
## (tek çizim çağrısı, malzemenin ortalama rengiyle, gölgesiz) çizilir — uzaktaki binalar "küp" olarak görünür.
## Zemin/yol (sınıf "f") ve küçük ayrıntılar (sınıf "d", 60 m) kendi kurallarıyla kalır.
## Engelleyiciler (occlusion): opak, büyük kutular (bina gövdesi, duvar ≥ 2,4 m) parça başına tek ArrayOccluder3D'de
## birleşir; arkasında kalan nesneler çizilmez. Bakış dışı (kamera arkası) nesneler zaten Godot'nun görüş konisi
## ayıklamasıyla çizilmez.
const HLOD_MIN: = 2.0
static var hlod_d: = 170.0
var _hlod: Dictionary = {}        # parça → {v, n, c, i}
var _hlod_details: Array = []     # ayrıntı örgüleri (visibility_range_end = hlod_d)
var _hlod_proxies: Array = []     # vekil örgüler (visibility_range_begin = hlod_d)
var _occ: Dictionary = {}         # parça → {v, i}
var _mat_cols: Dictionary = {}

func _mat_col(mat: Material) -> Color:
	if mat == null:
		return Color(0.6, 0.6, 0.6)
	var id: = mat.get_instance_id()
	if _mat_cols.has(id):
		return _mat_cols[id]
	var c: = Color(0.62, 0.6, 0.57)
	if mat is BaseMaterial3D:
		var bm: BaseMaterial3D = mat
		c = bm.albedo_color
		if bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or c.a < 0.95:
			c = Color(0, 0, 0, 0)   # saydam (cam): vekil yok
		elif bm.albedo_texture != null:
			var img: Image = bm.albedo_texture.get_image()
			if img != null:
				img = img.duplicate()
				if img.is_compressed():
					img.decompress()
				img.resize(1, 1, Image.INTERPOLATE_BILINEAR)
				var tc: = img.get_pixel(0, 0)
				c = Color(c.r * tc.r, c.g * tc.g, c.b * tc.b, 1.0)
	_mat_cols[id] = c
	return c

func _arr_avg_col(arr: Array) -> Color:
	var cs = arr[Mesh.ARRAY_COLOR]
	if cs == null or (cs as PackedColorArray).is_empty():
		return Color(0.6, 0.6, 0.6)
	var pc: PackedColorArray = cs
	var acc: = Color(0, 0, 0, 0)
	var step: = maxi(1, pc.size() / 64)
	var n: = 0
	for k in range(0, pc.size(), step):
		acc += pc[k]
		n += 1
	return Color(acc.r / n, acc.g / n, acc.b / n, 1.0)

const _BOX_FACES: = [[0, 1, 3, 2, Vector3(-1, 0, 0)], [4, 6, 7, 5, Vector3(1, 0, 0)], [0, 4, 5, 1, Vector3(0, -1, 0)],
	[2, 3, 7, 6, Vector3(0, 1, 0)], [0, 2, 6, 4, Vector3(0, 0, -1)], [1, 5, 7, 3, Vector3(0, 0, 1)]]

func _hlod_note(ab: AABB, xform: Transform3D, col: Color) -> void:
	if col.a < 0.5 or Engine.has_meta("zfight_audit"):
		return
	var wsz: = (xform.basis * ab.size).abs()
	if maxf(wsz.x, maxf(wsz.y, wsz.z)) < HLOD_MIN:
		return
	var key: = _chunk_key(xform.origin)
	if not _hlod.has(key):
		_hlod[key] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "i": PackedInt32Array()}
	var b: Dictionary = _hlod[key]
	var v: PackedVector3Array = b["v"]
	var nn: PackedVector3Array = b["n"]
	var cc: PackedColorArray = b["c"]
	var ii: PackedInt32Array = b["i"]
	var corners: = []
	for k in 8:
		corners.append(xform * (ab.position + Vector3(ab.size.x if k & 4 else 0.0, ab.size.y if k & 2 else 0.0, ab.size.z if k & 1 else 0.0)))
	var nb: = xform.basis.inverse().transposed()
	col.a = 1.0
	for f in _BOX_FACES:
		var nrm: Vector3 = (nb * (f[4] as Vector3)).normalized()
		if nrm.y < -0.5:
			continue   # alt yüz görünmez
		var base: = v.size()
		for q in 4:
			v.append(corners[f[q]])
			nn.append(nrm)
			cc.append(col)
		ii.append_array([base, base + 2, base + 1, base, base + 3, base + 2])   # Godot: saat yönü ön yüz
	b["v"] = v
	b["n"] = nn
	b["c"] = cc
	b["i"] = ii

func _hlod_detail(mi: GeometryInstance3D) -> void:
	mi.visibility_range_end = hlod_d
	mi.visibility_range_end_margin = 12.0
	_hlod_details.append(mi)

func _finalize_hlod() -> void:
	for key in _hlod:
		var b: Dictionary = _hlod[key]
		if (b["v"] as PackedVector3Array).is_empty():
			continue
		var arrays: = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = b["v"]
		arrays[Mesh.ARRAY_NORMAL] = b["n"]
		arrays[Mesh.ARRAY_COLOR] = b["c"]
		var u2: = PackedVector2Array()
		u2.resize((b["v"] as PackedVector3Array).size())
		u2.fill(Vector2(0.9, 0.0))
		arrays[Mesh.ARRAY_TEX_UV2] = u2
		arrays[Mesh.ARRAY_INDEX] = b["i"]
		var am: = ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		am.surface_set_material(0, _vc_mat())
		var mi: = MeshInstance3D.new()
		mi.name = "UzakVekil_" + str(key)
		mi.mesh = am
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_begin = hlod_d
		mi.visibility_range_begin_margin = 12.0
		geo_root.add_child(mi)
		_hlod_proxies.append(mi)
	_hlod.clear()

## görüş mesafesi ayarı değişince (Ayarlar → Görüş mesafesi)
func set_hlod_distance(d: float) -> void:
	hlod_d = d
	for mi in _hlod_details:
		if is_instance_valid(mi):
			mi.visibility_range_end = d
	for mi in _hlod_proxies:
		if is_instance_valid(mi):
			mi.visibility_range_begin = d

func _occ_note(size: Vector3, xf: Transform3D, mat: Material) -> void:
	if size.y < 2.4 or maxf(size.x, size.z) < 2.5 or minf(size.x, size.z) < 0.1 or Engine.has_meta("zfight_audit"):
		return
	if not (mat is BaseMaterial3D) or (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or (mat as BaseMaterial3D).albedo_color.a < 0.99:
		return
	var key: = _chunk_key(xf.origin)
	if not _occ.has(key):
		_occ[key] = {"v": PackedVector3Array(), "i": PackedInt32Array()}
	var b: Dictionary = _occ[key]
	var v: PackedVector3Array = b["v"]
	var ii: PackedInt32Array = b["i"]
	# kenarlardan 5 cm içeri: görünen kenar asla yanlışlıkla örtülmesin
	var hs: = Vector3(maxf(0.02, size.x * 0.5 - 0.05), maxf(0.02, size.y * 0.5 - 0.05), maxf(0.02, size.z * 0.5 - 0.05))
	var base: = v.size()
	for k in 8:
		v.append(xf * Vector3(hs.x if k & 4 else -hs.x, hs.y if k & 2 else -hs.y, hs.z if k & 1 else -hs.z))
	for f in _BOX_FACES:
		ii.append_array([base + f[0], base + f[1], base + f[2], base + f[0], base + f[2], base + f[3]])
	b["v"] = v
	b["i"] = ii

func _finalize_occ() -> void:
	for key in _occ:
		var b: Dictionary = _occ[key]
		if (b["v"] as PackedVector3Array).is_empty():
			continue
		var ao: = ArrayOccluder3D.new()
		ao.set_arrays(b["v"], b["i"])
		var oi: = OccluderInstance3D.new()
		oi.name = "Engel_" + str(key)
		oi.occluder = ao
		geo_root.add_child(oi)
	_occ.clear()
