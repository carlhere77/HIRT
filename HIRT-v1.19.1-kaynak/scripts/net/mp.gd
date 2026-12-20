extends Node
## Arkadaşlarınla Oyna — sunucusuz (VDS'siz) host modeli. Autoload: MP
## - Bir oyuncu odayı kurar (host = sunucu), diğerleri katılır. En az 2 kişi olunca host başlatır. En fazla 4 kişi.
## - Bağlantı: aynı ağda otomatik oda listesi (UDP yayın), internette oda kodu (kurucunun dış IP'si, UPnP ile port açılır)
##   ya da Radmin VPN / ZeroTier gibi sanal ağ IP'si.
## - Herkes kendi kayıtlı karakteriyle girer; çok oyunculu oturumda kayıt dosyalarına YAZILMAZ.
## - Aşama 1 (bu sürüm): oyuncular, sürdükleri araçlar, silah/yumruk hasarı (PvP), ateş efektleri, sohbet,
##   ortak saat (host'un saati). NPC/trafik/polis/görev paylaşımı sonraki aşamalarda.

signal lobi_degisti
signal oda_listesi_degisti
signal durum_mesaji(t: String)   # (son_mesaj da tutulur)
signal basladi
signal sohbet_geldi(ad: String, t: String)

const PORT: = 27015
const KESIF_PORT: = 27016
const MAX_OYUNCU: = 4
const MIN_OYUNCU: = 2
const SURUM: = "1.19"
const ALFABE: = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"   # 32 karakter (karışan harfler yok)

var aktif: = false          # lobide ya da oyunda
var oyunda: = false
var host: = false
var oda_adi: = ""
var ad: = "Oyuncu"
var oyuncular: Dictionary = {}     # peer_id -> {"ad":..}
var kod: = ""
var dis_ip: = ""
var yerel_ipler: Array = []
var upnp_durum: = ""
var lan_odalar: Dictionary = {}    # "ip" -> {"ad","n","max","t","ip"}
var main: Node = null
var avatarlar: Dictionary = {}     # peer_id -> UzakOyuncu

var _peer: ENetMultiplayerPeer
var _yayin: PacketPeerUDP
var _dinle: PacketPeerUDP
var _yayin_t: = 0.0
var _gonder_t: = 0.0
var _saat_t: = 0.0
var _upnp: UPNP
var _upnp_thread: Thread
var _son_poz: = ""
var _yakin_isinlandi: = false
var _sohbet_ui: Control
var son_mesaj: = ""
var hazirlaniyor: = false
var _katil_kod: = ""
var _stun: Dictionary = {}
var _stun_t: = 0.0
var _eslestir: MPEslestir
var sayac: = {"gonder": 0, "al": 0, "al_red": 0}

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	durum_mesaji.connect( func(t: String): son_mesaj = t)
	_eslestir = MPEslestir.new()
	add_child(_eslestir)
	_eslestir.kurucu_bulundu.connect(_kurucu_bulundu)
	_eslestir.hata.connect( func(t: String):
		if aktif and not host and _peer == null:
			durum_mesaji.emit(t)
			ayril())
	multiplayer.peer_connected.connect(_peer_geldi)
	multiplayer.peer_disconnected.connect(_peer_gitti)
	multiplayer.connected_to_server.connect(_baglandi)
	multiplayer.connection_failed.connect(_baglanamadi)
	multiplayer.server_disconnected.connect(_sunucu_gitti)

func benim_id() -> int:
	return multiplayer.get_unique_id() if _peer != null else 1

# ---------------------------------------------------------------- oda kur / katıl / ayrıl
func oda_kur(p_oda: String, p_ad: String) -> bool:
	ayril()
	ad = _temiz_ad(p_ad)
	oda_adi = p_oda.strip_edges().left(28) if p_oda.strip_edges() != "" else "%s'in odası" % ad
	host = true
	aktif = true
	oyunda = false
	hazirlaniyor = true
	oyuncular = {1: {"ad": ad}}
	yerel_ipler = _yerel_ipler()
	kod = MPEslestir.yeni_kod()
	dis_ip = ""
	upnp_durum = ""
	# önce aynı porttan STUN (dış adres), sonra UPnP; ardından sunucu açılır
	_upnp_thread = Thread.new()
	_upnp_thread.start(_hazirlik_is)
	lobi_degisti.emit()
	return true

