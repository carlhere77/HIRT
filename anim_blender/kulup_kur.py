# HIRT v0.78.0 — mahalle futbol kulüpleri (Blender 5.x)
# Üç kulübün arması (PNG), yedek kulübesi, antrenman konisi, slalom çubuğu, mini antrenman kalesi, top filesi ve
# skor tabelası (.glb). Birimler metre; kökenler tabanın ortası. Godot'ta koltuk malzemesi ("y_koltuk") kulüp rengine boyanır.
import bpy, math, os
from mathutils import Vector

OUT = r"C:\Users\muham\OneDrive\Desktop\HIRT-v0.24.3-Yeni\anim_blender\kulup"
os.makedirs(OUT, exist_ok=True)

SC_NAME = "HIRT_Kulup"
if SC_NAME in bpy.data.scenes:
    old = bpy.data.scenes[SC_NAME]
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.scenes.remove(old)
SC = bpy.data.scenes.new(SC_NAME)
bpy.context.window.scene = SC
SC.render.engine = 'BLENDER_EEVEE'
SC.view_settings.view_transform = 'Standard'

FONT = None
for fp in (r"C:\Windows\Fonts\arialbd.ttf", r"C:\Windows\Fonts\segoeuib.ttf"):
    if os.path.exists(fp):
        FONT = bpy.data.fonts.load(fp, check_existing=True)
        break

_mats = {}
def M(name, col, rough=0.5, metal=0.0, emit=0.0, alpha=1.0):
    key = name
    if key in _mats:
        return _mats[key]
    m = bpy.data.materials.new("y_" + name)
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
    _mats[key] = m
    return m

def _link(o, coll):
    for c in o.users_collection:
        c.objects.unlink(o)
    coll.objects.link(o)

def _fin(o, coll, mat, bevel=0.0, smooth=False):
    _link(o, coll)
    o.data.materials.clear()
    o.data.materials.append(mat)
    if bevel > 0:
        md = o.modifiers.new("bv", 'BEVEL'); md.width = bevel; md.segments = 2
    if smooth:
        for p in o.data.polygons:
            p.use_smooth = True
    return o

def box(coll, mat, loc, size, rot=(0, 0, 0), bevel=0.01):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    o = bpy.context.active_object; o.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return _fin(o, coll, mat, bevel)

def cyl(coll, mat, loc, r, h, seg=24, rot=(0, 0, 0), r2=None):
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=seg, radius=r, depth=h, location=loc, rotation=rot)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r, radius2=r2, depth=h, location=loc, rotation=rot)
    o = bpy.context.active_object
    _fin(o, coll, mat)
    for p in o.data.polygons:
        p.use_smooth = abs(p.normal.z) < 0.7
    return o

def tube(coll, mat, pts, r=0.025):
    cu = bpy.data.curves.new("boru", 'CURVE'); cu.dimensions = '3D'
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        sp.points[i].co = (*p, 1)
    cu.bevel_depth = r; cu.bevel_resolution = 3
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
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), use_selection=True, export_apply=True, export_format='GLB', export_yup=True)

def new_coll(name):
    c = bpy.data.collections.new(name); SC.collection.children.link(c)
    return c

def clear(coll):
    for o in list(coll.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(coll)

# ------------------------------------------------------------------ armalar
CLUBS = [
    ("batitepe", "BGB", "1968", (0.78, 0.08, 0.08), (0.97, 0.97, 0.95)),
    ("bulvar", "BGF", "1981", (0.06, 0.13, 0.4), (0.97, 0.8, 0.1)),
    ("guneyyamac", "GYS", "1975", (0.08, 0.42, 0.18), (0.97, 0.97, 0.95)),
]

def shield_mesh(coll, mat, scale, z, name="kalkan"):
    import bmesh
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    right = [(1.0, 1.0)] + [(1.0, 1.0 - 1.1 * i / 8) for i in range(1, 9)]
    for i in range(1, 17):
        a = i / 16 * math.pi / 2
        right.append((math.cos(a), -0.1 - math.sin(a) * 1.1))
    left = [(-x, y) for (x, y) in reversed(right[:-1])]
    poly = right + left
    vs = [bm.verts.new((x * scale, y * scale, z)) for x, y in poly]
    bm.faces.new(vs)
    bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); coll.objects.link(o)
    o.data.materials.append(mat)
    sol = o.modifiers.new("kal", 'SOLIDIFY'); sol.thickness = 0.06 * scale
    return o

def text(coll, mat, s, loc, size, extrude=0.03):
    cu = bpy.data.curves.new("yazi", 'FONT')
    cu.body = s; cu.size = size; cu.extrude = extrude
    cu.align_x = 'CENTER'; cu.align_y = 'CENTER'
    if FONT:
        cu.font = FONT
    o = bpy.data.objects.new("yazi", cu); coll.objects.link(o)
    o.location = loc
    o.data.materials.append(mat)
    return o

