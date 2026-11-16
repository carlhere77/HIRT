class_name YouTubeService
extends RefCounted
## v0.62.0: YouTube iletişimi — yalnız resmî yollar.
## * Arama: YouTube'un kendi web sayfası (youtube.com/results) gömülü tarayıcıda açılır; API anahtarı gerekmez.
## * Oynatma: resmî YouTube IFrame Player API. Oynatıcı sayfası oyunun içindeki küçük yerel HTTP sunucusundan
##   (http://127.0.0.1:<port>/player.html) verilir; IFrame API'nin geçerli bir "origin" istemesi bu yüzden.
## Oynatıcıya dokunulmaz: denetimler, reklamlar, logo ve bağlantılar YouTube'un kendisinindir. Oyun yalnız API'nin
## belgelediği komutları kullanır (playVideo, pauseVideo, stopVideo, setVolume). Video indirilmez, akış çıkarılmaz.

const HOME_URL: = "https://www.youtube.com/"
const BLANK_URL: = "about:blank"

## Resmî IFrame API ile oynatıcı sayfası. Oyun ile sayfa arasındaki köprü: window.sendIpcMessage (godot_cef).
const PLAYER_HTML: = """<!doctype html>
<html><head><meta charset="utf-8">
<meta name="referrer" content="strict-origin-when-cross-origin">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>HIRT TV</title>
<style>html,body{margin:0;width:100%;height:100%;background:#000;overflow:hidden}#p{width:100%;height:100%}</style>
</head><body><div id="p"></div>
<script>
var vid = new URLSearchParams(location.search).get('v') || '';
var vol = parseInt(new URLSearchParams(location.search).get('vol') || '80', 10);
var player = null;
function send(o){ try { if (window.sendIpcMessage) window.sendIpcMessage(JSON.stringify(o)); } catch (e) {} }
var tag = document.createElement('script');
tag.src = 'https://www.youtube.com/iframe_api';
document.head.appendChild(tag);
function onYouTubeIframeAPIReady() {
  player = new YT.Player('p', {
    width: '100%', height: '100%', videoId: vid,
    playerVars: { playsinline: 1, controls: 1, rel: 0, origin: location.origin },
    events: {
      onReady: function (e) { e.target.setVolume(vol); e.target.playVideo(); send({t: 'ready'}); },
      onStateChange: function (e) { send({t: 'state', s: e.data}); },
      onError: function (e) { send({t: 'error', c: e.data}); }
    }
  });
}
window.hirt = {
  play: function () { if (player && player.playVideo) player.playVideo(); },
  pause: function () { if (player && player.pauseVideo) player.pauseVideo(); },
  stop: function () { if (player && player.stopVideo) player.stopVideo(); },
  vol: function (v) { if (player && player.setVolume) player.setVolume(v); }
};
setInterval(function () {
  if (player && player.getCurrentTime) send({t: 'time', c: player.getCurrentTime(), d: player.getDuration()});
}, 1000);
</script></body></html>
"""

var port: int = 0
var _server: TCPServer
var _peers: Array = []   # [StreamPeerTCP, gelen veri, başlangıç zamanı]

func start() -> bool:
	if _server != null and _server.is_listening():
		return true
	_server = TCPServer.new()
	for p in range(47630, 47660):
		if _server.listen(p, "127.0.0.1") == OK:
			port = p
			return true
	push_warning("YouTubeService: yerel oynatıcı sunucusu açılamadı")
	_server = null
	return false

func stop() -> void:
	for pe in _peers:
		(pe[0] as StreamPeerTCP).disconnect_from_host()
	_peers.clear()
	if _server != null:
		_server.stop()
	_server = null

## Her karede çağrılır: bekleyen bağlantılara oynatıcı sayfasını verir (yalnız 127.0.0.1'den)
func poll() -> void:
	if _server == null:
		return
	while _server.is_connection_available():
		var c: StreamPeerTCP = _server.take_connection()
		if c != null:
			_peers.append([c, PackedByteArray(), Time.get_ticks_msec()])
	var keep: Array = []
	for pe in _peers:
		var c2: StreamPeerTCP = pe[0]
		c2.poll()
		var st: = c2.get_status()
		if st != StreamPeerTCP.STATUS_CONNECTED:
			continue
		var n: = c2.get_available_bytes()
		if n > 0:
			var r: Array = c2.get_partial_data(n)
			if r[0] == OK:
				pe[1] = (pe[1] as PackedByteArray) + (r[1] as PackedByteArray)
		var txt: = (pe[1] as PackedByteArray).get_string_from_utf8()
		if txt.find("\r\n\r\n") >= 0:
			_respond(c2, txt)
			c2.disconnect_from_host()
		elif Time.get_ticks_msec() - int(pe[2]) < 5000:
			keep.append(pe)
		else:
			c2.disconnect_from_host()
	_peers = keep

func _respond(c: StreamPeerTCP, req: String) -> void:
	var line: = req.get_slice("\r\n", 0)
	var path: = line.get_slice(" ", 1)
	var body: PackedByteArray
	var head: String
	if line.begins_with("GET ") and (path.begins_with("/player.html") or path == "/"):
		body = PLAYER_HTML.to_utf8_buffer()
		head = "HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nCache-Control: no-store\r\n"
	else:
		body = "not found".to_utf8_buffer()
		head = "HTTP/1.1 404 Not Found\r\nContent-Type: text/plain\r\n"
	head += "Content-Length: %d\r\nConnection: close\r\n\r\n" % body.size()
	c.put_data(head.to_utf8_buffer() + body)

func player_url(video_id: String, volume: int) -> String:
	return "http://127.0.0.1:%d/player.html?v=%s&vol=%d" % [port, video_id.uri_encode(), clampi(volume, 0, 100)]

func is_player_url(u: String) -> bool:
	return u.begins_with("http://127.0.0.1:%d/" % port)

static func search_url(query: String) -> String:
	var q: = query.strip_edges()
	if q == "":
		return HOME_URL
	return "https://www.youtube.com/results?search_query=" + q.uri_encode()

## YouTube sayfasında bir videoya tıklanınca adresten video kimliği çıkar (watch?v=, youtu.be/, /shorts/)
static func video_id_from_url(u: String) -> String:
	var url: = u.strip_edges()
	var host_ok: = url.contains("youtube.com/") or url.contains("youtu.be/")
	if not host_ok:
		return ""
	var id: = ""
	if url.contains("/watch"):
		var q: = url.get_slice("?", 1)
		for part in q.split("&"):
			if part.begins_with("v="):
				id = part.substr(2)
	elif url.contains("youtu.be/"):
		id = url.get_slice("youtu.be/", 1).get_slice("?", 0)
	elif url.contains("/shorts/"):
		id = url.get_slice("/shorts/", 1).get_slice("?", 0)
	id = id.get_slice("#", 0)
	# YouTube video kimlikleri 11 karakter: harf, rakam, - ve _
	if id.length() != 11:
		return ""
	for ch in id:
		if not (ch in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_"):
			return ""
	return id

static func js_play() -> String:
	return "window.hirt && hirt.play();"

static func js_pause() -> String:
	return "window.hirt && hirt.pause();"

static func js_stop() -> String:
	return "window.hirt && hirt.stop();"

static func js_volume(v: int) -> String:
	return "window.hirt && hirt.vol(%d);" % clampi(v, 0, 100)
