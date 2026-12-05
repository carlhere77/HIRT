# HIRT v0.89.0 — DELİLER HASTANESİ'NİN 5 HAMAMBÖCEĞİ HASTASI + SAHİL YOLU FENER KAPISI (Blender 5.x)
# Dik duran, iki arka bacağı üstünde yürüyen çizgi film hamamböceği: parlak kahverengi kitin gövde (halkalı karın,
# kanat örtüleri, kalkan), iri gözler, uzun antenler. Parçalar ayrı ayrı dışa aktarılır, köken = eklem noktası,
# Godot'ta yürüme / kol çırpma / anten oynatma prosedürel yapılır.
#   bocek_govde (karın + göğüs + baş + gözler)  köken: yerde, ayakların arası; ön = +z
#   bocek_bacak (arka bacak)   köken: kalça, aşağı (−y) uzanır, boy 0.56
#   bocek_kol   (orta/ön bacak = kol) köken: omuz, aşağı uzanır, boy 0.44
#   bocek_anten               köken: anten dibi, yukarı-ileri kıvrılır
#   onluk_0..3 (hasta önlüğü, arkası açık), deli_gomlegi, sargi, takke, papyon, mendil, folyo
#   fener_kapi (iki deniz feneri + dalga kemer + çapa), palmiye, cicek_saksi
import os, math, random, json
SRC = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "v086_kur.py")
_code = open(SRC, encoding="utf-8").read()
_code = _code[:_code.index("for fn in (bere, sakal")]
exec(compile(_code, SRC, "exec"), globals())

OUT = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "bocek")
os.makedirs(OUT, exist_ok=True)

_lathe_orig = lathe
def lathe(coll, mat, prof, seg=32, ripple=None, sx=1.0, sz=1.0, c=(0, 0, 0)):
    o = _lathe_orig(coll, mat, prof, seg, ripple, sx, sz, c)
    me = o.data
    s = 0.0
    for p in me.polygons:
        n = p.normal; ce = p.center
        s += n.x * (ce.x - c[0]) + n.y * (ce.y + c[2])   # Blender: y = −z(Godot)
    if s < 0:
        for p in me.polygons:
            p.flip()
    return o

def open_shell(coll, mat, prof, th0, th1, seg=24, sz=1.0, c=(0, 0, 0)):
    """açık (arkası boş) kabuk: prof [(r, y)], açı th0..th1 (θ: +x'ten, +z yönüne doğru)"""
    vs = []
    for (r, y) in prof:
        for k in range(seg + 1):
            th = th0 + (th1 - th0) * k / seg
            vs.append(G(c[0] + math.cos(th) * r, c[1] + y, c[2] + math.sin(th) * r * sz))
    faces = []
    n = seg + 1
    for i in range(len(prof) - 1):
        for k in range(seg):
            a = i * n + k
            faces.append((a, a + 1, a + 1 + n, a + n))
    o = _obj(coll, vs, faces, mat)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

# ----------------------------------------------------------------- malzemeler
KITIN = M("bocek_kitin", (0.16, 0.055, 0.015), 0.22)
KITIN_A = M("bocek_kitin_acik", (0.42, 0.18, 0.05), 0.3)
KANAT = M("bocek_kanat", (0.24, 0.09, 0.025), 0.15)
KARIN = M("bocek_karin", (0.33, 0.14, 0.04), 0.35)
GOZ_B = M("bocek_goz_beyaz", (0.92, 0.92, 0.88), 0.2)
GOZ_P = M("bocek_goz_bebek", (0.01, 0.01, 0.01), 0.1)
PARLA = M("bocek_parlama", (1, 1, 1), 0.1, 0, 0.6)
AGIZ = M("bocek_agiz", (0.12, 0.02, 0.02), 0.6)
DIS = M("bocek_dis", (0.95, 0.92, 0.8), 0.3)

STATS = {}

