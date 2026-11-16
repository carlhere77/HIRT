class_name CarParts
extends RefCounted
## v0.53.0: Araç modülleri — Tuncay Modifiye'de takılan dış ve iç parçalar ile performans yükseltmeleri.
## Bütün parçalar aracın kendi ölçülerine (CarModels tanımı: boy, en, bel çizgisi, kabin) göre yerleşir,
## bu yüzden her araç modelinde doğru yerde durur. Ayarlar CarMods.mods() sözlüğünde saklanır.

# ---------------------------------------------------------------- katalog
## dış parçalar: anahtar → [ad, fiyat]
const EXTERIOR: = {
	"lip": ["Ön tampon dudağı (splitter)", 280],
	"skirt": ["Yan marşpiyeller", 320],
	"diffuser": ["Arka difüzör", 300],
	"scoop": ["Kaput hava girişi", 240],
	"vent": ["Havalandırmalı kaput", 260],
}
const SPOILERS: = [["kuyruk", "Bagaj dudağı (ducktail)", 220], ["gt", "GT kanadı", 300], ["yuksek", "Yüksek yarış kanadı", 420]]
const RIMS: = [["silver", "Klasik on kol", 350], ["dark", "Altı kollu spor", 450], ["sport5", "Beş kalın kol", 520], ["mesh", "İnce örgü (mesh)", 600], ["deep", "Derin çanak", 650], ["steel", "Çelik jant + kapak", 150]]
const RIM_COLORS: = [["Gümüş", "d4d6da"], ["Parlak siyah", "141416"], ["Altın", "c8a030"], ["Bronz", "8a5a2a"], ["Beyaz", "eeeeee"], ["Kırmızı", "b01010"], ["Gövde rengi", ""]]
const CALIPER_COLORS: = [["Kırmızı", "c41010"], ["Sarı", "e0b010"], ["Mavi", "1a50c8"], ["Yeşil", "20a040"], ["Siyah", "151515"]]
## iç parçalar
const SEATS: = [["kova_siyah", "Siyah yarış kovası", 500], ["kova_kirmizi", "Kırmızı yarış kovası", 550], ["kova_mavi", "Mavi yarış kovası", 550]]
const TRIMS: = [["kumas", "Lacivert kumaş (fabrika)", 0], ["siyah_deri", "Siyah deri", 400], ["bej_deri", "Bej deri", 450], ["taba_deri", "Taba deri", 450], ["kirmizi_deri", "Kırmızı deri", 500], ["beyaz_deri", "Beyaz deri", 500]]
const CHARMS: = [["nazar", "Nazar boncuğu", 30], ["tespih", "Kehribar tespih", 60], ["cam", "Çam kokusu", 20]]
## performans: anahtar → [ad, [seviye fiyatları], [seviye adları]]
const PERF: = {
	"motor": ["Motor", [600, 1400, 2800], ["Stage 1 yazılım", "Stage 2 (hava filtresi + yazılım)", "Stage 3 (dövme piston, büyük enjektör)"]],
	"turbo": ["Turbo", [1800], ["Turbo kiti + intercooler"]],
	"egzoz": ["Egzoz", [350, 700], ["Spor susturucu (çift çıkış)", "Yarış egzozu (dört çıkış)"]],
	"sanziman": ["Şanzıman", [900], ["Kısa oranlı yarış şanzımanı"]],
	"fren": ["Frenler", [450, 1000], ["Spor balata + delikli disk", "Büyük kaliper yarış freni"]],
	"suspansiyon": ["Süspansiyon", [400, 900], ["Spor yay (3 cm basık)", "Coilover (6 cm basık)"]],
	"lastik": ["Lastikler", [500], ["Yarı slick lastik"]],
}

# ---------------------------------------------------------------- performans hesabı
static func stats(id: String, m: Dictionary) -> Dictionary:
	var d: = CarModels.def(id)
	var vm: float = d["vmax"]
	var ac: float = d["accel"]
	var br: float = d["brake"]
	var st: float = d["steer"]
	var gr: = 1.0
	var mo: = int(m.get("p_motor", 0))
	vm *= [1.0, 1.05, 1.1, 1.16][clampi(mo, 0, 3)]
	ac *= [1.0, 1.08, 1.16, 1.26][clampi(mo, 0, 3)]
	if int(m.get("p_turbo", 0)) > 0:
		vm *= 1.04
		ac *= 1.15
	ac *= [1.0, 1.03, 1.05][clampi(int(m.get("p_egzoz", 0)), 0, 2)]
	if int(m.get("p_sanziman", 0)) > 0:
		ac *= 1.06
	br *= [1.0, 1.2, 1.4][clampi(int(m.get("p_fren", 0)), 0, 2)]
	var su: = clampi(int(m.get("p_suspansiyon", 0)), 0, 2)
	st *= [1.0, 1.06, 1.12][su]
	gr *= [1.0, 1.08, 1.15][su]
	if int(m.get("p_lastik", 0)) > 0:
		gr *= 1.12
		br *= 1.05
	return {"vmax": vm, "accel": ac, "brake": br, "steer": st, "grip": gr}

