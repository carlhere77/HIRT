extends RefCounted
class_name ShopInteriors
## v0.27.1: Apartman altı dükkânların iç mekânları (dünyanın doğusunda, x 620+ / z 300+ ızgarasında).
## Kapıdan "Gir" deyince oyuncu buraya ışınlanır; tezgâhtaki esnafla konuşulur, kapıdan çıkılır.
## Her dükkân türünün kendi dekoru var (döner ocağı, buzdolapları, eczane rafları, berber koltukları...).

const GX := 620.0
const GZ := 300.0
const SX := 16.0
const SZ := 14.0
const HW := 5.0     # yarım genişlik (x)
const HD := 4.0     # yarım derinlik (z)
const H := 3.2

static func origin(i: int) -> Vector3:
	return Vector3(GX + (i % 6) * SX, 0, GZ + (i / 6) * SZ)

static func build(w) -> void:
	for i in w.street_shops.size():
		var s: Dictionary = w.street_shops[i]
		if s.get("walkin", false):
			continue   # v0.27.6: bağımsız dükkân, iç mekân yerinde (build_street)
		var kind: String = StreetShops.kind_of(str(s["title"]))
		var o := origin(i)
		_room(w, o, kind, str(s["title"]), i)
		s["inside"] = o + Vector3(0, 0.1, HD - 1.0)
		s["exit"] = o + Vector3(0, 0, HD - 0.5)
		s["keeper"] = o + Vector3(0, 0, -HD + 1.0)
		s["counter"] = o + Vector3(0, 0, -HD + 2.3)

static var _floor_y: = 0.0
static var _title: = ""
static func _m(c: Color, r: float = 0.6, met: float = 0.0) -> Material:
	return Tex.color_mat(c, r, met)

static func _room(w, o: Vector3, kind: String, title: String, i: int, open_front: bool = false, part: String = "all") -> void:
	var floor_cols := {"yemek": Color(0.6, 0.45, 0.3), "bufe": Color(0.75, 0.75, 0.72), "eczane": Color(0.9, 0.9, 0.9), "kafe": Color(0.42, 0.28, 0.18),
		"berber": Color(0.12, 0.12, 0.13), "pastane": Color(0.88, 0.82, 0.75), "manav": Color(0.55, 0.5, 0.42), "cicek": Color(0.7, 0.72, 0.65),
		"kirtasiye": Color(0.7, 0.7, 0.74), "kuyumcu": Color(0.15, 0.12, 0.1), "spor": Color(0.2, 0.2, 0.22), "dovus": Color(0.14, 0.14, 0.15), "emlak": Color(0.5, 0.42, 0.35), "terzi": Color(0.55, 0.45, 0.35)}
	var wall_cols := {"yemek": Color(0.92, 0.85, 0.7), "eczane": Color(0.95, 0.97, 0.95), "kafe": Color(0.8, 0.7, 0.55), "berber": Color(0.85, 0.88, 0.9),
		"pastane": Color(0.98, 0.9, 0.9), "kuyumcu": Color(0.35, 0.1, 0.12), "spor": Color(0.5, 0.52, 0.56), "dovus": Color(0.2, 0.2, 0.22), "cicek": Color(0.9, 0.95, 0.88)}
	var fl: Material = Tex.pbr("tiles", Vector3(1, 1, 1), Tex.tiles(floor_cols.get(kind, Color(0.7, 0.7, 0.7)), (floor_cols.get(kind, Color(0.7, 0.7, 0.7)) as Color).darkened(0.12)), 0.6)
	var wl: Material = _m(wall_cols.get(kind, Color(0.9, 0.88, 0.84)), 0.9)
	var wood := _m(Color(0.42, 0.27, 0.15), 0.55)
	var dark := _m(Color(0.1, 0.1, 0.11), 0.5)
	var white := _m(Color(0.95, 0.95, 0.94), 0.4)
	var glass := _m(Color(0.7, 0.85, 0.9, 0.3), 0.05, 0.3)
	(glass as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# kabuk
	# v0.27.8: sokaktaki dükkânlarda döşeme, dünyanın zemin plakasıyla aynı yükseklikteydi (y=0) → titreyen zemin.
	# Yerinde kurulan dükkânlarda döşeme 2 cm yukarıda; kapı önüne yumuşak eşik.
	var fy: = 0.06 if open_front else 0.0
	_floor_y = fy
	if part != "shell":
		_room_contents(w, o, kind, title, i, wood, dark, white, glass)
	if part == "contents":
		return
	w.box(Vector3(HW * 2 + 0.4, 0.2, HD * 2 + 0.4), o + Vector3(0, -0.1 + fy, 0), fl)
	w.box(Vector3(HW * 2 + 0.4, 0.3, HD * 2 + 0.4), o + Vector3(0, H + 0.15, 0), white)
	w.box(Vector3(HW * 2 + 0.4, H, 0.2), o + Vector3(0, H * 0.5, -HD - 0.1), wl)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.2, H, HD * 2 + 0.4), o + Vector3(sx * (HW + 0.1), H * 0.5, 0), wl)
	if open_front:
		# v0.27.6: sokakta bağımsız dükkân — kapı boşluğu açık (1.6 m), iki yanda gerçek cam vitrin
		var segw: = HW + 0.2 - 0.8
		for sx in [-1.0, 1.0]:
			var segc: float = sx * (0.8 + segw * 0.5)
			w.box(Vector3(segw, 0.7, 0.2), o + Vector3(segc, 0.35, HD + 0.1), wl)
			w.box(Vector3(segw, H - 2.6, 0.2), o + Vector3(segc, 2.6 + (H - 2.6) * 0.5, HD + 0.1), wl)
			w.box(Vector3(segw, 1.9, 0.05), o + Vector3(segc, 1.65, HD + 0.1), glass)
			w.box(Vector3(0.08, 1.9, 0.12), o + Vector3(sx * (0.8 + segw * 0.5), 1.65, HD + 0.1), dark, false)
			w.box(Vector3(0.12, 2.4, 0.26), o + Vector3(sx * 0.86, 1.2, HD + 0.1), dark, false)
		w.box(Vector3(1.6, H - 2.4, 0.2), o + Vector3(0, 2.4 + (H - 2.4) * 0.5, HD + 0.1), wl)
		w.box(Vector3(1.84, 0.1, 0.26), o + Vector3(0, 2.4, HD + 0.1), dark, false)
	else:
		# ön duvar: ortada cam kapı (kapalı, çıkış etkileşimi)
		for sx in [-1.0, 1.0]:
			w.box(Vector3(HW - 0.8, H, 0.2), o + Vector3(sx * (HW + 0.8) * 0.5, H * 0.5, HD + 0.1), wl)
		w.box(Vector3(1.6, 0.9, 0.2), o + Vector3(0, H - 0.45, HD + 0.1), wl)
		w.box(Vector3(1.6, H - 0.9, 0.06), o + Vector3(0, (H - 0.9) * 0.5, HD + 0.1), glass)
		w.box(Vector3(0.05, 0.4, 0.05), o + Vector3(0.6, 1.1, HD), _m(Color(0.75, 0.75, 0.77), 0.2, 0.9), false)
		# vitrin camları (dışarısı aydınlık görünsün)
		for sx in [-1.0, 1.0]:
			w.box(Vector3(2.4, 1.6, 0.04), o + Vector3(sx * 3.2, 1.6, HD - 0.02), Tex.emissive_mat(Color(0.75, 0.85, 0.95), 0.6), false)
	w.interiors.append(Rect2(o.x - HW, o.z - HD, HW * 2, HD * 2))


## v0.40.0: dükkânın içi (tabela, tezgâh, kasa, tema dekoru, ışıklar). Kabuktan ayrı: oyuncunun
## kurduğu işletmeler çalışma anında aynı fonksiyonla döşenir (Business).
static func _room_contents(w, o: Vector3, kind: String, title: String, i: int, wood: Material, dark: Material, white: Material, glass: Material) -> void:
	# tabela (içeriden)
	w.label(title, o + Vector3(0, H - 0.4, -HD + 0.02), 46, Color(0.15, 0.12, 0.1) if kind != "kuyumcu" else Color(1, 0.85, 0.4), 0.0, 2)
	# tezgâh
	var counter_mat: Material = wood
	if kind in ["eczane", "kirtasiye", "emlak"]:
		counter_mat = white
	elif kind == "kuyumcu":
		counter_mat = _m(Color(0.12, 0.1, 0.08), 0.3)
	if kind != "dovus":   # v0.78.1: dövüş salonunda tezgâh ve kasa yok
		w.box(Vector3(4.0, 1.0, 0.7), o + Vector3(0, 0.5, -HD + 1.9), counter_mat)
		w.box(Vector3(4.1, 0.05, 0.8), o + Vector3(0, 1.02, -HD + 1.9), _m(Color(0.85, 0.85, 0.82), 0.2))
		w.box(Vector3(0.35, 0.25, 0.3), o + Vector3(1.3, 1.17, -HD + 1.9), dark, false)   # yazar kasa
		w.box(Vector3(0.3, 0.06, 0.02), o + Vector3(1.3, 1.25, -HD + 2.06), Tex.emissive_mat(Color(0.3, 1.0, 0.5), 1.2), false)
	_title = title.to_upper()
	_theme(w, o, kind, wood, dark, white, glass, i)
	# ışık
	for lx in [-2.5, 2.5]:
		w.box(Vector3(1.4, 0.04, 0.3), o + Vector3(lx, H - 0.03, 0), Tex.emissive_mat(Color(1, 0.97, 0.9), 1.6), false)
	InteriorBuilder.omni(w, o + Vector3(0, H - 0.5, 0), 9.0, 1.15, Color(1.0, 0.95, 0.85))

