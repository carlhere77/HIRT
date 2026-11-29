# HIRT v0.78.0 — köfteci, börekçi ve pastane ürünleri (Blender 5.x)
# Her ürün ayrı koleksiyonda modellenir; ürün fotoğrafı (640x320), ikon (256 → 128) ve .glb çıkarılır.
# Birimler metre; her modelin kökeni tabanın ortası (Godot'ta tezgâha/tabağa doğrudan oturur).
import bpy, math, os, random
from mathutils import Vector

OUT = r"C:\Users\muham\OneDrive\Desktop\HIRT-v0.24.3-Yeni\anim_blender\yemek"
os.makedirs(OUT, exist_ok=True)
random.seed(78)

SC_NAME = "HIRT_Yemek"
if SC_NAME in bpy.data.scenes:
    old = bpy.data.scenes[SC_NAME]
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.scenes.remove(old)
SC = bpy.data.scenes.new(SC_NAME)
bpy.context.window.scene = SC
SC.render.engine = 'BLENDER_EEVEE'
SC.render.resolution_percentage = 100
SC.view_settings.view_transform = 'AgX'
SC.view_settings.look = 'AgX - Medium High Contrast'

_mats = {}
def M(name, col, rough=0.6, metal=0.0, sss=0.0, coat=0.0):
    if name in _mats:
        return _mats[name]
    m = bpy.data.materials.new("y_" + name)
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = (*col, 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if "Subsurface Weight" in b.inputs:
        b.inputs["Subsurface Weight"].default_value = sss
    if "Coat Weight" in b.inputs:
        b.inputs["Coat Weight"].default_value = coat
    m.diffuse_color = (*col, 1.0)
    _mats[name] = m
    return m

def _link(o, coll):
    for c in o.users_collection:
        c.objects.unlink(o)
    coll.objects.link(o)

def _fin(o, coll, mat, sub=0, smooth=True, bevel=0.0):
    _link(o, coll)
    o.data.materials.clear()
    o.data.materials.append(mat)
    if bevel > 0:
        md = o.modifiers.new("bv", 'BEVEL'); md.width = bevel; md.segments = 3
    if sub:
        md = o.modifiers.new("ss", 'SUBSURF'); md.levels = sub; md.render_levels = sub
    if smooth:
        for p in o.data.polygons:
            p.use_smooth = True
    return o

def sph(coll, mat, loc, scale, seg=24, sub=0, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=seg // 2, radius=1.0, location=loc, rotation=rot)
    o = bpy.context.active_object; o.scale = scale
    return _fin(o, coll, mat, sub)

def cyl(coll, mat, loc, r, h, seg=32, rot=(0, 0, 0), bevel=0.0, r2=None):
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=seg, radius=r, depth=h, location=loc, rotation=rot)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r, radius2=r2, depth=h, location=loc, rotation=rot)
    o = bpy.context.active_object
    o = _fin(o, coll, mat, 0, True, bevel)
    for p in o.data.polygons:
        p.use_smooth = abs(p.normal.z) < 0.7
    return o

def box(coll, mat, loc, size, rot=(0, 0, 0), bevel=0.004, sub=0):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    o = bpy.context.active_object; o.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return _fin(o, coll, mat, sub, sub > 0, bevel)

def wedge(coll, mat, loc, r, h, ang, zrot=0.0, seg=10):
    # pasta dilimi: üçgen prizma (merkezden dışa açı kadar yay)
    import bmesh
    me = bpy.data.meshes.new("wedge")
    bm = bmesh.new()
    pts = [(0.0, 0.0)] + [(r * math.cos(-ang / 2 + ang * i / seg), r * math.sin(-ang / 2 + ang * i / seg)) for i in range(seg + 1)]
    bot = [bm.verts.new((x, y, 0.0)) for x, y in pts]
    top = [bm.verts.new((x, y, h)) for x, y in pts]
    bm.faces.new(list(reversed(bot)))
    bm.faces.new(top)
    n = len(pts)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((bot[i], bot[j], top[j], top[i]))
    bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("wedge", me)
    coll.objects.link(o)
    o.location = loc; o.rotation_euler = (0, 0, zrot)
    o.data.materials.append(mat)
    md = o.modifiers.new("bv", 'BEVEL'); md.width = 0.002; md.segments = 2
    return o

