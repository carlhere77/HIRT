class_name CombatArena
extends RefCounted
## v0.64.0: geliştirici dövüş test arenası. Oyun içinde, gerçek oyuncu ve NPC'lerle senaryoları sırayla çalıştırır
## ve gerçek ölçümleri yazdırır. Kullanım: HIRT_SCEN=res://scripts/dev/combat_arena.gd ile zprobe/boot.tscn,
## ya da geliştirici konsolundan CombatArena.new().run(main, driver).
## Senaryolar: 1v1, kombo/spam, 1v5 (saldırı sırası), 10 kişilik kavga, 20 silahlı çatışma, bıçak, çevre fiziği,
## ragdoll ve kalkış, dayanıklılık/yaralanma, animasyon geçişleri, performans/bellek.

var main: Node
var d: Node
var player: Player
var rep: Array = []
var errors: = 0

func log_r(k: String, v: Variant) -> void:
	var line: = "ARENA %s = %s" % [k, str(v)]
	print(line)
	rep.append(line)

func wait(s: float) -> void:
	await d.get_tree().create_timer(s, true, false, true).timeout

func reset_player() -> void:
	Game.health = 100.0
	Game.stamina = 100.0
	player.melee.vit.reset()
	player.melee.reset_all()
	player.down = false
	player.frozen = false
	player._floor_t = 0.0
	Game.equipped = ""
	Game.hot_sel = -1
	Game.held = ""

func clear_npcs() -> void:
	for n in main.npcs.duplicate():
		if is_instance_valid(n) and (str(n.npc_id).begins_with("kartal_") or str(n.npc_id).begins_with("cakal_")):
			main.remove_npc(n)
	await wait(0.2)

func spawn(offset: Vector3, weapon: String, gun: String, attack: bool, hp: float = 100.0) -> GangMember:
	var g: GangMember = main.territory.spawn_member("Pazaryeri", player.global_position + offset, false, weapon)
	g.global_position = player.global_position + offset
	g.post = g.global_position
	g.model.rotation.y = atan2(-offset.x, -offset.z)
	g.rotation.y = 0.0
	g.gun = gun
	g.health = hp
	g.always_hostile = true   # çeteler yalnızca görev hedefiyken hasar alır; arena için açık
	if attack:
		g._provoked_until = Time.get_ticks_msec() / 1000.0 + 900.0
		g.detect = 1.0
		g.alerted = true
		g.last_known = player.global_position
		g.start_fight(player)
	return g

## Oyuncuyu hedefe 1.5 m yaklaştırır (test sürücüsü: NPC halkada bekliyorsa vuruş menziline girilir)
func close_in(g: Node3D) -> void:
	var to: = g.global_position - player.global_position
	to.y = 0.0
	if to.length() > 1.9:
		player.global_position += to.normalized() * (to.length() - 1.5)

func face(g: Node3D) -> void:
	var to: = g.global_position - player.global_position
	player.model.rotation.y = atan2(to.x, to.z)

func frame_stats(secs: float, driver_fn: Callable = Callable()) -> Dictionary:
	var t0: = Time.get_ticks_msec()
	var frames: = 0
	var worst: = 0.0
	var last: = Time.get_ticks_msec()
	var times: Array = []
	while (Time.get_ticks_msec() - t0) / 1000.0 < secs:
		await d.get_tree().process_frame
		var now_: = Time.get_ticks_msec()
		var dt: = float(now_ - last)
		last = now_
		times.append(dt)
		worst = maxf(worst, dt)
		frames += 1
		if driver_fn.is_valid():
			driver_fn.call()
	times.sort()
	var avg: = 0.0
	for x in times:
		avg += x
	avg /= maxf(1.0, times.size())
	return {"avg_ms": snappedf(avg, 0.1), "p95_ms": snappedf(float(times[int(times.size() * 0.95)]) if times.size() > 0 else 0.0, 0.1), "worst_ms": snappedf(worst, 0.1), "frames": frames}

