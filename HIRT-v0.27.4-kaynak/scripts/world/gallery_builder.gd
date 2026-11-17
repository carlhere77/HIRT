extends RefCounted
## v0.26: Şahin Motors Oto Galeri + Tuncay Modifiye Atölyesi (açık artırma salonunun arkası).
## Ana yoldan salonun doğusundaki giriş yoluyla (x 160–166) girilir.
##  * Ön avlu: 4 araç sergi platformu, bayrak direkleri, giriş pilonu
##  * Showroom (x 124–164, z 86–110): cam cephe, parlak zemin, 6 döner olmayan sergi platformu,
##    resepsiyon, iki satış masası, bekleme köşesi, kahve makinesi, cam ofis, tavan aydınlatması
##  * Modifiye atölyesi (x 108–122): araçla girilebilen açık bölme, lift, takım duvarı, boya kabini, neon tabela

const X0 := 108.0
const X1 := 166.0
const Z0 := 72.0
const Z1 := 112.0
const SR_X0 := 124.0
const SR_X1 := 164.0
const SR_Z0 := 86.0
const SR_Z1 := 110.0
const MOD_X0 := 108.0
const MOD_X1 := 122.0
const H := 5.2

const FORECOURT_CARS := [["volk_gti", Color(0.85, 0.1, 0.1)], ["rongo_x90", Color(0.92, 0.92, 0.9)], ["auda_rs6", Color(0.15, 0.17, 0.2)], ["atlas", Color(0.2, 0.32, 0.18)]]
const SHOWROOM_CARS := [["toro", Color(0.55, 0.8, 0.05)], ["rapida", Color(0.75, 0.03, 0.03)], ["mrc_c63", Color(0.12, 0.12, 0.13)],
	["bavyera", Color(0.08, 0.1, 0.18)], ["anka", Color(0.85, 0.86, 0.88)], ["pirpir", Color(0.95, 0.75, 0.1)]]

static func build(w) -> void:
	var asphalt: Material = w.m_asphalt
	var white := Tex.color_mat(Color(0.93, 0.93, 0.9), 0.6)
	var glass := Tex.color_mat(Color(0.3, 0.45, 0.55, 0.38), 0.05, 0.6)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var frame := Tex.color_mat(Color(0.12, 0.13, 0.15), 0.35, 0.6)
	var facade := Tex.color_mat(Color(0.86, 0.87, 0.88), 0.5)
	var dark := Tex.color_mat(Color(0.1, 0.11, 0.13), 0.5)
	var red := Tex.color_mat(Color(0.75, 0.08, 0.08), 0.5)
	var steel := Tex.color_mat(Color(0.65, 0.67, 0.7), 0.25, 0.85)
	var tile: StandardMaterial3D = Tex.pbr("tiles", Vector3(1.2, 1.2, 1.2), Tex.tiles(Color(0.92, 0.92, 0.94), Color(0.8, 0.8, 0.83)), 0.25).duplicate()
	tile.roughness = 0.15
	var epoxy := Tex.color_mat(Color(0.32, 0.34, 0.38), 0.3)
	var wood := Tex.color_mat(Color(0.42, 0.27, 0.15), 0.5)
	var leather := Tex.color_mat(Color(0.1, 0.09, 0.08), 0.6)
	var neon_b := Tex.emissive_mat(Color(0.1, 0.7, 1.0), 2.4)
	var neon_p := Tex.emissive_mat(Color(1.0, 0.15, 0.7), 2.4)
	var lamp := Tex.emissive_mat(Color(1.0, 0.97, 0.9), 2.0)

	# giriş yolu (salonun doğusu) ve ön avlu
	w.box(Vector3(6.0, 0.05, 66.0), Vector3(162.6, 0.025, 40.0), asphalt, false)
	w.roads.append(Rect2(159.6, 7.0, 6.0, 66.0))
	for k in 16:
		w.box(Vector3(0.14, 0.012, 2.0), Vector3(162.6, 0.056, 9.0 + k * 4.0), white, false)
	w.box(Vector3(X1 - X0, 0.05, 14.0), Vector3((X0 + X1) * 0.5, 0.025, 79.0), asphalt, false)
	w.box(Vector3(X1 - X0, 0.04, 26.0), Vector3((X0 + X1) * 0.5, 0.02, 98.0), Tex.color_mat(Color(0.55, 0.56, 0.58), 0.8), false)
	# ön avlu sergi platformları
	for i in FORECOURT_CARS.size():
		var px: float = 129.0 + i * 9.0
		w.box(Vector3(5.6, 0.12, 3.4), Vector3(px, 0.11, 77.5), Tex.color_mat(Color(0.2, 0.21, 0.24), 0.4), false)
		w.box(Vector3(5.7, 0.04, 3.5), Vector3(px, 0.18, 77.5), white, false)
		car_display(w, FORECOURT_CARS[i][0], Vector3(px, 0.2, 77.5), FORECOURT_CARS[i][1], PI * 0.5 + 0.35)
		var d: Dictionary = CarModels.def(FORECOURT_CARS[i][0])
		w.box(Vector3(1.0, 0.6, 0.06), Vector3(px - 2.2, 0.9, 75.6), dark, false)
		w.label("%d ₺" % int(d["fiyat"]), Vector3(px - 2.2, 0.95, 75.56), 30, Color(1, 0.85, 0.3), PI, 2)
		w.box(Vector3(0.05, 0.6, 0.05), Vector3(px - 2.2, 0.3, 75.6), steel, false)
	# bayrak direkleri ve flama
	for k in 6:
		var fx: float = 110.0 + k * 10.5
		w.cylinder(0.06, 7.0, Vector3(fx, 3.5, 73.0), steel)
		w.box(Vector3(1.4, 0.9, 0.03), Vector3(fx + 0.72, 6.4, 73.0), [red, Tex.color_mat(Color(0.1, 0.25, 0.6), 0.6), white][k % 3], false)
	# giriş pilonu (ana yol kenarı)
	w.box(Vector3(1.2, 7.5, 2.8), Vector3(166.8, 3.75, 9.6), dark)
	w.box(Vector3(0.1, 1.6, 2.6), Vector3(166.18, 6.2, 9.6), red, false)
	w.label("ŞAHİN MOTORS", Vector3(166.12, 6.25, 9.6), 46, Color(1, 1, 1), -PI * 0.5, 6)
	w.label("GALERİ · MODİFİYE", Vector3(166.12, 4.9, 9.6), 34, Color(1, 0.85, 0.3), -PI * 0.5, 4)
	w.label("→ 60 m", Vector3(166.12, 3.9, 9.6), 30, Color(1, 1, 1), -PI * 0.5, 2)

	_showroom(w, glass, frame, facade, dark, red, steel, tile, wood, leather, lamp)
	_mod_shop(w, frame, facade, dark, steel, epoxy, neon_b, neon_p, lamp, red)

	w.points["galeri"] = Vector3(144.0, 0, 84.5)
	w.points["galeri_satis"] = Vector3(144.0, 0, 89.0)
	w.points["galeri_test"] = Vector3(150.0, 0.2, 80.5)
	w.points["modifiye"] = Vector3(115.0, 0, 92.0)
	w.points["modifiye_usta"] = Vector3(118.0, 0, 103.5)
	w.shop_labels["Şahin Motors Galeri"] = w.points["galeri"]
	w.shop_labels["Tuncay Modifiye"] = Vector3(115.0, 0, 84.0)

