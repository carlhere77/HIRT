class_name CarMods
extends Node
## v0.26: Tuncay Modifiye — oyuncunun arabasına yazı, şerit, spoyler, cam filmi, neon, krom rengi, plaka, boya.
## v0.53.0: kaplama/desen, body kit, jant/kaliper, iç tasarım ve performans (motor, turbo, egzoz, şanzıman, fren, süspansiyon, lastik).
## Ayarlar Game.flags["car_mods"] içinde saklanır (renkler html metni); araba her doğduğunda apply() ile giydirilir.

var main: Node
var _input_layer: CanvasLayer

const FONT_COLORS := [["Beyaz", "ffffff"], ["Siyah", "111111"], ["Altın", "e0b030"], ["Kırmızı", "d01818"], ["Neon mavi", "30c8ff"], ["Neon pembe", "ff3cb4"], ["Limon", "b4ff20"]]
const PAINTS := [["Siyah", "0a0a0b", 0.0], ["Beyaz inci", "ececea", 0.2], ["Yarış kırmızısı", "b00808", 0.0], ["Gece mavisi", "0d1a40", 0.3], ["Gümüş", "9ea2a8", 0.6],
	["Mat siyah", "151515", -1.0], ["Mat yeşil", "2d3d22", -1.0], ["Kandy mor", "52106a", 0.5], ["Limon yeşili", "8ccc0d", 0.0], ["Turuncu", "f07208", 0.0],
	["Bronz", "7a4a1e", 0.7], ["Nardo grisi", "6f7175", -0.5]]
const PRESET_TEXTS := ["HIRT", "MAHALLENİN DELİKANLISI", "ÇAY OCAĞI", "RACON", "34 HIRT 34", "YOLUN AÇIK OLSUN"]

func setup(m: Node) -> void :
	main = m
	var P: Dictionary = main.world.points
	# v0.58.1: kapıdaki boş etkileşim kalktı; menü, atölyedeki Tuncay'ın yanına gidip E'ye basınca açılır
	# (Tuncay main._spawn_extra_people içinde "tuncay_usta" olarak doğar)

static func mods() -> Dictionary:
	if not Game.flags.has("car_mods") or typeof(Game.flags["car_mods"]) != TYPE_DICTIONARY:
		Game.flags["car_mods"] = {}
	return Game.flags["car_mods"]

