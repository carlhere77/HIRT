class_name CarSeats
extends RefCounted
## v0.46.0: araçtaki sürücü ve yolcular görünür.
## Oyuncunun / ekip üyesinin görsel modeli (HumanModel) araç içindeki koltuk düğümüne taşınır; araçla birlikte
## kusursuz hareket eder (fizik ara değerlemesi araçtan gelir). İnince model sahibine geri döner.
## Sürücü "drive" pozunda direksiyonu iki eliyle tutar, yolcular "sit" pozunda oturur.

## Modeli koltuğa oturt. idx: 0 sürücü, 1 ön yolcu, 2–3 arka. Koltuk yoksa false döner.
static func seat(car: Node3D, model: Node3D, idx: int) -> bool:
	if car == null or model == null or not is_instance_valid(car) or not is_instance_valid(model):
		return false
	var sp: Dictionary = CarModels.seat_points(str(car.get("model_id")))
	var seats: Array = sp["seats"]
	if idx < 0 or idx >= seats.size():
		return false
	if model.has_meta("seat_home"):
		unseat(model)
	var anchor: = Node3D.new()
	anchor.name = "Koltuk%d" % idx
	anchor.position = seats[idx]
	anchor.rotation.y = PI
	_host(car).add_child(anchor)   # v0.51.0: gövdeye bağlı — gövde yüksekliğine oturur, yalpalayınca birlikte sallanır
	model.set_meta("seat_home", model.get_parent())
	model.set_meta("seat_xf", model.transform)
	model.set_meta("seat_anchor", anchor)
	model.set_meta("seat_pose", model.get("pose"))
	model.reparent(anchor, false)
	model.transform = Transform3D.IDENTITY
	model.scale = Vector3.ONE * CarModels.seat_scale(CarModels.def(str(car.get("model_id"))))
	model.visible = true
	if model.has_method("set_in_car"):
		model.set_in_car(true)
	if model.has_method("set_pose"):
		model.set_pose("drive" if idx == 0 else "ride")
	if model.has_method("look_at_point"):
		model.look_at_point(null)
	return true

## Koltukların bağlandığı düğüm: aracın gövdesi (Govde) varsa o, yoksa aracın kendisi
static func _host(car: Node3D) -> Node3D:
	var b: Variant = car.get("_body")
	if b is Node3D and is_instance_valid(b):
		return b
	return car

## Modeli sahibine geri ver (araç inişinde ya da araç yok olmadan önce)
static func unseat(model: Node3D) -> void:
	if model == null or not is_instance_valid(model) or not model.has_meta("seat_home"):
		return
	var home: Node = model.get_meta("seat_home")
	var xf: Transform3D = model.get_meta("seat_xf")
	var anchor: Node = model.get_meta("seat_anchor")
	model.remove_meta("seat_home")
	model.remove_meta("seat_xf")
	model.remove_meta("seat_anchor")
	var prev_pose: String = str(model.get_meta("seat_pose", ""))
	model.remove_meta("seat_pose")
	if model.has_method("set_in_car"):
		model.set_in_car(false)
	if home != null and is_instance_valid(home):
		model.reparent(home, false)
		model.transform = xf
	if model.has_method("set_pose") and prev_pose in ["drive", "sit"]:
		model.set_pose("")
	elif model.has_method("set_pose"):
		model.set_pose("")
	if anchor != null and is_instance_valid(anchor):
		anchor.name = "_bos"
		anchor.queue_free()

static func is_seated(model: Node3D) -> bool:
	return model != null and is_instance_valid(model) and model.has_meta("seat_home")

## Araçtaki boş koltuk (sürücü hariç)
static func free_seat(car: Node3D) -> int:
	var sp: Dictionary = CarModels.seat_points(str(car.get("model_id")))
	for i in range(1, sp["seats"].size()):
		if _host(car).get_node_or_null("Koltuk%d" % i) == null:
			return i
	return -1

## Araç yok edilmeden önce içindeki bütün modelleri sahiplerine geri ver
static func release_all(car: Node3D) -> void:
	if car == null or not is_instance_valid(car):
		return
	for ch in _host(car).get_children():
		if ch is Node3D and str(ch.name).begins_with("Koltuk"):
			for m in ch.get_children():
				if m.has_meta("seat_home"):
					unseat(m)
