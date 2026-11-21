class_name HitboxComponent
extends RefCounted
## v0.64.0: animasyona bağlı vuruş kutusu. Etkin pencere boyunca vuran uzvun (el, ayak, diz, kafa, bıçak ucu)
## bir önceki kareden bu kareye süpürdüğü yol hedeflerin kapsülüyle kesiştirilir (swept collision).
## Aynı savuruş bir hedefe yalnız bir kez hasar verir.

var owner_body: Node3D
var model: HumanModel
var limb: = "hand_r"
var radius: = 0.22
var active: = false
var _prev: = Vector3.INF
var _hit: Dictionary = {}    # hedef örnek kimliği → true
var swing_id: = 0
var min_dist: = INF          # bu savuruşta uzvun hedefe en çok yaklaştığı mesafe
static var _next_swing: = 1

func _init(body: Node3D, m: HumanModel) -> void:
	owner_body = body
	model = m

func begin(p_limb: String, p_radius: float = 0.22) -> void:
	limb = p_limb
	radius = p_radius
	active = true
	_prev = INF * Vector3.ONE
	_hit.clear()
	min_dist = INF
	swing_id = _next_swing
	_next_swing += 1

func end() -> void:
	active = false

func already_hit(t: Node) -> bool:
	return _hit.has(t.get_instance_id())

func mark(t: Node) -> void:
	_hit[t.get_instance_id()] = true

## Uzvun dünya konumu
func tip() -> Vector3:
	if model == null:
		return owner_body.global_position + Vector3(0, 1.3, 0)
	var fwd: = model.global_transform.basis.z.normalized()
	match limb:
		"hand_r":
			return model.hand_r.global_position if model.hand_r else owner_body.global_position + Vector3(0, 1.4, 0)
		"hand_l":
			return model.hand_l.global_position if model.hand_l else owner_body.global_position + Vector3(0, 1.4, 0)
		"blade":
			if model.hand_r:
				# bıçak ucu: elin önünde ~0.2 m
				return model.hand_r.global_position + model.hand_r.global_transform.basis.z.normalized() * 0.18
			return owner_body.global_position + Vector3(0, 1.3, 0)
		"elbow_r":
			return model._el_r.global_position if model._el_r else owner_body.global_position + Vector3(0, 1.35, 0)
		"foot_r":
			return model._an_r.global_position if model._an_r else (model._kn_r.global_position - Vector3(0, 0.4, 0))
		"foot_l":
			return model._an_l.global_position if model._an_l else (model._kn_l.global_position - Vector3(0, 0.4, 0))
		"knee_r":
			return model._kn_r.global_position + fwd * 0.08
		"head":
			return model._head.global_position + fwd * 0.12 if model._head else owner_body.global_position + Vector3(0, 1.65, 0)
	return owner_body.global_position + Vector3(0, 1.3, 0)

## Bu karede değen hedefleri döndürür (her hedef bir kez)
func sweep(candidates: Array) -> Array:
	var out: Array = []
	if not active:
		return out
	var p: = tip()
	var a: = p if _prev.x == INF else _prev
	_prev = p
	for t in candidates:
		if not is_instance_valid(t) or t == owner_body or already_hit(t):
			continue
		var d: = HurtboxComponent.segment_distance(t, a, p)
		min_dist = minf(min_dist, d)
		if d <= HurtboxComponent.RADIUS + radius:
			mark(t)
			out.append(t)
	return out
