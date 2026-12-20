class_name MPEslestir
extends Node
## Oda kodu eşleştirme (kendi sunucumuz yok):
## - Kod defteri: ntfy.sh (ücretsiz, anahtarsız herkese açık mesaj kanalı). Kanal adı kodla türetilir.
##   Kurucu "hirtoda-<kod>" kanalına kendi dış adresini, katılan "hirtoda-<kod>-k" kanalına kendi adresini yazar.
## - Dış adres: STUN (stun.l.google.com) ile öğrenilir; kurucu katılanın adresine UDP "delik açma" paketleri yollar
##   (NAT hole punching). UPnP ile port açılabildiyse doğrudan bağlanılır.
## Bu servisler kapalıysa kod ile katılım çalışmaz; aynı ağdaki oda listesi yine çalışır.

signal kurucu_bulundu(bilgi: Dictionary)
signal hata(t: String)

const NTFY: = "https://ntfy.sh/"
const STUN: = ["stun.l.google.com", "stun1.l.google.com", "stun.cloudflare.com"]
const STUN_PORT: = [19302, 19302, 3478]

var kod: = ""
var _http: HTTPRequest
var _http_k: HTTPRequest
var _kuyruk: Array = []
var _mesgul: = false
var _dinle_t: = 0.0
var _yayin_t: = 0.0
var _son_id: = ""
var kurucu_bilgi: Dictionary = {}
var host_mod: = false

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_http = HTTPRequest.new()
	_http.timeout = 8.0
	add_child(_http)
	_http.request_completed.connect(_bitti)

static func kanal(k: String) -> String:
	return "hirtoda-" + k.strip_edges()

static func yeni_kod() -> String:
	var r: = RandomNumberGenerator.new()
	r.randomize()
	return "%06d" % r.randi_range(100000, 999999)

# ---------------------------------------------------------------- STUN
## Verilen yerel porttan dış (ip, port) adresini öğrenir. Bloklayan kısa çağrı (en çok ~1.5 sn).
static func stun_sorgu(yerel_port: int) -> Dictionary:
	var u: = PacketPeerUDP.new()
	if u.bind(yerel_port) != OK:
		return {}
	var tid: = PackedByteArray()
	for i in 12:
		tid.append(randi() % 256)
	var req: = PackedByteArray([0x00, 0x01, 0x00, 0x00, 0x21, 0x12, 0xA4, 0x42])
	req.append_array(tid)
	var sonuc: = {}
	for si in STUN.size():
		var ip: = IP.resolve_hostname(STUN[si], IP.TYPE_IPV4)
		if ip == "":
			continue
		u.set_dest_address(ip, STUN_PORT[si])
		for deneme in 3:
			u.put_packet(req)
			var t0: = Time.get_ticks_msec()
			while Time.get_ticks_msec() - t0 < 450:
				if u.get_available_packet_count() > 0:
					var r: = u.get_packet()
					sonuc = _stun_coz(r)
					if not sonuc.is_empty():
						u.close()
						return sonuc
				OS.delay_msec(15)
	u.close()
	return sonuc

static func _stun_coz(r: PackedByteArray) -> Dictionary:
	if r.size() < 20 or r[0] != 0x01 or r[1] != 0x01:
		return {}
	var i: = 20
	while i + 4 <= r.size():
		var typ: = (r[i] << 8) | r[i + 1]
		var ln: = (r[i + 2] << 8) | r[i + 3]
		var v: = i + 4
		if (typ == 0x0020 or typ == 0x0001) and ln >= 8 and r[v + 1] == 0x01:
			var port: = (r[v + 2] << 8) | r[v + 3]
			var a: = [r[v + 4], r[v + 5], r[v + 6], r[v + 7]]
			if typ == 0x0020:
				port ^= 0x2112
				a = [a[0] ^ 0x21, a[1] ^ 0x12, a[2] ^ 0xA4, a[3] ^ 0x42]
			return {"ip": "%d.%d.%d.%d" % a, "port": port}
		i = v + ((ln + 3) & ~3)
	return {}

