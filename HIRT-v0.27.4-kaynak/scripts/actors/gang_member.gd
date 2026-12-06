class_name GangMember
extends NPC





var post: = Vector3.ZERO
var post_yaw: = 0.0
var zone: = ""
var detect: = 0.0
var alerted: = false
var last_known: = Vector3.INF
var is_boss: = false
var is_lookout: = false
var always_hostile: = false
var scene_hold: = false   # v0.65: karşılaşma sahnesi başlayana kadar saldırmaz
var is_gate: = false
var is_courier: = false
var _gate_talk_cd: = 0.0
var _courier_fast: = false
var territory: Node
var icon: Label3D
var _lost_t: = 0.0
var _patrol_t: = 0.0
var fixed_post: = false   # v0.94.0: diziliş noktasında sabit bekler (gezinmez), post_yaw yönüne bakar
var _patrol_target: = Vector3.ZERO
var _taunt_cd: = 8.0
var boss_id: = ""
var gun: = ""
var _gun_aim: = -1.0
var _gun_cd: = 1.0
var _search_pts: Array = []
var _srch_repath: = 0.0
var _srch_goal: = Vector3.INF
var gang: = "cakal"
var _flank_t: = 0.0
# v0.47.0: silahlı çatışma yapay zekâsı — siper, eğil-kalk-ateş, seri atış, şarjör, baskı altında kalma, kuşatma
var _cover: = Vector3.INF
var _cover_scan: = 0.0
var _peek_t: = 0.0
var _peeking: = false
var _burst_left: = 0
var _burst_cd: = 0.0
var _mag: = -1
var _reload_t: = 0.0
var _suppr: = 0.0
var _no_los_t: = 0.0
var _bark_cd: = 0.0
var _flanking: = false
var _flank_cd: = 4.0

func _ready() -> void :
	super._ready()
	faction = gang
	group = "kartallar" if gang == "kartal" else "cakallar"
	icon = Label3D.new()
	icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	icon.font_size = 64
	icon.pixel_size = 0.008
	icon.outline_size = 12
	icon.position = Vector3(0, 2.25, 0)
	icon.modulate = Color(1, 0.85, 0.2, 0)
	icon.no_depth_test = true
	add_child(icon)
	_patrol_target = post


## v0.24.3: Görev dışında sokakta dolaşan çete adamlarına saldırılamaz; onlar da saldırmaz.
## Görev hedefleri: hikâye/ekip adamları (always_hostile), yöneticiler, ulak, gözcü, görev dalgaları,
## aktif bölge savaşı ve hikâyede o çeteyle savaşın sürdüğü aşamalar.
# v0.27.4: çete üyelerinin günlük programı yok — uyku/zaman atlamasında "eve gidip" görünmez olmasınlar
# (görevde hedefin kaybolması ve "adamları temizle" görevinin takılması buradan geliyordu)
func place_now() -> void :
	if state == S.HOME:
		set_state(S.AT_PLACE)

func update_routine(force: bool = false) -> void :
	if state == S.HOME:
		set_state(S.AT_PLACE)

func mission_target() -> bool:
	if always_hostile or is_boss or is_courier or is_lookout or boss_id != "" or has_meta("squad"):
		return true
	# v0.59.1: Haydar görevinde (5) Haydar'ın 3 adamı dışındaki Çakallar (parktakiler dahil) kavgaya karışmaz
	if gang == "cakal" and main != null and main.get("missions") != null \
			and main.missions.stage() == 5 and not Game.flags.get("m5_done", false) \
			and not (territory and territory.war_zone == zone):
		return false
	if territory and territory.war_zone != "" and territory.war_zone == zone:
		return true
	if main == null or main.get("missions") == null:
		return true
	if main.missions.hostile_gang() == gang:
		return true
	var st: int = main.missions.stage()
	if gang == "kartal":
		return bool(Game.flags.get("kartal_savas", false))
	if gang == "cakal":
		return bool(Game.flags.get("savas", false)) and st < 15
	return false

var _peace_note_t: = 0.0

func _peace_notice() -> void:
	var now: = Time.get_ticks_msec() / 1000.0
	if now - _peace_note_t < 4.0:
		return
	_peace_note_t = now
	if main and main.hud:
		main.hud.show_notify("Görev dışında %s adamlarına saldıramazsın." % ("Kartal" if gang == "kartal" else "Çakal"))

## v0.27.9: Görev dışında çete adamları biz saldırmadıkça saldırmaz. Saldırılan adam ve 25 m içindeki
## aynı çetedekiler 90 sn düşman olur. Görevde: hikâye/görev adamları, yöneticiler, aktif bölge savaşı.
var _provoked_until: = 0.0
func provoke(sec: float = 90.0) -> void:
	_provoked_until = maxf(_provoked_until, Time.get_ticks_msec() / 1000.0 + sec)