static func apply_perf(car: Node, m: Dictionary) -> void:
	var s: = stats(str(car.get("model_id")), m)
	car.set("vmax", s["vmax"])
	car.set("accel", s["accel"])
	car.set("brake_force", s["brake"])
	car.set("steer_rate", s["steer"])
	car.set("grip_mult", s["grip"])
	car.set("turbo", int(m.get("p_turbo", 0)) > 0)
	# basıklık: gövde tekerleklere yaklaşır
	var body: Variant = car.get("_body")
	if body is Node3D:
		(body as Node3D).position.y = -[0.0, 0.03, 0.06][clampi(int(m.get("p_suspansiyon", 0)), 0, 2)]

# ---------------------------------------------------------------- malzemeler
static var _mats: Dictionary = {}
static func _m(c: Color, rough: float = 0.5, metal: float = 0.0) -> StandardMaterial3D:
	var k: = "%s_%.2f_%.2f" % [c.to_html(), rough, metal]
	if not _mats.has(k):
		var mm: = StandardMaterial3D.new()
		mm.albedo_color = c
		mm.roughness = rough
		mm.metallic = metal
		_mats[k] = mm
	return _mats[k]

static func _carbon() -> StandardMaterial3D:
	if not _mats.has("carbon"):
		var mm: = StandardMaterial3D.new()
		mm.albedo_texture = CarWraps.texture("karbon", Color(0.09, 0.09, 0.1), Color(0.5, 0.5, 0.55))
		mm.uv1_triplanar = true
		mm.uv1_scale = Vector3(3, 3, 3)
		mm.roughness = 0.25
		mm.metallic = 0.3
		mm.clearcoat_enabled = true
		_mats["carbon"] = mm
	return _mats["carbon"]

static func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func _cyl(parent: Node3D, r: float, h: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, top: float = -1.0) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.bottom_radius = r
	cm.top_radius = r if top < 0.0 else top
	cm.height = h
	cm.radial_segments = 14
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func _sph(parent: Node3D, r: float, pos: Vector3, mat: Material) -> void:
	var mi: = MeshInstance3D.new()
	var sm: = SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 10
	sm.rings = 5
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

