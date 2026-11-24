OUT_DIR = r"C:\Users\muham\OneDrive\Desktop\HIRT-v0.24.3-Yeni\el_blender"
# HIRT — iskeletli el (v0.73.0). Blender'da üretilir, Godot'a glb olarak gider.
# Koordinatlar oyundaki el kökü (hroot) çerçevesinde yazılır: x = eklem hattı, y = parmaklar aşağı (-y), z = avuç içi (+z).
# Sağ el: başparmak ve işaret parmağı +x tarafında (kol sarkarken öne bakar). Sol el x'te aynalıdır.
# Godot (x, y, z) -> Blender (x, -z, y).  Avuç içi Blender'da -Y'ye bakar, parmaklar -Z'ye uzanır.
import bpy, bmesh, math, os, json
from mathutils import Vector, Matrix, Quaternion

OUT = OUT_DIR
os.makedirs(OUT, exist_ok=True)
_scn = bpy.data.scenes.get("HIRT_El") or bpy.data.scenes.new("HIRT_El")
bpy.context.window.scene = _scn

def G(x, y, z): return Vector((x, -z, y))
def GV(v): return Vector((v[0], -v[2], v[1]))
def toG(b): return (b.x, b.z, -b.y)

FINGERS = ["isaret", "orta", "yuzuk", "serce"]
XK = [0.0262, 0.0088, -0.0088, -0.0254]
KY = [-0.360, -0.363, -0.361, -0.355]
MX = [0.013, 0.0045, -0.0045, -0.013]
LEN = [[0.033, 0.021, 0.017], [0.037, 0.024, 0.018], [0.035, 0.023, 0.018], [0.028, 0.018, 0.016]]
RSC = [1.0, 1.04, 0.98, 0.86]
FR = [0.0090, 0.0081, 0.0073, 0.0061]       # boğum yarıçapları (kök → uç)
TLEN = [0.032, 0.027, 0.023]

def hand_points(s):
    P = {}
    P["w0"] = G(0, -0.284, 0.0); P["w1"] = G(0, -0.302, 0.0)
    for i in range(4):
        P["m%d" % i] = G(s * MX[i], -0.309, -0.001)
        k = G(s * XK[i], KY[i], 0.0)
        P["k%d" % i] = k
        d = GV((s * XK[i] * 0.06, -1.0, 0.0)).normalized()
        p = k
        for j in range(3):
            p = p + d * LEN[i][j]
            P["f%d_%d" % (i, j + 1)] = p.copy()
    t0 = G(s * 0.024, -0.299, 0.004)
    d0 = GV((s * 0.62, -0.70, 0.30)).normalized()
    d1 = GV((s * 0.40, -0.86, 0.30)).normalized()
    P["t0"] = t0
    P["t1"] = t0 + d0 * TLEN[0]
    P["t2"] = P["t1"] + d1 * TLEN[1]
    P["t3"] = P["t2"] + d1 * TLEN[2]
    return P

def clear_side(tag):
    for ob in list(bpy.data.objects):
        if ob.name.startswith(tag): bpy.data.objects.remove(ob, do_unlink=True)
    for a in list(bpy.data.actions):
        if a.name.startswith(tag): bpy.data.actions.remove(a)
    for m in list(bpy.data.meshes):
        if m.name.startswith(tag) and m.users == 0: bpy.data.meshes.remove(m)
    for a in list(bpy.data.armatures):
        if a.name.startswith(tag) and a.users == 0: bpy.data.armatures.remove(a)

