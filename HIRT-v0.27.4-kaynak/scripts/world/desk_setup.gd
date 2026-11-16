extends RefCounted
class_name DeskSetup
## v0.42.0: bilgisayar masası düzeni (ev odası ve ofis): ince çerçeveli monitör ve ayağı, tuş sıraları olan klavye,
## fare ve mousepad, hoparlörler, RGB şeritli kasa, masa lambası, kulaklık, kupa, not defteri, kalemlik, kablolar.
## top: masa yüzeyinin orta noktası (y = yüzey üstü). yaw: kullanıcının baktığı yön (+z yerel = monitöre doğru).

static func _m(c: Color, r: float = 0.5, met: float = 0.0) -> Material:
	return Tex.color_mat(c, r, met)

static func _p(top: Vector3, yaw: float, l: Vector3) -> Vector3:
	return top + l.rotated(Vector3.UP, yaw)

static func build(w, top: Vector3, yaw: float, depth: float = 0.6, width: float = 1.2, office: bool = false) -> void:
	var black: = _m(Color(0.04, 0.04, 0.045), 0.35, 0.2)
	var graphite: = _m(Color(0.12, 0.12, 0.13), 0.4, 0.4)
	var alu: = _m(Color(0.7, 0.71, 0.73), 0.3, 0.85)
	var zf: = depth * 0.5   # masanın arka kenarı (yerel +z)
	# monitör: ayak tabanı, boyun, panel, ekran, alt çene logosu
	var mz: = zf - 0.16
	w.box(Vector3(0.24, 0.012, 0.16), _p(top, yaw, Vector3(0, 0.006, mz)), alu, false, yaw)
	w.box(Vector3(0.05, 0.22, 0.03), _p(top, yaw, Vector3(0, 0.12, mz + 0.03)), alu, false, yaw)
	w.box(Vector3(0.62, 0.38, 0.025), _p(top, yaw, Vector3(0, 0.39, mz + 0.0)), black, false, yaw)
	w.box(Vector3(0.6, 0.345, 0.004), _p(top, yaw, Vector3(0, 0.395, mz - 0.014)), Tex.emissive_mat(Color(0.32, 0.5, 0.78), 0.9), false, yaw)
	w.box(Vector3(0.6, 0.06, 0.004), _p(top, yaw, Vector3(0, 0.27, mz - 0.0145)), Tex.emissive_mat(Color(0.12, 0.13, 0.18), 0.6), false, yaw)
	w.box(Vector3(0.62, 0.02, 0.026), _p(top, yaw, Vector3(0, 0.19, mz)), graphite, false, yaw)
	w.box(Vector3(0.012, 0.004, 0.004), _p(top, yaw, Vector3(0.27, 0.19, mz - 0.014)), Tex.emissive_mat(Color(0.3, 0.9, 0.5), 2.0), false, yaw)
	# klavye: gövde + 5 sıra tuş + boşluk
	var kz: = -zf + 0.2
	w.box(Vector3(0.44, 0.018, 0.15), _p(top, yaw, Vector3(-0.04, 0.009, kz)), graphite, false, yaw)
	for row in 5:
		var n: = 14 - (1 if row == 4 else 0)
		for k in n:
			if row == 4 and k > 3 and k < 9:
				continue
			w.box(Vector3(0.024, 0.008, 0.022), _p(top, yaw, Vector3(-0.04 - 0.2 + 0.015 + k * 0.0285 + row * 0.004, 0.022, kz + 0.055 - row * 0.027)), _m(Color(0.16, 0.16, 0.17), 0.45), false, yaw)
	w.box(Vector3(0.14, 0.008, 0.022), _p(top, yaw, Vector3(-0.04, 0.022, kz - 0.053)), _m(Color(0.16, 0.16, 0.17), 0.45), false, yaw)
	# mousepad ve fare
	w.box(Vector3(0.24, 0.003, 0.2), _p(top, yaw, Vector3(0.3, 0.0015, kz)), _m(Color(0.08, 0.08, 0.1), 0.95), false, yaw)
	w.box(Vector3(0.06, 0.03, 0.1), _p(top, yaw, Vector3(0.3, 0.017, kz - 0.01)), black, false, yaw)
	w.box(Vector3(0.012, 0.004, 0.025), _p(top, yaw, Vector3(0.3, 0.034, kz + 0.025)), Tex.emissive_mat(Color(0.95, 0.3, 0.1), 1.5), false, yaw)
	# hoparlörler
	for sx in [-0.42, 0.42]:
		var sp: = _p(top, yaw, Vector3(sx, 0.0, mz + 0.02))
		w.box(Vector3(0.1, 0.18, 0.1), sp + Vector3(0, 0.09, 0), black, false, yaw)
		w.cylinder(0.035, 0.004, _p(top, yaw, Vector3(sx, 0.11, mz - 0.031)), graphite, false)
	# kasa (masanın sağ altında, yerde) — RGB şerit
	var tower: = _p(top, yaw, Vector3(width * 0.5 - 0.18, -top.y + 0.23, 0.05))
	w.box(Vector3(0.2, 0.44, 0.42), tower, black, false, yaw)
	w.box(Vector3(0.004, 0.38, 0.36), tower + Vector3(0.102, 0, 0).rotated(Vector3.UP, yaw), _m(Color(0.1, 0.12, 0.16, 0.6), 0.05, 0.3), false, yaw)
	w.box(Vector3(0.006, 0.36, 0.01), tower + Vector3(0.104, 0, -0.17).rotated(Vector3.UP, yaw), Tex.emissive_mat(Color(0.95, 0.35, 0.15), 1.6), false, yaw)
	w.box(Vector3(0.006, 0.01, 0.34), tower + Vector3(0.104, 0.18, 0).rotated(Vector3.UP, yaw), Tex.emissive_mat(Color(0.3, 0.5, 1.0), 1.4), false, yaw)
	# masa lambası (sol arka): taban, kol, başlık, sıcak ışık
	var lp: = _p(top, yaw, Vector3(-width * 0.5 + 0.12, 0, zf - 0.1))
	w.cylinder(0.07, 0.015, lp + Vector3(0, 0.008, 0), graphite, false)
	w.cylinder(0.008, 0.36, lp + Vector3(0, 0.19, 0), alu, false)
	w.box(Vector3(0.012, 0.012, 0.22), _p(top, yaw, Vector3(-width * 0.5 + 0.12, 0.37, zf - 0.2)), alu, false, yaw)
	w.cylinder(0.05, 0.06, _p(top, yaw, Vector3(-width * 0.5 + 0.12, 0.35, zf - 0.3)), graphite, false)
	w.cylinder(0.04, 0.005, _p(top, yaw, Vector3(-width * 0.5 + 0.12, 0.318, zf - 0.3)), Tex.emissive_mat(Color(1.0, 0.85, 0.6), 2.5), false)
	# kulaklık askıda değil, masada: iki kulaklık + kafa bandı
	var hp: = _p(top, yaw, Vector3(-0.42, 0, kz + 0.02))
	for hx in [-0.06, 0.06]:
		w.cylinder(0.035, 0.03, hp + Vector3(hx, 0.015, 0).rotated(Vector3.UP, yaw), black, false)
	w.box(Vector3(0.14, 0.012, 0.02), hp + Vector3(0, 0.035, 0.02).rotated(Vector3.UP, yaw), graphite, false, yaw)
	# kupa ve buhar yok; not defteri ve kalem; kalemlik
	if not office:
		var cup: = _p(top, yaw, Vector3(0.48, 0, kz + 0.12))
		w.cylinder(0.035, 0.09, cup + Vector3(0, 0.045, 0), _m(Color(0.9, 0.88, 0.84), 0.35), false)
		w.cylinder(0.03, 0.004, cup + Vector3(0, 0.088, 0), _m(Color(0.25, 0.14, 0.07), 0.2), false)
		w.box(Vector3(0.012, 0.05, 0.03), cup + Vector3(0.04, 0.05, 0), _m(Color(0.9, 0.88, 0.84), 0.35), false)
	w.box(Vector3(0.15, 0.008, 0.2), _p(top, yaw, Vector3(-0.2, 0.004, kz + 0.17)), _m(Color(0.95, 0.93, 0.86), 0.9), false, yaw + 0.12)
	w.box(Vector3(0.006, 0.006, 0.13), _p(top, yaw, Vector3(-0.13, 0.011, kz + 0.17)), _m(Color(0.1, 0.25, 0.7), 0.4), false, yaw + 0.2)
	var pc: = _p(top, yaw, Vector3(-width * 0.5 + 0.12, 0, kz + 0.05))
	w.cylinder(0.035, 0.1, pc + Vector3(0, 0.05, 0), _m(Color(0.15, 0.15, 0.17), 0.4, 0.5), false)
	for k in 3:
		w.cylinder(0.004, 0.14, pc + Vector3(-0.012 + k * 0.012, 0.11, 0.005 * k), _m([Color(0.85, 0.15, 0.1), Color(0.1, 0.25, 0.75), Color(0.1, 0.1, 0.1)][k], 0.4), false)
	# kablolar (monitör ve hoparlör arkasından masanın kenarına)
	w.box(Vector3(0.008, 0.008, 0.18), _p(top, yaw, Vector3(0.02, 0.004, zf - 0.06)), black, false, yaw)
	w.box(Vector3(0.008, top.y - 0.02, 0.008), _p(top, yaw, Vector3(0.02, -top.y * 0.5, zf - 0.01)), black, false, yaw)

