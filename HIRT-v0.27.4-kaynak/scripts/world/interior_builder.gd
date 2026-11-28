class_name InteriorBuilder
extends RefCounted






const HOME_O: = Vector3(440, 0, 0)   # v0.26: pist deposu kaldırıldı; ev iç mekânı sınır duvarının (x 400) ötesine taşındı
const PD_O: = Vector3(300, 0, 80)
const KOSE_RECT: = Rect2(-63.5, -31.5, 18.0, 22.0)

const PD_LOBBY: = Rect2(-12.0, 2.0, 16.0, 7.2)
const PD_CELL1: = Rect2(4.2, 3.6, 2.6, 5.4)



static func wall(w: WorldBuilder, a: Vector3, b: Vector3, h: float, mat: Material, gaps: Array = [], t: float = 0.15, lintel: bool = true) -> void :
	var along_x: = absf(b.x - a.x) > absf(b.z - a.z)
	var length: = absf(b.x - a.x) if along_x else absf(b.z - a.z)
	var dir: = (b - a).normalized()
	var cuts: Array = [0.0]
	var sorted_gaps: = gaps.duplicate()
	sorted_gaps.sort_custom( func(x, y): return x[0] < y[0])
	for g in sorted_gaps:
		cuts.append(g[0])
		cuts.append(g[1])
	cuts.append(length)
	for i in range(0, cuts.size(), 2):
		var s0: float = cuts[i]
		var s1: float = cuts[i + 1]
		if s1 - s0 < 0.02:
			continue
		var mid: Vector3 = a + dir * ((s0 + s1) * 0.5)
		var size: = Vector3(s1 - s0, h, t) if along_x else Vector3(t, h, s1 - s0)
		w.box(size, Vector3(mid.x, h * 0.5, mid.z), mat)

	if lintel:
		for g in sorted_gaps:
			var gl: float = g[1] - g[0]
			var gm: Vector3 = a + dir * ((float(g[0]) + float(g[1])) * 0.5)
			var lh: = h - 2.15
			if lh > 0.05:
				var sz: = Vector3(gl, lh, t) if along_x else Vector3(t, lh, gl)
				# v0.37.1: kapı üstü duvar artık çarpışır — kamera içinden geçip duvarın öbür yüzünde kalıyor,
				# oyuncu kapıdan geçerken duvarın arkasında kayboluyordu
				w.box(sz, Vector3(gm.x, 2.15 + lh * 0.5, gm.z), mat, true)

## v0.32.0: kapı kasası — duvar boşluğunun iki yanına söve, üstüne başlık. leaf_sign != 0 ise
## açık duran ahşap kapı kanadı da eklenir (+1 / -1: hangi tarafa açıldığı).
static func door_frame(w: WorldBuilder, a: Vector3, b: Vector3, s0: float, s1: float, t: float, trim: Material,
		leaf_mat: Material = null, leaf_sign: float = 0.0, h: float = 2.15) -> void:
	var along_x: = absf(b.x - a.x) > absf(b.z - a.z)
	var dir: = (b - a).normalized()
	var dep: = t + 0.07
	for sv in [s0 + 0.05, s1 - 0.05]:
		var c: Vector3 = a + dir * sv
		w.box(Vector3(0.1, h, dep) if along_x else Vector3(dep, h, 0.1), Vector3(c.x, h * 0.5, c.z), trim, false)
	var m: Vector3 = a + dir * ((s0 + s1) * 0.5)
	var gl: = s1 - s0
	w.box(Vector3(gl, 0.12, dep) if along_x else Vector3(dep, 0.12, gl), Vector3(m.x, h - 0.06, m.z), trim, false)
	# eşik
	w.box(Vector3(gl - 0.2, 0.02, t + 0.02) if along_x else Vector3(t + 0.02, 0.02, gl - 0.2), Vector3(m.x, 0.01, m.z), trim, false)
	if leaf_mat != null and leaf_sign != 0.0:
		var hinge: Vector3 = a + dir * (s1 - 0.1)
		var yaw: = 0.0 if along_x else - PI * 0.5
		if (b - a).dot(Vector3(1, 0, 1)) < 0.0:
			yaw += PI
		var leaf: = PlacesBuilder.door_leaf(w, Vector3(hinge.x, 0.02, hinge.z), yaw, gl - 0.2, h - 0.14, 0.045, leaf_mat, leaf_sign)
		leaf.rotation.y = yaw + leaf_sign * deg_to_rad(95.0)

## Duvarsız (cam bölme vb.) boşluğun üstüne duvar rengi başlık.
static func lintel_box(w: WorldBuilder, a: Vector3, b: Vector3, s0: float, s1: float, H: float, t: float, mat: Material) -> void:
	var along_x: = absf(b.x - a.x) > absf(b.z - a.z)
	var m: Vector3 = a + (b - a).normalized() * ((s0 + s1) * 0.5)
	var lh: = H - 2.15
	w.box(Vector3(s1 - s0, lh, t) if along_x else Vector3(t, lh, s1 - s0), Vector3(m.x, 2.15 + lh * 0.5, m.z), mat, true)

static func rot_x_disc(w: WorldBuilder, r: float, pos: Vector3, mat: Material, thick: float = 0.012) -> void :
	var c: = CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = thick
	c.radial_segments = 16
	c.rings = 1
	w._batch(c, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), pos), mat)

static func omni(w: WorldBuilder, pos: Vector3, rng_m: float, energy: float, col: Color = Color(1, 0.9, 0.75)) -> OmniLight3D:
	var l: = OmniLight3D.new()
	l.position = w.fp(pos)
	l.omni_range = rng_m
	l.light_energy = energy
	l.light_color = col
	l.shadow_enabled = false


	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 10.0
	w.geo_root.add_child(l)
	return l


static func sofa(w: WorldBuilder, center: Vector3, length: float, along_x: bool, facing: Vector3, fabric: Material, pillow: Material) -> void :
	var depth: = 0.85
	var sz: = Vector3(length, 0.42, depth) if along_x else Vector3(depth, 0.42, length)
	w.box(sz, center + Vector3(0, 0.21, 0), fabric)
	var back: = center - facing * (depth * 0.5 - 0.1)
	var bsz: = Vector3(length, 0.5, 0.2) if along_x else Vector3(0.2, 0.5, length)
	w.box(bsz, back + Vector3(0, 0.62, 0), fabric, false)
	var n: = int(length / 0.8)
	for k in n:
		var off: = - length * 0.5 + 0.4 + k * (length - 0.8) / maxf(1.0, n - 1.0)
		var pp: = back + facing * 0.18 + (Vector3(off, 0, 0) if along_x else Vector3(0, 0, off)) + Vector3(0, 0.62, 0)
		w.box(Vector3(0.42, 0.36, 0.14) if along_x else Vector3(0.14, 0.36, 0.42), pp, pillow, false)


const HOME_GLB: = "res://assets/ev/ev.glb"
const HOME_LAYOUT: = "res://assets/ev/ev_yerlesim.json"

static func home_layout() -> Dictionary:
	if not FileAccess.file_exists(HOME_LAYOUT):
		return {}
	var f: = FileAccess.open(HOME_LAYOUT, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}

## v0.72.0: ev Blender'da tasarlandı (assets/ev/ev.glb). Görsel model glb'den, çarpışma kutuları / ışıklar / etiketler /
## etkileşim noktaları ev_yerlesim.json'dan gelir (ikisi de aynı Blender betiğiyle üretilir: ev_blender/ev_tasarim.py).
static func _build_home_blender(w: WorldBuilder, data: Dictionary) -> void:
	var o: = HOME_O
	var inst: Node3D = (load(HOME_GLB) as PackedScene).instantiate()
	inst.name = "EvBlender"
	inst.position = w.fp(o)
	w.geo_root.add_child(inst)
	var stray: = inst.find_child("Cube", true, false)
	if stray != null:
		stray.free()
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var m: = mi as MeshInstance3D
		var nm: = String(m.name)
		if nm.contains("pencere") or nm.contains("lamba") or nm.contains("ekran") or nm.contains("tul") or nm.contains("cam"):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in data.get("colliders", []):
		var cs: = CollisionShape3D.new()
		var sh: = BoxShape3D.new()
		sh.size = Vector3(c[3], c[4], c[5])
		cs.shape = sh
		cs.transform = Transform3D(Basis(Vector3.UP, float(c[6])), w.fp(o + Vector3(c[0], c[1], c[2])))
		w._static_body.add_child(cs)
	for l in data.get("lights", []):
		omni(w, o + Vector3(l[0], l[1], l[2]), float(l[3]), float(l[4]), Color(l[5][0], l[5][1], l[5][2]))
	for lb in data.get("labels", []):
		w.label(str(lb[0]), o + Vector3(lb[1], lb[2], lb[3]), 22, Color(1.0, 0.88, 0.6), float(lb[4]), 5)
	var pts: Dictionary = data.get("points", {})
	for k in pts:
		var v: Array = pts[k]
		w.points[k] = o + Vector3(v[0], v[1], v[2])
	w.safe_zones.append([o + Vector3(-6.0, 0, 0), 16.5])
	# v0.77.2: giriş kapısı boşluğu kapı kanadıyla kapatılır — eskiden açık kalıyordu, dışarısı boşluk olduğu için
	# oyuncu kapıdan geçip aşağı düşüyordu. Çıkış yine "home_exit" etkileşimiyle (E) olur.
	for d in data.get("doors", []):
		if str(d[0]) != "giris":
			continue
		var x: = float(d[2])
		var z0: = float(d[3])
		var z1: = float(d[4])
		var zc: = (z0 + z1) * 0.5
		var wd: = z1 - z0 - 0.14
		var leaf: = Tex.color_mat(Color(0.3, 0.19, 0.11), 0.55)
		var brass: = Tex.color_mat(Color(0.82, 0.66, 0.3), 0.3, 0.9)
		w.box(Vector3(0.06, 2.2, wd), o + Vector3(x, 1.1, zc), leaf, true)
		for k in 2:
			w.box(Vector3(0.012, 0.8, wd - 0.24), o + Vector3(x - 0.035, 0.65 + k * 0.95, zc), Tex.color_mat(Color(0.25, 0.15, 0.09), 0.6), false)
		w.box(Vector3(0.06, 0.03, 0.14), o + Vector3(x - 0.06, 1.0, zc + wd * 0.38), brass, false)
		w.box(Vector3(0.02, 0.06, 0.06), o + Vector3(x - 0.035, 1.0, zc + wd * 0.42), brass, false)
		w.box(Vector3(0.2, 2.25, z1 - z0 + 0.4), o + Vector3(x + 0.18, 1.12, zc), leaf, true)