func _provoke_group() -> void:
	provoke()
	if territory:
		for g in territory.members:
			if is_instance_valid(g) and g != self and g.gang == gang and g.global_position.distance_to(global_position) < 25.0:
				g.provoke()

func hostile_now() -> bool:
	if is_courier:
		return false
	if scene_hold:
		return _provoked_until > Time.get_ticks_msec() / 1000.0
	if _provoked_until > Time.get_ticks_msec() / 1000.0:
		return true
	if not mission_target():
		return false
	if has_meta("squad"):
		return true   # görev dalgası
	if territory and territory.war_zone != "" and territory.war_zone == zone:
		return true   # oyuncunun başlattığı bölge savaşı
	# v0.35.0: görev hedefi olan çete de yalnızca görev alanında (hedefin 70 m çevresi) saldırır;
	# parkta, çarşıda ya da başka bir yerde dolaşırken görev dışında kimse üstüne gelmez
	var in_area: = _in_mission_area()
	if zone == "Yokuşbaşı":
		# v0.44.4: kapı düştükten sonra da Yokuşbaşı yalnızca görev alanında ya da alarm anında saldırır
		if territory and territory.district_hostile() and (in_area or bool(Game.flags.get("yokus_alarm", false))):
			return true
		if is_gate:
			return false
		if always_hostile:
			return in_area
		return in_area and Game.zone_at(player.global_position) == "Yokuşbaşı" and not territory.player_permitted()
	if zone == "Çarşı" and Game.flags.get("carsi_bekle", false) and not always_hostile:
		return false
	if (always_hostile or is_boss or is_lookout or boss_id != "") and in_area:
		return true
	if main != null and main.get("missions") != null and main.missions.hostile_gang() == gang and in_area:
		return true
	return false   # görev dışında: biz saldırmadıkça saldırmaz

func _in_mission_area() -> bool:
	if main == null or main.get("missions") == null:
		return false
	var tg: Variant = main.missions.target
	var tp: = Vector3.INF
	if tg is Vector3:
		tp = tg
	elif tg is Node3D and is_instance_valid(tg):
		tp = (tg as Node3D).global_position
	if tp == Vector3.INF:
		return false
	return global_position.distance_to(tp) < 70.0

func _set_icon() -> void :

	if interact:
		interact.enabled = state != S.DEAD and state != S.DOWN and not alerted and not hostile_now()
	if state == S.DEAD or state == S.DOWN:
		icon.modulate.a = 0.0
	elif alerted:
		icon.text = "!"
		icon.modulate = Color(1, 0.2, 0.15, 1)
	elif detect > 0.2:
		icon.text = "?"
		icon.modulate = Color(1, 0.85, 0.2, clampf(detect + 0.3, 0, 1))
	else:
		icon.modulate.a = 0.0

func can_see(target: Node3D, rng: float) -> bool:
	var to: = target.global_position - global_position
	to.y = 0
	var d: = to.length()
	if d > rng:
		return false
	var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))

	var close_sense: bool = d < 2.5 and not (target == main.player and main.player.crouching)
	var dot: = fwd.dot(to.normalized())

	if not close_sense and dot < 0.3 and not (dot > -0.3 and d < 10.0):
		return false
	return main.has_los(global_position + Vector3(0, 1.6, 0), target.global_position + Vector3(0, 1.0 if not main.player.crouching else 0.6, 0))

