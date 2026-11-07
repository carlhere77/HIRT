class_name DrunkFx
extends Node
## v0.22.8: Alkol etkisi. Game.flags["sarhosluk"] (0–1) içkiyle artar, gerçek zamanda yavaşça düşer.
## Etkisi: kamera hafifçe sallanır ve görüş yana kayar; seviye yükseldikçe belirginleşir. Tamamen kozmetik.

const DECAY := 0.012        # saniyede düşüş (tam sarhoşluk ~80 sn'de geçer)
var _t := 0.0
var _cam: Camera3D
var _was := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE

static func drink(strength: float) -> void:
	var lv: float = clampf(float(Game.flags.get("sarhosluk", 0.0)) + strength, 0.0, 1.0)
	Game.flags["sarhosluk"] = lv
	if lv >= 0.75:
		Game.notify.emit("Ayakta zor duruyorsun. Bu gece araba kullanma!")
	elif lv >= 0.45:
		Game.notify.emit("Başın dönmeye başladı.")
	elif lv >= 0.2:
		Game.notify.emit("Keyfin yerine geldi.")

func _process(delta: float) -> void:
	var lv: float = float(Game.flags.get("sarhosluk", 0.0))
	if lv <= 0.0:
		if _was:
			_reset()
		return
	lv = maxf(0.0, lv - DECAY * delta)
	Game.flags["sarhosluk"] = lv
	_t += delta
	var cam := get_viewport().get_camera_3d()
	if cam != _cam:
		_reset()
		_cam = cam
	if _cam == null:
		return
	_was = true
	var k := lv * lv
	_cam.h_offset = sin(_t * 0.9) * 0.22 * k + sin(_t * 2.3) * 0.05 * k
	_cam.v_offset = sin(_t * 1.3 + 1.1) * 0.12 * k
	if lv <= 0.0:
		_reset()

func _reset() -> void:
	if _cam != null and is_instance_valid(_cam):
		_cam.h_offset = 0.0
		_cam.v_offset = 0.0
	_was = false
