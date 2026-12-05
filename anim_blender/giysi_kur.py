# HIRT v0.89.1 — HAMAMBÖCEKLERİNİN YENİ KIYAFETLERİ (Blender 5.x)
# Eski önlükler koni gibi duruyordu, puantiyeler havada kare kare uçuşuyordu. Yeniler gövdeye oturan profille kurulur:
# her giysi gövdenin gerçek yarıçap eğrisini (karın + göğüs + kanat örtüleri) birkaç cm aşan kapalı ve pürüzsüz bir
# kabuk; amblem / cep / şerit gibi detaylar yüzeye "çıkartma" gibi yapıştırılır (her köşe yüzeyin üstüne oturur).
# Kollar ayrı oynadığı için kollukları ayrı dosya (kol_<giysi>), Godot'ta her kola takılır.
#   bornoz   — bembeyaz havlu deli bornozu (Lülü Rıza): şal yaka, kuşak + düğüm, cepler, havlu dokusu
#   bayrak   — Türk bayraklı kırmızı eşofman + omuzdan dalgalanan bayrak pelerin (Doktor Yok Mu Cemil)
#   damat    — siyah damatlık ceket + beyaz gömlek, saten yaka, mendil (Nişanlı Necmi)
#   yoresel  — halay kıyafeti: sırma işlemeli kırmızı yelek, beyaz gömlek, çok renkli kuşak (Halaycı Hüsnü)
#   deli_gomlegi — pürüzsüz yeniden yapım: çapraz kollar, kayışlar, tokalar (Terlikfobik Tayfun)
import os, math, random
_D = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender")
BOCEK_ONLY = []
exec(compile(open(os.path.join(_D, "bocek_kur.py"), encoding="utf-8").read(), os.path.join(_D, "bocek_kur.py"), "exec"), globals())

# gövde yarıçapı (y → r), karın + göğüs; kanat örtüleri için arkası SZ ile yuvarlatılır
_RB = [(0.42, 0.02), (0.46, 0.11), (0.52, 0.17), (0.6, 0.205), (0.68, 0.215), (0.76, 0.205), (0.84, 0.188), (0.9, 0.172),
       (0.95, 0.166), (1.0, 0.166), (1.035, 0.15), (1.06, 0.12), (1.08, 0.095)]
SZ = 0.92

def RB(y):
    if y <= _RB[0][0]:
        return _RB[0][1]
    for i in range(len(_RB) - 1):
        (y0, r0), (y1, r1) = _RB[i], _RB[i + 1]
        if y0 <= y <= y1:
            return r0 + (r1 - r0) * (y - y0) / (y1 - y0)
    return _RB[-1][1]

def prof_fit(y0, y1, off, n=16, flare=None):
    out = []
    for k in range(n + 1):
        y = y0 + (y1 - y0) * k / n
        r = RB(y) + off
        if flare:
            r = max(r, flare(y))
        out.append((r, y))
    return out

def R_of(prof, y):
    for i in range(len(prof) - 1):
        (r0, y0), (r1, y1) = prof[i], prof[i + 1]
        if y0 <= y <= y1:
            return r0 + (r1 - r0) * (y - y0) / (y1 - y0)
    return prof[-1][0] if y > prof[-1][1] else prof[0][0]

def surf(prof, x, y, side=1, lift=0.004):
    """giysi yüzeyinde (x, y) noktasının z'si (önde side=1, arkada −1) + kalkma"""
    r = R_of(prof, y) + lift
    return side * SZ * math.sqrt(max(r * r - x * x, 0.0))

