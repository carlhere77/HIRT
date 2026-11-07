class_name AuctionHouse
extends Node
## v0.26: Canlı müzayede.
##  * Salonda koltuğa oturup müzayedeye katılırsın; mahallenin hayattaki (hastanede yatmayan) grup başkanları
##    ve koleksiyoncular da salonda oturur, teklif verir.
##  * Müzayede başkanı her lotu açarken eşyayı sahnedeki döner kaidede gösterir.
##  * Her teklif sonrası 10 saniyelik süre başlar; süre biterse lot son teklifi verene satılır.
##  * Sağdaki panelde teklif verenlerin adları ve fiyatları listelenir.

const WEEK_DAYS: = [2, 5]
const START_HOUR: = 12.0
const END_HOUR: = 18.0
const BID_TIME: = 10.0
const LOTS_PER_DAY: = 5

## kind: item / car · value: koleksiyoncuların gözündeki gerçek değer (teklif tavanlarını belirler)
const LOTS: = [
	{"id": "auction_clock", "name": "Osmanlı Masa Saati", "opening": 360, "step": 40, "kind": "item", "value": 700},
	{"id": "auction_ruby", "name": "Yakut Yüzük", "opening": 800, "step": 80, "kind": "item", "value": 1500},
	{"id": "auction_cup", "name": "Altın Kupa", "opening": 520, "step": 50, "kind": "item", "value": 1000},
	{"id": "auction_vase", "name": "Nadir Seramik Vazo", "opening": 300, "step": 30, "kind": "item", "value": 620},
	{"id": "auction_record", "name": "İmzalı Plak", "opening": 260, "step": 30, "kind": "item", "value": 520},
	{"id": "auction_painting", "name": "Yağlı Boya Tablo", "opening": 600, "step": 60, "kind": "item", "value": 1200},
	{"id": "auction_gramofon", "name": "Antika Gramofon", "opening": 380, "step": 40, "kind": "item", "value": 800},
	{"id": "auction_kilic", "name": "Osmanlı Yatağanı", "opening": 900, "step": 90, "kind": "item", "value": 1700},
	{"id": "auction_semaver", "name": "Gümüş Semaver", "opening": 420, "step": 40, "kind": "item", "value": 900},
	{"id": "auction_hali", "name": "El Dokuma Hereke Halı", "opening": 950, "step": 100, "kind": "item", "value": 1900},
	{"id": "auction_heykel", "name": "Bronz At Heykeli", "opening": 700, "step": 70, "kind": "item", "value": 1400},
	{"id": "auction_daktilo", "name": "Antika Daktilo", "opening": 280, "step": 30, "kind": "item", "value": 600},
	{"id": "auction_kamera", "name": "Eski Film Kamerası", "opening": 480, "step": 50, "kind": "item", "value": 1000},
	{"id": "auction_satranc", "name": "Fildişi Satranç Takımı", "opening": 520, "step": 50, "kind": "item", "value": 1100},
	{"id": "auction_pusula", "name": "Gemici Pusulası", "opening": 240, "step": 25, "kind": "item", "value": 520},
	{"id": "auction_tespih", "name": "Kehribar Tespih", "opening": 320, "step": 30, "kind": "item", "value": 700},
	{"id": "auction_mucevher", "name": "Mücevher Kutusu", "opening": 1200, "step": 120, "kind": "item", "value": 2400},
	{"id": "auction_fener", "name": "Antika Gemi Feneri", "opening": 200, "step": 20, "kind": "item", "value": 430},
	{"id": "tofik", "name": "Tofik Şahan · Klasik", "opening": 350, "step": 50, "kind": "car", "value": 700},
	{"id": "bavyera", "name": "BWM F30 · Spor", "opening": 1900, "step": 150, "kind": "car", "value": 3000},
	{"id": "mrc_c63", "name": "MRC C63 · Spor", "opening": 2600, "step": 200, "kind": "car", "value": 4200},
	{"id": "rapida", "name": "Rapida Veloce · Süper", "opening": 3800, "step": 300, "kind": "car", "value": 6200},
]

