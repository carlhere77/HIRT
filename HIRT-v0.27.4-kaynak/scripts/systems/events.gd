class_name WorldEvents
extends Node



var main: Node
var event_log: Array = []

const CRIME_NAMES: = {
	"laf_at": "Sataşma", "meydan": "Meydan okuma", "tehdit": "Tehdit", "gasp": "Para sızdırma", 
	"kavga": "Kavga", "nakavt": "Ağır yaralama", "zulum": "Teslim olana saldırı", "arac_carp": "Yayaya çarpma", 
	"hirsizlik": "Araç hırsızlığı", "polis_saldiri": "Polise saldırı", "yardim": "Yardım", "borc_odedi": "Borç ödeme", "cinayet": "Cinayet", "ates": "Silahla ateş açma", 
}


var _violence: Array = []   # v0.76.0: [konum, ms] — yakın zamandaki şiddet/kaza
const VIOLENT: = ["cinayet", "ates", "kavga", "nakavt", "kaza", "arac_carp", "polis_saldiri", "zulum"]

func recent_violence(p: Vector3, radius: float, secs: float) -> bool:
	var now: = Time.get_ticks_msec()
	for v in _violence:
		if now - int(v[1]) < int(secs * 1000.0) and (v[0] as Vector3).distance_to(p) < radius:
			return true
	return false

func report(type: String, actor: Node3D, victim: Node3D, pos: Vector3, sev: float, crime: bool, quiet: bool = false) -> Dictionary:
	if type in VIOLENT:
		_violence.append([pos, Time.get_ticks_msec()])
		if _violence.size() > 12:
			_violence.pop_front()
	var e: = {"type": type, "actor": actor, "victim": victim, "pos": pos, "sev": sev, "crime": crime, "quiet": quiet, 
		"day": Game.day, "time": Game.day_time, "outfit": Game.outfit, "witnesses": 0}
	# v0.80.0: ring maçı suç ya da olay değildir
	if (actor != null and is_instance_valid(actor) and actor.has_meta("sparring")) or (victim != null and is_instance_valid(victim) and victim.has_meta("sparring")):
		return e
	var count: = 0
	for n in main.npcs:
		if is_instance_valid(n) and n.visible:
			var before: int = n.memory.size()
			n.witness(e)
			if n.memory.size() != before or n.state in [NPC.S.FLEE, NPC.S.WATCH, NPC.S.INTERVENE, NPC.S.CONFRONT]:
				count += 1
	e["witnesses"] = count
	if crime and actor == main.player:
		main.police.check_direct_witness(e)

		Game.rep_mahalle = clampi(Game.rep_mahalle - int(round(sev * 2.0)), -100, 100)
		Game.rep_sokak = clampi(Game.rep_sokak + int(round(sev * 1.5)), 0, 100)
		Game.reputation_changed.emit(Game.rep_mahalle, Game.rep_sokak)
	event_log.append({"type": type, "sev": sev, "crime": crime, "witnesses": count, "day": Game.day, "time": Game.day_time})
	if event_log.size() > 50:
		event_log.pop_front()
	return e
