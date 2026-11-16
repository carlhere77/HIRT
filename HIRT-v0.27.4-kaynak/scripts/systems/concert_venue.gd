class_name ConcertVenue
extends Node3D



const WEEK_DAYS: = [3, 6]
const START_HOUR: = 18.0
const END_HOUR: = 23.0
## v0.27.3: konser salonu artık kurgusal "Bulvar Orkestrası"na ait; parçalar oyunun kendi bestesi
const SETLIST: = [
	{"id": "acilis", "title": "Bulvar Açılışı"}, {"id": "mahalle", "title": "Mahalle Gecesi"}, {"id": "cay", "title": "Çay Ocağı Blues"},
	{"id": "yokus", "title": "Yokuşbaşı"}, {"id": "sokak", "title": "Sokak Lambası"}, {"id": "final", "title": "Final: Doğu Rüzgârı"},
]

var main: Node
var _body: MultiMeshInstance3D
var _left_legs: MultiMeshInstance3D
var _right_legs: MultiMeshInstance3D
var _heads: MultiMeshInstance3D
var _hair: MultiMeshInstance3D
var _detail_crowd: Node3D
var _performer: Node3D
var _stage_model: HumanModel
var _old_star_npc: NPC
var _old_star_visible: = true
var _old_star_mode: = Node.PROCESS_MODE_INHERIT
var _old_star_hidden: = false
var _track_player: AudioStreamPlayer3D
var _song_label: Label3D
var _song_index: = -1
var _count: = 0
var _active: = false
var _tick: = 0.0

func setup(owner: Node) -> void :
	main = owner
	var drunk: = DrunkFx.new()
	drunk.name = "SarhoslukEtkisi"
	owner.add_child.call_deferred(drunk)
	name = "DoguKonserSalonu"
	_create_crowd()
	_create_performer()
	_refresh(true)

static func is_concert_day(day: int = -1) -> bool:
	var d: = Game.day if day < 0 else day
	return (d - 1) % 7 in WEEK_DAYS

## v0.23.2: Konser takvimi 18–23 arası başlar; ama sahne zamanla değil şarkılarla yürür.
## Her şarkı sonuna kadar çalar, sıradaki şarkı ancak o bitince başlar. 23.00 olunca çalan şarkı
## bitene kadar solist sahnede kalır (kapanış). Sabah 04.00–18.00 arası her durumda kapanır.
static var _running: = false

static func scheduled_now() -> bool:
	return is_concert_day() and Game.day_time >= START_HOUR and Game.day_time < END_HOUR

static func is_concert_time() -> bool:
	return _running or scheduled_now()

static func next_day() -> int:
	for offset in range(1, 8):
		if is_concert_day(Game.day + offset):
			return Game.day + offset
	return Game.day + 7

