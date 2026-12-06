class_name Lunapark
extends Node
## v0.91.0: HIRT LUNAPARK çalışma zamanı — binilebilir aletler, ziyaretçiler, ses ve ışık.
##
## BİNME AKIŞI (bütün aletler): oyuncu biniş noktasına yaklaşır → "[E] Bin: …" → oyuncunun kontrolü güvenle kapanır
## (frozen, çarpışma kapalı, işlem durur) → görsel model aletin içindeki SeatAnchor düğümüne 0.45 sn'lik geçişle taşınır
## ve oturma pozuna geçer. SeatAnchor'lar Blender'da hareketli parçaya bağlanmış boş nesnelerdir: alet dönerken/
## sallanırken oyuncu koltuktan kopmaz, dünya koordinatında kaymaz → kamera koltuğu izler → "[E] İn" ile aletin güvenli
## iniş noktasına bırakılır, kontrol (çarpışma katmanları dahil) tamamen geri yüklenir.
## Koltuk doluluğu tek tablodan (occ) izlenir: oyuncu ya da ziyaretçi; aynı koltuğa ikinci kişi oturamaz.
##
## ANİMASYONLAR: GLB içindeki AnimationPlayer animasyonları (FerrisWheel_Rotate, Carousel_Rotate, Carousel_Horses,
## PirateShip_Swing, SwingRide_Rotate, SwingRide_Chairs, BumperCars_Drive, BumperCars_Collision, Park_Decoration) döngüye
## alınır; bir aletin birden çok animasyonu aynı anda ikincil AnimationPlayer'larla oynar. Hız: speed_scale (HIZ tablosu).
## Godot'ta üretilenler (LunaparkFX): FerrisWheel_Lights, Park_Lights, MiniCoaster_Ride.

const DEF: = {
	"dolap": {"ad": "Dev Dönme Dolap", "anims": ["FerrisWheel_Rotate"], "board": Vector3(0, 0, 4.2), "exit": Vector3(1.8, 0, 4.6),
		"pick": "lowest", "pose": "sit_bar", "ses": "dolap_mekanik", "ses_db": -6.0, "zoom": 3.0, "cam_h": 1.6, "cam_dir": Vector3(0, 0, -1),
		"ring": {"rect": Vector2(5.4, 4.2)}, "ic": true},
	"atli": {"ad": "Atlı Karınca", "anims": ["Carousel_Rotate", "Carousel_Horses"], "board": Vector3(0, 0, 9.9), "exit": Vector3(0.9, 0, 10.4),
		"pick": "near", "pose": "atli", "ses": "atli_muzik", "ses_db": -4.0, "zoom": 0.4, "cam_h": 0.9, "cam_dir": "merkez",
		"ring": {"r": 9.9}},
	"korsan": {"ad": "Korsan Gemisi", "anims": ["PirateShip_Swing"], "board": Vector3(0, 0, 5.8), "exit": Vector3(1.4, 0, 6.2),
		"pick": "near", "pose": "sit", "ses": "korsan_mekanik", "ses_db": -4.0, "zoom": 4.0, "cam_h": 1.4, "cam_dir": Vector3(0, 0, -1),
		"ring": {"rect": Vector2(9.4, 5.9)}},
	"salincak": {"ad": "Zincirli Salıncak", "anims": ["SwingRide_Rotate", "SwingRide_Chairs"], "board": Vector3(0, 0, 7.9), "exit": Vector3(1.2, 0, 8.3),
		"pick": "near", "pose": "sit", "ses": "salincak", "ses_db": -6.0, "zoom": 2.0, "cam_h": 1.3, "cam_dir": "merkez",
		"ring": {"r": 7.9}},
	"tren": {"ad": "Mini Hız Treni — Deniz Ejderi", "anims": [], "board": Vector3(-26.8, 0, 11.6), "exit": Vector3(-27.6, 0, 12.4),
		"pick": "near", "pose": "sit", "ses": "", "ses_db": 0.0, "zoom": 2.0,
		"ring": {"line": [Vector3(-28.3, 0, -7.0), Vector3(-28.3, 0, 14.0)]}},
	"carpisan": {"ad": "Çarpışan Arabalar", "anims": [], "board": Vector3(0, 0, 12.6), "exit": Vector3(1.6, 0, 13.2),
		"pick": "near", "pose": "drive", "ses": "", "ses_db": 0.0, "zoom": 1.5, "cam_dir": "ileri",
		"ring": {"rect": Vector2(16.2, 11.4)}},
}
const RING_ARA: = 3.0     # v0.91.1: biniş noktaları aletin çevresinde bu aralıkla dizilir (her yanından binilir)
const RING_R: = 2.4
const HIZ: = {"dolap": 1.0, "atli": 1.0, "korsan": 1.0, "salincak": 1.0}
const TREN_SURE: = 44.0
const TREN_BEKLE: = 8.0
const TREN_ARA: = 2.15
const CAR_R: = 1.0

var main: Node
var rides: = {}          # id → {node, ap, aps, seats: [Node3D]}
var occ: = {}            # SeatAnchor → binen (Node)
var riding: = {}         # oyuncu binmişse: {id, seat, home, xf, layer, mask, zoom}
var fx: AnimationPlayer
var dolap_isik_faz: = 0.0
var park_isik_faz: = 0.0
var tren_ilerleme: = 0.0
var _night_k: = 0.0
var _led_chase: = {}     # alet ampulleri → grup (kovalayan)
var _led_steady: Array = []   # lambalar (sabit)
var _near: = false
# tren
var _path: Path3D
var _curve_len: = 0.0
var _tren_d0: = 16.0
var _cars: Array = []    # PathFollow3D
var _tren_bekleyen: = false
var _tren_ses: AudioStreamPlayer3D
# çarpışan arabalar
var bumper: Array = []   # {node, ap, pos: Vector2, yaw, v: Vector2, npc, target, t, seat, hit_t}
var _arena_c: = Vector3.ZERO
var _bump_player: Dictionary = {}
var _bump_ses: AudioStreamPlayer3D
# ziyaretçiler
var visitors: Array = []
var _graph: Dictionary = {}
var _gnodes: Array = []
var _rng: = RandomNumberGenerator.new()
var _sounds: Array = []
var _lights: Array = []
var _hit_stream: AudioStream = null

