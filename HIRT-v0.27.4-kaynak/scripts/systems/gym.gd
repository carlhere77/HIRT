extends Node
## v0.24.3: Demir Spor Salonu — ücretsiz, 12 aletin hepsi kullanılabilir.
## Her alet günde bir kez çalıştırılır; her antrenman Kondisyon ya da Güç puanı verir (4 puan = 1 seviye, en çok 5).

const PER_LEVEL: = 4
const STAMINA_COST: = 22.0

## id: [ad, kategori, dakika, metin]
const STATIONS: = {
	"kosu": ["Koşu bandı", "kondisyon", 30, "Bandı 12'ye açtın, yarım saat koştun. Ekranda 5,8 km yazıyor; tişört sırılsıklam."],
	"bisiklet": ["Kondisyon bisikleti", "kondisyon", 30, "Direnci yükselttin, yokuş çıkar gibi pedal çevirdin. Bacaklar yanıyor."],
	"kurek": ["Kürek makinesi", "kondisyon", 20, "Çek, it, çek, it... 2000 metreyi bitirdin. Sırtın ve kolların titriyor."],
	"ip": ["Atlama ipi ve step", "kondisyon", 15, "Üç tur ip, üç tur step. Hoca Tarık saydı: \"Ayakların hafiflemiş evlat.\""],
	"ring": ["Ringde 1'e 1 idman", "guc", 30, "Antrenör Cüneyt'le üç raunt: o pençeyi tuttu sen vurdun, o saldırdı sen kaçtın. Ter içinde kaldın."],
	"hiztopu": ["Hız topu", "kondisyon", 15, "Tak-tak-tak-tak... Ritmi tutturdun; gözlerin ve ellerin hızlandı."],
	"torba": ["Kum torbası", "guc", 20, "Sol-sol-sağ, kroşe, aparkat. Torba zincirinde sallanıyor, eldivenler ıslak."],
	"bench": ["Bench press", "guc", 25, "Beş set, sekiz tekrar. Son tekrarda Hoca Tarık barı tuttu: \"Kalk! Kalk!\""],
	"squat": ["Squat kafesi", "guc", 25, "Barı omzuna aldın, beş set squat. Merdiven çıkmak yarın zor olacak."],
	"dambil": ["Dambıl rafı", "guc", 20, "Biceps, omuz, yan açış... Aynada kollarına bir bakış attın."],
	"lat": ["Lat pulldown / kablo", "guc", 20, "Kabloyu göğsüne çektin; sırtındaki kaslar ilk kez kendini belli etti."],
	"leg": ["Leg press", "guc", 20, "Platforma iki plaka daha taktın, dört set bastın. Bacakların demir gibi."],
	"barfiks": ["Barfiks barı", "guc", 15, "Asıldın, çekildin. Son tekrarda çenen barı zor geçti ama geçti."],
}

var main: Node

func setup(m: Node) -> void:
	main = m
	var P: Dictionary = main.world.points
	for id in STATIONS:
		if P.has("gym_" + id):
			Interactable.create(main, P["gym_" + id] + Vector3(0, 1.0, 0), 0.85, "%s · çalış" % STATIONS[id][0], "gym", id)
	# v0.78.0: diğer spor salonları da Demir Spor Salonu gibi çalışır — aletler "<alet>@<salon>" anahtarıyla
	for k in P.get("gym_sites", []):
		var full: String = str(k)
		var base: String = full.split("@")[0]
		if STATIONS.has(base) and P.has("gym_" + full):
			Interactable.create(main, P["gym_" + full] + Vector3(0, 1.0, 0), 0.85, "%s · çalış" % STATIONS[base][0], "gym", full)

func level(key: String) -> int:
	return int(Game.flags.get(key, 0))

func points(key: String) -> int:
	return int(Game.flags.get(key + "_xp", 0))

func used_today(id: String) -> bool:
	return int(Game.flags.get("gym_" + id + "_gun", -1)) == Game.day

func _bar(key: String) -> String:
	var lvl: = level(key)
	if lvl >= 5:
		return "%s: 5/5 (zirve)" % ("Kondisyon" if key == "kondisyon" else "Güç")
	var p: = points(key)
	return "%s: %d/5   [%s%s] %d/%d" % ["Kondisyon" if key == "kondisyon" else "Güç", lvl, "■".repeat(p), "□".repeat(PER_LEVEL - p), p, PER_LEVEL]