func _hazirlik_is() -> void :
	var stun: = MPEslestir.stun_sorgu(PORT)
	var u: = UPNP.new()
	var up: = {"ok": false, "ip": ""}
	if u.discover(2000, 2, "InternetGatewayDevice") == UPNP.UPNP_RESULT_SUCCESS and u.get_gateway() != null and u.get_gateway().is_valid_gateway():
		up["ok"] = u.add_port_mapping(PORT, PORT, "HIRT", "UDP", 0) == UPNP.UPNP_RESULT_SUCCESS
		up["ip"] = u.query_external_address()
	_hazir.call_deferred(stun, up, u)

func _hazir(stun: Dictionary, up: Dictionary, u: UPNP) -> void :
	if _upnp_thread != null:
		_upnp_thread.wait_to_finish()
		_upnp_thread = null
	if not host or not aktif:
		return
	_upnp = u if bool(up.get("ok", false)) else null
	_peer = ENetMultiplayerPeer.new()
	var e: = _peer.create_server(PORT, MAX_OYUNCU - 1)
	if e != OK:
		_peer = null
		hazirlaniyor = false
		durum_mesaji.emit("Oda kurulamadı (port %d kullanımda olabilir)." % PORT)
		ayril()
		return
	multiplayer.multiplayer_peer = _peer
	hazirlaniyor = false
	_stun = stun
	dis_ip = str(up.get("ip", "")) if str(up.get("ip", "")) != "" else str(stun.get("ip", ""))
	var dis_port: = PORT if bool(up.get("ok", false)) else int(stun.get("port", PORT))
	if dis_ip != "":
		_eslestir.kurucu_baslat(kod, {"ip": dis_ip, "port": dis_port, "upnp": bool(up.get("ok", false)), "lan": yerel_ipler, "ad": oda_adi, "surum": SURUM})
		upnp_durum = ""
	else:
		upnp_durum = "İnternete çıkılamadı: arkadaşların odayı aynı ağdaki listeden bulabilir."
	_yayin = PacketPeerUDP.new()
	_yayin.set_broadcast_enabled(true)
	lobi_degisti.emit()

func katil(adres: String, p_ad: String) -> bool:
	ayril()
	ad = _temiz_ad(p_ad)
	var t: = adres.strip_edges().replace(" ", "")
	if t.length() == 6 and t.is_valid_int():
		aktif = true
		host = false
		oyuncular = {}
		durum_mesaji.emit("Oda aranıyor…")
		_katil_kod = t
		_eslestir.kurucu_ara(t)
		lobi_degisti.emit()
		return true
	var ip: = kod_coz(adres)
	if ip == "":
		durum_mesaji.emit("Geçersiz oda kodu. 6 haneli kodu yaz.")
		return false
	return _baglan(ip, PORT, 0)

func _baglan(ip: String, port: int, yerel_port: int) -> bool:
	_peer = ENetMultiplayerPeer.new()
	var e: = _peer.create_client(ip, port, 0, 0, 0, yerel_port)
	if e != OK:
		_peer = null
		durum_mesaji.emit("Bağlantı başlatılamadı.")
		aktif = false
		lobi_degisti.emit()
		return false
	multiplayer.multiplayer_peer = _peer
	host = false
	aktif = true
	oyunda = false
	oyuncular = {}
	durum_mesaji.emit("Odaya bağlanılıyor…")
	lobi_degisti.emit()
	return true