def noise_disp(o, strength=0.004, size=0.02):
    tex = bpy.data.textures.new("n_" + o.name, 'CLOUDS'); tex.noise_scale = size
    md = o.modifiers.new("dp", 'DISPLACE'); md.texture = tex; md.strength = strength; md.mid_level = 0.5

# ------------------------------------------------------------------ malzemeler
BREAD = M("ekmek", (0.7, 0.4, 0.13), 0.6, sss=0.1, coat=0.25)
BREAD_IN = M("ekmek_ic", (0.96, 0.88, 0.7), 0.9)
KOFTE = M("kofte", (0.28, 0.13, 0.06), 0.55, coat=0.2)
KOFTE_IZ = M("kofte_iz", (0.09, 0.04, 0.02), 0.6)
TOMATO = M("domates", (0.8, 0.08, 0.04), 0.3, sss=0.3, coat=0.4)
PEPPER = M("biber", (0.18, 0.5, 0.1), 0.35, coat=0.5)
PEPPER_K = M("kozbiber", (0.2, 0.28, 0.06), 0.45, coat=0.3)
ONION = M("sogan", (0.93, 0.85, 0.9), 0.4, sss=0.4)
SUMAC = M("sumak", (0.5, 0.08, 0.12), 0.8)
PLATE = M("tabak", (0.96, 0.96, 0.95), 0.18, coat=0.6)
PLATE_R = M("tabak_kenar", (0.65, 0.12, 0.1), 0.3)
RICE = M("pilav", (0.97, 0.94, 0.86), 0.7, sss=0.2)
PARS = M("maydanoz", (0.12, 0.42, 0.08), 0.6)
KASAR = M("kasar", (0.98, 0.78, 0.25), 0.35, sss=0.3, coat=0.3)
PASTRY = M("yufka", (0.9, 0.66, 0.3), 0.55)
PASTRY_D = M("yufka_koyu", (0.72, 0.42, 0.14), 0.55, coat=0.2)
CHEESE_W = M("beyaz_peynir", (0.97, 0.96, 0.9), 0.6, sss=0.2)
SPIN = M("ispanak", (0.12, 0.3, 0.06), 0.6)
MINCE = M("kiyma", (0.38, 0.2, 0.1), 0.8)
SESAME = M("susam", (0.95, 0.88, 0.7), 0.6)
NIGELLA = M("corek_otu", (0.05, 0.05, 0.05), 0.6)
OLIVE = M("zeytin", (0.06, 0.05, 0.05), 0.2, coat=0.6)
SPONGE = M("pandispanya", (0.95, 0.82, 0.55), 0.85)
SPONGE_C = M("kakao_kek", (0.28, 0.14, 0.07), 0.85)
CREAM = M("krema", (0.99, 0.97, 0.92), 0.45, sss=0.3)
CHOC = M("cikolata", (0.18, 0.08, 0.04), 0.25, coat=0.5)
STRAW = M("cilek", (0.85, 0.06, 0.12), 0.25, sss=0.3, coat=0.6)
PINK = M("pembe_krema", (0.98, 0.7, 0.75), 0.45, sss=0.3)
CHERRY = M("visne", (0.6, 0.02, 0.06), 0.15, coat=0.8)
PAPER = M("kagit", (0.98, 0.98, 0.97), 0.8)
GOLD = M("altin_kart", (0.85, 0.65, 0.25), 0.3, metal=0.8)

PRODUCTS = {}

def product(name):
    def deco(fn):
        PRODUCTS[name] = fn
        return fn
    return deco

def kofte_patty(coll, loc, rz=0.0, s=1.0, long=False):
    sc = (0.045 * s, 0.03 * s, 0.013 * s) if not long else (0.04 * s, 0.014 * s, 0.012 * s)
    o = sph(coll, KOFTE, (loc[0], loc[1], loc[2] + sc[2] * 0.8), sc, 20, 0, (0, 0, rz))
    noise_disp(o, 0.0025, 0.012)
    # ızgara izleri
    if not long:
        for k in (-1, 0, 1):
            b = box(coll, KOFTE_IZ, (loc[0], loc[1], loc[2] + sc[2] * 1.72), (0.005 * s, sc[1] * 1.1, 0.0016), (0, 0, rz + 0.4), 0.0)
            b.location.x += math.cos(rz) * k * 0.022 * s
            b.location.y += math.sin(rz) * k * 0.022 * s
    return o

