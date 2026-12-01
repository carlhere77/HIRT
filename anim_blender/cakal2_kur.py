# HIRT v0.87.0 — Çakallar kıyafet + sakal (Blender 5.x). v086_kur.py yardımcılarını kullanır.
# Her parça karakterin eklem pivotuna oturacak ölçüde (Godot ekseni, kemik kökeni = eklem). Oyunda yapı (build)
# katsayısı ile x/z ölçeklenir. Sol/sağ ayrı model (aynalama yüz yönünü bozmasın diye).
#   cakal_parka        gövde: uzun askeri parka — omuz kapakları, fermuarlı ön pervaz, iki göğüs + iki alt cep
#                      (kapaklı, düğmeli), bel büzgüsü ve kordon uçları, sırt boyunduruğu dikişi, arkada toplu kapüşon
#                      ve kürk şerit, etek ucu bandı
#   cakal_kol_ust      üst kol kolluğu (dikiş, kırışıklar)       cakal_kol_alt  ön kol + ribanalı manşet
#   cakal_uyluk_l/_r   kargo pantolon uyluk (dışta körüklü kargo cebi, kapak, dikişler)
#   cakal_baldir       baldır + bota sokulmuş büzgülü paça
#   cakal_bot_l/_r     askeri bot: tırtıklı taban, topuk, burun kapağı, konç, yastıklı ağız, kuşgözü + çapraz bağcık
#   cakal_sakal2       çene hattını saran gür sakal kabuğu (gürültüyle dağınık), favoriler, bıyık, sarkan tutamlar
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
OUT = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "v087")
os.makedirs(OUT, exist_ok=True)
random.seed(87)

PARKA = M("parka", (0.2, 0.28, 0.15), 0.85)
PARKA_K = M("parka_koyu", (0.13, 0.18, 0.1), 0.85)
FERMUAR = M("fermuar", (0.55, 0.55, 0.52), 0.35, 0.8)
KURK = M("kurk", (0.42, 0.37, 0.3), 0.95)
PANT = M("pantolon", (0.16, 0.17, 0.12), 0.9)
PANT_K = M("pantolon_koyu", (0.11, 0.12, 0.08), 0.9)
BOT = M("bot", (0.16, 0.11, 0.07), 0.6)
TABAN = M("bot_taban", (0.05, 0.05, 0.05), 0.85)
BAGCIK = M("bagcik", (0.08, 0.07, 0.06), 0.8)
SAC = M("sac", (0.07, 0.05, 0.04), 0.8)

# gövde dış profili (y, r) — karakter gövdesinin ~2.2 cm dışı; z ekseni 0.72 ile basılır
PRO = [(-0.25, 0.2), (-0.15, 0.191), (-0.06, 0.183), (0.03, 0.177), (0.12, 0.172), (0.22, 0.183), (0.33, 0.2),
       (0.43, 0.205), (0.49, 0.203), (0.525, 0.17), (0.548, 0.12), (0.56, 0.088)]
ZS = 0.72

def r_at(y):
    for i in range(len(PRO) - 1):
        (y0, r0), (y1, r1) = PRO[i], PRO[i + 1]
        if y0 <= y <= y1:
            return r0 + (r1 - r0) * (y - y0) / (y1 - y0)
    return PRO[-1][1]

def zsurf(y, x):
    r = r_at(y)
    return ZS * math.sqrt(max(r * r - x * x, 0.0))

def on_front(coll, mat, x, y, s, depth=0.0, rx=0.0):
    """gövde ön yüzüne yapışık kutu (cep, kapak, pervaz)"""
    z = zsurf(y, x) + s[2] * 0.5 - 0.002 + depth
    slope = math.atan2(-x * ZS, max(zsurf(y, x), 0.01) / ZS) * 0.9 if x != 0 else 0.0
    return box(coll, mat, (x, y, z), s, yaw=-slope * 0.0 + math.atan2(x, 0.25) * 0.55, pitch=rx)

