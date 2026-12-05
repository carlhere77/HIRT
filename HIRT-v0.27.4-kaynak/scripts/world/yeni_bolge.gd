class_name YeniBolge
extends RefCounted
## v0.83.0: Yeni Doğu Bölgesi (v0.86.0: adı SAHİLKENT, Kıyı Eyaleti) — haritanın alanını ikiye katlayan, sonradan doldurulmak üzere boş bırakılmış imar alanı.
## x 570…1190, z −340…240 (620 × 580 m). Şehre bağlantı: pist otoparkının güneyindeki x 180 yolu, güney duvarındaki
## kapıdan geçip z −232 Bağlantı Yolu ile bölgeye girer.
## Düzen (nizami): 7 × 7 yol ızgarası, iki bulvar (x 890 ve z −50, 14 m), diğerleri 10 m. Her ada kaldırımla çevrili,
## içi mıcırlı sıkıştırılmış toprak (Blender'da üretilen doku: assets/tex/arsa_a.png) — ÇİM YOK. Büyük adalar ikiye bölünür;
## her arsanın köşelerinde sınır kazıkları, yola bakan kenarında numaralı "ARSA" panosu.
## Kent mobilyası (Blender: anim_blender/kent_mobilya_kur.py) türüne göre sabit kurallarla dizilir:
##   * sokak lambaları: her yolda iki yanda karşılıklı, 40 m arayla (kavşaklar boş)
##   * ağaçlar: lambaların tam ortasında, döküm ızgaralı ağaç çukurlarında
##   * bank + çöp kutusu: yalnız bulvarlarda, her adanın ortasında iki yanda
##   * otobüs durakları: bulvarlarda adaların ortasında, karşılıklı
##   * yangın musluğu: her kavşağın kuzeydoğu köşesinde
##   * DUR levhası: ara yolun bulvara bağlandığı kavşaklarda ara yol ağzında
##   * sokak adı tabelası: her kavşağın güneybatı köşesinde (iki yolun adı)
##   * dikmeler (bollard): bulvar kavşaklarının köşelerinde
## Arsa listesi: w.points["yeni_arsalar"] = [{id, rect(Rect2), merkez}] — doldururken bu numaralar kullanılır.

const X0: = 570.0
const X1: = 1190.0
const Z0: = -340.0
const Z1: = 240.0
const SW: = 3.0
const XR: = [[600.0, 10.0, "Çınar Sk."], [700.0, 10.0, "Lale Sk."], [800.0, 10.0, "Menekşe Sk."], [890.0, 14.0, "Doğu Bulvarı"],
	[990.0, 10.0, "Papatya Sk."], [1090.0, 10.0, "Zambak Sk."], [1160.0, 10.0, "Sınır Sk."]]
const ZR: = [[-300.0, 10.0, "Güney Cd."], [-232.0, 10.0, "Bağlantı Yolu"], [-140.0, 10.0, "Akasya Cd."], [-50.0, 14.0, "Yeni Mahalle Bulvarı"],
	[45.0, 10.0, "Nergis Cd."], [140.0, 10.0, "Söğüt Cd."], [210.0, 10.0, "Kuzey Cd."]]
const DIR: = "res://assets/models/kent_mobilya/"

static var _mesh: Dictionary = {}

static func mesh(nm: String) -> ArrayMesh:
	if not _mesh.has(nm):
		_mesh[nm] = ShopInteriors.glb_mesh(DIR + nm + ".glb")
	return _mesh[nm]

static func _col(w, size: Vector3, center: Vector3, yaw: float = 0.0) -> void:
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, yaw), center)
	w._static_body.add_child(cs)

static func _put(w, nm: String, p: Vector3, yaw: float, vis: float, shadow: bool = false) -> void:
	var m: = mesh(nm)
	if m == null:
		return
	w.inst("yb_" + nm, m, Transform3D(Basis(Vector3.UP, yaw), p), vis, shadow, Color.WHITE, 100.0)

static func _near_cross_x(x: float, margin: float) -> bool:
	for r in XR:
		if absf(x - float(r[0])) < float(r[1]) * 0.5 + margin:
			return true
	return false

static func _near_cross_z(z: float, margin: float) -> bool:
	for r in ZR:
		if absf(z - float(r[0])) < float(r[1]) * 0.5 + margin:
			return true
	return false

