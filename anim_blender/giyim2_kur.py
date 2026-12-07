# HIRT v0.99.0 — Giyim dükkânı: 4 özel tasarım ceket + 6 ülke forması (Blender 5.x). giyim_kur.py yardımcıları.
#   ust_varsity    kolej ceketi: yün gövde, deri kollar, çizgili ribanalı yaka/manşet/etek, çıtçıtlar, göğüste "H" yaması
#   ust_saten      işlemeli saten ceket: parlak saten, sırtta işleme motif (ince belli çay bardağı + buhar + lale dalları),
#                  kollarda işleme bant, ribanalı yaka/manşet
#   ust_ruzgarlik  renk bloklu rüzgarlık: çapraz üç renk panel, yakada katlanmış kapüşon, reflektif şeritler, göğüs cebi
#   ust_pilot      kürk yakalı pilot ceketi: deri gövde, geniş koyun postu yaka/manşet/etek kenarı, yaka kayışları, çapraz fermuar
#   forma_<ülke>   ülke formaları (arma ve marka logosu yok): göğüste bayrak renklerinde arma, sırtta 10 numara
#                  tr (kırmızı, ay-yıldız arma) | br (sarı-yeşil) | ar (açık mavi-beyaz dikey çizgi) | de (beyaz, siyah-kırmızı-altın göğüs bandı)
#                  fr (lacivert, üç renk yaka) | it (azzurro mavi, üç renk yaka)
import os, math, random
_HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else os.path.expanduser("~/Downloads/HIRT_cakal3")
_G1 = os.path.join(_HERE, "giyim_kur.py")
_g1 = open(_G1, encoding="utf-8").read()
_g1 = _g1[:_g1.index("for fn in (ust_kot_ceket")]
_g1 = _g1.replace('SC_NAME = "HIRT_giyim"', 'SC_NAME = "HIRT_giyim2"')
exec(compile(_g1, _G1, "exec"), globals())
OUT = os.path.join(os.path.expanduser("~"), "Downloads", "HIRT_giyim", "out2")
os.makedirs(OUT, exist_ok=True)
random.seed(99)
UCUNCU = M("ucuncu", (0.9, 0.7, 0.1), 0.6)
SATEN = M("saten", (0.08, 0.1, 0.25), 0.18)
ISLEME = M("isleme", (0.9, 0.75, 0.3), 0.5)
ISLEME2 = M("isleme2", (0.8, 0.15, 0.15), 0.5)
KURK = M("kurk", (0.85, 0.78, 0.65), 0.95)
REFLEKTIF = M("reflektif", (0.85, 0.85, 0.85), 0.2, 0.6)

def rib(c, mat, mat2, y0, y1, r, stripes=True, zs=0.69):
    """ribanalı bant (iki şeritli)"""
    lathe(c, mat, [(r - 0.002, y0), (r + 0.004, (y0 + y1) * 0.5), (r - 0.001, y1)], 44,
          lambda i, th: 1.0 + 0.018 * (1 if math.cos(th * 30) > 0 else 0), 1.0, zs)
    if stripes and mat2 is not None:
        for f in (0.35, 0.65):
            yy = y0 + (y1 - y0) * f
            lathe(c, mat2, [(r + 0.004, yy - 0.003), (r + 0.006, yy), (r + 0.004, yy + 0.003)], 44, None, 1.0, zs)

def back_patch(c, mat, x, y, w, h, off, depth=0.0035):
    """sırta yapışık düz yama (z negatif yüz)"""
    z = -zf(y, x, off)
    box(c, mat, (x, y, z - depth * 0.5), (w, h, depth), yaw=-math.atan2(x, 0.3) * 0.5)

def back_line(c, mat, pts, off, r=0.0025):
    tube(c, mat, [(x, y, -zf(y, x, off) - 0.003) for (x, y) in pts], r, 1)

