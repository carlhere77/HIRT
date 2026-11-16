class_name People
extends RefCounted



const MALE: = ["Mehmet", "Ali", "Emre", "Hüseyin", "Burak", "Okan", "Kemal", "Murat", "Serkan", "Yusuf", "Cem", "Tolga", "Hakan", "Erkan", "Osman", "Barış", "Kadir", "Sinan"]
const FEMALE: = ["Zeynep", "Fatma", "Elif", "Merve", "Hatice", "Derya", "Sevgi", "Emine", "Gül", "Aylin", "Esra", "Hülya", "Nermin", "Songül"]
const TOPS: = [Color(0.7, 0.2, 0.2), Color(0.2, 0.5, 0.3), Color(0.85, 0.8, 0.7), Color(0.3, 0.3, 0.35), Color(0.55, 0.35, 0.6), 
	Color(0.9, 0.6, 0.2), Color(0.25, 0.4, 0.65), Color(0.15, 0.15, 0.17), Color(0.6, 0.55, 0.45), Color(0.4, 0.15, 0.2)]
const SKINS: = [Color(0.9, 0.73, 0.58), Color(0.84, 0.64, 0.48), Color(0.74, 0.55, 0.4), Color(0.62, 0.45, 0.32)]

const ROLE_TRAITS: = {
	"genc": [[0.5, 0.95], [0.4, 0.9], [0.1, 0.5], [0.3, 0.7], [0.1, 0.4]], 
	"emekli": [[0.3, 0.7], [0.05, 0.35], [0.5, 0.9], [0.5, 0.9], [0.4, 0.7]], 
	"isci": [[0.4, 0.8], [0.2, 0.6], [0.3, 0.7], [0.3, 0.7], [0.2, 0.5]], 
	"ogrenci": [[0.15, 0.6], [0.05, 0.4], [0.3, 0.7], [0.4, 0.8], [0.1, 0.3]], 
	"evhanimi": [[0.15, 0.55], [0.05, 0.3], [0.4, 0.8], [0.5, 0.95], [0.3, 0.6]], 
}

const NICKS: = ["Deli", "Kıvırcık", "Tatar", "Uzun", "Kara", "Fırlama", "Bıçkın", "Sarı", "Minik", "Kel", "Paşa", "Cin"]
const ROLE_GROUP: = {"genc": "gencler", "emekli": "emekliler", "isci": "sakinler", "ogrenci": "sakinler", "evhanimi": "sakinler", "esnaf": "esnaf"}
const SCHEDULES: = {
	"emekli": [[8.0, "cay"], [11.5, "park"], [14.0, "cay_dis"], [18.0, "park"], [20.0, "home"]], 
	"genc": [[1.0, "home"], [10.5, "kose"], [13.5, "cay_dis"], [15.5, "kose"], [18.5, "hangout"], [20.5, "kose"]], 
	"isci": [[7.5, "work"], [12.0, "sanayi_mola"], [13.0, "work"], [16.0, "sanayi_mola"], [16.5, "work"], [18.0, "cay"], [20.5, "home"]], 
	"ogrenci": [[8.0, "wander"], [13.0, "park"], [16.0, "wander"], [19.5, "home"]], 
	"evhanimi": [[9.0, "bakkal"], [10.0, "park"], [12.0, "home"], [15.0, "wander"], [17.5, "home"]], 
}


const SOUTH_PLACE: = {"park": "site_bank", "cay": "kahve", "cay_dis": "pazar", "bakkal": "market", "kose": "hangout_s", "hangout": "hangout_s"}

static func _range(rng: RandomNumberGenerator, r: Array) -> float:
	return rng.randf_range(r[0], r[1])

const GLOSS: = [Color(0.04, 0.04, 0.05), Color(0.06, 0.1, 0.3), Color(0.55, 0.04, 0.05), Color(0.2, 0.24, 0.12), 
	Color(0.62, 0.64, 0.68), Color(0.3, 0.06, 0.12), Color(0.85, 0.82, 0.75), Color(0.05, 0.25, 0.3)]
const WORK: = [Color(0.3, 0.33, 0.38), Color(0.22, 0.3, 0.45), Color(0.4, 0.32, 0.22), Color(0.45, 0.45, 0.42)]
const COAT: = [Color(0.3, 0.28, 0.26), Color(0.22, 0.2, 0.18), Color(0.35, 0.3, 0.22), Color(0.2, 0.22, 0.26), Color(0.42, 0.38, 0.33)]