static func build_home(w: WorldBuilder) -> void :
	if ResourceLoader.exists(HOME_GLB):
		var data: = home_layout()
		if not data.is_empty():
			_build_home_blender(w, data)
			return
	var o: = HOME_O
	var H: = 2.8
	var paint: = Tex.color_mat(Color(0.93, 0.89, 0.8), 0.9)
	var paint_room: = Tex.color_mat(Color(0.78, 0.85, 0.8), 0.9)
	var paint_kid: = Tex.color_mat(Color(0.75, 0.82, 0.95), 0.9)
	var tile_k: = Tex.pbr("tiles", Vector3(0.6, 0.6, 0.6), Tex.tiles(Color(0.9, 0.88, 0.84), Color(0.72, 0.7, 0.66)), 1.0)
	var parquet: = Tex.pbr("parquet", Vector3(1.6, 1.6, 1.6), Tex.tiles(Color(0.55, 0.38, 0.25), Color(0.5, 0.34, 0.22)), 1.0)
	var wood: Material = w.m_wood
	var dark_wood: = Tex.color_mat(Color(0.28, 0.17, 0.1), 0.55)
	var white: = Tex.color_mat(Color(0.95, 0.95, 0.93), 0.4)
	var metal: = Tex.color_mat(Color(0.75, 0.76, 0.78), 0.25, 0.8)
	var glass: = Tex.color_mat(Color(0.6, 0.75, 0.85, 0.3), 0.05)
	var window_mat: = Tex.emissive_mat(Color(0.75, 0.86, 1.0), 0.9)
	var tul: = Tex.color_mat(Color(0.97, 0.97, 0.95, 0.55), 0.9)
	var curtain: = Tex.color_mat(Color(0.5, 0.12, 0.14), 0.9)
	var velvet: = Tex.color_mat(Color(0.22, 0.32, 0.22), 0.95)
	var pillow: = Tex.color_mat(Color(0.75, 0.6, 0.3), 0.95)
	var rug_red: = Tex.color_mat(Color(0.55, 0.1, 0.1), 0.95)
	var rug_blue: = Tex.color_mat(Color(0.12, 0.16, 0.35), 0.95)
	var rug_cream: = Tex.color_mat(Color(0.88, 0.8, 0.62), 0.95)

	w.box(Vector3(13.2, 0.2, 10.2), o + Vector3(0, -0.1, 0), parquet)
	w.box(Vector3(6.0, 0.012, 4.4), o + Vector3(3.5, 0.007, -2.8), tile_k, false)
	w.box(Vector3(13.2, 0.6, 10.2), o + Vector3(0, H + 0.3, 0), paint, true)

	wall(w, o + Vector3(-6.5, 0, -5), o + Vector3(6.5, 0, -5), H, paint)
	wall(w, o + Vector3(-6.5, 0, 5), o + Vector3(6.5, 0, 5), H, paint)

	wall(w, o + Vector3(-6.5, 0, -5), o + Vector3(-6.5, 0, 5), H, paint, [[5.0, 5.95]])
	wall(w, o + Vector3(6.5, 0, -5), o + Vector3(6.5, 0, 5), H, paint)



	wall(w, o + Vector3(-6.5, 0, 1.0), o + Vector3(6.5, 0, 1.0), H, paint, [[2.5, 3.4], [5.4, 6.3], [8.85, 10.1], [11.85, 12.7]])   # v0.27.3: anne-baba odası kapısı genişledi
	wall(w, o + Vector3(-2.2, 0, 1.0), o + Vector3(-2.2, 0, 5.0), H, paint_room)
	wall(w, o + Vector3(1.8, 0, 1.0), o + Vector3(1.8, 0, 5.0), H, paint_kid)
	wall(w, o + Vector3(4.6, 0, 1.0), o + Vector3(4.6, 0, 5.0), H, paint)

	w.box(Vector3(0.02, H, 3.9), o + Vector3(-6.41, H * 0.5, 3.0), paint_room, false)
	w.box(Vector3(4.2, H, 0.02), o + Vector3(-4.35, H * 0.5, 4.91), paint_room, false)
	w.box(Vector3(3.9, H, 0.02), o + Vector3(-0.2, H * 0.5, 4.91), paint_kid, false)

	wall(w, o + Vector3(0.5, 0, -5.0), o + Vector3(0.5, 0, -0.6), H, paint, [[0.6, 1.6]])
	wall(w, o + Vector3(2.4, 0, -0.6), o + Vector3(6.5, 0, -0.6), H, paint)

	for dd in [[o + Vector3(2.95, 2.35, 0.9), "ANNEMLERİN ODASI"], [o + Vector3(5.85, 2.35, 0.9), "BANYO"]]:
		w.label(dd[1], dd[0], 20, Color(0.95, 0.9, 0.8), PI, 4)
	_home_extra_rooms(w, o, H, paint, parquet, dark_wood, white, metal, wood, window_mat, tul, curtain, velvet, pillow, rug_red, rug_blue, rug_cream)

	w.box(Vector3(0.08, 2.15, 1.0), o + Vector3(6.44, 1.075, 0.2), dark_wood, false)
	w.box(Vector3(0.05, 0.05, 0.16), o + Vector3(6.38, 1.0, -0.15), metal, false)
	w.box(Vector3(0.9, 0.01, 0.6), o + Vector3(5.9, 0.012, 0.2), Tex.color_mat(Color(0.35, 0.22, 0.12), 1.0), false)
	w.box(Vector3(1.1, 0.5, 0.35), o + Vector3(3.6, 0.25, 0.8), wood)
	for k in 4:
		w.box(Vector3(0.12, 0.08, 0.26), o + Vector3(3.2 + k * 0.25, 0.54, 0.78), Tex.color_mat(Color.from_hsv(0.05 * k, 0.3, 0.25 + 0.15 * (k % 2))), false)
	w.box(Vector3(0.6, 0.9, 0.03), o + Vector3(3.6, 1.6, 0.97), Tex.color_mat(Color(0.8, 0.88, 0.92), 0.04, 0.9), false)
	for k in 3:
		w.box(Vector3(0.05, 0.05, 0.1), o + Vector3(5.0 + k * 0.3, 1.75, -0.52), metal, false)
	w.box(Vector3(0.45, 0.9, 0.12), o + Vector3(5.3, 1.25, -0.48), Tex.color_mat(Color(0.2, 0.22, 0.28)), false)



	# v0.71.0: modern salon — L köşe koltuk (TV'ye bakan), iki berjer, alçak mermer orta sehpa, tek büyük halı
	_modern_living(w, o, white, metal)
	var tea: = Tex.color_mat(Color(0.62, 0.18, 0.06, 0.85), 0.05)

	w.box(Vector3(0.5, 0.5, 1.9), o + Vector3(0.2, 0.25, -1.8), dark_wood)
	w.box(Vector3(0.06, 0.78, 1.32), o + Vector3(0.25, 1.05, -1.8), Tex.color_mat(Color(0.03, 0.03, 0.035), 0.15, 0.3), false)
	var screen: = Tex.emissive_mat(Color(0.35, 0.5, 0.75), 0.6)
	w.box(Vector3(0.01, 0.7, 1.24), o + Vector3(0.215, 1.05, -1.8), screen, false)
	w.tv_spots.append({"c": o + Vector3(0.21, 1.05, -1.8), "n": Vector3(-1, 0, 0), "size": Vector2(1.24, 0.7), "ad": "Evdeki televizyon"})
	w.box(Vector3(0.2, 0.3, 0.2), o + Vector3(0.2, 0.65, -2.55), Tex.color_mat(Color(0.1, 0.1, 0.1)), false)
	w.box(Vector3(0.25, 0.08, 0.15), o + Vector3(0.2, 0.54, -1.2), Tex.color_mat(Color(0.12, 0.12, 0.12)), false)

	w.box(Vector3(1.6, 1.9, 0.45), o + Vector3(-1.2, 0.95, -4.75), dark_wood)
	w.box(Vector3(1.4, 1.0, 0.02), o + Vector3(-1.2, 1.35, -4.52), glass, false)
	for row in 2:
		for k in 5:
			rot_x_disc(w, 0.08, o + Vector3(-1.75 + k * 0.27, 1.05 + row * 0.45, -4.62), white, 0.01)

	w.box(Vector3(1.8, 1.3, 0.04), o + Vector3(-3.9, 1.55, -4.97), window_mat, false)
	w.box(Vector3(1.9, 0.06, 0.12), o + Vector3(-3.9, 0.88, -4.9), white, false)
	w.box(Vector3(1.9, 1.6, 0.02), o + Vector3(-3.9, 1.55, -4.86), tul, false)
	for sx in [-1.2, 1.2]:
		w.box(Vector3(0.5, 2.3, 0.05), o + Vector3(-3.9 + sx, 1.3, -4.83), curtain, false)
	w.box(Vector3(2.8, 0.05, 0.05), o + Vector3(-3.9, 2.5, -4.85), metal, false)

	rot_x_disc(w, 0.17, o + Vector3(-1.2, 2.25, -4.5), white, 0.03)
	w.box(Vector3(0.012, 0.13, 0.01), o + Vector3(-1.2, 2.29, -4.48), Tex.color_mat(Color(0.05, 0.05, 0.05)), false)
	w.box(Vector3(0.1, 0.012, 0.01), o + Vector3(-1.16, 2.25, -4.48), Tex.color_mat(Color(0.05, 0.05, 0.05)), false)
	var frame: = Tex.color_mat(Color(0.75, 0.6, 0.3), 0.4, 0.6)
	for k in 3:
		var fp: = o + Vector3(-6.43, 1.75 + (k % 2) * 0.25, -3.2 + k * 0.9)
		w.box(Vector3(0.03, 0.42, 0.34), fp, frame, false)
		w.box(Vector3(0.02, 0.34, 0.26), fp + Vector3(0.012, 0, 0), Tex.color_mat(Color.from_hsv(0.08 + k * 0.05, 0.25, 0.55)), false)

	w.cylinder(0.18, 0.35, o + Vector3(0.0, 0.17, -4.6), Tex.color_mat(Color(0.65, 0.32, 0.18)), true)
	for k in 7:
		var a: = k * TAU / 7.0
		w.box(Vector3(0.06, 0.55, 0.16), o + Vector3(cos(a) * 0.08, 0.6, -4.6 + sin(a) * 0.08), Tex.color_mat(Color(0.15, 0.45, 0.18)), false, a)

	w.cylinder(0.01, 0.4, o + Vector3(-3.5, H - 0.2, -2.1), metal)
	w.sphere(0.22, o + Vector3(-3.5, H - 0.48, -2.1), Tex.emissive_mat(Color(1.0, 0.88, 0.65), 1.4))
	omni(w, o + Vector3(-3.5, H - 0.7, -2.1), 7.5, 1.25)


	var counter_top: = Tex.color_mat(Color(0.86, 0.85, 0.82), 0.2)
	var cab: = Tex.color_mat(Color(0.9, 0.86, 0.78), 0.6)
	w.box(Vector3(4.6, 0.86, 0.6), o + Vector3(3.3, 0.43, -4.68), cab)
	w.box(Vector3(4.7, 0.04, 0.64), o + Vector3(3.3, 0.88, -4.66), counter_top, false)
	for k in 6:
		w.box(Vector3(0.02, 0.6, 0.01), o + Vector3(1.4 + k * 0.76, 0.45, -4.37), Tex.color_mat(Color(0.7, 0.66, 0.6)), false)

	w.box(Vector3(3.2, 0.7, 0.35), o + Vector3(2.7, 1.95, -4.8), cab, false)

	w.box(Vector3(0.7, 0.05, 0.45), o + Vector3(2.2, 0.885, -4.66), metal, false)
	w.cylinder(0.015, 0.3, o + Vector3(2.2, 1.05, -4.88), metal)

	w.box(Vector3(0.62, 0.02, 0.55), o + Vector3(3.9, 0.9, -4.66), Tex.color_mat(Color(0.05, 0.05, 0.05), 0.2), false)
	for p in [Vector3(-0.15, 0, -0.12), Vector3(0.15, 0, -0.12), Vector3(-0.15, 0, 0.12), Vector3(0.15, 0, 0.12)]:
		w.cylinder(0.07, 0.015, o + Vector3(3.9, 0.915, -4.66) + p, Tex.color_mat(Color(0.2, 0.2, 0.2)))
	w.cylinder(0.11, 0.17, o + Vector3(3.75, 1.0, -4.78), metal)
	w.cylinder(0.08, 0.14, o + Vector3(3.75, 1.15, -4.78), metal)
	w.box(Vector3(0.6, 0.06, 0.45), o + Vector3(3.9, 2.25, -4.75), metal, false)

	w.box(Vector3(0.7, 1.85, 0.68), o + Vector3(6.05, 0.925, -4.55), white)
	w.box(Vector3(0.02, 0.5, 0.04), o + Vector3(5.72, 1.3, -4.2), metal, false)
	for k in 4:
		w.box(Vector3(0.01, 0.07, 0.07), o + Vector3(5.695, 1.1 + k * 0.12, -4.4 + (k % 2) * 0.15), Tex.color_mat(Color.from_hsv(k * 0.23, 0.7, 0.9)), false)

	w.box(Vector3(0.04, 1.0, 1.2), o + Vector3(6.47, 1.6, -2.6), window_mat, false)
	w.box(Vector3(0.02, 1.2, 1.3), o + Vector3(6.4, 1.6, -2.6), tul, false)

	w.box(Vector3(1.3, 0.05, 0.85), o + Vector3(3.6, 0.76, -2.45), Tex.color_mat(Color(0.95, 0.93, 0.88), 0.5), true)
	w.box(Vector3(1.32, 0.012, 0.87), o + Vector3(3.6, 0.79, -2.45), Tex.color_mat(Color(0.8, 0.2, 0.2), 0.9), false)
	for p in [Vector3(-0.58, 0, -0.36), Vector3(0.58, 0, -0.36), Vector3(-0.58, 0, 0.36), Vector3(0.58, 0, 0.36)]:
		w.box(Vector3(0.05, 0.74, 0.05), o + Vector3(3.6, 0.37, -2.45) + p, wood, false)
	for cx in [3.0, 4.2]:
		w.box(Vector3(0.42, 0.04, 0.42), o + Vector3(cx, 0.45, -1.72), wood, false)
		w.box(Vector3(0.42, 0.5, 0.04), o + Vector3(cx, 0.72, -1.5), wood, false)
	w.box(Vector3(0.04, 0.5, 0.42), o + Vector3(2.68, 0.72, -2.45), wood, false)
	w.box(Vector3(0.42, 0.04, 0.42), o + Vector3(2.88, 0.45, -2.45), wood, false)
	for k in 4:
		w.cylinder(0.1, 0.01, o + Vector3(3.15 + k * 0.3, 0.8, -2.45), white)
	w.cylinder(0.12, 0.03, o + Vector3(3.6, 0.82, -2.3), Tex.color_mat(Color(0.75, 0.55, 0.3)))
	w.cylinder(0.035, 0.08, o + Vector3(3.3, 0.84, -2.65), tea)
	w.cylinder(0.035, 0.08, o + Vector3(3.9, 0.84, -2.65), tea)
	w.sphere(0.04, o + Vector3(3.5, 0.83, -2.6), Tex.color_mat(Color(0.95, 0.95, 0.9)))
	for k in 5:
		w.sphere(0.018, o + Vector3(3.72 + (k % 3) * 0.03, 0.82, -2.58 + (k / 3) * 0.03), Tex.color_mat(Color(0.1, 0.1, 0.08)))
	w.box(Vector3(1.2, 0.04, 0.6), o + Vector3(3.5, H - 0.03, -2.6), Tex.emissive_mat(Color(1.0, 0.97, 0.9), 1.2), false)
	omni(w, o + Vector3(3.5, H - 0.4, -2.6), 5.5, 1.1, Color(1.0, 0.96, 0.9))
	omni(w, o + Vector3(4.6, H - 0.4, 0.2), 3.2, 0.5)


	w.box(Vector3(1.05, 0.38, 2.05), o + Vector3(-5.9, 0.19, 3.85), wood)
	w.box(Vector3(1.0, 0.16, 1.95), o + Vector3(-5.9, 0.46, 3.85), Tex.color_mat(Color(0.95, 0.95, 0.95)), false)
	w.box(Vector3(1.02, 0.08, 1.4), o + Vector3(-5.9, 0.56, 3.55), Tex.color_mat(Color(0.1, 0.12, 0.28), 0.95), false)
	w.box(Vector3(0.7, 0.13, 0.36), o + Vector3(-5.9, 0.6, 4.6), Tex.color_mat(Color(0.92, 0.92, 0.9)), false)
	w.box(Vector3(1.05, 0.8, 0.08), o + Vector3(-5.9, 0.6, 4.88), wood, false)

	w.box(Vector3(0.6, 2.2, 1.3), o + Vector3(-2.55, 1.1, 3.4), dark_wood)
	w.box(Vector3(0.02, 1.9, 0.01), o + Vector3(-2.86, 1.1, 3.4), Tex.color_mat(Color(0.1, 0.07, 0.04)), false)
	for zz in [3.3, 3.5]:
		w.box(Vector3(0.03, 0.15, 0.03), o + Vector3(-2.87, 1.15, zz), metal, false)

	w.box(Vector3(1.2, 0.05, 0.6), o + Vector3(-4.3, 0.75, 4.62), wood, true)
	w.box(Vector3(0.05, 0.73, 0.55), o + Vector3(-4.85, 0.37, 4.62), wood, false)
	w.box(Vector3(0.05, 0.73, 0.55), o + Vector3(-3.75, 0.37, 4.62), wood, false)
	# v0.42.0: gerçekçi bilgisayar masası ve oyuncu koltuğu
	DeskSetup.build(w, o + Vector3(-4.3, 0.775, 4.62), 0.0, 0.6, 1.2, false)
	DeskSetup.chair(w, o + Vector3(-4.3, 0.0, 4.0), 0.0, Color(0.55, 0.08, 0.06))
	w.box(Vector3(1.2, 1.0, 0.04), o + Vector3(-4.3, 1.75, 4.97), window_mat, false)
	w.box(Vector3(1.3, 1.2, 0.02), o + Vector3(-4.3, 1.7, 4.88), tul, false)

	w.box(Vector3(0.02, 0.9, 0.62), o + Vector3(-6.385, 1.75, 2.4), Tex.color_mat(Color(0.08, 0.08, 0.1)), false)
	w.label("HIRT", o + Vector3(-6.372, 1.98, 2.4), 56, Color(0.95, 0.2, 0.15), PI * 0.5, 6)
	w.label("MAHALLE\nBİZİM", o + Vector3(-6.372, 1.46, 2.4), 20, Color(0.95, 0.95, 0.9), PI * 0.5, 4)
	for k in 6:
		w.box(Vector3(0.02, 0.2, 0.18), o + Vector3(-6.385, 2.45, 1.55 + k * 0.18 + 1.6), Tex.color_mat(Color(0.75, 0.08, 0.08) if k % 2 == 0 else Color(0.95, 0.85, 0.1)), false)
	w.cylinder(0.01, 0.8, o + Vector3(-2.75, H - 0.4, 1.8), metal)
	w.cylinder(0.17, 0.85, o + Vector3(-2.75, 1.55, 1.8), Tex.color_mat(Color(0.5, 0.08, 0.08), 0.6), true)
	for k in 2:
		w.cylinder(0.022, 0.32, o + Vector3(-5.2 + k * 0.4, 0.06, 1.5), metal)
		w.box(Vector3(0.1, 0.1, 0.1), o + Vector3(-5.2 + k * 0.4, 0.06, 1.36), Tex.color_mat(Color(0.08, 0.08, 0.08)), false)
	w.label("ODAM", o + Vector3(-3.55, 2.35, 0.9), 26, Color(1, 0.85, 0.4), PI, 5)
	omni(w, o + Vector3(-4.3, H - 0.4, 3.0), 4.6, 0.85)


	w.box(Vector3(1.7, 0.32, 0.85), o + Vector3(-0.6, 0.16, 4.45), wood)
	w.box(Vector3(1.65, 0.12, 0.8), o + Vector3(-0.6, 0.38, 4.45), Tex.color_mat(Color(0.25, 0.55, 0.85), 0.95), false)
	for k in 5:
		w.box(Vector3(0.08, 0.005, 0.08), o + Vector3(-1.2 + k * 0.3, 0.442, 4.3 + (k % 2) * 0.25), Tex.color_mat(Color(1, 0.9, 0.2)), false, PI * 0.25)
	w.box(Vector3(0.6, 0.05, 1.1), o + Vector3(1.45, 0.66, 2.3), Tex.color_mat(Color(0.95, 0.95, 0.95)), true)
	for k in 5:
		w.box(Vector3(0.22, 0.03, 0.3), o + Vector3(1.5, 0.7 + k * 0.03, 2.0), Tex.color_mat(Color.from_hsv(k * 0.18, 0.6, 0.8)), false)
	w.box(Vector3(0.35, 0.4, 0.15), o + Vector3(1.1, 0.2, 3.3), Tex.color_mat(Color(0.85, 0.15, 0.2)), false)
	w.box(Vector3(0.38, 0.05, 0.38), o + Vector3(0.9, 0.42, 2.3), Tex.color_mat(Color(0.2, 0.5, 0.9)), false)
	w.sphere(0.11, o + Vector3(-1.5, 0.11, 1.6), Tex.color_mat(Color(0.95, 0.95, 0.95)))
	w.box(Vector3(0.18, 0.08, 0.32), o + Vector3(0.2, 0.04, 1.8), Tex.color_mat(Color(0.85, 0.1, 0.1), 0.3, 0.4), false, 0.4)
	for k in 6:
		w.box(Vector3(0.06, 0.06, 0.06), o + Vector3(-0.6 + (k % 3) * 0.08, 0.03 + (k / 3) * 0.06, 2.1), Tex.color_mat(Color.from_hsv(k * 0.15, 0.8, 0.9)), false)
	w.box(Vector3(0.02, 0.5, 0.7), o + Vector3(-2.105, 1.6, 3.0), Tex.color_mat(Color(0.95, 0.95, 0.9)), false)
	w.label("EFE", o + Vector3(-2.09, 1.6, 3.0), 30, Color(0.2, 0.4, 0.9), PI * 0.5, 3)
	w.label("EFE'NİN ODASI", o + Vector3(-0.75, 2.35, 0.9), 22, Color(0.6, 0.85, 1.0), PI, 5)
	omni(w, o + Vector3(-0.2, H - 0.4, 3.0), 4.2, 0.75)

	_home_warm_pass(w, o, H, white, metal, dark_wood, wood)
	w.points["home_interior"] = o + Vector3(5.6, 0.2, 0.2)
	w.points["home_exit"] = o + Vector3(6.1, 0, 0.2)
	w.points["home_bed"] = o + Vector3(-5.0, 0, 3.4)
	w.points["home_wardrobe"] = o + Vector3(-3.0, 0, 3.4)
	w.points["home_wake"] = o + Vector3(-4.8, 0.2, 2.4)
	w.points["home_pc"] = o + Vector3(-4.3, 0.0, 3.95)
	w.safe_zones.append([o, 9.0])




