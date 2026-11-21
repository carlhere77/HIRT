extends RefCounted
func run(main, d):
	d.get_tree().paused = false
	main.player.frozen = false
	var n = null
	for m in main.npcs:
		if is_instance_valid(m) and m is NPC and not (m is GangMember) and m.visible: n = m; break
	n.join_crew(0)
	var ks = main.world.seats.filter(func(s): return s[2] == "sanayi_kose")
	print("CR seats=", ks.size(), " first=", ks[0][0] if ks.size() else "-")
	n.global_position = main.pednav.nearest(Vector3(-60, 0, 10)) + Vector3(0, 0.2, 0)
	main.player.global_position = Vector3(-60, 0.2, 10)
	await d.get_tree().create_timer(1.0).timeout
	main.player.global_position = InteriorBuilder.HOME_O + Vector3(5.6, 0.2, 0.2)
	for i in 9:
		await d.get_tree().create_timer(1.5).timeout
		print("CR t", i, " pos=", n.global_position, " mode=", n.CM_NAMES[n.crew_mode], " vis=", n.visible_on_screen, " st=", n.state, " pathN=", n._cm_path.size(), " fail=", n._cm_fail, " i=", n._cm_i, " wp=", (n._cm_path[n._cm_i] if n._cm_path.size() > n._cm_i else "-"), " tgt=", n._cm_target, " vcmd=", n.velocity_cmd, " lod=", n.lod, " proc=", n.process_mode, " paused=", n.get_tree().paused)
