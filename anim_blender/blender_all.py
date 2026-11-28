# HIRT — sinematik animasyon iskeleti (Blender 5.x)
# HumanModel'in eklem düzenine birebir uyan iskelet + IK kontrolleri + önizleme mankeni.
# Godot (x, y, z) -> Blender (x, -z, y). Model Godot'ta +Z'ye bakar => Blender'da -Y'ye bakar.
import bpy, math
from mathutils import Vector, Matrix

def J(x, y, z):
    return Vector((x, -z, y))

def reset_scene():
    for ob in list(bpy.data.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)
    for m in list(bpy.data.meshes):
        bpy.data.meshes.remove(m)
    for a in list(bpy.data.armatures):
        bpy.data.armatures.remove(a)

HIP_X = 0.095
SH_X = 0.20
BONES = [
    # ad, baş, kuyruk, ebeveyn, bağlı, deform
    ("root", J(0, 0, 0), J(0, 0, 0.35), None, False, False),
    ("pelvis", J(0, 0.95, 0), J(0, 1.08, 0), "root", False, True),
    ("hip_l", J(-HIP_X, 0.93, 0), J(-HIP_X, 0.48, 0.01), "pelvis", False, True),
    ("knee_l", J(-HIP_X, 0.48, 0.01), J(-HIP_X, 0.06, 0), "hip_l", True, True),
    ("ankle_l", J(-HIP_X, 0.06, 0), J(-HIP_X, 0.06, 0.18), "knee_l", False, True),
    ("hip_r", J(HIP_X, 0.93, 0), J(HIP_X, 0.48, 0.01), "pelvis", False, True),
    ("knee_r", J(HIP_X, 0.48, 0.01), J(HIP_X, 0.06, 0), "hip_r", True, True),
    ("ankle_r", J(HIP_X, 0.06, 0), J(HIP_X, 0.06, 0.18), "knee_r", False, True),
    ("torso", J(0, 0.98, 0), J(0, 1.45, 0), "pelvis", False, True),
    ("head", J(0, 1.595, 0), J(0, 1.86, 0), "torso", False, True),
    ("sh_l", J(-SH_X, 1.45, 0), J(-SH_X, 1.16, -0.005), "torso", False, True),
    ("el_l", J(-SH_X, 1.16, -0.005), J(-SH_X, 0.83, 0.01), "sh_l", True, True),
    ("hand_l", J(-SH_X, 0.83, 0.01), J(-SH_X, 0.74, 0.02), "el_l", True, True),
    ("sh_r", J(SH_X, 1.45, 0), J(SH_X, 1.16, -0.005), "torso", False, True),
    ("el_r", J(SH_X, 1.16, -0.005), J(SH_X, 0.83, 0.01), "sh_r", True, True),
    ("hand_r", J(SH_X, 0.83, 0.01), J(SH_X, 0.74, 0.02), "el_r", True, True),
    # kontroller
    ("world", J(0, 0, 0), J(0, 0.0, -0.3), None, False, False),
    ("ik_foot_l", J(-HIP_X, 0.06, 0), J(-HIP_X, 0.06, 0.18), "world", False, False),
    ("ik_foot_r", J(HIP_X, 0.06, 0), J(HIP_X, 0.06, 0.18), "world", False, False),
    ("pole_knee_l", J(-HIP_X, 0.5, 0.6), J(-HIP_X, 0.5, 0.7), "pelvis", False, False),
    ("pole_knee_r", J(HIP_X, 0.5, 0.6), J(HIP_X, 0.5, 0.7), "pelvis", False, False),
    ("ik_hand_l", J(-SH_X, 0.83, 0.01), J(-SH_X, 0.83, 0.12), "torso", False, False),
    ("ik_hand_r", J(SH_X, 0.83, 0.01), J(SH_X, 0.83, 0.12), "torso", False, False),
    ("pole_el_l", J(-SH_X - 0.1, 1.16, -0.5), J(-SH_X - 0.1, 1.16, -0.6), "torso", False, False),
    ("pole_el_r", J(SH_X + 0.1, 1.16, -0.5), J(SH_X + 0.1, 1.16, -0.6), "torso", False, False),
]

def build():
    reset_scene()
    arm = bpy.data.armatures.new("HIRT_Rig")
    ob = bpy.data.objects.new("HIRT_Rig", arm)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.edit_bones
    for nm, h, t, par, con, deform in BONES:
        b = eb.new(nm)
        b.head = h
        b.tail = t
        b.roll = 0.0
        b.use_deform = deform
        if par:
            b.parent = eb[par]
            b.use_connect = con
    bpy.ops.object.mode_set(mode='POSE')
    pb = ob.pose.bones
    for s in ("l", "r"):
        c = pb["knee_" + s].constraints.new("IK")
        c.target = ob; c.subtarget = "ik_foot_" + s
        c.pole_target = ob; c.pole_subtarget = "pole_knee_" + s
        c.chain_count = 2
        cr = pb["ankle_" + s].constraints.new("COPY_ROTATION")
        cr.target = ob; cr.subtarget = "ik_foot_" + s
        c2 = pb["el_" + s].constraints.new("IK")
        c2.target = ob; c2.subtarget = "ik_hand_" + s
        c2.pole_target = ob; c2.pole_subtarget = "pole_el_" + s
        c2.chain_count = 2
    for p in pb:
        p.rotation_mode = 'QUATERNION'
    bpy.ops.object.mode_set(mode='OBJECT')
    calibrate(ob)
    mannequin(ob)
    return ob

