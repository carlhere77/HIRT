class_name Bldg
extends RefCounted





const FRAME: = [[Color(0.94, 0.94, 0.93), 0.45, 0.0], [Color(0.36, 0.22, 0.13), 0.6, 0.0], [Color(0.42, 0.43, 0.45), 0.35, 0.6]]

const T: = 3
const FT: = [Color(1, 1, 1), 0.45, -1.0]
const FT_DARK: = [Color(0.85, 0.85, 0.85), 0.5, -1.0]

static func tint(style: int) -> Color:
	var f: Array = FRAME[style]
	return Color(f[0].r, f[0].g, f[0].b, f[2])

static var _tint_mat: ShaderMaterial
static func _tinted(m: ArrayMesh) -> ArrayMesh:
	if _tint_mat == null:
		_tint_mat = ShaderMaterial.new()
		_tint_mat.shader = load("res://shaders/vertex_pbr_tint.gdshader")
	if m.get_surface_count() > 0 and m.surface_get_material(0) == Kit.vc_material():
		m.surface_set_material(0, _tint_mat)
	return m

static func _fr(style: int) -> Array:
	return FT if style == T else FRAME[style]
const SOVE: = [Color(0.95, 0.93, 0.88), 0.85, 0.0]
const MARBLE: = [Color(0.88, 0.87, 0.84), 0.3, 0.0]
const WIN_W: = 1.3
const WIN_H: = 1.45

static var _glass_mat: ShaderMaterial
static var _tile_mat: StandardMaterial3D

static func glass_material() -> ShaderMaterial:
	if _glass_mat == null:
		_glass_mat = ShaderMaterial.new()
		_glass_mat.shader = load("res://shaders/winglass.gdshader")
		_glass_mat.set_shader_parameter("tex", Tex.file_tex("winglass_a"))
		Kit.surf_mats["winglass"] = _glass_mat
	return _glass_mat

static func set_night(energy: float) -> void :
	if _glass_mat != null:
		_glass_mat.set_shader_parameter("night", clampf(energy, 0.0, 3.0))

static func _cell(i: int) -> Rect2:
	return Rect2((i % 2) * 0.5 + 0.004, (i / 2) * 0.5 + 0.004, 0.492, 0.492)




static func window(detail: int) -> ArrayMesh:
	glass_material()
	return _tinted(Kit.cached("win_%d" % detail, func(k: Kit): _window(k, T, detail, false)))


static func window_guard() -> ArrayMesh:
	return Kit.cached("win_guard", func(k: Kit): _guard(k))

static func _guard(k: Kit) -> void :
	var w: = WIN_W
	var h: = WIN_H
	var iron: = [Color(0.12, 0.12, 0.13), 0.5, 0.6]
	k.box(Vector3(w + 0.1, 0.03, 0.03), Vector3(0, h - 0.02, 0.13), iron)
	k.box(Vector3(w + 0.1, 0.03, 0.03), Vector3(0, 0.03, 0.13), iron)
	k.box(Vector3(w + 0.1, 0.025, 0.025), Vector3(0, h * 0.5, 0.13), iron)
	for i in 9:
		k.cyl(0.009, h, Vector3( - w * 0.5 + 0.06 + i * (w - 0.12) / 8.0, h * 0.5, 0.13), iron, 5)
	for sx in [-1.0, 1.0]:
		k.box(Vector3(0.03, 0.03, 0.13), Vector3(sx * (w * 0.5 + 0.03), h - 0.02, 0.065), iron)
		k.box(Vector3(0.03, 0.03, 0.13), Vector3(sx * (w * 0.5 + 0.03), 0.03, 0.065), iron)