def export_g(coll, name):
    export(coll, name) if False else None
    bpy.context.view_layer.update()
    for o in SC.objects:
        o.select_set(False)
    objs = list(coll.objects)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), use_selection=True, use_active_scene=True,
                              export_apply=True, export_format='GLB', export_yup=True)
    dg = bpy.context.evaluated_depsgraph_get(); tri = 0
    for o in objs:
        me = o.evaluated_get(dg).to_mesh(); tri += sum(len(p.vertices) - 2 for p in me.polygons); o.evaluated_get(dg).to_mesh_clear()
    STATS[name] = tri
    for o in objs:
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(coll)

# ----------------------------------------------------------------- gövde
HIP_Y = 0.56
def govde(c):
    # karın: halkalı, önden arkaya basık; 7 segment sırtı (ripple)
    prof = [(0.02, 0.42), (0.11, 0.46), (0.17, 0.52), (0.205, 0.6), (0.215, 0.68), (0.205, 0.76), (0.185, 0.84), (0.16, 0.9), (0.13, 0.95), (0.02, 0.98)]
    def rip(i, th):
        return 1.0 + (0.035 if i % 2 == 0 else -0.01)
    lathe(c, KARIN, prof, 28, rip, 1.0, 0.78)
    # karın ön yüzündeki segment çizgileri (açık kahve bantlar)
    for k, y in enumerate((0.5, 0.57, 0.64, 0.71, 0.78, 0.85)):
        r = 0.205 - abs(y - 0.68) * 0.25
        open_shell(c, KITIN_A, [(r + 0.006, y - 0.012), (r + 0.008, y + 0.012)], math.pi * 0.5 - 1.0, math.pi * 0.5 + 1.0, 14, 0.8)
    # kanat örtüleri (sırtta, iki yaprak) — hafif aralık, parlak
    for s in (-1, 1):
        blob(c, KANAT, (s * 0.075, 0.72, -0.135), (0.105, 0.31, 0.05), (0.08, 0, s * 0.06), 2)
    # göğüs + kalkan (pronotum): başın üstünü örten geniş disk, açık kenar
    blob(c, KITIN, (0, 1.0, 0.0), (0.16, 0.08, 0.13), (0, 0, 0), 2)
    blob(c, KITIN_A, (0, 1.08, -0.02), (0.2, 0.035, 0.17), (0.35, 0, 0), 2)
    blob(c, KITIN, (0, 1.095, -0.025), (0.17, 0.03, 0.14), (0.35, 0, 0), 2)
    # baş
    blob(c, KITIN, (0, 1.17, 0.07), (0.13, 0.12, 0.115), (0, 0, 0), 2)
    # iri gözler (biraz şaşı: deli)
    for s, (dx, dy) in ((-1, (0.012, 0.0)), (1, (-0.006, 0.012))):
        ex, ey, ez = s * 0.062, 1.215, 0.155
        blob(c, GOZ_B, (ex, ey, ez), (0.058, 0.066, 0.045), (0, 0, 0), 2)
        blob(c, GOZ_P, (ex + dx, ey + dy, ez + 0.04), (0.024, 0.026, 0.012), (0, 0, 0), 2)
        blob(c, PARLA, (ex + dx + 0.01, ey + dy + 0.012, ez + 0.05), (0.007, 0.007, 0.004), (0, 0, 0), 1)
        # göz kapağı / kaş çıkıntısı
        blob(c, KITIN_A, (ex, ey + 0.06, ez - 0.005), (0.06, 0.016, 0.04), (0.2, 0, -s * 0.25), 1)
    # ağız: açık, sırıtan; iki ön diş + çeneler (mandibula)
    blob(c, AGIZ, (0, 1.105, 0.165), (0.05, 0.026, 0.02), (0.15, 0, 0), 2)
    for s in (-1, 1):
        box(c, DIS, (s * 0.013, 1.118, 0.178), (0.022, 0.026, 0.01), pitch=0.15)
        tube(c, KITIN_A, [(s * 0.06, 1.1, 0.14), (s * 0.068, 1.07, 0.17), (s * 0.04, 1.055, 0.19)], 0.011)
        # palpler (ağız uzantıları)
        tube(c, KITIN, [(s * 0.035, 1.08, 0.16), (s * 0.05, 1.02, 0.19), (s * 0.045, 0.98, 0.18)], 0.007)
    # omuz/kalça eklem topakları
    for s in (-1, 1):
        blob(c, KITIN, (s * 0.1, HIP_Y + 0.01, 0.0), (0.06, 0.055, 0.06), (0, 0, 0), 1)
        blob(c, KITIN, (s * 0.165, 0.97, 0.02), (0.045, 0.045, 0.045), (0, 0, 0), 1)
        blob(c, KITIN, (s * 0.145, 1.06, 0.07), (0.04, 0.04, 0.04), (0, 0, 0), 1)
    # kuyruk uçları (cerci)
    for s in (-1, 1):
        tube(c, KITIN_A, [(s * 0.04, 0.44, -0.06), (s * 0.07, 0.38, -0.14), (s * 0.08, 0.36, -0.2)], 0.012)

