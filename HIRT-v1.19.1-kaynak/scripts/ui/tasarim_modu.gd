class_name TasarimModu
extends CanvasLayer




var main: Node
var biz: Node
var id: = ""
var _root: Control
var _liste: VBoxContainer
var _bilgi: Label
var _cam: Camera3D
var _eski_cam: Camera3D
var _hayalet: Node3D
var _hmat: StandardMaterial3D
var _sec: = ""
var _tasinan: = -1
var _yaw: = 0.0
var _hp: = Vector3.ZERO
var _uygun: = false

func setup(m: Node) -> void :
	main = m
	layer = 61
	process_mode = Node.PROCESS_MODE_ALWAYS
	_kur()
	_root.visible = false

func is_open() -> bool:
	return _root != null and _root.visible

func ac(p_id: String) -> void :
	biz = main.business
	id = p_id
	var b: Dictionary = biz.get_b(id)
	if b.is_empty():
		return
	IsletmeSim.hazirla(b)
	_root.visible = true
	get_tree().paused = true
	main.hud.visible = false
	if main.get("phone") != null:
		main.phone.visible = false
	var s: Dictionary = biz.slot(id)
	_eski_cam = get_viewport().get_camera_3d()
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.size = 9.6
	_cam.near = 0.05
	_cam.far = 20.0
	main.add_child(_cam)
	var o: Vector3 = s["o"]
	_cam.global_position = o + Vector3(0, ShopInteriors.H - 0.08, 0)
	_cam.rotation = Vector3( - PI * 0.5, 0.0 if float(s["facing"]) > 0.0 else PI, 0)
	_cam.make_current()
	_sec = ""
	_tasinan = -1
	_katalog()

func kapat() -> void :
	if not is_open():
		return
	_hayalet_sil()
	if is_instance_valid(_cam):
		_cam.queue_free()
	if is_instance_valid(_eski_cam):
		_eski_cam.make_current()
	_root.visible = false
	main.hud.visible = true
	if main.get("phone") != null:
		main.phone.visible = true
	get_tree().paused = false

func _kur() -> void :
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_root)
	var pan: = PanelContainer.new()
	pan.anchor_top = 0.0
	pan.anchor_bottom = 1.0
	pan.offset_right = 340
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.075, 0.09, 0.95)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	pan.add_theme_stylebox_override("panel", sb)
	_root.add_child(pan)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pan.add_child(v)
	var t: = Label.new()
	t.text = "🛠  Tasarım modu"
	t.add_theme_font_size_override("font_size", 24)
	t.add_theme_color_override("font_color", Color(0.95, 0.5, 0.15))
	v.add_child(t)
	_bilgi = Label.new()
	_bilgi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bilgi.add_theme_font_size_override("font_size", 14)
	_bilgi.add_theme_color_override("font_color", Color(0.75, 0.77, 0.82))
	v.add_child(_bilgi)
	var sc: = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_liste = VBoxContainer.new()
	_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_liste)
	var bit: = Button.new()
	bit.text = "Bitir ve çık"
	bit.custom_minimum_size = Vector2(0, 48)
	bit.pressed.connect( func(): kapat())
	v.add_child(bit)
	_hmat = StandardMaterial3D.new()
	_hmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_hmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hmat.albedo_color = Color(0.2, 1.0, 0.3, 0.45)

func _katalog() -> void :
	for c in _liste.get_children():
		c.queue_free()
	var b: Dictionary = biz.get_b(id)
	_bilgi.text = "Kasa: %d ₺\nSol tık: yerleştir / mobilyayı tutup taşı · R: döndür · Sağ tık: bırak · Del: tutulanı sat (%%50 iade)\nCazibe %.1f · Elektrik %d ₺/gün" % [Game.money, IsletmeSim.cazibe(b), IsletmeSim.elektrik(b)]
	var kat: = ""
	for k in IsletmeVeri.MOBILYA:
		var md: Dictionary = IsletmeVeri.MOBILYA[k]
		if str(md["kat"]) != kat:
			kat = md["kat"]
			var l: = Label.new()
			l.text = kat
			l.add_theme_font_size_override("font_size", 16)
			l.add_theme_color_override("font_color", Color(1.0, 0.82, 0.35))
			_liste.add_child(l)
		var kk: String = k
		var bt: = Button.new()
		var sak: PackedStringArray = []
		for s in md.get("saklama", []):
			sak.append(str(IsletmeVeri.SAKLAMA_AD.get(s, s)))
		bt.text = "%s — %d ₺%s" % [md["ad"], int(md["fiyat"]), ("\n  " + ", ".join(sak) + " · %d adet" % int(md["kap"])) if not sak.is_empty() else ""]
		bt.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bt.toggle_mode = true
		bt.button_pressed = _sec == kk
		bt.add_theme_font_size_override("font_size", 14)
		bt.pressed.connect( func():
			_tasinan = -1
			_sec = kk if _sec != kk else ""
			_yaw = 0.0
			_hayalet_kur(_sec)
			_katalog())
		_liste.add_child(bt)

func _hayalet_kur(tur: String) -> void :
	_hayalet_sil()
	if tur == "":
		return
	_hayalet = Node3D.new()
	var mi: = IsletmeCanli.mesh_inst(tur)
	if mi != null:
		mi.material_override = _hmat
		_hayalet.add_child(mi)
	main.add_child(_hayalet)