# ===================================================================================================== kurulum
func setup(m: Node) -> void:
	main = m
	_rng.seed = 9191
	var lp: Dictionary = main.world.points.get("lunapark", {})
	var nodes: Dictionary = lp.get("rides", {})
	for id in nodes:
		var n: Node3D = nodes[id]
		var ap: AnimationPlayer = n.find_child("AnimationPlayer", true, false)
		var r: = {"node": n, "ap": ap, "aps": [], "seats": []}
		if DEF.has(id):
			var d: Dictionary = DEF[id]
			_start_anims(r, d["anims"], HIZ.get(id, 1.0))
			for s in n.find_children("SeatAnchor_*", "", true, false):
				r["seats"].append(s)
			r["board_pts"] = _make_board_points(id, n)
			if str(d["ses"]) != "":
				_sound(n, str(d["ses"]), Vector3(0, 3, 0), float(d["ses_db"]), 70.0)
			_collect_leds(n, true)
		elif id == "giris":
			_start_anims(r, ["Park_Decoration"], 1.0)
			_collect_leds(n, true)
		rides[id] = r
	for bn in lp.get("balloons", []):
		var bap: AnimationPlayer = (bn as Node).find_child("AnimationPlayer", true, false)
		if bap and bap.has_animation("Park_Decoration"):
			bap.get_animation("Park_Decoration").loop_mode = Animation.LOOP_LINEAR
			bap.play("Park_Decoration")
			bap.seek(_rng.randf() * 6.0, true)
	for st in lp.get("stands", {}).values():
		_collect_leds(st, false)
	_collect_lamps()
	_lights = lp.get("lights", [])
	if rides.has("tren"):
		_setup_train()
	if rides.has("carpisan"):
		_setup_bumper()
	var stands: Dictionary = lp.get("stands", {})
	if stands.has("pamuk_seker"):
		_sound(stands["pamuk_seker"], "pamuk_seker", Vector3(0, 1.2, 0), -10.0, 18.0)
	_sound(main.world.geo_root, "dalga", Vector3(850, 0, -472), -6.0, 70.0)
	_sound(main.world.geo_root, "dalga", Vector3(935, 0, -472), -6.0, 70.0)
	_sound(main.world.geo_root, "ambiyans", Vector3(890, 2, -405), -8.0, 110.0)
	_build_fx()
	_build_graph()
	_spawn_visitors()

## v0.91.1: aletin çevresine (daire / dikdörtgen / peron çizgisi) RING_ARA aralıkla biniş noktaları dizer; iskele dışına
## ya da bir çarpışma kutusunun içine düşenler atlanır. Oyuncu aletin hangi yanında olursa olsun "[E] Bin" çıkar.
func _make_board_points(id: String, n: Node3D) -> Array:
	var d: Dictionary = DEF[id]
	var ring: Dictionary = d.get("ring", {})
	var loc: Array = []
	if ring.has("r"):
		var rr: float = ring["r"]
		var k: = maxi(8, int(ceil(TAU * rr / RING_ARA)))
		for i in k:
			var a: = TAU * i / k
			loc.append(Vector3(sin(a) * rr, 0, cos(a) * rr))
	elif ring.has("rect"):
		var h: Vector2 = ring["rect"]
		var corners: = [Vector3(-h.x, 0, h.y), Vector3(h.x, 0, h.y), Vector3(h.x, 0, -h.y), Vector3(-h.x, 0, -h.y)]
		for i in 4:
			var a: Vector3 = corners[i]
			var b: Vector3 = corners[(i + 1) % 4]
			var k: = maxi(1, int(ceil(a.distance_to(b) / RING_ARA)))
			for j in k:
				loc.append(a.lerp(b, float(j) / k))
	elif ring.has("line"):
		var a: Vector3 = ring["line"][0]
		var b: Vector3 = ring["line"][1]
		var k: = maxi(1, int(ceil(a.distance_to(b) / RING_ARA)))
		for j in k + 1:
			loc.append(a.lerp(b, float(j) / k))
	for e in ring.get("also", []):
		loc.append(e)
	if loc.is_empty():
		loc.append(d["board"])
	var out: Array = []
	for lp in loc:
		var g: Vector3 = n.to_global(lp)
		g.y = LunaparkBuilder.Y
		if not _walkable(g):
			continue
		Interactable.create(main, g + Vector3(0, 0.9, 0), RING_R, "Bin: %s" % d["ad"], "lp_bin", id)
		out.append(g)
	return out

## iskelenin içinde ve hiçbir alet/stand çarpışma kutusunun içinde değil
func _walkable(g: Vector3) -> bool:
	if g.x < LunaparkBuilder.X0 + 1.0 or g.x > LunaparkBuilder.X1 - 1.0 or g.z < LunaparkBuilder.Z0 + 1.0 or g.z > LunaparkBuilder.Z1 - 1.5:
		return false
	var lp: Dictionary = main.world.points.get("lunapark", {})
	var nodes: Dictionary = lp.get("rides", {})
	for rid in LunaparkBuilder.RIDE_COL:
		if not nodes.has(rid):
			continue
		var rn: Node3D = nodes[rid]
		var l: = rn.to_local(g)
		for c in LunaparkBuilder.RIDE_COL[rid]:
			var sz: Vector3 = c[0]
			var ce: Vector3 = c[1]
			if absf(l.x - ce.x) < sz.x * 0.5 + 0.45 and absf(l.z - ce.z) < sz.z * 0.5 + 0.45 and sz.y > 0.5:
				return false
	for st in LunaparkBuilder.STANDS:
		var sp: Vector3 = st[1]
		var l2: = (g - sp).rotated(Vector3.UP, - float(st[2]))
		var s2: Vector3 = st[3]
		var c2: Vector3 = st[4]
		if absf(l2.x - c2.x) < s2.x * 0.5 + 0.4 and absf(l2.z - c2.z) < s2.z * 0.5 + 0.4:
			return false
	return true

