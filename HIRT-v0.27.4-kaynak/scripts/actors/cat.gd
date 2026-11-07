class_name StreetCat
extends Node3D


var home: = Vector3.ZERO
var player: Node3D
var _target: = Vector3.ZERO
var _wait: = 0.0
var _flee: = 0.0
var _body: Node3D
var _tail: Node3D
var _meow_cd: = 5.0
var interact: Interactable

func setup(p_home: Vector3, col: Color) -> void :
	home = p_home
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.9
	_body = Node3D.new()
	add_child(_body)

	var body: = MeshInstance3D.new()
	body.mesh = _body_mesh()
	body.material_override = m
	body.visibility_range_end = 45.0
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.add_child(body)
	_tail = Node3D.new()
	_tail.position = Vector3(0, 0.24, -0.2)
	_body.add_child(_tail)
	var t: = MeshInstance3D.new()
	var tm: = CylinderMesh.new()
	tm.top_radius = 0.012
	tm.bottom_radius = 0.02
	tm.height = 0.3
	t.mesh = tm
	t.material_override = m
	t.position = Vector3(0, 0.12, -0.04)
	t.rotation.x = -0.4
	t.visibility_range_end = 45.0
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tail.add_child(t)
	_target = home

static var _bm: ArrayMesh
static func _body_mesh() -> ArrayMesh:
	if _bm != null:
		return _bm
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var b: = CapsuleMesh.new()
	b.radius = 0.09
	b.height = 0.42
	st.append_from(b, 0, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.2, 0)))
	var hm: = SphereMesh.new()
	hm.radius = 0.075
	hm.height = 0.15
	st.append_from(hm, 0, Transform3D(Basis.IDENTITY, Vector3(0, 0.29, 0.21)))
	var em: = PrismMesh.new()
	em.size = Vector3(0.05, 0.06, 0.02)
	for sx in [-0.04, 0.04]:
		st.append_from(em, 0, Transform3D(Basis.IDENTITY, Vector3(sx, 0.37, 0.21)))
	var lm: = CylinderMesh.new()
	lm.top_radius = 0.02
	lm.bottom_radius = 0.02
	lm.height = 0.16
	for p in [Vector3(-0.05, 0.08, 0.12), Vector3(0.05, 0.08, 0.12), Vector3(-0.05, 0.08, -0.12), Vector3(0.05, 0.08, -0.12)]:
		st.append_from(lm, 0, Transform3D(Basis.IDENTITY, p))
	_bm = st.commit()
	return _bm

func _process(delta: float) -> void :
	_meow_cd -= delta
	_tail.rotation.z = sin(Time.get_ticks_msec() * 0.004) * 0.4
	var pp: = player.global_position if player else Vector3(9999, 0, 0)
	var pd: = global_position.distance_to(pp)
	var running: bool = player != null and player.get("velocity") != null and player.velocity.length() > 5.0
	if pd < 4.5 and running and _flee <= 0.0:
		_flee = 2.5
		_target = global_position + (global_position - pp).normalized() * 8.0
		if pd < 12.0:
			Sfx.play_at("meow", global_position, get_parent(), -6.0, randf_range(1.1, 1.4))
	if _flee > 0.0:
		_flee -= delta
	var to: = _target - global_position
	to.y = 0
	var spd: = 4.5 if _flee > 0.0 else 0.9
	if to.length() > 0.3 and _wait <= 0.0:
		var step: = to.normalized() * spd * delta
		global_position += step
		rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), minf(1.0, delta * 8.0))
		_body.position.y = absf(sin(Time.get_ticks_msec() * 0.02)) * 0.02
	else:
		if _wait <= 0.0:
			_wait = randf_range(3.0, 9.0)
		_wait -= delta
		_body.position.y = -0.05 if _wait > 1.0 else 0.0
		if _wait <= 0.0:
			_target = home + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
	if pd < 6.0 and _meow_cd <= 0.0 and randf() < 0.01:
		_meow_cd = randf_range(8.0, 20.0)
		Sfx.play_at("meow", global_position, get_parent(), -10.0, randf_range(0.9, 1.3))
	global_position.y = 0.02

func pet() -> void :
	_wait = 5.0
	_flee = 0.0
	Sfx.play_at("purr", global_position, get_parent(), -4.0)
