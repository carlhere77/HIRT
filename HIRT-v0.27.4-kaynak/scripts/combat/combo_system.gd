class_name ComboSystem
extends RefCounted
## v0.64.0: zamanlamaya dayalı kombo sistemi.
## Girdi tamponu (input buffering), kombo penceresi, aynı tuşu durmadan basmaya karşı ceza.

const BUFFER_T: = 0.32   # vuruş sürerken basılan bir sonraki tuş bu kadar saklanır
const SPAM_GAP: = 0.11   # bundan sık basışlar "tuşa vurma" sayılır

var history: Array = []          # yürüyen kombo: [{"tok", "move"}]
var window_until: = 0.0          # kombonun sürdüğü son an (oyun saati sn)
var buffered: = ""               # tampondaki girdi
var buffered_at: = -10.0
var _last_press: = -10.0
var _same_tok: = ""
var _same_n: = 0
var spam: = 0.0                  # 0..1 — tuşa vurma cezası
var last_combo: Dictionary = {}  # son tamamlanan kombo
var completed: = 0

func now() -> float:
	return Time.get_ticks_msec() / 1000.0

## Girdi geldiğinde çağrılır. Tuşa çok sık basma sayılırsa false döner (girdi yutulur).
func press(tok: String) -> bool:
	var t: = now()
	if t - _last_press < SPAM_GAP:
		spam = minf(1.0, spam + 0.2)
		return false
	_last_press = t
	if tok == _same_tok:
		_same_n += 1
	else:
		_same_tok = tok
		_same_n = 1
	# aynı tuşu kombo dışında durmadan basmak: hasar ve dayanıklılık cezası birikir
	if _same_n > 4 and not (tok == "L" and history.size() < 4):
		spam = minf(1.0, spam + 0.12)
	return true

func tick(delta: float) -> void:
	spam = maxf(0.0, spam - delta * 0.35)
	if history.size() > 0 and now() > window_until:
		history.clear()
	if buffered != "" and now() - buffered_at > BUFFER_T:
		buffered = ""

func buffer(tok: String) -> void:
	buffered = tok
	buffered_at = now()

func take_buffer() -> String:
	var b: = buffered
	buffered = ""
	return b

## Girdi + yürüyen komboya göre yapılacak hareketi seçer.
## known: oyuncunun bildiği hareketler, style: seçili stil. Dönüş: {"move", "combo" (tamamlandıysa ad), "bonus"}
func resolve(tok: String, default_move: String, known: Callable, style: String) -> Dictionary:
	var seq: Array = []
	for h in history:
		seq.append(h["tok"])
	seq.append(tok)
	var best: Dictionary = {}
	var best_full: Dictionary = {}
	for c in CombatDB.lib().combos:
		var cs: Array = c["seq"]
		if cs.size() < seq.size():
			continue
		if str(c.get("style", "")) != "" and str(c["style"]) != style:
			continue
		var ok: = true
		for i in seq.size():
			if str(cs[i]) != str(seq[i]):
				ok = false
				break
			# önceki adımlarda gerçekten o hareket yapılmış olmalı
			if i < history.size() and str(c["moves"][i]) != str(history[i]["move"]) and str(c["moves"][i]) != "dodge" and str(c["moves"][i]) != "parry":
				ok = false
				break
		if not ok:
			continue
		var mv: String = str(c["moves"][seq.size() - 1])
		if not known.call(mv):
			continue
		if cs.size() == seq.size():
			if best_full.is_empty() or float(c["bonus"]) > float(best_full["bonus"]):
				best_full = c
		elif best.is_empty():
			best = c
	if not best_full.is_empty():
		return {"move": str(best_full["moves"][seq.size() - 1]), "combo": str(best_full["name"]), "bonus": float(best_full["bonus"]), "cont": not best.is_empty()}
	if not best.is_empty():
		return {"move": str(best["moves"][seq.size() - 1]), "combo": "", "bonus": 1.0, "cont": true}
	# eşleşen kombo yok: zincir yeniden başlar
	history.clear()
	return {"move": default_move, "combo": "", "bonus": 1.0, "cont": false}

## Hareket gerçekten başladığında kaydedilir. window: hareketin toparlanma + kombo süresi
func commit(tok: String, move: String, window: float, combo_name: String, more: bool) -> void:
	history.append({"tok": tok, "move": move})
	window_until = now() + window
	if combo_name != "":
		completed += 1
		last_combo = {"name": combo_name, "t": now()}
		if not more:
			history.clear()
	if history.size() > 6:
		history.pop_front()

## Savunma, savuşturma, kaçınma gibi kombo başlatan olaylar
func mark(tok: String, move: String, window: float = 0.7) -> void:
	history = [{"tok": tok, "move": move}]
	window_until = now() + window

func reset() -> void:
	history.clear()
	buffered = ""

func damage_mult() -> float:
	return 1.0 - spam * 0.35

func stamina_mult() -> float:
	return 1.0 + spam * 0.4
