# HIRT v0.78.1 — dövüş salonu (Blender 5.x)
# Ring, ağır boks torbası (kökeni tavan kancası: Godot'ta sarkaç fiziğiyle sallanır), tavan rayı, koşu bandı,
# eldiven/sargı rafı ve oyuncunun ellerine birebir oturan boks eldiveni ile el sargısı.
# Eldiven ve sargı, oyunun iskeletli elinden (el_blender/HIRT_el.blend) yumruk pozunda türetilir:
#   eldiven = yumruğun üstüne sarılan kalın dolgu (shrinkwrap + ofset) + bilek manşeti,
#   sargı   = avuç, boğum ve bilek bölgesinin 2,5 mm şişirilmiş kabuğu.
# Bu yüzden el kökü uzayında dışa aktarılır; Godot'ta el düğümüne kimlik dönüşümüyle eklenir.
import bpy, math, os, random
from mathutils import Vector

ROOT = r"C:\Users\muham\OneDrive\Desktop\HIRT-v0.24.3-Yeni"
OUT = os.path.join(ROOT, "anim_blender", "dovus")
HAND_BLEND = os.path.join(ROOT, "el_blender", "HIRT_el.blend")
os.makedirs(OUT, exist_ok=True)
random.seed(781)

SC_NAME = "HIRT_Dovus"
if SC_NAME in bpy.data.scenes:
    old = bpy.data.scenes[SC_NAME]
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.scenes.remove(old)
SC = bpy.data.scenes.new(SC_NAME)
bpy.context.window.scene = SC
SC.render.engine = 'BLENDER_EEVEE'
SC.view_settings.view_transform = 'AgX'

FONT = None
for fp in (r"C:\Windows\Fonts\arialbd.ttf", r"C:\Windows\Fonts\impact.ttf"):
    if os.path.exists(fp):
        FONT = bpy.data.fonts.load(fp, check_existing=True)
        break

_mats = {}
def M(name, col, rough=0.5, metal=0.0, coat=0.0, alpha=1.0, emit=0.0):
    if name in _mats:
        return _mats[name]
    m = bpy.data.materials.new("y_" + name)
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = (*col, 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if "Coat Weight" in b.inputs:
        b.inputs["Coat Weight"].default_value = coat
    if emit > 0:
        b.inputs["Emission Color"].default_value = (*col, 1.0)
        b.inputs["Emission Strength"].default_value = emit
    if alpha < 1.0:
        b.inputs["Alpha"].default_value = alpha
    m.diffuse_color = (*col, alpha)
    _mats[name] = m
    return m

def new_coll(name):
    c = bpy.data.collections.new(name); SC.collection.children.link(c)
    return c

def clear(coll):
    for o in list(coll.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(coll)

def _link(o, coll):
    for c in o.users_collection:
        c.objects.unlink(o)
    coll.objects.link(o)

def _fin(o, coll, mat, bevel=0.0, smooth=False):
    _link(o, coll)
    o.data.materials.clear(); o.data.materials.append(mat)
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

def cyl(coll, mat, loc, r, h, seg=24, rot=(0, 0, 0), r2=None, bevel=0.0):
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=seg, radius=r, depth=h, location=loc, rotation=rot)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r, radius2=r2, depth=h, location=loc, rotation=rot)
    o = bpy.context.active_object
    _fin(o, coll, mat, bevel)
    for p in o.data.polygons:
        p.use_smooth = abs(p.normal.z) < 0.7
    return o

def sph(coll, mat, loc, scale, seg=24):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=seg // 2, radius=1.0, location=loc)
    o = bpy.context.active_object; o.scale = scale
    return _fin(o, coll, mat, smooth=True)

