class_name IsletmeApp
extends CanvasLayer



const C_BG: = Color(0.065, 0.07, 0.085, 0.985)
const C_PANEL: = Color(0.11, 0.115, 0.135)
const C_PANEL2: = Color(0.15, 0.155, 0.18)
const C_ACC: = Color(0.95, 0.5, 0.15)
const C_TXT: = Color(0.93, 0.93, 0.95)
const C_DIM: = Color(0.6, 0.62, 0.68)
const C_OK: = Color(0.35, 0.82, 0.45)
const C_BAD: = Color(0.92, 0.35, 0.3)
const C_GOLD: = Color(1.0, 0.82, 0.35)
const SAYFALAR: = [["ozet", "Özet"], ["urun", "Ürünler & Stok"], ["personel", "Personel"], ["magaza", "Mağaza & Tasarım"], 
	["pazar", "Pazarlama"], ["finans", "Finans"], ["rakip", "Rakipler"], ["yeni", "Yeni dükkân al"]]

var main: Node
var biz: Node
var id: = ""
var sayfa: = "ozet"
var _tur_slot: = ""
var _root: Control
var _icerik: VBoxContainer
var _scroll: ScrollContainer
var _menu: VBoxContainer
var _secici: HBoxContainer
var _para: Label
var _baslik: Label
var _adet: Dictionary = {}
var _t: = 0.0

func setup(m: Node) -> void :
	main = m
	biz = m.business
	layer = 62
	process_mode = Node.PROCESS_MODE_ALWAYS
	_kur()
	_root.visible = false

func is_open() -> bool:
	return _root != null and _root.visible

func ac(p_id: String = "", p_sayfa: String = "") -> void :
	biz = main.business
	var lst: Array = biz.all().keys()
	if p_id != "" and biz.all().has(p_id):
		id = p_id
	elif id == "" or not biz.all().has(id):
		id = lst[0] if not lst.is_empty() else ""
	sayfa = p_sayfa if p_sayfa != "" else ("ozet" if id != "" else "yeni")
	_root.visible = true
	get_tree().paused = true
	_yenile()

func kapat() -> void :
	if not is_open():
		return
	_root.visible = false
	get_tree().paused = false

func _process(delta: float) -> void :
	if not is_open():
		return
	_t -= delta
	if _t <= 0.0:
		_t = 1.0
		_para.text = "Kasa: %s ₺" % _tl(Game.money)

func _unhandled_input(event: InputEvent) -> void :
	if is_open() and event is InputEventKey and event.pressed and (event as InputEventKey).physical_keycode == KEY_ESCAPE:
		kapat()
		get_viewport().set_input_as_handled()


func _kur() -> void :
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var bg: = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)
	var pan: = PanelContainer.new()
	pan.anchor_left = 0.03
	pan.anchor_right = 0.97
	pan.anchor_top = 0.04
	pan.anchor_bottom = 0.96
	pan.add_theme_stylebox_override("panel", _kutu(C_BG, 12, C_ACC.darkened(0.5), 2))
	_root.add_child(pan)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	pan.add_child(v)

	var ust: = PanelContainer.new()
	ust.add_theme_stylebox_override("panel", _kutu(Color(0.09, 0.095, 0.115), 0, Color(0, 0, 0, 0), 0, 14))
	v.add_child(ust)
	var uh: = HBoxContainer.new()
	uh.add_theme_constant_override("separation", 14)
	ust.add_child(uh)
	var logo: = _lbl("◆ HIRT HOLDING", 22, C_ACC)
	uh.add_child(logo)
	_baslik = _lbl("İşletme Yönetimi", 20, C_TXT)
	uh.add_child(_baslik)
	_secici = HBoxContainer.new()
	_secici.add_theme_constant_override("separation", 6)
	_secici.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	uh.add_child(_secici)
	_para = _lbl("", 20, C_OK)
	uh.add_child(_para)
	var x: = _btn("✕  Kapat", func(): kapat())
	uh.add_child(x)

	var gh: = HBoxContainer.new()
	gh.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gh.add_theme_constant_override("separation", 0)
	v.add_child(gh)
	var sol: = PanelContainer.new()
	sol.custom_minimum_size = Vector2(230, 0)
	sol.add_theme_stylebox_override("panel", _kutu(Color(0.085, 0.09, 0.105), 0, Color(0, 0, 0, 0), 0, 10))
	gh.add_child(sol)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 4)
	sol.add_child(_menu)
	var mg: = MarginContainer.new()
	mg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for s in ["left", "right", "top", "bottom"]:
		mg.add_theme_constant_override("margin_" + s, 16)
	gh.add_child(mg)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mg.add_child(_scroll)
	_icerik = VBoxContainer.new()
	_icerik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_icerik.add_theme_constant_override("separation", 12)
	_scroll.add_child(_icerik)