def mat(name, col, rough, sss=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = (*col, 1)
    b.inputs["Roughness"].default_value = rough
    try: b.inputs["Subsurface Weight"].default_value = sss
    except Exception: pass
    return m
M_SKIN = mat("el_deri", (0.86, 0.66, 0.55), 0.55, 0.15)
M_NAIL = mat("el_tirnak", (0.93, 0.78, 0.74), 0.28)

def build_mesh(tag, P, s):
    # iskelet ağacı: bilek kökü → avuç kemikleri → parmaklar; bilek → başparmak. Skin + Subsurf ile organik yüzey.
    me = bpy.data.meshes.new(tag + "_mesh"); ob = bpy.data.objects.new(tag + "_el", me)
    bpy.context.scene.collection.objects.link(ob)
    verts, edges, rad = [], [], []
    def V(p, r):
        verts.append(p.copy()); rad.append(r); return len(verts) - 1
    w0 = V(P["w0"], (0.0255, 0.0175)); w1 = V(P["w1"], (0.03, 0.0165))
    edges.append((w0, w1))
    for i in range(4):
        sc = RSC[i]
        m = V(P["m%d" % i], (0.0098 * sc, 0.0118)); edges.append((w1, m))
        k = V(P["k%d" % i], (FR[0] * sc + 0.0006, FR[0] * sc + 0.0006)); edges.append((m, k))
        prev = k
        for j in range(3):
            r = FR[j + 1] * sc if j < 2 else FR[3] * sc
            n = V(P["f%d_%d" % (i, j + 1)], (r, r)); edges.append((prev, n)); prev = n
    t0 = V(P["t0"], (0.0122, 0.0118)); edges.append((w1, t0))
    prev = t0
    for j, r in enumerate([0.0098, 0.0088, 0.0072]):
        n = V(P["t%d" % (j + 1)], (r, r)); edges.append((prev, n)); prev = n
    me.from_pydata([tuple(v) for v in verts], edges, [])
    me.update()
    sk = ob.modifiers.new("skin", 'SKIN')
    sk.use_smooth_shade = True
    for i, r in enumerate(rad):
        me.skin_vertices[0].data[i].radius = r
    me.skin_vertices[0].data[w0].use_root = True
    ss = ob.modifiers.new("ss", 'SUBSURF'); ss.levels = 2; ss.render_levels = 2
    dg = bpy.context.evaluated_depsgraph_get()
    obe = ob.evaluated_get(dg)
    me2 = bpy.data.meshes.new_from_object(obe)
    ob.modifiers.clear()
    old = ob.data; ob.data = me2; bpy.data.meshes.remove(old)
    me2.name = tag + "_mesh"
    for v in me2.vertices:
        g = toG(v.co)
        w = max(0.0, min(1.0, (g[1] + 0.378) / 0.03)) * max(0.0, min(1.0, (-0.278 - g[1]) / 0.012))
        if w > 0:
            nx = g[0] * (1.0 + 0.1 * w); nz = g[2] * (1.0 - 0.3 * w)
            v.co = G(nx, g[1], nz)
    for p in me2.polygons: p.use_smooth = True
    me2.materials.append(M_SKIN); me2.materials.append(M_NAIL)
    return ob

def build_armature(tag, P):
    ad = bpy.data.armatures.new(tag + "_iskelet"); arm = bpy.data.objects.new(tag + "_iskelet", ad)
    bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = ad.edit_bones
    def B(name, h, t, parent=None, connect=False):
        b = eb.new(name); b.head = h; b.tail = t
        b.align_roll(Vector((0, 1, 0)))
        if parent: b.parent = eb[parent]; b.use_connect = connect
        return b
    B("bilek", P["w0"], P["w1"])
    for i in range(4):
        f = FINGERS[i]
        B(f + "_0", P["m%d" % i], P["k%d" % i], "bilek")
        B(f + "_1", P["k%d" % i], P["f%d_1" % i], f + "_0", True)
        B(f + "_2", P["f%d_1" % i], P["f%d_2" % i], f + "_1", True)
        B(f + "_3", P["f%d_2" % i], P["f%d_3" % i], f + "_2", True)
    B("bas_1", P["t0"], P["t1"], "bilek")
    B("bas_2", P["t1"], P["t2"], "bas_1", True)
    B("bas_3", P["t2"], P["t3"], "bas_2", True)
    bpy.ops.object.mode_set(mode='OBJECT')
    return arm

def add_nails(tag, P, ob, s):
    bm = bmesh.new()
    groups = []
    tips = [("f%d_2" % i, "f%d_3" % i, FINGERS[i] + "_3", FR[3] * RSC[i]) for i in range(4)] + [("t2", "t3", "bas_3", 0.0079)]
    for a, b, bone, r in tips:
        h, t = P[a], P[b]; d = (t - h).normalized()
        dorsal = GV((0, 0, -1.0))   # el sırtı (avucun tersi)
        dorsal = (dorsal - d * dorsal.dot(d)).normalized()
        if bone == "bas_3":
            dorsal = (GV((s * 0.55, 0.0, -0.8)) - d * GV((s * 0.55, 0.0, -0.8)).dot(d)).normalized()
        side = d.cross(dorsal).normalized()
        o_ = t - d * 0.0068
        hit, loc, nrm, idx = ob.ray_cast(o_ + dorsal * 0.03, -dorsal, distance=0.06)
        c = (loc - dorsal * 0.0002) if hit else (o_ + dorsal * r * 0.7)
        w, l, th = r * 1.25, 0.0095, 0.001
        r_ = bmesh.ops.create_cube(bm, size=1.0)
        for v in r_["verts"]:
            lx, ly, lz = v.co.x * w, v.co.y * l, v.co.z * th
            curve = -abs(v.co.x) * w * 0.35       # tırnak hafif kavisli
            v.co = c + side * lx + d * ly + dorsal * (lz + curve)
        bmesh.ops.bevel(bm, geom=list({e for v in r_["verts"] for e in v.link_edges}) + r_["verts"], offset=0.0007, segments=2, affect='EDGES', clamp_overlap=True)
        groups.append((bone, len(bm.verts)))
    me = bpy.data.meshes.new(tag + "_tirnak"); bm.to_mesh(me); bm.free()
    nob = bpy.data.objects.new(tag + "_tirnak", me); bpy.context.scene.collection.objects.link(nob)
    for p in me.polygons: p.material_index = 1; p.use_smooth = True
    me.materials.append(M_SKIN); me.materials.append(M_NAIL)
    start = 0
    for bone, end in groups:
        vg = nob.vertex_groups.get(bone) or nob.vertex_groups.new(name=bone)
        vg.add(list(range(start, end)), 1.0, 'REPLACE'); start = end
    return nob

# ------------------------------------------------------------------ ileri kinematik + kavrama çözücü
class Rig:
    def __init__(self, arm, s):
        self.arm = arm; self.s = s
        self.rest = {b.name: b.matrix_local.copy() for b in arm.data.bones}
        self.par = {b.name: (b.parent.name if b.parent else None) for b in arm.data.bones}
        self.len = {b.name: b.length for b in arm.data.bones}
        self.order = [b.name for b in arm.data.bones]
    def fk(self, rots):
        """rots: kemik -> dünya ekseninde (dinlenme çerçevesine göre) uygulanacak dönüş fonksiyonu girdisi.
        rots[b] = [(eksen_dinlenme_dünya, açı), ...] — eksenler ebeveyn zincirinin dönüşüyle birlikte taşınır."""
        M, Q = {}, {}
        for b in self.order:
            p = self.par[b]
            Rc = self.rest[b]
            if p is None: T = Rc.copy()
            else: T = M[p] @ self.rest[p].inverted() @ Rc
            head = T.translation.copy()
            q = (T.to_3x3() @ Rc.to_3x3().inverted())          # dinlenme→pozlu taşıma
            R = Matrix.Identity(3)
            for (ax, ang) in rots.get(b, []):
                a = (q @ ax).normalized()
                R = Matrix.Rotation(ang, 3, a) @ R
            Mc = Matrix.Translation(head) @ R.to_4x4() @ Matrix.Translation(-head) @ T
            M[b] = Mc
        return M
    def basis(self, M):
        out = {}
        for b in self.order:
            p = self.par[b]
            T = self.rest[b] if p is None else M[p] @ self.rest[p].inverted() @ self.rest[b]
            out[b] = (T.inverted() @ M[b]).to_quaternion()
        return out
    def seg(self, M, b):
        h = M[b].translation; t = M[b] @ Vector((0, self.len[b], 0))
        return h, t

CURL = Vector((-1, 0, 0))      # parmakları avuca kıvıran eksen (Blender)
PALMN = Vector((0, 1, 0))      # avuç normali ekseni (yayma)

def thumb_axes(s):
    d0 = GV((s * 0.62, -0.70, 0.30)).normalized()
    to_palm = GV((-s * 1.0, -0.15, 0.55)).normalized()
    flex = d0.cross(to_palm).normalized()
    opp = GV((0, -1, 0.15)).normalized() * (1 if s > 0 else -1)
    return flex, opp

def pose_rots(s, fingers, thumb, spread=0.0, cup=0.0):
    """fingers: 4 x [mcp, pip, dip]; thumb: [opp, cmc, mcp, ip]"""
    rots = {}
    for i in range(4):
        f = FINGERS[i]
        fan = spread * (XK[i] / 0.016) * s
        c = [0.0, 0.03, 0.09, 0.16][i] * cup
        rots[f + "_0"] = [(CURL, c)]
        rots[f + "_1"] = [(PALMN, -fan), (CURL, fingers[i][0])]
        rots[f + "_2"] = [(CURL, fingers[i][1])]
        rots[f + "_3"] = [(CURL, fingers[i][2])]
    flex, opp = thumb_axes(s)
    rots["bas_1"] = [(opp, thumb[0]), (flex, thumb[1])]
    rots["bas_2"] = [(flex, thumb[2])]
    rots["bas_3"] = [(flex, thumb[3])]
    return rots

# --- engeller (Godot hroot çerçevesinde tanımlanır, sol el için x aynalanır)
def cyl(c, a, r, h): return ("cyl", c, a, r, h)
def sph(c, r): return ("sph", c, r)
def obox(c, axes, half): return ("box", c, axes, half)
def to_b_prim(pr, s):
    if pr[0] == "cyl":
        c = pr[1]; a = pr[2]
        return ("cyl", G(s * c[0], c[1], c[2]), GV((s * a[0], a[1], a[2])).normalized(), pr[3], pr[4])
    if pr[0] == "sph":
        c = pr[1]; return ("sph", G(s * c[0], c[1], c[2]), pr[2])
    c = pr[1]
    return ("box", G(s * c[0], c[1], c[2]), [GV((s * a[0], a[1], a[2])).normalized() for a in pr[2]], pr[3])

def dist_prim(p, pr):
    if pr[0] == "cyl":
        _, c, a, r, h = pr
        v = p - c; t = max(-h, min(h, v.dot(a)))
        return (v - a * t).length - r
    if pr[0] == "sph":
        return (p - pr[1]).length - pr[2]
    _, c, axes, half = pr
    v = p - c; q = [abs(v.dot(axes[i])) - half[i] for i in range(3)]
    out = Vector((max(q[0], 0), max(q[1], 0), max(q[2], 0))).length
    return out + min(max(q[0], q[1], q[2]), 0.0)

def chain_hit(rig, M, bones, prims, rad, soft=0.8):
    for b in bones:
        h, t = rig.seg(M, b)
        for k in range(1, 6):
            p = h.lerp(t, k / 5.0)
            for pr in prims:
                if dist_prim(p, pr) < rad * soft: return True
    return False

def solve(rig, s, prims, base_f, base_t, spread=0.02, cup=0.4, thumb_target=True, step=0.025):
    fingers = [list(x) for x in base_f]; thumb = list(base_t)
    bprims = [to_b_prim(p, s) for p in prims]
    palm = to_b_prim(obox((0, -0.326, -0.003), [(1, 0, 0), (0, 1, 0), (0, 0, 1)], (0.038, 0.024, 0.006)), s)
    MAXF = [1.6, 1.8, 1.25]
    for i in range(4):
        f = FINGERS[i]; rad = FR[1] * RSC[i]
        for j in range(3):
            bones = [f + "_%d" % (jj + 1) for jj in range(j, 3)]
            a = fingers[i][j]
            while a < MAXF[j]:
                fingers[i][j] = a + step
                M = rig.fk(pose_rots(s, fingers, thumb, spread, cup))
                if chain_hit(rig, M, bones, bprims + [palm], rad):
                    fingers[i][j] = a; break
                a += step
    if thumb_target:
        M0 = rig.fk(pose_rots(s, fingers, thumb, spread, cup))
        # başparmak: nesneye ya da kapanan parmaklara değene kadar bükülür
        fing_caps = []
        for i in range(4):
            for j in (1, 2):
                h, t = rig.seg(M0, FINGERS[i] + "_%d" % j)
                fing_caps.append(("cyl", (h + t) * 0.5, (t - h).normalized(), FR[1] * RSC[i], (t - h).length * 0.5))
        for j, maxa in ((2, 0.9), (3, 1.25)):
            bones = ["bas_%d" % jj for jj in range(j, 4)]
            a = thumb[j]
            while a < maxa:
                thumb[j] = a + step
                M = rig.fk(pose_rots(s, fingers, thumb, spread, cup))
                if chain_hit(rig, M, bones, bprims + fing_caps + [palm], 0.0095):
                    thumb[j] = a; break
                a += step
    return fingers, thumb

# ------------------------------------------------------------------ nesneler (oyundaki bağlama noktalarından ölçüldü)
def gun_box():
    # tabanca kabzası: model çerçevesinde kutu (eğim 0.32 rad, z -0.022), oyundaki el bağlantısıyla hroot'a çevrilir
    tilt = 0.32
    def m2h(mx, my, mz):
        y = my * math.cos(tilt) - mz * math.sin(tilt); z = my * math.sin(tilt) + mz * math.cos(tilt) - 0.022
        return Vector((y + 0.006, -z - 0.36, -mx + 0.026))
    c = m2h(0, -0.025, -0.005)
    ax_long = (m2h(0, 0.03, -0.005) - m2h(0, -0.08, -0.005)).normalized()
    ax_thick = Vector((0, 0, 1))
    ax_depth = ax_long.cross(ax_thick).normalized()
    return obox(tuple(c), [tuple(ax_long), tuple(ax_depth), tuple(ax_thick)], (0.055, 0.024, 0.015))

OBJ = {
    "knife": [cyl((0.01, -0.368, 0.03), (1, 0, 0), 0.0135, 0.05)],
    "bat": [cyl((0.01, -0.364, 0.035), (1, 0, 0), 0.0185, 0.08)],
    "drink": [cyl((0.006, -0.362, 0.047), (1, 0, 0), 0.03, 0.06)],
    "eat": [sph((0.006, -0.368, 0.05), 0.031)],
    "wheel": [cyl((0.0, -0.366, 0.031), (1, 0, 0), 0.0165, 0.07)],
    "handguard": [cyl((0.0, -0.364, 0.037), (1, 0, 0), 0.023, 0.09)],
    "trigger": [gun_box()],
    "trigger_safe": [gun_box()],
}
# başlangıç (önceden kıvrık) açıları ve başparmak duruşu [karşıtlık, cmc, mcp, ip]
BASE = {
    "relax": ([[0.22, 0.28, 0.16], [0.3, 0.36, 0.2], [0.38, 0.42, 0.24], [0.46, 0.5, 0.3]], [0.15, 0.1, 0.18, 0.12], 0.05, 0.3),
    "fist": ([[1.42, 1.6, 1.0], [1.45, 1.62, 1.0], [1.48, 1.62, 1.0], [1.5, 1.6, 1.0]], [0.85, 0.35, 0.55, 0.45], 0.0, 0.9),
    "phone": ([[0.55, 0.42, 0.22], [0.62, 0.48, 0.26], [0.7, 0.55, 0.3], [0.8, 0.62, 0.34]], [0.35, 0.05, 0.1, 0.05], 0.0, 0.5),
    "support": ([[1.0, 1.05, 0.6], [1.05, 1.1, 0.64], [1.1, 1.12, 0.66], [1.15, 1.15, 0.68]], [0.5, 0.2, 0.25, 0.2], 0.0, 0.6),
    "tesbih": ([[0.85, 0.95, 0.55], [0.98, 1.08, 0.62], [1.02, 1.1, 0.64], [1.08, 1.12, 0.66]], [0.55, 0.2, 0.35, 0.3], 0.0, 0.6),
    "knife": ([[0.15, 0.15, 0.1]] * 4, [0.75, 0.3, 0.1, 0.1], 0.0, 0.7),
    "bat": ([[0.15, 0.15, 0.1]] * 4, [0.7, 0.3, 0.1, 0.1], 0.0, 0.7),
    "drink": ([[0.1, 0.1, 0.05]] * 4, [0.55, 0.15, 0.05, 0.05], 0.03, 0.5),
    "eat": ([[0.1, 0.1, 0.05]] * 4, [0.55, 0.2, 0.05, 0.05], 0.06, 0.6),
    "wheel": ([[0.15, 0.15, 0.1]] * 4, [0.55, 0.25, 0.1, 0.1], 0.0, 0.5),
    "handguard": ([[0.15, 0.15, 0.1]] * 4, [0.4, 0.15, 0.05, 0.05], 0.02, 0.5),
    "trigger": ([[0.15, 0.1, 0.05]] * 4, [0.62, 0.25, 0.1, 0.1], 0.0, 0.7),
    "trigger_safe": ([[0.15, 0.1, 0.05]] * 4, [0.62, 0.25, 0.1, 0.1], 0.0, 0.7),
}
FIXED = {"relax", "fist", "phone", "support", "tesbih"}

def make_poses(rig, s):
    poses = {}
    for name, (bf, bt, sp, cup) in BASE.items():
        if name in FIXED:
            fingers, thumb = [list(x) for x in bf], list(bt)
        else:
            fingers, thumb = solve(rig, s, OBJ[name], bf, bt, sp, cup)
        if name == "trigger":       # işaret parmağı tetikte: kabzayı sarmaz, tetiğe uzanır
            fingers[0] = [0.62, 0.78, 0.32]
        if name == "trigger_safe":  # tetik disiplini: işaret parmağı namluya paralel
            fingers[0] = [0.1, 0.04, 0.02]
        poses[name] = (fingers, thumb, sp, cup)
    return poses

def bake_actions(tag, rig, poses):
    arm = rig.arm
    arm.animation_data_create()
    bpy.context.view_layer.objects.active = arm
    for pb in arm.pose.bones: pb.rotation_mode = 'QUATERNION'
    tr_names = []
    for name, (fingers, thumb, sp, cup) in poses.items():
        M = rig.fk(pose_rots(rig.s, fingers, thumb, sp, cup))
        q = rig.basis(M)
        act = bpy.data.actions.new(tag + "_grip_" + name)
        arm.animation_data.action = act
        for pb in arm.pose.bones:
            pb.rotation_quaternion = q[pb.name]
            pb.keyframe_insert("rotation_quaternion", frame=1)
            pb.keyframe_insert("rotation_quaternion", frame=2)
        arm.animation_data.action = None
        tr = arm.animation_data.nla_tracks.new(); tr.name = "grip_" + name
        tr.strips.new("grip_" + name, 1, act)
        tr.mute = True
        tr_names.append(tr.name)
    for pb in arm.pose.bones: pb.rotation_quaternion = Quaternion()
    return tr_names

def build_side(tag, s):
    clear_side(tag)
    P = hand_points(s)
    ob = build_mesh(tag, P, s)
    arm = build_armature(tag, P)
    nob = add_nails(tag, P, ob, s)
    # otomatik ağırlık (yalnızca deri), sonra tırnaklar sabit gruplarla birleşir
    for o in bpy.context.view_layer.objects: o.select_set(False)
    ob.select_set(True); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    with bpy.context.temp_override(active_object=arm, object=arm, selected_objects=[ob, arm], selected_editable_objects=[ob, arm]):
        bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    nob.parent = arm
    mod = nob.modifiers.new("arm", 'ARMATURE'); mod.object = arm
    for o in bpy.context.view_layer.objects: o.select_set(False)
    ob.select_set(True); nob.select_set(True); bpy.context.view_layer.objects.active = ob
    with bpy.context.temp_override(active_object=ob, object=ob, selected_objects=[ob, nob], selected_editable_objects=[ob, nob]):
        bpy.ops.object.join()
    ob.name = tag + "_el"; ob.data.name = tag + "_mesh"
    rig = Rig(arm, s)
    poses = make_poses(rig, s)
    bake_actions(tag, rig, poses)
    return arm, ob, poses, rig

def export_side(tag, arm, ob, path):
    for o in bpy.context.view_layer.objects: o.select_set(False)
    arm.select_set(True); ob.select_set(True); bpy.context.view_layer.objects.active = arm
    for tr in arm.animation_data.nla_tracks: tr.mute = False
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_apply=False,
                              export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True,
                              export_skins=True, export_lights=False, export_cameras=False, export_yup=True)
    for tr in arm.animation_data.nla_tracks: tr.mute = True

