class_name HirtTranslation
extends Translation
## v0.39.0: Türkçe → İngilizce çeviri. Kodda metinler Türkçe kalır; Godot arayüz öğeleri (Label, Button,
## RichTextLabel, Label3D, PopupMenu...) metni gösterirken buradan çevirir.
## 1) birebir eşleşme  2) biçimli metin kalıpları ("%d kişi", "{ad}")  3) satır satır  4) birleştirilmiş parçalar.

const TOK_RE: = "%[-+0 #]*\\d*(?:\\.\\d+)?[sdfixXc%]|\\{\\w+\\}"

var exact: Dictionary = {}
var _pats: Dictionary = {}      # ilk iki harf -> [[RegEx, en_tokens, tok_types]]
var _wild: Array = []           # kalıbı bir yer tutucuyla başlayanlar
var _frags: Array = []          # " alındı." gibi birleştirme parçaları (uzundan kısaya)
var _cache: Dictionary = {}
var _upper: Dictionary = {}   # BÜYÜK HARFLİ tabelalar için
const SEPS: = ["  ·  ", " · ", " — ", " | ", " • ", "   ", ": "]
var _tok: RegEx
var _mx: = Mutex.new()   # dünya yükleme iş parçacıkları da metin çevirir
var _num: RegEx

func setup(data: Dictionary) -> void:
	locale = "en"
	exact = data
	# baştaki/sondaki boşluk ya da satır sonu olmadan da eşleşsin ("\nEkip: %d/3" -> "Ekip: %d/3")
	for k in data.keys():
		var ks: String = String(k).strip_edges()
		if ks != k and ks.length() >= 2 and not exact.has(ks):
			exact[ks] = String(data[k]).strip_edges()
	for k in exact.keys():
		var ku: = String(k).to_upper()
		if ku != k and not _upper.has(ku):
			_upper[ku] = String(exact[k]).to_upper()
	_num = RegEx.new()
	_num.compile("^(\\d+\\.\\s+|[•\\-–]\\s*|\\[[^\\]]{1,12}\\]\\s*)(.+)$")
	_tok = RegEx.new()
	_tok.compile(TOK_RE)
	var plist: Array = []
	for k in exact.keys():
		var src: String = k
		if _tok.search(src) != null:
			plist.append(src)
		elif src.length() >= 3 and (src.begins_with(" ") or src.ends_with(" ") or src.ends_with("(") or src.ends_with(": ")):
			_frags.append(src)
	_frags.sort_custom(func(a, b): return a.length() > b.length())
	plist.sort_custom(func(a, b): return _lit_len(a) > _lit_len(b))
	for src in plist:
		_add_pattern(src, str(exact[src]))

func _lit_len(s: String) -> int:
	return _tok.sub(s, "", true).length()

func _add_pattern(src: String, en: String) -> void:
	var rx: = "(?s)^"
	var types: Array = []
	var pos: = 0
	for m in _tok.search_all(src):
		rx += _esc(src.substr(pos, m.get_start() - pos))
		var t: String = m.get_string()
		if t == "%%":
			rx += "%"
		elif t.begins_with("{"):
			rx += "(.+?)"
			types.append("s")
		else:
			var c: = t.right(1)
			if c == "s":
				rx += "(.+?)"
				types.append("s")
			else:
				rx += "(-?[0-9][0-9.,]*)"
				types.append("n")
		pos = m.get_end()
	rx += _esc(src.substr(pos)) + "$"
	var re: = RegEx.new()
	if re.compile(rx) != OK:
		return
	var en_parts: Array = []   # [literal, token, literal, token...]
	var p2: = 0
	for m in _tok.search_all(en):
		en_parts.append(en.substr(p2, m.get_start() - p2))
		en_parts.append(m.get_string())
		p2 = m.get_end()
	en_parts.append(en.substr(p2))
	var entry: = [re, en_parts, types]
	var first: = _tok.search(src)
	if first != null and first.get_start() < 2:
		_wild.append(entry)
	else:
		var key: = src.substr(0, 2)
		if not _pats.has(key):
			_pats[key] = []
		(_pats[key] as Array).append(entry)

