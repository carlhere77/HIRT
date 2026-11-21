class_name CombatProgression
extends RefCounted
## v0.64.0: dövüş stilleri ve spor salonunda öğrenilen hareketler. Kayıt: Game.flags["dovus"].

## öğrenilebilir hareketler: id → [ad, ücret, gereken dövüş seviyesi, açıklama]
const MOVES: = {
	"alcak_tekme": ["Alçak tekme", 250, 1, "Rakibin bacağına; topallatır, dengesini bozar."],
	"tekme_donerek": ["Döner tekme", 450, 2, "Ağır, sersemletir. Kickboksçular daha sert atar."],
	"dirsek": ["Dirsek", 300, 1, "Çok yakında, kısa ve sert. Sersemletir."],
	"kafa": ["Kafa atma", 350, 2, "Yakadan tutunca ya da çok yakında. Rakibi sersemletir, sana da biraz acıtır."],
	"supurme": ["Ayak süpürme", 400, 2, "Eğilip (C) tekme: rakibi yere düşürür."],
	"firlatma": ["Yere fırlatma", 500, 3, "Yakadan tutunca tekme tuşu: duvara ya da yere savurur."],
	"kosu": ["Koşarak saldırı", 300, 1, "Koşarken vur: atılıp yüklenir."],
	"siyrilma": ["Eğilerek sıyrılma", 350, 2, "Savunmadayken doğru anda kaçınma: yumruğun altından sıyrılırsın, karşı vuruş açılır."],
}

static func data() -> Dictionary:
	if not Game.flags.has("dovus"):
		Game.flags["dovus"] = {"stil": "mahalle", "stiller": ["mahalle"], "hareket": [], "xp": 0, "kombo": 0}
	return Game.flags["dovus"]

static func style() -> String:
	return str(data().get("stil", "mahalle"))

static func style_data() -> Dictionary:
	return CombatDB.style(style())

static func knows(move_id: String) -> bool:
	var a: = CombatDB.attack(move_id)
	if a == null:
		return move_id in ["dodge", "parry"]
	if a.unlock == "":
		return true
	return a.unlock in (data()["hareket"] as Array)

static func level() -> int:
	return 1 + int(int(data().get("xp", 0)) / 400)

static func add_xp(n: int) -> void:
	var d: = data()
	var before: = level()
	d["xp"] = int(d.get("xp", 0)) + n
	if level() > before and Engine.get_main_loop() != null:
		Game.notify.emit("Dövüş seviyen yükseldi: %d" % level())

static func learn(move_id: String) -> bool:
	var d: = data()
	if move_id in (d["hareket"] as Array):
		return false
	(d["hareket"] as Array).append(move_id)
	return true

static func own_style(id: String) -> bool:
	return id in (data()["stiller"] as Array)

static func buy_style(id: String) -> void:
	var d: = data()
	if not own_style(id):
		(d["stiller"] as Array).append(id)
	d["stil"] = id

static func set_style(id: String) -> void:
	if own_style(id):
		data()["stil"] = id

## Stil çarpanı: kind → stil anahtarı
static func mult_for(a: AttackData, sd: Dictionary) -> float:
	var m: = 1.0
	match a.kind:
		"punch":
			m = float(sd.get("punch", 1.0))
		"kick":
			m = float(sd.get("kick", 1.0))
		"knee", "elbow", "head", "grab", "push":
			m = float(sd.get("dirty", 1.0))
		_:
			m = 1.0
	if a.heavy:
		m *= float(sd.get("heavy", 1.0))
	if a.effect == "counter":
		m *= float(sd.get("counter", 1.0))
	return m

## NPC'nin dövüş stili (rol ve kişiliğe göre, kalıcı)
static func npc_style(n: Node) -> String:
	if n.has_meta("dovus_stil"):
		return str(n.get_meta("dovus_stil"))
	var tr_: Dictionary = n.get("traits")
	var h: = absi(hash(str(n.get("npc_id")) + str(n.get("npc_name"))))
	var s: = "mahalle"
	var role: = str(n.get("role"))
	if n is GangMember:
		s = ["sokak", "guc", "sokak", "kickboks", "boks", "hiz"][h % 6]
	elif role in ["polis", "bekci", "koruma"]:
		s = ["savunma", "boks", "guc"][h % 3]
	elif float(tr_.get("saldirganlik", 0.3)) > 0.65:
		s = ["sokak", "guc", "kickboks"][h % 3]
	elif float(tr_.get("sabir", 0.5)) > 0.65:
		s = ["savunma", "boks", "mahalle"][h % 3]
	else:
		s = ["mahalle", "mahalle", "hiz", "boks", "kickboks"][h % 5]
	n.set_meta("dovus_stil", s)
	return s
