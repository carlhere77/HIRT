class_name Eleven
extends Node



const API: = "https://api.elevenlabs.io"
const CFG: = "user://elevenlabs.cfg"


const PRESETS: = {
	"anlatici": ["Oğuz Delioğlu (anlatıcı · spiker sesi)", "jXQQtt6VqErg2FxVySNR"],
	"kd": ["Kaba Dayı", "C5yujGhMLvq49dicVcja"],
	"hirt": ["Hırt", "6otQIgz9ndZeRUV1PwDM"],
	"dede": ["Hasan amca (dede)", "uiNu8DcmQreCPxsp3O4Y"],
	"cemil": ["Erol Tüm (Cemil)", "wCaFiI0U575UUEW1DSAY"],
	"necmi": ["Hakan Çakır (Necmi)", "waEMM0EdseMf8IGzvYc6"],
	"necati": ["vedographer (Necati)", "sX5YJPYV8nFoz7slihTh"],
	"husamettin": ["UGUR ISIK (Hüsamettin)", "Qinv0VWOWA2tKLNbP7xp"],
	"bedri": ["Rahim (Bedri)", "eQqHDXPlQRFXBt44ni20"],
	"selim": ["Batuhan Altınova (Selim)", "vwmWyMlmlJtiiXeCVRKn"],
	"kenan": ["Erman (Kenan)", "cnssGWqE7kJax1MvsjA8"],
	"ben": ["Anlatıcı (Kaba Dayı)", "C5yujGhMLvq49dicVcja"],
	"hatice": ["Deniz (Pazarcı Hatice)", "2w5twzryiFg9VNnXphRP"],
	"selin": ["Tuğçe (Organizasyon Şefi Selin)", "NKmxBPYT73SlbIHxGqRK"],
	"haydar": ["Metehan (Kasap Haydar)", "cPBqJ26VaZXIGAxXxtvc"],
	"fikret": ["Günay (Mezatçı Fikret)", "BsaCwP8sZW7ZeXZCysKz"],
	"remzi": ["JollyBolt (Tilki Remzi)", "xtPlXcRNvdlUVw2QsITM"],
	"yasar": ["Sinirli Konuşmacı (Bıçkın Yaşar)", "KsAmBSHXsuxsZ1lZZXlG"],
	"sedat": ["Arven (Topal Sedat)", "88ud4qqsidgANKzwBt1L"],
	"harun": ["Gizemli Bas (Sessiz Harun)", "OMPrkDOvnYasPecb05Rb"],
	"zafer": ["Serkan Yılmaz (Kuyumcu Zafer)", "1rkdtuvNN9rVebRnNiUO"],
	"rifat": ["Bariton King (Kartal Rıfat)", "KptSjXRPFHt1Dn4BqM8V"],
	"imam": ["HIRT İmam Efendi (tasarım ses)", "pzljF0E7hXc41RmCqAH7"],
}
const HIRT_OLD: = "6otQIgz9ndZeRUV1PwDM"
const FALLBACK_MODELS: = [["eleven_v3", "Eleven v3 (duygu etiketleri: [shouting] vb.)"], ["eleven_multilingual_v2", "Multilingual v2"], ["eleven_turbo_v2_5", "Turbo v2.5"], ["eleven_flash_v2_5", "Flash v2.5"]]

signal status(text: String)
signal connected(ok: bool)

var api_key: = ""
var voices: Array = []
var models: Array = []
var chars_left: = -1
var speaker_voice: = { }
var speaker_model: = { }
var speaker_settings: = { }
var linked: = false

func _ready() -> void:
	load_cfg()

func _pass() -> String:
	return "hirt-" + OS.get_unique_id()

func load_cfg() -> void:
	var c: = ConfigFile.new()
	if c.load_encrypted_pass(CFG, _pass()) != OK:
		return
	api_key = c.get_value("hesap", "api_key", "")
	speaker_voice = c.get_value("sesler", "voice", { })
	speaker_model = c.get_value("sesler", "model", { })
	speaker_settings = c.get_value("sesler", "settings", { })

	# v3: anlatıcı spiker sesiyle (Oğuz Delioğlu); yalnızca anlatıcı 2 ve 3 Kaba Dayı sesiyle ("kd" rolü)
	if int(c.get_value("surum", "v", 1)) < 3:
		speaker_voice["anlatici"] = PRESETS["anlatici"][1]
		speaker_model.erase("anlatici")
		speaker_settings.erase("anlatici")
		save_cfg()
	for k in ["ben"]:
		if str(speaker_voice.get(k, "")) == "59C5KCANTamo4o02rIqf":
			speaker_voice[k] = PRESETS[k][1]
			speaker_model.erase(k)
			speaker_settings.erase(k)

