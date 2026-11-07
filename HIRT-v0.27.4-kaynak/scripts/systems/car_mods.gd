class_name CarMods
extends Node
## v0.26: Tuncay Modifiye — oyuncunun arabasına yazı, şerit, spoyler, cam filmi, neon, krom rengi, plaka, boya.
## Ayarlar Game.flags["car_mods"] içinde saklanır (renkler html metni); araba her doğduğunda apply() ile giydirilir.

var main: Node
var _input_layer: CanvasLayer

const FONT_COLORS := [["Beyaz", "ffffff"], ["Siyah", "111111"], ["Altın", "e0b030"], ["Kırmızı", "d01818"], ["Neon mavi", "30c8ff"], ["Neon pembe", "ff3cb4"], ["Limon", "b4ff20"]]
const PAINTS := [["Siyah", "0a0a0b", 0.0], ["Beyaz inci", "ececea", 0.2], ["Ferrari kırmızısı", "b00808", 0.0], ["Gece mavisi", "0d1a40", 0.3], ["Gümüş", "9ea2a8", 0.6],
	["Mat siyah", "151515", -1.0], ["Mat yeşil", "2d3d22", -1.0], ["Kandy mor", "52106a", 0.5], ["Limon yeşili", "8ccc0d", 0.0], ["Turuncu", "f07208", 0.0],
	["Bronz", "7a4a1e", 0.7], ["Nardo grisi", "6f7175", -0.5]]
const PRESET_TEXTS := ["HIRT", "MAHALLENİN DELİKANLISI", "ÇAY OCAĞI", "RACON", "34 HIRT 34", "YOLUN AÇIK OLSUN"]

func setup(m: Node) -> void :
	main = m
	var P: Dictionary = main.world.points
	if P.has("modifiye_usta"):
		Interactable.create(main, P["modifiye_usta"] + Vector3(0, 1.0, 0), 1.8, "Modifiyeci Tuncay ile konuş", "modifiye")
	if P.has("modifiye"):
		Interactable.create(main, P["modifiye"] + Vector3(0, 1.0, 0), 2.5, "Modifiye atölyesi", "modifiye")

static func mods() -> Dictionary:
	if not Game.flags.has("car_mods") or typeof(Game.flags["car_mods"]) != TYPE_DICTIONARY:
		Game.flags["car_mods"] = {}
	return Game.flags["car_mods"]

