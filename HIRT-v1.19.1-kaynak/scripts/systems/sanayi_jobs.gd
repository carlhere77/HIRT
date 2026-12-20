class_name SanayiJobs
extends Node










const JOBS: = {
	"lastikci": {"title": "Lastik değişimi", "pay": 25}, 
	"yagci": {"title": "Yağ değişimi", "pay": 25}, 
	"kaportaci": {"title": "Göçük, kaynak ve kapı", "pay": 25}, 
	"boyaci": {"title": "Araba boyama", "pay": 25}, 
	"tamirci": {"title": "Buji ve akü değişimi", "pay": 25}, 
	"elektrikci": {"title": "Akü ve kablo değişimi", "pay": 25}, 
}
const LEAVE_DIST: = 32.0

var sys: Node
var main: Node
var active: = false
var shop: Dictionary = {}
var steps: Array = []
var si: = 0
var k: = 0
var carry: Node3D = null
var carry_off: = Vector3.ZERO
var ia: Interactable
var _wait: = 0.0
var _fx_t: = 0.0
var _fx: CPUParticles3D = null
var done_count: = 0

func available(sh: Dictionary) -> bool:
	return not active and sys.open_now() and main.side.active == "" and not done_today(sh)\
	and sh.get("state", "open") == "open" and not sh.get("transit", false)

func done_today(sh: Dictionary) -> bool:
	return int(Game.flags.get("sanayi_is_" + str(sh["info"]["kind"]), -1)) == Game.day

func title() -> String:
	return JOBS[shop["info"]["kind"]]["title"] if active else ""

func cur() -> Dictionary:
	return steps[si] if active and si < steps.size() else {}

func hint() -> String:
	var s: = cur()
	return str(s.get("text", "")) + "."


func start(sh: Dictionary) -> void :
	if active:
		return
	shop = sh
	active = true
	main.side.active = "sanayi"
	if sh.get("transit", false) or not sh["customers"].is_empty():
		sys.settle(sh)
	sys.reset_shop(sh)
	var u: SanayiUsta = sh["usta"]
	u.supervising = true
	u._say_cd = 5.0
	for key in ["usta", "cirak"]:
		var w: SanayiUsta = sh.get(key)
		if w and w.interact:
			w.interact.enabled = false
	var kind: String = sh["info"]["kind"]
	match kind:
		"lastikci": steps = _steps_tire(sh)
		"yagci": steps = _steps_oil(sh)
		"kaportaci": steps = _steps_body(sh)
		"boyaci": steps = _steps_paint(sh)
		"tamirci", "elektrikci": steps = _steps_engine(sh)
	si = 0
	if ia == null:
		ia = Interactable.create(main, Vector3.ZERO, 1.25, "", "sanayi_is", self)
	ia.enabled = true
	u.say("Gel bakalım. %s." % str(steps[0]["text"]), 3.0)
	main.hud.show_notify("Ek iş: %s — yeşil işarete git, Etkileşim tuşuyla çalış." % JOBS[kind]["title"])
	_enter()

func _enter() -> void :
	k = 0
	var s: = cur()
	if s.is_empty():
		_finish()
		return
	if s.has("wait"):
		_wait = float(s["wait"])
		ia.enabled = false
		if s.has("start"):
			(s["start"] as Callable).call()
	else:
		ia.enabled = true
		ia.global_position = (s["at"] as Vector3) + Vector3(0, 1.0, 0)
		main.side._set_marker(s["at"])
	_update_text()

func _update_text() -> void :
	var s: = cur()
	var t: = "Ek iş — %s: %s" % [title(), str(s.get("text", ""))]
	if s.has("need") and int(s["need"]) > 1:
		t += " (%d/%d)" % [k, int(s["need"])]
	main.hud.set_side_objective(t)
	if ia:
		ia.prompt = str(s.get("text", "Çalış"))


