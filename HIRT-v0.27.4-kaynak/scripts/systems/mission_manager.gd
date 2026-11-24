class_name MissionManager
extends Node












var main: Node
var active: = ""
var target: Variant = null
var marker: MeshInstance3D
var lookout: GangMember = null

const TITLES: = ["Sabah Telefonu", "Bıçak", "Ekip", "Gözcü", "Çarşı Savaşı", "Kasap Haydar", "Hastane Ziyareti", "Mahalleyi Al", 
	"Tilki Remzi", "Ulak", "Sızma", "Dedenin Emaneti", "Kapıyı Düşür", "Yöneticiler", "Çakal Necmi", "Mahallenin Hâkimi", 
	"Bulvar'dan Haber", "Pazar Kavgası", "Güneye İniş", "Kuyumcu Baskını", "Bıçkın Yaşar", "Hastanede Pazarlık", 
	"Çarşıbaşı", "Site Kapısı", "Kartal Rıfat", "Semtin Hâkimi"]
const ACT1_END: = 15
const FINAL_STAGE: = 25
const STORY_V: = 9
var _ledger_t: = -1.0

func _ready() -> void :
	marker = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 1.2
	cm.bottom_radius = 1.2
	cm.height = 40
	cm.radial_segments = 16
	cm.cap_top = false
	cm.cap_bottom = false
	marker.mesh = cm
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(1, 0.3, 0.1, 0.2)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	marker.material_override = m
	marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marker.visible = false
	main.add_child(marker)

## v0.23: 3. ve 4. perde (görev 25–50)
var _act: RefCounted = null
func ax() -> RefCounted:
	if _act == null:
		_act = load("res://scripts/systems/story_act3.gd").new(self)
	return _act

## v0.28.1: ilk görevde 1 maymuncuk (eski kayıtlarda bir kez telafi edilir)
func _give_first_lockpick() -> void:
	if Game.flags.get("ilk_maymuncuk", false):
		return
	Game.flags["ilk_maymuncuk"] = true
	Game.add_item("maymuncuk", 1, true)
	main.hud.show_notify("Cemil dedenin çekmecesinden çıkan 1 maymuncuğu verdi. Kilitli bir arabayı açar, kullanınca kırılır.")

## v0.47.0: oyunun başında Cemil kendi arabasını emanet eder
func _give_cemil_car() -> void:
	if Game.flags.get("cemil_emanet", false) or Game.owns_car:
		return
	Game.flags["cemil_emanet"] = true
	Game.owns_car = true
	Game.car_model = "tofik"
	Game.car_color = Color(0.07, 0.07, 0.08)
	main._spawn_own_car()
	main.hud.show_dialog("Kara Cemil", "Bir de şu anahtarı al. Bu benim arabam, kırk yıllık Şahan'ım; ocağın yanında park hâlinde duruyor. Sana emanet, bir yere sürterse kulağını çekerim. Bıçağı alınca doğru buraya.", [["Eyvallah abi, gözüm gibi bakarım.", Callable()]])
	main.hud.show_notify("Cemil'in emanet arabası: siyah Tofik Şahan. Ocağın yanında park hâlinde.")

func stage() -> int:
	return int(Game.flags.get("m_stage", 0))

## v0.28.1: çatışmalı görevlerde hedef çete; bu çetenin üyeleri oyuncuyu GÖRÜNCE saldırır
const COMBAT_GANG: = {3: "cakal", 4: "cakal", 5: "cakal", 7: "cakal", 8: "cakal", 10: "cakal", 12: "cakal", 13: "cakal", 14: "cakal",
	17: "kartal", 19: "kartal", 20: "kartal", 22: "kartal", 23: "kartal", 24: "kartal"}
func hostile_gang() -> String:
	var s: = stage()
	if COMBAT_GANG.has(s):
		return COMBAT_GANG[s]
	if s > FINAL_STAGE and target is Vector3:
		var z: = Game.zone_at(target)
		var own: String = str(Game.zones.get(z, ""))
		if own != "" and own != "biz":
			return own
	return ""


const STAGE_SMS: = {
	1: ["Kara Cemil", "Eline bir bıçak al önce. Rüstem ara sokakta, 150'ye verir."], 
	2: ["Kara Cemil", "Tek başına iş olmaz. Sanayi Köşesi'ndeki çocukları topla, ıslık çal gelirler."], 
	3: ["Kara Cemil", "Parkta Çakalların gözcüsü var. Sessiz ol, arkadan yaklaş."], 
	4: ["Kara Cemil", "Çarşı'ya git. Çakallar fırının önünde. Kırmızı işarete vardığında başlar."], 
	5: ["Kara Cemil", "Kasap Haydar parkta adam topluyor. Satırına dikkat et."], 
	6: ["Kara Cemil", "Haydar hastanede. Git başucuna otur, Remzi'nin yerini öğren."], 
	7: ["Kara Cemil", "Bölgeleri tek tek al. En az beş bölge bizim olmalı."], 
	8: ["Kara Cemil", "Tilki Remzi galeride. Yalnız kaldı, şimdi tam zamanı."], 
	9: ["Kara Cemil", "Yokuşbaşı'na girmek için geçiş kartı lazım. Ulağı yakala."], 
	10: ["Kara Cemil", "Necmi'nin defteri depoda. Al ve çık, alarm çalmadan."], 
	11: ["Kara Cemil", "Ofisine geç, bekle. Dedenin dostu Hüsamettin Amca sana bir emanet getiriyor."], 
	12: ["Kara Cemil", "Yokuşbaşı kapısını düşüreceğiz. Nöbetçileri indir."], 
	13: ["Kara Cemil", "Necmi'nin yöneticilerini birer birer temizle."], 
	14: ["Kara Cemil", "Necmi kıraathanenin arka odasında. Bitir bu işi."], 
	16: ["Kara Cemil", "Bulvar'ın güneyinden haber var. Gel konuşalım."], 
	17: ["Hatice Teyze", "Evladım Pazaryeri'nde Kartallar tezgâhları dağıtıyor, yetiş!"], 
	18: ["Kara Cemil", "Güneye iniyoruz. Ekibini topla."], 
	19: ["Kara Cemil", "Kuyumcuyu gece Kartallar basacakmış. Orada ol."], 
	20: ["Kara Cemil", "Bıçkın Yaşar kahvehanenin önünde. Onu indir."], 
	21: ["Kara Cemil", "Yaşar hastanede. Konuştur onu."], 
	22: ["Kara Cemil", "Çarşıbaşı'nı al. Dükkânlar bizden yana olsun."], 
	23: ["Kara Cemil", "Site'ye B kapısından gir. Bekçi Nuri kapıyı açık bırakacak."], 
	24: ["Kara Cemil", "Kartal Rıfat yönetim binasında. Pompalısına dikkat."], 
}

func set_stage(s: int) -> void :
	var prev: = stage()
	Game.flags["m_stage"] = s
	if s < TITLES.size():
		main.hud.show_notify("Görev: " + TITLES[s])
		# v0.47.0: tamamlanan görev ve yenisi ekranın ortasında
		if s > prev and prev > 0 and prev < TITLES.size():
			main.hud.show_banner("GÖREV TAMAMLANDI", tr(TITLES[prev]) + "  →  " + tr(TITLES[s]))
			Sfx.play("cash", -4.0, 1.25)
		elif s > prev:
			main.hud.show_banner("YENİ GÖREV", tr(TITLES[s]), Color(0.7, 0.9, 1.0))
	if main.get("phone") != null and STAGE_SMS.has(s):
		main.phone.send(STAGE_SMS[s][0], STAGE_SMS[s][1])
	refresh_hint()
	main.call_deferred("autosave")

func flag(k: String) -> bool:
	return Game.flags.get(k, false)

## v0.44.6: hedef bir kişinin o anki konumundan alındıysa (yönetici, gözcü, sağ kol...) harita o kişiyi takip eder.
## Eskiden konum bir kez alınıp donuyordu; kişi yürüyünce harita ve işaret başka yeri gösteriyordu.
var _follow: Node3D = null
var _dyn_stage: = -1
var _dyn_t: = 0.0

func _set_target(p: Variant, text: String) -> void :
	target = p
	_follow = null
	if p is Vector3 and main.get("npcs") != null:
		for n in main.npcs:
			if is_instance_valid(n) and not n.is_crew and (n as Node3D).global_position.distance_to(p) < 0.35:
				_follow = n
				break
	main.hud.set_objective(text)
	main.hud.minimap.target = p
	if p != null:
		marker.visible = true
		marker.global_position = p + Vector3(0, 20, 0)
	else:
		marker.visible = false

func _npc_pos(id: String) -> Variant:
	var n: NPC = main.npc_by_id(id)
	return n.global_position if n != null else null


## v0.27.9: bölge zaten bizimse (eski kayıt / görevden önce alınmış) "bölgeyi al" görevini atla
func _sync_zone_stages() -> bool:
	var st: = stage()
	var zs: Dictionary = Game.zones
	if st == 18 and zs.get("Pazaryeri", "") == "biz" and zs.get("Kavaklık", "") == "biz":
		on_zone_captured("Kavaklık")
		return true
	if st == 22 and zs.get("Çarşıbaşı", "") == "biz":
		on_zone_captured("Çarşıbaşı")
		return true
	if st == 23 and zs.get("Yeşilevler", "") == "biz":
		on_zone_captured("Yeşilevler")
		return true
	return false

