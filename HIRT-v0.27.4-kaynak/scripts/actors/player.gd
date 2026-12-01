class_name Player
extends CharacterBody3D


const WALK_SPEED: = 3.6
const RUN_SPEED: = 7.2
const JUMP_VELOCITY: = 7.0
const ACCEL: = 14.0

var cam_yaw: float = 0.0
var move_input: = Vector2.ZERO
var model: HumanModel
var detector: Area3D
var vehicle: Node = null
var frozen: = false
const GANG_DMG_MULT: = 0.55
var blocks_made: = 0
var _step_d: = 0.0

var _windup: = -1.0
var _attack_cd: = 0.0
var _dodge_t: = 0.0
var _dodge_cd: = 0.0
var _dodge_dir: = Vector3.ZERO
var _combo: = 0
var _combo_t: = 0.0
var _stagger: = 0.0
var _no_dmg_t: = 10.0
var blocking: = false
var lock_target: Node3D = null
var down: = false
var crouching: = false
var main: Node
var _windup_need: = 0.15

var _charge_t: = -1.0
var _parry_t: = 0.0
var _punch_mult: = 1.0
var _punch_heavy: = false
var _punch_kind: = ""
var punches_thrown: = {}
const CHARGE_T: = 0.42
# v0.33.0: bıçak kombosu [tür, animasyon, hasar çarpanı, süre, vuruş anı]
const KNIFE_CHAIN: = [
	["slash", "slash", 0.9, 0.36, 0.15],
	["backslash", "backslash", 1.0, 0.36, 0.15],
	["thrust", "thrust", 1.35, 0.4, 0.18],
]
# v0.34.0: sopa kombosu [tür, animasyon, hasar çarpanı, süre, vuruş anı]
const BAT_CHAIN: = [
	["swing", "swing", 1.0, 0.5, 0.25],
	["swing_back", "swing_back", 1.0, 0.5, 0.25],
	["bat_chop", "bat_chop", 1.45, 0.56, 0.29],
]
var _fight_scan: = 0.0
var _in_fight: = false
var _lunge_t: = 0.0
var _lunge_v: = Vector3.ZERO
var melee: MeleeSystem
var _floor_t: = 0.0
var _floor_total: = 0.0
var _bleeds: Array = []   # [npc, kalan sn, saniyede hasar]
static var _hs_n: = 0

const PUNCH_CHAIN: = [
	["jab_l", "jab", true, 0.85, false, 0.32, 0.12], 
	["cross", "cross", false, 1.05, false, 0.34, 0.13], 
	["hook_l", "hook", true, 1.2, false, 0.38, 0.17], 
	["upper", "uppercut", false, 1.55, true, 0.48, 0.24], 
]

var aiming: = false
var _fire_cd: = 0.0
var _bloom: = 0.0
var _reload_t: = -1.0
var _reload_dur: = 1.0
var last_hit_marker: = 0.0
var last_hit_head: = false
var last_kill_marker: = 0.0
var aim_on_enemy: = false
var _since_shot: = 1.0
var last_lethal: = false
const CROUCH_SPEED: = 1.9
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

var _last_pos: = Vector3.ZERO

func _ready() -> void :
	Engine.time_scale = 1.0
	_hs_n = 0
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	collision_layer = 1 << 1
	collision_mask = 1 | (1 << 2) | (1 << 3)
	var cs: = CollisionShape3D.new()
	var cap: = CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	add_child(cs)
	model = HumanModel.new()
	add_child(model)
	model.setup_appearance(_look_for(Game.outfit))
	melee = MeleeSystem.new(self)
	detector = Area3D.new()
	detector.collision_layer = 0
	detector.collision_mask = 1 << 5
	detector.monitoring = true
	var dcs: = CollisionShape3D.new()
	var ds: = SphereShape3D.new()
	ds.radius = 1.8
	dcs.shape = ds
	dcs.position = Vector3(0, 0.9, 0)
	detector.add_child(dcs)
	add_child(detector)
	Game.outfit_changed.connect(_on_outfit)
	floor_snap_length = 0.4


func _look_for(id: String) -> Dictionary:
	var o: Dictionary = Game.OUTFITS.get(id, Game.OUTFITS["esofman"])
	var suit: bool = o.get("style", "") == "suit"
	return {"top": o["ust"], "bottom": o["alt"], "hair_col": Game.hair_color, "skin": Color(0.82, 0.62, 0.44), 
		"gender": "m", "hair": str(Game.flags.get("sac_modeli", "fade")), "stubble": str(Game.flags.get("sakal", "stubble")) == "stubble",
		"beard": str(Game.flags.get("sakal", "stubble")) == "beard", "mustache": str(Game.flags.get("sakal", "")) == "mustache", "goatee": str(Game.flags.get("sakal", "")) == "goatee", "mole": true, "nose": 1.35, "build": 0.98, "height": 1.02, 
		"style": o.get("style", "puffer"), "skinny": not suit, "shoes": "dress" if suit else "sneaker", 
		"shoe_col": Color.html(str(Game.flags["shoe_color"])) if Game.flags.has("shoe_color") else o.get("shoe", Color(0.95, 0.95, 0.95)), "accent": Color(0.55, 0.08, 0.1), 
		"gng_code": id if o.get("brand", "") == "GNG" else "", "gng_short": o.get("kategori", "") == "Şort", "mask": bool(o.get("maske", false))}

func _on_outfit(id: String) -> void :
	var r: = model.rotation
	var lk: = _look_for(id)
	if lk.get("mask", false):
		lk["hair"] = "buzz"
		lk["beard"] = false
		lk["mustache"] = false
		lk["goatee"] = false
	model.setup_appearance(lk)
	model.rotation = r

func get_input_vector() -> Vector2:
	var v: = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if Game.has_meta("test_move"):
		var t: Vector2 = Game.get_meta("test_move")
		if t.length() > v.length():
			v = t
	return v.limit_length(1.0)

func _physics_process(delta: float) -> void :
	if global_position.distance_to(_last_pos) > 3.0:
		reset_physics_interpolation()
	_last_pos = global_position
	if vehicle != null:
		if not is_instance_valid(vehicle) or not CarSeats.is_seated(model):
			if not is_instance_valid(vehicle):
				CarSeats.unseat(model)
			return
		model.drive_steer = lerpf(model.drive_steer, float(vehicle.get("steer")), minf(1.0, delta * 8.0))
		model.animate(0.0, delta)
		return
	if main != null and main.get("gym") != null and main.gym.session_active():
		velocity = Vector3.ZERO
		main.gym.physics(delta)
		return
	# v0.85.0: rıhtıma/iskeleye tırmanma animasyonu sürüyor
	if not _climb.is_empty():
		_climb_tick(delta)
		return
	# v0.84.0: denizde yüzme
	if Sea.in_water(global_position) or (swimming and global_position.y < Sea.Y - 0.95 and global_position.x > Sea.MIN_X - 1.0):
		_swim(delta)
		return
	elif swimming:
		end_swim()
	if not is_on_floor():
		velocity.y -= gravity * delta
	_dodge_t = maxf(0.0, _dodge_t - delta)
	_dodge_cd = maxf(0.0, _dodge_cd - delta)
	if _floor_t > 0.0:   # v0.64.0: yere düştü — ragdoll
		_no_dmg_t += delta
		_stagger -= delta
		RagdollController.tick(self, delta)
		velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		move_and_slide()
		model.animate(0.0, delta)
		return
	_combat(delta)
	var inp: = Vector2.ZERO if (frozen or down) else get_input_vector()
	_eat_tick(delta)
	if _eat_t >= 0.0:
		inp *= 0.55
	if _stagger > 0.0:
		inp *= 0.25
	if blocking:
		inp *= 0.45
	var dir: = Vector3(inp.x, 0, inp.y).rotated(Vector3.UP, cam_yaw)
	var running: = Input.is_action_pressed("run")
	var speed: = WALK_SPEED
	if crouching:
		speed = CROUCH_SPEED
		running = false
	if running and dir.length() > 0.1 and Game.stamina > 1.0 and not blocking and _eat_t < 0.0:
		speed = RUN_SPEED
		Game.use_stamina(14.0 * delta)
	else:
		Game.regen_stamina(9.0 * delta)
	speed *= melee.vit.speed_mult()
	if Game.is_gun(Game.equipped) and vehicle == null:
		speed *= 1.0 - 0.014 * float(CombatDB.weapon(Game.equipped).weight) if CombatDB.weapon(Game.equipped) != null else 1.0
	var target: = dir * speed
	var hv: = Vector3(velocity.x, 0, velocity.z)
	hv = hv.move_toward(target, ACCEL * delta * (1.0 if is_on_floor() else 0.35) * speed)
	velocity.x = hv.x
	velocity.z = hv.z
	if not frozen and Input.is_action_just_pressed("jump") and is_on_floor():
		if blocking and _dodge_cd <= 0.0 and Game.stamina >= 18.0:
			_dodge_dir = dir.normalized() if dir.length() > 0.1 else - Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
			_dodge_t = 0.26
			_dodge_cd = 0.85
			Game.use_stamina(18.0)
			_windup = -1.0
			_charge_t = -1.0
		elif crouching:
			set_crouch(false)
		else:
			velocity.y = JUMP_VELOCITY
	if _dodge_t > 0.0:
		velocity.x = _dodge_dir.x * 6.0
		velocity.z = _dodge_dir.z * 6.0
	elif _lunge_t > 0.0:   # v0.33.0: vuruşa adım
		_lunge_t -= delta
		velocity.x = _lunge_v.x
		velocity.z = _lunge_v.z
	move_and_slide()
	if lock_target != null and is_instance_valid(lock_target) and (blocking or _windup >= 0.0):
		var tl: = lock_target.global_position - global_position
		model.rotation.y = lerp_angle(model.rotation.y, atan2(tl.x, tl.z), minf(1.0, delta * 14.0))
	elif hv.length() > 0.3:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(hv.x, hv.z), minf(1.0, delta * 12.0))
	model.crouch = crouching
	model.animate(hv.length(), delta, not is_on_floor())

	if is_on_floor() and hv.length() > 0.5:
		_step_d += hv.length() * delta
		if _step_d > (1.9 if speed > WALK_SPEED else 1.35):
			_step_d = 0.0
			if not crouching:
				Sfx.play("step", -14.0 if speed <= WALK_SPEED else -10.0, randf_range(0.85, 1.15))
				if main:
					main.make_noise(global_position, 4.5 if speed <= WALK_SPEED else 11.0, self, "adim")
	if global_position.y < -10.0:
		global_position = Vector3(global_position.x, 2, global_position.z)
		velocity = Vector3.ZERO