func run(m: Node, drv: Node) -> void:
	main = m
	d = drv
	player = main.player
	log_r("tanilama_duraklatildi_dondu_diyalog", "%s / %s / %s / %s" % [d.get_tree().paused, player.frozen, main.hud.dialog_open(), player.vehicle])
	d.get_tree().paused = false
	player.frozen = false
	Engine.time_scale = 1.0
	log_r("surum", "v0.64.0")
	log_r("godot", Engine.get_version_info()["string"])
	log_r("render_notu", "xvfb yazilim cizimi, 2 CPU: FPS temsili degil; yalnizca mantik ve goreli maliyet")
	var mem0: = Performance.get_monitor(Performance.MEMORY_STATIC)
	var obj0: = Performance.get_monitor(Performance.OBJECT_COUNT)
	await _s_anim_count()
	await _s_anim_play()
	await _s_1v1()
	await _s_spam()
	await _s_1v5()
	await _s_knife()
	await _s_environment()
	await _s_ragdoll()
	await _s_vitals()
	await _s_brawl10()
	await _s_firefight20()
	await _s_resources(mem0, obj0)
	log_r("script_hatasi_sayisi", errors)
	var f: = FileAccess.open("user://combat_arena_report.txt", FileAccess.WRITE)
	if f:
		f.store_string("\n".join(rep))
		f.close()
	print("ARENA_DONE")

# ------------------------------------------------------------------ animasyon
func _s_anim_count() -> void:
	var acts: Dictionary = HumanModel.ACTIONS
	var groups: = {"yumruk": 0, "tekme_diz_dirsek": 0, "savunma_kacinma": 0, "hasar_tepkisi": 0, "bicak": 0, "silah": 0, "dusme_kalkma": 0, "diger": 0}
	for k in acts.keys():
		var s: = str(k)
		if s in ["jab", "cross", "hook", "uppercut", "haymaker", "body", "shove", "grab", "throw", "headbutt", "run_attack", "counter", "swing", "swing_back", "bat_chop", "bat_power", "takedown"]:
			groups["yumruk"] += 1
		elif s.begins_with("kick") or s in ["knee", "elbow", "stomp", "sweep"]:
			groups["tekme_diz_dirsek"] += 1
		elif s.begins_with("dodge") or s in ["slip", "parry", "block", "guard"]:
			groups["savunma_kacinma"] += 1
		elif s.begins_with("hit_") or s.begins_with("recoil"):
			groups["hasar_tepkisi"] += 1
		elif s in ["slash", "backslash", "thrust", "lunge_stab", "stab", "knife_overhead"]:
			groups["bicak"] += 1
		elif s.begins_with("reload") or s.begins_with("draw") or s == "holster" or s.begins_with("aim"):
			groups["silah"] += 1
		elif s.begins_with("getup") or s.begins_with("fall") or s.begins_with("down"):
			groups["dusme_kalkma"] += 1
		else:
			groups["diger"] += 1
	log_r("animasyon_toplam_ACTIONS", acts.size())
	log_r("animasyon_gruplari", groups)
	log_r("animasyon_hedef_100", "ulasilmadi: ACTIONS=%d (+ dort dusme varyanti + poz katmanlari); gercek mocap/Skeleton3D klipleri yok" % acts.size())

func _s_anim_play() -> void:
	var m: = HumanModel.new()
	main.add_child(m)
	m.setup_appearance({})
	var bad: = 0
	var n: = 0
	for k in HumanModel.ACTIONS.keys():
		m.play_action(str(k), 0.5)
		for i in 6:
			m.animate(0.0, 0.1)
		n += 1
		# eklem değerleri sonlu mu
		for ch in m.get_children():
			if ch is Node3D and (not is_finite((ch as Node3D).position.x) or not is_finite((ch as Node3D).rotation.x)):
				bad += 1
	m.queue_free()
	log_r("animasyon_gecis_denenen", n)
	log_r("animasyon_sonsuz_deger", bad)

# ------------------------------------------------------------------ 1v1
func _s_1v1() -> void:
	reset_player()
	var g: = spawn(Vector3(0, 0, 2.2), "", "", true)
	await wait(0.6)
	var hp0: = g.health
	var php0: = Game.health
	var seq: = ["L", "L", "H", "L", "K", "L", "L", "G"]
	var i: = 0
	var t_end: = Time.get_ticks_msec() + 14000
	while Time.get_ticks_msec() < t_end and is_instance_valid(g) and g.state not in [NPC.S.DOWN, NPC.S.DEAD, NPC.S.FLEE, NPC.S.SURRENDER]:
		close_in(g)
		face(g)
		if player.global_position.distance_to(g.global_position) < 2.0:
			player.melee._request(seq[i % seq.size()])
			i += 1
		await wait(0.28)
		Game.stamina = maxf(Game.stamina, 40.0)
	log_r("1v1_sonuc_durumu", g.state if is_instance_valid(g) else -1)
	log_r("1v1_npc_can_kaybi", snappedf(hp0 - (g.health if is_instance_valid(g) else 0.0), 0.1))
	log_r("1v1_oyuncu_can_kaybi", snappedf(php0 - Game.health, 0.1))
	log_r("1v1_vurus", player.melee.stats["vurus"])
	log_r("1v1_kombo", player.melee.stats["kombo"])
	log_r("1v1_npc_stili", CombatProgression.npc_style(g) if is_instance_valid(g) else "-")
	log_r("1v1_npc_kisilik", NpcCombatAI.personality(g) if is_instance_valid(g) else "-")
	await clear_npcs()