def tube(coll, mat, pts, r=0.02, res=3):
    cu = bpy.data.curves.new("boru", 'CURVE'); cu.dimensions = '3D'
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        sp.points[i].co = (*p, 1)
    cu.bevel_depth = r; cu.bevel_resolution = res
    tmp = bpy.data.objects.new("tmp", cu); coll.objects.link(tmp)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(tmp, do_unlink=True)
    o = bpy.data.objects.new("boru", me); coll.objects.link(o)
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def text(coll, mat, s, loc, size, rot=(math.pi / 2, 0, 0), extrude=0.004):
    cu = bpy.data.curves.new("yazi", 'FONT'); cu.body = s; cu.size = size; cu.extrude = extrude
    cu.align_x = 'CENTER'; cu.align_y = 'CENTER'
    if FONT:
        cu.font = FONT
    o = bpy.data.objects.new("yazi", cu); coll.objects.link(o)
    o.location = loc; o.rotation_euler = rot
    o.data.materials.append(mat)
    return o

def bake(o, coll):
    # değiştiricileri uygulanmış, eğrileri örgüye çevrilmiş kopya (glTF için sade örgü)
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    n = bpy.data.objects.new(o.name + "_b", me); coll.objects.link(n)
    n.matrix_world = o.matrix_world.copy()
    return n

def export(coll, name):
    bpy.context.view_layer.update()
    for o in SC.objects:
        o.select_set(False)
    objs = [o for o in coll.objects if o.type in ('MESH', 'CURVE', 'FONT')]
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), use_selection=True, export_apply=True,
                              export_format='GLB', export_yup=True, export_animations=False, export_skins=False)

def studio_shot(coll, name, w=640, h=320, elev=0.55, azim=-0.6, pad=0.85, bg=(0.18, 0.18, 0.2), transparent=False):
    objs = [o for o in coll.objects if o.type in ('MESH', 'FONT')]
    dg = bpy.context.evaluated_depsgraph_get()
    mn = Vector((1e9, 1e9, 1e9)); mx = Vector((-1e9, -1e9, -1e9))
    for o in objs:
        oe = o.evaluated_get(dg)
        for v in oe.bound_box:
            p = oe.matrix_world @ Vector(v)
            mn = Vector(map(min, mn, p)); mx = Vector(map(max, mx, p))
    ctr = (mn + mx) / 2; rad = (mx - mn).length / 2
    st = new_coll("studyo_" + name)
    bpy.ops.mesh.primitive_plane_add(size=20, location=(ctr.x, ctr.y, mn.z - 0.0005))
    fl = bpy.context.active_object; _link(fl, st)
    fl.data.materials.append(M("zemin_st", bg, 0.8))
    fl.hide_render = transparent
    def light(loc, e, size, col=(1, 1, 1)):
        ld = bpy.data.lights.new("l", 'AREA'); ld.energy = e; ld.size = size; ld.color = col
        lo = bpy.data.objects.new("l", ld); st.objects.link(lo); lo.location = ctr + Vector(loc)
        lo.rotation_euler = (ctr - lo.location).to_track_quat('-Z', 'Y').to_euler()
    s = max(rad, 0.05)
    k = (s / 0.25) ** 2
    light((s * 2.2, -s * 2.5, s * 3.0), 9.0 * k, s * 2.5, (1.0, 0.94, 0.86))
    light((-s * 3.0, -s * 1.0, s * 1.5), 2.5 * k, s * 3, (0.8, 0.88, 1.0))
    light((0, s * 3.0, s * 2.0), 5.0 * k, s * 1.5)
    wd = SC.world or bpy.data.worlds.new("w"); SC.world = wd; wd.use_nodes = True
    wd.node_tree.nodes["Background"].inputs[0].default_value = (*bg, 1)
    wd.node_tree.nodes["Background"].inputs[1].default_value = 0.25
    cd = bpy.data.cameras.new("cam"); cd.lens = 70
    cam = bpy.data.objects.new("cam", cd); st.objects.link(cam)
    t = 18.0 / cd.lens * (min(w, h) / max(w, h))
    dist = rad * pad / t
    d = Vector((math.cos(elev) * math.sin(azim), -math.cos(elev) * math.cos(azim), math.sin(elev)))
    cam.location = ctr + d * dist
    cam.rotation_euler = (ctr - cam.location).to_track_quat('-Z', 'Y').to_euler()
    SC.camera = cam
    SC.render.resolution_x = w; SC.render.resolution_y = h
    SC.render.film_transparent = transparent
    SC.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    clear(st)

