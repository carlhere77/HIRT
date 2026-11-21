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
	for cfg in [["pistol_aim", "tabanca", "aim", ""], ["pistol_idle", "tabanca", "", ""], ["eat", "", "", "simit"], ["drink", "", "", "ayran"], ["durum", "", "", "durum"]]:
		m.set_food("")
		m.set_weapon(cfg[1])
		m.set_pose(cfg[2])
		m.set_food(cfg[3])
		await anim.call(1.0)
		print("GRIP ", cfg[0], " r=", m.hand_profile("r"), " l=", m.hand_profile("l"))
		var hr: Vector3 = m.hand_r.global_position
		var rt: Vector3 = m.global_transform.basis.x
		var fw: Vector3 = m.global_transform.basis.z
		cam.global_position = hr - rt * 0.42 + fw * 0.12 + Vector3(0, 0.08, 0)
		cam.look_at(hr)
		await d.shot("g_%s_r" % cfg[0])
		var hl: Vector3 = m.hand_l.global_position
		cam.global_position = hl + rt * 0.42 + fw * 0.12 + Vector3(0, 0.08, 0)
		cam.look_at(hl)
		await d.shot("g_%s_l" % cfg[0])
		var c: Vector3 = m.global_position + Vector3(0, 1.2, 0)
		cam.global_position = c + fw * 2.0 - rt * 1.2 + Vector3(0, 0.2, 0)
		cam.look_at(c)
		await d.shot("g_%s_w" % cfg[0])
	print("GRIP_DONE")
