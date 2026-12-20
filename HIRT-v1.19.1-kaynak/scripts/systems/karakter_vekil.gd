extends RefCounted
class_name KarakterVekil






const YAKIN: = 12.0
const PAY: = 1.5

var model: Node3D
var iskelet: Skeleton3D
var vekil: MeshInstance3D
var kemik_dugum: Array = []
var detay: Array = []
var imza: = 0

static func _imza(m: Node3D) -> int:
	var h: = 0
	for g in m.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = g
		if mi.has_meta("vekil_kendi") or not mi.visible:
			continue
		h = h * 31 + (mi.mesh.get_instance_id() if mi.mesh != null else 0) % 1000003
		for i in (mi.mesh.get_surface_count() if mi.mesh != null else 0):
			var mt: = mi.get_surface_override_material(i)
			if mt != null:
				h = h * 7 + mt.get_instance_id() % 1000003
	return h


func kur(m: Node3D, uzak: float) -> bool:
	model = m
	var parcalar: Array = []
	for g in m.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = g
		if mi.has_meta("vekil_kendi") or mi.mesh == null or not mi.is_visible_in_tree():
			continue
		if mi.skin != null or mi.get_parent() is Skeleton3D:
			continue
		parcalar.append(mi)
	if parcalar.size() < 3:
		return false
	var m_inv: = m.global_transform.affine_inverse()
	var kemik_ix: = {}

	var gruplar: = {}
	for mi in parcalar:
		var eklem: Node3D = mi.get_parent() as Node3D
		if eklem == null:
			continue
		if not kemik_ix.has(eklem):
			kemik_ix[eklem] = kemik_dugum.size()
			kemik_dugum.append(eklem)
		var kb: int = kemik_ix[eklem]
		var yerel: Transform3D = eklem.global_transform.affine_inverse() * mi.global_transform
		var nb: = yerel.basis.inverse().transposed()
		for si in mi.mesh.get_surface_count():
			if mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).surface_get_primitive_type(si) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var mt: Material = mi.get_surface_override_material(si)
			if mt == null: mt = mi.material_override
			if mt == null: mt = mi.mesh.surface_get_material(si)
			var renk: = Color.WHITE
			var anahtar: = "duz"
			var vcol: = false
			if mt is StandardMaterial3D:
				var sm: StandardMaterial3D = mt
				vcol = sm.vertex_color_use_as_albedo
				if sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					anahtar = "seffaf%d" % sm.get_instance_id()
				elif sm.albedo_texture != null:
					anahtar = "doku%d_%s" % [sm.albedo_texture.get_instance_id(), sm.albedo_color.to_html()]
				else:
					renk = sm.albedo_color
			elif mt != null:
				anahtar = "diger%d" % mt.get_instance_id()
			if not gruplar.has(anahtar):
				gruplar[anahtar] = {"mat": mt, "v": PackedVector3Array(), "n": PackedVector3Array(), "uv": PackedVector2Array(), 
					"c": PackedColorArray(), "b": PackedInt32Array(), "w": PackedFloat32Array(), "i": PackedInt32Array()}
			var gr: Dictionary = gruplar[anahtar]
			var arr: Array = mi.mesh.surface_get_arrays(si)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var ns = arr[Mesh.ARRAY_NORMAL]
			var uvs = arr[Mesh.ARRAY_TEX_UV]
			var cs = arr[Mesh.ARRAY_COLOR]
			var ix = arr[Mesh.ARRAY_INDEX]
			var taban: int = (gr["v"] as PackedVector3Array).size()
			for k in vs.size():
				gr["v"].append(yerel * vs[k])
				gr["n"].append((nb * ns[k]).normalized() if ns != null and ns.size() > k else Vector3.UP)
				gr["uv"].append(uvs[k] if uvs != null and uvs.size() > k else Vector2.ZERO)
				var c: = renk
				if vcol and cs != null and cs.size() > k:
					c = c * cs[k]
				gr["c"].append(c)
				gr["b"].append_array([kb, 0, 0, 0])
				gr["w"].append_array([1.0, 0.0, 0.0, 0.0])
			if ix != null and ix.size() > 0:
				for k in ix.size():
					gr["i"].append(taban + ix[k])
			else:
				for k in vs.size():
					gr["i"].append(taban + k)
		detay.append(mi)
	if kemik_dugum.is_empty() or gruplar.is_empty():
		return false
	var am: = ArrayMesh.new()
	for anahtar in gruplar:
		var gr: Dictionary = gruplar[anahtar]
		var a: = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = gr["v"]
		a[Mesh.ARRAY_NORMAL] = gr["n"]
		a[Mesh.ARRAY_TEX_UV] = gr["uv"]
		a[Mesh.ARRAY_COLOR] = gr["c"]
		a[Mesh.ARRAY_BONES] = gr["b"]
		a[Mesh.ARRAY_WEIGHTS] = gr["w"]
		a[Mesh.ARRAY_INDEX] = gr["i"]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mat: Material = gr["mat"]
		if anahtar == "duz":
			mat = _duz_mat()
		elif mat is StandardMaterial3D and anahtar.begins_with("doku"):
			var sm: StandardMaterial3D = (mat as StandardMaterial3D).duplicate()
			sm.vertex_color_use_as_albedo = false
			mat = sm
		am.surface_set_material(am.get_surface_count() - 1, mat)
	am.set_meta("lod_yok", true)
	iskelet = Skeleton3D.new()
	iskelet.set_meta("vekil_kendi", true)
	var skin: = Skin.new()
	for i in kemik_dugum.size():
		iskelet.add_bone("k%d" % i)
		skin.add_bind(i, Transform3D.IDENTITY)
	m.add_child(iskelet)
	vekil = MeshInstance3D.new()
	vekil.set_meta("vekil_kendi", true)
	vekil.set_meta("mobil_ok", true)
	vekil.mesh = am
	vekil.skin = skin
	iskelet.add_child(vekil)
	vekil.skeleton = NodePath("..")
	vekil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vekil.visibility_range_begin = YAKIN
	vekil.visibility_range_begin_margin = PAY
	vekil.visibility_range_end = uzak
	vekil.visibility_range_end_margin = 2.0

	vekil.extra_cull_margin = 1.0
	for mi in detay:
		var d: MeshInstance3D = mi
		d.visibility_range_end = YAKIN
		d.visibility_range_end_margin = PAY
	imza = _imza(m)
	guncelle()
	return true

static var _dm: StandardMaterial3D
static func _duz_mat() -> StandardMaterial3D:
	if _dm == null:
		_dm = StandardMaterial3D.new()
		_dm.vertex_color_use_as_albedo = true
		_dm.roughness = 0.8
	return _dm


func guncelle() -> void :
	if iskelet == null or not is_instance_valid(iskelet):
		return
	var inv: = model.global_transform.affine_inverse()
	for i in kemik_dugum.size():
		var n: Node3D = kemik_dugum[i]
		if not is_instance_valid(n):
			continue
		var t: = inv * n.global_transform
		iskelet.set_bone_pose_position(i, t.origin)
		iskelet.set_bone_pose_rotation(i, t.basis.get_rotation_quaternion())
		iskelet.set_bone_pose_scale(i, t.basis.get_scale())


func sok(uzak: float) -> void :
	for mi in detay:
		if is_instance_valid(mi):
			(mi as MeshInstance3D).visibility_range_end = uzak
			(mi as MeshInstance3D).visibility_range_end_margin = 0.0
	if iskelet != null and is_instance_valid(iskelet):
		iskelet.queue_free()
	iskelet = null
	vekil = null
	detay.clear()
	kemik_dugum.clear()