def _spines(c, a, b, n, side_dir, ln=0.035):
    for k in range(n):
        t = (k + 0.7) / (n + 0.4)
        p = [a[i] + (b[i] - a[i]) * t for i in range(3)]
        q = (p[0] + side_dir[0] * ln, p[1] + side_dir[1] * ln, p[2] + side_dir[2] * ln)
        tube(c, KITIN, [p, q], 0.0045)

def bacak(c):
    """arka bacak (sağ taraf; Godot'ta sol için x ölçeği −1). köken kalça."""
    hip = (0, 0, 0)
    knee = (0.035, -0.27, 0.03)
    ank = (0.03, -0.5, -0.03)
    foot = (0.03, -0.555, 0.06)
    tube(c, KITIN, [hip, (0.03, -0.12, 0.025), knee], 0.042)            # uyluk (kalın)
    blob(c, KITIN_A, knee, (0.036, 0.036, 0.036), (0, 0, 0), 1)
    tube(c, KITIN, [knee, (0.035, -0.39, 0.0), ank], 0.026)              # kaval (dikenli)
    _spines(c, knee, ank, 5, (0.7, 0.2, -0.6))
    _spines(c, knee, ank, 4, (-0.6, 0.2, -0.7))
    blob(c, KITIN_A, ank, (0.025, 0.022, 0.025), (0, 0, 0), 1)
    # ayak: 3 parmaklı tarsus pedi
    for dx in (-0.025, 0.0, 0.025):
        tube(c, KITIN, [ank, (0.03 + dx * 0.6, -0.54, 0.03), (0.03 + dx, -0.553, 0.085)], 0.012)
    blob(c, KITIN_A, (0.03, -0.548, 0.035), (0.04, 0.012, 0.05), (0, 0, 0), 1)

def kol(c):
    """orta/ön bacak = kol (sağ). köken omuz; dirsek öne kırık; iki tırnaklı el"""
    sh = (0, 0, 0)
    el = (0.04, -0.2, 0.04)
    wr = (0.03, -0.39, 0.1)
    tube(c, KITIN, [sh, (0.03, -0.1, 0.03), el], 0.03)
    blob(c, KITIN_A, el, (0.028, 0.028, 0.028), (0, 0, 0), 1)
    tube(c, KITIN, [el, (0.04, -0.3, 0.08), wr], 0.02)
    _spines(c, el, wr, 4, (0.7, 0.1, -0.5), 0.028)
    for s in (-1, 1):
        tube(c, KITIN, [wr, (0.03 + s * 0.02, -0.43, 0.12), (0.03 + s * 0.028, -0.45, 0.15)], 0.009)
    blob(c, KITIN_A, wr, (0.022, 0.022, 0.022), (0, 0, 0), 1)

