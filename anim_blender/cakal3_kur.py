# HIRT v0.96.0 — ÇAKALLAR yeniden tasarım: kötü adam tipi (Blender 5.x). v086_kur.py yardımcılarını kullanır.
# Godot ekseni (x sağ, y yukarı, z ön), kemik kökeni = eklem. Renkler Godot'ta malzeme adına göre atanır.
#   cakal3_bas      kafa (özel yüz): uzun, köşeli yüz — sert kare çene ve belirgin çene açıları, çökük yanaklar,
#                   keskin elmacık, ağır kaş kemeri, derine gömülü kısık gözler (ağır üst kapak), kırık/eğri burun,
#                   aşağı kıvrık ince dudaklar, nazolabial çizgiler, sol kaştan yanağa inen yara izi, kirli sakal gölgesi
#   cakal3_sac      yanları ve ensesi kazınmış, üstü geriye yatırılmış (taranmış çizgili) saç
#   cakal3_sakal    keskin hatlı keçi sakal (Van Dyke) + ince, uçları aşağı inen bıyık
#   cakal3_ceket    gövde: siyah deri ceket — geniş yaka/klapa, çapraz (asimetrik) fermuar, fermuarlı cepler,
#                   apoletler, belde kemer + toka, sırt boyunduruğu; altında bordo gömlek, boyunda altın zincir
#   cakal3_kol_ust / cakal3_kol_alt   deri kollar (dirsek kırışıkları, fermuarlı manşet)
#   cakal3_uyluk_l/_r, cakal3_baldir  dar kesim koyu kot (yan dikiş, diz kırışığı)
import os, math, random
import bpy, bmesh
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
SRC = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "v086_kur.py")
if not os.path.exists(SRC):
    SRC = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-Arsiv", "anim_blender", "v086_kur.py")
_code = open(SRC, encoding="utf-8").read()
_code = _code[:_code.index("for fn in (bere, sakal")]
_code = _code.replace('SC_NAME = "HIRT_v086"', 'SC_NAME = "HIRT_cakal3"')
exec(compile(_code, SRC, "exec"), globals())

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

OUT = os.path.join(os.path.expanduser("~"), "Downloads", "HIRT_cakal3", "out")
os.makedirs(OUT, exist_ok=True)
random.seed(1903)

def ribbon(c, mat, pts, w0, w1, th, out_hint=(0, 0, -1), twist=0.0):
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

def smooth01(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)

# ------------------------------------------------------------------------------------------- malzemeler
TEN = M("ten", (0.84, 0.64, 0.5), 0.6)
DUDAK = M("dudak", (0.62, 0.42, 0.38), 0.55)
GOZ_B = M("goz_beyaz", (0.9, 0.88, 0.84), 0.2)
IRIS = M("iris", (0.55, 0.38, 0.08), 0.2)
PUPIL = M("pupil", (0.01, 0.01, 0.01), 0.1)
PARLAMA = M("parlama", (1.0, 1.0, 1.0), 0.0, emit=2.0)
BURUN_D = M("burun_delik", (0.3, 0.17, 0.13), 0.8)
AGIZ = M("agiz_ici", (0.2, 0.06, 0.06), 0.7)
KAS = M("kas", (0.03, 0.025, 0.025), 0.8)
YARA = M("yara", (0.72, 0.42, 0.4), 0.45)
GOLGE = M("sakal_golge", (0.05, 0.045, 0.045), 0.9, alpha=0.38)
SAC3 = M("sac", (0.05, 0.04, 0.035), 0.45)
SAC_K = M("sac_kisa", (0.25, 0.2, 0.17), 0.9)
DERI = M("deri", (0.05, 0.05, 0.055), 0.32)
DERI_K = M("deri_koyu", (0.02, 0.02, 0.024), 0.36)
GOMLEK = M("gomlek", (0.32, 0.04, 0.06), 0.7)
METAL = M("metal", (0.72, 0.72, 0.75), 0.25, 0.9)
ALTIN = M("altin", (0.9, 0.68, 0.22), 0.22, 0.95)
KOT = M("kot", (0.1, 0.1, 0.12), 0.85)
KOT_K = M("kot_koyu", (0.06, 0.06, 0.07), 0.85)

# ------------------------------------------------------------------------------------------- kafa şekli
HC = Vector((0.0, 0.122, 0.0))
HR = (0.092, 0.113, 0.1)
EY, EX = 0.134, 0.034