# ------------------------------------------------------------------ arabaya uygula
static func apply(car: Car) -> void :
	if car == null or not is_instance_valid(car):
		return
	var host: Node3D = CarSeats._host(car)
	for holder in [car, host]:
		var old: = (holder as Node).get_node_or_null("Modifiye")
		if old:
			old.free()
	var m: = mods()
	var root: = Node3D.new()
	root.name = "Modifiye"
	host.add_child(root)   # v0.53.0: gövdeye bağlı (eskiden gövdenin 23 cm altında kalıyordu)
	var d: Dictionary = CarModels.def(car.model_id)
	var W: float = d["W"]
	var L: float = d["L"]
	var belt: Array = d["belt"]
	var cab: Array = d["cabin"]
	var roof: float = float(cab[4])
	var pm: StandardMaterial3D = car.get("_paint_mat")
	# boya (mat / metalik)
	if m.has("paint"):
		car.recolor(Color.html(str(m["paint"])))
		var fin: = float(m.get("finish", 0.0))
		if pm:
			pm.metallic = clampf(fin, 0.0, 1.0) if fin >= 0.0 else 0.0
			pm.roughness = 0.75 if fin < 0.0 else clampf(0.35 - fin * 0.25, 0.08, 0.4)
		Game.car_color = Color.html(str(m["paint"]))
	# v0.53.0: kaplama ve desen
	if pm:
		var wrap: = str(m.get("wrap", ""))
		if wrap == "krom":
			CarWraps.apply_to(pm, "", Color.WHITE, Color.WHITE)
			pm.albedo_color = Color.html(str(m.get("wrap_col", "d8dadd")))
			pm.metallic = 1.0
			pm.roughness = 0.06
		elif wrap != "":
			CarWraps.apply_to(pm, wrap, car.body_color, Color.html(str(m.get("wrap_col", "111111"))))
		else:
			CarWraps.apply_to(pm, "", Color.WHITE, Color.WHITE)
			pm.albedo_color = car.body_color
	# yan kapı yazısı
	var side_text: = str(m.get("text", ""))
	if side_text != "":
		for sx in [-1.0, 1.0]:
			var lb: = Label3D.new()
			lb.text = side_text
			lb.font_size = 64
			# v0.79.0: orta boy (harf ~12 cm), kapının ortasına; uzun yazı kapı boyuna sığacak kadar küçülür
			var door_len: = (float(cab[2]) - float(cab[1])) * L * 0.85
			var px2: = 0.12 / 64.0
			var est2: = float(side_text.length()) * 64.0 * 0.62 * px2
			if est2 > door_len:
				px2 *= door_len / est2
			lb.pixel_size = px2
			lb.modulate = Color.html(str(m.get("text_col", "ffffff")))
			lb.outline_size = 6
			lb.outline_modulate = Color(0, 0, 0, 0.6)
			var zc: = - L * 0.5 + (float(cab[1]) + float(cab[2])) * 0.5 * L
			var tcab: = (float(cab[1]) + float(cab[2])) * 0.5
			var stc: Array = CarModels._station(d, tcab)
			lb.position = Vector3(sx * (float(stc[0]) + 0.015), CarModels._interp(d["belt"], tcab) - 0.24, zc)
			lb.rotation.y = sx * PI * 0.5
			lb.double_sided = false
			root.add_child(lb)
	# v0.79.0: ön cam yazısı — camın eğimine oturan, camın üst kısmında ortalanmış koyu bant ve üstünde orta boy yazı
	var band: = str(m.get("band", ""))
	if band != "":
		_glass_text(root, d, band, Color.html(str(m.get("band_col", "ffffff"))), false)
	var rear_t: = str(m.get("rear", ""))
	if rear_t != "":
		_glass_text(root, d, rear_t, Color.html(str(m.get("rear_col", "ffffff"))), true)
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
	# v0.53.0: dış parçalar (body kit, spoyler, kaput, intercooler, egzoz) ve iç tasarım modülleri
	CarParts.build_exterior(root, car.model_id, m, pm if pm else Tex.color_mat(car.body_color))
	CarParts.build_interior(root, car.model_id, m)
	CarParts.apply_wheels(car, m)
	CarParts.apply_perf(car, m)
	# cam filmi, krom, iç döşeme, plaka
	var tint: = float(m.get("tint", 0.0))
	var body: MeshInstance3D = car.get("_body_mi")
	if body != null and body.mesh != null:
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
		body.set_surface_override_material(5, CarModels.interior_mat(str(m["i_trim"])) if m.has("i_trim") else null)
		# v0.79.0: özel plaka — plaka etiketleri işaretinden bulunur; plaka sökülünce fabrika plakası geri gelir
		for c in body.get_children():
			if c is Label3D and c.has_meta("plaka"):
				(c as Label3D).text = str(m["plate"]) if str(m.get("plate", "")) != "" else str(c.get_meta("plaka"))
		# v0.79.0: kova koltuk takılıysa fabrika ön koltukları gövdeden çıkar (iç içe geçmesin)
		var want_mesh: ArrayMesh = CarModels.body_mesh_noseats(car.model_id) if str(m.get("i_seat", "")) != "" else CarModels.body_mesh(car.model_id)
		if body.mesh != want_mesh and not car.has_meta("cine_doors") and not CarModels.def(car.model_id).has("glb"):
			body.mesh = want_mesh
	# v0.79.0: spor direksiyon — fabrika simidinin örgüsü değişir, direksiyonla birlikte döner
	var swm: MeshInstance3D = car.get("_steer_wheel")
	if swm != null and is_instance_valid(swm):
		var sport: ArrayMesh = ShopInteriors.glb_mesh("res://assets/models/modifiye/spor_direksiyon.glb") if bool(m.get("i_wheel", false)) else null
		swm.mesh = sport if sport != null else CarCockpit.wheel_mesh()
	# neon
	if m.has("neon"):
		var nc: = Color.html(str(m["neon"]))
		var strip: = MeshInstance3D.new()
		var pm2: = BoxMesh.new()
		pm2.size = Vector3(W * 0.85, 0.02, L * 0.8)
		strip.mesh = pm2
		strip.material_override = Tex.emissive_mat(nc, 1.6)
		strip.position = Vector3(0, float(d["gc"]) * 0.5, 0)
		root.add_child(strip)
		var ol: = OmniLight3D.new()
		ol.light_color = nc
		ol.light_energy = 2.2
		ol.omni_range = 3.2
		ol.position = Vector3(0, 0.15, 0)
		ol.shadow_enabled = false
		root.add_child(ol)

