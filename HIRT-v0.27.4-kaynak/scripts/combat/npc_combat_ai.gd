class_name NpcCombatAI
extends RefCounted
## v0.64.0: NPC dövüş zekâsı. Zorluk can yerine davranıştan gelir: kişilik, stil, saldırı sırası (token),
## kaçma / teslim olma / yardım çağırma. NPC'nin mevcut _fight() döngüsüne bağlanır; onu değiştirmez, yönlendirir.

const MAX_ATTACKERS: = 2        # aynı hedefe aynı anda saldıran üst sınır (silahlıysa 1 daha)
const TOKEN_T: = 1.8

## kişilik: aggressive, cowardly, brave, experienced, novice, calm, reckless
const PERSONA: = {
	"aggressive": {"block": 0.8, "cd": 0.85, "flee": 0.0, "surrender": 0.0, "token": true},
	"cowardly": {"block": 1.0, "cd": 1.2, "flee": 0.7, "surrender": 0.35, "token": true},
	"brave": {"block": 1.0, "cd": 1.0, "flee": 0.0, "surrender": 0.0, "token": true},
	"experienced": {"block": 1.4, "cd": 0.9, "flee": 0.0, "surrender": 0.0, "token": true},
	"novice": {"block": 0.6, "cd": 1.25, "flee": 0.25, "surrender": 0.15, "token": true},
	"calm": {"block": 1.2, "cd": 1.1, "flee": 0.0, "surrender": 0.0, "token": true},
	"reckless": {"block": 0.3, "cd": 0.7, "flee": 0.0, "surrender": 0.0, "token": false},
}

static var _tokens: Dictionary = {}   # hedef örnek kimliği → [[npc kimliği, bitiş], ...]
static var granted_total: = 0
static var denied_total: = 0

static func now() -> float:
	return Time.get_ticks_msec() / 1000.0

static func personality(n: Node) -> String:
	if n.has_meta("dovus_kisilik"):
		return str(n.get_meta("dovus_kisilik"))
	var tr_: Dictionary = n.get("traits") if n.get("traits") != null else {}
	var ces: float = float(tr_.get("cesaret", 0.5))
	var sal: float = float(tr_.get("saldirganlik", 0.3))
	var sab: float = float(tr_.get("sabir", 0.5))
	var h: = absi(hash(str(n.get("npc_id")) + str(n.get("npc_name"))))
	var role: = str(n.get("role"))
	var p: = "novice"
	if role in ["polis", "bekci", "koruma"] or (n is GangMember and h % 3 == 0):
		p = "experienced"
	elif sal > 0.75 and ces > 0.6:
		p = "reckless"
	elif sal > 0.6:
		p = "aggressive"
	elif ces > 0.7:
		p = "brave"
	elif ces < 0.25:
		p = "cowardly"
	elif sab > 0.7:
		p = "calm"
	n.set_meta("dovus_kisilik", p)
	return p

static func persona(n: Node) -> Dictionary:
	return PERSONA[personality(n)]

# ------------------------------------------------------------------ saldırı sırası
static func _purge(key: int) -> Array:
	var arr: Array = _tokens.get(key, [])
	var t: = now()
	var keep: Array = []
	for e in arr:
		if float(e[1]) > t and instance_from_id(int(e[0])) != null:
			keep.append(e)
	_tokens[key] = keep
	return keep

static func request_token(n: Node3D, target: Node3D) -> bool:
	if target == null or not is_instance_valid(target):
		return true
	if not bool(persona(n)["token"]):
		return true
	var key: = target.get_instance_id()
	var arr: = _purge(key)
	for e in arr:
		if int(e[0]) == n.get_instance_id():
			e[1] = now() + TOKEN_T
			return true
	var cap: = MAX_ATTACKERS + (1 if str(n.get("weapon")) in ["bicak", "sopa"] else 0)
	if arr.size() < cap:
		arr.append([n.get_instance_id(), now() + TOKEN_T])
		_tokens[key] = arr
		granted_total += 1
		return true
	denied_total += 1
	return false

static func release_token(n: Node3D, target: Node3D) -> void:
	if target == null or not is_instance_valid(target):
		return
	var key: = target.get_instance_id()
	var arr: Array = _tokens.get(key, [])
	for i in range(arr.size() - 1, -1, -1):
		if int(arr[i][0]) == n.get_instance_id():
			arr.remove_at(i)

static func attackers_on(target: Node) -> int:
	return _purge(target.get_instance_id()).size()

