# HIRT v0.97.0 — ÇAKALLAR: 5 farklı kötü adam yüzü (+ her birine uygun saç ve sakal). Blender 5.x.
# Yardımcılar ve malzemeler cakal3_kur.py'den alınır (onun "kafa şekli" bölümüne kadar).
#   cakal4_bas_N   özel yüz (Godot: look.ozel_bas)     cakal4_sac_N   saç     cakal4_sakal_N   sakal/bıyık (yoksa dosya yok)
#   1 YARALI : kare sert çene, kırık burun, kaştan yanağa yara izi, kalın V kaş        | keçi sakal (Van Dyke) | undercut
#   2 SIRIK  : uzun sıska yüz, çok çökük yanak, kemerli uzun burun, sarkık göz kapağı  | ince kalem bıyık      | geriye taranmış
#   3 KABA   : geniş iri yüz, dolgun yanak/gıdı, yassı burun, tek kaş, küçük gözler    | kısa gür sakal        | asker tıraşı
#   4 TİLKİ  : sivri çene, keskin elmacık, ince uzun burun, sırıtan ağız, yanakta yara | kirli sakal (gölge)   | kısa saç
#   5 BOKSÖR : çift çene, ezik geniş burun, yarık dudak, karnabahar kulak, kalın kaş   | pala (nal) bıyık      | kel + kazınmış yanlar
import os, math, random
import bpy, bmesh
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

_HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else os.path.expanduser("~/Downloads/HIRT_cakal3")
_C3 = os.path.join(_HERE, "cakal3_kur.py")
_c3 = open(_C3, encoding="utf-8").read()
_c3 = _c3[:_c3.index("# ------------------------------------------------------------------------------------------- kafa şekli")]
exec(compile(_c3, _C3, "exec"), globals())
OUT = os.path.join(os.path.expanduser("~"), "Downloads", "HIRT_cakal3", "out4")
os.makedirs(OUT, exist_ok=True)
KIRISIK = M("kirisik", (0.5, 0.33, 0.27), 0.7)
GOZ_ALTI = M("goz_alti", (0.55, 0.4, 0.36), 0.8, alpha=0.5)
KULAK_ICI = M("kulak_ici", (0.6, 0.42, 0.36), 0.7)

def gss(x, y, z, cx, cy, cz, sg, amp):
    d2 = (x - cx) ** 2 + (y - cy) ** 2 + (z - cz) ** 2
    return amp * math.exp(-d2 / (2 * sg * sg))

# ------------------------------------------------------------------------------------------- yüz tipleri
NOSES = {
    "kirik":  ([(0.135, 0.0042, 0.001), (0.127, 0.0048, 0.0042), (0.119, 0.0058, 0.0088), (0.113, 0.0062, 0.0098), (0.106, 0.0066, 0.0102),
                (0.099, 0.0088, 0.0138), (0.093, 0.0108, 0.0166), (0.088, 0.0098, 0.0118), (0.0855, 0.0076, 0.0042)], 0.003, 1.0),
    "kanca":  ([(0.138, 0.0042, 0.001), (0.13, 0.005, 0.005), (0.122, 0.0058, 0.011), (0.114, 0.0064, 0.0148), (0.106, 0.0068, 0.0162),
                (0.099, 0.0078, 0.016), (0.092, 0.0092, 0.0145), (0.0865, 0.0085, 0.0098), (0.0828, 0.0066, 0.0035)], 0.0, 0.9),
    "yassi":  ([(0.132, 0.005, 0.001), (0.124, 0.006, 0.003), (0.116, 0.0072, 0.0055), (0.108, 0.0086, 0.0075), (0.1, 0.0116, 0.0105),
                (0.094, 0.0138, 0.0125), (0.089, 0.0128, 0.0095), (0.0865, 0.0098, 0.0035)], 0.001, 1.35),
    "ince":   ([(0.136, 0.0036, 0.001), (0.128, 0.004, 0.0045), (0.12, 0.0045, 0.0085), (0.112, 0.0048, 0.0114), (0.104, 0.0052, 0.0136),
                (0.097, 0.0064, 0.0158), (0.092, 0.0068, 0.0164), (0.0885, 0.006, 0.0112), (0.086, 0.0048, 0.0035)], 0.0, 0.8),
    "boksor": ([(0.133, 0.006, 0.0005), (0.125, 0.0072, 0.002), (0.117, 0.0086, 0.0045), (0.109, 0.0096, 0.0068), (0.101, 0.0122, 0.0095),
                (0.095, 0.0142, 0.0115), (0.09, 0.013, 0.0088), (0.0868, 0.01, 0.0032)], 0.0045, 1.4),
}