func _sense() -> void :
	if MissionCutscene.running():
		detect = 0.0
		return
	_set_icon()
	if state in [S.DOWN, S.DEAD, S.DIALOG] or player == null or main == null:
		return
	# v0.44.4: görev dışında (görev alanı/dalgası/bölge savaşı yok, biz de saldırmadıysak) kavgayı bırakır
	if (alerted or state in [S.FIGHT, S.ALERT]) and not hostile_now():
		_resume()
		return
	if player.vehicle != null or player.global_position.x > 200.0:
		detect = maxf(0.0, detect - 0.3)
		return
	var interval: float = [0.25, 1.0, 3.0][lod]
	var crouch: bool = main.player.crouching
	var rng: = 27.0 if not alerted_recently() else 34.0
	if crouch:
		rng *= 0.5
	if Game.is_night():
		rng *= 0.75
	if Game.is_gun(Game.equipped) and main.player.aiming:
		rng *= 1.15
	var d: = global_position.distance_to(player.global_position)
	if not hostile_now():
		if is_courier:
			return
		if is_gate:
			_gate_talk_cd -= interval
			if d < 11.0 and can_see(player, 14.0):
				model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
				if _gate_talk_cd <= 0.0 and territory:
					_gate_talk_cd = 7.0
					say(territory.gate_line(), 3.0)
			return

		if d < 6.0 and can_see(player, 8.0):
			model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
			_taunt_cd -= interval
			# v0.76.0: yerde yatan oyuncuya ya da az önce olay olan yerde laf atmaz
			if _taunt_cd <= 0.0 and not player.down and not (main and main.events.recent_violence(global_position, 30.0, 25.0)):
				_taunt_cd = randf_range(15.0, 30.0)
				say(DialogueDB.line("cakal_laf", self), 2.5)
		return
	if state == S.FIGHT or state == S.FLEE:
		if can_see(player, 30.0):
			last_known = player.global_position
			_lost_t = 0.0
		return
	if can_see(player, rng):
		var rate: = (1.0 - d / rng) * 3.0 + 0.45
		if crouch:
			rate *= 0.45
		var fwd: = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y))
		if fwd.dot((player.global_position - global_position).normalized()) < 0.3:
			rate *= 0.5
		elif detect > 0.25:
			model.look_at_point(player.global_position + Vector3(0, 1.6, 0))
		detect += rate * interval
		last_known = player.global_position
	elif d < 7.0 and not crouch and player.velocity.length() > 4.5:
		detect += 0.6 * interval
		last_known = player.global_position
	else:
		detect = maxf(0.0, detect - 0.25 * interval)
	if detect >= 1.0 and ( not alerted or state not in [S.FIGHT, S.ALERT]):
		become_alert(player)



func _resume() -> void :
	if model:
		model.crouch = false
		model.cover_crouch = false
	if state == S.DEAD:
		return
	model.set_pose("")
	_fight_target = null
	if territory:
		territory.release_token(self)
	if hostile_now() and player != null and (always_hostile or (territory and territory.war_zone == zone)):
		alerted = true
		last_known = player.global_position
		_search_pts.clear()
		set_state(S.ALERT)
		return
	alerted = false
	detect = 0.35
	model.look_at_point(null)
	set_state(S.AT_PLACE)
	_patrol_t = 0.0

var _alert_mem: = -100.0
var _last_stand: = false
var disband: = false
func alerted_recently() -> bool:
	return Time.get_ticks_msec() / 1000.0 - _alert_mem < 90.0


func hear(pos: Vector3, source: Node3D, loud: float, kind: String = "ses") -> void :
	if state in [S.DOWN, S.DEAD, S.DIALOG] or is_courier or source == self:
		return
	if source is GangMember:
		if loud > 0.6 and source.alerted and not alerted and source.last_known != Vector3.INF and hostile_now():
			last_known = source.last_known
			set_state(S.ALERT)
		return
	var by_us: bool = source == player or (source is NPC and source.is_crew)
	var gunshot: = kind == "silah"
	if not mission_target():
		return
	if gunshot and by_us and global_position.distance_to(pos) < 35.0:
		Game.flags[gang + "_dusman"] = true
		if zone == "Çarşı" and main != null and Game.flags.get("carsi_bekle", false):
			main.missions.carsi_provoked()
	if not hostile_now():
		return
	if state == S.FIGHT:
		return
	detect += loud * (1.4 if gunshot else (0.45 if kind == "adim" else 0.9))
	last_known = pos
	model.look_at_point(pos + Vector3(0, 1.4, 0))
	if detect >= 1.0 and not alerted:
		if can_see(player, 30.0):
			become_alert(player)
		else:
			alerted = true
			say(["Bir ses geldi!", "Orada biri var!", "Kim var lan orada?"].pick_random(), 1.8)
			_search_pts.clear()
			set_state(S.ALERT)
			if territory:
				territory.alert(global_position, player, 18.0, self)

func become_alert(target: Node3D) -> void :
	_alert_mem = Time.get_ticks_msec() / 1000.0
	alerted = true
	detect = 1.0
	last_known = target.global_position
	say(DialogueDB.line("cakal_alarm", self), 2.2)
	Sfx.play_at("alarm_shout", global_position, get_parent(), -6.0, randf_range(0.9, 1.1))
	if territory:
		territory.alert(global_position, target, 28.0, self)
		if zone == "Yokuşbaşı":
			territory.raise_district_alarm("Bir Çakal seni gördü! Yokuşbaşı ayaklandı.")
	start_fight(target)
	_set_icon()

func start_fight(target: Node3D) -> void :
	_fight_target = target
	alerted = true
	_retarget_t = 0.0   # v0.80.0: kavgaya girerken hemen boştaki hedefe yönel
	set_state(S.FIGHT)
	model.set_pose("guard")
	_attack_cd = randf_range(0.4, 1.0)