def _rest_err(ob, names):
    bpy.context.view_layer.update()
    e = 0.0
    for n in names:
        pbn = ob.pose.bones[n]
        e += (pbn.matrix.to_quaternion().rotation_difference(ob.data.bones[n].matrix_local.to_quaternion())).angle
    return e

def calibrate(ob):
    # IK kutup açısını dinlenme pozu bozulmayacak şekilde seç
    for s in ("l", "r"):
        for bone, names in (("knee_" + s, ["hip_" + s, "knee_" + s]), ("el_" + s, ["sh_" + s, "el_" + s])):
            c = ob.pose.bones[bone].constraints[0]
            best = (1e9, 0.0)
            for k in range(-180, 181, 5):
                c.pole_angle = math.radians(k)
                e = _rest_err(ob, names)
                if e < best[0]:
                    best = (e, math.radians(k))
            fine = best
            for k10 in range(-50, 51):
                a = best[1] + math.radians(k10 * 0.1)
                c.pole_angle = a
                e = _rest_err(ob, names)
                if e < fine[0]:
                    fine = (e, a)
            c.pole_angle = fine[1]

def mannequin(ob):
    mat = bpy.data.materials.new("Manken")
    mat.diffuse_color = (0.72, 0.6, 0.5, 1)
    parts = {"pelvis": (0.15, 0.17), "hip_l": (0.075, 0.45), "knee_l": (0.055, 0.42), "ankle_l": (0.05, 0.17),
             "hip_r": (0.075, 0.45), "knee_r": (0.055, 0.42), "ankle_r": (0.05, 0.17), "torso": (0.16, 0.5),
             "head": (0.1, 0.24), "sh_l": (0.055, 0.29), "el_l": (0.045, 0.3), "hand_l": (0.04, 0.1),
             "sh_r": (0.055, 0.29), "el_r": (0.045, 0.3), "hand_r": (0.04, 0.1)}
    for bn, (r, L) in parts.items():
        bone = ob.data.bones[bn]
        bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=bone.length, vertices=12)
        m = bpy.context.active_object
        m.name = "M_" + bn
        m.data.materials.append(mat)
        # kemiğin ekseni boyunca yerleştir
        m.matrix_world = bone.matrix_local @ Matrix.Translation((0, bone.length * 0.5, 0)) @ Matrix.Rotation(math.radians(90), 4, 'X')
        m.parent = ob
        m.parent_type = 'BONE'
        m.parent_bone = bn
        m.matrix_world = bone.matrix_local @ Matrix.Translation((0, bone.length * 0.5, 0)) @ Matrix.Rotation(math.radians(90), 4, 'X')
    bpy.ops.mesh.primitive_plane_add(size=8)
    bpy.context.active_object.name = "Zemin"

if __name__ == "__main__" or True:
    RIG = build()
# HIRT — sinematik animasyon klipleri (Blender 5.x)
# rig_kur.py ile kurulan HIRT_Rig üzerinde IK kontrolleriyle anahtar pozlar kurulur, Bezier ile yumuşatılır,
# sonra her kare HumanModel eklem açılarına (Godot Euler YXZ) pişirilip JSON'a yazılır.
# Koordinatlar Godot model uzayında verilir: +Z ön, +Y yukarı. "r" eklemleri +X tarafında (HumanModel adlandırması).
import bpy, math, json, os
from mathutils import Vector, Matrix, Quaternion

C = Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))   # Blender -> Godot
CT = C.transposed()                              # Godot -> Blender
FPS = 30

RIG = bpy.data.objects["HIRT_Rig"]
PB = RIG.pose.bones
BN = RIG.data.bones

def G2B(v):
    return CT @ Vector(v)

def B2G(v):
    return C @ Vector(v)

def eulG(x, y, z):
    # Godot YXZ: R = Ry * Rx * Rz
    return Matrix.Rotation(y, 3, 'Y') @ Matrix.Rotation(x, 3, 'X') @ Matrix.Rotation(z, 3, 'Z')

def to_eulG(R):
    m = R
    sx = -m[1][2]
    sx = max(-1.0, min(1.0, sx))
    x = math.asin(sx)
    if abs(sx) < 0.99999:
        y = math.atan2(m[0][2], m[2][2])
        z = math.atan2(m[1][0], m[1][1])
    else:
        y = math.atan2(-m[2][0], m[0][0])
        z = 0.0
    return (x, y, z)

def rest3(bn):
    return BN[bn].matrix_local.to_3x3()

def rest_head_G(bn, parent_space=None):
    return B2G(BN[bn].head_local)

# ------------------------------------------------------------------ anahtarlama yardımcıları
def key_rot(bn, f, LG):
    """LG: Godot ebeveyn uzayında yerel dönüş (3x3)"""
    R = rest3(bn)
    LB = CT @ LG @ C
    q = (R.inverted() @ LB @ R).to_quaternion()
    p = PB[bn]
    p.rotation_quaternion = q
    p.keyframe_insert("rotation_quaternion", frame=f)

