class_name Yukumlu
extends Node
## Zorunlu askerlik (yükümlü er):
## - Oyuncu 19 yaşında başlar. Bütün mahalleler ele geçince 20 yaşına girer ve askerlik şubesinden celp mektubu gelir.
## - 3 oyun günü içinde nizamiyeye teslim olmazsa asker kaçağı sayılır (aranma).
## - Teslim olunca 5 gün yükümlü er olarak Yükümlü Er Bölüğü'nde kalır (telli çitle ayrılı alan).
##   Silah yalnızca nöbette verilir. Her gün 5 içtima; her içtimada 5 görevden biri:
##   yemekhane, tuvalet temizliği, komutan şoförlüğü, bando, nöbet.
## - Çit kapısından yalnızca Onbaşı ve üstü geçer.
## - Terhiste seçim: eve dön ya da sözleşmeli er ol (günlük 800 ₺).
## Kayıt: Game.flags["celp"], Game.flags["yukumlu"], Game.flags["yas"].

const CELP_SURE: = 3
const SURE_GUN: = 5
const SAATLER: = [7.0, 10.0, 13.0, 16.0, 19.0]
const GOREVLER: = ["yemekhane", "tuvalet", "sofor", "bando", "nobet"]
const GOREV_AD: = {"yemekhane": "Yemekhane servisi", "tuvalet": "Tuvalet temizliği", "sofor": "Komutan şoförlüğü",
	"bando": "Bando", "nobet": "Nöbet"}
const ICTIMA_XP: = 10
const GOREV_XP: = 22
const GOREV_HARCLIK: = 40
const SOZLESMELI_MAAS: = 800
const TEPSI_N: = 8
const BANDO_SN: = 40.0
const NOBET_SN: = 90.0

var main: Node
var P: Dictionary = {}
var _t: = 0.0
var _lbl: Label
var _marker: Label3D
var _kapi_k: = 0.0
var _lekeler: Array = []
var _tezgah_ia: Interactable
var _kova_ia: Interactable
var _cd: = 0.0
var _davul: AudioStreamPlayer3D
var _disari_t: = 0.0
var _terhis_soruldu: = false
var komutan: IndoorPerson

# ---------------------------------------------------------------- kurulum
func setup(m: Node) -> void :
	main = m
	P = main.world.points.get("yukumlu", {})
	if P.is_empty():
		set_process(false)
		return
	_lbl = Label.new()
	_lbl.add_theme_font_size_override("font_size", 20)
	_lbl.add_theme_color_override("font_color", Color(0.75, 1.0, 0.6))
	_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_lbl.add_theme_constant_override("outline_size", 6)
	_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lbl.visible = false
	main.hud.root.add_child(_lbl)
	HUD.place(_lbl, 0.5, 1.0, -460, -150, 920, 30)
	_marker = Label3D.new()
	_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marker.font_size = 64
	_marker.pixel_size = 0.012
	_marker.modulate = Color(0.6, 1.0, 0.45)
	_marker.outline_size = 10
	_marker.no_depth_test = true
	_marker.visible = false
	main.add_child(_marker)
	# yemekhane tezgâhı ve paspas kovası etkileşimleri
	var tz: = Node3D.new()
	main.add_child(tz)
	tz.global_position = P["tezgah"]
	_tezgah_ia = Interactable.create(tz, Vector3(0, 1.0, 0), 1.6, "Tepsi ver", "yukumlu", ["tezgah"])
	_tezgah_ia.enabled = false
	var kv: = Node3D.new()
	main.add_child(kv)
	kv.global_position = P["tuvalet"] + Vector3(-4.0, 0, 0.6)
	_kova_ia = Interactable.create(kv, Vector3(0, 0.6, 0), 1.4, "Paspas ve kovayı al", "yukumlu", ["kova"])
	_kova_ia.enabled = false
	_davul = AudioStreamPlayer3D.new()
	_davul.stream = _davul_ses()
	_davul.unit_size = 9.0
	_davul.max_distance = 60.0
	main.add_child(_davul)
	_davul.global_position = P["bando"]

static func yas() -> int:
	return int(Game.flags.get("yas", 19))

func st() -> Dictionary:
	return Game.flags.get("yukumlu", {})

func aktif() -> bool:
	return str(st().get("durum", "")) in ["hizmet", "terhis"]

func rank() -> int:
	return int(st().get("r", 0)) if aktif() else -1

## Çit kapısı ve bölge kuralları için: sözleşmeli ya da yükümlü rütbe
func rank_any() -> int:
	if main.askeriye != null and main.askeriye.enlisted():
		return main.askeriye.rank()
	return rank()

func gorev() -> Dictionary:
	return st().get("gorev", {})

func sofor_aktif() -> bool:
	return aktif() and str(gorev().get("tur", "")) == "sofor" and not bool(gorev().get("bitti", false))