var cine_look: = Vector3.INF
func _brain(delta: float) -> Vector3:
	if MissionCutscene.running() and state not in [S.DOWN, S.DEAD]:
		if cine_look != Vector3.INF:
			var dv: = cine_look - global_position
			model.rotation.y = lerp_angle(model.rotation.y, atan2(dv.x, dv.z), minf(1.0, delta * 8.0))
			model.look_at_point(cine_look + Vector3(0, 1.6, 0))
		return Vector3.ZERO
	if is_courier and state not in [S.DOWN, S.DEAD, S.DIALOG]:
		return _courier_walk(delta)
	if state in [S.FIGHT, S.ALERT] and not mission_target() and _provoked_until <= Time.get_ticks_msec() / 1000.0:
		# görev dışı: kavgayı bırakıp yerine döner
		alerted = false
		detect = 0.0
		_fight_target = null
		if territory:
			territory.release_token(self)
		set_state(S.ROUTINE)
		_set_icon()
		return Vector3.ZERO
	match state:
		S.FIGHT:
			return _gang_fight(delta)
		S.ALERT:
			return _search(delta)
		S.FLEE, S.SURRENDER:
			if disband:

				var away: = global_position - (player.global_position if player else _flee_from)
				away.y = 0
				if away.length() > 40.0 or state_t > 14.0:
					if territory:
						territory.members.erase(self)
					if main:
						main.remove_npc(self)
					return Vector3.ZERO
				return _avoid(away.normalized() * 5.5)

			if _fight_target != null and is_instance_valid(_fight_target):
				start_fight(_fight_target)
			elif player:
				start_fight(player)
			return Vector3.ZERO
		S.DOWN, S.DEAD, S.DIALOG:
			return super._brain(delta)
	return _guard_post(delta)


func _guard_post(delta: float) -> Vector3:
	_patrol_t -= delta
	if _patrol_t <= 0.0:
		_patrol_t = randf_range(5.0, 12.0)
		var rr: = 1.5 if zone == "Çarşı" else 4.0
		_patrol_target = keep_off_road(post + Vector3(randf_range( - rr, rr), 0, randf_range( - rr, rr)), post) if not is_lookout and not is_boss and not is_gate and not fixed_post else post
		if _patrol_target != post:
			_patrol_target = _clear_spot(_patrol_target)
	var to: = _patrol_target - global_position
	to.y = 0
	if to.length() > 0.6:
		return to.normalized() * 1.1
	if is_lookout or is_boss or is_gate or fixed_post:
		model.rotation.y = lerp_angle(model.rotation.y, post_yaw + sin(state_t * 0.3) * (0.25 if fixed_post else 0.6), minf(1.0, delta * 2.0))
	return Vector3.ZERO




func _clear_spot(p: Vector3) -> Vector3:
	if not is_inside_tree():
		return post
	var sp: = get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(post + Vector3(0, 1.0, 0), p + Vector3(0, 1.0, 0), 1)
	q.exclude = [get_rid()]
	var hit: = sp.intersect_ray(q)
	if not hit.is_empty():
		var hp: Vector3 = hit["position"]
		var back: = post + (Vector3(hp.x, 0, hp.z) - Vector3(post.x, 0, post.z)) * 0.7
		if Vector3(back.x, 0, back.z).distance_to(Vector3(post.x, 0, post.z)) < 0.6:
			return post
		p = Vector3(back.x, post.y, back.z)
	var cap: = CylinderShape3D.new()
	cap.radius = 0.35
	cap.height = 1.4
	var sq: = PhysicsShapeQueryParameters3D.new()
	sq.shape = cap
	sq.transform = Transform3D(Basis(), p + Vector3(0, 0.95, 0))
	sq.collision_mask = 1
	sq.exclude = [get_rid()]
	if not sp.intersect_shape(sq, 1).is_empty():
		return post
	return p


static func keep_off_road(p: Vector3, post_p: Vector3) -> Vector3:
	for rz in WorldBuilder.Z_ROADS:
		var hw: float = WorldBuilder.road_hw(rz) + 0.6
		if absf(p.z - rz) < hw and absf(post_p.z - rz) >= hw - 0.6:
			p.z = rz + signf(post_p.z - rz) * hw
	for rx in WorldBuilder.X_ROADS:
		var hw2: float = WorldBuilder.SIDE_HALF + 0.6
		if absf(p.x - rx) < hw2 and absf(post_p.x - rx) >= hw2 - 0.6:
			p.x = rx + signf(post_p.x - rx) * hw2
	return p


func _courier_walk(delta: float) -> Vector3:
	if _path.is_empty() or _path_i >= _path.size():
		if main:
			_path = main.pednav.path(global_position, main.world.points["gate"])
			_path_i = 0
	if main and global_position.distance_to(main.world.points["gate"]) < 2.5:
		if territory:
			territory.courier_escaped(self)
		return Vector3.ZERO
	return _avoid(_follow(delta, 5.2 if _courier_fast else 1.5))