report = {}
ALL = {}
for tag, s in (("R", 1.0), ("L", -1.0)):
    arm, ob, poses, rig = build_side(tag, s)
    ALL[tag] = (arm, ob, poses, rig)
    report[tag] = {"verts": len(ob.data.vertices), "tris": sum(len(p.vertices) - 2 for p in ob.data.polygons),
                   "poses": {k: [[round(a, 2) for a in f] for f in v[0]] + [[round(a, 2) for a in v[1]]] for k, v in poses.items()}}
for tag in ("R", "L"):
    arm, ob, poses, rig = ALL[tag]
    export_side(tag, arm, ob, os.path.join(OUT, "el_%s.glb" % tag.lower()))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "HIRT_el.blend"), copy=True)
result = report

# ------------------------------------------------------------------ görsel kontrol: her tutuş, nesnesiyle birlikte iki açıdan
def render_check(tags=("R",), views=("on", "yan")):
    scn = bpy.context.scene
    scn.render.engine = 'BLENDER_WORKBENCH'
    scn.display.shading.light = 'STUDIO'; scn.display.shading.color_type = 'MATERIAL'
    scn.display.shading.show_shadows = True; scn.display.shading.show_cavity = True
    scn.render.resolution_x = 420; scn.render.resolution_y = 420; scn.render.film_transparent = False
    cam_d = bpy.data.cameras.get("el_kam") or bpy.data.cameras.new("el_kam"); cam_d.lens = 70
    cam = bpy.data.objects.get("el_kam") or bpy.data.objects.new("el_kam", cam_d)
    if cam.name not in scn.collection.objects: scn.collection.objects.link(cam)
    scn.camera = cam
    pm = mat("el_nesne", (0.25, 0.32, 0.45), 0.4)
    files = []
    for tag in tags:
        arm, ob, poses, rig = ALL[tag]; s = rig.s
        for name, (fingers, thumb, sp, cup) in poses.items():
            q = rig.basis(rig.fk(pose_rots(s, fingers, thumb, sp, cup)))
            for pb in arm.pose.bones:
                pb.rotation_mode = 'QUATERNION'; pb.rotation_quaternion = q[pb.name]
            tmp = []
            for pr in OBJ.get(name, []):
                b = to_b_prim(pr, s)
                if b[0] == "cyl":
                    bpy.ops.mesh.primitive_cylinder_add(radius=b[3], depth=b[4] * 2, location=b[1])
                    o = bpy.context.active_object; o.rotation_mode = 'QUATERNION'
                    o.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(b[2])
                elif b[0] == "sph":
                    bpy.ops.mesh.primitive_uv_sphere_add(radius=b[2], location=b[1]); o = bpy.context.active_object
                else:
                    bpy.ops.mesh.primitive_cube_add(size=1.0, location=b[1]); o = bpy.context.active_object
                    m3 = Matrix((b[2][0], b[2][1], b[2][2])).transposed()
                    o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = m3.to_quaternion()
                    o.scale = (b[3][0] * 2, b[3][1] * 2, b[3][2] * 2)
                o.data.materials.append(pm); tmp.append(o)
            center = G(0.0, -0.36, 0.01)
            for v in views:
                if v == "on":     # avuç içi tarafından
                    loc = center + Vector((s * 0.06, -0.26, -0.02))
                else:             # başparmak tarafından
                    loc = center + Vector((s * 0.27, -0.05, 0.02))
                cam.location = loc
                cam.rotation_mode = 'QUATERNION'
                cam.rotation_quaternion = (center - loc).to_track_quat('-Z', 'Y')
                fp = os.path.join(OUT, "kontrol", "%s_%s_%s.png" % (tag, name, v))
                scn.render.filepath = fp
                bpy.ops.render.render(write_still=True)
                files.append(fp)
            for o in tmp: bpy.data.objects.remove(o, do_unlink=True)
        for pb in arm.pose.bones: pb.rotation_quaternion = Quaternion()
    return files

if globals().get("DO_RENDER", True):
    os.makedirs(os.path.join(OUT, "kontrol"), exist_ok=True)
    # yalnızca bu elin nesneleri görünsün: diğer el gizlenir
    for tag in ("R", "L"):
        for o in (ALL[tag][0], ALL[tag][1]): o.hide_render = (tag != "R")
    result["kontrol"] = len(render_check(("R",)))
    for tag in ("R", "L"):
        for o in (ALL[tag][0], ALL[tag][1]): o.hide_render = (tag != "L")
    result["kontrol_L"] = len(render_check(("L",), ("on",)))
    for tag in ("R", "L"):
        for o in (ALL[tag][0], ALL[tag][1]): o.hide_render = False