func migrate() -> void :
	if int(Game.flags.get("story_v", 0)) >= STORY_V:
		return
	if int(Game.flags.get("story_v", 0)) >= 8:
		Game.flags["story_v"] = STORY_V
		return
	var s: = stage()
	var map: = {5: 7, 6: 9, 7: 10, 8: 12, 9: 14, 10: 15}
	if Game.flags.get("hakim", false):
		s = 10
	if map.has(s):
		Game.flags["m_stage"] = map[s]
		Game.flags["m5_done"] = true
		Game.flags["m6_done"] = true
		Game.flags["m8_done"] = true
		if Game.flags.get("m7_done", false):
			Game.flags["m10_done"] = true
		if int(map[s]) >= 12:
			Game.flags["silah_acik"] = true
			Game.flags["m11_done"] = true
	Game.flags["story_v"] = STORY_V

func _boss_pos(id: String) -> Variant:
	_dyn_stage = stage()   # v0.44.6: bu aşamanın hedefi bir kişi; kişi doğunca/yürüyünce harita güncellensin
	for g in main.territory.members:
		if is_instance_valid(g) and g.boss_id == id and not g.is_neutralized():
			return g.global_position
	return null


func refresh_hint() -> void :
	if DemoGate.enabled() and main.get("demo_story") != null and main.demo_story.step() > 0:
		main.demo_story._hint()
		return
	migrate()
	if stage() >= 1 and not Game.flags.get("ilk_maymuncuk", false):
		_give_first_lockpick()
	if _sync_zone_stages():
		return
	if Game.flags.get("hakim", false) and stage() < ACT1_END:
		Game.flags["m_stage"] = ACT1_END
	if ax().hint():
		return
	var s: = stage()
	var P: Dictionary = main.world.points
	match s:
		0:
			_set_target(P["cemil"], "Hırt Çay Ocağı'na git, Kara Cemil seni dedenin masasında bekliyor.")
		1:
			if Game.has_item("bicak"):
				_set_target(P["cemil"], "Bıçak tamam. Cemil'e dön.")
			else:
				_set_target(P["rustem"], "Hırt Rüstem'den bıçak satın al (150 ₺).")
		2:
			if flag("m2_done"):
				_set_target(P["cemil"], "Ekip toplandı. Cemil'e dön.")
			else:
				_set_target(P["sanayi_kose"], "Ekip kur: Sanayi Köşesi'ndeki gençlerin yanına git, konuşup ekibe al ya da ıslık çal [%s] — %d/2 kişi" % [Settings.key_name("whistle"), main.crew_size()])
		3:
			if flag("m3_done"):
				_set_target(P["cemil"], "Gözcü halledildi. Cemil'e dön.")
			else:
				_dyn_stage = 3
				var lp: Vector3 = lookout.global_position if lookout != null and is_instance_valid(lookout) else P["park"]
				_set_target(lp, "Parktaki Çakal gözcüsünü sessizce indir. [%s] eğil, arkasından yaklaş, bıçakla." % Settings.key_name("crouch"))
		4:
			if flag("carsi_intro"):
				_set_target(Vector3(35, 0, 9), "Çarşı'yı ele geçir: Çakalları ve gelen takviyeleri temizle!")
			else:
				_set_target(Vector3(35, 0, 9), "Çarşı'yı ele geçir: Çakallar çarşının ortasında, fırının önünde toplanmış. Kırmızı işarete git.")
		5:
			if flag("m5_done"):
				_set_target(P["cemil"], "Kasap Haydar hastanelik oldu. Cemil'e dön.")
			else:
				var hp: Variant = _boss_pos("haydar")
				_set_target(hp if hp != null else P["park"], "Yönetici Kasap Haydar parkta adam topluyor. Haydar'ı indir!")
		6:
			if flag("m6_done"):
				_set_target(P["cemil"], "Remzi'nin yerini öğrendin. Cemil'e dön.")
			else:
				_set_target(P["hosp_door_out"], "Hastaneye git (Sanayi'nin batısı). Haydar'ın başucuna otur, Tilki Remzi'nin yerini öğren.")
		7:
			var need: = 5
			if Game.owned_count() >= need:
				_set_target(P["cemil"], "Mahallenin çoğu bizim. Cemil'e dön.")
			elif Game.zones.get("Park", "cakal") == "cakal":
				# v0.59.1: Haydar görevinde dokunulmayan park Çakalları burada indirilir
				_set_target(P["park"], "Parkı al: Haydar'ın parkta kalan adamlarını indir; park düşünce Doğu Yakası da bizim olur — %d/%d bölge (sonra Güney Sokakları, Kuzey Yokuşu)" % [Game.owned_count(), need])
			else:
				_set_target(null, "Mahalleyi al: bölge ele geçir — %d/%d (Park, Doğu Yakası, Güney Sokakları, Kuzey Yokuşu)" % [Game.owned_count(), need])
		8:
			if flag("m8_done"):
				_set_target(P["cemil"], "Tilki Remzi de hastanede. Cemil'e dön.")
			else:
				var rp: Variant = _boss_pos("remzi")
				_set_target(rp if rp != null else main.world.points.get("estate_necmi_galeri", Vector3(-84.5, 0, 129)), "Yönetici Tilki Remzi, Çakal Yamacı'ndaki Necmi Oto Galeri'de (batı yolunun kuzey ucundaki ÇAKAL YAMACI kapısından gir; galeri Necmi'nin malikânesinin önünde). Remzi'yi indir!")
		9:
			if Game.has_item("gecis_karti"):
				_set_target(P["cemil"], "Geçiş kartı elinde. Cemil'e dön.")
			else:
				var c = main.territory.courier
				if c != null and is_instance_valid(c) and not c.is_neutralized():
					_set_target(c.global_position, "Sarı montlu Ulak Tayfun'u kapıya varmadan indir, geçiş kartını al.")
				else:
					_set_target(P["gate"], "Ulak birazdan Doğu Yakası'ndan yola çıkacak. Kapıya giden yolu tut.")
		10:
			if flag("m10_done"):
				_set_target(P["cemil"], "Defter elinde. Cemil'e dön.")
			elif Game.has_item("defter"):
				_set_target(P["gate"], "Defteri aldın — Yokuşbaşı'ndan çık!")
			else:
				_set_target(P["depo"], "Yokuşbaşı'ndaki depodan Necmi'nin defterini al. Kartla girmek için silahsız (1) ve ekipsiz (G) ol — ya da çöp konteynerlerinin arkasındaki delikten sız.")
		11:
			if flag("m11_done") and not flag("m11_mermi"):
				_set_target(P["bedri"], "Kör Bedri'ye git (hurdacı) ve sandığından mermi al. Hüsamettin Amca: \"Mermi biterse Kör Bedri'ye git.\"")
			elif flag("m11_done"):
				_set_target(P["cemil"], "Silahın ve mermin hazır. Cemil'e dön.")
			else:
				_set_target(P.get("ofis_pc", P["cemil"]), "Çay ocağındaki ofisine git (arka sol köşe): dedenin dostu Hüsamettin Amca dedenin sakladığı emaneti getiriyor. Silah: [%s], nişan: sağ tık, doldur: [%s]" % [Settings.key_name("slot4"), Settings.key_name("reload")])
		12:
			if Game.flags.get("gate_open", false):
				var r: Rect2 = Game.ZONES["Yokuşbaşı"]
				_set_target(Vector3(r.get_center().x, 0, r.get_center().y), "Yokuşbaşı savaşı: mahalleyi temizle! Bazı Çakallar silahlı, siper al.")
			else:
				_set_target(P["gate"], "Ekibini topla (en az 3 kişi, ıslık %s) ve kapıdaki iki nöbetçiyi indir. Kapı düşünce Yokuşbaşı'na dalın." % Settings.key_name("whistle"))
		13:
			var left: Array = []
			for id in ["haydar", "remzi"]:
				if not flag("m13_" + id):
					left.append("Kasap Haydar" if id == "haydar" else "Tilki Remzi")
			var bp: Variant = _boss_pos("haydar") if not flag("m13_haydar") else _boss_pos("remzi")
			_set_target(bp if bp != null else P["kiraathane"], "Haydar ve Remzi hastaneden çıkıp silahlandı; kıraathanenin önünde bekliyorlar. İndir: " + ", ".join(left))
		14:
			_set_target(P["kiraathane"], "Yokuşbaşı Kıraathanesi: Çakal Necmi'yi indir. Altıpatları var, dikkat!")
		15:
			_set_target(P["cemil"], "Kara Cemil seni çağırıyor: Bulvar'ın güneyinden kötü haber var.")
		16:
			_set_target(_south_pos("hatice"), "Pazaryeri'ne git (Bulvar'ın kuzeyi, Ev Sokağı'nın güneyi). Pazarcı Hatice'yle konuş.")
		17:
			if flag("m17_done"):
				_set_target(_south_pos("hatice"), "Haraççılar yerde. Hatice'ye dön.")
			else:
				_set_target(_south_pos("hatice"), "Pazarda tezgâh dağıtan Kartal haraççılarını indir — kalan %d" % main.territory.squad_alive("pazar"))
		18:
			var need: Array = []
			for z in ["Pazaryeri", "Kavaklık"]:
				if Game.zones.get(z, "") != "biz":
					need.append(z)
			var r18: Rect2 = Game.ZONES[need[0] if not need.is_empty() else "Pazaryeri"]
			_set_target(Vector3(r18.get_center().x, 0, r18.get_center().y), "Güneye iniş: Kartallardan bölge al — kalan: " + ", ".join(need))
		19:
			if flag("m19_done"):
				_set_target(_south_pos("kuyumcu"), "Soyguncular yerde. Kuyumcu Zafer'e uğra.")
			elif flag("m19_talked"):
				_set_target(main.world.shops["kuyumcu"]["door_out"], "Gece (21:00 sonrası) Kuyumcu Zafer'in dükkânının önünde bekle. Kartallar soymaya gelecek." if main.territory.squad_alive("soygun") == 0 else "Soyguncuları indir! — kalan %d" % main.territory.squad_alive("soygun"))
			else:
				_set_target(_south_pos("kuyumcu"), "Çarşıbaşı: Kuyumcu Zafer seni görmek istiyor (Bulvar'ın kuzey yakası).")
		20:
			var yp: Variant = _boss_pos("yasar")
			_set_target(yp if yp != null else main.world.points.get("cayhane", main.world.shops["kahve"]["door_out"]), "Kartalların sağ kolu Bıçkın Yaşar, Bulvar Çayhanesi'nde. Yaşar'ı indir!")
		21:
			_set_target(P["hosp_door_out"], "Hastaneye git: 2. yatakta yatan Bıçkın Yaşar'la konuş. Kartal Rıfat'ın yerini öğren.")
		22:
			# v0.27.9: görev gelince Çarşıbaşı'nda Kartal adamları olsun (önceden temizlendiyse yeniden doğar)
			if not flag("m22_refill"):
				Game.flags["m22_refill"] = true
				main.territory.refill_zone("Çarşıbaşı")
			var rc: Rect2 = Game.ZONES["Çarşıbaşı"]
			_set_target(Vector3(rc.get_center().x, 0, rc.get_center().y), "Çarşıbaşı'nı Kartallardan al: bölgedeki adamlarını temizle.")
		23:
			_set_target(P.get("site_gate_2", Vector3(35, 0, -255)), "Yeşilevler Sitesi: kapıdan gir, sitedeki Kartalları temizle. Bazıları silahlı.")
		24:
			var kp: Variant = _boss_pos("rifat")
			_set_target(kp if kp != null else P.get("site_office", Vector3(55, 0, -265)), "Kartal Rıfat Site Yönetimi'nin önünde. Pompalısı var — siper al, indir!")
		_:
			_set_target(null, "")