# ------------------------------------------------------------------------------------------- 4 ÖZEL CEKET
def ust_varsity():
    c = coll_new("g"); off = 0.022
    torso_shell(c, ANA, -0.06, 0.55, off, ripple=lambda i, th: 1.0 + 0.004 * math.sin(th * 5 + i))
    rib(c, IKINCI, DETAY, -0.1, -0.055, body_r(-0.08) + off)
    shoulders(c, DETAY, 0.078)                                   # deri omuz (kol rengi)
    lathe(c, IKINCI, [(0.082, 0.53), (0.098, 0.548), (0.09, 0.575)], 32, lambda i, th: 1.0 + 0.02 * (1 if math.cos(th * 30) > 0 else 0), 1.0, 0.86, (0, 0, -0.008))
    for k in range(2):
        lathe(c, DETAY, [(0.093 + k * 0.002, 0.552 + k * 0.009), (0.096 + k * 0.002, 0.555 + k * 0.009), (0.093 + k * 0.002, 0.558 + k * 0.009)], 32, None, 1.0, 0.86, (0, 0, -0.008))
    for y in (0.47, 0.37, 0.27, 0.17, 0.07, -0.03):              # çıtçıtlar
        cyl(c, METAL_G, (0.0, y, zf(y, 0, off) + 0.004), 0.007, 0.005, 14, axis='Z')
    tube(c, IKINCI, [(0.0, -0.06, zf(-0.06, 0, off) + 0.002), (0.0, 0.53, zf(0.5, 0, off) + 0.002)], 0.0035, 1)
    # göğüste "H" yaması (keçe, kenarı çift renk) — sol göğüs
    x0, y0 = 0.085, 0.36
    z0 = zf(y0, x0, off) + 0.004
    ya = math.atan2(x0, 0.3) * 0.55
    for (dx, dy, w, h) in ((-0.016, 0.0, 0.012, 0.06), (0.016, 0.0, 0.012, 0.06), (0.0, 0.0, 0.026, 0.011)):
        box(c, DETAY, (x0 + dx, y0 + dy, z0 + 0.003), (w + 0.006, h + 0.006, 0.004), yaw=ya)
        box(c, UCUNCU, (x0 + dx, y0 + dy, z0 + 0.005), (w, h, 0.004), yaw=ya)
    # cepler: deri biyeli dikey kesik
    for sx in (-1, 1):
        x = sx * 0.11
        box(c, DETAY, (x, 0.0, zf(0.0, x, off) + 0.003), (0.014, 0.1, 0.006), yaw=sx * 0.55, bevel=0.002)
    # sırtta büyük kavisli yama (yazısız şerit + yıldız)
    back_patch(c, DETAY, 0.0, 0.36, 0.2, 0.04, off)
    back_patch(c, UCUNCU, 0.0, 0.36, 0.19, 0.03, off, 0.005)
    for k in range(5):
        a = math.radians(90 + k * 72)
        back_patch(c, UCUNCU, math.cos(a) * 0.022, 0.22 + math.sin(a) * 0.022, 0.016, 0.016, off)
    export(c, "ust_varsity_govde")
    c = coll_new("g"); sleeve_up(c, DETAY, 0.078, 0.07); export(c, "ust_varsity_kolu")
    c = coll_new("g")
    sleeve_low(c, DETAY, 0.07, 0.062, -0.235)
    lathe(c, IKINCI, [(0.06, -0.232), (0.066, -0.245), (0.065, -0.27), (0.06, -0.28)], 28, lambda i, th: 1.0 + 0.03 * (1 if math.cos(th * 14) > 0 else 0))
    for yy in (-0.248, -0.262):
        lathe(c, IKINCI if False else UCUNCU, [(0.067, yy - 0.002), (0.069, yy), (0.067, yy + 0.002)], 28)
    export(c, "ust_varsity_kola")

