extends Node




const SR: = 22050
const BAKED: = "res://assets/sfx_baked/"
const BAKED_NAMES: = ["click", "hover", "step", "cash", "notify", "alarm", "horn", "crash", "door", "engine", "skid", "siren", "ambient", "punch", "meow", "purr", "birds", "crickets", "whistle", "stab", "fall", "whoosh", "alarm_shout", "gunshot", "dry", "reload", "pump", "shell", "impact", "ricochet", "flesh", "groan", "heartbeat", "pistol", "revolver", "shotgun", "smg", "glass", "monitor", "tea"]
var _baked_music_wait: = false


func _load_baked() -> bool:
	if not ResourceLoader.exists(BAKED + "click.res"):
		return false
	for n in BAKED_NAMES:
		if not ResourceLoader.exists(BAKED + n + ".res"):
			return false
	for n in BAKED_NAMES:
		streams[n] = load(BAKED + n + ".res")
	return true

var streams: Dictionary = {}
var music_stream: AudioStreamWAV
var music_player: AudioStreamPlayer
var ambient_player: AudioStreamPlayer
var engine_player: AudioStreamPlayer
var skid_player: AudioStreamPlayer
var _gear_last: = 1
var _shift_t: = 0.0
var birds_player: AudioStreamPlayer
var night_player: AudioStreamPlayer
var babbles: Array = []
var _babble_active: = 0
var _reverb_idx: = -1
var _pool: Array = []
var _pool_i: = 0
var _music_wanted: = false
var _music_target_db: = 0.0
var _rng: = RandomNumberGenerator.new()

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.seed = 7
	_make_buses()

	if not _load_baked():
		_make_sounds()
	_make_dog_sounds()
	music_player = _player("Music")
	ambient_player = _player("Ambient")
	ambient_player.stream = streams["ambient"]
	birds_player = _player("Ambient")
	birds_player.stream = streams["birds"]
	night_player = _player("Ambient")
	night_player.stream = streams["crickets"]

	var sfx: = AudioServer.get_bus_index("SFX")
	var rv: = AudioEffectReverb.new()
	rv.room_size = 0.35
	rv.damping = 0.6
	rv.wet = 0.22
	rv.dry = 0.9
	AudioServer.add_bus_effect(sfx, rv)
	_reverb_idx = AudioServer.get_bus_effect_count(sfx) - 1
	AudioServer.set_bus_effect_enabled(sfx, _reverb_idx, false)
	engine_player = _player("SFX")
	engine_player.stream = streams["engine"]
	skid_player = _player("SFX")
	skid_player.stream = streams["skid"]
	for i in 10:
		_pool.append(_player("SFX"))

	if ResourceLoader.exists(BAKED + "music.res") and ResourceLoader.exists(BAKED + "babbles.res"):
		ResourceLoader.load_threaded_request(BAKED + "music.res")
		_baked_music_wait = true
		var bres = load(BAKED + "babbles.res")
		babbles = bres.get_meta("list", []) if bres else []
	else:
		WorkerThreadPool.add_task(_build_music_threaded)
	Game.money_changed.connect(_on_money)
	Game.notify.connect( func(_t): play("notify", -10.0))
	Game.wanted_changed.connect(_on_wanted)

var _last_money: = -1
func _on_money(v: int) -> void :
	if _last_money >= 0 and v > _last_money:
		play("cash", -4.0)
	_last_money = v

var _last_wanted: = 0
func _on_wanted(level: int) -> void :
	if level > _last_wanted:
		play("alarm", -6.0)
	_last_wanted = level

func _make_buses() -> void :
	for nm in ["Music", "SFX", "Ambient"]:
		if AudioServer.get_bus_index(nm) < 0:
			AudioServer.add_bus()
			var idx: = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, nm)
			AudioServer.set_bus_send(idx, "Master")

func _player(bus: String) -> AudioStreamPlayer:
	var p: = AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func play(name: String, volume_db: float = 0.0, pitch: float = 1.0) -> void :
	if not streams.has(name):
		return
	var p: AudioStreamPlayer = _pool[_pool_i]
	_pool_i = (_pool_i + 1) % _pool.size()
	p.stream = streams[name]
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()




const POOL3D_MAX: = 24
var _pool3d: Array = []
var _pool3d_i: = 0
var _pool3d_root: Node3D = null

func _get_3d_player(parent: Node) -> AudioStreamPlayer3D:
	if _pool3d_root == null or not is_instance_valid(_pool3d_root) or not _pool3d_root.is_inside_tree():
		var host: Node = parent.get_tree().current_scene if parent.get_tree().current_scene is Node3D else parent
		_pool3d_root = Node3D.new()
		_pool3d_root.name = "SesHavuzu"
		host.add_child(_pool3d_root)
		_pool3d.clear()
		_pool3d_i = 0
	for p in _pool3d:
		if not (p as AudioStreamPlayer3D).playing:
			return p
	if _pool3d.size() < POOL3D_MAX:
		var np: = AudioStreamPlayer3D.new()
		np.bus = "SFX"
		_pool3d_root.add_child(np)
		_pool3d.append(np)
		return np
	var old: AudioStreamPlayer3D = _pool3d[_pool3d_i]
	_pool3d_i = (_pool3d_i + 1) % _pool3d.size()
	return old

