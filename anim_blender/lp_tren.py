# HIRT LUNAPARK — F) MİNİ HIZ TRENİ "DENİZ EJDERİ" (lp_ortak.py önce çalıştırılmış olmalı)
# Modeller:
#   mini_coaster      : ray sistemi (çift ray, traversler, omurga, destek ayakları), istasyon (peron + çatı + tabela),
#                       pastel tünel, güvenlik çiti. Köken: alanın ortası zemin. Ray orta çizgisi → GODOT/ANIMATIONS/mini_coaster.json
#   coaster_car_head  : ejder başlı ön vagon (2 koltuk)       ┐ ileri −z, köken ray üstü (tekerlek teması)
#   coaster_car       : ara vagon (2 koltuk, ejder pulu sırt) ┘ Godot'ta PathFollow3D ile rayı izler (MiniCoaster_Ride)
import math, random
random.seed(88)

# ---------------------------------------------------------------- ray hattı (Godot yerel; x ±28, z ±21)
CP = [
    (-20, 1.0, 12), (-20, 1.0, 2), (-20, 1.0, -6),          # istasyon düzlüğü (batı, -z yönüne)
    (-19, 2.2, -12), (-15, 4.4, -16.5), (-9, 6.0, -18),       # kaldırma tepesi
    (-2, 6.2, -18), (4, 3.2, -17), (10, 1.2, -16.5),          # iniş
    (17, 2.6, -15), (22, 3.0, -10), (23, 2.2, -3),            # doğu virajı (hafif yükseliş)
    (21, 1.0, 4), (16, 0.9, 9),                              # alçak (tünel girişi)
    (9, 0.9, 12.5), (2, 2.6, 15), (-5, 3.4, 16),              # tünelden çıkış + küçük tepe
    (-11, 2.0, 17.5), (-16, 1.2, 17), (-19.5, 1.0, 15),      # dönüş, istasyona yaklaşma
]

def catmull(pts, n_per):
    out = []
    N = len(pts)
    for i in range(N):
        p0, p1, p2, p3 = [Vector(pts[(i + k - 1) % N]) for k in range(4)]
        for s in range(n_per):
            t = s / n_per
            t2, t3 = t * t, t * t * t
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3))
    return out

path = catmull(CP, 24)
# eşit aralıklı yeniden örnekleme (0.5 m)
cum = [0.0]
for i in range(1, len(path) + 1):
    cum.append(cum[-1] + (path[i % len(path)] - path[i - 1]).length)
TOTAL = cum[-1]
STEP = 0.5
samples = []
j = 0
d = 0.0
while d < TOTAL - 1e-3:
    while cum[j + 1] < d:
        j += 1
    a = path[j]; b = path[(j + 1) % len(path)]
    t = (d - cum[j]) / max(1e-6, cum[j + 1] - cum[j])
    samples.append(a.lerp(b, t))
    d += STEP
NS = len(samples)

def frame(i):
    p = samples[i]
    tng = (samples[(i + 1) % NS] - samples[i - 1]).normalized()
    side = tng.cross(Vector((0, 1, 0))).normalized()
    up = side.cross(tng).normalized()
    return p, tng, side, up

TUNEL = (int(NS * 0.62), int(NS * 0.70))   # tünel aralığı (örnek indeksi) — aşağıda yükseklikten kontrol edilir