static func appearance(rng: RandomNumberGenerator, role: String, female: bool) -> Dictionary:
	var age: = "yasli" if role == "emekli" else ("orta" if role in ["isci", "evhanimi", "esnaf"] and rng.randf() < 0.6 else "genc")
	var a: = {
		"gender": "f" if female else "m", "age": age, "skin": SKINS[rng.randi() % SKINS.size()], 
		"height": rng.randf_range(0.93, 1.0) if female else rng.randf_range(0.96, 1.07), 
		"build": rng.randf_range(0.9, 1.25), "nose": rng.randf_range(0.95, 1.3) if not female else rng.randf_range(0.85, 1.05), 
		"hair_col": Color(0.07, 0.05, 0.04) if rng.randf() < 0.65 else Color(0.28, 0.17, 0.09), 
		"accent": [Color(0.55, 0.12, 0.15), Color(0.15, 0.2, 0.35), Color(0.82, 0.78, 0.68), Color(0.25, 0.35, 0.25), Color(0.1, 0.1, 0.12)][rng.randi() % 5], 
		"stubble": false, "beard": false, "mole": rng.randf() < 0.12, "skirt": false, "skinny": false, 
		"shoes": "sneaker", "shoe_col": Color(0.95, 0.95, 0.95), "style": "shirt", "hair": "short", 
		"top": TOPS[rng.randi() % TOPS.size()], "bottom": Color(0.16, 0.2, 0.32), 
	}
	if age == "yasli":
		a["hair_col"] = Color(0.72, 0.72, 0.7)
		a["build"] = rng.randf_range(1.0, 1.3)
	match role:
		"genc", "ogrenci":
			var puffer: = role == "genc" or rng.randf() < 0.5
			a["style"] = "puffer" if puffer else "shirt"
			if puffer:
				a["top"] = GLOSS[rng.randi() % GLOSS.size()]
			a["skinny"] = role == "genc" or rng.randf() < 0.6
			a["bottom"] = [Color(0.06, 0.06, 0.07), Color(0.1, 0.13, 0.24), Color(0.16, 0.2, 0.32)][rng.randi() % 3]
			a["shoe_col"] = Color(0.95, 0.95, 0.95) if rng.randf() < 0.7 else Color(0.08, 0.08, 0.08)
			a["build"] = rng.randf_range(0.88, 1.08)
			if female:
				a["hair"] = "long"
			else:
				var r: = rng.randf()
				a["hair"] = "fade" if r < 0.55 else ("cap" if r < 0.8 else "short")
				a["stubble"] = rng.randf() < (0.75 if role == "genc" else 0.3)
		"isci":
			a["style"] = "shirt"
			a["top"] = WORK[rng.randi() % WORK.size()]
			a["bottom"] = Color(0.18, 0.2, 0.25)
			a["shoes"] = "dress"
			a["hair"] = "short" if rng.randf() < 0.7 else "bald"
			a["stubble"] = rng.randf() < 0.5
			a["beard"] = not a["stubble"] and rng.randf() < 0.3
		"emekli":
			a["style"] = "coat" if rng.randf() < 0.65 else "shirt"
			a["top"] = COAT[rng.randi() % COAT.size()]
			a["bottom"] = Color(0.25, 0.24, 0.22)
			a["shoes"] = "dress"
			if female:
				a["hair"] = "scarf" if rng.randf() < 0.7 else "short"
				a["skirt"] = true
			else:
				a["hair"] = "kasket" if rng.randf() < 0.5 else ("bald" if rng.randf() < 0.4 else "short")
				a["accent"] = COAT[rng.randi() % COAT.size()].darkened(0.2)
				a["beard"] = rng.randf() < 0.35
		"evhanimi":
			a["style"] = "coat" if rng.randf() < 0.6 else "shirt"
			a["top"] = [Color(0.4, 0.2, 0.3), Color(0.25, 0.3, 0.4), Color(0.45, 0.4, 0.3), Color(0.3, 0.35, 0.3)][rng.randi() % 4]
			a["skirt"] = rng.randf() < 0.5
			a["shoes"] = "dress"
			a["hair"] = "scarf" if rng.randf() < 0.6 else "long"
		"esnaf":
			a["style"] = "shirt"
			a["shoes"] = "dress"
	return a