def gss(x, y, z, cx, cy, cz, sg, amp):
    d2 = (x - cx) ** 2 + (y - cy) ** 2 + (z - cz) ** 2
    return amp * math.exp(-d2 / (2 * sg * sg))

def head_point(th, ph):
    x = math.sin(th) * math.sin(ph) * HR[0]
    y = math.cos(th) * HR[1]
    z = math.sin(th) * math.cos(ph) * HR[2]
    yy = HC.y + y
    # kare çene: alt yüz genişler (elipsin daralmasını karşılar), çene ucu düz ve geniş
    x *= 1.0 + 0.27 * smooth01((0.064 - yy) / 0.05)
    if z > 0:
        z *= 1.0 + 0.07 * smooth01((0.05 - yy) / 0.035)
    if yy < 0.035:
        z -= (0.035 - yy) * 0.3
    n = Vector((x / HR[0], y / HR[1], z / HR[2])).normalized()
    dd = 0.0
    for sx in (-1, 1):
        dd += gss(x, yy, z, sx * 0.034, 0.153, 0.088, 0.015, 0.0065)     # ağır kaş kemeri
        dd -= gss(x, yy, z, sx * EX, EY, 0.088, 0.012, 0.0068)           # derin göz çukuru
        dd += gss(x, yy, z, sx * 0.058, 0.112, 0.07, 0.012, 0.0068)      # keskin elmacık
        dd -= gss(x, yy, z, sx * 0.058, 0.078, 0.066, 0.016, 0.0085)     # çökük yanak
        dd += gss(x, yy, z, sx * 0.07, 0.036, 0.03, 0.014, 0.0085)       # belirgin çene açısı
        dd -= gss(x, yy, z, sx * 0.077, 0.152, 0.035, 0.016, 0.0035)     # çökük şakak
        for k in range(5):                                               # nazolabial çizgi
            t = k / 4.0
            dd -= gss(x, yy, z, sx * (0.019 + 0.012 * t), 0.096 - 0.034 * t, 0.088 - 0.008 * t, 0.0038, 0.0014)
    dd += gss(x, yy, z, 0.0, 0.151, 0.096, 0.01, 0.0028)                 # kaş arası çıkıntı
    dd += gss(x, yy, z, 0.0, 0.02, 0.083, 0.016, 0.0065)                 # güçlü çene ucu
    dd -= gss(x, yy, z, 0.0, 0.021, 0.094, 0.004, 0.0015)                # çene gamzesi (yarık)
    return Vector((x, yy, z)) + n * dd

HEAD_BVH = None
def build_bvh(o):
    global HEAD_BVH
    bm = bmesh.new(); bm.from_mesh(o.data)
    HEAD_BVH = BVHTree.FromBMesh(bm)
    bm.free()

def surf(x, y, zmax=0.3):
    """yüz yüzeyinin (x, y) noktasındaki ön z'si (başın taban ağı üzerinde ışın)"""
    hit = HEAD_BVH.ray_cast(G(x, y, zmax), Vector((0, 1, 0)))
    if hit[0] is None:
        return None
    return -hit[0].y

def shell(c, mat, mask, thick, x0, x1, y0, y1, nx=48, ny=48, lift=0.0006, noise=0.0):
    """yüz yüzeyini izleyen kapalı katman (sakal, gölge, yara): mask(x,y) True olan ızgara hücreleri"""
    xs = [x0 + (x1 - x0) * i / nx for i in range(nx + 1)]
    ys = [y0 + (y1 - y0) * j / ny for j in range(ny + 1)]
    top = {}; bot = {}
    vs = []
    for j, y in enumerate(ys):
        for i, x in enumerate(xs):
            z = surf(x, y)
            if z is None:
                continue
            th = thick(x, y) if callable(thick) else thick
            th += random.uniform(-noise, noise)
            bot[(i, j)] = len(vs); vs.append(G(x, y, z + lift))
            top[(i, j)] = len(vs); vs.append(G(x, y, z + lift + max(th, 0.0002)))
    faces = []
    cells = set()
    for j in range(ny):
        for i in range(nx):
            q = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            if all(k in top for k in q) and mask(xs[i] + (x1 - x0) / nx * 0.5, ys[j] + (y1 - y0) / ny * 0.5):
                cells.add((i, j))
                faces.append(tuple(top[k] for k in q))
                faces.append(tuple(bot[k] for k in reversed(q)))
    # kenar duvarları
    for (i, j) in cells:
        for (di, dj, a, b) in ((0, -1, (i, j), (i + 1, j)), (1, 0, (i + 1, j), (i + 1, j + 1)),
                               (0, 1, (i + 1, j + 1), (i, j + 1)), (-1, 0, (i, j + 1), (i, j))):
            if (i + di, j + dj) not in cells:
                faces.append((bot[a], bot[b], top[b], top[a]))
    if not faces:
        return None
    me = bpy.data.meshes.new("sh"); me.from_pydata(vs, [], faces); me.update()
    o = bpy.data.objects.new("sh", me); c.objects.link(o); o.data.materials.append(mat)
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    for p in me.polygons:
        p.use_smooth = True
    return o