static func _showroom(w, glass, frame, facade, dark, red, steel, tile, wood, leather, lamp) -> void:
	var cx := (SR_X0 + SR_X1) * 0.5
	var cz := (SR_Z0 + SR_Z1) * 0.5
	w.box(Vector3(SR_X1 - SR_X0, 0.06, SR_Z1 - SR_Z0), Vector3(cx, 0.06, cz), tile, false)
	# arka ve yan duvarlar
	w.box(Vector3(SR_X1 - SR_X0, H, 0.4), Vector3(cx, H * 0.5, SR_Z1), facade)
	for x in [SR_X0, SR_X1]:
		w.box(Vector3(0.4, H, SR_Z1 - SR_Z0), Vector3(x, H * 0.5, cz), facade)
	# cam cephe (kapı ortada, 4 m)
	for seg in [[SR_X0, cx - 2.0], [cx + 2.0, SR_X1]]:
		var sw: float = seg[1] - seg[0]
		var sx: float = (seg[0] + seg[1]) * 0.5
		w.box(Vector3(sw, H - 0.6, 0.06), Vector3(sx, (H - 0.6) * 0.5 + 0.1, SR_Z0), glass)
		var n := int(sw / 3.0)
		for k in n + 1:
			w.box(Vector3(0.12, H, 0.14), Vector3(seg[0] + k * sw / n, H * 0.5, SR_Z0), frame, false)
	w.box(Vector3(SR_X1 - SR_X0, 0.7, 0.3), Vector3(cx, H - 0.35, SR_Z0), dark, false)
	w.box(Vector3(4.2, 0.12, 0.3), Vector3(cx, 3.2, SR_Z0), frame, false)
	# çatı ve saçak
	w.box(Vector3(SR_X1 - SR_X0 + 1.0, 0.4, SR_Z1 - SR_Z0 + 3.0), Vector3(cx, H + 0.2, cz - 1.0), dark)
	w.box(Vector3(SR_X1 - SR_X0 - 4.0, 1.5, 0.3), Vector3(cx, H + 1.2, SR_Z0 - 0.4), red, false)
	w.label("ŞAHİN MOTORS · OTO GALERİ", Vector3(cx, H + 1.2, SR_Z0 - 0.58), 90, Color(1, 1, 1), PI, 10)
	# iç sergi: 2 sıra × 3 platform
	for i in SHOWROOM_CARS.size():
		var px: float = SR_X0 + 7.0 + (i % 3) * 12.0
		var pz: float = 93.5 if i < 3 else 103.0
		w.cylinder(2.9, 0.14, Vector3(px, 0.16, pz), Tex.color_mat(Color(0.15, 0.16, 0.18), 0.3, 0.4))
		w.cylinder(2.95, 0.03, Vector3(px, 0.24, pz), Tex.emissive_mat(Color(0.9, 0.95, 1.0), 0.8))
		car_display(w, SHOWROOM_CARS[i][0], Vector3(px, 0.25, pz), SHOWROOM_CARS[i][1], PI * 0.5 + (0.5 if i % 2 == 0 else -0.5))
		var d: Dictionary = CarModels.def(SHOWROOM_CARS[i][0])
		w.box(Vector3(0.9, 1.2, 0.06), Vector3(px + 3.4, 0.6, pz - 2.0), dark, false)
		w.label(str(d["ad"]), Vector3(px + 3.4, 1.0, pz - 2.04), 22, Color(1, 1, 1), PI, 2)
		w.label("%d km/sa" % int(float(d["vmax"]) * 3.6), Vector3(px + 3.4, 0.78, pz - 2.04), 20, Color(0.7, 0.85, 1), PI, 2)
		w.label("%d ₺" % int(d["fiyat"]), Vector3(px + 3.4, 0.52, pz - 2.04), 26, Color(1, 0.85, 0.3), PI, 2)
	# resepsiyon
	w.box(Vector3(4.0, 1.1, 1.0), Vector3(SR_X1 - 4.0, 0.6, SR_Z0 + 3.0), wood)
	w.box(Vector3(4.2, 0.06, 1.2), Vector3(SR_X1 - 4.0, 1.18, SR_Z0 + 3.0), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.2), false)
	w.box(Vector3(3.0, 0.8, 0.08), Vector3(SR_X1 - 4.0, 2.6, SR_Z1 - 0.25), red, false)
	w.label("SATIŞ · TAKAS · KREDİ", Vector3(SR_X1 - 4.0, 2.6, SR_Z1 - 0.3), 34, Color(1, 1, 1), PI, 4)
	# satış masaları
	for k in 2:
		var tx: float = SR_X0 + 4.0 + k * 6.0
		var tz := SR_Z1 - 3.0
		w.box(Vector3(2.2, 0.06, 1.0), Vector3(tx, 0.8, tz), Tex.color_mat(Color(0.95, 0.95, 0.96), 0.25), false)
		for sx in [-1.0, 1.0]:
			w.box(Vector3(0.06, 0.78, 0.9), Vector3(tx + sx * 1.0, 0.4, tz), steel, false)
		w.box(Vector3(0.5, 0.35, 0.03), Vector3(tx, 1.03, tz + 0.25), Tex.color_mat(Color(0.02, 0.02, 0.03), 0.2), false)
		for cz2 in [tz - 1.0, tz + 0.9]:
			w.box(Vector3(0.55, 0.1, 0.55), Vector3(tx, 0.48, cz2), leather, false)
			w.box(Vector3(0.55, 0.6, 0.08), Vector3(tx, 0.78, cz2 + (-0.25 if cz2 < tz else 0.25)), leather, false)
	# bekleme köşesi: koltuk, sehpa, kahve makinesi, saksı
	w.box(Vector3(3.0, 0.45, 0.9), Vector3(SR_X0 + 3.0, 0.3, SR_Z0 + 2.0), leather)
	w.box(Vector3(3.0, 0.6, 0.2), Vector3(SR_X0 + 3.0, 0.75, SR_Z0 + 1.6), leather, false)
	w.box(Vector3(1.2, 0.05, 0.7), Vector3(SR_X0 + 3.0, 0.42, SR_Z0 + 3.4), Tex.color_mat(Color(0.2, 0.2, 0.22, 0.6), 0.05, 0.4), false)
	w.box(Vector3(0.5, 1.4, 0.5), Vector3(SR_X0 + 6.5, 0.7, SR_Z0 + 1.0), dark, false)
	w.box(Vector3(0.4, 0.25, 0.05), Vector3(SR_X0 + 6.5, 1.15, SR_Z0 + 1.26), Tex.emissive_mat(Color(0.3, 0.8, 1.0), 1.0), false)
	for pp in [Vector3(SR_X0 + 1.0, 0, SR_Z1 - 1.0), Vector3(SR_X1 - 1.0, 0, SR_Z0 + 1.2)]:
		w.cylinder(0.3, 0.6, pp + Vector3(0, 0.36, 0), Tex.color_mat(Color(0.9, 0.9, 0.88), 0.4))
		w.sphere(0.55, pp + Vector3(0, 1.15, 0), Tex.color_mat(Color(0.15, 0.4, 0.15), 0.9))
	# cam ofis (müdür)
	w.box(Vector3(0.08, 2.8, 5.0), Vector3(SR_X1 - 7.0, 1.4, SR_Z1 - 2.6), Tex.color_mat(Color(0.7, 0.85, 0.9, 0.3), 0.05, 0.3))   # v0.42.2: camın içinden geçiliyordu
	w.label("MÜDÜR", Vector3(SR_X1 - 7.06, 2.4, SR_Z1 - 2.6), 26, Color(0.1, 0.1, 0.12), -PI * 0.5, 2)
	# tavan ışıkları
	for k in 4:
		var lx: float = SR_X0 + 5.0 + k * 10.0
		w.box(Vector3(3.0, 0.08, 0.5), Vector3(lx, H - 0.05, 94.0), lamp, false)
		w.box(Vector3(3.0, 0.08, 0.5), Vector3(lx, H - 0.05, 103.0), lamp, false)
	for lx in [SR_X0 + 8.0, cx, SR_X1 - 8.0]:
		var ol := OmniLight3D.new()
		ol.position = Vector3(lx, H - 0.8, cz)
		ol.omni_range = 16.0
		ol.light_energy = 1.4
		ol.light_color = Color(1.0, 0.97, 0.92)
		ol.shadow_enabled = false
		w.geo_root.add_child(ol)
	w.building_rects.append(Rect2(SR_X0, SR_Z0, SR_X1 - SR_X0, SR_Z1 - SR_Z0))

