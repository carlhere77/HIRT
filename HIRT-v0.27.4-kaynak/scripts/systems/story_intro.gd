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
		_gesture(who, text, vd)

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
			if OS.has_environment("HIRT_INTRO_STILLS") and i == n - 1:
				_tick()
				await get_tree().process_frame
				get_viewport().get_texture().get_image().save_jpg("%s/shot_%02d.jpg" % [OS.get_environment("HIRT_INTRO_STILLS"), _shot_no])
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

# ---------------------------------------------------------------- v0.77.0 yeni sinematik yönetimi
## Her replik konuşanın Blender klibiyle (jest) oynanır; dinleyen başla onaylar ya da tepki verir.
## Metin -> [klip, aynalı]
const GEST: = {
	"Merak etme Hasan Abi. Torunun bana emanet.": ["konus_dert", false],
	"Tamam dede. Cemil Abi başımın üstünde.": ["bas_onay", false],
	"Söz dede. Ocağı da mahalleyi de kimseye bırakmayacağım.": ["konus_soz", false],
	"Artık burası bizim Cemil Abi. Dedemin ocağını çakallara yem etmeyeceğiz.": ["konus_anlat", false],
	"Dedenin emaneti başımın üstünde evlat. Bu kapıdan kimse haraç alamaz.": ["konus_vurgu", false],
	"Çaylar benden abi, Hasan Abi'nin ruhuna!": ["cay_kaldir", false],
	"Ben mahalleyi bir dolaşayım. Siz ocağa göz kulak olun.": ["konus_sakin", false],
	"Sen git evlat. Burası bize emanet.": ["bas_onay", false],
	"Cemil! Hırt Hasan öldü. Bu ocak artık bana haraç verecek: haftalık beş bin.": ["konus_anlat", true],
	"Bu ocak elli yıldır kimseye haraç vermedi Necmi. Bizden de çıkmaz.": ["konus_vurgu", false],
	"Racon değişti Cemil! Hasan Abi toprak oldu, bu mahallenin yeni sahibi benim.": ["konus_kizgin", false],
	"Hasan Abi'nin torunu var. Sen bu ocağın eşiğinden içeri adım atamazsın.": ["konus_tehdit", false],
	"Ödemezseniz bu ocak her gün böyle yanar!": ["konus_tehdit", true],
	"Silah mı çekiyorsun bana? Hasan Abi'nin ocağında?": ["konus_kizgin", false],
	"Hırt Hasan'ın torunu duysun: o ocağı da bu mahalleyi de alacağım. Karşıma çıkan, dedesinin yanına gider!": ["konus_tehdit", false],
	"Cemil Abi! Necati! İyi misiniz?": ["konus_seslen", false],
	"İyiyiz evlat. Camlar gitti ama ocak yerinde.": ["konus_dert", false],
	"Bunun hesabını soracağız Cemil Abi. Çakallara yem olmayacağız.": ["konus_vurgu", false],
}

func _gesture(who: Node3D, text: String, vd: float = 0.0) -> void:
	if who == null or not is_instance_valid(who) or who.get("model") == null:
		return
	var g: Array = GEST.get(IntroVoice.key(text), [])
	if g.is_empty():
		return
	var m: HumanModel = who.model
	if m.clip_playing() and m.clip_name in ["siper_dal", "irkil", "araba_in", "araba_bin", "masa_devir", "kos_dur_bak", "silah_cek", "dede_el", "kalk"]:
		return
	m.play_clip(str(g[0]), bool(g[1]))
	# uzun replikte jest bitince ikinci, sakin bir jestle konuşma sürer (eller ölü gibi inmesin)
	var L: = HumanModel.clip_length(str(g[0]))
	if vd > L + 0.9 and str(g[0]).begins_with("konus"):
		var follow: = "konus_sakin" if str(g[0]) != "konus_sakin" else "konus_anlat"
		get_tree().create_timer(maxf(0.1, L - 0.35)).timeout.connect( func():
			if active and is_instance_valid(m) and _cur_who == who and _voice_playing():
				m.play_clip(follow, randf() < 0.5, 0.9, 0.35))

func _clip(n: Node3D, nm: String, mirror: bool = false, speed: float = 1.0, blend: float = 0.2) -> void:
	if n != null and is_instance_valid(n) and n.get("model") != null:
		(n.model as HumanModel).play_clip(nm, mirror, speed, blend)

## Odak uzaklığı (mm, 24 mm film yüksekliği) -> dikey görüş açısı
func _lens(mm: float) -> void:
	cam.fov = rad_to_deg(2.0 * atan(12.0 / mm))

static func _fd(a: Vector3, b: Vector3) -> Vector3:
	var d: = a - b
	d.y = 0.0
	return d.normalized() if d.length() > 0.001 else Vector3(0, 0, 1)

static func _rt(d: Vector3) -> Vector3:
	return Vector3( - d.z, 0.0, d.x)

static func _e01(x: float) -> float:
	var k: = clampf(x, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)

func _head_of(n: Node3D) -> Vector3:
	if n != null and n.get("model") != null and (n.model as HumanModel)._head != null:
		return (n.model as HumanModel)._head.global_position + Vector3(0, 0.08, 0)
	return n.global_position + Vector3(0, 1.62, 0)

func _face(n: Node3D, at: Vector3) -> void:
	if n != null and n.get("model") != null:
		n.model.rotation.y = bc_dir(n.global_position, at)

# ---- sahne düzeni: gizlenen etiketler ve masalar, devrilen masalar
var _hidden_labels: Array = []
func _hide_labels(center: Vector3, radius: float) -> void:
	for l in main.get_tree().root.find_children("*", "Label3D", true, false):
		var lb: Label3D = l
		if lb.visible and lb.global_position.distance_to(center) < radius and not lb.get_parent() is CharacterBody3D:
			lb.visible = false
			_hidden_labels.append(lb)

var _table_hidden: Array = []
var _table_flip: Array = []      # [masa kaydı, 0..1 devrilme]
func _stage_tables(cover_a: Vector3, cover_b: Vector3) -> void:
	for t in main.world.points.get("cay_masalari", []):
		var p: Vector3 = t["pos"]
		if p.distance_to(cover_a) < 0.6 or p.distance_to(cover_b) < 0.6:
			_table_flip.append(t)
		elif absf(p.z - cover_a.z) < 1.0:
			# devrilen masaların sırasındaki boş masalar kadrajı kalabalıklaştırıyordu: kaldırılır
			(t["node"] as Node3D).visible = false
			_table_hidden.append(t)

