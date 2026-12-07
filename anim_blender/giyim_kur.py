# HIRT v0.98.0 — Giyim dükkânı yeni sezon: 8 üst, 8 alt (pantolon/eşofman), 8 ayakkabı (Blender 5.x).
# Yardımcılar cakal3_kur.py'den. Parçalar oyuncu iskeletinin eklemlerine oturur (Godot ekseni, kemik kökeni = eklem):
#   ust_<id>_govde (gövde)  ust_<id>_kolu (üst kol)  ust_<id>_kola (ön kol, yoksa kısa kollu)
#   alt_<id>_uyluk_l/_r (kalça)  alt_<id>_baldir (diz; şortta yok)
#   ayak_<id>_l/_r (ayak bileği)
# Malzeme adları Godot'ta ürünün renklerine bağlanır: ana, ikinci, detay, metal, taban, bagcik, ten, ekose, kot, deri.
import os, math, random
import bpy, bmesh
from mathutils import Vector, Matrix
_HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else os.path.expanduser("~/Downloads/HIRT_cakal3")
_C3 = os.path.join(_HERE, "cakal3_kur.py")
_c3 = open(_C3, encoding="utf-8").read()
_c3 = _c3[:_c3.index("# ------------------------------------------------------------------------------------------- kafa şekli")]
_c3 = _c3.replace('SC_NAME = "HIRT_cakal3"', 'SC_NAME = "HIRT_giyim"')
exec(compile(_c3, _C3, "exec"), globals())
OUT = os.path.join(os.path.expanduser("~"), "Downloads", "HIRT_giyim", "out")
os.makedirs(OUT, exist_ok=True)
random.seed(98)

ANA = M("ana", (0.3, 0.35, 0.5), 0.8)
IKINCI = M("ikinci", (0.15, 0.15, 0.17), 0.8)
DETAY = M("detay", (0.85, 0.85, 0.82), 0.6)
METAL_G = M("metal", (0.75, 0.75, 0.78), 0.25, 0.9)
TABAN_G = M("taban", (0.95, 0.95, 0.93), 0.7)
BAGCIK_G = M("bagcik", (0.95, 0.95, 0.95), 0.8)
TEN_G = M("ten", (0.82, 0.62, 0.44), 0.6)
EKOSE = M("ekose", (0.6, 0.12, 0.1), 0.85)
KOT_G = M("kot", (0.18, 0.26, 0.42), 0.9)
DERI_G = M("deri", (0.25, 0.15, 0.09), 0.4)

# ------------------------------------------------------------------------------------------- gövde ölçüsü (oyuncunun tabanı)
SH, WA = 0.19, 0.15
CH = WA + (SH - WA) * 0.8
BODY = [(-0.02, WA * 1.03), (0.03, WA), (0.12, WA * 0.97), (0.22, WA + (CH - WA) * 0.35), (0.33, CH), (0.42, SH * 0.97),
        (0.48, SH * 0.99), (0.52, SH * 0.84), (0.535, SH * 0.42)]
ZB = 0.65
def body_r(y):
    if y <= BODY[0][0]:
        return BODY[0][1] + (BODY[0][0] - y) * 0.06
    for i in range(len(BODY) - 1):
        (y0, r0), (y1, r1) = BODY[i], BODY[i + 1]
        if y0 <= y <= y1:
            return r0 + (r1 - r0) * (y - y0) / (y1 - y0)
    return BODY[-1][1]

def torso_shell(c, mat, y_bot, y_top, off, zs=0.69, seg=44, ripple=None, flare=0.0):
    """gövdeyi saran giysi kabuğu: taban gövde + off kalınlık, alt etek hafif açılır"""
    ys = []
    n = 14
    for k in range(n + 1):
        ys.append(y_bot + (y_top - y_bot) * k / n)
    prof = []
    for y in ys:
        r = body_r(min(y, 0.5)) + off
        if y < 0.0:
            r += flare * (-y)
        if y > 0.5:
            t = (y - 0.5) / max(0.001, y_top - 0.5)
            r = (body_r(0.5) + off) * (1 - t) + (0.075 + off) * t
        prof.append((r, y))
    return lathe(c, mat, prof, seg, ripple, 1.0, zs, (0, 0, 0))

def zf(y, x, off, zs=0.69):
    r = body_r(min(y, 0.5)) + off
    return zs * math.sqrt(max(r * r - x * x, 0.0))

def shoulders(c, mat, r=0.074):
    for sx in (-1, 1):
        blob(c, mat, (sx * 0.166, 0.474, 0.0), (r, r * 0.94, r * 0.97), (0, 0, sx * 0.25), 2)

def collar_ring(c, mat, y=0.548, r=0.082, h=0.03, th=0.012):
    lathe(c, mat, [(r, y - h * 0.5), (r + th, y), (r + th * 0.4, y + h * 0.5)], 32, None, 1.0, 0.86, (0, 0, -0.008))

def placket(c, mat, y0, y1, off, w=0.024, x=0.0, zs=0.69):
    y = y0
    while y < y1:
        box(c, mat, (x, y + 0.016, zf(y + 0.016, x, off, zs) + 0.003), (w, 0.034, 0.006))
        y += 0.03

def buttons(c, mat, ys, off, x=0.0, r=0.0065, zs=0.69):
    for y in ys:
        cyl(c, mat, (x, y, zf(y, x, off, zs) + 0.006), r, 0.004, 12, axis='Z')

