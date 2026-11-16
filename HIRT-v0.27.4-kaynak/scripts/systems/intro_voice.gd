class_name IntroVoice
## Seslendirme: ElevenLabs ile üretilen ses dosyaları exe'nin yanındaki "seslendirme" klasöründen okunur.
## Dosya yoksa oyun eskisi gibi sessiz (yazı + mırıltı) devam eder.

const LINES: = {}

## Ekrandaki replik metni -> [dosya adı (uzantısız), kanal]
const EXTERNAL: = {
	"Torunum... gel, yaklaş. Vaktim az.": ["dede_1", "dede"],
	"Bak oğlum... bu Cemil. Kırk yıldır benim adamım. Bundan sonra senin adamın.": ["dede_2", "dede"],
	"Ocak artık senin. O ocak bizim namusumuz; esnafı koru, racondan şaşma.": ["dede_3", "dede"],
	"Çakal Necmi'ye bu mahalleyi bırakma... oğlum.": ["dede_4", "dede"],
	"Merak etme Hasan Abi. Torunun bana emanet.": ["cemil_1", "cemil"],
	"Dedenin emaneti başımın üstünde evlat. Bu kapıdan kimse haraç alamaz.": ["cemil_2", "cemil"],
	"Sen git evlat. Burası bize emanet.": ["cemil_3", "cemil"],
	"Bu ocak elli yıldır kimseye haraç vermedi Necmi. Bizden de çıkmaz.": ["cemil_4", "cemil"],
	"Hasan Abi'nin torunu var. Sen bu ocağın eşiğinden içeri adım atamazsın.": ["cemil_5", "cemil"],
	"Silah mı çekiyorsun bana? Hasan Abi'nin ocağında?": ["cemil_6", "cemil"],
	"Necati, masanın arkasına!": ["cemil_7", "cemil"],
	"Hasan Abi'nin ocağına kurşun sıkılmaz! Ver ateşi Necati!": ["cemil_8", "cemil"],
	"İyiyiz evlat. Camlar gitti ama ocak yerinde.": ["cemil_9", "cemil"],
	"Dedem Hırt Hasan, bu mahallenin son delikanlısıydı.": ["anlatici_1", "anlatici"],
	"Cemil Abi kırk yıl dedemin yanında çay taşımış, onun adamıymış.": ["anlatici_2", "anlatici"],
	"Ocağın anahtarını bana uzattı. Artık ocak benim, Cemil Abi de benim adamım.": ["anlatici_3", "anlatici"],
	"Dedemin ocağı bana emanet. Savaş başladı.": ["anlatici_4", "anlatici"],
	"Cenazeden üç gün sonra... HIRT ÇAY OCAĞI": ["anlatici_5", "anlatici"],
	"Aynı gün öğleden sonra HIRT ÇAY OCAĞI": ["anlatici_6", "anlatici"],
	"Tamam dede. Cemil Abi başımın üstünde.": ["ben_1", "ben"],
	"Söz dede. Ocağı da mahalleyi de kimseye bırakmayacağım.": ["ben_2", "ben"],
	"Artık burası bizim Cemil Abi. Dedemin ocağını çakallara yem etmeyeceğiz.": ["ben_3", "ben"],
	"Ben mahalleyi bir dolaşayım. Siz ocağa göz kulak olun.": ["ben_4", "ben"],
	"Cemil Abi! Necati! İyi misiniz?": ["ben_5", "ben"],
	"Bunun hesabını soracağız Cemil Abi. Çakallara yem olmayacağız.": ["ben_6", "ben"],
	"Sıkın!": ["necmi_5", "necmi"],
	"Çekilin! Binin arabaya!": ["necmi_6", "necmi"],
	"Cemil! Hırt Hasan öldü. Bu ocak artık bana haraç verecek: haftalık beş bin.": ["necmi_1", "necmi"],
	"Racon değişti Cemil! Hasan Abi toprak oldu, bu mahallenin yeni sahibi benim.": ["necmi_2", "necmi"],
	"Ödemezseniz bu ocak her gün böyle yanar!": ["necmi_3", "necmi"],
	"Hırt Hasan'ın torunu duysun: o ocağı da bu mahalleyi de alacağım. Karşıma çıkan, dedesinin yanına gider!": ["necmi_4", "necmi"],
	"Çaylar benden abi, Hasan Abi'nin ruhuna!": ["necati_1", "necati"],
	"Abi, bunlar delirmiş!": ["necati_2", "necati"],
}