func save_cfg() -> void:
	var c: = ConfigFile.new()
	c.set_value("hesap", "api_key", api_key)
	c.set_value("sesler", "voice", speaker_voice)
	c.set_value("sesler", "model", speaker_model)
	c.set_value("sesler", "settings", speaker_settings)
	c.set_value("surum", "v", 3)
	c.save_encrypted_pass(CFG, _pass())

func voice_for(sp: String) -> String:
	if speaker_voice.has(sp) and str(speaker_voice[sp]) != "":
		return speaker_voice[sp]
	return PRESETS.get(sp, ["", ""])[1]

func model_for(sp: String) -> String:
	if speaker_model.has(sp):
		return speaker_model[sp]
	if sp in ["anlatici", "kd"]:
		return "eleven_multilingual_v2"
	return "eleven_v3"

func settings_for(sp: String) -> Dictionary:
	if speaker_settings.has(sp):
		return speaker_settings[sp]
	return { "stability": 0.5, "similarity": 0.8, "style": 0.3, "speed": 1.0, "boost": true }


func voice_choices() -> Array:
	var out: Array = []
	var seen: = { }
	for k in PRESETS:
		var p: Array = PRESETS[k]
		if p[1] != "" and not seen.has(p[1]):
			out.append([p[0], p[1]])
			seen[p[1]] = true
	for v in voices:
		if not seen.has(v[1]):
			out.append(v)
			seen[v[1]] = true
	return out

func model_choices() -> Array:
	return models if not models.is_empty() else FALLBACK_MODELS

func _headers(json: bool = false) -> PackedStringArray:
	var h: = PackedStringArray(["xi-api-key: " + api_key])
	if json:
		h.append("Content-Type: application/json")
	return h

func _req(path: String, method: int, body: String, cb: Callable, accept_audio: bool = false) -> void:
	var r: = HTTPRequest.new()
	r.use_threads = true
	r.timeout = 120.0
	add_child(r)
	r.request_completed.connect(func(result: int, code: int, _h: PackedStringArray, data: PackedByteArray):
		r.queue_free()
		cb.call(result, code, data))
	var h: = _headers(body != "")
	if accept_audio:
		h.append("Accept: audio/mpeg")
	var err: = r.request(API + path, h, method, body)
	if err != OK:
		r.queue_free()
		cb.call(-1, 0, PackedByteArray())

static func error_text(result: int, code: int, data: PackedByteArray) -> String:
	if result != HTTPRequest.RESULT_SUCCESS:
		return "İnternete bağlanılamadı (kod %d). Bağlantını kontrol et." % result
	var msg: = ""
	var j: Variant = JSON.parse_string(data.get_string_from_utf8())
	if j is Dictionary and j.has("detail"):
		var d: Variant = j["detail"]
		if d is Dictionary:
			msg = str(d.get("message", d.get("status", "")))
		else:
			msg = str(d)
	match code:
		401: return "API anahtarı geçersiz ya da yetkisi yok. " + msg
		402: return "Kredi yetersiz. " + msg
		422: return "İstek hatalı (metin ya da ayar). " + msg
		429: return "Çok fazla istek; biraz bekle. " + msg
	return "ElevenLabs hata %d. %s" % [code, msg]