static func _esc(s: String) -> String:
	var out: = ""
	for ch in s:
		if ch in "\\^$.|?*+()[]{}":
			out += "\\" + ch
		else:
			out += ch
	return out

func _get_message(src_message: StringName, _context: StringName) -> StringName:
	var s: = String(src_message)
	if s.is_empty():
		return src_message
	if exact.has(s):
		return StringName(exact[s])
	_mx.lock()
	var res: StringName
	if _cache.has(s):
		res = _cache[s]
	else:
		var r: = _xl(s, 0)
		if _cache.size() > 6000:
			_cache.clear()
		res = StringName(r)
		_cache[s] = res
	_mx.unlock()
	return res

func _xl(s: String, depth: int) -> String:
	if exact.has(s):
		return exact[s]
	if depth > 4 or s.length() < 2:
		return s
	if _upper.has(s):
		return _upper[s]
	# küçük harfle başlayan ("yok" -> "Yok")
	var cap: = s.left(1).to_upper() + s.substr(1)
	if cap != s and exact.has(cap):
		var ce: String = exact[cap]
		return ce.left(1).to_lower() + ce.substr(1)
	# başta/sonda boşluk
	var st: = s.strip_edges()
	if st != s and st != "":
		var i0: = s.find(st)
		return s.substr(0, i0) + _xl(st, depth + 1) + s.substr(i0 + st.length())
	var p: = _pattern(s, depth)
	if p != "":
		return p
	# "1.  Seçenek", "• madde", "[E] Etkileşim" gibi önekler
	var nm: = _num.search(s)
	if nm != null:
		var rest: = nm.get_string(2)
		var xr: = _xl(rest, depth + 1)
		if xr != rest:
			return nm.get_string(1) + xr
	if "\n" in s:
		var lines: = s.split("\n")
		var out: PackedStringArray = []
		for ln in lines:
			out.append(_xl(ln, depth + 1))
		return "\n".join(out)
	# ayraçlarla birleştirilmiş metin: "Ad — 600 ₺", "Çarşı · Çakallar", "Konuşan: replik"
	for sep in SEPS:
		if sep in s:
			var parts: = s.split(sep)
			var changed: = false
			var outp: PackedStringArray = []
			for pt in parts:
				var xp: = _xl(pt, depth + 1)
				if xp != pt:
					changed = true
				outp.append(xp)
			if changed:
				return sep.join(outp)
	return _fragments(s, depth)

func _pattern(s: String, depth: int) -> String:
	var lists: Array = []
	var key: = s.substr(0, 2)
	if _pats.has(key):
		lists.append(_pats[key])
	lists.append(_wild)
	for lst in lists:
		for e in lst:
			var m: RegExMatch = (e[0] as RegEx).search(s)
			if m == null:
				continue
			var caps: Array = []
			var types: Array = e[2]
			for gi in range(1, m.get_group_count() + 1):
				var v: = m.get_string(gi)
				if gi - 1 < types.size() and types[gi - 1] == "s":
					v = _xl(v, depth + 1)
				caps.append(v)
			var parts: Array = e[1]
			var out: = ""
			var ci: = 0
			for i in parts.size():
				if i % 2 == 0:
					out += str(parts[i])
				else:
					var t: String = parts[i]
					if t == "%%":
						out += "%"
					elif ci < caps.size():
						out += str(caps[ci])
						ci += 1
			return out
	return ""

func _fragments(s: String, depth: int) -> String:
	# birleştirilmiş metin: bilinen parçaları çevir, aradakileri ayrıca dene
	var segs: Array = [[s, false]]
	var hit: = false
	for f in _frags:
		var fs: String = f
		if s.find(fs) < 0:
			continue
		var ns: Array = []
		for sg in segs:
			if sg[1] or str(sg[0]).find(fs) < 0:
				ns.append(sg)
				continue
			var pieces: = str(sg[0]).split(fs)
			for i in pieces.size():
				if pieces[i] != "":
					ns.append([pieces[i], false])
				if i < pieces.size() - 1:
					ns.append([exact[fs], true])
					hit = true
		segs = ns
	if not hit:
		return s
	var out: = ""
	for sg in segs:
		out += str(sg[0]) if sg[1] else _xl(str(sg[0]), depth + 1)
	return out