func _south_pos(pid: String) -> Vector3:
	if main.get("south") != null and main.south != null:
		return main.south.person_pos(pid)
	return Vector3(-35, 0, -125)

var _dist_t: = 0.0
func _process(delta: float) -> void :
	if get_tree().paused:
		return
	# v0.47.0: görev metninde hedefe kalan mesafe
	_dist_t -= delta
	if _dist_t <= 0.0:
		_dist_t = 0.5
		if target is Vector3 and main.player != null:
			var pp: Vector3 = main.player.vehicle.global_position if main.player.vehicle != null else main.player.global_position
			var dd: float = Vector2(pp.x - target.x, pp.z - target.z).length()
			main.hud.set_objective_distance(dd if dd > 6.0 else -1.0)
		else:
			main.hud.set_objective_distance(-1.0)
	if _follow != null:
		if is_instance_valid(_follow) and target is Vector3 and not _follow.is_neutralized():
			target = _follow.global_position
			marker.global_position = target + Vector3(0, 20, 0)
			main.hud.minimap.target = target
		else:
			_follow = null
	# hedef kişi henüz doğmadıysa (yedek nokta gösteriliyorsa) saniyede bir yeniden bak
	if _follow == null and _dyn_stage == stage():
		_dyn_t -= delta
		if _dyn_t <= 0.0:
			_dyn_t = 1.0
			refresh_hint()
	_process_act2(delta)
	_process_carsi(delta)
	ax().process(delta)
	if stage() == 3 and not flag("m3_done") and lookout != null and is_instance_valid(lookout) and target != null:
		marker.global_position = lookout.global_position + Vector3(0, 20, 0)
	if stage() == 9 and not Game.has_item("gecis_karti"):
		var c = main.territory.courier
		if c != null and is_instance_valid(c) and not c.is_neutralized():
			target = c.global_position
			marker.global_position = c.global_position + Vector3(0, 20, 0)
			main.hud.minimap.target = target
	if stage() in [5, 8, 13] and fmod(Time.get_ticks_msec() / 1000.0, 1.0) < delta:
		refresh_hint()

	if _ledger_t >= 0.0:
		_ledger_t -= delta
		if _ledger_t < 0.0:
			main.territory.raise_district_alarm("Depo boş! Çakallar defteri arıyor — kaç!")
	if stage() == 10 and Game.has_item("defter") and not flag("m10_done"):
		var pp: Vector3 = main.player.global_position if main.player.vehicle == null else main.player.vehicle.global_position
		if not main.world.in_district(pp) and pp.z < 113.0:
			Game.flags["m10_done"] = true
			Game.add_money(500, "Necmi'nin defteri")
			Game.change_rep(0, 8)
			main.hud.show_notify("Defterle kaçtın! Cemil'e götür.")
			refresh_hint()

	if stage() == 11 and not flag("m11_done") and Game.GUNS.any( func(g): return Game.has_item(g)):
		Game.flags["m11_done"] = true
		main.hud.show_notify("Silahın var. Şimdi Kör Bedri'den mermi al.")
		refresh_hint()


func take_ledger() -> void :
	if stage() != 10 or Game.has_item("defter") or flag("m10_done"):
		main.hud.show_notify("Depo kilitli. Burada işin yok.")
		return
	Game.add_item("defter")
	main.hud.show_notify("Necmi'nin defterini aldın! Fark edilmeden çık.")
	_ledger_t = 6.0
	refresh_hint()