def parka():
    c = coll_new("parka")
    # ana gövde: hafif kumaş dalgalı lathe
    prof = [(r, y) for (y, r) in PRO]
    def rip(i, th):
        return 1.0 + 0.006 * math.sin(th * 5 + i * 1.3) + (0.01 if i == 0 else 0.0)
    lathe(c, PARKA, prof, 40, rip, 1.0, ZS, (0, 0, 0))
    # etek ucu bandı ve bel büzgüsü
    lathe(c, PARKA_K, [(0.202, -0.255), (0.205, -0.235), (0.203, -0.215)], 40, None, 1.0, ZS * 1.01)
    lathe(c, PARKA_K, [(0.176, 0.07), (0.18, 0.085), (0.177, 0.1)], 40, lambda i, th: 1.0 + 0.012 * math.sin(th * 22), 1.0, ZS * 1.02)
    # sırt boyunduruğu dikişi
    lathe(c, PARKA_K, [(0.205, 0.425), (0.207, 0.432), (0.205, 0.439)], 40, None, 1.0, ZS * 1.01)
    # omuz kapakları (karakterin omuz küresini örter)
    for sx in (-1, 1):
        blob(c, PARKA, (sx * 0.168, 0.474, 0.0), (0.088, 0.083, 0.086), (0, 0, sx * 0.25), 2)
        # omuz apoleti
        box(c, PARKA_K, (sx * 0.15, 0.528, 0.0), (0.11, 0.012, 0.04), roll=sx * 0.42, bevel=0.004)
        blob(c, FERMUAR, (sx * 0.105, 0.548, 0.0), (0.008, 0.005, 0.008), (0, 0, 0), 1)
    # ön pervaz + fermuar: ön kontur boyunca kısa kutular
    y = -0.25
    while y < 0.53:
        z = zsurf(y, 0.0)
        box(c, PARKA_K, (0.012, y + 0.02, z + 0.004), (0.028, 0.042, 0.01))
        box(c, FERMUAR, (-0.004, y + 0.02, z + 0.007), (0.006, 0.042, 0.006))
        y += 0.04
    box(c, FERMUAR, (-0.004, 0.5, zsurf(0.5, 0) + 0.014), (0.012, 0.03, 0.006))     # fermuar çekeceği
    # göğüs cepleri (kapaklı, düğmeli)
    for sx in (-1, 1):
        x = sx * 0.088
        on_front(c, PARKA, x, 0.345, (0.085, 0.1, 0.014))
        on_front(c, PARKA_K, x, 0.395, (0.092, 0.032, 0.012), 0.008, 0.15)
        on_front(c, FERMUAR, x, 0.388, (0.012, 0.012, 0.006), 0.02)
    # alt cepler (büyük, kapaklı) — biraz yanda
    for sx in (-1, 1):
        x = sx * 0.1
        on_front(c, PARKA, x, -0.06, (0.11, 0.13, 0.016))
        on_front(c, PARKA_K, x, 0.012, (0.118, 0.036, 0.014), 0.01, 0.12)
        on_front(c, FERMUAR, x, 0.005, (0.012, 0.012, 0.006), 0.024)
    # bel kordonu uçları
    for sx in (-1, 1):
        x0 = sx * 0.03
        tube(c, PARKA_K, [(x0, 0.08, zsurf(0.08, x0) + 0.008), (x0 + sx * 0.01, 0.03, zsurf(0.03, x0) + 0.014),
                          (x0 + sx * 0.012, -0.02, zsurf(-0.02, x0) + 0.016)], 0.0035, 1)
        blob(c, FERMUAR, (x0 + sx * 0.012, -0.028, zsurf(-0.02, x0) + 0.016), (0.007, 0.011, 0.007), (0, 0, 0), 1)
    # kapüşon: ensede toplanmış rulo + kürk şerit
    pts = []
    for k in range(13):
        a = math.radians(-120 + k * 20)          # arka yarım halka
        pts.append((math.sin(a) * 0.1, 0.56 + 0.025 * math.cos(a * 0.5), -math.cos(a) * 0.085 - 0.012))
    tube(c, PARKA, pts, 0.042, 3)
    for k in range(40):
        a = math.radians(-118 + k * 6)
        root = (math.sin(a) * 0.112, 0.585 + random.uniform(-0.01, 0.012), -math.cos(a) * 0.1 - 0.012)
        out = Vector((math.sin(a), 0.6, -math.cos(a)))
        strand(c, KURK, root, out + Vector((random.uniform(-0.3, 0.3), random.uniform(0, 0.4), random.uniform(-0.3, 0.3))),
               random.uniform(0.025, 0.04), random.uniform(0.008, 0.012))
    export(c, "cakal_parka")

