# HIRT v0.79.0 — Tuncay Modifiye (Blender 5.x)
# 1) Kaplama desenleri: 18 dikişsiz (her iki yönde tekrar eden) maske dokusu, 1024 px.
#    Gürültü desenleri 4 boyutlu (simit üzerine sarılmış) gürültüyle üretilir, bu yüzden kenarlar birleşir.
#    Maske değeri 0 → boya rengi, 1 → kaplama rengi, 0,5 → iki rengin arası (üç tonlu desenler).
# 2) Parçalar (.glb): üç spoyler, ön dudak, marşpiyel, difüzör, kaput hava girişi, havalandırmalı kaput ızgarası,
#    egzoz ucu, yarış kovası koltuk (kemerli), spor direksiyon (düz tabanlı). Birim ölçüde; Godot aracın ölçüsüne göre ölçekler.
import bpy, math, os
from mathutils import Vector

OUT = r"C:\Users\muham\OneDrive\Desktop\HIRT-v0.24.3-Yeni\anim_blender\modifiye"
os.makedirs(OUT, exist_ok=True)
ONLY = globals().get("ONLY")

SC_NAME = "HIRT_Modifiye"
if SC_NAME in bpy.data.scenes:
    old = bpy.data.scenes[SC_NAME]
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.scenes.remove(old)
SC = bpy.data.scenes.new(SC_NAME)
bpy.context.window.scene = SC
SC.render.engine = 'BLENDER_EEVEE'
report = {}

# ================================================================== 1) desen maskeleri
TAU = math.tau

class NB:
    """küçük düğüm kurucu: soketleri döndürür"""
    def __init__(self, mat):
        self.nt = mat.node_tree
        for n in list(self.nt.nodes):
            self.nt.nodes.remove(n)
        self.N = self.nt.nodes
        self.L = self.nt.links
        tc = self.N.new("ShaderNodeTexCoord")
        sp = self.N.new("ShaderNodeSeparateXYZ")
        self.L.new(tc.outputs["UV"], sp.inputs[0])
        self.u = sp.outputs[0]
        self.v = sp.outputs[1]

    def _in(self, sock, val):
        if isinstance(val, (int, float)):
            sock.default_value = val
        else:
            self.L.new(val, sock)

    def m(self, op, a, b=0.0, c=0.0):
        n = self.N.new("ShaderNodeMath"); n.operation = op
        self._in(n.inputs[0], a); self._in(n.inputs[1], b)
        if len(n.inputs) > 2:
            self._in(n.inputs[2], c)
        return n.outputs[0]

    def add(self, a, b): return self.m('ADD', a, b)
    def sub(self, a, b): return self.m('SUBTRACT', a, b)
    def mul(self, a, b): return self.m('MULTIPLY', a, b)
    def fract(self, a): return self.m('FRACT', a)
    def floor(self, a): return self.m('FLOOR', a)
    def absv(self, a): return self.m('ABSOLUTE', a)
    def sin(self, a): return self.m('SINE', a)
    def cos(self, a): return self.m('COSINE', a)
    def mn(self, a, b): return self.m('MINIMUM', a, b)
    def mx(self, a, b): return self.m('MAXIMUM', a, b)
    def lt(self, a, b): return self.m('LESS_THAN', a, b)
    def gt(self, a, b): return self.m('GREATER_THAN', a, b)
    def mod(self, a, b): return self.m('FLOORED_MODULO', a, b) if 'FLOORED_MODULO' in [i.identifier for i in bpy.types.ShaderNodeMath.bl_rna.properties['operation'].enum_items] else self.m('MODULO', a, b)
    def smooth(self, e0, e1, x):
        n = self.N.new("ShaderNodeMapRange"); n.interpolation_type = 'SMOOTHSTEP'
        self._in(n.inputs["Value"], x); n.inputs["From Min"].default_value = e0; n.inputs["From Max"].default_value = e1
        return n.outputs["Result"]

    def torus(self, R, uu=None, vv=None):
        uu = uu or self.u; vv = vv or self.v
        cu = self.mul(self.cos(self.mul(uu, TAU)), R); su = self.mul(self.sin(self.mul(uu, TAU)), R)
        cv = self.mul(self.cos(self.mul(vv, TAU)), R); sv = self.mul(self.sin(self.mul(vv, TAU)), R)
        cb = self.N.new("ShaderNodeCombineXYZ")
        self._in(cb.inputs[0], cu); self._in(cb.inputs[1], su); self._in(cb.inputs[2], cv)
        return cb.outputs[0], sv

    def noise4(self, R, scale=1.0, detail=2.0, rough=0.5, uu=None, vv=None, seed=0.0):
        vec, w = self.torus(R, uu, vv)
        n = self.N.new("ShaderNodeTexNoise"); n.noise_dimensions = '4D'
        self.L.new(vec, n.inputs["Vector"]); self._in(n.inputs["W"], self.add(w, seed))
        n.inputs["Scale"].default_value = scale; n.inputs["Detail"].default_value = detail; n.inputs["Roughness"].default_value = rough
        return n.outputs["Fac"]

    def voronoi4(self, R, scale=1.0, feature='F1', rand=1.0, seed=0.0):
        vec, w = self.torus(R)
        n = self.N.new("ShaderNodeTexVoronoi"); n.voronoi_dimensions = '4D'; n.feature = feature
        self.L.new(vec, n.inputs["Vector"]); self._in(n.inputs["W"], self.add(w, seed))
        n.inputs["Scale"].default_value = scale; n.inputs["Randomness"].default_value = rand
        return n.outputs["Distance"]

    def levels(self, x, cuts):
        # parçalı sabit: cuts = [(eşik, değer), ...] artan; eşik altı ilk değer
        out = None
        prev_val = cuts[0][1]
        acc = prev_val
        res = acc
        node_val = acc
        val = None
        cur = cuts[0][1]
        expr = cur
        for th, vv in cuts[1:]:
            expr = self.add(self.mul(self.gt(x, th), vv - cur), expr) if not isinstance(expr, float) else self.add(self.mul(self.gt(x, th), vv - cur), expr)
            cur = vv
        return expr

    def out(self, val):
        em = self.N.new("ShaderNodeEmission")
        cb = self.N.new("ShaderNodeCombineXYZ")
        self._in(cb.inputs[0], val); self._in(cb.inputs[1], val); self._in(cb.inputs[2], val)
        self.L.new(cb.outputs[0], em.inputs["Color"])
        o = self.N.new("ShaderNodeOutputMaterial")
        self.L.new(em.outputs[0], o.inputs["Surface"])

