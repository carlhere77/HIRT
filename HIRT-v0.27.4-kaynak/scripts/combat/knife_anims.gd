class_name KnifeAnims
extends RefCounted
## v0.94.0: GTA V tarzı bıçak seti — Blender'da (anim_blender/bicak_gta_kur.py) vekil iskelet üzerinde Bezier/kolaylaştırma
## eğrileriyle anahtarlanıp sık örneklenen hareketler. Veri: res://assets/anim/bicak_gta.json
##   acts: slash, backslash, thrust, stab, lunge_stab, knife_overhead — [[u, {eklem: [x,y,z], lunge, drop}, "lin"], ...]
##   guard: bıçak gardı (knife_guard pozu)
## Yalnız elde bıçak varken kullanılır; yoksa eski hareketler (ACTIONS / PunchAnims) devrede kalır.

const PATH: = "res://assets/anim/bicak_gta.json"
static var _acts: Dictionary = {}
static var _guard: Dictionary = {}
static var _loaded: = false

static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(PATH):
		return
	var js: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not (js is Dictionary):
		return
	for name in (js as Dictionary).get("acts", {}):
		var frames: Array = []
		for fr in js["acts"][name]:
			var d: Dictionary = {}
			for k in (fr[1] as Dictionary):
				var v: Variant = fr[1][k]
				d[k] = Vector3(v[0], v[1], v[2]) if v is Array else float(v)
			var row: Array = [float(fr[0]), d]
			if fr.size() > 2:
				row.append(str(fr[2]))
			frames.append(row)
		_acts[name] = frames
	for k in (js as Dictionary).get("guard", {}):
		var v2: Variant = js["guard"][k]
		_guard[k] = Vector3(v2[0], v2[1], v2[2]) if v2 is Array else float(v2)

static func has(a: String) -> bool:
	_load()
	return _acts.has(a)

static func keys(a: String) -> Array:
	_load()
	return _acts.get(a, [])

static func guard() -> Dictionary:
	_load()
	return _guard