func press() -> void :
	var s: = cur()
	if s.is_empty() or s.has("wait"):
		return
	var at: Vector3 = s["at"]
	var p: Node3D = main.player
	var to: = at - p.global_position
	to.y = 0
	if s.has("look"):
		to = (s["look"] as Vector3) - p.global_position
		to.y = 0
	if to.length() > 0.05:
		p.model.rotation.y = atan2(to.x, to.z)
	k += 1
	if k == 1 and s.has("place"):
		(s["place"] as Callable).call()
	var need: int = int(s.get("need", 1))
	p.model.play_action(str(s.get("act", "jab")), 0.35)
	if s.has("snd"):
		Sfx.play_at(str(s["snd"]), at + Vector3(0, 1.0, 0), main, float(s.get("vol", -8.0)), randf_range(0.9, 1.15))
	if s.has("fx"):
		_fx = s["fx"]
		_fx.emitting = true
		_fx_t = 0.45
	if s.has("press"):
		(s["press"] as Callable).call(float(k) / need)
	if k >= need:
		if s.has("done"):
			(s["done"] as Callable).call()
		_next()
	else:
		_update_text()

func _next() -> void :
	si += 1
	if si >= steps.size():
		_finish()
	else:
		var s: = cur()
		var u: SanayiUsta = shop["usta"]
		if s.has("say") and is_instance_valid(u):
			u.say(str(s["say"]), 2.4)
		_enter()

func process(delta: float) -> void :
	if not active:
		return
	var p: Node3D = main.player
	_sync_tool()
	if carry != null and is_instance_valid(carry):
		var yaw: float = p.model.rotation.y
		carry.global_position = p.global_position + Vector3(sin(yaw), 0, cos(yaw)) * 0.45 + Vector3(0, 1.0, 0) + carry_off
	if _fx != null and _fx_t > 0.0:
		_fx_t -= delta
		if _fx_t <= 0.0:
			_fx.emitting = false
	var s: = cur()
	if s.has("wait"):
		_wait -= delta
		if s.has("tick"):
			(s["tick"] as Callable).call(clampf(1.0 - _wait / float(s["wait"]), 0.0, 1.0))
		if _wait <= 0.0:
			if s.has("done"):
				(s["done"] as Callable).call()
			_next()
			return
	var info: Dictionary = shop["info"]
	var c: = Vector3(info["cx"], 0, info["cz"])
	if p.global_position.distance_to(c) > LEAVE_DIST:
		cancel("Dükkândan uzaklaştın; ek iş yarım kaldı.")
	elif not sys.open_now():
		cancel("Dükkân kapandı; ek iş yarım kaldı.")
	elif p.get("down"):
		cancel("")

func _finish() -> void :
	var kind: String = shop["info"]["kind"]
	var pay: int = JOBS[kind]["pay"]
	Game.add_money(pay, "Sanayi ek işi: " + str(JOBS[kind]["title"]))
	Game.flags["sanayi_is_" + kind] = Game.day
	Game.flags["sanayi_is_toplam"] = int(Game.flags.get("sanayi_is_toplam", 0)) + 1
	done_count += 1
	var u: SanayiUsta = shop["usta"]
	if is_instance_valid(u):
		u.say(["Eline sağlık, al bakalım hakkını.", "Aferin, ustalık senin kanında var.", "Fena değil! Yarın yine gel."].pick_random(), 3.0)
	Sfx.play("cash", -4.0)
	main.hud.show_notify("Ek iş tamam: %s +%d ₺" % [JOBS[kind]["title"], pay])
	_end()

func cancel(msg: String) -> void :
	if not active:
		return
	if msg != "":
		main.hud.show_notify(msg)
	_end()

func _end() -> void :
	var sh: = shop
	active = false
	carry = null
	_sync_tool()
	if _fx:
		_fx.emitting = false
	steps = []
	si = 0
	if ia:
		ia.enabled = false
	if main.side.active == "sanayi":
		main.side.active = ""
	main.side.marker.visible = false
	main.hud.set_side_objective("")
	if not sh.is_empty():
		sys.reset_shop(sh)
		for key in ["usta", "cirak"]:
			var w: SanayiUsta = sh.get(key)
			if w and is_instance_valid(w):
				w.supervising = false
				if w.interact:
					w.interact.enabled = sys.open_now()
	shop = {}


var _last_carry: Node3D = null
func _sync_tool() -> void :
	var p = main.player
	if carry != _last_carry:
		if _last_carry != null and is_instance_valid(_last_carry) and _last_carry.has_meta("as_tool"):
			_last_carry.visible = true
		if carry != null and is_instance_valid(carry) and carry.has_meta("as_tool"):
			carry.visible = false
		_last_carry = carry
	if not active:
		p.tool_override = ""
	elif carry != null and is_instance_valid(carry):
		p.tool_override = str(carry.get_meta("as_tool", ""))
	else:
		p.tool_override = str(cur().get("tool", ""))