PATTERNS = {}
def pattern(name):
    def deco(fn):
        PATTERNS[name] = fn
        return fn
    return deco

@pattern("kamuflaj")
def _(b):
    n1 = b.noise4(0.9, 1.6, 3.0, 0.55)
    n2 = b.noise4(0.9, 2.2, 2.0, 0.5, seed=7.3)
    v = b.levels(n1, [(0, 0.0), (0.53, 0.5)])
    v = b.mx(v, b.gt(n2, 0.58))
    b.out(v)

@pattern("dijital")
def _(b):
    q = 96.0
    uu = b.mul(b.floor(b.mul(b.u, q)), 1.0 / q); vv = b.mul(b.floor(b.mul(b.v, q)), 1.0 / q)
    n1 = b.noise4(0.9, 1.7, 2.0, 0.5, uu, vv)
    n2 = b.noise4(0.9, 2.6, 1.0, 0.5, uu, vv, seed=3.1)
    v = b.levels(n1, [(0, 0.0), (0.52, 0.5)])
    v = b.mx(v, b.gt(n2, 0.6))
    b.out(v)

@pattern("karbon")
def _(b):
    N = 64.0
    cu = b.mul(b.u, N); cv = b.mul(b.v, N)
    par = b.mod(b.add(b.floor(cu), b.floor(b.mul(cv, 0.5))), 2.0)    # dimi örgü: iki sıra kayık
    fu = b.fract(cu); fv = b.fract(cv)
    ga = b.sin(b.mul(fu, math.pi)); gb = b.sin(b.mul(fv, math.pi))
    sh = b.add(b.mul(par, ga), b.mul(b.sub(1.0, par), gb))
    b.out(b.add(0.18, b.mul(sh, 0.62)))

@pattern("alev")
def _(b):
    n = b.noise4(0.8, 2.2, 3.0, 0.6)
    t = b.fract(b.mul(b.v, 2.0))
    edge = b.add(0.32, b.add(b.mul(b.sin(b.add(b.mul(b.u, TAU * 7.0), b.mul(n, 5.0))), 0.16), b.mul(n, 0.35)))
    core = b.sub(edge, 0.12)
    v = b.add(b.mul(b.lt(t, edge), 0.5), b.mul(b.lt(t, core), 0.5))
    b.out(v)

@pattern("damali")
def _(b):
    N = 8.0
    b.out(b.mod(b.add(b.floor(b.mul(b.u, N)), b.floor(b.mul(b.v, N))), 2.0))

@pattern("kaplan")
def _(b):
    n = b.noise4(0.7, 1.8, 2.0, 0.5)
    w2 = b.noise4(0.7, 3.0, 1.0, 0.5, seed=5.0)
    s = b.sin(b.mul(b.add(b.mul(b.u, 9.0), b.mul(n, 1.6)), TAU))
    th = b.add(0.55, b.mul(w2, 0.4))
    b.out(b.gt(s, th))

@pattern("simsek")
def _(b):
    e = b.voronoi4(0.6, 2.5, 'DISTANCE_TO_EDGE', 1.0)
    n = b.noise4(0.6, 6.0, 2.0, 0.5, seed=2.0)
    e2 = b.add(e, b.mul(b.sub(n, 0.5), 0.05))
    b.out(b.add(b.mul(b.lt(e2, 0.025), 0.5), b.mul(b.lt(e2, 0.012), 0.5)))

