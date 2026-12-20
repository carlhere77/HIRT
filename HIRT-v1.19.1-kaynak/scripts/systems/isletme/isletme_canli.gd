class_name IsletmeCanli
extends Node






const DIR: = "res://assets/models/isletme/"
const HUCRE: = 0.25
const NX: = 40
const NZ: = 32
const MAX_MUSTERI: = 8
const CANLI_R: = 30.0
const KAPI_ICI: = Vector3(0, 0, 3.4)
const KAPI_DIS: = Vector3(0, 0, 4.9)
const DEPO_KAPI: = Vector3(4.35, 0, -3.45)

static var _mesh: Dictionary = {}
static var _urun_mat: StandardMaterial3D

var biz: Node
var main: Node
var _d: Dictionary = {}

static func mesh(nm: String) -> ArrayMesh:
	if not _mesh.has(nm):
		_mesh[nm] = ShopInteriors.glb_mesh(DIR + nm + ".glb") if ResourceLoader.exists(DIR + nm + ".glb") else null
	return _mesh[nm]


static var _urun_mesh: = {}
static func urun_mesh(nm: String) -> ArrayMesh:
	if _urun_mesh.has(nm):
		return _urun_mesh[nm]
	var src: = mesh(nm)
	var out: ArrayMesh = src
	if src != null and src.get_surface_count() > 1:
		out = src.duplicate() as ArrayMesh
		for si in out.get_surface_count():
			var mt: Material = out.surface_get_material(si)
			if mt == null or "urun" in mt.resource_name:
				out.surface_set_material(si, urun_mat())
	_urun_mesh[nm] = out
	return out

static func mesh_inst(nm: String) -> MeshInstance3D:
	var m: = mesh(nm)
	if m == null:
		return null
	var mi: = MeshInstance3D.new()
	mi.mesh = m
	return mi

static func urun_mat() -> StandardMaterial3D:
	if _urun_mat == null:
		_urun_mat = StandardMaterial3D.new()
		_urun_mat.vertex_color_use_as_albedo = true
		_urun_mat.roughness = 0.55
	return _urun_mat

func setup(b: Node) -> void :
	biz = b
	main = b.main


func _w(s: Dictionary, p: Vector3) -> Vector3:
	return biz._local(s, p)

func _wyaw(s: Dictionary, yaw: float) -> float:
	return yaw + (0.0 if float(s["facing"]) > 0.0 else PI)

func _l(s: Dictionary, wp: Vector3) -> Vector3:
	var f: float = s["facing"]
	var o: Vector3 = s["o"]
	return Vector3((wp.x - o.x) * f, wp.y, (wp.z - o.z) * f)



func kur(id: String, rootn: Node3D) -> void :
	sok(id)
	var s: Dictionary = biz.slot(id)
	var b: Dictionary = biz.get_b(id)
	var kok: = Node3D.new()
	kok.name = "IcMekan"
	rootn.add_child(kok)
	var body: = StaticBody3D.new()
	body.collision_layer = 1
	kok.add_child(body)
	var d: = {"root": rootn, "kok": kok, "body": body, "mm": [], "kisiler": [], "musteri": [], "kuyruk": [], "bekleyen": [], "aktif": false, 
		"kasa_i": -1, "sira": [], "son_sira": 0.0}
	_d[id] = d
	var lst: Array = b.get("mobilya", [])
	for i in lst.size():
		_mobilya(id, s, b, lst[i], i)
	_isiklar(s, kok)
	_izgara(id, b)
	urunleri_guncelle(id)

func sok(id: String) -> void :
	if not _d.has(id):
		return
	pasif(id, true)
	var d: Dictionary = _d[id]
	if is_instance_valid(d["kok"]):
		(d["kok"] as Node).queue_free()
	_d.erase(id)

