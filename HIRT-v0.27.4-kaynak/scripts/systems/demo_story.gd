class_name DemoStory
extends Node

var main: Node
var enemies: Array[GangMember] = []
var _tick: = 0.0
var _cemil_body: Node3D
var _street_uzi: Node3D
var _exit_cast: Node3D
var _necmi_car: Car
var _vip_uzi: Node3D

## v0.23: Uzi görev zinciri tam sürümde de var (yan hikâye). Demoda ana hedefi kullanır ve
## Cemil'in vurulmasıyla biter; tam sürümde ayrı mor işaret/satırla ilerler ve Uzi'nin hediyesiyle biter.
var _marker: MeshInstance3D
var uzi_ia: Interactable
const FULL_DONE: = 20

func setup(owner: Node) -> void :
	main = owner

func full() -> bool:
	return not DemoGate.enabled()

func _ensure_marker() -> void :
	if _marker != null:
		return
	_marker = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 40
	cm.radial_segments = 16
	cm.cap_top = false
	cm.cap_bottom = false
	_marker.mesh = cm
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.75, 0.3, 1.0, 0.2)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_marker.material_override = m
	_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marker.visible = false
	main.add_child(_marker)

## Necmi'nin hikâyedeki durumuna göre konser çıkışında yolu kesen
func _rival() -> Array:
	var s: int = main.missions.stage()
	if not full() or s < 15 or (s >= 37 and s < 50):
		return ["Necmi", "Necmi adamlarıyla yolunu kesiyor: 'Bu mahallede raconu kim kesecek göreceğiz.' Uzi geri adım atmıyor: 'Burada kimseyi korkutamazsın.'", "Necmi'nin Arabası"]
	if s < 25:
		return ["Kartallar", "Bulvar Kartalları'ndan üç kişi yolunu kesiyor: 'Bu salonun kapısı bizim.' Uzi geri adım atmıyor: 'Bu kapı herkesin, kimseyi korkutamazsın.'", "Kartalların Arabası"]
	return ["Kurtlar", "Doğu Kurtları'ndan üç kişi yolunu kesiyor: 'Doğu'da herkes payını verir.' Uzi geri adım atmıyor: 'Burada kimse kimseye pay vermiyor.'", "Kurtların Arabası"]

func step() -> int:
	return int(Game.flags.get("demo_story_step", 0))

func start() -> void :
	return
	# v0.27.3: Uzi yan hikâyesi kaldırıldı
	if step() != 0:
		return
	Game.flags["demo_story_step"] = 1
	main.phone.send("Kara Cemil", "Arka mahallede yeni dükkânlar açılmış. Bir bak, ne dönüyor öğren.")
	if full():
		main.hud.show_notify("Yan hikâye başladı: Uzi (mor işaret)")
	else:
		main.hud.show_dialog("Kara Cemil", "Parktaki Çakallar temizlendi. Arka mahallede yeni dükkânlar açılmış. Git bir dolaş, sonra haber ver.", [["Bakıp geleceğim.", Callable()]])
	_hint()

func _street() -> Vector3:
	return main.world.shops["gng"]["door_out"] if main.world.shops.has("gng") else Vector3.ZERO

func _show_street_uzi() -> void :
	if is_instance_valid(_street_uzi): return
	var npc: NPC = main.npc_by_id("sgenc_5")
	_street_uzi = HumanModel.new()
	main.add_child(_street_uzi)
	if npc != null and npc.model != null:
		_street_uzi.setup_appearance(npc.model.look.duplicate(true))
	else:
		_street_uzi.setup_appearance({"top": Color(0.035, 0.035, 0.04), "bottom": Color(0.06, 0.06, 0.07), "hair": "uzi_soft_curls", "beard": true})
	_street_uzi.global_position = _street() + Vector3(3, 0, -2)
	_street_uzi.rotation.y = PI
	if npc != null:
		npc.visible = false

func _hint() -> void :
	var p: Vector3
	var msg: = ""
	match step():
		1: p = _street();msg = "Arka mahalledeki yeni dükkânlara git."
		2: p = _street();msg = "Uzi'yi rahatsız eden üç kişiyi durdur."
		3: p = _street();msg = "Uzi ile konuş."
		4: p = main.world.points["konser_giris"];msg = "Konser günü VIP biletinle Doğu Konser Salonu'na git."
		5:
			if not _vip_met():
				p = main.world.points.get("konser_vip_host", main.world.points["konser_giris"]);msg = "Sahnenin arkasındaki VIP salonuna geç. Uzi seni bekliyor."
			else:
				p = main.world.points["konser_giris"];msg = "Konser bitince çıkışa dön."
		6: p = _street();msg = "Ertesi gün Uzi'nin aramasını bekle."
		7: p = _street();msg = "Uzi'nin stüdyosuna git, hediyeni al."
		8: p = main.world.points["cemil"];msg = "Cemil seni çağırıyor. Çay ocağına git."
		9: p = main.world.points["cemil"];msg = "Yerde yatan Cemil'e bak."
		_:
			if full():
				_ensure_marker()
				_marker.visible = false
				main.hud.set_uzi_objective("")
			return
	if full():
		_ensure_marker()
		_marker.visible = true
		_marker.global_position = p + Vector3(0, 20, 0)
		main.hud.set_uzi_objective("Yan hikâye — Uzi: " + msg)
		return
	main.missions._set_target(p, msg)

