# HIRT LUNAPARK — ortak Blender yardımcıları (Blender 5.x)
# Koordinatlar Godot ekseninde verilir (x sağ, y yukarı, z ön); G() Blender'a çevirir, glTF dışa aktarımı (+Y up) geri çevirir.
# Her alet kendi koleksiyonunda, kök boş nesnenin (empty) altında hiyerarşi olarak kurulur:
#   hareketli her parça ayrı boş nesneye bağlıdır (pivot = boş nesnenin konumu), statik parçalar malzemeye göre birleştirilir.
# Animasyonlar NLA izleriyle adlandırılır (FerrisWheel_Rotate …); glTF "NLA_TRACKS" kipi aynı adlı izleri tek animasyonda birleştirir.
import bpy, math, os, bmesh, json
from mathutils import Vector, Matrix, Euler

KOK = globals().get("LP_KOK", os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "HIRT_LUNAPARK"))
OUT_GLB = os.path.join(KOK, "GODOT", "MODELS")
OUT_BLEND = os.path.join(KOK, "BLENDER", "MODELS")
OUT_DATA = os.path.join(KOK, "GODOT", "ANIMATIONS")
for d in ["BLENDER/MODELS", "BLENDER/ANIMATIONS", "BLENDER/MATERIALS", "BLENDER/TEXTURES", "BLENDER/RENDER_SCENES",
          "BLENDER/CAMERA_SCENES", "GODOT/MODELS", "GODOT/ANIMATIONS", "GODOT/SCRIPTS", "GODOT/MATERIALS",
          "GODOT/INTERACTIONS", "GODOT/AUDIO", "RENDERS/DAY", "RENDERS/SUNSET", "RENDERS/NIGHT", "RENDERS/DETAILS",
          "DOCUMENTATION"]:
    os.makedirs(os.path.join(KOK, *d.split("/")), exist_ok=True)

FPS = 24

def sahne(ad):
    """yeni sahne; bellekteki tüm eski LP_ sahneleri silinir (nesne adları çakışıp '.001' almasın)"""
    sc = bpy.data.scenes.new(ad + "_yeni")
    sc.render.fps = FPS
    bpy.context.window.scene = sc
    for old in [s for s in bpy.data.scenes if s.name.startswith("LP_") and s != sc]:
        for o in list(old.objects):
            bpy.data.objects.remove(o, do_unlink=True)
        for c in list(old.collection.children):
            bpy.data.collections.remove(c)
        bpy.data.scenes.remove(old)
    try:
        bpy.data.orphans_purge(do_local_ids=True, do_linked_ids=True, do_recursive=True)
    except Exception:
        pass
    sc.name = ad
    return sc

def G(x, y, z):
    return Vector((x, -z, y))

# ------------------------------------------------------------------ malzemeler
# Adlar Godot tarafında tanınır: "lp_" önekli; "_led" içerenler gece parlayan ampul/neon, "_cam" saydam.
_mats = {}
def M(name, col, rough=0.5, metal=0.0, emit=0.0, alpha=1.0):
    name = "lp_" + name
    if name in _mats:
        return _mats[name]
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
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
    m.use_fake_user = True      # sahne temizliği (orphans_purge) silmesin
    _mats[name] = m
    return m