func celp_bekliyor() -> bool:
	return str(Game.flags.get("celp", {}).get("durum", "")) in ["bekliyor", "kacak"]

func _save(s: Dictionary) -> void :
	Game.flags["yukumlu"] = s

# ---------------------------------------------------------------- celp
func _celp_gonder() -> void :
	Game.flags["yas"] = 20
	if main.askeriye != null and main.askeriye.enlisted():
		Game.flags["celp"] = {"gun": Game.day, "durum": "muaf"}
		main.hud.show_dialog("Sahilkent Askerlik Şubesi", "20 yaşına girdin. Sözleşmeli er olarak görev yaptığın için askerlik yükümlülüğün yerine getirilmiş sayılır.", [["Tamam", Callable()]])
		return
	Game.flags["celp"] = {"gun": Game.day, "durum": "bekliyor"}
	main.hud.show_banner("ASKERLİK ÇAĞRISI", "Askerlik şubesinden mektup geldi", Color(0.85, 1.0, 0.55))
	var t: = "T.C. MİLLÎ SAVUNMA BAKANLIĞI\nSahilkent Askerlik Şubesi Başkanlığı — SEVK BELGESİ\n\nSayın %s,\n20 yaşına girdiğiniz için askerlik yükümlülüğünüz başlamıştır. %d gün içinde Sahilkent Garnizonu nizamiyesine teslim olmanız gerekmektedir.\nYükümlü er olarak %d gün hizmet edeceksiniz. Silah yalnızca nöbet görevinde verilir.\n\nSüresi içinde katılmayanlar asker kaçağı sayılır." % [_isim(), CELP_SURE, SURE_GUN]
	main.hud.show_dialog("Celp Mektubu", t, [["Anlaşıldı", Callable()]])

func _isim() -> String:
	var n: = str(Game.get("player_name")) if Game.get("player_name") != null else ""
	return n if n != "" else "Vatandaş"

func teslim() -> void :
	var c: Dictionary = Game.flags.get("celp", {})
	var ceza: = 0
	if str(c.get("durum", "")) == "kacak":
		ceza = 1
		Game.set_wanted(0)
	c["durum"] = "teslim"
	Game.flags["celp"] = c
	var names: Array = main.askeriye._deposit()
	_save({"durum": "hizmet", "bas": Game.day, "bas_saat": Game.day_time, "ceza": ceza, "r": 0, "xp": 0, "ict_gun": -1, "yap": [], "kac": [], "gorev": {}, "harclik": 0, "kacirilan": 0})
	Game.flags["asker_uniforma"] = true
	main.askeriye._refresh_player_look()
	_isinla(P["ictima"] + Vector3(0, 0.2, 4.0))
	main.hud.show_banner("ACEMİ ER", "Yükümlü Er Bölüğü'ne hoş geldin", Color(0.75, 1.0, 0.55))
	var t: = "Emanete alınanlar: %s.\n\nHoş geldin acemi! %d gün burada yükümlü er olarak kalacaksın%s.\nHer gün 07:00, 10:00, 13:00, 16:00 ve 19:00'da içtima var. İçtimada sana görev verilir: yemekhane, tuvalet temizliği, komutan şoförlüğü, bando ya da nöbet.\nSilah sadece nöbette verilir. Onbaşı olana kadar çit kapısından dışarı çıkamazsın." % [", ".join(names) if not names.is_empty() else "yok", SURE_GUN + ceza, " (kaçaklık cezası +1 gün)" if ceza > 0 else ""]
	main.hud.show_dialog("Bölük Komutanı", t, [["Emredersiniz komutanım!", Callable()]])

func _isinla(p: Vector3) -> void :
	var pl: Node3D = main.player
	if pl.vehicle != null:
		return
	pl.global_position = p
	pl.velocity = Vector3.ZERO