def ball(coll, loc, r):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=r, location=loc)
    o = bpy.context.active_object
    _fin(o, coll, M("top_beyaz", (0.97, 0.97, 0.97), 0.4))
    o.data.materials.append(M("top_siyah", (0.04, 0.04, 0.04), 0.4))
    for i, p in enumerate(o.data.polygons):
        p.material_index = 1 if i % 4 == 0 else 0
    md = o.modifiers.new("ss", 'SUBSURF'); md.levels = 2
    return o

def crest(cid, ini, year, c1, c2):
    coll = new_coll("arma_" + cid)
    gold = M("altin", (0.85, 0.66, 0.2), 0.3, 0.9)
    shield_mesh(coll, gold, 1.08, -0.03, "kenar")
    shield_mesh(coll, M("a1_" + cid, c1, 0.4), 1.0, 0.0)
    # dikey şeritler (ikinci renk)
    for k in (-0.5, 0.0, 0.5):
        box(coll, M("a2_" + cid, c2, 0.4), (k, -0.12, 0.07), (0.22, 1.9, 0.02), bevel=0.0)
    # üst bant: baş harfler
    box(coll, M("a1b_" + cid, tuple(x * 0.7 for x in c1), 0.4), (0, 0.72, 0.09), (2.0, 0.5, 0.03), bevel=0.01)
    text(coll, M("a2t_" + cid, c2, 0.3), ini, (0, 0.72, 0.11), 0.42)
    # top ve yıldız, kuruluş yılı
    ball(coll, (0, -0.25, 0.25), 0.32)
    text(coll, gold, year, (0, -0.85, 0.11), 0.22)
    for sx in (-0.62, 0.62):
        bpy.ops.mesh.primitive_circle_add(vertices=10, radius=0.11, fill_type='NGON', location=(sx, 0.25, 0.1))
        st = bpy.context.active_object
        for i, v in enumerate(st.data.vertices):
            if i % 2 == 1:
                v.co *= 0.45
        _fin(st, coll, gold)
    # kamera: üstten ortografik, şeffaf zemin
    cd = bpy.data.cameras.new("cam"); cd.type = 'ORTHO'; cd.ortho_scale = 2.7
    cam = bpy.data.objects.new("cam", cd); coll.objects.link(cam)
    cam.location = (0, -0.05, 5); SC.camera = cam
    ld = bpy.data.lights.new("sun", 'SUN'); ld.energy = 3.5
    lo = bpy.data.objects.new("sun", ld); coll.objects.link(lo); lo.rotation_euler = (0.5, -0.4, 0.2)
    ld2 = bpy.data.lights.new("sun2", 'SUN'); ld2.energy = 1.2
    lo2 = bpy.data.objects.new("sun2", ld2); coll.objects.link(lo2); lo2.rotation_euler = (-0.6, 0.5, 0)
    w = SC.world or bpy.data.worlds.new("w"); SC.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.5
    SC.render.resolution_x = 256; SC.render.resolution_y = 256
    SC.render.film_transparent = True
    SC.render.filepath = os.path.join(OUT, "arma_" + cid + ".png")
    bpy.ops.render.render(write_still=True)
    clear(coll)

for c in CLUBS:
    crest(*c)

# ------------------------------------------------------------------ yedek kulübesi (pleksi çatılı, 6 koltuk)
METAL = M("metal", (0.75, 0.76, 0.78), 0.3, 0.9)
DARK = M("koyu", (0.12, 0.12, 0.13), 0.6)
SEAT = M("koltuk", (0.8, 0.8, 0.8), 0.45)        # Godot'ta kulüp rengine boyanır
PLEX = M("pleksi", (0.75, 0.85, 0.9), 0.05, alpha=0.35)
CONC = M("beton", (0.62, 0.62, 0.6), 0.9)

coll = new_coll("kulube")
L, D, H = 3.4, 1.1, 2.1
box(coll, CONC, (0, 0, 0.05), (L, D, 0.1), bevel=0.0)
for sx in (-L / 2 + 0.05, L / 2 - 0.05):
    tube(coll, METAL, [(sx, -D / 2 + 0.05, 0.1), (sx, -D / 2 + 0.05, H), (sx, D / 2 - 0.05, H - 0.25), (sx, D / 2 - 0.05, 0.1)], 0.03)
tube(coll, METAL, [(-L / 2 + 0.05, -D / 2 + 0.05, H), (L / 2 - 0.05, -D / 2 + 0.05, H)], 0.03)
tube(coll, METAL, [(-L / 2 + 0.05, D / 2 - 0.05, H - 0.25), (L / 2 - 0.05, D / 2 - 0.05, H - 0.25)], 0.03)
# pleksi arka, yanlar ve eğimli çatı
box(coll, PLEX, (0, -D / 2 + 0.05, H / 2 + 0.05), (L - 0.1, 0.012, H - 0.1), bevel=0.0)
for sx in (-L / 2 + 0.05, L / 2 - 0.05):
    box(coll, PLEX, (sx, 0, H / 2), (0.012, D - 0.1, H - 0.4), bevel=0.0)
