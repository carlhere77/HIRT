class_name MobilOpt
extends Node









const UCAK_TRI: = 6000
const KUCUK: = 2.6
const KUCUK_MESAFE: = 38.0
const KARAKTER_MESAFE: = 45.0
const ARAC_MESAFE: = 70.0
const MENZIL_CARPAN: = 0.65

static var _lod_cache: Dictionary = {}
var main: Node
var aktif: = false
var _kuyruk: Array = []
var _islenen: = 0
var lod_uretilen: = 0
var _hepsi: Array = []
var _tara_i: = 0

func setup(m: Node) -> void :
	main = m
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Settings.mobil_aktif():
		ac()
	else:
		masaustu_ac()

# ---------------------------------------------------------------- masaüstü (Windows) mesafe kırpma
## Masaüstünde karakterler ve araçlar uzakta çizilmez (görünmez mesafeden sonra), minik nesnelerin gölgesi kapanır.
## LOD'lar içe aktarmada / önceden pişirilmiş .res'lerde hazır; burada çalışma anında LOD üretilmez (takılma olmasın).
const MS_KARAKTER: = 130.0
const MS_ARAC: = 280.0
const MS_MINIK: = 0.7
const MS_LOD_TRI: = 1200
var masaustu: = false
var ms_islenen: = 0
var _ms_kar: Array = []
var _ms_scope: = false

## Dürbünle nişan alınırken (Bora 320 m) uzak karakterler kaybolmasın: kırpma geçici olarak kalkar.
func _ms_durbun() -> void :
	var sc: bool = main.get("cam") != null and bool(main.cam.get("scoped"))
	if sc == _ms_scope:
		return
	_ms_scope = sc
	var i: = _ms_kar.size() - 1
	while i >= 0:
		var gi: Variant = _ms_kar[i]
		if not is_instance_valid(gi):
			_ms_kar.remove_at(i)
		else:
			if sc:
				gi.set_meta("ms_menzil", gi.visibility_range_end)
				gi.visibility_range_end = 0.0
			elif gi.has_meta("ms_menzil"):
				gi.visibility_range_end = float(gi.get_meta("ms_menzil"))
		i -= 1

func masaustu_ac() -> void :
	if masaustu:
		return
	masaustu = true
	get_tree().node_added.connect(_eklendi_ms)
	var yig: Array = [main]
	while not yig.is_empty():
		var n: Node = yig.pop_back()
		for ch in n.get_children():
			yig.append(ch)
		_isle_ms(n)

func _eklendi_ms(n: Node) -> void :
	if n is GeometryInstance3D and not aktif:
		_isle_ms.call_deferred(n)

func _isle_ms(n: Node) -> void :
	if aktif or not is_instance_valid(n) or not (n is GeometryInstance3D) or not n.is_inside_tree():
		return
	var gi: GeometryInstance3D = n
	if gi.has_meta("ms_ok"):
		return
	gi.set_meta("ms_ok", true)
	if _oyuncuya_ait(gi):
		return
	var tur: = _tur(gi)
	if tur == "karakter":
		_menzil(gi, MS_KARAKTER)
		gi.visibility_range_end_margin = 8.0
		_ms_kar.append(gi)
	elif tur == "arac":
		_menzil(gi, MS_ARAC)
		gi.visibility_range_end_margin = 12.0
	else:
		return
	var boy: = gi.get_aabb().size.length() * _olcek(gi)
	if boy < MS_MINIK and gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ms_islenen += 1
	if gi is MeshInstance3D:
		_lod_kontrol(gi, MS_LOD_TRI)

func ac() -> void :
	if aktif:
		return
	aktif = true
	get_viewport().mesh_lod_threshold = 14.0 if Settings.mobil60() else 8.0
	if main.has_method("apply_npc_density"):
		main.apply_npc_density()
	get_tree().node_added.connect(_eklendi)

	var yig: Array = [main]
	while not yig.is_empty():
		var n: Node = yig.pop_back()
		for ch in n.get_children():
			yig.append(ch)
		_isle(n)

func _eklendi(n: Node) -> void :
	if n is GeometryInstance3D:

		_isle.call_deferred(n)