static func _window(k: Kit, style: int, detail: int, guard: bool) -> void :
	var fr = _fr(style)
	var w: = WIN_W
	var h: = WIN_H

	k.box(Vector3(w + 0.3, 0.12, 0.035), Vector3(0, h + 0.06, 0.0175), SOVE)
	k.box(Vector3(0.12, h, 0.035), Vector3( - w * 0.5 - 0.06, h * 0.5, 0.0175), SOVE)
	k.box(Vector3(0.12, h, 0.035), Vector3(w * 0.5 + 0.06, h * 0.5, 0.0175), SOVE)

	var rev: = Color(0.25, 0.24, 0.22)
	k.box(Vector3(w, 0.01, 0.06), Vector3(0, h - 0.005, 0.03), rev)
	k.box(Vector3(0.01, h, 0.06), Vector3( - w * 0.5 + 0.005, h * 0.5, 0.03), rev)
	k.box(Vector3(0.01, h, 0.06), Vector3(w * 0.5 - 0.005, h * 0.5, 0.03), rev)

	k.card(w - 0.08, h - 0.08, Vector3(0, 0.04, 0.012), Vector3.ZERO, "winglass", Color.WHITE, _cell(detail % 4))

	var t: = 0.065
	k.box(Vector3(w, t, 0.07), Vector3(0, h - t * 0.5, 0.035), fr)
	k.box(Vector3(w, t, 0.07), Vector3(0, t * 0.5, 0.035), fr)
	k.box(Vector3(t, h, 0.07), Vector3( - w * 0.5 + t * 0.5, h * 0.5, 0.035), fr)
	k.box(Vector3(t, h, 0.07), Vector3(w * 0.5 - t * 0.5, h * 0.5, 0.035), fr)
	k.box(Vector3(0.07, h, 0.075), Vector3(0, h * 0.5, 0.037), fr)

	for sx in [-1.0, 1.0]:
		var cx: float = sx * w * 0.25
		var sw: = w * 0.5 - 0.1
		var sh: = h - 0.14
		k.box(Vector3(sw, 0.04, 0.03), Vector3(cx, h - 0.09, 0.05), fr)
		k.box(Vector3(sw, 0.04, 0.03), Vector3(cx, 0.09, 0.05), fr)
		k.box(Vector3(0.04, sh, 0.03), Vector3(cx - sw * 0.5, h * 0.5, 0.05), fr)
		k.box(Vector3(0.04, sh, 0.03), Vector3(cx + sw * 0.5, h * 0.5, 0.05), fr)
		k.rbox(Vector3(0.018, 0.11, 0.025), Vector3(cx - sx * (sw * 0.5 - 0.03), h * 0.5, 0.075), "alu", 0.3, Vector3.ZERO, 4)

	k.box(Vector3(w + 0.32, 0.045, 0.2), Vector3(0, -0.0225, 0.08), MARBLE)
	k.box(Vector3(w + 0.32, 0.015, 0.02), Vector3(0, -0.05, 0.17), [Color(0.7, 0.69, 0.66), 0.4, 0.0])

	if detail == 0 or detail == 3:
		k.box(Vector3(w + 0.1, 0.22, 0.17), Vector3(0, h + 0.23, 0.085), fr)
		k.box(Vector3(w + 0.1, 0.02, 0.15), Vector3(0, h + 0.115, 0.085), FT_DARK if style == T else [fr[0].darkened(0.15), 0.5, fr[2]])
		if detail == 3:
			var down: = h * 0.42
			var n: = int(down / 0.05)
			for i in n:
				k.box(Vector3(w - 0.02, 0.042, 0.016), Vector3(0, h - 0.025 - i * 0.05, 0.1), fr)
			k.box(Vector3(w - 0.02, 0.03, 0.03), Vector3(0, h - down, 0.1), FT_DARK if style == T else [fr[0].darkened(0.3), 0.5, 0.0])

	if detail == 2 or detail == 4:
		var lc: = [Color(0.22, 0.38, 0.28), 0.65, 0.0] if detail == 2 else [Color(0.4, 0.26, 0.15), 0.65, 0.0]
		for sx in [-1.0, 1.0]:
			var px: float = sx * (w * 0.5 + 0.12 + 0.33)
			k.box(Vector3(0.66, h, 0.025), Vector3(px, h * 0.5, 0.04), [lc[0].darkened(0.2), 0.7, 0.0])
			for i in int(h / 0.09) - 1:
				k.box(Vector3(0.58, 0.05, 0.02), Vector3(px, 0.1 + i * 0.09, 0.06), lc, Vector3(-0.5, 0, 0))

	if detail == 1 or detail == 4:
		for i in 3:
			if i == 1 and detail == 4:
				continue
			k.push(Kit.T(Vector3(-0.45 + i * 0.45, 0.0, 0.1), Vector3.ZERO, Vector3.ONE * 0.75))
			Flora._pot(k, i + detail)
			k.pop()

	if guard:
		var iron: = [Color(0.12, 0.12, 0.13), 0.5, 0.6]
		k.box(Vector3(w + 0.1, 0.03, 0.03), Vector3(0, h - 0.02, 0.13), iron)
		k.box(Vector3(w + 0.1, 0.03, 0.03), Vector3(0, 0.03, 0.13), iron)
		k.box(Vector3(w + 0.1, 0.025, 0.025), Vector3(0, h * 0.5, 0.13), iron)
		for i in 9:
			k.cyl(0.009, h, Vector3( - w * 0.5 + 0.06 + i * (w - 0.12) / 8.0, h * 0.5, 0.13), iron, 5)
		for sx in [-1.0, 1.0]:
			k.box(Vector3(0.03, 0.03, 0.13), Vector3(sx * (w * 0.5 + 0.03), h - 0.02, 0.065), iron)
			k.box(Vector3(0.03, 0.03, 0.13), Vector3(sx * (w * 0.5 + 0.03), 0.03, 0.065), iron)


static func window_far(box: bool) -> ArrayMesh:
	glass_material()
	return _tinted(Kit.cached("winf_%s" % box, func(k: Kit): _window_far(k, box)))