func progress_text() -> String:
	var free: = 0
	for id in STATIONS:
		if not used_today(id):
			free += 1
	return "%s\n%s\nBugün kullanabileceğin alet: %d/%d" % [_bar("kondisyon"), _bar("guc"), free, STATIONS.size()]

## v0.28.1: her alette gerçek antrenman: karakter aletin üstünde hareketi yapar, altta ritim çubuğu çıkar.
## İmleç yeşil bölgedeyken [E]'ye basınca tekrar sayılır. 8 denemede 5 isabet = antrenman tamam.
const REPS_NEED: = 5
const TRIES: = 8
var sess: = ""
var _t: = 0.0
var _cur: = 0.0
var _dir: = 1.0
var _zone: = Vector2(0.4, 0.55)
var _hits: = 0
var _tries: = 0
var _flash: = 0.0
var _flash_ok: = false
var _rep_kick: = 0.0
var _end_t: = -1.0
var _ui: CanvasLayer
var _bar_ui: Control

func session_active() -> bool:
	return sess != ""

var _full: = ""

func use(full_id: String) -> void:
	var id: String = full_id.split("@")[0]
	if not STATIONS.has(id) or sess != "":
		return
	var s: Array = STATIONS[id]
	var hud: HUD = main.hud
	if used_today(id):
		hud.show_notify("%s bugün tamam. Kas dinlenince büyür; yarın yine gel." % s[0])
		return
	if Game.stamina < STAMINA_COST:
		hud.show_dialog("Hoca Tarık", "Nefesin kesilmiş evlat. Biraz otur, su iç, bir şey ye; sonra devam.", [["Tamam", Callable()]])
		return
	var P: Dictionary = main.world.points
	var pos: Vector3 = P.get("gymm_" + full_id, P.get("gym_" + full_id, main.player.global_position))
	var yaw: float = float(P.get("gymmy_" + full_id, P.get("gymy_" + full_id, 0.0)))
	_full = full_id
	main.player.teleport(pos + Vector3(0, 0.02, 0), yaw)
	main.player.velocity = Vector3.ZERO
	main.player.model.rotation.y = yaw
	sess = id
	_t = 0.0
	_cur = 0.0
	_dir = 1.0
	_hits = 0
	_tries = 0
	_end_t = -1.0
	_new_zone()
	var m: HumanModel = main.player.model
	m.set_pose("sit" if id in ["bisiklet", "kurek", "lat", "leg"] else "")
	if id == "ring":
		DovusSalonu.ring_begin(main, full_id)
	_show_ui(true)
	hud.show_notify("%s: imleç YEŞİL bölgedeyken [%s] — %d tekrar" % [s[0], Settings.key_name("interact"), REPS_NEED])

func _new_zone() -> void:
	# seviye arttıkça bölge daralır, imleç hızlanır
	var lvl: = level(STATIONS[sess][1]) if sess != "" else 0
	var w: = clampf(0.2 - lvl * 0.025, 0.08, 0.2)
	if sess in ["torba", "ring", "hiztopu"] and Game.flags.get("eldiven_takili", false) and Game.has_item("boks_eldiveni"):
		w *= 1.25   # v0.78.1: eldivenle torbaya/pençeye güvenle vurulur
	var c: = randf_range(0.18, 0.82)
	_zone = Vector2(c - w * 0.5, c + w * 0.5)

func _speed() -> float:
	return 0.75 + level(STATIONS[sess][1]) * 0.12 + _tries * 0.03

## [E] basıldı
func press() -> void:
	if sess == "" or _end_t >= 0.0:
		return
	_tries += 1
	var ok: = _cur >= _zone.x and _cur <= _zone.y
	_flash = 0.35
	_flash_ok = ok
	if ok:
		_hits += 1
		_rep_kick = 1.0
		Sfx.play("punch" if sess in ["torba", "hiztopu", "ring"] else "click", -8.0, randf_range(0.9, 1.1))
		var pm: HumanModel = main.player.model
		var fw: = Vector3(sin(pm.rotation.y), 0, cos(pm.rotation.y))
		if sess == "torba":
			HeavyBag.strike(main.player.global_position, fw, 1.4, 1.3)   # isabetli tekrar: torba sert sallanır
		elif sess == "ring":
			DovusSalonu.ring_hit(true)
	else:
		Sfx.play("dry", -10.0, 0.8)
	if _hits >= REPS_NEED or _tries >= TRIES or (TRIES - _tries) < (REPS_NEED - _hits):
		_end_t = 0.7
	else:
		_new_zone()

