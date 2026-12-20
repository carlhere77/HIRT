class_name CombatFX
extends Node3D





static var inst: CombatFX = null

const MAX_DECALS: = 70

static var fx_scale: = 1.0
const MAX_HOLES: = 40
const MAX_SHELLS: = 24
const TRACER_SPEED: = 320.0

var _blood_emitters: Array = []
var _spark_emitters: Array = []
var _dust_emitters: Array = []
var _bi: = 0
var _si: = 0
var _di: = 0
var _decals: Array = []
var _decal_i: = 0
var _holes: Array = []
var _hole_i: = 0
var _tracers: Array = []
var _shells: Array = []
var _flashes: Array = []
var _drips: Array = []
var _blood_mats: Array = []

const MAX_SKIDS: = 360
var _skids: Array = []
var _skid_i: = 0
var _skid_mat: StandardMaterial3D
var _smokes: Array = []
var _smoke_i: = 0
var _exhausts: Array = []
var _exh_i: = 0
var _pool_mat: StandardMaterial3D
var _hole_mat: StandardMaterial3D
var _tracer_mat: StandardMaterial3D
var _shell_mat: StandardMaterial3D
var _flash_mat: StandardMaterial3D

func _ready() -> void :
	inst = self
	top_level = true
	_make_materials()
	for i in 10:
		_blood_emitters.append(_make_emitter(Color(0.42, 0.015, 0.02), 0.022, 22, 0.75, 9.8, true))
	for i in 6:
		_spark_emitters.append(_make_emitter(Color(1.0, 0.75, 0.35), 0.012, 10, 0.22, 4.0, false, true))
	for i in 6:
		_dust_emitters.append(_make_emitter(Color(0.62, 0.6, 0.56, 0.55), 0.05, 8, 0.5, 1.5, false))
	_make_vehicle_fx()
	for i in 4:
		var fm: = MeshInstance3D.new()
		var q: = QuadMesh.new()
		q.size = Vector2(0.32, 0.32)
		fm.mesh = q
		fm.material_override = _flash_mat
		fm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fm.visible = false
		add_child(fm)
		var l: = OmniLight3D.new()
		l.light_color = Color(1.0, 0.78, 0.42)
		l.light_energy = 0.0
		l.omni_range = 6.0
		l.shadow_enabled = false
		add_child(l)
		_flashes.append([fm, l, 0.0])
	for i in 16:
		var tm: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(0.018, 0.018, 1.0)
		tm.mesh = bm
		tm.material_override = _tracer_mat
		tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tm.visible = false
		add_child(tm)
		_tracers.append([tm, Vector3.ZERO, Vector3.ZERO, 0.0, -1.0])
	for i in MAX_SHELLS:
		var sm: = MeshInstance3D.new()
		var cm: = CylinderMesh.new()
		cm.top_radius = 0.0055
		cm.bottom_radius = 0.0055
		cm.height = 0.022
		cm.radial_segments = 6
		cm.rings = 1
		sm.mesh = cm
		sm.material_override = _shell_mat
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sm.visible = false
		add_child(sm)
		_shells.append([sm, Vector3.ZERO, 0.0, -1.0, false, Vector3.ZERO])

func _make_vehicle_fx() -> void :
	_skid_mat = StandardMaterial3D.new()
	_skid_mat.albedo_color = Color(0.03, 0.03, 0.035, 0.55)
	_skid_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_skid_mat.roughness = 0.9
	_skid_mat.render_priority = -1
	var q: = QuadMesh.new()
	q.size = Vector2(0.2, 0.34)
	q.orientation = PlaneMesh.FACE_Y
	for i in MAX_SKIDS:
		var m: = MeshInstance3D.new()
		m.mesh = q
		m.material_override = _skid_mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		add_child(m)
		_skids.append(m)
	for i in 10:
		_smokes.append(_make_cloud(Color(0.86, 0.86, 0.88, 0.45), 0.3, 6, 1.6))
	for i in 4:
		_exhausts.append(_make_cloud(Color(0.35, 0.36, 0.38, 0.35), 0.1, 4, 0.8))