# ------------------------------------------------------------------ v0.27.6: bağımsız sokak dükkânı
## Dükkânlar artık apartman altında değil: tek katlı ayrı bina, kapısı açık, içeri yürüyerek girilir.
## İç mekân (_room) binanın içinde, yerinde kurulur; tezgâhtaki esnafla konuşulur. Oto yıkama açık bir yıkama bölmesi.
static func build_street(w, x0: float, x1: float, zf: float, facing: float, title: String, col: Color) -> void:
	if title.begins_with("KİRALIK") or title.begins_with("SATILIK") or title.begins_with("DEVREN"):
		_vacant(w, x0, x1, zf, facing, title)
		return
	var i: int = w.street_shops.size()
	var kind: = StreetShops.kind_of(title)
	var cx: = (x0 + x1) * 0.5
	var entry: = {"title": title, "pos": Vector3(cx, 0, zf + facing * 1.0), "walkin": true}
	if kind == "yikama":
		_wash_bay(w, x0, x1, zf, facing, title, col, entry)
	else:
		var o: = Vector3(cx, 0, zf - facing * (HD + 0.2))
		if facing < 0.0:
			w.begin_flip(Vector2(o.x, o.z))
		_room(w, o, kind, title, i, true)
		if facing < 0.0:
			w.end_flip()
		_exterior(w, x0, x1, zf, facing, title, col, o)
		entry["shutter"] = _shutter(w, cx, zf, facing)
		entry["room"] = Rect2(cx - HW - 0.2, minf(zf, zf - facing * (HD * 2.0 + 0.4)), HW * 2.0 + 0.4, HD * 2.0 + 0.4)
		entry["keeper"] = o + Vector3(0, 0, (-HD + 1.0) * facing)
		entry["counter"] = o + Vector3(0, 0, (-HD + 2.3) * facing)
		entry["keeper_yaw"] = 0.0 if facing > 0.0 else PI
	w.street_shops.append(entry)

## v0.36.0: boş dükkân — haritada birbirinin aynısı dükkânlar azaltıldı; yerlerinde kepengi inik,
## üstünde "KİRALIK / SATILIK / DEVREN" ilanı olan boş dükkânlar var (esnaf yok, girilmez).
static func _vacant(w, x0: float, x1: float, zf: float, facing: float, title: String) -> void:
	# v0.40.0: boş dükkân artık içi boş bir kabuk (zemin, duvar, tavan, vitrin) — kepengi inik, üstünde ilan.
	# Oyuncu satın alıp işletme kurunca içi ve tabelası çalışma anında döşenir (Business).
	var cx: = (x0 + x1) * 0.5
	var vs: Array = w.get_meta("vacant_shops") if w.has_meta("vacant_shops") else []
	var i: int = 500 + vs.size()
	var o: = Vector3(cx, 0, zf - facing * (HD + 0.2))
	if facing < 0.0:
		w.begin_flip(Vector2(o.x, o.z))
	_room(w, o, "bos", title, i, true, "shell")
	if facing < 0.0:
		w.end_flip()
	_exterior(w, x0, x1, zf, facing, title, Color(0.5, 0.5, 0.5), o, false)
	var body: = _shutter(w, cx, zf, facing)
	set_shutter(body, 1.0)
	# kepenkteki ilan: ayrı düğüm (işletme açılınca kaldırılır)
	var yaw: = 0.0 if facing > 0.0 else PI
	var poster: = Node3D.new()
	poster.name = "Ilan"
	w.geo_root.add_child(poster)
	var pm: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(2.6, 1.1, 0.02)
	pm.mesh = bm
	pm.material_override = _m(Color(0.98, 0.97, 0.94), 0.9)
	pm.position = Vector3(cx, 1.55, zf + facing * 0.15)
	poster.add_child(pm)
	for t in [[title, 1.78, 46, Color(0.82, 0.08, 0.06)], ["Sahibinden · 0 5XX XXX XX XX", 1.3, 18, Color(0.15, 0.15, 0.18)]]:
		var l: = Label3D.new()
		l.text = t[0]
		l.font_size = t[2]
		l.pixel_size = 0.01
		l.modulate = t[3]
		l.outline_size = 0
		l.position = Vector3(cx, t[1], zf + facing * 0.17) + Basis(Vector3.UP, yaw).z * 0.012
		l.rotation.y = yaw
		l.double_sided = false
		l.visibility_range_end = 45.0
		poster.add_child(l)
	vs.append({"id": "%d_%d" % [roundi(cx), roundi(zf)], "title": title, "x0": x0, "x1": x1, "zf": zf, "facing": facing, "o": o, "i": i,
		"shutter": body, "poster": poster, "pos": Vector3(cx, 0, zf + facing * 1.0),
		"room": Rect2(cx - HW - 0.2, minf(zf, zf - facing * (HD * 2.0 + 0.4)), HW * 2.0 + 0.4, HD * 2.0 + 0.4)})
	w.set_meta("vacant_shops", vs)

## v0.28.1: metal kepenk. Açıkken üstteki kutuya sarılı (görünmez + çarpışmasız), kapanış saatinde iner.
static var _shutter_mat: StandardMaterial3D
static func _shutter(w, cx: float, zf: float, facing: float) -> StaticBody3D:
	var wd: = HW * 2.0 + 0.4
	if _shutter_mat == null:
		var img: = Image.create(8, 64, false, Image.FORMAT_RGB8)
		for y in 64:
			var t: = fmod(y, 8.0) / 8.0
			var v: = 0.52 + 0.22 * sin(t * TAU) - (0.18 if t > 0.86 else 0.0)
			for x in 8:
				img.set_pixel(x, y, Color(v, v * 1.01, v * 1.04))
		img.generate_mipmaps()
		_shutter_mat = StandardMaterial3D.new()
		_shutter_mat.albedo_texture = ImageTexture.create_from_image(img)
		_shutter_mat.uv1_scale = Vector3(wd * 2.0, H * 1.6, 1.0)
		_shutter_mat.metallic = 0.6
		_shutter_mat.roughness = 0.45
	# kepenk kutusu (sabit)
	w.box(Vector3(wd, 0.32, 0.34), Vector3(cx, H - 0.1, zf + facing * 0.2), _m(Color(0.42, 0.43, 0.45), 0.5, 0.5), false)
	var body: = StaticBody3D.new()
	body.name = "Kepenk"
	body.position = Vector3(cx, 0.0, zf + facing * 0.1)
	var mi: = MeshInstance3D.new()
	mi.name = "M"
	var bm: = BoxMesh.new()
	bm.size = Vector3(wd, H - 0.25, 0.05)
	mi.mesh = bm
	mi.material_override = _shutter_mat
	body.add_child(mi)
	var cs: = CollisionShape3D.new()
	cs.name = "C"
	var bs: = BoxShape3D.new()
	bs.size = Vector3(wd, H - 0.25, 0.2)
	cs.shape = bs
	cs.position = Vector3(0, (H - 0.25) * 0.5, 0)
	cs.disabled = true
	body.add_child(cs)
	w.geo_root.add_child(body)
	set_shutter(body, 0.0)
	return body

static func set_shutter(body: Node3D, f: float) -> void:
	var mi: MeshInstance3D = body.get_node("M")
	var full: = H - 0.25
	f = clampf(f, 0.0, 1.0)
	mi.visible = f > 0.01
	mi.scale = Vector3(1, maxf(f, 0.01), 1)
	mi.position = Vector3(0, full - full * f * 0.5, 0)
	(body.get_node("C") as CollisionShape3D).disabled = f < 0.9