def ust_saten():
    c = coll_new("g"); off = 0.02
    torso_shell(c, SATEN, -0.07, 0.55, off, ripple=lambda i, th: 1.0 + 0.01 * math.sin(th * 4 + i * 0.7))
    rib(c, IKINCI, ISLEME, -0.11, -0.065, body_r(-0.09) + off)
    shoulders(c, SATEN, 0.077)
    lathe(c, IKINCI, [(0.082, 0.53), (0.097, 0.548), (0.088, 0.572)], 32, lambda i, th: 1.0 + 0.02 * (1 if math.cos(th * 30) > 0 else 0), 1.0, 0.86, (0, 0, -0.008))
    tube(c, METAL_G, [(0.0, -0.07, zf(-0.07, 0, off) + 0.003), (0.0, 0.53, zf(0.5, 0, off) + 0.003)], 0.0028, 1)
    # göğüs: küçük lale işlemesi (sol)
    x0, y0 = 0.085, 0.37
    z0 = zf(y0, x0, off) + 0.003
    tube(c, ISLEME2, [(x0, y0 - 0.03, z0), (x0 + 0.002, y0, z0 + 0.001)], 0.002, 1)
    for a in (-0.5, 0.0, 0.5):
        blob(c, ISLEME2, (x0 + math.sin(a) * 0.008, y0 + 0.008 + math.cos(a) * 0.004, z0 + 0.002), (0.005, 0.01, 0.003), (0, 0, -a), 1)
    # SIRT İŞLEMESİ: ince belli çay bardağı + tabak + buhar + iki yanda lale dalları
    yb = 0.26
    prof = []
    for k in range(13):
        t = k / 12.0
        y = yb - 0.06 + t * 0.12
        w = 0.026 - 0.012 * math.sin(t * math.pi) * 0.9 + 0.006 * t     # belli bardak silueti
        prof.append((y, w))
    for k in range(len(prof) - 1):
        (y0_, w0), (y1_, w1) = prof[k], prof[k + 1]
        back_patch(c, ISLEME, 0.0, (y0_ + y1_) * 0.5, (w0 + w1), (y1_ - y0_) + 0.001, off, 0.003)
        back_patch(c, ISLEME2, 0.0, (y0_ + y1_) * 0.5, (w0 + w1) * 0.72, (y1_ - y0_) + 0.001, off, 0.0042) if k < 8 else None   # çay
    back_patch(c, ISLEME, 0.0, yb - 0.068, 0.08, 0.008, off, 0.0035)          # tabak
    for sx in (-1, 0, 1):                                                       # buhar kıvrımları
        pts = [(sx * 0.012 + 0.006 * math.sin(k * 0.9), yb + 0.07 + k * 0.012) for k in range(6)]
        back_line(c, DETAY, pts, off, 0.0022)
    for sx in (-1, 1):                                                          # lale dalları
        stem = [(sx * (0.045 + 0.02 * t), yb - 0.06 + 0.11 * t) for t in (0.0, 0.33, 0.66, 1.0)]
        back_line(c, ISLEME, stem, off, 0.0022)
        tx, ty = stem[-1]
        for a in (-0.45, 0.0, 0.45):
            back_patch(c, ISLEME2, tx + math.sin(a) * 0.01, ty + 0.012, 0.012, 0.022, off, 0.004)
        back_patch(c, ISLEME, stem[1][0] + sx * 0.012, stem[1][1], 0.02, 0.008, off, 0.0035)   # yaprak
    export(c, "ust_saten_govde")
    c = coll_new("g")
    sleeve_up(c, SATEN, 0.078, 0.07, ripple=lambda i, th: 1.0 + 0.012 * math.sin(th * 3 + i))
    for yy in (-0.06, -0.075):
        lathe(c, ISLEME, [(0.0785, yy - 0.003), (0.081, yy), (0.0785, yy + 0.003)], 24)
    export(c, "ust_saten_kolu")
    c = coll_new("g"); sleeve_low(c, SATEN, 0.07, 0.062, -0.235, IKINCI, 0.04); export(c, "ust_saten_kola")

