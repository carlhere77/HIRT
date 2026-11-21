extends RefCounted
func run(main, d):
	d.get_tree().paused = false
	d.free_ui(main)
	var p = main.player
	p.global_position = Vector3(-60, 0.2, -50)
	p.velocity = Vector3.ZERO
	p.frozen = true
	main.hud.visible = false
	var cam := Camera3D.new()
	main.add_child(cam)
	cam.fov = 35
	cam.current = true
	var m = HumanModel.new()
	main.add_child(m)
	m.setup_appearance(p.model.get("look") if p.model.get("look") != null else {})
	m.global_position = p.global_position + Vector3(3, 0, 0)
	p.visible = false
	var anim := func(secs: float) -> void:
		var t := 0.0
		while t < secs:
			await d.get_tree().process_frame
			m.animate(0.0, 1.0 / 60.0)
			t += 1.0 / 60.0
	await d.wait(1.5)
	main.phone.close()
	d.free_ui(main)
	for cfg in [["guard", "guard"], ["block", "block"], ["knife_guard", "knife_guard"]]:
		m.set_weapon("bicak" if cfg[1] == "knife_guard" else "")
		m.set_pose(cfg[1])
		await anim.call(1.0)
		var c: Vector3 = m.global_position + Vector3(0, 1.15, 0)
		var rt: Vector3 = m.global_transform.basis.x
		var fw: Vector3 = m.global_transform.basis.z
		var views := {"front": fw * 2.4, "side": rt * 2.4, "q34": (fw * 1.7 - rt * 1.7), "back": -fw * 1.6 - rt * 1.2}
		for vn in views:
			cam.global_position = c + views[vn] + Vector3(0, 0.15, 0)
			cam.look_at(c)
			await d.shot("gd_%s_%s" % [cfg[0], vn])
	print("GRIP_DONE")