func _create_crowd() -> void :
	_detail_crowd = Node3D.new()
	add_child(_detail_crowd)
	var bodies: = MultiMesh.new()
	var left_legs: = MultiMesh.new()
	var right_legs: = MultiMesh.new()
	var heads: = MultiMesh.new()
	var hairs: = MultiMesh.new()
	var body_mesh: = CapsuleMesh.new()
	body_mesh.radius = 0.29
	body_mesh.height = 0.96
	body_mesh.radial_segments = 7
	var leg_mesh: = CapsuleMesh.new()
	leg_mesh.radius = 0.13
	leg_mesh.height = 0.79
	leg_mesh.radial_segments = 6
	var head_mesh: = SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	head_mesh.radial_segments = 8
	head_mesh.rings = 4
	var hair_mesh: = SphereMesh.new()
	hair_mesh.radius = 0.225
	hair_mesh.height = 0.23
	hair_mesh.radial_segments = 8
	hair_mesh.rings = 3
	var positions: Array[Vector3] = []
	var rng: = RandomNumberGenerator.new()
	rng.seed = 20261102
	for row in 15:
		for col in 21:
			var x: = 200.0 + col * 3.6
			if x > 230.0 and x < 242.0:
				continue
			var z: = -175.5 + row * 4.0
			positions.append(Vector3(x + rng.randf_range(-0.45, 0.45), 0, z + rng.randf_range(-0.3, 0.3)))
	_count = positions.size()
	for m in [bodies, left_legs, right_legs, heads, hairs]:
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.use_colors = true
		m.instance_count = _count
		m.visible_instance_count = 0
	bodies.mesh = body_mesh
	left_legs.mesh = leg_mesh
	right_legs.mesh = leg_mesh
	heads.mesh = head_mesh
	hairs.mesh = hair_mesh
	var shirts: = [Color(0.08, 0.09, 0.12), Color(0.15, 0.22, 0.42), Color(0.48, 0.12, 0.16), Color(0.72, 0.69, 0.61), Color(0.13, 0.34, 0.24), Color(0.33, 0.22, 0.4)]
	var skins: = [Color(0.78, 0.59, 0.46), Color(0.58, 0.4, 0.3), Color(0.91, 0.72, 0.56)]
	var hair_colors: = [Color(0.035, 0.03, 0.035), Color(0.18, 0.1, 0.06), Color(0.35, 0.25, 0.17)]
	for i in _count:
		var p: = positions[i]
		bodies.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), p + Vector3(0, 1.16, 0)))
		left_legs.set_instance_transform(i, Transform3D(Basis.IDENTITY, p + Vector3(-0.13, 0.4, 0)))
		right_legs.set_instance_transform(i, Transform3D(Basis.IDENTITY, p + Vector3(0.13, 0.4, 0)))
		heads.set_instance_transform(i, Transform3D(Basis.IDENTITY, p + Vector3(0, 1.8, 0)))
		hairs.set_instance_transform(i, Transform3D(Basis.IDENTITY, p + Vector3(0, 2.02, 0)))
		bodies.set_instance_color(i, shirts[rng.randi() % shirts.size()])
		var pants: = Color(0.07, 0.08, 0.11) if i % 3 else Color(0.12, 0.17, 0.25)
		left_legs.set_instance_color(i, pants)
		right_legs.set_instance_color(i, pants)
		heads.set_instance_color(i, skins[rng.randi() % skins.size()])
		hairs.set_instance_color(i, hair_colors[rng.randi() % hair_colors.size()])
		if i < 18 or (absf(p.x - 236.0) < 10.0 and i % 3 == 0):
			var person: = HumanModel.new()
			_detail_crowd.add_child(person)
			person.position = p
			person.rotation.y = PI + rng.randf_range(-0.18, 0.18)
			person.setup_appearance({"top": shirts[i % shirts.size()], "bottom": pants, 
				"skin": skins[i % skins.size()], "hair_col": hair_colors[i % hair_colors.size()], 
				"hair": "short", "beard": i % 4 == 0, "style": "short_sleeve" if i % 2 else "shirt", 
				"height": rng.randf_range(0.94, 1.08), "build": rng.randf_range(0.9, 1.13)})
			person.set_pose("talk")
			for mesh in [bodies, left_legs, right_legs, heads, hairs]:
				mesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), p - Vector3(0, 20, 0)))
	_body = MultiMeshInstance3D.new()
	_left_legs = MultiMeshInstance3D.new()
	_right_legs = MultiMeshInstance3D.new()
	_heads = MultiMeshInstance3D.new()
	_hair = MultiMeshInstance3D.new()
	for node in [_body, _left_legs, _right_legs, _heads, _hair]:
		add_child(node)
	_body.multimesh = bodies
	_left_legs.multimesh = left_legs
	_right_legs.multimesh = right_legs
	_heads.multimesh = heads
	_hair.multimesh = hairs
	var crowd_mat: = StandardMaterial3D.new()
	crowd_mat.albedo_color = Color.WHITE
	crowd_mat.roughness = 0.88
	crowd_mat.vertex_color_use_as_albedo = true
	for node in [_body, _left_legs, _right_legs, _heads, _hair]:
		node.material_override = crowd_mat