static func _window_far(k: Kit, box: bool) -> void :
	var fr = FT
	var w: = WIN_W
	var h: = WIN_H
	k.card(w - 0.08, h - 0.08, Vector3(0, 0.04, 0.012), Vector3.ZERO, "winglass", Color.WHITE, _cell(0 if box else 1))
	k.box(Vector3(w + 0.3, 0.12, 0.035), Vector3(0, h + 0.06, 0.0175), SOVE)
	k.box(Vector3(w, 0.065, 0.07), Vector3(0, h - 0.0325, 0.035), fr)
	k.box(Vector3(w, 0.065, 0.07), Vector3(0, 0.0325, 0.035), fr)
	k.box(Vector3(0.065, h, 0.07), Vector3( - w * 0.5 + 0.0325, h * 0.5, 0.035), fr)
	k.box(Vector3(0.065, h, 0.07), Vector3(w * 0.5 - 0.0325, h * 0.5, 0.035), fr)
	k.box(Vector3(0.07, h, 0.075), Vector3(0, h * 0.5, 0.037), fr)
	k.box(Vector3(w + 0.32, 0.045, 0.2), Vector3(0, -0.0225, 0.08), MARBLE)
	if box:
		k.box(Vector3(w + 0.1, 0.22, 0.17), Vector3(0, h + 0.23, 0.085), fr)


static func balcony_far(kind: int) -> ArrayMesh:
	glass_material()
	return _tinted(Kit.cached("balcf_%d" % kind, func(k: Kit): _balcony_far(k, kind)))

static func _balcony_far(k: Kit, kind: int) -> void :
	var W: = 3.0
	var D: = 1.25
	var fr = FT
	k.box(Vector3(W, 0.16, D), Vector3(0, -0.08, D * 0.5), [Color(0.86, 0.85, 0.82), 0.85, 0.0])
	k.card(0.78, 2.05, Vector3( - W * 0.5 + 0.75, 0.04, 0.012), Vector3.ZERO, "winglass", Color.WHITE, _cell(1))
	k.card(WIN_W - 0.08, WIN_H - 0.08, Vector3(0.55, 0.99, 0.012), Vector3.ZERO, "winglass", Color.WHITE, _cell(0))
	k.box(Vector3(0.9, 0.07, 0.07), Vector3( - W * 0.5 + 0.75, 2.12, 0.035), fr)
	k.box(Vector3(WIN_W, 0.07, 0.07), Vector3(0.55, 0.95 + WIN_H, 0.035), fr)
	match kind:
		0:
			k.box(Vector3(W, 0.05, 0.05), Vector3(0, 0.98, D - 0.04), [Color(0.16, 0.16, 0.17), 0.45, 0.65])
			k.box(Vector3(W, 0.86, 0.01), Vector3(0, 0.53, D - 0.04), [Color(0.1, 0.1, 0.11), 0.6, 0.4])
			for sx in [-1.0, 1.0]:
				k.box(Vector3(0.01, 0.86, D), Vector3(sx * (W * 0.5 - 0.03), 0.53, D * 0.5), [Color(0.1, 0.1, 0.11), 0.6, 0.4])
		1:
			k.box(Vector3(W, 0.06, 0.07), Vector3(0, 1.0, D - 0.04), [Color(0.75, 0.76, 0.78), 0.3, 0.8])
			k.box(Vector3(W - 0.06, 0.85, 0.012), Vector3(0, 0.5, D - 0.04), "glass")
		2:
			k.box(Vector3(W, 0.95, 0.12), Vector3(0, 0.475, D - 0.06), [Color(0.9, 0.88, 0.83), 0.85, 0.0])
			for sx in [-1.0, 1.0]:
				k.box(Vector3(0.12, 0.95, D - 0.12), Vector3(sx * (W * 0.5 - 0.06), 0.475, D * 0.5 - 0.06), [Color(0.9, 0.88, 0.83), 0.85, 0.0])


static func stair_window() -> ArrayMesh:
	glass_material()
	return Kit.cached("win_stair", func(k: Kit):
		k.box(Vector3(0.9, 0.1, 0.035), Vector3(0, 1.05, 0.0175), SOVE)
		k.card(0.62, 0.92, Vector3(0, 0.04, 0.012), Vector3.ZERO, "winglass", Color(1.15, 1.15, 1.1), Rect2(0.3, 0.05, 0.1, 0.1))
		for b in [[Vector3(0.7, 0.06, 0.07), Vector3(0, 0.97, 0.035)], [Vector3(0.7, 0.06, 0.07), Vector3(0, 0.03, 0.035)], [Vector3(0.06, 1.0, 0.07), Vector3(-0.32, 0.5, 0.035)], [Vector3(0.06, 1.0, 0.07), Vector3(0.32, 0.5, 0.035)], [Vector3(0.62, 0.04, 0.05), Vector3(0, 0.5, 0.04)]]:
			k.box(b[0], b[1], FRAME[0])
		k.box(Vector3(0.9, 0.04, 0.16), Vector3(0, -0.02, 0.07), MARBLE))



static func balcony(kind: int) -> ArrayMesh:
	glass_material()
	return _tinted(Kit.cached("balc_%d" % kind, func(k: Kit): _balcony(k, kind, T)))


static func balcony_extra(extra: int) -> ArrayMesh:
	return Kit.cached("balcx_%d" % extra, func(k: Kit): _balcony_extra(k, extra))