## Mahallenin grup başkanları (hastane kimliği → ad, cüzdan çarpanı, teklif tarzı)
const BOSSES: = {
	"haydar": ["Kasap Haydar", 0.9, "Bu benim! %d!"],
	"remzi": ["Tilki Remzi", 1.0, "%d veriyorum, kimse kıpırdamasın."],
	"necmi": ["Çakal Necmi", 1.35, "%d. Hırt'ın torunu alamaz bunu."],
	"yasar": ["Bıçkın Yaşar", 1.0, "%d!"],
	"rifat": ["Kartal Rıfat", 1.5, "Kartallar %d der."],
	"selim": ["Drift Selim", 1.1, "%d, hızlı olun!"],
	"harun": ["Sessiz Harun", 1.2, "...%d."],
	"kenan": ["Kurt Kenan", 1.3, "Kurtlar adına %d."],
	"sedat": ["Topal Sedat", 0.8, "%d, son sözüm."],
}
const COLLECTORS: = [
	["feridun", "Koleksiyoncu Feridun Bey", 1.25, "%d lira, efendim.",
		{"gender": "m", "age": "yasli", "style": "suit", "top": Color(0.2, 0.22, 0.3), "hair": "short", "hair_col": Color(0.8, 0.8, 0.8), "beard": true, "build": 1.05}],
	["melek", "Antikacı Melek Hanım", 1.1, "%d diyorum.",
		{"gender": "f", "age": "orta", "style": "coat", "top": Color(0.45, 0.12, 0.2), "hair": "long", "hair_col": Color(0.2, 0.1, 0.05), "build": 0.95}],
	["vedat", "İş İnsanı Vedat", 1.4, "%d. Fiyat mesele değil.",
		{"gender": "m", "age": "orta", "style": "suit", "top": Color(0.08, 0.08, 0.1), "hair": "fade", "hair_col": Color(0.1, 0.08, 0.06), "stubble": true, "build": 1.1}],
]

var main: Node

# --- canlı oturum
var active: = false
var _lots: Array = []
var _lot_i: = -1
var _phase: = ""          # intro / bidding / sold / end
var _phase_t: = 0.0
var _price: = 0
var _leader: = ""          # "" = teklif yok, "player" = oyuncu, aksi halde bidder id
var _timer: = 0.0
var _bids: Array = []     # [[ad, fiyat], ...]
var _bidders: Array = []  # [{id, name, wallet, line, person, max}]
var _ai_t: = 0.0
var _last_call: = 4
var _display: Node3D
var _spot: SpotLight3D
var _preview: Array = []
var _preview_day: = -1

# --- arayüz
var _layer: CanvasLayer
var _panel: PanelContainer
var _l_title: Label
var _l_item: Label
var _l_desc: Label
var _l_price: Label
var _l_timer: Label
var _bar: ProgressBar
var _l_money: Label
var _list: VBoxContainer
var _btn_bid: Button

func setup(owner: Node) -> void :
	main = owner
	var P: Dictionary = main.world.points
	if P.has("auction_join"):
		Interactable.create(main, P["auction_join"] + Vector3(0, 1.0, 0), 1.6, "Müzayedeye katıl (koltuğa otur)", "auction_join")
	_build_ui()

# ------------------------------------------------------------------ takvim
func is_auction_day(day: int = -1) -> bool:
	var d: = Game.day if day < 0 else day
	return (d - 1) % 7 in WEEK_DAYS

func is_open() -> bool:
	return is_auction_day() and Game.day_time >= START_HOUR and Game.day_time < END_HOUR

func next_day() -> int:
	for offset in range(1, 9):
		if is_auction_day(Game.day + offset):
			return Game.day + offset
	return Game.day + 7

func today_lots(day: int = -1) -> Array:
	# günün tohumuna göre 4 eşya + 1 araba
	var rng: = RandomNumberGenerator.new()
	rng.seed = 7919 * (Game.day if day < 0 else day) + 13
	var items: Array = LOTS.filter( func(l): return l["kind"] == "item")
	var cars: Array = LOTS.filter( func(l): return l["kind"] == "car")
	var out: Array = []
	while out.size() < LOTS_PER_DAY - 1:
		var l: Dictionary = items[rng.randi() % items.size()]
		if not out.has(l):
			out.append(l)
	out.insert(rng.randi_range(1, out.size()), cars[rng.randi() % cars.size()])
	return out