## v0.79.0: cam yazısı — ön camın (ya da arka camın) eğimine paralel, camın üst kısmında ortalanmış koyu bant ve üstünde
## orta boy yazı. Cam düzlemi: alt kenar kaput/bagaj bitişinde bel yüksekliğinde, üst kenar tavanın başladığı/bittiği yerde.
static func _glass_text(root: Node3D, d: Dictionary, text: String, col: Color, rear: bool) -> void:
	var L: float = d["L"]
	var W: float = d["W"]
	var cab: Array = d["cabin"]
	var tb: float = cab[3] if rear else cab[0]     # bel tarafı
	var tt: float = cab[2] if rear else cab[1]     # tavan tarafı
	var B: = Vector3(0, CarModels._belt_y(d, tb), - L * 0.5 + tb * L)
	var T: = Vector3(0, float(cab[4]), - L * 0.5 + tt * L)
	var up: = (T - B).normalized()
	var n: = Vector3(0, up.z, - up.y)
	if rear:
		n = - n
	var x: = up.cross(n).normalized()
	var basis: = Basis(x, up, n)
	var glen: = (T - B).length()
	var s_mid: = 0.78
	var bh: = clampf(glen * 0.26, 0.13, 0.22)
	var c: = B + up * glen * s_mid + n * 0.01
	var half_bottom: = W * 0.5 * 0.9
	var half_top: = W * 0.5 * float(cab[5]) * 0.92
	var bw: = 2.0 * lerpf(half_bottom, half_top, s_mid) - 0.26
	var bb: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(bw, bh, 0.003)
	bb.mesh = bm
	var bmat: = StandardMaterial3D.new()
	bmat.albedo_color = Color(0.015, 0.015, 0.02, 0.88)
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bb.material_override = bmat
	bb.transform = Transform3D(basis, c)
	root.add_child(bb)
	var lb: = Label3D.new()
	lb.text = text
	lb.font_size = 96
	lb.outline_size = 0
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# orta boy: harf yüksekliği bandın %60'ı; uzun yazı bandın %90'ına sığacak kadar küçülür
	var px: = bh * 0.6 / 96.0
	var est_w: = float(text.length()) * 96.0 * 0.62 * px
	if est_w > bw * 0.9:
		px *= bw * 0.9 / est_w
	lb.pixel_size = px
	lb.modulate = col
	lb.double_sided = false
	lb.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	lb.transform = Transform3D(basis, c + n * 0.004)
	root.add_child(lb)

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
	var d: Dictionary = CarModels.def(Game.car_model)
	var s: = CarParts.stats(Game.car_model, mods())
	var info: = tr("%s mı? Güzel makine. Ne yapalım?") % d["ad"] + "\n" + tr("Azami hız: %d km/sa · Hızlanma: %.1f · Fren: %.1f") % [int(s["vmax"] * 3.6), s["accel"], s["brake"]]
	main.hud.show_dialog("Modifiyeci Tuncay", info, [
		["Kaplama ve desen", func(): _wrap_menu(), ShopIcons.glyph("kaplama")],
		["Boya (mat / metalik / kandy) — 250 ₺", func(): _paint_menu(), ShopIcons.glyph("boya")],
		["Dış parçalar (body kit, spoyler, kaput)", func(): _exterior_menu(), ShopIcons.car_part("gt")],
		["Jant ve kaliper", func(): _rim_menu(), ShopIcons.rim("sport5", "", "c41010")],
		["İç tasarım (koltuk, döşeme, direksiyon...)", func(): _interior_menu(), ShopIcons.seat("b01010")],
		["Performans (motor, turbo, fren...)", func(): _perf_menu(), ShopIcons.glyph("turbo")],
		["Yazı, şerit, cam filmi, neon, plaka", func(): _style_menu(), ShopIcons.glyph("yazi")],
		["Görünüş modifiyelerini sök (ücretsiz)", func(): _clear_menu(), ShopIcons.glyph("sok")],
		["Kapat", Callable()]])