func _yenile() -> void :
	_para.text = "Kasa: %s ₺" % _tl(Game.money)
	for c in _secici.get_children():
		c.queue_free()
	for k in biz.all().keys():
		var kk: String = k
		var b0: Dictionary = biz.get_b(kk)
		var bt: = _btn(str(b0["ad"]), func():
			id = kk
			if sayfa == "yeni":
				sayfa = "ozet"
			_yenile())
		bt.toggle_mode = true
		bt.button_pressed = kk == id
		_secici.add_child(bt)
	for c in _menu.get_children():
		c.queue_free()
	for s in SAYFALAR:
		var key: String = s[0]
		if id == "" and key != "yeni":
			continue
		var b: = _btn(str(s[1]), func():
			sayfa = key
			_yenile())
		b.toggle_mode = true
		b.button_pressed = key == sayfa
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 48)
		_menu.add_child(b)
	for c in _icerik.get_children():
		_icerik.remove_child(c)
		c.queue_free()
	var bb: Dictionary = biz.get_b(id) if id != "" else {}
	if not bb.is_empty():
		IsletmeSim.hazirla(bb)
		_baslik.text = "%s · %s · %s" % [bb["ad"], Business.TYPES[str(bb["tur"])]["ad"], biz.place_name(id)]
	else:
		_baslik.text = "İşletme Yönetimi"
	match sayfa:
		"ozet": _s_ozet(bb)
		"urun": _s_urun(bb)
		"personel": _s_personel(bb)
		"magaza": _s_magaza(bb)
		"pazar": _s_pazar(bb)
		"finans": _s_finans(bb)
		"rakip": _s_rakip(bb)
		"yeni": _s_yeni()
		"tursec": _s_tursec()

func _msg(s: String) -> void :
	main.hud.show_notify(s)
	_yenile()


func _s_ozet(b: Dictionary) -> void :
	var bg: Dictionary = b["bugun"]
	var hist: Array = b.get("gecmis", [])
	var dun: Dictionary = hist[hist.size() - 1] if not hist.is_empty() else {}
	var pz: = IsletmeSim.pazar(b, Game.day)
	var acik: bool = biz.is_open_now(id)
	_baslik2("Bugün · %s · %02d:%02d" % ["AÇIK" if acik else "KAPALI", int(Game.day_time), int(fmod(Game.day_time, 1.0) * 60.0)])
	var row: = _kartlar([
		["Bugün ciro", "%s ₺" % _tl(float(bg["ciro"])), C_GOLD], 
		["Müşteri", "%d" % int(bg["musteri"]), C_TXT], 
		["Satılan ürün", "%d" % int(bg["satilan"]), C_TXT], 
		["Bulunamayan", "%d" % int(bg["kayip"]), C_BAD if int(bg["kayip"]) > 0 else C_DIM], 
		["Memnuniyet", "%d / 100" % int(float(b.get("memnun", 55))), _renk_puan(float(b.get("memnun", 55)))], 
		["Pazar payı", "%%%d" % int(round(float(pz["pay"]) * 100.0)), C_ACC], 
		["Dün net", ("%s%s ₺" % ["+" if int(dun.get("net", 0)) >= 0 else "", _tl(int(dun.get("net", 0)))]) if not dun.is_empty() else "—", C_OK if int(dun.get("net", 0)) >= 0 else C_BAD]])
	_icerik.add_child(row)

	var uy: PackedStringArray = []
	var bos_urun: PackedStringArray = []
	for sku in b["urunler"]:
		var u: Dictionary = b["urunler"][sku]
		if int(u["raf"]) <= 0:
			bos_urun.append(str(IsletmeVeri.urun(str(b["tur"]), sku)[0]))
		if IsletmeSim.raf_kap(b, sku) <= 0:
			uy.append("%s için uygun raf yok (%s gerekli)." % [IsletmeVeri.urun(str(b["tur"]), sku)[0], IsletmeVeri.SAKLAMA_AD.get(str(IsletmeVeri.urun(str(b["tur"]), sku)[3][0]), "")])
	if not bos_urun.is_empty():
		uy.append("Rafta biten ürünler: " + ", ".join(bos_urun.slice(0, 6)) + ("…" if bos_urun.size() > 6 else ""))
	if (b.get("calisanlar", []) as Array).is_empty():
		uy.append("Çalışan yok — dükkân açılmaz. Personel sayfasından işe al.")
	elif biz.duty_count(b, "Kasa") == 0:
		uy.append("Kasada görevli yok: kuyruk oluşur, müşteri kaçar.")
	if IsletmeSim.kasa_sayisi(b) == 0:
		uy.append("Dükkânda kasa bankosu yok! Mağaza & Tasarım'dan bir kasa yerleştir.")
	if IsletmeSim.depo_dolu(b) > IsletmeSim.depo_kap(b) * 0.9:
		uy.append("Depo neredeyse dolu (%d / %d)." % [IsletmeSim.depo_dolu(b), IsletmeSim.depo_kap(b)])
	if int(bg["kuyruk"]) > 0:
		uy.append("Bugün %d müşteri kasa kuyruğu yüzünden alışveriş yapmadan çıktı." % int(bg["kuyruk"]))
	if not uy.is_empty():
		var p: = _panel()
		var vv: = VBoxContainer.new()
		p.add_child(vv)
		vv.add_child(_lbl("⚠  Dikkat", 18, C_BAD))
		for s in uy:
			var l: = _lbl("• " + s, 15, C_TXT)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vv.add_child(l)
		_icerik.add_child(p)

	var gh: = HBoxContainer.new()
	gh.add_theme_constant_override("separation", 12)
	_icerik.add_child(gh)
	var g1: = IsletmeGrafik.new("cizgi", 240)
	var ciro: = PackedFloat32Array()
	var net: = PackedFloat32Array()
	var et: Array = []
	for r in hist.slice(maxi(0, hist.size() - 14)):
		ciro.append(float(r["ciro"]))
		net.append(float(r["net"]))
		et.append("G%d" % (int(r["gun"]) + 1))
	g1.ayarla([["Ciro", C_GOLD, ciro], ["Net kâr", C_OK, net]], et, "Son 14 gün")
	gh.add_child(g1)
	var g2: = IsletmeGrafik.new("sutun", 240)
	var hs: = PackedFloat32Array()
	var he: Array = []
	for h in range(8, 22):
		hs.append(float((bg["saat"] as Dictionary).get(str(h), 0.0)))
		he.append(str(h))
	g2.ayarla([["Saatlik ciro", C_ACC, hs]], he, "Bugün saat saat")
	gh.add_child(g2)

	var bil: Dictionary = b.get("memnun_bil", {})
	if not bil.is_empty():
		var g3: = IsletmeGrafik.new("pay", 190)
		var ss: Array = []
		var mx: = {"stok": 30.0, "fiyat": 30.0, "kuyruk": 15.0, "hizmet": 15.0, "ortam": 12.0, "tedarik": 12.0}
		var ad: = {"stok": "Ürün bulunurluğu", "fiyat": "Fiyat algısı", "kuyruk": "Kasa hızı", "hizmet": "Personel hizmeti", "ortam": "Dükkân ortamı", "tedarik": "Ürün kalitesi"}
		for k in ["stok", "fiyat", "kuyruk", "hizmet", "ortam", "tedarik"]:
			if bil.has(k):
				ss.append([ad[k], _renk_puan(float(bil[k]) / float(mx[k]) * 100.0), PackedFloat32Array([clampf(float(bil[k]) / float(mx[k]), 0.0, 1.0)])])
		g3.ayarla(ss, [], "Memnuniyetin kaynakları (dünkü)")
		_icerik.add_child(g3)

	var hh: = HBoxContainer.new()
	hh.add_theme_constant_override("separation", 8)
	hh.add_child(_btn("Dükkânı geçici kapat" if not bool(b.get("kapali", false)) else "Dükkânı aç", func(): _msg(biz.toggle_closed(id))))
	hh.add_child(_btn("Otomatik sipariş: %s" % ("AÇIK" if bool(b.get("oto_siparis", true)) else "KAPALI"), func(): _msg(biz.toggle_auto_order(id))))
	hh.add_child(_btn("Haritada göster", func():
		biz.mark(id)
		kapat()))
	_icerik.add_child(hh)
	var lp: = _panel()
	var lv: = VBoxContainer.new()
	lp.add_child(lv)
	lv.add_child(_lbl("Olay günlüğü", 17, C_TXT))
	var lg: Array = b.get("olaylar", [])
	for e in lg.slice(maxi(0, lg.size() - 10)):
		var l2: = _lbl("Gün %d · %s" % [int(e[0]) + 1, e[1]], 14, C_DIM)
		l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lv.add_child(l2)
	_icerik.add_child(lp)


