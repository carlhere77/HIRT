class_name NotebookIntro
extends Node
## v0.95.0: Açılış — defter sayfalarına çizilmiş karikatürler, sayfa çevirme geçişiyle.
## Eski 3D açılış sinematiği (StoryIntro) yerine oynar. Repliklerin kayıtlı sesleri (IntroVoice) aynen kullanılır.
## E / Boşluk: sonraki sayfa — Esc: tamamını geç.

const DIR: = "res://assets/defter/"
const NAMES: = {"dede": "Dede Hırt Hasan", "cemil": "Kara Cemil", "ben": "Ben", "necmi": "Çakal Necmi", "necati": "Çaycı Necati", "": ""}

## Her sayfa: [resim, [[kim, replik], ...], ek ses]
const PAGES: = [
	["sayfa_1", [["", "Dedem Hırt Hasan, bu mahallenin son delikanlısıydı."],
		["dede", "Torunum... gel, yaklaş. Vaktim az."],
		["dede", "Ocak artık senin. O ocak bizim namusumuz; esnafı koru, racondan şaşma."],
		["dede", "Çakal Necmi'ye bu mahalleyi bırakma... oğlum."],
		["ben", "Söz dede. Ocağı da mahalleyi de kimseye bırakmayacağım."]], ""],
	["sayfa_2", [["dede", "Bak oğlum... bu Cemil. Kırk yıldır benim adamım. Bundan sonra senin adamın."],
		["cemil", "Merak etme Hasan Abi. Torunun bana emanet."],
		["ben", "Tamam dede. Cemil Abi başımın üstünde."]], ""],
	["sayfa_3", [["", "Cemil Abi kırk yıl dedemin yanında çay taşımış, onun adamıymış."],
		["", "Ocağın anahtarını bana uzattı. Artık ocak benim, Cemil Abi de benim adamım."],
		["cemil", "Dedenin emaneti başımın üstünde evlat. Bu kapıdan kimse haraç alamaz."]], "shop_bell"],
	["sayfa_4", [["ben", "Ben mahalleyi bir dolaşayım. Siz ocağa göz kulak olun."]], ""],
	["sayfa_5", [["necmi", "Cemil! Hırt Hasan öldü. Bu ocak artık bana haraç verecek: haftalık beş bin."],
		["necmi", "Racon değişti Cemil! Hasan Abi toprak oldu, bu mahallenin yeni sahibi benim."]], ""],
	["sayfa_6", [["necmi", "Ödemezseniz bu ocak her gün böyle yanar!"],
		["cemil", "Necati, masanın arkasına!"],
		["necati", "Abi, bunlar delirmiş!"]], "shots"],
	["sayfa_7", [["necmi", "Hırt Hasan'ın torunu duysun: o ocağı da bu mahalleyi de alacağım. Karşıma çıkan, dedesinin yanına gider!"]], ""],
	["sayfa_8", [], "steps"],
	["sayfa_9", [["cemil", "İyiyiz evlat. Camlar gitti ama ocak yerinde."],
		["", "Dedemin ocağı bana emanet. Savaş başladı."]], ""],
]

var main: Node
var active: = false
var _on_done: Callable
var _layer: CanvasLayer
var _desk: ColorRect
var _page: TextureRect
var _under: TextureRect
var _shade: ColorRect
var _speaker: Label
var _line: Label
var _title: Label
var _hint: Label
var _fade: ColorRect
var _mus: AudioStreamPlayer
var _vp: AudioStreamPlayer
var _fx: AudioStreamPlayer
var _flip: AudioStreamWAV
var _next: = false
var _skip: = false
var _tex: Array = []
var _kb: Tween
var _marker_was: = false


func setup(m: Node) -> void :
	main = m
	process_mode = Node.PROCESS_MODE_ALWAYS


