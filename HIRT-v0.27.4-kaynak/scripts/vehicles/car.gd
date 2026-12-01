class_name Car
extends CharacterBody3D


enum Mode{PARKED, PLAYER, POLICE, TRAFFIC}

const MAX_SPEED: = 24.0
const MAX_REVERSE: = 7.0
const ACCEL: = 9.0
const BRAKE: = 22.0
const STEER_RATE: = 2.1

var mode: int = Mode.PARKED
var kind: String = "civil"
var body_color: = Color(0.7, 0.1, 0.1)
var display_name: = "Sedan"
var model_id: = "anka"
var car_class: = "sedan"
var vmax: = 30.0
var accel: = 9.0
var brake_force: = 22.0
var steer_rate: = 2.1
var grip_mult: = 1.0
var _paint_mat: StandardMaterial3D
var _tail_mat: StandardMaterial3D
var _wheel_spin: Array = []
var _wheel_r: = 0.33
var _braking_vis: = false
var _night: = false
var _lights_set: = false
var xenon: = false
var speed: float = 0.0
var steer: float = 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


var world: WorldBuilder
var player: Player
var _rest_n: = 0
var _skip_acc: = 0.0
var _skip_n: = 0
var _path: PackedVector3Array = PackedVector3Array()
var _path_i: = 0
var _repath_t: = 0.0
var _stuck_t: = 0.0
var _reverse_t: = 0.0
var _patrol_i: = 0
var _hit_cooldown: = 0.0
var _flash_t: = 0.0
var chasing: = false
var _wait_t: = 0.0
var last_throttle: = 0.0
var police_sys: Node = null
var sees_player: = false
var investigate_pos: = Vector3.INF
var _preview: = Vector3.INF
var _last_ang: = 0.0
var _step_cd: = 0.0
var _turn_t: = 0.0
var parked_until: = 0.0
var _patrol_stuck: = 0.0
var _patrol_chk_t: = 0.0
var _patrol_last: = Vector3.INF
var _siren_player: AudioStreamPlayer3D

var _wheels: Array = []

var _v: = Vector3.ZERO
var slip: = 0.0
var gear: = 1
var rpm01: = 0.0
var _body: Node3D
var _body_mi: MeshInstance3D
var _far_shadow: = false
## v0.61.0: direksiyonla dönen simit, uzak LOD gövdesi ve oyuncu sürerken canlı gösterge paneli
var _steer_wheel: MeshInstance3D
var _far_mi: MeshInstance3D
var _proxy_mi: MeshInstance3D   # v0.81.0: uzak kutu vekil
var cockpit: CarCockpit
var _cockpit_view: = false

# v0.27.3 optimizasyon: model tanımı her karede yeniden (ve sivil polis için derin kopya) üretilmesin
var _def_c: Dictionary = {}
var _def_id: = ""
func _cdef() -> Dictionary:
	if _def_id != model_id or _def_c.is_empty():
		_def_c = CarModels.def(model_id)
		_def_id = model_id
	return _def_c

func set_far(far: bool) -> void :
	if far == _far_shadow or _body_mi == null:
		return
	_far_shadow = far
	_body_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if far else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
var _pitch: = 0.0
var _roll: = 0.0
var _pitch_v: = 0.0
var _roll_v: = 0.0
var _prev_speed: = 0.0
var _skid_t: = 0.0
var _rear_l: = Vector3.ZERO
var _rear_r: = Vector3.ZERO
var _exhaust: = Vector3.ZERO
var _light_r: MeshInstance3D
var beacon: = false   # v0.48.0: ambulans tepe lambası
var turbo: = false    # v0.53.0: Tuncay'dan turbo takıldı — gazı bırakınca "pıss" (blow-off) sesi
var _bov_thr: = 0.0
var _light_b: MeshInstance3D
var _siren_light: OmniLight3D
var _head_mat: StandardMaterial3D

func setup(p_kind: String, p_color: Color, p_name: String = "", p_model: String = "") -> void :
	kind = p_kind
	body_color = p_color
	if p_model == "":
		p_model = "polis" if p_kind == "police" else "anka"
	model_id = p_model
	var d: = CarModels.def(model_id)
	car_class = d["sinif"]
	vmax = d["vmax"]
	accel = d["accel"]
	brake_force = d["brake"]
	steer_rate = d["steer"]
	display_name = p_name if p_name != "" else str(d["ad"])

func class_name_tr() -> String:
	return CarModels.CLASS_NAMES.get(car_class, car_class)

static var all_cars: Array = []   # v0.28.0: trafik farkındalığı için kayıt
static var dbg_log: = false
static var dbg_hits: = 0
static var dbg_police_wall: = 0
var _wall_dbg_ms: = 0
static var dbg_parked_hits: = 0
var _park_bump: = 0
var _jam_t: = 0.0
var _blk_by: Object = null
var _blk_t: = 0.0
var _ign: Object = null
var _ign_t: = 0.0
var dbg_why: = ""
var dbg_by: = ""   # v0.32.0: yapay zekâ araçlarının birbirine çarpma sayısı (test için)

func _exit_tree() -> void:
	all_cars.erase(self)
	CarSeats.release_all(self)   # v0.46.0: içindeki sürücü/yolcu modellerini sahiplerine geri ver
	_jn_release()
	_jn_unwait()

# --- v0.32.0: kavşak sırası. Kavşağa aynı anda yalnızca tek yönden (tek koldan) araç girer; diğer koldan gelen
# durma çizgisinde bekler. Sıra ilk gelenindir: başka koldan daha uzun süredir bekleyen varsa yeni gelen de bekler
# (biri dursun, biri geçsin). Kırmızıda bekleyen araç sıraya yazılmaz; takılıp kalan araç 12 sn sonra sırayı bırakır.
static var _jn_pts: Array = []          # [merkez Vector3, yarıçap]
static var _jn_hold: Dictionary = {}    # kavşak -> {araç id: [kol, yenilenme ms, giriş ms]}
static var _jn_wait: Dictionary = {}    # kavşak -> {araç id: [kol, ilk bekleme ms, yenilenme ms]}
static var _jn_world: Object = null
var _jn_i: = -1
var _jn_wait_i: = -1

static func _jn_build(wb) -> void:
	_jn_world = wb
	_jn_pts.clear()
	_jn_hold.clear()
	_jn_wait.clear()
	var g: AStar3D = wb.graph
	for id in g.get_point_ids():
		if g.get_point_connections(id).size() >= 3:
			var p: = g.get_point_position(id)
			p.y = 0.0
			_jn_pts.append([p, 9.5 if WorldBuilder.MAIN_Z.has(p.z) else 6.8])

static func _jn_arm(v: Vector3) -> Vector2i:
	if absf(v.x) > absf(v.z):
		return Vector2i(int(signf(v.x)), 0)
	return Vector2i(0, int(signf(v.z)))

func _jn_release() -> void:
	if _jn_i >= 0 and _jn_hold.has(_jn_i):
		(_jn_hold[_jn_i] as Dictionary).erase(get_instance_id())
	_jn_i = -1

func _jn_unwait() -> void:
	if _jn_wait_i >= 0 and _jn_wait.has(_jn_wait_i):
		(_jn_wait[_jn_wait_i] as Dictionary).erase(get_instance_id())
	_jn_wait_i = -1

func _jn_may_enter(i: int, arm: Vector2i, now: int) -> bool:
	var me: = get_instance_id()
	var hd: Dictionary = _jn_hold.get_or_add(i, {})
	var wt: Dictionary = _jn_wait.get_or_add(i, {})
	if not wt.has(me):
		wt[me] = [arm, now, now]
	else:
		wt[me][0] = arm
		wt[me][2] = now
	_jn_wait_i = i
	for k in hd.keys():
		var h: Array = hd[k]
		if k == me:
			continue
		if now - int(h[1]) > 1500 or not is_instance_id_valid(k):
			hd.erase(k)
			continue
		if now - int(h[2]) > 12000:
			continue
		if h[0] != arm:
			return false
	var my_t: int = wt[me][1]
	for k in wt.keys():
		if k == me:
			continue
		var w: Array = wt[k]
		if now - int(w[2]) > 1500 or not is_instance_id_valid(k):
			wt.erase(k)
			continue
		if w[0] != arm and (int(w[1]) < my_t or (int(w[1]) == my_t and k < me)):
			return false
	return true

## Önümüzdeki kavşağa göre hız sınırı (INF = serbest, 0 = durma çizgisinde dur).
func _junction_cap(f: Vector3) -> float:
	if world == null or not ("graph" in world):
		return INF
	if _jn_world != world:
		_jn_build(world)
	var now: = Time.get_ticks_msec()
	var me: = get_instance_id()
	var half_l: = float(_cdef()["L"]) * 0.5
	var p: = Vector3(global_position.x, 0.0, global_position.z)
	if _jn_i >= 0:
		var hd: Dictionary = _jn_hold.get(_jn_i, {})
		var J: Array = _jn_pts[_jn_i]
		var rel0: Vector3 = J[0] - p
		if not hd.has(me):
			_jn_i = -1
		elif rel0.length() > float(J[1]) + half_l + 0.5 and rel0.dot(f) < 0.0:
			_jn_release()
		else:
			hd[me][1] = now
			return INF
	var right: = f.cross(Vector3.UP)
	var best: = -1
	var best_a: = INF
	for i in _jn_pts.size():
		var J: Array = _jn_pts[i]
		var rel: Vector3 = J[0] - p
		var r: float = J[1]
		var a: = rel.dot(f)
		if a < - r * 0.4 or a > r + half_l + 16.0 or absf(rel.dot(right)) > r:
			continue
		if a < best_a:
			best_a = a
			best = i
	if best != _jn_wait_i:
		_jn_unwait()
	if best < 0:
		return INF
	var Jb: Array = _jn_pts[best]
	var rb: float = Jb[1]
	var relb: Vector3 = Jb[0] - p
	var stop_d: = best_a - rb - half_l - 0.8
	if stop_d < -1.2 or _jn_may_enter(best, _jn_arm(- relb), now):
		_jn_hold.get_or_add(best, {})[me] = [_jn_arm(- relb), now, now]
		_jn_i = best
		_jn_unwait()
		return INF
	return maxf(0.0, stop_d * 0.9)

