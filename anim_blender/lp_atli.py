# HIRT LUNAPARK — C) ATLI KARINCA (lp_ortak.py önce çalıştırılmış olmalı)
# Köken: zemin ortası. Platform +y etrafında döner (yukarıdan bakınca saat yönü tersine); giriş +z yönünde.
# Hiyerarşi: Carousel
#              ├─ Static        (basamak halkası, pirinç çit, tabela)
#              └─ Platform [pivot y=0.25] ← Carousel_Rotate (18 sn'de 1 tur)
#                   ├─ PlatformMesh, PlatformLights
#                   └─ Horse_00…17 [direk dibinde] ← Carousel_Horses (yukarı-aşağı, faz kaymalı)
#                        └─ HorseMesh_i, SeatAnchor_i (eyerde, at ileri yönüne bakar)
#                   └─ Kugu_0/1 (iki kuğu arabası: sabit sıra, 2 koltuk)
import math, random
random.seed(77)
TUR = 18.0
PY = 0.25           # platform tabanı
PT = 0.45           # platform üstü
CEIL = 4.7          # tavan altı
R_OUT, R_IN = 6.0, 4.0

sahne("LP_Carousel")
C = koleksiyon("Carousel")
kok = bos(C, "Carousel", (0, 0, 0), boyut=2.0)

# ============================================================== STATİK
with Parca(C) as p:
    p.cyl(KREM, (0, 0.06, 0), 9.3, 0.12, 64)
    p.cyl(PEMBE, (0, 0.14, 0), 8.6, 0.06, 64)
    p.cyl(KREM, (0, 0.2, 0), 8.15, 0.06, 64)
    # pirinç çit (giriş ağzı +z'de açık)
    gap = 0.35
    n = 40
    for k in range(n):
        t0 = 2 * math.pi * k / n; t1 = 2 * math.pi * (k + 1) / n
        mid = (t0 + t1) / 2
        if abs(math.atan2(math.sin(mid - math.pi / 2), math.cos(mid - math.pi / 2))) < gap:
            continue
        a = (math.cos(t0) * 9.0, 0.95, math.sin(t0) * 9.0); b = (math.cos(t1) * 9.0, 0.95, math.sin(t1) * 9.0)
        p.rod(PIRINC, a, b, 0.035)
        p.rod(PIRINC, (a[0], 0.55, a[2]), (b[0], 0.55, b[2]), 0.025)
        p.rod(PIRINC, (a[0], 0.12, a[2]), (a[0], 1.0, a[2]), 0.04)
        p.sphere(PIRINC, (a[0], 1.03, a[2]), 0.06, 8, 5)
    # giriş tabelası (iki direk + kemer)
    for sx in (-1, 1):
        p.cyl(KREM, (sx * 1.7, 1.3, 9.2), 0.09, 2.6, 12)
        p.sphere(ALTIN, (sx * 1.7, 2.65, 9.2), 0.13, 10, 6)
    p.box(PEMBE, (0, 2.35, 9.2), (3.6, 0.6, 0.12), bevel=0.05)
    p.box(KREM, (0, 2.35, 9.2), (3.3, 0.42, 0.14))
    p.text(PEMBE_K, "ATLI KARINCA", (0, 2.33, 9.29), size=0.34, depth=0.03, font=yuvarlak_font())
static = p.bitir("Static", kok)