# ------------------------------------------------------------------ malzemeler
GLOVE_R = M("eldiven_kirmizi", (0.62, 0.03, 0.04), 0.32, coat=0.6)
GLOVE_W = M("eldiven_beyaz", (0.93, 0.93, 0.9), 0.4, coat=0.3)
GLOVE_K = M("eldiven_siyah", (0.04, 0.04, 0.045), 0.35, coat=0.5)
WRAP = M("sargi_kumas", (0.72, 0.06, 0.08), 0.85)
WRAP_W = M("sargi_beyaz", (0.92, 0.92, 0.9), 0.85)
LEATHER = M("torba_deri", (0.08, 0.08, 0.09), 0.38, coat=0.4)
LEATHER_R = M("torba_kirmizi", (0.6, 0.05, 0.05), 0.4, coat=0.4)
STITCH = M("dikis", (0.75, 0.72, 0.62), 0.7)
CHAIN = M("zincir", (0.68, 0.69, 0.72), 0.25, metal=0.95)
STEEL = M("celik", (0.55, 0.56, 0.6), 0.3, metal=0.9)
BLACK = M("siyah", (0.05, 0.05, 0.055), 0.5)
CANVAS = M("ring_bezi", (0.62, 0.68, 0.74), 0.85)
APRON = M("ring_etek", (0.08, 0.1, 0.2), 0.7)
ROPE_R = M("halat_kirmizi", (0.75, 0.05, 0.06), 0.45)
ROPE_W = M("halat_beyaz", (0.92, 0.92, 0.9), 0.45)
ROPE_B = M("halat_mavi", (0.05, 0.15, 0.6), 0.45)
PAD_R = M("kose_kirmizi", (0.75, 0.05, 0.06), 0.4, coat=0.4)
PAD_B = M("kose_mavi", (0.05, 0.18, 0.65), 0.4, coat=0.4)
PAD_W = M("kose_beyaz", (0.92, 0.92, 0.9), 0.4, coat=0.4)
GOLD = M("altin", (0.85, 0.66, 0.2), 0.3, metal=0.9)
SCREEN = M("ekran", (0.2, 0.6, 1.0), 0.2, emit=1.5)
RUBBER = M("kaucuk", (0.07, 0.07, 0.075), 0.9)
WOOD = M("raf_tahta", (0.42, 0.27, 0.15), 0.6)
PEG = M("delikli_pano", (0.85, 0.8, 0.7), 0.8)

report = {}

# ------------------------------------------------------------------ 1) elden türetilen eldiven ve sargı
def hand_fist(tag):
    # el ve iskeleti HIRT_el.blend'den ekle, yumruk pozunu uygula, pozlanmış örgüyü sabit nesne olarak al
    names = [tag + "_el", tag + "_iskelet"]
    with bpy.data.libraries.load(HAND_BLEND, link=False) as (src, dst):
        dst.objects = [n for n in src.objects if n in names]
        dst.actions = [n for n in src.actions if n == tag + "_grip_fist"]
    coll = new_coll("el_" + tag)
    ob = arm = None
    for o in dst.objects:
        if o is None:
            continue
        coll.objects.link(o)
        if o.type == 'ARMATURE':
            arm = o
        else:
            ob = o
    act = dst.actions[0]
    arm.animation_data_create()
    for tr in list(arm.animation_data.nla_tracks):
        arm.animation_data.nla_tracks.remove(tr)
    arm.animation_data.action = act
    try:
        slot = act.slots[0] if hasattr(act, "slots") and len(act.slots) else None
        if slot is not None:
            arm.animation_data.action_slot = slot
    except Exception:
        pass
    SC.frame_set(1)
    bpy.context.view_layer.update()
    fist = bake(ob, coll)
    fist.name = tag + "_yumruk"
    # ağırlık gruplarını taşı (sargı bölgesi için): orijinal örgünün köşe sırası korunur
    vg_names = [g.name for g in ob.vertex_groups]
    weights = []
    for v in ob.data.vertices:
        wd = {}
        for g in v.groups:
            wd[vg_names[g.group]] = g.weight
        weights.append(wd)
    return coll, fist, weights, ob, arm