func _kurucu_bulundu(b: Dictionary) -> void :
	if not aktif or host or _katil_kod == "":
		return
	if str(b.get("surum", SURUM)) != SURUM:
		durum_mesaji.emit("Oda farklı oyun sürümünde (%s). Herkes aynı sürümü kullanmalı." % str(b.get("surum", "?")))
		ayril()
		return
	durum_mesaji.emit("Oda bulundu, bağlanılıyor…")
	var t: = Thread.new()
	_upnp_thread = t
	t.start(_katil_is.bind(b, _katil_kod))

func _katil_is(b: Dictionary, k: String) -> void :
	var yp: = 27100 + randi() % 800
	var dis: = MPEslestir.stun_sorgu(yp)
	_katil_devam.call_deferred(b, k, yp, dis)

func _katil_devam(b: Dictionary, k: String, yp: int, dis: Dictionary) -> void :
	if _upnp_thread != null:
		_upnp_thread.wait_to_finish()
		_upnp_thread = null
	if not aktif or host:
		return
	var hedef_ip: = str(b.get("ip", ""))
	var hedef_port: = int(b.get("port", PORT))
	# aynı dış IP = aynı ev/ağ: kurucunun yerel IP'sine bağlan
	if not dis.is_empty() and str(dis.get("ip", "")) == hedef_ip and not (b.get("lan", []) as Array).is_empty():
		hedef_ip = str(b["lan"][0])
		hedef_port = PORT
	elif not dis.is_empty():
		_eslestir.katilan_bildir(k, dis)
	# kurucu delik açsın diye kısa bekle, sonra bağlan
	await get_tree().create_timer(2.5 if not dis.is_empty() else 0.1).timeout
	if not aktif or host:
		return
	_baglan(hedef_ip, hedef_port, yp)

func ayril() -> void :
	if _peer != null:
		_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	_peer = null
	if _upnp != null and host:
		var u: = _upnp
		var t: = Thread.new()
		t.start( func(): u.delete_port_mapping(PORT, "UDP"))
		t.wait_to_finish()
	_upnp = null
	if _eslestir:
		_eslestir.durdur()
	_katil_kod = ""
	hazirlaniyor = false
	_stun = {}
	host = false
	aktif = false
	var oyundaydi: = oyunda
	oyunda = false
	oyuncular.clear()
	for id in avatarlar.keys():
		_avatar_sil(id)
	if _yayin:
		_yayin.close()
	_yayin = null
	_yakin_isinlandi = false
	if _sohbet_ui != null and is_instance_valid(_sohbet_ui):
		_sohbet_ui.queue_free()
	_sohbet_ui = null
	if oyundaydi and main != null and is_instance_valid(main):
		main.hud.show_notify("Çok oyunculu oturum sona erdi. (Bu oturumda kayıt kapalı kalır.)")
	lobi_degisti.emit()

func baslatilabilir() -> bool:
	return host and not oyunda and _peer != null and oyuncular.size() >= MIN_OYUNCU

## Kurucu oyunu kaydetti: katılanlar da kendi karakterlerini kaydeder.
func kurucu_kaydetti() -> void :
	if oyunda and host and _peer != null:
		_kaydet.rpc()

@rpc("authority", "reliable")
func _kaydet() -> void :
	if main == null or not is_instance_valid(main) or not main.get("_started") or main.player == null:
		return
	Game.set_meta("mp_izin", true)
	Game.save_game(main.player.global_position, Game.current_slot)
	Game.remove_meta("mp_izin")
	main.hud.show_notify("Oda kurucusu kaydetti — senin ilerlemen de kaydedildi.")

func baslat() -> void :
	if not baslatilabilir():
		return
	_baslat.rpc()

@rpc("authority", "call_local", "reliable")
func _baslat() -> void :
	oyunda = true
	_eslestir.durdur()
	if not host:
		Game.set_meta("mp", true)    # katılanlar kendi başına kayıt yazmaz; kurucu kaydedince herkes kaydeder
	_yakin_isinlandi = host
	basladi.emit()
	if main != null and is_instance_valid(main):
		var son: int = Game.latest_slot()
		main.menus.hide_all()
		if son >= 0:
			main._on_menu_request("continue", son)
		else:
			main._on_menu_request("new_game", null)