func _ready() -> void :
	if not all_cars.has(self):
		all_cars.append(self)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	collision_layer = 1 << 2
	collision_mask = 1 | (1 << 1) | (1 << 2) | (1 << 3)
	var d: = CarModels.def(model_id)
	var cs: = CollisionShape3D.new()
	var sh: = BoxShape3D.new()
	var hgt: float = float(d["cabin"][4]) - float(d["gc"]) - 0.05
	sh.size = Vector3(float(d["W"]) * 0.98, hgt, float(d["L"]) * 0.97)
	cs.shape = sh
	cs.position = Vector3(0, float(d["gc"]) + 0.05 + hgt * 0.5, 0)
	add_child(cs)
	_build_visual()
	# v0.29.0: 150 m'den uzaktaki araçlar çizilmez (trafik ve park hâlindekiler ufukta işlemciyi/ekran kartını yormasın)
	for mi in find_children("*", "MeshInstance3D", true, false):
		var gi: = mi as GeometryInstance3D
		if gi.visibility_range_end == 0.0:
			gi.visibility_range_end = 150.0
			gi.visibility_range_end_margin = 10.0
	floor_snap_length = 0.5
	safe_margin = 0.04
	if mode == Mode.PARKED:
		set_physics_process(true)

## v0.48.0: ambulans kaplaması — yanlarda kırmızı-sarı damalı (Battenburg) şerit, ön/arka ışık barları,
## kaputta ters "AMBULANS" yazısı, yanda ve arkada "112 ACİL", mavi yaşam yıldızı, arka çift kapı hatları
func _ambulance_livery(d: Dictionary) -> void:
	var L: float = d["L"]
	var W: float = d["W"]
	var roof: float = d["cabin"][4]
	var red: = _mat(Color(0.85, 0.06, 0.06), 0.4, 0.1)
	var ylw: = _mat(Color(0.98, 0.82, 0.05), 0.4, 0.1)
	var blue: = _mat(Color(0.08, 0.3, 0.75), 0.4, 0.1)
	var dark: = CarModels.shared("trim")
	var blk: = BoxMesh.new()
	blk.size = Vector3(0.02, 0.26, 0.42)
	var hw: = W * 0.5 + 0.012
	# v0.48.0: arka hasta bölmesi kapalı kasa — yan ve arka camların üstü beyaz panelle kapanır (sürücü kabini camlı kalır)
	var t0: = 0.43
	var t1: = 0.992
	var y0: = 1.08
	var y1: = roof - 0.05
	var px: = W * 0.5 - 0.02
	for sx in [-1.0, 1.0]:
		var pn: = BoxMesh.new()
		pn.size = Vector3(0.05, y1 - y0, (t1 - t0) * L)
		_mesh(pn, Vector3(sx * px, (y0 + y1) * 0.5, - L * 0.5 + (t0 + t1) * 0.5 * L), _paint_mat)
	var bp: = BoxMesh.new()
	bp.size = Vector3(W - 0.08, y1 - y0, 0.05)
	_mesh(bp, Vector3(0, (y0 + y1) * 0.5, L * 0.5 - 0.02), _paint_mat)
	var cap: = BoxMesh.new()
	cap.size = Vector3(W - 0.06, 0.06, (t1 - t0) * L)
	_mesh(cap, Vector3(0, roof - 0.02, - L * 0.5 + (t0 + t1) * 0.5 * L), _paint_mat)
	hw = px + 0.03
	for sx in [-1.0, 1.0]:
		# damalı şerit: iki sıra, kırmızı-sarı karışık
		for k in 12:
			var z: = - L * 0.5 + 0.55 + k * 0.42
			for row in 2:
				var y: = 0.78 + row * 0.26
				var m: = red if (k + row) % 2 == 0 else ylw
				var b: = _mesh(blk, Vector3(sx * hw, y, z), m)
				b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# üst kırmızı ince bant
		var band: = BoxMesh.new()
		band.size = Vector3(0.02, 0.1, L * 0.62)
		_mesh(band, Vector3(sx * hw, 1.75, L * 0.12), red)
		for lt in [["112 ACİL", 1.38, L * 0.18, 44], ["AMBULANS", 2.05, L * 0.12, 40]]:
			var lb: = Label3D.new()
			lb.text = lt[0]
			lb.font_size = int(lt[3])
			lb.pixel_size = 0.01
			lb.modulate = Color(0.85, 0.06, 0.06)
			lb.outline_size = 0
			lb.double_sided = false
			lb.position = Vector3(sx * (hw + 0.006), float(lt[1]), float(lt[2]))
			lb.rotation.y = sx * PI * 0.5
			add_child(lb)
		# yaşam yıldızı (altı kollu mavi yıldız)
		for a in 3:
			var arm: = BoxMesh.new()
			arm.size = Vector3(0.015, 0.5, 0.15)
			var mi: = _mesh(arm, Vector3(sx * (hw + 0.004), 1.95, L * 0.38), blue)
			mi.rotation = Vector3(PI / 3.0 * a, 0, 0)
	# arka: çift kapı hattı, "112" ve yaşam yıldızı
	var seam: = BoxMesh.new()
	seam.size = Vector3(0.025, 1.8, 0.02)
	_mesh(seam, Vector3(0, 1.3, L * 0.5 + 0.01), dark)
	for a in 3:
		var arm2: = BoxMesh.new()
		arm2.size = Vector3(0.15, 0.5, 0.015)
		var mi2: = _mesh(arm2, Vector3(0.5, 1.75, L * 0.5 + 0.015), blue)
		mi2.rotation = Vector3(0, 0, PI / 3.0 * a)
	var rl: = Label3D.new()
	rl.text = "112"
	rl.font_size = 64
	rl.pixel_size = 0.01
	rl.modulate = Color(0.85, 0.06, 0.06)
	rl.double_sided = false
	rl.position = Vector3(-0.5, 1.75, L * 0.5 + 0.03)
	add_child(rl)
	for k in 6:
		var cb: = BoxMesh.new()
		cb.size = Vector3(0.3, 0.2, 0.02)
		_mesh(cb, Vector3(-0.75 + k * 0.3, 0.75, L * 0.5 + 0.012), red if k % 2 == 0 else ylw)
	# kaput üstünde ters (aynada okunan) AMBULANS
	var hl: = Label3D.new()
	hl.text = "AMBULANS"
	hl.font_size = 34
	hl.pixel_size = 0.01
	hl.modulate = Color(0.85, 0.06, 0.06)
	hl.position = Vector3(0, float(d["belt"][1][1]) + 0.02, - L * 0.5 + 0.35)
	hl.rotation = Vector3(-PI * 0.5 + 0.2, 0, 0)
	hl.scale = Vector3(-1, 1, 1)
	add_child(hl)
	# ışık barları: önde tavan kenarında, arkada üst köşelerde
	var bar: = BoxMesh.new()
	bar.size = Vector3(1.5, 0.12, 0.3)
	var zf: = - L * 0.5 + float(d["cabin"][1]) * L + 0.25
	_mesh(bar, Vector3(0, roof + 0.06, zf), dark)
	var lb2: = BoxMesh.new()
	lb2.size = Vector3(0.62, 0.13, 0.26)
	_light_r = _mesh(lb2, Vector3(-0.38, roof + 0.13, zf), _mat(Color(0.8, 0.05, 0.05), 0.1, 0.0))
	_light_b = _mesh(lb2, Vector3(0.38, roof + 0.13, zf), _mat(Color(0.05, 0.2, 0.9), 0.1, 0.0))
	for sx2 in [-1.0, 1.0]:
		var rlp: = BoxMesh.new()
		rlp.size = Vector3(0.18, 0.12, 0.08)
		_mesh(rlp, Vector3(sx2 * (W * 0.5 - 0.15), roof - 0.1, L * 0.5 - 0.02), _mat(Color(0.8, 0.05, 0.05) if sx2 < 0 else Color(0.05, 0.2, 0.9), 0.1, 0.0))
	_siren_light = OmniLight3D.new()
	_siren_light.position = Vector3(0, roof + 0.5, zf)
	_siren_light.omni_range = 10
	_siren_light.light_energy = 0.0
	_siren_light.shadow_enabled = false
	add_child(_siren_light)

# ---------------------------------------------------------------- v0.54.0: hazır (glTF) gövdeli araçlar
var _glb_wheel: Node3D = null
var _glb_root: Node3D = null
static var _glb_cache: Dictionary = {}

func _glb_body(path: String, d: Dictionary) -> void:
	var scn: PackedScene = _glb_cache.get(path)
	if scn == null:
		scn = load(path)
		_glb_cache[path] = scn
	if scn == null:
		return
	var inst: Node3D = scn.instantiate()
	var holder: = Node3D.new()
	holder.name = "HazirGovde"
	holder.rotation.y = PI                       # modelin önü +Z'de; oyunda ön −Z
	holder.position.z = float(d.get("glb_z", 0.0))
	holder.add_child(inst)
	add_child(holder)
	_glb_root = holder
	for n in inst.find_children("*", "Node3D", true, false):
		var nm: = str(n.name)
		# lisans dışı logo/plaka parçaları ve ayrı aks gizlenir
		if nm in ["License Plate", "InteriorSteeringEmblem", "Axles"]:
			(n as Node3D).visible = false
		if nm.begins_with("Wheel") and nm.length() <= 11:
			if nm == "WheelFrontL" and _glb_wheel == null:
				_glb_wheel = n
			(n as Node3D).visible = false
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var gi: = mi as MeshInstance3D
		if gi.mesh == null:
			continue
		gi.visibility_range_end = 90.0
		for si in gi.mesh.get_surface_count():
			var m: Material = gi.mesh.surface_get_material(si)
			var mn: = m.resource_name if m != null else ""
			if mn.begins_with("Paint 1"):
				gi.set_surface_override_material(si, _paint_mat)
			elif mn == "Glass":
				gi.set_surface_override_material(si, CarModels.shared("glass"))
			elif mn == "Headlight":
				gi.set_surface_override_material(si, _head_mat)
			elif mn == "Brakelight":
				gi.set_surface_override_material(si, _tail_mat)
			elif mn == "Dashboard" and m is BaseMaterial3D:
				var dm: = (m as BaseMaterial3D).duplicate() as BaseMaterial3D
				dm.emission_energy_multiplier = 0.25   # gösterge ekranı gündüz göz kamaştırmasın
				gi.set_surface_override_material(si, dm)

func _mat(c: Color, rough: float = 0.4, metal: float = 0.3) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m