func talk_cemil() -> void :
	if ax().talk_cemil():
		return
	var s: = stage()
	var hud: HUD = main.hud
	match s:
		0:
			Game.flags["ocak_devir"] = true
			hud.show_dialog("Kara Cemil", "Geldin mi... Otur şöyle, dedenin masasına. Ben kırk yıl Hasan Abi'nin adamı oldum; son nefesinde \"Ocağı torunuma devret Cemil\" dedi. Al, anahtar artık sende: Hırt Çay Ocağı senin, ben de senin adamınım. Necati çayı demler, hasılatı her gün sana verir. Ama bu ocak dedenin namusu; Necmi buna da göz dikti. Yokuşbaşı'nın Çakalları mahalleye göz dikti. Necmi denen it, bizim sokaklarda adam dolaştırıyor. İşlerini de iki yöneticisi çeviriyor: Kasap Haydar ve Tilki Remzi. Önce onları devireceğiz. Ama ilk iş: eli boş dolaşma. Ara sokaktaki Hırt Rüstem'e git, kendine bir bıçak al.", [
				["Tamam abi, hallederim.", func():
					_give_first_lockpick()
					set_stage(1)
					_give_cemil_car()], 
				["Sonra konuşuruz.", Callable()]])
		1:
			if Game.has_item("bicak"):
				hud.show_dialog("Kara Cemil", "Hah, şimdi adama benzedin. Al şu harçlığı. Ama tek başına bir şey olmazsın. Ocağın tam karşısındaki köşede sanayinin çırakları takılır; yanlarına git, konuş, ekibe al. Bir kere aldın mı, ıslık çaldığında nerede olursan gelirler. En az iki kişi topla.", [
					["Tamam abi.", func():
						Game.add_money(100, "Cemil'in harçlığı")
						Game.change_rep(0, 5)
						for n in main.npcs:
							if is_instance_valid(n) and n is NPC and not (n is GangMember) and n.group == "gencler":
								n.change(0, 0, 10.0, 25.0)
						set_stage(2)]])
			else:
				hud.show_dialog("Kara Cemil", "Bıçağı almadan gelme. Rüstem ara sokakta, ana caddenin kenarında takılır.", [])
		2:
			if flag("m2_done"):
				hud.show_dialog("Kara Cemil", "Ekip tamam. Şimdi iş ciddileşiyor. Çakalların parkta bir gözcüsü var, bütün gün bizi gözetliyor. Sessizce hallet; eğil, arkasından yaklaş, bıçağı sapla. Gürültü yaparsan bütün park üstüne çullanır.", [
					["Hallederim.", func():
						lookout = main.territory.spawn_lookout()
						set_stage(3)]])
			else:
				hud.show_dialog("Kara Cemil", "Daha ekibin yok. Ocağın karşısındaki Sanayi Köşesi'nde çocuklar var; git konuş, ya da ıslık çal (%s)." % Settings.key_name("whistle"), [])
		3:
			if flag("m3_done"):
				hud.show_dialog("Kara Cemil", "Gözcü gitti; artık savaş açıldı. Çakallar bizi gördüğü yerde saldıracak. Önce Çarşı: dükkânların olduğu yer Kasap Haydar'ın elinde. Oradaki adamlarını temizle, takviye gelir, onları da temizle. Al şu sopayı, işine yarar. Bu da sağlık çantası; sıkışırsan kullan, ölmeyesin.", [
					["Çarşı bizim olacak.", func():
						Game.add_item("sopa", 1, true)
						Game.add_item("ilk_yardim", 1, true)
						var bslot: int = Game.hotbar.find("sopa") + 1
						var knife_note: String = " Bıçağın da üstünde." if Game.has_item("bicak") else ""
						main.hud.show_notify("Kara Cemil'den: Sopa (kutucuk %d) ve İlk Yardım Çantası.%s %s: silah değiştir · X: hızlı iyileş" % [bslot, knife_note, Settings.key_name("weapon_next")])
						Game.flags["savas"] = true
						set_stage(4)]])
			else:
				if lookout == null or not is_instance_valid(lookout) or lookout.is_neutralized():
					lookout = main.territory.spawn_lookout()
					refresh_hint()
				hud.show_dialog("Kara Cemil", "Gözcü hâlâ parkta. Sessiz ol.", [])
		4:
			hud.show_dialog("Kara Cemil", "Çarşı'yı aldın mı? Almadan gelme.", [])
		5:
			if flag("m5_done"):
				hud.show_dialog("Kara Cemil", "Haydar'ı ambulans kaldırmış! Kaburgaları un ufak. Ölmedi ama bir süre ortalıkta yok. Şimdi git, hastanede başucuna otur. Tilki Remzi'nin nerede yattığını ondan öğren. Yatan adam konuşur.", [
					["Hastaneye gidiyorum.", func(): set_stage(6)]])
			else:
				hud.show_dialog("Kara Cemil", "Haydar parkta, Çarşı'yı geri almak için adam topluyor. O kasap satırını iyi sallar; mesafeni koru, arkasındakileri önce indir.", [])
		6:
			if flag("m6_done"):
				hud.show_dialog("Kara Cemil", "Remzi Necmi'nin galerisinde ha... Çakal Yamacı'nda, Necmi'nin malikânesinin dibinde. Tilki boşuna dememişler. Önce bölgeleri alacağız, Remzi'yi yalnız bırakacağız. Park, Doğu Yakası, Güney, Kuzey... En az beş bölge bizim olmalı.", [
					["Mahalle bizim olacak.", func(): set_stage(7)]])
			else:
				hud.show_dialog("Kara Cemil", "Hastaneye git dedim. Sanayi'nin batısında, kocaman ACİL yazıyor.", [])
		7:
			if Game.owned_count() >= 5:
				hud.show_dialog("Kara Cemil", "Mahallenin çoğu artık bizim. Remzi, Necmi Oto Galeri'ye kapandı; batı yolunun kuzey ucundaki kapıdan Çakal Yamacı'na geç; galeri malikânenin önünde. Galerinin önünde adamları bekliyor. Git, Tilki'nin kuyruğunu kes.", [
					["Remzi benim.", func():
						set_stage(8)
						main.territory.spawn_lieutenant("remzi", false)]])
			else:
				hud.show_dialog("Kara Cemil", "Daha bölgeler var. Park, Doğu Yakası, Güney Sokakları, Kuzey Yokuşu... Elindeki: %d/5." % Game.owned_count(), [])
		8:
			if flag("m8_done"):
				hud.show_dialog("Kara Cemil", "İki yönetici de hastanede! Necmi yalnız kaldı ve Yokuşbaşı'na, kendi mahallesine çekildi. Etrafı duvar, kapıda nöbetçi var; izinsiz kimseyi sokmuyorlar. İçeri girmek için kart lazım. Kartları sarı montlu bir ulak taşıyor, Doğu Yakası'ndan kapıya yürür. Onu yolda indir, kartı al.", [
					["Ulak benim.", func():
						set_stage(9)
						main.territory.spawn_courier()]])
			else:
				hud.show_dialog("Kara Cemil", "Remzi hâlâ ayakta. Çakal Yamacı'nda, Necmi Oto Galeri'nin önünde.", [])
		9:
			if Game.has_item("gecis_karti"):
				hud.show_dialog("Kara Cemil", "Kart elinde. Şimdi dinle: içeri misafir gibi gireceksin. Elinde silah olmayacak, arkanda adam olmayacak, polis peşinde olmayacak. Necmi'nin bütün işleri bir deftere yazılı; defter depoda. Defteri al, sessizce çık. Kart işe yaramazsa çöp konteynerlerinin arkasında duvarda bir delik var, çocuklar söyledi.", [
					["Defteri getiririm.", func(): set_stage(10)]])
			else:
				if main.territory.courier == null or not is_instance_valid(main.territory.courier):
					main.territory.spawn_courier()
				hud.show_dialog("Kara Cemil", "Ulak hâlâ yolda. Kapıya varırsa kartlar içeri girer, başa döneriz.", [])
		10:
			if flag("m10_done"):
				hud.show_dialog("Kara Cemil", "Defterde her şey yazıyor... Ama kötü haber var: Haydar'la Remzi hastaneden çıkmış. Necmi ikisine de silah vermiş, kapının içinde bekliyorlarmış. Artık sopayla, bıçakla olmaz. Ama bu mahallede silah satın alınmaz, evlat; deden buna hiç izin vermedi. Dedenin kırk yıllık arkadaşı Hüsamettin Amca'yı aradım. Deden ona bir emanet bırakmış, 'torunum hazır olunca ver' demiş. Hazırsın. Ofisine geç, otur, bekle; geliyor.", [
					["Ofiste bekliyorum.", func():
						Game.remove_item("defter")
						Game.flags["silah_acik"] = true
						for id in ["haydar", "remzi"]:
							main.hospital.discharge(id)
						set_stage(11)]])
			else:
				hud.show_dialog("Kara Cemil", "Defter nerede? Depo Yokuşbaşı'nın batısında, büyük yolun kenarında.", [])
		11:
			if flag("m11_done") and not flag("m11_mermi"):
				hud.show_dialog("Kara Cemil", "Dedenin tabancası belinde, aferin. Ama kapıya yarım şarjörle gidilmez. Hurdacıya uğra, Kör Bedri'den mermi al; o sandığı Hasan Abi'nin hatırına sana açar. Sonra gel.", [["Bedri'ye gidiyorum.", Callable()]])
			elif flag("m11_done"):
				hud.show_dialog("Kara Cemil", "Silahı belinde taşırken polisin önünden geçme; görürlerse hemen aranırsın. Silah son çare. Şimdi ekibini topla — en az üç kişi — ve kapıyı düşür. Nöbetçiler gidince bariyer kalkar, içeri dalarız.", [
					["Kapı düşecek.", func(): set_stage(12)]])
			else:
				hud.show_dialog("Kara Cemil", "Ofisine geç dedim. Hüsamettin Amca yaşlı adam, yolda; bekle onu. Mermiyi sonra Kör Bedri'den alırsın.", [])
		12:
			if Game.flags.get("gate_open", false):
				hud.show_dialog("Kara Cemil", "Kapı düştü! Ne duruyorsun, Yokuşbaşı'nı temizle!", [])
			else:
				hud.show_dialog("Kara Cemil", "Kapıda iki nöbetçi var. Ekibi topla, gece git — karanlıkta seni geç görürler.", [])
		13:
			hud.show_dialog("Kara Cemil", "Haydar'la Remzi kıraathanenin önünde, ellerinde silah. Bu sefer kaçamayacaklar. Siperden siper ilerle.", [])
		14:
			hud.show_dialog("Kara Cemil", "Yöneticileri yine hastaneye yolladın! Necmi kıraathanede tek başına. Git, işini bitir.", [])
		15:
			hud.show_dialog("Kara Cemil", "Hâkim... Keyfimiz kaçtı. Bulvar'ın öte yanını bilirsin: Pazaryeri, Kavaklık, Çarşıbaşı, bir de o kapılı Yeşilevler Sitesi. Oralar Bulvar Kartalları'nın. Başları Kartal Rıfat; sitede oturur, eli pompalılı adamlarla gezer. Necmi düşünce bizim mahalleye göz dikmişler. Dün Pazaryeri'nde Pazarcı Hatice'nin tezgâhını dağıtmışlar — teyzemin kızıdır. Git, bir dinle.", [
				["Hatice'ye gidiyorum.", func(): set_stage(16)]])
		16:
			hud.show_dialog("Kara Cemil", "Pazaryeri, Ev Sokağı'nın güneyindeki büyük meydan. Renkli tenteleri görürsün. Hatice ortadaki sıralardan birinde.", [])
		17:
			hud.show_dialog("Kara Cemil", "Haraççılar hâlâ pazarda mı? Esnafı korumayan hâkimlik yapamaz.", [])
		18:
			hud.show_dialog("Kara Cemil", "Pazaryeri ve Kavaklık. İkisini alırsan Kartallar Bulvar'a sıkışır. Çocukları yanına al, ıslık çal.", [])
		19:
			hud.show_dialog("Kara Cemil", "Kuyumcu Zafer'i tanırım; namuslu adamdır. Kartallar onu soyarsa bütün Çarşıbaşı korkuya kapılır. Yanında ol.", [])
		20:
			hud.show_dialog("Kara Cemil", "Yaşar meydanda, kahvehanenin önünde caka satıyor. Etrafındakilerin biri silahlı. Önce onları, sonra Yaşar'ı.", [])
		21:
			hud.show_dialog("Kara Cemil", "Yaşar hastanede, ikinci yatakta. Yatan adam konuşur, bunu Haydar'dan biliyoruz.", [])
		22:
			hud.show_dialog("Kara Cemil", "Çarşıbaşı'nı al. Bulvar'ın iki yakasındaki dükkânlar bize haraç verince Rıfat'ın kasası boşalır.", [])
		23:
			hud.show_dialog("Kara Cemil", "Site. Duvarlı, bekçili, kapısı tek. Bekçi Nuri bizim adamımız, kapıyı açık bırakır. İçeride silahlı adamlar var; kalabalık git.", [])
		24:
			hud.show_dialog("Kara Cemil", "Rıfat yönetimin önünde, pompalısıyla. Uzaktan uğraşma, saçması yakında öldürür. Siperden siper yaklaş.", [])
		_:
			if stage() >= FINAL_STAGE:
				hud.show_dialog("Kara Cemil", "Bulvar'ın iki yakası da senin, Semtin Hâkimi. Kartal kafeste, Necmi hastanede. Esnaf rahat, çocuklar sana selam duruyor. Ama polis artık bütün semti izliyor, ona göre.", [])
			else:
				hud.show_dialog("Kara Cemil", "Mahalle senin, hâkim. Haraçlar her gece kasana giriyor. Yokuşbaşı'nın çocukları bile sana selam veriyor. Necmi hastanede, kapısında polis; çıkınca doğru cezaevine.", [])