func _create_performer() -> void :
	_old_star_npc = null
	_performer = Node3D.new()
	_performer.position = Vector3(236, 1.55, -188)
	add_child(_performer)
	_stage_model = HumanModel.new()
	_performer.add_child(_stage_model)
	_stage_model.setup_appearance({"gender": "f", "style": "coat", "hair": "long", "hair_col": Color(0.35, 0.12, 0.08),
		"skin": Color(0.86, 0.68, 0.55), "build": 0.95, "top": Color(0.55, 0.08, 0.2), "bottom": Color(0.06, 0.06, 0.08)})
	_stage_model.set_pose("talk")
	var mic: = MeshInstance3D.new()
	var cylinder: = CylinderMesh.new()
	cylinder.top_radius = 0.025
	cylinder.bottom_radius = 0.025
	cylinder.height = 1.5
	mic.mesh = cylinder
	mic.material_override = Tex.color_mat(Color(0.08, 0.08, 0.09), 0.3, 0.8)
	mic.position = Vector3(0.55, 0.75, 0.2)
	_performer.add_child(mic)
	_song_label = Label3D.new()
	_song_label.position = Vector3(0, 3.2, -17.15)
	_song_label.font_size = 78
	_song_label.pixel_size = 0.008
	_song_label.outline_size = 12
	_song_label.modulate = Color(1.0, 0.91, 0.62)
	_song_label.text = "BULVAR ORKESTRASI"
	_performer.add_child(_song_label)
	_track_player = AudioStreamPlayer3D.new()
	_track_player.bus = "Music"
	_track_player.position = Vector3(0, 3.0, 0)
	_track_player.max_distance = 140.0
	_track_player.unit_size = 17.0
	_track_player.attenuation_filter_cutoff_hz = 20500.0
	_track_player.volume_db = -5.0
	_performer.add_child(_track_player)
	_track_player.finished.connect(_on_song_finished)

func _track_folder() -> String:
	if OS.has_environment("HIRT_CONCERT_TRACKS_DIR"):
		return OS.get_environment("HIRT_CONCERT_TRACKS_DIR")
	var local: = ProjectSettings.globalize_path("res://../concert_tracks")
	if DirAccess.dir_exists_absolute(local):
		return local
	return OS.get_executable_path().get_base_dir().path_join("concert_tracks")

func _track_path(song_id: String) -> String:
	return ""   # v0.27.3: dış şarkı klasörü (concert_tracks) artık okunmuyor
	var folder: = _track_folder()
	for ext in ["mp3", "ogg"]:
		var path: = folder.path_join("%s.%s" % [song_id, ext])
		if FileAccess.file_exists(path):
			return path
	return ""

## Ses kaydı olan parçalar (SETLIST sırasıyla); kayıt yoksa boş
func _playlist() -> Array:
	var out: Array = []
	for i in SETLIST.size():
		if _track_path(SETLIST[i]["id"]) != "":
			out.append(i)
	return out

var _pl_pos: = 0
var _closing: = false

func _start_concert() -> void :
	_running = true
	_closing = false
	_pl_pos = 0
	var pl: = _playlist()
	_song_index = -1
	if pl.is_empty():
		_set_song(_song_for_hour())
	else:
		_set_song(pl[0])

func _end_concert() -> void :
	_running = false
	_closing = false
	_refresh(true)

func _on_song_finished() -> void :
	if not _running:
		return
	if not scheduled_now():
		# kapanış şarkısı bitti: solist sahneden iner
		if main.player and main.player.global_position.distance_to(Vector3(236, 0, -150)) < 120.0:
			main.hud.show_notify("Konser bitti. Bulvar Orkestrası seyirciyi selamlayıp sahneden indi.")
		_end_concert()
		return
	var pl: = _playlist()
	if pl.is_empty():
		return
	_pl_pos = (_pl_pos + 1) % pl.size()
	_song_index = -1
	_set_song(pl[_pl_pos])

func _song_for_hour() -> int:
	var progress: = (Game.day_time - START_HOUR) / (END_HOUR - START_HOUR)
	return clampi(int(floor(progress * SETLIST.size())), 0, SETLIST.size() - 1)