def glove_from(tag, coll, fist):
    s = 1.0 if tag == "R" else -1.0
    dg = bpy.context.evaluated_depsgraph_get()
    mn = Vector((1e9, 1e9, 1e9)); mx = Vector((-1e9, -1e9, -1e9))
    for v in fist.data.vertices:
        p = fist.matrix_world @ v.co
        mn = Vector(map(min, mn, p)); mx = Vector(map(max, mx, p))
    # yumruk bölgesi: bilekten (z ≈ -0.29) parmak uçlarına
    lo_z = mn.z
    ctr = Vector(((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, (lo_z - 0.29) / 2))
    size = Vector(((mx.x - mn.x) / 2 + 0.03, (mx.y - mn.y) / 2 + 0.03, (-0.29 - lo_z) / 2 + 0.03))
    bpy.ops.mesh.primitive_uv_sphere_add(segments=40, ring_count=24, radius=1.0, location=ctr)
    g = bpy.context.active_object; g.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    _link(g, coll)
    sw = g.modifiers.new("sar", 'SHRINKWRAP'); sw.target = fist; sw.wrap_method = 'NEAREST_SURFACEPOINT'
    sw.offset = 0.018
    sm = g.modifiers.new("yumusat", 'CORRECTIVE_SMOOTH'); sm.iterations = 18; sm.factor = 0.9
    glove = bake(g, coll)
    bpy.data.objects.remove(g, do_unlink=True)
    # bilek manşeti (önkola doğru) — eldivenle tek parça olsun diye voksel ile kaynaştırılır
    bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=0.041, depth=0.1, location=(ctr.x * 0.6, ctr.y * 0.6, -0.25))
    cuff = bpy.context.active_object; _link(cuff, coll)
    cuff.scale = (1.0, 0.88, 1.0)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for o in SC.objects:
        o.select_set(False)
    glove.select_set(True); cuff.select_set(True)
    bpy.context.view_layer.objects.active = glove
    bpy.ops.object.join()
    rm = glove.modifiers.new("kaynak", 'REMESH'); rm.mode = 'VOXEL'; rm.voxel_size = 0.0035
    sm2 = glove.modifiers.new("yum2", 'SMOOTH'); sm2.iterations = 12; sm2.factor = 0.7
    dec = glove.modifiers.new("azalt", 'DECIMATE'); dec.ratio = 0.35
    g2 = bake(glove, coll)
    bpy.data.objects.remove(glove, do_unlink=True)
    g2.name = "eldiven_" + tag.lower()
    for p in g2.data.polygons:
        p.use_smooth = True
    # malzeme: kırmızı deri; manşette siyah cırt bant ve üst kenarda beyaz şerit (ayrı halkalar, eldiveni sarar)
    g2.data.materials.append(GLOVE_R)
    bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=0.0445, depth=0.03, location=(ctr.x * 0.6, ctr.y * 0.6, -0.255))
    band = bpy.context.active_object; _link(band, coll); band.scale = (1.0, 0.9, 1.0)
    _fin(band, coll, GLOVE_K, smooth=True)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.041, minor_radius=0.005, location=(ctr.x * 0.6, ctr.y * 0.6, -0.2))
    trim = bpy.context.active_object; _link(trim, coll); trim.scale = (1.0, 0.9, 1.0)
    _fin(trim, coll, GLOVE_W, smooth=True)
    for o in (band, trim):
        bpy.ops.object.select_all(action='DESELECT')
        o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return [g2, band, trim]