def anten(c):
    """anten (sağ). dipten yukarı-ileri-dışa kıvrılan, 26 boğumlu uzun ince anten"""
    pts = []
    for k in range(27):
        t = k / 26
        x = 0.02 + t * 0.26 + math.sin(t * 2.4) * 0.05
        y = t * 0.62 - t * t * 0.28
        z = t * 0.34 + math.sin(t * 3.1) * 0.04
        pts.append((x, y, z))
    tube(c, KITIN, pts, 0.0075)
    for k in range(2, 27, 3):
        blob(c, KITIN_A, pts[k], (0.0095, 0.0095, 0.0095), (0, 0, 0), 1)
    blob(c, KITIN, (0, 0, 0), (0.016, 0.016, 0.016), (0, 0, 0), 1)

# ----------------------------------------------------------------- giyim / aksesuar
ONLUK_RENK = [((0.42, 0.62, 0.82), (0.95, 0.95, 0.98)), ((0.55, 0.8, 0.62), (0.98, 0.98, 0.95)),
              ((0.9, 0.55, 0.68), (1, 1, 1)), ((0.92, 0.82, 0.45), (0.3, 0.45, 0.8))]

def onluk(c, k):
    zemin, desen = ONLUK_RENK[k]
    mz = M("onluk_kumas_%d" % k, zemin, 0.85)
    md = M("onluk_desen_%d" % k, desen, 0.85)
    prof = [(0.27, 0.47), (0.25, 0.55), (0.235, 0.65), (0.228, 0.74), (0.215, 0.83), (0.2, 0.92), (0.185, 0.99), (0.16, 1.03)]
    a0, a1 = math.pi * 0.5 - 2.25, math.pi * 0.5 + 2.25          # arkası açık (kanatlar görünür)
    open_shell(c, mz, prof, a0, a1, 26, 0.82)
    # yaka biyesi + etek biyesi
    open_shell(c, md, [(0.163, 1.02), (0.168, 1.045)], a0, a1, 20, 0.82)
    open_shell(c, md, [(0.275, 0.462), (0.275, 0.49)], a0, a1, 22, 0.82)
    # puantiye desen
    rng = random.Random(40 + k)
    for i in range(34):
        th = rng.uniform(a0 + 0.15, a1 - 0.15)
        y = rng.uniform(0.52, 0.98)
        r = 0.27 - (y - 0.47) * 0.19 + 0.004
        x, z = math.cos(th) * r, math.sin(th) * r * 0.82
        blob(c, md, (x, y, z), (0.014, 0.014, 0.004), (0, -th + math.pi * 0.5, 0), 1) if False else \
            box(c, md, (x, y, z), (0.022, 0.022, 0.004), yaw=-(th - math.pi * 0.5))
    # sırttaki bağcık fiyonkları
    for y in (0.95, 0.75):
        for s in (-1, 1):
            th = a0 if s < 0 else a1
            r = 0.27 - (y - 0.47) * 0.19
            blob(c, md, (math.cos(th) * r, y, math.sin(th) * r * 0.82 - 0.01), (0.025, 0.012, 0.012), (0, 0, s * 0.4), 1)
    # göğüs cebi + isim kartı
    box(c, md, (0.08, 0.88, 0.165), (0.07, 0.07, 0.006), yaw=-0.35)
    box(c, M("onluk_kart", (0.98, 0.98, 0.98), 0.6), (-0.08, 0.9, 0.165), (0.07, 0.035, 0.006), yaw=0.35)

