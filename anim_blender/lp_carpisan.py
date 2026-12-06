# HIRT LUNAPARK — D) ÇARPIŞAN ARABALAR (lp_ortak.py önce çalıştırılmış olmalı)
# İki model:
#   bumper_pavilion : 30 × 20 m pist (metal zemin, lastik bariyer kuşağı, direkler, ışıklı tavan + elektrik ızgarası, gişe)
#                     köken pist ortası zemin; giriş +z kenarının ortasında
#   bumper_car      : araba (gövde + lastik tampon + koltuk + direksiyon + tavan iletken direği). Köken zemin, ileri −z.
#                     Body boşu altında; BumperCars_Drive (sürüşte hafif titreşim + direk kıvılcımı), BumperCars_Collision
#                     (çarpışma sarsıntısı, 0.6 sn, döngüsüz). Sürüş fiziği Godot'ta (normal araç kontrolleri).
import math, random
random.seed(55)
W, D = 30.0, 20.0
H = 5.2

# ============================================================== PİST
sahne("LP_BumperPavilion")
C = koleksiyon("BumperPavilion")
kok = bos(C, "BumperPavilion", (0, 0, 0), boyut=2.0)
with Parca(C) as p:
    # kaide + metal zemin (pist)
    p.box(KREM, (0, 0.12, 0), (W + 3.0, 0.24, D + 3.0), bevel=0.05)
    p.box(CELIK_K, (0, 0.26, 0), (W, 0.06, D))
    for k in range(int(W / 1.5) + 1):            # zemin plaka çizgileri
        p.box(CELIK, (-W / 2 + k * 1.5, 0.295, 0), (0.03, 0.01, D))
    # lastik bariyer kuşağı (iki bant: lacivert/pembe), giriş ağzı +z ortasında 3 m
    for z, w in ((-D / 2, W), (D / 2, W)):
        segs = [(-W / 2, W / 2)] if z < 0 else [(-W / 2, -1.5), (1.5, W / 2)]
        for a, b in segs:
            p.box(LASTIK, ((a + b) / 2, 0.55, z), (b - a, 0.5, 0.45), bevel=0.12)
            p.box(PEMBE, ((a + b) / 2, 0.55, z + (0.24 if z < 0 else -0.24)), (b - a, 0.22, 0.04))
    for x in (-W / 2, W / 2):
        p.box(LASTIK, (x, 0.55, 0), (0.45, 0.5, D), bevel=0.12)
        p.box(PEMBE, (x + (0.24 if x < 0 else -0.24), 0.55, 0), (0.04, 0.22, D))
    # köşe ve kenar direkleri (beyaz, pirinç başlık)
    posts = []
    for x in (-W / 2 - 0.9, -W / 4, 0, W / 4, W / 2 + 0.9):
        for z in (-D / 2 - 0.9, D / 2 + 0.9):
            if not (z > 0 and abs(x) < 0.1):
                posts.append((x, z))
    for z in (-D / 4, D / 4):
        posts += [(-W / 2 - 0.9, z), (W / 2 + 0.9, z)]
    for x, z in posts:
        p.cyl(BEYAZ, (x, H / 2 + 0.2, z), 0.18, H, 16)
        p.cyl(PIRINC, (x, 0.45, z), 0.24, 0.3, 16)
        p.cyl(PIRINC, (x, H + 0.2, z), 0.24, 0.25, 16)
    # tavan: kenar kirişleri + çatı (pastel turkuaz, kenarı fistolu) + elektrik ızgarası (koyu tel kafes)
    p.box(TURKUAZ, (0, H + 0.45, 0), (W + 2.6, 0.5, D + 2.6), bevel=0.06)
    p.box(KREM, (0, H + 0.75, 0), (W + 2.0, 0.15, D + 2.0))
    # çatı: dört eğimli yüz (piramit kesik)
    tops = [(-W / 2 - 1.6, H + 0.7, -D / 2 - 1.6), (W / 2 + 1.6, H + 0.7, -D / 2 - 1.6), (W / 2 + 1.6, H + 0.7, D / 2 + 1.6), (-W / 2 - 1.6, H + 0.7, D / 2 + 1.6)]
    inner = [(-W / 4, H + 3.2, -D / 6), (W / 4, H + 3.2, -D / 6), (W / 4, H + 3.2, D / 6), (-W / 4, H + 3.2, D / 6)]
    for k in range(4):
        a, b, c, d = tops[k], tops[(k + 1) % 4], inner[(k + 1) % 4], inner[k]
        p.add(_obj(C, [G(*a), G(*b), G(*c), G(*d)], [(0, 1, 2, 3)], PEMBE if k % 2 == 0 else KREM))
    p.add(_obj(C, [G(*v) for v in inner], [(0, 1, 2, 3)], TURKUAZ))
    # fistolu saçak
    for side in range(4):
        L = W + 2.6 if side % 2 == 0 else D + 2.6
        n = int(L / 1.3)
        for k in range(n):
            u = -L / 2 + (k + 0.5) * L / n
            if side == 0:
                c, yaw = (u, H + 0.05, -D / 2 - 1.32), 0.0
            elif side == 1:
                c, yaw = (W / 2 + 1.32, H + 0.05, u), math.pi / 2
            elif side == 2:
                c, yaw = (u, H + 0.05, D / 2 + 1.32), 0.0
            else:
                c, yaw = (-W / 2 - 1.32, H + 0.05, u), math.pi / 2
            p.box(PASTELLER[k % len(PASTELLER)], c, (L / n - 0.05, 0.5, 0.05), yaw=yaw)
            p.sphere(KREM, (c[0], c[1] - 0.25, c[2]), 0.22, 10, 6, sy=0.5)
    # iletken tel ızgara (tavan altı)
    for k in range(int(W / 1.0) + 1):
        p.box(DOKUM, (-W / 2 + k, H - 0.1, 0), (0.025, 0.025, D))
    for k in range(int(D / 1.0) + 1):
        p.box(DOKUM, (0, H - 0.1, -D / 2 + k), (W, 0.025, 0.025))
    # gişe (giriş yanında)
    gx, gz = 4.5, D / 2 + 2.6
    p.box(LILA, (gx, 1.3, gz), (2.2, 2.4, 1.8), bevel=0.06)
    p.box(CAM, (gx, 1.55, gz + 0.91), (1.6, 0.9, 0.04))
    p.box(KREM, (gx, 2.6, gz), (2.6, 0.2, 2.2), bevel=0.05)
    p.text(PEMBE_K, "ÇARPIŞAN", (0, H + 0.42, D / 2 + 1.33), size=0.62, depth=0.05, font=yuvarlak_font())
    p.text(PEMBE_K, "ARABALAR", (0, H + 0.42, -D / 2 - 1.33), size=0.62, depth=0.05, font=yuvarlak_font(), yaw=math.pi)