static func build(w) -> void:
	var t0: = Time.get_ticks_msec()
	# v0.88.2: haritada Sahilkent: zemin, arsalar (ev / park / boş), ev oturumları, hastane, sokak adları, geçiş noktaları
	var sk: = []
	for r in XR:
		sk.append([str(r[2]), true, float(r[0]), float(r[1])])
	for r in ZR:
		sk.append([str(r[2]), false, float(r[0]), float(r[1])])
	w.points["sk_harita"] = {"zemin": Rect2(X0, Z0, X1 - X0, Z1 - Z0), "evler": [], "dolu": [], "park": [], "bos": [],
		"hastane": DeliHastanesi.ADA, "sokak": sk, "xr": [X0, X1], "zr": [Z0, Z1],
		"gecis": [
			{"p": Vector3(GATE_X, 0, ROAD_Z), "kp": Vector3(540.0, 0, ROAD_Z), "ad": "SAHİLKENT KAPISI", "alt": "Trafik polisi · kimlik kontrolü", "yatay": true},
			{"p": Vector3(180.0, 0, -211.5), "kp": Vector3(180.0, 0, -211.5), "ad": "SAHİL YOLU KAPISI", "alt": "Deniz fenerleri · Sahilkent'e hoş geldiniz", "yatay": false, "tip": "fener"}]}
	var arsa: = Tex.pbr("arsa", Vector3(4, 4, 4), null, 1.0)
	var pave: = Tex.pbr("pavement", Vector3(2, 2, 2), null, 0.9)
	var line: = Tex.color_mat(Color(0.95, 0.95, 0.9), 0.6)
	var stripe: = Tex.color_mat(Color(0.96, 0.96, 0.93), 0.6)
	# ---------------------------------------------------------------- zemin (toprak) + çarpışma
	var gx0: = X0 - 12.0
	var gx1: = X1 + 12.0
	var gz0: = Z0 - 12.0
	var gz1: = Z1 + 12.0
	w.box(Vector3(gx1 - gx0, 0.1, gz1 - gz0), Vector3((gx0 + gx1) * 0.5, -0.05, (gz0 + gz1) * 0.5), arsa, false)
	_col(w, Vector3(gx1 - gx0, 1.0, gz1 - gz0), Vector3((gx0 + gx1) * 0.5, -0.5, (gz0 + gz1) * 0.5))
	# bağlantı şeridi: güney duvarı kapısından (x 175–185) bölgeye
	# v0.86.0 titreşim: şehir zemini x 200'e kadar uzanıyor; şerit artık onunla üst üste binmiyor (eş düzlem = titreme)
	w.box(Vector3(gx0 - 200.0, 0.1, 27.0), Vector3((200.0 + gx0) * 0.5, -0.05, -234.5), arsa, false)
	_col(w, Vector3(gx0 - 168.0, 1.0, 27.0), Vector3((168.0 + gx0) * 0.5, -0.5, -234.5))
	_road(w, Rect2(175.0, -237.0, 10.0, 17.0), line)
	_road(w, Rect2(185.0, -237.0, X0 - 185.0, 10.0), line)
	for s in [-1.0, 1.0]:
		w.box(Vector3(X0 - 187.0, 0.12, SW), Vector3((187.0 + X0) * 0.5, 0.06, -232.0 + s * (5.0 + SW * 0.5)), pave, false)
		w.box(Vector3(X0 - 187.0, 0.14, 0.18), Vector3((187.0 + X0) * 0.5, 0.07, -232.0 + s * 5.09), w.m_stone, false)
	# ---------------------------------------------------------------- yollar
	for r in XR:
		_road(w, Rect2(float(r[0]) - float(r[1]) * 0.5, Z0, float(r[1]), Z1 - Z0), line)
	# v0.86.0 titreşim: z yolları kavşaklarda x yollarının üstüne binmesin diye kavşak aralarına bölünür
	for r in ZR:
		var xa: = X0
		for xr in XR:
			var xb: float = float(xr[0]) - float(xr[1]) * 0.5
			if xb > xa + 0.01:
				_road(w, Rect2(xa, float(r[0]) - float(r[1]) * 0.5, xb - xa, float(r[1])), line)
			xa = float(xr[0]) + float(xr[1]) * 0.5
		if X1 > xa + 0.01:
			_road(w, Rect2(xa, float(r[0]) - float(r[1]) * 0.5, X1 - xa, float(r[1])), line)
	# yaya geçitleri: her kavşağın dört kolunda
	for xr in XR:
		for zr in ZR:
			var cx: float = xr[0]
			var cz: float = zr[0]
			var hx: float = float(xr[1]) * 0.5
			var hz: float = float(zr[1]) * 0.5
			for s in [-1.0, 1.0]:
				_crosswalk(w, Vector3(cx + s * (hx + 2.2), 0, cz), false, float(zr[1]), stripe)
				_crosswalk(w, Vector3(cx, 0, cz + s * (hz + 2.2)), true, float(xr[1]), stripe)
	# ---------------------------------------------------------------- adalar: kaldırım halkası + arsalar
	var xs: Array = [[X0, 0.0]] + XR + [[X1, 0.0]]
	var zs: Array = [[Z0, 0.0]] + ZR + [[Z1, 0.0]]
	var plots: Array = []
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			var bx0: float = float(xs[i][0]) + float(xs[i][1]) * 0.5
			var bx1: float = float(xs[i + 1][0]) - float(xs[i + 1][1]) * 0.5
			var bz0: float = float(zs[j][0]) + float(zs[j][1]) * 0.5
			var bz1: float = float(zs[j + 1][0]) - float(zs[j + 1][1]) * 0.5
			if bx1 - bx0 < 8.0 or bz1 - bz0 < 8.0:
				continue
			_sidewalk_ring(w, Rect2(bx0, bz0, bx1 - bx0, bz1 - bz0), pave)
			var inner: = Rect2(bx0 + SW, bz0 + SW, bx1 - bx0 - 2 * SW, bz1 - bz0 - 2 * SW)
			var nx: = 2 if inner.size.x > 70.0 else 1
			var nz: = 2 if inner.size.y > 70.0 else 1
			var col_letter: String = "ABCDEFGH"[i]
			for a in nx:
				for b in nz:
					var pr: = Rect2(inner.position.x + inner.size.x * a / nx, inner.position.y + inner.size.y * b / nz, inner.size.x / nx, inner.size.y / nz)
					var pid: = "%s-%d%s" % [col_letter, j + 1, "" if nx * nz == 1 else "abcd"[a * nz + b]]
					if DeliHastanesi.ADA.has_point(pr.get_center()):
						continue   # v0.87.0: bu ada Deliler Hastanesi'nin
					var xb2: = Vector2(xs[i][0], xs[i + 1][0])
					var zb2: = Vector2(zs[j][0], zs[j + 1][0])
					# v0.88.0: arsaların ~%80'i minyatür evler / mahalle parkı ile doldu; kalanı ARSA olarak bekler
					var dolu: = SahilkentEvler.fill(w, pid, pr, _street_sides(pr, inner, xb2, zb2))
					plots.append({"id": pid, "rect": pr, "merkez": Vector3(pr.get_center().x, 0, pr.get_center().y), "dolu": dolu})
					if not dolu:
						(w.points["sk_harita"]["bos"] as Array).append(pr)
						_plot(w, pid, pr, inner, xb2, zb2)
	w.points["yeni_arsalar"] = plots
	w.points["yeni_bolge"] = Vector3(890.0, 0, -50.0)
	w.shop_labels["Sahilkent"] = Vector3(890.0, 0, -50.0)
	# ---------------------------------------------------------------- kent mobilyası
	_lamps_and_trees(w)
	_avenue_furniture(w)
	_intersections(w)
	_boundary(w)
	# giriş tabelası (bağlantı yolunun bölgeye girdiği yerde)
	var gp: = Vector3(X0 + 16.0, 0, -238.6)   # v0.86.0: anıtsal kapının arkasına alındı
	w.cylinder(0.08, 3.4, gp + Vector3(-1.6, 1.7, 0), Tex.color_mat(Color(0.25, 0.27, 0.28), 0.5, 0.6), true)
	w.cylinder(0.08, 3.4, gp + Vector3(1.6, 1.7, 0), Tex.color_mat(Color(0.25, 0.27, 0.28), 0.5, 0.6), true)
	w.box(Vector3(3.6, 1.0, 0.08), gp + Vector3(0, 3.0, 0), Tex.color_mat(Color(0.1, 0.32, 0.6), 0.5), false)
	w.label("SAHİLKENT", gp + Vector3(0, 3.12, 0.05), 34, Color(1, 1, 1), 0.0, 4)
	w.label("Kıyı Eyaleti · imar alanı · %d arsa" % plots.size(), gp + Vector3(0, 2.78, 0.05), 18, Color(1, 0.9, 0.55), 0.0, 3)
	w.label("SAHİLKENT →", Vector3(181.5, 3.2, -217.0), 30, Color(1, 0.92, 0.6), 0.0, 8)
	w.label("Kıyı Eyaleti · kontrol noktası 350 m", Vector3(181.5, 2.75, -217.0), 18, Color(1, 1, 1), 0.0, 4)
	_checkpoint(w)
	_checkpoint_sahil_yolu(w)
	DeliHastanesi.build(w)
	if OS.has_environment("HIRT_BOOT_PROBE") or OS.has_environment("HIRT_SCEN"):
		print("YENI_BOLGE arsa=%d (%d ms)" % [plots.size(), Time.get_ticks_msec() - t0])

