# HIRT v0.87.0 — DELİ BALMİS (Deliler Hastanesi'nin sahibi). Blender 5.x, v086_kur.py yardımcıları.
# Kadın karakterin eklemlerine oturan parçalar (Godot ekseni, kemik kökeni = eklem):
#   balmis_sac        kafa: gür, parlak siyah uzun saç — kafatası kabuğu (yan ayrık), yana taranmış kâkül,
#                     sırtın ortasına inen dalgalı perçemler, omuzların önüne düşen iki ön perçem
#   balmis_makyaj     kafa: kirpikler, kuyruklu eyeliner, kemerli ince kaşlar
#   balmis_palto      gövde: diz boyu beyaz terzi işi palto — yaka/klapa, kruvaze altın düğmeler, kemer + toka,
#                     kapaklı cepler, isimlik, boynunda altın steteskop, omuz kapakları, etekte yırtmaç
#   balmis_kol_ust / balmis_kol_alt   palto kolları (altın biyeli dönük manşet)
#   balmis_cizme_l/_r  siyah rugan, ince topuklu bilek botu
import os, math, random
SRC = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "v086_kur.py")
_code = open(SRC, encoding="utf-8").read()
_code = _code[:_code.index("for fn in (bere, sakal")]
exec(compile(_code, SRC, "exec"), globals())

# v0.87.0: açık uçlu dönel yüzeylerde (kol, paça, sütun) normaller içe dönebiliyordu → dışa zorla
_lathe_orig = lathe
def lathe(coll, mat, prof, seg=32, ripple=None, sx=1.0, sz=1.0, c=(0, 0, 0)):
    o = _lathe_orig(coll, mat, prof, seg, ripple, sx, sz, c)
    me = o.data
    s = 0.0
    for p in me.polygons:
        gx, gz = p.center.x, -p.center.y
        nx, nz = p.normal.x, -p.normal.y
        s += nx * (gx - c[0]) + nz * (gz - c[2])
    if s < 0:
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.reverse_faces(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
        for p in me.polygons:
            p.use_smooth = True
    return o
OUT = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "balmis")
os.makedirs(OUT, exist_ok=True)
random.seed(1907)

SAC_B = M("sac", (0.02, 0.018, 0.022), 0.35)
KIRPIK = M("kirpik", (0.01, 0.01, 0.012), 0.6)
KAS = M("kas", (0.03, 0.025, 0.025), 0.7)
PALTO = M("palto", (0.95, 0.94, 0.92), 0.6)
PALTO_K = M("palto_koyu", (0.82, 0.8, 0.77), 0.6)
ALTIN = M("altin", (0.86, 0.66, 0.26), 0.25, 0.95)
RUGAN = M("rugan", (0.03, 0.03, 0.035), 0.12)
TABAN = M("taban", (0.12, 0.02, 0.03), 0.4)
STET = M("stetoskop", (0.08, 0.08, 0.09), 0.3)