## v0.65: oturma odası "sıcak modern mahalle evi" dokunuşu — mevcut yerleşim/kapılar/görev bağlantıları korunur,
## yalnız boş duvar/köşelere ekleme yapılır (ölçekler gerçekçi: koltuk oturumu 0.45 m, lamba 1.6 m, tablo 0.7–1.0 m).
static func _home_warm_pass(w: WorldBuilder, o: Vector3, H: float, white: Material, metal: Material, dark_wood: Material, wood: Material) -> void :
	var cream: = Tex.color_mat(Color(0.9, 0.84, 0.72), 0.95)
	var terracotta: = Tex.color_mat(Color(0.74, 0.4, 0.26), 0.9)
	var olive: = Tex.color_mat(Color(0.4, 0.44, 0.26), 0.9)
	var oak: = Tex.color_mat(Color(0.62, 0.45, 0.28), 0.6)
	var warm_glow: = Tex.emissive_mat(Color(1.0, 0.82, 0.55), 1.6)
	var frame: = Tex.color_mat(Color(0.16, 0.1, 0.07), 0.5)
	# ayaklı lamba (sıcak ışık) — v0.71.0: köşe koltuğun ucuna, kapı hattının dışına
	var lp: = o + Vector3(-6.15, 0, 0.55)
	w.cylinder(0.16, 0.03, lp + Vector3(0, 0.015, 0), metal)
	w.cylinder(0.015, 1.5, lp + Vector3(0, 0.78, 0), metal)
	w.cylinder(0.2, 0.28, lp + Vector3(0, 1.62, 0), warm_glow, false, 0.28)
	omni(w, lp + Vector3(0, 1.5, 0), 5.5, 1.3, Color(1.0, 0.8, 0.55))
	# duvar resimleri (iç kuzey duvarı — kapı boşluklarının arası ve solu)
	for pd in [[Vector3(-5.35, 1.65, 0.92), Vector2(1.0, 0.7), 0.08], [Vector3(-2.1, 1.7, 0.92), Vector2(1.4, 0.9), 0.55], [Vector3(2.9, 1.65, -0.52), Vector2(0.9, 0.6), 0.3]]:
		var pc: Vector3 = o + (pd[0] as Vector3)
		var sz: Vector2 = pd[1]
		w.box(Vector3(sz.x + 0.1, sz.y + 0.1, 0.04), pc, frame, false)
		w.box(Vector3(sz.x, sz.y, 0.02), pc + Vector3(0, 0, -0.012 if pc.z > o.z + 0.5 else 0.012), Tex.color_mat(Color.from_hsv(float(pd[2]), 0.35, 0.62), 0.8), false)
		w.box(Vector3(sz.x * 0.8, sz.y * 0.28, 0.025), pc + Vector3(0, -sz.y * 0.18, -0.014 if pc.z > o.z + 0.5 else 0.014), Tex.color_mat(Color.from_hsv(float(pd[2]) + 0.1, 0.3, 0.4), 0.8), false)
	# TV ünitesi üstü raf: kitap + vazo
	w.box(Vector3(0.22, 0.04, 1.5), o + Vector3(0.32, 1.95, -1.8), oak, false)
	for k in 5:
		w.box(Vector3(0.14, 0.2 + 0.03 * (k % 3), 0.05), o + Vector3(0.3, 2.05, -2.35 + k * 0.07), Tex.color_mat(Color.from_hsv(0.08 * k, 0.45, 0.5)), false)
	w.cylinder(0.07, 0.24, o + Vector3(0.3, 2.09, -1.25), terracotta, false, 0.09)
	# ikinci bitki (pencere köşesi) + küçük yan sehpa
	w.cylinder(0.22, 0.5, o + Vector3(-1.25, 0.25, -4.55), oak, true, 0.26)   # berjerler arasında yan sehpa
	w.cylinder(0.08, 0.14, o + Vector3(-1.25, 0.57, -4.55), white, false, 0.1)
	# tavan kenarı sıcak led şerit (gece/gündüz aynı karakter; gölgesiz, ucuz)
	w.box(Vector3(6.2, 0.03, 0.05), o + Vector3(-3.3, H - 0.06, -4.93), warm_glow, false)
	omni(w, o + Vector3(-3.3, H - 0.3, -3.6), 6.5, 0.8, Color(1.0, 0.86, 0.66))

