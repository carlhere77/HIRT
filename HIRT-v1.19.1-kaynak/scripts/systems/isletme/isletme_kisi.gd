class_name IsletmeKisi
extends Node3D




signal vardi(k: IsletmeKisi)

var model: HumanModel
var ad: = ""
var rol: = "musteri"
var yol: PackedVector3Array = PackedVector3Array()
var yol_i: = 0
var hiz: = 1.15
var _v: = 0.0
var hedef_yaw: = INF
var is_: = ""
var t: = 0.0
var veri: Dictionary = {}
var _sepet: Node3D
var _sepet_m: Node3D
var _eldeki: Node3D
var _sepettekiler: Array = []
var _koli: Node3D
var _balon: Label3D
var _balon_t: = 0.0
var _clip_dongu: = ""

func kur(look: Dictionary, p_ad: String, p_rol: String) -> void :
	ad = p_ad
	rol = p_rol
	model = HumanModel.new()
	add_child(model)
	model.setup_appearance(look)
	hiz = randf_range(1.0, 1.3) * (0.8 if look.get("age", "") == "yasli" else 1.0)
	_balon = Label3D.new()
	_balon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_balon.font_size = 28
	_balon.pixel_size = 0.0068
	_balon.outline_size = 9
	_balon.position = Vector3(0, 2.2, 0)
	_balon.visible = false
	_balon.width = 360
	_balon.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_balon)

func git(p: PackedVector3Array) -> void :
	yol = p
	yol_i = 0

func yuruyor() -> bool:
	return yol_i < yol.size()

func soyle(s: String, sure: float = 2.6) -> void :
	_balon.text = s
	_balon.visible = true
	_balon.modulate = Color(1, 1, 1, 1)
	_balon_t = sure


func dongu(nm: String) -> void :
	if _clip_dongu == nm:
		return
	_clip_dongu = nm
	if nm == "":
		model.stop_clip(0.25)
	else:
		model.play_clip(nm, false, 1.0, 0.25, 0.3)

func tek(nm: String, hizi: float = 1.0) -> float:
	_clip_dongu = ""
	model.play_clip(nm, false, hizi, 0.2, 0.3)
	return HumanModel.clip_length(nm) / hizi

func sepet(on: bool) -> void :
	if on and _sepet == null and model.hand_l != null:
		_sepet = Node3D.new()
		var m: = IsletmeCanli.mesh_inst("sepet")
		if m != null:
			m.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.24, 0.0))
			_sepet.add_child(m)
			_sepet_m = m
		model.hand_l.add_child(_sepet)
	elif not on and _sepet != null:
		_sepet.queue_free()
		_sepet = null
		_sepet_m = null
		_sepettekiler.clear()

func sepetli() -> bool:
	return _sepet_m != null


func urun_al(model_ad: String, renk: Color) -> void :
	if model.hand_r == null:
		return
	if _eldeki != null and is_instance_valid(_eldeki):
		_eldeki.queue_free()
	_eldeki = Node3D.new()
	var mi: = MeshInstance3D.new()
	var me: ArrayMesh = IsletmeCanli.urun_mesh(model_ad)
	if me == null:
		me = IsletmeCanli.mesh("urun_kutu")
	mi.mesh = me
	var mt: = StandardMaterial3D.new()
	mt.albedo_color = renk
	mt.roughness = 0.5
	if me != null:
		if me.get_surface_count() <= 1:
			mi.material_override = mt
		else:
			for si in me.get_surface_count():
				if me.surface_get_material(si) == IsletmeCanli.urun_mat():
					mi.set_surface_override_material(si, mt)

	var yuk: = 0.15
	if me != null:
		yuk = me.get_aabb().size.y
	var olc: = clampf(0.2 / maxf(0.05, maxf(yuk, me.get_aabb().size.x if me != null else 0.1)), 0.35, 1.0)
	mi.scale = Vector3.ONE * olc
	mi.position = Vector3(0, - yuk * olc * 0.5 - 0.03, 0.02)
	_eldeki.add_child(mi)
	model.hand_r.add_child(_eldeki)


func urun_sepete() -> void :
	if _eldeki == null or not is_instance_valid(_eldeki) or _sepet_m == null:
		return
	var mi: Node3D = _eldeki.get_child(0) if _eldeki.get_child_count() > 0 else null
	if mi == null:
		return
	_eldeki.remove_child(mi)
	_eldeki.queue_free()
	_eldeki = null
	_sepet_m.add_child(mi)

	var k: = _sepettekiler.size()
	var olc: = mi.scale.x * 0.75
	mi.transform = Transform3D(Basis(Vector3.UP, randf() * TAU).rotated(Vector3.RIGHT, randf_range(-0.3, 0.3)).scaled(Vector3.ONE * olc), 
		Vector3(-0.1 + (k % 3) * 0.1, 0.03 + int(k / 6.0) * 0.06, -0.06 + (int(k / 3.0) % 2) * 0.11))
	_sepettekiler.append(mi)


func urunleri_birak() -> void :
	for n in _sepettekiler:
		if is_instance_valid(n):
			n.queue_free()
	_sepettekiler.clear()
	if _eldeki != null and is_instance_valid(_eldeki):
		_eldeki.queue_free()
	_eldeki = null

func koli(on: bool) -> void :
	if on and _koli == null:
		_koli = Node3D.new()
		var m: = IsletmeCanli.mesh_inst("koli")
		if m != null:
			m.position = Vector3(0, -0.17, 0)
			_koli.add_child(m)
		_koli.position = Vector3(0, 1.08, 0.42)
		model.add_child(_koli)
	elif not on and _koli != null:
		_koli.queue_free()
		_koli = null

func _physics_process(delta: float) -> void :
	t += delta
	var hv: = 0.0
	if yol_i < yol.size():
		var to: = yol[yol_i] - global_position
		to.y = 0.0
		if to.length() < 0.12:
			yol_i += 1
			if yol_i >= yol.size():
				vardi.emit(self)
		else:
			_v = move_toward(_v, hiz, delta * 2.5)
			global_position += to.normalized() * minf(_v * delta, to.length())
			model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), minf(1.0, delta * 7.0))
			hv = _v
	else:
		_v = 0.0
		if hedef_yaw != INF:
			model.rotation.y = lerp_angle(model.rotation.y, hedef_yaw, minf(1.0, delta * 5.0))
	if _balon_t > 0.0:
		_balon_t -= delta
		if _balon_t < 0.5:
			_balon.modulate.a = maxf(0.0, _balon_t / 0.5)
		if _balon_t <= 0.0:
			_balon.visible = false
	model.animate(hv, delta)