static func _road(w, r: Rect2, line: Material) -> void:
	w.box(Vector3(r.size.x, 0.06, r.size.y), Vector3(r.get_center().x, 0.03, r.get_center().y), w.m_asphalt, false)
	w.roads.append(r)
	var horizontal: bool = r.size.x > r.size.y
	if horizontal:
		var x: float = r.position.x + 3.0
		while x < r.end.x - 3.0:
			if not _near_cross_x(x, 3.0):
				w.box(Vector3(2.5, 0.02, 0.15), Vector3(x, 0.07, r.get_center().y), line, false)
			x += 6.0
	else:
		var z: float = r.position.y + 3.0
		while z < r.end.y - 3.0:
			if not _near_cross_z(z, 3.0):
				w.box(Vector3(0.15, 0.02, 2.5), Vector3(r.get_center().x, 0.07, z), line, false)
			z += 6.0

static func _crosswalk(w, c: Vector3, along_x: bool, width: float, stripe: Material) -> void:
	var n: = int(width / 1.0)
	for k in n:
		var off: = (k - (n - 1) * 0.5) * 1.0
		if along_x:
			w.box(Vector3(0.5, 0.02, 3.0), c + Vector3(off, 0.075, 0), stripe, false)
		else:
			w.box(Vector3(3.0, 0.02, 0.5), c + Vector3(0, 0.075, off), stripe, false)

## adanın çevresinde 3 m kaldırım (0,12 m yüksek) + yola bakan kenarlarda bordür taşı
static func _sidewalk_ring(w, b: Rect2, pave: Material) -> void:
	var c: = b.get_center()
	w.box(Vector3(b.size.x, 0.12, SW), Vector3(c.x, 0.06, b.position.y + SW * 0.5), pave, false)
	w.box(Vector3(b.size.x, 0.12, SW), Vector3(c.x, 0.06, b.end.y - SW * 0.5), pave, false)
	w.box(Vector3(SW, 0.12, b.size.y - 2 * SW), Vector3(b.position.x + SW * 0.5, 0.06, c.y), pave, false)
	w.box(Vector3(SW, 0.12, b.size.y - 2 * SW), Vector3(b.end.x - SW * 0.5, 0.06, c.y), pave, false)
	w.box(Vector3(b.size.x, 0.14, 0.18), Vector3(c.x, 0.07, b.position.y + 0.09), w.m_stone, false)
	w.box(Vector3(b.size.x, 0.14, 0.18), Vector3(c.x, 0.07, b.end.y - 0.09), w.m_stone, false)
	w.box(Vector3(0.18, 0.14, b.size.y - 0.36), Vector3(b.position.x + 0.09, 0.07, c.y), w.m_stone, false)
	w.box(Vector3(0.18, 0.14, b.size.y - 0.36), Vector3(b.end.x - 0.09, 0.07, c.y), w.m_stone, false)
	# arsa tarafında ince beton şerit (kaldırım ile toprak arası)
	var ir: = b.grow(-SW)
	w.box(Vector3(ir.size.x + 0.3, 0.16, 0.15), Vector3(c.x, 0.08, ir.position.y), w.m_stone, false)
	w.box(Vector3(ir.size.x + 0.3, 0.16, 0.15), Vector3(c.x, 0.08, ir.end.y), w.m_stone, false)
	w.box(Vector3(0.15, 0.16, ir.size.y - 0.15), Vector3(ir.position.x, 0.08, c.y), w.m_stone, false)
	w.box(Vector3(0.15, 0.16, ir.size.y - 0.15), Vector3(ir.end.x, 0.08, c.y), w.m_stone, false)

