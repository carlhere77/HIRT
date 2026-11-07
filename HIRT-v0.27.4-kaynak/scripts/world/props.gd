class_name Props
extends RefCounted



static func get_mesh(id: String) -> ArrayMesh:
	var f: = Callable(Props, "_" + id)
	if not f.is_valid():
		return null
	return Kit.cached(id, f)



static func _tire_profile(r_in: float, r_out: float, w: float, grooves: int = 4) -> Array:
	var p: Array = []
	var hw: = w * 0.5
	p.append(Vector2(r_in, - hw * 0.82))
	p.append(Vector2(r_in + (r_out - r_in) * 0.35, - hw))
	p.append(Vector2(r_out - 0.03, - hw * 0.98))
	p.append(Vector2(r_out - 0.008, - hw * 0.88))

	var steps: = grooves * 2 + 1
	for k in steps + 1:
		var y: = lerpf( - hw * 0.8, hw * 0.8, float(k) / steps)
		var deep: = k % 2 == 1
		p.append(Vector2(r_out - (0.012 if deep else 0.0), y - 0.004))
		p.append(Vector2(r_out - (0.012 if deep else 0.0), y + 0.004))
	p.append(Vector2(r_out - 0.008, hw * 0.88))
	p.append(Vector2(r_out - 0.03, hw * 0.98))
	p.append(Vector2(r_in + (r_out - r_in) * 0.35, hw))
	p.append(Vector2(r_in, hw * 0.82))
	return p

static func _wheel_parts(k: Kit, pos: Vector3, rot: Vector3, rim_mat = "alu", r_out: float = 0.33, w: float = 0.21, spokes: int = 5) -> void :
	k.push(Kit.T(pos, rot))
	var r_in: = r_out * 0.62
	k.lathe(_tire_profile(r_in, r_out, w), Vector3.ZERO, "tire", 28, Vector3.ZERO, false)

	k.lathe([Vector2(r_in * 0.98, - w * 0.42), Vector2(r_in * 1.02, - w * 0.4), Vector2(r_in * 0.95, - w * 0.3), Vector2(r_in * 0.95, w * 0.28), Vector2(r_in * 1.02, w * 0.38), Vector2(r_in * 0.98, w * 0.42)], Vector3.ZERO, rim_mat, 24, Vector3.ZERO, false)
	k.cyl(r_in * 0.92, 0.012, Vector3(0, w * 0.18, 0), "dark_steel", 20)
	k.cyl(r_in * 0.28, 0.07, Vector3(0, w * 0.24, 0), rim_mat, 14)
	k.cyl(r_in * 0.12, 0.02, Vector3(0, w * 0.29, 0), "chrome", 10)
	for i in spokes:
		var a: = TAU * i / spokes
		k.box(Vector3(r_in * 0.66, 0.025, 0.055), Vector3(cos(a) * r_in * 0.6, w * 0.22, sin(a) * r_in * 0.6), rim_mat, Vector3(0, - a, 0))
		var b: = a + PI / spokes
		k.cyl(0.011, 0.03, Vector3(cos(b) * r_in * 0.2, w * 0.29, sin(b) * r_in * 0.2), "chrome", 6)
	k.pop()

static func _caster(k: Kit, pos: Vector3, r: float = 0.05) -> void :
	k.box(Vector3(r * 1.3, 0.012, r * 1.3), pos + Vector3(0, r * 2.3, 0), "steel")
	k.box(Vector3(0.008, r * 1.4, r * 0.9), pos + Vector3( - r * 0.45, r * 1.6, 0), "steel")
	k.box(Vector3(0.008, r * 1.4, r * 0.9), pos + Vector3(r * 0.45, r * 1.6, 0), "steel")
	k.cyl(r, r * 0.7, pos + Vector3(0, r, 0), "rubber", 12, Vector3(0, 0, PI * 0.5))
	k.cyl(r * 0.45, r * 0.75, pos + Vector3(0, r, 0), "steel", 8, Vector3(0, 0, PI * 0.5))

static func _bolt_ring(k: Kit, c: Vector3, r: float, n: int, rot: Vector3, size: float = 0.012) -> void :
	k.push(Kit.T(c, rot))
	for i in n:
		var a: = TAU * i / n
		k.cyl(size, size * 0.8, Vector3(cos(a) * r, 0, sin(a) * r), "chrome", 6)
	k.pop()

static func _gauge(k: Kit, pos: Vector3, rot: Vector3, r: float = 0.045) -> void :
	k.push(Kit.T(pos, rot))
	k.lathe([Vector2(0, -0.012), Vector2(r, -0.012), Vector2(r * 1.05, 0.0), Vector2(r, 0.014), Vector2(r * 0.85, 0.014)], Vector3.ZERO, "chrome", 18, Vector3.ZERO, true)
	k.cyl(r * 0.85, 0.004, Vector3(0, 0.012, 0), "white", 18)
	k.box(Vector3(r * 0.7, 0.003, 0.004), Vector3(r * 0.25, 0.016, 0), "red", Vector3(0, 0.6, 0))
	k.pop()


static func _tire(k: Kit) -> void :
	k.lathe(_tire_profile(0.2, 0.33, 0.21), Vector3(0, 0.105, 0), "tire", 30, Vector3.ZERO, false)

static func _wheel(k: Kit) -> void :
	_wheel_parts(k, Vector3(0, 0.33, 0), Vector3(PI * 0.5, 0, 0))

static func _tire_stack(k: Kit) -> void :
	for i in 5:
		k.lathe(_tire_profile(0.2, 0.33, 0.21), Vector3(sin(i * 1.7) * 0.02, 0.105 + i * 0.205, cos(i * 2.3) * 0.02), "tire", 26, Vector3(0, i * 0.4, 0), false)


static func _tire_rack(k: Kit) -> void :
	for x in [-0.9, 0.9]:
		for z in [-0.25, 0.25]:
			k.box(Vector3(0.05, 1.9, 0.05), Vector3(x, 0.95, z), "blue")
	for y in [0.06, 0.9, 1.75]:
		for z in [-0.25, 0.25]:
			k.box(Vector3(1.85, 0.05, 0.04), Vector3(0, y, z), "blue")
		for x in [-0.9, 0.0, 0.9]:
			k.box(Vector3(0.04, 0.04, 0.5), Vector3(x, y, 0), "steel")
	for row in 2:
		for i in 6:
			var y: = 0.09 + row * 0.85
			k.lathe(_tire_profile(0.19, 0.32, 0.2), Vector3(-0.72 + i * 0.29, y + 0.32, 0), "tire", 22, Vector3(0, 0, PI * 0.5), false)

static func _tire_changer(k: Kit) -> void :

	k.rbox(Vector3(0.78, 0.88, 1.0), Vector3(0, 0.44, 0), "red", 0.08)
	k.rbox(Vector3(0.8, 0.06, 1.02), Vector3(0, 0.88, 0), "dark_steel", 0.05)
	k.box(Vector3(0.6, 0.18, 0.005), Vector3(0, 0.58, -0.503), "black")
	k.box(Vector3(0.5, 0.05, 0.004), Vector3(0, 0.63, -0.508), "white")

	k.cyl(0.42, 0.05, Vector3(0, 0.935, 0), "steel", 32)
	k.cyl(0.1, 0.03, Vector3(0, 0.97, 0), "dark_steel", 16)
	for i in 4:
		var a: = TAU * i / 4 + PI * 0.25
		k.box(Vector3(0.34, 0.012, 0.05), Vector3(cos(a) * 0.24, 0.962, sin(a) * 0.24), "black", Vector3(0, - a, 0))
		k.push(Kit.T(Vector3(cos(a) * 0.33, 0.985, sin(a) * 0.33), Vector3(0, - a, 0)))
		k.box(Vector3(0.09, 0.05, 0.07), Vector3.ZERO, "dark_steel")
		k.box(Vector3(0.03, 0.07, 0.05), Vector3(0.05, 0.02, 0), "steel")
		k.pop()

	k.rbox(Vector3(0.2, 1.15, 0.22), Vector3(0, 1.45, 0.48), "red", 0.08)
	k.rbox(Vector3(0.14, 0.14, 0.62), Vector3(0, 2.0, 0.22), "red", 0.08)
	k.cyl(0.03, 0.75, Vector3(0, 1.65, -0.05), "chrome", 6)
	k.rbox(Vector3(0.08, 0.1, 0.12), Vector3(0, 1.25, -0.08), "dark_steel", 0.1)
	k.box(Vector3(0.025, 0.06, 0.1), Vector3(0, 1.2, -0.15), "plastic_black", Vector3(0.4, 0, 0))
	k.box(Vector3(0.14, 0.04, 0.05), Vector3(0, 1.75, -0.05), "dark_steel")

	k.tube([Vector3(0.39, 0.55, 0.35), Vector3(0.55, 0.7, 0.2), Vector3(0.62, 0.65, -0.15)], 0.025, "dark_steel", 10)
	k.box(Vector3(0.03, 0.18, 0.12), Vector3(0.63, 0.6, -0.2), "steel")
	k.rbox(Vector3(0.06, 0.06, 0.25), Vector3(0.42, 0.55, 0.35), "black", 0.2)

	for i in 3:
		k.rbox(Vector3(0.12, 0.03, 0.18), Vector3(-0.18 + i * 0.18, 0.06, -0.58), "black", 0.15, Vector3(0.25, 0, 0))
		k.box(Vector3(0.02, 0.06, 0.1), Vector3(-0.18 + i * 0.18, 0.05, -0.5), "dark_steel")

	_gauge(k, Vector3(-0.25, 0.75, -0.51), Vector3( - PI * 0.5, 0, 0))
	k.cyl(0.035, 0.12, Vector3(0.25, 0.78, -0.5), "glass")
	k.cyl(0.03, 0.03, Vector3(0.25, 0.86, -0.5), "dark_steel")

	k.lathe([Vector2(0, 0), Vector2(0.1, 0), Vector2(0.12, 0.2), Vector2(0.115, 0.2), Vector2(0.095, 0.01)], Vector3(-0.52, 0, -0.2), "blue", 18, Vector3.ZERO, true)
	k.cyl(0.11, 0.01, Vector3(-0.52, 0.16, -0.2), "white", 18)
	k.tube([Vector3(-0.5, 0.17, -0.2), Vector3(-0.42, 0.42, -0.18)], 0.008, "wood", 6)

