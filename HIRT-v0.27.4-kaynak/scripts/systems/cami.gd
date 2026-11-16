class_name CamiSystem
extends Node
## v0.48.0: Kavaklık Camii'nin imamı ve beş vakit namaz.
##  • İmam Efendi camide durur; yanına gelince selam verir, sohbet eder (vakitler, dua, sadaka, nasihat),
##    durumuna göre konuşur (polis peşindeyse, maskeliysen, silah elindeyse, yaralıysan...).
##  • Her vakit (sabah, öğle, ikindi, akşam, yatsı) ezan okunur; vakit içinde camiye girersen "Namaz kıl" çıkar.
##    Basınca imamın arkasında ilk safta yerini alırsın; ekibin yanına dizilir, saflar cemaatle dolar.
##  • Namaz, vaktin rekât sayısına göre imamla birlikte kılınır: tekbir, kıyam, rükû, kavme, secde, celse,
##    oturuş, selam ve dua — herkes imama birebir uyar.

var main: Node
const VAKIT: = [["sabah", 6.3, 2], ["ogle", 12.85, 4], ["ikindi", 15.45, 4], ["aksam", 17.8, 3], ["yatsi", 19.2, 4]]
const AD: = {"sabah": "Sabah", "ogle": "Öğle", "ikindi": "İkindi", "aksam": "Akşam", "yatsi": "Yatsı"}
const WINDOW_H: = 2.5        # vakit girdikten sonra kaç saat içinde cemaatle kılınabilir (v0.49.0: 1,5 → 2,5)
const FULL_ROWS: = 3         # v0.49.0: cemaat ilk dört safı doldurur, beşinci saf yarım (eskisi gibi sıkışık değil)

var imam_root: Node3D
var imam: HumanModel
var _imam_lbl: Label3D
var _imam_ia: Interactable
var _pray_ia: Interactable
var _idle_pos: = Vector3.ZERO
var _imam_spot: = Vector3.ZERO
var _rect: = Rect2()

var running: = false
var _steps: Array = []
var _si: = 0
var _st: = 0.0
var _vakit: = ""
var _waiting_t: = 0.0
var cemaat: Array = []       # [HumanModel, kalan animasyon karesi]
var _spawn_queue: Array = []
var player_in: = false
var crew_in: Array = []
var _player_slot: = Vector3.ZERO
var _prefill: = ""            # v0.52.0: vakit girince cemaat, oyuncu yaklaşırken yavaş yavaş saflara dizilir
var _reserved: Array = []     # oyuncu ve ekibe ayrılan yerler (cemaat buraya dizilmez)
var _ezan_day: Dictionary = {}
var _done_day: Dictionary = {}
var _greet_t: = 0.0
var _lbl_t: = 0.0
var _tick: = 0.0
var _after_t: = -1.0
var _idle_t: = 20.0
var _reading: = false
var _read_pos: = Vector3.ZERO

## v0.55.0: ezan ve İmam Efendi'nin sesli okuyuşu. Ses dosyaları seslendirme klasöründen okunur
## (%APPDATA%\HIRT\seslendirme — HIRT Ses Stüdyosu "CAMİ · İmam Efendi" bölümünde üretir ya da dosya bırakılır).
## Dosya yoksa eskisi gibi yazı + bildirim.
const CEHRI: = ["sabah", "aksam", "yatsi"]     # ilk iki rekatta Fâtiha ve zammı sûre sesli okunan vakitler
## v0.55.1: ilk rekatta orta uzunlukta sûre, ikinci rekatta kısa sûre (ikinci rekat birinciden kısa olur;
## kısa sûreler Mushaf'ta hep uzunlardan sonra geldiği için okuma sırası da korunur)
const SURELER_UZUN: = ["imam_sure_duha", "imam_sure_insirah", "imam_sure_tin", "imam_sure_zilzal", "imam_sure_adiyat", "imam_sure_karia"]
const SURELER: = ["imam_sure_asr", "imam_sure_fil", "imam_sure_kureys", "imam_sure_kevser", "imam_sure_nasr", "imam_sure_ihlas", "imam_sure_felak", "imam_sure_nas"]
## v0.58.0: her namazda sıradaki çift okunur — 1. rekatta uzunca sûre, 2. rekatta mushafta ondan SONRA gelen daha kısa sûre
## (aradan tek bir kısa sûre atlanmaz; ardışık ya da birkaç sûre atlanarak)
const SURE_CIFTLERI: = [["imam_sure_duha", "imam_sure_asr"], ["imam_sure_insirah", "imam_sure_fil"], ["imam_sure_tin", "imam_sure_kureys"],
	["imam_sure_zilzal", "imam_sure_kevser"], ["imam_sure_adiyat", "imam_sure_nasr"], ["imam_sure_karia", "imam_sure_ihlas"],
	["imam_sure_asr", "imam_sure_felak"], ["imam_sure_felak", "imam_sure_nas"]]
const SURE_ADI: = {"imam_fatiha": "Fâtiha", "imam_subhaneke": "Sübhâneke", "imam_sure_ihlas": "İhlâs", "imam_sure_kevser": "Kevser", "imam_sure_asr": "Asr",
	"imam_sure_felak": "Felak", "imam_sure_nas": "Nâs", "imam_sure_kureys": "Kureyş",
	"imam_sure_duha": "Duhâ", "imam_sure_insirah": "İnşirâh", "imam_sure_tin": "Tîn", "imam_sure_zilzal": "Zilzâl",
	"imam_sure_adiyat": "Âdiyât", "imam_sure_karia": "Kâria", "imam_sure_fil": "Fîl", "imam_sure_nasr": "Nasr"}
