class_name Hamambocegi
extends Node3D
## v0.89.0: Deliler Hastanesi'nin hamamböceği hastaları. İnternetteki yapay zekâ hamamböceği akımından
## ("Doktor yok mu doktor, adam ölüyor!", uzun "lülülülü" feryadı, hastane önlüğü) esinlenen 5 deli.
## Blender'da parça parça modellendi (gövde, 2 bacak, 4 kol, 2 anten, önlük/aksesuar); burada prosedürel canlandırılır.
## Küçük bir "akıl": akıl sağlığı (0–100) puanı, ruh hâli, durum makinesi (gez / dur / kriz / seans / sohbet).
## Akıl zamanla düşer; Deli Balmis'in seansları ve oyuncunun sakinleştirmesi yükseltir. Puan düştükçe kriz
## (kollar havada lülülü feryadı, zıplama, dönme) sıklaşır; yükseldikçe cümleleri aklı başında olur.

const DIR: = "res://assets/models/bocek/"
const HIP_Y: = 0.56

signal said(who: Node3D, text: String)

var pid: = ""
var display_name: = ""
var data: Dictionary = {}
var main: Node
var player: Node3D
var points: Array = []          # dünya koordinatında gezinti noktaları (oda içi)
var akil: = 30.0
var state: = "dur"
var interact: Interactable

var _body: Node3D
var _legs: Array = []
var _arms: Array = []           # [pivot, taraf(+1 sağ / −1 sol), ön mü]
var _ants: Array = []
var _bubble: Label3D
var _t: = 0.0
var _st: = 2.0                  # durum sayacı
var _tgt: = Vector3.ZERO
var _spd: = 0.0
var _phase: = 0.0
var _yaw: = 0.0
var _look_at: Node3D = null     # seans / sohbet sırasında bakacağı kişi
var _talk_t: = 0.0
var _mumble: = 6.0
var _greet_cd: = 0.0
var _krizler: = 0
## v0.92.0: yerinden ayrılmayan böcek (ikili diyalog çifti), diyalog kilidi ve diyalogdaki zıplama
var sabit: = false
## v0.93.1: tavanda baş aşağı asılı böcek (ayakları tavanda); kafası ampul gibi yanar (DeliHastalar lamba sahnesi)
var tavan: = false
const TAVAN_Y: = 5.0
var diyalogda: = false          # DeliHastalar ikili diyaloğu oynatırken gezinme/feryat durur
var zipla: = false              # yerinde hoplar (krizdeki gibi), dönmeden
var karsi: Node3D = null        # diyalogda baktığı böcek
## v0.93.0: ses karışmasın — aynı anda yalnız bir böceğin gerçek sesi çalar; böcek ancak oyuncu yanına gelince konuşur
static var _ses_sahibi: Hamambocegi = null
static var sahne: = false        # lamba sahnesi oynarken diğer böcekler laf atmaz (altyazı karışmasın)
const SES_YAKIN: = 6.5           # bu mesafeye girince kendi repliğini söyler
const SES_DUYMA: = 11.0          # 3B sesin duyulduğu en uzak mesafe
var _yakindi: = false
var _yakin_cd: = 0.0
var _kos_soz: = ""               # doktor: hedefe koşunca söyleyeceği söz
var _kos: = false

static var _meshes: Dictionary = {}

static func _mesh(nm: String) -> ArrayMesh:
	if _meshes.has(nm):
		return _meshes[nm]
	var m: ArrayMesh = ShopInteriors.glb_mesh(DIR + nm + ".glb")
	if m != null:
		m = m.duplicate()
		for i in m.get_surface_count():
			var mat: Material = m.surface_get_material(i)
			if mat is BaseMaterial3D:
				var n: String = mat.resource_name
				if n.begins_with("giysi") or n.begins_with("mendil") or n.begins_with("folyo"):
					var d: BaseMaterial3D = (mat as BaseMaterial3D).duplicate()
					d.cull_mode = BaseMaterial3D.CULL_DISABLED
					m.surface_set_material(i, d)
	_meshes[nm] = m
	return m

func _mi(parent: Node3D, nm: String, pos: Vector3 = Vector3.ZERO, mirror: bool = false) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = _mesh(nm)
	mi.position = pos
	if mirror:
		mi.scale = Vector3(-1, 1, 1)
	parent.add_child(mi)
	return mi