def wrap_from(tag, coll, fist, weights):
    import bmesh
    keep_bones = ("bilek", "bas_1", "isaret_0", "orta_0", "yuzuk_0", "serce_0", "isaret_1", "orta_1", "yuzuk_1", "serce_1")
    w = bake(fist, coll)
    bm = bmesh.new(); bm.from_mesh(w.data)
    bm.verts.ensure_lookup_table()
    dead = []
    for i, v in enumerate(bm.verts):
        if i >= len(weights):
            dead.append(v); continue
        wd = weights[i]
        if not wd:
            dead.append(v); continue
        best = max(wd.items(), key=lambda kv: kv[1])[0]
        if best not in keep_bones:
            dead.append(v)
    bmesh.ops.delete(bm, geom=dead, context='VERTS')
    bm.to_mesh(w.data); bm.free()
    sol = w.modifiers.new("kalin", 'SOLIDIFY'); sol.thickness = 0.0028; sol.offset = 1.0
    sm = w.modifiers.new("yum", 'SMOOTH'); sm.iterations = 3; sm.factor = 0.5
    w2 = bake(w, coll); bpy.data.objects.remove(w, do_unlink=True)
    # bilekte birkaç tur sargı
    parts = [w2]
    for k in range(3):
        bpy.ops.mesh.primitive_torus_add(major_radius=0.036 - k * 0.0006, minor_radius=0.0055, location=(0, 0, -0.288 + k * 0.012))
        tor = bpy.context.active_object; _link(tor, coll); tor.scale = (1.0, 0.8, 1.0)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        parts.append(tor)
    for o in SC.objects:
        o.select_set(False)
    for o in parts:
        o.select_set(True)
    bpy.context.view_layer.objects.active = w2
    bpy.ops.object.join()
    w2.name = "sargi_" + tag.lower()
    w2.data.materials.clear(); w2.data.materials.append(WRAP)
    for p in w2.data.polygons:
        p.use_smooth = True
    return [w2]

hand_ok = os.path.exists(HAND_BLEND)
report["el_blend"] = hand_ok
if hand_ok:
    for tag in ("R", "L"):
        coll, fist, weights, ob, arm = hand_fist(tag)
        report["vg_" + tag] = len(ob.vertex_groups)
        # eldiven
        gl = glove_from(tag, coll, fist)
        ex = new_coll("ex_eldiven_" + tag)
        for o in gl:
            _link(o, ex)
        export(ex, "eldiven_" + tag.lower())
        if tag == "R":
            # ürün fotoğrafı: elin içinde yumruk görünür (deri renginde), eldiven üstünde
            studio_shot(ex, "foto_boks_eldiveni", elev=0.35, azim=-1.2, pad=0.75)
            studio_shot(ex, "ikon_boks_eldiveni", 256, 256, 0.45, -1.1, 0.75, transparent=True)
            report["eldiven_tri"] = sum(len(p.vertices) - 2 for p in gl[0].data.polygons)
        clear(ex)
        # sargı
        wr = wrap_from(tag, coll, fist, weights)
        ex2 = new_coll("ex_sargi_" + tag)
        for o in wr:
            _link(o, ex2)
        export(ex2, "sargi_" + tag.lower())
        if tag == "R":
            fist2 = bake(fist, ex2)
            fist2.data.materials.clear(); fist2.data.materials.append(M("deri_ten", (0.82, 0.6, 0.45), 0.5))
            studio_shot(ex2, "foto_el_sargisi", elev=0.35, azim=-1.2, pad=0.75)
            studio_shot(ex2, "ikon_el_sargisi", 256, 256, 0.45, -1.1, 0.75, transparent=True)
        clear(ex2)
        clear(coll)
        for o in list(bpy.data.objects):
            if o.name.startswith(tag + "_iskelet") and o.users == 0:
                bpy.data.objects.remove(o)

# ------------------------------------------------------------------ 2) ağır boks torbası (köken: tavan kancası) ve tavan rayı
coll = new_coll("torba")
H_CEIL = 3.15        # kanca yüksekliği (Godot'ta düğüm buraya konur, örgü aşağı sarkar)
def chain_line(a, b, n, coll, r=0.012):
    a = Vector(a); b = Vector(b)
    for k in range(n):
        p = a.lerp(b, (k + 0.5) / n)
        rot = (0, 0, (k % 2) * math.pi / 2)
        bpy.ops.mesh.primitive_torus_add(major_radius=r * 1.6, minor_radius=r * 0.45, location=p, rotation=(math.pi / 2, 0, 0))
        t = bpy.context.active_object; t.rotation_euler.rotate_axis('Z', rot[2]); t.scale = (1, 1, 1.6)
        _fin(t, coll, CHAIN)