def key_loc(bn, f, deltaG):
    R = rest3(bn)
    p = PB[bn]
    p.location = R.inverted() @ G2B(deltaG)
    p.keyframe_insert("location", frame=f)

TORSO_G = Vector((0, 0.98, 0))
REST = {
    "pel": (0.0, 0.0, 0.0),
    "torso": (0.02, 0.0, 0.0),
    "head": (0.0, 0.0, 0.0),
    "hr": (0.235, -0.145, 0.06),
    "hl": (-0.235, -0.145, 0.06),
    "per": (0.36, 0.22, -0.45),
    "pel_l": (-0.36, 0.22, -0.45),
    "fr": (0.1, 0.06, 0.0, 0.0, 0.0),
    "fl": (-0.1, 0.06, 0.02, 0.0, 0.0),
    "kr": (0.1, 0.5, 0.7),
    "kl": (-0.1, 0.5, 0.7),
    "root": (0.0, 0.0, 0.0, 0.0),
}
HAND_REST_T = {"hr": Vector((0.20, 0.83, 0.01)) - TORSO_G, "hl": Vector((-0.20, 0.83, 0.01)) - TORSO_G}
POLE_REST_T = {"per": Vector((0.30, 1.16, -0.5)) - TORSO_G, "pel_l": Vector((-0.30, 1.16, -0.5)) - TORSO_G}
FOOT_REST = {"fr": Vector((0.095, 0.06, 0.0)), "fl": Vector((-0.095, 0.06, 0.0))}
KPOLE_REST = {"kr": Vector((0.095, 0.5, 0.6)), "kl": Vector((-0.095, 0.5, 0.6))}

def apply_state(f, st):
    r = st["root"]
    pw = Vector(st["pel"])
    key_loc("pelvis", f, eulG(0.0, -r[3], 0.0) @ pw)   # pelvis root'a bağlı: dünya ötelemesini root dönüşünden arındır
    key_rot("torso", f, eulG(*st["torso"]))
    key_rot("head", f, eulG(*st["head"]))
    for h, bn in (("hr", "ik_hand_r"), ("hl", "ik_hand_l")):
        key_loc(bn, f, Vector(st[h]) - HAND_REST_T[h])
    for h, bn in (("per", "pole_el_r"), ("pel_l", "pole_el_l")):
        key_loc(bn, f, Vector(st[h]) - POLE_REST_T[h])
    for h, bn in (("fr", "ik_foot_r"), ("fl", "ik_foot_l")):
        v = st[h]
        key_loc(bn, f, Vector(v[:3]) - FOOT_REST[h])
        key_rot(bn, f, eulG(v[4], v[3], 0.0))
    for h, bn in (("kr", "pole_knee_r"), ("kl", "pole_knee_l")):
        key_loc(bn, f, Vector(st[h]) - KPOLE_REST[h])
    key_loc("root", f, (r[0], r[1], r[2]))
    key_rot("root", f, eulG(0.0, r[3], 0.0))

def mirror_state(st):
    m = {}
    sw = {"hr": "hl", "hl": "hr", "per": "pel_l", "pel_l": "per", "fr": "fl", "fl": "fr", "kr": "kl", "kl": "kr"}
    for k, v in st.items():
        if k in ("torso", "head"):
            m[k] = (v[0], -v[1], -v[2])
        elif k == "pel":
            m[k] = (-v[0], v[1], v[2])
        elif k == "root":
            m[k] = (-v[0], v[1], v[2], -v[3])
        elif k in sw:
            t = list(v)
            t[0] = -t[0]
            if len(t) == 5:
                t[3] = -t[3]
            m[sw[k]] = tuple(t)
    return m

def make_clip(name, keys, length, start_state=None):
    """keys: [(kare, {kanal: değer, ...}), ...] — verilmeyen kanallar önceki değerini korur"""
    act = bpy.data.actions.new(name)
    RIG.animation_data_create()
    RIG.animation_data.action = act
    st = dict(start_state or REST)
    for f, d in keys:
        for k, v in d.items():
            st[k] = v
        apply_state(f, st)
    for fc in _fcurves(act):
        for kp in fc.keyframe_points:
            kp.interpolation = 'BEZIER'
            kp.handle_left_type = 'AUTO_CLAMPED'
            kp.handle_right_type = 'AUTO_CLAMPED'
        fc.update()
    act["len"] = length
    return act

def _fcurves(act):
    # Blender 5: katmanlı eylemler (layers/strips/channelbags); eski API'ye de uyumlu
    out = []
    if hasattr(act, "fcurves") and len(getattr(act, "fcurves", [])) > 0:
        return list(act.fcurves)
    for layer in getattr(act, "layers", []):
        for strip in layer.strips:
            for cb in strip.channelbags:
                out.extend(cb.fcurves)
    return out

# ------------------------------------------------------------------ pişirme
GJ = [("hl", "hip_l", None), ("hr", "hip_r", None), ("kl", "knee_l", "hip_l"), ("kr", "knee_r", "hip_r"),
      ("al", "ankle_l", "knee_l"), ("ar", "ankle_r", "knee_r"), ("torso", "torso", None), ("head", "head", "torso"),
      ("sl", "sh_l", "torso"), ("sr", "sh_r", "torso"), ("el", "el_l", "sh_l"), ("er", "el_r", "sh_r")]