func _hold(node: Node3D, off: Vector3 = Vector3.ZERO) -> void :
	carry = node
	carry_off = off


func _steps_tire(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var wheel: Node3D = sh["wheels"][0]
	var wp: Vector3 = sys._wpos(sh, 0)
	var stand: Vector3 = sys._beside(sh, wp, 0.8)
	var mtop: Vector3 = info["machine_top"]
	var btop: Vector3 = info["balance_top"]
	return [
		{"at": stand, "look": wp, "text": "Tekerin bijonlarını sök", "tool": "bijon", "need": 4, "act": "hook", "snd": "reload", "vol": -8.0, "done": func():
			wheel.top_level = true
			_hold(wheel, Vector3(0, -0.25, 0))}, 
		{"at": info["machine"], "look": mtop, "text": "Tekeri makineye koy, lastiği jantdan çıkar", "need": 3, "act": "jab", "snd": "whoosh", "vol": -10.0, 
			"say": "Makineye düz koy.", "place": func():
			carry = null
			wheel.global_position = mtop + Vector3(0, 0.12, 0)
			wheel.global_rotation = Vector3(0, 0, PI * 0.5), 
			"press": func(_f): wheel.rotate_y(1.4), "done": func():
			wheel.global_rotation = Vector3.ZERO
			_hold(wheel, Vector3(0, -0.25, 0))}, 
		{"at": info["balance"], "look": btop, "text": "Balans makinesinde tekeri döndür", "need": 3, "act": "jab", "snd": "whoosh", "vol": -12.0, 
			"say": "Balans ağırlığını şuraya yapıştır.", "place": func():
			carry = null
			wheel.global_position = btop
			wheel.global_rotation = Vector3(0, PI * 0.5, 0), 
			"press": func(_f): wheel.rotate_object_local(Vector3.RIGHT, 2.5), "done": func():
			wheel.global_rotation = Vector3.ZERO
			_hold(wheel, Vector3(0, -0.25, 0))}, 
		{"at": stand, "look": wp, "text": "Tekeri arabaya geri tak, bijonları sık", "tool": "bijon", "need": 4, "act": "hook", "snd": "reload", "vol": -8.0, 
			"say": "Çapraz sık!", "place": func():
			carry = null
			wheel.top_level = false
			wheel.position = wheel.get_meta("home")
			wheel.rotation = Vector3.ZERO}, 
	]

func _steps_oil(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var c: Vector3 = info["car"]
	var car: Node3D = sh["car"]
	var pan: Node3D = sh["pan"]
	var bottle: Node3D = sh["bottle"]
	var oil: CPUParticles3D = sh["oil"]
	var under: = c + Vector3(0.0, 0, 0.5)
	var lift: = c + Vector3(-1.6, 0, -1.2)
	var front: = c + Vector3(0, 0, float(sh["L"]) * 0.5 + 0.55)
	var pan_home: = c + Vector3(0.9, 0.04, -1.0)
	return [
		{"at": lift, "look": c, "text": "Lifti kaldır", "need": 3, "act": "jab", "snd": "engine", "vol": -14.0, "press": func(f): car.position.y = lerpf(0.0, 1.55, f)}, 
		{"at": Vector3(pan_home.x, 0, pan_home.z - 0.5), "text": "Atık yağ tavasını al", "need": 1, "act": "hook", "done": func(): _hold(pan, Vector3(0, -0.65, 0))}, 
		{"at": under, "look": under + Vector3(0, 1.5, 0), "text": "Tavayı altına koy, karter tapasını aç", "tool": "anahtar", "need": 3, "act": "hook", "snd": "reload", "vol": -9.0, 
			"say": "Tapayı yavaş aç!", "place": func():
			carry = null
			pan.global_position = under + Vector3(0, 0.04, 0.3)}, 
		{"wait": 3.5, "text": "Yağ boşalıyor, bekle", "start": func():
			oil.global_position = under + Vector3(0, 1.52, 0.3)
			oil.emitting = true, "done": func(): oil.emitting = false}, 
		{"at": under, "text": "Dolu tavayı al", "need": 1, "act": "hook", "done": func(): _hold(pan, Vector3(0, -0.55, 0))}, 
		{"at": (info["drum"] as Vector3) + Vector3(-0.6, 0, 0), "look": info["drum"], "text": "Atık yağı fıçıya dök", "need": 2, "act": "jab", 
			"place": func():
			oil.global_position = (info["drum"] as Vector3) + Vector3(0, 1.05, 0)
			oil.emitting = true, "done": func():
			oil.emitting = false
			carry = null
			pan.global_position = pan_home}, 
		{"at": lift, "look": c, "text": "Lifti indir", "need": 3, "act": "jab", "snd": "engine", "vol": -14.0, "press": func(f): car.position.y = lerpf(1.55, 0.0, f)}, 
		{"at": info["shelf"], "text": "Raftan yeni motor yağını al", "need": 1, "act": "hook", "done": func(): _hold(bottle)}, 
		{"at": front, "look": c, "text": "Kaputu aç, yeni yağı koy", "need": 3, "act": "jab", "say": "Çubuğa bak, fazla koyma.", "place": func():
			sh["hood"].visible = true
			oil.global_position = front + Vector3(0, 1.0, -0.5)
			oil.emitting = true, "done": func():
			oil.emitting = false
			sh["hood"].visible = false
			carry = null
			bottle.global_position = (info["shelf"] as Vector3) + Vector3(0, 1.0, 0)}, 
	]

func _steps_body(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var c: Vector3 = info["car"]
	var W: float = sh["W"]
	var sparks: CPUParticles3D = sh["sparks"]
	var panel: Node3D = sh["panel"]
	var spot: = c + Vector3( - (W * 0.5 + 0.55), 0, 0.6)
	var dent: = c + Vector3( - W * 0.5, 0.75, 0.6)
	var hs: Vector3 = info["hood_stand"]
	var htop: = hs + Vector3(0.85, 0.95, 0)
	var dspot: = c + Vector3(W * 0.5 + 0.6, 0, -0.3)
	return [
		{"at": spot, "look": dent, "text": "Çamurluktaki göçüğü çekiçle düzelt", "tool": "cekic", "need": 6, "act": "swing", "snd": "impact", "vol": -5.0}, 
		{"at": spot, "look": dent, "text": "Macunu zımparala", "tool": "zimpara", "need": 5, "act": "jab", "snd": "skid", "vol": -16.0, "fx": sparks, "place": func():
			sparks.global_position = dent + Vector3(0.05, -0.2, 0)
			sparks.direction = Vector3(-1, 0.3, 0)}, 
		{"at": info["welder"], "text": "Kaynak makinesini aç", "need": 1, "act": "hook", "snd": "reload", "vol": -12.0, "say": "Maskeyi indir, gözünü koru."}, 
		{"at": hs, "look": htop, "text": "Kaputtaki yırtığı kaynakla", "tool": "kaynak", "need": 5, "act": "jab", "snd": "skid", "vol": -14.0, "fx": sparks, "place": func():
			sparks.global_position = htop + Vector3(0, 0.1, 0)
			sparks.direction = Vector3(0, 1, 0)}, 
		{"at": info["panels"], "text": "Duvardaki yeni kapıyı al", "need": 1, "act": "hook", "done": func(): _hold(panel, Vector3(0, -0.4, 0))}, 
		{"at": dspot, "look": c, "text": "Kapıyı tak, menteşeleri ayarla", "tool": "anahtar", "need": 4, "act": "hook", "snd": "reload", "vol": -9.0, "place": func():
			carry = null
			panel.global_position = c + Vector3(W * 0.5 + 0.04, 0.75, -0.3)}, 
	]

func _steps_paint(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var c: Vector3 = info["car"]
	var W: float = sh["W"]
	var L: float = sh["L"]
	var gun: Node3D = sh["gun"]
	var mist: CPUParticles3D = sh["mist"]
	var paint: StandardMaterial3D = sh["paint"]
	var cols: Array = SanayiSystem.PAINTS.duplicate()
	var start_col: Color = paint.albedo_color
	var tgt: Color = cols[randi() % cols.size()]
	var tries: = 0
	while tgt.is_equal_approx(start_col) and tries < 8:
		tgt = cols[randi() % cols.size()]
		tries += 1
	var out: Array = [
		{"at": info["shelf"], "text": "Boya tabancasını al", "need": 1, "act": "hook", "done": func():
			_hold(gun, Vector3(0, 0.25, 0))
			(mist.mesh.material as StandardMaterial3D).albedo_color = Color(tgt.r, tgt.g, tgt.b, 0.35)}, 
	]
	var sides: = [[-1.0, -0.3, "Sol ön tarafı boya"], [-1.0, 0.3, "Sol arka tarafı boya"], [1.0, 0.3, "Sağ arka tarafı boya"], [1.0, -0.3, "Sağ ön tarafı boya"]]
	for i in sides.size():
		var sd: Array = sides[i]
		var sx: float = sd[0]
		var p: = c + Vector3(sx * (W * 0.5 + 0.7), 0, float(sd[1]) * L)
		var face: = c + Vector3(sx * W * 0.5, 0.7, float(sd[1]) * L)
		var k0: = float(i) / sides.size()
		var k1: = float(i + 1) / sides.size()
		out.append({"at": p, "look": face, "text": sd[2], "need": 3, "act": "jab", "snd": "whoosh", "vol": -12.0, "fx": mist, "place": func():
			mist.global_position = face + Vector3(sx * 0.55, 0.15, 0)
			mist.direction = Vector3( - sx, 0, 0), 
			"press": func(f): paint.albedo_color = start_col.lerp(tgt, lerpf(k0, k1, f)), 
			"say": "Tabancayı uzak tut." if i == 0 else ""})
	out.append({"at": info["shelf"], "text": "Tabancayı rafa koy", "need": 1, "act": "hook", "done": func():
		carry = null
		gun.global_position = (info["shelf"] as Vector3) + Vector3(0, 1.0, 0)
		sh["target_col"] = tgt})
	for st in out:
		if st.has("say") and str(st["say"]) == "":
			st.erase("say")
	return out

func _steps_engine(sh: Dictionary) -> Array:
	var info: Dictionary = sh["info"]
	var c: Vector3 = info["car"]
	var L: float = sh["L"]
	var front: = c + Vector3(0, 0, L * 0.5 + 0.55)
	var door: = c + Vector3( - float(sh["W"]) * 0.5 - 0.6, 0, -0.2)
	var box: Node3D = sh["box"]
	var bat: Node3D = sh["battery"]
	var bat_home: Vector3 = sh["battery_home"]
	var smoke: CPUParticles3D = sh["smoke"]
	return [
		{"at": front, "look": c + Vector3(0, 0.6, 0), "text": "Eski bujileri sök", "tool": "anahtar", "need": 4, "act": "hook", "snd": "reload", "vol": -9.0}, 
		{"at": info["parts"], "text": "Raftan yeni buji kutusunu al", "need": 1, "act": "hook", "done": func(): _hold(box, Vector3(0, -0.35, 0))}, 
		{"at": front, "look": c + Vector3(0, 0.6, 0), "text": "Yeni bujileri tak", "tool": "anahtar", "need": 4, "act": "hook", "snd": "reload", "vol": -9.0, "say": "Çok sıkma, diş yalar.", "place": func():
			carry = null
			box.global_position = front + Vector3(0.6, 0.15, 0.2)}, 
		{"at": Vector3(bat_home.x - 0.6, 0, bat_home.z), "text": "Şarjdaki aküyü al", "need": 1, "act": "hook", "done": func(): _hold(bat, Vector3(0, -0.3, 0))}, 
		{"at": front, "look": c + Vector3(0, 0.6, 0), "text": "Aküyü yerine koy, kutup başlarını sık", "tool": "anahtar", "need": 3, "act": "hook", "snd": "reload", "vol": -9.0, "place": func():
			carry = null
			bat.global_position = c + Vector3(0.3, 0.85, L * 0.32)}, 
		{"at": door, "look": c, "text": "Kontağı çevir, motoru çalıştır", "need": 1, "act": "jab", "say": "Hadi bakalım, çevir!", "done": func():
			Sfx.play_at("engine", c, main, -4.0, 0.85)
			smoke.global_position = c + Vector3(0, 0.35, - L * 0.5 - 0.1)
			smoke.emitting = true
			get_tree().create_timer(2.0).timeout.connect( func(): smoke.emitting = false)}, 
	]