static func _wheel_balancer(k: Kit) -> void :
	k.rbox(Vector3(0.62, 0.82, 0.58), Vector3(0, 0.41, 0), "blue", 0.1)
	k.rbox(Vector3(0.66, 0.05, 0.62), Vector3(0, 0.84, 0), "dark_steel", 0.08)

	for i in 6:
		k.box(Vector3(0.08, 0.025, 0.12), Vector3(-0.22 + i * 0.088, 0.875, 0.1), "black")
		for j in 3:
			k.box(Vector3(0.05, 0.012, 0.018), Vector3(-0.22 + i * 0.088, 0.89, 0.07 + j * 0.03), "grey" if i % 2 else "dark_steel")

	k.push(Kit.T(Vector3(0, 1.08, 0.18), Vector3(-0.45, 0, 0)))
	k.rbox(Vector3(0.55, 0.32, 0.08), Vector3.ZERO, "plastic_black", 0.12)
	k.box(Vector3(0.18, 0.08, 0.005), Vector3(-0.13, 0.06, -0.042), "emit:ff3020:2.2")
	k.box(Vector3(0.18, 0.08, 0.005), Vector3(0.13, 0.06, -0.042), "emit:ff3020:2.2")
	for i in 6:
		k.cyl(0.018, 0.012, Vector3(-0.17 + i * 0.068, -0.07, -0.045), ["white", "grey", "grey", "grey", "grey", "green"][i], 10, Vector3(PI * 0.5, 0, 0))
	k.pop()
	k.cyl(0.03, 0.3, Vector3(0, 0.95, 0.18), "dark_steel", 10)

	k.cyl(0.035, 0.42, Vector3(-0.5, 0.7, 0), "chrome", 14, Vector3(0, 0, PI * 0.5))
	k.cyl(0.11, 0.08, Vector3(-0.34, 0.7, 0), "dark_steel", 18, Vector3(0, 0, PI * 0.5))
	k.cyl(0.03, 0.07, Vector3(-0.6, 0.7, 0), "steel", 16, Vector3(0, 0, PI * 0.5), 0.09)
	k.cyl(0.065, 0.05, Vector3(-0.68, 0.7, 0), "red", 12, Vector3(0, 0, PI * 0.5))

	k.push(Kit.T(Vector3(-0.5, 0.72, 0.25), Vector3(-1.05, 0, PI * 0.5)))
	k.torus(0.32, 0.015, Vector3.ZERO, "dark_steel", 24, 6, Vector3.ZERO, PI)
	k.lathe([Vector2(0.32, -0.2), Vector2(0.32, 0.2)], Vector3.ZERO, "grey", 24, Vector3(PI * 0.5, 0, 0), true, PI)
	k.pop()
	k.tube([Vector3(-0.3, 0.7, 0.28), Vector3(-0.45, 0.9, 0.35)], 0.02, "dark_steel", 8)

	k.tube([Vector3(-0.31, 0.5, -0.1), Vector3(-0.42, 0.55, -0.14)], 0.01, "chrome", 6)

static func _lift_post(k: Kit) -> void :
	k.box(Vector3(0.6, 0.02, 0.6), Vector3(0, 0.01, 0), "dark_steel")
	_bolt_ring(k, Vector3(0, 0.02, 0), 0.22, 4, Vector3.ZERO, 0.02)
	k.rbox(Vector3(0.34, 2.9, 0.3), Vector3(0, 1.47, 0), "blue", 0.05)
	k.box(Vector3(0.12, 2.6, 0.01), Vector3(0, 1.45, -0.152), "dark_steel")
	for i in 22:
		k.box(Vector3(0.06, 0.03, 0.006), Vector3(0, 0.3 + i * 0.11, -0.158), "steel")
	k.rbox(Vector3(0.4, 0.12, 0.36), Vector3(0, 2.95, 0), "blue", 0.05)
	k.cyl(0.07, 0.04, Vector3(0, 2.95, -0.2), "steel", 14, Vector3(PI * 0.5, 0, 0))
	k.box(Vector3(0.02, 0.18, 0.004), Vector3(0.16, 1.2, -0.153), "yellow")
	k.box(Vector3(0.02, 0.18, 0.004), Vector3(-0.16, 1.2, -0.153), "yellow")

static func _lift_post_motor(k: Kit) -> void :
	_lift_post(k)
	k.cyl(0.09, 0.32, Vector3(0.3, 1.45, 0), "dark_steel", 16)
	k.box(Vector3(0.16, 0.2, 0.16), Vector3(0.3, 1.18, 0), "blue")
	k.cyl(0.05, 0.12, Vector3(0.3, 1.68, 0), "plastic_black", 12)
	k.rbox(Vector3(0.14, 0.22, 0.1), Vector3(0.24, 1.0, -0.12), "plastic_black", 0.1)
	k.cyl(0.018, 0.02, Vector3(0.24, 1.06, -0.175), "green", 10, Vector3(PI * 0.5, 0, 0))
	k.cyl(0.018, 0.02, Vector3(0.24, 0.98, -0.175), "red", 10, Vector3(PI * 0.5, 0, 0))
	k.tube([Vector3(0.3, 1.3, 0.05), Vector3(0.25, 0.4, 0.1), Vector3(0.16, 0.25, 0.1)], 0.012, "black", 6)

static func _floor_jack(k: Kit) -> void :

	var side: = PackedVector2Array([Vector2(-0.45, 0.05), Vector2(0.4, 0.05), Vector2(0.42, 0.14), Vector2(0.1, 0.2), Vector2(-0.45, 0.17)])
	for x in [-0.14, 0.14]:
		k.extrude(side, 0.02, Vector3(x, 0, 0), "red", Vector3(0, PI * 0.5, 0))
	k.box(Vector3(0.3, 0.02, 0.8), Vector3(0, 0.06, 0.0), "red")
	for p in [Vector3(-0.15, 0, -0.38), Vector3(0.15, 0, -0.38)]:
		k.cyl(0.045, 0.03, p + Vector3(0, 0.045, 0), "steel", 12, Vector3(0, 0, PI * 0.5))
	for p in [Vector3(-0.12, 0, 0.35), Vector3(0.12, 0, 0.35)]:
		_caster(k, p, 0.035)

	k.box(Vector3(0.12, 0.04, 0.5), Vector3(0, 0.16, -0.22), "red", Vector3(0.18, 0, 0))
	k.cyl(0.07, 0.03, Vector3(0, 0.215, -0.45), "dark_steel", 16)
	k.cyl(0.065, 0.015, Vector3(0, 0.235, -0.45), "rubber", 16)

	k.cyl(0.035, 0.16, Vector3(0, 0.15, 0.25), "chrome", 12, Vector3(0.3, 0, 0))
	k.tube([Vector3(0, 0.2, 0.3), Vector3(0, 0.55, 0.85), Vector3(0, 0.62, 0.95)], 0.017, "red", 10)
	k.cyl(0.022, 0.12, Vector3(0, 0.64, 0.98), "rubber", 10, Vector3(0.95, 0, 0))

static func _axle_stand(k: Kit) -> void :
	for i in 3:
		var a: = TAU * i / 3
		k.tube([Vector3(cos(a) * 0.17, 0.0, sin(a) * 0.17), Vector3(cos(a) * 0.04, 0.36, sin(a) * 0.04)], 0.012, "red", 8)
	k.cyl(0.03, 0.4, Vector3(0, 0.36, 0), "red", 12)
	k.cyl(0.022, 0.2, Vector3(0, 0.62, 0), "steel", 10)
	k.box(Vector3(0.08, 0.04, 0.05), Vector3(0, 0.73, 0), "dark_steel")
	k.box(Vector3(0.012, 0.05, 0.05), Vector3(-0.035, 0.76, 0), "dark_steel")
	k.box(Vector3(0.012, 0.05, 0.05), Vector3(0.035, 0.76, 0), "dark_steel")



static func _tool_chest(k: Kit) -> void :
	k.rbox(Vector3(0.7, 0.92, 0.5), Vector3(0, 0.56, 0), "red", 0.04)
	var ys: = [0.25, 0.37, 0.47, 0.57, 0.67, 0.77, 0.89]
	for i in ys.size() - 1:
		var y0: float = ys[i]
		var y1: float = ys[i + 1]
		k.box(Vector3(0.64, y1 - y0 - 0.012, 0.012), Vector3(0, (y0 + y1) * 0.5, -0.255), "red_dark")
		k.box(Vector3(0.48, 0.016, 0.02), Vector3(0, y1 - 0.025, -0.268), "chrome")
		k.box(Vector3(0.05, 0.016, 0.03), Vector3(0, y1 - 0.025, -0.262), "dark_steel")
	k.box(Vector3(0.66, 0.1, 0.012), Vector3(0, 0.16, -0.255), "black")
	k.rbox(Vector3(0.72, 0.03, 0.52), Vector3(0, 1.035, 0), "black", 0.05)

	k.rbox(Vector3(0.66, 0.34, 0.42), Vector3(0, 1.22, 0.02), "red", 0.05)
	k.rbox(Vector3(0.68, 0.06, 0.44), Vector3(0, 1.41, 0.02), "red_dark", 0.08)
	for i in 3:
		k.box(Vector3(0.6, 0.075, 0.012), Vector3(0, 1.1 + i * 0.085, -0.195), "red_dark")
		k.box(Vector3(0.36, 0.012, 0.018), Vector3(0, 1.13 + i * 0.085, -0.205), "chrome")

	k.tube([Vector3(0.36, 0.95, -0.15), Vector3(0.42, 0.95, -0.15), Vector3(0.42, 0.95, 0.15), Vector3(0.36, 0.95, 0.15)], 0.013, "chrome", 8, false)
	for p in [Vector3(-0.28, 0, -0.18), Vector3(0.28, 0, -0.18), Vector3(-0.28, 0, 0.18), Vector3(0.28, 0, 0.18)]:
		_caster(k, p, 0.045)

	k.rbox(Vector3(0.3, 0.07, 0.16), Vector3(-0.12, 1.47, 0.0), "black", 0.15)
	k.extrude(_wrench_poly(0.22), 0.006, Vector3(0.16, 1.445, -0.05), "chrome", Vector3( - PI * 0.5, 0.3, 0))