func _mobilya(id: String, s: Dictionary, b: Dictionary, m: Array, i: int) -> void :
	var d: Dictionary = _d[id]
	var md: Dictionary = IsletmeVeri.mob(str(m[0]))
	if md.is_empty():
		return
	var kok: Node3D = d["kok"]
	var lp: = Vector3(float(m[1]), 0.06, float(m[2]))
	var wp: = _w(s, lp)
	var wyaw: = _wyaw(s, float(m[3]))
	var mi: = mesh_inst(str(m[0]))
	if mi != null:
		mi.transform = Transform3D(Basis(Vector3.UP, wyaw), wp)
		mi.visibility_range_end = 60.0
		kok.add_child(mi)
		if str(m[0]) == "buzdolabi":

			var kp: Array = []
			for sx in [-1, 1]:
				var piv: = Node3D.new()
				piv.position = Vector3(sx * 0.688, 1.06, 0.36)
				var km: = mesh_inst("buzdolabi_kapi_l" if sx < 0 else "buzdolabi_kapi_r")
				if km != null:
					piv.add_child(km)
				mi.add_child(piv)
				kp.append(piv)
			if not d.has("kapilar"):
				d["kapilar"] = {}
			(d["kapilar"] as Dictionary)[i] = kp

	if not bool(md.get("gecis", false)):
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = Vector3(float(md["w"]) - 0.04, float(md["h"]), float(md["d"]) - 0.04)
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, wyaw), wp + Vector3(0, float(md["h"]) * 0.5, 0))
		(d["body"] as StaticBody3D).add_child(cs)
	else:
		for sx in [-0.5, 0.5]:
			var cs2: = CollisionShape3D.new()
			var bs2: = BoxShape3D.new()
			bs2.size = Vector3(0.12, 1.5, 0.35)
			cs2.shape = bs2
			cs2.transform = Transform3D(Basis(Vector3.UP, wyaw), wp + Basis(Vector3.UP, wyaw) * Vector3(sx, 0.75, 0))
			(d["body"] as StaticBody3D).add_child(cs2)
	if bool(md.get("kasa", false)) and int(d["kasa_i"]) < 0:
		d["kasa_i"] = i

	var katlar: Array = IsletmeVeri.KATLAR.get(str(m[0]), [])
	if katlar.is_empty():
		return
	var tur: String = b["tur"]
	var uyan: Array = []
	for sku in IsletmeVeri.urunler(tur):
		var ks: Array = IsletmeVeri.urun(tur, sku)[3]
		for sk in ks:
			if sk in md.get("saklama", []):
				uyan.append(sku)
				break
	if uyan.is_empty():
		return

	var parcalar: Array = []
	var W: float = md["w"] - 0.12
	var nk: = katlar.size()
	if uyan.size() <= nk:
		for k in nk:
			var Wk: float = float(katlar[k][4]) if (katlar[k] as Array).size() > 4 else W
			parcalar.append([katlar[k], - Wk * 0.5, Wk * 0.5, uyan[k % uyan.size()]])
	else:
		var per: = int(ceil(float(uyan.size()) / nk))
		var ui: = 0
		for k in nk:
			var Wk2: float = float(katlar[k][4]) if (katlar[k] as Array).size() > 4 else W
			for q in per:
				if ui >= uyan.size():
					break
				var a: = - Wk2 * 0.5 + Wk2 * q / per
				parcalar.append([katlar[k], a, a + Wk2 / per, uyan[ui]])
				ui += 1
	var basis: = Basis(Vector3.UP, wyaw)
	for pc in parcalar:
		var kat: Array = pc[0]
		var sku: String = pc[3]
		var ud: Array = IsletmeVeri.urun(tur, sku)
		var model: String = ud[4]
		var um: = urun_mesh(model)
		if um == null:
			continue
		var gw: float = IsletmeVeri.MODEL_W.get(model, 0.15)
		var sc: = 0.6 if model == "urun_lastik" else 1.0
		var n_x: = maxi(1, int((float(pc[2]) - float(pc[1])) / (gw * sc + 0.015)))
		var rows: int = kat[3]
		var tot: = n_x * rows
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = um
		mm.instance_count = tot
		var rng: = RandomNumberGenerator.new()
		rng.seed = hash(id + str(i) + sku)
		var col: Color = ud[5]
		var dir: float = kat[2]
		var dd: float = md["d"]
		for r in rows:
			for xk in n_x:
				var idx: = r * n_x + xk
				var x: = float(pc[1]) + (xk + 0.5) * (float(pc[2]) - float(pc[1])) / n_x
				var zz: float = float(kat[1]) + dir * (0.12 - r * 0.18 if rows > 1 else 0.05)
				if str(m[0]) == "dondurucu":
					zz = -0.3 + r * 0.3
				var lpos: = Vector3(x, float(kat[0]), zz)
				var yy: = 0.0 if dir > 0.0 else PI
				yy += rng.randf_range(-0.12, 0.12)
				var tr: = Transform3D(Basis(Vector3.UP, wyaw + yy).scaled(Vector3(sc, sc, sc)), wp + basis * lpos)
				mm.set_instance_transform(idx, tr)
				mm.set_instance_color(idx, col.lerp(Color(rng.randf(), rng.randf(), rng.randf()), 0.12).lightened(rng.randf_range(-0.05, 0.08)))
		var mmi: = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		if um.get_surface_count() <= 1:
			mmi.material_override = urun_mat()
		mmi.visibility_range_end = 40.0
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kok.add_child(mmi)
		(d["mm"] as Array).append([i, sku, mm, tot])

