class_name RuzgarDog
extends Node3D
## v0.50.0: Rüzgar — Hırt Çay Ocağı civarında dolaşan turuncu sokak köpeği. Pasaklı, çamurlu, pis mi pis.
##  • Kaldırımda koklaya koklaya dolaşır, yere burnunu sürter
##  • Arada bir arka bacağını kaldırıp çişini yapar; sonra dönüp kendi çişini koklar, kuyruğunu sallar
##  • Silkelenir (etrafa çamur sıçrar), kediyi ya da koşan oyuncuyu görünce havlar
##  • Sevilince kuyruk sallar ve bir süre oyuncunun peşine takılır (elin çamur olur)
##  • Üstünde çamur ve pislik lekeleri, etrafında vızıldayan sinekler

enum St { WANDER, SNIFF, PEE, GO_SNIFF, SNIFF_PEE, SHAKE, SIT, FOLLOW }

var main: Node
var player: Node3D
var interact: Interactable
var home: = Vector3.ZERO
var _box: = Rect2()
var state: int = St.WANDER
var state_name: = "wander"
var _t: = 0.0
var _target: = Vector3.ZERO
var _speed: = 0.0
var _phase: = 0.0
var _pee_cd: = 25.0
var _bark_cd: = 3.0
var _follow_t: = 0.0
var _ground_t: = 0.0
var _ground_y: = 0.0
var _puddle_pos: = Vector3.ZERO
var _puddles: Array = []      # [MeshInstance3D, yaş]
var _cur_puddle: MeshInstance3D = null
var _sniff_snd: = 0.0

# model parçaları
var _body: Node3D
var _head: Node3D
var _tongue: MeshInstance3D
var _tail: Node3D
var _legs: Array = []         # [pivot, faz]   sırası: ön sol, ön sağ, arka sol, arka sağ
var _ears: Array = []
var _flies: Array = []
var _stream: Node3D
var _mud_fx: CPUParticles3D

const ORANGE: = Color(0.88, 0.47, 0.13)
const ORANGE_D: = Color(0.68, 0.32, 0.08)
const MUD: = Color(0.42, 0.29, 0.15)
const MUD_D: = Color(0.3, 0.2, 0.09)

static var _mats: Dictionary = {}
static func _m(c: Color, rough: float = 0.95) -> StandardMaterial3D:
	var k: = c.to_html() + str(rough)
	if not _mats.has(k):
		var m: = StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = rough
		if c.a < 0.99:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mats[k] = m
	return _mats[k]

func _part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 50.0
	parent.add_child(mi)
	return mi

static func _sph(r: float) -> SphereMesh:
	var s: = SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 14
	s.rings = 8
	return s

static func _cyl(r: float, h: float, top: float = -1.0) -> CylinderMesh:
	var c: = CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if top < 0.0 else top
	c.height = h
	c.radial_segments = 10
	c.rings = 1
	return c

static func _cap(r: float, h: float) -> CapsuleMesh:
	var c: = CapsuleMesh.new()
	c.radius = r
	c.height = h
	c.radial_segments = 14
	c.rings = 6
	return c

func setup(m: Node, p_home: Vector3, area: Rect2) -> void:
	main = m
	player = main.player
	home = p_home
	_box = area
	_build()
	_target = _rand_point()
	interact = Interactable.create(self, Vector3(0, 0.5, 0), 1.2, "Rüzgar'ı sev", "ruzgar", self)

