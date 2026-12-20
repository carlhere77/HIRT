class_name SiperSistemi
extends RefCounted







const HUCRE: = 8.0
const ADIM: = 1.25
const MASKE: = 1 | (1 << 2)
const ALCAK: = 0
const KOSE: = 1

var main: Node
var _hucre: = {}
var _sahip: = {}
var taranan: = 0

static func al(m: Node) -> SiperSistemi:
	if m.has_meta("siper_sistemi"):
		return m.get_meta("siper_sistemi")
	var s: = SiperSistemi.new()
	s.main = m
	m.set_meta("siper_sistemi", s)
	return s

func _uzay() -> PhysicsDirectSpaceState3D:
	return main.get_world_3d().direct_space_state

func _isin(a: Vector3, b: Vector3, haric: Array = []) -> Dictionary:
	var q: = PhysicsRayQueryParameters3D.create(a, b, MASKE, haric)
	return _uzay().intersect_ray(q)

func gorus(a: Vector3, b: Vector3) -> bool:
	return _isin(a, b).is_empty()


func _zemin(p: Vector3) -> float:
	var q: = PhysicsRayQueryParameters3D.create(p + Vector3(0, 2.5, 0), p + Vector3(0, -3.0, 0), 1)
	var r: = _uzay().intersect_ray(q)
	if r.is_empty():
		return INF
	return (r["position"] as Vector3).y

func _tara(h: Vector2i) -> Array:
	var out: Array = []
	var x0: = h.x * HUCRE
	var z0: = h.y * HUCRE
	var gorulen: = {}
	var n: = int(HUCRE / ADIM)
	for i in n:
		for k in n:
			var p: = Vector3(x0 + (i + 0.5) * ADIM, 0, z0 + (k + 0.5) * ADIM)
			var y: = _zemin(p)
			if y == INF:
				continue
			p.y = y

			if not gorus(p + Vector3(0, 0.5, 0), p + Vector3(0, 1.1, 0)):
				continue
			for d in 8:
				var a: = TAU * d / 8.0
				var yon: = Vector3(sin(a), 0, cos(a))
				var r: = _isin(p + Vector3(0, 0.55, 0), p + Vector3(0, 0.55, 0) + yon * 1.3)
				if r.is_empty():
					continue
				var nrm: Vector3 = r["normal"]
				nrm.y = 0.0
				if nrm.length_squared() < 0.25:
					continue
				nrm = nrm.normalized()
				var hp: Vector3 = r["position"]
				var sp: = Vector3(hp.x, y, hp.z) + nrm * 0.5
				var anahtar: = Vector3i(roundi(sp.x * 2.0), roundi(sp.y), roundi(sp.z * 2.0))
				if gorulen.has(anahtar):
					continue
				gorulen[anahtar] = true
				var ys: = _zemin(sp)
				if ys == INF or absf(ys - y) > 0.4:
					continue
				sp.y = ys
				var ic: = - nrm

				var h10: = not _isin(sp + Vector3(0, 1.0, 0), sp + Vector3(0, 1.0, 0) + ic * 0.9).is_empty()
				var h15: = not _isin(sp + Vector3(0, 1.55, 0), sp + Vector3(0, 1.55, 0) + ic * 0.9).is_empty()
				if not h10:
					continue
				var nokta: = {"p": sp, "n": nrm, "tur": ALCAK, "kenar": 0, "dikiz": Vector3.INF}
				if h15:

					var tan: = nrm.cross(Vector3.UP).normalized()
					var kenar: = 0
					var dikiz: = Vector3.INF
					for sg in [1.0, -1.0]:
						for off in [0.5, 0.8]:
							var q: Vector3 = sp + tan * sg * off
							var acik: = _isin(q + Vector3(0, 1.4, 0), q + Vector3(0, 1.4, 0) + ic * 1.1).is_empty()
							var yol: = gorus(sp + Vector3(0, 1.0, 0), q + Vector3(0, 1.0, 0))
							if acik and yol:
								kenar = int(sg)
								dikiz = q + tan * sg * 0.15
								break
						if kenar != 0:
							break
					if kenar == 0:
						continue
					nokta["tur"] = KOSE
					nokta["kenar"] = kenar
					nokta["dikiz"] = dikiz
				out.append(nokta)
	taranan += 1
	return out