# Pastel lunapark paleti
PEMBE = M("pembe", (0.98, 0.62, 0.72), 0.45)
PEMBE_K = M("pembe_koyu", (0.92, 0.38, 0.55), 0.45)
TURKUAZ = M("turkuaz", (0.25, 0.78, 0.78), 0.45)
ACIK_MAVI = M("acik_mavi", (0.55, 0.78, 0.95), 0.45)
KREM = M("krem", (0.97, 0.93, 0.84), 0.5)
BEYAZ = M("beyaz", (0.96, 0.96, 0.95), 0.4)
SARI = M("sari", (0.99, 0.82, 0.32), 0.45)
NANE = M("nane", (0.6, 0.9, 0.72), 0.45)
LILA = M("lila", (0.76, 0.64, 0.92), 0.45)
SEFTALI = M("seftali", (1.0, 0.72, 0.55), 0.45)
KIRMIZI = M("kirmizi", (0.86, 0.16, 0.2), 0.4)
LACIVERT = M("lacivert", (0.12, 0.2, 0.42), 0.5)
ALTIN = M("altin", (0.95, 0.72, 0.32), 0.28, 1.0)
PIRINC = M("pirinc", (0.88, 0.68, 0.38), 0.3, 1.0)
CELIK = M("metal_beyaz", (0.9, 0.9, 0.92), 0.35, 0.85)
CELIK_K = M("metal_koyu", (0.25, 0.27, 0.3), 0.45, 0.85)
DOKUM = M("dokum", (0.1, 0.11, 0.12), 0.55, 0.7)
AHSAP = M("ahsap", (0.62, 0.42, 0.25), 0.65)
AHSAP_A = M("ahsap_acik", (0.82, 0.66, 0.46), 0.6)
BETON = M("beton", (0.72, 0.71, 0.68), 0.9)
LASTIK = M("lastik", (0.06, 0.06, 0.07), 0.85)
CAM = M("cam", (0.8, 0.9, 0.95), 0.04, alpha=0.32)
AYNA = M("ayna", (0.92, 0.95, 0.98), 0.05, 1.0)
YAPRAK = M("yaprak", (0.24, 0.55, 0.22), 0.7)
YAPRAK_K = M("yaprak_koyu", (0.13, 0.38, 0.15), 0.75)
GOVDE = M("palmiye_govde", (0.55, 0.42, 0.28), 0.9)
TOPRAK = M("toprak", (0.25, 0.17, 0.11), 0.95)
SU = M("su", (0.35, 0.7, 0.85), 0.05, alpha=0.6)
# gece parlayan ampuller / neon (Godot gece-gündüz ve ışık animasyonlarında bu adları kullanır)
LED_SICAK = M("led_sicak", (1.0, 0.85, 0.55), 0.3, emit=4.0)
LED_PEMBE = M("led_pembe", (1.0, 0.45, 0.75), 0.3, emit=4.0)
LED_MAVI = M("led_mavi", (0.4, 0.8, 1.0), 0.3, emit=4.0)
LED_SARI = M("led_sari", (1.0, 0.9, 0.3), 0.3, emit=4.0)
LED_YESIL = M("led_yesil", (0.5, 1.0, 0.6), 0.3, emit=4.0)
NEON_PEMBE = M("neon_pembe", (1.0, 0.3, 0.7), 0.3, emit=6.0)
NEON_MAVI = M("neon_mavi", (0.25, 0.85, 1.0), 0.3, emit=6.0)
PASTELLER = [PEMBE, TURKUAZ, ACIK_MAVI, SARI, NANE, LILA, SEFTALI, PEMBE_K]
LEDLER = [LED_SICAK, LED_PEMBE, LED_MAVI, LED_SARI, LED_YESIL]

# ------------------------------------------------------------------ geometri (Godot koordinatlarında)
_SC = None
def koleksiyon(ad):
    c = bpy.data.collections.new(ad)
    bpy.context.scene.collection.children.link(c)
    return c

def _obj(coll, verts, faces, mat, ad="o"):
    me = bpy.data.meshes.new(ad)
    me.from_pydata(verts, [], faces)
    me.update()
    o = bpy.data.objects.new(ad, me)
    coll.objects.link(o)
    o.data.materials.append(mat)
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    return o

def _rot(yaw, pitch, roll):
    return Matrix.Rotation(yaw, 3, 'Y') @ Matrix.Rotation(pitch, 3, 'X') @ Matrix.Rotation(roll, 3, 'Z')