static func _balcony(k: Kit, kind: int, style: int) -> void :
	var W: = 3.0
	var D: = 1.25
	var fr = _fr(style)
	var slab: = [Color(0.86, 0.85, 0.82), 0.85, 0.0]
	k.box(Vector3(W, 0.16, D), Vector3(0, -0.08, D * 0.5), slab)
	k.box(Vector3(W + 0.04, 0.05, 0.05), Vector3(0, -0.14, D - 0.02), [Color(0.7, 0.69, 0.66), 0.8, 0.0])
	k.box(Vector3(W - 0.1, 0.01, D - 0.08), Vector3(0, 0.005, D * 0.5), [Color(0.66, 0.6, 0.55), 0.55, 0.0])

	var dx: = - W * 0.5 + 0.75
	k.card(0.78, 2.05, Vector3(dx, 0.04, 0.012), Vector3.ZERO, "winglass", Color.WHITE, _cell((kind + 1) % 4))
	for b in [[Vector3(0.9, 0.07, 0.07), Vector3(dx, 2.12, 0.035)], [Vector3(0.07, 2.15, 0.07), Vector3(dx - 0.42, 1.07, 0.035)], [Vector3(0.07, 2.15, 0.07), Vector3(dx + 0.42, 1.07, 0.035)], [Vector3(0.8, 0.12, 0.06), Vector3(dx, 0.06, 0.035)], [Vector3(0.8, 0.05, 0.05), Vector3(dx, 1.0, 0.04)]]:
		k.box(b[0], b[1], fr)
	k.rbox(Vector3(0.02, 0.12, 0.03), Vector3(dx + 0.33, 1.05, 0.08), "alu", 0.3, Vector3.ZERO, 4)
	k.push(Kit.T(Vector3(0.55, 0.95, 0.0)))
	_window(k, style, 0, false)
	k.pop()

	var iron: = [Color(0.16, 0.16, 0.17), 0.45, 0.65]
	match kind:
		0:
			k.box(Vector3(W, 0.05, 0.05), Vector3(0, 0.98, D - 0.04), iron)
			k.box(Vector3(W, 0.03, 0.03), Vector3(0, 0.1, D - 0.04), iron)
			for sx in [-1.0, 1.0]:
				k.box(Vector3(0.05, 0.05, D - 0.05), Vector3(sx * (W * 0.5 - 0.03), 0.98, D * 0.5), iron)
				k.box(Vector3(0.03, 0.03, D - 0.05), Vector3(sx * (W * 0.5 - 0.03), 0.1, D * 0.5), iron)
			for i in 24:
				k.box(Vector3(0.016, 0.88, 0.016), Vector3( - W * 0.5 + 0.06 + i * (W - 0.12) / 23.0, 0.54, D - 0.04), iron)
			for i in 9:
				for sx in [-1.0, 1.0]:
					k.box(Vector3(0.016, 0.88, 0.016), Vector3(sx * (W * 0.5 - 0.03), 0.54, 0.12 + i * (D - 0.2) / 8.0), iron)

			k.torus(0.16, 0.012, Vector3(0, 0.55, D - 0.04), iron, 16, 4, Vector3(PI * 0.5, 0, 0))
		1:
			var al: = [Color(0.75, 0.76, 0.78), 0.3, 0.8]
			k.rbox(Vector3(W, 0.06, 0.07), Vector3(0, 1.0, D - 0.04), al, 0.2, Vector3.ZERO, 4)
			for i in 5:
				k.box(Vector3(0.05, 1.0, 0.05), Vector3( - W * 0.5 + 0.03 + i * (W - 0.06) / 4.0, 0.5, D - 0.04), al)
			k.box(Vector3(W - 0.06, 0.85, 0.012), Vector3(0, 0.5, D - 0.04), "glass")
			for sx in [-1.0, 1.0]:
				k.box(Vector3(0.012, 0.85, D - 0.08), Vector3(sx * (W * 0.5 - 0.03), 0.5, D * 0.5), "glass")
				k.rbox(Vector3(0.06, 0.06, D), Vector3(sx * (W * 0.5 - 0.03), 1.0, D * 0.5), al, 0.2, Vector3.ZERO, 4)
		2:
			var pc: = [Color(0.9, 0.88, 0.83), 0.85, 0.0]
			k.box(Vector3(W, 0.95, 0.12), Vector3(0, 0.475, D - 0.06), pc)
			k.box(Vector3(W + 0.06, 0.06, 0.18), Vector3(0, 0.98, D - 0.06), MARBLE)
			for sx in [-1.0, 1.0]:
				k.box(Vector3(0.12, 0.95, D - 0.12), Vector3(sx * (W * 0.5 - 0.06), 0.475, D * 0.5 - 0.06), pc)
				k.box(Vector3(0.18, 0.06, D), Vector3(sx * (W * 0.5 - 0.06), 0.98, D * 0.5), MARBLE)

			for i in 4:
				k.push(Kit.T(Vector3(-1.0 + i * 0.66, 1.01, D - 0.06), Vector3.ZERO, Vector3.ONE * 0.7))
				Flora._pot(k, i)
				k.pop()
