# HIRT v0.86.0 — Çakallar aksesuarları + Sahilkent girişi (Blender 5.x). Yardımcılar kent_mobilya_kur.py ile aynı.
# Koordinatlar Godot ekseninde (x sağ, y yukarı, z ön).
#   sokak_lambasi  : 7 m tek kollu LED armatürlü direk (ışık Godot'ta SpotLight)
#   kent_banki     : ahşap çıtalı, döküm ayaklı bank
#   cop_kutusu     : ikili geri dönüşüm kutusu (gri/mavi)
#   otobus_duragi  : cam panelli, oturaklı, reklam panolu durak
#   yangin_musluk  : kırmızı yer üstü yangın hidrantı
#   dur_levhasi    : sekizgen DUR levhası (yazı Godot'ta)
#   sokak_tabelasi : mavi sokak adı plakası (iki yön)
#   bollard        : beyaz-kırmızı reflektörlü dikme
#   agac_izgarasi  : ağaç çukuru döküm ızgarası + koruma kafesi
#   arsa_levhasi   : iki ayaklı "ARSA" panosu (beyaz pano, kırmızı başlık)
#   arsa_kazigi    : köşe sınır kazığı (beton, turuncu tepe)
import bpy, math, os, bmesh
from mathutils import Vector, Matrix

OUT = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "v086")
os.makedirs(OUT, exist_ok=True)

SC_NAME = "HIRT_v086"
if SC_NAME in bpy.data.scenes:
    old = bpy.data.scenes[SC_NAME]
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.scenes.remove(old)
SC = bpy.data.scenes.new(SC_NAME)
bpy.context.window.scene = SC

def G(x, y, z):
    return Vector((x, -z, y))