## ofis koltuğu / oyuncu koltuğu: beş kollu tekerlekli ayak, amortisör, oturak, sırtlık, kolçaklar
static func chair(w, seat: Vector3, yaw: float, col: Color = Color(0.12, 0.12, 0.14)) -> void:
	var fab: = _m(col, 0.85)
	var black: = _m(Color(0.05, 0.05, 0.06), 0.4, 0.3)
	var alu: = _m(Color(0.6, 0.61, 0.63), 0.3, 0.85)
	for k in 5:
		var a: = yaw + k * TAU / 5.0
		var d: = Vector3(sin(a), 0, cos(a))
		w.box(Vector3(0.04, 0.03, 0.3), seat + d * 0.15 + Vector3(0, 0.07, 0), alu, false, a)
		w.cylinder(0.025, 0.04, seat + d * 0.3 + Vector3(0, 0.025, 0), black, false)
	w.cylinder(0.025, 0.32, seat + Vector3(0, 0.24, 0), black, false)
	w.box(Vector3(0.5, 0.08, 0.48), seat + Vector3(0, 0.45, 0), fab, false, yaw)
	var back: = seat + Vector3(0, 0, -0.24).rotated(Vector3.UP, yaw)
	w.box(Vector3(0.46, 0.62, 0.07), back + Vector3(0, 0.84, 0), fab, false, yaw)
	w.box(Vector3(0.3, 0.14, 0.06), back + Vector3(0, 1.2, 0), fab, false, yaw)
	for sx in [-0.26, 0.26]:
		var ap: = seat + Vector3(sx, 0, -0.02).rotated(Vector3.UP, yaw)
		w.box(Vector3(0.03, 0.2, 0.03), ap + Vector3(0, 0.58, 0), black, false, yaw)
		w.box(Vector3(0.07, 0.025, 0.24), ap + Vector3(0, 0.69, 0.02), black, false, yaw)
