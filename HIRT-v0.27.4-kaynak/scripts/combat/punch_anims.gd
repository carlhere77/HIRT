class_name PunchAnims
extends RefCounted
## v0.66.0: yumruk anahtar kareleri. Hepsi "sağ el vurur" uzayında yazıldı; sol el için mirror=true kullanılır.
## Her hareket tam vücut: ayak adımı/ağırlık (hr,kr,hl,kl,lunge,drop), kalça-omurga dönüşü (torso), omuz-dirsek (sr,er),
## baş (head). Aşamalar: hazırlık (anticipation) → vuruş ("in" eğrisi) → temas tutuşu → toparlanma ("out") → gard.
## Veri odaklı: yeni vuruş eklemek için KEYS'e satır eklemek yeterli.

static func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)

# dövüş duruşu (gard): eller çenede, dizler hafif bükülü
const GUARD: = {
	"sr": Vector3(-1.05, 0.0, -0.06), "er": Vector3(-2.4, 0.0, 0.0),
	"sl": Vector3(-1.05, 0.0, 0.09), "el": Vector3(-2.44, 0.0, 0.0),
	"torso": Vector3(0.06, 0.0, 0.0), "head": Vector3(0.06, 0.0, 0.0),
	"hr": Vector3(0.12, 0.0, 0.0), "kr": Vector3(0.3, 0.0, 0.0),
	"hl": Vector3(-0.16, 0.0, 0.0), "kl": Vector3(0.3, 0.0, 0.0),
	"lunge": 0.0, "drop": 0.04,
}

static func f(o: Dictionary) -> Dictionary:
	var d: = GUARD.duplicate()
	for k in o:
		d[k] = o[k]
	return d

static var _cache: Dictionary = {}

static func keys() -> Dictionary:
	if _cache.is_empty():
		_cache = _build()
	return _cache

static func has(a: String) -> bool:
	return keys().has(a)

