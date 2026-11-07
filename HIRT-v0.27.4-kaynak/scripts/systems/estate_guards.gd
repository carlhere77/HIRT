class_name EstateGuards
extends Node
## v0.26: Malikâne korumaları.
##  * Rakip malikâneler (Kartal Rıfat, Çakal Necmi, Kurt Kenan): kapıda iki koruma, revakta bir koruma, bahçede devriye.
##    Malikâne oyuncuya geçerse korumalar oyuncunun adamı olur.
##  * Oyuncunun evleri (Tepe Villası, Tarihi Konak, Hırt Malikânesi): satın alınınca kapıya iki koruma gelir.

var main: Node
var _guards: Dictionary = {}   # id -> [IndoorPerson]
var _check_t: = 0.0

const OWNERS := {"rifat_malikane": "Kartal Rıfat", "necmi_malikane": "Çakal Necmi", "kenan_kosk": "Kurt Kenan"}
const NAMES := ["Koruma Volkan", "Koruma Serdar", "Koruma Tolga", "Koruma Cüneyt", "Koruma Erkan", "Koruma Mert", "Koruma Hakan", "Koruma Barış", "Koruma Onur", "Koruma Ozan"]

func setup(m: Node) -> void :
	main = m
	refresh()

func _owned_house(id: String) -> bool:
	var re = main.get("realestate")
	if re == null:
		return false
	for i in HouseBuilder.SPECS.size():
		if str(HouseBuilder.SPECS[i].get("id", "")) == id:
			return re.is_owned(i)
	return false

func _player_owns(id: String) -> bool:
	if OWNERS.has(id):
		var rv = main.get("rivals")
		return rv != null and rv.is_owned(id)
	return _owned_house(id)

func refresh() -> void :
	var P: Dictionary = main.world.points
	for key in P.keys():
		if not str(key).begins_with("guards_"):
			continue
		var id: String = str(key).substr(7)
		var d: Dictionary = P[key]
		var is_player_house: = d.has("owned")
		var want: = (not is_player_house) or _owned_house(id)
		if want and not _guards.has(id):
			_spawn(id, d)
		elif not want and _guards.has(id):
			for g in _guards[id]:
				if is_instance_valid(g):
					(g as Node).queue_free()
			_guards.erase(id)

func _spawn(id: String, d: Dictionary) -> void :
	var list: Array = []
	var posts: Array = d.get("posts", [])
	var route: Array = d.get("route", [])
	var n: = 0
	for i in posts.size() + (1 if not route.is_empty() else 0):
		var nm: String = NAMES[(absi(hash(id)) + i) % NAMES.size()]
		var spot: Dictionary
		if i < posts.size():
			spot = {"pos": posts[i][0], "yaw": float(posts[i][1]), "pose": ""}
		else:
			spot = {"pos": route[0], "yaw": 0.0, "pose": "", "route": route}
		var g: = IndoorPerson.new()
		g.setup("koruma_%s_%d" % [id, i], nm, _look(i), {"main": spot}, [[0.0, "main"]])
		g.player = main.player
		g.mumbles = ["Merkez, kapı temiz.", "Çevre güvenli.", "Kimse giremez.", "Telsiz kontrol... tamam."]
		main.add_child(g)
		g.update_schedule(0.0, true)
		g.interact = Interactable.create(g, Vector3(0, 1.0, 0), 1.4, "Konuş: " + nm, "estate_guard", [id, g])
		if i == 1 or i == posts.size():
			g.model.set_weapon("tabanca")
		list.append(g)
		n += 1
	_guards[id] = list

func _look(i: int) -> Dictionary:
	var skins: Array = People.SKINS
	return {"gender": "m", "age": "genc" if i % 2 == 0 else "orta", "style": "suit", "top": Color(0.04, 0.04, 0.05), "bottom": Color(0.04, 0.04, 0.05),
		"accent": Color(0.15, 0.15, 0.17), "hair": ["fade", "short", "bald"][i % 3], "hair_col": Color(0.06, 0.05, 0.04), "stubble": i % 2 == 1,
		"beard": i == 2, "build": 1.25 + (i % 2) * 0.1, "height": 1.05, "shoes": "dress", "skin": skins[(i * 3 + 1) % skins.size()]}

