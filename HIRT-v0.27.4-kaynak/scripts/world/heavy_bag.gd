class_name HeavyBag
extends Node3D
## v0.78.1: tavana asılı ağır boks torbası — kendi sarkaç fiziği.
## Düğüm tavan kancasındadır; Blender modeli (assets/models/dovus/agir_torba.glb) aşağı sarkar.
## İki eksenli sarkaç (yerçekimi + sönüm) ve dikey eksende burulma; vuruş itkisi açısal hıza eklenir.
## Torbanın gövdesi bir AnimatableBody3D: sallanırken oyuncuyu iter, oyuncu yürüyerek çarparsa torbayı da iter.
## Vuruş kaynakları: oyuncunun yakın dövüş savuruşu (MeleeSystem), salondaki ritim antrenmanı (GymSystem).

static var all: Array = []

const G: = 9.81
const ARM: = 1.75        # kancadan kütle merkezine (m)
const MASS: = 32.0       # kg
const DAMP: = 0.55       # açısal sönüm
const TWIST_K: = 3.5     # zincirin burulma yayı
const TWIST_DAMP: = 1.1
const MAX_ANG: = 0.75
const BAG_TOP: = 1.05    # kancadan torba üst kenarına
const BAG_LEN: = 1.5
const RADIUS: = 0.19

var ang: = Vector2.ZERO       # x: X ekseni etrafında (z yönünde salınım), y: Z ekseni etrafında (x yönünde)
var vel: = Vector2.ZERO
var twist: = 0.0
var twist_v: = 0.0
var pivot: Node3D
var body: AnimatableBody3D
var _snd_cd: = 0.0
var _player: Node3D

static func create(parent: Node, hook: Vector3, mesh: Mesh, player: Node3D) -> HeavyBag:
	var b: = HeavyBag.new()
	parent.add_child(b)
	b.global_position = hook
	b._player = player
	b.pivot = Node3D.new()
	b.add_child(b.pivot)
	if mesh != null:
		var mi: = MeshInstance3D.new()
		mi.mesh = mesh
		mi.visibility_range_end = 45.0
		b.pivot.add_child(mi)
	b.body = AnimatableBody3D.new()
	b.body.sync_to_physics = true
	b.body.collision_layer = 1
	b.body.collision_mask = 0
	var cs: = CollisionShape3D.new()
	var cap: = CapsuleShape3D.new()
	cap.radius = RADIUS
	cap.height = BAG_LEN
	cs.shape = cap
	cs.position = Vector3(0, - BAG_TOP - BAG_LEN * 0.5, 0)
	b.body.add_child(cs)
	b.pivot.add_child(b.body)
	all.append(b)
	b.tree_exiting.connect(func(): all.erase(b))
	return b

## torbanın vurulabilir orta noktası (dünya)
func center() -> Vector3:
	return pivot.global_transform * Vector3(0, - BAG_TOP - BAG_LEN * 0.45, 0)

## itki uygula: dünya yönünde (yatay) N·s, isteğe bağlı burulma
func impulse(dir: Vector3, j: float, spin: float = 0.0) -> void:
	dir.y = 0.0
	if dir.length() < 0.01:
		return
	dir = dir.normalized()
	var w: = j / (MASS * ARM)
	# X ekseni etrafında +θ torbayı -z'ye, -Z ekseni etrafında +θ torbayı -x'e götürür
	var local: = global_transform.basis.inverse() * dir
	vel += Vector2(- local.z, - local.x) * w
	twist_v += spin
	if _snd_cd <= 0.0:
		_snd_cd = 0.12
		Sfx.play_at("punch", center(), get_tree().current_scene, -10.0 + minf(j * 0.15, 6.0))

func _physics_process(delta: float) -> void:
	_snd_cd -= delta
	if _player != null and is_instance_valid(_player) and _player.global_position.distance_to(global_position) > 40.0 and ang.length() < 0.001 and vel.length() < 0.001:
		return
	# oyuncu yürüyerek torbaya dayanırsa torbayı iter
	if _player != null and is_instance_valid(_player):
		var c: = center()
		var d: = Vector3(c.x - _player.global_position.x, 0, c.z - _player.global_position.z)
		if d.length() < RADIUS + 0.38 and absf(c.y - (_player.global_position.y + 1.0)) < 0.9:
			var pv: Vector3 = _player.get("velocity") if _player.get("velocity") != null else Vector3.ZERO
			var push: = maxf(0.0, pv.dot(d.normalized()))
			if push > 0.2:
				impulse(d, push * 6.0 * delta * 10.0)
	# iki eksenli sarkaç: θ'' = -(g/L) sin θ - c θ'
	for i in 2:
		var a: float = ang[i]
		var acc: = - (G / ARM) * sin(a) - DAMP * vel[i]
		vel[i] += acc * delta
		ang[i] = clampf(a + vel[i] * delta, - MAX_ANG, MAX_ANG)
		if absf(ang[i]) >= MAX_ANG:
			vel[i] *= -0.3
	twist_v += (- TWIST_K * twist - TWIST_DAMP * twist_v) * delta
	twist += twist_v * delta
	pivot.transform.basis = Basis(Vector3.RIGHT, ang.x) * Basis(Vector3.FORWARD, ang.y) * Basis(Vector3.UP, twist)

## Oyuncunun savuruşu: önündeki (erişim içindeki) en yakın torbaya vur. Döner: vurulan torba var mı
static func strike(from: Vector3, fwd: Vector3, reach: float, power: float = 1.0) -> bool:
	var best: HeavyBag = null
	var bd: = INF
	for b in all:
		if not is_instance_valid(b):
			continue
		var c: Vector3 = (b as HeavyBag).center()
		var to: = Vector3(c.x - from.x, 0, c.z - from.z)
		var d: = to.length() - RADIUS
		if d > reach + 0.25 or absf(c.y - (from.y + 1.1)) > 1.0:
			continue
		if d > 0.15 and fwd.dot(to.normalized()) < 0.45:
			continue
		if d < bd:
			bd = d
			best = b
	if best == null:
		return false
	best.impulse(fwd, 26.0 * power, randf_range(-0.6, 0.6) * power)
	return true
