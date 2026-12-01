class_name Sahilkent
extends Node
## v0.86.0: SAHİLKENT (Kıyı Eyaleti) girişindeki emniyet kontrol noktasının insanları ve aracı.
## Dünya parçaları (kapı, kulübe, bariyer, koni, kasis) YeniBolge._checkpoint'te kurulur; burada:
##   * iki trafik polisi (reflektif yelekli, düdüklü) şeritlerin başında
##   * kulübede nöbetçi polis memuru
##   * kulübenin yanında park etmiş ekip aracı
var main: Node
var people: Dictionary = {}

const LINES_TRAFIK: = ["Yavaş, yavaş! Kontrol noktası.", "Ehliyet ruhsat hazır olsun.", "Sahilkent'e hoş geldiniz, iyi yolculuklar.", "Şeridini koru kardeşim."]
const LINES_NOBET: = ["Kıyı Eyaleti emniyeti, buyurun.", "Bu akşam kapıda konser var, kalabalık olur.", "Kemerinizi takın."]

func setup(m: Node) -> void:
	main = m
	var P: Dictionary = main.world.points.get("sahilkent_kontrol", {})
	if P.is_empty():
		return
	var tl: Dictionary = PoliceSystem.LOOKS["trafik"].duplicate()
	var dl: Dictionary = PoliceSystem.LOOKS["devriye"].duplicate()
	var i: = 0
	for t in P["trafik"]:
		var lk: = tl.duplicate()
		lk["skin"] = People.SKINS[(i * 3 + 1) % People.SKINS.size()]
		lk["stubble"] = i == 0
		_person("sk_trafik_%d" % i, "Trafik Polisi", lk, t[0], t[1], "whistle" if i == 0 else "guard", LINES_TRAFIK)
		i += 1
	dl["skin"] = People.SKINS[2 % People.SKINS.size()]
	var n: Array = P["nobetci"]
	_person("sk_nobetci", "Nöbetçi Polis", dl, n[0], n[1], "", LINES_NOBET)
	var a: Array = P["arac"]
	var c: Car = main.spawn_car(a[0], float(a[1]), "police", Color(0.12, 0.2, 0.5), "Kontrol Noktası Aracı")
	c.mode = Car.Mode.PARKED

func _person(id: String, nm: String, look: Dictionary, pos: Vector3, yaw: float, pose: String, lines: Array) -> void:
	var ip: = IndoorPerson.new()
	ip.setup(id, nm, look, {"main": {"pos": pos, "yaw": yaw, "pose": pose}}, [[0.0, "main"]])
	ip.player = main.player
	ip.mumbles = lines
	ip.set_meta("owner", self)
	main.add_child(ip)
	ip.interact = Interactable.create(ip, Vector3(0, 1.0, 0), 2.2, "%s ile konuş" % nm, "indoor", ip)
	ip.update_schedule(0.0, true)
	people[id] = ip

## main → "indoor" etkileşimi
func talk(pid: String) -> void:
	var ip: IndoorPerson = people.get(pid)
	if ip:
		ip.face_player(4.0)
	var nm: String = ip.display_name if ip else "Polis"
	var txt: String
	if Game.wanted > 0:
		txt = "Dur bakalım! Senin hakkında arama var. Ellerini görebileceğim yerde tut."
	elif pid == "sk_nobetci":
		txt = "Burası Sahilkent'in girişi, Kıyı Eyaleti emniyetinin kontrol noktası. Bölge yeni imara açıldı; arsaları ve sahili gezebilirsin. Kapıdan geçerken hız sınırı 30."
	else:
		txt = ["Kontrol noktasındayız, yavaş geç. İyi yolculuklar.", "Sahilkent'e hoş geldin. Denize yaklaşırken dikkat, rıhtım derin.", "Kapının ışıklarını akşam görmelisin, çok güzel oluyor."].pick_random()
	main.hud.show_dialog(nm, txt, [["Kolay gelsin memur bey", Callable()]])