func _sold_key(lot: Dictionary) -> String:
	return "auction_%d_%s" % [Game.day, lot["id"]]

# ------------------------------------------------------------------ konuşmalar
func manager_talk() -> void :
	var ch: Array = [["Bugünün kataloğu", func(): catalogue()]]
	if is_open():
		ch.insert(0, ["Müzayedeye katıl (otur)", func(): join()])
	ch.append(["Kapat", Callable()])
	var info: = "Bugün müzayede var; saat 12.00–18.00. Koltuğa otur, ben lotları tek tek açarım. Her tekliften sonra 10 saniye beklerim; ses çıkmazsa çekici vururum." if is_auction_day() else "Müzayedeler her Çarşamba ve Cumartesi, 12.00–18.00 arasında. Sıradaki müzayede Gün %d." % next_day()
	main.hud.show_dialog("Müzayede Başkanı Kâzım Bey", info, ch)

func assistant_talk() -> void :
	main.hud.show_dialog("Müzayede Yardımcısı", "Girişteki vitrinlerde bugünün lotları duruyor. Mahallenin büyükleri de gelir, bilesin; Kartal Rıfat bile bazen salonda oturur. Teklif vermek için koltuğa otur.", [
		["Bugünün kataloğunu aç", func(): catalogue()], ["Kapat", Callable()]])

func catalogue() -> void :
	var lines: PackedStringArray = []
	for lot in today_lots():
		var sold: = bool(Game.flags.get(_sold_key(lot), false))
		lines.append("• %s — açılış %d ₺%s" % [lot["name"], lot["opening"], "  (satıldı)" if sold else ""])
	var head: = "Bugünün lotları:" if is_auction_day() else "Gün %d müzayedesinin lotları belli olunca vitrine konacak. Örnek katalog:" % next_day()
	var ch: Array = []
	if is_open():
		ch.append(["Müzayedeye katıl (otur)", func(): join()])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog("Müzayede Kataloğu", head + "\n" + "\n".join(lines), ch)

# ------------------------------------------------------------------ oturum
func join() -> void :
	if active:
		return
	if not is_open():
		var when: = "bugün 12.00–18.00" if is_auction_day() and Game.day_time < START_HOUR else "Gün %d, 12.00–18.00" % next_day()
		main.hud.show_dialog("Açık Artırma", "Şu an müzayede yok. Sıradaki: %s." % when, [])
		return
	_lots = today_lots().filter( func(l): return not bool(Game.flags.get(_sold_key(l), false)) and not bool(Game.flags.get(_sold_key(l) + "_pas", false)))
	if _lots.is_empty():
		main.hud.show_dialog("Müzayede Başkanı Kâzım Bey", "Bugünün bütün lotları tamamlandı. Çarşamba ve Cumartesi yine bekleriz.", [])
		return
	active = true
	_sit_player()
	_spawn_bidders()
	_ensure_display()
	_lot_i = -1
	_panel.visible = true
	_next_lot()

func leave() -> void :
	if not active:
		return
	# yarıda kalan lot pas geçilmiş sayılır
	if _phase in ["intro", "bidding"] and _lot_i >= 0 and _lot_i < _lots.size():
		Game.flags[_sold_key(_lots[_lot_i]) + "_pas"] = true
	_end_session()

func _end_session() -> void :
	active = false
	_phase = "end"
	_panel.visible = false
	for b in _bidders:
		if is_instance_valid(b["person"]):
			(b["person"] as Node).queue_free()
	_bidders.clear()
	if _display:
		for c in _display.get_children():
			c.queue_free()
	if _spot:
		_spot.visible = false
	_stand_player()

func ui_open() -> bool:
	return active

func _sit_player() -> void :
	var pl = main.player
	var P: Dictionary = main.world.points
	var seats: Array = P.get("auction_seats", [])
	var s: Vector3 = seats[0] if not seats.is_empty() else P["acik_artirma_salon"]
	pl.frozen = true
	pl.process_mode = Node.PROCESS_MODE_DISABLED
	pl.global_position = s + Vector3(0, 0.05, 0)
	pl.reset_physics_interpolation()
	pl.model.process_mode = Node.PROCESS_MODE_ALWAYS
	pl.model.rotation.y = 0.0
	pl.model.set_pose("sit")