def plate(coll, r=0.14):
    cyl(coll, PLATE, (0, 0, 0.006), r * 0.62, 0.012, 48, bevel=0.003)
    p = cyl(coll, PLATE, (0, 0, 0.014), r, 0.006, 64, r2=r * 0.98)
    cyl(coll, PLATE_R, (0, 0, 0.0175), r * 0.985, 0.0012, 64)
    cyl(coll, PLATE, (0, 0, 0.0182), r * 0.9, 0.0012, 64)
    return 0.019

def tomato_half(coll, loc):
    sph(coll, TOMATO, loc, (0.022, 0.022, 0.014), 20)

def green_pepper(coll, loc, rz, kozlu=False):
    o = cyl(coll, PEPPER_K if kozlu else PEPPER, loc, 0.009, 0.11, 16, (0, math.pi / 2, rz), r2=0.002)
    md = o.modifiers.new("bend", 'SIMPLE_DEFORM'); md.deform_method = 'BEND'; md.angle = 0.6
    return o

def parsley(coll, loc, n=6):
    for k in range(n):
        sph(coll, PARS, (loc[0] + random.uniform(-0.02, 0.02), loc[1] + random.uniform(-0.02, 0.02), loc[2] + 0.004), (0.008, 0.006, 0.003), 8)

def onion_rings(coll, loc, n=3):
    for k in range(n):
        bpy.ops.mesh.primitive_torus_add(major_radius=0.016 - k * 0.003, minor_radius=0.0018, location=(loc[0] + k * 0.006, loc[1], loc[2] + 0.002 + k * 0.001))
        _fin(bpy.context.active_object, coll, ONION)

# ------------------------------------------------------------------ köfteci
@product("kofte_ekmek")
def _(c):
    # yarım ekmek, boydan yarık; içinde köfteler, domates, biber, soğan
    for side in (-1, 1):
        o = sph(c, BREAD, (0, side * 0.012, 0.03), (0.13, 0.042, 0.032), 32, 1, (side * 0.32, 0, 0))
        noise_disp(o, 0.002, 0.03)
        b = sph(c, BREAD_IN, (0, side * 0.006, 0.033), (0.123, 0.03, 0.026), 24, 0, (side * 0.32, 0, 0))
    for k in range(4):
        kofte_patty(c, (-0.075 + k * 0.05, 0, 0.044), 0.0, 0.85)
    for k in range(3):
        o = cyl(c, TOMATO, (-0.05 + k * 0.05, 0.004, 0.06), 0.02, 0.005, 20, (math.pi / 2 - 0.3, 0, 0))
    green_pepper(c, (0.02, -0.01, 0.07), 0.05)
    onion_rings(c, (-0.08, 0.0, 0.058), 2)
    sph(c, SUMAC, (0.07, 0.0, 0.066), (0.012, 0.01, 0.002), 8)
    # kâğıt peçete
    box(c, PAPER, (0.05, 0, 0.018), (0.12, 0.1, 0.036), (0, 0, 0), 0.002)

