class_name CamiExterior
extends RefCounted
## v0.48.0: Kavaklık Camii dış görünüşü — klasik Osmanlı mahalle camisi:
## almaşık (taş-tuğla) duvar kuşakları, saçak silmesi, sivri kemerli pencereler ve demir parmaklıklar,
## kıble duvarında mihrap çıkıntısı, pencereli kubbe kasnağı ve köşe ağırlık kuleleri,
## önde beş kemerli, beş kubbeli son cemaat yeri, taç kapı, çokgen gövdeli şerefeli minare,
## avluda sekizgen şadırvan, alçak avlu duvarı ve taç kapılı giriş, çınar ağaçları.

const S: = 14.0
const H: = 8.0

static func _rbox(w: WorldBuilder, size: Vector3, pos: Vector3, basis: Basis, mat: Material) -> void:
	w._batch(w._box_mesh(size), Transform3D(basis, pos), mat)

## Dış yüzde sivri kemer: iki dikme + iki eğik parça. "along" duvar boyunca eksen, "nrm" dışa normal
static func _arch(w: WorldBuilder, base: Vector3, along: Vector3, nrm: Vector3, width: float, height: float, th: float, mat: Material) -> void:
	var hw: = width * 0.5
	var leg: = height - hw * 0.9
	var yaw: = atan2(nrm.x, nrm.z)
	for sx in [-1.0, 1.0]:
		var lp: Vector3 = base + along * (sx * hw) + Vector3(0, leg * 0.5, 0) + nrm * th * 0.5
		_rbox(w, Vector3(th, leg, th), lp, Basis(Vector3.UP, yaw), mat)
		var top: Vector3 = base + Vector3(0, height, 0) + nrm * th * 0.5
		var bp: Vector3 = base + along * (sx * hw) + Vector3(0, leg, 0) + nrm * th * 0.5
		var ln: = top.distance_to(bp)
		var xa: = (top - bp).normalized()
		var za: = nrm.normalized()
		var ya: = za.cross(xa).normalized()
		_rbox(w, Vector3(ln + th * 0.6, th, th), (top + bp) * 0.5, Basis(xa, ya, za), mat)

static func _shell(r: float) -> ArrayMesh:
	return CamiInterior._shell(r)