static func _wrench_poly(L: float) -> PackedVector2Array:

	var p: = PackedVector2Array()
	var hw: = L * 0.045
	p.append_array([Vector2( - L * 0.38, - hw), Vector2(L * 0.38, - hw)])

	p.append_array([Vector2(L * 0.42, - hw * 2.2), Vector2(L * 0.5, - hw * 2.0), Vector2(L * 0.53, - hw * 1.0), Vector2(L * 0.45, - hw * 0.8), 
		Vector2(L * 0.45, hw * 0.8), Vector2(L * 0.53, hw * 1.0), Vector2(L * 0.5, hw * 2.0), Vector2(L * 0.42, hw * 2.2)])
	p.append_array([Vector2(L * 0.38, hw), Vector2( - L * 0.38, hw)])

	for i in 10:
		var a: = PI * 0.5 + PI * i / 9.0
		p.append(Vector2( - L * 0.45 + cos(a) * hw * 2.1, sin(a) * hw * 2.1))
	return p

static func _workbench(k: Kit) -> void :

	for x in [-1.1, 1.1]:
		for z in [-0.32, 0.32]:
			k.box(Vector3(0.05, 0.88, 0.05), Vector3(x, 0.44, z), "dark_steel")
	for x in [-1.1, 1.1]:
		k.box(Vector3(0.04, 0.04, 0.64), Vector3(x, 0.2, 0), "dark_steel")
	k.box(Vector3(2.3, 0.025, 0.66), Vector3(0, 0.22, 0), "dark_steel")
	k.rbox(Vector3(2.4, 0.06, 0.76), Vector3(0, 0.91, 0), "wood", 0.03)
	k.box(Vector3(2.4, 0.04, 0.02), Vector3(0, 0.89, -0.385), "dark_steel")

	k.rbox(Vector3(0.45, 0.25, 0.35), Vector3(-0.7, 0.36, 0.05), "cardboard", 0.05)
	k.rbox(Vector3(0.4, 0.2, 0.3), Vector3(-0.25, 0.33, 0.08), "cardboard", 0.05)
	k.rbox(Vector3(0.16, 0.25, 0.12), Vector3(0.5, 0.36, 0.0), "yellow", 0.2)
	k.cyl(0.02, 0.03, Vector3(0.5, 0.5, -0.03), "plastic_black", 10)

	k.push(Kit.T(Vector3(0.95, 0.94, -0.25), Vector3.ZERO))
	k.rbox(Vector3(0.16, 0.06, 0.2), Vector3(0, 0.03, 0.05), "blue", 0.1)
	k.rbox(Vector3(0.16, 0.12, 0.06), Vector3(0, 0.12, 0.12), "blue", 0.1)
	k.rbox(Vector3(0.16, 0.12, 0.06), Vector3(0, 0.12, -0.05), "blue", 0.1)
	k.box(Vector3(0.16, 0.05, 0.008), Vector3(0, 0.15, 0.088), "dark_steel")
	k.box(Vector3(0.16, 0.05, 0.008), Vector3(0, 0.15, -0.018), "dark_steel")
	k.cyl(0.012, 0.2, Vector3(0, 0.1, -0.15), "chrome", 8, Vector3(PI * 0.5, 0, 0))
	k.cyl(0.008, 0.18, Vector3(0, 0.1, -0.25), "chrome", 6, Vector3(0, 0, PI * 0.5))
	for sx in [-0.09, 0.09]:
		k.sphere(0.014, Vector3(sx, 0.1, -0.25), "chrome", 6)
	k.pop()

	k.push(Kit.T(Vector3(-0.3, 0.95, -0.1), Vector3(0, 0.4, 0)))
	k.cyl(0.012, 0.3, Vector3(0, 0.012, 0), "wood", 8, Vector3(0, 0, PI * 0.5))
	k.rbox(Vector3(0.035, 0.035, 0.11), Vector3(0.16, 0.02, 0), "dark_steel", 0.1)
	k.pop()
	for i in 3:
		k.push(Kit.T(Vector3(0.1 + i * 0.07, 0.952, 0.1), Vector3(0, 0.2 * i, 0)))
		k.cyl(0.012, 0.09, Vector3(0, 0.012, -0.05), ["red", "yellow", "blue"][i], 8, Vector3(PI * 0.5, 0, 0))
		k.cyl(0.004, 0.1, Vector3(0, 0.012, 0.045), "chrome", 6, Vector3(PI * 0.5, 0, 0))
		k.pop()
	k.rbox(Vector3(0.25, 0.015, 0.2), Vector3(-0.8, 0.948, 0.1), Color(0.6, 0.15, 0.12), 0.4, Vector3(0, 0.3, 0))


static func _pegboard(k: Kit) -> void :
	k.box(Vector3(1.4, 0.8, 0.015), Vector3(0, 0.4, 0), Color(0.55, 0.45, 0.32))
	k.box(Vector3(1.44, 0.03, 0.03), Vector3(0, 0.81, 0), "wood_dark")
	k.box(Vector3(1.44, 0.03, 0.03), Vector3(0, -0.01, 0), "wood_dark")
	for i in 7:
		var L: = 0.12 + i * 0.025
		k.extrude(_wrench_poly(L), 0.005, Vector3(-0.6 + i * 0.07, 0.55, -0.015), "chrome", Vector3(0, 0, PI * 0.5))
	for i in 5:
		k.cyl(0.011, 0.11, Vector3(0.0 + i * 0.05, 0.62, -0.02), ["red", "yellow", "blue", "red", "black"][i], 8)
		k.cyl(0.003, 0.12, Vector3(0.0 + i * 0.05, 0.505, -0.02), "chrome", 6)

	k.push(Kit.T(Vector3(0.38, 0.5, -0.02), Vector3(0, 0, 0)))
	k.tube([Vector3(-0.015, -0.12, 0), Vector3(-0.01, 0.0, 0), Vector3(0.0, 0.08, 0)], 0.008, "red", 6)
	k.tube([Vector3(0.015, -0.12, 0), Vector3(0.01, 0.0, 0), Vector3(0.0, 0.08, 0)], 0.008, "red", 6)
	k.box(Vector3(0.025, 0.06, 0.01), Vector3(0, 0.1, 0), "dark_steel")
	k.pop()

	k.cyl(0.013, 0.3, Vector3(0.55, 0.45, -0.025), "wood", 8)
	k.rbox(Vector3(0.12, 0.035, 0.035), Vector3(0.55, 0.62, -0.025), "dark_steel", 0.1)

	for i in 9:
		k.cyl(0.004, 0.03, Vector3(-0.62 + i * 0.07, 0.68, -0.02), "steel", 4, Vector3(PI * 0.5, 0, 0))

static func _compressor(k: Kit) -> void :

	var tank: Array = []
	for i in 9:
		var a: = - PI * 0.5 + PI * i / 8.0
		tank.append(Vector2(0.2 + cos(a) * 0.0, sin(a) * 0.08))
	k.lathe([Vector2(0, -0.48), Vector2(0.12, -0.47), Vector2(0.19, -0.42), Vector2(0.2, -0.36), Vector2(0.2, 0.36), Vector2(0.19, 0.42), Vector2(0.12, 0.47), Vector2(0, 0.48)], 
		Vector3(0, 0.32, 0), "red", 22, Vector3(0, 0, PI * 0.5), false)
	k.box(Vector3(0.05, 0.12, 0.3), Vector3(-0.3, 0.06, 0), "dark_steel")
	k.cyl(0.07, 0.04, Vector3(0.32, 0.07, 0.17), "rubber", 14, Vector3(PI * 0.5, 0, 0))
	k.cyl(0.07, 0.04, Vector3(0.32, 0.07, -0.17), "rubber", 14, Vector3(PI * 0.5, 0, 0))

	k.cyl(0.09, 0.22, Vector3(0.1, 0.62, 0.05), "dark_steel", 16, Vector3(0, 0, PI * 0.5))
	for i in 5:
		k.cyl(0.095, 0.008, Vector3(0.02 + i * 0.04, 0.62, 0.05), "iron", 16, Vector3(0, 0, PI * 0.5))
	k.rbox(Vector3(0.14, 0.16, 0.12), Vector3(-0.15, 0.62, 0.05), "iron", 0.1)
	k.cyl(0.05, 0.1, Vector3(-0.15, 0.75, 0.05), "iron", 10)
	for i in 4:
		k.cyl(0.055, 0.008, Vector3(-0.15, 0.71 + i * 0.022, 0.05), "iron", 10)
	k.rbox(Vector3(0.36, 0.2, 0.04), Vector3(-0.02, 0.62, -0.06), "red", 0.2)
	k.box(Vector3(0.3, 0.02, 0.24), Vector3(0, 0.52, 0.0), "dark_steel")

	_gauge(k, Vector3(0.3, 0.6, -0.12), Vector3( - PI * 0.5, 0, 0), 0.04)
	k.box(Vector3(0.05, 0.05, 0.05), Vector3(0.3, 0.55, -0.1), "brass")
	k.tube([Vector3(0.3, 0.5, -0.12), Vector3(0.38, 0.3, -0.22), Vector3(0.45, 0.06, -0.3)], 0.012, "yellow", 8)
	k.torus(0.16, 0.012, Vector3(0.45, 0.04, -0.35), "yellow", 20, 6)
	k.torus(0.13, 0.012, Vector3(0.45, 0.065, -0.35), "yellow", 20, 6)
	k.tube([Vector3(-0.35, 0.45, 0), Vector3(-0.45, 0.6, 0), Vector3(-0.45, 0.85, 0)], 0.012, "black", 8)

