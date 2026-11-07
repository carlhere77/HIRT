class_name SanayiSystem
extends Node












var main: Node
var shops: Array = []
var jobs: SanayiJobs
var _t: = 0.0
const CIRAK_NAMES: = {"lastikci": "Çırak Emre", "yagci": "Çırak Burak", "kaportaci": "Çırak Oğuz", "boyaci": "Çırak Sinan", "tamirci": "Çırak Kerem", "elektrikci": "Çırak Yusuf"}
const CIRAK_LINES: = ["Usta, çay getireyim mi?", "Şu anahtarı uzat... Tamam usta!", "Akşama maç var, yetiştiririz değil mi?", 
	"Usta bağırmasın diye her yeri süpürdüm.", "Bir gün kendi dükkânımı açacağım."]
const TIPS: = {
	"lastikci": ["Bijonu çapraz sök, çapraz tak.", "Balansı atlama, direksiyon titrer.", "Makineye düz otur, lastik kayar."], 
	"yagci": ["Tavayı tam altına koy, yere damlamasın.", "Tapayı yavaş aç, yağ sıcaktır.", "Fıçıya dökerken sıçratma."], 
	"kaportaci": ["Çekici bilekten salla.", "Zımparayı hep aynı yöne çek.", "Kaynakta gözünü koru!"], 
	"boyaci": ["Tabancayı yirmi santim uzak tut.", "Üst üste aynı yere sıkma, akar.", "Kat kat, sabırla."], 
	"tamirci": ["Bujiyi çok sıkma, diş yalar.", "Önce aküyü kontrol et.", "Çalıştırınca dinle: tık tık var mı?"], 
	"elektrikci": ["Önce eksi kutbu sök, sonra artıyı.", "Kabloyu soymadan bağlama.", "Sigortaya bak, çoğu zaman o yanmıştır."], 
}
const NAMES: = {"lastikci": "Lastikçi Rahmi", "yagci": "Yağcı Cevdet", "kaportaci": "Kaportacı Sabri", "boyaci": "Boyacı Nurettin", "tamirci": "Motor Ustası Halil", "elektrikci": "Elektrikçi Şükrü"}
const LINES: = {
	"lastikci": ["Bu lastik bitmiş abi, diş kalmamış.", "Balansı bozuk, direksiyon titrer.", "Kışın gelmeden lastikleri değiştir.", "Bijon sıkıştı, yağlayalım."], 
	"yagci": ["Yağ simsiyah olmuş, kaç kilometre gitmiş bu?", "Filtreyi de değiştirelim.", "Atık yağı fıçıya, döküntü yapma.", "10W-40 koyuyorum, motor sever."], 
	"kaportaci": ["Çamurluk göçmüş, düzeltiriz.", "Macun çekip zımparalayacağız.", "Kapı aralığı tutmuyor, ayar lazım.", "Kim çarptıysa sert çarpmış."], 
	"boyaci": ["Astar kurusun, sonra son kat.", "Bu renk bulunmaz, karıştırdım.", "Kabine toz girmesin, kapıyı kapat!", "Cila atınca ayna gibi olur."], 
	"tamirci": ["Kayış ötüyor, değişecek.", "Bujiler kurum bağlamış.", "Çalıştır bakalım... Dur dur!", "Enjektörü temizledik, şimdi dinle."], 
	"elektrikci": ["Akü bitmiş, şarj tutmuyor.", "Şarj dinamosu ötüyor, kömürü bitmiş.", "Far ampulü yanmış, ikisini birden değiştir.", "Kısa devre var, kabloyu takip edelim."], 
}
const PAINTS: = [Color(0.75, 0.1, 0.1), Color(0.1, 0.25, 0.65), Color(0.1, 0.45, 0.2), Color(0.95, 0.95, 0.95), Color(0.08, 0.08, 0.09), Color(0.95, 0.65, 0.1), Color(0.55, 0.12, 0.45), Color(0.6, 0.62, 0.65)]
const PAINT_NAMES: = ["Kırmızı", "Lacivert", "Yeşil", "Beyaz", "Siyah", "Turuncu", "Mor", "Gümüş"]
const SERVICES: = {
	"lastikci": ["car_tire", "Lastikleri yenile", 180, "Yol tutuşu %15 artar, virajda daha az kayar."], 
	"yagci": ["car_oil", "Yağ ve filtre değişimi", 90, "Motor rahatlar: hızlanma %10 artar."], 
	"kaportaci": ["car_cila", "Kaporta düzeltme ve cila", 120, "Boya ayna gibi parlar."], 
	"tamirci": ["car_tune", "Motor ayarı", 250, "Azami hız %8 artar."], 
	"elektrikci": ["car_xenon", "Xenon far ve yeni akü", 160, "Farlar daha uzağı aydınlatır, araba ilk seferde çalışır."], 
}

static func base_kind(k: String) -> String:
	return "tamirci" if k == "elektrikci" else k

func setup(m: Node) -> void :
	main = m
	var r: = RandomNumberGenerator.new()
	r.seed = 1212
	for info in main.world.points.get("sanayi_sitesi", []):
		var sh: = {"info": info}
		var mid: String = ["tofik", "anka", "kartal", "bavyera", "atlas", "volk_gti", "rongo_x90", "mrc_c63", "auda_rs6"][shops.size() % 9]
		var col: Color = PAINTS[r.randi() % PAINTS.size()]
		if info["kind"] == "boyaci":
			col = Color(0.62, 0.63, 0.62)
		var car: = _make_car(mid, col, info["car"], info["kind"], r)
		sh.merge(car)
		sh["target_col"] = PAINTS[r.randi() % PAINTS.size()]
		sh["cycle"] = 0
		sh["customers"] = []
		sh["transit"] = false
		sh["state"] = "open" if open_now() else "closed"
		_make_props(sh)
		_make_shutter(sh)
		var u: = SanayiUsta.new()
		var k: String = info["kind"]
		u.setup(NAMES[k], k, _look(k, r))
		u.player = main.player
		u.work_lines = LINES[k]
		main.add_child(u)
		u.global_position = info["bench"] + Vector3(0, 0, -0.6)
		u.planner = func(): return _plan_ai(sh)
		var cp: Vector3 = info["car"]
		u.avoid_rect = Rect2(cp.x - float(car["W"]) * 0.5, cp.z - float(car["L"]) * 0.5, float(car["W"]), float(car["L"]))
		u.interact = Interactable.create(u, Vector3(0, 1, 0), 1.4, u.usta_name + " ile konuş", "usta", u)
		u.tips = TIPS.get(k, [])
		sh["usta"] = u

		var c: = SanayiUsta.new()
		var cl: = _look(k, r)
		cl["age"] = "genc"
		cl["hair"] = ["short", "cap"][r.randi() % 2]
		cl["beard"] = false
		cl["build"] = 0.95
		cl["top"] = (cl["top"] as Color).lightened(0.15)
		c.setup(CIRAK_NAMES[k], k, cl)
		c.player = main.player
		c.work_lines = CIRAK_LINES
		main.add_child(c)
		c.global_position = Vector3(info["x0"] + 1.0, 0, info["zf"] + 1.0)
		c.planner = func(): return _plan_cirak_ai(sh)
		c.avoid_rect = u.avoid_rect
		c.interact = Interactable.create(c, Vector3(0, 1, 0), 1.2, c.usta_name + " ile konuş", "usta", c)
		c.set_meta("cirak", true)
		sh["cirak"] = c
		sh["ccycle"] = 0
		shops.append(sh)
	jobs = SanayiJobs.new()
	jobs.sys = self
	jobs.main = main
	add_child(jobs)

func _look(k: String, r: RandomNumberGenerator) -> Dictionary:
	var tops: = {"lastikci": Color(0.95, 0.5, 0.1), "yagci": Color(0.15, 0.4, 0.2), "kaportaci": Color(0.15, 0.25, 0.55), "boyaci": Color(0.85, 0.85, 0.82), "tamirci": Color(0.12, 0.15, 0.3), "elektrikci": Color(0.85, 0.65, 0.1)}
	return {"gender": "m", "age": ["genc", "orta", "orta", "yasli"][r.randi() % 4], "style": "uniform", "top": tops[k], "bottom": tops[k].darkened(0.2), 
		"hair": ["short", "bald", "cap"][r.randi() % 3], "beard": r.randf() < 0.5, "stubble": true, "hair_col": Color(0.12, 0.1, 0.08), 
		"skin": [Color(0.84, 0.64, 0.48), Color(0.74, 0.55, 0.4)][r.randi() % 2], "build": r.randf_range(1.0, 1.3), "shoes": "boot", "accent": Color(0.9, 0.9, 0.2)}