func _isiklar(s: Dictionary, kok: Node3D) -> void :
	for lx in [-2.5, 2.5]:
		for lz in [-1.8, 1.4]:
			var p: = MeshInstance3D.new()
			var bm: = BoxMesh.new()
			bm.size = Vector3(1.2, 0.04, 0.6)
			p.mesh = bm
			p.material_override = Tex.emissive_mat(Color(1, 0.98, 0.94), 1.8)
			p.position = _w(s, Vector3(lx, ShopInteriors.H - 0.03, lz))
			kok.add_child(p)
	var l: = OmniLight3D.new()
	l.omni_range = 9.5
	l.light_energy = 1.3
	l.light_color = Color(1.0, 0.97, 0.9)
	l.position = _w(s, Vector3(0, ShopInteriors.H - 0.5, 0))
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 10.0
	kok.add_child(l)


func urunleri_guncelle(id: String) -> void :
	if not _d.has(id):
		return
	var b: Dictionary = biz.get_b(id)
	if not b.has("urunler"):
		return
	var cache: = {}
	for e in _d[id]["mm"]:
		var sku: String = e[1]
		if not cache.has(sku):
			var cap: = IsletmeSim.raf_kap(b, sku)
			var u: Dictionary = b["urunler"].get(sku, {})
			cache[sku] = clampf(float(u.get("raf", 0)) / maxf(1.0, cap), 0.0, 1.0)
		var mm: MultiMesh = e[2]
		var n: int = e[3]
		mm.visible_instance_count = int(round(n * float(cache[sku])))


func _izgara(id: String, b: Dictionary) -> void :
	var g: = AStarGrid2D.new()
	g.region = Rect2i(0, 0, NX, NZ)
	g.cell_size = Vector2(1, 1)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for i in NX:
		for j in NZ:
			var c: = _hucre_merkez(Vector2i(i, j))
			if absf(c.x) > 4.7 or c.z < -3.75 or (c.z > 3.75 and absf(c.x) > 0.75):
				g.set_point_solid(Vector2i(i, j), true)
	for m in b.get("mobilya", []):
		var md: Dictionary = IsletmeVeri.mob(str(m[0]))
		if bool(md.get("gecis", false)):

			var r0: = IsletmeVeri.ayak_izi(m)
			for sx in [r0.position.x, r0.end.x]:
				_doldur(g, Rect2(float(sx) - 0.15, r0.position.y, 0.3, r0.size.y))
			continue
		_doldur(g, IsletmeVeri.ayak_izi(m).grow(0.18))
	_d[id]["grid"] = g

	var dur: = {}
	var lst: Array = b.get("mobilya", [])
	for i in lst.size():
		var m: Array = lst[i]
		var md: Dictionary = IsletmeVeri.mob(str(m[0]))
		var n: = Vector3(sin(float(m[3])), 0, cos(float(m[3])))
		var c: = Vector3(float(m[1]), 0, float(m[2]))
		var ddp: float = float(md["d"]) * 0.5 + 0.42
		var pts: Array = [[_bos_yer(g, c + n * ddp), atan2( - n.x, - n.z)]]
		if str(m[0]) == "raf_ada":
			pts.append([_bos_yer(g, c - n * ddp), atan2(n.x, n.z)])
		if bool(md.get("kasa", false)):
			var arka: = _bos_yer(g, c - n * ddp)
			var sira: Array = []
			var ileri: = Vector3(n.z, 0, - n.x) * -1.0
			for k in 5:
				sira.append(_bos_yer(g, c + n * (ddp + 0.05) + ileri * (k * 0.75)))
			dur[i] = {"musteri": pts, "kasiyer": [arka, atan2(n.x, n.z)], "sira": sira, "yuz": atan2( - n.x, - n.z)}
		else:
			dur[i] = {"musteri": pts}
	_d[id]["duraklar"] = dur

func _doldur(g: AStarGrid2D, r: Rect2) -> void :
	for i in NX:
		for j in NZ:
			var c: = _hucre_merkez(Vector2i(i, j))
			if r.has_point(Vector2(c.x, c.z)):
				g.set_point_solid(Vector2i(i, j), true)

func _hucre_merkez(h: Vector2i) -> Vector3:
	return Vector3(-5.0 + HUCRE * (h.x + 0.5), 0, -4.0 + HUCRE * (h.y + 0.5))

func _hucre(p: Vector3) -> Vector2i:
	return Vector2i(clampi(int((p.x + 5.0) / HUCRE), 0, NX - 1), clampi(int((p.z + 4.0) / HUCRE), 0, NZ - 1))

func _bos_yer(g: AStarGrid2D, p: Vector3) -> Vector3:
	var h: = _hucre(p)
	if not g.is_point_solid(h):
		return _hucre_merkez(h)
	for r in range(1, 8):
		for dx in range( - r, r + 1):
			for dz in range( - r, r + 1):
				var q: = h + Vector2i(dx, dz)
				if q.x >= 0 and q.y >= 0 and q.x < NX and q.y < NZ and not g.is_point_solid(q):
					return _hucre_merkez(q)
	return p