func play_at(name: String, pos: Vector3, parent: Node, volume_db: float = 0.0, pitch: float = 1.0) -> void :
	if not streams.has(name) or parent == null or not parent.is_inside_tree():
		return
	var cam: = parent.get_viewport().get_camera_3d()
	if cam != null and cam.global_position.distance_squared_to(pos) > 70.0 * 70.0:
		return
	var p: = _get_3d_player(parent)
	p.stream = streams[name]
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.unit_size = 6.0
	p.max_distance = 70.0
	p.global_position = pos
	p.play()

func ui_click() -> void :
	play("click", -8.0)

func ui_hover() -> void :
	play("hover", -16.0)

func set_music(on: bool, volume_db: float = -2.0) -> void :
	_music_wanted = on
	_music_target_db = volume_db
	if on and music_stream != null and not music_player.playing:
		music_player.stream = music_stream
		music_player.volume_db = -30.0
		music_player.play()

func set_ambient(on: bool) -> void :
	for p in [ambient_player, birds_player, night_player]:
		if on and not p.playing:
			p.play(randf() * 2.0)
		elif not on:
			p.stop()


func update_ambience(hour: float, inside: bool) -> void :
	var day: = hour >= 6.0 and hour < 19.0
	var night: = hour >= 20.5 or hour < 5.0
	ambient_player.volume_db = move_toward(ambient_player.volume_db, (-20.0 if inside else -6.0) - (4.0 if night else 0.0), 1.0)
	birds_player.volume_db = move_toward(birds_player.volume_db, (-14.0 if day and not inside else -45.0), 1.0)
	night_player.volume_db = move_toward(night_player.volume_db, (-16.0 if night and not inside else -45.0), 1.0)
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("SFX"), _reverb_idx, inside)


func babble_at(pos: Vector3, parent: Node, female: bool) -> void :
	if babbles.is_empty() or _babble_active >= 4 or parent == null:
		return
	var p: = AudioStreamPlayer3D.new()
	p.stream = babbles.pick_random()
	p.bus = "SFX"
	p.volume_db = -9.0
	p.pitch_scale = (1.35 if female else 1.0) * randf_range(0.92, 1.08)
	p.unit_size = 4.0
	p.max_distance = 30.0
	parent.add_child(p)
	p.position = Vector3(0, 1.6, 0)
	_babble_active += 1
	p.finished.connect( func():
		_babble_active -= 1
		p.queue_free())
	p.play()




func set_engine(running: bool, speed01: float = 0.0, throttle: float = 0.0, rpm01: float = -1.0, gear: int = 1) -> void :
	if not running:
		if engine_player.playing:
			engine_player.stop()
		set_skid(0.0)
		return
	if not engine_player.playing:
		engine_player.play()
	if rpm01 < 0.0:
		engine_player.pitch_scale = 0.7 + speed01 * 1.6 + throttle * 0.15
		engine_player.volume_db = -14.0 + speed01 * 6.0 + throttle * 3.0
		return
	if gear != _gear_last:
		if gear > _gear_last and gear > 1:
			_shift_t = 0.18
		_gear_last = gear
	_shift_t = maxf(0.0, _shift_t - get_process_delta_time())
	var idle: = 0.62
	var top: = 1.55 + 0.08 * gear
	var p: = lerpf(idle + 0.12 * float(mini(gear, 2) - 1), top, rpm01) + throttle * 0.08
	if _shift_t > 0.0:
		p *= 0.86
	engine_player.pitch_scale = lerpf(engine_player.pitch_scale, p, 0.35)
	engine_player.volume_db = -15.0 + rpm01 * 4.0 + throttle * 4.5 + speed01 * 2.0 - (4.0 if _shift_t > 0.0 else 0.0)


func set_skid(amount: float) -> void :
	if skid_player == null:
		return
	if amount < 0.05:
		if skid_player.playing:
			skid_player.volume_db = move_toward(skid_player.volume_db, -40.0, 6.0)
			if skid_player.volume_db <= -39.0:
				skid_player.stop()
		return
	if not skid_player.playing:
		skid_player.volume_db = -30.0
		skid_player.play()
	skid_player.volume_db = move_toward(skid_player.volume_db, lerpf(-22.0, -7.0, clampf(amount, 0.0, 1.0)), 4.0)
	skid_player.pitch_scale = 0.9 + amount * 0.25

func _process(delta: float) -> void :
	if _baked_music_wait and ResourceLoader.load_threaded_get_status(BAKED + "music.res") == ResourceLoader.THREAD_LOAD_LOADED:
		_baked_music_wait = false
		_music_ready(ResourceLoader.load_threaded_get(BAKED + "music.res"))
	if _music_wanted and music_stream != null and not music_player.playing:
		set_music(true, _music_target_db)
	var target: = _music_target_db if _music_wanted else -40.0
	music_player.volume_db = move_toward(music_player.volume_db, target, delta * 20.0)
	if not _music_wanted and music_player.playing and music_player.volume_db <= -39.0:
		music_player.stop()


func _wav(buf: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes: = PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32000.0))
	var w: = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = buf.size()
	return w

