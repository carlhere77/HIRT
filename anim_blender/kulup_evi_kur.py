# HIRT v0.82.0 — Kulüp evi (bina kabuğu + iç donanım) ve yeni yedek kulübesi (Blender 5.x)
# Koordinatlar Godot yerel ekseninde yazılır (x sağ, y yukarı, z kapı yönü = ön); G() Blender'a çevirir:
#   Blender (x, -z, y). glTF dışa aktarımı (+Y yukarı) bunu tekrar Godot eksenine döndürür.
# Malzeme adları "ke_" ile başlar; "ke_renk" ve "ke_renk2" Godot'ta kulübün iki rengine boyanır,
# yedek kulübesinde koltuk malzemesi eski sürümle uyumlu "y_koltuk".
# Ev ölçüleri (ClubHouse.gd ile aynı): yarı genişlik 9, yarı derinlik 6,5, koridor ±1,1, zemin üstü y=0,2.
import bpy, math, os, bmesh
from mathutils import Vector, Matrix

OUT = r"C:\Users\muham\OneDrive\Desktop\HIRT-v0.24.3-Yeni\anim_blender\kulup_evi"
os.makedirs(OUT, exist_ok=True)

SC_NAME = "HIRT_KulupEvi"
if SC_NAME in bpy.data.scenes:
    old = bpy.data.scenes[SC_NAME]
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.scenes.remove(old)
SC = bpy.data.scenes.new(SC_NAME)
bpy.context.window.scene = SC
SC.render.engine = 'BLENDER_EEVEE'
SC.view_settings.view_transform = 'Standard'
for m in list(bpy.data.materials):
    if m.name.startswith("ke_") and m.users == 0:
        bpy.data.materials.remove(m)

def G(x, y, z):
    return Vector((x, -z, y))

_mats = {}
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

# ---------------------------------------------------------------- malzemeler
RENK = M("ke_renk", (0.8, 0.8, 0.8), 0.45)
RENK2 = M("ke_renk2", (0.95, 0.95, 0.95), 0.45)
SIVA = M("ke_siva", (0.9, 0.87, 0.8), 0.92)
TAS = M("ke_tas", (0.52, 0.49, 0.45), 0.85)
TAS_ACIK = M("ke_tas_acik", (0.78, 0.76, 0.72), 0.7)
IC = M("ke_ic_duvar", (0.95, 0.94, 0.91), 0.9)
TAVAN = M("ke_tavan", (0.97, 0.97, 0.96), 0.9)
PANEL = M("ke_isik", (1.0, 0.97, 0.9), 0.3, emit=3.0)
CATI = M("ke_cati", (0.3, 0.3, 0.31), 0.95)
BETON = M("ke_beton", (0.62, 0.61, 0.58), 0.95)
DOGRAMA = M("ke_dograma", (0.17, 0.18, 0.2), 0.4, 0.5)
CAM = M("ke_cam", (0.7, 0.82, 0.9), 0.04, 0.0, alpha=0.28)
CELIK = M("ke_celik", (0.72, 0.73, 0.75), 0.28, 0.9)
KROM = M("ke_krom", (0.88, 0.89, 0.9), 0.08, 1.0)
KOYU = M("ke_koyu", (0.08, 0.08, 0.09), 0.55)
SIYAH_PL = M("ke_plastik", (0.05, 0.05, 0.06), 0.4)
AHSAP = M("ke_ahsap", (0.5, 0.33, 0.19), 0.55)
CEVIZ = M("ke_ceviz", (0.3, 0.18, 0.1), 0.35)
MESE = M("ke_mese", (0.68, 0.52, 0.34), 0.5)
DERI = M("ke_deri", (0.2, 0.11, 0.06), 0.4)
DERI_SIYAH = M("ke_deri_siyah", (0.06, 0.06, 0.06), 0.35)
BEYAZ = M("ke_beyaz", (0.96, 0.96, 0.95), 0.35)
SERAMIK = M("ke_seramik", (0.86, 0.83, 0.77), 0.25)
KAYMAZ = M("ke_kaymaz", (0.55, 0.6, 0.64), 0.75)
KORIDOR = M("ke_koridor", (0.3, 0.31, 0.33), 0.5)
HALI = M("ke_hali", (0.2, 0.24, 0.3), 1.0)
PARKE = M("ke_parke", (0.62, 0.45, 0.28), 0.45)
FAYANS = M("ke_fayans", (0.82, 0.9, 0.93), 0.15)
MERMER = M("ke_mermer", (0.88, 0.87, 0.84), 0.15)
ALTIN = M("ke_altin", (0.95, 0.75, 0.25), 0.18, 1.0)
GUMUS = M("ke_gumus", (0.85, 0.86, 0.88), 0.15, 1.0)
BRONZ = M("ke_bronz", (0.7, 0.45, 0.22), 0.25, 1.0)
CIM = M("ke_cim_tahta", (0.18, 0.5, 0.24), 0.8)
CIZGI = M("ke_cizgi", (0.98, 0.98, 0.98), 0.6)
KIRMIZI = M("ke_kirmizi", (0.8, 0.08, 0.08), 0.45)
MAVI = M("ke_mavi", (0.1, 0.25, 0.75), 0.45)
SARI = M("ke_sari", (0.98, 0.8, 0.1), 0.45)
TURUNCU = M("ke_turuncu", (1.0, 0.45, 0.05), 0.55)
EKRAN = M("ke_ekran", (0.08, 0.18, 0.12), 0.1, emit=0.8)
LED = M("ke_led", (1.0, 1.0, 0.95), 0.2, emit=4.0)
YESIL = M("ke_bitki", (0.16, 0.42, 0.16), 0.8)
TOPRAK = M("ke_toprak", (0.25, 0.17, 0.1), 1.0)
CAY = M("ke_cay", (0.55, 0.15, 0.05), 0.05, alpha=0.75)
KUMAS = M("ke_kumas", (0.25, 0.28, 0.32), 0.95)

# ---------------------------------------------------------------- yardımcılar
def new_coll(name):
    c = bpy.data.collections.new(name)
    SC.collection.children.link(c)
    return c

def _link(o, coll):
    for c in o.users_collection:
        c.objects.unlink(o)
    coll.objects.link(o)

def _mesh_obj(coll, name, verts, faces, mat):
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    o = bpy.data.objects.new(name, me)
    coll.objects.link(o)
    o.data.materials.append(mat)
    return o

def box(coll, mat, c, s, yaw=0.0, bevel=0.0, pitch=0.0, roll=0.0):
    """c: Godot merkez, s: Godot boyut (x, y, z). yaw: Godot Y ekseni etrafında; pitch: Godot X; roll: Godot Z."""
    hx, hy, hz = s[0] / 2, s[1] / 2, s[2] / 2
    vs = []
    for i in range(8):
        vs.append(Vector((hx if i & 4 else -hx, hy if i & 2 else -hy, hz if i & 1 else -hz)))
    # Godot yerel → döndür → Blender
    rot = Matrix.Rotation(yaw, 3, 'Y') @ Matrix.Rotation(pitch, 3, 'X') @ Matrix.Rotation(roll, 3, 'Z')
    bv = []
    for v in vs:
        g = rot @ v + Vector(c)
        bv.append(G(g.x, g.y, g.z))
    # yüzler (Godot köşe dizinleri; dışa bakan, Blender sağ el kuralı ayna dönüşümünden sonra düzeltilir)
    faces = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    o = _mesh_obj(coll, "k", bv, faces, mat)
    bm = bmesh.new(); bm.from_mesh(o.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data); bm.free()
    if bevel > 0:
        md = o.modifiers.new("bv", 'BEVEL'); md.width = bevel; md.segments = 2; md.limit_method = 'ANGLE'
    return o

def cyl(coll, mat, c, r, h, seg=20, r2=None, axis='Y', smooth=True, yaw=0.0):
    """Godot ekseninde silindir/koni; axis Godot ekseni (Y dik)."""
    rr2 = r if r2 is None else r2
    vs = []
    for k in range(seg):
        a = 2 * math.pi * k / seg
        vs.append((math.cos(a) * r, -h / 2, math.sin(a) * r))
    for k in range(seg):
        a = 2 * math.pi * k / seg
        vs.append((math.cos(a) * rr2, h / 2, math.sin(a) * rr2))
    if axis == 'X':
        rot = Matrix.Rotation(math.pi / 2, 3, 'Z')
    elif axis == 'Z':
        rot = Matrix.Rotation(math.pi / 2, 3, 'X')
    else:
        rot = Matrix.Identity(3)
    rot = Matrix.Rotation(yaw, 3, 'Y') @ rot
    bv = []
    for v in vs:
        g = rot @ Vector(v) + Vector(c)
        bv.append(G(g.x, g.y, g.z))
    faces = []
    for k in range(seg):
        n = (k + 1) % seg
        faces.append((k, n, seg + n, seg + k))
    faces.append(tuple(range(seg)))
    if rr2 > 0.0005:
        faces.append(tuple(range(seg, 2 * seg)))
    o = _mesh_obj(coll, "c", bv, faces, mat)
    bm = bmesh.new(); bm.from_mesh(o.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data); bm.free()
    if smooth:
        for p in o.data.polygons:
            p.use_smooth = len(p.vertices) == 4
    return o