V = {
 1: dict(ad="yarali", hr=(0.092, 0.113, 0.1), hcy=0.122, jaw=0.27, chin_fwd=0.07, brow=1.0, socket=1.0, cb=1.0, hollow=1.0, ja=1.0, nl=1.0,
         chin=1.0, chin_sg=0.016, cleft=1.0, extra=[], nose="kirik", lips="ince_asagi", eye=(0.034, 0.134, 1.0, 1.0, 0.2), kas="kalin_v",
         scars=[[(0.036, 0.172), (0.044, 0.15), (0.05, 0.115), (0.056, 0.098)]], kas_gap=1, beard="vandyke", hair="undercut", ear_lump=0),
 2: dict(ad="sirik", hr=(0.086, 0.121, 0.097), hcy=0.127, jaw=0.06, chin_fwd=0.05, brow=0.8, socket=1.5, cb=1.4, hollow=1.9, ja=0.5, nl=1.6,
         chin=0.8, chin_sg=0.014, cleft=0.0, extra=[], nose="kanca", lips="ince_duz", eye=(0.032, 0.139, 1.0, 1.3, -0.12), kas="ince_kemer",
         scars=[], kas_gap=0, beard="kalem", hair="slick", ear_lump=0),
 3: dict(ad="kaba", hr=(0.1, 0.107, 0.103), hcy=0.12, jaw=0.36, chin_fwd=0.09, brow=1.4, socket=0.8, cb=0.4, hollow=-0.9, ja=1.5, nl=0.6,
         chin=1.2, chin_sg=0.018, cleft=0.0, extra=[(0.062, 0.042, 0.052, 0.016, 0.006, True), (0.0, 0.004, 0.06, 0.018, 0.005, False)],
         nose="yassi", lips="dolgun", eye=(0.036, 0.132, 0.85, 1.05, 0.25), kas="tek", scars=[], kas_gap=0, beard="kutu", hair="buzz", ear_lump=0),
 4: dict(ad="tilki", hr=(0.088, 0.114, 0.1), hcy=0.123, jaw=-0.14, chin_fwd=0.1, brow=0.9, socket=1.1, cb=1.7, hollow=1.3, ja=0.2, nl=1.0,
         chin=1.5, chin_sg=0.011, cleft=0.0, extra=[], nose="ince", lips="smirk", eye=(0.033, 0.135, 0.95, 1.4, 0.38), kas="ince_v",
         scars=[[(-0.068, 0.104), (-0.055, 0.098), (-0.04, 0.09), (-0.03, 0.086)]], kas_gap=0, beard="", hair="crop", ear_lump=0),
 5: dict(ad="boksor", hr=(0.097, 0.11, 0.102), hcy=0.121, jaw=0.3, chin_fwd=0.06, brow=1.7, socket=0.9, cb=0.8, hollow=-0.35, ja=1.1, nl=0.8,
         chin=1.0, chin_sg=0.016, cleft=0.0, extra=[(0.0, 0.0, 0.058, 0.02, 0.008, False), (0.0, -0.012, 0.045, 0.02, 0.006, False),
                                                     (0.036, 0.146, 0.09, 0.009, 0.0025, False)],
         nose="boksor", lips="yarali", eye=(0.035, 0.133, 1.0, 1.15, 0.1), kas="kalin", scars=[[(0.009, 0.074), (0.008, 0.066), (0.0075, 0.058)]],
         kas_gap=0, beard="nal", hair="kel", ear_lump=1),
}
P = V[1]
HC = Vector((0.0, 0.122, 0.0)); HR = (0.092, 0.113, 0.1); EX, EY = 0.034, 0.134

