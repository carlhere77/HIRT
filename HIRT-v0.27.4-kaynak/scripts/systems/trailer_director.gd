class_name TrailerDirector
extends Node
## HIRT Trailer Director (v0.70.0)
## Oyunu `-- --trailer` argümanıyla açınca: kayıt dosyalarına dokunmadan yeni bir oyun açar, HUD'u gizler,
## sırayla sinematik çekimleri (kamera yolu + sahne kurulumu + yavaş çekim + sarsıntı + ışık) oynatır,
## her çekimin başlangıç/bitiş karesini user://fragman/timeline.json dosyasına yazar ve oyunu kapatır.
## Godot'nun Movie Maker modu (--write-movie) ile birlikte çalıştırılınca kayıt kare kare, sabit FPS ile alınır.
## Çekim listesi veri odaklıdır: TrailerShots.list() içindeki sözlükler (yeni çekim = yeni sözlük).

const OUT_DIR: = "user://fragman"

var main: Node
var active: = false
var cam: Camera3D
var shots: Array = []
var only: = ""                 # --trailer-shot=ad : yalnızca o çekim (test)
var stills: = false            # --trailer-stills : her çekimin ortasından bir kare kaydet (hızlı kontrol)
var timeline: Array = []
var _shake: = 0.0
var _shake_t: = 0.0
var walk: Dictionary = {}      # HumanModel -> yürüme hızı (m/s)
var anim: Array = []           # elle oynatılan modeller
var spawned: Array = []        # çekim sonunda silinecek düğümler
var frozen: Array = []         # çekim boyunca dondurulan düğümler
var cur: Dictionary = {}
var _base_exposure: = 1.0
var _movie: = "--write-movie" in OS.get_cmdline_args()
var dikey: = false              # --trailer-dikey : 9:16 dikey kayıt (TikTok/Shorts); kadraj genişliğe göre kurulur
# v0.90.1: --trailer-cikti=GxY : pencere boyutundan bağımsız kayıt. Sahne ayrı bir SubViewport'ta istenen çözünürlükte
# (1920x1080, 3840x2160, 1080x1920…) çizilir ve her kare JPG olarak user://fragman/<klasör>/ altına yazılır.
# Pencere ekrandan büyük açılamadığı için (4K / dikey) Movie Maker yerine bu yol kullanılır. --fixed-fps ile birlikte çalışır.
var cap_size: = Vector2i.ZERO
var cap_dir: = ""
var cap_n: = 0
var capturing: = false
var sv: SubViewport
var t: = 0.0                   # çekim içi gerçek (kamera) zamanı
var gt: = 0.0                  # çekim içi oyun zamanı (yavaş çekimden etkilenir)

static func requested() -> bool:
	return "--trailer" in OS.get_cmdline_user_args() or Engine.has_meta("hirt_trailer_req")

static func is_on() -> bool:
	return Engine.has_meta("hirt_trailer")

func start(m: Node) -> void:
	main = m
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--trailer-shot="):
			only = a.get_slice("=", 1)
		if a == "--trailer-stills":
			stills = true
		if a == "--trailer-dikey":
			dikey = true
		if a.begins_with("--trailer-cikti="):
			var wh: = a.get_slice("=", 1).split("x")
			if wh.size() == 2:
				cap_size = Vector2i(int(wh[0]), int(wh[1]))
		if a.begins_with("--trailer-klasor="):
			cap_dir = a.get_slice("=", 1)
	if cap_size != Vector2i.ZERO:
		_movie = true                 # sabit kare hızı (--fixed-fps) varsayılır: çekim süreleri kare-kesin
		if cap_dir == "":
			cap_dir = "kareler_dikey" if dikey else "kareler"
	Engine.set_meta("hirt_trailer", true)      # kayıt yazılmaz, sohbet balonu çıkmaz, müzik çalmaz
	Settings.set_v("intro_cine", false, false)
	print("TRAILER_BOOT bekleniyor %d ms" % Time.get_ticks_msec())
	await _boot_new_game()
	print("TRAILER_BOOT oyun basladi %d ms" % Time.get_ticks_msec())
	if _movie:
		_movie_fps()   # kare hızını zaman ölçeği 1 iken önbelleğe al
	_prepare()
	shots = TrailerShots.list()
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	for s in shots:
		if only != "" and not (str(s["id"]) in only.split(",")):
			continue
		var rec: = {"id": s["id"], "start_frame": Engine.get_frames_drawn(), "dur": float(s["dur"])}
		rec["kare_bas"] = cap_n
		await _run_shot(s)
		capturing = false
		rec["end_frame"] = Engine.get_frames_drawn()
		rec["kare_son"] = cap_n
		timeline.append(rec)
		print("TRAILER_SHOT ", rec)
	_write_timeline()
	print("TRAILER_DONE")
	Engine.time_scale = 1.0
	await get_tree().process_frame
	get_tree().quit()