## İmamın ekrandaki sözü -> ses dosyası
const SES: = {"Allahu Ekber": "imam_tekbir", "Semiallahu limen hamideh": "imam_semiallah",
	"Esselamü aleyküm ve rahmetullah": "imam_selam", "Allahümme entesselam...": "imam_dua",
	"Hoş geldin evladım.": "imam_hosgeldin", "Selamün aleyküm, buyur evlat.": "imam_buyur", "Allah'ın evine hoş geldin.": "imam_allahin_evi",
	"Allah kabul etsin evladım.": "imam_kabul", "Allah kabul etsin.": "imam_kabul_cemaat", "Allah yar ve yardımcın olsun.": "imam_yar",
	"Saflar sıklaşsın, omuz omuza.": "imam_saflar"}
## Arapça okuyuşlar her dilde çalınır; Türkçe sohbet cümleleri İngilizce dilde susar (IntroVoice.muted)
const ARAPCA: = ["imam_tekbir", "imam_semiallah", "imam_selam", "imam_dua"]
var _ezan: AudioStreamPlayer3D
var _voice: AudioStreamPlayer3D
var _voice_queue: Array = []
var _pair_i: = 0
var _spawn_skip: = 0
var _free_queue: Array = []
const DETAIL_NEAR: = 11.0   # v0.58.3: cemaatin yüz detayları yalnız yakındakilerde (çizim çağrısı azalır)
var _saflar_done: = true
var _ezan_hold: = 0.0

func setup(m: Node) -> void:
	main = m
	var P: Dictionary = main.world.points
	if not P.has("cami_imam"):
		return
	_rect = P["cami_rect"]
	_imam_spot = P["cami_imam"]
	_idle_pos = _imam_spot + Vector3(1.25, 0, 1.1)
	_read_pos = P.get("cami_raf", _imam_spot + Vector3(-4.0, 0, 4.0))   # Kur'an rafının önündeki rahle
	imam_root = Node3D.new()
	imam_root.name = "ImamEfendi"
	main.add_child(imam_root)
	imam_root.global_position = _idle_pos
	imam = HumanModel.new()
	imam_root.add_child(imam)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 1453
	var look: Dictionary = People.appearance(rng, "emekli", false)
	look["style"] = "coat"
	look["top"] = Color(0.1, 0.12, 0.18)
	look["bottom"] = Color(0.12, 0.12, 0.14)
	look["hair"] = "sarik"
	look["beard"] = true
	look["stubble"] = false
	look["accent"] = Color(0.9, 0.9, 0.88)
	imam.setup_appearance(look)
	imam.rotation.y = 0.0
	_imam_lbl = Label3D.new()
	_imam_lbl.position = Vector3(0, 2.25, 0)
	_imam_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_imam_lbl.font_size = 40
	_imam_lbl.pixel_size = 0.004
	_imam_lbl.outline_size = 10
	_imam_lbl.modulate = Color(1.0, 0.95, 0.8)
	_imam_lbl.visible = false
	imam_root.add_child(_imam_lbl)
	_imam_ia = Interactable.create(imam_root, Vector3(0, 1.0, 0), 1.8, "İmam Efendi ile konuş", "cami_imam", null)
	_pray_ia = Interactable.create(main, Vector3.ZERO, 1.2, "Namaza katıl", "cami_namaz", null)
	_pray_ia.global_position = P["cami_center"] + Vector3(0, 1.0, 1.0)
	_pray_ia.enabled = false
	_ezan = AudioStreamPlayer3D.new()
	_ezan.name = "Ezan"
	_ezan.bus = "SFX"
	_ezan.unit_size = 28.0
	_ezan.max_distance = 420.0
	_ezan.volume_db = 2.0
	_ezan.attenuation_filter_cutoff_hz = 9000.0
	main.add_child(_ezan)
	_ezan.global_position = P.get("cami_minare", P["cami_center"] + Vector3(0, 18.0, 0))
	_voice = AudioStreamPlayer3D.new()
	_voice.name = "ImamSes"
	_voice.bus = "SFX"
	_voice.unit_size = 9.0
	_voice.max_distance = 80.0
	_voice.volume_db = 1.0   # v0.58.0: +3 dB sesi patlatıyordu (cızırtı)
	_voice.position = Vector3(0, 1.6, 0)
	imam_root.add_child(_voice)
	_voice.finished.connect(_voice_next)

func _say(t: String, dur: float = 2.2) -> float:
	_imam_lbl.text = tr(t)
	_imam_lbl.visible = true
	var vl: = 0.0
	var id: String = SES.get(t, "")
	if id != "" and (id in ARAPCA or not IntroVoice.muted):
		vl = _speak([id])
	_lbl_t = maxf(dur, vl)
	return vl

## Sesleri sırayla çalar (Fâtiha → sûre gibi); toplam süreyi döndürür. Dosyası olmayanlar atlanır.
func _speak(ids: Array) -> float:
	_voice_queue.clear()
	var total: = 0.0
	for id in ids:
		var s: AudioStream = IntroVoice.stream_for(str(id))
		if s != null:
			_voice_queue.append(s)
			total += s.get_length() + 0.35
	_voice.stop()
	_voice_next()
	return total

