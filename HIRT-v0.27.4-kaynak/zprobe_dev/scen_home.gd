extends RefCounted
func run(main, d):
	d.get_tree().paused = false
	d.free_ui(main)
	main.player.global_position = InteriorBuilder.HOME_O + Vector3(5.0, 0.2, 3.0)
	await d.get_tree().create_timer(1.0).timeout
	d.free_ui(main)
	var cam := Camera3D.new()
	main.add_child(cam)
	cam.fov = 75
	cam.global_position = InteriorBuilder.HOME_O + Vector3(0.1, 2.3, 0.7)
	cam.look_at(InteriorBuilder.HOME_O + Vector3(-4.2, 0.7, -3.0))
	cam.current = true
	main.hud.visible = false
	await d.get_tree().create_timer(2.0).timeout
	await d.shot("ev_a")
	cam.global_position = InteriorBuilder.HOME_O + Vector3(-6.2, 2.2, -4.5)
	cam.look_at(InteriorBuilder.HOME_O + Vector3(-1.0, 1.0, 0.0))
	await d.get_tree().create_timer(1.0).timeout
	await d.shot("ev_b")
