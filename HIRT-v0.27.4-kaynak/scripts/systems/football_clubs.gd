class_name FootballClubs
extends RefCounted
## v0.78.0: Mahallenin üç futbol kulübü — her halı saha bir kulübün tesisi.
## Her kulübün altyapısı (U14, U15, U16, U17, U18) ve A takımı farklı saatlerde antrenman yapar;
## hafta sonu lig maçları (iç saha / deplasman), Çarşamba akşamı A takımları derbisi, Salı sabahı seçme,
## ayda bir Pazar akşamı kulüp şenliği. Program saatten ve günden hesaplanır (kayıt gerektirmez).
## Armalar ve tesis donanımı Blender'da: anim_blender/kulup_kur.py → assets/models/kulup/

const GROUPS: = ["U14", "U15", "U16", "U17", "U18", "A"]
## yaş grubuna göre boy (HumanModel "height") ve çocuk gövdesi
const GROUP_BODY: = {"U14": [0.72, true], "U15": [0.76, true], "U16": [0.8, true], "U17": [0.9, false], "U18": [0.95, false], "A": [1.0, false]}

const CLUBS: = [
	{"id": "batitepe", "ad": "Batıtepe Gençlerbirliği SK", "kisa": "BATITEPE GB", "tesis": "BATITEPE GENÇLİK TESİSLERİ", "kurulus": 1968,
		"ev": [Color(0.78, 0.08, 0.08), Color(0.96, 0.96, 0.95)], "dep": [Color(0.96, 0.96, 0.95), Color(0.78, 0.08, 0.08)],
		"hocalar": {"U14": "Nevzat Hoca", "U15": "Levent Hoca", "U16": "Ümit Hoca", "U17": "Ersin Hoca", "U18": "Serdar Hoca", "A": "Teknik Direktör Yılmaz Hoca"},
		"saat": {"U14": [8.0, 9.5], "U15": [10.0, 11.5], "U16": [12.0, 13.5], "U17": [14.5, 16.0], "U18": [16.5, 18.0], "A": [19.0, 20.75]}},
	{"id": "bulvar", "ad": "Bulvar Gücü FK", "kisa": "BULVAR GÜCÜ", "tesis": "BULVAR GÜCÜ FUTBOL AKADEMİSİ", "kurulus": 1981,
		"ev": [Color(0.06, 0.13, 0.4), Color(0.97, 0.8, 0.1)], "dep": [Color(0.97, 0.8, 0.1), Color(0.06, 0.13, 0.4)],
		"hocalar": {"U14": "Cengiz Hoca", "U15": "Oktay Hoca", "U16": "Barış Hoca", "U17": "Tamer Hoca", "U18": "Murat Hoca", "A": "Teknik Direktör Kâzım Hoca"},
		"saat": {"U14": [9.0, 10.5], "U15": [11.0, 12.5], "U16": [13.0, 14.5], "U17": [15.0, 16.5], "U18": [17.0, 18.5], "A": [19.5, 21.25]}, "iki_saha": true},
	{"id": "guneyyamac", "ad": "Güney Yamacı Spor Kulübü", "kisa": "GÜNEY YAMACI SK", "tesis": "GÜNEY YAMACI SPOR KULÜBÜ TESİSLERİ", "kurulus": 1975,
		"ev": [Color(0.08, 0.42, 0.18), Color(0.96, 0.96, 0.95)], "dep": [Color(0.96, 0.96, 0.95), Color(0.08, 0.42, 0.18)],
		"hocalar": {"U14": "Hakan Hoca", "U15": "Sinan Hoca", "U16": "Volkan Hoca", "U17": "Erdal Hoca", "U18": "Gökhan Hoca", "A": "Teknik Direktör Rıdvan Hoca"},
		"saat": {"U14": [8.5, 10.0], "U15": [10.5, 12.0], "U16": [13.5, 15.0], "U17": [15.5, 17.0], "U18": [17.5, 19.0], "A": [20.0, 21.75]}},
]

## şehrin öbür mahallelerinden gelen konuk takımlar (deplasman formalarıyla)
const VISITORS: = [
	{"ad": "Sanayi Demirspor", "kisa": "SANAYİ DS", "renk": [Color(0.95, 0.45, 0.05), Color(0.08, 0.08, 0.08)], "hoca": "Demirspor Hocası Fikret"},
	{"ad": "Yokuşbaşı Gençlik", "kisa": "YOKUŞBAŞI G", "renk": [Color(0.42, 0.15, 0.55), Color(0.96, 0.96, 0.95)], "hoca": "Yokuşbaşı Hocası Cemal"},
	{"ad": "Çarşıbaşı Belediyespor", "kisa": "ÇARŞIBAŞI BLD", "renk": [Color(0.35, 0.65, 0.92), Color(0.96, 0.96, 0.95)], "hoca": "Belediyespor Hocası Ahmet"},
	{"ad": "Doğu Parkı Anadolu", "kisa": "DOĞU PARKI A", "renk": [Color(0.5, 0.08, 0.12), Color(0.35, 0.65, 0.92)], "hoca": "Anadolu Hocası Turgay"},
]