def pocket(c, mat, x, y, w, h, off, flap=None, zs=0.69):
    z = zf(y, x, off, zs)
    box(c, mat, (x, y, z + 0.004), (w, h, 0.007), yaw=math.atan2(x, 0.3) * 0.5, bevel=0.002)
    if flap:
        box(c, flap, (x, y + h * 0.5, z + 0.008), (w + 0.006, h * 0.32, 0.008), yaw=math.atan2(x, 0.3) * 0.5, bevel=0.002)

def sleeve_up(c, mat, r0=0.074, r1=0.066, y1=-0.305, ripple=None, cuff=None):
    prof = [(r0, 0.035), (r0 + 0.002, -0.02), (r0 - 0.002, -0.1), ((r0 + r1) * 0.5, -0.2), (r1, y1)]
    lathe(c, mat, prof, 24, ripple)
    if cuff:
        lathe(c, cuff, [(r1 + 0.001, y1 + 0.02), (r1 + 0.005, y1 + 0.01), (r1 + 0.003, y1)], 24)

def sleeve_low(c, mat, r0=0.066, r1=0.058, y1=-0.25, cuff=None, cuff_h=0.035, ripple=None):
    lathe(c, mat, [(r0, 0.035), (r0 - 0.001, -0.04), ((r0 + r1) * 0.5, -0.13), (r1, y1)], 24, ripple, 1.0, 0.95)
    if cuff:
        lathe(c, cuff, [(r1 - 0.001, y1 + 0.004), (r1 + 0.003, y1 - cuff_h * 0.3), (r1 + 0.002, y1 - cuff_h), (r1 - 0.003, y1 - cuff_h - 0.004)], 28,
              lambda i, th: 1.0 + 0.03 * (1 if math.cos(th * 14) > 0 else 0), 1.0, 0.95)

# ------------------------------------------------------------------------------------------- ÜST GİYİM
def ust_kot_ceket():
    c = coll_new("g"); off = 0.018
    torso_shell(c, KOT_G, -0.1, 0.56, off, ripple=lambda i, th: 1.0 + 0.004 * math.sin(th * 6 + i))
    lathe(c, IKINCI, [(body_r(-0.1) + off + 0.002, -0.105), (body_r(-0.1) + off + 0.006, -0.085), (body_r(-0.06) + off + 0.004, -0.06)], 44, None, 1.0, 0.7)  # bel bandı
    shoulders(c, KOT_G)
    collar_ring(c, KOT_G, 0.55, 0.085, 0.04, 0.016)
    for sx in (-1, 1):   # yatık yaka uçları
        box(c, KOT_G, (sx * 0.05, 0.53, zf(0.53, sx * 0.05, off) + 0.012), (0.06, 0.012, 0.045), yaw=sx * 0.5, pitch=-0.8, roll=sx * 0.4, bevel=0.003)
    placket(c, IKINCI, -0.1, 0.52, off, 0.026)
    buttons(c, METAL_G, [0.47, 0.38, 0.29, 0.2, 0.11, 0.02, -0.06], off + 0.004)
    for sx in (-1, 1):
        pocket(c, KOT_G, sx * 0.085, 0.37, 0.07, 0.07, off, KOT_G)
        buttons(c, METAL_G, [0.39], off + 0.012, sx * 0.085, 0.005)
        # ön dikiş çizgileri (dikey)
        for k in range(10):
            y = -0.08 + k * 0.045
            box(c, DETAY, (sx * 0.06, y, zf(y, sx * 0.06, off) + 0.0015), (0.002, 0.035, 0.002))
    # göğüs boyunduruk dikişi
    lathe(c, DETAY, [(body_r(0.42) + off + 0.0005, 0.418), (body_r(0.42) + off + 0.0015, 0.42), (body_r(0.42) + off + 0.0005, 0.422)], 44, None, 1.0, 0.69)
    export(c, "ust_kot_ceket_govde")
    c = coll_new("g"); sleeve_up(c, KOT_G, 0.076, 0.068); export(c, "ust_kot_ceket_kolu")
    c = coll_new("g"); sleeve_low(c, KOT_G, 0.068, 0.06, -0.245, IKINCI, 0.03); export(c, "ust_kot_ceket_kola")

def ust_bomber():
    c = coll_new("g"); off = 0.024
    torso_shell(c, ANA, -0.06, 0.55, off, ripple=lambda i, th: 1.0 + 0.012 * math.sin(th * 3 + i * 0.6) * (1 if 2 < i < 12 else 0))
    lathe(c, IKINCI, [(body_r(-0.08) + off - 0.004, -0.11), (body_r(-0.08) + off + 0.004, -0.09), (body_r(-0.06) + off + 0.002, -0.058)], 44,
          lambda i, th: 1.0 + 0.02 * (1 if math.cos(th * 30) > 0 else 0), 1.0, 0.69)        # ribanalı etek
    shoulders(c, ANA, 0.078)
    collar_ring(c, IKINCI, 0.55, 0.084, 0.034, 0.014)
    tube(c, METAL_G, [(0.0, -0.1, zf(-0.1, 0, off) + 0.004), (0.0, 0.2, zf(0.2, 0, off) + 0.004), (0.0, 0.53, zf(0.5, 0, off) + 0.003)], 0.003, 1)
    box(c, METAL_G, (0.004, 0.5, zf(0.5, 0, off) + 0.009), (0.008, 0.024, 0.004), bevel=0.0015)
    for sx in (-1, 1):   # yan cepler (dikey fermuar/biye)
        x = sx * 0.12
        tube(c, IKINCI, [(x, -0.04, zf(-0.04, x, off) + 0.003), (x - sx * 0.01, 0.07, zf(0.07, x, off) + 0.003)], 0.004, 1)
    export(c, "ust_bomber_govde")
    c = coll_new("g")
    sleeve_up(c, ANA, 0.08, 0.072, ripple=lambda i, th: 1.0 + 0.015 * math.sin(th * 3 + i))
    box(c, ANA, (-0.0, -0.08, 0.072), (0.04, 0.05, 0.012), bevel=0.003)                     # kol cebi
    tube(c, METAL_G, [(-0.018, -0.06, 0.08), (0.018, -0.06, 0.08)], 0.0018, 1)
    export(c, "ust_bomber_kolu")
    c = coll_new("g"); sleeve_low(c, ANA, 0.072, 0.062, -0.235, IKINCI, 0.045); export(c, "ust_bomber_kola")

