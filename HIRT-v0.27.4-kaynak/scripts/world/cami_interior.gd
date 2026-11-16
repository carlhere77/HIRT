class_name CamiInterior
extends RefCounted
## v0.49.0: Kavaklık Camii içi baştan modellendi.
## Kıble duvarı kuzeyde (−z), giriş güneyde (+z). Klasik tek kubbeli mahalle camisi düzeni:
##  • Saf çizgili, mihrap kemerli seccade desenli halı — her saf ve her kişilik yer halının desenine oturur
##  • Derin, sivri kemerli mermer mihrap: niş, mukarnas başlık, altın kemer çerçeveleri, kuşak, iki şamdan
##  • Ahşap kafes yan panolu minber: kapı tacı, korkuluk, tepede dört sütunlu köşk ve külah
##  • Altıgen ahşap vaaz kürsüsü, kafesli müezzin mahfili, Kur'an rafı ve rahleler, ayakkabılıklar
##  • İznik tarzı çini kuşağı, bordürler, kubbe altında mavi-altın kuşak, kalem işi kubbe içi
##  • Sivri kemerli vitray pencereler, mihrabın üstünde yuvarlak vitray, üç halkalı büyük avize

const S: = 14.0          # dış ölçü (kare)
const H: = 8.0           # duvar yüksekliği (kubbe eteği)
const T: = 0.5           # duvar kalınlığı
const DOOR_W: = 2.4
const DOOR_H: = 3.4
const SLOT_W: = 0.95     # bir kişilik yer genişliği (seccade)
const ROW_D: = 1.45      # saf aralığı (seccade boyu)

static func _m(c: Color, r: float = 0.7, metal: float = 0.0) -> Material:
	return Tex.color_mat(c, r, metal)

static func _em(c: Color, e: float) -> Material:
	return Tex.emissive_mat(c, e)

## Kubbe altı yüzeyler: gölge almaz (çizgili gölge hatası olmasın)
static func _ns(c: Color, r: float = 0.8, metal: float = 0.0, cull: int = BaseMaterial3D.CULL_BACK) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = r
	m.metallic = metal
	m.disable_receive_shadows = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = cull
	return m

static func _rbox(w: WorldBuilder, size: Vector3, pos: Vector3, basis: Basis, mat: Material) -> void:
	w._batch(w._box_mesh(size), Transform3D(basis, pos), mat)

static func _col(w: WorldBuilder, size: Vector3, pos: Vector3) -> void:
	var cs: = CollisionShape3D.new()
	var sh: = BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = pos
	w._static_body.add_child(cs)

## Yüzü n yönüne bakan dönüş (yerel +Z → n)
static func _face(n: Vector3) -> Basis:
	return Basis(Vector3.UP, atan2(n.x, n.z))

# ---------------------------------------------------------------- ağ (mesh) yardımcıları
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ua: Vector2, ub: Vector2, uc: Vector2) -> void:
	var n: = (c - a).cross(b - a)
	if n.length_squared() < 1e-12:
		return
	n = n.normalized()
	for v in [[a, ua], [b, ub], [c, uc]]:
		st.set_normal(n)
		st.set_uv(v[1])
		st.add_vertex(v[0])

static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, ud: Vector2) -> void:
	# a→b→c→d saat yönünde (önden bakınca)
	_tri(st, a, b, c, ua, ub, uc)
	_tri(st, a, c, d, ua, uc, ud)

## XY düzleminde, +Z'ye bakan dikdörtgen; doku ru × rv kez tekrarlanır (v=0 üst kenar)
static func _uvquad(wd: float, ht: float, ru: float = 1.0, rv: float = 1.0) -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw: = wd * 0.5
	var hh: = ht * 0.5
	_quad(st, Vector3(-hw, -hh, 0), Vector3(-hw, hh, 0), Vector3(hw, hh, 0), Vector3(hw, -hh, 0),
		Vector2(0, rv), Vector2(0, 0), Vector2(ru, 0), Vector2(ru, rv))
	return st.commit()

## Sivri kemer dış hattı: sol alt → sol üzengi → tepe → sağ üzengi → sağ alt (y=0 taban)
static func _arch_pts(wd: float, ht: float, rise: float, n: int = 10) -> PackedVector2Array:
	var hw: = wd * 0.5
	var ys: = ht - rise
	var a: = (rise * rise - hw * hw) / (2.0 * hw)
	var R: = hw + a
	var a_end: = atan2(rise, -a)
	var left: = PackedVector2Array()
	for i in n + 1:
		var ang: = lerpf(PI, a_end, float(i) / n)
		left.append(Vector2(a + R * cos(ang), ys + R * sin(ang)))
	var pts: = PackedVector2Array()
	pts.append(Vector2(-hw, 0))
	pts.append_array(left)
	for i in range(n - 1, -1, -1):
		pts.append(Vector2(-left[i].x, left[i].y))
	pts.append(Vector2(hw, 0))
	return pts

## Dolu sivri kemer (vitray, niş arkası)
static func _arch_fill(wd: float, ht: float, rise: float, ru: float = 1.0, rv: float = 1.0) -> ArrayMesh:
	var pts: = _arch_pts(wd, ht, rise)
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ctr: = Vector2(0, ht * 0.45)
	var uvf: = func(p: Vector2) -> Vector2: return Vector2((p.x / wd + 0.5) * ru, (1.0 - p.y / ht) * rv)
	for i in pts.size():
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[(i + 1) % pts.size()]
		_tri(st, Vector3(ctr.x, ctr.y, 0), Vector3(p0.x, p0.y, 0), Vector3(p1.x, p1.y, 0), uvf.call(ctr), uvf.call(p0), uvf.call(p1))
	return st.commit()

## Kemer çerçevesi (iç hat ile dış hat arası şerit, ayaklar dahil)
static func _arch_ring(wd: float, ht: float, rise: float, t: float) -> ArrayMesh:
	var inn: = _arch_pts(wd, ht, rise)
	var out: = _arch_pts(wd + 2.0 * t, ht + t, rise + t)
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in inn.size() - 1:
		var a: = Vector3(inn[i].x, inn[i].y, 0)
		var b: = Vector3(out[i].x, out[i].y, 0)
		var c: = Vector3(out[i + 1].x, out[i + 1].y, 0)
		var d: = Vector3(inn[i + 1].x, inn[i + 1].y, 0)
		_quad(st, a, b, c, d, Vector2.ZERO, Vector2(0, 1), Vector2(1, 1), Vector2(1, 0))
	return st.commit()

## Kemer içi (karın) yüzeyi: z=0'dan z=−depth'e, açıklığın içine bakar
static func _arch_soffit(wd: float, ht: float, rise: float, depth: float) -> ArrayMesh:
	var pts: = _arch_pts(wd, ht, rise)
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in pts.size() - 1:
		if i == 0 and false:
			continue
		var p0: = pts[i]
		var p1: = pts[i + 1]
		_quad(st, Vector3(p0.x, p0.y, 0), Vector3(p1.x, p1.y, 0), Vector3(p1.x, p1.y, -depth), Vector3(p0.x, p0.y, -depth),
			Vector2.ZERO, Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))
	return st.commit()

## Kemer üstü köşelikler: kemer eğrisi ile üst kenar (top) arası
static func _spandrel(wd: float, ht: float, rise: float, top: float) -> ArrayMesh:
	var pts: = _arch_pts(wd, ht, rise)
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1, pts.size() - 2):
		var p0: = pts[i]
		var p1: = pts[i + 1]
		_quad(st, Vector3(p0.x, p0.y, 0), Vector3(p0.x, top, 0), Vector3(p1.x, top, 0), Vector3(p1.x, p1.y, 0),
			Vector2.ZERO, Vector2(0, 1), Vector2(1, 1), Vector2(1, 0))
	return st.commit()