def ust_ruzgarlik():
    c = coll_new("g"); off = 0.024
    torso_shell(c, ANA, -0.1, 0.55, off, ripple=lambda i, th: 1.0 + 0.012 * math.sin(th * 4 + i * 0.9))
    # çapraz renk panelleri: göğüste ikinci renk bant, altta üçüncü renk köşe
    for k in range(18):
        t = k / 17.0
        x = -0.17 + 0.34 * t
        y = 0.28 + 0.14 * t
        for dy in (-0.03, 0.0, 0.03):
            yy = y + dy
            if body_r(yy) + off > abs(x) + 0.01:
                box(c, IKINCI, (x, yy, zf(yy, x, off) + 0.0015), (0.022, 0.032, 0.002), yaw=math.atan2(x, 0.18) * 0.9)
    for k in range(10):
        for j in range(4):
            x = -0.17 + k * 0.02; y = -0.09 + j * 0.03
            if x < 0.02 - (y + 0.09) * 1.2 and body_r(y) + off > abs(x) + 0.01:
                box(c, UCUNCU, (x, y, zf(y, x, off) + 0.0015), (0.021, 0.031, 0.002), yaw=math.atan2(x, 0.18) * 0.9)
    shoulders(c, ANA, 0.078)
    # reflektif şeritler (göğüs ve sırt)
    lathe(c, REFLEKTIF, [(body_r(0.15) + off + 0.001, 0.145), (body_r(0.15) + off + 0.002, 0.15), (body_r(0.15) + off + 0.001, 0.155)], 44, None, 1.0, 0.69)
    # yaka: katlanmış kapüşon rulosu + fermuar
    lathe(c, ANA, [(0.085, 0.53), (0.1, 0.55), (0.097, 0.58), (0.085, 0.59)], 32, None, 1.0, 0.86, (0, 0, -0.008))
    tube(c, METAL_G, [(0.0, -0.1, zf(-0.1, 0, off) + 0.004), (0.0, 0.57, zf(0.5, 0, off) + 0.012)], 0.003, 1)
    box(c, DETAY, (0.004, 0.55, zf(0.5, 0, off) + 0.018), (0.01, 0.03, 0.005), bevel=0.002)
    # göğüs cebi (fermuarlı, dikey)
    tube(c, METAL_G, [(-0.08, 0.3, zf(0.3, -0.08, off) + 0.004), (-0.075, 0.4, zf(0.4, -0.075, off) + 0.004)], 0.0022, 1)
    # etek büzgü kordonu
    lathe(c, DETAY, [(body_r(-0.095) + off + 0.001, -0.1), (body_r(-0.095) + off + 0.003, -0.095), (body_r(-0.095) + off + 0.001, -0.09)], 44, None, 1.0, 0.69)
    for sx in (-1, 1):
        tube(c, DETAY, [(sx * 0.12, -0.095, zf(-0.095, sx * 0.12, off) + 0.004), (sx * 0.125, -0.14, zf(-0.1, sx * 0.12, off) + 0.006)], 0.002, 1)
        blob(c, METAL_G, (sx * 0.125, -0.145, zf(-0.1, sx * 0.12, off) + 0.006), (0.004, 0.007, 0.004), (0, 0, 0), 1)
    export(c, "ust_ruzgarlik_govde")
    c = coll_new("g")
    sleeve_up(c, IKINCI, 0.08, 0.072, ripple=lambda i, th: 1.0 + 0.016 * math.sin(th * 3 + i))
    lathe(c, REFLEKTIF, [(0.0805, -0.12), (0.082, -0.125), (0.0805, -0.13)], 24)
    export(c, "ust_ruzgarlik_kolu")
    c = coll_new("g"); sleeve_low(c, ANA, 0.072, 0.064, -0.245, DETAY, 0.025, ripple=lambda i, th: 1.0 + 0.016 * math.sin(th * 3 + i)); export(c, "ust_ruzgarlik_kola")

