extends Node3D
const ConcertScene = preload("res://scripts/systems/concert_venue.gd")
const DemoStoryScene = preload("res://scripts/systems/demo_story.gd")



var world: WorldBuilder
var pednav: PedNav
var player: Player
var cam: CameraRig
var cutscene: MissionCutscene
var intro: StoryIntro
var notebook: NotebookIntro
var phone: PhoneUI
var ezan_alarm: EzanAlarm
var crew_talk: CrewTalk
var computer: RoomComputer
var sanayi: SanayiSystem
var loading: LoadingScreen
var _boot_progress_base: = 0.0
var hud: HUD
var menus: Menus
var missions: MissionManager
var demo_story: Node
var events: WorldEvents
var police: PoliceSystem
var social: Social
var neighborhood: Neighborhood
var cami: CamiSystem
var _fog_base: = 0.0035
var territory: Territory
var inventory_panel: InventoryPanel
var south: SouthDistrict
var relations: RelationsPanel
var debug: DebugOverlay
var menu_cam: Camera3D
var sun: DirectionalLight3D
var env: Environment
var sky_mat: ShaderMaterial
var sky: Sky
var _sky_t: = 0.0
var _lights_on: = true
var _story_anchor_t: = 0.0
var side: SideMissions
var family: Family
var fx: CombatFX
var trailer: Node = null
var realestate: RealEstate
var business: Business
var rivals: Node
var gym: Node
var wheel: WeaponWheel
var _holster_sel: = -1
var street_shops: StreetShops
var car_dealer: CarDealer
var car_mods: CarMods
var estate_guards: EstateGuards
var arsa_builds: ArsaBuilds
var kids: KidsPlay
var club_houses: ClubHouses
var sahilkent: Sahilkent   # v0.86.0: Sahilkent kontrol noktası
var lunapark: Lunapark     # v0.91.0: HIRT Lunapark (binilebilir aletler)
var sea: Sea
var school: SchoolLife
var auction: AuctionHouse
var concert: Node3D
var hospital: Hospital
var hirtiye: HirtiyeSystem
var station: PoliceStation
var _sky_last: = Vector2(-1, -1)
var _cloud_off: = Vector2.ZERO

var cars: Array = []
var npcs: Array = []
var cats: Array = []
var _seat_owner: Dictionary = {}
var _name_tags: Array = []
var _own_car: Car = null
var _started: = false
var _hud_t: = 0.0
var _lod_t: = 0.0
var _lod_cursor: = 0
var _shop_t: = 0.0
var _menu_t: = 0.0
var _last_day: = -1
var _fight_reported: Dictionary = {}
var _ko_t: = -1.0
var _shop_signs: Dictionary = {}
var _gun_report_t: = 0.0
var _ui_t: = 0.0
var _race_armed: = false
var _race_checkpoint: = 0
var _race_time: = 0.0
var _race_drift: = 0.0
const RACE_GATES: = [Vector3(320, 0, -10), Vector3(345, 0, -196), Vector3(373, 0, -100), Vector3(352, 0, 99), Vector3(320, 0, -10)]

func _ready() -> void :
	Game.before_save = store_car_positions
	randomize()

	if String(Game.get_meta("pending", "")) != "":
		_boot_progress_base = 0.40   # v0.29.0: açılış %25 + lobi %15; kalan %60 Yeni Oyun / Devam Et'te


	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


	if not is_script_run() and DisplayServer.get_name() != "headless":
		loading = LoadingScreen.new()
		get_tree().root.add_child.call_deferred(loading)
		process_mode = Node.PROCESS_MODE_DISABLED
		get_viewport().disable_3d = true
		await get_tree().process_frame
		loading.set_progress(_boot_progress_base, "Oyun dünyası hazırlanıyor")
		await _step(0.03, "Başlıyor")
	DialogueDB.load_db()
	_setup_environment()
	await _step(0.08, "Mahalle kuruluyor: binalar, yollar, dükkânlar")
	world = WorldBuilder.new(self)
	if loading != null:
		await world.build_async(func(f: float, txt: String): await _step(0.08 + 0.26 * f, txt))
	else:
		world.build()
	await _step(0.34, "Yaya yolları")
	pednav = PedNav.new()
	pednav.build(world)
	await _step(0.38, "Arayüz")
	player = Player.new()
	player.name = "Oyuncu"
	player.main = self
	add_child(player)
	cam = CameraRig.new()
	add_child(cam)
	cam.target = player
	fx = CombatFX.new()
	fx.name = "Efektler"
	add_child(fx)
	fx.set_quality(int(Settings.get_v("fx_q")))
	menu_cam = Camera3D.new()
	menu_cam.fov = 60
	menu_cam.far = 190
	add_child(menu_cam)
	hud = HUD.new()
	add_child(hud)
	hud.minimap.world = world
	hud.minimap.player = player
	hud.minimap.pednav = pednav
	hud.abandon_pressed.connect( func(): missions.abandon())
	menus = Menus.new()
	add_child(menus)
	menus.request.connect(_on_menu_request)
	menus.save_blocker = _save_block_reason
	relations = RelationsPanel.new()
	relations.main = self
	add_child(relations)
	debug = DebugOverlay.new()
	debug.main = self
	add_child(debug)
	missions = MissionManager.new()
	missions.main = self
	add_child(missions)
	demo_story = DemoStoryScene.new()
	demo_story.setup(self)
	add_child(demo_story)
	cutscene = MissionCutscene.new()
	cutscene.setup(self)
	add_child(cutscene)
	IntroVoice.migrate()   # v0.24.8: eski seslendirme klasörünü sabit klasöre taşı
	intro = StoryIntro.new()
	intro.setup(self)
	add_child(intro)
	notebook = NotebookIntro.new()
	notebook.setup(self)
	add_child(notebook)
	phone = PhoneUI.new()
	phone.setup(self)
	add_child(phone)
	ezan_alarm = EzanAlarm.new()
	ezan_alarm.setup(self)
	add_child(ezan_alarm)
	crew_talk = CrewTalk.new()
	crew_talk.setup(self)
	add_child(crew_talk)
	computer = RoomComputer.new()
	computer.setup(self)
	add_child(computer)
	events = WorldEvents.new()
	events.main = self
	add_child(events)
	social = Social.new()
	social.main = self
	add_child(social)
	neighborhood = Neighborhood.new()
	neighborhood.setup(self)
	add_child(neighborhood)
	cami = CamiSystem.new()
	add_child(cami)
	cami.setup(self)
	await _step(0.46, "Arabalar")
	_spawn_cars()
	await _step(0.54, "Polis ve çeteler")
	police = PoliceSystem.new()
	add_child(police)
	police.setup(self)
	territory = Territory.new()
	add_child(territory)
	territory.setup(self)
	inventory_panel = InventoryPanel.new()
	add_child(inventory_panel)
	side = SideMissions.new()
	side.main = self
	add_child(side)
	station = PoliceStation.new()
	add_child(station)
	station.setup(self)
	family = Family.new()
	add_child(family)
	family.setup(self)
	hospital = Hospital.new()
	add_child(hospital)
	hospital.setup(self)
	hirtiye = HirtiyeSystem.new()
	add_child(hirtiye)
	hirtiye.setup(self)
	await _step(0.62, "Güney mahalleleri")
	south = SouthDistrict.new()
	south.name = "Guney"
	add_child(south)
	south.setup(self)
	await _step(0.68, "Mahalleli")
	_spawn_people()
	apply_npc_density()
	_spawn_extra_people()
	_spawn_cats()
	_spawn_cay_friends()
	await _step(0.8, "Son dokunuşlar")
	_place_interactables()
	# v0.62.0: televizyonlar (YouTube) — evlerdeki ve mekânlardaki ekranlar
	rivals = load("res://scripts/systems/rival_estates.gd").new()
	rivals.name = "RakipMulkler"
	add_child(rivals)
	rivals.setup(self)
	wheel = WeaponWheel.new()
	hud.add_child(wheel)
	gym = load("res://scripts/systems/gym.gd").new()
	gym.name = "SporSalonu"
	add_child(gym)
	gym.setup(self)
	street_shops = StreetShops.new()
	street_shops.setup(self)
	await _step(0.83, "Esnaf, galeri ve mülkler")
	car_dealer = CarDealer.new()
	car_dealer.name = "Galeri"
	add_child(car_dealer)
	car_dealer.setup(self)
	car_mods = CarMods.new()
	car_mods.name = "Modifiye"
	add_child(car_mods)
	car_mods.setup(self)
	estate_guards = EstateGuards.new()
	estate_guards.name = "Korumalar"
	add_child(estate_guards)
	estate_guards.setup(self)
	arsa_builds = ArsaBuilds.new()
	arsa_builds.name = "Insaatlar"
	add_child(arsa_builds)
	arsa_builds.setup(self)
	kids = KidsPlay.new()
	kids.name = "Cocuklar"
	add_child(kids)
	kids.setup(self)
	club_houses = ClubHouses.new()   # v0.80.0: kulüp evleri (kantin, soyunma, taktik, başkan/TD odaları)
	club_houses.name = "KulupEvleri"
	add_child(club_houses)
	club_houses.setup(self)
	if not DemoGate.no_sahilkent():   # v0.94.1: demoda Sahilkent ve lunapark yok
		sahilkent = Sahilkent.new()
		sahilkent.name = "Sahilkent"
		add_child(sahilkent)
		sahilkent.setup(self)
		lunapark = Lunapark.new()
		lunapark.name = "Lunapark"
		add_child(lunapark)
		lunapark.setup(self)
	sea = Sea.new()   # v0.84.0: deniz (su yüzeyi, merdivenler, suya düşen araç)
	sea.name = "Deniz"
	add_child(sea)
	sea.setup(self)
	school = SchoolLife.new()   # v0.60.0: Çınaraltı İlkokulu
	school.name = "Okul"
	add_child(school)
	school.setup(self)
	await _step(0.87, "Halı saha ve parklar")
	_optimize_world(self)
	realestate = RealEstate.new()
	realestate.name = "Emlak"
	add_child(realestate)
	realestate.setup(self)
	business = Business.new()   # v0.40.0: oyuncunun işletmeleri
	business.name = "Isletmeler"
	add_child(business)
	business.setup(self)
	auction = AuctionHouse.new()
	add_child(auction)
	auction.setup(self)
	concert = ConcertScene.new()
	add_child(concert)
	concert.setup(self)
	_fade_far_lights()


	await _step(0.9, "Araç modelleri")
	var t_car: = Time.get_ticks_msec()
	for mid in CarModels.MODELS.keys():
		var tmp: = spawn_car(Vector3(0, -50, 0), 0.0, "civil", Color.WHITE, "", mid)
		remove_car(tmp)
	if Game.has_meta("boot_assets"):
		Game.remove_meta("boot_assets")
	if OS.has_environment("HIRT_DEMO_CHECK"):
		print("DEMO_ACTIVE ", DemoGate.enabled())
	if OS.has_environment("HIRT_BOOT_PROBE"):
		print("ARAÇ ÖN HAZIRLIK %d ms" % (Time.get_ticks_msec() - t_car))

	await _step(0.93, "Uzaktaki karakterler")
	var t_imp: = Time.get_ticks_msec()
	for n in npcs:
		if is_instance_valid(n) and n.model:
			n.model.prebuild_impostor()
	if OS.has_environment("HIRT_BOOT_PROBE"):
		print("IMPOSTOR %d ms" % (Time.get_ticks_msec() - t_imp))
	sanayi = SanayiSystem.new()
	add_child(sanayi)
	sanayi.setup(self)
	world.update_shops(Game.day_time, true)
	ViewOpt.optimize(self)   # v0.81.0: uzak araç vekilleri, küçük nesnelere çizim mesafesi
	Settings.applied.connect(_apply_settings)
	_apply_settings()
	var mouse_mgr: = Node.new()
	mouse_mgr.name = "FareYonetimi"
	mouse_mgr.process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_mgr.set_script(load("res://scripts/ui/mouse_manager.gd"))
	mouse_mgr.set("main", self)
	add_child(mouse_mgr)
	Game.state_provider = _collect_state
	player.teleport(world.points["home_interior"])
	var pending: String = Game.get_meta("pending", "")
	Game.set_meta("pending", "")


	process_mode = Node.PROCESS_MODE_INHERIT



	var bg_warm: = false
	if DisplayServer.get_name() != "headless" and not Game.has_meta("warmed"):
		Game.set_meta("warmed", true)
		bg_warm = true


	if bg_warm and loading:
		loading.set_progress(0.97, "Görüntüler hazırlanıyor")
		get_viewport().disable_3d = false
		await _bg_warmup(true)
		bg_warm = false
	if loading:
		loading.set_progress(1.0, "Hazır")
		loading.become_backdrop()
	if pending == "new":
		_start_new()
		menus.fade_in_from_black()
	elif pending.begins_with("load:"):
		_start_load(int(pending.substr(5)))
		menus.fade_in_from_black()
	else:
		_enter_main_menu()
		if loading:
			menus.fade.color.a = 1.0
		else:
			menus.fade_in_from_black(0.3)
	if loading:
		await get_tree().process_frame
		await get_tree().process_frame
		if OS.has_environment("HIRT_BOOT_PROBE"):
			print("BOOTMENU %d ms" % Time.get_ticks_msec())
			_boot_probe()
		get_viewport().disable_3d = false

		for i in 8:
			await get_tree().process_frame
		loading.finish()
		loading = null
		if pending == "":
			menus.fade_in_from_black(0.45)
	else:
		get_viewport().disable_3d = false
		if OS.has_environment("HIRT_BOOT_PROBE"):
			print("BOOTMENU %d ms" % Time.get_ticks_msec())
			_boot_probe()
	if bg_warm:
		await _bg_warmup()
	if TrailerDirector.requested():
		# v0.70.0: fragman çekim modu (HIRT_Fragman_Cek.bat → -- --trailer)
		trailer = TrailerDirector.new()
		trailer.name = "FragmanYonetmeni"
		add_child(trailer)
		trailer.start(self)
		return
	if pending == "" and DisplayServer.get_name() != "headless" and not Settings.get_v("auto_quality_done") and not _started:
		_auto_quality()



# v0.65: kararlı FPS ölçümü — ortanca kare süresi, ani sıçramalar (shader derleme, yükleme) yok sayılır
func _measure_fps(frames: int = 120) -> float:
	var times: Array = []
	var last: = Time.get_ticks_usec()
	for i in frames:
		await get_tree().process_frame
		var now: = Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
	times.sort()
	var med: float = float(times[times.size() / 2])
	return 1000.0 / maxf(0.5, med)

func _auto_quality() -> void :
	for i in 120:
		await get_tree().process_frame
	var fps: float = await _measure_fps(120)
	var fps2: float = await _measure_fps(60)   # ikinci doğrulama: tek ölçüme güvenme
	fps = maxf(fps, fps2)
	var p: int = int(Settings.get_v("profile"))
	if fps < 38.0 and p > 0:
		var np: = maxi(0, p - (2 if fps < 22.0 else 1))
		Settings.set_v("profile", np)
		menus.show_notice("Bilgisayarına göre grafik profili \"%s\" olarak ayarlandı (%d FPS ölçüldü). Ayarlar'dan değiştirebilirsin." % [Settings.PROFILE_NAMES[np], int(fps)])
	Settings.set_v("auto_quality_done", true, false)
	Settings.save()




var _recommending: = false
func recommend_profile() -> void :
	if _recommending:
		return
	_recommending = true
	menus.show_notice("Ölçülüyor... (1-2 saniye)")
	for i in 20:
		await get_tree().process_frame
	var fps: float = await _measure_fps(120)
	var p: int = int(Settings.get_v("profile"))
	var hz: = maxf(30.0, DisplayServer.screen_get_refresh_rate())
	var np: = p
	if fps < 22.0:
		np = maxi(0, p - 2)
	elif fps < 40.0:
		np = maxi(0, p - 1)
	elif (fps > 100.0 or (Settings.get_v("vsync") and fps > hz * 0.95)) and p < 3:
		np = p + 1
	_recommending = false
	if np != p:
		Settings.set_v("profile", np)
		Settings.save()
		menus.show_notice("%d FPS ölçüldü: önerilen profil \"%s\" uygulandı." % [int(fps), Settings.PROFILE_NAMES[np]])
		if menus.screen == "settings":
			menus.call_deferred("_show_settings")
	else:
		menus.show_notice("%d FPS ölçüldü: \"%s\" profili bu bilgisayar için uygun." % [int(fps), Settings.PROFILE_NAMES[p]])




var bg_warm_done: = false
func _bg_warmup(covered: bool = false) -> void :
	var ver: String = str(ProjectSettings.get_setting("application/config/version", ""))
	var quick: bool = str(Settings.get_v("warm_ver")) == ver
	var sv: = SubViewport.new()
	sv.size = Vector2i(384, 216)
	sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	sv.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(sv)
	var wc: = Camera3D.new()
	wc.fov = 75
	wc.far = 320
	sv.add_child(wc)
	wc.current = true
	var views: Array = [
		[Vector3(10, 45, 70), Vector3(0, 0, -10)], [Vector3(-60, 40, -140), Vector3(10, 0, -220)], 
		[Vector3(0, 30, 95), Vector3(0, 0, 175)], 
		[world.points["home_interior"] + Vector3(0, 1.6, 0), world.points["home_interior"] + Vector3(-8, 1.0, -2)], 
	]

	for k in 4:
		var mt: = k * TAU / 4.0 + 0.4
		var mc: = Vector3(10, 0, -5)
		views.push_front([mc + Vector3(cos(mt) * 62.0, 24.0, sin(mt) * 62.0), mc + Vector3(0, 10, 0)])
	if not quick:
		views.append_array([
			[Vector3(10, 1.7, 3), Vector3(40, 1.5, 3)], [Vector3(-35, 1.7, 9), Vector3(-35, 1.0, 20)], 
			[world.points["home_wake"] + Vector3(0, 1.6, 0), world.points["home_wake"] + Vector3(-1, 1.0, 2)], 
			[world.points["pd_spawn"] + Vector3(0, 1.6, 0), world.points["pd_spawn"] + Vector3(4, 1.0, -9)], 
			[Vector3(0, 1.7, 150), Vector3(-20, 1.5, 160)], 
			[world.points["hosp_spawn"] + Vector3(0, 1.6, 0), world.points["hosp_spawn"] + Vector3(-6, 1.0, -9)], 
			[world.points["hirtiye_in_spawn"] + Vector3(0, 1.6, 0), world.points["hirtiye_in_spawn"] + Vector3(-4, 0.8, -4)], 
			[Vector3(-30, 5.0, -200), Vector3(30, 2.0, -196)], 
			[world.shops["kahve"]["inside"] + Vector3(0, 1.6, 0), world.shops["kahve"]["inside"] + Vector3(0, 1.0, 6.0)], 
			[world.points["home_pc"] + Vector3(1.0, 1.7, -1.2), world.points["home_pc"] + Vector3(0, 0.9, 0.6)], 

			[Vector3(-12, 1.7, -2), Vector3(-20, 6.0, -12)], [Vector3(35, 1.7, -12), Vector3(42, 1.0, -26)], 
			[Vector3(-34, 1.7, 4), Vector3(-34, 1.0, 14)], 
		])
		# v0.52.0: cami içi ve dışı — dokulu, ışık almayan ve çift yüzlü malzemelerin gölgelendiricileri önceden derlensin
		# (ilk kez camiye girerken yaşanan takılmayı önler)
		if world.points.has("cami_center"):
			var cc: Vector3 = world.points["cami_center"]
			var cr: Rect2 = world.points["cami_rect"]
			views.append_array([
				[Vector3(cc.x + 6.0, 4.0, cr.end.y + 14.0), cc + Vector3(0, 4.0, 0)],
				[Vector3(cc.x, 1.7, cr.end.y - 1.0), Vector3(cc.x, 2.4, cr.position.y)],
				[Vector3(cc.x - 4.0, 2.0, cc.z), Vector3(cc.x + 5.0, 1.5, cr.position.y + 2.0)],
				[Vector3(cc.x, 1.6, cc.z + 2.0), Vector3(cc.x, 14.0, cc.z - 0.5)],
			])
		if not cars.is_empty() and is_instance_valid(cars[0]):
			var cp: Vector3 = cars[0].global_position
			views.append([cp + Vector3(3, 1.5, 3), cp])
		for n in npcs:
			if is_instance_valid(n) and n.visible and n.global_position.x < 200.0:
				views.append([n.global_position + Vector3(1.2, 1.7, 1.2), n.global_position + Vector3(0, 1.4, 0)])
				break
	for v in views:
		if not is_instance_valid(wc) or _started:
			break
		wc.global_position = v[0]
		wc.look_at(v[1])
		sv.render_target_update_mode = SubViewport.UPDATE_ONCE
		await get_tree().process_frame
		await get_tree().process_frame
		if not covered:
			await get_tree().process_frame

	if not quick and not _started and is_instance_valid(wc):
		var fxp: = Vector3(10, 0, 3)
		wc.global_position = fxp + Vector3(0, 1.7, -4)
		wc.look_at(fxp + Vector3(0, 1.0, 0))
		fx.blood(fxp + Vector3(0, 1.2, 0), Vector3.FORWARD, 1.0, 0.0)
		fx.splat(fxp, 0.4)
		fx.pool(fxp + Vector3(0.5, 0, 0), 0.8)
		fx.muzzle(fxp + Vector3(0, 1.4, 0.5), true)
		fx.tracer(fxp + Vector3(0, 1.4, 0.5), fxp + Vector3(0, 1.4, 6))
		fx.shell(fxp + Vector3(0.2, 1.4, 0.4), Vector3.RIGHT, 0.0)
		fx.impact(fxp + Vector3(0, 1.0, 1.0), Vector3.BACK, false)
		fx.skid(fxp + Vector3(0.6, 0.03, 0.4), Vector3.FORWARD, 1.0)
		fx.tire_smoke(fxp + Vector3(0.6, 0.2, 0.4), Vector3.UP)
		var wtmp: Array = []
		var wx: = -0.6
		for wid in ["bicak", "sopa", "tabanca", "altipatlar", "pompali", "tarama"]:
			var wmi: = MeshInstance3D.new()
			wmi.mesh = WeaponModels.get_model(wid)["mesh"]
			add_child(wmi)
			wmi.global_position = fxp + Vector3(wx, 1.2, 0.3)
			wtmp.append(wmi)
			wx += 0.25
		sv.render_target_update_mode = SubViewport.UPDATE_ONCE
		await get_tree().process_frame
		await get_tree().process_frame
		for wmi in wtmp:
			wmi.queue_free()
		if not _started:
			fx.clear_all()
	sv.queue_free()
	bg_warm_done = true
	Settings.set_v("warm_ver", ver, false)
	Settings.save()


