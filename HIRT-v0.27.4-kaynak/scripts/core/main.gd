extends Node3D
const ConcertScene = preload("res://scripts/systems/concert_venue.gd")
const DemoStoryScene = preload("res://scripts/systems/demo_story.gd")



var world: WorldBuilder
var pednav: PedNav
var player: Player
var cam: CameraRig
var cutscene: MissionCutscene
var intro: StoryIntro
var phone: PhoneUI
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
var realestate: RealEstate
var rivals: Node
var gym: Node
var street_shops: StreetShops
var car_dealer: CarDealer
var car_mods: CarMods
var estate_guards: EstateGuards
var arsa_builds: ArsaBuilds
var kids: KidsPlay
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
	randomize()

	if String(Game.get_meta("pending", "")) != "":
		_boot_progress_base = 0.5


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
	phone = PhoneUI.new()
	phone.setup(self)
	add_child(phone)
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
	await _step(0.8, "Son dokunuşlar")
	_place_interactables()
	rivals = load("res://scripts/systems/rival_estates.gd").new()
	rivals.name = "RakipMulkler"
	add_child(rivals)
	rivals.setup(self)
	gym = load("res://scripts/systems/gym.gd").new()
	gym.name = "SporSalonu"
	add_child(gym)
	gym.setup(self)
	street_shops = StreetShops.new()
	street_shops.setup(self)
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
	_optimize_world(self)
	realestate = RealEstate.new()
	realestate.name = "Emlak"
	add_child(realestate)
	realestate.setup(self)
	auction = AuctionHouse.new()
	add_child(auction)
	auction.setup(self)
	concert = ConcertScene.new()
	add_child(concert)
	concert.setup(self)
	_fade_far_lights()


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
	if pending == "" and DisplayServer.get_name() != "headless" and not Settings.get_v("auto_quality_done") and not _started:
		_auto_quality()


