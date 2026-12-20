class_name KasaModu
extends Node









const KATMAN: = 1 << 19
const KATMAN_URUN: = 1 << 20
const MENZIL: = 1.7
const BANT: = Vector3(-0.45, 0.965, 0.12)
const OKUYUCU: = Vector3(0.35, 0.99, 0.12)
const POSET: = Vector3(0.72, 0.98, -0.02)
const KAM: = Vector3(0.1, 1.62, -0.72)
const BAK: = Vector3(-0.3, 0.95, 0.15)
const BANKNOT: = [200, 100, 50, 20, 10, 5, 1]

var main: Node
var aktif: = false
var id: = ""
var _xf: = Transform3D.IDENTITY
var _cam: Camera3D
var _eski_cam: Camera3D
var _eski_mouse: = Input.MOUSE_MODE_CAPTURED
var _gizli: Array = []
var _m: IsletmeKisi = null
var _urunler: Array = []
var _toplam: = 0
var _okunan: = 0
var _asama: = ""
var _girilen: = ""
var _verilen: = 0
var _hazir: Array = []
var _hata: = 0
var _sure: = 0.0
var _servis: = 0
var _hover: Node3D = null
var _yaw: = 0.0
var _pitch: = 0.0
var _taban: = Basis.IDENTITY
var _el: Node3D
var _lazer: MeshInstance3D
var _lazer_t: = 0.0
var _tetik: = false
var _nisan: = ""
var _nisan_u: Dictionary = {}
var _arti: ColorRect
var _ipucu: Label
static var _barkod_tex: Array = []
var _beep: AudioStreamWAV
var _buzz: AudioStreamWAV
var _ses: AudioStreamPlayer


var _ui: CanvasLayer
var _ekran: VBoxContainer
var _ekran_toplam: Label
var _bilgi: Label
var _durum: Label
var _odeme: PanelContainer
var _odeme_ic: VBoxContainer
var _sayac: Label

func setup(m: Node) -> void :
	main = m
	process_mode = Node.PROCESS_MODE_ALWAYS
	_beep = _ton(1850.0, 0.075, 0.35, false)
	_buzz = _ton(140.0, 0.22, 0.45, true)
	_ses = AudioStreamPlayer.new()
	add_child(_ses)
	_kur_ui()


func _ton(hz: float, sure: float, vol: float, kare: bool) -> AudioStreamWAV:
	var rate: = 22050
	var n: = int(rate * sure)
	var data: = PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t: = float(i) / rate
		var env: = minf(1.0, minf(t / 0.005, (sure - t) / 0.02))
		var v: = sin(TAU * hz * t)
		if kare:
			v = 1.0 if v > 0.0 else -1.0
		data.encode_s16(i * 2, int(clampf(v * env * vol, -1.0, 1.0) * 32000.0))
	var w: = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	return w

func _cal(s: AudioStreamWAV) -> void :
	_ses.stream = s
	_ses.play()


func gir(p_id: String) -> void :
	if aktif:
		return
	var canli = main.business.get("canli")
	if canli == null or not canli.aktif_mi(p_id):
		main.hud.show_notify("Dükkân şu an çalışmıyor (yaklaş ya da açılış saatini bekle).")
		return
	var xf: Variant = canli.kasa_xf(p_id)
	if xf == null:
		main.hud.show_notify("Bu dükkânda kasa bankosu yok. Tasarım modundan bir kasa koy.")
		return
	id = p_id
	_xf = xf
	aktif = true
	_servis = 0
	_asama = "bekle"
	canli.oyuncu_kasada(id, true)

	var pl: Player = main.player
	pl.frozen = true
	pl.velocity = Vector3.ZERO
	pl.global_position = canli.kasa_noktasi(id) - Vector3(0, 0.95, 0)
	_gizle(pl.model)
	for k in canli.kasiyerler(id):
		_gizle(k)
	_eski_cam = get_viewport().get_camera_3d()
	_cam = Camera3D.new()
	_cam.fov = 64.0
	_cam.near = 0.03
	main.add_child(_cam)
	_cam.global_position = _xf * KAM
	_cam.look_at(_xf * BAK, Vector3.UP)
	_taban = _cam.global_transform.basis
	_yaw = 0.0
	_pitch = 0.0
	_cam.make_current()
	_el_kur()
	_eski_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	main.hud.visible = false
	if main.get("phone") != null:
		main.phone.visible = false
	_ui.visible = true
	_ekran_temizle()
	_yaz_durum("Müşteri bekleniyor... Sıradaki müşteri kasaya gelince ürünlerini banda koyar.")
	_odeme.visible = false
	_arti.visible = true