## arsanın gerçek bir yola bakan kenarları: [kenar ortası, dışa yön, o kenara bakan evin yaw'ı]
static func _street_sides(r: Rect2, inner: Rect2, xb: Vector2, zb: Vector2) -> Array:
	var out: Array = []
	if absf(r.end.y - inner.end.y) < 0.5 and zb.y < Z1:
		out.append([Vector3(r.get_center().x, 0, r.end.y), Vector3(0, 0, 1), 0.0])
	if absf(r.position.y - inner.position.y) < 0.5 and zb.x > Z0:
		out.append([Vector3(r.get_center().x, 0, r.position.y), Vector3(0, 0, -1), PI])
	if absf(r.end.x - inner.end.x) < 0.5 and xb.y < X1:
		out.append([Vector3(r.end.x, 0, r.get_center().y), Vector3(1, 0, 0), PI * 0.5])
	if absf(r.position.x - inner.position.x) < 0.5 and xb.x > X0:
		out.append([Vector3(r.position.x, 0, r.get_center().y), Vector3(-1, 0, 0), -PI * 0.5])
	if out.is_empty():
		out.append([Vector3(r.get_center().x, 0, r.end.y), Vector3(0, 0, 1), 0.0])
	return out

## bir arsa: köşe kazıkları, bölünmüş adada ara sınır kazıkları, en yakın yola bakan ARSA panosu
static func _plot(w, pid: String, r: Rect2, inner: Rect2, xb: Vector2, zb: Vector2) -> void:
	for p in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		var q: = Vector3(clampf(p.x, inner.position.x + 0.4, inner.end.x - 0.4), 0, clampf(p.y, inner.position.y + 0.4, inner.end.y - 0.4))
		_put(w, "arsa_kazigi", q, 0.0, 60.0)
	# ada içindeki ara sınırlar: 8 m arayla kazık
	if r.end.x < inner.end.x - 1.0:
		var z: = r.position.y + 8.0
		while z < r.end.y - 4.0:
			_put(w, "arsa_kazigi", Vector3(r.end.x, 0, z), 0.0, 60.0)
			z += 8.0
	if r.end.y < inner.end.y - 1.0:
		var x: = r.position.x + 8.0
		while x < r.end.x - 4.0:
			_put(w, "arsa_kazigi", Vector3(x, 0, r.end.y), 0.0, 60.0)
			x += 8.0
	# pano: arsanın gerçek bir yola bakan kenarında (bölge sınırı değil)
	var sides: Array = []
	if absf(r.end.y - inner.end.y) < 0.5 and zb.y < Z1:
		sides.append([Vector3(r.get_center().x, 0, r.end.y - 1.2), 0.0])
	if absf(r.position.y - inner.position.y) < 0.5 and zb.x > Z0:
		sides.append([Vector3(r.get_center().x, 0, r.position.y + 1.2), PI])
	if absf(r.end.x - inner.end.x) < 0.5 and xb.y < X1:
		sides.append([Vector3(r.end.x - 1.2, 0, r.get_center().y), PI * 0.5])
	if absf(r.position.x - inner.position.x) < 0.5 and xb.x > X0:
		sides.append([Vector3(r.position.x + 1.2, 0, r.get_center().y), -PI * 0.5])
	if sides.is_empty():
		sides.append([Vector3(r.get_center().x, 0, r.end.y - 1.2), 0.0])
	var sp: Vector3 = sides[0][0]
	var yaw: float = sides[0][1]
	_put(w, "arsa_levhasi", sp, yaw, 120.0, true)
	var f: = Vector3(sin(yaw), 0, cos(yaw))
	var rt: = Vector3(cos(yaw), 0, -sin(yaw))
	_col(w, Vector3(0.1, 2.0, 0.1), sp + rt * 0.95 + Vector3(0, 1.0, 0), yaw)
	_col(w, Vector3(0.1, 2.0, 0.1), sp - rt * 0.95 + Vector3(0, 1.0, 0), yaw)
	var lp: = sp + f * 0.045
	var l1: Label3D = w.label("ARSA", lp + Vector3(0, 1.97, 0), 22, Color(1, 1, 1), yaw, 0)
	var l2: Label3D = w.label(pid, lp + Vector3(0, 1.62, 0), 46, Color(0.12, 0.14, 0.2), yaw, 0)
	var l3: Label3D = w.label("%d × %d m · İmara açık" % [int(round(r.size.x)), int(round(r.size.y))], lp + Vector3(0, 1.22, 0), 16, Color(0.25, 0.25, 0.3), yaw, 0)
	for l in [l1, l2, l3]:
		l.visibility_range_end = 70.0