def head_mesh(c):
    nu, nv = 64, 48
    vs = []
    for j in range(nv + 1):
        th = math.pi * j / nv
        for i in range(nu):
            vs.append(head_point(th, 2 * math.pi * i / nu))
    faces = []
    for j in range(nv):
        for i in range(nu):
            a = j * nu + i; b = j * nu + (i + 1) % nu
            faces.append((a, b, b + nu, a + nu))
    o = _obj(c, [G(v.x, v.y, v.z) for v in vs], faces, TEN)
    for p_ in o.data.polygons:
        p_.use_smooth = True
    return o

def bas():
    c = coll_new("bas")
    o = head_mesh(c)
    build_bvh(o)
    md = o.modifiers.new("ss", 'SUBSURF'); md.levels = 1
    # kırık, eğri burun: kemerli köprü (kırık izi), sağa kaymış alt yarı, geniş kanatlar
    secs = [(0.135, 0.0042, 0.001), (0.127, 0.0048, 0.0042), (0.119, 0.0058, 0.0088), (0.113, 0.0062, 0.0098),
            (0.106, 0.0066, 0.0102), (0.099, 0.0088, 0.0138), (0.093, 0.0108, 0.0166), (0.088, 0.0098, 0.0118), (0.0855, 0.0076, 0.0042)]
    m = 14
    nvs = []
    for (y, w, pz) in secs:
        dev = 0.003 * smooth01((0.118 - y) / 0.03)
        z0 = surf(dev, y) - 0.004
        for k in range(m + 1):
            t = -math.pi / 2 + math.pi * k / m
            nvs.append(G(dev + math.sin(t) * w, y + (0.0012 * math.cos(t) if y < 0.1 else 0.0), z0 + 0.004 + pz * math.cos(t) ** 0.7))
    nf = []
    for a_ in range(len(secs) - 1):
        for k in range(m):
            p0 = a_ * (m + 1) + k
            nf.append((p0, p0 + 1, p0 + m + 2, p0 + m + 1))
    no = _obj(c, nvs, nf, TEN)
    for p_ in no.data.polygons:
        p_.use_smooth = True
    for sx in (-1, 1):
        blob(c, TEN, (0.003 + sx * 0.0105, 0.0905, surf(sx * 0.0105, 0.0905) + 0.004), (0.0068, 0.0055, 0.0062), (0, 0, 0), 2)   # burun kanadı
        blob(c, BURUN_D, (0.003 + sx * 0.0052, 0.0868, surf(0.0, 0.087) + 0.0105), (0.0026, 0.0011, 0.0024), (0, 0, 0), 1)
    # ince, aşağı kıvrık dudaklar
    zl = surf(0.0, 0.063)
    for sx in (-1, 1):
        blob(c, DUDAK, (sx * 0.008, 0.0648, zl + 0.0012), (0.0105, 0.0024, 0.0045), (0.0, 0.0, sx * 0.12), 2)
        blob(c, DUDAK, (sx * 0.0185, 0.0618, zl - 0.0026), (0.0062, 0.0016, 0.0035), (0.0, 0.0, sx * 0.55), 2)   # aşağı inen köşe
    blob(c, DUDAK, (0.0, 0.0588, zl + 0.0006), (0.0145, 0.0034, 0.0052), (0.1, 0.0, 0.0), 2)
    box(c, AGIZ, (0.0, 0.0618, zl - 0.0008), (0.03, 0.0012, 0.005))
    for sx in (-1, 1):   # ağız kenarı gerginlik çizgisi
        ribbon(c, M("kirisik", (0.5, 0.33, 0.27), 0.7), [(sx * 0.024, 0.062, surf(sx * 0.024, 0.062) + 0.0004), (sx * 0.027, 0.055, surf(sx * 0.027, 0.055) + 0.0004)], 0.0012, 0.0008, 0.0006, (0, 0, 1))
    # derin, kısık gözler: kehribar iris, ağır sarkık üst kapak, içe doğru çatık
    for sx in (-1, 1):
        ex = sx * EX
        ez = surf(ex, EY) - 0.0078
        blob(c, GOZ_B, (ex, EY, ez), (0.0142, 0.0082, 0.0092), (0, sx * 0.14, 0), 2)
        cyl(c, IRIS, (ex - sx * 0.0006, EY - 0.0006, ez + 0.0083), 0.0066, 0.0014, 24, axis='Z')
        cyl(c, PUPIL, (ex - sx * 0.0006, EY - 0.0006, ez + 0.0092), 0.0028, 0.0006, 16, axis='Z')
        blob(c, PARLAMA, (ex - sx * 0.0006 + 0.0022, EY + 0.0006, ez + 0.0097), (0.0011, 0.0011, 0.0004), (0, 0, 0), 1)
        # üst kapak gözün yarısını örter, iç köşe daha aşağıda (sinirli bakış)
        blob(c, TEN, (ex, EY + 0.0046, ez + 0.0026), (0.0172, 0.0062, 0.0104), (0.45, sx * 0.14, sx * 0.2), 2)
        blob(c, TEN, (ex, EY + 0.0092, ez + 0.0044), (0.0182, 0.0048, 0.0098), (0.2, sx * 0.1, sx * 0.16), 2)     # kapak katı
        blob(c, TEN, (ex, EY - 0.0072, ez + 0.0012), (0.0158, 0.0032, 0.0094), (-0.25, sx * 0.14, sx * -0.04), 2)  # alt kapak
        blob(c, M("goz_alti", (0.55, 0.4, 0.36), 0.8, alpha=0.5), (ex, EY - 0.0115, surf(ex, EY - 0.0115) + 0.0006), (0.014, 0.0035, 0.002), (0, sx * 0.3, 0), 1)
    # kalın, alçak, V çatık kaşlar — sol (+x) kaşı yara izi ikiye böler
    for sx in (-1, 1):
        pts = []
        for k in range(8):
            t = k / 7.0
            x = sx * (0.011 + t * 0.041)
            y = EY + 0.0118 + 0.011 * t - 0.004 * t * t
            pts.append((x, y, surf(x, y) + 0.0013))
        if sx > 0:
            ribbon(c, KAS, pts[:4], 0.0062, 0.0055, 0.0022, (0, 0, 1))
            ribbon(c, KAS, pts[5:], 0.0052, 0.0028, 0.0018, (0, 0, 1))
        else:
            ribbon(c, KAS, pts, 0.0064, 0.0028, 0.0022, (0, 0, 1))
    # yara izi: alnın solundan kaşı keserek elmacığa iner (kabarık, pembe)
    sp = []
    for k in range(10):
        t = k / 9.0
        x = 0.036 + 0.016 * t + 0.004 * math.sin(t * 3.0)
        y = 0.172 - 0.074 * t
        if abs(y - EY) < 0.007:
            continue   # gözün üstünden atla
        sp.append((x, y, surf(x, y) + 0.0009))
    ribbon(c, YARA, sp[:5], 0.0032, 0.0028, 0.0014, (0, 0, 1))
    ribbon(c, YARA, sp[5:], 0.003, 0.0018, 0.0012, (0, 0, 1))
    for k in range(0, len(sp) - 1, 2):   # dikiş izleri
        p = sp[k]
        ribbon(c, YARA, [(p[0] - 0.0035, p[1] - 0.001, p[2] - 0.0002), (p[0] + 0.0035, p[1] + 0.001, p[2] - 0.0002)], 0.0011, 0.0011, 0.0007, (0, 0, 1))
    # kirli sakal gölgesi (çene hattı, yanak altı, üst dudak) — sakal rengi Godot'ta saçtan
    def gmask(x, y):
        ax = abs(x)
        ytop = 0.079 if ax < 0.03 else 0.068 + (ax - 0.03) * 0.75   # sakal çizgisi: ağız köşesinden favoriye çapraz
        if y > min(ytop, 0.112):
            return False
        if ax < 0.024 and y > 0.077:
            return False                           # burun
        if ax < 0.027 and 0.053 < y < 0.068:
            return False                           # dudaklar
        return True
    shell(c, GOLGE, gmask, 0.0004, -0.095, 0.095, 0.004, 0.108, 120, 104, 0.0005)
    # boyun (gövdenin boyun silindirini örter) + belirgin âdemelması
    lathe(c, TEN, [(0.041, -0.06), (0.04, 0.0), (0.04, 0.03), (0.043, 0.05), (0.032, 0.072), (0.0, 0.078)], 26, None, 1.0, 0.92, (0, 0, -0.012))
    # kulaklar
    for sx in (-1, 1):
        blob(c, TEN, (sx * 0.089, 0.118, -0.006), (0.009, 0.024, 0.015), (0, sx * 0.35, 0), 2)
        blob(c, M("kulak_ici", (0.6, 0.42, 0.36), 0.7), (sx * 0.0955, 0.118, -0.002), (0.003, 0.014, 0.008), (0, sx * 0.35, 0), 1)
    export(c, "cakal3_bas")

