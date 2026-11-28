class_name StoryIntro
extends Node









var main: Node
var active: = false
var cam: Camera3D
var _layer: CanvasLayer
var _top: ColorRect
var _bot: ColorRect
var _fade: ColorRect
var _card: Label
var _title: Label
var _speaker: Label
var _line: Label
var _skip_lbl: Label
var _on_done: Callable
var _skip: = false
var _spawned: Array = []
var _car: Car
var _boss: GangMember
var _boss_was: = false
var _boss_home: = Vector3.ZERO
var _dede: IndoorPerson
var _cemil: NPC
var _cemil_pos: = Vector3.ZERO
var _cemil_yaw: = 0.0
var _marker_was: = false
var _frozen: Array = []
var _day0: = 8.0
var _anim: Array = []

var _necati: NPC
var _necati_pos: = Vector3.ZERO
var _necati_yaw: = 0.0
var _cemil_top: = Color(0.03, 0.03, 0.035)
var _walk: Dictionary = {}
var _front: = Vector3.ZERO
var _side: = 1.0


func _L(x: float, z: float, y: float = 0.0) -> Vector3:
	return _front + Vector3(x, y, _side * z)



var _vplayers: Dictionary = {}


func _voice(text: String, who: String) -> float:
	var v: Array = IntroVoice.find(text)
	if v.is_empty() or not ResourceLoader.exists(str(v[0])):
		var ex: Array = IntroVoice.find_external(text)
		if ex.is_empty():
			return 0.0
		var es: AudioStream = IntroVoice.stream_for(str(ex[0]))
		if es == null:
			return 0.0
		var ep: AudioStreamPlayer = _vplayers.get(str(ex[1]))
		if ep == null:
			ep = AudioStreamPlayer.new()
			ep.bus = "SFX"
			ep.volume_db = 2.0
			ep.process_mode = Node.PROCESS_MODE_ALWAYS
			add_child(ep)
			_vplayers[str(ex[1])] = ep
		ep.stream = es
		ep.play()
		return es.get_length()
	var ch: String = str(v[1])
	var p: AudioStreamPlayer = _vplayers.get(ch)
	if p == null:
		p = AudioStreamPlayer.new()
		p.bus = "SFX"
		p.volume_db = 2.0
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_vplayers[ch] = p
	p.stream = load(str(v[0]))
	p.play()
	return float(v[2])


var _cine_pool: Array = []
var _cine_i: = 0
## v0.25.2: dramatik sinema efektleri (riser, bum, davul, gümbürtü, whoosh) kaldırıldı; yalnız ortam sesleri çalar.
const DRAMATIC_CINE: = ["riser", "burst", "boom_drop", "drum_big", "rumble", "whoosh"]
func _cine(name: String, vol_db: float = 0.0, pitch: float = 1.0) -> void :
	if name in DRAMATIC_CINE:
		return
	var path: = "res://assets/sfx_cine/%s.ogg" % name
	if not ResourceLoader.exists(path):
		return
	if _cine_pool.is_empty():
		for k in 10:
			var p: = AudioStreamPlayer.new()
			p.bus = "SFX"
			p.process_mode = Node.PROCESS_MODE_ALWAYS
			add_child(p)
			_cine_pool.append(p)
	var pl: AudioStreamPlayer = _cine_pool[_cine_i % _cine_pool.size()]
	_cine_i += 1
	pl.stream = load(path)
	pl.volume_db = vol_db
	pl.pitch_scale = pitch
	pl.play()

func _cine_glass(vol_db: float = -6.0) -> void :
	_cine("glass_%d" % (randi() % 5), vol_db, randf_range(0.9, 1.1))



var _hidden: Array = []
func _clear_stage(center: Vector3, radius: float) -> void :
	for c in main.cars.duplicate():
		if not is_instance_valid(c) or c == _car or c == main.get("_own_car"):
			continue
		if (c as Car).mode in [Car.Mode.TRAFFIC, Car.Mode.PARKED] and (c as Node3D).global_position.distance_to(center) < radius:
			main.remove_car(c)
	var keep: = [_dede, _cemil, _necati, _boss] + _spawned
	# v0.57.1: Gofrik Latte ve Rüzgar da sahneden çekilir (giriş sinematiğinde kameranın önüne giriyorlardı)
	var extra: Array = []
	for nm in ["latte", "ruzgar"]:
		var x = main.get(nm)
		if x != null and is_instance_valid(x):
			extra.append(x)
	for n in main.npcs + main.cats + extra:
		if not is_instance_valid(n) or keep.has(n) or not (n as Node3D).visible:
			continue
		if (n as Node3D).global_position.distance_to(center) < radius * 0.6:
			(n as Node3D).visible = false
			(n as Node).process_mode = Node.PROCESS_MODE_DISABLED
			_hidden.append(n)

func _voice_playing() -> bool:
	for p in _vplayers.values():
		if (p as AudioStreamPlayer).playing:
			return true
	return false


var _mus: AudioStreamPlayer
var _ten: AudioStreamPlayer
var _mus_db: = -40.0
var _ten_db: = -40.0
var _beep_on: = false
var _beep_t: = 0.0
var _music_was: = false
const INTRO_MUSIC: = false   # v0.24.5: arka plan müziği kaldırıldı

func _audio_start() -> void :
	_music_was = Sfx._music_wanted
	Sfx.set_music(false)
	if _mus == null:
		_mus = AudioStreamPlayer.new()
		_mus.bus = "Music"
		add_child(_mus)
		_ten = AudioStreamPlayer.new()
		_ten.bus = "Music"
		add_child(_ten)
	_mus.stream = Sfx.intro_stream("score")
	_ten.stream = Sfx.intro_stream("tension")
	_mus.volume_db = -40.0
	_ten.volume_db = -40.0
	if INTRO_MUSIC:
		_mus.play()
	_music(-9.0, -40.0)


func _music(score_db: float, tension_db: float) -> void :
	if not INTRO_MUSIC:
		# v0.25.4: müzik tamamen kapalı (eskiden döngü sahne değişince müziği yeniden başlatıyordu)
		score_db = -40.0
		tension_db = -40.0
	_mus_db = score_db
	_ten_db = tension_db
	if INTRO_MUSIC and tension_db > -39.0 and _ten != null and not _ten.playing:
		_ten.play()

func _restore_stage() -> void :
	for n in _hidden:
		if is_instance_valid(n):
			(n as Node3D).visible = true
			(n as Node).process_mode = Node.PROCESS_MODE_INHERIT
	_hidden.clear()

func _audio_stop() -> void :
	_beep_on = false
	for cp in _cine_pool:
		(cp as AudioStreamPlayer).stop()
	for vp in _vplayers.values():
		(vp as AudioStreamPlayer).stop()
	for p in [_mus, _ten]:
		if p != null:
			p.stop()
	Sfx.set_music(_music_was)

func _process(delta: float) -> void :
	if not active:
		return
	var duck_db: = -7.0 if _voice_playing() else 0.0
	for pr in [[_mus, _mus_db], [_ten, _ten_db]]:
		var p: AudioStreamPlayer = pr[0]
		if p == null:
			continue
		var tgt: float = pr[1]
		if tgt > -39.0:
			tgt += duck_db
		p.volume_db = move_toward(p.volume_db, tgt, delta * 14.0)
		if pr[1] <= -39.0 and p.volume_db <= -39.0 and p.playing:
			p.stop()
		elif INTRO_MUSIC and pr[1] > -39.0 and not p.playing:
			p.play()
	if _beep_on:
		_beep_t -= delta
		if _beep_t <= 0.0:
			_beep_t = 1.05
			Sfx.play("monitor", -17.0)

func _tick() -> void :
	if not _q.is_empty():
		_pump_lines()
	for m in _anim:
		if is_instance_valid(m):
			(m as HumanModel).animate(float(_walk.get(m, 0.0)), 1.0 / 60.0)

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS

func setup(m: Node) -> void :
	main = m


