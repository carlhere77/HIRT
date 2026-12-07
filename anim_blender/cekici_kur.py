# HIRT v1.1.0 — Yol yardım çekicisi (sabit dekor, Blender 5.x). v086_kur.py yardımcıları (cakal3_kur.py başı üzerinden).
# Godot ekseni: köken yer seviyesinde gövde ortası, ön −z (oyunun araçlarıyla aynı yön), genişlik x.
#   kabin (beyaz/turuncu şerit), ızgara, farlar, aynalar, tepe turuncu ikaz lambası, kasa (eğimli platform, rampa uçları),
#   vinç makarası + halat + kanca, yan dolaplar, çamurluklar, 6 tekerlek, arka ikaz şeritleri. Yazı yok.
import os, math, random
_HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else os.path.expanduser("~/Downloads/HIRT_cakal3")
_C3 = os.path.join(_HERE, "cakal3_kur.py")
_c3 = open(_C3, encoding="utf-8").read()
_c3 = _c3[:_c3.index("# ------------------------------------------------------------------------------------------- kafa şekli")]
_c3 = _c3.replace('SC_NAME = "HIRT_cakal3"', 'SC_NAME = "HIRT_cekici"')
exec(compile(_c3, _C3, "exec"), globals())
OUT = os.path.join(os.path.expanduser("~"), "Downloads", "HIRT_giyim", "cekici")
os.makedirs(OUT, exist_ok=True)

BEYAZ_K = M("govde", (0.93, 0.93, 0.9), 0.35, 0.1)
TURUNCU_K = M("serit", (0.98, 0.45, 0.05), 0.4)
SIYAH_K = M("siyah", (0.05, 0.05, 0.055), 0.6)
GRI_K = M("kasa", (0.42, 0.43, 0.45), 0.45, 0.6)
KROM_K = M("krom", (0.8, 0.8, 0.82), 0.15, 1.0)
CAM_K = M("cam", (0.15, 0.2, 0.25), 0.05, 0.3)
LASTIK_K = M("lastik", (0.03, 0.03, 0.03), 0.9)
JANT_K = M("jant", (0.6, 0.6, 0.62), 0.3, 0.8)
FAR_K = M("far", (1.0, 0.97, 0.88), 0.1, emit=1.5)
IKAZ_K = M("ikaz", (1.0, 0.55, 0.05), 0.2, emit=2.5)
STOP_K = M("stop", (0.9, 0.05, 0.05), 0.2, emit=1.2)

def wheel(c, x, z, r=0.5, w=0.32):
    cyl(c, LASTIK_K, (x, r, z), r, w, 24, axis='X')
    cyl(c, JANT_K, (x + (w * 0.5 + 0.005) * (1 if x > 0 else -1), r, z), r * 0.55, 0.02, 16, axis='X')