func _make_cloud(col: Color, size: float, amount: int, life: float) -> CPUParticles3D:
	var p: = CPUParticles3D.new()
	var sm: = SphereMesh.new()
	sm.radius = size
	sm.height = size * 2.0
	sm.radial_segments = 8
	sm.rings = 4
	p.mesh = sm
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	p.material_override = m
	p.amount = amount
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 0.85
	p.emitting = false
	p.local_coords = false
	p.spread = 35.0
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 1.6
	p.gravity = Vector3(0, 0.6, 0)
	p.damping_min = 1.5
	p.damping_max = 2.5
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.8
	var curve: = Curve.new()
	curve.add_point(Vector2(0, 0.4))
	curve.add_point(Vector2(1, 1.6))
	p.scale_amount_curve = curve
	var grad: = Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 0.9))
	grad.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = grad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	return p


func skid(pos: Vector3, dir: Vector3, strength: float) -> void :
	if _skids.is_empty():
		return
	var m: MeshInstance3D = _skids[_skid_i]
	_skid_i = (_skid_i + 1) % _skids.size()
	m.visible = true
	m.global_position = pos
	m.rotation = Vector3(0, atan2(dir.x, dir.z), 0)
	m.transparency = 1.0 - clampf(0.35 + strength * 0.65, 0.0, 1.0)
	m.set_meta("t", 0.0)

var _smoke_cd: = 0.0
func tire_smoke(pos: Vector3, vel: Vector3) -> void :
	var now: = Time.get_ticks_msec() / 1000.0
	if _smokes.is_empty() or now < _smoke_cd:
		return
	_smoke_cd = now + 0.07
	var p: CPUParticles3D = _smokes[_smoke_i]
	_smoke_i = (_smoke_i + 1) % _smokes.size()
	p.global_position = pos
	p.direction = (vel + Vector3(0, 0.5, 0)).normalized()
	p.restart()

func exhaust(pos: Vector3, vel: Vector3) -> void :
	if _exhausts.is_empty():
		return
	var p: CPUParticles3D = _exhausts[_exh_i]
	if p.emitting:
		return
	_exh_i = (_exh_i + 1) % _exhausts.size()
	p.global_position = pos
	p.direction = (vel + Vector3(0, 0.3, 0)).normalized()
	p.restart()

func blood_level() -> int:
	return int(Settings.get_v("blood"))


func _make_materials() -> void :
	for v in 3:
		var m: = StandardMaterial3D.new()
		m.albedo_texture = _tex("kan_%d" % v, func(): return _splat_texture(v))
		m.albedo_color = Color(0.5, 0.03, 0.035)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.12
		m.metallic_specular = 0.7
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_blood_mats.append(m)
	_pool_mat = StandardMaterial3D.new()
	_pool_mat.albedo_texture = _tex("kan_golu", func(): return _splat_texture(7, true))
	_pool_mat.albedo_color = Color(0.36, 0.015, 0.02)
	_pool_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_pool_mat.roughness = 0.06
	_pool_mat.metallic_specular = 0.9
	_hole_mat = StandardMaterial3D.new()
	_hole_mat.albedo_texture = _tex("delik", func(): return _hole_texture())
	_hole_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_hole_mat.roughness = 1.0
	_hole_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_tracer_mat = StandardMaterial3D.new()
	_tracer_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tracer_mat.albedo_color = Color(1.0, 0.86, 0.5, 0.85)
	_tracer_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_tracer_mat.emission_enabled = true
	_tracer_mat.emission = Color(1.0, 0.8, 0.4)
	_tracer_mat.emission_energy_multiplier = 4.0
	_shell_mat = StandardMaterial3D.new()
	_shell_mat.albedo_color = Color(0.78, 0.6, 0.25)
	_shell_mat.metallic = 0.9
	_shell_mat.roughness = 0.3
	_flash_mat = StandardMaterial3D.new()
	_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash_mat.albedo_texture = _tex("namlu", func(): return _flash_texture())
	_flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_flash_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_flash_mat.albedo_color = Color(1.0, 0.85, 0.55)
	_flash_mat.no_depth_test = false


static func _tex(name: String, fallback: Callable) -> Texture2D:
	var path: = "res://assets/fx/%s.png" % name
	if ResourceLoader.exists(path):
		return load(path)
	return fallback.call()