func _build_ui() -> void :
	_layer = CanvasLayer.new()
	_layer.layer = 45
	add_child(_layer)
	var full: = Control.new()
	full.set_anchors_preset(Control.PRESET_FULL_RECT)
	full.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(full)
	_top = ColorRect.new()
	_top.color = Color.BLACK
	_top.anchor_right = 1.0
	_top.anchor_bottom = 0.11
	_bot = ColorRect.new()
	_bot.color = Color.BLACK
	_bot.anchor_right = 1.0
	_bot.anchor_top = 0.835
	_bot.anchor_bottom = 1.0
	for r in [_top, _bot]:
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		full.add_child(r)
	_speaker = _lbl(full, 28, Color(1.0, 0.76, 0.2), 0.845, 0.878)
	_line = _lbl(full, 33, Color(1, 1, 1), 0.874, 1.0)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.anchor_left = 0.1
	_line.anchor_right = 0.9
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full.add_child(_fade)
	_card = _lbl(full, 50, Color(0.95, 0.92, 0.86), 0.38, 0.62)
	_card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card.anchor_left = 0.12
	_card.anchor_right = 0.88
	_card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title = _lbl(full, 96, Color(0.98, 0.78, 0.15), 0.36, 0.56)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_skip_lbl = _lbl(full, 18, Color(1, 1, 1, 0.55), 0.03, 0.08)
	_skip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_skip_lbl.anchor_right = 0.97
	_skip_lbl.text = "Geç: [E] / [Boşluk]"

func _lbl(parent: Control, size: int, col: Color, top: float, bottom: float) -> Label:
	var l: = Label.new()
	l.anchor_left = 0.0
	l.anchor_right = 1.0
	l.anchor_top = top
	l.anchor_bottom = bottom
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.modulate.a = 0.0
	parent.add_child(l)
	return l

func _unhandled_input(event: InputEvent) -> void :
	if not active:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("pause") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_skip = true


func _frames(n: int) -> bool:
	for i in n:
		if _skip:
			return false
		_tick()
		await get_tree().process_frame
	return not _skip


var _ff: = false
func _secs(s: float) -> int:
	if _ff:
		return 2 if Engine.has_meta("intro_audit") else 1
	return maxi(1, int(round(s * 60.0)))


func _card_show(text: String, dur: float) -> bool:
	if not await _wait_lines():
		return false
	_say_clear_now()
	_card.text = text
	if not _ff:
		_cine("whoosh", -12.0)
	var vd: = _voice(text, "anlatici")
	if vd > 0.0:
		dur = maxf(dur, vd + 0.6)
	var n: = _secs(dur)
	var k: = _secs(0.5)
	for i in n:
		if _skip:
			_card.modulate.a = 0.0
			return false
		_card.modulate.a = minf(1.0, minf(float(i) / k, float(n - i) / k))
		_tick()
		await get_tree().process_frame
	_card.modulate.a = 0.0
	return true

func _fade_to(a: float, dur: float) -> void :
	var s: = _fade.color.a
	var n: = _secs(dur)
	for i in n:
		if _skip:
			return
		_fade.color.a = lerpf(s, a, float(i + 1) / n)
		await get_tree().process_frame


var _cur_who: Node3D = null
var _cur_line: = ""
## v0.24.4: replikler sıraya girer — önceki ses bitmeden yeni replik/altyazı başlamaz (ses kesilmez, karışmaz)
var _q: Array = []
var _hold_until: = 0.0

func _now() -> float:
	return Time.get_ticks_msec() / 1000.0

func _line_busy() -> bool:
	return _voice_playing() or _now() < _hold_until

func _say(who: Node3D, nm: String, text: String, dur: float) -> void :
	if _ff:
		_say_now(who, nm, text, dur)
		return
	if _line_busy() or not _q.is_empty():
		_q.append([who, nm, text, dur])
		return
	_say_now(who, nm, text, dur)

func _pump_lines() -> void:
	while not _q.is_empty() and not _line_busy():
		var L: Array = _q.pop_front()
		if L.is_empty():
			_say_clear_now()
		else:
			_say_now(L[0], L[1], L[2], L[3])

func _lines_done() -> bool:
	return _q.is_empty() and not _voice_playing()

## Bir çekim bittiğinde konuşma sürüyorsa son kareyi bekletir
func _wait_lines() -> bool:
	if _ff:
		return not _skip
	while not _lines_done():
		if _skip:
			return false
		_tick()
		await get_tree().process_frame
	return not _skip

func _say_now(who: Node3D, nm: String, text: String, dur: float) -> void :
	if OS.has_environment("HIRT_INTRO_LOG"):
		print("INTRO_LINE %.2f %s | %s" % [_now(), nm, text.substr(0, 40)])
	_cur_who = who
	_cur_line = text
	_speaker.text = nm
	_line.text = text
	_speaker.modulate.a = 1.0
	_line.modulate.a = 1.0
	var vd: = _voice(text, nm)
	if OS.has_environment("HIRT_INTRO_LOG"):
		print("INTRO_VD %.2f %.2f" % [_now(), vd])
	if vd > 0.0:
		_hold_until = _now() + vd + 0.3
	else:
		_hold_until = _now() + clampf(text.length() * 0.055, 1.6, 3.5)
	if who != null and is_instance_valid(who) and who.get("model") != null:
		if vd > 0.0:
			who.model.talk(vd)
		else:
			who.model.talk(minf(dur, 3.0))
			Sfx.babble_at(who.global_position, who, false)

func _say_clear() -> void :
	if not _ff and (not _q.is_empty() or _voice_playing()):
		_q.append([])
		return
	_say_clear_now()

func _say_clear_now() -> void :
	_speaker.modulate.a = 0.0
	_line.modulate.a = 0.0



const SHOT_MIN: = 0.0   # v0.27.9: eskiden 15 sn — her çekim konuşma bitse de 15 sn sürüyordu (boş bekleme)
const LINE_GAP: = 0.25    # replikler arası doğal nefes payı

## Repliğin ses süresi (ses dosyası varsa onun uzunluğu, yoksa metne göre tahmin)
func _line_len(text: String) -> float:
	var v: Array = IntroVoice.find(text)
	if not v.is_empty() and ResourceLoader.exists(str(v[0])):
		return float(v[2])
	var ex: Array = IntroVoice.find_external(text)
	if not ex.is_empty():
		var es: AudioStream = IntroVoice.stream_for(str(ex[0]))
		if es != null:
			return es.get_length()
	return clampf(text.length() * 0.055, 1.6, 3.5)

func _idle() -> bool:
	return _q.is_empty() and not _line_busy()

var _kick: = 0.0   # silah sesiyle kamera sarsıntısı (gerçekçi çatışma)
func _shot(a: Vector3, la: Vector3, b: Vector3, lb: Vector3, dur: float, on_frame: Callable = Callable()) -> bool:
	var st = _timed_state if on_frame.is_valid() else null
	_timed_state = null
	cam.make_current()
	if _ff:
		var n: = _secs(dur)
		for i in n:
			if _skip:
				return false
			var t: = float(i) / maxf(1.0, n - 1.0)
			var e: = t * t * (3.0 - 2.0 * t)
			cam.global_position = a.lerp(b, e)
			var lk: = la.lerp(lb, e)
			if cam.global_position.distance_to(lk) > 0.05:
				cam.look_at(lk, Vector3.UP)
			if on_frame.is_valid():
				on_frame.call(t * dur)
			if Engine.has_meta("intro_audit") and (i == 0 or i == n - 1):
				_audit(lk, "baş" if i == 0 else "son")
			_tick()
			await get_tree().process_frame
		return await _wait_lines()
	var warp: bool = st != null and bool(st["warp"])
	# kamera süresi: konuşma çekiminde repliklerin toplam ses süresi, aksi hâlde verilen süre
	var est: = dur
	if warp:
		est = maxf(0.0, _hold_until - _now())
		for L in st["lines"]:
			if str(L[3]) != "":
				est += _line_len(str(L[3])) + 0.3 + LINE_GAP
		est = maxf(est, 2.0)
	var vt: = 0.0
	var rt: = 0.0
	var idle_t: = 0.0
	var dt: = 1.0 / 60.0
	while true:
		if _skip:
			return false
		var k: = clampf(rt / maxf(est, 0.5), 0.0, 1.0)
		var e2: = k * k * (3.0 - 2.0 * k)
		cam.global_position = a.lerp(b, e2)
		var lk2: = la.lerp(lb, e2)
		if cam.global_position.distance_to(lk2) > 0.05:
			cam.look_at(lk2, Vector3.UP)
		if _kick > 0.001:
			cam.global_position += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * _kick
			_kick *= 0.82
		if warp:
			var lines: Array = st["lines"]
			var ki: int = st["k"][0]
			if _idle():
				if ki < lines.size():
					var nt: = float(lines[ki][0])
					if vt < nt - LINE_GAP:
						vt = nt - LINE_GAP   # ölü boşluğu atla: sıradaki replik hemen gelsin
					idle_t = 0.0
				else:
					idle_t += dt
					if idle_t >= 0.45:
						break
			else:
				idle_t = 0.0
		if on_frame.is_valid():
			on_frame.call(vt)
		if Engine.has_meta("intro_audit") and rt == 0.0:
			_audit(lk2, "baş")
		_tick()
		await get_tree().process_frame
		dt = clampf(get_process_delta_time(), 0.0, 0.1)   # gerçek zaman: yavaş bilgisayarda da ses ile görüntü senkron
		vt += dt
		rt += dt
		if not warp and rt >= dur:
			break
		if warp and rt > est + 25.0:
			break   # güvenlik
	return await _wait_lines()



