# HIRT LUNAPARK — E) KORSAN GEMİSİ (lp_ortak.py önce çalıştırılmış olmalı)
# Köken: zemin ortası. Gemi x ekseni boyunca uzanır; x-y düzleminde sallanır (mil Godot z ekseni, y=11).
# Hiyerarşi: PirateShip
#              ├─ Static       (iki A-çerçeve ayak, mil, biniş platformu, merdiven, korkuluk, kulübe, tabela)
#              └─ Ship [pivot: mil] ← PirateShip_Swing (±50°, 7 sn, döngü)
#                   ├─ ShipMesh (kollar, gövde, sıralar, direk, yelken, bayrak, pruva figürü), ShipLights
#                   └─ SeatAnchor_r_s (6 sıra × 3 koltuk; sıralar gemi ortasına bakar)
import math, random
random.seed(66)
PIV = 11.0
L2 = 7.2            # yarım boy
DECK = 2.0          # güverte (gemi dik dururken) yüksekliği
AMP = math.radians(50)
PER = 7.0

sahne("LP_PirateShip")
C = koleksiyon("PirateShip")
kok = bos(C, "PirateShip", (0, 0, 0), boyut=2.0)

# ============================================================== STATİK
with Parca(C) as p:
    for sz in (-1, 1):
        top = (0, PIV, sz * 3.0)
        for sx in (-1, 1):
            foot = (sx * 6.8, 0.3, sz * 4.4)
            p.rod(CELIK_K, foot, top, 0.32, 14)
            p.box(BETON, (foot[0], 0.25, foot[2]), (1.4, 0.5, 1.4), bevel=0.05)
        p.rod(CELIK_K, (-3.6, 5.6, sz * 3.7), (3.6, 5.6, sz * 3.7), 0.18)
        p.cyl(DOKUM, (0, PIV, sz * 3.0), 0.75, 0.9, 20, axis='Z')
    p.cyl(CELIK, (0, PIV, 0), 0.32, 6.4, 18, axis='Z')
    # biniş platformu + iki uç merdiveni + korkuluk
    p.box(AHSAP_A, (0, 0.55, 0), (13.0, 0.3, 7.6), bevel=0.04)
    p.box(LACIVERT, (0, 0.2, 0), (12.8, 0.4, 7.4))
    for sx in (-1, 1):
        for s in range(3):
            p.box(AHSAP_A, (0, 0.18 * (s + 1) - 0.05, sx * (3.8 + (3 - s) * 0.35)), (3.0, 0.18, 0.35))
    for sz in (-1, 1):
        for x0, x1 in ((-6.4, -1.6), (1.6, 6.4)):
            p.rod(KREM, (x0, 1.7, sz * 3.75), (x1, 1.7, sz * 3.75), 0.045)
            for x in (x0, (x0 + x1) / 2, x1):
                p.rod(KREM, (x, 0.7, sz * 3.75), (x, 1.75, sz * 3.75), 0.045)
    # kulübe + tabela
    p.box(SEFTALI, (7.8, 1.3, -3.5), (2.0, 2.4, 1.8), bevel=0.05)
    p.box(CAM, (7.8, 1.55, -2.58), (1.4, 0.9, 0.04))
    p.box(KIRMIZI, (7.8, 2.62, -3.5), (2.4, 0.22, 2.2), bevel=0.05)
    for sx in (-1, 1):
        p.cyl(AHSAP, (sx * 2.2 + 0.0, 1.6, 5.2), 0.1, 3.2, 10)
    p.box(AHSAP, (0, 3.1, 5.2), (4.8, 0.8, 0.15), bevel=0.05)
    p.text(SARI, "KORSAN GEMİSİ", (0, 3.08, 5.29), size=0.42, depth=0.04, font=yuvarlak_font())
st = p.bitir("Static", kok)

# ============================================================== GEMİ
ship = bos(C, "Ship", (0, PIV, 0), parent=kok, boyut=1.5)

def gunwale(x):
    return DECK + 0.9 + 0.75 * (x / L2) ** 2       # uçlara doğru yükselen borda

def halfw(x):
    return 2.15 * max(0.05, (1 - (abs(x) / (L2 + 0.4)) ** 2.2)) ** 0.5