# ---------------------------------------------------------------- lobi protokolü
func _baglandi() -> void :
	_kayit.rpc_id(1, ad, SURUM)

func _baglanamadi() -> void :
	durum_mesaji.emit("Odaya bağlanılamadı. Kod/IP doğru mu, oda kurucusunun portu açık mı?")
	ayril()

func _sunucu_gitti() -> void :
	_dbg("sunucu_gitti")
	durum_mesaji.emit("Oda kurucusu ayrıldı, oda kapandı.")
	ayril()

func _peer_geldi(id: int) -> void :
	_dbg("peer_geldi %d" % id)
	# yükleme/takılma anlarında bağlantı kopmasın: zaman aşımı 20-60 sn
	if _peer != null:
		var pp: ENetPacketPeer = _peer.get_peer(id)
		if pp != null:
			pp.set_timeout(64, 20000, 60000)

func _dbg(t: String) -> void :
	if OS.has_environment("HIRT_SCEN"):
		print("MPDBG %d %s" % [Time.get_ticks_msec(), t])

func _peer_gitti(id: int) -> void :
	_dbg("peer_gitti %d" % id)
	if oyuncular.has(id):
		var a: String = oyuncular[id]["ad"]
		oyuncular.erase(id)
		if main != null and is_instance_valid(main) and oyunda:
			main.hud.show_notify("%s oyundan ayrıldı." % a)
	_avatar_sil(id)
	if host:
		_lobi.rpc(oyuncular, oda_adi, oyunda)
	lobi_degisti.emit()

@rpc("any_peer", "reliable")
func _kayit(p_ad: String, surum: String) -> void :
	if not host:
		return
	var id: = multiplayer.get_remote_sender_id()
	if surum != SURUM:
		_red.rpc_id(id, "Oyun sürümleri farklı (oda: %s, sen: %s). Herkes aynı sürümü kullanmalı." % [SURUM, surum])
		return
	if oyunda:
		_red.rpc_id(id, "Oyun başladı, odaya artık katılınamaz.")
		return
	if oyuncular.size() >= MAX_OYUNCU:
		_red.rpc_id(id, "Oda dolu (en fazla %d kişi)." % MAX_OYUNCU)
		return
	var nm: = _temiz_ad(p_ad)
	for k in oyuncular:
		if str(oyuncular[k]["ad"]) == nm:
			nm += " %d" % (oyuncular.size() + 1)
	oyuncular[id] = {"ad": nm}
	_lobi.rpc(oyuncular, oda_adi, oyunda)
	lobi_degisti.emit()

@rpc("authority", "reliable")
func _red(neden: String) -> void :
	durum_mesaji.emit(neden)
	ayril.call_deferred()

@rpc("authority", "call_local", "reliable")
func _lobi(liste: Dictionary, p_oda: String, p_oyunda: bool) -> void :
	oyuncular = liste.duplicate(true)
	oda_adi = p_oda
	if not host:
		durum_mesaji.emit("")
	lobi_degisti.emit()

# ---------------------------------------------------------------- oda kodu, IP, UPnP, LAN keşfi
func kod_uret(ip: String) -> String:
	var p: = ip.split(".")
	if p.size() != 4:
		return ""
	var n: = 0
	for s in p:
		n = n * 256 + int(s)
	var t: = ""
	for i in 7:
		t = ALFABE[n % 32] + t
		n = n / 32
	return "HRT-" + t.left(4) + "-" + t.substr(4)

## Oda kodu (HRT-XXXX-XXX) ya da doğrudan IP'yi IP'ye çevirir.
func kod_coz(s: String) -> String:
	s = s.strip_edges()
	var r: = RegEx.new()
	r.compile("^\\d{1,3}(\\.\\d{1,3}){3}$")
	var ipp: = s.split(":")[0]
	if r.search(ipp) != null:
		return ipp
	if s.to_lower() == "localhost":
		return "127.0.0.1"
	var t: = s.to_upper().replace("-", "").replace(" ", "")
	if t.begins_with("HRT"):
		t = t.substr(3)
	if t.length() != 7:
		return ""
	var n: = 0
	for ch in t:
		var v: = ALFABE.find(ch)
		if v < 0:
			return ""
		n = n * 32 + v
	if n > 0xFFFFFFFF:
		return ""
	return "%d.%d.%d.%d" % [(n >> 24) & 255, (n >> 16) & 255, (n >> 8) & 255, n & 255]