# ------------------------------------------------------------------ v0.84.0: yüzme
var swimming: = false
var _swim_hint: = false

func _swim(delta: float) -> void:
	if not swimming:
		swimming = true
		blocking = false
		set_crouch(false)
		if Game.equipped != "":
			Game.equip("")
		Sfx.play_at("impact", global_position, get_parent(), -4.0, 0.45)
		velocity.y *= 0.25
		if not _swim_hint and main:
			_swim_hint = true
			main.hud.show_notify("Yüzüyorsun · Shift: hızlı kulaç · kıyıya merdivenden ya da kumsaldan çık")
	var inp: = Vector2.ZERO if (frozen or down) else get_input_vector()
	var dir: = Vector3(inp.x, 0, inp.y).rotated(Vector3.UP, cam_yaw)
	var fast: bool = Input.is_action_pressed("run") and Game.stamina > 1.0 and dir.length() > 0.1
	var spd: = 5.4 if fast else 3.1   # v0.86.1: yüzme hızlandı (eski 1.9 / 3.3)
	if fast:
		Game.use_stamina(9.0 * delta)
	else:
		Game.regen_stamina(4.0 * delta)
	var hv: = Vector3(velocity.x, 0, velocity.z)
	hv = hv.move_toward(dir * spd, 5.5 * delta)
	velocity.x = hv.x
	velocity.z = hv.z
	var t: = fmod(Time.get_ticks_msec() / 1000.0, 3600.0)
	var ty: = Sea.Y - 1.32 + Sea.wave_h(global_position.x, global_position.z, t) * 0.8
	velocity.y = lerpf(velocity.y, clampf((ty - global_position.y) * 3.0, -4.0, 3.0), minf(1.0, delta * 6.0))
	move_and_slide()
	if hv.length() > 0.2:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(hv.x, hv.z), minf(1.0, delta * 5.0))
	var mv: = clampf(hv.length() / 3.0, 0.0, 1.0)
	model.swimming = true
	model.swim_speed = hv.length()
	var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
	model.animate(0.0, delta)
	if Input.is_action_just_pressed("jump") and not frozen and not down:
		try_climb()
	if main and main.get("cam"):
		main.cam.swim_lift = 1.0
	_step_d += hv.length() * delta
	if _step_d > 1.6:
		_step_d = 0.0
		Sfx.play_at("impact", global_position + fwd, get_parent(), -18.0, randf_range(0.35, 0.5))

# ------------------------------------------------------------------ v0.85.0: sudan duvara tırmanma
## Yüzerken önünde rıhtım/iskele kenarı varsa (su üstünde 0,5–1,9 m) Boşluk ile tırmanılır:
## uzanıp kenarı yakala → ayaklar duvarda asıl → kollarla çek → dizi kenara at, it → kenarda doğrul →
## (korkuluk varsa) ellerle korkuluğa dayanıp bacakları üstünden aşırarak karşıya atla → yere in, toparlan.
var _climb: Dictionary = {}