var audit: Array = []
var _shot_no: = 0
func _audit(look: Vector3, when : String) -> void :
	if when == "baş":
		_shot_no += 1
	var sp: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var cp: = cam.global_position
	var tag: = "çekim %d (%s)" % [_shot_no, when ]
	var sph: = SphereShape3D.new()
	sph.radius = 0.12
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = sph
	q.transform = Transform3D(Basis(), cp)
	q.collision_mask = 1
	if not sp.intersect_shape(q, 1).is_empty():
		audit.append("%s: kamera bir duvarın/nesnenin içinde %s" % [tag, str(cp)])
	var d: = cp.distance_to(look)
	if d > 0.6:
		var rq: = PhysicsRayQueryParameters3D.create(cp, look, 1)
		var h: Dictionary = sp.intersect_ray(rq)
		if not h.is_empty() and cp.distance_to(h["position"]) < d - 0.45:
			audit.append("%s: bakılan noktanın önünde engel (%.1f/%.1f m) %s" % [tag, cp.distance_to(h["position"]), d, str(h["position"])])
	if _cur_who != null and is_instance_valid(_cur_who) and _cur_who.visible and _speaker.modulate.a > 0.5:
		var hp: = _cur_who.global_position + Vector3(0, 1.6, 0)
		if _cur_who.get("model") != null and (_cur_who.model as HumanModel)._head:
			hp = (_cur_who.model as HumanModel)._head.global_position
		if not cam.is_position_in_frustum(hp):
			audit.append("%s: konuşan (%s) kadrajda değil" % [tag, _speaker.text])
		else:
			var rq2: = PhysicsRayQueryParameters3D.create(cp, hp, 1)
			var h2: Dictionary = sp.intersect_ray(rq2)
			if not h2.is_empty() and cp.distance_to(h2["position"]) < cp.distance_to(hp) - 0.3:
				audit.append("%s: konuşanın (%s) önünde engel" % [tag, _speaker.text])
	if when == "baş":
		var actors: = [["dede", _dede], ["Cemil", _cemil], ["Necati", _necati], ["Necmi", _boss], ["torun", main.player]]
		for k in _spawned.size():
			actors.append(["adam %d" % k, _spawned[k]])
		for a in actors:
			var nd: Node3D = a[1]
			if nd == null or not is_instance_valid(nd) or not nd.visible or not nd.is_inside_tree():
				continue
			if nd == _dede:
				continue
			if nd.get("model") != null and str(nd.model.pose) in ["sit", "sit_hold", "cower", "bed"]:
				continue
			var cap: = CapsuleShape3D.new()
			cap.radius = 0.22
			cap.height = 1.4
			var q2: = PhysicsShapeQueryParameters3D.new()
			q2.shape = cap
			q2.transform = Transform3D(Basis(), nd.global_position + Vector3(0, 0.95, 0))
			q2.collision_mask = 1
			if nd is CollisionObject3D:
				q2.exclude = [(nd as CollisionObject3D).get_rid()]
			var hits: Array = sp.intersect_shape(q2, 2)
			if not hits.is_empty():
				audit.append("%s: %s duvara/nesneye gömülü %s" % [tag, a[0], str(nd.global_position)])


func _at(t: float, who: Node3D, nm: String, text: String) -> Array:
	return [t, who, nm, text]


## v0.27.9: _timed artık durumunu _shot'a bildirir; konuşmalar arasında ölü boşluk olursa _shot sanal zamanı
## bir sonraki repliğe atlatır (warp). Sürekli hareket/çatışma içeren çekimlerde warp=false.
var _timed_state = null
func _timed(lines: Array, extra: Callable = Callable(), warp: bool = true) -> Callable:
	var k: = [0]
	_timed_state = {"lines": lines, "k": k, "warp": warp}
	return func(t: float):
		while k[0] < lines.size() and t >= float(lines[k[0]][0]):
			var L: Array = lines[k[0]]
			k[0] += 1
			if str(L[3]) == "":
				_say_clear()
			else:
				_say(L[1], str(L[2]), str(L[3]), 4.0)
		if extra.is_valid():
			extra.call(t)


func _move(n: Node3D, a: Vector3, b: Vector3, t: float, t0: float, t1: float, spd: float) -> void :
	# v0.69.0: doğal yürüyüş/koşu — adım hızı gerçek yer hızına eşit (ayak kayması yok), yüz yürüme yönüne yumuşakça döner.
	# Yürüyüşte yumuşak hızlan-yavaşla; koşuda (spd >= 3) kısa hızlanma, sabit tempo, kısa yavaşlama.
	if n == null or not is_instance_valid(n):
		return
	var D: = maxf(0.01, t1 - t0)
	var tt: = clampf(t - t0, 0.0, D)
	var dist: = a.distance_to(b)
	var k: = 0.0
	var v: = 0.0
	if spd >= 3.0:
		var r: = minf(0.4, D / 3.0)
		var vmax: = dist / maxf(0.01, D - r)
		var sd: float
		if tt < r:
			sd = 0.5 * vmax / r * tt * tt
			v = vmax * tt / r
		elif tt < D - r:
			sd = 0.5 * vmax * r + vmax * (tt - r)
			v = vmax
		else:
			sd = dist - 0.5 * vmax / r * (D - tt) * (D - tt)
			v = vmax * (D - tt) / r
		k = clampf(sd / maxf(dist, 0.001), 0.0, 1.0)
	else:
		var u: = tt / D
		k = u * u * (3.0 - 2.0 * u)
		v = dist / D * 6.0 * u * (1.0 - u)
	n.global_position = a.lerp(b, k)
	if n.get("model") != null:
		if tt > 0.0 and tt < D:
			n.model.rotation.y = lerp_angle(n.model.rotation.y, bc_dir(a, b), 0.18)
			_walk[n.model] = v
		else:
			_walk.erase(n.model)


func _player_on(p: Vector3, yaw: float) -> void :
	main.player.visible = true
	main.player.process_mode = Node.PROCESS_MODE_DISABLED
	main.player.global_position = p
	main.player.reset_physics_interpolation()
	main.player.model.process_mode = Node.PROCESS_MODE_ALWAYS
	if not _anim.has(main.player.model):
		_anim.append(main.player.model)
	main.player.model.rotation.y = yaw
	main.player.model.set_pose("")

func _player_off() -> void :
	main.player.visible = false
	main.player.process_mode = Node.PROCESS_MODE_INHERIT
	_anim.erase(main.player.model)
	_walk.erase(main.player.model)
	main.player.model.process_mode = Node.PROCESS_MODE_INHERIT


func _shoot_from(from: Vector3, aim: Vector3, vol: float, shooter: Node3D = null) -> void :
	# v0.27.9: gerçekçi atış — namlu ucu, sekme payı, geri tepme, kovan, namlu alevi ışığı, kamera sarsıntısı
	if shooter != null and is_instance_valid(shooter) and shooter.get("model") != null:
		var hm: HumanModel = shooter.model
		hm.rotation.y = bc_dir(shooter.global_position, aim)
		if hm.has_method("muzzle_pos"):
			var mp: Vector3 = hm.muzzle_pos()
			if mp.distance_to(from) < 2.5:
				from = mp
		hm.play_action("recoil", 0.18)
	aim += Vector3(randf_range(-0.25, 0.25), randf_range(-0.15, 0.2), randf_range(-0.25, 0.25))
	var dirv: = (aim - from).normalized()
	var rq: = PhysicsRayQueryParameters3D.create(from, from + dirv * 40.0, 1)
	var hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(rq)
	var tgt: Vector3 = hit["position"] if not hit.is_empty() else from + dirv * 40.0
	main.fx.muzzle(from, false)
	main.fx.tracer(from, tgt)
	var right: = dirv.cross(Vector3.UP).normalized()
	if main.fx.has_method("shell"):
		main.fx.shell(from - dirv * 0.1, right, from.y - 1.4)
	if not hit.is_empty():
		main.fx.impact(tgt, hit["normal"], randf() < 0.35)
	_cine("shot", vol, randf_range(0.88, 1.1))
	var d: = cam.global_position.distance_to(from)
	_kick = maxf(_kick, clampf(0.05 - d * 0.0035, 0.004, 0.05))