static func _exterior(w, x0: float, x1: float, zf: float, facing: float, title: String, col: Color, o: Vector3, dress: bool = true) -> void:
	var cx: = (x0 + x1) * 0.5
	var wd: = x1 - x0
	var dep: = HD * 2.0 + 0.4
	var zc: = zf - facing * dep * 0.5
	var yaw: = 0.0 if facing > 0.0 else PI
	var facade: = _m(col.lerp(Color(0.92, 0.9, 0.86), 0.78), 0.85)
	var dark: = _m(Color(0.1, 0.1, 0.11), 0.5)
	var shell_w: = HW * 2.0 + 0.4
	# oda kabuğundan geniş parsellerde yan dolgu duvarları
	var extra: = (wd - shell_w) * 0.5
	if extra > 0.05:
		for sx in [-1.0, 1.0]:
			w.box(Vector3(extra, H + 0.3, dep), Vector3(cx + sx * (shell_w * 0.5 + extra * 0.5), (H + 0.3) * 0.5, zc), facade)
	# çatı: parapetli düz çatı, cephe bandı (tabela yeri)
	w.box(Vector3(wd, 0.9, dep), Vector3(cx, H + 0.3 + 0.45, zc), facade)
	w.box(Vector3(wd + 0.1, 0.1, dep + 0.1), Vector3(cx, H + 1.25, zc), _m(Color(0.75, 0.74, 0.72), 0.7), false)
	w.box(Vector3(wd + 0.04, 0.3, 0.06), Vector3(cx, 0.15, zf + facing * 0.03), _m(Color(0.25, 0.25, 0.27), 0.7), false)
	# klima ünitesi
	w.box(Vector3(1.0, 0.6, 0.7), Vector3(cx + wd * 0.25, H + 1.6, zc - facing * 1.5), _m(Color(0.85, 0.85, 0.84), 0.5), false)
	w.building_rects.append(Rect2(x0, minf(zf, zf - facing * dep), wd, dep))
	if dress:
		exterior_dress(w, x0, x1, zf, facing, title, col)
	else:
		# v0.40.0: boş dükkân — sökülmüş tabelanın izi
		w.box(Vector3(minf(wd - 0.6, 9.0), 0.72, 0.03), Vector3(cx, H + 0.75, zf + facing * 0.03), _m(Color(0.78, 0.76, 0.72), 0.95), false)

## v0.40.0: cephe giydirmesi (ışıklı tabela, tente, paspas, AÇIK levhası) — oyuncunun işletmelerinde çalışma anında kurulur
static func exterior_dress(w, x0: float, x1: float, zf: float, facing: float, title: String, col: Color) -> void:
	var cx: = (x0 + x1) * 0.5
	var wd: = x1 - x0
	var yaw: = 0.0 if facing > 0.0 else PI
	# ışıklı tabela
	w.box(Vector3(minf(wd - 0.6, 9.0), 0.72, 0.22), Vector3(cx, H + 0.75, zf + facing * 0.12), _m(col, 0.45))
	w.box(Vector3(minf(wd - 0.8, 8.8), 0.05, 0.05), Vector3(cx, H + 0.36, zf + facing * 0.24), Tex.emissive_mat(Color(1.0, 0.95, 0.85), 1.6), false)
	w.label(title, Vector3(cx, H + 0.75, zf + facing * 0.24), 60, Color(1, 1, 1), yaw, 10)
	# tente (vitrinlerin üstünde, kapının iki yanında)
	for sx in [-1.0, 1.0]:
		var aw0: float = cx + sx * 1.0
		var aw1: float = cx + sx * (HW + 0.2)
		Awning.build(w, minf(aw0, aw1), maxf(aw0, aw1), zf + facing * 0.05, facing, 3.05, 1.1, 0.4, col.lightened(0.18), Color(0.96, 0.95, 0.92))   # v0.43.0
	# kapı önü: paspas, AÇIK tabelası, giriş lambası
	w.box(Vector3(1.6, 0.03, 0.9), Vector3(cx, 0.015, zf + facing * 0.55), _m(Color(0.15, 0.15, 0.16), 0.9), false)
	w.box(Vector3(0.4, 0.16, 0.02), Vector3(cx + 1.25, 1.7, zf + facing * 0.24), Tex.emissive_mat(Color(0.1, 0.85, 0.3), 1.2), false)
	w.label("AÇIK", Vector3(cx + 1.25, 1.7, zf + facing * 0.26), 14, Color.WHITE, yaw, 2)
	w.box(Vector3(0.2, 0.12, 0.2), Vector3(cx, 2.62, zf + facing * 0.3), Tex.emissive_mat(Color(1, 0.92, 0.75), 1.4), false)

static func _wash_bay(w, x0: float, x1: float, zf: float, facing: float, title: String, col: Color, entry: Dictionary) -> void:
	var cx: = (x0 + x1) * 0.5
	var wd: = x1 - x0
	var dep: = 9.0
	var zc: = zf - facing * dep * 0.5
	var zb: = zf - facing * dep
	var yaw: = 0.0 if facing > 0.0 else PI
	var conc: = _m(Color(0.62, 0.62, 0.6), 0.85)
	var tile: = _m(Color(0.22, 0.24, 0.26), 0.25, 0.1)
	var steel: = _m(Color(0.7, 0.72, 0.75), 0.3, 0.8)
	var blue: = _m(Color(0.1, 0.35, 0.8), 0.6)
	var bay_w: = minf(wd - 3.4, 6.0)
	var bx: = x0 + 0.3 + bay_w * 0.5 if facing > 0.0 else x1 - 0.3 - bay_w * 0.5
	var ofx: = x1 - 1.6 if facing > 0.0 else x0 + 1.6
	# zemin (ıslak koyu karo, ortada süzgeç), giriş rampası
	w.box(Vector3(wd, 0.08, dep), Vector3(cx, 0.03, zc), tile)   # v0.27.8: üstü 0.07 (çimen 0.04 ile çakışmasın)
	w.box(Vector3(0.3, 0.01, dep - 1.0), Vector3(bx, 0.075, zc), _m(Color(0.08, 0.08, 0.09), 0.4, 0.6), false)
	# arka ve yan duvarlar, çatı ve kolonlar (önü tamamen açık — araba girer)
	w.box(Vector3(wd, 4.2, 0.25), Vector3(cx, 2.1, zb + facing * 0.12), conc)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.25, 4.2, dep), Vector3(cx + sx * (wd * 0.5 - 0.12), 2.1, zc), conc)
	w.box(Vector3(wd + 0.4, 0.35, dep + 0.6), Vector3(cx, 4.35, zc + facing * 0.3), _m(Color(0.9, 0.9, 0.9), 0.6))
	w.box(Vector3(wd + 0.4, 0.7, 0.2), Vector3(cx, 4.2, zf + facing * 0.55), _m(col, 0.45))
	w.label(title, Vector3(cx, 4.2, zf + facing * 0.67), 64, Color.WHITE, yaw, 10)
	# yıkama portali: iki dikey fırça, üst fırça, ray
	var pz: = zc + facing * 0.5
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.18, 3.4, 0.18), Vector3(bx + sx * (bay_w * 0.5 - 0.15), 1.7, pz), steel)
		w.cylinder(0.42, 2.4, Vector3(bx + sx * (bay_w * 0.5 - 0.75), 1.45, pz), blue)
	w.box(Vector3(bay_w, 0.18, 0.3), Vector3(bx, 3.4, pz), steel, false)
	w.box(Vector3(bay_w - 1.8, 0.7, 0.7), Vector3(bx, 2.75, pz), _m(Color(0.15, 0.5, 0.95), 0.6), false)
	for k in 6:
		w.box(Vector3(bay_w - 1.9, 0.04, 0.74), Vector3(bx, 2.48 + k * 0.11, pz), _m(Color(0.9, 0.9, 0.95), 0.6), false)
	# köpük tabanca, hortum makarası, kova, deterjan bidonları
	w.box(Vector3(0.8, 1.3, 0.5), Vector3(ofx, 0.65, zb + facing * 0.6), _m(Color(0.85, 0.15, 0.1), 0.5))
	w.cylinder(0.32, 0.12, Vector3(ofx, 1.5, zb + facing * 0.45), _m(Color(0.95, 0.75, 0.1), 0.6))
	for k in 3:
		w.cylinder(0.18, 0.5, Vector3(ofx - 0.5 + k * 0.45, 0.25, zb + facing * 1.4), _m([Color(0.1, 0.5, 0.9), Color(0.95, 0.85, 0.1), Color(0.2, 0.7, 0.3)][k], 0.5), true)
	w.cylinder(0.2, 0.3, Vector3(ofx + 0.3, 0.15, zc + facing * 2.0), _m(Color(0.9, 0.3, 0.1), 0.6), true)
	# ücret panosu ve ışıklar
	w.box(Vector3(1.4, 1.0, 0.06), Vector3(ofx, 2.4, zb + facing * 0.15), _m(Color(0.95, 0.95, 0.95), 0.5), false)
	w.label("İÇ-DIŞ YIKAMA\n60 ₺", Vector3(ofx, 2.4, zb + facing * 0.19), 26, Color(0.1, 0.25, 0.6), yaw, 0)
	for k in 2:
		w.box(Vector3(bay_w * 0.8, 0.05, 0.3), Vector3(bx, 4.15, zc + facing * (k * 3.0 - 1.5)), Tex.emissive_mat(Color(0.9, 0.95, 1.0), 1.8), false)
	InteriorBuilder.omni(w, Vector3(bx, 3.6, zc), 9.0, 1.0, Color(0.92, 0.96, 1.0))
	w.building_rects.append(Rect2(x0, minf(zf, zb), wd, dep))
	entry["keeper"] = Vector3(ofx, 0, zf - facing * 1.6)
	entry["counter"] = Vector3(ofx, 0, zf - facing * 0.6)
	entry["keeper_yaw"] = 0.0 if facing > 0.0 else PI