static func _home_extra_rooms(w: WorldBuilder, o: Vector3, H: float, paint: Material, parquet: Material, dark_wood: Material, 
		white: Material, metal: Material, wood: Material, window_mat: Material, tul: Material, curtain: Material, 
		velvet: Material, pillow: Material, rug_red: Material, rug_blue: Material, rug_cream: Material) -> void :

	var lilac: = Tex.color_mat(Color(0.86, 0.8, 0.88), 0.9)
	w.box(Vector3(2.7, H, 0.02), o + Vector3(3.2, H * 0.5, 4.91), lilac, false)
	w.box(Vector3(1.6, 0.38, 2.0), o + Vector3(3.2, 0.19, 3.85), dark_wood)
	w.box(Vector3(1.55, 0.18, 1.95), o + Vector3(3.2, 0.47, 3.85), Tex.color_mat(Color(0.96, 0.95, 0.93)), false)
	w.box(Vector3(1.58, 0.08, 1.35), o + Vector3(3.2, 0.58, 3.55), Tex.color_mat(Color(0.55, 0.2, 0.3), 0.95), false)
	for px in [2.85, 3.55]:
		w.box(Vector3(0.6, 0.14, 0.34), o + Vector3(px, 0.62, 4.6), Tex.color_mat(Color(0.95, 0.94, 0.9)), false)
	w.box(Vector3(1.65, 1.0, 0.08), o + Vector3(3.2, 0.7, 4.88), dark_wood, false)
	for nx in [2.15, 4.25]:
		w.box(Vector3(0.45, 0.5, 0.4), o + Vector3(nx, 0.25, 4.6), dark_wood)
		w.cylinder(0.08, 0.3, o + Vector3(nx, 0.65, 4.6), Tex.color_mat(Color(0.95, 0.85, 0.6), 0.6))
	# v0.28.0: gardırop yatağın sol tarafına geçişi kapatıyordu; kapı yanındaki duvara yaslandı
	w.box(Vector3(0.9, 2.1, 0.52), o + Vector3(4.1, 1.05, 1.3), dark_wood)
	for hx in [3.98, 4.22]:
		w.box(Vector3(0.03, 0.22, 0.03), o + Vector3(hx, 1.05, 1.575), metal, false)
	w.box(Vector3(0.01, 2.0, 0.01), o + Vector3(4.1, 1.05, 1.565), Tex.color_mat(Color(0.12, 0.08, 0.05)), false)
	# v0.27.3: şifonyer kapının önünü kapatıyordu; batı duvarına alındı
	w.box(Vector3(0.45, 0.8, 1.0), o + Vector3(2.07, 0.4, 2.55), dark_wood)
	w.box(Vector3(0.03, 0.8, 0.6), o + Vector3(1.86, 1.35, 2.55), Tex.color_mat(Color(0.8, 0.88, 0.92), 0.04, 0.9), false)
	w.box(Vector3(2.0, 0.012, 1.4), o + Vector3(3.2, 0.01, 2.35), rug_cream, false)
	w.box(Vector3(1.0, 1.0, 0.04), o + Vector3(3.2, 1.75, 4.97), window_mat, false)
	omni(w, o + Vector3(3.2, H - 0.4, 3.0), 5.0, 1.15)

	var btile: = Tex.pbr("tiles", Vector3(0.5, 0.5, 0.5), Tex.tiles(Color(0.82, 0.9, 0.95), Color(0.65, 0.75, 0.82)), 1.0)
	w.box(Vector3(1.8, 0.012, 3.9), o + Vector3(5.55, 0.008, 3.0), btile, false)
	w.box(Vector3(0.02, 1.4, 3.9), o + Vector3(6.4, 0.7, 3.0), btile, false)
	w.box(Vector3(1.8, 1.4, 0.02), o + Vector3(5.55, 0.7, 4.9), btile, false)
	w.box(Vector3(0.4, 0.42, 0.55), o + Vector3(6.1, 0.21, 2.0), white)
	w.box(Vector3(0.38, 0.4, 0.18), o + Vector3(6.25, 0.6, 2.0), white, false)
	w.box(Vector3(0.45, 0.15, 0.38), o + Vector3(6.2, 0.82, 3.0), white, false)
	w.box(Vector3(0.1, 0.8, 0.1), o + Vector3(6.25, 0.4, 3.0), white, false)
	w.box(Vector3(0.02, 0.6, 0.45), o + Vector3(6.38, 1.45, 3.0), Tex.color_mat(Color(0.8, 0.88, 0.92), 0.04, 0.9), false)
	w.box(Vector3(0.9, 0.08, 0.9), o + Vector3(5.85, 0.04, 4.35), white, false)
	w.box(Vector3(0.9, 1.9, 0.02), o + Vector3(5.85, 1.15, 3.88), Tex.color_mat(Color(0.3, 0.55, 0.75, 0.6), 0.6), false)
	w.cylinder(0.05, 0.05, o + Vector3(6.2, 2.0, 4.6), metal)
	w.box(Vector3(0.6, 0.85, 0.6), o + Vector3(5.0, 0.43, 4.5), white)
	w.cylinder(0.2, 0.02, o + Vector3(5.0, 0.5, 4.19), Tex.color_mat(Color(0.3, 0.35, 0.4), 0.1, 0.6))
	omni(w, o + Vector3(5.5, H - 0.4, 3.0), 4.0, 1.1, Color(0.95, 0.98, 1.0))

	var room_o: = o + Vector3(-8.5, 0, -2.0)
	w.box(Vector3(3.95, 0.2, 6.2), o + Vector3(-8.575, -0.1, -2.0), parquet)
	w.box(Vector3(3.95, 0.6, 6.2), o + Vector3(-8.575, H + 0.3, -2.0), paint, true)
	wall(w, o + Vector3(-10.5, 0, -5.0), o + Vector3(-6.5, 0, -5.0), H, paint)
	wall(w, o + Vector3(-10.5, 0, 1.0), o + Vector3(-6.5, 0, 1.0), H, paint, [[1.3, 2.3]])   # v0.71.0: spor odası kapısı
	wall(w, o + Vector3(-10.5, 0, -5.0), o + Vector3(-10.5, 0, 1.0), H, paint, [[5.0, 5.92]])   # v0.71.0: çalışma odası kapısı
	var cream: = Tex.color_mat(Color(0.95, 0.9, 0.78), 0.9)
	w.box(Vector3(0.02, H, 4.9), o + Vector3(-10.39, H * 0.5, -2.5), cream, false)
	w.box(Vector3(1.0, 0.05, 2.2), room_o + Vector3(0.2, 0.76, 0), dark_wood, true)
	for lp in [Vector3(-0.42, 0, -1.0), Vector3(0.42, 0, -1.0), Vector3(-0.42, 0, 1.0), Vector3(0.42, 0, 1.0)]:
		w.box(Vector3(0.06, 0.74, 0.06), room_o + Vector3(0.2, 0.37, 0) + lp, dark_wood, false)
	w.box(Vector3(1.02, 0.012, 1.4), room_o + Vector3(0.2, 0.79, 0), Tex.color_mat(Color(0.95, 0.93, 0.85), 0.9), false)
	for k in 3:
		for sx in [-1.0, 1.0]:
			var cp: = room_o + Vector3(0.2 + sx * 0.72, 0, -0.75 + k * 0.75)
			w.box(Vector3(0.42, 0.05, 0.42), cp + Vector3(0, 0.46, 0), dark_wood, false)
			w.box(Vector3(0.05, 0.55, 0.42), cp + Vector3(sx * 0.2, 0.75, 0), dark_wood, false)
	w.cylinder(0.12, 0.2, room_o + Vector3(0.2, 0.9, 0), Tex.color_mat(Color(0.75, 0.5, 0.3), 0.3, 0.7))
	w.box(Vector3(0.45, 1.9, 1.6), o + Vector3(-10.2, 0.95, -3.2), dark_wood)
	w.box(Vector3(0.02, 1.0, 1.4), o + Vector3(-9.96, 1.35, -3.2), Tex.color_mat(Color(0.6, 0.75, 0.85, 0.3), 0.05), false)
	sofa(w, o + Vector3(-10.0, 0, -1.25), 2.1, false, Vector3(1, 0, 0), velvet, pillow)
	w.box(Vector3(1.6, 1.2, 0.04), o + Vector3(-8.5, 1.6, -4.97), window_mat, false)
	w.box(Vector3(1.7, 1.4, 0.02), o + Vector3(-8.5, 1.55, -4.86), tul, false)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.4, 2.2, 0.05), o + Vector3(-8.5 + sx * 1.05, 1.3, -4.83), curtain, false)
	w.box(Vector3(3.0, 0.012, 3.8), room_o + Vector3(0.2, 0.01, 0), rug_red, false)
	w.box(Vector3(2.6, 0.012, 3.4), room_o + Vector3(0.2, 0.018, 0), rug_blue, false)
	w.cylinder(0.01, 0.35, room_o + Vector3(0.2, H - 0.18, 0), metal)
	w.sphere(0.24, room_o + Vector3(0.2, H - 0.45, 0), Tex.emissive_mat(Color(1.0, 0.88, 0.65), 1.3))
	w.label("MİSAFİR ODASI", o + Vector3(-6.62, 2.35, 0.5), 20, Color(1, 0.88, 0.6), - PI * 0.5, 4)
	omni(w, room_o + Vector3(0.2, H - 0.6, 0), 6.0, 1.0)
	_home_new_wing(w, o, H, paint, parquet, dark_wood, white, metal, wood, window_mat, tul)



## v0.71.0: modern salon. Yerleşim: batı duvarında TV'ye bakan L köşe koltuk (aile oturma noktaları korunur:
## (-5.9,-2.6), (-5.9,-0.85) ana parçada, (-3.6,-4.4) dönüş parçasında), önünde alçak mermer sehpa ve tek büyük halı,
## doğu tarafında birbirine dönük iki berjer, TV arkasında ahşap çıtalı duvar paneli. Kapı hatları açık kalır.
static func _modern_living(w: WorldBuilder, o: Vector3, white: Material, metal: Material) -> void:
	var fabric: = Tex.color_mat(Color(0.33, 0.34, 0.36), 0.95)        # antrasit kumaş
	var fabric_d: = Tex.color_mat(Color(0.26, 0.27, 0.29), 0.95)
	var leg: = Tex.color_mat(Color(0.08, 0.08, 0.09), 0.4, 0.6)
	var mustard: = Tex.color_mat(Color(0.82, 0.6, 0.2), 0.95)
	var rust: = Tex.color_mat(Color(0.66, 0.3, 0.18), 0.95)
	var cream_c: = Tex.color_mat(Color(0.92, 0.89, 0.82), 0.95)
	var rug_a: = Tex.color_mat(Color(0.78, 0.76, 0.72), 0.98)
	var rug_b: = Tex.color_mat(Color(0.42, 0.42, 0.44), 0.98)
	var marble: = Tex.color_mat(Color(0.94, 0.93, 0.91), 0.15)
	var oak: = Tex.color_mat(Color(0.66, 0.48, 0.3), 0.55)
	var cognac: = Tex.color_mat(Color(0.55, 0.3, 0.15), 0.55)
	# halı: açık gri zemin, koyu çerçeve
	w.box(Vector3(3.9, 0.01, 3.1), o + Vector3(-3.75, 0.006, -2.05), rug_b, false)
	w.box(Vector3(3.6, 0.01, 2.8), o + Vector3(-3.75, 0.012, -2.05), rug_a, false)
	# L köşe koltuk: ana parça (x -6.33…-5.38, z -3.98…-0.1) TV'ye (+x) bakar; dönüş (z -4.93…-3.98) +z'ye bakar
	_sectional_piece(w, o + Vector3(-5.855, 0, -2.04), 3.88, false, Vector3(1, 0, 0), fabric, fabric_d, leg)
	_sectional_piece(w, o + Vector3(-4.9, 0, -4.455), 3.0, true, Vector3(0, 0, 1), fabric, fabric_d, leg)
	# dekor yastıklar (hardal / kiremit / krem), sırt minderlerine yaslı
	var cush: = [[Vector3(-6.12, 0.72, -3.2), rust], [Vector3(-6.12, 0.72, -1.5), mustard], [Vector3(-6.12, 0.72, -0.55), cream_c]]
	for c in cush:
		w.box(Vector3(0.14, 0.38, 0.42), o + (c[0] as Vector3), c[1], false)
	for c in [[Vector3(-5.6, 0.72, -4.7), cream_c], [Vector3(-4.3, 0.72, -4.7), mustard]]:
		w.box(Vector3(0.42, 0.38, 0.14), o + (c[0] as Vector3), c[1], false)
	# alçak orta sehpa: mermer üst, siyah metal çerçeve (yükseklik 0.38)
	var ct: = o + Vector3(-3.9, 0, -2.1)
	w.box(Vector3(1.3, 0.04, 0.72), ct + Vector3(0, 0.38, 0), marble, true)
	for lx in [-0.6, 0.6]:
		w.box(Vector3(0.03, 0.36, 0.66), ct + Vector3(lx, 0.18, 0), leg, false)
	w.box(Vector3(1.2, 0.02, 0.6), ct + Vector3(0, 0.12, 0), oak, false)   # alt raf
	var tea: = Tex.color_mat(Color(0.62, 0.18, 0.06, 0.85), 0.05)
	for k in 3:
		w.cylinder(0.028, 0.08, ct + Vector3(-0.3 + k * 0.22, 0.44, (k % 2) * 0.12 - 0.06), tea)
		w.cylinder(0.045, 0.006, ct + Vector3(-0.3 + k * 0.22, 0.403, (k % 2) * 0.12 - 0.06), white)
	w.cylinder(0.14, 0.03, ct + Vector3(0.35, 0.415, -0.1), white)
	for k in 6:
		w.sphere(0.025, ct + Vector3(0.29 + (k % 3) * 0.05, 0.44, -0.13 + (k / 3) * 0.05), Tex.color_mat(Color(0.75, 0.6, 0.35)))
	# iki modern berjer (konyak deri, metal ayak) sehpaya dönük
	_lounge_chair(w, o + Vector3(-1.75, 0, -4.15), ct, cognac, leg)
	_lounge_chair(w, o + Vector3(-1.85, 0, -0.15), ct, cognac, leg)
	# TV arkası dikey ahşap çıta paneli (mutfak kapısına değmez: z -2.95…-0.65)
	w.box(Vector3(0.03, 2.4, 2.3), o + Vector3(0.44, 1.2, -1.8), Tex.color_mat(Color(0.18, 0.13, 0.1), 0.6), false)
	for k in 16:
		w.box(Vector3(0.03, 2.4, 0.07), o + Vector3(0.41, 1.2, -2.9 + k * 0.147), oak, false)