## gün: Game.day (1'den başlar). Haftanın günü: 0 Pazartesi … 6 Pazar
static func weekday(day: int) -> int:
	return (maxi(1, day) - 1) % 7

static func week(day: int) -> int:
	return (maxi(1, day) - 1) / 7

## takım bilgisi: {"ad","kisa","forma":[üst, şort],"hoca"}
static func club_team(ci: int, grp: String, away_kit: bool = false) -> Dictionary:
	var c: Dictionary = CLUBS[ci]
	return {"ad": c["ad"], "kisa": c["kisa"], "forma": c["dep"] if away_kit else c["ev"], "hoca": c["hocalar"][grp], "kulup": ci}

static func visitor_team(vi: int) -> Dictionary:
	var v: Dictionary = VISITORS[vi % VISITORS.size()]
	return {"ad": v["ad"], "kisa": v["kisa"], "forma": v["renk"], "hoca": v["hoca"], "kulup": -1}

## Hafta sonu lig maçı: kulübün bu grubu bu hafta evde mi, rakip kim?
static func league_fixture(ci: int, grp: String, day: int) -> Dictionary:
	var gi: = GROUPS.find(grp)
	var w: = week(day)
	# yerel derbi haftası: iki komşu kulüp birbiriyle oynar (iki taraf için de aynı maç), üçüncüsü başka mahalleden konuk alır ya da deplasmana gider
	var pa: = (w + gi) % 3
	var pb: = (pa + 1) % 3
	if (w + gi) % 2 == 0 and (ci == pa or ci == pb):
		var other: = pb if ci == pa else pa
		var host: = pa if (w / 2) % 2 == 0 else pb
		var home_l: bool = ci == host
		return {"home": home_l, "opp": club_team(other, grp, home_l)}
	var home: bool = (w + ci + gi) % 2 == 0
	return {"home": home, "opp": visitor_team(w * 3 + ci * 2 + gi)}

## Bir kulübün bir gündeki tüm oturumları (kendi sahasında olanlar). Sıralı.
## saha: "ana" ya da "antrenman" — iki sahalı kulüpte (Bulvar Gücü) altyapının U14–U16 antrenmanları yan sahada,
## U17, U18, A takımı antrenmanları ve bütün maçlar ana sahada yapılır.
## oturum: {"t0","t1","tur": "antrenman"|"mac"|"derbi"|"secme"|"senlik","grup","ev":takım,"konuk":takım,"baslik"}
static func sessions(ci: int, day: int, saha: String = "ana") -> Array:
	var out: Array = []
	var wd: = weekday(day)
	var c: Dictionary = CLUBS[ci]
	var two: bool = c.get("iki_saha", false)
	if saha == "antrenman" and wd > 4:
		return out   # hafta sonu yan saha boş, maçlar ana sahada
	var saat: Dictionary = c["saat"]
	if wd <= 4:
		for g in GROUPS:
			if two and ((saha == "antrenman") != (g in ["U14", "U15", "U16"])):
				continue
			var hh: Array = saat[g]
			var tur: = "antrenman"
			if wd == 1 and g == "U14":
				tur = "secme"
			if wd == 2 and g == "A":
				continue   # Çarşamba akşamı A takımı derbiye hazırlanır (aşağıda)
			out.append({"t0": hh[0], "t1": hh[1], "tur": tur, "grup": g, "ev": club_team(ci, g), "konuk": club_team(ci, g),
				"baslik": ("%s %s SEÇMELERİ" % [c["kisa"], g]) if tur == "secme" else ("%s %s ANTRENMAN" % [c["kisa"], g])})
		if wd == 2 and saha == "ana":
			# Çarşamba 20:00 derbi: ev sahibi her hafta değişir; ev sahibi olmayan kulübün sahasında A takımı antrenmanı yapılmaz
			var w: = week(day)
			var host: = w % 3
			var guest: = (w + 1) % 3
			if ci == host:
				out.append({"t0": 20.0, "t1": 21.75, "tur": "derbi", "grup": "A", "ev": club_team(host, "A"), "konuk": club_team(guest, "A", true),
					"baslik": "DERBİ: %s - %s" % [CLUBS[host]["kisa"], CLUBS[guest]["kisa"]]})
			elif ci != guest:
				var hh2: Array = saat["A"]
				out.append({"t0": hh2[0], "t1": hh2[1], "tur": "antrenman", "grup": "A", "ev": club_team(ci, "A"), "konuk": club_team(ci, "A"), "baslik": "%s A ANTRENMAN" % c["kisa"]})
	else:
		# hafta sonu: Cumartesi U14-U16, Pazar U17-U18-A; maçlar 10:00'dan itibaren ikişer saat arayla
		var gs: Array = ["U14", "U15", "U16"] if wd == 5 else ["U17", "U18", "A"]
		var k: = 0
		for g in gs:
			var t0: = 10.0 + k * 2.5 + ci * 0.25
			var fx: = league_fixture(ci, g, day)
			if fx["home"]:
				var opp: Dictionary = fx["opp"]
				out.append({"t0": t0, "t1": t0 + 1.75, "tur": "mac", "grup": g, "ev": club_team(ci, g), "konuk": opp,
					"baslik": "%s %s: %s - %s" % ["LİG", g, c["kisa"], opp["kisa"]]})
			k += 1
		if wd == 6 and week(day) % 4 == 3:
			out.append({"t0": 18.0, "t1": 20.0, "tur": "senlik", "grup": "U14", "ev": club_team(ci, "U14"), "konuk": club_team(ci, "U15", true),
				"baslik": "%s KULÜP ŞENLİĞİ" % c["kisa"]})
	out.sort_custom(func(a, b): return float(a["t0"]) < float(b["t0"]))
	return out

