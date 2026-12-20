class_name RealEstate
extends Node







var main: Node
var doors: Array = []
var _signs: Array = []
var _door_ia: Array = []

func setup(m: Node) -> void :
	main = m
	var W: WorldBuilder = main.world
	if W.points.has("emlak_pc") and not DemoGate.enabled():
		Interactable.create(main, W.points["emlak_pc"] + Vector3(0, 1.0, 0), 1.5, "Emlak bilgisayarı: ilanları incele", "estate_pc")
	for i in HouseBuilder.SPECS.size():
		var sp: Dictionary = HouseBuilder.SPECS[i]
		var best: Dictionary = {}
		var sign_pos: = Vector3.INF
		var sign_yaw: = 0.0
		if sp.has("dis") and W.points.has("evdis_" + str(sp["dis"])):

			var ed: Dictionary = W.points["evdis_" + str(sp["dis"])]
			best = {"out": ed["out"], "dir": ed["dir"], "facing": 1.0}
			sign_pos = ed["sign"]
			sign_yaw = ed["sign_yaw"]
		else:
			var bd: = INF
			for d in W.doors:
				var dd: float = (d["out"] as Vector3).distance_to(sp["hedef"])
				if dd < bd:
					bd = dd
					best = d
			if best.is_empty():
				best = {"out": sp["hedef"], "facing": 1.0}
			best = best.duplicate()
			best["dir"] = Vector3(0, 0, float(best["facing"]))
		doors.append(best)
		var out: Vector3 = best["out"]
		var dirv: Vector3 = best["dir"]
		var ia: = Interactable.create(main, out + Vector3(0, 1, 0), 1.3, "", "house_door", i)
		_door_ia.append(ia)

		if sign_pos == Vector3.INF:
			var facing: float = best["facing"]
			var facade_z: float = out.z - facing * 1.27
			sign_pos = Vector3(out.x + 1.95, 2.05, facade_z + facing * 0.03)
			sign_yaw = 0.0 if facing > 0 else PI
		var board: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(1.3, 0.5, 0.04)
		board.mesh = bm
		var bmat: = StandardMaterial3D.new()
		bmat.albedo_color = Color(0.85, 0.1, 0.08)
		board.material_override = bmat
		main.add_child(board)
		board.global_position = sign_pos
		board.rotation.y = sign_yaw
		var lbl: = Label3D.new()
		lbl.font_size = 30
		lbl.pixel_size = 0.01
		lbl.outline_size = 4
		lbl.modulate = Color(1, 1, 1)
		lbl.rotation.y = sign_yaw
		main.add_child(lbl)
		lbl.global_position = sign_pos + Basis(Vector3.UP, sign_yaw).z * 0.03
		lbl.set_meta("board", board)
		_signs.append(lbl)

		var P: Dictionary = W.points
		Interactable.create(main, P["house_%d_exit" % i] + Vector3(0, 1, 0), 1.2, "Dışarı çık", "house_exit", i)
		Interactable.create(main, P["house_%d_bed" % i] + Vector3(0, 1, 0), 1.4, "Uyu ve kaydet", "house_bed", i)
		Interactable.create(main, P["house_%d_wardrobe" % i] + Vector3(0, 1, 0), 1.3, "Gardırop", "home_wardrobe")
	refresh()

func owned() -> Array:
	return Game.flags.get("evler", [])

func is_owned(i: int) -> bool:
	return owned().has(HouseBuilder.SPECS[i]["id"])

func refresh() -> void :
	for i in HouseBuilder.SPECS.size():
		var sp: Dictionary = HouseBuilder.SPECS[i]
		var own: = is_owned(i)
		(_door_ia[i] as Interactable).prompt = ("Evine gir: %s" % sp["ad"]) if own else ("SATILIK: %s — %d ₺ (Emlakçı Nihat, Çarşıbaşı)" % [sp["ad"], sp["fiyat"]])
		var l: Label3D = _signs[i]
		l.text = "EVİN" if own else "SATILIK"
		var b: MeshInstance3D = l.get_meta("board")
		(b.material_override as StandardMaterial3D).albedo_color = Color(0.1, 0.5, 0.2) if own else Color(0.85, 0.1, 0.08)

func daily_income() -> int:
	var t: = 0
	for i in HouseBuilder.SPECS.size():
		if is_owned(i):
			t += int(HouseBuilder.SPECS[i]["kira"])
	return t

func on_new_day() -> void :
	var inc: = daily_income()
	if inc > 0:
		Game.add_money(inc, "Ev kira geliri")
		if main.phone:
			main.phone.send("Emlakçı Nihat", "Evlerinin bugünkü kira geliri hesabına geçti: %d ₺. Hayırlı olsun!" % inc, false)