# ============================================================== PLATFORM (dönen)
plat = bos(C, "Platform", (0, PY, 0), parent=kok, boyut=1.5)
with Parca(C) as p:
    # döşeme + etek
    p.cyl(AHSAP_A, (0, (PY + PT) / 2, 0), 7.6, PT - PY, 64)
    for k in range(32):
        t = 2 * math.pi * (k + 0.5) / 32
        p.box(PASTELLER[k % 4] if k % 2 else KREM, (math.cos(t) * 7.62, (PY + PT) / 2, math.sin(t) * 7.62), (1.5, PT - PY + 0.02, 0.06), yaw=-t + math.pi / 2)
    p.ring(ALTIN, (0, PT, 0), 7.6, 0.04, 64)
    # orta sütun: aynalı pano + altın çerçeve
    p.cyl(LILA, (0, (PT + CEIL) / 2, 0), 1.45, CEIL - PT, 16, smooth=False)
    for k in range(8):
        t = 2 * math.pi * (k + 0.5) / 8
        p.box(AYNA, (math.cos(t) * 1.46, 2.5, math.sin(t) * 1.46), (0.82, 2.2, 0.03), yaw=-t + math.pi / 2)
        p.box(ALTIN, (math.cos(t) * 1.48, 2.5, math.sin(t) * 1.48), (0.92, 2.32, 0.02), yaw=-t + math.pi / 2)
    p.cyl(ALTIN, (0, PT + 0.2, 0), 1.6, 0.4, 24)
    p.cyl(ALTIN, (0, CEIL - 0.2, 0), 1.6, 0.4, 24)
    # tavan (alt yüz) + çatı külahı (pastel dilimler) + saçak + tepe
    p.cyl(LILA, (0, CEIL + 0.05, 0), 8.0, 0.1, 64)
    for k in range(16):
        t0 = 2 * math.pi * k / 16; t1 = 2 * math.pi * (k + 1) / 16
        mat = PEMBE if k % 2 == 0 else KREM
        vs = []
        for (r, y) in [(8.25, CEIL + 0.1), (6.0, CEIL + 0.9), (3.0, CEIL + 2.0), (0.6, CEIL + 2.7)]:
            vs.append((r, y))
        pts = []
        for (r, y) in vs:
            pts.append([(math.cos(t0) * r, y, math.sin(t0) * r), (math.cos(t1) * r, y, math.sin(t1) * r)])
        verts = []
        for a, b in pts:
            verts += [G(*a), G(*b)]
        faces = [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(len(pts) - 1)]
        o = _obj(C, verts, faces, mat); p.add(o)
    # sivri saçak (fistolu) + ampuller
    for k in range(32):
        t = 2 * math.pi * (k + 0.5) / 32
        x, z = math.cos(t) * 8.28, math.sin(t) * 8.28
        p.box(PASTELLER[(k // 2) % len(PASTELLER)], (x, CEIL - 0.2, z), (1.62, 0.6, 0.05), yaw=-t + math.pi / 2)
        p.sphere(KREM, (x, CEIL - 0.5, z), 0.28, 10, 6, sy=0.5)
    p.ring(ALTIN, (0, CEIL + 0.1, 0), 8.3, 0.06, 64)
    p.ring(ALTIN, (0, CEIL - 0.5, 0), 8.3, 0.04, 64)
    p.cyl(ALTIN, (0, CEIL + 2.8, 0), 0.35, 0.3, 16)
    p.sphere(ALTIN, (0, CEIL + 3.15, 0), 0.32, 14, 8)
    p.cyl(BEYAZ, (0, CEIL + 3.8, 0), 0.03, 1.0, 6)
    p.box(PEMBE_K, (0.3, CEIL + 4.1, 0), (0.6, 0.35, 0.02))
    # kuğu arabaları (iç halkada, iki adet)
plat_mesh = p.bitir("PlatformMesh", plat)

lamps = []
for k in range(64):
    t = 2 * math.pi * k / 64
    lamps.append(sphere(C, LEDLER[k % 3], (math.cos(t) * 8.3, CEIL - 0.05, math.sin(t) * 8.3), 0.08, 6, 4))
for k in range(48):
    t = 2 * math.pi * k / 48
    lamps.append(sphere(C, LEDLER[(k % 2) * 3], (math.cos(t) * 4.2, CEIL + 1.55, math.sin(t) * 4.2), 0.07, 6, 4))
for k in range(16):
    t = 2 * math.pi * (k + 0.5) / 16
    for j in range(5):
        r = 7.9 - j * 1.6
        y = CEIL + 0.15 + (7.9 - r) / 7.3 * 2.45
        lamps.append(sphere(C, LED_SICAK, (math.cos(t) * r, y + 0.05, math.sin(t) * r), 0.07, 6, 4))
birlestir(C, lamps, "PlatformLights", plat)

# ============================================================== ATLAR
def at(p, c, fwd, col_body, col_saddle, col_mane, phase):
    """c: eyer altı gövde merkezi; fwd: ileri yön (birim, xz)"""
    fx, fz = fwd
    rx, rz = -fz, fx          # sağ
    yaw = math.atan2(fx, fz)
    def L(a, b, u):           # yerel (ileri a, yukarı b, sağ u) → dünya
        return (c[0] + fx * a + rx * u, c[1] + b, c[2] + fz * a + rz * u)
    p.blob(col_body, L(0, 0, 0), (1.15, 0.5, 0.42), rot=(0, yaw, 0))
    p.blob(col_body, L(0.48, 0.12, 0), (0.45, 0.55, 0.4), rot=(0.35, yaw, 0))     # göğüs
    p.blob(col_body, L(-0.5, 0.05, 0), (0.45, 0.48, 0.42), rot=(0, yaw, 0))       # sağrı
    p.blob(col_body, L(0.72, 0.5, 0), (0.3, 0.72, 0.26), rot=(-0.55, yaw, 0))     # boyun
    p.blob(col_body, L(0.98, 0.82, 0), (0.55, 0.26, 0.24), rot=(0.55, yaw, 0))    # baş
    p.blob(col_body, L(1.2, 0.68, 0), (0.24, 0.2, 0.2), rot=(0.4, yaw, 0))        # burun
    for u in (-0.08, 0.08):
        p.cyl(col_body, L(0.84, 1.05, u), 0.035, 0.18, 6, r2=0.005)               # kulak
        p.sphere(DOKUM, L(1.02, 0.86, u * 1.6), 0.035, 6, 4)                     # göz
    # yele + kuyruk
    for j in range(6):
        p.blob(col_mane, L(0.58 + j * 0.07, 0.42 + j * 0.1, 0), (0.18, 0.2, 0.12), rot=(-0.6, yaw, 0.3 * (j % 2 - 0.5)))
    p.tube(col_mane, [L(-0.7, 0.12, 0), L(-0.92, 0.0, 0), L(-1.05, -0.3, 0.03), L(-1.08, -0.55, 0.06)], 0.07)
    # bacaklar: dörtnala (ön bacaklar kalkık, arka bacaklar geride)
    for u in (-0.14, 0.14):
        p.tube(col_body, [L(0.42, -0.15, u), L(0.62, -0.38, u), L(0.55, -0.62, u)], 0.07)
        p.cyl(ALTIN, L(0.52, -0.66, u), 0.075, 0.08, 8)
        p.tube(col_body, [L(-0.45, -0.15, u), L(-0.72, -0.42, u), L(-0.98, -0.6, u)], 0.075)
        p.cyl(ALTIN, L(-1.02, -0.62, u), 0.075, 0.08, 8)
    # eyer + eyer örtüsü + üzengi + dizgin
    p.blob(col_saddle, L(0.0, 0.27, 0), (0.48, 0.1, 0.46), rot=(0, yaw, 0), sub=1)
    p.box(ALTIN, L(0.0, 0.22, 0), (0.62, 0.05, 0.5), yaw=yaw)
    p.box(col_saddle, L(0.18, 0.36, 0), (0.08, 0.14, 0.2), yaw=yaw)            # eyer kaşı
    for u in (-0.25, 0.25):
        p.rod(ALTIN, L(0.0, 0.2, u), L(0.0, -0.22, u * 1.15), 0.012)
        p.box(ALTIN, L(0.0, -0.24, u * 1.15), (0.12, 0.03, 0.06), yaw=yaw)
    p.tube(ALTIN, [L(1.12, 0.72, -0.11), L(0.75, 0.55, -0.16), L(0.35, 0.42, -0.1)], 0.012)
    p.tube(ALTIN, [L(1.12, 0.72, 0.11), L(0.75, 0.55, 0.16), L(0.35, 0.42, 0.1)], 0.012)
    p.ring(ALTIN, L(1.02, 0.8, 0), 0.15, 0.015, 16, axis='X', yaw=yaw)

GOVDE_R = [BEYAZ, KREM, BEYAZ, SEFTALI, BEYAZ, ACIK_MAVI]
horses = []
seats = []
idx = 0
for ring_r, n, h0 in ((R_OUT, 12, 1.25), (R_IN, 6, 1.35)):
    for k in range(n):
        t = 2 * math.pi * (k + (0.5 if ring_r == R_IN else 0)) / n
        px, pz = math.cos(t) * ring_r, math.sin(t) * ring_r
        fwd = (math.sin(t), -math.cos(t))        # Godot +y dönüşünde (x→−z) hareket yönü
        # direk: platformdan tavana (platformla döner)
        h = bos(C, "Horse_%02d" % idx, (px, PT, pz), parent=plat, boyut=0.4)
        with Parca(C) as q:
            q.cyl(PIRINC, (px, (PT + CEIL) / 2, pz), 0.045, CEIL - PT, 10)
            q.lathe(PIRINC, [(0.09, 0.0), (0.06, 0.06), (0.05, 0.1)], 10, c=(px, PT, pz))
            body = GOVDE_R[idx % len(GOVDE_R)]
            sad = PASTELLER[idx % len(PASTELLER)]
            mane = [ALTIN, PEMBE, LILA, TURKUAZ, SARI][idx % 5]
            at(q, (px, PT + h0, pz), fwd, body, sad, mane, k)
        q.bitir("HorseMesh_%02d" % idx, h)
        koltuk(C, "SeatAnchor_%02d" % idx, (px + fwd[0] * 0.0, PT + h0 + 0.32, pz + fwd[1] * 0.0), fwd, h)
        horses.append((h, idx, k / n))
        seats.append({"ad": "SeatAnchor_%02d" % idx, "at": idx})
        idx += 1

# kuğu arabaları (iç halka boşluklarında değil, iki ayrı açıda: platformla döner, iki kişilik)
for j, t in enumerate((math.pi * 0.25, math.pi * 1.25)):
    r = 2.6
    px, pz = math.cos(t) * r, math.sin(t) * r
    fwd = (math.sin(t), -math.cos(t))
    fx, fz = fwd; rx, rz = -fz, fx
    yaw = math.atan2(fx, fz)
    with Parca(C) as q:
        q.box(KREM, (px, PT + 0.35, pz), (1.6, 0.55, 1.0), yaw=yaw, bevel=0.2)
        q.box(PEMBE, (px, PT + 0.12, pz), (1.7, 0.2, 1.05), yaw=yaw, bevel=0.08)
        q.box(LILA, (px - fx * 0.15, PT + 0.6, pz - fz * 0.15), (0.9, 0.08, 0.85), yaw=yaw, bevel=0.03)
        q.box(KREM, (px - fx * 0.62, PT + 0.9, pz - fz * 0.62), (0.15, 0.7, 0.95), yaw=yaw, bevel=0.06)
        # kuğu boynu + başı
        q.tube(BEYAZ, [(px + fx * 0.6, PT + 0.6, pz + fz * 0.6), (px + fx * 0.95, PT + 1.1, pz + fz * 0.95), (px + fx * 0.85, PT + 1.55, pz + fz * 0.85), (px + fx * 1.05, PT + 1.7, pz + fz * 1.05)], 0.11)
        q.blob(BEYAZ, (px + fx * 1.12, PT + 1.72, pz + fz * 1.12), (0.28, 0.2, 0.18), rot=(0, yaw, 0))
        q.cyl(SARI, (px + fx * 1.32, PT + 1.7, pz + fz * 1.32), 0.06, 0.18, 8, r2=0.01, axis='X', yaw=yaw - math.pi / 2)
        for u in (-0.55, 0.55):   # kanatlar
            q.blob(BEYAZ, (px + rx * u, PT + 0.75, pz + rz * u), (1.1, 0.4, 0.12), rot=(0.2, yaw, 0))
    k_e = bos(C, "Kugu_%d" % j, (px, PT, pz), parent=plat)
    q.bitir("KuguMesh_%d" % j, k_e)
    for s, u in enumerate((-0.25, 0.25)):
        koltuk(C, "SeatAnchor_K%d_%d" % (j, s), (px + rx * u - fx * 0.15, PT + 0.66, pz + rz * u - fz * 0.15), fwd, k_e)

# ============================================================== ANİMASYON
# Carousel_Rotate: platform Godot +y etrafında 360° (Blender Z)
anim(plat, "Carousel_Rotate", [(0.0, 0.0), (TUR, 2 * math.pi)], index=GY)
# Carousel_Horses: her at 0.32 m genlikle yukarı-aşağı (TUR/3 sürede bir salınım), komşular faz kaymalı
PER = TUR / 6.0
for h, i, ph in horses:
    base = h.location.copy()
    keys = []
    steps = 12
    for s in range(steps + 1):
        tt = PER * s / steps
        z = math.sin(2 * math.pi * (tt / PER + ph * 3.0)) * 0.16
        keys.append((tt, base.z + z))
    anim(h, "Carousel_Horses", keys, prop="location", index=2, interp='BEZIER')

yol = disa_aktar(C, "carousel", kok)
blend_kaydet("carousel")
veri_yaz("carousel", {"anim": {"Carousel_Rotate": {"sure": TUR, "dongu": True}, "Carousel_Horses": {"sure": PER, "dongu": True, "genlik_m": 0.32}},
                      "koltuklar": seats + [{"ad": "SeatAnchor_K%d_%d" % (j, s)} for j in range(2) for s in range(2)]})
print("ATLI_TAMAM", yol, ISTAT)