static func _sectional_piece(w: WorldBuilder, c: Vector3, length: float, along_x: bool, facing: Vector3, fabric: Material, fabric_d: Material, leg: Material) -> void:
	var depth: = 0.95
	var L: = func(a: float, b: float) -> Vector3: return Vector3(a, 0, b) if along_x else Vector3(b, 0, a)   # (uzunluk, derinlik) → dünya
	var side: = Vector3(1, 0, 0) if along_x else Vector3(0, 0, 1)
	# taban (yerden 0.1 yukarıda, ince siyah ayaklar)
	var base: Vector3 = L.call(length, depth - 0.05)
	w.box(Vector3(base.x, 0.16, base.z), c + Vector3(0, 0.18, 0) - facing * 0.025, fabric_d)
	for a in [-length * 0.5 + 0.08, length * 0.5 - 0.08]:
		for b in [-0.36, 0.36]:
			w.box(Vector3(0.04, 0.1, 0.04), c + side * a + facing * b + Vector3(0, 0.05, 0), leg, false)
	# oturma minderleri (eşit bölmeler, aralarında 1 cm derz)
	var n: = maxi(2, int(round(length / 0.95)))
	var seg: = length / n
	for k in n:
		var off: = - length * 0.5 + seg * (k + 0.5)
		var sz: Vector3 = L.call(seg - 0.012, depth - 0.25)
		w.box(Vector3(sz.x, 0.16, sz.z), c + side * off + facing * 0.1 + Vector3(0, 0.34, 0), fabric, false)
		var bz: Vector3 = L.call(seg - 0.012, 0.2)
		w.box(Vector3(bz.x, 0.4, bz.z), c + side * off - facing * 0.33 + Vector3(0, 0.62, 0), fabric, false)
	# ince sırt gövdesi (çarpışma)
	var bk: Vector3 = L.call(length, 0.14)
	w.box(Vector3(bk.x, 0.62, bk.z), c - facing * 0.41 + Vector3(0, 0.41, 0), fabric_d)

static func _lounge_chair(w: WorldBuilder, p: Vector3, look_at_p: Vector3, leather: Material, leg: Material) -> void:
	var d: = (look_at_p - p)
	d.y = 0.0
	d = d.normalized()
	var yaw: = atan2(d.x, d.z)
	var b: = Basis(Vector3.UP, yaw)
	w.box(Vector3(0.72, 0.14, 0.7), p + Vector3(0, 0.32, 0), leather, true, yaw)
	w.box(Vector3(0.72, 0.5, 0.12), p + b * Vector3(0, 0.62, -0.32), leather, false, yaw)
	for sx in [-0.34, 0.34]:
		w.box(Vector3(0.05, 0.2, 0.62), p + b * Vector3(sx, 0.48, 0.0), leather, false, yaw)
		for sz in [-0.28, 0.28]:
			w.box(Vector3(0.03, 0.25, 0.03), p + b * Vector3(sx, 0.125, sz), leg, false, yaw)
	w.box(Vector3(0.62, 0.08, 0.58), p + b * Vector3(0, 0.43, 0.03), Tex.color_mat(Color(0.62, 0.36, 0.2), 0.6), false, yaw)


## v0.71.0: evin yeni kanadı — spor odası (misafir odasının güneyi), çalışma odası (batısı) ve oyun odası (köşe).
## Hepsine kapıdan girilir; kat planı: x -16.5…-6.5, z -5…5 (misafir odası hariç).
static func _home_new_wing(w: WorldBuilder, o: Vector3, H: float, paint: Material, parquet: Material, dark_wood: Material,
		white: Material, metal: Material, wood: Material, window_mat: Material, tul: Material) -> void:
	var sage: = Tex.color_mat(Color(0.8, 0.84, 0.78), 0.9)
	var navy: = Tex.color_mat(Color(0.2, 0.25, 0.36), 0.9)
	var greige: = Tex.color_mat(Color(0.86, 0.83, 0.78), 0.9)
	var rubber: = Tex.color_mat(Color(0.12, 0.12, 0.13), 0.95)
	var black: = Tex.color_mat(Color(0.07, 0.07, 0.08), 0.4, 0.5)
	var red: = Tex.color_mat(Color(0.7, 0.08, 0.06), 0.6)
	var felt: = Tex.color_mat(Color(0.08, 0.38, 0.22), 0.95)
	var mirror: = Tex.color_mat(Color(0.62, 0.68, 0.72), 0.12, 0.35)
	var leather: = Tex.color_mat(Color(0.35, 0.18, 0.1), 0.55)
	# zemin + tavan
	w.box(Vector3(6.15, 0.2, 10.2), o + Vector3(-13.5, -0.1, 0.0), parquet)
	w.box(Vector3(6.15, 0.6, 10.2), o + Vector3(-13.5, H + 0.3, 0.0), paint, true)
	w.box(Vector3(4.1, 0.2, 4.15), o + Vector3(-8.5, -0.1, 3.05), parquet)
	w.box(Vector3(4.1, 0.6, 4.15), o + Vector3(-8.5, H + 0.3, 3.05), paint, true)
	# dış duvarlar
	wall(w, o + Vector3(-16.5, 0, -5.0), o + Vector3(-10.5, 0, -5.0), H, paint)
	wall(w, o + Vector3(-16.5, 0, 5.0), o + Vector3(-6.5, 0, 5.0), H, paint)
	wall(w, o + Vector3(-16.5, 0, -5.0), o + Vector3(-16.5, 0, 5.0), H, paint)
	# iç duvarlar: çalışma | oyun (z = 1, kapı x -12.0…-11.1); spor | oyun (x = -10.5, kapı z 2.6…3.5)
	wall(w, o + Vector3(-16.5, 0, 1.0), o + Vector3(-10.5, 0, 1.0), H, paint, [[4.5, 5.4]])
	wall(w, o + Vector3(-10.5, 0, 1.0), o + Vector3(-10.5, 0, 5.0), H, paint, [[1.6, 2.5]])
	var trim: = Tex.color_mat(Color(0.95, 0.94, 0.9), 0.5)
	door_frame(w, o + Vector3(-10.5, 0, 1.0), o + Vector3(-6.5, 0, 1.0), 1.3, 2.3, 0.15, trim)
	door_frame(w, o + Vector3(-10.5, 0, -5.0), o + Vector3(-10.5, 0, 1.0), 5.0, 5.92, 0.15, trim)
	door_frame(w, o + Vector3(-16.5, 0, 1.0), o + Vector3(-10.5, 0, 1.0), 4.5, 5.4, 0.15, trim)
	door_frame(w, o + Vector3(-10.5, 0, 1.0), o + Vector3(-10.5, 0, 5.0), 1.6, 2.5, 0.15, trim)

	# ---- SPOR ODASI (x -10.5…-6.5, z 1…5): kauçuk zemin, kum torbası, sehpa + halter, dambıl rafı, ayna duvarı
	w.box(Vector3(3.8, 0.02, 3.8), o + Vector3(-8.5, 0.012, 3.0), rubber, false)
	w.box(Vector3(3.6, 1.9, 0.03), o + Vector3(-8.5, 1.25, 4.9), mirror, false)
	w.cylinder(0.01, 0.9, o + Vector3(-7.4, H - 0.45, 3.4), metal)
	w.cylinder(0.19, 1.0, o + Vector3(-7.4, 1.4, 3.4), red, true)
	w.cylinder(0.2, 0.06, o + Vector3(-7.4, 1.92, 3.4), black)
	var bc: = o + Vector3(-9.4, 0, 2.6)
	w.box(Vector3(0.32, 0.08, 1.2), bc + Vector3(0, 0.45, 0), black, true)
	w.box(Vector3(0.06, 0.42, 0.06), bc + Vector3(0, 0.21, -0.45), metal, false)
	w.box(Vector3(0.06, 0.42, 0.06), bc + Vector3(0, 0.21, 0.45), metal, false)
	for sx in [-0.45, 0.45]:
		w.box(Vector3(0.05, 1.1, 0.05), bc + Vector3(sx, 0.55, -0.55), metal, false)
	w.box(Vector3(1.6, 0.03, 0.03), bc + Vector3(0, 1.05, -0.5), metal, false)
	for sx in [-0.7, 0.7]:
		w.box(Vector3(0.05, 0.36, 0.36), bc + Vector3(sx, 1.05, -0.5), black, false)
	var rk: = o + Vector3(-10.15, 0, 4.0)
	w.box(Vector3(0.45, 0.7, 1.4), rk + Vector3(0, 0.35, 0), black, true)
	for k in 5:
		for sz in [-0.08, 0.08]:
			w.cylinder(0.05 + k * 0.006, 0.08, rk + Vector3(0.0, 0.76, -0.55 + k * 0.27 + sz), black)
	w.box(Vector3(0.6, 0.01, 1.8), o + Vector3(-7.4, 0.026, 1.9), Tex.color_mat(Color(0.25, 0.45, 0.6), 0.9), false)   # yoga matı
	w.label("SPOR ODASI", o + Vector3(-8.7, 2.35, 1.1), 20, Color(1, 0.85, 0.5), 0.0, 4)
	omni(w, o + Vector3(-8.5, H - 0.4, 3.0), 5.5, 1.1, Color(0.95, 0.97, 1.0))

	# ---- ÇALIŞMA ODASI (x -16.5…-10.5, z -5…1): kitaplık duvarı, masa, deri koltuk, pencere
	w.box(Vector3(0.02, H, 5.8), o + Vector3(-16.41, H * 0.5, -2.0), navy, false)
	for k in 4:
		var sx: = -15.95
		var sz: = -4.3 + k * 1.1
		# açık kitaplık: arka pano + yan dikmeler (kitaplar önden görünür), çarpışma tek ince kutu
		w.box(Vector3(0.03, 2.3, 1.05), o + Vector3(sx - 0.185, 1.15, sz), dark_wood, true)
		for ez in [-0.51, 0.51]:
			w.box(Vector3(0.4, 2.3, 0.03), o + Vector3(sx, 1.15, sz + ez), dark_wood, false)
		w.box(Vector3(0.4, 0.03, 1.05), o + Vector3(sx, 2.29, sz), dark_wood, false)
		for r in 5:
			w.box(Vector3(0.36, 0.02, 1.0), o + Vector3(sx + 0.02, 0.25 + r * 0.45, sz), dark_wood, false)
			for b in 7:
				var hh: = 0.26 + 0.06 * float((b + r + k) % 3)
				w.box(Vector3(0.24, hh, 0.09), o + Vector3(sx + 0.06, 0.26 + r * 0.45 + hh * 0.5, sz - 0.4 + b * 0.13), Tex.color_mat(Color.from_hsv(fmod(0.07 * (b + 2 * r + k), 1.0), 0.45, 0.32 + 0.1 * (b % 2))), false)
	var dk: = o + Vector3(-13.5, 0, -4.35)
	w.box(Vector3(1.6, 0.05, 0.75), dk + Vector3(0, 0.75, 0), wood, true)
	for sx in [-0.75, 0.75]:
		w.box(Vector3(0.05, 0.73, 0.7), dk + Vector3(sx, 0.365, 0), black, false)
	w.box(Vector3(0.55, 0.34, 0.03), dk + Vector3(0.2, 1.0, -0.2), black, false)
	w.box(Vector3(0.5, 0.29, 0.01), dk + Vector3(0.2, 1.0, -0.18), Tex.emissive_mat(Color(0.4, 0.55, 0.8), 0.7), false)
	w.box(Vector3(0.42, 0.02, 0.14), dk + Vector3(0.2, 0.785, 0.15), black, false)
	w.cylinder(0.01, 0.42, dk + Vector3(-0.6, 0.98, -0.15), metal)
	w.cylinder(0.1, 0.12, dk + Vector3(-0.6, 1.22, -0.1), Tex.emissive_mat(Color(1.0, 0.88, 0.65), 1.2), false, 0.05)
	w.box(Vector3(0.5, 0.08, 0.5), dk + Vector3(0, 0.48, 0.65), black, false)
	w.box(Vector3(0.5, 0.55, 0.08), dk + Vector3(0, 0.8, 0.9), black, false)
	w.cylinder(0.03, 0.4, dk + Vector3(0, 0.22, 0.65), metal)
	w.box(Vector3(1.8, 1.25, 0.04), o + Vector3(-13.5, 1.6, -4.97), window_mat, false)
	w.box(Vector3(1.9, 1.4, 0.02), o + Vector3(-13.5, 1.6, -4.86), tul, false)
	_lounge_chair(w, o + Vector3(-12.0, 0, -1.6), o + Vector3(-15.0, 0, -1.3), leather, black)
	w.box(Vector3(2.4, 0.01, 1.8), o + Vector3(-13.6, 0.01, -1.6), Tex.color_mat(Color(0.55, 0.15, 0.12), 0.95), false)
	w.box(Vector3(2.1, 0.01, 1.5), o + Vector3(-13.6, 0.016, -1.6), greige, false)
	_plant(w, o + Vector3(-11.0, 0, -4.5), true)
	w.label("ÇALIŞMA ODASI", o + Vector3(-10.62, 2.35, 0.46), 18, Color(1, 0.88, 0.6), - PI * 0.5, 4)
	omni(w, o + Vector3(-13.5, H - 0.4, -2.0), 6.0, 1.0)

	# ---- OYUN ODASI (x -16.5…-10.5, z 1…5): bilardo masası, langırt, dart, bar tabureleri
	w.box(Vector3(0.02, H, 3.9), o + Vector3(-16.41, H * 0.5, 3.0), sage, false)
	var pt: = o + Vector3(-13.6, 0, 3.0)
	w.box(Vector3(2.4, 0.18, 1.35), pt + Vector3(0, 0.74, 0), dark_wood, true)
	w.box(Vector3(2.2, 0.02, 1.15), pt + Vector3(0, 0.84, 0), felt, false)
	for lx in [-1.0, 1.0]:
		for lz in [-0.5, 0.5]:
			w.box(Vector3(0.14, 0.66, 0.14), pt + Vector3(lx, 0.33, lz), dark_wood, false)
	for px in [-1.1, 0.0, 1.1]:
		for pz in [-0.58, 0.58]:
			w.cylinder(0.045, 0.02, pt + Vector3(px, 0.85, pz), black)
	for k in 9:
		w.sphere(0.028, pt + Vector3(0.45 + (k % 3) * 0.05, 0.88, -0.06 + (k / 3) * 0.05), Tex.color_mat(Color.from_hsv(k * 0.11, 0.8, 0.85), 0.2))
	w.sphere(0.028, pt + Vector3(-0.6, 0.88, 0), white)
	w.box(Vector3(1.5, 0.02, 0.02), pt + Vector3(0.1, 0.87, 0.35), wood, false, 0.15)
	var fz: = o + Vector3(-11.5, 0, 4.35)
	w.box(Vector3(1.2, 0.25, 0.7), fz + Vector3(0, 0.82, 0), wood, true)
	w.box(Vector3(1.1, 0.02, 0.6), fz + Vector3(0, 0.93, 0), felt, false)
	for lx in [-0.5, 0.5]:
		w.box(Vector3(0.08, 0.7, 0.08), fz + Vector3(lx, 0.35, 0), wood, false)
	for k in 6:
		w.cylinder(0.008, 0.9, fz + Vector3(-0.45 + k * 0.18, 0.94, 0), metal)
	rot_x_disc(w, 0.22, o + Vector3(-14.2, 1.7, 4.95), black, 0.03)
	rot_x_disc(w, 0.18, o + Vector3(-14.2, 1.7, 4.93), Tex.color_mat(Color(0.9, 0.85, 0.7)), 0.01)
	rot_x_disc(w, 0.06, o + Vector3(-14.2, 1.7, 4.925), red, 0.01)
	for k in 3:
		var sp: = o + Vector3(-15.9, 0, 1.8 + k * 0.6)
		w.cylinder(0.18, 0.04, sp + Vector3(0, 0.72, 0), leather)
		w.cylinder(0.03, 0.7, sp + Vector3(0, 0.36, 0), metal)
	w.box(Vector3(0.45, 1.0, 2.0), o + Vector3(-16.2, 0.5, 2.4), dark_wood, true)   # bar tezgâhı
	w.box(Vector3(0.5, 0.04, 2.05), o + Vector3(-16.18, 1.02, 2.4), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.2), false)
	w.label("OYUN ODASI", o + Vector3(-15.6, 2.25, 4.93), 26, Color(1.0, 0.3, 0.6), PI, 5)
	w.label("OYUN ODASI", o + Vector3(-11.55, 2.35, 0.92), 18, Color(1, 0.88, 0.6), PI, 4)
	omni(w, o + Vector3(-13.6, H - 0.5, 3.0), 6.0, 1.15, Color(1.0, 0.9, 0.8))
	omni(w, o + Vector3(-15.6, 2.2, 4.6), 2.5, 0.6, Color(1.0, 0.3, 0.6))
	w.safe_zones.append([o + Vector3(-12.0, 0, 0.0), 7.0])