def kol_ust():
    c = coll_new("kolu")
    lathe(c, PARKA, [(0.073, 0.035), (0.075, -0.02), (0.073, -0.1), (0.068, -0.2), (0.063, -0.28), (0.061, -0.31)], 22,
          lambda i, th: 1.0 + 0.012 * math.sin(th * 3 + i), 1.0, 1.0)
    lathe(c, PARKA_K, [(0.0745, -0.148), (0.0755, -0.153), (0.0745, -0.158)], 22)
    # kırışıklar (dirsek üstü)
    for yy, tl in ((-0.235, 0.25), (-0.265, -0.2)):
        for k in range(1):
            lathe(c, PARKA, [(0.064, yy - 0.006), (0.0675, yy), (0.064, yy + 0.006)], 22, lambda i, th: 1.0 + 0.03 * math.sin(th + tl * 4))
    export(c, "cakal_kol_ust")

def kol_alt():
    c = coll_new("kola")
    lathe(c, PARKA, [(0.064, 0.035), (0.062, -0.04), (0.058, -0.13), (0.054, -0.2), (0.052, -0.238)], 22,
          lambda i, th: 1.0 + 0.014 * math.sin(th * 2 + i * 0.7), 1.0, 0.95)
    # ribanalı manşet
    lathe(c, PARKA_K, [(0.05, -0.236), (0.052, -0.245), (0.051, -0.27), (0.048, -0.285)], 30,
          lambda i, th: 1.0 + 0.05 * (1 if math.cos(th * 15) > 0 else 0), 1.0, 0.95)
    for yy in (-0.06, -0.16):
        lathe(c, PARKA, [(0.058, yy - 0.006), (0.0615, yy), (0.058, yy + 0.006)], 22, lambda i, th: 1.0 + 0.035 * math.sin(th * 2 + yy * 20))
    export(c, "cakal_kol_alt")

def uyluk(side):
    c = coll_new("uy")
    lathe(c, PANT, [(0.103, 0.035), (0.106, -0.07), (0.1, -0.18), (0.089, -0.3), (0.081, -0.4), (0.078, -0.47)], 24,
          lambda i, th: 1.0 + 0.01 * math.sin(th * 3 + i), 1.0, 0.96)
    # yan dikiş
    box(c, PANT_K, (side * 0.098, -0.2, 0.0), (0.006, 0.5, 0.006))
    # körüklü kargo cebi + kapak + düğme (dış yan)
    box(c, PANT, (side * 0.104, -0.23, 0.01), (0.03, 0.135, 0.105), bevel=0.006)
    box(c, PANT_K, (side * 0.112, -0.155, 0.01), (0.024, 0.032, 0.112), roll=side * 0.08, bevel=0.004)
    blob(c, FERMUAR, (side * 0.125, -0.165, 0.01), (0.006, 0.006, 0.006), (0, 0, 0), 1)
    # diz takviyesi (ön)
    box(c, PANT_K, (0.0, -0.4, 0.079), (0.1, 0.1, 0.012), pitch=0.15, bevel=0.005)
    export(c, "cakal_uyluk_" + ("r" if side > 0 else "l"))