func _auto_quality() -> void :
	for i in 60:
		await get_tree().process_frame
	var t0: = Time.get_ticks_usec()
	var n: = 90
	for i in n:
		await get_tree().process_frame
	var fps: = n / maxf(0.001, (Time.get_ticks_usec() - t0) / 1000000.0)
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
	var t0: = Time.get_ticks_usec()
	var n: = 90
	for i in n:
		await get_tree().process_frame
	var fps: = n / maxf(0.001, (Time.get_ticks_usec() - t0) / 1000000.0)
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
	env.ssao_intensity = 1.8
	env.ssao_power = 1.4
	env.ssao_detail = 0.6
	env.ssao_light_affect = 0.15
	env.ssil_radius = 6.0
	env.ssil_intensity = 0.8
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
		sun.shadow_enabled = sq > 0
		if sq > 0:
			RenderingServer.directional_shadow_atlas_set_size([1024, 1024, 2048, 4096][sq], true)
			RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][sq])
			sun.directional_shadow_max_distance = [40.0, 45.0, 80.0, 130.0][sq]
			sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if sq < 3 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	if _gfx_changed("quality", Vector2i(q, Settings.applied_upscale)):

		get_viewport().msaa_3d = Viewport.MSAA_DISABLED if Settings.applied_upscale == 2 else [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_4X][q]

		RenderingServer.sub_surface_scattering_set_quality([RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_DISABLED, RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_DISABLED, RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_LOW, RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_MEDIUM][q])
		get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q == 0 else Viewport.SCREEN_SPACE_AA_DISABLED
		env.ssao_enabled = q >= 1
		env.ssil_enabled = q >= 3
		sun.light_angular_distance = 0.5 if q >= 3 else 0.0
		RenderingServer.environment_set_ssao_quality([RenderingServer.ENV_SSAO_QUALITY_VERY_LOW, RenderingServer.ENV_SSAO_QUALITY_VERY_LOW, RenderingServer.ENV_SSAO_QUALITY_LOW, RenderingServer.ENV_SSAO_QUALITY_MEDIUM][q], true, 0.5, 2, 50, 300)
		RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_LOW, true, 0.5, 4, 50, 300)
		sky.radiance_size = [Sky.RADIANCE_SIZE_32, Sky.RADIANCE_SIZE_64, Sky.RADIANCE_SIZE_64, Sky.RADIANCE_SIZE_128][q]
		env.glow_enabled = q >= 1
		world.set_detail_quality(q)
	env.ssr_enabled = Settings.get_v("ssr")
	if _gfx_changed("npc_density", int(Settings.get_v("npc_density"))):
		apply_npc_density()
	if _gfx_changed("fx_q", int(Settings.get_v("fx_q"))) and fx != null:
		fx.set_quality(int(Settings.get_v("fx_q")))
	var vd: int = int(Settings.get_v("view_distance"))
	cam.camera.far = [160.0, 260.0, 400.0][vd]
	env.fog_density = [0.006, 0.0035, 0.002][vd]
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
	Game.day_time += delta * 24.0 / Settings.day_length_sec()
	if Game.day_time >= 24.0:
		Game.day_time -= 24.0
		Game.day += 1
	var t: = Game.day_time
	var elev: = sin((t - 6.0) / 12.0 * PI)
	sun.rotation = Vector3( - maxf(elev, 0.1) * 1.2 - 0.1, deg_to_rad(-35) + (t - 12.0) * 0.2, 0)
	var daylight: = clampf(elev * 2.0 + 0.15, 0.0, 1.0)
	var golden: = clampf(1.0 - absf(elev - 0.08) * 5.0, 0.0, 1.0)
	sun.light_energy = lerpf(0.16, 1.25, daylight)


	if player != null:
		var indoor: bool = _started and player.global_position.x > 200.0
		if sun.visible == indoor:
			sun.visible = not indoor
	sun.light_color = Color(0.55, 0.65, 1.0).lerp(Color(1.0, 0.62, 0.38), clampf(daylight * 3.0, 0, 1)).lerp(Color(1.0, 0.96, 0.9), clampf(elev * 3.0, 0, 1))

	env.ambient_light_color = Color(0.17, 0.19, 0.3)
	env.ambient_light_sky_contribution = lerpf(0.2, 1.0, daylight)
	env.ambient_light_energy = lerpf(1.25, 1.0, daylight)
	env.fog_light_color = Color(0.05, 0.06, 0.1).lerp(Color(0.72, 0.78, 0.86), daylight).lerp(Color(0.95, 0.68, 0.45), golden * 0.5)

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
	world.bulb_mat.emission_energy_multiplier = 4.0 if night else 0.2
	world.set_night_windows(clampf(1.0 - daylight * 1.6, 0.0, 1.0) * 0.55)
	if night != _lights_on:
		_lights_on = night
		for l in world.night_lights:
			l.light_energy = 7.0 if night else 0.0
			l.visible = night
	for c in cars:
		if is_instance_valid(c):
			c.set_headlights(night and c.mode != Car.Mode.PARKED)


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
	Game.money_changed.emit(Game.money)
	Game.reputation_changed.emit(0, 0)
	Game.wanted_changed.emit(0)
	Game.outfit_changed.emit(Game.outfit)
	_place_population()
	territory.reset_or_populate()
	_begin_play()
	_wake_at_home()
	missions.refresh_hint()

	if Settings.get_v("intro_cine") and ( not is_script_run() or Engine.has_meta("test_intro_cine")):
		intro.play( func():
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
	var to: Vector3 = InteriorBuilder.HOME_O + Vector3(-3.55, 0, 0.6) - wp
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
		Game.autosave(player.global_position)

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
			Game.save_game(player.global_position, int(arg))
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
		_on_interact()
	elif event.is_action_pressed("vehicle"):
		_on_vehicle()
	elif event.is_action_pressed("camera_mode"):
		cam.toggle_mode()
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
	elif event.is_action_pressed("slot1"):
		Game.equip("")
	elif event.is_action_pressed("slot2"):
		if Game.has_item("bicak"):
			Game.equip("bicak")
		else:
			hud.show_notify("Bıçağın yok.")
	elif event.is_action_pressed("slot3"):
		if Game.has_item("sopa"):
			Game.equip("sopa")
		else:
			hud.show_notify("Sopan yok.")
	elif event.is_action_pressed("slot4"):

		var owned: Array = Game.GUNS.filter( func(g): return Game.has_item(g))
		if owned.is_empty():
			hud.show_notify("Ateşli silahın yok." if Game.guns_unlocked() else "Henüz silahın yok. Silah işi hikâyenin ilerisinde açılır.")
		else:
			var i: = owned.find(Game.equipped)
			Game.equip(owned[(i + 1) % owned.size()])
			hud.show_notify(Game.ITEMS[Game.equipped]["ad"])
	elif event.is_action_pressed("use_heal"):
		var hid: = Game.best_heal()
		if hid == "":
			hud.show_notify("Çantanda yiyecek ya da ilaç yok." if Game.heal_count() == 0 else "Canın ve dayanıklılığın dolu.")
		else:
			Game.use_item(hid)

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
		["Tura katıl", func():
			_race_armed = true
			_race_checkpoint = 0
			_race_time = 0.0
			_race_drift = 0.0
			hud.show_notify("Arabaya bin ve başlangıç çizgisinden geç.")], 
		["Vazgeç", Callable()]])