func _s_urun(b: Dictionary) -> void :
	var tur: String = b["tur"]
	_baslik2("Ürünler, raflar ve depo")
	var ust: = HBoxContainer.new()
	ust.add_theme_constant_override("separation", 8)
	ust.add_child(_lbl("Depo: %d / %d   ·   Yolda: %d   ·   Fiyat endeksi: %%%d" % [IsletmeSim.depo_dolu(b), IsletmeSim.depo_kap(b), IsletmeSim._yolda_top(b), int(round(IsletmeSim.fiyat_endeksi(b) * 100.0))], 15, C_DIM))
	_icerik.add_child(ust)
	var tb: = HBoxContainer.new()
	tb.add_theme_constant_override("separation", 6)
	tb.add_child(_lbl("Tedarikçi:", 15, C_TXT))
	for sup in Business.SUPPLIERS:
		var su: String = sup
		var bt: = _btn("%s (%%%d)" % [Business.SUPPLIERS[su]["ad"], int(Business.SUPPLIERS[su]["carpan"] * 100)], func(): _msg(biz.set_supplier(id, su)))
		bt.toggle_mode = true
		bt.button_pressed = str(b.get("tedarikci", "normal")) == su
		bt.tooltip_text = str(Business.SUPPLIERS[su]["aciklama"])
		tb.add_child(bt)
	_icerik.add_child(tb)
	var tb2: = HBoxContainer.new()
	tb2.add_theme_constant_override("separation", 6)
	tb2.add_child(_btn("Hepsini hedef stoğa tamamla", func(): _toplu_siparis(b)))
	tb2.add_child(_btn("Fiyatları piyasaya eşitle", func():
		for sku in b["urunler"]:
			b["urunler"][sku]["fiyat"] = int(IsletmeVeri.urun(tur, sku)[2])
		_msg("Bütün fiyatlar piyasa fiyatına çekildi.")))
	tb2.add_child(_btn("Hepsine %5 indirim", func(): _hepsi_fiyat(b, 0.95)))
	tb2.add_child(_btn("Hepsine %5 zam", func(): _hepsi_fiyat(b, 1.05)))
	_icerik.add_child(tb2)

	var g: = GridContainer.new()
	g.columns = 10
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 6)
	for h in ["Ürün", "Raf", "Depo", "Yolda", "Alış", "Satış fiyatı", "Kâr payı", "Dün satış", "Oto", "Sipariş"]:
		g.add_child(_lbl(h, 14, C_ACC))
	var dun: Dictionary = b.get("urun_dun", {})
	for sku in b["urunler"]:
		var sk: String = sku
		var u: Dictionary = b["urunler"][sku]
		var d: Array = IsletmeVeri.urun(tur, sku)
		var cap: = IsletmeSim.raf_kap(b, sku)
		g.add_child(_lbl(str(d[0]) + ("  ❄" if "soguk" in d[3] or "donuk" in d[3] else ""), 15, C_TXT))
		var rl: = _lbl("%d / %d" % [int(u["raf"]), cap] if cap > 0 else "raf yok", 15, C_BAD if int(u["raf"]) == 0 or cap == 0 else C_TXT)
		g.add_child(rl)
		g.add_child(_lbl(str(int(u["depo"])), 15, C_TXT))
		g.add_child(_lbl(str(IsletmeSim.yolda(b, sku)), 15, C_DIM))
		g.add_child(_lbl("%s ₺" % _tl(float(u["maliyet"])), 15, C_DIM))
		var fh: = HBoxContainer.new()
		fh.add_child(_kbtn("−", func():
			u["fiyat"] = maxi(1, int(round(float(u["fiyat"]) * 0.95)))
			_yenile()))
		var oran: = float(u["fiyat"]) / float(d[2])
		fh.add_child(_lbl(" %s ₺ " % _tl(int(u["fiyat"])), 15, C_BAD if oran > 1.2 else (C_OK if oran < 0.95 else C_TXT)))
		fh.add_child(_kbtn("+", func():
			u["fiyat"] = int(round(float(u["fiyat"]) * 1.05)) + 1
			_yenile()))
		g.add_child(fh)
		var marj: = (float(u["fiyat"]) - float(u["maliyet"])) / maxf(1.0, float(u["fiyat"]))
		g.add_child(_lbl("%%%d" % int(round(marj * 100.0)), 15, C_OK if marj > 0.25 else (C_BAD if marj < 0.05 else C_TXT)))
		g.add_child(_lbl(str(int(dun.get(sku, 0))), 15, C_TXT))
		var ob: = CheckBox.new()
		ob.button_pressed = bool(u.get("oto", true))
		ob.toggled.connect( func(v): u["oto"] = v)
		g.add_child(ob)
		var sh: = HBoxContainer.new()
		var adet: int = int(_adet.get(sk, maxi(6, int(u["hedef"]) - int(u["depo"]) - int(u["raf"]))))
		_adet[sk] = adet
		sh.add_child(_kbtn("−", func():
			_adet[sk] = maxi(1, int(_adet[sk]) - (10 if int(_adet[sk]) > 20 else 2))
			_yenile()))
		sh.add_child(_lbl(" %d " % adet, 15, C_TXT))
		sh.add_child(_kbtn("+", func():
			_adet[sk] = int(_adet[sk]) + (10 if int(_adet[sk]) >= 20 else 2)
			_yenile()))
		sh.add_child(_kbtn("Sipariş", func(): _msg(IsletmeSim.siparis_ver(b, sk, int(_adet[sk]), false))))
		sh.add_child(_kbtn("Ekspres", func(): _msg(IsletmeSim.siparis_ver(b, sk, int(_adet[sk]), true))))
		g.add_child(sh)
	_icerik.add_child(g)
	_icerik.add_child(_not("Normal sipariş yarın 07:00'de, ekspres sipariş 2 saatte gelir (%15 pahalı). Reyon görevlileri depodaki malı rafa dizer; raf boşsa müşteri ürünü bulamaz. ❄ işaretli ürünler soğutucu ister. Fiyat piyasanın %20 üstüne çıkarsa müşteri vazgeçer, zabıta tutanak tutabilir."))