def box(coll, mat, c, s, yaw=0.0, pitch=0.0, roll=0.0, bevel=0.0):
    hx, hy, hz = s[0] / 2, s[1] / 2, s[2] / 2
    rot = _rot(yaw, pitch, roll)
    vs = []
    for i in range(8):
        v = rot @ Vector((hx if i & 4 else -hx, hy if i & 2 else -hy, hz if i & 1 else -hz)) + Vector(c)
        vs.append(G(v.x, v.y, v.z))
    o = _obj(coll, vs, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], mat)
    if bevel > 0:
        md = o.modifiers.new("bv", 'BEVEL'); md.width = bevel; md.segments = 2
    return o

def cyl(coll, mat, c, r, h, seg=16, r2=None, axis='Y', yaw=0.0, pitch=0.0, smooth=True, cap=True):
    rr2 = r if r2 is None else r2
    vs = [(math.cos(2 * math.pi * k / seg) * r, -h / 2, math.sin(2 * math.pi * k / seg) * r) for k in range(seg)]
    vs += [(math.cos(2 * math.pi * k / seg) * rr2, h / 2, math.sin(2 * math.pi * k / seg) * rr2) for k in range(seg)]
    base = {'X': Matrix.Rotation(math.pi / 2, 3, 'Z'), 'Z': Matrix.Rotation(math.pi / 2, 3, 'X')}.get(axis, Matrix.Identity(3))
    rot = _rot(yaw, pitch, 0.0) @ base
    bv = [G(*(rot @ Vector(v) + Vector(c))) for v in vs]
    faces = [(k, (k + 1) % seg, seg + (k + 1) % seg, seg + k) for k in range(seg)]
    if cap:
        faces.append(tuple(range(seg)))
        if rr2 > 0.0005:
            faces.append(tuple(range(seg, 2 * seg)))
    o = _obj(coll, bv, faces, mat)
    if smooth:
        for p in o.data.polygons:
            p.use_smooth = len(p.vertices) == 4
    return o

def rod(coll, mat, a, b, r, seg=8):
    """a→b arasında silindir çubuk (Godot koordinatı)"""
    a = Vector(a); b = Vector(b)
    d = b - a
    L = d.length
    if L < 1e-5:
        return None
    z = d.normalized()
    x = Vector((0, 1, 0)).cross(z) if abs(z.y) < 0.95 else Vector((1, 0, 0)).cross(z)
    x.normalize(); y = z.cross(x)
    vs = []
    for e in (0.0, L):
        for k in range(seg):
            t = 2 * math.pi * k / seg
            p = a + x * (math.cos(t) * r) + y * (math.sin(t) * r) + z * e
            vs.append(G(p.x, p.y, p.z))
    faces = [(k, (k + 1) % seg, seg + (k + 1) % seg, seg + k) for k in range(seg)] + [tuple(range(seg)), tuple(range(seg, 2 * seg))]
    o = _obj(coll, vs, faces, mat)
    for p in o.data.polygons:
        p.use_smooth = len(p.vertices) == 4
    return o

def tube(coll, mat, pts, r=0.03, res=2, cyclic=False):
    cu = bpy.data.curves.new("b", 'CURVE'); cu.dimensions = '3D'
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        b = G(*p); sp.points[i].co = (b.x, b.y, b.z, 1)
    sp.use_cyclic_u = cyclic
    cu.bevel_depth = r; cu.bevel_resolution = res; cu.use_fill_caps = True
    tmp = bpy.data.objects.new("t", cu); coll.objects.link(tmp)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(tmp, do_unlink=True)
    o = bpy.data.objects.new("t", me); coll.objects.link(o); o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def ring(coll, mat, c, R, r, seg=48, axis='Y', yaw=0.0, arc=2 * math.pi):
    """halka (simit) — axis: halkanın eksen yönü"""
    pts = []
    n = seg if arc >= 2 * math.pi - 1e-4 else seg + 1
    for k in range(n):
        t = arc * k / seg
        if axis == 'Y':
            v = Vector((math.cos(t) * R, 0, math.sin(t) * R))
        elif axis == 'Z':
            v = Vector((math.cos(t) * R, math.sin(t) * R, 0))
        else:
            v = Vector((0, math.sin(t) * R, math.cos(t) * R))
        v = Matrix.Rotation(yaw, 3, 'Y') @ v + Vector(c)
        pts.append(tuple(v))
    return tube(coll, mat, pts, r, 2, cyclic=arc >= 2 * math.pi - 1e-4)