func setup(m: Node, d: Dictionary, pts: Array) -> void:
	main = m
	data = d
	pid = d["id"]
	display_name = d["ad"]
	points = pts
	akil = float(d.get("akil", 30.0))
	player = main.player
	scale = Vector3.ONE * 1.12      # Balmis'in omzuna gelen boy
	_body = Node3D.new()
	add_child(_body)
	_mi(_body, "bocek_govde_g")      # v0.89.2: giyinik gövde (kanat/kalkan/kuyruk giysiden taşmasın)
	var giysi: String = d.get("giysi", "bornoz")
	var kol_giysi: = "kol_" + giysi
	var has_kol: = ResourceLoader.exists(DIR + kol_giysi + ".glb")
	_mi(_body, giysi)
	for a in d.get("aks", []):
		_mi(_body, a)
	# bacaklar (kalça pivotları) — gövdeye değil köke bağlı ki gövde zıplarken ayaklar yerde kalsın
	for s in [1.0, -1.0]:
		var lp: = Node3D.new()
		lp.position = Vector3(0.1 * s, HIP_Y, 0)
		add_child(lp)
		_mi(lp, "bocek_bacak", Vector3.ZERO, s < 0)
		_legs.append(lp)
	# 4 kol: orta (omuz) ve ön (göğüs) çifti; deli gömleğinde kollar gömleğin içinde
	if giysi != "deli_gomlegi":
		for k in 2:
			for s in [1.0, -1.0]:
				var ap: = Node3D.new()
				ap.position = Vector3(0.165 * s, 0.97, 0.02) if k == 0 else Vector3(0.145 * s, 1.06, 0.07)
				_body.add_child(ap)
				_mi(ap, "bocek_kol", Vector3.ZERO, s < 0)
				if has_kol:
					_mi(ap, kol_giysi, Vector3.ZERO, s < 0)       # v0.89.1: kolluk kolla birlikte oynar
				if k == 1 and s > 0 and d.get("mendil", false):
					_mi(ap, "mendil", Vector3(0.03, -0.43, 0.12))
				if k == 1 and s < 0 and d.get("pano", false):
					_mi(ap, "pano", Vector3(-0.02, -0.4, 0.14))
				_arms.append([ap, s, k == 1])
	for s in [1.0, -1.0]:
		var np: = Node3D.new()
		np.position = Vector3(0.04 * s, 1.27, 0.14)
		_body.add_child(np)
		_mi(np, "bocek_anten", Vector3.ZERO, s < 0)
		_ants.append(np)
	_bubble = Label3D.new()
	_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_bubble.font_size = 30
	_bubble.pixel_size = 0.0072
	_bubble.outline_size = 10
	_bubble.position = Vector3(0, 2.05, 0)
	_bubble.width = 380
	_bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble.visible = false
	add_child(_bubble)
	var cs: = StaticBody3D.new()
	cs.collision_layer = 1 << 3
	cs.collision_mask = 0
	var sh: = CollisionShape3D.new()
	var cap: = CapsuleShape3D.new()
	cap.radius = 0.26
	cap.height = 1.3
	sh.shape = cap
	sh.position = Vector3(0, 0.65, 0)
	cs.add_child(sh)
	add_child(cs)
	tavan = bool(d.get("tavan", false))
	sabit = tavan or bool(d.get("sabit", false))
	interact = Interactable.create(self, Vector3(0, 0.9, 0), 3.8 if tavan else 2.0, "Konuş: " + display_name, "bocek", self)
	if tavan:
		position.y = TAVAN_Y
	_yaw = randf() * TAU
	_mumble = randf_range(4.0, 12.0)

# ------------------------------------------------------------------ konuşma
func tier() -> String:
	return "deli" if akil < 40.0 else ("orta" if akil < 75.0 else "iyi")

## v0.93.3: tavanda asılıyken "lülülü" derken yerinde oynar — gövde sabit kalır; yalnız kollar sırayla yukarı aşağı,
## bacaklar tavanda tepinir, antenler titrer
func _dans(delta: float) -> void:
	_phase += delta * 9.0
	var b: = _t * 8.0
	(_legs[0] as Node3D).rotation = Vector3(sin(b) * 0.45, 0, 0.1)
	(_legs[1] as Node3D).rotation = Vector3(-sin(b) * 0.45, 0, -0.1)
	_body.position = Vector3.ZERO
	_body.rotation = Vector3.ZERO
	for a in _arms:
		var ap: Node3D = a[0]
		var s: float = a[1]
		var front: bool = a[2]
		var ph: = (0.0 if s > 0 else PI) + (0.0 if front else PI * 0.5)
		ap.rotation = Vector3(-1.7 + sin(b + ph) * 1.0, 0, (0.55 + sin(b * 0.5 + ph) * 0.25) * s)
	for i in _ants.size():
		var np: Node3D = _ants[i]
		np.rotation = Vector3(sin(_t * 12.0 + i * 1.7) * 0.3, 0, sin(_t * 9.0 + i) * 0.25 * (1.0 if i == 0 else -1.0))