static func _shelf_wall(w, o: Vector3, side: float, wood: Material, cols: Array, rng: RandomNumberGenerator) -> void:
	var x := side * (HW - 0.35)
	w.box(Vector3(0.6, 2.2, HD * 2 - 2.0), o + Vector3(x, 1.1, 0.4), wood)
	for lvl in 4:
		for k in 14:
			var z := -HD + 1.8 + k * 0.42
			if rng.randf() < 0.15:
				continue
			var hh := rng.randf_range(0.18, 0.32)
			w.box(Vector3(0.28, hh, 0.3), o + Vector3(x - side * 0.32, 0.35 + lvl * 0.5 + hh * 0.5, z), Tex.color_mat(cols[rng.randi() % cols.size()], 0.6), false)

## v0.28.1: gerçekçi restoran iç mekânı. Ortak: çini duvar bandı, ışıklı menü panosu, camlı soğuk teşhir,
## içecek dolabı, lavabo, peçetelik/tuzluk/sos şişeli dörder kişilik masalar, saksı, "Afiyet olsun" yazısı.
static func _restaurant(w, o: Vector3, wood: Material, dark: Material, white: Material, glass: Material, rng: RandomNumberGenerator) -> void:
	var fy: = _fy()
	var t: = _title
	var sub: = "lokanta"
	for pair in [["DÖNER", "doner"], ["PİDE", "pide"], ["LAHMACUN", "pide"], ["KÖFTE", "kofte"], ["KEBAP", "kofte"], ["BÖREK", "borek"]]:
		if t.contains(pair[0]):
			sub = pair[1]
	var steel: = _m(Color(0.78, 0.79, 0.82), 0.2, 0.9)
	var tile_col: Color = {"doner": Color(0.85, 0.2, 0.12), "pide": Color(0.15, 0.4, 0.65), "kofte": Color(0.75, 0.12, 0.1), "borek": Color(0.9, 0.7, 0.25), "lokanta": Color(0.2, 0.5, 0.35)}[sub]
	var tile: = _m(tile_col, 0.35)
	var cloth: = _m(Color(0.85, 0.12, 0.1) if sub in ["kofte", "pide"] else Color(0.96, 0.96, 0.94), 0.8)
	# çini bandı (arka ve yan duvar)
	w.box(Vector3(HW * 2.0 - 0.1, 1.1, 0.02), o + Vector3(0, 0.55 + fy, -HD + 0.02), tile, false)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.02, 1.1, HD * 2.0 - 0.6), o + Vector3(sx * (HW - 0.02), 0.55 + fy, 0.2), tile, false)
		w.box(Vector3(0.02, 0.06, HD * 2.0 - 0.6), o + Vector3(sx * (HW - 0.03), 1.13 + fy, 0.2), white, false)
	# ışıklı menü panosu (arka duvar, üstte)
	var menu: Array = {
		"doner": ["TAVUK DÖNER 90 ₺ · ET DÖNER 160 ₺", "İSKENDER 220 ₺ · AYRAN 20 ₺"],
		"pide": ["BAFRA 120 ₺ · KIYMALI 110 ₺ · KAŞARLI 100 ₺", "KUŞBAŞILI 140 ₺ · KARIŞIK 135 ₺ · AYRAN · KOLA"],
		"kofte": ["KÖFTE EKMEK 60 ₺ · IZGARA KÖFTE 120 ₺", "KAŞARLI 140 ₺ · İNEGÖL 130 ₺ · AYRAN · KOLA · SU"],
		"borek": ["SU BÖREĞİ 40 ₺ · KIYMALI 45 ₺ · PEYNİRLİ 35 ₺", "ISPANAKLI 40 ₺ · AYRAN · KOLA · SU"],
		"lokanta": ["KURU FASULYE 90 ₺ · PİLAV 50 ₺", "ÇORBA 60 ₺ · SULU YEMEK 110 ₺"]}[sub]
	w.box(Vector3(4.2, 0.9, 0.06), o + Vector3(0, 2.45, -HD + 0.05), dark, false)
	w.box(Vector3(4.0, 0.8, 0.01), o + Vector3(0, 2.45, -HD + 0.085), Tex.emissive_mat(Color(1.0, 0.95, 0.85), 0.35), false)
	w.label(menu[0] + "\n" + menu[1], o + Vector3(0, 2.45, -HD + 0.1), 22, Color(0.12, 0.08, 0.05), 0.0, 1)
	# pişirme istasyonu (sol arka köşe) — türe göre
	var cs: = o + Vector3(-3.6, 0, -HD + 0.55)
	match sub:
		"doner":
			# dikey döner şişi + ısıtıcı
			w.box(Vector3(1.1, 1.8, 0.45), cs + Vector3(0, 0.9 + fy, -0.05), steel)
			w.box(Vector3(0.8, 1.1, 0.03), cs + Vector3(0, 1.3 + fy, 0.19), Tex.emissive_mat(Color(1.0, 0.35, 0.08), 2.2), false)
			w.cylinder(0.02, 1.3, cs + Vector3(0, 1.25 + fy, 0.55), steel, false)
			var cone: = CylinderMesh.new()
			cone.top_radius = 0.26
			cone.bottom_radius = 0.16
			cone.height = 0.9
			var mi: = MeshInstance3D.new()
			mi.mesh = cone
			mi.material_override = _m(Color(0.55, 0.3, 0.12), 0.75)
			mi.position = w.fp(cs + Vector3(0, 1.25 + fy, 0.55))
			w.geo_root.add_child(mi)
			w.box(Vector3(0.7, 0.08, 0.5), cs + Vector3(0, 0.75 + fy, 0.55), steel, false)
		"pide":
			# taş fırın: kubbe, kemerli ağız, içinde ateş
			w.box(Vector3(1.6, 1.0, 1.2), cs + Vector3(0.25, 0.5 + fy, 0.25), _m(Color(0.75, 0.4, 0.25), 0.9))
			w.sphere(0.75, cs + Vector3(0.25, 1.05 + fy, 0.2), _m(Color(0.78, 0.45, 0.3), 0.9))
			w.box(Vector3(0.6, 0.4, 0.05), cs + Vector3(0.25, 1.15 + fy, 0.88), Tex.emissive_mat(Color(1.0, 0.45, 0.1), 2.5), false)
			w.box(Vector3(0.08, 0.05, 1.6), cs + Vector3(1.3, 1.6 + fy, 0.6), wood, false)
			w.box(Vector3(0.4, 0.02, 0.4), cs + Vector3(1.3, 1.6 + fy, 1.4), wood, false)
			w.box(Vector3(1.2, 0.9, 0.6), o + Vector3(3.3, 0.45 + fy, -HD + 0.45), _m(Color(0.85, 0.83, 0.8), 0.6))
			for k in 4:
				w.sphere(0.09, o + Vector3(2.9 + k * 0.25, 0.97 + fy, -HD + 0.45), _m(Color(0.95, 0.9, 0.78), 0.9))
		"kofte":
			# kömürlü ızgara + davlumbaz
			w.box(Vector3(1.4, 0.9, 0.6), cs + Vector3(0.1, 0.45 + fy, 0.0), steel)
			w.box(Vector3(1.3, 0.04, 0.5), cs + Vector3(0.1, 0.92 + fy, 0.0), Tex.emissive_mat(Color(1.0, 0.3, 0.05), 1.8), false)
			for k in 6:
				w.box(Vector3(0.12, 0.04, 0.08), cs + Vector3(-0.45 + k * 0.18, 0.96 + fy, 0.0), _m(Color(0.4, 0.2, 0.1), 0.8), false)
			w.box(Vector3(1.6, 0.5, 0.8), cs + Vector3(0.1, 2.5, 0.1), steel, false)
		"borek":
			w.box(Vector3(1.6, 0.95, 0.7), cs + Vector3(0.2, 0.47 + fy, 0.1), _m(Color(0.88, 0.86, 0.82), 0.5))
			for k in 3:
				w.cylinder(0.32, 0.05, cs + Vector3(-0.3 + k * 0.5, 0.98 + fy, 0.1), _m(Color(0.95, 0.75, 0.35), 0.8), false)
		_:
			# sulu yemek tezgâhı (benmari): tepsiler
			w.box(Vector3(1.8, 0.95, 0.7), cs + Vector3(0.3, 0.47 + fy, 0.1), steel)
			var cols: = [Color(0.75, 0.25, 0.1), Color(0.95, 0.9, 0.8), Color(0.55, 0.65, 0.2), Color(0.6, 0.35, 0.15)]
			for k in 4:
				w.box(Vector3(0.36, 0.06, 0.5), cs + Vector3(-0.3 + k * 0.4, 0.97 + fy, 0.1), _m(cols[k], 0.7), false)
			w.box(Vector3(1.8, 0.03, 0.6), cs + Vector3(0.3, 1.35 + fy, 0.25), glass, false)
	# tezgâh üstü cam teşhir (salata, turşu) ve ekmek sepeti
	w.box(Vector3(2.0, 0.35, 0.5), o + Vector3(-0.8, 1.22 + fy, -HD + 1.9), glass, false)
	# v0.78.0: köfteci ve börekçide camın içinde Blender'da modellenen ürünler
	var shown: Array = {"pide": ["bafra_pidesi", "kasarli_pide", "kiymali_pide", "karisik_pide"], "kofte": ["kofte_ekmek", "m_izgara_kofte", "m_inegol_kofte", "m_kasarli_kofte"], "borek": ["su_boregi", "kiymali_borek", "peynirli_borek", "ispanakli_borek"]}.get(sub, [])
	for k in shown.size():
		food_model(w, shown[k], o + Vector3(-1.55 + k * 0.5, 1.05 + fy, -HD + 1.9), 0.3 * (k % 2) - 0.15, 1.35 if sub == "borek" else (0.95 if sub == "pide" else 1.1))
	for k in (0 if shown.size() > 0 else 5):
		w.box(Vector3(0.32, 0.08, 0.36), o + Vector3(-1.6 + k * 0.4, 1.08 + fy, -HD + 1.9), _m([Color(0.3, 0.6, 0.2), Color(0.85, 0.15, 0.1), Color(0.95, 0.85, 0.3), Color(0.9, 0.9, 0.85), Color(0.5, 0.3, 0.6)][k], 0.7), false)
	w.box(Vector3(0.5, 0.2, 0.3), o + Vector3(0.6, 1.14 + fy, -HD + 1.9), _m(Color(0.7, 0.5, 0.25), 0.9), false)
	# içecek dolabı (sağ arka) ve lavabo (sağ duvar)
	w.box(Vector3(0.9, 2.0, 0.6), o + Vector3(HW - 0.55, 1.0 + fy, -HD + 0.6), _m(Color(0.75, 0.1, 0.1), 0.4))
	w.box(Vector3(0.75, 1.6, 0.02), o + Vector3(HW - 0.55, 1.05 + fy, -HD + 0.91), Tex.emissive_mat(Color(0.75, 0.9, 1.0), 0.5), false)
	for lvl in 4:
		for k in 4:
			w.cylinder(0.035, 0.22, o + Vector3(HW - 0.8 + k * 0.17, 0.5 + lvl * 0.38 + fy, -HD + 0.75), _m([Color(0.2, 0.6, 0.2), Color(0.95, 0.95, 0.95), Color(0.85, 0.5, 0.1), Color(0.1, 0.1, 0.1)][(k + lvl) % 4], 0.3), false)
	w.box(Vector3(0.45, 0.85, 0.4), o + Vector3(HW - 0.28, 0.42 + fy, 1.2), white)
	w.box(Vector3(0.03, 0.5, 0.4), o + Vector3(HW - 0.04, 1.4, 1.2), _m(Color(0.8, 0.88, 0.92), 0.02, 1.0), false)
	w.label("LAVABO", o + Vector3(HW - 0.06, 1.75, 1.2), 12, Color(0.1, 0.1, 0.12), - PI * 0.5, 1)
	# masalar: dört kişilik, örtü, peçetelik, tuzluk, sos
	for tp in [Vector3(-2.9, 0, 0.6), Vector3(0.2, 0, 0.6), Vector3(-2.9, 0, 2.6), Vector3(0.2, 0, 2.6), Vector3(3.0, 0, 2.6)]:
		var p: Vector3 = o + tp
		w.box(Vector3(1.1, 0.05, 0.8), p + Vector3(0, 0.75 + fy, 0), wood, false)
		w.box(Vector3(1.12, 0.01, 0.82), p + Vector3(0, 0.78 + fy, 0), cloth, false)
		for lx in [-0.48, 0.48]:
			for lz in [-0.33, 0.33]:
				w.box(Vector3(0.05, 0.74, 0.05), p + Vector3(lx, 0.37 + fy, lz), dark, false)
		_collider_box(w, Vector3(1.1, 0.8, 0.8), p + Vector3(0, 0.4 + fy, 0))
		for side in [-1.0, 1.0]:
			for cx in [-0.28, 0.28]:
				var c: = p + Vector3(cx, 0, side * 0.62)
				w.box(Vector3(0.4, 0.05, 0.4), c + Vector3(0, 0.45 + fy, 0), dark, false)
				w.box(Vector3(0.4, 0.45, 0.05), c + Vector3(0, 0.7 + fy, side * 0.19), dark, false)
		w.box(Vector3(0.12, 0.1, 0.06), p + Vector3(0.0, 0.84 + fy, 0), steel, false)
		w.cylinder(0.018, 0.07, p + Vector3(-0.12, 0.83 + fy, 0.05), _m(Color(0.95, 0.95, 0.95), 0.3), false)
		w.cylinder(0.025, 0.14, p + Vector3(0.14, 0.86 + fy, -0.05), _m(Color(0.8, 0.1, 0.05), 0.3), false)
		w.cylinder(0.025, 0.14, p + Vector3(0.2, 0.86 + fy, 0.05), _m(Color(0.95, 0.8, 0.15), 0.3), false)
	# saksı, yazı, tavan pervanesi
	w.cylinder(0.2, 0.4, o + Vector3(-HW + 0.4, 0.2 + fy, HD - 0.6), _m(Color(0.6, 0.35, 0.2), 0.8), false)
	w.sphere(0.32, o + Vector3(-HW + 0.4, 0.7 + fy, HD - 0.6), _m(Color(0.18, 0.42, 0.2), 0.9))
	w.label("AFİYET OLSUN", o + Vector3(-HW + 0.06, 2.4, 0.6), 22, Color(0.55, 0.12, 0.08), PI * 0.5, 2)
	w.cylinder(0.05, 0.25, o + Vector3(-1.4, H - 0.13, 1.6), dark, false)
	for k in 4:
		w.box(Vector3(0.9, 0.02, 0.14), o + Vector3(-1.4, H - 0.27, 1.6), wood, false, k * PI * 0.25)