# ------------------------------------------------------------------------------------------- saç: undercut, geriye taranmış
def sac():
    c = coll_new("sac")
    cen = Vector((0.0, 0.122, -0.004))
    def surf_r(a, e):
        d = Vector((math.sin(a) * math.cos(e), math.sin(e), math.cos(a) * math.cos(e)))
        o = cen + d * 0.3
        hit = HEAD_BVH.ray_cast(G(o.x, o.y, o.z), G(-d.x, -d.y, -d.z))
        if hit[0] is None:
            return cen + d * 0.1, d
        h = hit[0]
        return Vector((h.x, h.z, -h.y)), d
    def front_deg(a):
        d = math.degrees(a) % 360
        return min(d, 360 - d)          # 0 = ön, 180 = arka
    def hairline(a):                    # kazınmış bölgenin alt sınırı (derece)
        f = front_deg(a)
        if f < 35:
            return 53.0
        if f < 75:
            return 53.0 - 31.0 * smooth01((f - 35) / 40.0)     # şakak köşesi
        return 22.0 - 52.0 * smooth01((f - 75) / 105.0)        # kulak üstü → ense
    def top_line(a):                    # üst kitlenin alt sınırı (yanlarda şakak hizası, arkada tepe altı)
        f = front_deg(a)
        return 53.0 if f < 35 else 53.0 - 23.0 * smooth01((f - 35) / 40.0) + 6.0 * smooth01((f - 120) / 60.0)
    def band(mat, e_lo, e_hi, thick, na=144, ne=26):
        vs = []
        for i in range(na):
            a = 2 * math.pi * i / na
            lo, hi = math.radians(e_lo(a)), math.radians(e_hi(a))
            for j in range(ne + 1):
                e = lo + (hi - lo) * j / ne
                p, d = surf_r(a, e)
                t = thick(a, e, j / ne)
                vs.append(G(*(p + d * 0.0006))); vs.append(G(*(p + d * (0.0006 + t))))
        faces = []
        R = (ne + 1) * 2
        for i in range(na):
            i2 = (i + 1) % na
            for j in range(ne):
                a0 = i * R + j * 2; b0 = i2 * R + j * 2
                faces.append((a0 + 1, b0 + 1, b0 + 3, a0 + 3))     # dış
                faces.append((a0, a0 + 2, b0 + 2, b0))             # iç
            faces.append((i * R, i2 * R, i2 * R + 1, i * R + 1))          # alt kenar
            top_a = i * R + ne * 2; top_b = i2 * R + ne * 2
            faces.append((top_a, top_a + 1, top_b + 1, top_b))                                          # üst kenar
        me = bpy.data.meshes.new("s"); me.from_pydata(vs, [], faces); me.update()
        o = bpy.data.objects.new("s", me); c.objects.link(o); o.data.materials.append(mat)
        bm = bmesh.new(); bm.from_mesh(me)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
        for p in me.polygons:
            p.use_smooth = True
        return o
    # kazınmış yanlar/ense (kısa, koyu gölge) — üst kitlenin altına biraz girer
    band(SAC_K, hairline, lambda a: top_line(a) + 4.0, lambda a, e, t: 0.0013)
    # üst kitle: önde kabarık, arkaya incelir; ön-arka tarak izleri; alt kenarda hafif incelme
    def thick_top(a, e, t):
        f = front_deg(a)
        base = 0.006 + 0.01 * smooth01((75 - f) / 75.0) * (0.35 + 0.65 * smooth01(t * 3.0))
        comb = 0.0014 * math.sin(math.sin(a) * math.cos(e) * 260.0)
        return (base + comb) * (0.35 + 0.65 * smooth01(t * 6.0))
    band(SAC3, top_line, lambda a: 89.6, thick_top, 160, 30)
    # önden geriye kıvrılan kalın perçemler (taranmış dalga)
    for k in range(11):
        x = -0.05 + k * 0.01
        a0 = math.asin(max(-0.9, min(0.9, x / 0.085)))
        pts = []
        for s_ in range(9):
            t = s_ / 8.0
            e = math.radians(54 + 35 * t)
            p, d = surf_r(a0, e)
            lift = 0.013 + 0.006 * math.sin(t * math.pi) - 0.003 * t - 0.004 * abs(x) / 0.05
            pts.append(tuple(p + d * lift))
        for s_ in range(1, 7):
            t = s_ / 6.0
            e = math.radians(89 - 40 * t)
            p, d = surf_r(math.pi - a0, e)
            pts.append(tuple(p + d * (0.009 - 0.006 * t)))
        ribbon(c, SAC3, pts, 0.013, 0.007, 0.0045, (0, 1, 0))
    export(c, "cakal3_sac")