static func _mod_shop(w, frame, facade, dark, steel, epoxy, neon_b, neon_p, lamp, red) -> void:
	var cx := (MOD_X0 + MOD_X1) * 0.5
	var cz := (SR_Z0 + SR_Z1) * 0.5
	var mh := 5.0
	w.box(Vector3(MOD_X1 - MOD_X0, 0.05, SR_Z1 - SR_Z0), Vector3(cx, 0.05, cz), epoxy, false)
	w.box(Vector3(MOD_X1 - MOD_X0, mh, 0.35), Vector3(cx, mh * 0.5, SR_Z1), dark)
	for x in [MOD_X0, MOD_X1]:
		w.box(Vector3(0.35, mh, SR_Z1 - SR_Z0), Vector3(x, mh * 0.5, cz), dark)
	# büyük bölme kapısı açık (kepenk yukarıda)
	w.box(Vector3(MOD_X1 - MOD_X0, 1.0, 0.35), Vector3(cx, mh - 0.5, SR_Z0), dark)
	w.box(Vector3(MOD_X1 - MOD_X0 - 1.0, 0.5, 0.6), Vector3(cx, mh - 1.25, SR_Z0 + 0.3), steel, false)
	w.box(Vector3(MOD_X1 - MOD_X0 + 0.6, 0.35, SR_Z1 - SR_Z0 + 0.6), Vector3(cx, mh + 0.17, cz), dark)
	# neon tabela
	w.box(Vector3(MOD_X1 - MOD_X0 - 1.0, 1.1, 0.2), Vector3(cx, mh + 0.95, SR_Z0 - 0.2), Tex.color_mat(Color(0.04, 0.04, 0.05), 0.4), false)
	w.label("TUNCAY MODİFİYE", Vector3(cx, mh + 1.05, SR_Z0 - 0.32), 60, Color(0.3, 0.85, 1.0), PI, 8)
	w.box(Vector3(MOD_X1 - MOD_X0 - 1.4, 0.06, 0.06), Vector3(cx, mh + 0.5, SR_Z0 - 0.32), neon_p, false)
	# lift
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.35, 3.0, 0.35), Vector3(cx + sx * 2.0, 1.5, 100.0), Tex.color_mat(Color(0.85, 0.15, 0.1), 0.5))
		w.box(Vector3(0.25, 0.12, 2.6), Vector3(cx + sx * 1.2, 0.5, 100.0), steel, false)
	# takım duvarı ve tezgâh
	w.box(Vector3(0.05, 2.0, 6.0), Vector3(MOD_X0 + 0.2, 1.8, 100.0), Tex.color_mat(Color(0.2, 0.22, 0.25), 0.6), false)
	for k in 12:
		w.box(Vector3(0.05, 0.25 + (k % 3) * 0.1, 0.06), Vector3(MOD_X0 + 0.25, 1.4 + (k / 6) * 0.7, 97.5 + (k % 6) * 0.9), steel, false)
	w.box(Vector3(1.0, 0.9, 4.0), Vector3(MOD_X0 + 0.7, 0.45, 100.0), Tex.color_mat(Color(0.75, 0.1, 0.1), 0.4))
	# jant rafı, lastik yığını, boya kabini
	for k in 4:
		w.cylinder(0.33, 0.24, Vector3(MOD_X1 - 0.7, 0.4 + k * 0.5, 92.0), Tex.color_mat(Color(0.75, 0.76, 0.78), 0.2, 0.9))
	for k in 3:
		w.cylinder(0.36, 0.25, Vector3(MOD_X1 - 0.8, 0.13 + k * 0.26, 95.0), Tex.color_mat(Color(0.05, 0.05, 0.05), 0.8))
	var booth := Tex.color_mat(Color(0.95, 0.95, 0.97, 0.25), 0.05, 0.2)
	booth.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	w.box(Vector3(MOD_X1 - MOD_X0 - 1.0, 3.0, 0.06), Vector3(cx, 1.5, 105.5), booth, false)
	w.label("BOYA KABİNİ", Vector3(cx, 2.7, 105.45), 30, Color(0.1, 0.1, 0.12), PI, 2)
	# neon şeritler ve ışık
	for x in [MOD_X0 + 0.25, MOD_X1 - 0.25]:
		w.box(Vector3(0.05, 0.05, SR_Z1 - SR_Z0 - 1.0), Vector3(x, mh - 0.6, cz), neon_b, false)
	var ol := OmniLight3D.new()
	ol.position = Vector3(cx, mh - 1.0, 98.0)
	ol.omni_range = 14.0
	ol.light_energy = 1.3
	ol.light_color = Color(0.85, 0.92, 1.0)
	ol.shadow_enabled = false
	w.geo_root.add_child(ol)