# ---------------------------------------------------------------- döngü
func _process(delta: float) -> void :
	if main == null or main.player == null or not main.get("_started"):
		return
	_cd = maxf(0.0, _cd - delta)
	_kapi(delta)
	_t += delta
	if _t < 0.25:
		return
	var dt: = minf(_t, 1.0)
	_t = 0.0
	var c: Dictionary = Game.flags.get("celp", {})
	if c.is_empty():
		if Game.owned_count() >= Game.ZONES.size():
			_celp_gonder()
	elif str(c.get("durum", "")) == "bekliyor" and Game.day >= int(c.get("gun", 0)) + CELP_SURE:
		c["durum"] = "kacak"
		c["kacak_gun"] = Game.day
		Game.flags["celp"] = c
		Game.add_wanted(2, "Asker kaçağı")
		main.hud.show_banner("ASKER KAÇAĞI", "Celbe uymadın. Nizamiyeye teslim ol!", Color(1, 0.35, 0.25))
	elif str(c.get("durum", "")) == "kacak" and int(c.get("kacak_gun", 0)) < Game.day:
		c["kacak_gun"] = Game.day
		Game.flags["celp"] = c
		if Game.wanted < 1:
			Game.add_wanted(1, "Asker kaçağı")
		main.hud.show_notify("Asker kaçağısın. Garnizon nizamiyesine giderek teslim olabilirsin.")
	if not aktif():
		c = Game.flags.get("celp", {})
		if celp_bekliyor():
			_lbl.text = "✉ Celp: %s — Sahilkent Garnizonu nizamiyesine teslim ol" % ("SÜRE DOLDU, kaçaksın" if str(c["durum"]) == "kacak" else "%d gün kaldı" % maxi(0, int(c.get("gun", 0)) + CELP_SURE - Game.day))
			_lbl.visible = true
		else:
			_lbl.visible = false
		_marker.visible = false
		return
	_hizmet(dt)

func _hizmet(dt: float) -> void :
	var s: = st()
	var pl: Node3D = main.player
	var pos: Vector3 = pl.global_position
	if pl.vehicle != null and is_instance_valid(pl.vehicle):
		pos = (pl.vehicle as Node3D).global_position
	# firar kontrolü: garnizon dışına (şoförlük dışında) çıkılırsa inzibat geri getirir
	if not main.askeriye.inside_base(pos) and not sofor_aktif():
		_disari_t += dt
		if _disari_t > 25.0:
			_disari_t = 0.0
			s["ceza"] = int(s.get("ceza", 0)) + 1
			_save(s)
			_gorev_bitir(false, "Firar")
			if pl.vehicle == null:
				_isinla(P["ictima"] + Vector3(0, 0.2, 4.0))
			main.hud.show_dialog("Askerî İnzibat", "Firar ettin, yakalandın! Birliğine geri getirildin. Disiplin cezası: hizmet süren 1 gün uzadı.", [["Emredersiniz", Callable()]])
		elif int(_disari_t * 4.0) % 20 == 0:
			main.hud.show_notify("⚠ İzinsiz garnizon dışındasın! Hemen birliğine dön.")
	else:
		_disari_t = 0.0
	# terhis
	var bitis: = int(s["bas"]) + SURE_GUN + int(s.get("ceza", 0))
	if Game.day >= bitis and str(s["durum"]) == "hizmet":
		s["durum"] = "terhis"
		_save(s)
		_gorev_bitir(false, "")
		main.hud.show_banner("ŞAFAK SIFIR!", "Terhis günün geldi", Color(1.0, 0.85, 0.3))
	if str(s["durum"]) == "terhis":
		if not _terhis_soruldu:
			_terhis_soruldu = true
			terhis_sor("Bölük Komutanı")
		_yaz("★ TERHİS: Bölük komutanına git ve kararını ver", P["komutan"])
		return
	# içtima
	var k: = _ictima_index()
	if int(s.get("ict_gun", -1)) != Game.day:
		s["ict_gun"] = Game.day
		s["yap"] = []
		s["kac"] = []
		_save(s)
	var yap: Array = s["yap"]
	var kac: Array = s["kac"]
	# kaçırılan içtimalar
	for i in SAATLER.size():
		if Game.day_time > float(SAATLER[i]) + 0.75 and not (i in yap) and not (i in kac) and Game.day_time < 23.5:
			if int(s["bas"]) == Game.day and float(SAATLER[i]) + 0.75 <= float(s.get("bas_saat", 0.0)):
				kac.append(i)   # teslim olmadan önceki içtimalar sayılmaz
				continue
			kac.append(i)
			s["kacirilan"] = int(s.get("kacirilan", 0)) + 1
			s["xp"] = maxi(0, int(s.get("xp", 0)) - 15)
			main.hud.show_notify("İçtimaya katılmadın! Disiplin: -15 puan.")
	s["kac"] = kac
	_save(s)
	var g: = gorev()
	# şoförlükte olan er o içtimadan muaf (komutanı taşıyor)
	if k >= 0 and not (k in yap) and sofor_aktif():
		yap.append(k)
		s["yap"] = yap
		_save(s)
	if k >= 0 and not (k in yap):
		var d: = Vector2(pos.x, pos.z).distance_to(Vector2(P["ictima"].x, P["ictima"].z))
		if d < 9.0 and pl.vehicle == null:
			yap.append(k)
			s["yap"] = yap
			_save(s)
			_xp(ICTIMA_XP, "İçtima")
			if not g.is_empty() and not bool(g.get("bitti", false)):
				_gorev_bitir(false, "Süre doldu")
			_gorev_ver((k + Game.day) % GOREVLER.size())
			return
		_yaz("📣 İÇTİMA (%d/5, %02d:00) — içtima alanına koş!" % [k + 1, int(SAATLER[k])], P["ictima"])
		return
	if g.is_empty() or bool(g.get("bitti", false)):
		var nx: = _sonraki_ictima()
		_yaz("Yükümlü Er · %s · Şafak %d · Sonraki içtima %s" % [rank_name(), maxi(0, bitis - Game.day), nx], Vector3.INF)
		return
	# görev süresi: bir sonraki içtimaya kadar
	var son: float = float(g.get("son", 24.0))
	if Game.day != int(g.get("gun", Game.day)) or Game.day_time >= son:
		_gorev_bitir(false, "Süre doldu")
		return
	_gorev_guncelle(g, pos, dt)