func talk_bedri() -> void :
	if ax().talk_bedri():
		return
	var hud: HUD = main.hud
	if not Game.guns_unlocked():
		hud.show_dialog("Kör Bedri", ["Hurda mı getirdin? Yoksa yolunu mu kaybettin evlat?", "Ben hurdacıyım, başka bir şey bilmem. Cemil'e selam söyle.", "Gözlerim görmez ama ayak sesinden tanırım: sen daha çiçeği burnundasın. Git, işini yap.",
			"Adımların Hasan'ınkine benziyor. Sol ayağına biraz fazla basıyorsun; o da öyle yapardı."].pick_random(), _bedri_extra([]))
		return
	# v0.23.2: Bedri artık silah satmaz (Hırt Hasan'a söz vermiş); yalnız mermi
	var ch: Array = []
	var gorev: = stage() == 11 and flag("m11_done") and not flag("m11_mermi")
	for id in ["mermi_9", "mermi_38", "fisek_12", "mermi_556"]:
		var it: Dictionary = Game.ITEMS[id]
		ch.append(["%s — %d ₺" % [it["ad"], it["fiyat"]], _bedri_buy.bind(id, gorev)])
	if gorev and Game.money < int(Game.ITEMS["mermi_9"]["fiyat"]):
		# v0.27.8: görevde parası yetmeyene Bedri bir kutuyu veresiye verir
		ch.insert(0, ["\"Param yetmiyor Bedri Amca...\" (veresiye 9 mm kutu)", _bedri_veresiye])
	_bedri_extra(ch)
	ch.append(["Kapat", Callable()])
	# v0.27.9: Bedri'nin uzun repliği ve sesi yalnız ilk ziyarette
	var text: String
	if not Game.flags.get("bedri_tanisti", false):
		Game.flags["bedri_tanisti"] = true
		IntroVoice.play(main, "bedri_1")
		text = "Hasan'ın torunu... Silah satmam, evlat. Hasan'a söz verdim: 'Torunuma silah satma Bedri, o silahı ben veririm' dedi. Verdi de, biliyorum. Ama mermi lazımsa sandıkta var. Kuralı unutma: kadına, çocuğa, polise doğrultmayacaksın. Ben görmem ama duyarım."
	else:
		text = ["Gel evlat. Sandık açık, ne lazımsa al.", "Yine mi sen? Mermi mi lazım?", "Hasan'ın torunu... Söyle, ne lazım?"].pick_random()
	hud.show_dialog("Kör Bedri", text, ch)


# ------------------------------------------------------------------ v0.30.0: Kör Bedri eski MİT'çi
## Geçmişini anlatır (bir kez, sonra kısa hâli); geçmişini öğrendikten sonra telsizinden istihbarat verir.
func _bedri_extra(ch: Array) -> Array:
	if not flag("bedri_mit"):
		ch.append(["\"Gözlerine ne oldu Bedri Amca?\"", _bedri_story.bind(0)])
	else:
		ch.append(["\"Kulağına ne çalındı Bedri Amca?\" (istihbarat)", _bedri_intel])
		ch.append(["\"Teşkilatı anlat yine.\"", _bedri_story.bind(3)])
	return ch

func _bedri_story(step: int) -> void:
	var hud: HUD = main.hud
	match step:
		0:
			hud.show_dialog("Kör Bedri", "Kimseye söyleme evlat. Ben hurdacı doğmadım. Yetmişlerin sonunda Ankara'da, kapısında tabela olmayan bir binada çalışırdım. Teşkilat derler. MİT. Bu semte de onlar yolladı beni: çay ocağının üstündeki odadan bir kaçakçı şebekesini dinliyordum.", [["\"Sonra?\"", _bedri_story.bind(1)]])
		1:
			hud.show_dialog("Kör Bedri", "Bir gece biri bizi sattı. Kapıya tuzak kurmuşlar; kapıyı açan ben oldum. Patlamanın ışığını hâlâ görürüm, gördüğüm son şey o. Beni o odadan sırtında çıkaran adam deden Hırt Hasan'dı. Tanımazdı beni bile. 'Benim sokağımda adam ölmez' dedi, o kadar.", [["\"Dedem bunu hiç anlatmadı...\"", _bedri_story.bind(2)]])
		2:
			Game.flags["bedri_mit"] = true
			hud.show_dialog("Kör Bedri", "Anlatmaz. Hasan'ın ağzı sıkıydı, benimki gibi. Teşkilat bana emekli maaşı, yeni bir isim, bir de bu hurdalığı verdi. Gözlerim gitti ama kulaklarım teşkilatta kaldı. Bu semtte bir telsiz cızırdasa ben duyarım. Ne konuşulduğunu merak edersen gel, sor.", [["\"Sırrın bende Bedri Amca.\"", Callable()]])
			main.hud.show_notify("Kör Bedri eski bir MİT'çi. Artık ondan istihbarat alabilirsin.")
		3:
			hud.show_dialog("Kör Bedri", ["Teşkilatta ilk öğrettikleri şey susmaktı. İkincisi dinlemek. Üçüncüsünü öğrenemeden gözlerim gitti.", "Ankara'da kışlar uzundu evlat. Bütün gece kulaklıkla bir kaçakçının horlamasını dinlerdik. Kahramanlık filmlerdeki gibi değil.", "Şifre defterimi hâlâ ezbere bilirim. Ama kime söyleyeceğim? Teşkilattakiler emekli, kaçakçılar mezarda."].pick_random(), [])

const BEDRI_RUMORS: = ["Komiser Sancak devriye çizelgesini değiştirmiş: gece ikiyle dört arası Bulvar'da ekip yok.",
	"Yokuşbaşı'nda biri kaçak çay getiriyor; Bakkal Ziya'nın arka odası tıka basa.",
	"Karakolda telsizler eski; frekansı ben bulurum, onlar beni bulamaz.",
	"Necmi'nin adamları ankesörlü telefondan konuşuyor. Eski usul. Ama ben eski usulü bilirim."]

## Bedri tek seferde tek bir haber verir (her cümle sabit; seslendirmesi DialogVoice'ta). Öncelik: polis > düşman çete > Cemil'in işi / dedikodu.
func _bedri_intel() -> void:
	var text: String
	var gang: = hostile_gang()
	if Game.wanted > 0:
		text = "Telsiz cızırdıyor: polis seni arıyor. Kıyafetini sayıyorlar, araba plakasını da. Ara sokaklardan git, üstünü değiştir, bir süre ortalıkta görünme."
	elif gang == "cakal":
		text = "Çakallar tetikte. Telsizlerinde senin adın geçiyor; seni görürlerse soru sormadan saldırırlar. Fırın arkasıyla parkı gözcüler tutuyor, oradan dolaşma."
	elif gang == "kartal":
		text = "Kartallar doğuda nöbet değiştiriyor. Adamları seni tanıyor, görür görmez saldırırlar. Nöbet değişiminde, gece yarısı, kapıları on dakika boş kalıyor."
	elif STAGE_SMS.has(stage()) and randf() < 0.5:
		text = "Cemil'in aklındaki iş belli: \"%s\" Öyle diyor telefonda. Dikkatli ol." % str(STAGE_SMS[stage()][1])
	else:
		text = BEDRI_RUMORS.pick_random()
	main.hud.show_dialog("Kör Bedri", text, [["\"Sağ ol Bedri Amca.\"", Callable()]])

func _bedri_buy(id: String, gorev: bool) -> void:
	if Game.buy_item(id) and gorev:
		_bedri_mermi_done()

func _bedri_veresiye() -> void:
	Game.add_ammo("9mm", 30)
	Game.flags["bedri_borc"] = 150
	main.hud.show_notify("Kör Bedri'den veresiye: 30 adet 9 mm mermi (borç 150 ₺)")
	_bedri_mermi_done()

func _bedri_mermi_done() -> void:
	# v0.27.8: görev 11 — Hüsamettin Amca'dan silah, Kör Bedri'den mermi
	Game.flags["m11_mermi"] = true
	main.hud.show_dialog("Kör Bedri", "Al bakalım. Hasan da ilk mermisini benden almıştı, kırk yıl önce. Az kullan, iyi kullan evlat. Şimdi git, Cemil seni bekler.", [["Sağ ol Bedri Amca.", Callable()]])
	main.hud.show_notify("Mermi tamam. Cemil'e dön.")
	refresh_hint()