def set_variant(n):
    global P, HC, HR, EX, EY
    P = V[n]
    HC = Vector((0.0, P["hcy"], 0.0)); HR = P["hr"]; EX, EY = P["eye"][0], P["eye"][1]
    random.seed(1900 + n)

def head_point(th, ph):
    x = math.sin(th) * math.sin(ph) * HR[0]
    y = math.cos(th) * HR[1]
    z = math.sin(th) * math.cos(ph) * HR[2]
    yy = HC.y + y
    x *= 1.0 + P["jaw"] * smooth01((0.064 - yy) / 0.05)
    if z > 0:
        z *= 1.0 + P["chin_fwd"] * smooth01((0.05 - yy) / 0.035)
    if yy < 0.035:
        z -= (0.035 - yy) * 0.3
    n = Vector((x / HR[0], y / HR[1], z / HR[2])).normalized()
    dd = 0.0
    for sx in (-1, 1):
        dd += P["brow"] * gss(x, yy, z, sx * 0.034, EY + 0.019, 0.088, 0.015, 0.0065)
        dd -= P["socket"] * gss(x, yy, z, sx * EX, EY, 0.088, 0.012, 0.0068)
        dd += P["cb"] * gss(x, yy, z, sx * 0.058, 0.112, 0.07, 0.012, 0.0068)
        dd -= P["hollow"] * gss(x, yy, z, sx * 0.058, 0.078, 0.066, 0.016, 0.0085)
        dd += P["ja"] * gss(x, yy, z, sx * 0.07, 0.036, 0.03, 0.014, 0.0085)
        dd -= gss(x, yy, z, sx * 0.077, 0.152, 0.035, 0.016, 0.0035)
        for k in range(5):
            t = k / 4.0
            dd -= P["nl"] * gss(x, yy, z, sx * (0.019 + 0.012 * t), 0.096 - 0.034 * t, 0.088 - 0.008 * t, 0.0038, 0.0014)
    dd += gss(x, yy, z, 0.0, EY + 0.017, 0.096, 0.01, 0.0028)
    dd += P["chin"] * gss(x, yy, z, 0.0, 0.02, 0.083, P["chin_sg"], 0.0065)
    dd -= P["cleft"] * gss(x, yy, z, 0.0, 0.021, 0.094, 0.004, 0.0015)
    for (cx, cy, cz, sg, amp, mir) in P["extra"]:
        dd += gss(x, yy, z, cx, cy, cz, sg, amp)
        if mir:
            dd += gss(x, yy, z, -cx, cy, cz, sg, amp)
    return Vector((x, yy, z)) + n * dd

HEAD_BVH = None
def surf(x, y, zmax=0.3):
    hit = HEAD_BVH.ray_cast(G(x, y, zmax), Vector((0, 1, 0)))
    if hit[0] is None:
        return None
    return -hit[0].y

def shell(c, mat, mask, thick, x0, x1, y0, y1, nx=48, ny=48, lift=0.0006, noise=0.0):
    xs = [x0 + (x1 - x0) * i / nx for i in range(nx + 1)]
    ys = [y0 + (y1 - y0) * j / ny for j in range(ny + 1)]
    top = {}; bot = {}; vs = []
    for j, y in enumerate(ys):
        for i, x in enumerate(xs):
            z = surf(x, y)
            if z is None:
                continue
            th = thick(x, y) if callable(thick) else thick
            th += random.uniform(-noise, noise)
            bot[(i, j)] = len(vs); vs.append(G(x, y, z + lift))
            top[(i, j)] = len(vs); vs.append(G(x, y, z + lift + max(th, 0.0002)))
    faces = []; cells = set()
    for j in range(ny):
        for i in range(nx):
            q = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            if all(k in top for k in q) and mask(xs[i] + (x1 - x0) / nx * 0.5, ys[j] + (y1 - y0) / ny * 0.5):
                cells.add((i, j))
                faces.append(tuple(top[k] for k in q))
                faces.append(tuple(bot[k] for k in reversed(q)))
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

