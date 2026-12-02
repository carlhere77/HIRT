class_name SahilkentEvler
extends RefCounted
## v0.88.0: Sahilkent arsalarının ~%80'i doldu: her dolu arsada sokağa bakan 2–5 minyatür ev (Blender'da 36 farklı model,
## 2-3-4 katlı), ön bahçe + beyaz çit + kapıdan eve taş yol + posta kutusu; arka bahçede ağaçlar, çalılar, çiçek
## tarhları, salıncak/çardak. Arsaların ~%10'u mahalle parkı. Kalan ~%20 boş "ARSA" olarak duruyor.
## Evler köşe rengiyle boyalı → her ev 2 yüzey (boya + cam); MultiMesh ile çizilir, ~260 m'den sonra gizlenir.

const DIR: = "res://assets/models/evler/"
const ON_BAHCE: = 4.2          # sokak kenarından ev cephesine (veranda dahil) mesafe
const CIT_IC: = 0.6            # çitin arsa kenarından içeri uzaklığı

static var _info: Dictionary = {}
static var _mesh: Dictionary = {}
static var _boya: StandardMaterial3D
static var _cam: StandardMaterial3D

static func _load(w) -> void:
	if not _info.is_empty():
		return
	var f: = FileAccess.open(DIR + "evler.json", FileAccess.READ)
	if f == null:
		push_warning("evler.json yok")
		return
	_info = JSON.parse_string(f.get_as_text())
	_boya = StandardMaterial3D.new()
	_boya.vertex_color_use_as_albedo = true
	_boya.roughness = 0.8
	_cam = StandardMaterial3D.new()
	_cam.albedo_color = Color(0.2, 0.32, 0.42)
	_cam.roughness = 0.3      # parlak cam uzakta beyaz nokta nokta parlıyordu
	_cam.metallic = 0.0
	_cam.emission_enabled = true
	_cam.emission = Color(1.0, 0.78, 0.45)
	_cam.emission_energy_multiplier = 0.0
	w.m_facades.append(_cam)       # geceleri pencereler sıcak sarı yanar (WorldBuilder.set_night_windows)

static func mesh(nm: String) -> ArrayMesh:
	if _mesh.has(nm):
		return _mesh[nm]
	var src: ArrayMesh = ShopInteriors.glb_mesh(DIR + nm + ".glb")
	var am: ArrayMesh = null
	if src != null:
		am = src.duplicate()
		for i in am.get_surface_count():
			var m: Material = am.surface_get_material(i)
			var nmm: String = m.resource_name if m != null else ""
			am.surface_set_material(i, _cam if nmm.begins_with("ev_cam") else _boya)
	_mesh[nm] = am
	return am

static func _bb(nm: String) -> Array:
	return (_info[nm] as Dictionary)["bb"]

## dünya AABB'si (xz) — yaw yalnız 0, ±90°, 180°
static func _foot(nm: String, p: Vector3, yaw: float, grow: float = 0.0) -> Rect2:
	var b: Array = _bb(nm)
	var pts: = [Vector2(b[0], b[4]), Vector2(b[1], b[4]), Vector2(b[1], b[5]), Vector2(b[0], b[5])]
	var r: = Rect2()
	for i in 4:
		var v: Vector3 = Basis(Vector3.UP, yaw) * Vector3(pts[i].x, 0, pts[i].y)
		var q: = Vector2(p.x + v.x, p.z + v.z)
		if i == 0:
			r = Rect2(q, Vector2.ZERO)
		else:
			r = r.expand(q)
	return r.grow(grow)

static func _put(w, nm: String, p: Vector3, yaw: float, vis: float, shadow: bool) -> void:
	var m: = mesh(nm)
	if m == null:
		return
	w.inst("sev_" + nm, m, Transform3D(Basis(Vector3.UP, yaw), p), vis, shadow, Color.WHITE, 120.0)

static func _ok(r: Rect2, plot: Rect2, used: Array) -> bool:
	if not plot.encloses(r):
		return false
	for u in used:
		if (u as Rect2).intersects(r):
			return false
	return true