func _boot_new_game() -> void:
	var t0: = Time.get_ticks_msec()
	while main.get("menus") == null or main.loading != null or main.menus.fade.color.a > 0.05:
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > 900000:
			break
	print("TRAILER_BOOT lobi hazir %d ms" % Time.get_ticks_msec())
	if not main._started:
		main._on_menu_request("new_game", null)
	while not (main._started and main.menus.fade.color.a <= 0.01):
		await get_tree().process_frame
	for i in 30:
		await get_tree().process_frame

func _prepare() -> void:
	active = true
	Game.set_meta("trailer_god", true)
	Game.wanted = 0
	if main.phone.is_open():
		main.phone.close()
	get_tree().paused = false
	for c in main.get_children():
		if c is CanvasLayer:
			(c as CanvasLayer).visible = false
	cam = Camera3D.new()
	cam.name = "FragmanKamera"
	main.add_child(cam)
	cam.current = true
	cam.near = 0.05
	cam.far = 900.0
	if cap_size != Vector2i.ZERO:
		var mv: = get_viewport()
		sv = SubViewport.new()
		sv.name = "FragmanKayit"
		sv.size = cap_size
		sv.world_3d = mv.world_3d
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		sv.msaa_3d = mv.msaa_3d if mv.msaa_3d != Viewport.MSAA_DISABLED else Viewport.MSAA_4X
		sv.screen_space_aa = mv.screen_space_aa
		sv.use_taa = mv.use_taa
		sv.use_debanding = true
		sv.positional_shadow_atlas_size = maxi(mv.positional_shadow_atlas_size, 4096)
		add_child(sv)
		cam.reparent(sv, false)
		cam.current = true
		var d: = ProjectSettings.globalize_path(OUT_DIR + "/" + cap_dir)
		DirAccess.make_dir_recursive_absolute(d)
		for f in DirAccess.get_files_at(d):
			DirAccess.remove_absolute(d + "/" + f)
		RenderingServer.frame_post_draw.connect(_save_frame)
		print("TRAILER_CAPTURE %s -> %s" % [str(cap_size), d])
	if dikey:
		# v0.90.0: dikey kayıt — yatay görüntü ortadan kesilmez; kamera genişliğe göre açılır, kadraj yukarı-aşağı uzar.
		# Çekim başına "cam_dikey" anahtarı varsa o kamera yolu kullanılır.
		cam.keep_aspect = Camera3D.KEEP_WIDTH
	# sinematik renk: hafif kontrast + doygunluk, yumuşak parlama
	var env: Environment = main.env
	if env != null:
		_base_exposure = env.tonemap_exposure
		env.adjustment_enabled = true
		env.adjustment_contrast = 1.08
		env.adjustment_saturation = 1.12
		env.adjustment_brightness = 1.0
		env.glow_enabled = true
		env.glow_intensity = 0.9
		env.glow_bloom = 0.08
	main.player.frozen = true

# fragmana girmemesi gereken oyun arayüzü öğeleri: hedef işareti ışını, isim/görev etiketleri, konuşma balonları
const HIDE_LAYER: = 1 << 19
func _scrub() -> void:
	if main.hud != null and main.hud.get("minimap") != null:
		main.hud.minimap.waypoint = Vector3.INF
	# görev işaretleri ve hedef ışını fragman kamerasının görmediği katmana alınır (görünürlükleri oyunca değişse bile)
	var hidden: Array = [main.get("_wp_beam")]
	for sys in [main.get("missions"), main.get("side")]:
		if sys != null and is_instance_valid(sys):
			hidden.append(sys.get("marker"))
	for h in hidden:
		if h != null and is_instance_valid(h) and h is VisualInstance3D:
			(h as VisualInstance3D).layers = HIDE_LAYER
	if cam != null:
		cam.cull_mask = cam.cull_mask & ~HIDE_LAYER
	for l in main.find_children("*", "Label3D", true, false):
		var lb: = l as Label3D
		if lb.billboard != BaseMaterial3D.BILLBOARD_DISABLED:
			lb.visible = false

