class_name ViewOpt
extends RefCounted
## v0.81.0: Görüş optimizasyonu (zayıf bilgisayar ve dizüstü uyumu için). Godot zaten şunları yapar:
##  * görüş konisi ayıklama: kameranın görmediği (arkada/yanda kalan) nesneler çizilmez;
##  * engelleme ayıklaması (occlusion): bina gövdelerinin arkasında kalanlar çizilmez — engelleyiciler WorldBuilder'da
##    büyük opak kutulardan parça başına birleşik olarak üretilir.
## Bu dosya kurulum sonunda bir kez çalışır ve eksik kalan çizim mesafelerini tamamlar:
##  * dekor (park hâlindeki) araçlar: 45 m'den sonra 50 bin üçgenlik gövde yerine kutu vekil;
##  * mahalledeki küçük tekil nesneler: 1,5 m'den küçükse 60 m, 4 m'den küçükse 140 m sonra çizilmez.

static func optimize(main: Node) -> void:
	var t0: = Time.get_ticks_msec()
	var geo: Node3D = main.world.geo_root
	var cars: = CarModels.lod_static_cars(main)
	var small: = 0
	for mi in geo.find_children("*", "MeshInstance3D", true, false):
		var gi: MeshInstance3D = mi
		if gi.visibility_range_end > 0.0 or gi.visibility_range_begin > 0.0 or gi.mesh == null or gi.has_meta("vekil"):
			continue
		var ab: AABB = gi.global_transform * gi.get_aabb()
		var mx: = maxf(ab.size.x, maxf(ab.size.y, ab.size.z))
		if mx < 1.5:
			gi.visibility_range_end = 60.0
			gi.visibility_range_end_margin = 5.0
			small += 1
		elif mx < 4.0:
			gi.visibility_range_end = 140.0
			gi.visibility_range_end_margin = 8.0
			small += 1
	if OS.has_environment("HIRT_BOOT_PROBE") or OS.has_environment("HIRT_SCEN"):
		print("VIEWOPT araç vekili=%d küçük nesne=%d (%d ms)" % [cars, small, Time.get_ticks_msec() - t0])