_mats = {}  # v086
def M(name, col, rough=0.5, metal=0.0, emit=0.0, alpha=1.0):
    if name in _mats:
        return _mats[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = (*col, 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit > 0:
        b.inputs["Emission Color"].default_value = (*col, 1.0)
        b.inputs["Emission Strength"].default_value = emit
    if alpha < 1.0:
        b.inputs["Alpha"].default_value = alpha
        try:
            m.surface_render_method = 'BLENDED'
        except Exception:
            pass
    m.diffuse_color = (*col, alpha)
    _mats[name] = m
    return m

ANTRASIT = M("km_antrasit", (0.17, 0.18, 0.2), 0.45, 0.6)
GRI = M("km_gri", (0.55, 0.56, 0.58), 0.5, 0.5)
BETON = M("km_beton", (0.66, 0.65, 0.62), 0.95)
AHSAP = M("km_ahsap", (0.55, 0.36, 0.2), 0.6)
LED = M("km_led", (1.0, 0.92, 0.75), 0.2, emit=5.0)
KIRMIZI = M("km_kirmizi", (0.78, 0.07, 0.06), 0.4)
BEYAZ = M("km_beyaz", (0.95, 0.95, 0.94), 0.4)
MAVI = M("km_mavi", (0.1, 0.3, 0.65), 0.45)
SARI = M("km_sari", (0.98, 0.78, 0.08), 0.4)
TURUNCU = M("km_turuncu", (1.0, 0.45, 0.05), 0.45)
CAM = M("km_cam", (0.75, 0.85, 0.9), 0.05, alpha=0.3)
REKLAM = M("km_reklam", (0.95, 0.95, 0.9), 0.3, emit=0.8)
DOKUM = M("km_dokum", (0.12, 0.12, 0.13), 0.6, 0.7)

def coll_new(name):
    c = bpy.data.collections.new(name); SC.collection.children.link(c); return c

def _obj(coll, verts, faces, mat):
    me = bpy.data.meshes.new("m"); me.from_pydata(verts, [], faces); me.update()
    o = bpy.data.objects.new("o", me); coll.objects.link(o); o.data.materials.append(mat)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    return o

def box(coll, mat, c, s, yaw=0.0, pitch=0.0, roll=0.0, bevel=0.0):
    hx, hy, hz = s[0] / 2, s[1] / 2, s[2] / 2
    rot = Matrix.Rotation(yaw, 3, 'Y') @ Matrix.Rotation(pitch, 3, 'X') @ Matrix.Rotation(roll, 3, 'Z')
    vs = []
    for i in range(8):
        v = rot @ Vector((hx if i & 4 else -hx, hy if i & 2 else -hy, hz if i & 1 else -hz)) + Vector(c)
        vs.append(G(v.x, v.y, v.z))
    o = _obj(coll, vs, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], mat)
    if bevel > 0:
        md = o.modifiers.new("bv", 'BEVEL'); md.width = bevel; md.segments = 1
    return o

def cyl(coll, mat, c, r, h, seg=10, r2=None, axis='Y', yaw=0.0, smooth=True):
    rr2 = r if r2 is None else r2
    vs = [(math.cos(2 * math.pi * k / seg) * r, -h / 2, math.sin(2 * math.pi * k / seg) * r) for k in range(seg)]
    vs += [(math.cos(2 * math.pi * k / seg) * rr2, h / 2, math.sin(2 * math.pi * k / seg) * rr2) for k in range(seg)]
    rot = {'X': Matrix.Rotation(math.pi / 2, 3, 'Z'), 'Z': Matrix.Rotation(math.pi / 2, 3, 'X')}.get(axis, Matrix.Identity(3))
    rot = Matrix.Rotation(yaw, 3, 'Y') @ rot
    bv = []
    for v in vs:
        g = rot @ Vector(v) + Vector(c); bv.append(G(g.x, g.y, g.z))
    faces = [(k, (k + 1) % seg, seg + (k + 1) % seg, seg + k) for k in range(seg)] + [tuple(range(seg))]
    if rr2 > 0.0005:
        faces.append(tuple(range(seg, 2 * seg)))
    o = _obj(coll, bv, faces, mat)
    if smooth:
        for p in o.data.polygons:
            p.use_smooth = len(p.vertices) == 4
    return o

def tube(coll, mat, pts, r=0.03, res=1):
    cu = bpy.data.curves.new("b", 'CURVE'); cu.dimensions = '3D'
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        b = G(*p); sp.points[i].co = (b.x, b.y, b.z, 1)
    cu.bevel_depth = r; cu.bevel_resolution = res
    tmp = bpy.data.objects.new("t", cu); coll.objects.link(tmp)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(tmp, do_unlink=True)
    o = bpy.data.objects.new("t", me); coll.objects.link(o); o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

STATS = {}
def export(coll, name):
    bpy.context.view_layer.update()
    for o in SC.objects:
        o.select_set(False)
    objs = list(coll.objects)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), use_selection=True, use_active_scene=True,
                              export_apply=True, export_format='GLB', export_yup=True)
    dg = bpy.context.evaluated_depsgraph_get(); tri = 0
    for o in objs:
        me = o.evaluated_get(dg).to_mesh(); tri += sum(len(p.vertices) - 2 for p in me.polygons); o.evaluated_get(dg).to_mesh_clear()
    STATS[name] = tri
    for o in objs:
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(coll)


# =====================================================================================================
# HIRT v0.86.0 — Blender modelleri
#   Çakallar aksesuarları (kafa/gövde eklemine bağlanır, Godot'ta renklendirilir):
#     cakal_bere   : örgü bere (katlanmış ribanalı kenar, örgü dokulu kubbe) + altından taşan dağınık saç tutamları
#     cakal_sakal  : gür, dağınık tam sakal + bıyık (çene hattı boyunca tutamlar)
#     cakal_atki   : boyna iki tur sarılı atkı/eşarf + önden sarkan iki uç (saçaklı)
#   Sahilkent girişi (Godot ekseni; köken yol ortası, yol yönü +z, genişlik x):
#     sahilkent_kapi   : iki kuleli anıtsal kemer kapı (traverten, bronz detay, LED şeritler, fener)
#     polis_kulubesi   : kontrol noktası kulübesi (beyaz-lacivert, camlı, tepe lambası)
#     bariyer          : sarı-siyah gövde + kırmızı-beyaz kol (açık, kalkık)
#     trafik_konisi    : reflektif bantlı koni
#     kasis            : sarı-siyah hız kesici
# =====================================================================================================
import random
random.seed(86)