func _stand_player() -> void :
	var pl = main.player
	var P: Dictionary = main.world.points
	pl.model.set_pose("")
	pl.global_position = P.get("auction_join", P["acik_artirma_salon"]) + Vector3(0, 0.3, -1.2)
	pl.reset_physics_interpolation()
	pl.process_mode = Node.PROCESS_MODE_INHERIT
	pl.model.process_mode = Node.PROCESS_MODE_INHERIT
	pl.frozen = false

func eligible_bosses() -> Array:
	var out: Array = []
	var hosp = main.get("hospital")
	for id in BOSSES:
		if hosp != null and hosp.has_method("is_in") and (hosp.is_in(id) or (id == "necmi" and hosp.is_in("necmi2"))):
			continue   # hastanede yatan / kalıcı yatağa düşen gelemez
		out.append(id)
	return out

func _spawn_bidders() -> void :
	var P: Dictionary = main.world.points
	var seats: Array = P.get("auction_seats", [])
	var rng: = RandomNumberGenerator.new()
	rng.seed = Game.day * 31 + 7
	var pool: Array = []
	var bosses: = eligible_bosses()
	bosses.shuffle()
	for id in bosses.slice(0, 5):
		var b: Array = BOSSES[id]
		pool.append({"id": id, "name": b[0], "wallet": float(b[1]), "line": b[2], "look": Territory.boss_look(id)})
	for c in COLLECTORS:
		pool.append({"id": c[0], "name": c[1], "wallet": float(c[2]), "line": c[3], "look": c[4]})
	var free_seats: Array = seats.slice(1)
	free_seats.shuffle()
	for i in pool.size():
		var b: Dictionary = pool[i]
		if i < free_seats.size():
			var p: = IndoorPerson.new()
			var look: Dictionary = (b["look"] as Dictionary).duplicate()
			look["skin"] = look.get("skin", People.SKINS[absi(hash(b["id"])) % People.SKINS.size()])
			p.setup("muz_" + b["id"], b["name"], look, {"koltuk": {"pos": free_seats[i] + Vector3(0, 0.05, 0), "yaw": 0.0, "pose": "sit"}}, [[0.0, "koltuk"]])
			p.player = main.player
			main.add_child(p)
			p.update_schedule(0.0, true)
			b["person"] = p
		else:
			b["person"] = null
		_bidders.append(b)

func _ensure_display() -> void :
	var P: Dictionary = main.world.points
	if _display == null:
		_display = Node3D.new()
		_display.name = "MuzayedeKaidesi"
		main.add_child(_display)
		_display.global_position = P.get("auction_pedestal", Vector3(134.5, 1.3, 57.5))
		_spot = SpotLight3D.new()
		_spot.light_color = Color(1.0, 0.93, 0.8)
		_spot.light_energy = 6.0
		_spot.spot_range = 9.0
		_spot.spot_angle = 18.0
		main.add_child(_spot)
		_spot.global_position = _display.global_position + Vector3(0, 5.0, -2.0)
		_spot.look_at(_display.global_position + Vector3(0, 0.4, 0), Vector3.UP)
	_spot.visible = true

func _show_object(lot: Dictionary) -> void :
	for c in _display.get_children():
		c.queue_free()
	if lot["kind"] == "car":
		var car_node: = _car_model(str(lot["id"]))
		car_node.scale = Vector3.ONE * 0.32
		_display.add_child(car_node)
	else:
		var m: = AuctionModels.build(str(lot["id"]))
		m.scale = Vector3.ONE * 1.6
		_display.add_child(m)