# ------------------------------------------------------------------ karar: kaç / teslim ol / yardım çağır
## true dönerse NPC bu karede dövüşten çıktı
static func decide(n: NPC, t: Node3D) -> bool:
	if n.is_crew or n.has_meta("sparring"):
		return false
	var p: = persona(n)
	var hp_ratio: float = n.health / 100.0
	if float(p["flee"]) > 0.0 and hp_ratio < float(p["flee"]) and n.state == NPC.S.FIGHT:
		var legs: float = n.inj.leg()
		if hp_ratio < float(p["surrender"]) and randf() < 0.5:
			n.say(["Dur dur, pes ediyorum!", "Tamam tamam, yeter!", "Vurma, bırak gideyim!"].pick_random(), 2.2)
			n.set_state(NPC.S.SURRENDER)
			return true
		n.say(DialogueDB.line("kavga_yardim", n), 2.0)
		if n.main:
			n.main.call_friends(n, t)
		n._flee_from = t.global_position
		n.set_state(NPC.S.FLEE)
		return true
	# yaralı bacak: kaçamayacağını bilen dayanır; yardım çağır
	if hp_ratio < 0.5 and not n.has_meta("yardim_cagirdi") and n.main:
		n.set_meta("yardim_cagirdi", true)
		n.main.call_friends(n, t)
	return false

# ------------------------------------------------------------------ stil: hareket seçimi
## NPC'nin yumruk/tekme/diz/dirsek seçimi. Dönüş: {"anim", "dur", "mult", "reach", "heavy", "mirror"}
static func pick_move(n: NPC, d: float, heavy_next: bool) -> Dictionary:
	var style: = CombatProgression.npc_style(n)
	var r: = randf()
	if heavy_next:
		return {"anim": "haymaker", "dur": 0.45, "mult": 1.3, "reach": 1.95, "heavy": true, "mirror": false}
	match style:
		"kickboks":
			if d > 1.45 and r < 0.5:
				return {"anim": "kick_front", "dur": 0.55, "mult": 1.2, "reach": 2.05, "heavy": true, "mirror": false}
			if r < 0.2:
				return {"anim": "kick_round", "dur": 0.6, "mult": 1.35, "reach": 2.0, "heavy": true, "mirror": false}
		"sokak":
			if d < 1.15 and r < 0.5:
				return [{"anim": "knee", "dur": 0.5, "mult": 1.25, "reach": 1.3, "heavy": false, "mirror": false},
					{"anim": "elbow", "dur": 0.42, "mult": 1.2, "reach": 1.25, "heavy": false, "mirror": false},
					{"anim": "headbutt", "dur": 0.55, "mult": 1.4, "reach": 1.1, "heavy": true, "mirror": false}].pick_random()
			if r < 0.2:
				return {"anim": "shove", "dur": 0.5, "mult": 0.3, "reach": 1.6, "heavy": true, "mirror": false}
		"guc":
			if r < 0.4:
				return {"anim": "haymaker", "dur": 0.55, "mult": 1.5, "reach": 1.9, "heavy": true, "mirror": false}
		"hiz":
			return {"anim": ["jab", "cross", "hook"].pick_random(), "dur": 0.3, "mult": 0.8, "reach": 1.7, "heavy": false, "mirror": r < 0.5}
		"boks":
			var seq: = ["jab", "cross", "hook", "uppercut"]
			var a: String = seq[randi() % seq.size()]
			return {"anim": a, "dur": 0.34, "mult": 1.1 if a in ["cross", "uppercut"] else 0.95, "reach": 1.75, "heavy": a == "uppercut", "mirror": a in ["jab", "hook"]}
		"savunma":
			if r < 0.3:
				return {"anim": "cross", "dur": 0.34, "mult": 1.2, "reach": 1.75, "heavy": false, "mirror": false}
	var a2: String = ["jab", "cross", "hook", "uppercut"][randi() % 4]
	return {"anim": a2, "dur": 0.38, "mult": 1.0, "reach": 1.7, "heavy": false, "mirror": a2 in ["jab", "hook"]}

## Kavga süresi / dayanıklılık ölçeği: kişilik bekleme süresini ve savunma eğilimini değiştirir
static func cd_scale(n: Node) -> float:
	return float(persona(n)["cd"])

static func block_scale(n: Node) -> float:
	var s: = float(persona(n)["block"])
	if CombatProgression.npc_style(n) == "savunma":
		s *= 1.3
	return s