def deli_gomlegi(c):
    """kollar önde çaprazlanmış beyaz tuval deli gömleği + kayışlar + tokalar"""
    mz = M("gomlek_tuval", (0.88, 0.86, 0.8), 0.9)
    mk = M("gomlek_kayis", (0.35, 0.22, 0.12), 0.6)
    mt = M("gomlek_toka", (0.75, 0.75, 0.78), 0.3, 0.8)
    prof = [(0.02, 0.46), (0.25, 0.48), (0.245, 0.56), (0.235, 0.66), (0.228, 0.76), (0.215, 0.86), (0.2, 0.95), (0.19, 1.02), (0.15, 1.07), (0.02, 1.075)]
    lathe(c, mz, prof, 26, None, 1.0, 0.85)
    # çapraz kollar (göğsün önünde) — iki tüp, uçları arkaya dolanır
    for s in (-1, 1):
        tube(c, mz, [(s * 0.21, 0.98, 0.02), (s * 0.15, 0.86, 0.2), (-s * 0.08, 0.82, 0.24), (-s * 0.22, 0.8, 0.1), (-s * 0.24, 0.8, -0.05)], 0.055, 2)
    # kayışlar
    for y in (0.6, 0.72):
        lathe(c, mk, [(0.25 - (y - 0.48) * 0.12, y - 0.018), (0.255 - (y - 0.48) * 0.12, y), (0.25 - (y - 0.48) * 0.12, y + 0.018)], 24, None, 1.0, 0.86)
        box(c, mt, (0, y, 0.215), (0.05, 0.045, 0.012))
    tube(c, mk, [(-0.25, 0.82, -0.02), (0, 0.84, -0.22), (0.25, 0.82, -0.02)], 0.012)
    box(c, mt, (0, 0.84, -0.225), (0.04, 0.04, 0.012))

def sargi(c):
    """başa sarılı sargı bezi + yara bandı"""
    m = M("sargi_bez", (0.95, 0.94, 0.9), 0.9)
    lathe(c, m, [(0.125, 1.2), (0.134, 1.215), (0.134, 1.245), (0.125, 1.26)], 24, None, 1.0, 0.92, (0, 0, 0.07))
    tube(c, m, [(0.0, 1.25, 0.18), (0.03, 1.31, 0.1), (0.02, 1.3, -0.02)], 0.02)
    b = M("yara_bandi", (0.9, 0.7, 0.55), 0.8)
    box(c, b, (-0.08, 1.16, 0.16), (0.06, 0.02, 0.008), yaw=0.6, roll=0.5)
    box(c, b, (-0.08, 1.16, 0.162), (0.02, 0.06, 0.008), yaw=0.6, roll=0.5)
    blob(c, M("sargi_kan", (0.55, 0.02, 0.02), 0.6), (0.06, 1.24, 0.17), (0.018, 0.014, 0.006), (0, 0, 0), 1)

def takke(c):
    """çizgili uyku takkesi + ponpon (yana devrik)"""
    m1 = M("takke_mavi", (0.12, 0.2, 0.6), 0.9)
    m2 = M("takke_beyaz", (0.95, 0.95, 0.95), 0.9)
    lathe(c, m2, [(0.13, 1.22), (0.135, 1.245), (0.13, 1.27)], 24, None, 1.0, 0.95, (0, 0, 0.05))
    pts = [(0, 1.25, 0.05), (0.0, 1.33, 0.04), (0.05, 1.4, 0.01), (0.13, 1.42, -0.02), (0.2, 1.36, -0.04)]
    for i in range(len(pts) - 1):
        r0 = 0.12 * (1 - i / len(pts)) + 0.01
        tube(c, m1 if i % 2 == 0 else m2, [pts[i], pts[i + 1]], r0)
    blob(c, m2, pts[-1], (0.04, 0.04, 0.04), (0, 0, 0), 2)

def papyon(c):
    """damat papyonu + yaka çiçeği (nişanlı)"""
    m = M("papyon_kirmizi", (0.6, 0.02, 0.05), 0.5)
    for s in (-1, 1):
        blob(c, m, (s * 0.045, 1.045, 0.17), (0.045, 0.028, 0.014), (0, 0, s * 0.15), 1)
    blob(c, m, (0, 1.045, 0.175), (0.016, 0.018, 0.012), (0, 0, 0), 1)
    g = M("gul_kirmizi", (0.7, 0.02, 0.08), 0.5)
    blob(c, g, (0.1, 0.94, 0.17), (0.026, 0.024, 0.02), (0, 0, 0), 2)
    blob(c, M("gul_yaprak", (0.08, 0.35, 0.08), 0.6), (0.115, 0.915, 0.168), (0.025, 0.01, 0.008), (0, 0, -0.5), 1)

