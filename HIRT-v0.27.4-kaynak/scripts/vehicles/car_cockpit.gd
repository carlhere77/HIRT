class_name CarCockpit
extends Node3D
## v0.61.0: oyuncunun sürdüğü arabanın canlı gösterge paneli.
## Gövdenin (Govde) çocuğu olarak yalnız oyuncu araçtayken kurulur: ışıklı kadranlar ve dönen ibreler (hız, devir),
## vites göstergesi, dijital hız, orta ekranda saat / pusula / radyo, gece kokpit görünümünde tavan lambası.
## Direksiyon simidi (direksiyonla dönen) Car._build_visual içinde kurulur; geometri ölçüleri buradan gelir.

const DIAL_W: = 0.31
const DIAL_H: = 0.093
const DIAL_R: = DIAL_W * 220.0 / 1600.0
const DIRS: = ["K", "KD", "D", "GD", "G", "GB", "B", "KB"]
const DIRS_EN: = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]

var car: Node3D
var _spd_pivot: Node3D
var _rpm_pivot: Node3D
var _gear_lbl: Label3D
var _kmh_lbl: Label3D
var _scr_lbl: Label3D
## v0.62.0: orta ekranın YouTube denetleyicisi (park hâlindeyken)
var media: VehicleMediaController
var _face_mat: StandardMaterial3D
var _scr_mat: StandardMaterial3D
var _light: OmniLight3D
var _cockpit_view: = false
var _spd_v: = 0.0
var _rpm_v: = 0.0
var _txt_t: = 0.0

static var _wheel_mesh: ArrayMesh
static var _dial_tex: Texture2D

## Kabin ölçüleri (gövde yerel): sürücü direksiyon merkezi "sw", torpido referansı "zd", iç bel yüksekliği "ibelt"
static func geo(model_id: String) -> Dictionary:
	var d: Dictionary = CarModels.def(model_id)
	var L: float = d["L"]
	var W: float = d["W"]
	var cab: Array = d["cabin"]
	var ws: float = cab[0]
	var rf: float = cab[1]
	var rr: float = cab[2]
	var ibelt: float = CarModels._interp(d["belt"], (rf + rr) * 0.5)
	var hip: float = CarModels.seat_hip(d)
	var zd: = - L * 0.5 + (ws + 0.035) * L
	return {"W": W, "L": L, "ibelt": ibelt, "hip": hip, "zd": zd, "roof": float(cab[4]),
		"sw": Vector3( - W * 0.2, minf(ibelt + 0.03, hip + 0.55), zd + 0.3)}

## Direksiyon simidi: kalın deri simit (başparmak tutamakları), iki yan + bir alt kol, kol tuşları,
## hava yastığı göbeği ve tepede kırmızı orta işareti. Yerel Y ekseni simidin dönme ekseni (sürücüye bakar).
static func wheel_mesh() -> ArrayMesh:
	if _wheel_mesh != null:
		return _wheel_mesh
	var k: = Kit.new()
	var leather: = Color(0.035, 0.035, 0.04)
	var spoke: = Color(0.09, 0.09, 0.1)
	k.torus(0.172, 0.019, Vector3.ZERO, [leather, 0.75, 0.0], 40, 10)
	# başparmak tutamakları (saat 9 ve 3)
	for sx in [-1.0, 1.0]:
		k.sphere(0.024, Vector3(sx * 0.165, 0.004, -0.02), [leather, 0.7, 0.0], 10, Vector3(0.8, 0.9, 1.6))
	# yan kollar ve tuş takımları
	for sx in [-1.0, 1.0]:
		k.rbox(Vector3(0.12, 0.016, 0.04), Vector3(sx * 0.1, 0.012, 0.005), spoke, 0.4)
		for b in 2:
			for c in 2:
				k.rbox(Vector3(0.016, 0.006, 0.012), Vector3(sx * (0.075 + c * 0.024), 0.022, -0.006 + b * 0.02), Color(0.16, 0.16, 0.18), 0.4)
		k.box(Vector3(0.05, 0.004, 0.003), Vector3(sx * 0.1, 0.021, 0.026), "chrome")
	# alt kol
	k.rbox(Vector3(0.04, 0.016, 0.13), Vector3(0, 0.012, 0.09), spoke, 0.4)
	k.box(Vector3(0.03, 0.004, 0.08), Vector3(0, 0.021, 0.1), "chrome")
	# hava yastığı göbeği
	k.rbox(Vector3(0.12, 0.04, 0.095), Vector3(0, 0.024, 0.01), Color(0.05, 0.05, 0.055), 0.45)
	k.cyl(0.018, 0.004, Vector3(0, 0.046, 0.005), "chrome", 16)
	# tepe orta işareti (saat 12)
	k.box(Vector3(0.014, 0.041, 0.022), Vector3(0, 0.0, -0.172), [Color(0.75, 0.1, 0.06), 0.5, 0.0])
	_wheel_mesh = k.mesh()
	return _wheel_mesh