## hareket ediyor mu (yürüyor / krizde / zıplıyor) — hareket sensörlü lamba buna bakar
func moving() -> bool:
	return zipla or state == "kriz" or (state == "gez" and _spd > 0.1)

func say(text: String, dur: float = 3.4, clip: String = "", force: bool = false) -> void:
	if Engine.has_meta("hirt_trailer"):
		return
	var snd0: AudioStream = null
	if is_inside_tree():
		snd0 = load(SES_DIR + clip) if clip != "" and ResourceLoader.exists(SES_DIR + clip) else _ses_for(text)
	if snd0 != null and not force and _ses_mesgul():
		return                        # başka bir böceğin gerçek sesi çalıyor: üst üste binmesin
	if snd0 != null:
		_ses_sahibi = self
	_bubble.text = text
	_bubble.modulate = Color(1, 0.95, 0.75, 1)
	_bubble.visible = true
	var tw: = _bubble.create_tween()
	tw.tween_interval(dur)
	tw.tween_property(_bubble, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func(): if _bubble.modulate.a < 0.05: _bubble.visible = false)
	_talk_t = minf(dur, 2.6)
	if is_inside_tree():
		var snd: AudioStream = snd0
		if snd != null:
			_play(snd)
			_talk_t = maxf(_talk_t, snd.get_length())
		else:
			Sfx.babble_at(global_position, self, false)
	said.emit(self, text)

## v0.89.3: gerçek ses dosyası varsa (assets/ses/bocek/<id>_<feryat sırası>.ogg/.mp3/.wav) mırıltı yerine o çalar.
## İnternetteki orijinal sesler kullanıcı tarafından eklendiğinde buraya düşer; yoksa eski mırıltı sesi.
const SES_DIR: = "res://assets/ses/bocek/"
func _ses_for(text: String) -> AudioStream:
	var arr: Array = data.get("feryat", [])
	var i: = arr.find(text)
	if i < 0:
		return null
	for ext in ["ogg", "mp3", "wav"]:
		var pth: = "%s%s_%d.%s" % [SES_DIR, data.get("ses_id", pid), i, ext]
		if ResourceLoader.exists(pth):
			return load(pth)
	return null

static func _ses_mesgul() -> bool:
	return _ses_sahibi != null and is_instance_valid(_ses_sahibi) and _ses_sahibi._ap != null and _ses_sahibi._ap.playing

var _ap: AudioStreamPlayer3D
func _play(st: AudioStream) -> void:
	if _ap == null:
		_ap = AudioStreamPlayer3D.new()
		_ap.unit_size = 3.0
		_ap.max_distance = SES_DUYMA
		_ap.position = Vector3(0, 1.2, 0)
		add_child(_ap)
	_ap.stream = st
	_ap.play()

func line(kind: String) -> String:
	var arr: Array = data.get(kind, [])
	return arr.pick_random() if not arr.is_empty() else "..."

## Balmis'in sorusuna cevap (akıl düzeyine göre)
func answer() -> String:
	return line("cevap_" + tier())

## doktor: hedefe koş, varınca söyle
func kos(to: Vector3, soz: String) -> void:
	if state == "seans":
		return
	state = "gez"
	_tgt = to
	_st = 14.0
	_kos = true
	_kos_soz = soz

func kriz() -> void:
	state = "kriz"
	_st = randf_range(3.0, 4.5)
	_krizler += 1
	say(line("feryat"), 3.0)
	if _ap != null and _ap.playing and _ap.stream != null:
		_st = maxf(_st, _ap.stream.get_length())      # gerçek ses bitene kadar kriz sürer

## Deli Balmis seansı başlarken/biterken
func seans_basla(balmis: Node3D) -> void:
	state = "seans"
	_look_at = balmis
	_st = 999.0

func seans_bitti(kazanc: float) -> void:
	akil = clampf(akil + kazanc, 0.0, 100.0)
	_look_at = null
	state = "dur"
	_st = randf_range(3.0, 6.0)