func _set_song(index: int) -> void :
	if index == _song_index:
		return
	_song_index = index
	_track_player.stop()
	var song: Dictionary = SETLIST[index]
	_song_label.text = "BULVAR ORKESTRASI · %s" % song["title"]
	var path: = _track_path(song["id"])
	if path == "":
		# oyunun kendi bestesi (döngü)
		var st: AudioStream = Sfx.music_stream
		if st != null and _track_player.stream != st:
			_track_player.stream = st
			_track_player.play()
		return
	var stream: AudioStream = AudioStreamMP3.load_from_file(path) if path.ends_with(".mp3") else AudioStreamOggVorbis.load_from_file(path)
	if stream == null:
		return
	_track_player.stream = stream
	_track_player.play()

func _sync_old_star(on_stage: bool) -> void :
	if not is_instance_valid(_old_star_npc):
		return
	if on_stage and not _old_star_hidden:
		_old_star_visible = _old_star_npc.visible
		_old_star_mode = _old_star_npc.process_mode
		_old_star_npc.visible = false
		_old_star_npc.process_mode = Node.PROCESS_MODE_DISABLED
		_old_star_hidden = true
	elif not on_stage and _old_star_hidden:
		_old_star_npc.visible = _old_star_visible
		_old_star_npc.process_mode = _old_star_mode
		_old_star_hidden = false

func _process(delta: float) -> void :
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.75
	_refresh()
	_security_check()
	_backstage_check()

func _refresh(force: bool = false) -> void :
	var sched: = scheduled_now()
	if sched and not _running:
		_start_concert()
	elif _running and not sched:
		var t: float = Game.day_time
		var hard_stop: bool = t >= 4.0 and t < START_HOUR
		var playing: bool = _track_player.stream != null and _track_player.playing
		if hard_stop or not playing:
			_running = false
	var now: = is_concert_time()
	if not force and now == _active:
		if now:
			_sync_old_star(true)
			if _playlist().is_empty():
				_set_song(_song_for_hour())
			elif _track_player.stream != null and not _track_player.playing and not get_tree().paused:
				_track_player.play(_track_player.get_playback_position())
		return
	_active = now
	_detail_crowd.visible = now
	_detail_crowd.process_mode = Node.PROCESS_MODE_INHERIT if now else Node.PROCESS_MODE_DISABLED
	_body.multimesh.visible_instance_count = _count if now else 0
	_left_legs.multimesh.visible_instance_count = _count if now else 0
	_right_legs.multimesh.visible_instance_count = _count if now else 0
	_heads.multimesh.visible_instance_count = _count if now else 0
	_hair.multimesh.visible_instance_count = _count if now else 0
	_performer.visible = now
	_sync_old_star(now)
	if now:
		if _song_index < 0:
			_start_concert()
	else:
		_song_index = -1
		_track_player.stop()
		_track_player.stream = null
	for lamp in get_tree().get_nodes_in_group("concert_lights"):
		lamp.visible = now

func show_schedule() -> void :
	var when : = "Konser şimdi devam ediyor; salon seyirciyle dolu. Her şarkı sonuna kadar çalınır." if is_concert_time() else "Konserler Perşembe ve Pazar 18.00'de başlar, son şarkı bitene kadar sürer. Sıradaki konser: Gün %d." % next_day()
	var titles: = PackedStringArray()
	for song in SETLIST:
		titles.append("%s – %s" % ["Bulvar Orkestrası", song["title"]])
	when += "\nRepertuvar: " + ", ".join(titles)
	if is_concert_time() and _track_player.stream == null:
		when += "\nSes kayıtları henüz eklenmedi."
	main.hud.show_dialog("Doğu Konser Salonu", when , [["Kapat", Callable()]])

