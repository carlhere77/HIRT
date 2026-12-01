# HIRT v0.86.1 — yüzme klipleri (Blender 5.x, HIRT_Rig + IK)
# blender_all.py'deki iskeleti ve pişirme hattını kurar, sonra yalnız yüzme kliplerini tanımlayıp
# anim_blender/yuzme_klipler.json'a pişirir (oyun bunları assets/anim/klipler.json'a ekler).
#
# Eller gövde (torso) uzayında: x sağ, y omurga boyunca yukarı (baş yönü), z karın/ön yönü.
# Yüzerken model yüzüstü yatırıldığı için: y = yüzme yönü (kolun öne uzandığı yer), +z = suyun DERİNLİĞİ
# (karnın altı), −z = su üstü (sırt). Kol IK ile çözülür: dirsek "pole" hedefine göre doğal kırılır.
#
# yuzme_kulac (72 kare = 2 kulaç döngüsü, 30 fps): GTA San Andreas / GTA V tarzı serbest stil —
#   giriş: el başın önünde suya girer → yakalama: bilek aşağı bastırır →
#   DERİN ÇEKİŞ: el yukarıdan aşağı, kolun tam boyuyla göğsün altına iner (dirsek yüksek, yana bakar) →
#   itiş: karın altından kalçaya → çıkış: el uyluğun yanından sudan çıkar →
#   toparlanma: dirsek yukarıda, el suya yakın, öne taşınır.
#   Gövde çeken kol tarafına yuvarlanır, her iki döngüde bir sağa nefes, altı vuruşlu ayak çırpma.
# yuzme_dur (48 kare): su üstünde durma — eller göğüs hizasında sekiz çizer, bacaklar yumurta çırpıcı.
import os, math

SRC = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "blender_all.py")
_code = open(SRC, encoding="utf-8").read()
_code = _code[:_code.index("OUT_DIR = os.path.join(")]
exec(compile(_code, SRC, "exec"), globals())

CLIPS.clear()

# --- sağ el yörüngesi (kare, el, dirsek kutbu) — 36 karelik tek döngü
ARM_R = [
    # v0.86.1: eğimli gövdeye göre yeniden çizildi — el yörüngesi düz bir daire değil, S şeklinde:
    # giriş omuz hizasında → öne uzanma → yüksek dirsekle yakalama → göğsün altında orta hatta çekiş →
    # kalçaya dışa itiş → uyluk yanından çıkış → dirsek suyun üstünde YÜKSEK yay çizerek öne taşınır.
    (0, (0.20, 1.02, 0.02), (0.55, 0.70, -0.40)),    # giriş: el baş önünde suya girer
    (4, (0.20, 1.06, 0.14), (0.60, 0.80, -0.25)),    # öne uzanma / kayış
    (9, (0.26, 0.92, 0.42), (0.70, 0.85, -0.05)),    # yakalama: yüksek dirsek, bilek aşağı
    (14, (0.06, 0.62, 0.60), (0.70, 0.60, 0.10)),    # derin çekiş: omuzun altı
    (18, (0.02, 0.35, 0.50), (0.62, 0.40, 0.05)),    # göğüs altında orta hatta (S'nin içi)
    (22, (0.20, 0.00, 0.30), (0.50, 0.20, -0.20)),   # dışa itiş: kalçaya
    (25, (0.30, -0.12, 0.00), (0.50, 0.10, -0.50)),  # çıkış: uyluk yanı
    (28, (0.42, 0.05, -0.28), (0.45, 0.35, -0.95)),  # kaldırma: dirsek gökyüzüne
    (32, (0.38, 0.55, -0.36), (0.50, 0.75, -0.90)),  # yüksek toparlanma yayı
    (36, (0.20, 1.02, 0.02), (0.55, 0.70, -0.40)),
]

