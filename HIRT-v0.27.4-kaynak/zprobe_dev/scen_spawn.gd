extends RefCounted
func run(main, d):
	d.get_tree().paused = false
	main.player.frozen = false
	var P = main.world.points
	print("SC cayhane=", P.get("cayhane"), " gate2=", P.get("site_gate_2"), " office=", P.get("site_office"))
	# Yaşar
	Game.flags["m_stage"] = 20
	main.missions.set_stage(20)
	main.territory.spawn_kartal_boss("yasar")
	await d.get_tree().create_timer(1.0).timeout
	var y = null
	for m in main.territory.members:
		if is_instance_valid(m) and m.boss_id == "yasar": y = m
	print("SC yasar_pos=", y.global_position if y else "YOK", " guards=", main.territory.members.size())
	main.player.global_position = P["cayhane"] + Vector3(0,0.2,-18)
	await d.get_tree().create_timer(9.0).timeout
	print("SC yasar_state=", y.state if y else "-", " scene_hold=", y.scene_hold if y else "-", " flags=", Game.flags.get("m20_scene_started"), Game.flags.get("m20_scene_done"))
	# Yeşilevler
	Game.flags["m_stage"] = 23
	main.missions.set_stage(23)
	main.player.global_position = P["site_gate_2"] + Vector3(0,0.2,0)
	await d.get_tree().create_timer(2.0).timeout
	var n := 0
	for m in main.territory.members:
		if is_instance_valid(m) and m.has_meta("squad") and m.get_meta("squad") == "site1":
			n += 1
			print("SC site1 pos=", m.global_position, " d=", m.global_position.distance_to(main.player.global_position))
	print("SC site1 count=", n)
	for m in main.territory.members:
		if is_instance_valid(m) and m.has_meta("squad") and m.get_meta("squad") == "site1": m.health = 0.0; m.set_state(NPC.S.DEAD)
	await d.get_tree().create_timer(2.5).timeout
	print("SC stage=", main.missions.stage())
	for m in main.territory.members:
		if is_instance_valid(m) and m.boss_id == "rifat":
			print("SC rifat pos=", m.global_position, " d=", m.global_position.distance_to(main.player.global_position))
	# Kuyumcu
	var T = main.territory
	var door = main.world.shops["kuyumcu"]["door_out"]
	main.player.global_position = door + Vector3(0,0.2,0)
	var sq = T.spawn_story_squad("Çarşıbaşı", door, 5, "kuyumcu2", 2, "cakal", true, false, true)
	for g in sq: print("SC kuy pos=", g.global_position, " d=", g.global_position.distance_to(main.player.global_position))
	print("SC kuy n=", sq.size(), " waves=", T.mission_waves.size())
	print("SC kuy_wave_entries=", T.mission_waves.filter(func(e): return e["key"] == "squad_kuyumcu2").size())
	# Yaşar yeniden
	for m in T.members.duplicate():
		if is_instance_valid(m) and m.boss_id == "yasar": m.queue_free(); T.members.erase(m)
	main.player.global_position = Vector3(0,0.2,0)
	T.spawn_kartal_boss("yasar")
	for m in T.members:
		if is_instance_valid(m) and (m.boss_id == "yasar" or m.scene_hold):
			print("SC yasar_grp ", m.npc_name, " ", m.global_position)