roof = box(coll, PLEX, (0, 0, H - 0.12), (L, D + 0.15, 0.012), (math.atan2(0.25, D), 0, 0), bevel=0.0)
# koltuklar: kova koltuk (oturak + sırt), siyah ayaklı ray
tube(coll, DARK, [(-L / 2 + 0.2, -0.15, 0.32), (L / 2 - 0.2, -0.15, 0.32)], 0.025)
for k in range(6):
    x = -L / 2 + 0.38 + k * (L - 0.76) / 5
    box(coll, SEAT, (x, -0.1, 0.45), (0.44, 0.42, 0.06), bevel=0.02)
    box(coll, SEAT, (x, -0.33, 0.75), (0.44, 0.06, 0.55), (-0.12, 0, 0), bevel=0.02)
    cyl(coll, DARK, (x, -0.15, 0.2), 0.03, 0.22)
export(coll, "yedek_kulubesi")
clear(coll)

# ------------------------------------------------------------------ antrenman konisi, slalom çubuğu, top filesi
ORANGE = M("turuncu", (0.98, 0.42, 0.05), 0.45)
YELLOW = M("sari", (0.98, 0.85, 0.08), 0.45)
WHITE = M("beyaz", (0.96, 0.96, 0.95), 0.4)
coll = new_coll("koni")
cyl(coll, ORANGE, (0, 0, 0.012), 0.11, 0.024, 4, (0, 0, math.pi / 4))
cyl(coll, ORANGE, (0, 0, 0.17), 0.07, 0.3, 20, r2=0.012)
cyl(coll, WHITE, (0, 0, 0.17), 0.05, 0.05, 20, r2=0.042)
export(coll, "koni")
clear(coll)

coll = new_coll("cubuk")
cyl(coll, DARK, (0, 0, 0.02), 0.12, 0.04, 16)
cyl(coll, YELLOW, (0, 0, 0.82), 0.016, 1.6, 12)
for k in range(4):
    cyl(coll, DARK, (0, 0, 0.3 + k * 0.38), 0.0175, 0.12, 12)
export(coll, "slalom_cubugu")
clear(coll)

NET = M("file", (0.92, 0.92, 0.92), 0.8, alpha=0.5)
coll = new_coll("filet")
bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10, radius=0.35, location=(0, 0, 0.32))
bag = bpy.context.active_object; bag.scale = (1, 1, 0.95); _fin(bag, coll, NET, smooth=True)
for k in range(7):
    a = k * math.tau / 7
    ball(coll, (math.cos(a) * 0.17, math.sin(a) * 0.17, 0.12 + (k % 2) * 0.2), 0.11)
ball(coll, (0, 0, 0.42), 0.11)
tube(coll, WHITE, [(0, 0, 0.66), (0.05, 0, 0.78), (0, 0, 0.88)], 0.008)
export(coll, "top_filesi")
clear(coll)

# ------------------------------------------------------------------ mini antrenman kalesi (1,8 x 1,2 m)
coll = new_coll("mini_kale")
W2, H2, Dp = 1.8, 1.2, 0.8
tube(coll, WHITE, [(-W2 / 2, 0, 0), (-W2 / 2, 0, H2), (W2 / 2, 0, H2), (W2 / 2, 0, 0)], 0.035)
tube(coll, WHITE, [(-W2 / 2, 0, 0.02), (-W2 / 2, -Dp, 0.02), (W2 / 2, -Dp, 0.02), (W2 / 2, 0, 0.02)], 0.025)
for sx in (-W2 / 2, W2 / 2):
    tube(coll, WHITE, [(sx, 0, H2), (sx, -Dp, 0.02)], 0.025)
box(coll, NET, (0, -Dp / 2, H2 / 2), (W2, 0.01, H2 * 1.1), (math.atan2(Dp, H2), 0, 0), bevel=0.0)
for sx in (-W2 / 2, W2 / 2):
    import bmesh
    me = bpy.data.meshes.new("yan")
    bm = bmesh.new()
    v = [bm.verts.new((sx, 0, 0.02)), bm.verts.new((sx, 0, H2)), bm.verts.new((sx, -Dp, 0.02))]
    bm.faces.new(v); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("yan", me); coll.objects.link(o); o.data.materials.append(NET)
export(coll, "mini_kale")
clear(coll)

# ------------------------------------------------------------------ skor tabelası (iki ayaklı, ekran yüzeyi Godot'ta yazıyla dolar)
coll = new_coll("skor")
for sx in (-1.3, 1.3):
    cyl(coll, METAL, (sx, 0, 1.4), 0.06, 2.8, 16)
box(coll, DARK, (0, 0, 2.9), (3.2, 0.2, 1.1), bevel=0.03)
box(coll, M("ekran", (0.02, 0.03, 0.05), 0.2), (0, 0.105, 2.9), (3.0, 0.01, 0.95), bevel=0.0)
box(coll, M("ust_bant", (0.85, 0.66, 0.2), 0.3, 0.9), (0, 0.0, 3.5), (3.2, 0.22, 0.12), bevel=0.02)
export(coll, "skor_tabelasi")
clear(coll)

result = {"ok": True, "out": OUT, "font": FONT.name if FONT else None}
