extends RefCounted
func run(main, d):
	var a := CombatArena.new()
	a.main = main; a.d = d; a.player = main.player
	d.get_tree().paused = false
	main.player.frozen = false
	a.reset_player()
	var p: Player = main.player
	main.cam.yaw = p.model.rotation.y + PI if main.cam.get("yaw") != null else 0.0
	var g1 := a.spawn(Vector3(0, 0, 1.6), "", "", true)
	var g2 := a.spawn(Vector3(2.0, 0, 2.5), "", "", true)
	var g3 := a.spawn(Vector3(-2.0, 0, 2.8), "sopa", "", true)
	await a.wait(0.8)
	var seq := ["L","L","H","K","L","G","L","K"]
	var shots := {2:"dovus_1_yumruk", 4:"dovus_2_agir", 5:"dovus_3_tekme", 8:"dovus_4_kalabalik", 11:"dovus_5_dusme"}
	for i in 14:
		a.close_in(g1 if is_instance_valid(g1) and g1.state != NPC.S.DOWN else g2)
		a.face(g1 if is_instance_valid(g1) and g1.state != NPC.S.DOWN else g2)
		p.melee._request(seq[i % seq.size()])
		Game.health = maxf(Game.health, 50.0)
		Game.stamina = maxf(Game.stamina, 50.0)
		await a.wait(0.14)
		if shots.has(i):
			await d.shot(shots[i])
		await a.wait(0.2)