def poly_line(pts, n=10):
    """kontrol noktalarından (x, y) düzgün dizi"""
    out = []
    for k in range(n + 1):
        t = k / n * (len(pts) - 1)
        i = min(int(t), len(pts) - 2); u = t - i
        out.append((pts[i][0] + (pts[i + 1][0] - pts[i][0]) * u, pts[i][1] + (pts[i + 1][1] - pts[i][1]) * u))
    return out

def bas(n):
    set_variant(n)
    global HEAD_BVH
    c = coll_new("bas%d" % n)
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
    bm = bmesh.new(); bm.from_mesh(o.data); HEAD_BVH = BVHTree.FromBMesh(bm); bm.free()
    md = o.modifiers.new("ss", 'SUBSURF'); md.levels = 1
    # --- burun
    secs, devmax, ala = NOSES[P["nose"]]
    m = 14; nvs = []
    for (y, w, pz) in secs:
        dev = devmax * smooth01((0.118 - y) / 0.03)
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
    ny_ = secs[-1][0] + 0.004
    for sx in (-1, 1):
        ax = sx * 0.0105 * ala
        blob(c, TEN, (devmax + ax, ny_ + 0.001, surf(ax, ny_) + 0.004), (0.0068 * ala, 0.0055, 0.0062), (0, 0, 0), 2)
        blob(c, BURUN_D, (devmax + sx * 0.0052 * ala, ny_ - 0.0027, surf(0.0, ny_) + 0.0105), (0.0026 * ala, 0.0011, 0.0024), (0, 0, 0), 1)
    # --- dudaklar
    zl = surf(0.0, 0.063)
    L = P["lips"]
    if L in ("ince_asagi", "ince_duz", "smirk"):
        for sx in (-1, 1):
            blob(c, DUDAK, (sx * 0.008, 0.0648, zl + 0.0012), (0.0105, 0.0024, 0.0045), (0.0, 0.0, sx * 0.12), 2)
            if L == "ince_asagi":
                kr = sx * 0.55; ky = 0.0618
            elif L == "ince_duz":
                kr = sx * 0.2; ky = 0.0628
            else:   # smirk: sağ (−x) köşe yukarı, sol aşağı
                kr = (-0.45 if sx < 0 else 0.4); ky = 0.0652 if sx < 0 else 0.0618
            blob(c, DUDAK, (sx * 0.0185, ky, zl - 0.0026), (0.0062, 0.0016, 0.0035), (0.0, 0.0, kr), 2)
        blob(c, DUDAK, (0.0, 0.0588, zl + 0.0006), (0.0145, 0.0034 if L != "ince_duz" else 0.0026, 0.0052), (0.1, 0.0, 0.0), 2)
        box(c, AGIZ, (0.0, 0.0618, zl - 0.0008), (0.03, 0.0012, 0.005), roll=(0.06 if L == "smirk" else 0.0))
    else:   # dolgun / yarali
        for sx in (-1, 1):
            blob(c, DUDAK, (sx * 0.0085, 0.0652, zl + 0.0016), (0.0115, 0.0034, 0.0055), (0.0, 0.0, sx * 0.1), 2)
            blob(c, DUDAK, (sx * 0.019, 0.0622, zl - 0.0022), (0.006, 0.002, 0.0038), (0.0, 0.0, sx * 0.4), 2)
        blob(c, DUDAK, (0.0, 0.0578, zl + 0.001), (0.0158, 0.0048, 0.0062), (0.12, 0.0, 0.0), 2)
        box(c, AGIZ, (0.0, 0.0618, zl - 0.0006), (0.032, 0.0013, 0.005))
        if L == "yarali":   # üst dudakta çentik
            box(c, AGIZ, (0.0085, 0.066, zl + 0.0035), (0.0018, 0.004, 0.003))
    for sx in (-1, 1):
        ribbon(c, KIRISIK, [(sx * 0.024, 0.062, surf(sx * 0.024, 0.062) + 0.0004), (sx * 0.027, 0.055, surf(sx * 0.027, 0.055) + 0.0004)], 0.0012, 0.0008, 0.0006, (0, 0, 1))
    # --- gözler
    _, _, es, hood, slant = P["eye"]
    for sx in (-1, 1):
        ex = sx * EX
        ez = surf(ex, EY) - 0.0078
        blob(c, GOZ_B, (ex, EY, ez), (0.0142 * es, 0.0082 * es, 0.0092), (0, sx * 0.14, 0), 2)
        cyl(c, IRIS, (ex - sx * 0.0006, EY - 0.0006, ez + 0.0083), 0.0066 * es, 0.0014, 24, axis='Z')
        cyl(c, PUPIL, (ex - sx * 0.0006, EY - 0.0006, ez + 0.0092), 0.0028 * es, 0.0006, 16, axis='Z')
        blob(c, PARLAMA, (ex - sx * 0.0006 + 0.0022 * es, EY + 0.0006, ez + 0.0097), (0.0011, 0.0011, 0.0004), (0, 0, 0), 1)
        lid_y = EY + 0.0046 - 0.0022 * (hood - 1.0)
        blob(c, TEN, (ex, lid_y, ez + 0.0026), (0.0172 * es, 0.0062 * hood, 0.0104), (0.45, sx * 0.14, sx * slant), 2)
        blob(c, TEN, (ex, lid_y + 0.0046, ez + 0.0044), (0.0182 * es, 0.0048, 0.0098), (0.2, sx * 0.1, sx * slant * 0.8), 2)
        blob(c, TEN, (ex, EY - 0.0072 * es, ez + 0.0012), (0.0158 * es, 0.0032, 0.0094), (-0.25, sx * 0.14, sx * -0.04), 2)
        blob(c, GOZ_ALTI, (ex, EY - 0.0115, surf(ex, EY - 0.0115) + 0.0006), (0.014, 0.0035, 0.002), (0, sx * 0.3, 0), 1)
    # --- kaşlar
    K = P["kas"]
    for sx in (-1, 1):
        pts = []
        for k in range(8):
            t = k / 7.0
            x = sx * (0.011 + t * 0.041)
            if K == "kalin_v":
                y = EY + 0.0118 + 0.011 * t - 0.004 * t * t; w0, w1 = 0.0064, 0.0028
            elif K == "ince_kemer":
                y = EY + 0.016 + 0.009 * math.sin(t * math.pi * 0.8); w0, w1 = 0.0034, 0.0014
            elif K == "tek":
                x = sx * (0.0 + t * 0.052); y = EY + 0.0125 + 0.006 * t - 0.002 * abs(1 - t); w0, w1 = 0.0072, 0.004
            elif K == "ince_v":
                y = EY + 0.0105 + 0.016 * t - 0.003 * t * t; w0, w1 = 0.0036, 0.0016
            else:   # kalin (düz, alçak, gür)
                y = EY + 0.0125 + 0.004 * t; w0, w1 = 0.0072, 0.0046
            pts.append((x, y, surf(x, y) + 0.0013))
        if P["kas_gap"] and sx > 0:
            ribbon(c, KAS, pts[:4], w0, (w0 + w1) * 0.5, 0.0022, (0, 0, 1))
            ribbon(c, KAS, pts[5:], (w0 + w1) * 0.45, w1, 0.0018, (0, 0, 1))
        else:
            ribbon(c, KAS, pts, w0, w1, 0.0022, (0, 0, 1))
    # --- yara izleri
    for sc in P["scars"]:
        sp = []
        for (x, y) in poly_line(sc, 10):
            if abs(y - EY) < 0.007 and abs(abs(x) - EX) < 0.016:
                continue
            z = surf(x, y)
            if z is not None:
                sp.append((x, y, z + 0.0009))
        if len(sp) >= 2:
            ribbon(c, YARA, sp, 0.0032, 0.0018, 0.0013, (0, 0, 1))
            for k in range(0, len(sp) - 1, 2):
                p = sp[k]
                ribbon(c, YARA, [(p[0] - 0.003, p[1] - 0.001, p[2] - 0.0002), (p[0] + 0.003, p[1] + 0.001, p[2] - 0.0002)], 0.001, 0.001, 0.0007, (0, 0, 1))
    # --- kirli sakal gölgesi
    def gmask(x, y):
        ax = abs(x)
        ytop = 0.079 if ax < 0.03 else 0.068 + (ax - 0.03) * 0.75
        if y > min(ytop, 0.112):
            return False
        if ax < 0.024 and y > 0.077:
            return False
        if ax < 0.027 and 0.053 < y < 0.068:
            return False
        return True
    shell(c, GOLGE, gmask, 0.0004, -0.1, 0.1, 0.0, 0.108, 120, 104, 0.0005)
    # --- boyun + kulaklar
    lathe(c, TEN, [(0.041, -0.06), (0.04, 0.0), (0.04, 0.03), (0.043, 0.05), (0.032, 0.072), (0.0, 0.078)], 26, None, 1.0, 0.92, (0, 0, -0.012))
    for sx in (-1, 1):
        exw = HR[0] * (1.0 + 0.0) - 0.003
        blob(c, TEN, (sx * exw, 0.118, -0.006), (0.009, 0.024, 0.015), (0, sx * 0.35, 0), 2)
        blob(c, KULAK_ICI, (sx * (exw + 0.0065), 0.118, -0.002), (0.003, 0.014, 0.008), (0, sx * 0.35, 0), 1)
        if P["ear_lump"] and sx > 0:   # karnabahar kulak
            for k in range(6):
                blob(c, TEN, (exw + 0.006 + random.uniform(-0.002, 0.002), 0.104 + k * 0.0055, -0.004 + random.uniform(-0.004, 0.004)),
                     (0.006, 0.006, 0.006), (0, 0, 0), 1)
    export(c, "cakal4_bas_%d" % n)