func entry_talk() -> void :
	if not is_concert_time():
		main.hud.show_dialog("Konser Girişi", "Bugün konser yok. Salon, VIP odası ve tuvaletler gezilebilir. Konserler Perşembe ve Pazar 18.00–23.00.", [
			["Repertuvarı gör", func(): show_schedule()], ["Kapat", Callable()]])
		return
	if int(Game.flags.get("concert_ticket_day", -1)) == Game.day:
		main.hud.show_dialog("Güvenlik Kontrolü", "Biletin okundu. Metal dedektöründen geçip sahneye ilerleyebilirsin.", [["Kapat", Callable()]])
		return
	main.hud.show_dialog("Güvenlik Kontrolü", "Bulvar Orkestrası konseri başladı. Bilet kontrolü ve çanta taraması bu girişte.", [
		["Bilet al · 75 ₺", func():
			if Game.spend(75):
				Game.flags["concert_ticket_day"] = Game.day
				main.hud.show_notify("Bilet okundu. İyi eğlenceler!")
			else:
				main.hud.show_notify("Bilet için paran yetmiyor.")], 
		["VIP bilet al · 400 ₺ (sahne arkası)", func():
			if Game.spend(400):
				Game.flags["concert_ticket_day"] = Game.day
				Game.flags["concert_vip_day"] = Game.day
				main.hud.show_notify("VIP bilet okundu. Sahne arkasındaki VIP salonuna geçebilirsin.")
			else:
				main.hud.show_notify("VIP bilet için paran yetmiyor.")], 
		["Kapat", Callable()]])

const GUARD_NAMES: = {"1": "Güvenlik Murat", "2": "Güvenlik Efe", "3": "Güvenlik Kenan", "4": "Güvenlik Burak", "5": "Güvenlik Serkan", "6": "Güvenlik Okan",
	"7": "Özel Güvenlik Volkan", "8": "Özel Güvenlik Hakan", "9": "Özel Güvenlik Tuna", "10": "Özel Güvenlik Barış"}

func security_talk(id: String) -> void :
	var who: String = GUARD_NAMES.get(id.get_slice("_", 2), "Güvenlik")
	var message: = "Bugün konser yok. Salonun girişini ve çevresini kontrol ediyoruz." if not is_concert_time() else (
		"Biletin tamam; dedektörden geçebilirsin." if int(Game.flags.get("concert_ticket_day", -1)) == Game.day else "Konser için giriş biletini okutman gerekiyor.")
	main.hud.show_dialog(who, message, [["Bilet kontrolüne git", func(): entry_talk()], ["Kapat", Callable()]])

func chief_talk() -> void :
	var message: = "Sahne, ses, güvenlik ve VIP odası bende. Bu gece Bulvar Orkestrası sahnede." if is_concert_time() else\
	"Salon konser olmayan günlerde de açık. Sahneyi, VIP odasını ve tuvaletleri gezebilirsin."
	main.hud.show_dialog("Organizasyon Şefi Selin", message, [
		["Konser programı ve şarkılar", func(): show_schedule()], 
		["Giriş bileti", func(): entry_talk()], ["Kapat", Callable()]])

func vip_talk() -> void :
	main.hud.show_dialog("VIP Salonu · Sahne Arkası", "Sahnenin hemen arkasında: deri koltuklar, özel bar, sahneden canlı yayın ve sanatçı odası. Konser günlerinde yalnız VIP listesindekiler girer.", [["Kapat", Callable()]])

## v0.22.8: Sahne arkası (VIP) karşılaması — konser saatinde VIP salonuna giren oyuncuyu Solist Deniz karşılar
## (demo hikâyesinin 5. adımında bunu DemoStory yapar). O sırada sahnedeki solist gizlenir (sahne arası).
var _vip_host: Node3D
func _has_vip() -> bool:
	return bool(Game.flags.get("concert_vip_pass", false)) or int(Game.flags.get("concert_vip_day", -1)) == Game.day

func _in_backstage(p: Vector3) -> bool:
	return p.x > 232.0 and p.x < 282.0 and p.z < -207.0 and p.z > -219.5

