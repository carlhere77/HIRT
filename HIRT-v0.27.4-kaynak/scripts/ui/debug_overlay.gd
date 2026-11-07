class_name DebugOverlay
extends CanvasLayer


var main: Node
var lbl: Label
var _t: = 0.0

func _ready() -> void :
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	lbl = Label.new()
	lbl.position = Vector2(14, 200)
	lbl.add_theme_font_size_override("font_size", 20)
	lbl.add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	lbl.add_theme_constant_override("outline_size", 5)
	add_child(lbl)
	visible = false
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)

func toggle() -> void :
	visible = not visible

func stats() -> Dictionary:
	var vp: = get_viewport().get_viewport_rid()
	var lods: = [0, 0, 0]
	var hidden: = 0
	for n in main.npcs:
		if is_instance_valid(n):
			if n.state == NPC.S.HOME:
				hidden += 1
			else:
				lods[clampi(n.lod, 0, 2)] += 1
	return {
		"fps": Engine.get_frames_per_second(), 
		"frame_ms": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 
		"physics_ms": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 
		"cpu_render_ms": RenderingServer.viewport_get_measured_render_time_cpu(vp), 
		"gpu_ms": RenderingServer.viewport_get_measured_render_time_gpu(vp), 
		"mem_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT), 
		"nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT), 
		"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), 
		"npc_lod": lods, "npc_home": hidden, "cars": main.cars.size(), "officers": main.police.officers.size(), 
	}

func _process(delta: float) -> void :
	if not visible:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.25
	var fps: = Engine.get_frames_per_second()
	lbl.text = "FPS %d" % fps
	lbl.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6) if fps >= 50 else (Color(1.0, 0.9, 0.4) if fps >= 30 else Color(1.0, 0.45, 0.4)))