## lambalar (karşılıklı, 40 m) ve aralarında ızgaralı ağaçlar
static func _lamps_and_trees(w) -> void:
	for r in XR:
		var x: float = r[0]
		var hw: float = float(r[1]) * 0.5
		var z: = Z0 + 12.0
		while z < Z1 - 6.0:
			if not _near_cross_z(z, SW + 4.0):
				for s in [-1.0, 1.0]:
					_lamp(w, Vector3(x + s * (hw + 0.6), 0.12, z), -s * PI * 0.5)
			var zt: = z + 20.0
			if zt < Z1 - 6.0 and not _near_cross_z(zt, SW + 4.0):
				for s in [-1.0, 1.0]:
					_tree(w, Vector3(x + s * (hw + 1.7), 0.12, zt))
			z += 40.0
	for r in ZR:
		var zz: float = r[0]
		var hw: float = float(r[1]) * 0.5
		var x: = X0 + 12.0
		while x < X1 - 6.0:
			if not _near_cross_x(x, SW + 4.0):
				for s in [-1.0, 1.0]:
					_lamp(w, Vector3(x, 0.12, zz + s * (hw + 0.6)), 0.0 if s < 0.0 else PI)
			var xt: = x + 20.0
			if xt < X1 - 6.0 and not _near_cross_x(xt, SW + 4.0):
				for s in [-1.0, 1.0]:
					_tree(w, Vector3(xt, 0.12, zz + s * (hw + 1.7)))
			x += 40.0

## yaw: lambanın kolu (+z yerel) yola baksın
static func _lamp(w, p: Vector3, yaw: float) -> void:
	_put(w, "sokak_lambasi", p, yaw, 260.0, true)
	_col(w, Vector3(0.3, 6.6, 0.3), p + Vector3(0, 3.3, 0))
	var f: = Vector3(sin(yaw), 0, cos(yaw))
	var l: = SpotLight3D.new()
	l.position = p + f * 1.78 + Vector3(0, 6.9, 0)
	l.rotation = Vector3(-PI * 0.5, 0, 0)
	l.spot_range = 16.0
	l.spot_angle = 62.0
	l.spot_attenuation = 0.8
	l.light_energy = 0.0
	l.light_color = Color(1.0, 0.86, 0.62)
	l.shadow_enabled = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.0
	l.distance_fade_length = 15.0
	w.geo_root.add_child(l)
	w.night_lights.append(l)

static func _tree(w, p: Vector3) -> void:
	_put(w, "agac_izgarasi", p, 0.0, 70.0)
	w.tree(p, 0.85)

## bulvarlarda: bank + çöp kutusu (her ada ortası, iki yan), otobüs durakları (karşılıklı)
static func _avenue_furniture(w) -> void:
	var zs: Array = [Z0] + ZR.map(func(r): return float(r[0])) + [Z1]
	var xs: Array = [X0] + XR.map(func(r): return float(r[0])) + [X1]
	# x 890 bulvarı (z boyunca)
	for j in zs.size() - 1:
		var zm: float = (float(zs[j]) + float(zs[j + 1])) * 0.5
		for s in [-1.0, 1.0]:
			var bx: float = 890.0 + s * (7.0 + SW - 0.55)
			var yaw: float = -s * PI * 0.5
			if j % 2 == 0:
				_bench_bin(w, Vector3(bx, 0.12, zm + 9.0), yaw)
				_bench_bin(w, Vector3(bx, 0.12, zm - 9.0), yaw)
			else:
				_stop(w, Vector3(890.0 + s * (7.0 + SW * 0.5 + 0.2), 0.12, zm), yaw)
	# z −50 bulvarı (x boyunca)
	for i in xs.size() - 1:
		var xm: float = (float(xs[i]) + float(xs[i + 1])) * 0.5
		for s in [-1.0, 1.0]:
			var bz: float = -50.0 + s * (7.0 + SW - 0.55)
			var yaw2: float = 0.0 if s < 0.0 else PI
			if i % 2 == 0:
				_bench_bin(w, Vector3(xm + 9.0, 0.12, bz), yaw2)
				_bench_bin(w, Vector3(xm - 9.0, 0.12, bz), yaw2)
			else:
				_stop(w, Vector3(xm, 0.12, -50.0 + s * (7.0 + SW * 0.5 + 0.2)), yaw2)

static func _bench_bin(w, p: Vector3, yaw: float) -> void:
	_put(w, "kent_banki", p, yaw, 80.0)
	_col(w, Vector3(1.8, 0.5, 0.5), p + Vector3(0, 0.25, 0), yaw)
	var rt: = Vector3(cos(yaw), 0, -sin(yaw))
	_put(w, "cop_kutusu", p + rt * 1.6, yaw, 80.0)
	_col(w, Vector3(0.95, 0.9, 0.4), p + rt * 1.6 + Vector3(0, 0.45, 0), yaw)

## durak: arka cam (−z yerel) kaldırım dışına, açık yüz yola
static func _stop(w, p: Vector3, yaw: float) -> void:
	_put(w, "otobus_duragi", p, yaw, 160.0, true)
	var f: = Vector3(sin(yaw), 0, cos(yaw))
	_col(w, Vector3(4.0, 2.5, 0.12), p - f * 0.7 + Vector3(0, 1.25, 0), yaw)
	_col(w, Vector3(2.4, 0.5, 0.4), p - f * 0.4 + Vector3(0, 0.25, 0), yaw)
	w.label("DURAK", p + f * 0.97 + Vector3(0.5, 2.85, 0).rotated(Vector3.UP, yaw), 22, Color(0.1, 0.1, 0.1), yaw, 0)

