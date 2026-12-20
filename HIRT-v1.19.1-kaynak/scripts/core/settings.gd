extends Node


signal applied

const PATH: = "user://ayarlar.cfg"
const RESOLUTIONS: = [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]
const FPS_LIMITS: = [30, 60, 120, 144, 165, 240, 0]
const QUALITY_NAMES: = ["Düşük", "Orta", "Yüksek", "Ultra"]

const PROFILE_NAMES: = ["Çok düşük", "Düşük", "Orta", "Yüksek", "Ultra"]
const NPC_DENSITY_NAMES: = ["Seyrek (%50)", "Orta (%75)", "Kalabalık (%100)"]
const NPC_DENSITY_PCT: = [50, 75, 100]
const FX_NAMES: = ["Düşük", "Orta", "Yüksek"]
const WINDOW_MODES: = ["Pencere", "Kenarsız Tam Ekran", "Özel Tam Ekran"]


const REBINDABLE: = {
	"move_forward": "İleri", "move_back": "Geri", "move_left": "Sol", "move_right": "Sağ", 
	"run": "Koş", "jump": "Zıpla", "brake": "Fren (araç)", "interact": "Etkileşim", 
	"vehicle": "Araca bin / in", "horn": "Korna", "camera_mode": "Kamera modu", "relations": "Mahalle paneli", 
	"crouch": "Eğil", "whistle": "Islık (ekip çağır)", "dismiss": "Ekibi dağıt", "inventory": "Envanter", 
	"slot1": "Kutucuk 1", "slot2": "Kutucuk 2", "slot3": "Kutucuk 3", "slot4": "Kutucuk 4", "slot5": "Kutucuk 5", "reload": "Şarjör doldur", "use_heal": "Hızlı iyileş", "weapon_next": "Silah değiştir", 
	"attack": "Vur (hafif)", "block": "Savun / hedefe kilitlen", "map": "Büyük harita", "phone": "Telefon", 
	"heavy_attack": "Ağır vuruş", "hook_attack": "Kroşe (sol/sağ)", "upper_attack": "Aparkat (sol/sağ)", "kick": "Tekme", "grab": "Yakala / etkileşim", "dodge": "Kaçın", "holster": "Silahı kılıfla", "weapon_wheel": "Silah çarkı", "shoulder_swap": "Omuz değiştir", 
}
const DEFAULT_KEYS: = {
	"move_forward": KEY_W, "move_back": KEY_S, "move_left": KEY_A, "move_right": KEY_D, 
	"run": KEY_SHIFT, "jump": KEY_SPACE, "brake": KEY_SPACE, "interact": KEY_E, 
	"vehicle": KEY_F, "horn": KEY_H, "pause": KEY_ESCAPE, "camera_mode": KEY_V, "relations": KEY_N, 
	"crouch": KEY_C, "whistle": KEY_Q, "dismiss": KEY_G, "inventory": KEY_I, 
	"slot1": KEY_1, "slot2": KEY_2, "slot3": KEY_3, "slot4": KEY_4, "slot5": KEY_5, "reload": KEY_R, "use_heal": KEY_B, "weapon_next": KEY_T, 
	"attack": "mouse:1", "block": "mouse:2", "map": KEY_M, "phone": KEY_P, 
	"heavy_attack": KEY_U, "hook_attack": KEY_J, "upper_attack": KEY_Y, "kick": KEY_F, "grab": KEY_E, "dodge": KEY_ALT, "holster": KEY_X, "weapon_wheel": KEY_TAB, "shoulder_swap": KEY_Z, 
}
const MOUSE_NAMES: = {1: "Sol tık", 2: "Sağ tık", 3: "Orta tık (tekerlek)", 4: "Tekerlek yukarı", 5: "Tekerlek aşağı", 8: "Fare yan tuşu 1", 9: "Fare yan tuşu 2"}

var data: Dictionary = {}