cyl(coll, STEEL, (0, 0, -0.03), 0.03, 0.06, 16)                       # kanca plakası
chain_line((0, 0, -0.06), (0, 0, -0.75), 9, coll)                     # tek zincir
bpy.ops.mesh.primitive_torus_add(major_radius=0.035, minor_radius=0.008, location=(0, 0, -0.78))
_fin(bpy.context.active_object, coll, STEEL)                          # fırdöndü halkası
for k in range(4):
    a = k * math.pi / 2 + math.pi / 4
    chain_line((0, 0, -0.8), (math.cos(a) * 0.15, math.sin(a) * 0.15, -1.05), 5, coll, 0.008)
bag_top, bag_len, R = -1.05, 1.5, 0.19
body = cyl(coll, LEATHER, (0, 0, bag_top - bag_len / 2), R, bag_len, 40, bevel=0.06)
md = body.modifiers.new("ss", 'SUBSURF'); md.levels = 1
for z, mat in ((bag_top - 0.05, LEATHER_R), (bag_top - bag_len + 0.05, LEATHER_R), (bag_top - bag_len * 0.5, STITCH)):
    cyl(coll, mat, (0, 0, z), R + 0.003, 0.04 if mat is LEATHER_R else 0.008, 40)
for k in range(4):
    a = k * math.pi / 2 + math.pi / 4
    cyl(coll, STEEL, (math.cos(a) * 0.15, math.sin(a) * 0.15, bag_top - 0.01), 0.012, 0.03, 10)
t = text(coll, M("torba_yazi", (0.95, 0.95, 0.92), 0.4), "HIRT\nBOKS", (0, -R - 0.002, bag_top - 0.55), 0.13, (math.pi / 2, 0, 0), 0.003)
tb = bake(t, coll); bpy.data.objects.remove(t, do_unlink=True)
for o in list(coll.objects):
    for p in getattr(o.data, "polygons", []):
        pass
export(coll, "agir_torba")
studio_shot(coll, "onizleme_torba", 400, 600, 0.25, -0.5, 0.9)
clear(coll)

coll = new_coll("ray")
box(coll, BLACK, (0, 0, -0.06), (5.6, 0.12, 0.12), bevel=0.005)      # I-profil kiriş
box(coll, BLACK, (0, 0, -0.01), (5.6, 0.2, 0.02), bevel=0.003)
box(coll, BLACK, (0, 0, -0.11), (5.6, 0.2, 0.02), bevel=0.003)
for x in (-2.6, 0.0, 2.6):
    box(coll, STEEL, (x, 0, -0.005), (0.3, 0.3, 0.01), bevel=0.002)
    for sx in (-0.11, 0.11):
        for sy in (-0.11, 0.11):
            cyl(coll, STEEL, (x + sx, sy, -0.012), 0.012, 0.008, 8)
export(coll, "torba_rayi")
clear(coll)

# ------------------------------------------------------------------ 3) ring (4,4 x 4,4 m, platform 0,5 m)
coll = new_coll("ring")
S, PH = 4.4, 0.5
box(coll, BLACK, (0, 0, PH / 2 - 0.02), (S, S, PH - 0.04), bevel=0.005)
box(coll, CANVAS, (0, 0, PH - 0.01), (S, S, 0.02), bevel=0.004)
for side in range(4):
    a = side * math.pi / 2
    n = Vector((math.cos(a), math.sin(a), 0))
    box(coll, APRON, (n.x * (S / 2 + 0.006), n.y * (S / 2 + 0.006), PH / 2), (0.012 if abs(n.x) > 0.5 else S, S if abs(n.x) > 0.5 else 0.012, PH), bevel=0.0)