static func _gas_bottle(k: Kit, pos: Vector3, mat = "green", h: float = 1.2, r: float = 0.11) -> void :
	k.lathe([Vector2(0, 0), Vector2(r, 0), Vector2(r, h * 0.85), Vector2(r * 0.85, h * 0.93), Vector2(r * 0.45, h * 0.98), Vector2(0.03, h)], pos, mat, 18, Vector3.ZERO, false)
	k.cyl(0.035, 0.05, pos + Vector3(0, h + 0.02, 0), "brass", 10)
	k.cyl(0.015, 0.08, pos + Vector3(0.04, h + 0.05, 0), "brass", 8, Vector3(0, 0, PI * 0.5))
	_gauge(k, pos + Vector3(0.09, h + 0.06, 0), Vector3(0, 0, - PI * 0.5), 0.03)
	_gauge(k, pos + Vector3(0.05, h + 0.11, 0), Vector3( - PI * 0.5, 0, 0), 0.025)

static func _welder(k: Kit) -> void :

	k.box(Vector3(0.55, 0.03, 0.75), Vector3(0, 0.15, 0), "dark_steel")
	k.box(Vector3(0.55, 0.03, 0.35), Vector3(0, 0.6, -0.15), "dark_steel")
	for p in [Vector3(-0.22, 0, 0.3), Vector3(0.22, 0, 0.3)]:
		k.cyl(0.11, 0.05, p + Vector3(0, 0.11, 0), "rubber", 16, Vector3(0, 0, PI * 0.5))
		k.cyl(0.05, 0.055, p + Vector3(0, 0.11, 0), "steel", 10, Vector3(0, 0, PI * 0.5))
	for p in [Vector3(-0.22, 0, -0.32), Vector3(0.22, 0, -0.32)]:
		_caster(k, p, 0.04)
	k.tube([Vector3(-0.25, 0.15, 0.37), Vector3(-0.25, 1.05, 0.37), Vector3(0.25, 1.05, 0.37), Vector3(0.25, 0.15, 0.37)], 0.014, "dark_steel", 8, false)

	k.rbox(Vector3(0.5, 0.42, 0.34), Vector3(0, 0.38, -0.15), "blue", 0.06)
	k.box(Vector3(0.44, 0.28, 0.008), Vector3(0, 0.38, -0.322), "plastic_black")
	k.box(Vector3(0.1, 0.05, 0.004), Vector3(-0.12, 0.46, -0.327), "emit:30ff60:2.0")
	k.box(Vector3(0.1, 0.05, 0.004), Vector3(0.12, 0.46, -0.327), "emit:30ff60:2.0")
	for x in [-0.12, 0.12]:
		k.cyl(0.035, 0.03, Vector3(x, 0.33, -0.335), "plastic_black", 14, Vector3(PI * 0.5, 0, 0))
		k.box(Vector3(0.006, 0.03, 0.006), Vector3(x, 0.345, -0.352), "white")
	k.cyl(0.02, 0.03, Vector3(0, 0.25, -0.335), "brass", 10, Vector3(PI * 0.5, 0, 0))
	k.rbox(Vector3(0.2, 0.1, 0.28), Vector3(0.12, 0.62, -0.15), "blue", 0.1)

	_gas_bottle(k, Vector3(0, 0.17, 0.2), "green", 1.15, 0.11)
	k.torus(0.125, 0.008, Vector3(0, 1.0, 0.2), "steel", 16, 4)

	k.torus(0.13, 0.014, Vector3(0.27, 0.45, -0.15), "black", 20, 6, Vector3(0, 0, PI * 0.5))
	k.torus(0.11, 0.014, Vector3(0.29, 0.45, -0.15), "black", 20, 6, Vector3(0, 0, PI * 0.5))
	k.tube([Vector3(0.2, 0.3, -0.3), Vector3(0.3, 0.25, -0.4), Vector3(0.38, 0.62, -0.42)], 0.013, "black", 8)
	k.cyl(0.018, 0.12, Vector3(0.38, 0.68, -0.42), "plastic_black", 10)
	k.cyl(0.009, 0.08, Vector3(0.38, 0.77, -0.44), "brass", 8, Vector3(0.5, 0, 0))

static func _engine_crane(k: Kit) -> void :

	for x in [-0.42, 0.42]:
		k.rbox(Vector3(0.09, 0.09, 1.5), Vector3(x, 0.09, -0.35), "yellow", 0.06)
		_caster(k, Vector3(x, 0, -1.05), 0.05)
		_caster(k, Vector3(x, 0, 0.3), 0.05)
	k.rbox(Vector3(0.95, 0.1, 0.1), Vector3(0, 0.09, 0.35), "yellow", 0.06)
	k.rbox(Vector3(0.11, 1.45, 0.11), Vector3(0, 0.82, 0.32), "yellow", 0.05)
	k.push(Kit.T(Vector3(0, 1.5, 0.3), Vector3(0.25, 0, 0)))
	k.rbox(Vector3(0.1, 0.1, 1.25), Vector3(0, 0, -0.55), "yellow", 0.06)
	k.pop()

	k.tube([Vector3(0, 0.72, 0.25), Vector3(0, 1.18, 0.02)], 0.045, "red", 12)
	k.tube([Vector3(0, 1.15, 0.035), Vector3(0, 1.6, -0.19)], 0.024, "chrome", 10)
	k.cyl(0.03, 0.14, Vector3(0.06, 0.95, 0.15), "dark_steel", 8, Vector3(0, 0, PI * 0.5))
	k.tube([Vector3(0.0, 0.85, 0.42), Vector3(0.0, 1.0, 0.75)], 0.015, "dark_steel", 8)
	var top: = Vector3(0, 1.82, -0.82)
	for i in 6:
		k.torus(0.025, 0.006, top + Vector3(0, -0.05 - i * 0.04, 0), "steel", 8, 4, Vector3(PI * 0.5 if i % 2 else 0.0, 0, PI * 0.5))
	k.torus(0.04, 0.01, top + Vector3(0, -0.32, 0.02), "red", 12, 6, Vector3(PI * 0.5, 0, 0), PI * 1.5)


static func _engine(k: Kit) -> void :
	k.push(Kit.T(Vector3(0, 0.47, 0)))
	_engine_body(k)
	k.pop()

static func _engine_body(k: Kit) -> void :
	k.rbox(Vector3(0.42, 0.34, 0.55), Vector3(0, 0.17, 0), "iron", 0.06)
	k.rbox(Vector3(0.36, 0.08, 0.52), Vector3(0, 0.38, 0), "alu", 0.05)
	k.rbox(Vector3(0.32, 0.08, 0.5), Vector3(0, 0.46, 0), "red", 0.15)
	for i in 5:
		k.cyl(0.012, 0.015, Vector3(-0.08 + (i % 2) * 0.16, 0.505, -0.2 + i * 0.1), "chrome", 8)
	k.rbox(Vector3(0.36, 0.08, 0.5), Vector3(0, -0.03, 0), "dark_steel", 0.15)

	for i in 4:
		var z: = -0.18 + i * 0.12
		k.tube([Vector3(0.18, 0.38, z), Vector3(0.28, 0.42, z), Vector3(0.32, 0.5, z * 0.6)], 0.022, "alu", 10)
	k.rbox(Vector3(0.1, 0.1, 0.42), Vector3(0.32, 0.52, 0), "alu", 0.2)

	for i in 4:
		var z2: = -0.18 + i * 0.12
		k.tube([Vector3(-0.18, 0.36, z2), Vector3(-0.27, 0.3, z2), Vector3(-0.3, 0.2, z2 * 0.4)], 0.02, "copper", 10)

	k.cyl(0.09, 0.03, Vector3(0, 0.12, -0.3), "dark_steel", 20, Vector3(PI * 0.5, 0, 0))
	k.cyl(0.055, 0.03, Vector3(0, 0.38, -0.3), "dark_steel", 18, Vector3(PI * 0.5, 0, 0))
	k.cyl(0.04, 0.03, Vector3(0.15, 0.3, -0.3), "dark_steel", 16, Vector3(PI * 0.5, 0, 0))
	k.cyl(0.07, 0.16, Vector3(0.18, 0.3, -0.22), "alu", 16, Vector3(PI * 0.5, 0, 0))
	k.tube([Vector3(-0.09, 0.12, -0.31), Vector3(-0.05, 0.38, -0.31), Vector3(0.15, 0.34, -0.31), Vector3(0.09, 0.12, -0.31)], 0.008, "black", 4, false)

	for i in 4:
		k.tube([Vector3(0.12, 0.5, -0.15 + i * 0.1), Vector3(0.2, 0.56, -0.1 + i * 0.08), Vector3(0.24, 0.58, 0.2)], 0.006, ["red", "black", "red", "black"][i], 5)

	k.push(Kit.T(Vector3(0, -0.25, 0)))
	k.tube([Vector3(0, 0.2, 0.42), Vector3(0, 0.75, 0.42)], 0.04, "red", 12)
	k.cyl(0.11, 0.04, Vector3(0, 0.45, 0.32), "dark_steel", 16, Vector3(PI * 0.5, 0, 0))
	for a in [0.0, PI]:
		k.tube([Vector3(0, 0.45, 0.3), Vector3(cos(a) * 0.15, 0.45 + sin(a + 0.6) * 0.1, 0.28)], 0.015, "dark_steel", 6)
	k.rbox(Vector3(0.08, 0.06, 0.9), Vector3(0, 0.2, 0.0), "red", 0.1)
	k.rbox(Vector3(0.75, 0.06, 0.08), Vector3(0, 0.2, 0.42), "red", 0.1)
	for p in [Vector3(-0.35, 0, 0.42), Vector3(0.35, 0, 0.42), Vector3(0, 0, -0.42)]:
		_caster(k, p + Vector3(0, 0.03, 0), 0.05)
	k.pop()

static func _oil_drum(k: Kit) -> void :
	_drum(k, "blue")

static func _oil_drum_red(k: Kit) -> void :
	_drum(k, "red")

static func _oil_drum_rust(k: Kit) -> void :
	_drum(k, Color(0.42, 0.24, 0.13))

static func _oil_drum_green(k: Kit) -> void :
	_drum(k, "green")