## sides: [[kenar orta noktası, dışa bakan yön (Vector3), ev yaw'ı], ...] — yola bakan kenarlar
static func fill(w, pid: String, r: Rect2, sides: Array) -> bool:
	_load(w)
	if _info.is_empty():
		return false
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(pid) + 88
	var roll: = rng.randf()
	if roll < 0.2:
		return false                       # boş arsa kalır
	# çimen (arsa toprağının 3 cm üstü)
	var g: = r.grow(-0.12)
	w.box(Vector3(g.size.x, 0.03, g.size.y), Vector3(g.get_center().x, 0.015, g.get_center().y), w.m_grass, false)
	if roll < 0.3:
		_park(w, r, rng)
		_hm(w, "park").append(r)
		return true
	var houses: Array = []
	for k in _info:
		if (k as String).begins_with("ev_") and (_info[k] as Dictionary).has("F"):
			houses.append(k)
	houses.sort()
	var used: Array = []
	var doors: Array = []          # [kapı önü dünya konumu, dışa yön, çit hattındaki nokta]
	var plot: = r.grow(-0.8)
	var count: = 0
	for si in mini(sides.size(), 2):
		var sd: Array = sides[si]
		var n: Vector3 = sd[1]
		var yaw: float = sd[2]
		var t: = Vector3(cos(yaw), 0, -sin(yaw))     # evin yerel +x'i
		var edge_c: Vector3 = sd[0]
		var L: float = r.size.x if absf(n.z) > 0.5 else r.size.y
		var s: = -L * 0.5 + rng.randf_range(1.2, 3.0)
		var tries: = 0
		while s < L * 0.5 - 4.0 and tries < 14:
			tries += 1
			var nm: String = houses[rng.randi() % houses.size()]
			var b: Array = _bb(nm)
			var wl: float = float(b[1]) - float(b[0])
			var front: float = float(b[5])
			var cs: float = s - float(b[0])
			if cs + float(b[1]) > L * 0.5 - 1.0:
				break
			var p: = edge_c + t * cs - n * (ON_BAHCE + front)
			p.y = 0.03
			var fr: = _foot(nm, p, yaw, 1.2)
			if _ok(_foot(nm, p, yaw, 0.2), plot, used):
				used.append(fr)
				_hm(w, "evler").append(_foot(nm, p, yaw, 0.0))
				_put(w, nm, p, yaw, 260.0, true)
				var inf: Dictionary = _info[nm]
				var core: = Vector3(float(inf["W"]), float(inf["H"]), float(inf["D"]))
				YeniBolge._col(w, core, p + Vector3(0, core.y * 0.5, 0), yaw)
				var dx: float = float((_info[nm] as Dictionary)["kapi_x"])
				var door: = p + t * dx + n * (core.z * 0.5)
				doors.append([door, n, edge_c + t * (cs + dx) - n * CIT_IC])
				count += 1
				s = cs + float(b[1]) + rng.randf_range(2.2, 4.0)
			else:
				s += 2.0
	if count == 0:
		_park(w, r, rng)
		_hm(w, "park").append(r)
		return true
	_hm(w, "dolu").append(r)
	# --- çit (yola bakan kenarlarda, kapı önlerinde 1,4 m boşluk) + taş yol + posta kutusu
	for si in mini(sides.size(), 2):
		var sd: Array = sides[si]
		var n: Vector3 = sd[1]
		var yaw: float = sd[2]
		var t: = Vector3(cos(yaw), 0, -sin(yaw))
		var L: float = r.size.x if absf(n.z) > 0.5 else r.size.y
		var base: Vector3 = (sd[0] as Vector3) - n * CIT_IC
		var gaps: Array = []
		for d in doors:
			if (d[1] as Vector3).dot(n) > 0.9:
				gaps.append((d[2] as Vector3 - base).dot(t))
		var x: = -L * 0.5 + 1.2
		var run0: = x
		while x + 2.0 <= L * 0.5 - 1.2:
			var blocked: = false
			for gp in gaps:
				if absf(x + 1.0 - float(gp)) < 1.7:
					blocked = true
			if blocked:
				if x > run0 + 0.01:
					_fence_col(w, base, t, run0, x, yaw)
				x += 2.0
				run0 = x
				continue
			_put(w, "ev_cit", base + t * (x + 1.0) + Vector3(0, 0.03, 0), yaw, 110.0, false)
			x += 2.0
		if x > run0 + 0.01:
			_fence_col(w, base, t, run0, x, yaw)
	var stone: = Tex.color_mat(Color(0.78, 0.74, 0.68), 0.85)
	for d in doors:
		var door: Vector3 = d[0]
		var n2: Vector3 = d[1]
		var gate: Vector3 = d[2]
		var a: = Vector3(door.x, 0, door.z) + n2 * 1.9
		var b2: = Vector3(gate.x, 0, gate.z)
		var ln: = a.distance_to(b2)
		if ln > 0.5:
			var k: = 0.0
			while k < ln:
				var q: = a.lerp(b2, (k + 0.3) / ln)
				w.box(Vector3(0.9, 0.04, 0.5) if absf(n2.x) < 0.5 else Vector3(0.5, 0.04, 0.9), q + Vector3(0, 0.035, 0), stone, false)
				k += 0.75
		var tt: = Vector3(n2.z, 0, -n2.x)
		_put(w, "ev_posta", b2 + tt * 1.1 - n2 * 0.25 + Vector3(0, 0.03, 0), atan2(n2.x, n2.z), 80.0, false)
		# kapı önü çiçek tarhları
		for sg in [-1.0, 1.0]:
			var tp: Vector3 = a + tt * float(sg) * 1.8 - n2 * 0.6
			var tr: = Rect2(Vector2(tp.x, tp.z) - Vector2(1.0, 1.0), Vector2(2.0, 2.0))
			if plot.has_point(Vector2(tp.x, tp.z)):
				_put(w, "ev_tarh" if rng.randf() < 0.55 else "ev_cali_%d" % (rng.randi() % 3), tp + Vector3(0, 0.03, 0), atan2(tt.x, tt.z), 90.0, false)
	# --- arka bahçe: ağaçlar, çalılar, salıncak / çardak
	_garden(w, r, plot, used, rng, 10 + rng.randi() % 6)
	return true