@pattern("petek")
def _(b):
    nx, ny = 10.0, 6.0     # yatayda 10, dikeyde 6 sıra çift (oran √3'e yakın)
    asp = (1.0 / nx) / (1.0 / (ny * 2.0)) / math.sqrt(3.0) * 1.0
    ax = b.sub(b.fract(b.mul(b.u, nx)), 0.5); ay = b.mul(b.sub(b.fract(b.mul(b.v, ny)), 0.5), 1.0)
    bx = b.sub(b.fract(b.add(b.mul(b.u, nx), 0.5)), 0.5); by = b.sub(b.fract(b.add(b.mul(b.v, ny), 0.5)), 0.5)
    k = 1.732 * ny / nx
    da = b.add(b.mul(ax, ax), b.mul(b.mul(ay, k), b.mul(ay, k)))
    db = b.add(b.mul(bx, bx), b.mul(b.mul(by, k), b.mul(by, k)))
    edge = b.absv(b.sub(b.m('SQRT', da), b.m('SQRT', db)))
    b.out(b.lt(edge, 0.05))

@pattern("kilim")
def _(b):
    N = 6.0
    fx = b.absv(b.sub(b.fract(b.mul(b.u, N)), 0.5)); fy = b.absv(b.sub(b.fract(b.mul(b.v, N)), 0.5))
    dmd = b.add(fx, fy)                                       # baklava (elibelinde motifi)
    ring = b.fract(b.mul(dmd, 4.0))
    v = b.add(b.mul(b.lt(ring, 0.35), 0.5), b.mul(b.lt(dmd, 0.12), 0.5))
    hook = b.mul(b.lt(b.absv(b.sub(fx, fy)), 0.025), b.gt(dmd, 0.42))   # köşelerde koçboynuzu çizgisi
    b.out(b.mx(v, hook))

@pattern("dalga")
def _(b):
    s = b.sin(b.mul(b.add(b.mul(b.v, 10.0), b.mul(b.sin(b.mul(b.u, TAU * 3.0)), 0.35)), TAU))
    b.out(b.add(b.mul(b.gt(s, 0.35), 0.5), b.mul(b.gt(s, 0.8), 0.5)))

@pattern("mermer")
def _(b):
    n = b.noise4(0.8, 1.2, 3.0, 0.5)
    s = b.absv(b.sin(b.mul(b.add(b.mul(b.u, 3.0), b.mul(n, 3.0)), TAU)))
    vein = b.m('POWER', b.sub(1.0, s), 4.0)
    b.out(b.mn(1.0, b.mul(vein, 1.4)))

@pattern("ejderha")
def _(b):
    N = 14.0
    row = b.floor(b.mul(b.v, N))
    off = b.mul(b.mod(row, 2.0), 0.5)
    fx = b.sub(b.fract(b.add(b.mul(b.u, N), off)), 0.5)
    fy = b.fract(b.mul(b.v, N))
    fy2 = b.mul(b.sub(fy, 0.15), 1.25)
    d = b.m('SQRT', b.add(b.mul(fx, fx), b.mul(fy2, fy2)))   # pul: üst sıranın altına giren yarım daireler
    v = b.add(b.mul(b.gt(d, 0.5), 0.5), b.mul(b.gt(d, 0.42), 0.5))
    b.out(b.mn(1.0, b.add(b.mul(b.lt(d, 0.5), b.mul(d, 0.9)), b.mul(b.gt(d, 0.5), 1.0))))

@pattern("zebra")
def _(b):
    n = b.noise4(0.7, 1.4, 2.0, 0.5)
    s = b.sin(b.mul(b.add(b.mul(b.u, 7.0), b.mul(n, 2.2)), TAU))
    b.out(b.gt(s, 0.0))

@pattern("leopar")
def _(b):
    f1 = b.voronoi4(0.6, 6.0, 'F1', 0.9)
    n = b.noise4(0.6, 14.0, 2.0, 0.5, seed=4.0)
    f = b.add(f1, b.mul(b.sub(n, 0.5), 0.16))
    ring = b.mul(b.gt(f, 0.3), b.lt(f, 0.46))
    core = b.mul(b.lt(f, 0.3), 0.5)
    b.out(b.add(ring, core))

@pattern("sicrama")
def _(b):
    n = b.noise4(0.8, 2.5, 4.0, 0.65)
    f1 = b.voronoi4(0.8, 9.0, 'F1', 1.0, seed=1.5)
    blob = b.gt(n, 0.57)
    drops = b.mul(b.lt(f1, 0.12), b.gt(b.noise4(0.8, 4.0, 1.0, 0.5, seed=9.0), 0.55))
    b.out(b.mx(blob, drops))

@pattern("puantiye")
def _(b):
    N = 12.0
    row = b.floor(b.mul(b.v, N))
    off = b.mul(b.mod(row, 2.0), 0.5)
    fx = b.sub(b.fract(b.add(b.mul(b.u, N), off)), 0.5); fy = b.sub(b.fract(b.mul(b.v, N)), 0.5)
    b.out(b.lt(b.m('SQRT', b.add(b.mul(fx, fx), b.mul(fy, fy))), 0.3))