func _yerel_ipler() -> Array:
	var out: = []
	for a in IP.get_local_addresses():
		if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254."):
			out.append(a)
	return out

## Radmin VPN (26.x) / ZeroTier gibi sanal ağ IP'si varsa onu öne al.
func vpn_ip() -> String:
	for a in yerel_ipler:
		if a.begins_with("26.") or a.begins_with("25."):
			return a
	return ""

func _upnp_baslat() -> void :
	_upnp = UPNP.new()
	_upnp_thread = Thread.new()
	_upnp_thread.start(_upnp_is.bind(_upnp))

func _upnp_is(u: UPNP) -> void :
	var sonuc: = {"ok": false, "ip": ""}
	if u.discover(2000, 2, "InternetGatewayDevice") == UPNP.UPNP_RESULT_SUCCESS and u.get_gateway() != null and u.get_gateway().is_valid_gateway():
		var r: = u.add_port_mapping(PORT, PORT, "HIRT", "UDP", 0)
		sonuc["ok"] = r == UPNP.UPNP_RESULT_SUCCESS
		sonuc["ip"] = u.query_external_address()
	_upnp_bitti.call_deferred(sonuc)

func _upnp_bitti(s: Dictionary) -> void :
	if _upnp_thread != null:
		_upnp_thread.wait_to_finish()
		_upnp_thread = null
	if not host:
		return
	dis_ip = str(s.get("ip", ""))
	if dis_ip != "" and dis_ip.count(".") == 3:
		kod = kod_uret(dis_ip)
		upnp_durum = "Port açıldı. İnternetten bu kodla katılabilirler." if bool(s.get("ok", false)) else "Modem portu otomatik açamadı. Kod çalışmazsa UDP %d portunu aç ya da Radmin VPN kullan." % PORT
	else:
		upnp_durum = "Modem UPnP desteklemiyor. Aynı ağdakiler listeden, uzaktakiler Radmin VPN/ZeroTier IP'siyle katılabilir."
	lobi_degisti.emit()

func kesif_baslat() -> void :
	if _dinle != null:
		return
	_dinle = PacketPeerUDP.new()
	if _dinle.bind(KESIF_PORT) != OK:
		_dinle = null

func kesif_durdur() -> void :
	if _dinle:
		_dinle.close()
	_dinle = null
	lan_odalar.clear()

func _nat_canli(delta: float) -> void :
	if not host or _peer == null or _stun.is_empty() or _peer.host == null:
		return
	_stun_t -= delta
	if _stun_t <= 0.0:
		_stun_t = 20.0
		var ip: = IP.resolve_hostname("stun.l.google.com", IP.TYPE_IPV4)
		if ip != "":
			var req: = PackedByteArray([0x00, 0x01, 0x00, 0x00, 0x21, 0x12, 0xA4, 0x42, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])
			_peer.host.socket_send(ip, 19302, req)

func _kesif_isle(delta: float) -> void :
	if host and aktif and not oyunda and _yayin != null:
		_yayin_t -= delta
		if _yayin_t <= 0.0:
			_yayin_t = 1.0
			var pk: = JSON.stringify({"hirt": SURUM, "ad": oda_adi, "n": oyuncular.size(), "max": MAX_OYUNCU}).to_utf8_buffer()
			for hedef in ["255.255.255.255", "127.0.0.1"]:
				_yayin.set_dest_address(hedef, KESIF_PORT)
				_yayin.put_packet(pk)
	if _dinle != null:
		var degisti: = false
		while _dinle.get_available_packet_count() > 0:
			var data: = _dinle.get_packet()
			var ip: = _dinle.get_packet_ip()
			var d: Variant = JSON.parse_string(data.get_string_from_utf8())
			if d is Dictionary and d.has("hirt"):
				lan_odalar[ip] = {"ad": str(d.get("ad", "?")), "n": int(d.get("n", 1)), "max": int(d.get("max", 4)), "t": Time.get_ticks_msec(), "ip": ip, "surum": str(d["hirt"])}
				degisti = true
		for k in lan_odalar.keys():
			if Time.get_ticks_msec() - int(lan_odalar[k]["t"]) > 3500:
				lan_odalar.erase(k)
				degisti = true
		if degisti:
			oda_listesi_degisti.emit()