func _style_menu() -> void:
	var m: = mods()
	var summary: PackedStringArray = []
	if m.has("text"): summary.append(tr("Yazı") + ": " + str(m["text"]))
	if m.has("band"): summary.append(tr("Ön cam") + ": " + str(m["band"]))
	if m.has("rear"): summary.append(tr("Arka cam") + ": " + str(m["rear"]))
	if m.has("stripe"): summary.append(tr("Şerit"))
	if float(m.get("tint", 0.0)) > 0.0: summary.append(tr("Cam filmi") + " %%%d" % int(float(m["tint"]) * 100))
	if m.has("neon"): summary.append(tr("Neon"))
	if m.has("plate"): summary.append(tr("Plaka") + ": " + str(m["plate"]))
	main.hud.show_dialog("Modifiyeci Tuncay", tr("Yazılar ve ince işler.") + (("\n" + tr("Şu an") + ": " + ", ".join(summary)) if not summary.is_empty() else ""), [
		["Yan kapı yazısı (sticker) — 120 ₺", func(): _text_menu("text", "Yan kapı yazısı", 120), ShopIcons.glyph("yazi")],
		["Ön cam yazısı (camın üstünde, ortalı) — 80 ₺", func(): _text_menu("band", "Ön cam yazısı", 80), ShopIcons.glyph("film")],
		["Arka cam yazısı (camın üstünde, ortalı) — 80 ₺", func(): _text_menu("rear", "Arka cam yazısı", 80), ShopIcons.glyph("film")],
		["Yarış şeridi — 150 ₺", func(): _color_pick("stripe", "Şerit rengi", 150), ShopIcons.glyph("kaplama")],
		["Cam filmi", func(): _tint_menu(), ShopIcons.glyph("film")],
		["Neon (alt ışık) — 220 ₺", func(): _color_pick("neon", "Neon rengi", 220), ShopIcons.glyph("neon")],
		["Krom detay rengi — 140 ₺", func(): _chrome_menu(), ShopIcons.glyph("krom")],
		["Özel plaka — 400 ₺", func(): _ask_text("Plaka yazısı (en çok 10 karakter)", 10, func(t): _buy_set({"plate": t.to_upper()}, 400)), ShopIcons.glyph("plaka")],
		["Geri", func(): talk()]])

func _buy_set(changes: Dictionary, price: int, back: Callable = Callable()) -> void :
	if price > 0 and not Game.spend(price, "Modifiye"):
		main.hud.show_dialog("Modifiyeci Tuncay", tr("Abi bu iş %d ₺, cebinde o kadar yok. Para bulunca gel.") % price, [["Tamam", func(): talk()]])
		return
	var m: = mods()
	for k in changes:
		if changes[k] == null:
			m.erase(k)
		else:
			m[k] = changes[k]
	_reapply()
	if price > 0:
		Sfx.play("cash", -8.0)
	main.hud.show_notify("Tuncay işini bitirdi. Araban hazır!")
	if back.is_valid():
		back.call()
	else:
		talk()