st = p.bitir("Static", kok)
# neon kenar şeritleri + tavan ampulleri
with Parca(C) as p:
    for z in (-D / 2 - 1.32, D / 2 + 1.32):
        p.box(NEON_PEMBE, (0, H + 0.68, z), (W + 2.6, 0.06, 0.06))
        p.box(NEON_MAVI, (0, H + 0.22, z), (W + 2.6, 0.05, 0.05))
    for x in (-W / 2 - 1.32, W / 2 + 1.32):
        p.box(NEON_PEMBE, (x, H + 0.68, 0), (0.06, 0.06, D + 2.6))
        p.box(NEON_MAVI, (x, H + 0.22, 0), (0.05, 0.05, D + 2.6))
    for i in range(6):
        for j in range(4):
            p.sphere(LEDLER[(i + j) % 3], (-W / 2 + 2.5 + i * 5.0, H - 0.2, -D / 2 + 2.5 + j * 5.0), 0.16, 8, 6)
p.bitir("PavilionLights", kok)
disa_aktar(C, "bumper_pavilion", kok)
blend_kaydet("bumper_pavilion")

# ============================================================== ARABA
sahne("LP_BumperCar")
C = koleksiyon("BumperCar")
kok = bos(C, "BumperCar", (0, 0, 0), boyut=1.0)
body = bos(C, "Body", (0, 0, 0), parent=kok, boyut=0.6)
with Parca(C) as p:
    # alt şasi + lastik tampon halkası (elips)
    p.box(DOKUM, (0, 0.14, 0), (1.25, 0.12, 1.85), bevel=0.15)
    pts = [(math.cos(2 * math.pi * k / 40) * 0.82, 0.26, math.sin(2 * math.pi * k / 40) * 1.15) for k in range(40)]
    p.tube(LASTIK, pts, 0.14, 3, cyclic=True)
    # gövde (renk "lp_araba" — Godot her arabaya ayrı renk verir)
    GV = M("araba", (0.95, 0.35, 0.5), 0.3, 0.1)
    p.blob(GV, (0, 0.5, 0.1), (1.35, 0.45, 1.75), rot=(0, 0, 0))
    p.blob(GV, (0, 0.78, 0.55), (1.2, 0.5, 0.65), rot=(0, 0, 0))          # arka yüksek sırt
    p.blob(KREM, (0, 0.62, -0.62), (0.95, 0.18, 0.5), rot=(0.25, 0, 0))   # ön kaput şeridi
    # koltuk
    p.blob(KREM, (0, 0.62, 0.32), (0.8, 0.18, 0.55), sub=1)
    p.blob(KREM, (0, 0.95, 0.6), (0.82, 0.55, 0.18), sub=1)
    # direksiyon
    p.rod(DOKUM, (0, 0.55, -0.42), (0, 0.95, -0.25), 0.03)
    p.ring(DOKUM, (0, 0.98, -0.22), 0.17, 0.025, 24, axis='Z', yaw=0.0)
    # farlar + numara
    for sx in (-0.32, 0.32):
        p.sphere(LED_SARI, (sx, 0.6, -0.95), 0.08, 8, 6)
    # tavan iletken direği + bayrakçık + kıvılcım fırçası
    p.cyl(CELIK, (0, 2.6, 0.82), 0.035, 3.6, 8)
    p.box(KIRMIZI, (0.12, 4.0, 0.82), (0.24, 0.16, 0.01))
    p.cyl(PIRINC, (0, 4.42, 0.82), 0.1, 0.08, 10)