func talk_patient(id: String) -> void :
	if ax().talk_patient(id):
		return
	var hud: HUD = main.hud
	match id:
		"haydar":
			if stage() == 6 and not flag("m6_done"):
				hud.show_dialog("Kasap Haydar (hasta)", "Ahh... Sen misin? Geldin mi bitirmeye? Burada hemşireler var, bağırırım!", [
					["Serum hortumunu tut: \"Remzi nerede?\"", func():
						Game.flags["m6_done"] = true
						Game.change_rep(-2, 4)
						refresh_hint()
						hud.show_dialog("Kasap Haydar (hasta)", "Tamam tamam! Bırak şunu! Çakal Yamacı... Necmi'nin oto galerisi, malikânenin önünde. Remzi orada oturur, arka kapıyı hep açık bırakır. Kaçmak için... Ahh. Necmi bunu duyarsa beni bu yatakta boğar.", [])], 
					["Yastığını düzelt: \"Geçmiş olsun Haydar abi.\"", func():
						Game.flags["m6_done"] = true
						Game.change_rep(2, 2)
						refresh_hint()
						hud.show_dialog("Kasap Haydar (hasta)", "...Alay mı ediyorsun? Hıh. Bak, sen delikanlı adamsın, bunu kabul ediyorum. Remzi'ye ben de güvenmem zaten. Çakal Yamacı'ndaki Necmi Oto Galeri. Tilki orada. Ben bir şey söylemedim.", [])]])
			elif stage() >= 14:
				hud.show_dialog("Kasap Haydar (hasta)", "İki kere aynı yatağa düştüm... Yeter. Çıkınca memlekete döneceğim. Satırı da bırakacağım.", [])
			else:
				hud.show_dialog("Kasap Haydar (hasta)", ["Hemşire! Bu adamı dışarı çıkarın!", "Kaburgalarım kaynayınca görüşeceğiz seninle...", "Necmi abi bana çiçek bile yollamadı. Hayırsız."].pick_random(), [])
		"remzi":
			if stage() >= 14:
				hud.show_dialog("Tilki Remzi (hasta)", "Tilki bile bazen kapana kısılır. Ama bil ki Necmi'nin altıpatları hep dolu.", [])
			else:
				hud.show_dialog("Tilki Remzi (hasta)", ["Ben aslında hep senin tarafındaydım... Şaka şaka. Git buradan.", "Galeriye dokunma, oradaki arabaların hepsi senetli.", "Doktor ne zaman çıkarım diyor? Yarın mı?"].pick_random(), [])
		"yasar":
			if stage() == 21:
				hud.show_dialog("Bıçkın Yaşar (hasta)", "Ne istiyorsun? ...Tamam, tamam, bağırma. Rıfat beni yaktı zaten; ambulansı bile o çağırmadı, esnaf çağırdı. Site'de, B kapısından gir. Yönetim binasında oturur. Pompalısı masanın altında. Gece bekçisi Nuri sizden yana, kapıyı açık bırakır. Ama içeride en az beş adam var, ikisi silahlı.", [
					["\"Geçmiş olsun Yaşar.\"", func():
						Game.flags["kartal_savas"] = true
						set_stage(22)
						main.hud.show_notify("Önce Çarşıbaşı: Rıfat'ın kasasını kurut!")]])
			else:
				hud.show_dialog("Bıçkın Yaşar (hasta)", ["Kaburgam... Dokunma!", "Rıfat bir kere bile aramadı. Kartal dedikleri, akbabaymış.", "Çıkınca Kavaklık'ta simit satacağım, yemin ederim."].pick_random(), [])
		"rifat":
			hud.show_dialog("Kartal Rıfat (hasta, kelepçeli)", "Bulvar'ı aldın, siteyi aldın... Ama ben otuz yıl o kapının önünde bekledim. Sen de bekleyeceksin. Herkes bir gün bir kapının önünde bekler, evlat.", [
				["\"Ben beklemem, Rıfat.\"", Callable()]])
		"necmi":
			hud.show_dialog("Çakal Necmi (hasta, kelepçeli)", "Kelepçeyi gördün mü? Komiser Sancak kapıda bekliyor. ...Mahalle senin oldu. Ama Yokuşbaşı'nın çocukları unutmaz. Bir gün biri de senin yatağının başında böyle duracak.", [
				["\"Mahalle artık rahat nefes alacak.\"", Callable()]])


func talk_rustem() -> void :
	var ch: Array = []
	for id in ["bicak", "sopa", "musta", "bandaj"]:
		var it: Dictionary = Game.ITEMS[id]
		var owned: bool = Game.has_item(id) and it["tur"] != "tuketim"
		ch.append(["%s — %d ₺%s" % [it["ad"], it["fiyat"], "  (sende var)" if owned else ""], func():
			if owned:
				main.hud.show_notify("Bu sende zaten var.")
				return
			if Game.buy_item(id):
				if id in ["bicak", "sopa"] and Game.equipped == "":
					Game.equip(id)
				if stage() == 1 and id == "bicak":
					refresh_hint()])
	if main.side.alacak_available():
		ch.insert(0, ["Yan iş: Alacak tahsili (150 ₺)", func(): main.side.start_alacak()])
	ch.append(["Kapat", Callable()])
	var text: = "Ooo, Cemil'in adamı. Gel gel. Ne lazım? Mal temiz, soru sorulmaz."
	if stage() == 1 and not Game.has_item("bicak"):
		text = "Cemil haber verdi, bıçak lazımmış sana. Al bakalım, en iyisi bu. 150 lira."
	main.hud.show_dialog("Hırt Rüstem", text, ch)


func on_crew_changed(n: int) -> void :
	if stage() == 2 and not flag("m2_done"):
		if n >= 2:
			Game.flags["m2_done"] = true
			main.hud.show_notify("Ekip toplandı! Cemil'e dön.")
		refresh_hint()

func on_member_down(g: GangMember) -> void :
	if g.is_courier and stage() == 9 and not Game.has_item("gecis_karti"):
		Game.add_item("gecis_karti")
		Game.change_rep(0, 3)
		main.hud.show_notify("Ulak yerde. Yokuşbaşı geçiş kartını aldın! Cemil'e dön.")
		refresh_hint()
	if g.is_lookout and stage() == 3 and not flag("m3_done"):
		Game.flags["m3_done"] = true
		Game.change_rep(0, 6)
		main.hud.show_notify("Gözcü indirildi. Cemil'e dön.")
		refresh_hint()

func on_zone_captured(z: String) -> void :
	if stage() == 18 and Game.zones.get("Pazaryeri", "") == "biz" and Game.zones.get("Kavaklık", "") == "biz":
		set_stage(19)
		main.hud.show_notify("Pazaryeri ve Kavaklık bizim! Kuyumcu Zafer seni çağırıyor.")
		return
	if stage() == 22 and z == "Çarşıbaşı":
		set_stage(23)
		main.hud.show_notify("Çarşıbaşı bizim! Sıra Yeşilevler Sitesi'nde.")
		return
	if stage() == 23 and z == "Yeşilevler":
		_rifat_arrives()
		return
	if stage() >= 16 and stage() <= 18:
		refresh_hint()
	if z == "Yokuşbaşı" and stage() == 12:
		set_stage(13)
		for id in ["haydar", "remzi"]:
			main.hospital.discharge(id)
			main.territory.spawn_lieutenant(id, true)
		main.hud.show_notify("Yokuşbaşı düştü! Ama Haydar ve Remzi kıraathanenin önünde silahla bekliyor.")
		return
	if stage() == 4 and z == "Çarşı":
		set_stage(5)
		main.territory.spawn_lieutenant("haydar", false)
		main.hud.show_notify("Kasap Haydar Çarşı'yı kaybetti, parkta adam topluyor!")
	elif stage() == 7:
		refresh_hint()


## v0.75.0: Haydar parkta indirilince park doğrudan bizim olur — parkta kalan Çakallar dağılır,
## ayrıca "Parkı al" görevi açılmaz (Park düşünce Doğu Yakası da kendiliğinden bizim olur)
func _park_falls_with_haydar() -> void:
	if Game.zones.get("Park", "") == "biz":
		return
	var t = main.territory
	for g in t.members.duplicate():
		if is_instance_valid(g) and not g.is_neutralized() and g.zone == "Park" and g.boss_id == "":
			g.say(["Haydar abi düştü! Kaçın!", "Park gitti, dağılın!", "Bitti bu iş, kaç!"].pick_random(), 2.0)
			g.disband = true
			g._flee_from = main.player.global_position
			g.set_state(NPC.S.FLEE)
			g.always_hostile = false
	t.capture("Park")
	main.hud.show_notify("Kasap Haydar düştü — Park artık bizim!")

func on_boss_down(id: String) -> void :
	if ax().on_boss_down(id):
		return
	match id:
		"haydar":
			main.hospital.admit("haydar", 3)
			if stage() == 5 and not flag("m5_done"):
				Game.flags["m5_done"] = true
				Game.add_money(300, "Haydar'ın cebinden")
				Game.change_rep(0, 8)
				_park_falls_with_haydar()
				refresh_hint()
			elif stage() == 13:
				Game.flags["m13_haydar"] = true
				_check_13()
		"remzi":
			main.hospital.admit("remzi", 4)
			if stage() == 8 and not flag("m8_done"):
				Game.flags["m8_done"] = true
				Game.add_money(400, "Remzi'nin kasası")
				Game.change_rep(0, 8)
				refresh_hint()
			elif stage() == 13:
				Game.flags["m13_remzi"] = true
				_check_13()
		"necmi":
			main.hospital.admit("necmi", 9999)
			_finale()
		"yasar":
			main.hospital.admit("yasar", 3)
			if stage() == 20:
				Game.add_money(600, "Yaşar'ın cebinden")
				Game.change_rep(0, 10)
				set_stage(21)
				main.hud.show_notify("Bıçkın Yaşar hastanelik! Hastaneye git, onunla konuş.")
		"rifat":
			main.hospital.admit("rifat", 9999)
			_finale2()

func _check_13() -> void :
	if flag("m13_haydar") and flag("m13_remzi"):
		set_stage(14)
		main.territory.spawn_boss()
		main.hud.show_notify("İki yönetici yine yerde! Necmi kıraathanede yalnız.")
	else:
		refresh_hint()