def mendil(c):
    """halay mendili — el (kol ucu) kökenli, aşağı sarkan kırmızı mendil"""
    m = M("mendil_kirmizi", (0.75, 0.02, 0.03), 0.8)
    vs, faces = [], []
    n = 6
    for i in range(n + 1):
        for j in range(n + 1):
            u, v = i / n, j / n
            vs.append(G(-0.09 + u * 0.18 + math.sin(v * 3 + u * 2) * 0.012, -v * 0.24, math.sin(u * 4) * 0.02 + v * 0.03))
    for i in range(n):
        for j in range(n):
            a = i * (n + 1) + j
            faces.append((a, a + 1, a + n + 2, a + n + 1))
    _obj(c, vs, faces, m)
    for i in range(4):
        box(c, M("mendil_sim", (0.95, 0.75, 0.2), 0.4, 0.6), (-0.09 + i * 0.06, -0.24, 0.03), (0.01, 0.02, 0.008))

def folyo(c):
    """alüminyum folyo şapka (komplo teorisyeni) — buruşuk koni"""
    m = M("folyo", (0.82, 0.82, 0.85), 0.25, 1.0)
    prof = [(0.14, 1.2), (0.12, 1.26), (0.09, 1.33), (0.05, 1.41), (0.01, 1.48)]
    def rip(i, th):
        return 1.0 + 0.09 * math.sin(th * 7 + i * 1.7)
    lathe(c, m, prof, 22, rip, 1.0, 1.0, (0, 0, 0.06))
    lathe(c, m, [(0.01, 1.2), (0.14, 1.2)], 22, rip, 1.0, 1.0, (0, 0, 0.06)) if False else None

# ----------------------------------------------------------------- sahil yolu fener kapısı
def fener(c, x):
    kirmizi = M("fener_kirmizi", (0.62, 0.03, 0.03), 0.45)
    beyaz = M("fener_beyaz", (0.92, 0.92, 0.9), 0.5)
    tas = M("fener_tas", (0.45, 0.43, 0.4), 0.9)
    cam = M("fener_cam", (1.0, 0.85, 0.45), 0.1, 0, 2.0)
    lacivert = M("fener_lacivert", (0.04, 0.08, 0.25), 0.4, 0.3)
    cyl(c, tas, (x, 0.35, 0), 1.25, 0.7, 16, smooth=False)
    H = 6.2
    nband = 5
    for i in range(nband):
        y0, y1 = 0.7 + i * (H - 0.7) / nband, 0.7 + (i + 1) * (H - 0.7) / nband
        r0 = 1.0 - (y0 - 0.7) * 0.06
        r1 = 1.0 - (y1 - 0.7) * 0.06
        cyl(c, kirmizi if i % 2 == 0 else beyaz, (x, (y0 + y1) / 2, 0), r0, y1 - y0, 20, r2=r1)
    # kapı + iki lomboz pencere
    box(c, lacivert, (x, 1.45, 0.98), (0.6, 1.3, 0.1))
    for y in (2.9, 4.4):
        cyl(c, cam, (x, y, 0.88 - (y - 0.7) * 0.06 + 0.02), 0.15, 0.08, 12, axis='Z')
    # balkon + korkuluk
    cyl(c, lacivert, (x, H + 0.06, 0), 1.05, 0.12, 20)
    for k in range(16):
        a = k * math.tau / 16
        cyl(c, lacivert, (x + math.cos(a) * 0.98, H + 0.45, math.sin(a) * 0.98), 0.025, 0.7, 6)
    lathe(c, lacivert, [(0.97, H + 0.78), (1.0, H + 0.8), (0.97, H + 0.82)], 20, None, 1, 1, (x, 0, 0))
    # fener odası (ışıklı cam) + kubbe + rüzgar gülü
    cyl(c, cam, (x, H + 0.75, 0), 0.55, 1.1, 12)
    for k in range(6):
        a = k * math.tau / 6
        box(c, lacivert, (x + math.cos(a) * 0.56, H + 0.75, math.sin(a) * 0.56), (0.06, 1.12, 0.06))
    cyl(c, kirmizi, (x, H + 1.55, 0), 0.68, 0.5, 16, r2=0.1)
    blob(c, lacivert, (x, H + 1.85, 0), (0.08, 0.08, 0.08), (0, 0, 0), 1)
    cyl(c, lacivert, (x, H + 2.1, 0), 0.02, 0.5, 6)