# ---------------------------------------------------------------- ntfy (HTTP kuyruğu)
func _istek(url: String, yontem: int, govde: String, etiket: String) -> void :
	_kuyruk.append([url, yontem, govde, etiket])
	_sonraki()

func _sonraki() -> void :
	if _mesgul or _kuyruk.is_empty():
		return
	var q: Array = _kuyruk.pop_front()
	_mesgul = true
	set_meta("etiket", q[3])
	var e: = _http.request(q[0], ["Content-Type: text/plain"], q[1], q[2])
	if e != OK:
		_mesgul = false
		_cevap(str(q[3]), false, "")
		_sonraki()

func _bitti(res: int, kodu: int, _h: PackedStringArray, govde: PackedByteArray) -> void :
	_mesgul = false
	var et: String = get_meta("etiket", "")
	_cevap(et, res == HTTPRequest.RESULT_SUCCESS and kodu >= 200 and kodu < 300, govde.get_string_from_utf8())
	_sonraki()

func _cevap(et: String, ok: bool, govde: String) -> void :
	match et:
		"kurucu_ara":
			if not ok:
				hata.emit("Kod sorgulanamadı (internet bağlantısını kontrol et).")
				return
			var son: Dictionary = {}
			for satir in govde.split("\n"):
				var d: Variant = JSON.parse_string(satir)
				if d is Dictionary and str(d.get("event", "")) == "message":
					var m: Variant = JSON.parse_string(str(d.get("message", "")))
					if m is Dictionary and str(m.get("t", "")) == "kurucu":
						son = m
			if son.is_empty():
				hata.emit("Bu kodla açık bir oda bulunamadı.")
			else:
				kurucu_bilgi = son
				kurucu_bulundu.emit(son)
		"katilan_dinle":
			if not ok:
				return
			for satir in govde.split("\n"):
				var d: Variant = JSON.parse_string(satir)
				if d is Dictionary and str(d.get("event", "")) == "message":
					_son_id = str(d.get("id", _son_id))
					var m: Variant = JSON.parse_string(str(d.get("message", "")))
					if m is Dictionary and str(m.get("t", "")) == "katilan":
						_delik_ac(str(m.get("ip", "")), int(m.get("port", 0)))

# ---------------------------------------------------------------- kurucu tarafı
func kurucu_baslat(p_kod: String, bilgi: Dictionary) -> void :
	host_mod = true
	kod = p_kod
	bilgi["t"] = "kurucu"
	kurucu_bilgi = bilgi
	_yayin_t = 0.0
	_dinle_t = 1.0
	_son_id = ""

func durdur() -> void :
	host_mod = false
	kod = ""
	_kuyruk.clear()

func _process(delta: float) -> void :
	if not host_mod or kod == "":
		return
	_yayin_t -= delta
	if _yayin_t <= 0.0:
		_yayin_t = 50.0
		_istek(NTFY + kanal(kod), HTTPClient.METHOD_POST, JSON.stringify(kurucu_bilgi), "yayin")
	_dinle_t -= delta
	if _dinle_t <= 0.0:
		_dinle_t = 2.0
		var since: = _son_id if _son_id != "" else "2m"
		_istek(NTFY + kanal(kod) + "-k/json?poll=1&since=" + since, HTTPClient.METHOD_GET, "", "katilan_dinle")

func _delik_ac(ip: String, port: int) -> void :
	if ip == "" or port <= 0:
		return
	var peer: ENetMultiplayerPeer = MP._peer
	if peer == null or peer.host == null:
		return
	for k in 6:
		peer.host.socket_send(ip, port, "hirt-delik".to_utf8_buffer())

# ---------------------------------------------------------------- katılan tarafı
func kurucu_ara(p_kod: String) -> void :
	kod = p_kod
	_istek(NTFY + kanal(kod) + "/json?poll=1&since=12h", HTTPClient.METHOD_GET, "", "kurucu_ara")

func katilan_bildir(p_kod: String, dis: Dictionary) -> void :
	_istek(NTFY + kanal(p_kod) + "-k", HTTPClient.METHOD_POST, JSON.stringify({"t": "katilan", "ip": dis.get("ip", ""), "port": int(dis.get("port", 0))}), "bildir")