# ------------------------------------------------------------------ oyuncu ile sohbet (E)
func on_talk() -> void:
	if main == null:
		return
	state = "sohbet"
	_look_at = player
	_st = 8.0
	var t: = tier()
	var durum: String = {"deli": "Tam deli", "orta": "Toparlanıyor", "iyi": "Neredeyse iyileşti"}[t]
	main.hud.show_dialog("%s · Akıl: %%%d (%s)" % [display_name, int(akil), durum], line("oyuncu_" + t), [
		["Sakin ol kardeşim, geçecek.", func():
			akil = minf(100.0, akil + 4.0)
			main.hud.show_dialog(display_name, line("sakin"), [["Kendine iyi bak", Callable()]])],
		["Hadi bir \"lülülü\" yap!", func():
			akil = maxf(0.0, akil - 6.0)
			kriz()],
		["Balmis seni iyileştirebilecek mi?", func():
			main.hud.show_dialog(display_name, line("balmis"), [["Göreceğiz", Callable()]])],
		["Görüşürüz", Callable()]])

# ------------------------------------------------------------------ akıl (durum makinesi)
func _pick_target() -> void:
	if points.is_empty():
		_tgt = global_position
		return
	var best: Vector3 = points.pick_random()
	for i in 3:
		var c: Vector3 = points.pick_random()
		if c.distance_to(global_position) > best.distance_to(global_position):
			best = c
	_tgt = best

func _process(delta: float) -> void:
	_t += delta
	_st -= delta
	_talk_t = maxf(0.0, _talk_t - delta)
	_greet_cd = maxf(0.0, _greet_cd - delta)
	# akıl yavaş yavaş kaçar (deli kalmaya meyilli)
	if not data.get("doktor", false):
		akil = maxf(0.0, akil - delta * 0.04)
	var pd: = 99.0
	if player != null:
		pd = global_position.distance_to(player.global_position)
		if tavan:
			pd = Vector2(global_position.x - player.global_position.x, global_position.z - player.global_position.z).length()
	if pd > 45.0 and state != "seans":
		return                       # uzaktayken düşünmez / oynamaz
	var walk: = 0.0
	if diyalogda and state in ["dur", "gez"]:
		state = "dur"
		_st = 1.0
		if karsi != null and is_instance_valid(karsi):
			var tk: = karsi.global_position - global_position
			_yaw = lerp_angle(_yaw, atan2(tk.x, tk.z), minf(1.0, delta * 5.0))
	if sabit and state == "gez" and not _kos:
		state = "dur"
		_st = randf_range(2.0, 5.0)
	match state:
		"gez":
			var to: = _tgt - global_position
			to.y = 0.0
			if to.length() < (1.3 if _kos else 0.25) or _st <= 0.0:
				state = "dur"
				if _kos:
					_kos = false
					if _kos_soz != "":
						say(_kos_soz, 3.6)
					_kos_soz = ""
				_st = randf_range(1.5, 5.0) if tier() != "deli" else randf_range(0.8, 3.0)
			else:
				var vmax: = 0.75 if tier() == "iyi" else (1.0 if tier() == "orta" else 1.35)
				if _kos:
					vmax = 2.3
				_spd = move_toward(_spd, vmax, delta * 2.5)
				global_position += to.normalized() * minf(_spd * delta, to.length())
				_yaw = lerp_angle(_yaw, atan2(to.x, to.z), minf(1.0, delta * 7.0))
				walk = _spd / 1.0
		"dur":
			_spd = 0.0
			if _st <= 0.0:
				var r: = randf()
				var kriz_p: = 0.45 if tier() == "deli" else (0.15 if tier() == "orta" else 0.03)
				if pd > SES_YAKIN:
					kriz_p = 0.0               # v0.93.0: uzaktayken kendi kendine bağırmaz
				if tavan:
					kriz_p = 0.0               # v0.93.3: tavandaki böcek yerinde durur, dönmez
				if r < kriz_p:
					kriz()
				else:
					state = "gez"
					_pick_target()
					_st = 12.0
		"kriz":
			if not tavan:
				_yaw += delta * (5.0 if int(_t * 0.7) % 2 == 0 else -4.0) * (1.0 if data.get("doner", true) else 0.2)
			if _st <= 0.0:
				state = "dur"
				_st = randf_range(1.5, 3.0)
		"seans", "sohbet":
			if _look_at != null and is_instance_valid(_look_at):
				var to2: = _look_at.global_position - global_position
				_yaw = lerp_angle(_yaw, atan2(to2.x, to2.z), minf(1.0, delta * 6.0))
			if state == "sohbet" and _st <= 0.0:
				state = "dur"
				_look_at = null
				_st = 2.0
	# v0.93.0: oyuncu yanına gelince kendi repliğini (gerçek ses) söyler — her böcek ayrı, sırayla
	_yakin_cd = maxf(0.0, _yakin_cd - delta)
	var yakin: = pd < SES_YAKIN
	if yakin and not _yakindi and _yakin_cd <= 0.0 and state in ["dur", "gez"] and not diyalogda and not sahne and not data.get("doktor", false) and not sabit:
		if not _ses_mesgul():
			_yakin_cd = 25.0
			_look_at = player
			kriz()
	_yakindi = yakin
	# oyuncu yaklaşınca selam / laf atma
	if pd < 3.2 and state in ["dur", "gez"] and _greet_cd <= 0.0 and not diyalogda and not sahne:
		_greet_cd = randf_range(10.0, 16.0)
		state = "sohbet"
		_look_at = player
		_st = 4.0
		say(line("selam_" + tier()), 3.2)
	_mumble -= delta
	if _mumble <= 0.0:
		_mumble = randf_range(9.0, 18.0) if tier() == "deli" else randf_range(16.0, 30.0)
		if pd < SES_YAKIN and state in ["dur", "gez"] and not diyalogda and not sahne:
			say(line("feryat") if tier() == "deli" and randf() < 0.6 else line("mirilti_" + tier()), 3.0)
	if tavan:
		# v0.93.3: baş aşağı asılı ve yerinde sabit — sallanmaz, dönmez, yer değiştirmez
		rotation = Vector3(0.0, _yaw, PI)
	else:
		rotation.y = _yaw
	_animate(delta, walk)