def ust_kapusonlu():
    c = coll_new("g"); off = 0.02
    torso_shell(c, ANA, -0.12, 0.55, off, ripple=lambda i, th: 1.0 + 0.006 * math.sin(th * 5 + i))
    lathe(c, ANA, [(body_r(-0.12) + off - 0.002, -0.135), (body_r(-0.12) + off + 0.004, -0.12), (body_r(-0.1) + off + 0.002, -0.095)], 44,
          lambda i, th: 1.0 + 0.016 * (1 if math.cos(th * 30) > 0 else 0), 1.0, 0.69)
    shoulders(c, ANA, 0.076)
    tube(c, METAL_G, [(0.0, -0.12, zf(-0.12, 0, off) + 0.004), (0.0, 0.53, zf(0.5, 0, off) + 0.003)], 0.0028, 1)
    box(c, METAL_G, (0.004, 0.46, zf(0.46, 0, off) + 0.009), (0.008, 0.022, 0.004), bevel=0.0015)
    for sx in (-1, 1):   # kanguru cep iki yarım
        pocket(c, ANA, sx * 0.065, -0.03, 0.1, 0.1, off + 0.002)
        tube(c, IKINCI, [(sx * 0.115, 0.03, zf(0.03, sx * 0.115, off) + 0.01), (sx * 0.06, -0.075, zf(-0.075, sx * 0.06, off) + 0.01)], 0.0028, 1)
        tube(c, DETAY, [(sx * 0.025, 0.53, zf(0.53, sx * 0.025, off) + 0.012), (sx * 0.03, 0.43, zf(0.43, sx * 0.03, off) + 0.01), (sx * 0.032, 0.36, zf(0.36, sx * 0.032, off) + 0.01)], 0.0028, 1)
        blob(c, METAL_G, (sx * 0.032, 0.355, zf(0.355, sx * 0.032, off) + 0.01), (0.004, 0.008, 0.004), (0, 0, 0), 1)
    # arkada kapüşon (yatık)
    pts = []
    for k in range(15):
        a = math.radians(-125 + k * (250 / 14))
        pts.append((math.sin(a) * 0.105, 0.57 + 0.03 * math.cos(a * 0.5), -math.cos(a) * 0.09 - 0.02))
    tube(c, ANA, pts, 0.05, 3)
    blob(c, ANA, (0.0, 0.5, -0.15), (0.11, 0.09, 0.05), (0.3, 0, 0), 2)
    export(c, "ust_kapusonlu_govde")
    c = coll_new("g"); sleeve_up(c, ANA, 0.078, 0.07); export(c, "ust_kapusonlu_kolu")
    c = coll_new("g"); sleeve_low(c, ANA, 0.07, 0.06, -0.235, ANA, 0.045); export(c, "ust_kapusonlu_kola")

def ust_polo():
    c = coll_new("g"); off = 0.01
    torso_shell(c, ANA, -0.09, 0.55, off)
    lathe(c, ANA, [(body_r(-0.09) + off + 0.001, -0.095), (body_r(-0.09) + off + 0.003, -0.088), (body_r(-0.09) + off + 0.001, -0.082)], 44, None, 1.0, 0.69)
    shoulders(c, ANA, 0.07)
    collar_ring(c, ANA, 0.548, 0.08, 0.026, 0.012)
    for sx in (-1, 1):
        box(c, ANA, (sx * 0.048, 0.537, zf(0.537, sx * 0.048, off) + 0.011), (0.055, 0.01, 0.04), yaw=sx * 0.55, pitch=-0.9, roll=sx * 0.4, bevel=0.002)
        box(c, DETAY, (sx * 0.048, 0.533, zf(0.533, sx * 0.048, off) + 0.014), (0.055, 0.003, 0.004), yaw=sx * 0.55, pitch=-0.9, roll=sx * 0.4)
    placket(c, ANA, 0.42, 0.53, off + 0.001, 0.028)
    buttons(c, DETAY, [0.5, 0.465, 0.43], off + 0.003, 0.0, 0.0045)
    # göğüste küçük yuvarlak arma (yazısız)
    cyl(c, DETAY, (-0.09, 0.39, zf(0.39, -0.09, off) + 0.002), 0.012, 0.003, 18, axis='Z', yaw=-0.35)
    export(c, "ust_polo_govde")
    c = coll_new("g")
    sleeve_up(c, ANA, 0.072, 0.07, -0.15, cuff=DETAY)
    export(c, "ust_polo_kolu")

