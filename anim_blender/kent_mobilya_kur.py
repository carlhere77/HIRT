# HIRT v0.83.0 — Yeni Doğu Bölgesi kent mobilyası (Blender 5.x), az üçgenli ("hafif") modüler takım.
# Koordinatlar Godot ekseninde (x sağ, y yukarı, z ön); köken taban ortası. Yazılar (sokak adı, ARSA no.) Godot'ta Label3D.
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

OUT = r"C:\Users\muham\OneDrive\Desktop\HIRT-v0.24.3-Yeni\anim_blender\kent_mobilya"
os.makedirs(OUT, exist_ok=True)

SC_NAME = "HIRT_KentMobilya"
if SC_NAME in bpy.data.scenes:
    old = bpy.data.scenes[SC_NAME]
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.scenes.remove(old)
SC = bpy.data.scenes.new(SC_NAME)
bpy.context.window.scene = SC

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

# ------------------------------------------------------------------ sokak lambası (kol +z yönüne, yola doğru)
def lamba():
    c = coll_new("lamba")
    cyl(c, BETON, (0, 0.15, 0), 0.22, 0.3, seg=8)
    cyl(c, ANTRASIT, (0, 0.45, 0), 0.11, 0.3, seg=10, r2=0.09)
    cyl(c, ANTRASIT, (0, 3.6, 0), 0.085, 6.6, seg=10, r2=0.06)
    tube(c, ANTRASIT, [(0, 6.6, 0), (0, 6.95, 0.3), (0, 7.05, 1.0), (0, 7.05, 1.55)], 0.045)
    box(c, ANTRASIT, (0, 7.02, 1.75), (0.32, 0.1, 0.7), bevel=0.02)
    box(c, LED, (0, 6.965, 1.78), (0.26, 0.02, 0.58))
    box(c, GRI, (0, 3.0, -0.1), (0.14, 0.4, 0.06))          # sigorta kapağı / numara
    export(c, "sokak_lambasi")

def bank():
    c = coll_new("bank")
    for k in range(4):
        box(c, AHSAP, (0, 0.44, -0.16 + k * 0.105), (1.8, 0.04, 0.09), bevel=0.008)
    for k in range(3):
        box(c, AHSAP, (0, 0.62 + k * 0.12, -0.3 - k * 0.02), (1.8, 0.09, 0.035), pitch=-0.15, bevel=0.008)
    for x in (-0.75, 0.75):
        vs = [(x, 0.0, -0.25), (x, 0.42, -0.22), (x, 0.42, 0.18), (x, 0.0, 0.2)]
        box(c, DOKUM, (x, 0.21, -0.02), (0.06, 0.42, 0.44))
        box(c, DOKUM, (x, 0.65, -0.3), (0.06, 0.45, 0.06), pitch=-0.15)
        box(c, DOKUM, (x, 0.62, 0.0), (0.06, 0.05, 0.42))      # kolçak
    export(c, "kent_banki")

def cop():
    c = coll_new("cop")
    for k, mt in enumerate([GRI, MAVI]):
        x = -0.22 + k * 0.44
        cyl(c, mt, (x, 0.48, 0), 0.19, 0.8, seg=12, r2=0.2)
        cyl(c, DOKUM, (x, 0.9, 0), 0.215, 0.06, seg=12)
        box(c, DOKUM, (x, 0.88, 0.17), (0.16, 0.06, 0.06))
    box(c, DOKUM, (0, 0.04, 0), (0.95, 0.08, 0.35))
    tube(c, DOKUM, [(-0.46, 0.08, 0), (-0.46, 0.9, 0), (0.46, 0.9, 0), (0.46, 0.08, 0)], 0.02)
    export(c, "cop_kutusu")