func _animate(delta: float, walk: float) -> void:
	var kr: = state == "kriz" or zipla
	if tavan and kr:
		_dans(delta)
		return
	# v0.93.3: diyalogda aşağıda duran böcek (doktor) kıpırdamadan konuşur: el kol hareketi, gövde sallanması yok
	var durgun: = diyalogda and not tavan
	_phase += delta * (2.0 + walk * 7.5) if not kr else delta * 14.0
	var w: = clampf(walk, 0.0, 1.4)
	# bacaklar: yürüyüşte karşılıklı salınım; krizde yerinde tepinme
	var la: = sin(_phase) * 0.55 * w
	if kr:
		la = sin(_phase) * 0.35
	(_legs[0] as Node3D).rotation = Vector3(la, 0, 0.04)
	(_legs[1] as Node3D).rotation = Vector3(-la, 0, -0.04)
	# gövde: yürürken zıplama ve yalpalama; krizde hoplama; boştayken sallanma (deli)
	var bob: = absf(sin(_phase)) * 0.045 * w
	var sway: = sin(_t * 1.6) * (0.06 if tier() == "deli" else 0.025)
	if kr:
		bob = absf(sin(_phase * 0.5)) * 0.16
	_body.position = Vector3(0, bob, 0)
	if durgun:
		sway = 0.0
	_body.rotation = Vector3(-0.06 * w + (0.15 if _talk_t > 0.0 and not durgun else 0.0) * sin(_t * 9.0) * 0.3, 0, sway + sin(_phase) * 0.05 * w)
	# kollar
	for a in _arms:
		var ap: Node3D = a[0]
		var s: float = a[1]
		var front: bool = a[2]
		var rx: = 0.0
		var rz: = 0.15
		if kr:
			rx = -2.5 + sin(_t * 17.0 + (1.0 if front else 0.0) + s) * 0.5
			rz = 0.5 + sin(_t * 13.0 + s) * 0.3
		elif _talk_t > 0.0 and not durgun:
			rx = -0.9 + sin(_t * 7.0 + s * 1.3 + (0.8 if front else 0.0)) * 0.55
			rz = 0.3
		elif w > 0.05:
			rx = sin(_phase + (0.0 if s > 0 else PI) + (PI if front else 0.0)) * 0.6 * w
			rz = 0.2
		elif durgun:
			rx = -0.2
		else:
			rx = -0.25 + sin(_t * 1.3 + (1.0 if front else 0.0)) * 0.1
		if data.get("pano", false) and front and s < 0 and not kr:
			rx = -1.15 + sin(_t * 1.1) * 0.05      # doktor: panoyu göğüs hizasında tutar
			rz = 0.05
		if data.get("mendil", false) and front and s > 0 and (w < 0.05 or kr):
			rx = -2.7 + sin(_t * 6.0) * 0.25          # halaycı: mendil hep havada
			rz = 0.35 + sin(_t * 6.0) * 0.2
		ap.rotation = Vector3(rx, 0, rz * s)
	# antenler: sürekli kıpır kıpır
	for i in _ants.size():
		var np: Node3D = _ants[i]
		var sp: = 3.0 if not kr else 11.0
		np.rotation = Vector3(sin(_t * sp + i * 1.7) * 0.25, 0, sin(_t * sp * 0.7 + i) * 0.18 * (1.0 if i == 0 else -1.0))
