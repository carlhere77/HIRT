class_name CombatDB
extends RefCounted
## v0.64.0: dövüş verisi. Önce data/combat/combat_library.tres (editörde düzenlenebilir) okunur;
## dosya yoksa aşağıdaki varsayılanlar kullanılır. build_default() aynı tabloyu .tres olarak yazmak için de kullanılır.

const LIB_PATH: = "res://data/combat/combat_library.tres"
static var _lib: CombatLibrary = null
static var _by_id: Dictionary = {}
static var _w_by_id: Dictionary = {}

static func lib() -> CombatLibrary:
	if _lib == null:
		if ResourceLoader.exists(LIB_PATH):
			_lib = load(LIB_PATH) as CombatLibrary
		if _lib == null or _lib.attacks.is_empty():
			_lib = build_default()
		_by_id.clear()
		for a in _lib.attacks:
			_by_id[a.id] = a
		for w in _lib.weapons:
			_w_by_id[w.id] = w
	return _lib

static func attack(id: String) -> AttackData:
	lib()
	return _by_id.get(id, null)

static func weapon(id: String) -> WeaponData:
	lib()
	return _w_by_id.get(id, null)

static func zone_mult(zone: String) -> float:
	return float(lib().zone_mult.get(zone, 1.0))

static func style(id: String) -> Dictionary:
	return lib().styles.get(id, lib().styles.get("mahalle", {}))

## Ateşli silah verilerini oyunun eşya tablosuna uygular (oyun içi ad ve fiyat korunur)
static func apply_weapons_to_items(items: Dictionary) -> void:
	for w in lib().weapons:
		if not items.has(w.id) or str(items[w.id].get("tur", "")) != "ates":
			continue
		var it: Dictionary = items[w.id]
		it["hasar"] = w.damage
		it["atis"] = w.fire_interval
		it["geri"] = w.recoil
		it["dagilim"] = w.spread
		it["sarjor"] = w.magazine
		it["dolum"] = w.reload_time
		it["menzil"] = w.range_m
		it["sacma"] = w.pellets
		it["otomatik"] = w.automatic
		it["ses_menzil"] = w.noise
		it["agirlik"] = w.weight
		it["cekme"] = w.draw_time
		it["hareket_dagilim"] = w.move_spread
		it["nisan_dagilim"] = w.aim_spread
		it["sinif"] = w.weapon_class


static func _a(id: String, ad: String, anim: String, mirror: bool, dur: float, hit: float, rec: float, dmg: float, reach: float, stam: float,
		zone: String, kind: String, limb: String, extra: Dictionary = {}) -> AttackData:
	var a: = AttackData.new()
	a.id = id
	a.display_name = ad
	a.anim = anim
	a.mirror = mirror
	a.duration = dur
	a.hit_time = hit
	a.recovery = rec
	a.damage = dmg
	a.reach = reach
	a.stamina = stam
	a.zone = zone
	a.kind = kind
	a.limb = limb
	for k in extra:
		a.set(k, extra[k])
	return a

static func _w(id: String, cls: String, dmg: float, interval: float, recoil: float, spread: float, mag: int, reload: float, rng: float,
		noise: float, weight: float, draw: float, pellets: int = 1, auto: bool = false) -> WeaponData:
	var w: = WeaponData.new()
	w.id = id
	w.weapon_class = cls
	w.damage = dmg
	w.fire_interval = interval
	w.recoil = recoil
	w.spread = spread
	w.magazine = mag
	w.reload_time = reload
	w.range_m = rng
	w.noise = noise
	w.weight = weight
	w.draw_time = draw
	w.pellets = pellets
	w.automatic = auto
	return w