# ------------------------------------------------------------------------------------------- saç
def sac(n):
    set_variant(n)
    st = P["hair"]
    c = coll_new("sac%d" % n)
    cen = Vector((0.0, HC.y, -0.004))
    def surf_r(a, e):
        d = Vector((math.sin(a) * math.cos(e), math.sin(e), math.cos(a) * math.cos(e)))
        o = cen + d * 0.3
        hit = HEAD_BVH.ray_cast(G(o.x, o.y, o.z), G(-d.x, -d.y, -d.z))
        if hit[0] is None:
            return cen + d * 0.1, d
        h = hit[0]
        return Vector((h.x, h.z, -h.y)), d
    def fd(a):
        d = math.degrees(a) % 360
        return min(d, 360 - d)
    HF = 45.0 if st in ("buzz", "crop") else 53.0     # alın saç çizgisi (kısa saçlarda daha aşağıda)
    def hairline(a):
        f = fd(a)
        if f < 35:
            return HF
        if f < 75:
            return HF - (HF - 22.0) * smooth01((f - 35) / 40.0)
        return 22.0 - 52.0 * smooth01((f - 75) / 105.0)
    def band(mat, e_lo, e_hi, thick, na=144, ne=26, fmin=-1.0):
        cols = [2 * math.pi * i / na for i in range(na) if fd(2 * math.pi * i / na) >= fmin]
        closed = len(cols) == na
        vs = []
        for a in cols:
            lo, hi = math.radians(e_lo(a)), math.radians(e_hi(a))
            for j in range(ne + 1):
                e = lo + (hi - lo) * j / ne
                p, d = surf_r(a, e)
                t = thick(a, e, j / ne)
                vs.append(G(*(p + d * 0.0006))); vs.append(G(*(p + d * (0.0006 + t))))
        faces = []
        R = (ne + 1) * 2
        nc = len(cols)
        # sütunları açıya göre sırala (kısmi bantta arka yarım: f >= fmin → sürekli dizi olsun)
        order = list(range(nc))      # kısmi bant (arka yarım) 0°'den geçmez → açı sırası zaten sürekli
        rng = range(nc) if closed else range(nc - 1)
        for ii in rng:
            i = order[ii]; i2 = order[(ii + 1) % nc]
            for j in range(ne):
                a0 = i * R + j * 2; b0 = i2 * R + j * 2
                faces.append((a0 + 1, b0 + 1, b0 + 3, a0 + 3))
                faces.append((a0, a0 + 2, b0 + 2, b0))
            faces.append((i * R, i2 * R, i2 * R + 1, i * R + 1))
            ta = i * R + ne * 2; tb = i2 * R + ne * 2
            faces.append((ta, ta + 1, tb + 1, tb))
        me = bpy.data.meshes.new("s"); me.from_pydata(vs, [], faces); me.update()
        o = bpy.data.objects.new("s", me); c.objects.link(o); o.data.materials.append(mat)
        bm = bmesh.new(); bm.from_mesh(me)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
        for p in me.polygons:
            p.use_smooth = True
        return o
    TOP = lambda a: 89.6
    if st == "undercut":
        def top_line(a):
            f = fd(a)
            return 53.0 if f < 35 else 53.0 - 23.0 * smooth01((f - 35) / 40.0) + 6.0 * smooth01((f - 120) / 60.0)
        band(SAC_K, hairline, lambda a: top_line(a) + 4.0, lambda a, e, t: 0.0013)
        def th(a, e, t):
            f = fd(a)
            base = 0.006 + 0.01 * smooth01((75 - f) / 75.0) * (0.35 + 0.65 * smooth01(t * 3.0))
            return (base + 0.0014 * math.sin(math.sin(a) * math.cos(e) * 260.0)) * (0.35 + 0.65 * smooth01(t * 6.0))
        band(SAC3, top_line, TOP, th, 160, 30)
    elif st == "slick":
        def th(a, e, t):
            f = fd(a)
            base = 0.0055 + 0.0065 * smooth01((80 - f) / 80.0) * smooth01(t * 2.5)
            return (base + 0.0012 * math.sin(math.sin(a) * math.cos(e) * 300.0)) * (0.3 + 0.7 * smooth01(t * 5.0))
        band(SAC3, lambda a: hairline(a) + 1.0, TOP, th, 160, 34)
    elif st == "buzz":
        band(SAC_K, lambda a: hairline(a) - 1.0, TOP, lambda a, e, t: 0.0017 * (0.4 + 0.6 * smooth01(t * 8.0)), 144, 30)
    elif st == "crop":
        def th(a, e, t):
            return (0.0042 + 0.0009 * math.sin(a * 37 + e * 53) + 0.0007 * math.sin(a * 71 - e * 29)) * (0.3 + 0.7 * smooth01(t * 6.0))
        band(SAC3, hairline, TOP, th, 160, 30)
        # kısa, öne yatık perçem kenarı (alında)
        for k in range(9):
            a = math.radians(-24 + k * 6)
            p, d = surf_r(a, math.radians(54))
            q, _ = surf_r(a, math.radians(60))
            ribbon(c, SAC3, [tuple(q + d * 0.004), tuple(p + d * 0.0035 + Vector((0, -0.004, 0.003)))], 0.009, 0.004, 0.003, (0, 1, 0))
    elif st == "kel":
        # tepe açık; yanlar ve ense kısa kazınmış (at nalı)
        band(SAC_K, hairline, lambda a: 26.0 + 6.0 * smooth01((fd(a) - 100) / 60.0), lambda a, e, t: 0.0013, 144, 18, 70.0)
    if st == "slick":
        for k in range(11):
            x = -0.05 + k * 0.01
            a0 = math.asin(max(-0.9, min(0.9, x / 0.085)))
            pts = []
            for s_ in range(9):
                t = s_ / 8.0
                p, d = surf_r(a0, math.radians(54 + 35 * t))
                pts.append(tuple(p + d * (0.011 + 0.004 * math.sin(t * math.pi) - 0.002 * t)))
            for s_ in range(1, 8):
                t = s_ / 7.0
                p, d = surf_r(math.pi - a0, math.radians(89 - 55 * t))
                pts.append(tuple(p + d * (0.009 - 0.005 * t)))
            ribbon(c, SAC3, pts, 0.012, 0.007, 0.004, (0, 1, 0))
    if st == "undercut":
        for k in range(11):
            x = -0.05 + k * 0.01
            a0 = math.asin(max(-0.9, min(0.9, x / 0.085)))
            pts = []
            for s_ in range(9):
                t = s_ / 8.0
                p, d = surf_r(a0, math.radians(54 + 35 * t))
                pts.append(tuple(p + d * (0.013 + 0.006 * math.sin(t * math.pi) - 0.003 * t - 0.004 * abs(x) / 0.05)))
            for s_ in range(1, 7):
                t = s_ / 6.0
                p, d = surf_r(math.pi - a0, math.radians(89 - 40 * t))
                pts.append(tuple(p + d * (0.009 - 0.006 * t)))
            ribbon(c, SAC3, pts, 0.013, 0.007, 0.0045, (0, 1, 0))
    export(c, "cakal4_sac_%d" % n)

