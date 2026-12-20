class_name DialogueDB
extends RefCounted


static var _data: Dictionary = {}

const EVENT_TEXT: = {
	"tehdit": "birini tehdit etmiş", "gasp": "birinden para sızdırmış", "kavga": "kavga çıkarmış", 
	"nakavt": "birini yere sermiş", "laf_at": "millete laf atıyormuş", "yardim": "Ayşe Teyze'ye yardım etmiş", 
	"hirsizlik": "araba çalmış", "arac_carp": "arabayla birine çarpmış", "ozur": "özür dilemiş", 
	"meydan": "kavgaya davet ediyormuş", "polis": "polisle başı derde girmiş", "borc_odedi": "Selim'in borcunu ödemiş", 
}

static func load_db() -> void :
	if not _data.is_empty():
		return
	var f: = FileAccess.open("res://data/diyalog.json", FileAccess.READ)
	if f == null:
		push_error("diyalog.json açılamadı")
		return
	var d = JSON.parse_string(f.get_as_text())
	if typeof(d) == TYPE_DICTIONARY:
		_data = d


static func line(category: String, npc: Object = null, vars: Dictionary = {}) -> String:
	load_db()
	var cat: Dictionary = _data.get(category, {})
	if cat.is_empty():
		return "..."
	var keys: Array = []
	if npc != null:
		var pers: String = npc.personality_class()
		var mood: String = npc.mood_class()
		keys = [pers + "_" + mood, mood, pers, npc.role]
	keys.append("hepsi")
	var pool: Array = []
	for k in keys:
		if cat.has(k):
			pool = cat[k]
			break
	if pool.is_empty():
		for k in cat:
			pool = cat[k]
			break
	var choice: String = pool[randi() % pool.size()]
	if npc != null:
		var recent: Array = npc.recent_lines
		if recent.has(choice) and pool.size() > 1:

			var fresh: Array = pool.filter( func(x): return not recent.has(x))
			if fresh.is_empty():
				fresh = pool.filter( func(x): return recent.is_empty() or x != recent[recent.size() - 1])
			if not fresh.is_empty():
				choice = fresh[randi() % fresh.size()]
		recent.append(choice)
		if recent.size() > 6:
			recent.pop_front()
	for v in vars:
		choice = choice.replace("{" + v + "}", str(vars[v]))
	return choice

static func has_category(category: String, key: String) -> bool:
	load_db()
	return _data.has(category) and _data[category].has(key)


static func line_for_memory(t: String, npc: Object) -> String:
	load_db()
	var pool: Array = _data.get("tanidik", {}).get(t, [])
	if pool.is_empty():
		return line("selam", npc)
	var choice: String = pool[randi() % pool.size()]
	if npc != null:
		var tries: = 0
		while npc.recent_lines.has(choice) and tries < 5 and pool.size() > 1:
			choice = pool[randi() % pool.size()]
			tries += 1
		npc.recent_lines.append(choice)
		if npc.recent_lines.size() > 6:
			npc.recent_lines.pop_front()
	return choice