# ------------------------------------------------------------------ arabaya uygula
static func apply(car: Car) -> void :
	if car == null or not is_instance_valid(car):
		return
	var old: = car.get_node_or_null("Modifiye")
	if old:
		old.free()
	var m: = mods()
	var root: = Node3D.new()
	root.name = "Modifiye"
	car.add_child(root)
	var d: Dictionary = CarModels.def(car.model_id)
	var W: float = d["W"]
	var L: float = d["L"]
	var belt: Array = d["belt"]
	var cab: Array = d["cabin"]
	var roof: float = float(cab[4])
	# boya (mat / metalik)
	if m.has("paint"):
		car.recolor(Color.html(str(m["paint"])))
		var fin: = float(m.get("finish", 0.0))
		var pm: StandardMaterial3D = car.get("_paint_mat")
		if pm:
			pm.metallic = clampf(fin, 0.0, 1.0) if fin >= 0.0 else 0.0
			pm.roughness = 0.75 if fin < 0.0 else clampf(0.35 - fin * 0.25, 0.08, 0.4)
		Game.car_color = Color.html(str(m["paint"]))
	# yan kapı yazısı
	var side_text: = str(m.get("text", ""))
	if side_text != "":
		for sx in [-1.0, 1.0]:
			var lb: = Label3D.new()
			lb.text = side_text
			lb.font_size = 64
			lb.pixel_size = clampf(0.012 * 10.0 / maxf(6.0, side_text.length()), 0.004, 0.012)
			lb.modulate = Color.html(str(m.get("text_col", "ffffff")))
			lb.outline_size = 6
			lb.outline_modulate = Color(0, 0, 0, 0.6)
			lb.position = Vector3(sx * (W * 0.5 + 0.02), float(belt[2][1]) - 0.28, 0.15)
			lb.rotation.y = sx * PI * 0.5
			lb.double_sided = false
			root.add_child(lb)
	# ön cam bandı
	var band: = str(m.get("band", ""))
	if band != "":
		var bz: float = - L * 0.5 + float(cab[1]) * L + 0.12
		var bb: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(W * 0.62, 0.16, 0.02)
		bb.mesh = bm
		bb.material_override = Tex.color_mat(Color(0.03, 0.03, 0.04), 0.4)
		bb.position = Vector3(0, roof - 0.13, bz)
		bb.rotation.x = -0.55
		root.add_child(bb)
		var bl: = Label3D.new()
		bl.text = band
		bl.font_size = 48
		bl.pixel_size = clampf(0.0055 * 12.0 / maxf(8.0, band.length()), 0.0025, 0.0055)
		bl.modulate = Color.html(str(m.get("band_col", "ffffff")))
		bl.outline_size = 0
		bl.position = Vector3(0, roof - 0.13, bz - 0.015)
		bl.rotation = Vector3(0.55, PI, 0)
		root.add_child(bl)
	# yarış şeritleri (kaput + tavan + bagaj)
	if m.has("stripe"):
		var sc: = Tex.color_mat(Color.html(str(m["stripe"])), 0.35)
		for sx in [-0.16, 0.16]:
			var hood_z0: float = - L * 0.5 + 0.15
			var hood_z1: float = - L * 0.5 + float(cab[0]) * L
			_strip(root, Vector3(0.18, 0.012, hood_z1 - hood_z0), Vector3(sx, float(belt[1][1]) + 0.02, (hood_z0 + hood_z1) * 0.5), sc, -0.06)
			var rz0: float = - L * 0.5 + float(cab[1]) * L
			var rz1: float = - L * 0.5 + float(cab[2]) * L
			_strip(root, Vector3(0.18, 0.012, rz1 - rz0), Vector3(sx, roof + 0.006, (rz0 + rz1) * 0.5), sc, 0.0)
			var tz0: float = - L * 0.5 + float(cab[3]) * L
			_strip(root, Vector3(0.18, 0.012, L * 0.5 - 0.1 - tz0), Vector3(sx, float(belt[4][1]) + 0.02, (tz0 + L * 0.5 - 0.1) * 0.5), sc, 0.0)
	# spoyler
	if bool(m.get("spoiler", false)):
		var spc: = Tex.color_mat(Color.html(str(m.get("spoiler_col", "111111"))), 0.4)
		var sy: float = float(belt[5][1]) + 0.22
		var szp: float = L * 0.5 - 0.28
		_strip(root, Vector3(W * 0.82, 0.04, 0.32), Vector3(0, sy, szp), spc, 0.08)
		for sx in [-1.0, 1.0]:
			_strip(root, Vector3(0.05, 0.22, 0.08), Vector3(sx * W * 0.3, sy - 0.11, szp), spc, 0.0)
			_strip(root, Vector3(0.03, 0.14, 0.34), Vector3(sx * W * 0.41, sy + 0.02, szp), spc, 0.0)
	# cam filmi
	var tint: = float(m.get("tint", 0.0))
	var body: MeshInstance3D = car.get("_body_mi")
	if body != null:
		if tint > 0.0:
			var gm: = Tex.color_mat(Color(0.02, 0.02, 0.03, clampf(0.45 + tint * 0.5, 0.0, 0.97)), 0.05, 0.5)
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			body.set_surface_override_material(1, gm)
		else:
			body.set_surface_override_material(1, null)
		if m.has("chrome"):
			body.set_surface_override_material(4, Tex.color_mat(Color.html(str(m["chrome"])), 0.15, 0.95))
		else:
			body.set_surface_override_material(4, null)
		# plaka
		if str(m.get("plate", "")) != "":
			for c in body.get_children():
				if c is Label3D and absf((c as Label3D).pixel_size - 0.0032) < 0.0001:
					(c as Label3D).text = str(m["plate"])
	# neon
	if m.has("neon"):
		var nc: = Color.html(str(m["neon"]))
		var strip: = MeshInstance3D.new()
		var pm2: = BoxMesh.new()
		pm2.size = Vector3(W * 0.85, 0.02, L * 0.8)
		strip.mesh = pm2
		strip.material_override = Tex.emissive_mat(nc, 1.6)
		strip.position = Vector3(0, 0.06, 0)
		root.add_child(strip)
		var ol: = OmniLight3D.new()
		ol.light_color = nc
		ol.light_energy = 2.2
		ol.omni_range = 3.2
		ol.position = Vector3(0, 0.15, 0)
		ol.shadow_enabled = false
		root.add_child(ol)

static func _strip(parent: Node3D, size: Vector3, pos: Vector3, m: Material, rx: float) -> void :
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	mi.position = pos
	mi.rotation.x = rx
	parent.add_child(mi)

func _reapply() -> void :
	var c = main.get("_own_car")
	if c != null and is_instance_valid(c):
		apply(c)