func _voice_next() -> void:
	if _voice_queue.is_empty() or _voice == null:
		return
	var s: AudioStream = _voice_queue.pop_front()
	if not _voice.finished.is_connected(_voice_next):
		_voice.finished.connect(_voice_next)
	_voice.stream = s
	_voice.play()

## Ezan: vakte göre dosya (imam_ezan_sabah ...) yoksa genel imam_ezan. Sonuna kadar çalar.
func _play_ezan(vakit: String) -> bool:
	var s: AudioStream = IntroVoice.stream_for("imam_ezan_" + vakit)
	if s == null:
		s = IntroVoice.stream_for("imam_ezan")
	if s == null or _ezan == null:
		return false
	if s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = false
	elif s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = false
	_ezan.stream = s
	_ezan.play()
	return true

## v0.55.1: vakit panosu — sıradaki/şimdiki vakit satırı yeşil yanar, alt şeritte saat
var _board_txt: = ""
func _update_board(h: float) -> void:
	var pano: Variant = main.world.points.get("cami_vakit_pano")
	if not pano is Dictionary or main.player.global_position.distance_to(imam_root.global_position) > 40.0:
		return
	var win: = current_window()
	var key: String = str(win[0]) if not win.is_empty() else str(next_vakit()[0])
	var hh: = int(h)
	var mm: = int((h - hh) * 60.0)
	var txt: = "%02d:%02d  ·  %s %s" % [hh, mm, tr(AD[key]), tr("vakti") if not win.is_empty() else tr("sıradaki")]
	if txt == _board_txt:
		return
	_board_txt = txt
	(pano["now"] as Label3D).text = txt
	for r in pano["rows"]:
		var on: bool = str(r[0]) == key
		(r[1] as MeshInstance3D).visible = on
		(r[2] as Label3D).modulate = Color(1, 1, 1) if on else Color(0.93, 0.9, 0.82)
		(r[3] as Label3D).modulate = Color(1, 1, 1) if on else Color(1.0, 0.8, 0.35)

func ezan_playing() -> bool:
	return _ezan != null and _ezan.playing

static func _hm(h: float) -> String:
	var hh: = int(h)
	return "%02d:%02d" % [hh, int(round((h - hh) * 60.0)) % 60]

func _inside(p: Vector3) -> bool:
	return _rect.grow(0.3).has_point(Vector2(p.x, p.z))

## Şu anki vakit penceresi ([ad, saat, rekât]) — yoksa boş
func current_window() -> Array:
	var h: float = Game.day_time
	for v in VAKIT:
		if h >= float(v[1]) and h < _win_end(v) and int(_done_day.get(v[0], -1)) != Game.day:
			return v
	return []

## v0.55.1: cemaat penceresi bir sonraki vaktin girişinde biter (ikindi–akşam, akşam–yatsı artık çakışmaz)
func _win_end(v: Array) -> float:
	var i: = VAKIT.find(v)
	var end: = float(v[1]) + WINDOW_H
	if i >= 0 and i + 1 < VAKIT.size():
		end = minf(end, float(VAKIT[i + 1][1]) - 0.05)
	return end

## v0.55.1: namaz kılınırken oyun saati çok yavaş akar (bir namaz 3–4 saat yemesin)
func time_factor() -> float:
	if running and main != null and main.player != null and (player_in or _inside(main.player.global_position)):
		return 0.08
	return 1.0

func next_vakit() -> Array:
	var h: float = Game.day_time
	for v in VAKIT:
		if float(v[1]) > h:
			return [v[0], float(v[1]) - h]
	return [VAKIT[0][0], 24.0 - h + float(VAKIT[0][1])]