static func _splat_texture(seed_v: int, pool: bool = false) -> ImageTexture:
	var n: = 128
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 7700 + seed_v
	var blobs: Array = []
	var main_r: = 0.3 if pool else 0.2
	for k in (5 if pool else 3):
		blobs.append([Vector2(0.5, 0.5) + Vector2(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.12, 0.12)), main_r * rng.randf_range(0.6, 1.0)])
	if not pool:
		for k in 16:
			var a: = rng.randf() * TAU
			var d: = rng.randf_range(0.22, 0.46)
			blobs.append([Vector2(0.5, 0.5) + Vector2(cos(a), sin(a)) * d, rng.randf_range(0.012, 0.045)])
	var noise: = FastNoiseLite.new()
	noise.seed = seed_v
	noise.frequency = 0.09
	for y in n:
		for x in n:
			var p: = Vector2(x + 0.5, y + 0.5) / n
			var v: = 0.0
			for b in blobs:
				var d: float = p.distance_to(b[0]) / b[1]
				v = maxf(v, 1.0 - d)
			v += noise.get_noise_2d(x, y) * 0.25
			var a: = clampf(v * 6.0, 0.0, 1.0)

			var shade: = clampf(0.75 + v * 0.5, 0.6, 1.0)
			img.set_pixel(x, y, Color(shade, shade, shade, a * 0.95))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