static func car_display(w, id: String, pos: Vector3, col: Color, yaw: float) -> void:
	var d: Dictionary = CarModels.def(id)
	var display := Node3D.new()
	display.position = pos
	display.rotation.y = yaw
	w.geo_root.add_child(display)
	var body := MeshInstance3D.new()
	body.mesh = CarModels.body_mesh(id)
	body.set_surface_override_material(0, CarModels.paint_mat(col))
	body.set_surface_override_material(6, CarModels.head_mat())
	body.set_surface_override_material(7, CarModels.tail_mat())
	# v0.63.0: gövde ağının tabanı zaten yerden "gc" yüksekte; ayrıca gc eklenince sergi araçları 15-30 cm havada
	# duruyordu. Gövde yere, tekerlek merkezleri tekerlek yarıçapı yüksekliğine konur → tekerlekler yere değer.
	body.position.y = 0.0
	display.add_child(body)
	var wheel: Mesh = CarModels.wheel_mesh(id)
	var wx: float = float(d["W"]) * 0.5 - 0.15
	var zf: float = - float(d["L"]) * 0.5 + float(d["foh"])
	for sx in [-1.0, 1.0]:
		for zz in [zf, zf + float(d["wb"])]:
			var wm := MeshInstance3D.new()
			wm.mesh = wheel
			wm.position = Vector3(sx * wx, float(d["wr"]), zz)
			wm.rotation.y = PI if sx < 0 else 0.0
			display.add_child(wm)
	# çarpışma kutusu (sergi aracına kimse girmesin)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(float(d["W"]), 1.3, float(d["L"]))
	cs.shape = bs
	cs.position = Vector3(0, 0.75, 0)
	sb.add_child(cs)
	display.add_child(sb)