## harita verisi (YeniBolge.build kurar); yoksa boş dizi
static func _hm(w, k: String) -> Array:
	var d: Dictionary = w.points.get("sk_harita", {})
	if not d.has(k):
		d[k] = []
	return d[k]

static func _fence_col(w, base: Vector3, t: Vector3, a: float, b: float, yaw: float) -> void:
	var c: = base + t * ((a + b) * 0.5)
	YeniBolge._col(w, Vector3(b - a, 0.95, 0.12), c + Vector3(0, 0.5, 0), yaw)

static func _garden(w, r: Rect2, plot: Rect2, used: Array, rng: RandomNumberGenerator, n: int) -> void:
	var trees: = ["ev_agac_0", "ev_agac_1", "ev_agac_2", "ev_cam_0", "ev_cam_1", "ev_cicekagac_0", "ev_cicekagac_1", "ev_cicekagac_2"]
	var placed: Array = []
	# bir oyun donatısı
	if rng.randf() < 0.55:
		var nm: String = "ev_salincak" if rng.randf() < 0.5 else "ev_kamelya"
		for t in 20:
			var p: = Vector3(rng.randf_range(plot.position.x + 3, plot.end.x - 3), 0.03, rng.randf_range(plot.position.y + 3, plot.end.y - 3))
			var fr: = Rect2(Vector2(p.x, p.z) - Vector2(2.2, 2.2), Vector2(4.4, 4.4))
			if _ok(fr, plot, used):
				used.append(fr)
				_put(w, nm, p, rng.randf() * TAU if nm == "ev_kamelya" else (0.0 if rng.randf() < 0.5 else PI * 0.5), 140.0, true)
				if nm == "ev_kamelya":
					for k in 6:
						var a: = k * PI / 3.0
						YeniBolge._col(w, Vector3(0.14, 2.3, 0.14), p + Vector3(cos(a) * 1.4, 1.15, sin(a) * 1.4))
				else:
					YeniBolge._col(w, Vector3(2.6, 2.4, 1.2), p + Vector3(0, 1.2, 0))
				break
	var tries: = 0
	var got: = 0
	while got < n and tries < n * 6:
		tries += 1
		var p: = Vector3(rng.randf_range(plot.position.x + 1.5, plot.end.x - 1.5), 0.03, rng.randf_range(plot.position.y + 1.5, plot.end.y - 1.5))
		var fr: = Rect2(Vector2(p.x, p.z) - Vector2(1.2, 1.2), Vector2(2.4, 2.4))
		if not _ok(fr, plot, used):
			continue
		var far: = true
		for q in placed:
			if (q as Vector3).distance_to(p) < 3.6:
				far = false
				break
		if not far:
			continue
		placed.append(p)
		var bush: = rng.randf() < 0.35
		var nm2: String = ("ev_cali_%d" % (rng.randi() % 3)) if bush else trees[rng.randi() % trees.size()]
		var sc: = rng.randf_range(0.85, 1.2)
		w.inst("sev_" + nm2, mesh(nm2), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc, sc)), p), 200.0 if not bush else 110.0, not bush, Color.WHITE, 120.0)
		if not bush:
			YeniBolge._col(w, Vector3(0.35, 3.0, 0.35), p + Vector3(0, 1.5, 0))
		got += 1

