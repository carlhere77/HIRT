class_name IsletmeSim
extends RefCounted






const SURUM: = 2


static func hazirla(b: Dictionary) -> void :
	if int(b.get("v", 1)) >= SURUM and b.has("urunler"):
		return
	var tur: String = b["tur"]
	var eski: Dictionary = b.get("stok", {})
	var ort: = 100.0
	if not eski.is_empty():
		ort = 0.0
		for k in eski:
			ort += float(eski[k])
		ort /= eski.size()
	if not b.has("mobilya"):
		var lst: Array = []
		for m in IsletmeVeri.YERLESIM.get(tur, []):
			lst.append([m[0], m[1], m[2], m[3]])
		b["mobilya"] = lst
	var u: = {}
	for sku in IsletmeVeri.urunler(tur):
		var d: Array = IsletmeVeri.urun(tur, sku)
		u[sku] = {"depo": 0, "raf": 0, "fiyat": int(d[2]), "maliyet": IsletmeVeri.alis(tur, sku), "oto": true, "min": 0, "hedef": 0, "satis": 0}
	b["urunler"] = u
	b["depo_sev"] = int(b.get("depo_sev", 1))
	b["siparisler"] = b.get("siparisler", [])
	b["finans"] = b.get("finans", [])
	b["rakipler"] = _rakip_kur(b)
	b["bugun"] = _bugun_bos()
	b["v"] = SURUM

	oto_hedefler(b)
	for sku in u:
		var cap: = raf_kap(b, sku)
		u[sku]["raf"] = int(cap * ort / 100.0)
		u[sku]["depo"] = int(u[sku]["hedef"] * 0.4)
	b.erase("stok")

static func _bugun_bos() -> Dictionary:
	return {"musteri": 0, "satilan": 0, "ciro": 0.0, "smm": 0.0, "kayip": 0, "kuyruk": 0, "talep": 0, "saat": {}}

static func _rakip_kur(b: Dictionary) -> Array:
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(str(b["tur"]) + str(b.get("ad", "")))
	var out: Array = []
	var adlar: Array = (IsletmeVeri.RAKIP_ADLARI.get(str(b["tur"]), ["Rakip"]) as Array).duplicate()
	for i in 2 + rng.randi() % 2:
		if adlar.is_empty():
			break
		var nm: String = adlar.pop_at(rng.randi() % adlar.size())
		out.append({"ad": nm, "fiyat": snappedf(rng.randf_range(0.88, 1.12), 0.01), "kalite": snappedf(rng.randf_range(45.0, 78.0), 0.1), 
			"reklam": 1.0, "kampanya_bitis": -1, "acik": true})
	return out


static func raf_kap(b: Dictionary, sku: String) -> int:

	var tur: String = b["tur"]
	var d: Array = IsletmeVeri.urun(tur, sku)
	if d.is_empty():
		return 0
	var sak: Array = d[3]
	var top: = 0.0
	for m in b.get("mobilya", []):
		var md: Dictionary = IsletmeVeri.mob(str(m[0]))
		var msak: Array = md.get("saklama", [])
		var ortak: = false
		for s in sak:
			if s in msak:
				ortak = true
		if not ortak:
			continue

		var n: = 0
		for k in IsletmeVeri.urunler(tur):
			var ks: Array = IsletmeVeri.urun(tur, k)[3]
			for s in ks:
				if s in msak:
					n += 1
					break
		top += float(md["kap"]) / maxf(1.0, n)
	return int(top)

static func depo_kap(b: Dictionary) -> int:
	var sev: = clampi(int(b.get("depo_sev", 1)), 1, 3)
	var c: int = IsletmeVeri.DEPO_SEV[sev - 1][1]
	for m in b.get("mobilya", []):
		c += int(IsletmeVeri.mob(str(m[0])).get("depo", 0))
	return c

static func depo_dolu(b: Dictionary) -> int:
	var t: = 0
	for sku in b["urunler"]:
		t += int(b["urunler"][sku]["depo"])
	return t

static func yolda(b: Dictionary, sku: String) -> int:
	var t: = 0
	for s in b.get("siparisler", []):
		if str(s["sku"]) == sku:
			t += int(s["adet"])
	return t


