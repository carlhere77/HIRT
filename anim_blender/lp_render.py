# HIRT LUNAPARK — 11) PROFESYONEL TANITIM RENDERLARI (Cycles)
# Oyun içi modellerden AYRI bir render sahnesi kurar (BLENDER/RENDER_SCENES/lunapark_render.blend):
#   GLB'ler oyundaki konumlarına yerleştirilir (park merkezi (890, −412) kökene alınır), ahşap güverte + pastel yollar,
#   okyanus yüzeyi, Nishita gökyüzü (gündüz / gün batımı) ya da gece dünyası, gece ampul ışıkları.
#   9 kamera: havadan genel, sinematik geniş, giriş kapısı, dönme dolap yakın, atlıkarınca yakın, deniz manzarası,
#   gün batımı, gece genel, gece dolap. Ayarlar: Cycles, GPU varsa GPU, 256 örnek, denoise, 3840×2160, AgX Medium High Contrast.
# Çalıştırma: Blender arka planda:  blender -b -P lp_render.py -- [kamera adları virgüllü] [örnek]
import bpy, math, os, sys
from mathutils import Vector, Euler

KOK = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "HIRT_LUNAPARK")
MOD = os.path.join(KOK, "GODOT", "MODELS")
OUTR = os.path.join(KOK, "RENDERS")
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
SECIM = argv[0].split(",") if argv and argv[0] else []
SAMPLES = int(argv[1]) if len(argv) > 1 else 256
RES = (int(argv[2]), int(argv[3])) if len(argv) > 3 else (3840, 2160)
C0 = (890.0, -412.0)
Y = 0.12

def G(x, y, z):   # Godot dünya → Blender (park merkezli)
    return Vector((x - C0[0], -(z - C0[1]), y))

RIDES = [("ferris_wheel", (890.0, -455.0), 0.0), ("carousel", (848.0, -384.0), math.pi), ("bumper_pavilion", (838.0, -428.0), 0.0),
         ("swing_ride", (845.0, -458.0), 0.0), ("pirate_ship", (936.0, -382.0), math.pi), ("mini_coaster", (944.0, -436.0), 0.0),
         ("gate", (890.0, -356.5), 0.0),
         ("pamuk_seker", (879.0, -368.0), math.pi / 2), ("dondurma", (879.5, -380.0), math.pi / 2), ("misir_arabasi", (880.5, -391.0), math.pi / 2),
         ("oyuncakci", (902.5, -368.0), -math.pi / 2), ("hediyelik", (902.5, -380.0), -math.pi / 2), ("foto_alani", (899.0, -391.5), -math.pi / 2),
         ("oyun_balon", (912.0, -391.0), math.pi), ("oyun_halka", (918.5, -391.0), math.pi), ("oyun_ordek", (951.0, -391.0), math.pi),
         ("kafe", (814.0, -392.0), -math.pi / 2), ("cesme", (890.0, -400.0), 0.0)]
DECO = []
for bx in [808, 818, 828, 862, 872, 908, 918, 958, 968]:
    DECO.append(("bank", (bx, -469.6), math.pi))
for lz in [-364, -378, -392, -410, -424, -436]:
    for lx in [884.6, 895.4]:
        DECO.append(("lamba", (lx, lz), 0.0))
for lx in [812, 826, 840, 856, 870, 910, 924, 938, 952, 966]:
    DECO.append(("lamba", (lx, -395.4), 0.0)); DECO.append(("lamba", (lx, -404.6), 0.0))
for lx in [814, 838, 864, 916, 942, 966]:
    DECO.append(("lamba", (lx, -466.0), 0.0))
for i, pp in enumerate([(876, -359), (904, -359), (804, -356), (976, -356), (804, -467), (976, -467), (852, -466), (928, -466),
                        (872, -440), (908, -440), (806, -430), (974, -405)]):
    DECO.append(("palmiye", pp, i * 1.3))
for sp in [(881, -361), (899, -361), (884, -406), (896, -406), (884, -394), (896, -394), (860, -397), (920, -397)]:
    DECO.append(("saksi", sp, 0.0))
