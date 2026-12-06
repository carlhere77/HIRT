# HIRT LUNAPARK — B) DEV DÖNME DOLAP (lp_ortak.py önce çalıştırılmış olmalı)
# Köken: dolabın tabanı ortası (zemin). Teker x-y düzleminde döner (mil Godot z ekseni boyunca).
# Hiyerarşi:  FerrisWheel (kök)
#               ├─ Static            (ayaklar, mil yatakları, platform, merdiven, gişe)
#               └─ Wheel  [pivot: mil, y=19]  ← FerrisWheel_Rotate (90 sn'de 1 tur, döngü)
#                    ├─ WheelMesh, WheelLights
#                    └─ Gondola_00…15 [pivot: kabin askı mili] ← ters döner, kabin hep dik kalır
#                         └─ GondolaMesh_i, SeatAnchor_i_0 / _1 (karşılıklı iki koltuk)
import math, random
random.seed(41)

AKS_Y = 19.0
R = 15.0          # kabin askı milleri yarıçapı
RIM_Z = 1.65      # iki jant arası yarı mesafe
N_KAB = 16
TUR_SN = 90.0

sahne("LP_FerrisWheel")
C = koleksiyon("FerrisWheel")
kok = bos(C, "FerrisWheel", (0, 0, 0), boyut=2.0)

# ============================================================== STATİK
with Parca(C) as p:
    # beton ayak kaideleri
    for sx in (-1, 1):
        for sz in (-1, 1):
            p.box(BETON, (sx * 8.6, 0.25, sz * 4.9), (1.8, 0.5, 1.8), bevel=0.05)
    # 4 ayak: kafes kiriş (3 boru + zikzak çapraz)
    for sz in (-1, 1):
        top = Vector((0, AKS_Y, sz * (RIM_Z + 1.35)))
        for sx in (-1, 1):
            foot = Vector((sx * 8.6, 0.5, sz * 4.9))
            d = top - foot
            side = Vector((0, 0, 1)).cross(d).normalized() * 0.42
            fwd = d.cross(side).normalized() * 0.42
            rails = [side, -side * 0.5 + fwd * 0.86, -side * 0.5 - fwd * 0.86]
            for off in rails:
                p.rod(CELIK, foot + off, top + off * 0.35, 0.14, 10)
            n = 14
            for k in range(n):
                t0, t1 = k / n, (k + 1) / n
                a = rails[k % 3]; b = rails[(k + 1) % 3]
                pa = foot + d * t0 + a * (1 - t0 * 0.65)
                pb = foot + d * t1 + b * (1 - t1 * 0.65)
                p.rod(CELIK, pa, pb, 0.06, 6)
        # iki ayağı bağlayan yatay kirişler
        for y in (4.0, 9.5):
            t = (y - 0.5) / (AKS_Y - 0.5)
            xa = 8.6 * (1 - t)
            za = sz * (4.9 + (RIM_Z + 1.35 - 4.9) * t)
            p.rod(CELIK, (-xa, y, za), (xa, y, za), 0.07, 8)
        # mil yatağı
        p.box(CELIK_K, (0, AKS_Y, sz * (RIM_Z + 1.35)), (1.3, 1.3, 0.7), bevel=0.08)
        p.cyl(DOKUM, (0, AKS_Y, sz * (RIM_Z + 1.75)), 0.42, 0.25, 20, axis='Z')
    # sabit mil
    p.cyl(CELIK_K, (0, AKS_Y, 0), 0.35, (RIM_Z + 1.8) * 2, 20, axis='Z')
    # karşılıklı çapraz gergi (iki A-çerçeve arası)
    for sx in (-1, 1):
        p.rod(CELIK, (sx * 6.0, 6.0, -4.2), (sx * 3.2, 12.5, 3.6), 0.05)
        p.rod(CELIK, (sx * 6.0, 6.0, 4.2), (sx * 3.2, 12.5, -3.6), 0.05)
    # biniş platformu (kabin tabanı en altta y=1.4) + iki yanda merdiven
    PY = 1.38
    p.box(KREM, (0, PY - 0.15, 0), (7.0, 0.3, 5.6), bevel=0.04)
    p.box(PEMBE, (0, PY * 0.5 - 0.15, 0), (6.8, PY - 0.3, 5.4))
    for k in range(9):   # pastel şerit etek
        p.box(PASTELLER[k % len(PASTELLER)], (-3.2 + k * 0.8, PY * 0.5 - 0.15, 2.72), (0.8, PY - 0.3, 0.04))
        p.box(PASTELLER[(k + 3) % len(PASTELLER)], (-3.2 + k * 0.8, PY * 0.5 - 0.15, -2.72), (0.8, PY - 0.3, 0.04))
    for sx in (-1, 1):
        for s in range(5):
            h = PY * (s + 1) / 6
            p.box(KREM, (sx * (3.8 + (5 - s) * 0.32), h - 0.08, 1.6), (0.36, 0.16, 1.4))
        p.box(PEMBE_K, (sx * 4.75, PY * 0.45, 1.6), (1.9, 0.06, 1.42), roll=sx * -0.6)
    # platform korkulukları (beyaz boru + pirinç başlık), biniş ağzı ortada açık
    for sz in (-1, 1):
        for x0, x1 in ((-3.4, -1.3), (1.3, 3.4)):
            p.rod(BEYAZ, (x0, PY + 1.0, sz * 2.7), (x1, PY + 1.0, sz * 2.7), 0.04)
            p.rod(BEYAZ, (x0, PY + 0.5, sz * 2.7), (x1, PY + 0.5, sz * 2.7), 0.03)
            for x in (x0, (x0 + x1) / 2, x1):
                p.rod(BEYAZ, (x, PY, sz * 2.7), (x, PY + 1.05, sz * 2.7), 0.035)
                p.sphere(PIRINC, (x, PY + 1.08, sz * 2.7), 0.06, 8, 5)
    # operatör kulübesi (platform yanında, camlı)
    kx, kz = 5.6, -3.2
    p.box(TURKUAZ, (kx, 1.25, kz), (2.2, 2.5, 2.0), bevel=0.06)
    p.box(CAM, (kx - 1.11, 1.55, kz), (0.04, 1.0, 1.6))
    p.box(CAM, (kx, 1.55, kz + 1.01), (1.8, 1.0, 0.04))
    p.box(PEMBE, (kx, 2.62, kz), (2.6, 0.22, 2.4), bevel=0.06)
    p.cyl(KREM, (kx, 2.9, kz), 1.35, 0.35, 24, r2=0.2)
    p.sphere(LED_SICAK, (kx, 3.15, kz), 0.14, 8, 6)
    # zemin tabanı: göbekli dairesel taş
    p.cyl(KREM, (0, 0.04, 0), 9.8, 0.08, 48)
    p.cyl(TURKUAZ, (0, 0.05, 0), 9.4, 0.08, 48)
    p.cyl(KREM, (0, 0.06, 0), 8.6, 0.08, 48)
