# HIRT — oyuncunun evi, Blender'da üretilir (v0.72.0)
# Koordinatlar Godot ekseninde yazılır (x sağ, y yukarı, z) ve Blender'a (x, -z, y) olarak çevrilir.
# Çıktı: HIRT_ev.blend, ev.glb (Godot'a), ev_yerlesim.json (çarpışma kutuları, noktalar, ışıklar, etiketler).
import bpy, bmesh, math, json, os, random
import numpy as np
from mathutils import Vector

OUT = OUT_DIR  # dışarıdan verilir
os.makedirs(OUT, exist_ok=True)
random.seed(7)
H = 2.9          # tavan yüksekliği
T = 0.15         # duvar kalınlığı
X0, X1, Z0, Z1 = -21.0, 9.0, -8.0, 8.0
CS, CN = -1.0, 1.2   # koridor güney/kuzey duvarları

# ------------------------------------------------------------------ sahne
scn = bpy.data.scenes.get("HIRT_Ev") or bpy.data.scenes.new("HIRT_Ev")
for ob in list(scn.collection.all_objects):
    bpy.data.objects.remove(ob, do_unlink=True)
for me_ in list(bpy.data.meshes):
    if me_.name.startswith("ev_") and me_.users == 0:
        bpy.data.meshes.remove(me_)
try:
    bpy.context.window.scene = scn
except Exception:
    pass

# ------------------------------------------------------------------ dokular (numpy ile üretilir, glb'ye gömülür)
def mkimg(name, arr):
    h, w, _ = arr.shape
    im = bpy.data.images.get(name)
    if im: bpy.data.images.remove(im)
    im = bpy.data.images.new(name, w, h, alpha=False)
    rgba = np.ones((h, w, 4), np.float32); rgba[..., :3] = np.clip(arr, 0, 1)
    im.pixels.foreach_set(rgba.ravel())
    im.pack()
    return im

