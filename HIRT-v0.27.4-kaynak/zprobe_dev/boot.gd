extends Node
func _ready():
	var d = load("res://zprobe/driver.gd").new()
	d.name = "ProbeDriver"
	get_tree().root.add_child.call_deferred(d)