static = p.bitir("Static", kok)

# ============================================================== TEKER
wheel = bos(C, "Wheel", (0, AKS_Y, 0), parent=kok, boyut=1.5)
with Parca(C) as p:
    for sz in (-1, 1):
        z = sz * RIM_Z
        # çift jant + zikzak kafes
        p.ring(CELIK, (0, AKS_Y, z), R + 0.45, 0.17, 96, axis='Z')
        p.ring(CELIK, (0, AKS_Y, z), R - 0.45, 0.14, 96, axis='Z')
        for k in range(64):
            t0 = 2 * math.pi * k / 64; t1 = 2 * math.pi * (k + 1) / 64
            a = (math.cos(t0) * (R + 0.45), AKS_Y + math.sin(t0) * (R + 0.45), z)
            b = (math.cos(t1) * (R - 0.45), AKS_Y + math.sin(t1) * (R - 0.45), z)
            p.rod(CELIK, a, b, 0.055, 6)
        # iç dekor halkası (pastel)
        p.ring(PEMBE, (0, AKS_Y, z), 7.5, 0.08, 64, axis='Z')
        # göbek flanşı
        p.cyl(CELIK_K, (0, AKS_Y, z), 1.25, 0.25, 24, axis='Z')
        # teller: göbekten janta (iki kat, teğetsel)
        for k in range(N_KAB):
            t = 2 * math.pi * k / N_KAB + (math.pi / N_KAB if sz > 0 else 0.0)
            hub = (math.cos(t + sz * 0.12) * 1.1, AKS_Y + math.sin(t + sz * 0.12) * 1.1, z * 0.7)
            rim = (math.cos(t) * (R - 0.45), AKS_Y + math.sin(t) * (R - 0.45), z)
            p.rod(BEYAZ, hub, rim, 0.075, 8)
    # göbek
    p.cyl(CELIK_K, (0, AKS_Y, 0), 1.0, RIM_Z * 1.4, 24, axis='Z')
    p.cyl(TURKUAZ, (0, AKS_Y, 0), 1.05, 0.6, 24, axis='Z')
    for sz in (-1, 1):   # göbek kapağı: yıldız
        p.cyl(PEMBE, (0, AKS_Y, sz * (RIM_Z * 0.7 + 0.15)), 0.85, 0.06, 5, axis='Z', smooth=False)
        p.cyl(SARI, (0, AKS_Y, sz * (RIM_Z * 0.7 + 0.2)), 0.45, 0.06, 24, axis='Z')
    # jantlar arası çapraz bağ + askı milleri
    for k in range(N_KAB * 2):
        t = 2 * math.pi * k / (N_KAB * 2)
        x, y = math.cos(t) * R, AKS_Y + math.sin(t) * R
        p.rod(CELIK_K if k % 2 == 0 else CELIK, (x, y, -RIM_Z), (x, y, RIM_Z), 0.06 if k % 2 == 0 else 0.04)
