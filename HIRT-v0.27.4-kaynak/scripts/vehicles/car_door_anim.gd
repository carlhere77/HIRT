class_name CarDoorAnim
extends RefCounted
## v0.65: sinematik araç biniş/iniş animasyonu — kapı GERÇEKTEN döner (menteşeli kapı paneli), karakter ışınlanmaz.
## Biniş: kapıya yaklaş → kola uzan → kapı açılır → gövde döner → oturarak içeri kayar (bacaklar önce) → kapı kapanır.
## İniş: kapı açılır → bacaklar önce dışarı → ayağa kalk → adım at → kapı kapanır.
## Araç modelleri tek parça gövde olduğu için kapı, gövde yüzeyine 2 cm bindirilmiş menteşeli panel olarak eklenir
## (gövdede kapı boşluğu oyulmuş değil; açılan panel görünür, arkasında gövde duvarı kalır).

const OPEN_ANGLE: = 1.15

static func _wait(car: Node, sec: float) -> void :
	await car.get_tree().create_timer(sec).timeout

## Kapı paneli: menteşe düğümü döner. side: -1 sol (sürücü), +1 sağ.
static func door_for(car: Node3D, idx: int) -> Node3D:
	var host: Node3D = CarSeats._host(car)
	var nm: = "KapiPanel%d" % idx
	var ex: = host.get_node_or_null(nm)
	if ex != null:
		return ex
	var id: = str(car.get("model_id"))
	var d: = CarModels.def(id)
	var sp: = CarModels.seat_points(id)
	var seat: Vector3 = sp["seats"][idx]
	var side: float = signf(seat.x) if absf(seat.x) > 0.01 else -1.0
	var W: float = d["W"]
	var gc: float = d["gc"]
	var belt: float = float(d["belt"][2][1])
	var len: = 1.0
	var hinge: = Node3D.new()
	hinge.name = nm
	hinge.position = Vector3(side * (W * 0.5 + 0.015), gc + 0.3, seat.z - len * 0.5 - 0.1)
	hinge.set_meta("side", side)
	host.add_child(hinge)
	var col: Color = car.get("body_color") if car.get("body_color") is Color else Color(0.1, 0.1, 0.12)
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = 0.6
	m.roughness = 0.3
	var panel: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(0.05, maxf(0.3, belt - gc - 0.35), len)
	panel.mesh = bm
	panel.material_override = m
	panel.position = Vector3(0, bm.size.y * 0.5, len * 0.5)
	hinge.add_child(panel)
	var gm: = StandardMaterial3D.new()
	gm.albedo_color = Color(0.12, 0.16, 0.2, 0.55)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.roughness = 0.05
	var win: = MeshInstance3D.new()
	var wm: = BoxMesh.new()
	wm.size = Vector3(0.04, 0.34, len * 0.82)
	win.mesh = wm
	win.material_override = gm
	win.position = Vector3(0, bm.size.y + 0.17, len * 0.5)
	hinge.add_child(win)
	return hinge

static func _swing(car: Node, hinge: Node3D, to_open: bool, sec: float) -> void :
	var side: float = float(hinge.get_meta("side", -1.0))
	var a1: float = side * OPEN_ANGLE if to_open else 0.0
	var tw: = car.create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(hinge, "rotation:y", a1, sec)
	await tw.finished

static func _move(car: Node, n: Node3D, to: Vector3, sec: float) -> void :
	var tw: = car.create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(n, "global_position", to, sec)
	await tw.finished

## Dışarıdaki bir HumanModel'i arabaya bindirir. `walker` modelin sahibi (NPC/Player) olabilir; null ise model taşınır.
static func enter(car: Node3D, model: Node3D, idx: int = 0, owner_node: Node3D = null) -> void :
	if car == null or model == null or not is_instance_valid(car) or not is_instance_valid(model):
		return
	var sp: = CarModels.seat_points(str(car.get("model_id")))
	var seat_l: Vector3 = sp["seats"][idx]
	var side: float = signf(seat_l.x) if absf(seat_l.x) > 0.01 else -1.0
	var door: = door_for(car, idx)
	var host: Node3D = CarSeats._host(car)
	var out_l: = Vector3(side * 1.25, 0.0, seat_l.z - 0.35)
	var out_w: Vector3 = host.to_global(out_l)
	out_w.y = car.global_position.y
	var body: Node3D = owner_node if owner_node != null else model
	if body.global_position.distance_to(out_w) < 9.0:
		await _move(car, body, out_w, 0.5)   # kapıya yürüyerek gelir (ışınlanma yok)
	else:
		body.global_position = out_w
	var face_car: = atan2(-(car.global_transform.basis.x * side).x, -(car.global_transform.basis.x * side).z)
	model.rotation.y = face_car
	model.set_pose("")
	# 1) kola uzan, kapıyı aç
	model.set_pose("reach", 0.7)
	await _wait(car, 0.35)
	_swing(car, door, true, 0.6)
	await _wait(car, 0.6)
	# 2) gövdeyi döndür, oturarak içeri kay
	model.set_pose("sit")
	var mid_l: = Vector3(side * 0.62, 0.0, seat_l.z)
	var mid_w: Vector3 = host.to_global(mid_l)
	mid_w.y = out_w.y
	await _move(car, body, mid_w, 0.45)
	var in_w: Vector3 = host.to_global(Vector3(seat_l.x, 0.0, seat_l.z))
	in_w.y = out_w.y
	await _move(car, body, in_w, 0.35)
	# 3) koltuğa otur (model araca taşınır), kapıyı kapat
	CarSeats.seat(car, model, idx)
	await _swing(car, door, false, 0.5)

## Koltuktaki modeli arabadan indirir: kapı açılır, bacaklar önce dışarı, ayağa kalk, adım at, kapı kapanır.
static func exit(car: Node3D, model: Node3D, idx: int = 0, owner_node: Node3D = null) -> void :
	if car == null or model == null or not is_instance_valid(car) or not is_instance_valid(model):
		return
	var sp: = CarModels.seat_points(str(car.get("model_id")))
	var seat_l: Vector3 = sp["seats"][idx]
	var side: float = signf(seat_l.x) if absf(seat_l.x) > 0.01 else -1.0
	var door: = door_for(car, idx)
	var host: Node3D = CarSeats._host(car)
	await _swing(car, door, true, 0.55)
	CarSeats.unseat(model)
	var body: Node3D = owner_node if owner_node != null else model
	var in_w: Vector3 = host.to_global(Vector3(seat_l.x, 0.0, seat_l.z))
	in_w.y = car.global_position.y
	body.global_position = in_w
	model.set_pose("sit")
	var edge_w: Vector3 = host.to_global(Vector3(side * 0.62, 0.0, seat_l.z))
	edge_w.y = in_w.y
	await _move(car, body, edge_w, 0.4)
	model.set_pose("")
	var out_w: Vector3 = host.to_global(Vector3(side * 1.25, 0.0, seat_l.z - 0.2))
	out_w.y = in_w.y
	await _move(car, body, out_w, 0.45)
	await _swing(car, door, false, 0.5)