func _process(delta: float) -> void:
	if sess == "":
		return
	_t += delta
	_flash = maxf(0.0, _flash - delta)
	_rep_kick = maxf(0.0, _rep_kick - delta * 2.2)
	if _end_t >= 0.0:
		_end_t -= delta
		if _end_t < 0.0:
			_finish()
			return
	else:
		_cur += _dir * _speed() * delta
		if _cur > 1.0:
			_cur = 1.0
			_dir = -1.0
		elif _cur < 0.0:
			_cur = 0.0
			_dir = 1.0
	if _bar_ui:
		_bar_ui.queue_redraw()

## oyuncunun fiziği yerine çağrılır: aletteki hareketi oynatır
func physics(delta: float) -> void:
	var m: HumanModel = main.player.model
	var id: = sess
	var p: = _t * TAU / 1.6      # tekrar ritmi
	var c: = (1.0 - cos(p)) * 0.5   # 0..1..0
	var kick: = _rep_kick
	m.position = Vector3.ZERO
	match id:
		"kosu":
			m.animate(3.6, delta)
		"ip":
			m.animate(0.0, delta)
			var hop: = absf(sin(_t * TAU * 1.4))
			m.position.y = hop * 0.11
			for side in [[m._sh_l, 1.0], [m._sh_r, -1.0]]:
				(side[0] as Node3D).rotation = Vector3(-0.35 + 0.25 * sin(_t * TAU * 1.4), 0, 0.55 * side[1])
			m._el_l.rotation = Vector3(-0.9, 0, 0)
			m._el_r.rotation = Vector3(-0.9, 0, 0)
			m._kn_l.rotation = Vector3(0.25 * hop, 0, 0)
			m._kn_r.rotation = Vector3(0.25 * hop, 0, 0)
		"torba", "ring":
			m.animate(0.0, delta)
			if m.action() == "":
				m.play_action(["jab", "hook", "jab", "uppercut", "body"][int(_t * 2.0) % 5], 0.5, 0.0, int(_t * 2.0) % 2 == 1)
				var fw2: = Vector3(sin(m.rotation.y), 0, cos(m.rotation.y))
				if id == "torba":
					HeavyBag.strike(main.player.global_position, fw2, 1.4, 0.45)
				else:
					DovusSalonu.ring_hit(false)
		"hiztopu":
			m.animate(0.0, delta)
			var a: = sin(_t * TAU * 3.0)
			m._sh_l.rotation = Vector3(-1.95 + 0.22 * a, 0, 0.35)
			m._sh_r.rotation = Vector3(-1.95 - 0.22 * a, 0, -0.35)
			m._el_l.rotation = Vector3(-1.5 + 0.3 * a, 0, 0)
			m._el_r.rotation = Vector3(-1.5 - 0.3 * a, 0, 0)
		"dambil":
			m.animate(0.0, delta)
			var cl: = (1.0 - cos(p)) * 0.5
			var cr: = (1.0 - cos(p + PI)) * 0.5
			m._sh_l.rotation = Vector3(-0.15 - 0.2 * cl, 0, 0.12)
			m._sh_r.rotation = Vector3(-0.15 - 0.2 * cr, 0, -0.12)
			m._el_l.rotation = Vector3(-0.15 - 2.0 * cl, 0, 0)
			m._el_r.rotation = Vector3(-0.15 - 2.0 * cr, 0, 0)
		"squat":
			m.animate(0.0, delta)
			var q: = c
			m._hip_l.rotation = Vector3(-1.45 * q, 0, 0)
			m._hip_r.rotation = Vector3(-1.45 * q, 0, 0)
			m._kn_l.rotation = Vector3(2.1 * q, 0, 0)
			m._kn_r.rotation = Vector3(2.1 * q, 0, 0)
			m._torso.rotation = Vector3(0.45 * q, 0, 0)
			m.position.y = -0.42 * q
			m._sh_l.rotation = Vector3(-2.7, 0, 0.9)
			m._sh_r.rotation = Vector3(-2.7, 0, -0.9)
			m._el_l.rotation = Vector3(-1.9, 0, 0)
			m._el_r.rotation = Vector3(-1.9, 0, 0)
		"barfiks":
			m.animate(0.0, delta)
			var u: = c
			m.position.y = 0.42 + 0.42 * u
			m._sh_l.rotation = Vector3(-2.95 + 0.6 * u, 0, 0.18)
			m._sh_r.rotation = Vector3(-2.95 + 0.6 * u, 0, -0.18)
			m._el_l.rotation = Vector3(-0.15 - 1.9 * u, 0, 0)
			m._el_r.rotation = Vector3(-0.15 - 1.9 * u, 0, 0)
			m._kn_l.rotation = Vector3(0.6, 0, 0)
			m._kn_r.rotation = Vector3(0.6, 0, 0)
			m._hip_l.rotation = Vector3(-0.15, 0, 0)
			m._hip_r.rotation = Vector3(-0.15, 0, 0)
		"bench":
			m.animate(0.0, delta)
			m.rotation.x = - PI * 0.5
			m.position.y = 0.52
			var pr: = c
			m._sh_l.rotation = Vector3(-1.55, 0, 0.35 - 0.25 * pr)
			m._sh_r.rotation = Vector3(-1.55, 0, -0.35 + 0.25 * pr)
			m._el_l.rotation = Vector3(-1.7 + 1.6 * pr, 0, 0)
			m._el_r.rotation = Vector3(-1.7 + 1.6 * pr, 0, 0)
			m._hip_l.rotation = Vector3(-1.4, 0, 0.2)
			m._hip_r.rotation = Vector3(-1.4, 0, -0.2)
			m._kn_l.rotation = Vector3(1.5, 0, 0)
			m._kn_r.rotation = Vector3(1.5, 0, 0)
		"bisiklet":
			m.animate(0.0, delta)
			m.position.y = 0.4
			var ph: = _t * TAU * 1.3
			m._hip_l.rotation = Vector3(-1.2 + 0.38 * sin(ph), 0, 0)
			m._hip_r.rotation = Vector3(-1.2 + 0.38 * sin(ph + PI), 0, 0)
			m._kn_l.rotation = Vector3(1.0 - 0.5 * sin(ph), 0, 0)
			m._kn_r.rotation = Vector3(1.0 - 0.5 * sin(ph + PI), 0, 0)
			m._torso.rotation = Vector3(0.35, 0, 0)
			m._sh_l.rotation = Vector3(-1.2, 0, 0.1)
			m._sh_r.rotation = Vector3(-1.2, 0, -0.1)
		"kurek":
			m.animate(0.0, delta)
			m.position.y = -0.18
			var pl: = c
			m._torso.rotation = Vector3(0.45 - 0.7 * pl, 0, 0)
			m._hip_l.rotation = Vector3(-1.5 + 0.9 * pl, 0, 0)
			m._hip_r.rotation = Vector3(-1.5 + 0.9 * pl, 0, 0)
			m._kn_l.rotation = Vector3(1.9 - 1.6 * pl, 0, 0)
			m._kn_r.rotation = Vector3(1.9 - 1.6 * pl, 0, 0)
			m._sh_l.rotation = Vector3(-1.45 + 0.9 * pl, 0, 0.08)
			m._sh_r.rotation = Vector3(-1.45 + 0.9 * pl, 0, -0.08)
			m._el_l.rotation = Vector3(-0.1 - 1.7 * pl, 0, 0)
			m._el_r.rotation = Vector3(-0.1 - 1.7 * pl, 0, 0)
		"lat":
			m.animate(0.0, delta)
			var lp: = c
			m._sh_l.rotation = Vector3(-2.95 + 1.1 * lp, 0, 0.35 + 0.3 * lp)
			m._sh_r.rotation = Vector3(-2.95 + 1.1 * lp, 0, -0.35 - 0.3 * lp)
			m._el_l.rotation = Vector3(-0.2 - 1.5 * lp, 0, 0)
			m._el_r.rotation = Vector3(-0.2 - 1.5 * lp, 0, 0)
		"leg":
			m.animate(0.0, delta)
			var lg: = c
			m._torso.rotation = Vector3(-0.45, 0, 0)
			m._hip_l.rotation = Vector3(-1.75 + 0.55 * lg, 0, 0.12)
			m._hip_r.rotation = Vector3(-1.75 + 0.55 * lg, 0, -0.12)
			m._kn_l.rotation = Vector3(1.9 - 1.6 * lg, 0, 0)
			m._kn_r.rotation = Vector3(1.9 - 1.6 * lg, 0, 0)
			m._sh_l.rotation = Vector3(-0.3, 0, 0.35)
			m._sh_r.rotation = Vector3(-0.3, 0, -0.35)
		_:
			m.animate(0.0, delta)
	if kick > 0.0 and m._head:
		m._head.rotation.x = -0.18 * kick

