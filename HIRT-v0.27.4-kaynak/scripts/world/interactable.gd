class_name Interactable
extends Area3D


var prompt: String = "Etkileşim"
var action_id: String = ""
var data: Variant = null
var enabled: bool = true
## v0.28.1: >0 ise oyuncu bu yatay mesafeden yakın olmadıkça etkileşim çıkmaz (ör. ofis koltuğu)
var max_dist: float = 0.0

static func create(parent: Node3D, pos: Vector3, radius: float, p_prompt: String, p_action: String, p_data: Variant = null) -> Interactable:
	var a: = Interactable.new()
	a.prompt = p_prompt
	a.action_id = p_action
	a.data = p_data
	a.collision_layer = 1 << 5
	a.collision_mask = 0
	a.monitoring = false
	a.monitorable = true
	var cs: = CollisionShape3D.new()
	var sh: = SphereShape3D.new()
	sh.radius = radius
	cs.shape = sh
	a.add_child(cs)
	parent.add_child(a)
	a.position = pos
	return a
