class_name Asker
extends GangMember
## Garnizon askeri. Normalde barışçıl; garnizon alarmı verildiğinde ya da
## oyuncu saldırdığında GangMember'ın taktik çatışma yapay zekâsıyla savaşır.

var askeriye: Node
var rutbe: = 0
var gorev: = ""
var dusman: = false      # kaçakçı gibi düşman NPC (her zaman saldırgan, alarm vermez)

func _ready() -> void :
	super._ready()
	faction = "kacakci" if dusman else "asker"
	group = "kacakci" if dusman else "askerler"

func mission_target() -> bool:
	return true

func hostile_now() -> bool:
	if dusman:
		return true
	if _provoked_until > Time.get_ticks_msec() / 1000.0:
		return true
	return askeriye != null and askeriye.alarm_on()

func _set_icon() -> void :
	if dusman:
		if interact:
			interact.enabled = false
		return
	if interact:
		interact.enabled = state != S.DEAD and state != S.DOWN and not alerted and not hostile_now()

func _sense() -> void :
	if MissionCutscene.running():
		return
	_set_icon()
	if state in [S.DOWN, S.DEAD, S.DIALOG] or player == null or main == null:
		return
	if (alerted or state in [S.FIGHT, S.ALERT]) and not hostile_now():
		_resume()
		return
	var d: = global_position.distance_to(player.global_position)
	if not hostile_now():
		if d < 7.0 and can_see(player, 9.0):
			model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
		return
	if player.vehicle != null:
		return
	if state == S.FIGHT:
		if can_see(player, 60.0):
			last_known = player.global_position
			_lost_t = 0.0
		return
	if can_see(player, 70.0 if gun == "bora" else 45.0) or d < 12.0:
		last_known = player.global_position
		become_alert(player)

func take_hit(attacker: Node3D, dmg: float, heavy: bool, lethal: bool = false) -> void :
	if not dusman and attacker == player and askeriye != null and state not in [S.DEAD, S.DOWN]:
		askeriye.raise_alarm("Askere saldırı")
	super.take_hit(attacker, dmg, heavy, lethal)
