# HIRT LUNAPARK — 4) EK EĞLENCE ALANLARI ve DEKOR (lp_ortak.py önce çalıştırılmış olmalı)
# Her yapı ayrı GLB; köken zemin ortası, ön yüz +z. Animasyonlu olanlar: balon_demeti (Park_Decoration: süzülme).
import math, random
random.seed(99)
FY = yuvarlak_font()

def tek(ad, kur, anim_fn=None):
    sahne("LP_" + ad)
    C = koleksiyon(ad)
    kok = bos(C, ad, (0, 0, 0), boyut=1.0)
    with Parca(C) as p:
        extra = kur(p, C, kok)
    p.bitir("Static", kok)
    if anim_fn:
        anim_fn(C, kok)
    disa_aktar(C, ad, kok)
    blend_kaydet(ad)

def cizgili_tente(p, c, w, d, y, renk1, renk2, n=8, egim=0.3):
    for k in range(n):
        x = c[0] - w / 2 + (k + 0.5) * w / n
        p.box(renk1 if k % 2 == 0 else renk2, (x, y, c[2]), (w / n, 0.05, d), pitch=-egim)
    for k in range(n):
        x = c[0] - w / 2 + (k + 0.5) * w / n
        p.sphere(renk1 if k % 2 == 0 else renk2, (x, y - math.sin(egim) * d / 2 - 0.12, c[2] + d / 2 * math.cos(egim)), w / n / 2, 8, 5, sy=0.6)

def tabela(p, s, c, w, renk=PEMBE, yazi=KREM, size=0.36, yaw=0.0):
    p.box(renk, c, (w, size * 1.6, 0.1), yaw=yaw, bevel=0.06)
    off = 0.06
    p.text(yazi, s, (c[0] + math.sin(yaw) * off, c[1], c[2] + math.cos(yaw) * off), size=size, depth=0.025, font=FY, yaw=yaw)

# ------------------------------------------------------------------ pamuk şeker standı
def pamuk(p, C, k):
    p.box(PEMBE, (0, 0.55, 0), (2.4, 1.0, 1.2), bevel=0.1)
    p.box(KREM, (0, 1.08, 0), (2.5, 0.08, 1.3), bevel=0.03)
    for sx in (-1.15, 1.15):
        for sz in (-0.55, 0.55):
            p.cyl(BEYAZ, (sx, 1.75, sz), 0.04, 1.4, 8)
    cizgili_tente(p, (0, 0, 0.1), 2.8, 1.6, 2.5, PEMBE, BEYAZ, 8)
    p.cyl(CELIK, (0.4, 1.25, 0), 0.38, 0.3, 24, r2=0.45)          # makine kazanı
    p.cyl(CELIK_K, (0.4, 1.15, 0), 0.15, 0.14, 12)
    for k in range(7):                                         # çubuklu pamuk şekerler
        x = -0.9 + k * 0.16
        p.cyl(KREM, (x, 1.35, -0.3), 0.012, 0.5, 6)
        p.sphere([PEMBE, ACIK_MAVI, LILA][k % 3], (x, 1.68, -0.3), 0.14, 10, 7, sy=1.2)
    tabela(p, "PAMUK ŞEKER", (0, 2.95, 0.85), 2.4, PEMBE_K, KREM, 0.3)
    for sx in (-1.0, -0.33, 0.33, 1.0):                        # wheels
        pass