def decal_strip(c, mat, outer, inner, prof, side=1, th=0.005):
    """iki kenar dizisi (x, y) arasındaki şerit; yüzeye yapışık, th kalınlıkta (kapalı)"""
    n = len(outer)
    vs = []
    for (x, y) in outer + inner:
        vs.append(G(x, y, surf(prof, x, y, side, 0.003)))
    for (x, y) in outer + inner:
        vs.append(G(x, y, surf(prof, x, y, side, 0.003 + th)))
    m = 2 * n
    faces = []
    for i in range(n - 1):
        a, b, cc, d = i, i + 1, n + i + 1, n + i
        faces.append((a, b, cc, d) if side > 0 else (d, cc, b, a))
        faces.append((m + d, m + cc, m + b, m + a) if side > 0 else (m + a, m + b, m + cc, m + d))
    for i in range(n - 1):
        for (p, q) in ((i, i + 1), (n + i + 1, n + i)):
            faces.append((p, q, m + q, m + p))
    faces.append((n, 0, m, m + n))
    faces.append((n - 1, 2 * n - 1, m + 2 * n - 1, m + n - 1))
    o = _obj(c, vs, faces, mat)
    return o

def decal_poly(c, mat, pts, center, prof, side=1, th=0.005):
    """yıldız gibi dışbükey/merkezden görünür şekil: merkezden yelpaze; yüzeye yapışık"""
    n = len(pts)
    vs = [G(center[0], center[1], surf(prof, center[0], center[1], side, 0.003 + th))]
    vs += [G(x, y, surf(prof, x, y, side, 0.003 + th)) for (x, y) in pts]
    vs += [G(x, y, surf(prof, x, y, side, 0.002)) for (x, y) in pts]
    faces = []
    for i in range(n):
        j = (i + 1) % n
        faces.append((0, 1 + i, 1 + j) if side > 0 else (0, 1 + j, 1 + i))
        faces.append((1 + i, 1 + n + i, 1 + n + j, 1 + j))
    return _obj(c, vs, faces, mat)

def ay_yildiz(c, mat, cx, cy, s, prof, side=1, mirror=False):
    """Türk bayrağı hilal + yıldız (hilalin açık tarafı uçkura, yıldız onun önünde). s: hilal dış yarıçapı"""
    R, r, d = s, s * 0.8, s * 0.3
    xi = (R * R - r * r + d * d) / (2 * d)
    yi = math.sqrt(max(R * R - xi * xi, 0))
    th0 = math.atan2(yi, xi)
    ph0 = math.atan2(yi, xi - d)
    N = 18
    sg = -1.0 if mirror else 1.0
    outer, inner = [], []
    for k in range(N + 1):
        t = k / N
        th = th0 + t * (2 * math.pi - 2 * th0)
        ph = ph0 + t * (2 * math.pi - 2 * ph0)
        outer.append((cx + sg * math.cos(th) * R, cy + math.sin(th) * R))
        inner.append((cx + sg * (d + math.cos(ph) * r), cy + math.sin(ph) * r))
    decal_strip(c, mat, outer, inner, prof, side)
    sx = cx + sg * (d + r * 0.62)
    pts = []
    for k in range(10):
        a = math.pi + k * math.pi / 5            # bir köşe hilale (sola) bakar
        rr = s * 0.42 if k % 2 == 0 else s * 0.17
        pts.append((sx + sg * math.cos(a) * rr, cy + math.sin(a) * rr))
    decal_poly(c, mat, pts, (sx, cy), prof, side)

def band(c, mat, prof, y, h, lift=0.006, seg=40, th0=None, th1=None):
    p = [(R_of(prof, y - h / 2) + lift, y - h / 2), (R_of(prof, y) + lift + 0.004, y), (R_of(prof, y + h / 2) + lift, y + h / 2)]
    if th0 is None:
        lathe(c, mat, p, seg, None, 1.0, SZ)
    else:
        open_shell(c, mat, p, th0, th1, seg, SZ)