func defaults() -> Dictionary:
	return {
		"window_mode": 1, "resolution": 2, "vsync": true, "fps_limit": 1, "show_fps": false, 
		"quality": 1, "render_scale": 1.0, "fov": 70.0, "brightness": 1.0, "view_distance": 1, 
		"vol_master": 0.8, "vol_music": 0.5, "vol_sfx": 0.8, "vol_ambient": 0.6, "mute_unfocused": true, 
		"mouse_sens": 1.0, "invert_y": false, "invert_x": false, "mouse_smooth": 0.0, "vehicle_sens": 1.0, 
		"zoom_wheel": true, "confine_mouse": false, "dokunmatik": 0, "mobil_mod": 0, "mobil_test": false, "mobil_fps": 1, "pad_sens": 1.0, "keys": DEFAULT_KEYS.duplicate(), 
		"warm_ver": "", "show_minimap": true, "show_hints": true, "show_names": true, "day_length": 1, "pause_unfocused": true, 
		"cam_distance": 4.6, "camera_mode": 0, "subtitles": true, "subtitle_size": 1, "blood": 2, 
		"dyn_res": true, "intro_cine": true, "intro_defter": true, "profile": 2, "npc_density": 2, "fx_q": 2, "shadow_q": 1, "lod": 1, "aniso": 1, "dof": false, "ssr": false, "upscale": 1, "auto_quality_done": false, "language": "tr", 
	}

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	data = defaults()
	_load()
	_setup_input()

	apply()

func get_v(key: String) -> Variant:
	return data.get(key, defaults().get(key))

func set_v(key: String, value: Variant, apply_now: bool = true) -> void :
	data[key] = value
	if key == "quality":
		var q: = int(value)
		data["shadow_q"] = q
		data["lod"] = [0, 1, 1, 2][q]
		data["aniso"] = [0, 1, 2, 2][q]
		data["ssr"] = q >= 3
	if key == "profile":
		_apply_profile(int(value))
	if key == "dokunmatik":
		_apply_keys()
	if key == "language" and has_node("/root/I18n"):
		get_node("/root/I18n").set_lang(str(value))
	if apply_now:
		apply()


func _apply_profile(p: int) -> void :
	p = clampi(p, 0, PROFILE_NAMES.size() - 1)
	data["profile"] = p
	set_v("quality", maxi(0, p - 1), false)
	data["npc_density"] = [0, 1, 2, 2, 2][p]
	data["fx_q"] = [0, 1, 2, 2, 2][p]
	data["view_distance"] = [0, 0, 1, 1, 2][p]
	if p == 0:

		data["shadow_q"] = 0
		data["lod"] = 0
		data["render_scale"] = 0.75
	elif float(data.get("render_scale", 1.0)) < 0.999 and p >= 2:
		data["render_scale"] = 1.0

func reset_to_defaults() -> void :
	data = defaults()
	_apply_keys()
	apply()
	save()

func _load() -> void :
	var cf: = ConfigFile.new()
	if cf.load(PATH) != OK:

		if OS.has_feature("mobile") or OS.has_feature("mobil"):
			_apply_profile(0)
			data["render_scale"] = 0.65
			data["auto_quality_done"] = true
			data["fps_limit"] = 1
			data["mobil_fps"] = 1
		return
	for k in data.keys():
		if cf.has_section_key("ayarlar", k):
			data[k] = cf.get_value("ayarlar", k)

	if not cf.has_section_key("ayarlar", "profile"):
		data["profile"] = clampi(int(data.get("quality", 1)) + 1, 0, 4)

	var keys: Dictionary = data["keys"]
	if not keys.has("heavy_attack"):

		for a in ["whistle", "relations", "use_heal"]:
			keys[a] = DEFAULT_KEYS[a]

	if keys.get("heavy_attack") == KEY_Q:
		keys["heavy_attack"] = KEY_U
		keys["whistle"] = KEY_Q
	for a in DEFAULT_KEYS:
		if not keys.has(a):
			keys[a] = DEFAULT_KEYS[a]

func save() -> void :
	var cf: = ConfigFile.new()
	for k in data:
		cf.set_value("ayarlar", k, data[k])
	cf.save(PATH)
	_write_window_override()



func _write_window_override() -> void :
	if not OS.has_feature("template"):
		return
	var mode: int = int(get_v("window_mode"))
	var gd_mode: int = [0, 3, 4][clampi(mode, 0, 2)]
	var path: = OS.get_executable_path().get_base_dir().path_join("override.cfg")
	var cf: = ConfigFile.new()
	cf.load(path)
	if cf.get_value("display", "window/size/mode", -1) == gd_mode:
		return
	cf.set_value("display", "window/size/mode", gd_mode)
	if mode == 0:
		var res: Vector2i = RESOLUTIONS[clampi(int(get_v("resolution")), 0, RESOLUTIONS.size() - 1)]
		cf.set_value("display", "window/size/window_width_override", res.x)
		cf.set_value("display", "window/size/window_height_override", res.y)
	cf.save(path)