func noktalar(merkez: Vector3, yaricap: float) -> Array:
	var out: Array = []
	var h0: = Vector2i(floori((merkez.x - yaricap) / HUCRE), floori((merkez.z - yaricap) / HUCRE))
	var h1: = Vector2i(floori((merkez.x + yaricap) / HUCRE), floori((merkez.z + yaricap) / HUCRE))
	var yeni: = 0
	for hx in range(h0.x, h1.x + 1):
		for hz in range(h0.y, h1.y + 1):
			var h: = Vector2i(hx, hz)
			if not _hucre.has(h):

				if yeni >= 4:
					continue
				yeni += 1
				_hucre[h] = _tara(h)
			for c in _hucre[h]:
				if (c["p"] as Vector3).distance_to(merkez) <= yaricap:
					out.append(c)
	return out

static func _anahtar(c: Dictionary) -> String:
	var p: Vector3 = c["p"]
	return "%d_%d_%d" % [roundi(p.x * 2.0), roundi(p.y), roundi(p.z * 2.0)]

func birak(kim: Node) -> void :
	var id: = kim.get_instance_id()
	for k in _sahip.keys():
		if _sahip[k] == id:
			_sahip.erase(k)

func ayir(kim: Node, c: Dictionary) -> void :
	birak(kim)
	_sahip[_anahtar(c)] = kim.get_instance_id()


func korunur(c: Dictionary, goz: Vector3) -> bool:
	var p: Vector3 = c["p"]
	var dir: = goz - p
	dir.y = 0.0
	if dir.length() < 2.5:
		return false

	if (c["n"] as Vector3).dot(dir.normalized()) > -0.35:
		return false
	var hy: = 0.75 if int(c["tur"]) == ALCAK else 1.3
	return not gorus(goz, p + Vector3(0, hy, 0))


func atis_acik(c: Dictionary, hedef: Vector3) -> bool:
	if int(c["tur"]) == ALCAK:
		return gorus((c["p"] as Vector3) + Vector3(0, 1.45, 0), hedef)
	var d: Vector3 = c["dikiz"]
	return d != Vector3.INF and gorus(d + Vector3(0, 1.4, 0), hedef)


func sec(kim: Node3D, tehdit: Vector3, rol: String, arkadaslar: Array) -> Dictionary:
	var me: = kim.global_position
	var goz: = tehdit + Vector3(0, 1.4, 0)
	var hedef: = tehdit + Vector3(0, 1.2, 0)
	var en: = {}
	var en_p: = INF
	var id: = kim.get_instance_id()
	var tdir: = me - tehdit
	tdir.y = 0.0
	var mevcut: float = tdir.length()
	for c in noktalar(me, 16.0):
		var k: = _anahtar(c)
		if _sahip.has(k) and _sahip[k] != id:
			continue
		var p: Vector3 = c["p"]
		var dt: = p.distance_to(tehdit)
		if dt < 5.0 or dt > 28.0:
			continue
		if not korunur(c, goz):
			continue
		var acik: = atis_acik(c, hedef)
		var puan: = me.distance_to(p) * 1.0
		puan += 0.0 if acik else 6.0
		match rol:
			"geri":
				puan += maxf(0.0, 18.0 - dt) * 0.8
			"ilerle":
				puan += maxf(0.0, dt - (mevcut - 3.0)) * 1.2
			"kusat":
				var cd: = p - tehdit
				cd.y = 0.0
				var aci: = absf(cd.normalized().angle_to(tdir.normalized())) if tdir.length() > 0.1 else 0.0
				puan += (1.6 - minf(aci, 1.6)) * 7.0
			_:
				puan += absf(dt - 12.0) * 0.35

		for a in arkadaslar:
			if a == kim or not is_instance_valid(a):
				continue
			var ad: = (a as Node3D).global_position.distance_to(p)
			if ad < 2.2:
				puan += (2.2 - ad) * 4.0

		if p.distance_to(tehdit) < me.distance_to(tehdit) - 2.0 and rol != "ilerle" and rol != "kusat":
			puan += 3.0
		if int(c["tur"]) == KOSE:
			puan -= 0.6
		if puan < en_p:
			en_p = puan
			en = c
	if not en.is_empty():
		ayir(kim, en)
	return en