## v0.58.0: Şahin Motors ve Tuncay Modifiye artık açık artırma salonunun arkasında değil; doğu ana yolunda,
## salon yolunun ağzında yan yana iki dükkân (yola bakar, z 10.5–22.5).
const CMP_Z0 := 10.5
const CMP_Z1 := 22.5
const SAHIN_X0 := 166.4
const SAHIN_X1 := 181.4
const TUN_X0 := 182.6
const TUN_X1 := 197.0

static func build_compact(w) -> void:
	var white := Tex.color_mat(Color(0.93, 0.93, 0.9), 0.6)
	var glass := Tex.color_mat(Color(0.3, 0.45, 0.55, 0.32), 0.05, 0.6)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var frame := Tex.color_mat(Color(0.12, 0.13, 0.15), 0.35, 0.6)
	var facade := Tex.color_mat(Color(0.9, 0.9, 0.91), 0.5)
	var dark := Tex.color_mat(Color(0.1, 0.11, 0.13), 0.5)
	var red := Tex.color_mat(Color(0.75, 0.08, 0.08), 0.5)
	var steel := Tex.color_mat(Color(0.65, 0.67, 0.7), 0.25, 0.85)
	var tile: StandardMaterial3D = Tex.pbr("tiles", Vector3(1.2, 1.2, 1.2), Tex.tiles(Color(0.92, 0.92, 0.94), Color(0.8, 0.8, 0.83)), 0.25).duplicate()
	tile.roughness = 0.15
	var epoxy := Tex.color_mat(Color(0.3, 0.32, 0.36), 0.25)
	var wood := Tex.color_mat(Color(0.42, 0.27, 0.15), 0.5)
	var leather := Tex.color_mat(Color(0.1, 0.09, 0.08), 0.6)
	var lamp := Tex.emissive_mat(Color(1.0, 0.97, 0.9), 2.0)
	_sahin_compact(w, white, glass, frame, facade, dark, red, steel, tile, wood, leather, lamp)
	_tuncay_compact(w, frame, dark, red, steel, epoxy, wood, leather, lamp)