func talk(data: Array) -> void :
	var id: String = data[0]
	var g: IndoorPerson = data[1]
	if is_instance_valid(g):
		g.face_player(4.0)
	var name: = g.display_name if is_instance_valid(g) else "Koruma"
	var text: = ""
	if _player_owns(id):
		text = ["Patron! Her şey yolunda, kimse yaklaşmadı.", "Ev emniyette abi. Kameralar açık.", "Gece nöbetini ben tutuyorum, içiniz rahat olsun.", "Bir emriniz var mı patron?"].pick_random()
	elif OWNERS.has(id):
		var boss: String = OWNERS[id]
		var hosp = main.get("hospital")
		var boss_id: String = {"rifat_malikane": "rifat", "necmi_malikane": "necmi", "kenan_kosk": "kenan"}[id]
		var in_hosp: bool = hosp != null and hosp.is_in(boss_id)
		if gate_open(id):
			text = "İzin verildi, içeri geçebilirsin. Ama gözümüz üstünde."
		elif in_hosp:
			text = "%s hastanede. Ev bize emanet; izinsiz kimse giremez." % boss
		else:
			text = ["Burası %s'ın evi. İzinsiz kimse giremez." % boss, "Uzaklaş delikanlı. Patron misafir kabul etmiyor.", "Kameralar seni çoktan çekti. Kapı kapalı."].pick_random()
		var ch: Array = []
		if not gate_open(id):
			var bribe: = 300 if in_hosp else 900
			ch.append(["Rüşvet teklif et (%d ₺) — 2 dakika içeri gir" % bribe, func(): _bribe(id, name, bribe, in_hosp)])
			ch.append(["\"Ben Hırt'ın torunuyum, çekil.\" (sokak ünü 70+)", func():
				if Game.rep_sokak >= 70:
					_permit[id] = _now() + 120.0
					main.hud.show_dialog(name, "...Peki. Seni tanıyoruz. Geç ama sorun çıkarma.", [])
				else:
					main.hud.show_dialog(name, "Hırt'ın torunu muymuş? Burada isimler değil, patronun sözü geçer. Yürü.", [])])
		ch.append(["Tamam", Callable()])
		main.hud.show_dialog(name, text, ch)
		return
	else:
		text = "Burası özel mülk."
	main.hud.show_dialog(name, text, [])

func _bribe(id: String, name: String, price: int, in_hosp: bool) -> void :
	if not in_hosp and Game.rep_sokak < 40:
		main.hud.show_dialog(name, "Paranı cebine koy. Patron duyarsa ikimizi de gömer. (Sokak ünün yetmiyor: en az 40.)", [])
		return
	if not Game.spend(price, "Koruma rüşveti"):
		return
	_permit[id] = _now() + 120.0
	main.hud.show_dialog(name, "Ben bir şey görmedim. İki dakikan var.", [])

var _permit: Dictionary = {}   # id -> izin bitiş zamanı (sn)

func _now() -> float:
	return Time.get_ticks_msec() / 1000.0

func gate_open(id: String) -> bool:
	return _player_owns(id) or float(_permit.get(id, 0.0)) > _now()

func _set_gate(id: String, open: bool) -> void :
	if not main.world.has_meta("gate_" + id):
		return
	var gb: StaticBody3D = main.world.get_meta("gate_" + id)
	if not is_instance_valid(gb):
		return
	var layer: = 0 if open else 1
	if gb.collision_layer != layer:
		gb.collision_layer = layer
	for k in 2:
		var h: = gb.get_node_or_null("Kanat%d" % k) as Node3D
		if h:
			var target: = (1.25 if k == 0 else -1.25) if open else 0.0
			if absf(h.rotation.y - target) > 0.002:
				h.rotation.y = lerp_angle(h.rotation.y, target, 0.25)

func _process(delta: float) -> void :
	for id in OWNERS:
		_set_gate(id, gate_open(id))
	_check_t -= delta
	if _check_t > 0.0:
		return
	_check_t = 5.0
	if main.get("_started"):
		refresh()