# ------------------------------------------------------------------------------------------- keçi sakal + bıyık
def sakal():
    c = coll_new("sakal")
    def mask(x, y):
        ax = abs(x)
        if 0.069 < y < 0.0775 and ax < 0.025:            # bıyık (dudak üstü)
            return y > 0.069 + 0.004 * (ax / 0.025) ** 2
        if 0.052 < y <= 0.069 and 0.021 < ax < 0.0275:   # bıyık uçları aşağı (keçiye bağlanmaz)
            return y > 0.058
        if y <= 0.054:                                   # keçi: alt dudak altından çeneye, köşeli ve sivri
            w = 0.019 - 0.004 * smooth01((0.03 - y) / 0.03)
            return ax < w
        return False
    th = lambda x, y: 0.0032 + 0.0018 * smooth01((0.04 - y) / 0.03) + (0.0006 if y > 0.068 else 0.0)
    shell(c, SAC3, mask, th, -0.03, 0.03, 0.006, 0.079, 40, 60, 0.0006, 0.0004)
    # çene altında sivri uç (aşağı ve hafif öne)
    z = surf(0.0, 0.012)
    blob(c, SAC3, (0.0, 0.006, z - 0.006), (0.012, 0.014, 0.01), (0.5, 0, 0), 2)
    blob(c, SAC3, (0.0, -0.004, z - 0.009), (0.007, 0.01, 0.007), (0.6, 0, 0), 2)
    export(c, "cakal3_sakal")

