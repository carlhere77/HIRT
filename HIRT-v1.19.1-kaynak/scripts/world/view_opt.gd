class_name ViewOpt
extends RefCounted








static func optimize(main: Node) -> void :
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