func _build() -> void:
	var fur: = _m(ORANGE)
	var fur_d: = _m(ORANGE_D)
	var belly: = _m(Color(0.72, 0.52, 0.32))
	var mud: = _m(MUD, 0.7)
	var mud_d: = _m(MUD_D, 0.6)
	var black: = _m(Color(0.04, 0.03, 0.03), 0.3)
	_body = Node3D.new()
	add_child(_body)
	# gövde: göğüs öne dolgun, bel ince, kalça yuvarlak
	_part(_body, _cap(0.135, 0.74), Vector3(0, 0.5, -0.02), fur, Vector3(PI * 0.5, 0, 0), Vector3(1.0, 1.0, 1.0))
	_part(_body, _sph(0.16), Vector3(0, 0.51, 0.2), fur, Vector3.ZERO, Vector3(0.92, 1.08, 1.0))     # göğüs
	_part(_body, _sph(0.14), Vector3(0, 0.5, -0.24), fur, Vector3.ZERO, Vector3(1.0, 1.0, 1.0))      # kalça
	_part(_body, _sph(0.12), Vector3(0, 0.43, 0.24), belly, Vector3.ZERO, Vector3(0.8, 0.9, 0.8))   # açık renk göğüs tüyü
	# sırtta koyu turuncu şerit
	_part(_body, _cap(0.06, 0.62), Vector3(0, 0.6, -0.02), fur_d, Vector3(PI * 0.5, 0, 0), Vector3(1.3, 0.55, 1.0))
	# boyun
	_part(_body, _cyl(0.09, 0.26, 0.075), Vector3(0, 0.66, 0.33), fur, Vector3(-0.75, 0, 0))
	# kafa
	_head = Node3D.new()
	_head.position = Vector3(0, 0.78, 0.43)
	_body.add_child(_head)
	_part(_head, _sph(0.115), Vector3(0, 0, 0), fur, Vector3.ZERO, Vector3(1.0, 0.92, 1.08))
	_part(_head, _cap(0.058, 0.22), Vector3(0, -0.035, 0.13), fur, Vector3(PI * 0.5, 0, 0), Vector3(1.05, 0.9, 1.0))
	_part(_head, _sph(0.05), Vector3(0, -0.06, 0.15), belly, Vector3.ZERO, Vector3(1.0, 0.6, 1.2))     # çene altı
	_part(_head, _sph(0.027), Vector3(0, -0.01, 0.245), black, Vector3.ZERO, Vector3(1.2, 0.85, 1.0))   # burun
	for sx in [-1.0, 1.0]:
		_part(_head, _sph(0.019), Vector3(sx * 0.052, 0.035, 0.085), black)                             # göz
		_part(_head, _sph(0.007), Vector3(sx * 0.056, 0.042, 0.1), _m(Color(1, 1, 1), 0.2))             # göz parıltısı
		_part(_head, _sph(0.022), Vector3(sx * 0.05, 0.06, 0.08), fur_d, Vector3.ZERO, Vector3(1.3, 0.45, 0.8))   # kaş
		# yarı düşük kulaklar
		var ear: = Node3D.new()
		ear.position = Vector3(sx * 0.075, 0.085, -0.015)
		ear.rotation = Vector3(0, 0, sx * -0.35)
		_head.add_child(ear)
		_part(ear, BoxMesh.new(), Vector3(sx * 0.035, 0.03, 0), fur_d, Vector3(0, 0, sx * -0.9), Vector3(0.08, 0.12, 0.025))
		_ears.append(ear)
	# kafada çamur lekesi
	_part(_head, _sph(0.045), Vector3(0.06, 0.05, -0.04), mud, Vector3.ZERO, Vector3(1.0, 0.45, 1.0))
	_tongue = _part(_head, BoxMesh.new(), Vector3(0, -0.085, 0.19), _m(Color(0.88, 0.38, 0.45), 0.4), Vector3(0.25, 0, 0), Vector3(0.045, 0.012, 0.08))
	# bacaklar: üst turuncu, alt çamurlu, pati çamur
	for lp in [Vector3(-0.085, 0.44, 0.24), Vector3(0.085, 0.44, 0.24), Vector3(-0.09, 0.44, -0.26), Vector3(0.09, 0.44, -0.26)]:
		var pv: = Node3D.new()
		pv.position = lp
		_body.add_child(pv)
		var back: bool = lp.z < 0.0
		_part(pv, _cyl(0.062 if back else 0.052, 0.26, 0.04), Vector3(0, -0.11, -0.02 if back else 0.0), fur, Vector3(0.15 if back else 0.0, 0, 0))
		_part(pv, _cyl(0.04, 0.22, 0.033), Vector3(0, -0.32, 0.0), mud)
		_part(pv, _sph(0.042), Vector3(0, -0.425, 0.02), mud_d, Vector3.ZERO, Vector3(1.0, 0.6, 1.3))
		_legs.append([pv, 0.0 if _legs.size() in [0, 3] else PI])
	# kuyruk
	_tail = Node3D.new()
	_tail.position = Vector3(0, 0.56, -0.38)
	_body.add_child(_tail)
	_part(_tail, _cyl(0.045, 0.24, 0.034), Vector3(0, 0.06, -0.09), fur, Vector3(-0.95, 0, 0))
	_part(_tail, _cyl(0.034, 0.2, 0.018), Vector3(0, 0.17, -0.2), fur, Vector3(-0.45, 0, 0))
	_part(_tail, _sph(0.026), Vector3(0, 0.25, -0.24), mud, Vector3.ZERO, Vector3(1.0, 1.3, 1.0))     # kuyruk ucu çamurlu, topak topak
	# pislik: böğürde, karında, kalçada çamur lekeleri ve kurumuş topaklar
	for mp in [[Vector3(0.118, 0.45, 0.04), Vector3(0.3, 0.8, 1.3)], [Vector3(-0.118, 0.48, -0.14), Vector3(0.3, 0.9, 1.0)], [Vector3(0, 0.38, -0.04), Vector3(1.1, 0.3, 1.6)],
			[Vector3(0.09, 0.47, -0.31), Vector3(0.5, 0.8, 0.5)], [Vector3(-0.1, 0.44, 0.22), Vector3(0.45, 0.7, 0.7)], [Vector3(0.03, 0.625, -0.12), Vector3(0.8, 0.28, 0.9)]]:
		_part(_body, _sph(0.075), mp[0], mud if randf() < 0.6 else mud_d, Vector3.ZERO, mp[1])
	for k in 6:
		_part(_body, _sph(0.016 + randf() * 0.01), Vector3(randf_range(-0.1, 0.1), randf_range(0.36, 0.42), randf_range(-0.34, 0.12)), mud_d)   # kurumuş topaklar
	# sinekler
	var fly_m: = _m(Color(0.02, 0.02, 0.02), 0.3)
	for k in 4:
		var f: = _part(self, _sph(0.009), Vector3.ZERO, fly_m)
		_flies.append([f, randf() * TAU, randf_range(0.18, 0.32), randf_range(2.5, 4.5)])
	# çiş akıntısı (kısa parçalı yay)
	_stream = Node3D.new()
	_body.add_child(_stream)
	_stream.visible = false
	var pee_m: = _m(Color(0.95, 0.85, 0.2, 0.7), 0.1)
	for k in 8:
		var u: = float(k) / 8.0
		var p: = Vector3(0.12 + u * 0.32, 0.36 - u * u * 0.34, -0.24)
		_part(_stream, _cyl(0.008, 0.07), p, pee_m, Vector3(0, 0, 0.9 + u * 0.6))
	# silkelenince sıçrayan çamur
	_mud_fx = CPUParticles3D.new()
	_mud_fx.emitting = false
	_mud_fx.one_shot = true
	_mud_fx.amount = 28
	_mud_fx.lifetime = 0.8
	_mud_fx.explosiveness = 0.85
	_mud_fx.direction = Vector3(0, 1, 0)
	_mud_fx.spread = 80.0
	_mud_fx.initial_velocity_min = 1.5
	_mud_fx.initial_velocity_max = 3.0
	_mud_fx.gravity = Vector3(0, -9.8, 0)
	_mud_fx.scale_amount_min = 0.5
	_mud_fx.scale_amount_max = 1.2
	_mud_fx.position = Vector3(0, 0.5, 0)
	var dm: = SphereMesh.new()
	dm.radius = 0.02
	dm.height = 0.04
	dm.radial_segments = 6
	dm.rings = 3
	dm.material = _m(MUD, 0.6)
	_mud_fx.mesh = dm
	_body.add_child(_mud_fx)