# ------------------------------------------------------------------ kombo ve tuşa vurma
func _bag(hp: float = 4000.0) -> GangMember:
	var g: = spawn(Vector3(0, 0, 1.5), "", "", false, hp)
	g.set_state(NPC.S.AT_PLACE)
	g._provoked_until = 0.0
	return g

func _hit_run(pattern: Callable, secs: float) -> Dictionary:
	reset_player()
	var g: = _bag()
	await wait(0.4)
	var v0: int = player.melee.stats["vurus"]
	var k0: int = player.melee.stats["kombo"]
	var dealt: = 0.0
	var t_end: = Time.get_ticks_msec() + int(secs * 1000.0)
	var k: = 0
	while Time.get_ticks_msec() < t_end:
		dealt += maxf(0.0, 4000.0 - g.health) if g.health < 4000.0 else 0.0
		g.health = 4000.0
		g.global_position = player.global_position + Vector3(0, 0, 1.4)
		g._attack_cd = 10.0
		g.stun_t = 0.0
		face(g)
		Game.stamina = 100.0
		var w: float = pattern.call(k)
		k += 1
		await wait(w)
	dealt += maxf(0.0, 4000.0 - g.health)
	var res: = {"vurus": int(player.melee.stats["vurus"]) - v0, "kombo": int(player.melee.stats["kombo"]) - k0, "hasar": snappedf(dealt, 0.1), "spam": snappedf(player.melee.combo.spam, 0.01)}
	main.remove_npc(g)
	return res

func _s_spam() -> void:
	# ritimli: L L H, kısa duraklar — kombo isabeti; tuşa vurma: 20 Hz L
	var rhythm: = ["L", "L", "L", "H", "K"]
	var r1: = await _hit_run(func(i: int) -> float:
		player.melee._request(rhythm[i % rhythm.size()])
		return 0.34, 6.0)
	var r2: = await _hit_run(func(i: int) -> float:
		player.melee._request("L")
		return 0.05, 6.0)
	log_r("kombo_ritimli", r1)
	log_r("kombo_tusa_vurma_20hz", r2)
	log_r("spam_kazanir_mi", "hayir" if float(r2["hasar"]) <= float(r1["hasar"]) else "EVET (hata)")
	log_r("kombo_sayisi_tanimli", CombatDB.lib().combos.size())

# ------------------------------------------------------------------ 1v5: saldırı sırası
func _s_1v5() -> void:
	reset_player()
	var gs: Array = []
	for i in 5:
		var a: = TAU * i / 5.0
		gs.append(spawn(Vector3(sin(a) * 4.0, 0, cos(a) * 4.0), "", "", true))
	await wait(0.4)
	var maxa: = 0
	var samples: = 0
	var t_end: = Time.get_ticks_msec() + 10000
	while Time.get_ticks_msec() < t_end:
		maxa = maxi(maxa, NpcCombatAI.attackers_on(player))
		samples += 1
		var nearest: Node3D = null
		var nd: = 99.0
		for g in gs:
			if is_instance_valid(g) and g.state not in [NPC.S.DOWN, NPC.S.DEAD]:
				var dd: float = g.global_position.distance_to(player.global_position)
				if dd < nd:
					nd = dd
					nearest = g
		if nearest != null:
			close_in(nearest)
			face(nearest)
			if nd < 2.0:
				player.melee._request(["L", "L", "H", "K"][samples % 4])
		Game.health = maxf(Game.health, 30.0)
		Game.stamina = maxf(Game.stamina, 40.0)
		await wait(0.3)
	var alive: = 0
	for g in gs:
		if is_instance_valid(g) and g.state not in [NPC.S.DOWN, NPC.S.DEAD]:
			alive += 1
	log_r("1v5_ayni_anda_en_cok_saldiran", maxa)
	log_r("1v5_sira_verilen_reddedilen", "%d / %d" % [NpcCombatAI.granted_total, NpcCombatAI.denied_total])
	log_r("1v5_ayakta_kalan", alive)
	for g in gs:
		if is_instance_valid(g):
			main.remove_npc(g)