func _drive_car(at: Vector3, yaw: float = - PI * 0.5) -> void :
	if _car == null or not is_instance_valid(_car):
		return
	var previous: = _car.global_position
	var ray: = PhysicsRayQueryParameters3D.create(at + Vector3(0, 1.5, 0), at - Vector3(0, 3, 0), 1)
	var hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		at.y = (hit["position"] as Vector3).y + 0.015
	_car.global_position = at
	_car.rotation.y = yaw
	var travel: = at.distance_to(previous)
	for pair in _car._wheel_spin:
		(pair[0] as Node3D).rotation.x -= travel / _car._wheel_r * float(pair[1])

func _cover(n: NPC, down: bool, look: Vector3) -> void :
	if n == null or not is_instance_valid(n):
		return
	# v0.65: siperden çıkınca ayağa kalkıp hedefe doğrulmak yerine diz çökmüş nişan alır (bacak/kalça/omuz eşgüdümlü)
	# v0.69.0: ateş ederken siperin arkasından ayağa kalkar, iki elle nişan alır; ateş bitince yeniden çömelir
	n.model.crouch = down
	n.model.cover_crouch = down
	var next_pose: = "" if down else "aim"
	if n.model.pose != next_pose:
		n.model.set_pose(next_pose)
	n.model.rotation.y = bc_dir(n.global_position, look)

func _set_time(h: float) -> void :
	Game.day_time = h
	main._sky_t = 0.0
	main._update_day(0.0)

func _freeze(n: Node) -> void :
	if n != null and is_instance_valid(n):
		n.process_mode = Node.PROCESS_MODE_DISABLED
		_frozen.append(n)
		if n.get("model") is HumanModel:
			var m: HumanModel = n.get("model")
			m.process_mode = Node.PROCESS_MODE_ALWAYS
			_anim.append(m)


func _place(n: Node3D, p: Vector3, yaw: float) -> void :
	n.global_position = p
	if n.get("model") != null:
		n.model.rotation.y = yaw
		n.model.set_pose("")
		if n.model is HumanModel:
			n.model.use_impostor(false)
			n.model.imp_frozen = false
	n.reset_physics_interpolation()


var _boss_boarding: = false
## v0.69.0: kapı animasyonu yok — Necmi sürücü kapısının önüne yürür, eğilip koltuğa geçer
func _board(n: Node3D, idx: int, pose_after: String = "") -> void :
	if _car == null or not is_instance_valid(_car) or n == null or not is_instance_valid(n):
		return
	var sp: Dictionary = CarModels.seat_points(str(_car.get("model_id")))
	if idx >= (sp["seats"] as Array).size():
		return
	var seat_l: Vector3 = sp["seats"][idx]
	var sd: float = signf(seat_l.x) if absf(seat_l.x) > 0.01 else -1.0
	var host: Node3D = CarSeats._host(_car)
	var out_w: Vector3 = host.to_global(Vector3(sd * 1.05, 0.0, seat_l.z - 0.15))
	out_w.y = n.global_position.y
	var a: Vector3 = n.global_position
	var dur: = clampf(a.distance_to(out_w) / 1.5, 0.25, 2.5)
	var t: = 0.0
	while t < dur:
		await get_tree().process_frame
		if not active:
			return
		t += get_process_delta_time()
		_move(n, a, out_w, t, 0.0, dur, 1.6)
	_walk.erase(n.model)
	var in_w: Vector3 = host.to_global(Vector3(seat_l.x, 0.0, seat_l.z))
	n.model.rotation.y = bc_dir(out_w, Vector3(in_w.x, out_w.y, in_w.z))
	n.model.crouch = true
	t = 0.0
	while t < 0.3:
		await get_tree().process_frame
		t += get_process_delta_time()
	n.model.crouch = false
	CarSeats.seat(_car, n.model, idx)
	if pose_after != "":
		n.model.set_pose(pose_after)

func _boss_board() -> void :
	_boss_boarding = true
	_boss.model.set_weapon("")
	await _board(_boss, 0, "drive_tesbih")
	_boss_boarding = false

var _cover_prop: Node3D = null
## Devrilmiş çay masası: yan yatmış yuvarlak tabla (siper) + havaya bakan ayak
func _cover_table(at: Vector3, yaw: float) -> void :
	if _cover_prop != null and is_instance_valid(_cover_prop):
		_cover_prop.queue_free()
	var root: = Node3D.new()
	root.name = "IntroSiperMasa"
	main.add_child(root)
	root.global_position = at
	root.rotation.y = yaw
	var wood: = StandardMaterial3D.new()
	wood.albedo_color = Color(0.36, 0.22, 0.12)
	wood.roughness = 0.7
	var metal: = StandardMaterial3D.new()
	metal.albedo_color = Color(0.18, 0.18, 0.2)
	metal.metallic = 0.6
	metal.roughness = 0.4
	for k in 2:
		var top: = MeshInstance3D.new()
		var cy: = CylinderMesh.new()
		cy.top_radius = 0.48
		cy.bottom_radius = 0.48
		cy.height = 0.04
		top.mesh = cy
		top.material_override = wood
		top.rotation.x = PI * 0.5
		top.position = Vector3((k - 0.5) * 0.9, 0.48, 0.0)
		root.add_child(top)
		var leg: = MeshInstance3D.new()
		var lg: = CylinderMesh.new()
		lg.top_radius = 0.025
		lg.bottom_radius = 0.025
		lg.height = 0.68
		leg.mesh = lg
		leg.material_override = metal
		leg.rotation.x = PI * 0.5
		leg.position = Vector3((k - 0.5) * 0.9, 0.48, -0.36)
		root.add_child(leg)
		var foot: = MeshInstance3D.new()
		var ft: = CylinderMesh.new()
		ft.top_radius = 0.2
		ft.bottom_radius = 0.2
		ft.height = 0.03
		foot.mesh = ft
		foot.material_override = metal
		foot.rotation.x = PI * 0.5
		foot.position = Vector3((k - 0.5) * 0.9, 0.48, -0.7)
		root.add_child(foot)
	_cover_prop = root

## Siperdeki karakteri ayakta görünmeden doğrudan çömelik başlat
func _snap_crouch(n: NPC) -> void :
	if n == null or not is_instance_valid(n):
		return
	var hs: float = n.model.scale.y
	n.model.set("_seat_drop", -0.52 * hs)
	n.model.position.y = -0.52 * hs

static func bc_dir(a: Vector3, b: Vector3) -> float:
	var d: = b - a
	return atan2(d.x, d.z)


func play(on_done: Callable) -> void :
	if active:
		return
	if _layer == null:
		_build_ui()
	active = true
	_skip = false
	_on_done = on_done
	_layer.visible = true
	_fade.color.a = 1.0
	Game.set_meta("cutscene", true)
	if cam == null:
		cam = Camera3D.new()
		cam.fov = 50.0
		cam.far = 300.0
		main.add_child(cam)
	main.player.frozen = true
	main.player.visible = false
	main.hud.visible = false
	if main.get("_wp_beam") != null and is_instance_valid(main._wp_beam):
		main._wp_beam.visible = false

	for t in main._name_tags:
		if is_instance_valid(t):
			t.visible = false
	_marker_was = main.missions.marker.visible if main.missions and main.missions.marker else false
	if main.missions and main.missions.marker:
		main.missions.marker.visible = false
	_day0 = Game.day_time
	await _run()
	await _finish()