static func _build() -> Dictionary:
	var K: Dictionary = {}
	# ---- JAB (öndeki el): kısa adım, omuz öne, çene kapalı, hızlı geri dönüş
	K["jab"] = [[0.0, {}],
		[0.16, f({"torso": V(0.08, 0.10, 0.0), "head": V(0.10, 0.0, 0.0), "hr": V(-0.02, 0.0, 0.0), "kr": V(0.45, 0.0, 0.0), "drop": 0.06, "sr": V(-1.0, 0.0, 0.05), "er": V(-2.5, 0.0, 0.0)})],
		[0.38, f({"torso": V(0.12, -0.34, -0.03), "head": V(0.10, -0.12, 0.0), "sr": V(-1.55, 0.0, 0.03), "er": V(-0.12, 0.0, 0.0),
			"hr": V(-0.5, 0.0, 0.0), "kr": V(0.6, 0.0, 0.0), "hl": V(0.18, 0.0, 0.0), "kl": V(0.3, 0.0, 0.0), "sl": V(-1.1, 0.0, 0.2), "el": V(-2.5, 0.0, 0.0),
			"lunge": 0.17, "drop": 0.07}), "in"],
		[0.50, f({"torso": V(0.12, -0.33, -0.03), "head": V(0.10, -0.12, 0.0), "sr": V(-1.5, 0.0, 0.03), "er": V(-0.16, 0.0, 0.0),
			"hr": V(-0.5, 0.0, 0.0), "kr": V(0.6, 0.0, 0.0), "hl": V(0.18, 0.0, 0.0), "kl": V(0.3, 0.0, 0.0), "lunge": 0.15, "drop": 0.07})],
		[0.80, f({"torso": V(0.08, -0.08, 0.0), "sr": V(-1.2, 0.0, -0.02), "er": V(-1.7, 0.0, 0.0), "hr": V(-0.2, 0.0, 0.0), "kr": V(0.4, 0.0, 0.0), "lunge": 0.05}), "out"],
		[1.0, {}]]
	# ---- SOL/SAĞ APARKAT (yan duruş, dizler çöker, aşağıdan yukarı) — mevcut "uppercut" mocap karesi korunur; burada "upper2" daha belirgin diz çökme
	K["upper2"] = [[0.0, {}],
		[0.25, f({"torso": V(0.28, 0.35, 0.08), "head": V(0.15, 0.1, 0.0), "sr": V(-0.45, 0.0, 0.12), "er": V(-1.9, 0.0, 0.0),
			"hr": V(0.05, 0.0, 0.0), "kr": V(0.95, 0.0, 0.0), "hl": V(-0.3, 0.0, 0.0), "kl": V(0.7, 0.0, 0.0), "drop": 0.2, "lunge": 0.0})],
		[0.52, f({"torso": V(-0.12, -0.55, 0.05), "head": V(-0.1, -0.2, 0.0), "sr": V(-2.35, 0.0, 0.1), "er": V(-1.1, 0.0, 0.0),
			"hr": V(0.2, 0.0, 0.0), "kr": V(0.25, 0.0, 0.0), "hl": V(-0.35, 0.0, 0.0), "kl": V(0.35, 0.0, 0.0), "drop": 0.02, "lunge": 0.12}), "in"],
		[0.64, f({"torso": V(-0.12, -0.52, 0.05), "sr": V(-2.2, 0.0, 0.1), "er": V(-1.0, 0.0, 0.0), "hl": V(-0.35, 0.0, 0.0), "kl": V(0.35, 0.0, 0.0), "lunge": 0.1, "drop": 0.02})],
		[0.88, f({"torso": V(0.06, -0.1, 0.0), "sr": V(-1.3, 0.0, -0.02), "er": V(-1.9, 0.0, 0.0), "lunge": 0.03}), "out"],
		[1.0, {}]]
	# ---- AĞIR YUMRUK (overhand): geriye yüklenme, arka bacağa ağırlık, tüm gövdeyle savurma, uzun toparlanma
	K["haymaker"] = [[0.0, {}],
		[0.30, f({"torso": V(0.2, 0.75, 0.12), "head": V(0.12, 0.3, 0.0), "sr": V(-0.55, 0.0, 0.85), "er": V(-1.9, 0.0, 0.0),
			"hr": V(0.35, 0.0, 0.0), "kr": V(0.85, 0.0, 0.0), "hl": V(-0.25, 0.0, 0.0), "kl": V(0.4, 0.0, 0.0), "drop": 0.14, "lunge": -0.05,
			"sl": V(-1.1, 0.0, 0.15), "el": V(-2.45, 0.0, 0.0)})],
		[0.50, f({"torso": V(0.3, -0.85, -0.05), "head": V(0.18, -0.35, 0.0), "sr": V(-1.6, 0.0, 0.4), "er": V(-0.25, 0.0, 0.0),
			"hr": V(0.05, 0.0, 0.0), "kr": V(0.3, 0.0, 0.0), "hl": V(-0.7, 0.0, 0.0), "kl": V(0.75, 0.0, 0.0), "drop": 0.1, "lunge": 0.24,
			"sl": V(-1.1, 0.0, 0.15), "el": V(-2.45, 0.0, 0.0)}), "in"],
		[0.64, f({"torso": V(0.3, -0.8, -0.05), "head": V(0.16, -0.3, 0.0), "sr": V(-1.5, 0.0, 0.4), "er": V(-0.3, 0.0, 0.0),
			"hl": V(-0.7, 0.0, 0.0), "kl": V(0.75, 0.0, 0.0), "drop": 0.1, "lunge": 0.22})],
		[0.88, f({"torso": V(0.14, -0.2, 0.0), "sr": V(-1.2, 0.0, 0.0), "er": V(-1.9, 0.0, 0.0), "lunge": 0.06, "drop": 0.06}), "out"],
		[1.0, {}]]
	return K