static func _drum(k: Kit, mat) -> void :
	var r: = 0.29
	var p: Array = [Vector2(0, 0.0), Vector2(r - 0.01, 0.0), Vector2(r, 0.015)]
	for y in [0.29, 0.59]:
		p.append_array([Vector2(r, y - 0.015), Vector2(r + 0.012, y - 0.008), Vector2(r + 0.012, y + 0.008), Vector2(r, y + 0.015)])
	p.append_array([Vector2(r, 0.865), Vector2(r + 0.006, 0.875), Vector2(r - 0.01, 0.885), Vector2(r - 0.02, 0.87), Vector2(0, 0.87)])
	k.lathe(p, Vector3.ZERO, mat, 26, Vector3.ZERO, true)
	k.cyl(0.035, 0.015, Vector3(0.17, 0.875, 0.05), "dark_steel", 8)
	k.cyl(0.022, 0.015, Vector3(-0.15, 0.875, -0.08), "dark_steel", 6)
	k.box(Vector3(0.3, 0.18, 0.004), Vector3(0, 0.45, - r - 0.001), "white")
	k.box(Vector3(0.24, 0.04, 0.005), Vector3(0, 0.5, - r - 0.002), mat)



static func _oil_caddy(k: Kit) -> void :
	k.lathe([Vector2(0, 0.12), Vector2(0.22, 0.12), Vector2(0.24, 0.16), Vector2(0.24, 0.8), Vector2(0.22, 0.84), Vector2(0.06, 0.86)], Vector3.ZERO, "yellow", 22, Vector3.ZERO, false)
	k.cyl(0.25, 0.012, Vector3(0, 0.5, 0), "dark_steel", 22)
	for i in 3:
		var a: = TAU * i / 3.0
		_caster(k, Vector3(cos(a) * 0.2, 0, sin(a) * 0.2), 0.045)

	k.cyl(0.03, 0.55, Vector3(0, 1.1, 0), "chrome", 10)
	k.cyl(0.04, 0.12, Vector3(0, 0.9, 0), "black", 10)
	k.lathe([Vector2(0.03, 0.0), Vector2(0.28, 0.16), Vector2(0.29, 0.19), Vector2(0.27, 0.19), Vector2(0.025, 0.02)], Vector3(0, 1.37, 0), "plastic_black", 22, Vector3.ZERO, true)
	k.cyl(0.26, 0.004, Vector3(0, 1.55, 0), "oil", 20)

	k.cyl(0.02, 0.08, Vector3(0.25, 0.2, 0), "brass", 8, Vector3(0, 0, PI * 0.5))
	k.tube([Vector3(0.29, 0.2, 0), Vector3(0.35, 0.1, 0.05), Vector3(0.3, 0.02, 0.2)], 0.015, "black", 6)
	k.box(Vector3(0.3, 0.12, 0.004), Vector3(0, 0.55, -0.241), "white")


static func _shelf(k: Kit) -> void :
	var W: = 1.2
	var D: = 0.45
	for x in [ - W * 0.5, W * 0.5]:
		for z in [ - D * 0.5, D * 0.5]:
			k.box(Vector3(0.035, 1.9, 0.004), Vector3(x, 0.95, z - 0.016), "grey")
			k.box(Vector3(0.004, 1.9, 0.035), Vector3(x - 0.016 * signf(x), 0.95, z), "grey")
	for y in [0.1, 0.55, 1.0, 1.45, 1.88]:
		k.box(Vector3(W, 0.02, D), Vector3(0, y, 0), "grey")
		k.box(Vector3(W, 0.04, 0.01), Vector3(0, y - 0.01, - D * 0.5), "grey")
	var r: = RandomNumberGenerator.new()
	r.seed = 77

	for i in 5:
		_jug(k, Vector3(-0.48 + i * 0.24, 0.11, 0.0), ["yellow", "red", "blue", "yellow", Color(0.2, 0.2, 0.22)][i])
	for i in 4:
		_jug(k, Vector3(-0.45 + i * 0.25, 0.56, 0.02), ["green", "yellow", "yellow", "orange"][i])
	for i in 8:
		var fx: = -0.5 + i * 0.13
		k.lathe([Vector2(0, 0), Vector2(0.045, 0), Vector2(0.048, 0.01), Vector2(0.048, 0.11), Vector2(0.03, 0.12), Vector2(0, 0.12)], Vector3(fx, 1.01, -0.1 + (i % 2) * 0.15), ["blue", "orange", "white", "blue"][i % 4], 12, Vector3.ZERO, false)
	for i in 4:
		k.rbox(Vector3(0.25, 0.2 + r.randf() * 0.08, 0.3), Vector3(-0.42 + i * 0.28, 1.57, 0.0), "cardboard", 0.04, Vector3(0, r.randf_range(-0.1, 0.1), 0))
		k.box(Vector3(0.12, 0.05, 0.002), Vector3(-0.42 + i * 0.28, 1.6, -0.151), "white")

static func _jug(k: Kit, pos: Vector3, mat) -> void :
	k.rbox(Vector3(0.18, 0.3, 0.12), pos + Vector3(0, 0.15, 0), mat, 0.2)
	k.rbox(Vector3(0.04, 0.06, 0.1), pos + Vector3(0.06, 0.32, 0), mat, 0.3)
	k.cyl(0.022, 0.03, pos + Vector3(-0.04, 0.315, 0), "plastic_black", 10)
	k.box(Vector3(0.12, 0.1, 0.002), pos + Vector3(0, 0.14, -0.061), "white")

static func _jug_single(k: Kit) -> void :
	_jug(k, Vector3.ZERO, "yellow")

static func _fire_ext(k: Kit) -> void :
	k.lathe([Vector2(0, 0), Vector2(0.075, 0), Vector2(0.08, 0.02), Vector2(0.08, 0.42), Vector2(0.07, 0.46), Vector2(0.03, 0.48), Vector2(0, 0.48)], Vector3.ZERO, "red", 18, Vector3.ZERO, false)
	k.cyl(0.022, 0.05, Vector3(0, 0.5, 0), "chrome", 10)
	k.rbox(Vector3(0.12, 0.025, 0.03), Vector3(0.03, 0.54, 0), "black", 0.2, Vector3(0, 0, -0.2))
	k.rbox(Vector3(0.1, 0.02, 0.03), Vector3(0.02, 0.515, 0), "black", 0.2)
	_gauge(k, Vector3(-0.03, 0.51, -0.02), Vector3( - PI * 0.5, 0, 0), 0.016)
	k.tube([Vector3(0.0, 0.5, 0.02), Vector3(0.0, 0.47, 0.09), Vector3(0.0, 0.25, 0.09)], 0.009, "black", 6)
	k.cyl(0.014, 0.05, Vector3(0, 0.23, 0.09), "black", 8)
	k.box(Vector3(0.1, 0.12, 0.002), Vector3(0, 0.25, -0.081), "white")
	k.box(Vector3(0.08, 0.02, 0.002), Vector3(0, 0.28, -0.0815), "red")

static func _wall_clock(k: Kit) -> void :

	k.lathe([Vector2(0, -0.02), Vector2(0.17, -0.02), Vector2(0.18, 0.0), Vector2(0.17, 0.02), Vector2(0.15, 0.02)], Vector3.ZERO, "black", 28, Vector3( - PI * 0.5, 0, 0), true)
	k.cyl(0.15, 0.004, Vector3(0, 0, -0.012), "white", 28, Vector3(PI * 0.5, 0, 0))
	for i in 12:
		var a: = TAU * i / 12.0
		var L: = 0.025 if i % 3 == 0 else 0.012
		k.box(Vector3(0.006, L, 0.002), Vector3(sin(a) * 0.125, cos(a) * 0.125, -0.016), "black", Vector3(0, 0, - a))
	k.box(Vector3(0.008, 0.08, 0.002), Vector3(0.02, 0.035, -0.018), "black", Vector3(0, 0, -0.5))
	k.box(Vector3(0.006, 0.11, 0.002), Vector3(-0.04, 0.03, -0.019), "black", Vector3(0, 0, 0.9))
	k.box(Vector3(0.002, 0.12, 0.002), Vector3(0.03, -0.04, -0.02), "red", Vector3(0, 0, 2.6))
	k.cyl(0.01, 0.006, Vector3(0, 0, -0.02), "black", 8, Vector3(PI * 0.5, 0, 0))

static func _trash_barrel(k: Kit) -> void :
	var p: Array = [Vector2(0, 0), Vector2(0.22, 0)]
	for y in [0.15, 0.35, 0.55]:
		p.append_array([Vector2(0.23, y - 0.02), Vector2(0.245, y), Vector2(0.23, y + 0.02)])
	p.append_array([Vector2(0.24, 0.72), Vector2(0.255, 0.74), Vector2(0.24, 0.75), Vector2(0.22, 0.74)])
	k.lathe(p, Vector3.ZERO, Color(0.15, 0.3, 0.5), 20, Vector3.ZERO, true)
	k.cyl(0.22, 0.01, Vector3(0, 0.7, 0), "black", 18)
	k.rbox(Vector3(0.2, 0.08, 0.15), Vector3(0.03, 0.72, 0.02), "paper", 0.5)
	k.rbox(Vector3(0.12, 0.05, 0.12), Vector3(-0.08, 0.73, -0.05), Color(0.6, 0.15, 0.12), 0.6)

static func _bucket_broom(k: Kit) -> void :
	k.lathe([Vector2(0, 0), Vector2(0.13, 0), Vector2(0.16, 0.28), Vector2(0.155, 0.28), Vector2(0.125, 0.012)], Vector3.ZERO, "orange", 20, Vector3.ZERO, true)
	k.torus(0.16, 0.004, Vector3(0, 0.15, 0), "steel", 16, 4, Vector3(PI * 0.5, 0, 0), PI)
	k.cyl(0.15, 0.005, Vector3(0, 0.2, 0), Color(0.35, 0.4, 0.42), 18)

	k.tube([Vector3(0.3, 0.12, 0.05), Vector3(0.42, 1.35, 0.15)], 0.012, "wood", 6)
	k.rbox(Vector3(0.38, 0.06, 0.07), Vector3(0.29, 0.1, 0.04), "red", 0.2, Vector3(0, 0, -0.1))
	for i in 12:
		k.box(Vector3(0.012, 0.09, 0.05), Vector3(0.13 + i * 0.03, 0.04 + i * 0.003, 0.04), Color(0.55, 0.42, 0.2), Vector3(0, 0, -0.1))