def keel(x):
    return DECK - 0.55 + 0.6 * (x / L2) ** 4

with Parca(C) as p:
    # kollar: milden gövdeye (4 adet, iki yanda V)
    for sz in (-1, 1):
        for sx in (-1, 1):
            p.rod(CELIK, (0, PIV, sz * 2.6), (sx * 3.2, DECK + 0.6, sz * 1.9), 0.18, 12)
        p.rod(CELIK, (-1.6, (PIV + DECK) / 2 + 0.6, sz * 2.25), (1.6, (PIV + DECK) / 2 + 0.6, sz * 2.25), 0.1)
    p.cyl(CELIK_K, (0, PIV, 0), 0.5, 5.4, 18, axis='Z')
    # gövde: istasyonlardan örülmüş kesitler (U profil)
    NS, NP = 25, 10
    verts = []; faces = []
    rows = []
    for i in range(NS):
        x = -L2 + 2 * L2 * i / (NS - 1)
        hw, kz, gw = halfw(x), keel(x), gunwale(x)
        row = []
        for j in range(NP):
            a = math.pi * j / (NP - 1)            # 0: sol borda, π: sağ borda
            z = -math.cos(a) * hw
            y = gw - math.sin(a) * (gw - kz)
            row.append(len(verts)); verts.append(G(x, y, z))
        rows.append(row)
    for i in range(NS - 1):
        for j in range(NP - 1):
            faces.append((rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]))
    hull = _obj(C, verts, faces, KIRMIZI, "govde")
    for pl in hull.data.polygons:
        pl.use_smooth = True
    p.add(hull)
    # su hattı şeridi (krem) + borda altın kuşağı
    p.tube(KREM, [(x, keel(x) + 0.55 + 0.15 * (x / L2) ** 2, -halfw(x) * 0.99) for x in [(-L2 + 2 * L2 * k / 30) for k in range(31)]], 0.07)
    p.tube(KREM, [(x, keel(x) + 0.55 + 0.15 * (x / L2) ** 2, halfw(x) * 0.99) for x in [(-L2 + 2 * L2 * k / 30) for k in range(31)]], 0.07)
    for sz in (-1, 1):
        p.tube(ALTIN, [(x, gunwale(x), sz * halfw(x)) for x in [(-L2 + 2 * L2 * k / 30) for k in range(31)]], 0.09)
        # lumbozlar
        for k in range(7):
            x = -4.5 + k * 1.5
            p.cyl(ALTIN, (x, DECK + 0.4, sz * halfw(x) * 1.0), 0.16, 0.06, 14, axis='Z')
            p.cyl(LACIVERT, (x, DECK + 0.4, sz * (halfw(x) + 0.02)), 0.11, 0.06, 14, axis='Z')
    # uç kasaraları (kıç ve pruva yüksek duvar)
    for sx in (-1, 1):
        x = sx * (L2 - 0.2)
        p.box(TURKUAZ, (x, gunwale(x) - 0.3, 0), (0.25, 1.1, halfw(x) * 1.6), bevel=0.06)
        p.box(ALTIN, (x + sx * 0.05, gunwale(x) + 0.28, 0), (0.3, 0.12, halfw(x) * 1.7))
    # pruva figürü (+x): altın yunus başı
    p.blob(ALTIN, (L2 + 0.45, gunwale(L2) - 0.2, 0), (0.9, 0.38, 0.35), rot=(0, math.pi / 2, 0.5))
    p.sphere(DOKUM, (L2 + 0.7, gunwale(L2) - 0.05, 0.14), 0.04, 6, 4)
    p.sphere(DOKUM, (L2 + 0.7, gunwale(L2) - 0.05, -0.14), 0.04, 6, 4)
    # sıralar: 6 sıra (ortaya bakar, uçlara doğru amfi gibi yükselir), her sırada 3 kişilik yastıklı bank
    rows_x = [-5.6, -3.9, -2.2, 2.2, 3.9, 5.6]
    for x in rows_x:
        sx = 1 if x > 0 else -1
        fy = DECK + 0.1 + 0.18 * (abs(x) - 2.2)
        p.box(AHSAP_A, (x, fy, 0), (1.5, 0.12, halfw(x) * 1.8))                  # sıra tabanı
        p.box(TURKUAZ if abs(x) < 3 else PEMBE, (x + sx * 0.25, fy + 0.35, 0), (0.55, 0.12, halfw(x) * 1.7), bevel=0.04)
        p.box(KREM, (x + sx * 0.55, fy + 0.75, 0), (0.12, 0.85, halfw(x) * 1.7), bevel=0.04)
        p.rod(ALTIN, (x - sx * 0.25, fy + 0.85, -halfw(x) * 0.8), (x - sx * 0.25, fy + 0.85, halfw(x) * 0.8), 0.035)   # tutunma barı
    # orta direk + yelken + bayrak
    p.cyl(AHSAP, (0, DECK + 3.2, 0), 0.16, 6.0, 12)
    p.cyl(AHSAP, (0, DECK + 4.6, 0), 0.07, 4.2, 8, axis='Z')
    p.blob(KREM, (0, DECK + 3.4, 0.0), (0.14, 2.3, 3.6), rot=(0, 0, 0), sub=2)
    p.blob(KIRMIZI, (0, DECK + 3.4, 0.0), (0.16, 0.5, 3.5), rot=(0, 0, 0), sub=1)
    p.cyl(AHSAP, (0, DECK + 6.0, 0), 0.4, 0.3, 12)          # gözcü sepeti
    p.box(DOKUM, (0.0, DECK + 6.5, 0.45), (0.04, 0.55, 0.8))     # bayrak
    p.sphere(BEYAZ, (0.03, DECK + 6.55, 0.45), 0.13, 10, 6, sz=0.6)
    for sz in (-0.06, 0.06):
        p.sphere(DOKUM, (0.04, DECK + 6.58, 0.45 + sz), 0.03, 6, 4)
    # halatlar (direk tepesinden uçlara)
    for sx in (-1, 1):
        for sz in (-1, 1):
            p.tube(AHSAP_A, [(0, DECK + 5.8, 0), (sx * (L2 - 0.6), gunwale(sx * (L2 - 0.6)) + 0.1, sz * 0.4)], 0.02)
