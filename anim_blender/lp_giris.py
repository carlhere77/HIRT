# HIRT LUNAPARK — A) GİRİŞ KAPISI (lp_ortak.py önce çalıştırılmış olmalı)
# Köken: kapı ağzının ortası zemin; dış yüz (bulvar tarafı) +z. Genişlik x: −8…8.
#   iki pastel kule (soğan kubbeli, bayraklı), yay kemer + "HIRT LUNAPARK" 3B harfli tabela, kemer ampulleri,
#   kule tabanlarında camlı bilet gişeleri, 4 turnike + bariyer, kemer altında flama zinciri, gece ışıkları
#   Park_Lights: kemer ampulleri (malzeme grupları, Godot'ta kovalar); Park_Decoration: flamalar hafifçe sallanır.
import math
sahne("LP_Gate")
C = koleksiyon("Gate")
kok = bos(C, "Gate", (0, 0, 0), boyut=2.0)
F = kalin_font()
FY = yuvarlak_font()
TX = 7.0
with Parca(C) as p:
    for sx in (-1, 1):
        x = sx * TX
        # kule gövdesi: dikey pastel şeritli silindir
        for k in range(16):
            t0 = 2 * math.pi * k / 16
            p.box(PEMBE if k % 2 == 0 else KREM, (x + math.cos(t0 + math.pi / 16) * 1.42, 4.2, math.sin(t0 + math.pi / 16) * 1.42), (0.58, 8.4, 0.1), yaw=-(t0 + math.pi / 16) + math.pi / 2)
        p.cyl(KREM, (x, 4.2, 0), 1.38, 8.4, 24)
        p.cyl(TURKUAZ, (x, 0.35, 0), 1.75, 0.7, 24)
        p.cyl(ALTIN, (x, 8.45, 0), 1.65, 0.25, 24)
        p.cyl(TURKUAZ, (x, 8.7, 0), 1.7, 0.3, 24)
        # mazgallı balkon + soğan kubbe + bayrak
        for k in range(12):
            t = 2 * math.pi * k / 12
            p.box(KREM, (x + math.cos(t) * 1.6, 9.1, math.sin(t) * 1.6), (0.5, 0.5, 0.25), yaw=-t + math.pi / 2)
        p.lathe(PEMBE_K, [(1.3, 9.0), (1.5, 9.6), (1.45, 10.3), (1.1, 10.9), (0.55, 11.5), (0.15, 12.0), (0.02, 12.3)], 32, c=(x, 0, 0))
        p.lathe(ALTIN, [(0.12, 12.2), (0.18, 12.4), (0.0, 12.6)], 12, c=(x, 0, 0))
        p.cyl(BEYAZ, (x, 13.2, 0), 0.03, 1.4, 6)
        p.box(TURKUAZ if sx < 0 else SARI, (x + 0.35, 13.6, 0), (0.7, 0.42, 0.02))
        # bilet gişesi (kule tabanında, dışa bakan camlı pencere) + tente
        p.box(LILA, (x - sx * 0.2, 1.4, 1.35), (1.9, 2.0, 0.5), bevel=0.05)
        p.box(CAM, (x - sx * 0.2, 1.6, 1.62), (1.4, 0.9, 0.04))
        p.box(KREM, (x - sx * 0.2, 1.05, 1.68), (1.6, 0.08, 0.3))
        p.text(PEMBE_K, "BİLET", (x - sx * 0.2, 2.25, 1.62), size=0.28, depth=0.02, font=FY)
        for k in range(6):
            p.box(PEMBE if k % 2 == 0 else KREM, (x - sx * 0.2 - 0.8 + k * 0.32, 2.65, 1.85), (0.32, 0.06, 0.8), pitch=-0.35)
        # pencereler (kule üst gövdesi)
        for y in (4.5, 6.6):
            p.box(ACIK_MAVI, (x, y, 1.39), (0.6, 0.9, 0.05), bevel=0.1)
            p.box(ALTIN, (x, y, 1.41), (0.72, 1.02, 0.02))
    # kemer: iki katlı yay (pastel + altın kenar), tabela panosu
    def yay(y0, rise, half, rr, mat, z=0.0, n=40):
        pts = [(-half + 2 * half * k / n, y0 + rise * math.sin(math.pi * k / n), z) for k in range(n + 1)]
        p.tube(mat, pts, rr, 2)
        return pts
    for z in (-0.25, 0.25):
        yay(8.2, 2.2, TX - 1.2, 0.18, TURKUAZ, z)
        yay(7.6, 1.8, TX - 1.2, 0.12, ALTIN, z)
    for k in range(13):
        x = -TX + 1.2 + (2 * TX - 2.4) * k / 12
        y0 = 7.6 + 1.8 * math.sin(math.pi * k / 12)
        y1 = 8.2 + 2.2 * math.sin(math.pi * k / 12)
        p.rod(KREM, (x, y0, 0), (x, y1, 0), 0.06)
    # tabela: fistolu krem pano + pembe çerçeve + 3B harfler
    p.box(PEMBE, (0, 6.3, 0.15), (11.2, 2.2, 0.3), bevel=0.25)
    p.box(KREM, (0, 6.3, 0.22), (10.6, 1.75, 0.3), bevel=0.2)
    for k in range(14):
        x = -5.2 + k * 0.8
        p.sphere(PEMBE, (x, 5.15, 0.15), 0.28, 10, 6, sy=0.6)
    p.text(LACIVERT, "HIRT", (0, 6.75, 0.42), size=1.05, depth=0.12, font=F)
    p.text(PEMBE_K, "LUNAPARK", (0, 5.85, 0.42), size=0.72, depth=0.1, font=FY)
    p.text(LACIVERT, "HIRT", (0, 6.75, -0.12), size=1.05, depth=0.12, font=F, yaw=math.pi)
    p.text(PEMBE_K, "LUNAPARK", (0, 5.85, -0.12), size=0.72, depth=0.1, font=FY, yaw=math.pi)
    # turnikeler + bariyer adacıkları (giriş ağzı ortası)
    for x in (-3.0, -1.0, 1.0, 3.0):
        p.box(CELIK, (x, 0.5, 0), (0.28, 1.0, 1.1), bevel=0.04)
        p.box(KREM, (x, 1.02, 0), (0.32, 0.06, 1.14))
        for k in range(3):
            a = 2 * math.pi * k / 3
            p.rod(CELIK, (x, 0.9, 0), (x + (0.55 if x < 0 else -0.55) * math.cos(a) * 0.0 + 0.0, 0.9 + 0.35 * math.sin(a), 0.4 * math.cos(a)), 0.025)
    for x in (-5.0, 5.0):
        p.box(KREM, (x, 0.55, 0), (0.3, 1.1, 2.4), bevel=0.05)
    # çiçek saksıları (kule önlerinde)
    for sx in (-1, 1):
        p.cyl(TURKUAZ, (sx * TX, 0.45, 2.4), 0.7, 0.9, 20, r2=0.85)
        for k in range(9):
            a = 2 * math.pi * k / 9
            p.sphere([PEMBE, SARI, LILA, KREM][k % 4], (sx * TX + math.cos(a) * 0.45, 1.05, 2.4 + math.sin(a) * 0.45), 0.2, 8, 6)
        p.sphere(YAPRAK, (sx * TX, 1.0, 2.4), 0.55, 10, 6, sy=0.6)