func _run() -> void :
	_ff = Engine.has_meta("intro_to_raid") or Engine.has_meta("intro_to_reply") or Engine.has_meta("intro_audit")
	var P: Dictionary = main.world.points

	var beds: Array = P["hosp_beds"]
	var bed: Vector3 = (beds[0] as Array)[0]
	_dede = IndoorPerson.new()
	_dede.setup("dede", "Dede Hırt Hasan", {"gender": "m", "age": "yasli", "style": "shirt", "top": Color(0.52, 0.68, 0.84), "bottom": Color(0.48, 0.62, 0.78), 
		"hair": "short", "hair_col": Color(0.9, 0.9, 0.88), "beard": true, "stubble": false, "build": 0.9, "nose": 1.3, 
		"skin": Color(0.84, 0.66, 0.52), "shoes": "sneaker", "shoe_col": Color(0.82, 0.82, 0.8)}, {"yatak": {"pos": bed, "yaw": 0.0, "pose": "bed"}}, [[0.0, "yatak"]])
	_dede.player = main.player
	main.add_child(_dede)
	_dede.update_schedule(0.0, true)
	_dede.model.set_pose("bed")
	_dede.process_mode = Node.PROCESS_MODE_DISABLED
	_anim.append(_dede.model)
	for i in 40:
		_dede.model.animate(0.0, 0.1)
	_cemil = main.npc_by_id("cemil")
	if _cemil != null:
		_cemil_pos = _cemil.global_position
		_cemil_yaw = _cemil.model.rotation.y if _cemil.model else 0.0
		_freeze(_cemil)

		_cemil_top = _cemil.model.look.get("top", _cemil_top)
		_cemil.model.apply_outfit({"top": Color(0.72, 0.07, 0.06), "style": "puffer"})
	_necati = main.npc_by_id("necati")
	if _necati != null:
		_necati_pos = _necati.global_position
		_necati_yaw = _necati.model.rotation.y if _necati.model else 0.0
		_freeze(_necati)

	var shr: Dictionary = main.world.shops.get("cay", {})
	var door_r: Vector3 = shr.get("door_out", Vector3(-34.0, 0, 8.7))
	var in_r: Vector3 = shr.get("inside", Vector3(-34.0, 0, 12.2))

	var side: = signf(in_r.z - door_r.z)
	if side == 0.0:
		side = 1.0
	var zf: float = door_r.z + side * 1.3
	var front: = Vector3(door_r.x, 0, zf)
	var road_z: = zf - side * 6.0
	for m in main.territory.members:
		if is_instance_valid(m) and (m as GangMember).boss_id == "necmi" and not m.is_neutralized():
			_boss_was = true
			_boss_home = m.global_position
	_boss = main.territory.spawn_boss()
	var men: Array = []
	for k in 2:
		var g: GangMember = main.territory.spawn_member("Yokuşbaşı", front + Vector3(-2.0 + k * 4.0, 0, - side * 3.0), false, "tabanca")
		men.append(g)
		_spawned.append(g)
	for g in [_boss] + men:
		_freeze(g)
		(g as GangMember).set_state(NPC.S.AT_PLACE)
	_car = main.spawn_car(Vector3(front.x - 45.0, 0.02, road_z), - PI * 0.5, "civil", Color(0.05, 0.05, 0.06), "Necmi'nin BWM F30'u", "bavyera")
	_car.set_physics_process(false)
	_car.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var car_stop: = Vector3(front.x - 3.5, 0.02, road_z)
	_audio_start()
	if not await _card_show("Dedem Hırt Hasan, bu mahallenin son delikanlısıydı.", 3.2): return


	_set_time(15.5)
	_beep_on = true
	pass  # v0.25.2: dramatik kalp atışı kaldırıldı
	var head: Vector3 = _dede.model._head.global_position if _dede.model._head else bed + Vector3(0, 0.75, 0)

	var away: Vector3 = PlacesBuilder.HOSP_O - bed
	away.y = 0.0
	away = away.normalized() if away.length() > 0.1 else Vector3(0, 0, 1)
	var perp: = Vector3( - away.z, 0, away.x)
	if _cemil != null:

		var cp: Vector3 = bed + away * 0.9 - perp * 1.6
		cp.y = PlacesBuilder.HOSP_O.y
		_place(_cemil, cp, bc_dir(cp, head))
	var hd: Vector3 = head
	var upv: = Vector3.UP

	var gp: Vector3 = bed + away * 1.15 + perp * 0.75
	gp.y = PlacesBuilder.HOSP_O.y
	main.player.teleport(gp + Vector3(0, 0.05, 0), 0.0)
	main.player.visible = true

	main.player.process_mode = Node.PROCESS_MODE_DISABLED
	main.player.global_position = gp
	main.player.reset_physics_interpolation()
	main.player.model.process_mode = Node.PROCESS_MODE_ALWAYS
	_anim.append(main.player.model)
	main.player.model.rotation.y = bc_dir(gp, head)
	main.player.model.set_pose("")
	var gh: Vector3 = gp + Vector3(0, 1.62, 0)
	_fade_to(0.0, 0.8)
	_say(_dede, "Dede Hırt Hasan", "Torunum... gel, yaklaş. Vaktim az.", 3.6)
	var bc: = bed.lerp(head, 0.55) + Vector3(0, 0.3, 0)
	if not await _shot(bc + away * 3.4 + perp * 1.7 + upv * 1.4, bc, bc + away * 2.6 + perp * 1.3 + upv * 1.15, bc + (hd - bc) * 0.3, 3.8): return

	_say(_dede, "Dede Hırt Hasan", "Bak oğlum... bu Cemil. Kırk yıldır benim adamım. Bundan sonra senin adamın.", 5.2)
	pass  # v0.25.2: dramatik kalp atışı kaldırıldı
	var cemh: Vector3 = (_cemil.global_position + upv * 1.6) if _cemil != null else hd
	var mid_h: = hd.lerp(cemh, 0.5)

	if not await _shot(hd + perp * 1.9 + away * 1.4 + upv * 0.9, mid_h.lerp(hd, 0.2), hd + perp * 2.1 + away * 1.6 + upv * 0.95, mid_h.lerp(hd, 0.3), 5.2): return
	if _cemil != null:

		_say(_cemil, "Kara Cemil", "Merak etme Hasan Abi. Torunun bana emanet.", 2.8)
		if not await _shot(hd + perp * 0.55 - away * 0.05 + upv * 0.6, cemh, hd + perp * 0.45 + away * 0.1 + upv * 0.55, cemh, 2.8): return

	if Engine.has_meta("intro_to_reply") and not Engine.has_meta("intro_audit"):
		_ff = false
	_say(main.player, "Ben", "Tamam dede. Cemil Abi başımın üstünde.", 3.6)
	if not await _shot(gh + (hd - gh).normalized() * 1.25 + upv * 0.1 + perp * 0.25, gh, gh + (hd - gh).normalized() * 1.0 + upv * 0.05 + perp * 0.2, gh, 3.6): return

	_say(_dede, "Dede Hırt Hasan", "Ocak artık senin. O ocak bizim namusumuz; esnafı koru, racondan şaşma.", 5.0)
	pass  # v0.25.2: dramatik kalp atışı kaldırıldı
	if not await _shot(hd + upv * 0.8 + away * 1.05 + perp * 0.3, hd + upv * 0.05, hd + upv * 0.6 + away * 0.8 + perp * 0.22, hd + upv * 0.05, 5.0): return
	_say(_dede, "Dede Hırt Hasan", "Çakal Necmi'ye bu mahalleyi bırakma... oğlum.", 4.2)
	pass  # v0.25.2: dramatik kalp atışı kaldırıldı
	if not await _shot(hd + upv * 0.62 + away * 0.85 - perp * 0.25, hd + upv * 0.05, hd + upv * 0.5 + away * 0.62 - perp * 0.18, hd + upv * 0.05, 4.2): return

	_say(main.player, "Ben", "Söz dede. Ocağı da mahalleyi de kimseye bırakmayacağım.", 4.6)
	if not await _shot(gh + (hd - gh).normalized() * 1.1 + upv * 0.05 - perp * 0.2, gh, gh + (hd - gh).normalized() * 0.85 - perp * 0.15, gh + Vector3(0, -0.05, 0), 4.6): return
	_say_clear()
	main.player.visible = false
	main.player.process_mode = Node.PROCESS_MODE_INHERIT
	_anim.erase(main.player.model)
	main.player.model.process_mode = Node.PROCESS_MODE_INHERIT
	_beep_on = false
	Sfx.play("monitor", -14.0, 0.98)
	_music(-14.0, -40.0)
	await _fade_to(1.0, 0.7)
	if _skip: return
	if not await _card_show("Cenazeden üç gün sonra...\nHIRT ÇAY OCAĞI", 2.8): return



	_front = front
	_side = side
	var nec: = _necati
	_clear_stage(front, 70.0)

	for g in [_boss] + men:
		(g as Node3D).visible = false


	_set_time(9.6)
	var sz: = - side
	var sign_at: = door_r + Vector3(0, 3.4, - sz * 1.3)
	_fade_to(0.0, 0.7)
	_music(-10.0, -40.0)
	_cine("shop_bell", -10.0)
	get_tree().create_timer(1.6).timeout.connect( func(): if active: _cine("tea_clink", -8.0))
	get_tree().create_timer(4.5).timeout.connect( func(): if active: _cine("tea_clink", -10.0, 1.08))
	_say(null, "", "Cemil Abi kırk yıl dedemin yanında çay taşımış, onun adamıymış.", 4.6)
	if not await _shot(door_r + Vector3(7.5, 2.6, sz * 7.0), sign_at, door_r + Vector3(4.0, 2.0, sz * 5.0), sign_at + Vector3(0, -0.8, 0), 4.6): return


	var p_me: = _L(0.5, 2.9)
	var p_cm: = _L(-0.5, 3.4)
	var p_nc: = _L(-1.1, 5.2)
	_player_on(p_me, bc_dir(p_me, p_cm))
	if _cemil != null:
		_place(_cemil, p_cm, bc_dir(p_cm, p_me))
		_cemil.model.set_pose("point", 3.0)
	if nec != null:
		_place(nec, p_nc, bc_dir(p_nc, p_me.lerp(p_cm, 0.5)))
		nec.model.crouch = false
		nec.model.cover_crouch = false
	var grp: = p_me.lerp(p_cm, 0.5) + Vector3(0, 1.5, 0)
	_say(null, "", "Ocağın anahtarını bana uzattı. Artık ocak benim, Cemil Abi de benim adamım.", 4.8)
	if not await _shot(_L(1.4, 5.5, 1.7), grp, _L(1.2, 5.2, 1.65), grp + Vector3(0, -0.05, 0), 15.0, _timed([
		_at(7.5, main.player, "Ben", "Artık burası bizim Cemil Abi. Dedemin ocağını çakallara yem etmeyeceğiz.")])): return
	var cmh: = p_cm + Vector3(0, 1.62, 0)
	_say(_cemil, "Kara Cemil", "Dedenin emaneti başımın üstünde evlat. Bu kapıdan kimse haraç alamaz.", 5.0)
	if not await _shot(_L(1.5, 2.85, 1.75), cmh, _L(1.9, 2.3, 1.8), p_cm.lerp(p_nc, 0.5) + Vector3(0, 1.5, 0), 15.0, _timed([
		_at(7.5, nec, "Çaycı Necati", "Çaylar benden abi, Hasan Abi'nin ruhuna!")])): return

	var p_out: = _L(0.0, -2.6)
	var p_door: = _L(0.0, 0.4)
	_say(main.player, "Ben", "Ben mahalleyi bir dolaşayım. Siz ocağa göz kulak olun.", 4.0)
	var leave_me: = func(t: float):
		if t < 11.5:
			_move(main.player, p_me, p_door, t, 8.5, 11.5, 1.5)
		else:
			_move(main.player, p_door, p_out, t, 11.5, 14.5, 1.5)
	if not await _shot(_L(0.0, 8.5, 1.75), _L(0.0, 1.8, 1.35), _L(0.0, 7.6, 1.7), _L(0.0, 0.8, 1.3), 15.0, _timed([
		_at(5.5, _cemil, "Kara Cemil", "Sen git evlat. Burası bize emanet.")], leave_me)): return
	_say_clear()
	_player_off()
	await _fade_to(1.0, 0.5)
	if _skip: return
	if not await _card_show("Aynı gün öğleden sonra\nHIRT ÇAY OCAĞI", 2.4): return


	_ff = Engine.has_meta("intro_to_pov") or Engine.has_meta("intro_audit")
	_music(-40.0, -9.0)
	_set_time(10.6)
	for k in men.size():
		(men[k] as Node3D).visible = false
	_boss.visible = false
	var p_cd: = _L(0.0, -0.6)
	var p_nd: = _L(0.7, 0.9)
	var p_bs: = _L(-0.4, -3.1)
	if _cemil != null:
		_place(_cemil, p_cd, bc_dir(p_cd, p_bs))
	if nec != null:
		_place(nec, p_nd, bc_dir(p_nd, p_bs))
	_fade_to(0.0, 0.6)
	var cam_a: = front + Vector3(-9.0, 1.6, - side * 4.2)
	var skid_done: = [false]
	_cine("rumble", -10.0, 0.9)
	var arrive: = func(t: float):
		var k: = clampf(t / 6.0, 0.0, 1.0)
		var e: = 1.0 - pow(1.0 - k, 2.4)
		_drive_car(Vector3(front.x - 45.0, 0.02, road_z).lerp(car_stop, e))

		if t >= 5.2 and not skid_done[0]:
			skid_done[0] = true
			pass  # v0.25.3: Necmi sahnesi lastik sesi kaldırıldı
	# v0.69.0: araba gelirken Necmi direksiyonda tespih çekiyor, adamları yanında ve arkada oturuyor (görünür)
	_boss.model.set_weapon("")
	CarSeats.seat(_car, _boss.model, 0)
	_boss.model.set_pose("drive_tesbih")
	for k in men.size():
		var gm: GangMember = men[k]
		gm.model.set_weapon("")
		CarSeats.seat(_car, gm.model, k + 1)
	_say_clear()
	if not await _shot(cam_a, Vector3(front.x - 30, 1.0, road_z), cam_a + Vector3(1.5, 0.1, 0), car_stop + Vector3(0, 0.8, 0), 6.2, arrive): return
	_drive_car(car_stop)
	# arabadan inip ocağın önüne geçerler (sonraki planda dışarıdalar)
	CarSeats.unseat(_boss.model)
	for k in men.size():
		CarSeats.unseat((men[k] as GangMember).model)
		(men[k] as GangMember).model.set_weapon("tabanca")
	if not skid_done[0]:
		pass  # v0.25.3: Necmi sahnesi lastik sesi kaldırıldı

	_place(_boss, p_bs, bc_dir(p_bs, p_cd))
	_boss.visible = true
	_boss.model.set_weapon("")
	var p_men: = [_L(-2.0, -4.2), _L(1.8, -4.3)]
	for k in men.size():
		var g: GangMember = men[k]
		_place(g, p_men[k], bc_dir(p_men[k], p_cd))
		g.visible = true
		g.model.set_weapon("")


	var bh: = p_bs + Vector3(0, 1.6, 0)
	var ch: = p_cd + Vector3(0, 1.65, 0)
	var mid: = bh.lerp(ch, 0.5)
	_say(_boss, "Çakal Necmi", "Cemil! Hırt Hasan öldü. Bu ocak artık bana haraç verecek: haftalık beş bin.", 5.0)
	if not await _shot(mid + Vector3(3.8, 0.1, 0.3), mid, mid + Vector3(3.3, 0.08, 0.1), mid, 15.0, _timed([
		_at(7.5, _cemil, "Kara Cemil", "Bu ocak elli yıldır kimseye haraç vermedi Necmi. Bizden de çıkmaz.")])): return
	_boss.model.set_pose("talk", 6.0)
	_say(_boss, "Çakal Necmi", "Racon değişti Cemil! Hasan Abi toprak oldu, bu mahallenin yeni sahibi benim.", 5.0)
	if not await _shot(mid + Vector3(-4.0, 0.15, -0.2), mid, mid + Vector3(-3.5, 0.1, 0.0), mid, 15.0, _timed([
		_at(7.5, _cemil, "Kara Cemil", "Hasan Abi'nin torunu var. Sen bu ocağın eşiğinden içeri adım atamazsın.")])): return

	_boss.model.set_pose("point", 4.0)
	_say(_boss, "Çakal Necmi", "Ödemezseniz bu ocak her gün böyle yanar!", 4.0)
	if not _ff:
		get_tree().create_timer(maxf(0.1, SHOT_MIN - 4.2)).timeout.connect( func(): if active and not _skip: _cine("riser", -9.0))
	var guns_up: = [false]
	var draw: = func(t: float):
		if t >= 4.5 and not guns_up[0]:
			guns_up[0] = true
			pass  # v0.25.3: Necmi sahnesi silah kurma sesi kaldırıldı
			for g in men:
				(g as GangMember).model.set_weapon("tabanca")
				(g as GangMember).model.set_pose("aim", 30.0)
				(g as GangMember).model.rotation.y = bc_dir((g as Node3D).global_position, p_cd)
		if t >= 12.0 and _boss.model.pose != "aim":
			_boss.model.set_weapon("tabanca")
			_boss.model.set_pose("aim", 20.0)
	if not await _shot(ch + Vector3(1.25, -0.1, side * 0.35), bh, ch + Vector3(1.1, -0.12, side * 0.2), bh, 15.0, _timed([
		_at(7.0, _cemil, "Kara Cemil", "Silah mı çekiyorsun bana? Hasan Abi'nin ocağında?"), 
		_at(12.5, _boss, "Çakal Necmi", "Sıkın!")], draw)): return


	var tb: = _L(2.6, 4.1)
	var p_cc: = _L(2.3, 4.8)
	var p_nn: = _L(3.3, 5.15)
	var dview: = _L(0.0, -1.0, 1.3)
	if _cemil != null:
		_cemil.model.set_weapon("tabanca")
	if nec != null:
		nec.model.set_weapon("tabanca")
	_boss.model.set_pose("")
	_boss.model.set_weapon("")
	var p_bs2: = _L(-0.6, -5.0)
	var fire_n: = [0]
	var gnext: = [0.4, 0.75]     # her adamın bir sonraki atış zamanı
	var gburst: = [3, 2]         # seride kalan mermi
	var gang_fire: = func(t: float, inside: bool):
		if t < 0.4 or t > 13.0 or (t > 6.0 and t < 7.2):
			return
		for gi in men.size():
			if t < float(gnext[gi]):
				continue
			var g: GangMember = men[gi]
			fire_n[0] += 1
			gburst[gi] = int(gburst[gi]) - 1
			if int(gburst[gi]) <= 0:
				gburst[gi] = randi_range(2, 4)
				gnext[gi] = t + randf_range(0.7, 1.5)   # şarjör/nişan arası
			else:
				gnext[gi] = t + randf_range(0.11, 0.2)  # seri
			var mz: Vector3 = g.global_position + Vector3(0, 1.42, 0) + Vector3(0, 0, side * 0.55)
			var aim: Vector3
			if inside and fire_n[0] %3 == 0:
				aim = tb + Vector3(randf_range(-0.5, 0.5), randf_range(0.7, 1.1), 0)
			elif inside:
				aim = _L(randf_range(-1.3, 1.3), randf_range(3.0, 11.0), randf_range(0.9, 2.6))
			else:
				aim = front + Vector3(randf_range(-3.5, 3.5), randf_range(1.0, 3.6), side * randf_range(0.5, 3.0))
			_shoot_from(mz, aim, -4.0 if not inside else -7.0, g)
			if fire_n[0] %3 == 1:
				_cine_glass(-4.0)
			elif fire_n[0] %3 == 2:
				_cine(["wood_0", "wood_1", "plate_0", "metal_0"][randi() % 4], -7.0, randf_range(0.9, 1.15))
	_cover_table(_L(2.75, 4.05), bc_dir(_L(2.75, 4.05), dview))
	var run_in: = func(t: float):
		_move(_boss, p_bs, p_bs2, t, 0.2, 1.2, 3.0)
		if _cemil != null:
			_move(_cemil, p_cd, p_cc, t, 0.2, 1.6, 5.0)
			if t >= 1.6:
				_cover(_cemil, true, dview)
		if nec != null:
			_move(nec, p_nd, p_nn, t, 0.1, 1.4, 5.0)
			if t >= 1.4:
				_cover(nec, true, dview)
		gang_fire.call(t, false)
	_music(-40.0, -5.0)
	if not _ff:
		get_tree().create_timer(0.55).timeout.connect( func(): if active and not _skip: _cine("burst", -5.0))
	_say(_cemil, "Kara Cemil", "Necati, masanın arkasına!", 2.0)
	var fa: = _L(-7.5, -3.2, 1.4)
	if not await _shot(fa, front + Vector3(0, 1.4, side * 1.0), fa + Vector3(1.2, 0.3, side * 0.8), front + Vector3(0.5, 1.4, side * 1.0), 5.5, _timed([
		_at(2.6, null, "", "")], run_in, false)): return

	if _cemil != null:
		_place(_cemil, p_cc, 0.0)
		_cover(_cemil, true, dview)
		_snap_crouch(_cemil)
	if nec != null:
		_place(nec, p_nn, 0.0)
		_cover(nec, true, dview)
		_snap_crouch(nec)
	var back_n: = [0]
	var rnext: = [0.0]
	var return_fire: = func(t: float, out_shot: bool):
		var up: = (t > 4.0 and t < 6.6) or (t > 9.2 and t < 11.8) or (out_shot and t < 3.0)
		_cover(_cemil, not up, dview)
		_cover(nec, not (up and t > 4.4), dview)
		if up and t >= float(rnext[0]):
			rnext[0] = t + (randf_range(0.16, 0.26) if back_n[0] % 3 != 2 else randf_range(0.5, 0.9))
			back_n[0] += 1
			var sh: NPC = _cemil if back_n[0] %2 == 0 or nec == null else nec
			if sh == null or sh.model.crouch:
				return
			var mz2: Vector3 = sh.global_position + Vector3(0, 1.4, 0) + (dview - sh.global_position).normalized() * 0.45
			var aim2: Vector3 = (men[back_n[0] %men.size()] as Node3D).global_position + Vector3(randf_range(-1.2, 1.2), randf_range(0.6, 1.8), randf_range(-1.0, 0.4))
			_shoot_from(mz2, aim2, -6.0 if out_shot else -3.0, sh)
	var in_fight: = func(t: float):
		gang_fire.call(t, true)
		return_fire.call(t, false)
		pass   # kamera sarsıntısı artık her atışta (_kick)
	if Engine.has_meta("intro_to_cover") and not Engine.has_meta("intro_audit"):
		_ff = false
	_say(nec, "Çaycı Necati", "Abi, bunlar delirmiş!", 2.5)
	# v0.69.0: yandan, alçak açı — devrilmiş masanın arkasındaki Cemil ve Necati, camın ardında Necmi'nin adamları
	if not await _shot(_L(6.4, 4.0, 1.05), _L(2.4, 4.3, 0.95), _L(6.1, 5.0, 1.0), _L(2.2, 3.6, 1.05), 12.5, _timed([
		_at(3.2, _cemil, "Kara Cemil", "Hasan Abi'nin ocağına kurşun sıkılmaz! Ver ateşi Necati!")], in_fight, false)): return

	var p_bcar: = car_stop + Vector3(0.7, 0, side * 1.5)
	var p_mcar: = [car_stop + Vector3(-1.0, 0, side * 1.3), car_stop + Vector3(1.6, 0, side * 1.3)]
	var flee: = func(t: float):
		return_fire.call(t, true)
		if t < 3.0:
			gang_fire.call(t, false)
		_move(_boss, p_bs2, p_bcar, t, 3.3, 5.0, 4.5)
		for k in men.size():
			var g: GangMember = men[k]
			if t >= 3.4 and g.model.pose == "aim":
				g.model.set_pose("")
			if not g.has_meta("intro_boarding"):
				_move(g, p_men[k], p_mcar[k], t, 3.4 + k * 0.5, 5.8 + k * 0.5, 2.6)
				if t >= 5.8 + k * 0.5:
					g.set_meta("intro_boarding", true)
					g.model.set_weapon("")
					_board(g, k + 1)
		if t >= 5.0:
			_boss.model.rotation.y = bc_dir(_boss.global_position, front)
	_say_clear()
	var sc: = front + Vector3(5.5, 1.3, - side * 8.0)
	if not await _shot(sc, front + Vector3(-1.5, 1.1, - side * 4.5), sc + Vector3(-0.5, 0.0, side * 0.3), car_stop + Vector3(1.5, 1.0, side * 1.2), 6.6, _timed([
		_at(3.0, _boss, "Çakal Necmi", "Çekilin! Binin arabaya!")], flee, false)): return
	_music(-40.0, -16.0)
	for k in men.size():
		var g: GangMember = men[k]
		if not CarSeats.is_seated(g.model):
			g.model.set_weapon("")
			CarSeats.seat(_car, g.model, k + 1)
	_cover(_cemil, true, dview)
	_cover(nec, true, dview)


	_place(_boss, p_bcar, bc_dir(p_bcar, front))
	_boss.model.set_weapon("tabanca")
	_boss.model.set_pose("point", 6.0)
	var bh2: = p_bcar + Vector3(0, 1.6, 0)
	_say(_boss, "Çakal Necmi", "Hırt Hasan'ın torunu duysun: o ocağı da bu mahalleyi de alacağım. Karşıma çıkan, dedesinin yanına gider!", 6.0)
	var dc: = _L(-0.5, -1.0, 1.5)
	if not await _shot(dc, bh2, dc + (bh2 - dc).normalized() * 0.4, bh2 + Vector3(0, 0.05, 0), 5.0): return
	_say_clear()


	_music(-11.0, -40.0)
	# v0.65: Necmi arabaya kapıdan biner (kapı gerçekten açılıp kapanır), direksiyonda tespih çekerek uzaklaşır
	var boarded: = [false]
	var board_cb: = func(t: float):
		if not boarded[0]:
			boarded[0] = true
			_boss_board()
	var cb1: = car_stop + Vector3(-0.6, 1.5, -5.4)
	if not await _shot(cb1, car_stop + Vector3(0.2, 1.0, -0.6), cb1 + Vector3(0.9, 0.0, 0.5), car_stop + Vector3(0.2, 1.1, -0.4), 4.6, board_cb): return
	while _boss_boarding:
		await get_tree().process_frame
	_boss.global_position = _car.global_position
	# v0.27.9: Necmi ileri gidip kavşakta (x=0) sağa döner ve uzaklaşır; araba sahne sonunda kaldırılır
	# (eskiden düz 40 m gidip kavşağın ortasında kalıyordu).
	var turn_x: = -2.0 - 4.0       # dönüş yayının başladığı x (kavşak şeridi x=-2)
	var lane_x: = -2.0
	var R: = absf(lane_x - turn_x) # dönüş yarıçapı
	var dir_z: = 1.0               # sağa dönüş: doğuya giderken sağ = +z
	var p_path: = func(sd: float) -> Array:
		var L1: = turn_x - car_stop.x
		if sd <= L1:
			return [car_stop + Vector3(sd, 0, 0), - PI * 0.5]
		var arc: = R * PI * 0.5
		if sd <= L1 + arc:
			var ang: = (sd - L1) / R
			return [Vector3(turn_x + sin(ang) * R, car_stop.y, road_z + dir_z * (1.0 - cos(ang)) * R), - PI * 0.5 - ang * dir_z]
		var s2: = sd - L1 - arc
		return [Vector3(lane_x, car_stop.y, road_z + dir_z * (R + s2)), - PI * 0.5 - PI * 0.5 * dir_z]
	var leave: = func(t: float):
		var sd: float = minf(0.5 * 7.0 * t * t, 14.0 * t - 7.0) if t > 2.0 else 0.5 * 7.0 * t * t
		var pr: Array = p_path.call(sd)
		_drive_car(pr[0], float(pr[1]))
	var cw: = front + Vector3(6.0, 2.2, - side * 11.5)
	if not await _shot(cw, car_stop + Vector3(0, 0.8, 0), cw + Vector3(-2.0, 0.6, 0), Vector3(lane_x, 0.8, road_z + 6.0), 5.4, leave): return
	if _boss != null and is_instance_valid(_boss) and CarSeats.is_seated(_boss.model):
		CarSeats.unseat(_boss.model)
		_boss.visible = false
	if _car != null and is_instance_valid(_car):
		CarSeats.release_all(_car)
		for g in _spawned:
			if is_instance_valid(g):
				(g as Node3D).visible = false
		main.remove_car(_car)
		_car = null


	_music(-40.0, -14.0)
	var r0: = _L(13.0, -2.2)
	var r1: = _L(1.2, -2.0)
	_player_on(r0, bc_dir(r0, r1))
	var run_back: = func(t: float):
		_move(main.player, r0, r1, t, 0.8, 5.6, 5.0)
		if t >= 5.6:
			main.player.model.rotation.y = bc_dir(r1, _L(1.0, 3.0))
	_say_clear()
	var rc: = _L(-3.0, -3.6, 1.6)
	if not await _shot(rc, r0 + Vector3(0, 1.4, 0), rc + Vector3(1.3, 0, _side * 0.4), r1 + Vector3(0, 1.5, 0), 6.8, _timed([
		_at(5.0, main.player, "Ben", "Cemil Abi! Necati! İyi misiniz?")], run_back, false)): return


	var p_me2: = _L(1.0, 2.9)
	var p_cm2: = _L(1.9, 4.2)
	_player_on(p_me2, bc_dir(p_me2, p_cm2))
	if _cemil != null:
		_place(_cemil, p_cm2, bc_dir(p_cm2, p_me2))
		_cemil.model.crouch = false
		_cemil.model.cover_crouch = false
		_cemil.model.set_weapon("")
	if nec != null:
		_place(nec, p_nn, bc_dir(p_nn, p_me2))
		nec.model.crouch = false
		nec.model.cover_crouch = false
		nec.model.set_weapon("")
	_music(-12.0, -40.0)
	var m2: = p_me2.lerp(p_cm2, 0.5) + Vector3(0, 1.55, 0)
	_say(_cemil, "Kara Cemil", "İyiyiz evlat. Camlar gitti ama ocak yerinde.", 4.0)
	if not await _shot(_L(-1.0, 5.3, 1.66), m2, _L(-0.8, 5.15, 1.63), m2, 15.0, _timed([
		_at(7.5, main.player, "Ben", "Bunun hesabını soracağız Cemil Abi. Çakallara yem olmayacağız.")])): return
	_say_clear()
	_player_off()
	await _fade_to(1.0, 0.6)
	if _skip: return
	if not _ff:
		_cine("boom_drop", -6.0)
	if not await _card_show("Dedemin ocağı bana emanet.\nSavaş başladı.", 3.0): return

	_title.text = "HIRT\nMahallenin Hâkimi"
	_cine("drum_big", -2.0)
	var n: = _secs(2.6)
	for i in n:
		if _skip:
			break
		_title.modulate.a = minf(1.0, minf(float(i) / 20.0, float(n - i) / 20.0))
		await get_tree().process_frame
	_title.modulate.a = 0.0