func _toplu_siparis(b: Dictionary) -> void :
	var msgs: = 0
	var tut: = 0
	for sku in b["urunler"]:
		var u: Dictionary = b["urunler"][sku]
		var eks: = int(u["hedef"]) - int(u["depo"]) - int(u["raf"]) - IsletmeSim.yolda(b, sku)
		if eks > 0:
			var once: = Game.money
			var r: = IsletmeSim.siparis_ver(b, sku, eks, false)
			if Game.money < once:
				msgs += 1
				tut += once - Game.money
			elif r.begins_with("Paran") or r.begins_with("Depoda"):
				_msg(r)
				return
	_msg("%d ürün sipariş edildi (%s ₺). Yarın 07:00'de depoda." % [msgs, _tl(tut)] if msgs > 0 else "Stoklar zaten hedefte.")

func _hepsi_fiyat(b: Dictionary, f: float) -> void :
	for sku in b["urunler"]:
		b["urunler"][sku]["fiyat"] = maxi(1, int(round(float(b["urunler"][sku]["fiyat"]) * f)))
	_msg("Fiyatlar güncellendi.")


func _s_personel(b: Dictionary) -> void :
	var t: Dictionary = Business.TYPES[str(b["tur"])]
	_baslik2("Personel · %d / %d kişi · günlük maaş %s ₺" % [(b["calisanlar"] as Array).size(), int(t["kadro"]), _tl(biz.wages(b))])
	_icerik.add_child(_not("Görevler: Kasa (müşteriyi öder), Reyon (depodan rafa dizer), Depo (teslimatı yerleştirir, fireyi azaltır), Müşteri hizmetleri (memnuniyet). Çıraklar ustanın yanında hızlı öğrenir."))
	var cs: Array = b["calisanlar"]
	for k in cs.size():
		var kk: = k
		var p: Dictionary = cs[k]
		var pn: = _panel()
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		pn.add_child(h)
		var vv: = VBoxContainer.new()
		vv.custom_minimum_size = Vector2(230, 0)
		h.add_child(vv)
		vv.add_child(_lbl(str(p["ad"]), 18, C_TXT))
		vv.add_child(_lbl("%s · %s · %s ₺/gün" % [Business.ROLES[str(p["rol"])]["ad"], Business.TRAITS.get(str(p.get("ozellik", "")), {}).get("ad", "—"), _tl(int(p["maas"]))], 14, C_DIM))
		var bars: = VBoxContainer.new()
		bars.custom_minimum_size = Vector2(190, 0)
		bars.add_child(_cubuk("Beceri", float(p["beceri"]) / 5.0, C_GOLD))
		bars.add_child(_cubuk("Moral", float(p["moral"]) / 100.0, _renk_puan(float(p["moral"]))))
		h.add_child(bars)
		var gv: = _btn("Görev: %s" % str(p.get("gorev", "Reyon")), func():
			var i: = Business.DUTIES.find(str(p.get("gorev", "Reyon")))
			biz.set_duty(id, kk, Business.DUTIES[(i + 1) % Business.DUTIES.size()])
			_yenile())
		gv.custom_minimum_size = Vector2(200, 44)
		h.add_child(gv)
		h.add_child(_btn("Kurs (300 ₺)", func(): _msg(biz.train(id, kk))))
		h.add_child(_btn("Terfi" + (" ✓" if biz.can_promote(p) else ""), func(): _msg(biz.promote(id, kk))))
		h.add_child(_btn("İşten çıkar", func(): _msg(biz.fire(id, kk))))
		_icerik.add_child(pn)
	var hh: = HBoxContainer.new()
	hh.add_child(_btn("Herkese prim ver (moral +)", func(): _msg(biz.bonus(id))))
	_icerik.add_child(hh)
	_baslik2("Bugünün adayları")
	var c: Array = biz.candidates(id)
	if c.is_empty():
		_icerik.add_child(_not("Bugün başka aday yok; yarın yeni başvurular gelir."))
	for k in c.size():
		var kk2: = k
		var p2: Dictionary = c[k]
		var pn2: = _panel()
		var h2: = HBoxContainer.new()
		h2.add_theme_constant_override("separation", 12)
		pn2.add_child(h2)
		var l: = _lbl("%s — %s · beceri %.1f · %s · %s ₺/gün" % [p2["ad"], Business.ROLES[str(p2["rol"])]["ad"], float(p2["beceri"]), Business.TRAITS.get(str(p2.get("ozellik", "")), {}).get("ad", "—"), _tl(int(p2["maas"]))], 15, C_TXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h2.add_child(l)
		h2.add_child(_btn("İşe al", func(): _msg(biz.hire(id, kk2)), true))
		_icerik.add_child(pn2)


func _s_magaza(b: Dictionary) -> void :
	_baslik2("Mağaza düzeni")
	var bt: = _btn("🛠  Tasarım modunu aç — mobilya al, yerleştir, taşı, sat", func():
		var i0: = id
		kapat()
		main.tasarim.ac(i0), true)
	bt.custom_minimum_size = Vector2(0, 56)
	_icerik.add_child(bt)
	var say: = {}
	for m in b.get("mobilya", []):
		say[str(m[0])] = int(say.get(str(m[0]), 0)) + 1
	var g: = GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 18)
	for k in say:
		var md: Dictionary = IsletmeVeri.mob(k)
		g.add_child(_lbl("%d × %s" % [say[k], md["ad"]], 15, C_TXT))
	_icerik.add_child(g)
	_icerik.add_child(_lbl("Cazibe puanı: %.1f · Elektrik: %d ₺/gün · Kasa bankosu: %d · Depo kapasitesi: %d" % [IsletmeSim.cazibe(b), IsletmeSim.elektrik(b), IsletmeSim.kasa_sayisi(b), IsletmeSim.depo_kap(b)], 15, C_DIM))
	if bool(b.get("kiralik", false)):
		_icerik.add_child(_lbl("Kiralık dükkân · aylık %s ₺ · sonraki kira: gün %d (%d gün sonra)" % [_tl(Business.KIRA_AYLIK), int(b.get("kira_gun", Game.day)) + Business.KIRA_GUN + 1, maxi(0, int(b.get("kira_gun", Game.day)) + Business.KIRA_GUN - Game.day + 1)], 16, C_GOLD))
	_baslik2("Yükseltmeler")
	var sev: = clampi(int(b.get("depo_sev", 1)), 1, 3)
	var up: = VBoxContainer.new()
	up.add_theme_constant_override("separation", 6)
	if sev < 3:
		var ds: Array = IsletmeVeri.DEPO_SEV[sev]
		up.add_child(_btn("Depoyu büyüt: %d → %d adet (%s ₺)" % [IsletmeVeri.DEPO_SEV[sev - 1][1], ds[1], _tl(int(ds[2]))], func():
			if Game.spend(int(ds[2]), "Depo genişletme: " + str(b["ad"])):
				b["depo_sev"] = sev + 1
				b["yatirim"] = int(b.get("yatirim", 0)) + int(ds[2])
				_msg("Depo genişletildi.")
			else:
				_msg("Paran yetmiyor.")))
	else:
		up.add_child(_lbl("Depo en büyük seviyede.", 15, C_DIM))
	var lv: = int(b.get("seviye", 1))
	if lv < 3:
		up.add_child(_btn("Mağaza seviyesi %d → %d (müşteri akışı ×%.2f) — %s ₺" % [lv, lv + 1, float(Business.LEVEL_F[lv]), _tl(biz.level_cost(b))], func(): _msg(biz.upgrade(id))))
	if not bool(b.get("kamera", false)):
		up.add_child(_btn("Güvenlik kamerası kur (hırsızlık azalır)", func(): _msg(biz.buy_camera(id))))
	up.add_child(_btn("İşyeri sigortası: %s (%d ₺/gün, hırsızlığı karşılar)" % ["AÇIK" if bool(b.get("sigorta", false)) else "KAPALI", IsletmeVeri.SIGORTA_GUN], func():
		b["sigorta"] = not bool(b.get("sigorta", false))
		_yenile()))
	_icerik.add_child(up)
	_baslik2("İşletmeyi sat")
	_icerik.add_child(_btn("İşletmeyi sat (%s ₺)" % _tl(biz.value(b)), func():
		biz.sell(id)
		id = ""
		_msg("İşletme satıldı.")))