func _process(delta: float) -> void:
	if imam == null or main == null or not main.get("_started") or get_tree().paused:
		return
	if _lbl_t > 0.0:
		_lbl_t -= delta
		if _lbl_t <= 0.0:
			_imam_lbl.visible = false
	# cemaatin modellerini yavaş yavaş oluştur (tek karede takılma olmasın)
	# v0.52.0: karede en fazla bir kişi (eskiden 4 — camiye yaklaşırken takılma yapıyordu)
	# v0.58.3: iki karede bir kişi; silinecekler de karede birkaç tane (tek karede takılma olmasın)
	_spawn_skip = (_spawn_skip + 1) % 2
	if not _spawn_queue.is_empty() and _spawn_skip == 0:
		_spawn_one(_spawn_queue.pop_front())
	for _k in mini(4, _free_queue.size()):
		var fn: Node = _free_queue.pop_back()
		if is_instance_valid(fn):
			fn.queue_free()
	if player_in:
		_namaz_cam()
	if running:
		_run(delta)
	_animate(delta)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.25
	var pl: Node3D = main.player
	var h: float = Game.day_time
	# ezan
	for v in VAKIT:
		if h >= float(v[1]) and h < float(v[1]) + 0.5 and int(_ezan_day.get(v[0], -1)) != Game.day and not running:
			_ezan_day[v[0]] = Game.day
			if pl.global_position.distance_to(imam_root.global_position) < 420.0:
				_play_ezan(str(v[0]))
				main.hud.show_notify(tr("%s ezanı okunuyor. Kavaklık Camii'nde cemaatle namaz kılınacak.") % tr(AD[v[0]]))
	_update_board(h)
	_female_crew_tick()
	var win: = current_window()
	var p_in: bool = pl.vehicle == null and _inside(pl.global_position)
	# v0.49.0: caminin içindeyken her yerde "Namaza katıl" çıkar (E) — istem oyuncunun yanında durur;
	# imamın dibindeyken geri çekilir ki "İmam Efendi ile konuş" seçilebilsin
	_pray_ia.enabled = p_in or player_in
	if _pray_ia.enabled:
		var near_imam: bool = pl.global_position.distance_to(imam_root.global_position) < 2.2 and not player_in
		_pray_ia.global_position = pl.global_position + Vector3(0, 3.2 if near_imam else 0.9, 0)
	if player_in:
		_pray_ia.prompt = "Namazı bırak"
	elif not win.is_empty() or running:
		_pray_ia.prompt = "Namaza katıl (imamla cemaatle)"
	else:
		_pray_ia.prompt = "Namaza katıl"
	# v0.52.0: vakit içinde oyuncu camiye yaklaşırken cemaati önceden, karede bir kişi olacak şekilde diz
	var pdist: float = pl.global_position.distance_to(imam_root.global_position)
	if not running and not win.is_empty() and _prefill != str(win[0]) and pdist < 75.0 and _after_t < 0.0:
		_vakit = str(win[0])
		_prefill = _vakit
		_fill_cemaat()
	elif not running and _after_t < 0.0 and _prefill != "" and (win.is_empty() or pdist > 120.0):
		_prefill = ""
		_clear_cemaat()
	# oyuncu katılmazsa vakit ortasında imam cemaatle kendisi kıldırır (oyuncu camideyse biraz daha bekler)
	var wait_h: = 1.8 if p_in else 1.0
	if not win.is_empty():
		wait_h = minf(wait_h, (_win_end(win) - float(win[1])) * 0.6)
	if not running and not win.is_empty() and h > float(win[1]) + wait_h and pl.global_position.distance_to(imam_root.global_position) < 45.0:
		_begin(win, false)
	# vakit geçti: kılınmış say
	for v in VAKIT:
		if h >= _win_end(v) and int(_done_day.get(v[0], -1)) != Game.day and not running:
			_done_day[v[0]] = Game.day
	# boşta: kürsünün yanında Kur'an okur ya da minberin yanında ayakta bekler; oyuncuya selam verir, ona döner
	if not running:
		_idle_t -= 0.25
		if _idle_t <= 0.0:
			_idle_t = randf_range(35.0, 70.0)
			_reading = not _reading and pl.global_position.distance_to(imam_root.global_position) > 4.0
			imam_root.global_position = _read_pos if _reading else _idle_pos
			imam.set_pose("namaz_dua" if _reading else "")
			imam.rotation.y = -PI * 0.5 if _reading else 0.0
		var d: float = pl.global_position.distance_to(imam_root.global_position)
		_greet_t -= 0.25
		if d < 5.0:
			imam.look_at_point(pl.global_position + Vector3(0, 1.6, 0))
			var to: = pl.global_position - imam_root.global_position
			imam.rotation.y = lerp_angle(imam.rotation.y, atan2(to.x, to.z), 0.25)
			if _greet_t <= 0.0 and not ezan_playing() and not _voice.playing:
				_greet_t = 60.0
				_say(["Hoş geldin evladım.", "Selamün aleyküm, buyur evlat.", "Allah'ın evine hoş geldin."].pick_random())
		else:
			imam.look_at_point(null)
	if _after_t >= 0.0:
		# namazdan sonra cemaat bir süre oturur; oyuncu camiden çıkınca (ya da uzun süre sonra) dağılır
		_after_t -= 0.25
		if _after_t < 0.0 or (not _inside(pl.global_position) and _after_t < 80.0):
			_clear_cemaat()
			_after_t = -1.0

func _animate(delta: float) -> void:
	if imam:
		imam.animate(0.0, delta)
	# v0.52.0: cemaat yalnız rükün değişince, az sayıda karede ve büyük adımla canlandırılır (işlemci yükü ~4 kat azaldı)
	for c in cemaat:
		if int(c[1]) > 0 and is_instance_valid(c[0]):
			c[1] = int(c[1]) - 1
			(c[0] as HumanModel).animate(0.0, delta * 3.5)

# ---------------------------------------------------------------- namaz
func _build_steps(rekat: int) -> Array:
	var s: Array = [["namaz_kiyam", 3.0, "Kamet getiriliyor..."]]
	for r in rekat:
		if r == 0:
			s.append(["namaz_tekbir", 1.8, "Allahu Ekber"])
		s.append(["namaz_kiyam", 7.0 if r < 2 else 4.5, "", r])   # 4. öğe: kıraat (rekat no)
		s.append(["namaz_ruku", 3.2, "Allahu Ekber"])
		s.append(["namaz_kavme", 1.8, "Semiallahu limen hamideh"])
		s.append(["namaz_secde", 3.0, "Allahu Ekber"])
		s.append(["namaz_oturus", 1.5, "Allahu Ekber"])
		s.append(["namaz_secde", 3.0, "Allahu Ekber"])
		if r == rekat - 1:
			s.append(["namaz_oturus", 6.0, "Allahu Ekber"])
			s.append(["namaz_selam_r", 1.8, "Esselamü aleyküm ve rahmetullah"])
			s.append(["namaz_selam_l", 1.8, "Esselamü aleyküm ve rahmetullah"])
			s.append(["namaz_dua", 5.0, "Allahümme entesselam..."])
		elif r == 1:
			s.append(["namaz_oturus", 4.5, "Allahu Ekber"])   # ilk oturuş
			s.append(["namaz_kiyam", 0.01, "Allahu Ekber"])
		else:
			s.append(["namaz_kiyam", 0.01, "Allahu Ekber"])
	return s