func cik(sebep: String = "") -> void :
	if not aktif:
		return
	aktif = false
	var canli = main.business.get("canli")
	_urunleri_sil()
	if _m != null and is_instance_valid(_m) and _m.is_ == "oyuncu":
		_m.is_ = "sira"
		_m.veri.erase("oyuncu_dizildi")
	_m = null
	if canli != null:
		canli.oyuncu_kasada(id, false)
	for n in _gizli:
		if is_instance_valid(n):
			n.visible = true
	_gizli.clear()
	var pl: Player = main.player
	if pl != null:
		pl.frozen = false
		pl.global_position = _xf * Vector3(0.35, 0.1, -1.1)
	if is_instance_valid(_cam):
		_cam.queue_free()
	_cam = null
	_el = null
	_lazer = null
	_tetik = false
	if is_instance_valid(_eski_cam):
		_eski_cam.make_current()
	elif main.get("cam") != null and main.cam.get("camera") != null:
		main.cam.camera.make_current()
	Input.mouse_mode = _eski_mouse
	main.hud.visible = true
	if main.get("phone") != null:
		main.phone.visible = true
	_ui.visible = false
	_hover = null
	if _servis > 0:
		main.hud.show_notify("Kasadan çıktın. %d müşteriye hizmet ettin." % _servis)
	elif sebep != "":
		main.hud.show_notify(sebep)

func _gizle(n: Node3D) -> void :
	if n != null and is_instance_valid(n) and n.visible:
		n.visible = false
		_gizli.append(n)



func musteri_geldi(m: IsletmeKisi) -> void :
	if not aktif or _m != null:
		return
	_m = m
	_urunleri_sil()
	_ekran_temizle()
	_toplam = 0
	_okunan = 0
	_hata = 0
	_sure = 0.0
	_girilen = ""
	_hazir.clear()
	_odeme.visible = false
	var b: Dictionary = main.business.get_b(id)
	var tur: String = b["tur"]
	var skus: Array = m.veri["sonuc"]["urunler"]
	var n: = skus.size()
	for i in n:
		var sku: String = skus[i]
		var ud: Array = IsletmeVeri.urun(tur, sku)
		var u: Dictionary = b["urunler"].get(sku, {})
		var fiyat: = int(round(float(u.get("fiyat", ud[2]))))
		var nd: = _urun_dugum(str(ud[4]), ud[5])
		main.add_child(nd)


		var col: = i % 7
		var row: = int(i / 7.0) % 2
		var kat: = int(i / 14.0)
		var x: = -1.02 + col * 0.18 + row * 0.09
		var z: = 0.06 + row * 0.17
		var lp: = Vector3(x, BANT.y + 0.01 + kat * 0.16, z)
		var aci: = randf() * TAU
		var olc: = _olcek(str(ud[4]))
		nd.global_transform = Transform3D((_xf.basis * Basis(Vector3.UP, aci)).scaled(Vector3.ONE * olc), _xf * lp)
		_urunler.append({"node": nd, "sku": sku, "ad": str(ud[0]), "fiyat": fiyat, "durum": "bant", "aci": aci, "olc": olc})
	m.soyle(["Merhaba.", "İyi günler.", "Selamün aleyküm.", "Kolay gelsin."].pick_random(), 1.8)
	_asama = "okut"
	_yaz_durum("Okuyucuyu ürünün BARKODUNA tut ve sol tıkla. Barkod görünmüyorsa sağ tıkla ürünü çevir. (%d ürün)" % n)

func _olcek(model: String) -> float:
	return {"urun_lastik": 0.55, "urun_tv": 0.6, "urun_elektronik": 0.7, "urun_laptop": 0.8, "urun_kafes": 0.8, "urun_mama": 1.0}.get(model, 1.35)

func _urun_dugum(model: String, col: Color) -> Node3D:
	var root: = Node3D.new()
	var mi: = MeshInstance3D.new()
	var mesh: ArrayMesh = IsletmeCanli.urun_mesh(model)
	if mesh == null:
		mesh = IsletmeCanli.mesh("urun_kutu")
	mi.mesh = mesh
	var renk: = StandardMaterial3D.new()
	renk.albedo_color = col
	renk.roughness = 0.5
	if mesh != null:
		if mesh.get_surface_count() <= 1:
			mi.material_override = renk
		else:
			for si in mesh.get_surface_count():
				if mesh.surface_get_material(si) == IsletmeCanli.urun_mat():
					mi.set_surface_override_material(si, renk)
	root.add_child(mi)
	var ab: = AABB(Vector3(-0.08, 0, -0.05), Vector3(0.16, 0.2, 0.1))
	if mesh != null:
		ab = mesh.get_aabb()
	ab.size = ab.size.max(Vector3(0.03, 0.03, 0.03))

	var sb: = StaticBody3D.new()
	sb.collision_layer = KATMAN_URUN
	sb.collision_mask = 0
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = ab.size
	cs.shape = bs
	cs.position = ab.get_center()
	sb.add_child(cs)
	root.add_child(sb)
	root.set_meta("mi", mi)
	_barkod_ekle(root, ab)
	return root


