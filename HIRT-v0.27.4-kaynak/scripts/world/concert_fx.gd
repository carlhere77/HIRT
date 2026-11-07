extends Node3D
## v0.22.8: Doğu Konser Salonu ışık gösterisi. Konser saatinde LED ekranlar parlar, hareketli başlıklar
## hüzmeleriyle salonu tarar; konser dışında ekranlar loş, hüzmeler kapalı. Oyuncu uzaktaysa güncellenmez.

var leds: Array = []      # ShaderMaterial'lı MeshInstance3D'ler (energy)
var chases: Array = []    # kayan ışık şeritleri (energy)
var heads: Array = []     # [Node3D başlık, faz]
var _on := false
var _t := 0.0
var _check := 0.0
const CENTER := Vector3(236, 0, -148)

func _ready() -> void:
	_apply(false)

func _apply(on: bool) -> void:
	_on = on
	for m in leds:
		if is_instance_valid(m):
			(m.material_override as ShaderMaterial).set_shader_parameter("energy", 1.0 if on else 0.3)
	for m in chases:
		if is_instance_valid(m):
			(m.material_override as ShaderMaterial).set_shader_parameter("energy", 1.0 if on else 0.45)
	for h in heads:
		var hd: Node3D = h[0]
		if is_instance_valid(hd) and hd.get_child_count() > 2:
			(hd.get_child(2) as Node3D).visible = on

func _process(delta: float) -> void:
	_check -= delta
	if _check <= 0.0:
		_check = 1.0
		var cam := get_viewport().get_camera_3d()
		var near := cam != null and cam.global_position.distance_to(CENTER) < 140.0
		var on := near and ConcertVenue.is_concert_time()
		if on != _on:
			_apply(on)
		set_process_mode(Node.PROCESS_MODE_INHERIT)
	if not _on:
		return
	_t += delta
	for h in heads:
		var hd: Node3D = h[0]
		var ph: float = h[1]
		hd.rotation = Vector3(-0.45 + 0.35 * sin(_t * 0.7 + ph * 0.6), 0.0, 0.5 * sin(_t * 0.9 + ph * 1.3))