def sphere(coll, mat, c, r, seg=16, rings=10, sy=1.0):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=r)
    for v in bm.verts:
        v.co.z *= sy
        v.co = G(v.co.x + c[0], v.co.z + c[1], -v.co.y + c[2])
    me = bpy.data.meshes.new("s"); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("s", me); coll.objects.link(o)
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def tube(coll, mat, pts, r=0.025):
    cu = bpy.data.curves.new("boru", 'CURVE'); cu.dimensions = '3D'
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        b = G(*p)
        sp.points[i].co = (b.x, b.y, b.z, 1)
    cu.bevel_depth = r; cu.bevel_resolution = 2
    tmp = bpy.data.objects.new("boru_tmp", cu); coll.objects.link(tmp)
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(dg))
    bpy.data.objects.remove(tmp, do_unlink=True)
    o = bpy.data.objects.new("boru", me); coll.objects.link(o)
    o.data.materials.clear(); o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def export(coll, name):
    bpy.context.view_layer.update()
    for o in SC.objects:
        o.select_set(False)
    objs = [o for o in coll.objects]
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), use_selection=True, use_active_scene=True,
                              export_apply=True, export_format='GLB', export_yup=True)
    tri = 0
    dg = bpy.context.evaluated_depsgraph_get()
    for o in objs:
        me = o.evaluated_get(dg).to_mesh()
        tri += sum(len(p.vertices) - 2 for p in me.polygons)
        o.evaluated_get(dg).to_mesh_clear()
    STATS[name] = tri

STATS = {}