p.bitir("BodyMesh", body)
spark = bos(C, "Spark", (0, 4.48, 0.82), parent=body, boyut=0.1)
with Parca(C) as p:
    p.sphere(LED_MAVI, (0, 4.48, 0.82), 0.07, 6, 4)
p.bitir("SparkMesh", spark)
koltuk(C, "SeatAnchor_0", (0, 0.71, 0.3), (0, -1), body)
# BumperCars_Drive: gövde hafif titreşir (0.5 sn döngü), kıvılcım yanıp söner (ölçek)
anim(body, "BumperCars_Drive", [(0.0, 0.0), (0.12, 0.012), (0.25, 0.0), (0.37, -0.01), (0.5, 0.0)], prop="location", index=2, interp='BEZIER')
anim(spark, "BumperCars_Drive", [(0.0, (1, 1, 1)), (0.1, (2.2, 2.2, 2.2)), (0.2, (0.4, 0.4, 0.4)), (0.35, (1.6, 1.6, 1.6)), (0.5, (1, 1, 1))], prop="scale")
# BumperCars_Collision: çarpışmada gövde geriye yalpalar ve toparlanır (döngüsüz, 0.6 sn)
anim(body, "BumperCars_Collision", [(0.0, 0.0), (0.08, -0.18), (0.2, 0.1), (0.34, -0.05), (0.48, 0.02), (0.6, 0.0)], index=GX, interp='BEZIER')
disa_aktar(C, "bumper_car", kok)
blend_kaydet("bumper_car")
veri_yaz("bumper", {"pist": {"W": W, "D": D}, "anim": {"BumperCars_Drive": {"sure": 0.5, "dongu": True}, "BumperCars_Collision": {"sure": 0.6, "dongu": False}}})
print("CARPISAN_TAMAM", ISTAT)