func _barkod_ekle(root: Node3D, ab: AABB) -> void :
	var c: = ab.get_center()
	var h: = ab.size * 0.5
	var yuzler: Array = [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD, Vector3.UP]
	var n: Vector3 = yuzler.pick_random()
	var u_ax: = Vector3.UP if absf(n.y) < 0.5 else Vector3.BACK
	var v_ax: = u_ax.cross(n).normalized()
	var yuz_u: = absf(u_ax.dot(ab.size))
	var yuz_v: = absf(v_ax.dot(ab.size))
	var w: = clampf(yuz_v * 0.8, 0.025, 0.07)
	var hh: = clampf(yuz_u * 0.6, 0.016, 0.04)
	var pos: = c + n * (absf(n.dot(h)) + 0.0025)
	var bas: = Basis(v_ax, u_ax, n)
	var q: = MeshInstance3D.new()
	var qm: = QuadMesh.new()
	qm.size = Vector2(w, hh)
	q.mesh = qm
	var mt: = StandardMaterial3D.new()
	mt.albedo_texture = _barkod_doku()
	mt.roughness = 0.6
	q.material_override = mt
	q.transform = Transform3D(bas, pos)
	root.add_child(q)
	var sb: = StaticBody3D.new()
	sb.collision_layer = KATMAN
	sb.collision_mask = 0
	sb.set_meta("barkod", true)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(w * 1.25, hh * 1.4, 0.012)
	cs.shape = bs
	sb.add_child(cs)
	sb.transform = Transform3D(bas, pos)
	root.add_child(sb)
	root.set_meta("barkod_n", n)
	root.set_meta("barkod_p", pos)

static func _barkod_doku() -> Texture2D:
	if _barkod_tex.size() < 4:
		var img: = Image.create(160, 96, false, Image.FORMAT_RGB8)
		img.fill(Color.WHITE)
		var x: = 10
		while x < 150:
			var bw: = randi_range(1, 4)
			if randf() < 0.55:
				img.fill_rect(Rect2i(x, 8, bw, 66), Color.BLACK)
			x += bw + randi_range(1, 3)
		for k in 13:
			img.fill_rect(Rect2i(12 + k * 11, 78, 7, 10), Color(0.15, 0.15, 0.15))
		_barkod_tex.append(ImageTexture.create_from_image(img))
	return _barkod_tex.pick_random()

func _urunleri_sil() -> void :
	for u in _urunler:
		if is_instance_valid(u["node"]):
			(u["node"] as Node).queue_free()
	_urunler.clear()


func _okut(u: Dictionary) -> void :
	if u["durum"] != "bant":
		return
	u["durum"] = "ucuyor"
	var nd: Node3D = u["node"]
	var tw: = create_tween()
	tw.tween_property(nd, "global_position", _xf * (OKUYUCU + Vector3(0, 0.05, 0)), 0.16).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_okundu.bind(u))
	var yig: = _xf * (POSET + Vector3(randf_range(-0.12, 0.12), 0.0 + (_okunan % 4) * 0.02, randf_range(-0.1, 0.1)))
	tw.tween_property(nd, "global_position", yig, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_okuma_bitti_mi)

func _okundu(u: Dictionary) -> void :
	if u["durum"] != "ucuyor" or not aktif:
		return
	_cal(_beep)
	_okunan += 1
	_toplam += int(u["fiyat"])
	_ekran_satir(str(u["ad"]), int(u["fiyat"]))
	u["durum"] = "okundu"


func _cevir(u: Dictionary) -> void :
	if u["durum"] != "bant" or bool(u.get("donuyor", false)):
		return
	u["donuyor"] = true
	var a0: float = u["aci"]
	var tw: = create_tween()
	tw.tween_method(_aci_uygula.bind(u), a0, a0 + PI / 2.0, 0.18).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_donus_bitti.bind(u))
	Sfx.play("click", -16.0, 0.8)

func _donus_bitti(u: Dictionary) -> void :
	u["donuyor"] = false

func _aci_uygula(a: float, u: Dictionary) -> void :
	if u["durum"] != "bant" or not is_instance_valid(u["node"]):
		return
	u["aci"] = a
	var nd: Node3D = u["node"]
	nd.global_transform = Transform3D((_xf.basis * Basis(Vector3.UP, a)).scaled(Vector3.ONE * float(u["olc"])), nd.global_position)


