class_name RagdollController
extends RefCounted
## v0.64.0: yere düşme / ayağa kalkma yönetimi.
## NOT: HIRT karakterleri Skeleton3D'li kaplamalı modeller değil, düğümlerle kurulmuş uzuvlardan oluşur
## (human_model.gd). Bu yüzden PhysicalBone3D yerine, aynı amaca hizmet eden kodla üretilen bir "ragdoll"
## kullanılır: darbe yönüne göre dört farklı düşüş, savrulma kayması, duvara çarpma, yerde sekme ve ayağa kalkış.
## Aynı anda yerde bulunan karakter sayısı sınırlıdır; uzaktakiler hemen yerleşir.

const MAX_ACTIVE: = 8
const FAR: = 45.0
static var active: Array = []

static func _prune() -> void:
	var keep: Array = []
	for c in active:
		if is_instance_valid(c) and float(c.get("_floor_t")) > 0.0:
			keep.append(c)
	active = keep

## Karakteri yere düşürür. dir: darbenin gittiği yön (düz), force: savrulma hızı, dur: yerde kalma süresi
static func knock_down(c: Node3D, dir: Vector3, force: float, dur: float, fall_anim: String = "") -> bool:
	if c == null or not is_instance_valid(c) or c.get("model") == null:
		return false
	_prune()
	var m: HumanModel = c.model
	var far: bool = false
	var cam: = c.get_viewport().get_camera_3d() if c.is_inside_tree() else null
	if cam != null and cam.global_position.distance_to(c.global_position) > FAR:
		far = true
	if active.size() >= MAX_ACTIVE:
		far = true
	if far:
		force = 0.0
		dur = minf(dur, 0.9)
	dir.y = 0.0
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.ZERO
	c.set("_floor_t", dur)
	c.set("_floor_total", dur)
	if "_knock" in c:
		c.set("_knock", dir * force)
	else:
		c.velocity += dir * force
	m.set_fall_hint(-dir if dir != Vector3.ZERO else Vector3.BACK)
	m.set_pose("")
	m.set_knocked(true)
	if not far and not active.has(c):
		active.append(c)
	return true

## Her fizik karesinde çağrılır. Yerdeyken true döner (karakter başka bir şey yapamaz).
static func tick(c: Node3D, delta: float) -> bool:
	var t: float = float(c.get("_floor_t"))
	if t <= 0.0:
		return false
	t -= delta
	c.set("_floor_t", t)
	if t <= 0.0:
		c.model.set_knocked(false)
		active.erase(c)
		if c.has_method("_floor_up"):
			c._floor_up()
		return false
	return true

static func is_down(c: Node) -> bool:
	return float(c.get("_floor_t")) > 0.0 if c != null and "_floor_t" in c else false