def _arm_at(f, side):
    """f: 0..36 (döngü içi). side +1 sağ, −1 sol (x aynalanır)."""
    f = f % 36
    for i in range(len(ARM_R) - 1):
        a, b = ARM_R[i], ARM_R[i + 1]
        if a[0] <= f <= b[0]:
            t = (f - a[0]) / float(b[0] - a[0])
            h = tuple(a[1][k] + (b[1][k] - a[1][k]) * t for k in range(3))
            p = tuple(a[2][k] + (b[2][k] - a[2][k]) * t for k in range(3))
            return (h[0] * side, h[1], h[2]), (p[0] * side, p[1], p[2])
    return ARM_R[0][1], ARM_R[0][2]

def crawl_keys():
    keys = []
    for f in range(0, 73, 3):
        hr, per = _arm_at(f, 1.0)
        hl, pel = _arm_at(f + 18, -1.0)
        ph = 2 * math.pi * f / 36.0
        # gövde yuvarlanması: sağ kol çekerken (kare ~10-23) sağ omuz aşağı (derine)
        roll = 0.72 * math.sin(ph - 2 * math.pi * 16 / 36.0 + math.pi / 2)   # v0.86.1: belirgin omuz dönüşü (~41°)
        # nefes: ilk döngüde sağ kolun toparlanmasında baş sağa döner
        turn = 0.0
        if 23 <= f <= 35:
            turn = 0.95 * math.sin((f - 23) / 12.0 * math.pi)
        kick = math.sin(ph * 3.0)
        st = {
            "hr": hr, "per": per, "hl": hl, "pel_l": pel,
            "torso": (-0.06 + 0.04 * math.sin(ph * 2.0), roll, 0.0),   # her kulaçta hafif gövde dalgası
            "head": (-0.5, turn - roll * 0.45, 0.0),                    # baş öne bakar, omuzla dönmez (nefes hariç)
            "pel": (0.0, 0.0, 0.0),
            # ayak çırpma: kalçadan, dizden hafif kırık, ayak bileği uzatılmış (sivri)
            "fr": (0.10, 0.10 + max(0.0, kick) * 0.08, 0.21 * kick, 0.0, 1.45),
            "fl": (-0.10, 0.10 + max(0.0, -kick) * 0.08, -0.21 * kick, 0.0, 1.45),
            "kr": (0.12, 0.5, 0.9), "kl": (-0.12, 0.5, 0.9),
        }
        keys.append((f, st))
    return keys

def tread_keys():
    keys = []
    for f in range(0, 49, 3):
        a = 2 * math.pi * f / 48.0
        # eller göğüs hizasında yana açık, sekiz çizer (sculling)
        hr = (0.40 + 0.06 * math.cos(a), 0.12 + 0.03 * math.sin(2 * a), 0.24 + 0.09 * math.sin(a))
        hl = (-0.40 - 0.06 * math.cos(a), 0.12 + 0.03 * math.sin(2 * a), 0.24 - 0.09 * math.sin(a))
        # bacaklar: yumurta çırpıcı (dizler önde, ayaklar dairesel, zıt fazda)
        fr = (0.22 + 0.07 * math.cos(a), 0.40 + 0.08 * math.sin(a), 0.10 + 0.05 * math.cos(a), 0.4, -0.5)
        fl = (-0.22 - 0.07 * math.cos(a + math.pi), 0.40 + 0.08 * math.sin(a + math.pi), 0.10 + 0.05 * math.cos(a + math.pi), -0.4, -0.5)
        st = {"hr": hr, "hl": hl, "per": (0.55, 0.3, -0.4), "pel_l": (-0.55, 0.3, -0.4),
              "torso": (0.04, 0.05 * math.sin(a), 0.0), "head": (0.02, 0.0, 0.0), "pel": (0.0, 0.0, 0.0),
              "fr": fr, "fl": fl, "kr": (0.35, 0.75, 0.7), "kl": (-0.35, 0.75, 0.7)}
        keys.append((f, st))
    return keys

clip("yuzme_kulac", 72, crawl_keys(), loop=True)
clip("yuzme_dur", 48, tread_keys(), loop=True)

OUT = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "yuzme_klipler.json")
names = run_all(OUT)
result = {"clips": names, "out": OUT}