# ---------------------------------------------------------------- çekim akışı
func _run_shot(s: Dictionary) -> void:
	_cleanup()
	cur = s
	t = 0.0
	gt = 0.0
	_shake = float(s.get("shake", 0.0))
	Engine.time_scale = 1.0
	if s.has("hour"):
		set_hour(float(s["hour"]))
	if main.env != null:
		main.env.tonemap_exposure = _base_exposure * float(s.get("exposure", 1.0))
	if main.phone.is_open():
		main.phone.close()
	var cl: Array = s.get("clear", [])   # [merkez, yarıçap]: kadrajı bozan trafik/park arabalarını kaldır
	if cl.size() == 2:
		clear_cars(cl[0], float(cl[1]))
		if bool(s.get("clear_npc", false)):
			clear_npcs(cl[0], float(cl[1]))
	var setup: Callable = s.get("setup", Callable())
	if setup.is_valid():
		await setup.call(self)
	_scrub()
	_apply_cam(0.0)
	capturing = sv != null
	var dur: float = float(s["dur"])
	var shot_still: = false
	var scrubbed: = false
	while t < dur:
		await get_tree().process_frame
		if not scrubbed and t > dur * 0.4:
			scrubbed = true
			_scrub()
		var real_dt: float = get_process_delta_time() / maxf(Engine.time_scale, 0.001)
		if _movie:
			real_dt = 1.0 / float(_movie_fps())   # Movie Maker: her kare = 1/fps gerçek saniye (çekim süreleri kare-kesin)
		t += real_dt
		gt += get_process_delta_time()
		var sm: Array = s.get("slow", [])     # [başlangıç, bitiş, ölçek]
		Engine.time_scale = float(sm[2]) if sm.size() == 3 and t >= float(sm[0]) and t < float(sm[1]) else 1.0
		var upd: Callable = s.get("update", Callable())
		if upd.is_valid():
			upd.call(self, t)
		for m in anim:
			if is_instance_valid(m):
				(m as HumanModel).animate(float(walk.get(m, 0.0)), get_process_delta_time())
		_apply_cam(clampf(t / dur, 0.0, 1.0))
		if stills and not shot_still and t >= dur * 0.55:
			shot_still = true
			var dir: = ProjectSettings.globalize_path(OUT_DIR)
			(sv if sv != null else get_viewport()).get_texture().get_image().save_png(dir + "/kare_%s.png" % str(s["id"]))
	Engine.time_scale = 1.0

func _cleanup() -> void:
	for n in spawned:
		if is_instance_valid(n):
			if n is Car:
				CarSeats.release_all(n)
				main.remove_car(n)
			else:
				(n as Node).queue_free()
	spawned.clear()
	for n in frozen:
		if is_instance_valid(n):
			(n as Node).process_mode = Node.PROCESS_MODE_INHERIT
	frozen.clear()
	for n in _hidden_npcs:
		if is_instance_valid(n):
			(n as Node3D).visible = true
			(n as Node).process_mode = Node.PROCESS_MODE_INHERIT
	_hidden_npcs.clear()
	anim.clear()
	walk.clear()
	if main.player.vehicle == null:
		main.player.visible = true