func _buf(sec: float) -> PackedFloat32Array:
	var b: = PackedFloat32Array()
	b.resize(int(sec * SR))
	return b

## v0.50.0: Rüzgar'ın sesleri — havlama, koklama, çiş (koddan üretilir)
func _make_dog_sounds() -> void:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 99
	# "hav hav": iki kısa havlama, perde düşen ses + boğuk gürültü
	var b: = _buf(0.62)
	var ph: = 0.0
	var lp: = 0.0
	for i in b.size():
		var t: = float(i) / SR
		var v: = 0.0
		for st in [0.0, 0.3]:
			var u: float = t - st
			if u >= 0.0 and u < 0.2:
				var f: = 520.0 - u * 1300.0
				ph += f / SR
				lp += (rng.randf_range(-1, 1) - lp) * 0.35
				var env: = minf(1.0, u * 60.0) * exp(-u * 14.0)
				v += (sin(TAU * ph) * 0.6 + sin(TAU * ph * 2.0) * 0.3 + sin(TAU * ph * 3.0) * 0.15 + lp * 0.35) * env
		b[i] = clampf(v, -1.0, 1.0) * 0.7
	streams["bark"] = _wav(b)
	# koklama: üç hızlı burun çekişi
	b = _buf(0.5)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (rng.randf_range(-1, 1) - lp) * 0.55
		var env: = 0.0
		for st in [0.0, 0.14, 0.28]:
			var u: float = t - st
			if u >= 0.0 and u < 0.1:
				env += sin(PI * u / 0.1)
		b[i] = lp * env * 0.45
	streams["sniff"] = _wav(b)
	# çiş: yumuşak şırıltı
	b = _buf(2.8)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (rng.randf_range(-1, 1) - lp) * 0.25
		var env: = minf(1.0, t * 8.0) * minf(1.0, (2.8 - t) * 3.0)
		b[i] = lp * env * (0.3 + 0.08 * sin(TAU * 7.0 * t))
	streams["pee"] = _wav(b)

