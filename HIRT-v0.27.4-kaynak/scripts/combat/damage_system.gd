class_name DamageSystem
extends RefCounted
## v0.64.0: bölgesel hasar, vuruş etkileri (sersemletme, yere düşürme, itme, fırlatma), çevre çarpması.
## Asıl can düşürme işi oyunun mevcut take_hit() fonksiyonlarında kalır; bu sınıf hasarı hesaplar, tepkiyi seçer.

const WALL_DMG: = 9.0
const WALL_RAY: = 1.5

## Oyuncunun yakın dövüş vuruşu. Dönüş: {"dmg", "zone", "ko"}
static func melee_hit(p: Node3D, t: Node3D, a: AttackData, bonus: float, tip: Vector3, vit: StaminaSystem, combo_spam: float = 0.0) -> Dictionary:
	var w: Dictionary = Game.weapon_stats()
	var base: float = 14.0 * (1.6 if Game.has_item("musta") else 1.0) * Game.glove_mult()
	if a.kind == "knife":
		base = float(Game.ITEMS["bicak"]["hasar"]) * 0.45
	var sd: = CombatProgression.style_data()
	var mult: = CombatProgression.mult_for(a, sd) * bonus * a.damage
	mult *= vit.damage_mult() * (1.0 - combo_spam * 0.35)
	var zone: = StaminaSystem.roll_zone(a.zone)
	var zm: = CombatDB.zone_mult(zone)
	var dmg: float = base * mult * zm * randf_range(0.9, 1.1) * Game.power_mult()
	if Game.stamina < 20.0:
		dmg *= 0.8
	var lethal: bool = a.kind == "knife"
	var heavy: bool = a.heavy or a.poise >= 2.0
	t.take_hit(p, dmg, heavy, lethal)
	var info: = {"zone": zone, "dmg": dmg, "attack": a, "attacker": p, "dir": ((t.global_position - p.global_position) * Vector3(1, 0, 1)).normalized(), "style": sd}
	if is_instance_valid(t) and t.has_method("combat_effect"):
		t.combat_effect(info)
	return {"dmg": dmg, "zone": zone, "heavy": heavy}

## NPC'nin oyuncuya (ya da başka NPC'ye) vuruşunda bölge ve etki bilgisi
static func npc_hit_info(attacker: Node3D, target: Node3D, dmg: float, heavy: bool) -> Dictionary:
	var zone: = StaminaSystem.roll_incoming_zone()
	return {"zone": zone, "dmg": dmg * CombatDB.zone_mult(zone), "heavy": heavy, "attacker": attacker, "dir": ((target.global_position - attacker.global_position) * Vector3(1, 0, 1)).normalized()}

## Hedefin arkasındaki engeli (duvar / araç / kırılabilir) tarar; çarpma varsa bilgi döndürür
static func wall_behind(t: Node3D, dir: Vector3, dist: float = WALL_RAY) -> Dictionary:
	if t.get_world_3d() == null:
		return {}
	var space: = t.get_world_3d().direct_space_state
	var from: = t.global_position + Vector3(0, 1.0, 0)
	var q: = PhysicsRayQueryParameters3D.create(from, from + dir * dist, 1 | (1 << 2))
	q.exclude = [t.get_rid()] if t is CollisionObject3D else []
	var h: = space.intersect_ray(q)
	return h

## Darbe sonucu geri savrulma: duvara / araca çarpma
static func impact_environment(main: Node, t: Node3D, dir: Vector3, force: float) -> String:
	if force < 3.0:
		return ""
	var h: = wall_behind(t, dir, clampf(force * 0.28, 1.0, 2.0))
	if h.is_empty():
		return ""
	var col: Object = h["collider"]
	var kind: = "duvar"
	var n: = col as Node
	while n != null:
		if n is Car or n.is_in_group("vehicle"):
			kind = "arac"
			break
		if n.has_meta("kirilabilir") or n.is_in_group("kirilabilir"):
			kind = "kirilabilir"
			break
		n = n.get_parent()
	return kind

## Çarpışmanın sonuçlarını uygular
static func apply_environment(main: Node, t: Node3D, kind: String, hit_pos: Vector3) -> void:
	if kind == "":
		return
	match kind:
		"arac":
			Sfx.play_at("crash", hit_pos, t.get_parent(), -10.0, randf_range(1.3, 1.7))
			if main and main.has_method("make_noise"):
				main.make_noise(hit_pos, 18.0, t, "carpma")
		"kirilabilir":
			Sfx.play_at("glass", hit_pos, t.get_parent(), -6.0, randf_range(0.9, 1.2))
		_:
			Sfx.play_at("impact", hit_pos, t.get_parent(), -4.0, randf_range(0.8, 1.0))
