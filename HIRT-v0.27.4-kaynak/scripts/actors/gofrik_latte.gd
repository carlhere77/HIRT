class_name GofrikLatte
extends Node3D
## v0.50.0: Gofrik Latte — Hırt Çay Ocağı'nın önünde, elinde ince belli bardakta oraletiyle gezinen sarışın bayan.
##  • Gündüz (08:00–23:00) çay ocağının önündeki kaldırımda dolaşır, durup oraletinden yudum alır
##  • Oyuncu yaklaşınca ona döner, laf atar; konuşunca sohbet eder (oralet ısmarlanabilir)
##  • Rüzgar (köpek) yine bir rezalet çıkarınca söylenir

const HOURS: = [8.0, 23.0]
const SPEED: = 1.05

var main: Node
var player: Node3D
var dog: Node3D
var model: HumanModel
var interact: Interactable
var _bubble: Label3D
var _box: = Rect2()          # dolaşma alanı (x, z)
var _target: = Vector3.ZERO
var _wait: = 0.0
var _sip_t: = 6.0
var _line_t: = 12.0
var _lbl_t: = 0.0
var _ground_t: = 0.0
var _ground_y: = 0.0
var _dog_cd: = 0.0
var _treat_day: = -1
var _cup: Node3D

func setup(m: Node, area: Rect2) -> void:
	main = m
	player = main.player
	_box = area
	model = HumanModel.new()
	add_child(model)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 7071
	var look: Dictionary = People.appearance(rng, "genc", true)
	look.merge({
		"gender": "f", "age": "genc", "hair": "long", "hair_col": Color(0.95, 0.82, 0.5),
		"skin": Color(0.96, 0.8, 0.7), "height": 0.99, "build": 0.9,
		"style": "short_sleeve", "top": Color(0.96, 0.62, 0.7), "bottom": Color(0.1, 0.11, 0.16), "skirt": true,
		"shoes": "dress", "shoe_col": Color(0.88, 0.2, 0.32), "accent": Color(0.98, 0.92, 0.95),
		"beard": false, "stubble": false,
	}, true)
	model.setup_appearance(look)
	model.set_food("oralet")
	_cup = model.get("_food_prop")
	model.set_pose("cup")
	_bubble = Label3D.new()
	_bubble.position = Vector3(0, 2.15, 0)
	_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_bubble.font_size = 38
	_bubble.pixel_size = 0.004
	_bubble.outline_size = 10
	_bubble.modulate = Color(1.0, 0.92, 0.95)
	_bubble.visible = false
	add_child(_bubble)
	var tag: = Label3D.new()
	tag.text = "Gofrik Latte"
	tag.position = Vector3(0, 2.0, 0)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 30
	tag.pixel_size = 0.004
	tag.outline_size = 8
	tag.modulate = Color(1.0, 0.75, 0.85)
	tag.visibility_range_end = 14.0
	add_child(tag)
	interact = Interactable.create(self, Vector3(0, 1.0, 0), 1.5, "Gofrik Latte ile konuş", "latte", self)
	_target = _rand_point()

func _rand_point() -> Vector3:
	return Vector3(randf_range(_box.position.x, _box.end.x), 0, randf_range(_box.position.y, _box.end.y))

func say(t: String, dur: float = 3.0) -> void:
	_bubble.text = tr(t)
	_bubble.visible = true
	_lbl_t = dur

func _active() -> bool:
	var h: float = Game.day_time
	return h >= HOURS[0] and h < HOURS[1]