func _make_sounds() -> void :

	var b: = _buf(0.05)
	for i in b.size():
		var t: = float(i) / SR
		b[i] = sin(TAU * 1250.0 * t) * exp( - t * 90.0) * 0.6
	streams["click"] = _wav(b)
	b = _buf(0.03)
	for i in b.size():
		var t: = float(i) / SR
		b[i] = sin(TAU * 900.0 * t) * exp( - t * 120.0) * 0.4
	streams["hover"] = _wav(b)

	b = _buf(0.08)
	var lp: = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (_rng.randf_range(-1, 1) - lp) * 0.18
		b[i] = lp * exp( - t * 55.0) * 1.6 + sin(TAU * 90.0 * t) * exp( - t * 60.0) * 0.25
	streams["step"] = _wav(b)

	b = _buf(0.45)
	for i in b.size():
		var t: = float(i) / SR
		var f: = 1318.5 if t < 0.07 else 1760.0
		var tt: = t if t < 0.07 else t - 0.07
		b[i] = (sin(TAU * f * t) + 0.3 * sin(TAU * f * 2.0 * t)) * exp( - tt * 9.0) * 0.4
	streams["cash"] = _wav(b)

	b = _buf(0.4)
	for i in b.size():
		var t: = float(i) / SR
		var f: = 660.0 if t < 0.12 else 880.0
		var tt: = t if t < 0.12 else t - 0.12
		b[i] = sin(TAU * f * t) * exp( - tt * 10.0) * 0.3
	streams["notify"] = _wav(b)

	b = _buf(0.6)
	for i in b.size():
		var t: = float(i) / SR
		var f: = 880.0 if int(t * 6.0) % 2 == 0 else 660.0
		b[i] = signf(sin(TAU * f * t)) * 0.18 * (1.0 - t / 0.6)
	streams["alarm"] = _wav(b)

	b = _buf(0.55)
	for i in b.size():
		var t: = float(i) / SR
		var s: = sin(TAU * 392.0 * t) + sin(TAU * 494.0 * t) + 0.5 * sin(TAU * 784.0 * t)
		var env: = minf(1.0, t * 40.0) * minf(1.0, (0.55 - t) * 20.0)
		b[i] = tanh(s * 1.4) * 0.45 * env
	streams["horn"] = _wav(b)

	b = _buf(0.6)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (_rng.randf_range(-1, 1) - lp) * 0.35
		b[i] = (lp * 1.4 + sin(TAU * 55.0 * t) * 0.8) * exp( - t * 7.0) * 0.7
	streams["crash"] = _wav(b)

	b = _buf(0.25)
	for i in b.size():
		var t: = float(i) / SR
		b[i] = (sin(TAU * 140.0 * t) * 0.6 + _rng.randf_range(-0.2, 0.2)) * exp( - t * 18.0)
	streams["door"] = _wav(b)

	b = _buf(1.0)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		var saw: = fmod(40.0 * t, 1.0) * 2.0 - 1.0
		lp += (saw - lp) * 0.08
		b[i] = (lp * 0.7 + sin(TAU * 80.0 * t) * 0.25 + sin(TAU * 120.0 * t) * 0.1) * 0.55
	streams["engine"] = _wav(b, true)

	b = _buf(1.0)
	lp = 0.0
	var phs: = 0.0
	for i in b.size():
		var t: = float(i) / SR
		var f: = 1180.0 + 90.0 * sin(TAU * 7.0 * t) + 40.0 * sin(TAU * 13.0 * t)
		phs += f / SR
		lp += (_rng.randf_range(-1, 1) - lp) * 0.5
		b[i] = (sin(TAU * phs) * 0.35 + sin(TAU * phs * 2.02) * 0.12 + lp * 0.22) * (0.8 + 0.2 * sin(TAU * 5.0 * t))
	streams["skid"] = _wav(b, true)

	b = _buf(2.0)
	var ph: = 0.0
	for i in b.size():
		var t: = float(i) / SR
		var f: = 900.0 + 350.0 * sin(TAU * 0.5 * t)
		ph += f / SR
		b[i] = (sin(TAU * ph) + 0.3 * sin(TAU * ph * 3.0)) * 0.3
	streams["siren"] = _wav(b, true)

	var n: = int(8.0 * SR)
	var fade: = int(0.6 * SR)
	var raw: = PackedFloat32Array()
	raw.resize(n + fade)
	var br: = 0.0
	var lp2: = 0.0
	for i in raw.size():
		br = clampf(br + _rng.randf_range(-1, 1) * 0.04, -1.0, 1.0) * 0.998
		lp2 += (_rng.randf_range(-1, 1) - lp2) * 0.02
		var t: = float(i) / SR
		raw[i] = br * 0.35 + lp2 * 0.6 + sin(TAU * 50.0 * t) * 0.02
	b = PackedFloat32Array()
	b.resize(n)
	for i in n:
		b[i] = raw[i]
	for i in fade:
		var a: = float(i) / fade
		b[i] = raw[n + i] * (1.0 - a) + raw[i] * a
	streams["ambient"] = _wav(b, true)

	b = _buf(0.18)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (_rng.randf_range(-1, 1) - lp) * 0.5
		b[i] = (sin(TAU * (110.0 - t * 200.0) * t) * 0.9 + lp * 0.5 * exp( - t * 80.0)) * exp( - t * 22.0) * 0.8
	streams["punch"] = _wav(b)

	b = _buf(0.55)
	ph = 0.0
	for i in b.size():
		var t: = float(i) / SR
		var f: = 560.0 + 380.0 * sin(PI * t / 0.55) - 120.0 * t
		ph += f / SR
		var env: = sin(PI * t / 0.55)
		b[i] = (sin(TAU * ph) + 0.5 * sin(TAU * ph * 2.0) + 0.25 * sin(TAU * ph * 3.0)) * env * 0.22
	streams["meow"] = _wav(b)

	b = _buf(1.4)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (_rng.randf_range(-1, 1) - lp) * 0.06
		b[i] = lp * (0.5 + 0.5 * sin(TAU * 24.0 * t)) * 1.6 * minf(1.0, (1.4 - t) * 4.0)
	streams["purr"] = _wav(b)

	b = _buf(8.0)
	for k in 26:
		var start: = _rng.randi_range(0, b.size() - int(0.25 * SR))
		var f0: = _rng.randf_range(2600.0, 4200.0)
		var dur: = _rng.randf_range(0.06, 0.16)
		var ph2: = 0.0
		for i in int(dur * SR):
			var t: = float(i) / SR
			ph2 += (f0 + 1500.0 * sin(PI * t / dur)) / SR
			b[start + i] += sin(TAU * ph2) * sin(PI * t / dur) * 0.12
	streams["birds"] = _wav(b, true)

	b = _buf(4.0)
	for i in b.size():
		var t: = float(i) / SR
		var burst: = 1.0 if fmod(t, 0.5) < 0.18 else 0.0
		var am: = 0.5 + 0.5 * sin(TAU * 32.0 * t)
		b[i] = sin(TAU * 4400.0 * t) * am * burst * 0.08 + sin(TAU * 3900.0 * t) * (1.0 if fmod(t + 0.27, 0.71) < 0.15 else 0.0) * 0.05
	streams["crickets"] = _wav(b, true)

	b = _buf(0.85)
	ph = 0.0
	for i in b.size():
		var t: = float(i) / SR
		var f: = 2100.0 + 900.0 * sin(PI * minf(t / 0.35, 1.0)) if t < 0.4 else 2500.0 + 700.0 * (t - 0.45) * 2.0
		ph += f / SR
		var env: = minf(1.0, t * 30.0) * (1.0 if t < 0.36 or t > 0.44 else 0.15) * minf(1.0, (0.85 - t) * 10.0)
		b[i] = (sin(TAU * ph) + _rng.randf_range(-0.05, 0.05)) * env * 0.35
	streams["whistle"] = _wav(b)

	b = _buf(0.16)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (_rng.randf_range(-1, 1) - lp) * 0.25
		b[i] = (lp * 1.2 * exp( - t * 40.0) + sin(TAU * 70.0 * t) * exp( - t * 30.0) * 0.6) * 0.8
	streams["stab"] = _wav(b)

	b = _buf(0.4)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (_rng.randf_range(-1, 1) - lp) * 0.12
		var hit2: = exp( - maxf(0.0, t - 0.12) * 25.0) if t > 0.12 else 0.0
		b[i] = (sin(TAU * 60.0 * t) * 0.9 + lp) * (exp( - t * 30.0) * 0.6 + hit2 * 0.8) * 0.8
	streams["fall"] = _wav(b)

	b = _buf(0.22)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		var a: = 0.03 + 0.25 * sin(PI * t / 0.22)
		lp += (_rng.randf_range(-1, 1) - lp) * a
		b[i] = lp * sin(PI * t / 0.22) * 0.7
	streams["whoosh"] = _wav(b)

	b = _buf(0.5)
	ph = 0.0
	var f1: = 0.0
	for i in b.size():
		var t: = float(i) / SR
		var f: = 230.0 + 60.0 * sin(PI * t / 0.5)
		ph += f / SR
		var saw: = fmod(ph, 1.0) * 2.0 - 1.0
		f1 += (saw - f1) * 0.3
		b[i] = (f1 * 0.8 + sin(TAU * ph * 3.0) * 0.2) * sin(PI * t / 0.5) * 0.5
	streams["alarm_shout"] = _wav(b)

	b = _buf(0.7)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (_rng.randf_range(-1, 1) - lp) * (0.9 if t < 0.02 else 0.15)
		b[i] = tanh((lp * 2.5 * exp( - t * 18.0) + sin(TAU * 80.0 * t) * exp( - t * 25.0)) * 2.0) * 0.8
	streams["gunshot"] = _wav(b)

	for spec in [["pistol", 0.45, 22.0, 95.0, 1.0], ["revolver", 0.7, 14.0, 70.0, 1.2], ["shotgun", 0.9, 9.0, 55.0, 1.4], ["smg", 0.22, 34.0, 110.0, 0.9]]:
		b = _buf(spec[1])
		lp = 0.0
		var lp_b: = 0.0
		for i in b.size():
			var t: = float(i) / SR
			lp += (_rng.randf_range(-1, 1) - lp) * (0.95 if t < 0.012 else 0.22)
			lp_b += (lp - lp_b) * 0.05
			var body: = sin(TAU * float(spec[3]) * t * (1.0 - t * 0.6)) * exp( - t * float(spec[2]) * 1.4)
			var tail: = lp_b * exp( - t * float(spec[2]) * 0.35) * 2.0
			b[i] = tanh((lp * 2.8 * exp( - t * float(spec[2])) + body * 0.9 + tail) * 2.2 * float(spec[4])) * 0.82
		streams[spec[0]] = _wav(b)

	b = _buf(0.06)
	for i in b.size():
		var t: = float(i) / SR
		b[i] = (sin(TAU * 2400.0 * t) * 0.5 + _rng.randf_range(-0.5, 0.5)) * exp( - t * 160.0) * 0.5
	streams["dry"] = _wav(b)

	b = _buf(0.5)
	for i in b.size():
		var t: = float(i) / SR
		var v: = 0.0
		for st in [0.0, 0.32]:
			if t >= st:
				var tt: float = t - st
				v += (sin(TAU * 1900.0 * tt) * 0.4 + sin(TAU * 3100.0 * tt) * 0.25 + _rng.randf_range(-0.3, 0.3)) * exp( - tt * 70.0)
		b[i] = v * 0.55
	streams["reload"] = _wav(b)

	b = _buf(0.35)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (_rng.randf_range(-1, 1) - lp) * 0.3
		var c1: = exp( - t * 60.0) if t < 0.1 else exp( - (t - 0.18) * 60.0) if t > 0.18 else 0.0
		b[i] = (lp * 0.8 + sin(TAU * 900.0 * t) * 0.3) * c1 * 0.7
	streams["pump"] = _wav(b)

	b = _buf(0.12)
	for i in b.size():
		var t: = float(i) / SR
		b[i] = (sin(TAU * 5200.0 * t) * 0.5 + sin(TAU * 7300.0 * t) * 0.3) * exp( - t * 45.0) * 0.4
	streams["shell"] = _wav(b)

	b = _buf(0.12)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (_rng.randf_range(-1, 1) - lp) * 0.6
		b[i] = lp * exp( - t * 50.0) * 0.8
	streams["impact"] = _wav(b)
	b = _buf(0.45)
	ph = 0.0
	for i in b.size():
		var t: = float(i) / SR
		ph += (3800.0 - t * 5000.0) / SR
		b[i] = (sin(TAU * ph) * 0.4 + _rng.randf_range(-0.1, 0.1)) * exp( - t * 7.0) * minf(1.0, t * 200.0) * 0.4
	streams["ricochet"] = _wav(b)

	b = _buf(0.2)
	lp = 0.0
	for i in b.size():
		var t: = float(i) / SR
		lp += (_rng.randf_range(-1, 1) - lp) * 0.12
		b[i] = (lp * 1.6 + sin(TAU * 55.0 * t) * 0.7) * exp( - t * 26.0) * 0.8
	streams["flesh"] = _wav(b)

	b = _buf(0.45)
	ph = 0.0
	f1 = 0.0
	for i in b.size():
		var t: = float(i) / SR
		ph += (170.0 - t * 90.0) / SR
		var saw: = fmod(ph, 1.0) * 2.0 - 1.0
		f1 += (saw - f1) * 0.18
		b[i] = (f1 * 0.9 + _rng.randf_range(-0.08, 0.08)) * sin(PI * t / 0.45) * 0.45
	streams["groan"] = _wav(b)

	b = _buf(0.9)
	for i in b.size():
		var t: = float(i) / SR
		var v: = 0.0
		for st in [0.0, 0.22]:
			if t >= st:
				var tt: float = t - st
				v += sin(TAU * 52.0 * tt) * exp( - tt * 18.0)
		b[i] = v * 0.7
	streams["heartbeat"] = _wav(b)

	b = _buf(0.9)
	var g_rng: = RandomNumberGenerator.new()
	g_rng.seed = 77
	var g_pings: Array = []
	for k in 28:
		g_pings.append([g_rng.randf_range(0.0, 0.55), g_rng.randf_range(2200.0, 6800.0), g_rng.randf_range(0.15, 0.5)])
	var g_lp: = 0.0
	for i in b.size():
		var t: = float(i) / SR
		var g_nz: = g_rng.randf_range(-1.0, 1.0)
		var g_hp: = g_nz - g_lp
		g_lp += (g_nz - g_lp) * 0.35
		var v: = g_hp * exp( - t * 9.0) * 0.55
		for pg in g_pings:
			var st: float = pg[0]
			if t >= st:
				var tt: float = t - st
				v += sin(TAU * float(pg[1]) * tt) * exp( - tt * 28.0) * float(pg[2]) * 0.25
		b[i] = clampf(v, -1.0, 1.0) * 0.8
	streams["glass"] = _wav(b)

	b = _buf(0.16)
	for i in b.size():
		var t: = float(i) / SR
		b[i] = sin(TAU * 1000.0 * t) * minf(1.0, t * 300.0) * minf(1.0, (0.16 - t) * 200.0) * 0.35
	streams["monitor"] = _wav(b)

	b = _buf(0.35)
	for i in b.size():
		var t: = float(i) / SR
		b[i] = (sin(TAU * 2830.0 * t) * 0.6 + sin(TAU * 4120.0 * t) * 0.4 + sin(TAU * 6350.0 * t) * 0.2) * exp( - t * 16.0) * 0.4
	streams["tea"] = _wav(b)


