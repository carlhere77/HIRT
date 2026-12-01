# HIRT v0.88.0 — SAHİLKENT MİNYATÜR EVLERİ + BAHÇE DONATISI (Blender 5.x)
# 36 farklı, tatlı, oyuncak gibi 2-3-4 katlı ev. Her ev kendi tohumuyla ayrı kurulur: kat sayısı, oturum ölçüsü,
# çatı tipi (beşik / sokağa bakan beşik / kırma / mansart / kırık (gambrel) / dik masal çatısı / düz teras),
# kule, cumba, sundurma, balkon, panjur, çiçeklik, baca, çatı penceresi, renk paleti ayrı seçilir.
# Koordinat (Godot ekseni): köken = oturumun ortası zeminde, ön cephe (kapı) +z'ye bakar.
# Renkler köşe rengine (vertex color) yazılır: her ev oyunda 2 yüzey (boya + cam) → az çizim çağrısı.
# Çıktı: anim_blender/evler/ev_00..ev_35.glb, bahçe donatısı glb'leri, evler.json (ölçüler, kapı konumu).
import os, math, random, json
SRC = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "v086_kur.py")
_code = open(SRC, encoding="utf-8").read()
_code = _code[:_code.index("for fn in (bere, sakal")]
exec(compile(_code, SRC, "exec"), globals())

OUT = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "evler")
os.makedirs(OUT, exist_ok=True)

# ----------------------------------------------------------------- tek boya malzemesi (köşe rengi) + cam
BOYA = bpy.data.materials.get("ev_boya") or bpy.data.materials.new("ev_boya")
BOYA.use_nodes = True
_nt = BOYA.node_tree
_bs = _nt.nodes.get("Principled BSDF")
_bs.inputs["Roughness"].default_value = 0.75
if not any(n.type == 'VERTEX_COLOR' for n in _nt.nodes):
    _vc = _nt.nodes.new("ShaderNodeVertexColor")
    _vc.layer_name = "Col"
    _nt.links.new(_vc.outputs["Color"], _bs.inputs["Base Color"])
CAM_EV = M("ev_cam", (0.16, 0.3, 0.42), 0.08)

_col_cache = {}
def C(rgb):
    """renk anahtarı → yalnız rengi taşıyan malzeme (export'ta köşe rengine çevrilir)"""
    k = tuple(round(v, 3) for v in rgb)
    if k not in _col_cache:
        _col_cache[k] = M("evc_%d" % len(_col_cache), k, 0.75)
    return _col_cache[k]

def export_vc(coll, name):
    """malzeme rengini köşe rengine yaz, tüm boyalı parçalara tek 'ev_boya' malzemesi ver, sonra dışa aktar"""
    bpy.context.view_layer.update()
    for o in list(coll.objects):
        # bevel vb. değiştiricileri uygula (köşe rengi tüm yüzlere gitsin)
        if o.modifiers:
            dg = bpy.context.evaluated_depsgraph_get()
            me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
            o.modifiers.clear()
            o.data = me
        m = o.data.materials[0] if o.data.materials else None
        if m is None or m.name.startswith("ev_cam"):
            continue
        col = tuple(m.diffuse_color)
        me = o.data
        if "Col" not in me.color_attributes:
            me.color_attributes.new(name="Col", type='FLOAT_COLOR', domain='CORNER')
        at = me.color_attributes["Col"]
        for d in at.data:
            d.color = col
        me.color_attributes.active_color = at
        try:
            me.color_attributes.render_color_index = me.color_attributes.active_color_index
        except Exception:
            pass
        me.materials.clear()
        me.materials.append(BOYA)
    for o in SC.objects:
        o.select_set(False)
    objs = list(coll.objects)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    kw = dict(filepath=os.path.join(OUT, name + ".glb"), use_selection=True, use_active_scene=True,
              export_apply=True, export_format='GLB', export_yup=True)
    try:
        bpy.ops.export_scene.gltf(**kw, export_vertex_color='ACTIVE')
    except TypeError:
        bpy.ops.export_scene.gltf(**kw, export_colors=True)
    dg = bpy.context.evaluated_depsgraph_get(); tri = 0
    for o in objs:
        me = o.evaluated_get(dg).to_mesh(); tri += sum(len(p.vertices) - 2 for p in me.polygons); o.evaluated_get(dg).to_mesh_clear()
    STATS[name] = tri
    for o in objs:
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(coll)

def bbox_of(coll):
    xs, ys, zs = [], [], []
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    for o in coll.objects:
        me = o.evaluated_get(dg).to_mesh()
        for v in me.vertices:
            w = o.matrix_world @ v.co
            xs.append(w.x); ys.append(w.z); zs.append(-w.y)
        o.evaluated_get(dg).to_mesh_clear()
    return [min(xs), max(xs), min(ys), max(ys), min(zs), max(zs)]

# ----------------------------------------------------------------- geometri yardımcıları
def prism(c, mat, poly, a0, a1, ax='z'):
    """(u, y) kesitini a0→a1 boyunca uzat. ax='z': u=x, uzama z; ax='x': u=z, uzama x"""
    def P(u, y, a):
        return G(u, y, a) if ax == 'z' else G(a, y, u)
    n = len(poly)
    vs = [P(u, y, a0) for (u, y) in poly] + [P(u, y, a1) for (u, y) in poly]
    faces = [tuple(range(n))[::-1], tuple(range(n, 2 * n))]
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, j, n + j, n + i))
    return _obj(c, vs, faces, mat)

def shell_roof(c, mat, prof, a0, a1, ax, t=0.16):
    """çatı kabuğu: profil noktaları arasında t kalınlıkta eğimli levhalar"""
    for i in range(len(prof) - 1):
        (u0, y0), (u1, y1) = prof[i], prof[i + 1]
        prism(c, mat, [(u0, y0), (u1, y1), (u1, y1 + t), (u0, y0 + t)], a0, a1, ax)