func _el_kur() -> void :

	_el = Node3D.new()
	_cam.add_child(_el)
	_el.position = Vector3(0.2, -0.17, -0.36)
	_el.rotation = Vector3(0.05, -0.1, 0.0)
	var siyah: = _mat(Color(0.06, 0.065, 0.07), 0.35)
	var gri: = _mat(Color(0.2, 0.21, 0.23), 0.5)
	_parca(_el, gri, Vector3(0.0, 0.0, -0.03), Vector3(0.055, 0.05, 0.13), Vector3.ZERO)
	_parca(_el, siyah, Vector3(0.0, 0.006, -0.1), Vector3(0.07, 0.065, 0.035), Vector3.ZERO)
	_parca(_el, siyah, Vector3(0.0, -0.07, 0.03), Vector3(0.042, 0.11, 0.045), Vector3(-0.35, 0, 0))
	_parca(_el, _mat(Color(0.95, 0.75, 0.1), 0.4), Vector3(0.0, -0.035, -0.02), Vector3(0.016, 0.03, 0.016), Vector3(-0.2, 0, 0))
	_parca(_el, siyah, Vector3(0.0, -0.13, 0.05), Vector3(0.012, 0.04, 0.012), Vector3.ZERO)
	var cam_m: = _mat(Color(0.6, 0.02, 0.02), 0.1)
	cam_m.emission_enabled = true
	cam_m.emission = Color(1.0, 0.05, 0.03)
	cam_m.emission_energy_multiplier = 0.4
	_el.set_meta("cam_m", cam_m)
	_parca(_el, cam_m, Vector3(0.0, 0.006, -0.118), Vector3(0.056, 0.048, 0.002), Vector3.ZERO)
	_parca(_el, _mat(Color(0.2, 1.0, 0.4), 0.3), Vector3(0.0, 0.027, 0.0), Vector3(0.008, 0.002, 0.008), Vector3.ZERO)
	_lazer = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(0.0035, 0.0035, 1.0)
	_lazer.mesh = bm
	_lazer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lm: = StandardMaterial3D.new()
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lm.albedo_color = Color(1.0, 0.1, 0.08)
	_lazer.material_override = lm
	_lazer.visible = false
	_cam.add_child(_lazer)

func _mat(c: Color, r: float) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = r
	return m

func _parca(ust: Node3D, m: Material, p: Vector3, sz: Vector3, rot: Vector3) -> void :
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = m
	mi.position = p
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ust.add_child(mi)


func _uc() -> Vector3:
	if _el == null:
		return Vector3(0.2, -0.16, -0.48)
	return _el.transform * Vector3(0.0, 0.006, -0.12)

func _kamera_guncelle() -> void :
	if _cam == null:
		return
	_cam.global_transform.basis = _taban * Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, _pitch)


func touch_bak(rel: Vector2) -> void :
	if _cam == null or _asama in ["kart", "nakit"]:
		return
	var sens: = 0.0035 * float(Settings.get_v("mouse_sens"))
	_yaw = clampf(_yaw - rel.x * sens, -1.9, 1.9)
	_pitch = clampf(_pitch - rel.y * sens, -1.25, 0.7)
	_kamera_guncelle()


func touch_cevir() -> void :
	if _asama != "okut":
		return
	_nisan_guncelle()
	if not _nisan_u.is_empty():
		_cevir(_nisan_u)

func odemede() -> bool:
	return _asama in ["kart", "nakit"]


func bak(p: Vector3) -> void :
	if _cam == null:
		return
	var d: = (_taban.inverse() * (p - _cam.global_position)).normalized()
	_yaw = clampf(atan2( - d.x, - d.z), -1.9, 1.9)
	_pitch = clampf(asin(clampf(d.y, -1.0, 1.0)), -1.25, 0.7)
	_kamera_guncelle()


func _nisan_guncelle() -> void :
	_nisan = ""
	_nisan_u = {}
	if _cam == null:
		return
	var from: = _cam.global_position
	var dir: = - _cam.global_transform.basis.z
	var q: = PhysicsRayQueryParameters3D.create(from, from + dir * 4.0, KATMAN | KATMAN_URUN)
	var r: = _cam.get_world_3d().direct_space_state.intersect_ray(q)
	if r.is_empty():
		return
	var c: Node = r["collider"]
	if c == null or c.get_parent() == null:
		return
	var u: = _bul(c.get_parent() as Node3D)
	if u.is_empty() or u["durum"] != "bant":
		return
	_nisan_u = u
	var mesafe: = from.distance_to(r["position"])
	if c.has_meta("barkod"):

		var nd: Node3D = u["node"]
		var nw: Vector3 = (nd.global_transform.basis * (nd.get_meta("barkod_n") as Vector3)).normalized()
		if nw.dot( - dir) < 0.1:
			_nisan = "urun"
		elif mesafe > MENZIL:
			_nisan = "uzak"
		else:
			_nisan = "barkod"
	else:
		_nisan = "urun"


