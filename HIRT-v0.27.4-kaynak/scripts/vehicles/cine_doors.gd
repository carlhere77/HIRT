class_name CineDoors
extends RefCounted
## v0.77.0: sinematik için açılır kapılı araç gövdesi.
## Aracın kendi gövde örgüsü dikiş çizgilerinden (ön ve arka kapı) kesilir: gövde kapı boşluklu kalır,
## kapı panelleri ön kenarlarındaki menteşeden dönen ayrı parçalar olur (iç yüzü döşeme renginde, kalınlıklı).
## Normaller ve malzemeler aracın kendi örgüsünden birebir taşınır. Yalnız sinematikte kullanılır.

const OPEN_ANG: = 1.12   # ~64°
const THICK: = 0.04

## kapı: [taraf (-1 sol/sürücü, +1 sağ), z0, z1] — araç uzayı (ön = -Z), bavyera dikiş çizgileri
static func _door_defs(model_id: String) -> Dictionary:
	var d: = CarModels.def(model_id)
	var L: float = d["L"]
	var cab: Array = d["cabin"]
	var ws: float = cab[0]
	var tb: float = cab[3]
	var z_a: = - L * 0.5 + (ws + 0.015) * L
	var z_b: = - L * 0.5 + ((ws + tb) * 0.5 + 0.03) * L
	var rear_axle: = - L * 0.5 + float(d["foh"]) + float(d["wb"])
	var z_c: = rear_axle - float(d["wr"]) - 0.12
	var out: = {"on_sol": [-1.0, z_a, z_b], "on_sag": [1.0, z_a, z_b]}
	if d["sinif"] != "super" and z_c > z_b + 0.35:
		out["arka_sol"] = [-1.0, z_b, z_c]
		out["arka_sag"] = [1.0, z_b, z_c]
	return out

static func _classify(c: Vector3, n: Vector3, surf: String, defs: Dictionary, belt: float, lo: Vector3, hi: Vector3) -> String:
	if surf in ["interior", "head", "tail", "plate", "plate_tr", "glass"]:
		return ""
	# üçgenin tamamı bandın içinde olmalı: kesik kenar dörtgen sıraları boyunca düz kalır (testere dişi olmaz)
	if lo.y < 0.33 or hi.y > belt + 0.004:
		return ""
	for key in defs:
		var dd: Array = defs[key]
		var sd: float = dd[0]
		if lo.z < float(dd[1]) - 0.004 or hi.z > float(dd[2]) + 0.004:
			continue
		if c.x * sd >= 0.78 and n.x * sd >= -0.1:
			return key
		if c.x * sd >= 0.40 and n.x * sd >= 0.15 and absf(n.y) <= 0.72:
			return key
	return ""

