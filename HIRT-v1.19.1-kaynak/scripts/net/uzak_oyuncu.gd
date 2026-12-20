class_name UzakOyuncu
extends CharacterBody3D
## Diğer bir oyuncunun bu bilgisayardaki görüntüsü (avatar). Konum/animasyon ağdan gelir, ara değerlenir.
## Mermi/yumruk çarpışması için NPC katmanında (1<<3) kapsül taşır; vurulunca hasar sahibine iletilir.

var peer_id: = 0
var ad: = "Oyuncu"
var main: Node
var model: HumanModel
var _etiket: Label3D
var _hedef_poz: = Vector3.ZERO
var _hedef_yaw: = 0.0
var _hv: = 0.0
var _hava: = false
var _ilk: = true
var _arac: Car
var _arac_model: = ""
var _arac_hedef: Transform3D
var _arac_hiz: = 0.0
var _down: = false
var _son_t: = 0.0
var _cs: CollisionShape3D

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	collision_layer = 1 << 3
	collision_mask = 0
	_cs = CollisionShape3D.new()
	var cap: = CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.8
	_cs.shape = cap
	_cs.position = Vector3(0, 0.9, 0)
	add_child(_cs)
	model = HumanModel.new()
	add_child(model)
	model.setup_appearance({"top": Color(0.2, 0.25, 0.35), "bottom": Color(0.15, 0.15, 0.18), "gender": "m", "hair": "fade"})
	_etiket = Label3D.new()
	_etiket.text = ad
	_etiket.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_etiket.font_size = 40
	_etiket.pixel_size = 0.008
	_etiket.outline_size = 8
	_etiket.modulate = Color(0.55, 0.9, 1.0)
	_etiket.position = Vector3(0, 2.15, 0)
	_etiket.no_depth_test = false
	add_child(_etiket)
	set_meta("mp_peer", peer_id)

func durum(pk: Array) -> void :
	_son_t = Time.get_ticks_msec() / 1000.0
	_hedef_poz = pk[0]
	_hedef_yaw = float(pk[1])
	_hv = float(pk[2])
	_hava = bool(pk[3])
	model.aim_pitch = float(pk[4])
	var w: String = str(pk[5])
	if w != model.weapon_id:
		model.set_weapon(w)
	_down = bool(pk[7]) if pk.size() > 7 else false
	var arac: Array = pk[6]
	if arac.is_empty():
		if _arac != null:
			_arac_kaldir()
	else:
		var mid: String = str(arac[0])
		if _arac == null or not is_instance_valid(_arac) or mid != _arac_model:
			_arac_kaldir()
			_arac = Car.new()
			_arac.setup("mp", arac[1], ad, mid)
			_arac.world = main.world
			main.add_child(_arac)
			_arac.set_physics_process(false)
			_arac.global_transform = arac[2]
			_arac.set_meta("mp_kukla", true)
			_arac_model = mid
		_arac_hedef = arac[2]
		_arac_hiz = float(arac[3])
	if _ilk:
		_ilk = false
		global_position = _hedef_poz
		model.rotation.y = _hedef_yaw

func _arac_kaldir() -> void :
	if _arac != null and is_instance_valid(_arac):
		Car.all_cars.erase(_arac)
		_arac.queue_free()
	_arac = null
	_arac_model = ""

func _process(delta: float) -> void :
	if _ilk:
		return
	var k: = minf(1.0, delta * 12.0)
	if global_position.distance_to(_hedef_poz) > 8.0:
		global_position = _hedef_poz
	else:
		global_position = global_position.lerp(_hedef_poz, k)
	model.rotation.y = lerp_angle(model.rotation.y, _hedef_yaw, k)
	var in_car: = _arac != null and is_instance_valid(_arac)
	model.visible = not in_car
	_cs.disabled = in_car
	if in_car:
		var t: = _arac.global_transform
		if t.origin.distance_to(_arac_hedef.origin) > 10.0:
			_arac.global_transform = _arac_hedef
		else:
			_arac.global_transform = t.interpolate_with(_arac_hedef, k)
		_etiket.global_position = _arac.global_position + Vector3(0, 2.4, 0)
	else:
		_etiket.position = Vector3(0, 2.15, 0)
		model.animate(_hv, delta, _hava)
	# 6 sn haber gelmezse soluklaşsın
	var sessiz: = Time.get_ticks_msec() / 1000.0 - _son_t > 6.0
	_etiket.modulate.a = 0.4 if sessiz else 1.0

func eylem(tur: String, a: Variant, b: Variant, c: Variant, d: Variant) -> void :
	match tur:
		"a":
			model.play_action(str(a), float(b), float(c) if c != null else 0.0, bool(d) if d != null else false)
		"p":
			model.set_pose(str(a), float(b) if b != null else -1.0)
		"h":
			model.play_hit(a, bool(b))

func gorunum(lk: Dictionary) -> void :
	var r: = model.rotation
	var w: = model.weapon_id
	model.setup_appearance(lk)
	model.rotation = r
	if w != "":
		model.set_weapon(w)

## Yerel oyuncunun yumruğu/bıçağı (player._find_target -> take_hit)
func take_hit(attacker: Node3D, dmg: float, heavy: bool, lethal: bool = false) -> void :
	if _down:
		return
	MP.hasar_gonder(peer_id, dmg, heavy, lethal)
	var fr: = attacker.global_position - global_position if attacker else Vector3.FORWARD
	fr.y = 0
	model.play_hit(fr.normalized() if fr.length() > 0.01 else Vector3.FORWARD, heavy)

## Yerel oyuncunun mermisi (player._bullet_hit)
func vuruldu(dmg: float, dir: Vector3, head: bool) -> void :
	if _down:
		return
	MP.hasar_gonder(peer_id, dmg, true, true)
	if main and main.get("fx"):
		main.fx.blood(global_position + Vector3(0, 1.6 if head else 1.2, 0), dir, 0.6 + (0.6 if head else 0.0), global_position.y)

func is_alive() -> bool:
	return not _down

func sil() -> void :
	_arac_kaldir()
	queue_free()