func tetik() -> void :
	if _asama != "okut" or _cam == null:
		return
	_lazer_t = 0.18
	_nisan_guncelle()
	if _nisan == "barkod":
		_okut(_nisan_u)
	elif _nisan == "urun":
		_cal(_buzz)
		_ipucu_yaz("Barkod görünmüyor: ürünü sağ tıkla çevir ya da barkodlu yüze nişan al.")
	elif _nisan == "uzak":
		_ipucu_yaz("Çok uzak, okuyucuyu barkoda yaklaştır.")

func _ipucu_yaz(t: String) -> void :
	if _ipucu != null:
		_ipucu.text = t
		_ipucu.modulate.a = 1.0

func _okuma_bitti_mi() -> void :
	if _asama != "okut":
		return
	for u in _urunler:
		if u["durum"] != "okundu":
			return

	if randf() < 0.55:
		_asama = "kart"
		_girilen = ""
		if is_instance_valid(_m):
			_m.soyle("Kartla ödeyeceğim.", 2.0)
		_yaz_durum("Kartla ödeme: POS'a toplam tutarı gir ve Onayla (klavyeden rakam + Enter da olur).")
	else:
		_asama = "nakit"
		_verilen = _nakit_ver(_toplam)
		_hazir.clear()
		if is_instance_valid(_m):
			_m.soyle("Buyrun, %d ₺." % _verilen, 2.2)
		_yaz_durum("Nakit: müşteri %d ₺ verdi. Para üstünü çekmeceden hazırla ve Ver'e bas." % _verilen)
	_odeme_kur()


func _nakit_ver(t: int) -> int:
	var aday: Array = []
	for adim: int in [5, 10, 20, 50, 100, 200]:
		var v: int = int(ceil(float(t) / adim)) * adim
		if v >= t and not aday.has(v):
			aday.append(v)
	aday.sort()
	if randf() < 0.15:
		return t
	return aday[mini(aday.size() - 1, randi() % 3)]


func _odeme_kur() -> void :
	for c in _odeme_ic.get_children():
		c.queue_free()
	_odeme.visible = true
	if _asama == "kart":
		var ust: = _lbl("POS · KART İLE ÖDEME", 18, Color(0.55, 0.85, 1.0))
		_odeme_ic.add_child(ust)
		_sayac = _lbl("Tutar: 0 ₺", 30, Color(1, 1, 1))
		_odeme_ic.add_child(_sayac)
		var g: = GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 6)
		g.add_theme_constant_override("v_separation", 6)
		_odeme_ic.add_child(g)
		for t in ["7", "8", "9", "4", "5", "6", "1", "2", "3", "⌫", "0", "C"]:
			var tt: String = t
			g.add_child(_dugme(tt, func(): _tus(tt), Vector2(78, 44)))
		_odeme_ic.add_child(_dugme("Onayla ✓", _kart_onay, Vector2(246, 48), true))
		_sayac_yaz()
	elif _asama == "nakit":
		_odeme_ic.add_child(_lbl("NAKİT · PARA ÜSTÜ", 18, Color(0.6, 1.0, 0.6)))
		_odeme_ic.add_child(_lbl("Toplam %d ₺ · Verilen %d ₺" % [_toplam, _verilen], 18, Color(1, 1, 1)))
		_sayac = _lbl("", 18, Color(1, 0.85, 0.35))
		_sayac.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_odeme_ic.add_child(_sayac)
		var g: = GridContainer.new()
		g.columns = 4
		g.add_theme_constant_override("h_separation", 6)
		g.add_theme_constant_override("v_separation", 6)
		_odeme_ic.add_child(g)
		for bn in BANKNOT:
			var v: int = bn
			g.add_child(_dugme("%d ₺" % v, func(): _para_ekle(v), Vector2(70, 50)))
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		_odeme_ic.add_child(h)
		h.add_child(_dugme("Geri al", _para_geri, Vector2(80, 48)))
		h.add_child(_dugme("Sıfırla", _para_sifirla, Vector2(80, 48)))
		h.add_child(_dugme("Ver ✓", _nakit_onay, Vector2(80, 48), true))
		_sayac_yaz()

func _sayac_yaz() -> void :
	if _sayac == null or not is_instance_valid(_sayac):
		return
	if _asama == "kart":
		_sayac.text = "Tutar: %s ₺" % (_girilen if _girilen != "" else "0")
	elif _asama == "nakit":
		var hz: = 0
		for v in _hazir:
			hz += int(v)
		_sayac.text = "Para üstü: %d ₺ · Hazırlanan: %d ₺" % [_verilen - _toplam, hz]