sahne("LP_MiniCoaster")
C = koleksiyon("MiniCoaster")
kok = bos(C, "MiniCoaster", (0, 0, 0), boyut=2.0)
RAIL = 0.42
with Parca(C) as p:
    # raylar + omurga
    for off in (-RAIL, RAIL):
        pts = []
        for i in range(NS + 1):
            pp, tg, sd, up = frame(i % NS)
            pts.append(tuple(pp + sd * off))
        p.tube(CELIK, pts, 0.055, 2)
    spine = []
    for i in range(NS + 1):
        pp, tg, sd, up = frame(i % NS)
        spine.append(tuple(pp - up * 0.35))
    p.tube(PEMBE, spine, 0.16, 3)
    # traversler (her 0.8 m) ve omurga bağlantısı
    for i in range(0, NS, 2):
        pp, tg, sd, up = frame(i)
        a = pp - sd * (RAIL + 0.05) - up * 0.07
        b = pp + sd * (RAIL + 0.05) - up * 0.07
        p.rod(CELIK_K, a, b, 0.04, 6)
        if i % 4 == 0:
            p.rod(CELIK_K, pp - up * 0.07, pp - up * 0.33, 0.035, 6)
    # destek ayakları (her 4 m; yüksek kesimlerde çift ayak + çapraz)
    for i in range(0, NS, 8):
        pp, tg, sd, up = frame(i)
        base_y = 0.05
        h = pp.y - 0.4
        if h < 0.5:
            p.box(BETON, (pp.x, 0.2, pp.z), (0.7, 0.4, 0.7))
            continue
        if h > 2.5:
            for s in (-0.9, 0.9):
                f = pp + sd * s
                p.rod(TURKUAZ, (f.x, base_y, f.z), (pp.x, pp.y - 0.45, pp.z), 0.13, 10)
                p.box(BETON, (f.x, 0.15, f.z), (0.6, 0.3, 0.6))
            mid = pp.y * 0.5
            p.rod(TURKUAZ, (pp.x - sd.x * 0.6, mid, pp.z - sd.z * 0.6), (pp.x + sd.x * 0.6, mid, pp.z + sd.z * 0.6), 0.07)
        else:
            p.rod(TURKUAZ, (pp.x, base_y, pp.z), (pp.x, pp.y - 0.45, pp.z), 0.14, 10)
            p.box(BETON, (pp.x, 0.15, pp.z), (0.6, 0.3, 0.6))
    # istasyon: peron (x −23…−17, z −8…13), çatı, ayaklar, tabela, giriş merdiveni
    p.box(KREM, (-23.2, 0.6, 2.5), (3.4, 1.2, 22.0), bevel=0.05)
    p.box(AHSAP_A, (-23.2, 1.22, 2.5), (3.4, 0.05, 22.0))
    p.box(SARI, (-21.55, 1.24, 2.5), (0.12, 0.02, 22.0))       # sarı emniyet çizgisi
    for z in (-8.0, -2.5, 3.0, 8.5, 13.0):
        for x in (-24.6, -17.6):
            p.cyl(BEYAZ, (x, 2.6, z), 0.12, 4.0, 12)
    p.box(TURKUAZ, (-21.1, 4.7, 2.5), (8.4, 0.25, 23.0), bevel=0.06)
    for k in range(18):   # çatı üstü dalgalı saçak
        z = -8.6 + k * 1.25
        p.box(PASTELLER[k % len(PASTELLER)], (-16.9, 4.35, z), (0.05, 0.5, 1.2))
        p.box(PASTELLER[(k + 2) % len(PASTELLER)], (-25.3, 4.35, z), (0.05, 0.5, 1.2))
    for s in range(5):    # peron merdiveni (doğu yüzü değil: batı yüzü, ziyaretçi tarafı)
        p.box(KREM, (-25.2 - s * 0.35, 1.0 - s * 0.24, 9.5), (0.35, 0.2, 2.2))
    p.box(PEMBE, (-21.1, 5.5, 13.2), (6.5, 1.3, 0.2), bevel=0.1)
    p.text(KREM, "DENİZ EJDERİ", (-21.1, 5.5, 13.32), size=0.62, depth=0.05, font=yuvarlak_font())
    # tünel: düşük kesimi saran pastel kemer (yarım silindir dilimleri, çizgili) + giriş ağızları
    lo = [i for i in range(NS) if samples[i].y < 1.15 and samples[i].x > 0 and samples[i].z > 2]
    if lo:
        i0, i1 = lo[0], lo[-1]
        for i in range(i0, i1 + 1, 2):
            pp, tg, sd, up = frame(i)
            yaw = math.atan2(tg.x, tg.z)
            for k in range(12):
                a0 = math.pi * k / 12; a1 = math.pi * (k + 1) / 12
                rr = 2.0
                c0 = pp + sd * (math.cos(a0) * rr) + Vector((0, math.sin(a0) * rr - 0.2, 0))
                c1 = pp + sd * (math.cos(a1) * rr) + Vector((0, math.sin(a1) * rr - 0.2, 0))
                c0b = c0 + tg * 1.02; c1b = c1 + tg * 1.02
                mat = PEMBE if ((i // 2) % 2 == 0) else LILA
                p.add(_obj(C, [G(*c0), G(*c1), G(*c1b), G(*c0b)], [(0, 1, 2, 3)], mat))
        for ii in (i0, i1):
            pp, tg, sd, up = frame(ii)
            for k in range(13):
                a = math.pi * k / 12
                pt = pp + sd * (math.cos(a) * 2.15) + Vector((0, math.sin(a) * 2.15 - 0.2, 0))
                p.sphere(SARI, tuple(pt), 0.16, 8, 6)
    # güvenlik çiti (alan çevresi; istasyon girişi batıda açık)
    fence = [(-27, -21), (27, -21), (27, 21), (-27, 21)]
    for k in range(4):
        a, b = fence[k], fence[(k + 1) % 4]
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        n = int(L / 2.0)
        for s in range(n):
            t0, t1 = s / n, (s + 1) / n
            x0, z0 = a[0] + (b[0] - a[0]) * t0, a[1] + (b[1] - a[1]) * t0
            x1, z1 = a[0] + (b[0] - a[0]) * t1, a[1] + (b[1] - a[1]) * t1
            if k == 2 and min(x0, x1) >= -27.5 and max(x0, x1) <= -21.0:
                continue        # kuzeybatı köşesinde giriş ağzı (istasyon merdivenine)
            p.rod(BEYAZ, (x0, 1.0, z0), (x1, 1.0, z1), 0.035)
            p.rod(BEYAZ, (x0, 0.5, z0), (x1, 0.5, z1), 0.025)
            p.rod(BEYAZ, (x0, 0.0, z0), (x0, 1.05, z0), 0.04)
st = p.bitir("Static", kok)
lamps = []
for z in range(-8, 14, 2):
    for x in (-24.9, -17.3):
        lamps.append(sphere(C, LEDLER[(z // 2) % 3], (x, 4.55, z), 0.1, 6, 4))
for i in range(0, NS, 6):
    pp, tg, sd, up = frame(i)
    lamps.append(sphere(C, LEDLER[(i // 6) % 3], tuple(pp - up * 0.35 + sd * 0.2), 0.07, 6, 4))
birlestir(C, lamps, "CoasterLights", kok)
disa_aktar(C, "mini_coaster", kok)
blend_kaydet("mini_coaster")
veri_yaz("mini_coaster", {"nokta_arasi_m": STEP, "uzunluk_m": round(TOTAL, 2), "istasyon_z": [-6.0, 12.0],
                          "noktalar": [[round(v.x, 3), round(v.y, 3), round(v.z, 3)] for v in samples]})

# ---------------------------------------------------------------- vagonlar
def vagon(ad, bas):
    sahne("LP_" + ad)
    C2 = koleksiyon(ad)
    k2 = bos(C2, ad, (0, 0, 0), boyut=1.0)
    with Parca(C2) as p:
        # şasi + tekerlek blokları (raya oturur)
        p.box(DOKUM, (0, 0.18, 0), (1.15, 0.16, 1.7), bevel=0.04)
        for sx in (-RAIL, RAIL):
            for sz in (-0.55, 0.55):
                p.cyl(CELIK_K, (sx, 0.08, sz), 0.1, 0.12, 12, axis='X')
        # gövde: turkuaz ejder pulu, krem karın, yastıklı iki koltuk
        p.box(TURKUAZ, (0, 0.55, 0), (1.3, 0.6, 1.9), bevel=0.22)
        p.box(KREM, (0, 0.32, 0), (1.32, 0.15, 1.92), bevel=0.06)
        for z in (-0.4, 0.45):
            p.box(PEMBE, (0, 0.72, z), (0.95, 0.12, 0.62), bevel=0.05)
            p.box(PEMBE, (0, 1.02, z + 0.3), (0.95, 0.5, 0.12), bevel=0.05)
            p.rod(SARI, (-0.45, 1.05, z - 0.25), (0.45, 1.05, z - 0.25), 0.03)        # emniyet barı
        for k in range(4):   # sırt pulları
            p.cyl(NANE, (0, 0.95, -0.75 + k * 0.5), 0.13, 0.28, 4, r2=0.01, smooth=False)
        if bas:
            # ejder başı: kafa, burun, gözler, boynuzlar, yanak pembesi
            p.blob(TURKUAZ, (0, 1.05, -1.25), (0.95, 0.75, 0.9))
            p.blob(NANE, (0, 0.9, -1.75), (0.62, 0.42, 0.55))
            for sx in (-0.25, 0.25):
                p.sphere(BEYAZ, (sx, 1.25, -1.62), 0.13, 10, 6)
                p.sphere(DOKUM, (sx, 1.27, -1.73), 0.06, 8, 5)
                p.cyl(SARI, (sx * 1.2, 1.55, -1.15), 0.06, 0.4, 8, r2=0.01, pitch=-0.4)
                p.sphere(PEMBE, (sx * 1.6, 1.0, -1.55), 0.08, 8, 5, sz=0.4)
                p.sphere(DOKUM, (sx * 0.4, 0.95, -2.02), 0.035, 6, 4)
            p.sphere(LED_SARI, (0, 0.62, -1.9), 0.07, 6, 4)
        else:
            p.cyl(TURKUAZ, (0, 0.6, 1.05), 0.2, 0.4, 10, r2=0.06, axis='Z')     # kuyruk bağlantısı
    p.bitir(ad + "Mesh", k2)
    koltuk(C2, "SeatAnchor_0", (0, 0.78, -0.42), (0, -1), k2)
    koltuk(C2, "SeatAnchor_1", (0, 0.78, 0.43), (0, -1), k2)
    disa_aktar(C2, ad, k2)
    blend_kaydet(ad)

vagon("coaster_car_head", True)
vagon("coaster_car", False)
print("TREN_TAMAM", NS, round(TOTAL, 1), ISTAT)