func _car_model(id: String) -> Node3D:
	var d: Dictionary = CarModels.def(id)
	var n: = Node3D.new()
	var body: = MeshInstance3D.new()
	body.mesh = CarModels.body_mesh(id)
	body.set_surface_override_material(0, CarModels.paint_mat(Color(0.67, 0.08, 0.07) if id == "tofik" else Color(0.09, 0.12, 0.19)))
	body.set_surface_override_material(6, CarModels.head_mat())
	body.set_surface_override_material(7, CarModels.tail_mat())
	body.position.y = float(d["gc"])
	n.add_child(body)
	var wheel: = CarModels.wheel_mesh(id)
	var wx: float = float(d["W"]) * 0.5 - 0.15
	var zf: float = - float(d["L"]) * 0.5 + float(d["foh"])
	for sx in [-1.0, 1.0]:
		for zz in [zf, zf + float(d["wb"])]:
			var wm: = MeshInstance3D.new()
			wm.mesh = wheel
			wm.position = Vector3(sx * wx, float(d["wr"]) + float(d["gc"]), zz)
			wm.rotation.y = PI if sx < 0 else 0.0
			n.add_child(wm)
	return n

func _say_kazim(text: String) -> void :
	main.hud.show_subtitle("Müzayede Başkanı Kâzım Bey", text)
	var mgr = main.get("people")
	if mgr != null and mgr.has_method("say_by_id"):
		mgr.say_by_id("muzayede_mudur", text)

func _next_lot() -> void :
	_lot_i += 1
	if _lot_i >= _lots.size():
		_say_kazim("Bugünkü müzayedemiz sona erdi. Katılımınız için teşekkürler, beyler, hanımlar.")
		_phase = "end"
		_phase_t = 3.0
		return
	var lot: Dictionary = _lots[_lot_i]
	_price = int(lot["opening"])
	_leader = ""
	_bids.clear()
	_timer = BID_TIME
	_last_call = 4
	_phase = "intro"
	_phase_t = 3.2
	_show_object(lot)
	# her teklifçinin bu lot için tavanı: değer × cüzdan × rastgele (bazıları hiç ilgilenmez)
	var rng: = RandomNumberGenerator.new()
	rng.seed = Game.day * 977 + _lot_i * 131
	for b in _bidders:
		var interest: = rng.randf()
		b["max"] = 0 if interest < 0.3 else int(float(lot["value"]) * float(b["wallet"]) * rng.randf_range(0.55, 1.05))
	_say_kazim("Lot %d: %s! Açılış fiyatı %d lira. Buyurun!" % [_lot_i + 1, lot["name"], _price])
	_refresh_ui()

func player_bid() -> void :
	if not active or _phase not in ["bidding", "intro"]:
		return
	if _leader == "player":
		main.hud.show_notify("En yüksek teklif zaten senin.")
		return
	var lot: Dictionary = _lots[_lot_i]
	var offer: = _price if _leader == "" else _price + int(lot["step"])
	if Game.money < offer:
		main.hud.show_notify("Bu teklif için paran yetmiyor (%d ₺)." % offer)
		return
	if _phase == "intro":
		_phase = "bidding"
	_register_bid("player", "Sen (Hırt)", offer)
	main.player.model.set_pose("hands_up", 0.8)

func _register_bid(id: String, name: String, offer: int) -> void :
	_price = offer
	_leader = id
	_timer = BID_TIME
	_last_call = 4
	_bids.push_front([name, offer])
	if _bids.size() > 9:
		_bids.resize(9)
	Sfx.play("click", -10.0, 0.8)
	_refresh_ui()

func _refresh_preview() -> void :
	_preview_day = Game.day
	for n in _preview:
		if is_instance_valid(n):
			(n as Node).queue_free()
	_preview.clear()
	var spots: Array = main.world.points.get("auction_preview", [])
	var items: Array = today_lots(Game.day if is_auction_day() else next_day()).filter( func(l): return l["kind"] == "item")
	for i in mini(spots.size(), items.size()):
		var m: = AuctionModels.build(str(items[i]["id"]))
		main.add_child(m)
		m.global_position = spots[i]
		m.scale = Vector3.ONE * 0.9
		_preview.append(m)