@pattern("geometrik")
def _(b):
    N = 8.0
    cx = b.floor(b.mul(b.u, N)); cy = b.floor(b.mul(b.v, N))
    fx = b.fract(b.mul(b.u, N)); fy = b.fract(b.mul(b.v, N))
    tri = b.gt(fx, fy)
    par = b.mod(b.add(cx, cy), 2.0)
    v = b.mul(b.absv(b.sub(tri, par)), 1.0)
    shade = b.mul(b.mod(b.add(cx, b.mul(cy, 2.0)), 3.0), 0.25)
    b.out(b.mn(1.0, b.add(b.mul(v, 0.75), shade)))

@pattern("neon_izgara")
def _(b):
    N = 10.0
    fx = b.absv(b.sub(b.fract(b.mul(b.u, N)), 0.5)); fy = b.absv(b.sub(b.fract(b.mul(b.v, N)), 0.5))
    d = b.sub(0.5, b.mx(fx, fy))
    line = b.lt(d, 0.035)
    glow = b.mul(b.lt(d, 0.11), 0.5)
    b.out(b.mx(line, glow))

def render_pattern(name, fn, size=1024):
    mat = bpy.data.materials.new("desen_" + name); mat.use_nodes = True
    nb = NB(mat); fn(nb)
    bpy.ops.mesh.primitive_plane_add(size=1.0, location=(0.5, 0.5, 0))
    pl = bpy.context.active_object
    for c in pl.users_collection:
        c.objects.unlink(pl)
    SC.collection.objects.link(pl)
    pl.data.materials.append(mat)
    cd = bpy.data.cameras.new("cam"); cd.type = 'ORTHO'; cd.ortho_scale = 1.0
    cam = bpy.data.objects.new("cam", cd); SC.collection.objects.link(cam)
    cam.location = (0.5, 0.5, 2.0); SC.camera = cam
    SC.render.resolution_x = size; SC.render.resolution_y = size
    SC.render.film_transparent = False
    SC.view_settings.view_transform = 'Raw' if 'Raw' in [i.identifier for i in SC.view_settings.bl_rna.properties['view_transform'].enum_items] else 'Standard'
    SC.render.image_settings.color_mode = 'BW'
    try:
        SC.eevee.taa_render_samples = 8
    except Exception:
        pass
    w = SC.world or bpy.data.worlds.new("w"); SC.world = w
    SC.render.filepath = os.path.join(OUT, "desen_" + name + ".png")
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(pl, do_unlink=True)
    bpy.data.objects.remove(cam, do_unlink=True)
    bpy.data.materials.remove(mat)

done = []
for name, fn in PATTERNS.items():
    if ONLY and name not in ONLY:
        continue
    render_pattern(name, fn)
    done.append(name)
report["desen"] = done
SC.render.image_settings.color_mode = 'RGBA'
SC.view_settings.view_transform = 'AgX'

# ================================================================== 2) parçalar
_mats = {}
def M(name, col, rough=0.5, metal=0.0, coat=0.0, alpha=1.0):
    if name in _mats:
        return _mats[name]
    m = bpy.data.materials.new("y_" + name); m.use_nodes = True
    bs = m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*col, 1.0)
    bs.inputs["Roughness"].default_value = rough
    bs.inputs["Metallic"].default_value = metal
    if "Coat Weight" in bs.inputs:
        bs.inputs["Coat Weight"].default_value = coat
    if alpha < 1.0:
        bs.inputs["Alpha"].default_value = alpha
    m.diffuse_color = (*col, alpha)
    _mats[name] = m
    return m

# Godot'ta değiştirilen malzemeler: y_govde (boya / karbon), y_koltuk (koltuk kumaşı rengi), y_kemer (kemer rengi)
BODY = M("govde", (0.12, 0.12, 0.13), 0.35, coat=0.6)
DARK = M("koyu", (0.03, 0.03, 0.035), 0.5)
CHROME = M("krom", (0.86, 0.87, 0.9), 0.06, 1.0)
CARBONM = M("karbon_dokusu", (0.06, 0.06, 0.065), 0.25, coat=0.8)
SEATC = M("koltuk", (0.08, 0.08, 0.09), 0.75)
SEAT_SIDE = M("koltuk_yan", (0.04, 0.04, 0.045), 0.45, coat=0.2)
BELT = M("kemer", (0.8, 0.08, 0.06), 0.7)
METAL = M("metal", (0.6, 0.61, 0.64), 0.3, 0.9)
LEATHER = M("direksiyon_deri", (0.04, 0.04, 0.045), 0.6)
ALC = M("alcantara", (0.09, 0.09, 0.1), 0.95)
REDM = M("kirmizi_isaret", (0.85, 0.08, 0.06), 0.4)

def new_coll(name):
    c = bpy.data.collections.new(name); SC.collection.children.link(c); return c

