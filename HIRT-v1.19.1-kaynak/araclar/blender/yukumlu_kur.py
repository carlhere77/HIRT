# HIRT — Yükümlü Er Bölüğü modelleri (Kling referanslı). Blender'da çalışır.
# Godot (x, y, z) -> Blender (x, -z, y). Model önü Godot +z = Blender -y. Orijin: zemin merkezi.
import bpy, bmesh, math, os
from mathutils import Vector, Matrix

OUT = os.path.expanduser("~/Downloads/HIRT_yukumlu/out/")
os.makedirs(OUT, exist_ok=True)

def temizle():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for m in list(bpy.data.meshes):
        if m.users == 0:
            bpy.data.meshes.remove(m)

MATS = {}
def mat(name, col, rough=0.8, metal=0.0, alpha=1.0):
    key = name
    if key in MATS:
        return MATS[key]
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = (col[0], col[1], col[2], 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if alpha < 1.0:
        b.inputs["Alpha"].default_value = alpha
    MATS[key] = m
    return m

def P():
    return dict(
        cephe=mat("cephe", (0.80, 0.74, 0.58), 0.85),
        ic=mat("ic", (0.90, 0.89, 0.84), 0.9),
        ic_alt=mat("ic_alt", (0.40, 0.46, 0.34), 0.8),
        haki=mat("haki", (0.27, 0.31, 0.17), 0.8),
        kiremit=mat("kiremit", (0.55, 0.16, 0.08), 0.75),
        beyaz=mat("beyaz", (0.93, 0.93, 0.91), 0.5),
        cerceve=mat("cerceve", (0.95, 0.95, 0.94), 0.4),
        cam=mat("cam", (0.25, 0.35, 0.40), 0.05, 0.0, 0.35),
        mozaik=mat("mozaik", (0.62, 0.60, 0.55), 0.5),
        beton=mat("beton", (0.60, 0.60, 0.58), 0.9),
        celik=mat("celik", (0.62, 0.64, 0.66), 0.35, 0.8),
        galvaniz=mat("galvaniz", (0.70, 0.72, 0.73), 0.4, 0.7),
        tel=mat("tel", (0.72, 0.74, 0.75), 0.4, 0.6),
        seramik=mat("seramik", (0.96, 0.96, 0.95), 0.15),
        laminat=mat("laminat", (0.48, 0.58, 0.62), 0.5),
        sari=mat("sari", (0.95, 0.75, 0.10), 0.6),
        kirmizi=mat("kirmizi", (0.70, 0.06, 0.06), 0.5),
        siyah=mat("siyah", (0.05, 0.05, 0.06), 0.6),
        pirinc=mat("pirinc", (0.85, 0.65, 0.25), 0.25, 0.9),
        deri=mat("deri", (0.92, 0.90, 0.85), 0.6),
        ahsap=mat("ahsap", (0.45, 0.30, 0.17), 0.7),
        lastik=mat("lastik", (0.08, 0.08, 0.08), 0.9),
    )

PARCALAR = []
def kutu(sx, sy, sz, cx, cy, cz, m, rot=(0, 0, 0)):
    """Godot boyut/merkez ile kutu: (sx, sy(yukarı), sz), merkez (cx, cy, cz)."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * sx, -v.co.z * sz * -1 if False else v.co.y * sz, v.co.z * sy))
    me = bpy.data.meshes.new("k")
    bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("k", me)
    bpy.context.collection.objects.link(o)
    o.rotation_euler = rot
    o.location = (cx, -cz, cy)
    o.data.materials.append(m)
    PARCALAR.append(o)
    return o

def silindir(r, h, cx, cy, cz, m, eksen="y", seg=16, r2=None):
    bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r, radius2=r if r2 is None else r2, depth=h, location=(0, 0, 0))
    o = bpy.context.active_object
    if eksen == "y":      # Godot yukarı = Blender z
        pass
    elif eksen == "x":
        o.rotation_euler = (0, math.pi / 2, 0)
    elif eksen == "z":    # Godot z = Blender y
        o.rotation_euler = (math.pi / 2, 0, 0)
    o.location = (cx, -cz, cy)
    o.data.materials.append(m)
    PARCALAR.append(o)
    return o

def mesh_obj(verts, faces, m):
    me = bpy.data.meshes.new("m")
    me.from_pydata([(v[0], -v[2], v[1]) for v in verts], [], faces)
    me.update()
    o = bpy.data.objects.new("m", me)
    bpy.context.collection.objects.link(o)
    o.data.materials.append(m)
    PARCALAR.append(o)
    return o

def bitir(ad):
    global PARCALAR
    for o in bpy.context.selected_objects:
        o.select_set(False)
    for o in PARCALAR:
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.context.view_layer.objects.active = PARCALAR[0]
    for o in PARCALAR:
        o.select_set(True)
    bpy.ops.object.join()
    ob = bpy.context.active_object
    ob.name = ad
    # yüzey normalleri, düz gölgelendirme
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.shade_flat()
    bpy.ops.export_scene.gltf(filepath=OUT + ad + ".glb", export_format="GLB", use_selection=True, export_apply=True)
    PARCALAR = []
    return ob

# ---------------------------------------------------------------- yükümlü koğuşu (kabuk)
W, D, H = 44.0, 14.0, 3.6
T = 0.25
KAPILAR = [-12.0, 5.0, 17.0]          # yerel x (Godot), kuzey cephe z=-7
BOLME = [-2.0, 12.0]

def duvar_x(z, a0, a1, acik, m_dis, m_ic, ic_yon):
    """x boyunca duvar (kalınlık z'de), acik: [(merkez, genişlik, alt, üst)]. ic_yon: iç yüz +1/-1 (z)."""
    kes = sorted(acik)
    xs = [a0]
    for c, w_, alt, ust in kes:
        xs += [c - w_ / 2, c + w_ / 2]
    xs.append(a1)
    for i in range(0, len(xs), 2):
        x0, x1 = xs[i], xs[i + 1]
        if x1 - x0 > 0.01:
            kutu(x1 - x0, H, T, (x0 + x1) / 2, H / 2, z, m_dis)
    for c, w_, alt, ust in kes:
        if alt > 0.01:
            kutu(w_, alt, T, c, alt / 2, z, m_dis)
        kutu(w_, H - ust, T, c, ust + (H - ust) / 2, z, m_dis)
        if alt > 0.01:   # pencere: çerçeve, cam, denizlik
            fz = z
            kutu(w_ + 0.12, 0.08, 0.08, c, alt - 0.02, fz, P_["cerceve"])
            kutu(w_ + 0.12, 0.08, 0.08, c, ust + 0.02, fz, P_["cerceve"])
            kutu(0.08, ust - alt, 0.08, c - w_ / 2 - 0.02, (alt + ust) / 2, fz, P_["cerceve"])
            kutu(0.08, ust - alt, 0.08, c + w_ / 2 + 0.02, (alt + ust) / 2, fz, P_["cerceve"])
            kutu(0.05, ust - alt, 0.06, c, (alt + ust) / 2, fz, P_["cerceve"])
            kutu(w_, ust - alt, 0.02, c, (alt + ust) / 2, fz, P_["cam"])
            kutu(w_ + 0.25, 0.05, 0.3, c, alt - 0.06, fz - ic_yon * 0.12, P_["beton"])
    # iç kaplama (açık renk) ve yeşil lambri
    zi = z + ic_yon * (T / 2 + 0.011)
    for i in range(0, len(xs), 2):
        x0, x1 = xs[i], xs[i + 1]
        if x1 - x0 > 0.01:
            kutu(x1 - x0, H - 0.15, 0.02, (x0 + x1) / 2, (H - 0.15) / 2, zi, m_ic)
            kutu(x1 - x0, 1.1, 0.025, (x0 + x1) / 2, 0.55 + 0.12, zi + ic_yon * 0.004, P_["ic_alt"])
    # dış kaide bandı
    zo = z - ic_yon * (T / 2 + 0.02)
    for i in range(0, len(xs), 2):
        x0, x1 = xs[i], xs[i + 1]
        if x1 - x0 > 0.01:
            kutu(x1 - x0, 0.6, 0.04, (x0 + x1) / 2, 0.3, zo, P_["haki"])
            kutu(x1 - x0, 0.12, 0.06, (x0 + x1) / 2, H - 0.3, zo, P_["beyaz"])

def bina():
    hx, hz = W / 2, D / 2
    # zemin döşemesi
    kutu(W, 0.12, D, 0, 0.06, 0, P_["mozaik"])
    # kuzey cephe: kapılar + pencereler
    acik = [(k, 1.3, 0.0, 2.3) for k in KAPILAR]
    for x in [-19.5, -15.8, -8.4, -4.8, 1.4, 8.6, 13.8, 20.2]:
        acik.append((x, 1.4, 1.0, 2.35))
    duvar_x(-hz + T / 2, -hx, hx, [a for a in acik if a[2] == 0.0] + [a for a in acik if a[2] > 0], P_["cephe"], P_["ic"], +1)
    # güney cephe: pencereler
    acik_g = [(x, 1.4, 1.0, 2.35) for x in [-19.5, -15.5, -11.5, -7.5, -4.2, 1.0, 4.5, 8.5, 14.5, 18.5]]
    duvar_x(hz - T / 2, -hx, hx, acik_g, P_["cephe"], P_["ic"], -1)
    # batı/doğu duvarları
    for sx in (-1, 1):
        kutu(T, H, D, sx * (hx - T / 2), H / 2, 0, P_["cephe"])
        kutu(0.02, H - 0.15, D - 2 * T, sx * (hx - T - 0.011), (H - 0.15) / 2, 0, P_["ic"])
        kutu(0.025, 1.1, D - 2 * T, sx * (hx - T - 0.015), 0.67, 0, P_["ic_alt"])
        kutu(0.04, 0.6, D + 0.08, sx * (hx + 0.02), 0.3, 0, P_["haki"])
    # iç bölmeler
    for x in BOLME:
        kutu(0.15, H - 0.15, D - 2 * T, x, (H - 0.15) / 2, 0, P_["ic"])
        kutu(0.17, 1.1, D - 2 * T, x, 0.67, 0, P_["ic_alt"])
    # tavan
    kutu(W - 2 * T, 0.04, D - 2 * T, 0, H - 0.13, 0, P_["ic"])
    # beşik çatı (sırt x boyunca)
    ov = 0.6
    ridge = H + 2.1
    half = hz + ov
    ang = math.atan2(ridge - H, hz + ov)
    ln = math.hypot(half, ridge - H) + 0.1
    for s in (-1, 1):
        o = kutu(W + 2 * ov, 0.16, ln, 0, (H + ridge) / 2 + 0.06, s * half / 2, P_["kiremit"], rot=(s * ang, 0, 0))
        # kiremit sıraları (çizgi)
        for k in range(1, 9):
            t = k / 9.0
            zz = s * half * (1 - t)
            yy = H + (ridge - H) * t + 0.16
            kutu(W + 2 * ov, 0.04, 0.05, 0, yy, zz, P_["kiremit"])
    kutu(W + 2 * ov + 0.1, 0.22, 0.3, 0, ridge + 0.12, 0, P_["kiremit"])
    # alın üçgenleri
    for sx in (-1, 1):
        x = sx * (hx - 0.01)
        mesh_obj([(x, H, -hz), (x, H, hz), (x, ridge, 0)], [(0, 1, 2)], P_["cephe"])
        mesh_obj([(x, H, hz), (x, H, -hz), (x, ridge, 0)], [(0, 1, 2)], P_["cephe"])
    # oluklar ve iniş boruları
    for s in (-1, 1):
        kutu(W + 2 * ov, 0.12, 0.14, 0, H - 0.02, s * (hz + ov), P_["galvaniz"])
        for sx in (-1, 1):
            silindir(0.05, H, sx * (hx + 0.1), H / 2, s * (hz + 0.12), P_["galvaniz"])
    # saçak (giriş sundurması) ve sütunlar
    kutu(40.6, 0.18, 2.6, 0, 3.28, -hz - 1.25, P_["beyaz"])
    kutu(40.6, 0.08, 2.65, 0, 3.4, -hz - 1.25, P_["kiremit"])
    for k in range(6):
        cx = -19.0 + k * 7.6
        kutu(0.3, 3.2, 0.3, cx, 1.6, -hz - 2.0, P_["beyaz"])
        kutu(0.42, 0.15, 0.42, cx, 0.075, -hz - 2.0, P_["beton"])
        kutu(0.42, 0.12, 0.42, cx, 3.14, -hz - 2.0, P_["beyaz"])
    # kapı üstü lambalar
    for k in KAPILAR:
        kutu(0.25, 0.18, 0.2, k, 2.6, -hz - 0.1, P_["siyah"])
    bitir("yukumlu_bina")

# ---------------------------------------------------------------- tuvalet kabini (yerel +z ön, z=0 arka duvar)
def tuvalet_kabin():
    w, d, h = 1.3, 1.5, 2.0
    for sx in (-1, 1):
        kutu(0.04, h, d, sx * w / 2, 0.15 + h / 2, d / 2, P_["laminat"])
        for z in (0.1, d - 0.1):
            kutu(0.05, 0.15, 0.05, sx * w / 2, 0.075, z, P_["celik"])
    # kapı (yarı açık) ve kapı üst kayıt
    kutu(0.7, h - 0.2, 0.04, -w / 2 + 0.35 + 0.15, 0.25 + (h - 0.2) / 2, d + 0.2, P_["laminat"], rot=(0, 0, math.radians(35)))
    kutu(w, 0.05, 0.05, 0, 0.15 + h, d, P_["celik"])
    # alaturka hela taşı + rezervuar + boru
    kutu(0.55, 0.06, 0.8, 0, 0.03, 0.75, P_["seramik"])
    kutu(0.22, 0.02, 0.4, 0, 0.065, 0.7, P_["siyah"])
    kutu(0.45, 0.32, 0.18, 0, 1.75, 0.12, P_["seramik"])
    silindir(0.025, 1.6, 0.15, 0.95, 0.1, P_["celik"])
    silindir(0.08, 0.03, 0.5, 1.1, 0.04, P_["beyaz"], eksen="z")
    bitir("tuvalet_kabin")

def pisuvar():
    kutu(0.42, 0.62, 0.32, 0, 0.9, 0.16, P_["seramik"])
    kutu(0.32, 0.4, 0.06, 0, 0.88, 0.31, P_["siyah"])
    kutu(0.3, 0.02, 0.24, 0, 0.62, 0.18, P_["seramik"])
    silindir(0.02, 0.55, 0, 1.45, 0.04, P_["celik"])
    kutu(0.5, 0.02, 0.06, 0, 0.6, 0.03, P_["celik"])
    bitir("pisuvar")

def paspas_kova():
    silindir(0.2, 0.32, 0, 0.18, 0, P_["sari"], r2=0.17)
    kutu(0.3, 0.12, 0.12, 0, 0.38, 0.12, P_["sari"])
    silindir(0.015, 0.34, 0, 0.45, 0, P_["celik"], eksen="x")
    o = silindir(0.016, 1.35, 0.12, 0.75, -0.05, P_["ahsap"])
    o.rotation_euler = (math.radians(-12), math.radians(8), 0)
    kutu(0.34, 0.12, 0.1, 0.25, 0.08, -0.12, P_["beyaz"])
    bitir("paspas_kova")

# ---------------------------------------------------------------- bando
def bando_davul():
    silindir(0.36, 0.32, 0, 0.85, 0, P_["kirmizi"], eksen="z", seg=24)
    for s in (-1, 1):
        silindir(0.37, 0.02, 0, 0.85, s * 0.165, P_["deri"], eksen="z", seg=24)
        silindir(0.38, 0.03, 0, 0.85, s * 0.18, P_["pirinc"], eksen="z", seg=24)
    for k in range(8):
        a = k / 8 * math.tau
        kutu(0.015, 0.015, 0.36, math.cos(a) * 0.37, 0.85 + math.sin(a) * 0.37, 0, P_["pirinc"])
    # sehpa ayakları
    for sx in (-1, 1):
        o = kutu(0.03, 0.7, 0.03, sx * 0.22, 0.35, 0, P_["siyah"], rot=(0, sx * 0.2, 0))
    kutu(0.5, 0.03, 0.3, 0, 0.5, 0, P_["siyah"])
    # tokmak
    silindir(0.012, 0.35, 0.3, 1.15, 0.22, P_["ahsap"])
    silindir(0.05, 0.06, 0.3, 1.34, 0.22, P_["deri"])
    bitir("bando_davul")

def bando_trampet():
    silindir(0.2, 0.15, 0, 0.75, 0, P_["beyaz"], seg=20)
    silindir(0.205, 0.02, 0, 0.83, 0, P_["deri"], seg=20)
    silindir(0.21, 0.025, 0, 0.67, 0, P_["celik"], seg=20)
    silindir(0.21, 0.025, 0, 0.83, 0, P_["celik"], seg=20)
    for k in range(3):
        a = k / 3 * math.tau
        o = kutu(0.02, 0.7, 0.02, math.cos(a) * 0.14, 0.34, math.sin(a) * 0.14, P_["celik"])
    silindir(0.012, 0.7, 0, 0.35, 0, P_["celik"])
    for s in (-1, 1):
        o = silindir(0.008, 0.38, s * 0.08, 0.9, 0.12, P_["ahsap"], eksen="z")
    bitir("bando_trampet")

def trompet_sehpa():
    # nota sehpası
    silindir(0.012, 1.1, 0, 0.55, 0, P_["siyah"])
    for k in range(3):
        a = k / 3 * math.tau
        kutu(0.02, 0.02, 0.35, math.cos(a) * 0.15, 0.02, math.sin(a) * 0.15, P_["siyah"], rot=(0, a, 0))
    kutu(0.5, 0.35, 0.02, 0, 1.2, 0.03, P_["siyah"], rot=(math.radians(-20), 0, 0))
    kutu(0.42, 0.3, 0.005, 0, 1.21, 0.05, P_["beyaz"], rot=(math.radians(-20), 0, 0))
    # trompet (sehpanın önündeki tabureye yaslı)
    kutu(0.32, 0.45, 0.32, 0, 0.225, 0.45, P_["haki"])
    silindir(0.012, 0.42, 0, 0.52, 0.45, P_["pirinc"], eksen="x")
    silindir(0.06, 0.12, 0.25, 0.52, 0.45, P_["pirinc"], eksen="x", r2=0.012)
    silindir(0.012, 0.3, -0.05, 0.58, 0.45, P_["pirinc"], eksen="x")
    for k in range(3):
        silindir(0.008, 0.07, -0.08 + k * 0.035, 0.6, 0.45, P_["pirinc"])
    bitir("trompet_sehpa")

# ---------------------------------------------------------------- nöbet kulübesi (ön +z, kapı boşluklu)
def nobet_kulubesi():
    w, d, h = 1.6, 1.6, 2.5
    kutu(w + 0.1, 0.12, d + 0.1, 0, 0.06, 0, P_["beton"])
    kutu(w, h, 0.06, 0, h / 2 + 0.12, -d / 2, P_["haki"])
    for sx in (-1, 1):
        kutu(0.06, 1.0, d, sx * w / 2, 0.62, 0, P_["haki"])
        kutu(0.06, h - 2.0, d, sx * w / 2, 2.12 + (h - 2.0) / 2 - 0.12, 0, P_["haki"])
        kutu(0.02, 0.95, d - 0.2, sx * w / 2, 1.6, 0, P_["cam"])
        for z in (-d / 2, d / 2):
            kutu(0.08, h, 0.08, sx * w / 2, h / 2 + 0.12, z, P_["haki"])
    # ön: pencere + kapı boşluğu
    kutu(0.55, 1.0, 0.06, -0.5, 0.62, d / 2, P_["haki"])
    kutu(0.55, 0.95, 0.02, -0.5, 1.6, d / 2, P_["cam"])
    kutu(w, h - 2.1, 0.06, 0, 2.1 + (h - 2.1) / 2 + 0.12, d / 2, P_["haki"])
    # çatı + kırmızı beyaz şerit
    kutu(w + 0.5, 0.12, d + 0.5, 0, h + 0.2, 0, P_["haki"])
    for k in range(8):
        kutu((w + 0.5) / 8, 0.18, 0.02, -(w + 0.5) / 2 + (k + 0.5) * (w + 0.5) / 8, h + 0.05, d / 2 + 0.25, P_["kirmizi"] if k % 2 == 0 else P_["beyaz"])
    kutu(0.5, 0.05, 0.35, 0.3, 1.05, -0.55, P_["ahsap"])
    kutu(0.35, 0.45, 0.35, 0.3, 0.35, -0.3, P_["ahsap"])
    bitir("nobet_kulubesi")

# ---------------------------------------------------------------- telli çit (4 m, yerel x -2..2) ve sürgülü kapı (6 m)
def tel_panel(x0, x1, y0, y1, z=0.0):
    # tel örgü: UV'li tek yüzey (Godot'ta 'tel' malzemesi alfa dokuyla örülür)
    me = bpy.data.meshes.new("tel")
    v = [(x0, -z, y0), (x1, -z, y0), (x1, -z, y1), (x0, -z, y1)]
    me.from_pydata(v, [], [(0, 1, 2, 3)])
    me.update()
    uv = me.uv_layers.new()
    for li, lp in enumerate(me.loops):
        co = v[lp.vertex_index]
        uv.data[li].uv = (co[0] - x0, co[2] - y0)
    o = bpy.data.objects.new("tel", me)
    bpy.context.collection.objects.link(o)
    o.data.materials.append(P_["tel"])
    PARCALAR.append(o)

def tel_cit():
    silindir(0.04, 3.0, -2.0, 1.5, 0, P_["galvaniz"], seg=10)
    kutu(0.2, 0.25, 0.2, -2.0, 0.0, 0, P_["beton"])
    silindir(0.025, 4.0, 0, 2.45, 0, P_["galvaniz"], eksen="x", seg=8)
    silindir(0.018, 4.0, 0, 0.12, 0, P_["galvaniz"], eksen="x", seg=6)
    tel_panel(-2.0, 2.0, 0.08, 2.45)
    # Y kol ve dikenli tel
    o = kutu(0.03, 0.55, 0.03, -2.0, 2.7, -0.12, P_["galvaniz"], rot=(math.radians(-30), 0, 0))
    o = kutu(0.03, 0.55, 0.03, -2.0, 2.7, 0.12, P_["galvaniz"], rot=(math.radians(30), 0, 0))
    for k, (yy, zz) in enumerate([(2.62, -0.1), (2.82, -0.22), (2.62, 0.1), (2.82, 0.22)]):
        silindir(0.008, 4.0, 0, yy, zz, P_["celik"], eksen="x", seg=5)
        for j in range(16):
            kutu(0.01, 0.08, 0.08, -1.9 + j * 0.25, yy, zz, P_["celik"], rot=(math.radians(45), 0, 0))
    bitir("tel_cit")

def tel_kapi():
    L = 6.0
    for x in (-L / 2 + 0.05, L / 2 - 0.05, 0.0):
        silindir(0.035, 2.45, x, 1.33, 0, P_["galvaniz"], seg=10)
    for y in (0.12, 1.3, 2.55):
        silindir(0.035, L, 0, y, 0, P_["galvaniz"], eksen="x", seg=10)
    tel_panel(-L / 2 + 0.05, L / 2 - 0.05, 0.12, 2.55)
    for x in (-L / 2 + 0.5, L / 2 - 0.5):
        silindir(0.08, 0.06, x, 0.08, 0, P_["lastik"], eksen="x")
    kutu(0.9, 0.5, 0.03, 0, 1.75, -0.04, P_["kirmizi"])
    kutu(0.8, 0.12, 0.035, 0, 1.75, -0.045, P_["beyaz"])
    bitir("tel_kapi")

def kur():
    global P_
    temizle()
    MATS.clear()
    P_ = P()
    bina()
    for f in (tuvalet_kabin, pisuvar, paspas_kova, bando_davul, bando_trampet, trompet_sehpa, nobet_kulubesi, tel_cit, tel_kapi):
        f()
    return sorted(os.listdir(OUT))
