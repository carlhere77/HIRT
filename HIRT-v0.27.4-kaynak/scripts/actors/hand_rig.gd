class_name HandRig
extends RefCounted
## v0.73.0: Blender'da modellenen iskeletli el (assets/el/el_r.glb, el_l.glb — kaynak: el_blender/el_tasarim.py).
## Her glb bir Skeleton3D (bilek, 4 avuç kemiği, 4 parmak x 3 boğum, 3 başparmak kemiği), deri+tırnak kaplı bir mesh
## ve "grip_<ad>" adlı tutuş pozları taşır. Pozlar Blender'da nesnenin gerçek şekline (bıçak sapı, sopa, kabza, bardak,
## simit, direksiyon...) parmaklar değene kadar kapatılarak çözüldü. Oyunda pozlar bir kez okunur ve kemiklere
## yumuşak geçişle (slerp) uygulanır.

const PATHS: = {"r": "res://assets/el/el_r.glb", "l": "res://assets/el/el_l.glb"}
static var _scene: Dictionary = {}     # side -> PackedScene
static var _poses: Dictionary = {}     # side -> {profil: PackedArray[Quaternion] (kemik sırasıyla)}
static var _bones: Dictionary = {}     # side -> PackedStringArray
static var _ok: int = -1

static func available() -> bool:
	if _ok == -1:
		_ok = 1 if ResourceLoader.exists(PATHS["r"]) and ResourceLoader.exists(PATHS["l"]) else 0
	return _ok == 1

static func _load(side: String) -> void:
	if _scene.has(side):
		return
	var ps: PackedScene = load(PATHS[side])
	_scene[side] = ps
	var inst: Node = ps.instantiate()
	var sk: Skeleton3D = inst.find_children("*", "Skeleton3D", true, false)[0]
	var names: = PackedStringArray()
	for i in sk.get_bone_count():
		names.append(sk.get_bone_name(i))
	_bones[side] = names
	var poses: = {}
	var ap: AnimationPlayer = null
	var aps: = inst.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		ap = aps[0]
	if ap != null:
		for an in ap.get_animation_list():
			if not String(an).begins_with("grip_"):
				continue
			var anim: Animation = ap.get_animation(an)
			var arr: Array = []
			for i in sk.get_bone_count():
				arr.append(sk.get_bone_pose_rotation(i))
			for t in anim.get_track_count():
				if anim.track_get_type(t) != Animation.TYPE_ROTATION_3D or anim.track_get_key_count(t) == 0:
					continue
				var bn: = String(anim.track_get_path(t).get_concatenated_subnames())
				var bi: = sk.find_bone(bn)
				if bi >= 0:
					arr[bi] = anim.track_get_key_value(t, 0)
			poses[String(an).substr(5)] = arr
	_poses[side] = poses
	inst.free()

static func has_pose(side: String, profile: String) -> bool:
	_load(side)
	return (_poses[side] as Dictionary).has(profile)

static func pose(side: String, profile: String) -> Array:
	_load(side)
	var p: Dictionary = _poses[side]
	return p.get(profile, p.get("relax", []))

## el kökü düğümüne eli ekler; dönen sözlük: {"skel": Skeleton3D, "mesh": MeshInstance3D, "cur": Array[Quaternion]}
static func attach(side: String, hroot: Node3D, skin: Material, skin_color: Color) -> Dictionary:
	_load(side)
	var inst: Node3D = (_scene[side] as PackedScene).instantiate()
	inst.name = "El_" + side.to_upper()
	for ap in inst.find_children("*", "AnimationPlayer", true, false):
		ap.free()
	hroot.add_child(inst)
	var sk: Skeleton3D = inst.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = inst.find_children("*", "MeshInstance3D", true, false)[0]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	mi.visibility_range_end = 40.0
	var nail: = StandardMaterial3D.new()
	nail.albedo_color = skin_color.lerp(Color(1.0, 0.86, 0.84), 0.45)
	nail.roughness = 0.28
	for i in mi.mesh.get_surface_count():
		var m: Material = mi.mesh.surface_get_material(i)
		var nm: = m.resource_name if m != null else ""
		mi.set_surface_override_material(i, nail if nm.contains("tirnak") else skin)
	var cur: Array = (pose(side, "relax") as Array).duplicate()
	for i in cur.size():
		sk.set_bone_pose_rotation(i, cur[i])
	return {"skel": sk, "mesh": mi, "cur": cur, "mid2": sk.find_bone("orta_2")}

## hedef poza doğru yumuşak geçiş (k: 0..1)
static func blend(rig: Dictionary, side: String, profile: String, k: float, wiggle: Dictionary = {}) -> void:
	var tgt: Array = pose(side, profile)
	var cur: Array = rig["cur"]
	var sk: Skeleton3D = rig["skel"]
	for i in mini(cur.size(), tgt.size()):
		var q: Quaternion = (cur[i] as Quaternion).slerp(tgt[i], k)
		cur[i] = q
		if wiggle.has(i):
			q = q * (wiggle[i] as Quaternion)
		sk.set_bone_pose_rotation(i, q)

static func bone_index(side: String, name: String) -> int:
	_load(side)
	return (_bones[side] as PackedStringArray).find(name)

static func bone_world(rig: Dictionary, idx: int) -> Vector3:
	var sk: Skeleton3D = rig["skel"]
	return sk.global_transform * sk.get_bone_global_pose(idx).origin
