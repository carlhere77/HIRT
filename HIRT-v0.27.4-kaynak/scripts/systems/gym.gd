extends Node
## v0.24.3: Demir Spor Salonu — ücretsiz, 12 aletin hepsi kullanılabilir.
## Her alet günde bir kez çalıştırılır; her antrenman Kondisyon ya da Güç puanı verir (4 puan = 1 seviye, en çok 5).

const PER_LEVEL: = 4
const STAMINA_COST: = 22.0

## id: [ad, kategori, dakika, metin]
const STATIONS: = {
	"kosu": ["Koşu bandı", "kondisyon", 30, "Bandı 12'ye açtın, yarım saat koştun. Ekranda 5,8 km yazıyor; tişört sırılsıklam."],
	"bisiklet": ["Kondisyon bisikleti", "kondisyon", 30, "Direnci yükselttin, yokuş çıkar gibi pedal çevirdin. Bacaklar yanıyor."],
	"kurek": ["Kürek makinesi", "kondisyon", 20, "Çek, it, çek, it... 2000 metreyi bitirdin. Sırtın ve kolların titriyor."],
	"ip": ["Atlama ipi ve step", "kondisyon", 15, "Üç tur ip, üç tur step. Hoca Tarık saydı: \"Ayakların hafiflemiş evlat.\""],
	"hiztopu": ["Hız topu", "kondisyon", 15, "Tak-tak-tak-tak... Ritmi tutturdun; gözlerin ve ellerin hızlandı."],
	"torba": ["Kum torbası", "guc", 20, "Sol-sol-sağ, kroşe, aparkat. Torba zincirinde sallanıyor, eldivenler ıslak."],
	"bench": ["Bench press", "guc", 25, "Beş set, sekiz tekrar. Son tekrarda Hoca Tarık barı tuttu: \"Kalk! Kalk!\""],
	"squat": ["Squat kafesi", "guc", 25, "Barı omzuna aldın, beş set squat. Merdiven çıkmak yarın zor olacak."],
	"dambil": ["Dambıl rafı", "guc", 20, "Biceps, omuz, yan açış... Aynada kollarına bir bakış attın."],
	"lat": ["Lat pulldown / kablo", "guc", 20, "Kabloyu göğsüne çektin; sırtındaki kaslar ilk kez kendini belli etti."],
	"leg": ["Leg press", "guc", 20, "Platforma iki plaka daha taktın, dört set bastın. Bacakların demir gibi."],
	"barfiks": ["Barfiks barı", "guc", 15, "Asıldın, çekildin. Son tekrarda çenen barı zor geçti ama geçti."],
}

var main: Node

func setup(m: Node) -> void:
	main = m
	var P: Dictionary = main.world.points
	for id in STATIONS:
		if P.has("gym_" + id):
			Interactable.create(main, P["gym_" + id] + Vector3(0, 1.0, 0), 0.85, "%s · çalış" % STATIONS[id][0], "gym", id)

func level(key: String) -> int:
	return int(Game.flags.get(key, 0))

func points(key: String) -> int:
	return int(Game.flags.get(key + "_xp", 0))

func used_today(id: String) -> bool:
	return int(Game.flags.get("gym_" + id + "_gun", -1)) == Game.day

func _bar(key: String) -> String:
	var lvl: = level(key)
	if lvl >= 5:
		return "%s: 5/5 (zirve)" % ("Kondisyon" if key == "kondisyon" else "Güç")
	var p: = points(key)
	return "%s: %d/5   [%s%s] %d/%d" % ["Kondisyon" if key == "kondisyon" else "Güç", lvl, "■".repeat(p), "□".repeat(PER_LEVEL - p), p, PER_LEVEL]

func progress_text() -> String:
	var free: = 0
	for id in STATIONS:
		if not used_today(id):
			free += 1
	return "%s\n%s\nBugün kullanabileceğin alet: %d/%d" % [_bar("kondisyon"), _bar("guc"), free, STATIONS.size()]

func use(id: String) -> void:
	if not STATIONS.has(id):
		return
	var s: Array = STATIONS[id]
	var hud: HUD = main.hud
	var key: String = s[1]
	if used_today(id):
		hud.show_notify("%s bugün tamam. Kas dinlenince büyür; yarın yine gel." % s[0])
		return
	if Game.stamina < STAMINA_COST:
		hud.show_dialog("Hoca Tarık", "Nefesin kesilmiş evlat. Biraz otur, su iç, bir şey ye; sonra devam.", [["Tamam", Callable()]])
		return
	var P: Dictionary = main.world.points
	if P.has("gym_" + id):
		main.player.teleport(P["gym_" + id] + Vector3(0, 0.1, 0), float(P.get("gymy_" + id, 0.0)))
	Game.flags["gym_" + id + "_gun"] = Game.day
	Game.stamina = maxf(0.0, Game.stamina - STAMINA_COST)
	Game.stamina_changed.emit(Game.stamina)
	Game.day_time = minf(Game.day_time + float(s[2]) / 60.0, 23.95)
	var msg: String = s[3]
	if level(key) < 5:
		var p: = points(key) + 1
		if p >= PER_LEVEL:
			Game.flags[key] = level(key) + 1
			Game.flags[key + "_xp"] = 0
			msg += "\n\nSEVİYE ATLADIN! %s artık %d/5. %s" % ["Kondisyon" if key == "kondisyon" else "Güç", level(key), "Koşarken ve vururken daha az yorulursun." if key == "kondisyon" else "Yumrukların ve sopan daha sert iner."]
			Sfx.play("coin", -4.0)
		else:
			Game.flags[key + "_xp"] = p
	else:
		msg += "\n\n(Bu alanda zirvedesin; antrenman formunu korur.)"
	hud.show_dialog("%s · %d dk" % [s[0], int(s[2])], msg + "\n\n" + progress_text(), [["Devam", Callable()]])

func keeper_talk() -> void:
	main.hud.show_dialog("Hoca Tarık", "Burada üyelik yok, para yok evlat. Mahallenin çocuğu ücretsiz çalışır. Koşu bandı, bisiklet, kürek, ip, hız topu kondisyonu; kum torbası, bench, squat, dambıl, lat, leg press, barfiks gücü geliştirir. Aletin başına geç, etkileşime bas. Her aleti günde bir kez kullan, fazlası sakatlar.\n\n" + progress_text(), [["Eyvallah hocam.", Callable()]])