# ---- kaplama
func _wrap_menu(page: int = 0) -> void:
	var ch: Array = []
	var per: = 9
	var kinds: Array = CarWraps.KINDS.slice(page * per, (page + 1) * per)
	for k in kinds:
		var kid: String = k[0]
		ch.append([tr(k[1]) + " — 450 ₺", func(): _wrap_color(kid), ShopIcons.wrap(kid, Game.car_color, "e8c010")])
	if (page + 1) * per < CarWraps.KINDS.size():
		ch.append(["Diğer desenler →", func(): _wrap_menu(page + 1), ShopIcons.glyph("kaplama")])
	elif page > 0:
		ch.append(["← İlk desenler", func(): _wrap_menu(0), ShopIcons.glyph("kaplama")])
	ch.append(["Krom kaplama — 1200 ₺", func(): _wrap_chrome(), ShopIcons.glyph("krom")])
	if mods().has("wrap"):
		ch.append(["Kaplamayı sök (ücretsiz)", func(): _buy_set({"wrap": null, "wrap_col": null}, 0, func(): _wrap_menu())])
	ch.append(["Geri", func(): talk()])
	main.hud.show_dialog("Kaplama ve desen (%d/%d)" % [page + 1, int(ceil(CarWraps.KINDS.size() / 9.0))], tr("Desen, boyanın rengi ile seçtiğin ikinci rengin karışımı olur. Folyo kaplama — istersen sökeriz, boya altında sağlam kalır."), ch)

func _wrap_color(kid: String) -> void:
	var ch: Array = []
	for fc in [["Siyah", "111111"], ["Beyaz", "eeeeee"], ["Kırmızı", "c01010"], ["Turuncu", "f07208"], ["Sarı", "e8c010"], ["Neon yeşil", "60e020"], ["Haki", "4a5a2a"], ["Kum", "c8b080"], ["Mavi", "1840b0"], ["Mor", "6a20a0"], ["Gri", "70737a"], ["Altın", "c8a030"], ["Neon pembe", "ff3cb4"], ["Buz mavisi", "40c8ff"]]:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({"wrap": kid, "wrap_col": hex}, 450, func(): _wrap_menu()), ShopIcons.wrap(kid, Game.car_color, hex)])
	ch.append(["Geri", func(): _wrap_menu()])
	main.hud.show_dialog("Kaplama rengi", tr("Desenin ikinci rengi ne olsun? (Birinci renk aracın boyası.)"), ch)

func _wrap_chrome() -> void:
	var ch: Array = []
	for fc in [["Parlak krom", "d8dadd"], ["Altın krom", "d0a030"], ["Gül altın", "c88a78"], ["Mavi krom", "5a80c8"], ["Siyah krom", "26272a"]]:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({"wrap": "krom", "wrap_col": hex}, 1200, func(): _wrap_menu()), ShopIcons.swatch(hex, true)])
	ch.append(["Geri", func(): _wrap_menu()])
	main.hud.show_dialog("Krom kaplama", tr("Ayna gibi parlar, güneşte göz alır."), ch)

# ---- dış parçalar
func _exterior_menu() -> void:
	var m: = mods()
	var ch: Array = []
	for key in CarParts.EXTERIOR:
		var info: Array = CarParts.EXTERIOR[key]
		var k: String = "x_" + key
		var has: = bool(m.get(k, false))
		var nm: String = tr(info[0])
		if has:
			ch.append([nm + " — " + tr("sök"), func(): _buy_set({k: null}, 0, func(): _exterior_menu()), ShopIcons.car_part(key)])
		else:
			var price: int = info[1]
			ch.append([nm + " — %d ₺" % price, func(): _buy_set({k: true}, price, func(): _exterior_menu()), ShopIcons.car_part(key)])
	ch.append(["Spoyler", func(): _spoiler_menu(), ShopIcons.car_part("gt")])
	ch.append(["Kit malzemesi: " + (tr("Karbon") if str(m.get("kit_mat", "carbon")) == "carbon" else tr("Gövde rengi")), func():
		_buy_set({"kit_mat": "body" if str(mods().get("kit_mat", "carbon")) == "carbon" else "carbon"}, 0, func(): _exterior_menu())])
	ch.append(["Geri", func(): talk()])
	main.hud.show_dialog("Dış parçalar", tr("Tampon dudağı, marşpiyel, difüzör, kaput... Hepsi senin arabanın ölçüsüne göre kesilir."), ch)