wmesh = p.bitir("WheelMesh", wheel)

# ışıklar: 3 grup malzeme (kovalayan ışık etkisi için sırayla)
L3 = [LED_PEMBE, LED_MAVI, LED_SICAK]
groups = {0: [], 1: [], 2: []}
for sz in (-1, 1):
    z = sz * (RIM_Z + 0.12)
    for k in range(80):
        t = 2 * math.pi * k / 80
        groups[k % 3].append(sphere(C, L3[k % 3], (math.cos(t) * (R + 0.45), AKS_Y + math.sin(t) * (R + 0.45), z), 0.09, 6, 4))
    for s in range(N_KAB):
        t = 2 * math.pi * s / N_KAB
        for j in range(1, 8):
            rr = 1.6 + (R - 2.2) * j / 7
            groups[j % 3].append(sphere(C, L3[j % 3], (math.cos(t) * rr, AKS_Y + math.sin(t) * rr, z * 0.9), 0.075, 6, 4))
lights = birlestir(C, groups[0] + groups[1] + groups[2], "WheelLights", wheel)

# ============================================================== KABİNLER
seats = []
for i in range(N_KAB):
    t = 2 * math.pi * i / N_KAB + math.pi / N_KAB
    px, py = math.cos(t) * R, AKS_Y + math.sin(t) * R
    g = bos(C, "Gondola_%02d" % i, (px, py, 0), parent=wheel, boyut=0.6)
    col = PASTELLER[i % len(PASTELLER)]
    with Parca(C) as q:
        # askı: milden kabin çatısına iki kol
        for sz in (-1, 1):
            q.rod(CELIK_K, (px, py, sz * 1.15), (px, py - 0.55, sz * 0.95), 0.05)
        q.cyl(CELIK_K, (px, py, 0), 0.09, 2.6, 12, axis='Z')
        # çatı: kubbe + saçak + tepe topuzu
        q.lathe(col, [(1.35, -0.75), (1.32, -0.68), (1.15, -0.58), (0.8, -0.5), (0.3, -0.44), (0.01, -0.42)], 24, c=(px, py, 0), sx=1.0, sz=0.82)
        q.lathe(KREM, [(1.42, -0.82), (1.42, -0.74), (1.35, -0.74)], 24, c=(px, py, 0), sx=1.0, sz=0.82)
        q.sphere(ALTIN, (px, py - 0.38, 0), 0.08, 8, 5)
        # dört köşe dikme
        for sx in (-1, 1):
            for sz in (-1, 1):
                q.rod(BEYAZ, (px + sx * 1.0, py - 0.8, sz * 0.78), (px + sx * 1.0, py - 1.75, sz * 0.78), 0.04)
        # gövde: yuvarlatılmış küvet (alçak duvar) + iç döşeme
        q.box(col, (px, py - 2.15, 0), (2.2, 0.9, 1.75), bevel=0.25)
        q.box(KREM, (px, py - 1.72, 0), (2.24, 0.08, 1.79), bevel=0.04)
        q.box(BEYAZ, (px, py - 2.55, 0), (1.9, 0.08, 1.5))
        # karşılıklı iki bank (yastıklı)
        for sx in (-1, 1):
            q.box(KREM, (px + sx * 0.62, py - 2.12, 0), (0.55, 0.12, 1.4), bevel=0.04)
            q.box(PEMBE_K if col != PEMBE_K else LILA, (px + sx * 0.62, py - 2.04, 0), (0.5, 0.06, 1.34), bevel=0.03)
            q.box(KREM, (px + sx * 0.88, py - 1.85, 0), (0.08, 0.55, 1.4), bevel=0.03)
        # v0.91.1: tutunma barı — iki bankın arasında altın çerçeve; her yolcu kendi önündeki çubuğu iki eliyle kavrar
        # (Godot "sit_bar" pozunda eller koltuk çapasına göre eller ~0.47 m önde → kabinde x ±0.15, py − 1.58)
        BY = py - 1.58
        for sx in (-1, 1):
            q.rod(ALTIN, (px + sx * 0.15, BY, -0.56), (px + sx * 0.15, BY, 0.56), 0.028, seg=10)
        for sz in (-1, 1):
            q.rod(ALTIN, (px - 0.15, BY, sz * 0.56), (px + 0.15, BY, sz * 0.56), 0.028, seg=10)
            q.rod(ALTIN, (px, py - 2.51, sz * 0.56), (px, BY, sz * 0.56), 0.032, seg=10)
            q.cyl(ALTIN, (px, py - 2.5, sz * 0.56), 0.07, 0.03, 12)
            for sx in (-1, 1):
                q.sphere(ALTIN, (px + sx * 0.15, BY, sz * 0.56), 0.042, 8, 5)
        # emniyet kapısı çizgisi + numara plakası
        q.box(ALTIN, (px, py - 1.95, 0.89), (0.5, 0.25, 0.02))
        q.box(ALTIN, (px, py - 1.95, -0.89), (0.5, 0.25, 0.02))
        # alt ampul
        q.sphere(LED_SICAK, (px, py - 2.62, 0), 0.07, 6, 4)
    q.bitir("GondolaMesh_%02d" % i, g)
    for si, sx in enumerate((-1, 1)):
        a = koltuk(C, "SeatAnchor_%02d_%d" % (i, si), (px + sx * 0.62, py - 1.98, 0), (-sx, 0), g)   # karşıya bakar
        seats.append({"ad": a.name, "kabin": i, "yon": -sx})

