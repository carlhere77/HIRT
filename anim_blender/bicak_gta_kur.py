# HIRT v0.94.0 — GTA 5 TARZI BIÇAK ANİMASYONLARI (Blender 5.x)
# Oyundaki HumanModel'in eklem düzeni ve ölçüleriyle bire bir vekil iskelet kurulur (boş nesneler + basit uzuv
# geometrisi), bıçak hareketleri Blender eğrileriyle (Bezier + kolaylaştırma: hazırlık → hızlanarak temas →
# yavaşlayarak savurma sonu → hafif taşmalı toparlanma) anahtarlanır, sık örneklenip oyunun anahtar kare biçiminde
# JSON'a yazılır (assets/anim/bicak_gta.json). Her hareketten önizleme kareleri işlenir (onizleme/*.png).
#
# Tarz (GTA V yakın dövüş bıçak seti): alçak, kapalı gard — bıçak eli göğüs/kalça hizasında, bıçak ileri; boş el
# önde göğsü korur; dizler bükük, gövde yan (bladed) durur. Vuruşlar kısa ve keskin: küçük hazırlık, ağırlık öne,
# omuz ve kalça birlikte döner, temas anında kol tam açılır, ardından gövde savrulur ve gard'a geri döner.
#   slash       — öndel kesme (sağdan sola, göğüs hizası)            temas ≈ 0.42
#   backslash   — ters kesme (soldan sağa, dirsek bükük çıkış)      temas ≈ 0.42
#   thrust      — adımlı karın saplaması (bıçak kalçadan çıkar)       temas ≈ 0.45
#   stab        — hızlı kısa saplama                                 temas ≈ 0.45
#   lunge_stab  — ağır atılış: çökme, yaylanma, derin saplama        temas ≈ 0.48
#   knife_overhead — tepeden saplama (bıçak yukarıda, gövdeyle iner) temas ≈ 0.50
#
# Eksen eşlemesi: Godot (y yukarı, model ileri +z, sağ kol +x) → Blender (z yukarı): konum (x, −z, y);
# Godot Node3D euler (YXZ) → Blender rotation_mode 'YXZ', açı (gx, −gz, gy).
import bpy, math, json, os

ROOT = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "bicak")
os.makedirs(os.path.join(ROOT, "onizleme"), exist_ok=True)
FPS = 60
FR = 60          # her hareket 60 kare (normalize u = kare / 60)

def gpos(x, y, z):
    return (x, -z, y)

def grot(v):
    return (v[0], -v[2], v[1])

def ungrot(e):
    return [e[0], e[2], -e[1]]

# ---------------------------------------------------------------- sahne
for sc in list(bpy.data.scenes):
    if sc.name.startswith("BICAK"):
        bpy.data.scenes.remove(sc)
scene = bpy.data.scenes.new("BICAK_GTA")
scene.render.fps = FPS
scene.frame_start = 0
scene.frame_end = FR
col = bpy.data.collections.new("BICAK_RIG")
scene.collection.children.link(col)
# arayüzde etkin olmayan sahne değerlendirilmez (frame_set kareyi uygulamaz): iş bitene kadar etkin sahne yapılır
_win = bpy.context.window
_prev_scene = _win.scene if _win else None
if _win:
    _win.scene = scene

def mat(nm, c):
    m = bpy.data.materials.get(nm) or bpy.data.materials.new(nm)
    m.diffuse_color = (*c, 1.0)
    return m
M_GOVDE = mat("bk_govde", (0.75, 0.55, 0.45))
M_GIYSI = mat("bk_giysi", (0.18, 0.2, 0.26))
M_PANT = mat("bk_pant", (0.12, 0.12, 0.14))
M_BICAK = mat("bk_bicak", (0.85, 0.87, 0.9))
M_SAP = mat("bk_sap", (0.08, 0.07, 0.06))

def empty(nm, parent, gp):
    o = bpy.data.objects.new(nm, None)
    o.empty_display_size = 0.05
    col.objects.link(o)
    if parent:
        o.parent = parent
    o.location = gpos(*gp)
    o.rotation_mode = 'YXZ'
    return o

def limb(nm, parent, length, r, m, dir_y=-1.0):
    """parent'in yerel −y (Godot) yönünde uzanan silindir uzuv"""
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=length, vertices=12)
    o = bpy.context.active_object
    o.name = nm
    for c in o.users_collection:
        c.objects.unlink(o)
    col.objects.link(o)
    o.data.materials.append(m)
    o.parent = parent
    o.rotation_mode = 'XYZ'
    o.rotation_euler = (0, 0, 0)          # Blender z = Godot y
    o.location = (0, 0, dir_y * length / 2)
    return o