def ust_pilot():
    c = coll_new("g"); off = 0.026
    torso_shell(c, DERI_G, -0.07, 0.55, off, ripple=lambda i, th: 1.0 + 0.008 * math.sin(th * 3 + i * 1.3))
    # etek kenarında post
    lathe(c, KURK, [(body_r(-0.08) + off - 0.002, -0.105), (body_r(-0.08) + off + 0.008, -0.088), (body_r(-0.06) + off + 0.004, -0.065)], 44,
          lambda i, th: 1.0 + 0.012 * math.sin(th * 23 + i), 1.0, 0.69)
    shoulders(c, DERI_G, 0.08)
    # geniş post yaka: omuzlara yayılan şal yaka
    for sx in (-1, 1):
        vs = []
        pts = [(0.02, 0.57), (0.11, 0.56), (0.17, 0.5), (0.14, 0.42), (0.08, 0.36), (0.03, 0.38)]
        for (x, y) in pts:
            vs.append(G(sx * x, y, zf(y, x, off) + 0.016))
        for (x, y) in pts:
            vs.append(G(sx * x, y, zf(y, x, off) + 0.002))
        n = len(pts)
        faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(k, (k + 1) % n, (k + 1) % n + n, k + n) for k in range(n)]
        o = _obj(c, vs, faces, KURK)
        md = o.modifiers.new("ss", 'SUBSURF'); md.levels = 1
        # yaka kayışı + toka
        box(c, DERI_G, (sx * 0.06, 0.53, zf(0.53, sx * 0.06, off) + 0.02), (0.05, 0.012, 0.005), roll=sx * 0.3)
        box(c, METAL_G, (sx * 0.085, 0.522, zf(0.522, sx * 0.085, off) + 0.022), (0.012, 0.014, 0.004), roll=sx * 0.3, bevel=0.001)
    # arkada post yaka
    pts = []
    for k in range(13):
        a = math.radians(-120 + k * 20)
        pts.append((math.sin(a) * 0.1, 0.57, -math.cos(a) * 0.085 - 0.012))
    tube(c, KURK, pts, 0.026, 3)
    # çapraz fermuar + panel dikişleri
    zp = [(-0.06 + 0.12 * t, -0.07 + 0.43 * t, zf(-0.07 + 0.43 * t, -0.06 + 0.12 * t, off) + 0.004) for t in [k / 12.0 for k in range(13)]]
    tube(c, METAL_G, zp, 0.0026, 1)
    for sx in (-1, 1):
        for k in range(12):
            y = -0.06 + k * 0.045
            box(c, KURK, (sx * 0.13, y, zf(y, sx * 0.13, off) + 0.0015), (0.003, 0.03, 0.002), yaw=sx * 0.6)   # açık renk dikiş
        box(c, DERI_G, (sx * 0.1, 0.02, zf(0.02, sx * 0.1, off) + 0.006), (0.075, 0.022, 0.009), yaw=sx * 0.5, bevel=0.003)  # cep kapağı
        blob(c, METAL_G, (sx * 0.1, 0.02, zf(0.02, sx * 0.1, off) + 0.012), (0.005, 0.005, 0.003), (0, 0, 0), 1)
    export(c, "ust_pilot_govde")
    c = coll_new("g"); sleeve_up(c, DERI_G, 0.082, 0.074, ripple=lambda i, th: 1.0 + 0.01 * math.sin(th * 3 + i)); export(c, "ust_pilot_kolu")
    c = coll_new("g")
    sleeve_low(c, DERI_G, 0.074, 0.066, -0.225)
    lathe(c, KURK, [(0.064, -0.215), (0.078, -0.23), (0.076, -0.255), (0.064, -0.265)], 28, lambda i, th: 1.0 + 0.03 * math.sin(th * 19))
    export(c, "ust_pilot_kola")

# ------------------------------------------------------------------------------------------- ÜLKE FORMALARI
B1 = M("bayrak1", (0.8, 0.05, 0.08), 0.6)
B2 = M("bayrak2", (0.95, 0.95, 0.95), 0.6)
B3 = M("bayrak3", (0.95, 0.75, 0.1), 0.6)
NUM = M("numara", (0.95, 0.95, 0.95), 0.5)