func _isle(n: Node) -> void :
	if not is_instance_valid(n) or not (n is GeometryInstance3D) or not n.is_inside_tree():
		return
	var gi: GeometryInstance3D = n
	if gi.has_meta("mobil_ok"):
		return
	gi.set_meta("mobil_ok", true)
	if _oyuncuya_ait(gi):
		return
	var boy: = gi.get_aabb().size.length() * _olcek(gi)
	var tur: = _tur(gi)
	var k60: = 0.62 if Settings.mobil60() else 1.0
	if tur == "karakter":
		_menzil(gi, KARAKTER_MESAFE * k60)
		if Settings.mobil60():
			gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif tur == "arac":
		_menzil(gi, ARAC_MESAFE * k60)
	elif gi.visibility_range_end > 0.0:
		gi.visibility_range_end *= MENZIL_CARPAN * (0.8 if Settings.mobil60() else 1.0)
	elif boy < KUCUK:
		gi.visibility_range_end = KUCUK_MESAFE * k60
	if boy < KUCUK and gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if gi is MeshInstance3D or gi is MultiMeshInstance3D:
		_hepsi.append(gi)
		_lod_kontrol(gi)


func _lod_kontrol(gi: GeometryInstance3D, esik_ms: int = 0) -> void :
	var me: Mesh = _mesh_al(gi)
	if not (me is ArrayMesh) or me.has_meta("lod_uretildi") or me.has_meta("lod_yok") or _kuyruk.has(gi):
		return
	var id: = me.get_instance_id()
	if _lod_cache.has(id):
		_mesh_tak(gi, _lod_cache[id])
	else:
		var tri: = _ucgen(me)
		var esik: = 400 if gi is MultiMeshInstance3D else UCAK_TRI
		if esik_ms > 0:
			esik = esik_ms
		if tri > esik:
			_kuyruk.append(gi)
			gi.set_meta("mobil_tri", tri * (maxi(1, (gi as MultiMeshInstance3D).multimesh.instance_count) if gi is MultiMeshInstance3D else 1))
			return
		me.set_meta("lod_yok", true)

func _mesh_al(gi: GeometryInstance3D) -> Mesh:
	if gi is MeshInstance3D:
		return (gi as MeshInstance3D).mesh
	if gi is MultiMeshInstance3D and (gi as MultiMeshInstance3D).multimesh != null:
		return (gi as MultiMeshInstance3D).multimesh.mesh
	return null

func _mesh_tak(gi: GeometryInstance3D, me: Mesh) -> void :
	if gi is MeshInstance3D:
		(gi as MeshInstance3D).mesh = me
	elif gi is MultiMeshInstance3D and (gi as MultiMeshInstance3D).multimesh != null:
		(gi as MultiMeshInstance3D).multimesh.mesh = me

func _menzil(gi: GeometryInstance3D, m: float) -> void :
	gi.visibility_range_end = m if gi.visibility_range_end <= 0.0 else minf(gi.visibility_range_end, m)

func _olcek(gi: Node3D) -> float:
	var b: = gi.global_transform.basis
	return maxf(b.x.length(), maxf(b.y.length(), b.z.length()))

func _oyuncuya_ait(n: Node) -> bool:
	var p: = n
	while p != null and p != main:
		if p == main.player:
			return true
		if main.get("kasa_modu") != null and p == main.kasa_modu:
			return true
		p = p.get_parent()
	return false

func _tur(n: Node) -> String:
	var p: = n.get_parent()
	var adim: = 0
	while p != null and p != main and adim < 8:
		var sc: Script = p.get_script()
		if sc != null:
			var yol: String = sc.resource_path
			if yol.ends_with("car.gd"):
				return "arac"
			if yol.ends_with("npc.gd") or yol.ends_with("gang_member.gd") or yol.ends_with("officer.gd") or yol.ends_with("isletme_kisi.gd") or yol.ends_with("cat.gd") or yol.ends_with("indoor_person.gd") or yol.ends_with("sanayi_usta.gd") or yol.ends_with("ruzgar_dog.gd") or yol.ends_with("asker.gd"):
				return "karakter"
		p = p.get_parent()
		adim += 1
	return ""

static func _ucgen(me: Mesh) -> int:
	var t: = 0
	for si in me.get_surface_count():
		var arr: Array = me.surface_get_arrays(si)
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		t += idx.size() / 3 if idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return t

static func _lodlu(me: ArrayMesh) -> bool:
	return me.has_meta("lod_uretildi")