## Dışbükey çokgen (3B noktalar, saat yönünde), doku dünya ölçüsünde (uv_m metrede bir)
static func _poly(pts: Array, uvs: Array) -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1, pts.size() - 1):
		_tri(st, pts[0], pts[i], pts[i + 1], uvs[0], uvs[i], uvs[i + 1])
	return st.commit()

## Tabansız yarım küre kabuğu, UV'li (u: çevre, v: tepe 0 → etek 1)
static func _shell(r: float, seg: int = 48, rings: int = 16) -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings:
		var a0: = PI * 0.5 * float(i) / rings
		var a1: = PI * 0.5 * float(i + 1) / rings
		for j in seg:
			var b0: = TAU * float(j) / seg
			var b1: = TAU * float(j + 1) / seg
			var p00: = Vector3(cos(a0) * sin(b0), sin(a0), cos(a0) * cos(b0))
			var p01: = Vector3(cos(a0) * sin(b1), sin(a0), cos(a0) * cos(b1))
			var p10: = Vector3(cos(a1) * sin(b0), sin(a1), cos(a1) * cos(b0))
			var p11: = Vector3(cos(a1) * sin(b1), sin(a1), cos(a1) * cos(b1))
			var u0: = float(j) / seg
			var u1: = float(j + 1) / seg
			var v0: = 1.0 - float(i) / rings
			var v1: = 1.0 - float(i + 1) / rings
			for q in [[p00, Vector2(u0, v0)], [p10, Vector2(u0, v1)], [p11, Vector2(u1, v1)], [p00, Vector2(u0, v0)], [p11, Vector2(u1, v1)], [p01, Vector2(u1, v0)]]:
				st.set_normal(q[0])
				st.set_uv(q[1])
				st.add_vertex(q[0] * r)
	return st.commit()

static func _mi(w: WorldBuilder, mesh: Mesh, xf: Transform3D, mat: Material) -> void:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = xf
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.geo_root.add_child(mi)

static func _star(w: WorldBuilder, center: Vector3, r: float, mat: Material, face: Vector3) -> void:
	var yaw: = atan2(face.x, face.z)
	for k in 2:
		var b: = Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, PI * 0.25 * k)
		_rbox(w, Vector3(r * 1.41, r * 1.41, 0.02), center, b, mat)

## Duvarda sivri kemerli vitray pencere (iç yüz): cam + mermer çerçeve + denizlik
static func _window(w: WorldBuilder, base: Vector3, n: Vector3, wd: float, ht: float, glass: Material, marble: Material, gold: Material, sill: bool) -> void:
	var b: = _face(n)
	w._batch(_arch_fill(wd, ht, wd * 0.5, 1.0, ht / (wd * 2.0)), Transform3D(b, base + n * 0.005), glass)
	w._batch(_arch_ring(wd, ht, wd * 0.5, 0.12), Transform3D(b, base + n * 0.03), marble)
	w._batch(_arch_ring(wd + 0.24, ht + 0.12, wd * 0.5 + 0.12, 0.04), Transform3D(b, base + n * 0.035), gold)
	w._batch(_arch_soffit(wd, ht, wd * 0.5, 0.025), Transform3D(b, base + n * 0.03), marble)
	if sill:
		_rbox(w, Vector3(wd + 0.4, 0.08, 0.2), base + n * 0.1 + Vector3(0, -0.04, 0), b, marble)