## glTF (NLA izleri) dışa aktarımı her animasyona diğer animasyonların nesnelerini de dinlenme pozuyla yazar; aynı anda
## oynayan iki animasyon birbirini sıfırlamasın diye hiç değişmeyen (sabit) iz'ler çıkarılır.
static func _strip_static(a: Animation) -> void:
	for t in range(a.get_track_count() - 1, -1, -1):
		var n: = a.track_get_key_count(t)
		if n < 2:
			continue
		var v0: Variant = a.track_get_key_value(t, 0)
		var same: = true
		for k in range(1, n):
			var v: Variant = a.track_get_key_value(t, k)
			if v is Vector3 and v0 is Vector3:
				if (v as Vector3).distance_to(v0) > 0.0005:
					same = false
					break
			elif v is Quaternion and v0 is Quaternion:
				if absf((v as Quaternion).dot(v0)) < 0.99999:
					same = false
					break
			elif v != v0:
				same = false
				break
		if same:
			a.remove_track(t)

## her animasyonun sürmesi gereken düğümler (yol sonu tam ad ya da önek*)
const ANIM_NODES: = {"Carousel_Rotate": "Platform", "Carousel_Horses": "Horse_*", "SwingRide_Rotate": "Top", "SwingRide_Chairs": "Chair_*"}
static func _keep_tracks(a: Animation, an: String) -> void:
	if not ANIM_NODES.has(an):
		_strip_static(a)
		return
	var want: String = ANIM_NODES[an]
	for t in range(a.get_track_count() - 1, -1, -1):
		var nm: = str(a.track_get_path(t)).get_slice(":", 0).get_file()
		var ok: = nm.begins_with(want.trim_suffix("*")) if want.ends_with("*") else nm == want
		if not ok:
			a.remove_track(t)

func _start_anims(r: Dictionary, names: Array, speed: float) -> void:
	var ap: AnimationPlayer = r["ap"]
	if ap == null:
		return
	ap.speed_scale = speed
	var first: = true
	if names.size() > 1:
		for an in names:
			if ap.has_animation(an):
				_keep_tracks(ap.get_animation(an), str(an))
	for an in names:
		if not ap.has_animation(an):
			continue
		ap.get_animation(an).loop_mode = Animation.LOOP_LINEAR
		if first:
			ap.play(an)
			first = false
		else:
			var p2: = AnimationPlayer.new()
			p2.name = "AP_" + str(an)
			ap.get_parent().add_child(p2)
			p2.root_node = ap.root_node
			p2.add_animation_library("", ap.get_animation_library(""))
			p2.speed_scale = speed
			p2.play(an)
			(r["aps"] as Array).append(p2)

func _collect_leds(n: Node, chase: bool) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m3: MeshInstance3D = mi
		if m3.mesh == null:
			continue
		for si in m3.mesh.get_surface_count():
			var mat: Material = m3.mesh.surface_get_material(si)
			if mat is StandardMaterial3D and (mat.resource_name.begins_with("lp_led") or mat.resource_name.begins_with("lp_neon")):
				(mat as StandardMaterial3D).emission_enabled = true
				if chase:
					if not _led_chase.has(mat):
						var g: = 0
						if mat.resource_name.ends_with("mavi"):
							g = 1
						elif mat.resource_name.ends_with("sicak") or mat.resource_name.ends_with("sari"):
							g = 2
						_led_chase[mat] = g
				elif not mat in _led_steady:
					_led_steady.append(mat)

func _collect_lamps() -> void:
	# lamba / saksı / balon gibi dekorlar geo_root altında doğrudan; lamba ampulleri sabit yanar
	for c in main.world.geo_root.get_children():
		if c is Node3D and str(c.name).begins_with("lamba"):
			_collect_leds(c, false)

func _sound(parent: Node, nm: String, local_pos: Vector3, db: float, maxd: float) -> AudioStreamPlayer3D:
	var path: = "res://assets/ses/lunapark/%s.wav" % nm
	if not ResourceLoader.exists(path):
		return null
	var st: AudioStream = load(path)
	if st is AudioStreamWAV:
		var w: AudioStreamWAV = st
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)
	var p: = AudioStreamPlayer3D.new()
	p.stream = st
	p.volume_db = db
	p.unit_size = 6.0
	p.max_distance = maxd
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p.bus = "Master"
	p.position = local_pos
	parent.add_child(p)
	_sounds.append(p)
	return p

## LunaparkFX: adlandırılmış ışık animasyonları + MiniCoaster_Ride (döngülü; hız = speed_scale)
func _build_fx() -> void:
	var lib: = AnimationLibrary.new()
	for spec in [["FerrisWheel_Lights", "dolap_isik_faz", 1.5], ["Park_Lights", "park_isik_faz", 4.0]]:
		var a: = Animation.new()
		a.length = spec[2]
		a.loop_mode = Animation.LOOP_LINEAR
		var t: = a.add_track(Animation.TYPE_VALUE)
		a.track_set_path(t, NodePath(".:" + str(spec[1])))
		a.track_insert_key(t, 0.0, 0.0)
		a.track_insert_key(t, spec[2], 1.0)
		lib.add_animation(spec[0], a)
	if _curve_len > 0.0:
		var a2: = Animation.new()
		a2.length = TREN_SURE
		a2.loop_mode = Animation.LOOP_LINEAR
		var t2: = a2.add_track(Animation.TYPE_VALUE)
		a2.track_set_path(t2, NodePath(".:tren_ilerleme"))
		a2.value_track_set_update_mode(t2, Animation.UPDATE_CONTINUOUS)
		var run: = TREN_SURE - TREN_BEKLE - 4.0
		var k: = 0.0
		while k <= TREN_SURE + 0.001:
			var d: = _tren_d0
			if k > TREN_BEKLE and k < TREN_BEKLE + run:
				var u: = (k - TREN_BEKLE) / run
				d = _tren_d0 + _curve_len * (u * u * u * (u * (u * 6.0 - 15.0) + 10.0))
			elif k >= TREN_BEKLE + run:
				d = _tren_d0 + _curve_len
			a2.track_insert_key(t2, k, d)
			k += 0.5
		lib.add_animation("MiniCoaster_Ride", a2)
	var names: = lib.get_animation_list()
	for an in names:
		var p: = AnimationPlayer.new()
		p.name = "LunaparkFX_" + str(an)
		add_child(p)
		p.add_animation_library("", lib)
		p.root_node = NodePath("..")
		p.play(an)
		if an == "MiniCoaster_Ride":
			fx = p