func _process(delta: float) -> void :
	if _preview_day != Game.day and main.get("_started"):
		_refresh_preview()
	for n in _preview:
		if is_instance_valid(n):
			(n as Node3D).rotate_y(delta * 0.4)
	if not active:
		return
	if main.player and main.player.model:
		main.player.model.animate(0.0, delta)
	if _display and _display.get_child_count() > 0:
		_display.rotate_y(delta * 0.6)
	match _phase:
		"intro":
			_phase_t -= delta
			if _phase_t <= 0.0:
				_phase = "bidding"
				_timer = BID_TIME
				_ai_t = randf_range(1.0, 2.5)
		"bidding":
			_timer -= delta
			_ai_t -= delta
			if _ai_t <= 0.0:
				_ai_t = randf_range(1.2, 3.6)
				_ai_bid()
			var sec: = int(ceil(_timer))
			if sec <= 3 and sec < _last_call and sec > 0:
				_last_call = sec
				var lot: Dictionary = _lots[_lot_i]
				var who: = _leader_name()
				if who == "":
					_say_kazim("%d lira... teklif yok mu? %d..." % [_price, sec])
				else:
					_say_kazim("%d lira, %s... %s!" % [_price, who, ["", "iki", "bir", "bir"][sec] if sec <= 3 else str(sec)])
			if _timer <= 0.0:
				_close_lot()
			_refresh_timer()
		"sold":
			_phase_t -= delta
			if _phase_t <= 0.0:
				_next_lot()
		"end":
			_phase_t -= delta
			if _phase_t <= 0.0:
				_end_session()

func _leader_name() -> String:
	if _leader == "":
		return ""
	if _leader == "player":
		return "Hırt"
	for b in _bidders:
		if b["id"] == _leader:
			return b["name"]
	return ""

func _ai_bid() -> void :
	var lot: Dictionary = _lots[_lot_i]
	var offer: = _price if _leader == "" else _price + int(lot["step"])
	var cands: Array = _bidders.filter( func(b): return b["id"] != _leader and int(b["max"]) >= offer)
	if cands.is_empty():
		return
	# süre azaldıkça daha istekli
	if _timer > 6.0 and randf() < 0.35:
		return
	var b: Dictionary = cands[randi() % cands.size()]
	_register_bid(b["id"], b["name"], offer)
	var p = b.get("person")
	if p != null and is_instance_valid(p):
		(p as IndoorPerson).say(str(b["line"]) % offer, 2.2)
		(p as IndoorPerson).model.set_pose("hands_up", 0.8)
		get_tree().create_timer(0.9).timeout.connect( func(): if is_instance_valid(p): (p as IndoorPerson).model.set_pose("sit"))

func _close_lot() -> void :
	var lot: Dictionary = _lots[_lot_i]
	_phase = "sold"
	_phase_t = 4.0
	Sfx.play("door", -6.0, 1.6)
	if _leader == "":
		_say_kazim("Alıcı çıkmadı. %s geri çekildi." % lot["name"])
		Game.flags[_sold_key(lot) + "_pas"] = true
		_refresh_ui()
		return
	Game.flags[_sold_key(lot)] = true
	if _leader != "player":
		_say_kazim("Satıldı! %s, %d liraya %s'e gitti!" % [lot["name"], _price, _leader_name()])
		_refresh_ui()
		return
	# oyuncu kazandı
	var id: String = lot["id"]
	if lot["kind"] == "item" and not Game.can_add(id):
		_say_kazim("Çantanda yer yok! Lot ikinci teklif sahibine geçti.")
		main.hud.show_notify("Çantan dolu (%d/%d). Koleksiyon eseri alınamadı." % [Game.slots_used(), Game.slots_max()])
		_refresh_ui()
		return
	if not Game.spend(_price, "Açık artırma: %s" % lot["name"]):
		_say_kazim("Ödeme yapılamadı; lot ikinci teklif sahibine geçti.")
		_refresh_ui()
		return
	if lot["kind"] == "item":
		Game.add_item(id)
	else:
		Game.owns_car = true
		Game.car_model = id
		Game.car_color = Color(0.67, 0.08, 0.07) if id == "tofik" else Color(0.09, 0.12, 0.19)
		if main._own_car != null and is_instance_valid(main._own_car):
			main.remove_car(main._own_car)
			main._own_car = null
		main._spawn_own_car()
	Game.change_rep(1, 2)
	_say_kazim("Satıldı! %s, %d liraya Hırt'a! Hayırlı olsun.%s" % [lot["name"], _price, " Araba evinin önüne teslim edildi." if lot["kind"] == "car" else ""])
	_refresh_ui()