func _search(delta: float) -> Vector3:
	if last_known == Vector3.INF or state_t > 24.0:
		alerted = false
		detect = 0.35
		_search_pts.clear()
		set_state(S.AT_PLACE)
		_patrol_t = 0.0
		return Vector3.ZERO
	if can_see(player, 24.0) and player.vehicle == null:
		become_alert(player)
		return Vector3.ZERO
	var to: = last_known - global_position
	to.y = 0

	if to.length() > 6.0 and main != null and main.pednav != null:
		_srch_repath -= get_physics_process_delta_time()
		if _srch_repath <= 0.0 or _srch_goal.distance_to(last_known) > 4.0 or _path.is_empty():
			_srch_repath = 3.0
			_srch_goal = last_known
			_path = main.pednav.path(global_position, last_known)
			_path_i = 0

			if _path.size() > 1 and global_position.distance_to(_path[1]) < _path[0].distance_to(_path[1]):
				_path_i = 1
		if not _path.is_empty() and _path_i < _path.size():
			return _follow(delta, 3.6)
	if to.length() < 1.5:
		if _search_pts.is_empty():
			var esc: = Vector3(player.velocity.x, 0, player.velocity.z).normalized() if player else Vector3.ZERO
			for k in 3:
				var a: = randf() * TAU
				_search_pts.append(last_known + esc * randf_range(4.0, 9.0) + Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 6.0))
			if fmod(state_t, 5.0) < 0.5:
				say(["Buralarda bir yerde...", "Saklanma, bulacağız!", "Şu köşeye bak!"].pick_random(), 1.8)
		last_known = _search_pts.pop_front()
		model.rotation.y += delta * 3.0
		return Vector3.ZERO
	return _avoid(to.normalized() * 3.4)

var _retarget_t: = 0.0

func _pick_target(cur: Node3D) -> Node3D:
	if main == null or player == null or territory == null:
		return cur
	var cands: Array = []
	if player.vehicle == null and not player.is_down() and global_position.distance_to(player.global_position) < 30.0:
		cands.append(player)
	for n in main.crew_members():
		if is_instance_valid(n) and n.is_alive() and n.state != S.DOWN and n.global_position.distance_to(global_position) < 22.0:
			cands.append(n)
	if cands.size() <= 1:
		return cands[0] if cands.size() == 1 else cur
	var best: Node3D = cur
	var best_sc: = INF
	for c in cands:
		var cnt: = 0
		for g in territory.members:
			if is_instance_valid(g) and g != self and g.state == S.FIGHT and g._fight_target == c:
				cnt += 1
		# v0.80.0: her hedefe önce bir kişi — biri boştayken aynı kişiye ikinci saldırgan binmez
		var sc: float = float(cnt) * 3.0 + global_position.distance_to(c.global_position) * 0.06
		if c == cur:
			sc -= 0.6
		if sc < best_sc:
			best_sc = sc
			best = c
	return best