func _tus(t: String) -> void :
	if _asama != "kart":
		return
	if t == "⌫":
		_girilen = _girilen.substr(0, maxi(0, _girilen.length() - 1))
	elif t == "C":
		_girilen = ""
	elif _girilen.length() < 7:
		if not (_girilen == "" and t == "0"):
			_girilen += t
	_cal_tik()
	_sayac_yaz()

func _cal_tik() -> void :
	Sfx.play("click", -14.0, 1.4)

func _kart_onay() -> void :
	if _asama != "kart":
		return
	if _girilen.is_valid_int() and int(_girilen) == _toplam:
		_cal(_beep)
		_tamam("Ödeme onaylandı. Fişiniz, iyi günler.")
	else:
		_hatali("Tutar yanlış girildi! Ekrandaki toplam: %d ₺" % _toplam)
		_girilen = ""
		_sayac_yaz()

func _para_ekle(v: int) -> void :
	if _asama != "nakit":
		return
	_hazir.append(v)
	_cal_tik()
	_sayac_yaz()

func _para_sifirla() -> void :
	_hazir.clear()
	_sayac_yaz()

func _para_geri() -> void :
	if _asama != "nakit" or _hazir.is_empty():
		return
	_hazir.pop_back()
	_sayac_yaz()

func _nakit_onay() -> void :
	if _asama != "nakit":
		return
	var hz: = 0
	for v in _hazir:
		hz += int(v)
	var gereken: = _verilen - _toplam
	if hz == gereken:
		Sfx.play("cash", -8.0, 1.0)
		_tamam("Para üstünüz, iyi günler." if gereken > 0 else "Tam para, sağ olun.")
	elif hz > gereken:
		_hatali("Fazla para üstü veriyorsun! Gereken: %d ₺" % gereken)
	else:
		_hatali("Para üstü eksik! Gereken: %d ₺" % gereken)

func _hatali(s: String) -> void :
	_hata += 1
	_cal(_buzz)
	_yaz_durum(s, true)
	if is_instance_valid(_m) and _hata == 2:
		_m.soyle(["Bir dakika, yanlış oldu galiba?", "Hesapta bir hata var."].pick_random(), 2.0)

func _tamam(soz: String) -> void :
	_asama = "bitti"
	_odeme.visible = false
	var canli = main.business.get("canli")
	var b: Dictionary = main.business.get_b(id)

	if not b.is_empty():
		var dm: = (0.6 if _sure < 6.0 + _okunan * 1.2 else 0.25) - 0.5 * _hata
		b["memnun"] = clampf(float(b.get("memnun", 55.0)) + dm, 0.0, 100.0)
	_servis += 1
	var m: = _m
	_m = null
	_urunleri_sil()
	if canli != null and is_instance_valid(m):
		m.veri["sonuc"]["tutar"] = float(_toplam)
		canli.oyuncu_odedi(id, m)
	_yaz_durum("Sen: \"%s\"  ·  Satış tamam (+%d ₺). Sıradaki müşteri bekleniyor... · Kasada %d müşteri" % [soz, _toplam, _servis])


func _process(delta: float) -> void :
	if not aktif:
		return
	var canli = main.business.get("canli")
	if canli == null or not canli.aktif_mi(id) or main.business.get_b(id).is_empty():
		cik("Dükkân kapandı, kasadan çıktın.")
		return
	if _m != null and not is_instance_valid(_m):
		_m = null
		_urunleri_sil()
		_asama = "bekle"
		_odeme.visible = false
	if _asama in ["okut", "kart", "nakit"]:
		_sure += delta

	var odemede: = _asama in ["kart", "nakit"]
	var istenen: = Input.MOUSE_MODE_VISIBLE if (odemede or Settings.dokunmatik_aktif()) else Input.MOUSE_MODE_CAPTURED
	if Input.mouse_mode != istenen and DisplayServer.window_is_focused():
		Input.mouse_mode = istenen
	_arti.visible = not odemede
	if _el != null:
		_el.visible = not odemede
	if _asama == "okut":
		_nisan_guncelle()
		if _tetik and _nisan == "barkod":
			_lazer_t = maxf(_lazer_t, 0.12)
			_okut(_nisan_u)
	else:
		_nisan = ""
	_arti.color = {"barkod": Color(0.3, 1.0, 0.4), "urun": Color(1.0, 0.75, 0.2), "uzak": Color(1.0, 0.4, 0.3)}.get(_nisan, Color(1, 1, 1, 0.85))
	_lazer_ciz(delta)
	if _ipucu != null and _ipucu.modulate.a > 0.0:
		_ipucu.modulate.a = maxf(0.0, _ipucu.modulate.a - delta * 0.35)