def clear(coll):
    for o in list(coll.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(coll)

def _link(o, coll):
    for c in o.users_collection:
        c.objects.unlink(o)
    coll.objects.link(o)

def fin(o, coll, mat, bevel=0.0, sub=0, smooth=True):
    _link(o, coll)
    o.data.materials.clear(); o.data.materials.append(mat)
    if bevel > 0:
        md = o.modifiers.new("bv", 'BEVEL'); md.width = bevel; md.segments = 3; md.limit_method = 'ANGLE'
    if sub:
        md = o.modifiers.new("ss", 'SUBSURF'); md.levels = sub; md.render_levels = sub
    if smooth:
        for p in o.data.polygons:
            p.use_smooth = True
        try:
            o.data.set_sharp_from_angle(angle=math.radians(40))
        except Exception:
            pass
    return o

def box(coll, mat, loc, size, rot=(0, 0, 0), bevel=0.004, sub=0):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    o = bpy.context.active_object; o.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return fin(o, coll, mat, bevel, sub)

def cyl(coll, mat, loc, r, h, seg=24, rot=(0, 0, 0), r2=None, bevel=0.0):
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=seg, radius=r, depth=h, location=loc, rotation=rot)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r, radius2=r2, depth=h, location=loc, rotation=rot)
    return fin(bpy.context.active_object, coll, mat, bevel)

def profile_extrude(coll, mat, pts, width, axis='X', bevel=0.003, sub=0):
    # 2B profil (y, z) noktalarını X boyunca 'width' kadar çek (kanat, dudak kesitleri)
    import bmesh
    me = bpy.data.meshes.new("profil"); bm = bmesh.new()
    a = [bm.verts.new((-width / 2, y, z)) for y, z in pts]
    b2 = [bm.verts.new((width / 2, y, z)) for y, z in pts]
    n = len(pts)
    bm.faces.new(list(reversed(a))); bm.faces.new(b2)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((a[i], a[j], b2[j], b2[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("profil", me); coll.objects.link(o)
    return fin(o, coll, mat, bevel, sub)

def airfoil(chord, thick, n=14, camber=0.06):
    # NACA tarzı kesit (y: veter boyunca, arka kenar -y; z: kalınlık), ters kamburlu (bastırma kuvveti)
    up, lo = [], []
    for i in range(n + 1):
        x = i / n
        t = 5 * thick * (0.2969 * math.sqrt(x) - 0.126 * x - 0.3516 * x * x + 0.2843 * x ** 3 - 0.1036 * x ** 4)
        c = -camber * 4 * x * (1 - x)
        up.append((-x * chord, c + t)); lo.append((-x * chord, c - t))
    return up + list(reversed(lo[1:-1]))

def tube(coll, mat, pts, r=0.01):
    cu = bpy.data.curves.new("b", 'CURVE'); cu.dimensions = '3D'
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        sp.points[i].co = (*p, 1)
    cu.bevel_depth = r; cu.bevel_resolution = 3
    tmp = bpy.data.objects.new("t", cu); coll.objects.link(tmp)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(tmp, do_unlink=True)
    o = bpy.data.objects.new("boru", me); coll.objects.link(o)
    return fin(o, coll, mat)

def export(coll, name):
    bpy.context.view_layer.update()
    for o in SC.objects:
        o.select_set(False)
    objs = [o for o in coll.objects if o.type == 'MESH']
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), use_selection=True, export_apply=True, export_format='GLB', export_yup=True, use_active_scene=True)

def preview(coll, name, elev=0.45, azim=-0.7, w=640, h=360):
    objs = [o for o in coll.objects if o.type == 'MESH']
    dg = bpy.context.evaluated_depsgraph_get()
    mn = Vector((1e9,) * 3); mx = Vector((-1e9,) * 3)
    for o in objs:
        oe = o.evaluated_get(dg)
        for v in oe.bound_box:
            p = oe.matrix_world @ Vector(v)
            mn = Vector(map(min, mn, p)); mx = Vector(map(max, mx, p))
    ctr = (mn + mx) / 2; rad = max((mx - mn).length / 2, 0.05)
    st = new_coll("st_" + name)
    def light(loc, e, s):
        ld = bpy.data.lights.new("l", 'AREA'); ld.energy = e; ld.size = s
        lo = bpy.data.objects.new("l", ld); st.objects.link(lo); lo.location = ctr + Vector(loc)
        lo.rotation_euler = (ctr - lo.location).to_track_quat('-Z', 'Y').to_euler()
    k = (rad / 0.25) ** 2
    light((rad * 2, -rad * 2.5, rad * 3), 9 * k, rad * 2.5)
    light((-rad * 3, -rad, rad * 1.5), 3 * k, rad * 3)
    light((0, rad * 3, rad * 2), 5 * k, rad * 1.5)
    wd = SC.world or bpy.data.worlds.new("w"); SC.world = wd; wd.use_nodes = True
    wd.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.52, 0.56, 1)
    wd.node_tree.nodes["Background"].inputs[1].default_value = 0.6
    cd = bpy.data.cameras.new("c"); cd.lens = 60
    cam = bpy.data.objects.new("c", cd); st.objects.link(cam)
    t = 18.0 / cd.lens * (min(w, h) / max(w, h))
    d = Vector((math.cos(elev) * math.sin(azim), -math.cos(elev) * math.cos(azim), math.sin(elev)))
    cam.location = ctr + d * (rad * 0.95 / t)
    cam.rotation_euler = (ctr - cam.location).to_track_quat('-Z', 'Y').to_euler()
    SC.camera = cam
    SC.render.resolution_x = w; SC.render.resolution_y = h; SC.render.film_transparent = False
    SC.render.filepath = os.path.join(OUT, "onizleme_" + name + ".png")
    bpy.ops.render.render(write_still=True)
    clear(st)