# ------------------------------------------------------------------ menüler
func talk() -> void :
	if not Game.owns_car:
		main.hud.show_dialog("Modifiyeci Tuncay", "Araban yok ki abi! Önce yandaki Şahin Motors'tan bir araba al, sonra gel; seninkini mahallenin en yakışıklısı yaparız.", [])
		return
	var m: = mods()
	var d: Dictionary = CarModels.def(Game.car_model)
	var summary: PackedStringArray = []
	if m.has("text"): summary.append("Yazı: " + str(m["text"]))
	if m.has("band"): summary.append("Cam bandı: " + str(m["band"]))
	if m.has("stripe"): summary.append("Şerit")
	if bool(m.get("spoiler", false)): summary.append("Spoyler")
	if float(m.get("tint", 0.0)) > 0.0: summary.append("Cam filmi %%%d" % int(float(m["tint"]) * 100))
	if m.has("neon"): summary.append("Neon")
	if m.has("plate"): summary.append("Plaka: " + str(m["plate"]))
	main.hud.show_dialog("Modifiyeci Tuncay", "%s mı? Güzel makine. Ne yapalım?%s" % [d["ad"], ("\nŞu an: " + ", ".join(summary)) if not summary.is_empty() else ""], [
		["Yan kapı yazısı (sticker) — 120 ₺", func(): _text_menu("text", "Yan kapı yazısı", 120)],
		["Ön cam bandı yazısı — 80 ₺", func(): _text_menu("band", "Ön cam bandı", 80)],
		["Boya (mat / metalik / kandy) — 250 ₺", func(): _paint_menu()],
		["Yarış şeridi — 150 ₺", func(): _color_pick("stripe", "Şerit rengi", 150)],
		["Spoyler — 300 ₺", func(): _spoiler_menu()],
		["Cam filmi", func(): _tint_menu()],
		["Neon (alt ışık) — 220 ₺", func(): _color_pick("neon", "Neon rengi", 220)],
		["Krom detay rengi — 140 ₺", func(): _chrome_menu()],
		["Özel plaka — 400 ₺", func(): _ask_text("Plaka yazısı (en çok 10 karakter)", 10, func(t): _buy_set({"plate": t.to_upper()}, 400))],
		["Modifiyeleri sök (ücretsiz)", func(): _clear_menu()],
		["Kapat", Callable()]])

func _buy_set(changes: Dictionary, price: int) -> void :
	if not Game.spend(price, "Modifiye"):
		return
	var m: = mods()
	for k in changes:
		m[k] = changes[k]
	_reapply()
	Sfx.play("cash", -8.0)
	main.hud.show_notify("Tuncay işini bitirdi. Araban hazır!")
	talk()

func _text_menu(key: String, title: String, price: int) -> void :
	var ch: Array = []
	for t in PRESET_TEXTS:
		var tt: String = t
		ch.append(["\"%s\"" % tt, func(): _font_color(key, tt, price)])
	ch.append(["Kendi yazını yaz...", func(): _ask_text(title + " (en çok 22 karakter)", 22, func(t): _font_color(key, t, price))])
	if mods().has(key):
		ch.append(["Yazıyı kaldır (ücretsiz)", func():
			mods().erase(key)
			mods().erase(key + "_col")
			_reapply()
			talk()])
	ch.append(["Geri", func(): talk()])
	main.hud.show_dialog(title, "Hangi yazı olsun?", ch)

func _font_color(key: String, text: String, price: int) -> void :
	var ch: Array = []
	for fc in FONT_COLORS:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({key: text, key + "_col": hex}, price)])
	ch.append(["Geri", func(): _text_menu(key, "Yazı", price)])
	main.hud.show_dialog("Yazı rengi", "\"%s\" hangi renkte olsun?" % text, ch)

func _paint_menu() -> void :
	var ch: Array = []
	for p in PAINTS:
		var hex: String = p[1]
		var fin: float = p[2]
		ch.append(["%s%s" % [p[0], "  (mat)" if fin < 0.0 else ("  (metalik)" if fin > 0.2 else "")], func(): _buy_set({"paint": hex, "finish": fin}, 250)])
	ch.append(["Geri", func(): talk()])
	main.hud.show_dialog("Boya", "Kabinde fırınlı boya. Mat boya sürtünce iz yapar, söyleyeyim.", ch)