static func build_default() -> CombatLibrary:
	var L: = CombatLibrary.new()
	var A: Array[AttackData] = []
	# ---- yumruklar
	A.append(_a("jab", "Sol direkt", "jab", true, 0.32, 0.12, 0.22, 0.85, 1.75, 5.0, "bas", "punch", "hand_l", {"knockback": 1.4, "poise": 0.8}))
	A.append(_a("cross", "Sağ direkt", "cross", false, 0.34, 0.13, 0.24, 1.05, 1.75, 6.0, "bas", "punch", "hand_r", {"knockback": 1.8}))
	A.append(_a("hook", "Kroşe", "hook", true, 0.38, 0.17, 0.28, 1.2, 1.55, 7.0, "bas", "punch", "hand_l", {"knockback": 2.2, "poise": 1.2}))
	A.append(_a("hook_r", "Sağ kroşe", "hook", false, 0.38, 0.17, 0.28, 1.25, 1.55, 7.0, "bas", "punch", "hand_r", {"knockback": 2.2, "poise": 1.2}))
	A.append(_a("upper_l", "Sol aparkat", "uppercut", true, 0.48, 0.24, 0.38, 1.5, 1.5, 9.0, "bas", "punch", "hand_l", {"heavy": true, "poise": 1.4, "knockback": 2.8, "effect": "stun"}))
	A.append(_a("upper", "Sağ aparkat", "uppercut", false, 0.48, 0.24, 0.38, 1.55, 1.5, 10.0, "bas", "punch", "hand_r", {"heavy": true, "poise": 1.5, "knockback": 3.0, "effect": "stun"}))
	A.append(_a("body", "Karaciğer yumruğu", "body", false, 0.4, 0.16, 0.3, 1.0, 1.5, 6.0, "govde", "punch", "hand_r", {"poise": 1.6}))
	A.append(_a("haymaker", "Ağır yumruk", "haymaker", false, 0.62, 0.3, 0.5, 2.2, 1.9, 16.0, "bas", "punch", "hand_r", {"heavy": true, "poise": 2.0, "knockback": 4.0, "lunge": 3.2}))
	A.append(_a("quick", "Hızlı yumruk", "jab", true, 0.24, 0.09, 0.16, 0.6, 1.7, 3.0, "bas", "punch", "hand_l", {"knockback": 0.8, "poise": 0.5}))
	A.append(_a("counter", "Karşı vuruş", "cross", false, 0.3, 0.1, 0.24, 1.8, 1.8, 6.0, "bas", "punch", "hand_r", {"heavy": true, "poise": 1.8, "effect": "counter", "knockback": 3.0}))
	# ---- tekmeler
	A.append(_a("kick_front", "Ön tekme", "kick_front", false, 0.55, 0.23, 0.42, 1.4, 2.1, 10.0, "govde", "kick", "foot_r", {"knockback": 4.5, "poise": 1.6, "effect": "push", "lunge": 2.2, "sound": "kick"}))
	A.append(_a("kick_round", "Döner tekme", "kick_round", false, 0.62, 0.27, 0.48, 1.75, 2.0, 13.0, "govde", "kick", "foot_r", {"heavy": true, "knockback": 3.5, "poise": 1.9, "effect": "stun", "unlock": "tekme_donerek", "sound": "kick"}))
	A.append(_a("kick_low", "Alçak tekme", "kick_low", false, 0.5, 0.23, 0.36, 1.0, 1.85, 8.0, "bacak", "kick", "foot_r", {"knockback": 1.0, "poise": 1.4, "unlock": "alcak_tekme", "sound": "kick"}))
	A.append(_a("stomp", "Yerdekine tekme", "stomp", false, 0.6, 0.3, 0.45, 1.6, 1.5, 9.0, "govde", "kick", "foot_r", {"knockback": 0.2, "sound": "kick"}))
	# ---- yakın mesafe
	A.append(_a("knee", "Diz darbesi", "knee", false, 0.5, 0.21, 0.38, 1.5, 1.25, 9.0, "govde", "knee", "knee_r", {"poise": 1.8, "knockback": 2.0, "sound": "kick"}))
	A.append(_a("elbow", "Dirsek", "elbow", false, 0.42, 0.18, 0.32, 1.45, 1.2, 8.0, "bas", "elbow", "elbow_r", {"poise": 1.6, "effect": "stun", "unlock": "dirsek"}))
	A.append(_a("headbutt", "Kafa atma", "headbutt", false, 0.55, 0.25, 0.42, 1.7, 1.05, 10.0, "bas", "head", "head", {"heavy": true, "poise": 2.2, "effect": "stun", "unlock": "kafa", "knockback": 2.5}))
	A.append(_a("shove", "İtme", "shove", false, 0.5, 0.21, 0.36, 0.35, 1.55, 7.0, "govde", "push", "hand_r", {"poise": 2.4, "knockback": 6.5, "effect": "push"}))
	A.append(_a("grab", "Yakadan tutma", "grab", false, 0.45, 0.16, 0.4, 0.0, 1.35, 8.0, "govde", "grab", "hand_r", {"effect": "grab", "knockback": 0.0, "poise": 0.0}))
	A.append(_a("throw", "Yere fırlatma", "throw", false, 0.6, 0.35, 0.5, 1.1, 1.4, 12.0, "govde", "grab", "hand_r", {"effect": "throw", "knockback": 6.0, "unlock": "firlatma"}))
	A.append(_a("sweep", "Ayak süpürme", "sweep", false, 0.6, 0.3, 0.48, 0.6, 1.7, 12.0, "bacak", "kick", "foot_r", {"effect": "sweep", "knockback": 1.0, "unlock": "supurme", "sound": "kick"}))
	A.append(_a("run_attack", "Koşarak saldırı", "run_attack", false, 0.55, 0.23, 0.42, 1.6, 2.5, 12.0, "bas", "punch", "hand_r", {"heavy": true, "knockback": 5.0, "poise": 2.0, "effect": "push", "lunge": 4.5, "unlock": "kosu"}))
	# ---- savunma
	A.append(_a("dodge_back", "Geri kaçınma", "dodge_back", false, 0.34, 0.0, 0.28, 0.0, 0.0, 14.0, "", "dodge", "", {}))
	A.append(_a("dodge_side", "Yana kaçınma", "dodge_side", false, 0.32, 0.0, 0.26, 0.0, 0.0, 13.0, "", "dodge", "", {}))
	A.append(_a("slip", "Eğilerek sıyrılma", "slip", false, 0.3, 0.0, 0.22, 0.0, 0.0, 9.0, "", "dodge", "", {"unlock": "siyrilma"}))
	A.append(_a("parry", "Savuşturma", "parry", false, 0.3, 0.0, 0.2, 0.0, 0.0, 4.0, "", "parry", "", {}))
	# ---- bıçak
	A.append(_a("k_slash", "Kesme", "slash", false, 0.36, 0.15, 0.26, 0.9, 1.5, 6.0, "govde", "knife", "blade", {"knockback": 1.0, "sound": "stab"}))
	A.append(_a("k_backslash", "Ters kesme", "backslash", false, 0.36, 0.15, 0.26, 1.0, 1.5, 6.0, "kol", "knife", "blade", {"knockback": 1.0, "sound": "stab"}))
	A.append(_a("k_thrust", "Saplama", "thrust", false, 0.4, 0.18, 0.32, 1.35, 1.55, 8.0, "govde", "knife", "blade", {"knockback": 1.5, "sound": "stab"}))
	A.append(_a("k_lunge", "Atılarak saplama", "lunge_stab", false, 0.62, 0.13, 0.5, 2.1, 1.9, 13.0, "govde", "knife", "blade", {"heavy": true, "lunge": 3.4, "knockback": 2.0, "sound": "stab"}))
	A.append(_a("k_overhead", "Tepeden saplama", "knife_overhead", false, 0.55, 0.27, 0.45, 2.3, 1.45, 14.0, "bas", "knife", "blade", {"heavy": true, "knockback": 2.0, "poise": 2.0, "sound": "stab"}))
	A.append(_a("k_run", "Koşarken kesme", "slash", false, 0.4, 0.15, 0.3, 1.3, 2.0, 9.0, "govde", "knife", "blade", {"lunge": 4.0, "knockback": 2.0, "sound": "stab"}))
	L.attacks = A
	# ---- ateşli silahlar (oyun içi adlar game_state.gd'de)
	var W: Array[WeaponData] = []
	W.append(_w("tabanca", "tabanca", 34.0, 0.2, 0.035, 1.1, 12, 1.35, 70.0, 60.0, 0.9, 0.3))
	W.append(_w("altipatlar", "revolver", 64.0, 0.55, 0.085, 0.6, 6, 2.3, 85.0, 75.0, 1.2, 0.38))
	W.append(_w("pompali", "pompali", 15.0, 0.9, 0.13, 4.8, 6, 2.7, 32.0, 85.0, 3.4, 0.55, 8))
	W.append(_w("tarama", "hafif_makineli", 20.0, 0.085, 0.024, 2.4, 30, 2.0, 55.0, 70.0, 2.6, 0.45, 1, true))
	W.append(_w("piyade", "otomatik_tufek", 28.0, 0.11, 0.032, 1.5, 30, 2.4, 110.0, 95.0, 3.6, 0.6, 1, true))
	for w in W:
		w.move_spread = 1.8 if w.weapon_class in ["tabanca", "revolver"] else 2.2
		w.aim_spread = 0.55
	L.weapons = W
	L.combos = default_combos()
	L.styles = default_styles()
	return L

