class_name CombatEffects
extends RefCounted
## v0.64.0: vuruş efektleri — mesafeye sınırlı, görünmeyen/uzak efektler atlanır. Parçacık düğümleri combat_fx.gd havuzundan gelir.

const MAX_DIST: = 38.0

static func visible_enough(main: Node, pos: Vector3) -> bool:
	if main == null or main.get("cam") == null:
		return false
	return main.cam.camera.global_position.distance_to(pos) < MAX_DIST

static func hit_spark(main: Node, pos: Vector3, normal: Vector3, kind: String, heavy: bool) -> void:
	if not visible_enough(main, pos) or main.get("fx") == null:
		return
	main.fx.impact(pos, normal, kind == "knife")
	if kind == "knife":
		main.fx.blood(pos, normal, 0.35 if not heavy else 0.6, pos.y - 1.2)

## Duvara / yere çarpma tozu
static func slam(main: Node, pos: Vector3, dir: Vector3) -> void:
	if not visible_enough(main, pos) or main.get("fx") == null:
		return
	main.fx.impact(pos + Vector3(0, 0.2, 0), - dir, false)