for bp in [(886, -362), (894, -362), (896.5, -389), (858, -376)]:
    DECO.append(("balon_demeti", bp, 0.0))
CAR_POS = [(830, -432, 0.7), (839, -424, 2.6), (847, -431, 4.0), (832, -422, 5.2)]

# ------------------------------------------------------------------ sahne
sc = bpy.context.scene            # arka plan Blender'ın boş dosyasındaki sahne
sc.name = "LP_Render"
for o in list(sc.objects):
    bpy.data.objects.remove(o, do_unlink=True)

def imp(name, pos, yaw, y=Y):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MOD, name + ".glb"))
    new = [o for o in bpy.data.objects if o not in before]
    roots = [o for o in new if o.parent is None]
    for r in roots:
        r.location = G(pos[0], y, pos[1])
        r.rotation_mode = 'XYZ'
        r.rotation_euler[2] = yaw
    return new

for n, p, yaw in RIDES:
    imp(n, p, yaw)
for n, p, yaw in DECO:
    imp(n, p, yaw)
for (x, z, yaw) in CAR_POS:
    imp("bumper_car", (x, z), yaw, Y + 0.295)

# animasyonlu parçaları hoş bir pozda dondur (kare 300)
sc.frame_set(300)

# ------------------------------------------------------------------ malzemeler: güverte, yollar, deniz
def mat_wood():
    m = bpy.data.materials.new("R_tahta"); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ"); nt.links.new(tc.outputs["Object"], sep.inputs[0])
    # tahta şeritleri: x boyunca 0.2 m (nesne ölçeği 180 m → 900 şerit)
    mul = nt.nodes.new("ShaderNodeMath"); mul.operation = 'MULTIPLY'; mul.inputs[1].default_value = 900.0
    nt.links.new(sep.outputs["X"], mul.inputs[0])
    fr = nt.nodes.new("ShaderNodeMath"); fr.operation = 'FRACT'; nt.links.new(mul.outputs[0], fr.inputs[0])
    gap = nt.nodes.new("ShaderNodeMath"); gap.operation = 'GREATER_THAN'; gap.inputs[1].default_value = 0.06
    nt.links.new(fr.outputs[0], gap.inputs[0])
    flo = nt.nodes.new("ShaderNodeMath"); flo.operation = 'FLOOR'; nt.links.new(mul.outputs[0], flo.inputs[0])
    wn = nt.nodes.new("ShaderNodeTexWhiteNoise"); wn.noise_dimensions = '1D'; nt.links.new(flo.outputs[0], wn.inputs["W"])
    nz = nt.nodes.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 60.0; nz.inputs["Detail"].default_value = 6.0
    nt.links.new(tc.outputs["Object"], nz.inputs["Vector"])
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (0.32, 0.2, 0.11, 1); ramp.color_ramp.elements[1].color = (0.58, 0.4, 0.24, 1)
    mixv = nt.nodes.new("ShaderNodeMath"); mixv.operation = 'MULTIPLY_ADD'; mixv.inputs[1].default_value = 0.5
    nt.links.new(wn.outputs["Value"], mixv.inputs[0]); nt.links.new(nz.outputs["Fac"], mixv.inputs[2])
    nt.links.new(mixv.outputs[0], ramp.inputs["Fac"])
    dark = nt.nodes.new("ShaderNodeMix"); dark.data_type = 'RGBA'
    dark.inputs[6].default_value = (0.05, 0.035, 0.02, 1)
    nt.links.new(gap.outputs[0], dark.inputs["Factor"]); nt.links.new(ramp.outputs["Color"], dark.inputs[7])
    nt.links.new(dark.outputs[2], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.6
    bump = nt.nodes.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.4
    nt.links.new(gap.outputs[0], bump.inputs["Height"]); nt.links.new(bump.outputs["Normal"], b.inputs["Normal"])
    return m

def mat_col(name, col, rough=0.6):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = rough
    return m

def plane(name, cx, cz, w, d, y, mat):
    bpy.ops.mesh.primitive_plane_add(size=1, location=G(cx, y, cz))
    o = bpy.context.active_object; o.name = name; o.scale = (w, d, 1)
    o.data.materials.append(mat)
    return o

def box(name, cx, cy, cz, w, h, d, mat):
    bpy.ops.mesh.primitive_cube_add(size=1, location=G(cx, cy, cz))
    o = bpy.context.active_object; o.name = name; o.scale = (w, d, h)
    o.data.materials.append(mat)
    return o

deck = box("Guverte", 890, Y - 0.2, -412, 180, 0.4, 120, mat_wood())
karo = mat_col("R_karo", (0.95, 0.82, 0.8), 0.7)
for (cx, cz, w, d) in [(890, -398, 10, 92), (890, -400, 160, 8), (890, -360, 40, 14), (890, -440, 48, 10), (890, -468, 160, 5), (861, -423, 5, 46)]:
    plane("Yol", cx, cz, w, d, Y + 0.012, karo)
bpy.ops.mesh.primitive_cylinder_add(radius=9, depth=0.03, location=G(890, Y + 0.015, -400)); bpy.context.active_object.data.materials.append(karo)
# korkuluklar (beyaz) — basit kutular
beyaz = mat_col("R_beyaz", (0.95, 0.95, 0.93), 0.45)
for (cx, cz, w, d) in [(800.3, -412, 0.09, 120), (979.7, -412, 0.09, 120), (890, -471.7, 180, 0.09)]:
    box("Korkuluk", cx, Y + 1.05, cz, w, 0.07, d, beyaz)
# rıhtım + Sahilkent kıyı şeridi (kuzeyde kara)
beton = mat_col("R_beton", (0.7, 0.69, 0.66), 0.9)
box("Rihtim", 890, -0.2, -330, 700, 0.6, 44, beton)
cimen = mat_col("R_cimen", (0.25, 0.45, 0.2), 0.9)
box("Kara", 890, -0.25, -200, 900, 0.5, 220, cimen)
# basit Sahilkent evleri (arka plan siluet)
import random
random.seed(5)
evc = [mat_col("R_ev%d" % i, c, 0.7) for i, c in enumerate([(0.95, 0.85, 0.75), (0.75, 0.85, 0.95), (0.95, 0.75, 0.8), (0.85, 0.95, 0.8)])]
for i in range(70):
    x = 600 + random.random() * 580; z = -330 + random.random() * 230
    if abs(x - 890) < 9:
        continue
    h = random.choice([6, 9, 12])
    box("Ev", x, h / 2, z, random.uniform(7, 11), h, random.uniform(7, 11), random.choice(evc))
# deniz: geniş düzlem + okyanus değiştirici
bpy.ops.mesh.primitive_plane_add(size=1, location=G(890, -0.9, -700))
sea = bpy.context.active_object; sea.name = "Deniz"; sea.scale = (3000, 1000, 1)
wm = bpy.data.materials.new("R_deniz"); wm.use_nodes = True
wb = wm.node_tree.nodes["Principled BSDF"]
wnt = wm.node_tree
wtc = wnt.nodes.new("ShaderNodeTexCoord")
wn1 = wnt.nodes.new("ShaderNodeTexNoise"); wn1.inputs["Scale"].default_value = 0.08; wn1.inputs["Detail"].default_value = 10.0
wn2 = wnt.nodes.new("ShaderNodeTexWave"); wn2.inputs["Scale"].default_value = 0.02; wn2.inputs["Distortion"].default_value = 6.0
wnt.links.new(wtc.outputs["Object"], wn1.inputs["Vector"]); wnt.links.new(wtc.outputs["Object"], wn2.inputs["Vector"])
wad = wnt.nodes.new("ShaderNodeMath"); wad.operation = 'ADD'
wnt.links.new(wn1.outputs["Fac"], wad.inputs[0]); wnt.links.new(wn2.outputs["Fac"], wad.inputs[1])
wbu = wnt.nodes.new("ShaderNodeBump"); wbu.inputs["Strength"].default_value = 0.18
wnt.links.new(wad.outputs[0], wbu.inputs["Height"]); wnt.links.new(wbu.outputs["Normal"], wb.inputs["Normal"])
wb.inputs["Base Color"].default_value = (0.02, 0.18, 0.26, 1); wb.inputs["Roughness"].default_value = 0.06
wb.inputs["Transmission Weight"].default_value = 0.4; wb.inputs["IOR"].default_value = 1.33
sea.data.materials.append(wm)

# ------------------------------------------------------------------ ampuller: emisyon gücü (gece kipinde artar)
def led_guc(g):
    for m in bpy.data.materials:
        if m.name.startswith("lp_led") or m.name.startswith("lp_neon"):
            b = m.node_tree.nodes.get("Principled BSDF")
            if b:
                b.inputs["Emission Strength"].default_value = g

# ------------------------------------------------------------------ dünya / ışık kurulumları
def dunya(kip):
    w = bpy.data.worlds.get("R_dunya") or bpy.data.worlds.new("R_dunya")
    sc.world = w; w.use_nodes = True
    nt = w.node_tree; nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputWorld"); bg = nt.nodes.new("ShaderNodeBackground")
    nt.links.new(bg.outputs[0], out.inputs[0])
    for o in [o for o in sc.objects if o.name.startswith("R_isik")]:
        bpy.data.objects.remove(o, do_unlink=True)
    if kip == "gece":
        bg.inputs["Color"].default_value = (0.008, 0.012, 0.03, 1); bg.inputs["Strength"].default_value = 0.6
        led_guc(30.0)
        # lamba başlarına nokta ışıklar
        for n, p, yaw in DECO:
            if n == "lamba":
                ld = bpy.data.lights.new("R_isik", 'POINT'); ld.energy = 60; ld.color = (1.0, 0.82, 0.6); ld.shadow_soft_size = 0.3
                lo = bpy.data.objects.new("R_isik", ld); sc.collection.objects.link(lo); lo.location = G(p[0], 4.0, p[1])
        for (x, y, z) in [(890, 10, -446), (848, 6, -384), (838, 5, -428), (845, 7, -458), (936, 6, -382), (930, 5, -430), (890, 7, -360)]:
            ld = bpy.data.lights.new("R_isik", 'POINT'); ld.energy = 900; ld.color = (1.0, 0.7, 0.85); ld.shadow_soft_size = 2.0
            lo = bpy.data.objects.new("R_isik", ld); sc.collection.objects.link(lo); lo.location = G(x, y, z)
        ld = bpy.data.lights.new("R_isik", 'SUN'); ld.energy = 0.05; ld.color = (0.6, 0.7, 1.0)
        lo = bpy.data.objects.new("R_isik", ld); sc.collection.objects.link(lo); lo.rotation_euler = (math.radians(30), 0, math.radians(200))
        return
    sky = nt.nodes.new("ShaderNodeTexSky")
    try:
        sky.sky_type = 'NISHITA'
    except Exception:
        pass
    elev = 42 if kip == "gunduz" else 4
    try:
        sky.sun_elevation = math.radians(elev); sky.sun_rotation = math.radians(200 if kip == "gunduz" else 250)
        sky.air_density = 1.0; sky.dust_density = 1.0 if kip == "gunduz" else 3.0
    except Exception:
        pass
    nt.links.new(sky.outputs[0], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = 0.16 if kip == "gunduz" else 0.3
    led_guc(1.5 if kip == "gunduz" else 6.0)
    ld = bpy.data.lights.new("R_isik", 'SUN'); ld.energy = 2.6 if kip == "gunduz" else 2.0
    ld.color = (1.0, 0.97, 0.92) if kip == "gunduz" else (1.0, 0.6, 0.38); ld.angle = math.radians(1.2)
    lo = bpy.data.objects.new("R_isik", ld); sc.collection.objects.link(lo)
    lo.rotation_euler = Euler((math.radians(90 - elev), 0, math.radians(200 if kip == "gunduz" else 250)))

# ------------------------------------------------------------------ kameralar (Godot dünya koordinatı)
KAM = {
    # ad: (konum, hedef, lens, kip, klasör, dof_mesafe)
    "01_havadan_genel": ((1000, 95, -300), (890, 0, -418), 30, "gunduz", "DAY", 0),
    "02_sinematik_genis": ((985, 22, -505), (880, 9, -400), 24, "gunduz", "DAY", 0),
    "03_giris_kapisi": ((893, 1.8, -334), (890, 7.5, -357), 28, "gunduz", "DAY", 0),
    "04_dolap_yakin": ((903, 3.5, -431), (890, 17, -455), 22, "gunduz", "DETAILS", 0),
    "05_atlikarinca_yakin": ((853, 2.2, -399.5), (848, 3.0, -384), 35, "gunduz", "DETAILS", 13.0),
    "06_deniz_manzarasi": ((960, 3.0, -500), (870, 12, -440), 35, "gunduz", "DAY", 0),
    "07_gun_batimi": ((780, 14, -500), (900, 12, -420), 28, "gunbatimi", "SUNSET", 0),
    "08_gece_genel": ((990, 45, -320), (890, 4, -425), 28, "gece", "NIGHT", 0),
    "09_gece_dolap": ((872, 2.0, -425), (890, 18, -455), 20, "gece", "NIGHT", 0),
    "10_gece_giris": ((890, 2.2, -332), (890, 7, -380), 26, "gece", "NIGHT", 0),
}

r = sc.render
r.engine = 'CYCLES'
cy = sc.cycles
try:
    prefs = bpy.context.preferences.addons["cycles"].preferences
    dev = None
    for t in ("OPTIX", "CUDA", "HIP", "ONEAPI", "METAL"):
        try:
            prefs.compute_device_type = t
            prefs.get_devices()
            if any(d.use is not None and d.type == t for d in prefs.devices):
                dev = t
                break
        except Exception:
            continue
    if dev:
        for d in prefs.devices:
            d.use = True
        cy.device = 'GPU'
    else:
        cy.device = 'CPU'
except Exception:
    cy.device = 'CPU'
cy.samples = SAMPLES
cy.use_denoising = True
try:
    cy.denoiser = 'OPENIMAGEDENOISE'
except Exception:
    pass
cy.use_adaptive_sampling = True
cy.adaptive_threshold = 0.02
cy.time_limit = float(argv[4]) if len(argv) > 4 else 600.0   # görüntü başına üst süre (sn); 256 örnek üst sınır
r.resolution_x, r.resolution_y = RES
r.resolution_percentage = 100
sc.view_settings.view_transform = 'AgX'
sc.view_settings.exposure = -0.6
try:
    sc.view_settings.look = 'AgX - Medium High Contrast'
except Exception:
    pass
r.image_settings.file_format = 'PNG'
r.use_motion_blur = False

os.makedirs(os.path.join(KOK, "BLENDER", "RENDER_SCENES"), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(KOK, "BLENDER", "RENDER_SCENES", "lunapark_render.blend"), copy=True)

log = open(os.path.join(OUTR, "render_log.txt"), "a", encoding="utf-8")
log.write("cihaz=%s ornek=%d cozunurluk=%s\n" % (cy.device, SAMPLES, RES)); log.flush()
import time
for ad, (pos, hed, lens, kip, kls, dof) in KAM.items():
    if SECIM and ad not in SECIM:
        continue
    t0 = time.time()
    dunya(kip)
    cd = bpy.data.cameras.new(ad); cd.lens = lens
    if dof:
        cd.dof.use_dof = True; cd.dof.focus_distance = dof; cd.dof.aperture_fstop = 2.8
    co = bpy.data.objects.new(ad, cd); sc.collection.objects.link(co)
    co.location = G(*pos)
    co.rotation_euler = (G(*hed) - G(*pos)).to_track_quat('-Z', 'Y').to_euler()
    sc.camera = co
    r.filepath = os.path.join(OUTR, kls, "HIRT_Lunapark_%s.png" % ad)
    bpy.ops.render.render(write_still=True)
    log.write("%s %.1f sn\n" % (ad, time.time() - t0)); log.flush()
log.write("BITTI\n"); log.close()