def baldir():
    c = coll_new("bal")
    lathe(c, PANT, [(0.078, 0.03), (0.075, -0.08), (0.068, -0.18), (0.062, -0.26), (0.064, -0.3), (0.07, -0.325), (0.066, -0.345)], 22,
          lambda i, th: 1.0 + (0.05 * math.sin(th * 4 + i) if i >= 4 else 0.012 * math.sin(th * 2)), 1.0, 0.97)
    export(c, "cakal_baldir")

def bot(side):
    c = coll_new("bot")
    # taban + tırtıklar + topuk
    box(c, TABAN, (0, -0.058, 0.045), (0.112, 0.026, 0.292), bevel=0.008)
    for k in range(9):
        box(c, TABAN, (0, -0.073, -0.07 + k * 0.03), (0.104, 0.008, 0.012))
    box(c, TABAN, (0, -0.066, -0.075), (0.1, 0.03, 0.07), bevel=0.006)
    # saya, burun kapağı, topuk desteği
    box(c, BOT, (0, -0.012, 0.03), (0.104, 0.075, 0.23), bevel=0.02)
    blob(c, BOT, (0, -0.02, 0.14), (0.054, 0.04, 0.07), (0.1, 0, 0), 2)
    blob(c, TABAN, (0, -0.028, 0.168), (0.05, 0.03, 0.045), (0.2, 0, 0), 2)
    box(c, BOT, (0, -0.0, -0.075), (0.1, 0.07, 0.05), bevel=0.015)
    # konç + yastıklı ağız
    lathe(c, BOT, [(0.06, -0.02), (0.061, 0.04), (0.058, 0.1), (0.06, 0.125)], 20, None, 1.0, 1.05)
    lathe(c, PANT_K, [(0.06, 0.12), (0.064, 0.13), (0.058, 0.14)], 20, None, 1.0, 1.05)
    # dil + kuşgözü + çapraz bağcık
    box(c, BOT, (0, 0.03, 0.058), (0.04, 0.16, 0.012), pitch=-0.35)
    for k in range(6):
        t = k / 5.0
        yy = -0.005 + t * 0.12
        zz = 0.085 - t * 0.03
        for sx in (-1, 1):
            blob(c, FERMUAR, (sx * 0.022, yy, zz), (0.005, 0.005, 0.004), (0, 0, 0), 1)
        if k < 5:
            yy2 = -0.005 + (k + 1) / 5.0 * 0.12
            zz2 = 0.085 - (k + 1) / 5.0 * 0.03
            tube(c, BAGCIK, [(-0.022, yy, zz + 0.004), (0.022, yy2, zz2 + 0.004)], 0.0028, 0)
            tube(c, BAGCIK, [(0.022, yy, zz + 0.004), (-0.022, yy2, zz2 + 0.004)], 0.0028, 0)
    # fiyonk
    tube(c, BAGCIK, [(0, 0.12, 0.06), (side * 0.03, 0.1, 0.07), (side * 0.035, 0.06, 0.075)], 0.003, 0)
    export(c, "cakal_bot_" + ("r" if side > 0 else "l"))

