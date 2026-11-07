extends Node


var main: Node

func _process(_delta: float) -> void :
	if main != null and is_instance_valid(main):
		main._update_mouse_mode()