const SCORE_FILE: = "res://assets/sfx_baked/intro_score.res"
const TENSION_FILE: = "res://assets/sfx_baked/intro_tension.res"


func intro_stream(id: String) -> AudioStreamWAV:
	var key: = "intro_" + id
	if streams.has(key):
		return streams[key]
	var f: = SCORE_FILE if id == "score" else TENSION_FILE
	var st: AudioStreamWAV = load(f) if ResourceLoader.exists(f) else (build_intro_score() if id == "score" else build_intro_tension())
	streams[key] = st
	return st


static func _saw6(f: float, t: float) -> float:
	var v: = 0.0
	for h in range(1, 7):
		v += sin(TAU * f * h * t) / h
	return v


static func _reverb(buf: PackedFloat32Array, wet: float, fb: float) -> void :
	var n: = buf.size()
	var dry: = buf.duplicate()
	var combs: = [781, 811, 743, 709]
	var cbuf: Array = []
	var cidx: Array = []
	for d in combs:
		var b: = PackedFloat32Array()
		b.resize(d)
		cbuf.append(b)
		cidx.append(0)
	var aps: = [113, 277]
	var abuf: Array = []
	var aidx: Array = []
	for d in aps:
		var b2: = PackedFloat32Array()
		b2.resize(d)
		abuf.append(b2)
		aidx.append(0)
	var lp: = [0.0, 0.0, 0.0, 0.0]
	for pass_i in 2:
		for i in n:
			var x: float = dry[i]
			var y: = 0.0
			for c in 4:
				var cb: PackedFloat32Array = cbuf[c]
				var ci: int = cidx[c]
				var o: float = cb[ci]
				lp[c] = o * 0.7 + float(lp[c]) * 0.3
				cb[ci] = x + float(lp[c]) * fb
				cidx[c] = (ci + 1) % cb.size()
				y += o
			y *= 0.25
			for a in 2:
				var ab: PackedFloat32Array = abuf[a]
				var ai: int = aidx[a]
				var bo: float = ab[ai]
				var inp: = y + bo * 0.5
				ab[ai] = inp
				aidx[a] = (ai + 1) % ab.size()
				y = bo - inp * 0.5
			if pass_i == 1:
				buf[i] = dry[i] * (1.0 - wet * 0.5) + y * wet