func _spoiler_menu() -> void :
	var ch: Array = []
	for sp in CarParts.SPOILERS:
		var typ: String = sp[0]
		var price: int = sp[2]
		ch.append([tr(sp[1]) + " — %d ₺" % price, func(): _spoiler_color(typ, price), ShopIcons.car_part(typ)])
	if bool(mods().get("spoiler", false)):
		ch.append(["Spoyleri sök (ücretsiz)", func(): _buy_set({"spoiler": false}, 0, func(): _exterior_menu())])
	ch.append(["Geri", func(): _exterior_menu()])
	main.hud.show_dialog("Spoyler", "Bagaja kanat takalım; yüksek hızda yol tutuşu artar (görünüş de cabası).", ch)

func _spoiler_color(typ: String, price: int) -> void:
	var ch: Array = []
	for fc in [["Karbon", "carbon"], ["Parlak siyah", "111111"], ["Gövde rengi", Game.car_color.to_html(false)], ["Kırmızı", "c01010"], ["Beyaz", "eeeeee"]]:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({"spoiler": true, "spoiler_type": typ, "spoiler_col": hex}, price, func(): _exterior_menu()), ShopIcons.swatch(hex)])
	ch.append(["Geri", func(): _spoiler_menu()])
	main.hud.show_dialog("Spoyler rengi", "Renk seç.", ch)

# ---- jant ve kaliper
func _rim_menu() -> void:
	var ch: Array = []
	for r in CarParts.RIMS:
		var st: String = r[0]
		var price: int = r[2]
		ch.append([tr(r[1]) + " — %d ₺" % price, func(): _buy_set({"rim": st}, price, func(): _rim_menu()), ShopIcons.rim(st)])
	ch.append(["Jant rengi — 180 ₺", func(): _rim_color(), ShopIcons.rim("sport5", "c8a030")])
	ch.append(["Kaliper rengi — 150 ₺", func(): _caliper_color(), ShopIcons.glyph("fren")])
	ch.append(["Geri", func(): talk()])
	main.hud.show_dialog("Jant ve kaliper", tr("Jant tipi, rengi ve fren kaliperinin rengi."), ch)

func _rim_color() -> void:
	var ch: Array = []
	for fc in CarParts.RIM_COLORS:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({"rim_col": hex}, 180, func(): _rim_menu()), ShopIcons.rim(str(mods().get("rim", "sport5")), hex if hex != "" else Game.car_color.to_html(false))])
	ch.append(["Fabrika rengi (ücretsiz)", func(): _buy_set({"rim_col": null}, 0, func(): _rim_menu())])
	ch.append(["Geri", func(): _rim_menu()])
	main.hud.show_dialog("Jant rengi", "Renk seç.", ch)

func _caliper_color() -> void:
	var ch: Array = []
	for fc in CarParts.CALIPER_COLORS:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({"caliper_col": hex}, 150, func(): _rim_menu()), ShopIcons.rim(str(mods().get("rim", "sport5")), str(mods().get("rim_col", "")), hex)])
	ch.append(["Geri", func(): _rim_menu()])
	main.hud.show_dialog("Kaliper rengi", "Renk seç.", ch)

# ---- iç tasarım
func _interior_menu() -> void:
	var m: = mods()
	var ch: Array = [
		["Koltuklar", func(): _seat_menu(), ShopIcons.seat("151515")],
		["Döşeme (deri / kumaş)", func(): _trim_menu(), ShopIcons.swatch("8a5a2a")],
		["Spor direksiyon — 250 ₺" if not bool(m.get("i_wheel", false)) else "Spor direksiyonu sök", func():
			_buy_set({"i_wheel": null if bool(mods().get("i_wheel", false)) else true}, 0 if bool(mods().get("i_wheel", false)) else 250, func(): _interior_menu()), ShopIcons.glyph("direksiyon")],
		["Ambiyans LED — 200 ₺", func(): _led_menu(), ShopIcons.glyph("led")],
		["Dikiz süsü", func(): _charm_menu(), ShopIcons.glyph("nazar")],
		["Koruma kafesi (rollbar) — 600 ₺" if not bool(m.get("i_cage", false)) else "Koruma kafesini sök", func():
			_buy_set({"i_cage": null if bool(mods().get("i_cage", false)) else true}, 0 if bool(mods().get("i_cage", false)) else 600, func(): _interior_menu()), ShopIcons.glyph("kafes")],
		["Geri", func(): talk()]]
	main.hud.show_dialog("İç tasarım", tr("İçerisi de en az dışı kadar önemli abi. Camdan bakan her şeyi görür."), ch)