func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q: = PhysicsRayQueryParameters3D.create(from, to, collision_mask, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(q)

func try_climb() -> bool:
	var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
	var dirs: = [fwd]
	if lock_target == null:
		var cf: = Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
		dirs.append(cf)
	for d in dirs:
		var o: = Vector3(global_position.x, Sea.Y - 0.1, global_position.z)
		var hit: = _ray(o, o + d * 1.6)
		if hit.is_empty():
			continue
		var n: Vector3 = hit["normal"]
		n.y = 0.0
		if n.length() < 0.7:
			continue
		n = n.normalized()
		var face: Vector3 = hit["position"]
		# kenarın üstü: içeriden aşağı ışın
		var top_hit: = _ray(face - n * 0.3 + Vector3(0, 3.0, 0), face - n * 0.3 + Vector3(0, Sea.Y - 0.5, 0))
		if top_hit.is_empty():
			continue
		var top: float = (top_hit["position"] as Vector3).y
		if top < Sea.Y + 0.5 or top > Sea.Y + 1.9:
			continue
		var stand: = Vector3(face.x, top, face.z) - n * 0.32
		# korkuluk var mı (kenarın 0,3–1,4 m içerisinde, diz-bel hizasında engel)
		var rail_hit: = _ray(stand + Vector3(0, 0.75, 0), stand + Vector3(0, 0.75, 0) - n * 1.4)
		var land: = stand - n * 0.7
		var rail: = not rail_hit.is_empty()
		if rail:
			land = (rail_hit["position"] as Vector3) - n * 0.9
			land.y = top
		var g: = _ray(land + Vector3(0, 2.0, 0), land + Vector3(0, -3.0, 0))
		if not g.is_empty():
			land.y = (g["position"] as Vector3).y
		elif rail:
			continue
		var start: = Vector3(face.x, global_position.y, face.z) + n * 0.42
		_climb = {"t": 0.0, "n": n, "top": top, "rail": rail, "rail_p": (rail_hit["position"] as Vector3) if rail else Vector3.ZERO,
			"p": [start, Vector3(start.x, top - 2.0, start.z), face + n * 0.26 + Vector3(0, top - 1.32 - face.y, 0),
				face + n * 0.2 + Vector3(0, top - 0.9 - face.y, 0), face - n * 0.1 + Vector3(0, top - 0.4 - face.y, 0), stand]}
		if rail:
			var rp: Vector3 = _climb["rail_p"]
			(_climb["p"] as Array).append(Vector3(rp.x, top + 0.42, rp.z))
			(_climb["p"] as Array).append(land)
			(_climb["p"] as Array).append(land)
			_climb["k"] = [0.0, 0.38, 0.85, 1.2, 1.55, 1.9, 2.25, 2.6, 3.0]
		else:
			(_climb["p"] as Array).append(stand - n * 0.05)
			_climb["k"] = [0.0, 0.38, 0.85, 1.2, 1.55, 1.9, 2.25]
		velocity = Vector3.ZERO
		model.rotation.y = atan2(-n.x, -n.z)
		model.swimming = false
		model.ext_pose = true
		collision_layer_saved = collision_layer
		Sfx.play_at("impact", global_position, get_parent(), -10.0, 0.5)
		return true
	return false

var collision_layer_saved: = 1

## tırmanma pozları (zaman anahtarlarıyla eşleşir)
const CLIMB_POSES: = [
	{"sl": Vector3(-2.55, 0, -0.25), "sr": Vector3(-2.55, 0, 0.25), "el": Vector3(-0.35, 0, 0), "er": Vector3(-0.35, 0, 0), "hl": Vector3(-0.3, 0, -0.05), "hr": Vector3(-0.3, 0, 0.05), "kl": Vector3(0.5, 0, 0), "kr": Vector3(0.5, 0, 0), "torso": Vector3(0.05, 0, 0), "head": Vector3(-0.25, 0, 0), "rx": 0.0, "grip": 0.4},
	{"sl": Vector3(-2.95, 0, -0.2), "sr": Vector3(-2.95, 0, 0.2), "el": Vector3(-0.12, 0, 0), "er": Vector3(-0.12, 0, 0), "hl": Vector3(-0.75, 0, -0.08), "hr": Vector3(-0.6, 0, 0.08), "kl": Vector3(1.25, 0, 0), "kr": Vector3(1.0, 0, 0), "torso": Vector3(0.12, 0, 0), "head": Vector3(-0.35, 0, 0), "rx": 0.05, "grip": 0.95},
	{"sl": Vector3(-1.35, 0, -0.42), "sr": Vector3(-1.35, 0, 0.42), "el": Vector3(-2.05, 0, 0), "er": Vector3(-2.05, 0, 0), "hl": Vector3(-0.45, 0, -0.05), "hr": Vector3(-0.3, 0, 0.05), "kl": Vector3(0.95, 0, 0), "kr": Vector3(0.7, 0, 0), "torso": Vector3(0.38, 0, 0), "head": Vector3(0.05, 0, 0), "rx": 0.18, "grip": 0.95},
	{"sl": Vector3(0.05, 0, -0.38), "sr": Vector3(0.05, 0, 0.38), "el": Vector3(-0.55, 0, 0), "er": Vector3(-0.55, 0, 0), "hl": Vector3(-0.2, 0, -0.05), "hr": Vector3(-0.35, 0, 0.05), "kl": Vector3(0.4, 0, 0), "kr": Vector3(0.6, 0, 0), "torso": Vector3(0.62, 0, 0), "head": Vector3(0.2, 0, 0), "rx": 0.1, "grip": 0.9},
	{"sl": Vector3(-0.15, 0, -0.3), "sr": Vector3(-0.15, 0, 0.3), "el": Vector3(-0.2, 0, 0), "er": Vector3(-0.2, 0, 0), "hl": Vector3(0.15, 0, -0.05), "hr": Vector3(-1.85, 0, 0.1), "kl": Vector3(0.35, 0, 0), "kr": Vector3(2.25, 0, 0), "torso": Vector3(0.45, 0, 0), "head": Vector3(0.1, 0, 0), "rx": 0.1, "grip": 0.8},
	{"sl": Vector3(0.05, 0, -0.12), "sr": Vector3(0.05, 0, 0.12), "el": Vector3(-0.25, 0, 0), "er": Vector3(-0.25, 0, 0), "hl": Vector3(-0.05, 0, 0), "hr": Vector3(-0.05, 0, 0), "kl": Vector3(0.08, 0, 0), "kr": Vector3(0.08, 0, 0), "torso": Vector3(0.08, 0, 0), "head": Vector3(0.0, 0, 0), "rx": 0.0, "grip": 0.3},
	{"sl": Vector3(-0.85, 0, -0.18), "sr": Vector3(-0.85, 0, 0.18), "el": Vector3(-0.45, 0, 0), "er": Vector3(-0.45, 0, 0), "hl": Vector3(-1.45, 0, -0.12), "hr": Vector3(-1.35, 0, 0.12), "kl": Vector3(1.85, 0, 0), "kr": Vector3(1.75, 0, 0), "torso": Vector3(0.5, 0, 0), "head": Vector3(0.1, 0, 0), "rx": 0.08, "grip": 0.95},
	{"sl": Vector3(-0.45, 0, -0.45), "sr": Vector3(-0.45, 0, 0.45), "el": Vector3(-0.65, 0, 0), "er": Vector3(-0.65, 0, 0), "hl": Vector3(-0.7, 0, -0.06), "hr": Vector3(-0.7, 0, 0.06), "kl": Vector3(1.1, 0, 0), "kr": Vector3(1.1, 0, 0), "torso": Vector3(0.3, 0, 0), "head": Vector3(0.05, 0, 0), "rx": 0.0, "grip": 0.4},
	{"sl": Vector3(0.0, 0, -0.1), "sr": Vector3(0.0, 0, 0.1), "el": Vector3(-0.15, 0, 0), "er": Vector3(-0.15, 0, 0), "hl": Vector3(0.0, 0, 0), "hr": Vector3(0.0, 0, 0), "kl": Vector3(0.0, 0, 0), "kr": Vector3(0.0, 0, 0), "torso": Vector3(0.0, 0, 0), "head": Vector3(0.0, 0, 0), "rx": 0.0, "grip": 0.25}]
## korkuluksuz tırmanmada kullanılan poz sırası (son iki poz atlanır)
const CLIMB_ORDER_NORAIL: = [0, 1, 2, 3, 4, 5, 8]

func _climb_tick(delta: float) -> void:
	_climb["t"] = float(_climb["t"]) + delta
	var t: float = _climb["t"]
	var ks: Array = _climb["k"]
	var ps: Array = _climb["p"]
	var order: Array = range(9) if _climb["rail"] else CLIMB_ORDER_NORAIL
	var seg: = 0
	while seg < ks.size() - 2 and t > float(ks[seg + 1]):
		seg += 1
	var u: = clampf((t - float(ks[seg])) / maxf(0.001, float(ks[seg + 1]) - float(ks[seg])), 0.0, 1.0)
	var e: = u * u * (3.0 - 2.0 * u)
	var a: Vector3 = ps[seg]
	var b: Vector3 = ps[mini(seg + 1, ps.size() - 1)]
	var pos: = a.lerp(b, e)
	# korkuluk aşarken ve inişte yay şeklinde yörünge
	if _climb["rail"] and seg >= 6:
		pos.y += sin(e * PI) * (0.25 if seg == 6 else 0.12)
	global_position = pos
	velocity = Vector3.ZERO
	var pa: Dictionary = CLIMB_POSES[order[seg]]
	var pb: Dictionary = CLIMB_POSES[order[mini(seg + 1, order.size() - 1)]]
	var pose: = {}
	for key in pa:
		if pa[key] is Vector3:
			pose[key] = (pa[key] as Vector3).lerp(pb[key], e)
		else:
			pose[key] = lerpf(float(pa[key]), float(pb[key]), e)
	pose["py"] = 0.0
	model.apply_pose(pose)
	model.rotation.y = atan2(-(_climb["n"] as Vector3).x, -(_climb["n"] as Vector3).z)
	if main and main.get("cam"):
		main.cam.swim_lift = lerpf(1.0, 0.0, clampf(t / 1.6, 0.0, 1.0))
	if seg == 2 and u < delta * 3.0:
		Sfx.play_at("step", global_position, get_parent(), -8.0, 0.7)
	if t >= float(ks[ks.size() - 1]):
		global_position = ps[ps.size() - 1] + Vector3(0, 0.05, 0)
		_climb = {}
		model.ext_pose = false
		end_swim()
		reset_physics_interpolation()

func end_swim() -> void:
	swimming = false
	if model:
		model.swimming = false
		model.rotation.x = 0.0
		model.position = Vector3.ZERO
	if main and main.get("cam"):
		main.cam.swim_lift = 0.0

func nearest_interactable() -> Interactable:
	if vehicle != null or detector == null:
		return null
	var best: Interactable = null
	var bd: = INF
	for a in detector.get_overlapping_areas():
		if a is Interactable and a.enabled and a.visible:
			if a.max_dist > 0.0:
				var fd: = Vector2(global_position.x - a.global_position.x, global_position.z - a.global_position.z).length()
				if fd > a.max_dist:
					continue
			var d: = global_position.distance_to(a.global_position)
			if d < bd:
				bd = d
				best = a
	return best

func enter_vehicle(car: Node) -> void :
	vehicle = car
	visible = false
	if car.has_method("clear_occupants"):
		car.clear_occupants()
	CarSeats.seat(car, model, 0)   # v0.46.0: sürücü koltuğunda görünür, direksiyonu tutar
	collision_layer = 0
	collision_mask = 0
	velocity = Vector3.ZERO

func exit_vehicle(pos: Vector3) -> void :
	var car_yaw: = model.global_rotation.y if CarSeats.is_seated(model) else model.rotation.y
	vehicle = null
	CarSeats.unseat(model)
	model.rotation = Vector3(0, car_yaw, 0)
	visible = true
	collision_layer = 1 << 1
	collision_mask = 1 | (1 << 2) | (1 << 3)
	global_position = pos
	velocity = Vector3.ZERO
	_last_pos = pos
	if is_inside_tree():
		reset_physics_interpolation()

func teleport(pos: Vector3, yaw: float = 0.0) -> void :
	global_position = pos
	velocity = Vector3.ZERO
	model.rotation.y = yaw
	_last_pos = pos
	if is_inside_tree():
		reset_physics_interpolation()



func is_winding_up() -> bool:
	return _windup >= 0.0

func is_down() -> bool:
	return down

func _combat(delta: float) -> void :
	_tick_bleeds(delta)
	_attack_cd -= delta
	_combo_t -= delta
	_stagger -= delta
	_no_dmg_t += delta
	_fire_cd -= delta
	melee.vitals(delta)
	_bloom = maxf(0.0, _bloom - delta * 2.6)
	if _no_dmg_t > 6.0 and Game.health < 100.0:
		Game.health = minf(100.0, Game.health + 1.5 * delta)
	if frozen or down or get_tree().paused:
		blocking = false
		_set_aiming(false)
		return
	# v0.31.0: yerken ya da silah değiştirirken saldırı yok; elde yiyecek varken sol tık yer
	if _eat_t >= 0.0 or _swap_t >= 0.0:
		blocking = false
		_set_aiming(false)
		return
	if Game.held != "":
		blocking = false
		_set_aiming(false)
		if Input.is_action_just_pressed("attack"):
			start_eat(Game.held)
		return
	if Game.is_gun(Game.equipped):
		blocking = false
		if Input.is_action_just_pressed("dodge"):
			melee._dodge()
		_gun(delta)
		return
	_set_aiming(false)
	_reload_t = -1.0
	blocking = Input.is_action_pressed("block") and _windup < 0.0
	if blocking or _windup >= 0.0:
		lock_target = _find_target(7.0, -1.0)
	# v0.33.0: kavga varken dövüş duruşu (yumruk / bıçak)
	_fight_scan -= delta
	if _fight_scan <= 0.0:
		_fight_scan = 0.3
		_in_fight = _find_target(7.0, -1.0) != null
	var stance: = ""
	# v0.38.1: otomatik dövüş duruşu kapatıldı — gard yalnızca savunma tuşuyla alınır
	if blocking:
		model.set_pose("block")
	elif model.pose in ["block", "guard", "knife_guard", "bat_guard"] or (model.pose == "" and stance != ""):
		if model.pose != stance:
			model.set_pose(stance)
	_parry_t -= delta


	if (Game.equipped == "" or Game.equipped == "bicak") and tool_override == "":
		melee.tick(delta)
		return
	elif Game.equipped == "sopa" and tool_override == "":
		_bat(delta)
	elif Input.is_action_just_pressed("attack") and _attack_cd <= 0.0 and _windup < 0.0 and _stagger <= 0.0 and Game.stamina > 4.0:
		_windup = 0.0
		if _combo_t <= 0.0:
			_combo = 0
		_combo += 1

		match Game.equipped:
			"bicak": model.play_action("stab", 0.42)
			"sopa": model.play_action("swing", 0.62)
			_:
				var acts: = ["jab", "hook", "uppercut"]
				model.play_action(acts[(_combo - 1) % 3], 0.36 if _combo < 3 else 0.48)
		model.set_pose("")
		_windup_need = (0.18 if Game.equipped == "bicak" else (0.3 if Game.equipped == "sopa" else (0.16 if _combo < 3 else 0.24)))
	if _windup >= 0.0:
		_windup += delta
		if _windup >= _windup_need:
			_windup = -1.0
			_strike()

func _fists(delta: float) -> void :
	var ready: = _attack_cd <= 0.0 and _windup < 0.0 and _stagger <= 0.0 and Game.stamina > 4.0
	if Input.is_action_just_pressed("attack") and ready:
		_charge_t = 0.0
	if _charge_t >= 0.0:
		if not ready and _windup >= 0.0:
			_charge_t = -1.0
			return
		var before: = _charge_t
		_charge_t += delta
		if before < 0.18 and _charge_t >= 0.18 and Input.is_action_pressed("attack"):
			model.play_action("haymaker", 1.4)
		if _charge_t >= CHARGE_T and Input.is_action_pressed("attack"):
			_charge_t = -1.0
			_start_punch("haymaker")
		elif not Input.is_action_pressed("attack"):
			_charge_t = -1.0
			if _parry_t > 0.0:
				_start_punch("counter")
			elif crouching:
				_start_punch("body")
			else:
				_start_punch("chain")


func _start_punch(kind: String) -> void :
	_windup = 0.0
	if model.pose == "block":
		model.set_pose("")
	match kind:
		"haymaker":
			_punch_kind = "haymaker"
			model.play_action("haymaker", 0.62, 0.3, false)
			_punch_mult = 2.2
			_punch_heavy = true
			_windup_need = 0.3
			_combo = 0
		"counter":
			_punch_kind = "counter"
			model.play_action("cross", 0.3, 0.0, false)
			_punch_mult = 1.8
			_punch_heavy = true
			_windup_need = 0.1
			_parry_t = 0.0
		"body":
			_punch_kind = "body"
			_combo = (_combo + 1) if _combo_t > 0.0 else 1
			model.play_action("body", 0.4, 0.0, _combo % 2 == 1)
			_punch_mult = 1.0
			_punch_heavy = false
			_windup_need = 0.16
		_:
			if _combo_t <= 0.0 or _combo >= PUNCH_CHAIN.size():
				_combo = 0
			var c: Array = PUNCH_CHAIN[_combo]
			_combo += 1
			_punch_kind = c[0]
			model.play_action(c[1], c[5], 0.0, c[2])
			_punch_mult = c[3]
			_punch_heavy = c[4]
			_windup_need = c[6]
	punches_thrown[_punch_kind] = int(punches_thrown.get(_punch_kind, 0)) + 1
	if Game.stamina < 20.0:   # yorgunken yumruk yavaşlar
		_windup_need *= 1.3
	_step_in(_windup_need, 3.2 if kind == "haymaker" else 2.6)


## v0.33.0: bıçak — kısa basış: kesme → ters kesme → saplama; basılı tut: atılarak derin saplama
func _knife(delta: float) -> void:
	var ready: = _attack_cd <= 0.0 and _windup < 0.0 and _stagger <= 0.0 and Game.stamina > 4.0
	if Input.is_action_just_pressed("attack") and ready:
		_charge_t = 0.0
	if _charge_t < 0.0:
		return
	if not ready and _windup >= 0.0:
		_charge_t = -1.0
		return
	var before: = _charge_t
	_charge_t += delta
	if before < 0.16 and _charge_t >= 0.16 and Input.is_action_pressed("attack"):
		model.play_action("lunge_stab", 1.3)
	if _charge_t >= CHARGE_T and Input.is_action_pressed("attack"):
		_charge_t = -1.0
		_start_knife(true)
	elif not Input.is_action_pressed("attack"):
		_charge_t = -1.0
		_start_knife(false)


func _start_knife(lunge: bool) -> void:
	_windup = 0.0
	if model.pose == "block":
		model.set_pose("")
	_punch_heavy = false
	if lunge:
		_punch_kind = "lunge_stab"
		_punch_mult = 2.1
		model.play_action("lunge_stab", 0.62, 0.35)
		_windup_need = 0.13
		_combo = 0
	else:
		if _combo_t <= 0.0 or _combo >= KNIFE_CHAIN.size():
			_combo = 0
		var c: Array = KNIFE_CHAIN[_combo]
		_combo += 1
		_punch_kind = c[0]
		_punch_mult = c[2]
		model.play_action(c[1], c[3])
		_windup_need = c[4]
	if Game.stamina < 20.0:
		_windup_need *= 1.3
	_step_in(_windup_need, 3.4 if lunge else 2.4)


## v0.34.0: sopa — kısa basış: savurma → ters savurma → tepeden indirme; basılı tut: tam güç savurma
func _bat(delta: float) -> void:
	var ready: = _attack_cd <= 0.0 and _windup < 0.0 and _stagger <= 0.0 and Game.stamina > 6.0
	if Input.is_action_just_pressed("attack") and ready:
		_charge_t = 0.0
	if _charge_t < 0.0:
		return
	if not ready and _windup >= 0.0:
		_charge_t = -1.0
		return
	var before: = _charge_t
	_charge_t += delta
	if before < 0.16 and _charge_t >= 0.16 and Input.is_action_pressed("attack"):
		model.play_action("bat_power", 1.7)
	if _charge_t >= CHARGE_T + 0.08 and Input.is_action_pressed("attack"):
		_charge_t = -1.0
		_start_bat(true)
	elif not Input.is_action_pressed("attack"):
		_charge_t = -1.0
		_start_bat(false)


func _start_bat(power: bool) -> void:
	_windup = 0.0
	if model.pose == "block":
		model.set_pose("")
	_punch_heavy = true
	if power:
		_punch_kind = "bat_power"
		_punch_mult = 2.3
		model.play_action("bat_power", 0.72, 0.4)
		_windup_need = 0.14
		_combo = 0
	else:
		if _combo_t <= 0.0 or _combo >= BAT_CHAIN.size():
			_combo = 0
		var c: Array = BAT_CHAIN[_combo]
		_combo += 1
		_punch_kind = c[0]
		_punch_mult = c[2]
		model.play_action(c[1], c[3])
		_windup_need = c[4]
	if Game.stamina < 20.0:
		_windup_need *= 1.3
	_step_in(_windup_need, 3.0 if power else 2.7)


## Vuruşa adım alma: hedef biraz uzaktaysa vuruş süresince ona doğru kısa bir adım
func _step_in(dur: float, max_d: float) -> void:
	var t: = _find_target(max_d, 0.3)
	if t == null:
		return
	var to: = t.global_position - global_position
	to.y = 0.0
	var want: = to.length() - 1.05
	if want <= 0.1:
		return
	_lunge_t = maxf(0.08, dur)
	_lunge_v = to.normalized() * minf(5.5, want / _lunge_t)
	model.rotation.y = atan2(to.x, to.z)


## İsabet anında çok kısa zaman donması (vuruşun ağırlığını hissettirir)
func _hitstop(dur: float) -> void:
	if get_tree().paused:
		return
	_hs_n += 1
	Engine.time_scale = 0.07
	get_tree().create_timer(dur, true, false, true).timeout.connect(Player._hitstop_end)

static func _hitstop_end() -> void:
	_hs_n = maxi(0, _hs_n - 1)
	if _hs_n == 0:
		Engine.time_scale = CombatCamera.base_scale()


func _tick_bleeds(delta: float) -> void:
	for i in range(_bleeds.size() - 1, -1, -1):
		var b: Array = _bleeds[i]
		var n = b[0]
		if not is_instance_valid(n) or n.state in [NPC.S.DEAD, NPC.S.DOWN, NPC.S.HOME]:
			_bleeds.remove_at(i)
			continue
		b[1] = float(b[1]) - delta
		n.health -= float(b[2]) * delta
		if n.health <= 0.0:
			n.health = 0.0
			n.die(self)
			_bleeds.remove_at(i)
		elif float(b[1]) <= 0.0:
			_bleeds.remove_at(i)




func _set_aiming(v: bool) -> void :
	if aiming == v:
		return
	aiming = v
	if main:
		main.cam.aiming = v
	if not v and model.pose in ["aim", "aim2"]:
		model.set_pose("")

func _gun(delta: float) -> void :
	var id: String = Game.equipped
	var w: Dictionary = Game.ITEMS[id]
	var two_hand: bool = id in ["pompali", "tarama", "piyade"]
	_set_aiming(Input.is_action_pressed("block") and vehicle == null)
	var cam_fwd: = Vector3.FORWARD.rotated(Vector3.UP, cam_yaw)
	if main:
		cam_fwd = - main.cam.camera.global_transform.basis.z
	var firing_pose: = aiming or _fire_cd > -0.6
	_since_shot += delta
	# v0.47.0: nişangâh düşmanın üstündeyse kırmızılaşır
	aim_on_enemy = false
	if aiming and main and Engine.get_process_frames() % 3 == 0:
		var apx: = aim_point(float(w["menzil"]) * 1.4)
		var nn: Node = apx["collider"] as Node
		while nn != null and not (nn is NPC):
			nn = nn.get_parent()
		aim_on_enemy = nn is NPC and not nn.is_crew and nn.is_alive() and nn.state != NPC.S.DOWN
	if firing_pose:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(cam_fwd.x, cam_fwd.z), minf(1.0, delta * 18.0))
		model.aim_pitch = asin(clampf(cam_fwd.y, -0.9, 0.9)) + 0.08
		if model.action() == "" or model.action().begins_with("recoil"):
			model.set_pose("aim2" if two_hand else "aim")
	elif model.pose in ["aim", "aim2"]:
		model.set_pose("")

	if _reload_t >= 0.0:
		_reload_t += delta
		if _reload_t >= _reload_dur:
			_reload_t = -1.0
			Game.reload_gun(id)
		return
	if Input.is_action_just_pressed("reload"):
		start_reload()
		return
	var want_fire: bool = Input.is_action_pressed("attack") if bool(w["otomatik"]) else Input.is_action_just_pressed("attack")
	if want_fire and _fire_cd <= 0.0 and _stagger <= 0.0:
		if Game.mag_of(id) <= 0:
			_fire_cd = 0.3
			Sfx.play("dry", -4.0)
			if Game.reserve(id) > 0:
				start_reload()
			elif main:
				main.hud.show_notify("Mermin bitti! Kör Bedri'den mermi al.")
			return
		fire(w)