func _rand_point() -> Vector3:
	return Vector3(randf_range(_box.position.x, _box.end.x), 0, randf_range(_box.position.y, _box.end.y))

func _go(s: int, nm: String, dur: float) -> void:
	state = s
	state_name = nm
	_t = dur

func _process(delta: float) -> void:
	if main == null or not main.get("_started") or get_tree().paused:
		return
	var pp: Vector3 = player.global_position
	var pd: = global_position.distance_to(pp)
	_age_puddles(delta)
	if pd > 90.0 and state != St.FOLLOW:
		return
	var now: = Time.get_ticks_msec() * 0.001
	_ground_t -= delta
	if _ground_t <= 0.0:
		_ground_t = 0.3
		_ground_y = _probe_ground(global_position)
	_t -= delta
	_pee_cd -= delta
	_bark_cd -= delta
	_speed = 0.0
	var head_pitch: = 0.0
	var wag: = 0.35
	var lift_leg: = false
	var body_roll: = 0.0
	match state:
		St.WANDER, St.SNIFF:
			var sniffing: = state == St.SNIFF
			if _move_to(_target, 0.55 if sniffing else 1.3, delta):
				_target = _rand_point()
				var r: = randf()
				if _pee_cd <= 0.0 and r < 0.45:
					_start_pee()
				elif r < 0.65:
					_go(St.SIT, "sit", randf_range(4.0, 8.0))
				elif r < 0.75:
					_start_shake()
				elif r < 0.9:
					_go(St.SNIFF, "sniff", randf_range(3.0, 6.0))
				else:
					_go(St.WANDER, "wander", 0.0)
			if sniffing:
				head_pitch = 0.75
				wag = 0.8
				_sniff_sound(delta, pd)
				if _t <= 0.0:
					_go(St.WANDER, "wander", 0.0)
		St.PEE:
			lift_leg = true
			body_roll = 0.07
			wag = 0.0
			_stream.visible = true
			for i in _stream.get_child_count():
				(_stream.get_child(i) as Node3D).scale = Vector3.ONE * (0.85 + 0.3 * sin(now * 30.0 + i))
			if _cur_puddle != null and is_instance_valid(_cur_puddle):
				var g: = minf(1.0, _cur_puddle.scale.x + delta * 0.45)
				_cur_puddle.scale = Vector3(g, 1.0, g * 0.8)
			if _t <= 0.0:
				_stream.visible = false
				# dönüp kendi çişini koklamaya git
				var away: = (global_position - _puddle_pos)
				away.y = 0.0
				_target = _puddle_pos + away.normalized().rotated(Vector3.UP, 1.4) * 0.5
				_go(St.GO_SNIFF, "go_sniff", 6.0)
		St.GO_SNIFF:
			wag = 1.0
			var arrived: = _move_to(_target, 0.7, delta)
			if arrived or _t <= 0.0:
				_go(St.SNIFF_PEE, "sniff_pee", randf_range(3.5, 5.0))
		St.SNIFF_PEE:
			var tp: = _puddle_pos - global_position
			rotation.y = lerp_angle(rotation.y, atan2(tp.x, tp.z), minf(1.0, delta * 6.0))
			head_pitch = 0.95
			wag = 1.6
			_sniff_sound(delta, pd)
			if _t <= 0.0:
				_go(St.WANDER, "wander", 0.0)
				_target = _rand_point()
		St.SHAKE:
			wag = 0.0
			body_roll = sin(now * 38.0) * 0.28
			_head.rotation.z = sin(now * 38.0 + 0.6) * 0.35
			if _t <= 0.0:
				_head.rotation.z = 0.0
				_go(St.WANDER, "wander", 0.0)
		St.SIT:
			wag = 0.5
			if _t <= 0.0:
				_go(St.WANDER, "wander", 0.0)
		St.FOLLOW:
			wag = 1.4
			_follow_t -= delta
			var behind: = pp - (pp - global_position).normalized() * 1.4
			if pd > 1.8:
				_move_to(behind, clampf(pd * 1.2, 1.4, 6.5), delta)
			else:
				var tp2: = pp - global_position
				rotation.y = lerp_angle(rotation.y, atan2(tp2.x, tp2.z), minf(1.0, delta * 5.0))
			if _follow_t <= 0.0 or global_position.distance_to(home) > 70.0 or pd > 35.0:
				_go(St.WANDER, "wander", 0.0)
				_target = _rand_point()
	# havlama: kedi yakında ya da oyuncu koşarak geliyor
	if _bark_cd <= 0.0 and pd < 30.0:
		var bark: = false
		var running: bool = player.get("velocity") != null and (player.velocity as Vector3).length() > 5.0
		if running and pd < 5.0 and state != St.FOLLOW:
			bark = true
		else:
			for c in main.get("cats"):
				if is_instance_valid(c) and (c as Node3D).global_position.distance_to(global_position) < 3.5:
					bark = true
					break
		if bark:
			_bark_cd = randf_range(4.0, 8.0)
			Sfx.play_at("bark", global_position, get_parent(), -3.0, randf_range(0.95, 1.1))
	global_position.y = _ground_y
	_animate(delta, now, head_pitch, wag, lift_leg, body_roll)