def ust_forma():
    c = coll_new("g"); off = 0.012
    torso_shell(c, ANA, -0.1, 0.55, off)
    # dikey çizgiler (ikinci renk)
    for k in range(-4, 5):
        x = k * 0.036
        if abs(x) > 0.17:
            continue
        for j in range(16):
            y = -0.09 + j * 0.036
            if body_r(y) + off < abs(x) + 0.01:
                continue
            box(c, IKINCI, (x, y, zf(y, x, off) + 0.0012), (0.016, 0.037, 0.002), yaw=math.atan2(x, 0.18) * 0.9)
            box(c, IKINCI, (x, y, -zf(y, x, off) - 0.0012), (0.016, 0.037, 0.002), yaw=-math.atan2(x, 0.18) * 0.9)
    shoulders(c, ANA, 0.072)
    # V yaka (detay rengi biye)
    for sx in (-1, 1):
        tube(c, DETAY, [(sx * 0.07, 0.548, zf(0.548, sx * 0.07, off) + 0.004), (sx * 0.035, 0.5, zf(0.5, sx * 0.035, off) + 0.004), (0.0, 0.46, zf(0.46, 0, off) + 0.004)], 0.005, 1)
    collar_ring(c, DETAY, 0.552, 0.078, 0.012, 0.008)
    # göğüste arma kalkanı + sırtta numara bloğu (yazısız düz panel)
    box(c, DETAY, (-0.085, 0.39, zf(0.39, -0.085, off) + 0.003), (0.03, 0.036, 0.003), yaw=-0.4, bevel=0.003)
    box(c, DETAY, (0.0, 0.3, -zf(0.3, 0.0, off) - 0.003), (0.12, 0.14, 0.003))
    box(c, ANA, (0.0, 0.3, -zf(0.3, 0.0, off) - 0.0045), (0.09, 0.11, 0.002))
    export(c, "ust_forma_govde")
    c = coll_new("g")
    sleeve_up(c, ANA, 0.072, 0.07, -0.16, cuff=DETAY)
    export(c, "ust_forma_kolu")

def ust_ekose():
    c = coll_new("g"); off = 0.014
    torso_shell(c, EKOSE, -0.12, 0.55, off, ripple=lambda i, th: 1.0 + 0.005 * math.sin(th * 4 + i))
    shoulders(c, EKOSE, 0.072)
    collar_ring(c, EKOSE, 0.548, 0.083, 0.03, 0.012)
    for sx in (-1, 1):
        box(c, EKOSE, (sx * 0.05, 0.533, zf(0.533, sx * 0.05, off) + 0.012), (0.06, 0.011, 0.045), yaw=sx * 0.55, pitch=-0.85, roll=sx * 0.45, bevel=0.002)
        pocket(c, EKOSE, sx * 0.085, 0.37, 0.065, 0.07, off, EKOSE)
        buttons(c, DETAY, [0.387], off + 0.012, sx * 0.085, 0.004)
    placket(c, EKOSE, -0.12, 0.53, off, 0.026)
    buttons(c, DETAY, [0.5, 0.42, 0.34, 0.26, 0.18, 0.1, 0.02, -0.06], off + 0.003, 0.0, 0.0048)
    # etek dışarıda, yanlarda yuvarlak kesik
    export(c, "ust_ekose_govde")
    c = coll_new("g"); sleeve_up(c, EKOSE, 0.072, 0.065); export(c, "ust_ekose_kolu")
    c = coll_new("g")
    sleeve_low(c, EKOSE, 0.065, 0.056, -0.205)
    lathe(c, EKOSE, [(0.06, -0.19), (0.068, -0.2), (0.07, -0.215), (0.064, -0.225)], 24)   # yukarı kıvrılmış kol
    export(c, "ust_ekose_kola")

def ust_yelek():
    c = coll_new("g"); off = 0.012
    torso_shell(c, IKINCI, -0.11, 0.56, off - 0.002, ripple=lambda i, th: 1.0 + 0.012 * (1 if math.cos(th * 34) > 0 else 0))   # örgü kazak
    collar_ring(c, IKINCI, 0.552, 0.08, 0.04, 0.014)
    shoulders(c, IKINCI, 0.07)
    # şişme yelek: kapitone dilimler (yatay)
    ov = 0.04
    for k in range(7):
        y0 = -0.1 + k * 0.075
        y1 = y0 + 0.075
        prof = []
        for t in range(7):
            y = y0 + (y1 - y0) * t / 6
            prof.append((body_r(min(y, 0.48)) + ov + 0.012 * math.sin(t / 6 * math.pi), y))
        lathe(c, ANA, prof, 44, None, 1.0, 0.7)
    tube(c, METAL_G, [(0.0, -0.1, zf(-0.1, 0, ov) + 0.012), (0.0, 0.47, zf(0.47, 0, ov) + 0.01)], 0.003, 1)
    lathe(c, ANA, [(0.1, 0.5), (0.115, 0.52), (0.105, 0.56)], 32, None, 1.0, 0.86, (0, 0, -0.008))   # yelek yakası
    # kol oyuğu: omuzda yelek yok → kazak omuz görünür
    export(c, "ust_yelek_govde")
    c = coll_new("g"); sleeve_up(c, IKINCI, 0.07, 0.064, ripple=lambda i, th: 1.0 + 0.02 * (1 if math.cos(th * 20) > 0 else 0)); export(c, "ust_yelek_kolu")
    c = coll_new("g"); sleeve_low(c, IKINCI, 0.064, 0.056, -0.235, IKINCI, 0.04, ripple=lambda i, th: 1.0 + 0.02 * (1 if math.cos(th * 20) > 0 else 0)); export(c, "ust_yelek_kola")