static func _balcony_extra(k: Kit, extra: int) -> void :
	var W: = 3.0
	var D: = 1.25
	if extra == 0 or extra == 2:
		for i in 2:
			_chair(k, Vector3(0.3 + i * 0.62, 0, D * 0.45), 0.4 - i * 0.8)
		k.cyl(0.24, 0.02, Vector3(0.6, 0.62, D * 0.62), "white", 16)
		for a in 4:
			k.cyl(0.012, 0.6, Vector3(0.6 + cos(a * PI * 0.5 + 0.7) * 0.16, 0.3, D * 0.62 + sin(a * PI * 0.5 + 0.7) * 0.16), "white", 5)
	if extra == 1 or extra == 3:
		var cr: = [Color(0.85, 0.85, 0.83), 0.35, 0.7]
		k.push(Kit.T(Vector3(0.3, 0, D * 0.5)))
		for sx in [-1.0, 1.0]:
			k.tube([Vector3(sx * 0.35, 0, -0.3), Vector3(sx * 0.35, 0.9, 0.0), Vector3(sx * 0.35, 0, 0.3)], 0.01, cr, 5, false)
		for i in 7:
			k.cyl(0.005, 0.7, Vector3(0, 0.9, -0.15 + i * 0.05), cr, 4, Vector3(0, 0, PI * 0.5))
		var cloth: = [Color(0.85, 0.2, 0.2), Color(0.25, 0.45, 0.8), Color(0.95, 0.95, 0.92), Color(0.95, 0.8, 0.2)]
		for i in 4:
			k.box(Vector3(0.22, 0.4, 0.01), Vector3(-0.24 + i * 0.16, 0.7, -0.12 + (i % 2) * 0.15), [cloth[(i + extra) % 4], 0.95, 0.0], Vector3(0, 0, 0))
		k.pop()
	if extra == 2:
		var cols: = [Color(0.85, 0.15, 0.12), Color(0.95, 0.93, 0.88)]
		for i in 10:
			k.box(Vector3(W / 10.0, 0.012, D + 0.15), Vector3( - W * 0.5 + W / 20.0 + i * W / 10.0, 2.55, (D + 0.15) * 0.5), [cols[i % 2], 0.9, 0.0], Vector3(0.38, 0, 0))
		k.box(Vector3(W, 0.18, 0.012), Vector3(0, 2.0, D + 0.08), [cols[0], 0.9, 0.0])
	if extra == 3:
		_dish(k, Vector3(W * 0.5 - 0.4, 1.0, D + 0.02), 0.32)
		k.cyl(0.13, 0.55, Vector3( - W * 0.5 + 0.3, 0.3, D * 0.5), [Color(0.2, 0.42, 0.25), 0.4, 0.3], 14)
	if extra != 2:
		k.push(Kit.T(Vector3( - W * 0.5 + 0.3, 0, D - 0.35)))
		Flora._pot(k, extra + 1)
		k.pop()

static func _chair(k: Kit, p: Vector3, yaw: float) -> void :
	var pl: = [Color(0.95, 0.95, 0.93), 0.45, 0.0]
	k.push(Kit.T(p, Vector3(0, yaw, 0)))
	k.rbox(Vector3(0.44, 0.04, 0.42), Vector3(0, 0.44, 0), pl, 0.25, Vector3.ZERO, 5)
	k.rbox(Vector3(0.44, 0.38, 0.035), Vector3(0, 0.66, -0.2), pl, 0.25, Vector3(-0.15, 0, 0), 5)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			k.cyl(0.02, 0.44, Vector3(sx * 0.18, 0.22, sz * 0.17), pl, 6, Vector3(sz * 0.06, 0, - sx * 0.06))
		k.box(Vector3(0.03, 0.03, 0.36), Vector3(sx * 0.21, 0.6, -0.02), pl)
	k.pop()

static func _dish(k: Kit, p: Vector3, r: float) -> void :
	var wc: = [Color(0.9, 0.9, 0.88), 0.4, 0.2]
	k.push(Kit.T(p, Vector3(0.35, 0.3, 0)))
	k.lathe([Vector2(0, 0.0), Vector2(r * 0.5, 0.02), Vector2(r, 0.08)], Vector3(0, 0, 0.06), wc, 18, Vector3(PI * 0.5, 0, 0))
	k.lathe([Vector2(r, 0.085), Vector2(r * 0.5, 0.027), Vector2(0, 0.008)], Vector3(0, 0, 0.06), wc, 18, Vector3(PI * 0.5, 0, 0))
	k.torus(r, 0.008, Vector3(0, 0, 0.06 + 0.082), wc, 18, 4, Vector3(PI * 0.5, 0, 0))
	k.tube([Vector3(0, - r * 0.7, 0.12), Vector3(0, - r * 0.2, r * 1.0)], 0.01, wc, 5)
	k.rbox(Vector3(0.05, 0.05, 0.08), Vector3(0, - r * 0.2, r * 1.0), "plastic_black", 0.3, Vector3.ZERO, 4)
	k.pop()
	k.box(Vector3(0.05, 0.05, 0.2), p + Vector3(0, -0.05, -0.08), "steel")


