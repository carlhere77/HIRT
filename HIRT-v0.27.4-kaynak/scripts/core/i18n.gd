extends Node
## v0.39.0: dil seçimi. "tr" (varsayılan) ya da "en". İngilizce'de yalnızca metinler çevrilir;
## seslendirme (Türkçe kayıtlar) çalınmaz.

const LANGS: = ["tr", "en"]
const LANG_NAMES: = ["Türkçe", "English"]

var _tr: HirtTranslation
var lang: = "tr"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# açılışta TranslationServer'a dokunmak motor hazır olmadan çökmeye yol açıyordu: bir kare ertele
	var l: = str(Settings.get_v("language"))
	lang = l if l in LANGS else "tr"
	IntroVoice.muted = lang == "en"
	set_lang.call_deferred(lang)

## Çeviri tablosu yalnız İngilizce ilk seçildiğinde yüklenir (Türkçe açılışı yavaşlatmasın)
func _ensure() -> void:
	if _tr != null:
		return
	var t0: = Time.get_ticks_msec()
	var data: Dictionary = {}
	var f: = FileAccess.open("res://data/en.json", FileAccess.READ)
	if f:
		var j: Variant = JSON.parse_string(f.get_as_text())
		if j is Dictionary:
			data = j
	_tr = HirtTranslation.new()
	_tr.setup(data)
	print("I18N_READY %d ms (%d)" % [Time.get_ticks_msec() - t0, data.size()])

func is_en() -> bool:
	return lang == "en"

func set_lang(l: String) -> void:
	lang = l if l in LANGS else "tr"
	# yedek dil İngilizce olabileceği için çeviri yalnız İngilizce seçiliyken kayıtlı
	if lang == "en":
		_ensure()
		if not TranslationServer.get_loaded_locales().has("en"):
			TranslationServer.add_translation(_tr)
	elif _tr != null:
		TranslationServer.remove_translation(_tr)
	TranslationServer.set_locale(lang)
	IntroVoice.muted = lang == "en"
	if lang == "en":
		IntroVoice.stop()

## Kodda doğrudan metin üretilen yerler için (draw_string vb.)
func t(s: String) -> String:
	if lang != "en" or _tr == null:
		return s
	return String(_tr._get_message(StringName(s), &""))

## Kapanışta betikli çeviri motorda kalırsa çıkışta çöküyor: önce çıkar
func _exit_tree() -> void:
	if _tr != null:
		TranslationServer.remove_translation(_tr)
		_tr = null