# yazı önde (Blender -Y = Godot +Z, kapıya bakan taraf)
t = text(coll, GOLD, "DÖVÜŞ SALONU", (0, -S / 2 - 0.015, PH / 2), 0.2, (math.pi / 2, 0, 0), 0.006)
tb = bake(t, coll); bpy.data.objects.remove(t, do_unlink=True)
posts = [(-1, -1, PAD_W), (1, -1, PAD_B), (1, 1, PAD_W), (-1, 1, PAD_R)]
P_IN = S / 2 - 0.12
for sx, sy, pad in posts:
    x, y = sx * P_IN, sy * P_IN
    cyl(coll, STEEL, (x, y, PH + 0.62), 0.045, 1.25, 16)
    box(coll, pad, (x - sx * 0.06, y - sy * 0.06, PH + 0.78), (0.16, 0.16, 0.9), (0, 0, math.pi / 4), 0.04)
ropes = [(0.42, ROPE_R), (0.78, ROPE_W), (1.12, ROPE_B)]
for h, mat in ropes:
    pts = [(sx * P_IN, sy * P_IN, PH + h) for sx, sy, _ in posts] + [(posts[0][0] * P_IN, posts[0][1] * P_IN, PH + h)]
    tube(coll, mat, pts, 0.022, 4)
# merdiven (ön sağ köşe)
for k in range(3):
    box(coll, STEEL, (P_IN - 0.35, -S / 2 - 0.25 - k * 0.0, 0.08 + k * 0.15), (0.6, 0.32 - k * 0.0, 0.03), bevel=0.003)
    box(coll, STEEL, (P_IN - 0.35, -S / 2 - 0.42 + k * 0.1, 0.08 + k * 0.15), (0.6, 0.3, 0.03), bevel=0.003)
for sx in (-0.3, 0.3):
    tube(coll, STEEL, [(P_IN - 0.35 + sx, -S / 2 - 0.6, 0.0), (P_IN - 0.35 + sx, -S / 2 - 0.05, PH)], 0.015)
export(coll, "ring")
studio_shot(coll, "onizleme_ring", 640, 400, 0.45, -0.6, 0.85)
clear(coll)

# ------------------------------------------------------------------ 4) koşu bandı (koşucu Godot -Z'ye, yani Blender +Y'ye bakar)
coll = new_coll("bant")
box(coll, M("bant_govde", (0.12, 0.12, 0.13), 0.4), (0, 0, 0.1), (0.78, 1.85, 0.16), bevel=0.03)
box(coll, RUBBER, (0, -0.02, 0.185), (0.56, 1.6, 0.012), bevel=0.003)
for sx in (-0.34, 0.34):
    box(coll, M("bant_kenar", (0.55, 0.56, 0.6), 0.3, metal=0.6), (sx, -0.02, 0.19), (0.08, 1.6, 0.02), bevel=0.004)
for sx in (-0.34, 0.34):
    tube(coll, STEEL, [(sx, 0.78, 0.18), (sx, 0.86, 1.05), (sx, 0.82, 1.2)], 0.025)
    tube(coll, BLACK, [(sx, 0.83, 1.05), (sx, 0.35, 1.02)], 0.022)     # yan tutamaklar
box(coll, M("konsol", (0.1, 0.1, 0.11), 0.4), (0, 0.84, 1.28), (0.78, 0.12, 0.34), (0.35, 0, 0), 0.02)
box(coll, SCREEN, (0, 0.79, 1.3), (0.34, 0.01, 0.17), (0.35, 0, 0), 0.0)
for k in range(6):
    cyl(coll, M("dugme", (0.9, 0.2, 0.1), 0.4), (-0.3 + k * 0.12, 0.765, 1.18), 0.014, 0.01, 10, (math.pi / 2 - 0.35, 0, 0))
cyl(coll, M("acil", (0.95, 0.85, 0.1), 0.4), (0.3, 0.77, 1.42), 0.02, 0.012, 12, (math.pi / 2 - 0.35, 0, 0))
export(coll, "kosu_bandi")
clear(coll)

# ------------------------------------------------------------------ 5) eldiven ve sargı rafı (duvara dayalı, ön yüz Blender -Y)
coll = new_coll("raf")
box(coll, PEG, (0, 0.03, 1.35), (1.8, 0.03, 1.3), bevel=0.005)
for i in range(9):
    for j in range(6):
        cyl(coll, M("delik", (0.25, 0.22, 0.18), 0.9), (-0.8 + i * 0.2, 0.012, 0.8 + j * 0.22), 0.006, 0.004, 6, (math.pi / 2, 0, 0))