def part(name):
    def deco(fn):
        if ONLY and name not in ONLY:
            return fn
        c = new_coll(name); fn(c); export(c, name); preview(c, name); clear(c)
        report.setdefault("parca", []).append(name)
        return fn
    return deco

# Birim ölçü: aracın eni 1.0 (Godot X ölçeği = araç eni). Ön = Godot -Z = Blender +Y. Arka = Blender -Y.
@part("spoyler_kuyruk")
def _(c):
    # bagaj dudağı (ducktail): kuyruğa doğru kalkan ince kanat, uçlarda kıvrık
    pts = [(0.0, 0.0), (-0.02, 0.012), (-0.13, 0.05), (-0.16, 0.06), (-0.16, 0.052), (-0.12, 0.036), (-0.01, 0.0)]
    profile_extrude(c, BODY, pts, 0.78, bevel=0.004, sub=1)

@part("spoyler_gt")
def _(c):
    # GT kanadı: ters kamburlu kanat, kuğu boynu ayaklar, uç plakaları ve gurney flap
    wing = profile_extrude(c, BODY, airfoil(0.26, 0.12), 0.84, bevel=0.002)
    wing.location = (0, 0.04, 0.24)
    box(c, BODY, (0, -0.215, 0.235), (0.84, 0.004, 0.025))                         # gurney flap
    for sx in (-1, 1):
        # kuğu boynu: kanadın üstüne bağlanan kıvrık ayak
        tube(c, BODY, [(sx * 0.3, -0.05, 0.0), (sx * 0.3, -0.06, 0.12), (sx * 0.3, -0.03, 0.27), (sx * 0.3, -0.07, 0.29)], 0.012)
        box(c, BODY, (sx * 0.3, -0.04, 0.008), (0.03, 0.09, 0.016))                     # taban plakası
        ep = [(0.06, 0.18), (0.06, 0.3), (-0.25, 0.31), (-0.27, 0.2), (-0.1, 0.17)]
        e = profile_extrude(c, BODY, ep, 0.006, bevel=0.001)
        e.location.x = sx * 0.42

@part("spoyler_yuksek")
def _(c):
    # yüksek yarış kanadı: çift elemanlı, büyük uç plakaları, alüminyum dikmeler
    w1 = profile_extrude(c, BODY, airfoil(0.3, 0.12, camber=0.08), 0.94, bevel=0.002); w1.location = (0, 0.06, 0.44)
    w2 = profile_extrude(c, BODY, airfoil(0.12, 0.1, camber=0.06), 0.94, bevel=0.0015); w2.location = (0, -0.23, 0.5); w2.rotation_euler.x = 0.35
    for sx in (-1, 1):
        box(c, METAL, (sx * 0.27, -0.06, 0.22), (0.018, 0.1, 0.44), (-0.12, 0, 0), bevel=0.003)
        box(c, METAL, (sx * 0.27, -0.06, 0.008), (0.05, 0.14, 0.016))
        ep = [(0.1, 0.36), (0.1, 0.58), (-0.36, 0.62), (-0.4, 0.4), (-0.2, 0.34)]
        e = profile_extrude(c, BODY, ep, 0.008, bevel=0.0015); e.location.x = sx * 0.47

@part("on_dudak")
def _(c):
    # splitter: aracın önünden 9 cm uzanan, kenarları kanatçıklı kesit (birim en)
    pts = [(0.0, 0.0), (0.09, -0.008), (0.1, -0.02), (0.0, -0.024), (-0.08, -0.018), (-0.08, 0.0)]
    profile_extrude(c, BODY, pts, 1.0, bevel=0.003)
    for sx in (-1, 1):
        box(c, BODY, (sx * 0.49, 0.02, 0.02), (0.012, 0.13, 0.05), bevel=0.003)
        box(c, BODY, (sx * 0.4, 0.07, 0.004), (0.06, 0.035, 0.012), (0, 0, sx * 0.4))   # kanard

