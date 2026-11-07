class_name ArsaBuilds
extends Node
## v0.27.3: Arsalarda inşaat — gün 1'de temel atılır, gün 10'da bina biter.
## Her gün bir aşama: temel → kolonlar → döşemeler → tuğla duvarlar → çatı ve pencereler → sıva → bitmiş bina.
## 08.00–18.00 arası işçiler (baretli) şantiyede çalışır; vinç ve iskele inşaat bitince kalkar.

var main: Node
var _sites: Array = []
var _built_stage: Dictionary = {}
var _roots: Dictionary = {}
var _workers: Dictionary = {}

const W := 14.0
const D := 10.0
const FH := 3.0
const STAGES := ["Temel atıldı", "Zemin kat kolonları", "1. kat döşemesi", "2. kat döşemesi", "Çatı döşemesi", "Zemin kat duvarları",
	"Üst kat duvarları", "Çatı ve pencereler", "Sıva ve boya", "Bina tamamlandı"]

static var _mats: Dictionary = {}

static func _m(key: String) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material
	match key:
		"concrete": m = Tex.color_mat(Color(0.62, 0.62, 0.6), 0.9)
		"brick": m = Tex.color_mat(Color(0.62, 0.28, 0.18), 0.9)
		"plaster": m = Tex.color_mat(Color(0.93, 0.86, 0.72), 0.85)
		"roof": m = Tex.color_mat(Color(0.62, 0.22, 0.12), 0.7)
		"glass": m = Tex.color_mat(Color(0.35, 0.5, 0.6, 0.7), 0.05, 0.4)
		"rebar": m = Tex.color_mat(Color(0.45, 0.25, 0.15), 0.6, 0.6)
		"scaffold": m = Tex.color_mat(Color(0.75, 0.76, 0.78), 0.3, 0.8)
		"plank": m = Tex.color_mat(Color(0.55, 0.4, 0.22), 0.8)
		"crane": m = Tex.color_mat(Color(0.95, 0.75, 0.1), 0.5, 0.3)
		"dark": m = Tex.color_mat(Color(0.12, 0.12, 0.13), 0.5)
		"door": m = Tex.color_mat(Color(0.35, 0.2, 0.1), 0.5)
		"net": m = Tex.color_mat(Color(0.1, 0.45, 0.2, 0.55), 0.9)
		_: m = Tex.color_mat(Color(0.5, 0.5, 0.5), 0.6)
	if key in ["glass", "net"]:
		(m as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mats[key] = m
	return m

func setup(m: Node) -> void :
	main = m
	if main.world.has_meta("arsa_sites"):
		_sites = main.world.get_meta("arsa_sites")
	for s in _sites:
		var root: = StaticBody3D.new()
		root.name = "Insaat_" + str(s["id"])
		main.add_child(root)
		root.global_position = s["base"]
		_roots[s["id"]] = root
		_spawn_workers(s)
	refresh()

func stage() -> int:
	return clampi(Game.day - 1, 0, STAGES.size() - 1)

func stage_text() -> String:
	return "%s (gün %d/10)" % [STAGES[stage()], mini(Game.day, 10)]

func refresh() -> void :
	var st: = stage()
	for s in _sites:
		var id: String = s["id"]
		if int(_built_stage.get(id, -1)) == st:
			continue
		_built_stage[id] = st
		_build(_roots[id], st)
	_update_workers()

func _box(root: Node3D, size: Vector3, pos: Vector3, mat: String, collide: bool = true) -> void :
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = _m(mat)
	mi.position = pos
	root.add_child(mi)
	if collide:
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		cs.position = pos
		root.add_child(cs)

func _cyl(root: Node3D, r: float, h: float, pos: Vector3, mat: String, rot: Vector3 = Vector3.ZERO) -> void :
	var mi: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 6
	mi.mesh = cm
	mi.material_override = _m(mat)
	mi.position = pos
	mi.rotation = rot
	root.add_child(mi)

func _build(root: Node3D, st: int) -> void :
	for c in root.get_children():
		c.queue_free()
	var hw: = W * 0.5
	var hd: = D * 0.5
	# temel (her aşamada)
	_box(root, Vector3(W + 0.6, 0.5, D + 0.6), Vector3(0, 0.25, 0), "concrete")
	var cols: Array = []
	for ix in 4:
		for iz in 3:
			cols.append(Vector2(-hw + 0.3 + ix * (W - 0.6) / 3.0, -hd + 0.3 + iz * (D - 0.6) / 2.0))
	var floors_cols: = 0
	var slabs: = 0
	match st:
		0: floors_cols = 0
		1: floors_cols = 1
		2: floors_cols = 2; slabs = 1
		3: floors_cols = 3; slabs = 2
		_: floors_cols = 3; slabs = 3
	if st == 0:
		for c in cols:
			_box(root, Vector3(0.05, 1.6, 0.05), Vector3(c.x, 1.3, c.y), "rebar", false)
	# kolonlar ve döşemeler
	for f in floors_cols:
		for c in cols:
			_box(root, Vector3(0.4, FH, 0.4), Vector3(c.x, 0.5 + f * FH + FH * 0.5, c.y), "concrete")
		if f == floors_cols - 1 and st <= 3:
			for c in cols:
				_box(root, Vector3(0.05, 1.2, 0.05), Vector3(c.x, 0.5 + (f + 1) * FH + 0.6, c.y), "rebar", false)
	for sl in slabs:
		_box(root, Vector3(W + 0.4, 0.25, D + 0.4), Vector3(0, 0.5 + (sl + 1) * FH, 0), "concrete")
	# duvarlar
	var wall_floors: = 0
	if st >= 5:
		wall_floors = 1
	if st >= 6:
		wall_floors = 3
	var wmat: = "plaster" if st >= 8 else "brick"
	for f in wall_floors:
		var y: = 0.5 + f * FH + FH * 0.5
		for sx in [-1.0, 1.0]:
			_box(root, Vector3(0.25, FH, D), Vector3(sx * hw, y, 0), wmat)
		_box(root, Vector3(W, FH, 0.25), Vector3(0, y, -hd), wmat)
		# ön cephe: pencere boşlukları
		for k in 4:
			var wx: = -hw + 1.75 + k * 3.5
			if f == 0 and k == 1:
				_box(root, Vector3(1.1, FH - 1.0, 0.25), Vector3(wx - 1.2, y + 0.5, hd), wmat)
				_box(root, Vector3(1.1, FH - 1.0, 0.25), Vector3(wx + 1.2, y + 0.5, hd), wmat)
				_box(root, Vector3(3.5, 1.0, 0.25), Vector3(wx, y + FH * 0.5 - 0.5, hd), wmat)
				if st >= 7:
					_box(root, Vector3(1.2, 2.1, 0.08), Vector3(wx, 0.5 + 1.05, hd + 0.05), "door", false)
				continue
			_box(root, Vector3(3.5, 0.9, 0.25), Vector3(wx, y - FH * 0.5 + 0.45, hd), wmat)
			_box(root, Vector3(3.5, 0.7, 0.25), Vector3(wx, y + FH * 0.5 - 0.35, hd), wmat)
			_box(root, Vector3(1.1, 1.4, 0.25), Vector3(wx - 1.2, y + 0.1, hd), wmat)
			_box(root, Vector3(1.1, 1.4, 0.25), Vector3(wx + 1.2, y + 0.1, hd), wmat)
			if st >= 7:
				_box(root, Vector3(1.3, 1.4, 0.05), Vector3(wx, y + 0.1, hd + 0.02), "glass", false)
	# çatı
	if st >= 7:
		var top: = 0.5 + 3.0 * FH
		for sz in [-1.0, 1.0]:
			var r: = MeshInstance3D.new()
			var bm: = BoxMesh.new()
			bm.size = Vector3(W + 0.8, 0.15, D * 0.58)
			r.mesh = bm
			r.material_override = _m("roof")
			r.position = Vector3(0, top + 1.0, sz * D * 0.24)
			r.rotation.x = sz * 0.42
			root.add_child(r)
	# iskele (1–8)
	if st >= 1 and st <= 8:
		var levels: = mini(3, maxi(1, floors_cols))
		for side in [-1.0, 1.0]:
			var zz: float = float(side) * (hd + 1.0)
			for k in 6:
				var xx: = -hw + k * W / 5.0
				_cyl(root, 0.04, levels * FH + 1.0, Vector3(xx, 0.5 + (levels * FH + 1.0) * 0.5, zz), "scaffold")
			for lv in levels:
				_box(root, Vector3(W, 0.06, 0.8), Vector3(0, 0.5 + (lv + 1) * FH - 0.1, zz), "plank", false)
				_cyl(root, 0.03, W, Vector3(0, 0.5 + (lv + 1) * FH + 0.9, zz + side * 0.4), "scaffold", Vector3(0, 0, PI * 0.5))
			if st >= 5:
				_box(root, Vector3(W, levels * FH, 0.02), Vector3(0, 0.5 + levels * FH * 0.5, zz + side * 0.45), "net", false)
	# kule vinç (0–7)
	if st <= 7:
		var cp: = Vector3(hw + 4.0, 0, -hd - 1.0)
		_box(root, Vector3(1.2, 18.0, 1.2), cp + Vector3(0, 9.0, 0), "crane", false)
		_box(root, Vector3(22.0, 0.8, 0.8), cp + Vector3(-7.0, 18.4, 0), "crane", false)
		_box(root, Vector3(2.0, 1.6, 1.4), cp + Vector3(0.8, 17.3, 0), "dark", false)
		_box(root, Vector3(2.0, 1.2, 1.2), cp + Vector3(4.0, 18.0, 0), "concrete", false)
		_cyl(root, 0.02, 8.0, cp + Vector3(-12.0, 14.0, 0), "dark")
		_box(root, Vector3(1.4, 0.4, 1.0), cp + Vector3(-12.0, 9.8, 0), "brick", false)
	# bitince: tabela
	if st >= 9:
		var lb: = Label3D.new()
		lb.text = "SATILIK DAİRELER\nHIRT YAPI"
		lb.font_size = 64
		lb.pixel_size = 0.012
		lb.modulate = Color(1, 0.9, 0.3)
		lb.outline_size = 8
		lb.position = Vector3(0, 0.5 + 3.0 * FH - 0.6, hd + 0.2)
		root.add_child(lb)

# ------------------------------------------------------------------ işçiler
func _spawn_workers(s: Dictionary) -> void :
	var base: Vector3 = s["base"]
	var list: Array = []
	var names: = ["Usta Başı Kemal", "Kalfa Recep", "İşçi Murat", "İşçi Hasan", "Duvarcı Ali"]
	var posts: = [Vector3(-W * 0.5 - 2.0, 0, D * 0.5 + 2.5), Vector3(-3.0, 0, D * 0.5 + 1.5), Vector3(3.0, 0, D * 0.5 + 1.5), Vector3(W * 0.5 + 1.5, 0, 0), Vector3(-W * 0.5 - 1.5, 0, -1.0)]
	for i in names.size():
		var p: = IndoorPerson.new()
		var look: = {"gender": "m", "age": "orta" if i == 0 else "genc", "style": "coat" if i == 0 else "shirt", "top": Color(0.95, 0.5, 0.05) if i > 0 else Color(0.2, 0.3, 0.6),
			"bottom": Color(0.2, 0.22, 0.3), "hair": "cap", "accent": Color(0.97, 0.85, 0.1), "stubble": true, "beard": i == 4, "build": 1.1 + (i % 2) * 0.1,
			"skin": People.SKINS[(i * 2 + 1) % People.SKINS.size()]}
		var spot: = {"pos": base + posts[i], "yaw": PI if i < 3 else (PI * 0.5 if i == 4 else - PI * 0.5), "pose": "" if i == 0 else "cook"}
		if i == 2:
			spot["route"] = [base + posts[i], base + Vector3(W * 0.5 + 2.0, 0, D * 0.5 + 2.0), base + Vector3(W * 0.5 + 2.0, 0, -D * 0.5 - 2.0)]
			spot["pose"] = ""
		p.setup("isci_%s_%d" % [s["id"], i], names[i], look, {"main": spot}, [[0.0, "away"], [8.0, "main"], [18.0, "away"]])
		p.player = main.player
		p.mumbles = ["Kalıbı sağlam çakın!", "Beton geliyor, mikser hazır mı?", "Çay molası on dakika!", "Tuğlaları yukarı verin.", "Vinç yükü kaldırıyor, dikkat!"]
		main.add_child(p)
		p.interact = Interactable.create(p, Vector3(0, 1.0, 0), 1.4, "Konuş: " + names[i], "insaat_isci", s["id"])
		list.append(p)
	_workers[s["id"]] = list

func _update_workers() -> void :
	var done: = stage() >= STAGES.size() - 1
	for id in _workers:
		for p in _workers[id]:
			if not is_instance_valid(p):
				continue
			if done:
				(p as IndoorPerson).schedule = [[0.0, "away"]]
			(p as IndoorPerson).update_schedule(Game.day_time, true)

func talk(id: String) -> void :
	var st: = stage()
	var lines: = ["Temeli attık, filiz demirleri dikildi. Yarın kolonlar yükselir.", "Zemin katın kolonları döküldü; beton priz alıyor.",
		"Birinci kat döşemesi bitti. Kalıp sökülünce ikinciye geçiyoruz.", "İkinci kat da tamam, vinç durmadan çalışıyor.",
		"Çatı döşemesi döküldü. Kaba inşaat bitti sayılır.", "Zemin katın tuğlalarını örüyoruz.", "Üst katların duvarları da yükseldi.",
		"Çatı kiremitleri ve pencereler takıldı.", "Sıvacılar içeride, dış cephe boyanıyor. Bir gün daha!", "Bina bitti! Daireler satışta."]
	main.hud.show_dialog("Şantiye", "%s\n\nİlerleme: %s" % [lines[st], stage_text()], [])

var _t: = 0.0
var _last_day: = -1
var _last_hour_band: = -1

func _process(delta: float) -> void :
	_t -= delta
	if _t > 0.0:
		return
	_t = 2.0
	var band: = 1 if Game.day_time >= 8.0 and Game.day_time < 18.0 else 0
	if Game.day != _last_day or band != _last_hour_band:
		_last_day = Game.day
		_last_hour_band = band
		refresh()