func _build_ui() -> void :
	_layer = CanvasLayer.new()
	_layer.layer = 46
	add_child(_layer)
	var full: = Control.new()
	full.set_anchors_preset(Control.PRESET_FULL_RECT)
	full.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(full)
	_desk = ColorRect.new()
	_desk.color = Color(0.2, 0.13, 0.08)
	_desk.set_anchors_preset(Control.PRESET_FULL_RECT)
	full.add_child(_desk)
	var shadow: = ColorRect.new()
	shadow.color = Color(0, 0, 0, 0.45)
	shadow.anchor_left = 0.045
	shadow.anchor_right = 0.965
	shadow.anchor_top = 0.045
	shadow.anchor_bottom = 0.975
	full.add_child(shadow)
	var frame: = Control.new()
	frame.anchor_left = 0.03
	frame.anchor_right = 0.95
	frame.anchor_top = 0.03
	frame.anchor_bottom = 0.96
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full.add_child(frame)
	_under = _page_rect(frame)
	_page = _page_rect(frame)
	_shade = ColorRect.new()
	_shade.color = Color(0, 0, 0, 0)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page.add_child(_shade)
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	var band: = ColorRect.new()
	band.color = Color(0, 0, 0, 0.62)
	band.anchor_right = 1.0
	band.anchor_top = 0.82
	band.anchor_bottom = 1.0
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full.add_child(band)
	_speaker = _lbl(full, 28, Color(1.0, 0.76, 0.2), 0.835, 0.875)
	_line = _lbl(full, 32, Color(1, 1, 1), 0.872, 0.99)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.anchor_left = 0.08
	_line.anchor_right = 0.92
	_title = _lbl(full, 104, Color(0.98, 0.78, 0.15), 0.3, 0.6)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.text = "HIRT\nMahallenin Hâkimi"
	_title.modulate.a = 0.0
	_hint = _lbl(full, 18, Color(1, 1, 1, 0.6), 0.008, 0.045)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.anchor_right = 0.985
	_hint.text = "İlerle: [E] / [Boşluk]    Geç: [Esc]"
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full.add_child(_fade)
	_mus = AudioStreamPlayer.new()
	_mus.bus = "Music" if AudioServer.get_bus_index("Music") >= 0 else "Master"
	_vp = AudioStreamPlayer.new()
	_vp.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	_vp.volume_db = 2.0
	_fx = AudioStreamPlayer.new()
	_fx.bus = _vp.bus
	for p in [_mus, _vp, _fx]:
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
	_flip = _make_flip()


func _page_rect(parent: Control) -> TextureRect:
	var t: = TextureRect.new()
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.clip_contents = true
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	return t


func _lbl(parent: Control, size: int, col: Color, top: float, bottom: float) -> Label:
	var l: = Label.new()
	l.anchor_right = 1.0
	l.anchor_top = top
	l.anchor_bottom = bottom
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


## Kâğıt hışırtısı: süzülmüş gürültü, kısa çevirme zarfı.
func _make_flip() -> AudioStreamWAV:
	var sr: = 22050
	var n: = int(sr * 0.55)
	var b: = PackedByteArray()
	b.resize(n * 2)
	var lp: = 0.0
	var rng: = RandomNumberGenerator.new()
	rng.seed = 7
	for i in n:
		var t: = float(i) / sr
		var env: = sin(clampf(t / 0.55, 0.0, 1.0) * PI) * (0.55 + 0.45 * sin(t * 61.0))
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.35)
		var v: = int(clampf(lp * env * 0.55, -1.0, 1.0) * 32000.0)
		b.encode_s16(i * 2, v)
	var w: = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = sr
	w.data = b
	return w


func _unhandled_input(event: InputEvent) -> void :
	if not active:
		return
	if event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		_skip = true
	elif event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_next = true


func play(on_done: Callable) -> void :
	if active:
		return
	if _layer == null:
		_build_ui()
	_tex.clear()
	for p in PAGES:
		var f: String = DIR + str(p[0]) + ".jpg"
		_tex.append(load(f) if ResourceLoader.exists(f) else null)
	active = true
	_skip = false
	_next = false
	_on_done = on_done
	_layer.visible = true
	_fade.color.a = 1.0
	Game.set_meta("cutscene", true)
	main.player.frozen = true
	main.hud.visible = false
	_marker_was = main.missions.marker.visible if main.missions and main.missions.marker else false
	if main.missions and main.missions.marker:
		main.missions.marker.visible = false
	_mus.stream = Sfx.intro_stream("score")
	_mus.volume_db = -16.0
	_mus.play()
	await _run()
	await _finish()


func _wait(s: float) -> void :
	var t: = 0.0
	while t < s and not _skip and not _next:
		await get_tree().process_frame
		t += get_process_delta_time()