## Hedefe yürü; varınca true
func _move_to(t: Vector3, spd: float, delta: float) -> bool:
	var to: = t - global_position
	to.y = 0.0
	if to.length() < 0.2:
		return true
	var dir: = to.normalized()
	global_position += dir * minf(spd * delta, to.length())
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), minf(1.0, delta * 7.0))
	_speed = spd
	return false

func _animate(delta: float, now: float, head_pitch: float, wag: float, lift_leg: bool, body_roll: float) -> void:
	var sitting: = state == St.SIT
	_phase += delta * (4.0 + _speed * 5.5)
	var amp: = clampf(_speed / 1.3, 0.0, 1.0) * 0.55
	for i in _legs.size():
		var pv: Node3D = _legs[i][0]
		var ph: float = _legs[i][1]
		var rx: = sin(_phase + ph) * amp
		var rz: = 0.0
		if lift_leg and i == 3:
			rx = -0.35
			rz = 1.15
		if sitting and i >= 2:
			rx = -1.25
		pv.rotation = Vector3(rx, 0, rz)
	_body.position.y = absf(sin(_phase)) * 0.025 * amp
	if sitting:
		_body.rotation.x = lerpf(_body.rotation.x, -0.42, minf(1.0, delta * 6.0))
		_body.position.y = -0.13
		_body.position.z = -0.05
	else:
		_body.rotation.x = lerpf(_body.rotation.x, 0.0, minf(1.0, delta * 6.0))
		_body.position.z = 0.0
	_body.rotation.z = lerpf(_body.rotation.z, body_roll, minf(1.0, delta * 20.0))
	# kafa: koklarken aşağı, burun seğirir
	var hp: = head_pitch + (sin(now * 22.0) * 0.05 if head_pitch > 0.5 else 0.0)
	_head.rotation.x = lerpf(_head.rotation.x, hp, minf(1.0, delta * 6.0))
	_head.position.y = lerpf(_head.position.y, 0.78 - head_pitch * 0.2, minf(1.0, delta * 6.0))
	# dil: yürürken ve otururken soluk soluğa dışarıda
	_tongue.visible = head_pitch < 0.3 and (sitting or _speed > 1.0 or state == St.FOLLOW)
	_tongue.position.y = -0.085 + sin(now * 14.0) * 0.004
	_tail.rotation.y = sin(now * (9.0 + wag * 9.0)) * wag * 0.5
	_tail.rotation.x = -0.1 if wag > 0.3 else 0.35
	for e in _ears:
		(e as Node3D).rotation.x = sin(_phase * 2.0) * 0.08 * amp
	# sinekler kalçanın etrafında vızıldar
	for f in _flies:
		var a: float = f[1] + now * float(f[3])
		var r: float = f[2]
		(f[0] as Node3D).position = Vector3(cos(a) * r, 0.55 + sin(a * 2.3) * 0.12, -0.2 + sin(a) * r)