# ---------------------------------------------------------------- kamera
## cam anahtarları: [[u, konum, bakış, fov], ...]  (u: 0..1 çekim içi oran). Konumlar Catmull-Rom ile,
## geçişler yumuşak hızlanma/yavaşlama ile. "follow" verilirse konum/bakış o düğüme göre (göreli) hesaplanır.
func _apply_cam(u: float) -> void:
	var keys: Array = cur.get("cam_dikey", cur.get("cam", [])) if dikey else cur.get("cam", [])
	if keys.is_empty():
		return
	var e: = u * u * (3.0 - 2.0 * u) if bool(cur.get("ease", true)) else u
	var i: = 0
	while i < keys.size() - 2 and e > float(keys[i + 1][0]):
		i += 1
	var k0: Array = keys[i]
	var k1: Array = keys[mini(i + 1, keys.size() - 1)]
	var span: = maxf(0.0001, float(k1[0]) - float(k0[0]))
	var lu: = clampf((e - float(k0[0])) / span, 0.0, 1.0)
	var kp: Array = keys[maxi(i - 1, 0)]
	var kn: Array = keys[mini(i + 2, keys.size() - 1)]
	var pos: Vector3 = _cr(kp[1], k0[1], k1[1], kn[1], lu)
	var look: Vector3 = (k0[2] as Vector3).lerp(k1[2], lu)
	var fov: float = lerpf(float(k0[3]) if k0.size() > 3 else 55.0, float(k1[3]) if k1.size() > 3 else 55.0, lu)
	var fol: Node3D = cur.get("follow_node", null)
	if fol != null and is_instance_valid(fol):
		var b: = Basis(Vector3.UP, fol.global_rotation.y if fol.get("model") == null else (fol.model as Node3D).global_rotation.y)
		if not bool(cur.get("follow_yaw", true)):
			b = Basis()   # yalnız konumu takip et, kamera yönü dünya eksenlerinde sabit (dönüşlerde savrulmaz)
		var o: = fol.global_position
		pos = o + b * pos
		look = o + b * look
	var ln: Node3D = cur.get("look_node", null)
	if ln != null and is_instance_valid(ln):
		look = ln.global_position + (k0[2] as Vector3).lerp(k1[2], lu)   # bakış = düğüm + göreli ofset (kamera sabit, hedefi çevirerek izler)
	# el kamerası titremesi + darbe sarsıntısı
	_shake_t += get_process_delta_time() / maxf(Engine.time_scale, 0.001)
	var hand: = float(cur.get("handheld", 0.02))
	var amp: = hand + _shake
	var off: = Vector3(sin(_shake_t * 1.7) * 0.6 + sin(_shake_t * 4.3) * 0.25, sin(_shake_t * 2.3) * 0.5 + sin(_shake_t * 5.9) * 0.2, 0.0) * amp
	_shake = move_toward(_shake, float(cur.get("shake", 0.0)), get_process_delta_time() * 0.6)
	cam.global_position = pos
	if pos.distance_to(look) > 0.01:
		cam.look_at(look + off, Vector3.UP)
	cam.fov = fov

func _cr(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, u: float) -> Vector3:
	var u2: = u * u
	var u3: = u2 * u
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * u + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3)

func kick(a: float) -> void:
	_shake = maxf(_shake, a)

# ---------------------------------------------------------------- yardımcılar (çekim betikleri kullanır)
func set_hour(h: float) -> void:
	Game.day_time = h
	main._sky_t = 0.0
	main._update_day(0.0)

func freeze(n: Node) -> void:
	if n == null or not is_instance_valid(n):
		return
	n.process_mode = Node.PROCESS_MODE_DISABLED
	frozen.append(n)
	if n.get("model") is HumanModel:
		var m: HumanModel = n.get("model")
		m.process_mode = Node.PROCESS_MODE_ALWAYS
		m.use_impostor(false)
		m.imp_frozen = false
		anim.append(m)

func place(n: Node3D, p: Vector3, yaw: float) -> void:
	p.y = ground(p)
	n.global_position = p
	if n.get("model") != null:
		(n.model as Node3D).rotation.y = yaw
	n.reset_physics_interpolation()

func ground(p: Vector3) -> float:
	var rq: = PhysicsRayQueryParameters3D.create(p + Vector3(0, 3.0, 0), p - Vector3(0, 6.0, 0), 1)
	var hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(rq)
	return (hit["position"] as Vector3).y if not hit.is_empty() else p.y

func actor(look: Dictionary, p: Vector3, yaw: float) -> HumanModel:
	var m: = HumanModel.new()
	main.add_child(m)
	m.setup_appearance(look)
	p.y = ground(p)
	m.global_position = p
	m.rotation.y = yaw
	anim.append(m)
	spawned.append(m)
	return m

var _hidden_npcs: Array = []
## kadraja yürüyüp giren yayaları (ve kedileri) çekim süresince gizler
func clear_npcs(center: Vector3, radius: float) -> void:
	for n in main.npcs + main.cats:
		if not is_instance_valid(n) or not (n as Node3D).visible or spawned.has(n):
			continue
		if (n as Node3D).global_position.distance_to(center) < radius:
			(n as Node3D).visible = false
			(n as Node).process_mode = Node.PROCESS_MODE_DISABLED
			_hidden_npcs.append(n)

func clear_cars(center: Vector3, radius: float) -> void:
	for c in main.cars.duplicate():
		if not is_instance_valid(c) or spawned.has(c) or c == main.get("_own_car"):
			continue
		if (c as Car).mode in [Car.Mode.TRAFFIC, Car.Mode.PARKED] and (c as Node3D).global_position.distance_to(center) < radius:
			main.remove_car(c)