func _ictima_index() -> int:
	for i in SAATLER.size():
		var h: float = SAATLER[i]
		if Game.day_time >= h - 0.25 and Game.day_time < h + 0.75:
			return i
	return -1

func _sonraki_ictima() -> String:
	for h in SAATLER:
		if float(h) - 0.25 > Game.day_time:
			return "%02d:00" % int(h)
	return "yarın 07:00"

func rank_name() -> String:
	return Askeriye.RUTBE[clampi(rank(), 0, Askeriye.RUTBE.size() - 1)][0]

func _xp(n: int, why: String) -> void :
	var s: = st()
	s["xp"] = maxi(0, int(s.get("xp", 0)) + n)
	var r: = int(s.get("r", 0))
	# yükümlü erler en fazla Çavuş olabilir
	if r < 2 and int(s["xp"]) >= Askeriye.XP_ESIK[r + 1]:
		r += 1
		s["r"] = r
		_save(s)
		main.askeriye._refresh_player_look()
		main.hud.show_dialog("Bölük Komutanı", "Dikkat! %s rütbesine terfi ettin.%s" % [Askeriye.RUTBE[r][0], " Artık çit kapısından geçebilirsin." if r == 1 else ""], [["Sağ olun komutanım!", Callable()]])
	_save(s)
	main.hud.show_notify("%+d tecrübe (%s)" % [n, why])

func _yaz(t: String, hedef: Vector3) -> void :
	var pl: Node3D = main.player
	if hedef != Vector3.INF:
		var d: = Vector2(pl.global_position.x, pl.global_position.z).distance_to(Vector2(hedef.x, hedef.z))
		t += "  ·  %d m" % int(d)
		_marker.global_position = hedef + Vector3(0, 3.2, 0)
		_marker.text = "▼"
		_marker.visible = true
	else:
		_marker.visible = false
	_lbl.text = t
	_lbl.visible = true

# ---------------------------------------------------------------- görevler
func _gorev_ver(i: int) -> void :
	var tur: String = GOREVLER[i]
	var son: = 23.5
	var atla: = 1 if tur == "sofor" else 0     # şoförlük bir içtima daha sürebilir
	for h in SAATLER:
		if float(h) - 0.25 > Game.day_time:
			if atla > 0:
				atla -= 1
				continue
			son = float(h) - 0.25
			break
	var g: = {"tur": tur, "gun": Game.day, "son": son, "adim": 0, "n": 0, "t": 0.0, "bitti": false}
	if tur == "sofor":
		var yerler: Array = main.askeriye._sahil_noktalari()
		var y: Array = yerler.pick_random() if not yerler.is_empty() else ["Sahilkent", Vector3(900, 0, -50)]
		g["yer"] = y[0]
		var hq: Rect2 = main.askeriye.P["hq"]
		var pk: Rect2 = P["park"]
		g["noktalar"] = [Vector3(1350.0, 0, hq.end.y + 6.0), y[1], Vector3(1350.0, 0, hq.end.y + 6.0), Vector3(pk.get_center().x, 0, pk.get_center().y)]
	elif tur == "tuvalet":
		g["kova"] = false
		g["temiz"] = []
	var s: = st()
	s["gorev"] = g
	_save(s)
	_gorev_gorsel(g)
	var acik: = {"yemekhane": "Yemekhanede servise geç: tezgâhta %d tepsi dağıt." % TEPSI_N,
		"tuvalet": "Tuvaletleri temizle: kapıdaki paspas ve kovayı al, 4 kirli yeri sil.",
		"sofor": "Komutan aracını (park yeri) al. Karargâhtan komutanı alıp %s'e götür, geri getir ve aracı park et." % str(g.get("yer", "")),
		"bando": "Bando alanına geç ve %d saniye boyunca çalgıyı çal." % int(BANDO_SN),
		"nobet": "Çit kapısındaki nöbet kulübesine geç. Silahın orada verilecek; %d saniye nöbet tut." % int(NOBET_SN)}
	main.hud.show_dialog("Bölük Çavuşu", "Görevin: %s.\n%s" % [GOREV_AD[tur], acik[tur]], [["Emredersiniz!", Callable()]])