def sakal2():
    c = coll_new("sk2")
    cen = Vector((0.0, 0.05, 0.025))
    RX, RY, RZ = 0.073, 0.061, 0.078
    na, ne = 34, 16
    vs = []
    keep = []
    for j in range(ne + 1):
        e = math.radians(62 - j * (62 + 85) / ne)        # +62° (yanak) → −85° (çene altı)
        row = []
        for i in range(na + 1):
            a = math.radians(-112 + i * 224 / na)      # 0 = ön
            fx, fz = math.sin(a), math.cos(a)
            cy = math.sin(e); cr = math.cos(e)
            # kalınlık: çenede gür, yanakta ince; dağınık gürültü
            th = 0.009 + 0.016 * max(0.0, -cy) + 0.006 * max(0.0, fz) + random.uniform(-0.003, 0.004)
            p = Vector((fx * cr * (RX + th), cy * (RY + th), fz * cr * (RZ + th))) + cen
            # çene ucu sivri ve aşağı sarkık
            if cy < -0.3:
                p.y -= 0.018 * (-cy - 0.3) * max(0.0, fz) ** 2
                p.z += 0.01 * (-cy - 0.3) * max(0.0, fz)
            vs.append(G(p.x, p.y, p.z))
            # maske: üst kenar yanakta elmacık altı, önde ağız + üst dudak boşluğu
            ok = True
            deg_a = math.degrees(a); deg_e = math.degrees(e)
            top = 20 + 38 * min(1.0, abs(deg_a) / 95.0)       # önde düşük, yanlarda (favori) yüksek
            if deg_e > top:
                ok = False
            if abs(deg_a) < 32 and -8 < deg_e < 30:          # ağız
                ok = False
            row.append(ok)
        keep.append(row)
    faces = []
    W = na + 1
    for j in range(ne):
        for i in range(na):
            if keep[j][i] and keep[j][i + 1] and keep[j + 1][i] and keep[j + 1][i + 1]:
                faces.append((j * W + i, j * W + i + 1, (j + 1) * W + i + 1, (j + 1) * W + i))
    me = bpy.data.meshes.new("sk"); me.from_pydata(vs, [], faces); me.update()
    o = bpy.data.objects.new("sk", me); c.objects.link(o); o.data.materials.append(SAC)
    # normaller dışa: merkezden uzağa bakmıyorsa çevir
    me.calc_loop_triangles() if hasattr(me, "calc_loop_triangles") else None
    cB = G(cen.x, cen.y, cen.z)
    s = 0.0
    for p in me.polygons:
        s += p.normal.dot(p.center - cB)
    if s < 0:
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.reverse_faces(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    for p in me.polygons:
        p.use_smooth = True
    # v0.87.0b: sivri çubuk tutamlar yerine yüzeye yatık, aşağı akan yumuşak sakal kümeleri (dalgalı doku)
    def clump(a_deg, e_deg, lift, sx, sy, sz, tilt=0.0):
        a = math.radians(a_deg); e = math.radians(e_deg)
        fx, fz = math.sin(a), math.cos(a)
        p = Vector((fx * math.cos(e) * (RX + lift), math.sin(e) * (RY + lift), fz * math.cos(e) * (RZ + lift))) + cen
        if math.sin(e) < -0.3:
            p.y -= 0.018 * (-math.sin(e) - 0.3) * max(0.0, fz) ** 2
        blob(c, SAC, tuple(p), (sx, sy, sz), (0.35 * fz + tilt, a, 0.0), 1)
    for k in range(150):
        a = random.uniform(-104, 104)
        e = random.uniform(-82, 40)
        top = 18 + 38 * min(1.0, abs(a) / 95.0)
        if e > top or (abs(a) < 34 and -6 < e < 32):
            continue
        thick = 0.014 + 0.012 * max(0.0, -math.sin(math.radians(e)))
        clump(a, e, thick, random.uniform(0.011, 0.016), random.uniform(0.022, 0.034), 0.009)
    # çene ucunda aşağı sarkan dolgun uç
    for k in range(14):
        a = random.uniform(-38, 38)
        clump(a, random.uniform(-80, -62), 0.028, random.uniform(0.014, 0.02), random.uniform(0.03, 0.045), 0.012)
    # bıyık: iki yana kıvrılan dolgun yaylar, uçlar aşağı
    for sx in (-1, 1):
        for k in range(6):
            t = k / 5.0
            x = sx * (0.006 + t * 0.03)
            y = 0.074 - t * t * 0.022
            z = 0.1 - t * 0.016
            blob(c, SAC, (x, y, z), (0.011, 0.007 + 0.002 * (1 - t), 0.008), (0.2, sx * (0.3 + t * 0.6), sx * (0.15 + t * 0.9)), 1)
    export(c, "cakal_sakal2")

for fn in (parka, kol_ust, kol_alt, lambda: uyluk(1), lambda: uyluk(-1), baldir, lambda: bot(1), lambda: bot(-1), sakal2):
    fn()
result = {"stats": STATS, "out": OUT}