func _setup_environment() -> void :
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.2
	sun.light_energy = 1.1
	sun.light_angular_distance = 0.5
	add_child(sun)
	var we: = WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/sky.gdshader")
	sky = Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.75, 0.8)
	env.fog_density = 0.0035
	env.fog_aerial_perspective = 0.45
	env.fog_sky_affect = 0.15
	env.fog_height = 6.0
	env.fog_height_density = 0.02
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.ssao_radius = 1.4
	env.ssao_intensity = 1.3
	env.ssao_power = 1.4
	env.ssao_detail = 0.6
	env.ssao_light_affect = 0.15
	env.ssil_radius = 6.0
	env.ssil_intensity = 0.45
	env.ssr_max_steps = 48
	env.ssr_fade_in = 0.2
	env.ssr_depth_tolerance = 0.3
	we.environment = env
	add_child(we)


var _gfx: Dictionary = {}



func _gfx_changed(key: String, v: Variant) -> bool:
	if _gfx.has(key) and _gfx[key] == v:
		return false
	_gfx[key] = v
	return true

func _apply_settings() -> void :
	var q: int = int(Settings.get_v("quality"))
	var sq: int = int(Settings.get_v("shadow_q"))
	if _gfx_changed("shadow_q", sq):
		# v0.65 KÖK NEDEN: Düşük/Çok düşük profilde güneş gölgesi tamamen kapatılınca doğrudan güneş aydınlatması
		# da zayıflıyordu (ölçüm: ortalama parlaklık 0.475 → 0.39, %18 kararma; ekran görüntüsünde zemin/kaldırım düz ve koyu).
		# Artık gölge her profilde AÇIK; düşük profilde yalnız ucuz ayar (tek kademe, 1024 atlas, kısa mesafe, sert filtre).
		sun.shadow_enabled = true
		RenderingServer.directional_shadow_atlas_set_size([1024, 1024, 2048, 4096][sq], true)
		RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][sq])
		sun.directional_shadow_max_distance = [32.0, 45.0, 80.0, 130.0][sq]
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if sq == 0 else (DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if sq < 3 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS)
	if _gfx_changed("quality", Vector2i(q, Settings.applied_upscale)):

		get_viewport().msaa_3d = Viewport.MSAA_DISABLED if Settings.applied_upscale == 2 else [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_4X][q]

		RenderingServer.sub_surface_scattering_set_quality([RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_DISABLED, RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_DISABLED, RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_LOW, RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_MEDIUM][q])
		get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q == 0 else Viewport.SCREEN_SPACE_AA_DISABLED
		env.ssao_enabled = q >= 1
		env.ssil_enabled = q >= 3
		sun.light_angular_distance = 0.0   # v0.65: profil değişince gölge/aydınlık karakteri değişmesin
		RenderingServer.environment_set_ssao_quality([RenderingServer.ENV_SSAO_QUALITY_VERY_LOW, RenderingServer.ENV_SSAO_QUALITY_VERY_LOW, RenderingServer.ENV_SSAO_QUALITY_LOW, RenderingServer.ENV_SSAO_QUALITY_MEDIUM][q], true, 0.5, 2, 50, 300)
		RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_LOW, true, 0.5, 4, 50, 300)
		# v0.65 KÖK NEDEN DÜZELTMESİ: radiance_size çalışma anında değişince gökyüzü ortam ışığı yeniden
		# hesaplanıyor (INCREMENTAL) ve birkaç kare boyunca ortam ışığı sönüp/kararıp geri geliyordu.
		# Artık tüm profillerde sabit; glow da hep açık (yalnız maliyet farkı kalite ile değişir).
		env.glow_enabled = true
		world.set_detail_quality(q)
	env.ssr_enabled = Settings.get_v("ssr")
	if _gfx_changed("npc_density", int(Settings.get_v("npc_density"))):
		apply_npc_density()
	if _gfx_changed("fx_q", int(Settings.get_v("fx_q"))) and fx != null:
		fx.set_quality(int(Settings.get_v("fx_q")))
	var vd: int = int(Settings.get_v("view_distance"))
	cam.camera.far = [160.0, 260.0, 400.0][vd]
	if world != null and world.has_method("set_hlod_distance"):
		world.set_hlod_distance([130.0, 170.0, 240.0][vd])   # v0.81.0: uzak binalar sade kutu vekillere geçer
	env.fog_density = [0.006, 0.0035, 0.002][vd]
	_fog_base = env.fog_density
	cam.camera.fov = float(Settings.get_v("fov"))
	if _gfx_changed("dof", bool(Settings.get_v("dof"))) and Settings.get_v("dof"):
		var ca: = CameraAttributesPractical.new()
		ca.dof_blur_far_enabled = true
		ca.dof_blur_far_distance = 55.0
		ca.dof_blur_far_transition = 30.0
		ca.dof_blur_amount = 0.06
		cam.camera.attributes = ca
	elif not Settings.get_v("dof"):
		cam.camera.attributes = null
	env.adjustment_enabled = true
	env.adjustment_brightness = float(Settings.get_v("brightness"))
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.12
	for t in _name_tags:
		if is_instance_valid(t):
			t.visible = Settings.get_v("show_names")

func _update_day(delta: float) -> void :
	var tf: float = cami.time_factor() if cami != null else 1.0
	Game.day_time += delta * 24.0 / Settings.day_length_sec() * tf
	if Game.day_time >= 24.0:
		Game.day_time -= 24.0
		Game.day += 1
	var t: = Game.day_time
	var elev: = sin((t - 6.0) / 12.0 * PI)
	sun.rotation = Vector3( - maxf(elev, 0.1) * 1.2 - 0.1, deg_to_rad(-35) + (t - 12.0) * 0.2, 0)
	var daylight: = clampf(elev * 2.0 + 0.15, 0.0, 1.0)
	var golden: = clampf(1.0 - absf(elev - 0.08) * 5.0, 0.0, 1.0)
	sun.light_energy = lerpf(0.32, 1.25, daylight)   # v0.27.8: gece ay ışığı daha güçlü (0.16 → 0.32)


	if player != null:
		var ppos: Vector3 = player.global_position
		# v0.58.4: doğu bölgesi açık hava; yalnız gerçek iç mekânlar ve konser salonu "içeride" sayılır
		var indoor: bool = _started and (WorldBuilder.is_far_interior(ppos) or (ppos.x > 185.0 and ppos.z < -85.0 and world.is_inside_interior(ppos)))
		if sun.visible == indoor:
			sun.visible = not indoor
			# v0.48.0: iç mekânlarda (hastane, karakol vb.) sokak sisi yok — içerisi puslu/mavimsi görünüyordu
			env.fog_height_density = 0.0 if indoor else 0.02
			env.fog_density = _fog_base * (0.12 if indoor else 1.0)
	sun.light_color = Color(0.55, 0.65, 1.0).lerp(Color(1.0, 0.62, 0.38), clampf(daylight * 3.0, 0, 1)).lerp(Color(1.0, 0.96, 0.9), clampf(elev * 3.0, 0, 1))

	# v0.27.8: gece aydınlatması güçlendirildi — ortam ışığı ve sis rengi daha açık
	env.ambient_light_color = Color(0.24, 0.27, 0.4)
	env.ambient_light_sky_contribution = lerpf(0.2, 1.0, daylight)
	env.ambient_light_energy = lerpf(2.7, 1.0, daylight)
	env.fog_light_color = Color(0.1, 0.11, 0.17).lerp(Color(0.72, 0.78, 0.86), daylight).lerp(Color(0.95, 0.68, 0.45), golden * 0.5)

	_sky_t -= delta
	var sky_key: = Vector2(snappedf(daylight, 0.02), snappedf(golden, 0.04))
	if _sky_t <= 0.0 or sky_key != _sky_last:
		if _sky_t <= 0.0:
			_cloud_off += Vector2(0.03, 0.011)
		_sky_t = 4.0
		_sky_last = sky_key
		var zen: = Color(0.02, 0.035, 0.08).lerp(Color(0.2, 0.4, 0.78), daylight)
		var hor: = Color(0.13, 0.11, 0.12).lerp(Color(0.66, 0.76, 0.88), daylight)
		sky_mat.set_shader_parameter("zenith_color", zen)
		sky_mat.set_shader_parameter("horizon_color", hor)
		sky_mat.set_shader_parameter("ground_color", hor.darkened(0.55))
		sky_mat.set_shader_parameter("sun_glow_color", Color(1.0, 0.78, 0.5).lerp(Color(1.0, 0.5, 0.25), golden))
		sky_mat.set_shader_parameter("cloud_light", Color(0.1, 0.11, 0.15).lerp(Color(1.0, 0.98, 0.95), daylight).lerp(Color(1.0, 0.7, 0.5), golden * 0.6))
		sky_mat.set_shader_parameter("cloud_shadow", Color(0.04, 0.045, 0.07).lerp(Color(0.52, 0.57, 0.66), daylight).lerp(Color(0.5, 0.36, 0.4), golden * 0.5))
		sky_mat.set_shader_parameter("star_amount", clampf(1.0 - daylight * 2.5, 0.0, 1.0))
		sky_mat.set_shader_parameter("cloud_offset", _cloud_off)
	var night: = Game.is_night()
	world.bulb_mat.emission_energy_multiplier = 7.0 if night else 0.2   # v0.27.8: daha parlak lambalar
	world.set_night_windows(clampf(1.0 - daylight * 1.6, 0.0, 1.0) * 0.55)
	if night != _lights_on:
		_lights_on = night
		for l in world.night_lights:
			l.light_energy = 13.0 if night else 0.0   # v0.27.8: sokak lambaları güçlendi (7.0 → 13.0)
			if night and not l.has_meta("r13"):
				l.set_meta("r13", true)
				if l is OmniLight3D:
					(l as OmniLight3D).omni_range *= 1.35
				elif l is SpotLight3D:
					(l as SpotLight3D).spot_range *= 1.35
					(l as SpotLight3D).spot_angle = minf((l as SpotLight3D).spot_angle * 1.15, 80.0)
			l.visible = night
	for c in cars:
		if is_instance_valid(c):
			c.set_headlights(night and c.mode != Car.Mode.PARKED)
			if c._night and not c._beams.is_empty():
				var want_sh: bool = c.mode == Car.Mode.PLAYER
				if (c._beams[0] as SpotLight3D).shadow_enabled != want_sh:
					for b in c._beams:
						(b as SpotLight3D).shadow_enabled = want_sh


func _enter_main_menu() -> void :
	if side:
		side.cancel()
	_started = false
	Game.reset_new_game()
	Game.day_time = 17.6
	_place_population()
	territory.populate()
	_set_sim(false)
	hud.set_gameplay_visible(false)
	menu_cam.current = true
	menus.show_main()
	Sfx.set_ambient(true)
	Sfx.set_music(false)   # v0.24.5: menüde arka plan müziği yok
	Sfx.set_engine(false)

var _start_count: = 0
func _start_new() -> void :
	_start_count += 1
	if side:
		side.cancel()
	Game.reset_new_game()
	_set_casino_door(false)
	Game.current_slot = _first_free_slot()
	clear_saved_park()
	Game.money_changed.emit(Game.money)
	Game.reputation_changed.emit(0, 0)
	Game.wanted_changed.emit(0)
	Game.outfit_changed.emit(Game.outfit)
	_place_population()
	territory.reset_or_populate()
	_begin_play()
	_wake_at_home()
	missions.refresh_hint()

	# v0.95.1: defter açılışının kendi ayarı var (eski "açılış sinematiği" ayarı kapalı olsa da oynar)
	if Settings.get_v("intro_defter") and not Engine.has_meta("hirt_trailer") and not OS.has_environment("HIRT_SCEN") and ( not is_script_run() or Engine.has_meta("test_intro_cine")):
		# v0.95.0: 3D açılış sinematiği yerine defter karikatürleri
		notebook.play( func():
			_wake_at_home()
			_opening_call())
	else:
		_opening_call()


func _step(p: float, text: String) -> void :
	if loading == null:
		return
	var displayed: = _boot_progress_base + (1.0 - _boot_progress_base) * p
	loading.set_progress(displayed, text)
	await get_tree().process_frame
	if OS.has_environment("HIRT_BOOT_PROBE"):
		print("BOOTSTEP %5d ms  %.2f  %s" % [Time.get_ticks_msec(), displayed, text])
		if absf(p - 0.46) < 0.001:
			await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(OS.get_environment("HIRT_BOOT_PROBE") + "/boot_yukleme.png")


func _boot_probe() -> void :
	var dir: = OS.get_environment("HIRT_BOOT_PROBE")
	if OS.has_environment("HIRT_PROBE_LOBBY"):

		while loading != null or menus.fade.color.a > 0.05:
			await get_tree().process_frame
		print("LOBİ GÖRÜNDÜ %d ms" % Time.get_ticks_msec())
		var tl: = Time.get_ticks_usec()
		var worst: = 0.0
		var over: = 0
		var tot: = 0.0
		for i in 240:
			await get_tree().process_frame
			var tn: = Time.get_ticks_usec()
			var dt: = (tn - tl) / 1000.0
			tl = tn
			tot += dt
			worst = maxf(worst, dt)
			if dt > 100.0:
				over += 1
		print("LOBİ 240 kare: ort %.1f ms, en kötü %.1f ms, 100 ms üstü %d kare" % [tot / 240.0, worst, over])
		get_tree().quit()
		return
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png(dir + "/boot_menu.png")
	if OS.has_environment("HIRT_PROBE_NEW"):
		var t0: = Time.get_ticks_msec()
		_on_menu_request("new_game", null)
		var tp: = Time.get_ticks_msec()
		while not (_started and menus.fade.color.a <= 0.01):
			await get_tree().process_frame
			var tn: = Time.get_ticks_msec()
			if tn - tp > 250:
				print("  kare %d ms (başladı=%s, karartı=%.2f)" % [tn - tp, _started, menus.fade.color.a])
			tp = tn
		print("NEWGAME %d ms" % (Time.get_ticks_msec() - t0))
		await get_tree().create_timer(0.5).timeout
		get_viewport().get_texture().get_image().save_png(dir + "/boot_game.png")
	get_tree().quit()


## v0.69.0: ara sahnelerde (açılış, görev sinematikleri) ve hastane içinde fon müziği hiç çalmaz
func _music_blocked() -> bool:
	if intro != null and intro.active:
		return true
	if Engine.has_meta("hirt_trailer"):
		return true
	if cutscene != null and cutscene.active:
		return true
	if get("hospital") != null and hospital.has_method("inside") and hospital.inside():
		return true
	return false

static func is_script_run() -> bool:
	for a in OS.get_cmdline_args():
		if a.ends_with(".gd"):
			return true
	return false


func _opening_call() -> void :
	phone.send("Annem", "Günaydın oğlum, kahvaltı masada. Baban dolmuşa, kardeşin okula birazdan çıkıyor; yetişirsen bir sarıl.", true)
	phone.send("Kara Cemil", "Uyandın mı lan? Ara beni.", true)
	if is_script_run() and not Engine.has_meta("test_intro"):
		return
	await get_tree().create_timer(0.8).timeout
	if not _started or phone.is_open():
		return
	phone.incoming_call("Kara Cemil", [
		"Uyan lan! Hâlâ mı yataktasın?", 
		"Duydun mu? Çakal Necmi dün adamlarıyla sanayiyi kurşunlamış, esnaftan haraç istemiş. Ocağı da gözüne kestirmiş.", 
		"Dedenin vasiyeti belli: Hırt Çay Ocağı artık senin, ben de senin adamınım. Rahmetli olsa buna izin vermezdi.", 
		"Ocağa gel, dedenin masasında bekliyorum. Anahtarı da, işi de konuşacağız.", 
		"Bu mahalle ya bizim olacak ya onların. Telefonunu da yanından ayırma; mesaj atarım. (P: Telefon)"], 
		func(): hud.show_notify("Görev: Sabah Telefonu — Hırt Çay Ocağı'na, Kara Cemil'in yanına git."), false, true, "Geliyorum abi.")


func _wake_at_home() -> void :
	var wp: Vector3 = world.points["home_wake"]
	var to: Vector3 = (world.points["wake_look"] if world.points.has("wake_look") else InteriorBuilder.HOME_O + Vector3(-3.55, 0, 0.6)) - wp
	var yaw: = atan2(to.x, to.z)
	player.teleport(wp, yaw)
	cam.snap_behind(yaw + PI)
	if family:
		family.on_wake()

func _start_load(slot: int) -> void :
	_start_count += 1
	if side:
		side.cancel()
	var p = Game.load_game(slot)
	if p == null:
		_enter_main_menu()
		return
	_set_casino_door(bool(Game.flags.get("kahve_izin", false)))
	_apply_loaded_world(Game.loaded_world)
	phone.refresh_from_save()
	_place_population()
	territory.populate()
	_begin_play()
	_restore_crew()
	if p is Vector3 and (p.x < 200 or p.x > 450):
		player.teleport(p)
	else:
		player.teleport(world.points["home_interior"])
	# v1.1.0: oturumdaki arabalar kaldırılır, kayıtlı park yerinde yeniden kurulur
	if _own_car != null and is_instance_valid(_own_car):
		remove_car(_own_car)
	_own_car = null
	if _car2 != null and is_instance_valid(_car2):
		remove_car(_car2)
	_car2 = null
	if Game.owns_car:
		_spawn_own_car()
	missions.refresh_hint()
	hud.show_notify("%s yüklendi." % Game.slot_name(slot))


var _sim_on: = true
func _set_sim(on: bool) -> void :
	_sim_on = on
	var pm: = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	for arr in [npcs, cars, cats]:
		for n in arr:
			if is_instance_valid(n):
				(n as Node).process_mode = pm
	if sanayi:
		sanayi.process_mode = pm
		for sh in sanayi.shops:
			for key in ["usta", "cirak"]:
				var w = sh.get(key)
				if w and is_instance_valid(w):
					(w as Node).process_mode = pm

func _begin_play() -> void :
	_started = true
	if realestate:
		realestate.refresh()
	if business:
		business.refresh()
	_set_sim(true)
	_last_day = Game.day
	menus.hide_all()
	get_tree().paused = false
	hud.set_gameplay_visible(true)
	cam.camera.current = true
	cam.mute_input(0.5)
	hud.fade_in(0.9)
	Sfx.set_music(false)
	Sfx.set_ambient(true)
	world.update_shops(Game.day_time, true)
	family.ensure_flags()
	family.refresh(true)
	station.locked = false
	station.set_door(true)

func _first_free_slot() -> int:
	for i in range(1, Game.SLOT_COUNT):
		if Game.slot_info(i).is_empty():
			return i
	return 1

func _save_block_reason() -> String:
	if Game.wanted > 0:
		return "aranırken kaydedilemez"
	if player.vehicle != null:
		return "araçtayken kaydedilemez"
	if missions.active != "":
		return "görev sırasında kaydedilemez"
	if _in_fight():
		return "kavga sırasında kaydedilemez"
	if territory.war_zone != "":
		return "bölge savaşı sürerken kaydedilemez"
	if side.active == "teslimat":
		return "teslimat sürerken kaydedilemez"
	if Game.flags.get("yokus_alarm", false):
		return "Yokuşbaşı alarmdayken kaydedilemez"
	if station.inside():
		return "emniyetteyken kaydedilemez"
	return ""

func autosave() -> void :
	if _started and _save_block_reason() == "":
		Game.autosave(lunapark.safe_position() if lunapark != null else player.global_position)

func _collect_state() -> Dictionary:
	var ns: Dictionary = {}
	for n in npcs:
		if is_instance_valid(n) and n.role != "polis":
			ns[n.npc_id] = n.to_dict()
	return {"npcs": ns, "police": police.to_dict()}

func _apply_loaded_world(w: Dictionary) -> void :
	var ns: Dictionary = w.get("npcs", {})
	for n in npcs:
		if ns.has(n.npc_id):
			n.from_dict(ns[n.npc_id])
	police.from_dict(w.get("police", {}))

func _reload_with(pending: String) -> void :
	Game.set_meta("pending", pending)
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_request(action: String, arg: Variant) -> void :
	match action:
		"recommend_profile":
			recommend_profile()
		"new_game":
			menus.transition(_start_new)
		"continue", "load":
			var slot: int = int(arg)
			if menus.mode == "pause" or _started:
				menus.transition( func(): _reload_with("load:%d" % slot))
			else:
				menus.transition( func(): _start_load(slot))
		"resume":
			menus.hide_all()
			get_tree().paused = false
		"save":
			Game.current_slot = int(arg)
			Game.save_game(lunapark.safe_position() if lunapark != null else player.global_position, int(arg))
		"main_menu":
			menus.transition( func():
				get_tree().paused = false
				get_tree().change_scene_to_file("res://scenes/boot_menu.tscn"), false)
		"quit":
			Settings.save()
			get_tree().quit()

func _open_pause() -> void :
	if not _started or menus.is_open() or hud.dialog_open() or relations.is_open():
		return
	Sfx.set_engine(false)
	menus.show_pause()

func _input(event: InputEvent) -> void :
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam.look(event.relative)
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var wheel_bound: = false
		for a in ["attack", "block"]:
			if InputMap.action_has_event(a, event):
				wheel_bound = true
		if Settings.get_v("zoom_wheel") and not wheel_bound:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				cam.add_zoom(-0.5)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				cam.add_zoom(0.5)