## Masayı devir: tabla sokağa (-Z) bakan siper olur, taburelerden biri yana düşer
func _flip_table(t: Dictionary, k: float) -> void:
	var e: = _e01(k)
	var masa: Node3D = t["masa"]
	masa.rotation = Vector3(- PI * 0.5 * e, 0.0, 0.0)
	masa.position = Vector3(0.0, 0.47 * sin(e * PI * 0.5), 0.36 * e)
	var st: Array = t["stools"]
	if st.size() > 0:
		var s0: Node3D = st[0]
		s0.rotation = Vector3(0, 0.4 * e, PI * 0.5 * e)
		s0.position = Vector3(-0.75 - 0.25 * e, 0.225 - 0.045 * e, -0.1 * e)

func _unstage_tables() -> void:
	for t in _table_hidden:
		if is_instance_valid(t["node"]):
			(t["node"] as Node3D).visible = true
	for t in _table_flip:
		if is_instance_valid(t["masa"]):
			(t["masa"] as Node3D).rotation = Vector3.ZERO
			(t["masa"] as Node3D).position = Vector3.ZERO
			var st: Array = t["stools"]
			for i in st.size():
				(st[i] as Node3D).rotation = Vector3.ZERO
				(st[i] as Node3D).position = Vector3(-0.75 if i == 0 else 0.75, 0.225, 0)
	_table_hidden.clear()
	_table_flip.clear()
	for lb in _hidden_labels:
		if is_instance_valid(lb):
			lb.visible = true
	_hidden_labels.clear()

# ---- araba: koltuk noktaları, kapıdan iniş/biniş
func _seat_ground(idx: int) -> Vector3:
	var sp: Dictionary = CarModels.seat_points(str(_car.get("model_id")))
	var p: Vector3 = CarSeats._host(_car).to_global(sp["seats"][idx])
	p.y = _car.global_position.y
	return p

func _car_model_yaw() -> float:
	return _car.rotation.y + PI

## Kapının dışında, inme/binme klibinin başladığı/bittiği nokta (koltuktan 0,9 m dışarı)
func _seat_out(idx: int, mirror: bool) -> Vector3:
	var right: Vector3 = Basis(Vector3.UP, _car_model_yaw()) * Vector3.RIGHT
	return _seat_ground(idx) + right * (-0.9 if mirror else 0.9)

const DOOR_OF: = ["on_sol", "on_sag", "arka_sol", "arka_sag"]

## Arabadan in: kapı açılır, karakter Blender klibiyle (araba_in) iner, kapı kapanır.
func _exit_car(n: Node3D, idx: int, speed: float = 1.0) -> void:
	if _car == null or not is_instance_valid(_car) or n == null:
		return
	var mirror: = idx % 2 == 1
	var door: String = DOOR_OF[idx]
	var m: HumanModel = n.model
	CarSeats.unseat(m)
	n.global_position = _seat_ground(idx)
	n.visible = true
	m.position = Vector3.ZERO
	m.rotation.y = _car_model_yaw()
	m.set_pose("")
	m.play_clip("araba_in", mirror, speed, 0.01)
	var L: = HumanModel.clip_length("araba_in") / speed
	var t: = 0.0
	while t < L:
		await get_tree().process_frame
		if not active or _car == null:
			return
		t += get_process_delta_time()
		CineDoors.set_open(_car, door, _e01((t * speed * 30.0 - 15.0) / 14.0))
	var c: Dictionary = m.clip_commit()
	n.global_position = c["pos"]
	m.rotation.y = c["yaw"]
	t = 0.0
	await get_tree().create_timer(0.35).timeout
	while t < 0.5:
		await get_tree().process_frame
		if not active or _car == null:
			return
		t += get_process_delta_time()
		CineDoors.set_open(_car, door, 1.0 - _e01(t / 0.5))
	CineDoors.set_open(_car, door, 0.0)
	_cine("door_close", -8.0)

## Arabaya bin: kapının önüne yürür/koşar, kapıyı açar, Blender klibiyle (araba_bin) oturur, kapıyı kapatır.
func _enter_car(n: Node3D, idx: int, run: bool, speed: float = 1.0, pose_after: = "") -> void:
	if _car == null or not is_instance_valid(_car) or n == null:
		return
	var mirror: = idx % 2 == 1
	var door: String = DOOR_OF[idx]
	var m: HumanModel = n.model
	var out: = _seat_out(idx, mirror)
	out.y = n.global_position.y
	var a: = n.global_position
	var v: = 4.2 if run else 1.5
	var dur: = maxf(0.3, a.distance_to(out) / v)
	var t: = 0.0
	while t < dur:
		await get_tree().process_frame
		if not active:
			return
		t += get_process_delta_time()
		_move(n, a, out, t, 0.0, dur, v)
	_walk.erase(m)
	var y0: = m.rotation.y
	var y1: = _car_model_yaw()
	t = 0.0
	while t < 0.22:
		await get_tree().process_frame
		t += get_process_delta_time()
		m.rotation.y = lerp_angle(y0, y1, _e01(t / 0.22))
	n.global_position = _seat_ground(idx)
	m.position = Vector3.ZERO
	m.rotation.y = y1
	m.set_pose("")
	m.play_clip("araba_bin", mirror, speed, 0.05)
	var L: = HumanModel.clip_length("araba_bin") / speed
	t = 0.0
	var closed: = false
	while t < L:
		await get_tree().process_frame
		if not active or _car == null:
			return
		t += get_process_delta_time()
		var f: = t * speed * 30.0
		var k: = _e01((f - 2.0) / 11.0) * (1.0 - _e01((f - 57.0) / 11.0))
		CineDoors.set_open(_car, door, k)
		if f > 66.0 and not closed:
			closed = true
			_cine("door_close", -6.0)
	CineDoors.set_open(_car, door, 0.0)
	m.clip_clear()
	CarSeats.seat(_car, m, idx)
	if pose_after != "":
		m.set_pose(pose_after)

func _car_at(p: Vector3, yaw: float) -> void:
	_drive_car(p, yaw)