static func oto_hedefler(b: Dictionary) -> void :
	var tur: String = b["tur"]
	var ak: Array = IsletmeVeri.AKIS.get(tur, [60, 1, 2, 1.2])
	var gunluk: float = float(ak[0]) * (float(ak[1]) + float(ak[2])) * 0.5
	var pop_t: = 0.0
	for sku in IsletmeVeri.urunler(tur):
		pop_t += float(IsletmeVeri.urun(tur, sku)[6])
	for sku in b["urunler"]:
		var u: Dictionary = b["urunler"][sku]
		var pay: float = float(IsletmeVeri.urun(tur, sku)[6]) / maxf(0.1, pop_t)
		var h: = int(gunluk * pay * 1.6) + raf_kap(b, sku)
		u["hedef"] = maxi(6, h)
		u["min"] = maxi(3, int(h * 0.35))

static func kasa_sayisi(b: Dictionary) -> int:
	var n: = 0
	for m in b.get("mobilya", []):
		if bool(IsletmeVeri.mob(str(m[0])).get("kasa", false)):
			n += 1
	return n

static func cazibe(b: Dictionary) -> float:
	var c: = 0.0
	for m in b.get("mobilya", []):
		c += float(IsletmeVeri.mob(str(m[0])).get("cazibe", 0.0))
	return c

static func elektrik(b: Dictionary) -> int:
	var e: = 12
	for m in b.get("mobilya", []):
		e += int(IsletmeVeri.mob(str(m[0])).get("elek", 0))
	return e

static func guvenlik(b: Dictionary) -> bool:
	for m in b.get("mobilya", []):
		if bool(IsletmeVeri.mob(str(m[0])).get("guvenlik", false)):
			return true
	return false


static func fiyat_endeksi(b: Dictionary) -> float:
	var tur: String = b["tur"]
	var t: = 0.0
	var w: = 0.0
	for sku in b["urunler"]:
		var d: Array = IsletmeVeri.urun(tur, sku)
		var p: float = float(d[6])
		t += float(b["urunler"][sku]["fiyat"]) / float(d[2]) * p
		w += p
	return t / maxf(0.01, w)

static func cesit(b: Dictionary) -> float:
	var n: = 0
	var var_n: = 0
	for sku in b["urunler"]:
		n += 1
		if int(b["urunler"][sku]["raf"]) > 0:
			var_n += 1
	return float(var_n) / maxf(1.0, n)


static func pazar(b: Dictionary, d: int) -> Dictionary:
	var biz: = maxf(5.0, float(b.get("memnun", 55.0))) * pow(1.0 / maxf(0.5, fiyat_endeksi(b)), 1.6) * reklam_f(b, d) * (1.0 + 0.04 * cazibe(b))
	var toplam: = biz
	var paylar: Array = []
	for r in b.get("rakipler", []):
		if not bool(r.get("acik", true)):
			continue
		var ra: = float(r["kalite"]) * pow(1.0 / float(r["fiyat"]), 1.6) * (1.35 if int(r.get("kampanya_bitis", -1)) >= d else 1.0)
		toplam += ra
		paylar.append([str(r["ad"]), ra])
	var pay: = biz / maxf(1.0, toplam)
	var out: = {"pay": pay, "carpan": clampf(pay / 0.4, 0.45, 1.9), "rakip": []}
	for p in paylar:
		(out["rakip"] as Array).append([p[0], float(p[1]) / toplam])
	return out

static func reklam_f(b: Dictionary, d: int) -> float:
	var k: Variant = b.get("kampanya", null)
	if typeof(k) == TYPE_DICTIONARY and int(k.get("bitis", -1)) >= d:
		var f: float = float(Business.CAMPAIGNS[str(k["tur"])]["carpan"])
		if str(b["tur"]) == "eticaret" and str(k["tur"]) == "sosyal":
			f += 0.13
		return f
	return 1.0