func car(p: Vector3, yaw: float, kind: String, col: Color, model: String) -> Car:
	var c: Car = main.spawn_car(p, yaw, kind, col, "", model)
	spawned.append(c)
	return c

## Arabayı kinematik sürer (yol üstünde verilen konuma), tekerlekleri döndürür
func drive(c: Car, at: Vector3, yaw: float) -> void:
	if c == null or not is_instance_valid(c):
		return
	var prev: = c.global_position
	at.y = ground(at) + 0.015
	c.global_position = at
	c.rotation.y = yaw
	var travel: = at.distance_to(prev)
	for pair in c._wheel_spin:
		(pair[0] as Node3D).rotation.x -= travel / c._wheel_r * float(pair[1])

## Polis arabası tepe lambası + siren (kinematik çekimlerde araba AI'sı kapalı olduğu için elle)
func siren(c: Car, on: bool) -> void:
	if c == null or not is_instance_valid(c):
		return
	c.chasing = on
	var ph: = int(Time.get_ticks_msec() / 160.0) % 2 == 0 if not Engine.has_meta("movie") else int(gt * 6.0) % 2 == 0
	if c._light_r:
		c._light_r.material_override.emission_enabled = true
		c._light_r.material_override.emission = Color(1, 0.1, 0.1)
		c._light_r.material_override.emission_energy_multiplier = 5.0 if on and ph else 0.0
		c._light_b.material_override.emission_enabled = true
		c._light_b.material_override.emission = Color(0.1, 0.3, 1)
		c._light_b.material_override.emission_energy_multiplier = 5.0 if on and not ph else 0.0
	if c._siren_light:
		c._siren_light.light_energy = 3.0 if on else 0.0
		c._siren_light.light_color = Color(1, 0.1, 0.1) if ph else Color(0.1, 0.3, 1)
	if c._siren_player:
		if on and not c._siren_player.playing:
			c._siren_player.play()
		elif not on and c._siren_player.playing:
			c._siren_player.stop()

## Sinematik atış: namlu alevi, iz mermisi, kovan, isabet, ses
func shoot(from_m: HumanModel, aim: Vector3, vol: float = -4.0) -> void:
	if from_m == null or not is_instance_valid(from_m):
		return
	var from: Vector3 = from_m.muzzle_pos() if from_m.has_method("muzzle_pos") else from_m.global_position + Vector3(0, 1.4, 0)
	from_m.play_action("recoil", 0.18)
	aim += Vector3(randf_range(-0.2, 0.2), randf_range(-0.1, 0.15), randf_range(-0.2, 0.2))
	var dirv: = (aim - from).normalized()
	var rq: = PhysicsRayQueryParameters3D.create(from, from + dirv * 40.0, 1)
	var hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(rq)
	var tgt: Vector3 = hit["position"] if not hit.is_empty() else from + dirv * 40.0
	main.fx.muzzle(from, false)
	main.fx.tracer(from, tgt)
	if main.fx.has_method("shell"):
		main.fx.shell(from - dirv * 0.1, dirv.cross(Vector3.UP).normalized(), from.y - 1.4)
	if not hit.is_empty():
		main.fx.impact(tgt, hit["normal"], randf() < 0.35)
	Sfx.play("pistol", vol)
	kick(0.03)

func hide_player() -> void:
	main.player.visible = false
	main.player.global_position = Vector3(0, 0.2, 95.0)

var _fps_cache: = 0
## Movie Maker kare hızı: --fixed-fps motor tarafından tüketildiği için kare süresinden hesaplanır (zaman ölçeği 1 iken)
func _movie_fps() -> int:
	if _fps_cache > 0:
		return _fps_cache
	var dt: = get_process_delta_time()
	if dt > 0.0 and absf(Engine.time_scale - 1.0) < 0.001:
		_fps_cache = clampi(int(round(1.0 / dt)), 10, 240)
		return _fps_cache
	return 60

func _save_frame() -> void:
	if not capturing or sv == null:
		return
	var img: = sv.get_texture().get_image()
	if img == null:
		return
	img.save_jpg(ProjectSettings.globalize_path(OUT_DIR + "/" + cap_dir) + "/%05d.jpg" % cap_n, 0.95)
	cap_n += 1

func _write_timeline() -> void:
	var f: = FileAccess.open(OUT_DIR + "/timeline.json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"kare_hizi": _movie_fps(), "mutlak_kare": true, "cozunurluk": [cap_size.x, cap_size.y], "klasor": cap_dir, "shots": timeline}, "  "))
