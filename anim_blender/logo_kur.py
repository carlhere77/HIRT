# HIRT fragman — B2/B3 3D logo animasyonu (Blender 4.x, Eevee)
# Yeni bir sahne oluşturur; oyun dosyalarına ve mevcut sahnelere dokunmaz.
# Çıktı: <KOK>/HIRT_Fragman/blender/logo_<mod>/####.png  +  logo.blend
# Değişkenler (exec öncesi g sözlüğünde verilebilir):
#   LOGO_MOD = "yatay" | "dikey"   LOGO_ONIZLEME = True (960x540, 16 örnek) | False (son render)
#   LOGO_RENDER = True ise kareleri render eder
import bpy, math, os

MOD = globals().get("LOGO_MOD", "yatay")
ONIZ = globals().get("LOGO_ONIZLEME", True)
RENDER = globals().get("LOGO_RENDER", True)
KOK = globals().get("LOGO_KOK", os.path.expanduser("~/OneDrive/Desktop/HIRT-v0.24.3-Yeni"))
OUT = os.path.join(KOK, "HIRT_Fragman", "blender", f"logo_{MOD}")
os.makedirs(OUT, exist_ok=True)
FPS, SURE = 30, 5.0
NF = int(FPS * SURE)

# --- temiz, ayrı sahne
sc = bpy.data.scenes.get("HIRT_LOGO")
if sc:
    for o in list(sc.objects):
        bpy.data.objects.remove(o, do_unlink=True)
else:
    sc = bpy.data.scenes.new("HIRT_LOGO")
bpy.context.window.scene = sc
sc.frame_start, sc.frame_end = 1, NF
sc.render.fps = FPS
col = sc.collection

def link(o):
    col.objects.link(o); return o

# --- malzemeler
def mat(name, base, metal, rough, emit=None, es=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = (*base, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = es
    return m

CELIK = mat("HIRT_celik", (0.42, 0.43, 0.46), 0.9, 0.3)
ALTIN = mat("HIRT_altin", (0.95, 0.66, 0.28), 1.0, 0.18)
ZEMIN = mat("HIRT_zemin", (0.004, 0.004, 0.005), 0.0, 0.14)
ZEMIN.node_tree.nodes.get("Principled BSDF").inputs["Specular IOR Level"].default_value = 0.3

# --- font: Windows kalın fontları, yoksa Blender varsayılanı
font = None
for f in ["C:/Windows/Fonts/ariblk.ttf", "C:/Windows/Fonts/impact.ttf", "C:/Windows/Fonts/arialbd.ttf"]:
    if os.path.exists(f):
        font = bpy.data.fonts.load(f, check_existing=True); break

# --- harfler (her biri ayrı nesne: tek tek belirsin)
harfler = []
x = 0.0
for i, c in enumerate("HIRT"):
    cu = bpy.data.curves.new(f"HIRT_{c}{i}", "FONT")
    cu.body = c
    if font: cu.font = font
    cu.extrude = 0.16
    cu.bevel_depth = 0.045
    cu.bevel_resolution = 3
    cu.align_x = "LEFT"
    o = link(bpy.data.objects.new(f"HIRT_harf_{i}", cu))
    o.rotation_euler = (math.radians(90), 0, 0)
    o.data.materials.append(CELIK)
    o.data.materials.append(ALTIN)
    harfler.append(o)

# mesh'e çevir: ön/arka yüz çelik, kenar (bevel+extrude) altın
bpy.context.view_layer.update()
for o in harfler:
    bpy.context.view_layer.objects.active = o
    for s in sc.objects: s.select_set(False)
    o.select_set(True)
    bpy.ops.object.convert(target="MESH")
    me = o.data
    for p in me.polygons:
        p.material_index = 0 if abs(p.normal.z) > 0.97 else 1   # yerel z = harf yüzü
        p.use_smooth = True

# yan yana diz, ortala
genis = []
for o in harfler:
    bb = [v.co.x for v in o.data.vertices]
    genis.append((min(bb), max(bb)))
aralik = 0.10
toplam = sum(b - a for a, b in genis) + aralik * (len(harfler) - 1)
x = -toplam / 2
for o, (a, b) in zip(harfler, genis):
    o.location = (x - a, 0, 0.0)
    x += (b - a) + aralik
    if o.name.endswith('_2'): x -= 0.07   # R-T optik aralık

def _fcurves(o):
    a = o.animation_data.action
    if hasattr(a, "fcurves"):
        return list(a.fcurves)
    out = []
    for L in a.layers:          # Blender 4.4+/5.x katmanlı eylemler
        for s in L.strips:
            cb = s.channelbag(o.animation_data.action_slot)
            if cb: out += list(cb.fcurves)
    return out

# --- harf harf belirme: aşağıdan yükselip yerine oturma + ölçek
for i, o in enumerate(harfler):
    f0 = 8 + i * 9
    hedef = o.location.copy()
    o.location = (hedef.x, hedef.y + 0.6, hedef.z - 0.9)
    o.scale = (0.001, 0.001, 0.001)
    o.keyframe_insert("location", frame=f0); o.keyframe_insert("scale", frame=f0)
    o.location = hedef; o.scale = (1, 1, 1)
    o.keyframe_insert("location", frame=f0 + 16); o.keyframe_insert("scale", frame=f0 + 16)
    for fc in _fcurves(o):
        for k in fc.keyframe_points:
            k.interpolation = "BACK"; k.easing = "EASE_OUT"

# --- ıslak sokak zemini
bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, -0.02))
zem = bpy.context.active_object
if zem.name not in col.objects: link(zem)
zem.data.materials.append(ZEMIN)