def ribbon(c, mat, pts, w0, w1, th, out_hint=(0, 0, -1), twist=0.0):
    """yassı saç perçemi: nokta dizisi boyunca genişliği w0→w1 incelen, kalınlığı th olan şerit (kapalı)"""
    P = [Vector(p) for p in pts]
    n = len(P)
    vs = []
    hint = Vector(out_hint).normalized()
    for i in range(n):
        t = i / (n - 1)
        tan = (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized()
        side = tan.cross(hint)
        if side.length < 1e-4:
            side = Vector((1, 0, 0))
        side.normalize()
        side = (Matrix.Rotation(twist * t, 3, tan) @ side)
        nrm = side.cross(tan).normalized()
        w = (w0 + (w1 - w0) * t) * 0.5
        h = th * (1.0 - 0.6 * t) * 0.5
        for (a, b) in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            q = P[i] + side * w * a + nrm * h * b
            vs.append(G(q.x, q.y, q.z))
    faces = []
    for i in range(n - 1):
        for k in range(4):
            a = i * 4 + k; b = i * 4 + (k + 1) % 4
            faces.append((a, b, b + 4, a + 4))
    faces.append((0, 3, 2, 1)); faces.append(((n - 1) * 4, (n - 1) * 4 + 1, (n - 1) * 4 + 2, (n - 1) * 4 + 3))
    o = _obj(c, vs, faces, mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def sac():
    c = coll_new("sac")
    cen = Vector((0.0, 0.125, -0.008))
    RX, RY, RZ = 0.1, 0.112, 0.112
    na, ne = 56, 30
    vs = []; keep = []
    def emin(a_deg):
        a = abs(a_deg)
        if a < 55:
            return 18.0 + 6.0 * (a / 55.0)               # alın saç çizgisi (yumuşak kavis)
        if a < 105:
            return 24.0 - (a - 55) / 50.0 * 66.0       # şakaklar → kulakları örter
        return -42.0 - (a - 105) / 75.0 * 18.0          # ense
    for j in range(ne + 1):
        e = math.radians(90 - j * (90 + 62) / ne)
        row = []
        for i in range(na + 1):
            a = math.radians(-180 + i * 360 / na)
            fx, fz = math.sin(a), math.cos(a)
            # yan ayrık: sağda (x>0) hafif çukur, solda kabarık hacim
            th = 0.022 + 0.012 * max(0.0, -fx) * max(0.0, math.sin(e)) + 0.006 * max(0.0, math.sin(e)) + random.uniform(-0.001, 0.002)
            if abs(math.degrees(a) - 18) < 7 and math.degrees(e) > 40:
                th -= 0.006
            p = Vector((fx * math.cos(e) * (RX + th), math.sin(e) * (RY + th), fz * math.cos(e) * (RZ + th))) + cen
            vs.append(G(p.x, p.y, p.z))
            row.append(math.degrees(e) >= emin(math.degrees(a)) - 0.01)
        keep.append(row)
    faces = []
    W = na + 1
    for j in range(ne):
        for i in range(na):
            if keep[j][i] and keep[j][i + 1] and keep[j + 1][i] and keep[j + 1][i + 1]:
                faces.append((j * W + i, (j + 1) * W + i, (j + 1) * W + i + 1, j * W + i + 1))
    me = bpy.data.meshes.new("sac"); me.from_pydata(vs, [], faces); me.update()
    o = bpy.data.objects.new("sac", me); c.objects.link(o); o.data.materials.append(SAC_B)
    cB = G(cen.x, cen.y, cen.z)
    if sum(p.normal.dot(p.center - cB) for p in me.polygons) < 0:
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.reverse_faces(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    for p in me.polygons:
        p.use_smooth = True
    # arka saç kütlesi: enseden sırtın ortasına inen, sırtı saran kavisli tek tabaka (iki yüzlü kalınlık)
    nu, nv = 16, 10
    outer, inner = [], []
    for j in range(nv + 1):
        v = j / nv
        y = 0.1 - 0.56 * v
        half = math.radians(96 - 30 * v)                 # aşağı indikçe daralır, omuzların arkasında kalır
        rr = 0.126 + 0.05 * min(1.0, v * 3.0)            # ense → omuz arkası açılır (hacimli)
        for i in range(nu + 1):
            u = -1 + 2 * i / nu
            a = math.pi + u * half                       # π = tam arka
            wav = 0.006 * math.sin(u * 9 + v * 5)
            x = math.sin(a) * (rr + wav) * (1.0 - 0.18 * v)
            z = math.cos(a) * (rr + wav) - 0.012 - 0.05 * v * v
            if v > 0.25:
                z = min(z, -0.125 - 0.02 * v)             # sırt yüzeyinin dışında kal
            outer.append(Vector((x, y - 0.03 * abs(u) * v, z)))
            inner.append(Vector((x * 0.9, y - 0.03 * abs(u) * v, z * 0.9 + 0.004)))
    vs = [G(p.x, p.y, p.z) for p in outer] + [G(p.x, p.y, p.z) for p in inner]
    W = nu + 1; N = len(outer)
    faces = []
    for j in range(nv):
        for i in range(nu):
            a0 = j * W + i
            faces.append((a0, a0 + 1, a0 + W + 1, a0 + W))
            faces.append((N + a0, N + a0 + W, N + a0 + W + 1, N + a0 + 1))
    for j in range(nv):
        for i in (0, nu):
            a0 = j * W + i
            faces.append((a0, a0 + W, N + a0 + W, N + a0))
    for i in range(nu):
        a0 = nv * W + i
        faces.append((a0, N + a0, N + a0 + 1, a0 + 1))
    me = bpy.data.meshes.new("arka"); me.from_pydata(vs, [], faces); me.update()
    o = bpy.data.objects.new("arka", me); c.objects.link(o); o.data.materials.append(SAC_B)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    for p in me.polygons:
        p.use_smooth = True
    # üstünde akan dalgalı perçemler (doku), uçları sivrilen
    for k in range(16):
        u = -0.9 + 1.8 * k / 15
        a = math.pi + u * math.radians(82)
        pts = []
        for s_ in range(7):
            v = s_ / 6.0
            rr = 0.124 + 0.035 * min(1.0, v * 3.0)
            x = math.sin(a) * rr * (1.0 - 0.18 * v) + 0.01 * math.sin(v * 6 + k)
            z = math.cos(a) * rr - 0.016 - 0.05 * v * v
            if v > 0.25:
                z = min(z, -0.132 - 0.02 * v)
            pts.append((x, 0.11 - (0.5 + 0.08 * math.sin(k * 1.3)) * v, z - 0.006))
        ribbon(c, SAC_B, pts, 0.05, 0.014, 0.014, (math.sin(a), 0, math.cos(a)), 0.3 * math.sin(k))
    # ön perçem: yalnız sağ omzun önüne dökülen, dalgalı geniş tek perçem (iki şerit); sol taraf arkaya atılmış
    for k in range(2):
        r0 = Vector((0.1 + k * 0.006, 0.105 - k * 0.015, 0.025 - k * 0.012))
        pts = [r0, Vector((0.118, 0.02, 0.06)), Vector((0.132, -0.08, 0.098)), Vector((0.142, -0.17, 0.118)),
               Vector((0.135 + 0.012 * k, -0.25, 0.128)), Vector((0.122 + 0.01 * k, -0.31, 0.124))]
        for j, p in enumerate(pts):
            p.x += 0.008 * math.sin(j * 1.7 + k)
        ribbon(c, SAC_B, [tuple(p) for p in pts], 0.075, 0.02, 0.02, (1, 0, 0.6), 0.5)
    # sol yanda kulak arkasına atılmış kısa perçem
    pts = [(-0.098, 0.12, 0.02), (-0.108, 0.06, -0.03), (-0.105, -0.02, -0.07), (-0.1, -0.1, -0.1)]
    ribbon(c, SAC_B, pts, 0.06, 0.03, 0.02, (-1, 0, 0), -0.3)
    export(c, "balmis_sac")

def makyaj():
    c = coll_new("mk")
    for sx in (-0.036, 0.036):
        sg = 1 if sx > 0 else -1
        # üst kirpik + kuyruklu eyeliner (göz kapağı çizgisi boyunca)
        pts = []
        for k in range(7):
            t = k / 6.0
            x = sx + sg * (-0.017 + t * 0.034)
            pts.append((x, 0.1405 + 0.0035 * math.sin(t * math.pi) + (0.003 * t * t if True else 0), 0.0965 - 0.006 * abs(t - 0.5) * 2))
        pts.append((sx + sg * 0.024, 0.1465, 0.092))
        ribbon(c, KIRPIK, pts, 0.0035, 0.0015, 0.0022, (0, 0, 1))
        for k in range(9):
            t = k / 8.0
            x = sx + sg * (-0.014 + t * 0.03)
            y = 0.1415 + 0.0035 * math.sin(t * math.pi)
            z = 0.0975 - 0.005 * abs(t - 0.5) * 2
            ribbon(c, KIRPIK, [(x, y, z), (x + sg * 0.002 * t, y + 0.004, z + 0.004), (x + sg * 0.004 * t, y + 0.006, z + 0.003)], 0.0016, 0.0006, 0.0008, (0, 0, 1))
        # kemerli ince kaş
        bp = []
        for k in range(6):
            t = k / 5.0
            x = sx + sg * (-0.02 + t * 0.042)
            bp.append((x, 0.1535 + 0.006 * math.sin(t * math.pi * 0.85) - 0.003 * t, 0.0935 - 0.01 * t * t))
        ribbon(c, KAS, bp, 0.0055, 0.0022, 0.003, (0, 0, 1))
    export(c, "balmis_makyaj")

# kadın gövde profili üstüne palto (y, r) — z ekseni 0.74
PRO = [(-0.56, 0.205), (-0.42, 0.188), (-0.28, 0.172), (-0.14, 0.16), (-0.02, 0.152), (0.1, 0.143), (0.2, 0.152),
       (0.31, 0.17), (0.4, 0.178), (0.47, 0.176), (0.515, 0.145), (0.542, 0.105), (0.555, 0.078)]
ZS = 0.74

def r_at(y):
    for i in range(len(PRO) - 1):
        (y0, r0), (y1, r1) = PRO[i], PRO[i + 1]
        if y0 <= y <= y1:
            return r0 + (r1 - r0) * (y - y0) / (y1 - y0)
    return PRO[-1][1]

def zf(y, x, bust=True):
    r = r_at(y)
    z = ZS * math.sqrt(max(r * r - x * x, 0.0))
    if bust and 0.26 < y < 0.44:
        z += 0.022 * math.sin((y - 0.26) / 0.18 * math.pi) * max(0.0, 1 - abs(abs(x) - 0.06) / 0.08)
    return z

def palto():
    c = coll_new("palto")
    # gövde: lathe + göğüs dolgunluğu için ön vertex itme
    prof = [(r, y) for (y, r) in PRO]
    o = lathe(c, PALTO, prof, 44, None, 1.0, ZS, (0, 0, 0))
    me = o.data
    for v in me.vertices:
        p = Vector((v.co.x, v.co.z, -v.co.y))           # Blender→Godot
        if p.z > 0 and 0.26 < p.y < 0.44:
            p.z += 0.022 * math.sin((p.y - 0.26) / 0.18 * math.pi) * max(0.0, 1 - abs(abs(p.x) - 0.06) / 0.08)
        # yırtmaç izi: arka ortada etek açıklığı hissi
        q = G(p.x, p.y, p.z)
        v.co = q
    me.update()
    # omuz kapakları
    for sx in (-1, 1):
        blob(c, PALTO, (sx * 0.14, 0.474, 0.0), (0.075, 0.072, 0.076), (0, 0, sx * 0.25), 2)
    # yaka: arkada dik yaka bandı + önde klapalar (V)
    pts = []
    for k in range(11):
        a = math.radians(-100 + k * 20)
        pts.append((math.sin(a) * 0.085, 0.555 + 0.012 * math.cos(a), -math.cos(a) * 0.072))
    tube(c, PALTO, pts, 0.018, 2)
    for sx in (-1, 1):
        a = (sx * 0.075, 0.545, zf(0.545, 0.075) + 0.008)
        b = (sx * 0.12, 0.42, zf(0.42, 0.12, False) + 0.02)
        cc = (sx * 0.028, 0.29, zf(0.29, 0.028) + 0.01)
        vs = [G(*a), G(*b), G(*cc), G(a[0], a[1], a[2] + 0.008), G(b[0], b[1], b[2] + 0.008), G(cc[0], cc[1], cc[2] + 0.008)]
        _obj(c, vs, [(0, 1, 2), (3, 5, 4), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], PALTO_K)
    # kruvaze altın düğmeler (2×3)
    for sx in (-0.045, 0.045):
        for y in (0.24, 0.15, 0.06):
            p = (sx, y, zf(y, sx) + 0.006)
            cyl(c, ALTIN, p, 0.011, 0.006, 14, axis='Z')
    # ön kapanış çizgisi
    y = -0.56
    while y < 0.29:
        box(c, PALTO_K, (0.012, y + 0.02, zf(y, 0.012) + 0.003), (0.006, 0.042, 0.006))
        y += 0.04
    # kemer + toka
    lathe(c, PALTO_K, [(0.146, 0.08), (0.149, 0.095), (0.146, 0.11)], 44, None, 1.0, ZS * 1.03)
    box(c, ALTIN, (0, 0.095, zf(0.095, 0) + 0.012), (0.05, 0.035, 0.006))
    box(c, PALTO, (0, 0.095, zf(0.095, 0) + 0.008), (0.03, 0.018, 0.006))
    # kapaklı cepler
    for sx in (-1, 1):
        x = sx * 0.1
        z = zf(-0.12, x) + 0.004
        box(c, PALTO_K, (x, -0.12, z), (0.11, 0.035, 0.012), yaw=math.atan2(x, 0.3) * 0.6, pitch=0.12)
    # isimlik (sol göğüs)
    box(c, ALTIN, (0.085, 0.4, zf(0.4, 0.085) + 0.006), (0.06, 0.015, 0.004), yaw=0.35)
    # steteskop: boyundan göğse sarkan altın/siyah
    pts = []
    for k in range(13):
        a = math.radians(-110 + k * 18.3)
        r = 0.098
        pts.append((math.sin(a) * r, 0.54 - 0.02 * math.cos(a) - (0.0 if abs(math.sin(a)) < 0.9 else 0.0), -math.cos(a) * 0.088))
    tube(c, STET, pts, 0.006, 1)
    for sx in (-1, 1):
        start = (sx * 0.092, 0.535, 0.035)
        tube(c, STET, [start, (sx * 0.09, 0.44, zf(0.44, 0.09) + 0.015), (sx * 0.075, 0.34, zf(0.34, 0.075) + 0.02),
                       (sx * 0.055, 0.27, zf(0.27, 0.055) + 0.015)], 0.0055, 1)
    cyl(c, ALTIN, (-0.055, 0.25, zf(0.25, 0.055) + 0.02), 0.02, 0.012, 16, axis='Z')
    cyl(c, ALTIN, (0.055, 0.25, zf(0.25, 0.055) + 0.02), 0.012, 0.02, 10)
    # etek ucu biye + arka yırtmaç
    lathe(c, PALTO_K, [(0.205, -0.565), (0.208, -0.55), (0.205, -0.535)], 44, None, 1.0, ZS * 1.01)
    box(c, PALTO_K, (0, -0.45, -zf(-0.45, 0) - 0.003), (0.006, 0.22, 0.006))
    export(c, "balmis_palto")

def kollar():
    c = coll_new("ku")
    lathe(c, PALTO, [(0.064, 0.03), (0.066, -0.02), (0.062, -0.12), (0.057, -0.22), (0.053, -0.3)], 22)
    export(c, "balmis_kol_ust")
    c = coll_new("ka")
    lathe(c, PALTO, [(0.055, 0.03), (0.053, -0.08), (0.052, -0.17), (0.058, -0.24), (0.062, -0.255)], 22)
    lathe(c, PALTO_K, [(0.06, -0.2), (0.066, -0.21), (0.066, -0.245), (0.061, -0.252)], 22)
    lathe(c, ALTIN, [(0.0665, -0.209), (0.068, -0.212), (0.0665, -0.215)], 22)
    export(c, "balmis_kol_alt")

def cizme(side):
    c = coll_new("cz")
    # sivri burunlu saya
    box(c, RUGAN, (0, -0.02, 0.02), (0.08, 0.06, 0.2), bevel=0.02)
    blob(c, RUGAN, (0, -0.032, 0.13), (0.04, 0.03, 0.08), (0.05, 0, 0), 2)
    # ince topuk + kırmızı taban
    box(c, TABAN, (0, -0.052, 0.07), (0.075, 0.01, 0.17))
    cyl(c, RUGAN, (0, -0.02, -0.07), 0.016, 0.075, 10, r2=0.024)
    cyl(c, TABAN, (0, -0.057, -0.07), 0.012, 0.006, 8)
    box(c, RUGAN, (0, 0.0, -0.06), (0.075, 0.07, 0.05), pitch=0.35, bevel=0.015)
    # bilek konçu
    lathe(c, RUGAN, [(0.048, -0.02), (0.05, 0.04), (0.048, 0.1), (0.05, 0.12)], 20, None, 1.0, 1.05)
    box(c, ALTIN, (side * 0.05, 0.05, 0.0), (0.004, 0.1, 0.008))
    export(c, "balmis_cizme_" + ("r" if side > 0 else "l"))

# ----------------------------------------------------------------- v0.87: Balmis'e özel yüz (oyunun ortak yüz tipi değil)
TEN = M("ten", (0.95, 0.82, 0.72), 0.55)
DUDAK = M("dudak", (0.72, 0.08, 0.16), 0.25)
GOZ_B = M("goz_beyaz", (0.96, 0.95, 0.93), 0.15)
IRIS = M("iris", (0.36, 0.48, 0.24), 0.15)
PUPIL = M("pupil", (0.01, 0.01, 0.01), 0.1)
PARLAMA = M("parlama", (1.0, 1.0, 1.0), 0.0, emit=3.0)
BURUN_D = M("burun_delik", (0.35, 0.18, 0.15), 0.8)

HC = Vector((0.0, 0.124, 0.0))
HR = (0.09, 0.104, 0.097)
EY, EX = 0.133, 0.034          # göz hizası ve aralığı
ALLIK = M("allik", (0.95, 0.35, 0.4), 0.6, alpha=0.22)

def face_z(x, y):
    """yüz yüzeyinin ön z'si (kafa elipsoidi + çene daralması)"""
    k = 1.0 - (x / (HR[0] * _jaw(y))) ** 2 - ((y - HC.y) / HR[1]) ** 2
    return HR[2] * math.sqrt(max(k, 0.0)) * _chin_z(y)

def _jaw(y):
    if y > 0.095:
        return 1.0
    t = min(1.0, (0.095 - y) / 0.085)
    return 1.0 - 0.34 * (t * t * (3 - 2 * t))

def _chin_z(y):
    return 1.0 + (0.04 * max(0.0, (0.055 - y) / 0.045) if y < 0.055 else 0.0)

def bas():
    c = coll_new("bas")
    # v0.87.2: yumuşak kalp yüz — dolgun elmacık, küçük zarif çene, iri badem gözler, küçük kalkık burun, dolgun dudak
    nu, nv = 56, 40
    vs = []
    for j in range(nv + 1):
        th = math.pi * j / nv
        for i in range(nu):
            ph = 2 * math.pi * i / nu
            x = math.sin(th) * math.sin(ph) * HR[0]
            y = math.cos(th) * HR[1]
            z = math.sin(th) * math.cos(ph) * HR[2]
            yy = HC.y + y
            x *= _jaw(yy)
            if z > 0:
                z *= _chin_z(yy)
            if yy < 0.04:
                z -= (0.04 - yy) * 0.25
            def g(cx, cy, cz, sg, amp):
                d2 = (x - cx) ** 2 + (yy - cy) ** 2 + (z - cz) ** 2
                return amp * math.exp(-d2 / (2 * sg * sg))
            n = Vector((x / HR[0], y / HR[1], z / HR[2])).normalized()
            dd = 0.0
            for sx in (-1, 1):
                dd += g(sx * 0.048, 0.104, 0.072, 0.022, 0.006)       # dolgun elmacık
                dd -= g(sx * EX, EY, 0.087, 0.013, 0.004)             # hafif göz çukuru
                dd += g(sx * 0.033, EY + 0.02, 0.09, 0.014, 0.0015)   # yumuşak kaş kemeri
            dd += g(0.0, 0.034, 0.08, 0.012, 0.0022)                  # küçük yuvarlak çene ucu
            vs.append(Vector((x, yy, z)) + n * dd)
    faces = []
    for j in range(nv):
        for i in range(nu):
            a = j * nu + i; b = j * nu + (i + 1) % nu
            faces.append((a, b, b + nu, a + nu))
    o = _obj(c, [G(v.x, v.y, v.z) for v in vs], faces, TEN)
    md = o.modifiers.new("ss", 'SUBSURF'); md.levels = 1
    for p_ in o.data.polygons:
        p_.use_smooth = True
    # küçük, kalkık uçlu burun (kesitlerle loft)
    secs = [(0.124, 0.0032, 0.0008), (0.117, 0.0036, 0.0034), (0.11, 0.0044, 0.0068),
            (0.102, 0.0072, 0.0112), (0.096, 0.0086, 0.0118), (0.092, 0.0078, 0.0082), (0.0895, 0.0062, 0.0028)]
    m = 12
    nvs = []
    for (y, w, pz) in secs:
        z0 = face_z(0.0, y) - 0.004
        for k in range(m + 1):
            t = -math.pi / 2 + math.pi * k / m
            nvs.append(G(math.sin(t) * w, y + (0.0012 * math.cos(t) if y < 0.1 else 0.0), z0 + 0.004 + pz * math.cos(t) ** 0.7))
    nf = []
    for a_ in range(len(secs) - 1):
        for k in range(m):
            p0 = a_ * (m + 1) + k
            nf.append((p0, p0 + 1, p0 + m + 2, p0 + m + 1))
    no = _obj(c, nvs, nf, TEN)
    for p_ in no.data.polygons:
        p_.use_smooth = True
    for sx in (-1, 1):
        blob(c, TEN, (sx * 0.0088, 0.0935, face_z(0.0088, 0.0935) + 0.0035), (0.0055, 0.0045, 0.0055), (0, 0, 0), 2)
        blob(c, BURUN_D, (sx * 0.0046, 0.0898, face_z(0.0, 0.09) + 0.009), (0.0022, 0.001, 0.0022), (0, 0, 0), 1)
    # dudaklar: dolgun, belirgin kalp yayı, gül kurusu
    zl = face_z(0.0, 0.062)
    for sx in (-1, 1):
        blob(c, DUDAK, (sx * 0.0062, 0.0655, zl + 0.0016), (0.0098, 0.0042, 0.0062), (0.0, 0.0, -sx * 0.2), 2)
        blob(c, DUDAK, (sx * 0.0135, 0.064, zl - 0.0018), (0.0068, 0.0027, 0.0048), (0.0, 0.0, -sx * 0.38), 2)
    blob(c, DUDAK, (0.0, 0.0567, zl + 0.0008), (0.0158, 0.0064, 0.0074), (0.15, 0.0, 0.0), 2)
    box(c, M("agiz_ici", (0.25, 0.05, 0.06), 0.6), (0.0, 0.0612, zl - 0.0005), (0.028, 0.0016, 0.006))
    # allık (saydam pembe, elmacıkta)
    for sx in (-1, 1):
        blob(c, ALLIK, (sx * 0.05, 0.105, face_z(0.05, 0.105) + 0.0035), (0.014, 0.009, 0.004), (0, sx * 0.55, 0), 2)
    # iri badem gözler: ela-yeşil iris, iki parlama, ince kapaklar (göz açık kalır)
    for sx in (-1, 1):
        ex = sx * EX
        ez = face_z(ex, EY) - 0.0088
        blob(c, GOZ_B, (ex, EY, ez), (0.0158, 0.0098, 0.0098), (0, sx * 0.14, sx * -0.07), 2)
        cyl(c, IRIS, (ex - sx * 0.0008, EY - 0.0004, ez + 0.0088), 0.0078, 0.0016, 24, axis='Z')
        cyl(c, M("iris_koyu", (0.12, 0.16, 0.06), 0.2), (ex - sx * 0.0008, EY - 0.0004, ez + 0.0084), 0.0084, 0.0012, 24, axis='Z')
        cyl(c, PUPIL, (ex - sx * 0.0008, EY - 0.0004, ez + 0.0097), 0.0036, 0.0006, 16, axis='Z')
        blob(c, PARLAMA, (ex - sx * 0.0008 + 0.0026, EY + 0.0026, ez + 0.0102), (0.0016, 0.0016, 0.0005), (0, 0, 0), 1)
        blob(c, PARLAMA, (ex - sx * 0.0008 - 0.0022, EY - 0.0028, ez + 0.0101), (0.0008, 0.0008, 0.0004), (0, 0, 0), 1)
        blob(c, TEN, (ex, EY + 0.0088, ez + 0.0016), (0.0168, 0.0036, 0.0102), (0.3, sx * 0.14, sx * -0.12), 2)   # üst kapak (ince)
        blob(c, TEN, (ex, EY - 0.0094, ez + 0.0006), (0.0152, 0.0022, 0.0092), (-0.2, sx * 0.14, sx * 0.05), 2)   # alt kapak
    # makyaj: kuyruklu eyeliner, uzun kıvrık kirpikler, yumuşak kemerli kaş
    for sx in (-1, 1):
        ex = sx * EX
        ez = face_z(ex, EY) - 0.0088
        def lidz(x):
            u = (x - ex) / 0.0158
            return ez + 0.0098 * math.sqrt(max(0.0, 1 - u * u)) + 0.0024
        pts = []
        for k in range(9):
            t = k / 8.0
            x = ex + sx * (-0.0158 + t * 0.0316)
            pts.append((x, EY + 0.0078 + 0.0034 * math.sin(t * math.pi), lidz(x)))
        pts.append((ex + sx * 0.0215, EY + 0.0128, ez + 0.0035))
        ribbon(c, KIRPIK, pts, 0.0032, 0.0014, 0.0018, (0, 0, 1))
        for k in range(14):
            t = (k + 0.5) / 14.0
            x = ex + sx * (-0.014 + t * 0.031)
            y = EY + 0.0082 + 0.0034 * math.sin(t * math.pi)
            z = lidz(x)
            L = 0.0055 + 0.0045 * t
            ribbon(c, KIRPIK, [(x, y, z), (x + sx * 0.0015 * t, y + L * 0.55, z + L * 0.75), (x + sx * 0.003 * t, y + L, z + L * 0.6)], 0.0017, 0.0005, 0.0007, (0, 0, 1))
        for k in range(6):
            t = (k + 0.5) / 6.0
            x = ex + sx * (-0.008 + t * 0.022)
            y = EY - 0.0096
            z = face_z(x, y) - 0.0072 + 0.0098 * math.sqrt(max(0.0, 1 - ((x - ex) / 0.0152) ** 2))
            ribbon(c, KIRPIK, [(x, y, z), (x + sx * 0.001, y - 0.0025, z + 0.002)], 0.001, 0.0004, 0.0005, (0, 0, 1))
        bp = []
        for k in range(7):
            t = k / 6.0
            x = sx * (0.014 + t * 0.034)
            y = EY + 0.0185 + 0.0055 * math.sin(min(1.0, t * 1.2) * math.pi * 0.85) - 0.0035 * t * t
            bp.append((x, y, face_z(x, y) + 0.0011))
        ribbon(c, KAS, bp, 0.0042, 0.0015, 0.0014, (0, 0, 1))
    # boyun (gövdenin boyun silindirini örter, çene altına kaynaşır)
    lathe(c, TEN, [(0.036, -0.06), (0.035, 0.0), (0.036, 0.03), (0.04, 0.05), (0.03, 0.07), (0.0, 0.075)], 24, None, 1.0, 0.92, (0, 0, -0.01))
    # kulaklar (saçın altında kalır, küpe yeri)
    for sx in (-1, 1):
        blob(c, TEN, (sx * 0.083, 0.112, -0.004), (0.008, 0.021, 0.013), (0, sx * 0.3, 0), 2)
    export(c, "balmis_bas")

for fn in (bas, sac, makyaj, palto, kollar, lambda: cizme(1), lambda: cizme(-1)):
    fn()
result = {"stats": STATS, "out": OUT}