func setup(p_car: Node3D) -> void:
	car = p_car
	name = "Kokpit"
	var g: = geo(str(car.get("model_id")))
	var W: float = g["W"]
	var ib: float = g["ibelt"]
	var zd: float = g["zd"]
	if _dial_tex == null:
		_dial_tex = load("res://assets/tex/gosterge.png")
	# --- gösterge kadranı
	var gauge: = Node3D.new()
	gauge.position = Vector3( - W * 0.2, ib + 0.012, zd + 0.205)
	gauge.rotation.x = -0.25
	gauge.scale = Vector3.ONE * 1.15
	add_child(gauge)
	var face: = MeshInstance3D.new()
	var q: = QuadMesh.new()
	q.size = Vector2(DIAL_W, DIAL_H)
	face.mesh = q
	_face_mat = StandardMaterial3D.new()
	_face_mat.albedo_texture = _dial_tex
	_face_mat.emission_enabled = true
	_face_mat.emission_texture = _dial_tex
	_face_mat.emission_energy_multiplier = 0.35
	_face_mat.roughness = 0.4
	face.material_override = _face_mat
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gauge.add_child(face)
	var back: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(DIAL_W + 0.02, DIAL_H + 0.016, 0.01)
	back.mesh = bm
	back.position.z = -0.0055
	back.material_override = _flat(Color(0.02, 0.02, 0.025), 0.5)
	back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gauge.add_child(back)
	var needle_mat: = _flat(Color(1.0, 0.42, 0.08), 0.3)
	needle_mat.emission_enabled = true
	needle_mat.emission = Color(1.0, 0.38, 0.05)
	needle_mat.emission_energy_multiplier = 1.4
	var cap_mat: = _flat(Color(0.75, 0.76, 0.8), 0.2)
	cap_mat.metallic = 0.9
	var pivots: Array = []
	for sx in [-1.0, 1.0]:
		var pv: = Node3D.new()
		pv.position = Vector3(sx * DIAL_W * (0.5 - 380.0 / 1600.0), 0.0, 0.002)
		gauge.add_child(pv)
		var nd: = MeshInstance3D.new()
		var nb: = BoxMesh.new()
		var ln: = DIAL_R * 0.82
		nb.size = Vector3(0.0022, ln, 0.0012)
		nd.mesh = nb
		nd.position.y = ln * 0.5 - 0.004
		nd.material_override = needle_mat
		nd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pv.add_child(nd)
		var cp: = MeshInstance3D.new()
		var cm: = CylinderMesh.new()
		cm.top_radius = 0.0045
		cm.bottom_radius = 0.0045
		cm.height = 0.003
		cm.radial_segments = 14
		cp.mesh = cm
		cp.rotation.x = PI * 0.5
		cp.position.z = 0.001
		cp.material_override = cap_mat
		pv.add_child(cp)
		pivots.append(pv)
	_spd_pivot = pivots[0]
	_rpm_pivot = pivots[1]
	_gear_lbl = _label(Color(0.95, 0.96, 1.0), 64, 0.00022)
	_gear_lbl.position = Vector3(0, DIAL_H * 25.0 / 480.0, 0.002)
	gauge.add_child(_gear_lbl)
	_kmh_lbl = _label(Color(0.5, 0.82, 0.95), 36, 0.00018)
	_kmh_lbl.position = Vector3(0, - DIAL_H * 47.0 / 480.0, 0.002)
	gauge.add_child(_kmh_lbl)
	# kadran üstü güneşlik
	var visor: = MeshInstance3D.new()
	var vb: = BoxMesh.new()
	vb.size = Vector3(0.4, 0.018, 0.075)
	visor.mesh = vb
	visor.position = Vector3( - W * 0.2, ib + 0.078, zd + 0.19)
	visor.rotation.x = 0.1
	visor.material_override = _flat(Color(0.06, 0.06, 0.065), 0.8)
	add_child(visor)
	# --- orta ekran: saat, pusula, radyo
	var scr: = Node3D.new()
	scr.position = Vector3(0, ib + 0.02, zd + 0.2)
	scr.rotation.x = -0.3
	add_child(scr)
	var sm: = MeshInstance3D.new()
	var sq: = QuadMesh.new()
	sq.size = Vector2(0.215, 0.125)
	sm.mesh = sq
	sm.position.z = 0.013
	_scr_mat = _flat(Color(0.03, 0.06, 0.1), 0.2)
	_scr_mat.emission_enabled = true
	_scr_mat.emission = Color(0.05, 0.12, 0.2)
	_scr_mat.emission_energy_multiplier = 0.6
	sm.material_override = _scr_mat
	sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scr.add_child(sm)
	_scr_lbl = _label(Color(0.85, 0.93, 1.0), 40, 0.0003)
	_scr_lbl.position.z = 0.0145
	_scr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scr.add_child(_scr_lbl)
	media = VehicleMediaController.attach(self, car, scr, Vector3(0, 0, 0.016), Vector2(0.215, 0.125))
	# --- tavan lambası (yalnız gece, kokpit görünümünde)
	_light = OmniLight3D.new()
	_light.position = Vector3(0, float(g["roof"]) - 0.12, zd + 0.75)
	_light.omni_range = 1.6
	_light.light_energy = 0.0
	_light.light_color = Color(1.0, 0.9, 0.75)
	_light.shadow_enabled = false
	_light.visible = false
	add_child(_light)
	_refresh_text()