HINGE = ("kl", "kr", "el", "er")

def _alt(e):
    x, y, z = e
    x2 = (math.pi - x) if x > 0 else (-math.pi - x)
    def w(a):
        return (a + math.pi) % (2 * math.pi) - math.pi
    return (x2, w(y + math.pi), w(z + math.pi))

def _near(e, prev):
    a = e
    b = _alt(e)
    da = sum(abs(a[i] - prev[i]) for i in range(3))
    db = sum(abs(b[i] - prev[i]) for i in range(3))
    return a if da <= db else b

def bake(act, length):
    RIG.animation_data.action = act
    sc = bpy.context.scene
    out = {k: [] for k, _, _ in GJ}
    out["pel"] = []
    out["root"] = []
    prev = {k: (0.0, 0.0, 0.0) for k, _, _ in GJ}
    for f in range(0, length + 1):
        sc.frame_set(f)
        bpy.context.view_layer.update()
        D = {}
        for bn in ("root", "pelvis", "hip_l", "hip_r", "knee_l", "knee_r", "ankle_l", "ankle_r", "torso", "head", "sh_l", "sh_r", "el_l", "el_r"):
            D[bn] = PB[bn].matrix.to_3x3() @ rest3(bn).inverted()
        Rr = D["root"]
        for gk, bn, par in GJ:
            P = D[par] if par else Rr
            L = C @ (P.inverted() @ D[bn]) @ CT
            if gk in HINGE:
                # menteşe eklem: yalnız X ekseni (segment yönünden açı) — Euler takla atmasın
                v = L @ Vector((0.0, -1.0, 0.0))
                e = (math.atan2(-v.z, -v.y), 0.0, 0.0)
            else:
                e = _near(to_eulG(L), prev[gk])
            prev[gk] = e
            out[gk].extend([round(e[0], 4), round(e[1], 4), round(e[2], 4)])
        rh = PB["root"].matrix.translation
        ph = PB["pelvis"].matrix.translation
        offB = Rr.inverted() @ (ph - rh) - BN["pelvis"].head_local
        og = B2G(offB)
        out["pel"].extend([round(og[0], 4), round(og[1], 4), round(og[2], 4)])
        rg = B2G(rh)
        yaw = to_eulG(C @ Rr @ CT)[1]
        out["root"].extend([round(rg[0], 4), round(rg[1], 4), round(rg[2], 4), round(yaw, 4)])
    return out
# HIRT — sinematik klip tanımları. anim_kur.py'den sonra çalışır, bütün klipleri kurar, pişirir, JSON yazar.
# Eller gövde uzayında (gövde eklemi = 0.98 m), ayaklar ve pelvis dünya (klip başlangıcı) uzayında, Godot ekseniyle.
import json, math, os

R = REST
H = {"hr": R["hr"], "hl": R["hl"]}
T0 = R["torso"]
Z3 = (0.0, 0.0, 0.0)

def rest_all():
    return {"pel": Z3, "torso": T0, "head": Z3, "hr": R["hr"], "hl": R["hl"], "per": R["per"], "pel_l": R["pel_l"],
            "fr": R["fr"], "fl": R["fl"], "kr": R["kr"], "kl": R["kl"]}

CLIPS = {}
def clip(name, length, keys, mask=None, loop=False, hold=False, start=None):
    CLIPS[name] = {"len": length, "keys": keys, "mask": mask, "loop": loop, "hold": hold, "start": start}