func _backstage_check() -> void :
	if main.player == null:
		return
	var demo_handles: bool = main.get("demo_story") != null and main.demo_story.step() == 5 and not Game.flags.has("demo_vip_met_day")
	var greeted: bool = int(Game.flags.get("demo_vip_met_day", -1)) == Game.day
	if not is_concert_time() or demo_handles or greeted or not main.world.points.has("konser_vip_host"):
		_hide_vip_host()
		return
	var p: Vector3 = main.player.global_position
	if not _in_backstage(p):
		_hide_vip_host()
		return
	_show_vip_host()
	if p.distance_to(main.world.points["konser_vip_host"]) < 3.6 and not main.hud.dialog_open():
		var line: = "Hoş geldin kardeşim! VIP'e geçtiğine sevindim. Bu gece benim misafirimsin; bardan ne istersen benden. Birazdan tekrar sahnedeyim." if _has_vip() else "Selam! Burası sahne arkası ama madem geldin, bir merhaba diyelim. Bardan bir şey iç, keyfine bak."
		main.hud.show_dialog("Solist Deniz · VIP", line, [["Eyvallah, iyi konserler.", func():
			Game.flags["demo_vip_met_day"] = Game.day
			main.hud.show_notify("Solist Deniz sahneye döndü. VIP barında içkiler bu gece ikram.")
			_hide_vip_host()]])

## v0.22.8: Özel güvenlik — konser saatinde biletsiz biri güvenlik çizgisini geçerse dışarı çıkarılır;
## VIP olmayan biri sahne arkasına girerse salona geri gönderilir.
var _sec_cd: = 0.0
func _in_hall(p: Vector3) -> bool:
	return p.x > 190.5 and p.x < 281.5 and p.z < -104.6 and p.z > -207.0

func _security_check() -> void :
	if main.player == null or not is_concert_time() or main.player.vehicle != null:
		return
	if Time.get_ticks_msec() < _sec_cd:
		return
	var p: Vector3 = main.player.global_position
	var has_ticket: bool = int(Game.flags.get("concert_ticket_day", -1)) == Game.day
	if (_in_hall(p) or _in_backstage(p)) and not has_ticket:
		_sec_cd = Time.get_ticks_msec() + 4000
		main.player.teleport(Vector3(236.0, 0.3, -84.0), 0.0)
		main.hud.show_dialog("Özel Güvenlik", "Dur bakalım! Biletin yok. Konser alanına biletsiz girilmez; seni dışarı çıkarıyoruz. Bilet girişte, güvenlik kontrolünde satılıyor.", [
			["Bilet al", func(): entry_talk()], ["Tamam", Callable()]])
		return
	if _in_backstage(p) and not _has_vip():
		_sec_cd = Time.get_ticks_msec() + 4000
		main.player.teleport(Vector3(277.75, 0.3, -200.0), PI)
		main.hud.show_dialog("Sahne Arkası Güvenliği", "Burası VIP. Listede yoksan içeri giremezsin. VIP bilet girişte satılıyor.", [["Tamam", Callable()]])

func _show_vip_host() -> void :
	if is_instance_valid(_vip_host):
		return
	var npc: NPC = main.npc_by_id("sgenc_5")
	_vip_host = HumanModel.new()
	main.add_child(_vip_host)
	if npc != null and npc.model != null:
		_vip_host.setup_appearance(npc.model.look.duplicate(true))
	elif _stage_model:
		_vip_host.setup_appearance(_stage_model.look.duplicate(true))
	_vip_host.global_position = main.world.points["konser_vip_host"]
	_vip_host.rotation.y = PI * 0.5
	_vip_host.set_pose("talk")
	_performer.visible = false

func _hide_vip_host() -> void :
	if not is_instance_valid(_vip_host):
		return
	_vip_host.queue_free()
	_vip_host = null
	_performer.visible = is_concert_time()

## Bekleme salonunda koltuğa otur / kalk (maç izle, içki iç)
var _sitting: = false
const SIT_SPOT: = Vector3(274.0, 0.37, -125.05)
func toggle_sit() -> void :
	var pl = main.player
	if pl == null:
		return
	if not _sitting:
		_sitting = true
		pl.frozen = true
		pl.process_mode = Node.PROCESS_MODE_DISABLED
		pl.global_position = SIT_SPOT
		pl.reset_physics_interpolation()
		pl.model.process_mode = Node.PROCESS_MODE_ALWAYS
		pl.model.rotation.y = PI
		pl.model.set_pose("sit")
		main.hud.show_notify("Maçı izliyorsun. Kalkmak için tekrar etkileşim tuşuna bas.")
	else:
		_stand_up()