func _hayalet_sil() -> void :
	if is_instance_valid(_hayalet):
		_hayalet.queue_free()
	_hayalet = null

func _process(_delta: float) -> void :
	if not is_open() or _cam == null:
		return
	var s: Dictionary = biz.slot(id)
	var mp: = get_viewport().get_mouse_position()
	var ro: = _cam.project_ray_origin(mp)
	var rd: = _cam.project_ray_normal(mp)
	if absf(rd.y) < 0.001:
		return
	var tt: = (0.06 - ro.y) / rd.y
	var wp: = ro + rd * tt
	var f: float = s["facing"]
	var o: Vector3 = s["o"]
	var lp: = Vector3((wp.x - o.x) * f, 0, (wp.z - o.z) * f)
	_hp = Vector3(snappedf(lp.x, IsletmeVeri.IZGARA), 0, snappedf(lp.z, IsletmeVeri.IZGARA))
	var tur: = _sec
	var b: Dictionary = biz.get_b(id)
	if _tasinan >= 0:
		tur = str(b["mobilya"][_tasinan][0])
	if tur == "" or not is_instance_valid(_hayalet):
		return
	var m: = [tur, _hp.x, _hp.z, _yaw]
	_uygun = IsletmeVeri.yer_uygun(b["mobilya"], m, _tasinan)
	_hmat.albedo_color = Color(0.2, 1.0, 0.3, 0.45) if _uygun else Color(1.0, 0.2, 0.15, 0.5)
	_hayalet.global_transform = Transform3D(Basis(Vector3.UP, _yaw + (0.0 if f > 0.0 else PI)), biz._local(s, Vector3(_hp.x, 0.08, _hp.z)))

func _unhandled_input(event: InputEvent) -> void :
	if not is_open():
		return
	var b: Dictionary = biz.get_b(id)
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = (event as InputEventKey).physical_keycode
		if k == KEY_ESCAPE:
			if _sec != "" or _tasinan >= 0:
				_birak()
			else:
				kapat()
			get_viewport().set_input_as_handled()
		elif k == KEY_R:
			_yaw = fposmod(_yaw + PI * 0.5, TAU)
			get_viewport().set_input_as_handled()
		elif (k == KEY_DELETE or k == KEY_BACKSPACE) and _tasinan >= 0:
			var md: Dictionary = IsletmeVeri.mob(str(b["mobilya"][_tasinan][0]))
			var iade: = int(int(md["fiyat"]) * 0.5)
			(b["mobilya"] as Array).remove_at(_tasinan)
			Game.add_money(iade, "Mobilya satışı: " + str(md["ad"]))
			_tasinan = -1
			_hayalet_sil()
			_yeniden()
			main.hud.show_notify("%s satıldı (+%d ₺)." % [md["ad"], iade])
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		var mb: InputEventMouseButton = event
		if mb.position.x < 350:
			return
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_birak()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			_tik(b)
		get_viewport().set_input_as_handled()

func _tik(b: Dictionary) -> void :
	var lst: Array = b["mobilya"]
	if _tasinan >= 0:
		if not _uygun:
			Sfx.play("click", -8.0, 0.6)
			return
		var m: Array = lst[_tasinan]
		m[1] = _hp.x
		m[2] = _hp.z
		m[3] = _yaw
		_tasinan = -1
		_hayalet_sil()
		_yeniden()
		return
	if _sec != "":
		if not _uygun:
			Sfx.play("click", -8.0, 0.6)
			return
		var md: Dictionary = IsletmeVeri.mob(_sec)
		if not Game.spend(int(md["fiyat"]), "Mobilya: " + str(md["ad"])):
			main.hud.show_notify("Paran yetmiyor (%d ₺)." % int(md["fiyat"]))
			return
		lst.append([_sec, _hp.x, _hp.z, _yaw])
		b["yatirim"] = int(b.get("yatirim", 0)) + int(md["fiyat"])
		Sfx.play("cash", -10.0, 1.0)
		_yeniden()
		_hayalet_kur(_sec)
		return

	for i in range(lst.size() - 1, -1, -1):
		if IsletmeVeri.ayak_izi(lst[i]).has_point(Vector2(_hp.x, _hp.z)):
			_tasinan = i
			_yaw = float(lst[i][3])
			_hayalet_kur(str(lst[i][0]))
			main.hud.show_notify("%s tutuldu: yeni yerine tıkla · R döndür · Del sat" % IsletmeVeri.mob(str(lst[i][0]))["ad"])
			return

func _birak() -> void :
	_sec = ""
	_tasinan = -1
	_hayalet_sil()
	_katalog()

func _yeniden() -> void :
	var b: Dictionary = biz.get_b(id)
	IsletmeSim.oto_hedefler(b)

	for sku in b["urunler"]:
		var u: Dictionary = b["urunler"][sku]
		var cap: = IsletmeSim.raf_kap(b, sku)
		if int(u["raf"]) > cap:
			u["depo"] = int(u["depo"]) + int(u["raf"]) - cap
			u["raf"] = cap
	biz._build(id)
	_katalog()