func start_reload() -> void :
	var id: String = Game.equipped
	if not Game.is_gun(id) or _reload_t >= 0.0:
		return
	var w: Dictionary = Game.ITEMS[id]
	if Game.mag_of(id) >= int(w["sarjor"]) or Game.reserve(id) <= 0:
		return
	_reload_dur = float(w["dolum"])
	_reload_t = 0.0
	model.play_action({"altipatlar": "reload_rev", "pompali": "reload_shell"}.get(id, "reload"), _reload_dur)
	Sfx.play("reload", -4.0, 1.0 if id != "pompali" else 0.8)

func is_reloading() -> bool:
	return _reload_t >= 0.0


func aim_point(max_d: float) -> Dictionary:
	var cam: Camera3D = main.cam.camera
	var from: = cam.global_position
	var dir: = - cam.global_transform.basis.z

	var skip: = maxf(0.0, (global_position + Vector3(0, 1.4, 0) - from).dot(dir))
	from += dir * skip
	var q: = PhysicsRayQueryParameters3D.create(from, from + dir * max_d, 1 | (1 << 2) | (1 << 3))
	q.exclude = [get_rid()]
	var hit: = get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return {"pos": from + dir * max_d, "collider": null}
	return {"pos": hit["position"], "collider": hit["collider"]}

