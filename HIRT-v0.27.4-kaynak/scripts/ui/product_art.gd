extends RefCounted
class_name ProductArt
## v0.59.0: mağaza ürünlerinin fotoğrafları (assets/products, 640x320) ve liste ikonları (assets/product_icons, 128).
## Mağazalarda ürüne tıklayınca fotoğraflı ürün sayfası açılır; oradan satın alınır.

static var _ic: Dictionary = {}
static var _ph: Dictionary = {}

static func icon(id: String) -> Texture2D:
	if not _ic.has(id):
		var p: = "res://assets/product_icons/%s.png" % id
		var t: Texture2D = load(p) if ResourceLoader.exists(p) else null
		if t == null:
			var p2: = "res://assets/icons/%s.png" % id
			t = load(p2) if ResourceLoader.exists(p2) else null
		_ic[id] = t
	return _ic[id]

static func photo(id: String) -> Texture2D:
	if not _ph.has(id):
		var p: = "res://assets/products/%s.png" % id
		_ph[id] = load(p) if ResourceLoader.exists(p) else null
	return _ph[id]

## Liste satırı: "Ad — fiyat ₺" + ikon; seçilince ürün sayfası
static func line(hud: Node, title: String, art: String, name: String, price: int, desc: String, buy: Callable, back: Callable) -> Array:
	return ["%s — %d ₺" % [TranslationServer.translate(name), price], func(): page(hud, title, art, name, price, desc, buy, back), icon(art)]

## Ürün sayfası: büyük fotoğraf, ad, fiyat, açıklama; "Satın al" ve "Geri"
static func page(hud: Node, title: String, art: String, name: String, price: int, desc: String, buy: Callable, back: Callable) -> void:
	var have: = ""
	if Game.ITEMS.has(art) and int(Game.inventory.get(art, 0)) > 0:
		have = "   ·   " + TranslationServer.translate("Çantanda: %d") % int(Game.inventory.get(art, 0))
	var txt: = "%s\n%d ₺%s" % [TranslationServer.translate(name), price, have]
	if desc != "":
		txt += "\n" + TranslationServer.translate(desc)
	hud.show_product_dialog(title, txt, photo(art), [
		[TranslationServer.translate("Satın al — %d ₺") % price, buy],
		["Geri", back],
		["Kapat", Callable()]])

## Game.ITEMS ürünü için satır (fiyat çarpanı ve satın alma sonrası dönüş)
static func item_line(hud: Node, title: String, id: String, back: Callable, mult: float = 1.0, after: Callable = Callable()) -> Array:
	var it: Dictionary = Game.ITEMS[id]
	var price: = maxi(1, int(round(float(it["fiyat"]) * mult)))
	var buy: = func():
		if Game.buy_item(id, mult):
			hud.show_notify(TranslationServer.translate("%s alındı.") % TranslationServer.translate(str(it["ad"])))
		if after.is_valid():
			after.call()
		elif back.is_valid():
			back.call()
	return line(hud, title, id, str(it["ad"]), price, str(it.get("aciklama", "")), buy, back)