# ------------------------------------------------------------------ konuşma jestleri
clip("konus_sakin", 96, [
    (0, rest_all()),
    (14, {"hr": (0.20, 0.10, 0.24), "torso": (0.05, -0.04, 0), "head": (0.04, -0.03, 0), "pel": (0.006, 0, 0)}),
    (24, {"hr": (0.17, 0.14, 0.29), "head": (0.09, -0.03, 0)}),
    (34, {"hr": (0.19, 0.08, 0.26), "head": (0.02, -0.02, 0)}),
    (48, {"hr": (0.15, 0.12, 0.30), "hl": (-0.21, -0.06, 0.12), "torso": (0.06, 0.03, 0)}),
    (60, {"hr": (0.19, 0.04, 0.24), "head": (0.06, 0.02, 0)}),
    (78, {"hr": (0.22, -0.08, 0.10), "hl": R["hl"], "torso": (0.03, 0, 0), "head": Z3, "pel": Z3}),
    (96, rest_all()),
])
clip("konus_anlat", 120, [
    (0, rest_all()),
    (16, {"hr": (0.19, 0.10, 0.26), "hl": (-0.19, 0.10, 0.26), "torso": (0.06, 0, 0)}),
    (30, {"hr": (0.30, 0.14, 0.22), "hl": (-0.30, 0.14, 0.22), "head": (0.05, 0, 0)}),
    (44, {"hr": (0.14, 0.12, 0.30), "hl": (-0.14, 0.12, 0.30), "head": (-0.02, 0.04, 0)}),
    (58, {"hr": (0.26, 0.18, 0.26), "hl": (-0.20, 0.08, 0.24), "torso": (0.05, 0.06, 0), "head": (0.06, 0.06, 0), "pel": (-0.01, 0, 0)}),
    (74, {"hr": (0.20, 0.08, 0.28), "hl": (-0.24, 0.10, 0.24), "torso": (0.05, -0.04, 0), "head": (0.03, -0.05, 0), "pel": (0.01, 0, 0)}),
    (92, {"hr": (0.22, -0.04, 0.16), "hl": (-0.22, -0.04, 0.16), "torso": (0.03, 0, 0), "head": Z3, "pel": Z3}),
    (120, rest_all()),
])
clip("konus_vurgu", 96, [
    (0, rest_all()),
    (12, {"hr": (0.17, 0.30, 0.20), "hl": (-0.22, -0.08, 0.09), "torso": (0.0, 0.08, 0), "head": (-0.04, 0.03, 0)}),
    (18, {"hr": (0.13, 0.07, 0.34), "torso": (0.09, -0.02, 0), "head": (0.10, 0, 0)}),
    (24, {"hr": (0.14, 0.09, 0.32), "head": (0.05, 0, 0)}),
    (38, {"hr": (0.16, 0.27, 0.22), "torso": (0.02, 0.06, 0), "head": (-0.02, 0, 0)}),
    (44, {"hr": (0.12, 0.06, 0.35), "torso": (0.10, -0.03, 0), "head": (0.12, 0, 0)}),
    (52, {"hr": (0.13, 0.08, 0.33), "head": (0.06, 0, 0)}),
    (70, {"hr": (0.21, -0.06, 0.14), "hl": R["hl"], "torso": (0.03, 0, 0), "head": Z3}),
    (96, rest_all()),
])
clip("konus_tehdit", 110, [
    (0, rest_all()),
    (10, {"hl": (-0.30, 0.0, -0.03), "pel_l": (-0.65, 0.1, -0.05), "torso": (-0.04, 0, 0), "head": (-0.08, 0, 0)}),
    (16, {"hr": (0.10, 0.38, 0.56), "torso": (0.06, -0.10, 0), "head": (-0.06, -0.05, 0)}),
    (24, {"hr": (0.10, 0.36, 0.50)}),
    (32, {"hr": (0.10, 0.39, 0.58), "torso": (0.10, -0.10, 0), "head": (-0.04, -0.05, 0)}),
    (40, {"hr": (0.10, 0.37, 0.51)}),
    (50, {"hr": (0.10, 0.39, 0.58), "torso": (0.11, -0.10, 0)}),
    (60, {"hr": (0.10, 0.37, 0.52), "torso": (0.07, -0.08, 0)}),
    (80, {"hr": (0.16, 0.20, 0.35), "torso": (0.03, -0.04, 0), "head": (-0.03, 0, 0)}),
    (96, {"hr": R["hr"], "hl": R["hl"], "pel_l": R["pel_l"], "torso": T0, "head": Z3}),
    (110, rest_all()),
])
clip("konus_kizgin", 100, [
    (0, rest_all()),
    (14, {"hr": (0.36, 0.06, 0.18), "hl": (-0.36, 0.06, 0.18), "torso": (0.10, 0, 0), "head": (0.06, 0, 0), "pel": (0, -0.01, 0)}),
    (24, {"hr": (0.40, 0.10, 0.16), "hl": (-0.40, 0.10, 0.16), "head": (-0.05, 0, 0)}),
    (40, {"hr": (0.20, 0.25, 0.30), "hl": (-0.22, 0.02, 0.20), "torso": (0.08, -0.05, 0), "head": (0.03, -0.04, 0)}),
    (48, {"hr": (0.14, 0.10, 0.36), "torso": (0.12, -0.05, 0), "head": (0.10, 0, 0)}),
    (56, {"hr": (0.15, 0.12, 0.34), "head": (0.05, 0, 0)}),
    (74, {"hr": (0.22, -0.02, 0.18), "hl": (-0.22, -0.06, 0.12), "torso": (0.04, 0, 0), "head": Z3, "pel": Z3}),
    (100, rest_all()),
])
clip("konus_dert", 110, [
    (0, rest_all()),
    (16, {"hr": (0.05, 0.33, 0.17), "torso": (0.08, 0, 0), "head": (0.12, 0, 0)}),
    (30, {"head": (0.14, 0.12, 0)}),
    (44, {"head": (0.14, -0.12, 0)}),
    (58, {"head": (0.10, 0.04, 0)}),
    (72, {"hr": (0.21, 0.12, 0.27), "torso": (0.05, 0, 0), "head": (0.02, 0, 0)}),
    (90, {"hr": (0.22, -0.06, 0.12), "torso": (0.03, 0, 0), "head": Z3}),
    (110, rest_all()),
])
clip("konus_soz", 100, [
    (0, rest_all()),
    (18, {"hr": (-0.03, 0.32, 0.17), "torso": (0.04, 0, 0), "head": (0.02, 0, 0)}),
    (32, {"head": (0.16, 0, 0)}),
    (44, {"head": (0.0, 0, 0)}),
    (58, {"head": (0.13, 0, 0)}),
    (80, {"hr": (0.20, -0.04, 0.14), "head": Z3, "torso": (0.03, 0, 0)}),
    (100, rest_all()),
])
clip("konus_seslen", 80, [
    (0, rest_all()),
    (10, {"hr": (0.12, 0.58, 0.17), "torso": (-0.04, 0, 0), "head": (-0.12, 0, 0)}),
    (24, {"hr": (0.14, 0.56, 0.20)}),
    (36, {"hr": (0.30, 0.62, 0.25), "head": (-0.08, 0.1, 0)}),
    (44, {"hr": (0.38, 0.72, 0.18)}),
    (52, {"hr": (0.28, 0.62, 0.26)}),
    (66, {"hr": (0.22, 0.05, 0.16), "torso": T0, "head": Z3}),
    (80, rest_all()),
])
clip("bas_onay", 45, [
    (0, rest_all()),
    (8, {"head": (0.17, 0, 0), "torso": (0.04, 0, 0)}),
    (16, {"head": (0.02, 0, 0)}),
    (24, {"head": (0.14, 0, 0)}),
    (34, {"head": Z3, "torso": T0}),
    (45, rest_all()),
])

