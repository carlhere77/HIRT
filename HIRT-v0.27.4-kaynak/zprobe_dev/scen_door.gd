extends RefCounted
func run(main, d):
	d.get_tree().paused = false
	d.free_ui(main)
	main.hud.visible = false
	main.player.global_position = Vector3(-60, 0.2, -50)
	await d.get_tree().create_timer(1.5).timeout
	var base: Vector3 = main.player.global_position + Vector3(6, 0, 0)
	var car = main.spawn_car(base, -PI * 0.5, "civil", Color(0.05, 0.05, 0.06), "Test", "bavyera")
	car.set_physics_process(false)
	var g = main.territory.spawn_member("Çarşı", base + Vector3(0, 0, -4), false, "", "")
	g.set_state(NPC.S.AT_PLACE)
	g.model.setup_appearance(Territory.boss_look("necmi"))
	var cam := Camera3D.new()
	main.add_child(cam)
	cam.current = true
	cam.fov = 60
	cam.global_position = base + Vector3(-0.8, 1.7, -5.2)
	cam.look_at(base + Vector3(0, 0.9, -0.5))
	CarDoorAnim.enter(car, g.model, 0, g)
	await d.get_tree().create_timer(0.55).timeout
	await d.shot("kapi_1_uzanma")
	await d.get_tree().create_timer(0.5).timeout
	await d.shot("kapi_2_acik")
	await d.get_tree().create_timer(0.6).timeout
	await d.shot("kapi_3_oturma")
	await d.get_tree().create_timer(1.2).timeout
	g.model.set_pose("drive_tesbih")
	cam.global_position = base + Vector3(-3.0, 1.5, -3.0)
	cam.look_at(base + Vector3(0, 1.0, -0.1))
	await d.get_tree().create_timer(0.8).timeout
	await d.shot("kapi_4_surucu")
	print("DR seated=", CarSeats.is_seated(g.model))