func _race_update(delta: float) -> void :
	if not _race_armed or player.vehicle == null:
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
	if _race_checkpoint == 1:
		hud.show_notify("Tur başladı! Düzlükten güney firketesine bas.")
	elif _race_checkpoint >= RACE_GATES.size():
		_race_armed = false
		var reward: = 150 + mini(300, int(_race_drift * 0.4))
		Game.add_money(reward, "Doğu pisti ödülü")
		hud.show_dialog("Doğu Pisti", "Tur tamamlandı: %.1f saniye\nDrift puanı: %d\nÖdül: %d ₺" % [_race_time, int(_race_drift), reward], [])
		missions.ax().on_race_done(_race_time)
	else:
		hud.show_notify("Kapı %d/4 geçti. Sıradaki viraja git." % _race_checkpoint)

func story_talk(action: String) -> void :
	if DemoGate.enabled() and action in ["talk_riza", "talk_giyim"]:
		hud.show_notify(DemoGate.message("Berber" if action == "talk_riza" else "Giyim mağazası"))
		return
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
	if DemoGate.enabled() and missions.stage() == 3 and Game.flags.get("m3_done", false):
		demo_story.start()
		return
	if not side.harac_available():
		missions.talk_cemil()
		return
	hud.show_dialog("Kara Cemil", "Ne var, ne yok? İş konuşalım.", [
		["Hikâye: " + MissionManager.TITLES[mini(missions.stage(), MissionManager.TITLES.size() - 1)], func(): missions.talk_cemil()], 
		["Yan iş: Haraç Turu (bakkal, berber, fırıncı)", func(): side.start_harac()], 
		["Kapat", Callable()]])

func _shop_bakkal() -> void :
	var ch: Array = []
	for id in ["simit", "ayran", "bandaj", "cicek", "cikolata"]:
		var it: Dictionary = Game.ITEMS[id]
		ch.append(["%s — %d ₺  (%s)" % [it["ad"], it["fiyat"], it["aciklama"]], func(): Game.buy_item(id)])
	_add_harac(ch, "hasan")
	ch.append(["Kapat", Callable()])
	var text: = "Hoş geldin evladım. Ne lazım?"
	if Game.zones.get("Çarşı", "") == "biz":
		text = "Hoş geldin... Haracı Cemil'in çocuklarına verdik, merak etme. Ne lazım?"
	hud.show_dialog("Bakkal Hasan", text, ch)

func _shop_berber() -> void :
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
	hud.show_dialog("Berber", "Otur bakalım delikanlı. Saç mı, sakal mı?", ch)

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
	ch.append(["Kapat", Callable()])
	hud.show_dialog("Çaycı Necati", ["Hasan Abi'nin ocağında yirmi yıl çay demledim, şimdi senin için demliyorum.", 
		"Çakallar dün akşam parkta toplanmışlar, haberin olsun.", "Necmi'nin adamları Yokuşbaşı'ndaki kıraathanede takılıyor.", 
		"Yokuşbaşı'nın kapısında hep iki adam bekler, kartı olmayanı sokmazlar.", "Polis bu aralar ocağın etrafında çok dolaşıyor.", 
		"Cemil Abi dedenin masasına kimseyi oturtmuyor, bilesin."].pick_random(), ch)