func build_intro_score() -> AudioStreamWAV:
	var total: = int(48.0 * SR)
	var out: = PackedFloat32Array()
	out.resize(total)
	var bass: = [73.42, 58.27, 87.31, 65.41, 49.0, 55.0]
	var chords: = [[146.83, 174.61, 220.0], [116.54, 146.83, 174.61], [174.61, 220.0, 261.63], 
		[130.81, 164.81, 196.0], [196.0, 233.08, 293.66], [110.0, 138.59, 164.81]]
	var seg: = 8.0
	var lpv: = 0.0
	for i in total:
		var t: = float(i) / SR
		var ci: = int(t / seg)
		var lt: = t - ci * seg
		var v: = 0.0
		for k in 2:
			var cc: int = (ci - k + chords.size()) % chords.size()
			var env: = minf(1.0, lt / 2.5) if k == 0 else maxf(0.0, 1.0 - lt / 2.0)
			if env <= 0.0:
				continue
			var swell: = 0.85 + 0.15 * sin(TAU * t / 8.0)
			for fq in chords[cc]:
				v += (_saw6(fq * 0.997, t) + _saw6(fq, t + 0.013) + _saw6(fq * 1.003, t + 0.029)) * env * swell * 0.016
			v += (sin(TAU * float(bass[cc]) * t) + 0.3 * sin(TAU * float(bass[cc]) * 2.0 * t)) * env * 0.09
		out[i] = v

	for i in range(total - 4000, total):
		lpv += (out[i] - lpv) * 0.22
	for i in total:
		lpv += (out[i] - lpv) * 0.22
		out[i] = lpv

	var D4: = 293.66
	var E4: = 329.63
	var F4: = 349.23
	var G4: = 392.0
	var A4: = 440.0
	var Bb4: = 466.16
	var C5: = 523.25
	var Cs5: = 554.37
	var D5: = 587.33
	var phrase: = [[1.5, 2.6, A4], [4.2, 1.2, F4], [5.5, 1.2, E4], [6.8, 2.6, D4], 
		[9.5, 2.8, D5], [12.4, 1.2, C5], [13.7, 2.4, Bb4], 
		[17.5, 1.8, A4], [19.4, 1.2, C5], [20.7, 1.2, A4], [22.0, 2.0, F4], 
		[25.5, 2.6, G4], [28.2, 1.4, E4], [29.7, 2.0, C5], 
		[33.5, 2.2, Bb4], [35.8, 1.2, A4], [37.1, 1.2, G4], [38.4, 1.6, D5], 
		[41.0, 1.6, Cs5], [42.7, 1.2, E4], [44.0, 3.4, A4]]
	var rng: = RandomNumberGenerator.new()
	rng.seed = 1923
	var br: = 0.0
	for ph in phrase:
		var st: = int(float(ph[0]) * SR)
		var dur: float = ph[1]
		var fq: float = ph[2]
		var n: = int((dur + 0.6) * SR)
		for j in n:
			var t: = float(j) / SR
			var env: = minf(1.0, t / 0.35) * clampf((dur + 0.6 - t) / 0.6, 0.0, 1.0)
			var vib: = 1.0 + sin(TAU * 4.8 * t) * 0.0045 * clampf((t - 0.4) / 0.6, 0.0, 1.0)
			br += (rng.randf_range(-1.0, 1.0) - br) * 0.05
			var ph_: = TAU * fq * vib * t
			var v: = (sin(ph_) + 0.12 * sin(2.0 * ph_) + 0.05 * sin(3.0 * ph_) + br * 0.12) * env * 0.11
			out[(st + j) % total] += v

	for ci in 6:
		var st: = int(ci * seg * SR)
		for j in int(1.4 * SR):
			var t: = float(j) / SR
			out[(st + j) % total] += sin(TAU * (48.0 + 22.0 * exp( - t * 10.0)) * t) * exp( - t * 3.8) * 0.22
	_reverb(out, 0.38, 0.8)
	var pk: = 0.0
	for i in total:
		pk = maxf(pk, absf(out[i]))
	var g: = 0.62 / maxf(0.001, pk)
	for i in total:
		out[i] = tanh(out[i] * g * 1.05) * 0.95
	return _wav(out, true)