func _stand_up() -> void :
	var pl = main.player
	_sitting = false
	pl.model.set_pose("")
	pl.global_position = Vector3(274.0, 0.3, -127.0)
	pl.reset_physics_interpolation()
	pl.process_mode = Node.PROCESS_MODE_INHERIT
	pl.model.process_mode = Node.PROCESS_MODE_INHERIT
	pl.frozen = false

func _physics_process(delta: float) -> void :
	if _sitting and main.player and main.player.model:
		main.player.model.animate(0.0, delta)

## Sahne arkası kapısındaki güvenlik
func backstage_guard_talk() -> void :
	var vip: bool = _has_vip()
	var msg: = "VIP listesindesin, buyur geç. Orkestra içeride." if vip and is_concert_time() else (
		"VIP listesindesin. Konser günü sahne arkası açık olur." if vip else "Sahne arkası yalnız VIP listesindekilere açık.")
	main.hud.show_dialog("Sahne Arkası Güvenliği", msg, [["Kapat", Callable()]])

## Bar: içki satın al (hemen iç ya da çantaya koy). VIP barında solistin misafiri olunca konser günü içkiler ikram.
const BAR_MENU: = ["bira", "raki", "viski", "kokteyl", "ayran"]
func bar_talk(vip: bool = false) -> void :
	var treat: bool = vip and int(Game.flags.get("demo_vip_met_day", -1)) == Game.day
	var title: = "VIP Bar" if vip else "Bar"
	var intro: = ("Orkestranın misafirisin; bu gece içkiler bizden." if treat else "Ne alırsın? Kimlik sormuyoruz ama ölçüyü kaçırma.")
	var lv: float = float(Game.flags.get("sarhosluk", 0.0))
	if lv >= 0.75:
		main.hud.show_dialog(title, "Bence bu gecelik yeter, kardeşim. Bir ayran vereyim mi?", [
			["Ayran al · 8 ₺", func(): _bar_buy("ayran", true, false)], ["Kapat", Callable()]])
		return
	var ch: Array = []
	for id in BAR_MENU:
		var it: Dictionary = Game.ITEMS[id]
		var price: int = 0 if treat and id != "ayran" else int(it["fiyat"])
		ch.append(["%s · %s" % [it["ad"], ("ikram" if price == 0 else "%d ₺" % price)], func(): _bar_item(id, price, title)])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog(title, intro, ch)

func _bar_item(id: String, price: int, title: String) -> void :
	var it: Dictionary = Game.ITEMS[id]
	main.hud.show_dialog(title, "%s — %s" % [it["ad"], it.get("aciklama", "")], [
		["Hemen iç", func(): _bar_buy(id, true, price == 0, price)],
		["Çantaya koy", func(): _bar_buy(id, false, price == 0, price)],
		["Vazgeç", func(): bar_talk(title == "VIP Bar")]])

func _bar_buy(id: String, drink_now: bool, free: bool, price: int = -1) -> void :
	var it: Dictionary = Game.ITEMS[id]
	var cost: int = 0 if free else (price if price >= 0 else int(it["fiyat"]))
	if not drink_now and not Game.can_add(id):
		main.hud.show_notify("Çantan dolu.")
		return
	if cost > 0 and not Game.spend(cost, "Bar"):
		main.hud.show_notify("Paran yetmiyor.")
		return
	Game.add_item(id, 1, true)
	if drink_now:
		Game.use_item(id)
	else:
		main.hud.show_notify(it["ad"] + " çantaya kondu.")

func restroom_talk() -> void :
	main.hud.show_dialog("Konser Salonu Tuvaletleri", "Kadın ve erkek tuvaletleri, lavabolar ve kabinler konser olmayan günlerde de açık.", [["Kapat", Callable()]])