func _shop_firin() -> void :
	var ch: Array = []
	ch.append(["Taze simit — 10 ₺ (can +10)", func():
		if Game.spend(10):
			Game.health = minf(100.0, Game.health + 10.0)
			hud.show_notify("Fırından yeni çıkmış, susamlı.")])
	ch.append(["Poğaça + ayran — 25 ₺ (can +25, dayanıklılık)", func():
		if Game.spend(25):
			Game.health = minf(100.0, Game.health + 25.0)
			Game.regen_stamina(50)
			hud.show_notify("Karnın doydu.")])
	_add_harac(ch, "bayram")
	ch.append(["Kapat", Callable()])
	var text: String = ["Sabah beşte kalkarım, ilk ekmek altıda çıkar.", "Rahmetli deden her sabah buradan iki simit alırdı, biri kedilere.", 
		"Çakallar ekmek parası bile vermeden alıp gidiyordu..."].pick_random()
	if Game.zones.get("Çarşı", "") == "biz":
		text = "Haracı Cemil'in çocuklarına verdik. Ama kimse ekmeğimi bedava almıyor artık, sağ ol."
	hud.show_dialog("Fırıncı Bayram", text, ch)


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
		"bedri": ["Kör Bedri", P["bedri"], PI, 
			{"gender": "m", "age": "yasli", "style": "coat", "top": Color(0.22, 0.24, 0.2), "bottom": Color(0.18, 0.17, 0.16), "hair": "bald", 
			"beard": true, "hair_col": Color(0.55, 0.55, 0.52), "build": 1.05, "nose": 1.4, "accent": Color(0.1, 0.1, 0.1)}], 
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
	# v0.24: Bulvar Çayhanesi'nin babaları (kumar masalarında oturur)
	var WD = load("res://scripts/world/west_district.gd")
	for bi in WD.BABALAR.size():
		var bd: Array = WD.BABALAR[bi]
		var st: Array = WD.seat(int(bd[1]), int(bd[2]))
		var lk: Dictionary = (bd[3] as Dictionary).duplicate()
		lk["gender"] = "m"
		defs["baba_%d" % bi] = [bd[0], st[0], st[1], lk]
	if P.has("cayci_ramiz"):
		defs["cayci_ramiz"] = ["Çaycı Ramiz", P["cayci_ramiz"], PI, {"gender": "m", "age": "orta", "style": "shirt", "top": Color(0.95, 0.93, 0.88), "apron": true, "hair": "short", "stubble": true}]
	for id in defs:
		if DemoGate.enabled() and id == "yberber":
			continue
		var d: Array = defs[id]
		var ip: = IndoorPerson.new()
		var look: Dictionary = d[3]
		look["skin"] = People.SKINS[absi(hash(id)) % People.SKINS.size()]
		ip.setup(id, d[0], look, {"main": {"pos": d[1], "yaw": d[2], "pose": "sit" if (id == "act_husamettin" or id.begins_with("baba_")) else ""}}, [[0.0, "main"]])
		ip.player = player
		ip.set_meta("owner", self)
		add_child(ip)
		ip.interact = Interactable.create(ip, Vector3(0, 1.0, 0), 2.2, "Konuş: " + str(d[0]), "indoor", ip)
		ip.update_schedule(0.0, true)
		ip.said.connect( func(who, t):
			if _started and who.global_position.distance_to(player.global_position) < 10.0:
				hud.show_subtitle(who.display_name, t))
		extra_people[id] = ip
	extra_people["ybakkal"].mumbles = ["Kaçak çay geldi, kaçak!", "Necmi abi borcunu yine ödemedi...", "Ekmek bitti, ekmek!"]
	if extra_people.has("yberber"):
		extra_people["yberber"].mumbles = ["Sıradaki!", "Ense tıraşı yapalım mı?", "Kolonya, kolonya..."]
	extra_people["bedri"].mumbles = ["Hıh...", "Hurda alırım, hurda...", "Gözüm görmez ama kulağım iyi duyar."]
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
	elif pid == "cayci_ramiz":
		hud.show_dialog("Çaycı Ramiz", ["Çayınız tavşan kanı abi, babaların masasına önce.", "Burada kim kazanırsa çay ondan. Kural bu.", "Koca Reis'in yanına sakın kartsız oturma."].pick_random(), [["Eyvallah", Callable()]])
	else:
		district_shop(pid)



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
	var slots: = 4 - crew.size()
	if slots <= 0:
		hud.show_notify("Ekibin dolu (4 kişi).")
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
		hud.show_notify("%d kişi ekibe katıldı. Ekip: %d/4" % [joined, crew_size()])
	_update_crew_ids()


