extends RefCounted
func run(main, d):
	d.get_tree().paused = false
	d.free_ui(main)
	main.player.frozen = false
	var cam := Camera3D.new()
	main.add_child(cam)
	cam.fov = 40
	cam.current = true
	main.hud.visible = false
	var m = main.player.model
	var hp: Vector3 = main.player.global_position
	for cfg in [["idle", ""], ["sopa", "sopa"], ["sit", ""]]:
		m.set_weapon(cfg[1])
		m.set_pose("sit" if cfg[0] == "sit" else "")
		await d.get_tree().create_timer(1.2).timeout
		var tgt: Vector3 = (m.hand_r.global_position + m.hand_l.global_position) * 0.5
		var fwd := Vector3(sin(m.global_rotation.y), 0, cos(m.global_rotation.y))
		cam.global_position = tgt + fwd * 1.1 + Vector3(0, 0.25, 0)
		cam.look_at(tgt)
		await d.get_tree().create_timer(0.3).timeout
		await d.shot("hand_" + cfg[0])