# ------------------------------------------------------------------ dondurma büfesi (çatıda dev külah)
def dondurma(p, C, k):
    p.box(ACIK_MAVI, (0, 1.3, 0), (2.6, 2.6, 2.2), bevel=0.12)
    p.box(KREM, (0, 1.15, 1.12), (2.0, 0.08, 0.35))
    p.box(CAM, (0, 1.7, 1.11), (1.9, 0.9, 0.04))
    p.box(BEYAZ, (0, 2.68, 0), (2.9, 0.18, 2.5), bevel=0.05)
    cizgili_tente(p, (0, 0, 1.45), 2.8, 0.9, 2.35, NANE, KREM, 7)
    p.lathe(AHSAP_A, [(0.02, 2.8), (0.55, 4.3), (0.6, 4.35)], 24)        # külah
    for k in range(6):
        y = 3.0 + k * 0.22
        p.ring(SEFTALI, (0, y, 0), 0.05 + (y - 2.8) / 1.5 * 0.53, 0.012, 24)
    p.sphere(PEMBE, (0, 4.6, 0), 0.62, 14, 9)
    p.sphere(KREM, (0.1, 5.05, 0.05), 0.48, 14, 9)
    p.sphere(NANE, (-0.05, 5.42, -0.02), 0.36, 12, 8)
    p.sphere(KIRMIZI, (0.0, 5.82, 0.0), 0.12, 10, 6)
    tabela(p, "DONDURMA", (0, 2.95, 1.27), 2.2, TURKUAZ, KREM, 0.3)

# ------------------------------------------------------------------ patlamış mısır arabası
def misir(p, C, k):
    p.box(KIRMIZI, (0, 0.75, 0), (1.5, 0.7, 0.9), bevel=0.05)
    for x in (-0.6, -0.2, 0.2, 0.6):
        p.box(BEYAZ, (x, 0.75, 0.46), (0.18, 0.66, 0.02))
    p.box(CAM, (0, 1.45, 0), (1.3, 0.7, 0.8))
    p.box(SARI, (0, 1.16, 0), (1.26, 0.12, 0.76))
    for i in range(30):                                       # mısır taneleri
        p.sphere(KREM if i % 3 else SARI, (random.uniform(-0.55, 0.55), random.uniform(1.25, 1.45), random.uniform(-0.3, 0.3)), 0.06, 6, 4)
    p.box(KIRMIZI, (0, 1.85, 0), (1.5, 0.1, 1.0), bevel=0.03)
    p.lathe(KIRMIZI, [(0.75, 1.9), (0.55, 2.15), (0.05, 2.3)], 4, sx=1.0, sz=0.66)
    p.sphere(SARI, (0, 2.35, 0), 0.1, 8, 6)
    for sx in (-0.6, 0.6):
        p.cyl(DOKUM, (sx, 0.32, 0.5), 0.3, 0.06, 18, axis='Z')
        p.cyl(SARI, (sx, 0.32, 0.53), 0.08, 0.04, 12, axis='Z')
    p.rod(CELIK, (-0.75, 0.9, -0.45), (-1.2, 0.95, -0.45), 0.025)
    tabela(p, "MISIR", (0, 2.05, 0.52), 1.1, SARI, KIRMIZI, 0.24)

# ------------------------------------------------------------------ oyuncakçı / hediyelik dükkânı (aynı gövde, farklı renk + vitrin)
def dukkan(baslik, renk, tente2, oyuncak):
    def kur(p, C, k):
        p.box(renk, (0, 1.7, 0), (5.0, 3.4, 3.6), bevel=0.08)
        p.box(KREM, (0, 3.5, 0), (5.3, 0.2, 3.9), bevel=0.04)
        p.box(CAM, (-0.9, 1.5, 1.81), (2.6, 1.8, 0.05))
        p.box(KREM, (-0.9, 0.55, 1.85), (2.8, 0.12, 0.2))
        p.box(AHSAP, (1.55, 1.15, 1.81), (1.0, 2.3, 0.06), bevel=0.03)
        p.sphere(PIRINC, (1.2, 1.15, 1.86), 0.05, 6, 4)
        cizgili_tente(p, (0, 0, 2.2), 5.0, 1.2, 3.05, tente2, KREM, 10)
        tabela(p, baslik, (0, 4.0, 1.7), 3.8, tente2, KREM, 0.42)
        if oyuncak:
            for i, x in enumerate((-1.9, -1.3, -0.7, -0.1, 0.4)):     # vitrinde peluş ayıcıklar
                col = [SEFTALI, PEMBE, ACIK_MAVI, SARI, LILA][i]
                p.sphere(col, (x, 0.95, 1.55), 0.22, 10, 7)
                p.sphere(col, (x, 1.3, 1.55), 0.16, 10, 7)
                p.sphere(col, (x - 0.1, 1.44, 1.55), 0.06, 6, 4)
                p.sphere(col, (x + 0.1, 1.44, 1.55), 0.06, 6, 4)
            p.lathe(KIRMIZI, [(0.3, 1.9), (0.3, 2.1), (0.02, 2.1)], 16, c=(-1.4, 0, 1.5))
            p.sphere(ACIK_MAVI, (-0.4, 2.1, 1.5), 0.22, 10, 7)
        else:
            for i, x in enumerate((-1.9, -1.2, -0.5, 0.2)):              # kartpostal standı, kupa, kar küresi
                p.box(BEYAZ, (x, 1.0, 1.55), (0.45, 0.6, 0.05))
                p.box(PASTELLER[i], (x, 1.05, 1.58), (0.38, 0.4, 0.01))
                p.cyl(PASTELLER[i + 2], (x, 1.75, 1.5), 0.12, 0.25, 12)
                p.sphere(CAM, (x, 2.15, 1.5), 0.12, 10, 7)
    return kur

