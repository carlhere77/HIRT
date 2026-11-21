class_name CombatAudio
extends RefCounted
## v0.64.0: dövüş sesleri — koddan üretilir (yeni ses dosyası gerekmez), vuruş çeşitleri, nefes, kalp atışı, ortam kısma.

static var _ready: = false
static var _lp: AudioEffectLowPassFilter = null
static var _duck: = 0.0
static var _hb_t: = 0.0
static var _fx_t: = 0.0

static func ensure() -> void:
	if _ready or Sfx == null:
		return
	_ready = true
	var rng: = RandomNumberGenerator.new()
	rng.seed = 6401
	var SR: float = float(Sfx.SR)
	Sfx.streams["kick"] = Sfx._wav(_thud(rng, SR, 0.22, 95.0, 0.55, 0.75))
	Sfx.streams["knee"] = Sfx._wav(_thud(rng, SR, 0.17, 120.0, 0.5, 0.65))
	Sfx.streams["elbow"] = Sfx._wav(_thud(rng, SR, 0.12, 190.0, 0.7, 0.5))
	Sfx.streams["head"] = Sfx._wav(_thud(rng, SR, 0.2, 70.0, 0.4, 0.9))
	Sfx.streams["wall"] = Sfx._wav(_thud(rng, SR, 0.28, 60.0, 0.5, 1.0))
	Sfx.streams["block"] = Sfx._wav(_thud(rng, SR, 0.1, 260.0, 0.8, 0.35))
	Sfx.streams["parry"] = Sfx._wav(_ping(rng, SR))
	Sfx.streams["breath"] = Sfx._wav(_breath(rng, SR, false))
	Sfx.streams["breath_hard"] = Sfx._wav(_breath(rng, SR, true))
	Sfx.streams["knife_draw"] = Sfx._wav(_swish(rng, SR, 0.2, 4200.0, true))
	Sfx.streams["knife_sheath"] = Sfx._wav(_swish(rng, SR, 0.16, 2600.0, false))
	Sfx.streams["whoosh_heavy"] = Sfx._wav(_swish(rng, SR, 0.3, 700.0, true))
	Sfx.streams["grunt"] = Sfx._wav(_grunt(rng, SR))
	Sfx.streams["slam"] = Sfx._wav(_thud(rng, SR, 0.34, 48.0, 0.45, 1.0))

static func _thud(rng: RandomNumberGenerator, sr: float, dur: float, f0: float, noise: float, amp: float) -> PackedFloat32Array:
	var n: = int(dur * sr)
	var b: = PackedFloat32Array()
	b.resize(n)
	var lp: = 0.0
	for i in n:
		var t: = float(i) / sr
		var env: = exp(-t * (7.0 / maxf(0.05, dur) * 0.55))
		var tone: = sin(TAU * (f0 + 90.0 * exp(-t * 28.0)) * t) * env
		lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.28
		var nz: = lp * exp(-t * 36.0)
		b[i] = (tone * (1.0 - noise * 0.5) + nz * noise * 1.5) * amp * 0.9
	return b

static func _ping(rng: RandomNumberGenerator, sr: float) -> PackedFloat32Array:
	var n: = int(0.32 * sr)
	var b: = PackedFloat32Array()
	b.resize(n)
	for i in n:
		var t: = float(i) / sr
		var env: = exp(-t * 14.0)
		b[i] = (sin(TAU * 1480.0 * t) * 0.5 + sin(TAU * 2210.0 * t) * 0.3 + sin(TAU * 3340.0 * t) * 0.15 + rng.randf_range(-0.2, 0.2) * exp(-t * 80.0)) * env * 0.7
	return b