# ===================================================================================================== tren
func _setup_train() -> void:
	var n: Node3D = rides["tren"]["node"]
	var f: = FileAccess.open("res://assets/models/lunapark/mini_coaster_ray.json", FileAccess.READ)
	if f == null:
		return
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var pts: Array = d.get("noktalar", [])
	var cv: = Curve3D.new()
	cv.bake_interval = 0.25
	for p in pts:
		cv.add_point(Vector3(p[0], p[1], p[2]))
	cv.add_point(Vector3(pts[0][0], pts[0][1], pts[0][2]))
	_path = Path3D.new()
	_path.name = "TrenYolu"
	_path.curve = cv
	n.add_child(_path)
	_curve_len = cv.get_baked_length()
	var seats: Array = []
	for i in 4:
		var pf: = PathFollow3D.new()
		pf.loop = true
		pf.rotation_mode = PathFollow3D.ROTATION_ORIENTED
		pf.cubic_interp = true
		_path.add_child(pf)
		var car: Node3D = LunaparkBuilder.scene("coaster_car_head" if i == 0 else "coaster_car").instantiate()
		pf.add_child(car)
		for mi in car.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).visibility_range_end = 220.0
		_cars.append(pf)
		for s in car.find_children("SeatAnchor_*", "", true, false):
			seats.append(s)
	rides["tren"]["seats"] = seats
	_tren_ses = _sound(_cars[0], "tren_ray", Vector3(0, 0.5, 0), -4.0, 55.0)
	_place_train()
	_collect_leds(n, true)

func _place_train() -> void:
	if _cars.is_empty():
		return
	for i in _cars.size():
		(_cars[i] as PathFollow3D).progress = fposmod(tren_ilerleme - i * TREN_ARA, _curve_len)

func _train_at_station() -> bool:
	if fx == null:
		return true
	var t: = fx.current_animation_position
	return t < TREN_BEKLE - 0.5 or t > TREN_SURE - 3.5

# ===================================================================================================== çarpışan arabalar
const BUMP_COLS: = [Color(0.98, 0.45, 0.6), Color(0.3, 0.78, 0.8), Color(0.99, 0.8, 0.3), Color(0.62, 0.5, 0.92), Color(0.5, 0.88, 0.6), Color(1.0, 0.6, 0.4)]
func _setup_bumper() -> void:
	var pav: Node3D = rides["carpisan"]["node"]
	_arena_c = pav.global_position + Vector3(0, 0.295, 0)
	var seats: Array = []
	for i in 6:
		var car: Node3D = LunaparkBuilder.scene("bumper_car").instantiate()
		pav.get_parent().add_child(car)
		var p: = Vector2(-9.0 + (i % 3) * 9.0, -4.5 + (i / 3) * 9.0)
		var yaw: = _rng.randf_range(0, TAU)
		car.global_position = _arena_c + Vector3(p.x, 0, p.y)
		car.rotation.y = yaw
		var mat: = StandardMaterial3D.new()
		mat.albedo_color = BUMP_COLS[i]
		mat.roughness = 0.28
		mat.metallic = 0.1
		for mi in car.find_children("*", "MeshInstance3D", true, false):
			var m3: MeshInstance3D = mi
			m3.visibility_range_end = 160.0
			for si in m3.mesh.get_surface_count():
				var sm: Material = m3.mesh.surface_get_material(si)
				if sm and sm.resource_name == "lp_araba":
					m3.set_surface_override_material(si, mat)
		var ap: AnimationPlayer = car.find_child("AnimationPlayer", true, false)
		if ap:
			ap.get_animation("BumperCars_Drive").loop_mode = Animation.LOOP_LINEAR
			ap.play("BumperCars_Drive")
		var seat: Node3D = car.find_child("SeatAnchor_0", true, false)
		bumper.append({"node": car, "ap": ap, "pos": p, "yaw": yaw, "v": Vector2.ZERO, "npc": i < 4, "target": Vector2.ZERO, "t": 0.0,
			"seat": seat, "hit_t": 0.0})
		if seat:
			seats.append(seat)
		_collect_leds(car, true)
	rides["carpisan"]["seats"] = seats
	_bump_ses = _sound(pav, "carpisan_motor", Vector3(0, 1.0, 0), -8.0, 40.0)