def boxm(nm, parent, size_g, loc_g, m):
    bpy.ops.mesh.primitive_cube_add(size=1.0)
    o = bpy.context.active_object
    o.name = nm
    for c in o.users_collection:
        c.objects.unlink(o)
    col.objects.link(o)
    o.data.materials.append(m)
    o.parent = parent
    o.scale = (size_g[0], size_g[2], size_g[1])
    o.location = gpos(*loc_g)
    return o

# ---------------------------------------------------------------- iskelet (HumanModel ölçüleri, erkek, build 1.0)
HIP_X, SH_X = 0.095, 0.20
root = empty("kok", None, (0, 0, 0))
pelvis = empty("pelvis", root, (0, 0, 0))            # lunge/drop burada (z = lunge, y = −drop)
torso = empty("torso", pelvis, (0, 0.98, 0))
boxm("gogus", torso, (0.36, 0.5, 0.22), (0, 0.25, 0), M_GIYSI)
head = empty("head", torso, (0, 0.615, 0))
bpy.ops.mesh.primitive_uv_sphere_add(radius=0.11, segments=16, ring_count=10)
hm = bpy.context.active_object; hm.name = "bas"
for c in hm.users_collection: c.objects.unlink(hm)
col.objects.link(hm); hm.data.materials.append(M_GOVDE); hm.parent = head; hm.location = gpos(0, 0.08, 0.01)
boxm("burun", head, (0.03, 0.03, 0.05), (0, 0.07, 0.11), M_GOVDE)       # yüzün ön yönü
J = {"torso": torso, "head": head}
for side, sx in (("r", 1.0), ("l", -1.0)):
    sh = empty("sh_" + side, torso, (sx * SH_X, 0.47, 0))
    limb("ust_kol_" + side, sh, 0.29, 0.045, M_GIYSI)
    el = empty("el_" + side, sh, (0, -0.29, 0))
    limb("on_kol_" + side, el, 0.30, 0.038, M_GOVDE)
    hand = empty("hand_" + side, el, (0, -0.33, 0))
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.045, segments=10, ring_count=6)
    fo = bpy.context.active_object; fo.name = "yumruk_" + side
    for c in fo.users_collection: c.objects.unlink(fo)
    col.objects.link(fo); fo.data.materials.append(M_GOVDE); fo.parent = hand
    J["s" + side] = sh
    J["e" + side] = el
    if side == "r":
        # ileri tutuş: bıçak yumruktan ileri (+z), sap avuçta
        boxm("bicak_sap", hand, (0.025, 0.025, 0.11), (0, 0, 0.04), M_SAP)
        boxm("bicak_namlu", hand, (0.006, 0.03, 0.17), (0, 0.0, 0.18), M_BICAK)
    hip = empty("hip_" + side, pelvis, (sx * HIP_X, 0.93, 0))
    limb("uyluk_" + side, hip, 0.45, 0.065, M_PANT)
    kn = empty("kn_" + side, hip, (0, -0.45, 0))
    limb("baldir_" + side, kn, 0.45, 0.05, M_PANT)
    boxm("ayak_" + side, kn, (0.1, 0.06, 0.24), (0, -0.48, 0.06), M_PANT)
    J["h" + side] = hip
    J["k" + side] = kn
OBJ = {"torso": torso, "head": head, "sr": J["sr"], "sl": J["sl"], "er": J["er"], "el": J["el"],
       "hr": J["hr"], "hl": J["hl"], "kr": J["kr"], "kl": J["kl"]}

# ---------------------------------------------------------------- pozlar (Godot eklem değerleri, radyan)
def V(x, y=0.0, z=0.0):
    return (x, y, z)

# GTA V bıçak gardı: bıçak eli kalça-göğüs arası önde, boş el önde göğüs hizasında, gövde yan, dizler bükük
GUARD = {"sr": V(-0.55, -0.10, 0.12), "er": V(-1.45), "sl": V(-0.95, 0.30, -0.05), "el": V(-1.30),
         "torso": V(0.14, 0.30, 0.0), "head": V(0.04, -0.22, 0.0), "hr": V(0.18), "kr": V(0.42), "hl": V(-0.30), "kl": V(0.40),
         "lunge": 0.0, "drop": 0.07}

def P(**o):
    d = dict(GUARD)
    d.update(o)
    return d