def ust_kaban():
    c = coll_new("g"); off = 0.024
    torso_shell(c, ANA, -0.46, 0.56, off, flare=0.12, ripple=lambda i, th: 1.0 + 0.006 * math.sin(th * 4 + i))
    shoulders(c, ANA, 0.08)
    for sx in (-1, 1):   # geniş klapa
        vs = []
        pts = [(0.03, 0.556), (0.1, 0.52), (0.13, 0.42), (0.07, 0.3), (0.02, 0.28)]
        for (x, y) in pts:
            vs.append(G(sx * x, y, zf(y, x, off) + 0.01))
        for (x, y) in pts:
            vs.append(G(sx * x, y, zf(y, x, off) + 0.003))
        n = len(pts)
        faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(k, (k + 1) % n, (k + 1) % n + n, k + n) for k in range(n)]
        _obj(c, vs, faces, ANA)
    pts = []
    for k in range(13):
        a = math.radians(-115 + k * (230 / 12))
        pts.append((math.sin(a) * 0.095, 0.57, -math.cos(a) * 0.078 - 0.01))
    tube(c, ANA, pts, 0.018, 2)
    # kruvaze düğmeler
    for sx in (-1, 1):
        buttons(c, IKINCI, [0.24, 0.12, 0.0], off + 0.002, sx * 0.055, 0.008)
    # kemer + toka
    lathe(c, ANA, [(body_r(0.06) + off + 0.004, 0.045), (body_r(0.06) + off + 0.008, 0.06), (body_r(0.06) + off + 0.004, 0.075)], 44, None, 1.0, 0.7)
    box(c, IKINCI, (0.0, 0.06, zf(0.06, 0, off) + 0.014), (0.04, 0.032, 0.005), bevel=0.003)
    # cep kapakları
    for sx in (-1, 1):
        box(c, ANA, (sx * 0.11, -0.08, zf(-0.08, sx * 0.11, off) + 0.006), (0.09, 0.025, 0.01), yaw=sx * 0.5, bevel=0.003)
    export(c, "ust_kaban_govde")
    c = coll_new("g"); sleeve_up(c, ANA, 0.08, 0.072); export(c, "ust_kaban_kolu")
    c = coll_new("g")
    sleeve_low(c, ANA, 0.072, 0.064, -0.245)
    lathe(c, ANA, [(0.066, -0.215), (0.07, -0.222), (0.066, -0.229)], 24)   # kol bandı
    export(c, "ust_kaban_kola")

# ------------------------------------------------------------------------------------------- ALT GİYİM (uyluk: kalça eklemi, baldır: diz eklemi)
def leg_parts(name, mat, t0=0.1, t1=0.075, c0=0.075, c1=0.062, cuff=None, rip=None, extra_thigh=None, extra_calf=None, short=False, hem=None):
    for side in (1, -1):
        c = coll_new("u")
        if short:
            lathe(c, mat, [(t0, 0.035), (t0 + 0.004, -0.07), (t0 - 0.002, -0.18), ((t0 + t1) * 0.5 + 0.006, -0.3), ((t0 + t1) * 0.5 + 0.008, -0.34)], 24, rip, 1.0, 0.95)
            if hem:
                lathe(c, hem, [((t0 + t1) * 0.5 + 0.007, -0.33), ((t0 + t1) * 0.5 + 0.011, -0.335), ((t0 + t1) * 0.5 + 0.009, -0.345)], 24, None, 1.0, 0.95)
        else:
            lathe(c, mat, [(t0, 0.035), (t0 + 0.003, -0.07), (t0 - 0.004, -0.18), ((t0 + t1) * 0.5, -0.3), (t1 + 0.003, -0.4), (t1, -0.47)], 24, rip, 1.0, 0.95)
        if extra_thigh:
            extra_thigh(c, side)
        export(c, "%s_uyluk_%s" % (name, "r" if side > 0 else "l"))
    if short:
        return
    c = coll_new("b")
    lathe(c, mat, [(c0, 0.03), (c0 - 0.002, -0.08), (c0 - 0.008, -0.18), (c1 + 0.002, -0.27), (c1, -0.35)], 24, rip, 1.0, 0.97)
    if cuff:
        cuff(c)
    if extra_calf:
        extra_calf(c)
    export(c, "%s_baldir" % name)

def alt_kot_dar():
    def th(c, side):
        box(c, DETAY, (side * 0.094, -0.2, 0.0), (0.004, 0.5, 0.004))                         # yan dikiş (turuncu)
        box(c, KOT_G, (side * 0.045, -0.04, 0.085), (0.06, 0.05, 0.006), yaw=side * 0.5)      # ön cep ağzı
        box(c, KOT_G, (side * 0.03, -0.06, -0.092), (0.07, 0.07, 0.006), bevel=0.003)          # arka cep
        box(c, DETAY, (side * 0.03, -0.06, -0.0955), (0.06, 0.002, 0.002))
    def cf(c):
        lathe(c, KOT_G, [(0.066, -0.315), (0.07, -0.325), (0.07, -0.345), (0.066, -0.35)], 24)  # katlanmış paça
    leg_parts("alt_kot_dar", KOT_G, 0.094, 0.07, 0.068, 0.058, cf, extra_thigh=th)

