# HIRT LUNAPARK — G) ZİNCİRLİ SALINCAK (lp_ortak.py önce çalıştırılmış olmalı)
# Köken: zemin ortası. Hiyerarşi: SwingRide
#   ├─ Static (yuvarlak platform, basamak, çit, kule gövdesi)
#   └─ Top [pivot: kule tepesi, y=TOP] ← SwingRide_Rotate (6 sn'de 1 tur)
#        ├─ TopMesh (şemsiye tavan), TopLights
#        └─ Chair_00…15 [pivot: zincir askısı] ← SwingRide_Chairs (dışa açılma: 0° → 38° → 0°, 30 sn döngü)
#             └─ ChairMesh_i, SeatAnchor_i (hareket yönüne bakar)
import math
TOP = 7.8
RIM = 4.3
CHAIN = 6.55
N = 16
TUR = 6.0
CYC = 30.0
TILT = math.radians(38)

sahne("LP_SwingRide")
C = koleksiyon("SwingRide")
kok = bos(C, "SwingRide", (0, 0, 0), boyut=2.0)
with Parca(C) as p:
    p.cyl(KREM, (0, 0.1, 0), 7.2, 0.2, 64)
    p.cyl(NANE, (0, 0.24, 0), 6.7, 0.1, 64)
    p.cyl(KREM, (0, 0.31, 0), 6.2, 0.06, 64)
    for k in range(48):     # dış çit (giriş +z'de açık)
        t0 = 2 * math.pi * k / 48; t1 = 2 * math.pi * (k + 1) / 48
        mid = (t0 + t1) / 2
        if abs(math.atan2(math.sin(mid - math.pi / 2), math.cos(mid - math.pi / 2))) < 0.18:
            continue
        a = (math.cos(t0) * 7.0, 1.05, math.sin(t0) * 7.0); b = (math.cos(t1) * 7.0, 1.05, math.sin(t1) * 7.0)
        p.rod(BEYAZ, a, b, 0.035)
        p.rod(BEYAZ, (a[0], 0.2, a[2]), (a[0], 1.08, a[2]), 0.035)
    # kule: konik pastel gövde + spiral şerit + altın bilezikler
    p.cyl(LILA, (0, TOP / 2, 0), 0.75, TOP - 0.2, 24, r2=0.5)
    pts = [(math.cos(k * 0.35) * (0.76 - 0.25 * k / 60), 0.4 + k * (TOP - 0.8) / 60, math.sin(k * 0.35) * (0.76 - 0.25 * k / 60)) for k in range(61)]
    p.tube(SARI, pts, 0.06)
    for y in (0.6, TOP * 0.5, TOP - 0.4):
        p.cyl(ALTIN, (0, y, 0), 0.82 - y * 0.03, 0.14, 24)
    p.cyl(TURKUAZ, (0, 0.6, 0), 1.3, 1.0, 24, r2=0.9)
st = p.bitir("Static", kok)

top = bos(C, "Top", (0, TOP, 0), parent=kok, boyut=1.2)
with Parca(C) as p:
    # şemsiye tavan: 16 dilim (pembe / krem), fistolu saçak, tepe topuzu
    for k in range(16):
        t0 = 2 * math.pi * k / 16; t1 = 2 * math.pi * (k + 1) / 16
        prof = [(RIM + 0.5, TOP + 0.2), (3.2, TOP + 1.0), (1.6, TOP + 1.7), (0.3, TOP + 2.1)]
        verts = []
        for (r, y) in prof:
            verts += [G(math.cos(t0) * r, y, math.sin(t0) * r), G(math.cos(t1) * r, y, math.sin(t1) * r)]
        faces = [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(len(prof) - 1)]
        p.add(_obj(C, verts, faces, PEMBE if k % 2 == 0 else KREM))
        mid = (t0 + t1) / 2
        p.box(PASTELLER[k % len(PASTELLER)], (math.cos(mid) * (RIM + 0.52), TOP - 0.05, math.sin(mid) * (RIM + 0.52)), (1.75, 0.5, 0.05), yaw=-mid + math.pi / 2)
        p.sphere(KREM, (math.cos(mid) * (RIM + 0.52), TOP - 0.3, math.sin(mid) * (RIM + 0.52)), 0.24, 10, 6, sy=0.5)
    p.cyl(LILA, (0, TOP + 0.15, 0), RIM + 0.45, 0.1, 48)
    p.ring(ALTIN, (0, TOP + 0.2, 0), RIM + 0.5, 0.05, 64)
    p.cyl(CELIK_K, (0, TOP, 0), 0.9, 0.5, 20)
    p.sphere(ALTIN, (0, TOP + 2.35, 0), 0.3, 12, 8)
    p.cyl(BEYAZ, (0, TOP + 2.9, 0), 0.03, 0.9, 6)
    p.box(TURKUAZ, (0.28, TOP + 3.2, 0), (0.55, 0.32, 0.02))
    # askı kolları (göbekten janta)
    for k in range(N):
        t = 2 * math.pi * k / N
        p.rod(CELIK, (math.cos(t) * 0.8, TOP, math.sin(t) * 0.8), (math.cos(t) * RIM, TOP + 0.05, math.sin(t) * RIM), 0.05)
    p.ring(CELIK, (0, TOP + 0.05, 0), RIM, 0.07, 64)