@product("m_izgara_kofte")
def _(c):
    z = plate(c, 0.15)
    for k in range(6):
        kofte_patty(c, (0.02 + (k % 3) * 0.04, -0.035 + (k // 3) * 0.07, z), 1.57, 0.85)
    r = sph(c, RICE, (-0.06, 0.0, z + 0.004), (0.055, 0.06, 0.026), 24)
    noise_disp(r, 0.003, 0.006)
    green_pepper(c, (-0.02, -0.09, z + 0.01), 0.3, True)
    green_pepper(c, (-0.04, 0.09, z + 0.01), -0.4, True)
    tomato_half(c, (-0.11, 0.06, z + 0.008))
    onion_rings(c, (0.0, 0.0, z + 0.025), 2)
    parsley(c, (-0.08, -0.05, z), 5)

@product("m_kasarli_kofte")
def _(c):
    z = plate(c, 0.15)
    for k in range(4):
        x = -0.06 + k * 0.04
        kofte_patty(c, (x, 0.01, z), 1.57, 0.9)
        # eriyen kaşar (köftenin üstünde, kenarlardan sarkan)
        o = sph(c, KASAR, (x, 0.01, z + 0.024), (0.016, 0.026, 0.004), 20, 0, (0, 0, 0))
        md = o.modifiers.new("ss", 'SUBSURF'); md.levels = 1
    sph(c, RICE, (0.0, -0.08, z + 0.003), (0.07, 0.035, 0.018), 20)
    tomato_half(c, (0.09, 0.07, z + 0.008))
    green_pepper(c, (0.03, 0.08, z + 0.01), 0.2, True)
    parsley(c, (-0.09, 0.07, z), 4)

@product("m_inegol_kofte")
def _(c):
    z = plate(c, 0.15)
    for k in range(10):
        row = k // 5
        kofte_patty(c, (-0.07 + (k % 5) * 0.035, -0.02 + row * 0.04, z), 1.57 + random.uniform(-0.15, 0.15), 1.0, True)
    onion_rings(c, (0.07, -0.07, z + 0.003), 3)
    sph(c, SUMAC, (0.07, -0.07, z + 0.008), (0.02, 0.016, 0.002), 8)
    tomato_half(c, (-0.09, -0.08, z + 0.008))
    tomato_half(c, (-0.05, -0.1, z + 0.008))
    green_pepper(c, (0.02, 0.09, z + 0.01), 0.1)
    parsley(c, (0.08, 0.06, z), 6)

# ------------------------------------------------------------------ börekçi
def layered_slab(c, w, d, layers, cols, z0=0.0, h=0.006):
    z = z0
    for i in range(layers):
        box(c, cols[i % len(cols)], (0, 0, z + h / 2), (w, d, h), (0, 0, 0), 0.0015)
        z += h
    return z

@product("su_boregi")
def _(c):
    top = layered_slab(c, 0.1, 0.1, 6, [PASTRY, CHEESE_W, BREAD_IN], 0.0, 0.007)
    o = box(c, PASTRY_D, (0, 0, top + 0.002), (0.1, 0.1, 0.005), (0, 0, 0), 0.003, 1)
    noise_disp(o, 0.003, 0.015)
    for k in range(5):
        sph(c, PARS, (random.uniform(-0.03, 0.03), random.uniform(-0.03, 0.03), top + 0.004), (0.006, 0.004, 0.002), 8)
    box(c, PAPER, (0, 0, -0.001), (0.13, 0.13, 0.002), (0, 0, 0.2), 0.0)

@product("kiymali_borek")
def _(c):
    # kol böreği: sarmal rulo (spiral eğrisi + kalın profil)
    cu = bpy.data.curves.new("sarmal", 'CURVE'); cu.dimensions = '3D'
    sp = cu.splines.new('POLY')
    n = 90
    sp.points.add(n - 1)
    for i in range(n):
        t = i / (n - 1) * 3.2 * math.pi * 2 / 2
        r = 0.012 + 0.0095 * t / math.pi
        sp.points[i].co = (math.cos(t) * r, math.sin(t) * r, 0.0, 1)
    cu.bevel_depth = 0.0105; cu.bevel_resolution = 4; cu.fill_mode = 'FULL'
    o = bpy.data.objects.new("kol_boregi", cu); c.objects.link(o)
    o.location = (0, 0, 0.011)
    o.data.materials.append(PASTRY_D)
    o.scale = (1.0, 1.0, 1.15)
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.convert(target='MESH')
    noise_disp(o, 0.0015, 0.01)
    for k in range(40):
        a = random.uniform(0, math.tau); r = random.uniform(0.01, 0.07)
        sph(c, SESAME if k % 3 else NIGELLA, (math.cos(a) * r, math.sin(a) * r, 0.024), (0.0022, 0.0012, 0.0008), 6, 0, (0, 0, a))
    # kesilmiş dilim: kıyma görünen iç kesit
    box(c, PAPER, (0, 0, -0.001), (0.18, 0.18, 0.002), (0, 0, 0.4), 0.0)

@product("peynirli_borek")
def _(c):
    # muska börekleri: üçgen, susamlı, üçlü
    for k in range(3):
        a = k * math.tau / 3
        o = wedge(c, PASTRY, (math.cos(a) * 0.006, math.sin(a) * 0.006, 0.0), 0.062, 0.018, 0.95, a, 1)
        noise_disp(o, 0.0015, 0.01)
        md = o.modifiers.new("ss", 'SUBSURF'); md.levels = 2
        for p in o.data.polygons:
            p.use_smooth = True
        for s in range(10):
            rr = random.uniform(0.015, 0.04); aa = a + random.uniform(-0.25, 0.25)
            sph(c, SESAME if s % 4 else NIGELLA, (math.cos(aa) * rr, math.sin(aa) * rr, 0.019), (0.0022, 0.0012, 0.0008), 6, 0, (0, 0, aa))
    box(c, PAPER, (0, 0, -0.001), (0.15, 0.15, 0.002), (0, 0, 0.1), 0.0)

@product("ispanakli_borek")
def _(c):
    top = layered_slab(c, 0.1, 0.1, 5, [PASTRY, SPIN, CHEESE_W], 0.0, 0.007)
    o = box(c, PASTRY_D, (0, 0, top + 0.002), (0.1, 0.1, 0.005), (0, 0, 0), 0.003, 1)
    noise_disp(o, 0.003, 0.015)
    for k in range(25):
        sph(c, SESAME, (random.uniform(-0.045, 0.045), random.uniform(-0.045, 0.045), top + 0.0055), (0.0022, 0.0012, 0.0008), 6, 0, (0, 0, random.uniform(0, 3)))
    box(c, PAPER, (0, 0, -0.001), (0.13, 0.13, 0.002), (0, 0, -0.2), 0.0)

# ------------------------------------------------------------------ pastane
def slice_cake(c, cols, top_mat, deco):
    # tabak üstünde dilim pasta: katlar + üst kaplama + süs
    cyl(c, PLATE, (0, 0, 0.004), 0.075, 0.008, 48, bevel=0.002)
    z = 0.008
    for i, col in enumerate(cols):
        h = 0.016 if i % 2 == 0 else 0.007
        wedge(c, col, (-0.04, 0, z), 0.11, h, 0.75, 0.0)
        z += h
    t = wedge(c, top_mat, (-0.04, 0, z), 0.112, 0.006, 0.77, 0.0)
    deco(z + 0.006)

@product("cikolatali_dilim")
def _(c):
    def deco(z):
        sph(c, CHERRY, (0.045, 0, z + 0.008), (0.009, 0.009, 0.009), 16)
        for k in range(6):
            box(c, CHOC, (random.uniform(-0.02, 0.05), random.uniform(-0.015, 0.015), z + 0.002), (0.012, 0.003, 0.002), (0, 0, random.uniform(0, 3)), 0.0005)
    slice_cake(c, [SPONGE_C, CREAM, SPONGE_C, CREAM, SPONGE_C], CHOC, deco)

@product("cilekli_dilim")
def _(c):
    def deco(z):
        for k in range(3):
            sph(c, STRAW, (0.0 + k * 0.022, (k - 1) * 0.006, z + 0.009), (0.009, 0.009, 0.011), 16)
        sph(c, CREAM, (0.06, 0, z + 0.006), (0.008, 0.008, 0.008), 12)
    slice_cake(c, [SPONGE, PINK, SPONGE, CREAM, SPONGE], CREAM, deco)

@product("yas_pasta")
def _(c):
    cyl(c, GOLD, (0, 0, 0.002), 0.14, 0.004, 64)
    cyl(c, SPONGE_C, (0, 0, 0.004 + 0.035), 0.12, 0.07, 64, bevel=0.006)
    cyl(c, CHOC, (0, 0, 0.004 + 0.073), 0.122, 0.008, 64, bevel=0.004)
    for k in range(16):
        a = k * math.tau / 16
        sph(c, CREAM, (math.cos(a) * 0.105, math.sin(a) * 0.105, 0.088), (0.011, 0.011, 0.01), 12)
        if k % 2 == 0:
            sph(c, CHERRY, (math.cos(a) * 0.105, math.sin(a) * 0.105, 0.1), (0.007, 0.007, 0.007), 12)
    for k in range(24):
        a = k * math.tau / 24
        sph(c, CREAM, (math.cos(a) * 0.123, math.sin(a) * 0.123, 0.01), (0.008, 0.008, 0.007), 10)
    for k in range(5):
        a = k * math.tau / 5
        cyl(c, PINK, (math.cos(a) * 0.04, math.sin(a) * 0.04, 0.105), 0.003, 0.04, 10)

def bun_z(x, y):
    q = 1.0 - (x / 0.04) ** 2 - (y / 0.036) ** 2
    return 0.018 + 0.024 * math.sqrt(max(q, 0.0)) + 0.0005

def pogaca_bun(c, loc, s=1.0):
    o = sph(c, BREAD, (loc[0], loc[1], loc[2] + 0.018 * s), (0.04 * s, 0.036 * s, 0.024 * s), 32, 1)
    noise_disp(o, 0.0015, 0.02)
    return o

@product("pogaca_tepsi")
def _(c):
    # peynirli poğaça (vitrin tepsisi için tekil model)
    pogaca_bun(c, (0, 0, 0))
    for k in range(18):
        a = random.uniform(0, math.tau); r = random.uniform(0, 0.024)
        sph(c, NIGELLA, (math.cos(a) * r, math.sin(a) * r, bun_z(math.cos(a) * r, math.sin(a) * r)), (0.0018, 0.0011, 0.0008), 6, 0, (0, 0, a))

@product("zeytinli_pogaca")
def _(c):
    pogaca_bun(c, (0, 0, 0))
    for k in range(9):
        a = random.uniform(0, math.tau); r = random.uniform(0.004, 0.028)
        bpy.ops.mesh.primitive_torus_add(major_radius=0.0032, minor_radius=0.0015, location=(math.cos(a) * r, math.sin(a) * r, bun_z(math.cos(a) * r, math.sin(a) * r) - 0.001), rotation=(random.uniform(-0.3, 0.3), random.uniform(-0.3, 0.3), 0))
        _fin(bpy.context.active_object, c, OLIVE)

@product("kasarli_pogaca")
def _(c):
    pogaca_bun(c, (0, 0, 0))
    o = sph(c, KASAR, (0, 0, 0.037), (0.03, 0.027, 0.008), 24, 1)
    noise_disp(o, 0.002, 0.01)
    for k in range(8):
        a = k * math.tau / 8
        sph(c, KASAR, (math.cos(a) * 0.027, math.sin(a) * 0.024, 0.031), (0.006, 0.006, 0.009), 10)

# ------------------------------------------------------------------ çekim: ürün fotoğrafı ve ikon
def studio(target_size):
    coll = bpy.data.collections.new("studyo"); SC.collection.children.link(coll)
    # zemin: sıcak kum rengi masa örtüsü
    bpy.ops.mesh.primitive_plane_add(size=6, location=(0, 0, -0.0005))
    fl = bpy.context.active_object; _link(fl, coll)
    fl.data.materials.append(M("zemin", (0.32, 0.19, 0.1), 0.85))
    # ışıklar
    def light(kind, loc, energy, size, rot=None, col=(1, 1, 1)):
        ld = bpy.data.lights.new("l", kind); ld.energy = energy; ld.color = col
        if kind == 'AREA':
            ld.size = size
        lo = bpy.data.objects.new("l", ld); coll.objects.link(lo); lo.location = loc
        lo.rotation_euler = (Vector((0, 0, 0)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
        return lo
    s = target_size
    light('AREA', (s * 2.2, -s * 2.5, s * 3.0), 9.0, s * 2.5, col=(1.0, 0.93, 0.84))
    light('AREA', (-s * 3.0, -s * 1.0, s * 1.5), 2.5, s * 3, col=(0.8, 0.88, 1.0))
    light('AREA', (0, s * 3.0, s * 2.0), 5.0, s * 1.5)
    w = SC.world or bpy.data.worlds.new("w")
    SC.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.9, 0.86, 0.8, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.18
    return coll, fl

def frame_cam(coll, objs, aspect_w, aspect_h, elev=0.62, azim=-0.55, pad=1.18):
    mn = Vector((1e9, 1e9, 1e9)); mx = Vector((-1e9, -1e9, -1e9))
    dg = bpy.context.evaluated_depsgraph_get()
    for o in objs:
        if o.type not in ('MESH', 'CURVE') or (o.data.materials and o.data.materials[0] in (PAPER, GOLD)):
            continue
        oe = o.evaluated_get(dg)
        for v in oe.bound_box:
            p = oe.matrix_world @ Vector(v)
            mn = Vector(map(min, mn, p)); mx = Vector(map(max, mx, p))
    ctr = (mn + mx) / 2; rad = (mx - mn).length / 2
    cd = bpy.data.cameras.new("cam"); cd.lens = 70
    cam = bpy.data.objects.new("cam", cd); coll.objects.link(cam)
    dist = rad * pad / math.tan(math.atan(36 / 2 / cd.lens) * (min(aspect_w, aspect_h) / max(aspect_w, aspect_h) if aspect_w >= aspect_h else 1.0))
    d = Vector((math.cos(elev) * math.sin(azim), -math.cos(elev) * math.cos(azim), math.sin(elev)))
    cam.location = ctr + d * dist
    cam.rotation_euler = (ctr - cam.location).to_track_quat('-Z', 'Y').to_euler()
    SC.camera = cam
    return cam

# ------------------------------------------------------------------ v0.78.1: pide salonu
DOUGH = M("pide_hamur", (0.72, 0.4, 0.13), 0.5, sss=0.1, coat=0.3)
DOUGH_D = M("pide_kenar", (0.62, 0.33, 0.11), 0.5, coat=0.3)
EGG = M("yumurta", (1.0, 0.62, 0.05), 0.2, coat=0.6)
SUCUK = M("sucuk", (0.55, 0.1, 0.07), 0.4, coat=0.3)
BOARD = M("tahta", (0.45, 0.28, 0.13), 0.7)
BUTTER = M("tereyag", (0.95, 0.75, 0.3), 0.15, coat=0.8)

def boat(c, length, width, rim_h, floor_h, mat, closed=False, nu=28, nv=12):
    # pide gövdesi: uçları sivri, kenarları kalkık (açık) ya da üstü kapalı (Bafra) yassı kayık
    import bmesh
    me = bpy.data.meshes.new("pide")
    bm = bmesh.new()
    grid = []
    for i in range(nu + 1):
        u = i / nu
        wv = width * 0.5 * (math.sin(math.pi * u) ** 0.65)
        row = []
        for j in range(nv + 1):
            v = j / nv * 2.0 - 1.0
            y = v * wv
            if closed:
                h = floor_h + rim_h * math.sqrt(max(0.0, 1.0 - v * v)) * (math.sin(math.pi * u) ** 0.4)
            else:
                e = abs(v)
                h = floor_h + rim_h * (max(0.0, (e - 0.62) / 0.38) ** 0.6) * 1.0
                if e > 0.92:
                    h *= (1.0 - (e - 0.92) / 0.08 * 0.6)
                h *= (math.sin(math.pi * u) ** 0.25)
            row.append(bm.verts.new((length * (u - 0.5), y, h + 0.004)))
        grid.append(row)
    bot = [[bm.verts.new((grid[i][j].co.x, grid[i][j].co.y, 0.0)) for j in range(nv + 1)] for i in range(nu + 1)]
    for i in range(nu):
        for j in range(nv):
            bm.faces.new((grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]))
            bm.faces.new((bot[i][j + 1], bot[i + 1][j + 1], bot[i + 1][j], bot[i][j]))
    for i in range(nu):
        for j in (0, nv):
            a, b2 = grid[i][j], grid[i + 1][j]
            c2, d = bot[i + 1][j], bot[i][j]
            try:
                bm.faces.new((a, d, c2, b2) if j == 0 else (b2, c2, d, a))
            except ValueError:
                pass
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("pide", me); c.objects.link(o)
    o.data.materials.append(mat)
    md = o.modifiers.new("ss", 'SUBSURF'); md.levels = 2
    for p in o.data.polygons:
        p.use_smooth = True
    noise_disp(o, 0.0015, 0.02)
    return o

def board(c, length, width):
    box(c, BOARD, (0, 0, 0.006), (length, width, 0.012), (0, 0, 0), 0.004)
    return 0.012

def fill_patch(c, mat, length, width, z, h=0.004):
    o = sph(c, mat, (0, 0, z), (length * 0.4, width * 0.28, h), 32, 0)
    noise_disp(o, 0.002, 0.01)
    return o

def cut_lines(c, length, width, z, n=5):
    for k in range(1, n):
        x = length * (k / n - 0.5)
        box(c, M("kesik", (0.25, 0.12, 0.05), 0.9), (x, 0, z), (0.003, width * 0.6, 0.004), (0, 0, 0.12), 0.0)

def mince_bits(c, length, width, z, n=40, mats=None):
    mats = mats or [MINCE]
    for k in range(n):
        x = random.uniform(-length * 0.36, length * 0.36)
        y = random.uniform(-width * 0.2, width * 0.2) * math.sin(math.pi * (x / length + 0.5))
        sph(c, mats[k % len(mats)], (x, y, z), (0.006, 0.005, 0.003), 8)

@product("bafra_pidesi")
def _(c):
    z = board(c, 0.5, 0.14)
    L, W = 0.44, 0.075
    b = boat(c, L, W, 0.014, 0.004, DOUGH, True)
    b.location.z = z
    # tereyağı parlaklığı, dilim kesikleri ve araları açılan dilimlerden görünen kıyma
    o = sph(c, BUTTER, (0, 0, z + 0.0185), (L * 0.33, W * 0.18, 0.0012), 24)
    for k in range(1, 7):
        x = L * (k / 7 - 0.5)
        box(c, MINCE, (x, 0, z + 0.012), (0.006, W * 0.62, 0.016), (0, 0, 0), 0.002)
    for k in range(6):
        sph(c, PARS, (random.uniform(-0.15, 0.15), random.uniform(-0.01, 0.01), z + 0.02), (0.006, 0.004, 0.002), 8)

@product("kiymali_pide")
def _(c):
    z = board(c, 0.42, 0.18)
    L, W = 0.36, 0.13
    boat(c, L, W, 0.012, 0.004, DOUGH, False).location.z = z
    fill_patch(c, MINCE, L, W, z + 0.009)
    mince_bits(c, L, W, z + 0.012, 30, [TOMATO, PEPPER, MINCE])
    cut_lines(c, L, W, z + 0.016)

@product("kasarli_pide")
def _(c):
    z = board(c, 0.42, 0.18)
    L, W = 0.36, 0.13
    boat(c, L, W, 0.012, 0.004, DOUGH, False).location.z = z
    k = fill_patch(c, KASAR, L, W, z + 0.009, 0.005)
    sph(c, CHEESE_W, (0, 0, z + 0.013), (0.03, 0.026, 0.003), 16)
    sph(c, EGG, (0, 0, z + 0.016), (0.014, 0.014, 0.006), 16)
    cut_lines(c, L, W, z + 0.016)

@product("kusbasili_pide")
def _(c):
    z = board(c, 0.42, 0.18)
    L, W = 0.36, 0.13
    boat(c, L, W, 0.012, 0.004, DOUGH, False).location.z = z
    fill_patch(c, MINCE, L, W, z + 0.008, 0.003)
    for k in range(18):
        x = random.uniform(-L * 0.33, L * 0.33)
        y = random.uniform(-W * 0.18, W * 0.18) * math.sin(math.pi * (x / L + 0.5))
        box(c, KOFTE, (x, y, z + 0.014), (0.014, 0.012, 0.01), (0, 0, random.uniform(0, 3)), 0.003)
    mince_bits(c, L, W, z + 0.016, 14, [PEPPER, TOMATO])
    cut_lines(c, L, W, z + 0.02)

@product("karisik_pide")
def _(c):
    z = board(c, 0.42, 0.18)
    L, W = 0.36, 0.13
    boat(c, L, W, 0.012, 0.004, DOUGH, False).location.z = z
    fill_patch(c, KASAR, L, W, z + 0.009, 0.004)
    mince_bits(c, L, W, z + 0.012, 18, [MINCE])
    for k in range(9):
        x = -L * 0.3 + k * L * 0.075
        cyl(c, SUCUK, (x, (k % 2 - 0.5) * 0.02, z + 0.014), 0.011, 0.003, 16)
    sph(c, EGG, (0.0, 0, z + 0.017), (0.012, 0.012, 0.005), 16)
    cut_lines(c, L, W, z + 0.018)

done = []
ONLY = globals().get("ONLY")
for name, fn in PRODUCTS.items():
    if ONLY and name not in ONLY:
        continue
    coll = bpy.data.collections.new("p_" + name); SC.collection.children.link(coll)
    fn(coll)
    objs = list(coll.objects)
    # glb (stüdyo hariç)
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), use_selection=True, export_apply=True, export_format='GLB', export_yup=True)
    size = max(max(o.dimensions) for o in objs if o.type == 'MESH')
    st, floor = studio(0.25)
    # fotoğraf 640x320
    SC.render.resolution_x = 640; SC.render.resolution_y = 320
    SC.render.film_transparent = False
    cam = frame_cam(st, objs, 640, 320, 0.6, -0.5, 0.8)
    SC.render.filepath = os.path.join(OUT, "foto_" + name + ".png")
    bpy.ops.render.render(write_still=True)
    # ikon 256 kare, şeffaf zemin
    floor.hide_render = True
    bpy.data.objects.remove(cam, do_unlink=True)
    SC.render.resolution_x = 256; SC.render.resolution_y = 256
    SC.render.film_transparent = True
    cam = frame_cam(st, objs, 256, 256, 0.72, -0.4, 0.95)
    SC.render.filepath = os.path.join(OUT, "ikon_" + name + ".png")
    bpy.ops.render.render(write_still=True)
    # temizle
    for o in list(st.objects) + objs:
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(st)
    bpy.data.collections.remove(coll)
    done.append(name)

result = {"done": done, "out": OUT}