func interact_uzi() -> bool:
	return false
	# v0.27.3: Uzi yan hikâyesi kaldırıldı
	match step():
		3:
			main.hud.show_dialog("Uzi", "Yetişmeseydin cüzdanımı alacaklardı. Sağ ol kardeşim. GNG stüdyoma uğra; konser gününde de seni VIP listesine yazdım.", [["Gelirim.", func():
				Game.flags["concert_vip_pass"] = true
				Game.flags["demo_story_step"] = 4
				_hint()]])
			return true
		7:
			main.hud.show_dialog("Uzi · GNG Stüdyo", "Dün gece yanımda durdun. Şu üst ve tişört benden. İstediğin zaman uğra; burada kapın açık.", [["Eyvallah kardeşim.", func():
				for id in ["gng015_ust", "gng001_siyah"]:
					Game.add_item(id, 1, true)
				if full():
					Game.flags["demo_story_step"] = FULL_DONE
					Game.flags["concert_vip_pass"] = true
					Game.add_money(500, "Uzi'den")
					main.hud.show_notify("Yan hikâye tamamlandı: Uzi. VIP listesinde kalıcı olarak varsın.")
				else:
					Game.flags["demo_story_step"] = 8
					main.phone.send("Kara Cemil", "Hemen ocağa gel. Konuşmamız lazım.")
				_hint()]])
			return true
	return false

func interact_cemil() -> bool:
	return false
	# v0.27.3: Uzi yan hikâyesi kaldırıldı
	if full(): return false
	if step() == 8:
		Game.flags["demo_story_step"] = 9
		_show_cemil_body()
		main.hud.show_dialog("Hırt Çay Ocağı", "Cemil yerde yatıyor. Omzundan vurulmuş; etraf sessiz. Kimin yaptığını bilmiyorsun.", [["Cemil!", func():
			main.hud.show_dialog("DEMO SONU", "Cemil vuruldu. Bunun hesabı ve hikâyenin devamı tam sürümde.", [["Kapat", Callable()]])]])
		_hint()
		return true
	if step() == 9:
		main.hud.show_dialog("DEMO SONU", "Cemil vuruldu. Bunun hesabı ve hikâyenin devamı tam sürümde.", [["Devamı tam sürümde", Callable()]])
		return true
	return false

func _show_cemil_body() -> void :
	if is_instance_valid(_cemil_body): return
	_cemil_body = HumanModel.new()
	main.add_child(_cemil_body)
	_cemil_body.setup_appearance({"top": Color(0.11, 0.11, 0.14), "bottom": Color(0.08, 0.08, 0.1), "hair": "short", "beard": true})
	_cemil_body.global_position = main.world.points["cemil"] + Vector3(1.7, 0.22, 1.0)
	_cemil_body.rotation.z = PI * 0.5
	var stain: = MeshInstance3D.new()
	var puddle: = SphereMesh.new()
	puddle.radius = 0.9
	puddle.height = 0.04
	stain.mesh = puddle
	var blood: = StandardMaterial3D.new()
	blood.albedo_color = Color(0.24, 0.015, 0.02)
	blood.roughness = 0.35
	stain.material_override = blood
	main.add_child(stain)
	stain.global_position = _cemil_body.global_position + Vector3(0.2, -0.16, 0)