func on_discharged(id: String) -> void :
	if id == "haydar" and stage() == 6 and not flag("m6_done"):
		Game.flags["m6_done"] = true
		main.hud.show_notify("Haydar taburcu olmuş. Fırıncı Bayram söyledi: Remzi, Çakal Yamacı'ndaki Necmi Oto Galeri'de. Cemil'e dön.")
		refresh_hint()
	else:
		main.hud.show_notify("%s hastaneden taburcu oldu." % Hospital.NAMES.get(id, id))

func _finale() -> void :
	if stage() != 14:
		return
	Game.flags["hakim"] = true
	main.territory.final_left = -1
	for z in Game.zones:
		if Game.zones[z] == "cakal":
			Game.zones[z] = "biz"
	Game.zones_changed.emit()
	for g in main.territory.members.duplicate():
		if is_instance_valid(g) and not g.is_neutralized() and g.boss_id == "" and g.gang == "cakal":
			g.say("Necmi gitti! Kaçın!", 2.0)
			g.disband = true
			g._flee_from = main.player.global_position
			g.set_state(NPC.S.FLEE)
			g.always_hostile = false
	Game.add_money(1000, "Necmi'nin kasası")
	Game.change_rep(0, 20)
	Game.flags["m_stage"] = ACT1_END
	Game.flags["yokus_alarm"] = false
	refresh_hint()
	main.hud.show_dialog("Mahallenin Hâkimi", "Necmi yerde. Ambulans onu hastaneye kaldırdı; kapısında polis bekliyor, iyileşince doğru cezaevine. Çakallar dağıldı. Sokaklar, esnaf, haraç... Hepsi artık senin.\n\nAma Bulvar'ın güneyinde başka bir çete var: Bulvar Kartalları. Kara Cemil seni arıyor.", [["Mahalle benim.", Callable()]])
	main.call_deferred("autosave")


func _finale2() -> void :
	if stage() != 24:
		return
	Game.flags["semt_hakimi"] = true
	main.territory.final_left = -1
	for z in Game.zones:
		Game.zones[z] = "biz"
	Game.zones_changed.emit()
	for g in main.territory.members.duplicate():
		if is_instance_valid(g) and not g.is_neutralized() and g.boss_id == "" and g.gang == "kartal":
			g.say("Rıfat abi düştü! Dağılın!", 2.0)
			g.disband = true
			g._flee_from = main.player.global_position
			g.set_state(NPC.S.FLEE)
			g.always_hostile = false
	Game.add_money(2500, "Kartal Rıfat'ın kasası")
	Game.change_rep(5, 25)
	Game.flags["m_stage"] = FINAL_STAGE
	Game.flags["kartal_savas"] = false
	refresh_hint()
	main.hud.show_dialog("Semtin Hâkimi", "Kartal Rıfat sitenin önünde yere serildi. Pompalı elinden kayıp gitti; ambulansın arkasından polis arabası geldi. Bulvar Kartalları dağıldı.\n\nPazaryeri'nin teyzeleri, Çarşıbaşı'nın esnafı, Kavaklık'ın gençleri... Bulvar'ın iki yakası artık tek bir adı biliyor.\n\nHırt. Semtin Hâkimi.", [["Semt benim.", Callable()]])
	main.call_deferred("autosave")


var _act2_t: = 0.0
func _process_act2(delta: float) -> void :
	_act2_t -= delta
	if _act2_t > 0.0:
		return
	_act2_t = 0.5
	var s: = stage()
	if s == 17 and not flag("m17_done") and flag("m17_spawned") and main.territory.squad_alive("pazar") == 0:
		Game.flags["m17_done"] = true
		Game.change_rep(4, 6)
		main.hud.show_notify("Haraççılar yerde! Pazarcı Hatice'ye dön.")
		refresh_hint()
	elif s == 17 and not flag("m17_done"):
		refresh_hint()
	_tick_yasar_scene(s)
	_tick_site_wave(s)
	if s == 19 and flag("m19_talked") and not flag("m19_done"):
		var h: = Game.day_time
		var door: Vector3 = main.world.shops["kuyumcu"]["door_out"]
		var pp: Vector3 = main.player.global_position
		if not flag("m19_spawned") and (h >= 21.0 or h < 3.0) and pp.distance_to(door) < 40.0:
			Game.flags["m19_spawned"] = true
			var out: = Vector3(door.x, 0, door.z + (-6.0 if door.z > -200.0 else 6.0))
			main.territory.spawn_kartal_squad("Çarşıbaşı", out, 5, "soygun", 2 if Game.guns_unlocked() else 0, true)
			main.hud.show_notify("Kartallar kuyumcunun önünde! Soygunu engelle!")
			Sfx.play("alarm", -4.0, 0.9)
			refresh_hint()
		elif flag("m19_spawned") and main.territory.squad_alive("soygun") == 0:
			Game.flags["m19_done"] = true
			Game.add_money(800, "Kuyumcu Zafer'in teşekkürü")
			Game.change_rep(6, 8)
			main.hud.show_notify("Soygun engellendi! Kuyumcu Zafer'e uğra.")
			refresh_hint()
		elif flag("m19_spawned"):
			refresh_hint()


## v0.65: Bıçkın Yaşar — oyuncu Bulvar Çayhanesi alanına varınca karşılaşma sahnesi, ardından kavga
func _tick_yasar_scene(s: int) -> void :
	if s != 20 or flag("m20_scene_done"):
		return
	var yz: Variant = _boss_pos("yasar")
	if yz == null:
		return
	var pp: Vector3 = main.player.global_position
	var g: GangMember = null
	for m in main.territory.members:
		if is_instance_valid(m) and m.boss_id == "yasar" and not m.is_neutralized():
			g = m
			break
	if g == null:
		return
	var d: = Vector2(pp.x - g.global_position.x, pp.z - g.global_position.z).length()
	if not flag("m20_scene_started"):
		if d < 24.0:
			Game.flags["m20_scene_started"] = true
			var dv: = pp - g.global_position
			g.model.rotation.y = atan2(dv.x, dv.z)
			g.model.look_at_point(pp + Vector3(0, 1.6, 0))
			g.say("Kimsin lan sen? Çayımı soğutma.", 3.0)
			main.hud.show_notify("Bıçkın Yaşar seni fark etti.")
			get_tree().create_timer(3.2).timeout.connect( func():
				if is_instance_valid(g):
					g.say("Hırt'sın sen! Kartalların hesabını sorarsın bana, ha?", 3.0))
			get_tree().create_timer(6.4).timeout.connect( func():
				Game.flags["m20_scene_done"] = true
				for m in main.territory.members:
					if is_instance_valid(m) and m.scene_hold:
						m.scene_hold = false
						m.always_hostile = true
						m.become_alert(main.player))

## v0.65: Yeşilevler — 1. dalga YALNIZ 1 düşman, yakın noktadan; tamamlanınca (olay) Rıfat gelir
func _tick_site_wave(s: int) -> void :
	if s != 23:
		return
	var gate: Vector3 = main.world.points.get("site_gate_2", Vector3(35, 0, -255))
	var pp: Vector3 = main.player.global_position
	if not flag("m23_spawned") and pp.distance_to(gate) < 28.0:
		Game.flags["m23_spawned"] = true
		var sq: Array = main.territory.spawn_story_squad("Yeşilevler", pp, 1, "site1", 0, "kartal", true, false, true)
		for g in sq:
			print("[SPAWN] Yeşilevler 1. dalga: %s oyuncuya %.1f m" % [g.npc_name, g.global_position.distance_to(pp)])
		main.hud.show_notify("Sitede bir Kartal seni fark etti!")
		refresh_hint()
	elif flag("m23_spawned") and not flag("m23_done") and main.territory.squad_alive("site1") == 0:
		_rifat_arrives()

func _rifat_arrives() -> void :
	if flag("m23_done"):
		return
	Game.flags["m23_done"] = true
	set_stage(24)
	main.territory.spawn_kartal_boss("rifat", true)
	main.hud.show_notify("1. dalga bitti! Kartal Rıfat yönetimden çıkıp sana doğru yürüyor — pompalısı elinde.")

func on_populate() -> void :
	var s: = stage()
	if s == 23 and flag("m23_spawned") and not flag("m23_done") and main.territory.squad_alive("site1") == 0:
		Game.flags["m23_spawned"] = false
	if s == 17 and flag("m17_spawned") and not flag("m17_done"):
		main.territory.spawn_kartal_squad("Pazaryeri", _south_pos("hatice") + Vector3(0, 0, 4.0), 4, "pazar", 0, true)
	if s == 19 and flag("m19_spawned") and not flag("m19_done"):
		Game.flags["m19_spawned"] = false
	if s == 20:
		main.territory.spawn_kartal_boss("yasar")
	if s == 24:
		main.territory.spawn_kartal_boss("rifat")
	ax().on_populate()


