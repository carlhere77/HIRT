class_name Mp3Cut
extends RefCounted


const BR_V1L3: = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0]
const BR_V2L3: = [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160, 0]
const SR: = { 3: [44100, 48000, 32000], 2: [22050, 24000, 16000], 0: [11025, 12000, 8000] }


static func frames(b: PackedByteArray) -> Array:
	var out: Array = []
	var i: = 0
	if b.size() > 10 and b[0] == 73 and b[1] == 68 and b[2] == 51:
		var sz: = (b[6] << 21) | (b[7] << 14) | (b[8] << 7) | b[9]
		i = 10 + sz
	var t: = 0.0
	while i + 4 <= b.size():
		if b[i] != 255 or (b[i + 1] & 224) != 224:
			i += 1
			continue
		var ver: = (b[i + 1] >> 3) & 3
		var layer: = (b[i + 1] >> 1) & 3
		var bri: = (b[i + 2] >> 4) & 15
		var sri: = (b[i + 2] >> 2) & 3
		var pad: = (b[i + 2] >> 1) & 1
		if layer != 1 or ver == 1 or bri == 0 or bri == 15 or sri == 3:
			i += 1
			continue
		var sr: int = SR[ver][sri]
		var br: int = (BR_V1L3[bri] if ver == 3 else BR_V2L3[bri]) * 1000
		var spf: = 1152 if ver == 3 else 576
		var flen: = int(spf / 8 * br / sr) + pad
		if flen < 4 or i + flen > b.size():
			break
		var d: = float(spf) / sr
		out.append([i, i + flen, t, d])
		t += d
		i += flen
	return out


static func cut(b: PackedByteArray, fr: Array, t0: float, t1: float) -> PackedByteArray:
	var out: = PackedByteArray()
	for f in fr:
		var fs: float = f[2]
		if fs + f[3] > t0 and fs < t1:
			out.append_array(b.slice(f[0], f[1]))
	return out