## v0.78.0: Blender'da modellenen yiyecek (assets/models/yemek/<id>.glb) — kökeni tabanın ortası.
## Model yüklenince parçaları malzemeye göre tek örgüde birleştirilir (vitrinde onlarca kopya ucuz kalsın).
static var _food_cache: Dictionary = {}
static func food_mesh(id: String) -> ArrayMesh:
	return glb_mesh("res://assets/models/yemek/%s.glb" % id)

## herhangi bir .glb modelini malzemeye göre birleştirilmiş tek örgü olarak verir (önbellekli)
static func glb_mesh(path: String) -> ArrayMesh:
	var id: = path
	if _food_cache.has(id):
		return _food_cache[id]
	var am: ArrayMesh = null
	if ResourceLoader.exists(path):
		var ps: PackedScene = load(path)
		var root: Node3D = ps.instantiate()
		var by_mat: = {}
		var mats: = {}
		for mi in root.find_children("*", "MeshInstance3D", true, false):
			var m3: MeshInstance3D = mi
			if m3.mesh == null:
				continue
			var xf: Transform3D = Transform3D.IDENTITY
			var nd: Node = m3
			while nd != null and nd != root:
				if nd is Node3D:
					xf = (nd as Node3D).transform * xf
				nd = nd.get_parent()
			for si in m3.mesh.get_surface_count():
				var mat: Material = m3.get_active_material(si)
				var key: = mat.resource_name if mat != null else "_"
				if not by_mat.has(key):
					var st: = SurfaceTool.new()
					st.begin(Mesh.PRIMITIVE_TRIANGLES)
					by_mat[key] = st
					mats[key] = mat
				(by_mat[key] as SurfaceTool).append_from(m3.mesh, si, xf)
		am = ArrayMesh.new()
		for key in by_mat:
			var st2: SurfaceTool = by_mat[key]
			st2.commit(am)
			am.surface_set_material(am.get_surface_count() - 1, mats[key])
		root.free()
	_food_cache[id] = am
	return am

