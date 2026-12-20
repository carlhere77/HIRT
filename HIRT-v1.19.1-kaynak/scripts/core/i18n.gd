extends Node





const LANGS: = ["tr", "en", "pt_BR", "ja", "de", "ru", "zh_CN"]
const LANG_NAMES: = ["Türkçe", "English", "Português (Brasil)", "日本語", "Deutsch", "Русский", "简体中文"]

var _trs: = {}
var _active: HirtTranslation
var lang: = "tr"

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	var l: = str(Settings.get_v("language"))
	lang = l if l in LANGS else "tr"
	_ses()
	_cjk_font()

	set_lang.call_deferred(lang)


func _cjk_font() -> void :
	var f: Font = ThemeDB.fallback_font
	if f == null:
		return
	var sf: = SystemFont.new()
	sf.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "Yu Gothic UI", "Meiryo", "MS Gothic", "SimHei", "Noto Sans CJK SC", "Noto Sans CJK JP", "Noto Serif CJK SC"])
	var fb: Array[Font] = f.fallbacks
	fb.append(sf)
	f.fallbacks = fb

func _load_json(path: String) -> Dictionary:
	var f: = FileAccess.open(path, FileAccess.READ)
	if f:
		var j: Variant = JSON.parse_string(f.get_as_text())
		if j is Dictionary:
			return j
	return {}


func _ensure(l: String) -> HirtTranslation:
	if _trs.has(l):
		return _trs[l]
	var t0: = Time.get_ticks_msec()
	var data: Dictionary = _load_json("res://data/en.json")
	if l != "en":
		var d2: = _load_json("res://data/%s.json" % l)
		for k in d2:
			data[k] = d2[k]
	var tr_: = HirtTranslation.new()
	tr_.setup(data, l)
	_trs[l] = tr_
	print("I18N_READY %s %d ms (%d)" % [l, Time.get_ticks_msec() - t0, data.size()])
	return tr_

func is_en() -> bool:
	return lang == "en"

func is_tr() -> bool:
	return lang == "tr"

func _ses() -> void :
	IntroVoice.muted = lang != "tr"
	IntroVoice.set_dil("tr" if lang == "tr" else "en")

func set_lang(l: String) -> void :
	lang = l if l in LANGS else "tr"
	if _active != null:
		TranslationServer.remove_translation(_active)
		_active = null
	if lang != "tr":
		_active = _ensure(lang)
		TranslationServer.add_translation(_active)
	TranslationServer.set_locale(lang)
	IntroVoice.stop()
	_ses()


func t(s: String) -> String:
	if lang == "tr" or _active == null:
		return s
	return String(_active._get_message(StringName(s), &""))


func _exit_tree() -> void :
	if _active != null:
		TranslationServer.remove_translation(_active)
		_active = null
	_trs.clear()