func _begin(win: Array, with_player: bool) -> void:
	running = true
	_vakit = str(win[0])
	_steps = _build_steps(int(win[2]))
	_si = -1
	_st = 0.0
	_waiting_t = 2.5 if with_player else 0.5
	_after_t = -1.0
	_ezan_hold = 0.0
	imam_root.global_position = _imam_spot
	_reading = false
	imam.rotation.y = PI
	imam.look_at_point(null)
	imam.set_pose("namaz_kiyam")
	if _vakit in CEHRI:
		_pair_i = int(Game.flags.get("imam_sure_idx", 0))
		Game.flags["imam_sure_idx"] = _pair_i + 1
	# v0.58.0: ezan sürerken imam konuşmaz (ses üst üste binmesin); "saflar" uyarısı ezan bitince kamette söylenir
	if not ezan_playing():
		_say("Saflar sıklaşsın, omuz omuza.", 3.0)
		_saflar_done = true
	else:
		_saflar_done = false
		_lbl_t = 3.0
	_imam_lbl.text = tr("%s namazı.") % tr(AD[_vakit]) + " " + tr("Saflar sıklaşsın, omuz omuza.")
	_imam_lbl.visible = true
	if _prefill != _vakit or (cemaat.is_empty() and _spawn_queue.is_empty()):
		_prefill = _vakit
		_fill_cemaat()
	else:
		_free_slots()   # önceden dizilen cemaat yerinde; oyuncuya ve ekibe ayrılan yerler boşaltılır

## Safları doldur: ilk safın ortası oyuncuya, yanları ekibe; geri kalan bütün yerler cemaate
func _fill_cemaat() -> void:
	_clear_cemaat()
	var rows: Array = main.world.points.get("cami_rows", [])
	var rng: = RandomNumberGenerator.new()
	rng.seed = Game.day * 7 + VAKIT.map(func(v): return v[0]).find(_vakit)
	for ri in rows.size():
		if ri > FULL_ROWS:
			break
		var row: Array = rows[ri]
		var cnt: = row.size() if ri < FULL_ROWS else int(row.size() * 0.5)   # son saf ortadan yarıya kadar
		for ci in cnt:
			var p: Vector3 = row[ci]
			if _is_reserved(p):
				continue
			_spawn_queue.append([p, rng.randi()])

func _is_reserved(p: Vector3) -> bool:
	for q in _reserved:
		if (q as Vector3).distance_to(p) < 0.3:
			return true
	return false

## Ayrılan yere denk gelen cemaati kaldır (namaz sürerken katılınca)
func _free_slots() -> void:
	for i in range(cemaat.size() - 1, -1, -1):
		var hm: HumanModel = cemaat[i][0]
		if is_instance_valid(hm) and _is_reserved(hm.global_position):
			hm.queue_free()
			cemaat.remove_at(i)
	for i in range(_spawn_queue.size() - 1, -1, -1):
		if _is_reserved(_spawn_queue[i][0]):
			_spawn_queue.remove_at(i)

## Oyuncuya en yakın saf yeri (dolu saflar arasında, öne doğru hafif öncelik) ve ekibe yanındaki yerler
func _pick_slots(from: Vector3, n_crew: int) -> Array:
	var rows: Array = main.world.points["cami_rows"]
	var best: = Vector3.ZERO
	var bri: = 0
	var bd: = INF
	for ri in mini(rows.size(), FULL_ROWS):
		for p in rows[ri]:
			var d: float = Vector2(p.x - from.x, p.z - from.z).length() + ri * 0.35
			if d < bd:
				bd = d
				best = p
				bri = ri
	var out: Array = [best]
	# ekip: aynı safta oyuncuya en yakın yerler, yetmezse arkadaki saf
	var cand: Array = []
	for ri in range(bri, mini(rows.size(), bri + 2)):
		for p in rows[ri]:
			if (p as Vector3).distance_to(best) > 0.3:
				cand.append(p)
	cand.sort_custom(func(a, b): return absf(a.z - best.z) * 3.0 + absf(a.x - best.x) < absf(b.z - best.z) * 3.0 + absf(b.x - best.x))
	for i in mini(n_crew, cand.size()):
		out.append(cand[i])
	return out