## Girdiler: L hafif (sol tık), H ağır (Q / basılı sol tık), K tekme (F), G yaka (E), P itme (sağ tık + sol tık),
## D kaçınma (Alt), B başarılı savunma / savuşturma, R koşarken saldırı
static func default_combos() -> Array[Dictionary]:
	var C: Array[Dictionary] = []
	var add: = func(name: String, seq: Array, moves: Array, bonus: float, style: String = "") -> void:
		C.append({"name": name, "seq": seq, "moves": moves, "bonus": bonus, "style": style})
	add.call("Bir-iki", ["L", "L"], ["jab", "cross"], 1.1)
	# v0.66.0 kroşe (HK) ve aparkat (UC) tuşlarıyla kombinasyonlar
	add.call("Kroşe-aparkat", ["HK", "UC"], ["hook", "upper"], 1.3)
	add.call("Direkt-kroşe", ["L", "HK"], ["jab", "hook_r"], 1.15)
	add.call("Direkt-direkt-kroşe-aparkat", ["L", "L", "HK", "UC"], ["jab", "cross", "hook", "upper"], 1.4)
	add.call("Direkt-kroşe-kroşe", ["L", "HK", "HK"], ["jab", "hook_r", "hook"], 1.3)
	add.call("Aparkat-direkt-kroşe", ["UC", "L", "HK"], ["upper_l", "cross", "hook"], 1.3)
	add.call("Kroşe-aparkat-direkt", ["HK", "UC", "L"], ["hook", "upper", "cross"], 1.35)
	add.call("Bir-iki-kroşe", ["L", "L", "L"], ["jab", "cross", "hook"], 1.25)
	add.call("Mahalle dörtlüsü", ["L", "L", "L", "L"], ["jab", "cross", "hook", "upper"], 1.35)
	add.call("Bir-iki-aparkat", ["L", "L", "H"], ["jab", "cross", "upper"], 1.3)
	add.call("Sağ-aparkat-tekme", ["L", "L", "H", "K"], ["jab", "cross", "upper", "kick_round"], 1.4)
	add.call("Bir-iki-tekme", ["L", "L", "K"], ["jab", "cross", "kick_round"], 1.3, "kickboks")
	add.call("Direkt-alçak tekme", ["L", "K"], ["jab", "kick_low"], 1.2)
	add.call("Seri + dirsek", ["L", "L", "L", "H"], ["jab", "cross", "hook", "elbow"], 1.35, "sokak")
	add.call("Kickboks beşlisi", ["L", "L", "L", "L", "K"], ["jab", "cross", "hook", "upper", "kick_round"], 1.5, "kickboks")
	add.call("Tekme-yumruk", ["K", "L"], ["kick_front", "cross"], 1.2)
	add.call("Tekme + bir-iki", ["K", "L", "L"], ["kick_low", "jab", "cross"], 1.3)
	add.call("Çift tekme", ["K", "K"], ["kick_low", "kick_round"], 1.3, "kickboks")
	add.call("Savunma + karşı", ["B", "L"], ["parry", "counter"], 1.4)
	add.call("Karşı aparkat", ["B", "H"], ["parry", "upper"], 1.45)
	add.call("Karşı tekme", ["B", "K"], ["parry", "kick_front"], 1.35)
	add.call("Kaçınma + ağır", ["D", "H"], ["dodge", "haymaker"], 1.4)
	add.call("Kaçıp yapıştır", ["D", "L"], ["dodge", "hook_r"], 1.3)
	add.call("Kaçıp tekme", ["D", "K"], ["dodge", "kick_round"], 1.35)
	add.call("İt + hızlı", ["P", "L"], ["shove", "quick"], 1.25)
	add.call("İt + seri", ["P", "L", "L"], ["shove", "quick", "cross"], 1.35)
	add.call("İt + tekme", ["P", "K"], ["shove", "kick_front"], 1.35)
	add.call("Yaka + diz", ["G", "L"], ["grab", "knee"], 1.3)
	add.call("Çift diz", ["G", "L", "L"], ["grab", "knee", "knee"], 1.45)
	add.call("Yaka + kafa", ["G", "H"], ["grab", "headbutt"], 1.45, "sokak")
	add.call("Diz + kafa", ["G", "L", "H"], ["grab", "knee", "headbutt"], 1.55, "sokak")
	add.call("Yaka + fırlat", ["G", "K"], ["grab", "throw"], 1.3)
	add.call("Koşu + kroşe", ["R", "L"], ["run_attack", "hook"], 1.3)
	add.call("Koşarak tekme", ["R", "K"], ["run_attack", "kick_front"], 1.35)
	add.call("Ağır + kroşe", ["H", "L"], ["haymaker", "hook"], 1.25, "guc")
	add.call("Kaçış serisi", ["D", "L", "L"], ["dodge", "hook_r", "upper"], 1.45, "hiz")
	add.call("Gövde + baş", ["L", "H", "L"], ["jab", "body", "hook"], 1.35, "boks")
	return C