func _mesh(mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	add_child(mi)
	return mi

func _build_visual() -> void :
	var d: = CarModels.def(model_id)
	var W: float = d["W"]
	var L: float = d["L"]
	var body: = MeshInstance3D.new()
	var glb: = str(d.get("glb", ""))
	_paint_mat = CarModels.paint_mat(Color(1, 1, 1) if model_id in ["polis", "zirhli", "ambulans"] else body_color)
	_head_mat = CarModels.head_mat()
	_tail_mat = CarModels.tail_mat()
	if glb == "":
		body.mesh = CarModels.body_mesh(model_id)
		body.set_surface_override_material(0, _paint_mat)
		body.set_surface_override_material(6, _head_mat)
		body.set_surface_override_material(7, _tail_mat)
	else:
		_glb_body(glb, d)   # v0.54.0: hazır model (gövde + iç kabin); body yalnız plaka taşıyıcısı
	body.visibility_range_end = CarModels.FAR_D
	body.visibility_range_end_margin = 4.0
	add_child(body)
	_body_mi = body
	if glb == "":
		var cg: Dictionary = CarCockpit.geo(model_id)
		var col: = Node3D.new()
		col.name = "DireksiyonMili"
		col.position = cg["sw"]
		col.rotation.x = PI * 0.5 - 0.45
		add_child(col)
		_steer_wheel = MeshInstance3D.new()
		_steer_wheel.mesh = CarCockpit.wheel_mesh()
		_steer_wheel.visibility_range_end = 45.0
		_steer_wheel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		col.add_child(_steer_wheel)
	if model_id != "sivil_polis":
		CarModels.add_plate_labels(body, model_id, CarModels.random_plate())
	if not model_id in CarModels.POLICE_MODELS and model_id != "ambulans" and glb == "":
		CarModels.add_decor(body, model_id)
	if model_id == "ambulans":
		_ambulance_livery(d)
	var roof: float = d["cabin"][4]
	var roof_t: float = (float(d["cabin"][1]) + float(d["cabin"][2])) * 0.5
	var roof_z: = - L * 0.5 + roof_t * L
	if model_id in CarModels.POLICE_MODELS:
		if model_id == "sivil_polis":

			var gl: = BoxMesh.new()
			gl.size = Vector3(0.16, 0.05, 0.04)
			var gz: = - L * 0.5 + 0.04
			var gy: = float(d["belt"][1][1]) - 0.12
			_light_r = _mesh(gl, Vector3(-0.32, gy, gz), _mat(Color(0.5, 0.05, 0.05), 0.1, 0.0))
			_light_b = _mesh(gl, Vector3(0.32, gy, gz), _mat(Color(0.05, 0.1, 0.5), 0.1, 0.0))
		else:
			var bar: = BoxMesh.new()
			bar.size = Vector3(1.1 if model_id == "polis" else 1.5, 0.06, 0.26)
			_mesh(bar, Vector3(0, roof + 0.03, roof_z), CarModels.shared("trim"))
			var lb: = BoxMesh.new()
			lb.size = Vector3(0.5, 0.1, 0.22)
			_light_r = _mesh(lb, Vector3(-0.27, roof + 0.1, roof_z), _mat(Color(0.8, 0.05, 0.05), 0.1, 0.0))
			_light_b = _mesh(lb, Vector3(0.27, roof + 0.1, roof_z), _mat(Color(0.05, 0.2, 0.9), 0.1, 0.0))
		for sx in ([] if model_id == "sivil_polis" else [-1.0, 1.0]):
			var lbl: = Label3D.new()
			lbl.text = "POLİS" if model_id == "polis" else "ÇEVİK KUVVET"
			lbl.font_size = 38 if model_id == "polis" else 30
			lbl.pixel_size = 0.01
			lbl.position = Vector3(sx * (W * 0.5 + 0.012), float(d["belt"][2][1]) - 0.15, 0.1)
			lbl.position.y = float(CarModels._interp(d["belt"], 0.5)) - 0.3
			lbl.position.x = sx * (CarModels._side_x(d, 0.52, lbl.position.y) + 0.012)
			lbl.rotation.y = sx * PI * 0.5
			lbl.modulate = Color(1, 1, 1)   # v0.27.5: mavi şeridin üstünde beyaz yazı
			lbl.outline_size = 0
			add_child(lbl)
		_siren_light = OmniLight3D.new()
		_siren_light.position = Vector3(0, roof + 0.5, roof_z)
		_siren_light.omni_range = 10
		_siren_light.light_energy = 0.0
		_siren_light.shadow_enabled = false
		if model_id == "sivil_polis":
			_siren_light.position = Vector3(0, 0.75, - L * 0.5 - 0.4)
		add_child(_siren_light)
		_siren_player = AudioStreamPlayer3D.new()
		_siren_player.stream = Sfx.streams.get("siren")
		_siren_player.bus = "SFX"
		_siren_player.unit_size = 10.0
		_siren_player.max_distance = 120.0
		_siren_player.volume_db = -6.0
		add_child(_siren_player)
	elif model_id == "taksi":
		var sign: = BoxMesh.new()
		sign.size = Vector3(0.6, 0.16, 0.22)
		var sm: = _mat(Color(0.98, 0.9, 0.2), 0.3, 0.0)
		sm.emission_enabled = true
		sm.emission = Color(1.0, 0.85, 0.3)
		sm.emission_energy_multiplier = 0.5
		_mesh(sign, Vector3(0, roof + 0.08, roof_z), sm)
		for sx in [-1.0, 1.0]:
			var tl: = Label3D.new()
			tl.text = "TAKSİ"
			tl.font_size = 22
			tl.pixel_size = 0.01
			tl.position = Vector3(0, roof + 0.08, roof_z + sx * 0.115)
			tl.rotation.y = 0.0 if sx > 0 else PI
			tl.modulate = Color(0.1, 0.1, 0.1)
			tl.outline_size = 0
			add_child(tl)

	var wm: = CarModels.wheel_mesh(model_id)
	_wheel_r = d["wr"]
	var tw: = 0.24 if car_class != "super" else 0.3
	var wx: = float(d.get("wx", W * 0.5 - tw * 0.5 - 0.03))
	var zf: = - L * 0.5 + float(d["foh"])
	var zr: = zf + float(d["wb"])
	for p in [Vector3( - wx, _wheel_r, zf), Vector3(wx, _wheel_r, zf), Vector3( - wx, _wheel_r, zr), Vector3(wx, _wheel_r, zr)]:
		var pivot: = Node3D.new()
		pivot.position = p
		add_child(pivot)
		var flip: = Node3D.new()
		flip.rotation.y = PI if p.x < 0 else 0.0
		pivot.add_child(flip)
		var w: = MeshInstance3D.new()
		w.mesh = wm

		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.visibility_range_end = CarModels.FAR_D
		w.visibility_range_end_margin = 4.0
		flip.add_child(w)
		if _glb_wheel != null:
			# hazır modelin tekerleği: oyunun tekerlek düğümüne bağlanır (döner ve direksiyonla döner)
			w.mesh = null
			var wc: Node3D = _glb_wheel.duplicate()
			wc.transform = Transform3D.IDENTITY
			wc.visible = true
			w.add_child(wc)
			for gm in wc.find_children("*", "MeshInstance3D", true, false):
				(gm as GeometryInstance3D).visibility_range_end = 70.0
		_wheels.append(pivot)
		_wheel_spin.append([w, -1.0 if p.x < 0 else 1.0])
	var far: = MeshInstance3D.new()
	far.mesh = CarModels.far_mesh(model_id, [Vector3( - wx, _wheel_r, zf), Vector3(wx, _wheel_r, zf), Vector3( - wx, _wheel_r, zr), Vector3(wx, _wheel_r, zr)])
	far.set_surface_override_material(0, _paint_mat)
	far.set_surface_override_material(1, _head_mat)
	far.set_surface_override_material(2, _tail_mat)
	far.visibility_range_begin = CarModels.FAR_D if glb == "" else 90.0
	far.visibility_range_begin_margin = 4.0
	# v0.81.0: "uzak" örgü hâlâ boya yüzeyinin tamamını taşıyor (~50 bin üçgen); 20 m daha ötede sade kutu vekile geçer
	far.visibility_range_end = far.visibility_range_begin + 20.0
	far.visibility_range_end_margin = 4.0
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(far)
	_far_mi = far
	var px: = MeshInstance3D.new()
	px.name = "AracVekil"
	px.mesh = CarModels.proxy_mesh(model_id, Color(1, 1, 1) if model_id in ["polis", "zirhli", "ambulans"] else body_color)
	px.position.y = -(float(d["gc"]) + 0.05)
	px.visibility_range_begin = far.visibility_range_end
	px.visibility_range_begin_margin = 4.0
	px.visibility_range_end = 170.0
	px.visibility_range_end_margin = 10.0
	px.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	px.set_meta("vekil", true)
	add_child(px)
	_proxy_mi = px

	var vis: = Node3D.new()
	vis.name = "Gorsel"
	vis.position.y = float(d["gc"]) + 0.05
	add_child(vis)
	for c in get_children():
		if c == vis or c is CollisionShape3D or c is AudioStreamPlayer3D:
			continue
		c.reparent(vis, false)

	_body = Node3D.new()
	_body.name = "Govde"
	vis.add_child(_body)
	for c in vis.get_children():
		if c == _body or _wheels.has(c):
			continue
		c.reparent(_body, false)
	_rear_l = Vector3( - wx, 0.02, zr)
	_rear_r = Vector3(wx, 0.02, zr)
	_exhaust = Vector3(wx * 0.6, 0.25, L * 0.5 + 0.05)

func forward() -> Vector3:
	return - global_transform.basis.z

# v0.27.6: gerçek far ışıkları — iki far huzmesi (SpotLight) ve arkada kırmızı stop ışıması.
# Gece yanar; uzaktaki arabalarda ışık mesafeyle söner (distance fade), oyuncunun arabası gölge düşürür.
var _beams: Array = []
var _tail_glow: OmniLight3D

func _make_beams() -> void :
	var d: = _cdef()
	var L: float = d["L"]
	var W: float = d["W"]
	var hy: float = float(CarModels._interp(d["belt"], 0.0)) + 0.02
	for sx in [-1.0, 1.0]:
		var sp: = SpotLight3D.new()
		sp.position = Vector3(sx * W * 0.3, hy, - L * 0.5 - 0.05)
		sp.rotation = Vector3(-0.09, sx * -0.04, 0)
		sp.spot_range = 30.0
		sp.spot_angle = 34.0
		sp.spot_angle_attenuation = 0.9
		sp.spot_attenuation = 0.55
		sp.light_energy = 0.0
		sp.light_color = Color(0.88, 0.93, 1.0) if xenon else Color(1.0, 0.94, 0.82)
		sp.distance_fade_enabled = true
		sp.distance_fade_begin = 55.0
		sp.distance_fade_length = 15.0
		sp.distance_fade_shadow = 30.0
		sp.light_specular = 0.6
		sp.visible = false
		add_child(sp)
		_beams.append(sp)
	_tail_glow = OmniLight3D.new()
	_tail_glow.position = Vector3(0, hy, L * 0.5 + 0.35)
	_tail_glow.omni_range = 3.2
	_tail_glow.light_color = Color(1.0, 0.08, 0.05)
	_tail_glow.light_energy = 0.0
	_tail_glow.distance_fade_enabled = true
	_tail_glow.distance_fade_begin = 35.0
	_tail_glow.distance_fade_length = 10.0
	_tail_glow.visible = false
	add_child(_tail_glow)

func set_headlights(on: bool) -> void :
	if on == _night and _head_mat != null and _lights_set:
		return
	_lights_set = true
	_night = on
	if _head_mat:
		_head_mat.emission_energy_multiplier = (7.5 if xenon else 4.0) if on else 0.45
		if xenon:
			_head_mat.emission = Color(0.85, 0.92, 1.0)
	if on and _beams.is_empty():
		_make_beams()
	for b in _beams:
		var sp: SpotLight3D = b
		sp.visible = on
		sp.light_energy = (5.5 if xenon else 4.2) if on else 0.0
		sp.shadow_enabled = on and mode == Mode.PLAYER
	if _tail_glow:
		_tail_glow.visible = on
		_tail_glow.light_energy = 0.9 if on else 0.0
	_update_tail()

func _update_tail() -> void :
	if _tail_mat:
		_tail_mat.emission_energy_multiplier = 3.0 if _braking_vis else (1.2 if _night else 0.6)

func recolor(c: Color) -> void :
	body_color = c
	if _paint_mat:
		_paint_mat.albedo_color = c
	if _proxy_mi != null and model_id not in ["polis", "zirhli", "ambulans"]:
		_proxy_mi.mesh = CarModels.proxy_mesh(model_id, c)


var _ip_last: = Vector3.ZERO

# ---------------------------------------------------------------- v0.47.0: trafik ve polis araçlarında sürücü
## Kameraya yakın (55 m) seyir hâlindeki araçlara sürücü (polis aracına iki memur) oturtulur; uzaklaşınca kaldırılır.
var _occ: Array = []          # [HumanModel, kalan animasyon karesi]
var _occ_t: = randf() * 0.5

## v0.61.0: kokpit kamerası açık mı (uzak LOD gövdesi kabinin içinden görünmesin, gece tavan lambası yansın)
func set_cockpit_view(on: bool) -> void:
	_cockpit_view = on
	if _far_mi != null:
		_far_mi.visible = not on
	if _proxy_mi != null:
		_proxy_mi.visible = not on
	if cockpit != null:
		cockpit.set_view(on)

func _process(delta: float) -> void:
	var drv: bool = player != null and is_instance_valid(player) and player.vehicle == self and _glb_root == null
	if drv and cockpit == null and _body != null:
		cockpit = CarCockpit.new()
		_body.add_child(cockpit)
		cockpit.setup(self)
		cockpit.set_view(_cockpit_view)
	elif not drv and cockpit != null:
		cockpit.queue_free()
		cockpit = null
		if _cockpit_view:
			set_cockpit_view(false)
	_occ_t -= delta
	if _occ_t <= 0.0:
		_occ_t = 0.5
		_occ_update()
	for o in _occ:
		if int(o[1]) > 0 and is_instance_valid(o[0]):
			o[1] = int(o[1]) - 1
			(o[0] as HumanModel).animate(0.0, 0.05)

func _occ_update() -> void:
	var cam: = get_viewport().get_camera_3d()
	var want: bool = (mode == Mode.TRAFFIC or mode == Mode.POLICE) and visible and cam != null \
		and (player == null or player.vehicle != self) and kind not in ["stolen_police", "player_owned", "owned_extra", "test_drive"]
	if want:
		# histerezis: 50 m'de oturur, 70 m'de kalkar (sınırda sürekli kurulup silinmesin)
		want = cam.global_position.distance_to(global_position) < (70.0 if not _occ.is_empty() else 50.0)
	if want and _occ.is_empty():
		_occ_spawn()
	elif not want and not _occ.is_empty():
		clear_occupants()

func clear_occupants() -> void:
	for o in _occ:
		if is_instance_valid(o[0]):
			var anchor: Node = (o[0] as Node).get_parent()
			if anchor != null and anchor != self:
				anchor.queue_free()
			else:
				(o[0] as Node).queue_free()
	_occ.clear()

func _occ_spawn() -> void:
	var sp: Dictionary = CarModels.seat_points(model_id)
	var seats: Array = sp["seats"]
	var police: bool = kind == "police" or model_id in CarModels.POLICE_MODELS
	var n: = 2 if police and seats.size() > 1 else 1
	var rng: = RandomNumberGenerator.new()
	rng.seed = get_instance_id()
	for i in n:
		var look: Dictionary
		if police:
			var key: String = "cevik" if model_id == "zirhli" else ("sivil" if model_id == "sivil_polis" else "devriye")
			look = (PoliceSystem.LOOKS.get(key, PoliceSystem.LOOKS["devriye"]) as Dictionary).duplicate()
			look["skin"] = People.SKINS[rng.randi() % People.SKINS.size()]
			look.erase("shield")
		else:
			var roles: = ["isci", "genc", "emekli", "esnaf", "evhanimi"]
			var role: String = roles[rng.randi() % roles.size()]
			look = People.appearance(rng, role, role == "evhanimi" or rng.randf() < 0.2)
		var anchor: = Node3D.new()
		anchor.name = "Surucu%d" % i
		anchor.position = seats[i]
		anchor.rotation.y = PI
		CarSeats._host(self).add_child(anchor)   # v0.51.0: gövdeye bağlı (oyuncu koltuklarıyla aynı)
		var hm: = HumanModel.new()
		anchor.add_child(hm)
		hm.scale = Vector3.ONE * CarModels.seat_scale(CarModels.def(model_id))
		hm.setup_appearance(look)
		hm.set_pose("drive" if i == 0 else "ride")
		hm.drive_steer = 0.0
		hm.set_in_car(true)
		for mi in hm.find_children("*", "MeshInstance3D", true, false):
			(mi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			(mi as GeometryInstance3D).visibility_range_end = 60.0
		_occ.append([hm, 24])

func _physics_process(delta: float) -> void :
	if global_position.distance_to(_ip_last) > 4.0:
		reset_physics_interpolation()
	_ip_last = global_position

	if mode == Mode.PARKED and absf(speed) < 0.01:
		if _rest_n > 6:
			return
		if is_on_floor():
			_rest_n += 1
	else:
		_rest_n = 0

	if mode == Mode.TRAFFIC and player != null and kind != "police":
		var far: bool = global_position.distance_squared_to(player.global_position) > 90.0 * 90.0
		if far:
			_skip_acc += delta
			_skip_n += 1
			if _skip_n < 3:
				return
			delta = _skip_acc
		_skip_acc = 0.0
		_skip_n = 0
	_hit_cooldown = maxf(0.0, _hit_cooldown - delta)
	_step_cd = maxf(0.0, _step_cd - delta)
	var throttle: = 0.0
	var steer_in: = 0.0
	var braking: = false
	match mode:
		Mode.PARKED:
			throttle = 0.0
			braking = true
		Mode.PLAYER:
			var v: = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
			if Game.has_meta("test_move"):
				var t: Vector2 = Game.get_meta("test_move")
				if t.length() > v.length():
					v = t

			var rt: = Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT)
			var lt: = Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
			if rt > 0.1 or lt > 0.1:
				v.y = lt - rt
			last_throttle = clampf( - v.y, 0.0, 1.0)
			if Input.is_action_just_pressed("horn"):
				if kind == "stolen_police":
					chasing = not chasing
				else:
					Sfx.play("horn", -4.0)
			throttle = - v.y
			steer_in = - v.x
			braking = Input.is_action_pressed("brake")
			if has_meta("kontrol_bekle"):
				# v0.86.3: kontrol noktasında sorgulama sürerken araç durur
				throttle = 0.0
				steer_in = 0.0
				braking = true
			if turbo:
				if _bov_thr > 0.6 and throttle < 0.1 and absf(speed) > 9.0:
					Sfx.play("whoosh", -7.0, 2.1)
				_bov_thr = throttle
		Mode.POLICE, Mode.TRAFFIC:
			var r: = _ai(delta)
			throttle = r.x
			steer_in = r.y
			braking = r.z > 0.5



	var brake_now: = braking or (throttle > 0.05 and speed < -0.5) or (throttle < -0.05 and speed > 0.5)
	if braking:
		speed = move_toward(speed, 0.0, brake_force * delta)
	elif throttle > 0.05:
		if speed < -0.5:
			speed = move_toward(speed, 0.0, brake_force * delta)
		else:
			var drag: = clampf(1.15 - absf(speed) / vmax, 0.25, 1.0)
			var acc: = accel * drag
			if mode == Mode.PLAYER:

				drag = clampf(1.3 - 0.85 * absf(speed) / vmax, 0.45, 1.0)
				acc = accel * 1.25 * drag * (1.35 if absf(speed) < 10.0 else 1.0)
			speed = move_toward(speed, vmax * throttle * _speed_cap(), acc * delta)
	elif throttle < -0.05:
		if speed > 0.5:
			speed = move_toward(speed, 0.0, brake_force * delta)
		else:
			speed = move_toward(speed, - MAX_REVERSE * - throttle, accel * 0.6 * delta)
	else:
		speed = move_toward(speed, 0.0, 3.5 * delta)
	if brake_now != _braking_vis and mode != Mode.PARKED:
		_braking_vis = brake_now
		_update_tail()

	steer = move_toward(steer, steer_in, delta * (4.0 if mode == Mode.PLAYER else 6.5))
	var handbrake: bool = mode == Mode.PLAYER and braking and absf(speed) > 6.0
	if absf(speed) > 0.3:
		var grip: = clampf(absf(speed) / 6.0, 0.0, 1.0) * clampf(1.4 - absf(speed) / vmax, 0.55, 1.0)
		var yaw_rate: = steer * steer_rate * grip * signf(speed)
		if handbrake:
			yaw_rate *= 1.55
		rotate_y(yaw_rate * delta)

	var f: = forward()
	var vy: = velocity.y
	if is_on_floor():
		vy = -0.5
	else:
		vy -= gravity * delta
	if mode == Mode.PLAYER:


		var want: = f * speed
		var tire_grip: = (9.0 if car_class != "super" else 11.0) * grip_mult
		tire_grip *= clampf(1.25 - absf(steer) * absf(speed) / (vmax * 1.1), 0.45, 1.0)
		if handbrake:
			tire_grip = 1.6
		if _v.length() < 0.05:
			_v = want



		var lat: = _v - f * _v.dot(f)
		lat = lat.lerp(Vector3.ZERO, clampf(tire_grip * delta, 0.0, 1.0))
		_v = want + lat
		slip = lat.length()
		velocity = _v + Vector3(0, vy, 0)
	else:
		_v = f * speed
		slip = 0.0
		velocity = f * speed + Vector3(0, vy, 0)
	move_and_slide()
	if mode == Mode.PLAYER:
		var hv: = Vector3(velocity.x, 0, velocity.z)
		if hv.length() < _v.length() - 0.5:
			_v = hv
			speed = clampf(_v.dot(f), - absf(speed), absf(speed))
	_update_body(delta, braking)


	for i in get_slide_collision_count():
		var col: = get_slide_collision(i)
		var other: = col.get_collider()
		if other == null:
			continue
		if other.has_method("hit_by_car"):
			other.hit_by_car(self, absf(speed))
			if mode == Mode.PLAYER and absf(speed) > 4.0 and _hit_cooldown <= 0.0:
				Game.notify.emit("Bir yayaya çarptın!")
				_hit_cooldown = 5.0
			continue
		var n: = col.get_normal()
		# v0.27.1: kaldırım/basamak tırmanma — temas noktası tabanın 28 cm üstünden alçaksa arabayı kaldır
		if absf(n.y) < 0.6 and absf(speed) > 0.4 and _step_cd <= 0.0:
			var base_y: = global_position.y + float(_cdef()["gc"]) + 0.05
			if col.get_position().y < base_y + 0.28:
				global_position += Vector3(0, 0.26, 0) + f * 0.06 * signf(speed)
				_step_cd = 0.12
				continue
		if absf(n.y) < 0.6 and mode != Mode.PLAYER:
			speed *= 0.9
		if absf(n.y) < 0.6:
			var impact: = - f.dot(n) * speed
			if impact > 7.0 and other is Car:
				_report_crash(other, impact)
			if impact > 3.0 and mode == Mode.POLICE and not (other is Car) and Time.get_ticks_msec() > _wall_dbg_ms:
				dbg_police_wall += 1
				_wall_dbg_ms = Time.get_ticks_msec() + 1500
			if impact > 2.0:
				if mode != Mode.PLAYER and other is Car and other.mode != Mode.PLAYER and _hit_cooldown <= 0.0:
					if other.mode == Mode.PARKED:
						dbg_parked_hits += 1
						# v0.32.0: park hâlindeki araca sürtünüp kalma — geri çekil
						_park_bump += 1
						if _park_bump >= 2 and not _car_behind(forward(), 6.0):
							_reverse_t = 1.4
							_park_bump = 0
					else:
						dbg_hits += 1
					_hit_cooldown = 2.0
					if dbg_log:
						print("HIT p=%s me=%d/%s v=%.1f o=%d/%s ov=%.1f ang=%.0f jn=%d/%d st=%.1f" % [str(global_position.round()), get_instance_id() % 10000, Mode.keys()[mode], speed, other.get_instance_id() % 10000, Mode.keys()[other.mode], float(other.speed), rad_to_deg(forward().signed_angle_to(other.forward(), Vector3.UP)), _jn_i, other._jn_i, _stuck_t])
				if mode == Mode.PLAYER and impact > 5.0 and _hit_cooldown <= 0.0:
					Sfx.play("crash", clampf(-14.0 + impact, -14.0, 0.0), randf_range(0.85, 1.1))
				speed *= 0.35
				if mode == Mode.PLAYER and other is Car and other.kind == "police" and _hit_cooldown <= 0.0:
					Game.add_wanted(1, "Polis aracına çarptın!")
					_hit_cooldown = 5.0

	for i in _wheels.size():
		var w: Node3D = _wheels[i]
		if i < 2:
			w.rotation.y = steer * 0.45
		var sp: Array = _wheel_spin[i]
		(sp[0] as Node3D).rotation.x -= speed * delta / _wheel_r * float(sp[1])
	if _steer_wheel != null:
		_steer_wheel.rotation.y = steer * 2.4

	if model_id == "ambulans" and _light_r:
		# v0.48.0: görevdeki ambulansın tepe lambaları döner (oyuncu sürerken de)
		_flash_t += delta
		var on_a: = (beacon or mode == Mode.PLAYER) and int(_flash_t * 5.0) % 2 == 0
		var act: = beacon or mode == Mode.PLAYER
		_light_r.material_override.emission_enabled = true
		_light_r.material_override.emission = Color(1, 0.1, 0.1)
		_light_r.material_override.emission_energy_multiplier = 4.0 if on_a else 0.0
		_light_b.material_override.emission_enabled = true
		_light_b.material_override.emission = Color(0.1, 0.3, 1)
		_light_b.material_override.emission_energy_multiplier = 4.0 if act and not on_a else 0.0
		if _siren_light:
			_siren_light.light_energy = 1.8 if act else 0.0
			_siren_light.light_color = Color(1, 0.1, 0.1) if on_a else Color(0.1, 0.3, 1)
	if kind == "police" or kind == "stolen_police":
		_flash_t += delta
		var on: = chasing and int(_flash_t * 6.0) % 2 == 0
		if _light_r:
			_light_r.material_override.emission_enabled = true
			_light_r.material_override.emission = Color(1, 0.1, 0.1)
			_light_r.material_override.emission_energy_multiplier = 4.0 if on else 0.0
			_light_b.material_override.emission_enabled = true
			_light_b.material_override.emission = Color(0.1, 0.3, 1)
			_light_b.material_override.emission_energy_multiplier = 0.0 if on or not chasing else 4.0
		if _siren_player:
			if chasing and not _siren_player.playing:
				_siren_player.play(randf() * 1.5)
			elif not chasing and _siren_player.playing:
				_siren_player.stop()
		if _siren_light:
			_siren_light.light_energy = 2.5 if chasing else 0.0
			_siren_light.light_color = Color(1, 0.1, 0.1) if on else Color(0.1, 0.3, 1)
	if global_position.y < -10.0:
		global_position.y = 2.0
		velocity = Vector3.ZERO


func _speed_cap() -> float:
	if mode == Mode.TRAFFIC:
		return minf(1.0, 10.0 / vmax)
	if mode == Mode.POLICE:
		if chasing:
			return minf(1.0, (17.0 + 2.5 * Game.wanted) / vmax)
		return minf(1.0, 10.0 / vmax)
	return 1.0



func _ai(delta: float) -> Vector3:
	if world == null:
		return Vector3(0, 0, 1)
	var target: Vector3
	chasing = false
	_preview = Vector3.INF
	parked_until -= delta
	if mode == Mode.POLICE and parked_until > 0.0 and ( not (Game.wanted > 0 and sees_player and player.vehicle != null) or (police_sys != null and police_sys.is_barricade(self))):
		chasing = Game.wanted > 0
		return Vector3(0, 0, 1)
	if mode == Mode.POLICE and Game.wanted > 0 and player != null and police_sys != null:
		chasing = true
		var ppos: Vector3 = police_sys.car_target(self)
		var dist: = global_position.distance_to(ppos)
		# v0.28.0: yakında olsa bile arada bina/duvar varsa doğrudan dalma, yol ağından git (polis duvara çarpmasın)
		if (dist < 30.0 and _los_clear(ppos)) or ppos.x > 200.0:
			target = ppos
			_path = PackedVector3Array()
		else:
			_repath_t -= delta
			# v0.74.0: hedef 12 m'den fazla kaydıysa hemen yeni rota; aksi hâlde 0.8 sn'de bir
			if _repath_t <= 0.0 or _path.is_empty() or ppos.distance_to(_path_goal) > 12.0:
				_repath_t = 0.8
				_path_goal = ppos
				_path = world.road_path(global_position, ppos)
				_path_i = _path_start_index()
			target = _follow_path(ppos, false)
		_police_recover(delta, dist)
		if player.vehicle == null and global_position.distance_to(player.global_position) < 5.5:
			return Vector3(0, 0, 1)
		# v0.74.0: duran şüpheli aracın yanında dur (eskiden 4 m/s ile üstüne binip birbirlerini itiyorlardı)
		if player.vehicle != null and absf(float(player.vehicle.speed)) < 2.5 and global_position.distance_to(player.vehicle.global_position) < 4.6 and sees_player:
			return Vector3(0, 0, 1)
		if not sees_player and dist < 6.0:
			return Vector3(0.3, 0, 0)
	elif mode == Mode.POLICE and investigate_pos != Vector3.INF:
		chasing = true
		var dist2: = global_position.distance_to(investigate_pos)
		if dist2 < 10.0:
			if police_sys:
				police_sys.car_arrived(self)
			return Vector3(0, 0, 1)
		_repath_t -= delta
		if _repath_t <= 0.0 or _path.is_empty():
			_repath_t = 2.0
			_path = world.road_path(global_position, investigate_pos)
			_path_i = 1 if _path.size() > 1 else 0
		target = _follow_path(investigate_pos, false)
	elif mode == Mode.POLICE:
		var pr: Array = world.patrol_route
		var pa: Vector3 = pr[(_patrol_i - 1 + pr.size()) % pr.size()]
		var pb: Vector3 = pr[_patrol_i]
		var flat: = Vector3(global_position.x, 0, global_position.z)

		if flat.distance_to(pb) < 9.0 or (pb - pa).dot(pb - flat) < 0.0:
			_patrol_i = (_patrol_i + 1) % pr.size()
			pa = pb
			pb = pr[_patrol_i]
		target = _lane_target(pa, pb)

		_patrol_chk_t += delta
		if _patrol_chk_t > 6.0:
			_patrol_chk_t = 0.0
			_patrol_stuck = _patrol_stuck + 6.0 if flat.distance_to(_patrol_last) < 4.0 else 0.0
			_patrol_last = flat
		if _patrol_stuck > 8.0 and (player == null or global_position.distance_to(player.global_position) > 35.0 or not _on_screen()):
			_patrol_stuck = 0.0
			var np: Vector3 = pr[_patrol_i]
			var nxt: Vector3 = pr[(_patrol_i + 1) % pr.size()]
			global_position = np + Vector3(0, 0.3, 0)
			look_at(Vector3(nxt.x, global_position.y, nxt.z), Vector3.UP)
			speed = 0.0
			_v = Vector3.ZERO
			velocity = Vector3.ZERO
			reset_physics_interpolation()
	else:
		if _path.is_empty() or _path_i >= _path.size():
			var g: AStar3D = world.graph
			var did: int = randi() % g.get_point_count()
			for _k in 6:
				if g.get_point_connections(did).size() >= 2:
					break
				did = randi() % g.get_point_count()
			var dest: = g.get_point_position(did)
			_path = world.road_path(global_position, dest)
			_path_i = 0
			if _path.size() < 2:
				_path = PackedVector3Array()
				return Vector3(0, 0, 1)
		target = _follow_path(Vector3.ZERO, true)
		if _red_light_ahead():
			_jn_unwait()
			return Vector3(0, 0, 1)

	# v0.27.1: yeni sürüş denetçisi — ileri bakışlı takip, viraj öncesi yavaşlama, PD direksiyon,
	# üç bıyık + iki yan ışınla duvar/araç kaçınma, hedef hıza göre gaz/fren.
	var f: = forward()
	var to: = target - global_position
	to.y = 0
	var ang: = f.signed_angle_to(to.normalized(), Vector3.UP) if to.length() > 0.1 else 0.0
	var ang2: = ang
	if _preview != Vector3.INF:
		var to2: = _preview - global_position
		to2.y = 0
		if to2.length() > 0.5:
			ang2 = f.signed_angle_to(to2.normalized(), Vector3.UP)
	var cap: = maxf(4.0, vmax * _speed_cap())
	var corner: = clampf(1.0 - maxf(absf(ang), absf(ang2) * 0.85) / 1.05, 0.22, 1.0)
	var want_v: = maxf(4.5, cap * corner)
	if _preview == Vector3.INF and to.length() < 12.0 and mode == Mode.POLICE:
		want_v = minf(want_v, maxf(4.0, to.length() * 1.1))
	var d_ang: = (ang - _last_ang) / maxf(delta, 0.001)
	_last_ang = ang
	var steer_v: = clampf(ang * 1.6 + clampf(d_ang, -6.0, 6.0) * 0.05, -1.0, 1.0)

	# v0.28.0: çevredeki araçları tahmin ederek takip mesafesi, kavşakta yol verme, polise sağa çekilme
	var aw: = _car_awareness(f, delta)
	want_v = minf(want_v, aw.x)
	# v0.32.0: kavşak sırası (kovalamacadaki polis hariç)
	var jcap: = INF
	if chasing:
		_jn_release()
		_jn_unwait()
	else:
		jcap = _junction_cap(f)
		want_v = minf(want_v, jcap)
	steer_v = clampf(steer_v + aw.z, -1.0, 1.0)
	var space: = get_world_3d().direct_space_state
	var half_l: = float(_cdef()["L"]) * 0.5
	var from: = global_position + Vector3(0, 0.75, 0) + f * (half_l + 0.2)
	var look: = 5.0 + absf(speed) * 0.85
	var mask_all: = 1 | (1 << 2) | (1 << 3) | (1 << 1)
	var q: = PhysicsRayQueryParameters3D.create(from, from + f * look, mask_all)
	q.exclude = [get_rid()]
	var hit: = space.intersect_ray(q)
	var brake: = 1.0 if aw.y > 0.5 or jcap < 0.6 else 0.0
	if dbg_log:
		dbg_why = "jn%d w%d jcap=%.1f aw=%.1f/%.0f by=%s" % [_jn_i, _jn_wait_i, jcap, aw.x, aw.y, dbg_by]
	# yan bıyıklar: duvara/araca yaklaşınca yumuşakça uzaklaş
	var wl: = look * 0.75
	var dl: = _ray_free(space, from, f.rotated(Vector3.UP, 0.38), wl, mask_all)
	var dr: = _ray_free(space, from, f.rotated(Vector3.UP, -0.38), wl, mask_all)
	var side_from: = global_position + Vector3(0, 0.75, 0)
	var sl: = _ray_free(space, side_from, f.rotated(Vector3.UP, 1.2), 2.6, 1)
	var sr: = _ray_free(space, side_from, f.rotated(Vector3.UP, -1.2), 2.6, 1)
	var push: = (1.0 - dr / wl) - (1.0 - dl / wl)
	push += ((1.0 - sr / 2.6) - (1.0 - sl / 2.6)) * 0.6
	steer_v = clampf(steer_v + push * 0.8, -1.0, 1.0)
	if not hit.is_empty():
		var hd: = from.distance_to(hit["position"])
		var collider: Object = hit["collider"]
		var is_target_player: = chasing and (collider == player or (player != null and collider == player.vehicle))
		var blocks_lane: bool = collider is CharacterBody3D and not (collider is Car and collider.mode == Mode.PARKED)
		if not is_target_player:
			if mode == Mode.TRAFFIC and blocks_lane and (_wait_t < 9.0 or not (collider is Car)):
				if hd < (8.5 if not (collider is Car) else 7.0):
					brake = 1.0
					want_v = 0.0
					_wait_t += delta
				else:
					want_v = minf(want_v, maxf(2.0, (hd - 6.0) * 1.2))
			elif mode == Mode.TRAFFIC and not (collider is Car):
				want_v = minf(want_v, maxf(3.0, hd * 0.9))
			else:
				# engel: boş tarafa dön, mesafeye göre yavaşla
				var avoid: = 1.0 if dl > dr else -1.0
				var urgency: = clampf(1.0 - hd / look, 0.0, 1.0)
				steer_v = clampf(steer_v * (1.0 - urgency * 0.6) + avoid * urgency * 0.9, -1.0, 1.0)
				want_v = minf(want_v, maxf(3.0, hd * 1.1))
				if hd < 3.0 and absf(speed) > 5.0:
					brake = 1.0
	# v0.74.0: yaya koridoru — tek orta ışın yandaki yayayı kaçırıyor, araba insanlara çarpıyordu;
	# aracın genişliğinde bir kutu ile önü taranır, yaya varsa mesafeye göre yavaşla/dur, gerekirse korna
	var pd: = _ped_ahead(space, f, half_l, 4.0 + maxf(speed, 0.0) * 1.15)
	if pd < INF:
		want_v = minf(want_v, maxf(0.0, (pd - 2.8) * 0.85))
		if pd < 3.2 + maxf(speed, 0.0) * 0.35:
			brake = 1.0
			want_v = 0.0
		_horn_cd -= delta
		if _horn_cd <= 0.0 and pd < 9.0 and _on_screen():
			_horn_cd = randf_range(4.0, 7.0)
			Sfx.play_at("horn", global_position, get_parent(), -12.0, randf_range(0.9, 1.1))
	if brake < 0.5:
		_wait_t = maxf(0.0, _wait_t - delta * 0.5)
	# geri dönüş (hedef arkada kaldıysa): önü dar ise üç noktada dönüş — geri vites, ters direksiyon
	if absf(ang) > 1.75 and absf(speed) < 7.0 and _reverse_t <= 0.0 and not _car_behind(f, 6.0):
		var front_free: = _ray_free(space, from, f, 7.0, 1 | (1 << 2))
		if front_free < 6.5:
			_turn_t = 1.1
	if _turn_t > 0.0:
		_turn_t -= delta
		if absf(ang) < 0.9:
			_turn_t = 0.0
		elif _car_behind(f, 1.8):
			_turn_t = 0.0
		else:
			return Vector3(-0.6, - signf(ang), 0)
	# hız denetimi
	var thr: = 0.0
	if brake < 0.5:
		if speed > want_v + 1.8:
			brake = 1.0
		else:
			thr = clampf(want_v / cap, 0.12, 1.0)

	var real_v: = Vector3(get_real_velocity().x, 0, get_real_velocity().z).length()
	# v0.32.0: uzun süre sıkışan trafik aracı (görüş dışında, oyuncudan uzakta) boş bir yol noktasına alınır
	if mode == Mode.TRAFFIC:
		_jam_t = _jam_t + delta if real_v < 0.5 and jcap > 0.6 else maxf(0.0, _jam_t - delta * 2.0)
		if _jam_t > 40.0 and player != null and global_position.distance_to(player.global_position) > 45.0 and not _on_screen():
			_jam_t = 0.0
			_jn_release()
			_jn_unwait()
			_unjam()
			return Vector3(0, 0, 1)
	if real_v < 0.7 and thr > 0.15 and brake < 0.5:
		_stuck_t += delta
	else:
		_stuck_t = maxf(0.0, _stuck_t - delta)
	if _stuck_t > 1.0:
		_stuck_t = 0.0
		if not _car_behind(f, 6.0):   # v0.28.0: arkada araç varken geri vitese takma
			_reverse_t = 1.2
	if _reverse_t > 0.0:
		_reverse_t -= delta
		if _car_behind(f, 1.8):   # v0.32.0: geri giderken arkadakine çarpma
			_reverse_t = 0.0
			return Vector3(0, 0, 1)
		return Vector3(-1.0, - steer_v, 0)
	return Vector3(thr, steer_v, brake)


func _unjam() -> void:
	var g: AStar3D = world.graph
	for _k in 12:
		var id: int = randi() % g.get_point_count()
		var cons: = g.get_point_connections(id)
		if cons.size() < 2:
			continue
		var a: = g.get_point_position(id)
		var b: = g.get_point_position(cons[0])
		var d: = (b - a)
		d.y = 0.0
		if d.length() < 20.0:
			continue
		d = d.normalized()
		var p: = a + d * 14.0 + d.cross(Vector3.UP) * _lane_w(a, b)
		if player != null and p.distance_to(player.global_position) < 60.0:
			continue
		var free: = true
		for o in all_cars:
			if o != self and is_instance_valid(o) and (o as Node3D).global_position.distance_to(p) < 9.0:
				free = false
				break
		if not free:
			continue
		global_position = p + Vector3(0, 0.3, 0)
		look_at(global_position + d, Vector3.UP)
		speed = 0.0
		_v = Vector3.ZERO
		velocity = Vector3.ZERO
		_path = PackedVector3Array()
		_blk_t = 0.0
		_blk_by = null
		reset_physics_interpolation()
		return

func _red_light_ahead() -> bool:
	var f: = forward()
	var p: = global_position
	for mz in WorldBuilder.MAIN_Z:
		for ix in WorldBuilder.X_ROADS:
			if absf(f.x) > 0.7 and absf(p.z - mz) < 7.0:
				var d: float = (ix - p.x) * signf(f.x) - (world.SIDE_HALF + 3.0)
				if d > -1.0 and d < 9.0 and world.light_state("ana") != "green":
					return true
			elif absf(f.z) > 0.7 and absf(p.x - ix) < 4.5:
				var d2: float = (mz - p.z) * signf(f.z) - (world.MAIN_HALF + 3.0)
				if d2 > -1.0 and d2 < 9.0 and world.light_state("yan") != "green":
					return true
	return false

func _ray_free(space: PhysicsDirectSpaceState3D, from: Vector3, dir: Vector3, length: float, mask: int) -> float:
	var q: = PhysicsRayQueryParameters3D.create(from, from + dir * length, mask)
	q.exclude = [get_rid()]
	var h: = space.intersect_ray(q)
	return length if h.is_empty() else from.distance_to(h["position"])

func _follow_path(final_target: Vector3, use_lane: bool) -> Vector3:
	_preview = Vector3.INF
	if _path.is_empty():
		return final_target
	_path_i = clampi(_path_i, 0, _path.size() - 1)
	var wp: = _path[_path_i]
	var prev: Vector3 = _path[_path_i - 1] if _path_i > 0 else global_position
	var seg: = wp - prev
	seg.y = 0
	var rel: = wp - global_position
	rel.y = 0
	if rel.length() < 8.0 or (seg.length() > 0.5 and seg.dot(rel) < 0.0):
		_path_i += 1
		if _path_i >= _path.size():
			return final_target if not use_lane else wp
	var la: = clampf(4.0 + absf(speed) * 0.45, 5.0, 12.0)
	var pv: = la * 2.5
	if mode == Mode.POLICE and chasing:
		# v0.74.0: hızlı kovalamacada virajı daha erken gör (fren mesafesi hızla büyür)
		la = clampf(4.0 + absf(speed) * 0.5, 5.0, 16.0)
		pv = maxf(la * 2.5, absf(speed) * 2.1)
	_preview = _path_point_ahead(pv, use_lane, final_target)
	return _path_point_ahead(la, use_lane, final_target)

## v0.27.1: yol çizgisinde (gerekirse şerit kaydırmalı) mevcut konumdan `dist` metre ilerideki nokta
func _path_point_ahead(dist: float, use_lane: bool, final_target: Vector3) -> Vector3:
	var i: = maxi(_path_i - 1, 0)
	var pos: = global_position
	if _path.size() < 2:
		return _path[0]
	var a: Vector3 = _path[i]
	var b: Vector3 = _path[mini(i + 1, _path.size() - 1)]
	var d: = b - a
	d.y = 0
	var cur: = a
	if d.length() > 0.1:
		var t: = clampf((pos - a).dot(d.normalized()), 0.0, d.length())
		cur = a + d.normalized() * t
	# v0.27.1: araç henüz bu yol parçasına girmediyse köşeyi kesme — önce köşeye yaklaş
	var off: = Vector2(pos.x - cur.x, pos.z - cur.z).length()
	if use_lane:
		off = maxf(0.0, off - _lane_w(a, b))
	var remaining: = maxf(0.0, dist - off * 1.6)
	if remaining <= 0.01:
		var dd: = d.normalized() if d.length() > 0.1 else forward()
		return cur + (dd.cross(Vector3.UP) * _lane_w(a, b) if use_lane else Vector3.ZERO)
	while true:
		var seg: = b - cur
		seg.y = 0
		var ln: = seg.length()
		var dir: = (b - a)
		dir.y = 0
		dir = dir.normalized() if dir.length() > 0.1 else forward()
		if ln >= remaining:
			var pt: = cur + seg.normalized() * remaining if ln > 0.01 else b
			return pt + (dir.cross(Vector3.UP) * _lane_w(a, b) if use_lane else Vector3.ZERO)
		remaining -= ln
		i += 1
		if i + 1 >= _path.size():
			if use_lane:
				return b + dir.cross(Vector3.UP) * _lane_w(a, b)
			return final_target if final_target != Vector3.ZERO else b
		a = _path[i]
		b = _path[i + 1]
		cur = a
	return b

func _lane_w(a: Vector3, b: Vector3) -> float:
	return 3.4 if absf(a.z) < 1.0 and absf(b.z) < 1.0 else 2.0

func _lane_target(a: Vector3, b: Vector3) -> Vector3:
	var d: = (b - a)
	d.y = 0
	if d.length() < 0.1:
		return b
	d = d.normalized()
	var right: = d.cross(Vector3.UP)
	var lane: = _lane_w(a, b)
	var p: = global_position - a
	var la: = clampf(4.0 + absf(speed) * 0.45, 5.0, 12.0)
	var t: = clampf(p.dot(d) + la, 0.0, (b - a).length())
	_preview = a + d * clampf(p.dot(d) + la * 2.5, 0.0, (b - a).length()) + right * lane
	return a + d * t + right * lane

func make_parked() -> void :
	mode = Mode.PARKED
	chasing = false
	speed = 0.0




func _update_body(delta: float, braking: bool) -> void :
	if _body == null:
		return
	var acc: = (speed - _prev_speed) / maxf(delta, 0.001)
	_prev_speed = speed
	var lat_acc: = steer * speed * speed / 18.0
	var t_pitch: = clampf(acc * 0.0045, -0.05, 0.045)
	var t_roll: = clampf( - lat_acc * 0.0022, -0.06, 0.06)
	_pitch_v += ((t_pitch - _pitch) * 90.0 - _pitch_v * 11.0) * delta
	_roll_v += ((t_roll - _roll) * 70.0 - _roll_v * 9.0) * delta
	_pitch += _pitch_v * delta
	_roll += _roll_v * delta
	_body.rotation = Vector3(_pitch, 0, _roll)

	var s01: = clampf(absf(speed) / vmax, 0.0, 1.0)
	var edges: = [0.0, 0.16, 0.33, 0.52, 0.74, 1.01]
	gear = 1
	for g in range(1, 6):
		if s01 >= edges[g]:
			gear = g + 1
	gear = mini(gear, 5)
	rpm01 = clampf((s01 - edges[gear - 1]) / (edges[gear] - edges[gear - 1]), 0.0, 1.0)
	if speed < -0.3:
		gear = 0

	if mode != Mode.PLAYER or main_fx() == null:
		return
	var hard_brake: = braking and absf(speed) > 9.0
	_skid_t -= delta
	if (slip > 3.0 or hard_brake) and is_on_floor():
		if _skid_t <= 0.0:
			_skid_t = 0.04
			var fx = main_fx()
			var b: = global_transform.basis
			var d: = (_v.normalized() if _v.length() > 0.5 else forward())
			for wp in [_rear_l, _rear_r]:
				var p: Vector3 = global_transform * wp
				p.y = 0.03
				fx.skid(p, d, minf(1.0, (slip + (6.0 if hard_brake else 0.0)) / 10.0))
				if slip > 4.5 or (hard_brake and absf(speed) > 14.0):
					fx.tire_smoke(p + Vector3(0, 0.15, 0), - d * 1.5 + b.y * 0.6)
	elif absf(last_throttle) > 0.7 and absf(speed) < 4.0 and randf() < 0.3:
		var fx2 = main_fx()
		fx2.exhaust(global_transform * _exhaust, forward() * -0.6)

var _fx_ref = null
func main_fx():
	if _fx_ref == null and player != null and player.get("main") != null:
		_fx_ref = player.main.fx
	return _fx_ref


func _on_screen() -> bool:
	var cam: = get_viewport().get_camera_3d()
	if cam == null:
		return false
	return not cam.is_position_behind(global_position) and global_position.distance_to(cam.global_position) < 80.0


## v0.28.0: araç farkındalığı → Vector3(istenen azami hız, fren(0/1), direksiyon eki)
func _car_awareness(f: Vector3, _delta: float) -> Vector3:
	var right: = f.cross(Vector3.UP)
	var my_v: = f * speed
	var cap_v: = INF
	var brk: = 0.0
	var steer_add: = 0.0
	var my_half: = float(_cdef()["L"]) * 0.5
	var police_chase: bool = mode == Mode.POLICE and chasing
	dbg_by = ""
	var blocker: Object = null
	_ign_t = maxf(0.0, _ign_t - _delta)
	for o in all_cars:
		if o == self or not is_instance_valid(o) or not o.is_inside_tree():
			continue
		if _ign_t > 0.0 and o == _ign:
			# kilitlenmeyi çözen araç: diğerini yandan yavaşça dolaş, yalnız temas çok yakınsa dur
			var rel_i: Vector3 = o.global_position - global_position
			var l_i: = rel_i.dot(right)
			if rel_i.dot(f) > 0.0 and rel_i.length() < 9.0:
				steer_add += 0.7 if l_i > 0.0 else -0.7
				cap_v = minf(cap_v, 2.5)
				var oh_i: float = float(o._cdef()["L"]) * 0.5
				if rel_i.dot(f) < my_half + oh_i + 1.0 and absf(l_i) < 2.1:
					brk = 1.0
					cap_v = 0.0
			continue
		var rel: Vector3 = o.global_position - global_position
		rel.y = 0.0
		var dist: = rel.length()
		if dist > 26.0:
			continue
		var is_player_car: bool = player != null and o == player.vehicle
		if police_chase and is_player_car:
			continue   # kovalanan araç: ona yaklaşmak istiyoruz
		var a: = rel.dot(f)
		var l: = rel.dot(right)
		var o_half: float = float(o._cdef()["L"]) * 0.5 if o.has_method("_cdef") else 2.2
		var ov: Vector3 = o.forward() * float(o.speed) if o.mode != Mode.PARKED else Vector3.ZERO
		# polis kovalamacası arkadan geliyorsa trafik sağa çekilir
		if mode == Mode.TRAFFIC and o.mode == Mode.POLICE and o.chasing and a < -2.0 and a > -32.0 and absf(l) < 4.5:
			steer_add += 0.45
			cap_v = minf(cap_v, 4.0)
		if o.mode == Mode.PARKED:
			continue   # park hâlindekiler ışınlarla aşılıyor
		# 0) v0.32.0: gövde izdüşümü — öndeki aracın (dönen/çapraz duran dahil) herhangi bir noktası
		# benim önümdeki koridora giriyorsa takip mesafesi uygula; merkez çizgisine bakmak yan duranı kaçırıyordu
		if a > -o_half and a < (20.0 if not police_chase else 14.0 + maxf(speed, 0.0) * 0.6):
			var of0: Vector3 = o.forward()
			var or0: = of0.cross(Vector3.UP)
			var ow: float = float(o._cdef().get("W", 1.9)) * 0.5 if o.has_method("_cdef") else 0.95
			var corr: = float(_cdef().get("W", 1.9)) * 0.5 + 0.45
			var gapc: = INF
			for ia in 5:
				for il in 3:
					var c: Vector3 = rel + of0 * (o_half * (ia / 2.0 - 1.0)) + or0 * (ow * (il - 1.0))
					var ca: = c.dot(f)
					if ca > my_half - 0.3 and absf(c.dot(right)) < corr:
						gapc = minf(gapc, ca - my_half)
			if gapc < INF and police_chase and o.mode == Mode.POLICE:
				pass   # diğer ekip araçları: birbirini beklemesinler (kilitleniyorlardı), yalnız yan bıyıklar ayırır
			elif gapc < INF and police_chase:
				# v0.74.0: kovalamacadaki polis önündeki sivil araca gömülmesin — boş yana kır, gerekirse yavaşla
				var o_fwd1: = maxf(0.0, ov.dot(f))
				var safe1: = 2.0 + maxf(speed - o_fwd1, 0.0) * 0.55
				if gapc < safe1:
					var lo: = rel.dot(right)
					steer_add += (-0.75 if lo > 0.0 else 0.75) * clampf(1.0 - gapc / safe1, 0.25, 1.0)
					cap_v = minf(cap_v, o_fwd1 + maxf(2.5, gapc * 1.2))
				if gapc < 1.2 and speed > 2.5:
					brk = 1.0
			elif gapc < INF:
				var o_fwd0: = maxf(0.0, ov.dot(f))
				var safe0: = 2.6 + maxf(speed, 0.0) * 0.95
				if gapc < safe0:
					cap_v = minf(cap_v, o_fwd0 + maxf(0.0, gapc - 2.4) * 0.7)
				if gapc < 1.8:
					brk = 1.0
					cap_v = 0.0
					blocker = o
					if dbg_log:
						dbg_by = "fp:%d" % (o.get_instance_id() % 10000)
		# 1) takip: aynı şeritte öndeki araç
		var lane_w: = 1.9 + clampf(a * 0.04, 0.0, 0.8)
		if a > 0.0 and absf(l) < lane_w:
			var gap: = a - my_half - o_half
			var o_fwd: = ov.dot(f)
			if police_chase:
				# polis: yavaş aracı yandan geç
				if gap < 9.0 and o_fwd < speed - 2.0:
					steer_add += (-0.65 if l > 0.0 else 0.65) * clampf(1.0 - gap / 9.0, 0.2, 1.0)
					cap_v = minf(cap_v, maxf(o_fwd + 4.0, 7.0))
				if gap < 1.6 and (speed > 2.5 or o.mode != Mode.POLICE):
					brk = 1.0
					if o.mode != Mode.POLICE:
						blocker = o
			else:
				var safe: = 3.2 + maxf(speed, 0.0) * 1.05   # v0.74.0: takip mesafesi açıldı (2.5+0.9v)
				if gap < safe:
					cap_v = minf(cap_v, maxf(0.0, o_fwd) + maxf(0.0, gap - 3.0) * 0.7)
				if gap < 2.6:
					brk = 1.0
					cap_v = 0.0
					blocker = o
			continue
		# 2) kesişen yol: en yakın yaklaşma tahmini
		var dv: Vector3 = ov - my_v
		var dv2: = dv.length_squared()
		if dv2 < 0.5:
			continue
		var t: = - rel.dot(dv) / dv2
		if t <= 0.0 or t > 3.2:
			continue
		var closest: = rel + dv * t
		if closest.length() > 3.8:
			continue
		if a < -1.0 and ov.dot(f) > 0.0:
			continue   # arkamdan aynı yöne gelen: o bana göre ayarlar
		# kim yol verir? iki aracın yön doğrularının kesiştiği noktaya daha geç varan; eşitse sağdan gelene yol verilir
		var of: Vector3 = o.forward()
		var den: = f.x * of.z - f.z * of.x
		var i_yield: bool
		if absf(den) < 0.25:
			i_yield = a < 0.0 or (absf(a) < 1.0 and get_instance_id() > o.get_instance_id())
		else:
			var s1: = (rel.x * of.z - rel.z * of.x) / den
			var s2: = (rel.x * f.z - rel.z * f.x) / den
			var t1: = s1 / maxf(absf(speed), 1.5)
			var t2: = s2 / maxf(ov.length(), 1.5)
			if s1 < -2.0:
				i_yield = false
			elif s2 < -2.0:
				i_yield = true
			elif absf(t1 - t2) < 0.5:
				i_yield = l > 0.0
			else:
				i_yield = t1 > t2
		if is_player_car:
			i_yield = true
		if police_chase and not is_player_car:
			i_yield = t < 1.0 and i_yield
		if i_yield:
			cap_v = minf(cap_v, 1.5 if t < 1.4 else 4.0)
			if t < 1.1:
				brk = 1.0
				if dbg_log:
					dbg_by = "y:%d" % (o.get_instance_id() % 10000)
	# v0.32.0: kilitlenme çözücü — birbirini bekleyen araçlar (karşı karşıya, döngü) sonsuza dek durmasın:
	# döngüdeki en küçük kimlikli araç geri çekilir ve kısa süre o aracı yok sayar
	if blocker != null and absf(speed) < 0.6:
		if blocker == _blk_by:
			_blk_t += _delta
		else:
			_blk_by = blocker
			_blk_t = 0.0
	else:
		_blk_t = maxf(0.0, _blk_t - _delta * 2.0)
		if _blk_t <= 0.0:
			_blk_by = null
	if _blk_t > 3.0 and is_instance_valid(_blk_by):
		var cyc: Array = [self]
		var cur: Object = _blk_by
		var is_cycle: = false
		for _s in 5:
			if cur == null or not is_instance_valid(cur):
				break
			if cur == self:
				is_cycle = true
				break
			cyc.append(cur)
			cur = cur._blk_by if cur is Car else null
		if is_cycle:
			var lowest: = true
			for c in cyc:
				if c != self and c.get_instance_id() < get_instance_id():
					lowest = false
			if lowest:
				if not _car_behind(f, 6.0):
					_reverse_t = 2.2
				_ign = _blk_by
				_ign_t = 5.0
				_blk_t = 0.0
				_blk_by = null
		elif _blk_t > 25.0:
			_ign = _blk_by
			_ign_t = 4.0
			_blk_t = 0.0
	return Vector3(cap_v, brk, clampf(steer_add, -0.9, 0.9))


func _car_behind(f: Vector3, rng: float) -> bool:
	var right: = f.cross(Vector3.UP)
	for o in all_cars:
		if o == self or not is_instance_valid(o):
			continue
		var rel: Vector3 = o.global_position - global_position
		var a: = rel.dot(f)
		if a < 0.0 and a > - rng - float(_cdef()["L"]) and absf(rel.dot(right)) < 2.4:
			return true
	return false


var _horn_cd: = 0.0
var _ped_t: = 0.0
var _ped_d: = INF
var _ped_box: BoxShape3D

## v0.74.0: önündeki yaya (NPC ya da yaya oyuncu) — en yakın olanın ön tampona uzaklığı, yoksa INF.
## Kovalamacadaki polis, yakaladığı yaya oyuncuyu "engel" saymaz.
func _ped_ahead(space: PhysicsDirectSpaceState3D, f: Vector3, half_l: float, look: float) -> float:
	_ped_t -= get_physics_process_delta_time()
	if _ped_t > 0.0:
		return _ped_d
	_ped_t = 0.1
	_ped_d = INF
	if _ped_box == null:
		_ped_box = BoxShape3D.new()
	var w: = float(_cdef().get("W", 1.9)) + 1.1
	_ped_box.size = Vector3(w, 1.6, look)
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = _ped_box
	q.collision_mask = (1 << 3) | (1 << 1)
	q.exclude = [get_rid()]
	var c: = global_position + Vector3(0, 0.9, 0) + f * (half_l + look * 0.5)
	q.transform = Transform3D(Basis.looking_at(f, Vector3.UP), c)
	for h in space.intersect_shape(q, 12):
		var o: Object = h["collider"]
		if o == null or not (o is Node3D):
			continue
		if chasing and player != null and o == player:
			continue
		if o.get("state") != null and o is NPC and (o as NPC).state in [NPC.S.DOWN, NPC.S.DEAD]:
			continue
		var a: = ((o as Node3D).global_position - global_position).dot(f) - half_l
		_ped_d = minf(_ped_d, maxf(0.0, a))
	return _ped_d

var _path_goal: = Vector3.INF
var _rec_t: = 0.0
var _rec_n: = 0
var _rec_win: = 0.0

## v0.74.0: rotanın ilk noktası — en yakın kavşak arkada kaldıysa (araç zaten ilk iki nokta arasındaysa)
## onu atla; önündeyse önce ona git (eskiden hep 1'den başlıyor, köşeyi kesip binaya giriyordu)
func _path_start_index() -> int:
	if _path.size() < 2:
		return 0
	var p0: = _path[0]
	var p1: = _path[1]
	var seg: = p1 - p0
	seg.y = 0.0
	var rel: = global_position - p0
	rel.y = 0.0
	if rel.length() < 7.0 or (seg.length() > 0.5 and seg.dot(rel) > 0.0 and absf(seg.normalized().cross(Vector3.UP).dot(rel)) < 9.0):
		return 1
	return 0

## v0.74.0: kovalamacada geride kalan/sıkışan polis — ekrandan uzaktaysa ve oyuncu da uzaktaysa
## oyuncuya doğru bakan boş bir şeride alınır (kovalamaca kopmasın, duvar dibinde dönüp durmasın)
func _police_recover(delta: float, dist: float) -> void:
	_rec_win += delta
	if _rec_win > 12.0:
		_rec_win = 0.0
		_rec_n = 0
	if _reverse_t > 0.0 and _rec_t <= 0.0:
		_rec_n += 1
		_rec_t = 1.5
	_rec_t -= delta
	var far: = dist > 130.0
	var stuck: = _rec_n >= 3
	if not (far or stuck) or main_ref() == null or _on_screen():
		return
	if player != null and global_position.distance_to(player.global_position) < 45.0:
		return
	var pp: Vector3 = player.global_position if player.vehicle == null else player.vehicle.global_position
	var xf: Array = main_ref().free_road_spot(pp, 55.0, 95.0, pp, true)
	if xf.is_empty():
		return
	global_position = xf[0]
	rotation = Vector3(0, float(xf[1]), 0)
	speed = 6.0
	_v = forward() * speed
	velocity = _v
	_path = PackedVector3Array()
	_reverse_t = 0.0
	_turn_t = 0.0
	_stuck_t = 0.0
	_rec_n = 0
	_rec_win = 0.0
	reset_physics_interpolation()

func main_ref() -> Node:
	if police_sys != null:
		return police_sys.main
	if player != null and player.get("main") != null:
		return player.main
	return null

static var _crash_rep_ms: = 0
## v0.74.0: sert araç–araç çarpışması çevredeki yayalara "kaza" olarak duyurulur (bakışırlar, söylenirler)
func _report_crash(other: Object, impact: float) -> void:
	var now: = Time.get_ticks_msec()
	if now - _crash_rep_ms < 4000:
		return
	_crash_rep_ms = now
	var m: = main_ref()
	if m == null or m.get("events") == null:
		return
	m.events.report("arac_kaza", self, other as Node3D, global_position, clampf(impact / 8.0, 0.6, 1.5), false)

var _los_t: = 0.0
var _los_ok: = true
func _los_clear(p: Vector3) -> bool:
	_los_t -= get_physics_process_delta_time()
	if _los_t > 0.0:
		return _los_ok
	_los_t = 0.25
	# v0.74.0: tek ince ışın bina köşesinin yanından geçip "yol açık" diyordu, polis köşeye gömülüyordu —
	# artık araç genişliğinde üç ışın (orta + iki yan) bakılıyor
	var space: = get_world_3d().direct_space_state
	var a: = global_position + Vector3(0, 0.8, 0)
	var b: = p + Vector3(0, 0.8, 0)
	var side: = (b - a).cross(Vector3.UP)
	side.y = 0.0
	side = side.normalized() * 1.15 if side.length() > 0.01 else Vector3.ZERO
	_los_ok = true
	for off in [Vector3.ZERO, side, - side]:
		var q: = PhysicsRayQueryParameters3D.create(a + off, b + off, 1)
		q.exclude = [get_rid()]
		if not space.intersect_ray(q).is_empty():
			_los_ok = false
			break
	return _los_ok