def durak():
    c = coll_new("durak")
    L, D, H = 4.0, 1.5, 2.5
    box(c, BETON, (0, 0.05, 0), (L + 0.3, 0.1, D + 0.2))
    for x in (-L / 2 + 0.05, L / 2 - 0.05):
        for z in (-D / 2 + 0.05,):
            box(c, ANTRASIT, (x, H / 2, z), (0.08, H, 0.08))
        box(c, ANTRASIT, (x, H / 2 + 0.1, D / 2 - 0.1), (0.06, H + 0.2, 0.06))
    box(c, CAM, (0, 1.3, -D / 2 + 0.05), (L - 0.15, 2.2, 0.015))
    box(c, ANTRASIT, (0, H + 0.12, 0.05), (L + 0.2, 0.08, D + 0.3), pitch=0.04)
    box(c, CAM, (0, H + 0.17, 0.05), (L, 0.02, D + 0.1), pitch=0.04)
    # yan reklam panosu (ışıklı) ve cam yan
    box(c, ANTRASIT, (-L / 2 + 0.05, 1.3, 0.0), (0.12, 2.0, 1.3))
    box(c, REKLAM, (-L / 2 - 0.012, 1.3, 0.0), (0.01, 1.8, 1.15))
    box(c, REKLAM, (-L / 2 + 0.112, 1.3, 0.0), (0.01, 1.8, 1.15))
    box(c, CAM, (L / 2 - 0.05, 1.3, -0.1), (0.015, 2.0, 1.1))
    # oturak, durak tabelası ve hat panosu
    box(c, GRI, (0.4, 0.5, -0.4), (2.4, 0.05, 0.38), bevel=0.01)
    for x in (-0.6, 0.4, 1.4):
        box(c, ANTRASIT, (x, 0.25, -0.45), (0.05, 0.5, 0.3))
    box(c, SARI, (0.5, H + 0.35, D / 2 + 0.15), (1.4, 0.32, 0.04))
    box(c, BEYAZ, (1.4, 1.35, -D / 2 + 0.07), (0.6, 0.8, 0.02))
    export(c, "otobus_duragi")

def hidrant():
    c = coll_new("hidrant")
    cyl(c, KIRMIZI, (0, 0.05, 0), 0.13, 0.1, seg=10)
    cyl(c, KIRMIZI, (0, 0.4, 0), 0.09, 0.62, seg=10)
    cyl(c, KIRMIZI, (0, 0.76, 0), 0.1, 0.1, seg=10, r2=0.05)
    for a in (0, math.pi / 2, math.pi):
        cyl(c, KIRMIZI, (math.sin(a) * 0.1, 0.5, math.cos(a) * 0.1), 0.04, 0.12, seg=8, axis='Z', yaw=a)
        cyl(c, KROM := M("km_krom", (0.85, 0.85, 0.86), 0.15, 1.0), (math.sin(a) * 0.17, 0.5, math.cos(a) * 0.17), 0.045, 0.02, seg=8, axis='Z', yaw=a)
    box(c, BEYAZ, (0, 0.62, 0.0), (0.2, 0.04, 0.2))
    export(c, "yangin_musluk")

def dur():
    c = coll_new("dur")
    cyl(c, GRI, (0, 1.25, 0), 0.035, 2.5, seg=8)
    seg = 8
    vs = []
    for k in range(seg):
        a = 2 * math.pi * (k + 0.5) / seg
        vs.append(G(math.cos(a) * 0.36, 2.5 + math.sin(a) * 0.36, 0.045))
    for k in range(seg):
        a = 2 * math.pi * (k + 0.5) / seg
        vs.append(G(math.cos(a) * 0.36, 2.5 + math.sin(a) * 0.36, 0.035))
    faces = [tuple(range(seg)), tuple(range(seg, 2 * seg))[::-1]] + [(k, (k + 1) % seg, seg + (k + 1) % seg, seg + k) for k in range(seg)]
    _obj(c, vs, faces, KIRMIZI)
    vs2 = [G(math.cos(2 * math.pi * (k + 0.5) / 8) * 0.38, 2.5 + math.sin(2 * math.pi * (k + 0.5) / 8) * 0.38, 0.03) for k in range(8)]
    vs2 += [G(math.cos(2 * math.pi * (k + 0.5) / 8) * 0.38, 2.5 + math.sin(2 * math.pi * (k + 0.5) / 8) * 0.38, 0.02) for k in range(8)]
    _obj(c, vs2, [tuple(range(8)), tuple(range(8, 16))[::-1]] + [(k, (k + 1) % 8, 8 + (k + 1) % 8, 8 + k) for k in range(8)], BEYAZ)
    export(c, "dur_levhasi")