# ============================================================== ANİMASYON
# FerrisWheel_Rotate: Wheel Godot-z etrafında -360° (saat yönü, önden bakınca), kabinler +360° → hep dik
anim(wheel, "FerrisWheel_Rotate", [(0.0, 0.0), (TUR_SN, 2 * math.pi)], index=GZ)   # Blender Y = −Godot Z → +2π = Godot −2π
for i in range(N_KAB):
    g = bpy.data.objects["Gondola_%02d" % i]
    anim(g, "FerrisWheel_Rotate", [(0.0, 0.0), (TUR_SN, -2 * math.pi)], index=GZ)

yol = disa_aktar(C, "ferris_wheel", kok)
blend_kaydet("ferris_wheel")
veri_yaz("ferris_wheel", {"anim": {"FerrisWheel_Rotate": {"sure": TUR_SN, "dongu": True, "baslangic": "kabin 0 en altta değil, 11.25° kaymalı", "hiz": "AnimationPlayer.speed_scale"},
                                    "FerrisWheel_Lights": {"godot": True, "aciklama": "lp_led_pembe/mavi/sicak sırayla parlar (kovalayan ışık)"}},
                          "aks_y": AKS_Y, "R": R, "kabin": N_KAB, "platform_y": 1.38, "koltuklar": seats})
print("DOLAP_TAMAM", yol, ISTAT)