func fire(w: Dictionary) -> void :
	var id: String = Game.equipped
	Game.use_round(id)
	_fire_cd = float(w["atis"])
	var moving: = Vector2(velocity.x, velocity.z).length() > 1.0
	var spread_deg: float = float(w["dagilim"]) * (1.0 if aiming else 2.3) * (1.7 if moving else 1.0) * (0.75 if crouching else 1.0) * melee.vit.aim_spread_mult() + _bloom
	# v0.47.0: sakin, nişan alarak atılan ilk mermi daha isabetli (tetik disiplini ödüllenir)
	if aiming and not moving and _since_shot > 0.45:
		spread_deg *= 0.45
	_since_shot = 0.0
	_bloom = minf(_bloom + float(w["geri"]) * 40.0, 6.0)
	var rng: float = float(w["menzil"])
	var ap: = aim_point(rng * 1.6)
	var target: Vector3 = ap["pos"]
	var muzzle: = model.muzzle_pos()
	var base_dir: = (target - muzzle).normalized()
	if base_dir.dot( - main.cam.camera.global_transform.basis.z) < 0.2:
		base_dir = - main.cam.camera.global_transform.basis.z
	# v0.47.0: hafif nişan yardımı — nişan alırken gövdeye 2° yakınsa namlu oraya biraz çekilir
	if aiming:
		var best_a: = deg_to_rad(2.0)
		var assist: = Vector3.ZERO
		for n in main.npcs:
			if not is_instance_valid(n) or n.is_crew or not n.visible or n.state in [NPC.S.DOWN, NPC.S.DEAD, NPC.S.HOME]:
				continue
			if not (n.state in [NPC.S.FIGHT, NPC.S.ALERT, NPC.S.CONFRONT] or (n is GangMember and n.alerted) or n is Officer):
				continue
			var chest: Vector3 = n.global_position + Vector3(0, 1.25, 0)
			var dd: = muzzle.distance_to(chest)
			if dd > rng * 1.2 or dd < 1.0:
				continue
			var a: = base_dir.angle_to((chest - muzzle).normalized())
			if a < best_a:
				best_a = a
				assist = (chest - muzzle).normalized()
		if assist != Vector3.ZERO:
			base_dir = base_dir.slerp(assist, 0.55).normalized()
	var space: = get_world_3d().direct_space_state
	var pellets: = int(w["sacma"])
	var hits: = 0
	for k in pellets:
		var d: = _spread(base_dir, spread_deg)
		var q: = PhysicsRayQueryParameters3D.create(muzzle, muzzle + d * rng * 1.6, 1 | (1 << 2) | (1 << 3))
		q.exclude = [get_rid()]
		var hit: = space.intersect_ray(q)
		var end: Vector3 = muzzle + d * rng * 1.6
		if not hit.is_empty():
			end = hit["position"]
			if _bullet_hit(hit, d, w, muzzle.distance_to(end)):
				hits += 1
		_suppress_along(muzzle, end)
		if k < 3:
			main.fx.tracer(muzzle, end)
	if hits > 0:
		last_hit_marker = 0.18
	main.fx.muzzle(muzzle, id == "pompali" or id == "altipatlar")
	if id != "altipatlar":
		var side: = Vector3(cos(model.rotation.y), 0, - sin(model.rotation.y))
		main.fx.shell(muzzle - base_dir * 0.12, side, global_position.y)
	Sfx.play(str(w["ses"]), 0.0, randf_range(0.95, 1.05))
	model.play_action(str(w["tepme"]), {"recoil": 0.22, "recoil_smg": 0.09, "recoil_shotgun": 0.3, "recoil_big": 0.36}.get(str(w["tepme"]), 0.25))
	if id == "pompali" and Game.mag_of(id) > 0:
		# pompalı: her atıştan sonra kurma hareketi
		get_tree().create_timer(0.3).timeout.connect( func():
			if Game.equipped == "pompali" and not down and _reload_t < 0.0:
				model.play_action("pump", 0.5)
				Sfx.play("pump", -6.0))

	main.cam.kick(float(w["geri"]), randf_range(-0.4, 0.4) * float(w["geri"]))
	main.cam.shake(0.25 if pellets > 1 or id == "altipatlar" else 0.1)
	main.on_gunshot(global_position, self)
	if Game.mag_of(id) <= 0 and Game.reserve(id) > 0:
		get_tree().create_timer(0.25).timeout.connect(start_reload)