# ------------------------------------------------------------------ arayüz
func _build_ui() -> void :
	_layer = CanvasLayer.new()
	_layer.layer = 6
	add_child(_layer)
	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.anchor_left = 1.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 0.0
	_panel.offset_left = -440.0
	_panel.offset_right = -20.0
	_panel.offset_top = 90.0
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.04, 0.03, 0.88)
	sb.border_color = Color(0.8, 0.6, 0.25)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(14)
	_panel.add_theme_stylebox_override("panel", sb)
	_layer.add_child(_panel)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_panel.add_child(v)
	_l_title = _lab(v, 18, Color(1, 0.82, 0.45))
	_l_item = _lab(v, 26, Color(1, 1, 1))
	_l_desc = _lab(v, 15, Color(0.8, 0.78, 0.72))
	_l_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_l_desc.custom_minimum_size = Vector2(400, 0)
	_l_price = _lab(v, 22, Color(0.55, 1.0, 0.6))
	_l_timer = _lab(v, 20, Color(1, 0.9, 0.5))
	_bar = ProgressBar.new()
	_bar.max_value = BID_TIME
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(0, 12)
	v.add_child(_bar)
	_lab(v, 16, Color(1, 0.82, 0.45)).text = "Teklifler"
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(0, 210)
	v.add_child(_list)
	_l_money = _lab(v, 16, Color(0.85, 0.85, 0.85))
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	_btn_bid = Button.new()
	_btn_bid.custom_minimum_size = Vector2(250, 44)
	_btn_bid.pressed.connect(player_bid)
	h.add_child(_btn_bid)
	var bl: = Button.new()
	bl.text = "Ayrıl"
	bl.custom_minimum_size = Vector2(120, 44)
	bl.pressed.connect(leave)
	h.add_child(bl)
	var hint: = _lab(v, 13, Color(0.7, 0.7, 0.7))
	hint.text = "Etkileşim tuşu (E) = teklif ver"

func _lab(parent: Node, size: int, col: Color) -> Label:
	var l: = Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _refresh_ui() -> void :
	if _lot_i < 0 or _lot_i >= _lots.size():
		return
	var lot: Dictionary = _lots[_lot_i]
	_l_title.text = "AÇIK ARTIRMA · Lot %d / %d" % [_lot_i + 1, _lots.size()]
	_l_item.text = lot["name"]
	var desc: = ""
	if lot["kind"] == "car":
		desc = "Otomobil · teslimat evinin önüne"
	elif Game.ITEMS.has(lot["id"]):
		desc = str(Game.ITEMS[lot["id"]].get("aciklama", ""))
	_l_desc.text = desc
	var who: = _leader_name()
	if _phase == "sold":
		_l_price.text = ("SATILDI: %d ₺ — %s" % [_price, who]) if who != "" else "Alıcı çıkmadı"
	else:
		_l_price.text = ("Güncel teklif: %d ₺ — %s" % [_price, who]) if who != "" else "Açılış: %d ₺ (henüz teklif yok)" % _price
	for c in _list.get_children():
		c.queue_free()
	for i in _bids.size():
		var l: = Label.new()
		var row: Array = _bids[i]
		l.text = "%s   —   %d ₺" % [row[0], row[1]]
		l.add_theme_font_size_override("font_size", 17 if i == 0 else 15)
		l.add_theme_color_override("font_color", Color(0.55, 1.0, 0.6) if row[0].begins_with("Sen") else (Color(1, 1, 1) if i == 0 else Color(0.75, 0.75, 0.75)))
		_list.add_child(l)
	var next: = _price if _leader == "" else _price + int(lot["step"])
	_btn_bid.text = "Teklif ver: %d ₺" % next
	_btn_bid.disabled = _leader == "player" or _phase == "sold" or Game.money < next
	_l_money.text = "Cebindeki para: %d ₺" % Game.money
	_refresh_timer()

func _refresh_timer() -> void :
	if _phase == "bidding":
		_l_timer.text = "Kalan süre: %d sn" % int(ceil(maxf(_timer, 0.0)))
		_bar.value = maxf(_timer, 0.0)
	elif _phase == "intro":
		_l_timer.text = "Lot tanıtılıyor..."
		_bar.value = BID_TIME
	elif _phase == "sold":
		_l_timer.text = "Çekiç vuruldu."
		_bar.value = 0.0