func _gorev_gorsel(g: Dictionary) -> void :
	var tur: = str(g.get("tur", ""))
	_tezgah_ia.enabled = tur == "yemekhane" and not bool(g.get("bitti", false))
	_kova_ia.enabled = tur == "tuvalet" and not bool(g.get("bitti", false)) and not bool(g.get("kova", false))
	for l in _lekeler:
		if is_instance_valid(l):
			l.queue_free()
	_lekeler.clear()
	if tur == "tuvalet" and not bool(g.get("bitti", false)):
		var temiz: Array = g.get("temiz", [])
		var pts: Array = P["lekeler"]
		for i in pts.size():
			if i in temiz:
				continue
			var mi: = MeshInstance3D.new()
			var pm: = PlaneMesh.new()
			pm.size = Vector2(1.1, 0.8)
			mi.mesh = pm
			var mt: = StandardMaterial3D.new()
			mt.albedo_color = Color(0.32, 0.27, 0.12, 0.85)
			mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mt.roughness = 0.2
			mi.material_override = mt
			main.add_child(mi)
			mi.global_position = pts[i] + Vector3(0, 0.01, 0)
			mi.rotation.y = float(i) * 1.3
			var ia: = Interactable.create(mi, Vector3(0, 0.4, 0), 1.3, "Temizle", "yukumlu", ["leke", i])
			ia.enabled = bool(g.get("kova", false))
			mi.set_meta("ia", ia)
			_lekeler.append(mi)
	if tur == "bando" and not bool(g.get("bitti", false)):
		pass
	elif _davul.playing:
		_davul.stop()

func _gorev_guncelle(g: Dictionary, pos: Vector3, dt: float) -> void :
	var s: = st()
	var tur: = str(g["tur"])
	match tur:
		"yemekhane":
			_yaz("🍽 Yemekhane servisi: %d/%d tepsi" % [int(g["n"]), TEPSI_N], P["tezgah"])
		"tuvalet":
			if not bool(g["kova"]):
				_yaz("🧹 Tuvalet temizliği: paspas ve kovayı al", P["tuvalet"])
			else:
				var temiz: Array = g["temiz"]
				var hedef: Vector3 = P["tuvalet"]
				for i in (P["lekeler"] as Array).size():
					if not (i in temiz):
						hedef = P["lekeler"][i]
						break
				_yaz("🧹 Tuvalet temizliği: %d/4 yer temizlendi" % temiz.size(), hedef)
		"bando":
			var bp: Vector3 = P["bando"]
			if Vector2(pos.x, pos.z).distance_to(Vector2(bp.x, bp.z)) < 2.2 and main.player.vehicle == null:
				g["t"] = float(g["t"]) + dt
				if not _davul.playing:
					_davul.play()
				if float(g["t"]) >= BANDO_SN:
					_davul.stop()
					_gorev_bitir(true, "")
					return
			elif _davul.playing:
				_davul.stop()
			_yaz("🥁 Bando: yerinde dur ve çal (%d/%d sn)" % [int(g["t"]), int(BANDO_SN)], bp)
		"nobet":
			var kp: Vector3 = P["kulube"]
			var d: = Vector2(pos.x, pos.z).distance_to(Vector2(kp.x, kp.z))
			if int(g["adim"]) == 0:
				if d < 3.0:
					g["adim"] = 1
					Game.add_item("mpt55", 1, true)
					Game.mag["mpt55"] = 30
					Game.ammo["556"] = 90
					Game.flags["yukumlu_zimmet"] = true
					Game.inventory_changed.emit()
					main.hud.show_notify("Nöbet teslim alındı: MPT-55 zimmetine verildi.")
				_yaz("🪖 Nöbet: kulübeye geç", kp)
			else:
				if d < 4.0:
					g["t"] = float(g["t"]) + dt
				elif d > 25.0:
					_gorev_bitir(false, "Nöbet yerini terk ettin")
					return
				if float(g["t"]) >= NOBET_SN:
					_gorev_bitir(true, "")
					return
				_yaz("🪖 Nöbet: %d/%d sn — yerinden ayrılma" % [int(g["t"]), int(NOBET_SN)], kp)
		"sofor":
			var veh: Node = main.player.vehicle
			var in_mil: bool = veh != null and str(veh.get("kind")) == "askeri"
			var pts: Array = g["noktalar"]
			var i: = int(g["adim"])
			var h: Vector3 = pts[mini(i, pts.size() - 1)]
			var d2: = Vector2(pos.x, pos.z).distance_to(Vector2(h.x, h.z))
			var adlar: = ["Karargâh önünde komutanı al", "Komutanı %s'e götür" % str(g.get("yer", "")), "Komutanı karargâha geri bırak", "Aracı bölük parkına bırak"]
			if not in_mil:
				_yaz("🚙 Şoförlük: komutan aracına bin (bölük parkı)", Vector3(P["park"].get_center().x, 0, P["park"].get_center().y))
			else:
				if d2 < 8.0:
					g["t"] = float(g["t"]) + dt
					if float(g["t"]) > 1.5:
						g["t"] = 0.0
						g["adim"] = i + 1
						main.hud.show_notify(["Komutan araca bindi: \"Hadi evlat, Sahilkent'e.\"", "Komutan indi, işini halletti, geri bindi.", "Komutan karargâhta indi: \"Sağ ol asker.\"", "Araç park edildi."][mini(i, 3)])
						if i + 1 >= pts.size():
							_gorev_bitir(true, "")
							return
				else:
					g["t"] = 0.0
				_yaz("🚙 Şoförlük: %s" % adlar[mini(i, 3)], h)
	s["gorev"] = g
	_save(s)