## kavşaklar: yangın musluğu (KD köşesi), sokak adı tabelası (GB köşesi), DUR levhaları, bulvar köşelerinde dikmeler
static func _intersections(w) -> void:
	for xr in XR:
		for zr in ZR:
			var cx: float = xr[0]
			var cz: float = zr[0]
			var hx: float = float(xr[1]) * 0.5
			var hz: float = float(zr[1]) * 0.5
			var ne: = Vector3(cx + hx + 0.7, 0.12, cz - hz - 0.7)
			_put(w, "yangin_musluk", ne, 0.0, 70.0)
			_col(w, Vector3(0.3, 0.8, 0.3), ne + Vector3(0, 0.4, 0))
			var sw: = Vector3(cx - hx - 0.6, 0.12, cz + hz + 0.6)
			_put(w, "sokak_tabelasi", sw, 0.0, 90.0)
			_col(w, Vector3(0.12, 3.0, 0.12), sw + Vector3(0, 1.5, 0))
			# levha 1: +x boyunca (z yolunun adı), levha 2: +z boyunca (x yolunun adı); her iki yüz
			for side in [1.0, -1.0]:
				var l1: Label3D = w.label(str(zr[2]), sw + Vector3(0.55, 2.75, 0.02 * side), 15, Color(1, 1, 1), 0.0 if side > 0 else PI, 0)
				var l2: Label3D = w.label(str(xr[2]), sw + Vector3(0.02 * side, 2.45, 0.55), 15, Color(1, 1, 1), PI * 0.5 if side > 0 else -PI * 0.5, 0)
				l1.visibility_range_end = 45.0
				l2.visibility_range_end = 45.0
			var x_av: bool = float(xr[1]) > 12.0
			var z_av: bool = float(zr[1]) > 12.0
			if x_av != z_av:
				# ara yolun bulvara girdiği iki ağız (sağ şeritte)
				if z_av:
					for s in [-1.0, 1.0]:
						var dp: = Vector3(cx + s * (hx + 0.7), 0.12, cz + s * (hz + 2.5))
						_put(w, "dur_levhasi", dp, 0.0 if s > 0 else PI, 80.0)
						w.label("DUR", dp + Vector3(0, 2.5, 0.05 * s), 30, Color(1, 1, 1), 0.0 if s > 0 else PI, 0).visibility_range_end = 50.0
				else:
					for s in [-1.0, 1.0]:
						var dp2: = Vector3(cx + s * (hx + 2.5), 0.12, cz - s * (hz + 0.7))
						var yw: float = PI * 0.5 if s > 0 else -PI * 0.5
						_put(w, "dur_levhasi", dp2, yw, 80.0)
						w.label("DUR", dp2 + Vector3(0.05 * s, 2.5, 0), 30, Color(1, 1, 1), yw, 0).visibility_range_end = 50.0
			if x_av or z_av:
				for sx in [-1.0, 1.0]:
					for sz in [-1.0, 1.0]:
						var c: = Vector3(cx + sx * (hx + 0.45), 0.12, cz + sz * (hz + 0.45))
						for k in 3:
							_put(w, "bollard", c + Vector3(sx * k * 0.9, 0, 0), 0.0, 60.0)
							_put(w, "bollard", c + Vector3(0, 0, sz * (k + 1) * 0.9), 0.0, 60.0)

## bölge sınırı: alçak briket duvar + görünmez yüksek duvar; batıda bağlantı yolu ağzı açık
## v0.84.0: bölge ve Bağlantı Yolu artık denizle çevrili (Sea.build: rıhtım, korkuluk, merdiven). Burada yalnız
## kenar boyunca 6 m'lik sahil yürüyüş yolu ve şehir tarafındaki kapı ağzının kapatılması kalır.
static func _boundary(w) -> void:
	var wall: = Tex.pbr("briket", Vector3(1.4, 1.4, 1.4), null, 1.0)
	var pave: = Tex.pbr("pavement", Vector3(2, 2, 2), null, 0.9)
	var gx0: = X0 - 12.0
	var gx1: = X1 + 12.0
	var gz0: = Z0 - 12.0
	var gz1: = Z1 + 12.0
	w.box(Vector3(gx1 - gx0, 0.08, 6.0), Vector3((gx0 + gx1) * 0.5, 0.04, gz0 + 3.0), pave, false)
	w.box(Vector3(gx1 - gx0, 0.08, 6.0), Vector3((gx0 + gx1) * 0.5, 0.04, gz1 - 3.0), pave, false)
	w.box(Vector3(6.0, 0.08, gz1 - gz0 - 12.0), Vector3(gx0 + 3.0, 0.04, (gz0 + gz1) * 0.5), pave, false)
	w.box(Vector3(6.0, 0.08, gz1 - gz0 - 12.0), Vector3(gx1 - 3.0, 0.04, (gz0 + gz1) * 0.5), pave, false)
	# kapı ağzının iki yanı (x 173 ve güneyde x 173–200 arası kara kısmı)
	w.box(Vector3(0.3, 1.1, 27.0), Vector3(173.0, 0.55, -234.5), wall, false)
	w.box(Vector3(27.0, 1.1, 0.3), Vector3(186.5, 0.55, -248.0), wall, false)
	_col(w, Vector3(1.0, 20.0, 28.0), Vector3(172.5, 10.0, -234.0))
	_col(w, Vector3(27.0, 20.0, 1.0), Vector3(186.5, 10.0, -248.5))


# ====================================================================================================== v0.86.0
## SAHİLKENT girişi: Bağlantı Yolu'nun bölgeye girdiği yerde (x 564) Blender'da modellenen iki kuleli anıtsal kemer
## kapı; kapıdan önce (x 520–548) emniyet kontrol noktası: polis kulübesi, açık bariyerler, şerit ayırıcı koniler,
## hız kesiciler, park etmiş ekip aracı ve trafik polisleri (polisler Sahilkent runtime'ında doğar).
const SK_DIR: = "res://assets/models/sahilkent/"
const GATE_X: = 564.0
const ROAD_Z: = -232.0

static func _sk(nm: String) -> ArrayMesh:
	var k: = "sk_" + nm
	if not _mesh.has(k):
		_mesh[k] = ShopInteriors.glb_mesh(SK_DIR + nm + ".glb")
	return _mesh[k]

static func _sk_put(w, nm: String, p: Vector3, yaw: float, vis: float, shadow: bool = true) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = _sk(nm)
	mi.position = p
	mi.rotation.y = yaw
	mi.visibility_range_end = vis
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.geo_root.add_child(mi)
	return mi