static func ac_unit() -> ArrayMesh:
	return Kit.cached("ac_unit", func(k: Kit):
		var wc: = [Color(0.93, 0.93, 0.91), 0.45, 0.1]
		k.rbox(Vector3(0.82, 0.56, 0.3), Vector3(0, 0.28, 0.2), wc, 0.08, Vector3.ZERO, 6)
		k.cyl(0.21, 0.02, Vector3(-0.12, 0.28, 0.355), "plastic_black", 20, Vector3(PI * 0.5, 0, 0))
		for i in 4:
			k.torus(0.05 + i * 0.045, 0.006, Vector3(-0.12, 0.28, 0.36), "grey", 18, 4, Vector3(PI * 0.5, 0, 0))
		k.box(Vector3(0.006, 0.42, 0.01), Vector3(-0.12, 0.28, 0.365), "grey")
		k.box(Vector3(0.42, 0.006, 0.01), Vector3(-0.12, 0.28, 0.365), "grey")
		for i in 6:
			k.box(Vector3(0.14, 0.012, 0.01), Vector3(0.27, 0.1 + i * 0.07, 0.355), "grey")
		for sx in [-1.0, 1.0]:
			k.box(Vector3(0.03, 0.03, 0.42), Vector3(sx * 0.32, -0.015, 0.21), "steel")
			k.box(Vector3(0.03, 0.4, 0.03), Vector3(sx * 0.32, 0.17, 0.015), "steel")
		k.tube([Vector3(0.38, 0.12, 0.15), Vector3(0.48, 0.12, 0.05), Vector3(0.5, -0.8, 0.03)], 0.012, "white", 5, false))

static func sat_dish() -> ArrayMesh:
	return Kit.cached("sat_dish", func(k: Kit):
		k.box(Vector3(0.12, 0.2, 0.02), Vector3(0, 0.1, 0.01), "steel")
		_dish(k, Vector3(0, 0.25, 0.3), 0.4))


static func solar_heater() -> ArrayMesh:
	return Kit.cached("solar", func(k: Kit):
		var fr: = [Color(0.75, 0.76, 0.78), 0.35, 0.8]
		k.push(Kit.T(Vector3(0, 0.25, 0), Vector3(-0.75, 0, 0)))
		for i in 2:
			var x: = -0.52 + i * 1.04
			k.box(Vector3(1.0, 1.9, 0.08), Vector3(x, 0.95, 0), fr)
			k.box(Vector3(0.92, 1.82, 0.01), Vector3(x, 0.95, 0.042), [Color(0.08, 0.12, 0.25), 0.08, 0.5])
			for j in 8:
				k.box(Vector3(0.01, 1.8, 0.004), Vector3(x - 0.4 + j * 0.115, 0.95, 0.048), [Color(0.6, 0.62, 0.66), 0.3, 0.8])
		k.pop()
		k.cyl(0.26, 2.1, Vector3(0, 1.75, -0.85), [Color(0.92, 0.92, 0.9), 0.3, 0.4], 18, Vector3(0, 0, PI * 0.5))
		for sx in [-1.0, 1.0]:
			k.box(Vector3(0.04, 1.6, 0.04), Vector3(sx * 0.95, 0.8, -0.95), "steel")
			k.box(Vector3(0.04, 0.04, 1.4), Vector3(sx * 0.95, 0.03, -0.35), "steel")
			k.tube([Vector3(sx * 0.95, 0.03, 0.4), Vector3(sx * 0.95, 1.55, -0.95)], 0.02, "steel", 5)
		k.tube([Vector3(0.9, 1.6, -0.85), Vector3(1.1, 1.0, -0.6), Vector3(1.1, 0.0, -0.3)], 0.02, "copper", 5, false))

static func water_tank() -> ArrayMesh:
	return Kit.cached("water_tank", func(k: Kit):
		var c: = [Color(0.85, 0.85, 0.82), 0.5, 0.2]
		k.lathe([Vector2(0, 0.25), Vector2(0.6, 0.25), Vector2(0.62, 0.35), Vector2(0.62, 1.35), Vector2(0.6, 1.45), Vector2(0.15, 1.55), Vector2(0, 1.55)], Vector3.ZERO, c, 20)
		for i in 3:
			k.torus(0.625, 0.015, Vector3(0, 0.55 + i * 0.35, 0), c, 20, 4)
		k.cyl(0.12, 0.06, Vector3(0, 1.57, 0), "blue", 12)
		for a in 4:
			k.box(Vector3(0.06, 0.26, 0.06), Vector3(cos(a * PI * 0.5) * 0.45, 0.13, sin(a * PI * 0.5) * 0.45), "steel")
		k.tube([Vector3(0.6, 0.35, 0), Vector3(0.8, 0.3, 0), Vector3(0.8, 0.0, 0)], 0.025, "grey", 6, false))