# ------------------------------------------------------------------ nesneyle etkileşim
clip("anahtar_ver", 90, [
    (0, rest_all()),
    (18, {"hr": (0.14, 0.20, 0.30), "torso": (0.04, 0, 0)}),
    (32, {"hr": (0.10, 0.26, 0.50), "torso": (0.08, 0, 0), "head": (0.06, 0, 0)}),
    (56, {"hr": (0.10, 0.255, 0.49)}),
    (72, {"hr": (0.20, 0.05, 0.20), "torso": (0.03, 0, 0), "head": Z3}),
    (90, rest_all()),
])
clip("anahtar_al", 90, [
    (0, rest_all()),
    (28, {"hr": (0.10, 0.24, 0.48), "torso": (0.08, 0, 0), "head": (0.08, 0, 0)}),
    (38, {"hr": (0.10, 0.245, 0.47)}),
    (58, {"hr": (0.12, 0.22, 0.24), "torso": (0.04, 0, 0), "head": (0.12, 0, 0)}),
    (78, {"hr": (0.24, 0.0, 0.06), "head": Z3, "torso": T0}),
    (90, rest_all()),
])
clip("omuz_pat", 90, [
    (0, rest_all()),
    (20, {"hr": (0.14, 0.42, 0.52), "torso": (0.08, 0.05, 0), "head": (0.05, 0.05, 0)}),
    (30, {"hr": (0.14, 0.38, 0.52)}),
    (38, {"hr": (0.14, 0.42, 0.52)}),
    (46, {"hr": (0.14, 0.38, 0.52)}),
    (66, {"hr": (0.14, 0.40, 0.51)}),
    (82, {"hr": (0.22, -0.06, 0.12), "torso": T0, "head": Z3}),
    (90, rest_all()),
])
clip("cay_kaldir", 90, [
    (0, rest_all()),
    (22, {"hr": (0.16, 0.45, 0.32), "torso": (-0.02, 0.05, 0), "head": (-0.08, 0, 0)}),
    (50, {"hr": (0.16, 0.46, 0.33)}),
    (78, {"hr": (0.22, -0.04, 0.14), "torso": T0, "head": Z3}),
    (90, rest_all()),
])

# ------------------------------------------------------------------ yatakta dede (yalnız sağ kol + baş)
clip("dede_el", 130, [
    (0, rest_all()),
    (30, {"hr": (0.40, 0.16, 0.26), "head": (0.0, 0.45, 0)}),
    (44, {"hr": (0.43, 0.20, 0.29)}),
    (60, {"hr": (0.42, 0.19, 0.28)}),
    (74, {"hr": (0.435, 0.205, 0.29)}),
    (88, {"hr": (0.425, 0.19, 0.28)}),
    (104, {"hr": (0.34, 0.05, 0.16), "head": (0.0, 0.35, 0)}),
    (130, {"hr": R["hr"], "head": (0.0, 0.3, 0)}),
], mask=["sr", "er", "head"])

# ------------------------------------------------------------------ araba (sürücü kapısı modelin +X yanında)
WHL_R = (0.17, 0.47, 0.41)
WHL_L = (-0.17, 0.47, 0.41)
SEAT = {"pel": (0.0, -0.23, -0.05), "torso": (-0.08, 0, 0), "head": Z3, "hr": WHL_R, "hl": WHL_L,
        "fr": (0.12, 0.32, 0.62, 0.0, 0.0), "fl": (-0.12, 0.32, 0.60, 0.0, 0.0),
        "kr": (0.16, 0.95, 1.2), "kl": (-0.16, 0.95, 1.2), "per": (0.40, 0.2, -0.3), "pel_l": (-0.40, 0.2, -0.3),
        "root": (0.0, 0.0, 0.0, 0.0)}