func _gorev_bitir(ok: bool, why: String) -> void :
	var s: = st()
	var g: Dictionary = s.get("gorev", {})
	if g.is_empty() or bool(g.get("bitti", false)):
		_zimmet_al()
		return
	g["bitti"] = true
	s["gorev"] = g
	_save(s)
	_zimmet_al()
	_gorev_gorsel(g)
	if _davul.playing:
		_davul.stop()
	if ok:
		Game.add_money(GOREV_HARCLIK, "Er harçlığı")
		_xp(GOREV_XP, GOREV_AD.get(str(g["tur"]), "Görev"))
		if str(g["tur"]) == "tuvalet" or str(g["tur"]) == "yemekhane":
			Game.vucut_ekle(-0.004, 0.004)
	elif why != "":
		main.hud.show_notify("Görev başarısız: %s. Disiplin: -10 puan." % why)
		_xp(-10, "Disiplin")

func _zimmet_al() -> void :
	if Game.flags.has("yukumlu_zimmet"):
		Game.flags.erase("yukumlu_zimmet")
		if Game.has_item("mpt55"):
			Game.remove_item("mpt55", int(Game.inventory.get("mpt55", 1)))
		Game.ammo.erase("556")
		Game.mag.erase("mpt55")
		if Game.equipped == "mpt55":
			Game.equipped = ""
		Game.inventory_changed.emit()
		main.hud.show_notify("Nöbet devir teslim: silahın teslim alındı.")

# ---------------------------------------------------------------- etkileşim
func on_interact(data: Array) -> void :
	var g: = gorev()
	match str(data[0]):
		"tezgah":
			if str(g.get("tur", "")) != "yemekhane" or bool(g.get("bitti", false)) or _cd > 0.0:
				return
			_cd = 1.1
			g["n"] = int(g["n"]) + 1
			var s: = st()
			s["gorev"] = g
			_save(s)
			main.hud.show_notify(["Tepsi verildi. \"Afiyet olsun!\"", "Bir tepsi daha. Sıradaki!", "Pilav-fasulye, ayran."].pick_random() + " (%d/%d)" % [int(g["n"]), TEPSI_N])
			if int(g["n"]) >= TEPSI_N:
				_gorev_bitir(true, "")
		"kova":
			if str(g.get("tur", "")) != "tuvalet":
				return
			g["kova"] = true
			var s2: = st()
			s2["gorev"] = g
			_save(s2)
			_kova_ia.enabled = false
			for l in _lekeler:
				if is_instance_valid(l) and l.has_meta("ia"):
					(l.get_meta("ia") as Interactable).enabled = true
			main.hud.show_notify("Paspas ve kova elinde. Kirli yerleri temizle.")
		"leke":
			if str(g.get("tur", "")) != "tuvalet" or not bool(g.get("kova", false)) or _cd > 0.0:
				return
			_cd = 0.8
			var i: int = data[1]
			var temiz: Array = g["temiz"]
			if i in temiz:
				return
			temiz.append(i)
			g["temiz"] = temiz
			var s3: = st()
			s3["gorev"] = g
			_save(s3)
			for l in _lekeler.duplicate():
				if is_instance_valid(l) and l.get_meta("ia") != null and (l.get_meta("ia") as Interactable).data[1] == i:
					var tw: Tween = l.create_tween()
					tw.tween_property(l, "scale", Vector3(0.01, 1, 0.01), 0.6)
					tw.tween_callback(l.queue_free)
					_lekeler.erase(l)
			main.hud.show_notify("Temizlendi (%d/4)." % temiz.size())
			if temiz.size() >= 4:
				_gorev_bitir(true, "")
		"komutan":
			var p: IndoorPerson = data[1]
			if is_instance_valid(p):
				p.face_player(4.0)
			if aktif() and str(st().get("durum", "")) == "terhis":
				terhis_sor(p.display_name if is_instance_valid(p) else "Bölük Komutanı")
			elif aktif():
				var s4: = st()
				var bitis: = int(s4["bas"]) + SURE_GUN + int(s4.get("ceza", 0))
				main.hud.show_dialog(p.display_name, "Rütben: %s · Tecrüben: %d · Şafak: %d gün\nKaçırdığın içtima: %d. İçtimalara geç kalma, görevini aksatma!" % [rank_name(), int(s4.get("xp", 0)), maxi(0, bitis - Game.day), int(s4.get("kacirilan", 0))], [["Emredersiniz!", Callable()]])
			else:
				main.hud.show_dialog(p.display_name if is_instance_valid(p) else "Komutan", "Burası yükümlü er bölüğü. Acemiler burada asker olur.", [])