## v0.44.0: Emniyet Müdürlüğü 4 katlı yeni bina. Zemin katta iki araç bölmesi (içinde ekip otosu ve Özel
## Harekât zırhlısı), ortada iki kat yüksekliğinde cam giriş holü ve saçak, üstte taş çerçeveli cam bantlı
## müdürlük, en üstte panjurlu operasyon katı; çatıda helipad, telsiz direği ve çanaklar; köşede nöbetçi
## kulübesi ve bayraklar. Kurum amblemi yerine genel yıldız rozeti kullanıldı.
static func build_station_exterior(w: WorldBuilder) -> void :
	var zf: = WorldBuilder.MAIN_HALF + WorldBuilder.WALK
	var x0: = 76.5
	var x1: = 97.5
	var depth: = 20.0
	var cx: = (x0 + x1) * 0.5
	var zc: = zf + depth * 0.5
	var wdt: = x1 - x0
	var G: = 4.2          # zemin kat yüksekliği
	var FH: = 4.0         # üst kat yüksekliği
	var top: = G + FH * 3.0   # 16.2
	var gx1: = 84.4       # araç bölmeleri x 76.5…84.4
	var ax0: = cx - 2.6   # giriş holü
	var ax1: = cx + 2.6
	var stone: = Tex.color_mat(Color(0.87, 0.86, 0.83), 0.65)
	var stone_d: = Tex.color_mat(Color(0.62, 0.62, 0.62), 0.7)
	var navy: = Tex.color_mat(Color(0.06, 0.15, 0.4), 0.45)
	var glass: = Tex.color_mat(Color(0.08, 0.13, 0.22, 0.95), 0.05, 0.6)
	var atrium_g: = Tex.color_mat(Color(0.35, 0.5, 0.65, 0.5), 0.04, 0.4)
	var mull: = Tex.color_mat(Color(0.2, 0.22, 0.25), 0.35, 0.7)
	var steel: = Tex.color_mat(Color(0.7, 0.72, 0.75), 0.25, 0.85)
	var louvre: = Tex.color_mat(Color(0.22, 0.24, 0.27), 0.4, 0.6)
	var blue_led: = Tex.emissive_mat(Color(0.15, 0.4, 1.0), 2.0)
	var warm: = Tex.emissive_mat(Color(1.0, 0.94, 0.82), 0.45)
	var led: = Tex.emissive_mat(Color(1.0, 0.98, 0.92), 1.8)
	var conc: Material = w.m_concrete
	var metal: Material = w.m_metal
	# --- gövde
	w.box(Vector3(wdt, top - G, depth), Vector3(cx, (G + top) * 0.5, zc), stone)
	w.box(Vector3(x1 - gx1, G, depth), Vector3((gx1 + x1) * 0.5, G * 0.5, zc), stone)
	w.building_rects.append(Rect2(x0, zf, wdt, depth))
	var occ: = OccluderInstance3D.new()
	var bo: = BoxOccluder3D.new()
	bo.size = Vector3(wdt - 0.3, top - G - 0.3, depth - 0.3)
	occ.occluder = bo
	occ.position = Vector3(cx, (G + top) * 0.5, zc)
	w.geo_root.add_child(occ)
	# --- zemin kat: v0.44.1 — araç bölmeleri kaldırıldı; yerine yeraltı otoparkına inen rampa ağzı
	# (rampa, duvarları ve zemin boşluğu StationFloors.build_ramp'te)
	for px in [x0 + 0.25, gx1 - 0.25]:
		w.box(Vector3(0.5, G, 0.6), Vector3(px, G * 0.5, zf + 0.3), stone)
		for k in 3:
			w.box(Vector3(0.52, 0.18, 0.62), Vector3(px, 0.1 + k * 0.36, zf + 0.3), Tex.color_mat(Color(0.95, 0.75, 0.1), 0.6) if k % 2 == 0 else Tex.color_mat(Color(0.06, 0.06, 0.07), 0.6), false)
	w.box(Vector3(gx1 - x0, 0.6, 0.3), Vector3((x0 + gx1) * 0.5, G - 0.3, zf + 0.15), navy, false)
	w.label("OTOPARK GİRİŞ · ÇIKIŞ  ↓", Vector3((x0 + gx1) * 0.5, G - 0.3, zf - 0.02), 40, Color(1, 1, 1), PI, 3)
	# yükseklik barı (kaldırımın üstünde, saçaktan zincirle asılı)
	w.box(Vector3(6.0, 0.22, 0.08), Vector3((x0 + gx1) * 0.5, 3.25, zf - 0.6), Tex.color_mat(Color(0.95, 0.75, 0.1), 0.6), false)
	w.label("MAKS. YÜKSEKLİK 3,4 m", Vector3((x0 + gx1) * 0.5, 3.25, zf - 0.65), 18, Color(0.08, 0.08, 0.09), PI, 0)
	for sx in [-2.6, 2.6]:
		w.box(Vector3(0.02, 0.4, 0.02), Vector3((x0 + gx1) * 0.5 + sx, 3.55, zf - 0.6), Tex.color_mat(Color(0.2, 0.2, 0.22), 0.4, 0.8), false)
	w.box(Vector3(6.2, 0.06, 0.65), Vector3((x0 + gx1) * 0.5, 3.75, zf - 0.33), navy, false)
	w.box(Vector3(0.7, 0.7, 0.05), Vector3(gx1 - 0.25, 2.2, zf - 0.03), Tex.color_mat(Color(0.1, 0.25, 0.7), 0.5), false)
	w.label("P\n−1", Vector3(gx1 - 0.25, 2.2, zf - 0.06), 40, Color(1, 1, 1), PI, 0)
	# kaldırımda araç çıkışı işareti (sarı-siyah)
	for k in 9:
		w.box(Vector3(0.35, 0.01, 2.3), Vector3(77.2 + k * 0.85, 0.035, zf - 1.2), Tex.color_mat(Color(0.95, 0.75, 0.1) if k % 2 == 0 else Color(0.08, 0.08, 0.09), 0.6), false)
	w.label("ARAÇ ÇIKIŞI", Vector3(80.45, 0.05, zf - 1.2), 60, Color(0.95, 0.95, 0.95), PI, 0).rotation.x = - PI * 0.5
	# --- giriş holü: iki kat yüksekliğinde cam (zemin + 1. kat), taş portal, saçak
	var ah: = G + FH   # 8.2
	w.box(Vector3(ax1 - ax0, ah - 0.2, 0.06), Vector3(cx, (ah - 0.2) * 0.5 + 0.1, zf - 0.04), atrium_g, false)
	w.box(Vector3(ax1 - ax0 - 0.2, ah - 0.6, 0.02), Vector3(cx, ah * 0.5, zf + 0.25), warm, false)
	for k in 5:
		var mx: = ax0 + k * (ax1 - ax0) / 4.0
		if absf(mx - cx) < 0.5:
			continue
		w.box(Vector3(0.07, ah - 0.2, 0.14), Vector3(mx, (ah - 0.2) * 0.5 + 0.1, zf - 0.08), mull, false)
	for hy in [2.9, G, 6.2]:
		w.box(Vector3(ax1 - ax0, 0.08, 0.14), Vector3(cx, hy, zf - 0.08), mull, false)
	# holün içinde görünen kat döşemesi kenarı ve danışma
	w.box(Vector3(ax1 - ax0 - 0.2, 0.3, 0.3), Vector3(cx, G, zf + 0.2), stone, false)
	w.box(Vector3(2.0, 1.0, 0.4), Vector3(cx + 1.4, G + 0.5, zf + 0.35), navy, false)
	# taş portal
	for ex in [ax0 - 0.35, ax1 + 0.35]:
		w.box(Vector3(0.7, ah + 0.6, 0.9), Vector3(ex, (ah + 0.6) * 0.5, zf - 0.3), stone, true)
	w.box(Vector3(ax1 - ax0 + 1.4, 1.2, 0.9), Vector3(cx, ah + 0.6, zf - 0.3), stone, false)
	# rozet: lacivert disk, altın halka, yıldız
	var bc: = Vector3(cx, ah + 0.6, zf - 0.78)
	InteriorBuilder.rot_x_disc(w, 0.58, bc, Tex.color_mat(Color(0.8, 0.65, 0.28), 0.3, 0.85), 0.04)
	InteriorBuilder.rot_x_disc(w, 0.5, bc + Vector3(0, 0, -0.025), navy, 0.03)
	w.label("★", bc + Vector3(0, 0.04, -0.05), 90, Color(0.92, 0.78, 0.4), PI, 0)
	for sx in [-1.0, 1.0]:
		w.label("EMNİYET" if sx < 0 else "MÜDÜRLÜĞÜ", Vector3(cx + sx * 2.0, ah + 0.6, zf - 0.77), 44, Color(0.08, 0.15, 0.4), PI, 0)
	# kapı ve saçak
	w.box(Vector3(2.8, 2.7, 0.12), Vector3(cx, 1.35, zf - 0.07), mull, false)
	for sx in [-0.62, 0.62]:
		w.box(Vector3(1.15, 2.55, 0.04), Vector3(cx + sx * 1.15, 1.3, zf - 0.15), Tex.color_mat(Color(0.5, 0.65, 0.78, 0.45), 0.05, 0.3), false)
	for k in 3:
		w.box(Vector3(6.0 - k * 0.6, 0.15, 1.2 - k * 0.3), Vector3(cx, 0.075 + k * 0.15, zf - 0.6 + k * 0.15), conc, k < 1)
	w.box(Vector3(6.6, 0.28, 2.2), Vector3(cx, 3.55, zf - 1.1), stone, false)
	w.box(Vector3(6.65, 0.06, 2.25), Vector3(cx, 3.39, zf - 1.1), steel, false)
	w.box(Vector3(6.66, 0.34, 0.08), Vector3(cx, 3.55, zf - 2.22), navy, false)
	w.label("GİRİŞ · DANIŞMA · İHBAR · KAYIP", Vector3(cx, 3.55, zf - 2.27), 26, Color(1, 1, 1), PI, 0)
	for lx in [-2.4, -0.8, 0.8, 2.4]:
		w.box(Vector3(0.35, 0.02, 0.35), Vector3(cx + lx, 3.35, zf - 1.1), led, false)
	for sx in [-1.0, 1.0]:
		StationFloors._seg(w, Vector3(cx + sx * 3.0, 3.55, zf - 2.1), Vector3(cx + sx * 2.6, 5.4, zf - 0.05), 0.03, steel)
	w.label("155", Vector3(cx + 4.3, 2.4, zf - 0.04), 70, Color(0.08, 0.2, 0.55), PI, 4)
	# sağ zemin: halk hizmetleri vitrinleri (aydınlık) ve nöbetçi kulübesi
	for k in 3:
		var wx: = ax1 + 1.6 + k * 2.6
		if wx > x1 - 2.2:
			break
		w.box(Vector3(1.9, 2.6, 0.05), Vector3(wx, 1.85, zf - 0.03), glass, false)
		w.box(Vector3(1.8, 2.5, 0.02), Vector3(wx, 1.85, zf + 0.02), warm, false)
		w.box(Vector3(2.1, 0.12, 0.25), Vector3(wx, 0.5, zf - 0.12), stone_d, false)
	w.box(Vector3(1.6, 2.4, 1.6), Vector3(x1 - 0.3, 1.2, zf - 1.1), stone)
	w.box(Vector3(1.62, 0.7, 1.62), Vector3(x1 - 0.3, 1.65, zf - 1.1), glass, false)
	w.box(Vector3(1.8, 0.15, 1.8), Vector3(x1 - 0.3, 2.47, zf - 1.1), navy, false)
	w.label("NÖBETÇİ", Vector3(x1 - 0.3, 2.2, zf - 1.92), 18, Color(1, 1, 1), PI, 0)
	# --- üst katlar: cam bantlar, taş dikey kanatlar (ön ve batı cephe)
	for f in 3:
		var y0: = G + f * FH
		var ops: = f == 2
		for seg in [[x0 + 0.5, ax0 - 0.7], [ax1 + 0.7, x1 - 0.5]] if f == 0 else [[x0 + 0.5, x1 - 0.5]]:
			var s0: float = seg[0]
			var s1: float = seg[1]
			w.box(Vector3(s1 - s0, 2.5, 0.06), Vector3((s0 + s1) * 0.5, y0 + 1.55, zf - 0.03), glass, false)
			w.box(Vector3(s1 - s0, 0.08, 0.16), Vector3((s0 + s1) * 0.5, y0 + 0.3, zf - 0.08), mull, false)
			# aydınlık ofis pencereleri
			var nwin: = int((s1 - s0) / 1.75)
			for k in nwin:
				if (k * 5 + f * 3) % 4 == 0:
					w.box(Vector3(1.4, 2.3, 0.02), Vector3(s0 + 0.875 + k * 1.75, y0 + 1.55, zf + 0.0), warm, false)
		# batı cephe (köşe)
		w.box(Vector3(0.06, 2.5, depth - 1.0), Vector3(x0 - 0.03, y0 + 1.55, zc), glass, false)
		if ops:
			for k in 4:
				w.box(Vector3(wdt - 0.8, 0.12, 0.42), Vector3(cx, y0 + 0.75 + k * 0.55, zf - 0.32), louvre, false)
				w.box(Vector3(0.42, 0.12, depth - 1.0), Vector3(x0 - 0.32, y0 + 0.75 + k * 0.55, zc), louvre, false)
	# 2. kat (müdürlük): çıkma balkon, cam korkuluk
	var by: = G + FH
	w.box(Vector3(10.0, 0.25, 1.3), Vector3(cx, by + 0.05, zf - 0.65), stone, false)
	w.box(Vector3(10.0, 1.0, 0.04), Vector3(cx, by + 0.7, zf - 1.28), Tex.color_mat(Color(0.7, 0.82, 0.9, 0.3), 0.05, 0.3), false)
	w.box(Vector3(10.05, 0.06, 0.08), Vector3(cx, by + 1.22, zf - 1.28), steel, false)
	# dikey taş kanatlar
	var fx: = x0 + 0.35
	while fx < x1:
		if not (fx > ax0 - 0.8 and fx < ax1 + 0.8):
			w.box(Vector3(0.24, top - G, 0.6), Vector3(fx, (G + top) * 0.5, zf - 0.3), stone, false)
		else:
			w.box(Vector3(0.24, top - ah - 1.2, 0.6), Vector3(fx, (ah + 1.2 + top) * 0.5, zf - 0.3), stone, false)
		fx += 1.75
	var fz: = zf + 0.6
	while fz < zf + depth:
		w.box(Vector3(0.6, top - G, 0.24), Vector3(x0 - 0.3, (G + top) * 0.5, fz), stone, false)
		fz += 1.75
	# kat ayrım bantları ve LED şeritler
	for y in [G, G + FH, G + FH * 2.0]:
		w.box(Vector3(wdt + 0.1, 0.3, 0.12), Vector3(cx, y + 0.05, zf - 0.62), stone, false)
	w.box(Vector3(wdt + 0.1, 0.06, 0.06), Vector3(cx, G + FH * 2.0 + 0.24, zf - 0.7), blue_led, false)
	w.box(Vector3(0.06, 0.06, depth), Vector3(x0 - 0.7, G + FH * 2.0 + 0.24, zc), blue_led, false)
	# --- taç / parapet: "POLİS" ve kurum adı
	w.box(Vector3(wdt + 0.6, 1.1, depth + 0.6), Vector3(cx, top + 0.55, zc), navy, false)
	w.box(Vector3(wdt + 0.62, 0.06, 0.06), Vector3(cx, top + 1.08, zf - 0.32), blue_led, false)
	w.label("POLİS", Vector3(cx - 5.2, top + 0.55, zf - 0.32), 150, Color(1, 1, 1), PI, 0)
	w.label("EMNİYET MÜDÜRLÜĞÜ", Vector3(cx + 3.4, top + 0.55, zf - 0.32), 80, Color(0.92, 0.82, 0.5), PI, 0)
	w.label("POLİS", Vector3(x0 - 0.32, top + 0.55, zc), 150, Color(1, 1, 1), - PI * 0.5, 0)
	# --- çatı: helipad, telsiz direği, çanaklar, klima
	var hp: = Vector3(cx + 2.0, top + 1.12, zc + 3.0)
	w.box(Vector3(wdt - 0.4, 0.05, depth - 0.4), Vector3(cx, top + 1.08, zc), w.m_roof, false)
	w.cylinder(4.2, 0.05, hp, Tex.color_mat(Color(0.25, 0.26, 0.28), 0.9))
	w.cylinder(3.85, 0.02, hp + Vector3(0, 0.035, 0), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.7))
	w.cylinder(3.7, 0.025, hp + Vector3(0, 0.045, 0), Tex.color_mat(Color(0.25, 0.26, 0.28), 0.9))
	w.label("H", hp + Vector3(0, 0.08, 0), 520, Color(1, 1, 1), 0.0, 0).rotation.x = - PI * 0.5
	w.cylinder(0.14, 10.0, Vector3(x1 - 2.0, top + 6.0, zc + 7.5), metal)
	for k in 4:
		w.box(Vector3(1.8 - k * 0.35, 0.05, 0.05), Vector3(x1 - 2.0, top + 3.0 + k * 2.0, zc + 7.5), metal, false)
	w.sphere(0.16, Vector3(x1 - 2.0, top + 11.1, zc + 7.5), Tex.emissive_mat(Color(1.0, 0.1, 0.1), 2.5))
	for k in 2:
		w.prop(Bldg.sat_dish(), Transform3D(Basis(Vector3.UP, PI * 0.8), Vector3(x0 + 2.5 + k * 1.6, top + 1.1, zc + 7.0)).scaled_local(Vector3(2.2, 2.2, 2.2)))
	for k in 4:
		w.prop(Bldg.ac_unit(), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x0 + 1.5, top + 1.1, zc - 6.0 + k * 1.2)))
	# --- bayraklar (kaldırımın arkası, giriş iki yanında)
	var red: = Tex.color_mat(Color(0.82, 0.05, 0.08), 0.8)
	var wht: = Tex.color_mat(Color(0.98, 0.98, 0.98), 0.8)
	for pk in [[ax0 - 1.6, true], [ax1 + 1.6, true]]:
		var base: = Vector3(pk[0], 0, zf - 1.9)
		w.cylinder(0.07, 9.0, base + Vector3(0, 4.5, 0), metal, true)
		w.sphere(0.1, base + Vector3(0, 9.05, 0), Tex.color_mat(Color(0.85, 0.7, 0.2), 0.3, 0.8))
		var fc: = base + Vector3(0.95, 8.2, 0)
		w.box(Vector3(1.8, 1.2, 0.02), fc, red, false)
		for sz in [-1.0, 1.0]:
			rot_x_disc(w, 0.3, fc + Vector3(-0.25, 0, sz * 0.012), wht, 0.004)
			rot_x_disc(w, 0.24, fc + Vector3(-0.18, 0, sz * 0.016), red, 0.004)
			w.label("★", fc + Vector3(0.18, 0, sz * 0.02), 40, Color(1, 1, 1), 0.0 if sz > 0 else PI, 0)
	# kaldırım kenarı babaları
	var x: = x0 + 1.0
	while x < x1 - 1.5:
		if absf(x - cx) > 3.4 and x > gx1 + 0.4:
			w.cylinder(0.12, 0.8, Vector3(x, 0.4, WorldBuilder.MAIN_HALF + 0.45), Tex.color_mat(Color(0.15, 0.15, 0.17), 0.5, 0.4), true)
		x += 2.2
	for px in [x0 + 0.4, x1 - 0.4]:
		w.box(Vector3(0.18, 0.15, 0.35), Vector3(px, G - 0.2, zf - 0.25), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.4), false)
	var l: = OmniLight3D.new()
	l.position = Vector3(cx, 3.2, zf - 1.2)
	l.omni_range = 8.0
	l.light_energy = 1.0
	l.light_color = Color(0.85, 0.92, 1.0)
	w.geo_root.add_child(l)
	var l2: = OmniLight3D.new()
	l2.position = Vector3((x0 + gx1) * 0.5, 3.4, zf + 2.5)
	l2.omni_range = 7.0
	l2.light_energy = 0.8
	l2.light_color = Color(0.95, 0.97, 1.0)
	w.geo_root.add_child(l2)
	w.points["karakol"] = Vector3(cx, 0.3, 5.0)
	w.points["pd_door_out"] = Vector3(cx, 0, zf - 1.3)
	w.points["pd_parking"] = [[Vector3(91.0, 0.3, 5.6), PI * 0.5, "polis"], [Vector3(96.2, 0.3, 5.6), PI * 0.5, "zirhli"]]
	w.shop_labels["Karakol"] = Vector3(cx, 0, zf)


