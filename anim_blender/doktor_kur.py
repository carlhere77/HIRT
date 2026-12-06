# HIRT v0.93.0 — HAMAMBÖCEĞİ DOKTOR (Blender 5.x)
# İnternetteki yapay zekâ hamamböceği videolarındaki "doktor böcek" tipi: aynı çizgi film hamamböceği gövdesi
# (bocek_govde_g) üstüne diz boyu beyaz doktor önlüğü (önü açık, yakalı, cepli, kalemli, yaka kartlı), altında açık
# mavi cerrah forması, boynunda steteskop, alnında kafa aynası (KBB aynası), gözünde yuvarlak gözlük, elinde pano.
# Parçalar ayrı dosya (giysi_kur.py düzeni): Godot'ta Hamambocegi bunları gövdeye/kollara takar.
#   doktor        — önlük + forma (gövdeye)
#   kol_doktor    — önlük kolları (her kola)
#   steteskop     — boyuna asılı steteskop (gövdeye)
#   kafa_aynasi   — alın bandı + ayna (gövdeye)
#   gozluk        — yuvarlak gözlük (gövdeye)
#   pano          — elde tutulan hasta panosu (ön sağ kola, el hizası)
import os, math
_D = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender")
GIYSI_ONLY = []        # giysi_kur yalnız yardımcıları tanımlasın, hiçbir şey dışa aktarmasın
exec(compile(open(os.path.join(_D, "giysi_kur.py"), encoding="utf-8").read(), os.path.join(_D, "giysi_kur.py"), "exec"), globals())

ONLUK = M("giysi_doktor_onluk", (0.96, 0.96, 0.95), 0.7)
ONLUK_K = M("giysi_doktor_kenar", (0.86, 0.87, 0.88), 0.75)
FORMA = M("giysi_doktor_forma", (0.38, 0.66, 0.78), 0.8)
STET = M("doktor_stet_kauçuk", (0.05, 0.05, 0.06), 0.45)
STET_M = M("doktor_stet_metal", (0.78, 0.8, 0.82), 0.2, 0.9)
AYNA = M("doktor_ayna", (0.92, 0.94, 0.96), 0.05, 1.0)
BANT = M("doktor_bant", (0.12, 0.12, 0.13), 0.6)
CERCEVE = M("doktor_cerceve", (0.05, 0.04, 0.03), 0.35)
CAM = M("doktor_cam", (0.85, 0.92, 0.98), 0.05, 0.0, 0.0, 0.35)
PANO_M = M("doktor_pano", (0.45, 0.28, 0.12), 0.6)
KAGIT = M("doktor_kagit", (0.97, 0.97, 0.94), 0.9)
KALEM_M = M("doktor_kalem_mavi", (0.05, 0.18, 0.6), 0.4)
KALEM_K = M("doktor_kalem_kirmizi", (0.7, 0.05, 0.05), 0.4)
KART = M("doktor_kart", (0.2, 0.45, 0.8), 0.5)