func terhis_sor(nm: String) -> void :
	var s: = st()
	main.hud.show_dialog(nm, "Tebrikler %s! Yükümlü askerliğini tamamladın, terhissin.\nİstersen sözleşmeli er olarak orduda kalabilirsin: günlük %d ₺ maaş (rütbeyle artar), garnizonda görevler, komutan görevleri." % [rank_name(), SOZLESMELI_MAAS],
		[["Eve dön (terhis ol)", func(): _terhis_eve()], ["Sözleşmeli er ol (günlük %d ₺)" % SOZLESMELI_MAAS, func(): _terhis_sozlesmeli()], ["Biraz düşüneyim", Callable()]])

func _terhis_eve() -> void :
	var s: = st()
	s["durum"] = "bitti"
	s["gorev"] = {}
	_save(s)
	Game.flags["celp"]["durum"] = "bitti"
	_zimmet_al()
	main.askeriye._return_items()
	Game.flags.erase("asker_uniforma")
	main.askeriye._refresh_player_look()
	_isinla(P["cikis"])
	_lbl.visible = false
	_marker.visible = false
	main.hud.show_banner("TERHİS!", "Vatan borcun ödendi. Mahalle seni bekliyor.", Color(1.0, 0.85, 0.3))

func _terhis_sozlesmeli() -> void :
	var s: = st()
	s["durum"] = "bitti"
	s["gorev"] = {}
	_save(s)
	Game.flags["celp"]["durum"] = "bitti"
	_zimmet_al()
	Game.flags["asker"] = {"r": int(s.get("r", 0)), "xp": int(s.get("xp", 0)), "gun": Game.day, "maas_gun": Game.day, "ictima_gun": -1, "maas_taban": SOZLESMELI_MAAS}
	Game.flags["askeriye_gorevde"] = true
	Game.flags["asker_uniforma"] = true
	Game.add_item("mpt55", 1, true)
	Game.mag["mpt55"] = 30
	Game.ammo["556"] = 120
	Game.flags["asker_zimmet"] = ["mpt55"]
	Game.inventory_changed.emit()
	main.askeriye._refresh_player_look()
	main.askeriye._girdi = true
	_isinla(Vector3(1350.0, 0.3, -88.0))
	_lbl.visible = false
	_marker.visible = false
	main.hud.show_dialog("Garnizon Personel Bürosu", "Hayırlı olsun, artık sözleşmeli %s'sın! Günlük maaşın %d ₺.\nZimmetine MPT-55 verildi. Komutanlardan görev alabilir, garnizonun her yerinde görev yapabilirsin." % [Askeriye.RUTBE[int(s.get("r", 0))][0], main.askeriye.maas()], [["Emredersiniz!", Callable()]])

# ---------------------------------------------------------------- çit kapısı
func _kapi(delta: float) -> void :
	var kb: StaticBody3D = main.world.get_meta("yukumlu_kapi") if main.world.has_meta("yukumlu_kapi") else null
	if kb == null or not is_instance_valid(kb):
		return
	var pl: Node3D = main.player
	var pp: Vector3 = pl.global_position
	if pl.vehicle != null and is_instance_valid(pl.vehicle):
		pp = (pl.vehicle as Node3D).global_position
	var kp: Vector3 = P["kapi"]
	var near: = Vector2(pp.x, pp.z).distance_to(Vector2(kp.x, kp.z)) < 9.0
	var in_mil: bool = pl.vehicle != null and str(pl.vehicle.get("kind")) == "askeri"
	var ok: bool = (rank_any() >= 1 or (sofor_aktif() and in_mil)) and not main.askeriye.alarm_on()
	_kapi_k = move_toward(_kapi_k, 1.0 if (ok and near) else 0.0, delta * 0.9)
	kb.collision_layer = 0 if _kapi_k > 0.85 else 1
	var kn: = kb.get_node_or_null("Kanat") as Node3D
	if kn:
		kn.position.x = - _kapi_k * (float(P["kapi_w"]) - 0.3)
	if near and not ok and _kapi_k < 0.05 and pl.vehicle == null:
		if int(Time.get_ticks_msec() / 250) % 24 == 0:
			main.hud.show_notify("Çit kapısı: geçiş yalnızca ONBAŞI ve üstü rütbeler için.")