def fener_kapi(c):
    for x in (-7.2, 7.2):
        fener(c, x)
    mavi = M("kemer_mavi", (0.02, 0.22, 0.55), 0.35, 0.2)
    beyaz = M("kemer_kopuk", (0.95, 0.97, 1.0), 0.4)
    altin = M("kemer_altin", (0.85, 0.6, 0.15), 0.3, 0.9)
    # dalga biçimli kemer: iki tüp (mavi gövde + beyaz köpük tepe)
    pts, pts2 = [], []
    for k in range(29):
        t = k / 28
        x = -6.4 + t * 12.8
        y = 5.4 + math.sin(t * math.pi) * 1.1 + math.sin(t * math.pi * 6) * 0.12
        pts.append((x, y, 0)); pts2.append((x, y + 0.2, 0.02))
    tube(c, mavi, pts, 0.24, 2)
    tube(c, beyaz, pts2, 0.1, 2)
    # tabela panosu (Godot'ta üstüne yazı) — asılı, iki zincirli
    box(c, M("pano_beyaz", (0.96, 0.96, 0.94), 0.5), (0, 4.45, 0), (6.4, 1.15, 0.12))
    box(c, mavi, (0, 4.45, 0), (6.6, 1.3, 0.08))
    for s in (-1, 1):
        cyl(c, altin, (s * 2.6, 5.4, 0), 0.025, 1.0, 6)
    # tepede altın çapa
    ax, ay = 0, 6.75
    box(c, altin, (ax, ay + 0.15, 0), (0.12, 1.0, 0.1))
    lathe(c, altin, [(0.13, ay + 0.65), (0.16, ay + 0.7), (0.13, ay + 0.75)], 14, None, 1, 1, (0, 0, 0)) if False else \
        cyl(c, altin, (ax, ay + 0.75, 0), 0.16, 0.05, 14, axis='Z')
    box(c, altin, (ax, ay + 0.48, 0), (0.6, 0.08, 0.08))
    pts = []
    for k in range(13):
        a = math.pi + k * math.pi / 12
        pts.append((ax + math.cos(a) * 0.45, ay - 0.3 + math.sin(a) * 0.45 + 0.45 - 0.45, 0))
    pts = [(ax + math.cos(math.pi + k * math.pi / 12) * 0.45, ay - 0.35 - math.sin(k * math.pi / 12) * 0.0 + math.sin(math.pi + k * math.pi / 12) * 0.35, 0) for k in range(13)]
    tube(c, altin, pts, 0.05, 1)
    for s in (-1, 1):
        cyl(c, altin, (ax + s * 0.45, ay - 0.25, 0), 0.0, 0.25, 6, r2=0.09)

