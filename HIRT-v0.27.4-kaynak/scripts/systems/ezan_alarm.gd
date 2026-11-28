class_name EzanAlarm
extends Node
## v0.56.0: "Ezan Vakti Pro" telefon uygulamasının alarm motoru.
##  • Uyanıkken: açık olan her vakit girince telefon çalar (bildirim + alarm sesi).
##  • Uyurken / şekerlemede: alarm açık vakitte uyandırır, tam ekran alarm penceresi (Kalk / 5 dk ertele / Camiye yol).
##  • Alarm sesi: "ezan" (seslendirme klasöründeki imam_ezan*) ya da "zil" (kodla üretilen bip).

const VAKITLER: = ["sabah", "ogle", "ikindi", "aksam", "yatsi"]
var main: Node
var _player: AudioStreamPlayer
var _beep: AudioStreamWAV
var _ring_t: = 0.0
var _tick: = 0.0

func setup(m: Node) -> void:
	main = m
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = AudioStreamPlayer.new()
	_player.bus = "SFX"
	_player.volume_db = -2.0
	_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_player)
	_beep = _make_beep()

static func vakit_saat(id: String) -> float:
	for v in CamiSystem.VAKIT:
		if v[0] == id:
			return float(v[1])
	return 0.0

static func hm(h: float) -> String:
	var hh: = int(floor(h))
	var mm: = int(round((h - hh) * 60.0))
	if mm >= 60:
		hh += 1
		mm -= 60
	return "%02d:%02d" % [posmod(hh, 24), mm]

func enabled(id: String) -> bool:
	var d: Dictionary = Game.flags.get("ezan_alarm", {})
	return bool(d.get(id, true))      # varsayılan: beş vaktin alarmı açık

func set_enabled(id: String, on: bool) -> void:
	var d: Dictionary = Game.flags.get("ezan_alarm", {})
	d[id] = on
	Game.flags["ezan_alarm"] = d

func sound_kind() -> String:
	return str(Game.flags.get("ezan_alarm_ses", "ezan"))

## Sıradaki alarmı açık vakit: [id, saat, kalan_saat]; hiçbiri açık değilse []
func next_alarm(from_h: float = -1.0) -> Array:
	var h: = Game.day_time if from_h < 0.0 else from_h
	var best: Array = []
	for id in VAKITLER:
		if not enabled(id):
			continue
		var t: = vakit_saat(id)
		var rem: = t - h
		if rem <= 0.0:
			rem += 24.0
		if best.is_empty() or rem < float(best[2]):
			best = [id, t, rem]
	return best

func _process(delta: float) -> void:
	if _ring_t > 0.0:
		_ring_t -= delta
		if _ring_t <= 0.0:
			_player.stop()
	if main == null or not main.get("_started") or get_tree().paused:
		return
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.5
	# uyanıkken: vakit girince telefon çalar
	var h: float = Game.day_time
	var fired: Dictionary = Game.flags.get("ezan_alarm_gun", {})
	for id in VAKITLER:
		var t: = vakit_saat(id)
		if h >= t and h < t + 0.25 and int(fired.get(id, -1)) != Game.day:
			fired[id] = Game.day
			Game.flags["ezan_alarm_gun"] = fired
			if enabled(id):
				_ring_awake(id)

func _ring_awake(id: String) -> void:
	var cami = main.get("cami")
	# camideyken telefon susar (ezan zaten minareden okunuyor)
	if cami != null and main.player != null and cami._inside(main.player.global_position):
		return
	# v0.58.0: minarenin ezanı duyulacak mesafedeyken telefon ezan çalmaz (iki ezan üst üste biniyordu) — yalnız bildirim
	var near: bool = cami != null and main.player != null and main.player.global_position.distance_to(cami.imam_root.global_position) < 420.0
	if not near:
		ring(9.0)
	main.phone.send("Ezan Vakti Pro", tr("%s vakti girdi (%s). Namaz vakti!") % [tr(CamiSystem.AD[id]), hm(vakit_saat(id))], true)
	main.hud.show_notify(tr("Ezan Vakti Pro: %s vakti (%s)") % [tr(CamiSystem.AD[id]), hm(vakit_saat(id))])

## Alarm sesini çal (süre saniye; 0 = pencere kapanana kadar)
func ring(dur: float) -> void:
	var s: AudioStream = null
	if sound_kind() == "ezan":
		s = IntroVoice.stream_for("imam_ezan")
	if s == null:
		s = _beep
	_player.stream = s
	_player.play()
	_ring_t = dur if dur > 0.0 else 9999.0

func stop_ring() -> void:
	_ring_t = 0.0
	_player.stop()

## Uyku hesabı: normal uyanma saatinden önce açık bir alarm varsa o saatte uyan. [uyanış_saati, vakit_id ya da ""]
func wake_plan(sleep_h: float, normal_wake: float) -> Array:
	var span: = normal_wake - sleep_h
	if span <= 0.0:
		span += 24.0
	var na: = next_alarm(sleep_h)
	if not na.is_empty() and float(na[2]) <= span:
		return [float(na[1]), str(na[0])]
	return [normal_wake, ""]

## Uyandıran alarm penceresi
func wake_alarm(id: String) -> void:
	if id == "":
		return
	var fired: Dictionary = Game.flags.get("ezan_alarm_gun", {})
	fired[id] = Game.day
	Game.flags["ezan_alarm_gun"] = fired
	ring(0.0)
	var ch: Array = [
		[tr("Kalk (alarmı kapat)"), func(): stop_ring()],
		[tr("5 dakika ertele"), func():
			stop_ring()
			Game.day_time += 5.0 / 60.0
			wake_alarm.call_deferred(id)],
		[tr("08:00'e kadar uyu"), func():
			stop_ring()
			main.sleep_until(8.0)],
		[tr("Kalk ve camiye yol göster"), func():
			stop_ring()
			var P: Dictionary = main.world.points
			if P.has("cami_center"):
				main.hud.minimap.target = P["cami_center"]
				main.hud.show_notify(tr("Kavaklık Camii haritada işaretlendi."))]]
	# v0.77.2: sabah ezanından sonra yalnız 08:00'e kadar uyunabilir (günün son uykusu; öğlene kadar şekerleme kalktı)
	if id != "sabah" or Game.day_time >= 7.9:
		ch.remove_at(2)
	main.hud.show_dialog(tr("Ezan Vakti Pro · ALARM"), tr("%s  ·  %s namazı vakti girdi.\nKalk, abdestini al; Kavaklık Camii'nde cemaat seni bekler.") % [hm(Game.day_time), tr(CamiSystem.AD[id])], ch)

func _make_beep() -> AudioStreamWAV:
	var rate: = 22050
	var data: = PackedByteArray()
	var pattern: = [[0.16, 1046.5], [0.08, 0.0], [0.16, 1318.5], [0.08, 0.0], [0.16, 1568.0], [0.5, 0.0]]
	for p in pattern:
		var n: = int(float(p[0]) * rate)
		for i in n:
			var v: = 0.0
			if float(p[1]) > 0.0:
				var env: = minf(1.0, minf(i / 200.0, (n - i) / 400.0))
				v = sin(TAU * float(p[1]) * i / rate) * 0.45 * env
			var sv: = int(clampf(v, -1.0, 1.0) * 32767.0)
			data.append(sv & 0xFF)
			data.append((sv >> 8) & 0xFF)
	var w: = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = data.size() / 2
	return w