static func _checkpoint(w) -> void:
	# --- anıtsal kapı: modelde genişlik x, yol yönü z → 90° döndürülür (kuleler yolun iki yanında, z −243.5 / −220.5)
	var gate: = _sk_put(w, "sahilkent_kapi", Vector3(GATE_X, 0, ROAD_Z), PI * 0.5, 900.0)
	gate.add_to_group("sahilkent_kapi")
	for s in [-1.0, 1.0]:
		var tz: float = ROAD_Z - s * 11.5
		_col(w, Vector3(4.2, 18.0, 4.2), Vector3(GATE_X, 9.0, tz))
		_col(w, Vector3(1.0, 0.8, 1.6), Vector3(GATE_X - 3.4, 0.4, ROAD_Z - s * 8.3))
		_col(w, Vector3(1.0, 0.8, 1.6), Vector3(GATE_X + 3.4, 0.4, ROAD_Z - s * 8.3))
		# isim panosu (iki yüz): kapının batı ve doğu yüzü
		var face: float = -1.0 if s < 0 else 1.0
		var yaw: float = -PI * 0.5 if face < 0 else PI * 0.5
		w.label("SAHİLKENT", Vector3(GATE_X + face * 1.5, 12.15, ROAD_Z), 150, Color(1.0, 0.86, 0.52), yaw, 12).visibility_range_end = 900.0
		w.label("KIYI EYALETİ · HOŞ GELDİNİZ", Vector3(GATE_X + face * 1.5, 11.35, ROAD_Z), 56, Color(1, 1, 1), yaw, 6).visibility_range_end = 400.0
	# kapı fenerleri ve kule ışıkları (gece)
	for x in [-4.0, 4.0]:
		var lp: = Vector3(GATE_X, 8.6, ROAD_Z + x)
		var ol: = OmniLight3D.new()
		ol.position = lp
		ol.light_color = Color(1.0, 0.85, 0.6)
		ol.light_energy = 0.0
		ol.distance_fade_enabled = true
		ol.distance_fade_begin = 160.0
		ol.omni_range = 14.0
		ol.visible = false
		w.geo_root.add_child(ol)
		w.night_lights.append(ol)
	# --- kontrol noktası (kapıdan önce, batıda)
	var cx: = GATE_X - 24.0
	# polis kulübesi: güney kaldırımın dışında (karada), kapısı yola dönük
	_sk_put(w, "polis_kulubesi", Vector3(cx, 0.0, ROAD_Z - 10.6), 0.0, 220.0)
	_col(w, Vector3(2.8, 3.2, 2.6), Vector3(cx, 1.6, ROAD_Z - 10.6))
	w.label("POLİS", Vector3(cx, 2.68, ROAD_Z - 10.6 + 1.62), 40, Color(1, 1, 1), 0.0, 6).visibility_range_end = 120.0
	w.label("EMNİYET KONTROL NOKTASI", Vector3(cx, 2.68, ROAD_Z - 10.6 - 1.62), 26, Color(1, 1, 1), PI, 5).visibility_range_end = 120.0
	# iki şeritte açık bariyer (gövdeler kaldırımda) + direkler için çarpışma
	for s in [-1.0, 1.0]:
		var bp: = Vector3(cx + 6.0, 0.12, ROAD_Z + s * 6.3)
		_sk_put(w, "bariyer", bp, PI * 0.5 if s > 0 else -PI * 0.5, 160.0)
		_col(w, Vector3(0.5, 1.2, 0.5), bp + Vector3(0, 0.6, 0))
	# şerit ayırıcı koniler (orta çizgi boyunca) + kenar konileri
	var kx: = cx - 14.0
	while kx <= cx + 12.0:
		_sk_put(w, "trafik_konisi", Vector3(kx, 0.06, ROAD_Z), fposmod(kx * 0.37, 0.4), 90.0, false)
		kx += 3.0
	for k in 4:
		_sk_put(w, "trafik_konisi", Vector3(cx - 18.0 + k * 1.2, 0.06, ROAD_Z - 4.4 + k * 0.4), 0.0, 90.0, false)
		_sk_put(w, "trafik_konisi", Vector3(cx - 18.0 + k * 1.2, 0.06, ROAD_Z + 4.4 - k * 0.4), 0.0, 90.0, false)
	# hız kesiciler (iki şerit, kontrol noktasından önce)
	for s in [-1.0, 1.0]:
		_sk_put(w, "kasis", Vector3(cx - 9.0, 0.06, ROAD_Z + s * 2.5), PI * 0.5, 90.0, false)
	# "DUR – KONTROL" uyarı panosu (yol sağında, 60 m önce)
	var wp: = Vector3(cx - 60.0, 0, ROAD_Z + 6.3)
	w.cylinder(0.07, 2.6, wp + Vector3(0, 1.3, 0), Tex.color_mat(Color(0.3, 0.3, 0.32), 0.5, 0.6), true)
	w.box(Vector3(0.06, 1.1, 2.2), wp + Vector3(0, 2.4, 0), Tex.color_mat(Color(0.05, 0.18, 0.5), 0.4), false)
	w.label("YAVAŞLA · POLİS KONTROL", wp + Vector3(-0.05, 2.55, 0), 22, Color(1, 1, 1), -PI * 0.5, 4).visibility_range_end = 90.0
	w.label("Sahilkent girişi 80 m", wp + Vector3(-0.05, 2.2, 0), 16, Color(1, 0.9, 0.5), -PI * 0.5, 3).visibility_range_end = 70.0
	# kontrol noktası ışığı (gece)
	var cl: = OmniLight3D.new()
	cl.position = Vector3(cx, 5.0, ROAD_Z)
	cl.light_color = Color(0.9, 0.95, 1.0)
	cl.light_energy = 0.0
	cl.distance_fade_enabled = true
	cl.distance_fade_begin = 120.0
	cl.omni_range = 18.0
	cl.visible = false
	w.geo_root.add_child(cl)
	w.night_lights.append(cl)
	w.points["sahilkent_kontrol"] = {
		"kulube": Vector3(cx, 0.0, ROAD_Z - 10.6), "arac": [Vector3(cx - 7.0, 0.3, ROAD_Z - 10.2), PI * 0.5],
		"trafik": [[Vector3(cx + 3.0, 0.12, ROAD_Z + 6.0), PI], [Vector3(cx + 3.0, 0.12, ROAD_Z - 6.0), 0.0]],
		"nobetci": [Vector3(cx + 0.2, 0.2, ROAD_Z - 10.2), PI * 0.5]}