func _s_pazar(b: Dictionary) -> void :
	_baslik2("Reklam kampanyaları")
	var ak: String = biz.campaign_active(b)
	if ak != "":
		_icerik.add_child(_lbl("Süren kampanya: %s (gün %d'e kadar)" % [Business.CAMPAIGNS[ak]["ad"], int(b["kampanya"]["bitis"]) + 1], 16, C_OK))
	for k in Business.CAMPAIGNS:
		var kk: String = k
		var c: Dictionary = Business.CAMPAIGNS[k]
		var pn: = _panel()
		var h: = HBoxContainer.new()
		pn.add_child(h)
		var l: = _lbl("%s — %s ₺, %d gün, müşteri ×%.2f\n%s" % [c["ad"], _tl(int(c["fiyat"])), int(c["gun"]), float(c["carpan"]), c["aciklama"]], 15, C_TXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(_btn("Başlat", func(): _msg(biz.advertise(id, kk)), true))
		_icerik.add_child(pn)
	_baslik2("Sadakat ve öne çıkan ürün")
	if not bool(b.get("sadakat", false)):
		_icerik.add_child(_btn("Sadakat kartı programı başlat (müşteri +%6, memnuniyet +)", func(): _msg(biz.buy_loyalty(id))))
	else:
		_icerik.add_child(_lbl("Sadakat kartı programı aktif.", 15, C_OK))
	var promo: = IsletmeSim._promo_var(b)
	_icerik.add_child(_not("Kampanya standı yerleştirdiysen bir ürünü öne çıkarabilirsin: o ürün %40 daha çok satılır." if promo else "Öne çıkan ürün için önce Tasarım modunda bir Kampanya standı yerleştir."))
	if promo:
		var g: = GridContainer.new()
		g.columns = 4
		for sku in b["urunler"]:
			var sk: String = sku
			var bt: = _btn(str(IsletmeVeri.urun(str(b["tur"]), sk)[0]), func():
				b["one_cikan"] = sk
				_yenile())
			bt.toggle_mode = true
			bt.button_pressed = str(b.get("one_cikan", "")) == sk
			g.add_child(bt)
		_icerik.add_child(g)


func _s_finans(b: Dictionary) -> void :
	var hist: Array = b.get("gecmis", [])
	_baslik2("Gelir tablosu (son 7 gün)")
	var g: = GridContainer.new()
	g.columns = 12
	g.add_theme_constant_override("h_separation", 14)
	for h in ["Gün", "Müşteri", "Ciro", "Satılan malın maliyeti", "Maaş", "Kira/aidat", "Elektrik", "Kredi", "Sigorta", "Fire", "Vergi", "NET"]:
		g.add_child(_lbl(h, 13, C_ACC))
	for r in hist.slice(maxi(0, hist.size() - 7)):
		var nn: = int(r.get("net", 0))
		var gider_x: = int(r.get("gider", 0)) - int(r.get("elek", 0)) + int(r.get("kira", 0))
		for v in [int(r["gun"]) + 1, int(r.get("musteri", 0)), int(r.get("ciro", 0)), int(r.get("mal", 0)), int(r.get("maas", 0)), gider_x, int(r.get("elek", 0)), int(r.get("kredi", 0)), int(r.get("sigorta", 0)), int(r.get("fire", 0)), int(r.get("vergi", 0))]:
			g.add_child(_lbl(_tl(v), 14, C_TXT))
		g.add_child(_lbl(("+" if nn >= 0 else "") + _tl(nn), 14, C_OK if nn >= 0 else C_BAD))
	_icerik.add_child(g)
	var g2: = IsletmeGrafik.new("sutun", 230)
	var net: = PackedFloat32Array()
	var et: Array = []
	for r in hist:
		net.append(float(r["net"]))
		et.append(str(int(r["gun"]) + 1))
	g2.ayarla([["Günlük net kâr", C_OK, net]], et, "Son 30 gün net kâr / zarar")
	_icerik.add_child(g2)
	_icerik.add_child(_lbl("Bu haftanın kârı: %s ₺ · Hafta sonunda (%%%d) vergi: ~%s ₺" % [_tl(float(b.get("hafta_kar", 0.0))), int(IsletmeVeri.VERGI_ORAN * 100), _tl(maxf(0.0, float(b.get("hafta_kar", 0.0)) * IsletmeVeri.VERGI_ORAN))], 15, C_DIM))
	_baslik2("Krediler")
	var kr: Variant = b.get("kredi", null)
	if typeof(kr) == TYPE_DICTIONARY:
		_icerik.add_child(_lbl("Aktif kredi: kalan borç %s ₺ · günlük taksit %s ₺ · kalan %d gün" % [_tl(float(kr["kalan"])), _tl(int(kr["taksit"])), int(kr["kalan_gun"])], 16, C_GOLD))
		_icerik.add_child(_btn("Erken kapat (%5 indirim)", func(): _msg(IsletmeSim.kredi_kapat(b))))
	else:
		for i in IsletmeVeri.KREDI.size():
			var ii: = i
			var k: Array = IsletmeVeri.KREDI[i]
			var top: = int(round(int(k[0]) * (1.0 + float(k[1]))))
			_icerik.add_child(_btn("%s ₺ kredi — %d gün, toplam geri ödeme %s ₺ (günlük %s ₺)" % [_tl(int(k[0])), int(k[2]), _tl(top), _tl(int(ceil(float(top) / int(k[2]))))], func(): _msg(IsletmeSim.kredi_al(b, ii))))


func _s_rakip(b: Dictionary) -> void :
	var pz: = IsletmeSim.pazar(b, Game.day)
	_baslik2("Pazar payı")
	var g: = IsletmeGrafik.new("pay", 70 + 40 * (pz["rakip"] as Array).size())
	var ss: Array = [[str(b["ad"]) + " (sen)", C_ACC, PackedFloat32Array([float(pz["pay"])])]]
	for r in pz["rakip"]:
		ss.append([r[0], Color(0.45, 0.55, 0.75), PackedFloat32Array([float(r[1])])])
	g.ayarla(ss, [], "Mahalledeki müşterilerin payı")
	_icerik.add_child(g)
	_baslik2("Rakip dükkânlar")
	for r in b.get("rakipler", []):
		var pn: = _panel()
		var vv: = VBoxContainer.new()
		pn.add_child(vv)
		var kmp: = int(r.get("kampanya_bitis", -1)) >= Game.day
		vv.add_child(_lbl(str(r["ad"]) + ("" if bool(r.get("acik", true)) else "  (KAPANDI)"), 18, C_TXT if bool(r.get("acik", true)) else C_DIM))
		vv.add_child(_lbl("Fiyat endeksi: %%%d · Kalite: %d/100%s" % [int(round(float(r["fiyat"]) * 100.0)), int(float(r["kalite"])), "  ·  İNDİRİM KAMPANYASINDA" if kmp else ""], 15, C_BAD if kmp else C_DIM))
		_icerik.add_child(pn)
	_icerik.add_child(_not("Pazar payını memnuniyet, fiyat seviyen, reklam ve dükkânın cazibesi belirler. Rakipler fiyat kırar, kampanya yapar; payın büyürse rakipler kepenk kapatabilir."))


func _harita(pos: Vector3, w: float, h: float) -> IsletmeHarita:
	var m: = IsletmeHarita.new()
	m.world = main.world
	m.hedef = pos
	m.oyuncu = main.player.global_position if main.player != null else Vector3.INF
	m.custom_minimum_size = Vector2(w, h)
	return m

func _s_yeni() -> void :
	_baslik2("Satılık / kiralık boş dükkânlar · en fazla %d işletme" % Business.MAX_ISLETME)
	_icerik.add_child(_not("Kırmızı iğne dükkânın yeri, yeşil nokta sensin. \"İşletme seç\" ile her işletmenin resmine ve rakamlarına bakıp kur."))
	for s in biz.slots:
		var sid: String = s["id"]
		if biz.all().has(sid):
			continue
		var pn: = _panel()
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		pn.add_child(h)
		h.add_child(_harita(s["pos"], 230, 140))
		var v: = VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(v)
		v.add_child(_lbl(StreetShops.pretty(str(s["title"])), 19, C_TXT))
		v.add_child(_lbl(biz.place_name(sid), 15, C_DIM))
		var mesafe: = int((s["pos"] as Vector3).distance_to(main.player.global_position)) if main.player != null else 0
		v.add_child(_lbl("Satılık %s ₺  ·  kiralık ayda %s ₺  ·  %d m uzakta" % [_tl(biz.shop_price(sid)), _tl(Business.KIRA_AYLIK), mesafe], 15, C_GOLD))
		var bh: = HBoxContainer.new()
		bh.add_theme_constant_override("separation", 8)
		v.add_child(bh)
		bh.add_child(_btn("Haritada göster", func():
			biz.mark(sid)
			kapat()))
		bh.add_child(_btn("İşletme seç", func():
			_tur_slot = sid
			sayfa = "tursec"
			_yenile(), true))
		_icerik.add_child(pn)


func _s_tursec() -> void :
	var s: Dictionary = biz.slot(_tur_slot)
	if s.is_empty() or biz.all().has(_tur_slot):
		sayfa = "yeni"
		_s_yeni()
		return
	var ust: = HBoxContainer.new()
	ust.add_theme_constant_override("separation", 14)
	_icerik.add_child(ust)
	ust.add_child(_harita(s["pos"], 200, 120))
	var uv: = VBoxContainer.new()
	uv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(uv)
	uv.add_child(_lbl("%s · %s" % [StreetShops.pretty(str(s["title"])), biz.place_name(_tur_slot)], 21, C_TXT))
	uv.add_child(_lbl("Dükkân: satılık %s ₺ ya da kiralık ayda %s ₺ · Cebinde %s ₺" % [_tl(biz.shop_price(_tur_slot)), _tl(Business.KIRA_AYLIK), _tl(Game.money)], 15, C_GOLD))
	uv.add_child(_btn("← Dükkân listesine dön", func():
		sayfa = "yeni"
		_yenile()))
	var g: = GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	_icerik.add_child(g)
	var fiyat: int = biz.shop_price(_tur_slot)
	for t in Business.TYPES:
		var td: Dictionary = Business.TYPES[t]
		var tid: String = t
		var pn: = PanelContainer.new()
		pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pn.add_theme_stylebox_override("panel", _kutu(C_PANEL, 10, td["col"], 2, 10))
		var v: = VBoxContainer.new()
		v.add_theme_constant_override("separation", 6)
		pn.add_child(v)
		var rp: = "res://assets/isletme_resim/%s.jpg" % tid
		if ResourceLoader.exists(rp):
			var tr_: = TextureRect.new()
			tr_.texture = load(rp)
			tr_.custom_minimum_size = Vector2(380, 214)
			tr_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr_.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			v.add_child(tr_)
		v.add_child(_lbl(str(td["ad"]), 19, C_TXT))
		v.add_child(_lbl("Kurulum %s ₺ · günlük ciro ~%s ₺ · %d–%d çalışan" % [_tl(int(td["kurulum"])), _tl(int(td["ciro"])), int(td["ihtiyac"]), int(td["kadro"])], 14, C_GOLD))
		var ac: = _lbl(str(td["aciklama"]), 13, C_DIM)
		ac.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ac.custom_minimum_size = Vector2(360, 0)
		v.add_child(ac)
		var bh: = HBoxContainer.new()
		bh.add_theme_constant_override("separation", 8)
		v.add_child(bh)
		bh.add_child(_btn("Satın al · %s ₺" % _tl(fiyat + int(td["kurulum"])), func():
			kapat()
			biz._kirala = false
			biz._type_info(_tur_slot, tid), true))
		bh.add_child(_btn("Kirala · ilk ay %s ₺" % _tl(Business.KIRA_AYLIK + int(td["kurulum"])), func():
			kapat()
			biz._kirala = true
			biz._type_info(_tur_slot, tid)))
		g.add_child(pn)


func _kartlar(lst: Array) -> HBoxContainer:
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	for e in lst:
		var p: = PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", _kutu(C_PANEL, 10, Color(0, 0, 0, 0), 0, 12))
		var v: = VBoxContainer.new()
		p.add_child(v)
		v.add_child(_lbl(str(e[0]), 13, C_DIM))
		v.add_child(_lbl(str(e[1]), 24, e[2]))
		h.add_child(p)
	return h

func _cubuk(ad: String, v: float, c: Color) -> Control:
	var h: = HBoxContainer.new()
	var l: = _lbl(ad, 13, C_DIM)
	l.custom_minimum_size = Vector2(60, 0)
	h.add_child(l)
	var pb: = ProgressBar.new()
	pb.min_value = 0.0
	pb.max_value = 1.0
	pb.value = clampf(v, 0.0, 1.0)
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(120, 14)
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var fill: = StyleBoxFlat.new()
	fill.bg_color = c
	fill.set_corner_radius_all(4)
	var bgs: = StyleBoxFlat.new()
	bgs.bg_color = Color(1, 1, 1, 0.07)
	bgs.set_corner_radius_all(4)
	pb.add_theme_stylebox_override("fill", fill)
	pb.add_theme_stylebox_override("background", bgs)
	h.add_child(pb)
	return h

func _panel() -> PanelContainer:
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", _kutu(C_PANEL, 10, Color(0, 0, 0, 0), 0, 12))
	return p

func _baslik2(s: String) -> void :
	_icerik.add_child(_lbl(s, 21, C_TXT))

func _not(s: String) -> Label:
	var l: = _lbl(s, 14, C_DIM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _renk_puan(v: float) -> Color:
	return C_OK if v >= 65.0 else (C_GOLD if v >= 40.0 else C_BAD)

func _tl(v: float) -> String:
	var n: = int(round(v))
	var neg: = n < 0
	var s: = str(absi(n))
	var out: = ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if neg else "") + s + out

func _lbl(t: String, size: int, col: Color) -> Label:
	var l: = Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

func _btn(t: String, cb: Callable, primary: bool = false) -> Button:
	var b: = Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(0, 42)
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_stylebox_override("normal", _kutu(C_PANEL2 if not primary else C_ACC.darkened(0.15), 8, Color(0, 0, 0, 0), 0, 10))
	b.add_theme_stylebox_override("hover", _kutu(C_PANEL2.lightened(0.12) if not primary else C_ACC, 8, Color(0, 0, 0, 0), 0, 10))
	b.add_theme_stylebox_override("pressed", _kutu(C_ACC.darkened(0.35), 8, C_ACC, 2, 10))
	b.add_theme_stylebox_override("focus", _kutu(C_PANEL2, 8, C_ACC, 1, 10))
	if primary:
		b.add_theme_color_override("font_color", Color(0.06, 0.06, 0.07))
		b.add_theme_color_override("font_hover_color", Color(0.06, 0.06, 0.07))
	b.pressed.connect( func():
		Sfx.ui_click()
		cb.call())
	return b

func _kbtn(t: String, cb: Callable) -> Button:
	var b: = _btn(t, cb)
	b.custom_minimum_size = Vector2(34, 32)
	b.add_theme_font_size_override("font_size", 14)
	return b

func _kutu(c: Color, r: int, bc: Color = Color(0, 0, 0, 0), bw: int = 0, pad: int = 0) -> StyleBoxFlat:
	var s: = StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	if bw > 0:
		s.border_color = bc
		s.set_border_width_all(bw)
	if pad > 0:
		s.content_margin_left = pad
		s.content_margin_right = pad
		s.content_margin_top = pad * 0.6
		s.content_margin_bottom = pad * 0.6
	return s