func _finish() -> void:
	var id: = sess
	var s: Array = STATIONS[id]
	var key: String = s[1]
	var hud: HUD = main.hud
	sess = ""
	_show_ui(false)
	if id == "ring":
		DovusSalonu.ring_end(main)
	var m: HumanModel = main.player.model
	m.position = Vector3.ZERO
	m.rotation.x = 0.0
	m.set_pose("")
	var P: Dictionary = main.world.points
	var fk: String = _full if _full != "" else id
	if P.has("gym_" + fk):
		main.player.teleport(P["gym_" + fk] + Vector3(0, 0.1, 0), float(P.get("gymy_" + fk, 0.0)))
	if _hits < REPS_NEED:
		Game.stamina = maxf(0.0, Game.stamina - STAMINA_COST * 0.4)
		Game.stamina_changed.emit(Game.stamina)
		hud.show_dialog("Hoca Tarık", "%d/%d tekrar. Ritmi tutturamadın evlat; acele etme, çubuğa bak, yeşile gelince bas. Bir daha dene." % [_hits, REPS_NEED], [["Tamam hocam", Callable()]])
		return
	Game.flags["gym_" + id + "_gun"] = Game.day
	Game.stamina = maxf(0.0, Game.stamina - STAMINA_COST)
	Game.stamina_changed.emit(Game.stamina)
	Game.day_time = minf(Game.day_time + float(s[2]) / 60.0, 23.95)
	var msg: String = s[3] + "\n(%d/%d isabet)" % [_hits, _tries]
	if level(key) < 5:
		var pnt: = points(key) + 1
		if pnt >= PER_LEVEL:
			Game.flags[key] = level(key) + 1
			Game.flags[key + "_xp"] = 0
			msg += "\n\nSEVİYE ATLADIN! %s artık %d/5. %s" % ["Kondisyon" if key == "kondisyon" else "Güç", level(key), "Koşarken ve vururken daha az yorulursun." if key == "kondisyon" else "Yumrukların ve sopan daha sert iner."]
			Sfx.play("cash", -4.0)
		else:
			Game.flags[key + "_xp"] = pnt
	else:
		msg += "\n\n(Bu alanda zirvedesin; antrenman formunu korur.)"
	hud.show_dialog("%s · %d dk" % [s[0], int(s[2])], msg + "\n\n" + progress_text(), [["Devam", Callable()]])