func build_intro_tension() -> AudioStreamWAV:
	var total: = int(12.0 * SR)
	var out: = PackedFloat32Array()
	out.resize(total)
	var step: = 60.0 / 120.0 / 2.0
	var notes: = [73.42, 73.42, 77.78, 73.42, 73.42, 73.42, 87.31, 77.78]
	var n: = int(12.0 / step)
	for si in n:
		var st: = int(si * step * SR)
		var fq: float = notes[si % notes.size()]
		var ln: = int(step * 1.6 * SR)
		for j in ln:
			var t: = float(j) / SR
			var env: = minf(1.0, t / 0.02) * exp( - t * 4.5)
			var v: = (_saw6(fq, t) * 0.6 + _saw6(fq * 2.0, t) * 0.25) * env * 0.12
			out[(st + j) % total] += v
	var lpv: = 0.0
	for i in range(total - 4000, total):
		lpv += (out[i] - lpv) * 0.12
	for i in total:
		lpv += (out[i] - lpv) * 0.12
		out[i] = lpv

	for i in total:
		var t: = float(i) / SR
		out[i] += sin(TAU * 293.66 * t) * (0.5 + 0.5 * sin(TAU * 7.0 * t)) * 0.018
	var beat: = 0.0
	while beat < 12.0:
		var st: = int(beat * SR)
		for j in int(0.4 * SR):
			var t: = float(j) / SR
			out[(st + j) % total] += sin(TAU * 46.0 * t) * exp( - t * 12.0) * 0.35
		beat += 1.0
	_reverb(out, 0.3, 0.72)
	var pk: = 0.0
	for i in total:
		pk = maxf(pk, absf(out[i]))
	var g: = 0.55 / maxf(0.001, pk)
	for i in total:
		out[i] = tanh(out[i] * g) * 0.95
	return _wav(out, true)