st = p.bitir("Static", kok)
# kemer ampulleri + tabela çevresi ampulleri (3 grup)
lamps = []
for k in range(41):
    x = -TX + 1.2 + (2 * TX - 2.4) * k / 40
    y = 8.2 + 2.2 * math.sin(math.pi * k / 40) + 0.22
    for z in (-0.25, 0.25):
        lamps.append(sphere(C, LEDLER[k % 3], (x, y, z), 0.1, 6, 4))
for k in range(28):
    x = -5.4 + k * 0.4
    lamps.append(sphere(C, LEDLER[k % 3], (x, 7.25, 0.4), 0.08, 6, 4))
    lamps.append(sphere(C, LEDLER[(k + 1) % 3], (x, 5.35, 0.4), 0.08, 6, 4))
for sx in (-1, 1):
    for k in range(20):
        lamps.append(sphere(C, LEDLER[k % 3], (sx * TX + math.cos(2 * math.pi * k / 20) * 1.72, 8.5, math.sin(2 * math.pi * k / 20) * 1.72), 0.08, 6, 4))
birlestir(C, lamps, "GateLights", kok)
# flama zinciri (Park_Decoration ile hafifçe sallanır)
fl = bos(C, "Pennants", (0, 7.4, 0), parent=kok, boyut=0.5)
with Parca(C) as p:
    pts = [(-TX + 1.4 + (2 * TX - 2.8) * k / 30, 7.4 - 0.9 * math.sin(math.pi * k / 30), 0.0) for k in range(31)]
    p.tube(BEYAZ, pts, 0.015)
    for k in range(30):
        a = Vector(pts[k]); b = Vector(pts[k + 1]); m = (a + b) / 2
        verts = [G(a.x, a.y, 0), G(b.x, b.y, 0), G(m.x, m.y - 0.45, 0)]
        p.add(_obj(C, verts, [(0, 1, 2)], PASTELLER[k % len(PASTELLER)]))
p.bitir("PennantMesh", fl)
anim(fl, "Park_Decoration", [(0.0, 0.0), (1.5, 0.06), (3.0, 0.0), (4.5, -0.06), (6.0, 0.0)], index=GX, interp='BEZIER')
disa_aktar(C, "gate", kok)
blend_kaydet("gate")
print("GIRIS_TAMAM", ISTAT)