## v0.47.0: merminin yakınından geçtiği düşmanlar baskı altına girer (isabetleri düşer, siper ararlar)
func _suppress_along(a: Vector3, b: Vector3) -> void:
	var ab: = b - a
	var L: = ab.length()
	if L < 0.5:
		return
	var dn: = ab / L
	for n in main.npcs:
		if not (n is GangMember) or not is_instance_valid(n) or not n.is_alive():
			continue
		var p: Vector3 = n.global_position + Vector3(0, 1.2, 0)
		var t: = clampf((p - a).dot(dn), 0.0, L)
		if p.distance_to(a + dn * t) < 2.2:
			n.suppress(1.0)

static func _spread(dir: Vector3, deg: float) -> Vector3:
	if deg <= 0.0:
		return dir
	var r: = deg_to_rad(deg) * sqrt(randf())
	var a: = randf() * TAU
	var right: = dir.cross(Vector3.UP).normalized()
	if right.length() < 0.1:
		right = Vector3.RIGHT
	var up: = right.cross(dir).normalized()
	return (dir + (right * cos(a) + up * sin(a)) * tan(r)).normalized()


func _bullet_hit(hit: Dictionary, d: Vector3, w: Dictionary, dist: float) -> bool:
	var col: Object = hit["collider"]
	var pos: Vector3 = hit["position"]
	var n: Node = col as Node
	while n != null and not (n is NPC) and not (n is Car):
		n = n.get_parent()
	if n is NPC:
		var npc: NPC = n
		var rel_h: = pos.y - npc.global_position.y
		var head: = rel_h > 1.5
		var leg: = rel_h < 0.75
		var falloff: = clampf(1.25 - dist / float(w["menzil"]), 0.35, 1.0)
		var dmg: float = float(w["hasar"]) * falloff * (2.4 if head else (0.7 if leg else 1.0))
		last_hit_head = head
		if head:
			Sfx.play("impact", -6.0, 1.6)
		main.fx.blood(pos, d, 0.6 + (0.6 if head else 0.0), npc.global_position.y)
		main.fx.drip(npc, 15.0)
		if npc.has_method("take_bullet"):
			npc.take_bullet(self, dmg, d, head)
		else:
			npc.take_hit(self, dmg, true, true)
		if npc.state == NPC.S.DEAD:
			main.fx.pool(npc.global_position + Vector3(0, 0.01, 0), 1.2 + randf() * 0.5)
		if npc.state in [NPC.S.DEAD, NPC.S.DOWN]:
			last_kill_marker = 0.45
		return true
	main.fx.impact(pos, hit["normal"], n is Car)
	if n is Car and n.has_method("bullet_hit"):
		n.bullet_hit(pos, d)
	return false

func set_crouch(v: bool) -> void :
	crouching = v

func toggle_crouch() -> void :
	set_crouch( not crouching)