# ----------------------------------------------------------------- 1) ÖNLÜK + FORMA
def doktor(c):
    # forma (göğüs/karın): açık mavi V yaka
    pr_f = prof_fit(0.43, 1.065, 0.02, 18, lambda y: 0.2 if y < 0.5 else 0.0)
    lathe(c, FORMA, pr_f, 40, None, 1.0, SZ)
    for s in (-1, 1):      # V yaka kenarı
        pts = [(s * (0.075 - k * 0.0075), 1.06 - k * 0.022) for k in range(9)]
        inner = [(x - s * 0.012, y) for (x, y) in pts]
        decal_strip(c, M("giysi_doktor_forma_k", (0.26, 0.5, 0.62), 0.8), pts, inner, pr_f, 1, 0.004)
    # önlük: diz boyu, önü açık; etek hafif açılır (bacaklar içinde rahat oynar)
    fl = lambda y: (0.25 + (0.56 - y) * 0.32) if y < 0.56 else 0.0
    pr = prof_fit(0.3, 1.075, 0.04, 22, fl)
    gap = 0.34
    t0, t1 = math.pi / 2 + gap, math.pi / 2 - gap + 2 * math.pi
    open_shell(c, ONLUK, pr, t0, t1, 44, SZ)
    omuz(c, ONLUK, 0.066)
    # ön kenar pervazı (iki yanda katlı kenar)
    for th in (t0, t1):
        pts = [(math.cos(th) * (R_of(pr, y) + 0.004), y, math.sin(th) * (R_of(pr, y) + 0.004) * SZ) for y in [0.31 + k * 0.048 for k in range(16)]]
        tube(c, ONLUK_K, pts, 0.007, 1)
    band(c, ONLUK_K, pr, 0.315, 0.02, 0.004, 44, t0, t1)
    # büyük devrik yaka + klapa (omuzdan göğse inen geniş V)
    for s in (-1, 1):
        th = math.pi / 2 - s * gap
        outer, inner = [], []
        for k in range(13):
            y = 0.74 + k * 0.027
            r = R_of(pr, y) + 0.006
            w = 0.03 + (y - 0.74) * 0.34
            x0 = math.cos(th) * r
            outer.append((x0, y)); inner.append((x0 + s * w, y))
        decal_strip(c, ONLUK_K, outer, inner, pr, 1, 0.007)
    # arka yaka (boyun arkasında kalkık bant)
    lathe(c, ONLUK, [(0.12, 1.05), (0.13, 1.075), (0.125, 1.105)], 30, None, 1.0, 0.95, (0, 0, -0.01))
    # düğmeler (sol ön kenar)
    for y in (0.45, 0.56, 0.67):
        x = math.cos(t1) * R_of(pr, y) - 0.022
        blob(c, DUGME, (x, y, surf(pr, x, y, 1, 0.009)), (0.011, 0.011, 0.006), (0, 0, 0), 1)
    # iki yan cep + göğüs cebi (kalemli)
    for s in (-1, 1):
        x0, x1 = s * 0.1, s * 0.215
        top = [(x0 + (x1 - x0) * t, 0.5) for t in [k / 6 for k in range(7)]]
        bot = [(x0 + (x1 - x0) * t, 0.4) for t in [k / 6 for k in range(7)]]
        decal_strip(c, ONLUK_K, top, bot, pr, 1, 0.006)
    x0, x1 = 0.09, 0.17
    top = [(x0 + (x1 - x0) * t, 0.9) for t in [k / 5 for k in range(6)]]
    bot = [(x0 + (x1 - x0) * t, 0.84) for t in [k / 5 for k in range(6)]]
    decal_strip(c, ONLUK_K, top, bot, pr, 1, 0.006)
    for k, (px, mat) in enumerate(((0.11, KALEM_M), (0.135, KALEM_K), (0.155, KALEM_M))):
        z = surf(pr, px, 0.9, 1, 0.014)
        cyl(c, mat, (px, 0.925, z), 0.007, 0.07, 8)
        blob(c, STET_M, (px, 0.963, z), (0.006, 0.006, 0.006), (0, 0, 0), 1)
    # yaka kartı (sağ göğüs): mavi şeritli beyaz kart
    kx, ky = -0.13, 0.87
    kz = surf(pr, kx, ky, 1, 0.012)
    box(c, KAGIT, (kx, ky, kz), (0.07, 0.045, 0.006))
    box(c, KART, (kx, ky + 0.016, kz + 0.002), (0.07, 0.012, 0.006))
    # arka: bel kemeri (iki düğmeli yarım kuşak) + orta yırtmaç
    band(c, ONLUK_K, pr, 0.66, 0.035, 0.006, 30, math.pi * 1.25, math.pi * 1.75)
    sp = [(0.004, y) for y in [0.31 + k * 0.03 for k in range(8)]]
    decal_strip(c, ONLUK_K, sp, [(-0.004, y) for (x, y) in sp], pr, -1, 0.004)

def kol_doktor(c):
    kolluk(c, ONLUK, 0.95, 0.046, 0.04, ONLUK_K, 0.006)