static func _hose_reel(k: Kit) -> void :

	k.box(Vector3(0.3, 0.3, 0.02), Vector3(0, 0, 0.01), "dark_steel")
	k.lathe([Vector2(0.06, -0.09), Vector2(0.22, -0.09), Vector2(0.22, -0.08), Vector2(0.07, -0.08), Vector2(0.07, 0.08), Vector2(0.22, 0.08), Vector2(0.22, 0.09), Vector2(0.06, 0.09)], Vector3(0, 0, -0.1), "yellow", 24, Vector3(PI * 0.5, 0, 0), true)
	for i in 4:
		k.torus(0.1 + i * 0.022, 0.011, Vector3(0, 0, -0.1 + (i % 2) * 0.03 - 0.015), "black", 20, 6, Vector3(PI * 0.5, 0, 0))
	k.tube([Vector3(0.0, -0.21, -0.1), Vector3(0.05, -0.5, -0.15), Vector3(0.1, -1.2, -0.2)], 0.012, "black", 8)
	k.cyl(0.015, 0.08, Vector3(0.1, -1.25, -0.2), "brass", 8)

static func _fluorescent(k: Kit) -> void :
	k.rbox(Vector3(1.3, 0.06, 0.16), Vector3(0, 0.03, 0), "white", 0.1)
	for x in [-0.04, 0.04]:
		k.cyl(0.014, 1.22, Vector3(0, -0.012, x), "emit:fff6e8:2.4", 10, Vector3(0, 0, PI * 0.5))
	for x in [-0.62, 0.62]:
		k.box(Vector3(0.03, 0.04, 0.12), Vector3(x, -0.01, 0), "grey")
	k.tube([Vector3(-0.5, 0.06, 0), Vector3(-0.5, 0.5, 0)], 0.003, "black", 4, false)
	k.tube([Vector3(0.5, 0.06, 0), Vector3(0.5, 0.5, 0)], 0.003, "black", 4, false)

static func _battery_charger(k: Kit) -> void :
	k.rbox(Vector3(0.3, 0.22, 0.2), Vector3(0, 0.11, 0), "red", 0.1)
	k.box(Vector3(0.22, 0.12, 0.004), Vector3(0, 0.13, -0.101), "black")
	_gauge(k, Vector3(-0.05, 0.14, -0.105), Vector3( - PI * 0.5, 0, 0), 0.035)
	k.cyl(0.018, 0.02, Vector3(0.07, 0.14, -0.11), "black", 10, Vector3(PI * 0.5, 0, 0))
	k.tube([Vector3(-0.15, 0.24, 0), Vector3(-0.15, 0.3, 0), Vector3(0.15, 0.3, 0), Vector3(0.15, 0.24, 0)], 0.01, "black", 6, false)
	for c in [["red", -0.05], ["black", 0.05]]:
		k.tube([Vector3(c[1], 0.05, -0.1), Vector3(c[1] * 3.0, 0.02, -0.25), Vector3(c[1] * 4.0, 0.02, -0.4)], 0.007, c[0], 6)
		k.rbox(Vector3(0.03, 0.02, 0.07), Vector3(c[1] * 4.0, 0.02, -0.44), c[0], 0.3)

static func _car_battery(k: Kit) -> void :
	k.rbox(Vector3(0.28, 0.19, 0.17), Vector3(0, 0.095, 0), "plastic_black", 0.06)
	k.rbox(Vector3(0.29, 0.02, 0.18), Vector3(0, 0.195, 0), Color(0.15, 0.15, 0.17), 0.1)
	k.cyl(0.013, 0.02, Vector3(-0.1, 0.215, 0.05), "red", 8)
	k.cyl(0.013, 0.02, Vector3(0.1, 0.215, 0.05), "dark_steel", 8)
	k.box(Vector3(0.16, 0.08, 0.002), Vector3(0, 0.1, -0.086), "white")
	k.box(Vector3(0.14, 0.02, 0.002), Vector3(0, 0.12, -0.0865), "blue")

static func _diag_cart(k: Kit) -> void :
	k.box(Vector3(0.5, 0.025, 0.4), Vector3(0, 0.15, 0), "grey")
	k.box(Vector3(0.5, 0.025, 0.4), Vector3(0, 0.7, 0), "grey")
	for x in [-0.23, 0.23]:
		for z in [-0.18, 0.18]:
			k.cyl(0.012, 0.8, Vector3(x, 0.45, z), "steel", 8)
			_caster(k, Vector3(x, 0, z), 0.04)
	k.rbox(Vector3(0.4, 0.15, 0.3), Vector3(0, 0.24, 0), Color(0.15, 0.18, 0.25), 0.1)

	k.push(Kit.T(Vector3(0, 1.0, 0.05), Vector3(-0.15, 0, 0)))
	k.rbox(Vector3(0.48, 0.32, 0.04), Vector3.ZERO, "plastic_black", 0.08)
	k.box(Vector3(0.42, 0.26, 0.004), Vector3(0, 0, -0.021), "emit:3070d8:1.2")
	k.box(Vector3(0.3, 0.012, 0.002), Vector3(-0.03, 0.06, -0.024), "emit:ffffff:1.6")
	k.box(Vector3(0.36, 0.006, 0.002), Vector3(0, -0.04, -0.024), "emit:60ff80:1.6")
	k.box(Vector3(0.36, 0.006, 0.002), Vector3(0, -0.07, -0.024), "emit:60ff80:1.6")
	k.pop()
	k.cyl(0.02, 0.15, Vector3(0, 0.78, 0.07), "dark_steel", 8)
	k.box(Vector3(0.38, 0.015, 0.14), Vector3(0, 0.72, -0.12), "plastic_black", Vector3(0.1, 0, 0))
	k.tube([Vector3(0.2, 0.7, -0.15), Vector3(0.3, 0.5, -0.3), Vector3(0.25, 0.2, -0.45)], 0.008, Color(0.2, 0.2, 0.25), 6)
	k.rbox(Vector3(0.08, 0.05, 0.03), Vector3(0.25, 0.18, -0.46), "yellow", 0.3)

static func _creeper(k: Kit) -> void :
	k.rbox(Vector3(0.45, 0.04, 1.0), Vector3(0, 0.1, 0), "black", 0.1)
	k.rbox(Vector3(0.4, 0.035, 0.85), Vector3(0, 0.135, 0.05), "red", 0.3)
	k.rbox(Vector3(0.25, 0.06, 0.16), Vector3(0, 0.16, -0.38), "red_dark", 0.4)
	for p in [Vector3(-0.18, 0, -0.42), Vector3(0.18, 0, -0.42), Vector3(-0.18, 0, 0), Vector3(0.18, 0, 0), Vector3(-0.18, 0, 0.42), Vector3(0.18, 0, 0.42)]:
		_caster(k, p, 0.032)

static func _stool(k: Kit) -> void :
	k.lathe([Vector2(0, 0.42), Vector2(0.16, 0.42), Vector2(0.17, 0.435), Vector2(0.16, 0.45), Vector2(0, 0.45)], Vector3.ZERO, "wood", 18, Vector3.ZERO, true)
	for i in 4:
		var a: = TAU * i / 4.0 + 0.4
		k.tube([Vector3(cos(a) * 0.1, 0.42, sin(a) * 0.1), Vector3(cos(a) * 0.17, 0.0, sin(a) * 0.17)], 0.014, "wood_dark", 6)
	k.torus(0.13, 0.008, Vector3(0, 0.15, 0), "wood_dark", 16, 4)


static func _tea_set(k: Kit) -> void :
	k.cyl(0.16, 0.008, Vector3(0, 0.004, 0), "chrome", 24)
	k.torus(0.16, 0.006, Vector3(0, 0.01, 0), "chrome", 24, 4)
	for i in 2:
		var p: = Vector3(-0.07 + i * 0.12, 0.008, 0.05 - i * 0.07)
		k.lathe([Vector2(0, 0), Vector2(0.032, 0), Vector2(0.034, 0.006), Vector2(0.02, 0.008)], p, "white", 14, Vector3.ZERO, true)
		k.lathe([Vector2(0.015, 0.008), Vector2(0.02, 0.03), Vector2(0.014, 0.05), Vector2(0.019, 0.075), Vector2(0.021, 0.085)], p, Color(0.55, 0.12, 0.04), 12, Vector3.ZERO, false)
		k.lathe([Vector2(0.017, 0.008), Vector2(0.022, 0.03), Vector2(0.016, 0.05), Vector2(0.021, 0.075), Vector2(0.023, 0.09)], p, "glass", 12, Vector3.ZERO, false)
		k.box(Vector3(0.002, 0.07, 0.004), p + Vector3(0.012, 0.08, 0), "chrome", Vector3(0, 0, -0.25))

	var t: = Vector3(0.0, 0.008, -0.07)
	k.lathe([Vector2(0, 0), Vector2(0.075, 0), Vector2(0.085, 0.04), Vector2(0.08, 0.1), Vector2(0.05, 0.13), Vector2(0.04, 0.14)], t, "chrome", 20, Vector3.ZERO, false)
	k.lathe([Vector2(0.035, 0.14), Vector2(0.055, 0.16), Vector2(0.058, 0.21), Vector2(0.04, 0.24), Vector2(0.0, 0.25)], t, "chrome", 18, Vector3.ZERO, false)
	k.sphere(0.012, t + Vector3(0, 0.255, 0), "black", 6)
	k.tube([t + Vector3(0.07, 0.04, 0), t + Vector3(0.11, 0.08, 0), t + Vector3(0.13, 0.12, 0)], [0.012, 0.009, 0.006], "chrome", 8)
	k.tube([t + Vector3(0.05, 0.18, 0), t + Vector3(0.085, 0.2, 0), t + Vector3(0.1, 0.22, 0)], [0.008, 0.006, 0.004], "chrome", 6)
	k.torus(0.05, 0.006, t + Vector3(-0.07, 0.1, 0), "black", 12, 4, Vector3(PI * 0.5, 0, 0), PI)