func yol(id: String, a: Vector3, b: Vector3) -> PackedVector3Array:
	var s: Dictionary = biz.slot(id)
	var g: AStarGrid2D = _d[id]["grid"]
	var ha: = _hucre(_bos_yer(g, a))
	var hb: = _hucre(_bos_yer(g, b))
	var ids: = g.get_id_path(ha, hb, true)
	var out: = PackedVector3Array()

	var son_dir: = Vector2i(99, 99)
	for k in ids.size():
		if k > 0 and k < ids.size() - 1:
			var dr: Vector2i = ids[k + 1] - ids[k]
			if dr == son_dir:
				continue
			son_dir = dr
		var c: = _hucre_merkez(ids[k])
		out.append(_w(s, Vector3(c.x, 0.06, c.z)))
	if out.is_empty() or b.z > 4.0:
		out.append(_w(s, Vector3(b.x, 0.06, b.z)))
	return out


func aktif_mi(id: String) -> bool:
	return _d.has(id) and bool(_d[id]["aktif"])

func _process(delta: float) -> void :
	if main == null or main.player == null:
		return
	var pp: Vector3 = main.player.global_position
	for id in _d.keys():
		var s: Dictionary = biz.slot(id)
		var yakin: = pp.distance_to(s["o"]) < CANLI_R
		var acik: bool = biz.is_open_now(id)
		var d: Dictionary = _d[id]
		if yakin and acik and not bool(d["aktif"]):
			_aktif(id)
		elif bool(d["aktif"]) and ( not acik or pp.distance_to(s["o"]) > CANLI_R + 15.0):
			pasif(id)
		if bool(d["aktif"]):
			_tik(id, delta)

func _aktif(id: String) -> void :
	var d: Dictionary = _d[id]
	d["aktif"] = true
	var b: Dictionary = biz.get_b(id)
	b["_canli"] = true
	_calisanlar(id)


func pasif(id: String, sessiz: bool = false) -> void :
	if not _d.has(id):
		return
	var d: Dictionary = _d[id]
	var b: Dictionary = biz.get_b(id)
	if not b.is_empty():
		b.erase("_canli")
		var rng: = RandomNumberGenerator.new()
		rng.randomize()
		var h: = int(Game.day_time)
		for _k in (d["bekleyen"] as Array).size():
			IsletmeSim.kaydet_satis(b, IsletmeSim.alisveris(b, rng), h)

		for k in d["musteri"]:
			if is_instance_valid(k) and (k as IsletmeKisi).veri.has("sonuc") and not bool((k as IsletmeKisi).veri.get("odendi", false)):
				IsletmeSim.kaydet_satis(b, k.veri["sonuc"], h)
	d["bekleyen"] = []
	for k in (d["kisiler"] as Array) + (d["musteri"] as Array):
		if is_instance_valid(k):
			(k as Node).queue_free()
	d["kisiler"] = []
	d["musteri"] = []
	d["sira"] = []
	d["aktif"] = false


func musteri_ekle(id: String, n: int) -> void :
	if not _d.has(id):
		return
	var d: Dictionary = _d[id]
	var h: = floorf(Game.day_time)
	var lst: Array = d["bekleyen"]
	for k in n:
		lst.append(h + (k + 0.3) / maxf(1.0, n))
	lst.sort()

func _tik(id: String, delta: float) -> void :
	var d: Dictionary = _d[id]
	var b: Dictionary = biz.get_b(id)
	var bek: Array = d["bekleyen"]
	var rng: = RandomNumberGenerator.new()
	rng.randomize()
	while not bek.is_empty() and Game.day_time >= float(bek[0]):
		bek.pop_front()
		if (d["musteri"] as Array).size() >= MAX_MUSTERI:
			IsletmeSim.kaydet_satis(b, IsletmeSim.alisveris(b, rng), int(Game.day_time))
			continue
		_musteri_yap(id, b, rng)
	_musteriler(id, b, delta)
	_calisan_tik(id, b, delta)