func _make_car(mid: String, col: Color, pos: Vector3, kind: String = "", r: RandomNumberGenerator = null) -> Dictionary:
	var d: = CarModels.def(mid)
	var root: = Node3D.new()
	main.add_child(root)
	root.global_position = pos
	root.rotation.y = PI
	var body: = MeshInstance3D.new()
	body.mesh = CarModels.body_mesh(mid)
	var paint: = CarModels.paint_mat(col).duplicate() as StandardMaterial3D
	body.set_surface_override_material(0, paint)
	body.set_surface_override_material(6, CarModels.head_mat())
	body.set_surface_override_material(7, CarModels.tail_mat())
	body.visibility_range_end = 160.0
	root.add_child(body)
	var wr: float = d["wr"]
	var W: float = d["W"]
	var L: float = d["L"]
	var wx: = W * 0.5 - 0.15
	var zf: = - L * 0.5 + float(d["foh"])
	var zr: = zf + float(d["wb"])
	var wm: = CarModels.wheel_mesh(mid)
	var wheels: Array = []
	for p in [Vector3( - wx, wr, zf), Vector3(wx, wr, zf), Vector3( - wx, wr, zr), Vector3(wx, wr, zr)]:
		var pv: = Node3D.new()
		pv.position = p
		root.add_child(pv)
		var w: = MeshInstance3D.new()
		w.mesh = wm
		w.rotation.y = PI if p.x < 0 else 0.0
		w.visibility_range_end = 70.0
		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pv.add_child(w)
		pv.set_meta("home", p)
		wheels.append(pv)

	var hood: = MeshInstance3D.new()
	var hb: = BoxMesh.new()
	hb.size = Vector3(W * 0.82, 0.04, L * 0.26)
	hood.mesh = hb
	hood.material_override = paint
	hood.position = Vector3(0, float(d["belt"][1][1]) + 0.45, - L * 0.5 + L * 0.2)
	hood.rotation.x = -0.9
	hood.visible = false
	root.add_child(hood)
	CarModels.add_plate_labels(body, mid, CarModels.random_plate(r))
	CarModels.add_decor(body, mid, r)
	if kind == "yagci":
		_add_lift_arms(root, W)
	return {"car": root, "wheels": wheels, "paint": paint, "hood": hood, "L": L, "W": W, "wr": wr}

func _particles(color: Color, amount: int, size: float, vel: float, grav: float, life: float, spread: float = 15.0) -> CPUParticles3D:
	var p: = CPUParticles3D.new()
	p.emitting = false
	p.amount = amount
	p.lifetime = life
	p.direction = Vector3(0, -1, 0)
	p.spread = spread
	p.initial_velocity_min = vel * 0.7
	p.initial_velocity_max = vel
	p.gravity = Vector3(0, - grav, 0)
	p.scale_amount_min = size * 0.6
	p.scale_amount_max = size
	var qm: = QuadMesh.new()
	qm.size = Vector2(0.06, 0.06)
	var m: = StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if color.a < 1.0 else BaseMaterial3D.TRANSPARENCY_DISABLED
	qm.material = m
	p.mesh = qm
	main.add_child(p)
	return p

func _prop_box(size: Vector3, col: Color, metal: float = 0.3) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var b: = BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = Tex.color_mat(col, 0.5, metal)
	main.add_child(mi)
	return mi

func _prop_tire() -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 0.34
	cm.bottom_radius = 0.34
	cm.height = 0.22
	cm.radial_segments = 14
	mi.mesh = cm
	mi.material_override = Tex.color_mat(Color(0.07, 0.07, 0.075), 0.9)
	main.add_child(mi)
	return mi

func _make_props(sh: Dictionary) -> void :
	var info: Dictionary = sh["info"]

	sh["tea"] = _prop_box(Vector3(0.07, 0.1, 0.07), Color(0.6, 0.15, 0.05), 0.1)
	sh["tea"].global_position = info["tea"] + Vector3(0, 0.55, 0.6)
	sh["tea_home"] = sh["tea"].global_position
	sh["box"] = _prop_box(Vector3(0.45, 0.3, 0.35), Color(0.62, 0.45, 0.25), 0.0)
	sh["box"].global_position = info["cabinet"] + Vector3(0, 0.15, 0.9)
	sh["box_home"] = sh["box"].global_position
	match base_kind(info["kind"]):
		"lastikci":
			(sh["car"] as Node3D).position.y = 0.1
			sh["spare"] = _prop_tire()
			sh["spare"].global_position = info["stack"] + Vector3(0, 0.11, 0)
			sh["spare_home"] = sh["spare"].global_position
		"yagci":
			sh["pan"] = _prop_box(Vector3(0.6, 0.08, 0.45), Color(0.08, 0.08, 0.08), 0.6)
			sh["pan"].global_position = info["car"] + Vector3(0.9, 0.04, -1.0)
			sh["bottle"] = _prop_box(Vector3(0.12, 0.26, 0.08), Color(0.95, 0.75, 0.1), 0.1)
			sh["bottle"].global_position = info["shelf"] + Vector3(0, 1.0, 0)
			sh["bottle"].set_meta("as_tool", "yag_bidonu")
			sh["oil"] = _particles(Color(0.12, 0.08, 0.02), 40, 1.0, 1.0, 9.8, 0.35, 4.0)
		"kaportaci":
			sh["sparks"] = _particles(Color(1.0, 0.78, 0.35), 48, 0.22, 3.8, 7.0, 0.35, 70.0)
			sh["panel"] = _prop_box(Vector3(0.06, 0.9, 1.0), Color(0.55, 0.2, 0.15), 0.4)
			sh["panel"].global_position = info["panels"] + Vector3(-0.6, 0.6, 0)
			sh["panel_home"] = sh["panel"].global_position
		"boyaci":
			sh["gun"] = _prop_box(Vector3(0.08, 0.18, 0.22), Color(0.5, 0.52, 0.55), 0.7)
			sh["gun"].global_position = info["shelf"] + Vector3(0, 1.0, 0)
			sh["gun"].set_meta("as_tool", "boya_tab")
			var tc: Color = sh["target_col"]
			sh["mist"] = _particles(Color(tc.r, tc.g, tc.b, 0.35), 60, 2.2, 1.6, -0.2, 0.9, 25.0)
			(sh["mist"] as CPUParticles3D).direction = Vector3(0, 0, 1)
		"tamirci":
			sh["hood"].visible = true
			sh["battery"] = _prop_box(Vector3(0.3, 0.22, 0.18), Color(0.1, 0.1, 0.11), 0.2)
			sh["battery"].global_position = Vector3(info["x1"] - 0.4, 0.47, info["zf"] + 1.0)
			sh["battery_home"] = sh["battery"].global_position
			sh["smoke"] = _particles(Color(0.55, 0.55, 0.58, 0.45), 24, 3.0, 0.8, -0.6, 1.6, 30.0)
			(sh["smoke"] as CPUParticles3D).direction = Vector3(0, 0.4, -1)

func _wpos(sh: Dictionary, i: int) -> Vector3:
	return (sh["wheels"][i] as Node3D).global_position


func _beside(sh: Dictionary, p: Vector3, d: float = 0.75) -> Vector3:
	var c: Vector3 = sh["info"]["car"]
	var out: = Vector3(signf(p.x - c.x), 0, 0)
	return Vector3(p.x, 0, p.z) + out * d


func _plan(sh: Dictionary) -> Array:
	sh["cycle"] = int(sh["cycle"]) + 1
	var cy: int = sh["cycle"]
	match sh["info"]["kind"]:
		"lastikci": return [_plan_tire, _plan_pressure, _plan_tire, _plan_new_tire][cy % 4].call(sh)
		"yagci": return [_plan_oil, _plan_filter, _plan_oil, _plan_coolant][cy % 4].call(sh)
		"kaportaci": return [_plan_body, _plan_weld, _plan_body, _plan_panel][cy % 4].call(sh)
		"boyaci": return _plan_paint(sh) if cy <= 1 else [_plan_paint, _plan_mix, _plan_polish][cy % 3].call(sh)
		"tamirci": return [_plan_engine, _plan_battery, _plan_engine, _plan_hoist][cy % 4].call(sh)
		"elektrikci": return [_plan_battery, _plan_engine, _plan_battery][cy % 3].call(sh)
	return []

func _rest(sh: Dictionary, t: float = 2.5) -> Array:
	var info: Dictionary = sh["info"]
	return [{"go": info["bench"]}, {"do": "cook", "t": t, "look": info["bench"] + Vector3(0, 0, 1)}]


func _plan_pressure(sh: Dictionary) -> Array:
	var steps: Array = []
	var lines: = ["Basınç 32, tamam.", "Bu biraz inik, hava basayım.", "Sibop kapağı kayıp, takalım.", "Diş derinliği yeterli."]
	for k in 4:
		var wi: int = [0, 1, 3, 2][k]
		var wp: = _wpos(sh, wi)
		steps.append({"go": _beside(sh, wp, 0.75)})
		steps.append({"do": "cook", "t": 1.6, "crouch": true, "look": wp, "act": "jab", "every": 0.8, "snd": "whoosh", "vol": -16.0, "say": lines[k]})
	return steps + _rest(sh, 2.0)