## Bir çizgi parçası boyunca silindir (iki nokta arası)
static func _tube(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> void:
	var mid: = (a + b) * 0.5
	var dir: = b - a
	var mi: = _cyl(parent, r, dir.length(), mid, mat)
	var up: = dir.normalized()
	var side: = up.cross(Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	mi.basis = Basis(side, up, side.cross(up))

# ---------------------------------------------------------------- dış parçalar
static func build_exterior(root: Node3D, id: String, m: Dictionary, paint: Material) -> void:
	var d: = CarModels.def(id)
	var L: float = d["L"]
	var cab: Array = d["cabin"]
	var ws: float = cab[0]
	var dark: = _m(Color(0.04, 0.04, 0.045), 0.45)
	var chrome: = _m(Color(0.86, 0.87, 0.9), 0.08, 1.0)
	var kit_mat: Material = _carbon() if str(m.get("kit_mat", "carbon")) == "carbon" else paint
	var zof: = func(t: float) -> float: return -L * 0.5 + t * L
	if bool(m.get("x_lip", false)):
		var st0: Array = CarModels._station(d, 0.03)
		_box(root, Vector3(float(st0[0]) * 1.9, 0.025, 0.2), Vector3(0, float(st0[2]) + 0.015, zof.call(0.0) + 0.06), kit_mat, Vector3(0.05, 0, 0))
		for sx in [-1.0, 1.0]:
			_box(root, Vector3(0.025, 0.06, 0.16), Vector3(sx * float(st0[0]) * 0.95, float(st0[2]) + 0.04, zof.call(0.0) + 0.07), kit_mat)
	if bool(m.get("x_skirt", false)):
		var t0: = (float(d["foh"]) + float(d["wr"]) + 0.08) / L
		var t1: = (float(d["foh"]) + float(d["wb"]) - float(d["wr"]) - 0.08) / L
		var stm: Array = CarModels._station(d, (t0 + t1) * 0.5)
		for sx in [-1.0, 1.0]:
			_box(root, Vector3(0.07, 0.1, (t1 - t0) * L), Vector3(sx * (float(stm[0]) + 0.01), float(stm[2]) + 0.05, zof.call((t0 + t1) * 0.5)), kit_mat)
	if bool(m.get("x_diffuser", false)):
		var st1: Array = CarModels._station(d, 0.985)
		var zr: float = zof.call(1.0) - 0.12
		_box(root, Vector3(float(st1[0]) * 1.5, 0.025, 0.36), Vector3(0, float(st1[2]) + 0.04, zr), kit_mat, Vector3(-0.22, 0, 0))
		for k in 5:
			_box(root, Vector3(0.018, 0.11, 0.34), Vector3((k - 2) * float(st1[0]) * 0.3, float(st1[2]) + 0.07, zr), kit_mat, Vector3(-0.22, 0, 0))
	# kaput: hava girişi ve/veya havalandırma
	var ht: = ws * 0.55
	var hy: float = CarModels._belt_y(d, ht)
	var hy2: float = CarModels._belt_y(d, ht + 0.05)
	var hang: = atan2(hy2 - hy, 0.05 * L)
	if bool(m.get("x_scoop", false)) or int(m.get("p_turbo", 0)) > 0:
		var sc: = _box(root, Vector3(0.56, 0.085, 0.44), Vector3(0, hy + 0.03, zof.call(ht)), paint, Vector3(-hang, 0, 0))
		_box(sc, Vector3(0.46, 0.055, 0.02), Vector3(0, 0.0, -0.225), dark)
	if bool(m.get("x_vent", false)):
		for sx in [-1.0, 1.0]:
			for k in 4:
				_box(root, Vector3(0.26, 0.012, 0.025), Vector3(sx * 0.32, CarModels._belt_y(d, ws * 0.72) + 0.012, zof.call(ws * 0.62) + k * 0.06), dark, Vector3(-hang - 0.3, 0, 0))
	# turbo: ön tamponun arkasında intercooler
	if int(m.get("p_turbo", 0)) > 0:
		var st2: Array = CarModels._station(d, 0.015)
		var ic: = _box(root, Vector3(float(st2[0]) * 1.05, 0.15, 0.05), Vector3(0, float(st2[2]) + 0.24, zof.call(0.0) + 0.06), _m(Color(0.62, 0.64, 0.68), 0.3, 0.8))
		for k in 6:
			_box(ic, Vector3(float(st2[0]) * 1.0, 0.008, 0.055), Vector3(0, -0.06 + k * 0.024, 0), dark)
	# egzoz uçları
	var ex: = int(m.get("p_egzoz", 0))
	if ex > 0:
		var st3: Array = CarModels._station(d, 0.99)
		var ey: float = float(st3[2]) + 0.09
		var ez: float = zof.call(1.0) + 0.02
		var xs: Array = [float(st3[0]) * 0.55] if ex == 1 else [float(st3[0]) * 0.5, float(st3[0]) * 0.5 + 0.12]
		for sx in [-1.0, 1.0]:
			for x in xs:
				_cyl(root, 0.048, 0.14, Vector3(sx * float(x), ey, ez), chrome, Vector3(PI * 0.5, 0, 0))
				_cyl(root, 0.036, 0.141, Vector3(sx * float(x), ey, ez), dark, Vector3(PI * 0.5, 0, 0))
	# spoyler tipleri
	if bool(m.get("spoiler", false)):
		var spc: Material = _m(Color.html(str(m.get("spoiler_col", "111111"))), 0.4) if str(m.get("spoiler_col", "")) != "carbon" else _carbon()
		var typ: = str(m.get("spoiler_type", "gt"))
		var W: float = d["W"]
		var ty: float = CarModels._belt_y(d, 0.97)
		var tz: float = zof.call(0.97)
		match typ:
			"kuyruk":
				_box(root, Vector3(W * 0.78, 0.035, 0.16), Vector3(0, ty + 0.03, tz - 0.02), spc, Vector3(0.35, 0, 0))
			"yuksek":
				var sy: = ty + 0.42
				_box(root, Vector3(W * 0.92, 0.035, 0.3), Vector3(0, sy, tz - 0.05), spc, Vector3(0.12, 0, 0))
				for sx in [-1.0, 1.0]:
					_box(root, Vector3(0.04, 0.44, 0.1), Vector3(sx * W * 0.28, ty + 0.2, tz - 0.05), spc, Vector3(-0.15, 0, 0))
					_box(root, Vector3(0.025, 0.16, 0.36), Vector3(sx * W * 0.46, sy + 0.04, tz - 0.05), spc)
			_:
				var sy2: = ty + 0.22
				_box(root, Vector3(W * 0.82, 0.04, 0.32), Vector3(0, sy2, tz - 0.05), spc, Vector3(0.08, 0, 0))
				for sx in [-1.0, 1.0]:
					_box(root, Vector3(0.05, 0.22, 0.08), Vector3(sx * W * 0.3, sy2 - 0.11, tz - 0.05), spc)
					_box(root, Vector3(0.03, 0.14, 0.34), Vector3(sx * W * 0.41, sy2 + 0.02, tz - 0.05), spc)

# ---------------------------------------------------------------- iç parçalar
static func build_interior(root: Node3D, id: String, m: Dictionary) -> void:
	var d: = CarModels.def(id)
	var L: float = d["L"]
	var W: float = d["W"]
	var cab: Array = d["cabin"]
	var roof: float = cab[4]
	var hip: float = CarModels.seat_hip(d)
	var sp: Dictionary = CarModels.seat_points(id)
	var seats: Array = sp["seats"]
	var ihw: = W * 0.5 * float(cab[5]) * 0.86
	var ibelt: float = CarModels._interp(d["belt"], (float(cab[1]) + float(cab[2])) * 0.5)
	var zof: = func(t: float) -> float: return -L * 0.5 + t * L
	# yarış kovası koltuklar (ön iki koltuk)
	var seat_k: = str(m.get("i_seat", ""))
	if seat_k != "":
		var col: Color = {"kova_siyah": Color(0.08, 0.08, 0.09), "kova_kirmizi": Color(0.62, 0.06, 0.06), "kova_mavi": Color(0.08, 0.2, 0.6)}.get(seat_k, Color(0.1, 0.1, 0.1))
		var sm: = _m(col, 0.6)
		var belt_m: = _m(Color(0.8, 0.1, 0.08) if seat_k != "kova_kirmizi" else Color(0.08, 0.08, 0.08), 0.7)
		for i in mini(2, seats.size()):
			var s: Vector3 = seats[i]
			var zs: = s.z + 0.22
			var bk: = Node3D.new()
			bk.position = Vector3(s.x, hip, zs)
			bk.rotation.x = -0.18
			root.add_child(bk)
			_box(root, Vector3(0.5, 0.12, 0.54), Vector3(s.x, hip - 0.02, zs - 0.28), sm)
			_box(bk, Vector3(0.5, 0.8, 0.13), Vector3(0, 0.38, 0.01), sm)
			for sx in [-1.0, 1.0]:
				_box(bk, Vector3(0.07, 0.5, 0.2), Vector3(sx * 0.25, 0.3, -0.04), sm, Vector3(0, sx * 0.25, 0))
				_box(root, Vector3(0.07, 0.1, 0.46), Vector3(s.x + sx * 0.25, hip + 0.04, zs - 0.28), sm)
				_box(bk, Vector3(0.05, 0.62, 0.015), Vector3(sx * 0.09, 0.42, -0.06), belt_m)   # kemer
			_box(bk, Vector3(0.12, 0.05, 0.02), Vector3(0, 0.72, -0.06), _m(Color(0.02, 0.02, 0.02), 0.5))   # kemer deliği
	# spor direksiyon
	if bool(m.get("i_wheel", false)):
		var zd: float = zof.call(float(cab[0]) + 0.035)
		var sw: = Vector3(-W * 0.2, minf(ibelt + 0.03, hip + 0.55), zd + 0.3)
		var wn: = Node3D.new()
		wn.position = sw
		wn.rotation = Vector3(PI * 0.5 - 0.45, 0, 0)
		root.add_child(wn)
		var tor: = MeshInstance3D.new()
		var tm: = TorusMesh.new()
		tm.inner_radius = 0.15
		tm.outer_radius = 0.2
		tm.rings = 24
		tm.ring_segments = 8
		tor.mesh = tm
		tor.material_override = _m(Color(0.06, 0.06, 0.06), 0.65)
		wn.add_child(tor)
		_box(wn, Vector3(0.03, 0.02, 0.05), Vector3(0, 0, -0.176), _m(Color(0.85, 0.08, 0.06), 0.5))   # üst işaret
		_box(wn, Vector3(0.24, 0.03, 0.05), Vector3(0, -0.005, 0.03), _carbon())
	# ambiyans LED
	if str(m.get("i_led", "")) != "":
		var lc: = Color.html(str(m["i_led"]))
		var em: = Tex.emissive_mat(lc, 2.2)
		var z0: float = zof.call(float(cab[1]))
		var z1: float = zof.call(float(cab[2]))
		for sx in [-1.0, 1.0]:
			_box(root, Vector3(0.012, 0.012, z1 - z0), Vector3(sx * (ihw - 0.02), ibelt - 0.05, (z0 + z1) * 0.5), em)
		var ol: = OmniLight3D.new()
		ol.light_color = lc
		ol.light_energy = 0.7
		ol.omni_range = 1.5
		ol.shadow_enabled = false
		ol.position = Vector3(0, hip - 0.1, (z0 + z1) * 0.5)
		root.add_child(ol)
	# dikiz süsü (ön cam tepesinden sarkar)
	var ch: = str(m.get("i_charm", ""))
	if ch != "":
		var cz: float = zof.call(float(cab[1])) + 0.2
		var top: = Vector3(0, roof - 0.07, cz)
		var cord: = _m(Color(0.9, 0.85, 0.7), 0.8)
		_cyl(root, 0.003, 0.14, top - Vector3(0, 0.07, 0), cord)
		var hp: = top - Vector3(0, 0.16, 0)
		match ch:
			"nazar":
				var face: = Vector3(PI * 0.5, 0, 0)
				_cyl(root, 0.038, 0.012, hp, _m(Color(0.05, 0.25, 0.75), 0.15), face)
				_cyl(root, 0.025, 0.014, hp + Vector3(0, 0, 0.001), _m(Color(0.96, 0.96, 0.96), 0.15), face)
				_cyl(root, 0.016, 0.016, hp + Vector3(0, 0, 0.002), _m(Color(0.35, 0.7, 0.95), 0.15), face)
				_cyl(root, 0.008, 0.018, hp + Vector3(0, 0, 0.003), _m(Color(0.02, 0.02, 0.03), 0.15), face)
			"tespih":
				var am: = _m(Color(0.85, 0.5, 0.1), 0.2)
				for k in 17:
					var a: = TAU * k / 17.0
					_sph(root, 0.008, hp + Vector3(sin(a) * 0.045, -0.045 + cos(a) * 0.045, 0), am)
				_cyl(root, 0.006, 0.04, hp + Vector3(0, -0.11, 0), _m(Color(0.5, 0.1, 0.1), 0.8), Vector3.ZERO, 0.002)
			"cam":
				var gm: = _m(Color(0.1, 0.5, 0.2), 0.8)
				for k in 3:
					_box(root, Vector3(0.07 - k * 0.018, 0.035, 0.004), hp + Vector3(0, -0.04 + k * 0.03, 0), gm)
				_box(root, Vector3(0.012, 0.03, 0.004), hp + Vector3(0, -0.075, 0), _m(Color(0.4, 0.25, 0.1), 0.8))
	# rollbar (koruma kafesi)
	if bool(m.get("i_cage", false)) and seats.size() > 0:
		var cm: = _m(Color(0.75, 0.76, 0.78), 0.3, 0.9)
		var zb: float = float((seats[0] as Vector3).z) + 0.42
		var xh: = ihw - 0.05
		var ytop: = roof - 0.09
		for sx in [-1.0, 1.0]:
			_tube(root, Vector3(sx * xh, hip - 0.12, zb), Vector3(sx * xh, ytop, zb), 0.022, cm)
			_tube(root, Vector3(sx * xh, ytop, zb), Vector3(sx * xh * 0.9, hip, zb + 0.8), 0.02, cm)
		_tube(root, Vector3(-xh, ytop, zb), Vector3(xh, ytop, zb), 0.022, cm)
		_tube(root, Vector3(-xh, hip - 0.05, zb), Vector3(xh, ytop, zb), 0.02, cm)

# ---------------------------------------------------------------- jant ve kaliper
static func apply_wheels(car: Node, m: Dictionary) -> void:
	var spins: Array = car.get("_wheel_spin")
	if spins == null or CarModels.def(str(car.get("model_id"))).has("glb"):
		return   # hazır modelin kendi jantı
	var id: = str(car.get("model_id"))
	var style: = str(m.get("rim", ""))
	var mesh: ArrayMesh = CarModels.wheel_mesh(id, style)
	var rim_m: Material = null
	if m.has("rim_col"):
		var rc: = str(m["rim_col"])
		var c: Color = (car.get("body_color") as Color) if rc == "" else Color.html(rc)
		rim_m = _m(c, 0.22, 0.75)
	var cal_m: Material = null
	if m.has("caliper_col"):
		cal_m = _m(Color.html(str(m["caliper_col"])), 0.35, 0.1)
	for e in spins:
		var w: MeshInstance3D = e[0]
		if not is_instance_valid(w):
			continue
		w.mesh = mesh
		w.set_surface_override_material(1, rim_m)
		w.set_surface_override_material(4, cal_m)