static func attach(car: Node3D) -> bool:
	if car == null or not is_instance_valid(car):
		return false
	if car.has_meta("cine_doors"):
		return true
	var body_mi: MeshInstance3D = car.get("_body_mi")
	if body_mi == null or body_mi.mesh == null or not (body_mi.mesh is ArrayMesh):
		return false
	var mid: = str(car.get("model_id"))
	var defs: = _door_defs(mid)
	var src: ArrayMesh = body_mi.mesh
	if src.get_surface_count() != CarModels.SURF.size():
		return false
	var d: = CarModels.def(mid)
	var belt: float = minf(float(CarModels._interp(d["belt"], 0.35)), float(CarModels._interp(d["belt"], 0.6))) - 0.03
	# her yüzey için: gövde üçgenleri + kapı üçgenleri
	var body_st: = {}
	var door_st: = {}
	for key in defs:
		door_st[key] = {}
	var hinge: = {}
	for key in defs:
		var dd: Array = defs[key]
		hinge[key] = Vector3(float(dd[0]) * float(d["W"]) * 0.5, 0.0, float(dd[1]))
	for si in src.get_surface_count():
		var surf: String = CarModels.SURF[si]
		var arr: Array = src.surface_get_arrays(si)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var tri_n: int = (idx.size() if idx.size() > 0 else vs.size()) / 3
		for t in tri_n:
			var i0: int = idx[t * 3] if idx.size() > 0 else t * 3
			var i1: int = idx[t * 3 + 1] if idx.size() > 0 else t * 3 + 1
			var i2: int = idx[t * 3 + 2] if idx.size() > 0 else t * 3 + 2
			var a: = vs[i0]
			var b: = vs[i1]
			var c: = vs[i2]
			var fn: = (c - a).cross(b - a)
			if fn.length_squared() < 1e-12:
				fn = ns[i0]
			fn = fn.normalized()
			if fn.dot(ns[i0] + ns[i1] + ns[i2]) < 0.0:
				fn = - fn
			var lo: = Vector3(minf(a.x, minf(b.x, c.x)), minf(a.y, minf(b.y, c.y)), minf(a.z, minf(b.z, c.z)))
			var hi: = Vector3(maxf(a.x, maxf(b.x, c.x)), maxf(a.y, maxf(b.y, c.y)), maxf(a.z, maxf(b.z, c.z)))
			var key: = _classify((a + b + c) / 3.0, fn, surf, defs, belt, lo, hi)
			var tgt: Dictionary = body_st if key == "" else door_st[key]
			if not tgt.has(surf):
				tgt[surf] = [[], [], [], []]
			var off: = Vector3.ZERO if key == "" else - (hinge[key] as Vector3)
			for ii in [i0, i1, i2]:
				(tgt[surf][0] as Array).append(vs[ii] + off)
				(tgt[surf][1] as Array).append(ns[ii])
				if uvs.size() > 0:
					(tgt[surf][2] as Array).append(uvs[ii])
				if cols.size() > 0:
					(tgt[surf][3] as Array).append(cols[ii])
	var holder: = Node3D.new()
	holder.name = "SinematikGovde"
	body_mi.get_parent().add_child(holder)
	holder.transform = body_mi.transform
	var bm: = MeshInstance3D.new()
	bm.name = "GovdeBosluklu"
	bm.mesh = _build(body_st, car, bm)
	holder.add_child(bm)
	var doors: = {}
	for key in defs:
		if (door_st[key] as Dictionary).is_empty():
			continue
		var dd: Array = defs[key]
		var sd: float = dd[0]
		# iç yüz: panel içe doğru THICK kaydırılır, ters sarımlı, döşeme malzemesi
		var inner_v: = []
		var inner_n: = []
		for surf in door_st[key]:
			var pv: Array = door_st[key][surf][0]
			var pn: Array = door_st[key][surf][1]
			var tcount: int = pv.size() / 3
			for t in tcount:
				for j in [0, 2, 1]:
					inner_v.append(pv[t * 3 + j] + Vector3( - sd * THICK, 0, 0))
					inner_n.append(- pn[t * 3 + j])
		if not (door_st[key] as Dictionary).has("interior"):
			door_st[key]["interior"] = [[], [], [], []]
		(door_st[key]["interior"][0] as Array).append_array(inner_v)
		(door_st[key]["interior"][1] as Array).append_array(inner_n)
		var piv: = Node3D.new()
		piv.name = "kapi_" + key
		piv.position = hinge[key]
		holder.add_child(piv)
		var dm: = MeshInstance3D.new()
		dm.mesh = _build(door_st[key], car, dm)
		piv.add_child(dm)
		doors[key] = piv
	body_mi.visible = false
	car.set_meta("cine_doors", {"holder": holder, "doors": doors})
	return true

static func _build(parts: Dictionary, car: Node3D, mi: MeshInstance3D) -> ArrayMesh:
	var am: = ArrayMesh.new()
	var mats: Array = []
	for surf in CarModels.SURF:
		if not parts.has(surf):
			continue
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		var pp: Array = parts[surf]
		if (pp[0] as Array).is_empty():
			continue
		arr[Mesh.ARRAY_VERTEX] = PackedVector3Array(pp[0])
		arr[Mesh.ARRAY_NORMAL] = PackedVector3Array(pp[1])
		if (pp[2] as Array).size() == (pp[0] as Array).size():
			arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array(pp[2])
		if (pp[3] as Array).size() == (pp[0] as Array).size():
			arr[Mesh.ARRAY_COLOR] = PackedColorArray(pp[3])
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mats.append(_mat_for(car, surf))
	for i in mats.size():
		am.surface_set_material(i, mats[i])
	return am

static func _mat_for(car: Node3D, key: String) -> Material:
	match key:
		"paint":
			return car.get("_paint_mat")
		"head":
			return car.get("_head_mat")
		"tail":
			return car.get("_tail_mat")
	return CarModels.shared(key)

## Kapı açıklığı 0 (kapalı) .. 1 (tam açık). key: "on_sol", "on_sag", "arka_sol", "arka_sag"
static func set_open(car: Node3D, key: String, k: float) -> void:
	if car == null or not is_instance_valid(car) or not car.has_meta("cine_doors"):
		return
	var info: Dictionary = car.get_meta("cine_doors")
	var piv: Node3D = (info["doors"] as Dictionary).get(key)
	if piv == null:
		return
	var sd: = -1.0 if key.ends_with("sol") else 1.0
	piv.rotation.y = sd * OPEN_ANG * clampf(k, 0.0, 1.0)

static func detach(car: Node3D) -> void:
	if car == null or not is_instance_valid(car) or not car.has_meta("cine_doors"):
		return
	var info: Dictionary = car.get_meta("cine_doors")
	var h: Node = info["holder"]
	if is_instance_valid(h):
		h.queue_free()
	var body_mi: MeshInstance3D = car.get("_body_mi")
	if body_mi != null:
		body_mi.visible = true
	car.remove_meta("cine_doors")