def alt_kargo():
    def th(c, side):
        box(c, ANA, (side * 0.106, -0.23, 0.01), (0.03, 0.13, 0.1), bevel=0.006)
        box(c, IKINCI, (side * 0.113, -0.16, 0.01), (0.024, 0.03, 0.108), roll=side * 0.08, bevel=0.004)
        blob(c, METAL_G, (side * 0.126, -0.17, 0.01), (0.005, 0.005, 0.005), (0, 0, 0), 1)
        box(c, IKINCI, (side * 0.098, -0.2, 0.0), (0.005, 0.5, 0.005))
    def ex(c):
        box(c, ANA, (0.07, -0.12, 0.0), (0.02, 0.08, 0.06), bevel=0.004)          # baldır cebi (dış)
        lathe(c, IKINCI, [(0.062, -0.325), (0.066, -0.335), (0.062, -0.345)], 24)
    leg_parts("alt_kargo", ANA, 0.104, 0.08, 0.078, 0.064, None, rip=lambda i, th: 1.0 + 0.012 * math.sin(th * 3 + i), extra_thigh=th, extra_calf=ex)

def alt_esofman():
    def th(c, side):
        for dz in (-0.012, 0.012):   # iki yan şerit
            box(c, DETAY, (side * 0.098, -0.2, dz), (0.004, 0.5, 0.008))
        box(c, IKINCI, (side * 0.06, -0.05, 0.08), (0.05, 0.06, 0.004), yaw=side * 0.6)       # fermuarlı cep
        tube(c, METAL_G, [(side * 0.04, -0.03, 0.087), (side * 0.078, -0.07, 0.07)], 0.0016, 1)
    def cf(c):
        for dz in (-0.012, 0.012):
            box(c, DETAY, (0.072, -0.16, dz), (0.004, 0.36, 0.008))
            box(c, DETAY, (-0.072, -0.16, dz), (0.004, 0.36, 0.008))
        lathe(c, IKINCI, [(0.058, -0.33), (0.062, -0.34), (0.06, -0.36), (0.056, -0.365)], 28, lambda i, th: 1.0 + 0.03 * (1 if math.cos(th * 14) > 0 else 0))
    leg_parts("alt_esofman", ANA, 0.1, 0.076, 0.074, 0.06, cf, rip=lambda i, th: 1.0 + 0.01 * math.sin(th * 4 + i), extra_thigh=th)

def alt_jogger():
    def th(c, side):
        box(c, ANA, (side * 0.06, -0.04, 0.086), (0.05, 0.07, 0.005), yaw=side * 0.55)
        if side > 0:   # bel bağcığı (tek yandan sarkar)
            tube(c, DETAY, [(0.015, 0.03, 0.1), (0.02, -0.04, 0.103), (0.016, -0.09, 0.1)], 0.0025, 1)
            blob(c, METAL_G, (0.016, -0.095, 0.1), (0.003, 0.006, 0.003), (0, 0, 0), 1)
    def cf(c):
        lathe(c, ANA, [(0.06, -0.27), (0.066, -0.3), (0.064, -0.31)], 24, lambda i, th: 1.0 + 0.05 * math.sin(th * 5))   # büzgü
        lathe(c, IKINCI, [(0.054, -0.31), (0.057, -0.32), (0.056, -0.355), (0.052, -0.36)], 28, lambda i, th: 1.0 + 0.03 * (1 if math.cos(th * 14) > 0 else 0))
    leg_parts("alt_jogger", ANA, 0.102, 0.076, 0.074, 0.058, cf, rip=lambda i, th: 1.0 + 0.016 * math.sin(th * 3 + i * 0.8), extra_thigh=th)

def alt_kumas():
    def th(c, side):
        box(c, IKINCI, (0.0, -0.22, 0.093), (0.003, 0.45, 0.004))      # ütü çizgisi
        box(c, IKINCI, (side * 0.05, -0.03, 0.085), (0.004, 0.06, 0.004), yaw=side * 0.4)
    def ex(c):
        box(c, IKINCI, (0.0, -0.17, 0.074), (0.003, 0.34, 0.004))
    leg_parts("alt_kumas", ANA, 0.098, 0.075, 0.072, 0.064, None, extra_thigh=th, extra_calf=ex)

def alt_yirtik():
    def th(c, side):
        box(c, DETAY, (side * 0.094, -0.2, 0.0), (0.004, 0.5, 0.004))
        # diz yırtığı: ten görünen yama + saçaklı kenar
        blob(c, TEN_G, (side * 0.005, -0.41, 0.075), (0.032, 0.022, 0.012), (0, 0, side * 0.1), 2)
        for k in range(7):
            x = side * 0.005 - 0.028 + k * 0.009
            box(c, BAGCIK_G, (x, -0.392, 0.084), (0.006, 0.0025, 0.004))
            box(c, BAGCIK_G, (x, -0.428, 0.083), (0.006, 0.0025, 0.004))
        blob(c, TEN_G, (side * 0.02, -0.17, 0.088), (0.02, 0.008, 0.008), (0, 0, 0.3), 1)   # uylukta küçük yırtık
    def ex(c):
        lathe(c, KOT_G, [(0.064, -0.32), (0.068, -0.33), (0.068, -0.345), (0.064, -0.35)], 24)
    leg_parts("alt_yirtik", KOT_G, 0.094, 0.07, 0.068, 0.058, None, extra_thigh=th, extra_calf=ex)

def alt_bermuda():
    def th(c, side):
        box(c, ANA, (side * 0.104, -0.2, 0.0), (0.026, 0.09, 0.075), bevel=0.005)
        box(c, IKINCI, (side * 0.11, -0.155, 0.0), (0.022, 0.024, 0.08), bevel=0.003)
    leg_parts("alt_bermuda", ANA, 0.104, 0.084, short=True, hem=IKINCI, extra_thigh=th)

