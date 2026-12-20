class_name Savrulma
extends Node



const G: = 24.0
var body: CharacterBody3D
var model: Node3D
var v: = Vector3.ZERO
var eksen: = Vector3.RIGHT
var donus: = 0.0
var t: = 0.0
var vurdu: = false
var _cikis: = 0.0
var _bas_basis: Basis

static func baslat(n: CharacterBody3D, mdl: Node3D, arac: Node3D, spd: float) -> void :
	if n == null or mdl == null or n.has_meta("savrul"):
		return
	var yon: Vector3
	var av: Vector3 = arac.get("velocity") if arac.get("velocity") is Vector3 else Vector3.ZERO
	av.y = 0.0
	if av.length() > 1.0:
		yon = av.normalized()
	else:
		yon = ((n.global_position - arac.global_position) * Vector3(1, 0, 1)).normalized()

	var yan: = ((n.global_position - arac.global_position) * Vector3(1, 0, 1))
	yan = yan - yon * yan.dot(yon)
	var s: = Savrulma.new()
	s.body = n
	s.model = mdl
	var guc: = clampf(spd, 3.0, 40.0)
	s.v = yon * guc * 0.82 + yan.normalized() * guc * 0.12 + Vector3.UP * clampf(guc * 0.42, 2.2, 9.5)
	s.eksen = Vector3.UP.cross(yon).normalized()
	s.donus = clampf(guc * 0.9, 4.0, 22.0) * (1.0 if randf() < 0.75 else -1.0)
	s._bas_basis = mdl.transform.basis
	n.set_meta("savrul", true)
	n.velocity = Vector3.ZERO
	n.add_child(s)

func _physics_process(delta: float) -> void :
	if not is_instance_valid(body) or not is_instance_valid(model):
		queue_free()
		return
	t += delta
	if _cikis > 0.0:

		_cikis -= delta
		model.transform.basis = model.transform.basis.slerp(_bas_basis, minf(1.0, delta * 9.0))
		if _cikis <= 0.0:
			model.transform.basis = _bas_basis
			body.remove_meta("savrul")
			queue_free()
		return
	v.y -= G * delta
	var hv: = Vector3(v.x, 0, v.z)
	model.rotate(eksen, donus * delta)
	var col: = body.move_and_collide(v * delta)
	if col != null:
		var nrm: = col.get_normal()
		if nrm.y > 0.55:

			if not vurdu and v.y < -3.0:
				vurdu = true
				var m: Node = body.get("main")
				if m != null and m.get("fx") != null:
					m.fx.impact(body.global_position + Vector3(0, 0.1, 0), Vector3.UP, false)
				Sfx.play_at("impact", body.global_position, body.get_parent(), -4.0, randf_range(0.75, 0.95))
				if m != null and m.get("cam") != null and m.cam.has_method("shake") and m.player != null and body.global_position.distance_to(m.player.global_position) < 25.0:
					m.cam.shake(0.18)
			if absf(v.y) > 4.5:
				v.y = - v.y * 0.22
				hv *= 0.5
				donus *= 0.45
			else:
				v.y = 0.0
				hv = hv.move_toward(Vector3.ZERO, 26.0 * delta)
				donus = move_toward(donus, 0.0, 30.0 * delta)
			v.x = hv.x
			v.z = hv.z
			body.global_position += nrm * 0.01
		else:

			v = v.bounce(nrm) * 0.3
			donus *= -0.5
	if (vurdu and Vector3(v.x, 0, v.z).length() < 0.35 and absf(v.y) < 0.5) or t > 5.0:
		_cikis = 0.25