cols = [(GLOVE_R, "k"), (GLOVE_K, "s"), (M("eldiven_mavi", (0.05, 0.15, 0.55), 0.32, coat=0.6), "m"), (GLOVE_R, "k"), (M("eldiven_altin", (0.8, 0.6, 0.15), 0.3, metal=0.5, coat=0.6), "a"), (GLOVE_K, "s")]
glove_src = os.path.join(OUT, "eldiven_r.glb")
for k, (mat, _) in enumerate(cols):
    # rafta çift çift asılı eldivenler (elden türetilen modelin sade kopyası değil, yuvarlak dolgu formu)
    x = -0.65 + (k % 3) * 0.65
    z = 1.75 - (k // 3) * 0.55
    for side in (-1, 1):
        g = sph(coll, mat, (x + side * 0.1, -0.08, z), (0.075, 0.07, 0.1), 24)
        sph(coll, mat, (x + side * 0.1 + side * 0.045, -0.11, z + 0.02), (0.03, 0.03, 0.05), 12)
        cyl(coll, GLOVE_W, (x + side * 0.1, -0.08, z + 0.13), 0.058, 0.07, 20)
    tube(coll, STEEL, [(x, 0.0, z + 0.2), (x, -0.05, z + 0.22), (x, -0.06, z + 0.17)], 0.004)
# alt raf: sargı ruloları ve fiyat panosu
box(coll, WOOD, (0, -0.12, 0.62), (1.8, 0.28, 0.03), bevel=0.004)
box(coll, WOOD, (0, -0.12, 0.25), (1.8, 0.28, 0.03), bevel=0.004)
for sx in (-0.88, 0.88):
    box(coll, WOOD, (sx, -0.12, 0.42), (0.03, 0.28, 0.84), bevel=0.003)
wr_cols = [WRAP, WRAP_W, M("sargi_mavi", (0.08, 0.2, 0.6), 0.85), BLACK]
for k in range(12):
    x = -0.75 + (k % 6) * 0.3
    zz = 0.67 if k < 6 else 0.3
    cyl(coll, wr_cols[k % 4], (x, -0.12, zz + 0.035), 0.035, 0.05, 18, (0, math.pi / 2, 0))
box(coll, M("pano", (0.06, 0.06, 0.07), 0.6), (0, -0.005, 2.15), (1.2, 0.02, 0.28), bevel=0.004)
t = text(coll, GOLD, "ELDİVEN 250 ₺  ·  SARGI 60 ₺", (0, -0.02, 2.15), 0.075, (math.pi / 2, 0, 0), 0.002)
tb = bake(t, coll); bpy.data.objects.remove(t, do_unlink=True)
# güven kutusu (kasa yok: ücreti kutuya at)
box(coll, M("kasa_kutu", (0.6, 0.08, 0.08), 0.4), (0.7, -0.12, 0.72), (0.22, 0.18, 0.16), bevel=0.01)
box(coll, BLACK, (0.7, -0.12, 0.802), (0.12, 0.02, 0.004), bevel=0.0)
export(coll, "eldiven_rafi")
studio_shot(coll, "onizleme_raf", 500, 500, 0.15, -0.0, 0.9)
clear(coll)

# ------------------------------------------------------------------ 6) el sargısı rulosu ve hız topu platformu
coll = new_coll("hiztopu")
box(coll, WOOD, (0, -0.3, 2.05), (0.7, 0.6, 0.05), bevel=0.01)
for sx in (-0.3, 0.3):
    tube(coll, STEEL, [(sx, 0.0, 1.6), (sx, 0.0, 2.05), (sx, -0.5, 2.05)], 0.02)
cyl(coll, STEEL, (0, -0.35, 2.0), 0.02, 0.06, 10)
sph(coll, LEATHER_R, (0, -0.35, 1.84), (0.09, 0.09, 0.13), 24)
export(coll, "hiz_topu")
clear(coll)

result = report