static func build(main: Node) -> Array:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 424242
	var P: Dictionary = main.world.points
	var doors: Array = main.world.doors
	var out: Array = []

	# v0.60.1: esnaf (Hasan, Rıza, Necati, Bayram, Nur, Kemal) 08:00–22:00 dükkânda
	var story: = [
		{"id": "hasan", "name": "Bakkal Hasan", "role": "esnaf", "action": "talk_hasan", "work": P["bakkal"] + Vector3(0, 0, 1.85), "yaw": PI, 
			"sched": [[8.0, "work"], [22.0, "home"]], "traits": [0.6, 0.15, 0.85, 0.85], "wealth": 0.7, "female": false, 
			"look": {"top": Color(0.85, 0.85, 0.8), "beard": true, "hair": "bald", "age": "orta", "build": 1.25, "hair_col": Color(0.4, 0.38, 0.36), "apron": true, "style": "shirt"}}, 
		{"id": "riza", "name": "Berber Rıza", "role": "esnaf", "action": "talk_riza", "work": P["berber"] + Vector3(0, 0, 0.6), "yaw": float(P.get("berber_yaw", PI)), 
			"sched": [[8.0, "work"], [22.0, "home"]], "traits": [0.55, 0.2, 0.7, 0.9], "wealth": 0.6, "female": false, 
			"look": {"top": Color(0.95, 0.95, 0.95), "beard": false, "hair": "short", "age": "orta", "build": 1.0}}, 
		{"id": "necati", "name": "Çaycı Necati", "role": "esnaf", "action": "talk_necati", "work": P["cay"] + Vector3(0, 0, 1.8), "yaw": PI, 
			"sched": [[8.0, "work"], [22.0, "home"]], "traits": [0.5, 0.2, 0.8, 0.95], "wealth": 0.45, "female": false, 
			"look": {"top": Color(0.6, 0.15, 0.1), "beard": true, "hair": "short", "age": "orta", "build": 1.1}}, 
		{"id": "bayram", "name": "Fırıncı Bayram", "role": "esnaf", "action": "talk_firin", "work": P["carsi_firin"] + Vector3(0, 0, 1.7), "yaw": PI, 
			"sched": [[8.0, "work"], [22.0, "home"]], "traits": [0.5, 0.15, 0.8, 0.9], "wealth": 0.5, "female": false, 
			"look": {"top": Color(0.95, 0.95, 0.92), "beard": false, "stubble": true, "hair": "short", "age": "orta", "build": 1.2, "apron": true, "style": "shirt"}}, 
		{"id": "nur", "name": "Tezgâhtar Nur", "role": "esnaf", "action": "talk_giyim", "work": P["giyim"] + Vector3(0, 0, 1.7), "yaw": PI, 
			"sched": [[8.0, "work"], [22.0, "home"]], "traits": [0.45, 0.2, 0.7, 0.9], "wealth": 0.5, "female": true, 
			"look": {"top": Color(0.4, 0.2, 0.5), "hair": "long", "age": "genc", "build": 0.95, "hair_col": Color(0.3, 0.16, 0.08)}}, 
		{"id": "kemal", "name": "Usta Kemal", "role": "esnaf", "action": "talk_sanayi", "work": P["sanayi"], "yaw": PI * 0.75, 
			"sched": [[8.0, "work"], [22.0, "home"]], "traits": [0.75, 0.35, 0.55, 0.6], "wealth": 0.6, "female": false, 
			"look": {"top": Color(0.2, 0.25, 0.45), "hair": "cap", "accent": Color(0.6, 0.15, 0.1), "beard": true, "age": "orta", "build": 1.15, "style": "shirt", "shoes": "dress"}}, 
		{"id": "cemil", "name": "Kara Cemil", "role": "genc", "action": "talk_cemil", "work": P["cemil"], "yaw": PI, 
			"sched": [[0.0, "work"]], "traits": [0.9, 0.8, 0.3, 0.5], "wealth": 0.8, "female": false, 
			"look": {"top": Color(0.03, 0.03, 0.035), "bottom": Color(0.05, 0.05, 0.06), "stubble": true, "beard": false, "hair": "fade", "age": "orta", "build": 1.12, "style": "puffer", "skinny": true, "shoes": "sneaker", "shoe_col": Color(0.95, 0.95, 0.95), "mole": true, "nose": 1.25}}, 
		{"id": "selim", "name": "Kumarbaz Selim", "role": "isci", "action": "talk_selim", "work": P["selim"], "yaw": PI * 0.5, 
			"sched": [[10.0, "work"], [23.0, "home"]], "traits": [0.3, 0.2, 0.4, 0.6], "wealth": 0.15, "female": false, 
			"look": {"top": Color(0.45, 0.4, 0.3), "stubble": true, "hair": "short", "age": "orta", "build": 0.95, "style": "coat"}}, 
		{"id": "ayse", "name": "Ayşe Teyze", "role": "evhanimi", "action": "talk_ayse", "work": P["ayse"] + Vector3(0, 0, -1.0), "yaw": 0.0, 
			"sched": [[8.0, "work"], [20.0, "home"]], "traits": [0.4, 0.05, 0.9, 0.95], "wealth": 0.5, "female": true, 
			"look": {"top": Color(0.35, 0.22, 0.32), "hair": "scarf", "accent": Color(0.85, 0.82, 0.7), "age": "yasli", "skirt": true, "build": 1.15, "style": "coat"}}, 
		{"id": "rustem", "name": "Hırt Rüstem", "role": "genc", "action": "shop_rustem", "work": P["rustem"], "yaw": PI, 
			"sched": [[0.0, "work"]], "traits": [0.8, 0.5, 0.4, 0.7], "wealth": 0.5, "female": false, 
			"look": {"top": Color(0.55, 0.04, 0.05), "bottom": Color(0.05, 0.05, 0.06), "stubble": true, "hair": "fade", "age": "genc", 
				"build": 1.0, "style": "puffer", "skinny": true, "shoes": "sneaker", "shoe_col": Color(0.95, 0.95, 0.95), "nose": 1.3, "mole": false}}, 
		{"id": "muzayede_mudur", "name": "Müzayede Başkanı Kâzım Bey", "role": "esnaf", "action": "talk_auction_manager", "work": P["muzayede_mudur"], "yaw": PI, 
			"sched": [[0.0, "work"]], "traits": [0.65, 0.15, 0.8, 0.85], "wealth": 0.9, "female": false, 
			"look": {"top": Color(0.12, 0.13, 0.18), "bottom": Color(0.08, 0.08, 0.1), "hair": "short", "age": "orta", "build": 1.05, "style": "suit", "shoes": "dress", "beard": false}}, 
		{"id": "muzayede_yardimci", "name": "Müzayede Yardımcısı", "role": "esnaf", "action": "talk_auction_assistant", "work": P["muzayede_yardimci"], "yaw": PI, 
			"sched": [[0.0, "work"]], "traits": [0.45, 0.1, 0.85, 0.9], "wealth": 0.65, "female": true, 
			"look": {"top": Color(0.43, 0.08, 0.13), "bottom": Color(0.1, 0.1, 0.12), "hair": "long", "age": "genc", "build": 0.92, "style": "suit", "shoes": "dress"}}, 
	]
	for s in story:
		if DemoGate.enabled() and s["id"] in ["riza", "nur"]:
			continue
		var look: Dictionary = appearance(rng, s["role"], s["female"])
		for k in s["look"]:
			look[k] = s["look"][k]
		var t: Array = s["traits"]
		var home: Vector3 = doors[rng.randi() % doors.size()]["out"]
		if s["id"] == "ayse":
			home = P["ayse"]
		out.append({"id": s["id"], "name": s["name"], "role": s["role"], "group": "esnaf" if s["role"] == "esnaf" else ROLE_GROUP.get(s["role"], "sakinler"), 
			"story_action": s["action"], "traits": {"cesaret": t[0], "saldirganlik": t[1], "sabir": t[2], "sosyal": t[3]}, 
			"wealth": s["wealth"], "home": home, "work": s["work"], "work_yaw": s["yaw"], "schedule": s["sched"], "look": look})

	var roles: Array = []
	for r in [["emekli", 6], ["genc", 10], ["isci", 4], ["ogrenci", 4], ["evhanimi", 6], ["emekli", 4], ["genc", 4], ["ogrenci", 3], ["evhanimi", 4]]:
		for i in r[1]:
			roles.append(r[0])
	var used_names: Dictionary = {}
	var idx: = 0
	var genc_i: = 0
	for role in roles:
		var female: = false
		match role:
			"emekli", "ogrenci": female = rng.randf() < 0.5
			"genc": female = rng.randf() < 0.17
			"evhanimi": female = true
		var pool: Array = FEMALE if female else MALE
		var nm: String = pool[rng.randi() % pool.size()]
		var tries: = 0
		while used_names.has(nm) and tries < 20:
			nm = pool[rng.randi() % pool.size()]
			tries += 1
		used_names[nm] = true
		var title: String = {"emekli": ("%s Teyze" if female else "%s Amca"), "genc": "%s", "isci": "%s", "ogrenci": "%s", "evhanimi": "%s Abla"}[role] %nm
		if role == "genc" and not female:
			title = NICKS[genc_i % NICKS.size()] + " " + nm
			genc_i += 1
		var tr: Array = ROLE_TRAITS[role]
		var sched: Array = []
		var home: Vector3 = doors[rng.randi() % doors.size()]["out"]
		if idx >= 30:

			var south_doors: Array = doors.filter( func(d): return d["out"].z < -100.0)
			if not south_doors.is_empty():
				home = south_doors[rng.randi() % south_doors.size()]["out"]
		var is_south: = home.z < -100.0
		for item in SCHEDULES[role]:
			var pl: String = item[1]
			if is_south:
				pl = SOUTH_PLACE.get(pl, pl)
			sched.append([clampf(item[0] + rng.randf_range(-0.5, 0.5), 0.0, 23.9), pl])
		var work: = Vector3.INF
		if role == "isci":

			var sl: Array = main.world.points.get("sanayi_sitesi", [])
			if sl.is_empty():
				work = main.world.shops["cay"]["door_out"] + Vector3(rng.randf_range(-6, 6), 0, -1.0)
			else:


				var inf: Dictionary = sl[rng.randi() % sl.size()]
				var side: = -1.0 if rng.randf() < 0.5 else 1.0
				var px: float = (float(inf["x0"]) - 0.35) if side < 0.0 else (float(inf["x1"]) + 0.35)
				work = Vector3(px + rng.randf_range(-0.2, 0.2), 0, float(inf["zf"]) - rng.randf_range(0.9, 1.3))
		out.append({"id": "sakin_%02d" % idx, "name": title, "role": role, "group": ROLE_GROUP[role], "story_action": "", 
			"traits": {"cesaret": _range(rng, tr[0]), "saldirganlik": _range(rng, tr[1]), "sabir": _range(rng, tr[2]), "sosyal": _range(rng, tr[3])}, 
			"wealth": _range(rng, tr[4]), "home": home, "work": work, "work_yaw": rng.randf() * TAU, 
			"schedule": sched, "look": appearance(rng, role, female)})
		idx += 1

	var sg: = [["Deli", "Ali"], ["Kara", "Mert"], ["Kıvırcık", "Emre"], ["Uzun", "Batu"], ["Çakır", "Serkan"]]   # v0.28.0: sokak lakapları
	var sgc: = [Color(0.18, 0.22, 0.35), Color(0.55, 0.32, 0.1), Color(0.1, 0.1, 0.12), Color(0.25, 0.35, 0.2), Color(0.45, 0.08, 0.1), Color(0.018, 0.019, 0.025)]
	for i in 6:
		if i == 5:
			continue   # v0.27.3: Uzi karakteri oyundan kaldırıldı
		var lk: Dictionary = appearance(rng, "genc", false)
		lk["top"] = sgc[i]
		lk["style"] = "shirt" if i % 2 == 0 else "puffer"
		lk["bottom"] = Color(0.12, 0.16, 0.3)
		lk["accent"] = Color(0.95, 0.75, 0.15)
		if i == 5:
			lk.merge({"portrait_sanayi": true, "style": "short_sleeve", "hair": "uzi_soft_curls", "hair_col": Color(0.025, 0.022, 0.025), 
				"skin": Color(0.7, 0.49, 0.39), "beard": true, "stubble": false, "build": 1.16, "height": 1.04, 
				"bottom": Color(0.055, 0.06, 0.075), "shoe_col": Color(0.08, 0.08, 0.09), "accent": Color(0.76, 0.78, 0.8)}, true)
		out.append({"id": "sgenc_%d" % i, "name": "Uzi" if i == 5 else "%s %s" % sg[i], "role": "genc", "group": "gencler", "story_action": "talk_uzi_gng" if i == 5 else "", 
			"traits": {"cesaret": rng.randf_range(0.6, 0.9), "saldirganlik": rng.randf_range(0.35, 0.65), "sabir": rng.randf_range(0.4, 0.7), "sosyal": rng.randf_range(0.6, 0.9)}, 
			"wealth": 0.8 if i == 5 else 0.2, "home": P["gng_bed"] if i == 5 else doors[rng.randi() % doors.size()]["out"], 
			"work": P["gng_studio"] if i == 5 else Vector3.INF, "work_yaw": PI if i == 5 else 0.0, 
			"schedule": [[0.0, "work"]] if i == 5 else [[0.0, "sanayi_kose"], [2.0, "home"], [8.0, "sanayi_kose"]], "look": lk})

	for d in out:
		var same: Array = out.filter( func(o): return o["group"] == d["group"] and o["id"] != d["id"])
		var fr: Array = []
		for i in mini(2, same.size()):
			fr.append(same[rng.randi() % same.size()]["id"])
		d["friends"] = fr
	return out