func on_crew_joined(n: NPC) -> void :
	hud.show_notify("%s ekibe katıldı. Ekip: %d/4" % [n.npc_name, crew_size()])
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

func _restore_crew() -> void :
	var i: = 0
	for id in Game.crew_ids:
		var n: = npc_by_id(id)
		if n != null and n.is_alive():
			n.join_crew(i)
			n.global_position = player.global_position + Vector3(randf_range(-2, 2), 0.1, randf_range(-2, 2))
			i += 1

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

func _model_color(mid: String, r: RandomNumberGenerator) -> Color:
	if mid == "taksi":
		return Color(0.98, 0.78, 0.05)
	var cols: Array = CarModels.def(mid)["colors"]
	return cols[r.randi() % cols.size()]

func _spawn_own_car() -> void :
	if _own_car != null and is_instance_valid(_own_car):
		return
	_own_car = spawn_car(world.points["home_parking"], PI * 0.5, "player_owned", Game.car_color, "", Game.car_model)
	SanayiSystem.apply_upgrades(_own_car)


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
		Interactable.create(self, P["ofis_pc"] + Vector3(0.45, 1, 0), 1.2, "Ofis · bilgisayarı aç", "ofis_pc")
	Interactable.create(self, P["depo"] + Vector3(0, 1, 0), 1.6, "Depo kapısı — defteri ara", "depo")
	if P.has("kahve_arka_oda"):
		Interactable.create(self, P["kahve_arka_oda"] + Vector3(0, 1, 0), 2.5, "Arka odadaki masaya otur", "kumar_odasi")
	if P.has("kahve_gizli_kapi"):
		Interactable.create(self, P["kahve_gizli_kapi"] + Vector3(0, 1, 0), 1.6, "Gizli ahşap kapı", "kahve_gizli_kapi")
	if P.has("drift_alan"):
		Interactable.create(self, P["drift_alan"] + Vector3(0, 1, 0), 2.5, "Yarış ve drift turuna katıl", "race_signup")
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
	var ia: = player.nearest_interactable()
	if ia == null:
		return
	match ia.action_id:
		"auction_join":
			auction.join()
		"npc":
			var n: NPC = ia.data
			if n.role == "polis":
				hud.show_dialog(n.npc_name, DialogueDB.line("polis_sorgu", n), [])
			else:
				social.open_menu(n)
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
		"street_shop":
			street_shops.enter(ia.data)
		"street_shop_door":
			street_shops.door(ia.data)
		"street_shop_exit":
			street_shops.leave(ia.data)
		"galeri":
			car_dealer.talk()
		"modifiye":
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
		"pd_kamera", "pd_gozlem", "pd_cephanelik", "pd_delil", "pd_k9":
			station.ops(ia.action_id)
		"pd_desk":
			station.desk()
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

func sleep_wait_hours() -> float:
	if not Game.flags.has("son_uyku"):
		return 0.0
	return maxf(0.0, 12.0 - (_abs_hour() - float(Game.flags["son_uyku"])))