# ----------------------------------------------------------------- 2) STETESKOP (boyuna asılı)
def steteskop(c):
    # boyun arkasından iki yana, göğsün iki yanından aşağı sarkan U boru
    for s in (-1, 1):
        pts = [(0.0, 1.085, -0.12), (s * 0.08, 1.085, -0.09), (s * 0.13, 1.07, 0.0), (s * 0.13, 1.03, 0.11),
               (s * 0.11, 0.96, 0.19), (s * 0.095, 0.88, 0.22), (s * 0.085, 0.8, 0.225)]
        tube(c, STET, pts, 0.011, 2)
    # sol uç: kulaklık çatalı (metal) + kulak uçları
    tube(c, STET_M, [(0.085, 0.8, 0.225), (0.07, 0.76, 0.225), (0.04, 0.74, 0.22)], 0.006, 1)
    tube(c, STET_M, [(0.085, 0.8, 0.225), (0.1, 0.76, 0.225), (0.12, 0.745, 0.215)], 0.006, 1)
    blob(c, STET, (0.04, 0.74, 0.22), (0.011, 0.011, 0.011), (0, 0, 0), 1)
    blob(c, STET, (0.12, 0.745, 0.215), (0.011, 0.011, 0.011), (0, 0, 0), 1)
    # sağ uç: göğüs başlığı (diyafram) — metal disk
    cyl(c, STET_M, (-0.085, 0.77, 0.23), 0.032, 0.016, 18, axis='Z')
    cyl(c, M("doktor_diyafram", (0.9, 0.9, 0.92), 0.4), (-0.085, 0.77, 0.24), 0.026, 0.004, 18, axis='Z')
    tube(c, STET_M, [(-0.085, 0.8, 0.225), (-0.085, 0.785, 0.228)], 0.007, 1)

# ----------------------------------------------------------------- 3) KAFA AYNASI (KBB aynası)
def kafa_aynasi(c):
    # başın etrafında siyah bant (antenlerin altından geçer)
    pts = []
    for k in range(25):
        a = k / 24 * math.tau
        pts.append((math.sin(a) * 0.138, 1.235 + 0.02 * math.cos(a), 0.07 + math.cos(a) * 0.125))
    tube(c, BANT, pts, 0.012, 1)
    # alında yuvarlak delikli ayna, hafif yukarı bakar
    cyl(c, STET_M, (0.0, 1.3, 0.205), 0.06, 0.012, 24, axis='Z')
    cyl(c, AYNA, (0.0, 1.3, 0.212), 0.053, 0.006, 24, axis='Z')
    cyl(c, BANT, (0.0, 1.3, 0.216), 0.012, 0.004, 12, axis='Z')
    tube(c, STET_M, [(0.0, 1.26, 0.19), (0.0, 1.275, 0.2)], 0.008, 1)

# ----------------------------------------------------------------- 4) GÖZLÜK
def gozluk(c):
    for s in (-1, 1):
        ex, ey, ez = s * 0.062, 1.215, 0.208
        pts = [(ex + math.cos(k / 20 * math.tau) * 0.056, ey + math.sin(k / 20 * math.tau) * 0.056, ez) for k in range(21)]
        tube(c, CERCEVE, pts, 0.0055, 1)
        cyl(c, CAM, (ex, ey, ez), 0.052, 0.003, 20, axis='Z')
        # sap: kulak yok — başın yanına kadar geri
        tube(c, CERCEVE, [(s * 0.118, 1.22, 0.205), (s * 0.135, 1.225, 0.14), (s * 0.13, 1.22, 0.04)], 0.005, 1)
    tube(c, CERCEVE, [(-0.008, 1.225, 0.21), (0.0, 1.232, 0.214), (0.008, 1.225, 0.21)], 0.005, 1)

# ----------------------------------------------------------------- 5) PANO (elde)
def pano(c):
    # köken = el; pano kolun önünde, yüzü ileri (+z), hafif eğik
    box(c, PANO_M, (0.0, 0.0, 0.0), (0.17, 0.23, 0.012), pitch=-0.25)
    box(c, KAGIT, (0.0, -0.005, 0.009), (0.15, 0.2, 0.004), pitch=-0.25)
    box(c, STET_M, (0.0, 0.105, 0.012), (0.07, 0.025, 0.014), pitch=-0.25)
    for k in range(6):
        box(c, M("doktor_yazi", (0.25, 0.25, 0.3), 0.9), (-0.01, 0.06 - k * 0.028, 0.013 - (0.06 - k * 0.028) * 0.25), (0.11, 0.004, 0.002), pitch=-0.25)

PARTS3 = [("doktor", doktor), ("kol_doktor", kol_doktor), ("steteskop", steteskop), ("kafa_aynasi", kafa_aynasi),
          ("gozluk", gozluk), ("pano", pano)]
STATS = {}
for nm, fn in PARTS3:
    c = coll_new(nm)
    fn(c)
    export_g(c, nm)
result = {"stats": STATS}