func _run() -> void :
	_page.texture = _tex[0]
	_under.texture = null
	_speaker.text = ""
	_line.text = ""
	var tw: = create_tween()
	tw.tween_property(_fade, "color:a", 0.0, 1.0)
	await tw.finished
	for i in PAGES.size():
		if _skip:
			return
		var pg: Array = PAGES[i]
		_kenburns(i)
		_page_sound(str(pg[2]))
		var lines: Array = pg[1]
		if lines.is_empty():
			await _wait(2.6)
		for L in lines:
			if _skip:
				return
			_next = false
			var who: String = str(L[0])
			var text: String = str(L[1])
			_speaker.text = NAMES.get(who, "")
			_line.text = text
			var dur: = _voice(text)
			if dur <= 0.0:
				dur = clampf(1.2 + text.length() * 0.055, 2.4, 7.0)
			await _wait(dur + 0.35)
			_vp.stop()
		_next = false
		_speaker.text = ""
		_line.text = ""
		if i + 1 < PAGES.size():
			await _turn(_tex[i + 1])
	if _skip:
		return
	# Kapanış: başlık
	var t2: = create_tween()
	t2.tween_property(_fade, "color:a", 0.85, 0.8)
	t2.parallel().tween_property(_title, "modulate:a", 1.0, 0.8)
	await t2.finished
	await _wait(2.6)


func _kenburns(i: int) -> void :
	_page.pivot_offset = _page.size * Vector2(0.5 + 0.12 * (1 if i % 2 == 0 else -1), 0.5)
	_page.scale = Vector2.ONE
	if _kb and _kb.is_valid():
		_kb.kill()
	_kb = create_tween()
	_kb.tween_property(_page, "scale", Vector2(1.06, 1.06), 14.0).set_trans(Tween.TRANS_SINE)


## Sayfa çevirme: üstteki sayfa sol kenardan (spiral) dönerek kapanır, alttaki ortaya çıkar.
func _turn(next_tex: Texture2D) -> void :
	_under.texture = next_tex
	_under.scale = Vector2.ONE
	var keep_scale: = _page.scale
	if _kb and _kb.is_valid():
		_kb.kill()
	_page.pivot_offset = Vector2(0, _page.size.y * 0.5)
	_page.scale = keep_scale
	_fx.stream = _flip
	_fx.volume_db = -4.0
	_fx.pitch_scale = randf_range(0.92, 1.08)
	_fx.play()
	var tw: = create_tween()
	tw.tween_property(_page, "scale:x", 0.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_shade, "color:a", 0.55, 0.55)
	await tw.finished
	_page.texture = next_tex
	_page.scale = Vector2.ONE
	_shade.color.a = 0.0
	_under.texture = null


func _page_sound(kind: String) -> void :
	match kind:
		"shop_bell":
			_cine("shop_bell", -10.0)
		"shots":
			for k in 5:
				get_tree().create_timer(0.4 + k * 0.32).timeout.connect( func(): if active and not _skip: _cine("shot", -9.0))
			for k in 3:
				get_tree().create_timer(0.7 + k * 0.45).timeout.connect( func(): if active and not _skip: _cine("glass_%d" % (randi() % 5), -8.0))
		"steps":
			for k in 6:
				get_tree().create_timer(0.3 + k * 0.33).timeout.connect( func(): if active and not _skip: _cine("step_0", -12.0))


func _cine(nm: String, db: float) -> void :
	var f: = "res://assets/sfx_cine/%s.ogg" % nm
	if not ResourceLoader.exists(f):
		return
	var p: = AudioStreamPlayer.new()
	p.bus = _vp.bus
	p.volume_db = db
	p.pitch_scale = randf_range(0.92, 1.08)
	p.stream = load(f)
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


func _voice(text: String) -> float:
	var v: Array = IntroVoice.find(text)
	if not v.is_empty() and ResourceLoader.exists(str(v[0])):
		_vp.stream = load(str(v[0]))
		_vp.play()
		return float(v[2])
	var ex: Array = IntroVoice.find_external(text)
	if ex.is_empty():
		return 0.0
	var es: AudioStream = IntroVoice.stream_for(str(ex[0]))
	if es == null:
		return 0.0
	_vp.stream = es
	_vp.play()
	return es.get_length()


func _finish() -> void :
	_vp.stop()
	var tw: = create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.5)
	tw.parallel().tween_property(_mus, "volume_db", -60.0, 0.5)
	await tw.finished
	_mus.stop()
	_title.modulate.a = 0.0
	Game.remove_meta("cutscene")
	main.player.frozen = false
	main.hud.visible = true
	if main.missions and main.missions.marker:
		main.missions.marker.visible = _marker_was
	active = false
	if _on_done.is_valid():
		_on_done.call()
	_skip = false
	var t2: = create_tween()
	t2.tween_property(_fade, "color:a", 0.0, 0.9)
	await t2.finished
	_layer.visible = false