func _finish() -> void :
	_q.clear()
	_hold_until = 0.0
	_audio_stop()
	_restore_stage()
	main.player.process_mode = Node.PROCESS_MODE_INHERIT
	if main.player.model:
		main.player.model.process_mode = Node.PROCESS_MODE_INHERIT
	_say_clear()
	_card.modulate.a = 0.0
	_title.modulate.a = 0.0
	_fade.color.a = 1.0
	for n in _frozen:
		if is_instance_valid(n):
			n.process_mode = Node.PROCESS_MODE_INHERIT
	for m in _anim:
		if is_instance_valid(m):
			(m as Node).process_mode = Node.PROCESS_MODE_INHERIT
	_frozen.clear()
	_anim.clear()
	for g in _spawned:
		if is_instance_valid(g):
			main.territory.members.erase(g)
			main.npcs.erase(g)
			g.queue_free()
	_spawned.clear()
	if _cover_prop != null and is_instance_valid(_cover_prop):
		_cover_prop.queue_free()
	_cover_prop = null
	if _boss != null and is_instance_valid(_boss):
		if _boss_was:
			_boss.global_position = _boss_home
			_boss.visible = true
			_boss.model.set_pose("")
			_boss.reset_physics_interpolation()
		else:
			main.territory.members.erase(_boss)
			main.npcs.erase(_boss)
			_boss.queue_free()
	_boss = null
	if _boss != null and is_instance_valid(_boss) and CarSeats.is_seated(_boss.model):
		CarSeats.unseat(_boss.model)
	if _car != null and is_instance_valid(_car):
		CarSeats.release_all(_car)
		for g in _spawned:
			if is_instance_valid(g):
				(g as Node3D).visible = false
		main.remove_car(_car)
	_car = null
	if _cemil != null and is_instance_valid(_cemil):
		_cemil.global_position = _cemil_pos
		if _cemil.model:
			_cemil.model.rotation.y = _cemil_yaw
			_cemil.model.set_pose("")
		_cemil.reset_physics_interpolation()
		if _cemil.model:
			_cemil.model.crouch = false
			_cemil.model.cover_crouch = false
			_cemil.model.set_weapon("")
			_cemil.model.apply_outfit({"top": _cemil_top})
	_cemil = null
	if _necati != null and is_instance_valid(_necati):
		_necati.global_position = _necati_pos
		if _necati.model:
			_necati.model.rotation.y = _necati_yaw
			_necati.model.crouch = false
			_necati.model.cover_crouch = false
			_necati.model.set_weapon("")
			_necati.model.set_pose("")
		_necati.reset_physics_interpolation()
	_necati = null
	_walk.clear()
	if _dede != null and is_instance_valid(_dede):
		_dede.queue_free()
	_dede = null
	if main.sanayi:
		for sh in main.sanayi.shops:
			main.sanayi.settle(sh)
			for key in ["usta", "cirak"]:
				var w = sh.get(key)
				if w and is_instance_valid(w):
					(w as SanayiUsta).model.set_pose("")
	for t in main._name_tags:
		if is_instance_valid(t):
			t.visible = Settings.get_v("show_names")
	if main.missions and main.missions.marker:
		main.missions.marker.visible = _marker_was
	main.fx.clear_all()
	_set_time(_day0)
	Game.remove_meta("cutscene")
	main.player.frozen = false
	main.player.visible = true
	main.hud.visible = true
	main.cam.camera.make_current()
	active = false
	if _on_done.is_valid():
		_on_done.call()

	_skip = false
	await _fade_to(0.0, 0.9)
	_layer.visible = false