func _process(delta: float) -> void:
	if main == null or not main.get("_started") or get_tree().paused:
		return
	var on: = _active()
	if visible != on:
		visible = on
		interact.enabled = on
		if on:
			global_position = _rand_point()
	if not on:
		return
	var pp: Vector3 = player.global_position
	var pd: = global_position.distance_to(pp)
	if pd > 90.0:
		return   # uzaktayken hesap yapma
	if _lbl_t > 0.0:
		_lbl_t -= delta
		if _lbl_t <= 0.0:
			_bubble.visible = false
	_ground_t -= delta
	if _ground_t <= 0.0:
		_ground_t = 0.35
		_ground_y = _probe_ground(global_position)
	var acting: bool = str(model.get("_act")) != ""
	var speed: = 0.0
	var to: = _target - global_position
	to.y = 0.0
	var talking_to_player: = pd < 2.4
	if talking_to_player:
		# oyuncuya dön, dur
		var tp: = pp - global_position
		rotation.y = lerp_angle(rotation.y, atan2(tp.x, tp.z), minf(1.0, delta * 5.0))
		model.look_at_point(pp + Vector3(0, 1.55, 0))
	else:
		model.look_at_point(null)
		if _wait > 0.0:
			_wait -= delta
			if _wait <= 0.0:
				_target = _rand_point()
		elif to.length() > 0.25:
			# önünde oyuncu varsa bekle
			var dir: = to.normalized()
			var ahead: = pp - global_position
			ahead.y = 0.0
			if not (ahead.length() < 1.1 and ahead.normalized().dot(dir) > 0.5):
				speed = SPEED
				global_position += dir * SPEED * delta
				rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), minf(1.0, delta * 6.0))
		else:
			_wait = randf_range(4.0, 10.0)
	global_position.y = _ground_y
	# yudum: dururken arada bir
	_sip_t -= delta
	if _sip_t <= 0.0 and speed == 0.0 and not acting:
		_sip_t = randf_range(9.0, 18.0)
		model.play_action("drink", 1.8)
		if pd < 10.0 and randf() < 0.4:
			say(["Oh be, oralet gibisi yok!", "Portakallısı en iyisi.", "Sıcacık, mis gibi!"].pick_random(), 2.4)
	model.animate(speed, delta)
	# bardak hep dik dursun (içerken eldeki doğal açısıyla)
	if _cup != null and is_instance_valid(_cup) and str(model.get("_act")) == "":
		_cup.global_basis = Basis(Vector3.UP, global_rotation.y)
	# laf atma
	_line_t -= delta
	if _line_t <= 0.0 and pd < 9.0:
		_line_t = randf_range(18.0, 35.0)
		if Game.wanted > 0:
			say(["Yine ne karıştırdın sen?", "Polis seni arıyor, uzak dur benden!"].pick_random())
		else:
			say(["Selam yakışıklı, oralet içer misin?", "Hırt Çay Ocağı'nın oraleti meşhurdur.", "Bugün hava ne güzel, değil mi?", "Rüzgar'ı gördün mü? Yine nerelerde sürünüyor..."].pick_random())
	# Rüzgar rezaleti
	_dog_cd -= delta
	if dog != null and is_instance_valid(dog) and _dog_cd <= 0.0:
		var ds: String = str(dog.get("state_name"))
		if global_position.distance_to(dog.global_position) < 8.0 and ds in ["pee", "sniff_pee", "shake"]:
			_dog_cd = 25.0
			match ds:
				"pee": say(["Rüzgar! Yine mi?! Pis köpek!", "Aaa! Herkesin önünde yapılır mı bu Rüzgar!"].pick_random())
				"sniff_pee": say(["Iyy Rüzgar! Kendi çişini koklama!", "Midem bulandı, oraletim de soğudu..."].pick_random())
				"shake": say("Rüzgar! Üstüme çamur sıçrattın!")

func _probe_ground(p: Vector3) -> float:
	var space: = get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.5, 0), p + Vector3(0, -2.0, 0), 1)
	var hit: = space.intersect_ray(q)
	if hit.is_empty():
		return p.y
	return float((hit["position"] as Vector3).y)

## Konuşma (main: "latte" eylemi)
func talk() -> void:
	var opener: String
	if Game.wanted > 0:
		opener = "Bana yaklaşma, peşinde polis var! Sonra beni de karıştırırlar."
	elif Game.health < 40.0:
		opener = "Aman, ne oldu sana böyle? Otur bir oralet iç, kendine gel."
	else:
		opener = ["Selam! Ben Gofrik Latte. Bu mahallede oralet içmeden gün geçmez.", "Yine mi sen? Hoş geldin. Oraletim bitmek üzere ama sohbet bitmez.", "Hırt Çay Ocağı'nın önü benim mekânım. Sen buralarda ne arıyorsun?"].pick_random()
	var ch: Array = []
	if _treat_day != Game.day:
		ch.append(["Sana bir oralet ısmarlayayım (5 ₺)", func(): _treat()])
	ch.append(["Neden hep oralet içiyorsun?", func(): main.hud.show_dialog("Gofrik Latte", tr("Çay herkesin, kahve havalıların. Oralet benim! Portakallı, sıcak, tatlı... Çocukluğum gibi."), [["Haklısın", Callable()]])])
	ch.append(["Rüzgar kimin köpeği?", func(): main.hud.show_dialog("Gofrik Latte", tr("Rüzgar mahallenin köpeği. Kimse sahiplenmiyor çünkü pis mi pis! Çamura batar, her köşeye çişini yapar, sonra da gidip kendi çişini koklar. Ama kalbi temiz."), [["Iyy...", Callable()]])])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog("Gofrik Latte", tr(opener), ch)

func _treat() -> void:
	if not Game.spend(5, "Oralet"):
		main.hud.show_dialog("Gofrik Latte", tr("Cebinde 5 lira yok mu? Neyse, niyetin yeter."), [["Kusura bakma", Callable()]])
		return
	_treat_day = Game.day
	Game.change_rep(1, 0)
	say("Teşekkürler, çok tatlısın!", 3.0)
	main.hud.show_dialog("Gofrik Latte", tr("Ayy, ne kibarsın! Portakallı olsun lütfen. Bundan sonra seni çay ocağının önünde görürsem ben ısmarlarım."), [["Afiyet olsun", Callable()]])
