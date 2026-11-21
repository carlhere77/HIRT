class_name StaminaSystem
extends RefCounted
## v0.64.0: fiziksel durum — dayanıklılık (Game.stamina), adrenalin, yorgunluk, denge, sersemleme ve bölgesel yaralanma.
## Hem oyuncu hem NPC için aynı sınıf kullanılır. Oyun dengesi için tasarlanmıştır, tıbbi simülasyon değildir.

const ZONES: = ["bas", "govde", "sag_kol", "sol_kol", "sag_bacak", "sol_bacak"]
const ZONE_NAME: = {"bas": "Baş", "govde": "Gövde", "sag_kol": "Sağ kol", "sol_kol": "Sol kol", "sag_bacak": "Sağ bacak", "sol_bacak": "Sol bacak"}

var inj: Dictionary = {}          # bölge → 0..1 yaralanma şiddeti
var adrenaline: = 0.0             # 0..100
var adr_active: = 0.0             # etkin kalan süre
var adr_cd: = 0.0
var fatigue: = 0.0                # 0..1
var balance: = 100.0              # 0..100; bitince yere düşer
var dizzy: = 0.0                  # 0..1.2 sersemlik
var bleed: = 0.0                  # kanama şiddeti (saniyede can)
var _breath_t: = 0.0
var _wasted: = 0.0                # kavgada geçen süre
signal knocked_down
signal adrenaline_started
signal adrenaline_ended

func injure(zone: String, dmg: float, force: float = 1.0) -> void:
	if not ZONES.has(zone):
		return
	var add: = clampf(dmg / 55.0, 0.0, 0.5) * force
	if zone == "bas":
		dizzy = minf(1.2, dizzy + clampf(dmg / 45.0, 0.0, 0.7))
		add *= 0.6
	inj[zone] = clampf(float(inj.get(zone, 0.0)) + add, 0.0, 1.0)

func severity(zone: String) -> float:
	return float(inj.get(zone, 0.0))

func leg() -> float:
	return maxf(severity("sag_bacak"), severity("sol_bacak"))

func arm() -> float:
	return maxf(severity("sag_kol"), severity("sol_kol"))

func limping() -> bool:
	return leg() > 0.28

func is_dizzy() -> bool:
	return dizzy > 0.45

func adrenaline_on() -> bool:
	return adr_active > 0.0

## Hareket hızı çarpanı: topallama, yorgunluk, adrenalin
func speed_mult() -> float:
	var m: = (1.0 - 0.42 * leg()) * (1.0 - 0.22 * fatigue)
	if adr_active > 0.0:
		m *= 1.1
	if dizzy > 0.7:
		m *= 0.85
	return clampf(m, 0.35, 1.2)

## Vuruş hasarı çarpanı
func damage_mult() -> float:
	var m: = (1.0 - 0.3 * fatigue) * (1.0 - 0.35 * arm())
	if adr_active > 0.0:
		m *= 1.18
	return clampf(m, 0.4, 1.3)

## Vuruş/atış hız çarpanı (süreleri bölünür)
func tempo() -> float:
	var m: = (1.0 - 0.2 * fatigue) * (1.0 - 0.15 * arm())
	if adr_active > 0.0:
		m *= 1.1
	return clampf(m, 0.6, 1.2)

## Nişan dağılımı çarpanı (1 = normal, büyük = kötü)
func aim_spread_mult() -> float:
	var m: = 1.0 + 1.3 * arm() + 0.6 * dizzy + 0.35 * fatigue
	if adr_active > 0.0:
		m *= 0.9
	return m

## Gelen hasar çarpanı — adrenalin en fazla %10 azaltır (ölümsüzlük yok)
func damage_taken_mult() -> float:
	return 0.9 if adr_active > 0.0 else 1.0

func add_adrenaline(x: float) -> void:
	if adr_active > 0.0 or adr_cd > 0.0:
		return
	adrenaline = minf(100.0, adrenaline + x)
	if adrenaline >= 100.0:
		adr_active = 6.0
		adr_cd = 26.0
		adrenaline = 100.0
		adrenaline_started.emit()

## Dengeyi düşür; tükenirse true (yere düşer)
func hit_balance(amount: float) -> bool:
	balance -= amount * (1.0 + 0.5 * dizzy + 0.4 * leg())
	if balance <= 0.0:
		balance = 60.0
		knocked_down.emit()
		return true
	return false

func tick(delta: float, fighting: bool, stamina: float) -> void:
	if fighting:
		_wasted += delta
	else:
		_wasted = maxf(0.0, _wasted - delta * 2.0)
	# yorgunluk: dayanıklılık düşükken kavga ettikçe birikir, dinlenince geçer
	if fighting and (stamina < 35.0 or _wasted > 25.0):
		fatigue = minf(1.0, fatigue + delta * (0.07 if stamina < 20.0 else 0.03))
	else:
		fatigue = maxf(0.0, fatigue - delta * (0.03 if fighting else 0.06))
	balance = minf(100.0, balance + delta * 16.0)
	dizzy = maxf(0.0, dizzy - delta * 0.28)
	if adr_active > 0.0:
		adr_active -= delta
		adrenaline = maxf(0.0, adr_active / 6.0 * 100.0)
		if adr_active <= 0.0:
			adr_active = 0.0
			adrenaline = 0.0
			fatigue = minf(1.0, fatigue + 0.18)    # adrenalin düşüşü
			adrenaline_ended.emit()
	else:
		adr_cd = maxf(0.0, adr_cd - delta)
		adrenaline = maxf(0.0, adrenaline - delta * (2.0 if fighting else 6.0))
	var heal: = delta * (0.003 if fighting else 0.012)
	for z in inj.keys():
		inj[z] = maxf(0.0, float(inj[z]) - heal)
		if inj[z] <= 0.0:
			inj.erase(z)

## Nefes alma sesi gerekiyor mu (yorgun ya da dayanıklılığı bitmiş)
func wants_breath(delta: float, stamina: float) -> bool:
	if fatigue < 0.3 and stamina > 22.0:
		_breath_t = 0.0
		return false
	_breath_t -= delta
	if _breath_t <= 0.0:
		_breath_t = lerpf(2.6, 1.0, clampf(fatigue + (1.0 - stamina / 100.0) * 0.5, 0.0, 1.0))
		return true
	return false

func reset() -> void:
	inj.clear()
	adrenaline = 0.0
	adr_active = 0.0
	adr_cd = 0.0
	fatigue = 0.0
	balance = 100.0
	dizzy = 0.0
	bleed = 0.0

## Bölge seçimi: bir saldırının hedef aldığı bölge etrafında hafif dağılım
static func roll_zone(intended: String) -> String:
	var r: = randf()
	match intended:
		"bas":
			return "bas" if r < 0.8 else ("govde" if r < 0.92 else ("sag_kol" if r < 0.96 else "sol_kol"))
		"govde":
			return "govde" if r < 0.78 else ("sag_kol" if r < 0.86 else ("sol_kol" if r < 0.94 else "bas"))
		"bacak":
			return "sag_bacak" if r < 0.5 else "sol_bacak"
		"kol":
			return "sag_kol" if r < 0.5 else "sol_kol"
	return intended if intended != "" else "govde"

## NPC saldırısının oyuncuda isabet ettiği bölge (ağırlıklı)
static func roll_incoming_zone() -> String:
	var r: = randf()
	if r < 0.2:
		return "bas"
	if r < 0.65:
		return "govde"
	if r < 0.75:
		return "sag_kol"
	if r < 0.85:
		return "sol_kol"
	if r < 0.925:
		return "sag_bacak"
	return "sol_bacak"