func _strike() -> void :
	var w: Dictionary = Game.weapon_stats()
	var fists: bool = Game.equipped == "" and tool_override == ""
	var knife: bool = Game.equipped == "bicak" and tool_override == ""
	var bat: bool = Game.equipped == "sopa" and tool_override == ""
	var heavy: = _combo >= 3
	var mult: = 1.6 if heavy else 1.0
	if fists or knife or bat:
		heavy = _punch_heavy
		mult = _punch_mult
	if bat:
		Game.use_stamina(18.0 if _punch_kind == "bat_power" else (13.0 if _punch_kind == "bat_chop" else 9.0))
		_attack_cd = float(w["bekleme"]) * (1.6 if _punch_kind == "bat_power" else (1.2 if _punch_kind == "bat_chop" else 0.75))
	elif knife:
		Game.use_stamina(13.0 if _punch_kind == "lunge_stab" else 6.0)
		_attack_cd = float(w["bekleme"]) * (1.5 if _punch_kind == "lunge_stab" else (0.9 if _punch_kind == "thrust" else 0.6))
	else:
		Game.use_stamina((16.0 if _punch_kind == "haymaker" else (12.0 if heavy else 6.0)) if fists else (7.0 if not heavy else 12.0))
		_attack_cd = float(w["bekleme"]) * ((1.7 if _punch_kind == "haymaker" else (1.4 if heavy else 0.75)) if fists else (1.6 if heavy else 1.0))
	if Game.stamina < 20.0:   # yorgunken vuruş zayıflar
		mult *= 0.75
	_combo_t = 1.05
	if heavy and not fists:
		_combo = 0
	if fists and (_punch_kind in ["upper", "haymaker", "counter"]):
		_combo = 0
	if knife and _punch_kind in ["thrust", "lunge_stab"]:
		_combo = 0
	if bat and _punch_kind in ["bat_chop", "bat_power"]:
		_combo = 0
	var t: = _find_target(float(w["menzil"]), 0.45)
	if t == null or not t.has_method("take_hit"):
		Sfx.play("whoosh", -10.0, randf_range(0.9, 1.2))
		return

	if t is NPC and _is_unaware_behind(t):
		model.play_action("takedown", 0.9)
		_attack_cd = 0.9
		if Game.equipped == "bicak":
			Sfx.play_at("stab", t.global_position + Vector3(0, 1.2, 0), get_parent(), -6.0)
			if main:
				main.hud.show_notify("Sessiz infaz.")
				var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
				main.fx.blood(t.global_position + Vector3(0, 1.25, 0), fwd, 1.2, t.global_position.y)
			t.die(self)
			return
		elif Game.equipped == "" or Game.equipped == "sopa":
			if main:
				main.hud.show_notify("Sessizce bayılttın.")
			t.health = 0.0
			t.knock_out(self)
			return
	var dmg: float = float(w["hasar"]) * randf_range(0.85, 1.15) * mult * Game.power_mult()
	# v0.46.1: sersemlemiş rakibe bitirici darbe — çok ağır, yere serer
	var finisher: bool = t is NPC and t.is_stunned() and (fists or knife or bat)
	if finisher:
		dmg *= 2.2
		heavy = true
		_punch_kind = "upper" if fists else _punch_kind
		t.stun_t = 0.01
		_hitstop(0.16)
		if main:
			main.cam.shake(0.5)
			main.hud.show_notify(tr("Bitirici darbe!"))
		model.play_action("uppercut" if fists else ("bat_power" if bat else "lunge_stab"), 0.45, 0.35)
	_impact_fx(t, Game.equipped, heavy)
	var was_blocking: bool = t is NPC and t.is_blocking()
	t.take_hit(self, dmg, heavy or Game.equipped == "sopa", bool(w["olumcul"]))
	if finisher and t is NPC and is_instance_valid(t) and t.state not in [NPC.S.DOWN, NPC.S.DEAD]:
		t._knock = ((t.global_position - global_position) * Vector3(1, 0, 1)).normalized() * 8.0
		t._attack_cd = maxf(t._attack_cd, 1.2)
	if (fists or knife or bat) and t is NPC and is_instance_valid(t) and t.is_alive() and t.state != NPC.S.DOWN and not was_blocking:
		_hit_reaction(t)
		if bat and _punch_kind in ["bat_chop", "bat_power"]:   # ağır sopa darbesi sersemletir, saldırısını keser
			t._attack_cd = maxf(t._attack_cd, 1.4 if _punch_kind == "bat_power" else 1.0)
			t._windup = -1.0
			t._knock = ((t.global_position - global_position) * Vector3(1, 0, 1)).normalized() * (7.0 if _punch_kind == "bat_power" else 5.0)
		if knife:   # kanama: aynı kişide tek kayıt, süre uzar, şiddet artar
			var bt: = 5.0 if _punch_kind == "lunge_stab" else 4.0
			var bd: = 3.0 if _punch_kind == "lunge_stab" else 1.2
			var found: = false
			for b in _bleeds:
				if b[0] == t:
					b[1] = maxf(float(b[1]), bt)
					b[2] = minf(5.0, float(b[2]) + bd * 0.5)
					found = true
			if not found:
				_bleeds.append([t, bt, bd])
	if fists and t is NPC and is_instance_valid(t):
		if _punch_kind == "body":

			t._attack_cd = maxf(t._attack_cd, 1.1)
			t._windup = -1.0
		elif _punch_kind == "counter":
			t._attack_cd = maxf(t._attack_cd, 0.8)
			t._windup = -1.0
			if main:
				main.hud.show_notify("Karşı vuruş!")


func _impact_fx(t: Node3D, wid: String, heavy: bool) -> void :
	if main == null:
		return
	if t is NPC and t.is_blocking():
		main.cam.shake(0.15)
		return
	main.cam.shake(0.35 if heavy or wid == "sopa" else 0.2)
	if wid == "sopa":
		_hitstop(0.1 if _punch_kind == "bat_power" else (0.08 if _punch_kind == "bat_chop" else 0.06))
	else:
		_hitstop(0.075 if heavy or _punch_kind == "lunge_stab" else 0.04)
	if wid == "bicak":
		main.fx.drip(t, 12.0)
	main.make_noise(global_position, 14.0, self)


## v0.33.0: vuruşun geldiği yere göre tepki (çeneye, yandan, gövdeye, sendeleten)
func _hit_reaction(t: NPC) -> void:
	var local: Vector3 = t.global_transform.basis.inverse() * (global_position - t.global_position)
	var side_mirror: = local.x < 0.0
	match _punch_kind:
		"upper", "haymaker", "lunge_stab", "bat_power":
			t.model.play_action("hit_stagger", 0.7, 0.0, side_mirror)
		"hook_l", "slash", "backslash", "swing", "swing_back":
			t.model.play_action("hit_side", 0.45, 0.0, side_mirror)
		"body", "thrust":
			t.model.play_action("hit_body", 0.5, 0.0, side_mirror)
		_:
			t.model.play_action("hit_head", 0.42, 0.0, side_mirror)


func _is_unaware_behind(t: NPC) -> bool:
	if t.state in [NPC.S.FIGHT, NPC.S.FLEE, NPC.S.CONFRONT, NPC.S.ALERT, NPC.S.DEAD, NPC.S.DOWN]:
		return false
	if t is GangMember and (t.alerted or t.detect > 0.6):
		return false
	var tf: = Vector3(sin(t.model.rotation.y), 0, cos(t.model.rotation.y))
	var to_me: = global_position - t.global_position
	to_me.y = 0
	return tf.dot(to_me.normalized()) < -0.25


func _find_target(rng: float, cone: float) -> Node3D:
	if main == null:
		return null
	var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
	var best: Node3D = null
	var bd: = rng
	for n in main.npcs:
		if not is_instance_valid(n) or not n.visible or n.state in [NPC.S.DOWN, NPC.S.HOME, NPC.S.DEAD] or n.is_crew:
			continue
		var to: Vector3 = n.global_position - global_position
		if absf(to.y) > 1.7 or not main.has_los(global_position + Vector3(0, 1.2, 0), n.global_position + Vector3(0, 1.2, 0)):
			continue
		to.y = 0
		var d: = to.length()
		if d > bd:
			continue
		if cone > -1.0 and d > 0.3 and fwd.dot(to.normalized()) < cone:
			continue

		if cone <= -1.0 and n.state != NPC.S.FIGHT and n.state != NPC.S.CONFRONT and n.role != "polis" and not (n is GangMember and n.alerted):
			continue
		bd = d
		best = n
	return best

func take_hit(attacker: Node3D, dmg: float, heavy: bool, lethal: bool = false) -> void :
	if _dodge_t > 0.08 and not lethal:
		return
	dmg *= melee.vit.damage_taken_mult()
	if down:
		return
	if Game.has_meta("trailer_god"):

		var fr: = attacker.global_position - global_position
		fr.y = 0
		model.play_hit(fr.normalized() if fr.length() > 0.01 else Vector3.FORWARD, heavy)
		return

	if attacker is GangMember:
		dmg *= GANG_DMG_MULT
	# v0.80.0: ring maçında antrenörün vuruşları hafif; can 25'in altına inmez, suç/nakavt yok
	var spar = attacker.get_meta("sparring") if attacker != null and attacker.has_meta("sparring") else null
	if spar != null:
		dmg *= 0.45


	if blocking and attacker != null:
		var to_a: = attacker.global_position - global_position
		to_a.y = 0
		var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
		var in_melee: = to_a.length() < 3.2
		if in_melee and (to_a.length() < 0.05 or fwd.dot(to_a.normalized()) > -0.1):
			# v0.46.1: ağır vuruşu bloklamak çok daha fazla dayanıklılık yer ve sarsar
			var bcost: = 15.0 if heavy else 5.0
			if heavy:
				_stagger = maxf(_stagger, 0.25)
			if Game.stamina >= bcost:
				Game.use_stamina(bcost)
				Game.stamina_changed.emit(Game.stamina)
				blocks_made += 1
				var wpn: String = str(attacker.get("weapon")) if attacker.get("weapon") != null else ""
				Sfx.play("impact" if wpn in ["bicak", "sopa"] else "punch", -4.0, randf_range(1.4, 1.7))
				if main and main.fx:
					main.fx.impact(global_position + Vector3(0, 1.35, 0) + to_a.normalized() * 0.35, - to_a.normalized(), wpn in ["bicak", "sopa"])
				model.play_hit(to_a.normalized(), false)
				model.set_pose("block")
				velocity += - to_a.normalized() * 0.8
				if attacker.has_method("blocked_by_target"):
					attacker.blocked_by_target()
				_parry_t = 0.45
				melee.on_block()
				if wpn == "bicak":   # v0.33.0: çıplak elle bıçak tam karşılanmaz — kolun kesilir
					Game.health = maxf(1.0, Game.health - dmg * 0.35)
					_no_dmg_t = 0.0
					if main and main.hud:
						main.hud.show_notify("Bıçağı kolunla karşıladın, kesildin!")
				elif wpn == "sopa":   # v0.34.0: sopa kolla karşılanınca da acıtır
					Game.health = maxf(1.0, Game.health - dmg * 0.25)
					_no_dmg_t = 0.0
				return
			if main:
				main.hud.show_notify("Savunma kırıldı! (dayanıklılık bitti)")
			dmg *= 0.5
	if blocking:
		dmg *= 0.25
		Game.use_stamina(6.0)
	Game.health = maxf(RingMatch.PLAYER_FLOOR if spar != null else 0.0, Game.health - dmg)
	last_lethal = lethal and dmg > 6.0
	if spar != null and is_instance_valid(spar):
		spar.on_player_hit(dmg)
	Game.stamina_changed.emit(Game.stamina)
	_no_dmg_t = 0.0
	_stagger = 0.3 if not heavy else 0.6
	# v0.47.0: rakibin seri vuruşunun devamı oyuncuyu kilitlemesin — kısa sarsılma, araya savunma girilebilir
	if attacker is NPC and attacker.get("_chain_n") != null and int(attacker._chain_left) < int(attacker._chain_n):
		_stagger = minf(_stagger, 0.12)
	_windup = -1.0
	melee.on_hurt(attacker, dmg, heavy)
	_eat_cancel()
	if crouching:
		set_crouch(false)
	if not blocking:
		var from: = attacker.global_position - global_position
		from.y = 0
		model.set_pose("")
		model.play_hit(from.normalized() if from.length() > 0.01 else Vector3.FORWARD, heavy)
		if main and main.fx and lethal and dmg > 8.0:
			main.fx.blood(global_position + Vector3(0, 1.2, 0), - from.normalized(), clampf(dmg / 30.0, 0.3, 1.0), global_position.y)
	velocity += (global_position - attacker.global_position).normalized() * (3.0 if heavy else 1.5)
	Sfx.play("stab" if lethal and dmg > 13.0 else "punch", -1.0, randf_range(0.8, 1.0))
	if main:
		if spar == null:
			main.on_player_hit(attacker)
		if main.hud.has_method("flash_damage"):
			main.hud.flash_damage()
	if Game.health <= 0.0 and main:
		main.player_knocked_out(attacker)