## v0.86.3: birinci giriş — şehrin güney kapısından (x 175–185, z −220) denizli Bağlantı Yolu'na çıkış.
## Kıyı Eyaleti sınır kontrolü: polis kulübesi, iki yanda bariyer, kasisler, yol kenarı konileri, ekip aracı.
## Sorgulama (kimlik, nereye gidiyorsun) Sahilkent runtime'ında; iki kontrol noktası da aynı akışı kullanır.
static func _checkpoint_sahil_yolu(w) -> void:
	# v0.89.0: Kıyı Eyaleti sınır kontrolü kaldırıldı. Yerine şehirden denize inen yolun ağzına iki çizgili deniz feneri,
	# aralarında dalga biçimli mavi kemer ve altın çapa ("SAHİL YOLU · Sahilkent'e hoş geldiniz"), çiçekli taş saksılar
	# ve Bağlantı Yolu boyunca palmiye dizisi. Geceleri fenerlerin camı ve kemer altı ışıklanır.
	var rx: = 180.0
	var bz: = -211.5        # şehir içinde, eski duvar açıklığının 10 m kuzeyi (fenerler duvara girmesin)
	var bm: = ShopInteriors.glb_mesh("res://assets/models/bocek/fener_kapi.glb")
	if bm != null:
		var mi: = MeshInstance3D.new()
		mi.mesh = bm
		mi.position = Vector3(rx, 0.0, bz)
		mi.visibility_range_end = 700.0
		w.geo_root.add_child(mi)
	for s in [-1.0, 1.0]:
		_col(w, Vector3(2.5, 8.0, 2.5), Vector3(rx + s * 7.2, 4.0, bz))
	for side in [1.0, -1.0]:
		var zf: float = bz + 0.1 * float(side)
		var ly: float = 0.0 if float(side) > 0.0 else PI
		w.label("SAHİL YOLU", Vector3(rx, 4.62, zf), 64, Color(0.05, 0.22, 0.55), ly, 0).visibility_range_end = 220.0
		w.label("Sahilkent'e hoş geldiniz  ·  Kıyı Eyaleti", Vector3(rx, 4.18, zf), 24, Color(0.85, 0.45, 0.08), ly, 0).visibility_range_end = 120.0
	# fener ışıkları (gece)
	for s in [-1.0, 1.0]:
		var l: = OmniLight3D.new()
		l.position = Vector3(rx + s * 7.2, 7.0, bz)
		l.light_color = Color(1.0, 0.85, 0.5)
		l.light_energy = 0.0
		l.omni_range = 14.0
		l.distance_fade_enabled = true
		l.distance_fade_begin = 160.0
		l.visible = false
		w.geo_root.add_child(l)
		w.night_lights.append(l)
	# çiçekli saksılar (fenerlerin iki yanında) + palmiyeler
	var saksi: = ShopInteriors.glb_mesh("res://assets/models/bocek/cicek_saksi.glb")
	var palm: = ShopInteriors.glb_mesh("res://assets/models/bocek/palmiye.glb")
	for s in [-1.0, 1.0]:
		for dz in [-2.6, 2.6]:
			var sp: = Vector3(rx + s * 9.6, 0.0, bz + dz)
			if saksi:
				w.inst("sy_saksi", saksi, Transform3D(Basis(), sp), 180.0, true, Color.WHITE, 120.0)
			_col(w, Vector3(2.2, 0.8, 2.2), sp + Vector3(0, 0.4, 0))
		var pp: = Vector3(rx + s * 12.2, 0.0, bz)
		if palm:
			w.inst("sy_palm", palm, Transform3D(Basis(Vector3.UP, randf() * TAU), pp), 400.0, true, Color.WHITE, 150.0)
		_col(w, Vector3(0.5, 6.0, 0.5), pp + Vector3(0, 3.0, 0))
	# Bağlantı Yolu palmiye dizisi (yolun kuzey şeridi)
	if palm:
		var x: = 196.0
		var k: = 0
		while x < 532.0:
			var pp2: = Vector3(x, 0.0, -224.2)
			w.inst("sy_palm", palm, Transform3D(Basis(Vector3.UP, float(k) * 2.1).scaled(Vector3.ONE * (0.9 + 0.1 * float(k % 3))), pp2), 400.0, true, Color.WHITE, 150.0)
			_col(w, Vector3(0.5, 6.0, 0.5), pp2 + Vector3(0, 3.0, 0))
			x += 14.0
			k += 1
	# Sahilkent kontrol noktasının sorgu alanı
	var sk: Dictionary = w.points.get("sahilkent_kontrol", {})
	if not sk.is_empty():
		var kc: Vector3 = sk["kulube"]
		sk["alan"] = Rect2(kc.x - 4.0, ROAD_Z - 5.5, 14.0, 11.0)