def tabela():
    c = coll_new("tabela")
    cyl(c, GRI, (0, 1.5, 0), 0.04, 3.0, seg=8)
    sphere_cap = cyl(c, GRI, (0, 3.02, 0), 0.05, 0.04, seg=8)
    box(c, MAVI, (0.55, 2.75, 0), (1.0, 0.24, 0.025), bevel=0.01)
    box(c, BEYAZ, (0.55, 2.75, 0), (1.03, 0.27, 0.018))
    box(c, MAVI, (0, 2.45, 0.55), (0.025, 0.24, 1.0), bevel=0.01)
    box(c, BEYAZ, (0, 2.45, 0.55), (0.018, 0.27, 1.03))
    export(c, "sokak_tabelasi")

def bollard():
    c = coll_new("bollard")
    cyl(c, BEYAZ, (0, 0.45, 0), 0.07, 0.9, seg=10)
    cyl(c, KIRMIZI, (0, 0.78, 0), 0.072, 0.1, seg=10)
    cyl(c, KIRMIZI, (0, 0.6, 0), 0.072, 0.06, seg=10)
    cyl(c, BEYAZ, (0, 0.92, 0), 0.07, 0.04, seg=10, r2=0.04)
    export(c, "bollard")

def izgara():
    c = coll_new("izgara")
    S = 1.2
    for s in (-1, 1):
        box(c, DOKUM, (0, 0.01, s * (S / 2 - 0.04)), (S, 0.02, 0.08))
        box(c, DOKUM, (s * (S / 2 - 0.04), 0.01, 0), (0.08, 0.02, S))
    for k in range(-4, 5):
        if abs(k) <= 1:
            continue
        box(c, DOKUM, (k * 0.12, 0.01, 0), (0.03, 0.02, S - 0.1))
    # koruma kafesi
    for a in range(4):
        aa = a * math.pi / 2 + math.pi / 4
        tube(c, DOKUM, [(math.cos(aa) * 0.28, 0.0, math.sin(aa) * 0.28), (math.cos(aa) * 0.24, 1.5, math.sin(aa) * 0.24)], 0.015)
    for y in (0.6, 1.45):
        pts = [(math.cos(k * math.pi / 6) * (0.27 if y < 1 else 0.245), y, math.sin(k * math.pi / 6) * (0.27 if y < 1 else 0.245)) for k in range(13)]
        tube(c, DOKUM, pts, 0.012)
    export(c, "agac_izgarasi")

def arsa_levha():
    c = coll_new("arsa")
    for x in (-0.95, 0.95):
        box(c, GRI, (x, 1.0, 0), (0.07, 2.0, 0.07))
        box(c, BETON, (x, 0.08, 0), (0.25, 0.16, 0.25))
    box(c, BEYAZ, (0, 1.55, 0.0), (2.2, 1.1, 0.04), bevel=0.01)
    box(c, KIRMIZI, (0, 1.97, 0.022), (2.2, 0.26, 0.01))
    box(c, ANTRASIT, (0, 1.55, -0.03), (2.24, 1.14, 0.02))
    export(c, "arsa_levhasi")

def kazik():
    c = coll_new("kazik")
    box(c, BETON, (0, 0.3, 0), (0.18, 0.6, 0.18), bevel=0.015)
    box(c, TURUNCU, (0, 0.62, 0), (0.19, 0.08, 0.19))
    export(c, "arsa_kazigi")

for fn in (lamba, bank, cop, durak, hidrant, dur, tabela, bollard, izgara, arsa_levha, kazik):
    fn()
result = {"stats": STATS}