@part("marspiyel")
def _(c):
    # yan marşpiyel: birim boy (Godot Z ölçeği = aks arası), alt kenarda splitter çıkıntısı
    import bmesh
    pts = [(0.0, 0.0), (0.0, 0.11), (0.035, 0.1), (0.06, 0.03), (0.075, 0.0)]
    me = bpy.data.meshes.new("m"); bm = bmesh.new()
    rows = []
    n = 16
    for i in range(n + 1):
        t = i / n
        y = 0.5 - t
        taper = min(1.0, min(t, 1 - t) / 0.08)
        rows.append([bm.verts.new((x * (0.4 + 0.6 * taper), y, z * (0.5 + 0.5 * taper))) for x, z in pts])
    for i in range(n):
        for j in range(len(pts) - 1):
            bm.faces.new((rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]))
    bm.faces.new(rows[0]); bm.faces.new(list(reversed(rows[-1])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("marspiyel", me); c.objects.link(o)
    fin(o, c, BODY, 0.003)

@part("difuzor")
def _(c):
    # arka difüzör: yukarı kalkan taban + beş dikey kanat (birim en)
    pts = [(0.0, 0.0), (-0.34, 0.1), (-0.36, 0.088), (-0.02, -0.012)]
    profile_extrude(c, BODY, pts, 0.78, bevel=0.002)
    for k in range(5):
        x = (k - 2) * 0.16
        fp = [(0.0, 0.0), (-0.34, 0.1), (-0.34, 0.2), (-0.02, 0.07)]
        f = profile_extrude(c, BODY, fp, 0.008, bevel=0.0015); f.location.x = x
    for sx in (-1, 1):
        box(c, DARK, (sx * 0.43, -0.02, 0.03), (0.06, 0.04, 0.03))

@part("kaput_girisi")
def _(c):
    # kaput hava girişi: yumuşak hatlı kabarık kepçe, önü açık ızgaralı
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, 0.035))
    o = bpy.context.active_object; o.scale = (0.56, 0.44, 0.07)
    bpy.ops.object.transform_apply(scale=True)
    for v in o.data.vertices:
        if v.co.z > 0:
            v.co.x *= 0.85 if v.co.y > 0 else 0.95
            v.co.z -= 0.035 * (0.5 - v.co.y / 0.44)
    fin(o, c, BODY, 0.02, 2)
    box(c, DARK, (0, 0.215, 0.032), (0.42, 0.01, 0.04), bevel=0.003)
    for k in range(6):
        box(c, METAL, ((k - 2.5) * 0.07, 0.218, 0.032), (0.006, 0.006, 0.038), bevel=0.0)

@part("kaput_izgara")
def _(c):
    # havalandırmalı kaput: çerçeveli ızgara, eğimli panjur kanatları (bir taraf; Godot iki yana koyar)
    box(c, DARK, (0, 0, 0.004), (0.3, 0.26, 0.008), bevel=0.003)
    for k in range(7):
        box(c, BODY, (0, -0.11 + k * 0.036, 0.012), (0.27, 0.024, 0.004), (0.45, 0, 0), bevel=0.001)
    for sx in (-1, 1):
        box(c, BODY, (sx * 0.145, 0, 0.012), (0.012, 0.26, 0.02), bevel=0.002)

@part("egzoz_ucu")
def _(c):
    # egzoz ucu: eğik kesilmiş, iç kısmı kararmış titanyum uç (eksen Blender -Y = Godot +Z, arkaya bakar)
    o = cyl(c, CHROME, (0, -0.07, 0), 0.05, 0.14, 32, (math.pi / 2, 0, 0), bevel=0.003)
    cyl(c, M("yanik", (0.18, 0.12, 0.25), 0.3, 0.9), (0, -0.14, 0), 0.05, 0.004, 32, (math.pi / 2, 0, 0))
    cyl(c, DARK, (0, -0.07, 0), 0.042, 0.142, 32, (math.pi / 2, 0, 0))
    bpy.ops.mesh.primitive_torus_add(major_radius=0.047, minor_radius=0.004, location=(0, -0.141, 0), rotation=(math.pi / 2, 0, 0))
    fin(bpy.context.active_object, c, CHROME)

