extends RefCounted
func lum(img: Image) -> float:
	img.resize(64, 36)
	var t := 0.0
	for y in 36:
		for x in 64:
			var c := img.get_pixel(x, y)
			t += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
	return t / (64.0 * 36.0)
func run(main, d):
	d.get_tree().paused = false
	d.free_ui(main)
	main.hud.visible = false
	main.player.global_position = Vector3(-60, 0.2, -50)
	await d.get_tree().create_timer(2.0).timeout
	for p in [2, 0, 1, 3, 4, 2, 0, 2]:
		Settings.set_v("profile", p)
		await d.get_tree().create_timer(1.0).timeout
		print("GF profil=", p, " lum=", snappedf(lum(d.get_viewport().get_texture().get_image()), 0.001), " shadow=", main.sun.shadow_enabled)