static func tv_antenna() -> ArrayMesh:
	return Kit.cached("tv_antenna", func(k: Kit):
		k.cyl(0.02, 2.4, Vector3(0, 1.2, 0), "steel", 6)
		k.box(Vector3(0.25, 0.04, 0.25), Vector3(0, 0.02, 0), "steel")
		k.cyl(0.012, 1.6, Vector3(0, 2.2, 0.0), "alu", 5, Vector3(PI * 0.5, 0, 0))
		for i in 9:
			var L: = 0.9 - i * 0.07
			k.cyl(0.006, L, Vector3(0, 2.2, -0.7 + i * 0.17), "alu", 4, Vector3(0, 0, PI * 0.5))
		k.box(Vector3(0.08, 0.06, 0.05), Vector3(0, 2.15, 0.75), "plastic_black")
		for a in 3:
			k.tube([Vector3(0, 1.6, 0), Vector3(cos(a * TAU / 3) * 0.9, 0.0, sin(a * TAU / 3) * 0.9)], 0.003, "steel", 3, false))

static func chimney() -> ArrayMesh:
	return Kit.cached("chimney", func(k: Kit):
		var br: = [Color(0.62, 0.32, 0.22), 0.9, 0.0]
		k.box(Vector3(0.5, 1.3, 0.5), Vector3(0, 0.65, 0), br)
		for i in 6:
			k.box(Vector3(0.505, 0.012, 0.505), Vector3(0, 0.12 + i * 0.2, 0), [Color(0.75, 0.72, 0.66), 0.95, 0.0])
		k.box(Vector3(0.6, 0.06, 0.6), Vector3(0, 1.33, 0), "concrete")
		for sx in [-1.0, 1.0]:
			k.box(Vector3(0.06, 0.25, 0.06), Vector3(sx * 0.22, 1.48, sx * 0.22), "concrete")
			k.box(Vector3(0.06, 0.25, 0.06), Vector3(sx * 0.22, 1.48, - sx * 0.22), "concrete")
		k.box(Vector3(0.62, 0.05, 0.62), Vector3(0, 1.63, 0), "concrete")
		k.cyl(0.08, 0.3, Vector3(0.1, 1.5, 0.05), "iron", 10))


static func entrance() -> ArrayMesh:
	glass_material()
	return _tinted(Kit.cached("entr", func(k: Kit): _entrance(k, T)))

static func _entrance(k: Kit, style: int) -> void :
	var al = FT if style == T else ([Color(0.72, 0.73, 0.75), 0.3, 0.8] if style != 1 else [Color(0.33, 0.21, 0.13), 0.55, 0.0])

	k.box(Vector3(2.2, 3.0, 0.07), Vector3(0, 1.5, 0.035), [Color(0.82, 0.8, 0.76), 0.35, 0.0])
	k.box(Vector3(1.7, 2.75, 0.02), Vector3(0, 1.4, 0.075), [Color(0.12, 0.12, 0.12), 0.5, 0.0])

	k.card(0.72, 1.82, Vector3(-0.38, 0.3, 0.09), Vector3.ZERO, "winglass", Color(0.8, 0.8, 0.8), Rect2(0.3, 0.55, 0.12, 0.3))
	k.card(0.72, 1.82, Vector3(0.38, 0.3, 0.09), Vector3.ZERO, "winglass", Color(0.8, 0.8, 0.8), Rect2(0.3, 0.55, 0.12, 0.3))
	k.card(1.56, 0.5, Vector3(0, 2.2, 0.09), Vector3.ZERO, "winglass", Color.WHITE, Rect2(0.55, 0.05, 0.4, 0.15))

	for b in [[Vector3(1.7, 0.08, 0.1), Vector3(0, 2.76, 0.1)], [Vector3(1.7, 0.08, 0.1), Vector3(0, 2.14, 0.1)], [Vector3(0.08, 2.8, 0.1), Vector3(-0.81, 1.4, 0.1)], [Vector3(0.08, 2.8, 0.1), Vector3(0.81, 1.4, 0.1)], [Vector3(0.06, 2.05, 0.1), Vector3(0, 1.1, 0.1)], [Vector3(1.6, 0.14, 0.09), Vector3(0, 0.37, 0.1)], [Vector3(1.6, 0.05, 0.08), Vector3(0, 1.05, 0.1)]]:
		k.box(b[0], b[1], al)
	for sx in [-1.0, 1.0]:
		k.cyl(0.012, 0.5, Vector3(sx * 0.1, 1.15, 0.2), "chrome", 8)
		k.box(Vector3(0.02, 0.02, 0.07), Vector3(sx * 0.1, 1.38, 0.17), "chrome")
		k.box(Vector3(0.02, 0.02, 0.07), Vector3(sx * 0.1, 0.92, 0.17), "chrome")

	k.box(Vector3(2.6, 0.3, 0.95), Vector3(0, 0.15, 0.475), [Color(0.8, 0.79, 0.76), 0.5, 0.0])
	k.box(Vector3(2.0, 0.15, 0.32), Vector3(0, 0.075, 1.1), [Color(0.78, 0.77, 0.74), 0.5, 0.0])

	k.box(Vector3(2.8, 0.14, 1.25), Vector3(0, 3.1, 0.625), "concrete")
	k.box(Vector3(2.84, 0.05, 1.29), Vector3(0, 3.18, 0.645), [Color(0.3, 0.3, 0.32), 0.5, 0.5])
	for sx in [-0.7, 0.7]:
		k.cyl(0.07, 0.01, Vector3(sx, 3.025, 0.8), "emit:ffe2b0:2.5", 12)

	k.rbox(Vector3(0.18, 0.32, 0.03), Vector3(1.0, 1.35, 0.065), "alu", 0.15, Vector3.ZERO, 4)
	for i in 8:
		k.box(Vector3(0.05, 0.022, 0.012), Vector3(0.96 + (i % 2) * 0.08, 1.45 - (i / 2) * 0.05, 0.085), "black")
	k.box(Vector3(0.1, 0.05, 0.012), Vector3(1.0, 1.24, 0.085), "grey")

	for i in 6:
		k.box(Vector3(0.2, 0.16, 0.12), Vector3(-1.4 + (i % 3) * 0.21, 1.25 + (i / 3) * 0.17, 0.06), [Color(0.55, 0.5, 0.35), 0.4, 0.6])
		k.box(Vector3(0.12, 0.012, 0.012), Vector3(-1.4 + (i % 3) * 0.21, 1.28 + (i / 3) * 0.17, 0.125), "black")

	var iron: = [Color(0.14, 0.14, 0.15), 0.45, 0.6]
	for sx in [-1.0, 1.0]:
		k.tube([Vector3(sx * 1.25, 0.3, 0.1), Vector3(sx * 1.25, 1.2, 0.1), Vector3(sx * 1.25, 1.2, 0.9), Vector3(sx * 1.25, 0.3, 0.9)], 0.02, iron, 6, false)