static func default_styles() -> Dictionary:
	return {
		"mahalle": {"ad": "Mahalle kavgası", "aciklama": "Dengeli. Her şeyden biraz: yumruk, ön tekme, yaka.", "punch": 1.0, "kick": 1.0, "dirty": 1.0, "heavy": 1.0, "speed": 1.0, "stamina": 1.0, "block": 1.0, "parry": 1.0, "counter": 1.0, "poise": 1.0, "ucret": 0},
		"boks": {"ad": "Boks", "aciklama": "Yumruklar %20 sert ve hızlı, savuşturma penceresi geniş. Tekmeler zayıf.", "punch": 1.2, "kick": 0.75, "dirty": 0.9, "heavy": 1.05, "speed": 1.08, "stamina": 0.95, "block": 0.9, "parry": 1.4, "counter": 1.25, "poise": 1.0, "ucret": 600},
		"kickboks": {"ad": "Kickboks", "aciklama": "Tekmeler %30 sert ve daha az yorar; yumruk-tekme kombinasyonları.", "punch": 0.95, "kick": 1.3, "dirty": 0.9, "heavy": 1.0, "speed": 1.0, "stamina": 0.9, "block": 1.0, "parry": 1.0, "counter": 1.0, "poise": 1.1, "ucret": 800},
		"sokak": {"ad": "Sokak dövüşü", "aciklama": "Kafa, dirsek, diz ve yaka %35 sert; duvara çarptırmak daha çok acıtır.", "punch": 1.0, "kick": 0.95, "dirty": 1.35, "heavy": 1.1, "speed": 1.0, "stamina": 1.0, "block": 1.05, "parry": 0.9, "counter": 1.0, "poise": 1.15, "ucret": 500},
		"guc": {"ad": "Güç odaklı", "aciklama": "Ağır vuruşlar %35 sert, savunma kırar; ama yavaşsın ve çabuk yorulursun.", "punch": 1.1, "kick": 1.1, "dirty": 1.1, "heavy": 1.35, "speed": 0.88, "stamina": 1.12, "block": 1.0, "parry": 0.85, "counter": 1.0, "poise": 1.4, "ucret": 700},
		"hiz": {"ad": "Hız odaklı", "aciklama": "%18 daha hızlı vurur, az yorulursun; vuruşlar biraz hafif.", "punch": 0.9, "kick": 0.9, "dirty": 0.9, "heavy": 0.85, "speed": 1.18, "stamina": 0.85, "block": 1.0, "parry": 1.15, "counter": 1.1, "poise": 0.85, "ucret": 700},
		"savunma": {"ad": "Savunma odaklı", "aciklama": "Savunma %35 az yorar, savuşturma kolay, karşı vuruşlar %30 sert.", "punch": 0.95, "kick": 0.95, "dirty": 0.95, "heavy": 0.95, "speed": 1.0, "stamina": 0.95, "block": 0.65, "parry": 1.6, "counter": 1.3, "poise": 1.0, "ucret": 650},
	}