# [u, poz, bu kareye GELİŞ eğrisi]  — eğriler: "hazir" (sine in-out), "vurus" (expo in: temasa hızlanarak),
# "savur" (quad out: yavaşlayarak), "otur" (back out: hafif taşarak gard'a oturma)
ACTS = {
    "slash": [
        [0.00, GUARD, "hazir"],
        [0.18, P(torso=V(0.10, 0.66, 0.03), sr=V(-1.30, 0.0, 1.05), er=V(-1.25), head=V(0.05, -0.38, 0.0),
                 hr=V(0.26), kr=V(0.52), hl=V(-0.33), kl=V(0.46), drop=0.10, sl=V(-1.05, 0.25, 0.0), el=V(-1.9)), "hazir"],
        [0.42, P(torso=V(0.16, -0.30, 0.0), sr=V(-1.48, 0.0, -0.15), er=V(-0.30), head=V(0.06, 0.10, 0.0),
                 hr=V(-0.05), kr=V(0.55), hl=V(-0.15), kl=V(0.42), lunge=0.16, drop=0.11, sl=V(-0.55, 0.0, 0.35), el=V(-2.0)), "vurus"],
        [0.55, P(torso=V(0.18, -0.88, -0.03), sr=V(-1.40, 0.0, -1.08), er=V(-0.42), head=V(0.06, 0.26, 0.0),
                 hr=V(-0.10), kr=V(0.58), hl=V(-0.12), kl=V(0.45), lunge=0.18, drop=0.11, sl=V(-0.5, 0.0, 0.4), el=V(-2.05)), "savur"],
        [0.78, P(torso=V(0.15, -0.20, 0.0), sr=V(-1.0, 0.0, -0.18), er=V(-1.25), lunge=0.06, drop=0.08), "otur"],
        [1.00, GUARD, "hazir"]],
    "backslash": [
        [0.00, GUARD, "hazir"],
        [0.17, P(torso=V(0.12, -0.72, -0.02), sr=V(-1.35, 0.0, -1.05), er=V(-1.80), head=V(0.05, 0.32, 0.0),
                 hr=V(0.15), kr=V(0.48), hl=V(-0.30), kl=V(0.46), drop=0.10, sl=V(-0.75, 0.2, 0.2), el=V(-2.0)), "hazir"],
        [0.42, P(torso=V(0.15, 0.25, 0.0), sr=V(-1.50, 0.0, 0.35), er=V(-0.25), head=V(0.06, -0.15, 0.0),
                 hr=V(0.02), kr=V(0.55), hl=V(-0.20), kl=V(0.45), lunge=0.15, drop=0.11, sl=V(-0.6, 0.0, 0.3), el=V(-2.0)), "vurus"],
        [0.55, P(torso=V(0.15, 0.78, 0.03), sr=V(-1.35, 0.0, 1.15), er=V(-0.40), head=V(0.05, -0.32, 0.0),
                 hr=V(0.05), kr=V(0.55), hl=V(-0.22), kl=V(0.45), lunge=0.17, drop=0.11, sl=V(-0.6, 0.0, 0.3), el=V(-2.0)), "savur"],
        [0.78, P(torso=V(0.14, 0.38, 0.0), sr=V(-0.95, 0.0, 0.32), er=V(-1.30), lunge=0.06, drop=0.08), "otur"],
        [1.00, GUARD, "hazir"]],
    "thrust": [
        [0.00, GUARD, "hazir"],
        [0.20, P(sr=V(-0.45, 0.0, 0.30), er=V(-1.85), torso=V(0.10, 0.48, 0.02), head=V(0.06, -0.3, 0.0),
                 hr=V(0.26), kr=V(0.56), hl=V(-0.36), kl=V(0.56), drop=0.12, lunge=-0.04, sl=V(-1.25, 0.25, 0.0), el=V(-1.55)), "hazir"],
        [0.45, P(sr=V(-1.40, 0.0, -0.08), er=V(-0.06), torso=V(0.30, -0.50, 0.02), head=V(0.12, 0.20, 0.0),
                 hr=V(0.05), kr=V(0.42), hl=V(-0.48), kl=V(0.65), lunge=0.30, drop=0.12, sl=V(-0.55, 0.0, 0.3), el=V(-2.1)), "vurus"],
        [0.60, P(sr=V(-1.33, 0.0, -0.04), er=V(-0.16), torso=V(0.33, -0.60, 0.03), head=V(0.12, 0.22, 0.0),
                 hr=V(0.06), kr=V(0.44), hl=V(-0.46), kl=V(0.64), lunge=0.30, drop=0.12, sl=V(-0.55, 0.0, 0.3), el=V(-2.1)), "savur"],
        [0.82, P(sr=V(-0.95, 0.0, 0.15), er=V(-1.2), torso=V(0.18, -0.05, 0.0), lunge=0.08, drop=0.08), "otur"],
        [1.00, GUARD, "hazir"]],
    "stab": [
        [0.00, GUARD, "hazir"],
        [0.22, P(sr=V(-0.55, 0.0, 0.25), er=V(-1.8), torso=V(0.12, 0.40, 0.0), lunge=-0.02, drop=0.10, kr=V(0.5), kl=V(0.5)), "hazir"],
        [0.45, P(sr=V(-1.42, 0.0, -0.05), er=V(-0.12), torso=V(0.26, -0.45, 0.0), lunge=0.22, drop=0.11,
                 hl=V(-0.40), kl=V(0.55), sl=V(-0.6, 0.0, 0.3), el=V(-2.05), head=V(0.1, 0.18, 0.0)), "vurus"],
        [0.60, P(sr=V(-1.36, 0.0, -0.03), er=V(-0.2), torso=V(0.27, -0.50, 0.0), lunge=0.22, drop=0.11, hl=V(-0.40), kl=V(0.55)), "savur"],
        [0.82, P(sr=V(-0.95, 0.0, 0.12), er=V(-1.25), torso=V(0.16, 0.05, 0.0), lunge=0.06), "otur"],
        [1.00, GUARD, "hazir"]],
    "lunge_stab": [
        [0.00, GUARD, "hazir"],
        [0.24, P(sr=V(-0.55, 0.0, 0.45), er=V(-1.85), torso=V(0.40, 0.58, 0.08), head=V(0.20, -0.32, 0.0),
                 hr=V(-0.45), kr=V(1.05), hl=V(-0.70), kl=V(1.05), drop=0.20, lunge=-0.08, sl=V(-1.05, 0.2, 0.0), el=V(-1.7)), "hazir"],
        [0.48, P(sr=V(-1.74, 0.0, -0.08), er=V(-0.05), torso=V(0.55, -0.62, 0.06), head=V(0.28, 0.25, 0.0),
                 hr=V(0.25), kr=V(0.35), hl=V(-1.0), kl=V(1.25), lunge=0.46, drop=0.20, sl=V(-0.4, 0.0, 0.4), el=V(-2.1)), "vurus"],
        [0.64, P(sr=V(-1.68, 0.0, -0.05), er=V(-0.12), torso=V(0.55, -0.66, 0.06), head=V(0.27, 0.26, 0.0),
                 hr=V(0.22), kr=V(0.38), hl=V(-0.98), kl=V(1.22), lunge=0.47, drop=0.20, sl=V(-0.4, 0.0, 0.4), el=V(-2.1)), "savur"],
        [0.86, P(torso=V(0.24, -0.15, 0.0), sr=V(-1.0, 0.0, 0.2), er=V(-1.2), hl=V(-0.38), kl=V(0.56), lunge=0.12, drop=0.09), "otur"],
        [1.00, GUARD, "hazir"]],
    "knife_overhead": [
        [0.00, GUARD, "hazir"],
        [0.28, P(sr=V(-2.85, 0.0, 0.25), er=V(-1.35), torso=V(-0.22, 0.30, 0.0), head=V(-0.05, -0.2, 0.0),
                 hr=V(0.25), kr=V(0.45), hl=V(-0.30), kl=V(0.45), drop=0.06, sl=V(-1.3, 0.3, 0.2), el=V(-1.5)), "hazir"],
        [0.50, P(sr=V(-0.95, 0.0, 0.0), er=V(-0.35), torso=V(0.48, -0.35, 0.0), head=V(0.25, 0.1, 0.0),
                 hr=V(-0.10), kr=V(0.55), hl=V(-0.45), kl=V(0.65), lunge=0.28, drop=0.16, sl=V(-0.7, 0.0, 0.35), el=V(-1.9)), "vurus"],
        [0.64, P(sr=V(-0.80, 0.0, 0.0), er=V(-0.45), torso=V(0.55, -0.40, 0.0), head=V(0.28, 0.1, 0.0),
                 hr=V(-0.10), kr=V(0.6), hl=V(-0.45), kl=V(0.68), lunge=0.29, drop=0.17, sl=V(-0.7, 0.0, 0.35), el=V(-1.9)), "savur"],
        [0.86, P(sr=V(-1.0, 0.0, 0.15), er=V(-1.2), torso=V(0.2, -0.05, 0.0), lunge=0.08, drop=0.09), "otur"],
        [1.00, GUARD, "hazir"]],
}
EGRI = {"hazir": ('SINE', 'EASE_IN_OUT'), "vurus": ('EXPO', 'EASE_IN'), "savur": ('QUAD', 'EASE_OUT'), "otur": ('BACK', 'EASE_OUT')}