# ---------------------------------------------------------------- oyun içi senkron
var _dbg_t: = 0.0
var _son_kare: = 0
func _process(delta: float) -> void :
	var simdi: = Time.get_ticks_msec()
	if _son_kare > 0 and simdi - _son_kare > 3000 and oyunda:
		_dbg("UZUN KARE %d ms" % (simdi - _son_kare))
	_son_kare = simdi
	_kesif_isle(delta)
	_nat_canli(delta)
	if not oyunda or _peer == null:
		return
	if main == null or not is_instance_valid(main) or not main.get("_started") or main.player == null:
		return
	if _sohbet_ui == null or not is_instance_valid(_sohbet_ui):
		_sohbet_ui = MPSohbet.new()
		_sohbet_ui.main = main
		main.hud.root.add_child(_sohbet_ui)
	_gonder_t -= delta
	if _gonder_t <= 0.0:
		_gonder_t = 1.0 / 15.0
		_durum.rpc(_paket())
		sayac["gonder"] += 1
	if host:
		_saat_t -= delta
		if _saat_t <= 0.0:
			_saat_t = 2.0
			_saat.rpc(Game.day, Game.day_time)

func _paket() -> Array:
	var p: Node3D = main.player
	var m: HumanModel = p.model
	var hv: = Vector2(p.velocity.x, p.velocity.z).length()
	var arac: Array = []
	var v: Node = p.vehicle
	if v != null and is_instance_valid(v) and v is Car:
		var c: Car = v
		arac = [c.model_id, c.body_color, c.global_transform, c.speed]
	return [p.global_position, m.rotation.y, hv, not p.is_on_floor(), m.aim_pitch, m.weapon_id, arac, bool(p.get("down"))]

@rpc("any_peer", "unreliable_ordered")
func _durum(pk: Array) -> void :
	var id: = multiplayer.get_remote_sender_id()
	sayac["al"] += 1
	if not oyunda or main == null or not is_instance_valid(main) or not main.get("_started"):
		sayac["al_red"] += 1
		return
	var av: = _avatar(id)
	if av == null:
		return
	av.durum(pk)
	# ilk durumda host'un yanına ışınlan (herkes aynı yerde başlasın)
	if not _yakin_isinlandi and id == 1 and main.player.vehicle == null:
		_yakin_isinlandi = true
		var hp: Vector3 = pk[0]
		var off: = Vector3(2.2 * float(benim_id() % 3 + 1), 0.2, 1.5)
		main.player.global_position = hp + off
		main.player.velocity = Vector3.ZERO

@rpc("authority", "unreliable_ordered")
func _saat(gun: int, saat: float) -> void :
	if main == null or not is_instance_valid(main):
		return
	if absi(Game.day - gun) > 0 or absf(Game.day_time - saat) > 0.15:
		Game.day = gun
		Game.day_time = saat

## Yerel model animasyon olayı (HumanModel'den): diğerlerine ilet.
func yerel_eylem(tur: String, a: Variant, b: Variant = null, c: Variant = null, d: Variant = null) -> void :
	if not oyunda or _peer == null:
		return
	if tur == "p":
		var key: = str(a)
		if key == _son_poz:
			return
		_son_poz = key
	_eylem.rpc(tur, a, b, c, d)