func connect_account(key: String) -> void:
	api_key = key.strip_edges()
	if api_key == "":
		status.emit("Önce API anahtarını yapıştır.")
		connected.emit(false)
		return
	status.emit("ElevenLabs'e bağlanılıyor...")
	_req("/v1/user/subscription", HTTPClient.METHOD_GET, "", func(res: int, code: int, data: PackedByteArray):
		print("[eleven] abonelik sorgusu sonuç=%d http=%d" % [res, code])
		if res == HTTPRequest.RESULT_SUCCESS and (code == 401 or code == 403):

			_req("/v1/voices", HTTPClient.METHOD_GET, "", func(r2: int, c2: int, d2: PackedByteArray):
				print("[eleven] ses listesi sorgusu sonuç=%d http=%d" % [r2, c2])
				linked = true
				chars_left = -1
				save_cfg()
				if r2 == HTTPRequest.RESULT_SUCCESS and c2 == 200:
					status.emit("Bağlandı (kredi bilgisi bu anahtarla okunamıyor).")
					_parse_voices(d2)
				else:
					status.emit("Anahtar kaydedildi; izinleri sınırlı olabilir. " + error_text(res, code, data))
				connected.emit(true)
				_load_models())
			return
		if res != HTTPRequest.RESULT_SUCCESS or code != 200:
			linked = false
			status.emit(error_text(res, code, data))
			connected.emit(false)
			return
		var j: Variant = JSON.parse_string(data.get_string_from_utf8())
		if j is Dictionary:
			chars_left = int(j.get("character_limit", 0)) - int(j.get("character_count", 0))
		linked = true
		save_cfg()
		status.emit("Bağlandı. Kalan kredi: %d karakter." % chars_left)
		connected.emit(true)
		_load_voices()
		_load_models())

func _load_voices() -> void:
	_req("/v1/voices", HTTPClient.METHOD_GET, "", func(res: int, code: int, data: PackedByteArray):
		print("[eleven] sesler sonuç=%d http=%d" % [res, code])
		if res != HTTPRequest.RESULT_SUCCESS or code != 200:
			return
		_parse_voices(data)
		connected.emit(true))

func _parse_voices(data: PackedByteArray) -> void:
	var j: Variant = JSON.parse_string(data.get_string_from_utf8())
	voices.clear()
	if j is Dictionary:
		for v in j.get("voices", []):
			voices.append([str(v.get("name", "?")), str(v.get("voice_id", ""))])

func _load_models() -> void:
	_req("/v1/models", HTTPClient.METHOD_GET, "", func(res: int, code: int, data: PackedByteArray):
		if res != HTTPRequest.RESULT_SUCCESS or code != 200:
			return
		var j: Variant = JSON.parse_string(data.get_string_from_utf8())
		if j is Array:
			models.clear()
			for m in j:
				if m.get("can_do_text_to_speech", false):
					models.append([str(m.get("model_id", "")), str(m.get("name", m.get("model_id", "")))])
		connected.emit(true))


func generate(text: String, voice_id: String, model_id: String, st: Dictionary, cb: Callable) -> void:
	if api_key == "":
		cb.call(false, PackedByteArray(), "Önce ElevenLabs'e bağlan.")
		return
	if voice_id == "":
		cb.call(false, PackedByteArray(), "Bu karakter için ses seçilmemiş.")
		return
	var vs: = { "similarity_boost": float(st.get("similarity", 0.8)), "style": float(st.get("style", 0.0)), "use_speaker_boost": bool(st.get("boost", true)) }
	var stab: = float(st.get("stability", 0.5))
	if model_id.begins_with("eleven_v3"):

		stab = 0.0 if stab < 0.25 else (0.5 if stab < 0.75 else 1.0)
	else:
		vs["speed"] = float(st.get("speed", 1.0))
	vs["stability"] = stab
	var body: = JSON.stringify({ "text": text, "model_id": model_id, "voice_settings": vs })
	status.emit("Üretiliyor... (%d karakter)" % text.length())
	_req("/v1/text-to-speech/%s?output_format=mp3_44100_128" % voice_id, HTTPClient.METHOD_POST, body, func(res: int, code: int, data: PackedByteArray):
		print("[eleven] üretim ses=%s model=%s sonuç=%d http=%d bayt=%d" % [voice_id, model_id, res, code, data.size()])
		if res != HTTPRequest.RESULT_SUCCESS or code != 200:
			print("[eleven] hata: ", data.get_string_from_utf8().left(300))
		if res == HTTPRequest.RESULT_SUCCESS and code == 200 and data.size() > 1000:
			chars_left = maxi(-1, chars_left - text.length()) if chars_left >= 0 else -1
			cb.call(true, data, "")
		else:
			cb.call(false, PackedByteArray(), error_text(res, code, data)), true)