static func hip_roof(w: float, d: float, h: float, o: float = 0.4) -> ArrayMesh:
	if _tile_mat == null:
		_tile_mat = StandardMaterial3D.new()
		_tile_mat.albedo_texture = Tex.file_tex("rooftile_a")
		var n: = Tex.file_tex("rooftile_n")
		if n:
			_tile_mat.normal_enabled = true
			_tile_mat.normal_texture = n
		_tile_mat.roughness_texture = Tex.file_tex("rooftile_r")
		_tile_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var key: = "roof_%.1f_%.1f_%.1f" % [w, d, h]
	if Kit._cache.has(key):
		return Kit._cache[key]
	var W: = w * 0.5 + o
	var D: = d * 0.5 + o
	var r: = minf(W, D)
	var ridge: = maxf(W, D) - r
	var along_x: = W >= D
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hh: = h
	var sf: = sqrt(hh * hh + r * r) / maxf(r, 0.01)
	var top_a: = Vector3( - ridge, hh, 0) if along_x else Vector3(0, hh, - ridge)
	var top_b: = Vector3(ridge, hh, 0) if along_x else Vector3(0, hh, ridge)
	var c: = [Vector3( - W, 0, - D), Vector3(W, 0, - D), Vector3(W, 0, D), Vector3( - W, 0, D)]
	for i in 4:
		var a: Vector3 = c[i]
		var b: Vector3 = c[(i + 1) % 4]
		var ta: = top_a if ((a.x < 0) if along_x else (a.z < 0)) else top_b
		var tb: = top_a if ((b.x < 0) if along_x else (b.z < 0)) else top_b
		var dir: = (b - a).normalized()
		var poly: Array = [a, b, tb, ta] if ta != tb else [a, b, ta]
		var tris: Array = [[0, 1, 2]] if poly.size() == 3 else [[0, 1, 2], [0, 2, 3]]
		for tr in tris:
			var p0: Vector3 = poly[tr[0]]
			var p1: Vector3 = poly[tr[1]]
			var p2: Vector3 = poly[tr[2]]
			var nrm: = (p1 - p0).cross(p2 - p0).normalized()
			var order: = [p0, p1, p2]
			if nrm.y < 0.0:
				nrm = - nrm
			else:
				order = [p0, p2, p1]
			for q in order:
				var rel: Vector3 = q - a
				var u: = rel.dot(dir)
				var hor: = Vector3(rel.x, 0, rel.z) - dir * u
				st.set_normal(nrm)
				st.set_uv(Vector2(u, - hor.length() * sf))
				st.add_vertex(q)

	for tr in [[0, 2, 1], [0, 3, 2]]:
		for vi in tr:
			st.set_normal(Vector3.DOWN)
			st.set_uv(Vector2.ZERO)
			st.add_vertex(c[vi] + Vector3(0, -0.02, 0))
	var m: = st.commit()
	m.surface_set_material(0, _tile_mat)
	Kit._cache[key] = m
	return m