def key_pose(f, pose, egri):
    for k, o in OBJ.items():
        o.rotation_euler = grot(pose[k])
        o.keyframe_insert("rotation_euler", frame=f)
    pelvis.location = gpos(0, -pose["drop"], pose["lunge"])
    pelvis.keyframe_insert("location", frame=f)

def set_interp(act_obj_list, frames_egri):
    for o in act_obj_list:
        ad = o.animation_data
        if ad is None or ad.action is None:
            continue
        for fc in _fcurves(ad.action):
            for kp in fc.keyframe_points:
                f = int(round(kp.co[0]))
                ip, ez = EGRI[frames_egri.get(f, "hazir")]
                kp.interpolation = ip
                kp.easing = ez
                if ip == 'BACK':
                    kp.back = 0.9

def _fcurves(action):
    if hasattr(action, "fcurves") and len(action.fcurves) > 0:
        return list(action.fcurves)
    out = []
    for layer in getattr(action, "layers", []):
        for strip in layer.strips:
            for cb in strip.channelbags:
                out.extend(cb.fcurves)
    return out

ALL = list(OBJ.values()) + [pelvis]
export = {"_bilgi": "HIRT v0.94.0 — Blender'da (bicak_gta_kur.py) anahtarlanan GTA V tarzı bıçak seti; u = normalize zaman, 'lin' = sık örnek",
          "guard": {k: (list(v) if isinstance(v, tuple) else v) for k, v in GUARD.items()}, "acts": {}}