OUT_YAW = math.pi * 0.5
clip("araba_in", 84, [
    (0, SEAT),
    (8, {"head": (0.0, 0.5, 0)}),
    (14, {"hr": (0.40, 0.30, 0.22), "torso": (-0.04, 0.15, 0)}),
    (22, {"hr": (0.50, 0.26, 0.30)}),
    (28, {"hl": (-0.10, 0.22, 0.30), "root": (0, 0, 0, 0.35), "fr": (0.45, 0.40, 0.46, 0.6, 0.0)}),
    (38, {"root": (0, 0, 0, 0.9), "fr": (0.85, 0.06, 0.25, 1.1, 0.0), "kr": (0.5, 0.9, 1.0), "pel": (0.15, -0.23, -0.02),
          "torso": (0.10, 0.10, 0), "hr": (0.42, 0.42, 0.18), "head": (0.10, 0.15, 0)}),
    (46, {"fl": (0.58, 0.36, 0.35, 0.9, 0.0), "root": (0, 0, 0, 1.25), "pel": (0.35, -0.22, 0.0), "kl": (-0.1, 0.9, 1.1)}),
    (54, {"fl": (0.92, 0.06, 0.10, 1.4, 0.0), "pel": (0.62, -0.20, 0.0), "torso": (0.35, 0, 0), "head": (-0.12, 0, 0),
          "hr": (0.30, 0.36, 0.34), "hl": (-0.20, 0.10, 0.25)}),
    (64, {"pel": (0.85, -0.08, 0.02), "torso": (0.12, 0, 0), "head": Z3, "root": (0, 0, 0, 1.45),
          "fr": (0.90, 0.06, -0.08, OUT_YAW, 0.0), "kr": (0.1, 0.5, 0.7), "kl": (-0.1, 0.5, 0.7)}),
    (74, {"pel": (0.90, 0.0, 0.01), "torso": T0, "hr": R["hr"], "hl": R["hl"], "root": (0, 0, 0, OUT_YAW),
          "fl": (0.90, 0.06, 0.10, OUT_YAW, 0.0), "per": R["per"], "pel_l": R["pel_l"]}),
    (84, {"pel": (0.90, 0.0, 0.0)}),
])
clip("araba_bin", 84, [
    (0, {"pel": (0.90, 0.0, 0.0), "torso": T0, "head": Z3, "hr": R["hr"], "hl": R["hl"], "per": R["per"], "pel_l": R["pel_l"],
         "fr": (0.995, 0.06, 0.0, 0.0, 0.0), "fl": (0.805, 0.06, 0.02, 0.0, 0.0), "kr": R["kr"], "kl": R["kl"], "root": (0, 0, 0, 0.0)}),
    (10, {"hl": (-0.30, 0.48, 0.14), "head": (0.0, -0.4, 0), "torso": (0.04, -0.1, 0)}),
    (20, {"root": (0, 0, 0, 0.9), "pel": (0.62, -0.18, 0.0), "torso": (0.28, 0, 0), "head": (0.18, 0, 0),
          "fr": (0.98, 0.06, -0.12, 0.9, 0.0), "fl": (0.82, 0.06, 0.18, 0.9, 0.0)}),
    (30, {"pel": (0.28, -0.24, -0.03), "torso": (0.18, 0, 0), "head": (0.12, 0, 0), "root": (0, 0, 0, 1.2),
          "hl": (-0.2, 0.15, 0.2), "hr": (0.25, 0.2, 0.25)}),
    (40, {"root": (0, 0, 0, 0.75), "fr": (0.62, 0.40, 0.38, 0.75, 0.0), "fl": (0.48, 0.40, 0.52, 0.75, 0.0),
          "kr": (0.4, 0.9, 1.0), "kl": (0.2, 0.9, 1.0), "pel": (0.12, -0.23, -0.04), "torso": (0.0, 0.1, 0), "head": (0.05, 0.1, 0)}),
    (50, {"root": (0, 0, 0, 0.15), "fr": (0.30, 0.32, 0.60, 0.2, 0.0), "fl": (0.10, 0.34, 0.63, 0.2, 0.0), "pel": (0.02, -0.23, -0.05)}),
    (58, {"fl": (-0.12, 0.32, 0.60, 0.0, 0.0), "root": (0, 0, 0, 0.0), "hr": (0.50, 0.28, 0.24), "torso": (-0.04, 0.15, 0),
          "kr": SEAT["kr"], "kl": SEAT["kl"], "head": (0.0, 0.45, 0)}),
    (66, {"hr": (0.36, 0.32, 0.22)}),
    (76, {"hr": WHL_R, "hl": WHL_L, "torso": SEAT["torso"], "head": Z3, "per": SEAT["per"], "pel_l": SEAT["pel_l"]}),
    (84, {}),
])