func _musteri_yap(id: String, b: Dictionary, rng: RandomNumberGenerator) -> void :
	var d: Dictionary = _d[id]
	var s: Dictionary = biz.slot(id)
	var k: = IsletmeKisi.new()
	var female: = rng.randf() < 0.45
	var roles: = ["genc", "isci", "emekli", "evhanimi", "ogrenci"]
	var role: String = roles[rng.randi() % roles.size()]
	if role == "evhanimi":
		female = true
	k.kur(People.appearance(rng, role, female), "Müşteri", "musteri")
	main.add_child(k)
	k.global_position = _w(s, KAPI_DIS + Vector3(rng.randf_range(-0.5, 0.5), 0.06, 0))
	k.model.rotation.y = _wyaw(s, PI)

	var sonuc: = IsletmeSim.alisveris(b, rng)
	k.veri = {"sonuc": sonuc, "duraklar": _musteri_duraklari(id, b, sonuc, rng), "odendi": false}
	k.is_ = "gir"
	if str(b["tur"]) == "supermarket" or rng.randf() < 0.3:
		k.sepet(true)
		k.dongu("sepet_tut")
	k.git(yol(id, KAPI_DIS, KAPI_ICI))
	(d["musteri"] as Array).append(k)
	urunleri_guncelle(id)

func _musteri_duraklari(id: String, b: Dictionary, sonuc: Dictionary, rng: RandomNumberGenerator) -> Array:
	var d: Dictionary = _d[id]
	var dur: Dictionary = d["duraklar"]
	var out: Array = []
	var lst: Array = b.get("mobilya", [])
	var istenen: Array = sonuc["urunler"]

	for sku in istenen:
		for e in d["mm"]:
			if str(e[1]) == sku and dur.has(int(e[0])):
				var p: Array = (dur[int(e[0])]["musteri"] as Array).pick_random()
				var var_mi: = false
				for o in out:
					if (o[0] as Vector3).is_equal_approx(p[0]):
						var_mi = true
				if not var_mi:
					out.append([p[0], p[1], int(e[0]), sku])
				break
		if out.size() >= 3:
			break
	if out.is_empty():
		var satis: Array = []
		for i in lst.size():
			if dur.has(i) and not (IsletmeVeri.mob(str(lst[i][0])).get("saklama", []) as Array).is_empty():
				satis.append(i)
		for _k in rng.randi_range(1, 2):
			if satis.is_empty():
				break
			var si: int = satis.pick_random()
			var p2: Array = (dur[si]["musteri"] as Array).pick_random()
			out.append([p2[0], p2[1], si, ""])
	return out

func _musteriler(id: String, b: Dictionary, delta: float) -> void :
	var d: Dictionary = _d[id]
	var s: Dictionary = biz.slot(id)
	var dur: Dictionary = d["duraklar"]
	var ki: int = d["kasa_i"]
	var sira: Array = d["sira"]
	for k in (d["musteri"] as Array).duplicate():
		if not is_instance_valid(k):
			(d["musteri"] as Array).erase(k)
			continue
		var m: IsletmeKisi = k
		match m.is_:
			"gir":
				if not m.yuruyor():
					_sonraki_durak(id, m)
			"yuru":
				if not m.yuruyor():
					m.is_ = "bak"
					m.hedef_yaw = _wyaw(s, float(m.veri["yaw"]))
					m.veri["bekle"] = _alis_baslat(id, b, m)
			"bak":
				m.veri["bekle"] = float(m.veri["bekle"]) - delta
				_alis_adim(id, m, delta)
				if float(m.veri["bekle"]) <= 0.0:
					if str(b["tur"]) == "supermarket":
						m.dongu("sepet_tut")
					_sonraki_durak(id, m)
			"sira":
				var yer: = sira.find(m)
				if yer < 0:
					sira.append(m)
					yer = sira.size() - 1
				var sp: Array = dur[ki]["sira"] if ki >= 0 and dur.has(ki) else [KAPI_ICI]
				var hedef: Vector3 = sp[mini(yer, sp.size() - 1)]
				if not m.yuruyor() and _l(s, m.global_position).distance_to(hedef) > 0.3:
					m.git(yol(id, _l(s, m.global_position), hedef))
				if not m.yuruyor():
					m.hedef_yaw = _wyaw(s, float(dur[ki]["yuz"]) + PI * 0.5) if ki >= 0 and dur.has(ki) else m.model.rotation.y
					if yer == 0:
						m.urunleri_birak()
					if yer == 0 and bool(d.get("oyuncu", false)):

						m.is_ = "oyuncu"
						m.hedef_yaw = _wyaw(s, float(dur[ki]["yuz"])) if ki >= 0 and dur.has(ki) else m.model.rotation.y
						m.sepet(false)
						m.dongu("kasa_bekle")
						main.kasa_modu.musteri_geldi(m)
					elif yer == 0 and _kasiyer_hazir(id):
						m.is_ = "ode"
						m.hedef_yaw = _wyaw(s, float(dur[ki]["yuz"])) if ki >= 0 and dur.has(ki) else m.model.rotation.y
						m.veri["bekle"] = maxf(2.2, m.tek("ode")) + 0.8 * int(m.veri["sonuc"]["adet"]) * 0.25
						_kasiyer_okut(id, float(m.veri["bekle"]))
					elif m.model.clip_name == "" or m.model.clip_name == "sepet_tut":
						m.dongu("kasa_bekle")
			"ode":
				m.veri["bekle"] = float(m.veri["bekle"]) - delta
				if float(m.veri["bekle"]) <= 0.0:
					IsletmeSim.kaydet_satis(b, m.veri["sonuc"], int(Game.day_time))
					m.veri["odendi"] = true
					if main.player.global_position.distance_to(m.global_position) < 12.0:
						Sfx.play("cash", -12.0, 1.0)
					sira.erase(m)
					m.sepet(false)
					m.dongu("")
					m.soyle(["Kolay gelsin.", "Teşekkürler!", "İyi akşamlar.", "Hayırlı işler."].pick_random(), 2.0)
					m.is_ = "cik"
					m.git(yol(id, _l(s, m.global_position), KAPI_DIS))
			"oyuncu":

				if not bool(d.get("oyuncu", false)):
					m.is_ = "sira"
			"cik":
				if not m.yuruyor():
					(d["musteri"] as Array).erase(m)
					m.queue_free()



