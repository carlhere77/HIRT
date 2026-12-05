class_name IndoorPerson
extends Node3D




var pid: = ""
var display_name: = ""
var model: HumanModel
var bubble: Label3D
var interact: Interactable
var player: Node3D
var spots: Dictionary = {}
var schedule: Array = []
var current: = ""
var mumbles: Array = []
var _mumble_t: = 0.0
var _route_i: = 0
var _walk_v: = 0.0
var _talk_hold: = 0.0
var ext_hv: = -1.0      # v0.89.0: ≥0 ise kişiyi dışarıdan bir yapay zekâ yürütüyor (Deli Balmis); rota/yaw dönüşü atlanır
signal said(who: IndoorPerson, text: String)

func setup(id: String, nm: String, look: Dictionary, p_spots: Dictionary, p_sched: Array) -> void :
	pid = id
	display_name = nm
	spots = p_spots
	schedule = p_sched
	model = HumanModel.new()
	add_child(model)
	model.setup_appearance(look)
	_mumble_t = randf_range(8.0, 20.0)

func _ready() -> void :
	bubble = Label3D.new()
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.font_size = 30
	bubble.pixel_size = 0.0072
	bubble.outline_size = 10
	bubble.position = Vector3(0, 2.25 * float(model.look.get("height", 1.0)) + 0.15, 0)
	bubble.modulate = Color(1, 1, 1, 0)
	bubble.visible = false
	bubble.width = 380
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(bubble)
	var cs: = StaticBody3D.new()
	cs.collision_layer = 1 << 3
	cs.collision_mask = 0
	var shape: = CollisionShape3D.new()
	var cap: = CapsuleShape3D.new()
	cap.radius = 0.25
	cap.height = 1.6 * float(model.look.get("height", 1.0))
	shape.shape = cap
	shape.position = Vector3(0, cap.height * 0.5, 0)
	cs.add_child(shape)
	add_child(cs)

func _spot_for(hour: float) -> String:
	var name: = "away"
	if schedule.is_empty():
		return name
	name = schedule[schedule.size() - 1][1]
	for item in schedule:
		if hour >= float(item[0]):
			name = item[1]
	return name


func update_schedule(hour: float, force: bool = false) -> void :
	var s: = _spot_for(hour)
	if s == current and not force:
		return
	current = s
	if s == "away" or not spots.has(s):
		visible = false
		if interact:
			interact.enabled = false
		_set_collision(false)
		return
	var sp: Dictionary = spots[s]
	visible = true
	_set_collision(true)
	if interact:
		interact.enabled = true
	global_position = sp["pos"]
	model.rotation.y = float(sp.get("yaw", 0.0))
	model.set_pose(str(sp.get("pose", "")))
	_route_i = 0

func _set_collision(on: bool) -> void :
	for c in get_children():
		if c is StaticBody3D:
			c.collision_layer = (1 << 3) if on else 0

func is_present() -> bool:
	return visible and current != "away"

func say(text: String, dur: float = 3.5) -> void :
	if Engine.has_meta("hirt_trailer"):
		return
	# v0.69.0: sinematik sırasında arka plandaki kişilerin konuşma balonu çıkmaz (oyuncunun yüzüne biniyordu)
	var mn: Node = get_tree().current_scene if is_inside_tree() else null
	if mn != null and mn.get("intro") != null and mn.intro.active:
		return
	if mn != null and mn.get("cutscene") != null and mn.cutscene.active:
		return
	bubble.text = text
	bubble.modulate = Color(1, 1, 1, 1)
	bubble.visible = true
	var tw: = bubble.create_tween()
	tw.tween_interval(dur)
	tw.tween_property(bubble, "modulate:a", 0.0, 0.5)
	tw.tween_callback( func(): if bubble.modulate.a < 0.05: bubble.visible = false)
	model.talk(minf(dur, 2.5))
	if is_inside_tree():
		Sfx.babble_at(global_position, self, model.look.get("gender", "m") == "f")
	said.emit(self, text)


func face_player(hold: float = 4.0) -> void :
	_talk_hold = hold
	if player:
		var to: = player.global_position - global_position
		model.rotation.y = atan2(to.x, to.z)
	var sp: Dictionary = spots.get(current, {})
	if str(sp.get("pose", "")) in ["", "cook"]:
		model.set_pose("talk", hold)

func _process(delta: float) -> void :
	if not visible or player == null:
		return
	var d: = global_position.distance_to(player.global_position)
	if d > 22.0:
		return
	var sp: Dictionary = spots.get(current, {})
	var hv: = 0.0

	var route: Array = sp.get("route", [])
	if ext_hv >= 0.0:
		route = []
		hv = ext_hv
	if not route.is_empty() and _talk_hold <= 0.0:
		var tgt: Vector3 = route[_route_i % route.size()]
		var to: = tgt - global_position
		to.y = 0
		if to.length() < 0.2:
			_route_i += 1
			_walk_v = 0.0
		else:
			_walk_v = move_toward(_walk_v, 1.1, delta * 2.0)
			global_position += to.normalized() * minf(_walk_v * delta, to.length())
			model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), minf(1.0, delta * 6.0))
			hv = _walk_v
	if _talk_hold > 0.0:
		_talk_hold -= delta
		if _talk_hold <= 0.0 and sp.has("yaw") and route.is_empty() and ext_hv < 0.0:
			model.rotation.y = float(sp["yaw"])
			model.set_pose(str(sp.get("pose", "")))
	if d < 3.5:
		model.look_at_point(player.global_position + Vector3(0, 1.55, 0))
	else:
		model.look_at_point(null)
	_mumble_t -= delta
	if _mumble_t <= 0.0:
		_mumble_t = randf_range(14.0, 30.0)
		if not mumbles.is_empty() and d < 10.0:
			say(mumbles.pick_random(), 3.0)
	model.animate(hv, delta)