# ------------------------------------------------------------------------------------------- deri ceket
PRO = [(-0.17, 0.188), (-0.1, 0.181), (-0.02, 0.174), (0.06, 0.169), (0.14, 0.168), (0.22, 0.178), (0.33, 0.195),
       (0.43, 0.2), (0.49, 0.198), (0.525, 0.166), (0.548, 0.116), (0.56, 0.086)]
ZS = 0.72
def r_at(y):
    for i in range(len(PRO) - 1):
        (y0, r0), (y1, r1) = PRO[i], PRO[i + 1]
        if y0 <= y <= y1:
            return r0 + (r1 - r0) * (y - y0) / (y1 - y0)
    return PRO[-1][1] if y > PRO[-1][0] else PRO[0][1]
def zsurf(y, x):
    r = r_at(y)
    return ZS * math.sqrt(max(r * r - x * x, 0.0))

def ceket():
    c = coll_new("ceket")
    prof = [(r, y) for (y, r) in PRO]
    def rip(i, th):
        return 1.0 + 0.004 * math.sin(th * 7 + i * 1.7) + (0.012 if i == 0 else 0.0)
    lathe(c, DERI, prof, 44, rip, 1.0, ZS, (0, 0, 0))
    # bel kemeri + toka
    lathe(c, DERI_K, [(0.19, -0.17), (0.193, -0.155), (0.19, -0.132)], 44, None, 1.0, ZS * 1.02)
    box(c, METAL, (0.0, -0.151, zsurf(-0.151, 0.0) + 0.012), (0.034, 0.026, 0.006), bevel=0.002)
    box(c, DERI_K, (0.0, -0.151, zsurf(-0.151, 0.0) + 0.009), (0.022, 0.014, 0.006))
    # sırt boyunduruğu + omuz dikişleri
    lathe(c, DERI_K, [(0.2, 0.41), (0.202, 0.416), (0.2, 0.422)], 44, None, 1.0, ZS * 1.01)
    for sx in (-1, 1):
        blob(c, DERI, (sx * 0.166, 0.472, 0.0), (0.084, 0.08, 0.083), (0, 0, sx * 0.25), 2)
        box(c, DERI_K, (sx * 0.148, 0.528, 0.0), (0.11, 0.011, 0.038), roll=sx * 0.42, bevel=0.004)   # apolet
        blob(c, METAL, (sx * 0.102, 0.548, 0.0), (0.0075, 0.0045, 0.0075), (0, 0, 0), 1)
    # açık V yaka: bordo gömlek paneli
    def vpanel(mat, half_w, y_top, y_bot, off):
        vs = []; faces = []
        n = 10
        for k in range(n + 1):
            t = k / n
            y = y_top + (y_bot - y_top) * t
            w = half_w * (1.0 - t) + 0.004
            for sxx in (-1, 1):
                x = sxx * w
                vs.append(G(x, y, zsurf(y, x) + off))
        for k in range(n):
            a = k * 2
            faces.append((a, a + 1, a + 3, a + 2))
        o = _obj(c, vs, faces, mat)
        sol = o.modifiers.new("so", 'SOLIDIFY'); sol.thickness = 0.003
        return o
    vpanel(GOMLEK, 0.075, 0.548, 0.36, 0.004)
    # geniş deri klapa: boyundan göğse iki kanat (dışa katlanmış)
    for sx in (-1, 1):
        vs = []
        pts = [(0.03, 0.556), (0.105, 0.52), (0.135, 0.44), (0.07, 0.36), (0.012, 0.34)]
        for (x, y) in pts:
            vs.append(G(sx * x, y, zsurf(y, x) + 0.008))
        for (x, y) in pts:
            vs.append(G(sx * x, y, zsurf(y, x) + 0.002))
        nP = len(pts)
        faces = [tuple(range(nP)), tuple(range(2 * nP - 1, nP - 1, -1))]
        for k in range(nP):
            a = k; b = (k + 1) % nP
            faces.append((a, b, b + nP, a + nP))
        _obj(c, vs, faces, DERI_K)
        # klapa kenarında ince dikiş/metal çıtçıt
        blob(c, METAL, (sx * 0.112, 0.468, zsurf(0.468, 0.112) + 0.011), (0.004, 0.004, 0.003), (0, 0, 0), 1)
    # arkada dik yaka bandı
    pts = []
    for k in range(13):
        a = math.radians(-115 + k * (230 / 12))
        pts.append((math.sin(a) * 0.093, 0.566, -math.cos(a) * 0.075 - 0.01))
    tube(c, DERI_K, pts, 0.016, 2)
    # çapraz fermuar: sağ etekten sol klapa altına
    zp = []
    for k in range(14):
        t = k / 13.0
        x = -0.07 + 0.155 * t
        y = -0.13 + 0.47 * t
        zp.append((x, y, zsurf(y, x) + 0.004))
    tube(c, DERI_K, zp, 0.006, 1)
    tube(c, METAL, [(p[0], p[1], p[2] + 0.004) for p in zp], 0.0022, 1)
    box(c, METAL, (zp[-1][0] + 0.004, zp[-1][1] - 0.02, zp[-1][2] + 0.008), (0.009, 0.026, 0.004), roll=0.3, bevel=0.0015)
    # fermuarlı cepler (eğik) + göğüs cebi
    for (x, y, ang, ln) in ((0.1, 0.0, 0.5, 0.11), (-0.105, 0.0, -0.5, 0.11), (-0.095, 0.3, 0.0, 0.08)):
        p0 = (x - math.cos(ang) * ln * 0.5 * (1 if ang >= 0 else 1), y - math.sin(abs(ang)) * ln * 0.5)
        p1 = (x + math.cos(ang) * ln * 0.5, y + math.sin(abs(ang)) * ln * 0.5)
        if ang < 0:
            p0, p1 = (x + math.cos(ang) * ln * 0.5, y - math.sin(-ang) * ln * 0.5), (x - math.cos(ang) * ln * 0.5, y + math.sin(-ang) * ln * 0.5)
        tube(c, METAL, [(p0[0], p0[1], zsurf(p0[1], p0[0]) + 0.003), (p1[0], p1[1], zsurf(p1[1], p1[0]) + 0.003)], 0.0024, 1)
        box(c, METAL, (p1[0], p1[1] - 0.012, zsurf(p1[1], p1[0]) + 0.005), (0.007, 0.018, 0.003), bevel=0.001)
    # altın zincir (V yakada) + plaka
    ch = []
    for k in range(17):
        t = k / 16.0
        a = math.radians(-70 + 140 * t)
        x = math.sin(a) * 0.07
        y = 0.548 - 0.105 * math.cos(a * 0.9) ** 2 * 0.95 - 0.02
        ch.append((x, y, zsurf(y, x) + 0.009 + 0.006 * math.cos(a)))
    for k in range(len(ch) - 1):   # halkalar
        p, q = Vector(ch[k]), Vector(ch[k + 1])
        mid = (p + q) * 0.5
        blob(c, ALTIN, tuple(mid), (0.0058, 0.0032, 0.0032), (0, 0, math.atan2(q.y - p.y, q.x - p.x)), 1)
    tube(c, ALTIN, ch, 0.0019, 1)
    lo = ch[8]
    box(c, ALTIN, (lo[0], lo[1] - 0.016, lo[2] + 0.002), (0.016, 0.022, 0.003), bevel=0.0015)
    export(c, "cakal3_ceket")