# ---------------------------------------------------------------- NPC'ler (askeriye spawn ederken çağırır)
func spawn_people(ask: Askeriye) -> void :
	if P.is_empty():
		return
	var b: Rect2 = P["bina"]
	komutan = ask._person("yuk_komutan", 7, P["komutan"], PI, "", ["Toparlanın!", "Bölük, hazır ol!", "Şafak sayan acemiler..."], "", [], "asker_kep", "yukumlu_komutan")
	komutan.interact.action_id = "yukumlu"
	komutan.interact.data = ["komutan", komutan]
	# içtima sırası
	var ic: Vector3 = P["ictima"]
	for k in 8:
		ask._person("yuk_er%d" % k, 0, ic + Vector3(-7.0 + (k % 4) * 2.2, 0, -3.0 + float(k / 4) * 2.0), PI, "", ["Şafak 140...", "Annemi özledim.", "Kantinden tost alacağım."], "", [], "asker_bere")
	# koğuş
	for k in 3:
		ask._person("yuk_kog%d" % k, 0, Vector3(b.position.x + 2.75 + k * 3.3, 0.12, b.end.y - 2.7), PI, "sit", ["Mektup yazıyorum.", "Yatak düzeltmeyi kim sever ki?"], "", [], "asker_bere")
	# yemekhane: aşçı ve yemek yiyenler
	ask._person("yuk_asci", 0, Vector3(1341.5, 0.12, b.end.y - 0.6), PI, "cook", ["Sıradaki!", "Tepsileri al!"], "", [], "asker_bere", "asker_yemek")
	for k in 4:
		ask._person("yuk_yer%d" % k, 0, Vector3(1339.0 + (k % 2) * 6.2, 0.12, -9.5 + float(k / 2) * 3.4), 0.0, "sit_eat", ["Fasulye güzel olmuş.", "Ekmek var mı?"], "", [], "asker_bere")
	# bando
	var bc: Vector2 = (P["bando_yer"] as Rect2).get_center()
	var bx: float = (P["bando_yer"] as Rect2).position.x
	for k in 6:
		ask._person("yuk_bando%d" % k, 0, Vector3(bx + 3.0 + (k % 3) * 5.0, 0.06, bc.y - 2.0 + float(k / 3) * 4.0), PI, "guard", ["İzmir Marşı'nı bir daha!", "Ritmi tutturun!"], "", [], "asker_kep")
	# komutan aracı
	var pk: Rect2 = P["park"]
	var car: Car = main.spawn_car(Vector3(pk.position.x + 3.5, 0.3, pk.position.y + 3.0), 0.0, "askeri", Color(0.26, 0.29, 0.16), "", "askeri_jip")
	if car != null:
		car.display_name = "Komutan Aracı"
		ask.vehicles.append(car)
	# nöbetçi (oyuncu nöbetteyken de yanında)
	ask._person("yuk_nobetci", 1, P["kulube"] + Vector3(1.6, 0, 0), PI, "guard", ["Kapıdan yalnızca onbaşı ve üstü geçer."], "mpt55", [], "asker_kask")

# ---------------------------------------------------------------- bando davulu (prosedürel ses)
static func _davul_ses() -> AudioStreamWAV:
	var hz: = 22050
	var bpm: = 112.0
	var beat: = 60.0 / bpm
	var n: = int(hz * beat * 4.0)
	var data: = PackedByteArray()
	data.resize(n * 2)
	var desen: = [[0.0, "bas"], [1.0, "tr"], [1.5, "tr"], [2.0, "bas"], [3.0, "tr"], [3.25, "tr"], [3.5, "tr"]]
	var buf: = PackedFloat32Array()
	buf.resize(n)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 7
	for d in desen:
		var s0: = int(float(d[0]) * beat * hz)
		var ln: = int(hz * 0.35)
		for i in ln:
			if s0 + i >= n:
				break
			var t: = float(i) / hz
			var v: = 0.0
			if d[1] == "bas":
				v = sin(TAU * (55.0 + 60.0 * exp(- t * 30.0)) * t) * exp(- t * 9.0) * 0.9
			else:
				v = (rng.randf() * 2.0 - 1.0) * exp(- t * 28.0) * 0.45 + sin(TAU * 190.0 * t) * exp(- t * 35.0) * 0.25
			buf[s0 + i] += v
	for i in n:
		var x: = clampi(int(clampf(buf[i], -1.0, 1.0) * 30000.0), -32768, 32767)
		data.encode_s16(i * 2, x)
	var w: = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = hz
	w.stereo = false
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = n
	return w