func _seat_menu() -> void:
	var ch: Array = []
	for sp in CarParts.SEATS:
		var k: String = sp[0]
		var price: int = sp[2]
		ch.append([tr(sp[1]) + " — %d ₺" % price, func(): _buy_set({"i_seat": k}, price, func(): _interior_menu()), ShopIcons.seat({"kova_siyah": "151515", "kova_kirmizi": "b01010", "kova_mavi": "1a50c8"}.get(k, "151515"))])
	if mods().has("i_seat"):
		ch.append(["Fabrika koltuğu (ücretsiz)", func(): _buy_set({"i_seat": null}, 0, func(): _interior_menu())])
	ch.append(["Geri", func(): _interior_menu()])
	main.hud.show_dialog("Koltuklar", tr("Kemerli yarış kovası koltuklar."), ch)

func _trim_menu() -> void:
	var ch: Array = []
	for t in CarParts.TRIMS:
		var k: String = t[0]
		var price: int = t[2]
		ch.append([tr(t[1]) + (" — %d ₺" % price if price > 0 else ""), func(): _buy_set({"i_trim": k if k != "kumas" else null}, price, func(): _interior_menu()), ShopIcons.swatch(CarModels.INTERIOR_TINTS.get(k, Color(0.36, 0.38, 0.46)).to_html(false))])
	ch.append(["Geri", func(): _interior_menu()])
	main.hud.show_dialog("Döşeme", tr("Koltuklar ve kapı içleri."), ch)

func _led_menu() -> void:
	var ch: Array = []
	for fc in [["Buz mavisi", "40c8ff"], ["Mor", "a040ff"], ["Kırmızı", "ff2020"], ["Yeşil", "30ff60"], ["Beyaz", "fff4e0"], ["Pembe", "ff40b0"]]:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({"i_led": hex}, 200, func(): _interior_menu()), ShopIcons.swatch(hex)])
	if mods().has("i_led"):
		ch.append(["LED'i sök (ücretsiz)", func(): _buy_set({"i_led": null}, 0, func(): _interior_menu())])
	ch.append(["Geri", func(): _interior_menu()])
	main.hud.show_dialog("Ambiyans LED", tr("Kapı içlerinde ve ayak altında yumuşak ışık."), ch)

func _charm_menu() -> void:
	var ch: Array = []
	for c in CarParts.CHARMS:
		var k: String = c[0]
		var price: int = c[2]
		ch.append([tr(c[1]) + " — %d ₺" % price, func(): _buy_set({"i_charm": k}, price, func(): _interior_menu()), ShopIcons.glyph(k)])
	if mods().has("i_charm"):
		ch.append(["Süsü çıkar", func(): _buy_set({"i_charm": null}, 0, func(): _interior_menu())])
	ch.append(["Geri", func(): _interior_menu()])
	main.hud.show_dialog("Dikiz süsü", tr("Aynanın oradan sallanan bir şey olmadan araba araba olmaz."), ch)