def tube_ring(c, mat, axis, radii, seg=16, cap0=False):
    """yol boyunca halkalar (kolluk): axis [(x,y,z)], radii [r]"""
    vs = []
    n = len(axis)
    prev_n = None
    for i in range(n):
        p = Vector(axis[i])
        if i < n - 1:
            t = (Vector(axis[i + 1]) - p).normalized()
        else:
            t = (p - Vector(axis[i - 1])).normalized()
        up = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((1, 0, 0))
        nx = t.cross(up).normalized()
        ny = t.cross(nx).normalized()
        for k in range(seg):
            a = 2 * math.pi * k / seg
            q = p + (nx * math.cos(a) + ny * math.sin(a)) * radii[i]
            vs.append(G(q.x, q.y, q.z))
    faces = []
    for i in range(n - 1):
        for k in range(seg):
            a = i * seg + k
            b = i * seg + (k + 1) % seg
            faces.append((a, b, b + seg, a + seg))
    o = _obj(c, vs, faces, mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

# kol ekseni (bocek_kol ile aynı): omuz → dirsek → bilek
ARM = [(0.0, 0.0, 0.0), (0.03, -0.1, 0.03), (0.04, -0.2, 0.04), (0.04, -0.3, 0.08), (0.03, -0.39, 0.1)]

def kolluk(c, mat, upto, r0, r1, cuff_mat=None, puff=0.0):
    pts = []
    rr = []
    m = 9
    for k in range(m + 1):
        t = k / m * upto
        # ARM boyunca doğrusal ara değer
        f = t * (len(ARM) - 1)
        i = min(int(f), len(ARM) - 2)
        u = f - i
        a, b = ARM[i], ARM[i + 1]
        pts.append((a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u + 0.025, a[2] + (b[2] - a[2]) * u))
        rr.append(r0 + (r1 - r0) * k / m + puff * math.sin(math.pi * k / m))
    pts[0] = (pts[0][0] - 0.01, pts[0][1] + 0.03, pts[0][2])
    tube_ring(c, mat, pts, rr, 16)
    if cuff_mat:
        p0, p1 = pts[-2], pts[-1]
        tube_ring(c, cuff_mat, [p0, p1, (p1[0] + (p1[0] - p0[0]) * 0.3, p1[1] + (p1[1] - p0[1]) * 0.3, p1[2] + (p1[2] - p0[2]) * 0.3)],
                  [rr[-1] + 0.006, rr[-1] + 0.008, rr[-1] + 0.006], 16)

# ----------------------------------------------------------------- malzemeler (adı "giysi_" ile başlayanlar Godot'ta çift yüzlü)
BEYAZ_HAVLU = M("giysi_havlu", (0.93, 0.93, 0.9), 1.0)
BEYAZ_HAVLU2 = M("giysi_havlu_kenar", (0.86, 0.86, 0.84), 1.0)
KIRMIZI = M("giysi_bayrak_kirmizi", (0.72, 0.015, 0.03), 0.7)
BEYAZ = M("giysi_beyaz", (0.95, 0.95, 0.95), 0.6)
SIYAH = M("giysi_siyah", (0.02, 0.02, 0.025), 0.55)
SATEN = M("giysi_saten", (0.03, 0.03, 0.035), 0.2)
GOMLEK = M("giysi_gomlek", (0.94, 0.94, 0.95), 0.75)
YELEK = M("giysi_yelek", (0.48, 0.02, 0.04), 0.65)
SIRMA = M("giysi_sirma", (0.85, 0.6, 0.12), 0.3, 0.85)
LACI = M("giysi_laci", (0.02, 0.05, 0.2), 0.7)
DUGME = M("giysi_dugme", (0.8, 0.8, 0.82), 0.3, 0.8)

def havlu(i, th):
    return 1.0 + 0.012 * math.sin(th * 29 + i * 2.3) + 0.008 * math.sin(th * 11 - i * 1.7)

# ----------------------------------------------------------------- 0) GİYİNİK GÖVDE
def govde_g(c):
    """giyinik hamamböceği gövdesi: kanat örtüleri, göğüs kalkanı ve kuyruk uçları çıkarıldı (giysiden taşıyordu);
    yerine boyunda ince kitin halka. Baş, gözler, ağız, eklem topakları aynı."""
    prof = [(0.02, 0.42), (0.11, 0.46), (0.17, 0.52), (0.2, 0.6), (0.205, 0.68), (0.195, 0.76), (0.178, 0.84), (0.16, 0.9), (0.13, 0.95), (0.02, 0.98)]
    lathe(c, KARIN, prof, 24, None, 1.0, 0.78)
    blob(c, KITIN, (0, 1.0, 0.0), (0.15, 0.08, 0.12), (0, 0, 0), 2)
    lathe(c, KITIN, [(0.07, 1.06), (0.1, 1.075), (0.1, 1.095), (0.07, 1.11)], 20, None, 1.0, 0.95, (0, 0, 0.03))
    blob(c, KITIN, (0, 1.17, 0.07), (0.13, 0.12, 0.115), (0, 0, 0), 2)
    for s, (dx, dy) in ((-1, (0.012, 0.0)), (1, (-0.006, 0.012))):
        ex, ey, ez = s * 0.062, 1.215, 0.155
        blob(c, GOZ_B, (ex, ey, ez), (0.058, 0.066, 0.045), (0, 0, 0), 2)
        blob(c, GOZ_P, (ex + dx, ey + dy, ez + 0.04), (0.024, 0.026, 0.012), (0, 0, 0), 2)
        blob(c, PARLA, (ex + dx + 0.01, ey + dy + 0.012, ez + 0.05), (0.007, 0.007, 0.004), (0, 0, 0), 1)
        blob(c, KITIN_A, (ex, ey + 0.06, ez - 0.005), (0.06, 0.016, 0.04), (0.2, 0, -s * 0.25), 1)
    blob(c, AGIZ, (0, 1.105, 0.165), (0.05, 0.026, 0.02), (0.15, 0, 0), 2)
    for s in (-1, 1):
        box(c, DIS, (s * 0.013, 1.118, 0.178), (0.022, 0.026, 0.01), pitch=0.15)
        tube(c, KITIN_A, [(s * 0.06, 1.1, 0.14), (s * 0.068, 1.07, 0.17), (s * 0.04, 1.055, 0.19)], 0.011)
        tube(c, KITIN, [(s * 0.035, 1.08, 0.16), (s * 0.05, 1.04, 0.185)], 0.007)
        blob(c, KITIN, (s * 0.1, HIP_Y + 0.01, 0.0), (0.06, 0.055, 0.06), (0, 0, 0), 1)

def omuz(c, mat, r=0.062):
    """kolların takıldığı yerlere giysi renginde omuz topu: kol hangi açıda olursa olsun gövdeyle kolluk arasında boşluk kalmaz"""
    for s in (-1, 1):
        blob(c, mat, (s * 0.168, 0.975, 0.02), (r, r, r), (0, 0, 0), 2)
        blob(c, mat, (s * 0.148, 1.06, 0.07), (r * 0.85, r * 0.85, r * 0.85), (0, 0, 0), 2)

# ----------------------------------------------------------------- 1) BORNOZ
def bornoz(c):
    fl = lambda y: (0.245 + (0.5 - y) * 0.35) if y < 0.5 else 0.0
    pr = prof_fit(0.3, 1.075, 0.03, 20, fl)
    lathe(c, BEYAZ_HAVLU, pr, 40, havlu, 1.0, SZ)
    # etek kenarı biyesi (kalın havlu kıvrımı)
    band(c, BEYAZ_HAVLU2, pr, 0.315, 0.035, 0.004)
    omuz(c, BEYAZ_HAVLU, 0.066)
    # şal yaka: boynun arkasından iki yana, göğüste çaprazlanıp kuşakta biten kalın rulo
    for s in (-1, 1):
        pts = []
        for k in range(13):
            t = k / 12
            y = 1.07 - t * 0.38
            x = s * (0.11 - t * 0.13) if t < 0.85 else s * (-0.0 - (t - 0.85) * 0.2)
            pts.append((x, y, surf(pr, x, y, 1, 0.012)))
        back = [(s * 0.1, 1.07, -0.06), (s * 0.06, 1.085, -0.12), (0.0, 1.09, -0.14)]
        tube(c, BEYAZ_HAVLU2, back[::-1] + pts, 0.026, 2)
    # sol önün üstte kalan katı: göğüste hafif kabarık bir kat (çapraz kapanma çizgisi)
    edge = [(0.11 - t * 0.2, 1.05 - t * 0.37) for t in [k / 12 for k in range(13)]]
    inner = [(x - 0.035, y) for (x, y) in edge]
    decal_strip(c, BEYAZ_HAVLU, edge, inner, pr, 1, 0.008)
    # kuşak: belde kalın havlu kemer + önde fiyonk düğüm + sarkan iki uç
    band(c, BEYAZ_HAVLU2, pr, 0.67, 0.05, 0.012)
    kz = surf(pr, -0.05, 0.67, 1, 0.03)
    blob(c, BEYAZ_HAVLU2, (-0.05, 0.67, kz), (0.035, 0.03, 0.025), (0, 0, 0), 2)
    for s in (-1, 1):
        blob(c, BEYAZ_HAVLU2, (-0.05 + s * 0.045, 0.675, kz - 0.005), (0.04, 0.022, 0.015), (0, 0, s * 0.4), 2)
        tube(c, BEYAZ_HAVLU2, [(-0.05, 0.66, kz), (-0.05 + s * 0.03, 0.58, kz + 0.01), (-0.05 + s * 0.04, 0.5, kz + 0.005)], 0.016, 2)
    # iki cep (yüzeye yapışık kare kapaklar)
    for s in (-1, 1):
        x0, x1 = s * 0.07, s * 0.17
        top = [(x0 + (x1 - x0) * t, 0.6) for t in [k / 6 for k in range(7)]]
        bot = [(x0 + (x1 - x0) * t, 0.5) for t in [k / 6 for k in range(7)]]
        decal_strip(c, BEYAZ_HAVLU2, top, bot, pr, 1, 0.006)
    # sırt: dikey havlu dikiş çizgisi (sade)
    sp = [(0.004, y) for y in [0.36 + k * 0.05 for k in range(14)]]
    decal_strip(c, BEYAZ_HAVLU2, sp, [(-0.004, y) for (x, y) in sp], pr, -1, 0.004)

def kol_bornoz(c):
    kolluk(c, BEYAZ_HAVLU, 0.62, 0.05, 0.062, BEYAZ_HAVLU2, 0.008)

# ----------------------------------------------------------------- 2) TÜRK BAYRAKLI EŞOFMAN + PELERİN
def bayrak(c):
    pr = prof_fit(0.46, 1.06, 0.026, 16, lambda y: 0.23 if y < 0.5 else 0.0)
    lathe(c, KIRMIZI, pr, 40, None, 1.0, SZ)
    band(c, BEYAZ, pr, 0.47, 0.03, 0.004)                      # bel lastiği
    band(c, BEYAZ, pr, 1.05, 0.03, 0.004)                      # yaka
    omuz(c, KIRMIZI, 0.058)
    # yanlarda iki beyaz şerit (θ = 0 ve π çevresi)
    for th in (0.0, math.pi):
        band_pts = [(R_of(pr, y) + 0.005, y) for y in [0.5 + k * 0.04 for k in range(14)]]
        open_shell(c, BEYAZ, band_pts, th - 0.09, th + 0.09, 4, SZ)
    # fermuar çizgisi
    zp = [(0.004, y) for y in [0.49 + k * 0.045 for k in range(13)]]
    zp2 = [(-0.004, y) for (x, y) in zp]
    decal_strip(c, M("giysi_fermuar", (0.75, 0.75, 0.78), 0.3, 0.8), zp, zp2, pr, 1, 0.004)
    # göğüste ay yıldız
    ay_yildiz(c, BEYAZ, -0.07, 0.86, 0.05, pr, 1)
    # bayrak pelerin: boyun arkasından bağlı, aşağı doğru genişleyip dalgalanan
    # pelerin üst kenarı boynun arkasında omuzları saran bir yay (θ 200°…340°), aşağı indikçe sırttan ayrılıp genişler
    H0, H1 = 1.07, 0.36
    def cape(u, v):
        y = H0 - v * (H0 - H1)
        a = math.pi * 1.5 + u * (1.18 + 0.25 * v)          # arka orta = 270°
        r = 0.19 + 0.09 * v + 0.02 * math.sin(v * math.pi)
        x = math.cos(a) * r
        z = math.sin(a) * r * 0.95 - 0.03 - 0.06 * v * v
        z += math.sin(u * 3.0 + v * 5.0) * 0.018 * v
        return (x, y, z)
    W0, W1 = 0.17, 0.3
    # pelerinin sırt yüzünde ay yıldız (pelerin yüzeyine oturan çıkartma)
    def cape_pt(x, y, lift):
        v = (H0 - y) / (H0 - H1)
        r = 0.19 + 0.09 * v + 0.02 * math.sin(v * math.pi)
        span = 1.18 + 0.25 * v
        u = max(-1.0, min(1.0, -math.asin(max(-1.0, min(1.0, x / r))) / span)) if False else max(-1.0, min(1.0, (math.acos(max(-1.0, min(1.0, x / r))) - math.pi * 0.5) / span))
        # u: x>0 → a<270° ... cos(a)=x/r ile a = 270° ± ; arka yarıda a = 2π − acos(x/r)
        a = 2 * math.pi - math.acos(max(-1.0, min(1.0, x / r)))
        u = max(-1.0, min(1.0, (a - math.pi * 1.5) / span))
        p = cape(u, v)
        # yüzey normali yaklaşık radyal: dışarı (arkaya) doğru kaldır
        nx, nz = math.cos(a), math.sin(a)
        return (p[0] + nx * lift, p[1], p[2] + nz * lift)
    R0, r0, d0 = 0.085, 0.068, 0.0255
    xi = (R0 * R0 - r0 * r0 + d0 * d0) / (2 * d0); yi = math.sqrt(R0 * R0 - xi * xi)
    th0 = math.atan2(yi, xi); ph0 = math.atan2(yi, xi - d0)
    cx, cy = -0.06, 0.74
    N = 18
    ring = []
    for k in range(N + 1):
        t = k / N
        th = th0 + t * (2 * math.pi - 2 * th0)
        ph = ph0 + t * (2 * math.pi - 2 * ph0)
        # arkadan bakınca uçkur sağda kalsın → x aynalı
        ring.append(((cx - math.cos(th) * R0, cy + math.sin(th) * R0), (cx - (d0 + math.cos(ph) * r0), cy + math.sin(ph) * r0)))
    vs2 = []
    for (a, b) in ring:
        vs2.append(G(*cape_pt(a[0], a[1], 0.004)))
        vs2.append(G(*cape_pt(b[0], b[1], 0.004)))
    f2 = []
    for k in range(N):
        a = 2 * k
        f2.append((a, a + 1, a + 3, a + 2))
    _obj(c, vs2, f2, BEYAZ)
    sx = cx - (d0 + r0 * 0.62)
    st = [G(*cape_pt(sx, cy, 0.004))]
    for k in range(10):
        a = k * math.pi / 5
        rr = 0.036 if k % 2 == 0 else 0.0145
        st.append(G(*cape_pt(sx + math.cos(a) * rr, cy + math.sin(a) * rr, 0.004)))
    _obj(c, st, [(0, 1 + k, 1 + (k + 1) % 10) for k in range(10)], BEYAZ)
    # boyundaki bağ: pelerin uçlarından öne gelen iki bant + düğüm
    for s in (-1, 1):
        a0 = math.pi * 1.5 + s * 1.18
        tube(c, KIRMIZI, [(math.cos(a0) * 0.19, 1.07, math.sin(a0) * 0.18 - 0.03), (s * 0.15, 1.075, 0.06), (s * 0.05, 1.07, 0.14)], 0.013, 1)
    blob(c, KIRMIZI, (0.0, 1.065, 0.15), (0.03, 0.025, 0.02), (0, 0, 0), 2)

def kol_bayrak(c):
    kolluk(c, KIRMIZI, 1.0, 0.04, 0.03, BEYAZ)
    # kol boyunca beyaz şerit
    pts = [(p[0] + 0.035, p[1] + 0.02, p[2]) for p in ARM]
    tube(c, BEYAZ, pts, 0.008, 1)

# ----------------------------------------------------------------- 3) DAMATLIK
def damat(c):
    pr_g = prof_fit(0.43, 1.065, 0.02, 18, lambda y: 0.2 if y < 0.5 else 0.0)   # karın ucu dışarıda kalmasın
    lathe(c, GOMLEK, pr_g, 40, None, 1.0, SZ)
    pr_c = prof_fit(0.41, 1.05, 0.036, 18, lambda y: 0.245 if y < 0.52 else 0.0)   # gömlek eteği ceketin altından görünmesin
    omuz(c, SIYAH, 0.062)
    gap = 0.42
    open_shell(c, SIYAH, pr_c, math.pi / 2 + gap, math.pi / 2 - gap + 2 * math.pi, 40, SZ)
    # saten yakalar (ön kenar boyunca, üstte genişleyen V)
    for s in (-1, 1):
        th = math.pi / 2 - s * gap
        outer, inner = [], []
        for k in range(11):
            y = 0.72 + k * 0.032
            r = R_of(pr_c, y) + 0.004
            w = 0.02 + (y - 0.72) * 0.25
            x0 = math.cos(th) * r
            outer.append((x0, y)); inner.append((x0 + s * w, y))
        decal_strip(c, SATEN, outer, inner, pr_c, 1, 0.005)
    # düğmeler (sağ ön kenarda) + göğüs cebinde beyaz mendil
    for y in (0.6, 0.68):
        x = math.cos(math.pi / 2 + gap) * R_of(pr_c, y) + 0.02
        blob(c, SATEN, (x, y, surf(pr_c, x, y, 1, 0.008)), (0.012, 0.012, 0.006), (0, 0, 0), 1)
    mx = -0.12
    blob(c, GOMLEK, (mx, 0.92, surf(pr_c, mx, 0.92, 1, 0.01)), (0.028, 0.016, 0.008), (0, 0, 0.2), 1)
    # gömlek ön düğmeleri
    for y in (0.75, 0.82, 0.89, 0.96):
        blob(c, DUGME, (0.0, y, surf(pr_g, 0.0, y, 1, 0.004)), (0.007, 0.007, 0.004), (0, 0, 0), 1)
    # ceket eteği arka yırtmaç gölgesi
    band(c, SIYAH, pr_c, 0.42, 0.02, 0.003, 40, math.pi / 2 + gap, math.pi / 2 - gap + 2 * math.pi)

def kol_damat(c):
    kolluk(c, SIYAH, 0.92, 0.038, 0.03, GOMLEK)

# ----------------------------------------------------------------- 4) YÖRESEL HALAY KIYAFETİ
def yoresel(c):
    pr_g = prof_fit(0.43, 1.065, 0.022, 18, lambda y: 0.2 if y < 0.5 else 0.0)
    lathe(c, GOMLEK, pr_g, 40, None, 1.0, SZ)
    pr_y = prof_fit(0.6, 1.04, 0.036, 14)
    omuz(c, GOMLEK, 0.058)
    gap = 0.5
    t0, t1 = math.pi / 2 + gap, math.pi / 2 - gap + 2 * math.pi
    open_shell(c, YELEK, pr_y, t0, t1, 40, SZ)
    # sırma kenar: ön kenarlar + etek
    for th in (t0, t1):
        pts = [(math.cos(th) * (R_of(pr_y, y) + 0.006), y, math.sin(th) * (R_of(pr_y, y) + 0.006) * SZ) for y in [0.6 + k * 0.04 for k in range(12)]]
        tube(c, SIRMA, pts, 0.008, 1)
    band(c, SIRMA, pr_y, 0.605, 0.016, 0.004, 40, t0, t1)
    band(c, SIRMA, pr_y, 1.03, 0.016, 0.004, 40, t0, t1)
    # sırma işleme: ön panellerde kıvrımlı helezon motifleri (yüzeye oturan küçük halkalar)
    for s in (-1, 1):
        for (bx, by) in ((0.12, 0.72), (0.12, 0.86), (0.155, 0.95)):
            x0 = s * bx
            outer, inner = [], []
            for k in range(13):
                a = k / 12 * math.tau * 0.85
                rr = 0.028 - k * 0.0012
                outer.append((x0 + math.cos(a) * rr, by + math.sin(a) * rr))
                inner.append((x0 + math.cos(a) * (rr - 0.006), by + math.sin(a) * (rr - 0.006)))
            decal_strip(c, SIRMA, outer, inner, pr_y, 1, 0.003)
    # sırtta büyük işleme (güneş motifi)
    pts = []
    for k in range(16):
        a = k * math.pi / 8
        rr = 0.07 if k % 2 == 0 else 0.04
        pts.append((math.cos(a) * rr, 0.84 + math.sin(a) * rr))
    decal_poly(c, SIRMA, pts, (0, 0.84), pr_y, -1, 0.004)
    # çok renkli kuşak (bel): ince halkalar
    renk = [(0.75, 0.05, 0.05), (0.95, 0.75, 0.1), (0.05, 0.4, 0.12), (0.75, 0.05, 0.05), (0.95, 0.75, 0.1)]
    for k, col in enumerate(renk):
        band(c, M("giysi_kusak_%d" % k, col, 0.8), pr_g, 0.54 + k * 0.022, 0.024, 0.012 + 0.002 * (k % 2))
    # kuşağın sarkan saçaklı ucu (yan)
    for k in range(5):
        tube(c, M("giysi_kusak_%d" % k, renk[k], 0.8), [(0.2, 0.56, 0.06 + k * 0.012), (0.215, 0.47, 0.07 + k * 0.012), (0.22, 0.42, 0.075 + k * 0.012)], 0.006, 1)

def kol_yoresel(c):
    kolluk(c, GOMLEK, 1.0, 0.042, 0.032, SIRMA, 0.012)

# ----------------------------------------------------------------- 5) DELİ GÖMLEĞİ (pürüzsüz)
def deli_gomlegi2(c):
    mz = M("giysi_tuval", (0.88, 0.86, 0.8), 0.95)
    mk = M("giysi_kayis", (0.35, 0.22, 0.12), 0.6)
    mt = M("giysi_toka", (0.75, 0.75, 0.78), 0.3, 0.8)
    pr = prof_fit(0.44, 1.07, 0.03, 18, lambda y: 0.24 if y < 0.48 else 0.0)
    lathe(c, mz, pr, 40, None, 1.0, SZ)
    band(c, mz, pr, 1.06, 0.03, 0.006)
    for s in (-1, 1):
        blob(c, mz, (s * 0.17, 0.98, 0.02), (0.07, 0.07, 0.07), (0, 0, 0), 2)
    # çapraz kollar: omuzdan inip göğsün önünde kesişen, uçları arkaya dolanan yumuşak kollar
    for s in (-1, 1):
        path = [(s * 0.2, 1.0, 0.0), (s * 0.22, 0.9, 0.1), (s * 0.13, 0.82, 0.22), (-s * 0.06, 0.8, 0.255), (-s * 0.2, 0.79, 0.17), (-s * 0.25, 0.79, 0.0)]
        tube_ring(c, mz, path, [0.05, 0.052, 0.05, 0.048, 0.046, 0.044], 18)
    # kayışlar + tokalar
    for y in (0.6, 0.7):
        band(c, mk, pr, y, 0.032, 0.008)
        z = surf(pr, 0.0, y, 1, 0.02)
        box(c, mt, (0.0, y, z), (0.045, 0.04, 0.01))
        box(c, mk, (0.0, y, z + 0.004), (0.02, 0.028, 0.008))
    tube(c, mk, [(-0.24, 0.8, -0.02), (-0.12, 0.81, -0.21), (0.12, 0.81, -0.21), (0.24, 0.8, -0.02)], 0.012, 1)
    box(c, mt, (0, 0.81, -0.225), (0.04, 0.04, 0.012))

PARTS2 = [("bocek_govde_g", govde_g), ("bornoz", bornoz), ("kol_bornoz", kol_bornoz), ("bayrak", bayrak), ("kol_bayrak", kol_bayrak),
          ("damat", damat), ("kol_damat", kol_damat), ("yoresel", yoresel), ("kol_yoresel", kol_yoresel),
          ("deli_gomlegi", deli_gomlegi2)]
STATS = {}
_only2 = globals().get("GIYSI_ONLY")
for nm, fn in PARTS2:
    if _only2 is not None and nm not in _only2:
        continue
    c = coll_new(nm)
    fn(c)
    export_g(c, nm)
result = {"stats": STATS}