func design_voice(desc: String, text: String, cb: Callable) -> void:
	var body: = { "voice_description": desc, "model_id": "eleven_multilingual_ttv_v2" }
	if text.strip_edges().length() >= 100:
		body["text"] = text.strip_edges()
		body["auto_generate_text"] = false
	else:
		body["auto_generate_text"] = true
	status.emit("Ses tasarlanıyor... (30 sn kadar sürebilir)")
	_req("/v1/text-to-voice/design", HTTPClient.METHOD_POST, JSON.stringify(body), func(res: int, code: int, data: PackedByteArray):
		if res != HTTPRequest.RESULT_SUCCESS or code != 200:
			cb.call(false, [], error_text(res, code, data))
			return
		var j: Variant = JSON.parse_string(data.get_string_from_utf8())
		var out: Array = []
		if j is Dictionary:
			for pv in j.get("previews", []):
				var b64: = str(pv.get("audio_base_64", ""))
				if b64 != "":
					out.append({ "id": str(pv.get("generated_voice_id", "")), "bytes": Marshalls.base64_to_raw(b64), "sure": float(pv.get("duration_secs", 0.0)) })
		if out.is_empty():
			cb.call(false, [], "Önizleme gelmedi; tarifi değiştirip tekrar dene.")
		else:
			cb.call(true, out, ""))


func save_designed(name: String, desc: String, generated_id: String, cb: Callable) -> void:
	var body: = JSON.stringify({ "voice_name": name, "voice_description": desc, "generated_voice_id": generated_id })
	_req("/v1/text-to-voice", HTTPClient.METHOD_POST, body, func(res: int, code: int, data: PackedByteArray):
		if res != HTTPRequest.RESULT_SUCCESS or code != 200:
			cb.call(false, "", error_text(res, code, data))
			return
		var j: Variant = JSON.parse_string(data.get_string_from_utf8())
		var vid: = str((j as Dictionary).get("voice_id", "")) if j is Dictionary else ""
		if vid == "":
			cb.call(false, "", "Ses kaydedildi ama kimliği okunamadı.")
			return
		voices.append([name, vid])
		cb.call(true, vid, ""))



func push_voice_settings(voice_id: String, st: Dictionary, cb: Callable) -> void:
	var body: = JSON.stringify({ "stability": float(st.get("stability", 0.5)), "similarity_boost": float(st.get("similarity", 0.8)), "style": float(st.get("style", 0.0)), "use_speaker_boost": bool(st.get("boost", true)), "speed": float(st.get("speed", 1.0)) })
	_req("/v1/voices/%s/settings/edit" % voice_id, HTTPClient.METHOD_POST, body, func(res: int, code: int, data: PackedByteArray):
		print("[eleven] ses ayarı yazma sonuç=%d http=%d" % [res, code])
		cb.call(res == HTTPRequest.RESULT_SUCCESS and code == 200, error_text(res, code, data)))


func generate_timed(text: String, voice_id: String, model_id: String, st: Dictionary, cb: Callable) -> void:
	if api_key == "":
		cb.call(false, PackedByteArray(), { }, "Önce ElevenLabs'e bağlan.")
		return
	var vs: = { "similarity_boost": float(st.get("similarity", 0.8)), "style": float(st.get("style", 0.0)), "use_speaker_boost": bool(st.get("boost", true)), "stability": float(st.get("stability", 0.5)) }
	if not model_id.begins_with("eleven_v3"):
		vs["speed"] = float(st.get("speed", 1.0))
	var body: = JSON.stringify({ "text": text, "model_id": model_id, "voice_settings": vs })
	status.emit("Hepsi birlikte okunuyor... (%d karakter)" % text.length())
	_req("/v1/text-to-speech/%s/with-timestamps?output_format=mp3_44100_128" % voice_id, HTTPClient.METHOD_POST, body, func(res: int, code: int, data: PackedByteArray):
		print("[eleven] toplu okuma sonuç=%d http=%d bayt=%d" % [res, code, data.size()])
		if res != HTTPRequest.RESULT_SUCCESS or code != 200:
			print("[eleven] hata: ", data.get_string_from_utf8().left(300))
			cb.call(false, PackedByteArray(), { }, error_text(res, code, data))
			return
		var j: Variant = JSON.parse_string(data.get_string_from_utf8())
		if not (j is Dictionary) or not j.has("audio_base64"):
			cb.call(false, PackedByteArray(), { }, "Yanıt okunamadı.")
			return
		var al: Dictionary = j.get("alignment", { }) if j.get("alignment") is Dictionary else { }
		cb.call(true, Marshalls.base64_to_raw(str(j["audio_base64"])), al, ""))
