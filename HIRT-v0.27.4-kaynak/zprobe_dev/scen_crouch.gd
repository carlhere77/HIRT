extends RefCounted
func run(main, d):
	d.get_tree().paused = false
	d.free_ui(main)
	main.hud.visible = false
	main.player.global_position = Vector3(-60, 0.2, -50)
	await d.get_tree().create_timer(1.5).timeout
	var base: Vector3 = main.player.global_position + Vector3(3, 0, 0)
	var g = main.territory.spawn_member("Çarşı", base, false, "", "")
	g.set_state(NPC.S.AT_PLACE)
	g.model.set_weapon("tabanca")
	g.gun = "tabanca"
	g.process_mode = Node.PROCESS_MODE_DISABLED
	g.model.process_mode = Node.PROCESS_MODE_ALWAYS
	g.model.rotation.y = PI * 0.5
	g.global_position = base
	var cam := Camera3D.new()
	main.add_child(cam)
	cam.current = true
	cam.fov = 50
	cam.global_position = base + Vector3(0.2, 0.9, -3.0)
	cam.look_at(base + Vector3(0, 0.7, 0))
	for cfg in [["stand_aim", false, "aim"], ["crouch_aim", true, "crouch_aim"], ["crouch_hide", true, ""]]:
		g.model.crouch = cfg[1]
		g.model.cover_crouch = cfg[1]
		g.model.set_pose(cfg[2])
		for i in 40:
			g.model.animate(0.0, 0.05)
			await d.get_tree().process_frame
		await d.shot("cr_" + cfg[0])
