class_name CombatCamera
extends RefCounted
## v0.64.0: sinematik dövüş kamerası — darbe yönüne göre sarsıntı ve yalpa, kısa hit-stop, kontrollü ağır çekim,
## dinamik görüş alanı. Kamera hiçbir zaman oyuncunun önüne girmez; yalnızca açı ve FOV değişir.

static var _slow_n: = 0
static var _slow_scale: = 1.0

static func base_scale() -> float:
	return _slow_scale

## Darbe sarsıntısı: dir kameranın yerel vuruş yönü (x: sağ/sol) değil dünya yönü
static func hit(main: Node, dir: Vector3, power: float) -> void:
	if main == null or main.get("cam") == null:
		return
	var c: CameraRig = main.cam
	c.shake(0.15 + power * 0.25)
	# vuruşun yönüne göre küçük yalpa ve FOV yumruğu
	var right: Vector3 = c.camera.global_transform.basis.x
	var side: float = clampf(dir.dot(right), -1.0, 1.0)
	c.roll_kick = clampf(c.roll_kick + side * 0.018 * power, -0.05, 0.05)
	c.fov_punch = clampf(c.fov_punch + 1.2 * power, 0.0, 6.0)

## Kontrollü ağır çekim: scale (0..1) süresince; bitişi gerçek zamanda
static func slowmo(tree: SceneTree, scale: float, real_dur: float) -> void:
	if tree == null or tree.paused:
		return
	_slow_n += 1
	_slow_scale = minf(_slow_scale, scale)
	Engine.time_scale = _slow_scale
	tree.create_timer(real_dur, true, false, true).timeout.connect(func() -> void:
		_slow_n = maxi(0, _slow_n - 1)
		if _slow_n == 0:
			_slow_scale = 1.0
			Engine.time_scale = 1.0)

## Çark gibi uzun süreli yavaşlatmayı kapatır
static func release_slowmo() -> void:
	_slow_n = 0
	_slow_scale = 1.0
	Engine.time_scale = 1.0

## Dinamik FOV: koşarken / adrenalinde biraz açılır, düşük canda ve yorgunken daralır
static func fov_extra(player: Node, vit: StaminaSystem) -> float:
	var e: = 0.0
	var v: = Vector2(player.velocity.x, player.velocity.z).length() if "velocity" in player else 0.0
	if v > 6.0:
		e += 3.0
	if vit.adrenaline_on():
		e += 4.0
	e -= 4.0 * clampf(1.0 - float(Game.health) / 35.0, 0.0, 1.0)
	e -= 2.0 * vit.fatigue
	return e