renders = []
for name, keys in ACTS.items():
    for o in ALL:
        o.animation_data_clear()
    # Blender eğrileri: bir kareye GELİŞ eğrisi, önceki anahtarın interpolation'ı ile belirlenir
    frames_egri = {}
    for i, (u, pose, egri) in enumerate(keys):
        f = int(round(u * FR))
        key_pose(f, pose, egri)
        if i > 0:
            prev_f = int(round(keys[i - 1][0] * FR))
            frames_egri[prev_f] = egri
    set_interp(ALL, frames_egri)
    # sık örnekleme (her 3 kare = 0.05 u) → oyun biçimi
    frames = [[0.0, {}]]
    for f in range(3, FR, 3):
        scene.frame_set(f)
        bpy.context.view_layer.update()
        d = {}
        for k, o in OBJ.items():
            e = o.rotation_euler
            d[k] = [round(v, 4) for v in ungrot((e[0], e[1], e[2]))]
        loc = pelvis.location
        d["lunge"] = round(-loc[1], 4)
        d["drop"] = round(-loc[2], 4)
        frames.append([round(f / FR, 4), d, "lin"])
    frames.append([1.0, {}])
    export["acts"][name] = frames
    renders.append(name)
    # önizleme: 6 kare, 3/4 önden kamera
    if bpy.app.background or True:
        cam_data = bpy.data.cameras.get("bk_cam") or bpy.data.cameras.new("bk_cam")
        cam = bpy.data.objects.get("bk_cam_o")
        if cam is None:
            cam = bpy.data.objects.new("bk_cam_o", cam_data)
            col.objects.link(cam)
        cam_data.lens = 40
        scene.camera = cam
        cam.location = (2.2, -2.9, 1.35)
        cam.rotation_euler = (math.radians(80), 0, math.radians(37))
        if not bpy.data.objects.get("bk_isik"):
            ld = bpy.data.lights.new("bk_isik", 'SUN'); ld.energy = 3.5
            lo = bpy.data.objects.new("bk_isik", ld); col.objects.link(lo); lo.rotation_euler = (math.radians(50), 0, math.radians(30))
        scene.render.engine = 'BLENDER_WORKBENCH'
        scene.display.shading.color_type = 'MATERIAL'
        scene.render.resolution_x = 360
        scene.render.resolution_y = 420
        scene.render.film_transparent = False
        if scene.world is None:
            scene.world = bpy.data.worlds.new("bk_world")
        for f in (0, 11, 25, 30, 38, 50):
            scene.frame_set(f)
            scene.render.filepath = os.path.join(ROOT, "onizleme", "%s_%02d.png" % (name, f))
            bpy.ops.render.render(write_still=True, scene=scene.name)

if _win and _prev_scene:
    _win.scene = _prev_scene
with open(os.path.join(ROOT, "bicak_gta.json"), "w", encoding="utf-8") as fh:
    json.dump(export, fh, ensure_ascii=False)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, "bicak_gta.blend"), copy=True)
result = {"acts": renders, "json": os.path.join(ROOT, "bicak_gta.json")}
print("BICAK_TAMAM", result)