func _build_music_threaded() -> void :
	var st: = _build_music()
	var bb: = _build_babbles()
	call_deferred("_music_ready", st)
	call_deferred("_babbles_ready", bb)

func _babbles_ready(bb: Array) -> void :
	babbles = bb


func _build_babbles() -> Array:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 99
	var out: Array = []
	var vowels: = [[700.0, 1200.0], [400.0, 2000.0], [300.0, 2300.0], [450.0, 900.0], [350.0, 800.0]]
	for c in 6:
		var syl: = rng.randi_range(3, 6)
		var total: = 0.0
		var plan: Array = []
		for k in syl:
			var d: = rng.randf_range(0.09, 0.17)
			plan.append([d, vowels[rng.randi() % vowels.size()], rng.randf_range(115.0, 150.0)])
			total += d + 0.025
		var b: = PackedFloat32Array()
		b.resize(int(total * SR) + 10)
		var pos: = 0
		var ph: = 0.0
		for item in plan:
			var n: = int(float(item[0]) * SR)
			var f1: float = item[1][0]
			var f2: float = item[1][1]
			var f0: float = item[2]
			for i in n:
				var t: = float(i) / n
				var f: = f0 * (1.0 + 0.08 * sin(PI * t))
				ph += f / SR
				var v: = 0.0
				for h in range(1, 13):
					var fh: = f * h
					var a: = exp( - pow((fh - f1) / 180.0, 2.0)) + 0.6 * exp( - pow((fh - f2) / 260.0, 2.0)) + 0.05
					v += sin(TAU * ph * h) * a
				b[pos + i] = v * sin(PI * t) * 0.09
			pos += n + int(0.025 * SR)
		out.append(_wav(b))
	return out

func _music_ready(st: AudioStreamWAV) -> void :
	music_stream = st
	if _music_wanted:
		set_music(true, _music_target_db)

func _build_music() -> AudioStreamWAV:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 1453
	var bpm: = 96.0
	var step: = 60.0 / bpm / 2.0
	var steps: = 64
	var total: = int(step * steps * SR)
	var out: = PackedFloat32Array()
	out.resize(total)

	var scale: = [293.66, 311.13, 369.99, 392.0, 440.0, 466.16, 523.25, 587.33, 622.25, 739.99]

	var mel: = [
		4, -1, 4, 5, 4, 3, 2, -1, 2, 3, 2, 1, 0, -1, 0, -1, 
		0, 1, 2, 3, 4, -1, 5, 4, 3, 2, 3, 2, 1, -1, 0, -1, 
		7, -1, 6, 5, 4, -1, 5, 6, 7, 8, 7, 6, 5, 4, 3, -1, 
		4, 5, 4, 3, 2, -1, 1, 2, 1, 0, -1, 0, 0, -1, -1, -1, 
	]
	for si in steps:
		var deg: int = mel[si]
		if deg < 0:
			continue
		var start: = int(si * step * SR)
		_pluck(out, start, scale[deg], 0.32, rng)
		if si % 8 == 0:
			_pluck(out, start, scale[0] * 0.5, 0.22, rng)

	var pattern: = ["D", "T", "-", "T", "D", "-", "T", "-"]
	for si in steps:
		var p: String = pattern[si % 8]
		var start: = int(si * step * SR)
		if p == "D":
			_drum(out, start, true, rng)
		elif p == "T":
			_drum(out, start, false, rng)

	for i in total:
		out[i] = tanh(out[i] * 1.2) * 0.8
	return _wav(out, true)

func _pluck(out: PackedFloat32Array, start: int, freq: float, amp: float, rng: RandomNumberGenerator) -> void :
	var period: = int(SR / freq)
	if period < 2:
		return
	var line: = PackedFloat32Array()
	line.resize(period)
	for i in period:
		line[i] = rng.randf_range(-1.0, 1.0)
	var length: = int(0.9 * SR)
	var idx: = 0
	for i in length:
		var j: = start + i
		if j >= out.size():
			j -= out.size()
		var cur: = line[idx]
		var nxt: = line[(idx + 1) % period]
		var v: = (cur + nxt) * 0.5 * 0.994
		line[idx] = v
		idx = (idx + 1) % period
		out[j] += cur * amp

func _drum(out: PackedFloat32Array, start: int, low: bool, rng: RandomNumberGenerator) -> void :
	var length: = int((0.28 if low else 0.09) * SR)
	for i in length:
		var j: = start + i
		if j >= out.size():
			j -= out.size()
		var t: = float(i) / SR
		var v: = 0.0
		if low:
			v = sin(TAU * (75.0 + 60.0 * exp( - t * 30.0)) * t) * exp( - t * 14.0) * 0.55
		else:
			v = rng.randf_range(-1.0, 1.0) * exp( - t * 60.0) * 0.22 + sin(TAU * 520.0 * t) * exp( - t * 50.0) * 0.12
		out[j] += v