func _color_pick(key: String, title: String, price: int) -> void :
	var ch: Array = []
	for fc in FONT_COLORS:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({key: hex}, price)])
	if mods().has(key):
		ch.append(["Kaldır (ücretsiz)", func():
			mods().erase(key)
			_reapply()
			talk()])
	ch.append(["Geri", func(): talk()])
	main.hud.show_dialog(title, "Renk seç.", ch)

func _spoiler_menu() -> void :
	var ch: Array = []
	for fc in [["Siyah karbon", "111111"], ["Gövde rengi", Game.car_color.to_html(false)], ["Kırmızı", "c01010"], ["Beyaz", "eeeeee"]]:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({"spoiler": true, "spoiler_col": hex}, 300)])
	if bool(mods().get("spoiler", false)):
		ch.append(["Spoyleri sök (ücretsiz)", func():
			mods()["spoiler"] = false
			_reapply()
			talk()])
	ch.append(["Geri", func(): talk()])
	main.hud.show_dialog("Spoyler", "Bagaja kanat takalım; yüksek hızda yol tutuşu artar (görünüş de cabası).", ch)

func _tint_menu() -> void :
	main.hud.show_dialog("Cam filmi", "Ne kadar koyu? (Polis çok koyusunu sever, haberin olsun.)", [
		["%35 açık film — 100 ₺", func(): _buy_set({"tint": 0.35}, 100)],
		["%60 orta film — 150 ₺", func(): _buy_set({"tint": 0.6}, 150)],
		["%90 limuzin siyahı — 200 ₺", func(): _buy_set({"tint": 0.9}, 200)],
		["Filmi sök (ücretsiz)", func(): _buy_set({"tint": 0.0}, 0)],
		["Geri", func(): talk()]])

func _chrome_menu() -> void :
	var ch: Array = []
	for fc in [["Siyah krom", "1a1a1c"], ["Altın", "c8a030"], ["Gül altın", "c08070"], ["Parlak krom", "d8dadd"]]:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({"chrome": hex}, 140)])
	ch.append(["Geri", func(): talk()])
	main.hud.show_dialog("Krom detaylar", "Izgara, ayna, kapı kolu çıtaları...", ch)

func _clear_menu() -> void :
	main.hud.show_dialog("Modifiyeleri sök", "Bütün yazı, şerit, spoyler, film, neon ve plakayı söküyorum. Boya kalır. Emin misin?", [
		["Evet, sök", func():
			var m: = mods()
			for k in ["text", "text_col", "band", "band_col", "stripe", "spoiler", "spoiler_col", "tint", "neon", "chrome", "plate"]:
				m.erase(k)
			_reapply()
			talk()],
		["Vazgeç", func(): talk()]])

# ------------------------------------------------------------------ metin girişi
func _ask_text(title: String, max_len: int, done: Callable) -> void :
	if _input_layer and is_instance_valid(_input_layer):
		_input_layer.queue_free()
	_input_layer = CanvasLayer.new()
	_input_layer.layer = 8
	add_child(_input_layer)
	var panel: = PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -260
	panel.offset_right = 260
	panel.offset_top = -90
	panel.offset_bottom = 90
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.07, 0.09, 0.95)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(16)
	sb.border_color = Color(0.3, 0.8, 1.0)
	sb.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", sb)
	_input_layer.add_child(panel)
	var v: = VBoxContainer.new()
	panel.add_child(v)
	var l: = Label.new()
	l.text = title
	l.add_theme_font_size_override("font_size", 20)
	v.add_child(l)
	var le: = LineEdit.new()
	le.max_length = max_len
	le.custom_minimum_size = Vector2(480, 44)
	le.add_theme_font_size_override("font_size", 22)
	v.add_child(le)
	var h: = HBoxContainer.new()
	v.add_child(h)
	var ok: = Button.new()
	ok.text = "Tamam"
	ok.custom_minimum_size = Vector2(160, 40)
	h.add_child(ok)
	var cancel: = Button.new()
	cancel.text = "Vazgeç"
	cancel.custom_minimum_size = Vector2(160, 40)
	h.add_child(cancel)
	var finish: = func(t: String):
		var txt: = t.strip_edges()
		if is_instance_valid(_input_layer):
			_input_layer.queue_free()
		_input_layer = null
		if txt != "":
			done.call(txt)
		else:
			talk()
	ok.pressed.connect( func(): finish.call(le.text))
	le.text_submitted.connect( func(t): finish.call(t))
	cancel.pressed.connect( func():
		if is_instance_valid(_input_layer):
			_input_layer.queue_free()
		_input_layer = null
		talk())
	le.call_deferred("grab_focus")

func input_open() -> bool:
	return _input_layer != null and is_instance_valid(_input_layer)
