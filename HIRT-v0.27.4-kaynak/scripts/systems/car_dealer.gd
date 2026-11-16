class_name CarDealer
extends Node
## v0.26: Şahin Motors Oto Galeri — sınıfa göre katalog, teknik bilgi kartı, renk seçimi, nakit / kredili alım,
## takas, aracını satma, 90 saniyelik test sürüşü. Kredi taksitleri her yeni günde cebinden düşer.

var main: Node
var _test_car: Car
var _test_t: = 0.0
var _seller: IndoorPerson

const CLASS_ORDER := ["klasik", "hatch", "sedan", "station", "suv", "spor", "super"]
const CREDIT_DOWN := 0.3
const CREDIT_DAYS := 10
const CREDIT_RATE := 0.15

func setup(m: Node) -> void :
	main = m
	var P: Dictionary = main.world.points
	if not P.has("galeri_satis"):
		return
	_seller = IndoorPerson.new()
	_seller.setup("galeri_burak", "Satış Danışmanı Burak", {"gender": "m", "age": "genc", "style": "suit", "top": Color(0.1, 0.12, 0.2), "bottom": Color(0.08, 0.08, 0.1),
		"hair": "fade", "hair_col": Color(0.08, 0.06, 0.05), "stubble": true, "build": 1.0, "shoes": "dress", "skin": People.SKINS[2]},
		{"main": {"pos": P["galeri_satis"], "yaw": PI, "pose": ""}}, [[0.0, "main"]])
	_seller.player = main.player
	_seller.mumbles = ["Hoş geldiniz, kahve ikram edeyim mi?", "Bu ay kredide faiz yok gibi, kaçırmayın!", "Takasa her marka alıyoruz.", "Test sürüşü ücretsiz abi."]
	main.add_child(_seller)
	_seller.update_schedule(0.0, true)
	Interactable.create(main, P["galeri_satis"] + Vector3(0, 1.0, 0), 1.8, "Satış Danışmanı Burak ile konuş", "galeri")
	Interactable.create(main, P["galeri"] + Vector3(0, 1.0, 0), 1.6, "Şahin Motors Galeri", "galeri")

func _hud():
	return main.hud

func price_of(id: String) -> int:
	return int(CarModels.MODELS[id]["fiyat"]) if CarModels.MODELS.has(id) else 0

func trade_value() -> int:
	if not Game.owns_car:
		return 0
	return int(price_of(Game.car_model) * 0.55)

# ------------------------------------------------------------------ ana menü
func talk() -> void :
	var ch: Array = [["Araçlara göz at", func(): _classes()]]
	if Game.owns_car:
		ch.append(["Arabamı takas değerine sat (%d ₺)" % trade_value(), func(): _sell_confirm()])
	if _credit_active():
		ch.append(["Kredi durumum", func(): _credit_info()])
	ch.append(["Kapat", Callable()])
	var t: = "Şahin Motors'a hoş geldiniz! Klasikten süper spora, sıfır ayarında araçlar. Nakit, kredi, takas... Hepsini konuşuruz."
	if Game.owns_car:
		t += "\nAltınızdaki %s için takas değerimiz: %d ₺." % [CarModels.MODELS[Game.car_model]["ad"], trade_value()]
	_hud().show_dialog("Satış Danışmanı Burak", t, ch)

func _classes() -> void :
	var ch: Array = []
	for cl in CLASS_ORDER:
		var ids: Array = CarModels.MODELS.keys().filter( func(i): return CarModels.MODELS[i]["sinif"] == cl)
		if ids.is_empty():
			continue
		var lo: int = 1 << 30
		var hi: = 0
		for i in ids:
			lo = mini(lo, price_of(i))
			hi = maxi(hi, price_of(i))
		var cls: String = cl
		ch.append(["%s  (%d model · %d–%d ₺)" % [CarModels.CLASS_NAMES[cl], ids.size(), lo, hi], func(): _list(cls)])
	ch.append(["Geri", func(): talk()])
	_hud().show_dialog("Katalog", "Hangi sınıf?", ch)