def sphere(coll, mat, c, r, seg=12, rings=8, sy=1.0, sx=1.0, sz=1.0):
    vs = [G(c[0], c[1] - r * sy, c[2])]
    for i in range(1, rings):
        th = math.pi * i / rings
        for k in range(seg):
            ph = 2 * math.pi * k / seg
            vs.append(G(c[0] + math.sin(th) * math.cos(ph) * r * sx, c[1] - math.cos(th) * r * sy, c[2] + math.sin(th) * math.sin(ph) * r * sz))
    vs.append(G(c[0], c[1] + r * sy, c[2]))
    faces = []
    for k in range(seg):
        faces.append((0, 1 + (k + 1) % seg, 1 + k))
    for i in range(rings - 2):
        for k in range(seg):
            a = 1 + i * seg + k; b = 1 + i * seg + (k + 1) % seg
            faces.append((a, b, b + seg, a + seg))
    top = len(vs) - 1
    for k in range(seg):
        faces.append((top, 1 + (rings - 2) * seg + k, 1 + (rings - 2) * seg + (k + 1) % seg))
    o = _obj(coll, vs, faces, mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def lathe(coll, mat, prof, seg=32, c=(0, 0, 0), ripple=None, sx=1.0, sz=1.0):
    """prof: [(r, y)] — dönel yüzey; ripple(i, th) yarıçap çarpanı"""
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

def blob(coll, mat, c, s, rot=(0, 0, 0), sub=1):
    """yuvarlatılmış küp (subsurf) — organik parçalar (at gövdesi, pamuk şeker, palmiye yaprağı tabanı)"""
    o = box(coll, mat, (0, 0, 0), s)
    md = o.modifiers.new("ss", 'SUBSURF'); md.levels = sub; md.render_levels = sub
    o.rotation_mode = 'XYZ'
    o.rotation_euler = Euler((rot[0], -rot[2], rot[1]))
    o.location = G(*c)
    return o

def text3d(coll, mat, s, c, size=1.0, depth=0.08, yaw=0.0, font=None, align='CENTER'):
    cu = bpy.data.curves.new("yazi", 'FONT')
    cu.body = s; cu.size = size; cu.extrude = depth; cu.align_x = align; cu.align_y = 'CENTER'
    cu.bevel_depth = depth * 0.25; cu.bevel_resolution = 1; cu.resolution_u = 3   # 3B yazılar hafif kalsın
    if font:
        cu.font = font
    tmp = bpy.data.objects.new("yazi", cu); coll.objects.link(tmp)
    tmp.rotation_mode = 'XYZ'
    tmp.rotation_euler = Euler((math.pi / 2, 0, yaw))
    tmp.location = G(*c)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    mw = tmp.matrix_world.copy()
    bpy.data.objects.remove(tmp, do_unlink=True)
    me.transform(mw)
    o = bpy.data.objects.new("yazi", me); coll.objects.link(o)
    o.data.materials.clear(); o.data.materials.append(mat)
    return o

def kalin_font():
    for f in ["C:/Windows/Fonts/ariblk.ttf", "C:/Windows/Fonts/arialbd.ttf"]:
        if os.path.exists(f):
            fo = bpy.data.fonts.load(f, check_existing=True)
            fo.use_fake_user = True
            return fo
    return None

def yuvarlak_font():
    for f in ["C:/Windows/Fonts/comicbd.ttf", "C:/Windows/Fonts/segoeuib.ttf", "C:/Windows/Fonts/ariblk.ttf"]:
        if os.path.exists(f):
            fo = bpy.data.fonts.load(f, check_existing=True)
            fo.use_fake_user = True
            return fo
    return None

# ------------------------------------------------------------------ hiyerarşi
def bos(coll, ad, c=(0, 0, 0), parent=None, boyut=0.3, yaw=0.0):
    """boş nesne (pivot / koltuk). yaw: Godot y-ekseni dönüşü (koltuklarda binenin baktığı yön: +Z yerel ileri)"""
    e = bpy.data.objects.new(ad, None)
    e.empty_display_type = 'PLAIN_AXES'; e.empty_display_size = boyut
    coll.objects.link(e)
    mw = Matrix.Translation(G(*c)) @ Matrix.Rotation(yaw, 4, 'Z')
    if parent is not None:
        e.parent = parent
        e.matrix_world = mw
    else:
        e.matrix_world = mw
    return e

OTURMA = 0.46   # oturma pozunda kalça koltuk noktasının 0.46 m üstüne iner: koltuk noktası = minder üstü − 0.46

def koltuk(coll, ad, minder, bakis, parent):
    """minder: minder üstü (Godot), bakis: binenin baktığı yön vektörü (x, z)"""
    yaw = math.atan2(bakis[0], bakis[1])      # HumanModel'in ileri yönü yerel +Z
    return bos(coll, ad, (minder[0], minder[1] - OTURMA, minder[2]), parent=parent, boyut=0.2, yaw=yaw)

def birlestir(coll, objs, ad, parent=None):
    """nesneleri (değiştiricileri uygulayarak) tek mesh'e birleştirir; parent verilirse dünya konumu korunarak bağlanır"""
    objs = [o for o in objs if o is not None and o.type == 'MESH']
    if not objs:
        return None
    dg = bpy.context.evaluated_depsgraph_get()
    bm = bmesh.new()
    mats = []
    for o in objs:
        ev = o.evaluated_get(dg)
        me = ev.to_mesh()
        me.transform(o.matrix_world)
        mi_map = []
        for m in o.data.materials:
            if m not in mats:
                mats.append(m)
            mi_map.append(mats.index(m))
        tmp = bmesh.new(); tmp.from_mesh(me)
        for f in tmp.faces:
            f.material_index = mi_map[f.material_index] if mi_map else 0
        me2 = bpy.data.meshes.new("tmp"); tmp.to_mesh(me2); tmp.free()
        bm.from_mesh(me2)
        bpy.data.meshes.remove(me2)
        ev.to_mesh_clear()
    for o in objs:
        bpy.data.objects.remove(o, do_unlink=True)
    me = bpy.data.meshes.new(ad)
    bm.to_mesh(me); bm.free()
    for m in mats:
        me.materials.append(m)
    o = bpy.data.objects.new(ad, me)
    coll.objects.link(o)
    if parent is not None:
        o.parent = parent
        o.matrix_parent_inverse = parent.matrix_world.inverted()
    return o

class Parca:
    """geçici parça toplayıcı: with Parca(coll) as p: p.box(...) → p.bitir('Ad', parent)"""
    def __init__(self, coll):
        self.coll = coll; self.objs = []
    def __enter__(self):
        return self
    def __exit__(self, *a):
        return False
    def add(self, o):
        if o is not None:
            self.objs.append(o)
        return o
    def box(self, *a, **k): return self.add(box(self.coll, *a, **k))
    def cyl(self, *a, **k): return self.add(cyl(self.coll, *a, **k))
    def rod(self, *a, **k): return self.add(rod(self.coll, *a, **k))
    def tube(self, *a, **k): return self.add(tube(self.coll, *a, **k))
    def ring(self, *a, **k): return self.add(ring(self.coll, *a, **k))
    def sphere(self, *a, **k): return self.add(sphere(self.coll, *a, **k))
    def lathe(self, *a, **k): return self.add(lathe(self.coll, *a, **k))
    def blob(self, *a, **k): return self.add(blob(self.coll, *a, **k))
    def text(self, *a, **k): return self.add(text3d(self.coll, *a, **k))
    def bitir(self, ad, parent=None):
        o = birlestir(self.coll, self.objs, ad, parent)
        self.objs = []
        return o

# ------------------------------------------------------------------ animasyon (NLA izleri)
def _fcurves(o):
    a = o.animation_data.action if o.animation_data else None
    if a is None:
        return []
    if hasattr(a, "fcurves"):
        return list(a.fcurves)
    out = []
    for L in a.layers:
        for s in L.strips:
            cb = s.channelbag(o.animation_data.action_slot)
            if cb:
                out += list(cb.fcurves)
    return out

def anim(o, iz, keys, prop="rotation_euler", index=-1, interp='LINEAR', dongu=True):
    """keys: [(saniye, değer)] — değer prop[index] için (index=-1 ise tüm vektör). Eylem NLA izine 'iz' adıyla itilir."""
    if o.animation_data is None:
        o.animation_data_create()
    o.rotation_mode = 'XYZ'
    act = bpy.data.actions.new(f"{iz}__{o.name}")
    o.animation_data.action = act
    for t, v in keys:
        f = t * FPS
        if index < 0:
            setattr(o, prop, v)
            o.keyframe_insert(prop, frame=f)
        else:
            vec = getattr(o, prop)
            vec[index] = v
            o.keyframe_insert(prop, index=index, frame=f)
    for fc in _fcurves(o):
        for k in fc.keyframe_points:
            k.interpolation = interp
        if dongu and interp != 'LINEAR':
            pass
    tr = o.animation_data.nla_tracks.new()
    tr.name = iz
    st = tr.strips.new(iz, int(keys[0][0] * FPS), act)
    st.name = iz
    o.animation_data.action = None
    return act

def sifirla_poz(o):
    o.rotation_euler = (0, 0, 0)

# Godot ekseni → Blender euler indeksi: Godot X dönüşü = Blender X; Godot Y (dikey) = Blender Z; Godot Z = Blender −Y
GX, GY, GZ = 0, 2, 1   # rotation_euler indeksleri (GZ için işaret ters: değer = −açı)

# ------------------------------------------------------------------ dışa aktarım
ISTAT = {}
def disa_aktar(coll, ad, kok):
    bpy.context.view_layer.update()
    for o in bpy.context.scene.objects:
        o.select_set(False)
    objs = [kok] + list(kok.children_recursive)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = kok
    yol = os.path.join(OUT_GLB, ad + ".glb")
    kw = dict(filepath=yol, use_selection=True, use_active_scene=True, export_apply=True, export_format='GLB',
              export_yup=True, export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True,
              export_frame_step=6, export_optimize_animation_size=True, export_extras=True)
    try:
        bpy.ops.export_scene.gltf(**kw)
    except TypeError:
        kw.pop("export_optimize_animation_size", None)
        bpy.ops.export_scene.gltf(**kw)
    dg = bpy.context.evaluated_depsgraph_get(); tri = 0
    for o in objs:
        if o.type == 'MESH':
            me = o.evaluated_get(dg).to_mesh(); tri += sum(len(p.vertices) - 2 for p in me.polygons); o.evaluated_get(dg).to_mesh_clear()
    ISTAT[ad] = {"ucgen": tri, "nesne": len(objs), "boyut_kb": round(os.path.getsize(yol) / 1024)}
    return yol

def blend_kaydet(ad):
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT_BLEND, ad + ".blend"), copy=True)

def veri_yaz(ad, d):
    with open(os.path.join(OUT_DATA, ad + ".json"), "w", encoding="utf-8") as f:
        json.dump(d, f, ensure_ascii=False, indent=1)