static func _sahin_compact(w, white, glass, frame, facade, dark, red, steel, tile, wood, leather, lamp) -> void:
	var x0 := SAHIN_X0
	var x1 := SAHIN_X1
	var z0 := CMP_Z0
	var z1 := CMP_Z1
	var h := 5.4
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	w.box(Vector3(x1 - x0, 0.06, z1 - z0), Vector3(cx, 0.06, cz), tile, false)
	w.box(Vector3(x1 - x0, h, 0.3), Vector3(cx, h * 0.5, z1), facade)
	for x in [x0, x1]:
		w.box(Vector3(0.3, h, z1 - z0), Vector3(x, h * 0.5, cz), facade)
	# cam cephe, ortada 3 m kapı
	for seg in [[x0, cx - 1.5], [cx + 1.5, x1]]:
		var sw: float = seg[1] - seg[0]
		var sx: float = (seg[0] + seg[1]) * 0.5
		w.box(Vector3(sw, h - 1.2, 0.06), Vector3(sx, (h - 1.2) * 0.5 + 0.1, z0), glass)
		for k in 3:
			w.box(Vector3(0.1, h - 1.1, 0.12), Vector3(seg[0] + k * sw / 2.0, (h - 1.1) * 0.5, z0), frame, false)
	w.box(Vector3(x1 - x0, 1.1, 0.35), Vector3(cx, h - 0.55, z0), dark, false)
	w.box(Vector3(3.2, 0.12, 0.3), Vector3(cx, 3.1, z0), frame, false)
	# çatı, saçak ve tabela
	w.box(Vector3(x1 - x0 + 0.8, 0.35, z1 - z0 + 1.6), Vector3(cx, h + 0.17, cz - 0.6), dark)
	w.box(Vector3(x1 - x0 - 1.0, 1.0, 0.25), Vector3(cx, h - 0.55, z0 - 0.3), red, false)
	w.label("ŞAHİN MOTORS", Vector3(cx, h - 0.45, z0 - 0.45), 80, Color(1, 1, 1), PI, 8)
	w.label("OTO GALERİ · SATIŞ · TAKAS · KREDİ", Vector3(cx, h - 0.92, z0 - 0.45), 26, Color(1, 0.85, 0.3), PI, 3)
	# yan ve arka duvarlarda kırmızı şerit, "YENİ GELENLER" panosu
	for sx in [x0 + 0.13, x1 - 0.13]:
		w.box(Vector3(0.04, 0.22, z1 - z0 - 1.0), Vector3(sx, 2.35, cz + 0.3), red, false)
		w.box(Vector3(0.04, 0.05, z1 - z0 - 1.0), Vector3(sx, 2.08, cz + 0.3), Tex.emissive_mat(Color(1.0, 0.85, 0.6), 0.6), false)
	w.box(Vector3(4.2, 1.3, 0.05), Vector3(x0 + 3.2, 2.2, z1 - 0.16), Tex.color_mat(Color(0.1, 0.1, 0.12)), false)
	w.label("YENİ GELENLER", Vector3(x0 + 3.2, 2.62, z1 - 0.2), 34, Color(1, 0.85, 0.3), PI, 3)
	w.label("Kuzgun · Volta E · Doruk · Ceylan", Vector3(x0 + 3.2, 2.15, z1 - 0.2), 22, Color(1, 1, 1), PI, 2)
	w.label("Takas ve kredi imkânı", Vector3(x0 + 3.2, 1.78, z1 - 0.2), 20, Color(0.75, 0.8, 0.9), PI, 2)
	# içeride iki sergi aracı ışıklı platformlarda
	for i in 2:
		var px: float = x0 + 3.9 + i * 7.2
		var pz := cz + 0.4
		w.cylinder(2.7, 0.14, Vector3(px, 0.16, pz), Tex.color_mat(Color(0.15, 0.16, 0.18), 0.3, 0.4))
		w.cylinder(2.75, 0.03, Vector3(px, 0.24, pz), Tex.emissive_mat(Color(0.9, 0.95, 1.0), 0.8))
		var c: Array = [["kuzgun", Color(0.95, 0.45, 0.05)], ["doruk", Color(0.05, 0.05, 0.06)]][i]
		car_display(w, c[0], Vector3(px, 0.25, pz), c[1], PI * 0.5 + (0.55 if i == 0 else -0.55))
		var d: Dictionary = CarModels.def(c[0])
		w.box(Vector3(0.9, 1.15, 0.06), Vector3(px + (2.3 if i == 0 else -2.3), 0.58, z0 + 1.2), dark, false)
		w.label(str(d["ad"]), Vector3(px + (2.3 if i == 0 else -2.3), 0.95, z0 + 1.16), 22, Color(1, 1, 1), PI, 2)
		w.label("%d ₺" % int(d["fiyat"]), Vector3(px + (2.3 if i == 0 else -2.3), 0.6, z0 + 1.16), 26, Color(1, 0.85, 0.3), PI, 2)
	# arka duvar: satış masası, kahve köşesi, marka duvarı
	w.box(Vector3(3.6, 1.05, 0.9), Vector3(cx, 0.55, z1 - 1.6), wood)
	w.box(Vector3(3.8, 0.06, 1.1), Vector3(cx, 1.1, z1 - 1.6), Tex.color_mat(Color(0.95, 0.95, 0.95), 0.2), false)
	w.box(Vector3(0.5, 0.33, 0.03), Vector3(cx - 0.8, 1.32, z1 - 1.75), Tex.color_mat(Color(0.02, 0.02, 0.03), 0.2), false)
	w.box(Vector3(6.0, 1.0, 0.08), Vector3(cx, 2.9, z1 - 0.2), red, false)
	w.label("ŞAHİN MOTORS", Vector3(cx, 2.95, z1 - 0.25), 50, Color(1, 1, 1), PI, 4)
	for k in 2:
		w.box(Vector3(0.55, 0.1, 0.55), Vector3(cx - 0.8 + k * 1.6, 0.48, z1 - 2.6), leather, false)
		w.box(Vector3(0.55, 0.6, 0.08), Vector3(cx - 0.8 + k * 1.6, 0.78, z1 - 2.88), leather, false)
	w.box(Vector3(0.5, 1.4, 0.5), Vector3(x1 - 0.8, 0.7, z1 - 0.8), dark, false)
	w.box(Vector3(0.4, 0.25, 0.05), Vector3(x1 - 0.8, 1.15, z1 - 1.06), Tex.emissive_mat(Color(0.3, 0.8, 1.0), 1.0), false)
	for pp in [Vector3(x0 + 0.8, 0, z1 - 0.8), Vector3(x1 - 0.8, 0, z0 + 0.8)]:
		w.cylinder(0.3, 0.6, pp + Vector3(0, 0.36, 0), Tex.color_mat(Color(0.9, 0.9, 0.88), 0.4))
		w.sphere(0.55, pp + Vector3(0, 1.15, 0), Tex.color_mat(Color(0.15, 0.4, 0.15), 0.9))
	for k in 3:
		w.box(Vector3(3.0, 0.08, 0.5), Vector3(x0 + 2.8 + k * 4.7, h - 0.05, cz), lamp, false)
	var ol := OmniLight3D.new()
	ol.position = Vector3(cx, h - 0.8, cz)
	ol.omni_range = 14.0
	ol.light_energy = 1.3
	ol.shadow_enabled = false
	w.geo_root.add_child(ol)
	w.building_rects.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	w.points["galeri"] = Vector3(cx, 0, z0 + 2.2)
	w.points["galeri_satis"] = Vector3(cx + 0.4, 0, z1 - 2.4)
	w.points["galeri_test"] = Vector3(cx, 0.2, 3.5)
	w.shop_labels["Şahin Motors Galeri"] = Vector3(cx, 0, z0)