BERE = M("bere", (0.17, 0.24, 0.13), 0.95)
SAC = M("sac", (0.07, 0.05, 0.04), 0.8)
ATKI = M("atki", (0.2, 0.33, 0.17), 0.9)
ATKI2 = M("atki_bant", (0.12, 0.2, 0.1), 0.9)

def lathe(coll, mat, prof, seg=32, ripple=None, sx=1.0, sz=1.0, c=(0, 0, 0)):
    """prof: [(r, y)], ripple(i_row, th) -> radius çarpanı"""
    vs = []
    for i, (r, y) in enumerate(prof):
        for k in range(seg):
            th = 2 * math.pi * k / seg
            rr = r * (ripple(i, th) if ripple else 1.0)
            vs.append(G(c[0] + math.cos(th) * rr * sx, c[1] + y, c[2] + math.sin(th) * rr * sz))
    faces = []
    for i in range(len(prof) - 1):
        for k in range(seg):
            a = i * seg + k; b = i * seg + (k + 1) % seg
            faces.append((a, b, b + seg, a + seg))
    o = _obj(coll, vs, faces, mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def blob(coll, mat, c, s, rot=(0, 0, 0), sub=2):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
    R = Matrix.Rotation(rot[1], 3, 'Y') @ Matrix.Rotation(rot[0], 3, 'X') @ Matrix.Rotation(rot[2], 3, 'Z')
    for v in bm.verts:
        q = R @ Vector((v.co.x * s[0], v.co.y * s[1], v.co.z * s[2])) + Vector(c)
        v.co = G(q.x, q.y, q.z)
    me = bpy.data.meshes.new("b"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("b", me); coll.objects.link(o); o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def strand(coll, mat, root, d, ln, w=0.012, bend=(0, -0.02, 0)):
    """saç tutamı: kökten uca incelen 4 kenarlı koni, hafif kıvrık"""
    d = Vector(d).normalized()
    side = d.cross(Vector((0, 1, 0)))
    if side.length < 0.1:
        side = Vector((1, 0, 0))
    side.normalize(); up = side.cross(d).normalized()
    vs = []; faces = []
    n = 4
    for j in range(n + 1):
        t = j / n
        cen = Vector(root) + d * ln * t + Vector(bend) * t * t
        ww = w * (1.0 - t * 0.92)
        for k in range(4):
            a = k * math.pi / 2
            q = cen + side * math.cos(a) * ww + up * math.sin(a) * ww * 0.6
            vs.append(G(q.x, q.y, q.z))
    for j in range(n):
        for k in range(4):
            a = j * 4 + k; b = j * 4 + (k + 1) % 4
            faces.append((a, b, b + 4, a + 4))
    faces.append((0, 3, 2, 1))
    o = _obj(coll, vs, faces, mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

# ------------------------------------------------------------------ örgü bere + dağınık saç (kafa uzayı: köken kafa eklemi)
def bere():
    c = coll_new("bere")
    base = (0.0, 0.158, -0.012)
    prof = [(0.117, 0.0), (0.1215, 0.006), (0.123, 0.03), (0.1225, 0.052), (0.118, 0.06),      # katlı ribana kenar
            (0.1135, 0.062), (0.1155, 0.085), (0.112, 0.11), (0.102, 0.135), (0.085, 0.156),
            (0.062, 0.172), (0.036, 0.182), (0.012, 0.187), (0.0, 0.188)]
    def rip(i, th):
        if i <= 4:
            return 1.0 + 0.022 * (1 if math.cos(th * 28) > 0 else -0.4)       # ribana: dikey fitiller
        return 1.0 + 0.008 * math.cos(th * 56) + 0.004 * math.sin(th * 7)       # örgü + hafif bol
    lathe(c, BERE, prof, 56, rip, 0.94, 1.04, base)   # geriye yatık giyiliş Godot'ta (kafa eklemine eğimle takılır)
    # dağınık saç: berenin altından ense ve kulak üstlerinden taşan tutamlar, alında birkaç perçem
    for k in range(26):
        th = math.radians(random.uniform(95, 265))     # arka yarım (−z yönü ağırlıklı)
        r = 0.112
        root = (math.cos(th) * r * 0.94, 0.158 + random.uniform(-0.004, 0.01), -0.012 + math.sin(th) * r * 1.04)
        out = Vector((math.cos(th), 0, math.sin(th)))
        d = out * random.uniform(0.35, 0.8) + Vector((0, -1.0, 0)) + Vector((random.uniform(-0.3, 0.3), 0, random.uniform(-0.3, 0.3)))
        strand(c, SAC, root, d, random.uniform(0.035, 0.07), random.uniform(0.009, 0.014), (random.uniform(-0.01, 0.01), 0.0, -0.01))
    for sxx in (-1, 1):
        for k in range(4):
            root = (sxx * 0.108, 0.155 - k * 0.006, 0.02 - k * 0.022)
            strand(c, SAC, root, (sxx * 0.5, -1.0, random.uniform(-0.3, 0.2)), random.uniform(0.03, 0.05), 0.011)
    for k in range(5):
        x = random.uniform(-0.06, 0.06)
        strand(c, SAC, (x, 0.162, 0.1), (random.uniform(-0.4, 0.4), -1.0, 0.35), random.uniform(0.03, 0.05), 0.012)
    export(c, "cakal_bere")

# ------------------------------------------------------------------ gür, dağınık sakal + bıyık (kafa uzayı)
def sakal():
    c = coll_new("sakal")
    # çene hattı: kulaktan kulağa yay (ön yüzde), aşağı doğru kalınlaşan tutam kümeleri
    for k in range(23):
        a = math.radians(-100 + k * (200 / 22))      # 0 = tam ön
        fx = math.sin(a); fz = math.cos(a)
        low = math.cos(a) ** 2                        # öne yaklaştıkça daha aşağı sarkar
        y = 0.075 - 0.045 * low
        r = 0.088 - 0.006 * low
        cen = (fx * r * 0.93, y, 0.022 + fz * r * 0.95)
        blob(c, SAC, cen, (0.024, 0.03 + 0.018 * low, 0.02), (random.uniform(-0.3, 0.3), a, random.uniform(-0.4, 0.4)), 1)
        # aşağı sarkan dağınık uçlar
        if abs(a) < math.radians(70):
            strand(c, SAC, (cen[0], cen[1] - 0.01, cen[2]), (fx * 0.2 + random.uniform(-0.2, 0.2), -1.0, 0.35), random.uniform(0.025, 0.045), 0.012)
    # çene altı dolgusu
    blob(c, SAC, (0, 0.03, 0.06), (0.06, 0.03, 0.045), (0.3, 0, 0), 2)
    # bıyık: iki yana kıvrık
    for sxx in (-1, 1):
        blob(c, SAC, (sxx * 0.016, 0.073, 0.1), (0.022, 0.009, 0.012), (0, 0, sxx * 0.25), 1)
        strand(c, SAC, (sxx * 0.03, 0.07, 0.096), (sxx * 0.5, -1.0, 0.1), 0.028, 0.008)
    export(c, "cakal_sakal")

# ------------------------------------------------------------------ atkı / eşarf (gövde uzayı: köken gövde eklemi, boyun y≈0.56)
def atki():
    c = coll_new("atki")
    def loop(y, tilt, rr, thick):
        prof = []
        seg = 40
        vs = []; faces = []
        ring = 10
        for k in range(seg):
            th = 2 * math.pi * k / seg
            cx = math.cos(th) * rr * 1.0
            cz = math.sin(th) * rr * 0.92
            cy = y - tilt * math.sin(th)              # önde (+z) biraz aşağı
            for j in range(ring):
                ph = 2 * math.pi * j / ring
                rad = Vector((math.cos(th), 0, math.sin(th)))
                q = Vector((cx, cy, cz)) + rad * math.cos(ph) * thick * 0.8 + Vector((0, 1, 0)) * math.sin(ph) * thick * 1.25
                q += rad * 0.004 * math.sin(th * 9 + j)      # kumaş kırışığı
                vs.append(G(q.x, q.y, q.z))
        for k in range(seg):
            for j in range(ring):
                a = k * ring + j; b = k * ring + (j + 1) % ring
                a2 = ((k + 1) % seg) * ring + j; b2 = ((k + 1) % seg) * ring + (j + 1) % ring
                faces.append((a, b, b2, a2))
        o = _obj(c, vs, faces, ATKI)
        for p in o.data.polygons:
            p.use_smooth = True
    loop(0.505, 0.02, 0.098, 0.03)
    loop(0.555, 0.015, 0.088, 0.028)
    # düğüm + sarkan iki uç (sol göğüs önü), uçlarda koyu bant ve saçak
    blob(c, ATKI, (-0.045, 0.49, 0.105), (0.04, 0.035, 0.03), (0.2, 0.3, 0.2), 2)
    for (x0, ln, sw) in ((-0.06, 0.26, 0.0), (-0.025, 0.2, 0.05)):
        top = Vector((x0, 0.47, 0.115)); bot = Vector((x0 - 0.02 + sw * 0.3, 0.47 - ln, 0.15 + sw * 0.1))
        n = 6; vs = []; faces = []
        for j in range(n + 1):
            t = j / n
            p = top.lerp(bot, t) + Vector((0, 0, 0.012 * math.sin(t * math.pi)))
            for (dx, dz) in ((-0.032, -0.008), (0.032, -0.008), (0.032, 0.008), (-0.032, 0.008)):
                q = p + Vector((dx, 0, dz))
                vs.append(G(q.x, q.y, q.z))
        for j in range(n):
            for k in range(4):
                a = j * 4 + k; b = j * 4 + (k + 1) % 4
                faces.append((a, b, b + 4, a + 4))
        faces.append((0, 3, 2, 1)); faces.append((n * 4, n * 4 + 1, n * 4 + 2, n * 4 + 3))
        _obj(c, vs, faces, ATKI)
        box(c, ATKI2, (bot.x, bot.y + 0.035, bot.z), (0.068, 0.02, 0.02))
        for f in range(6):
            fx = bot.x - 0.027 + f * 0.011
            box(c, ATKI2, (fx, bot.y - 0.018, bot.z), (0.004, 0.035, 0.004))
    export(c, "cakal_atki")

# ------------------------------------------------------------------ SAHİLKENT anıtsal giriş kapısı
TRAV = M("sk_traverten", (0.86, 0.8, 0.68), 0.75)
TRAV2 = M("sk_traverten_koyu", (0.62, 0.55, 0.45), 0.8)
BRONZ = M("sk_bronz", (0.72, 0.5, 0.24), 0.35, 0.85)
LACI = M("sk_lacivert", (0.06, 0.12, 0.28), 0.4, 0.2)
LEDB = M("sk_led", (1.0, 0.9, 0.65), 0.2, emit=6.0)
CAMK = M("sk_cam", (0.55, 0.7, 0.8), 0.05, alpha=0.4)

def kule(c, x):
    # kaide
    box(c, TRAV2, (x, 0.6, 0), (4.2, 1.2, 4.2), bevel=0.05)
    box(c, TRAV, (x, 1.35, 0), (3.8, 0.3, 3.8), bevel=0.04)
    # gövde (yivli pilastrlar)
    box(c, TRAV, (x, 7.5, 0), (3.2, 12.0, 3.2), bevel=0.04)
    for sx in (-1, 1):
        for sz in (-1, 1):
            box(c, TRAV2, (x + sx * 1.55, 7.5, sz * 1.55), (0.5, 12.0, 0.5), bevel=0.03)
    for s in (-1, 1):
        # her yüzde uzun dar pencere (camlı) + bronz çerçeve
        box(c, CAMK, (x, 8.6, s * 1.61), (0.7, 4.2, 0.05))
        box(c, BRONZ, (x, 10.8, s * 1.63), (0.95, 0.12, 0.08))
        box(c, BRONZ, (x, 6.4, s * 1.63), (0.95, 0.12, 0.08))
        # LED dikey şerit
        box(c, LEDB, (x + s * 1.31, 7.5, 1.62), (0.06, 10.5, 0.03))
        box(c, LEDB, (x + s * 1.31, 7.5, -1.62), (0.06, 10.5, 0.03))
    # kat kornişleri
    for y in (4.0, 13.4):
        box(c, TRAV2, (x, y, 0), (3.7, 0.35, 3.7), bevel=0.04)
    # taç: kademeli başlık + kubbe + bronz alem
    box(c, TRAV, (x, 14.1, 0), (3.3, 1.0, 3.3), bevel=0.04)
    box(c, BRONZ, (x, 14.7, 0), (3.5, 0.18, 3.5))
    lathe(c, BRONZ, [(1.45, 0.0), (1.42, 0.35), (1.25, 0.8), (0.95, 1.2), (0.55, 1.5), (0.2, 1.68), (0.0, 1.72)], 24, None, 1, 1, (x, 14.8, 0))
    cyl(c, BRONZ, (x, 17.0, 0), 0.05, 1.1, 8)
    lathe(c, BRONZ, [(0.0, 0.0), (0.16, 0.05), (0.2, 0.18), (0.12, 0.32), (0.0, 0.42)], 12, None, 1, 1, (x, 17.5, 0))
    # tuğla kemerli yaya geçidi (kule tabanında yanlara)
    for s in (-1, 1):
        box(c, TRAV2, (x, 2.2, s * 1.62), (1.6, 0.25, 0.08))

def kemer(c, half, y0, rise, depth, thick, mat, nseg=24):
    """yarım elips kemer: alt yüzey y0 + rise*sin; voussoir taşları"""
    for k in range(nseg):
        a0 = math.pi * k / nseg; a1 = math.pi * (k + 1) / nseg
        p0 = Vector((-math.cos(a0) * half, y0 + math.sin(a0) * rise, 0))
        p1 = Vector((-math.cos(a1) * half, y0 + math.sin(a1) * rise, 0))
        m = (p0 + p1) * 0.5; d = p1 - p0
        ang = math.atan2(d.y, d.x)
        n = Vector((-math.sin(ang), math.cos(ang), 0))
        cc = m + n * thick * 0.5
        box(c, mat if k % 2 == 0 else TRAV2, (cc.x, cc.y, 0), (d.length + 0.02, thick, depth), roll=ang)

def kapi():
    c = coll_new("kapi")
    W = 11.5     # kule ekseni yol ortasından
    for s in (-1, 1):
        kule(c, s * W)
    # ana kemer + üst kiriş (attika)
    kemer(c, W - 1.6, 7.0, 3.2, 2.6, 0.9, TRAV)
    box(c, TRAV, (0, 11.9, 0), (2 * W - 3.0, 2.6, 2.8), bevel=0.05)
    box(c, TRAV2, (0, 10.5, 0), (2 * W - 3.0, 0.3, 3.0))
    box(c, TRAV2, (0, 13.3, 0), (2 * W - 2.6, 0.35, 3.1), bevel=0.04)
    # kemer üstü ile kiriş arası dolgu (köşe üçgenleri — kademeli)
    for s in (-1, 1):
        for k in range(4):
            box(c, TRAV, (s * (W - 2.2 - k * 1.0), 9.2 - k * 0.15, 0), (1.0, 2.2 - k * 0.55, 2.6))
    # isim panosu (iki yüz) + bronz çerçeve + LED alt şerit
    for s in (-1, 1):
        box(c, LACI, (0, 11.9, s * 1.42), (10.5, 1.7, 0.06))
        box(c, BRONZ, (0, 12.83, s * 1.45), (10.9, 0.12, 0.08))
        box(c, BRONZ, (0, 10.97, s * 1.45), (10.9, 0.12, 0.08))
        box(c, BRONZ, (-5.4, 11.9, s * 1.45), (0.12, 1.98, 0.08))
        box(c, BRONZ, (5.4, 11.9, s * 1.45), (0.12, 1.98, 0.08))
        box(c, LEDB, (0, 10.6, s * 1.52), (2 * W - 3.4, 0.07, 0.03))
        # kilit taşı (kemer tepesinde) + arma madalyonu
        box(c, BRONZ, (0, 10.2, s * 1.33), (0.9, 0.9, 0.1))
        cyl(c, LEDB, (0, 10.2, s * 1.39), 0.28, 0.03, 16, axis='Z')
    # tepe korkuluğu (balüstrat)
    for k in range(21):
        x = -9.0 + k * 0.9
        cyl(c, TRAV, (x, 13.85, 0.0), 0.11, 0.7, 8, r2=0.08)
    box(c, TRAV2, (0, 14.25, 0), (19.0, 0.18, 0.5))
    # kemer altı asma fenerler
    for x in (-4.0, 4.0):
        cyl(c, BRONZ, (x, 9.6, 0), 0.02, 1.2, 6)
        box(c, BRONZ, (x, 8.95, 0), (0.45, 0.08, 0.45))
        box(c, LEDB, (x, 8.65, 0), (0.32, 0.5, 0.32))
        box(c, BRONZ, (x, 8.36, 0), (0.42, 0.08, 0.42))
    # yol kenarı alçak saksılar (kapı önü-arkası)
    for s in (-1, 1):
        for sz in (-1, 1):
            box(c, TRAV2, (s * (W - 3.2), 0.4, sz * 3.4), (1.6, 0.8, 1.0), bevel=0.04)
    export(c, "sahilkent_kapi")

def kulube():
    c = coll_new("kulube")
    BYZ = M("sk_beyaz", (0.93, 0.94, 0.95), 0.4)
    PLV = M("sk_polis_mavi", (0.05, 0.18, 0.5), 0.35)
    KRM = M("sk_kirmizi_led", (1.0, 0.1, 0.08), 0.2, emit=5.0)
    MVL = M("sk_mavi_led", (0.15, 0.35, 1.0), 0.2, emit=5.0)
    GRI = M("sk_gri", (0.3, 0.31, 0.33), 0.5, 0.5)
    box(c, GRI, (0, 0.1, 0), (2.8, 0.2, 2.6))
    # köşe dikmeleri + alt duvar (bel hizası) + üst bant
    for sx in (-1, 1):
        for sz in (-1, 1):
            box(c, BYZ, (sx * 1.18, 1.45, sz * 1.08), (0.16, 2.5, 0.16))
    for (cx, cz, wx, wz) in ((0, 1.08, 2.36, 0.1), (0, -1.08, 2.36, 0.1), (1.18, 0, 0.1, 2.0), (-1.18, 0, 0.1, 2.0)):
        box(c, BYZ, (cx, 0.6, cz), (wx, 0.8, wz))
        box(c, PLV, (cx, 1.05, cz), (wx + 0.01, 0.12, wz + 0.01))
        box(c, CAMK, (cx, 1.75, cz), (wx * 0.98, 1.2, wz * 0.5))
        box(c, BYZ, (cx, 2.5, cz), (wx, 0.3, wz))
    # kapı boşluğu yan yüzde (yol tarafı +x) — cam yerine koyu kapı paneli
    box(c, M("sk_kapi", (0.2, 0.22, 0.25), 0.5, 0.3), (1.2, 1.2, 0.35), (0.06, 2.1, 0.8))
    # çatı: taşmalı, lacivert kenar
    box(c, BYZ, (0, 2.78, 0), (3.2, 0.2, 3.0), bevel=0.03)
    box(c, PLV, (0, 2.92, 0), (3.25, 0.1, 3.05))
    # tepe lambası (tepe çubuğu): kırmızı-mavi
    box(c, GRI, (0, 3.05, 0), (1.1, 0.1, 0.3))
    box(c, KRM, (-0.3, 3.16, 0), (0.45, 0.14, 0.26))
    box(c, MVL, (0.3, 3.16, 0), (0.45, 0.14, 0.26))
    # içeride tezgâh + ekran
    box(c, GRI, (0, 0.95, -0.8), (2.0, 0.08, 0.5))
    box(c, M("sk_ekran", (0.3, 0.6, 0.9), 0.2, emit=1.5), (0.4, 1.25, -0.9), (0.5, 0.32, 0.03))
    export(c, "polis_kulubesi")

def bariyer():
    c = coll_new("bariyer")
    SAR = M("sk_sari", (0.98, 0.78, 0.05), 0.45)
    SYH = M("sk_siyah", (0.05, 0.05, 0.06), 0.5)
    KR = M("sk_kirmizi", (0.85, 0.07, 0.06), 0.4)
    BY = M("sk_beyaz_r", (0.96, 0.96, 0.96), 0.35)
    box(c, SAR, (0, 0.55, 0), (0.45, 1.1, 0.45), bevel=0.02)
    for k in range(3):
        box(c, SYH, (0, 0.25 + k * 0.32, 0), (0.46, 0.1, 0.46))
    box(c, SYH, (0, 1.12, 0), (0.5, 0.06, 0.5))
    # açık (kalkık ~82°) kol: menteşe gövde üstünde; kol +x yönüne uzanırdı, kalkınca yukarı
    ang = math.radians(82)
    L = 4.6; n = 8
    for k in range(n):
        t = (k + 0.5) / n
        x = math.cos(ang) * L * t + 0.1
        y = 1.15 + math.sin(ang) * L * t
        box(c, KR if k % 2 == 0 else BY, (x, y, 0), (L / n + 0.005, 0.11, 0.07), roll=ang)
    cyl(c, SYH, (0, 1.15, 0), 0.09, 0.3, 12, axis='Z')
    export(c, "bariyer")

def koni():
    c = coll_new("koni")
    TR = M("sk_turuncu", (1.0, 0.38, 0.04), 0.45)
    RB = M("sk_reflektor", (0.95, 0.95, 0.95), 0.15)
    box(c, M("sk_siyah", (0.05, 0.05, 0.06), 0.5), (0, 0.02, 0), (0.42, 0.04, 0.42), bevel=0.02)
    lathe(c, TR, [(0.17, 0.04), (0.15, 0.2), (0.105, 0.42), (0.06, 0.65), (0.035, 0.75), (0.0, 0.76)], 16)
    lathe(c, RB, [(0.137, 0.26), (0.122, 0.34)], 16, None, 1.03, 1.03)
    lathe(c, RB, [(0.098, 0.45), (0.084, 0.52)], 16, None, 1.03, 1.03)
    export(c, "trafik_konisi")

def kasis():
    c = coll_new("kasis")
    SAR = M("sk_sari", (0.98, 0.78, 0.05), 0.45)
    SYH = M("sk_siyah", (0.05, 0.05, 0.06), 0.5)
    n = 10
    for k in range(n):
        x = -2.25 + (k + 0.5) * 0.45
        box(c, SAR if k % 2 == 0 else SYH, (x, 0.035, 0), (0.45, 0.07, 0.5), bevel=0.03)
        box(c, SAR if k % 2 == 0 else SYH, (x, 0.02, 0.3), (0.45, 0.04, 0.12), pitch=-0.2)
        box(c, SAR if k % 2 == 0 else SYH, (x, 0.02, -0.3), (0.45, 0.04, 0.12), pitch=0.2)
    export(c, "kasis")

for fn in (bere, sakal, atki, kapi, kulube, bariyer, koni, kasis):
    fn()
result = {"stats": STATS, "out": OUT}