static func saat_musteri(biz: Node, id: String, b: Dictionary, h: int, d: int = -1) -> float:
	if h < 8 or h > 21:
		return 0.0
	var tur: String = b["tur"]
	var ak: Array = IsletmeVeri.AKIS.get(tur, [60, 1, 2, 1.2])
	var t: Dictionary = Business.TYPES[tur]
	var cov: = clampf(biz.staff_eff(b) / float(t["ihtiyac"]), 0.0, 1.0)
	if cov <= 0.0:
		return 0.0
	var lv: = clampi(int(b.get("seviye", 1)), 1, 3)
	if d < 0:
		d = Game.day
	var zone_f: = 1.0
	if tur != "eticaret":
		var zo: String = str(Game.zones.get(biz.place_name(id), ""))
		zone_f = 1.1 if zo == "biz" else (0.9 if zo in ["cakal", "kartal", "kurt"] else 1.0)
	var wk: = 1.15 if (d % 7) in [5, 6] and tur != "eticaret" else 1.0
	var sat: = float(b.get("memnun", 55.0))
	var m: float = float(ak[0]) * float(IsletmeVeri.SAAT_EGRI[h - 8]) * float(Business.LEVEL_F[lv - 1]) * pow(cov, 0.6) * zone_f * wk * biz.demand(b, d)\
	* (0.55 + sat / 100.0 * 0.6) * float(pazar(b, d)["carpan"]) * (0.4 + 0.6 * cesit(b)) * (1.06 if bool(b.get("sadakat", false)) else 1.0)
	return m