func _list(cl: String) -> void :
	var ids: Array = CarModels.MODELS.keys().filter( func(i): return CarModels.MODELS[i]["sinif"] == cl)
	ids.sort_custom( func(a, b): return price_of(a) < price_of(b))
	var ch: Array = []
	for id in ids:
		var d: Dictionary = CarModels.MODELS[id]
		var mid: String = id
		ch.append(["%s — %d ₺ · %d km/sa%s" % [d["ad"], price_of(id), int(float(d["vmax"]) * 3.6), "  (sende)" if Game.owns_car and Game.car_model == id else ""], func(): card(mid)])
	ch.append(["Geri", func(): _classes()])
	_hud().show_dialog(CarModels.CLASS_NAMES[cl], "Model seç; teknik bilgi ve fiyat kartı açılır.", ch)

func card(id: String) -> void :
	var d: Dictionary = CarModels.MODELS[id]
	var accel: float = float(d["accel"])
	var t100: = 27.8 / maxf(accel, 1.0)
	var price: = price_of(id)
	var lines: = PackedStringArray([
		"Sınıf: %s" % CarModels.CLASS_NAMES[d["sinif"]],
		"Azami hız: %d km/sa" % int(float(d["vmax"]) * 3.6),
		"0-100 km/sa: %.1f sn" % t100,
		"Fren: %s   ·   Direksiyon: %s" % [_rate(float(d["brake"]), 20.0, 30.0), _rate(float(d["steer"]), 2.0, 2.5)],
		"Boyut: %.2f m × %.2f m" % [float(d["L"]), float(d["W"])],
		"Fiyat: %d ₺" % price])
	if Game.owns_car and Game.car_model != id:
		lines.append("Takasla: %d ₺ (aracın %d ₺ düşülür)" % [maxi(0, price - trade_value()), trade_value()])
	var down: = int(price * CREDIT_DOWN)
	var daily: = int(ceil(float(price - down) * (1.0 + CREDIT_RATE) / CREDIT_DAYS))
	lines.append("Kredi: %d ₺ peşin + %d gün × %d ₺" % [down, CREDIT_DAYS, daily])
	var ch: Array = []
	if not (Game.owns_car and Game.car_model == id):
		ch.append(["Renk seç ve nakit al", func(): _colors(id, "nakit")])
		ch.append(["Renk seç ve krediyle al", func(): _colors(id, "kredi")])
	ch.append(["Test sürüşü (90 sn, ücretsiz)", func(): test_drive(id)])
	ch.append(["Geri", func(): _list(str(d["sinif"]))])
	_hud().show_dialog(str(d["ad"]), "\n".join(lines), ch)

func _rate(v: float, lo: float, hi: float) -> String:
	var t: = clampf((v - lo) / (hi - lo), 0.0, 1.0)
	return ["orta", "iyi", "çok iyi", "mükemmel"][int(t * 3.0)]

func _colors(id: String, how: String) -> void :
	var d: Dictionary = CarModels.MODELS[id]
	var names: = {"0": "Fabrika rengi 1", "1": "Fabrika rengi 2", "2": "Fabrika rengi 3", "3": "Fabrika rengi 4"}
	var ch: Array = []
	var cols: Array = d["colors"]
	for i in cols.size():
		var col: Color = cols[i]
		ch.append(["%s (%s)" % [names.get(str(i), "Renk"), _col_name(col)], func(): _confirm(id, col, how)])
	ch.append(["Geri", func(): card(id)])
	_hud().show_dialog("Renk", "Fabrika renklerinden birini seç. Özel boya için Tuncay Modifiye yan tarafta.", ch)

func _col_name(c: Color) -> String:
	if c.v < 0.15:
		return "siyah"
	if c.s < 0.15:
		return "beyaz" if c.v > 0.8 else "gri"
	var h: = c.h * 360.0
	if h < 20 or h > 340: return "kırmızı"
	if h < 45: return "turuncu"
	if h < 70: return "sarı"
	if h < 160: return "yeşil"
	if h < 260: return "mavi"
	return "mor"