def kol_ust():
    c = coll_new("kolu")
    lathe(c, DERI, [(0.07, 0.035), (0.072, -0.02), (0.07, -0.1), (0.065, -0.2), (0.061, -0.28), (0.059, -0.31)], 24,
          lambda i, th: 1.0 + 0.01 * math.sin(th * 3 + i), 1.0, 1.0)
    lathe(c, DERI_K, [(0.0715, -0.02), (0.073, -0.026), (0.0715, -0.032)], 24)    # omuz dikişi
    for yy, tl in ((-0.24, 0.3), (-0.27, -0.25)):
        lathe(c, DERI, [(0.062, yy - 0.006), (0.0655, yy), (0.062, yy + 0.006)], 24, lambda i, th, tl=tl: 1.0 + 0.035 * math.sin(th + tl * 4))
    export(c, "cakal3_kol_ust")

def kol_alt():
    c = coll_new("kola")
    lathe(c, DERI, [(0.062, 0.035), (0.06, -0.04), (0.056, -0.13), (0.052, -0.2), (0.05, -0.245)], 24,
          lambda i, th: 1.0 + 0.012 * math.sin(th * 2 + i * 0.7), 1.0, 0.95)
    lathe(c, DERI_K, [(0.0505, -0.244), (0.053, -0.25), (0.0525, -0.272), (0.05, -0.28)], 24, None, 1.0, 0.95)  # manşet
    tube(c, METAL, [(0.051, -0.2, 0.0), (0.0535, -0.276, 0.0)], 0.0022, 1)                                        # manşet fermuarı
    for yy in (-0.05, -0.15):
        lathe(c, DERI, [(0.056, yy - 0.006), (0.0595, yy), (0.056, yy + 0.006)], 24, lambda i, th, yy=yy: 1.0 + 0.035 * math.sin(th * 2 + yy * 20))
    export(c, "cakal3_kol_alt")

