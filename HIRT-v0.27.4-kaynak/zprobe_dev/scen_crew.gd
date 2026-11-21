extends RefCounted
func run(main, d):
	d.get_tree().paused = false
	main.player.frozen = false
	var crew := []
	var cnt := 0
	for n in main.npcs:
		if is_instance_valid(n) and n is NPC and not (n is GangMember) and n.visible and cnt < 3:
			n.join_crew(cnt); crew.append(n); cnt += 1
	main.player.global_position = Vector3(-60, 0.2, 10)
	for n in crew: n.global_position = main.pednav.nearest(Vector3(-60, 0, 10)) + Vector3(crew.find(n) * 1.5, 0.2, 0)
	await d.get_tree().create_timer(2.0).timeout
	print("CR ekip=", crew.size())
	for round in 2:
		main.player.global_position = InteriorBuilder.HOME_O + Vector3(5.6, 0.2, 0.2)
		await d.get_tree().create_timer(25.0).timeout
		for n in crew: print("CR round", round, " eve girince: ", n.npc_name, " mod=", n.CM_NAMES[n.crew_mode], " pose=", n.model.pose, " pos=", n.global_position, " seat=", n._seat != null)
		var pts := {}
		for n in crew: pts[str(n.global_position.snapped(Vector3(0.3,0.3,0.3)))] = 1
		print("CR distinct_positions=", pts.size())
		main.player.global_position = main.world.points["home_spawn"] + Vector3(0, 0.2, 0)
		await d.get_tree().create_timer(30.0).timeout
		for n in crew: print("CR round", round, " cikinca: ", n.npc_name, " mod=", n.CM_NAMES[n.crew_mode], " pose=[", n.model.pose, "] d=", n.global_position.distance_to(main.player.global_position))
