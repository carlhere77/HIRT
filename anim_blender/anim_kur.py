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