func _plan_new_tire(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var u: SanayiUsta = sh["usta"]
	var spare: Node3D = sh["spare"]
	var home: Vector3 = sh["spare_home"]
	return [
		{"go": info["stack"]}, {"do": "cook", "t": 0.7, "crouch": true, "say": "Yeni lastikleri dizelim.", "end": func():
			u.carrying = spare
			u.carry_off = Vector3(0, -0.2, 0)}, 
		{"go": info["machine"]}, {"face": info["machine_top"]}, 
		{"do": "cook", "t": 2.4, "look": info["machine_top"], "act": "jab", "every": 0.8, "snd": "whoosh", "vol": -14.0, "start": func():
			u.carrying = null
			spare.global_position = info["machine_top"] + Vector3(0, 0.12, 0), 
			"tick": func(dt, _k): spare.rotate_y(dt * 8.0), "say": "Jantı takıp şişiriyorum."}, 
		{"do": "cook", "t": 0.5, "end": func():
			u.carrying = spare}, 
		{"go": info["stack"]}, {"do": "cook", "t": 0.6, "crouch": true, "end": func():
			u.carrying = null
			spare.global_rotation = Vector3.ZERO
			spare.global_position = home}, 
	] + _rest(sh)

func _plan_filter(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var u: SanayiUsta = sh["usta"]
	var c: Vector3 = info["car"]
	var bottle: Node3D = sh["bottle"]
	var front: = c + Vector3(0, 0, float(sh["L"]) * 0.5 + 0.55)
	return [
		{"go": info["filter"]}, {"do": "cook", "t": 0.8, "say": "Yağ filtresini alayım.", "end": func():
			u.carrying = bottle
			u.carry_off = Vector3(0, 0, 0)}, 
		{"go": front}, {"face": c}, 
		{"do": "cook", "t": 3.4, "look": c + Vector3(0, 0.5, 0), "act": "hook", "every": 0.6, "snd": "reload", "vol": -11.0, 
			"start": func(): sh["hood"].visible = true, "say": "Eski filtreyi söküp yenisini takıyorum."}, 
		{"do": "cook", "t": 0.5, "end": func():
			sh["hood"].visible = false
			u.carrying = null
			bottle.global_position = info["shelf"] + Vector3(0, 1.0, 0)}, 
	] + _rest(sh)

func _plan_coolant(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var c: Vector3 = info["car"]
	var oil: CPUParticles3D = sh["oil"]
	var front: = c + Vector3(0, 0, float(sh["L"]) * 0.5 + 0.55)
	return [
		{"go": front}, {"face": c}, 
		{"do": "cook", "t": 3.0, "look": c + Vector3(0, 0.6, 0), "say": "Antifrizi kontrol ediyorum.", "start": func():
			sh["hood"].visible = true
			(oil.mesh.material as StandardMaterial3D).albedo_color = Color(0.1, 0.8, 0.3)
			oil.global_position = front + Vector3(0, 1.0, -0.5)
			oil.emitting = true, "end": func():
			oil.emitting = false
			(oil.mesh.material as StandardMaterial3D).albedo_color = Color(0.12, 0.08, 0.02)
			sh["hood"].visible = false}, 
		{"go": c + Vector3(-1.6, 0, 1.0)}, {"do": "point", "t": 1.8, "look": c, "say": "Silecek suyunu da doldurdum."}, 
	] + _rest(sh)

func _plan_weld(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var sparks: CPUParticles3D = sh["sparks"]
	var hs: Vector3 = info["hood_stand"]
	var top: = hs + Vector3(0.85, 0.95, 0)
	return [
		{"go": info["welder"]}, {"do": "cook", "t": 0.8, "say": "Kaynak makinesini açıyorum, bakmayın!"}, 
		{"go": hs}, {"face": top}, 
		{"do": "aim", "t": 4.0, "look": top, "act": "jab", "every": 0.35, "snd": "skid", "vol": -18.0, "start": func():
			sparks.global_position = top + Vector3(0, 0.1, 0)
			sparks.direction = Vector3(0, 1, 0)
			sparks.emitting = true, "end": func(): sparks.emitting = false}, 
		{"go": info["anvil"]}, {"face": info["anvil"] + Vector3(0, 0, 1)}, 
		{"do": "guard", "t": 2.4, "look": info["anvil"] + Vector3(0, 0.7, 0.6), "act": "swing", "every": 0.5, "snd": "impact", "vol": -8.0, "say": "Örste düzeltiyorum."}, 
	] + _rest(sh)

func _plan_panel(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var u: SanayiUsta = sh["usta"]
	var panel: Node3D = sh["panel"]
	var home: Vector3 = sh["panel_home"]
	var c: Vector3 = info["car"]
	var W: float = sh["W"]
	var spot: = c + Vector3( - (W * 0.5 + 0.6), 0, -0.3)
	return [
		{"go": info["panels"]}, {"do": "cook", "t": 0.7, "say": "Yeni kapıyı takalım.", "end": func():
			u.carrying = panel
			u.carry_off = Vector3(0, -0.4, 0)}, 
		{"go": spot}, {"face": c}, 
		{"do": "cook", "t": 3.0, "look": c, "act": "hook", "every": 0.6, "snd": "reload", "vol": -10.0, "start": func():
			u.carrying = null
			panel.global_position = c + Vector3( - W * 0.5 - 0.04, 0.75, -0.3), "say": "Menteşeleri ayarlıyorum."}, 
		{"do": "point", "t": 1.5, "look": c, "say": "Kapı aralığı şimdi tuttu."}, 
		{"do": "cook", "t": 0.5, "end": func(): u.carrying = panel}, 
		{"go": info["panels"]}, {"do": "cook", "t": 0.5, "end": func():
			u.carrying = null
			panel.global_position = home}, 
	] + _rest(sh)

func _plan_mix(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var mist: CPUParticles3D = sh["mist"]
	return [
		{"go": info["shelf"]}, {"do": "cook", "t": 1.2, "say": "Renk kartelasına bakıyorum."}, 
		{"go": info["mix"]}, {"face": info["mix"] + Vector3(0, 0, -1)}, 
		{"do": "cook", "t": 4.0, "look": info["mix"] + Vector3(0, 0.8, -0.6), "act": "hook", "every": 0.7, "snd": "whoosh", "vol": -18.0, "say": "Biraz kırmızı, bir damla siyah... Tamam."}, 
		{"do": "aim", "t": 1.6, "look": info["mix"] + Vector3(1, 1.0, 0), "start": func():
			mist.global_position = info["mix"] + Vector3(0.6, 1.0, -0.4)
			mist.direction = Vector3(1, 0, 0)
			mist.emitting = true, "end": func(): mist.emitting = false, "say": "Kartona deneme sıkıyorum."}, 
	] + _rest(sh)

func _plan_polish(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var c: Vector3 = info["car"]
	var W: float = sh["W"]
	var L: float = sh["L"]
	var paint: StandardMaterial3D = sh["paint"]
	var steps: Array = []
	for p in [Vector3(-1, 0, -0.3), Vector3(-1, 0, 0.3), Vector3(1, 0, 0.3), Vector3(1, 0, -0.3)]:
		var spot: = c + Vector3(p.x * (W * 0.5 + 0.6), 0, p.z * L)
		steps.append({"go": spot})
		steps.append({"do": "cook", "t": 2.2, "look": c + Vector3(p.x * W * 0.5, 0.8, p.z * L), "act": "jab", "every": 0.3, "snd": "whoosh", "vol": -20.0, 
			"tick": func(_dt, k): paint.metallic_specular = lerpf(0.5, 0.9, k), "say": "Pasta-cila, ayna gibi olacak."})
	return steps + _rest(sh, 3.0)

func _plan_battery(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var u: SanayiUsta = sh["usta"]
	var bat: Node3D = sh["battery"]
	var home: Vector3 = sh["battery_home"]
	var c: Vector3 = info["car"]
	var L: float = sh["L"]
	var front: = c + Vector3(0, 0, L * 0.5 + 0.55)
	var pick: = Vector3(home.x - 0.6, 0, home.z)
	return [
		{"go": pick}, {"do": "cook", "t": 1.0, "crouch": true, "say": "Akü şarj olmuş, takalım.", "end": func():
			u.carrying = bat
			u.carry_off = Vector3(0, -0.3, 0)}, 
		{"go": front}, {"face": c}, 
		{"do": "cook", "t": 2.8, "look": c + Vector3(0, 0.6, 0), "act": "hook", "every": 0.6, "snd": "reload", "vol": -10.0, "start": func():
			u.carrying = null
			bat.global_position = c + Vector3(0.3, 0.85, L * 0.32), "say": "Kutup başlarını sıkıyorum."}, 
		{"go": c + Vector3( - float(sh["W"]) * 0.5 - 0.6, 0, -0.2)}, {"do": "talk", "t": 1.6, "start": func():
			Sfx.play_at("engine", c, main, -8.0, 0.9), "say": "Bir kerede çalıştı!"}, 
		{"go": front}, {"do": "cook", "t": 0.8, "end": func(): u.carrying = bat}, 
		{"go": pick}, {"do": "cook", "t": 0.6, "crouch": true, "end": func():
			u.carrying = null
			bat.global_position = home}, 
	] + _rest(sh)

func _plan_hoist(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var hp: Vector3 = info["hoist"]
	return [
		{"go": hp}, {"face": hp + Vector3(0, 0, 1)}, 
		{"do": "hands_up", "t": 3.0, "look": hp + Vector3(0, 1.2, 0.6), "act": "hook", "every": 0.7, "snd": "reload", "vol": -12.0, "say": "Vinçteki motoru indiriyorum."}, 
		{"go": info["engine_stand"]}, 
		{"do": "cook", "t": 3.2, "look": info["engine_stand"] + Vector3(-1, 0.6, 0), "act": "hook", "every": 0.6, "snd": "reload", "vol": -12.0, "say": "Contayı değiştirelim."}, 
		{"go": info["parts"]}, {"do": "cook", "t": 1.4, "say": "Rafta piston segmanı vardı..."}, 
	] + _rest(sh)


func _plan_cirak(sh: Dictionary) -> Array:
	sh["ccycle"] = int(sh["ccycle"]) + 1
	var cy: int = sh["ccycle"]
	var info: Dictionary = sh["info"]
	var c: SanayiUsta = sh["cirak"]
	var u: SanayiUsta = sh["usta"]
	var car: Vector3 = info["car"]
	var x0: float = info["x0"]
	var x1: float = info["x1"]
	var zf: float = info["zf"]
	var zb: float = info["zb"]
	var rest_p: Vector3 = info["tea"] + Vector3(0.5, 0, -0.3)
	match cy % 4:
		0:
			var steps: Array = []
			var zs: = [zf + 0.8, zf + 6.4, zb - 3.2]
			for k in 3:
				var p: = Vector3(randf_range(x0 + 0.7, x1 - 0.7), 0, zs[k])
				steps.append({"go": p})
				var st: = {"do": "cook", "t": 2.6, "look": p + Vector3(0, 0, -1), "act": "swing", "every": 0.75}
				if k == 0:
					st["say"] = "Usta gelmeden burayı süpüreyim."
				steps.append(st)
			steps.append({"go": rest_p})
			steps.append({"do": "cook", "t": 2.0})
			return steps
		1:
			var tea: Node3D = sh["tea"]
			var thome: Vector3 = sh["tea_home"]
			var up: Vector3 = u.global_position
			var to_c: = Vector3(info["cx"], 0, info["cz"]) - up
			to_c.y = 0
			var near_u: = up + (to_c.normalized() if to_c.length() > 0.1 else Vector3(0, 0, -1)) * 0.8
			return [
				{"go": info["tea"] + Vector3(0.5, 0, 0)}, {"do": "cook", "t": 1.2, "say": "Çay demlendi.", "end": func():
					c.carrying = tea
					c.carry_off = Vector3(0, 0.15, 0)}, 
				{"go": near_u}, 
				{"do": "talk", "t": 1.6, "look": up + Vector3(0, 1.5, 0), "say": "Çayın usta, taze."}, 
				{"go": info["bench"] + Vector3(-0.6, 0, 0.3)}, {"do": "cook", "t": 0.6, "end": func():
					c.carrying = null
					tea.global_position = info["bench"] + Vector3(-0.6, 0.97, 0.9)
					get_tree().create_timer(25.0).timeout.connect( func():
						if is_instance_valid(tea) and c.carrying != tea:
							tea.global_position = thome)}, 
			]
		2:
			var bx: Node3D = sh["box"]
			var bhome: Vector3 = sh["box_home"]
			if info["kind"] == "lastikci":
				bx = sh["spare"]
				bhome = sh["spare_home"]
			var side: = Vector3( - (float(sh["W"]) * 0.5 + 0.7), 0, 1.4)
			var pick: = Vector3(bhome.x, 0, bhome.z - 0.6)
			return [
				{"go": pick}, {"do": "cook", "t": 0.8, "crouch": true, "say": "Parçaları getiriyorum usta.", "end": func():
					if u.carrying != bx:
						c.carrying = bx
						c.carry_off = Vector3(0, -0.35, 0)}, 
				{"go": car + side}, {"do": "cook", "t": 0.6, "crouch": true, "end": func():
					if c.carrying == bx:
						c.carrying = null
						bx.global_position = car + side + Vector3(0, 0.15, 0.4)}, 
				{"do": "point", "t": 1.4, "look": car, "say": "Buraya bıraktım."}, 
				{"go": car + side + Vector3(0, 0, -0.6)}, {"do": "cook", "t": 0.6, "crouch": true, "end": func():
					if u.carrying != bx:
						c.carrying = bx}, 
				{"go": pick}, {"do": "cook", "t": 0.6, "crouch": true, "end": func():
					if c.carrying == bx:
						c.carrying = null
						bx.global_rotation = Vector3.ZERO
						bx.global_position = bhome}, 
			]
		_:
			var W: float = sh["W"]
			var L: float = sh["L"]
			var steps2: Array = []
			for px in [-1.0, 1.0]:
				var spot: = car + Vector3(px * (W * 0.5 + 0.55), 0, -0.35 * L)
				steps2.append({"go": spot})
				steps2.append({"do": "cook", "t": 2.4, "look": car + Vector3(px * W * 0.5, 0.9, -0.35 * L), "act": "jab", "every": 0.45, "say": "Camları da sileyim."})
			steps2.append({"go": rest_p})
			steps2.append({"do": "cook", "t": 1.5})
			return steps2


func _plan_tire(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var u: SanayiUsta = sh["usta"]
	var wi: int = [0, 2, 1, 3][int(sh["cycle"]) % 4]
	var wheel: Node3D = sh["wheels"][wi]
	var wp: = _wpos(sh, wi)
	var stand: = _beside(sh, wp, 0.8)
	var mtop: Vector3 = info["machine_top"]
	var btop: Vector3 = info["balance_top"]
	return [
		{"go": stand}, {"face": wp}, 
		{"do": "cook", "t": 2.6, "crouch": true, "act": "hook", "every": 0.55, "snd": "reload", "vol": -10.0, "look": wp, "say": "Bijonları sökeyim..."}, 
		{"do": "cook", "t": 0.6, "crouch": true, "look": wp, "end": func():
			wheel.top_level = true
			u.carrying = wheel
			u.carry_off = Vector3(0, -0.2, 0)}, 
		{"go": info["machine"]}, {"face": mtop}, 
		{"do": "cook", "t": 3.2, "look": mtop, "act": "jab", "every": 0.9, "snd": "whoosh", "vol": -14.0, "start": func():
			u.carrying = null
			wheel.global_position = mtop + Vector3(0, 0.12, 0)
			wheel.global_rotation = Vector3(0, 0, PI * 0.5), 
			"tick": func(dt, _k): wheel.rotate_y(dt * 9.0), "say": "Lastiği jantdan çıkarıyorum."}, 
		{"do": "cook", "t": 0.4, "end": func():
			u.carrying = wheel
			wheel.global_rotation = Vector3.ZERO}, 
		{"go": info["balance"]}, {"face": btop}, 
		{"do": "cook", "t": 2.6, "look": btop, "start": func():
			u.carrying = null
			wheel.global_position = btop
			wheel.global_rotation = Vector3(0, PI * 0.5, 0), 
			"tick": func(dt, _k): wheel.rotate_object_local(Vector3.RIGHT, dt * 14.0), "say": "Balans yapalım."}, 
		{"do": "cook", "t": 0.4, "end": func():
			u.carrying = wheel
			wheel.global_rotation = Vector3.ZERO}, 
		{"go": stand}, {"face": wp}, 
		{"do": "cook", "t": 2.2, "crouch": true, "act": "hook", "every": 0.5, "snd": "reload", "vol": -10.0, "look": wp, "start": func():
			u.carrying = null
			wheel.top_level = false
			wheel.position = wheel.get_meta("home")
			wheel.rotation = Vector3.ZERO, "say": "Sıktım, tamam."}, 
		{"go": info["bench"]}, {"do": "cook", "t": 2.5, "look": info["bench"] + Vector3(0, 0, 1)}, 
	]

func _plan_oil(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var u: SanayiUsta = sh["usta"]
	var car: Node3D = sh["car"]
	var c: Vector3 = info["car"]
	var pan: Node3D = sh["pan"]
	var bottle: Node3D = sh["bottle"]
	var oil: CPUParticles3D = sh["oil"]
	var under: = c + Vector3(0.0, 0, 0.5)
	var front: = c + Vector3(0, 0, float(sh["L"]) * 0.5 + 0.55)
	return [
		{"go": c + Vector3(-1.6, 0, -1.2)}, {"face": c}, 
		{"do": "point", "t": 3.0, "look": c, "say": "Lifti kaldırıyorum.", "tick": func(_dt, k): car.position.y = lerpf(0.0, 1.55, k), "snd": "engine", "every": 1.0, "act": "jab", "vol": -16.0}, 
		{"go": under + Vector3(0.9, 0, -0.6)}, 
		{"do": "cook", "t": 0.6, "start": func():
			u.carrying = pan
			u.carry_off = Vector3(0, -0.7, 0)}, 
		{"go": under}, {"do": "hands_up", "t": 2.0, "look": under + Vector3(0, 0, 1), "act": "hook", "every": 0.6, "snd": "reload", "vol": -10.0, "start": func():
			u.carrying = null
			pan.global_position = under + Vector3(0, 0.04, 0.3), "say": "Tapayı açıyorum, çekil!"}, 
		{"do": "point", "t": 4.5, "look": under + Vector3(0, 1.5, 0), "start": func():
			oil.global_position = under + Vector3(0, 1.52, 0.3)
			oil.emitting = true, "end": func(): oil.emitting = false, "say": "Kapkara olmuş bu yağ."}, 
		{"do": "cook", "t": 0.5, "crouch": true, "end": func():
			u.carrying = pan
			u.carry_off = Vector3(0, -0.55, 0)}, 
		{"go": info["drum"] + Vector3(-0.6, 0, 0.0)}, {"face": info["drum"]}, 
		{"do": "cook", "t": 2.2, "look": info["drum"], "start": func():
			oil.global_position = info["drum"] + Vector3(0, 1.05, 0)
			oil.emitting = true, "end": func():
			oil.emitting = false
			u.carrying = null
			pan.global_position = c + Vector3(0.9, 0.04, -1.0)}, 
		{"go": c + Vector3(-1.6, 0, -1.2)}, 
		{"do": "point", "t": 3.0, "look": c, "tick": func(_dt, k): car.position.y = lerpf(1.55, 0.0, k), "say": "İndiriyorum."}, 
		{"go": info["shelf"]}, 
		{"do": "cook", "t": 0.6, "end": func():
			u.carrying = bottle
			u.carry_off = Vector3(0, 0.0, 0)
			sh["hood"].visible = true}, 
		{"go": front}, {"face": c}, 
		{"do": "cook", "t": 3.0, "look": c, "start": func():
			oil.global_position = front + Vector3(0, 1.0, -0.5)
			oil.emitting = true, "end": func():
			oil.emitting = false
			sh["hood"].visible = false
			u.carrying = null
			bottle.global_position = info["shelf"] + Vector3(0, 1.0, 0), "say": "Yeni yağı koyuyorum."}, 
		{"go": info["bench"]}, {"do": "cook", "t": 3.0, "look": info["bench"] + Vector3(0, 0, 1)}, 
	]

func _plan_body(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var c: Vector3 = info["car"]
	var sparks: CPUParticles3D = sh["sparks"]
	var side: float = -1.0 if int(sh["cycle"]) % 2 == 0 else 1.0
	var W: float = sh["W"]
	var spot: = c + Vector3(side * (W * 0.5 + 0.55), 0, randf_range(-1.0, 1.0))
	var panel: = c + Vector3(side * W * 0.5, 0.75, spot.z - c.z)
	return [
		{"go": spot}, {"face": panel}, 
		{"do": "guard", "t": 3.3, "look": panel, "act": "swing", "every": 0.55, "snd": "impact", "vol": -6.0, "say": "Göçüğü çekiyorum."}, 
		{"do": "cook", "t": 3.0, "crouch": true, "look": panel, "snd": "skid", "every": 1.2, "act": "jab", "vol": -16.0, "start": func():
			sparks.global_position = panel + Vector3( - side * 0.05, -0.2, 0)
			sparks.direction = Vector3(side, 0.3, 0)
			sparks.emitting = true, "end": func(): sparks.emitting = false, "say": "Zımparalıyorum."}, 
		{"go": spot + Vector3(side * 0.9, 0, -0.6)}, {"do": "point", "t": 1.6, "look": panel, "say": "Bak, tertemiz oldu."}, 
		{"go": info["bench"]}, {"do": "cook", "t": 2.4, "look": info["bench"] + Vector3(0, 0, 1)}, 
	]

func _plan_paint(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var u: SanayiUsta = sh["usta"]
	var c: Vector3 = info["car"]
	var gun: Node3D = sh["gun"]
	var mist: CPUParticles3D = sh["mist"]
	var paint: StandardMaterial3D = sh["paint"]
	var W: float = sh["W"]
	var L: float = sh["L"]

	if paint.albedo_color.is_equal_approx(sh["target_col"]) or int(sh["cycle"]) == 1:
		paint.albedo_color = Color(0.62, 0.63, 0.62)
		sh["target_col"] = PAINTS[randi() % PAINTS.size()]
		var tc: Color = sh["target_col"]
		(mist.mesh.material as StandardMaterial3D).albedo_color = Color(tc.r, tc.g, tc.b, 0.35)
	var start_col: Color = paint.albedo_color
	var tgt: Color = sh["target_col"]
	var steps: Array = [
		{"go": info["shelf"]}, 
		{"do": "cook", "t": 0.8, "end": func():
			u.carrying = gun
			u.carry_off = Vector3(0, 0.25, 0)}, 
	]
	var passes: = 0
	for side in [-1.0, 1.0]:
		for zz in [ - L * 0.3, 0.0, L * 0.3]:
			passes += 1
			var p: = c + Vector3(side * (W * 0.5 + 0.7), 0, zz)
			var face: = c + Vector3(side * W * 0.5, 0.7, zz)
			var k0: = float(passes - 1) / 6.0
			var k1: = float(passes) / 6.0
			steps.append({"go": p})
			steps.append({"do": "aim", "t": 1.8, "look": face, "snd": "whoosh", "every": 0.6, "act": "jab", "vol": -14.0, "start": func():
				mist.global_position = face + Vector3(side * 0.55, 0.15, 0)
				mist.direction = Vector3( - side, 0, 0)
				mist.emitting = true, 
				"tick": func(_dt, k): paint.albedo_color = start_col.lerp(tgt, lerpf(k0, k1, k)), 
				"end": func(): mist.emitting = false})
	steps.append({"go": info["shelf"]})
	steps.append({"do": "cook", "t": 0.6, "end": func():
		u.carrying = null
		gun.global_position = info["shelf"] + Vector3(0, 1.0, 0)})
	steps.append({"go": info["bench"]})
	steps.append({"do": "cook", "t": 5.0, "look": info["bench"] + Vector3(0, 0, 1), "say": "Kurusun, dokunmayın."})
	return steps

func _plan_engine(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var c: Vector3 = info["car"]
	var L: float = sh["L"]
	var front: = c + Vector3(0, 0, L * 0.5 + 0.55)
	var door: = c + Vector3( - float(sh["W"]) * 0.5 - 0.6, 0, -0.2)
	var smoke: CPUParticles3D = sh["smoke"]
	var steps: Array = [
		{"go": front}, {"face": c}, 
		{"do": "cook", "t": 4.0, "look": c + Vector3(0, 0.6, 0), "act": "hook", "every": 0.8, "snd": "reload", "vol": -10.0, "say": "Bujileri söküyorum."}, 
		{"go": door}, {"face": door + Vector3(1, 0, 0)}, 
		{"do": "talk", "t": 2.2, "start": func():
			Sfx.play_at("engine", c, main, -6.0, 0.8)
			smoke.global_position = c + Vector3(0, 0.35, - L * 0.5 - 0.1)
			smoke.emitting = true, "end": func(): smoke.emitting = false, "say": "Çalıştır bakalım..."}, 
		{"go": front}, {"do": "cook", "t": 3.0, "look": c + Vector3(0, 0.6, 0), "act": "jab", "every": 1.0, "snd": "reload", "vol": -12.0}, 
	]
	if int(sh["cycle"]) % 2 == 0 and info.has("engine_stand"):
		steps.append({"go": info["engine_stand"]})
		steps.append({"do": "cook", "t": 3.5, "look": info["engine_stand"] + Vector3(-1, 0.6, 0), "act": "hook", "every": 0.7, "snd": "reload", "vol": -12.0, "say": "Bu motoru baştan toplayacağız."})
	steps.append({"go": info["bench"]})
	steps.append({"do": "cook", "t": 2.5, "look": info["bench"] + Vector3(0, 0, 1)})
	return steps


func open_now() -> bool:
	var h: float = Game.day_time
	return h >= 8.0 and h < 19.0

func process(delta: float) -> void :
	if shops.is_empty() or main.player == null:
		return
	var pp: Vector3 = main.player.global_position
	var open: = open_now()
	for sh in shops:
		if is_instance_valid(sh["usta"]):
			_process_shop(sh, delta, pp, open)
	if jobs:
		jobs.process(delta)


func update_lod(ref: Vector3, near: float) -> void :
	for sh in shops:
		for key in ["usta", "cirak"]:
			var w: SanayiUsta = sh.get(key)
			if w and is_instance_valid(w) and w.model:
				var dd: = w.global_position.distance_to(ref)
				w.model.set_shadows(w.visible and dd < near * 0.9)
				w.model.use_impostor(dd > HumanModel.IMP_RANGE - 8.0 and w.model.can_impostor())


func shop_of(u: Node) -> Dictionary:
	for s in shops:
		if s["usta"] == u or s.get("cirak") == u:
			return s
	return {}

func shop_by_kind(k: String) -> Dictionary:
	for s in shops:
		if s["info"]["kind"] == k:
			return s
	return {}

func talk(u: SanayiUsta) -> void :
	var sh: Dictionary = shop_of(u)
	if sh.is_empty():
		return
	if u.has_meta("cirak"):
		u.talking = true
		main.hud.show_dialog(u.usta_name, CIRAK_LINES.pick_random() + " " + ["Ustam %s, eli çok hızlıdır." % (sh["usta"] as SanayiUsta).usta_name, "İş istiyorsan ustaya sor, bazen el arıyor.", "Burada her şeyi ustadan öğreniyorum."].pick_random(), 
			[["Kolay gelsin.", func(): _done(u)]])
		return
	if jobs and jobs.active and jobs.shop == sh:
		u.talking = true
		main.hud.show_dialog(u.usta_name, "Hadi bakalım, işin başına! " + jobs.hint(), [["Tamam usta.", func(): _done(u)], ["İşi bırakıyorum.", func():
			_done(u)
			jobs.cancel("İşi yarıda bıraktın; usta söylendi.")]])
		return
	u.talking = true
	var k: String = u.kind
	var ch: Array = []
	if jobs and jobs.available(sh):
		var jd: Dictionary = SanayiJobs.JOBS[k]
		ch.append(["Ek iş: %s (%d ₺)" % [jd["title"], int(jd["pay"])], func():
			_done(u)
			jobs.start(sh)])
	elif jobs and jobs.done_today(sh):
		ch.append(["(Bugünkü işi yaptın) Yarın yine gelirim usta.", func(): _done(u)])
	if not Game.owns_car:
		ch.append(["Arabam yok usta, sadece bakıyorum.", func(): _done(u)])
	elif k == "boyaci":
		for i in PAINTS.size():
			var col: Color = PAINTS[i]
			ch.append(["Arabamı %s boya (150 ₺)" % PAINT_NAMES[i], func(): _paint_car(u, col)])
	elif SERVICES.has(k):
		var sv: Array = SERVICES[k]
		var done: bool = Game.flags.get(sv[0], false)
		if done:
			ch.append(["(%s yapıldı) Teşekkürler usta." % sv[1], func(): _done(u)])
		else:
			ch.append(["%s (%d ₺) — %s" % [sv[1], sv[2], sv[3]], func(): _service(u, sv)])
	ch.append(["Kolay gelsin usta, ne yapıyorsun?", func():
		main.hud.show_dialog(u.usta_name, _what_doing(sh), [["Kolay gelsin.", func(): _done(u)]])])
	ch.append(["Kapat", func(): _done(u)])
	var greet: String = ["Buyur delikanlı, ne lazım?", "Hoş geldin. Elim yağlı, tokalaşmayalım.", "Gel bakalım, araban mı var?"].pick_random()
	main.hud.show_dialog(u.usta_name, greet, ch)

func _what_doing(sh: Dictionary) -> String:
	var u: SanayiUsta = sh["usta"]
	var s: Dictionary = u.cur_step()
	var t: String = LINES[u.kind].pick_random()
	match u.kind:
		"lastikci": return "Lastikleri tek tek sökeyim, jantdan çıkarıp balansını yapacağım. %s" % t
		"yagci": return "Lifti kaldırıp eski yağı boşaltıyorum, filtreyi değiştirip yenisini koyacağım. %s" % t
		"kaportaci": return "Göçükleri çekip macunluyorum, sonra zımpara. %s" % t
		"boyaci": return "Bu araba %s olacak; astar bitti, son kat atıyorum. %s" % [PAINT_NAMES[PAINTS.find(sh["target_col"])] if PAINTS.has(sh["target_col"]) else "yeni renk", t]
		"tamirci": return "Motor tekliyor; bujiler, kayış, enjektör... Hepsine bakıyorum. %s" % t
		"elektrikci": return "Aküyü ölçüyorum, sonra şarj dinamosuna bakacağım. Kablolar da eskimiş. %s" % t
	return t if s.is_empty() else t

func _done(u: SanayiUsta) -> void :
	u.talking = false


func reset_shop(sh: Dictionary) -> void :
	var info: Dictionary = sh["info"]
	for key in ["usta", "cirak"]:
		var w: SanayiUsta = sh.get(key)
		if w and is_instance_valid(w):
			w.drop_work()
	for wh in sh["wheels"]:
		(wh as Node3D).top_level = false
		(wh as Node3D).position = (wh as Node3D).get_meta("home")
		(wh as Node3D).rotation = Vector3.ZERO
	var car: Node3D = sh["car"]
	car.position.y = 0.1 if info["kind"] == "lastikci" else 0.0
	sh["hood"].visible = base_kind(info["kind"]) == "tamirci"
	for pk in ["tea", "box", "spare", "battery", "panel"]:
		if sh.has(pk) and sh.has(pk + "_home"):
			(sh[pk] as Node3D).global_rotation = Vector3.ZERO
			(sh[pk] as Node3D).global_position = sh[pk + "_home"]
	if sh.has("pan"):
		sh["pan"].global_position = info["car"] + Vector3(0.9, 0.04, -1.0)
	if sh.has("bottle"):
		sh["bottle"].global_position = info["shelf"] + Vector3(0, 1.0, 0)
	if sh.has("gun"):
		sh["gun"].global_position = info["shelf"] + Vector3(0, 1.0, 0)
	for pk in ["oil", "sparks", "mist", "smoke"]:
		if sh.has(pk):
			(sh[pk] as CPUParticles3D).emitting = false

func _service(u: SanayiUsta, sv: Array) -> void :
	if not Game.spend(int(sv[2]), "Sanayi: " + str(sv[1])):
		main.hud.show_dialog(u.usta_name, "Para olmadan iş olmaz delikanlı. Getir, yapayım.", [["Tamam.", func(): _done(u)]])
		return
	Game.flags[sv[0]] = true
	main.respawn_own_car()
	main.hud.show_dialog(u.usta_name, "Tamamdır, %s. %s Güle güle kullan." % [str(sv[1]).to_lower(), sv[3]], [["Sağ ol usta.", func(): _done(u)]])
	Sfx.play("cash", -6.0)

func _paint_car(u: SanayiUsta, col: Color) -> void :
	if not Game.spend(150, "Sanayi: boya"):
		main.hud.show_dialog(u.usta_name, "Boya pahalı evlat, 150 lira getir.", [["Tamam.", func(): _done(u)]])
		return
	Game.car_color = col
	main.respawn_own_car()
	main.hud.show_dialog(u.usta_name, "Kabinde boyadık, kuruttuk. Bak, sıfır gibi oldu!", [["Eline sağlık usta.", func(): _done(u)]])
	Sfx.play("cash", -6.0)


static func apply_upgrades(c: Car) -> void :
	if Game.flags.get("car_tire", false):
		c.grip_mult = 1.15
	if Game.flags.get("car_oil", false):
		c.accel *= 1.1
	if Game.flags.get("car_tune", false):
		c.vmax *= 1.08
	if Game.flags.get("car_xenon", false):
		c.xenon = true
		c._lights_set = false
	if Game.flags.get("car_cila", false) and c._paint_mat:
		var old: Material = c._paint_mat
		var nm: = (c._paint_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
		nm.metallic = 0.75
		nm.roughness = 0.12
		nm.clearcoat_enabled = true
		c._paint_mat = nm
		for ch in c.find_children("*", "MeshInstance3D", true, false):
			var mi: = ch as MeshInstance3D
			if mi.mesh and mi.mesh.get_surface_count() > 0 and mi.get_surface_override_material(0) == old:
				mi.set_surface_override_material(0, nm)









const CAR_MODELS: = ["tofik", "anka", "kartal", "bavyera", "atlas", "volk_gti", "rongo_x90", "mrc_c63", "auda_rs6"]
const CUST_NAMES: = ["Müşteri Kemal Bey", "Müşteri Ayten Hanım", "Müşteri Orhan Abi", "Müşteri Selim", "Müşteri Gülsüm Abla", "Müşteri Hakan Bey"]
const GREETS: = ["Hoş geldin delikanlı!", "Buyur, bir şey mi lazım?", "Gel gel, çay içer misin?", "Selamün aleyküm, hoş geldin."]
const NEIGHBOR_TALK: = [["Komşu, kolay gelsin! İş var mı bugün?", "Sağ ol komşu, işler tıkırında."], ["Akşam maça gidiyor musun?", "Gideriz inşallah, yer ayır."], 
	["Şu yedek parçacı yine zam yapmış.", "Duydum, her gün başka fiyat."], ["Çay söyledim, sana da geliyor.", "Eksik olma komşu."]]


func _add_lift_arms(root: Node3D, W: float) -> void :
	var m: = Tex.color_mat(Color(0.95, 0.75, 0.1), 0.6, 0.2)
	var dark: = Tex.color_mat(Color(0.1, 0.1, 0.11), 0.6)
	for pz in [-1.9, 1.9]:

		var car_block: = MeshInstance3D.new()
		var cb: = BoxMesh.new()
		cb.size = Vector3(0.36, 0.3, 0.36)
		car_block.mesh = cb
		car_block.material_override = m
		car_block.position = Vector3(1.45, 0.25, pz)
		root.add_child(car_block)
		for az in [-0.55, 0.55]:
			var a: = MeshInstance3D.new()
			var ab: = BoxMesh.new()
			var from: = Vector3(1.4, 0.12, pz)
			var to: = Vector3(0.45, 0.12, pz * 0.62 + az * 0.3)
			ab.size = Vector3(0.09, 0.06, from.distance_to(to))
			a.mesh = ab
			a.material_override = m
			a.position = (from + to) * 0.5
			a.rotation.y = atan2(to.x - from.x, to.z - from.z)
			root.add_child(a)
			var pad: = MeshInstance3D.new()
			var pc: = CylinderMesh.new()
			pc.top_radius = 0.07;pc.bottom_radius = 0.07;pc.height = 0.06
			pad.mesh = pc
			pad.material_override = dark
			pad.position = to + Vector3(0, 0.05, 0)
			root.add_child(pad)


func _annotate(kind: String, steps: Array, cirak: bool = false) -> Array:
	for s in steps:
		if not s.has("do") or s.has("tool"):
			continue
		var act: String = str(s.get("act", ""))
		var pose: String = str(s["do"])
		var snd: String = str(s.get("snd", ""))
		var t: = ""
		if pose in ["talk", "sit", "point"]:
			t = ""
		elif cirak:
			t = "supurge" if act == "swing" else ""
		else:
			match base_kind(kind):
				"lastikci": t = "bijon" if act == "hook" else ""
				"yagci": t = "anahtar" if act == "hook" else ""
				"kaportaci":
					if act == "swing": t = "cekic"
					elif pose == "aim": t = "kaynak"
					elif act == "jab" and snd == "skid": t = "zimpara"
					elif act == "hook": t = "anahtar"
				"boyaci":
					if pose == "aim": t = "boya_tab"
					elif act == "jab" and snd == "whoosh" and float(s.get("every", 1.0)) <= 0.35: t = "zimpara"
				"tamirci":
					if act == "hook": t = "anahtar"
					elif act == "jab": t = "tornavida"
		s["tool"] = t
	return steps


func _plan_ai(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var kind: String = info["kind"]
	var t: float = Game.day_time
	if t >= 12.5 and t < 13.25 and int(sh.get("lunch_day", -1)) != Game.day:
		sh["lunch_day"] = Game.day
		return _plan_lunch(sh, false)
	var cy: int = int(sh["cycle"])
	if cy >= 2 and cy % 3 == 2 and not sh.get("transit", false):
		sh["cycle"] = cy + 1
		return _plan_handover(sh)
	if randf() < 0.15 and cy > 0:
		var nb: Dictionary = _neighbor(sh)
		if not nb.is_empty():
			sh["cycle"] = cy + 1
			return _plan_neighbor(sh, nb)
	return _annotate(kind, _plan(sh))

func _plan_cirak_ai(sh: Dictionary) -> Array:
	var t: float = Game.day_time
	if t >= 12.5 and t < 13.25 and int(sh.get("clunch_day", -1)) != Game.day:
		sh["clunch_day"] = Game.day
		return _plan_lunch(sh, true)
	return _annotate(str(sh["info"]["kind"]), _plan_cirak(sh), true)

func _plan_lunch(sh: Dictionary, cirak: bool) -> Array:
	var info: Dictionary = sh["info"]
	var stool: Vector3 = Vector3(info["x0"] + 0.7, 0, info["zb"] - 0.6)
	if cirak:
		var spot: = stool + Vector3(0.9, 0, -0.5)
		return [{"go": spot}, {"face": stool}, 
			{"do": "cook", "t": 25.0, "look": stool + Vector3(0, 1.0, 0), "say": "Usta, simit aldım, ayran da var."}, 
			{"do": "talk", "t": 8.0, "look": stool + Vector3(0, 1.0, 0)}]
	return [{"go": stool + Vector3(0, 0, -0.35)}, {"face": stool + Vector3(0, 0, -2.0)}, 
		{"do": "sit", "t": 30.0, "look": stool + Vector3(0, 0, -2.0), "say": "Öğle arası. Bir lokma yiyelim."}, 
		{"do": "sit", "t": 10.0, "look": stool + Vector3(0, 0, -2.0), "say": "Ohh, bir çay söyle evladım."}]

func _neighbor(sh: Dictionary) -> Dictionary:
	var i: = shops.find(sh)
	for j in [i - 1, i + 1]:
		if j >= 0 and j < shops.size():
			var o: Dictionary = shops[j]
			if absf(float(o["info"]["cx"]) - float(sh["info"]["cx"])) < 12.0:
				return o
	return {}

func _plan_neighbor(sh: Dictionary, nb: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var door: Vector3 = info["door"]
	var ndoor: Vector3 = nb["info"]["door"]
	var spot: = door.lerp(ndoor, 0.45) + Vector3(0, 0, 0.3)
	var pair: Array = NEIGHBOR_TALK.pick_random()
	var nu: SanayiUsta = nb["usta"]
	return [{"go": spot}, {"face": ndoor + Vector3(0, 0, 1.5)}, 
		{"do": "talk", "t": 2.8, "look": ndoor + Vector3(0, 1.5, 1.5), "start": func():
			_say_if_free(sh["usta"], pair[0])}, 
		{"do": "talk", "t": 2.8, "look": ndoor + Vector3(0, 1.5, 1.5), "start": func():
			_say_if_free(nu, pair[1])}, 
		{"do": "point", "t": 1.2, "look": ndoor + Vector3(0, 1.5, 1.5)}, 
	] + _rest(sh)

func _say_if_free(u: SanayiUsta, text: String) -> void :
	if u and is_instance_valid(u) and u.visible and not u.talking and not u.supervising:
		u.say(text, 2.6)


func _street_side(sh: Dictionary) -> float:

	return -1.0 if float(sh["info"]["cx"]) < -43.0 else 1.0


func _street_z() -> float:
	return SanayiBuilder.STREET_Z

func _street_end(side: float) -> float:
	return -70.0 if side < 0.0 else 0.0

func _plan_handover(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var door: Vector3 = info["door"]
	var inside: = door + Vector3(0, 0, 2.0)
	var u: SanayiUsta = sh["usta"]
	return [
		{"go": inside}, {"face": door + Vector3(0, 0, -2)}, 
		{"do": "", "t": 6.0, "look": door + Vector3(0, 1.5, -2), "start": func(): _spawn_owner(sh)}, 
		{"do": "talk", "t": 3.0, "look": door + Vector3(0, 1.5, -1), "say": ["Arabanız hazır abi, tertemiz oldu.", "Buyur abla, aracın teslim.", "Bitti abi, gönül rahatlığıyla kullan."].pick_random()}, 
		{"do": "point", "t": 2.0, "look": info["car"] + Vector3(0, 1.0, 0)}, 
		{"do": "", "t": 18.0, "look": door + Vector3(0, 1.5, -2)}, 
		{"do": "point", "t": 2.0, "look": door + Vector3(0, 1.0, -2), "say": "Gel gel, biraz daha... Dur! Tamam."}, 
	] + _rest(sh)

func _cust_look() -> Dictionary:
	var f: = randf() < 0.35
	var tops: = [Color(0.2, 0.25, 0.4), Color(0.45, 0.2, 0.15), Color(0.3, 0.35, 0.3), Color(0.55, 0.5, 0.45), Color(0.12, 0.12, 0.14)]
	return {"gender": "f" if f else "m", "style": ["shirt", "coat", "puffer"][randi() % 3], "top": tops.pick_random(), "bottom": Color(0.15, 0.15, 0.2), 
		"hair": "long" if f else ["short", "bald"][randi() % 2], "beard": not f and randf() < 0.4, "age": ["genc", "orta", "orta", "yasli"][randi() % 4], 
		"skin": [Color(0.86, 0.68, 0.52), Color(0.76, 0.57, 0.42)][randi() % 2], "build": randf_range(0.9, 1.25), "shoes": "dress"}

func _spawn_customer(sh: Dictionary, start: Vector3, steps: Array, leave: bool = false) -> SanayiUsta:
	var c: = SanayiUsta.new()
	if leave:
		steps.append({"do": "", "t": 0.05, "end": func(): _remove_customer(sh, c)})
	c.setup(CUST_NAMES.pick_random(), "musteri", _cust_look())
	c.player = main.player
	main.add_child(c)
	c.global_position = start
	c.avoid_rect = sh["usta"].avoid_rect
	var done: = [false]
	c.planner = func():
		if done[0]:
			return []
		done[0] = true
		return steps
	c.set_meta("customer", true)
	sh["customers"].append(c)
	return c


func _spawn_owner(sh: Dictionary) -> void :
	var info: Dictionary = sh["info"]
	var door: Vector3 = info["door"]
	var side: = _street_side(sh)
	var start: = door + Vector3(side * 9.0, 0, -0.6)
	var car: Vector3 = info["car"]
	var drv: = car + Vector3( - float(sh["W"]) * 0.5 - 0.5, 0, -0.6)
	var steps: Array = [{"go": door + Vector3(0.6, 0, 1.4)}, {"face": door + Vector3(0, 0, 2.2)}, 
		{"do": "talk", "t": 3.0, "look": door + Vector3(0, 1.5, 2.2), "say": ["Kolay gelsin usta, araba bitti mi?", "Merhaba, ne kadar tuttu?", "Usta, sesi geçti mi bakalım?"].pick_random()}, 
		{"do": "point", "t": 1.6, "say": "Buyur, üstü kalsın.", "start": func():
			Sfx.play_at("cash", door + Vector3(0, 1.2, 1.4), main, -12.0)}, 
		{"go": drv}, {"face": car}, {"do": "", "t": 1.2, "end": func(): _drive_out(sh)}]
	sh["owner"] = _spawn_customer(sh, start, steps)
	sh["transit"] = true

func _remove_customer(sh: Dictionary, c: Node) -> void :
	if c != null and sh.get("owner") == c:

		sh["owner"] = null
		sh["transit"] = false
	if c and is_instance_valid(c):
		sh["customers"].erase(c)
		c.queue_free()


func settle(sh: Dictionary) -> void :
	sh["hid"] = int(sh.get("hid", 0)) + 1
	var tw: Tween = sh.get("tw")
	if tw != null and tw.is_valid():
		tw.kill()
	sh["tw"] = null
	sh["owner"] = null
	for c in sh["customers"].duplicate():
		_remove_customer(sh, c)
	var info: Dictionary = sh["info"]
	var root_v: Variant = sh.get("car")
	var root: Node3D = root_v if (root_v != null and is_instance_valid(root_v)) else null
	if root == null or root.is_queued_for_deletion():
		var car: = _make_car(CAR_MODELS[randi() % CAR_MODELS.size()], PAINTS[randi() % PAINTS.size()], info["car"], info["kind"])
		for k in car:
			sh[k] = car[k]
		root = sh["car"]
	root.global_position = info["car"]
	root.rotation = Vector3(0, PI, 0)
	sh["transit"] = false
	reset_shop(sh)


func _drive_out(sh: Dictionary) -> void :
	var info: Dictionary = sh["info"]
	var own = sh.get("owner")
	sh["owner"] = null
	_remove_customer(sh, own)
	sh["transit"] = true
	var root: Node3D = sh["car"]
	var side: = _street_side(sh)
	var p0: Vector3 = root.global_position
	var sz: = _street_z()
	var street: = Vector3(p0.x, root.global_position.y, sz)
	var ex: = _street_end(side)
	var corner: = Vector3(ex, 0.0, sz)
	var away: = Vector3(ex, 0.0, sz + 26.0)
	if sh.has("hood"):
		(sh["hood"] as Node3D).visible = false
	if root.global_position.distance_to(main.player.global_position) < 40.0:
		Sfx.play_at("engine", p0, main, -8.0, 0.9)
	var hid: int = int(sh.get("hid", 0)) + 1
	sh["hid"] = hid
	var tw: = create_tween()
	sh["tw"] = tw
	tw.tween_property(root, "global_position", Vector3(p0.x, 0.0, p0.z), 0.4)
	tw.tween_property(root, "global_position", street, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(root, "rotation:y", PI + side * PI * 0.5, 0.9)
	tw.tween_property(root, "global_position", corner, maxf(1.5, absf(ex - p0.x) / 9.0)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(root, "rotation:y", PI, 0.7)
	tw.tween_property(root, "global_position", away, 2.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback( func():
		root.queue_free()
		get_tree().create_timer(2.0).timeout.connect( func():
			if int(sh.get("hid", 0)) == hid:
				_drive_in(sh)))

func _drive_in(sh: Dictionary) -> void :
	var info: Dictionary = sh["info"]
	var side: = _street_side(sh)
	var kind: String = info["kind"]
	var col: Color = PAINTS[randi() % PAINTS.size()]
	var target: Vector3 = info["car"]
	var sz: = _street_z()
	var ex: = _street_end(side)
	var car: = _make_car(CAR_MODELS[randi() % CAR_MODELS.size()], col, Vector3(ex, 0, sz + 26.0), kind)
	var root: Node3D = car["car"]
	root.rotation.y = 0.0
	var dirx: = signf(target.x - ex)
	for k in car:
		sh[k] = car[k]
	if kind == "boyaci":
		(sh["paint"] as StandardMaterial3D).albedo_color = Color(0.62, 0.63, 0.62)
		sh["target_col"] = PAINTS[randi() % PAINTS.size()]
		sh["cycle"] = 0
	var tw: = create_tween()
	sh["tw"] = tw
	tw.tween_property(root, "global_position", Vector3(ex, 0, sz), 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(root, "rotation:y", PI + dirx * PI * 0.5, 0.7)
	tw.tween_property(root, "global_position", Vector3(target.x, 0, sz), maxf(1.5, absf(target.x - ex) / 9.0)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(root, "rotation:y", PI, 0.9)
	tw.tween_property(root, "global_position", Vector3(target.x, 0, target.z), 2.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback( func():
		if kind == "lastikci":
			root.position.y = 0.1
		if base_kind(kind) == "tamirci":
			(sh["hood"] as Node3D).visible = true
		sh["transit"] = false

		var door: Vector3 = info["door"]
		var drv: Vector3 = target + Vector3( - float(sh["W"]) * 0.5 - 0.5, 0, -0.6)
		var steps: Array = [{"do": "talk", "t": 2.5, "look": (sh["usta"] as Node3D).global_position + Vector3(0, 1.5, 0), 
				"say": ["Usta, frenden ses geliyor, bir bakar mısın?", "Akşama hazır olur mu?", "Yağ lambası yanıyor usta.", "Geçen sefer çok iyiydi, yine size geldim."].pick_random()}, 
			{"go": door + Vector3(0.6, 0, 0.8)}, {"go": door + Vector3( - side * 9.0, 0, -0.6)}]
		_spawn_customer(sh, drv, steps, true))


func _make_shutter(sh: Dictionary) -> void :
	var info: Dictionary = sh["info"]
	var sw: float = float(info["x1"]) - float(info["x0"])
	var mi: = MeshInstance3D.new()
	var b: = BoxMesh.new()
	b.size = Vector3(sw - 0.05, 3.7, 0.05)
	mi.mesh = b
	mi.material_override = Tex.pbr("shutter", Vector3(2, 2, 2), null, 1.0)
	main.add_child(mi)
	mi.global_position = Vector3(info["cx"], 1.85, float(info["zf"]) - 0.12)
	var body: = StaticBody3D.new()
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(sw - 0.05, 3.7, 0.1)
	cs.shape = bs
	body.add_child(cs)
	mi.add_child(body)
	sh["shutter"] = mi
	sh["shutter_body"] = body
	_set_shutter(sh, sh["state"] == "open", true)

func _set_shutter(sh: Dictionary, up: bool, instant: bool = false) -> void :
	var mi: MeshInstance3D = sh.get("shutter")
	if mi == null:
		return
	var body: StaticBody3D = sh["shutter_body"]
	body.collision_layer = 0 if up else 1
	var ys: = 0.03 if up else 1.0
	var py: = 3.7 - 0.06 if up else 1.85
	if instant:
		mi.scale.y = ys
		mi.position.y = py
		return
	if mi.global_position.distance_to(main.player.global_position) < 35.0:
		Sfx.play_at("door", mi.global_position, main, -6.0, 0.6)
	var tw: = create_tween().set_parallel(true)
	tw.tween_property(mi, "scale:y", ys, 2.5)
	tw.tween_property(mi, "position:y", py, 2.5)

func _workers(sh: Dictionary) -> Array:
	var out: Array = []
	for key in ["usta", "cirak"]:
		var w: SanayiUsta = sh.get(key)
		if w and is_instance_valid(w):
			out.append(w)
	return out

func _close_shop(sh: Dictionary, near: bool) -> void :
	sh["state"] = "closing"
	if jobs and jobs.active and jobs.shop == sh:
		jobs.cancel("Dükkân kapandı; ek iş yarım kaldı.")
	for c in sh["customers"].duplicate():
		_remove_customer(sh, c)
	var info: Dictionary = sh["info"]
	var door: Vector3 = info["door"]
	var side: = _street_side(sh)
	for w in _workers(sh):
		if not near or not w.visible:
			w.visible = false
			continue
		var bye: String = ["Hadi bana müsaade, yarın erkenden gelirim.", "Kepengi indiriyorum, iyi akşamlar.", "Eve gidelim artık."].pick_random()
		w.interrupt([{"go": door + Vector3(0, 0, 0.6)}, {"do": "talk", "t": 1.0, "say": bye}, 
			{"go": door + Vector3(side * 10.0, 0, -0.8)}, {"do": "", "t": 0.1, "end": func(): w.visible = false}])

func _open_shop(sh: Dictionary) -> void :
	sh["state"] = "open"
	sh["greeted"] = false
	_set_shutter(sh, true)
	var info: Dictionary = sh["info"]
	var door: Vector3 = info["door"]
	var side: = _street_side(sh)
	var k: = 0
	for w in _workers(sh):
		w.drop_work()
		w.global_position = door + Vector3( - side * (7.0 + k * 1.5), 0, -0.8)
		w.visible = true
		if w.interact:
			w.interact.enabled = true
		w.interrupt([{"go": door + Vector3(0, 0, 0.8)}, {"do": "talk", "t": 1.2, "say": "Bismillah, kepenk açıldı." if k == 0 else "Günaydın usta!"}])
		k += 1



func alarm(pos: Vector3, radius: float = 30.0) -> void :
	for sh in shops:
		if sh.get("state", "open") != "open":
			continue
		var c: = Vector3(sh["info"]["cx"], 0, sh["info"]["cz"])
		if c.distance_to(pos) > radius:
			continue
		if jobs and jobs.active and jobs.shop == sh:
			jobs.cancel("Silah sesi! Usta işi bıraktı.")
		if not sh.get("transit", false):
			reset_shop(sh)
		for w in _workers(sh):
			if not w.visible or w.talking:
				continue
			w.interrupt([{"do": "hands_up", "t": randf_range(4.0, 6.0), "crouch": true, 
				"say": ["Yat yere! Silah atıyorlar!", "Ne oluyor lan?!", "Allah korusun... Çekilin içeri!"].pick_random()}, 
				{"do": "point", "t": 1.5, "look": pos + Vector3(0, 1, 0), "say": "Gittiler mi?"}])
		if sh.get("owner") != null:
			sh["owner"] = null
			sh["transit"] = false
		for cu in sh["customers"].duplicate():
			if is_instance_valid(cu):
				var away: Vector3 = (cu.global_position - pos)
				away.y = 0
				cu.interrupt([{"go": cu.global_position + away.normalized() * 12.0}, {"do": "", "t": 0.1, "end": func(): _remove_customer(sh, cu)}])


func _process_shop(sh: Dictionary, delta: float, pp: Vector3, open: bool) -> void :
	var info: Dictionary = sh["info"]
	var door: Vector3 = info["door"]
	var u: SanayiUsta = sh["usta"]
	var near: bool = pp.distance_to(door) < 45.0
	var st: String = sh.get("state", "open")
	if open and st != "open":
		_open_shop(sh)
	elif not open and st == "open":
		_close_shop(sh, near)
	elif st == "closing":
		var all_gone: = true
		for w in _workers(sh):
			if w.visible:
				all_gone = false
		if all_gone or not near:
			for w in _workers(sh):
				w.visible = false
				if w.interact:
					w.interact.enabled = false
			sh["state"] = "closed"
			_set_shutter(sh, false, not near)
	if not near:
		return
	for w in _workers(sh):
		if w.visible:
			w.work(delta, pp.distance_to(w.global_position) < 30.0)
	for cu in sh["customers"].duplicate():
		if not is_instance_valid(cu):
			sh["customers"].erase(cu)
			continue
		cu.work(delta, true)
	if sh.get("state") != "open":
		return

	var c: SanayiUsta = sh.get("cirak")
	if c and c.visible and u.visible:
		var d: = c.global_position - u.global_position
		d.y = 0
		if d.length() < 0.6:
			var push: = (d.normalized() if d.length() > 0.01 else Vector3(1, 0, 0)) * (0.6 - d.length())
			c.global_position += push * minf(1.0, delta * 8.0)

	var inside: = pp.x > float(info["x0"]) - 0.5 and pp.x < float(info["x1"]) + 0.5 and pp.z > float(info["zf"]) - 1.5 and pp.z < float(info["zb"])
	if inside and not sh.get("greeted", false):
		sh["greeted"] = true
		if not (jobs and jobs.active and jobs.shop == sh):
			_say_if_free(u, GREETS.pick_random())
	elif not inside and pp.distance_to(door) > 15.0:
		sh["greeted"] = false
