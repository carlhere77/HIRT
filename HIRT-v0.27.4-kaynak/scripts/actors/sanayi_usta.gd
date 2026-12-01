class_name SanayiUsta
extends Node3D









var usta_name: = "Usta"
var kind: = ""
var model: HumanModel
var bubble: Label3D
var interact: Interactable
var player: Node3D
var planner: Callable
var steps: Array = []
var si: = 0
var st: = 0.0
var _act_t: = 0.0
var carrying: Node3D = null
var carry_off: = Vector3(0, 0, 0)
var _say_cd: = 0.0
var talking: = false
var supervising: = false
var tips: Array = []
var work_lines: Array = []
var avoid_rect: = Rect2()
var _via: = Vector3.INF
signal said(who: Node3D, text: String)
const HIRT_SELAM: = ["Hırt ekibi burada abi!", "Sanayi senin arkanda, unutma.", "Bir işin olursa sanayiye gel, ekip toplanır.", 
	"Biz bir ekibiz abi; sen, biz, bütün sanayi.", "Çakallar sanayiye adım atamaz, Hırt ekibi var."]

func setup(nm: String, k: String, look: Dictionary) -> void :
	usta_name = nm
	kind = k
	model = HumanModel.new()
	add_child(model)
	model.setup_appearance(look)
	_say_cd = randf_range(6.0, 14.0)

func _ready() -> void :
	bubble = Label3D.new()
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.font_size = 28
	bubble.pixel_size = 0.007
	bubble.outline_size = 9
	bubble.position = Vector3(0, 2.3, 0)
	bubble.modulate = Color(1, 1, 1, 0)
	bubble.visible = false
	bubble.width = 360
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.visibility_range_begin = 3.0
	bubble.visibility_range_end = 30.0
	add_child(bubble)
	var cs: = StaticBody3D.new()
	cs.collision_layer = 1 << 3
	cs.collision_mask = 0
	var shape: = CollisionShape3D.new()
	var cap: = CapsuleShape3D.new()
	cap.radius = 0.25
	cap.height = 1.7
	shape.shape = cap
	shape.position = Vector3(0, 0.85, 0)
	cs.add_child(shape)
	add_child(cs)

func say(text: String, dur: float = 2.6) -> void :
	bubble.text = text
	bubble.modulate = Color(1, 1, 1, 1)
	bubble.visible = true
	var tw: = bubble.create_tween()
	tw.tween_interval(dur)
	tw.tween_property(bubble, "modulate:a", 0.0, 0.4)
	tw.tween_callback( func(): if bubble.modulate.a < 0.05: bubble.visible = false)
	model.talk(minf(dur, 2.0))
	said.emit(self, text)


func drop_work() -> void :
	carrying = null
	_sync_carry()
	if model:
		model.set_weapon("")
	steps = []
	si = 0
	st = 0.0
	_via = Vector3.INF
	model.crouch = false
	model.set_pose("")


func interrupt(new_steps: Array) -> void :
	drop_work()
	steps = new_steps
	si = 0
	_enter()

func cur_step() -> Dictionary:
	return steps[si] if si < steps.size() else {}


var _last_carry: Node3D = null
func _sync_carry() -> void :
	if carrying == _last_carry:
		return
	if _last_carry != null and is_instance_valid(_last_carry) and _last_carry.has_meta("as_tool"):
		_last_carry.visible = true
		model.set_weapon("")
	if carrying != null and is_instance_valid(carrying) and carrying.has_meta("as_tool"):
		carrying.visible = false
		model.set_weapon(str(carrying.get_meta("as_tool")))
	elif carrying != null:
		model.set_weapon("")
	_last_carry = carrying