## v0.44.5: giriş katı baştan tasarlandı (StationGround): geniş danışma salonu, ferah bekleme salonu girişi,
## büyütülmüş nezarethane, girişte X-ray ve emanet odası; eski cephanelik kaldırıldı.
static func build_station_interior(w: WorldBuilder) -> void :
	StationGround.build(w)


static func _plant(w: WorldBuilder, p: Vector3, big: bool = true) -> void:
	var pot: = Tex.color_mat(Color(0.62, 0.32, 0.2), 0.8)
	var leaf: = Tex.color_mat(Color(0.18, 0.42, 0.16), 0.7)
	var leaf2: = Tex.color_mat(Color(0.25, 0.52, 0.2), 0.7)
	var hgt: = 1.35 if big else 0.75
	w.cylinder(0.22, 0.42, p + Vector3(0, 0.21, 0), pot, true, 0.26)
	w.cylinder(0.21, 0.02, p + Vector3(0, 0.42, 0), Tex.color_mat(Color(0.2, 0.14, 0.1)))
	w.cylinder(0.025, hgt - 0.4, p + Vector3(0, 0.42 + (hgt - 0.4) * 0.5, 0), Tex.color_mat(Color(0.35, 0.25, 0.15)))
	var rng: = RandomNumberGenerator.new()
	rng.seed = int(absf(p.x * 13.0 + p.z * 7.0))
	for i in (6 if big else 4):
		var a: = i * 2.4
		var r: = rng.randf_range(0.12, 0.28)
		w.sphere(rng.randf_range(0.17, 0.26) * (1.0 if big else 0.75), p + Vector3(cos(a) * r, hgt - rng.randf_range(0.0, 0.45), sin(a) * r), leaf if i % 2 == 0 else leaf2)

## Duvara asılı düz levha: n = duvardan odaya doğru normal (±x / ±z), yaw: o yönden okunur.
static func _wall_sign(w: WorldBuilder, c: Vector3, n: Vector3, wd: float, ht: float, mat: Material, text: String = "", fs: int = 16, tc: Color = Color(1, 1, 1), ty: float = 0.0, outline: int = 0) -> void:
	var sz: = Vector3(0.025, ht, wd) if absf(n.x) > 0.5 else Vector3(wd, ht, 0.025)
	w.box(sz, c, mat, false)
	if text != "":
		var yaw: = atan2(n.x, n.z)
		w.label(text, c + n * 0.02 + Vector3(0, ty, 0), fs, tc, yaw, outline)

static func _extinguisher(w: WorldBuilder, p: Vector3) -> void:
	w.cylinder(0.08, 0.5, p + Vector3(0, 0.55, 0), Tex.color_mat(Color(0.8, 0.08, 0.06), 0.4, 0.2))
	w.cylinder(0.03, 0.08, p + Vector3(0, 0.84, 0), Tex.color_mat(Color(0.1, 0.1, 0.1)))
	w.box(Vector3(0.22, 0.04, 0.04), p + Vector3(0, 0.3, 0), Tex.color_mat(Color(0.2, 0.2, 0.22)), false)