func tick(delta: float) -> void :
	return
	# v0.27.3: Uzi yan hikâyesi kaldırıldı
	if main.player == null: return
	if uzi_ia != null and is_instance_valid(uzi_ia):
		uzi_ia.enabled = step() == 3 or not full()
	if full() and step() == 0:
		_tick -= delta
		if _tick <= 0.0:
			_tick = 2.0
			if main.missions.stage() >= 4 and main._started:
				start()
		return
	if step() == 0 or step() >= FULL_DONE: return
	if step() == 9:
		_show_cemil_body()
		return
	_tick -= delta
	if _tick > 0.0: return
	_tick = 0.8
	if full():
		_hint()
	var p: Vector3 = main.player.global_position
	match step():
		1:
			if p.distance_to(_street()) < 15.0:
				Game.flags["demo_story_step"] = 2
				_spawn_attackers()
				main.hud.show_dialog("Arka Mahalle", "Üç kişi Uzi'nin yolunu kesmiş. Uzi seni görünce yardım istiyor!", [["Uzi'ye yardım et", Callable()]])
				_hint()
		2:
			_show_street_uzi()
			if enemies.is_empty() and p.distance_to(_street()) < 24.0:
				_spawn_attackers()
			if enemies.size() == 3 and enemies.all( func(g): return not is_instance_valid(g) or g.is_neutralized()):
				Game.flags["demo_story_step"] = 3
				main.hud.show_notify("Uzi güvende. Yanına gidip konuş.")
				_hint()
		3:
			_show_street_uzi()
		4:
			if is_instance_valid(_street_uzi):
				_street_uzi.queue_free()
				var sn: NPC = main.npc_by_id("sgenc_5")
				if sn != null: sn.visible = true
			if main.concert.is_concert_time() and p.distance_to(main.world.points["konser_giris"]) < 22.0:
				Game.flags["concert_ticket_day"] = Game.day
				Game.flags["demo_story_concert_day"] = Game.day
				Game.flags["demo_story_step"] = 5
				main.hud.show_dialog("VIP Giriş", "Uzi seni VIP listesine yazmış. Güvenlik biletini okutup seni salona alıyor.", [["Konsere gir", Callable()]])
				_hint()
		5:
			# VIP salonundaki Uzi yalnız oyuncu sahne arkasına girince görünür; yoksa sahnede kalır
			if not _vip_met() and main.world.points.has("konser_vip_host") and main.concert._in_backstage(p):
				_show_vip_uzi()
				var up: Vector3 = main.world.points["konser_vip_host"]
				if p.distance_to(up) < 3.6 and not main.hud.dialog_open():
					main.hud.show_dialog("Uzi · VIP", "Geldin mi kardeşim! Sokakta yanımda durdun, bu gece de benim misafirimsin. Bardan ne istersen benden; konserden sonra çıkışta buluşalım.", [["Eyvallah, iyi konserler.", func():
						Game.flags["demo_vip_met_day"] = Game.day
						main.hud.show_notify("Uzi sahneye döndü. VIP barında içkiler ikram.")
						_hide_vip_uzi()
						_hint()]])
			elif not _vip_met():
				_hide_vip_uzi()
			if Game.day_time >= 23.0 and p.distance_to(main.world.points["konser_giris"]) < 22.0:
				_hide_vip_uzi()
				Game.flags["demo_story_step"] = 6
				_show_exit_cast()
				main.hud.show_dialog("Konser Çıkışı", _rival()[1], [["Uzi'yle ayrıl", func():
					if is_instance_valid(_necmi_car):
						var ride: = create_tween()
						ride.tween_property(_necmi_car, "global_position", _necmi_car.global_position + Vector3(0, 0, 42), 4.0)
					if is_instance_valid(_exit_cast): _exit_cast.queue_free()]])
				_hint()
		6:
			if Game.day > int(Game.flags.get("demo_story_concert_day", Game.day)):
				Game.flags["demo_story_step"] = 7
				main.phone.send("Uzi", "Dün gece için sağ ol kardeşim. Stüdyoya uğra; sana birkaç GNG kıyafet ayırdım.")
				_hint()

func _vip_met() -> bool:
	return Game.flags.has("demo_vip_met_day")

## Sahne arkasındaki VIP salonunda Uzi (o sırada sahnedeki Uzi gizlenir: sahne arası)
func _show_vip_uzi() -> void :
	if is_instance_valid(_vip_uzi): return
	var npc: NPC = main.npc_by_id("sgenc_5")
	_vip_uzi = HumanModel.new()
	main.add_child(_vip_uzi)
	if npc != null and npc.model != null:
		_vip_uzi.setup_appearance(npc.model.look.duplicate(true))
	else:
		_vip_uzi.setup_appearance({"top": Color(0.035, 0.035, 0.04), "bottom": Color(0.06, 0.06, 0.07), "hair": "uzi_soft_curls", "beard": true})
	_vip_uzi.global_position = main.world.points["konser_vip_host"]
	_vip_uzi.rotation.y = PI * 0.5
	_vip_uzi.set_pose("talk")
	if main.concert and main.concert._performer:
		main.concert._performer.visible = false

func _hide_vip_uzi() -> void :
	if is_instance_valid(_vip_uzi):
		_vip_uzi.queue_free()
	_vip_uzi = null
	if main.concert and main.concert._performer:
		main.concert._performer.visible = main.concert.is_concert_time()

func _spawn_attackers() -> void :
	_show_street_uzi()
	for i in 3:
		var pos: = _street() + Vector3((i - 1) * 2.5, 0, -3)
		var g: GangMember = main.territory.spawn_member("Çarşıbaşı", pos, true, "sopa", "kartal")
		g.set_meta("demo_uzi_gasp", true)
		enemies.append(g)

func _show_exit_cast() -> void :
	if is_instance_valid(_exit_cast): return
	var gate: Vector3 = main.world.points["konser_giris"]
	_exit_cast = Node3D.new()
	main.add_child(_exit_cast)
	for i in 4:
		var actor: = HumanModel.new()
		_exit_cast.add_child(actor)
		actor.setup_appearance({"top": Color(0.08, 0.08, 0.1) if i < 3 else Color(0.04, 0.04, 0.05), 
			"bottom": Color(0.06, 0.06, 0.07), "hair": "short" if i < 3 else "uzi_soft_curls", "beard": true})
		actor.global_position = gate + Vector3((i - 1.5) * 2.5, 0, 6 if i < 3 else -1)
		actor.rotation.y = PI
	_necmi_car = Car.new()
	_necmi_car.setup("mission", Color(0.08, 0.09, 0.11), _rival()[2], "bavyera")
	main.add_child(_necmi_car)
	_necmi_car.global_position = gate + Vector3(8, 0, 11)