func _setup_input() -> void :
	for a in DEFAULT_KEYS:
		if not InputMap.has_action(a):
			InputMap.add_action(a, 0.25)
	_apply_keys()

	_pad_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_pad_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_pad_axis("move_forward", JOY_AXIS_LEFT_Y, -1.0)
	_pad_axis("move_back", JOY_AXIS_LEFT_Y, 1.0)
	_pad_btn("jump", JOY_BUTTON_A)
	_pad_btn("brake", JOY_BUTTON_A)
	_pad_btn("run", JOY_BUTTON_LEFT_STICK)
	_pad_btn("run", JOY_BUTTON_B)
	_pad_btn("interact", JOY_BUTTON_X)
	_pad_btn("vehicle", JOY_BUTTON_Y)
	_pad_btn("pause", JOY_BUTTON_START)
	_pad_btn("horn", JOY_BUTTON_RIGHT_STICK)

	_pad_btn("attack", JOY_BUTTON_RIGHT_SHOULDER)
	_pad_btn("block", JOY_BUTTON_LEFT_SHOULDER)
	_pad_btn("camera_mode", JOY_BUTTON_BACK)
	_pad_btn("crouch", JOY_BUTTON_DPAD_DOWN)
	_pad_btn("weapon_wheel", JOY_BUTTON_DPAD_UP)
	_pad_btn("kick", JOY_BUTTON_Y)
	_pad_btn("grab", JOY_BUTTON_X)
	_pad_axis("heavy_attack", JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_pad_axis("dodge", JOY_AXIS_TRIGGER_LEFT, 1.0)
	_pad_btn("inventory", JOY_BUTTON_DPAD_RIGHT)
	_pad_btn("phone", JOY_BUTTON_DPAD_LEFT)

func _pad_axis(action: String, axis: int, val: float) -> void :
	var e: = InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = val
	InputMap.action_add_event(action, e)

func _pad_btn(action: String, btn: int) -> void :
	var e: = InputEventJoypadButton.new()
	e.button_index = btn
	InputMap.action_add_event(action, e)

func _apply_keys() -> void :
	var keys: Dictionary = data["keys"]
	for a in keys:
		if not InputMap.has_action(a):
			InputMap.add_action(a, 0.25)
		for ev in InputMap.action_get_events(a):
			if ev is InputEventKey or ev is InputEventMouseButton:
				InputMap.action_erase_event(a, ev)
		var code = keys[a]
		if code is String and str(code).begins_with("mouse:"):
			if dokunmatik_aktif():
				continue
			var mb: = InputEventMouseButton.new()
			mb.button_index = int(str(code).substr(6))
			InputMap.action_add_event(a, mb)
		else:
			var k: = InputEventKey.new()
			k.physical_keycode = int(code)
			InputMap.action_add_event(a, k)

	for pair in [["move_forward", KEY_UP], ["move_back", KEY_DOWN], ["move_left", KEY_LEFT], ["move_right", KEY_RIGHT]]:
		var k2: = InputEventKey.new()
		k2.physical_keycode = pair[1]
		InputMap.action_add_event(pair[0], k2)



func mobil_aktif() -> bool:
	var v: = int(data.get("mobil_mod", 0))
	if v == 1 or bool(data.get("mobil_test", false)):
		return true
	if v == 2:
		return false
	return OS.has_feature("mobile") or OS.has_feature("mobil")


func mobil60() -> bool:
	return mobil_aktif() and int(data.get("mobil_fps", 1)) == 1


func npc_yuzde() -> int:
	var p: int = NPC_DENSITY_PCT[clampi(int(get_v("npc_density")), 0, 2)]
	if mobil60():
		return mini(p, 18)
	return mini(p, 30) if mobil_aktif() else p


func dokunmatik_aktif() -> bool:
	var v: = int(data.get("dokunmatik", 0))
	if v == 1:
		return true
	if v == 2:
		return false
	return OS.has_feature("mobile") or OS.has_feature("mobil")

func rebind(action: String, code: Variant) -> void :

	var keys: Dictionary = data["keys"]
	for a in keys:
		if a != action and str(keys[a]) == str(code) and not (a == "brake" and action == "jump") and not (a == "jump" and action == "brake"):
			keys[a] = keys.get(action, DEFAULT_KEYS.get(action, 0))
	keys[action] = code
	_apply_keys()
	save()

func key_name(action: String) -> String:
	var code = data["keys"].get(action, 0)
	if code is String and str(code).begins_with("mouse:"):
		return MOUSE_NAMES.get(int(str(code).substr(6)), "Fare %s" % str(code).substr(6))
	var kc: int = int(code)
	if kc == 0:
		return "—"
	return OS.get_keycode_string(kc)


var _applied: Dictionary = {}
var applied_upscale: = 0

func _changed(key: String, v: Variant) -> bool:
	if _applied.has(key) and _applied[key] == v:
		return false
	_applied[key] = v
	return true




func apply() -> void :
	if DisplayServer.get_name() != "headless":
		var mode: int = int(get_v("window_mode"))
		var res_i: int = clampi(int(get_v("resolution")), 0, RESOLUTIONS.size() - 1)
		if _changed("window_mode", mode) or (mode == 0 and _changed("resolution", res_i)):
			_applied["resolution"] = res_i
			match mode:
				0:
					if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
						DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
					DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
					var res: Vector2i = RESOLUTIONS[res_i]
					var screen: = DisplayServer.screen_get_usable_rect()
					res = Vector2i(mini(res.x, screen.size.x), mini(res.y, screen.size.y))
					if DisplayServer.window_get_size() != res:
						DisplayServer.window_set_size(res)
						DisplayServer.window_set_position(screen.position + (screen.size - res) / 2)
				1:
					if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN:
						DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
				2:
					if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
						DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		var vs: bool = get_v("vsync")
		if _changed("vsync", vs):
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vs else DisplayServer.VSYNC_DISABLED)
	var fps: int = FPS_LIMITS[clampi(int(get_v("fps_limit")), 0, FPS_LIMITS.size() - 1)]



	if get_v("vsync") and fps > 0 and DisplayServer.get_name() != "headless":
		var hz: = roundi(DisplayServer.screen_get_refresh_rate())
		if hz > 0 and (fps >= hz - 1 or hz % fps != 0):
			fps = 0
	if _changed("fps", fps):
		Engine.max_fps = fps
	var an: int = clampi(int(get_v("aniso")), 0, 2)
	if _changed("aniso", an):
		get_viewport().anisotropic_filtering_level = [Viewport.ANISOTROPY_2X, Viewport.ANISOTROPY_4X, Viewport.ANISOTROPY_16X][an]
	var lodv: int = clampi(int(get_v("lod")), 0, 2)
	if _changed("lod", lodv):
		get_viewport().mesh_lod_threshold = [4.0, 1.0, 0.0][lodv]
	var rs: float = float(get_v("render_scale"))
	if _changed("render_scale", rs):
		get_viewport().scaling_3d_scale = rs

	var up: int = clampi(int(get_v("upscale")), 0, 2)
	if RenderingServer.get_current_rendering_method() != "forward_plus":
		up = 0

	if up == 1 and rs >= 0.999:
		up = 0
	if _changed("upscale", up):
		get_viewport().scaling_3d_mode = [Viewport.SCALING_3D_MODE_BILINEAR, Viewport.SCALING_3D_MODE_FSR, Viewport.SCALING_3D_MODE_FSR2][up]
		if up == 2:
			get_viewport().msaa_3d = Viewport.MSAA_DISABLED
			get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		applied_upscale = up
	_apply_audio()
	applied.emit()

func _apply_audio() -> void :
	for pair in [["Master", "vol_master"], ["Music", "vol_music"], ["SFX", "vol_sfx"], ["Ambient", "vol_ambient"]]:
		var idx: = AudioServer.get_bus_index(pair[0])
		if idx >= 0:
			var v: float = float(get_v(pair[1]))
			AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.0001)))
			AudioServer.set_bus_mute(idx, v <= 0.001)

func toggle_fullscreen() -> void :
	set_v("window_mode", 0 if int(get_v("window_mode")) != 0 else 1)
	save()

func day_length_sec() -> float:
	return [720.0, 1440.0, 2880.0][clampi(int(get_v("day_length")), 0, 2)]

func _notification(what: int) -> void :
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if get_v("mute_unfocused"):
			AudioServer.set_bus_mute(0, true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		AudioServer.set_bus_mute(0, float(get_v("vol_master")) <= 0.001)