static func food_model(w, id: String, pos: Vector3, yaw: float = 0.0, sc: float = 1.0) -> Node3D:
	var am: = food_mesh(id)
	if am == null:
		return null
	var mi: = MeshInstance3D.new()
	mi.mesh = am
	mi.position = w.fp(pos)
	mi.rotation.y = w.fyaw(yaw)
	mi.scale = Vector3.ONE * sc
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 22.0
	w.geo_root.add_child(mi)
	return mi

static func _collider_box(w, size: Vector3, center: Vector3) -> void:
	var sb: = StaticBody3D.new()
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	sb.add_child(cs)
	sb.position = w.fp(center)
	w.geo_root.add_child(sb)

static func _table(w, p: Vector3, top: Material, leg: Material, chairs: bool = true) -> void:
	w.cylinder(0.45, 0.05, p + Vector3(0, 0.75, 0), top, false)
	w.cylinder(0.05, 0.74, p + Vector3(0, 0.37, 0), leg, true)
	if chairs:
		for a in [0.0, PI]:
			var c := p + Vector3(cos(a) * 0.75, 0, sin(a) * 0.75)
			w.box(Vector3(0.42, 0.05, 0.42), c + Vector3(0, 0.45, 0), leg, false)
			w.box(Vector3(0.42, 0.45, 0.05), c + Vector3(cos(a) * 0.2, 0.7, sin(a) * 0.2), leg, false, a + PI * 0.5)