static func alisveris(b: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var tur: String = b["tur"]
	var ak: Array = IsletmeVeri.AKIS.get(tur, [60, 1, 2, 1.2])
	var esn: float = ak[3]
	var n: = rng.randi_range(int(ak[1]), int(ak[2]))
	var keys: Array = b["urunler"].keys()
	var w: Array = []
	var tw: = 0.0
	for sku in keys:
		var d: Array = IsletmeVeri.urun(tur, sku)
		var u: Dictionary = b["urunler"][sku]
		var pf: = pow(float(d[2]) / maxf(1.0, float(u["fiyat"])), esn)
		var promo: = 1.4 if str(b.get("one_cikan", "")) == sku and _promo_var(b) else 1.0
		var ww: = float(d[6]) * pf * promo
		w.append(ww)
		tw += ww
	var out: = {"adet": 0, "tutar": 0.0, "smm": 0.0, "kayip": 0, "urunler": []}
	for _k in n:
		var r: = rng.randf() * tw
		var i: = 0
		while i < w.size() - 1 and r > float(w[i]):
			r -= float(w[i])
			i += 1
		var sku: String = keys[i]
		var u: Dictionary = b["urunler"][sku]
		var d: Array = IsletmeVeri.urun(tur, sku)

		var oran: = float(u["fiyat"]) / float(d[2])
		if oran > 1.0 and rng.randf() < clampf((oran - 1.0) * esn * 0.9, 0.0, 0.85):
			continue
		if int(u["raf"]) <= 0:
			out["kayip"] = int(out["kayip"]) + 1
			continue
		u["raf"] = int(u["raf"]) - 1
		u["satis"] = int(u.get("satis", 0)) + 1
		out["adet"] = int(out["adet"]) + 1
		out["tutar"] = float(out["tutar"]) + float(u["fiyat"])
		out["smm"] = float(out["smm"]) + float(u["maliyet"])
		(out["urunler"] as Array).append(sku)
	return out

static func _promo_var(b: Dictionary) -> bool:
	for m in b.get("mobilya", []):
		if bool(IsletmeVeri.mob(str(m[0])).get("promo", false)):
			return true
	return false

static func kaydet_satis(b: Dictionary, r: Dictionary, h: int) -> void :
	var bg: Dictionary = b["bugun"]
	bg["musteri"] = int(bg["musteri"]) + 1
	bg["satilan"] = int(bg["satilan"]) + int(r["adet"])
	bg["ciro"] = float(bg["ciro"]) + float(r["tutar"])
	bg["smm"] = float(bg["smm"]) + float(r["smm"])
	bg["kayip"] = int(bg["kayip"]) + int(r["kayip"])
	bg["talep"] = int(bg["talep"]) + int(r["adet"]) + int(r["kayip"])
	var hs: Dictionary = bg["saat"]
	hs[str(h)] = float(hs.get(str(h), 0.0)) + float(r["tutar"])


static func kasa_kap(biz: Node, b: Dictionary) -> float:
	var kasiyer: int = biz.duty_count(b, "Kasa")
	var kas: = mini(kasa_sayisi(b), maxi(kasiyer, 0))
	if kasa_sayisi(b) == 0:
		return 6.0
	if kas == 0:
		return 10.0 if not (b.get("calisanlar", []) as Array).is_empty() else 0.0
	return 34.0 * kas * (0.7 + 0.12 * biz.avg_skill(b))


static func reyon_kap(biz: Node, b: Dictionary) -> int:
	var c: = 0.0
	for p in b.get("calisanlar", []):
		var g: String = str(p.get("gorev", "Reyon"))
		var sk: float = float(p["beceri"])
		if g == "Reyon":
			c += 45.0 * (0.6 + 0.15 * sk)
		elif g == "Depo":
			c += 20.0 * (0.6 + 0.15 * sk)
		elif g == "Kasa":
			c += 6.0
	return int(c)


static func raf_diz(b: Dictionary, kap: int, sadece: String = "") -> int:
	var tasinan: = 0
	var guard: = 0
	while kap > 0 and guard < 200:
		guard += 1
		var best: = ""
		var best_r: = 2.0
		for sku in b["urunler"]:
			if sadece != "" and sku != sadece:
				continue
			var u: Dictionary = b["urunler"][sku]
			var cap: = raf_kap(b, sku)
			if cap <= 0 or int(u["depo"]) <= 0 or int(u["raf"]) >= cap:
				continue
			var r: = float(u["raf"]) / cap
			if r < best_r:
				best_r = r
				best = sku
		if best == "":
			break
		var u2: Dictionary = b["urunler"][best]
		var n: = mini(mini(kap, int(u2["depo"])), maxi(1, raf_kap(b, best) - int(u2["raf"])))
		n = mini(n, 12)
		u2["depo"] = int(u2["depo"]) - n
		u2["raf"] = int(u2["raf"]) + n
		kap -= n
		tasinan += n
	return tasinan


static func siparis_ver(b: Dictionary, sku: String, adet: int, ekspres: bool) -> String:
	if adet <= 0:
		return "Adet gir."
	var tur: String = b["tur"]
	var d: Array = IsletmeVeri.urun(tur, sku)
	var sup: Dictionary = Business.SUPPLIERS[str(b.get("tedarikci", "normal"))]
	var birim: = IsletmeVeri.alis(tur, sku) * float(sup["carpan"]) * (1.15 if ekspres else 1.0)
	var bos: = depo_kap(b) - depo_dolu(b) - _yolda_top(b)
	if adet > bos:
		return "Depoda yer yok (boş: %d adet). Depoyu büyüt ya da rafları doldur." % maxi(0, bos)
	var tutar: = int(round(birim * adet))
	if not Game.spend(tutar, "Mal alımı: %s ×%d" % [d[0], adet]):
		return "Paran yetmiyor (%d ₺ gerekli)." % tutar
	var gun: = Game.day + 1
	var saat: = 7
	if ekspres:
		gun = Game.day
		saat = int(Game.day_time) + 2
		if saat >= 22:
			gun = Game.day + 1
			saat = 7
	(b["siparisler"] as Array).append({"sku": sku, "adet": adet, "gun": gun, "saat": saat, "birim": birim})
	b["bugun"]["mal"] = float(b["bugun"].get("mal", 0.0)) + tutar
	return "%d × %s sipariş edildi (%d ₺). Teslim: %s %02d:00." % [adet, d[0], tutar, "bugün" if gun == Game.day else "yarın", saat]

static func _yolda_top(b: Dictionary) -> int:
	var t: = 0
	for s in b.get("siparisler", []):
		t += int(s["adet"])
	return t

static func teslim_al(b: Dictionary, d: int, h: int) -> Array:
	var gelen: Array = []
	var kalan: Array = []
	for s in b.get("siparisler", []):
		if int(s["gun"]) < d or (int(s["gun"]) == d and int(s["saat"]) <= h):
			var u: Dictionary = b["urunler"].get(str(s["sku"]), {})
			if u.is_empty():
				continue

			var eski: = int(u["depo"]) + int(u["raf"])
			u["maliyet"] = (float(u["maliyet"]) * eski + float(s["birim"]) * int(s["adet"])) / maxf(1.0, eski + int(s["adet"]))
			u["depo"] = int(u["depo"]) + int(s["adet"])
			gelen.append(s)
		else:
			kalan.append(s)
	b["siparisler"] = kalan
	return gelen

static func oto_siparis(b: Dictionary) -> int:
	if not bool(b.get("oto_siparis", true)):
		return 0
	var harcanan: = 0
	for sku in b["urunler"]:
		var u: Dictionary = b["urunler"][sku]
		if not bool(u.get("oto", true)):
			continue
		var var_: = int(u["depo"]) + int(u["raf"]) + yolda(b, sku)
		if var_ < int(u["min"]):
			var adet: = int(u["hedef"]) - var_
			var bos: = depo_kap(b) - depo_dolu(b) - _yolda_top(b)
			adet = mini(adet, bos)
			if adet <= 0:
				continue
			var once: = Game.money
			var msg: = siparis_ver(b, sku, adet, false)
			if Game.money < once:
				harcanan += once - Game.money
			elif msg.begins_with("Paran"):
				break
	return harcanan



static func saat(biz: Node, id: String, b: Dictionary, h: int, canli: bool, d: int = -1) -> Array:
	hazirla(b)
	if d < 0:
		d = Game.day
	var gelen: = teslim_al(b, d, h)
	var bekleyen: Array = []
	var acik: = h >= 8 and h < 22 and int(b.get("acilis", 0)) <= d and not bool(b.get("kapali", false)) and not (b.get("calisanlar", []) as Array).is_empty()
	if not acik:
		return bekleyen
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(id) ^ (d * 7919 + h * 131)
	var beklenen: = saat_musteri(biz, id, b, h, d)
	var n: = int(beklenen) + (1 if rng.randf() < beklenen - int(beklenen) else 0)
	var kk: = kasa_kap(biz, b)
	var bg: Dictionary = b["bugun"]
	if n > kk:
		bg["kuyruk"] = int(bg["kuyruk"]) + (n - int(kk))
		n = int(kk)
	if canli:
		bekleyen.resize(n)
		bekleyen.fill(true)
	else:
		for _i in n:
			kaydet_satis(b, alisveris(b, rng), h)
		raf_diz(b, reyon_kap(biz, b))
	if not gelen.is_empty():
		var top: = 0
		for s in gelen:
			top += int(s["adet"])
		biz._log(b, "%02d:00 tedarik geldi: %d adet depoya girdi." % [h, top])
	if h == 21:
		var o: = oto_siparis(b)
		if o > 0:
			biz._log(b, "Otomatik sipariş verildi: %d ₺ (yarın 07:00 teslim)." % o)
	return bekleyen


static func gun_sonu(biz: Node, id: String, b: Dictionary, d: int) -> Dictionary:
	hazirla(b)
	var t: Dictionary = Business.TYPES[str(b["tur"])]
	var tur: String = b["tur"]
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(id) ^ (d * 2654435761)
	var bg: Dictionary = b["bugun"]
	var lv: = clampi(int(b.get("seviye", 1)), 1, 3)
	var ciro: = float(bg["ciro"]) + float(b.get("ek_ciro", 0))
	var smm: = float(bg["smm"])
	var maas: = float(biz.wages(b))
	var elek: = float(elektrik(b))
	var gider: = float(t["gider"]) * 0.45 * (1.0 + 0.3 * (lv - 1)) + elek
	var kredi_t: = 0.0
	var kr: Variant = b.get("kredi", null)
	if typeof(kr) == TYPE_DICTIONARY and int(kr.get("kalan_gun", 0)) > 0:
		kredi_t = float(kr["taksit"])
		kr["kalan_gun"] = int(kr["kalan_gun"]) - 1
		kr["kalan"] = maxf(0.0, float(kr["kalan"]) - kredi_t)
		if int(kr["kalan_gun"]) <= 0:
			b.erase("kredi")
			biz._log(b, "Kredi borcu bitti.")
	var sig: = float(IsletmeVeri.SIGORTA_GUN) if bool(b.get("sigorta", false)) else 0.0

	var kira: = 0.0
	if bool(b.get("kiralik", false)) and d - int(b.get("kira_gun", d)) >= Business.KIRA_GUN:
		kira = float(Business.KIRA_AYLIK)
		b["kira_gun"] = int(b.get("kira_gun", d)) + Business.KIRA_GUN
		biz._log(b, "Aylık kira ödendi: %d ₺ (sonraki: gün %d)." % [int(kira), int(b["kira_gun"]) + Business.KIRA_GUN + 1])

	var fire_tl: = 0.0
	var fire_oran: = maxf(0.015, 0.05 - 0.01 * biz.duty_count(b, "Reyon"))
	for sku in b["urunler"]:
		var dd: Array = IsletmeVeri.urun(tur, sku)
		if bool(dd[7]):
			var u: Dictionary = b["urunler"][sku]
			var f: = int(round((int(u["raf"]) + int(u["depo"])) * fire_oran))
			if f > 0:
				var fr: = mini(f, int(u["raf"]))
				u["raf"] = int(u["raf"]) - fr
				u["depo"] = maxi(0, int(u["depo"]) - (f - fr))
				fire_tl += f * float(u["maliyet"])

	var olay: = ""
	var olay_tl: = 0.0
	var roll: = rng.randf()
	var sat: = float(b.get("memnun", 55.0))
	var musteri: = int(bg["musteri"])
	var hirsiz_risk: = 0.03 + 0.0004 * musteri - (0.03 if guvenlik(b) else 0.0) - (0.02 if bool(b.get("kamera", false)) else 0.0)
	for c in b.get("calisanlar", []):
		if str(c.get("ozellik", "")) == "dikkatli":
			hirsiz_risk -= 0.01
	if musteri > 0 and roll < hirsiz_risk:
		var keys: Array = b["urunler"].keys()
		var sku: String = keys[rng.randi() % keys.size()]
		var u: Dictionary = b["urunler"][sku]
		var n: = mini(int(u["raf"]), rng.randi_range(1, 4))
		u["raf"] = int(u["raf"]) - n
		var zarar: = n * float(u["fiyat"])
		if sig > 0.0:
			olay = "Raftan %d × %s çalındı; sigorta karşıladı." % [n, IsletmeVeri.urun(tur, sku)[0]]
		else:
			olay_tl = - zarar
			olay = "Hırsızlık: raftan %d × %s çalındı (%d ₺). Alarm kapısı ya da kamera kur." % [n, IsletmeVeri.urun(tur, sku)[0], int(zarar)]
	elif musteri > 0 and roll < 0.09 and fiyat_endeksi(b) > 1.25:
		olay_tl = -400.0
		olay = "Zabıta denetimi: fahiş fiyat tutanağı (400 ₺)."
	elif musteri > 0 and roll < 0.14:
		sat = minf(100.0, sat + 6.0)
		olay = "Bir müşteri sosyal medyada övdü; memnuniyet arttı."
	elif musteri > 0 and roll < 0.19 and str(b.get("tedarikci", "normal")) == "ucuz":
		sat = maxf(0.0, sat - 6.0)
		olay = "Ucuz toptancının partisinde kusurlu ürünler çıktı; iadeler oldu."
	elif musteri > 0 and roll < 0.22 and lv >= 2:
		olay_tl = float(rng.randi_range(400, 900))
		olay = "Toplu sipariş: bir firma %d ₺'lik alışveriş yaptı." % int(olay_tl)

	var vergi: = 0.0
	var net_on: = ciro - smm - maas - gider - kredi_t - sig - fire_tl + olay_tl - kira
	b["hafta_kar"] = float(b.get("hafta_kar", 0.0)) + net_on
	if d % 7 == 6:
		vergi = maxf(0.0, float(b["hafta_kar"]) * IsletmeVeri.VERGI_ORAN)
		b["hafta_kar"] = 0.0
		if vergi > 0.0:
			olay += (" " if olay != "" else "") + "Haftalık vergi ödendi: %d ₺." % int(vergi)
	var net: = int(round(net_on - vergi))

	var nakit: = int(round(ciro - maas - gider - kredi_t - sig + olay_tl - vergi - kira))
	var paid: = true
	if nakit >= 0:
		Game.add_money(nakit, "İşletme: " + str(b["ad"]))
	else:
		if Game.money >= - nakit:
			Game.spend( - nakit, "İşletme gideri: " + str(b["ad"]))
		else:
			paid = false
			Game.spend(Game.money, "İşletme gideri: " + str(b["ad"]))
			olay += (" " if olay != "" else "") + "Kasada para yetmedi; maaşlar gecikti!"

	var talep: = maxi(1, int(bg["talep"]))
	var bulunur: = 1.0 - float(bg["kayip"]) / talep
	var kuyruk_oran: = float(bg["kuyruk"]) / maxf(1.0, musteri + int(bg["kuyruk"]))
	var trait_sat: = 0.0
	for c in b.get("calisanlar", []):
		trait_sat += float(Business.TRAITS.get(str(c.get("ozellik", "")), {}).get("memnun", 0.0))
	var fe: = fiyat_endeksi(b)
	var sup: Dictionary = Business.SUPPLIERS[str(b.get("tedarikci", "normal"))]
	var bil: = {"stok": 30.0 * bulunur, "fiyat": clampf(22.0 - (fe - 1.0) * 60.0, 0.0, 30.0), "kuyruk": 15.0 * (1.0 - kuyruk_oran), 
		"hizmet": clampf(6.0 + 3.0 * biz.duty_count(b, "Müşteri hizmetleri") + trait_sat + 1.5 * biz.avg_skill(b), 0.0, 15.0), 
		"ortam": clampf(3.0 + cazibe(b) * 0.9, 0.0, 12.0), "tedarik": clampf(6.0 + float(sup["memnun"]) * 0.85 + (2.0 if bool(b.get("sadakat", false)) else 0.0), 0.0, 12.0)}
	var target: = 0.0
	for k in bil:
		target += float(bil[k])
	target += float(b.get("vardiya_puan", 0)) * 2.0
	if musteri == 0:
		target = sat - 8.0
	sat = clampf(lerpf(sat, target, 0.3), 0.0, 100.0)
	b["memnun"] = snappedf(sat, 0.1)
	b["memnun_bil"] = bil

	var has_usta: = false
	for c in b.get("calisanlar", []):
		if str(c["rol"]) == "usta":
			has_usta = true
	var quit: Array = []
	for c in b.get("calisanlar", []):
		var gain: = 0.05 + (0.08 if has_usta and str(c["rol"]) != "usta" else 0.0) + 0.04 * float(b.get("vardiya_n_dun", 0)) + float(Business.TRAITS.get(str(c.get("ozellik", "")), {}).get("ogrenme", 0.0))
		c["beceri"] = minf(5.0, snappedf(float(c["beceri"]) + gain, 0.01))
		c["moral"] = clampf(float(c["moral"]) + (1.5 if paid else -25.0) + (2.0 if sat > 70.0 else (-2.0 if sat < 35.0 else 0.0)) - (3.0 if kuyruk_oran > 0.25 else 0.0), 0.0, 100.0)
		if float(c["moral"]) < 15.0:
			quit.append(c)
	for c in quit:
		(b["calisanlar"] as Array).erase(c)
		olay += (" " if olay != "" else "") + "%s istifa etti (moral çok düşüktü)." % c["ad"]

	var rk: = _rakip_hamle(b, d, rng)
	if rk != "":
		olay += (" " if olay != "" else "") + rk
	var pz: = pazar(b, d)
	var rec: = {"gun": d, "ciro": int(round(ciro)), "mal": int(round(smm)), "gider": int(round(gider)), "maas": int(maas), "net": net, "olay": olay, 
		"memnun": int(sat), "musteri": musteri, "satilan": int(bg["satilan"]), "kayip": int(bg["kayip"]), "kuyruk": int(bg["kuyruk"]), 
		"elek": int(elek), "kira": int(kira), "kredi": int(kredi_t), "sigorta": int(sig), "fire": int(round(fire_tl)), "vergi": int(round(vergi)), "pay": snappedf(float(pz["pay"]), 0.001), 
		"saat": bg["saat"], "alim": int(round(float(bg.get("mal", 0.0)))), "talep": biz.demand(b, d)}
	var hist: Array = b.get("gecmis", [])
	hist.append(rec)
	while hist.size() > 30:
		hist.pop_front()
	b["gecmis"] = hist

	var su: = {}
	for sku in b["urunler"]:
		su[sku] = int(b["urunler"][sku].get("satis", 0))
		b["urunler"][sku]["satis"] = 0
	b["urun_dun"] = su
	if olay != "":
		biz._log(b, olay)
	b["ek_ciro"] = 0
	b["vardiya_puan"] = 0
	b["vardiya_n_dun"] = 0
	b["bugun"] = _bugun_bos()
	return rec

static func _rakip_hamle(b: Dictionary, d: int, rng: RandomNumberGenerator) -> String:
	var rk: Array = b.get("rakipler", [])
	if rk.is_empty():
		return ""
	var msg: = ""
	var r: Dictionary = rk[rng.randi() % rk.size()]
	var roll: = rng.randf()
	var pay: = float(pazar(b, d)["pay"])
	if not bool(r.get("acik", true)):
		if roll < 0.06:
			r["acik"] = true
			r["kalite"] = snappedf(rng.randf_range(45.0, 70.0), 0.1)
			msg = "Rakip %s yeniden açıldı." % r["ad"]
		return msg
	if roll < 0.08:
		r["kampanya_bitis"] = d + 3
		msg = "Rakip %s 3 günlük indirim kampanyası başlattı!" % r["ad"]
	elif roll < 0.14:
		r["fiyat"] = snappedf(clampf(float(r["fiyat"]) - rng.randf_range(0.03, 0.07), 0.78, 1.3), 0.01)
		msg = "Rakip %s fiyatlarını düşürdü." % r["ad"]
	elif roll < 0.19:
		r["fiyat"] = snappedf(clampf(float(r["fiyat"]) + rng.randf_range(0.03, 0.07), 0.78, 1.3), 0.01)
		msg = "Rakip %s zam yaptı; müşterileri sana kayabilir." % r["ad"]
	elif roll < 0.23:
		r["kalite"] = snappedf(clampf(float(r["kalite"]) + rng.randf_range(3.0, 8.0), 30.0, 92.0), 0.1)
		msg = "Rakip %s dükkânını yeniledi." % r["ad"]
	elif roll < 0.27 and pay > 0.55:
		r["acik"] = false
		msg = "Rakip %s müşteri kaybedip kepenk kapattı!" % r["ad"]
	return msg


static func kredi_al(b: Dictionary, i: int) -> String:
	if typeof(b.get("kredi", null)) == TYPE_DICTIONARY:
		return "Önce mevcut krediyi bitir."
	var k: Array = IsletmeVeri.KREDI[i]
	var tutar: int = k[0]
	var toplam: = int(round(tutar * (1.0 + float(k[1]))))
	b["kredi"] = {"tutar": tutar, "kalan": toplam, "taksit": int(ceil(float(toplam) / int(k[2]))), "kalan_gun": int(k[2]), "baslangic": Game.day}
	Game.add_money(tutar, "İşletme kredisi: " + str(b["ad"]))
	return "%d ₺ kredi hesabına geçti. %d gün boyunca günlük %d ₺ taksit." % [tutar, int(k[2]), int(b["kredi"]["taksit"])]

static func kredi_kapat(b: Dictionary) -> String:
	var kr: Variant = b.get("kredi", null)
	if typeof(kr) != TYPE_DICTIONARY:
		return "Kredi borcun yok."
	var kalan: = int(round(float(kr["kalan"]) * 0.95))
	if not Game.spend(kalan, "Kredi erken kapama: " + str(b["ad"])):
		return "Erken kapama için %d ₺ lazım." % kalan
	b.erase("kredi")
	return "Kredi erken kapandı (%5 indirimle %d ₺)." % kalan