static func key(text: String) -> String:
	return " ".join(text.replace("\n", " ").split(" ", false))

static func find(text: String) -> Array:
	if muted:
		return []
	return LINES.get(key(text), [])

## v0.24.8: sesler sabit klasörde: %APPDATA%\HIRT\seslendirme (HIRT Ses Stüdyosu buraya kaydeder).
## Yeni sürüm indirilse de sesler yerinde kalır. Eski sürümlerdeki exe yanındaki "seslendirme" klasörü de okunur
## ve ilk açılışta sabit klasöre taşınır.
static func folder() -> String:
	if OS.has_environment("HIRT_VOICE_DIR"):
		return OS.get_environment("HIRT_VOICE_DIR")
	var d: = OS.get_data_dir().path_join("HIRT").path_join("seslendirme")
	DirAccess.make_dir_recursive_absolute(d)
	return d

static func legacy_dirs() -> Array:
	var out: Array = []
	var local: = ProjectSettings.globalize_path("res://../seslendirme")
	if DirAccess.dir_exists_absolute(local):
		out.append(local)
	var ex: = OS.get_executable_path().get_base_dir().path_join("seslendirme")
	if DirAccess.dir_exists_absolute(ex) and not out.has(ex):
		out.append(ex)
	return out

static func _valid(p: String) -> bool:
	if not FileAccess.file_exists(p):
		return false
	var fa: = FileAccess.open(p, FileAccess.READ)
	return fa != null and fa.get_length() >= 2048

## Eski klasördeki sesleri sabit klasöre kopyalar (sabit klasörde olmayanları)
static func migrate() -> void:
	if OS.has_environment("HIRT_VOICE_DIR"):
		return
	var dst: = folder()
	for d in legacy_dirs():
		var da: = DirAccess.open(d)
		if da == null:
			continue
		for f in da.get_files():
			var ext: = f.get_extension().to_lower()
			if not ext in ["mp3", "ogg", "wav"]:
				continue
			var id: = f.get_basename()
			var have: = false
			for e in ["mp3", "ogg", "wav"]:
				if _valid(dst.path_join("%s.%s" % [id, e])):
					have = true
			if not have and _valid(d.path_join(f)):
				DirAccess.copy_absolute(d.path_join(f), dst.path_join(f))

static var _cache: = {}
static func stream_for(id: String) -> AudioStream:
	if _cache.has(id):
		return _cache[id]
	var s: AudioStream = null
	var dirs: Array = [folder()]
	if not OS.has_environment("HIRT_VOICE_DIR"):
		dirs += legacy_dirs()
	for d in dirs:
		for ext in ["mp3", "ogg", "wav"]:
			var p: = str(d).path_join("%s.%s" % [id, ext])
			if not _valid(p):
				continue
			match ext:
				"mp3": s = AudioStreamMP3.load_from_file(p)
				"ogg": s = AudioStreamOggVorbis.load_from_file(p)
				"wav": s = AudioStreamWAV.load_from_file(p)
			break
		if s != null:
			break
	_cache[id] = s
	return s

static func find_external(text: String) -> Array:
	if muted:
		return []
	var k: = key(text)
	for t in EXTERNAL:
		if key(t) == k:
			return EXTERNAL[t]
	return []

static var _player: AudioStreamPlayer
## v0.39.0: İngilizce dilde Türkçe seslendirme çalınmaz
static var muted: = false
## Oyun içi diyaloglar için: dosya varsa çalar, süresini döndürür (yoksa 0)
static func stop() -> void:
	if _player != null and is_instance_valid(_player):
		_player.stop()

static func play(owner: Node, id: String) -> float:
	if muted:
		return 0.0
	var s: = stream_for(id)
	if s == null or owner == null:
		return 0.0
	if _player == null or not is_instance_valid(_player):
		_player = AudioStreamPlayer.new()
		_player.bus = "SFX"
		_player.volume_db = 2.0
		_player.process_mode = Node.PROCESS_MODE_ALWAYS
		owner.add_child(_player)
	_player.stream = s
	_player.play()
	return s.get_length()