# ------------------------------------------------------------------ v0.31.0: yeme-içme ve silah geçişleri
var _eat_t: = -1.0
var _eat_dur: = 1.0
var _eat_id: = ""
var _swap_t: = -1.0

func is_eating() -> bool:
	return _eat_t >= 0.0

## Yiyeceği/ilacı eline alır, animasyon bitince etkisi işler. Araçtayken anında kullanılır.
func start_eat(id: String) -> bool:
	if not Game.has_item(id) or Game.ITEMS[id]["tur"] != "tuketim":
		return false
	if vehicle != null:
		return Game.use_item(id)
	if _eat_t >= 0.0 or down or frozen or _stagger > 0.0:
		return false
	_eat_id = id
	_eat_dur = FoodModels.duration(id)
	_eat_t = 0.0
	_reload_t = -1.0
	_windup = -1.0
	_charge_t = -1.0
	_set_aiming(false)
	_swap_t = -1.0
	model.set_pose("")
	model.set_weapon("")
	model.set_food(id)
	var kind: = FoodModels.kind(id)
	model.play_action(kind, _eat_dur)
	if kind == "eat":
		model.talk(_eat_dur * 0.9)
	return true

func _eat_tick(delta: float) -> void:
	if _eat_t < 0.0:
		return
	_eat_t += delta
	if down or frozen or vehicle != null:
		_eat_cancel()
		return
	if _eat_t >= _eat_dur:
		_eat_t = -1.0
		Game.use_item(_eat_id)
		Sfx.play("click", -12.0, 0.6)

func _eat_cancel() -> void:
	if _eat_t >= 0.0:
		_eat_t = -1.0
		if main and Game.has_item(_eat_id):
			main.hud.show_notify("Yarım kaldı.")

var tool_override: = ""
var _glove_t: = 0.0   # v0.78.1: eldiven/sargı görünümü
func _process(delta: float) -> void :
	_glove_t -= delta
	if _glove_t <= 0.0 and model != null:
		_glove_t = 0.3
		var want: = ""
		if Game.equipped == "" and model.food_id == "":
			if Game.flags.get("eldiven_takili", false) and Game.has_item("boks_eldiveni"):
				want = "boks"
			elif Game.flags.get("sargi_takili", false) and Game.has_item("el_sargisi"):
				want = "sargi"
		model.set_gloves(want)
	if model == null:
		return
	if _eat_t >= 0.0:
		return   # elde yiyecek var; silah kılıfta
	var want_food: String = Game.held if (vehicle == null and tool_override == "" and not down) else ""
	if model.food_id != want_food:
		model.set_food(want_food)
	var want: String = tool_override if tool_override != "" and vehicle == null else (Game.equipped if vehicle == null else "")
	if vehicle != null or down or frozen:
		_swap_t = -1.0
		model.set_weapon(want)
		return
	if _swap_t >= 0.0:
		_swap_t -= delta
		if _swap_t <= 0.0:
			_swap_t = -1.0
			model.set_weapon(want)
			if want != "":
				_draw_anim(want)
		return
	if want != model.weapon_id:
		if model.weapon_id != "" and model.action() == "":
			# önce eldekini kılıfa koy, sonra yenisini çek
			model.set_pose("")
			model.play_action("holster", 0.24)
			_swap_t = 0.2
		else:
			model.set_weapon(want)
			if want != "":
				_draw_anim(want)

func _draw_anim(id: String) -> void:
	var back: bool = id in ["pompali", "tarama", "piyade", "sopa"]
	model.set_pose("")
	model.play_action("draw_back" if back else "draw", 0.42 if back else 0.32)
	_fire_cd = maxf(_fire_cd, 0.35 if back else 0.26)
	_attack_cd = maxf(_attack_cd, 0.3)
	Sfx.play("click", -9.0, 0.8 if back else 1.4)


# ------------------------------------------------------------------ v0.64.0
func _floor_up() -> void:
	_stagger = 0.2
	_attack_cd = maxf(_attack_cd, 0.3)

## Arkadan farkında olmayan hedefe sessiz bayıltma / infaz. true: yapıldı
func try_takedown() -> bool:
	var t: = _find_target(1.7, 0.45)
	if t == null or not (t is NPC) or not _is_unaware_behind(t):
		return false
	model.play_action("takedown", 0.9)
	_attack_cd = 0.9
	if Game.equipped == "bicak":
		Sfx.play_at("stab", t.global_position + Vector3(0, 1.2, 0), get_parent(), -6.0)
		if main:
			main.hud.show_notify("Sessiz infaz.")
			var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
			main.fx.blood(t.global_position + Vector3(0, 1.25, 0), fwd, 1.2, t.global_position.y)
		t.die(self)
	else:
		if main:
			main.hud.show_notify("Sessizce bayılttın.")
		t.health = 0.0
		t.knock_out(self)
	return true

## Yakında vuruşa hazır bir düşman var mı (F/E tuşları araç/etkileşimle paylaşılır; kavgada dövüş kazanır)
func fight_target_near() -> bool:
	if vehicle != null or main == null:
		return false
	if not (Game.equipped == "" or Game.equipped == "bicak") or tool_override != "":
		return false
	return melee.held != null or _find_target(2.4, -1.0) != null

## v0.64.0: eğilmiş ve atış hattında göğüs yüksekliğinde alçak bir engel (duvar, araç, kasa) varsa siper sayılır
func in_cover_from(shooter_pos: Vector3) -> bool:
	if not crouching or vehicle != null:
		return false
	var space: = get_world_3d().direct_space_state
	var to: = shooter_pos - global_position
	to.y = 0.0
	if to.length() < 2.0:
		return false
	var dir: = to.normalized()
	var low: = PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 0.5, 0), global_position + Vector3(0, 0.5, 0) + dir * 1.1, 1 | (1 << 2))
	low.exclude = [get_rid()]
	if space.intersect_ray(low).is_empty():
		return false
	var high: = PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 1.65, 0), global_position + Vector3(0, 1.65, 0) + dir * 1.1, 1 | (1 << 2))
	high.exclude = [get_rid()]
	return space.intersect_ray(high).is_empty()