func _show_ui(on: bool) -> void:
	if on and _ui == null:
		_ui = CanvasLayer.new()
		_ui.layer = 20
		_bar_ui = RhythmBar.new()
		_bar_ui.gym = self
		_bar_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
		_bar_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ui.add_child(_bar_ui)
		add_child(_ui)
	if _ui:
		_ui.visible = on

class RhythmBar extends Control:
	var gym
	func _draw() -> void:
		if gym == null or gym.sess == "":
			return
		var vs: = get_viewport_rect().size
		var w: = minf(vs.x * 0.5, 720.0)
		var h: = 34.0
		var x0: = (vs.x - w) * 0.5
		var y0: = vs.y - 150.0
		var f: Font = ThemeDB.fallback_font
		var title: String = gym.STATIONS[gym.sess][0]
		draw_string(f, Vector2(x0, y0 - 14), "%s   tekrar %d/%d   deneme %d/%d" % [title, gym._hits, gym.REPS_NEED, gym._tries, gym.TRIES], HORIZONTAL_ALIGNMENT_LEFT, w, 20, Color(1, 1, 1))
		draw_rect(Rect2(x0 - 4, y0 - 4, w + 8, h + 8), Color(0, 0, 0, 0.65))
		draw_rect(Rect2(x0, y0, w, h), Color(0.18, 0.18, 0.2))
		var z: Vector2 = gym._zone
		draw_rect(Rect2(x0 + z.x * w, y0, (z.y - z.x) * w, h), Color(0.15, 0.78, 0.3))
		var cx: float = x0 + float(gym._cur) * w
		var col: = Color(1, 1, 1)
		if gym._flash > 0.0:
			col = Color(0.3, 1, 0.4) if gym._flash_ok else Color(1, 0.25, 0.2)
		draw_rect(Rect2(cx - 4, y0 - 8, 8, h + 16), col)
		for k in gym.REPS_NEED:
			var c: = Color(0.15, 0.78, 0.3) if k < gym._hits else Color(0.35, 0.35, 0.38)
			draw_circle(Vector2(x0 + w * 0.5 + (k - (gym.REPS_NEED - 1) * 0.5) * 26.0, y0 + h + 24), 8.0, c)