DIGITS = {   # 7 segment: a üst, b sağ üst, c sağ alt, d alt, e sol alt, f sol üst, g orta
    "1": "bc", "0": "abcdef",
}
def number(c, mat, txt, x0, y0, off, h=0.1, w=0.05, front=False):
    t = 0.012
    for i, ch in enumerate(txt):
        cx = x0 + (i - (len(txt) - 1) * 0.5) * (w + 0.022)
        seg = DIGITS[ch]
        S = {"a": (0, h * 0.5, w, t), "d": (0, -h * 0.5, w, t), "g": (0, 0, w, t),
             "b": (w * 0.5, h * 0.25, t, h * 0.5), "c": (w * 0.5, -h * 0.25, t, h * 0.5),
             "e": (-w * 0.5, -h * 0.25, t, h * 0.5), "f": (-w * 0.5, h * 0.25, t, h * 0.5)}
        for s in seg:
            dx, dy, sw, sh = S[s]
            if front:
                z = zf(y0 + dy, cx + dx, off) + 0.002
                box(c, mat, (cx + dx, y0 + dy, z), (sw, sh, 0.003), yaw=math.atan2(cx + dx, 0.3) * 0.5)
            else:   # sırtta arkadan bakan için ayna: x eksenini çevir
                back_patch(c, mat, -(cx + dx), y0 + dy, sw, sh, off, 0.003)

def crest(c, kind, x0, y0, off):
    """göğüste küçük arma: bayrak renklerinde kalkan (federasyon arması değil)"""
    z0 = zf(y0, x0, off) + 0.0025
    ya = math.atan2(x0, 0.3) * 0.55
    def p(dx, dy, w, h, mat, dz=0.0):
        box(c, mat, (x0 + dx, y0 + dy, z0 + dz), (w, h, 0.003), yaw=ya)
    p(0, 0, 0.036, 0.042, B2)
    if kind == "tr":
        p(0, 0, 0.032, 0.038, B1, 0.0015)
        blob(c, B2, (x0 - 0.002, y0, z0 + 0.0035), (0.0085, 0.0085, 0.0012), (0, ya, 0), 2)
        blob(c, B1, (x0 + 0.0012, y0, z0 + 0.0045), (0.0068, 0.0068, 0.0012), (0, ya, 0), 2)
        for k in range(5):
            a = math.radians(90 + k * 72)
            blob(c, B2, (x0 + 0.0085 + math.cos(a) * 0.0022, y0 + math.sin(a) * 0.0022, z0 + 0.0045), (0.0016, 0.0016, 0.001), (0, ya, 0), 1)
    elif kind in ("fr", "it"):
        for i, m in enumerate((B1, B2, B3)):
            p(-0.0115 + i * 0.0115, 0, 0.011, 0.036, m, 0.0015)
    elif kind == "de":
        for i, m in enumerate((B1, B2, B3)):
            p(0, 0.012 - i * 0.012, 0.032, 0.011, m, 0.0015)
    elif kind == "br":
        p(0, 0, 0.032, 0.038, B1, 0.0015)
        box(c, B3, (x0, y0, z0 + 0.003), (0.018, 0.018, 0.002), yaw=ya, roll=math.pi / 4)
        blob(c, B2, (x0, y0, z0 + 0.0045), (0.0055, 0.0055, 0.001), (0, ya, 0), 2)
    elif kind == "ar":
        for i, m in enumerate((B1, B2, B1)):
            p(0, 0.012 - i * 0.012, 0.032, 0.011, m, 0.0015)
        blob(c, B3, (x0, y0, z0 + 0.004), (0.004, 0.004, 0.001), (0, ya, 0), 1)