@part("kova_koltuk")
def _(c):
    # Yarış kovası koltuk. Köken: kalça noktası (Godot: koltuk x, seat_hip, zs). Fabrika koltuğunun dış ölçülerini
    # (0,53 genişlik, minder üstü +0,08, sırt 0,62) tamamen saran kabuk: içteki koltuk görünmez.
    # Godot +Z (arka) = Blender -Y. Sırt 0,22 rad geriye yatık.
    tilt = 0.22
    # minder kabuğu ve oturak
    shell = box(c, SEAT_SIDE, (0, 0.28, -0.035), (0.6, 0.6, 0.15), bevel=0.04, sub=1)
    box(c, SEATC, (0, 0.27, 0.055), (0.34, 0.52, 0.05), bevel=0.02, sub=1)
    for sx in (-1, 1):
        box(c, SEAT_SIDE, (sx * 0.24, 0.27, 0.07), (0.12, 0.54, 0.12), (0, sx * 0.25, 0), bevel=0.04, sub=1)  # minder yanakları
    # sırt kabuğu (yatık), kafa desteği ve kemer delikleri tek parça
    import mathutils
    back = bpy.data.objects.new("sirt", bpy.data.meshes.new("sirt")); c.objects.link(back)
    pv = mathutils.Matrix.Translation((0, 0.0, 0.0)) @ mathutils.Matrix.Rotation(tilt, 4, 'X')
    parts_b = []
    p1 = box(c, SEAT_SIDE, (0, -0.02, 0.43), (0.6, 0.24, 0.96), bevel=0.05, sub=1)            # kabuk
    p2 = box(c, SEATC, (0, 0.11, 0.36), (0.32, 0.04, 0.6), bevel=0.02, sub=1)                  # sırt yastığı
    p3 = box(c, SEATC, (0, 0.105, 0.79), (0.24, 0.04, 0.14), bevel=0.02, sub=1)                # kafa yastığı
    side = []
    for sx in (-1, 1):
        side.append(box(c, SEAT_SIDE, (sx * 0.25, 0.08, 0.36), (0.13, 0.2, 0.62), (0, 0, sx * 0.35), bevel=0.04, sub=1))  # sırt yanakları
        side.append(box(c, DARK, (sx * 0.09, 0.0, 0.69), (0.07, 0.3, 0.12), bevel=0.02))      # kemer delikleri
    for o in [p1, p2, p3] + side:
        o.matrix_world = pv @ o.matrix_world
    bpy.data.objects.remove(back, do_unlink=True)
    # 4 noktalı kemer: omuzdan kucağa iki kayış + toka
    for sx in (-1, 1):
        a = pv @ Vector((sx * 0.09, 0.14, 0.7)); b2 = pv @ Vector((sx * 0.08, 0.16, 0.2))
        tube(c, BELT, [tuple(a), tuple((a + b2) / 2 + Vector((0, 0.03, 0))), tuple(b2), (sx * 0.05, 0.28, 0.1)], 0.012)
        tube(c, BELT, [(sx * 0.2, 0.3, 0.1), (sx * 0.06, 0.32, 0.11)], 0.011)
    cyl(c, METAL, (0, 0.31, 0.12), 0.035, 0.012, 24, (math.pi / 2 - 0.3, 0, 0), bevel=0.002)
    # ray ve ayaklar
    for sx in (-1, 1):
        box(c, METAL, (sx * 0.18, 0.25, -0.13), (0.03, 0.56, 0.03), bevel=0.003)
    t = bpy.data.curves.new("logo", 'FONT'); t.body = "HIRT"; t.size = 0.045; t.extrude = 0.002; t.align_x = 'CENTER'
    to = bpy.data.objects.new("logo", t); c.objects.link(to)
    to.matrix_world = pv @ mathutils.Matrix.Translation((0, 0.128, 0.79)) @ mathutils.Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))   # yazı öne (+Y) bakar, okunur
    to.data.materials.append(M("logo_beyaz", (0.9, 0.9, 0.9), 0.4))
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(to.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    lo = bpy.data.objects.new("logo_m", me); c.objects.link(lo); lo.matrix_world = to.matrix_world.copy()
    bpy.data.objects.remove(to, do_unlink=True)

@part("spor_direksiyon")
def _(c):
    # Spor direksiyon: düz tabanlı simit (R 0,175), alkantara tutma yerleri, karbon kollar, kırmızı tepe işareti.
    # Eksen: Blender +Z = Godot +Y (sürücüye bakar). Saat 12 = Blender +Y = Godot -Z (CarCockpit simidiyle aynı).
    import bmesh
    R, r = 0.172, 0.02
    pts = []
    for i in range(72):
        a = i / 72 * math.tau
        x, y = math.cos(a) * R, math.sin(a) * R
        if y < -R * 0.78:
            y = -R * 0.78     # düz taban
        pts.append((x, y, 0))
    pts.append(pts[0])
    cu = bpy.data.curves.new("simit", 'CURVE'); cu.dimensions = '3D'
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        sp.points[i].co = (*p, 1)
    sp.use_cyclic_u = True
    cu.bevel_depth = r; cu.bevel_resolution = 4
    tmp = bpy.data.objects.new("t", cu); c.objects.link(tmp)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(tmp, do_unlink=True)
    ring = bpy.data.objects.new("simit", me); c.objects.link(ring)
    ring.data.materials.append(LEATHER); ring.data.materials.append(ALC)
    for p in ring.data.polygons:
        p.use_smooth = True
        cx, cy = p.center.x, p.center.y
        if abs(cy) < R * 0.45 and abs(cx) > R * 0.7:
            p.material_index = 1          # yanlarda alkantara tutma yerleri
    # tepe işareti
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r + 0.0015, location=(0, 0, 0))
    tm = bpy.context.active_object
    bm = bmesh.new(); bm.from_mesh(tm.data)
    dele = [v for v in bm.verts if not (v.co.y > R * 0.9 and abs(v.co.x) < 0.012)]
    bmesh.ops.delete(bm, geom=dele, context='VERTS'); bm.to_mesh(tm.data); bm.free()
    fin(tm, c, REDM)
    # kollar (karbon) ve göbek
    for sx in (-1, 1):
        box(c, CARBONM, (sx * 0.09, 0.0, 0.012), (0.13, 0.045, 0.016), (0, 0, 0), bevel=0.006)
    box(c, CARBONM, (0, -0.08, 0.012), (0.04, 0.12, 0.016), bevel=0.006)
    cyl(c, DARK, (0, 0, 0.025), 0.05, 0.04, 32, bevel=0.006)
    cyl(c, METAL, (0, 0, 0.046), 0.022, 0.004, 24)
    for sx in (-1, 1):
        for k in range(2):
            cyl(c, M("tus", (0.15, 0.15, 0.17), 0.4), (sx * (0.07 + k * 0.025), 0.012, 0.022), 0.008, 0.006, 12)
        box(c, METAL, (sx * 0.1, 0.0, -0.035), (0.045, 0.012, 0.035), (0.3, 0, 0), bevel=0.003)   # vites kulakçıkları

result = report