func _gang_fight(delta: float) -> Vector3:
	var t: = _fight_target
	if t == null or not is_instance_valid(t) or (t is NPC and t.is_neutralized()) or (t == player and (player.vehicle != null or player.is_down())):
		if territory:
			territory.release_token(self)

		var other: Node3D = territory.nearest_threat(self) if territory else null
		if other:
			start_fight(other)
		else:
			set_state(S.ALERT)
		return Vector3.ZERO


	_retarget_t -= delta
	if _retarget_t <= 0.0:
		_retarget_t = randf_range(0.9, 1.5)
		var nt: = _pick_target(t)
		if nt != null and nt != t:
			if territory:
				territory.release_token(self)
			_fight_target = nt
			t = nt
	if t == player and not can_see(player, 30.0):
		_lost_t += delta
		if _lost_t > 6.0:
			territory.release_token(self)
			set_state(S.ALERT)
			return Vector3.ZERO
	else:
		_lost_t = 0.0
		last_known = t.global_position

	if health < 30.0 and not _last_stand:
		_last_stand = true
		say(["Daha bitmedi lan!", "Ölürüm de kaçmam!", "Gel! Gel bakalım!", "Bu kan yerde kalmaz!"].pick_random(), 2.0)
		_attack_cd = minf(_attack_cd, 0.25)

	if gun != "" and t == player and player.vehicle == null:
		var gd: = global_position.distance_to(t.global_position)
		if gd > 3.5 and gd < 30.0:
			return _gunfight(delta, gd)
		_gun_aim = -1.0
		_set_cover_pose(false)
	var has_token: bool = territory.request_token(t, self) if territory else true
	_flank_cd -= delta
	if _flank_t > 0.0:
		_flank_t -= delta
		has_token = true
	elif not has_token and t == player and _flank_cd <= 0.0:
		# v0.46.1: kuşatma — oyuncu başkasıyla uğraşırken arkasındaki boştaki adam fırsat kollayıp dalar
		var pf: = Vector3(sin(player.model.rotation.y), 0, cos(player.model.rotation.y))
		var to_me: = global_position - player.global_position
		to_me.y = 0.0
		if to_me.length() < 3.4 and pf.dot(to_me.normalized()) < -0.25 and (player.lock_target != self):
			_flank_t = 2.4
			_flank_cd = randf_range(6.0, 9.0)
			_attack_cd = minf(_attack_cd, 0.1)
			has_token = true
	if has_token:
		return _fight(delta)

	var slot: float = territory.slot_angle(self, t) if territory else 0.0
	if t == player:
		# boştakiler oyuncunun arkasına ve yanlarına yayılır (önünde sıra beklemez)
		var ring_n: = maxi(1, territory.members.filter(func(g): return is_instance_valid(g) and g.state == S.FIGHT and g._fight_target == t).size())
		var idx: = fmod(slot - float(t.get_instance_id() % 7), TAU) / TAU * ring_n
		slot = player.model.rotation.y + PI + (idx - (ring_n - 1) * 0.5) * 0.9
	var ring: = t.global_position + Vector3(sin(slot), 0, cos(slot)) * 3.0
	var to: = ring - global_position
	to.y = 0
	_face(t.global_position, delta * 2.0)
	model.look_at_point(t.global_position + Vector3(0, 1.6, 0))
	if model.pose == "" or model.pose == "talk":
		model.set_pose("guard")
	if to.length() > 0.6:
		return to.normalized() * (4.5 if to.length() > 4.0 else 2.5)
	return Vector3.ZERO

## Oyuncunun mermisi yakından geçti
func suppress(amount: float) -> void:
	_suppr = minf(1.5, _suppr + amount * 0.5)
	if _cover == Vector3.INF:
		_cover_scan = 0.0

func _bark(lines: Array) -> void:
	if _bark_cd > 0.0:
		return
	_bark_cd = randf_range(6.0, 10.0)
	say(lines.pick_random(), 1.8)

func _set_cover_pose(on: bool) -> void:
	if model.crouch != on:
		model.crouch = on
		model.cover_crouch = on

func _mag_size() -> int:
	return int(Game.ITEMS[gun].get("sarjor", 8)) if Game.ITEMS.has(gun) else 8

## Görüş hattı (duvarlar + park hâlindeki arabalar siper sayılır)
func _los(a: Vector3, b: Vector3) -> bool:
	var q: = PhysicsRayQueryParameters3D.create(a, b, 1 | (1 << 2))
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