def forma(code, pattern, collar):
    c = coll_new("f"); off = 0.012
    torso_shell(c, ANA, -0.1, 0.55, off)
    if pattern == "dikey":
        for k in range(-4, 5):
            if k % 2 == 0:
                continue
            x = k * 0.03
            for j in range(16):
                y = -0.09 + j * 0.036
                if body_r(y) + off < abs(x) + 0.015:
                    continue
                for sgn in (1, -1):
                    box(c, IKINCI, (x, y, sgn * (zf(y, x, off) + 0.0012)), (0.03, 0.037, 0.002), yaw=sgn * math.atan2(x, 0.18) * 0.9)
    elif pattern == "bant":
        for i, m in enumerate((B1, B2, B3)):
            y = 0.33 - i * 0.022
            lathe(c, m, [(body_r(y) + off + 0.0008, y - 0.011), (body_r(y) + off + 0.0016, y), (body_r(y) + off + 0.0008, y + 0.011)], 44, None, 1.0, 0.69)
    elif pattern == "yan":
        for sx in (-1, 1):
            for j in range(16):
                y = -0.09 + j * 0.036
                x = sx * (body_r(y) + off - 0.006)
                box(c, IKINCI, (x, y, 0.0), (0.012, 0.037, 0.06), bevel=0.002)
    shoulders(c, ANA, 0.072)
    if collar == "v":
        for sx in (-1, 1):
            tube(c, DETAY, [(sx * 0.07, 0.548, zf(0.548, sx * 0.07, off) + 0.004), (sx * 0.035, 0.5, zf(0.5, sx * 0.035, off) + 0.004), (0.0, 0.47, zf(0.47, 0, off) + 0.004)], 0.005, 1)
        collar_ring(c, DETAY, 0.552, 0.078, 0.012, 0.008)
    elif collar == "polo3":   # üç renkli polo yaka
        collar_ring(c, DETAY, 0.548, 0.08, 0.026, 0.012)
        for sx in (-1, 1):
            box(c, DETAY, (sx * 0.048, 0.537, zf(0.537, sx * 0.048, off) + 0.011), (0.055, 0.01, 0.04), yaw=sx * 0.55, pitch=-0.9, roll=sx * 0.4, bevel=0.002)
            for i, m in enumerate((B1, B2, B3)):
                box(c, m, (sx * 0.048, 0.531 - i * 0.004, zf(0.53, sx * 0.048, off) + 0.015), (0.055, 0.003, 0.003), yaw=sx * 0.55, pitch=-0.9, roll=sx * 0.4)
        placket(c, DETAY, 0.44, 0.53, off + 0.001, 0.026)
    else:   # yuvarlak
        collar_ring(c, DETAY, 0.552, 0.08, 0.016, 0.01)
    crest(c, code, -0.085, 0.385, off)
    number(c, NUM, "10", 0.0, 0.28, off, 0.13, 0.06)
    number(c, NUM, "10", 0.09, 0.36, off, 0.035, 0.016, front=True)
    # sırtta ad şeridi yeri (yazısız düz bant)
    back_patch(c, IKINCI if pattern != "dikey" else DETAY, 0.0, 0.43, 0.12, 0.018, off, 0.002)
    export(c, "forma_%s_govde" % code)
    c = coll_new("f")
    sleeve_up(c, ANA, 0.072, 0.07, -0.16, cuff=DETAY)
    if pattern == "bant" or code in ("fr", "it"):
        for i, m in enumerate((B1, B2, B3)):
            lathe(c, m, [(0.0705, -0.13 - i * 0.006), (0.0715, -0.133 - i * 0.006), (0.0705, -0.136 - i * 0.006)], 24)
    export(c, "forma_%s_kolu" % code)

for fn in (ust_varsity, ust_saten, ust_ruzgarlik, ust_pilot):
    fn()
for code, pat, col in (("tr", "yan", "v"), ("br", "duz", "yuvarlak"), ("ar", "dikey", "v"), ("de", "bant", "yuvarlak"),
                       ("fr", "duz", "polo3"), ("it", "duz", "polo3")):
    forma(code, pat, col)
result = {"n": len(STATS), "tri": sum(STATS.values()), "out": OUT}