# ------------------------------------------------------------------ bıçak
func _s_knife() -> void:
	reset_player()
	if not Game.has_item("bicak"):
		Game.add_item("bicak", 1, true)
	Game.equipped = "bicak"
	var g: = spawn(Vector3(0, 0, 2.0), "", "", true)
	await wait(0.5)
	var t_end: = Time.get_ticks_msec() + 9000
	var i: = 0
	while Time.get_ticks_msec() < t_end and is_instance_valid(g) and g.state not in [NPC.S.DOWN, NPC.S.DEAD, NPC.S.FLEE]:
		close_in(g)
		face(g)
		if player.global_position.distance_to(g.global_position) < 2.0:
			player.melee._request(["L", "L", "L", "H"][i % 4])
			i += 1
		Game.stamina = maxf(Game.stamina, 40.0)
		Game.health = maxf(Game.health, 25.0)
		await wait(0.3)
	log_r("bicak_vurus", player.melee.stats["vurus"])
	log_r("bicak_kanama_kayit", player._bleeds.size())
	log_r("bicak_dusman_durumu", g.state if is_instance_valid(g) else -1)
	log_r("bicak_dusman_can", snappedf(g.health, 0.1) if is_instance_valid(g) else 0.0)
	Game.equipped = ""
	await clear_npcs()

# ------------------------------------------------------------------ çevre
func _s_environment() -> void:
	reset_player()
	var best_dir: = Vector3.ZERO
	var best_d: = 99.0
	var space: = player.get_world_3d().direct_space_state
	for i in 16:
		var a: = TAU * i / 16.0
		var dir: = Vector3(sin(a), 0, cos(a))
		var from: = player.global_position + Vector3(0, 1.0, 0)
		var q: = PhysicsRayQueryParameters3D.create(from, from + dir * 25.0, 1 | (1 << 2))
		q.exclude = [player.get_rid()]
		var h: = space.intersect_ray(q)
		if not h.is_empty() and from.distance_to(h["position"]) < best_d and from.distance_to(h["position"]) > 2.0:
			best_d = from.distance_to(h["position"])
			best_dir = dir
	if best_dir == Vector3.ZERO:
		log_r("cevre_duvar_bulundu", false)
		return
	log_r("cevre_duvar_mesafe", snappedf(best_d, 0.1))
	var g: = spawn(best_dir * (best_d - 1.0), "", "", false)
	g.global_position = player.global_position + best_dir * (best_d - 1.0)
	await wait(0.3)
	var hp0: = g.health
	g.combat_effect({"zone": "govde", "dmg": 10.0, "attack": CombatDB.attack("shove"), "attacker": player, "dir": best_dir})
	await wait(1.0)
	log_r("cevre_duvara_carpma_hasari", snappedf(hp0 - g.health, 0.1))
	log_r("cevre_yere_dustu_mu", g._floor_t > 0.0 or g.state == NPC.S.DOWN)
	await clear_npcs()

# ------------------------------------------------------------------ ragdoll
func _s_ragdoll() -> void:
	reset_player()
	var g: = spawn(Vector3(0, 0, 2.0), "", "", false)
	g.set_state(NPC.S.AT_PLACE)
	await wait(0.3)
	var ok: = RagdollController.knock_down(g, Vector3(0, 0, 1), 5.0, 1.2)
	var y0: = g.global_position.y
	await wait(0.5)
	var down_mid: = g._floor_t > 0.0
	await wait(1.2)
	var up: = g._floor_t <= 0.0 and not g.model.knocked
	log_r("ragdoll_dustu", ok and down_mid)
	log_r("ragdoll_kalkti", up)
	log_r("ragdoll_y_sapma", snappedf(absf(g.global_position.y - y0), 0.01))
	log_r("ragdoll_hiz_sonlu", is_finite(g.velocity.length()) and g.velocity.length() < 20.0)
	# sınır: aynı anda 12 düşme; aktif ragdoll sınırı
	var many: Array = []
	for i in 12:
		var x: = spawn(Vector3(i * 1.5 - 8.0, 0, 6.0), "", "", false)
		x.set_state(NPC.S.AT_PLACE)
		many.append(x)
	for x in many:
		RagdollController.knock_down(x, Vector3.FORWARD, 4.0, 1.5)
	log_r("ragdoll_aktif_sinir", "%d (ust sinir %d)" % [RagdollController.active.size(), RagdollController.MAX_ACTIVE])
	await wait(2.2)
	for x in many:
		if is_instance_valid(x):
			main.remove_npc(x)
	# oyuncu düşüşü
	player.melee.knock_player(Vector3.BACK, 4.0, 1.0)
	await wait(0.4)
	var pd: = player._floor_t > 0.0
	await wait(1.4)
	log_r("oyuncu_dustu_ve_kalkti", pd and player._floor_t <= 0.0)
	await clear_npcs()