static func _breath(rng: RandomNumberGenerator, sr: float, hard: bool) -> PackedFloat32Array:
	var dur: = 0.9 if hard else 0.75
	var n: = int(dur * sr)
	var b: = PackedFloat32Array()
	b.resize(n)
	var lp: = 0.0
	var lp2: = 0.0
	for i in n:
		var t: = float(i) / sr
		var u: = t / dur
		# soluk al (0..0.45) / ver (0.5..1): iki yumuşak zarf
		var env: = sin(clampf(u / 0.45, 0.0, 1.0) * PI) * 0.8 if u < 0.47 else sin(clampf((u - 0.5) / 0.5, 0.0, 1.0) * PI) * 1.0
		lp += (rng.randf_range(-1.0, 1.0) - lp) * (0.22 if hard else 0.14)
		lp2 += (lp - lp2) * 0.3
		b[i] = lp2 * env * (0.9 if hard else 0.55)
	return b

static func _swish(rng: RandomNumberGenerator, sr: float, dur: float, cut: float, rising: bool) -> PackedFloat32Array:
	var n: = int(dur * sr)
	var b: = PackedFloat32Array()
	b.resize(n)
	var lp: = 0.0
	for i in n:
		var u: = float(i) / float(n)
		var env: = sin(u * PI)
		var k: = clampf((cut * (0.4 + (u if rising else 1.0 - u))) / sr * 6.0, 0.02, 0.9)
		lp += (rng.randf_range(-1.0, 1.0) - lp) * k
		b[i] = lp * env * 0.6
	return b

static func _grunt(rng: RandomNumberGenerator, sr: float) -> PackedFloat32Array:
	var n: = int(0.26 * sr)
	var b: = PackedFloat32Array()
	b.resize(n)
	for i in n:
		var t: = float(i) / sr
		var env: = sin(clampf(t / 0.26, 0.0, 1.0) * PI) * exp(-t * 3.0)
		var f: = 120.0 - 30.0 * t / 0.26
		var s: = sin(TAU * f * t) + 0.5 * sin(TAU * f * 2.0 * t + 0.6) + 0.3 * sin(TAU * f * 3.0 * t)
		b[i] = (s * 0.35 + rng.randf_range(-0.12, 0.12)) * env * 0.8
	return b

static func hit_sound(kind: String) -> String:
	match kind:
		"kick", "knee":
			return kind
		"elbow":
			return "elbow"
		"head":
			return "head"
		"knife":
			return "stab"
		"push", "grab":
			return "punch"
	return "punch"

## Kalp atışı, nefes ve ortam kısma — oyuncu durumuna göre her karede çağrılır
static func tick(main: Node, player: Node, vit: StaminaSystem, delta: float, fighting: bool) -> void:
	ensure()
	var hp: float = float(Game.health)
	_fx_t -= delta
	# kalp atışı: düşük canda, can azaldıkça hızlanır
	if hp < 35.0 and hp > 0.0:
		_hb_t -= delta
		if _hb_t <= 0.0:
			_hb_t = lerpf(1.25, 0.55, 1.0 - hp / 35.0)
			Sfx.play("heartbeat", lerpf(-16.0, -6.0, 1.0 - hp / 35.0), 1.0)
	else:
		_hb_t = 0.0
	if vit.wants_breath(delta, Game.stamina) and player.get("vehicle") == null:
		Sfx.play("breath_hard" if Game.stamina < 15.0 else "breath", -9.0 if Game.stamina > 15.0 else -5.0, randf_range(0.92, 1.06))
	# ortam kısma: kavga + düşük can ya da adrenalin → ortam sesleri kısılır ve boğuklaşır
	var want: = 0.0
	if hp < 35.0:
		want = 1.0 - hp / 35.0
	if fighting:
		want = maxf(want, 0.35)
	if vit.adrenaline_on():
		want = maxf(want, 0.6)
	_duck = move_toward(_duck, want, delta * 1.4)
	var bi: = AudioServer.get_bus_index("Ambient")
	if bi >= 0:
		AudioServer.set_bus_volume_db(bi, -_duck * 9.0)
		if _lp == null:
			_lp = AudioEffectLowPassFilter.new()
			AudioServer.add_bus_effect(bi, _lp)
		_lp.cutoff_hz = lerpf(20500.0, 2200.0, _duck)