func work(delta: float, near: bool) -> void :
	_sync_carry()
	if talking:
		if player:
			_face_to(player.global_position, delta * 6.0)
		model.animate(0.0, delta)
		return
	if supervising:
		if player:
			_face_to(player.global_position, delta * 5.0)
		model.crouch = false
		model.animate(0.0, delta)
		_say_cd -= delta
		if _say_cd <= 0.0 and not tips.is_empty():
			_say_cd = randf_range(7.0, 11.0)
			say(tips.pick_random(), 2.4)
		return
	if steps.is_empty() or si >= steps.size():
		steps = planner.call() if planner.is_valid() else []
		si = 0
		st = 0.0
		_enter()
		if steps.is_empty():
			return
	var s: Dictionary = steps[si]
	st += delta
	var spd: = 0.0
	if s.has("go"):
		var goal: Vector3 = s["go"] if _via == Vector3.INF else _via
		var to: Vector3 = goal - global_position
		to.y = 0
		var d: = to.length()
		if d < 0.12 or st > 12.0:
			if _via != Vector3.INF and st <= 12.0:
				_via = Vector3.INF
			else:
				_next()
		else:
			var v: = minf(1.35, d * 3.0)
			global_position += to / d * v * delta
			_face_to(goal, delta * 8.0)
			spd = v
	elif s.has("face"):
		_face_to(s["face"], delta * 8.0)
		if st > 0.35:
			_next()
	elif s.has("do"):
		if s.has("look"):
			_face_to(s["look"], delta * 6.0)
		if s.has("every") and s.has("act"):
			_act_t -= delta
			if _act_t <= 0.0:
				_act_t = float(s["every"])
				model.play_action(str(s["act"]), minf(0.45, float(s["every"]) * 0.8))
				if s.has("snd") and near:
					Sfx.play_at(str(s["snd"]), global_position + Vector3(0, 1.0, 0), self, float(s.get("vol", -8.0)), randf_range(0.9, 1.15))
		if s.has("tick"):
			(s["tick"] as Callable).call(delta, clampf(st / float(s["t"]), 0.0, 1.0))
		if st >= float(s["t"]):
			_next()
	if carrying != null and is_instance_valid(carrying):
		var hand: Vector3 = global_position + Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)) * 0.45 + Vector3(0, 1.0, 0)
		carrying.global_position = hand + carry_off
	if near:
		model.animate(spd, delta)
		_say_cd -= delta
		if _say_cd <= 0.0 and not work_lines.is_empty():
			_say_cd = randf_range(14.0, 26.0)
			if player and global_position.distance_to(player.global_position) < 9.0:
				# v0.86.0: sanayi = Hırt ekibi. Arada bir ekip selamı.
				say(HIRT_SELAM.pick_random() if randf() < 0.3 else work_lines.pick_random())

func _face_to(p: Vector3, k: float) -> void :
	var to: = p - global_position
	to.y = 0
	if to.length() > 0.05:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), minf(1.0, k))

func _enter() -> void :
	if si >= steps.size():
		return
	var s: Dictionary = steps[si]
	st = 0.0
	_act_t = 0.0
	if s.has("do"):
		model.set_pose(str(s["do"]))
		model.crouch = bool(s.get("crouch", false))

		model.set_weapon("" if carrying != null else str(s.get("tool", "")))
		if s.has("start"):
			(s["start"] as Callable).call()
		if s.has("say") and randf() < 0.5:
			say(str(s["say"]), 2.2)
	else:
		model.crouch = false
		if model.pose != "" and model.pose != "talk":
			model.set_pose("")
		if carrying != null or s.has("tool"):
			model.set_weapon(_hand_tool(s))
		_via = Vector3.INF
		if s.has("go") and avoid_rect.size != Vector2.ZERO:
			_via = _detour(global_position, s["go"])


func _hand_tool(s: Dictionary) -> String:
	if carrying != null and is_instance_valid(carrying):
		return str(carrying.get_meta("as_tool", ""))
	return str(s.get("tool", ""))

func _detour(a: Vector3, b: Vector3) -> Vector3:
	var r: = avoid_rect
	var a2: = Vector2(a.x, a.z)
	var b2: = Vector2(b.x, b.z)
	var hits: = false
	for k in 9:
		if r.has_point(a2.lerp(b2, (k + 0.5) / 9.0)):
			hits = true
			break
	if not hits:
		return Vector3.INF
	var g: = r.grow(0.45)
	var corners: = [g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)]
	var best: = Vector2.ZERO
	var bd: = INF
	for c in corners:
		var dd: float = a2.distance_to(c) + c.distance_to(b2)
		if dd < bd:
			bd = dd
			best = c
	return Vector3(best.x, 0, best.y)

func _next() -> void :
	var s: Dictionary = steps[si]
	if s.has("do"):
		model.crouch = false
		model.set_pose("")
		if s.has("end"):
			(s["end"] as Callable).call()
	si += 1
	_enter()
