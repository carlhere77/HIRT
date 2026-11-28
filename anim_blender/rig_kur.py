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