func talk_hatice() -> void :
	if ax().talk_hatice():
		return
	var hud: HUD = main.hud
	var s: = stage()
	if s == 16:
		hud.show_dialog("Pazarcı Hatice", "Cemil mi yolladı seni? Allah razı olsun... Bak şu domatesler, ezik büzük. Kartallar her hafta haraç istiyor; vermeyince tezgâhı devirdiler. İşte geliyorlar yine! Arkanda, dört kişiler!", [
			["Sen geri çekil abla.", func():
				Game.flags["m17_spawned"] = true
				Game.flags["kartal_dusman"] = true
				main.territory.spawn_kartal_squad("Pazaryeri", _south_pos("hatice") + Vector3(0, 0, 4.5), 4, "pazar", 0, true)
				set_stage(17)]])
	elif s == 17 and flag("m17_done"):
		hud.show_dialog("Pazarcı Hatice", "Gördün mü nasıl kaçtılar... Pardon, nasıl yere serildiler! Bütün pazar seni konuşuyor. Ama dinle: Kartalların iki büyüğü var. Bıçkın Yaşar Çarşıbaşı'nda kahvehanenin önünde takılır, Kartal Rıfat da Yeşilevler Sitesi'nde, yönetim binasında oturur. Önce Pazaryeri ile Kavaklık'ı al; esnaf sana güvensin.", [
			["Pazaryeri bizim olacak.", func():
				Game.add_money(200, "Pazarcıların topladığı para")
				Game.add_item("elma", 3)
				Game.flags["kartal_savas"] = true
				set_stage(18)]])
	elif s == 17:
		hud.show_dialog("Pazarcı Hatice", "Ne duruyorsun, arkanda!", [])
	elif s >= 18:
		var ch: Array = main.south.pazar_menu("hatice") if main.get("south") != null else []
		hud.show_dialog("Pazarcı Hatice", ["Domatesler bugün bal gibi! Sana iki kilo ayırdım.", "Cemil'e söyle, Pazar günü kahvaltıya gelsin.", 
			"Kartallar artık pazara uğramıyor. Herkes sana dua ediyor."].pick_random() if s >= 19 else "Pazaryeri'ni al, sonra konuşuruz. Herkes gözünü sana dikti.", ch)
	else:
		hud.show_dialog("Pazarcı Hatice", ["Domates, biber, patlıcaaan! Gel abi gel!", "Kartalların haraçından bıktık usandık...", "Cemil'in arkadaşı mısın? Selam söyle."].pick_random(), main.south.pazar_menu("hatice") if main.get("south") != null else [])


func talk_zafer() -> void :
	var hud: HUD = main.hud
	var s: = stage()
	if s == 19 and not flag("m19_talked"):
		hud.show_dialog("Kuyumcu Zafer", "Kapıyı kapatayım, kimse duymasın... Kartallar dün akşam geldi. 'Ya haraç, ya bu gece dükkân bizim' dediler. Polise gitsem Rıfat'ın adamı var orada. Bu gece, 21'den sonra gelirler. Dükkânın önünde olursan... hayatım boyu unutmam.", [
			["Bu gece buradayım.", func():
				Game.flags["m19_talked"] = true
				refresh_hint()], 
			["Önce alışveriş yapalım.", func():
				Game.flags["m19_talked"] = true
				refresh_hint()
				main.south.shop_menu("kuyumcu")]])
		return
	if s == 19 and flag("m19_done"):
		hud.show_dialog("Kuyumcu Zafer", "Sen olmasan şimdi vitrinler boştu, ben de yerde yatıyordum. Bu dükkânda sana her zaman indirim var, %20. Bir de şunu bil: Kartalların sağ kolu Bıçkın Yaşar her akşam kahvehanenin önünde oturur. Onu devirirsen Rıfat yalnız kalır.", [
			["Yaşar benim.", func():
				Game.flags["zafer_indirim"] = true
				set_stage(20)
				main.territory.spawn_kartal_boss("yasar")]])
		return
	main.south.shop_menu("kuyumcu")


func abandon() -> void :
	pass

func on_busted() -> void :
	refresh_hint()

func can_save() -> bool:
	return main.territory.war_zone == ""


const CARSI_C: = Vector3(35, 0, 9)
var _carsi_fill_t: = 0.0



func _process_carsi(delta: float) -> void :
	if stage() != 4 or Game.zones.get("Çarşı", "") != "cakal":
		if Game.flags.has("carsi_bekle"):
			Game.flags.erase("carsi_bekle")
		return
	if flag("carsi_intro"):
		return
	Game.flags["carsi_bekle"] = true
	var p: Player = main.player
	var d: = Vector2(p.global_position.x - CARSI_C.x, p.global_position.z - CARSI_C.z).length()
	_carsi_fill_t -= delta
	if _carsi_fill_t <= 0.0:
		_carsi_fill_t = 2.0
		if d > 40.0:
			_carsi_fill()
	if d < 14.0 and p.vehicle == null and not main.hud.dialog_open() and main.cutscene != null and not main.cutscene.active:
		play_carsi_intro()


func _carsi_fill() -> void :
	var t: Territory = main.territory
	var alive: Array = t.zone_alive("Çarşı")
	for g in alive:

		if g.global_position.distance_to(CARSI_C) > 14.0 or absf(g.global_position.z) < WorldBuilder.MAIN_HALF + 0.4:
			g.global_position = g.post + Vector3(0, 0.1, 0)
	var need: = 6 - alive.size()
	for sp in Territory.CARSI_SPOTS:
		if need <= 0:
			break
		var taken: = false
		for g in alive:
			if g.post.distance_to(sp) < 1.2:
				taken = true
				break
		if not taken:
			t.spawn_member("Çarşı", sp, false)
			need -= 1


func play_carsi_intro() -> void :
	Game.flags["carsi_intro"] = true
	var p: Player = main.player
	var gs: Array = main.territory.zone_alive("Çarşı")
	if gs.is_empty():
		_carsi_fill()
		gs = main.territory.zone_alive("Çarşı")
	gs.sort_custom( func(a, b): return a.global_position.distance_to(CARSI_C) < b.global_position.distance_to(CARSI_C))
	var pp: = p.global_position
	var to_p: = Vector3(pp.x - CARSI_C.x, 0, pp.z - CARSI_C.z)
	if to_p.length() < 1.0:
		to_p = Vector3(0, 0, 1)
	to_p = to_p.normalized()
	var side: = to_p.cross(Vector3.UP).normalized()

	for g in gs:
		var dv: Vector3 = pp - g.global_position
		g.model.rotation.y = atan2(dv.x, dv.z)
		g.model.look_at_point(pp + Vector3(0, 1.6, 0))
		g.cine_look = pp
		g.velocity = Vector3.ZERO
	var dc: = CARSI_C - pp
	p.model.rotation.y = atan2(dc.x, dc.z)
	var c: = CARSI_C + Vector3(0, 1.0, 0)
	var lead: Node3D = gs[0] if gs.size() > 0 else null
	var second: Node3D = gs[1] if gs.size() > 1 else lead
	var shots: Array = []
	shots.append({"from": c + to_p * 17.0 + side * 11.0 + Vector3(0, 8, 0), "to": c + to_p * 13.0 - side * 9.0 + Vector3(0, 5, 0), 
		"look": c, "look_to": c + Vector3(0, 0.3, 0), "dur": 4.2})
	if lead != null:
		var lt: Vector3 = (pp - lead.global_position)
		lt.y = 0
		lt = lt.normalized()
		var ls: = lt.cross(Vector3.UP).normalized()
		var lh: Vector3 = lead.global_position + Vector3(0, 1.6, 0)
		shots.append({"from": lh + lt * 3.2 + ls * 1.0 + Vector3(0, 0.15, 0), "to": lh + lt * 2.2 + ls * 0.5, 
			"look": lh, "dur": 3.4, "who": lead, "name": lead.npc_name, "pose": "point", 
			"line": "Hırt mı geldi? Burası Kasap Haydar'ın çarşısı! Bir adım daha atarsan kafanı kırarız!"})
	if second != null and second != lead:
		var st: Vector3 = (pp - second.global_position)
		st.y = 0
		st = st.normalized()
		var s2: Vector3 = second.global_position + Vector3(0, 1.6, 0)
		shots.append({"from": s2 + st * 2.8 - st.cross(Vector3.UP) * 1.2, "to": s2 + st * 2.4 - st.cross(Vector3.UP) * 0.4, 
			"look": s2, "dur": 2.8, "who": second, "name": second.npc_name, 
			"line": ["Bak bak, eline sopa almış! Annen biliyor mu buraya geldiğini?", "Kara Cemil'in köpeği bu! Hav hav!", "Dönüp gitmek için son şansın, Hırt!"].pick_random()})
	var bh: = pp + Vector3(0, 1.75, 0)
	shots.append({"from": bh + to_p * 2.8 + side * 1.1 + Vector3(0, 0.2, 0), "to": bh + to_p * 2.0 + side * 0.8, 
		"look": c + Vector3(0, 0.4, 0), "dur": 3.0, "name": "Hırt", 
		"line": "Çarşı bugünden sonra bizim. Kim kalırsa yere yatar."})
	if lead != null:
		shots.append({"from": c + to_p * 6.0 - side * 4.5 + Vector3(0, -0.1, 0), "to": c + to_p * 5.0 + side * 3.5 + Vector3(0, 0.2, 0), 
			"look": c + Vector3(0, 0.4, 0), "dur": 2.0, "who": lead, "name": lead.npc_name, "pose": "guard", 
			"line": "Vurun lan!"})
	main.cutscene.play("ÇARŞI SAVAŞI", "Görev 4 — Çarşı'yı ele geçir", shots, _carsi_go)

func _carsi_go() -> void :
	Game.flags.erase("carsi_bekle")
	Game.flags["savas"] = true
	for g in main.territory.zone_alive("Çarşı"):
		g.cine_look = Vector3.INF
	main.territory.start_war("Çarşı")
	main.hud.show_notify("Çakallar saldırıyor! Çarşı'yı temizle, takviyeler de gelecek.")
	refresh_hint()


func carsi_provoked() -> void :
	if not Game.flags.get("carsi_bekle", false):
		return
	Game.flags["carsi_intro"] = true
	_carsi_go()