## Geçmiş bir maçın skoru (sabit, tohumdan): [ev, konuk]
static func result(ci: int, grp: String, day: int) -> Array:
	var h: = absi(hash("%d_%s_%d" % [ci, grp, day]))
	return [h % 4, (h / 7) % 3]

static func fmt_t(t: float) -> String:
	return "%02d:%02d" % [int(t), int(round(fmod(t, 1.0) * 60.0)) % 60]

## Kulüp programı metni (hocayla konuşunca, bilgisayardan ya da tesisteki panodan)
static func program_text(ci: int, day: int, saha: String = "ana") -> String:
	var c: Dictionary = CLUBS[ci]
	var lines: PackedStringArray = []
	lines.append("Bugün (%s):" % Game.day_name(day))
	var ss: = sessions(ci, day, saha)
	if CLUBS[ci].get("iki_saha", false):
		var other: = sessions(ci, day, "antrenman" if saha == "ana" else "ana")
		for o in other:
			o = (o as Dictionary).duplicate()
			o["yan"] = true
			ss.append(o)
		ss.sort_custom(func(a, b): return float(a["t0"]) < float(b["t0"]))
	if ss.is_empty():
		lines.append("  Sahada program yok — takımlar deplasmanda.")
	for s in ss:
		var tur: String = {"antrenman": "antrenman", "mac": "lig maçı", "derbi": "derbi", "secme": "seçme", "senlik": "şenlik"}[s["tur"]]
		var who: String = str(s["ev"]["hoca"])
		lines.append("  %s–%s  %s %s (%s)%s" % [fmt_t(s["t0"]), fmt_t(s["t1"]), s["grup"], tur, who if s["tur"] != "mac" else "%s - %s" % [s["ev"]["kisa"], s["konuk"]["kisa"]], "  · yan saha" if (s.get("yan", false) != (saha == "antrenman")) and CLUBS[ci].get("iki_saha", false) else ""])
	# hafta sonu fikstürü
	var wd: = weekday(day)
	var sat: = day + (5 - wd) if wd <= 5 else day + 6
	var fl: PackedStringArray = []
	for g in GROUPS:
		var dd: = sat if g in ["U14", "U15", "U16"] else sat + 1
		var fx: = league_fixture(ci, g, dd)
		fl.append("%s %s %s %s" % ["Cmt" if dd == sat else "Paz", g, "iç saha:" if fx["home"] else "dep.:", fx["opp"]["kisa"]])
	lines.append("Fikstür: " + " · ".join(fl.slice(0, 3)))
	lines.append("         " + " · ".join(fl.slice(3, 6)))
	# geçen haftanın sonuçları
	if day > 7:
		var ls: = sat - 7
		var res: PackedStringArray = []
		for g in GROUPS:
			var dd2: = ls if g in ["U14", "U15", "U16"] else ls + 1
			var fx2: = league_fixture(ci, g, dd2)
			var r: = result(ci, g, dd2)
			res.append("%s %d-%d" % [g, r[0] if fx2["home"] else r[1], r[1] if fx2["home"] else r[0]])
		lines.append("Geçen hafta: " + " · ".join(res))
	return "\n".join(lines)