func door(i: int) -> void :
	var sp: Dictionary = HouseBuilder.SPECS[i]
	if not is_owned(i):
		main.hud.show_dialog(str(sp["ad"]), "%s\n\nFiyat: %d ₺   •   Günlük kira geliri: %d ₺\n\nAnahtar Emlakçı Nihat'ta: Çarşıbaşı, Bulvar'ın kuzey sırası (kasabın yanı)." % [sp["desc"], sp["fiyat"], sp["kira"]], [
			["Emlakçıyı haritada işaretle", func():
				main.hud.minimap.waypoint = main.world.shops["emlak"]["door_out"] if main.world.shops.has("emlak") else Vector3.INF
				main.hud.show_notify("Emlakçı haritada işaretlendi.")], 
			["Kapat", Callable()]])
		return
	Sfx.play("door", -6.0)
	var p: Vector3 = main.world.points["house_%d_in" % i]
	main.player.teleport(p, - PI * 0.5)
	main.cam.snap_behind(PI * 0.5)
	main.hud.show_notify("%s — evine hoş geldin." % sp["ad"])

func exit_house(i: int) -> void :
	Sfx.play("door", -6.0)
	var d: Dictionary = doors[i]
	var out: Vector3 = d["out"]
	var dirv: Vector3 = d["dir"]
	var yaw: float = atan2(dirv.x, dirv.z)
	main.player.teleport(out + Vector3(0, 0.2, 0) + dirv * 0.6, yaw)
	main.cam.snap_behind(yaw)

func sleep(i: int) -> void :
	if Game.wanted > 0:
		main.hud.show_dialog("Yatak", "Polis peşindeyken gözüne uyku girmiyor. (Aranma bitince uyuyabilirsin.)", [])
		return
	var wait: float = main.sleep_wait_hours()
	if wait > 0.0:
		var ch: Array = []
		var nap: Array = main.nap_choice(main.world.points["house_%d_in" % i])
		if not nap.is_empty():
			ch.append(nap)
		ch.append_array([["Sadece kaydet", func(): main._save_only(main.world.points["house_%d_in" % i])], ["Vazgeç", Callable()]])
		main.hud.show_dialog("Yatak", "Daha uykun gelmedi. Geceleri yatabilirsin (21:00–06:00) — %d saat %02d dakika sonra." % [int(wait), int(fmod(wait, 1.0) * 60.0)], ch)
		return
	main.hud.show_dialog("Yatak", "Kendi evinde sabaha kadar (07:30) uyuyup oyunu kaydetmek ister misin?", [
		["Uyu ve kaydet", func():
			main.do_sleep()
			Game.stamina = 100.0
			Game.health = 100.0
			Game.stamina_changed.emit(100.0)
			main._place_population()
			var p: Vector3 = main.world.points["house_%d_in" % i]
			Game.save_game(p)
			Game.autosave(p)
			main.hud.show_notify("Kendi evinde dinlendin. Oyun kaydedildi.")], 
		["Vazgeç", Callable()]])


func agent_menu() -> void :
	if DemoGate.enabled():
		main.hud.show_notify(DemoGate.message("Emlakçı Nihat"))
		return
	main.hud.show_dialog("Emlakçı Nihat", "Hoş geldin! Masadaki bilgisayarda bütün ilanlarımız var. Dış cepheyi, salonu, odaları ve fiyatları inceleyebilirsin. Beğendiğin evin tapusunu buradan alırız.", [
		["Bilgisayardan evleri incele", func(): main.computer.open_estate()], 
		["Sonra görüşürüz", Callable()]])

func _offer(i: int) -> void :
	var sp: Dictionary = HouseBuilder.SPECS[i]
	main.hud.show_dialog("Emlakçı Nihat", "%s\nBölge: %s\n\nFiyat: %d ₺   •   Kiraya verirsen günlük %d ₺ getirir.\nİstediğin zaman gidip kalabilirsin; yatağında uyuyup kaydedebilirsin." % [sp["desc"], sp["bolge"], sp["fiyat"], sp["kira"]], [
		["Satın al (%d ₺)" % sp["fiyat"], func(): buy(i)], 
		["Önce yerini göster (haritada işaretle)", func(): _mark(i)], 
		["Geri", func(): agent_menu()]])

func buy(i: int, quiet: bool = false) -> bool:
	if DemoGate.enabled():
		if not quiet:
			main.hud.show_notify(DemoGate.message("Emlakçı Nihat"))
		return false
	var sp: Dictionary = HouseBuilder.SPECS[i]
	if is_owned(i):
		return false
	if not Game.spend(int(sp["fiyat"])):
		if quiet:
			return false
		main.hud.show_dialog("Emlakçı Nihat", "Paran yetmiyor delikanlı. Biraz daha biriktir, ev kaçmaz.", [["Tamam", func(): agent_menu()]])
		return false
	var l: Array = owned().duplicate()
	l.append(sp["id"])
	Game.flags["evler"] = l
	Game.change_rep(2, 3)
	refresh()
	_mark(i)
	if quiet:
		return true
	main.hud.show_dialog("Emlakçı Nihat", "Hayırlı olsun! Tapu senin, anahtarın şurada. %s artık senin.\nYerini haritada işaretledim." % sp["ad"], [])
	return true

func _mark(i: int) -> void :
	var d: Dictionary = doors[i]
	main.hud.minimap.waypoint = d["out"]
	main.hud.show_notify("%s haritada işaretlendi." % HouseBuilder.SPECS[i]["ad"])