func _run() -> void :
	_ff = Engine.has_meta("intro_to_raid") or Engine.has_meta("intro_to_reply") or Engine.has_meta("intro_audit")
	HumanModel.load_clips()
	var P: Dictionary = main.world.points

	# ------------------------------------------------------------ oyuncular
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
	var nec: = _necati

	var shr: Dictionary = main.world.shops.get("cay", {})
	var door_r: Vector3 = shr.get("door_out", Vector3(-34.0, 0, 8.2))
	var in_r: Vector3 = shr.get("inside", Vector3(-34.0, 0, 11.7))
	var side: = signf(in_r.z - door_r.z)
	if side == 0.0:
		side = 1.0
	_side = side
	var zf: float = door_r.z + side * 1.3
	var front: = Vector3(door_r.x, 0, zf)
	_front = front
	var curb_z: = 5.8 * side   # kaldırım kenarına park (eskiden şerit ortasında, kaldırıma taşıyordu)
	var lane_z: = 3.4 * side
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
		(g as Node3D).visible = false
	var car_stop: = Vector3(door_r.x - 6.0, 0.02, curb_z)
	_car = main.spawn_car(Vector3(car_stop.x - 55.0, 0.02, lane_z), - PI * 0.5, "civil", Color(0.05, 0.05, 0.06), "Necmi'nin BWM F30'u", "bavyera")
	_car.set_physics_process(false)
	_car.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	CineDoors.attach(_car)
	_car.visible = false

	# ocağın içindeki siper masaları (Cemil ve Necati devirir); aynı sıradaki boş masalar kaldırılır
	var tab_c: = Vector3(door_r.x + 2.6, 0, door_r.z + side * 5.4)
	var tab_n: = Vector3(door_r.x + 5.4, 0, door_r.z + side * 5.4)
	var tabs: Array = main.world.points.get("cay_masalari", [])
	var best_c: = INF
	var best_n: = INF
	for t in tabs:
		var p: Vector3 = t["pos"]
		if p.distance_to(tab_c) < best_c and p.distance_to(Vector3(door_r.x + 2.6, 0, door_r.z + side * 5.4)) < 2.0:
			best_c = p.distance_to(tab_c)
	for t in tabs:
		var p2: Vector3 = t["pos"]
		if absf(p2.z - tab_c.z) < 1.2:
			if absf(p2.x - (door_r.x + 2.6)) < 0.8:
				tab_c = p2
			elif absf(p2.x - (door_r.x + 5.4)) < 0.8:
				tab_n = p2
	_stage_tables(tab_c, tab_n)
	var flip_c: Dictionary = {}
	var flip_n: Dictionary = {}
	for t in _table_flip:
		if (t["pos"] as Vector3).distance_to(tab_c) < 0.1:
			flip_c = t
		else:
			flip_n = t

	_audio_start()
	_lens(35.0)
	if not await _card_show("Dedem Hırt Hasan, bu mahallenin son delikanlısıydı.", 3.2): return

	# ============================================================ 1. HASTANE
	_set_time(15.5)
	_beep_on = true
	_hide_labels(bed, 6.0)
	var ax: = Vector3(0, 0, 1)    # yataktan odaya doğru
	var px: = Vector3(1, 0, 0)    # yatağın sağ yanı (refakatçi koltuğu tarafı)
	var floor_y: float = PlacesBuilder.HOSP_O.y
	var hd: Vector3 = _dede.model._head.global_position if _dede.model._head else bed + Vector3(0, 0.25, -0.75)
	var B: = Vector3(bed.x, floor_y, bed.z)
	var G: = Vector3(bed.x + 0.75, floor_y, hd.z + 0.15)
	var G0: = G
	var Cm: = Vector3(bed.x - 0.95, floor_y, hd.z + 1.25)
	if _cemil != null:
		_place(_cemil, Cm, bc_dir(Cm, hd))
	_player_on(G0, bc_dir(G0, hd))
	var up: = Vector3.UP
	var dede_mirror: = (G - bed).x < 0.0
	var gh: = G + Vector3(0, 1.62, 0)
	var cemh: = Cm + Vector3(0, 1.62, 0)
	_dede.model.bed_head_turn = 0.0
	_fade_to(0.0, 0.9)
	# 1.1 geniş: torun yatağa yaklaşır, dede elini ona uzatır
	_lens(28.0)
	var come: = func(t: float):
		_move(main.player, G0, G, t, 0.5, 2.9, 1.2)
		if t >= 2.9:
			_face(main.player, hd)
		_dede.model.bed_head_turn = lerpf(0.0, 0.45, _e01((t - 0.3) / 1.6))
	_clip(_dede, "dede_el", dede_mirror, 1.0, 0.3)
	if not await _shot(B + ax * 4.6 + px * 2.2 + up * 1.95, B + px * 0.4 + up * 0.85, B + ax * 3.9 + px * 1.9 + up * 1.8, B + px * 0.5 + up * 0.9, 4.2, _timed([
		_at(0.4, _dede, "Dede Hırt Hasan", "Torunum... gel, yaklaş. Vaktim az.")], come)): return
	_face(main.player, hd)
	main.player.global_position = G
	# 1.2 torunun omzunun üstünden dede; Cemil'i tanıtırken başını Cemil'e çevirir
	_lens(45.0)
	var to_cemil: = func(t: float):
		_dede.model.bed_head_turn = lerpf(0.45, -0.5, _e01((t - 1.2) / 1.0))
		if t > 3.6 and _cemil != null and not _cemil.has_meta("intro_nod"):
			_cemil.set_meta("intro_nod", true)
			_clip(_cemil, "bas_onay")
	var dgh: = _fd(gh, hd)
	var ots_g: = gh + dgh * 1.35 + _rt(dgh) * 0.62 + up * 0.22
	if not await _shot(ots_g, hd, ots_g + (hd - ots_g).normalized() * 0.18, hd, 6.0, _timed([
		_at(0.2, _dede, "Dede Hırt Hasan", "Bak oğlum... bu Cemil. Kırk yıldır benim adamım. Bundan sonra senin adamın.")], to_cemil)): return
	if _cemil != null:
		_cemil.remove_meta("intro_nod")
	# 1.3 Cemil (torunun yanından)
	_lens(50.0)
	var dgc: = _fd(gh, cemh)
	var cam_c: = gh + dgc * 0.95 - _rt(dgc) * 0.42 + up * 0.06
	if not await _shot(cam_c, cemh + Vector3(0, -0.05, 0), cam_c + (cemh - cam_c).normalized() * 0.12, cemh, 3.4, _timed([
		_at(0.15, _cemil, "Kara Cemil", "Merak etme Hasan Abi. Torunun bana emanet.")])): return
	# 1.4 torun yakın (Cemil tarafından)
	_lens(55.0)
	var dcg: = _fd(cemh, gh)
	var cam_g: = gh + dcg * 1.3 + _rt(dcg) * 0.28
	if not await _shot(cam_g, gh, cam_g + (gh - cam_g).normalized() * 0.1, gh, 3.0, _timed([
		_at(0.1, main.player, "Ben", "Tamam dede. Cemil Abi başımın üstünde.")])): return
	# 1.5 dede yakın: vasiyet
	_lens(55.0)
	_dede.model.bed_head_turn = 0.45
	var cam_d: = hd + ax * 0.9 + px * 0.22 + up * 0.48
	if not await _shot(cam_d, hd, cam_d + (hd - cam_d).normalized() * 0.2, hd, 6.4, _timed([
		_at(0.2, _dede, "Dede Hırt Hasan", "Ocak artık senin. O ocak bizim namusumuz; esnafı koru, racondan şaşma.")])): return
	# 1.6 yatağın ayak ucundan ikili plan
	_lens(35.0)
	var mid2: = hd.lerp(gh, 0.5) + Vector3(0, -0.15, 0)
	if not await _shot(B + ax * 2.6 + px * 0.25 + up * 1.5, mid2, B + ax * 2.25 + px * 0.3 + up * 1.45, mid2, 4.4, _timed([
		_at(0.2, _dede, "Dede Hırt Hasan", "Çakal Necmi'ye bu mahalleyi bırakma... oğlum.")])): return
	# 1.7 torun söz verir (elini kalbine koyar)
	_lens(45.0)
	var dhg: = _fd(hd, gh)
	var cam_p: = gh + dhg * 1.25 - _rt(dhg) * 0.3 + up * 0.02
	if not await _shot(cam_p, gh, cam_p + (gh - cam_p).normalized() * 0.1, gh, 4.6, _timed([
		_at(0.15, main.player, "Ben", "Söz dede. Ocağı da mahalleyi de kimseye bırakmayacağım.")])): return
	# 1.8 geniş: monitör susar
	_lens(28.0)
	_say_clear()
	_beep_on = false
	var flat: = func(t: float):
		_dede.model.bed_head_turn = lerpf(0.45, 0.1, _e01(t / 2.5))
		if t > 0.6 and not _dede.has_meta("intro_flat"):
			_dede.set_meta("intro_flat", true)
			Sfx.play("monitor", -14.0, 0.98)
	if not await _shot(B + ax * 4.4 + px * 0.7 + up * 1.8, B + up * 1.0, B + ax * 4.7 + px * 0.8 + up * 1.85, B + up * 1.0, 3.0, flat): return
	_dede.remove_meta("intro_flat")
	_player_off()
	_music(-14.0, -40.0)
	await _fade_to(1.0, 0.8)
	if _skip: return
	if not await _card_show("Cenazeden üç gün sonra...\nHIRT ÇAY OCAĞI", 2.8): return

	# ============================================================ 2. SABAH — OCAK
	_clear_stage(front, 75.0)
	_set_time(9.6)
	var F: = front
	var S: = side
	var Pm: = Vector3(F.x + 0.7, 0, door_r.z + S * 4.0)        # oyuncu
	var C2: = Vector3(F.x - 0.25, 0, door_r.z + S * 4.75)      # Cemil
	var Np: = Vector3(F.x - 1.4, 0, door_r.z + S * 6.4)        # Necati (arkada, tepsiyle)
	_player_on(Pm, bc_dir(Pm, C2))
	if _cemil != null:
		_place(_cemil, C2, bc_dir(C2, Pm))
	if nec != null:
		_place(nec, Np, bc_dir(Np, Pm.lerp(C2, 0.5)))
	var sign_at: = door_r + Vector3(0, 3.4, - S * 0.6)
	_fade_to(0.0, 0.8)
	_cine("shop_bell", -10.0)
	get_tree().create_timer(1.8).timeout.connect( func(): if active: _cine("tea_clink", -9.0))
	# 2.1 açılış: tabeladan kapıya vinç inişi
	_lens(24.0)
	if not await _shot(door_r + Vector3(6.8, 4.6, - S * 7.5), sign_at, door_r + Vector3(4.6, 1.9, - S * 6.0), door_r + Vector3(0, 1.4, S * 0.4), 4.0, _timed([
		_at(0.3, null, "", "Cemil Abi kırk yıl dedemin yanında çay taşımış, onun adamıymış.")])): return
	# 2.2 içeride: Cemil anahtarı uzatır, oyuncu alır
	_lens(35.0)
	var two: = Pm.lerp(C2, 0.5) + Vector3(0, 1.45, 0)
	var keys: = func(t: float):
		if t > 0.5 and not _cemil.has_meta("intro_key"):
			_cemil.set_meta("intro_key", true)
			_clip(_cemil, "anahtar_ver")
		if t > 1.25 and not main.player.has_meta("intro_key"):
			main.player.set_meta("intro_key", true)
			_clip(main.player, "anahtar_al")
	var side_cam: = two + Vector3(2.7, 0.05, S * 0.35)
	if not await _shot(side_cam, two, side_cam + Vector3(-0.35, 0, 0), two, 5.6, _timed([
		_at(0.2, null, "", "Ocağın anahtarını bana uzattı. Artık ocak benim, Cemil Abi de benim adamım.")], keys)): return
	_cemil.remove_meta("intro_key")
	main.player.remove_meta("intro_key")
	# 2.3 Cemil'in omzunun üstünden oyuncu
	_lens(42.0)
	var ph: = Pm + Vector3(0, 1.6, 0)
	var ch2: = C2 + Vector3(0, 1.65, 0)
	var dpc: = (ph - ch2)
	dpc.y = 0
	dpc = dpc.normalized()
	var perp2: = Vector3( - dpc.z, 0, dpc.x)
	var ots_c: = ch2 - dpc * 0.9 + perp2 * 0.42 + Vector3(0, 0.08, 0)
	if not await _shot(ots_c, ph, ots_c + dpc * 0.12, ph, 4.8, _timed([
		_at(0.15, main.player, "Ben", "Artık burası bizim Cemil Abi. Dedemin ocağını çakallara yem etmeyeceğiz.")])): return
	# 2.4 ters açı: oyuncunun omzunun üstünden Cemil
	var ots_p: = ph + dpc * 0.9 - perp2 * 0.42 + Vector3(0, 0.08, 0)
	if not await _shot(ots_p, ch2, ots_p - dpc * 0.12, ch2, 5.0, _timed([
		_at(0.15, _cemil, "Kara Cemil", "Dedenin emaneti başımın üstünde evlat. Bu kapıdan kimse haraç alamaz.")])): return
	# 2.5 Necati bardağını kaldırır
	_lens(45.0)
	var nh: = Np + Vector3(0, 1.5, 0)
	if not await _shot(nh + Vector3(1.6, 0.05, - S * 1.5), nh, nh + Vector3(1.4, 0.05, - S * 1.3), nh, 3.4, _timed([
		_at(0.1, nec, "Çaycı Necati", "Çaylar benden abi, Hasan Abi'nin ruhuna!")])): return
	# 2.6 oyuncu çıkar: içeriden kapıya doğru
	_lens(32.0)
	var p_door: = Vector3(F.x, 0, door_r.z + S * 0.4)
	var p_out: = Vector3(F.x - 1.5, 0, door_r.z - S * 1.6)
	var leave_me: = func(t: float):
		if t < 5.6:
			return
		if t < 8.2:
			_move(main.player, Pm, p_door, t, 5.6, 8.2, 1.5)
		else:
			_move(main.player, p_door, p_out, t, 8.2, 10.0, 1.5)
		if _cemil != null:
			_cemil.model.rotation.y = lerp_angle(_cemil.model.rotation.y, bc_dir(_cemil.global_position, main.player.global_position), 0.08)
	var back: = Vector3(F.x + 0.4, 1.7, door_r.z + S * 9.0)
	if not await _shot(back, Pm.lerp(C2, 0.5) + Vector3(0, 1.3, 0), back + Vector3(-0.2, 0, - S * 0.6), door_r + Vector3(0, 1.3, 0), 10.0, _timed([
		_at(0.2, main.player, "Ben", "Ben mahalleyi bir dolaşayım. Siz ocağa göz kulak olun."),
		_at(4.0, _cemil, "Kara Cemil", "Sen git evlat. Burası bize emanet.")], leave_me, false)): return
	_say_clear()
	_player_off()
	await _fade_to(1.0, 0.6)
	if _skip: return
	if not await _card_show("Aynı gün öğleden sonra\nHIRT ÇAY OCAĞI", 2.4): return

	# ============================================================ 3. NECMİ GELİR
	_ff = Engine.has_meta("intro_to_pov") or Engine.has_meta("intro_audit")
	_set_time(15.2)
	_car.visible = true
	# Necmi direksiyonda tespih çeker; adamlar ön ve arka sağ koltukta
	_boss.visible = true
	_boss.model.set_weapon("")
	CarSeats.seat(_car, _boss.model, 0)
	_boss.model.set_pose("drive_tesbih")
	for k in men.size():
		var gm: GangMember = men[k]
		gm.visible = true
		gm.model.set_weapon("")
		CarSeats.seat(_car, gm.model, 1 if k == 0 else 3)
	var Cd: = Vector3(F.x - 0.1, 0, door_r.z + S * 0.5)        # Cemil kapı eşiğinde
	var Nd: = Vector3(F.x + 1.05, 0, door_r.z + S * 0.9)       # Necati arkasında
	var Nn: = Vector3(F.x - 0.3, 0, door_r.z - S * 1.05)       # Necmi kaldırımda, Cemil'in karşısında
	var M0: = Vector3(F.x - 2.1, 0, door_r.z - S * 1.75)
	var M1: = Vector3(F.x + 1.6, 0, door_r.z - S * 1.85)
	if _cemil != null:
		_place(_cemil, Cd, bc_dir(Cd, Nn))
	if nec != null:
		_place(nec, Nd, bc_dir(Nd, Nn))
	# varış: şeritten kaldırım kenarına süzülüp durur
	var arrive_x0: = car_stop.x - 55.0
	var arrive: = func(t: float):
		var k: = clampf(t / 6.4, 0.0, 1.0)
		var e: = 1.0 - pow(1.0 - k, 2.6)
		var x: = lerpf(arrive_x0, car_stop.x, e)
		var u: = clampf((x - (car_stop.x - 14.0)) / 14.0, 0.0, 1.0)
		var z: = lerpf(lane_z, curb_z, _e01(u))
		var dz: = (curb_z - lane_z) * 6.0 * u * (1.0 - u) / 14.0
		_car_at(Vector3(x, 0.02, z), - PI * 0.5 - atan(dz))
	_fade_to(0.0, 0.6)
	_cine("rumble", -12.0, 0.9)
	_lens(35.0)
	var c31: = Vector3(F.x + 9.0, 1.05, door_r.z - S * 0.9)
	if not await _shot(c31, Vector3(car_stop.x - 30.0, 0.9, lane_z), c31 + Vector3(-0.4, 0.05, 0), car_stop + Vector3(0, 0.9, 0), 6.6, arrive): return
	_car_at(car_stop, - PI * 0.5)
	# 3.2 iniş: sürücü kapısı (sokak tarafı) açılır, Necmi iner; adamlar kaldırım tarafından iner
	_lens(30.0)
	var c32: = car_stop + Vector3(-4.6, 1.4, - S * 3.4)
	var exits: = func(t: float):
		if t >= 0.2 and not _boss.has_meta("intro_out"):
			_boss.set_meta("intro_out", true)
			_boss.model.set_pose("")
			_exit_car(_boss, 0)
		for k in men.size():
			var gm2: GangMember = men[k]
			if t >= 0.5 + k * 0.35 and not gm2.has_meta("intro_out"):
				gm2.set_meta("intro_out", true)
				_exit_car(gm2, 1 if k == 0 else 3)
	if not await _shot(c32, car_stop + Vector3(0.3, 1.0, - S * 1.2), c32 + Vector3(0.6, 0.0, S * 0.2), car_stop + Vector3(0.6, 1.2, - S * 1.4), 4.4, exits): return
	_boss.remove_meta("intro_out")
	for g in men:
		g.remove_meta("intro_out")
	# 3.3 ocağa yürürler; Cemil ve Necati kapıya çıkar (içeriden, Cemil'in arkasından)
	_lens(32.0)
	var b0: = _boss.global_position
	var m0a: Vector3 = men[0].global_position
	var m1a: Vector3 = men[1].global_position
	var b_mid: = Vector3(car_stop.x + 2.9, 0, car_stop.z - S * 1.4)
	var walk_up: = func(t: float):
		if t < 2.2:
			_move(_boss, b0, b_mid, t, 0.0, 2.2, 1.6)
		else:
			_move(_boss, b_mid, Nn, t, 2.2, 5.0, 1.5)
		_move(men[0], m0a, M0, t, 0.6, 4.6, 1.5)
		_move(men[1], m1a, M1, t, 0.9, 5.2, 1.6)
		if t >= 5.0:
			_face(_boss, Cd)
		if t >= 4.6:
			_face(men[0], Cd)
		if t >= 5.2:
			_face(men[1], Cd)
	var c33: = Cd + Vector3(2.1, 1.6, S * 0.9)
	if not await _shot(c33, Nn + Vector3(-1.0, 1.2, - S * 1.0), c33 + Vector3(-0.1, 0, - S * 0.25), Nn + Vector3(0, 1.45, 0), 5.6, walk_up): return
	_face(_boss, Cd)
	_place(_boss, Nn, bc_dir(Nn, Cd))
	_place(men[0], M0, bc_dir(M0, Cd))
	_place(men[1], M1, bc_dir(M1, Cd))
	# 3.4 – 3.9 yüzleşme: omuz üstü çekimler (180° kuralı: Cemil hep sağda, Necmi solda)
	var nh2: = _head_of(_boss)
	var chd: = _head_of(_cemil)
	var dcn: = (nh2 - chd)
	dcn.y = 0
	dcn = dcn.normalized()
	var pr: = Vector3( - dcn.z, 0, dcn.x)
	_lens(42.0)
	var o34: = chd - dcn * 0.95 + pr * 0.45 + Vector3(0, 0.08, 0)
	if not await _shot(o34, nh2, o34 + dcn * 0.14, nh2, 6.2, _timed([
		_at(0.2, _boss, "Çakal Necmi", "Cemil! Hırt Hasan öldü. Bu ocak artık bana haraç verecek: haftalık beş bin.")])): return
	var o35: = nh2 + dcn * 0.95 + pr * 0.45 + Vector3(0, 0.08, 0)
	if not await _shot(o35, chd, o35 - dcn * 0.14, chd, 5.0, _timed([
		_at(0.15, _cemil, "Kara Cemil", "Bu ocak elli yıldır kimseye haraç vermedi Necmi. Bizden de çıkmaz.")])): return
	# 3.6 profil ikili
	_lens(35.0)
	var mid3: = nh2.lerp(chd, 0.5) + Vector3(0, -0.1, 0)
	var prof: = mid3 + pr * 3.4 + Vector3(0, -0.05, 0)
	if not await _shot(prof, mid3, prof - pr * 0.35, mid3, 5.4, _timed([
		_at(0.15, _boss, "Çakal Necmi", "Racon değişti Cemil! Hasan Abi toprak oldu, bu mahallenin yeni sahibi benim.")])): return
	# 3.7 Cemil yakın
	_lens(55.0)
	var o37: = chd + dcn * 1.05 + pr * 0.42
	if not await _shot(o37, chd, o37 - dcn * 0.12, chd, 5.0, _timed([
		_at(0.15, _cemil, "Kara Cemil", "Hasan Abi'nin torunu var. Sen bu ocağın eşiğinden içeri adım atamazsın.")])): return
	# 3.8 Necmi yakın; arkasında adamları silah çeker
	var draw: = func(t: float):
		for k in men.size():
			var gm3: GangMember = men[k]
			if t >= 1.4 + k * 0.25 and not gm3.has_meta("intro_draw"):
				gm3.set_meta("intro_draw", true)
				_clip(gm3, "silah_cek", false, 1.0, 0.1)
				get_tree().create_timer(0.36).timeout.connect( func():
					if active:
						gm3.model.set_weapon("tabanca"))
				get_tree().create_timer(0.95).timeout.connect( func():
					if active:
						gm3.model.set_pose("aim", 60.0))
	var o38: = nh2 - dcn * 1.45 + pr * 0.5
	if not await _shot(o38, nh2, o38 + dcn * 0.12, nh2, 3.4, _timed([
		_at(0.1, _boss, "Çakal Necmi", "Ödemezseniz bu ocak her gün böyle yanar!")], draw)): return
	for g in men:
		g.remove_meta("intro_draw")
		g.model.set_weapon("tabanca")
		g.model.set_pose("aim", 60.0)
		g.model.rotation.y = bc_dir(g.global_position, Cd)
	# 3.9 Cemil'in tepkisi, Necmi "Sıkın!"
	_lens(50.0)
	var sikin: = func(t: float):
		if t >= 3.9 and _boss.model.pose != "point":
			_boss.model.set_pose("point", 3.0)
	if not await _shot(o37 + pr * 0.1, chd, o37 + pr * 0.1 - dcn * 0.1, chd, 4.6, _timed([
		_at(0.1, _cemil, "Kara Cemil", "Silah mı çekiyorsun bana? Hasan Abi'nin ocağında?"),
		_at(3.8, _boss, "Çakal Necmi", "Sıkın!")], sikin)): return

	# ============================================================ 4. ÇATIŞMA
	var CC: = Vector3(tab_c.x - 0.25, 0, tab_c.z + S * 0.78)    # Cemil devrilmiş masanın arkasında
	var NC: = Vector3(tab_n.x - 0.15, 0, tab_n.z + S * 0.78)
	var Ca: = Vector3(tab_c.x - 0.9, 0, tab_c.z - S * 0.75)     # masaya varış (önünden)
	var Na: = Vector3(tab_n.x + 0.6, 0, tab_n.z - S * 0.7)
	var dview: = door_r + Vector3(0, 1.2, - S * 2.0)
	if _cemil != null:
		_cemil.model.set_weapon("tabanca")
	if nec != null:
		nec.model.set_weapon("tabanca")
	var fire_n: = [0]
	var gnext: = [0.35, 0.6]
	var gburst: = [3, 2]
	var gang_fire: = func(t: float, t_end: float):
		if t < 0.3 or t > t_end:
			return
		for gi in men.size():
			if t < float(gnext[gi]):
				continue
			var g4: GangMember = men[gi]
			fire_n[0] += 1
			gburst[gi] = int(gburst[gi]) - 1
			if int(gburst[gi]) <= 0:
				gburst[gi] = randi_range(2, 4)
				gnext[gi] = t + randf_range(0.7, 1.4)
			else:
				gnext[gi] = t + randf_range(0.12, 0.22)
			var mz: Vector3 = g4.global_position + Vector3(0, 1.42, 0) + Vector3(0, 0, S * 0.55)
			var aim: Vector3
			if fire_n[0] % 3 == 0:
				aim = (tab_c if gi == 0 else tab_n) + Vector3(randf_range(-0.4, 0.4), randf_range(0.5, 0.9), 0)
			else:
				aim = Vector3(F.x + randf_range(-4.5, 4.5), randf_range(1.0, 2.8), door_r.z + S * randf_range(0.3, 9.0))
			_shoot_from(mz, aim, -6.0, g4)
			if fire_n[0] % 3 == 1:
				_cine_glass(-5.0)
			elif fire_n[0] % 3 == 2:
				_cine(["wood_0", "wood_1", "plate_0", "metal_0"][randi() % 4], -8.0, randf_range(0.9, 1.15))
	# 4.1 içeriden geniş: Cemil ve Necati masalara koşar, devirir, siper alır
	_music(-40.0, -6.0)
	_lens(26.0)
	var run_in: = func(t: float):
		if t < 1.25:
			_move(_cemil, Cd, Ca, t, 0.15, 1.25, 4.5)
		elif t < 1.75:
			if not _cemil.has_meta("intro_flip"):
				_cemil.set_meta("intro_flip", true)
				_face(_cemil, tab_c)
				_clip(_cemil, "masa_devir", false, 1.2, 0.08)
			if flip_c.size() > 0:
				_flip_table(flip_c, (t - 1.32) / 0.32)
		else:
			if flip_c.size() > 0:
				_flip_table(flip_c, 1.0)
			_move(_cemil, Ca, CC, t, 1.75, 2.3, 3.0)
			if not _cemil.has_meta("intro_dive"):
				_cemil.set_meta("intro_dive", true)
				_clip(_cemil, "siper_dal", false, 1.3, 0.1)
			if t > 2.3:
				_face(_cemil, dview)
		if nec != null:
			if t < 1.35:
				_move(nec, Nd, Na, t, 0.25, 1.35, 4.5)
			elif t < 1.85:
				if not nec.has_meta("intro_flip"):
					nec.set_meta("intro_flip", true)
					_face(nec, tab_n)
					_clip(nec, "masa_devir", true, 1.2, 0.08)
				if flip_n.size() > 0:
					_flip_table(flip_n, (t - 1.42) / 0.32)
			else:
				if flip_n.size() > 0:
					_flip_table(flip_n, 1.0)
				_move(nec, Na, NC, t, 1.85, 2.4, 3.0)
				if not nec.has_meta("intro_dive"):
					nec.set_meta("intro_dive", true)
					_clip(nec, "siper_dal", true, 1.3, 0.1)
				if t > 2.4:
					_face(nec, dview)
		gang_fire.call(t, 99.0)
	var w41: = Vector3(F.x + 4.6, 1.55, door_r.z + S * 11.2)
	if not await _shot(w41, door_r + Vector3(0.6, 1.1, S * 2.0), w41 + Vector3(-0.4, -0.1, - S * 0.6), Vector3(tab_c.x + 1.0, 0.9, tab_c.z), 4.4, _timed([
		_at(0.15, _cemil, "Kara Cemil", "Necati, masanın arkasına!")], run_in, false)): return
	for n2 in [_cemil, nec]:
		if n2 != null:
			n2.remove_meta("intro_flip")
			n2.remove_meta("intro_dive")
	if flip_c.size() > 0:
		_flip_table(flip_c, 1.0)
	if flip_n.size() > 0:
		_flip_table(flip_n, 1.0)
	_place(_cemil, CC, bc_dir(CC, dview))
	_clip(_cemil, "siper_dal", false, 50.0, 0.01)
	if nec != null:
		_place(nec, NC, bc_dir(NC, dview))
		_clip(nec, "siper_dal", true, 50.0, 0.01)
	# 4.2 masaların arkasından alçak açı: camlar kırılır
	_lens(32.0)
	var in_fire: = func(t: float):
		gang_fire.call(t, 99.0)
	var lowc: = Vector3(tab_n.x + 2.4, 0.85, tab_n.z + S * 2.0)
	if not await _shot(lowc, tab_c.lerp(tab_n, 0.4) + Vector3(0, 0.75, 0), lowc + Vector3(0.2, 0.0, S * 0.3), tab_c.lerp(tab_n, 0.45) + Vector3(0, 0.8, 0), 3.2, _timed([
		_at(0.2, nec, "Çaycı Necati", "Abi, bunlar delirmiş!")], in_fire, false)): return
	# 4.3 karşılık: Cemil siperden kalkıp ateş eder, Necati de
	var back_n: = [0]
	var rnext: = [0.0]
	var return_fire: = func(t: float, t0: float, t1: float):
		var up_c: = t > t0 and t < t1
		var up_n: = t > t0 + 0.4 and t < t1 - 0.2
		for pair in [[_cemil, up_c], [nec, up_n]]:
			var nn: NPC = pair[0]
			if nn == null:
				continue
			if pair[1]:
				if nn.model.clip_playing():
					nn.model.stop_clip(0.2)
				_cover(nn, false, dview)
			else:
				_cover(nn, true, dview)
		if up_c and t >= float(rnext[0]):
			rnext[0] = t + (randf_range(0.18, 0.28) if back_n[0] % 3 != 2 else randf_range(0.5, 0.8))
			back_n[0] += 1
			var sh: NPC = _cemil if back_n[0] % 2 == 0 or nec == null or not up_n else nec
			var mz2: Vector3 = sh.global_position + Vector3(0, 1.4, 0) + (dview - sh.global_position).normalized() * 0.45
			var aim2: Vector3 = (men[back_n[0] % men.size()] as Node3D).global_position + Vector3(randf_range(-1.2, 1.2), randf_range(0.6, 1.8), randf_range(-1.0, 0.4))
			_shoot_from(mz2, aim2, -4.0, sh)
	var fight: = func(t: float):
		gang_fire.call(t, 99.0)
		return_fire.call(t, 4.0, 99.0)
	_lens(35.0)
	var c43: = Vector3(tab_c.x - 2.6, 1.05, tab_c.z + S * 2.2)
	if not await _shot(c43, tab_c.lerp(tab_n, 0.5) + Vector3(0, 0.9, - S * 0.2), c43 + Vector3(0.3, 0.05, S * 0.2), tab_c.lerp(tab_n, 0.5) + Vector3(0, 1.0, - S * 0.4), 6.2, _timed([
		_at(0.2, _cemil, "Kara Cemil", "Hasan Abi'nin ocağına kurşun sıkılmaz! Ver ateşi Necati!")], fight, false)): return
	# 4.4 dışarıdan: adamlar geri çekilir, kaldırım tarafından arabaya biner; Necmi sürücü kapısına koşar
	_lens(30.0)
	var b_door: = _seat_out(0, false)
	var flee: = func(t: float):
		return_fire.call(t, -1.0, 2.6)
		if t < 1.2:
			gang_fire.call(t, 1.2)
		for k in men.size():
			var gm4: GangMember = men[k]
			if t >= 1.0 + k * 0.3 and not gm4.has_meta("intro_flee"):
				gm4.set_meta("intro_flee", true)
				gm4.model.set_pose("")
				gm4.model.set_weapon("")
				_enter_car(gm4, 1 if k == 0 else 3, true, 1.45, "ride")
		if t >= 0.8 and not _boss.has_meta("intro_flee"):
			_boss.set_meta("intro_flee", true)
		if _boss.has_meta("intro_flee") and t < 2.4:
			_move(_boss, Nn, b_mid, t, 0.8, 2.4, 4.0)
		elif _boss.has_meta("intro_flee") and t < 3.4:
			_move(_boss, b_mid, b_door, t, 2.4, 3.4, 4.0)
		if t >= 3.4:
			_face(_boss, front)
	var c44: = Vector3(F.x + 2.2, 1.35, door_r.z - S * 8.4)
	if not await _shot(c44, Nn + Vector3(-1.0, 1.1, 0), c44 + Vector3(-0.8, 0.0, S * 0.2), car_stop + Vector3(1.5, 1.0, 0), 4.8, _timed([
		_at(0.3, _boss, "Çakal Necmi", "Çekilin! Binin arabaya!")], flee, false)): return
	for g in men:
		g.remove_meta("intro_flee")
	_boss.remove_meta("intro_flee")
	_cover(_cemil, true, dview)
	_cover(nec, true, dview)
	_music(-40.0, -16.0)
	# 4.5 Necmi sürücü kapısında tehdit eder (arabanın üstünden ocağı gösterir), sonra biner
	_place(_boss, b_door, bc_dir(b_door, front))
	_boss.model.set_weapon("tabanca")
	var bh3: = _head_of(_boss)
	_lens(45.0)
	var c45: = Vector3(b_door.x + 1.6, 1.95, curb_z + S * 2.3)
	if not await _shot(c45, bh3, c45 + (bh3 - c45).normalized() * 0.35, bh3 + Vector3(0, 0.02, 0), 6.6, _timed([
		_at(0.15, _boss, "Çakal Necmi", "Hırt Hasan'ın torunu duysun: o ocağı da bu mahalleyi de alacağım. Karşıma çıkan, dedesinin yanına gider!")])): return
	_say_clear()
	# 4.6 biner ve uzaklaşır
	_music(-11.0, -40.0)
	_boss.model.set_weapon("")
	var board_done: = [false]
	var board_cb: = func(t: float):
		if not board_done[0]:
			board_done[0] = true
			_enter_car(_boss, 0, false, 1.15, "drive_tesbih")
	var c46: = car_stop + Vector3(4.2, 1.3, - S * 4.8)
	if not await _shot(c46, car_stop + Vector3(0.0, 1.0, - S * 0.8), c46 + Vector3(-0.5, 0.05, S * 0.2), car_stop + Vector3(0.3, 1.0, - S * 0.6), 3.4, board_cb): return
	while _boss != null and not CarSeats.is_seated(_boss.model):
		await get_tree().process_frame
		if not active or _skip:
			return
	var leave: = func(t: float):
		var sd: float = 0.5 * 4.5 * t * t if t < 2.4 else 0.5 * 4.5 * 2.4 * 2.4 + 10.8 * (t - 2.4)
		var x: = car_stop.x + sd
		var u: = clampf(sd / 12.0, 0.0, 1.0)
		var z: = lerpf(curb_z, lane_z, _e01(u))
		var dz: = (lane_z - curb_z) * 6.0 * u * (1.0 - u) / 12.0
		_car_at(Vector3(x, 0.02, z), - PI * 0.5 - atan(dz))
	_lens(28.0)
	var cw: = Vector3(F.x + 0.6, 1.6, door_r.z + S * 1.2)
	if not await _shot(cw, car_stop + Vector3(0, 0.9, 0), cw + Vector3(0.4, 0.0, 0), Vector3(F.x + 14.0, 0.9, lane_z), 5.4, leave): return
	if _car != null and is_instance_valid(_car):
		CarSeats.release_all(_car)
		_boss.visible = false
		for g in _spawned:
			if is_instance_valid(g):
				(g as Node3D).visible = false
		CineDoors.detach(_car)
		main.remove_car(_car)
		_car = null

	# ============================================================ 5. SONRASI
	_music(-40.0, -14.0)
	var r0: = Vector3(F.x - 16.0, 0, door_r.z - S * 0.8)
	var r1: = Vector3(F.x - 0.9, 0, door_r.z - S * 0.7)
	_player_on(r0, bc_dir(r0, r1))
	var run_back: = func(t: float):
		_move(main.player, r0, r1, t, 0.3, 4.0, 5.2)
		if t >= 4.0 and not main.player.has_meta("intro_stop"):
			main.player.set_meta("intro_stop", true)
			_face(main.player, door_r + Vector3(0.6, 0, S * 3.0))
			_clip(main.player, "kos_dur_bak", false, 1.0, 0.08)
	_lens(30.0)
	var c51: = Vector3(F.x + 5.0, 1.5, door_r.z - S * 1.7)
	if not await _shot(c51, r0 + Vector3(4.0, 1.3, 0), c51 + Vector3(-0.3, 0, - S * 0.2), r1 + Vector3(0, 1.45, 0), 6.6, _timed([
		_at(4.5, main.player, "Ben", "Cemil Abi! Necati! İyi misiniz?")], run_back, false)): return
	main.player.remove_meta("intro_stop")
	# 5.2 içeride: siperden kalkarlar
	var Pi: = Vector3(F.x + 0.9, 0, door_r.z + S * 3.4)
	var Ci: = Vector3(tab_c.x - 1.0, 0, tab_c.z - S * 0.5)
	_player_on(Pi, bc_dir(Pi, Ci))
	if _cemil != null:
		_cemil.model.set_weapon("")
		_cover(_cemil, true, dview)
		_cemil.model.crouch = false
		_cemil.model.cover_crouch = false
		_place(_cemil, CC, bc_dir(CC, Pi))
		_clip(_cemil, "kalk", false, 1.0, 0.01)
	if nec != null:
		nec.model.set_weapon("")
		nec.model.crouch = false
		nec.model.cover_crouch = false
		_place(nec, NC, bc_dir(NC, Pi))
		_clip(nec, "kalk", true, 0.9, 0.01)
	var stand_up: = func(t: float):
		if t >= 1.2 and t < 3.0 and _cemil != null:
			_move(_cemil, CC, Ci, t, 1.2, 3.0, 1.3)
		if t >= 3.0:
			_face(_cemil, Pi)
	_lens(35.0)
	var ci_h: = Ci + Vector3(0, 1.55, 0)
	var m52: = Pi.lerp(Ci, 0.5) + Vector3(0, 1.4, 0)
	var c52: = m52 + Vector3(-2.4, 0.15, S * 1.6)
	if not await _shot(c52, m52, c52 + Vector3(0.25, 0, - S * 0.2), m52, 5.6, _timed([
		_at(1.0, _cemil, "Kara Cemil", "İyiyiz evlat. Camlar gitti ama ocak yerinde.")], stand_up)): return
	_place(_cemil, Ci, bc_dir(Ci, Pi))
	# 5.3 oyuncu (Cemil'in omzunun üstünden); Cemil omzuna dokunur
	_lens(45.0)
	var ph5: = Pi + Vector3(0, 1.6, 0)
	var dcp: = ph5 - ci_h
	dcp.y = 0
	dcp = dcp.normalized()
	var pr5: = Vector3( - dcp.z, 0, dcp.x)
	var o53: = ci_h - dcp * 1.0 + pr5 * 0.58 + Vector3(0, 0.1, 0)
	var pat: = func(t: float):
		if t >= 4.2 and not _cemil.has_meta("intro_pat"):
			_cemil.set_meta("intro_pat", true)
			var near: = Pi - dcp * 0.62
			_cemil.global_position = Vector3(near.x, Ci.y, near.z)
			_face(_cemil, Pi)
			_clip(_cemil, "omuz_pat")
	if not await _shot(o53, ph5, o53 + dcp * 0.12, ph5, 6.2, _timed([
		_at(0.2, main.player, "Ben", "Bunun hesabını soracağız Cemil Abi. Çakallara yem olmayacağız.")], pat)): return
	_cemil.remove_meta("intro_pat")
	_say_clear()
	_player_off()
	await _fade_to(1.0, 0.7)
	if _skip: return
	if not await _card_show("Dedemin ocağı bana emanet.\nSavaş başladı.", 3.0): return
	_title.text = "HIRT\nMahallenin Hâkimi"
	var n: = _secs(2.8)
	for i in n:
		if _skip:
			break
		_title.modulate.a = minf(1.0, minf(float(i) / 24.0, float(n - i) / 24.0))
		await get_tree().process_frame
	_title.modulate.a = 0.0


func _finish() -> void :
	_unstage_tables()
	for who in [_cemil, _necati, main.player, _boss]:
		if who != null and is_instance_valid(who) and who.get("model") != null:
			(who.model as HumanModel).clip_clear()
	if _car != null and is_instance_valid(_car):
		CineDoors.detach(_car)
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