@rpc("any_peer", "reliable")
func _eylem(tur: String, a: Variant, b: Variant, c: Variant, d: Variant) -> void :
	var av: UzakOyuncu = avatarlar.get(multiplayer.get_remote_sender_id())
	if av != null and is_instance_valid(av):
		av.eylem(tur, a, b, c, d)

func yerel_ates(agiz: Vector3, son: Vector3, silah: String) -> void :
	if not oyunda or _peer == null:
		return
	_ates.rpc(agiz, son, silah)

@rpc("any_peer", "unreliable")
func _ates(agiz: Vector3, son: Vector3, silah: String) -> void :
	if main == null or not is_instance_valid(main) or not main.get("_started"):
		return
	main.fx.tracer(agiz, son)
	main.fx.muzzle(agiz, silah == "pompali" or silah == "altipatlar")
	var w: Dictionary = Game.ITEMS.get(silah, {})
	Sfx.play_at(str(w.get("ses", "pistol")), agiz, main, 0.0, randf_range(0.95, 1.05))

## Yerel oyuncu bir uzak oyuncuya vurdu: kurbanın bilgisayarında hasar uygulanır.
func hasar_gonder(hedef_id: int, dmg: float, heavy: bool, lethal: bool) -> void :
	if not oyunda or _peer == null:
		return
	_hasar.rpc_id(hedef_id, dmg, heavy, lethal)

@rpc("any_peer", "reliable")
func _hasar(dmg: float, heavy: bool, lethal: bool) -> void :
	if main == null or not is_instance_valid(main) or main.player == null:
		return
	var av: UzakOyuncu = avatarlar.get(multiplayer.get_remote_sender_id())
	if av == null:
		return
	main.player.take_hit(av, clampf(dmg, 0.0, 200.0), heavy, lethal)

func gorunum_degisti(lk: Dictionary) -> void :
	if not oyunda or _peer == null:
		return
	_gorunum.rpc(_temiz_look(lk))

func gorunum_herkese() -> void :
	if main != null and main.player != null:
		gorunum_degisti(main.player.model.look)

@rpc("any_peer", "reliable")
func _gorunum(lk: Dictionary) -> void :
	var av: = _avatar(multiplayer.get_remote_sender_id())
	if av != null:
		av.gorunum(lk)

func sohbet(t: String) -> void :
	t = t.strip_edges().left(140)
	if t == "" or _peer == null:
		return
	_sohbet.rpc(ad, t)
	sohbet_geldi.emit(ad, t)

@rpc("any_peer", "reliable")
func _sohbet(kimden: String, t: String) -> void :
	sohbet_geldi.emit(kimden.left(20), t.left(140))

# ---------------------------------------------------------------- avatarlar
func _avatar(id: int) -> UzakOyuncu:
	if id == benim_id() or id == 0 or main == null or not is_instance_valid(main) or not main.get("_started"):
		return null
	var av: UzakOyuncu = avatarlar.get(id)
	if av != null and is_instance_valid(av):
		return av
	av = UzakOyuncu.new()
	av.peer_id = id
	av.ad = str(oyuncular.get(id, {}).get("ad", "Oyuncu"))
	av.main = main
	main.add_child(av)
	avatarlar[id] = av
	# yeni gelen avatar için görünümümüzü (bir kez) tekrar gönder
	gorunum_herkese.call_deferred()
	main.hud.show_notify("%s oyunda." % av.ad)
	return av

func _avatar_sil(id: int) -> void :
	var av: Variant = avatarlar.get(id)
	if av != null and is_instance_valid(av):
		av.sil()
	avatarlar.erase(id)

## Oyun sahnesi (main) kendini bildirir.
func sahne(m: Node) -> void :
	main = m
	avatarlar.clear()

func _temiz_ad(s: String) -> String:
	s = s.strip_edges().left(16)
	return s if s != "" else "Oyuncu"

func _temiz_look(lk: Dictionary) -> Dictionary:
	var out: = {}
	for k in lk:
		var v: Variant = lk[k]
		if v is Object:
			continue
		out[k] = v
	return out

func _exit_tree() -> void :
	ayril()