static func build(w: WorldBuilder, mx: float, cz: float, zf: float, stone: Material, dome_mat: Material, gold: Material) -> void:
	var c: = Vector3(mx, 0, cz - 3.0)
	var x0: = c.x - S * 0.5
	var x1: = c.x + S * 0.5
	var zn: = c.z - S * 0.5
	var zs: = c.z + S * 0.5
	var brick: = Tex.color_mat(Color(0.62, 0.3, 0.22), 0.85)
	var marble: = Tex.color_mat(Color(0.93, 0.92, 0.89), 0.3)
	var lead: = Tex.color_mat(Color(0.52, 0.56, 0.6), 0.45, 0.35)
	var glass: = Tex.color_mat(Color(0.12, 0.15, 0.18), 0.15, 0.3)
	var iron: = Tex.color_mat(Color(0.08, 0.08, 0.09), 0.5, 0.6)
	var wood: = Tex.color_mat(Color(0.35, 0.2, 0.1), 0.6)
	var green_d: = Tex.color_mat(Color(0.1, 0.3, 0.18), 0.6)

	# ---------------------------------------------------------------- kaide ve almaşık kuşaklar
	# v0.49.0: kaide yalnız duvar diplerinde — eskiden bütün yapıyı kaplayan blok içeride zemini 0,4 m yükseltiyor,
	# halıyı ve namaz kılanların ayaklarını örtüyordu
	w.box(Vector3(S + 0.3, 0.45, 0.2), Vector3(c.x, 0.2, zn - 0.05), marble, false)
	w.box(Vector3(0.2, 0.45, S + 0.15), Vector3(x0 - 0.05, 0.2, c.z - 0.075), marble, false)
	w.box(Vector3(0.2, 0.45, S + 0.15), Vector3(x1 + 0.05, 0.2, c.z - 0.075), marble, false)
	var faces: = [
		[Vector3(c.x, 0, zn - 0.012), Vector3(1, 0, 0), Vector3(0, 0, -1), S],
		[Vector3(x0 - 0.012, 0, c.z), Vector3(0, 0, 1), Vector3(-1, 0, 0), S],
		[Vector3(x1 + 0.012, 0, c.z), Vector3(0, 0, 1), Vector3(1, 0, 0), S],
	]
	for f in faces:
		var fc: Vector3 = f[0]
		var along: Vector3 = f[1]
		var ln: float = f[3]
		for k in 6:
			var by: = 0.75 + k * 0.48
			var sz: = Vector3(ln + 0.02 if along.x > 0.5 else 0.025, 0.12, 0.025 if along.x > 0.5 else ln + 0.02)
			w.box(sz, fc + Vector3(0, by, 0), brick, false)
	# saçak silmesi (çatı kenarı) ve ara silme
	for yy in [[H - 0.05, 0.3, 0.32], [3.65, 0.14, 0.16]]:
		var y: float = yy[0]
		var t: float = yy[1]
		var o: float = yy[2]
		w.box(Vector3(S + o * 2.0, t, o), Vector3(c.x, y, zn - o * 0.5), stone, false)
		w.box(Vector3(o, t, S + o * 2.0), Vector3(x0 - o * 0.5, y, c.z), stone, false)
		w.box(Vector3(o, t, S + o * 2.0), Vector3(x1 + o * 0.5, y, c.z), stone, false)
		w.box(Vector3(S + o * 2.0, t, o), Vector3(c.x, y, zs + o * 0.5), stone, false)
	# köşe payandaları
	for sx in [x0, x1]:
		for sz in [zn, zs]:
			w.box(Vector3(0.55, H - 0.4, 0.55), Vector3(sx, (H - 0.4) * 0.5, sz), stone)

	# ---------------------------------------------------------------- pencereler (dış yüz)
	for side in [-1.0, 1.0]:
		var wx: float = (x0 - 0.03) if side < 0 else (x1 + 0.03)
		var nrm: = Vector3(side, 0, 0)
		for k in 3:
			var wz: = zn + 0.5 + 2.6 + k * 3.6
			for lvl in 2:
				var y0: = 2.45 if lvl == 0 else 5.1
				var hh: = 2.0 if lvl == 0 else 1.7
				w.box(Vector3(0.03, hh, 1.0), Vector3(wx, y0 + hh * 0.5, wz), glass, false)
				_arch(w, Vector3(wx, y0 - 0.05, wz), Vector3(0, 0, 1), nrm, 1.25, hh + 0.55, 0.13, marble)
				w.box(Vector3(0.16, 0.12, 1.4), Vector3(wx + side * 0.06, y0 - 0.06, wz), marble, false)   # denizlik
				if lvl == 0:
					for q in 4:
						w.box(Vector3(0.03, hh, 0.03), Vector3(wx + side * 0.04, y0 + hh * 0.5, wz - 0.36 + q * 0.24), iron, false)
					w.box(Vector3(0.03, 0.03, 1.0), Vector3(wx + side * 0.04, y0 + hh * 0.55, wz), iron, false)
	# kıble duvarı: mihrap çıkıntısı ve iki yanında üst pencereler
	w.box(Vector3(3.6, 6.2, 0.9), Vector3(c.x, 3.1, zn - 0.45), stone)
	w.box(Vector3(3.9, 0.25, 1.05), Vector3(c.x, 6.25, zn - 0.5), stone, false)
	for k in 6:
		w.box(Vector3(3.62, 0.12, 0.92), Vector3(c.x, 0.75 + k * 0.48, zn - 0.45), brick, false)
	for sx in [-1.0, 1.0]:
		var wxp: float = c.x + sx * 3.8
		w.box(Vector3(1.0, 1.7, 0.03), Vector3(wxp, 5.95, zn - 0.03), glass, false)
		_arch(w, Vector3(wxp, 5.05, zn - 0.03), Vector3(1, 0, 0), Vector3(0, 0, -1), 1.25, 2.3, 0.13, marble)
		w.box(Vector3(1.0, 2.0, 0.03), Vector3(wxp, 3.45, zn - 0.03), glass, false)
		_arch(w, Vector3(wxp, 2.4, zn - 0.03), Vector3(1, 0, 0), Vector3(0, 0, -1), 1.25, 2.55, 0.13, marble)

	# ---------------------------------------------------------------- kubbe kasnağı (pencereli), köşe kuleleri
	var dome_r: = (S - 0.4) * 0.5
	var roof_y: = H + 0.15
	var drum: = CylinderMesh.new()
	drum.top_radius = dome_r + 0.18
	drum.bottom_radius = dome_r + 0.22
	drum.height = 1.15
	drum.cap_top = false
	drum.cap_bottom = false
	drum.radial_segments = 16
	w._batch(drum, Transform3D(Basis.IDENTITY, Vector3(c.x, roof_y + 0.57, c.z)), stone)
	for k in 16:
		var a: = TAU * (k + 0.5) / 16.0
		var dirv: = Vector3(sin(a), 0, cos(a))
		var p: = Vector3(c.x, roof_y + 0.6, c.z) + dirv * (dome_r + 0.24)
		_rbox(w, Vector3(0.42, 0.75, 0.04), p, Basis(Vector3.UP, a), glass)
		var pb: = Vector3(c.x, roof_y + 0.55, c.z) + Vector3(sin(TAU * k / 16.0), 0, cos(TAU * k / 16.0)) * (dome_r + 0.3)
		_rbox(w, Vector3(0.22, 1.1, 0.25), pb, Basis(Vector3.UP, TAU * k / 16.0), stone)   # kasnak payandası
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var tp: = Vector3(c.x + sx * (S * 0.5 - 0.55), roof_y, c.z + sz * (S * 0.5 - 0.55))
			w.cylinder(0.42, 1.3, tp + Vector3(0, 0.65, 0), stone, false)
			w.cylinder(0.5, 0.12, tp + Vector3(0, 1.36, 0), stone, false)
			w.cylinder(0.46, 0.9, tp + Vector3(0, 1.87, 0), lead, false, 0.02)
			w.cylinder(0.03, 0.4, tp + Vector3(0, 2.5, 0), gold, false)

	# ---------------------------------------------------------------- son cemaat yeri (beş kemer, beş kubbe)
	var pz0: = zs
	var pd: = 4.6
	var pz1: = zs + pd
	w.box(Vector3(S + 0.3, 0.14, pd), Vector3(c.x, 0.07, pz0 + pd * 0.5), marble, false)   # mermer zemin
	var bay: = S / 5.0
	var col_h: = 3.3
	for i in 6:
		var cx: = x0 + i * bay
		var cp: = Vector3(cx, 0, pz1 - 0.3)
		w.cylinder(0.32, 0.25, cp + Vector3(0, 0.27, 0), marble)          # kaide
		w.cylinder(0.21, col_h, cp + Vector3(0, 0.25 + col_h * 0.5, 0), marble, true, 0.19)
		w.box(Vector3(0.6, 0.32, 0.6), cp + Vector3(0, 0.25 + col_h + 0.16, 0), marble, false)   # başlık
	var arch_base: = 0.25 + col_h + 0.32
	for i in 5:
		var bx: = x0 + (i + 0.5) * bay
		_arch(w, Vector3(bx, arch_base, pz1 - 0.3), Vector3(1, 0, 0), Vector3(0, 0, 1), bay - 0.6, 1.55, 0.22, stone)
		# kemer içi kırmızı-beyaz taş (renkli kemer taşı hissi)
		_arch(w, Vector3(bx, arch_base + 0.02, pz1 - 0.25), Vector3(1, 0, 0), Vector3(0, 0, 1), bay - 0.9, 1.35, 0.1, brick)
	# kemerlerin üstü duvar ve çatı
	var top_y: = arch_base + 1.75
	w.box(Vector3(S + 0.3, top_y - arch_base, 0.35), Vector3(c.x, arch_base + (top_y - arch_base) * 0.5 + 0.1, pz1 - 0.3), stone, false)
	w.box(Vector3(S + 0.5, 0.3, pd + 0.3), Vector3(c.x, top_y + 0.25, pz0 + pd * 0.5), stone)
	w.box(Vector3(S + 0.7, 0.14, pd + 0.5), Vector3(c.x, top_y + 0.45, pz0 + pd * 0.5), stone, false)
	# yan kapanışlar (yarım duvar)
	for sx in [x0 - 0.15, x1 + 0.15]:
		w.box(Vector3(0.3, top_y, 0.6), Vector3(sx, top_y * 0.5, pz1 - 0.3), stone)
	# beş küçük kubbe + kasnak
	for i in 5:
		var bc: = Vector3(x0 + (i + 0.5) * bay, top_y + 0.4, pz0 + pd * 0.5)
		w.cylinder(1.2, 0.35, bc + Vector3(0, 0.17, 0), stone, false)
		w._batch(_shell(1.15), Transform3D(Basis.IDENTITY, bc + Vector3(0, 0.35, 0)), lead)
		w.cylinder(0.025, 0.35, bc + Vector3(0, 1.65, 0), gold, false)
		w.sphere(0.06, bc + Vector3(0, 1.52, 0), gold)
	# son cemaat yeri tavanı (içeriden): her bölmede yuvarlak tavan göbeği
	for i in 5:
		var tc: = Vector3(x0 + (i + 0.5) * bay, top_y + 0.08, pz0 + pd * 0.5)
		var med: = CylinderMesh.new()
		med.top_radius = 0.9
		med.bottom_radius = 0.9
		med.height = 0.03
		med.radial_segments = 20
		w._batch(med, Transform3D(Basis.IDENTITY, tc), green_d)
	# lamba
	for i in [1, 3]:
		var lp: = Vector3(x0 + (i + 0.5) * bay, top_y - 0.6, pz0 + pd * 0.5)
		w.cylinder(0.01, 0.6, lp + Vector3(0, 0.3, 0), iron, false)
		w.sphere(0.12, lp, Tex.emissive_mat(Color(1.0, 0.85, 0.6), 2.0))

	# ---------------------------------------------------------------- taç kapı (ana giriş çerçevesi)
	var dz: = zs + 0.02
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.7, 5.6, 0.36), Vector3(c.x + sx * 1.65, 2.8, dz + 0.18), marble)
	w.box(Vector3(4.0, 1.9, 0.36), Vector3(c.x, 4.65, dz + 0.18), marble, false)
	for row in 3:
		for k in 6 - row:
			w.box(Vector3(0.36, 0.2, 0.18 + row * 0.06), Vector3(c.x - (5 - row) * 0.18 + k * 0.36, 3.7 + row * 0.24, dz + 0.38), Tex.color_mat(Color(0.88, 0.85, 0.78), 0.4), false)
	w.label("KAVAKLIK CAMİİ", Vector3(c.x, 4.95, dz + 0.37), 44, Color(0.85, 0.7, 0.25), 0.0, 0)
	# açık kapı kanatları (çivili ahşap)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.08, 3.3, 1.15), Vector3(c.x + sx * 1.24, 1.65, zs + 0.62), wood, false)
		for q in 3:
			w.box(Vector3(0.1, 0.05, 1.0), Vector3(c.x + sx * 1.24, 0.6 + q * 1.1, zs + 0.62), iron, false)

	# son cemaat yerindeki cephe pencereleri ve mihrapçıklar
	for sx in [-1.0, 1.0]:
		var fx: float = c.x + sx * 4.6
		w.box(Vector3(1.1, 2.0, 0.03), Vector3(fx, 2.25, zs + 0.03), glass, false)
		_arch(w, Vector3(fx, 1.2, zs + 0.03), Vector3(1, 0, 0), Vector3(0, 0, 1), 1.35, 2.6, 0.13, marble)
		for q in 4:
			w.box(Vector3(0.03, 2.0, 0.03), Vector3(fx - 0.39 + q * 0.26, 2.25, zs + 0.06), iron, false)
	# ---------------------------------------------------------------- minare (sağ ön köşe)
	var mp: = Vector3(x1 + 1.25, 0, zs - 1.6)
	w.box(Vector3(2.5, 3.6, 2.5), mp + Vector3(0, 1.8, 0), stone)                     # kare kaide
	w.box(Vector3(2.7, 0.25, 2.7), mp + Vector3(0, 3.7, 0), marble, false)
	for k in 5:
		w.box(Vector3(2.52, 0.12, 2.52), mp + Vector3(0, 0.75 + k * 0.48, 0), brick, false)
	w.box(Vector3(0.9, 2.0, 0.08), mp + Vector3(0, 1.0, 1.26), wood, false)          # minare kapısı
	w.cylinder(1.12, 1.0, mp + Vector3(0, 4.3, 0), stone, true, 0.98)               # pabuç
	var body: = CylinderMesh.new()
	body.top_radius = 0.82
	body.bottom_radius = 0.95
	body.height = 13.0
	body.radial_segments = 12
	w._batch(body, Transform3D(Basis.IDENTITY, mp + Vector3(0, 4.8 + 6.5, 0)), stone)
	# gövdede ince dikey yivler
	for k in 12:
		var a: = TAU * k / 12.0
		_rbox(w, Vector3(0.05, 12.6, 0.05), mp + Vector3(sin(a) * 0.9, 11.2, cos(a) * 0.9), Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.01), marble)
	# şerefe: konsol bilezik + korkuluk
	var sy: = 17.8
	w.points["cami_minare"] = mp + Vector3(0, sy + 1.2, 0)   # v0.55.0: ezan buradan okunur
	w.cylinder(1.0, 0.35, mp + Vector3(0, sy - 0.5, 0), stone, false, 0.82)
	w.cylinder(1.38, 0.3, mp + Vector3(0, sy - 0.15, 0), stone, false, 1.0)
	w.cylinder(1.42, 0.12, mp + Vector3(0, sy + 0.05, 0), marble, false)
	for k in 20:
		var a: = TAU * k / 20.0
		w.box(Vector3(0.06, 0.85, 0.06), mp + Vector3(sin(a) * 1.36, sy + 0.5, cos(a) * 1.36), marble, false)
	var rail: = CylinderMesh.new()
	rail.top_radius = 1.4
	rail.bottom_radius = 1.4
	rail.height = 0.08
	rail.cap_top = true
	rail.radial_segments = 20
	w._batch(rail, Transform3D(Basis.IDENTITY, mp + Vector3(0, sy + 0.95, 0)), marble)
	# üst gövde, petek, külah, alem
	w.cylinder(0.72, 3.0, mp + Vector3(0, sy + 1.5, 0), stone, false, 0.7)
	w.cylinder(0.78, 0.18, mp + Vector3(0, sy + 3.05, 0), marble, false)
	w.cylinder(0.76, 4.6, mp + Vector3(0, sy + 5.45, 0), lead, false, 0.03)
	w.cylinder(0.04, 1.0, mp + Vector3(0, sy + 8.2, 0), gold, false)
	w.sphere(0.13, mp + Vector3(0, sy + 7.95, 0), gold)
	w.sphere(0.1, mp + Vector3(0, sy + 8.35, 0), gold)
	# minare gövdesine çarpışma (gövde boyunca tek silindir)
	var mcol: = StaticBody3D.new()
	var mcs: = CollisionShape3D.new()
	var msh: = CylinderShape3D.new()
	msh.radius = 0.95
	msh.height = 13.0
	mcs.shape = msh
	mcol.add_child(mcs)
	w.geo_root.add_child(mcol)
	mcol.position = mp + Vector3(0, 11.3, 0)

	# ---------------------------------------------------------------- avlu: şadırvan, çınarlar, alçak duvar ve taç kapı
	var sp: = Vector3(c.x - 9.3, 0, zs + 6.0)
	var basin: = CylinderMesh.new()
	basin.top_radius = 1.45
	basin.bottom_radius = 1.5
	basin.height = 0.85
	basin.radial_segments = 8
	w._batch(basin, Transform3D(Basis.IDENTITY, sp + Vector3(0, 0.42, 0)), marble)
	var sbody: = StaticBody3D.new()
	var scs: = CollisionShape3D.new()
	var ssh: = CylinderShape3D.new()
	ssh.radius = 1.5
	ssh.height = 0.9
	scs.shape = ssh
	sbody.add_child(scs)
	w.geo_root.add_child(sbody)
	sbody.position = sp + Vector3(0, 0.45, 0)
	w.cylinder(1.3, 0.04, sp + Vector3(0, 0.8, 0), Tex.color_mat(Color(0.3, 0.55, 0.65), 0.05, 0.2), false)   # su
	w.cylinder(0.35, 1.3, sp + Vector3(0, 1.1, 0), marble, false, 0.28)
	for k in 8:
		var a: = TAU * k / 8.0
		w.cylinder(0.02, 0.14, sp + Vector3(sin(a) * 1.5, 0.62, cos(a) * 1.5), gold, false)   # musluklar
		w.cylinder(0.16, 0.42, sp + Vector3(sin(a) * 2.05, 0.21, cos(a) * 2.05), marble, false)   # taburelerin taşı
		var ca: = a + TAU / 16.0
		w.cylinder(0.09, 2.6, sp + Vector3(sin(ca) * 2.45, 1.3, cos(ca) * 2.45), marble, false)
	var sroof: = CylinderMesh.new()
	sroof.top_radius = 0.25
	sroof.bottom_radius = 2.9
	sroof.height = 1.1
	sroof.radial_segments = 8
	w._batch(sroof, Transform3D(Basis.IDENTITY, sp + Vector3(0, 3.15, 0)), lead)
	w.cylinder(2.95, 0.15, sp + Vector3(0, 2.6, 0), stone, false)
	w.cylinder(0.025, 0.5, sp + Vector3(0, 3.95, 0), gold, false)
	# çınarlar
	for tp in [Vector3(c.x - 10.0, 0, zn + 3.0), Vector3(c.x + 10.3, 0, zn + 5.0)]:
		w.cylinder(0.32, 4.0, tp + Vector3(0, 2.0, 0), Tex.color_mat(Color(0.45, 0.4, 0.33), 0.9), true, 0.24)
		var leaf: = Tex.color_mat(Color(0.22, 0.42, 0.18), 0.9)
		w.sphere(2.3, tp + Vector3(0, 5.6, 0), leaf)
		w.sphere(1.8, tp + Vector3(1.2, 4.9, 0.6), leaf)
		w.sphere(1.7, tp + Vector3(-1.1, 5.0, -0.7), leaf)
	# alçak avlu duvarı (önde, ortada taç kapı, köşelerde açıklık) ve demir parmaklık
	var wz: = zf - 0.25
	for seg in [[c.x - 11.0, c.x - 2.6], [c.x + 2.6, c.x + 11.0]]:
		var a0: float = seg[0]
		var a1: float = seg[1]
		w.box(Vector3(a1 - a0, 0.75, 0.4), Vector3((a0 + a1) * 0.5, 0.375, wz), stone)
		w.box(Vector3(a1 - a0 + 0.1, 0.08, 0.5), Vector3((a0 + a1) * 0.5, 0.79, wz), marble, false)
		var x: = a0 + 0.15
		while x < a1:
			w.box(Vector3(0.025, 0.8, 0.025), Vector3(x, 1.23, wz), iron, false)
			x += 0.18
		w.box(Vector3(a1 - a0, 0.04, 0.04), Vector3((a0 + a1) * 0.5, 1.6, wz), iron, false)
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.8, 3.4, 0.8), Vector3(c.x + sx * 2.6, 1.7, wz), stone)
		w.cylinder(0.3, 0.6, Vector3(c.x + sx * 2.6, 3.7, wz), lead, false, 0.02)
	w.box(Vector3(6.0, 0.6, 0.6), Vector3(c.x, 3.6, wz), stone, false)
	_arch(w, Vector3(c.x, 0.0, wz + 0.31), Vector3(1, 0, 0), Vector3(0, 0, 1), 4.4, 3.5, 0.18, marble)
	w.label("KAVAKLIK CAMİİ", Vector3(c.x, 3.62, wz + 0.31), 40, Color(0.85, 0.7, 0.25), 0.0, 0)