# ------------------------------------------------------------------ dayanıklılık / yaralanma
func _s_vitals() -> void:
	reset_player()
	var v: = player.melee.vit
	var sp0: = v.speed_mult()
	v.injure("sag_bacak", 40.0)
	v.injure("sol_bacak", 40.0)
	log_r("yaralanma_topallama", v.limping())
	log_r("yaralanma_hiz_carpani", "%s -> %s" % [snappedf(sp0, 0.01), snappedf(v.speed_mult(), 0.01)])
	v.injure("sag_kol", 45.0)
	log_r("yaralanma_nisan_dagilimi", snappedf(v.aim_spread_mult(), 0.01))
	v.injure("bas", 50.0)
	log_r("yaralanma_sersemlik", snappedf(v.dizzy, 0.01))
	v.reset()
	v.add_adrenaline(100.0)
	log_r("adrenalin_aktif", v.adrenaline_on())
	log_r("adrenalin_gelen_hasar_carpani", v.damage_taken_mult())
	var hp0: = Game.health
	for i in 12:
		player.take_hit(main.npcs[0] if main.npcs.size() > 0 else player, 12.0, false, false)
		player._stagger = 0.0
		await wait(0.05)
	log_r("adrenalin_olumsuz_degil_can_kaybi", snappedf(hp0 - Game.health, 0.1))
	v.reset()
	Game.stamina = 5.0
	v.fatigue = 0.8
	log_r("yorgun_hiz_hasar_tempo", "%s / %s / %s" % [snappedf(v.speed_mult(), 0.01), snappedf(v.damage_mult(), 0.01), snappedf(v.tempo(), 0.01)])
	reset_player()

# ------------------------------------------------------------------ 10 kişilik kavga
func _s_brawl10() -> void:
	reset_player()
	var gs: Array = []
	for i in 10:
		var a: = TAU * i / 10.0
		gs.append(spawn(Vector3(sin(a) * 6.0, 0, cos(a) * 6.0), "" if i % 3 else "sopa", "", true))
	var fs: = await frame_stats(8.0, func() -> void:
		Game.health = maxf(Game.health, 40.0)
		Game.stamina = maxf(Game.stamina, 40.0))
	log_r("kavga10_kare", fs)
	log_r("kavga10_ayni_anda_en_cok_saldiran", NpcCombatAI.attackers_on(player))
	for g in gs:
		if is_instance_valid(g):
			main.remove_npc(g)

# ------------------------------------------------------------------ 20 silahlı
func _s_firefight20() -> void:
	reset_player()
	var gs: Array = []
	for i in 20:
		var a: = TAU * i / 20.0
		gs.append(spawn(Vector3(sin(a) * 14.0, 0, cos(a) * 14.0), "", "tabanca" if i % 4 else "altipatlar", true))
	var fs: = await frame_stats(8.0, func() -> void:
		Game.health = maxf(Game.health, 40.0))
	log_r("atesli20_kare", fs)
	for g in gs:
		if is_instance_valid(g):
			main.remove_npc(g)

func _s_resources(mem0: float, obj0: float) -> void:
	await wait(1.0)
	var mem1: = Performance.get_monitor(Performance.MEMORY_STATIC)
	var obj1: = Performance.get_monitor(Performance.OBJECT_COUNT)
	log_r("bellek_MB_once_sonra", "%d -> %d" % [int(mem0 / 1048576.0), int(mem1 / 1048576.0)])
	log_r("nesne_sayisi_once_sonra", "%d -> %d" % [int(obj0), int(obj1)])
	log_r("ragdoll_aktif_son", RagdollController.active.size())