def cekici():
    c = coll_new("cekici")
    # şasi
    box(c, SIYAH_K, (0, 0.62, 0.2), (1.0, 0.25, 6.6))
    # kabin (önde, −z)
    box(c, BEYAZ_K, (0, 1.55, -2.55), (2.3, 1.9, 1.9), bevel=0.08)
    box(c, BEYAZ_K, (0, 1.05, -3.35), (2.3, 0.9, 0.5), bevel=0.06)                  # burun
    box(c, CAM_K, (0, 2.0, -3.505), (2.0, 0.85, 0.02))                              # ön cam
    for sx in (-1, 1):
        box(c, CAM_K, (sx * 1.155, 2.0, -2.6), (0.02, 0.75, 1.1))                    # yan cam
        box(c, TURUNCU_K, (sx * 1.16, 1.25, -2.55), (0.02, 0.18, 1.9))               # yan şerit
        box(c, SIYAH_K, (sx * 1.25, 2.05, -3.2), (0.06, 0.32, 0.18))                 # ayna
        box(c, KROM_K, (sx * 1.25, 2.05, -3.11), (0.05, 0.28, 0.02))
        box(c, FAR_K, (sx * 0.85, 1.05, -3.61), (0.36, 0.18, 0.02))                  # far
        box(c, SIYAH_K, (sx * 1.16, 1.75, -1.95), (0.02, 0.06, 0.5))                 # kapı kolu bandı
    box(c, KROM_K, (0, 1.05, -3.61), (1.1, 0.42, 0.02))                              # ızgara
    for k in range(5):
        box(c, SIYAH_K, (0, 0.9 + k * 0.075, -3.615), (1.05, 0.02, 0.012))
    box(c, SIYAH_K, (0, 0.62, -3.62), (2.3, 0.22, 0.12), bevel=0.03)                 # tampon
    box(c, TURUNCU_K, (0, 0.62, -3.69), (2.2, 0.06, 0.01))
    # tepe ikaz lambası
    box(c, SIYAH_K, (0, 2.55, -2.6), (1.6, 0.08, 0.3))
    for sx in (-0.55, -0.18, 0.18, 0.55):
        box(c, IKAZ_K, (sx, 2.66, -2.6), (0.3, 0.14, 0.26), bevel=0.03)
    # kasa: eğimli platform (arka uç yere yakın) — yeni boşaltılmış
    L = 4.7
    tilt = math.radians(7)
    zc = 0.75
    box(c, GRI_K, (0, 1.12 - math.sin(tilt) * 0.0, zc + 0.35), (2.35, 0.12, L), pitch=-tilt, bevel=0.02)
    for sx in (-1, 1):
        box(c, KROM_K, (sx * 1.17, 1.25, zc + 0.35), (0.06, 0.16, L), pitch=-tilt)   # yan korkuluk
        for k in range(5):
            box(c, TURUNCU_K if k % 2 == 0 else BEYAZ_K, (sx * 1.21, 1.24 + math.sin(tilt) * (k - 2) * 0.9, zc + 0.35 + (k - 2) * 0.9), (0.02, 0.1, 0.88), pitch=-tilt)
    # rampa uçları (arkada yere inen)
    for sx in (-0.7, 0.7):
        box(c, GRI_K, (sx, 0.55, 3.15), (0.5, 0.06, 0.9), pitch=-0.5)
    # vinç makarası + halat + kanca (kasanın önünde)
    cyl(c, SIYAH_K, (0, 1.45, -1.35), 0.18, 0.9, 20, axis='X')
    cyl(c, KROM_K, (0, 1.45, -1.35), 0.12, 0.92, 20, axis='X')
    tube(c, SIYAH_K, [(0, 1.45, -1.2), (0, 1.3, 0.8), (0, 1.0, 2.6), (0, 0.45, 3.4)], 0.015, 1)
    box(c, KROM_K, (0, 0.38, 3.45), (0.08, 0.14, 0.05))
    # kabin arkası direk + çalışma lambası
    for sx in (-1, 1):
        box(c, SIYAH_K, (sx * 1.0, 1.9, -1.55), (0.1, 1.2, 0.1))
        box(c, FAR_K, (sx * 1.0, 2.55, -1.5), (0.18, 0.12, 0.08))
    # yan dolaplar
    for sx in (-1, 1):
        box(c, GRI_K, (sx * 1.0, 0.75, 0.4), (0.35, 0.45, 1.3), bevel=0.02)
        box(c, KROM_K, (sx * 1.18, 0.82, 0.4), (0.01, 0.04, 0.5))
    # çamurluklar + tekerlekler (1 ön, 2 arka aks)
    for (z, r) in ((-2.6, 0.52), (1.4, 0.52), (2.45, 0.52)):
        for sx in (-1, 1):
            wheel(c, sx * 1.02, z, r)
            box(c, SIYAH_K, (sx * 1.05, 1.1, z), (0.42, 0.06, 1.1), bevel=0.02)
    # arka stop + ikaz şeridi
    for sx in (-1, 1):
        box(c, STOP_K, (sx * 0.95, 0.85, 3.52), (0.25, 0.14, 0.03))
    box(c, TURUNCU_K, (0, 0.7, 3.53), (1.4, 0.1, 0.02))
    export(c, "cekici")

cekici()
result = {"stats": STATS, "out": OUT}