func _lazer_ciz(delta: float) -> void :
	if _lazer == null or _cam == null:
		return
	_lazer_t -= delta
	var acik: = (_tetik or _lazer_t > 0.0) and _asama == "okut"
	_lazer.visible = acik
	if _el != null and _el.has_meta("cam_m"):
		(_el.get_meta("cam_m") as StandardMaterial3D).emission_energy_multiplier = 4.0 if acik else 0.4
	if not acik:
		return
	var from: = _cam.global_position
	var dir: = - _cam.global_transform.basis.z
	var q: = PhysicsRayQueryParameters3D.create(from, from + dir * 4.0, KATMAN | KATMAN_URUN | 1)
	var r: = _cam.get_world_3d().direct_space_state.intersect_ray(q)
	var hedef_w: Vector3 = from + dir * 1.5
	if not r.is_empty():
		hedef_w = r["position"]
	var a: = _uc()
	var b: = _cam.global_transform.affine_inverse() * hedef_w
	var L: = maxf(0.01, a.distance_to(b))
	_lazer.transform = Transform3D(Basis.looking_at((b - a).normalized(), Vector3.UP).scaled(Vector3(1, 1, L)), (a + b) * 0.5)

func _isin_eski(pos: Vector2) -> Node3D:
	if _cam == null:
		return null
	var from: = _cam.project_ray_origin(pos)
	var to: = from + _cam.project_ray_normal(pos) * 8.0
	var q: = PhysicsRayQueryParameters3D.create(from, to, KATMAN)
	q.collide_with_areas = false
	var r: = _cam.get_world_3d().direct_space_state.intersect_ray(q)
	if r.is_empty():
		return null
	var c: Node = r["collider"]
	if c == null:
		return null
	return c.get_parent() as Node3D

func _hover_guncelle() -> void :
	var h: Node3D = null
	if _asama == "okut":
		h = _isin_eski(get_viewport().get_mouse_position())
	if h == _hover:
		return
	if _hover != null and is_instance_valid(_hover):
		(_hover.get_meta("mi") as MeshInstance3D).material_overlay = null
	_hover = h
	if _hover != null:
		var u: = _bul(_hover)
		if u.is_empty() or u["durum"] != "bant":
			_hover = null
			return
		var ov: = StandardMaterial3D.new()
		ov.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ov.albedo_color = Color(1.0, 0.95, 0.4, 0.28)
		ov.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ov.grow = true
		ov.grow_amount = 0.006
		(_hover.get_meta("mi") as MeshInstance3D).material_overlay = ov

func _bul(nd: Node3D) -> Dictionary:
	for u in _urunler:
		if u["node"] == nd:
			return u
	return {}

func _input(event: InputEvent) -> void :
	if not aktif:
		return
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and _cam != null:
			var sens: = 0.0028 * float(Settings.get_v("mouse_sens"))
			var inv: = -1.0 if bool(Settings.get_v("invert_y")) else 1.0
			_yaw = clampf(_yaw - event.relative.x * sens, -1.9, 1.9)
			_pitch = clampf(_pitch - event.relative.y * sens * inv, -1.25, 0.7)
			_kamera_guncelle()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:

		if _odeme.visible and _odeme.get_global_rect().has_point(event.position):
			return
		_tetik = event.pressed and _asama == "okut"
		if event.pressed:
			tetik()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if _asama == "okut":
			_nisan_guncelle()
			if not _nisan_u.is_empty():
				_cevir(_nisan_u)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = event.physical_keycode
		if kc == KEY_ESCAPE or event.is_action_pressed("interact"):
			cik()
		elif _asama == "kart":
			if kc >= KEY_0 and kc <= KEY_9:
				_tus(str(kc - KEY_0))
			elif kc >= KEY_KP_0 and kc <= KEY_KP_9:
				_tus(str(kc - KEY_KP_0))
			elif kc == KEY_BACKSPACE:
				_tus("⌫")
			elif kc == KEY_ENTER or kc == KEY_KP_ENTER:
				_kart_onay()
		elif _asama == "nakit":
			if kc == KEY_BACKSPACE:
				_para_geri()
			elif kc == KEY_ENTER or kc == KEY_KP_ENTER:
				_nakit_onay()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		if not (_odeme.visible and _odeme.get_global_rect().has_point(event.position)):
			get_viewport().set_input_as_handled()