static func _tuncay_compact(w, frame, dark, red, steel, epoxy, wood, leather, lamp) -> void:
	var x0 := TUN_X0
	var x1 := TUN_X1
	var z0 := CMP_Z0
	var z1 := CMP_Z1
	var h := 5.4
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	var neon_b := Tex.emissive_mat(Color(0.1, 0.7, 1.0), 2.4)
	var neon_p := Tex.emissive_mat(Color(1.0, 0.15, 0.7), 2.4)
	w.box(Vector3(x1 - x0, 0.05, z1 - z0), Vector3(cx, 0.05, cz), epoxy, false)
	# zeminde sarı park çizgisi ve "araçla gir" oku
	var yl := Tex.color_mat(Color(0.95, 0.78, 0.1), 0.6)
	for sx in [-1.5, 1.5]:
		w.box(Vector3(0.12, 0.012, 7.0), Vector3(cx + sx, 0.085, cz + 0.3), yl, false)
	w.box(Vector3(8.0, 0.06, 2.5), Vector3(cx, 0.03, 8.4), w.m_asphalt, false)   # kaldırımdan giriş rampası
	# duvarlar (koyu antrasit), açık kepenk
	w.box(Vector3(x1 - x0, h, 0.3), Vector3(cx, h * 0.5, z1), dark)
	for x in [x0, x1]:
		w.box(Vector3(0.3, h, z1 - z0), Vector3(x, h * 0.5, cz), dark)
	w.box(Vector3(x1 - x0, 1.3, 0.3), Vector3(cx, h - 0.65, z0), dark)
	w.box(Vector3(x1 - x0 - 0.8, 0.45, 0.55), Vector3(cx, h - 1.5, z0 + 0.3), steel, false)
	w.box(Vector3(x1 - x0 + 0.6, 0.35, z1 - z0 + 0.6), Vector3(cx, h + 0.17, cz), dark)
	# neon tabela
	w.box(Vector3(x1 - x0 - 0.8, 1.2, 0.2), Vector3(cx, h - 0.6, z0 - 0.25), Tex.color_mat(Color(0.04, 0.04, 0.05), 0.4), false)
	w.label("TUNCAY MODİFİYE", Vector3(cx, h - 0.45, z0 - 0.37), 70, Color(0.3, 0.85, 1.0), PI, 8)
	w.label("KAPLAMA · JANT · TURBO · İÇ TASARIM", Vector3(cx, h - 0.98, z0 - 0.37), 24, Color(1.0, 0.45, 0.85), PI, 3)
	w.box(Vector3(x1 - x0 - 1.4, 0.06, 0.06), Vector3(cx, h - 1.25, z0 - 0.37), neon_p, false)
	# iki kollu lift — boş, kollar yerde: oyuncu kendi arabasını iki direğin arasına yanaştırır
	var lz := cz + 1.3
	for sx in [-1.0, 1.0]:
		w.box(Vector3(0.4, 3.0, 0.4), Vector3(cx + sx * 2.2, 1.5, lz), Tex.color_mat(Color(0.85, 0.15, 0.1), 0.5))
		w.box(Vector3(0.6, 0.05, 0.25), Vector3(cx + sx * 1.85, 0.03, lz), steel, false)
	w.box(Vector3(3.6, 0.012, 5.0), Vector3(cx, 0.02, lz), Tex.color_mat(Color(0.95, 0.75, 0.1), 0.6), false)
	w.box(Vector3(3.4, 0.014, 4.8), Vector3(cx, 0.022, lz), Tex.color_mat(Color(0.16, 0.17, 0.19), 0.5), false)
	# sol duvar: renkli aletlerle dolu delikli pano, kırmızı alet dolabı, mengeneli tezgâh
	w.box(Vector3(0.05, 2.0, 5.5), Vector3(x0 + 0.2, 2.1, cz), Tex.color_mat(Color(0.2, 0.22, 0.25), 0.6), false)
	var tools := [Color(0.85, 0.15, 0.1), Color(0.95, 0.75, 0.1), Color(0.1, 0.4, 0.85), Color(0.8, 0.8, 0.82), Color(0.15, 0.6, 0.25)]
	for k in 24:
		w.box(Vector3(0.05, 0.22 + (k % 4) * 0.08, 0.06 + (k % 3) * 0.02), Vector3(x0 + 0.25, 1.4 + (k / 8) * 0.55, cz - 2.4 + (k % 8) * 0.68), Tex.color_mat(tools[k % tools.size()], 0.4, 0.3), false)
	w.box(Vector3(0.75, 1.1, 1.6), Vector3(x0 + 0.55, 0.55, cz - 3.6), Tex.color_mat(Color(0.8, 0.08, 0.08), 0.35))
	for k in 5:
		w.box(Vector3(0.02, 0.04, 1.4), Vector3(x0 + 0.94, 0.25 + k * 0.2, cz - 3.6), steel, false)
	w.box(Vector3(0.9, 0.9, 3.0), Vector3(x0 + 0.6, 0.45, cz + 2.6), wood)
	w.box(Vector3(0.2, 0.18, 0.3), Vector3(x0 + 0.7, 1.0, cz + 2.0), Tex.color_mat(Color(0.2, 0.3, 0.6), 0.4, 0.4), false)
	# sağ duvar: jant duvarı (4 farklı renk), lastik kuleleri, folyo ruloları
	var rims := [Color(0.82, 0.83, 0.86), Color(0.12, 0.12, 0.13), Color(0.78, 0.6, 0.18), Color(0.7, 0.1, 0.1)]
	for k in 4:
		var rp := Vector3(x1 - 0.25, 1.5 + (k / 2) * 1.0, cz - 3.0 + (k % 2) * 1.2)
		var ty := CylinderMesh.new()
		ty.top_radius = 0.42
		ty.bottom_radius = 0.42
		ty.height = 0.22
		w.cylinder(0.42, 0.22, rp, Tex.color_mat(Color(0.05, 0.05, 0.05), 0.85), false)
		w.box(Vector3(0.24, 0.55, 0.55), rp + Vector3(-0.02, 0, 0), Tex.color_mat(rims[k], 0.2, 0.9), false)
	for k in 2:
		for j in 4:
			w.cylinder(0.36, 0.25, Vector3(x1 - 0.7 - k * 0.8, 0.13 + j * 0.26, z1 - 0.8), Tex.color_mat(Color(0.05, 0.05, 0.05), 0.8))
	var wrapc := [Color(0.1, 0.1, 0.11), Color(0.85, 0.1, 0.1), Color(0.15, 0.4, 0.9), Color(0.6, 0.62, 0.66), Color(0.95, 0.5, 0.05), Color(0.4, 0.8, 0.2)]
	w.box(Vector3(0.6, 0.08, 2.6), Vector3(x1 - 0.5, 0.9, cz + 1.4), steel, false)
	for k in 6:
		w.cylinder(0.08, 1.4, Vector3(x1 - 0.5, 1.05, cz + 0.3 + k * 0.42), Tex.color_mat(wrapc[k], 0.3, 0.2), false)
	w.label("FOLYO KAPLAMA", Vector3(x1 - 0.2, 2.0, cz + 1.4), 22, Color(1, 1, 1), -PI * 0.5, 3)
	# arka duvar: müşteri koltuğu, sehpa, kahve makinesi, posterler, kompresör
	w.box(Vector3(2.4, 0.45, 0.85), Vector3(cx - 3.0, 0.3, z1 - 0.7), leather)
	w.box(Vector3(2.4, 0.6, 0.18), Vector3(cx - 3.0, 0.75, z1 - 0.3), leather, false)
	w.box(Vector3(0.9, 0.04, 0.5), Vector3(cx - 3.0, 0.42, z1 - 1.6), Tex.color_mat(Color(0.2, 0.2, 0.22, 0.6), 0.05, 0.4), false)
	for k in 3:
		var pc: Color = [Color(0.9, 0.2, 0.5), Color(0.1, 0.6, 0.95), Color(0.95, 0.7, 0.1)][k]
		w.box(Vector3(1.1, 1.5, 0.03), Vector3(cx - 2.0 + k * 1.6, 2.6, z1 - 0.18), Tex.color_mat(pc, 0.6), false)
		w.box(Vector3(0.9, 0.5, 0.02), Vector3(cx - 2.0 + k * 1.6, 2.4, z1 - 0.2), Tex.color_mat(Color(0.1, 0.1, 0.12), 0.5), false)
	w.cylinder(0.3, 0.9, Vector3(cx + 3.2, 0.45, z1 - 0.7), Tex.color_mat(Color(0.85, 0.15, 0.1), 0.4, 0.3))
	w.box(Vector3(0.5, 1.4, 0.5), Vector3(cx + 4.2, 0.7, z1 - 0.6), dark, false)
	# neon şeritler ve ışık
	for x in [x0 + 0.25, x1 - 0.25]:
		w.box(Vector3(0.05, 0.05, z1 - z0 - 1.0), Vector3(x, h - 0.6, cz), neon_b, false)
	for k in 2:
		w.box(Vector3(5.0, 0.08, 0.4), Vector3(cx, h - 0.1, cz - 2.5 + k * 5.0), lamp, false)
	var ol := OmniLight3D.new()
	ol.position = Vector3(cx, h - 1.0, cz)
	ol.omni_range = 13.0
	ol.light_energy = 1.3
	ol.light_color = Color(0.85, 0.92, 1.0)
	ol.shadow_enabled = false
	w.geo_root.add_child(ol)
	w.points["modifiye"] = Vector3(cx, 0, z0 + 2.0)
	w.points["modifiye_usta"] = Vector3(cx + 3.6, 0, cz + 1.0)
	w.shop_labels["Tuncay Modifiye"] = Vector3(cx, 0, z0)