## Siper noktası: alçakta (0,8 m) oyuncunun görüşü kapalı; ayağa kalkınca ya da 1,2 m yana çıkınca (köşe) görüş açık
var _cover_peek: = Vector3.INF
func _find_cover(from_player: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_sc: = INF
	var best_peek: = Vector3.INF
	var eye: = from_player + Vector3(0, 1.4, 0)
	for ring in [2.5, 4.5, 7.0]:
		for k in 10:
			var a: float = TAU * k / 10.0 + float(ring)
			var p: Vector3 = global_position + Vector3(sin(a), 0, cos(a)) * float(ring)
			p.y = global_position.y
			var dp: float = p.distance_to(from_player)
			if dp < 5.0 or dp > 26.0:
				continue
			if not main.has_los(global_position + Vector3(0, 0.5, 0), p + Vector3(0, 0.5, 0)):
				continue
			if _los(eye, p + Vector3(0, 0.8, 0)):
				continue   # alçakta da görünüyor: siper değil
			var peek: = p
			if not _los(eye, p + Vector3(0, 1.6, 0)):
				# alçak siper değil; köşe mi? yana 1,2 m çıkınca görüş açılıyor mu
				var side: = (from_player - p).cross(Vector3.UP).normalized()
				peek = Vector3.INF
				for sg in [1.0, -1.0]:
					var pp: Vector3 = p + side * 1.2 * sg
					if main.has_los(p + Vector3(0, 0.5, 0), pp + Vector3(0, 0.5, 0)) and _los(eye, pp + Vector3(0, 1.5, 0)):
						peek = pp
						break
				if peek == Vector3.INF:
					continue
			var sc: = global_position.distance_to(p) + absf(dp - 13.0) * 0.35
			if sc < best_sc:
				best_sc = sc
				best = p
				best_peek = peek
	_cover_peek = best_peek
	return best

func _gunfight(delta: float, gd: float) -> Vector3:
	var t: Node3D = player
	_bark_cd -= delta
	_suppr = maxf(0.0, _suppr - delta * 0.35)
	_cover_scan -= delta
	_burst_cd -= delta
	model.set_weapon(gun)
	if _mag < 0:
		_mag = _mag_size()
	var see: = can_see(player, 32.0)
	_no_los_t = 0.0 if see else _no_los_t + delta
	_face(t.global_position, delta * 3.0)
	model.look_at_point(t.global_position + Vector3(0, 1.5, 0))

	# şarjör değiştirme: siperde eğilir, savunmasız kalır
	if _reload_t > 0.0:
		_reload_t -= delta
		_set_cover_pose(_cover != Vector3.INF and global_position.distance_to(_cover) < 0.8)
		model.set_pose("")
		if _reload_t <= 0.0:
			_mag = _mag_size()
		var tw: = (_cover - global_position) if _cover != Vector3.INF else Vector3.ZERO
		tw.y = 0.0
		return _avoid(tw.normalized() * 3.5) if tw.length() > 0.7 else Vector3.ZERO

	# siper ara (yoksa ya da açığa çıktıysa)
	if _cover_scan <= 0.0:
		_cover_scan = randf_range(2.5, 4.0)
		var compromised: bool = _cover != Vector3.INF and _los(t.global_position + Vector3(0, 1.4, 0), _cover + Vector3(0, 0.8, 0))
		if _cover == Vector3.INF or compromised or _cover.distance_to(t.global_position) < 5.0:
			_cover = _find_cover(t.global_position)
			_flanking = false
	# oyuncu siperde saklanıyorsa biri kuşatmaya dolanır
	if _no_los_t > 3.0 and not _flanking and not is_boss and randf() < 0.5 * delta * 10.0:
		var away: = (global_position - t.global_position)
		away.y = 0.0
		var side: = 1.0 if randf() < 0.5 else -1.0
		var fp: = t.global_position + away.normalized().rotated(Vector3.UP, side * 1.25) * clampf(gd, 8.0, 14.0)
		if main.has_los(global_position + Vector3(0, 0.5, 0), fp + Vector3(0, 0.5, 0)):
			_cover = fp
			_cover_peek = fp
			_flanking = true
			_bark(["Ben yandan dolanıyorum!", "Sağdan sarın şunu!", "Siperden çıkarın onu!"])

	var at_cover: bool = _cover != Vector3.INF and (global_position.distance_to(_cover) < 0.8 or (_peeking and _cover_peek != Vector3.INF and global_position.distance_to(_cover_peek) < 1.0))
	if _cover != Vector3.INF and not at_cover:
		# sipere koş (koşarken ara sıra kör atış)
		_set_cover_pose(false)
		_peeking = false
		var to: = _cover - global_position
		to.y = 0.0
		if see and _burst_cd <= 0.0 and _mag > 0 and randf() < 0.15:
			_burst_cd = 1.2
			_shoot(0.35)
		model.set_pose("")
		return _avoid(to.normalized() * (5.0 if _suppr > 0.4 else 4.2))

	if at_cover:
		if _flanking:
			_flanking = false
			_cover_scan = 0.0
		# eğil – kalk – seri atış döngüsü; baskı altındaysa başını kaldırmaz
		_peek_t -= delta
		if _peek_t <= 0.0:
			_peeking = not _peeking and _suppr < 0.7
			_peek_t = randf_range(1.3, 2.0) if _peeking else randf_range(1.0, 2.2) + _suppr * 1.5
			if _peeking:
				_gun_aim = 0.0
				_burst_left = (randi_range(2, 4) if bool(Game.ITEMS[gun].get("otomatik", false)) else randi_range(1, 2))
		var corner: bool = _cover_peek != Vector3.INF and _cover_peek.distance_to(_cover) > 0.5
		_set_cover_pose(not _peeking and not corner)
		if not _peeking:
			model.set_pose("")
			return Vector3.ZERO
		if corner and global_position.distance_to(_cover_peek) > 0.4:
			var tp: = _cover_peek - global_position
			tp.y = 0.0
			return tp.normalized() * 3.0
	else:
		# siper yok: yana adımlayarak çatış
		_set_cover_pose(false)
		if _gun_aim < 0.0 and _burst_cd <= 0.0:
			_gun_aim = 0.0
			_burst_left = randi_range(1, 3)

	if not see:
		model.set_pose("")
		return Vector3.ZERO if at_cover else t.global_position.direction_to(global_position).rotated(Vector3.UP, PI * 0.5) * 1.5 * sin(state_t)
	model.set_pose("aim")
	if _gun_aim >= 0.0:
		_gun_aim += delta
		if _gun_aim > 0.45 and _burst_left > 0 and _burst_cd <= 0.0:
			_shoot(0.74)
			_burst_left -= 1
			_burst_cd = maxf(0.16, float(Game.ITEMS[gun].get("atis", 0.3)))
			if _burst_left <= 0:
				_gun_aim = -1.0
				_burst_cd = randf_range(0.9, 1.6)
				if at_cover:
					_peek_t = minf(_peek_t, 0.25)
		if _mag <= 0:
			_reload_t = 2.0
			_gun_aim = -1.0
			_bark(["Şarjör değiştiriyorum!", "Mermim bitti, kollayın!", "Doldururken örtün beni!"])
	if at_cover:
		return Vector3.ZERO
	return t.global_position.direction_to(global_position).rotated(Vector3.UP, PI * 0.5) * 1.4 * sin(state_t * 0.9)

func _shoot(acc_base: float) -> void:
	var gw: Dictionary = Game.ITEMS[gun]
	var acc: = acc_base * (1.0 - clampf(_suppr, 0.0, 1.0) * 0.45)
	if _burst_left < 2:
		acc *= 0.9   # seri atışın sonları dağılır
	npc_fire(player, gun, acc, float(gw["hasar"]) * 0.45)
	_mag -= 1

func take_hit(attacker: Node3D, dmg: float, heavy: bool, lethal: bool = false) -> void :
	if state in [S.DEAD, S.DOWN]:
		return
	if is_courier:
		health -= dmg
		Sfx.play_at("punch", global_position + Vector3(0, 1.3, 0), get_parent(), -2.0)
		_hit_fx(attacker, dmg, heavy, lethal)
		if health <= 0.0:
			health = 0.0
			if lethal:
				die(attacker)
			else:
				knock_out(attacker)
		elif not _courier_fast:
			_courier_fast = true
			say("İmdat! Çakallar, kapıyı açın!", 2.0)
		return
	if (attacker == player or (attacker is NPC and attacker.is_crew)) and not mission_target():
		if attacker == player:
			_peace_notice()
		return
	if attacker == player or (attacker is NPC and attacker.is_crew):
		_provoke_group()
	if zone == "Çarşı" and main != null and Game.flags.get("carsi_bekle", false) and (attacker == player or (attacker is NPC and attacker.is_crew)):
		main.missions.carsi_provoked()
	var was_aware: = alerted
	var was_block: = is_blocking()
	if was_block:
		dmg *= 0.3
	health -= dmg
	_poise_hit(attacker, dmg, heavy, was_block)
	Sfx.play_at("stab" if lethal and dmg > 25 else "punch", global_position + Vector3(0, 1.3, 0), get_parent(), -2.0, randf_range(0.85, 1.15))
	_hit_fx(attacker, dmg, heavy, lethal)
	_knock = ((global_position - attacker.global_position) * Vector3(1, 0, 1)).normalized() * (4.0 if heavy else 2.0)
	_windup = -1.0
	if health <= 0.0:
		health = 0.0
		if lethal:
			die(attacker)
		else:
			knock_out(attacker)
		return
	detect = 1.0
	if not was_aware:
		become_alert(attacker)
	elif state != S.FIGHT:
		start_fight(attacker)

func knock_out(attacker: Node3D) -> void :
	_end_floor_timer()   # v0.74.0: yerdeyken bayılan çete üyesi düşme sayacı bitince ayağa dikilip havada donuyordu
	if territory:
		territory.release_token(self)
	set_state(S.DOWN)
	model.set_pose("")
	model.set_knocked(true)
	collision_layer = 0
	alerted = false
	_set_icon()
	if territory:
		territory.on_member_down(self, attacker)

func die(killer: Node3D) -> void :
	if boss_id != "":

		health = 0.0
		if main and main.fx:
			main.fx.pool(global_position, 1.0)
		knock_out(killer)
		return
	if territory:
		territory.release_token(self)
	alerted = false
	super.die(killer)
	_set_icon()
	if territory:
		territory.on_member_down(self, killer)

func witness(e: Dictionary) -> void :
	if state in [S.DOWN, S.DEAD] or e.get("actor") == self:
		return
	if not mission_target():
		return
	var d: = global_position.distance_to(e["pos"])
	var victim = e.get("victim")
	var quiet: bool = e.get("quiet", false)
	if quiet and d > 8.0:
		return
	var same_gang: bool = victim is GangMember and victim.gang == gang
	if d < 22.0 and (same_gang or e["type"] in ["cinayet", "kavga", "nakavt"]):
		if hostile_now() or same_gang:
			Game.flags[gang + "_dusman"] = true
			if not alerted:
				become_alert(e["actor"] if e["actor"] != null else player)