def clear(coll):
    for o in list(coll.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(coll)

# ================================================================== BİNA KABUĞU
HW, HD, CW = 9.0, 6.5, 1.1
FL = 0.2          # bitmiş zemin
WT = 0.24         # dış duvar
IT = 0.12         # iç duvar
TOP = 3.3         # duvar üstü (döşeme altı)
CEIL = 3.05       # asma tavan

def segs(a0, a1, holes):
    """[a0,a1] aralığını açıklıklara göre böl: dolu parçalar + açıklık listesi (merkez, gen, alt, üst)"""
    hs = sorted(holes, key=lambda h: h[0])
    out = []
    a = a0
    for (m, w, lo, hi) in hs:
        if m - w / 2 > a + 0.001:
            out.append((a, m - w / 2))
        a = m + w / 2
    if a1 > a + 0.001:
        out.append((a, a1))
    return out

def ext_wall(coll, axis, fixed, a0, a1, holes, outward):
    """axis 'x': duvar x boyunca uzanır (z sabit). outward: dış yüz yönü (+1/-1)."""
    def B(mat, u0, u1, y0, y1, depth_off, thick):
        um = (u0 + u1) / 2
        if axis == 'x':
            box(coll, mat, (um, (y0 + y1) / 2, fixed + outward * depth_off), (u1 - u0, y1 - y0, thick))
        else:
            box(coll, mat, (fixed + outward * depth_off, (y0 + y1) / 2, um), (thick, y1 - y0, u1 - u0))
    # çekirdek (iç boya)
    for (u0, u1) in segs(a0, a1, holes):
        B(IC, u0, u1, 0.0, TOP, 0.0, WT)
        # dış kaplama: taş süpürgelik + sıva + kulüp renginde bant
        B(TAS, u0, u1, 0.0, 1.0, WT / 2 + 0.02, 0.04)
        B(SIVA, u0, u1, 1.0, 2.72, WT / 2 + 0.012, 0.024)
        B(RENK, u0, u1, 2.72, 2.98, WT / 2 + 0.025, 0.05)
        B(SIVA, u0, u1, 2.98, TOP, WT / 2 + 0.012, 0.024)
    for (m, w, lo, hi) in holes:
        u0, u1 = m - w / 2, m + w / 2
        # pencere altı ve lento
        if lo > 0.01:
            B(IC, u0, u1, 0.0, lo, 0.0, WT)
            B(TAS, u0, u1, 0.0, min(lo, 1.0), WT / 2 + 0.02, 0.04)
            if lo > 1.0:
                B(SIVA, u0, u1, 1.0, lo, WT / 2 + 0.012, 0.024)
            # dış denizlik (taş, çıkıntılı) ve iç denizlik (mermer)
            B(TAS_ACIK, u0 - 0.06, u1 + 0.06, lo - 0.04, lo, WT / 2 + 0.05, 0.12)
            B(MERMER, u0, u1, lo - 0.03, lo, -WT / 2 - 0.02, 0.06)
        B(IC, u0, u1, hi, TOP, 0.0, WT)
        if hi < 2.72:
            B(SIVA, u0, u1, hi, 2.72, WT / 2 + 0.012, 0.024)
        B(RENK, u0, u1, 2.72, 2.98, WT / 2 + 0.025, 0.05)
        B(SIVA, u0, u1, 2.98, TOP, WT / 2 + 0.012, 0.024)
        # lento üstü taş başlık
        B(TAS_ACIK, u0 - 0.05, u1 + 0.05, hi, hi + 0.1, WT / 2 + 0.035, 0.07)
        if lo > 0.01:
            window(coll, axis, fixed, m, w, lo, hi)

def window(coll, axis, fixed, m, w, lo, hi):
    f = 0.06
    def B(mat, u, y, su, sy, depth=0.07):
        if axis == 'x':
            box(coll, mat, (u, y, fixed), (su, sy, depth))
        else:
            box(coll, mat, (fixed, y, u), (depth, sy, su))
    # kasa
    B(DOGRAMA, m, lo + f / 2, w, f)
    B(DOGRAMA, m, hi - f / 2, w, f)
    B(DOGRAMA, m - w / 2 + f / 2, (lo + hi) / 2, f, hi - lo)
    B(DOGRAMA, m + w / 2 - f / 2, (lo + hi) / 2, f, hi - lo)
    # kanatlar: dikey kayıt(lar) + vasistas
    n = 2 if w < 2.2 else 3
    for k in range(1, n):
        B(DOGRAMA, m - w / 2 + w * k / n, (lo + hi) / 2, 0.05, hi - lo, 0.06)
    if hi - lo > 1.2:
        B(DOGRAMA, m, hi - 0.42, w, 0.045, 0.06)
    B(CAM, m, (lo + hi) / 2, w - 0.04, hi - lo - 0.04, 0.012)

def int_wall(coll, axis, fixed, a0, a1, doors):
    holes = [(d, 1.0, 0.0, 2.15) for d in doors]
    for (u0, u1) in segs(a0, a1, holes):
        um = (u0 + u1) / 2
        if axis == 'x':
            box(coll, IC, (um, (FL + CEIL) / 2, fixed), (u1 - u0, CEIL - FL, IT))
        else:
            box(coll, IC, (fixed, (FL + CEIL) / 2, um), (IT, CEIL - FL, u1 - u0))
    for d in doors:
        # lento + ahşap kasa (pervaz iki yüzde) + açık kapı kanadı
        if axis == 'x':
            box(coll, IC, (d, (2.15 + CEIL) / 2, fixed), (1.0, CEIL - 2.15, IT))
        else:
            box(coll, IC, (fixed, (2.15 + CEIL) / 2, d), (IT, CEIL - 2.15, 1.0))
        for side in (-1, 1):
            for ux in (-0.53, 0.53):
                if axis == 'x':
                    box(coll, MESE, (d + ux, FL + 0.98, fixed + side * 0.07), (0.07, 1.96, 0.02))
                else:
                    box(coll, MESE, (fixed + side * 0.07, FL + 0.98, d + ux), (0.02, 1.96, 0.07))
            if axis == 'x':
                box(coll, MESE, (d, 2.19, fixed + side * 0.07), (1.13, 0.07, 0.02))
            else:
                box(coll, MESE, (fixed + side * 0.07, 2.19, d), (0.02, 0.07, 1.13))

def build_shell():
    coll = new_coll("kabuk")
    # temel, zemin kaplamaları
    box(coll, BETON, (0, 0.09, 0), (2 * HW + 0.6, 0.18, 2 * HD + 0.6))
    box(coll, SERAMIK, (-(HW + CW) / 2, FL - 0.01, HD / 2), (HW - CW, 0.02, HD))
    box(coll, KAYMAZ, (-(HW + CW) / 2, FL - 0.01, -HD / 2), (HW - CW, 0.02, HD))
    box(coll, HALI, ((HW + CW) / 2, FL - 0.01, HD / 2), (HW - CW, 0.02, HD))
    box(coll, PARKE, ((HW + CW) / 2, FL - 0.01, -HD / 2), (HW - CW, 0.02, HD))
    box(coll, KORIDOR, (0, FL - 0.01, 0), (2 * CW, 0.02, 2 * HD))
    for sx in (-0.75, 0.75):
        box(coll, RENK, (sx, FL + 0.001, 0), (0.08, 0.02, 2 * HD - 0.4))   # koridorda kulüp renginde şerit
    # dış duvarlar: ön (z=+HD) kapı + iki pencere, arka, yanlar
    ext_wall(coll, 'x', HD, -HW - WT / 2, HW + WT / 2, [(0.0, 1.6, 0.0, 2.6), (-5.0, 3.0, 0.95, 2.5), (5.0, 2.4, 0.95, 2.5)], 1)
    ext_wall(coll, 'x', -HD, -HW - WT / 2, HW + WT / 2, [(-5.2, 3.0, 2.25, 2.75), (5.0, 1.6, 0.95, 2.5)], -1)
    ext_wall(coll, 'z', -HW, -HD + WT / 2, HD - WT / 2, [(3.6, 1.8, 0.95, 2.5), (-2.0, 1.6, 2.0, 2.6)], -1)
    ext_wall(coll, 'z', HW, -HD + WT / 2, HD - WT / 2, [(-1.5, 1.4, 0.95, 2.5), (5.4, 1.0, 1.3, 2.5)], 1)
    # köşe taş pilastrlar
    for sx in (-1, 1):
        for sz in (-1, 1):
            box(coll, TAS, (sx * (HW + 0.02), TOP / 2, sz * (HD + 0.02)), (0.36, TOP, 0.36), bevel=0.01)
    # giriş kapısı: alüminyum kasa, üst camlı vasistas, içe açık iki cam kanat
    box(coll, DOGRAMA, (0, 2.6 - 0.03, HD), (1.6, 0.06, 0.1))
    for sx in (-0.77, 0.77):
        box(coll, DOGRAMA, (sx, 1.3, HD), (0.06, 2.6, 0.1))
    box(coll, DOGRAMA, (0, 2.22, HD), (1.6, 0.05, 0.08))
    box(coll, CAM, (0, 2.41, HD), (1.5, 0.34, 0.012))
    for sx in (-1, 1):
        x = sx * 0.74
        box(coll, DOGRAMA, (x, 1.21, HD - 0.4), (0.05, 2.0, 0.76))
        box(coll, CAM, (x, 1.21, HD - 0.4), (0.012, 1.9, 0.66))
        box(coll, KROM, (x - sx * 0.04, 1.15, HD - 0.68), (0.03, 0.5, 0.03))
    # iç duvarlar (koridor ve odalar)
    int_wall(coll, 'z', -CW, -HD + WT / 2, HD - WT / 2, [3.0, -3.5])
    int_wall(coll, 'z', CW, -HD + WT / 2, HD - WT / 2, [3.0, -4.6, -1.4])
    int_wall(coll, 'x', 0.0, -HW + WT / 2, -CW - IT / 2, [])
    int_wall(coll, 'x', 0.0, CW + IT / 2, HW - WT / 2, [])
    int_wall(coll, 'x', -3.0, CW + IT / 2, HW - WT / 2, [])
    # süpürgelikler (koridor iki yanı)
    for sx in (-1, 1):
        box(coll, KOYU, (sx * (CW - 0.07), FL + 0.05, 0), (0.015, 0.1, 2 * HD - 0.3))
    # asma tavan + ışık panelleri (her oda 2, koridor 3)
    box(coll, TAVAN, (0, CEIL + 0.01, 0), (2 * HW - WT, 0.02, 2 * HD - WT))
    for p in [(-6.6, 3.2), (-3.4, 3.2), (-6.6, -3.2), (-3.4, -3.2), (3.4, 3.2), (6.6, 3.2), (5.0, -1.5), (5.0, -4.8), (0, 4.2), (0, 0), (0, -4.2)]:
        box(coll, PANEL, (p[0], CEIL - 0.006, p[1]), (0.6, 0.012, 0.6))
        box(coll, CELIK, (p[0], CEIL - 0.004, p[1]), (0.64, 0.008, 0.64))
    # çatı döşemesi, parapet, kulüp renginde harpuşta, yağmur oluğu ve iniş boruları
    box(coll, CATI, (0, TOP + 0.1, 0), (2 * HW + 0.5, 0.2, 2 * HD + 0.5))
    for sz in (-1, 1):
        box(coll, SIVA, (0, TOP + 0.4, sz * (HD + 0.2)), (2 * HW + 0.5, 0.4, 0.12))
        box(coll, RENK, (0, TOP + 0.63, sz * (HD + 0.2)), (2 * HW + 0.62, 0.06, 0.22))
    for sx in (-1, 1):
        box(coll, SIVA, (sx * (HW + 0.2), TOP + 0.4, 0), (0.12, 0.4, 2 * HD + 0.5))
        box(coll, RENK, (sx * (HW + 0.2), TOP + 0.63, 0), (0.22, 0.06, 2 * HD + 0.62))
    for (x, z) in [(-HW - 0.05, -HD - 0.32), (HW + 0.05, -HD - 0.32), (-HW - 0.32, HD - 0.4), (HW + 0.32, HD - 0.4)]:
        cyl(coll, CELIK, (x, TOP / 2, z), 0.05, TOP, seg=10)
    # çatı üstü: güneş enerjili su ısıtıcısı (Türkiye klasiği), klima dış üniteleri, havalandırma
    for k, x in enumerate([-5.0, -3.2]):
        box(coll, CELIK, (x, TOP + 0.75, -3.5), (1.0, 0.04, 1.9), pitch=-0.6)
        box(coll, MAVI, (x, TOP + 0.77, -3.5), (0.92, 0.02, 1.8), pitch=-0.6)
        for d in (-0.45, 0.45):
            tube(coll, CELIK, [(x + d, TOP + 0.2, -2.8), (x + d, TOP + 1.25, -4.2)], 0.02)
    cyl(coll, BEYAZ, (-4.1, TOP + 1.35, -4.45), 0.28, 2.3, seg=16, axis='X')
    for x in (-4.9, -3.3):
        box(coll, CELIK, (x, TOP + 0.75, -4.45), (0.06, 0.6, 0.5))
    for x in (2.5, 4.0):
        box(coll, BEYAZ, (x, TOP + 0.5, -4.8), (0.85, 0.6, 0.35), bevel=0.02)
        cyl(coll, KOYU, (x - 0.1, TOP + 0.5, -4.62), 0.2, 0.02, seg=18, axis='Z')
    box(coll, CELIK, (6.0, TOP + 0.45, 2.0), (0.6, 0.5, 0.6), bevel=0.02)
    # giriş saçağı: konsol döşeme, kulüp renginde alın (tabela alanı), çelik kolonlar, gömme spotlar
    box(coll, CATI, (0, 2.95, HD + 1.1), (4.4, 0.16, 2.2))
    box(coll, RENK, (0, 2.82, HD + 2.22), (4.5, 0.42, 0.08))
    box(coll, RENK2, (0, 2.6, HD + 2.23), (4.5, 0.04, 0.085))
    box(coll, RENK, (-2.22, 2.82, HD + 1.1), (0.08, 0.42, 2.2))
    box(coll, RENK, (2.22, 2.82, HD + 1.1), (0.08, 0.42, 2.2))
    for sx in (-1.9, 1.9):
        cyl(coll, DOGRAMA, (sx, 1.43, HD + 1.95), 0.07, 2.87, seg=14)
        cyl(coll, BETON, (sx, 0.05, HD + 1.95), 0.15, 0.1, seg=14)
    for sx in (-1.0, 0.0, 1.0):
        cyl(coll, LED, (sx, 2.865, HD + 1.1), 0.06, 0.01, seg=12)
    # engelli rampası + giriş sahanlığı + paslanmaz korkuluk
    box(coll, TAS_ACIK, (0, 0.1, HD + 0.65), (3.6, 0.2, 1.1))
    ramp = box(coll, TAS_ACIK, (0, 0.05, HD + 2.2), (3.6, 0.1, 2.05), pitch=-math.atan2(0.2, 2.0))
    for sx in (-1.75, 1.75):
        tube(coll, KROM, [(sx, 1.1, HD + 0.2), (sx, 1.1, HD + 1.2), (sx, 0.9, HD + 3.2)], 0.022)
        for z in (HD + 0.3, HD + 1.2, HD + 2.2, HD + 3.1):
            yy = 0.2 if z < HD + 1.2 else 0.2 - (z - HD - 1.2) * 0.1
            tube(coll, KROM, [(sx, yy, z), (sx, 1.1 if z <= HD + 1.2 else 1.1 - (z - HD - 1.2) * 0.1, z)], 0.018)
    # duvar lambaları (kapı iki yanı), dış klima üniteleri (yan duvar), saksılar, bank, çöp kutuları
    for sx in (-1.25, 1.25):
        box(coll, DOGRAMA, (sx, 2.25, HD + WT / 2 + 0.06), (0.14, 0.3, 0.1), bevel=0.01)
        box(coll, LED, (sx, 2.2, HD + WT / 2 + 0.115), (0.1, 0.12, 0.01))
    for z in (-2.6, 1.2):
        box(coll, BEYAZ, (HW + WT / 2 + 0.25, 0.45, z), (0.4, 0.6, 0.85), bevel=0.02)
        cyl(coll, KOYU, (HW + WT / 2 + 0.455, 0.45, z - 0.1), 0.2, 0.012, seg=18, axis='X')
        tube(coll, BEYAZ, [(HW + WT / 2 + 0.1, 0.7, z + 0.3), (HW + WT / 2 + 0.02, 2.2, z + 0.3)], 0.025)
    for sx in (-2.6, 2.6):
        box(coll, BETON, (sx, 0.3, HD + 0.6), (0.6, 0.6, 0.6), bevel=0.02)
        box(coll, TOPRAK, (sx, 0.59, HD + 0.6), (0.52, 0.02, 0.52))
        sphere(coll, YESIL, (sx, 0.95, HD + 0.6), 0.38, seg=10, rings=7, sy=1.1)
    # bank (giriş solunda), çöp kutuları (sağda)
    for x in (-4.0,):
        for k in range(4):
            box(coll, AHSAP, (x, 0.45, HD + 0.85 + k * 0.11), (1.8, 0.035, 0.08), bevel=0.005)
        for k in range(3):
            box(coll, AHSAP, (x, 0.62 + k * 0.12, HD + 0.78), (1.8, 0.08, 0.03), bevel=0.005)
        for sx in (-0.8, 0.8):
            box(coll, DOGRAMA, (x + sx, 0.4, HD + 1.0), (0.05, 0.8, 0.55))
    for k, mt in enumerate([RENK, MAVI, SARI]):
        cyl(coll, mt, (3.6 + k * 0.45, 0.45, HD + 0.75), 0.18, 0.9, seg=14)
        cyl(coll, KOYU, (3.6 + k * 0.45, 0.92, HD + 0.75), 0.19, 0.04, seg=14)
    export(coll, "kulup_evi_kabuk")
    clear(coll)

# ================================================================== İÇ DONANIM (her biri ayrı model; köken taban ortası, ön +z)
def build_lockers():
    coll = new_coll("dolap")
    n, w, h, d = 5, 0.6, 1.95, 0.5
    W = n * w
    box(coll, KOYU, (0, 0.06, 0), (W, 0.12, d - 0.04))           # baza
    box(coll, RENK, (0, 0.12 + h / 2, -0.02), (W, h, d - 0.04))   # gövde
    box(coll, RENK, (0, 0.12 + h + 0.06, -0.06), (W, 0.12, d - 0.12), pitch=0.0)
    for k in range(n):
        x = -W / 2 + w / 2 + k * w
        box(coll, RENK, (x, 0.12 + h / 2, d / 2 - 0.02), (w - 0.012, h - 0.02, 0.02), bevel=0.004)
        for s in range(6):   # havalandırma yarıkları (üst ve alt)
            for y0 in (0.12 + h - 0.18, 0.22):
                box(coll, KOYU, (x, y0 + s * 0.022 - 0.06, d / 2 - 0.005), (w * 0.55, 0.008, 0.012))
        box(coll, KROM, (x + w * 0.32, 0.12 + h * 0.55, d / 2 + 0.01), (0.025, 0.16, 0.03), bevel=0.005)
        box(coll, BEYAZ, (x, 0.12 + h * 0.78, d / 2 - 0.005), (0.14, 0.08, 0.01))     # numara plakası (numara Godot'ta)
        box(coll, SIYAH_PL, (x + w * 0.32, 0.12 + h * 0.62, d / 2 + 0.005), (0.04, 0.06, 0.015))  # kilit
    export(coll, "dolap_sirasi"); clear(coll)

def build_bench():
    coll = new_coll("bank")
    L = 2.4
    for k in range(4):
        box(coll, MESE, (0, 0.46, -0.15 + k * 0.1), (L, 0.035, 0.085), bevel=0.006)
    for x in (-L / 2 + 0.15, 0, L / 2 - 0.15):
        tube(coll, CELIK, [(x, 0.0, -0.17), (x, 0.44, -0.17), (x, 0.44, 0.17), (x, 0.0, 0.17)], 0.02)
    # alt ayakkabılık ızgara + kramponlar, havlu
    for k in range(5):
        tube(coll, CELIK, [(-L / 2 + 0.1, 0.14, -0.15 + k * 0.075), (L / 2 - 0.1, 0.14, -0.15 + k * 0.075)], 0.008)
    for x in (-0.7, -0.45, 0.5):
        box(coll, KOYU, (x, 0.19, 0.0), (0.11, 0.08, 0.27), bevel=0.02)
        for sz in (-0.08, 0.02, 0.1):
            box(coll, BEYAZ, (x, 0.145, sz), (0.02, 0.01, 0.02))
    box(coll, BEYAZ, (0.6, 0.5, -0.05), (0.5, 0.05, 0.32), bevel=0.02)
    box(coll, RENK, (-0.2, 0.6, 0.0), (0.45, 0.24, 0.26), bevel=0.04)   # spor çantası
    tube(coll, KOYU, [(-0.4, 0.72, 0.0), (-0.2, 0.84, 0.0), (0.0, 0.72, 0.0)], 0.012)
    export(coll, "soyunma_banki"); clear(coll)

def jersey(coll, x, y, z):
    # askıda forma: gövde (hafif yamuk), kollar, yaka (ikinci renk), göğüste ikinci renk şerit
    box(coll, RENK, (x, y - 0.33, z), (0.5, 0.62, 0.03), bevel=0.01)
    for s in (-1, 1):
        box(coll, RENK, (x + s * 0.3, y - 0.12, z), (0.2, 0.2, 0.028), roll=s * 0.6, bevel=0.01)
        box(coll, RENK2, (x + s * 0.37, y - 0.2, z), (0.05, 0.12, 0.03), roll=s * 0.6)
    box(coll, RENK2, (x, y - 0.03, z + 0.005), (0.16, 0.04, 0.032))
    box(coll, RENK2, (x, y - 0.42, z + 0.006), (0.5, 0.06, 0.032))
    tube(coll, KROM, [(x - 0.2, y, z), (x, y + 0.08, z), (x + 0.2, y, z)], 0.008)   # askı

def build_jerseys():
    coll = new_coll("forma")
    L = 3.0
    box(coll, MESE, (0, 2.05, -0.03), (L, 0.12, 0.03), bevel=0.005)
    for k in range(6):
        x = -L / 2 + 0.25 + k * (L - 0.5) / 5
        cyl(coll, KROM, (x, 2.05, 0.03), 0.01, 0.1, seg=8, axis='Z')
        if k != 3:
            jersey(coll, x, 2.0, 0.07)
        else:
            box(coll, KOYU, (x, 1.75, 0.07), (0.34, 0.5, 0.04), bevel=0.02)   # mont
    export(coll, "forma_askisi"); clear(coll)

def build_shower():
    coll = new_coll("dus")
    # iki bölmeli duş: arka fayans duvar, bölme duvarları, tekne, armatür, cam kapılar
    W, D = 2.2, 1.8
    box(coll, FAYANS, (0, 1.15, -D / 2 + 0.02), (W, 2.3, 0.04))
    for x in (-W / 2, 0.0, W / 2):
        box(coll, FAYANS, (x, 1.05, -0.2), (0.06, 2.1, D - 0.4))
    box(coll, KAYMAZ, (0, 0.03, -0.05), (W, 0.06, D - 0.1))
    for x in (-W / 4, W / 4):
        cyl(coll, KROM, (x, 0.065, -0.1), 0.05, 0.005, seg=12)       # gider
        tube(coll, KROM, [(x, 0.9, -D / 2 + 0.06), (x, 2.05, -D / 2 + 0.06), (x, 2.05, -D / 2 + 0.36)], 0.014)
        cyl(coll, KROM, (x, 2.0, -D / 2 + 0.38), 0.1, 0.03, seg=18)
        box(coll, KROM, (x, 1.15, -D / 2 + 0.07), (0.16, 0.08, 0.05), bevel=0.01)
        box(coll, CAM, (x, 1.05, D / 2 - 0.25), (W / 2 - 0.08, 1.9, 0.01))
        box(coll, KROM, (x, 2.02, D / 2 - 0.25), (W / 2 - 0.06, 0.03, 0.03))
        box(coll, BEYAZ, (x + 0.35, 1.4, -D / 2 + 0.06), (0.12, 0.2, 0.05), bevel=0.01)   # şampuanlık
    # fayans derzleri (yatay ince çizgiler)
    for k in range(1, 11):
        box(coll, BEYAZ, (0, k * 0.21, -D / 2 + 0.042), (W, 0.006, 0.004))
    export(coll, "dus_bolmesi"); clear(coll)

def build_sink():
    coll = new_coll("lavabo")
    L = 1.6
    box(coll, MERMER, (0, 0.86, 0), (L, 0.05, 0.5), bevel=0.008)
    box(coll, BEYAZ, (0, 0.55, -0.02), (L - 0.04, 0.55, 0.42))
    for x in (-0.4, 0.4):
        cyl(coll, BEYAZ, (x, 0.86, 0.02), 0.19, 0.06, seg=24, r2=0.21)
        cyl(coll, KOYU, (x, 0.885, 0.02), 0.16, 0.012, seg=24)
        tube(coll, KROM, [(x, 0.885, -0.2), (x, 1.05, -0.2), (x, 1.05, -0.08)], 0.014)
    box(coll, KROM, (0, 1.55, -0.24), (L, 0.9, 0.02))          # ayna
    box(coll, CEVIZ, (0, 1.55, -0.25), (L + 0.06, 0.96, 0.02))
    box(coll, LED, (0, 2.05, -0.2), (L, 0.04, 0.05))
    box(coll, BEYAZ, (0.75, 1.25, -0.22), (0.1, 0.18, 0.06), bevel=0.01)   # sabunluk
    export(coll, "lavabo_ayna"); clear(coll)

def build_counter():
    coll = new_coll("tezgah")
    L = 4.6
    box(coll, CEVIZ, (0, 0.5, 0), (L, 0.92, 0.6))                         # gövde
    box(coll, RENK, (0, 0.5, 0.305), (L, 0.62, 0.02))                    # ön panel kulüp renginde
    box(coll, RENK2, (0, 0.85, 0.31), (L, 0.04, 0.02))
    box(coll, KOYU, (0, 0.06, 0.28), (L, 0.12, 0.06))                    # baza
    box(coll, MERMER, (0, 0.985, 0.02), (L + 0.06, 0.05, 0.7), bevel=0.01)
    # camlı soğuk teşhir vitrini (sol), içinde poğaça, simit, tost
    vx = -1.0
    box(coll, CELIK, (vx, 1.02, 0.0), (2.0, 0.03, 0.55))
    box(coll, CAM, (vx, 1.25, 0.25), (2.0, 0.45, 0.01), pitch=0.35)
    box(coll, CAM, (vx, 1.46, -0.05), (2.0, 0.01, 0.45))
    for sx in (vx - 1.0, vx + 1.0):
        box(coll, CAM, (sx, 1.24, 0.0), (0.01, 0.44, 0.55))
    box(coll, LED, (vx, 1.45, -0.05), (1.9, 0.01, 0.04))
    box(coll, CELIK, (vx, 1.22, -0.05), (1.9, 0.01, 0.4))               # ara raf
    for k in range(6):   # tepsiler
        x = vx - 0.8 + k * 0.32
        box(coll, CELIK, (x, 1.045, 0.0), (0.28, 0.015, 0.36))
        if k % 3 == 0:
            for j in range(4):
                sphere(coll, M("ke_pogaca", (0.86, 0.6, 0.28), 0.6), (x - 0.08 + (j % 2) * 0.16, 1.08, -0.08 + (j // 2) * 0.16), 0.055, 10, 6, 0.6)
        elif k % 3 == 1:
            for j in range(2):
                cyl(coll, M("ke_simit", (0.7, 0.4, 0.15), 0.6), (x, 1.07 + j * 0.03, -0.05 + j * 0.1), 0.09, 0.03, seg=14)
        else:
            for j in range(3):
                box(coll, M("ke_tost", (0.85, 0.65, 0.35), 0.6), (x, 1.07, -0.12 + j * 0.12), (0.2, 0.03, 0.1), bevel=0.01, roll=0.05)
        # üst rafta su şişeleri
        for j in range(3):
            cyl(coll, M("ke_su", (0.6, 0.8, 0.95), 0.05, alpha=0.6), (x - 0.08 + j * 0.08, 1.33, -0.05), 0.03, 0.2, seg=10)
    # kasa, kart makinesi, peçetelik, çay tepsisi
    box(coll, KOYU, (1.4, 1.1, -0.05), (0.38, 0.18, 0.32), bevel=0.02)
    box(coll, KOYU, (1.4, 1.28, -0.12), (0.3, 0.2, 0.03), pitch=-0.3)
    box(coll, EKRAN, (1.4, 1.28, -0.105), (0.26, 0.16, 0.005), pitch=-0.3)
    box(coll, KOYU, (1.85, 1.05, 0.1), (0.08, 0.06, 0.16), bevel=0.01)
    box(coll, CELIK, (0.9, 1.06, 0.18), (0.12, 0.1, 0.06))
    box(coll, BEYAZ, (0.9, 1.07, 0.18), (0.1, 0.1, 0.04))
    cyl(coll, GUMUS, (0.4, 1.015, 0.12), 0.18, 0.01, seg=20)
    for j in range(5):
        a = j * 1.25
        x, z = 0.4 + math.cos(a) * 0.1, 0.12 + math.sin(a) * 0.1
        cyl(coll, CAY, (x, 1.06, z), 0.025, 0.08, seg=10, r2=0.03)
        cyl(coll, GUMUS, (x, 1.025, z), 0.035, 0.005, seg=10)
    export(coll, "kantin_tezgah"); clear(coll)

def build_fridge():
    coll = new_coll("buzdolabi")
    W, H, D = 0.8, 1.95, 0.65
    box(coll, BEYAZ, (0, H / 2, 0), (W, H, D), bevel=0.01)
    box(coll, RENK, (0, H - 0.12, D / 2 + 0.005), (W - 0.02, 0.2, 0.01))
    box(coll, LED, (0, H - 0.12, D / 2 + 0.012), (W - 0.12, 0.12, 0.004))
    box(coll, DOGRAMA, (0, (H - 0.24) / 2 + 0.03, D / 2), (W - 0.04, H - 0.3, 0.03))
    box(coll, CAM, (0, (H - 0.24) / 2 + 0.03, D / 2 + 0.018), (W - 0.12, H - 0.38, 0.006))
    box(coll, KROM, (W / 2 - 0.06, 0.9, D / 2 + 0.04), (0.025, 0.6, 0.03))
    cols = [(0.85, 0.08, 0.08), (0.95, 0.95, 0.95), (0.15, 0.45, 0.85), (0.95, 0.55, 0.1), (0.2, 0.65, 0.25)]
    for r in range(5):
        y = 0.2 + r * 0.32
        box(coll, CAM, (0, y - 0.01, 0), (W - 0.1, 0.008, D - 0.1))
        for k in range(6):
            mt = M("ke_icecek%d" % ((r + k) % 5), cols[(r + k) % 5], 0.3)
            if r % 2 == 0:
                cyl(coll, mt, (-W / 2 + 0.11 + k * 0.115, y + 0.1, 0.12), 0.032, 0.2, seg=10, r2=0.02)
            else:
                cyl(coll, mt, (-W / 2 + 0.11 + k * 0.115, y + 0.065, 0.12), 0.033, 0.12, seg=10)
    export(coll, "buzdolabi"); clear(coll)

def build_samovar():
    coll = new_coll("semaver")
    # iki katlı çay kazanı: gövde, kapak, musluk, demlik; tezgâh üstü tepside bardaklar ayrı (tezgâhta)
    cyl(coll, KROM, (0, 0.03, 0), 0.2, 0.06, seg=24)
    cyl(coll, KROM, (0, 0.3, 0), 0.17, 0.48, seg=24, r2=0.15)
    cyl(coll, KROM, (0, 0.57, 0), 0.15, 0.06, seg=24, r2=0.1)
    cyl(coll, SIYAH_PL, (0, 0.62, 0), 0.03, 0.05, seg=12)
    box(coll, KROM, (0, 0.18, 0.2), (0.04, 0.04, 0.1))
    box(coll, SIYAH_PL, (0, 0.22, 0.24), (0.06, 0.04, 0.03))
    for s in (-1, 1):
        tube(coll, SIYAH_PL, [(s * 0.17, 0.4, 0), (s * 0.24, 0.42, 0), (s * 0.24, 0.3, 0), (s * 0.17, 0.3, 0)], 0.012)
    cyl(coll, GUMUS, (0, 0.72, 0), 0.08, 0.14, seg=18, r2=0.05)          # demlik
    cyl(coll, GUMUS, (0, 0.8, 0), 0.04, 0.03, seg=12)
    tube(coll, GUMUS, [(0.07, 0.72, 0), (0.15, 0.78, 0)], 0.01)
    export(coll, "semaver"); clear(coll)

def chair(coll, x, z, yaw, seat_mat):
    f = Vector((math.sin(yaw), 0, math.cos(yaw)))
    r = Vector((math.cos(yaw), 0, -math.sin(yaw)))
    c = Vector((x, 0, z))
    box(coll, seat_mat, tuple(c + Vector((0, 0.46, 0))), (0.44, 0.04, 0.42), yaw=yaw, bevel=0.012)
    box(coll, seat_mat, tuple(c - f * 0.2 + Vector((0, 0.74, 0))), (0.42, 0.3, 0.025), yaw=yaw, pitch=0.12, bevel=0.01)
    for sx in (-0.18, 0.18):
        for sz in (-0.17, 0.17):
            p = c + r * sx + f * sz
            tube(coll, CELIK, [(p.x, 0.0, p.z), (p.x, 0.44, p.z)], 0.012)
        p = c + r * sx - f * 0.19
        tube(coll, CELIK, [(p.x, 0.46, p.z), (p.x - f.x * 0.03, 0.88, p.z - f.z * 0.03)], 0.011)

def build_cafe_table():
    coll = new_coll("masa")
    box(coll, MERMER, (0, 0.745, 0), (0.9, 0.03, 0.9), bevel=0.008)
    cyl(coll, KOYU, (0, 0.37, 0), 0.04, 0.72, seg=12)
    cyl(coll, KOYU, (0, 0.015, 0), 0.26, 0.03, seg=20)
    for a in range(4):
        y = a * math.pi / 2
        chair(coll, -math.sin(y) * 0.62, -math.cos(y) * 0.62, y, RENK)
    cyl(coll, CAY, (0.15, 0.8, 0.1), 0.025, 0.08, seg=10, r2=0.03)
    cyl(coll, GUMUS, (0.15, 0.765, 0.1), 0.035, 0.005, seg=10)
    box(coll, BEYAZ, (-0.2, 0.775, -0.15), (0.1, 0.06, 0.06))
    export(coll, "kantin_masa"); clear(coll)

def build_snack_shelf():
    coll = new_coll("raf")
    W = 2.2
    for r in range(3):
        y = 1.35 + r * 0.42
        box(coll, MESE, (0, y, 0), (W, 0.035, 0.3), bevel=0.004)
        for s in (-1, 1):
            box(coll, CELIK, (s * (W / 2 - 0.15), y - 0.06, -0.1), (0.03, 0.12, 0.18))
        for k in range(9):
            hue = (k * 0.13 + r * 0.31) % 1.0
            import colorsys
            cc = colorsys.hsv_to_rgb(hue, 0.75, 0.9)
            mt = M("ke_paket%d" % (k + r * 9), cc, 0.5)
            x = -W / 2 + 0.15 + k * (W - 0.3) / 8
            if (k + r) % 3 == 0:
                box(coll, mt, (x, y + 0.16, 0.0), (0.17, 0.28, 0.06), bevel=0.02)                 # cips paketi
            elif (k + r) % 3 == 1:
                box(coll, mt, (x, y + 0.07, 0.0), (0.16, 0.1, 0.12), bevel=0.005)                 # bisküvi
            else:
                box(coll, mt, (x, y + 0.035, 0.03), (0.17, 0.035, 0.06), bevel=0.005)           # çikolata
    export(coll, "atistirmalik_rafi"); clear(coll)

def build_tactics_board():
    coll = new_coll("taktik")
    W, H = 2.6, 1.4
    y0 = 1.65
    box(coll, CELIK, (0, y0, 0.0), (W + 0.06, H + 0.06, 0.03), bevel=0.008)
    box(coll, BEYAZ, (0, y0, 0.017), (W, H, 0.01))
    pw, ph = 2.3, 1.2
    zc = 0.025
    box(coll, CIM, (0, y0, zc), (pw, ph, 0.006))
    for k in range(6):   # çim şeritleri
        box(coll, M("ke_cim_koyu", (0.15, 0.44, 0.21), 0.8), (-pw / 2 + pw / 12 + k * pw / 6, y0, zc + 0.001), (pw / 12, ph, 0.006))
    lw = 0.012
    def ln(x0, y_0, x1, y_1):
        mx, my = (x0 + x1) / 2, (y_0 + y_1) / 2
        L = math.hypot(x1 - x0, y_1 - y_0)
        box(coll, CIZGI, (mx, y0 + my, zc + 0.006), (L if abs(y_1 - y_0) < 1e-6 else lw, lw if abs(y_1 - y_0) < 1e-6 else L, 0.004))
    hw_, hh = pw / 2 - 0.05, ph / 2 - 0.05
    ln(-hw_, -hh, hw_, -hh); ln(-hw_, hh, hw_, hh); ln(-hw_, -hh, -hw_, hh); ln(hw_, -hh, hw_, hh); ln(0, -hh, 0, hh)
    for s in (-1, 1):
        ln(s * hw_, -0.3, s * (hw_ - 0.32), -0.3); ln(s * hw_, 0.3, s * (hw_ - 0.32), 0.3); ln(s * (hw_ - 0.32), -0.3, s * (hw_ - 0.32), 0.3)
        ln(s * hw_, -0.13, s * (hw_ - 0.12), -0.13); ln(s * hw_, 0.13, s * (hw_ - 0.12), 0.13); ln(s * (hw_ - 0.12), -0.13, s * (hw_ - 0.12), 0.13)
    for k in range(32):   # orta yuvarlak
        a0, a1 = 2 * math.pi * k / 32, 2 * math.pi * (k + 1) / 32
        x0, y_0, x1, y_1 = math.cos(a0) * 0.16, math.sin(a0) * 0.16, math.cos(a1) * 0.16, math.sin(a1) * 0.16
        L = math.hypot(x1 - x0, y_1 - y_0)
        box(coll, CIZGI, ((x0 + x1) / 2, y0 + (y_0 + y_1) / 2, zc + 0.006), (L, lw, 0.004), roll=math.atan2(y_1 - y_0, x1 - x0))
    # mıknatıslar: kulüp renkli 4-4-2 (sol yarı), mavi rakip (sağ yarı)
    own = [(-1.02, 0), (-0.75, -0.42), (-0.78, -0.14), (-0.78, 0.14), (-0.75, 0.42), (-0.42, -0.42), (-0.45, -0.14), (-0.45, 0.14), (-0.42, 0.42), (-0.15, -0.16), (-0.15, 0.16)]
    for (x, y) in own:
        cyl(coll, RENK, (x, y0 + y, zc + 0.015), 0.035, 0.018, seg=14, axis='Z')
        cyl(coll, RENK2, (x, y0 + y, zc + 0.025), 0.018, 0.004, seg=10, axis='Z')
    for (x, y) in [(1.02, 0), (0.7, -0.35), (0.7, 0.0), (0.7, 0.35), (0.4, -0.45), (0.4, -0.15), (0.4, 0.15), (0.4, 0.45), (0.15, -0.25), (0.15, 0.0), (0.15, 0.25)]:
        cyl(coll, KOYU, (x, y0 + y, zc + 0.015), 0.035, 0.018, seg=14, axis='Z')
    # oklar (sarı): kanat bindirmesi ve pas
    for (x0, y_0, x1, y_1) in [(-0.75, -0.42, -0.1, -0.5), (-0.75, 0.42, -0.1, 0.5), (-0.45, -0.14, -0.15, -0.16), (-0.15, 0.16, 0.25, 0.08)]:
        L = math.hypot(x1 - x0, y_1 - y_0); a = math.atan2(y_1 - y_0, x1 - x0)
        box(coll, SARI, ((x0 + x1) / 2, y0 + (y_0 + y_1) / 2, zc + 0.012), (L, 0.016, 0.004), roll=a)
        cyl(coll, SARI, (x1, y0 + y_1, zc + 0.012), 0.03, 0.004, seg=3, axis='Z', yaw=0.0)
    # kalem tablası, kalemler, silgi
    box(coll, CELIK, (0, y0 - H / 2 - 0.03, 0.05), (1.0, 0.025, 0.08))
    for k, mt in enumerate([KIRMIZI, MAVI, KOYU]):
        cyl(coll, mt, (-0.3 + k * 0.15, y0 - H / 2 - 0.006, 0.05), 0.01, 0.13, seg=8, axis='X')
    box(coll, KOYU, (0.3, y0 - H / 2 - 0.0, 0.05), (0.12, 0.03, 0.05), bevel=0.005)
    export(coll, "taktik_tahtasi"); clear(coll)

def build_chair_row():
    coll = new_coll("sira")
    for k in range(3):
        chair(coll, -0.52 + k * 0.52, 0.0, 0.0, RENK)
    tube(coll, CELIK, [(-0.75, 0.42, 0.0), (0.75, 0.42, 0.0)], 0.012)
    # kol koltuğu yazı tablası (ön sırada)
    export(coll, "sandalye_sirasi"); clear(coll)

def build_tv():
    coll = new_coll("tv")
    box(coll, SIYAH_PL, (0, 0, 0.04), (1.45, 0.84, 0.05), bevel=0.006)
    box(coll, EKRAN, (0, 0.01, 0.066), (1.4, 0.78, 0.004))
    box(coll, CELIK, (0, 0, 0.0), (0.4, 0.3, 0.03))
    box(coll, SIYAH_PL, (0, -0.4, 0.07), (0.12, 0.012, 0.01))
    export(coll, "duvar_tv"); clear(coll)

def build_lectern():
    coll = new_coll("kursu")
    box(coll, CEVIZ, (0, 0.5, 0), (0.6, 1.0, 0.45), bevel=0.01)
    box(coll, CEVIZ, (0, 1.06, 0.03), (0.66, 0.04, 0.52), pitch=0.25, bevel=0.005)
    box(coll, RENK, (0, 0.6, 0.23), (0.5, 0.5, 0.01))
    tube(coll, KOYU, [(0.2, 1.08, -0.1), (0.2, 1.3, 0.05)], 0.008)
    sphere(coll, KOYU, (0.2, 1.31, 0.06), 0.02, 8, 6)
    export(coll, "kursu"); clear(coll)

def exec_chair(coll, x, z, yaw):
    f = Vector((math.sin(yaw), 0, math.cos(yaw)))
    c = Vector((x, 0, z))
    box(coll, DERI_SIYAH, tuple(c + Vector((0, 0.5, 0))), (0.56, 0.1, 0.52), yaw=yaw, bevel=0.035)
    box(coll, DERI_SIYAH, tuple(c - f * 0.27 + Vector((0, 0.95, 0))), (0.54, 0.85, 0.12), yaw=yaw, pitch=0.1, bevel=0.045)
    for s in (-1, 1):
        r = Vector((math.cos(yaw), 0, -math.sin(yaw))) * s * 0.3
        box(coll, DERI_SIYAH, tuple(c + r + Vector((0, 0.68, -0.0))), (0.08, 0.06, 0.4), yaw=yaw, bevel=0.02)
    cyl(coll, KROM, tuple(c + Vector((0, 0.27, 0))), 0.03, 0.4, seg=10)
    for k in range(5):
        a = k * 2 * math.pi / 5 + yaw
        tube(coll, KROM, [(c.x, 0.08, c.z), (c.x + math.sin(a) * 0.3, 0.05, c.z + math.cos(a) * 0.3)], 0.015)
        sphere(coll, KOYU, (c.x + math.sin(a) * 0.3, 0.03, c.z + math.cos(a) * 0.3), 0.028, 8, 5)

def build_president_desk():
    coll = new_coll("baskan")
    # makam masası: ceviz gövde, deri sümen, ön panel, yan dolap
    box(coll, CEVIZ, (0, 0.74, 0), (1.9, 0.06, 0.95), bevel=0.012)
    box(coll, CEVIZ, (0, 0.38, 0.4), (1.8, 0.7, 0.04))
    for sx in (-0.85, 0.85):
        box(coll, CEVIZ, (sx, 0.36, 0), (0.08, 0.72, 0.9))
    box(coll, CEVIZ, (0.55, 0.36, -0.05), (0.5, 0.72, 0.8))
    for k in range(3):
        box(coll, ALTIN, (0.55, 0.15 + k * 0.22, -0.46), (0.12, 0.015, 0.015))
    box(coll, DERI, (0, 0.773, -0.05), (0.9, 0.006, 0.55))
    # masa üstü: abajur, isimlik, kalemlik, telefon, dosyalar, kulüp flaması
    cyl(coll, ALTIN, (-0.7, 0.78, -0.25), 0.08, 0.02, seg=16)
    tube(coll, ALTIN, [(-0.7, 0.79, -0.25), (-0.7, 1.15, -0.25), (-0.6, 1.2, -0.1)], 0.01)
    cyl(coll, M("ke_abajur", (0.2, 0.42, 0.25), 0.3), (-0.6, 1.19, -0.05), 0.07, 0.15, seg=14, axis='X')
    box(coll, ALTIN, (0, 0.82, 0.32), (0.32, 0.08, 0.03), pitch=-0.5)
    box(coll, KOYU, (0, 0.82, 0.335), (0.28, 0.05, 0.005), pitch=-0.5)
    cyl(coll, CEVIZ, (0.55, 0.83, -0.25), 0.04, 0.1, seg=12)
    for k in range(3):
        tube(coll, [KOYU, MAVI, KIRMIZI][k], [(0.55 + (k - 1) * 0.015, 0.85, -0.25), (0.55 + (k - 1) * 0.03, 0.93, -0.25)], 0.005)
    box(coll, KOYU, (0.4, 0.8, 0.05), (0.2, 0.05, 0.22), bevel=0.01)
    box(coll, KOYU, (0.4, 0.84, 0.0), (0.06, 0.03, 0.2), bevel=0.01)
    for k, mt in enumerate([MAVI, KIRMIZI, SARI]):
        box(coll, mt, (-0.3, 0.78 + k * 0.012, 0.1 - k * 0.02), (0.32, 0.01, 0.24), yaw=k * 0.12)
    tube(coll, ALTIN, [(0.8, 0.77, 0.3), (0.8, 1.15, 0.3)], 0.006)
    box(coll, RENK, (0.72, 1.07, 0.3), (0.16, 0.12, 0.004))
    exec_chair(coll, 0, -0.85, 0.0)
    export(coll, "baskan_masasi"); clear(coll)

def build_armchair():
    coll = new_coll("berjer")
    box(coll, DERI, (0, 0.32, 0), (0.8, 0.3, 0.8), bevel=0.05)
    box(coll, DERI, (0, 0.5, 0.02), (0.62, 0.12, 0.66), bevel=0.04)
    box(coll, DERI, (0, 0.72, -0.33), (0.8, 0.6, 0.16), bevel=0.06)
    for s in (-1, 1):
        box(coll, DERI, (s * 0.35, 0.58, 0.0), (0.14, 0.3, 0.78), bevel=0.05)
        for z in (-0.32, 0.32):
            cyl(coll, CEVIZ, (s * 0.33, 0.06, z), 0.03, 0.12, seg=8, r2=0.02)
    for k in range(5):   # kapitone düğmeler
        sphere(coll, DERI_SIYAH, (-0.24 + k * 0.12, 0.78, -0.245), 0.012, 6, 4)
    export(coll, "berjer"); clear(coll)

def build_sofa():
    coll = new_coll("kanepe")
    L = 2.0
    box(coll, DERI_SIYAH, (0, 0.28, 0), (L, 0.26, 0.85), bevel=0.04)
    for k in range(3):
        box(coll, DERI_SIYAH, (-L / 3 + k * L / 3, 0.47, 0.04), (L / 3 - 0.04, 0.14, 0.72), bevel=0.05)
        box(coll, DERI_SIYAH, (-L / 3 + k * L / 3, 0.72, -0.33), (L / 3 - 0.04, 0.42, 0.16), bevel=0.06)
    for s in (-1, 1):
        box(coll, DERI_SIYAH, (s * (L / 2 + 0.06), 0.45, 0.0), (0.14, 0.45, 0.85), bevel=0.05)
    for x in (-L / 2, L / 2):
        for z in (-0.35, 0.35):
            cyl(coll, KROM, (x, 0.05, z), 0.025, 0.1, seg=8)
    box(coll, RENK, (-0.6, 0.62, -0.18), (0.4, 0.38, 0.12), pitch=-0.2, bevel=0.05)   # kulüp yastığı
    # sehpa
    box(coll, CAM, (0, 0.42, 1.0), (1.1, 0.02, 0.6))
    for sx in (-0.5, 0.5):
        tube(coll, KROM, [(sx, 0.0, 0.75), (sx, 0.41, 0.75), (sx, 0.41, 1.25), (sx, 0.0, 1.25)], 0.014)
    box(coll, RENK, (0.15, 0.44, 1.0), (0.3, 0.02, 0.22))   # dergi
    export(coll, "kanepe_sehpa"); clear(coll)

def trophy_cup(coll, x, y, z, mat, h=0.34):
    cyl(coll, CEVIZ, (x, y + 0.04, z), 0.07, 0.08, seg=12, r2=0.06)
    cyl(coll, mat, (x, y + 0.1, z), 0.045, 0.04, seg=14, r2=0.02)
    cyl(coll, mat, (x, y + 0.08 + h * 0.3, z), 0.015, h * 0.35, seg=8)
    cyl(coll, mat, (x, y + 0.08 + h * 0.7, z), 0.03, h * 0.45, seg=16, r2=0.09)
    for s in (-1, 1):
        tube(coll, mat, [(x + s * 0.06, y + 0.08 + h * 0.85, z), (x + s * 0.12, y + 0.08 + h * 0.75, z), (x + s * 0.06, y + 0.08 + h * 0.55, z)], 0.008)

def build_trophy_cabinet():
    coll = new_coll("kupa")
    W, H, D = 2.2, 2.0, 0.45
    box(coll, CEVIZ, (0, H / 2, -D / 2 + 0.02), (W, H, 0.04))
    for s in (-1, 1):
        box(coll, CEVIZ, (s * (W / 2 - 0.02), H / 2, 0), (0.04, H, D))
    box(coll, CEVIZ, (0, H - 0.03, 0), (W, 0.06, D))
    box(coll, CEVIZ, (0, 0.18, 0), (W, 0.36, D))
    box(coll, RENK, (0, H / 2 + 0.1, -D / 2 + 0.045), (W - 0.08, H - 0.55, 0.01))   # kadife fon (kulüp rengi)
    for k in range(3):
        box(coll, CAM, (0, 0.36 + 0.02 + k * 0.5, 0), (W - 0.08, 0.015, D - 0.06))
    box(coll, LED, (0, H - 0.07, 0.1), (W - 0.12, 0.01, 0.03))
    for s in (-0.55, 0.55):
        box(coll, CAM, (s, H / 2 + 0.17, D / 2 - 0.01), (W / 2 - 0.06, H - 0.4, 0.01))
        box(coll, KROM, (s - 0.5 * (1 if s > 0 else -1) + (0.48 if s > 0 else -0.48), 1.1, D / 2 + 0.01), (0.015, 0.2, 0.02))
    # kupalar: altın büyük kupa, gümüş kupalar, yıldız heykelcik, plaketler, madalyalar
    mats = [ALTIN, GUMUS, BRONZ, ALTIN]
    for r in range(3):
        y = 0.385 + r * 0.5
        for k in range(4):
            x = -0.75 + k * 0.5
            if (r + k) % 4 == 3:
                box(coll, CEVIZ, (x, y + 0.14, -0.08), (0.2, 0.26, 0.02), pitch=0.15)
                box(coll, ALTIN, (x, y + 0.15, -0.067), (0.15, 0.18, 0.005), pitch=0.15)
            elif r == 0 and k == 1:
                trophy_cup(coll, x, y, 0.0, ALTIN, 0.42)
            elif (r + k) % 4 == 2:
                cyl(coll, CEVIZ, (x, y + 0.03, 0.0), 0.06, 0.06, seg=12)
                sphere(coll, mats[k], (x, y + 0.22, 0.0), 0.05, 12, 8)
                cyl(coll, mats[k], (x, y + 0.12, 0.0), 0.012, 0.14, seg=8)
                for j in range(5):
                    a = j * 2 * math.pi / 5
                    box(coll, mats[k], (x + math.cos(a) * 0.05, y + 0.22 + math.sin(a) * 0.05, 0.0), (0.05, 0.02, 0.02), roll=a)
            else:
                trophy_cup(coll, x, y, 0.0, mats[(r + k) % 3], 0.3)
    export(coll, "kupa_dolabi"); clear(coll)

def build_coach_desk():
    coll = new_coll("td")
    box(coll, MESE, (0, 0.74, 0), (1.6, 0.04, 0.8), bevel=0.006)
    for sx in (-0.75, 0.75):
        box(coll, KOYU, (sx, 0.37, 0), (0.05, 0.72, 0.7))
    box(coll, KOYU, (0, 0.5, -0.36), (1.45, 0.4, 0.02))
    # dizüstü (açık), monitör, defter, düdük, kahve kupası, saha krokisi
    box(coll, KOYU, (-0.15, 0.77, 0.08), (0.36, 0.015, 0.25), bevel=0.003)
    box(coll, KOYU, (-0.15, 0.9, -0.05), (0.36, 0.24, 0.012), pitch=-0.25)
    box(coll, EKRAN, (-0.15, 0.9, -0.043), (0.33, 0.2, 0.003), pitch=-0.25)
    box(coll, KOYU, (0.4, 0.98, -0.2), (0.6, 0.36, 0.03), bevel=0.004)
    box(coll, EKRAN, (0.4, 0.98, -0.183), (0.56, 0.32, 0.004))
    cyl(coll, KOYU, (0.4, 0.82, -0.22), 0.015, 0.14, seg=8)
    box(coll, KOYU, (0.4, 0.765, -0.22), (0.2, 0.01, 0.14))
    box(coll, BEYAZ, (0.25, 0.765, 0.2), (0.2, 0.012, 0.28), yaw=0.2)
    box(coll, RENK, (0.25, 0.772, 0.2), (0.2, 0.004, 0.28), yaw=0.2)
    sphere(coll, KROM, (-0.5, 0.775, 0.2), 0.02, 8, 6)
    tube(coll, RENK, [(-0.5, 0.775, 0.2), (-0.45, 0.765, 0.05), (-0.6, 0.765, -0.05)], 0.004)
    cyl(coll, BEYAZ, (0.65, 0.8, 0.15), 0.04, 0.1, seg=12)
    cyl(coll, M("ke_kahve", (0.18, 0.1, 0.05), 0.1), (0.65, 0.846, 0.15), 0.035, 0.005, seg=12)
    # ofis koltuğu (file sırtlı)
    exec_chair(coll, 0, -0.65, 0.0)
    export(coll, "td_masasi"); clear(coll)

def build_gear_shelf():
    coll = new_coll("ekipman")
    W, H, D = 1.4, 1.8, 0.45
    for sx in (-W / 2, W / 2):
        for sz in (-D / 2, D / 2):
            box(coll, CELIK, (sx, H / 2, sz), (0.035, H, 0.035))
    for k in range(4):
        y = 0.08 + k * 0.56
        box(coll, CELIK, (0, y, 0), (W, 0.025, D), bevel=0.003)
    # toplar (beyaz-siyah), koni yığınları, yelek (kulüp rengi), su şişeleri
    for k in range(4):
        sphere(coll, BEYAZ, (-0.5 + k * 0.32, 0.2, 0.0), 0.11, 14, 10)
        for j in range(3):
            sphere(coll, KOYU, (-0.5 + k * 0.32 + math.cos(j * 2.1) * 0.08, 0.2 + math.sin(j * 2.1) * 0.08, 0.06), 0.03, 6, 4)
    for k in range(3):
        for j in range(4):
            cyl(coll, TURUNCU, (-0.45 + k * 0.45, 0.67 + j * 0.03, 0.0), 0.1, 0.12, seg=14, r2=0.015)
    for k in range(3):
        box(coll, RENK, (-0.4 + k * 0.4, 1.23 + k * 0.01, 0.0), (0.35, 0.04, 0.3), bevel=0.01)
    for k in range(6):
        cyl(coll, M("ke_matara", (0.1, 0.55, 0.9), 0.3), (-0.55 + k * 0.22, 1.86, 0.0), 0.035, 0.22, seg=10)
    export(coll, "ekipman_rafi"); clear(coll)

def build_flag():
    coll = new_coll("bayrak")
    H = 6.5
    cyl(coll, BETON, (0, 0.1, 0), 0.25, 0.2, seg=16)
    cyl(coll, BEYAZ, (0, H / 2, 0), 0.05, H, seg=12, r2=0.035)
    sphere(coll, ALTIN, (0, H + 0.05, 0), 0.07, 10, 8)
    # dalgalı bayrak: iki renkli yatay şerit (yazısız: her iki yüzden aynı görünür)
    nx, ny = 16, 6
    fw, fh = 1.5, 1.0
    for band, mt, y0, y1 in [(0, RENK, 0.0, 0.62), (1, RENK2, 0.62, 0.8), (2, RENK, 0.8, 1.0)]:
        vs = []; faces = []
        rows = 3
        for j in range(rows + 1):
            for i in range(nx + 1):
                u = i / nx; v = y0 + (y1 - y0) * j / rows
                x = 0.05 + u * fw
                z = math.sin(u * 3.0 * math.pi) * 0.08 * u
                y = H - 0.15 - fh + v * fh - u * 0.06
                vs.append(G(x, y, z))
        for j in range(rows):
            for i in range(nx):
                a = j * (nx + 1) + i
                faces.append((a, a + 1, a + nx + 2, a + nx + 1))
        o = _mesh_obj(coll, "bayrak", vs, faces, mt)
        md = o.modifiers.new("kalin", 'SOLIDIFY'); md.thickness = 0.01
        for p in o.data.polygons:
            p.use_smooth = True
    tube(coll, BEYAZ, [(0.04, H - 0.15, 0), (0.04, H - 1.15, 0)], 0.006)
    export(coll, "kulup_bayragi"); clear(coll)

# ================================================================== YEDEK KULÜBESİ (yeniden)
def build_dugout():
    coll = new_coll("kulube")
    SEAT = M("y_koltuk", (0.8, 0.8, 0.8), 0.4)
    L, D, H = 3.6, 1.25, 2.15
    # beton taban + kauçuk zemin
    box(coll, BETON, (0, 0.06, 0), (L + 0.2, 0.12, D + 0.2))
    box(coll, M("ke_kaucuk", (0.18, 0.2, 0.22), 0.95), (0, 0.125, 0), (L, 0.01, D))
    # çelik çerçeve: arka kolonlar, ön kavisli kirişler
    for x in (-L / 2 + 0.05, 0.0, L / 2 - 0.05):
        tube(coll, CELIK, [(x, 0.12, D / 2 - 0.05), (x, H, D / 2 - 0.05)], 0.035)
    # kavisli çatı: arka kolon tepesinden öne uzanan yay (polikarbon, kulüp renginde arka panel)
    nseg = 12
    R = D + 0.25
    roof_pts = []
    for k in range(nseg + 1):
        a = (k / nseg) * math.pi * 0.42
        roof_pts.append((D / 2 - 0.05 - math.sin(a) * R * 0.95, H + math.cos(a) * 0.25 - 0.25 + math.sin(a) * 0.15 - (k / nseg) ** 2 * 0.55))
    for x in (-L / 2 + 0.05, 0.0, L / 2 - 0.05):
        tube(coll, CELIK, [(x, y, z) for (z, y) in roof_pts], 0.03)
    vs = []; faces = []
    for k, (z, y) in enumerate(roof_pts):
        vs.append(G(-L / 2 - 0.05, y + 0.035, z)); vs.append(G(L / 2 + 0.05, y + 0.035, z))
    for k in range(nseg):
        a = 2 * k
        faces.append((a, a + 1, a + 3, a + 2))
    o = _mesh_obj(coll, "cati", vs, faces, M("y_pleksi", (0.75, 0.85, 0.9), 0.05, alpha=0.35))
    md = o.modifiers.new("kalin", 'SOLIDIFY'); md.thickness = 0.012
    # arka panel: kulüp renginde dolu panel (alt) + pleksi (üst)
    box(coll, SEAT, (0, 0.62, D / 2 - 0.04), (L, 1.0, 0.03))
    box(coll, M("y_pleksi", (0.75, 0.85, 0.9), 0.05, alpha=0.35), (0, 1.6, D / 2 - 0.04), (L, 0.95, 0.012))
    box(coll, CELIK, (0, 1.12, D / 2 - 0.04), (L, 0.04, 0.04))
    # yan pleksi kanatlar (yamuk)
    for sx in (-L / 2, L / 2):
        vs = [G(sx, 0.13, D / 2 - 0.05), G(sx, H, D / 2 - 0.05), G(sx, roof_pts[-1][1], roof_pts[-1][0]), G(sx, 0.13, roof_pts[-1][0])]
        o = _mesh_obj(coll, "yan", vs, [(0, 1, 2, 3)], M("y_pleksi", (0.75, 0.85, 0.9), 0.05, alpha=0.35))
        md = o.modifiers.new("kalin", 'SOLIDIFY'); md.thickness = 0.012
        tube(coll, CELIK, [(sx, 0.13, roof_pts[-1][0]), (sx, roof_pts[-1][1], roof_pts[-1][0])], 0.025)
    # 6 kova koltuk (kalıp şekilli: oturak + kavisli sırt + yan kulaklar), alüminyum ray
    tube(coll, CELIK, [(-L / 2 + 0.15, 0.3, 0.2), (L / 2 - 0.15, 0.3, 0.2)], 0.03)
    for k in range(6):
        x = -L / 2 + 0.35 + k * (L - 0.7) / 5
        box(coll, SEAT, (x, 0.47, 0.0), (0.46, 0.06, 0.44), pitch=0.05, bevel=0.025)
        box(coll, SEAT, (x, 0.95, 0.27), (0.46, 0.85, 0.07), pitch=-0.12, bevel=0.03)
        for s in (-1, 1):
            box(coll, SEAT, (x + s * 0.22, 0.75, 0.13), (0.05, 0.45, 0.32), pitch=-0.12, bevel=0.015)
        box(coll, SEAT, (x, 1.25, 0.31), (0.4, 0.2, 0.08), pitch=-0.12, bevel=0.03)          # baş desteği
        cyl(coll, CELIK, (x, 0.38, 0.2), 0.03, 0.16, seg=10)
    # su şişesi kasası, havlu
    box(coll, KOYU, (L / 2 - 0.4, 0.25, -0.35), (0.4, 0.22, 0.3), bevel=0.01)
    for k in range(4):
        cyl(coll, M("ke_matara", (0.1, 0.55, 0.9), 0.3), (L / 2 - 0.55 + k * 0.1, 0.45, -0.35), 0.03, 0.2, seg=10)
    export(coll, "yedek_kulubesi"); clear(coll)

PARTS = [build_shell, build_lockers, build_bench, build_jerseys, build_shower, build_sink, build_counter, build_fridge,
         build_samovar, build_cafe_table, build_snack_shelf, build_tactics_board, build_chair_row, build_tv, build_lectern,
         build_president_desk, build_armchair, build_sofa, build_trophy_cabinet, build_coach_desk, build_gear_shelf,
         build_flag, build_dugout]

ONLY = globals().get("ONLY_PARTS")
for fn in PARTS:
    if ONLY and fn.__name__ not in ONLY:
        continue
    fn()
result = {"stats": STATS, "out": OUT}