def alt_kadife():
    rib = lambda i, th: 1.0 + 0.025 * (1 if math.cos(th * 28) > 0 else 0)
    def cf(c):
        lathe(c, ANA, [(0.064, -0.32), (0.069, -0.33), (0.067, -0.35)], 28, rib)
    leg_parts("alt_kadife", ANA, 0.098, 0.074, 0.072, 0.062, cf, rip=rib)

# ------------------------------------------------------------------------------------------- AYAKKABI (ayak bileği eklemi)
def shoe_base(c, sole_mat, up_mat, sole_h=0.026, toe=0.17, heel=-0.09, w=0.104, up_h=0.07, toe_round=0.05):
    box(c, sole_mat, (0, -0.058, (toe + heel) * 0.5), (w + 0.006, sole_h, toe - heel), bevel=0.008)
    blob(c, sole_mat, (0, -0.058, toe - 0.01), (w * 0.52, sole_h * 0.5, 0.04), (0, 0, 0), 2)
    box(c, up_mat, (0, -0.045 + up_h * 0.5, (toe + heel) * 0.5 - 0.02), (w, up_h, toe - heel - 0.05), bevel=0.018)
    blob(c, up_mat, (0, -0.03, toe - 0.03), (w * 0.5, 0.034, toe_round), (0.12, 0, 0), 2)

def laces(c, mat, n=5, y0=-0.005, z0=0.085, dy=0.022, dz=-0.008, w=0.022):
    for k in range(n):
        y = y0 + k * dy; z = z0 + k * dz
        box(c, mat, (0, y, z), (w * 2, 0.004, 0.006), pitch=-0.35)
        for sx in (-1, 1):
            blob(c, METAL_G, (sx * w, y, z - 0.002), (0.004, 0.004, 0.003), (0, 0, 0), 1)

def ayak(name, fn):
    for side in (1, -1):
        c = coll_new("a")
        fn(c, side)
        export(c, "ayak_%s_%s" % (name, "r" if side > 0 else "l"))

def ay_spor(c, side):   # kalın tabanlı beyaz spor ayakkabı
    shoe_base(c, TABAN_G, ANA, 0.034, 0.175, -0.095, 0.108, 0.072)
    box(c, IKINCI, (side * 0.052, -0.012, 0.03), (0.006, 0.03, 0.12), bevel=0.003)       # yan şerit
    box(c, ANA, (0, 0.035, 0.07), (0.05, 0.03, 0.09), pitch=-0.35)                       # dil
    laces(c, BAGCIK_G)
    box(c, IKINCI, (0, 0.0, -0.09), (0.09, 0.05, 0.02), bevel=0.006)                      # topuk desteği

def ay_basket(c, side):   # bilekli basketbol ayakkabısı
    shoe_base(c, TABAN_G, ANA, 0.03, 0.172, -0.092, 0.11, 0.08)
    lathe(c, ANA, [(0.063, -0.02), (0.066, 0.04), (0.064, 0.09), (0.067, 0.11)], 22, None, 1.0, 1.05)     # bilek
    lathe(c, IKINCI, [(0.067, 0.1), (0.071, 0.108), (0.066, 0.118)], 22, None, 1.0, 1.05)                  # yastıklı ağız
    blob(c, IKINCI, (side * 0.056, 0.01, 0.02), (0.008, 0.035, 0.05), (0, 0, 0), 2)                       # yan arma (düz)
    box(c, IKINCI, (0, 0.0, 0.11), (0.1, 0.03, 0.04), bevel=0.01)                                           # burun kaplaması
    box(c, DETAY, (0, 0.05, -0.065), (0.02, 0.06, 0.006))                                                    # topuk çekme kulağı
    laces(c, BAGCIK_G, 7, -0.005, 0.088, 0.02, -0.006)

def ay_klasik(c, side):   # deri klasik (oxford)
    box(c, TABAN_G, (0, -0.06, 0.04), (0.1, 0.014, 0.27), bevel=0.004)
    box(c, TABAN_G, (0, -0.062, -0.075), (0.08, 0.026, 0.06), bevel=0.004)                 # topuk
    box(c, DERI_G, (0, -0.03, 0.02), (0.094, 0.05, 0.2), bevel=0.02)
    blob(c, DERI_G, (0, -0.036, 0.13), (0.045, 0.026, 0.065), (0.1, 0, 0), 2)
    box(c, DERI_G, (0, -0.02, 0.135), (0.09, 0.004, 0.004), pitch=-0.2)                    # burun dikişi
    laces(c, BAGCIK_G, 3, -0.006, 0.07, 0.016, -0.004, 0.016)

def ay_chelsea(c, side):   # chelsea bot (lastikli yan)
    box(c, TABAN_G, (0, -0.06, 0.04), (0.104, 0.018, 0.27), bevel=0.005)
    box(c, TABAN_G, (0, -0.06, -0.075), (0.09, 0.03, 0.06), bevel=0.005)
    box(c, DERI_G, (0, -0.025, 0.02), (0.096, 0.06, 0.2), bevel=0.02)
    blob(c, DERI_G, (0, -0.032, 0.13), (0.047, 0.028, 0.068), (0.1, 0, 0), 2)
    lathe(c, DERI_G, [(0.06, -0.02), (0.06, 0.05), (0.058, 0.1), (0.06, 0.12)], 22, None, 1.0, 1.05)
    for sx in (-1, 1):
        box(c, IKINCI, (sx * 0.06, 0.06, 0.0), (0.006, 0.08, 0.045), bevel=0.003)          # yan lastik
    box(c, IKINCI, (0, 0.13, -0.056), (0.02, 0.03, 0.004))                                 # arka çekme kulağı