def palmiye(c):
    rng = random.Random(7)
    gov = M("palmiye_govde", (0.36, 0.24, 0.13), 0.9)
    gov2 = M("palmiye_halka", (0.26, 0.17, 0.09), 0.9)
    yap = M("palmiye_yaprak", (0.1, 0.38, 0.1), 0.6)
    yap2 = M("palmiye_yaprak2", (0.16, 0.48, 0.12), 0.6)
    pts = [(math.sin(t * 1.3) * 0.5 * t, t * 6.0, 0) for t in [k / 10 for k in range(11)]]
    for i in range(10):
        a, b = pts[i], pts[i + 1]
        r = 0.24 - i * 0.012
        tube(c, gov if i % 2 == 0 else gov2, [a, b], r)
    top = pts[-1]
    for k in range(8):
        az = k * math.tau / 8 + rng.uniform(-0.2, 0.2)
        L = rng.uniform(2.4, 3.1)
        rib = []
        for j in range(9):
            t = j / 8
            d = t * L
            rib.append((top[0] + math.cos(az) * d, top[1] + 0.25 + t * 0.6 - t * t * 1.9, top[2] + math.sin(az) * d))
        tube(c, yap, rib, 0.025)
        for j in range(1, 8):
            p = rib[j]
            w = 0.42 * math.sin(j / 8 * math.pi)
            for s in (-1, 1):
                q = (p[0] - math.sin(az) * w * s, p[1] - 0.12, p[2] + math.cos(az) * w * s)
                box(c, yap2 if j % 2 else yap, ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2, (p[2] + q[2]) / 2), (0.08, 0.02, w + 0.05),
                    yaw=-az + (0 if s > 0 else math.pi), roll=0.0, pitch=0.3)
    for k in range(4):
        a = k * math.tau / 4 + 0.4
        blob(c, M("hindistan", (0.25, 0.15, 0.06), 0.7), (top[0] + math.cos(a) * 0.22, top[1] - 0.1, top[2] + math.sin(a) * 0.22), (0.13, 0.15, 0.13), (0, 0, 0), 1)

def cicek_saksi(c):
    rng = random.Random(11)
    tas = M("saksi_tas", (0.75, 0.7, 0.62), 0.85)
    lathe(c, tas, [(0.02, 0.0), (0.9, 0.0), (1.0, 0.1), (1.05, 0.6), (1.15, 0.7), (1.0, 0.72), (0.02, 0.62)], 24)
    toprak = M("saksi_toprak", (0.18, 0.1, 0.05), 0.95)
    cyl(c, toprak, (0, 0.66, 0), 0.98, 0.06, 20)
    cic = [(0.95, 0.12, 0.2), (0.98, 0.75, 0.1), (0.95, 0.4, 0.75), (0.55, 0.2, 0.85), (0.98, 0.98, 0.95)]
    for k in range(26):
        a = rng.uniform(0, math.tau); r = math.sqrt(rng.random()) * 0.85
        x, z = math.cos(a) * r, math.sin(a) * r
        blob(c, M("saksi_yaprak", (0.1, 0.4, 0.1), 0.6), (x, 0.78, z), (0.15, 0.1, 0.15), (0, 0, 0), 1)
        blob(c, M("saksi_cicek_%d" % (k % 5), cic[k % 5], 0.5), (x, 0.9 + rng.uniform(0, 0.08), z), (0.07, 0.05, 0.07), (0, 0, 0), 1)

PARTS = [("bocek_govde", govde), ("bocek_bacak", bacak), ("bocek_kol", kol), ("bocek_anten", anten),
         ("onluk_0", lambda c: onluk(c, 0)), ("onluk_1", lambda c: onluk(c, 1)), ("onluk_2", lambda c: onluk(c, 2)), ("onluk_3", lambda c: onluk(c, 3)),
         ("deli_gomlegi", deli_gomlegi), ("sargi", sargi), ("takke", takke), ("papyon", papyon), ("mendil", mendil), ("folyo", folyo),
         ("fener_kapi", fener_kapi), ("palmiye", palmiye), ("cicek_saksi", cicek_saksi)]

only = globals().get("BOCEK_ONLY")
for nm, fn in PARTS:
    if only is not None and nm not in only:
        continue
    c = coll_new(nm)
    fn(c)
    export_g(c, nm)
result = {"stats": STATS}