func _unhandled_input(event: InputEvent) -> void :
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_F11:
				Settings.toggle_fullscreen()
				return
			KEY_F12:
				_screenshot()
				return
			KEY_F3:
				debug.toggle()
				return
	if not _started:
		return
	if cutscene != null and cutscene.active:
		return
	if phone != null and phone.is_open():
		return
	if computer != null and computer.is_open():
		return
	if event.is_action_pressed("phone") and not inventory_panel.is_open():
		phone.toggle()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("inventory") and inventory_panel.is_open():
		inventory_panel.toggle()
		get_viewport().set_input_as_handled()
		return
	if wheel != null and wheel.is_open() and event.is_action_released("weapon_wheel"):
		wheel.close(true)
		return
	if event.is_action_pressed("weapon_wheel") and wheel != null and not menus.is_open() and not hud.dialog_open() and not get_tree().paused and player.vehicle == null and not inventory_panel.is_open():
		wheel.open()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("holster") and not menus.is_open() and not hud.dialog_open() and not get_tree().paused and player.vehicle == null:
		if Game.equipped != "":
			_holster_sel = Game.hot_sel
			Game.hot_sel = -1
			Game._hot_apply()
			hud.show_notify("Silah kılıfa kondu (X: tekrar çek)")
		elif _holster_sel >= 0:
			Game.hot_sel = _holster_sel
			Game._hot_apply()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("shoulder_swap") and not menus.is_open() and not get_tree().paused:
		cam.shoulder_side *= -1.0
		hud.show_notify("Omuz değiştirildi")
		return
	if event.is_action_pressed("relations") and not menus.is_open() and not hud.dialog_open():
		relations.toggle()
		get_viewport().set_input_as_handled()
		return
	if get_tree().paused:
		return
	if hud.dialog_open() and not event.is_action_pressed("pause"):
		return
	if event.is_action_pressed("pause"):
		_open_pause()
	elif event.is_action_pressed("interact"):
		if gym != null and gym.session_active():
			gym.press()
			return
		if player.fight_target_near():
			return   # v0.64.0: kavgada E yakalar (MeleeSystem)
		_on_interact()
	elif event.is_action_pressed("vehicle"):
		if player.fight_target_near():
			return   # kavgada F tekme atar
		_on_vehicle()
	elif event.is_action_pressed("camera_mode"):
		cam.toggle_mode()
		if lunapark != null and lunapark.is_riding():
			hud.show_notify("Koltuk kamerası (V: dış kamera)" if cam.seat_inside else "Dış kamera (V: koltuk kamerası)")
		elif player.vehicle != null:
			hud.show_notify("Kokpit kamerası (V: dış kamera)" if cam.cockpit else "Dış kamera (V: kokpit)")
	elif event.is_action_pressed("map"):
		hud.minimap.toggle_big()
	elif event.is_action_pressed("crouch") and player.vehicle == null:
		player.toggle_crouch()
	elif event.is_action_pressed("whistle"):
		whistle()
	elif event.is_action_pressed("dismiss"):
		dismiss_crew()
	elif event.is_action_pressed("inventory"):
		inventory_panel.toggle()
	elif _hot_key(event) >= 0:
		# v0.31.0: 1-5 → kutucuk seç (aynı tuşa yine basınca eller boşalır)
		var hk: = _hot_key(event)
		Game.hot_select(hk)
		Sfx.play("click", -10.0, 1.2)
		var hid: String = Game.hotbar[hk] if Game.hot_sel == hk else ""
		if hid != "":
			hud.show_notify(str(Game.ITEMS[hid]["ad"]) + (" — sol tık: kullan" if Game.held == hid else ""))
		elif Game.hot_sel == hk:
			hud.show_notify("Kutucuk %d boş. Envanterden (I) bir eşya ata." % (hk + 1))
	elif event.is_action_pressed("weapon_next") and player.get("vehicle") == null:
		# v0.34.0: T → sıradaki silah (yumruk → kutucuklardaki silahlar → yumruk)
		var order: Array = [-1]
		for i in Game.hotbar.size():
			var wid: String = Game.hotbar[i]
			if wid != "" and Game.has_item(wid) and str(Game.ITEMS[wid]["tur"]) in ["silah", "ates"]:
				order.append(i)
		var cur: int = order.find(Game.hot_sel) if Game.equipped != "" else 0
		var nx: int = order[(maxi(cur, 0) + 1) % order.size()]
		Game.hot_sel = nx
		Game._hot_apply()
		Sfx.play("click", -10.0, 1.1)
		hud.show_notify("Elde: " + (str(Game.ITEMS[Game.equipped]["ad"]) if Game.equipped != "" else "Yumruk"))
	elif event.is_action_pressed("horn") and player.get("vehicle") == null:
		_use_medkit()   # v0.27.8: yayayken H — sağlık çantası / sargı bezi (arabadayken H yine korna)
	elif event.is_action_pressed("use_heal"):
		var hid: = Game.best_heal()
		if hid == "":
			hud.show_notify("Çantanda yiyecek ya da ilaç yok." if Game.heal_count() == 0 else "Canın ve dayanıklılığın dolu.")
		else:
			player.start_eat(hid)

func _hot_key(event: InputEvent) -> int:
	for i in 5:
		if InputMap.has_action("slot%d" % (i + 1)) and event.is_action_pressed("slot%d" % (i + 1)):
			return i
	return -1

func _screenshot() -> void :
	var dir: = "user://ekran_goruntuleri"
	DirAccess.make_dir_recursive_absolute(dir)
	var stamp: = Time.get_datetime_string_from_system(false, true).replace(":", "-").replace("T", "_").replace(" ", "_")
	var path: = "%s/HIRT_%s.png" % [dir, stamp]
	var img: = get_viewport().get_texture().get_image()
	if img and img.save_png(path) == OK:
		Sfx.play("click", -4.0, 0.6)
		hud.show_notify("Ekran görüntüsü kaydedildi: " + ProjectSettings.globalize_path(path))



func _exit_tree() -> void :
	HumanModel.clear_caches()

func _notification(what: int) -> void :
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and Settings.get_v("pause_unfocused"):
		if _started and not get_tree().paused:
			_open_pause()


func _spawn_people() -> void :
	for d in People.build(self):
		var n: = NPC.new()
		n.npc_id = d["id"]
		n.setup_identity({"npc_name": d["name"], "role": d["role"], "group": d["group"], "story_action": d["story_action"], 
			"traits": d["traits"], "wealth": d["wealth"], "home": d["home"], "work": d["work"], "work_yaw": d["work_yaw"], 
			"schedule": d["schedule"], "friends": d["friends"]}, d["look"])
		n.player = player
		n.main = self
		add_child(n)
		n.global_position = d["home"] + Vector3(0, 0.1, 0)
		var ia: = Interactable.create(n, Vector3(0, 1, 0), 1.6 if n.story_action != "" else 1.3, n.npc_name + " ile konuş", "npc", n)
		n.interact = ia
		n.said.connect(_on_npc_said)
		if n.story_action != "":
			var tag: = Label3D.new()
			tag.text = n.npc_name
			tag.font_size = 40
			tag.pixel_size = 0.008
			tag.position = Vector3(0, 2.15, 0)
			tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tag.modulate = Color(1, 0.9, 0.5)
			tag.outline_size = 8
			tag.visible = Settings.get_v("show_names")
			n.add_child(tag)
			_name_tags.append(tag)
		npcs.append(n)





func _fade_far_lights() -> void :
	var stack: Array = [self]
	var n_fixed: = 0
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if (n is OmniLight3D or n is SpotLight3D) and not (n as Light3D).distance_fade_enabled:
			var l: = n as Light3D
			l.distance_fade_enabled = true
			l.distance_fade_begin = 55.0
			l.distance_fade_length = 12.0
			n_fixed += 1
		for ch in n.get_children():
			stack.append(ch)
	print_verbose("ışık sönümü eklendi: %d" % n_fixed)

var _dens_rng: = RandomNumberGenerator.new()
func apply_npc_density() -> void :
	var pct: int = Settings.NPC_DENSITY_PCT[clampi(int(Settings.get_v("npc_density")), 0, 2)]
	var known: Array = Game.flags.get("tanidik", [])
	for n in npcs:
		if not is_instance_valid(n) or not (n is NPC) or n is GangMember or n is Officer:
			continue
		var amb: bool = n.story_action == "" and n.role not in ["esnaf", "polis"] and not n.is_crew and not known.has(n.npc_id)\
		and not n.npc_id.begins_with("sgenc")
		_dens_rng.seed = hash(n.npc_id)
		var want: bool = amb and (_dens_rng.randi() % 100) >= pct
		if want != n.dormant:
			n.dormant = want
			if n.state in [NPC.S.ROUTINE, NPC.S.AT_PLACE, NPC.S.HOME]:
				n.update_routine(true)

func _place_population() -> void :
	_seat_owner.clear()
	for n in npcs:
		if is_instance_valid(n) and n.role != "polis":
			n._seat = null
			n.place_now()

func npc_by_id(id: String) -> NPC:
	for n in npcs:
		if is_instance_valid(n) and n.npc_id == id:
			return n
	return null

## v0.50.0: Hırt Çay Ocağı'nın önündeki kaldırımda Gofrik Latte ve köpeği Rüzgar
var latte: GofrikLatte
var ruzgar: RuzgarDog
func _spawn_cay_friends() -> void:
	if not world.shops.has("cay"):
		return
	var r: Rect2 = world.shops["cay"]["rect"]
	var door: Vector3 = world.shops["cay"]["door_out"]
	# v0.95.2: Gofrik Latte oyundan kaldırıldı (Rüzgar kalıyor)
	ruzgar = RuzgarDog.new()
	add_child(ruzgar)
	ruzgar.global_position = door + Vector3(2.5, 0, 0)
	ruzgar.setup(self, door, Rect2(r.position.x - 2.0, door.z - 0.9, r.size.x + 4.0, 1.8))

func _spawn_cats() -> void :
	var spots: = [Vector3(30, 0, -20), Vector3(35, 0, 25), Vector3(14, 0, 8.4), Vector3(-36, 0, 12), Vector3(-55, 0, -30), Vector3(50, 0, -35)]
	var cols: = [Color(0.85, 0.55, 0.25), Color(0.15, 0.15, 0.15), Color(0.9, 0.9, 0.88), Color(0.5, 0.45, 0.4), Color(0.85, 0.55, 0.25), Color(0.35, 0.35, 0.38)]
	for i in spots.size():
		var c: = StreetCat.new()
		c.setup(spots[i], cols[i])
		c.player = player
		add_child(c)
		c.global_position = spots[i]
		c.interact = Interactable.create(c, Vector3(0, 0.3, 0), 1.0, "Kediyi sev", "cat", c)
		cats.append(c)

func claim_seat(tag: String, _near: Vector3, who: NPC) -> Variant:
	var free: Array = []
	for i in world.seats.size():
		var s: Array = world.seats[i]
		if s[2] == tag and not _seat_owner.has(i):
			free.append(i)
	if free.is_empty():
		return null
	var idx: int = free.pick_random()
	_seat_owner[idx] = who
	return world.seats[idx]

func release_seat(seat: Variant) -> void :
	var idx: = world.seats.find(seat)
	if idx >= 0:
		_seat_owner.erase(idx)


func make_noise(pos: Vector3, radius: float, source: Node3D, kind: String = "ses") -> void :
	for n in npcs:
		if not is_instance_valid(n) or not n.visible or not n.has_method("hear"):
			continue
		var d: float = n.global_position.distance_to(pos)
		if d < radius:
			n.hear(pos, source, 1.0 - d / radius, kind)


func on_gunshot(pos: Vector3, shooter: Node3D = null) -> void :
	make_noise(pos, 75.0, shooter, "silah")
	if sanayi != null:
		sanayi.alarm(pos)
	if shooter != player:
		return
	if _gun_report_t > 0.0:
		return
	_gun_report_t = 4.0
	if police.mission_shield():
		return
	events.report("ates", player, null, pos, 3.0, true)

	for u in police.cars + police.officers:
		if is_instance_valid(u) and u.global_position.distance_to(pos) < 70.0:
			Game.add_wanted(maxi(0, 1 - Game.wanted), "Silah sesi! Polis geliyor.")
			police.last_seen = pos
			break

func has_los(a: Vector3, b: Vector3) -> bool:
	var q: = PhysicsRayQueryParameters3D.create(a, b, 1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func in_safe_zone() -> bool:
	var pp: Vector3 = player.vehicle.global_position if player.vehicle != null else player.global_position
	for z in world.safe_zones:
		if pp.distance_to(z[0]) < z[1]:
			return true
	return false

func _on_npc_said(npc: NPC, text: String) -> void :
	if _started and npc.global_position.distance_to(player.global_position) < 14.0:
		hud.show_subtitle(npc.npc_name, text)


func can_be_taunted() -> bool:
	return _started and player.vehicle == null and not hud.dialog_open() and social.taunt_t <= 0.0 and not _in_fight() and Game.wanted == 0

func offer_taunt_response(npc: NPC) -> void :
	if npc.story_action != "":
		npc._resume()
		return
	social.offer_taunt(npc)

func _in_fight() -> bool:
	for n in npcs:
		if is_instance_valid(n) and n.state == NPC.S.FIGHT and n._fight_target == player:
			return true
	return false

func on_npc_attacked(npc: NPC, attacker: Node3D) -> void :
	if attacker != player:
		return
	var aggressor: = npc.state in [NPC.S.FIGHT, NPC.S.CONFRONT, NPC.S.TAUNT] or (npc.hostile_to_player and npc._fight_target == player)
	var key: = npc.npc_id + "_%d" % Game.day
	if not _fight_reported.has(key):
		_fight_reported[key] = true
		events.report("kavga", player, npc, npc.global_position, 2.0, not aggressor)
		if aggressor:
			hud.show_notify("Kendini savunuyorsun.")
	cam.shake(0.25)

func on_player_hit(attacker: Node3D) -> void :
	cam.shake(0.6)
	if attacker is NPC:
		var key: String = attacker.npc_id + "_p_%d" % Game.day
		if not _fight_reported.has(key):
			_fight_reported[key] = true
			events.report("kavga", attacker, player, player.global_position, 2.0, false)

func call_friends(npc: NPC, attacker: Node3D) -> void :
	for n in npcs:
		if is_instance_valid(n) and npc.friends.has(n.npc_id) and not n.is_busy() and n.state != NPC.S.CONFRONT:
			if n.global_position.distance_to(npc.global_position) < 30.0 and n.traits["cesaret"] > 0.5:
				n.say(DialogueDB.line("arkadas_savun", n), 2.5)
				n._fight_target = attacker
				n.set_state(NPC.S.CONFRONT)

func calm_fight_near(pos: Vector3, _mediator: NPC) -> void :
	for n in npcs:
		if is_instance_valid(n) and n.state == NPC.S.FIGHT and n.global_position.distance_to(pos) < 5.0:
			if randf() < 0.15 + 0.35 * n.traits["sabir"]:
				n.say("Tamam, tamam... bu seferlik.", 2.0)
				n._resume()

func player_knocked_out(_attacker: Node3D) -> void :
	if player.down:
		return
	player.down = true
	player.model.set_knocked(true)
	_ko_t = 2.5
	for n in npcs:
		if is_instance_valid(n) and n.state == NPC.S.FIGHT and n._fight_target == player:
			n._resume()

func _wake_after_ko() -> void :
	player.down = false
	player.model.set_knocked(false)
	if Game.wanted > 0:
		police.arrest_player(null)
		return
	if player.last_lethal:

		player.last_lethal = false
		missions.on_busted()
		hospital.wake_player()
		return
	missions.on_busted()
	var lost: = int(Game.money * 0.1)
	Game.money -= lost
	Game.log_money( - lost, "Kayıp")
	Game.money_changed.emit(Game.money)
	Game.health = 50.0
	Game.day_time = fmod(Game.day_time + 3.0, 24.0)
	Game.change_rep(-2, -3)
	family.change_aile(-3)
	_wake_at_home()
	hud.show_dialog("Bayıldın", "Gözlerini kendi yatağında açtın. Mahalleliler seni yerden kaldırıp eve getirmiş; annen başında ağlıyor. Cebinden %d ₺ eksilmiş." % lost, [])

func _kahve_kumar() -> void :
	if not bool(Game.flags.get("kahve_izin", false)):
		hud.show_dialog("Bulvar Kahvehanesi", "Bu oda Rasim'in izni olmadan açılmaz. Önce onunla konuş.", [])
		return
	hud.show_dialog("Bulvar Kahvehanesi · Arka Oda", "Kapalı kapının ardında iskambil ve fişler var. Oyuncular sesini alçaltıp masaya yer açıyor.", [
		["50 ₺ ortaya koy", func(): _kumar_el(50)], 
		["150 ₺ ortaya koy", func(): _kumar_el(150)], 
		["Masadan kalk", Callable()]])

func _kumar_el(bet: int) -> void :
	if not Game.spend(bet, "Bulvar arka oda"):
		return
	var win: = randf() < 0.46
	if win:
		Game.add_money(bet * 2, "Kahvehane kumarı")
	hud.show_dialog("Bulvar Kahvehanesi · Arka Oda", "Bu eli aldın! %d ₺ kazandın." % bet if win else "Bu el gitti. %d ₺ kaybettin." % bet, [
		["Bir el daha", _kahve_kumar], ["Kalk", Callable()]])

func _set_casino_door(allowed: bool) -> void :
	if world == null or not world.shops.has("kahve"):
		return
	var sd: Dictionary = world.shops["kahve"]
	if not sd.has("secret_door"):
		return
	var door: StaticBody3D = sd["secret_door"]
	var shape: CollisionShape3D = sd["secret_door_shape"]
	door.visible = not allowed
	shape.set_deferred("disabled", allowed)

func _casino_door_interact() -> void :
	if bool(Game.flags.get("kahve_izin", false)):
		_set_casino_door(true)
		hud.show_notify("Rasim'in izniyle arka oda açık.")
	else:
		hud.show_dialog("Bulvar Kahvehanesi", "Ahşap kapı kilitli. Kahveci Rasim'den izin almalısın.", [])

func _race_signup() -> void :
	hud.show_dialog("Doğu Pisti", "Bir tur yaklaşık 670 m: start düzlüğü, güney firketesi, şikan, kuzey firketesi ve tekrar start-finiş köprüsü. Kayarak sürüş puan kazandırır.", [
		["Tura katıl", func(): _race_begin()],
		["Vazgeç", Callable()]])

## v0.77.2: yarışı kur — Selim'le konuşunca da doğrudan çağrılır ("Arabana bin" görevi hemen gelir)
func _race_begin() -> void:
	_race_armed = true
	_race_checkpoint = 0
	_race_time = 0.0
	_race_drift = 0.0
	# v0.47.0: pistte araba yoksa yarış yapılamıyordu — start çizgisinin gerisine bir pist arabası konur
	var have: bool = player.vehicle != null
	for c in cars:
		if is_instance_valid(c) and c.global_position.distance_to(world.points["drift_alan"]) < 35.0 and c.kind in ["player_owned", "mission", "race"]:
			have = true
	if not have:
		if _race_car != null and is_instance_valid(_race_car):
			remove_car(_race_car)
		_race_car = spawn_car(Vector3(320.0, 0.4, 2.0), 0.0, "mission", Color(0.95, 0.75, 0.05), "Pist arabası", "rapida")
		hud.show_notify(tr("Arabana bin: start çizgisinin gerisindeki sarı pist arabası."))
	elif player.vehicle == null:
		hud.show_notify(tr("Arabana bin, sonra start çizgisinden geç."))
	else:
		hud.show_notify(tr("Start çizgisinden geç: tur başlasın."))
	missions.refresh_hint.call_deferred()

## Yarış için binilecek araç (pist arabası ya da yakındaki kendi araban)
func race_car_target() -> Variant:
	if _race_car != null and is_instance_valid(_race_car):
		return _race_car.global_position
	for c in cars:
		if is_instance_valid(c) and c.kind in ["player_owned", "mission", "race"] and c.global_position.distance_to(world.points["drift_alan"]) < 35.0:
			return c.global_position
	return null

## v0.27.9: yarış yön oku — oyuncunun üstünde sıradaki kapıyı gösteren 3B ok + kapıda ışık sütunu + haritada hedef
var _race_arrow: Node3D
var _race_beacon: MeshInstance3D
var _race_car: Car = null
var _race_away: = 0.0
var _race_ia: Interactable = null
var _race_result_t: = 0.0
var _race_result: = ""
var _race_in_car: = false
func _race_guide() -> void:
	if not _race_armed:
		if _race_arrow and _race_arrow.visible:
			_race_arrow.visible = false
			_race_beacon.visible = false
			hud.minimap.target = missions.target
		return
	if _race_arrow == null:
		_race_arrow = Node3D.new()
		var mat: = StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.82, 0.1)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.7, 0.05)
		mat.emission_energy_multiplier = 1.6
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.no_depth_test = true
		mat.render_priority = 10
		var shaft: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(0.45, 0.14, 1.6)
		shaft.mesh = bm
		shaft.material_override = mat
		shaft.position = Vector3(0, 0, 0.55)
		_race_arrow.add_child(shaft)
		var head: = MeshInstance3D.new()
		var pm: = PrismMesh.new()
		pm.size = Vector3(1.3, 1.1, 0.14)
		head.mesh = pm
		head.material_override = mat
		head.rotation = Vector3(- PI * 0.5, 0, 0)
		head.position = Vector3(0, 0, -0.75)
		_race_arrow.add_child(head)
		_race_arrow.top_level = true
		add_child(_race_arrow)
		_race_beacon = MeshInstance3D.new()
		var cm: = CylinderMesh.new()
		cm.top_radius = 3.2
		cm.bottom_radius = 3.2
		cm.height = 40.0
		cm.cap_top = false
		cm.cap_bottom = false
		_race_beacon.mesh = cm
		var bmat: = StandardMaterial3D.new()
		bmat.albedo_color = Color(1.0, 0.8, 0.1, 0.22)
		bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_race_beacon.material_override = bmat
		_race_beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_race_beacon)
	var gate: Vector3 = RACE_GATES[mini(_race_checkpoint, RACE_GATES.size() - 1)]
	if player.vehicle == null and _race_checkpoint == 0:
		var rc: Variant = race_car_target()
		if rc != null:
			gate = rc
	var body: Node3D = player.vehicle if player.vehicle != null else player
	var from: = body.global_position + Vector3(0, 3.2 if player.vehicle != null else 2.6, 0)
	var dir: = Vector3(gate.x - from.x, 0, gate.z - from.z)
	_race_arrow.visible = dir.length() > 2.0
	_race_beacon.visible = true
	_race_beacon.global_position = gate + Vector3(0, 20, 0)
	if dir.length() > 0.1:
		_race_arrow.global_position = from + Vector3(0, sin(Time.get_ticks_msec() * 0.004) * 0.12, 0)
		_race_arrow.look_at(_race_arrow.global_position + dir.normalized(), Vector3.UP)
	hud.minimap.target = gate

