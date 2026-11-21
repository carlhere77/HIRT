class_name HurtboxComponent
extends RefCounted
## v0.64.0: bir karakterin vurulabilir gövdesi — dik bir kapsül ve altı bölge.
## Fizik motoruna Area3D eklemeden (yüzlerce NPC'de pahalı) analitik olarak hesaplanır.

const RADIUS: = 0.3
const HEIGHT: = 1.8

## Dünya noktasının karakterin hangi bölgesine denk geldiği
static func zone_at(body: Node3D, model: Node3D, p: Vector3) -> String:
	var local: Vector3 = (model.global_transform.affine_inverse() * p) if model != null else (p - body.global_position)
	var y: = p.y - body.global_position.y
	if y > 1.45:
		return "bas"
	if y < 0.92:
		return "sag_bacak" if local.x < 0.0 else "sol_bacak"
	if absf(local.x) > 0.21 and y > 0.95:
		return "sag_kol" if local.x < 0.0 else "sol_kol"
	return "govde"

## Hareketin hedef aldığı genel bölge ("bacak", "kol") → yana göre kesin bölge
static func resolve_zone(general: String, mirror: bool) -> String:
	match general:
		"bacak":
			return "sol_bacak" if mirror else "sag_bacak"
		"kol":
			return "sol_kol" if mirror else "sag_kol"
		"":
			return "govde"
	return general

## Bir doğru parçasının (uzvun bu karedeki süpürdüğü yol) kapsüle uzaklığı
static func segment_distance(body: Node3D, a: Vector3, b: Vector3) -> float:
	var base: = body.global_position
	var c0: = base + Vector3(0, 0.25, 0)
	var c1: = base + Vector3(0, HEIGHT - 0.1, 0)
	return _seg_seg(a, b, c0, c1)

static func _seg_seg(p1: Vector3, q1: Vector3, p2: Vector3, q2: Vector3) -> float:
	var d1: = q1 - p1
	var d2: = q2 - p2
	var r: = p1 - p2
	var a: = d1.dot(d1)
	var e: = d2.dot(d2)
	var f: = d2.dot(r)
	var s: = 0.0
	var t: = 0.0
	if a <= 0.000001 and e <= 0.000001:
		return p1.distance_to(p2)
	if a <= 0.000001:
		t = clampf(f / e, 0.0, 1.0)
	else:
		var c: = d1.dot(r)
		if e <= 0.000001:
			s = clampf(-c / a, 0.0, 1.0)
		else:
			var b: = d1.dot(d2)
			var den: = a * e - b * b
			s = clampf((b * f - c * e) / den, 0.0, 1.0) if den != 0.0 else 0.0
			t = (b * s + f) / e
			if t < 0.0:
				t = 0.0
				s = clampf(-c / a, 0.0, 1.0)
			elif t > 1.0:
				t = 1.0
				s = clampf((b - c) / a, 0.0, 1.0)
	return (p1 + d1 * s).distance_to(p2 + d2 * t)
