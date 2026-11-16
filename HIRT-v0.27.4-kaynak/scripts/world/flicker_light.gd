extends OmniLight3D
class_name FlickerLight
## v0.34.0: arada bir titreyen floresan (karakol koridoru). Uzaktayken çalışmaz.
var base_energy: = 1.0
var _t: = 0.0
var _next: = 3.0
var _burst: = 0.0

func _process(delta: float) -> void:
	var cam: = get_viewport().get_camera_3d()
	if cam == null or cam.global_position.distance_to(global_position) > 30.0:
		return
	_t += delta
	if _burst > 0.0:
		_burst -= delta
		light_energy = base_energy * (0.15 if randf() < 0.45 else 1.0)
		if _burst <= 0.0:
			light_energy = base_energy
	elif _t >= _next:
		_t = 0.0
		_next = randf_range(2.5, 7.0)
		_burst = randf_range(0.15, 0.6)