static func _radio(k: Kit) -> void :
	k.rbox(Vector3(0.32, 0.18, 0.12), Vector3(0, 0.09, 0), Color(0.35, 0.22, 0.12), 0.15)
	k.box(Vector3(0.14, 0.12, 0.004), Vector3(-0.07, 0.09, -0.061), Color(0.75, 0.7, 0.6))
	for i in 5:
		k.box(Vector3(0.12, 0.004, 0.002), Vector3(-0.07, 0.04 + i * 0.022, -0.064), Color(0.3, 0.25, 0.2))
	k.box(Vector3(0.1, 0.035, 0.004), Vector3(0.08, 0.12, -0.062), "emit:ffcf70:0.8")
	for i in 2:
		k.cyl(0.016, 0.015, Vector3(0.05 + i * 0.06, 0.05, -0.065), Color(0.85, 0.8, 0.7), 10, Vector3(PI * 0.5, 0, 0))
	k.tube([Vector3(0.12, 0.18, 0.02), Vector3(0.2, 0.45, 0.06)], 0.004, "chrome", 4)
	k.tube([Vector3(-0.12, 0.18, 0), Vector3(-0.12, 0.22, 0), Vector3(0.0, 0.22, 0)], 0.008, "black", 5, false)


static func _paint_cans(k: Kit) -> void :
	var cols: = [Color(0.75, 0.1, 0.1), Color(0.1, 0.25, 0.65), Color(0.95, 0.95, 0.95), Color(0.08, 0.08, 0.09), Color(0.95, 0.65, 0.1), Color(0.1, 0.45, 0.2)]
	for i in 6:
		var p: = Vector3(-0.25 + (i % 3) * 0.25, 0.0, -0.1 + (i / 3) * 0.22)
		k.lathe([Vector2(0, 0), Vector2(0.09, 0), Vector2(0.092, 0.01), Vector2(0.092, 0.17), Vector2(0.088, 0.18), Vector2(0.0, 0.18)], p, "alu", 16, Vector3.ZERO, true)
		k.cyl(0.091, 0.1, p + Vector3(0, 0.08, 0), cols[i], 16)
		k.torus(0.08, 0.004, p + Vector3(0, 0.181, 0), "alu", 16, 4)
		k.torus(0.07, 0.003, p + Vector3(0, 0.2, 0), "steel", 12, 3, Vector3(PI * 0.5, 0.0, 0), PI)

static func _mix_table(k: Kit) -> void :
	for x in [-0.45, 0.45]:
		for z in [-0.28, 0.28]:
			k.box(Vector3(0.04, 0.85, 0.04), Vector3(x, 0.425, z), "grey")
	k.rbox(Vector3(1.0, 0.04, 0.65), Vector3(0, 0.87, 0), "grey", 0.05)
	k.push(Kit.T(Vector3(-0.2, 0.89, 0.05)))
	_paint_cans(k)
	k.pop()

	k.rbox(Vector3(0.28, 0.05, 0.25), Vector3(0.3, 0.915, 0.0), "white", 0.2)
	k.cyl(0.1, 0.006, Vector3(0.3, 0.945, 0.02), "steel", 16)
	k.box(Vector3(0.09, 0.025, 0.004), Vector3(0.3, 0.91, -0.126), "emit:60ff80:1.6")
	k.lathe([Vector2(0, 0), Vector2(0.06, 0), Vector2(0.07, 0.12), Vector2(0.065, 0.12), Vector2(0.055, 0.005)], Vector3(0.3, 0.948, 0.02), "white", 14, Vector3.ZERO, true)
	for i in 4:
		k.box(Vector3(0.012, 0.25, 0.004), Vector3(0.42 + i * 0.015, 1.0, 0.2), "wood_light", Vector3(0, 0, 0.1 * i))

static func _ir_dryer(k: Kit) -> void :

	for i in 4:
		var a: = TAU * i / 4.0 + 0.3
		k.tube([Vector3(0, 0.06, 0), Vector3(cos(a) * 0.35, 0.04, sin(a) * 0.35)], 0.02, "dark_steel", 6)
		_caster(k, Vector3(cos(a) * 0.35, -0.04, sin(a) * 0.35), 0.035)
	k.cyl(0.03, 1.6, Vector3(0, 0.85, 0), "steel", 10)
	for y in [1.25, 1.65]:
		k.push(Kit.T(Vector3(0, y, -0.12), Vector3(0.3, 0, 0)))
		k.rbox(Vector3(0.62, 0.32, 0.08), Vector3.ZERO, "dark_steel", 0.08)
		for j in 3:
			k.cyl(0.016, 0.55, Vector3(0, -0.09 + j * 0.09, -0.045), "emit:ff5020:0.3", 8, Vector3(0, 0, PI * 0.5))
		k.box(Vector3(0.58, 0.28, 0.004), Vector3(0, 0, -0.035), "alu")
		k.pop()


static func _parts_corner(k: Kit) -> void :
	k.box(Vector3(0.04, 0.04, 1.6), Vector3(0, 1.9, 0.0), "dark_steel")
	k.tube([Vector3(0, 1.85, -0.7), Vector3(0, 1.6, -0.5), Vector3(0, 1.55, 0.1)], 0.025, "iron", 8)
	k.lathe([Vector2(0, -0.22), Vector2(0.08, -0.2), Vector2(0.1, -0.15), Vector2(0.1, 0.15), Vector2(0.08, 0.2), Vector2(0, 0.22)], Vector3(0, 1.55, 0.35), "iron", 14, Vector3(PI * 0.5, 0, 0), false)
	k.tube([Vector3(0, 1.55, 0.57), Vector3(0, 1.5, 0.75)], 0.022, "chrome", 8)

	k.push(Kit.T(Vector3(0.25, 0.0, -0.1), Vector3(0, 0, 0.12)))
	k.rbox(Vector3(0.06, 0.65, 1.05), Vector3(0, 0.38, 0), Color(0.55, 0.12, 0.1), 0.12)
	k.box(Vector3(0.02, 0.4, 0.8), Vector3(0, 0.95, -0.05), Color(0.55, 0.12, 0.1))
	k.box(Vector3(0.012, 0.36, 0.72), Vector3(0, 0.95, -0.05), "glass")
	k.box(Vector3(0.02, 0.025, 0.12), Vector3(-0.035, 0.52, -0.35), "chrome")
	k.pop()

	k.push(Kit.T(Vector3(0.45, 0.0, 0.4), Vector3(0, 0.0, 0.15)))
	k.rbox(Vector3(0.12, 0.28, 1.5), Vector3(0, 0.14, 0), Color(0.75, 0.75, 0.78), 0.3)
	k.box(Vector3(0.02, 0.06, 0.6), Vector3(-0.06, 0.15, 0), "black")
	k.pop()



static func _tool_anahtar(k: Kit) -> void :

	k.extrude(_wrench_poly(0.26), 0.007, Vector3(0, -0.06, 0), "chrome", Vector3(0, 0, PI * 0.5))
	k.box(Vector3(0.02, 0.12, 0.009), Vector3(0, -0.06, 0), "steel")

static func _tool_cekic(k: Kit) -> void :
	k.lathe([Vector2(0, 0.06), Vector2(0.017, 0.06), Vector2(0.019, 0.0), Vector2(0.017, -0.08), Vector2(0.013, -0.2), Vector2(0.015, -0.26), Vector2(0, -0.26)], Vector3.ZERO, "wood", 10, Vector3.ZERO, false)
	k.lathe([Vector2(0.0205, 0.06), Vector2(0.021, -0.07)], Vector3.ZERO, "rubber", 10, Vector3.ZERO, true)
	k.push(Kit.T(Vector3(0, -0.27, 0)))
	k.rbox(Vector3(0.1, 0.035, 0.035), Vector3(0.0, 0.0, 0), "dark_steel", 0.12)
	k.cyl(0.021, 0.025, Vector3(0.06, 0.0, 0), "steel", 14, Vector3(0, 0, PI * 0.5))
	k.cyl(0.017, 0.05, Vector3(-0.07, 0.0, 0), "dark_steel", 10, Vector3(0, 0, PI * 0.5), 0.008)
	k.pop()

static func _tool_tornavida(k: Kit) -> void :
	var p: Array = [Vector2(0, 0.05), Vector2(0.012, 0.05), Vector2(0.016, 0.04)]
	for i in 5:
		p.append_array([Vector2(0.017, 0.03 - i * 0.015), Vector2(0.015, 0.023 - i * 0.015)])
	p.append_array([Vector2(0.014, -0.05), Vector2(0.008, -0.06), Vector2(0, -0.06)])
	k.lathe(p, Vector3.ZERO, "yellow", 10, Vector3.ZERO, true)
	k.cyl(0.0035, 0.12, Vector3(0, -0.12, 0), "chrome", 6)
	k.box(Vector3(0.006, 0.012, 0.0012), Vector3(0, -0.185, 0), "chrome")

static func _tool_zimpara(k: Kit) -> void :

	k.lathe([Vector2(0, 0.03), Vector2(0.03, 0.028), Vector2(0.045, 0.0), Vector2(0.05, -0.04), Vector2(0.06, -0.06)], Vector3.ZERO, "blue", 14, Vector3.ZERO, false)
	k.cyl(0.065, 0.035, Vector3(0, -0.08, 0), "plastic_black", 18)
	k.cyl(0.07, 0.012, Vector3(0, -0.103, 0), Color(0.75, 0.6, 0.35), 18)
	k.rbox(Vector3(0.05, 0.05, 0.09), Vector3(0, -0.06, 0.1), "plastic_black", 0.25)
	k.tube([Vector3(0, -0.05, -0.06), Vector3(0, 0.0, -0.12), Vector3(0, 0.15, -0.14)], 0.009, "black", 6)

static func _tool_kaynak(k: Kit) -> void :
	var p: Array = [Vector2(0, 0.08), Vector2(0.016, 0.08)]
	for i in 4:
		p.append_array([Vector2(0.021, 0.06 - i * 0.03), Vector2(0.018, 0.045 - i * 0.03)])
	p.append_array([Vector2(0.016, -0.07), Vector2(0, -0.07)])
	k.lathe(p, Vector3.ZERO, "plastic_black", 12, Vector3.ZERO, true)
	k.rbox(Vector3(0.012, 0.03, 0.018), Vector3(0, -0.01, 0.022), "red", 0.3)
	k.tube([Vector3(0, -0.07, 0), Vector3(0, -0.12, 0.01), Vector3(0, -0.16, 0.05), Vector3(0, -0.18, 0.09)], 0.009, "steel", 8)
	k.cyl(0.016, 0.045, Vector3(0, -0.195, 0.11), "brass", 12, Vector3(0.95, 0, 0), 0.011)
	k.tube([Vector3(0, 0.08, 0), Vector3(0, 0.2, -0.02), Vector3(0, 0.4, -0.05)], 0.014, "black", 8)