func _alis_baslat(_id: String, b: Dictionary, m: IsletmeKisi) -> float:
	var p: Array = m.veri.get("durak", [])
	var sku: String = str(p[3]) if p.size() > 3 else ""
	if sku == "":
		return m.tek("raf_bak", 1.15)
	var mi_: int = int(p[2])
	var lst: Array = b.get("mobilya", [])
	var dolap: = mi_ >= 0 and mi_ < lst.size() and str(lst[mi_][0]) == "buzdolabi"
	var ud: Array = IsletmeVeri.urun(str(b["tur"]), sku)
	m.veri["al_model"] = str(ud[4]) if ud.size() > 5 else "urun_kutu"
	m.veri["al_renk"] = ud[5] if ud.size() > 5 else Color.WHITE
	m.veri["al_mob"] = mi_
	m.veri["al_t"] = 0.0
	var plan: Array = []
	var t0: float
	if dolap:
		t0 = m.tek("dolap_al")
		plan = [[0.62, "kapi_ac"], [2.15, "al"], [2.75, "kapi_kapa"]]
	else:
		t0 = m.tek("raf_al")
		plan = [[0.78, "al"]]
	if m.sepetli():
		plan.append([t0 + 0.05, "sepete_git"])
		plan.append([t0 + 0.05 + 0.86, "sepete"])
		plan.append([t0 + 0.05 + 1.6, "sepet_tut"])
		t0 += 1.7
	m.veri["plan"] = plan
	return t0 + 0.1