func _race_update(delta: float) -> void :
	_race_guide()
	# v0.55.0: yarış sırasında ve Selim kavgasında (aşama 28) start masası E tuşunu kapmasın
	if _race_ia != null and is_instance_valid(_race_ia):
		var can: bool = not _race_armed and missions.stage() != 28
		if _race_ia.enabled != can:
			_race_ia.enabled = can
	if not _race_armed:
		if _race_result_t > 0.0:
			_race_result_t -= delta
			hud.set_race_info(_race_result if _race_result_t > 0.0 else "")
		else:
			hud.set_race_info("")
		return
	# v0.47.0: canlı tur bilgisi; pistten çok uzaklaşınca ya da uzun süre araçsız kalınca yarış iptal olur
	var best: float = float(Game.flags.get("pist_rekor", 0.0))
	var info: = tr("DOĞU PİSTİ · Kapı %d/4") % mini(_race_checkpoint, 4) if _race_checkpoint > 0 else tr("DOĞU PİSTİ · Start çizgisinden geç")
	if _race_checkpoint > 0:
		info += tr("  ·  %.1f sn  ·  Drift %d") % [_race_time, int(_race_drift)]
	if best > 0.0:
		info += tr("  ·  Rekorun %.1f sn") % best
	if missions.stage() == 27 and Game.flags.get("a27_talked", false) and not Game.flags.get("a27_won", false):
		info += tr("  ·  Selim: 80 sn")
	hud.set_race_info(info)
	var in_car: = player.vehicle != null
	if in_car != _race_in_car:
		_race_in_car = in_car
		missions.refresh_hint()
		if in_car and _race_checkpoint == 0:
			hud.show_notify(tr("Sarı oku takip et: start çizgisinden geç."))
	var ppos: Vector3 = player.vehicle.global_position if player.vehicle != null else player.global_position
	if ppos.distance_to(Vector3(350, 0, -50)) > 260.0 or (player.vehicle == null and _race_checkpoint > 0):
		_race_away += delta
		if _race_away > (2.0 if player.vehicle == null and _race_checkpoint > 0 else 6.0):
			_race_armed = false
			_race_away = 0.0
			hud.set_race_info("")
			hud.show_notify(tr("Yarış iptal oldu."))
			missions.refresh_hint()
			return
	else:
		_race_away = 0.0
	if player.vehicle == null:
		return
	var car: Car = player.vehicle
	if _race_checkpoint > 0:
		_race_time += delta
		if car.global_position.x > 300.0 and car.global_position.x < 398.0 and car.global_position.z > -215.0 and car.global_position.z < 112.0 and absf(car.speed) > 6.0:
			_race_drift += maxf(0.0, car.slip - 2.5) * delta * 10.0
	var gate: Vector3 = RACE_GATES[_race_checkpoint]
	if car.global_position.distance_to(gate) > 11.0 or absf(car.speed) < 4.0:
		return
	_race_checkpoint += 1
	if _race_checkpoint < RACE_GATES.size():
		missions.refresh_hint()
	if _race_checkpoint == 1:
		hud.show_notify("Tur başladı! Düzlükten güney firketesine bas.")
	elif _race_checkpoint >= RACE_GATES.size():
		_race_armed = false
		var reward: = 150 + mini(300, int(_race_drift * 0.4))
		Game.add_money(reward, "Doğu pisti ödülü")
		var prev: float = float(Game.flags.get("pist_rekor", 0.0))
		var rec: = prev <= 0.0 or _race_time < prev
		if rec:
			Game.flags["pist_rekor"] = _race_time
		# v0.55.0: sonuç artık oyunu durduran pencere değil (araç hızla giderken oyun donup kontrol kayboluyordu);
		# üstteki yarış satırında 8 sn gösterilir ve bildirim düşer
		_race_result = tr("Tur tamamlandı: %.1f saniye\nDrift puanı: %d\nÖdül: %d ₺") % [_race_time, int(_race_drift), reward] + ("\n" + tr("Yeni pist rekorun!") if rec else "")
		_race_result = _race_result.replace("\n", "  ·  ")
		_race_result_t = 8.0
		hud.set_race_info(_race_result)
		Sfx.ui_click()
		missions.ax().on_race_done(_race_time)
	else:
		hud.show_notify("Kapı %d/4 geçti. Sıradaki viraja git." % _race_checkpoint)

func story_talk(action: String) -> void :
	match action:
		"talk_cemil": _cemil_hub()
		"shop_rustem": missions.talk_rustem()
		"talk_hasan": _shop_bakkal()
		"talk_riza": _shop_berber()
		"talk_necati": _shop_cay()
		"talk_firin": _shop_firin()
		"talk_selim": _muhbir()
		"talk_giyim": _shop_clothes()
		"talk_sanayi": _shop_garage()
		"talk_uzi_gng": pass
		"talk_auction_manager": auction.manager_talk()
		"talk_auction_assistant": auction.assistant_talk()
		"talk_ayse": hud.show_dialog("Ayşe Teyze", ["Gel yavrum, bir kahve içer misin?", "Bu mahalle eskiden ne güzeldi...", "Aman evladım, şu Çakallardan uzak dur."].pick_random(), [])

func _uzi_gng_talk() -> void :
	if demo_story.interact_uzi():
		return
	hud.show_dialog("Uzi · GNG Stüdyo", "Burası benim yerim. Önde GNG koleksiyonu var; arkada kayıt alıp kalıyorum. Beğendiğin parçaya bak.", [
		["GNG koleksiyonunu incele", func(): _shop_gng()], 
		["Stüdyo hakkında konuş", func(): hud.show_dialog("Uzi", "Gündüz dükkânı açıyorum, gece kayıt yapıyorum. Arka oda benim yaşam alanım.", [])], 
		["Kapat", Callable()]])


func _cemil_hub() -> void :
	if demo_story.interact_cemil():
		return
	if not side.harac_available():
		missions.talk_cemil()
		return
	hud.show_dialog("Kara Cemil", "Ne var, ne yok? İş konuşalım.", [
		["Hikâye: " + MissionManager.TITLES[mini(missions.stage(), MissionManager.TITLES.size() - 1)], func(): missions.talk_cemil()], 
		["Yan iş: Haraç Turu (bakkal, berber, fırıncı)", func(): side.start_harac()], 
		["Kapat", Callable()]])

func _shop_bakkal() -> void :
	if _esnaf_refuses("hasan", "Bakkal Hasan"):
		return
	var ch: Array = []
	var pm: float = neighborhood.price_mult("hasan")
	# v0.59.0: resimli raf — ürüne tıklayınca fotoğraflı ürün sayfası
	for id in ["ekmek", "simit", "ayran", "su", "kola", "cips", "cikolata", "bandaj", "cicek"]:
		ch.append(ProductArt.item_line(hud, "Bakkal Hasan", id, func(): _shop_bakkal(), pm))
	_add_harac(ch, "hasan")
	ch.append(["Kapat", Callable()])
	var text: = "Hoş geldin evladım. Ne lazım?"
	if Game.zones.get("Çarşı", "") == "biz":
		text = "Hoş geldin... Haracı Cemil'in çocuklarına verdik, merak etme. Ne lazım?"
	hud.show_dialog("Bakkal Hasan", tr(text) + _esnaf_note("hasan"), ch)

func _shop_berber() -> void :
	if _esnaf_refuses("riza", "Berber Rıza"):
		return
	var ch: Array = []
	ch.append(["Saç modeli değiştir", func(): _berber_hair()])
	ch.append(["Tıraş / sakal", func(): _berber_shave()])
	ch.append(["Saç boyası", func(): _berber_color()])
	ch.append(["Kafa masajı ve kolonya (20 ₺)", func():
		if Game.spend(20, "Berber"):
			Game.regen_stamina(25.0)
			hud.show_notify("Rıza kafana bir masaj yaptı, limon kolonyası serpti. Dinçleştin.")])
	_add_harac(ch, "riza")
	ch.append(["Kapat", Callable()])
	hud.show_dialog("Berber", tr("Otur bakalım delikanlı. Saç mı, sakal mı?") + _esnaf_note("riza"), ch)

const SAC_MODELLERI: = [["fade", "Fade (yanlar sıfır, üstü kıvırcık)", 60], ["buzz", "Asker tıraşı (üç numara)", 40], ["short", "Klasik kısa", 50],
	["undercut", "Undercut (yana taranmış)", 80], ["pompadour", "Pompadour (önü kabarık)", 90], ["slick", "Geriye taranmış (jöleli)", 70],
	["kivircik", "Kıvırcık üst", 70], ["mohawk", "Mohikan", 100], ["topuz", "Topuz (uzun, toplanmış)", 90], ["afro", "Afro", 110], ["dense_curls", "Gür bukleler", 90]]

func _apply_look(msg: String) -> void :
	Game.outfit_changed.emit(Game.outfit)
	if Game.wanted > 0:
		Game.add_wanted(-1)
		msg += " Polis seni daha zor tanır."
	hud.show_notify(msg)

func _berber_hair() -> void :
	var ch: Array = []
	var cur: String = str(Game.flags.get("sac_modeli", "fade"))
	for m in SAC_MODELLERI:
		var id: String = m[0]
		var price: int = m[2]
		ch.append(["%s — %d ₺%s" % [m[1], price, "  (şu an)" if id == cur else ""], func():
			if id == cur:
				hud.show_notify("Bu model zaten sende.")   # v0.58.0: menü kapanıp kalmasın
				_berber_hair.call_deferred()
				return
			if Game.spend(price, "Berber: saç"):
				Game.flags["sac_modeli"] = id
				Game.day_time = minf(Game.day_time + 0.5, 23.95)
				_apply_look("Yeni saç modelin hazır: %s." % m[1])
				_berber_hair()])
	ch.append(["Geri", func(): _shop_berber()])
	hud.show_dialog("Berber · Saç modeli", "Aynaya bak, hangisini istersin?", ch)

func _berber_shave() -> void :
	var cur: String = str(Game.flags.get("sakal", "stubble"))
	var opts: = [["clean", "Sinek kaydı tıraş (ustura)", 40, "Ustura tenine değdi, sıcak havlu, kolonya... Yüzün bebek gibi."],
		["stubble", "Üç günlük sakal (makineyle düzelt)", 30, "Sakalını makineyle düzeltti; sert ve bakımlı."],
		["mustache", "Pala bıyık (sakal tıraş, bıyık kalır)", 40, "Bıyıklar burgulu, mahallenin delikanlısı gibi oldun."],
		["goatee", "Keçi sakal + bıyık", 50, "Çeneye keçi sakalı şekillendirdi."],
		["beard", "Tam sakal (sakal ekimi gibi gür)", 120, "Sakalını uzatmış gibi gür ve dolgun yaptı; bakım yağı da sürdü."]]
	var ch: Array = []
	for o in opts:
		var id: String = o[0]
		var price: int = o[2]
		var txt: String = o[3]
		ch.append(["%s — %d ₺%s" % [o[1], price, "  (şu an)" if id == cur else ""], func():
			if id == cur:
				hud.show_notify("Sakalın zaten böyle.")
				_berber_shave.call_deferred()
				return
			if Game.spend(price, "Berber: tıraş"):
				Game.flags["sakal"] = id
				Game.flags["sakal_gun"] = Game.day
				Game.day_time = minf(Game.day_time + 0.3, 23.95)
				Sfx.play("click", -10.0, 1.6)
				_apply_look(txt)
				_berber_shave()])
	ch.append(["Geri", func(): _shop_berber()])
	hud.show_dialog("Berber · Tıraş", "Ustura mı, makine mi? Sakalı ne yapalım?", ch)

func _berber_color() -> void :
	var ch: Array = []
	for c in [["Siyah", Color(0.07, 0.05, 0.04), 50], ["Kumral", Color(0.32, 0.2, 0.1), 50], ["Kestane", Color(0.42, 0.22, 0.1), 60], ["Sarı boya", Color(0.85, 0.7, 0.35), 80],
			["Platin", Color(0.88, 0.86, 0.8), 120], ["Kızıl", Color(0.55, 0.15, 0.05), 90], ["Kül gri", Color(0.55, 0.55, 0.55), 90]]:
		var col: Color = c[1]
		var price: int = c[2]
		ch.append(["%s (%d ₺)" % [c[0], price], func():
			if Game.spend(price, "Berber: boya"):
				Game.hair_color = col
				_apply_look("Saçın boyandı: %s." % c[0])])
	ch.append(["Geri", func(): _shop_berber()])
	hud.show_dialog("Berber · Saç boyası", "Hangi renk?", ch)



func ocak_hasilat() -> int:
	var owned: = 0
	for z in Game.zones:
		if Game.zones[z] == "biz":
			owned += 1
	return 80 + owned * 25

func _shop_cay() -> void :
	var ch: Array = [["Çay iç (bedava, ocak senin)", func():
		Game.regen_stamina(40)
		Game.health = minf(100.0, Game.health + 5.0)
		hud.show_notify("Tavşan kanı çay... Dedenin ocağında başka güzel.")]]
	if int(Game.flags.get("ocak_hasilat_gun", -1)) != Game.day:
		var amt: = ocak_hasilat()
		ch.insert(0, ["Ocağın günlük hasılatını al (%d ₺)" % amt, func():
			Game.flags["ocak_hasilat_gun"] = Game.day
			Game.add_money(amt, "Hırt Çay Ocağı hasılatı")
			hud.show_notify("Necati kasayı uzattı: %d ₺. \"Hasan Abi'nin ocağı hiç boş kalmaz.\"" % amt)])
	neighborhood.add_choices(ch, "necati")
	ch.append(["Kapat", Callable()])
	hud.show_dialog("Çaycı Necati", ["Hasan Abi'nin ocağında yirmi yıl çay demledim, şimdi senin için demliyorum.", 
		"Çakallar dün akşam parkta toplanmışlar, haberin olsun.", "Necmi'nin adamları Yokuşbaşı'ndaki kıraathanede takılıyor.", 
		"Yokuşbaşı'nın kapısında hep iki adam bekler, kartı olmayanı sokmazlar.", "Polis bu aralar ocağın etrafında çok dolaşıyor.", 
		"Cemil Abi dedenin masasına kimseyi oturtmuyor, bilesin."].pick_random(), ch)

func _shop_firin() -> void :
	if _esnaf_refuses("bayram", "Fırıncı Bayram"):
		return
	var ch: Array = []
	var p10: int = neighborhood.price("bayram", 10)
	var p25: int = neighborhood.price("bayram", 25)
	ch.append(ProductArt.line(hud, "Fırıncı Bayram", "simit", "Taze simit (burada ye)", p10, "Fırından yeni çıkmış, susamlı. +10 can", func():
		if Game.spend(p10):
			Game.health = minf(100.0, Game.health + 10.0)
			hud.show_notify("Fırından yeni çıkmış, susamlı."), func(): _shop_firin()))
	ch.append(ProductArt.line(hud, "Fırıncı Bayram", "pogaca", "Poğaça + ayran (burada ye)", p25, "Peynirli poğaça, yanında ayran. +25 can, +50 dayanıklılık", func():
		if Game.spend(p25):
			Game.health = minf(100.0, Game.health + 25.0)
			Game.regen_stamina(50)
			hud.show_notify("Karnın doydu."), func(): _shop_firin()))
	# v0.59.0: paket ürünler
	var fm: float = float(p10) / 10.0
	for id in ["ekmek", "simit", "pogaca", "kurabiye"]:
		ch.append(ProductArt.item_line(hud, "Fırıncı Bayram", id, func(): _shop_firin(), fm))
	_add_harac(ch, "bayram")
	ch.append(["Kapat", Callable()])
	var text: String = ["Sabah beşte kalkarım, ilk ekmek altıda çıkar.", "Rahmetli deden her sabah buradan iki simit alırdı, biri kedilere.", 
		"Çakallar ekmek parası bile vermeden alıp gidiyordu..."].pick_random()
	if Game.zones.get("Çarşı", "") == "biz":
		text = "Haracı Cemil'in çocuklarına verdik. Ama kimse ekmeğimi bedava almıyor artık, sağ ol."
	hud.show_dialog("Fırıncı Bayram", tr(text) + _esnaf_note("bayram"), ch)


var extra_people: Dictionary = {}