static func _tool_yag_bidonu(k: Kit) -> void :
	k.rbox(Vector3(0.07, 0.21, 0.16), Vector3(0, -0.14, 0.0), "yellow", 0.2)
	k.torus(0.035, 0.009, Vector3(0, -0.02, -0.01), "yellow", 10, 5, Vector3(0, PI * 0.5, PI * 0.5), PI)
	k.cyl(0.018, 0.03, Vector3(0, -0.02, 0.055), "plastic_black", 10)
	k.box(Vector3(0.002, 0.1, 0.1), Vector3(-0.036, -0.15, 0.0), "white")
	k.box(Vector3(0.002, 0.03, 0.08), Vector3(-0.0365, -0.12, 0.0), "red")

static func _tool_supurge(k: Kit) -> void :
	k.cyl(0.013, 1.25, Vector3(0, -0.45, 0), "wood", 8)
	k.rbox(Vector3(0.38, 0.05, 0.07), Vector3(0, -1.07, 0), "red", 0.2)
	for i in 14:
		k.box(Vector3(0.012, 0.1, 0.055), Vector3(-0.17 + i * 0.026, -1.14, 0), Color(0.55, 0.42, 0.2))

static func _tool_bijon(k: Kit) -> void :

	k.lathe([Vector2(0, -0.08), Vector2(0.03, -0.08), Vector2(0.037, -0.06), Vector2(0.038, 0.06), Vector2(0.034, 0.08), Vector2(0.0, 0.08)], Vector3(0, 0.075, 0.0), "plastic_black", 16, Vector3(PI * 0.5, 0, 0), false)
	k.lathe([Vector2(0, 0.08), Vector2(0.034, 0.08), Vector2(0.03, 0.14), Vector2(0.022, 0.15), Vector2(0, 0.15)], Vector3(0, 0.075, 0.0), "dark_steel", 16, Vector3(PI * 0.5, 0, 0), false)
	k.box(Vector3(0.014, 0.014, 0.03), Vector3(0, 0.075, 0.165), "dark_steel")
	k.cyl(0.018, 0.045, Vector3(0, 0.075, 0.2), "chrome", 6, Vector3(PI * 0.5, 0, 0))
	k.rbox(Vector3(0.04, 0.13, 0.05), Vector3(0, 0.0, -0.03), "plastic_black", 0.25, Vector3(0.22, 0, 0))
	k.rbox(Vector3(0.015, 0.035, 0.015), Vector3(0, 0.03, 0.005), "red", 0.3, Vector3(0.2, 0, 0))
	k.cyl(0.014, 0.03, Vector3(0, -0.075, -0.045), "brass", 8)
	k.tube([Vector3(0, -0.09, -0.045), Vector3(0, -0.2, -0.02), Vector3(0, -0.4, 0.02)], 0.009, "yellow", 6)
	k.cyl(0.012, 0.02, Vector3(0.0, 0.11, -0.07), "red", 8, Vector3(PI * 0.5, 0, 0))

static func _tool_boya_tab(k: Kit) -> void :

	k.rbox(Vector3(0.035, 0.05, 0.12), Vector3(0, 0.07, 0.03), "chrome", 0.15)
	k.cyl(0.018, 0.03, Vector3(0, 0.07, 0.1), "chrome", 14, Vector3(PI * 0.5, 0, 0))
	k.box(Vector3(0.05, 0.01, 0.012), Vector3(0, 0.07, 0.118), "chrome")
	k.cyl(0.006, 0.01, Vector3(0, 0.07, 0.12), "brass", 8, Vector3(PI * 0.5, 0, 0))
	k.rbox(Vector3(0.03, 0.11, 0.035), Vector3(0, -0.005, -0.01), "chrome", 0.2, Vector3(0.18, 0, 0))
	k.tube([Vector3(0, 0.05, 0.045), Vector3(0, 0.0, 0.055), Vector3(0, -0.035, 0.045)], 0.006, "chrome", 6)
	k.lathe([Vector2(0.008, 0.0), Vector2(0.03, 0.02), Vector2(0.042, 0.06), Vector2(0.042, 0.1), Vector2(0.03, 0.105), Vector2(0, 0.105)], Vector3(0, 0.09, 0.04), "glass", 14, Vector3.ZERO, false)
	k.cyl(0.03, 0.04, Vector3(0, 0.12, 0.04), Color(0.8, 0.2, 0.15), 12)
	k.cyl(0.031, 0.01, Vector3(0, 0.2, 0.04), "chrome", 14)
	k.cyl(0.01, 0.025, Vector3(0, -0.06, -0.02), "brass", 8)


static func _hood_stand(k: Kit) -> void :

	for x in [-0.4, 0.4]:
		k.tube([Vector3(x, 0, -0.35), Vector3(x * 0.8, 0.85, 0.0), Vector3(x, 0, 0.35)], 0.016, "dark_steel", 6, false)
	k.box(Vector3(0.9, 0.03, 0.04), Vector3(0, 0.85, 0), "dark_steel")
	k.push(Kit.T(Vector3(0, 0.95, 0), Vector3(0.18, 0, 0)))
	k.rbox(Vector3(1.25, 0.04, 1.0), Vector3.ZERO, Color(0.6, 0.62, 0.64), 0.35)
	k.rbox(Vector3(0.4, 0.012, 0.3), Vector3(0.15, 0.022, -0.1), Color(0.72, 0.7, 0.62), 0.6)
	k.rbox(Vector3(0.25, 0.012, 0.2), Vector3(-0.3, 0.022, 0.2), Color(0.35, 0.36, 0.4), 0.6)
	k.pop()

static func _anvil(k: Kit) -> void :
	k.lathe([Vector2(0, 0), Vector2(0.24, 0), Vector2(0.22, 0.05), Vector2(0.18, 0.55), Vector2(0.2, 0.6), Vector2(0, 0.6)], Vector3.ZERO, "wood_dark", 14, Vector3.ZERO, false)
	var prof: = PackedVector2Array([Vector2(-0.3, 0.0), Vector2(0.18, 0.0), Vector2(0.2, 0.06), Vector2(0.38, 0.13), Vector2(0.44, 0.17), Vector2(0.2, 0.2), Vector2(-0.3, 0.2), Vector2(-0.34, 0.16)])
	k.extrude(prof, 0.13, Vector3(-0.03, 0.62, 0), "iron", Vector3.ZERO)
	k.box(Vector3(0.24, 0.08, 0.2), Vector3(-0.05, 0.64, 0), "iron")
	k.rbox(Vector3(0.12, 0.03, 0.035), Vector3(0.05, 0.84, 0.03), "dark_steel", 0.1, Vector3(0, 0.5, 0))
	k.cyl(0.012, 0.25, Vector3(0.0, 0.85, 0.12), "wood", 8, Vector3(0, 0.5, PI * 0.5))

static func _paint_shelf(k: Kit) -> void :
	var W: = 1.1
	for x in [ - W * 0.5, W * 0.5]:
		for z in [-0.18, 0.18]:
			k.box(Vector3(0.03, 1.8, 0.03), Vector3(x, 0.9, z), "grey")
	var r: = RandomNumberGenerator.new()
	r.seed = 5
	for yi in 4:
		var y: = 0.1 + yi * 0.5
		k.box(Vector3(W, 0.02, 0.4), Vector3(0, y, 0), "grey")
		for i in 5:
			var p: = Vector3(-0.42 + i * 0.21, y + 0.01, (r.randf() - 0.5) * 0.1)
			var c: = Color.from_hsv(r.randf(), 0.75, 0.85)
			k.lathe([Vector2(0, 0), Vector2(0.08, 0), Vector2(0.082, 0.16), Vector2(0.075, 0.17), Vector2(0, 0.17)], p, "alu", 14, Vector3.ZERO, true)
			k.cyl(0.0825, 0.09, p + Vector3(0, 0.075, 0), c, 14)

static func _exhaust_fan(k: Kit) -> void :

	k.box(Vector3(1.2, 1.2, 0.08), Vector3(0, 0, 0.04), "dark_steel")
	k.lathe([Vector2(0.5, 0.0), Vector2(0.52, 0.02), Vector2(0.52, 0.22), Vector2(0.5, 0.24)], Vector3.ZERO, "grey", 28, Vector3( - PI * 0.5, 0, 0), true)
	k.cyl(0.08, 0.12, Vector3(0, 0, -0.12), "dark_steel", 14, Vector3(PI * 0.5, 0, 0))
	for i in 5:
		var a: = TAU * i / 5.0
		k.box(Vector3(0.42, 0.12, 0.012), Vector3(cos(a) * 0.25, sin(a) * 0.25, -0.12), "alu", Vector3(0.35, 0, a))
	for i in 7:
		k.box(Vector3(1.0, 0.012, 0.012), Vector3(0, -0.45 + i * 0.15, -0.25), "steel")
		k.box(Vector3(0.012, 1.0, 0.012), Vector3(-0.45 + i * 0.15, 0, -0.25), "steel")

static func _masking_stand(k: Kit) -> void :
	for z in [-0.35, 0.35]:
		k.tube([Vector3(-0.2, 0, z), Vector3(0, 0.95, z), Vector3(0.2, 0, z)], 0.015, "steel", 6, false)
	for y in [0.55, 0.9]:
		k.cyl(0.012, 0.75, Vector3(0, y, 0), "steel", 6, Vector3(PI * 0.5, 0, 0))
		k.lathe([Vector2(0.015, -0.32), Vector2(0.075, -0.32), Vector2(0.075, 0.32), Vector2(0.015, 0.32)], Vector3(0, y, 0), Color(0.86, 0.8, 0.62), 16, Vector3(PI * 0.5, 0, 0), true)
	k.box(Vector3(0.004, 0.5, 0.6), Vector3(0.08, 0.6, 0), Color(0.86, 0.8, 0.62), Vector3(0, 0, 0.1))

static func _engine_hung(k: Kit) -> void :
	_engine_body(k)

static func _tea_corner(k: Kit) -> void :
	_stool(k)