def gable_fill(c, mat, prof, half, ytop, a, ax, th=0.2):
    """duvarın üçgen/çokgen alın dolgusu: profilin duvar genişliği (±half) içindeki kısmı"""
    pts = [(-half, ytop), (half, ytop)]
    inner = []
    for i in range(len(prof) - 1):
        (u0, y0), (u1, y1) = prof[i], prof[i + 1]
        for edge in (half, -half):
            if (u0 - edge) * (u1 - edge) < 0:
                tt = (edge - u0) / (u1 - u0)
                inner.append((edge, y0 + (y1 - y0) * tt))
        if -half < u1 < half:
            inner.append((u1, y1))
    inner.sort(key=lambda p: -p[0])
    pts += inner
    prism(c, mat, pts, a - th / 2, a + th / 2, ax)

def hip(c, mat, x0, x1, z0, z1, y0, h, inset=None):
    """kırma çatı katı gövdesi: tabanda dikdörtgen, tepede (inset kadar içeri) mahya/dikdörtgen"""
    W, D = x1 - x0, z1 - z0
    if inset is None:
        inset = min(W, D) / 2 - 0.001
    tx0, tx1, tz0, tz1 = x0 + inset, x1 - inset, z0 + inset, z1 - inset
    if tx1 < tx0:
        tx0 = tx1 = (x0 + x1) / 2
    if tz1 < tz0:
        tz0 = tz1 = (z0 + z1) / 2
    vs = [G(x0, y0, z0), G(x1, y0, z0), G(x1, y0, z1), G(x0, y0, z1),
          G(tx0, y0 + h, tz0), G(tx1, y0 + h, tz0), G(tx1, y0 + h, tz1), G(tx0, y0 + h, tz1)]
    faces = [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    o = _obj(c, vs, faces, mat)
    # dejenere (sıfır alanlı) yüzleri temizle
    bm = bmesh.new(); bm.from_mesh(o.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005)
    bmesh.ops.dissolve_degenerate(bm, dist=0.0005, edges=bm.edges)
    bm.to_mesh(o.data); bm.free()
    return o

def kemer_ust(c, mat, cx, cy, cz, r, face, depth=0.12, seg=12):
    """yarım daire kemer (pencere başı / kapı üstü) — yüzü face yönünde"""
    nx, nz = face
    vs = []
    for k in range(seg + 1):
        a = math.pi * k / seg
        u, v = math.cos(a) * r, math.sin(a) * r
        for d in (0.0, depth):
            if nz != 0:
                vs.append(G(cx + u, cy + v, cz + nz * d))
            else:
                vs.append(G(cx + nx * d, cy + v, cz + u))
    if nz != 0:
        vs.append(G(cx, cy, cz)); vs.append(G(cx, cy, cz + nz * depth))
    else:
        vs.append(G(cx, cy, cz)); vs.append(G(cx + nx * depth, cy, cz))
    n = len(vs)
    faces = []
    for k in range(seg):
        a0 = k * 2
        faces.append((a0, a0 + 2, a0 + 3, a0 + 1))
        faces.append((n - 2, a0 + 2, a0))
        faces.append((n - 1, a0 + 1, a0 + 3))
    o = _obj(c, vs, faces, mat)
    return o

# ----------------------------------------------------------------- palet (doğrusal renk; Godot'ta pastel görünür)
DUVAR = [(0.42, 0.74, 0.55), (0.92, 0.46, 0.52), (0.96, 0.56, 0.34), (0.96, 0.8, 0.38), (0.44, 0.64, 0.92), (0.6, 0.5, 0.86),
         (0.92, 0.83, 0.64), (0.56, 0.66, 0.44), (0.92, 0.42, 0.36), (0.32, 0.7, 0.7), (0.96, 0.9, 0.46), (0.72, 0.62, 0.92),
         (0.96, 0.52, 0.46), (0.86, 0.6, 0.78), (0.62, 0.82, 0.86), (0.98, 0.7, 0.55), (0.78, 0.86, 0.5), (0.95, 0.66, 0.72)]
CATI = [(0.55, 0.15, 0.07), (0.48, 0.06, 0.05), (0.14, 0.17, 0.25), (0.07, 0.24, 0.14), (0.04, 0.28, 0.3), (0.22, 0.1, 0.05),
        (0.06, 0.09, 0.26), (0.32, 0.08, 0.2), (0.26, 0.26, 0.28), (0.62, 0.26, 0.08)]
VURGU = [(0.08, 0.32, 0.22), (0.62, 0.08, 0.1), (0.1, 0.2, 0.5), (0.95, 0.95, 0.92), (0.3, 0.16, 0.08), (0.05, 0.42, 0.45),
         (0.4, 0.15, 0.45), (0.96, 0.62, 0.1), (0.2, 0.42, 0.12)]
BEYAZ_T = (0.95, 0.94, 0.9)
KREM_T = (0.92, 0.86, 0.72)
CICEK = [(0.95, 0.12, 0.2), (0.98, 0.75, 0.1), (0.95, 0.4, 0.75), (0.55, 0.2, 0.85), (0.98, 0.98, 0.95), (0.98, 0.45, 0.1)]
YAPRAK = (0.12, 0.42, 0.12)
TAS_C = (0.6, 0.58, 0.55)
SH = 2.7     # kat yüksekliği
PL = 0.45    # subasman

# ----------------------------------------------------------------- pencere / kapı parçaları
def pencere(c, cx, cy, face, R, w=0.9, h=1.25, stil="panjur", cicek=False, kemer=False):
    """face: (nx, nz) duvar normali; cx: duvar boyunca konum, duvar düzlemi R['wall'](face)"""
    nx, nz = face
    wd = R["wall"](face)
    trim = C(R["trim"])

    def at(u, d):  # duvar boyunca u, dışarı d
        return (u, d) if nz != 0 else (d, u)

    def B(mat, u, y, d, su, sy, sd):
        x, z = (u, wd * nz + nz * d) if nz != 0 else (wd * nx + nx * d, u)
        sx, sz = (su, sd) if nz != 0 else (sd, su)
        box(c, mat, (x, y, z), (sx, sy, sz))
    # cam (duvardan 2 cm dışarıda), söve, denizlik, orta kayıt
    B(CAM_EV, cx, cy, 0.02, w, h, 0.02)
    B(trim, cx, cy + h / 2 + 0.06, 0.05, w + 0.2, 0.12, 0.08)
    B(trim, cx, cy - h / 2 - 0.07, 0.07, w + 0.26, 0.1, 0.14)
    for s in (-1, 1):
        B(trim, cx + s * (w / 2 + 0.05), cy, 0.05, 0.1, h, 0.08)
    B(trim, cx, cy, 0.045, 0.05, h, 0.03)
    B(trim, cx, cy + h * 0.12, 0.045, w, 0.05, 0.03)
    if kemer:
        r = w / 2
        if nz != 0:
            kemer_ust(c, CAM_EV, cx, cy + h / 2, wd * nz + nz * 0.01, r, face, 0.02, 10)
            kemer_ust(c, trim, cx, cy + h / 2, wd * nz + nz * 0.002, r + 0.1, face, 0.014, 10)
        else:
            kemer_ust(c, CAM_EV, wd * nx + nx * 0.01, cy + h / 2, cx, r, face, 0.02, 10)
            kemer_ust(c, trim, wd * nx + nx * 0.002, cy + h / 2, cx, r + 0.1, face, 0.014, 10)
    if stil == "panjur":
        pj = C(R["accent"])
        for s in (-1, 1):
            B(pj, cx + s * (w / 2 + 0.32), cy, 0.06, 0.46, h + 0.1, 0.04)
            for k in range(4):
                B(trim if R["accent"] == BEYAZ_T else C(tuple(v * 0.7 for v in R["accent"])),
                  cx + s * (w / 2 + 0.32), cy - h / 2 + 0.2 + k * (h - 0.3) / 3, 0.085, 0.38, 0.03, 0.02)
    if cicek:
        B(C(R["box"]), cx, cy - h / 2 - 0.25, 0.2, w + 0.1, 0.24, 0.26)
        rng = R["rng"]
        for k in range(4):
            col = C(rng.choice(CICEK))
            u = cx - w / 2 + 0.12 + k * (w - 0.24) / 3
            x, z = (u, wd * nz + nz * 0.22) if nz != 0 else (wd * nx + nx * 0.22, u)
            blob(c, C(YAPRAK), (x, cy - h / 2 - 0.08, z), (0.13, 0.08, 0.1), (0, 0, 0), 1)
            blob(c, col, (x, cy - h / 2 - 0.02, z), (0.07, 0.06, 0.07), (0, 0, 0), 1)

def yuvarlak_pencere(c, x, y, z, face, r, R):
    nx, nz = face
    ax = 'Z' if nz != 0 else 'X'
    cyl(c, C(R["trim"]), (x, y, z), r + 0.1, 0.08, 16, axis=ax, smooth=False)
    cyl(c, CAM_EV, (x + nx * 0.03, y, z + nz * 0.03), r, 0.06, 16, axis=ax, smooth=False)
    box(c, C(R["trim"]), (x + nx * 0.07, y, z + nz * 0.07), (0.04 if nz != 0 else 0.03, r * 2, 0.03 if nz != 0 else 0.04))
    box(c, C(R["trim"]), (x + nx * 0.07, y, z + nz * 0.07), (r * 2 if nz != 0 else 0.03, 0.04, 0.03 if nz != 0 else r * 2))

def kapi(c, cx, R, D):
    z = D / 2
    acc = C(R["door"])
    trim = C(R["trim"])
    box(c, acc, (cx, PL + 1.1, z + 0.03), (1.05, 2.2, 0.06))
    for (dx, dy, sx, sy) in ((0, 1.8, 0.75, 0.55), (-0.2, 0.75, 0.3, 0.9), (0.2, 0.75, 0.3, 0.9)):
        box(c, C(tuple(v * 0.8 for v in R["door"])), (cx + dx, PL + dy, z + 0.065), (sx, sy, 0.02))
    box(c, CAM_EV, (cx, PL + 1.8, z + 0.07), (0.5, 0.35, 0.02))
    blob(c, C((0.85, 0.65, 0.15)), (cx + 0.38, PL + 1.05, z + 0.09), (0.04, 0.04, 0.04), (0, 0, 0), 1)
    box(c, trim, (cx, PL + 2.28, z + 0.06), (1.35, 0.16, 0.1))
    for s in (-1, 1):
        box(c, trim, (cx + s * 0.6, PL + 1.1, z + 0.05), (0.12, 2.2, 0.08))
    # ev numarası levhası
    box(c, C((0.1, 0.25, 0.55)), (cx + 0.95, PL + 1.9, z + 0.03), (0.3, 0.22, 0.03))

# ----------------------------------------------------------------- tek ev
ROOFS = ["beşik_x", "beşik_z", "kırma", "mansart", "gambrel", "masal", "düz", "beşik_z", "kırma", "beşik_x"]

def ev(idx):
    rng = random.Random(8800 + idx * 37)
    F = [2, 3, 4][idx % 3]
    if idx % 7 == 6:
        F = 2
    if F == 4:
        W, D = rng.uniform(5.6, 7.0), rng.uniform(6.0, 7.4)
    elif F == 3:
        W, D = rng.uniform(6.4, 8.4), rng.uniform(6.4, 8.0)
    else:
        W, D = rng.uniform(7.2, 9.8), rng.uniform(6.4, 8.4)
    W, D = round(W, 2), round(D, 2)
    roof = ROOFS[(idx * 3 + idx // 10) % len(ROOFS)]
    if F == 4 and roof in ("gambrel",):
        roof = "beşik_z"
    R = {"rng": rng, "wall": lambda f: (D / 2 if f[1] != 0 else W / 2),
         "trim": BEYAZ_T if rng.random() < 0.75 else KREM_T,
         "accent": VURGU[(idx * 5 + 2) % len(VURGU)], "door": VURGU[(idx * 7 + 4) % len(VURGU)],
         "box": rng.choice([(0.4, 0.2, 0.08), BEYAZ_T, (0.12, 0.3, 0.18)])}
    wall_c = DUVAR[(idx * 7) % len(DUVAR)]
    roof_c = CATI[(idx * 3 + 1) % len(CATI)]
    if R["accent"] == R["door"]:
        R["door"] = VURGU[(idx * 7 + 5) % len(VURGU)]
    wallm = C(wall_c)
    trim = C(R["trim"])
    roofm = C(roof_c)
    c = coll_new("ev_%02d" % idx)
    H = PL + F * SH
    # --- gövde + subasman + kat silmeleri + köşe pilastrları
    box(c, wallm, (0, PL + F * SH / 2, 0), (W, F * SH, D))
    box(c, C(TAS_C), (0, PL / 2, 0), (W + 0.12, PL, D + 0.12))
    for k in range(1, F):
        box(c, trim, (0, PL + k * SH, 0), (W + 0.1, 0.14, D + 0.1))
    for sx in (-1, 1):
        for sz in (-1, 1):
            box(c, trim, (sx * (W / 2 - 0.02), PL + F * SH / 2, sz * (D / 2 - 0.02)), (0.2, F * SH, 0.2))
    box(c, trim, (0, H - 0.1, 0), (W + 0.24, 0.2, D + 0.24))
    # --- kule (bazı 3-4 katlılarda ön köşede)
    kule = None
    if F >= 3 and rng.random() < 0.38 and roof not in ("düz",):
        kule = rng.choice((-1, 1))
    # --- kapı konumu
    door_x = 0.0
    if kule is not None:
        door_x = -kule * W * 0.18
    elif rng.random() < 0.35:
        door_x = rng.choice((-1, 1)) * W * 0.22
    # --- ön/arka/yan pencereler
    stil_list = ["panjur", "düz", "panjur", "kemer"]
    stil = stil_list[(idx * 3) % 4]
    nfront = max(2, int((W - 0.6) / 1.9))
    nside = max(1, int((D - 1.2) / 2.2))
    def xs_for(n, L):
        step = L / n
        return [-L / 2 + step * (k + 0.5) for k in range(n)]
    cumba = F == 2 and kule is None and rng.random() < 0.45
    bxs = (-door_x if abs(door_x) > 0.5 else W * 0.28) if cumba else 99.0
    ek = F == 2 and rng.random() < 0.35
    ek_s = (-1 if door_x > 0 else 1) if ek else 0
    cicek_floor0 = rng.random() < 0.7
    balkon = F >= 2 and rng.random() < 0.6
    balkon_floor = rng.randint(1, F - 1)
    for k in range(F):
        cy = PL + k * SH + 1.45
        for x in xs_for(nfront, W):
            if k == 0 and abs(x - door_x) < 1.6:
                continue
            if k == 0 and abs(x - bxs) < 1.9:
                continue
            if kule is not None and x * kule > W / 2 - 1.5:
                continue
            if balkon and k == balkon_floor and abs(x) < 1.35:
                continue
            pencere(c, x, cy, (0, 1), R, stil="panjur" if stil == "panjur" else "düz",
                    cicek=(k == 0 and cicek_floor0) or (k > 0 and rng.random() < 0.25), kemer=(stil == "kemer"))
            pencere(c, x, cy, (0, -1), R, stil="düz", kemer=(stil == "kemer"))
        for z in xs_for(nside, D):
            for f in ((1, 0), (-1, 0)):
                if kule is not None and f[0] == kule and z > D / 2 - 1.6:
                    continue
                if k == 0 and ek and f[0] == ek_s and z < -D / 2 + D * 0.6 + 0.6:
                    continue
                pencere(c, z, cy, f, R, w=0.8, stil="düz" if rng.random() < 0.6 else "panjur", kemer=(stil == "kemer"))
    # --- balkon (ortada fransız kapısı + korkuluk)
    if balkon:
        by = PL + balkon_floor * SH
        bw = min(2.6, W * 0.45)
        box(c, trim, (0, by + 0.05, D / 2 + 0.5), (bw, 0.14, 1.0))
        box(c, CAM_EV, (0, by + 1.15, D / 2 + 0.02), (1.1, 2.0, 0.02))
        box(c, C(R["accent"]), (0, by + 1.15, D / 2 + 0.045), (0.06, 2.0, 0.03))
        for s in (-1, 1):
            box(c, trim, (s * 0.62, by + 1.15, D / 2 + 0.05), (0.1, 2.1, 0.08))
        box(c, trim, (0, by + 2.22, D / 2 + 0.05), (1.4, 0.12, 0.08))
        rail = C(R["accent"]) if rng.random() < 0.5 else trim
        box(c, rail, (0, by + 1.0, D / 2 + 0.98), (bw, 0.06, 0.06))
        for s in (-1, 1):
            box(c, rail, (s * bw / 2, by + 1.0, D / 2 + 0.5), (0.06, 0.06, 1.0))
        n = int(bw / 0.16)
        for k in range(n + 1):
            box(c, rail, (-bw / 2 + k * bw / n, by + 0.58, D / 2 + 0.98), (0.035, 0.85, 0.035))
        for s in (-1, 1):
            for k in range(6):
                box(c, rail, (s * bw / 2, by + 0.58, D / 2 + 0.1 + k * 0.16), (0.035, 0.85, 0.035))
        # konsollar
        for s in (-1, 1):
            box(c, trim, (s * (bw / 2 - 0.2), by - 0.15, D / 2 + 0.35), (0.12, 0.25, 0.7))
        if rng.random() < 0.6:
            for s in (-1, 1):
                blob(c, C(YAPRAK), (s * (bw / 2 - 0.25), by + 0.35, D / 2 + 0.75), (0.2, 0.22, 0.2), (0, 0, 0), 1)
                blob(c, C(rng.choice(CICEK)), (s * (bw / 2 - 0.25), by + 0.5, D / 2 + 0.78), (0.1, 0.08, 0.1), (0, 0, 0), 1)
                box(c, C((0.62, 0.28, 0.14)), (s * (bw / 2 - 0.25), by + 0.25, D / 2 + 0.75), (0.3, 0.3, 0.3))
    # --- kapı + sundurma / saçak
    kapi(c, door_x, R, D)
    porch = rng.random() < 0.55
    if porch:
        pw = 2.6
        box(c, C(TAS_C), (door_x, PL - 0.1, D / 2 + 0.9), (pw, 0.2, 1.8))
        box(c, C(TAS_C), (door_x, 0.12, D / 2 + 2.0), (1.4, 0.24, 0.4))
        for s in (-1, 1):
            cyl(c, trim, (door_x + s * (pw / 2 - 0.2), PL + 1.25, D / 2 + 1.6), 0.09, 2.5, 10)
        py = PL + 2.55
        prof = [(-pw / 2 - 0.2, py - 0.05), (0, py + 0.75), (pw / 2 + 0.2, py - 0.05)]
        shell_roof(c, roofm, [(door_x + u, y) for (u, y) in prof], D / 2, D / 2 + 2.0, 'z', 0.1)
        prism(c, trim, [(door_x - pw / 2, py - 0.05), (door_x + pw / 2, py - 0.05), (door_x, py + 0.68)], D / 2 + 1.82, D / 2 + 1.92, 'z')
        box(c, trim, (door_x, py - 0.1, D / 2 + 1.6), (pw, 0.12, 0.14))
    else:
        box(c, C(TAS_C), (door_x, 0.2, D / 2 + 0.45), (1.6, 0.4, 0.9))
        box(c, C(TAS_C), (door_x, 0.1, D / 2 + 1.05), (1.6, 0.2, 0.4))
        # küçük kemerli saçak
        prof = [(-0.85, PL + 2.45), (0, PL + 2.85), (0.85, PL + 2.45)]
        shell_roof(c, roofm, [(door_x + u, y) for (u, y) in prof], D / 2, D / 2 + 0.75, 'z', 0.08)
        for s in (-1, 1):
            box(c, trim, (door_x + s * 0.7, PL + 2.3, D / 2 + 0.4), (0.08, 0.3, 0.7))
    # --- cumba (bazı 2 katlılarda zemin kat önünde)
    if cumba:
        bw2 = 1.9
        box(c, wallm, (bxs, PL + 1.3, D / 2 + 0.35), (bw2, 2.6, 0.7))
        pencere_y = PL + 1.45
        box(c, CAM_EV, (bxs, pencere_y, D / 2 + 0.72), (bw2 - 0.4, 1.3, 0.02))
        box(c, trim, (bxs, pencere_y, D / 2 + 0.74), (0.05, 1.3, 0.03))
        box(c, trim, (bxs, PL + 0.72, D / 2 + 0.75), (bw2 + 0.1, 0.1, 0.14))
        hip(c, roofm, bxs - bw2 / 2 - 0.1, bxs + bw2 / 2 + 0.1, D / 2 - 0.05, D / 2 + 0.85, PL + 2.6, 0.45, inset=0.45)
    # --- kule gövdesi + konik çatı + pencereler
    if kule is not None:
        kr = 1.35
        kx, kz = kule * (W / 2 - 0.4), D / 2 - 0.4
        kh = H + 0.9
        kwall = C(tuple(min(1.0, v * 1.08) for v in wall_c)) if rng.random() < 0.5 else wallm
        cyl(c, kwall, (kx, kh / 2, kz), kr, kh, 20)
        cyl(c, C(TAS_C), (kx, PL / 2, kz), kr + 0.06, PL, 20)
        for k in range(1, F + 1):
            cyl(c, trim, (kx, PL + k * SH - (0.0 if k < F else -0.9 + 0.0), kz), kr + 0.06, 0.14, 20)
        cyl(c, roofm, (kx, kh + 1.5, kz), kr + 0.35, 3.0, 20, r2=0.0)
        cyl(c, trim, (kx, kh + 0.03, kz), kr + 0.4, 0.1, 20)
        blob(c, C((0.85, 0.65, 0.15)), (kx, kh + 3.1, kz), (0.12, 0.12, 0.12), (0, 0, 0), 1)
        cyl(c, C((0.85, 0.65, 0.15)), (kx, kh + 3.35, kz), 0.025, 0.5, 6)
        for k in range(F):
            cy = PL + k * SH + 1.45
            for a in (math.radians(25), math.radians(85) if kule > 0 else math.radians(-35)):
                aa = a if kule > 0 else math.pi - a
                ux, uz = math.sin(aa), math.cos(aa)
                px, pz = kx + ux * (kr + 0.01), kz + uz * (kr + 0.01)
                box(c, CAM_EV, (px, cy, pz), (0.7, 1.15, 0.03), yaw=aa)
                box(c, trim, (px + ux * 0.04, cy + 0.63, pz + uz * 0.04), (0.9, 0.12, 0.08), yaw=aa)
                box(c, trim, (px + ux * 0.06, cy - 0.64, pz + uz * 0.06), (0.95, 0.1, 0.14), yaw=aa)
    # --- çatı
    o = 0.4
    if roof == "beşik_x" or roof == "beşik_z" or roof == "masal" or roof == "gambrel":
        ax = 'x' if roof == "beşik_x" else 'z'
        half = (D / 2) if ax == 'x' else (W / 2)      # kesit yarı genişliği (u ekseni)
        L = (W / 2) if ax == 'x' else (D / 2)          # mahya boyunca yarı uzunluk
        if roof == "masal":
            Rh = half * rng.uniform(1.5, 1.9)
        elif roof == "gambrel":
            Rh = half * 1.05
        else:
            Rh = half * rng.uniform(0.6, 0.85)
        slope = Rh / half
        ye = H - o * slope
        if roof == "gambrel":
            prof = [(-half - o, H - 0.35), (-half * 0.62, H + Rh * 0.68), (0, H + Rh), (half * 0.62, H + Rh * 0.68), (half + o, H - 0.35)]
            prof_in = [(-half, H), (-half * 0.62, H + Rh * 0.68), (0, H + Rh), (half * 0.62, H + Rh * 0.68), (half, H)]
        else:
            prof = [(-half - o, ye), (0, H + Rh), (half + o, ye)]
            prof_in = prof
        shell_roof(c, roofm, prof, -L - o, L + o, ax, 0.18)
        # mahya kapağı
        if ax == 'x':
            box(c, C(tuple(v * 0.7 for v in roof_c)), (0, H + Rh + 0.2, 0), (2 * (L + o), 0.14, 0.26))
        else:
            box(c, C(tuple(v * 0.7 for v in roof_c)), (0, H + Rh + 0.2, 0), (0.26, 0.14, 2 * (L + o)))
        for s in (-1, 1):
            gable_fill(c, wallm, prof_in, half, H, s * (L - 0.1), ax, 0.2)
            # alın saçak süsü (beyaz kenar)
        # sokağa bakan alında yuvarlak/kemerli pencere
        if ax == 'z':
            yr = H + Rh * 0.38
            rr = min(0.55, half * 0.3)
            yuvarlak_pencere(c, 0, yr, D / 2 + 0.02, (0, 1), rr, R)
            if roof == "masal":
                pencere(c, 0, H + Rh * 0.68, (0, 1), R, w=0.55, h=0.75, stil="düz", kemer=True) if Rh > 3.6 else None
                # süs: alın ucunda küçük oyma tahta
                box(c, trim, (0, H + Rh + 0.35, L + o - 0.05), (0.12, 0.6, 0.12))
        else:
            # beşik_x: önde iki çatı penceresi (dormer)
            nd = 1 if W < 7.5 else 2
            for k in range(nd):
                dx = 0 if nd == 1 else (-W / 4 + k * W / 2)
                zf = D / 2 * 0.45
                yb = H + (half - zf) * slope - 0.1
                box(c, wallm, (dx, yb + 0.6, zf), (1.2, 1.2, 1.0))
                pencere(c, dx, yb + 0.6, (0, 1), {**R, "wall": lambda f, zf=zf: zf + 0.5}, w=0.6, h=0.75, stil="düz")
                dp = [(-0.8, yb + 1.15), (0, yb + 1.75), (0.8, yb + 1.15)]
                shell_roof(c, roofm, [(dx + u, y) for (u, y) in dp], zf - 0.6, zf + 0.7, 'z', 0.1)
                prism(c, wallm, [(dx - 0.6, yb + 1.2), (dx + 0.6, yb + 1.2), (dx, yb + 1.7)], zf + 0.4, zf + 0.5, 'z')
    elif roof == "kırma":
        Rh = min(W, D) * rng.uniform(0.32, 0.42)
        hip(c, roofm, -W / 2 - o, W / 2 + o, -D / 2 - o, D / 2 + o, H - 0.12, Rh + 0.12)
        box(c, trim, (0, H - 0.16, 0), (W + 2 * o + 0.04, 0.12, D + 2 * o + 0.04))
        # önde tek çatı penceresi
        zf = D / 2 * 0.35
        yb = H + Rh * (1 - (zf / (D / 2 + o))) - 0.55
        box(c, wallm, (0, yb + 0.55, zf + 0.25), (1.1, 1.1, 1.2))
        pencere(c, 0, yb + 0.55, (0, 1), {**R, "wall": lambda f, zf=zf: zf + 0.85}, w=0.6, h=0.7, stil="düz")
        hip(c, roofm, -0.75, 0.75, zf - 0.4, zf + 0.95, yb + 1.05, 0.5, inset=0.6)
    elif roof == "mansart":
        h1 = 2.3
        ins = 0.7
        hip(c, roofm, -W / 2 - 0.25, W / 2 + 0.25, -D / 2 - 0.25, D / 2 + 0.25, H, h1, inset=ins)
        hip(c, C(tuple(v * 0.8 for v in roof_c)), -W / 2 + ins - 0.2, W / 2 - ins + 0.2, -D / 2 + ins - 0.2, D / 2 - ins + 0.2, H + h1, 0.8)
        box(c, trim, (0, H + h1, 0), (W - 2 * ins + 0.5, 0.14, D - 2 * ins + 0.5))
        # dik eteğe çatı pencereleri (ön ve arka)
        for zs in (1, -1):
            for x in xs_for(max(1, nfront - 1), W - 1.6):
                zf = zs * (D / 2 - 0.15)
                box(c, wallm, (x, H + 1.05, zf), (0.95, 1.4, 0.7))
                box(c, CAM_EV, (x, H + 1.0, zf + zs * 0.36), (0.6, 0.9, 0.02))
                box(c, trim, (x, H + 1.0, zf + zs * 0.375), (0.04, 0.9, 0.02))
                box(c, trim, (x, H + 1.8, zf), (1.15, 0.18, 0.85))
                kemer_ust(c, roofm, x, H + 1.88, zf - zs * 0.42, 0.55, (0, zs), 0.85, 10)
    elif roof == "düz":
        box(c, C((0.4, 0.4, 0.42)), (0, H + 0.02, 0), (W - 0.1, 0.06, D - 0.1))
        for (cx_, cz_, sx_, sz_) in ((0, D / 2, W + 0.3, 0.3), (0, -D / 2, W + 0.3, 0.3), (W / 2, 0, 0.3, D - 0.3), (-W / 2, 0, 0.3, D - 0.3)):
            box(c, wallm, (cx_, H + 0.45, cz_), (sx_, 0.9, sz_))
            box(c, trim, (cx_, H + 0.95, cz_), (sx_ + 0.1, 0.12, sz_ + 0.1))
        # çatı bahçesi: pergola + saksılar + şemsiye
        pc = C((0.45, 0.28, 0.14))
        for sx in (-1, 1):
            for sz in (-1, 1):
                box(c, pc, (sx * W * 0.28, H + 1.2, sz * D * 0.18 - 0.6), (0.12, 2.3, 0.12))
        for k in range(5):
            box(c, pc, (0, H + 2.35, -0.6 - D * 0.18 + k * D * 0.09), (W * 0.62, 0.08, 0.1))
        for sx in (-1, 1):
            box(c, C((0.62, 0.28, 0.14)), (sx * (W / 2 - 0.6), H + 0.3, D / 2 - 0.6), (0.5, 0.5, 0.5))
            blob(c, C(YAPRAK), (sx * (W / 2 - 0.6), H + 0.8, D / 2 - 0.6), (0.4, 0.45, 0.4), (0, 0, 0), 1)
        sc = C(rng.choice(CICEK))
        cyl(c, C(BEYAZ_T), (W * 0.15, H + 1.1, D * 0.25), 0.03, 2.2, 6)
        cyl(c, sc, (W * 0.15, H + 2.15, D * 0.25), 1.0, 0.3, 12, r2=0.05)
        box(c, C(BEYAZ_T), (W * 0.15 - 0.6, H + 0.4, D * 0.25), (0.5, 0.06, 0.5))
    # --- baca (eğimli çatılarda)
    if roof not in ("düz",) and rng.random() < 0.8:
        cx_ = rng.choice((-1, 1)) * W * 0.25
        cz_ = -D * 0.2
        ch_top = H + (3.6 if roof == "masal" else 2.6)
        box(c, C((0.62, 0.28, 0.18)) if rng.random() < 0.6 else wallm, (cx_, (H + ch_top) / 2 + 0.5, cz_), (0.6, ch_top - H + 1.0, 0.6))
        box(c, trim, (cx_, ch_top + 1.05, cz_), (0.75, 0.14, 0.75))
    # --- yan ek bina (bazı 2 katlılarda, tek katlı, kırma çatılı) — kapı yanında değil, arkada
    if ek:
        s = ek_s
        ew, ed = 2.6, D * 0.6
        ex = s * (W / 2 + ew / 2)
        ez = -D / 2 + ed / 2
        box(c, wallm, (ex, PL + 1.3, ez), (ew, 2.6, ed))
        box(c, C(TAS_C), (ex, PL / 2, ez), (ew + 0.1, PL, ed + 0.1))
        hip(c, roofm, ex - ew / 2 - 0.25, ex + ew / 2 + 0.25, ez - ed / 2 - 0.25, ez + ed / 2 + 0.25, PL + 2.6, 0.9, inset=0.9)
        pencere(c, ez, PL + 1.45, (s, 0), {**R, "wall": lambda f, ew=ew: W / 2 + ew}, w=0.8)
    bb = bbox_of(c)
    info = {"F": F, "W": W, "D": D, "H": round(H, 2), "roof": roof, "kapi_x": round(door_x, 2), "kule": kule or 0,
            "bb": [round(v, 3) for v in bb], "on": round(max(bb[5], D / 2), 2)}
    export_vc(c, "ev_%02d" % idx)
    return info

# ----------------------------------------------------------------- bahçe donatısı
def agac_yuvarlak(c, k):
    rng = random.Random(500 + k)
    gov = C((0.32, 0.2, 0.11))
    cyl(c, gov, (0, 1.1, 0), 0.16, 2.2, 8, r2=0.11)
    yap = [(0.18, 0.5, 0.16), (0.3, 0.58, 0.18), (0.12, 0.42, 0.12)][k % 3]
    for (dx, dy, dz, r) in ((0, 3.1, 0, 1.35), (0.7, 2.7, 0.3, 0.95), (-0.6, 2.8, -0.4, 1.0), (0.1, 3.8, -0.2, 0.9), (-0.3, 2.6, 0.7, 0.85)):
        blob(c, C(tuple(v * rng.uniform(0.85, 1.12) for v in yap)), (dx, dy, dz), (r, r * 0.9, r), (rng.random(), rng.random(), 0), 1)
    if k % 3 == 1:     # meyve
        for i in range(10):
            a = rng.uniform(0, math.tau); b = rng.uniform(-0.3, 0.9)
            blob(c, C((0.85, 0.08, 0.06)), (math.cos(a) * 1.3, 3.0 + b, math.sin(a) * 1.3), (0.1, 0.1, 0.1), (0, 0, 0), 1)

def agac_cam(c, k):
    gov = C((0.3, 0.18, 0.1))
    cyl(c, gov, (0, 0.6, 0), 0.14, 1.2, 8)
    yap = C((0.06, 0.3, 0.14) if k == 0 else (0.1, 0.36, 0.2))
    for i, (y, r, h) in enumerate(((1.6, 1.4, 1.8), (2.6, 1.1, 1.6), (3.5, 0.8, 1.4), (4.3, 0.5, 1.1))):
        cyl(c, yap, (0, y, 0), r, h, 10, r2=0.05, smooth=False)

def agac_cicek(c, k):
    rng = random.Random(900 + k)
    gov = C((0.28, 0.16, 0.12))
    cyl(c, gov, (0, 1.0, 0), 0.14, 2.0, 8, r2=0.1)
    tube(c, gov, [(0, 1.8, 0), (0.6, 2.5, 0.2), (0.9, 2.9, 0.3)], 0.06)
    tube(c, gov, [(0, 1.8, 0), (-0.5, 2.6, -0.3), (-0.8, 2.9, -0.2)], 0.06)
    col = [(0.98, 0.55, 0.7), (0.98, 0.95, 0.96), (0.8, 0.5, 0.92)][k % 3]
    for (dx, dy, dz, r) in ((0, 3.0, 0, 1.2), (0.9, 2.9, 0.3, 0.8), (-0.85, 2.95, -0.25, 0.85), (0.2, 3.6, 0.1, 0.8)):
        blob(c, C(tuple(v * rng.uniform(0.92, 1.0) for v in col)), (dx, dy, dz), (r, r * 0.85, r), (rng.random(), 0, 0), 1)

def cali(c, k):
    rng = random.Random(1300 + k)
    col = [(0.14, 0.42, 0.12), (0.2, 0.5, 0.18), (0.1, 0.34, 0.14)][k % 3]
    for i in range(4):
        blob(c, C(tuple(v * rng.uniform(0.85, 1.1) for v in col)), (rng.uniform(-0.4, 0.4), 0.45 + rng.uniform(0, 0.15), rng.uniform(-0.3, 0.3)),
             (0.5, 0.45, 0.45), (rng.random(), 0, 0), 1)
    if k == 1:
        for i in range(6):
            blob(c, C(CICEK[i % 4]), (rng.uniform(-0.6, 0.6), 0.85, rng.uniform(-0.35, 0.35)), (0.08, 0.07, 0.08), (0, 0, 0), 1)

def cit(c):
    """2 m beyaz bahçe çiti (köken orta, x boyunca)"""
    m = C(BEYAZ_T)
    for k in range(9):
        x = -0.95 + k * 0.2375
        box(c, m, (x, 0.42, 0), (0.09, 0.84, 0.04))
        prism(c, m, [(x - 0.045, 0.84), (x + 0.045, 0.84), (x, 0.92)], -0.02, 0.02, 'z')
    for y in (0.3, 0.65):
        box(c, m, (0, y, -0.04), (2.0, 0.07, 0.03))

def posta(c):
    cyl(c, C((0.3, 0.2, 0.12)), (0, 0.55, 0), 0.05, 1.1, 6)
    box(c, C((0.1, 0.25, 0.55)), (0, 1.2, 0), (0.28, 0.25, 0.45))
    cyl(c, C((0.1, 0.25, 0.55)), (0, 1.32, 0), 0.14, 0.45, 10, axis='Z')
    box(c, C((0.85, 0.08, 0.06)), (0.16, 1.35, -0.1), (0.02, 0.22, 0.05))

def tarh(c):
    """2 × 0,8 m çiçek tarhı: ahşap kenar + toprak + çiçekler"""
    rng = random.Random(77)
    box(c, C((0.45, 0.28, 0.14)), (0, 0.12, 0), (2.0, 0.24, 0.8))
    box(c, C((0.25, 0.15, 0.08)), (0, 0.245, 0), (1.9, 0.02, 0.7))
    for i in range(14):
        x = -0.85 + (i % 7) * 0.28; z = -0.18 + (i // 7) * 0.36
        blob(c, C(YAPRAK), (x, 0.33, z), (0.12, 0.1, 0.12), (0, 0, 0), 1)
        blob(c, C(CICEK[(i * 3) % len(CICEK)]), (x, 0.42, z), (0.07, 0.06, 0.07), (0, 0, 0), 1)

def salincak(c):
    m = C((0.85, 0.15, 0.1)); a = C((0.4, 0.25, 0.12))
    for s in (-1, 1):
        for d in (-1, 1):
            box(c, m, (s * 1.2, 1.15, d * 0.45), (0.1, 2.4, 0.1), roll=0.0, pitch=d * 0.35)
    cyl(c, m, (0, 2.25, 0), 0.06, 2.6, 8, axis='X')
    for x in (-0.5, 0.5):
        for s in (-0.22, 0.22):
            cyl(c, C((0.7, 0.7, 0.7)), (x + s, 1.55, 0), 0.012, 1.4, 4)
        box(c, a, (x, 0.85, 0), (0.55, 0.05, 0.22))

def kamelya(c):
    """bahçe çardağı: 4 direk, altıgen çatı, bank"""
    w = C(BEYAZ_T); r = C((0.55, 0.15, 0.07))
    for k in range(6):
        a = k * math.pi / 3
        cyl(c, w, (math.cos(a) * 1.4, 1.15, math.sin(a) * 1.4), 0.06, 2.3, 8)
    cyl(c, r, (0, 2.75, 0), 1.85, 1.0, 6, r2=0.05, smooth=False)
    cyl(c, C(TAS_C), (0, 0.05, 0), 1.6, 0.1, 6, smooth=False)
    cyl(c, C((0.45, 0.28, 0.14)), (0, 0.45, 0), 0.5, 0.08, 12)
    cyl(c, C((0.45, 0.28, 0.14)), (0, 0.22, 0), 0.08, 0.45, 8)

PROPS = [("ev_agac_0", lambda c: agac_yuvarlak(c, 0)), ("ev_agac_1", lambda c: agac_yuvarlak(c, 1)),
         ("ev_agac_2", lambda c: agac_yuvarlak(c, 2)), ("ev_cam_0", lambda c: agac_cam(c, 0)), ("ev_cam_1", lambda c: agac_cam(c, 1)),
         ("ev_cicekagac_0", lambda c: agac_cicek(c, 0)), ("ev_cicekagac_1", lambda c: agac_cicek(c, 1)), ("ev_cicekagac_2", lambda c: agac_cicek(c, 2)),
         ("ev_cali_0", lambda c: cali(c, 0)), ("ev_cali_1", lambda c: cali(c, 1)), ("ev_cali_2", lambda c: cali(c, 2)),
         ("ev_cit", cit), ("ev_posta", posta), ("ev_tarh", tarh), ("ev_salincak", salincak), ("ev_kamelya", kamelya)]

N_EV = 36
INFO = {}
only = globals().get("EV_ONLY")
for i in range(N_EV):
    if only is not None and i not in only:
        continue
    INFO["ev_%02d" % i] = ev(i)
if only is None:
    for nm, fn in PROPS:
        c = coll_new(nm)
        fn(c)
        bb = bbox_of(c)
        INFO[nm] = {"bb": [round(v, 3) for v in bb]}
        export_vc(c, nm)
    with open(os.path.join(OUT, "evler.json"), "w", encoding="utf-8") as fh:
        json.dump(INFO, fh, ensure_ascii=False, indent=0)
result = {"stats": STATS, "n": len(INFO)}