static func build(w: WorldBuilder, mx: float, cz: float, stone: Material, dome_mat: Material, gold: Material) -> void:
	var c: = Vector3(mx, 0, cz - 3.0)       # yapı merkezi (zeminde)
	var x0: = c.x - S * 0.5
	var x1: = c.x + S * 0.5
	var zn: = c.z - S * 0.5                  # kıble duvarı (kuzey)
	var zs: = c.z + S * 0.5                  # giriş duvarı (güney)
	var ix0: = x0 + T
	var ix1: = x1 - T
	var izn: = zn + T
	var izs: = zs - T
	var iw: = ix1 - ix0
	var cream: = _m(Color(0.95, 0.92, 0.84), 0.85)
	var cream_ns: = _ns(Color(0.8, 0.76, 0.66), 0.85)
	var wood: = _m(Color(0.4, 0.24, 0.12), 0.55)
	var wood_d: = _m(Color(0.24, 0.14, 0.07), 0.55)
	var marble: = _m(Color(0.93, 0.92, 0.89), 0.25)
	var marble_g: = _m(Color(0.8, 0.79, 0.76), 0.3)
	var navy: = _m(Color(0.09, 0.16, 0.4), 0.5)
	var green: = _m(Color(0.07, 0.3, 0.18), 0.6)
	var red: = _m(Color(0.55, 0.06, 0.07), 0.95)
	var lead: = _m(Color(0.42, 0.48, 0.52), 0.45, 0.35)
	var kafes: = CamiTex.mat("kafes", 0.65).duplicate() as StandardMaterial3D
	kafes.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cini: = CamiTex.mat("cini", 0.3)
	var bordur: = CamiTex.mat("bordur", 0.35)
	var kusak: = CamiTex.mat("kusak", 0.4)
	var glass: = CamiTex.flat_mat("vitray", 1.15)
	var glass_hi: = CamiTex.flat_mat("vitray", 1.35)

	# ---------------------------------------------------------------- kabuk (dış taş + iç sıva)
	var dl: = c.x - DOOR_W * 0.5
	var dr: = c.x + DOOR_W * 0.5
	w.box(Vector3(S, H, T), Vector3(c.x, H * 0.5, zn + T * 0.5), stone)
	w.box(Vector3(T, H, S), Vector3(x0 + T * 0.5, H * 0.5, c.z), stone)
	w.box(Vector3(T, H, S), Vector3(x1 - T * 0.5, H * 0.5, c.z), stone)
	w.box(Vector3(dl - x0, H, T), Vector3((x0 + dl) * 0.5, H * 0.5, zs - T * 0.5), stone)
	w.box(Vector3(x1 - dr, H, T), Vector3((dr + x1) * 0.5, H * 0.5, zs - T * 0.5), stone)
	w.box(Vector3(DOOR_W, H - DOOR_H, T), Vector3(c.x, DOOR_H + (H - DOOR_H) * 0.5, zs - T * 0.5), stone)
	w.box(Vector3(iw, H, 0.02), Vector3(c.x, H * 0.5, izn + 0.01), cream, false)
	w.box(Vector3(0.02, H, izs - izn), Vector3(ix0 + 0.01, H * 0.5, c.z), cream, false)
	w.box(Vector3(0.02, H, izs - izn), Vector3(ix1 - 0.01, H * 0.5, c.z), cream, false)
	for seg in [[ix0, dl], [dr, ix1]]:
		w.box(Vector3(seg[1] - seg[0], H, 0.02), Vector3((seg[0] + seg[1]) * 0.5, H * 0.5, izs - 0.01), cream, false)
	w.box(Vector3(DOOR_W, H - DOOR_H, 0.02), Vector3(c.x, DOOR_H + (H - DOOR_H) * 0.5, izs - 0.01), cream, false)
	# giriş: kemerli mermer çerçeve, eşik
	var nS: = Vector3(0, 0, -1)
	w._batch(_arch_ring(DOOR_W, DOOR_H, DOOR_W * 0.25, 0.22), Transform3D(_face(nS), Vector3(c.x, 0.0, izs - 0.05)), marble)
	w._batch(_arch_ring(DOOR_W + 0.44, DOOR_H + 0.22, DOOR_W * 0.25 + 0.22, 0.05), Transform3D(_face(nS), Vector3(c.x, 0.0, izs - 0.065)), gold)
	w._batch(_spandrel(DOOR_W, DOOR_H, DOOR_W * 0.25, DOOR_H + 0.02), Transform3D(_face(nS), Vector3(c.x, 0.0, izs - 0.045)), marble)
	w.box(Vector3(DOOR_W, 0.09, T + 0.36), Vector3(c.x, 0.045, zs - T * 0.5 + 0.02), marble, false)

	# ---------------------------------------------------------------- çatı halkası, pandantifler, kubbe
	var dome_r: = (S - 0.4) * 0.5   # 6.8
	var roof_y: = H + 0.15
	var ring_w: = (S - dome_r * 2.0) * 0.5 + 0.05
	w.box(Vector3(S + 0.3, 0.3, ring_w), Vector3(c.x, roof_y, zn + ring_w * 0.5 - 0.15), stone)
	w.box(Vector3(S + 0.3, 0.3, ring_w), Vector3(c.x, roof_y, zs - ring_w * 0.5 + 0.15), stone)
	w.box(Vector3(ring_w, 0.3, S + 0.3), Vector3(x0 + ring_w * 0.5 - 0.15, roof_y, c.z), stone)
	w.box(Vector3(ring_w, 0.3, S + 0.3), Vector3(x1 - ring_w * 0.5 + 0.15, roof_y, c.z), stone)
	var pend: = _ns(Color(0.13, 0.25, 0.5), 0.6)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var dir: = Vector3(sx, 0, sz).normalized()
			var pc: = c + dir * (dome_r + 1.25) + Vector3(0, roof_y, 0)
			_rbox(w, Vector3(5.6, 0.3, 2.6), pc, Basis(Vector3.UP, atan2(dir.x, dir.z)), stone)
			_rbox(w, Vector3(5.6, 0.04, 2.6), pc - Vector3(0, 0.17, 0), Basis(Vector3.UP, atan2(dir.x, dir.z)), cream_ns)
			# pandantif göbeği: mavi madalyon ve altın yıldız (içeriden görünen)
			var pm: = c + dir * (dome_r + 0.9) + Vector3(0, roof_y - 0.2, 0)
			var disc: = CylinderMesh.new()
			disc.top_radius = 0.55
			disc.bottom_radius = 0.55
			disc.height = 0.02
			disc.radial_segments = 20
			_mi(w, disc, Transform3D(Basis.IDENTITY, pm), pend)
			for k in 2:
				_mi(w, w._box_mesh(Vector3(0.55, 0.02, 0.55)), Transform3D(Basis(Vector3.UP, PI * 0.25 * k), pm - Vector3(0, 0.015, 0)), _ns(Color(0.85, 0.66, 0.28), 0.4))
	var dm: = _shell(dome_r)
	w._batch(dm, Transform3D(Basis.IDENTITY, Vector3(c.x, roof_y, c.z)), dome_mat)
	var drum: = CylinderMesh.new()
	drum.top_radius = dome_r + 0.12
	drum.bottom_radius = dome_r + 0.12
	drum.height = 0.5
	drum.cap_top = false
	drum.cap_bottom = false
	drum.radial_segments = 32
	w._batch(drum, Transform3D(Basis.IDENTITY, Vector3(c.x, roof_y + 0.25, c.z)), stone)
	# iç kubbe: kalem işi desen (doku kubbe kabuğunun UV'sine oturur)
	var ir: = dome_r - 0.2
	_mi(w, _shell(ir), Transform3D(Basis.IDENTITY, Vector3(c.x, roof_y - 0.05, c.z)), CamiTex.flat_mat("kubbe", 0.92, true))
	# kubbe eteği pencereleri (16 adet vitray)
	var dwin: = CamiTex.flat_mat("vitray", 1.4, true)
	for k in 16:
		var a: = TAU * (k + 0.5) / 16.0
		var hh: = 0.55
		var rr: = sqrt(ir * ir - hh * hh) - 0.04
		var p: = Vector3(c.x + sin(a) * rr, roof_y - 0.05 + hh - 0.4, c.z + cos(a) * rr)
		var inward: = Vector3(-sin(a), 0, -cos(a))
		_mi(w, _arch_fill(0.42, 0.85, 0.21), Transform3D(_face(inward) * Basis(Vector3.RIGHT, -asin(hh / ir)), p), dwin)
	w.cylinder(0.25, 1.4, Vector3(c.x, roof_y + dome_r + 0.6, c.z), gold)
	w.sphere(0.32, Vector3(c.x, roof_y + dome_r + 0.25, c.z), gold)

	# ---------------------------------------------------------------- zemin ve halı
	w.box(Vector3(iw, 0.065, izs - izn), Vector3(c.x, 0.0325, c.z), CamiTex.world_mat("mermer", Vector3(1.28, 1.28, 1.28), 0.3), false)
	var n_cols: = 13
	var car_w: = n_cols * SLOT_W
	var car_z0: = izn + 0.75                 # imamın seccadesi bu sıradan başlar
	var n_rows: = 7                          # imam sırası + 6 saf
	var car_d: = n_rows * ROW_D
	var flat: = Basis(Vector3.RIGHT, -PI * 0.5)   # yerel +Y (doku üst kenarı) → −Z (kıble)
	w._batch(_uvquad(car_w, car_d, n_cols, n_rows), Transform3D(flat, Vector3(c.x, 0.074, car_z0 + car_d * 0.5)), CamiTex.mat("seccade", 0.95))
	# imamın seccadesi (yeşil)
	w._batch(_uvquad(SLOT_W, ROW_D, 1, 1), Transform3D(flat, Vector3(c.x, 0.078, car_z0 + ROW_D * 0.5)), CamiTex.mat("seccade_imam", 0.95))
	# halı kenar şeridi (lacivert, altın hatlı)
	for e in [[Vector3(c.x, 0.076, car_z0 - 0.06), Vector3(car_w + 0.24, 0.005, 0.12)], [Vector3(c.x, 0.076, car_z0 + car_d + 0.06), Vector3(car_w + 0.24, 0.005, 0.12)],
			[Vector3(c.x - car_w * 0.5 - 0.06, 0.076, car_z0 + car_d * 0.5), Vector3(0.12, 0.005, car_d)], [Vector3(c.x + car_w * 0.5 + 0.06, 0.076, car_z0 + car_d * 0.5), Vector3(0.12, 0.005, car_d)]]:
		w.box(e[1], e[0], navy, false)
	# halının bittiği yerde ahşap eşik (ayakkabı sınırı)
	w.box(Vector3(car_w + 0.3, 0.05, 0.1), Vector3(c.x, 0.085, car_z0 + car_d + 0.17), wood_d, false)

	# ---------------------------------------------------------------- çini kuşağı, bordür, süpürgelik
	var dado_h: = 2.0
	var walls: = [
		[Vector3(c.x, 0, izn + 0.025), Vector3(0, 0, 1), iw],
		[Vector3(ix0 + 0.025, 0, c.z), Vector3(1, 0, 0), izs - izn],
		[Vector3(ix1 - 0.025, 0, c.z), Vector3(-1, 0, 0), izs - izn],
		[Vector3((ix0 + dl - 0.25) * 0.5, 0, izs - 0.025), Vector3(0, 0, -1), dl - 0.25 - ix0],
		[Vector3((dr + 0.25 + ix1) * 0.5, 0, izs - 0.025), Vector3(0, 0, -1), ix1 - dr - 0.25],
	]
	for wl in walls:
		var fc: Vector3 = wl[0]
		var nn: Vector3 = wl[1]
		var ln: float = wl[2]
		var fb: = _face(nn)
		w._batch(_uvquad(ln, dado_h, ln / 0.5, dado_h / 0.5), Transform3D(fb, fc + Vector3(0, dado_h * 0.5, 0)), cini)
		w._batch(_uvquad(ln, 0.2, ln / 0.8, 1.0), Transform3D(fb, fc + nn * 0.008 + Vector3(0, dado_h + 0.1, 0)), bordur)
		_rbox(w, Vector3(ln, 0.035, 0.05), fc + nn * 0.02 + Vector3(0, dado_h + 0.22, 0), fb, gold)
		_rbox(w, Vector3(ln, 0.14, 0.05), fc + nn * 0.02 + Vector3(0, 0.13, 0), fb, marble_g)
	# kubbe eteğinde mavi-altın kuşak (dört duvar)
	for wl in [[Vector3(c.x, 0, izn + 0.03), Vector3(0, 0, 1), iw], [Vector3(ix0 + 0.03, 0, c.z), Vector3(1, 0, 0), izs - izn],
			[Vector3(ix1 - 0.03, 0, c.z), Vector3(-1, 0, 0), izs - izn], [Vector3(c.x, 0, izs - 0.03), Vector3(0, 0, -1), iw]]:
		var fc2: Vector3 = wl[0]
		var nn2: Vector3 = wl[1]
		var ln2: float = wl[2]
		w._batch(_uvquad(ln2, 0.5, ln2 / 2.67, 1.0), Transform3D(_face(nn2), fc2 + Vector3(0, H - 0.55, 0)), kusak)
		_rbox(w, Vector3(ln2, 0.1, 0.12), fc2 + nn2 * 0.05 + Vector3(0, H - 0.25, 0), _face(nn2), marble)

	# ---------------------------------------------------------------- pencereler (dış yüzdeki pencerelerle aynı hizada)
	for side in [-1.0, 1.0]:
		var wx: float = (ix0 + 0.02) if side < 0 else (ix1 - 0.02)
		var nn3: = Vector3(-side, 0, 0)
		for k in 3:
			var wz: = izn + 2.6 + k * 3.6
			_window(w, Vector3(wx, 2.45, wz), nn3, 1.0, 2.45, glass, marble, gold, true)
			_window(w, Vector3(wx, 5.1, wz), nn3, 1.0, 2.15, glass_hi, marble, gold, false)
	for sx in [-1.0, 1.0]:
		var wxp: float = c.x + sx * 3.8
		_window(w, Vector3(wxp, 2.45, izn + 0.02), Vector3(0, 0, 1), 1.0, 2.45, glass, marble, gold, true)
		_window(w, Vector3(wxp, 5.1, izn + 0.02), Vector3(0, 0, 1), 1.0, 2.15, glass_hi, marble, gold, false)
	# mihrabın üstünde yuvarlak vitray
	var rose: = CylinderMesh.new()
	rose.top_radius = 0.6
	rose.bottom_radius = 0.6
	rose.height = 0.02
	rose.radial_segments = 24
	var rb: = Basis(Vector3.RIGHT, PI * 0.5)
	w._batch(rose, Transform3D(rb, Vector3(c.x, 6.55, izn + 0.03)), glass_hi)
	var rose2: = CylinderMesh.new()
	rose2.top_radius = 0.72
	rose2.bottom_radius = 0.72
	rose2.height = 0.02
	rose2.radial_segments = 24
	w._batch(rose2, Transform3D(rb, Vector3(c.x, 6.55, izn + 0.02)), gold)

	# ---------------------------------------------------------------- mihrap
	var nK: = Vector3(0, 0, 1)
	var kb: = _face(nK)
	var FW: = 3.0
	var FH: = 5.4
	var mdep: = 0.6                     # duvardan taşma
	var zf: = izn + mdep
	var ow: = 1.5                       # niş açıklığı
	var oh: = 3.7
	var orise: = 0.8
	var ys: = oh - orise
	# ayaklar (pilastr) ve taç
	for sx in [-1.0, 1.0]:
		var pw: = (FW - ow) * 0.5
		w.box(Vector3(pw, FH, mdep), Vector3(c.x + sx * (ow * 0.5 + pw * 0.5), FH * 0.5, izn + mdep * 0.5), marble)
		# ayak yüzünde ince altın çerçeve ve çini pano
		w._batch(_uvquad(pw - 0.24, 2.6, (pw - 0.24) / 0.5, 2.6 / 0.5), Transform3D(kb, Vector3(c.x + sx * (ow * 0.5 + pw * 0.5), 1.75, zf + 0.004)), cini)
		_rbox(w, Vector3(pw - 0.16, 0.05, 0.02), Vector3(c.x + sx * (ow * 0.5 + pw * 0.5), 3.08, zf + 0.008), kb, gold)
		_rbox(w, Vector3(pw - 0.16, 0.05, 0.02), Vector3(c.x + sx * (ow * 0.5 + pw * 0.5), 0.42, zf + 0.008), kb, gold)
		_star(w, Vector3(c.x + sx * (ow * 0.5 + pw * 0.5), 4.3, zf + 0.01), 0.2, gold, nK)
	w._batch(_spandrel(ow, oh, orise, FH), Transform3D(kb, Vector3(c.x, 0, zf)), marble)
	_col(w, Vector3(ow, FH - oh, mdep), Vector3(c.x, oh + (FH - oh) * 0.5, izn + mdep * 0.5))
	w.box(Vector3(ow, FH - oh, mdep - 0.02), Vector3(c.x, oh + (FH - oh) * 0.5, izn + mdep * 0.5 - 0.01), marble, false)
	# taç silmesi ve tepelik (altın palmetler)
	w.box(Vector3(FW + 0.3, 0.22, mdep + 0.12), Vector3(c.x, FH + 0.11, izn + (mdep + 0.12) * 0.5), marble_g, false)
	for k in 7:
		var px: = c.x - 1.35 + k * 0.45
		w._batch(_arch_fill(0.3, 0.42, 0.2), Transform3D(kb, Vector3(px, FH + 0.22, izn + mdep * 0.6)), gold)
	# kemer üstü kuşak pano (geometrik desen) ve köşelik yıldızları
	w._batch(_uvquad(FW - 0.3, 0.55, (FW - 0.3) / 2.9, 1.0), Transform3D(kb, Vector3(c.x, 4.95, zf + 0.006)), kusak)
	for sx in [-1.0, 1.0]:
		_star(w, Vector3(c.x + sx * 0.95, 4.15, zf + 0.008), 0.18, navy, nK)
		_star(w, Vector3(c.x + sx * 0.95, 4.15, zf + 0.012), 0.1, gold, nK)
	# dış çerçeve: altın ince dikdörtgen
	for sx in [-1.0, 1.0]:
		_rbox(w, Vector3(0.05, FH - 0.2, 0.02), Vector3(c.x + sx * (FW * 0.5 - 0.08), FH * 0.5, zf + 0.01), kb, gold)
	_rbox(w, Vector3(FW - 0.1, 0.05, 0.02), Vector3(c.x, FH - 0.12, zf + 0.01), kb, gold)
	# niş: arka yüz desenli, kemer karnı mermer, ağızda altın ve lacivert kemer çerçeveleri
	var nback: = izn + 0.03
	w._batch(_arch_fill(ow, oh, orise, ow / 1.5, oh / 1.5), Transform3D(kb, Vector3(c.x, 0.0, nback)), CamiTex.mat("mihrap_ic", 0.5))   # v0.58.3: desen iri — ince desen dalgalanıyordu (moire)
	w._batch(_arch_soffit(ow, oh, orise, zf - nback), Transform3D(kb, Vector3(c.x, 0.0, zf)), marble_g)
	w._batch(_arch_ring(ow, oh, orise, 0.1), Transform3D(kb, Vector3(c.x, 0.0, zf + 0.005)), gold)
	w._batch(_arch_ring(ow + 0.2, oh + 0.1, orise + 0.1, 0.12), Transform3D(kb, Vector3(c.x, 0.0, zf + 0.004)), navy)
	w._batch(_arch_ring(ow + 0.44, oh + 0.22, orise + 0.22, 0.04), Transform3D(kb, Vector3(c.x, 0.0, zf + 0.006)), gold)
	# mukarnas başlık: nişin üst kısmında öne doğru basamaklanan küçük kemercikler
	var mq_gold: = _m(Color(0.85, 0.7, 0.35), 0.35, 0.4)
	var mq_cream: = _m(Color(0.93, 0.88, 0.76), 0.4)
	for tier in 4:
		var ty: = ys - 0.55 + tier * 0.32
		var tz: = nback + 0.05 + tier * 0.1
		# o yükseklikte niş genişliği
		var half: = ow * 0.5 - 0.04
		if ty > ys:
			var dy: = ty - ys
			var a: = (orise * orise - (ow * 0.5) * (ow * 0.5)) / ow
			var R: = ow * 0.5 + a
			half = maxf(0.0, sqrt(maxf(0.0, R * R - dy * dy)) - a) - 0.06
		var cnt: = maxi(1, int(half * 2.0 / 0.26))
		for k in cnt:
			var px: = c.x - half + (k + 0.5) * (half * 2.0 / cnt)
			w._batch(_arch_fill(0.22, 0.3, 0.12), Transform3D(kb, Vector3(px, ty, tz + 0.002)), mq_gold if (k + tier) % 2 == 0 else mq_cream)
			_rbox(w, Vector3(0.24, 0.035, 0.1 + tier * 0.02), Vector3(px, ty - 0.02, tz - 0.03), kb, marble_g)
	# niş altında mermer kaide
	w.box(Vector3(ow, 0.3, zf - nback), Vector3(c.x, 0.15, (zf + nback) * 0.5), marble_g, false)
	# şamdanlar
	for sx in [-1.0, 1.0]:
		var sp: = Vector3(c.x + sx * 1.15, 0.075, zf + 0.45)
		w.cylinder(0.2, 0.08, sp + Vector3(0, 0.04, 0), gold)
		w.cylinder(0.05, 0.3, sp + Vector3(0, 0.2, 0), gold, false, 0.03)
		w.sphere(0.07, sp + Vector3(0, 0.38, 0), gold)
		w.cylinder(0.03, 1.0, sp + Vector3(0, 0.9, 0), gold)
		w.sphere(0.06, sp + Vector3(0, 0.95, 0), gold)
		w.cylinder(0.11, 0.05, sp + Vector3(0, 1.42, 0), gold, false, 0.13)
		w.cylinder(0.055, 0.4, sp + Vector3(0, 1.65, 0), _m(Color(0.97, 0.95, 0.88), 0.5))
		w.sphere(0.035, sp + Vector3(0, 1.9, 0), _em(Color(1.0, 0.78, 0.35), 3.0))
		_col(w, Vector3(0.3, 1.9, 0.3), sp + Vector3(0, 0.95, 0))

	# ---------------------------------------------------------------- minber (mihrabın sağında, ahşap, kafes yan panolu)
	var mbx: = c.x + 2.45
	var mb_w: = 0.9
	var z_top0: = izn + 0.6        # köşk platformunun arka kenarı
	var z_top1: = izn + 1.6        # köşk platformunun ön kenarı (merdiven buradan başlar)
	var z_ent: = izn + 4.4         # merdiven girişi
	var plat_y: = 2.6
	var steps: = 10
	var rn: = (z_ent - z_top1) / steps
	for i in steps:
		var sz: = z_ent - (i + 0.5) * rn
		var sy: = 0.06 + (i + 1) * (plat_y - 0.06) / (steps + 1)
		w.box(Vector3(mb_w - 0.1, sy, rn + 0.01), Vector3(mbx, sy * 0.5, sz), wood)
		w.box(Vector3(mb_w - 0.22, 0.012, rn - 0.02), Vector3(mbx, sy + 0.006, sz), green, false)
		w.box(Vector3(mb_w - 0.1, 0.04, 0.03), Vector3(mbx, sy - 0.02, sz + rn * 0.5), gold, false)   # basamak burnu
	w.box(Vector3(mb_w - 0.1, plat_y, z_top1 - z_top0), Vector3(mbx, plat_y * 0.5, (z_top0 + z_top1) * 0.5), wood)
	w.box(Vector3(mb_w - 0.22, 0.012, z_top1 - z_top0 - 0.05), Vector3(mbx, plat_y + 0.006, (z_top0 + z_top1) * 0.5), green, false)
	# yan panolar: kafes dolgulu üçgen-yamuk, koyu ahşap çerçeve, eğik korkuluk
	var rail_lo: = 1.15
	var rail_hi: = plat_y + 0.95
	for sx in [-1.0, 1.0]:
		var xx: float = mbx + sx * mb_w * 0.5
		var pts: = [Vector3(xx, 0.06, z_ent + 0.15), Vector3(xx, rail_lo, z_ent + 0.15), Vector3(xx, rail_hi, z_top1), Vector3(xx, rail_hi, z_top0), Vector3(xx, 0.06, z_top0)]
		if sx < 0:
			pts.reverse()
		var uvs: Array = []
		for p in pts:
			uvs.append(Vector2((p as Vector3).z / 0.8, -(p as Vector3).y / 0.8))
		w._batch(_poly(pts, uvs), Transform3D(Basis.IDENTITY, Vector3(sx * 0.003, 0, 0)), kafes)
		# çerçeve
		var a1: = Vector3(xx + sx * 0.01, rail_lo, z_ent + 0.15)
		var b1: = Vector3(xx + sx * 0.01, rail_hi, z_top1)
		var ang: = atan2(b1.y - a1.y, a1.z - b1.z)
		_rbox(w, Vector3(0.09, 0.12, a1.distance_to(b1) + 0.06), (a1 + b1) * 0.5, Basis(Vector3.RIGHT, ang), wood_d)
		_rbox(w, Vector3(0.1, 0.05, a1.distance_to(b1) + 0.06), (a1 + b1) * 0.5 + Vector3(0, 0.08, 0), Basis(Vector3.RIGHT, ang), gold)
		w.box(Vector3(0.09, 0.12, z_top1 - z_top0 + 0.05), Vector3(xx + sx * 0.01, rail_hi, (z_top0 + z_top1) * 0.5), wood_d, false)
		w.box(Vector3(0.09, 0.14, z_ent - z_top0 + 0.2), Vector3(xx + sx * 0.01, 0.13, (z_ent + 0.15 + z_top0) * 0.5), wood_d, false)
		w.box(Vector3(0.09, rail_hi, 0.12), Vector3(xx + sx * 0.01, rail_hi * 0.5, z_top0), wood_d, false)
	# giriş kapısı: iki direk, kemerli açıklık, kafesli taç ve altın tepelikler
	var ge: = z_ent + 0.15
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.12, 2.75, 0.14), Vector3(mbx + sx * mb_w * 0.5, 1.375, ge), wood_d)
		w.sphere(0.07, Vector3(mbx + sx * mb_w * 0.5, 3.6, ge), gold)
	w.box(Vector3(mb_w + 0.12, 0.14, 0.16), Vector3(mbx, 2.45, ge), wood_d, false)
	w._batch(_arch_ring(mb_w - 0.12, 2.38, 0.35, 0.05), Transform3D(Basis(Vector3.UP, 0.0), Vector3(mbx, 0.06, ge + 0.075)), gold)
	w._batch(_arch_fill(mb_w + 0.1, 1.1, 0.6, 2.0, 2.4), Transform3D(Basis.IDENTITY, Vector3(mbx, 2.52, ge)), kafes)
	w._batch(_arch_ring(mb_w + 0.1, 1.1, 0.6, 0.05), Transform3D(Basis.IDENTITY, Vector3(mbx, 2.52, ge + 0.01)), gold)
	w.cylinder(0.025, 0.3, Vector3(mbx, 3.77, ge), gold)
	# tepedeki köşk: dört ince sütun, kemerler, külah ve alem
	var kz0: = z_top0 + 0.12
	var kz1: = z_top1 - 0.12
	var kh: = 1.85
	for dx in [-0.36, 0.36]:
		for zz in [kz0, kz1]:
			w.cylinder(0.045, kh, Vector3(mbx + dx, plat_y + kh * 0.5, zz), gold)
	for face in [[Vector3(mbx, plat_y + kh - 0.55, kz1), Vector3(0, 0, 1), 0.72], [Vector3(mbx, plat_y + kh - 0.55, kz0), Vector3(0, 0, -1), 0.72],
			[Vector3(mbx + 0.36, plat_y + kh - 0.55, (kz0 + kz1) * 0.5), Vector3(1, 0, 0), kz1 - kz0], [Vector3(mbx - 0.36, plat_y + kh - 0.55, (kz0 + kz1) * 0.5), Vector3(-1, 0, 0), kz1 - kz0]]:
		var fp: Vector3 = face[0]
		var fn: Vector3 = face[1]
		var fw: float = face[2]
		w._batch(_spandrel(fw - 0.08, 0.5, 0.3, 0.55), Transform3D(_face(fn), fp), wood_d)
		w._batch(_arch_ring(fw - 0.08, 0.5, 0.3, 0.03), Transform3D(_face(fn), fp + fn * 0.01), gold)
	w.box(Vector3(0.95, 0.1, kz1 - kz0 + 0.2), Vector3(mbx, plat_y + kh + 0.05, (kz0 + kz1) * 0.5), wood_d, false)
	var cone: = CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.6
	cone.height = 1.5
	cone.radial_segments = 8
	cone.cap_bottom = true
	w._batch(cone, Transform3D(Basis.IDENTITY, Vector3(mbx, plat_y + kh + 0.85, (kz0 + kz1) * 0.5)), lead)
	w.cylinder(0.02, 0.45, Vector3(mbx, plat_y + kh + 1.78, (kz0 + kz1) * 0.5), gold)
	w.sphere(0.06, Vector3(mbx, plat_y + kh + 1.72, (kz0 + kz1) * 0.5), gold)

	# ---------------------------------------------------------------- vaaz kürsüsü (sol ön, altıgen ahşap)
	var kp: = Vector3(ix0 + 1.35, 0.06, izn + 2.4)
	var hexm: = CylinderMesh.new()
	hexm.top_radius = 0.72
	hexm.bottom_radius = 0.66
	hexm.height = 1.15
	hexm.radial_segments = 6
	w._batch(hexm, Transform3D(Basis(Vector3.UP, PI / 6.0), kp + Vector3(0, 0.575, 0)), wood)
	_col(w, Vector3(1.3, 1.2, 1.3), kp + Vector3(0, 0.6, 0))
	for k in 6:
		var a2: = TAU * k / 6.0
		var dirk: = Vector3(sin(a2), 0, cos(a2))
		var b6: = _face(dirk)
		# gövde yüzlerinde kemerli çökertme ve yıldız
		w._batch(_arch_fill(0.5, 0.8, 0.25), Transform3D(b6, kp + dirk * 0.625 + Vector3(0, 0.15, 0)), wood_d)
		w._batch(_arch_ring(0.5, 0.8, 0.25, 0.035), Transform3D(b6, kp + dirk * 0.63 + Vector3(0, 0.15, 0)), gold)
		# üst korkuluk: kafes panolar
		w._batch(_uvquad(0.7, 0.5, 1.4, 1.0), Transform3D(b6, kp + dirk * 0.62 + Vector3(0, 1.45, 0)), kafes)
		_rbox(w, Vector3(0.74, 0.07, 0.1), kp + dirk * 0.62 + Vector3(0, 1.74, 0), b6, wood_d)
		_rbox(w, Vector3(0.74, 0.07, 0.1), kp + dirk * 0.64 + Vector3(0, 1.17, 0), b6, wood_d)
		var cdir: = Vector3(sin(a2 + PI / 6.0), 0, cos(a2 + PI / 6.0))
		w.cylinder(0.04, 0.62, kp + cdir * 0.71 + Vector3(0, 1.46, 0), wood_d)
		w.sphere(0.05, kp + cdir * 0.71 + Vector3(0, 1.8, 0), gold)
	# rahle ve kitap (cemaate doğru)
	var rp: = kp + Vector3(0, 1.78, 0.45)
	for sx in [-1.0, 1.0]:
		_rbox(w, Vector3(0.38, 0.02, 0.28), rp + Vector3(0, 0.06, sx * 0.08), Basis(Vector3.RIGHT, sx * 0.55), wood_d)
	w.box(Vector3(0.3, 0.04, 0.24), rp + Vector3(0, 0.15, 0), green, false)
	# merdiven (duvar tarafından)
	for i in 3:
		var sy2: = 0.3 * (i + 1)
		w.box(Vector3(0.36, sy2, 0.6), kp + Vector3(-0.95 + i * 0.0, sy2 * 0.5, -0.9 + i * 0.32), wood)

	# ---------------------------------------------------------------- müezzin mahfili (girişin sağı, yükseltilmiş, kafesli)
	var mz0: = izs - 2.1
	var mx0: = ix1 - 3.0
	var mfh: = 1.05
	var mcx: = (mx0 + ix1) * 0.5
	var mcz: = (mz0 + izs) * 0.5
	w.box(Vector3(ix1 - mx0, mfh, izs - mz0), Vector3(mcx, mfh * 0.5, mcz), wood)
	w.box(Vector3(ix1 - mx0 - 0.1, 0.02, izs - mz0 - 0.1), Vector3(mcx, mfh + 0.01, mcz), red, false)
	# ön yüzde kemerli panolar
	for k in 4:
		var pxk: = mx0 + 0.375 + k * 0.75
		w._batch(_arch_fill(0.5, 0.75, 0.25), Transform3D(_face(Vector3(0, 0, -1)), Vector3(pxk, 0.15, mz0 - 0.005)), wood_d)
		w._batch(_arch_ring(0.5, 0.75, 0.25, 0.03), Transform3D(_face(Vector3(0, 0, -1)), Vector3(pxk, 0.15, mz0 - 0.01)), gold)
	w.box(Vector3(ix1 - mx0 + 0.1, 0.1, 0.12), Vector3(mcx, mfh - 0.05, mz0), wood_d, false)
	# korkuluk: kafes panolar (ön ve yan), sütunlar, küpeşte
	w._batch(_uvquad(ix1 - mx0, 0.7, (ix1 - mx0) / 0.5, 1.4), Transform3D(_face(Vector3(0, 0, -1)), Vector3(mcx, mfh + 0.38, mz0 + 0.03)), kafes)
	w._batch(_uvquad(izs - mz0 - 0.9, 0.7, 2.4, 1.4), Transform3D(_face(Vector3(-1, 0, 0)), Vector3(mx0 + 0.03, mfh + 0.38, mz0 + (izs - mz0 - 0.9) * 0.5)), kafes)
	w.box(Vector3(ix1 - mx0 + 0.06, 0.08, 0.12), Vector3(mcx, mfh + 0.76, mz0 + 0.03), wood_d, false)
	w.box(Vector3(0.12, 0.08, izs - mz0 - 0.9), Vector3(mx0 + 0.03, mfh + 0.76, mz0 + (izs - mz0 - 0.9) * 0.5), wood_d, false)
	for k in 5:
		var pk: = Vector3(mx0 + k * 0.75, 0, mz0 + 0.03)
		w.cylinder(0.05, 0.8, pk + Vector3(0, mfh + 0.4, 0), wood_d)
		w.sphere(0.06, pk + Vector3(0, mfh + 0.86, 0), gold)
	_col(w, Vector3(ix1 - mx0, 0.8, 0.1), Vector3(mcx, mfh + 0.4, mz0 + 0.03))
	# merdiven (güney duvarı boyunca, batıya iner)
	for i in 4:
		var sy3: = mfh * (i + 1) / 5.0
		w.box(Vector3(0.28, sy3, 0.85), Vector3(mx0 - 0.14 - (3 - i) * 0.28, sy3 * 0.5, izs - 0.45), wood)

	# ---------------------------------------------------------------- ayakkabılıklar (kapının solu)
	for k in 2:
		var ax: float = c.x - 2.6 - k * 2.2
		w.box(Vector3(2.0, 1.25, 0.4), Vector3(ax, 0.625, izs - 0.22), wood)
		for lv in 3:
			w.box(Vector3(1.9, 0.03, 0.36), Vector3(ax, 0.3 + lv * 0.4, izs - 0.24), wood_d, false)
		for q in 6:
			w.box(Vector3(0.24, 0.1, 0.28), Vector3(ax - 0.8 + q * 0.32, 0.36 + (q % 3) * 0.4, izs - 0.3), _m([Color(0.1, 0.1, 0.1), Color(0.45, 0.3, 0.2), Color(0.85, 0.85, 0.85)][q % 3], 0.8), false)

	# ---------------------------------------------------------------- Kur'an rafı ve rahleler (sol duvar)
	var shz: = izn + 6.6
	w.box(Vector3(0.05, 1.7, 2.2), Vector3(ix0 + 0.05, 0.91, shz), wood_d)              # arka pano
	for sz2 in [-1.1, 1.1]:
		w.box(Vector3(0.38, 1.7, 0.05), Vector3(ix0 + 0.22, 0.91, shz + sz2), wood)    # yan dikmeler
	_col(w, Vector3(0.38, 1.7, 2.2), Vector3(ix0 + 0.22, 0.91, shz))
	for lv in 4:
		w.box(Vector3(0.34, 0.03, 2.1), Vector3(ix0 + 0.24, 0.3 + lv * 0.42, shz), wood_d, false)
		for k in 9:
			w.box(Vector3(0.22, 0.3, 0.07), Vector3(ix0 + 0.27, 0.47 + lv * 0.42, shz - 0.95 + k * 0.235), _m([Color(0.07, 0.25, 0.15), Color(0.45, 0.08, 0.08), Color(0.08, 0.12, 0.3)][(k + lv) % 3], 0.6), false)
	_rbox(w, Vector3(0.42, 0.18, 2.3), Vector3(ix0 + 0.22, 1.82, shz), Basis.IDENTITY, wood_d)
	for k in 2:
		var rp2: = Vector3(ix0 + 0.95, 0.075, shz - 0.5 + k * 1.0)
		for sx in [-1.0, 1.0]:
			_rbox(w, Vector3(0.3, 0.02, 0.26), rp2 + Vector3(sx * 0.07, 0.15, 0), Basis(Vector3.FORWARD, sx * 0.6), wood_d)
		w.box(Vector3(0.26, 0.04, 0.2), rp2 + Vector3(0, 0.27, 0), green, false)

	# ---------------------------------------------------------------- namaz vakitleri panosu ve saat (mihrabın solu)
	# v0.55.1: kemerli, altın çerçeveli vakit panosu; vakitler oyunun gerçek namaz saatlerinden yazılır,
	# sıradaki vakit CamiSystem tarafından yeşil ışıkla vurgulanır, altta canlı saat
	var bpz: = izn + 0.05
	var bx: = c.x - 2.47
	var by: = 2.45                 # pano gövdesinin ortası
	var bw: = 1.2
	var bh: = 1.6
	var pano_bg: = _m(Color(0.035, 0.07, 0.11), 0.35)
	var gold_line: = _em(Color(0.95, 0.74, 0.3), 0.6)
	# altın çerçeve (arkada, biraz büyük) + lacivert gövde
	w.box(Vector3(bw + 0.12, bh + 0.12, 0.04), Vector3(bx, by, bpz + 0.02), gold, false)
	w.box(Vector3(bw, bh, 0.05), Vector3(bx, by, bpz + 0.045), pano_bg, false)
	# kemerli tepe: altın yarım daire + lacivert yarım daire
	var arc_o: = CylinderMesh.new()
	arc_o.top_radius = bw * 0.5 + 0.06
	arc_o.bottom_radius = arc_o.top_radius
	arc_o.height = 0.04
	arc_o.radial_segments = 40
	w._batch(arc_o, Transform3D(rb, Vector3(bx, by + bh * 0.5, bpz + 0.02)), gold)
	var arc_i: = CylinderMesh.new()
	arc_i.top_radius = bw * 0.5
	arc_i.bottom_radius = arc_i.top_radius
	arc_i.height = 0.05
	arc_i.radial_segments = 40
	w._batch(arc_i, Transform3D(rb, Vector3(bx, by + bh * 0.5, bpz + 0.045)), pano_bg)
	# kemerin içinde hilal ve başlık
	var cres: = CylinderMesh.new()
	cres.top_radius = 0.09
	cres.bottom_radius = 0.09
	cres.height = 0.012
	cres.radial_segments = 24
	w._batch(cres, Transform3D(rb, Vector3(bx, by + bh * 0.5 + 0.45, bpz + 0.075)), gold_line)
	var cres2: = CylinderMesh.new()
	cres2.top_radius = 0.075
	cres2.bottom_radius = 0.075
	cres2.height = 0.014
	cres2.radial_segments = 24
	w._batch(cres2, Transform3D(rb, Vector3(bx + 0.035, by + bh * 0.5 + 0.465, bpz + 0.078)), pano_bg)
	w.label("NAMAZ VAKİTLERİ", Vector3(bx, by + bh * 0.5 + 0.27, bpz + 0.075), 12, Color(1.0, 0.82, 0.38), 0.0, 2)
	w.label("Kavaklık Camii", Vector3(bx, by + bh * 0.5 + 0.12, bpz + 0.075), 10, Color(0.85, 0.82, 0.72), 0.0, 1)
	w.box(Vector3(bw - 0.2, 0.012, 0.005), Vector3(bx, by + bh * 0.5 + 0.03, bpz + 0.075), gold_line, false)
	# vakit satırları: ad solda, saat sağda; satır arkasında vurgulama şeridi
	var V: Array = CamiSystem.VAKIT
	var rows: = [["İMSAK", float(V[0][1]) - 0.1, ""], ["GÜNEŞ", float(V[0][1]) + 1.4, ""], ["ÖĞLE", float(V[1][1]), "ogle"],
		["İKİNDİ", float(V[2][1]), "ikindi"], ["AKŞAM", float(V[3][1]), "aksam"], ["YATSI", float(V[4][1]), "yatsi"]]
	rows[0][2] = "sabah"
	var row_h: = 0.195
	var top_y: = by + bh * 0.5 - 0.17
	var refs: Array = []
	for i in rows.size():
		var y: = top_y - i * row_h
		var hl: = MeshInstance3D.new()
		var hm: = BoxMesh.new()
		hm.size = Vector3(bw - 0.12, row_h - 0.03, 0.006)
		hl.mesh = hm
		hl.material_override = _em(Color(0.1, 0.55, 0.3), 1.2)
		hl.position = w.fp(Vector3(bx, y, bpz + 0.073))
		hl.rotation.y = w.fyaw(0.0)
		hl.visible = false
		hl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.geo_root.add_child(hl)
		var hh: = int(floor(float(rows[i][1])))
		var mm: = int(round((float(rows[i][1]) - hh) * 60.0))
		if mm >= 60:
			hh += 1
			mm -= 60
		var ln: Label3D = w.label(str(rows[i][0]), Vector3(bx - bw * 0.5 + 0.1, y, bpz + 0.078), 13, Color(0.93, 0.9, 0.82), 0.0, 1)
		ln.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var lt: Label3D = w.label("%02d:%02d" % [hh, mm], Vector3(bx + bw * 0.5 - 0.1, y, bpz + 0.078), 14, Color(1.0, 0.8, 0.35), 0.0, 1)
		lt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if i < rows.size() - 1:
			w.box(Vector3(bw - 0.3, 0.006, 0.004), Vector3(bx, y - row_h * 0.5, bpz + 0.074), gold_line, false)
		refs.append([str(rows[i][2]), hl, ln, lt])
	# alt şerit: canlı saat ve sıradaki vakit
	var fy: = by - bh * 0.5 + 0.15
	w.box(Vector3(bw - 0.12, 0.2, 0.006), Vector3(bx, fy, bpz + 0.073), _m(Color(0.02, 0.03, 0.04), 0.3), false)
	var now_l: Label3D = w.label("--:--", Vector3(bx, fy, bpz + 0.078), 11, Color(0.45, 1.0, 0.6), 0.0, 1)
	w.points["cami_vakit_pano"] = {"rows": refs, "now": now_l}
	var clk: = CylinderMesh.new()
	clk.top_radius = 0.32
	clk.bottom_radius = 0.32
	clk.height = 0.06
	clk.radial_segments = 24
	w._batch(clk, Transform3D(rb, Vector3(c.x - 2.47, 4.32, izn + 0.05)), wood_d)
	var clk2: = CylinderMesh.new()
	clk2.top_radius = 0.27
	clk2.bottom_radius = 0.27
	clk2.height = 0.02
	clk2.radial_segments = 24
	w._batch(clk2, Transform3D(rb, Vector3(c.x - 2.47, 4.32, izn + 0.085)), _m(Color(0.95, 0.93, 0.86), 0.4))
	_rbox(w, Vector3(0.025, 0.2, 0.01), Vector3(c.x - 2.47, 4.40, izn + 0.1), Basis(Vector3.BACK, 0.4), _m(Color(0.05, 0.05, 0.05), 0.5))
	_rbox(w, Vector3(0.025, 0.14, 0.01), Vector3(c.x - 2.42, 4.29, izn + 0.1), Basis(Vector3.BACK, -1.9), _m(Color(0.05, 0.05, 0.05), 0.5))

	# ---------------------------------------------------------------- üç halkalı büyük avize
	var hang_top: = Vector3(c.x, roof_y + dome_r - 1.0, c.z)
	var chain_m: = _m(Color(0.25, 0.2, 0.12), 0.5, 0.6)
	var lamp_m: = _em(Color(1.0, 0.88, 0.62), 2.4)
	var glass_l: = _m(Color(0.95, 0.95, 0.9), 0.15)
	for ring in [[3.6, 3.5, 24], [2.4, 3.8, 16], [1.2, 4.1, 8]]:
		var rr2: float = ring[0]
		var ry: float = ring[1]
		var nl: int = ring[2]
		var segn: = 40
		for k in segn:
			var a3: = TAU * k / segn
			var p3: = Vector3(c.x + sin(a3) * rr2, ry, c.z + cos(a3) * rr2)
			_rbox(w, Vector3(0.07, 0.07, TAU * rr2 / segn + 0.03), p3, Basis(Vector3.UP, a3 + PI * 0.5), gold)
		for k in nl:
			var a4: = TAU * (k + 0.5) / nl
			var p4: = Vector3(c.x + sin(a4) * rr2, ry, c.z + cos(a4) * rr2)
			w.cylinder(0.035, 0.06, p4 + Vector3(0, 0.05, 0), gold)
			w.cylinder(0.07, 0.2, p4 + Vector3(0, 0.18, 0), glass_l, false, 0.05)
			w.sphere(0.045, p4 + Vector3(0, 0.16, 0), lamp_m)
			w.cylinder(0.02, 0.12, p4 + Vector3(0, -0.07, 0), gold, false, 0.0)
		for k in 8:
			var a5: = TAU * k / 8.0
			var lo: = Vector3(c.x + sin(a5) * rr2, ry, c.z + cos(a5) * rr2)
			_rbox(w, Vector3(0.022, 0.022, lo.distance_to(hang_top)), (lo + hang_top) * 0.5, Basis.looking_at(hang_top - lo, Vector3.UP), chain_m)
	# ortada sarkan büyük kandil
	w.sphere(0.32, Vector3(c.x, 4.0, c.z), _em(Color(1.0, 0.86, 0.6), 1.6))
	w.cylinder(0.18, 0.25, Vector3(c.x, 4.4, c.z), gold, false, 0.05)
	w.cylinder(0.12, 0.3, Vector3(c.x, 3.6, c.z), gold, false, 0.0)
	_rbox(w, Vector3(0.025, 0.025, hang_top.y - 4.5), Vector3(c.x, (hang_top.y + 4.5) * 0.5, c.z), Basis.IDENTITY, chain_m)
	for lp in [[Vector3(c.x, 3.9, c.z), 12.0, 1.9], [Vector3(c.x, H + 3.0, c.z), 9.0, 1.0], [Vector3(c.x, 3.2, izs - 2.5), 7.0, 0.8], [Vector3(c.x, 3.0, izn + 2.0), 6.0, 0.7]]:
		var light: = OmniLight3D.new()
		light.position = lp[0]
		light.omni_range = lp[1]
		light.light_energy = lp[2]
		light.light_color = Color(1.0, 0.88, 0.7)
		light.distance_fade_enabled = true
		light.distance_fade_begin = 50.0
		light.distance_fade_length = 10.0
		w.geo_root.add_child(light)

	# ---------------------------------------------------------------- namaz yerleri
	w.interiors.append(Rect2(ix0, izn, iw, izs - izn))
	w.points["cami_ic"] = Vector3(c.x, 0, izs - 2.0)
	w.points["cami_rect"] = Rect2(ix0, izn, iw, izs - izn)
	w.points["cami_center"] = Vector3(c.x, 0, c.z)
	w.points["cami_imam"] = Vector3(c.x, 0.075, car_z0 + 1.0)     # imam kendi seccadesinde
	w.points["cami_kursu"] = kp + Vector3(0, 1.1, 0)
	w.points["cami_raf"] = Vector3(ix0 + 1.0, 0.075, shz)
	# her saf bir halı sırasına, her kişi bir seccadeye oturur (ayak seccadenin arka kenarına yakın)
	var blocked: = [Rect2(mbx - mb_w * 0.5 - 0.05, izn, mb_w + 0.1, z_ent + 0.25 - izn), Rect2(kp.x - 0.75, kp.z - 1.25, 1.5, 2.0),
		Rect2(mx0 - 1.2, mz0, ix1 - mx0 + 1.2, izs - mz0), Rect2(ix0, shz - 1.2, 1.25, 2.4), Rect2(c.x - 1.6, izn, 3.2, zf + 0.6 - izn)]
	var slots: Array = []
	for r in range(1, n_rows):
		var rz: = car_z0 + r * ROW_D + 1.0
		var row: Array = []
		for k in n_cols:
			var sx: = c.x + (k - (n_cols - 1) * 0.5) * SLOT_W
			var ok: = true
			for b in blocked:
				if (b as Rect2).grow(0.2).has_point(Vector2(sx, rz)):
					ok = false
			if ok:
				row.append(Vector3(sx, 0.075, rz))
		row.sort_custom(func(a, b): return absf(a.x - c.x) < absf(b.x - c.x))   # ortadan dışa doğru dolsun
		slots.append(row)
	w.points["cami_rows"] = slots