# ------------------------------------------------------------------------------------------- sakal / bıyık
def sakal(n):
    set_variant(n)
    b = P["beard"]
    if not b:
        return
    c = coll_new("sakal%d" % n)
    if b == "vandyke":
        def mask(x, y):
            ax = abs(x)
            if 0.069 < y < 0.0775 and ax < 0.025:
                return y > 0.069 + 0.004 * (ax / 0.025) ** 2
            if 0.052 < y <= 0.069 and 0.021 < ax < 0.0275:
                return y > 0.058
            if y <= 0.054:
                return ax < 0.019 - 0.004 * smooth01((0.03 - y) / 0.03)
            return False
        th = lambda x, y: 0.0032 + 0.0018 * smooth01((0.04 - y) / 0.03) + (0.0006 if y > 0.068 else 0.0)
        shell(c, SAC3, mask, th, -0.03, 0.03, 0.006, 0.079, 40, 60, 0.0006, 0.0004)
        z = surf(0.0, 0.012) or surf(0.0, 0.022) or 0.075
        blob(c, SAC3, (0.0, 0.006, z - 0.006), (0.012, 0.014, 0.01), (0.5, 0, 0), 2)
        blob(c, SAC3, (0.0, -0.004, z - 0.009), (0.007, 0.01, 0.007), (0.6, 0, 0), 2)
    elif b == "kalem":
        def mask(x, y):
            ax = abs(x)
            return 0.0708 < y < 0.0738 + 0.0006 * (1 - ax / 0.022) and 0.0022 < ax < 0.0225
        shell(c, SAC3, mask, 0.0019, -0.025, 0.025, 0.068, 0.077, 50, 24, 0.0006)
    elif b == "kutu":
        def mask(x, y):
            ax = abs(x)
            ytop = 0.081 if ax < 0.03 else 0.074 + (ax - 0.03) * 0.8
            if y > min(ytop, 0.116):
                return False
            if ax < 0.024 and y > 0.0775:
                return False
            if ax < 0.0255 and 0.054 < y < 0.0675:
                return False
            return True
        th = lambda x, y: 0.0045 + 0.0035 * smooth01((0.05 - y) / 0.04) + 0.0008 * math.sin(x * 900) * math.sin(y * 700)
        shell(c, SAC3, mask, th, -0.105, 0.105, -0.004, 0.118, 168, 192, 0.0006, 0.0003)
    elif b == "nal":
        def mask(x, y):
            ax = abs(x)
            if 0.068 < y < 0.0778 and ax < 0.027:
                return True
            if 0.021 < ax < 0.0315 and 0.028 < y <= 0.068:
                return True
            return False
        th = lambda x, y: 0.0042 + 0.001 * smooth01((0.05 - y) / 0.02)
        shell(c, SAC3, mask, th, -0.035, 0.035, 0.024, 0.08, 56, 70, 0.0006, 0.0003)
    export(c, "cakal4_sakal_%d" % n)

for n_ in (1, 2, 3, 4, 5):
    bas(n_); sac(n_); sakal(n_)
result = {"stats": STATS, "out": OUT}
