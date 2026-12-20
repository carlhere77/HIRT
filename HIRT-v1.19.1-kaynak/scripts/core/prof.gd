class_name Prof

static var on: = false
static var tot: Dictionary = {}
static var cnt: Dictionary = {}
static var frame: Dictionary = {}
static var worst: Dictionary = {}

static func add(key: String, usec: int) -> void :
	tot[key] = int(tot.get(key, 0)) + usec
	cnt[key] = int(cnt.get(key, 0)) + 1
	frame[key] = int(frame.get(key, 0)) + usec

static func end_frame() -> void :
	for k in frame:
		worst[k] = maxi(int(worst.get(k, 0)), int(frame[k]))
	frame.clear()

static func report(frames: int) -> String:
	var keys: = tot.keys()
	keys.sort_custom( func(a, b): return tot[a] > tot[b])
	var out: = []
	for k in keys:
		out.append("%s: ort %.3f ms/kare, en kötü kare %.2f ms, çağrı %d" % [k, tot[k] / 1000.0 / frames, worst.get(k, 0) / 1000.0, cnt[k]])
	return "\n".join(out)

static func reset() -> void :
	tot.clear();cnt.clear();frame.clear();worst.clear()