func _confirm(id: String, col: Color, how: String) -> void :
	var price: = price_of(id)
	var tv: = trade_value() if Game.owns_car and Game.car_model != id else 0
	var ch: Array = []
	if tv > 0:
		ch.append(["Eski arabamı takasa ver (-%d ₺)" % tv, func(): _buy(id, col, how, true)])
		ch.append(["Takassız al (eski araba gider, para verilmez)", func(): _buy(id, col, how, false)])
	else:
		ch.append(["Onayla", func(): _buy(id, col, how, false)])
	ch.append(["Vazgeç", func(): card(id)])
	var t: = "%s, %s. Fiyat %d ₺." % [CarModels.MODELS[id]["ad"], _col_name(col), price]
	if how == "kredi":
		t += " Kredi: %d ₺ peşin, kalanı %d günde." % [int(price * CREDIT_DOWN), CREDIT_DAYS]
		if _credit_active():
			_hud().show_dialog("Satış Danışmanı Burak", "Abi önce mevcut kredin bitsin, ikinci krediyi banka onaylamaz.", [["Tamam", func(): card(id)]])
			return
	_hud().show_dialog("Sözleşme", t, ch)

func _buy(id: String, col: Color, how: String, trade: bool) -> void :
	var price: = price_of(id)
	var tv: = trade_value() if trade else 0
	var need: = price - tv
	if how == "kredi":
		need = int(price * CREDIT_DOWN) - tv
	need = maxi(0, need)
	if not Game.spend(need, "Galeri: %s" % CarModels.MODELS[id]["ad"]):
		return
	if how == "kredi":
		var rest: = maxi(0, price - int(price * CREDIT_DOWN) - maxi(0, tv - int(price * CREDIT_DOWN)))
		var total: = int(ceil(float(rest) * (1.0 + CREDIT_RATE)))
		Game.flags["kredi"] = {"kalan": total, "gunluk": int(ceil(float(total) / CREDIT_DAYS)), "gecikme": 0, "arac": id}
	main.keep_old_car()   # v0.58.0: eski araba otoparkın 2. yerine
	Game.owns_car = true
	Game.car_model = id
	Game.car_color = col
	var mods: Dictionary = CarMods.mods()
	mods.erase("paint")
	mods.erase("finish")
	if main._own_car != null and is_instance_valid(main._own_car):
		main.remove_car(main._own_car)
		main._own_car = null
	_spawn_here()
	Game.change_rep(1, 4)
	Sfx.play("cash", -6.0)
	_hud().show_dialog("Hayırlı olsun!", "%s artık senin. Anahtar elinde; araba evinin yanındaki Sanayi Köşesi otoparkında (1. yer). Eski araban 2. yerde duruyor.%s" % [CarModels.MODELS[id]["ad"], "\nTaksit her sabah otomatik düşer." if how == "kredi" else ""], [])

func _spawn_here() -> void :
	var P: Dictionary = main.world.points
	var ps: Array = main.park_spot(0)   # v0.58.0: alınan araba evin yanındaki otoparka teslim edilir
	main._own_car = main.spawn_car(ps[0], ps[1], "player_owned", Game.car_color, "", Game.car_model)

func _sell_confirm() -> void :
	var tv: = trade_value()
	_hud().show_dialog("Arabayı sat", "%s için %d ₺ veriyoruz. Emin misin?%s" % [CarModels.MODELS[Game.car_model]["ad"], tv, "\n(Kredi borcun da bu paradan kapanır.)" if _credit_active() else ""], [
		["Sat", func():
			var gain: = tv
			if _credit_active():
				var debt: int = int(Game.flags["kredi"]["kalan"])
				gain -= debt
				Game.flags.erase("kredi")
			if gain >= 0:
				Game.add_money(gain, "Araba satışı")
			else:
				Game.money = maxi(0, Game.money + gain)
				Game.money_changed.emit(Game.money)
			Game.owns_car = false
			if main._own_car != null and is_instance_valid(main._own_car):
				if main.player.vehicle == main._own_car:
					main.exit_vehicle_forced()
				main.remove_car(main._own_car)
				main._own_car = null
			_hud().show_notify("Araba satıldı.")],
		["Vazgeç", func(): talk()]])