# --- ışıklar: arkadan sıcak kenar ışığı + tek bir soldan sağa ışık süpürmesi
def isik(ad, tip, loc, enerji, renk, boyut=1.0):
    l = bpy.data.lights.new(ad, tip); l.energy = enerji; l.color = renk
    if tip == "AREA": l.size = boyut
    o = link(bpy.data.objects.new(ad, l)); o.location = loc; return o

kenar = isik("HIRT_kenar", "AREA", (0, 1.2, 3.2), 260, (1.0, 0.62, 0.30), 1.6)
kenar.rotation_euler = (math.radians(-12), 0, 0)
anahtar = isik("HIRT_anahtar", "SPOT", (0, -4.0, 2.6), 520, (0.9, 0.95, 1.0))
anahtar.data.spot_size = math.radians(30); anahtar.data.spot_blend = 0.5
anahtar.rotation_euler = (math.radians(62), 0, 0)
ust = isik("HIRT_ust", "AREA", (0, -1.5 if MOD == "yatay" else -7.0, 4.0), 120 if MOD == "yatay" else 35, (1.0, 0.95, 0.9), 5)
dolgu = isik("HIRT_dolgu", "AREA", (0, -6, 1.5), 25, (0.55, 0.65, 1.0), 8)
dolgu.rotation_euler = (math.radians(80), 0, 0)
supur = isik("HIRT_supurme", "SPOT", (-6, -3.5, 1.4), 1400, (1.0, 0.92, 0.80))
supur.data.spot_size = math.radians(18); supur.data.spot_blend = 0.6
hedef = link(bpy.data.objects.new("HIRT_hedef", None)); hedef.location = (0, 0, 0.35)
tr = supur.constraints.new("TRACK_TO"); tr.target = hedef
for f, xx in [(50, -6), (120, 6)]:
    supur.location.x = xx; supur.keyframe_insert("location", index=0, frame=f)

# --- toz / sis: hacim küpü
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0.5, 1.5))
sis = bpy.context.active_object; sis.scale = (14, 10, 3.2)
vm = bpy.data.materials.new("HIRT_sis"); vm.use_nodes = True
nt = vm.node_tree; nt.nodes.remove(nt.nodes["Principled BSDF"])
vol = nt.nodes.new("ShaderNodeVolumePrincipled"); vol.inputs["Density"].default_value = 0.010 if MOD == "yatay" else 0.0
nt.links.new(vol.outputs[0], nt.nodes["Material Output"].inputs["Volume"])
sis.data.materials.append(vm)

# --- kamera: yavaş itiş, f/2 alan derinliği
cd = bpy.data.cameras.new("HIRT_kam")
kam = link(bpy.data.objects.new("HIRT_kam", cd))
sc.camera = kam
cd.lens = 50 if MOD == "yatay" else 24
cd.dof.use_dof = True; cd.dof.focus_object = hedef; cd.dof.aperture_fstop = 2.0
kam.rotation_euler = (math.radians(86), 0, 0)
uz = 7.0 if MOD == "yatay" else 5.0
for f, y in [(1, -uz), (NF, -uz * 0.86)]:
    kam.location = (0, y, 0.55); kam.keyframe_insert("location", frame=f)

# --- dünya ve render
w = bpy.data.worlds.get("HIRT_dunya") or bpy.data.worlds.new("HIRT_dunya")
sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.004, 0.004, 0.006, 1)
r = sc.render
try:
    r.engine = "BLENDER_EEVEE_NEXT"
except Exception:
    r.engine = "BLENDER_EEVEE"
ee = sc.eevee
for a, v in [("use_raytracing", True), ("taa_render_samples", 16 if ONIZ else 64),
             ("use_shadows", True), ("use_volumetric_shadows", True), ("volumetric_tile_size", "4")]:
    try: setattr(ee, a, v)
    except Exception: pass
try:
    r.motion_blur_shutter = 0.5; r.use_motion_blur = True
except Exception: pass
sc.view_settings.view_transform = "AgX"
try: sc.view_settings.look = "AgX - Medium High Contrast"
except Exception: pass
if MOD == "yatay":
    r.resolution_x, r.resolution_y = (960, 540) if ONIZ else (3840, 2160)
else:
    r.resolution_x, r.resolution_y = (540, 960) if ONIZ else (1080, 1920)
r.resolution_percentage = 100
r.image_settings.file_format = "PNG"
r.filepath = OUT + "/"

bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "logo.blend"), copy=True)
if RENDER:
    bpy.ops.render.render(animation=True, scene=sc.name)
print("LOGO_TAMAM", OUT, r.resolution_x, r.resolution_y)