static func _bin(w: WorldBuilder, p: Vector3) -> void:
	w.cylinder(0.17, 0.5, p + Vector3(0, 0.25, 0), Tex.color_mat(Color(0.22, 0.3, 0.26), 0.5, 0.3), true, 0.19)
	w.cylinder(0.19, 0.03, p + Vector3(0, 0.51, 0), Tex.color_mat(Color(0.1, 0.1, 0.1)))

static func _clock(w: WorldBuilder, c: Vector3, n: Vector3) -> void:
	# yalnız z duvarlarına (disk z yönüne bakar)
	rot_x_disc(w, 0.2, c, Tex.color_mat(Color(0.12, 0.12, 0.14)), 0.03)
	rot_x_disc(w, 0.175, c + n * 0.018, Tex.color_mat(Color(0.97, 0.97, 0.94)), 0.01)
	var yaw: = atan2(n.x, n.z)
	w.label("12", c + n * 0.03 + Vector3(0, 0.13, 0), 9, Color(0.1, 0.1, 0.1), yaw, 0)
	w.label("6", c + n * 0.03 + Vector3(0, -0.13, 0), 9, Color(0.1, 0.1, 0.1), yaw, 0)
	var side: = Vector3(n.z, 0, - n.x)
	w.box(Vector3(0.012, 0.11, 0.008) if absf(n.z) > 0.5 else Vector3(0.008, 0.11, 0.012), c + n * 0.03 + Vector3(0, 0.05, 0), Tex.color_mat(Color(0.05, 0.05, 0.05)), false)
	w.box(Vector3(0.1, 0.012, 0.008), c + n * 0.03 + side * 0.04, Tex.color_mat(Color(0.05, 0.05, 0.05)), false)

static func _tv(w: WorldBuilder, c: Vector3, n: Vector3, news: String) -> void:
	var yaw: = atan2(n.x, n.z)
	var along_x: = absf(n.z) > 0.5
	w.box(Vector3(1.1, 0.66, 0.07) if along_x else Vector3(0.07, 0.66, 1.1), c, Tex.color_mat(Color(0.05, 0.05, 0.06), 0.3), false)
	w.box(Vector3(1.02, 0.58, 0.01) if along_x else Vector3(0.01, 0.58, 1.02), c + n * 0.04, Tex.emissive_mat(Color(0.25, 0.45, 0.7), 0.9), false)
	w.box(Vector3(1.02, 0.1, 0.01) if along_x else Vector3(0.01, 0.1, 1.02), c + n * 0.045 + Vector3(0, -0.22, 0), Tex.emissive_mat(Color(0.75, 0.08, 0.08), 1.0), false)
	w.label("SON DAKİKA", c + n * 0.055 + Vector3(0, -0.22, 0), 11, Color(1, 1, 1), yaw, 0)
	w.label(news, c + n * 0.055 + Vector3(0, 0.05, 0), 12, Color(1, 1, 1), yaw, 2)

static func _desk_clutter(w: WorldBuilder, top: Vector3, seed_v: int) -> void:
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	var paper: = Tex.color_mat(Color(0.96, 0.96, 0.93))
	for k in rng.randi_range(2, 4):
		w.box(Vector3(0.22, 0.004, 0.3), top + Vector3(rng.randf_range(-0.5, -0.32), 0.003 + k * 0.004, rng.randf_range(0.02, 0.2)), paper, false, rng.randf_range(-0.4, 0.4))
	for k in 3:
		w.box(Vector3(0.06, 0.3, 0.22), top + Vector3(0.52 + k * 0.065, 0.15, -0.27), Tex.color_mat(Color.from_hsv(rng.randf(), 0.55, 0.6)), false)
	# ince belli çay bardağı ve tabağı
	w.cylinder(0.05, 0.008, top + Vector3(0.35, 0.004, 0.22), Tex.color_mat(Color(0.9, 0.9, 0.92)))
	w.cylinder(0.026, 0.085, top + Vector3(0.35, 0.05, 0.22), Tex.color_mat(Color(0.65, 0.22, 0.08, 0.85), 0.1))
	# masa telefonu
	w.box(Vector3(0.16, 0.05, 0.2), top + Vector3(-0.62, 0.025, -0.25), Tex.color_mat(Color(0.12, 0.12, 0.13)), false)
	w.box(Vector3(0.05, 0.04, 0.2), top + Vector3(-0.69, 0.07, -0.25), Tex.color_mat(Color(0.12, 0.12, 0.13)), false)

static func _collider(w: WorldBuilder, size: Vector3, center: Vector3) -> void :
	var cs: = CollisionShape3D.new()
	var sh: = BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = center
	w._static_body.add_child(cs)


static func build_kose(w: WorldBuilder) -> void :
	var r: = KOSE_RECT
	var c: = Vector3(r.get_center().x, 0, r.get_center().y)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 5150
	var m_dirt: = Tex.pbr("dirt", Vector3(5, 5, 5), null, 1.0)
	var m_briket: = Tex.pbr("briket", Vector3(2, 2, 2), null, 1.0)
	var m_rust: = Tex.pbr("rust", Vector3(2, 2, 2), null, 1.0)
	var wood: = Tex.color_mat(Color(0.52, 0.38, 0.24), 0.9)
	w.box(Vector3(r.size.x, 0.05, r.size.y), Vector3(c.x, 0.025, c.z), m_dirt, false)

	wall(w, Vector3(r.position.x, 0, r.end.y - 0.1), Vector3(r.end.x, 0, r.end.y - 0.1), 0.95, m_briket, [[5.5, 12.5]], 0.25, false)
	wall(w, Vector3(r.position.x + 0.1, 0, r.position.y), Vector3(r.position.x + 0.1, 0, r.end.y), 1.25, m_briket, [[9.5, 13.0]], 0.25, false)
	w.box(Vector3(r.size.x, 2.6, 0.3), Vector3(c.x, 1.3, r.position.y + 0.15), m_briket)
	for k in 6:
		w.box(Vector3(0.4, 0.2, 0.2), Vector3(rng.randf_range(r.position.x + 1, r.end.x - 1), 0.1, rng.randf_range(r.position.y + 1, r.end.y - 1)), m_briket, false, rng.randf() * PI)

	var sofa_p: = Vector3(c.x - 2.0, 0, r.position.y + 2.0)
	sofa(w, sofa_p, 2.2, true, Vector3(0, 0, 1), Tex.color_mat(Color(0.42, 0.28, 0.2), 0.95), Tex.color_mat(Color(0.3, 0.32, 0.4), 0.95))
	w.seats.append([sofa_p + Vector3(-0.5, 0, 0.1), 0.0, "kose"])
	w.seats.append([sofa_p + Vector3(0.5, 0, 0.1), 0.0, "kose"])

	var tp: = Vector3(c.x + 1.5, 0, c.z - 2.5)
	w.cylinder(0.6, 0.06, tp + Vector3(0, 0.72, 0), wood, true)
	w.cylinder(0.18, 0.66, tp + Vector3(0, 0.36, 0), wood)
	w.cylinder(0.6, 0.06, tp + Vector3(0, 0.03, 0), wood)
	w.box(Vector3(0.5, 0.04, 0.35), tp + Vector3(0, 0.77, 0), Tex.color_mat(Color(0.35, 0.18, 0.08), 0.6), false)
	w.label("TAVLA", tp + Vector3(0, 0.795, 0), 14, Color(0.95, 0.85, 0.6), 0.0, 0).rotation.x = - PI * 0.5
	for k in 4:
		var a: = k * TAU / 4.0 + 0.4
		var sp: = tp + Vector3(cos(a) * 1.05, 0, sin(a) * 1.05)
		var yaw: = atan2(tp.x - sp.x, tp.z - sp.z)
		var col: = Color(0.95, 0.95, 0.95) if k % 2 == 0 else Color(0.8, 0.12, 0.1)
		w.box(Vector3(0.44, 0.04, 0.42), sp + Vector3(0, 0.44, 0), Tex.color_mat(col, 0.5), false, yaw)
		w.box(Vector3(0.44, 0.45, 0.04), sp + Vector3(0, 0.68, 0) - Vector3(sin(yaw), 0, cos(yaw)) * 0.2, Tex.color_mat(col, 0.5), false, yaw)
		w.seats.append([sp, yaw, "kose"])

	var bp: = Vector3(c.x - 3.0, 0, c.z + 3.2)
	w.cylinder(0.32, 0.9, bp + Vector3(0, 0.45, 0), m_rust, true)
	w.cylinder(0.27, 0.05, bp + Vector3(0, 0.88, 0), Tex.emissive_mat(Color(1.0, 0.45, 0.1), 3.0))
	var fl: = OmniLight3D.new()
	fl.position = bp + Vector3(0, 1.3, 0)
	fl.omni_range = 6.5
	fl.light_energy = 1.4
	fl.light_color = Color(1.0, 0.55, 0.25)
	fl.shadow_enabled = false
	w.geo_root.add_child(fl)
	w.fire_lights.append(fl)

	var gp: = Vector3(r.position.x + 1.6, 0, c.z + 3.0)
	for sz in [-1.2, 1.2]:
		w.cylinder(0.05, 1.2, gp + Vector3(0, 0.6, sz), Tex.color_mat(Color(0.95, 0.95, 0.95)))
	w.box(Vector3(0.08, 0.08, 2.5), gp + Vector3(0, 1.2, 0), Tex.color_mat(Color(0.95, 0.95, 0.95)), false)
	w.sphere(0.11, gp + Vector3(3.0, 0.11, 0.6), Tex.color_mat(Color(0.95, 0.95, 0.95)))

	for k in 3:
		w.cylinder(0.36, 0.22, Vector3(r.end.x - 1.2, 0.11 + k * 0.23, r.position.y + 1.4), Tex.color_mat(Color(0.07, 0.07, 0.07), 0.9))
	for k in 3:
		w.box(Vector3(0.55, 0.32, 0.4), Vector3(r.end.x - 2.6 + k * 0.1, 0.16 + (k % 2) * 0.32, r.position.y + 1.2), Tex.color_mat(Color(0.2, 0.45, 0.25) if k != 1 else Color(0.8, 0.5, 0.1), 0.7), false, k * 0.2)

	var poles: = [Vector3(r.position.x + 0.6, 0, r.end.y - 0.6), Vector3(r.end.x - 0.6, 0, r.end.y - 0.6), Vector3(r.end.x - 0.6, 0, r.position.y + 0.6), Vector3(r.position.x + 0.6, 0, r.position.y + 0.6)]
	for p in poles:
		w.cylinder(0.06, 3.2, p + Vector3(0, 1.6, 0), Tex.color_mat(Color(0.35, 0.27, 0.2), 0.9))
	for i in 4:
		var a2: Vector3 = poles[i] + Vector3(0, 3.0, 0)
		var b2: Vector3 = poles[(i + 1) % 4] + Vector3(0, 3.0, 0)
		var n: = int(a2.distance_to(b2) / 1.4)
		for k in n:
			var t: = (k + 0.5) / n
			var sag: = sin(t * PI) * 0.45
			w.sphere(0.07, a2.lerp(b2, t) - Vector3(0, sag, 0), w.bulb_mat)
	var night: = OmniLight3D.new()
	night.position = c + Vector3(0, 2.6, 0)
	night.omni_range = 11.0
	night.light_energy = 0.8
	night.light_color = Color(1.0, 0.8, 0.5)
	night.shadow_enabled = false
	w.geo_root.add_child(night)

	w.box(Vector3(2.2, 0.6, 0.06), Vector3(c.x + 4.0, 1.7, r.end.y - 0.3), wood, false)
	w.label("KÖŞE", Vector3(c.x + 4.0, 1.7, r.end.y - 0.34), 60, Color(0.95, 0.9, 0.75), PI, 4)
	var tags: = [["BİZİM MAHALLE", Color(0.9, 0.15, 0.15)], ["HIRT'IN ÇOCUKLARI", Color(0.95, 0.8, 0.1)], ["SANAYİ", Color(0.2, 0.55, 0.95)], ["ÇAKAL GİREMEZ", Color(0.1, 0.1, 0.1)]]

	w.box(Vector3(0.3, 2.3, r.size.y - 0.3), Vector3(r.end.x - 0.15, 1.15, r.get_center().y + 0.05), m_briket)
	for i in tags.size():
		w.graffiti_piece(GraffitiAtlas.index_of(tags[i][0]), Vector3(r.end.x - 0.32, 1.3, r.position.y + 3.5 + i * 4.5), - PI * 0.5, 3.8)
	w.points["kose"] = c
	w.shop_labels["Köşe"] = c
	w.ped_chains.append([Vector3(c.x, 0, r.end.y + 1.2), Vector3(c.x, 0, r.end.y - 2.5), c + Vector3(0, 0, 2.0), c, c + Vector3(0, 0, -4.0), Vector3(c.x - 2.0, 0, r.position.y + 3.0)])
	w.ped_chains.append([Vector3(r.position.x - 1.2, 0, r.position.y + 11.2), Vector3(r.position.x + 2.0, 0, r.position.y + 11.2), c + Vector3(-3.0, 0, 0)])