## v0.62.0: video oynarken ekrandaki saat/radyo yazısı gizlenir (oynatıcının önünde öğe olmasın)
func set_screen_text_visible(on: bool) -> void:
	if _scr_lbl != null:
		_scr_lbl.visible = on

func set_view(cockpit: bool) -> void:
	_cockpit_view = cockpit

func _flat(c: Color, rough: float) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func _label(c: Color, fs: int, px: float) -> Label3D:
	var l: = Label3D.new()
	l.modulate = c
	l.font_size = fs
	l.pixel_size = px
	l.outline_size = 0
	l.double_sided = false
	l.shaded = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return l

func _is_night() -> bool:
	var t: float = Game.day_time
	return t < 6.5 or t > 19.0

func _process(delta: float) -> void:
	if car == null or not is_instance_valid(car):
		return
	var spd: float = absf(float(car.get("speed"))) * 3.6
	var rpm01: float = float(car.get("rpm01"))
	var rpm: = 0.8 + rpm01 * 6.0 if spd > 0.5 or absf(float(car.get("last_throttle"))) > 0.05 else 0.85
	_spd_v = lerpf(_spd_v, clampf(spd / 240.0, 0.0, 1.0), minf(1.0, delta * 8.0))
	_rpm_v = lerpf(_rpm_v, clampf(rpm / 8.0, 0.0, 1.0), minf(1.0, delta * 10.0))
	_spd_pivot.rotation.z = deg_to_rad(135.0 - 270.0 * _spd_v)
	_rpm_pivot.rotation.z = deg_to_rad(135.0 - 270.0 * _rpm_v)
	var spd_signed: float = float(car.get("speed"))
	var g: String
	if spd < 0.6 and absf(float(car.get("last_throttle"))) < 0.05:
		g = "P"
	elif spd_signed < -0.3:
		g = "R"
	else:
		g = str(int(car.get("gear")))
	_gear_lbl.text = g
	_kmh_lbl.text = "%d km/h" % int(round(spd))
	var night: = _is_night()
	_face_mat.emission_energy_multiplier = 0.9 if night else 0.35
	_scr_mat.emission_energy_multiplier = 1.0 if night else 0.6
	var want_light: = night and _cockpit_view
	_light.visible = want_light
	_light.light_energy = 0.35 if want_light else 0.0
	_txt_t -= delta
	if _txt_t <= 0.0:
		_txt_t = 0.5
		_refresh_text()

func _refresh_text() -> void:
	if car == null or not is_instance_valid(car):
		return
	var t: float = Game.day_time
	var hh: = int(t) % 24
	var mm: = int((t - floorf(t)) * 60.0)
	var f: Vector3 = - (car as Node3D).global_transform.basis.z
	var deg: = fposmod(rad_to_deg(atan2(f.x, - f.z)), 360.0)
	var di: = int(round(deg / 45.0)) % 8
	var dir: String = DIRS_EN[di] if I18n.is_en() else DIRS[di]
	_scr_lbl.text = "%02d:%02d   %s\n♪ HIRT FM 98.4\n%s" % [hh, mm, dir, str(car.get("display_name"))]