func _kur_ui() -> void :
	_ui = CanvasLayer.new()
	_ui.layer = 30
	_ui.visible = false
	add_child(_ui)

	var bilgi_p: = _panel(Color(0.05, 0.06, 0.07, 0.82))
	bilgi_p.position = Vector2(20, 20)
	_ui.add_child(bilgi_p)
	var bv: = VBoxContainer.new()
	bilgi_p.add_child(bv)
	bv.add_child(_lbl("KASA", 22, Color(1.0, 0.82, 0.3)))
	_bilgi = _lbl("Fare: etrafa bak\nSol tık: okuyucu tetiği (barkoda nişan al)\nSağ tık: ürünü çevir\nKart: tutarı gir + Enter · Nakit: para üstü\nEsc ya da E: kasadan çık", 15, Color(0.85, 0.87, 0.9))
	bv.add_child(_bilgi)

	var ek: = _panel(Color(0.04, 0.09, 0.16, 0.92))
	ek.anchor_left = 1.0
	ek.anchor_right = 1.0
	ek.offset_left = -330
	ek.offset_right = -20
	ek.offset_top = 20
	_ui.add_child(ek)
	var ev: = VBoxContainer.new()
	ev.custom_minimum_size = Vector2(290, 0)
	ek.add_child(ev)
	ev.add_child(_lbl("KASA EKRANI", 16, Color(0.55, 0.85, 1.0)))
	_ekran = VBoxContainer.new()
	ev.add_child(_ekran)
	ev.add_child(HSeparator.new())
	_ekran_toplam = _lbl("TOPLAM: 0 ₺", 26, Color(1, 1, 1))
	ev.add_child(_ekran_toplam)

	var dp: = _panel(Color(0.05, 0.06, 0.07, 0.85))
	dp.anchor_left = 0.5
	dp.anchor_right = 0.5
	dp.anchor_top = 1.0
	dp.anchor_bottom = 1.0
	dp.offset_left = -420
	dp.offset_right = 420
	dp.offset_top = -64
	dp.offset_bottom = -16
	_ui.add_child(dp)
	_durum = _lbl("", 18, Color(1, 1, 1))
	_durum.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_durum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dp.add_child(_durum)

	_odeme = _panel(Color(0.07, 0.08, 0.1, 0.95))
	_odeme.anchor_left = 1.0
	_odeme.anchor_right = 1.0
	_odeme.offset_left = -350
	_odeme.offset_right = -20
	_odeme.offset_top = 230
	_odeme.visible = false
	_ui.add_child(_odeme)
	_odeme_ic = VBoxContainer.new()
	_odeme_ic.add_theme_constant_override("separation", 8)
	_odeme.add_child(_odeme_ic)

	_arti = ColorRect.new()
	_arti.anchor_left = 0.5
	_arti.anchor_top = 0.5
	_arti.anchor_right = 0.5
	_arti.anchor_bottom = 0.5
	_arti.offset_left = -3
	_arti.offset_top = -3
	_arti.offset_right = 3
	_arti.offset_bottom = 3
	_arti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_arti)
	_ipucu = _lbl("", 17, Color(1.0, 0.85, 0.4))
	_ipucu.anchor_left = 0.5
	_ipucu.anchor_right = 0.5
	_ipucu.anchor_top = 0.5
	_ipucu.anchor_bottom = 0.5
	_ipucu.offset_left = -300
	_ipucu.offset_right = 300
	_ipucu.offset_top = 22
	_ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ipucu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_ipucu)

func _panel(c: Color) -> PanelContainer:
	var p: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", sb)
	return p

func _lbl(t: String, fs: int, c: Color) -> Label:
	var l: = Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", c)
	return l

func _dugme(t: String, cb: Callable, sz: Vector2, ana: bool = false) -> Button:
	var b: = Button.new()
	b.text = t
	b.custom_minimum_size = sz
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 18)
	if ana:
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color(0.15, 0.55, 0.3)
		sb.set_corner_radius_all(6)
		b.add_theme_stylebox_override("normal", sb)
		var sh: = sb.duplicate()
		sh.bg_color = Color(0.2, 0.68, 0.38)
		b.add_theme_stylebox_override("hover", sh)
	b.pressed.connect(cb)
	return b

func _ekran_temizle() -> void :
	for c in _ekran.get_children():
		c.queue_free()
	_ekran_toplam.text = "TOPLAM: 0 ₺"

func _ekran_satir(ad: String, fiyat: int) -> void :
	var h: = HBoxContainer.new()
	var l: = _lbl(ad, 15, Color(0.9, 0.92, 0.95))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	h.add_child(l)
	h.add_child(_lbl("%d ₺" % fiyat, 15, Color(1, 0.9, 0.5)))
	_ekran.add_child(h)
	while _ekran.get_child_count() > 10:
		var c: = _ekran.get_child(0)
		_ekran.remove_child(c)
		c.queue_free()
	_ekran_toplam.text = "TOPLAM: %d ₺" % _toplam

func _yaz_durum(s: String, hata: bool = false) -> void :
	_durum.text = s
	_durum.add_theme_color_override("font_color", Color(1.0, 0.45, 0.4) if hata else Color(1, 1, 1))