sh = p.bitir("ShipMesh", ship)
# ışıklar: borda boyunca ampuller, kollarda dizi
lamps = []
for sz in (-1, 1):
    for k in range(29):
        x = -L2 + 0.25 + (2 * L2 - 0.5) * k / 28
        lamps.append(sphere(C, LEDLER[k % 3], (x, gunwale(x) + 0.14, sz * halfw(x)), 0.07, 6, 4))
    for sx in (-1, 1):
        for j in range(1, 12):
            t = j / 12
            lamps.append(sphere(C, LED_SICAK, (sx * 3.2 * t, PIV + (DECK + 0.6 - PIV) * t, sz * (2.6 + (1.9 - 2.6) * t + 0.2)), 0.07, 6, 4))
birlestir(C, lamps, "ShipLights", ship)
# koltuklar: her sırada 3 (z = −0.85, 0, 0.85), ortaya bakar
seats = []
for ri, x in enumerate(rows_x):
    sx = 1 if x > 0 else -1
    fy = DECK + 0.1 + 0.18 * (abs(x) - 2.2)
    for si, z in enumerate((-0.85, 0.0, 0.85)):
        koltuk(C, "SeatAnchor_%d_%d" % (ri, si), (x + sx * 0.25, fy + 0.42, z), (-sx, 0), ship)
        seats.append("SeatAnchor_%d_%d" % (ri, si))

# ============================================================== ANİMASYON: PirateShip_Swing (sinüs, ±50°)
keys = []
N = 24
for k in range(N + 1):
    t = PER * k / N
    keys.append((t, AMP * math.sin(2 * math.pi * t / PER)))
anim(ship, "PirateShip_Swing", keys, index=GZ, interp='BEZIER')

disa_aktar(C, "pirate_ship", kok)
blend_kaydet("pirate_ship")
veri_yaz("pirate_ship", {"anim": {"PirateShip_Swing": {"sure": PER, "dongu": True, "genlik_derece": 50}}, "koltuklar": seats})
print("KORSAN_TAMAM", ISTAT)