# ------------------------------------------------------------------ çatışma
AIM = {"hr": (0.12, 0.50, 0.58), "hl": (0.04, 0.45, 0.50), "torso": (0.09, 0.14, 0), "head": (0.02, 0.1, 0)}
clip("silah_cek", 28, [
    (0, rest_all()),
    (7, {"hr": (0.25, -0.02, -0.09), "torso": (0.03, 0.12, 0), "head": (0.05, 0.05, 0)}),
    (11, {"hr": (0.26, 0.01, -0.07)}),
    (19, {"hr": (0.16, 0.36, 0.44), "hl": (0.0, 0.3, 0.35), "torso": (0.07, 0.14, 0)}),
    (28, AIM),
])
clip("siper_dal", 36, [
    (0, rest_all()),
    (6, {"torso": (0.28, 0, 0), "head": (0.22, 0, 0), "hl": (-0.10, 0.58, 0.24), "hr": (0.12, 0.60, 0.22), "pel": (0, -0.10, 0.05)}),
    (14, {"pel": (0, -0.34, 0.12), "fr": (0.14, 0.06, 0.24, 0.1, 0.0), "fl": (-0.12, 0.06, -0.12, -0.1, 0.0)}),
    (22, {"pel": (0, -0.50, 0.06), "torso": (0.46, 0.05, 0), "hl": (-0.18, 0.24, 0.30), "hr": (0.18, 0.26, 0.30), "head": (0.1, 0, 0)}),
    (36, {"pel": (0, -0.52, 0.0), "torso": (0.48, 0.08, 0), "hl": (-0.18, 0.12, 0.32), "hr": (0.18, 0.12, 0.32), "head": (0.0, 0, 0),
          "fr": (0.12, 0.06, 0.12, 0.0, 0.0), "fl": (-0.12, 0.06, -0.06, 0.0, 0.0)}),
], hold=True)
clip("irkil", 32, [
    (0, rest_all()),
    (4, {"pel": (0, -0.07, -0.02), "torso": (0.22, 0, 0), "head": (0.28, 0, 0), "hr": (0.12, 0.50, 0.24), "hl": (-0.12, 0.50, 0.24)}),
    (14, {"pel": (0, -0.09, -0.03), "torso": (0.25, 0, 0)}),
    (32, {"pel": (0, -0.05, 0), "torso": (0.15, 0, 0), "head": (0.1, 0, 0), "hr": (0.2, 0.1, 0.2), "hl": (-0.2, 0.1, 0.2)}),
], hold=True)
clip("kalk", 34, [
    (0, {"pel": (0, -0.52, 0.0), "torso": (0.48, 0.08, 0), "hl": (-0.18, 0.12, 0.32), "hr": (0.18, 0.12, 0.32), "head": Z3,
         "fr": (0.12, 0.06, 0.12, 0.0, 0.0), "fl": (-0.12, 0.06, -0.06, 0.0, 0.0), "per": R["per"], "pel_l": R["pel_l"],
         "kr": R["kr"], "kl": R["kl"], "root": (0, 0, 0, 0)}),
    (12, {"pel": (0, -0.36, 0.05), "torso": (0.50, 0, 0), "head": (-0.1, 0, 0)}),
    (24, {"pel": (0, -0.06, 0.02), "torso": (0.12, 0, 0), "hr": R["hr"], "hl": R["hl"],
          "fr": R["fr"], "fl": R["fl"]}),
    (34, rest_all()),
])
clip("kos_dur_bak", 76, [
    (0, dict(rest_all(), torso=(0.22, 0, 0), pel=(0, -0.05, 0.06))),
    (10, {"torso": (0.05, 0, 0), "pel": (0, -0.07, -0.02), "head": (-0.05, 0, 0)}),
    (22, {"torso": (0.03, 0.15, 0), "pel": (0, -0.02, 0), "head": (0.0, 0.6, 0)}),
    (38, {"torso": (0.03, -0.18, 0), "head": (0.0, -0.6, 0)}),
    (54, {"torso": (0.08, 0, 0), "head": (0.06, 0, 0), "pel": (0, -0.01, 0)}),
    (76, rest_all()),
])

# konuşma jestleri göğüs altı hizasına (ilk sürümde eller bel hizasında kalıyordu)
for _nm in ("konus_sakin", "konus_anlat", "konus_vurgu", "konus_kizgin"):
    for _f, _d in CLIPS[_nm]["keys"]:
        for _h in ("hr", "hl"):
            if _h in _d and tuple(_d[_h]) != tuple(R[_h]) and _d[_h][1] > -0.1:
                _v = _d[_h]
                _d[_h] = (_v[0], _v[1] + 0.10, _v[2] + 0.02)

clip("masa_devir", 30, [
    (0, rest_all()),
    (6, {"torso": (0.42, 0, 0), "head": (0.15, 0, 0), "hr": (0.18, -0.08, 0.42), "hl": (-0.18, -0.08, 0.42), "pel": (0, -0.12, 0.05),
         "fl": (-0.1, 0.06, 0.25, 0.0, 0.0)}),
    (12, {"torso": (0.2, 0, 0), "hr": (0.20, 0.22, 0.50), "hl": (-0.20, 0.22, 0.50), "pel": (0, -0.06, 0.1)}),
    (17, {"torso": (0.12, 0, 0), "hr": (0.18, 0.18, 0.60), "hl": (-0.18, 0.18, 0.60), "head": (0.0, 0, 0)}),
    (30, dict(rest_all(), torso=(0.2, 0, 0), pel=(0, -0.08, 0.05))),
])

# ------------------------------------------------------------------ hepsini kur + pişir + yaz
def run_all(out_path):
    data = {"fps": FPS, "clips": {}}
    for nm, c in CLIPS.items():
        st = dict(REST)
        if c["start"]:
            st.update(c["start"])
        act = make_clip(nm, c["keys"], c["len"], st)
        b = bake(act, c["len"])
        b["len"] = c["len"]
        b["loop"] = c["loop"]
        b["hold"] = c["hold"]
        if c["mask"]:
            b["mask"] = c["mask"]
        data["clips"][nm] = b
    with open(out_path, "w", encoding="utf-8") as fh:
        json.dump(data, fh, separators=(",", ":"))
    return list(data["clips"].keys())

OUT_DIR = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender")
os.makedirs(OUT_DIR, exist_ok=True)
names = run_all(os.path.join(OUT_DIR, "klipler.json"))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT_DIR, "hirt_sinematik_anim.blend"))
result = {"clips": len(names), "v": 5}