def ay_kosu(c, side):   # koşu ayakkabısı (renkli dalgalı taban)
    box(c, TABAN_G, (0, -0.062, 0.04), (0.11, 0.03, 0.27), bevel=0.01)
    for k in range(6):
        box(c, DETAY, (side * 0.056, -0.06, -0.06 + k * 0.045), (0.004, 0.02, 0.03), roll=0.0)  # taban dalga çizgileri
    shoe_base(c, TABAN_G, ANA, 0.0005, 0.17, -0.09, 0.102, 0.064, 0.048)
    for k in range(5):
        tube(c, IKINCI, [(side * 0.052, -0.035 + k * 0.01, -0.04 + k * 0.03), (side * 0.054, 0.0 + k * 0.006, 0.02 + k * 0.03)], 0.003, 1)
    laces(c, BAGCIK_G, 5, -0.008, 0.083, 0.02, -0.008)

def ay_terlik(c, side):   # terlik: çıplak ayak + bant
    box(c, TABAN_G, (0, -0.064, 0.045), (0.105, 0.022, 0.28), bevel=0.01)
    # ayak (ten)
    box(c, TEN_G, (0, -0.035, 0.03), (0.088, 0.04, 0.2), bevel=0.018)
    blob(c, TEN_G, (0, -0.038, 0.13), (0.044, 0.02, 0.05), (0, 0, 0), 2)
    for k in range(5):
        x = side * (-0.03 + k * 0.015)
        blob(c, TEN_G, (x, -0.045, 0.172 - abs(k - 1) * 0.006), (0.008, 0.008, 0.01), (0, 0, 0), 1)
    blob(c, TEN_G, (0, -0.03, -0.065), (0.04, 0.03, 0.035), (0, 0, 0), 2)
    # geniş bant
    vs = []
    nseg = 12
    for k in range(nseg + 1):
        a = math.pi * k / nseg
        x = math.cos(a) * 0.058; y = -0.05 + math.sin(a) * 0.048
        vs.append(G(x, y, 0.06)); vs.append(G(x, y, 0.13))
    faces = [(k * 2, k * 2 + 2, k * 2 + 3, k * 2 + 1) for k in range(nseg)]
    o = _obj(c, vs, faces, ANA)
    sol = o.modifiers.new("so", 'SOLIDIFY'); sol.thickness = 0.006
    box(c, IKINCI, (0, -0.002, 0.095), (0.07, 0.004, 0.04))                                 # bant üstü düz şerit (yazısız)

def ay_kanvas(c, side):   # kanvas düşük bilek
    box(c, TABAN_G, (0, -0.058, 0.04), (0.106, 0.026, 0.27), bevel=0.006)
    box(c, ANA, (0, -0.025, 0.02), (0.098, 0.055, 0.2), bevel=0.016)
    blob(c, TABAN_G, (0, -0.038, 0.14), (0.05, 0.028, 0.05), (0.1, 0, 0), 2)               # lastik burun kapağı
    box(c, IKINCI, (0, -0.046, 0.04), (0.108, 0.006, 0.27), bevel=0.002)                   # taban şeridi
    laces(c, BAGCIK_G, 5, -0.008, 0.08, 0.018, -0.007, 0.02)
    cyl(c, DETAY, (side * 0.052, 0.0, -0.06), 0.012, 0.003, 16, axis='X')                  # yan yuvarlak etiket (yazısız)

def ay_isbotu(c, side):   # iş botu (nubuk)
    box(c, TABAN_G, (0, -0.058, 0.045), (0.114, 0.03, 0.29), bevel=0.008)
    for k in range(9):
        box(c, TABAN_G, (0, -0.074, -0.07 + k * 0.03), (0.106, 0.008, 0.012))
    box(c, DERI_G, (0, -0.012, 0.03), (0.106, 0.075, 0.23), bevel=0.02)
    blob(c, DERI_G, (0, -0.02, 0.14), (0.055, 0.04, 0.07), (0.1, 0, 0), 2)
    lathe(c, DERI_G, [(0.062, -0.02), (0.063, 0.04), (0.06, 0.1), (0.062, 0.125)], 20, None, 1.0, 1.05)
    lathe(c, IKINCI, [(0.062, 0.12), (0.066, 0.13), (0.06, 0.14)], 20, None, 1.0, 1.05)
    box(c, IKINCI, (0, -0.042, 0.04), (0.112, 0.006, 0.27))                                # sarı dikiş bandı (welt)
    laces(c, BAGCIK_G, 6, -0.005, 0.085, 0.024, -0.006)

for fn in (ust_kot_ceket, ust_bomber, ust_kapusonlu, ust_polo, ust_forma, ust_ekose, ust_yelek, ust_kaban,
           alt_kot_dar, alt_kargo, alt_esofman, alt_jogger, alt_kumas, alt_yirtik, alt_bermuda, alt_kadife):
    fn()
for nm, f in (("spor", ay_spor), ("basket", ay_basket), ("klasik", ay_klasik), ("chelsea", ay_chelsea),
              ("kosu", ay_kosu), ("terlik", ay_terlik), ("kanvas", ay_kanvas), ("isbotu", ay_isbotu)):
    ayak(nm, f)
result = {"n": len(STATS), "tri": sum(STATS.values()), "out": OUT}
