extends RefCounted
func run(main, d):
	d.get_tree().paused = false
	d.free_ui(main)
	main.player.frozen = false
	var p = main.player
	p.global_position = Vector3(-60, 0.2, -50)
	p.velocity = Vector3.ZERO
	var cam := Camera3D.new()
	main.add_child(cam)
	cam.fov = 45
	cam.current = true
	main.hud.visible = false
	var m = p.model
	m.set_pose("")
	main.phone.close()
	await d.wait(1.5)
	d.free_ui(main)
	for act in ["jab", "haymaker"]:
		var dur := 0.7
		m.play_action(act, dur, 0.0, false)
		var fr: Array = [0.1, 0.3, 0.5, 0.75]
		var last := 0.0
		for f in fr:
			await d.wait((f - last) * dur)
			last = f
			var c: Vector3 = m.global_position + Vector3(0, 1.1, 0)
			var rt: Vector3 = m.global_transform.basis.x
			var fw: Vector3 = m.global_transform.basis.z
			cam.global_position = c + rt * 2.6 + fw * 0.6
			cam.look_at(c)
			await d.shot("p_%s_%d" % [act, int(f * 100)])
		await d.wait(0.6)
	# gerçek yol: hedefsiz serbest yumruk (melee._request)
	await d.wait(1.0)
	var i := 0
	for tok in ["L", "L", "HK", "UC", "H", "HK"]:
		p.melee._request(tok)
		await d.wait(0.01)
		var mv: String = p.melee.cur.id if p.melee.cur != null else "NONE"
		print("FREE tok=", tok, " move=", mv, " state=", p.melee.state)
		await d.wait(0.13)
		var c2: Vector3 = m.global_position + Vector3(0, 1.1, 0)
		cam.global_position = c2 + m.global_transform.basis.x * 2.6 + m.global_transform.basis.z * 1.2
		cam.look_at(c2)
		await d.shot("free_%d_%s" % [i, tok])
		i += 1
		await d.wait(0.5)
	print("FREE_DONE")