func _alis_adim(id: String, m: IsletmeKisi, delta: float) -> void :
	var plan: Array = m.veri.get("plan", [])
	if plan.is_empty():
		return
	m.veri["al_t"] = float(m.veri["al_t"]) + delta
	while not plan.is_empty() and float(m.veri["al_t"]) >= float(plan[0][0]):
		var olay: String = plan.pop_front()[1]
		match olay:
			"al":
				m.urun_al(str(m.veri["al_model"]), m.veri["al_renk"])
			"kapi_ac", "kapi_kapa":
				var kp: Array = (_d[id].get("kapilar", {}) as Dictionary).get(int(m.veri["al_mob"]), [])
				if kp.size() == 2 and is_instance_valid(kp[1]):
					var tw: = (kp[1] as Node3D).create_tween()
					tw.tween_property(kp[1], "rotation:y", 1.3 if olay == "kapi_ac" else 0.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			"sepete_git":
				m.tek("sepete_koy")
			"sepete":
				m.urun_sepete()
			"sepet_tut":
				m.dongu("sepet_tut")

func _sonraki_durak(id: String, m: IsletmeKisi) -> void :
	var s: Dictionary = biz.slot(id)
	var lst: Array = m.veri["duraklar"]
	if lst.is_empty():
		if int(m.veri["sonuc"]["adet"]) <= 0:

			m.soyle(["Aradığımı bulamadım...", "Raflar bomboş!", "Fiyatlar çok pahalı."].pick_random() if int(m.veri["sonuc"]["kayip"]) > 0 else "Bakmak serbest değil mi?", 2.6)
			var b: Dictionary = biz.get_b(id)
			IsletmeSim.kaydet_satis(b, m.veri["sonuc"], int(Game.day_time))
			m.veri["odendi"] = true
			m.sepet(false)
			m.dongu("")
			m.is_ = "cik"
			m.git(yol(id, _l(s, m.global_position), KAPI_DIS))
		else:
			m.is_ = "sira"
		return
	var p: Array = lst.pop_front()
	m.veri["yaw"] = p[1]
	m.veri["durak"] = p
	m.is_ = "yuru"
	m.git(yol(id, _l(s, m.global_position), p[0]))


func _calisanlar(id: String) -> void :
	var d: Dictionary = _d[id]
	var s: Dictionary = biz.slot(id)
	var b: Dictionary = biz.get_b(id)
	var cs: Array = b.get("calisanlar", [])
	var kasiyer_var: = false
	for k in cs.size():
		var c: Dictionary = cs[k]
		var look: = StreetShops._keeper_look(str(b["tur"]) if str(b["tur"]) != "eticaret" else "genel", int(c.get("seed", k)))
		look["gender"] = "f" if bool(c.get("f", false)) else "m"
		if bool(c.get("f", false)):
			look["hair"] = "long"
			look["beard"] = false
			look["stubble"] = false
		look["apron"] = true
		look["top"] = Business.TYPES[str(b["tur"])]["col"]
		var gorev: String = str(c.get("gorev", "Reyon"))
		var rol: String = {"Kasa": "kasa", "Reyon": "reyon", "Depo": "depo", "Müşteri hizmetleri": "hizmet"}.get(gorev, "reyon")
		if rol == "kasa":
			if kasiyer_var:
				rol = "reyon"
			kasiyer_var = true
		var p: = IsletmeKisi.new()
		p.kur(look, str(c["ad"]), rol)
		main.add_child(p)
		var dur: Dictionary = d["duraklar"]
		var ki: int = d["kasa_i"]
		var start: = DEPO_KAPI
		if rol == "kasa" and ki >= 0 and dur.has(ki):
			start = dur[ki]["kasiyer"][0]
		elif rol == "hizmet":
			start = Vector3(-1.6, 0, 2.6)
		p.global_position = _w(s, start + Vector3(0, 0.06, 0))
		p.is_ = "bos"
		p.veri = {"bekle": randf_range(0.5, 3.0)}
		if rol == "kasa" and ki >= 0 and dur.has(ki):

			var km: Array = b["mobilya"][ki]
			var kc: = _w(s, Vector3(float(km[1]), 0.06, float(km[2])))
			var to: = kc - p.global_position
			p.hedef_yaw = atan2(to.x, to.z)
		(d["kisiler"] as Array).append(p)

func _kasiyer_hazir(id: String) -> bool:

	return not (_d[id]["kisiler"] as Array).is_empty()

func _kasiyer_okut(id: String, sure: float) -> void :
	for p in _d[id]["kisiler"]:
		if is_instance_valid(p) and (p as IsletmeKisi).rol == "kasa":
			var k: IsletmeKisi = p
			k.dongu("kasa_okut")
			k.veri["okut"] = sure
			return

func _calisan_tik(id: String, b: Dictionary, delta: float) -> void :
	var d: Dictionary = _d[id]
	var s: Dictionary = biz.slot(id)
	for p in d["kisiler"]:
		if not is_instance_valid(p):
			continue
		var k: IsletmeKisi = p
		match k.rol:
			"kasa":
				if k.veri.has("okut"):
					k.veri["okut"] = float(k.veri["okut"]) - delta
					if float(k.veri["okut"]) <= 0.0:
						k.veri.erase("okut")
						k.dongu("")
						if randf() < 0.3:
							k.soyle(["Poşet ister misiniz?", "Kartla mı nakit mi?", "Fişiniz, iyi günler."].pick_random(), 2.0)
			"reyon", "depo":
				_reyon_tik(id, s, b, k, delta)
			"hizmet":
				k.veri["bekle"] = float(k.veri["bekle"]) - delta
				if float(k.veri["bekle"]) <= 0.0:
					k.veri["bekle"] = randf_range(6.0, 12.0)
					for m in d["musteri"]:
						if is_instance_valid(m) and (m as IsletmeKisi).is_ == "gir" and m.global_position.distance_to(k.global_position) < 4.0:
							k.soyle(["Hoş geldiniz!", "Yardımcı olayım mı?", "Bugün indirim var, bakın."].pick_random(), 2.2)
							k.tek("konus_sakin")
							break


func _reyon_tik(id: String, s: Dictionary, b: Dictionary, k: IsletmeKisi, delta: float) -> void :
	var d: Dictionary = _d[id]
	match k.is_:
		"bos":
			k.veri["bekle"] = float(k.veri["bekle"]) - delta
			if float(k.veri["bekle"]) > 0.0:
				return
			var hedef: = _bos_raf(id, b)
			if hedef.is_empty():
				k.veri["bekle"] = randf_range(5.0, 9.0)
				if k.rol == "depo" or randf() < 0.5:
					k.git(yol(id, _l(s, k.global_position), DEPO_KAPI + Vector3(randf_range(-0.6, 0.0), 0, randf_range(0.0, 0.6))))
				return
			k.veri["hedef"] = hedef
			k.is_ = "depoya"
			k.git(yol(id, _l(s, k.global_position), DEPO_KAPI))
		"depoya":
			if not k.yuruyor():
				k.koli(true)
				k.dongu("kutu_tasi")
				var h: Dictionary = k.veri["hedef"]
				k.is_ = "tasi"
				k.git(yol(id, DEPO_KAPI, h["yer"]))
		"tasi":
			if not k.yuruyor():
				var h2: Dictionary = k.veri["hedef"]
				k.hedef_yaw = _wyaw(s, float(h2["yaw"]))
				k.koli(false)
				k.dongu("raf_diz")
				k.veri["bekle"] = 4.2
				k.is_ = "diz"
		"diz":
			k.veri["bekle"] = float(k.veri["bekle"]) - delta
			if float(k.veri["bekle"]) <= 0.0:
				var h3: Dictionary = k.veri["hedef"]
				IsletmeSim.raf_diz(b, 14, str(h3["sku"]))
				urunleri_guncelle(id)
				k.dongu("")
				k.is_ = "bos"
				k.veri["bekle"] = randf_range(1.0, 3.0)

func _bos_raf(id: String, b: Dictionary) -> Dictionary:
	var d: Dictionary = _d[id]
	var best: = {}
	var best_r: = 0.75
	var tutulan: = {}
	for p in d["kisiler"]:
		if is_instance_valid(p) and (p as IsletmeKisi).veri.has("hedef") and (p as IsletmeKisi).is_ != "bos":
			tutulan[str(p.veri["hedef"]["sku"])] = true
	for e in d["mm"]:
		var sku: String = e[1]
		if tutulan.has(sku):
			continue
		var u: Dictionary = b["urunler"].get(sku, {})
		if u.is_empty() or int(u["depo"]) <= 0:
			continue
		var cap: = IsletmeSim.raf_kap(b, sku)
		var r: = float(u["raf"]) / maxf(1.0, cap)
		if r < best_r and d["duraklar"].has(int(e[0])):
			best_r = r
			var p0: Array = (d["duraklar"][int(e[0])]["musteri"] as Array)[0]
			best = {"sku": sku, "yer": p0[0], "yaw": p0[1]}
	return best




func kasa_xf(id: String) -> Variant:
	if not _d.has(id):
		return null
	var ki: int = _d[id]["kasa_i"]
	var b: Dictionary = biz.get_b(id)
	if ki < 0 or b.is_empty() or ki >= (b["mobilya"] as Array).size():
		return null
	var s: Dictionary = biz.slot(id)
	var m: Array = b["mobilya"][ki]
	return Transform3D(Basis(Vector3.UP, _wyaw(s, float(m[3]))), _w(s, Vector3(float(m[1]), 0.06, float(m[2]))))

func oyuncu_kasada(id: String, on: bool) -> void :
	if not _d.has(id):
		return
	_d[id]["oyuncu"] = on
	if not on:
		for k in _d[id]["musteri"]:
			if is_instance_valid(k) and (k as IsletmeKisi).is_ == "oyuncu":
				(k as IsletmeKisi).is_ = "sira"

func kasiyerler(id: String) -> Array:
	var r: Array = []
	if _d.has(id):
		for p in _d[id]["kisiler"]:
			if is_instance_valid(p) and (p as IsletmeKisi).rol == "kasa":
				r.append(p)
	return r


func oyuncu_odedi(id: String, m: IsletmeKisi) -> void :
	if not _d.has(id) or not is_instance_valid(m) or bool(m.veri.get("odendi", false)):
		return
	var b: Dictionary = biz.get_b(id)
	if b.is_empty():
		return
	var s: Dictionary = biz.slot(id)
	IsletmeSim.kaydet_satis(b, m.veri["sonuc"], int(Game.day_time))
	m.veri["odendi"] = true
	(_d[id]["sira"] as Array).erase(m)
	m.dongu("")
	m.soyle(["Teşekkürler!", "Kolay gelsin.", "Sağ olun.", "Hayırlı işler."].pick_random(), 2.0)
	m.is_ = "cik"
	m.git(yol(id, _l(s, m.global_position), KAPI_DIS))

func kasa_noktasi(id: String) -> Vector3:
	var s: Dictionary = biz.slot(id)
	if _d.has(id):
		var ki: int = _d[id]["kasa_i"]
		if ki >= 0 and _d[id]["duraklar"].has(ki):
			return _w(s, (_d[id]["duraklar"][ki]["kasiyer"][0] as Vector3) + Vector3(0, 1.0, 0))
	return _w(s, Vector3(0, 1.0, - ShopInteriors.HD + 2.3))