func _bumper_tick(delta: float) -> void:
	var lim: = Vector2(15.0 - CAR_R - 0.25, 10.0 - CAR_R - 0.25)
	for b in bumper:
		var thr: = 0.0
		var steer: = 0.0
		var is_pl: bool = not _bump_player.is_empty() and _bump_player.get("car") == b
		if is_pl:
			var iv: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
			thr = - iv.y
			steer = - iv.x
		elif b["npc"]:
			b["t"] -= delta
			if b["t"] <= 0.0 or (b["pos"] as Vector2).distance_to(b["target"]) < 2.0:
				b["t"] = _rng.randf_range(2.5, 6.0)
				if _rng.randf() < 0.45:
					var o: Dictionary = bumper[_rng.randi() % bumper.size()]
					b["target"] = o["pos"]
				else:
					b["target"] = Vector2(_rng.randf_range(-lim.x, lim.x), _rng.randf_range(-lim.y, lim.y))
			var fwd: = Vector2(- sin(b["yaw"]), - cos(b["yaw"]))
			var to: Vector2 = (b["target"] as Vector2) - (b["pos"] as Vector2)
			var ang: = wrapf(atan2(- to.x, - to.y) - float(b["yaw"]), - PI, PI)
			steer = clampf(ang * 1.5, -1.0, 1.0)
			thr = 0.75 if absf(ang) < 1.6 else 0.3
		b["yaw"] = float(b["yaw"]) + steer * 2.0 * delta
		var f2: = Vector2(- sin(b["yaw"]), - cos(b["yaw"]))
		var v: Vector2 = b["v"]
		v += f2 * thr * 6.0 * delta
		# yanal kayma sönümü (araba burnunun gösterdiği yöne gider) + sürtünme
		var along: = f2 * v.dot(f2)
		v = along + (v - along) * maxf(0.0, 1.0 - 3.0 * delta)
		v *= maxf(0.0, 1.0 - 1.2 * delta)
		if v.length() > 4.6:
			v = v.normalized() * 4.6
		b["v"] = v
		b["pos"] = (b["pos"] as Vector2) + v * delta
		b["hit_t"] = maxf(0.0, float(b["hit_t"]) - delta)
	# çarpışmalar: araba-araba
	for i in bumper.size():
		for j in range(i + 1, bumper.size()):
			var a: Dictionary = bumper[i]
			var c: Dictionary = bumper[j]
			var dd: Vector2 = (c["pos"] as Vector2) - (a["pos"] as Vector2)
			var dist: = dd.length()
			if dist < CAR_R * 2.0 and dist > 0.001:
				var nrm: = dd / dist
				var pen: = CAR_R * 2.0 - dist
				a["pos"] = (a["pos"] as Vector2) - nrm * pen * 0.5
				c["pos"] = (c["pos"] as Vector2) + nrm * pen * 0.5
				var rel: = ((a["v"] as Vector2) - (c["v"] as Vector2)).dot(nrm)
				if rel > 0.0:
					var imp: = rel * 0.9
					a["v"] = (a["v"] as Vector2) - nrm * imp
					c["v"] = (c["v"] as Vector2) + nrm * imp
					if rel > 0.8:
						_bump_hit(a, rel)
						_bump_hit(c, rel)
	# duvarlar
	for b in bumper:
		var p: Vector2 = b["pos"]
		var v: Vector2 = b["v"]
		var hit: = 0.0
		if absf(p.x) > lim.x:
			hit = absf(v.x)
			p.x = signf(p.x) * lim.x
			v.x = - v.x * 0.6
		if absf(p.y) > lim.y:
			hit = maxf(hit, absf(v.y))
			p.y = signf(p.y) * lim.y
			v.y = - v.y * 0.6
		b["pos"] = p
		b["v"] = v
		if hit > 1.0:
			_bump_hit(b, hit)
		var node: Node3D = b["node"]
		node.global_position = _arena_c + Vector3(p.x, 0, p.y)
		node.rotation.y = b["yaw"]

func _bump_hit(b: Dictionary, strength: float) -> void:
	if float(b["hit_t"]) > 0.0:
		return
	b["hit_t"] = 0.5
	var ap: AnimationPlayer = b["ap"]
	if ap and ap.has_animation("BumperCars_Collision"):
		ap.play("BumperCars_Collision")
		ap.queue("BumperCars_Drive")
	if not _near:
		return
	if _hit_stream == null:
		_hit_stream = load("res://assets/ses/lunapark/carpisan_carpma.wav")
	var p: = AudioStreamPlayer3D.new()
	p.stream = _hit_stream
	p.volume_db = clampf(-12.0 + strength * 2.5, -12.0, 0.0)
	p.pitch_scale = _rng.randf_range(0.85, 1.15)
	p.max_distance = 45.0
	(b["node"] as Node3D).add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	if not _bump_player.is_empty() and _bump_player.get("car") == b:
		main.cam.shake(0.25)

# ===================================================================================================== binme / inme
func is_riding() -> bool:
	return not riding.is_empty()

func board(id: String) -> void:
	if is_riding() or not rides.has(id):
		return
	var pl = main.player
	if pl.vehicle != null:
		return
	if id == "tren" and not _train_at_station():
		_tren_bekleyen = true
		main.hud.show_notify("Deniz Ejderi turda — istasyona dönünce otomatik bineceksin, peronda bekle.")
		return
	var seat: = _pick_seat(id, pl.global_position)
	if seat == null:
		main.hud.show_notify("%s şu an dolu, biraz bekle." % DEF[id]["ad"])
		return
	_seat_player(id, seat)

func _pick_seat(id: String, from: Vector3 = Vector3.INF) -> Node3D:
	var r: Dictionary = rides[id]
	var best: Node3D = null
	var best_k: = INF
	# v0.91.1: oyuncunun bulunduğu yana en yakın boş koltuk (dolap: en alttaki kabin, onun içinde yakın koltuk)
	var bp: Vector3 = from if from != Vector3.INF else (r["node"] as Node3D).to_global(DEF[id]["board"])
	for s in r["seats"]:
		var sn: Node3D = s
		if occ.has(sn) and is_instance_valid(occ[sn]):
			continue
		if id == "carpisan":
			var b: = _bumper_of(sn)
			if b.is_empty() or b["npc"]:
				continue
		var k: = 0.0
		if DEF[id]["pick"] == "lowest":
			k = sn.global_position.y * 10.0 + sn.global_position.distance_to(bp) * 0.01
		else:
			k = sn.global_position.distance_to(bp)
		if k < best_k:
			best_k = k
			best = sn
	return best

func _bumper_of(seat: Node3D) -> Dictionary:
	for b in bumper:
		if b["seat"] == seat:
			return b
	return {}