func _spawn_extra_people() -> void :
	var P: Dictionary = world.points
	var defs: = {
		"ybakkal": ["Bakkal Ziya", P["ybakkal"] + Vector3(0.6, 0, -1.1), - PI * 0.5, 
			{"gender": "m", "age": "yasli", "style": "coat", "top": Color(0.4, 0.36, 0.3), "bottom": Color(0.25, 0.24, 0.22), "hair": "kasket", 
			"accent": Color(0.22, 0.2, 0.18), "beard": true, "hair_col": Color(0.6, 0.6, 0.58), "build": 1.1, "apron": true}], 
		"yberber": ["Berber Şükrü", P["yberber"] + Vector3(0.4, 0, 0.2), - PI * 0.5, 
			{"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.92, 0.92, 0.9), "bottom": Color(0.1, 0.1, 0.12), "hair": "short", 
			"hair_col": Color(0.08, 0.06, 0.05), "stubble": false, "beard": false, "build": 0.95, "nose": 1.3}], 
		# v0.30.0: eski MİT'çi — eskimiş bej trençkot, koyu gözlük, yüzünde patlama izi, baston
		"bedri": ["Kör Bedri", P["bedri"], PI, 
			{"gender": "m", "age": "yasli", "style": "coat", "top": Color(0.5, 0.44, 0.32), "bottom": Color(0.18, 0.17, 0.16), "hair": "bald", 
			"beard": true, "hair_col": Color(0.55, 0.55, 0.52), "build": 1.05, "nose": 1.4, "accent": Color(0.1, 0.1, 0.1),
			"glasses": "sun", "scar": true, "cane": true, "shoes": "dress"}], 
		"kumarcı_1": ["İskambilci Veli", P["kahve_arka_oda"] + Vector3(-2.4, 0, -1.4), PI, 
			{"gender": "m", "age": "orta", "style": "coat", "top": Color(0.19, 0.22, 0.26), "hair": "short", "stubble": true, "build": 1.05}], 
		"kumarcı_2": ["Bahisçi Tuncay", P["kahve_arka_oda"] + Vector3(2.4, 0, -1.4), PI, 
			{"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.38, 0.17, 0.12), "hair": "short", "beard": true, "build": 1.0}], 
		"konser_guvenlik_1": ["Güvenlik Murat", P["konser_kontrol"] + Vector3(-9, 0, 1), 0.0, 
			{"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.06, 0.075, 0.095), "bottom": Color(0.06, 0.07, 0.08), "hair": "short", "build": 1.18}], 
		"konser_guvenlik_2": ["Güvenlik Efe", P["konser_kontrol"] + Vector3(9, 0, 1), 0.0, 
			{"gender": "m", "age": "genc", "style": "shirt", "top": Color(0.07, 0.08, 0.11), "bottom": Color(0.07, 0.08, 0.09), "hair": "fade", "build": 1.1}], 
		"konser_guvenlik_3": ["Güvenlik Kenan", P["konser_giris"] + Vector3(-6.5, 0, 10.8), 0.0, 
			{"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.05, 0.06, 0.08), "bottom": Color(0.06, 0.07, 0.08), "hair": "bald", "beard": true, "build": 1.22}], 
		"konser_guvenlik_4": ["Güvenlik Burak", P["konser_giris"] + Vector3(6.5, 0, 10.8), 0.0, 
			{"gender": "m", "age": "genc", "style": "shirt", "top": Color(0.05, 0.06, 0.08), "bottom": Color(0.06, 0.07, 0.08), "hair": "short", "build": 1.15}], 
		"konser_guvenlik_5": ["Güvenlik Serkan", P["konser_kontrol"] + Vector3(0, 0, -0.9), 0.0, 
			{"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.06, 0.07, 0.09), "bottom": Color(0.06, 0.07, 0.08), "hair": "fade", "stubble": true, "build": 1.12}], 
		"konser_guvenlik_6": ["Güvenlik Okan", P["konser_kontrol"] + Vector3(-12.0, 0, 2.4), 0.0, 
			{"gender": "m", "age": "genc", "style": "shirt", "top": Color(0.06, 0.07, 0.09), "bottom": Color(0.06, 0.07, 0.08), "hair": "short", "build": 1.08}], 
		"konser_guvenlik_7": ["Özel Güvenlik Volkan", Vector3(214.0, 0, -180.2), 0.0, 
			{"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.02, 0.02, 0.025), "bottom": Color(0.03, 0.03, 0.035), "hair": "bald", "beard": true, "build": 1.25}], 
		"konser_guvenlik_8": ["Özel Güvenlik Hakan", Vector3(229.0, 0, -180.2), 0.0, 
			{"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.02, 0.02, 0.025), "bottom": Color(0.03, 0.03, 0.035), "hair": "fade", "stubble": true, "build": 1.2}], 
		"konser_guvenlik_9": ["Özel Güvenlik Tuna", Vector3(243.0, 0, -180.2), 0.0, 
			{"gender": "m", "age": "genc", "style": "shirt", "top": Color(0.02, 0.02, 0.025), "bottom": Color(0.03, 0.03, 0.035), "hair": "short", "build": 1.18}], 
		"konser_guvenlik_10": ["Özel Güvenlik Barış", Vector3(258.0, 0, -180.2), 0.0, 
			{"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.02, 0.02, 0.025), "bottom": Color(0.03, 0.03, 0.035), "hair": "short", "beard": true, "build": 1.22}], 
		"konser_vip_guvenlik": ["Sahne Arkası Güvenliği Tolga", P.get("konser_vip_kapi", P["konser_sef"]) + Vector3(-2.3, 0, 0), 0.0, 
			{"gender": "m", "age": "orta", "style": "suit", "top": Color(0.04, 0.04, 0.05), "bottom": Color(0.04, 0.04, 0.05), "hair": "short", "beard": true, "build": 1.2}], 
		"konser_barmen_1": ["Barmen Deniz", P.get("konser_bar_sol", P["konser_sef"]) + Vector3(-9.5, 0, 0), PI * 0.5, 
			{"gender": "m", "age": "genc", "style": "shirt", "top": Color(0.08, 0.08, 0.09), "bottom": Color(0.07, 0.07, 0.08), "hair": "fade", "stubble": true, "build": 0.98}], 
		"konser_barmen_2": ["Barmen Ece", P.get("konser_bar_sag", P["konser_sef"]) + Vector3(9.5, 0, 0), - PI * 0.5, 
			{"gender": "f", "age": "genc", "style": "shirt", "top": Color(0.08, 0.08, 0.09), "bottom": Color(0.07, 0.07, 0.08), "hair": "long", "build": 0.92}], 
		"konser_vip_barmen": ["VIP Barmen Kaan", P.get("konser_vip_barmen", P["konser_sef"]), PI * 0.5, 
			{"gender": "m", "age": "orta", "style": "suit", "top": Color(0.1, 0.08, 0.06), "bottom": Color(0.05, 0.05, 0.06), "hair": "short", "beard": true, "build": 1.0}], 
		"act_fikret": ["Mezatçı Fikret", P["acik_artirma"] + Vector3(-3.5, 0, -2.0), PI, 
			{"gender": "m", "age": "yasli", "style": "suit", "top": Color(0.35, 0.22, 0.14), "bottom": Color(0.2, 0.18, 0.16), "hair": "kasket", 
			"hair_col": Color(0.7, 0.7, 0.68), "beard": false, "stubble": true, "build": 1.1, "nose": 1.3}], 
		"act_selim": ["Drift Selim", Vector3(309.0, 0, -20.0), - PI * 0.5, 
			{"gender": "m", "age": "genc", "style": "puffer", "top": Color(0.95, 0.45, 0.05), "bottom": Color(0.1, 0.1, 0.12), "hair": "fade", 
			"hair_col": Color(0.1, 0.08, 0.06), "stubble": true, "build": 1.0, "skinny": true, "shoes": "sneaker", "shoe_col": Color(0.95, 0.95, 0.95)}], 
		"act_husamettin": ["Hüsamettin Amca", P.get("ofis_misafir", P["cemil"]), - PI * 0.5, 
			{"gender": "m", "age": "yasli", "style": "suit", "top": Color(0.42, 0.38, 0.3), "bottom": Color(0.3, 0.28, 0.24), "hair": "kasket", 
			"hair_col": Color(0.88, 0.88, 0.86), "beard": false, "stubble": true, "build": 0.95, "nose": 1.35, "accent": Color(0.6, 0.12, 0.1)}], 
		"act_haydar": ["Kasap Haydar", P["park"] + Vector3(4.0, 0, 3.0), PI, 
			{"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.9, 0.88, 0.84), "bottom": Color(0.15, 0.15, 0.17), "hair": "bald", 
			"beard": true, "hair_col": Color(0.12, 0.1, 0.08), "build": 1.4, "height": 1.04, "apron": true, "nose": 1.45}], 
		"konser_sef": ["Organizasyon Şefi Selin", P["konser_sef"], PI * 0.5, 
			{"gender": "f", "age": "orta", "style": "coat", "top": Color(0.28, 0.15, 0.24), "bottom": Color(0.1, 0.1, 0.12), "hair": "long", "build": 0.96}], 
	}
	# v0.58.1: Modifiyeci Tuncay atölyede, liftin yanında durur; yanına gidip E'ye basınca modifiye menüsü açılır
	if P.has("modifiye_usta"):
		defs["tuncay_usta"] = ["Modifiyeci Tuncay", P["modifiye_usta"], - PI * 0.5, 
			{"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.12, 0.22, 0.42), "bottom": Color(0.12, 0.2, 0.36), "hair": "fade", 
			"hair_col": Color(0.08, 0.06, 0.05), "beard": true, "build": 1.08, "apron": false, "shoes": "sneaker", "shoe_col": Color(0.1, 0.1, 0.1)}]
	# v0.24: Bulvar Çayhanesi'nin babaları (kumar masalarında oturur)
	var WD = load("res://scripts/world/west_district.gd")
	for bi in WD.BABALAR.size():
		var bd: Array = WD.BABALAR[bi]
		var st: Array = WD.seat(int(bd[1]), int(bd[2]))
		var lk: Dictionary = (bd[3] as Dictionary).duplicate()
		lk["gender"] = "m"
		defs["baba_%d" % bi] = [bd[0], st[0], st[1], lk]
	# v0.78.0: Bulvar Kahvehanesi'nin kaba dayıları — okey masalarında ve çay masasında oturur
	var DAYI_NAMES: = ["Kabadayı Rıza", "Dayı Sabri", "Topal Necati", "Sarı Cevdet", "Kel Mahmut", "Bıyık Ramazan", "Dayı Hüsnü", "Çolak Fikri", "Gaddar Kemal", "Pala Şükrü"]
	var dl: Array = P.get("kahve_dayilar", [])
	for di in mini(dl.size(), DAYI_NAMES.size()):
		var dd: Array = dl[di]
		var tops: = [Color(0.22, 0.2, 0.18), Color(0.3, 0.24, 0.16), Color(0.16, 0.18, 0.2), Color(0.35, 0.3, 0.26), Color(0.18, 0.14, 0.12)]
		defs["dayi_%d" % di] = [DAYI_NAMES[di], dd[0], dd[1], {"gender": "m", "age": "yasli" if di % 3 == 0 else "orta", "style": "coat" if di % 2 == 0 else "shirt",
			"top": tops[di % tops.size()], "bottom": Color(0.14, 0.13, 0.12), "hair": ["kasket", "bald", "short", "kasket", "bald"][di % 5],
			"hair_col": Color(0.55, 0.53, 0.5) if di % 3 == 0 else Color(0.1, 0.08, 0.06), "beard": di % 2 == 1, "stubble": true,
			"build": 1.25 + float(di % 3) * 0.1, "nose": 1.3 + float(di % 2) * 0.15, "scar": di % 4 == 2}]
	if P.has("cayci_ramiz"):
		defs["cayci_ramiz"] = ["Çaycı Ramiz", P["cayci_ramiz"], PI, {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.95, 0.93, 0.88), "apron": true, "hair": "short", "stubble": true}]
	for id in defs:
		if DemoGate.enabled() and id == "yberber":
			continue
		var d: Array = defs[id]
		var ip: = IndoorPerson.new()
		var look: Dictionary = d[3]
		look["skin"] = People.SKINS[absi(hash(id)) % People.SKINS.size()]
		ip.setup(id, d[0], look, {"main": {"pos": d[1], "yaw": d[2], "pose": "sit" if (id == "act_husamettin" or id.begins_with("baba_") or id.begins_with("dayi_")) else ""}}, [[0.0, "main"]])
		ip.player = player
		ip.set_meta("owner", self)
		add_child(ip)
		if id == "tuncay_usta":
			ip.interact = Interactable.create(ip, Vector3(0, 1.0, 0), 2.4, "Modifiyeci Tuncay ile konuş", "modifiye")
		else:
			ip.interact = Interactable.create(ip, Vector3(0, 1.0, 0), 2.2, "Konuş: " + str(d[0]), "indoor", ip)
		ip.update_schedule(0.0, true)
		ip.said.connect( func(who, t):
			if _started and who.global_position.distance_to(player.global_position) < 10.0:
				hud.show_subtitle(who.display_name, t))
		extra_people[id] = ip
	extra_people["ybakkal"].mumbles = ["Kaçak çay geldi, kaçak!", "Necmi abi borcunu yine ödemedi...", "Ekmek bitti, ekmek!"]
	if extra_people.has("yberber"):
		extra_people["yberber"].mumbles = ["Sıradaki!", "Ense tıraşı yapalım mı?", "Kolonya, kolonya..."]
	if extra_people.has("tuncay_usta"):
		extra_people["tuncay_usta"].mumbles = ["Getir arabayı, liftin önüne çek.", "Jant mı, kaplama mı? Her şey var.", "Turbo takalım, uçsun!"]
	extra_people["bedri"].mumbles = ["Hıh...", "Hurda alırım, hurda...", "Gözüm görmez ama kulağım iyi duyar.", "Telsiz yalan söylemez...", "Ankara o kış çok soğuktu...", "Ayak sesi... tanıdık."]
	var dl2: Array = P.get("kahve_dayilar", [])
	for di in DAYI_NAMES.size():
		var did: = "dayi_%d" % di
		if extra_people.has(did):
			var okey: bool = di < dl2.size() and bool((dl2[di] as Array)[2])
			extra_people[did].mumbles = ["Taşı çek, oyalanma dayı!", "Okey bende, kimse sevinmesin.", "Çifte gidiyorum, haberiniz olsun.", "Bitti! Yaz göstergeden.", "Yine mi sen? Hile var bu işte.", "Çaycı! Çaylar nerde kaldı?"] if okey else ["Bu memleket eskisi gibi değil be...", "Çaycı! İki çay, demli olsun.", "Maç akşam kaçta?", "Bizim zamanımızda kabadayılık vardı, şimdi hepsi velet.", "Ne bakıyon? İşine bak."]
	for id in ["kumarcı_1", "kumarcı_2"]:
		extra_people[id].mumbles = ["Kartları karıştır...", "Dışarıya tek kelime yok.", "Bir el daha?", "Fişleri say."]
	for id in ["konser_guvenlik_1", "konser_guvenlik_2", "konser_guvenlik_3", "konser_guvenlik_4", "konser_guvenlik_5", "konser_guvenlik_6", "konser_guvenlik_7", "konser_guvenlik_8", "konser_guvenlik_9", "konser_guvenlik_10"]:
		extra_people[id].mumbles = ["Biletleri hazır tutun.", "Çanta kontrolü bu tarafta.", "Dedektörden tek tek geçin.", "Kuyruğu bozmayalım."]
	extra_people["konser_vip_guvenlik"].mumbles = ["Sahne arkası VIP.", "Liste bende."]
	for id in ["konser_barmen_1", "konser_barmen_2", "konser_vip_barmen"]:
		extra_people[id].mumbles = ["Buzlu mu olsun?", "Sıradaki!", "Bira soğuk, rakı hazır."]
	extra_people["act_fikret"].mumbles = ["Kim verir? Kim verir?", "Tokmak iniyor...", "Murat 131, temiz, tek sahibinden!"]
	extra_people["act_selim"].mumbles = ["Rekor bende!", "Lastik yakmayan adam mı olur?", "Bahis var mı bahis?"]
	extra_people["act_husamettin"].mumbles = ["Hasan... Hasan...", "Tik tak, tik tak...", "Çayın tavşan kanı olsun evlat."]
	extra_people["act_haydar"].mumbles = ["Satırı bıraktım...", "Hava güzel bugün.", "Çocuklar, top yola kaçmasın!"]
	extra_people["konser_sef"].mumbles = ["Işıkları kontrol edin.", "Sahne sırası hazır mı?", "VIP odasını da açın."]


func talk(pid: String) -> void :
	var ip: IndoorPerson = extra_people.get(pid)
	if ip:
		ip.face_player(4.0)
	if pid == "bedri":
		missions.talk_bedri()
	elif pid.begins_with("kumarcı_"):
		_kahve_kumar()
	elif pid.begins_with("konser_guvenlik"):
		concert.security_talk(pid)
	elif pid == "konser_vip_guvenlik":
		concert.backstage_guard_talk()
	elif pid.begins_with("konser_barmen"):
		concert.bar_talk(false)
	elif pid == "konser_vip_barmen":
		concert.bar_talk(true)
	elif pid == "konser_sef":
		if not missions.ax().talk_chief():
			concert.chief_talk()
	elif pid.begins_with("act_"):
		missions.ax().talk(pid)
	elif pid.begins_with("baba_"):
		rivals.talk_baba(pid)
	elif pid.begins_with("dayi_"):
		_dayi_talk(pid)
	elif pid == "cayci_ramiz":
		hud.show_dialog("Çaycı Ramiz", ["Çayınız tavşan kanı abi, babaların masasına önce.", "Burada kim kazanırsa çay ondan. Kural bu.", "Koca Reis'in yanına sakın kartsız oturma."].pick_random(), [["Eyvallah", Callable()]])
	else:
		district_shop(pid)



## v0.78.0: Bulvar Kahvehanesi dayıları — kaba konuşur; okey masasındakiler bir el okeye oturtur
func _dayi_talk(pid: String) -> void:
	var ip: IndoorPerson = extra_people.get(pid)
	var nm: String = ip.display_name if ip else "Dayı"
	var di: = int(pid.substr(5))
	var dl: Array = world.points.get("kahve_dayilar", [])
	var okey: bool = di < dl.size() and bool((dl[di] as Array)[2])
	var lines: = ["Ne var delikanlı? Masaya gölge etme.", "Senin baban kimdi? Hıh, tanırım... İyi adamdı, sen ona benzemedin.", "Burada sesini alçak tut. Bulvar'ın kahvesi burası.", "Bizim zamanımızda kabadayının sözü senetti. Şimdikiler telefona gömülmüş."]
	var ch: Array = []
	if okey:
		ch.append(["Bir el okey — 50 ₺ bahis", func(): _dayi_okey(nm, 50)])
		ch.append(["Bir el okey — 200 ₺ bahis", func(): _dayi_okey(nm, 200)])
	ch.append(["Çay ısmarla (masaya) — 20 ₺", func():
		if Game.spend(20, "Kahvehane çay"):
			Game.change_rep(1, 0)
			hud.show_dialog(nm, "Eyvallah delikanlı. Adamlık para ile olmaz ama çayla başlar.", [["Afiyet olsun", Callable()]])])
	ch.append(["Yoluma bakayım", Callable()])
	hud.show_dialog(nm, lines[(di + Game.day) % lines.size()], ch)

func _dayi_okey(nm: String, bet: int) -> void:
	if Game.money < bet:
		hud.show_notify("Bahse yetecek paran yok.")
		return
	var you: = randi_range(0, 100) + int(Game.flags.get("okey_tecrube", 0)) * 2
	var them: = randi_range(35, 110)   # dört kişilik masa: kazanma şansı ~%25
	Game.flags["okey_tecrube"] = mini(int(Game.flags.get("okey_tecrube", 0)) + 1, 10)
	Game.day_time = minf(Game.day_time + 0.5, 23.95)
	var t: = ""
	if you > them:
		Game.add_money(bet * 3, "Okey")
		t = "Taşları dizdin, okeyi yere vurdun: \"Bitti!\" Masadaki üç dayı da sana ödedi. +%d ₺" % (bet * 3)
	else:
		Game.spend(bet, "Okey")
		t = "%s ıstakayı çevirdi: \"Çifte bitti, yaz!\" -%d ₺" % [nm, bet]
	hud.show_dialog("Okey", t, [["Bir el daha (%d ₺)" % bet, func(): _dayi_okey(nm, bet)], ["Kalk", Callable()]])

func district_shop(kind: String) -> void :
	if DemoGate.enabled() and kind == "yberber":
		hud.show_notify(DemoGate.message("Berber Şükrü"))
		return
	var ours: bool = Game.zones.get("Yokuşbaşı", "") == "biz"
	var who: = "Bakkal Ziya" if kind == "ybakkal" else "Berber Şükrü"
	if not ours and territory.district_hostile():
		hud.show_dialog(who, "Defol! Bütün mahalle seni arıyor, burada görürlerse dükkânımı yakarlar!", [])
		return
	if not ours and not territory.player_permitted():
		hud.show_dialog(who, "Sen buralı değilsin... Kartın da yok. Çabuk git, çocuklara haber vermeden.", [])
		return
	var mult: = 1.0 if ours else 1.5
	var ch: Array = []
	if kind == "ybakkal":
		for id in ["simit", "ayran", "bandaj"]:
			var it: Dictionary = Game.ITEMS[id]
			var price: = int(round(int(it["fiyat"]) * mult))
			ch.append(["%s — %d ₺" % [it["ad"], price], func():
				if Game.can_add(id) and Game.spend(price):
					Game.add_item(id)
					hud.show_notify(it["ad"] + " alındı.")
				elif not Game.can_add(id):
					hud.show_notify("Çantan dolu!")])
		ch.append(["Kaçak çay paketi — %d ₺ (dayanıklılık doldurur, hemen içersin)" % int(15 * mult), func():
			if Game.spend(int(15 * mult)):
				Game.stamina = 100.0
				Game.stamina_changed.emit(100.0)
				hud.show_notify("Demli kaçak çay... Ayıldın.")])
	else:
		ch.append(["Ense tıraşı + kolonya — %d ₺ (aranma -1)" % int(40 * mult), func():
			if Game.spend(int(40 * mult)):
				if Game.wanted > 0:
					Game.add_wanted(-1)
				Game.hair_color = Color(0.07, 0.05, 0.04)
				Game.outfit_changed.emit(Game.outfit)
				hud.show_notify("Şükrü usta seni tanınmaz hâle getirdi.")])
		ch.append(["Kulak misafiri ol (Çakal dedikodusu) — %d ₺" % int(20 * mult), func():
			if Game.spend(int(20 * mult)):
				hud.show_dialog(who, ["Kasap Haydar'ın kaburgaları hâlâ sızlıyormuş, ama intikam yemini etmiş.", 
					"Tilki Remzi, Necmi Oto Galeri'den çıkmıyor; arka kapıyı hep açık bırakır, kaçmak için.", 
					"Necmi kıraathanenin arka odasında uyuyor. Altıpatları yastığının altında.", 
					"Kapıdaki nöbetçiler gece yarısı nöbet değiştirir; o beş dakikada kapı boş kalır."].pick_random(), [])])
	if ours:
		var hid: = "y_" + kind
		if int(Game.flags.get("harac_" + hid, -1)) != Game.day:
			ch.insert(0, ["Haraç al (60 ₺)", func():
				Game.flags["harac_" + hid] = Game.day
				Game.add_money(60, "Yokuşbaşı haracı")
				hud.show_notify("%s haracı ödedi." % who)])
	ch.append(["Kapat", Callable()])
	var text: String
	if ours:
		text = "Hoş geldin reis... Necmi gitti, artık sen varsın. Ne lazım?" if kind == "ybakkal" else "Buyur reis, otur. Yokuşbaşı'nın en iyi ustura ustası benim, Necmi'yi de ben tıraş ederdim."
	else:
		text = "Misafirsin diye satıyorum ama fiyat da misafir fiyatı. Beğenmezsen kapı orada." if kind == "ybakkal" else "Kartlısın, tamam... Otur bakalım. Ama yamuk bir şey yaparsan usturam keskin, haberin olsun."
	hud.show_dialog(who, text, ch)


func _add_harac(ch: Array, id: String) -> void :
	if side.harac_pending(id):
		ch.insert(0, ["Cemil'in payını al (haraç)", func(): side.collect_harac(id)])
	if neighborhood != null:
		neighborhood.add_choices(ch, id)

## v0.45.0: bize bakışı "düşmanca" ve öfkeli esnaf hizmet vermez
func _esnaf_refuses(id: String, title: String) -> bool:
	if neighborhood == null or not neighborhood.refuses(id):
		return false
	hud.show_dialog(title, ["Sana satacak malım yok. Git başka yerden al.", "Dükkânıma adım atma, yaptıklarını unutmadım.", "Kapı orada. Sana hizmet yok."].pick_random(), [])
	return true

func _esnaf_note(id: String) -> String:
	return ("\n\n" + neighborhood.attitude_note(id)) if neighborhood != null else ""

func _muhbir() -> void :
	hud.show_dialog("Muhbir Selim", "Bilgi bedava değil ama... 60 lira ver, Çakalların nerede durduğunu söyleyeyim. Bir gün boyunca haritanda görürsün.", [
		["Ver bakalım (60 ₺)", func():
			if Game.spend(60):
				Game.flags["reveal_day"] = Game.day + 1
				hud.show_notify("Çakalların yerleri haritada işaretlendi.")], 
		["Kapat", Callable()]])


func crew_members() -> Array:
	return npcs.filter( func(n): return is_instance_valid(n) and n is NPC and n.is_crew and n.is_alive())

func crew_size() -> int:
	return crew_members().size()


func whistle() -> void :
	if player.vehicle != null or player.down:
		return
	player.model.set_pose("whistle", 0.8)
	Sfx.play("whistle", -2.0)
	var crew: = crew_members()
	var slots: = 3 - crew.size()   # v0.28.0: ekip en fazla 3 kişi
	if slots <= 0:
		hud.show_notify("Ekibin dolu (3 kişi).")
		return
	var cands: Array = []
	var park: Rect2 = world.park_rect.grow(5.0)
	for n in npcs:
		if not is_instance_valid(n) or not (n is NPC) or n is GangMember or n is Officer or n.is_crew or not n.is_alive():
			continue
		var known: bool = (Game.flags.get("tanidik", []) as Array).has(n.npc_id)
		if n.story_action != "" or n.state in [NPC.S.DOWN, NPC.S.DEAD] or (n.state == NPC.S.HOME and not known):
			continue
		var in_park: bool = park.has_point(Vector2(n.global_position.x, n.global_position.z))
		if n.role != "genc" and not in_park and not known:
			continue
		var d: float = n.global_position.distance_to(player.global_position)

		if known:
			cands.append([d, n, true])
		elif d < 40.0 or (in_park and d < 75.0):

			cands.append([d, n, in_park or n.npc_id.begins_with("sgenc")])
	cands.sort_custom( func(a, b): return a[0] < b[0])
	var joined: = 0
	var refused: = 0
	for c in cands:
		if joined >= slots:
			break
		var n: NPC = c[1]
		var in_park: bool = c[2]
		var respects: bool = n.saygi >= 50.0 or Game.rep_sokak >= 20 or n.guven >= 65.0

		if in_park or (respects and n.ofke < 60.0 and n.korku < 80.0):
			if n.state in [NPC.S.FIGHT, NPC.S.FLEE, NPC.S.CONFRONT] and n.hostile_to_player:
				refused += 1
				continue
			n.ofke = minf(n.ofke, 20.0)
			n.korku = minf(n.korku, 30.0)
			n.saygi = maxf(n.saygi, 55.0)
			n.join_crew(crew.size() + joined)
			n.say(["Geldim abi!", "Emret!", "Buradayım reis!", "Kimi dövüyoruz?", "Koşuyorum abi!"].pick_random(), 2.0)
			joined += 1
		else:
			refused += 1
			n.say(["Sen kimsin lan?", "Bana ıslık çalma.", "Başka kapıya."].pick_random(), 2.0)
			n.change(0, 5.0, 0, -2.0)
	if joined == 0 and refused == 0:
		hud.show_notify("Yakında ıslığını duyan genç yok.")
	elif joined > 0:
		hud.show_notify("%d kişi ekibe katıldı. Ekip: %d/3" % [joined, crew_size()])
	_update_crew_ids()


func on_crew_joined(n: NPC) -> void :
	hud.show_notify("%s ekibe katıldı. Ekip: %d/3" % [n.npc_name, crew_size()])
	_update_crew_ids()

func dismiss_crew() -> void :
	var crew: = crew_members()
	if crew.is_empty():
		return
	for n in crew:
		n.say("Eyvallah abi.", 1.5)
		n.leave_crew()
	hud.show_notify("Ekip dağıldı.")
	_update_crew_ids()

func _update_crew_ids() -> void :
	Game.crew_ids = crew_members().map( func(n): return n.npc_id)
	missions.on_crew_changed(Game.crew_ids.size())

## v0.28.0: sağ kol — bir ekip üyesi; emanet silah taşıyabilir (sınırsız mermi), canı daha yüksek
func set_sag_kol(n: NPC) -> void:
	for m in crew_members():
		if m.sag_kol and m != n:
			take_sag_kol_gun(m)
			m.sag_kol = false
	n.sag_kol = true
	n.health = maxf(n.health, 100.0)
	Game.flags["sag_kol"] = n.npc_id
	hud.show_notify("%s artık sağ kolun. Ona silahını emanet edebilirsin." % n.npc_name)

func give_sag_kol_gun(n: NPC, gid: String) -> void:
	if not Game.has_item(gid):
		return
	Game.remove_item(gid)   # kuşanılıysa remove_item kuşanmayı da bırakır
	n.crew_gun = gid
	n.crew_ammo = -1
	n.model.set_weapon(gid)
	Game.flags["sag_kol_gun"] = gid
	hud.show_notify("%s emanet edildi: %s (sağ kol)" % [Game.ITEMS[gid]["ad"], n.npc_name])

func take_sag_kol_gun(n: NPC) -> void:
	var g: = str(Game.flags.get("sag_kol_gun", ""))
	if g == "":
		return
	Game.add_item(g, 1, true)
	Game.flags.erase("sag_kol_gun")
	n.crew_gun = ""
	n.model.set_weapon(n.weapon)

func _restore_crew() -> void :
	var i: = 0
	for id in Game.crew_ids:
		var n: = npc_by_id(id)
		if n != null and n.is_alive():
			n.join_crew(i)
			if str(Game.flags.get("sag_kol", "")) == id:
				n.sag_kol = true
				var sg: = str(Game.flags.get("sag_kol_gun", ""))
				if sg != "":
					n.crew_gun = sg
					n.crew_ammo = -1
					n.model.set_weapon(sg)
			n.global_position = player.global_position + Vector3(randf_range(-2, 2), 0.1, randf_range(-2, 2))
			i += 1

## v0.35.0: oyuncu özel bir iç mekândaysa (kendi evi, satın aldığı evler, Hırtiye'nin evi, emniyet)
## ekip içeri girmez; dışarıda bekleyeceği kapı noktasını döndürür. Değilse Vector3.INF.
## v0.65: oyuncu evin iç mekânında mı? (ekip durum makinesi bunu tek kaynak olarak kullanır)
func player_at_home() -> bool:
	return player != null and world != null and player.global_position.distance_to(InteriorBuilder.HOME_O + Vector3(-6, 0, 0)) < 17.5

func private_door() -> Vector3:
	if player == null or world == null:
		return Vector3.INF
	var p: Vector3 = player.global_position
	if p.distance_to(InteriorBuilder.HOME_O + Vector3(-6, 0, 0)) < 17.5 and world.points.has("home_spawn"):
		return world.points["home_spawn"]
	if world.points.has("hirtiye_in_spawn") and p.distance_to(world.points["hirtiye_in_spawn"]) < 14.0:
		return world.points["hirtiye_door"]
	if station != null and station.inside():
		return world.points["pd_door_out"] + Vector3(0, 0, -1.8)
	if realestate != null:
		for i in realestate.doors.size():
			var key: = "house_%d_in" % i
			if world.points.has(key) and p.distance_to(world.points[key]) < 14.0:
				var d: Dictionary = realestate.doors[i]
				return (d["out"] as Vector3) + (d["dir"] as Vector3) * 1.6
	return Vector3.INF

func find_enemy_for(crew: NPC) -> Node3D:
	return territory.find_enemy_for(crew)


func remove_npc(n: Node) -> void :
	npcs.erase(n)
	territory.members.erase(n)
	if is_instance_valid(n):
		n.queue_free()

func on_npc_died(n: NPC, killer: Node3D) -> void :
	var by_us: bool = killer == player or (killer is NPC and killer.is_crew)
	if n.is_crew:
		hud.show_notify("%s öldü." % n.npc_name)
		n.is_crew = false
		if n.sag_kol:
			Game.flags.erase("sag_kol")
			Game.flags.erase("sag_kol_gun")
			n.sag_kol = false
		_update_crew_ids()
	if not by_us:
		return
	var civilian: = not (n is GangMember) and not (n is Officer)
	var quiet: bool = killer == player and player.crouching
	events.report("cinayet", player, n, n.global_position, 4.0, true, quiet)
	if civilian:
		Game.change_rep(-15, 4)
	elif n is Officer:
		Game.add_wanted(3, "Bir polis memurunu öldürdün!")
		Game.change_rep(-10, 10)
	else:
		Game.change_rep(-1, 3)


func spawn_car(pos: Vector3, yaw: float, kind: String, col: Color, nm: String = "", model: String = "") -> Car:
	var c: = Car.new()
	c.setup(kind, col, nm, model)
	c.world = world
	c.player = player
	add_child(c)
	c.global_position = pos
	c.rotation.y = yaw
	cars.append(c)
	if kind == "player_owned":
		CarMods.apply(c)
	return c

## v0.74.0: araç doğurmak için boş bir yol noktası — şeridin içinde, yol yönüne bakan, başka araçtan
## en az 10 m uzak ve (hide ise) kameranın görmediği yer. Dönüş: [konum, yaw] ya da [] (bulunamadı).
## face verilirse o noktaya doğru giden şerit seçilir (polis oyuncuya doğru yola çıkar).
func free_road_spot(center: Vector3, dmin: float, dmax: float, face: Vector3 = Vector3.INF, hide: bool = true) -> Array:
	var g: AStar3D = world.graph
	if g == null or g.get_point_count() == 0:
		return []
	var cam: = get_viewport().get_camera_3d()
	var best: Array = []
	var best_sc: = - INF
	for _k in 60:
		var id: int = randi() % g.get_point_count()
		var cons: = g.get_point_connections(id)
		if cons.is_empty():
			continue
		var a: = g.get_point_position(id)
		var b: = g.get_point_position(cons[randi() % cons.size()])
		var d: = b - a
		d.y = 0.0
		var ln: = d.length()
		if ln < 20.0:
			continue
		d /= ln
		var t: = randf_range(10.0, ln - 10.0)
		var lane: = 3.4 if absf(a.z) < 1.0 and absf(b.z) < 1.0 else 2.0
		var dir: = d
		var sc: = randf() * 0.2
		if face != Vector3.INF:
			var tf: = face - (a + d * t)
			tf.y = 0.0
			if tf.length() > 0.1:
				sc = d.dot(tf.normalized())
				if sc < 0.0:
					dir = - d
					sc = - sc
		var p: = a + d * t + dir.cross(Vector3.UP) * lane
		p.y = 0.3
		var dc: = Vector2(p.x - center.x, p.z - center.z).length()
		if dc < dmin or dc > dmax:
			continue
		if hide and cam != null and not cam.is_position_behind(p) and p.distance_to(cam.global_position) < 95.0:
			continue
		var free: = true
		for o in Car.all_cars:
			if is_instance_valid(o) and (o as Node3D).global_position.distance_to(p) < 10.0:
				free = false
				break
		if not free:
			continue
		if sc > best_sc:
			best_sc = sc
			best = [p, atan2( - dir.x, - dir.z)]
	return best

func remove_car(c: Car) -> void :
	cars.erase(c)
	if police:
		police.cars.erase(c)
	if is_instance_valid(c):
		c.queue_free()

func _spawn_cars() -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = 4242
	for i in world.parking_spots.size():
		var sp: Array = world.parking_spots[i]
		var mid: String = CarModels.random_civil(r) if i % 7 != 3 else "taksi"
		spawn_car(sp[0], sp[1], "civil", _model_color(mid, r), "", mid)
	for i in 5:
		var p: Vector3 = [Vector3(-50, 0.3, 3.4), Vector3(40, 0.3, -3.4), Vector3(-2.0, 0.3, 30), Vector3(-30, 0.3, -196.6), Vector3(2.0, 0.3, -130)][i]
		var mid2: String = ["taksi", "anka", "tofik", "taksi", "anka"][i]
		var c: = spawn_car(p, [PI * 0.5, - PI * 0.5, 0.0, PI * 0.5, PI][i], "civil", _model_color(mid2, r), "", mid2)
		c.mode = Car.Mode.TRAFFIC
	# v0.27.9: çalınabilecek park hâlinde üç araba — doğduğun evin yanında, Hırt Ocağı'nın yanında, hastanenin önünde
	var hp: Vector3 = world.points["home_parking"]
	var hosp: Array = world.points.get("hosp_parking", [Vector3(0, 0.3, 5.6), PI * 0.5])
	# v0.47.0: evin yanındaki Anka ile Ocak'ın yanındaki Kartal aynı yere (2 m arayla) düşüp üst üste biniyordu —
	# ikisi de aynı kaldırımdaydı; tek araba kaldı ve oyuncunun kendi arabasıyla arasına boşluk bırakıldı
	# v0.48.0: hastanenin acil girişinde tepe lambası yanan ambulans
	if world.points.has("hosp_amb"):
		var ha: Array = world.points["hosp_amb"]
		var amb: Car = spawn_car(ha[0], float(ha[1]), "ambulance", Color(0.97, 0.97, 0.96), "Ambulans", "ambulans")
		amb.beacon = true
	for spot in [[hp + Vector3(7.0, 0, 0), - PI * 0.5, "kartal"], [(hosp[0] as Vector3) + Vector3(-6.0, 0, 0), float(hosp[1]), "pirpir"]]:
		var pc: = spawn_car(spot[0], spot[1], "civil", _model_color(str(spot[2]), r), "", str(spot[2]))
		pc.set_meta("calinabilir", true)

func _model_color(mid: String, r: RandomNumberGenerator) -> Color:
	if mid == "taksi":
		return Color(0.98, 0.78, 0.05)
	var cols: Array = CarModels.def(mid)["colors"]
	return cols[r.randi() % cols.size()]

## v0.58.0: arabalar evin yanındaki Sanayi Köşesi otoparkında (1. yer: kullandığın araba, 2. yer: önceki araban)
func park_spot(i: int) -> Array:
	var bays: Array = world.points.get("sanayi_park", [])
	if i < bays.size():
		return [bays[i], float(world.points.get("sanayi_park_yaw", PI * 0.5))]
	return [world.points["home_parking"], PI * 0.5]

var _car2: Car = null
func _spawn_own_car() -> void :
	if _own_car != null and is_instance_valid(_own_car):
		_spawn_car2()
		return
	var ps: Array = saved_park("1", Game.car_model)
	if ps.is_empty():
		ps = park_spot(0)
	_own_car = spawn_car(ps[0], ps[1], "player_owned", Game.car_color, "", Game.car_model)
	SanayiSystem.apply_upgrades(_own_car)
	_spawn_car2()

func _spawn_car2() -> void:
	var c2: Dictionary = Game.flags.get("car2", {})
	if c2.is_empty() or (_car2 != null and is_instance_valid(_car2)):
		return
	var ps: Array = saved_park("2", str(c2.get("model", "tofik")))
	if ps.is_empty():
		ps = park_spot(1)
	_car2 = spawn_car(ps[0], ps[1], "owned_extra", Color.html(str(c2.get("renk", "#202020"))), "", str(c2.get("model", "tofik")))

## v1.1.0: ARAÇ PARK YERİ KALICI — park ettiğin yer kayıtta (flags.arac_park) ve ayrıca anında küçük bir dosyada
## (user://arac_park_<slot>.json) tutulur; kayıt almasan bile araba son bıraktığın yerde durur. Model değişmişse
## (yeni araba alındıysa) eski kayıt yok sayılır ve araba otoparka gelir.
func _park_file() -> String:
	return "user://%sarac_park_%d.json" % ["demo_" if DemoGate.enabled() else "", Game.current_slot]

func _car_rec(c: Car, model: String) -> Dictionary:
	var p: Vector3 = c.global_position
	return {"m": model, "p": [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)], "r": snappedf(c.rotation.y, 0.001)}

func store_car_positions() -> void:
	if Engine.has_meta("hirt_trailer"):
		return
	var d: Dictionary = (Game.flags.get("arac_park", {}) as Dictionary).duplicate()
	if Game.owns_car and _own_car != null and is_instance_valid(_own_car):
		d["1"] = _car_rec(_own_car, Game.car_model)
	var c2: Dictionary = Game.flags.get("car2", {})
	if not c2.is_empty() and _car2 != null and is_instance_valid(_car2):
		d["2"] = _car_rec(_car2, str(c2.get("model", "tofik")))
	Game.flags["arac_park"] = d
	var f: = FileAccess.open(_park_file(), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(d))
		f.close()

func saved_park(key: String, model: String) -> Array:
	var d: Dictionary = {}
	if FileAccess.file_exists(_park_file()):
		var j = JSON.parse_string(FileAccess.get_file_as_string(_park_file()))
		if j is Dictionary:
			d = j
	if not d.has(key):
		d = Game.flags.get("arac_park", {})
	var r = d.get(key, null)
	if not (r is Dictionary) or str(r.get("m", "")) != model:
		return []
	var a: Array = r.get("p", [])
	if a.size() != 3:
		return []
	var p: = Vector3(float(a[0]), float(a[1]), float(a[2]))
	if not p.is_finite() or p.y < -5.0 or p.y > 80.0:
		return []
	return [p + Vector3(0, 0.15, 0), float(r.get("r", 0.0))]

func clear_saved_park() -> void:
	Game.flags.erase("arac_park")
	if FileAccess.file_exists(_park_file()):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_park_file()))

## Yeni araba alınınca eski araba 2. park yerine çekilir (ikisi de senin)
func keep_old_car() -> void:
	if not Game.owns_car:
		return
	var old: = {"model": Game.car_model, "renk": Game.car_color.to_html(false)}
	if _car2 != null and is_instance_valid(_car2):
		remove_car(_car2)
		_car2 = null
	Game.flags["car2"] = old
	_spawn_car2()


## v1.1.0: ÇEKİCİ (telefon uygulaması) — arabanı yanına getirir ya da otoparka çeker
const CEKICI_GLB: = "res://assets/models/cekici/cekici.glb"
var tow_busy: = false

func tow_car_node(which: int) -> Car:
	var c: Car = _own_car if which == 1 else _car2
	return c if c != null and is_instance_valid(c) else null

func tow_cost(which: int, to_player: bool) -> int:
	var c: = tow_car_node(which)
	var d: float = c.global_position.distance_to(player.global_position) if c != null else 300.0
	return int(clampf((80.0 + d * 0.4) if to_player else (60.0 + d * 0.25), 80.0 if to_player else 60.0, 600.0 if to_player else 400.0))

func _road_spot_near(p: Vector3) -> Array:
	var r: Array = free_road_spot(p, 5.0, 40.0, Vector3.INF, false)
	if not r.is_empty():
		return r
	var g: AStar3D = world.graph
	if g != null and g.get_point_count() > 0:
		var q: Vector3 = g.get_point_position(g.get_closest_point(p))
		return [q, 0.0]
	return [p + Vector3(3, 0, 0), 0.0]

func tow_car(which: int, to_player: bool) -> String:
	if tow_busy:
		return "Çekici zaten yolda."
	var c: = tow_car_node(which)
	if c == null and which == 1 and Game.owns_car:
		_spawn_own_car()
		c = tow_car_node(1)
	if c == null:
		return "Araba bulunamadı."
	if player.vehicle == c:
		return "Zaten bu arabanın içindesin."
	if Game.wanted > 0:
		return "Aranırken çekici gelmiyor."
	if to_player and c.global_position.distance_to(player.global_position) < 18.0:
		return "Araban zaten yanında."
	var cost: = tow_cost(which, to_player)
	if not Game.spend(cost, "Çekici"):
		return "Paran yetmiyor (%d ₺)." % cost
	tow_busy = true
	var wait: = clampf(c.global_position.distance_to(player.global_position) / 60.0, 4.0, 12.0)
	hud.show_notify("Çekici yola çıktı, %d dakikaya orada." % int(wait * 2.0))
	_tow_run(c, which, to_player, wait)
	return ""

func _tow_run(c: Car, which: int, to_player: bool, wait: float) -> void:
	await get_tree().create_timer(wait).timeout
	tow_busy = false
	if not is_instance_valid(c) or player.vehicle == c:
		return
	var spot: Array = _road_spot_near(player.global_position) if to_player else park_spot(which - 1)
	var pos: Vector3 = spot[0]
	var yaw: float = float(spot[1])
	c.make_parked()
	c.velocity = Vector3.ZERO
	c.global_position = pos + Vector3(0, 0.35, 0)
	c.rotation = Vector3(0, yaw, 0)
	c.set("_rest_n", 0)
	c.reset_physics_interpolation()
	store_car_positions()
	if to_player:
		_tow_truck_prop(pos, yaw)
		Sfx.play("door", -6.0, 0.8)
		hud.show_notify("Çekici arabanı getirdi. Haritada işaretli.")
		hud.minimap.waypoint = pos
	else:
		hud.show_notify("Araban Sanayi Köşesi otoparkına çekildi.")

## Arabanın önünde 35 sn duran, tepe lambası yanıp sönen çekici (dekor)
func _tow_truck_prop(car_pos: Vector3, yaw: float) -> void:
	if not ResourceLoader.exists(CEKICI_GLB):
		return
	var scn = load(CEKICI_GLB)
	if scn == null:
		return
	var t: Node3D = scn.instantiate()
	add_child(t)
	var fwd: = Vector3(-sin(yaw), 0, -cos(yaw))
	t.global_position = car_pos + fwd * 6.6 + Vector3(0, 0.02, 0)
	t.rotation.y = yaw
	var lt: = OmniLight3D.new()
	lt.light_color = Color(1.0, 0.55, 0.1)
	lt.omni_range = 9.0
	lt.position = Vector3(0, 2.9, -2.6)
	t.add_child(lt)
	var tw: = t.create_tween().set_loops(70)
	tw.tween_property(lt, "light_energy", 3.0, 0.25)
	tw.tween_property(lt, "light_energy", 0.0, 0.25)
	await get_tree().create_timer(35.0).timeout
	if is_instance_valid(t):
		t.queue_free()

func respawn_own_car() -> void :
	if _own_car != null and is_instance_valid(_own_car):
		if player.vehicle == _own_car:
			SanayiSystem.apply_upgrades(_own_car)
			return
		var p: Vector3 = _own_car.global_position
		var y: float = _own_car.rotation.y
		remove_car(_own_car)
		_own_car = spawn_car(p + Vector3(0, 0.2, 0), y, "player_owned", Game.car_color, "", Game.car_model)
		SanayiSystem.apply_upgrades(_own_car)
	elif Game.owns_car:
		_spawn_own_car()

func _place_interactables() -> void :
	var P: Dictionary = world.points
	Interactable.create(self, P["home_door"] + Vector3(0, 1, 0), 1.6, "Eve gir", "home_enter")
	Interactable.create(self, P["home_exit"] + Vector3(0, 1, 0), 1.4, "Dışarı çık", "home_exit")
	Interactable.create(self, P["home_bed"] + Vector3(0, 1, 0), 1.6, "Uyu ve kaydet", "home_bed")
	Interactable.create(self, P["home_wardrobe"] + Vector3(0, 1, 0), 1.5, "Gardırop", "home_wardrobe")
	Interactable.create(self, P["home_pc"] + Vector3(0, 1, 0.3), 1.3, "Bilgisayara otur", "home_pc")
	if P.has("ofis_pc"):
		# v0.28.1: yalnızca masanın arkasına (koltuğun yanına) gelince oturulur
		var opc: = Interactable.create(self, P["ofis_pc"] + Vector3(0.05, 1, 0), 0.75, "Ofis · bilgisayarın başına otur", "ofis_pc")
		opc.max_dist = 1.0
	Interactable.create(self, P["depo"] + Vector3(0, 1, 0), 1.6, "Depo kapısı — defteri ara", "depo")
	if P.has("kahve_arka_oda"):
		Interactable.create(self, P["kahve_arka_oda"] + Vector3(0, 1, 0), 2.5, "Arka odadaki masaya otur", "kumar_odasi")
	if P.has("kahve_gizli_kapi"):
		Interactable.create(self, P["kahve_gizli_kapi"] + Vector3(0, 1, 0), 1.6, "Gizli ahşap kapı", "kahve_gizli_kapi")
	if P.has("drift_alan"):
		_race_ia = Interactable.create(self, P["drift_alan"] + Vector3(0, 1, 0), 2.5, "Yarış ve drift turuna katıl", "race_signup")
	if P.has("konser_giris"):
		Interactable.create(self, P["konser_giris"] + Vector3(0, 1, 0), 2.5, "Konser programını öğren", "concert_schedule")
		Interactable.create(self, P["konser_kontrol"] + Vector3(0, 1, 0), 2.5, "Bilet ve güvenlik kontrolü", "concert_entry")
		Interactable.create(self, P["konser_vip"] + Vector3(0, 1, 0), 2.3, "VIP salonuna bak", "concert_vip")
		for key in ["konser_wc_kadin", "konser_wc_erkek"]:
			Interactable.create(self, P[key] + Vector3(0, 1, 0), 2.1, "Tuvaletleri incele", "concert_restroom")
		for key in ["konser_bar_sol", "konser_bar_sag"]:
			if P.has(key):
				for dz in [-4.0, 0.0, 4.0]:
					Interactable.create(self, P[key] + Vector3(0, 1, dz), 2.2, "Bar · içki al", "concert_bar", false)
		if P.has("konser_bekleme_koltuk"):
			Interactable.create(self, P["konser_bekleme_koltuk"] + Vector3(0, 1, 0), 2.8, "Koltuğa otur · maç izle", "concert_sit")
			Interactable.create(self, P["konser_bekleme_bar"] + Vector3(0, 1, 0), 2.0, "Bar · bira al", "concert_bar", false)
		if P.has("konser_vip_bar"):
			Interactable.create(self, P["konser_vip_bar"] + Vector3(0, 1, 0), 2.2, "VIP Bar · içki al", "concert_bar", true)
	if P.has("gng_counter") and not DemoGate.enabled():
		Interactable.create(self, P["gng_counter"] + Vector3(0, 1, 0), 2.0, "GNG koleksiyonuna bak", "gng_shop")
	# v0.27.3: Uzi ve GNG Stüdyo kaldırıldı
	for kind in world.shops:
		var sd: Dictionary = world.shops[kind]
		var h: Array = sd["hours"]
		var locked: = DemoGate.locked_shop(kind)
		var prompt: String = DemoGate.message(sd["title"]) if locked else "%s kapalı — %02d:%02d'de açılır" % [sd["title"], int(h[0]), int(fmod(h[0], 1.0) * 60)]
		var ia: = Interactable.create(self, sd["door_out"] + Vector3(0, 1, 0), 1.7 if locked else 1.2, prompt, "demo_full" if locked else "shop_closed", sd["title"] if locked else kind)
		if locked:
			DemoGate.mark(ia)
		_shop_signs[kind] = ia
	if DemoGate.enabled():
		var barber_ia: = Interactable.create(self, P["yberber"] + Vector3(-2.7, 1, 0), 2.0, DemoGate.message("Berber Şükrü"), "demo_full", "Berber Şükrü")
		DemoGate.mark(barber_ia)

func _on_interact() -> void :
	if not _started or hud.dialog_open() or get_tree().paused or player.down:
		return
	if social.taunt_t > 0.0 and social.taunt_npc != null and is_instance_valid(social.taunt_npc) and social.taunt_npc.global_position.distance_to(player.global_position) < 5.0:
		social.respond_taunt(social.taunt_npc)
		return
	if auction != null and auction.active:
		auction.player_bid()
		return
	if lunapark != null and lunapark.is_riding():
		lunapark.exit_ride()
		return
	var ia: = player.nearest_interactable()
	if ia == null:
		return
	match ia.action_id:
		"lp_bin":
			lunapark.board(str(ia.data))
		"tv":
			ia.data.on_interact()
		"nb_ayir":
			neighborhood.separate()
		"okul_ogrenci":
			school.talk_student(int(ia.data))
		"okul_ogretmen":
			school.talk_teacher(int(ia.data))
		"cami_imam":
			cami.talk()
		"cami_namaz":
			cami.join()
		"auction_join":
			auction.join()
		"npc":
			var n: NPC = ia.data
			if n.role == "polis":
				hud.show_dialog(n.npc_name, DialogueDB.line("polis_sorgu", n), [])
			else:
				social.open_menu(n)
		"latte":
			ia.data.talk()
		"ruzgar":
			ia.data.pet()
			hud.show_notify(["Rüzgar kuyruğunu salladı, üstüne atladı... Elin çamur oldu. Iyy!", "Rüzgar elini yaladı. Ağzı çiş kokuyor!", "Rüzgar seni sevdi, peşine takıldı."].pick_random())
		"cat":
			ia.data.pet()
			Game.regen_stamina(5.0)
			hud.show_notify("Kedi mırladı.")
		"shop_closed":
			hud.show_notify(ia.prompt)
		"gng_shop":
			_shop_gng()
		"demo_uzi":
			if not demo_story.interact_uzi():
				hud.show_notify("Uzi şu an meşgul.")
		"demo_full":
			hud.show_notify(DemoGate.message(str(ia.data)))
		"depo":
			missions.take_ledger()
		"kumar_odasi":
			_kahve_kumar()
		"kahve_gizli_kapi":
			_casino_door_interact()
		"race_signup":
			_race_signup()
		"concert_schedule":
			concert.show_schedule()
		"concert_entry":
			concert.entry_talk()
		"concert_vip":
			concert.vip_talk()
		"concert_restroom":
			concert.restroom_talk()
		"concert_bar":
			concert.bar_talk(bool(ia.data))
		"rival_estate":
			rivals.door(str(ia.data))
		"kumar_masa":
			rivals.kumar()
		"gym":
			gym.use(str(ia.data))
		"isletme_kapi":
			business.front_interact(str(ia.data))
		"isletme_tezgah":
			business.counter_menu(str(ia.data))
		"street_shop":
			street_shops.enter(ia.data)
		"street_shop_door":
			street_shops.door(ia.data)
		"street_shop_exit":
			street_shops.leave(ia.data)
		"galeri":
			car_dealer.talk()
		"modifiye":
			if extra_people.has("tuncay_usta"):
				extra_people["tuncay_usta"].face_player(4.0)
			car_mods.talk()
		"estate_guard":
			estate_guards.talk(ia.data)
		"insaat_isci":
			arsa_builds.talk(str(ia.data))
		"concert_sit":
			concert.toggle_sit()
		"usta":
			sanayi.talk(ia.data)
		"sanayi_is":
			sanayi.jobs.press()
		"kulup":
			kids.club_talk(int(ia.data))
		"kulup_evi":
			club_houses.use(ia.data)
		"deniz_merdiven":
			player.teleport(ia.data)
			player.end_swim()
			Sfx.play("step", -6.0, 0.8)
		"dovus_hoca":
			DovusSalonu.coach_talk(self, ia.data)
		"dovus_raf":
			DovusSalonu.rack(self, ia.data)
		"bocek":
			(ia.data as Node).call("on_talk")
		"indoor":
			var ip: IndoorPerson = ia.data
			if ip.has_meta("owner"):
				ip.get_meta("owner").talk(ip.pid)
			elif family.people.has(ip.pid) and family.people[ip.pid] == ip:
				family.talk(ip.pid)
			else:
				station.talk(ip.pid)
		"hosp_enter":
			hospital.enter()
		"hosp_exit":
			hospital.exit_hospital()
		"hosp_desk":
			hospital.desk()
		"hirtiye_enter":
			hirtiye.visit_home()
		"hirtiye_exit":
			hirtiye.leave_home()
		"bedri":
			missions.talk_bedri()
		"yshop":
			district_shop(str(ia.data))
		"pd_enter":
			station.enter()
		"pd_exit":
			station.exit_station()
		"pd_kamera", "pd_gozlem", "pd_cephanelik", "pd_delil", "pd_k9", "pd_sira", "pd_pano":
			station.ops(ia.action_id)
		"pd_desk":
			station.desk()
		"pd_hq":
			station.hq.action(str(ia.data))
		"home_enter":
			Sfx.play("door", -6.0)
			player.teleport(world.points["home_interior"], - PI * 0.5)
			cam.snap_behind(PI * 0.5)
		"home_exit":
			Sfx.play("door", -6.0)
			player.teleport(world.points["home_spawn"], 0.0)
			cam.snap_behind(0.0)
		"home_bed": _sleep()
		"house_door": realestate.door(int(ia.data))
		"house_exit": realestate.exit_house(int(ia.data))
		"house_bed": realestate.sleep(int(ia.data))
		"home_wardrobe": _wardrobe()
		"home_pc": computer.sit()
		"ofis_pc": computer.sit(world.points["ofis_pc"], PI * 0.5)
		"estate_pc": computer.open_estate()

## v0.27.3: 12 saatte bir uyunabilir; uyku 8 saat sürer
func _abs_hour() -> float:
	return float(Game.day) * 24.0 + Game.day_time

# v0.27.6: Uyku artık geceleri — 21:00 ile 06:00 arası yatılır, sabah 07:30'da uyanılır (eski kural: 12 saatte bir).
const UYKU_BAS: = 21.0
const UYKU_BIT: = 6.0
const UYANIS: = 7.5

func sleep_wait_hours() -> float:
	var h: float = Game.day_time
	if h >= UYKU_BAS or h < UYKU_BIT:
		return 0.0
	return UYKU_BAS - h

func do_sleep() -> void :
	# v0.56.0: Ezan Vakti Pro alarmı açıksa sabah namazında uyandırır
	var plan: Array = ezan_alarm.wake_plan(Game.day_time, UYANIS) if ezan_alarm != null else [UYANIS, ""]
	if Game.day_time >= UYKU_BAS:
		Game.day += 1
	Game.day_time = float(plan[0])
	Game.flags["son_uyku"] = _abs_hour()
	if str(plan[1]) != "":
		ezan_alarm.wake_alarm.call_deferred(str(plan[1]))

## v0.56.0: gündüz şekerleme — sıradaki açık ezan alarmına kadar uyu (alarm uyandırır)
## v0.77.2: sabah ezanından sonra 08:00'e kadar uyku — günün son uykusu (ardından gündüz şekerlemesi yok)
func sleep_until(h: float) -> void:
	Game.day_time = h
	Game.flags["son_uyku_gun"] = Game.day
	Game.stamina = 100.0
	Game.health = minf(100.0, Game.health + 40.0)
	Game.stamina_changed.emit(100.0)
	_place_population()
	var sp: Vector3 = player.global_position
	Game.save_game(sp)
	Game.autosave(sp)
	hud.show_notify(tr("Saat 08:00. Günaydın!"))

func nap_choice(save_pos: Vector3) -> Array:
	if ezan_alarm == null:
		return []
	if int(Game.flags.get("son_uyku_gun", -1)) == Game.day:
		return []
	var na: Array = ezan_alarm.next_alarm()
	if na.is_empty() or Game.day_time + float(na[2]) >= UYKU_BAS or float(na[2]) < 0.2:
		return []
	if str(na[0]) == "ogle" and Game.day_time < 12.0:
		return []   # öğlene kadar uyku kaldırıldı
	return [tr("Şekerleme yap: %s alarmına kadar (%s)") % [tr(CamiSystem.AD[na[0]]), EzanAlarm.hm(float(na[1]))], func():
		Game.day_time = float(na[1])
		Game.stamina = 100.0
		Game.health = minf(100.0, Game.health + 40.0)
		Game.stamina_changed.emit(100.0)
		_place_population()
		Game.save_game(save_pos)
		Game.autosave(save_pos)
		ezan_alarm.wake_alarm.call_deferred(str(na[0]))]

func _save_only(pos: Vector3) -> void :
	Game.save_game(pos)
	Game.autosave(pos)
	hud.show_notify("Oyun kaydedildi.")

func _sleep() -> void :
	if Game.wanted > 0:
		hud.show_dialog("Yatak", "Polis kapıda olabilir, gözüne uyku girmiyor. (Aranma bitince uyuyabilirsin.)", [])
		return
	var wait: = sleep_wait_hours()
	if wait > 0.0:
		var ch: Array = []
		var nap: Array = nap_choice(world.points["home_interior"])
		if not nap.is_empty():
			ch.append(nap)
		ch.append_array([["Sadece kaydet", func(): _save_only(world.points["home_interior"])], ["Vazgeç", Callable()]])
		hud.show_dialog("Yatak", "Daha uykun gelmedi. Geceleri yatabilirsin (21:00–06:00) — %d saat %02d dakika sonra." % [int(wait), int(fmod(wait, 1.0) * 60.0)], ch)
		return
	var na0: Array = ezan_alarm.wake_plan(Game.day_time, UYANIS)
	hud.show_dialog("Yatak", ("Sabaha kadar (07:30) uyuyup oyunu kaydetmek ister misin?" if str(na0[1]) == "" else tr("Uyuyup oyunu kaydetmek ister misin? Ezan Vakti Pro seni %s namazına kaldıracak (%s).") % [tr(CamiSystem.AD[na0[1]]), EzanAlarm.hm(float(na0[0]))]), [
		["Uyu ve kaydet", func():
			do_sleep()
			family.on_wake()
			Game.stamina = 100.0
			Game.health = 100.0
			Game.stamina_changed.emit(100.0)
			_place_population()
			Game.save_game(world.points["home_interior"])
			Game.autosave(world.points["home_interior"])], 
		["Vazgeç", Callable()]])

func _wardrobe() -> void :
	var ch: Array = []
	for id in Game.owned_outfits:
		var nm: String = Game.OUTFITS[id]["ad"]
		ch.append([nm + (" (giyiliyor)" if id == Game.outfit else ""), func(): Game.wear_outfit(id)])
	ch.append(["Kapat", Callable()])
	hud.show_dialog("Gardırop", "Ne giymek istersin?", ch)

func _shop_clothes() -> void :
	if _esnaf_refuses("nur", "Tezgâhtar Nur"):
		return
	var ch: Array = []
	# v0.98.0: yeni sezon ayrı parçalar
	ch.append(["Yeni sezon koleksiyonu (üst, ceket, forma, alt, ayakkabı)", func(): _shop_yeni_sezon()])
	for id in Game.OUTFITS:
		var o: Dictionary = Game.OUTFITS[id]
		if o.get("brand", "") != "":
			continue   # GNG kaldırıldı, DARK yalnız KaranlıkAğ'da
		var owned: bool = Game.owned_outfits.has(id)
		var lbl: String = o["ad"] + ("  — sende var, giy" if owned else "  — %d ₺" % o["fiyat"])
		ch.append([lbl, func():
			if Game.buy_outfit(id):
				hud.show_notify(o["ad"] + " giyildi.")])
	neighborhood.add_choices(ch, "nur")
	ch.append(["Kapat", Callable()])
	hud.show_dialog("Tezgâhtar Nur", tr("Hoş geldiniz! Yeni sezon geldi. Kılık değiştirmek polisin seni tanımasını da zorlaştırır, söylemiş olayım.") + _esnaf_note("nur"), ch)

func _shop_yeni_sezon() -> void:
	var ch: Array = []
	for grp in ["ust", "ceket", "forma", "alt", "ayak"]:
		ch.append([Game.PARCA_GRUP[grp], func(): _shop_parca(grp)])
	if not Game.giyili.is_empty():
		ch.append(["Parçaları çıkar (takımına dön)", func():
			for k in Game.giyili.keys():
				Game.cikar_parca(k)
			hud.show_notify("Takımına döndün.")])
	ch.append(["Geri", func(): _shop_clothes()])
	ch.append(["Kapat", Callable()])
	hud.show_dialog("Tezgâhtar Nur · Yeni sezon", tr("Parça parça al, istediğin gibi kombinle."), ch)

## v0.98.0: Nur'un yeni sezon parçaları — kategori listesi ve ürün kartı (fotoğraflı)
func _shop_parca(grp: String) -> void:
	var ch: Array = []
	for id in Game.PARCALAR:
		var it: Dictionary = Game.PARCALAR[id]
		if str(it.get("grup", it["kat"])) != grp:
			continue
		var kat: String = it["kat"]
		var lbl: String = "%s — %d ₺" % [it["ad"], int(it["fiyat"])]
		if Game.giyili.get(kat, "") == id:
			lbl = it["ad"] + " — üstünde"
		elif Game.owned_parcalar.has(id):
			lbl = it["ad"] + " — sende var"
		ch.append([lbl, func(): _parca_urun(id)])
	ch.append(["Geri", func(): _shop_yeni_sezon()])
	ch.append(["Kapat", Callable()])
	hud.show_dialog("Tezgâhtar Nur · " + Game.PARCA_GRUP[grp], tr("Yeni sezon geldi, bak bakalım beğenecek misin?"), ch)

func _parca_urun(id: String) -> void:
	var it: Dictionary = Game.PARCALAR[id]
	var kat: String = it["kat"]
	var grp: String = str(it.get("grup", kat))
	var img: = "res://assets/giyim_urun/%s.jpg" % id
	var photo: Texture2D = load(img) if ResourceLoader.exists(img) else null
	var owned: bool = Game.owned_parcalar.has(id)
	var worn: bool = Game.giyili.get(kat, "") == id
	var text: String = "%s\n%d ₺" % [it["ad"], int(it["fiyat"])]
	if owned:
		text += "  •  Gardırobunda"
	var ch: Array = []
	if owned and id.begins_with("forma_"):
		var fb: Dictionary = Game.forma_bilgi(id)
		ch.append(["Numara ve isim yazdır (şu an: %d%s)" % [fb["no"], (" · " + fb["ad"]) if fb["ad"] != "" else ""], func(): _forma_yazi_menu(id)])
	if worn:
		ch.append(["Çıkar", func():
			Game.cikar_parca(kat)
			hud.show_notify(it["ad"] + " çıkarıldı.")])
	else:
		ch.append(["Giy" if owned else "Satın al ve giy", func():
			if Game.buy_parca(id):
				hud.show_notify(it["ad"] + " giyildi.")
				if id.begins_with("forma_") and not Game.forma_yazi.has(id):
					_forma_yazi_menu(id)     # yeni formaya numara ve isim
			else:
				hud.show_notify("Paran yetmiyor.")])
	ch.append(["Listeye dön", func(): _shop_parca(grp)])
	ch.append(["Kapat", Callable()])
	hud.show_product_dialog("Tezgâhtar Nur · " + Game.PARCA_GRUP[grp], text, photo, ch)

## v1.0.0: forma numarası (0-99) ve sırt ismi (en çok 12 harf) — ücretsiz baskı
func _forma_yazi_menu(id: String) -> void:
	var it: Dictionary = Game.PARCALAR[id]
	var fb: Dictionary = Game.forma_bilgi(id)
	var ch: Array = []
	ch.append(["Numarayı değiştir (şu an %d)" % fb["no"], func():
		_forma_input("Forma numarası (0-99)", 2, true, str(fb["no"]), func(t: String):
			Game.forma_ayarla(id, int(t), fb["ad"])
			hud.show_notify("Formana %d numara basıldı." % Game.forma_bilgi(id)["no"])
			_forma_yazi_menu(id), func(): _forma_yazi_menu(id))])
	ch.append(["İsim yaz" if fb["ad"] == "" else "İsmi değiştir (şu an %s)" % fb["ad"], func():
		_forma_input("Formanın sırtına yazılacak isim (en çok 12 harf)", 12, false, fb["ad"], func(t: String):
			Game.forma_ayarla(id, fb["no"], t)
			var yeni: String = Game.forma_bilgi(id)["ad"]
			hud.show_notify(("Sırtına \"%s\" yazıldı." % yeni) if yeni != "" else "İsim kaldırıldı.")
			_forma_yazi_menu(id), func(): _forma_yazi_menu(id))])
	if fb["ad"] != "":
		ch.append(["İsmi kaldır", func():
			Game.forma_ayarla(id, fb["no"], "")
			_forma_yazi_menu(id)])
	if Game.giyili.get("ust", "") != id:
		ch.append(["Formayı giy", func():
			Game.buy_parca(id)
			_forma_yazi_menu(id)])
	ch.append(["Ürüne dön", func(): _parca_urun(id)])
	ch.append(["Kapat", Callable()])
	if not Game.forma_yazi.has(id):
		Game.forma_ayarla(id, fb["no"], fb["ad"])
	hud.show_dialog("Tezgâhtar Nur · Forma baskısı", tr("%s — sırtına numara ve isim basalım, ücretsiz.") % it["ad"] + "\n%d%s" % [fb["no"], ("  " + fb["ad"]) if fb["ad"] != "" else ""], ch)

var _fi_layer: CanvasLayer
func _forma_input_open() -> bool:
	return _fi_layer != null and is_instance_valid(_fi_layer)

func _forma_input(title: String, max_len: int, numeric: bool, start: String, done: Callable, cancel: Callable) -> void:
	if _forma_input_open():
		_fi_layer.queue_free()
	_fi_layer = CanvasLayer.new()
	_fi_layer.layer = 30
	_fi_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_fi_layer)
	player.frozen = true
	var panel: = PanelContainer.new()
	panel.anchor_left = 0.5; panel.anchor_right = 0.5; panel.anchor_top = 0.5; panel.anchor_bottom = 0.5
	panel.offset_left = -270; panel.offset_right = 270; panel.offset_top = -95; panel.offset_bottom = 95
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.07, 0.09, 0.96)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(16)
	sb.border_color = Color(1.0, 0.75, 0.2)
	sb.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", sb)
	_fi_layer.add_child(panel)
	var v: = VBoxContainer.new()
	panel.add_child(v)
	var l: = Label.new()
	l.text = title
	l.add_theme_font_size_override("font_size", 20)
	v.add_child(l)
	var le: = LineEdit.new()
	le.max_length = max_len
	le.text = start
	le.select_all_on_focus = true
	le.custom_minimum_size = Vector2(500, 44)
	le.add_theme_font_size_override("font_size", 24)
	v.add_child(le)
	var h: = HBoxContainer.new()
	v.add_child(h)
	var ok: = Button.new(); ok.text = "Tamam"; ok.custom_minimum_size = Vector2(170, 40); h.add_child(ok)
	var no: = Button.new(); no.text = "Vazgeç"; no.custom_minimum_size = Vector2(170, 40); h.add_child(no)
	if numeric:
		le.text_changed.connect( func(t: String):
			var d: = ""
			for c in t:
				if c >= "0" and c <= "9":
					d += c
			if d != t:
				le.text = d
				le.caret_column = d.length())
	var close: = func():
		if is_instance_valid(_fi_layer):
			_fi_layer.queue_free()
		_fi_layer = null
		player.frozen = false
	var finish: = func(t: String):
		close.call()
		t = t.strip_edges()
		if numeric and t == "":
			cancel.call()
			return
		done.call(t)
	ok.pressed.connect( func(): finish.call(le.text))
	le.text_submitted.connect( func(t): finish.call(t))
	no.pressed.connect( func():
		close.call()
		cancel.call())
	le.call_deferred("grab_focus")

func _shop_gng(category: String = "", page: int = 0) -> void :
	var ch: Array = []
	if category == "":
		for group in ["Tişört", "Atlet", "Şort", "Sweatshirt", "Eşofman", "Boxer"]:
			ch.append([group, func(): _shop_gng(group)])
	else:
		var ids: Array[String] = []
		for id in Game.OUTFITS:
			var item: Dictionary = Game.OUTFITS[id]
			if item.get("brand", "") != "GNG" or item.get("kategori", "") != category:
				continue
			ids.append(id)
		for n in range(page * 6, mini((page + 1) * 6, ids.size())):
			var id: String = ids[n]
			var item: Dictionary = Game.OUTFITS[id]
			var label: String = "%s — %d ₺" % [item["ad"], int(item["fiyat"])]
			if Game.owned_outfits.has(id):
				label = item["ad"] + " — sende var, giy"
			ch.append([label, func(): _gng_product(id, category, page)])
		if page > 0:
			ch.append(["Önceki sayfa", func(): _shop_gng(category, page - 1)])
		if (page + 1) * 6 < ids.size():
			ch.append(["Sonraki sayfa", func(): _shop_gng(category, page + 1)])
		ch.append(["Kategoriler", func(): _shop_gng()])
	ch.append(["Kapat", Callable()])
	hud.show_dialog("GNG", "Ghetto Need Gangstaz koleksiyonu" if category == "" else category, ch)

func _gng_product(id: String, category: String, page: int) -> void :
	var item: Dictionary = Game.OUTFITS[id]
	var image_path: String = "res://assets/gng_products/%s.jpg" % id
	var photo: Texture2D = load(image_path) if ResourceLoader.exists(image_path) else null
	var price: int = int(item["fiyat"])
	var text: String = "%s\n%d ₺" % [item["ad"], price]
	if Game.owned_outfits.has(id):
		text += "  •  Gardırobunda"
	hud.show_product_dialog("GNG · " + category, text, photo, [
		["Giy / satın al", func():
			if Game.buy_outfit(id):
				hud.show_notify(item["ad"] + " giyildi.")], 
		["Ürün listesine dön", func(): _shop_gng(category, page)], 
		["Kapat", Callable()]])

func _shop_garage() -> void :
	var ch: Array = []
	ch.append(["Galeri: araba satın al (doğu yolu girişindeki Şahin Motors'ta daha geniş seçenek var)", func(): _car_gallery()])
	if Game.owns_car:
		ch.append(["Arabanı boyat (150 ₺)", func(): _car_colors()])
	ch.append(["Aracını boyat (300 ₺) — aranmayı sıfırlar", func(): _paint()])
	if side.teslimat_available():
		ch.insert(0, ["Yan iş: Teslimat (araba götür, 250 ₺)", func(): side.start_teslimat()])
	neighborhood.add_choices(ch, "kemal")
	ch.append(["Kapat", Callable()])
	hud.show_dialog("Usta Kemal", tr("Ne lazım? Motor, boya, lastik... Galeride de birkaç güzel parça var. Polis görmeden gelirsen boyayı da hallederiz.") + _esnaf_note("kemal"), ch)


func _car_gallery(page: int = 0) -> void :
	var ch: Array = []
	var ids: Array = CarModels.MODELS.keys()
	ids.sort_custom( func(a, b): return int(CarModels.MODELS[a]["fiyat"]) < int(CarModels.MODELS[b]["fiyat"]))
	var page_size: = 8
	var last_page: = maxi(0, (ids.size() - 1) / page_size)
	page = clampi(page, 0, last_page)
	for id in ids.slice(page * page_size, mini(ids.size(), (page + 1) * page_size)):
		var d: Dictionary = CarModels.MODELS[id]
		var owned: bool = Game.owns_car and Game.car_model == id
		ch.append(["%s — %s, %d km/sa — %d ₺%s" % [d["ad"], CarModels.CLASS_NAMES[d["sinif"]], int(float(d["vmax"]) * 3.6), int(d["fiyat"]), "  (sende)" if owned else ""], func():
			if owned:
				return
			if Game.spend(int(d["fiyat"])):
				Game.owns_car = true
				Game.car_model = id
				var cols: Array = d["colors"]
				Game.car_color = cols[0]
				if _own_car != null and is_instance_valid(_own_car):
					remove_car(_own_car)
					_own_car = null
				_spawn_own_car()
				Game.change_rep(1, 4)
				hud.show_notify("%s evinin önüne park edildi." % d["ad"])])
	if page > 0:
		ch.append(["Önceki sayfa", func(): _car_gallery(page - 1)])
	if page < last_page:
		ch.append(["Sonraki sayfa", func(): _car_gallery(page + 1)])
	ch.append(["Geri", func(): _shop_garage()])
	hud.show_dialog("Galeri", "Klasikten süper spora... Hangisi?  ·  Sayfa %d/%d" % [page + 1, last_page + 1], ch)

func _car_colors() -> void :
	var ch: Array = []
	for c in [["Siyah", Color(0.04, 0.04, 0.045)], ["Beyaz", Color(0.92, 0.92, 0.9)], ["Kırmızı", Color(0.7, 0.04, 0.04)], ["Lacivert", Color(0.06, 0.1, 0.3)], 
			["Gümüş", Color(0.62, 0.64, 0.66)], ["Mor", Color(0.4, 0.08, 0.4)], ["Limon yeşili", Color(0.55, 0.8, 0.05)], ["Turuncu", Color(0.95, 0.45, 0.03)]]:
		var col: Color = c[1]
		ch.append([c[0], func():
			if Game.spend(150):
				Game.car_color = col
				if _own_car != null and is_instance_valid(_own_car):
					_own_car.recolor(col)
				hud.show_notify("Araban yeni rengiyle hazır.")])
	ch.append(["Geri", func(): _shop_garage()])
	hud.show_dialog("Boya", "Hangi renk olsun?", ch)

func _paint() -> void :
	if Game.wanted == 0:
		hud.show_notify("Kemal: Boyaya gerek yok, temizsin.")
		return
	for p in police.cars + police.officers:
		if is_instance_valid(p) and p.global_position.distance_to(player.global_position) < 40.0:
			hud.show_notify("Kemal: Polis burnumuzun dibinde, şimdi olmaz!")
			return
	if Game.spend(300):
		Game.set_wanted(0)
		police.suspect_outfit = ""
		Game.change_rep(0, 2)
		hud.show_notify("Kemal işi temiz bitirdi. Artık aranmıyorsun.")

func _on_vehicle() -> void :
	if not _started or hud.dialog_open() or get_tree().paused or player.down:
		return
	if lunapark != null and lunapark.is_riding():
		return
	if player.vehicle != null:
		_exit_vehicle()
		return
	var best: Car = null
	var bd: = 3.8
	for c in cars:
		if not is_instance_valid(c):
			continue
		var d: = player.global_position.distance_to(c.global_position)
		if d < bd:
			bd = d
			best = c
	if best == null:
		hud.show_notify("Yakında binilecek bir araç yok.")
		return
	if best.kind in ["civil", "police"]:
		# v0.27.9: araç çalmak için maymuncuk lazım (KaranlıkAğ'dan alınır); her araçta bir maymuncuk kırılır
		if not Game.has_item("maymuncuk"):
			hud.show_notify("Araç kilitli. Çalmak için maymuncuk lazım — telefondaki KaranlıkAğ'dan alabilirsin." if Game.flags.get("darkweb", false) else "Araç kilitli. Kilidi açacak bir maymuncuğun yok.")
			return
		Game.remove_item("maymuncuk")
		Sfx.play("click", -4.0, 0.6)
		hud.show_notify("Maymuncukla kilidi açtın. (Kalan maymuncuk: %d)" % int(Game.inventory.get("maymuncuk", 0)))
	if best.kind == "police":
		# v0.27.1: polis arabası çalınabilir — aranma +2, araç polis sisteminden çıkar
		if police != null:
			police.cars.erase(best)
			police.barricades = police.barricades.filter( func(b): return b[0] != best)
		best.police_sys = null
		best.kind = "stolen_police"
		best.chasing = false
		Game.add_wanted(2, "Polis aracını çaldın!")
		hud.show_notify("Polis arabasını çaldın! Korna tuşu sireni açıp kapatır.")
	if best.kind == "civil":
		var e: = events.report("hirsizlik", player, null, best.global_position, 2.0 if best.mode == Car.Mode.TRAFFIC else 1.5, true)
		if best.mode == Car.Mode.TRAFFIC:
			Game.change_rep(-5, 4)
			hud.show_notify("Şoförü araçtan indirdin!")
		elif int(e["witnesses"]) == 0:
			hud.show_notify("Kimse görmedi... Araç senin.")
		best.kind = "stolen"
	player.enter_vehicle(best)
	best.mode = Car.Mode.PLAYER
	cam.target = best
	cam.set_vehicle_mode(true)
	var f: = best.forward()
	cam.snap_behind(atan2( - f.x, - f.z))
	Sfx.play("door", -10.0, 1.3)
	hud.show_notify("%s  •  %s  •  %d km/sa" % [best.display_name, best.class_name_tr(), int(best.vmax * 3.6)])

func _exit_vehicle() -> void :
	var c: Car = player.vehicle
	if c == null:
		return
	if absf(c.speed) > 6.0:
		hud.show_notify("Önce yavaşla!")
		return
	c.make_parked()
	player.exit_vehicle(c.global_position - c.global_transform.basis.x * 1.8 + Vector3(0, 0.3, 0))
	cam.target = player
	cam.set_vehicle_mode(false)
	Sfx.play("door", -10.0, 1.3)
	Sfx.set_engine(false)
	store_car_positions()

func exit_vehicle_forced() -> void :
	var c: Car = player.vehicle
	if c == null:
		return
	c.speed = 0.0
	c.make_parked()
	player.exit_vehicle(c.global_position - c.global_transform.basis.x * 1.8 + Vector3(0, 0.3, 0))
	cam.target = player
	cam.set_vehicle_mode(false)
	Sfx.set_engine(false)
	store_car_positions()


func _process(delta: float) -> void :
	_gun_report_t -= delta
	world.update_lights(delta)
	if not _started:
		_update_dynres(delta)
		_update_menu_camera(delta)
		_update_day(0.0)
		_update_lod(delta)
		return
	_race_update(delta)
	street_shops.tick(delta)
	_corpse_cleanup(delta)
	demo_story.tick(delta)
	hud.update_gun(player)
	_update_dynres(delta)
	_update_day(delta)
	if Game.day != _last_day:
		_last_day = Game.day
		for n in npcs:
			if is_instance_valid(n):
				n.daily_decay()
		_fight_reported.clear()
		territory.daily_tick()
		family.on_new_day()
		hospital.on_new_day()
		hirtiye.on_new_day()
		phone.on_new_day()
		crew_talk.on_new_day()
		realestate.on_new_day()
		business.on_new_day()
		rivals.on_new_day()
		car_dealer.on_new_day()
		if str(Game.flags.get("sakal", "stubble")) == "clean" and Game.day - int(Game.flags.get("sakal_gun", Game.day)) >= 2:
			Game.flags["sakal"] = "stubble"
			Game.outfit_changed.emit(Game.outfit)
			hud.show_notify("Sakalın yine uzadı; üç günlük sakal oldu.")
		computer.on_new_day()
	if _ko_t > 0.0:
		_ko_t -= delta
		if _ko_t <= 0.0:
			_wake_after_ko()
	player.cam_yaw = cam.yaw
	cam.lock_target = player.lock_target if player.blocking else null
	_shop_t -= delta
	if _shop_t <= 0.0:
		_shop_t = 1.0
		world.update_shops(Game.day_time)
		for kind in _shop_signs:
			(_shop_signs[kind] as Interactable).enabled = DemoGate.locked_shop(kind) or not world.shops[kind]["open"]
		Sfx.update_ambience(Game.day_time, world.is_inside_interior(player.global_position))
	_update_lod(delta)
	_hud_t -= delta
	if _hud_t <= 0.0:
		_hud_t = 0.25
		hud.set_time(Game.time_string())
		hud.minimap.police = police.cars + police.officers
		_camera_access_tick()
		hud.nav_lbl.text = hud.minimap.guidance
		_update_waypoint_beam()
		hud.suspicion = 0.0
	if player.vehicle != null:
		var car: Car = player.vehicle
		hud.speed_lbl.text = "%d km/sa   %s" % [int(absf(car.speed) * 3.6), "G" if car.gear == 0 else "%d. vites" % car.gear]
		Sfx.set_engine(true, clampf(absf(car.speed) / car.vmax, 0.0, 1.0), car.last_throttle, car.rpm01, car.gear)
		Sfx.set_skid(clampf((car.slip - 2.5) / 6.0, 0.0, 1.0) + (0.6 if Input.is_action_pressed("brake") and absf(car.speed) > 9.0 else 0.0))
		Sfx.set_music(bool(Game.flags.get("tel_muzik", false)) and not _music_blocked(), -9.0)   # v0.24.5: yalnızca telefondan Mahalle FM açılırsa
	else:
		hud.speed_lbl.text = ""
		Sfx.set_engine(false)
		Sfx.set_music((Game.has_meta("trailer_music") or bool(Game.flags.get("tel_muzik", false))) and not _music_blocked(), -8.0)
	police.process_police(delta)
	territory.process_war(delta)
	territory.process_district(delta)
	side.process(delta)
	family.process(delta)
	hirtiye.process(delta)
	south.process(delta)
	sanayi.process(delta)
	station.process(delta)
	_story_anchor_t -= delta
	if _story_anchor_t <= 0.0:
		_story_anchor_t = 2.0
		_anchor_story_npcs()
	for fl in world.fire_lights:
		(fl as OmniLight3D).light_energy = 1.4 + sin(Time.get_ticks_msec() * 0.013 + fl.position.x) * 0.25 + randf() * 0.2

	_ui_t -= delta
	if _ui_t > 0.0:
		return
	_ui_t = 0.1
	hud.set_status(Game.weapon_stats()["ad"], crew_size(), Game.zone_at(player.global_position), territory.war_progress(), player.crouching, _stealth_state())
	if not police.is_arresting():
		if social.taunt_t > 0.0 and social.taunt_npc != null:
			hud.set_prompt("[%s] Cevap ver — %s sana sataşıyor" % [Settings.key_name("interact"), social.taunt_npc.npc_name])
		elif lunapark != null and lunapark.is_riding():
			hud.set_prompt("[%s] İn" % Settings.key_name("interact"))
		else:
			var ia: = player.nearest_interactable()
			var bs: Node3D = player._find_target(1.6, 0.45) if player.vehicle == null else null
			if player.crouching and bs is NPC and player._is_unaware_behind(bs) and Game.equipped in ["bicak", ""]:
				hud.set_prompt("[Sol tık] %s — %s" % ["Sessiz infaz" if Game.equipped == "bicak" else "Sessizce bayılt", bs.npc_name])
			elif ia != null:
				hud.set_prompt("[%s] %s" % [Settings.key_name("interact"), ia.prompt])
			elif player.vehicle == null and _nearest_car_name() != "":
				hud.set_prompt("[%s] Araç: %s" % [Settings.key_name("vehicle"), _nearest_car_name()])
			elif _in_fight():
				hud.set_prompt("Sol tık: vur   Sağ tık: savun")
			else:
				hud.set_prompt("")




var _dr_scale: = 1.0
var _dr_t: = 0.0
var _dr_gpu: = 0.0
var _dr_n: = 0
var _dr_on: = false
var _dr_cool: = 0.0
var _dr_calm: = 0
func _update_dynres(delta: float) -> void :
	var vp: = get_viewport()
	var base: float = float(Settings.get_v("render_scale"))
	if not Settings.get_v("dyn_res") or RenderingServer.get_current_rendering_method() == "gl_compatibility":
		if _dr_scale != base:
			_dr_scale = base
			vp.scaling_3d_scale = base
		return
	if not _dr_on:
		_dr_on = true
		_dr_scale = base
		RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
	_dr_gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid())
	_dr_n += 1
	_dr_t += delta
	if _dr_t < 0.6:
		return
	var gpu_ms: = _dr_gpu / maxf(1.0, _dr_n)
	_dr_t = 0.0
	_dr_gpu = 0.0
	_dr_n = 0
	var fps_cap: float = float(Engine.max_fps) if Engine.max_fps > 0 else 60.0
	var target_ms: = 1000.0 / minf(60.0, fps_cap)



	_dr_cool = maxf(0.0, _dr_cool - 0.6)
	var ns: = _dr_scale
	if gpu_ms > target_ms * 0.95:
		_dr_calm = 0
		if _dr_cool <= 1.5:
			ns -= 0.1 if gpu_ms > target_ms * 1.3 else 0.05
	elif gpu_ms < target_ms * 0.6:
		_dr_calm += 1
		if _dr_calm >= 4 and _dr_cool <= 0.0:
			ns += 0.05
			_dr_calm = 0
	else:
		_dr_calm = 0
	# v0.58.3: namazda yüzler bulanıklaşmasın — çözünürlük tabanı yüksek tutulur
	var lo: = minf(0.6, base)
	if cami != null and cami.player_in:
		lo = minf(0.85, base)
	ns = clampf(ns, lo, base)
	if absf(ns - _dr_scale) > 0.001:
		_dr_scale = ns
		_dr_cool = 4.0
		vp.scaling_3d_scale = ns



var _wp_beam: MeshInstance3D
func _update_waypoint_beam() -> void :
	var wp: Vector3 = hud.minimap.waypoint
	if _wp_beam == null:
		_wp_beam = MeshInstance3D.new()
		var cm: = CylinderMesh.new()
		cm.top_radius = 0.6
		cm.bottom_radius = 0.6
		cm.height = 30.0
		cm.radial_segments = 12
		cm.cap_top = false
		cm.cap_bottom = false
		_wp_beam.mesh = cm
		var m: = StandardMaterial3D.new()
		m.albedo_color = Color(0.75, 0.45, 1.0, 0.22)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_wp_beam.material_override = m
		_wp_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_wp_beam)
	_wp_beam.visible = wp != Vector3.INF and player.global_position.x < 200.0 and not Game.has_meta("cutscene") and not Engine.has_meta("hirt_trailer")
	if _wp_beam.visible:
		_wp_beam.global_position = wp + Vector3(0, 15.0, 0)


func _update_lod(delta: float) -> void :



	var ref: Vector3 = (cam.camera.global_position if _started else menu_cam.global_position)
	var vc: = get_viewport().get_camera_3d()
	if _started and vc != null and vc != cam.camera:
		ref = vc.global_position
	var lvl: int = int(Settings.get_v("lod"))
	var near: float = [20.0, 30.0, 45.0][lvl]
	var mid: float = [50.0, 80.0, 110.0][lvl]
	var total: = npcs.size()
	if total > 0:
		var slice: = maxi(8, ceili(total / 15.0))
		for k in mini(slice, total):
			_lod_cursor = (_lod_cursor + 1) % total
			var n = npcs[_lod_cursor]
			if not is_instance_valid(n):
				continue
			var d: float = n.global_position.distance_to(ref)
			n.lod = 0 if d < near else (1 if d < mid else 2)
			if n.model:
				n.model.set_shadows(d < near * 0.9)

				n.model.use_impostor(d > HumanModel.IMP_RANGE - 8.0 and n.state not in [NPC.S.DOWN, NPC.S.DEAD] and not n._seated and n.model.can_impostor())
				n.model.imp_frozen = n.model._imp_on and d > HumanModel.IMP_RANGE + 14.0
	_lod_t -= delta
	if _lod_t > 0.0:
		return
	_lod_t = 0.5
	# v0.29.0: NPC olmayan karakterler (esnaf, çocuklar, seyirciler, iç mekân kişileri) uzaktaysa gölge düşürmez
	var sh_r: float = near * 0.75
	for hm in HumanModel.all_models:
		if is_instance_valid(hm) and not (hm.get_parent() is NPC) and hm != player.model:
			hm.set_shadows(hm.global_position.distance_to(ref) < sh_r)
	for c in cars:
		if is_instance_valid(c):
			c.set_far(c.global_position.distance_to(ref) > near * 1.5)
	if sanayi != null:
		sanayi.update_lod(ref, near)



func _update_mouse_mode() -> void :
	var want_capture: bool = _started and not get_tree().paused and not menus.is_open() and not hud.dialog_open() and not relations.is_open() and not inventory_panel.is_open() and not (phone != null and phone.is_open()) and not (computer != null and computer.is_open()) and not (auction != null and auction.ui_open()) and not (car_mods != null and car_mods.input_open()) and not _forma_input_open()
	var free_mode: = Input.MOUSE_MODE_CONFINED if Settings.get_v("confine_mouse") else Input.MOUSE_MODE_VISIBLE
	var m: = Input.MOUSE_MODE_CAPTURED if want_capture else free_mode
	if Input.mouse_mode != m and DisplayServer.get_name() != "headless":
		if m == Input.MOUSE_MODE_CAPTURED and cam:
			cam.mute_input(0.2)
		Input.mouse_mode = m

func _update_menu_camera(delta: float) -> void :
	_menu_t += delta * 0.05
	var c: = Vector3(10, 0, -5)
	var p: = c + Vector3(cos(_menu_t) * 62.0, 24.0, sin(_menu_t) * 62.0)
	menu_cam.global_position = p
	menu_cam.look_at(c + Vector3(0, 10, 0), Vector3.UP)

func _nearest_car_name() -> String:
	for c in cars:
		if is_instance_valid(c) and c.kind != "police" and c.mode != Car.Mode.PLAYER:
			if player.global_position.distance_to(c.global_position) < 3.8:
				return c.display_name + (" (çal)" if c.kind == "civil" else "")
	return ""



func _stealth_state() -> float:
	var best: = 0.0
	for g in territory.members:
		if is_instance_valid(g) and not g.is_neutralized() and g.global_position.distance_to(player.global_position) < 30.0:
			best = maxf(best, 1.0 if g.alerted else g.detect)
	return best




func _anchor_story_npcs() -> void :
	if Game.has_meta("cutscene"):
		return
	for n in npcs:
		if not is_instance_valid(n) or not (n is NPC) or n.story_action == "" or n.work == Vector3.INF:
			continue
		if n.is_crew:   # v0.35.0: ekipteki hikâye karakteri iş yerine geri ışınlanmasın
			continue
		if n.has_meta("nb_busy"):   # v0.45.0: mahalle olayındaki esnaf
			continue
		if n.state in [NPC.S.DIALOG, NPC.S.FIGHT, NPC.S.DOWN, NPC.S.DEAD, NPC.S.HOME, NPC.S.CONFRONT, NPC.S.FOLLOW]:
			continue
		if n.current_place() != "work":
			continue
		var far: bool = n.global_position.distance_to(n.work) > 4.0
		if far and ( not n.visible_on_screen or n.global_position.distance_to(player.global_position) > 30.0):
			n._release_seat()
			n._place = "work"
			n.global_position = n.work + Vector3(0, 0.1, 0)
			n._path = PackedVector3Array()
			n._show(true)
			n._arrive()


# v0.27.3: genel optimizasyon — uzak ışıkları söndür, uzak yazıları ve ufak süsleri çizme
func _optimize_world(root: Node) -> void:
	var n_l: = 0
	var n_t: = 0
	var stack: Array = [root]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		for c in nd.get_children():
			stack.append(c)
		if nd is OmniLight3D or nd is SpotLight3D:
			var l: Light3D = nd
			if not (nd.get_parent() is Car) and not l.has_meta("x13"):
				l.light_energy *= 1.3   # v0.27.6: çevre ışıkları +%30
				l.set_meta("x13", true)
			if not l.distance_fade_enabled:
				l.distance_fade_enabled = true
				l.distance_fade_begin = 45.0
				l.distance_fade_length = 15.0
				l.distance_fade_shadow = 25.0
				n_l += 1
		elif nd is Label3D:
			var lb: Label3D = nd
			if lb.visibility_range_end == 0.0:
				lb.visibility_range_end = 90.0
				n_t += 1
	print("[opt] ışık=%d yazı=%d" % [n_l, n_t])


# v0.27.7: öldürülen adamlar sırayla kalkar — her 10 saniyede bir ceset (en eskisi, en az 10 sn yerde kalmış olan)
# yere gömülür gibi kaybolur. Ekip adamları ve hikâye karakterleri hariç.
var _corpse_t: = 10.0
func _corpse_cleanup(delta: float) -> void:
	_corpse_t -= delta
	if _corpse_t > 0.0:
		return
	_corpse_t = 10.0
	var oldest: NPC = null
	var pool: Array = npcs.duplicate()
	for g in territory.members:
		if not pool.has(g):
			pool.append(g)
	for n in pool:
		if not is_instance_valid(n) or not (n is NPC):
			continue
		var c: NPC = n
		if c.state != NPC.S.DEAD or c._dead_t < 8.0 or c.is_crew or c.story_action != "" or c.has_meta("sinking"):
			continue
		if oldest == null or c._dead_t > oldest._dead_t:
			oldest = c
	if oldest == null:
		return
	oldest.set_meta("sinking", true)
	var tw: = oldest.create_tween()
	tw.tween_property(oldest, "global_position:y", oldest.global_position.y - 0.7, 1.2)
	tw.tween_callback(func(): remove_npc(oldest))


# v0.27.8: H tuşu — çantadaki sağlık çantası ya da sargı bezini kullan.
# Az yaralıysan önce sargı bezi (+45 can), ağır yaralıysan (can < 50) ya da sargı yoksa ilk yardım çantası (tam can).
func _use_medkit() -> void:
	if Game.health >= 99.5:
		hud.show_notify("Canın dolu.")
		return
	var has_b: = Game.has_item("bandaj")
	var has_k: = Game.has_item("ilk_yardim")
	if not has_b and not has_k:
		hud.show_notify("Çantanda sağlık çantası ya da sargı bezi yok. Eczaneden alabilirsin.")
		return
	var id: = "bandaj"
	if has_k and (not has_b or Game.health < 50.0):
		id = "ilk_yardim"
	player.start_eat(id)
	Sfx.play("click", -6.0, 0.7)


# v0.27.9: KaranlıkAğ — güvenlik kamerası erişimi: haritada çete adamları görünür, devriye yaklaşınca uyarı
func camera_access_active() -> bool:
	return float(Game.flags.get("kamera_bitis", -1.0)) > _abs_hour()

var _cam_warn_t: = 0.0
func _camera_access_tick() -> void:
	if not camera_access_active():
		if not hud.minimap.gangs.is_empty():
			hud.minimap.gangs = []
		return
	var gl: Array = []
	for g in territory.members:
		if is_instance_valid(g) and not g.is_neutralized() and g.global_position.distance_to(player.global_position) < 140.0:
			gl.append(g)
	hud.minimap.gangs = gl
	_cam_warn_t -= 0.25
	if _cam_warn_t > 0.0:
		return
	for pc in police.cars:
		if is_instance_valid(pc) and pc.global_position.distance_to(player.global_position) < 55.0:
			hud.show_notify("Kamera: devriye %d m yakınında." % int(pc.global_position.distance_to(player.global_position)))
			_cam_warn_t = 12.0
			break