## mahalle parkı: çardak, banklar, ağaç kümeleri, çiçek tarhları, ortada taş meydan
static func _park(w, r: Rect2, rng: RandomNumberGenerator) -> void:
	var c: = Vector3(r.get_center().x, 0.03, r.get_center().y)
	var stone: = Tex.color_mat(Color(0.8, 0.76, 0.7), 0.85)
	w.box(Vector3(9.0, 0.04, 9.0), c + Vector3(0, 0.02, 0), stone, false)
	for k in 2:
		var hz: bool = k == 0
		w.box(Vector3(r.size.x - 2.0, 0.035, 1.8) if hz else Vector3(1.8, 0.035, r.size.y - 2.0), c + Vector3(0, 0.0175, 0), stone, false)
	_put(w, "ev_kamelya", c, rng.randf() * TAU, 160.0, true)
	for k in 6:
		var a: = k * PI / 3.0
		YeniBolge._col(w, Vector3(0.14, 2.3, 0.14), c + Vector3(cos(a) * 1.4, 1.15, sin(a) * 1.4))
	for s in [Vector3(5.6, 0, 0), Vector3(-5.6, 0, 0), Vector3(0, 0, 5.6), Vector3(0, 0, -5.6)]:
		var yaw: = atan2(-s.x, -s.z)
		YeniBolge._put(w, "kent_banki", c + s * 0.95 + Vector3(0.0, 0.0, 0.0) + (Vector3(cos(yaw), 0, -sin(yaw)) * 2.2), yaw, 80.0)
		YeniBolge._col(w, Vector3(1.8, 0.5, 0.5), c + s * 0.95 + (Vector3(cos(yaw), 0, -sin(yaw)) * 2.2) + Vector3(0, 0.25, 0), yaw)
		_put(w, "ev_tarh", c + s * 0.95 - (Vector3(cos(yaw), 0, -sin(yaw)) * 2.4), yaw, 90.0, false)
	var used: Array = [Rect2(Vector2(c.x, c.z) - Vector2(6.5, 6.5), Vector2(13, 13)),
		Rect2(Vector2(r.position.x, c.z - 1.6), Vector2(r.size.x, 3.2)), Rect2(Vector2(c.x - 1.6, r.position.y), Vector2(3.2, r.size.y))]
	if rng.randf() < 0.6:
		var sp: = Vector3(r.position.x + r.size.x * 0.25, 0.03, r.position.y + r.size.y * 0.25)
		_put(w, "ev_salincak", sp, 0.0, 140.0, true)
		YeniBolge._col(w, Vector3(2.6, 2.4, 1.2), sp + Vector3(0, 1.2, 0))
		used.append(Rect2(Vector2(sp.x, sp.z) - Vector2(2.5, 2.5), Vector2(5, 5)))
	_garden(w, r, r.grow(-1.0), used, rng, 16 + rng.randi() % 8)