static func _hole_texture() -> ImageTexture:
	var n: = 32
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var d: = Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
			var a: = 0.0
			var c: = 0.05
			if d < 0.28:
				a = 1.0
			elif d < 1.0:
				a = (1.0 - d) * 0.55
				c = 0.18
			img.set_pixel(x, y, Color(c, c, c, a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

static func _flash_texture() -> ImageTexture:
	var n: = 64
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var p: = Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5) / (n * 0.5)
			var r: = p.length()
			var ang: = atan2(p.y, p.x)
			var star: = pow(absf(cos(ang * 3.0)), 6.0) * 0.6
			var a: = clampf((1.0 - r) * 1.6 + star * (1.0 - r) * 2.0, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 0.9, 0.7, a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _make_emitter(col: Color, size: float, amount: int, life: float, grav: float, lit: bool, glow: bool = false) -> CPUParticles3D:
	var p: = CPUParticles3D.new()
	var sm: = SphereMesh.new()
	sm.radius = size
	sm.height = size * 2.0
	sm.radial_segments = 6
	sm.rings = 3
	p.mesh = sm
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.2
	if col.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if not lit or glow:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if glow:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 3.0
	p.material_override = m
	p.amount = amount
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 0.92
	p.emitting = false
	p.spread = 38.0
	p.gravity = Vector3(0, - grav, 0)
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 4.2
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.6
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.local_coords = false
	add_child(p)
	return p



func set_quality(q: int) -> void :
	fx_scale = [0.45, 0.7, 1.0][clampi(q, 0, 2)]
	var stack: Array = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is CPUParticles3D:
			var p: = n as CPUParticles3D
			if not p.has_meta("base_amount"):
				p.set_meta("base_amount", p.amount)
			var want: = maxi(2, int(int(p.get_meta("base_amount")) * fx_scale))
			if p.amount != want:
				p.amount = want
		for ch in n.get_children():
			stack.append(ch)


func blood(pos: Vector3, dir: Vector3, amount: float, ground_y: float) -> void :
	var lvl: = blood_level()
	if lvl == 0 or amount <= 0.0:
		return
	amount *= 0.5 if lvl == 1 else 1.0
	var e: CPUParticles3D = _blood_emitters[_bi]
	_bi = (_bi + 1) % _blood_emitters.size()
	e.global_position = pos
	var d: = dir
	d.y = maxf(d.y, 0.0) + 0.35
	e.direction = d.normalized()
	e.amount = maxi(4, int(clampi(int(10 + amount * 26.0), 6, 48) * fx_scale))
	e.initial_velocity_max = 2.5 + amount * 2.5
	e.restart()
	e.emitting = true

	var flat: = Vector3(dir.x, 0, dir.z).normalized()
	var n: = clampi(int(1 + amount * 3.0), 1, 5)
	for k in n:
		var off: = flat * randf_range(0.2, 0.9 + amount * 0.6) + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
		var gp: = Vector3(pos.x, ground_y, pos.z) + off
		get_tree().create_timer(randf_range(0.18, 0.4)).timeout.connect( func(): splat(gp, randf_range(0.18, 0.32 + amount * 0.25)))


func splat(p: Vector3, size: float, grow: float = 0.0) -> MeshInstance3D:
	if blood_level() == 0:
		return null
	var m: MeshInstance3D
	if _decals.size() < maxi(10, int(MAX_DECALS * fx_scale)):
		m = MeshInstance3D.new()
		var pm: = PlaneMesh.new()
		pm.size = Vector2(1, 1)
		m.mesh = pm
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_decals.append(m)
	else:
		m = _decals[_decal_i]
		_decal_i = (_decal_i + 1) % maxi(1, _decals.size())
	m.material_override = _pool_mat if grow > 0.0 else _blood_mats[randi() % _blood_mats.size()]
	m.visible = true
	m.global_position = p + Vector3(0, 0.012 + randf() * 0.004, 0)
	m.rotation = Vector3(0, randf() * TAU, 0)
	if grow > 0.0:
		m.scale = Vector3(size * 0.2, 1, size * 0.2)
		var tw: = m.create_tween()
		tw.tween_property(m, "scale", Vector3(size, 1, size * randf_range(0.75, 1.0)), grow).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		m.scale = Vector3(size, 1, size)
	return m


func pool(p: Vector3, size: float = 1.4) -> void :
	splat(p, size, 7.0)


func drip(node: Node3D, dur: float) -> void :
	if blood_level() < 2 or node == null:
		return
	for d in _drips:
		if d[0] == node:
			d[1] = maxf(d[1], dur)
			return
	_drips.append([node, dur, 0.3])


func muzzle(pos: Vector3, big: bool = false) -> void :
	var f: Array = _flashes[0]
	for fl in _flashes:
		if fl[2] <= 0.0:
			f = fl
			break
	f[0].visible = true
	f[0].global_position = pos
	f[0].scale = Vector3.ONE * (1.5 if big else 1.0) * randf_range(0.8, 1.2)
	f[0].rotation.z = randf() * TAU
	f[1].global_position = pos
	f[1].light_energy = 5.0 if big else 3.5
	f[2] = 0.055

func tracer(from: Vector3, to: Vector3) -> void :
	var dist: = from.distance_to(to)
	if dist < 1.5:
		return
	for t in _tracers:
		if t[4] < 0.0:
			t[1] = from
			t[2] = to
			t[3] = dist
			t[4] = 0.0
			t[0].visible = true
			return

func shell(pos: Vector3, side: Vector3, ground_y: float) -> void :
	for s in _shells:
		if s[3] < 0.0 or s[3] > 6.0:
			s[0].visible = true
			s[0].global_position = pos
			s[1] = side * randf_range(1.6, 2.6) + Vector3(0, randf_range(1.8, 2.8), 0) + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
			s[2] = ground_y + 0.006
			s[3] = 0.0
			s[4] = false
			s[5] = Vector3(randf_range(-20, 20), randf_range(-20, 20), randf_range(-20, 20))
			return


func impact(pos: Vector3, normal: Vector3, metal: bool = false) -> void :
	var e: CPUParticles3D = _spark_emitters[_si]
	_si = (_si + 1) % _spark_emitters.size()
	e.global_position = pos + normal * 0.02
	e.direction = normal
	e.restart()
	e.emitting = true
	var d: CPUParticles3D = _dust_emitters[_di]
	_di = (_di + 1) % _dust_emitters.size()
	d.global_position = pos + normal * 0.05
	d.direction = normal
	d.initial_velocity_min = 0.4
	d.initial_velocity_max = 1.4
	d.restart()
	d.emitting = true
	var h: MeshInstance3D
	if _holes.size() < maxi(8, int(MAX_HOLES * fx_scale)):
		h = MeshInstance3D.new()
		var q: = QuadMesh.new()
		q.size = Vector2(0.09, 0.09)
		h.mesh = q
		h.material_override = _hole_mat
		h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(h)
		_holes.append(h)
	else:
		h = _holes[_hole_i]
		_hole_i = (_hole_i + 1) % maxi(1, _holes.size())
	h.visible = true
	h.global_position = pos + normal * 0.012
	var up: = Vector3.UP if absf(normal.dot(Vector3.UP)) < 0.95 else Vector3.FORWARD
	h.look_at(h.global_position + normal, up)
	h.rotate_object_local(Vector3.FORWARD, randf() * TAU)
	if Engine.get_frames_drawn() % 2 == 0:
		Sfx.play_at("ricochet" if metal or randf() < 0.3 else "impact", pos, get_parent(), -8.0, randf_range(0.85, 1.2))

var _skid_fade_t: = 0.0
func _process(delta: float) -> void :

	_skid_fade_t -= delta
	if _skid_fade_t <= 0.0:
		_skid_fade_t = 0.5
		for m in _skids:
			if m.visible:
				var t: float = float(m.get_meta("t", 0.0)) + 0.5
				m.set_meta("t", t)
				if t > 40.0:
					m.visible = false
				elif t > 25.0:
					m.transparency = minf(1.0, m.transparency + 0.03)
	for f in _flashes:
		if f[2] > 0.0:
			f[2] -= delta
			if f[2] <= 0.0:
				f[0].visible = false
				f[1].light_energy = 0.0
	for t in _tracers:
		if t[4] < 0.0:
			continue
		t[4] += delta * TRACER_SPEED
		var head: float = minf(t[4], t[3])

		var tail: float = clampf(t[4] - 2.4, 0.0, t[3])
		if tail >= t[3] - 0.01:
			t[4] = -1.0
			t[0].visible = false
			continue
		var a: Vector3 = t[1].lerp(t[2], tail / t[3])
		var b: Vector3 = t[1].lerp(t[2], head / t[3])
		var m: MeshInstance3D = t[0]
		m.global_position = (a + b) * 0.5
		var dirv: = b - a
		if dirv.length() > 0.01:
			m.look_at(m.global_position + dirv, Vector3.UP if absf(dirv.normalized().y) < 0.99 else Vector3.RIGHT)
		m.scale = Vector3(1, 1, maxf(0.05, dirv.length()))
	for s in _shells:
		if s[3] < 0.0:
			continue
		s[3] += delta
		var m: MeshInstance3D = s[0]
		if s[3] > 12.0:
			m.visible = false
			s[3] = -1.0
			continue
		var v: Vector3 = s[1]
		if v.length_squared() > 0.0001:
			v.y -= 14.0 * delta
			var p: = m.global_position + v * delta
			if p.y < s[2]:
				p.y = s[2]
				if not s[4]:
					s[4] = true
					if p.distance_to(get_viewport().get_camera_3d().global_position if get_viewport().get_camera_3d() else p) < 12.0:
						Sfx.play_at("shell", p, get_parent(), -14.0, randf_range(0.9, 1.3))
				v = Vector3(v.x * 0.35, - v.y * 0.3, v.z * 0.35)
				if absf(v.y) < 0.4:
					v = Vector3.ZERO
					m.rotation = Vector3(PI * 0.5, randf() * TAU, 0)
			m.global_position = p
			m.rotation += s[5] * delta
			s[1] = v
	var i: = 0
	while i < _drips.size():
		var d: Array = _drips[i]
		var nref = d[0]
		d[1] -= delta
		d[2] -= delta
		if not is_instance_valid(nref) or d[1] <= 0.0:
			_drips.remove_at(i)
			continue
		if d[2] <= 0.0:
			d[2] = randf_range(0.35, 0.8)
			var node: Node3D = nref
			splat(Vector3(node.global_position.x, node.global_position.y, node.global_position.z) + Vector3(randf_range(-0.15, 0.15), 0, randf_range(-0.15, 0.15)), randf_range(0.08, 0.16))
		i += 1

func clear_all() -> void :
	for m in _skids:
		(m as MeshInstance3D).visible = false
	for m in _decals + _holes:
		(m as MeshInstance3D).visible = false
	for s in _shells:
		s[0].visible = false
		s[3] = -1.0
	for t in _tracers:
		t[0].visible = false
		t[4] = -1.0
	_drips.clear()