# ---- performans
func _perf_menu() -> void:
	var m: = mods()
	var s: = CarParts.stats(Game.car_model, m)
	var ch: Array = []
	for key in CarParts.PERF:
		var info: Array = CarParts.PERF[key]
		var lvl: = int(m.get("p_" + key, 0))
		var prices: Array = info[1]
		var names: Array = info[2]
		var label: String = tr(info[0]) + ": "
		if lvl >= prices.size():
			label += tr(names[prices.size() - 1]) + " ✓"
			ch.append([label, func(): _perf_menu(), ShopIcons.glyph(key)])
		else:
			var price: int = prices[lvl]
			var k: String = "p_" + key
			label += (tr(names[lvl - 1]) + " → " if lvl > 0 else "") + tr(names[lvl]) + " — %d ₺" % price
			ch.append([label, func(): _buy_set({k: lvl + 1}, price, func(): _perf_menu()), ShopIcons.glyph(key)])
	ch.append(["Geri", func(): talk()])
	var txt: = tr("Azami hız: %d km/sa · Hızlanma: %.1f · Fren: %.1f") % [int(s["vmax"] * 3.6), s["accel"], s["brake"]] + "\n" + tr("Yol tutuş: %%%d · Direksiyon: %.2f") % [int(s["grip"] * 100.0), s["steer"]]
	main.hud.show_dialog("Performans", txt, ch)

func _paint_menu() -> void :
	var ch: Array = []
	for p in PAINTS:
		var hex: String = p[1]
		var fin: float = p[2]
		ch.append(["%s%s" % [p[0], "  (mat)" if fin < 0.0 else ("  (metalik)" if fin > 0.2 else "")], func(): _buy_set({"paint": hex, "finish": fin}, 250), ShopIcons.swatch(hex, fin > 0.2)])
	ch.append(["Geri", func(): talk()])
	main.hud.show_dialog("Boya", "Kabinde fırınlı boya. Mat boya sürtünce iz yapar, söyleyeyim.", ch)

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
			_style_menu()])
	ch.append(["Geri", func(): _style_menu()])
	main.hud.show_dialog(title, "Hangi yazı olsun?", ch)

func _font_color(key: String, text: String, price: int) -> void :
	var ch: Array = []
	for fc in FONT_COLORS:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({key: text, key + "_col": hex}, price, func(): _style_menu())])
	ch.append(["Geri", func(): _text_menu(key, "Yazı", price)])
	main.hud.show_dialog("Yazı rengi", "\"%s\" hangi renkte olsun?" % text, ch)

func _color_pick(key: String, title: String, price: int) -> void :
	var ch: Array = []
	for fc in FONT_COLORS:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({key: hex}, price, func(): _style_menu()), ShopIcons.swatch(hex)])
	if mods().has(key):
		ch.append(["Kaldır (ücretsiz)", func(): _buy_set({key: null}, 0, func(): _style_menu())])
	ch.append(["Geri", func(): _style_menu()])
	main.hud.show_dialog(title, "Renk seç.", ch)

func _tint_menu() -> void :
	main.hud.show_dialog("Cam filmi", "Ne kadar koyu? (Polis çok koyusunu sever, haberin olsun.)", [
		["%35 açık film — 100 ₺", func(): _buy_set({"tint": 0.35}, 100, func(): _style_menu())],
		["%60 orta film — 150 ₺", func(): _buy_set({"tint": 0.6}, 150, func(): _style_menu())],
		["%90 limuzin siyahı — 200 ₺", func(): _buy_set({"tint": 0.9}, 200, func(): _style_menu())],
		["Filmi sök (ücretsiz)", func(): _buy_set({"tint": 0.0}, 0, func(): _style_menu())],
		["Geri", func(): _style_menu()]])

func _chrome_menu() -> void :
	var ch: Array = []
	for fc in [["Siyah krom", "1a1a1c"], ["Altın", "c8a030"], ["Gül altın", "c08070"], ["Parlak krom", "d8dadd"]]:
		var hex: String = fc[1]
		ch.append([fc[0], func(): _buy_set({"chrome": hex}, 140, func(): _style_menu())])
	ch.append(["Geri", func(): _style_menu()])
	main.hud.show_dialog("Krom detaylar", "Izgara, ayna, kapı kolu çıtaları...", ch)

func _clear_menu() -> void :
	main.hud.show_dialog("Modifiyeleri sök", "Bütün görünüş modifiyelerini (yazı, şerit, kaplama, parçalar, jant, iç tasarım, film, neon, plaka) söküyorum. Boya ve performans parçaları kalır. Emin misin?", [
		["Evet, sök", func():
			var m: = mods()
			for k in m.keys():
				if not (str(k).begins_with("p_") or k in ["paint", "finish"]):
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