func _start_pee() -> void:
	_pee_cd = randf_range(35.0, 60.0)
	_go(St.PEE, "pee", 3.2)
	var right: = global_transform.basis.x.normalized()
	_puddle_pos = global_position + right * 0.48 - global_transform.basis.z.normalized() * 0.2
	_puddle_pos.y = _probe_ground(_puddle_pos) + 0.012
	var pm: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 0.32
	cm.bottom_radius = 0.32
	cm.height = 0.004
	cm.radial_segments = 18
	pm.mesh = cm
	var mat: = StandardMaterial3D.new()
	mat.albedo_color = Color(0.92, 0.8, 0.18, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.05
	mat.metallic_specular = 0.9
	pm.material_override = mat
	pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pm.scale = Vector3(0.1, 1.0, 0.08)
	main.add_child(pm)
	pm.global_position = _puddle_pos
	pm.rotation.y = randf() * TAU
	_cur_puddle = pm
	_puddles.append([pm, 0.0])
	while _puddles.size() > 5:
		var old: Array = _puddles.pop_front()
		if is_instance_valid(old[0]):
			(old[0] as Node).queue_free()
	if global_position.distance_to(player.global_position) < 25.0:
		Sfx.play_at("pee", global_position, get_parent(), -8.0)

func _age_puddles(delta: float) -> void:
	for i in range(_puddles.size() - 1, -1, -1):
		var pz: Array = _puddles[i]
		pz[1] = float(pz[1]) + delta
		var pm: MeshInstance3D = pz[0]
		if not is_instance_valid(pm):
			_puddles.remove_at(i)
			continue
		if float(pz[1]) > 90.0:
			var mat: StandardMaterial3D = pm.material_override
			mat.albedo_color.a = maxf(0.0, 0.55 - (float(pz[1]) - 90.0) / 30.0 * 0.55)
			if float(pz[1]) > 120.0:
				pm.queue_free()
				_puddles.remove_at(i)

func _start_shake() -> void:
	_go(St.SHAKE, "shake", 1.4)
	_mud_fx.restart()
	_mud_fx.emitting = true

func _sniff_sound(delta: float, pd: float) -> void:
	_sniff_snd -= delta
	if _sniff_snd <= 0.0:
		_sniff_snd = randf_range(0.9, 1.5)
		if pd < 12.0:
			Sfx.play_at("sniff", global_position + global_transform.basis.z * 0.5, get_parent(), -10.0, randf_range(0.9, 1.15))

func _probe_ground(p: Vector3) -> float:
	var space: = get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(Vector3(p.x, p.y + 1.2, p.z), Vector3(p.x, p.y - 2.0, p.z), 1)
	var hit: = space.intersect_ray(q)
	if hit.is_empty():
		return p.y
	return float((hit["position"] as Vector3).y)

## Oyuncu sevdi (main: "ruzgar" eylemi)
func pet() -> void:
	_follow_t = 40.0
	_go(St.FOLLOW, "follow", 0.0)
	Sfx.play_at("bark", global_position, get_parent(), -6.0, 1.2)