p.bitir("TopMesh", top)
lamps = []
for k in range(64):
    t = 2 * math.pi * k / 64
    lamps.append(sphere(C, LEDLER[k % 3], (math.cos(t) * (RIM + 0.5), TOP + 0.24, math.sin(t) * (RIM + 0.5)), 0.08, 6, 4))
for k in range(16):
    t = 2 * math.pi * (k + 0.5) / 16
    for j in range(4):
        r = 3.9 - j * 1.1
        y = TOP + 0.45 + (RIM + 0.5 - r) / (RIM + 0.2) * 1.6
        lamps.append(sphere(C, LED_SICAK, (math.cos(t) * r, y, math.sin(t) * r), 0.07, 6, 4))
birlestir(C, lamps, "TopLights", top)

chairs = []
seats = []
for i in range(N):
    t = 2 * math.pi * i / N
    px, pz = math.cos(t) * RIM, math.sin(t) * RIM
    out = (math.cos(t), math.sin(t))
    ch = bos(C, "Chair_%02d" % i, (px, TOP, pz), parent=top, boyut=0.4, yaw=math.atan2(-out[0], -out[1]))
    fwd = (math.sin(t), -math.cos(t))        # dönüş yönü
    rx, rz = out
    sy = TOP - CHAIN
    col = PASTELLER[i % len(PASTELLER)]
    with Parca(C) as q:
        # 4 zincir (askıdan koltuk köşelerine): halkalı görünüm için ince boru + aralıklı küçük halkalar
        corners = []
        for a in (-0.28, 0.28):
            for b in (-0.22, 0.22):
                corners.append((px + fwd[0] * a + rx * b, sy + 0.55, pz + fwd[1] * a + rz * b))
        for c0 in corners:
            q.rod(CELIK, (px, TOP - 0.05, pz), c0, 0.018, 5)
        for k in range(1, 9):
            tt = k / 9
            q.sphere(CELIK, (px, TOP - 0.05 - (TOP - 0.05 - (sy + 0.55)) * tt, pz), 0.03, 5, 3)
        # koltuk: kova oturak + sırt + ayak dayama + emniyet barı
        yaw = math.atan2(fwd[0], fwd[1])
        q.box(col, (px, sy + 0.42, pz), (0.62, 0.12, 0.6), yaw=yaw, bevel=0.06)
        q.box(col, (px - fwd[0] * 0.3, sy + 0.78, pz - fwd[1] * 0.3), (0.62, 0.65, 0.1), yaw=yaw, bevel=0.06)
        q.box(KREM, (px, sy + 0.5, pz), (0.5, 0.05, 0.5), yaw=yaw, bevel=0.02)
        q.box(CELIK, (px + fwd[0] * 0.3, sy + 0.05, pz + fwd[1] * 0.3), (0.5, 0.04, 0.2), yaw=yaw)
        q.rod(CELIK, (px + fwd[0] * 0.3, sy + 0.42, pz + fwd[1] * 0.3), (px + fwd[0] * 0.3, sy + 0.05, pz + fwd[1] * 0.3), 0.02)
        q.rod(PIRINC, (px + fwd[0] * 0.28 - rx * 0.28, sy + 0.72, pz + fwd[1] * 0.28 - rz * 0.28), (px + fwd[0] * 0.28 + rx * 0.28, sy + 0.72, pz + fwd[1] * 0.28 + rz * 0.28), 0.025)
    q.bitir("ChairMesh_%02d" % i, ch)
    koltuk(C, "SeatAnchor_%02d" % i, (px, sy + 0.52, pz), fwd, ch)
    chairs.append(ch); seats.append("SeatAnchor_%02d" % i)

anim(top, "SwingRide_Rotate", [(0.0, 0.0), (TUR, 2 * math.pi)], index=GY)
# koltuklar dışa açılır: 0–5 sn kalkış, 5–25 sn tam açı, 25–30 sn iniş (Godot dönüş hızını bu eğriye bağlar)
for ch in chairs:
    yaw = ch.rotation_euler[2]
    keys = [(0.0, 0.0), (2.5, TILT * 0.5), (5.0, TILT), (25.0, TILT), (27.5, TILT * 0.5), (30.0, 0.0)]
    anim(ch, "SwingRide_Chairs", keys, index=GX, interp='BEZIER')
    ch.rotation_euler[2] = yaw
disa_aktar(C, "swing_ride", kok)
blend_kaydet("swing_ride")
veri_yaz("swing_ride", {"anim": {"SwingRide_Rotate": {"sure": TUR, "dongu": True}, "SwingRide_Chairs": {"sure": CYC, "dongu": True, "egri": "0-5 kalkış, 5-25 tam (38°), 25-30 iniş"}}, "koltuklar": seats})
print("SALINCAK_TAMAM", ISTAT)