func do_sleep() -> void :
	var t: = Game.day_time + 8.0
	if t >= 24.0:
		Game.day += 1
		t -= 24.0
	Game.day_time = t
	Game.flags["son_uyku"] = _abs_hour()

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
		hud.show_dialog("Yatak", "Daha uykun gelmedi. %d saat %02d dakika sonra uyuyabilirsin (12 saatte bir)." % [int(wait), int(fmod(wait, 1.0) * 60.0)], [
			["Sadece kaydet", func(): _save_only(world.points["home_interior"])], ["Vazgeç", Callable()]])
		return
	hud.show_dialog("Yatak", "8 saat uyuyup oyunu kaydetmek ister misin? (12 saatte bir uyuyabilirsin.)", [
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
	var ch: Array = []
	for id in Game.OUTFITS:
		var o: Dictionary = Game.OUTFITS[id]
		if o.get("brand", "") == "GNG":
			continue
		var owned: bool = Game.owned_outfits.has(id)
		var lbl: String = o["ad"] + ("  — sende var, giy" if owned else "  — %d ₺" % o["fiyat"])
		ch.append([lbl, func():
			if Game.buy_outfit(id):
				hud.show_notify(o["ad"] + " giyildi.")])
	ch.append(["Kapat", Callable()])
	hud.show_dialog("Tezgâhtar Nur", "Hoş geldiniz! Yeni sezon geldi. Kılık değiştirmek polisin seni tanımasını da zorlaştırır, söylemiş olayım.", ch)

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
	ch.append(["Galeri: araba satın al (Şahin Motors, açık artırma salonunun arkasında daha geniş seçenek var)", func(): _car_gallery()])
	if Game.owns_car:
		ch.append(["Arabanı boyat (150 ₺)", func(): _car_colors()])
	ch.append(["Aracını boyat (300 ₺) — aranmayı sıfırlar", func(): _paint()])
	if side.teslimat_available():
		ch.insert(0, ["Yan iş: Teslimat (araba götür, 250 ₺)", func(): side.start_teslimat()])
	ch.append(["Kapat", Callable()])
	hud.show_dialog("Usta Kemal", "Ne lazım? Motor, boya, lastik... Galeride de birkaç güzel parça var. Polis görmeden gelirsen boyayı da hallederiz.", ch)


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
		hud.nav_lbl.text = hud.minimap.guidance
		_update_waypoint_beam()
		hud.suspicion = 0.0
	if player.vehicle != null:
		var car: Car = player.vehicle
		hud.speed_lbl.text = "%d km/sa   %s" % [int(absf(car.speed) * 3.6), "G" if car.gear == 0 else "%d. vites" % car.gear]
		Sfx.set_engine(true, clampf(absf(car.speed) / car.vmax, 0.0, 1.0), car.last_throttle, car.rpm01, car.gear)
		Sfx.set_skid(clampf((car.slip - 2.5) / 6.0, 0.0, 1.0) + (0.6 if Input.is_action_pressed("brake") and absf(car.speed) > 9.0 else 0.0))
		Sfx.set_music(bool(Game.flags.get("tel_muzik", false)), -9.0)   # v0.24.5: yalnızca telefondan Mahalle FM açılırsa
	else:
		hud.speed_lbl.text = ""
		Sfx.set_engine(false)
		Sfx.set_music(Game.has_meta("trailer_music") or bool(Game.flags.get("tel_muzik", false)), -8.0)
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
	ns = clampf(ns, minf(0.6, base), base)
	if absf(ns - _dr_scale) > 0.001:
		_dr_scale = ns
		_dr_cool = 4.0
		vp.scaling_3d_scale = ns

		if int(Settings.get_v("upscale")) == 0:
			var mode: = Viewport.SCALING_3D_MODE_FSR if ns < 0.999 else Viewport.SCALING_3D_MODE_BILINEAR
			if vp.scaling_3d_mode != mode:
				vp.scaling_3d_mode = mode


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
	_wp_beam.visible = wp != Vector3.INF and player.global_position.x < 200.0 and not Game.has_meta("cutscene")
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
	for c in cars:
		if is_instance_valid(c):
			c.set_far(c.global_position.distance_to(ref) > near * 1.5)
	if sanayi != null:
		sanayi.update_lod(ref, near)



func _update_mouse_mode() -> void :
	var want_capture: bool = _started and not get_tree().paused and not menus.is_open() and not hud.dialog_open() and not relations.is_open() and not inventory_panel.is_open() and not (phone != null and phone.is_open()) and not (computer != null and computer.is_open()) and not (auction != null and auction.ui_open()) and not (car_mods != null and car_mods.input_open())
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
		if n.state in [NPC.S.DIALOG, NPC.S.FIGHT, NPC.S.DOWN, NPC.S.DEAD, NPC.S.HOME, NPC.S.CONFRONT]:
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