func _seat_player(id: String, seat: Node3D) -> void:
	var pl = main.player
	var model: Node3D = pl.model
	riding = {"id": id, "seat": seat, "home": model.get_parent(), "xf": model.transform,
		"layer": pl.collision_layer, "mask": pl.collision_mask, "zoom": main.cam.zoom,
		"exit_pos": _exit_from(id, pl.global_position)}
	occ[seat] = pl
	pl.frozen = true
	pl.velocity = Vector3.ZERO
	pl.collision_layer = 0
	pl.collision_mask = 0
	pl.process_mode = Node.PROCESS_MODE_DISABLED
	# biniş geçişi: model bulunduğu yerden koltuğa 0.45 sn'de süzülür
	model.reparent(seat, true)
	model.process_mode = Node.PROCESS_MODE_ALWAYS
	var pose: String = DEF[id]["pose"]
	if id == "atli" and str(seat.name).contains("_K"):
		pose = "sit"
	if model.has_method("set_pose"):
		model.set_pose(pose)
	if model.has_method("look_at_point"):
		model.look_at_point(null)
	var tw: = create_tween()
	tw.tween_property(model, "transform", Transform3D.IDENTITY, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if id == "carpisan":
		var b: = _bumper_of(seat)
		_bump_player = {"car": b}
		main.cam.target = b["node"]
	else:
		main.cam.target = seat
	main.cam.set_vehicle_mode(true)
	main.cam.zoom = float(DEF[id]["zoom"])
	var d: Dictionary = DEF[id]
	if d.has("cam_h"):
		main.cam.height = float(d["cam_h"])
	# kamera yönü: aleti doğru yerden görsün (atlıkarınca / salıncak: dışarıdan merkeze, dolap / gemi: önden)
	var f: = Vector3.ZERO
	var cd: Variant = d.get("cam_dir", null)
	if cd is Vector3:
		f = cd
	elif cd == "merkez":
		f = (rides[id]["node"] as Node3D).global_position - seat.global_position
	elif cd == "ileri" and id == "carpisan":
		f = - (_bumper_of(seat)["node"] as Node3D).global_transform.basis.z
	f.y = 0.0
	if f.length() > 0.01:
		main.cam.snap_behind(atan2(- f.x, - f.z))
	# v0.91.1: koltuk (iç) kamerası — [V] dış kamera ile değişir; dönme dolapta içeriden başlar (koltuk + bar görünür)
	main.cam.set_seat_view(seat, model, bool(d.get("ic", false)))
	Sfx.play("click", -8.0, 0.9)
	var msg: = "%s — iyi eğlenceler! İnmek için [%s], kamera [%s]." % [DEF[id]["ad"], Settings.key_name("interact"), Settings.key_name("camera_mode")]
	if id == "carpisan":
		msg = "Çarpışan arabalar! W/S gaz-geri, A/D direksiyon. İnmek için [%s], kamera [%s]." % [Settings.key_name("interact"), Settings.key_name("camera_mode")]
	main.hud.show_notify(msg)

## v0.91.1: iniş yeri = oyuncunun bindiği yer (iskele üstünde, kutu dışında); değilse en yakın biniş noktası
func _exit_from(id: String, p: Vector3) -> Vector3:
	var g: = Vector3(p.x, LunaparkBuilder.Y, p.z)
	if _walkable(g):
		return g
	var best: Vector3 = (rides[id]["node"] as Node3D).to_global(DEF[id]["exit"])
	var bd: = INF
	for bp in rides[id].get("board_pts", []):
		var dd: = (bp as Vector3).distance_to(g)
		if dd < bd:
			bd = dd
			best = bp
	return best

## İn — her an güvenle inilebilir; oyuncu aletin iniş noktasına bırakılır
func exit_ride() -> void:
	if not is_riding():
		return
	var pl = main.player
	var id: String = riding["id"]
	var seat: Node3D = riding["seat"]
	var model: Node3D = pl.model
	var home: Node = riding["home"]
	if model.has_method("set_pose"):
		model.set_pose("")
	if home != null and is_instance_valid(home):
		model.reparent(home, false)
		model.transform = riding["xf"]
	model.process_mode = Node.PROCESS_MODE_INHERIT
	occ.erase(seat)
	var n: Node3D = rides[id]["node"]
	var ex: Vector3 = (riding.get("exit_pos", n.to_global(DEF[id]["exit"])) as Vector3) + Vector3(0, 0.25, 0)
	var away: = ex - n.global_position
	main.cam.set_seat_view(null, null, false)
	pl.process_mode = Node.PROCESS_MODE_INHERIT
	pl.collision_layer = riding["layer"]
	pl.collision_mask = riding["mask"]
	pl.frozen = false
	main.cam.zoom = float(riding.get("zoom", 0.0))
	riding = {}
	_bump_player = {}
	pl.teleport(ex, atan2(away.x, away.z) if Vector2(away.x, away.z).length() > 0.1 else n.rotation.y)
	main.cam.target = pl
	main.cam.set_vehicle_mode(false)
	Sfx.play("step", -6.0, 0.9)

## kayıt için güvenli konum: binerken koltuk (havada olabilir) yerine aletin iniş noktası
func safe_position() -> Vector3:
	if not is_riding():
		return main.player.global_position
	var n: Node3D = rides[riding["id"]]["node"]
	return (riding.get("exit_pos", n.to_global(DEF[riding["id"]]["exit"])) as Vector3) + Vector3(0, 0.25, 0)

## oyuncu başka bir nedenle (ölüm, ara sahne, ışınlanma) kontrolü kaybederse güvenli çıkış
func force_exit() -> void:
	if is_riding():
		exit_ride()

# ===================================================================================================== ziyaretçiler
## yürüyüş ağı: yolların düğümleri (çizgiler) — düğümler komşularına bağlanır
const LINES: = [
	[[890, -359], [890, -372], [890, -386], [890, -394], [890, -406], [890, -418], [890, -432], [890, -440]],
	[[806, -400], [820, -400], [834, -400], [848, -400], [862, -400], [876, -400], [882, -400]],
	[[898, -400], [906, -400], [920, -400], [934, -400], [948, -400], [962, -400], [974, -400]],
	[[882, -400], [890, -394], [898, -400], [890, -406], [882, -400]],
	[[868, -440], [876, -440], [890, -440], [904, -440], [912, -440]],
	[[862, -400], [862, -414], [862, -432], [860, -446], [848, -448]],
	[[868, -440], [866, -454], [864, -468]],
	[[912, -440], [914, -454], [916, -468]],
	[[804, -468], [820, -468], [836, -468], [852, -468], [864, -468], [880, -468], [900, -468], [916, -468], [932, -468], [948, -468], [964, -468], [976, -468]],
	[[806, -400], [804, -416], [804, -440], [804, -468]],
	[[974, -400], [976, -380], [976, -366], [968, -362]],
	[[974, -400], [976, -430], [976, -468]],
	[[890, -359], [876, -362], [862, -366], [848, -372]],
	[[890, -359], [904, -362], [918, -366], [930, -370]],
]

func _build_graph() -> void:
	var key: = func(p) -> String: return "%d_%d" % [int(p[0]), int(p[1])]
	for line in LINES:
		for i in line.size():
			var k: String = key.call(line[i])
			if not _graph.has(k):
				_graph[k] = []
				_gnodes.append(Vector3(line[i][0], LunaparkBuilder.Y, line[i][1]))
			if i > 0:
				var kp: String = key.call(line[i - 1])
				if not k in _graph[kp]:
					_graph[kp].append(k)
				if not kp in _graph[k]:
					_graph[k].append(kp)

func _gpos(k: String) -> Vector3:
	var a: = k.split("_")
	return Vector3(float(a[0]), LunaparkBuilder.Y, float(a[1]))

func _nearest_node(p: Vector3) -> String:
	var best: = ""
	var bd: = INF
	for k in _graph:
		var d: = _gpos(k).distance_squared_to(p)
		if d < bd:
			bd = d
			best = k
	return best

func _route(a: String, b: String) -> Array:
	# BFS
	var prev: = {a: ""}
	var q: = [a]
	while not q.is_empty():
		var c: String = q.pop_front()
		if c == b:
			break
		for nb in _graph[c]:
			if not prev.has(nb):
				prev[nb] = c
				q.append(nb)
	if not prev.has(b):
		return []
	var out: = []
	var c2: = b
	while c2 != "":
		out.push_front(_gpos(c2))
		c2 = prev[c2]
	return out

const ROLES: = ["genc", "evhanimi", "emekli", "ogrenci", "isci"]
func _new_model(kid: bool) -> HumanModel:
	var female: = _rng.randf() < 0.5
	var look: Dictionary = People.appearance(_rng, "ogrenci" if kid else ROLES[_rng.randi() % ROLES.size()], female)
	var hm: = HumanModel.new()
	hm.setup_appearance(look)
	if kid:
		hm.scale = Vector3.ONE * _rng.randf_range(0.62, 0.74)
	return hm

func _spawn_visitors() -> void:
	var holder: = Node3D.new()
	holder.name = "Ziyaretciler"
	main.world.geo_root.add_child(holder)
	var lp: Dictionary = main.world.points.get("lunapark", {})
	# 1) aletlere binmiş ziyaretçiler (koltuklara oturtulur, doluluk tablosuna yazılır)
	var per: = {"dolap": 6, "atli": 7, "korsan": 7, "salincak": 6, "tren": 3, "carpisan": 4}
	for id in per:
		if not rides.has(id):
			continue
		var seats: Array = (rides[id]["seats"] as Array).duplicate()
		if id == "carpisan":
			seats = []
			for b in bumper:
				if b["npc"] and b["seat"]:
					seats.append(b["seat"])
		seats.shuffle()
		for i in mini(per[id], seats.size()):
			var s: Node3D = seats[i]
			var hm: = _new_model(_rng.randf() < 0.4 and id != "carpisan")
			s.add_child(hm)
			var pose: String = DEF[id]["pose"]
			if id == "atli" and str(s.name).contains("_K"):
				pose = "sit"
			hm.set_pose(pose)
			occ[s] = hm
			visitors.append({"model": hm, "kind": "rider"})
	# 2) banklarda oturanlar
	var benches: Array = lp.get("benches", []).duplicate()
	benches.shuffle()
	for i in mini(6, benches.size()):
		var bp: Vector3 = benches[i][0]
		var yaw: float = benches[i][1]
		var hm: = _new_model(_rng.randf() < 0.25)
		holder.add_child(hm)
		hm.global_position = bp + Vector3(sin(yaw), 0, cos(yaw)) * 0.12
		hm.rotation.y = yaw
		hm.set_pose("sit")
		visitors.append({"model": hm, "kind": "sitter"})
	# 3) satıcılar (pamuk şeker, dondurma, mısır arabası) — tezgâhın arkasında
	var stands: Dictionary = lp.get("stands", {})
	for sn in ["pamuk_seker", "dondurma", "misir_arabasi"]:
		if stands.has(sn):
			var st: Node3D = stands[sn]
			var hm: = _new_model(false)
			holder.add_child(hm)
			hm.global_position = st.to_global(Vector3(0, 0, -1.0 if sn != "dondurma" else -0.2))
			hm.rotation.y = st.rotation.y
			visitors.append({"model": hm, "kind": "vendor"})
	# 4) gezenler (yürür, standda bekler, bankta dinlenir, fotoğraf çeker, aletleri izler)
	var poi: Array = []
	for sn in stands:
		var st2: Node3D = stands[sn]
		poi.append({"p": st2.to_global(Vector3(0, 0, 2.2 if sn != "foto_alani" else 1.6)), "yaw": st2.rotation.y + PI, "pose": "phone" if sn == "foto_alani" else "", "t": [5.0, 10.0]})
	for id in rides:
		if DEF.has(id):
			var rn: Node3D = rides[id]["node"]
			poi.append({"p": rn.to_global(DEF[id]["board"] + Vector3(0, 0, 1.5)), "yaw": rn.rotation.y + PI, "pose": "", "t": [6.0, 14.0]})
	for i in 18:
		var hm: = _new_model(_rng.randf() < 0.3)
		holder.add_child(hm)
		var k: String = _graph.keys()[_rng.randi() % _graph.size()]
		hm.global_position = _gpos(k)
		visitors.append({"model": hm, "kind": "walker", "node": k, "path": [], "wait": _rng.randf_range(0.0, 4.0), "poi": poi, "goal": {}, "speed": _rng.randf_range(1.0, 1.45) * (0.85 if hm.scale.x < 0.9 else 1.0)})
	for v in visitors:
		(v["model"] as Node3D).visible = false   # oyuncu yaklaşınca görünür (_process)

func _walker_tick(v: Dictionary, delta: float) -> void:
	var hm: HumanModel = v["model"]
	if float(v["wait"]) > 0.0:
		v["wait"] = float(v["wait"]) - delta
		hm.animate(0.0, delta)
		if float(v["wait"]) <= 0.0 and hm.pose != "":
			hm.set_pose("")
		return
	var path: Array = v["path"]
	if path.is_empty():
		# yeni hedef: %55 bir ilgi noktası (stand / alet), %45 rastgele düğüm
		var goal_p: Vector3
		v["goal"] = {}
		if _rng.randf() < 0.55:
			var g: Dictionary = (v["poi"] as Array)[_rng.randi() % (v["poi"] as Array).size()]
			v["goal"] = g
			goal_p = g["p"]
		else:
			goal_p = _gpos(_graph.keys()[_rng.randi() % _graph.size()])
		var r: = _route(_nearest_node(hm.global_position), _nearest_node(goal_p))
		if not (v["goal"] as Dictionary).is_empty():
			r.append(goal_p)
		v["path"] = r
		if r.is_empty():
			v["wait"] = 2.0
		return
	var tgt: Vector3 = path[0]
	var to: = tgt - hm.global_position
	to.y = 0.0
	var d: = to.length()
	if d < 0.35:
		path.pop_front()
		if path.is_empty():
			var g2: Dictionary = v["goal"]
			if not g2.is_empty():
				hm.rotation.y = g2["yaw"]
				if str(g2["pose"]) != "":
					hm.set_pose(str(g2["pose"]))
				v["wait"] = _rng.randf_range(g2["t"][0], g2["t"][1])
			else:
				v["wait"] = _rng.randf_range(0.5, 3.0)
		hm.animate(0.0, delta)
		return
	var dir: = to / d
	var sp: float = v["speed"]
	hm.global_position += dir * minf(d, sp * delta)
	hm.global_position.y = LunaparkBuilder.Y
	hm.rotation.y = lerp_angle(hm.rotation.y, atan2(dir.x, dir.z), minf(1.0, delta * 8.0))
	hm.animate(sp, delta)

# ===================================================================================================== kare güncellemesi
func _process(delta: float) -> void:
	if main == null or not main.get("_started"):
		return
	var pp: Vector3 = main.player.global_position
	var near: = pp.distance_to(Vector3(890, 0, -412)) < 240.0
	if near != _near:
		_near = near
		for v in visitors:
			(v["model"] as Node3D).visible = near
		for s in _sounds:
			if is_instance_valid(s):
				if near:
					(s as AudioStreamPlayer3D).play()
				else:
					(s as AudioStreamPlayer3D).stop()
	# salıncak: dönüş hızı koltukların açılma eğrisine bağlı (kalkış 0–5 sn, iniş 25–30 sn)
	if rides.has("salincak"):
		var r: Dictionary = rides["salincak"]
		var aps: Array = r["aps"]
		if not aps.is_empty() and r["ap"]:
			var t: float = (aps[0] as AnimationPlayer).current_animation_position
			var k: = clampf(t / 5.0, 0.0, 1.0) if t < 25.0 else clampf((30.0 - t) / 5.0, 0.0, 1.0)
			(r["ap"] as AnimationPlayer).speed_scale = 0.08 + 0.92 * k
	# tren
	if not _cars.is_empty():
		_place_train()
		if _tren_ses:
			_tren_ses.volume_db = -30.0 if _train_at_station() else -4.0
		if _tren_bekleyen and not is_riding():
			var bp: Vector3 = (rides["tren"]["node"] as Node3D).to_global(DEF["tren"]["board"])
			if pp.distance_to(bp) > 8.0:
				_tren_bekleyen = false
			elif _train_at_station():
				_tren_bekleyen = false
				board("tren")
	# çarpışan arabalar
	if not bumper.is_empty() and (near or not _bump_player.is_empty()):
		_bumper_tick(delta)
	# binerken oyuncu gövdesi koltuğu izler (bölge, mini harita, LOD sistemleri oyuncu konumunu kullanır)
	if is_riding():
		var seat: Node3D = riding["seat"]
		if is_instance_valid(seat):
			main.player.global_position = seat.global_position
	# ziyaretçiler
	if near:
		for v in visitors:
			match v["kind"]:
				"walker":
					_walker_tick(v, delta)
				_:
					(v["model"] as HumanModel).animate(0.0, delta)
	# gece/gündüz + kovalayan ışık
	var want: = 1.0 if Game.is_night() else 0.0
	var h: float = Game.day_time
	if h > 18.6 and h < 19.5:
		want = (h - 18.6) / 0.9
	_night_k = move_toward(_night_k, want, delta * 0.5)
	if near:
		for mat in _led_chase:
			var g: int = _led_chase[mat]
			var ph: = fmod(dolap_isik_faz * 3.0 + g / 3.0, 1.0)
			var chase: = 1.0 if ph < 0.5 else 0.35
			var pulse: = 0.85 + 0.15 * sin(park_isik_faz * TAU + g * 2.1)
			(mat as StandardMaterial3D).emission_energy_multiplier = lerpf(0.4, 5.5 * chase * pulse, _night_k)
		for mat in _led_steady:
			(mat as StandardMaterial3D).emission_energy_multiplier = lerpf(0.3, 4.5, _night_k)
	for l in _lights:
		var ol: OmniLight3D = l
		ol.visible = near and _night_k > 0.05
		ol.light_energy = 2.2 * _night_k

func _physics_process(delta: float) -> void:
	if is_riding() and main.player and main.player.model:
		main.player.model.animate(0.0, delta)