static func lod_uret(me: ArrayMesh) -> ArrayMesh:
	var key: = me.get_instance_id()
	if _lod_cache.has(key):
		return _lod_cache[key]
	if me.get_blend_shape_count() > 0:
		_lod_cache[key] = me
		return me
	var im: = ImporterMesh.new()
	for si in me.get_surface_count():
		var arr: Array = me.surface_get_arrays(si)
		if arr[Mesh.ARRAY_NORMAL] == null or arr[Mesh.ARRAY_INDEX] == null:
			_lod_cache[key] = me
			return me
		im.add_surface(me.surface_get_primitive_type(si), arr, [], {}, me.surface_get_material(si), me.surface_get_name(si))
	im.generate_lods(25.0, 60.0, [])
	var out: ArrayMesh = im.get_mesh()
	if out == null or out.get_surface_count() != me.get_surface_count():
		out = me
	else:
		out.set_meta("lod_uretildi", true)
		out.custom_aabb = me.custom_aabb
	_lod_cache[key] = out
	return out

func _process(_dt: float) -> void :
	if masaustu and not aktif:
		_ms_durbun()
		_kuyruk_isle(4000)
		return
	if not aktif:
		return

	var n: = _hepsi.size()
	var k: = 0
	while k < 250 and n > 0:
		if _tara_i >= _hepsi.size():
			_tara_i = 0
		var o: Variant = _hepsi[_tara_i]
		if not is_instance_valid(o):
			_hepsi.remove_at(_tara_i)
			n -= 1
		else:
			_lod_kontrol(o)
			_tara_i += 1
		k += 1
	if Settings.mobil60():
		_vekiller()
	_kuyruk_isle(5000)

func _kuyruk_isle(butce: int) -> void :
	if _kuyruk.is_empty():
		return
	var t0: = Time.get_ticks_usec()
	while not _kuyruk.is_empty() and Time.get_ticks_usec() - t0 < butce:
		var bi: = 0
		var bt: = -1
		for i in _kuyruk.size():
			var c: Variant = _kuyruk[i]
			var tv: int = int(c.get_meta("mobil_tri", 0)) if is_instance_valid(c) else 1 << 30
			if tv > bt:
				bt = tv
				bi = i
		var q: Variant = _kuyruk[bi]
		_kuyruk.remove_at(bi)
		if not is_instance_valid(q):
			continue
		var gi: GeometryInstance3D = q
		var me: Mesh = _mesh_al(gi)
		if not (me is ArrayMesh) or me.has_meta("lod_uretildi"):
			continue
		var once: = _lod_cache.has(me.get_instance_id())
		var yeni: ArrayMesh = lod_uret(me)
		if yeni == me:
			me.set_meta("lod_yok", true)
			continue
		_mesh_tak(gi, yeni)
		if not once:
			lod_uretilen += 1


var vekiller: = {}
var _vk_i: = 0
var _vk_t: = 0.0

func _vekiller() -> void :
	var cam: = get_viewport().get_camera_3d()
	if cam == null:
		return
	var cp: = cam.global_position
	var uzak: = KARAKTER_MESAFE * 0.62

	var npcs: Array = main.npcs
	var t0: = Time.get_ticks_usec()
	if not npcs.is_empty():
		for _k in mini(24, npcs.size()):
			if Time.get_ticks_usec() - t0 > 3000:
				break
			_vk_i = (_vk_i + 1) % npcs.size()
			var n: Variant = npcs[_vk_i]
			if not is_instance_valid(n) or not (n.get("model") is HumanModel):
				continue
			var m: Node3D = n.model
			var id: = m.get_instance_id()
			var v: KarakterVekil = vekiller.get(id)
			if v == null:
				v = KarakterVekil.new()
				if v.kur(m, uzak):
					vekiller[id] = v
			elif KarakterVekil._imza(m) != v.imza:
				v.sok(uzak)
				vekiller.erase(id)

	var sil: = []
	for id in vekiller:
		var v: KarakterVekil = vekiller[id]
		if not is_instance_valid(v.model) or v.iskelet == null or not is_instance_valid(v.iskelet):
			sil.append(id)
			continue
		if not v.model.is_visible_in_tree():
			continue
		var d: = cp.distance_to(v.model.global_position)
		if d > KarakterVekil.YAKIN - KarakterVekil.PAY - 0.5 and d < uzak + 2.5:
			v.guncelle()
	for id in sil:
		vekiller.erase(id)

func bekleyen() -> int:
	return _kuyruk.size()