func _spawn_one(item: Array) -> void:
	var p: Vector3 = item[0]
	var rng: = RandomNumberGenerator.new()
	rng.seed = int(item[1])
	var role: String = ["emekli", "isci", "esnaf", "genc", "emekli"][rng.randi() % 5]
	var look: Dictionary = People.appearance(rng, role, false)
	if rng.randf() < 0.45:
		look["hair"] = "takke"
	var hm: = HumanModel.new()
	main.add_child(hm)
	hm.setup_appearance(look)
	hm.global_position = p
	hm.rotation.y = PI
	for mi in hm.find_children("*", "MeshInstance3D", true, false):
		(mi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if absf((mi as GeometryInstance3D).visibility_range_end - HumanModel.DETAIL_RANGE) < 0.01:
			(mi as GeometryInstance3D).visibility_range_end = DETAIL_NEAR
	var cur: String = "namaz_kiyam" if _si < 0 or _si >= _steps.size() else str(_steps[_si][0])
	hm.set_pose(cur)
	cemaat.append([hm, 14])

func _clear_cemaat() -> void:
	for c in cemaat:
		if is_instance_valid(c[0]):
			(c[0] as Node3D).visible = false
			(c[0] as Node3D).process_mode = Node.PROCESS_MODE_DISABLED
			_free_queue.append(c[0])
	cemaat.clear()
	_spawn_queue.clear()

func _set_all(pose: String) -> void:
	imam.set_pose(pose)
	for c in cemaat:
		if is_instance_valid(c[0]):
			(c[0] as HumanModel).set_pose(pose)
			c[1] = 14
	if player_in:
		main.player.model.set_pose(pose)
	for n in crew_in:
		if is_instance_valid(n):
			n.model.set_pose(pose)

func _run(delta: float) -> void:
	if _waiting_t > 0.0 or (_si < 0 and ezan_playing() and _ezan_hold < 300.0):
		# v0.55.0: ezan bitmeden kamet getirilmez
		_waiting_t -= delta
		if _waiting_t <= 0.0:
			_ezan_hold += delta
		if player_in:
			main.player.model.set_pose("namaz_kiyam")
		return
	_st -= delta
	if player_in:
		var pm: HumanModel = main.player.model
		if _si >= 0 and _si < _steps.size() and pm.pose != str(_steps[_si][0]):
			pm.set_pose(str(_steps[_si][0]))
		main.player.global_position = _player_slot
		pm.rotation.y = PI
	if _st > 0.0:
		return
	_si += 1
	if _si == 0 and _ezan != null and _ezan.playing:
		_ezan.stop()   # v0.55.1: namaz başlayınca ezan susar; namazda yalnız kıraat ve tekbirler okunur
	if _si >= _steps.size():
		_finish()
		return
	var stp: Array = _steps[_si]
	_st = float(stp[1])
	_set_all(str(stp[0]))
	if _si == 0 and not _saflar_done:
		_saflar_done = true
		_st = maxf(_st, _say("Saflar sıklaşsın, omuz omuza.", 3.0) + 0.6)
		return
	if str(stp[2]) != "":
		var vl: = _say(str(stp[2]), minf(2.4, maxf(1.2, _st)))
		_st = maxf(_st, vl)
	elif stp.size() > 3:
		_st = maxf(_st, _kiraat(int(stp[3])))

## v0.58.2: kıyamda imam her rekatta sesli okur —
##   1. rekat: Sübhâneke + Fâtiha + kısa bir sûre
##   sonraki rekatlar: Fâtiha + rastgele bir sûre (bir önceki rekatta okunanla aynı olmaz)
func _kiraat(rekat: int) -> float:
	var ids: Array = []
	if rekat == 0 and IntroVoice.stream_for("imam_subhaneke") != null:
		ids.append("imam_subhaneke")
	ids.append("imam_fatiha")
	var sure: = _pick_sure(rekat)
	if sure != "":
		ids.append(sure)
	var total: = _speak(ids)
	if total <= 0.0:
		_say("(Fâtiha ve zammı sûre okunuyor)", 3.0)
		return 0.0
	var parts: Array = []
	if ids.has("imam_subhaneke"):
		parts.append(tr("Sübhâneke"))
	parts.append(tr("Fâtiha"))
	if sure != "":
		parts.append(tr(SURE_ADI.get(sure, "")))
	_imam_lbl.text = " · ".join(parts)
	_imam_lbl.visible = true
	_lbl_t = total
	return total + 0.4

## 1. rekatta kısa sûrelerden biri, sonrakilerde bütün sûrelerden rastgele biri (art arda aynısı gelmez)
var _last_sure: = ""
func _pick_sure(rekat: int) -> String:
	var pool: Array = SURELER if rekat == 0 else SURELER + SURELER_UZUN
	var have: Array = pool.filter(func(id): return IntroVoice.stream_for(id) != null and id != _last_sure)
	if have.is_empty():
		have = (SURELER + SURELER_UZUN).filter(func(id): return IntroVoice.stream_for(id) != null)
	if have.is_empty():
		return ""
	_last_sure = str(have.pick_random())
	return _last_sure

func _finish() -> void:
	running = false
	_done_day[_vakit] = Game.day
	_set_all("")
	imam_root.global_position = _idle_pos
	imam.rotation.y = 0.0
	_after_t = 90.0
	for c in cemaat:
		(c[0] as HumanModel).set_pose("namaz_oturus" if randf() < 0.5 else "")
		c[1] = 12
	if player_in:
		_say("Allah kabul etsin evladım.", 3.0)
		Game.health = minf(100.0, Game.health + 30.0)
		Game.stamina = 100.0
		if int(Game.flags.get("namaz_rep_" + _vakit, -1)) != Game.day:
			Game.flags["namaz_rep_" + _vakit] = Game.day
			Game.change_rep(1, 0)
		Game.flags["namaz_sayisi"] = int(Game.flags.get("namaz_sayisi", 0)) + 1
		main.hud.show_notify(tr("%s namazını cemaatle kıldın. Allah kabul etsin. (Can ve dayanıklılık yenilendi)") % tr(AD[_vakit]))
		# v0.58.0: ekip, imamın duası bittikten sonra sırayla konuşur (sesler üst üste binmesin)
		var dl: = 2.8
		for n in crew_in:
			if is_instance_valid(n):
				var line: String = ["Allah kabul etsin abi.", "Kabul olsun.", "Allah razı olsun."].pick_random()
				get_tree().create_timer(dl).timeout.connect(func(): if is_instance_valid(n): n.say(line, 2.2))
				dl += 1.8
		_leave()
	else:
		_say("Allah kabul etsin.", 2.5)

## Oyuncu "Namaz kıl"a bastı
func join() -> void:
	if player_in:
		_leave()
		main.hud.show_notify(tr("Namazı bıraktın."))
		return
	var win: = current_window()
	if win.is_empty() and not running:
		_offer_wait()
		return
	var pl: Player = main.player
	player_in = true
	crew_in.clear()
	var crew: Array = []
	for n in main.crew_members():
		if n.global_position.distance_to(pl.global_position) < 40.0 and n.riding == null and not n.look_female():
			crew.append(n)
	var picks: = _pick_slots(pl.global_position, crew.size())
	_player_slot = picks[0]
	_reserved = picks.duplicate()
	for i in range(1, picks.size()):
		var n: Node = crew[i - 1]
		n.set_meta("namaz", true)
		n.velocity = Vector3.ZERO
		n.global_position = picks[i]
		n.model.rotation.y = PI
		n.model.set_weapon("")
		n.model.look_at_point(null)
		crew_in.append(n)
	_free_slots()
	pl.frozen = true
	pl.velocity = Vector3.ZERO
	pl.global_position = _player_slot
	pl.model.rotation.y = PI
	pl.model.set_weapon("")
	pl.model.look_at_point(null)
	if running:
		# sürmekte olan namaza yetişti: imam hangi rükündeyse oradan uyar
		var cur: String = "namaz_kiyam" if _si < 0 or _si >= _steps.size() else str(_steps[_si][0])
		pl.model.set_pose(cur)
		for n in crew_in:
			n.model.set_pose(cur)
	else:
		pl.model.set_pose("namaz_kiyam")
		_begin(win, true)
	main.hud.show_notify(tr("İmama uydun. Herkes imamla birlikte hareket eder. (Bırakmak için tekrar etkileşim)"))

## Vakit dışında "Namaza katıl": sıradaki vakte kadar camide beklemeyi öner
func _offer_wait() -> void:
	var nv: = next_vakit()
	if int(Game.get("wanted")) > 0:
		main.hud.show_notify(tr("Şu an cemaatle kılınan bir namaz yok. Sıradaki vakit: %s") % _next_text())
		return
	main.hud.show_dialog("İmam Efendi", tr("Şu an cemaatle kılınan bir namaz yok. Sıradaki vakit: %s") % _next_text(), [
		["Vakti camide bekle", func(): _wait_and_join(float(nv[1]))],
		["Vazgeç", Callable()]])

func _wait_and_join(hours: float) -> void:
	Game.day_time += hours + 0.02
	if Game.day_time >= 24.0:
		Game.day_time -= 24.0
		Game.day += 1
	var win: = current_window()
	if win.is_empty():
		return
	_ezan_day[str(win[0])] = Game.day
	_play_ezan(str(win[0]))
	main.hud.show_notify(tr("%s ezanı okunuyor. Kavaklık Camii'nde cemaatle namaz kılınacak.") % tr(AD[win[0]]))
	join()

func _leave() -> void:
	player_in = false
	if main.cam:
		main.cam.focus_yaw = NAN
	_reserved.clear()
	var pl: Player = main.player
	pl.frozen = false
	pl.model.set_pose("")
	for n in crew_in:
		if is_instance_valid(n):
			n.remove_meta("namaz")
			n.model.set_pose("")
	crew_in.clear()

func _next_text() -> String:
	var nv: = next_vakit()
	var mins: = int(float(nv[1]) * 60.0)
	return tr("%s (%d sa %d dk sonra)") % [tr(AD[nv[0]]), mins / 60, mins % 60]

## v0.58.3: namazdayken kamera oyuncuya önden-çaprazdan, yukarıdan bakar (secdede arka görünmez)
func _namaz_cam() -> void:
	var cr: CameraRig = main.cam
	if cr == null:
		return
	var py: float = main.player.model.global_rotation.y
	var pose: String = main.player.model.pose
	# kıyamda yüz, rükû/secde/oturuşta baş tarafı görünsün
	cr.focus_yaw = py + 0.6   # kamera yaw 0 = arkadan; py = yüzün baktığı yön → önden-çapraz
	cr.focus_pitch = -0.42 if pose in ["namaz_kiyam", "namaz_tekbir", ""] else -0.72
	cr.focus_height = 1.2 if pose in ["namaz_kiyam", "namaz_tekbir", ""] else 0.6
	cr.focus_dist = 3.0

## v0.58.3: camiye kadın girmez — ekipteki kadınlar oyuncu camideyken kapının dışında bekler
func _female_crew_tick() -> void:
	var pl: Node3D = main.player
	var inside: bool = player_in or _inside(pl.global_position)
	var rect: Rect2 = main.world.points.get("cami_rect", Rect2())
	var k: = 0
	for n in main.crew_members():
		if not n.look_female():
			continue
		if inside:
			if not n.has_meta("cami_bekle"):
				n.set_meta("cami_bekle", true)
				n.velocity = Vector3.ZERO
				n.global_position = Vector3(rect.get_center().x - 2.0 + k * 1.3, 0.05, rect.end.y + 4.0)
				n.model.rotation.y = PI
				n.model.set_pose("")
			k += 1
		elif n.has_meta("cami_bekle"):
			n.remove_meta("cami_bekle")

# ---------------------------------------------------------------- İmam Efendi ile sohbet
func talk() -> void:
	var pl: Player = main.player
	var opener: String
	var wl: int = int(Game.get("wanted"))
	if pl.model.look.get("mask", false):
		opener = "Evladım, Allah'ın evine yüzü örtülü girilmez. O maskeyi çıkar da öyle konuşalım."
	elif wl >= 2:
		opener = "Peşinde polis var gibi evlat... Cami herkese açıktır ama Allah'tan kaçılmaz. Bir dur, düşün."
	elif Game.equipped != "" and Game.equipped != "yumruk" and Game.ITEMS.get(Game.equipped, {}).get("tur", "") == "ates":
		opener = "Silahını kılıfına koy evlat, burası Allah'ın evi."
	elif Game.health < 40.0:
		opener = "Yaralısın evlat! Önce hastaneye, sonra buraya. Allah şifa versin."
	else:
		var win: = current_window()
		if not win.is_empty():
			opener = tr("Tam vaktinde geldin evlat, %s namazı birazdan kılınacak. Saflara buyur.") % tr(AD[win[0]])
		else:
			opener = tr("Hoş geldin evladım. Sıradaki namaz: %s. Bekleriz.") % _next_text()
	var ch: Array = []
	if not current_window().is_empty() and not player_in:
		ch.append(["Cemaatle namaz kılmak istiyorum", func(): join()])
	ch.append(["Namaz vakitlerini sor", func(): _times()])
	if int(Game.flags.get("imam_dua", -1)) != Game.day:
		ch.append(["Dua iste", func(): _dua()])
	ch.append(["Sadaka ver (50 ₺)", func(): _sadaka()])
	ch.append(["Nasihat iste", func(): _nasihat()])
	ch.append(["Kapat", Callable()])
	main.hud.show_dialog("İmam Efendi", tr(opener), ch)

func _times() -> void:
	var lines: PackedStringArray = []
	for v in VAKIT:
		var mark: = "  ✓" if int(_done_day.get(v[0], -1)) == Game.day else ""
		lines.append("%s  %s%s" % [tr(AD[v[0]]), _hm(float(v[1])), mark])
	main.hud.show_dialog("İmam Efendi", tr("Bugünün vakitleri:") + "\n\n" + "\n".join(lines) + "\n\n" + tr("Sıradaki: %s") % _next_text(), [["Sağ ol hocam", Callable()]])

func _dua() -> void:
	Game.flags["imam_dua"] = Game.day
	Game.health = minf(100.0, Game.health + 25.0)
	Game.stamina = 100.0
	_say("Allah yar ve yardımcın olsun.", 2.5)
	main.hud.show_dialog("İmam Efendi", tr("Rabbim seni kötülükten korusun, yolunu aydınlatsın, ailene sağlık versin. Amin.") + "\n\n" + tr("(Can +25, dayanıklılık yenilendi)"), [["Amin", Callable()]])

func _sadaka() -> void:
	if not Game.spend(50, "Sadaka"):
		main.hud.show_dialog("İmam Efendi", tr("Gönlünden geçen yeter evlat, cebin boşsa üzülme."), [["Sağ ol hocam", Callable()]])
		return
	Game.change_rep(2, 0)
	Game.flags["sadaka_toplam"] = int(Game.flags.get("sadaka_toplam", 0)) + 50
	main.hud.show_dialog("İmam Efendi", tr("Allah kabul etsin, verdiğinin bin katını versin. Bu para mahallenin yetimlerine gidecek."), [["Amin", Callable()]])

func _nasihat() -> void:
	var pool: Array = []
	if int(Game.get("rep_sokak")) > 30:
		pool.append("Sokakta adın büyüyor diyorlar evlat. Ama unutma, sokağın verdiği ad çabuk silinir; iyilik kalır.")
	if int(Game.get("rep_mahalle")) > 30:
		pool.append("Mahalle seni seviyor evlat, esnaf senden hayır görüyor. Bu güveni boşa harcama.")
	if main.crew_size() > 0:
		pool.append("Arkadaşların sana emanet evlat. Onları yanlış yola sürükleme, birbirinize sahip çıkın.")
	if Game.money > 5000:
		pool.append("Kazancın bereketli olsun, ama helalinden olsun. Haram para eve huzur getirmez.")
	if int(Game.flags.get("namaz_sayisi", 0)) >= 3:
		pool.append("Seni saflarda görmek ne güzel evlat. Namaz insanı kötülükten alıkoyar.")
	pool.append_array([
		"Öfkelendiğinde otur, oturuyken öfkelendiysen kalk, bir su iç. Öfkeyle kalkan zararla oturur.",
		"Komşun açken tok yatma evlat. Mahalle dediğin birbirine yaslanan duvarlardır.",
		"Anana babana bir telefon aç bugün. Onların duası en büyük kalkandır.",
		"Kimseye haksızlık etme; bugün güçlüsün, yarın başkası güçlü olur.",
	])
	main.hud.show_dialog("İmam Efendi", tr(pool.pick_random()), [["Haklısın hocam", Callable()], ["Başka bir şey sor", func(): talk()]])