def uyluk(side):
    c = coll_new("uy")
    lathe(c, KOT, [(0.1, 0.035), (0.102, -0.07), (0.095, -0.18), (0.085, -0.3), (0.077, -0.4), (0.074, -0.47)], 24,
          lambda i, th: 1.0 + 0.006 * math.sin(th * 3 + i), 1.0, 0.95)
    box(c, KOT_K, (side * 0.094, -0.2, 0.0), (0.005, 0.5, 0.005))                       # yan dikiş
    for yy in (-0.40, -0.425):                                                         # diz kırışığı
        lathe(c, KOT, [(0.076, yy - 0.005), (0.0795, yy), (0.076, yy + 0.005)], 24, lambda i, th, yy=yy: 1.0 + 0.04 * max(0.0, math.cos(th - math.pi / 2)))
    export(c, "cakal3_uyluk_" + ("r" if side > 0 else "l"))

def baldir():
    c = coll_new("bal")
    lathe(c, KOT, [(0.074, 0.03), (0.071, -0.08), (0.065, -0.18), (0.06, -0.26), (0.064, -0.3), (0.069, -0.325), (0.066, -0.345)], 24,
          lambda i, th: 1.0 + (0.04 * math.sin(th * 4 + i) if i >= 4 else 0.01 * math.sin(th * 2)), 1.0, 0.97)
    export(c, "cakal3_baldir")

for fn in (bas, sac, sakal, ceket, kol_ust, kol_alt, lambda: uyluk(1), lambda: uyluk(-1), baldir):
    fn()
result = {"stats": STATS, "out": OUT}