def noise2(h, w, scale, seed):
    rng = np.random.default_rng(seed)
    g = rng.random((h // scale + 2, w // scale + 2))
    ys = np.linspace(0, h / scale, h, endpoint=False); xs = np.linspace(0, w / scale, w, endpoint=False)
    y0 = ys.astype(int); x0 = xs.astype(int); fy = (ys - y0)[:, None]; fx = (xs - x0)[None, :]
    fy = fy * fy * (3 - 2 * fy); fx = fx * fx * (3 - 2 * fx)
    a = g[y0][:, x0]; b = g[y0][:, x0 + 1]; c = g[y0 + 1][:, x0]; d = g[y0 + 1][:, x0 + 1]
    return a * (1 - fx) * (1 - fy) + b * fx * (1 - fy) + c * (1 - fx) * fy + d * fx * fy

def fbm(h, w, base, seed, oct=4):
    s = np.zeros((h, w)); amp = 1.0; tot = 0
    for i in range(oct):
        s += noise2(h, w, max(1, base >> i), seed + i) * amp; tot += amp; amp *= 0.5
    return s / tot

N = 1024
def tex_parquet(c0, c1):
    # 2.4 m kare: 0.2 m genişliğinde, 1.2 m boyunda tahtalar, kaydırmalı dizilim
    img = np.zeros((N, N, 3)); rows = 12; ph = N // rows
    grain = fbm(N, N, 64, 3)[:, :] ; fine = noise2(N, N, 3, 11)
    rng = np.random.default_rng(5)
    for r in range(rows):
        off = rng.integers(0, N // 2)
        y0, y1 = r * ph, (r + 1) * ph
        for k in range(-1, 3):
            x0 = (k * N // 2 + off) % N
            t = rng.random(); col = np.array(c0) * (1 - t) + np.array(c1) * t
            xs = (np.arange(N // 2) + x0) % N
            band = np.sin((np.arange(y0, y1)[:, None] * 0.9 + grain[y0:y1][:, xs] * 40)) * 0.04
            img[y0:y1][:, xs] = col + band[..., None] + (fine[y0:y1][:, xs, None] - 0.5) * 0.05
            img[y0:y1, x0 % N] *= 0.55
        img[y0, :] *= 0.5
    return img

def tex_tiles(c, grout, n_tiles=4):
    img = np.ones((N, N, 3)) * np.array(c)
    v = fbm(N, N, 128, 21)[..., None]
    img *= 0.95 + v * 0.1
    step = N // n_tiles
    for i in range(n_tiles):
        img[i * step:i * step + 4, :] = grout; img[:, i * step:i * step + 4] = grout
    return img

def tex_marble():
    x = np.linspace(0, 6, N)[None, :]; y = np.linspace(0, 6, N)[:, None]
    t = fbm(N, N, 128, 31, 5) * 6
    v = np.abs(np.sin(x * 1.3 + y * 0.7 + t)) ** 0.25
    img = np.ones((N, N, 3)) * 0.93
    img -= (1 - v)[..., None] * np.array([0.32, 0.32, 0.3])
    return img

def tex_fabric(c):
    n = noise2(N, N, 2, 41)[..., None]; w = (np.sin(np.arange(N) * 1.6)[None, :, None] * np.sin(np.arange(N) * 1.6)[:, None, None]) * 0.03
    return np.array(c) * (0.92 + n * 0.12) + w

def tex_wood(c):
    g = fbm(N, N, 96, 51)
    rings = np.sin(np.arange(N)[None, :] * 0.08 + g * 18) * 0.06
    return np.array(c) * (0.9 + rings[..., None] + (noise2(N, N, 2, 52)[..., None] - 0.5) * 0.06)

def tex_rug(kind):
    img = np.zeros((N, N, 3)); yy, xx = np.mgrid[0:N, 0:N] / N
    if kind == 0:   # salon: açık gri, ince koyu çerçeve, geometrik çizgiler
        img[:] = [0.78, 0.76, 0.72]
        m = (np.abs(((xx * 6 + yy * 6) % 1) - 0.5) < 0.02) | (np.abs(((xx * 6 - yy * 6) % 1) - 0.5) < 0.02)
        img[m] = [0.62, 0.6, 0.57]
        b = (xx < 0.04) | (xx > 0.96) | (yy < 0.05) | (yy > 0.95); img[b] = [0.28, 0.28, 0.3]
    elif kind == 1:   # yatak odası: lacivert-krem modern kilim
        img[:] = [0.2, 0.25, 0.38]
        m = (np.abs(((yy * 8) % 1) - 0.5) < 0.12); img[m] = [0.86, 0.8, 0.68]
        b = (xx < 0.05) | (xx > 0.95); img[b] = [0.75, 0.42, 0.26]
    else:            # çalışma: bordo klasik
        img[:] = [0.5, 0.12, 0.1]
        c = np.hypot(xx - 0.5, yy - 0.5); img[(c > 0.22) & (c < 0.26)] = [0.85, 0.7, 0.4]
        b = (xx < 0.07) | (xx > 0.93) | (yy < 0.07) | (yy > 0.93); img[b] = [0.18, 0.12, 0.2]
    img *= 0.94 + noise2(N, N, 2, 61 + kind)[..., None] * 0.1
    return img

MATS = {}
def mat(name, color=(0.8, 0.8, 0.8), rough=0.6, metal=0.0, img=None, tile=1.0, emit=None, alpha=1.0):
    m = bpy.data.materials.get(name)
    if m: bpy.data.materials.remove(m)
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = (*color, 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if img is not None:
        tn = nt.nodes.new("ShaderNodeTexImage"); tn.image = img
        nt.links.new(tn.outputs["Color"], b.inputs["Base Color"])
    if emit is not None:
        b.inputs["Emission Color"].default_value = (*emit[0], 1.0)
        b.inputs["Emission Strength"].default_value = emit[1]
    if alpha < 1.0:
        b.inputs["Alpha"].default_value = alpha
        try: m.surface_render_method = 'BLENDED'
        except Exception: m.blend_method = 'BLEND'
    MATS[name] = {"tile": tile, "bm": None}
    return m

imgs = {
    "parke": mkimg("parke", tex_parquet((0.62, 0.44, 0.28), (0.5, 0.34, 0.2))),
    "parke_koyu": mkimg("parke_koyu", tex_parquet((0.38, 0.25, 0.16), (0.3, 0.19, 0.12))),
    "fayans": mkimg("fayans", tex_tiles((0.9, 0.89, 0.86), 0.62)),
    "fayans_banyo": mkimg("fayans_banyo", tex_tiles((0.82, 0.86, 0.88), 0.55, 6)),
    "mermer": mkimg("mermer", tex_marble()),
    "kumas_gri": mkimg("kumas_gri", tex_fabric((0.34, 0.35, 0.37))),
    "kumas_krem": mkimg("kumas_krem", tex_fabric((0.86, 0.82, 0.74))),
    "kumas_lacivert": mkimg("kumas_lacivert", tex_fabric((0.2, 0.26, 0.4))),
    "ceviz": mkimg("ceviz", tex_wood((0.36, 0.22, 0.13))),
    "mese": mkimg("mese", tex_wood((0.68, 0.5, 0.32))),
    "hali0": mkimg("hali0", tex_rug(0)), "hali1": mkimg("hali1", tex_rug(1)), "hali2": mkimg("hali2", tex_rug(2)),
}
mat("parke", img=imgs["parke"], tile=2.4, rough=0.45)
mat("parke_koyu", img=imgs["parke_koyu"], tile=2.4, rough=0.45)
mat("fayans", img=imgs["fayans"], tile=2.4, rough=0.25)
mat("fayans_banyo", img=imgs["fayans_banyo"], tile=1.8, rough=0.2)
mat("mermer", img=imgs["mermer"], tile=1.5, rough=0.15)
mat("kumas_gri", img=imgs["kumas_gri"], tile=0.5, rough=0.95)
mat("kumas_krem", img=imgs["kumas_krem"], tile=0.5, rough=0.95)
mat("kumas_lacivert", img=imgs["kumas_lacivert"], tile=0.5, rough=0.95)
mat("ceviz", img=imgs["ceviz"], tile=1.2, rough=0.5)
mat("mese", img=imgs["mese"], tile=1.2, rough=0.5)
for k in range(3): mat("hali%d" % k, img=imgs["hali%d" % k], tile=-1, rough=0.98)
mat("boya_krem", (0.93, 0.9, 0.84), 0.9)
mat("boya_adacayi", (0.76, 0.82, 0.76), 0.9)
mat("boya_mavi", (0.74, 0.82, 0.92), 0.9)
mat("boya_lacivert", (0.18, 0.23, 0.34), 0.9)
mat("boya_gri", (0.8, 0.8, 0.8), 0.9)
mat("tavan", (0.97, 0.97, 0.96), 0.95)
mat("beyaz", (0.95, 0.95, 0.93), 0.35)
mat("siyah_metal", (0.06, 0.06, 0.07), 0.35, 0.7)
mat("krom", (0.85, 0.86, 0.88), 0.12, 1.0)
mat("antrasit", (0.18, 0.19, 0.21), 0.5)
mat("deri_konyak", (0.52, 0.28, 0.14), 0.5)
mat("deri_koyu", (0.25, 0.14, 0.09), 0.5)
mat("hardal", (0.82, 0.6, 0.2), 0.95)
mat("kiremit", (0.68, 0.3, 0.18), 0.95)
mat("yesil_bitki", (0.16, 0.36, 0.15), 0.8)
mat("saksi", (0.85, 0.82, 0.76), 0.6)
mat("cam", (0.75, 0.85, 0.9), 0.05, 0.0, alpha=0.3)
mat("pencere", (0.7, 0.82, 0.95), 0.2, emit=((0.75, 0.85, 1.0), 2.0))
mat("ekran", (0.1, 0.1, 0.12), 0.2, emit=((0.2, 0.35, 0.6), 1.2))
mat("lamba", (1.0, 0.92, 0.75), 0.5, emit=((1.0, 0.85, 0.6), 4.0))
mat("tul", (0.95, 0.94, 0.9), 0.9, alpha=0.55)
mat("perde", (0.55, 0.5, 0.44), 0.95)
mat("kirmizi", (0.7, 0.08, 0.06), 0.55)
mat("cuha", (0.06, 0.36, 0.2), 0.95)
mat("ayna", (0.78, 0.82, 0.85), 0.08, 0.6)
mat("kitap", (0.5, 0.3, 0.25), 0.8)
mat("lastik", (0.11, 0.11, 0.12), 0.95)
mat("seramik", (0.97, 0.97, 0.97), 0.1)
mat("cini_mavi", (0.15, 0.35, 0.6), 0.3)
mat("turuncu", (0.9, 0.45, 0.1), 0.6)

BM = {}
def bm_of(m):
    if m not in BM:
        b = bmesh.new(); b.loops.layers.uv.verify(); BM[m] = b
    return BM[m]

COL = []      # çarpışma kutuları: [cx, cy, cz, sx, sy, sz, yaw]
FOOT = []     # kapı önü denetimi için eşya izdüşümleri: [ad, cx, cz, sx, sz, yaw]
def g2b(p): return Vector((p[0], -p[2], p[1]))
def rot_y(p, yaw):
    c, s = math.cos(yaw), math.sin(yaw)
    return (p[0] * c + p[2] * s, p[1], -p[0] * s + p[2] * c)

def _finish(b, m, start, fit=None):
    b.faces.ensure_lookup_table()
    uvl = b.loops.layers.uv.verify(); tile = MATS[m]["tile"]
    for f in b.faces[start:]:
        n = f.normal; ng = (n.x, n.z, -n.y)
        a = max(range(3), key=lambda i: abs(ng[i]))
        for l in f.loops:
            p = l.vert.co; g = (p.x, p.z, -p.y)
            if fit is not None:     # tek parça doku (halı, tablo): eşyanın kendi boyutuna oturur
                u = (rot_y((g[0] - fit[0][0], 0, g[2] - fit[0][2]), -fit[2])[0] / fit[1][0]) + 0.5
                v = (rot_y((g[0] - fit[0][0], 0, g[2] - fit[0][2]), -fit[2])[2] / fit[1][2]) + 0.5
            elif a == 1: u, v = g[0] / tile, g[2] / tile
            elif a == 0: u, v = g[2] / tile, g[1] / tile
            else: u, v = g[0] / tile, g[1] / tile
            l[uvl].uv = (u, v)

def box(m, size, c, yaw=0.0, bevel=0.0, col=False, foot=None, fit=False):
    b = bm_of(m); b.faces.ensure_lookup_table(); start = len(b.faces)
    r = bmesh.ops.create_cube(b, size=1.0)
    for v in r["verts"]:
        lg = (v.co.x * size[0], v.co.z * size[1], -v.co.y * size[2])
        p = rot_y(lg, yaw); v.co = g2b((p[0] + c[0], p[1] + c[1], p[2] + c[2]))
    if bevel > 0:
        es = list({e for v in r["verts"] for e in v.link_edges})
        bmesh.ops.bevel(b, geom=es + r["verts"], offset=bevel, segments=2, affect='EDGES', profile=0.5, clamp_overlap=True)
    _finish(b, m, start, (c, size, yaw) if fit else None)
    if col: COL.append([c[0], c[1], c[2], size[0], size[1], size[2], yaw])
    if foot: FOOT.append([foot, c[0], c[2], size[0], size[2], yaw])

def cyl(m, r, h, c, r2=None, seg=24, axis='y', col=False, foot=None):
    b = bm_of(m); b.faces.ensure_lookup_table(); start = len(b.faces)
    res = bmesh.ops.create_cone(b, cap_ends=True, cap_tris=False, segments=seg, radius1=r, radius2=(r if r2 is None else r2), depth=h)
    for v in res["verts"]:
        lg = (v.co.x, v.co.z, -v.co.y)
        if axis == 'x': lg = (lg[1], -lg[0], lg[2])
        elif axis == 'z': lg = (lg[0], -lg[2], lg[1])
        v.co = g2b((lg[0] + c[0], lg[1] + c[1], lg[2] + c[2]))
    _finish(b, m, start)
    if col: COL.append([c[0], c[1], c[2], r * 2, h, r * 2, 0.0])
    if foot: FOOT.append([foot, c[0], c[2], r * 2, r * 2, 0.0])

def sph(m, r, c, sub=2, sy=1.0):
    b = bm_of(m); b.faces.ensure_lookup_table(); start = len(b.faces)
    res = bmesh.ops.create_icosphere(b, subdivisions=sub, radius=r)
    for v in res["verts"]:
        lg = (v.co.x, v.co.z * sy, -v.co.y)
        v.co = g2b((lg[0] + c[0], lg[1] + c[1], lg[2] + c[2]))
    _finish(b, m, start)

def L(c, yaw, x, y, z):     # eşyanın yerel ekseninde nokta → dünya
    p = rot_y((x, y, z), yaw); return (c[0] + p[0], c[1] + p[1], c[2] + p[2])

# ------------------------------------------------------------------ kat planı
DOORS = []   # [ad, eksen ('x' duvar boyunca x / 'z'), duvar koordinatı, s0, s1]
def wall_x(z, x0, x1, m_a, m_b=None, gaps=(), wins=()):
    """z sabit, x boyunca duvar. m_a: -z yüzü boyası, m_b: +z yüzü. gaps: [(x0,x1,ad)] kapı, wins: [(xc, w, alt, üst)]"""
    cuts = [x0]
    for g in sorted(gaps): cuts += [g[0], g[1]]
    cuts.append(x1)
    for i in range(0, len(cuts), 2):
        a, bb = cuts[i], cuts[i + 1]
        if bb - a < 0.02: continue
        segs = [(a, bb, 0.0, H)]
        for (xc, w, lo, hi) in wins:
            if a < xc - w / 2 and xc + w / 2 < bb:
                segs = [(a, xc - w / 2, 0, H), (xc + w / 2, bb, 0, H), (xc - w / 2, xc + w / 2, 0, lo), (xc - w / 2, xc + w / 2, hi, H)]
                window_x(z, xc, w, lo, hi)
        for (s0, s1, y0, y1) in segs:
            if s1 - s0 < 0.01 or y1 - y0 < 0.01: continue
            box(m_a, (s1 - s0, y1 - y0, T * 0.5), ((s0 + s1) / 2, (y0 + y1) / 2, z - T * 0.25))
            box(m_b or m_a, (s1 - s0, y1 - y0, T * 0.5), ((s0 + s1) / 2, (y0 + y1) / 2, z + T * 0.25))
        COL.append([(a + bb) / 2, H / 2, z, bb - a, H, T, 0.0])
    for g in gaps:
        lh = H - 2.25
        box("boya_krem", (g[1] - g[0], lh, T), ((g[0] + g[1]) / 2, 2.25 + lh / 2, z))
        COL.append([(g[0] + g[1]) / 2, 2.25 + lh / 2, z, g[1] - g[0], lh, T, 0.0])
        casing('x', z, g[0], g[1])
        DOORS.append([g[2], 'x', z, g[0], g[1]])

def wall_z(x, z0, z1, m_a, m_b=None, gaps=(), wins=()):
    """x sabit, z boyunca. m_a: -x yüzü, m_b: +x yüzü"""
    cuts = [z0]
    for g in sorted(gaps): cuts += [g[0], g[1]]
    cuts.append(z1)
    for i in range(0, len(cuts), 2):
        a, bb = cuts[i], cuts[i + 1]
        if bb - a < 0.02: continue
        segs = [(a, bb, 0.0, H)]
        for (zc, w, lo, hi) in wins:
            if a < zc - w / 2 and zc + w / 2 < bb:
                segs = [(a, zc - w / 2, 0, H), (zc + w / 2, bb, 0, H), (zc - w / 2, zc + w / 2, 0, lo), (zc - w / 2, zc + w / 2, hi, H)]
                window_z(x, zc, w, lo, hi)
        for (s0, s1, y0, y1) in segs:
            if s1 - s0 < 0.01 or y1 - y0 < 0.01: continue
            box(m_a, (T * 0.5, y1 - y0, s1 - s0), (x - T * 0.25, (y0 + y1) / 2, (s0 + s1) / 2))
            box(m_b or m_a, (T * 0.5, y1 - y0, s1 - s0), (x + T * 0.25, (y0 + y1) / 2, (s0 + s1) / 2))
        COL.append([x, H / 2, (a + bb) / 2, T, H, bb - a, 0.0])
    for g in gaps:
        lh = H - 2.25
        box("boya_krem", (T, lh, g[1] - g[0]), (x, 2.25 + lh / 2, (g[0] + g[1]) / 2))
        COL.append([x, 2.25 + lh / 2, (g[0] + g[1]) / 2, T, lh, g[1] - g[0], 0.0])
        casing('z', x, g[0], g[1])
        DOORS.append([g[2], 'z', x, g[0], g[1]])

def casing(ax, w, s0, s1):
    d = T + 0.05; hh = 2.25
    for s in (s0 + 0.035, s1 - 0.035):
        if ax == 'x': box("beyaz", (0.07, hh, d), (s, hh / 2, w), bevel=0.01)
        else: box("beyaz", (d, hh, 0.07), (w, hh / 2, s), bevel=0.01)
    if ax == 'x': box("beyaz", (s1 - s0, 0.08, d), ((s0 + s1) / 2, hh + 0.04, w), bevel=0.01)
    else: box("beyaz", (d, 0.08, s1 - s0), (w, hh + 0.04, (s0 + s1) / 2), bevel=0.01)

def window_x(z, xc, w, lo, hi):
    box("beyaz", (w + 0.1, 0.06, T + 0.08), (xc, lo, z), bevel=0.01)          # denizlik
    box("pencere", (w - 0.04, hi - lo - 0.04, 0.02), (xc, (lo + hi) / 2, z))
    for s in (-1, 1):
        box("beyaz", (0.05, hi - lo, T), (xc + s * w / 2, (lo + hi) / 2, z))
    box("beyaz", (w, 0.05, T), (xc, hi, z)); box("beyaz", (0.04, hi - lo, 0.05), (xc, (lo + hi) / 2, z))
    side = 1 if z < 0 else -1   # iç tarafa perde
    zi = z + side * (T / 2 + 0.06)
    for s in (-1, 1):
        box("perde", (0.32, 2.35, 0.05), (xc + s * (w / 2 + 0.2), 1.25, zi), bevel=0.01)
    box("siyah_metal", (w + 1.0, 0.025, 0.025), (xc, 2.5, zi))
    box("tul", (w + 0.2, 2.3, 0.01), (xc, 1.3, zi - side * 0.02))

def window_z(x, zc, w, lo, hi):
    box("beyaz", (T + 0.08, 0.06, w + 0.1), (x, lo, zc), bevel=0.01)
    box("pencere", (0.02, hi - lo - 0.04, w - 0.04), (x, (lo + hi) / 2, zc))
    for s in (-1, 1):
        box("beyaz", (T, hi - lo, 0.05), (x, (lo + hi) / 2, zc + s * w / 2))
    box("beyaz", (T, 0.05, w), (x, hi, zc)); box("beyaz", (0.05, hi - lo, 0.04), (x, (lo + hi) / 2, zc))
    side = 1 if x < 0 else -1
    xi = x + side * (T / 2 + 0.06)
    for s in (-1, 1):
        box("perde", (0.05, 2.35, 0.32), (xi, 1.25, zc + s * (w / 2 + 0.2)), bevel=0.01)
    box("siyah_metal", (0.025, 0.025, w + 1.0), (xi, 2.5, zc))
    box("tul", (0.01, 2.3, w + 0.2), (xi - side * 0.02, 1.3, zc))

W_LIV = (1.0, 2.35)
# dış duvarlar (iç yüz boyaları odaya göre)
wall_x(Z0, X0, -14, "boya_gri", "boya_lacivert", wins=[(-17.5, 1.6, 0.9, 2.3)])
wall_x(Z0, -14, -7, "boya_gri", "boya_krem", wins=[(-10.5, 1.6, 0.9, 2.3)])
wall_x(Z0, -7, 3, "boya_gri", "boya_krem", wins=[(-4.6, 2.2, 0.95, 2.4), (0.0, 2.2, 0.95, 2.4)])
wall_x(Z0, 3, X1, "boya_gri", "boya_krem")
wall_x(Z1, X0, -15, "boya_adacayi", "boya_gri", wins=[(-18.0, 1.4, 0.9, 2.3)])
wall_x(Z1, -15, -10, "boya_krem", "boya_gri")
wall_x(Z1, -10, -4.5, "boya_adacayi", "boya_gri", wins=[(-6.2, 1.4, 0.9, 2.3)])
wall_x(Z1, -4.5, 0.5, "boya_mavi", "boya_gri", wins=[(-1.6, 1.4, 0.9, 2.3)])
wall_x(Z1, 0.5, 5.5, "boya_krem", "boya_gri", wins=[(3.0, 1.6, 1.25, 2.4)])
wall_x(Z1, 5.5, X1, "fayans_banyo", "boya_gri", wins=[(7.0, 0.8, 1.7, 2.3)])
wall_z(X0, Z0, CS, "boya_gri", "boya_lacivert")
wall_z(X0, CS, CN, "boya_gri", "boya_krem")
wall_z(X0, CN, Z1, "boya_gri", "boya_adacayi")
wall_z(X1, Z0, CS, "boya_krem", "boya_gri", wins=[(-4.6, 1.4, 1.1, 2.3)])
wall_z(X1, CS, CN, "boya_krem", "boya_gri", gaps=[(-0.7, 0.9, "giris")])
wall_z(X1, CN, Z1, "fayans_banyo", "boya_gri")
# koridor duvarları (güney: odalar -z tarafında)
wall_x(CS, X0, -14, "boya_lacivert", "boya_krem", gaps=[(-18.2, -16.9, "calisma")])
wall_x(CS, -14, -7, "boya_krem", "boya_krem", gaps=[(-11.15, -9.85, "misafir")])
wall_x(CS, -7, 3, "boya_krem", "boya_krem", gaps=[(-3.6, -0.6, "salon")])
wall_x(CS, 3, X1, "boya_krem", "boya_krem", gaps=[(5.2, 6.8, "mutfak")])
wall_x(CN, X0, -15, "boya_krem", "boya_adacayi", gaps=[(-18.6, -17.3, "oyun")])
wall_x(CN, -15, -10, "boya_krem", "boya_krem", gaps=[(-13.2, -11.9, "spor")])
wall_x(CN, -10, -4.5, "boya_krem", "boya_adacayi", gaps=[(-7.9, -6.6, "odam")])
wall_x(CN, -4.5, 0.5, "boya_krem", "boya_mavi", gaps=[(-2.65, -1.35, "efe")])
wall_x(CN, 0.5, 5.5, "boya_krem", "boya_krem", gaps=[(2.35, 3.65, "annem")])
wall_x(CN, 5.5, X1, "boya_krem", "fayans_banyo", gaps=[(6.6, 7.8, "banyo")])
# oda ayırıcıları
wall_z(-14, Z0, CS, "boya_lacivert", "boya_krem")
wall_z(-7, Z0, CS, "boya_krem", "boya_krem")
wall_z(3, Z0, CS, "boya_krem", "boya_krem", gaps=[(-6.2, -4.6, "salon_mutfak")])
wall_z(-15, CN, Z1, "boya_adacayi", "boya_krem")
wall_z(-10, CN, Z1, "boya_krem", "boya_adacayi")
wall_z(-4.5, CN, Z1, "boya_adacayi", "boya_mavi")
wall_z(0.5, CN, Z1, "boya_mavi", "boya_krem")
wall_z(5.5, CN, Z1, "boya_krem", "fayans_banyo")

# zeminler, tavan, süpürgelik
def floor(m, x0, x1, z0, z1):
    box(m, (x1 - x0, 0.1, z1 - z0), ((x0 + x1) / 2, -0.05, (z0 + z1) / 2))
floor("parke", X0, X1, CS, CN)                      # koridor
floor("parke_koyu", X0, -14, Z0, CS); floor("parke", -14, -7, Z0, CS); floor("parke", -7, 3, Z0, CS)
floor("fayans", 3, X1, Z0, CS)
floor("parke", X0, -15, CN, Z1); floor("lastik", -15, -10, CN, Z1); floor("parke", -10, -4.5, CN, Z1)
floor("parke", -4.5, 0.5, CN, Z1); floor("parke", 0.5, 5.5, CN, Z1); floor("fayans_banyo", 5.5, X1, CN, Z1)
COL.append([(X0 + X1) / 2, -0.1, 0.0, X1 - X0, 0.2, Z1 - Z0, 0.0])
box("tavan", (X1 - X0 + 0.3, 0.12, Z1 - Z0 + 0.3), ((X0 + X1) / 2, H + 0.06, 0.0))
COL.append([(X0 + X1) / 2, H + 0.3, 0.0, X1 - X0, 0.6, Z1 - Z0, 0.0])

def skirting(x0, x1, z0, z1, skip=()):
    hh, t = 0.09, 0.015
    for (a, b, zz, nz) in [(x0, x1, z0, 1), (x0, x1, z1, -1)]:
        cuts = [a] + [v for d in DOORS if d[1] == 'x' and abs(d[2] - zz) < 0.2 and a < d[3] < b for v in (d[3], d[4])] + [b]
        for i in range(0, len(cuts) - 1, 2):
            if cuts[i + 1] - cuts[i] > 0.05:
                box("beyaz", (cuts[i + 1] - cuts[i], hh, t), ((cuts[i] + cuts[i + 1]) / 2, hh / 2, zz + nz * (T / 2 + t / 2)))
    for (a, b, xx, nx) in [(z0, z1, x0, 1), (z0, z1, x1, -1)]:
        cuts = [a] + [v for d in DOORS if d[1] == 'z' and abs(d[2] - xx) < 0.2 and a < d[3] < b for v in (d[3], d[4])] + [b]
        for i in range(0, len(cuts) - 1, 2):
            if cuts[i + 1] - cuts[i] > 0.05:
                box("beyaz", (t, hh, cuts[i + 1] - cuts[i]), (xx + nx * (T / 2 + t / 2), hh / 2, (cuts[i] + cuts[i + 1]) / 2))
ROOMS = {"calisma": (X0, -14, Z0, CS), "misafir": (-14, -7, Z0, CS), "salon": (-7, 3, Z0, CS), "mutfak": (3, X1, Z0, CS),
         "oyun": (X0, -15, CN, Z1), "spor": (-15, -10, CN, Z1), "odam": (-10, -4.5, CN, Z1), "efe": (-4.5, 0.5, CN, Z1),
         "annem": (0.5, 5.5, CN, Z1), "banyo": (5.5, X1, CN, Z1), "koridor": (X0, X1, CS, CN)}
for k, r in ROOMS.items():
    if k not in ("banyo", "mutfak"): skirting(*r)

# ------------------------------------------------------------------ eşya kütüphanesi
def sofa(c, length, yaw, fab="kumas_gri", name="koltuk", arms=(True, True)):
    d = 0.98
    box("antrasit", (length, 0.16, d - 0.06), L(c, yaw, 0, 0.2, -0.02), yaw, 0.02, col=False, foot=name)
    COL.append([*L(c, yaw, 0, 0.4, 0), length, 0.8, d, yaw])
    n = max(2, round(length / 0.95)); seg = (length - (0.2 if any(arms) else 0)) / n
    x0 = -length / 2 + (0.1 if arms[0] else 0)
    for k in range(n):
        xo = x0 + seg * (k + 0.5)
        box(fab, (seg - 0.012, 0.18, d - 0.3), L(c, yaw, xo, 0.37, 0.1), yaw, 0.04)
        box(fab, (seg - 0.012, 0.44, 0.22), L(c, yaw, xo, 0.66, -0.34), yaw, 0.06)
    box(fab, (length, 0.6, 0.14), L(c, yaw, 0, 0.4, -0.42), yaw, 0.02)
    for i, s in enumerate((-1, 1)):
        if arms[i]:
            box(fab, (0.14, 0.32, d), L(c, yaw, s * (length / 2 - 0.07), 0.5, 0), yaw, 0.04)
    for sx in (-length / 2 + 0.08, length / 2 - 0.08):
        for sz in (-0.38, 0.38):
            box("siyah_metal", (0.04, 0.12, 0.04), L(c, yaw, sx, 0.06, sz), yaw)

def pillow(c, yaw, m):
    box(m, (0.42, 0.4, 0.13), c, yaw, 0.05)

def armchair(c, yaw, m="deri_konyak"):
    box(m, (0.78, 0.16, 0.74), L(c, yaw, 0, 0.36, 0), yaw, 0.04, foot="berjer")
    COL.append([*L(c, yaw, 0, 0.4, 0), 0.78, 0.8, 0.78, yaw])
    box(m, (0.78, 0.5, 0.13), L(c, yaw, 0, 0.66, -0.32), yaw, 0.05)
    for s in (-1, 1):
        box(m, (0.09, 0.22, 0.7), L(c, yaw, s * 0.36, 0.52, 0.0), yaw, 0.03)
        for sz in (-0.28, 0.28):
            box("siyah_metal", (0.03, 0.28, 0.03), L(c, yaw, s * 0.34, 0.14, sz), yaw)

def table(c, sx, sz, h, top="mese", legs="siyah_metal", yaw=0.0, name="masa"):
    box(top, (sx, 0.04, sz), L(c, yaw, 0, h - 0.02, 0), yaw, 0.008, foot=name)
    COL.append([*L(c, yaw, 0, h / 2, 0), sx, h, sz, yaw])
    for px in (-sx / 2 + 0.06, sx / 2 - 0.06):
        for pz in (-sz / 2 + 0.06, sz / 2 - 0.06):
            box(legs, (0.04, h - 0.04, 0.04), L(c, yaw, px, (h - 0.04) / 2, pz), yaw)

def chair(c, yaw, m="mese", seat="kumas_krem"):
    box(seat, (0.44, 0.06, 0.44), L(c, yaw, 0, 0.46, 0), yaw, 0.015, foot="sandalye")
    box(m, (0.44, 0.42, 0.04), L(c, yaw, 0, 0.72, -0.21), yaw, 0.01)
    for px in (-0.19, 0.19):
        for pz in (-0.19, 0.19):
            box(m, (0.035, 0.44, 0.035), L(c, yaw, px, 0.22, pz), yaw)

def bed(c, w, l, yaw, duvet="kumas_krem", name="yatak"):
    box("ceviz", (w + 0.08, 0.3, l + 0.06), L(c, yaw, 0, 0.2, 0), yaw, 0.02, foot=name)
    COL.append([*L(c, yaw, 0, 0.3, 0), w + 0.08, 0.6, l + 0.06, yaw])
    box("beyaz", (w, 0.2, l - 0.04), L(c, yaw, 0, 0.45, 0.0), yaw, 0.04)
    box(duvet, (w + 0.04, 0.08, l * 0.7), L(c, yaw, 0, 0.58, l * 0.15), yaw, 0.035)
    box("ceviz", (w + 0.2, 1.0, 0.08), L(c, yaw, 0, 0.55, -l / 2 - 0.02), yaw, 0.02)
    box(duvet, (w + 0.1, 0.55, 0.05), L(c, yaw, 0, 0.82, -l / 2 + 0.03), yaw, 0.02)
    n = 2 if w > 1.2 else 1
    for k in range(n):
        xo = 0 if n == 1 else (-w / 4 if k == 0 else w / 4)
        box("beyaz", (w / n - 0.12, 0.13, 0.36), L(c, yaw, xo, 0.62, -l / 2 + 0.28), yaw, 0.05)

def nightstand(c, yaw):
    box("ceviz", (0.48, 0.5, 0.4), L(c, yaw, 0, 0.25, 0), yaw, 0.01, col=True, foot="komodin")
    box("krom", (0.12, 0.012, 0.02), L(c, yaw, 0, 0.36, 0.205), yaw)
    cyl("siyah_metal", 0.06, 0.02, L(c, yaw, 0.1, 0.51, -0.05))
    cyl("siyah_metal", 0.008, 0.3, L(c, yaw, 0.1, 0.66, -0.05))
    cyl("lamba", 0.12, 0.18, L(c, yaw, 0.1, 0.86, -0.05), r2=0.08)

def wardrobe(c, w, yaw, m="beyaz"):
    d = 0.62
    box(m, (w, 2.3, d), L(c, yaw, 0, 1.15, 0), yaw, 0.01, col=True, foot="gardirop")
    n = max(2, round(w / 0.5))
    for k in range(1, n):
        box("siyah_metal", (0.006, 2.2, 0.006), L(c, yaw, -w / 2 + w * k / n, 1.15, d / 2 + 0.002), yaw)
    for k in range(n):
        x = -w / 2 + w * (k + 0.5) / n + (0.17 if k % 2 == 0 else -0.17) * (w / n) / 0.5 * 0.6
        box("siyah_metal", (0.02, 0.5, 0.02), L(c, yaw, x, 1.15, d / 2 + 0.03), yaw)

def desk(c, w, yaw, top="mese", name="calisma_masasi"):
    table(c, w, 0.7, 0.75, top, "siyah_metal", yaw, name)
    box("ceviz", (0.45, 0.55, 0.62), L(c, yaw, w / 2 - 0.3, 0.3, 0), yaw, 0.01)

def office_chair(c, yaw):
    box("antrasit", (0.5, 0.08, 0.48), L(c, yaw, 0, 0.48, 0), yaw, 0.03, foot="koltuk_sandalye")
    box("antrasit", (0.46, 0.58, 0.07), L(c, yaw, 0, 0.84, -0.24), yaw, 0.03)
    cyl("krom", 0.025, 0.4, L(c, yaw, 0, 0.25, 0))
    for k in range(5):
        a = k * math.tau / 5
        box("siyah_metal", (0.3, 0.03, 0.04), L(c, yaw, math.cos(a) * 0.15, 0.04, math.sin(a) * 0.15), yaw + a)

def monitor(c, yaw, w=0.6):
    box("siyah_metal", (w, 0.36, 0.03), L(c, yaw, 0, 0.27, 0), yaw, 0.005)
    box("ekran", (w - 0.03, 0.33, 0.005), L(c, yaw, 0, 0.27, 0.016), yaw)
    box("siyah_metal", (0.04, 0.1, 0.04), L(c, yaw, 0, 0.05, -0.02), yaw)
    box("siyah_metal", (0.22, 0.01, 0.16), L(c, yaw, 0, 0.005, -0.02), yaw)

def plant(c, big=True):
    s = 1.0 if big else 0.6
    cyl("saksi", 0.2 * s, 0.4 * s, (c[0], 0.2 * s, c[2]), r2=0.24 * s, foot="saksi")
    for k in range(7):
        a = k * 2.3
        sph("yesil_bitki", (0.2 + 0.05 * (k % 3)) * s, (c[0] + math.cos(a) * 0.12 * s, (0.65 + 0.12 * k) * s, c[2] + math.sin(a) * 0.12 * s), 1, 1.3)

def floor_lamp(c):
    cyl("siyah_metal", 0.16, 0.03, (c[0], 0.015, c[2]), foot="lamba")
    cyl("siyah_metal", 0.012, 1.55, (c[0], 0.8, c[2]))
    cyl("lamba", 0.22, 0.28, (c[0], 1.62, c[2]), r2=0.15)
    LIGHTS.append([c[0], 1.55, c[2], 3.5, 0.6, [1.0, 0.82, 0.55]])

def pendant(c, r=0.24):
    cyl("siyah_metal", 0.006, 0.6, (c[0], H - 0.3, c[2]))
    sph("lamba", r, (c[0], H - 0.75, c[2]), 2, 0.85)

def rug(m, c, sx, sz, yaw=0.0):
    box(m, (sx, 0.012, sz), (c[0], 0.006, c[2]), yaw, fit=True)

def frame(c, w, h, nrm, m):
    yaw = math.atan2(nrm[0], nrm[2])
    box("siyah_metal", (w, h, 0.03), c, yaw, 0.004)
    box(m, (w - 0.08, h - 0.08, 0.005), L(c, yaw, 0, 0, 0.017), yaw, fit=True)

def shelf_books(c, w, yaw, rows=5, h=2.2, d=0.36):
    box("ceviz", (w, h, 0.03), L(c, yaw, 0, h / 2, -d / 2 + 0.015), yaw, col=False, foot="kitaplik")
    COL.append([*L(c, yaw, 0, h / 2, 0), w, h, d, yaw])
    for s in (-1, 1): box("ceviz", (0.03, h, d), L(c, yaw, s * (w / 2 - 0.015), h / 2, 0), yaw)
    for r in range(rows + 1):
        y = 0.05 + r * (h - 0.1) / rows
        box("ceviz", (w, 0.03, d), L(c, yaw, 0, y, 0), yaw)
        if r < rows:
            x = -w / 2 + 0.06
            while x < w / 2 - 0.08:
                bw = random.uniform(0.025, 0.05); bh = random.uniform(0.2, 0.3)
                box("kitap_%d" % random.randint(0, 5), (bw, bh, d - 0.08), L(c, yaw, x + bw / 2, y + 0.015 + bh / 2, 0.02), yaw)
                x += bw + 0.004
for k, colr in enumerate([(0.55, 0.12, 0.1), (0.12, 0.25, 0.45), (0.15, 0.38, 0.22), (0.75, 0.6, 0.25), (0.25, 0.2, 0.18), (0.85, 0.85, 0.8)]):
    mat("kitap_%d" % k, colr, 0.75)
LIGHTS = []
LABELS = []

# ------------------------------------------------------------------ SALON (x -7…3, z -8…-1): TV batı duvarında, köşe koltuk doğuda
tvc = (-6.72, 0, -4.5)
box("ceviz", (0.45, 0.42, 2.6), (tvc[0] + 0.05, 0.36, tvc[2]), 0, 0.01, foot="tv_unitesi")
COL.append([tvc[0] + 0.05, 0.3, tvc[2], 0.45, 0.6, 2.6, 0.0])
box("siyah_metal", (0.05, 0.85, 1.5), (-6.6, 1.35, tvc[2]), 0, 0.005)
box("ekran", (0.005, 0.8, 1.44), (-6.574, 1.35, tvc[2]))
for k in range(17):     # TV arkası ahşap çıta panel
    box("mese", (0.03, 2.6, 0.07), (-6.9, 1.32, tvc[2] - 1.6 + k * 0.2))
box("antrasit", (0.02, 2.6, 3.4), (-6.92, 1.32, tvc[2]))
sofa((-1.62, 0, -4.65), 3.6, -math.pi / 2, name="kose_koltuk_ana")
sofa((-3.25, 0, -7.38), 2.4, 0.0, name="kose_koltuk_donus", arms=(True, False))
for p, m in [((-1.98, 0.74, -5.6), "kiremit"), ((-1.98, 0.74, -4.0), "hardal"), ((-1.98, 0.74, -3.2), "kumas_krem"), ((-3.9, 0.74, -7.75), "hardal")]:
    pillow(p, -math.pi / 2 if p[2] > -7 else 0.0, m)
rug("hali0", (-3.9, 0, -4.4), 4.2, 3.2)
ct = (-4.0, 0, -4.4)
box("mermer", (1.4, 0.05, 0.8), (ct[0], 0.4, ct[2]), 0, 0.01, foot="orta_sehpa")
COL.append([ct[0], 0.2, ct[2], 1.4, 0.4, 0.8, 0.0])
for sx in (-0.65, 0.65): box("siyah_metal", (0.03, 0.38, 0.72), (ct[0] + sx, 0.19, ct[2]))
box("mese", (1.3, 0.02, 0.66), (ct[0], 0.12, ct[2]))
for k in range(3):
    cyl("cam", 0.03, 0.09, (ct[0] - 0.3 + k * 0.2, 0.47, ct[2] + (k % 2) * 0.12 - 0.06))
cyl("seramik", 0.15, 0.03, (ct[0] + 0.35, 0.44, ct[2] - 0.1))
armchair((-5.5, 0, -2.6), math.radians(140))
armchair((-5.5, 0, -6.6), math.radians(40))
cyl("mese", 0.22, 0.5, (-5.95, 0.25, -7.4), r2=0.25, foot="yan_sehpa")
plant((2.4, 0, -7.4)); plant((-6.4, 0, -7.45), False)
floor_lamp((-0.4, 0, -7.45))
frame((2.92, 1.6, -2.4), 1.2, 0.8, (-1, 0, 0), "hali1")
pendant((-4.0, 0, -4.4), 0.32)
LIGHTS += [[-4.0, H - 0.5, -4.4, 8.0, 1.25, [1.0, 0.9, 0.78]], [-0.5, H - 0.5, -2.5, 5.0, 0.6, [1.0, 0.9, 0.78]]]
LABELS.append(["SALON", -2.1, 2.45, CS + 0.09, 0.0])

# ------------------------------------------------------------------ MUTFAK (x 3…9, z -8…-1): L tezgâh doğu + güney duvarı, kahvaltı masası
def counter_run(x0, x1, z, yaw, depth=0.62):
    L_ = abs(x1 - x0); c = ((x0 + x1) / 2, 0, z)
    box("beyaz", (L_, 0.82, depth - 0.04), L(c, yaw, 0, 0.45, 0), yaw, 0.005, foot="tezgah")
    COL.append([*L(c, yaw, 0, 0.46, 0), L_, 0.92, depth, yaw])
    box("antrasit", (L_, 0.08, depth - 0.1), L(c, yaw, 0, 0.04, -0.03), yaw)
    box("mermer", (L_ + 0.02, 0.04, depth + 0.02), L(c, yaw, 0, 0.9, 0.0), yaw, 0.005)
    n = max(1, int(L_ / 0.6))
    for k in range(n):
        x = -L_ / 2 + (k + 0.5) * L_ / n
        box("siyah_metal", (0.2, 0.015, 0.015), L(c, yaw, x, 0.8, depth / 2 - 0.01), yaw)
    box("beyaz", (L_, 0.72, 0.36), L(c, yaw, 0, 1.95, -depth / 2 + 0.18), yaw, 0.005)     # üst dolaplar
    box("fayans", (L_, 0.6, 0.01), L(c, yaw, 0, 1.22, -depth / 2 + 0.005), yaw)           # tezgâh arası
# doğu duvarı: z -7.9…-2.6 (x≈8.69, +x'e yaslı, -x'e bakar)
def counter_z(z0, z1, x, upper=True):
    c = (x, 0, (z0 + z1) / 2); yaw = -math.pi / 2; Lz = z1 - z0
    box("beyaz", (Lz, 0.82, 0.58), L(c, yaw, 0, 0.45, 0), yaw, 0.005, foot="tezgah_dogu")
    COL.append([x, 0.46, c[2], 0.62, 0.92, Lz, 0.0])
    box("mermer", (Lz + 0.02, 0.04, 0.64), L(c, yaw, 0, 0.9, 0), yaw, 0.005)
    box("antrasit", (Lz, 0.08, 0.52), L(c, yaw, 0, 0.04, -0.03), yaw)
    if upper:
        box("beyaz", (Lz, 0.72, 0.36), L(c, yaw, 0, 1.95, -0.13), yaw, 0.005)
    for k in range(int(Lz / 0.6)):
        box("siyah_metal", (0.2, 0.015, 0.015), L(c, yaw, -Lz / 2 + (k + 0.5) * 0.6, 0.8, 0.3), yaw)
counter_z(-7.9, -5.4, X1 - T / 2 - 0.31)
counter_z(-3.8, -2.7, X1 - T / 2 - 0.31)
counter_run(3.6, 8.38, Z0 + T / 2 + 0.31, 0.0)
# ocak + davlumbaz (güney tezgâhı), lavabo (pencere altı doğu)
box("siyah_metal", (0.6, 0.012, 0.5), (6.0, 0.925, -7.6))
for dx, dz in [(-0.15, -0.12), (0.15, -0.12), (-0.15, 0.12), (0.15, 0.12)]:
    cyl("antrasit", 0.08, 0.004, (6.0 + dx, 0.933, -7.6 + dz))
box("krom", (0.7, 0.3, 0.45), (6.0, 2.05, -7.62), 0, 0.01)
box("krom", (0.6, 0.6, 0.02), (6.0, 0.45, -7.29))       # fırın kapağı
box("ekran", (0.56, 0.3, 0.005), (6.0, 0.5, -7.28))
box("krom", (0.5, 0.02, 0.38), (8.62, 0.92, -4.6))       # lavabo (pencere önü, tezgâh boşluğu arasında ada)
counter_z(-5.4, -3.8, X1 - T / 2 - 0.31, False)
cyl("krom", 0.015, 0.3, (8.85, 1.07, -4.6))
box("krom", (0.18, 0.015, 0.015), (8.77, 1.22, -4.6))
# buzdolabı (koridor kapısı ve salon geçişinden uzak, doğu duvarı kuzey ucu)
box("krom", (0.75, 1.9, 0.72), (8.42, 0.95, -1.8), 0, 0.02, col=True, foot="buzdolabi")
box("siyah_metal", (0.015, 0.6, 0.02), (8.05, 1.3, -1.6))
# kahvaltı masası
table((5.8, 0, -4.4), 1.6, 0.9, 0.76, "mese", "siyah_metal", 0.0, "kahvalti_masasi")
chair((5.3, 0, -3.73), math.pi); chair((6.3, 0, -3.73), math.pi)
chair((5.3, 0, -5.07), 0.0); chair((6.3, 0, -5.07), 0.0)
chair((4.72, 0, -4.4), math.pi / 2)
for k in range(4): cyl("seramik", 0.1, 0.01, (5.3 + (k % 2), 0.785, -4.15 - (k // 2) * 0.5))
cyl("cam", 0.03, 0.09, (5.6, 0.83, -4.3)); cyl("cam", 0.03, 0.09, (6.0, 0.83, -4.5))
pendant((5.8, 0, -4.4), 0.2)
LIGHTS += [[5.8, H - 0.5, -4.4, 6.5, 1.1, [1.0, 0.95, 0.88]], [6.6, H - 0.5, -7.0, 4.0, 0.6, [1.0, 0.95, 0.9]]]
LABELS.append(["MUTFAK", 6.0, 2.45, CS + 0.09, 0.0])

# ------------------------------------------------------------------ MİSAFİR (x -14…-7, z -8…-1): 6 kişilik yemek masası, vitrin, misafir kanepesi
table((-10.5, 0, -5.2), 2.0, 1.0, 0.76, "ceviz", "ceviz", 0.0, "yemek_masasi")
for sx in (-0.65, 0.0, 0.65):
    chair((-10.5 + sx, 0, -4.45), math.pi, "ceviz", "kumas_krem"); chair((-10.5 + sx, 0, -5.95), 0.0, "ceviz", "kumas_krem")
box("ceviz", (0.5, 1.9, 1.8), (-13.68, 0.95, -5.2), 0, 0.01, col=True, foot="vitrin")
box("cam", (0.01, 1.2, 1.6), (-13.42, 1.25, -5.2))
for k in range(5): cyl("seramik", 0.06, 0.12, (-13.6, 1.3 + (k % 2) * 0.4, -5.8 + k * 0.3))
sofa((-7.6, 0, -5.4), 2.2, -math.pi / 2, "kumas_lacivert", "misafir_kanepe")
rug("hali1", (-10.5, 0, -5.2), 3.0, 2.2)
pendant((-10.5, 0, -5.2), 0.26)
plant((-13.4, 0, -7.4))
LIGHTS.append([-10.5, H - 0.5, -5.0, 7.0, 1.05, [1.0, 0.9, 0.78]])
LABELS.append(["MİSAFİR ODASI", -10.5, 2.45, CS + 0.09, 0.0])

# ------------------------------------------------------------------ ÇALIŞMA (x -21…-14, z -8…-1)
for k in range(4): shelf_books((-20.74, 0, -6.9 + k * 1.05), 1.0, math.pi / 2)
desk((-16.8, 0, -7.45), 1.8, 0.0, "ceviz", "calisma_masasi")
monitor((-16.6, 0.77, -7.6), 0.0); monitor((-17.25, 0.77, -7.55), math.radians(20), 0.5)
office_chair((-16.8, 0, -6.75), math.pi)
armchair((-15.1, 0, -3.3), math.radians(-120), "deri_koyu")
rug("hali2", (-17.5, 0, -4.2), 3.0, 2.2)
plant((-14.5, 0, -7.4)); floor_lamp((-14.55, 0, -2.6))
LIGHTS.append([-17.5, H - 0.5, -4.5, 7.0, 1.0, [1.0, 0.92, 0.8]])
LABELS.append(["ÇALIŞMA ODASI", -17.55, 2.45, CS + 0.09, 0.0])

# ------------------------------------------------------------------ OYUN (x -21…-15, z 1.2…8)
pt = (-18.0, 0, 5.2)
box("ceviz", (2.5, 0.2, 1.42), (pt[0], 0.72, pt[2]), 0, 0.03, foot="bilardo")
COL.append([pt[0], 0.42, pt[2], 2.5, 0.84, 1.42, 0.0])
box("cuha", (2.26, 0.02, 1.18), (pt[0], 0.83, pt[2]))
for lx in (-1.05, 1.05):
    for lz in (-0.55, 0.55): box("ceviz", (0.16, 0.64, 0.16), (pt[0] + lx, 0.32, pt[2] + lz), 0, 0.02)
for px in (-1.13, 0, 1.13):
    for pz in (-0.59, 0.59): cyl("siyah_metal", 0.05, 0.02, (pt[0] + px, 0.84, pt[2] + pz))
for k, cc in enumerate([(0.9, 0.8, 0.1), (0.1, 0.3, 0.8), (0.8, 0.1, 0.1), (0.4, 0.1, 0.5), (0.95, 0.95, 0.95)]):
    mat("top_%d" % k, cc, 0.2)
for k in range(10):
    sph("top_%d" % (k % 5), 0.028, (pt[0] + 0.45 + (k % 4) * 0.05, 0.87, pt[2] - 0.08 + (k // 4) * 0.05), 1)
box("ceviz", (2.2, 0.025, 0.025), (pt[0] + 0.1, 0.86, pt[2] + 0.36), math.radians(8))
box("ceviz", (0.5, 1.05, 2.4), (-20.65, 0.52, 4.6), 0, 0.01, col=True, foot="bar")
box("mermer", (0.62, 0.05, 2.5), (-20.6, 1.07, 4.6), 0, 0.005)
for k in range(3):
    cyl("deri_koyu", 0.19, 0.05, (-20.05, 0.75, 3.8 + k * 0.8)); cyl("krom", 0.025, 0.72, (-20.05, 0.36, 3.8 + k * 0.8))
    cyl("krom", 0.18, 0.02, (-20.05, 0.01, 3.8 + k * 0.8))
fz = (-16.0, 0, 7.4)
box("mese", (1.25, 0.26, 0.72), (fz[0], 0.82, fz[2]), 0, 0.02, col=True, foot="langirt")
box("cuha", (1.12, 0.02, 0.6), (fz[0], 0.94, fz[2]))
for lx in (-0.55, 0.55): box("mese", (0.08, 0.7, 0.08), (fz[0] + lx, 0.35, fz[2]))
for k in range(6): cyl("krom", 0.008, 1.0, (fz[0] - 0.45 + k * 0.18, 0.96, fz[2]), axis='z')
cyl("siyah_metal", 0.23, 0.04, (-15.1, 1.7, 6.2), axis='x'); cyl("kumas_krem", 0.19, 0.045, (-15.1, 1.7, 6.2), axis='x')
cyl("kirmizi", 0.05, 0.05, (-15.1, 1.7, 6.2), axis='x')
plant((-20.5, 0, 7.5), False)
LIGHTS += [[-18.0, H - 0.5, 5.2, 6.5, 1.1, [1.0, 0.88, 0.75]], [-20.2, 2.2, 7.0, 3.0, 0.5, [1.0, 0.3, 0.6]]]
LABELS.append(["OYUN ODASI", -17.95, 2.45, CN - 0.09, math.pi])

# ------------------------------------------------------------------ SPOR (x -15…-10, z 1.2…8)
box("ayna", (3.8, 2.0, 0.02), (-12.5, 1.25, Z1 - T / 2 - 0.012))
cyl("krom", 0.01, 0.9, (-10.9, H - 0.45, 5.6)); cyl("kirmizi", 0.2, 1.05, (-10.9, 1.45, 5.6), foot="kum_torbasi")
cyl("siyah_metal", 0.21, 0.06, (-10.9, 1.99, 5.6))
bc = (-13.5, 0, 5.2)
box("antrasit", (0.32, 0.09, 1.25), (bc[0], 0.46, bc[2]), 0, 0.02, foot="sehpa")
COL.append([bc[0], 0.4, bc[2], 0.9, 0.8, 1.3, 0.0])
for sz in (-0.45, 0.45): box("krom", (0.06, 0.42, 0.06), (bc[0], 0.21, bc[2] + sz))
for sx in (-0.45, 0.45): box("siyah_metal", (0.05, 1.15, 0.05), (bc[0] + sx, 0.58, bc[2] - 0.55))
cyl("krom", 0.015, 1.7, (bc[0], 1.08, bc[2] - 0.5), axis='x')
for sx in (-0.72, 0.72): cyl("siyah_metal", 0.2, 0.05, (bc[0] + sx, 1.08, bc[2] - 0.5), axis='x')
box("siyah_metal", (0.45, 0.72, 1.5), (-14.6, 0.36, 3.6), 0, 0.01, col=True, foot="dambil_rafi")
for k in range(5):
    for sz in (-0.09, 0.09): cyl("antrasit", 0.05 + k * 0.006, 0.08, (-14.6, 0.78, 3.0 + k * 0.3 + sz), axis='x')
box("cini_mavi", (0.65, 0.01, 1.85), (-11.4, 0.006, 3.5))
LIGHTS.append([-12.5, H - 0.4, 4.6, 6.5, 1.2, [0.95, 0.97, 1.0]])
LABELS.append(["SPOR ODASI", -12.55, 2.45, CN - 0.09, math.pi])

# ------------------------------------------------------------------ ODAM (x -10…-4.5, z 1.2…8): yatak doğu duvarında, PC kuzeyde, gardırop batıda
bed((-5.65, 0, 5.4), 1.5, 2.1, -math.pi / 2, "kumas_lacivert", "yatagim")
nightstand((-4.85, 0, 3.95), -math.pi / 2); nightstand((-4.85, 0, 6.85), -math.pi / 2)
wardrobe((-9.62, 0, 4.4), 1.9, math.pi / 2)
desk((-8.75, 0, 7.48), 1.5, math.pi, "ceviz", "pc_masasi")
monitor((-8.75, 0.77, 7.62), math.pi, 0.65)
box("siyah_metal", (0.2, 0.45, 0.45), (-8.05, 0.24, 7.45), 0, 0.01)     # kasa
box("antrasit", (0.45, 0.02, 0.15), (-8.8, 0.78, 7.3))
office_chair((-8.75, 0, 6.85), 0.0)
rug("hali1", (-7.3, 0, 4.6), 2.6, 2.0)
frame((-4.58, 1.65, 2.6), 0.6, 0.85, (-1, 0, 0), "hali0")
LIGHTS.append([-7.25, H - 0.4, 4.6, 6.5, 1.0, [1.0, 0.92, 0.82]])
LABELS.append(["ODAM", -7.25, 2.45, CN - 0.09, math.pi])

# ------------------------------------------------------------------ EFE (x -4.5…0.5): tek kişilik yatak batıda, masa doğuda
bed((-3.95, 0, 6.85), 0.95, 2.0, math.pi, "kumas_krem", "efe_yatak")
box("cini_mavi", (0.98, 0.09, 1.3), (-3.95, 0.6, 6.6), 0, 0.03)
desk((0.05, 0, 4.6), 1.3, -math.pi / 2, "mese", "efe_masasi")
chair((-0.6, 0, 4.6), math.pi / 2, "mese", "kumas_lacivert")
wardrobe((0.11, 0, 6.9), 1.4, -math.pi / 2, "mese")
box("turuncu", (0.6, 0.4, 0.4), (-3.9, 0.2, 2.8), 0, 0.03, col=True, foot="oyuncak_kutusu")
sph("kumas_krem", 0.11, (-2.4, 0.11, 4.4), 2)
rug("hali0", (-2.2, 0, 4.7), 2.0, 1.5)
LIGHTS.append([-2.0, H - 0.4, 4.6, 6.0, 0.95, [1.0, 0.93, 0.85]])
LABELS.append(["EFE'NİN ODASI", -2.0, 2.45, CN - 0.09, math.pi])

# ------------------------------------------------------------------ ANNEMLER (x 0.5…5.5): çift kişilik yatak kuzeyde
bed((3.0, 0, 6.85), 1.8, 2.1, math.pi, "kumas_krem", "cift_yatak")
nightstand((1.72, 0, 7.6), math.pi); nightstand((4.28, 0, 7.6), math.pi)
wardrobe((0.94, 0, 4.4), 2.0, math.pi / 2, "ceviz")
box("ceviz", (0.45, 0.8, 1.4), (5.2, 0.4, 4.2), 0, 0.01, col=True, foot="sifonyer")
box("ayna", (0.02, 0.9, 0.7), (5.415, 1.4, 4.2))
rug("hali2", (3.0, 0, 4.9), 2.4, 1.6)
LIGHTS.append([3.0, H - 0.4, 4.6, 6.5, 1.25, [1.0, 0.9, 0.78]])
LABELS.append(["ANNEMLERİN ODASI", 3.0, 2.45, CN - 0.09, math.pi])

# ------------------------------------------------------------------ BANYO (x 5.5…9)
box("cam", (0.01, 2.0, 1.3), (7.5, 1.0, 7.2)); box("cam", (1.4, 2.0, 0.01), (8.2, 1.0, 6.55))
box("seramik", (1.4, 0.06, 1.3), (8.2, 0.03, 7.25), foot="dus")
COL.append([8.2, 1.0, 7.2, 1.45, 2.0, 1.35, 0.0])
cyl("krom", 0.012, 1.1, (8.75, 1.55, 7.75)); cyl("krom", 0.1, 0.02, (8.75, 2.1, 7.6))
box("seramik", (0.38, 0.4, 0.55), (5.85, 0.2, 5.6), 0, 0.06, col=True, foot="klozet")
box("seramik", (0.38, 0.35, 0.18), (5.73, 0.55, 5.6), 0, 0.04)
box("ceviz", (0.55, 0.6, 1.0), (5.85, 0.4, 3.9), 0, 0.01, col=True, foot="lavabo")
box("seramik", (0.5, 0.06, 0.6), (5.86, 0.73, 3.9), 0, 0.02)
cyl("krom", 0.012, 0.2, (5.65, 0.86, 3.9))
box("ayna", (0.02, 0.9, 0.8), (5.6, 1.55, 3.9))
box("seramik", (0.6, 0.85, 0.6), (8.6, 0.43, 3.7), 0, 0.03, col=True, foot="camasir")
cyl("cam", 0.2, 0.02, (8.29, 0.45, 3.7), axis='x')
box("krom", (0.02, 0.02, 0.6), (8.9, 1.2, 5.3))
box("kumas_lacivert", (0.04, 0.6, 0.5), (8.86, 0.95, 5.3))
LIGHTS.append([7.2, H - 0.4, 4.6, 5.0, 0.9, [0.95, 0.97, 1.0]])
LABELS.append(["BANYO", 7.2, 2.45, CN - 0.09, math.pi])

# ------------------------------------------------------------------ KORİDOR: tavan spotları, giriş yanında değil uzakta konsol
for x in (-18, -12, -6, 0, 6):
    cyl("beyaz", 0.09, 0.03, (x, H - 0.015, 0.1)); cyl("lamba", 0.06, 0.005, (x, H - 0.032, 0.1))
    LIGHTS.append([x, H - 0.3, 0.1, 5.5, 0.7, [1.0, 0.93, 0.85]])
box("ceviz", (1.2, 0.8, 0.35), (4.9, 0.4, CN - T / 2 - 0.18), 0, 0.01, col=True, foot="konsol")
frame((-15.6, 1.55, CS + T / 2 + 0.02), 1.0, 0.7, (0, 0, 1), "hali2")
frame((-4.9, 1.55, CN - T / 2 - 0.02), 0.9, 0.65, (0, 0, -1), "hali0")

# ------------------------------------------------------------------ kapı önü denetimi
def corners(f):
    _, cx, cz, sx, sz, yaw = f
    pts = []
    for a in (-0.5, 0.5):
        for b in (-0.5, 0.5):
            p = rot_y((a * sx, 0, b * sz), yaw); pts.append((cx + p[0], cz + p[2]))
    return pts
VIOL = []
for d in DOORS:
    name, ax, w, s0, s1 = d
    if ax == 'x': rect = (s0 - 0.6, s1 + 0.6, w - 1.3, w + 1.3)
    else: rect = (w - 1.3, w + 1.3, s0 - 0.6, s1 + 0.6)
    for f in FOOT:
        xs = [p[0] for p in corners(f)]; zs = [p[1] for p in corners(f)]
        if max(xs) > rect[0] and min(xs) < rect[1] and max(zs) > rect[2] and min(zs) < rect[3]:
            VIOL.append([name, f[0], round(f[1], 2), round(f[2], 2)])

# ------------------------------------------------------------------ nesneler + dışa aktarım
coll = bpy.data.collections.get("HIRT_Ev") or bpy.data.collections.new("HIRT_Ev")
if coll.name not in scn.collection.children: scn.collection.children.link(coll)
for ob in list(coll.objects): bpy.data.objects.remove(ob, do_unlink=True)
nverts = 0
for m, b in BM.items():
    me = bpy.data.meshes.new("ev_" + m); b.to_mesh(me); b.free()
    me.materials.append(bpy.data.materials[m])
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new("ev_" + m, me); coll.objects.link(ob); nverts += len(me.vertices)
BM.clear()

bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "HIRT_ev.blend"), copy=True)
for sc in bpy.data.scenes:          # başka sahnelerdeki seçili nesneler (varsayılan küp) dışa aktarılmasın
    for vl in sc.view_layers:
        for ob in sc.objects:
            try: ob.select_set(False, view_layer=vl)
            except Exception: pass
for ob in coll.objects: ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "ev.glb"), export_format='GLB', use_selection=True,
                          export_apply=True, export_lights=False, export_cameras=False, export_yup=True)
layout = {"colliders": COL, "lights": LIGHTS, "labels": LABELS, "doors": DOORS,
          "points": {"home_interior": [7.7, 0.2, 0.1], "home_exit": [8.6, 0.0, 0.1], "home_bed": [-7.15, 0.0, 5.4],
                     "home_wardrobe": [-8.9, 0.0, 4.4], "home_wake": [-7.0, 0.2, 4.0], "home_pc": [-8.75, 0.0, 6.8],
                     "wake_look": [-7.25, 0.0, 1.2]},
          "family": {"baba": {"kahvalti": [5.3, -3.73, math.pi], "salon": [-1.75, -4.9, -math.pi / 2]},
                     "anne": {"mutfak": [6.0, -6.95, math.pi], "salon": [-3.25, -7.2, 0.0], "kahvalti": [4.72, -4.4, math.pi / 2]},
                     "kardes": {"kahvalti": [6.3, -3.73, math.pi], "oda": [-0.6, 4.6, math.pi / 2], "hali": [-3.9, -3.3, -math.pi / 2]},
                     "bekir": {"kapi": [7.3, 0.1, -math.pi / 2], "salon": [-1.75, -3.35, -math.pi / 2]}}}
with open(os.path.join(OUT, "ev_yerlesim.json"), "w", encoding="utf-8") as f:
    json.dump(layout, f, ensure_ascii=False)
result = {"verts": nverts, "objects": len(coll.objects), "colliders": len(COL), "doors": len(DOORS), "ihlal": VIOL}