var _coach: = "Hoca Tarık"
## v0.78.0: mahalledeki küçük salonların hocaları da aynı düzenle konuşur (who: hocanın adı, small: dört aletli salon)
func keeper_talk(who: String = "Hoca Tarık", small: bool = false) -> void:
	_coach = who
	var aletler: = "Koşu bandı kondisyonu; kum torbası, bench ve dambıl gücü geliştirir." if small else "Koşu bandı, bisiklet, kürek, ip, hız topu kondisyonu; kum torbası, bench, squat, dambıl, lat, leg press, barfiks gücü geliştirir."
	main.hud.show_dialog(who, "Burada üyelik yok, para yok evlat. Mahallenin çocuğu ücretsiz çalışır. " + aletler + " Aletin başına geç, etkileşime bas. Her aleti günde bir kez kullan, fazlası sakatlar." + ("\nAğır aletlerin hepsi Çarşıbaşı'ndaki Demir Spor Salonu'nda." if small else "") + "\n\n" + progress_text(), [["Dövüş dersleri almak istiyorum.", _fight_lessons], ["Eyvallah hocam.", Callable()]])

## v0.64.0: Hoca Tarık'ın dövüş dersleri — stil ve hareket öğrenme (ücretli)
func _fight_lessons() -> void:
	var d: Dictionary = CombatProgression.data()
	var ch: Array = []
	for sid in CombatDB.lib().styles.keys():
		var st: Dictionary = CombatDB.style(sid)
		var own: bool = CombatProgression.own_style(sid)
		var cur: bool = CombatProgression.style() == sid
		var label: String = "Stil: %s%s" % [st["ad"], " (seçili)" if cur else (" — sahipsin" if own else " — %d ₺" % int(st["ucret"]))]
		ch.append([label, _style_pick.bind(sid)])
	ch.append(["Hareket öğren", _moves_menu])
	ch.append(["Sonra hocam.", Callable()])
	main.hud.show_dialog(_coach, "Dövüş seviyen %d (%d puan). Stil seç: her stilin gücü ve zayıflığı var. Seçili stil: %s." % [CombatProgression.level(), int(d.get("xp", 0)), CombatProgression.style_data().get("ad", "")], ch)

func _style_pick(sid: String) -> void:
	var st: Dictionary = CombatDB.style(sid)
	if CombatProgression.own_style(sid):
		CombatProgression.set_style(sid)
		main.hud.show_notify("Stil: %s" % st["ad"])
		return
	var fee: = int(st["ucret"])
	if Game.money < fee:
		main.hud.show_notify("Ders ücreti %d ₺ — paran yetmiyor." % fee)
		return
	if Game.spend(fee, "Dövüş dersi"):
		CombatProgression.buy_style(sid)
		main.hud.show_notify("Yeni stil: %s. %s" % [st["ad"], st["aciklama"]])

func _moves_menu() -> void:
	var ch: Array = []
	for mid in CombatProgression.MOVES.keys():
		var mv: Array = CombatProgression.MOVES[mid]
		var has: bool = CombatProgression.knows(mid)
		var need: int = int(mv[2])
		var lbl: String = "%s — %s" % [mv[0], "biliyorsun" if has else ("seviye %d gerek" % need if CombatProgression.level() < need else "%d ₺" % int(mv[1]))]
		ch.append([lbl, _learn_move.bind(mid)])
	ch.append(["Geri", _fight_lessons])
	main.hud.show_dialog("Hoca Tarık", "Hangi hareketi göstereyim? Öğrendiğin hareket kombolara girer.", ch)

func _learn_move(mid: String) -> void:
	var mv: Array = CombatProgression.MOVES[mid]
	if CombatProgression.knows(mid):
		main.hud.show_notify("Bu hareketi zaten biliyorsun: %s" % mv[3])
		return
	if CombatProgression.level() < int(mv[2]):
		main.hud.show_notify("Önce dövüş seviyeni yükselt (seviye %d)." % int(mv[2]))
		return
	if Game.spend(int(mv[1]), "Dövüş dersi"):
		CombatProgression.learn(mid)
		main.hud.show_notify("Öğrendin: %s. %s" % [mv[0], mv[3]])
	else:
		main.hud.show_notify("Ders ücreti %d ₺ — paran yetmiyor." % int(mv[1]))