static func _theme(w, o: Vector3, kind: String, wood: Material, dark: Material, white: Material, glass: Material, i: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 991 + i
	var bright := [Color(0.85, 0.15, 0.1), Color(0.95, 0.75, 0.1), Color(0.15, 0.45, 0.85), Color(0.2, 0.65, 0.3), Color(0.95, 0.95, 0.9), Color(0.6, 0.2, 0.6)]
	if kind in ["supermarket", "yedekparca", "eticaret", "kitapci", "oyuncak", "petshop", "elektronik"]:
		BusinessDecor.theme(w, o, kind, _floor_y, i)   # v0.40.0: oyuncunun işletmeleri
		ShopDecorPlus.life(w, o, _floor_y, kind, rng)   # v0.42.0: saat, klima, yangın tüpü, çerçeveler, paspas
		return
	match kind:
		"yemek":
			# v0.28.1: restoranlar birebir — tabelaya göre dönerci, pideci, köfteci, börekçi ya da esnaf lokantası
			_restaurant(w, o, wood, dark, white, glass, rng)
		"bufe", "genel":
			# v0.28.0: tekel bayii ve büfe kendi gerçekçi düzenlerinde
			if _title.contains("TEKEL"):
				_tekel(w, o, wood, dark, white, glass, rng)
				return
			if _title.contains("BÜFE"):
				_bufe(w, o, wood, dark, white, glass, rng)
				return
			if _title.contains("BAKKAL") or _title.contains("MARKET"):
				# v0.30.0: aydınlık mini market düzeni (BakkalDecor)
				BakkalDecor.street_bakkal(w, o, _floor_y, i)
				return
			_shelf_wall(w, o, -1.0, wood, bright, rng)
			for k in 3:
				var fx := 2.2 + k * 0.9
				w.box(Vector3(0.85, 2.0, 0.7), o + Vector3(fx, 1.0, -HD + 0.45), _m(Color(0.85, 0.87, 0.9), 0.3, 0.4))
				w.box(Vector3(0.75, 1.7, 0.02), o + Vector3(fx, 1.1, -HD + 0.81), Tex.emissive_mat(Color(0.7, 0.9, 1.0), 0.7), false)
			w.box(Vector3(0.8, 1.2, 0.4), o + Vector3(HW - 0.6, 0.6, 1.5), wood)
			w.label("GAZETE", o + Vector3(HW - 0.82, 1.35, 1.5), 22, Color(0.1, 0.1, 0.1), - PI * 0.5, 2)
		_:
			# v0.42.0: esnaf dükkânları ShopDecorPlus'ta birebir döşeniyor
			var fy: = _floor_y
			match kind:
				"eczane": ShopDecorPlus.eczane(w, o, fy, rng, white)
				"kafe": ShopDecorPlus.kafe(w, o, fy, rng, wood, dark)
				"pastane": ShopDecorPlus.pastane(w, o, fy, rng, white, wood)
				"manav": ShopDecorPlus.manav(w, o, fy, rng, wood)
				"cicek": ShopDecorPlus.cicek(w, o, fy, rng)
				"kirtasiye": ShopDecorPlus.kirtasiye(w, o, fy, rng, wood)
				"yikama", "emlak": ShopDecorPlus.emlak(w, o, fy, rng, wood, dark, kind == "yikama")
				"spor": ShopDecorPlus.spor(w, o, fy, rng, dark)
				"dovus":
					ShopDecorPlus.dovus(w, o, fy)
					return
				"terzi": ShopDecorPlus.terzi(w, o, fy, rng, wood, dark)
				"kuyumcu": ShopDecorPlus.kuyumcu(w, o, fy, rng, glass)
				_: ShopDecorPlus.genel(w, o, fy, rng, wood)
			ShopDecorPlus.life(w, o, fy, kind, rng)


# ------------------------------------------------------------------ v0.28.0: birebir berber / tekel bayii / büfe
static func _fy() -> float:
	return _floor_y

## Mahalle berberi: iki hidrolik koltuk, duvar boyu ayna ve tezgâh, kolonya-makas, lavabo, bekleme sedirleri, fiyat panosu
static func _berber(w, o: Vector3, wood: Material, dark: Material, white: Material, glass: Material, rng: RandomNumberGenerator) -> void:
	var fy: = _fy()
	var chrome: = _m(Color(0.82, 0.83, 0.86), 0.18, 0.95)
	var leather: = _m(Color(0.55, 0.07, 0.06), 0.35)
	var mirror: = _m(Color(0.78, 0.86, 0.92), 0.02, 1.0)
	# siyah-beyaz dama zemin şeridi koltukların altında
	for k in 10:
		for j in 4:
			if (k + j) % 2 == 0:
				w.box(Vector3(0.5, 0.006, 0.5), o + Vector3(-HW + 0.25 + j * 0.5, fy + 0.003, -1.6 + k * 0.5), white, false)
	# sol duvar: boydan ayna + mermer tezgâh
	w.box(Vector3(0.04, 1.3, 4.6), o + Vector3(-HW + 0.03, 1.75, 0.6), mirror, false)
	w.box(Vector3(0.06, 1.4, 4.7), o + Vector3(-HW + 0.02, 1.75, 0.6), dark, false)
	w.box(Vector3(0.5, 0.9, 4.4), o + Vector3(-HW + 0.25, 0.45 + fy, 0.6), _m(Color(0.95, 0.95, 0.93), 0.25))
	w.box(Vector3(0.55, 0.04, 4.5), o + Vector3(-HW + 0.27, 0.92 + fy, 0.6), _m(Color(0.2, 0.2, 0.22), 0.15, 0.2), false)
	for k in 14:
		var bz: = -1.4 + k * 0.3
		var col: Color = [Color(0.9, 0.85, 0.3), Color(0.3, 0.6, 0.9), Color(0.85, 0.3, 0.25), Color(0.95, 0.95, 0.95), Color(0.2, 0.55, 0.3)][k % 5]
		w.cylinder(0.035, 0.18 + (k % 3) * 0.04, o + Vector3(-HW + 0.18, 1.04 + fy + (k % 3) * 0.02, bz), _m(col, 0.3), false)
	w.label("KOLONYA", o + Vector3(-HW + 0.45, 1.25 + fy, -1.0), 14, Color(0.1, 0.1, 0.1), PI * 0.5, 1)
	# makas, tarak, tıraş makinesi
	w.box(Vector3(0.18, 0.02, 0.05), o + Vector3(-HW + 0.38, 0.95 + fy, 0.2), chrome, false)
	w.box(Vector3(0.2, 0.01, 0.04), o + Vector3(-HW + 0.38, 0.95 + fy, 1.6), dark, false)
	w.box(Vector3(0.06, 0.05, 0.16), o + Vector3(-HW + 0.38, 0.97 + fy, 2.4), _m(Color(0.1, 0.1, 0.12), 0.3), false)
	# iki hidrolik koltuk (aynaya dönük)
	for k in 2:
		var cz: = -0.5 + k * 2.2
		var cp: = o + Vector3(-HW + 1.35, fy, cz)
		w.cylinder(0.32, 0.05, cp + Vector3(0, 0.03, 0), chrome, true)
		w.cylinder(0.08, 0.38, cp + Vector3(0, 0.24, 0), chrome)
		w.box(Vector3(0.62, 0.14, 0.62), cp + Vector3(0, 0.5, 0), leather)
		w.box(Vector3(0.14, 0.8, 0.62), cp + Vector3(0.33, 0.95, 0), leather, false)
		w.box(Vector3(0.12, 0.2, 0.3), cp + Vector3(0.37, 1.44, 0), leather, false)
		for sz in [-0.36, 0.36]:
			w.box(Vector3(0.5, 0.07, 0.09), cp + Vector3(0.0, 0.72, sz), chrome, false)
		w.box(Vector3(0.12, 0.04, 0.44), cp + Vector3(-0.42, 0.18, 0), chrome, false)
		# önlük asılı
		w.box(Vector3(0.02, 0.5, 0.35), o + Vector3(-HW + 0.6, 1.5, cz + 0.6), _m(Color(0.95, 0.95, 0.97), 0.8), false)
	# arka köşe: geriye yatan yıkama lavabosu
	w.box(Vector3(0.7, 0.85, 0.6), o + Vector3(-HW + 0.45, 0.42 + fy, -HD + 0.45), white)
	w.cylinder(0.24, 0.12, o + Vector3(-HW + 0.45, 0.9 + fy, -HD + 0.45), _m(Color(0.1, 0.1, 0.1), 0.2), false)
	w.cylinder(0.02, 0.3, o + Vector3(-HW + 0.45, 1.05 + fy, -HD + 0.2), chrome, false)
	# havlu rafı + UV sterilizatör
	w.box(Vector3(0.35, 0.9, 0.45), o + Vector3(1.0, 1.6, -HD + 0.25), wood, false)
	for k in 6:
		w.box(Vector3(0.3, 0.1, 0.4), o + Vector3(1.0, 1.25 + k * 0.13, -HD + 0.27), _m(Color(0.96, 0.96, 0.98) if k % 2 == 0 else Color(0.85, 0.2, 0.2), 0.9), false)
	# v0.58.0: UV sterilizatör havada asılı duruyordu — tezgâhın üstüne kondu
	w.box(Vector3(0.25, 0.22, 0.35), o + Vector3(-HW + 0.3, 1.05 + fy, -1.15), _m(Color(0.75, 0.78, 0.8), 0.2, 0.7), false)
	w.box(Vector3(0.01, 0.1, 0.25), o + Vector3(-HW + 0.43, 1.06 + fy, -1.15), Tex.emissive_mat(Color(0.55, 0.3, 1.0), 1.5), false)
	# sağ duvar: bekleme sedirleri, sehpa ve dergiler, duvar TV
	w.box(Vector3(0.55, 0.45, 3.6), o + Vector3(HW - 0.32, 0.22 + fy, 0.6), _m(Color(0.15, 0.15, 0.17), 0.4))
	w.box(Vector3(0.12, 0.5, 3.6), o + Vector3(HW - 0.06, 0.7 + fy, 0.6), _m(Color(0.15, 0.15, 0.17), 0.4), false)
	w.box(Vector3(0.6, 0.4, 0.6), o + Vector3(HW - 1.2, 0.2 + fy, 0.6), wood)
	for k in 3:
		w.box(Vector3(0.22, 0.01, 0.3), o + Vector3(HW - 1.3 + k * 0.08, 0.41 + fy + k * 0.01, 0.5 + k * 0.1), _m([Color(0.9, 0.2, 0.2), Color(0.2, 0.4, 0.9), Color(0.95, 0.85, 0.2)][k], 0.8), false)
	w.box(Vector3(0.06, 0.6, 1.0), o + Vector3(HW - 0.05, 2.1, -1.4), dark, false)
	w.box(Vector3(0.02, 0.52, 0.92), o + Vector3(HW - 0.09, 2.1, -1.4), Tex.emissive_mat(Color(0.25, 0.55, 0.35), 0.9), false)
	# fiyat panosu ve duvar saati
	w.box(Vector3(1.6, 0.9, 0.03), o + Vector3(2.6, 2.1, -HD + 0.02), _m(Color(0.08, 0.08, 0.09), 0.6), false)
	w.label("SAÇ 150 ₺\nSAKAL 80 ₺\nSAÇ+SAKAL 200 ₺\nÇOCUK 100 ₺", o + Vector3(2.6, 2.1, -HD + 0.05), 20, Color(1, 0.9, 0.55), 0.0, 1)
	w.cylinder(0.18, 0.03, o + Vector3(-2.6, 2.5, -HD + 0.03), white, false)
	# yerde kesilmiş saç tutamları
	for k in 18:
		w.box(Vector3(0.06, 0.004, 0.03), o + Vector3(-HW + 1.2 + rng.randf_range(-0.5, 0.6), fy + 0.008, -0.6 + rng.randf_range(-0.4, 2.8)), _m(Color(0.07, 0.05, 0.04), 0.9), false, rng.randf() * PI)
	# v0.58.0: içerideki berber direği dükkânın ortasında havada duruyordu — kaldırıldı (dışarıda kapı yanında asılı direk var)

## Tekel bayii: tezgâh arkasında ışıklı sigara dolabı, içecek dolapları, şans oyunları köşesi, cips standı, gazete rafı, dondurma sandığı
static func _tekel(w, o: Vector3, wood: Material, dark: Material, white: Material, glass: Material, rng: RandomNumberGenerator) -> void:
	var fy: = _fy()
	# arka duvar: ışıklı sigara dolabı (raf raf renkli paketler, markasız)
	w.box(Vector3(4.2, 2.2, 0.35), o + Vector3(0, 1.4, -HD + 0.2), _m(Color(0.12, 0.12, 0.14), 0.4))
	w.box(Vector3(4.0, 2.0, 0.01), o + Vector3(0, 1.4, -HD + 0.38), Tex.emissive_mat(Color(0.95, 0.95, 1.0), 0.35), false)
	var pk: = [Color(0.85, 0.1, 0.1), Color(0.95, 0.95, 0.95), Color(0.1, 0.25, 0.65), Color(0.85, 0.75, 0.2), Color(0.12, 0.45, 0.25), Color(0.05, 0.05, 0.06), Color(0.55, 0.55, 0.6)]
	for row in 6:
		for k in 18:
			w.box(Vector3(0.18, 0.24, 0.05), o + Vector3(-1.85 + k * 0.218, 0.58 + row * 0.33, -HD + 0.4), _m(pk[(row * 3 + k) % pk.size()], 0.5), false)
	w.label("18 YAŞ ALTINA SATIŞ YAPILMAZ", o + Vector3(0, 2.68, -HD + 0.42), 18, Color(1, 0.3, 0.25), 0.0, 1)
	# sol duvar: 3 içecek dolabı
	for k in 3:
		var fz: = -1.8 + k * 1.0
		w.box(Vector3(0.75, 2.0, 0.9), o + Vector3(-HW + 0.42, 1.0 + fy, fz), _m(Color(0.85, 0.87, 0.9), 0.3, 0.4))
		w.box(Vector3(0.02, 1.7, 0.78), o + Vector3(-HW + 0.8, 1.05 + fy, fz), Tex.emissive_mat(Color(0.75, 0.92, 1.0), 0.75), false)
		for row in 5:
			for b in 4:
				w.cylinder(0.04, 0.22, o + Vector3(-HW + 0.6, 0.45 + fy + row * 0.33, fz - 0.27 + b * 0.18), _m([Color(0.85, 0.1, 0.1), Color(0.95, 0.6, 0.1), Color(0.2, 0.55, 0.2), Color(0.25, 0.45, 0.85), Color(0.95, 0.95, 0.95)][(row + k) % 5], 0.3), false)
	# şans oyunları köşesi
	w.box(Vector3(0.9, 1.1, 0.5), o + Vector3(HW - 0.6, 0.55 + fy, -1.6), _m(Color(0.1, 0.35, 0.75), 0.5))
	w.label("ŞANS OYUNLARI", o + Vector3(HW - 0.6, 1.3 + fy, -1.34), 20, Color(1, 0.85, 0.2), 0.0, 2)
	w.box(Vector3(0.06, 0.6, 1.0), o + Vector3(HW - 0.05, 2.0, -1.6), dark, false)
	w.box(Vector3(0.02, 0.52, 0.92), o + Vector3(HW - 0.09, 2.0, -1.6), Tex.emissive_mat(Color(0.95, 0.75, 0.15), 0.9), false)
	# cips standı (renkli poşetler)
	w.box(Vector3(0.9, 1.6, 0.5), o + Vector3(HW - 0.6, 0.8 + fy, 0.4), _m(Color(0.75, 0.75, 0.78), 0.4, 0.6), false)
	for row in 4:
		for k in 3:
			w.box(Vector3(0.24, 0.3, 0.08), o + Vector3(HW - 0.88 + k * 0.28, 0.35 + fy + row * 0.36, 0.67), _m([Color(0.95, 0.75, 0.1), Color(0.85, 0.15, 0.1), Color(0.2, 0.45, 0.85), Color(0.25, 0.65, 0.25)][(row + k) % 4], 0.4), false)
	# gazete rafı
	w.box(Vector3(0.4, 1.1, 1.2), o + Vector3(HW - 0.3, 0.55 + fy, 2.2), wood)
	for k in 6:
		w.box(Vector3(0.02, 0.4, 0.3), o + Vector3(HW - 0.52, 0.6 + fy + (k % 3) * 0.25, 1.8 + (k / 3) * 0.5), _m(Color(0.9, 0.9, 0.86), 0.9), false)
	w.label("GAZETE", o + Vector3(HW - 0.53, 1.25 + fy, 2.2), 16, Color(0.1, 0.1, 0.1), - PI * 0.5, 1)
	# dondurma sandığı
	w.box(Vector3(1.3, 0.85, 0.7), o + Vector3(-1.8, 0.42 + fy, 2.3), white)
	w.box(Vector3(1.2, 0.02, 0.6), o + Vector3(-1.8, 0.86 + fy, 2.3), glass, false)
	w.label("DONDURMA", o + Vector3(-1.8, 0.5 + fy, 2.66), 16, Color(0.15, 0.35, 0.8), 0.0, 1)
	# tezgâh üstü: sakız-çikolata standı, çakmaklar
	w.box(Vector3(0.6, 0.25, 0.3), o + Vector3(-0.8, 1.17 + fy, -HD + 1.75), _m(Color(0.9, 0.9, 0.92), 0.3), false)
	for k in 8:
		w.box(Vector3(0.06, 0.08, 0.03), o + Vector3(-1.05 + k * 0.07, 1.33 + fy, -HD + 1.75), _m(pk[k % pk.size()], 0.4), false)
	for k in 6:
		w.cylinder(0.012, 0.08, o + Vector3(0.3 + k * 0.05, 1.09 + fy, -HD + 1.68), _m(pk[(k + 2) % pk.size()], 0.3), false)

## Büfe: tost makinesi, ekmek ve malzeme vitrini, çay ocağı, ayran dolabı, menü panosu, cam kenarı tezgâh ve tabureler
static func _bufe(w, o: Vector3, wood: Material, dark: Material, white: Material, glass: Material, rng: RandomNumberGenerator) -> void:
	var fy: = _fy()
	var steel: = _m(Color(0.75, 0.76, 0.78), 0.25, 0.85)
	# tezgâh üstü: iki tost makinesi, tezgâh vitrini (domates, kaşar, sucuk)
	for k in 2:
		var tx: = -1.4 + k * 0.6
		w.box(Vector3(0.45, 0.12, 0.35), o + Vector3(tx, 1.11 + fy, -HD + 1.75), steel, false)
		w.box(Vector3(0.45, 0.06, 0.35), o + Vector3(tx, 1.22 + fy, -HD + 1.73), _m(Color(0.1, 0.1, 0.1), 0.4), false)
		w.box(Vector3(0.05, 0.02, 0.01), o + Vector3(tx + 0.15, 1.12 + fy, -HD + 1.93), Tex.emissive_mat(Color(1, 0.3, 0.1), 2.0), false)
	w.box(Vector3(1.4, 0.35, 0.5), o + Vector3(0.9, 1.2 + fy, -HD + 1.9), glass, false)
	for k in 6:
		w.box(Vector3(0.18, 0.06, 0.3), o + Vector3(0.35 + k * 0.22, 1.08 + fy, -HD + 1.9), _m([Color(0.85, 0.15, 0.1), Color(0.95, 0.85, 0.35), Color(0.55, 0.15, 0.1), Color(0.3, 0.6, 0.2), Color(0.95, 0.95, 0.85), Color(0.85, 0.15, 0.1)][k], 0.6), false)
	# arka duvar: ekmek rafı, çay ocağı + demlik, menü panosu
	w.box(Vector3(1.6, 0.06, 0.4), o + Vector3(-2.6, 1.35, -HD + 0.22), wood, false)
	for k in 6:
		w.box(Vector3(0.24, 0.12, 0.6), o + Vector3(-3.2 + k * 0.24, 1.44, -HD + 0.25), _m(Color(0.85, 0.62, 0.32), 0.7), false, 0.1)
	w.box(Vector3(0.9, 0.85, 0.55), o + Vector3(-1.0, 0.42 + fy, -HD + 0.35), steel)
	w.cylinder(0.12, 0.2, o + Vector3(-1.2, 0.95 + fy, -HD + 0.35), _m(Color(0.85, 0.85, 0.88), 0.2, 0.9), false)
	w.cylinder(0.08, 0.14, o + Vector3(-1.2, 1.12 + fy, -HD + 0.35), _m(Color(0.85, 0.85, 0.88), 0.2, 0.9), false)
	w.cylinder(0.1, 0.18, o + Vector3(-0.8, 0.94 + fy, -HD + 0.35), _m(Color(0.6, 0.6, 0.65), 0.2, 0.9), false)
	w.box(Vector3(2.6, 1.1, 0.04), o + Vector3(1.4, 2.15, -HD + 0.02), _m(Color(0.1, 0.1, 0.11), 0.6), false)
	w.label("KAŞARLI TOST 60\nKARIŞIK TOST 80\nSUCUKLU 90  ·  AYRAN 20\nÇAY 10  ·  SU 10", o + Vector3(1.4, 2.15, -HD + 0.05), 20, Color(1, 0.88, 0.4), 0.0, 1)
	# sol duvar: ayran-içecek dolabı ve su
	for k in 2:
		var fz: = -1.4 + k * 1.0
		w.box(Vector3(0.75, 2.0, 0.9), o + Vector3(-HW + 0.42, 1.0 + fy, fz), _m(Color(0.85, 0.87, 0.9), 0.3, 0.4))
		w.box(Vector3(0.02, 1.7, 0.78), o + Vector3(-HW + 0.8, 1.05 + fy, fz), Tex.emissive_mat(Color(0.8, 0.95, 1.0), 0.75), false)
		for row in 5:
			for b in 4:
				w.cylinder(0.04, 0.18, o + Vector3(-HW + 0.6, 0.45 + fy + row * 0.33, fz - 0.27 + b * 0.18), _m([Color(0.97, 0.97, 0.97), Color(0.6, 0.85, 1.0), Color(0.95, 0.55, 0.1), Color(0.85, 0.12, 0.1)][(row + b) % 4], 0.3), false)
	w.label("AYRAN · SU · MEYVE SUYU", o + Vector3(-HW + 0.82, 2.15, -0.9), 16, Color(0.1, 0.3, 0.6), PI * 0.5, 1)
	# cam kenarı ayakta yeme tezgâhı + 4 tabure, peçetelik
	w.box(Vector3(3.6, 0.05, 0.4), o + Vector3(2.6, 1.05 + fy, HD - 0.35), wood, false)
	for k in 4:
		var sx: = 1.3 + k * 0.85
		w.cylinder(0.04, 0.7, o + Vector3(sx, 0.35 + fy, HD - 0.85), steel, false)
		w.cylinder(0.18, 0.06, o + Vector3(sx, 0.72 + fy, HD - 0.85), _m(Color(0.75, 0.12, 0.1), 0.4), false)
	for k in 2:
		w.box(Vector3(0.12, 0.12, 0.08), o + Vector3(1.8 + k * 1.6, 1.13 + fy, HD - 0.35), white, false)
	# sağ duvar: dergi/sakız standı, çöp kovası
	w.box(Vector3(0.4, 1.1, 1.0), o + Vector3(HW - 0.3, 0.55 + fy, -1.2), _m(Color(0.75, 0.75, 0.78), 0.4, 0.6))
	for k in 6:
		w.box(Vector3(0.05, 0.2, 0.25), o + Vector3(HW - 0.52, 0.5 + fy + (k % 3) * 0.28, -1.5 + (k / 3) * 0.55), _m([Color(0.9, 0.2, 0.2), Color(0.95, 0.85, 0.2), Color(0.2, 0.5, 0.9)][k % 3], 0.5), false)
	w.cylinder(0.2, 0.55, o + Vector3(HW - 0.4, 0.28 + fy, 1.2), _m(Color(0.2, 0.45, 0.25), 0.5), true)