# ------------------------------------------------------------------ kredi
func _credit_active() -> bool:
	return Game.flags.has("kredi") and typeof(Game.flags["kredi"]) == TYPE_DICTIONARY and int(Game.flags["kredi"].get("kalan", 0)) > 0

func _credit_info() -> void :
	var k: Dictionary = Game.flags["kredi"]
	_hud().show_dialog("Kredi", "Kalan borç: %d ₺\nGünlük taksit: %d ₺\nGeciken gün: %d (3 gün geciken aracı banka çeker)" % [k["kalan"], k["gunluk"], k["gecikme"]], [
		["Borcun tamamını kapat (%d ₺)" % int(k["kalan"]), func():
			if Game.spend(int(k["kalan"]), "Kredi kapama"):
				Game.flags.erase("kredi")
				_hud().show_notify("Kredi kapandı. Araba tamamen senin!")],
		["Geri", func(): talk()]])

func on_new_day() -> void :
	if not _credit_active():
		return
	var k: Dictionary = Game.flags["kredi"]
	var pay: = mini(int(k["gunluk"]), int(k["kalan"]))
	if Game.money >= pay:
		Game.money -= pay
		Game.money_changed.emit(Game.money)
		Game.log_money( - pay, "Araç kredisi taksiti")
		k["kalan"] = int(k["kalan"]) - pay
		k["gecikme"] = 0
		if int(k["kalan"]) <= 0:
			Game.flags.erase("kredi")
			_hud().show_notify("Son taksit ödendi. Araba tamamen senin!")
		else:
			_hud().show_notify("Araç taksiti ödendi: %d ₺ (kalan %d ₺)" % [pay, k["kalan"]])
	else:
		k["gecikme"] = int(k["gecikme"]) + 1
		k["kalan"] = int(k["kalan"]) + int(pay * 0.1)
		if int(k["gecikme"]) >= 3:
			Game.flags.erase("kredi")
			Game.owns_car = false
			if main._own_car != null and is_instance_valid(main._own_car):
				if main.player.vehicle == main._own_car:
					main.exit_vehicle_forced()
				main.remove_car(main._own_car)
				main._own_car = null
			_hud().show_dialog("Banka", "Üç gündür taksit ödenmedi. Araç banka tarafından çekildi.", [])
		else:
			_hud().show_notify("Taksit ödenemedi! Gecikme %d/3, borca %%10 ceza eklendi." % k["gecikme"])

# ------------------------------------------------------------------ test sürüşü
func test_drive(id: String) -> void :
	if _test_car != null and is_instance_valid(_test_car):
		_hud().show_notify("Önce test aracını geri getir.")
		return
	if main.player.vehicle != null:
		_hud().show_notify("Önce arabandan in.")
		return
	var P: Dictionary = main.world.points
	var cols: Array = CarModels.MODELS[id]["colors"]
	_test_car = main.spawn_car(P["galeri_test"], - PI * 0.5, "test_drive", cols[0], "Test: " + str(CarModels.MODELS[id]["ad"]), id)
	_test_t = 90.0
	_hud().show_dialog("Test sürüşü", "Araç kapının önünde, anahtar üstünde. 90 saniye sende; süre bitince araç galeriye döner. Çizik olursa bizden!", [])

func _process(delta: float) -> void :
	if _test_car == null:
		return
	if not is_instance_valid(_test_car):
		_test_car = null
		return
	_test_t -= delta
	if int(_test_t) % 15 == 0 and int(_test_t) != int(_test_t + delta) and _test_t > 1.0:
		_hud().show_notify("Test sürüşü: %d sn kaldı" % int(_test_t))
	if _test_t <= 0.0:
		if main.player.vehicle == _test_car:
			main.exit_vehicle_forced()
		var P: Dictionary = main.world.points
		main.remove_car(_test_car)
		_test_car = null
		if main.player.global_position.distance_to(P["galeri"]) > 40.0:
			main.player.teleport(P["galeri"] + Vector3(0, 0.3, 0))
		_hud().show_dialog("Satış Danışmanı Burak", "Nasıldı abi? Beğendiysen sözleşmeyi hemen hazırlayalım.", [["Kataloğa dön", func(): _classes()], ["Kapat", Callable()]])