# ------------------------------------------------------------------ fotoğraf alanı (kalp çerçeve)
def foto(p, C, k):
    p.box(KREM, (0, 0.1, 0), (3.2, 0.2, 1.6), bevel=0.05)
    pts = []
    for i in range(61):
        t = 2 * math.pi * i / 60
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pts.append((x * 0.085, 1.75 + y * 0.085, 0))
    p.tube(PEMBE_K, pts, 0.11, 3, cyclic=True)
    for i in range(0, 60, 3):
        p.sphere(LEDLER[(i // 3) % 3], (pts[i][0], pts[i][1], 0.1), 0.06, 6, 4)
    for sx in (-1, 1):
        p.cyl(BEYAZ, (sx * 1.2, 0.6, 0), 0.06, 1.0, 8)
    tabela(p, "HIRT LUNAPARK", (0, 0.45, 0.1), 2.2, TURKUAZ, KREM, 0.24)
    p.box(SARI, (1.0, 0.5, 0.5), (0.5, 0.05, 0.3))

# ------------------------------------------------------------------ oyun standı (3 tür)
def oyun(baslik, renk, tur):
    def kur(p, C, k):
        p.box(renk, (0, 0.55, 0.9), (3.4, 1.1, 0.5), bevel=0.05)
        p.box(KREM, (0, 1.12, 0.95), (3.5, 0.08, 0.65))
        p.box(KREM, (0, 1.6, -0.9), (3.4, 3.2, 0.12))
        for sx in (-1.7, 1.7):
            p.box(KREM, (sx, 1.6, 0), (0.12, 3.2, 1.9))
            p.cyl(BEYAZ, (sx, 1.6, 1.1), 0.06, 3.2, 8)
        cizgili_tente(p, (0, 0, 0.6), 3.6, 1.6, 3.25, renk, KREM, 8)
        tabela(p, baslik, (0, 3.55, 1.3), 3.0, renk, KREM, 0.3)
        if tur == "balon":
            for i in range(5):
                for j in range(3):
                    p.sphere(PASTELLER[(i + j) % len(PASTELLER)], (-1.2 + i * 0.6, 1.4 + j * 0.55, -0.82), 0.2, 10, 7, sy=1.2)
        elif tur == "halka":
            for i in range(4):
                for j in range(2):
                    p.cyl(PASTELLER[i + j], (-1.0 + i * 0.66, 1.3, -0.3 + j * 0.5), 0.07, 0.35, 10)
            p.box(AHSAP_A, (0, 1.12, -0.1), (3.0, 0.1, 1.2))
        else:
            p.box(TURKUAZ, (0, 0.95, 0.0), (2.8, 0.25, 1.0), bevel=0.08)
            p.box(SU, (0, 1.02, 0.0), (2.6, 0.12, 0.85))
            for i in range(5):
                x = -1.0 + i * 0.5
                p.sphere(SARI, (x, 1.12, 0.0 + (0.15 if i % 2 else -0.15)), 0.1, 8, 6)
                p.sphere(SARI, (x + 0.08, 1.2, 0.0 + (0.15 if i % 2 else -0.15)), 0.06, 8, 5)
        for i in range(6):                                   # asılı ödül peluşlar
            col = PASTELLER[i % len(PASTELLER)]
            p.sphere(col, (-1.45 + i * 0.58, 2.65, 0.5), 0.15, 8, 6)
            p.sphere(col, (-1.45 + i * 0.58, 2.9, 0.5), 0.11, 8, 6)
    return kur

# ------------------------------------------------------------------ dekor
def balon(p, C, k):
    p.cyl(KREM, (0, 0.1, 0), 0.25, 0.2, 12)
def balon_anim(C, k):
    e = bos(C, "Balloons", (0, 0.2, 0), parent=k)
    with Parca(C) as q:
        for i in range(7):
            a = 2 * math.pi * i / 7
            top = (math.cos(a) * 0.35, 2.6 + (i % 3) * 0.25, math.sin(a) * 0.35)
            q.tube(BEYAZ, [(0, 0.2, 0), (top[0] * 0.6, 1.4, top[2] * 0.6), (top[0], top[1] - 0.3, top[2])], 0.006)
            q.sphere(PASTELLER[i % len(PASTELLER)], top, 0.28, 12, 8, sy=1.18)
        q.sphere(PEMBE_K, (0, 3.35, 0), 0.32, 12, 8, sy=1.18)
        q.tube(BEYAZ, [(0, 0.2, 0), (0, 3.0, 0)], 0.006)
    q.bitir("BalloonMesh", e)
    anim(e, "Park_Decoration", [(0.0, 0.0), (1.5, 0.05), (3.0, 0.0), (4.5, -0.05), (6.0, 0.0)], index=GX, interp='BEZIER')

def bank(p, C, k):
    for sx in (-0.85, 0.85):
        p.box(DOKUM, (sx, 0.22, 0), (0.08, 0.44, 0.6))
        p.box(DOKUM, (sx, 0.65, -0.26), (0.08, 0.5, 0.06), pitch=0.12)
        p.tube(DOKUM, [(sx, 0.44, 0.28), (sx, 0.6, 0.3), (sx, 0.62, 0.15)], 0.025)
    for k2, z in enumerate((-0.2, 0.0, 0.2)):
        p.box(PASTELLER[k2 * 2], (0, 0.46, z), (1.9, 0.05, 0.16), bevel=0.02)
    for k2, y in enumerate((0.62, 0.8)):
        p.box(PASTELLER[k2 * 2 + 1], (0, y, -0.28), (1.9, 0.14, 0.04), pitch=0.12, bevel=0.015)

def cop(p, C, k):
    p.lathe(TURKUAZ, [(0.22, 0.0), (0.26, 0.05), (0.27, 0.85), (0.29, 0.9)], 20)
    p.lathe(KREM, [(0.3, 0.9), (0.3, 0.98), (0.18, 1.05), (0.0, 1.07)], 20)
    p.ring(ALTIN, (0, 0.6, 0), 0.275, 0.015, 24)
    p.box(DOKUM, (0, 0.9, 0.29), (0.25, 0.08, 0.02))

def saksi(p, C, k):
    p.lathe(SEFTALI, [(0.45, 0.0), (0.55, 0.05), (0.62, 0.55), (0.66, 0.6)], 24)
    p.cyl(TOPRAK, (0, 0.57, 0), 0.6, 0.04, 24)
    p.sphere(YAPRAK, (0, 0.75, 0), 0.5, 12, 7, sy=0.55)
    for i in range(14):
        a = 2 * math.pi * i / 14; r = random.uniform(0.15, 0.5)
        c = (math.cos(a) * r, 0.88 + random.uniform(0, 0.15), math.sin(a) * r)
        col = [PEMBE, SARI, LILA, KREM, KIRMIZI][i % 5]
        for j in range(5):
            b = 2 * math.pi * j / 5
            p.sphere(col, (c[0] + math.cos(b) * 0.05, c[1], c[2] + math.sin(b) * 0.05), 0.04, 6, 4)
        p.sphere(SARI, (c[0], c[1] + 0.02, c[2]), 0.025, 6, 4)

def palmiye(p, C, k):
    pts = [(0, 0, 0)]
    for i in range(1, 13):
        t = i / 12
        pts.append((0.6 * t * t, 6.0 * t, 0.2 * t * t))
    for i in range(12):
        a, b = Vector(pts[i]), Vector(pts[i + 1])
        p.cyl(GOVDE, tuple((a + b) / 2), 0.2 - i * 0.008, (b - a).length + 0.05, 10, r2=0.22 - i * 0.008)
    top = Vector(pts[-1])
    for i in range(9):
        a = 2 * math.pi * i / 9
        d = Vector((math.cos(a), 0, math.sin(a)))
        leaf = [tuple(top + d * (3.0 * t) + Vector((0, 0.7 * math.sin(math.pi * t * 0.8) - 1.2 * t * t, 0))) for t in [j / 8 for j in range(9)]]
        p.tube(YAPRAK if i % 2 else YAPRAK_K, leaf, 0.05)
        for j in range(1, 8):
            t = j / 8
            c = Vector(leaf[j])
            side = d.cross(Vector((0, 1, 0))).normalized()
            for s in (-1, 1):
                p.rod(YAPRAK if i % 2 else YAPRAK_K, tuple(c), tuple(c + side * s * (0.55 * (1 - abs(t - 0.4))) + Vector((0, -0.25, 0))), 0.04, 4)
    for i in range(3):
        a = 2 * math.pi * i / 3
        p.sphere(AHSAP, (top.x + math.cos(a) * 0.22, top.y - 0.25, top.z + math.sin(a) * 0.22), 0.13, 8, 6)
    p.cyl(KREM, (0, 0.1, 0), 0.75, 0.2, 20)
    p.cyl(TOPRAK, (0, 0.21, 0), 0.65, 0.03, 20)

def lamba(p, C, k):
    p.lathe(DOKUM, [(0.28, 0.0), (0.22, 0.3), (0.12, 0.5), (0.08, 0.8)], 16)
    p.cyl(DOKUM, (0, 2.3, 0), 0.06, 3.1, 10)
    p.ring(ALTIN, (0, 1.1, 0), 0.075, 0.02, 16)
    for a in range(3):
        t = 2 * math.pi * a / 3
        p.tube(DOKUM, [(0, 3.6, 0), (math.cos(t) * 0.3, 3.75, math.sin(t) * 0.3), (math.cos(t) * 0.5, 3.6, math.sin(t) * 0.5)], 0.03)
        p.sphere(LED_SICAK, (math.cos(t) * 0.5, 3.45, math.sin(t) * 0.5), 0.17, 10, 7)
        p.cyl(DOKUM, (math.cos(t) * 0.5, 3.64, math.sin(t) * 0.5), 0.08, 0.08, 10)
    p.sphere(LED_SICAK, (0, 4.0, 0), 0.2, 10, 7)
    p.lathe(DOKUM, [(0.12, 4.18), (0.06, 4.3), (0.0, 4.42)], 10)

def cesme(p, C, k):
    p.lathe(KREM, [(3.2, 0.0), (3.3, 0.1), (3.3, 0.55), (3.0, 0.6), (3.0, 0.2)], 48)
    p.cyl(SU, (0, 0.45, 0), 3.0, 0.08, 48)
    p.cyl(TURKUAZ, (0, 0.15, 0), 2.98, 0.1, 48)
    p.lathe(KREM, [(0.6, 0.0), (0.35, 0.8), (0.3, 1.4), (1.3, 1.6), (1.35, 1.75), (0.3, 1.75), (0.22, 2.4), (0.7, 2.55), (0.72, 2.65), (0.2, 2.65), (0.1, 3.0)], 32)
    p.cyl(SU, (0, 1.68, 0), 1.25, 0.06, 32)
    p.cyl(SU, (0, 2.6, 0), 0.65, 0.05, 24)
    for i in range(12):                                  # su yayları (saydam)
        a = 2 * math.pi * i / 12
        pts = [(math.cos(a) * r, 2.9 + 0.6 * math.sin(math.pi * r / 1.4) - r * 0.9, math.sin(a) * r) for r in [j * 0.2 for j in range(8)]]
        p.tube(SU, pts, 0.03)
    for i in range(16):
        a = 2 * math.pi * i / 16
        p.sphere(LEDLER[i % 3], (math.cos(a) * 3.15, 0.62, math.sin(a) * 3.15), 0.07, 6, 4)

def kafe(p, C, k):
    p.box(KREM, (0, 1.5, 0), (4.0, 3.0, 3.0), bevel=0.08)
    p.box(SEFTALI, (0, 1.5, 0), (4.05, 0.6, 3.05))
    p.box(CAM, (0, 1.8, 1.51), (3.2, 1.2, 0.04))
    p.box(AHSAP, (0, 1.1, 1.62), (3.6, 0.1, 0.4))
    cizgili_tente(p, (0, 0, 1.95), 4.2, 1.2, 2.85, TURKUAZ, KREM, 10)
    tabela(p, "DENİZ KAFE", (0, 3.4, 1.4), 3.0, TURKUAZ, KREM, 0.36)
    for i, (x, z) in enumerate(((-3.2, 4.0), (0.0, 4.6), (3.2, 4.0))):   # masalar + şemsiyeler + sandalyeler
        p.cyl(BEYAZ, (x, 0.74, z), 0.45, 0.04, 20)
        p.cyl(DOKUM, (x, 0.37, z), 0.04, 0.72, 8)
        p.cyl(BEYAZ, (x, 1.4, z), 0.03, 2.8, 6)
        for s in range(8):
            a0 = 2 * math.pi * s / 8; a1 = 2 * math.pi * (s + 1) / 8
            verts = [G(x, 2.8, z), G(x + math.cos(a0) * 1.4, 2.35, z + math.sin(a0) * 1.4), G(x + math.cos(a1) * 1.4, 2.35, z + math.sin(a1) * 1.4)]
            p.add(_obj(C, verts, [(0, 1, 2)], [PEMBE, TURKUAZ, SARI][i] if s % 2 == 0 else KREM))
        for s in range(3):
            a = 2 * math.pi * s / 3 + 0.4
            cx, cz = x + math.cos(a) * 0.85, z + math.sin(a) * 0.85
            p.box(PASTELLER[(i + s) % len(PASTELLER)], (cx, 0.45, cz), (0.42, 0.05, 0.42), yaw=-a)
            p.box(PASTELLER[(i + s) % len(PASTELLER)], (cx + math.cos(a) * 0.2, 0.72, cz + math.sin(a) * 0.2), (0.42, 0.5, 0.04), yaw=-a + math.pi / 2)
            for u in (-0.17, 0.17):
                for v in (-0.17, 0.17):
                    p.cyl(DOKUM, (cx + u, 0.22, cz + v), 0.015, 0.44, 5)

tek("pamuk_seker", pamuk)
tek("dondurma", dondurma)
tek("misir_arabasi", misir)
tek("oyuncakci", dukkan("OYUNCAKÇI", LILA, PEMBE, True))
tek("hediyelik", dukkan("HEDİYELİK", NANE, TURKUAZ, False))
tek("foto_alani", foto)
tek("oyun_balon", oyun("BALON PATLAT", PEMBE, "balon"))
tek("oyun_halka", oyun("HALKA AT", TURKUAZ, "halka"))
tek("oyun_ordek", oyun("ÖRDEK YAKALA", SARI, "ordek"))
tek("balon_demeti", balon, balon_anim)
tek("bank", bank)
tek("cop_kutusu", cop)
tek("saksi", saksi)
tek("palmiye", palmiye)
tek("lamba", lamba)
tek("cesme", cesme)
tek("kafe", kafe)
print("STAND_TAMAM", ISTAT)
