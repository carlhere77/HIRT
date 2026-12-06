# HIRT v0.87.0 — DELİLER HASTANESİ (Sahilkent, Bağlantı Yolu girişinin hemen doğusu). Blender 5.x.
# Normal (Şifa) hastanesinin iç alanı 24×16 = 384 m²; bu bina zemin katta 64×48 = 3072 m² → tam 8 katı.
# Koordinat: Godot ekseni, köken = ön cephe ortası zemin; x enine (−32…32), +z binanın içine (kuzey), ön cephe −z'ye bakar.
# Çıktılar (anim_blender/hastane/): hastane_kabuk.glb (dış cephe + iç duvarlar + döşeme + tavan), her eşya ayrı glb,
# duzen.json (çarpışma kutuları, eşya yerleşimi, ışıklar, eşya boyutları) — oyun bu dosyadan kurar.
#
# Plan (zemin kat, tavan 5 m; lobi 9 m çift yükseklik):
#   ön: x −32…−21 Kurucu odası (Deli Balmis) | −21…−14 hemşire istasyonu + ilaç | −14…14 LOBİ | 14…32 yemekhane
#   z 18…22 boydan boya koridor
#   arka: −32…−12 Koğuş A | −12…16 büyük etkinlik + terapi salonu (v0.93) | −12…4 arkada 2 büyük yastıklı hücre | 4…16 muayene | 16…32 Koğuş B
#   giriş: ön cephede 20 m genişliğinde anıtsal açıklık, önünde 6 sütunlu revak, alınlıklı tabela, saat kulesi
import os, math, random, json
SRC = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "v086_kur.py")
_code = open(SRC, encoding="utf-8").read()
_code = _code[:_code.index("for fn in (bere, sakal")]
exec(compile(_code, SRC, "exec"), globals())

# v0.87.0: açık uçlu dönel yüzeylerde (kol, paça, sütun) normaller içe dönebiliyordu → dışa zorla
_lathe_orig = lathe
def lathe(coll, mat, prof, seg=32, ripple=None, sx=1.0, sz=1.0, c=(0, 0, 0)):
    o = _lathe_orig(coll, mat, prof, seg, ripple, sx, sz, c)
    me = o.data
    s = 0.0
    for p in me.polygons:
        gx, gz = p.center.x, -p.center.y
        nx, nz = p.normal.x, -p.normal.y
        s += nx * (gx - c[0]) + nz * (gz - c[2])
    if s < 0:
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.reverse_faces(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
        for p in me.polygons:
            p.use_smooth = True
    return o
OUT = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "hastane")
os.makedirs(OUT, exist_ok=True)
random.seed(1987)

# ----------------------------------------------------------------- malzemeler
TUGLA = M("dh_tugla", (0.91, 0.32, 0.54), 0.8)   # doğrusal renk (sRGB ≈ 0.96,0.60,0.76)          # v0.87.1: masal şatosu — pembe sıva
TUGLA_K = M("dh_tugla_koyu", (0.71, 0.13, 0.34), 0.8)
TAS = M("dh_tas", (0.99, 0.97, 0.92), 0.7)
TAS_K = M("dh_tas_koyu", (0.34, 0.2, 0.79), 0.65)
CATI = M("dh_cati", (0.17, 0.05, 0.52), 0.45)
BAKIR = M("dh_bakir", (0.89, 0.12, 0.34), 0.4)
ALTIN = M("dh_altin", (0.85, 0.66, 0.25), 0.3, 0.9)
CAM_D = M("dh_cam", (0.35, 0.5, 0.58), 0.05, 0.3, alpha=0.55)
CAM_I = M("dh_cam_isik", (0.85, 0.92, 1.0), 0.1, emit=0.9)
CERCEVE = M("dh_cerceve", (0.93, 0.93, 0.9), 0.4)
SAAT = M("dh_saat", (0.97, 0.95, 0.88), 0.3, emit=0.6)
SIYAH = M("dh_siyah", (0.05, 0.05, 0.06), 0.5)
DUVAR_U = M("dh_duvar_ust", (0.95, 0.92, 0.84), 0.9)
DUVAR_A = M("dh_duvar_alt", (0.5, 0.72, 0.64), 0.7)
SUPURGELIK = M("dh_supurgelik", (0.28, 0.36, 0.32), 0.6)
ZEMIN_A = M("dh_zemin_a", (0.9, 0.88, 0.82), 0.35)
ZEMIN_B = M("dh_zemin_b", (0.16, 0.3, 0.26), 0.35)
ZEMIN_K = M("dh_zemin_koridor", (0.78, 0.8, 0.79), 0.5)
TAVAN = M("dh_tavan", (0.97, 0.97, 0.96), 0.9)
LAMBA = M("dh_lamba", (1.0, 0.97, 0.9), 0.2, emit=1.6)
YASTIK = M("dh_yastik", (0.93, 0.93, 0.9), 0.95)
YASTIK_D = M("dh_yastik_dikis", (0.8, 0.8, 0.77), 0.95)
AHS = M("dh_ahsap", (0.45, 0.28, 0.16), 0.5)
AHS_A = M("dh_ahsap_acik", (0.7, 0.52, 0.34), 0.55)
MERMER = M("dh_mermer", (0.94, 0.93, 0.9), 0.15)
METAL = M("dh_metal", (0.75, 0.77, 0.8), 0.3, 0.85)
KROM = M("dh_krom", (0.9, 0.9, 0.92), 0.1, 1.0)
CARSAF = M("dh_carsaf", (0.95, 0.97, 0.99), 0.9)
BATTANIYE = M("dh_battaniye", (0.45, 0.62, 0.72), 0.95)
DOSEME = M("dh_doseme", (0.15, 0.4, 0.42), 0.8)
DERI = M("dh_deri", (0.3, 0.12, 0.08), 0.45)
KADIFE = M("dh_kadife", (0.45, 0.07, 0.12), 0.9)
SU = M("dh_su", (0.3, 0.6, 0.75), 0.05, emit=0.25, alpha=0.6)
YAPRAK = M("dh_yaprak", (0.15, 0.42, 0.15), 0.8)
YAPRAK2 = M("dh_yaprak2", (0.22, 0.52, 0.2), 0.8)
TOPRAK = M("dh_toprak", (0.25, 0.17, 0.1), 0.95)
SAKSI = M("dh_saksi", (0.85, 0.82, 0.76), 0.5)
EKRAN = M("dh_ekran", (0.1, 0.25, 0.4), 0.2, emit=1.2)
KRISTAL = M("dh_kristal", (0.95, 0.97, 1.0), 0.05, emit=2.5)
YESIL_M = M("dh_yesil_masa", (0.1, 0.42, 0.25), 0.5)
KITAP = [M("dh_kitap%d" % i, c, 0.7) for i, c in enumerate([(0.55, 0.1, 0.1), (0.1, 0.25, 0.5), (0.15, 0.4, 0.2), (0.7, 0.55, 0.2), (0.3, 0.2, 0.35), (0.85, 0.82, 0.75)])]
TABLO = [M("dh_tablo%d" % i, c, 0.6) for i, c in enumerate([(0.85, 0.45, 0.2), (0.2, 0.45, 0.7), (0.7, 0.2, 0.45), (0.95, 0.8, 0.3), (0.25, 0.6, 0.4)])]

COL = []       # çarpışma kutuları [cx, cy, cz, sx, sy, sz]
LIGHTS = []    # [x, y, z, menzil, enerji]
PLACE = []     # [ad, x, y, z, yaw]
SIZES = {}

H1 = 5.0
HL = 9.0       # lobi tavanı
T = 0.3

def wall(c, a, b, h0, h1, gaps=(), mat_in=None, collide=True, wains=True, y_hi_gap=None):
    """eksen hizalı duvar; gaps: [(merkez, genişlik, kapı_yüksekliği)] — kapı üstüne lento eklenir"""
    ax = abs(b[0] - a[0]) > abs(b[1] - a[1])
    lo = min(a[0], b[0]) if ax else min(a[1], b[1])
    hi = max(a[0], b[0]) if ax else max(a[1], b[1])
    k = a[1] if ax else a[0]
    cuts = sorted(gaps)
    pos = lo
    pieces = []
    for (gc, gw, gh) in cuts:
        g0, g1 = gc - gw / 2, gc + gw / 2
        if g0 > pos:
            pieces.append((pos, g0, h0, h1))
        pieces.append((g0, g1, h0 + gh, h1))       # lento
        # kapı pervazı
        for e in (g0, g1):
            if ax:
                box(c, AHS, (e, h0 + gh / 2, k), (0.1, gh, T + 0.06))
            else:
                box(c, AHS, (k, h0 + gh / 2, e), (T + 0.06, gh, 0.1))
        if ax:
            box(c, AHS, (gc, h0 + gh + 0.05, k), (gw + 0.2, 0.1, T + 0.06))
        else:
            box(c, AHS, (k, h0 + gh + 0.05, gc), (T + 0.06, 0.1, gw + 0.2))
        pos = g1
    if hi > pos:
        pieces.append((pos, hi, h0, h1))
    for (p0, p1, y0, y1) in pieces:
        L = p1 - p0
        if L < 0.01 or y1 - y0 < 0.01:
            continue
        m = (p0 + p1) / 2
        cy = (y0 + y1) / 2
        if ax:
            sz = (L, y1 - y0, T); cc = (m, cy, k)
        else:
            sz = (T, y1 - y0, L); cc = (k, cy, m)
        box(c, DUVAR_U, cc, sz)
        if wains and y0 < 0.1:
            # iki yüzde lambri (1.2 m) + süpürgelik
            for s in (-1, 1):
                if ax:
                    box(c, DUVAR_A, (m, 0.6, k + s * (T / 2 + 0.006)), (L, 1.2, 0.012))
                    box(c, SUPURGELIK, (m, 0.06, k + s * (T / 2 + 0.012)), (L, 0.12, 0.024))
                    box(c, CERCEVE, (m, 1.22, k + s * (T / 2 + 0.014)), (L, 0.04, 0.028))
                else:
                    box(c, DUVAR_A, (k + s * (T / 2 + 0.006), 0.6, m), (0.012, 1.2, L))
                    box(c, SUPURGELIK, (k + s * (T / 2 + 0.012), 0.06, m), (0.024, 0.12, L))
                    box(c, CERCEVE, (k + s * (T / 2 + 0.014), 1.22, m), (0.028, 0.04, L))
        if collide and y0 < 2.0:
            COL.append([cc[0], min(cy, 2.5) if y1 > 5 else cy, cc[2], sz[0], min(sz[1], 5.0), sz[2]] if False else [cc[0], cy, cc[2], sz[0], sz[1], sz[2]])

def window_int(c, x, y, z, face, w=1.6, h=2.4):
    """iç yüzde aydınlık pencere (gün ışığı), pervaz — iç astarın önünde"""
    nx, nz = face
    if nz != 0:
        box(c, CAM_I, (x, y, z - nz * 0.19), (w, h, 0.02))
        box(c, CERCEVE, (x, y - h / 2 - 0.05, z - nz * 0.24), (w + 0.2, 0.06, 0.12))
        box(c, CERCEVE, (x, y, z - nz * 0.205), (0.06, h, 0.03))
        box(c, CERCEVE, (x, y + h * 0.18, z - nz * 0.205), (w, 0.05, 0.03))
        for sx in (-1, 1):
            box(c, CERCEVE, (x + sx * (w / 2 + 0.04), y, z - nz * 0.2), (0.08, h + 0.1, 0.05))
        box(c, CERCEVE, (x, y + h / 2 + 0.04, z - nz * 0.2), (w + 0.16, 0.08, 0.05))
    else:
        box(c, CAM_I, (x - nx * 0.19, y, z), (0.02, h, w))
        box(c, CERCEVE, (x - nx * 0.24, y - h / 2 - 0.05, z), (0.12, 0.06, w + 0.2))
        box(c, CERCEVE, (x - nx * 0.205, y, z), (0.03, h, 0.06))
        box(c, CERCEVE, (x - nx * 0.205, y + h * 0.18, z), (0.03, 0.05, w))
        for sz in (-1, 1):
            box(c, CERCEVE, (x - nx * 0.2, y, z + sz * (w / 2 + 0.04)), (0.05, h + 0.1, 0.08))
        box(c, CERCEVE, (x - nx * 0.2, y + h / 2 + 0.04, z), (0.05, 0.08, w + 0.16))

# ----------------------------------------------------------------- KABUK
PEMBE = M("dh_pembe", (0.95, 0.45, 0.55), 0.8)
CICEK = [M("dh_cicek%d" % i, c, 0.7) for i, c in enumerate([(0.95, 0.3, 0.45), (1.0, 0.85, 0.3), (0.75, 0.45, 0.95), (1.0, 1.0, 1.0), (0.98, 0.55, 0.25)])]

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

def window_ext(c, x, y, z, face, w=1.6, h=2.2, flowers=False):
    """v0.87 tatlı cephe penceresi: kemerli üst, beyaz söve, nane yeşili panjurlar, (zemin katta) çiçeklik"""
    nx, nz = face
    off = 0.16
    if nz != 0:
        box(c, CAM_D, (x, y, z + nz * 0.155), (w, h, 0.03))
        kemer_ust(c, CAM_D, x, y + h / 2, z + nz * 0.15, w / 2, face, 0.03)
        kemer_ust(c, TAS, x, y + h / 2, z + nz * 0.13, w / 2 + 0.16, face, 0.08)
        box(c, TAS, (x, y - h / 2 - 0.08, z + nz * off), (w + 0.3, 0.12, 0.22))
        for s in (-1, 1):
            box(c, TAS, (x + s * (w / 2 + 0.07), y, z + nz * off), (0.14, h, 0.14))
            box(c, TAS_K, (x + s * (w / 2 + 0.55), y + 0.1, z + nz * 0.2), (0.75, h + 0.2, 0.05))
            for k in range(5):
                box(c, CERCEVE, (x + s * (w / 2 + 0.55), y - h / 2 + 0.35 + k * 0.45, z + nz * 0.23), (0.6, 0.05, 0.02))
        box(c, CERCEVE, (x, y, z + nz * 0.17), (0.05, h, 0.04))
        if flowers:
            box(c, TAS_K, (x, y - h / 2 - 0.3, z + nz * 0.42), (w + 0.4, 0.3, 0.4), bevel=0.03)
            for k in range(9):
                fx = x - w / 2 - 0.1 + k * (w + 0.2) / 8
                blob(c, YAPRAK2, (fx, y - h / 2 - 0.08, z + nz * 0.42), (0.12, 0.1, 0.12), (0, k, 0), 1)
                blob(c, CICEK[k % 5], (fx + 0.04, y - h / 2 + 0.02, z + nz * (0.42 + 0.06 * (k % 2))), (0.05, 0.05, 0.05), (0, 0, 0), 1)
    else:
        box(c, CAM_D, (x + nx * 0.155, y, z), (0.03, h, w))
        kemer_ust(c, CAM_D, x + nx * 0.15, y + h / 2, z, w / 2, face, 0.03)
        kemer_ust(c, TAS, x + nx * 0.13, y + h / 2, z, w / 2 + 0.16, face, 0.08)
        box(c, TAS, (x + nx * off, y - h / 2 - 0.08, z), (0.22, 0.12, w + 0.3))
        for s in (-1, 1):
            box(c, TAS, (x + nx * off, y, z + s * (w / 2 + 0.07)), (0.14, h, 0.14))
            box(c, TAS_K, (x + nx * 0.2, y + 0.1, z + s * (w / 2 + 0.55)), (0.05, h + 0.2, 0.75))
        box(c, CERCEVE, (x + nx * 0.17, y, z), (0.04, h, 0.05))

def _kalp(c, x, y, z, r, mat=None):
    """altın kalp süsü (ön yüzü −z)"""
    mat = mat or ALTIN
    for s_ in (-1, 1):
        blob(c, mat, (x + s_ * r * 0.42, y, z), (r * 0.55, r * 0.55, r * 0.2), (0, 0, 0), 1)
    vs = [G(x - r * 0.93, y - r * 0.1, z - r * 0.15), G(x + r * 0.93, y - r * 0.1, z - r * 0.15), G(x, y - r * 1.15, z - r * 0.15),
          G(x - r * 0.93, y - r * 0.1, z + r * 0.15), G(x + r * 0.93, y - r * 0.1, z + r * 0.15), G(x, y - r * 1.15, z + r * 0.15)]
    _obj(c, vs, [(0, 1, 2), (3, 5, 4), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], mat)

def _yildiz(c, x, y, z, r):
    vs = [G(x, y, z - 0.04), G(x, y, z + 0.04)]
    for k in range(10):
        a = math.pi / 2 + k * math.pi / 5
        rr = r if k % 2 == 0 else r * 0.45
        vs.append(G(x + math.cos(a) * rr, y + math.sin(a) * rr, z))
    f = []
    for k in range(10):
        f.append((0, 2 + k, 2 + (k + 1) % 10))
        f.append((1, 2 + (k + 1) % 10, 2 + k))
    _obj(c, vs, f, ALTIN)

def _taclik(c, x, y, z, r):
    """kule tepesinde çıkmalı taç: konsollar + dişli siper"""
    lathe(c, TAS, [(r, y - 0.1), (r + 0.45, y + 0.25), (r + 0.45, y + 0.5)], 40, None, 1, 1, (x, 0, z))
    n = int(2 * math.pi * r / 1.2)
    for k in range(n):
        a = 2 * math.pi * k / n
        cx, cz = x + math.cos(a) * (r + 0.25), z + math.sin(a) * (r + 0.25)
        if k % 2 == 0:
            box(c, TUGLA, (cx, y + 0.9, cz), (0.8, 0.8, 0.55), yaw=-a + math.pi / 2)
            box(c, TAS, (cx, y + 1.33, cz), (0.9, 0.06, 0.62), yaw=-a + math.pi / 2)
        box(c, TAS_K, (x + math.cos(a) * (r + 0.05), y - 0.25, z + math.sin(a) * (r + 0.05)), (0.25, 0.35, 0.3), yaw=-a + math.pi / 2)
    lathe(c, TUGLA, [(r + 0.3, y + 0.5), (r + 0.3, y + 0.6)], 40, None, 1, 1, (x, 0, z))

def _cati_penceresi(c, x, y, z, a):
    """külah üstünde küçük yuvarlak pencere (çatı penceresi)"""
    nx, nz = math.cos(a), math.sin(a)
    box(c, TUGLA, (x, y, z), (0.9, 1.0, 0.9), yaw=-a)
    cyl(c, TAS, (x + nx * 0.46, y, z + nz * 0.46), 0.36, 0.06, 18, axis='X', yaw=-a)
    cyl(c, CAM_I, (x + nx * 0.5, y, z + nz * 0.5), 0.27, 0.02, 18, axis='X', yaw=-a)
    lathe(c, CATI, [(0.62, 0.0), (0.35, 0.5), (0.0, 0.9)], 12, None, 1, 1, (x, y + 0.5, z))

def _bayrak(c, x, y, z, s):
    cyl(c, ALTIN, (x, y - 1.2 * s, z), 0.05 * s, 2.4 * s, 8)
    blob(c, ALTIN, (x, y, z), (0.12 * s, 0.12 * s, 0.12 * s), (0, 0, 0), 1)
    vs = [G(x, y - 0.15 * s, z), G(x + 1.5 * s, y - 0.45 * s, z + 0.15 * s), G(x, y - 0.85 * s, z)]
    _obj(c, vs, [(0, 1, 2)], PEMBE)
    _kalp(c, x + 0.5 * s, y - 0.47 * s, z + 0.06 * s, 0.14 * s)

def _kule(c, x, z, r, h, ch, roof, corner):
    """yuvarlak masal kulesi: gövde, bantlar, kemerli dar pencereler, taç, sivri (hafif çan eğrili) külah, bayrak"""
    lathe(c, TUGLA, [(r + 0.25, 0.0), (r + 0.25, 1.0), (r, 1.1), (r, h)], 40, None, 1, 1, (x, 0, z))
    for yy in (1.05, h * 0.5):
        lathe(c, TAS, [(r, yy - 0.12), (r + 0.12, yy), (r, yy + 0.12)], 40, None, 1, 1, (x, 0, z))
    for k in range(6 if corner else 4):
        a = 2 * math.pi * k / (6 if corner else 4) + (0.4 if corner else 0.0)
        for yy in ((h * 0.3, h * 0.72) if corner else (h * 0.62,)):
            wx, wz = x + math.cos(a) * (r + 0.02), z + math.sin(a) * (r + 0.02)
            box(c, CAM_I, (wx, yy, wz), (0.08, 1.4, 0.7), yaw=-a)
            box(c, TAS, (wx, yy - 0.75, wz), (0.2, 0.12, 0.95), yaw=-a)
            kemer_ust(c, TAS, wx, yy + 0.7, wz, 0.45, (1, 0), 0.12, 10) if False else None
            blob(c, TAS_K, (wx, yy + 0.82, wz), (0.12, 0.22, 0.45), (0, -a, 0), 1)
    _taclik(c, x, h, z, r)
    lathe(c, roof, [(r + 0.55, 0.0), (r + 0.3, 0.45), (r * 0.6, ch * 0.45), (r * 0.25, ch * 0.8), (0.05, ch)], 32, None, 1, 1, (x, h + 0.6, z))
    lathe(c, TAS, [(r + 0.58, -0.05), (r + 0.62, 0.05), (r + 0.55, 0.12)], 32, None, 1, 1, (x, h + 0.6, z))
    for k in range(8):
        a = k * math.pi / 4
        _yildiz(c, x + math.cos(a) * (r * 0.62), h + 0.6 + ch * 0.38, z + math.sin(a) * (r * 0.62), 0.18 * (r / 3.0))
    _bayrak(c, x, h + 0.6 + ch + 1.6, z, 0.8 if corner else 0.6)
    COL.append([x, h / 2, z, r * 1.42, h, r * 1.42])

def kabuk():
    c = coll_new("kabuk")
    X0, X1, Z0, Z1 = -32.0, 32.0, 0.0, 48.0
    TOP = 9.6                                   # v0.87: iki katlı, sevimli ve basık siluet
    # --- dış duvarlar (pastel sıva), ön cephede 20 m giriş açıklığı (4.8 m)
    for (a, b, face) in (((X0, Z1), (X1, Z1), (0, 1)), ((X0, Z0), (X0, Z1), (-1, 0)), ((X1, Z0), (X1, Z1), (1, 0))):
        ax = face[1] != 0
        L = 64.0 if ax else 48.0
        cc = ((a[0] + b[0]) / 2, TOP / 2, (a[1] + b[1]) / 2)
        box(c, TUGLA, cc, (L + T, TOP, T) if ax else (T, TOP, L + T))
        COL.append([cc[0], TOP / 2, cc[2], (L + T) if ax else T, TOP, T if ax else (L + T)])
    for (p0, p1) in ((X0, -10.0), (10.0, X1)):
        box(c, TUGLA, ((p0 + p1) / 2, TOP / 2, Z0), (p1 - p0, TOP, T))
        COL.append([(p0 + p1) / 2, TOP / 2, Z0, p1 - p0, TOP, T])
    box(c, TUGLA, (0, (4.8 + TOP) / 2, Z0), (20.0, TOP - 4.8, T))
    # --- alt bant (pembe), kat bandı, saçak altı fistolu (dalgalı) beyaz şerit
    for (cx, cz, sx, sz) in ((0, Z0 - 0.08, 64.4, 0.2), (0, Z1 + 0.08, 64.4, 0.2), (X0 - 0.08, 24, 0.2, 48.4), (X1 + 0.08, 24, 0.2, 48.4)):
        if cz == Z0 - 0.08:
            # v0.88: ön alt bant 20 m'lik giriş açıklığından geçmesin (girişte "pembe duvar" kalıyordu)
            for (q0, q1) in ((X0 - 0.2, -10.0), (10.0, X1 + 0.2)):
                box(c, TUGLA_K, ((q0 + q1) / 2, 0.5, cz), (q1 - q0, 1.0, sz))
        else:
            box(c, TUGLA_K, (cx, 0.5, cz), (sx, 1.0, sz))
        box(c, TAS, (cx, 5.0, cz), (sx + 0.1, 0.22, sz + 0.06))
        box(c, TAS, (cx, TOP - 0.15, cz), (sx + 0.3, 0.35, sz + 0.3), bevel=0.06)
    for x in range(-31, 32, 2):
        for (zz, f) in ((Z0 - 0.25, -1), (Z1 + 0.25, 1)):
            cyl(c, PEMBE, (float(x), TOP - 0.33, zz), 0.26, 0.05, 14, axis='Z')
    for z in range(1, 48, 2):
        for (xx, f) in ((X0 - 0.25, -1), (X1 + 0.25, 1)):
            cyl(c, PEMBE, (xx, TOP - 0.33, float(z)), 0.26, 0.05, 14, axis='X')
    # --- düz çatı + mazgallı (dişli) siper duvarı — şato silueti
    box(c, CATI, (0, TOP + 0.05, 24), (63.6, 0.2, 47.6))
    for (x0, z0, x1, z1) in ((X0, Z0, X1, Z0), (X0, Z1, X1, Z1), (X0, Z0, X0, Z1), (X1, Z0, X1, Z1)):
        ax = abs(x1 - x0) > 0.1
        L_ = abs(x1 - x0) if ax else abs(z1 - z0)
        box(c, TUGLA, ((x0 + x1) / 2, TOP + 0.45, (z0 + z1) / 2), (L_ + 0.6, 0.9, 0.6) if ax else (0.6, 0.9, L_ - 0.6))
        n = int(L_ / 2.0)
        for k in range(n + 1):
            if not ax and (k == 0 or k == n):
                continue           # köşe dişleri x kenarlarında zaten var (eş düzlem titreme olmasın)
            t = k / n
            mx, mz = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
            box(c, TUGLA, (mx, TOP + 1.3, mz), (1.0, 0.8, 0.62) if ax else (0.62, 0.8, 1.0))
            box(c, TAS, (mx, TOP + 1.74, mz), (1.1, 0.08, 0.7) if ax else (0.7, 0.08, 1.1))
    # siperden sarkan flamalar (pembe-lila, altın kalpli)
    for x in (-27.0, -19.0, 19.0, 27.0):
        vs = [G(x - 0.8, TOP + 0.9, Z0 - 0.32), G(x + 0.8, TOP + 0.9, Z0 - 0.32), G(x + 0.8, TOP - 2.6, Z0 - 0.32), G(x, TOP - 3.4, Z0 - 0.32), G(x - 0.8, TOP - 2.6, Z0 - 0.32)]
        _obj(c, vs, [(0, 1, 2, 3, 4)], TAS_K if int(x) % 2 else PEMBE)
        _kalp(c, x, TOP - 1.0, Z0 - 0.36, 0.32)

    # --- pencereler: iki kat, ön cephede zemin kat çiçeklikli
    for fi, y in enumerate((2.5, 7.0)):
        for x in (-30, -26, -22, -18, 18, 22, 26, 30):
            window_ext(c, x, y, Z0, (0, -1), flowers=(fi == 0))
            if fi == 0:
                window_int(c, x, y, Z0, (0, -1))
        for x in range(-30, 31, 4):
            window_ext(c, float(x), y, Z1, (0, 1))
            if fi == 0:
                window_int(c, float(x), y, Z1, (0, 1))
        for z in range(3, 47, 4):
            window_ext(c, X0, y, float(z), (-1, 0))
            window_ext(c, X1, y, float(z), (1, 0))
            if fi == 0 and not (18 <= z <= 22):
                window_int(c, X0, y, float(z), (-1, 0))
                window_int(c, X1, y, float(z), (1, 0))
    # --- giriş: 20 m açıklık — yuvarlatılmış beyaz çerçeve, üstünde kemerli vitray dizisi
    box(c, TAS, (0, 4.95, Z0 - 0.12), (20.8, 0.3, 0.35), bevel=0.05)
    for s in (-1, 1):
        box(c, TAS, (s * 10.2, 2.4, Z0 - 0.12), (0.4, 4.8, 0.35), bevel=0.08)
    for k in range(5):
        xx = -8.0 + k * 4.0
        box(c, CAM_D, (xx, 6.0, Z0 - 0.02), (3.2, 1.4, 0.04))
        kemer_ust(c, CAM_D, xx, 6.7, Z0 - 0.02, 1.6, (0, -1), 0.04, 16)
        kemer_ust(c, TAS, xx, 6.7, Z0 - 0.08, 1.78, (0, -1), 0.06, 16)
        box(c, CAM_I if k % 2 else PEMBE, (xx, 7.55, Z0 - 0.05), (0.5, 0.5, 0.02), roll=math.pi / 4)
    # tabela panosu (girişin üstü, yazı oyunda): yuvarlak köşeli nane panosu
    box(c, TAS_K, (0, 8.45, Z0 - 0.2), (15.0, 1.5, 0.1), bevel=0.25)
    box(c, TAS, (0, 8.45, Z0 - 0.16), (15.4, 1.8, 0.06), bevel=0.3)
    for s in (-1, 1):
        for k in range(3):
            blob(c, CICEK[k], (s * (7.4 + k * 0.25), 8.45 + (k - 1) * 0.4, Z0 - 0.3), (0.16, 0.16, 0.06), (0, 0, 0), 1)
    # --- giriş üstü masal kemeri: 20 m açıklığı çevreleyen basık lila kemer + kalp kilit taşı + yıldızlar
    pts = []
    for k in range(33):
        a_ = math.pi * k / 32
        pts.append((-math.cos(a_) * 10.6, 4.9 + math.sin(a_) * 1.6, Z0 - 0.35))
    tube(c, TAS_K, pts, 0.28, 2)
    _kalp(c, 0.0, 6.75, Z0 - 0.55, 0.7)
    for k in range(9):
        a_ = math.pi * (k + 0.5) / 9
        _yildiz(c, -math.cos(a_) * 10.6, 4.9 + math.sin(a_) * 1.6 + 0.45, Z0 - 0.5, 0.22)

    # --- cephe dibinde çiçek tarhları (giriş hariç)
    for (x0, x1) in ((-31.5, -11.0), (11.0, 31.5)):
        box(c, TAS, ((x0 + x1) / 2, 0.3, Z0 - 0.9), (x1 - x0, 0.6, 1.2), bevel=0.06)
        box(c, TOPRAK, ((x0 + x1) / 2, 0.58, Z0 - 0.9), (x1 - x0 - 0.2, 0.04, 1.0))
        x = x0 + 0.3
        k = 0
        while x < x1 - 0.2:
            blob(c, YAPRAK2 if k % 2 else YAPRAK, (x, 0.78, Z0 - 0.9 + 0.2 * math.sin(k)), (0.22, 0.18, 0.22), (0, k, 0), 1)
            blob(c, CICEK[k % 5], (x + 0.1, 0.98, Z0 - 0.9 + 0.2 * math.cos(k)), (0.07, 0.07, 0.07), (0, 0, 0), 1)
            x += 0.45
            k += 1
    # --- KULELER: dört köşe kulesi (binanın dışında, köşelere yaslı), giriş kuleleri, ortada saatli ana burç
    for (cx, cz) in ((X0 - 3.0, Z0 - 3.0), (X1 + 3.0, Z0 - 3.0), (X0 - 3.0, Z1 + 3.0), (X1 + 3.0, Z1 + 3.0)):
        _kule(c, cx, cz, 4.0, 15.0, 9.0, CATI, True)
    for sx in (-1, 1):
        _kule(c, sx * 12.4, Z0 - 2.9, 2.5, 12.5, 7.0, BAKIR, False)
    # ana burç: girişin arkasında, çatıdan yükselir; dört yüzde saat, pembe külah, bayrak
    KZ = 9.0
    lathe(c, TUGLA, [(5.0, TOP - 0.5), (5.0, TOP + 8.0)], 40, None, 1, 1, (0, 0, KZ))
    lathe(c, TAS, [(5.0, TOP + 1.8), (5.2, TOP + 1.9), (5.0, TOP + 2.0)], 40, None, 1, 1, (0, 0, KZ))
    for (fx, fz) in ((0, -1), (0, 1), (-1, 0), (1, 0)):
        p = (fx * 5.05, TOP + 5.3, KZ + fz * 5.05)
        ax = 'Z' if fz != 0 else 'X'
        cyl(c, TAS, p, 1.55, 0.14, 32, axis=ax)
        q = (p[0] + fx * 0.08, p[1], p[2] + fz * 0.08)
        cyl(c, SAAT, q, 1.32, 0.04, 32, axis=ax)
        if fz != 0:
            box(c, SIYAH, (q[0], q[1] + 0.42, q[2] + fz * 0.04), (0.1, 0.85, 0.03))
            box(c, SIYAH, (q[0] + 0.28, q[1] + 0.1, q[2] + fz * 0.05), (0.6, 0.08, 0.03), roll=0.4)
            for h in range(12):
                a_ = h * math.pi / 6
                _kalp(c, q[0] + math.sin(a_) * 1.1, q[1] + math.cos(a_) * 1.1, q[2] + fz * 0.05, 0.09)
    _taclik(c, 0, TOP + 8.0, KZ, 5.0)
    lathe(c, BAKIR, [(5.7, 0.0), (5.4, 0.6), (4.2, 2.6), (2.8, 5.0), (1.5, 7.6), (0.5, 9.6), (0.08, 11.0)], 40, None, 1, 1, (0, TOP + 9.0, KZ))
    for k in range(4):
        a_ = k * math.pi / 2 + math.pi / 4
        _cati_penceresi(c, math.cos(a_) * 4.3, TOP + 11.2, KZ + math.sin(a_) * 4.3, a_)
    _bayrak(c, 0, TOP + 20.0, KZ, 1.3)

    # --- İÇ: döşemeler (lobi dama mermer, odalar açık, koridor gri), tavanlar, iç duvarlar
    for i in range(14):
        for j in range(9):
            m = ZEMIN_A if (i + j) % 2 == 0 else ZEMIN_B
            box(c, m, (-13.0 + i * 2.0, 0.015, 1.0 + j * 2.0), (2.0, 0.03, 2.0))
    box(c, ZEMIN_K, (0, 0.015, 20.0), (63.7, 0.03, 4.0))
    for (x0, x1, z0, z1) in ((-31.85, -14.0, 0.15, 18.0), (14.0, 31.85, 0.15, 18.0), (-31.85, 31.85, 22.0, 47.85)):
        box(c, ZEMIN_A, ((x0 + x1) / 2, 0.012, (z0 + z1) / 2), (x1 - x0, 0.024, z1 - z0))
    # giriş eşiği ve revak döşemesi
    box(c, MERMER, (0, 0.015, -4.1), (28.0, 0.03, 8.2))     # z −8.2…0 (lobi döşemesiyle üst üste binmez)
    box(c, TAVAN, (0, HL + 0.15, 9.0), (28.0, 0.3, 18.0))
    box(c, TAVAN, (-23.0, H1 + 0.15, 9.0), (18.0, 0.3, 18.0))
    box(c, TAVAN, (23.0, H1 + 0.15, 9.0), (18.0, 0.3, 18.0))
    box(c, TAVAN, (0, H1 + 0.15, 35.0), (64.0, 0.3, 26.0))
    box(c, TAVAN, (-23.0, H1 + 0.15, 20.0), (18.0, 0.3, 4.0))
    box(c, TAVAN, (23.0, H1 + 0.15, 20.0), (18.0, 0.3, 4.0))
    box(c, TAVAN, (0, H1 + 0.15, 20.0), (28.0, 0.3, 4.0))
    # lobi kartonpiyer + tavan göbeği
    for (cx, cz, sx, sz) in ((0, 0.3, 28, 0.4), (0, 17.7, 28, 0.4), (-13.7, 9, 0.4, 18), (13.7, 9, 0.4, 18)):
        box(c, CERCEVE, (cx, HL - 0.2, cz), (sx, 0.35, sz))
    cyl(c, CERCEVE, (0, HL - 0.04, 8.5), 2.6, 0.08, 40)
    cyl(c, ALTIN, (0, HL - 0.09, 8.5), 2.2, 0.03, 40)
    # dış duvarların iç yüzü: boya + lambri + süpürgelik (tuğla içeriden görünmesin)
    def astar(x0, z0, x1, z1, h, nx, nz):
        ax = abs(x1 - x0) > abs(z1 - z0)
        L = abs(x1 - x0) if ax else abs(z1 - z0)
        cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
        d = T / 2 + 0.012
        sz = (L, h, 0.02) if ax else (0.02, h, L)
        box(c, DUVAR_U, (cx + nx * d, h / 2, cz + nz * d), sz)
        sw = (L, 1.2, 0.02) if ax else (0.02, 1.2, L)
        box(c, DUVAR_A, (cx + nx * (d + 0.01), 0.6, cz + nz * (d + 0.01)), sw)
        sk = (L, 0.12, 0.03) if ax else (0.03, 0.12, L)
        box(c, SUPURGELIK, (cx + nx * (d + 0.02), 0.06, cz + nz * (d + 0.02)), sk)
        cr = (L, 0.04, 0.035) if ax else (0.035, 0.04, L)
        box(c, CERCEVE, (cx + nx * (d + 0.02), 1.22, cz + nz * (d + 0.02)), cr)
    astar(-32, 48, 32, 48, H1, 0, -1)
    astar(-32, 18, -32, 48, H1, 1, 0)
    astar(32, 18, 32, 48, H1, -1, 0)
    astar(-32, 0, -32, 18, H1, 1, 0)
    astar(32, 0, 32, 18, H1, -1, 0)
    astar(-32, 0, -14, 0, H1, 0, 1)
    astar(14, 0, 32, 0, H1, 0, 1)
    astar(-14, 0, -10.85, 0, HL, 0, 1)
    astar(10.85, 0, 14, 0, HL, 0, 1)
    # iç duvarlar (kapı boşluklu)
    wall(c, (-14, 0.15), (-14, 18), 0, HL, [(9.0, 2.2, 3.0)])
    wall(c, (14, 0.15), (14, 18), 0, HL, [(9.0, 3.2, 3.2)])
    wall(c, (-21, 0.15), (-21, 18), 0, H1, [(12.0, 1.4, 2.4)])
    wall(c, (-32, 18), (-14, 18), 0, H1, [(-26.5, 1.6, 2.4), (-17.5, 1.6, 2.4)])
    wall(c, (14, 18), (32, 18), 0, H1, [(23.0, 2.4, 2.6)])
    wall(c, (-14, 18), (14, 18), 0, HL, [(0.0, 12.0, 4.2)])
    wall(c, (-32, 22), (32, 22), 0, H1, [(-22.0, 1.8, 2.5), (-4.0, 3.0, 2.8), (10.0, 1.6, 2.4), (24.0, 1.8, 2.5)])
    wall(c, (-12, 22), (-12, 47.85), 0, H1)
    wall(c, (4, 35), (4, 47.85), 0, H1)      # v0.93.0: salon ile terapi birleşti (z 22…35 arası duvar kalktı)
    wall(c, (16, 22), (16, 47.85), 0, H1)
    wall(c, (4, 35), (16, 35), 0, H1, [(10.0, 1.4, 2.4)])
    # v0.93.0: 4 küçük hücre (4×10) yerine 2 büyük hücre (8×13.85); salondan 4 kapı (her hücreye 2) korunur
    wall(c, (-12, 34), (4, 34), 0, H1, [(-10.0, 1.0, 2.2), (-6.0, 1.0, 2.2), (-2.0, 1.0, 2.2), (2.0, 1.0, 2.2)], wains=False)
    wall(c, (-4, 34), (-4, 47.85), 0, H1, wains=False)
    # iç tavan lambaları (gömme panel) — oda ızgarası
    def lamps(x0, x1, z0, z1, y, step=4.0):
        x = x0 + step / 2
        while x < x1:
            z = z0 + step / 2
            while z < z1:
                box(c, LAMBA, (x, y - 0.02, z), (1.2, 0.04, 0.6))
                box(c, METAL, (x, y - 0.005, z), (1.3, 0.02, 0.7))
                z += step
            x += step
    lamps(-31.5, -21, 0.5, 17.5, H1)
    lamps(-21, -14, 0.5, 17.5, H1)
    lamps(14.5, 31.5, 0.5, 17.5, H1)
    lamps(-31.5, 31.5, 18.5, 21.5, H1, 4.0)
    lamps(-31.5, -12.5, 22.5, 47.5, H1)
    lamps(-11.5, 3.5, 22.5, 37.5, H1)
    lamps(4.5, 15.5, 22.5, 47.5, H1)
    lamps(16.5, 31.5, 22.5, 47.5, H1)
    for x in (-10, -6, -2, 2):
        box(c, LAMBA, (x, H1 - 0.02, 43.0), (0.5, 0.04, 0.5))
    export(c, "hastane_kabuk")

# ----------------------------------------------------------------- yardımcı: eşya boyutu + yerleşim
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
    return [round(max(xs) - min(xs), 3), round(max(ys) - min(ys), 3), round(max(zs) - min(zs), 3),
            round((max(xs) + min(xs)) / 2, 3), round((max(ys) + min(ys)) / 2, 3), round((max(zs) + min(zs)) / 2, 3)]

def item(name, fn, solid=True):
    c = coll_new(name)
    fn(c)
    bb = bbox_of(c)
    SIZES[name] = bb + [1 if solid else 0]
    export(c, name)

def P(name, x, z, yaw=0.0, y=0.0):
    PLACE.append([name, round(x, 3), round(y, 3), round(z, 3), round(yaw, 4)])

HP = math.pi / 2

# ----------------------------------------------------------------- EŞYALAR (ön yüz −z)
def resepsiyon(c):
    # 6 m yay biçimli banko: ahşap gövde, mermer tezgâh, altın şerit, LED, arkada çalışma tezgâhı
    for k in range(13):
        a = math.radians(-60 + k * 10)
        x, z = math.sin(a) * 3.4, -math.cos(a) * 1.2 + 1.2
        box(c, AHS, (x, 0.55, z), (0.86, 1.1, 0.5), yaw=-a * 0.6, bevel=0.02)
        box(c, MERMER, (x, 1.14, z - 0.05), (0.9, 0.06, 0.66), yaw=-a * 0.6, bevel=0.01)
        box(c, ALTIN, (x, 0.95, z - 0.26), (0.88, 0.04, 0.01), yaw=-a * 0.6)
        box(c, LAMBA, (x, 0.08, z - 0.24), (0.86, 0.02, 0.02), yaw=-a * 0.6)
    box(c, ALTIN, (0, 0.6, -0.02), (1.6, 0.7, 0.04), bevel=0.02)       # amblem plakası
    cyl(c, SIYAH, (0, 0.6, -0.05), 0.24, 0.02, 24, axis='Z')
    box(c, AHS_A, (0, 0.75, 1.9), (5.2, 0.05, 0.7))
    for x in (-1.5, 0.5):
        box(c, SIYAH, (x, 1.0, 1.75), (0.55, 0.36, 0.03), pitch=-0.15)
        box(c, EKRAN, (x, 1.0, 1.735), (0.5, 0.31, 0.01), pitch=-0.15)
        box(c, METAL, (x, 0.82, 1.82), (0.08, 0.14, 0.06))
    for k in range(4):
        box(c, KITAP[k], (1.8 + k * 0.06, 0.88, 1.9), (0.04, 0.22, 0.28))
    box(c, M("dh_zil", (0.8, 0.7, 0.3), 0.2, 0.9), (0.9, 1.2, 0.15), (0.08, 0.04, 0.08))

def bekleme(c):
    box(c, METAL, (0, 0.18, 0.05), (1.9, 0.06, 0.06))
    for x in (-0.8, 0.8):
        box(c, METAL, (x, 0.1, 0.05), (0.06, 0.2, 0.5))
    for k in range(3):
        x = -0.62 + k * 0.62
        box(c, DOSEME, (x, 0.45, 0.0), (0.56, 0.1, 0.5), bevel=0.03)
        box(c, DOSEME, (x, 0.82, 0.24), (0.56, 0.62, 0.08), pitch=-0.12, bevel=0.03)
        box(c, METAL, (x, 0.3, 0.0), (0.06, 0.25, 0.06))
        if k < 2:
            box(c, METAL, (x + 0.31, 0.62, 0.0), (0.05, 0.04, 0.46))
            box(c, METAL, (x + 0.31, 0.5, 0.0), (0.04, 0.2, 0.04))

def cesme(c):
    lathe(c, MERMER, [(1.45, 0.0), (1.5, 0.08), (1.5, 0.5), (1.42, 0.58), (1.3, 0.58), (1.3, 0.2), (0.0, 0.2)], 40, None)
    cyl(c, SU, (0, 0.48, 0), 1.3, 0.02, 40)
    lathe(c, MERMER, [(0.25, 0.2), (0.18, 0.6), (0.14, 1.0), (0.6, 1.1), (0.65, 1.18), (0.12, 1.18), (0.1, 1.5), (0.32, 1.58), (0.34, 1.64), (0.06, 1.64), (0.05, 1.9), (0.0, 1.95)], 32, None)
    cyl(c, SU, (0, 1.16, 0), 0.6, 0.02, 32)
    cyl(c, SU, (0, 1.62, 0), 0.32, 0.02, 24)
    for k in range(8):
        a = k * math.pi / 4
        tube(c, SU, [(0, 1.92, 0), (math.cos(a) * 0.25, 1.98, math.sin(a) * 0.25), (math.cos(a) * 0.5, 1.4, math.sin(a) * 0.5)], 0.012, 0)
    for k in range(12):
        a = k * math.pi / 6
        blob(c, ALTIN, (math.cos(a) * 1.48, 0.62, math.sin(a) * 1.48), (0.05, 0.05, 0.05), (0, 0, 0), 1)

def avize(c):
    # 3 kademeli kristal avize (lobi tavanından sarkar), köken = asma noktası (tavan)
    cyl(c, ALTIN, (0, -0.6, 0), 0.03, 1.2, 8)
    for (y, r, n) in ((-1.3, 1.4, 24), (-1.75, 1.0, 18), (-2.15, 0.55, 12)):
        lathe(c, ALTIN, [(r, y - 0.04), (r + 0.06, y), (r, y + 0.04)], 40, None)
        for k in range(n):
            a = 2 * math.pi * k / n
            x, z = math.cos(a) * r, math.sin(a) * r
            cyl(c, KRISTAL, (x, y + 0.12, z), 0.035, 0.2, 6)
            blob(c, KRISTAL, (x, y - 0.18, z), (0.035, 0.08, 0.035), (0, 0, 0), 1)
            if k % 2 == 0:
                tube(c, ALTIN, [(0, -0.9, 0), (x * 0.5, y + 0.3, z * 0.5), (x, y, z)], 0.012, 0)
    blob(c, KRISTAL, (0, -2.5, 0), (0.12, 0.25, 0.12), (0, 0, 0), 2)

def saksi(c):
    lathe(c, SAKSI, [(0.32, 0.0), (0.38, 0.05), (0.42, 0.6), (0.46, 0.7), (0.0, 0.7)], 20)
    cyl(c, TOPRAK, (0, 0.66, 0), 0.4, 0.04, 20)
    cyl(c, AHS, (0, 1.2, 0), 0.05, 1.1, 8)
    for k in range(11):
        a = k * 2.4
        L = random.uniform(0.7, 1.0)
        d = Vector((math.cos(a), random.uniform(0.2, 0.8), math.sin(a)))
        tip = Vector((0, 1.7, 0)) + d.normalized() * L
        mid = Vector((0, 1.7, 0)) + d.normalized() * L * 0.5 + Vector((0, 0.12, 0))
        tube(c, YAPRAK if k % 2 else YAPRAK2, [(0, 1.7, 0), tuple(mid), tuple(tip - Vector((0, 0.25, 0)))], 0.05, 0)
        blob(c, YAPRAK2, tuple(mid), (0.16, 0.03, 0.08), (0, a, 0.2), 1)

def yatak(c):
    # hasta yatağı: krom çerçeve, başlık/ayaklık, katlanır yan korkuluk, şilte, çarşaf, battaniye, yastık; köken orta, ayak +z
    for x in (-0.46, 0.46):
        for z in (-0.95, 0.95):
            cyl(c, KROM, (x, 0.3, z), 0.022, 0.5, 8)
            blob(c, SIYAH, (x, 0.05, z), (0.04, 0.04, 0.04), (0, 0, 0), 1)
    box(c, KROM, (0, 0.52, 0), (0.95, 0.05, 2.0))
    box(c, CARSAF, (0, 0.62, 0), (0.9, 0.16, 1.95), bevel=0.04)
    box(c, BATTANIYE, (0, 0.71, 0.35), (0.96, 0.06, 1.2), bevel=0.03)
    box(c, CARSAF, (0, 0.735, -0.26), (0.96, 0.04, 0.12), bevel=0.02)
    box(c, CARSAF, (0, 0.78, -0.78), (0.6, 0.12, 0.34), bevel=0.05)
    for (z, h) in ((-1.0, 1.15), (1.0, 0.85)):
        box(c, KROM, (0, h - 0.06, z), (1.0, 0.05, 0.05))
        for x in (-0.46, 0.46):
            cyl(c, KROM, (x, h / 2 + 0.1, z), 0.025, h - 0.15, 8)
        box(c, DOSEME, (0, h - 0.3, z), (0.86, 0.4, 0.03), bevel=0.01)
    for s in (-1, 1):
        box(c, KROM, (s * 0.5, 0.88, -0.3), (0.02, 0.02, 0.9))
        box(c, KROM, (s * 0.5, 0.76, -0.3), (0.02, 0.02, 0.9))
        for z in (-0.7, 0.1):
            box(c, KROM, (s * 0.5, 0.8, z), (0.02, 0.16, 0.02))
    box(c, SIYAH, (0, 0.95, 1.02), (0.2, 0.24, 0.02))          # hasta kartı panosu
    box(c, CARSAF, (0, 0.95, 1.035), (0.17, 0.2, 0.005))

def komodin(c):
    box(c, CARSAF, (0, 0.38, 0), (0.48, 0.72, 0.46), bevel=0.02)
    box(c, METAL, (0, 0.75, 0), (0.52, 0.03, 0.5))
    box(c, DOSEME, (0, 0.55, -0.235), (0.44, 0.2, 0.01))
    box(c, METAL, (0, 0.55, -0.245), (0.12, 0.02, 0.02))
    cyl(c, SU, (0.12, 0.85, 0.05), 0.035, 0.16, 10)
    box(c, KITAP[2], (-0.1, 0.79, 0.02), (0.15, 0.04, 0.2))

def serum(c):
    for k in range(5):
        a = k * 2 * math.pi / 5
        box(c, KROM, (math.cos(a) * 0.18, 0.05, math.sin(a) * 0.18), (0.36, 0.025, 0.025), yaw=-a)
        blob(c, SIYAH, (math.cos(a) * 0.34, 0.03, math.sin(a) * 0.34), (0.03, 0.03, 0.03), (0, 0, 0), 1)
    cyl(c, KROM, (0, 1.0, 0), 0.015, 1.9, 8)
    box(c, KROM, (0, 1.93, 0), (0.4, 0.015, 0.015))
    box(c, M("dh_serum", (0.85, 0.9, 0.95), 0.1, alpha=0.6), (0.15, 1.75, 0), (0.1, 0.2, 0.04))
    tube(c, M("dh_hortum", (0.9, 0.92, 0.95), 0.2, alpha=0.7), [(0.15, 1.65, 0), (0.1, 1.2, 0.05), (0.2, 0.9, 0.15)], 0.004, 0)

def dolap(c):
    box(c, M("dh_dolap", (0.55, 0.68, 0.72), 0.5, 0.4), (0, 0.95, 0), (0.6, 1.9, 0.5), bevel=0.01)
    box(c, SIYAH, (0, 0.95, -0.252), (0.01, 1.86, 0.004))
    for s in (-1, 1):
        box(c, KROM, (s * 0.05, 1.05, -0.26), (0.02, 0.15, 0.02))
        for k in range(4):
            box(c, SIYAH, (s * 0.15, 1.7 + k * 0.04, -0.252), (0.2, 0.012, 0.004))

def yemek_masasi(c):
    box(c, M("dh_masa_ust", (0.9, 0.88, 0.82), 0.3), (0, 0.74, 0), (1.6, 0.04, 0.9), bevel=0.02)
    box(c, METAL, (0, 0.37, 0), (0.08, 0.72, 0.08))
    box(c, METAL, (0, 0.02, 0), (0.9, 0.04, 0.5))
    for (x, z) in ((-0.5, -0.75), (0.5, -0.75), (-0.5, 0.75), (0.5, 0.75)):
        cyl(c, DOSEME, (x, 0.45, z), 0.2, 0.06, 16)
        cyl(c, METAL, (x, 0.22, z), 0.03, 0.44, 8)
        cyl(c, METAL, (x, 0.01, z), 0.18, 0.02, 12)
    for (x, z) in ((-0.4, -0.25), (0.4, 0.25)):
        box(c, M("dh_tepsi", (0.75, 0.55, 0.3), 0.5), (x, 0.77, z), (0.42, 0.02, 0.32))
        cyl(c, CARSAF, (x, 0.79, z), 0.1, 0.02, 16)

def tezgah(c):
    box(c, METAL, (0, 0.45, 0), (3.0, 0.9, 0.8), bevel=0.01)
    box(c, KROM, (0, 0.92, 0), (3.1, 0.04, 0.86))
    for k in range(4):
        x = -1.1 + k * 0.73
        box(c, KROM, (x, 0.9, 0.05), (0.6, 0.04, 0.4))
        box(c, [M("dh_yemek1", (0.85, 0.6, 0.2), 0.6), M("dh_yemek2", (0.7, 0.25, 0.12), 0.6), M("dh_yemek3", (0.9, 0.88, 0.7), 0.6), M("dh_yemek4", (0.3, 0.5, 0.2), 0.6)][k], (x, 0.93, 0.05), (0.55, 0.03, 0.35))
    box(c, M("dh_cam_tezgah", (0.85, 0.92, 0.95), 0.05, alpha=0.35), (0, 1.25, -0.3), (3.0, 0.5, 0.02), pitch=0.25)
    for x in (-1.45, 1.45):
        box(c, KROM, (x, 1.15, -0.2), (0.03, 0.5, 0.03))
    box(c, METAL, (0, 0.85, -0.55), (3.0, 0.03, 0.3))             # tepsi kızağı
    for k in range(6):
        box(c, M("dh_tepsi", (0.75, 0.55, 0.3), 0.5), (1.6 + 0.0, 0.95 + k * 0.025, 0.4) if False else (-1.3, 0.97 + k * 0.022, -0.55), (0.42, 0.015, 0.3))

def terapi_koltugu(c):
    # şezlong: kıvrık oturma, yastıklı sırt, ahşap ayak
    for k in range(9):
        t = k / 8.0
        z = -0.9 + t * 1.8
        y = 0.42 + (0.25 * (1 - t) ** 3 if t < 0.5 else 0.0) + (0.35 * ((t - 0.75) / 0.25) ** 2 if t > 0.75 else 0.0)
        box(c, DERI, (0, y, z), (0.72, 0.14, 0.24), pitch=0.0, bevel=0.05)
    box(c, DERI, (0, 0.62, -0.85), (0.74, 0.3, 0.2), bevel=0.06)
    for x in (-0.3, 0.3):
        for z in (-0.8, 0.8):
            cyl(c, AHS, (x, 0.18, z), 0.03, 0.36, 8, r2=0.02)
    for k in range(5):
        blob(c, ALTIN, (-0.36, 0.5, -0.6 + k * 0.3), (0.012, 0.012, 0.012), (0, 0, 0), 1)

def berjer(c):
    box(c, KADIFE, (0, 0.45, 0), (0.8, 0.18, 0.7), bevel=0.06)
    box(c, KADIFE, (0, 0.85, 0.32), (0.8, 0.75, 0.16), pitch=-0.1, bevel=0.06)
    for s in (-1, 1):
        box(c, KADIFE, (s * 0.38, 0.62, 0.02), (0.14, 0.3, 0.7), bevel=0.05)
        blob(c, KADIFE, (s * 0.38, 0.78, -0.3), (0.08, 0.06, 0.08), (0, 0, 0), 1)
    for (x, z) in ((-0.33, -0.28), (0.33, -0.28), (-0.33, 0.3), (0.33, 0.3)):
        cyl(c, AHS, (x, 0.17, z), 0.03, 0.34, 8, r2=0.02)
    for k in range(3):
        blob(c, ALTIN, (-0.2 + k * 0.2, 0.95, 0.24), (0.012, 0.012, 0.012), (0, 0, 0), 1)

def kanepe(c):
    box(c, KADIFE, (0, 0.42, 0), (2.1, 0.2, 0.8), bevel=0.06)
    box(c, KADIFE, (0, 0.8, 0.34), (2.1, 0.6, 0.16), pitch=-0.12, bevel=0.06)
    for s in (-1, 1):
        box(c, KADIFE, (s * 1.0, 0.6, 0.0), (0.16, 0.36, 0.82), bevel=0.06)
    for k in range(3):
        box(c, KADIFE, (-0.66 + k * 0.66, 0.56, -0.02), (0.62, 0.1, 0.68), bevel=0.05)
    for (x, z) in ((-0.95, -0.3), (0.95, -0.3), (-0.95, 0.3), (0.95, 0.3)):
        cyl(c, AHS, (x, 0.12, z), 0.03, 0.24, 8)

def masa_ofis(c):
    box(c, AHS, (0, 0.76, 0), (1.8, 0.05, 0.85), bevel=0.02)
    for s in (-1, 1):
        box(c, AHS, (s * 0.7, 0.37, 0.02), (0.4, 0.74, 0.78), bevel=0.01)
        for k in range(3):
            box(c, AHS_A, (s * 0.7, 0.18 + k * 0.22, -0.385), (0.36, 0.18, 0.01))
            box(c, ALTIN, (s * 0.7, 0.2 + k * 0.22, -0.395), (0.08, 0.015, 0.015))
    box(c, AHS, (0, 0.5, 0.35), (1.0, 0.45, 0.03))
    box(c, M("dh_deri_ust", (0.15, 0.3, 0.2), 0.5), (0, 0.79, 0.05), (0.9, 0.01, 0.5))
    box(c, SIYAH, (0.35, 1.05, 0.25), (0.55, 0.34, 0.03))
    box(c, EKRAN, (0.35, 1.05, 0.234), (0.5, 0.29, 0.01))
    box(c, METAL, (0.35, 0.84, 0.28), (0.06, 0.1, 0.06))
    cyl(c, ALTIN, (-0.6, 0.8, 0.2), 0.07, 0.03, 12)
    cyl(c, ALTIN, (-0.6, 0.98, 0.2), 0.012, 0.36, 6)
    lathe(c, M("dh_abajur", (0.2, 0.45, 0.25), 0.3, emit=0.3), [(0.14, 1.12), (0.1, 1.24), (0.0, 1.25)], 16)
    for k in range(3):
        box(c, CARSAF, (-0.15 + k * 0.03, 0.795 + k * 0.006, -0.05), (0.21, 0.004, 0.297), yaw=k * 0.15)
    box(c, M("dh_isimlik", (0.85, 0.66, 0.25), 0.3, 0.8), (0, 0.83, -0.3), (0.4, 0.07, 0.06), pitch=-0.4)

def ofis_koltugu(c):
    for k in range(5):
        a = k * 2 * math.pi / 5
        box(c, KROM, (math.cos(a) * 0.17, 0.06, math.sin(a) * 0.17), (0.34, 0.03, 0.04), yaw=-a)
    cyl(c, KROM, (0, 0.28, 0), 0.03, 0.4, 8)
    box(c, DERI, (0, 0.5, 0), (0.56, 0.12, 0.54), bevel=0.05)
    box(c, DERI, (0, 0.98, 0.27), (0.54, 0.85, 0.12), pitch=-0.08, bevel=0.06)
    for s in (-1, 1):
        box(c, DERI, (s * 0.3, 0.7, 0.0), (0.06, 0.05, 0.42), bevel=0.02)
        box(c, KROM, (s * 0.3, 0.6, 0.05), (0.03, 0.2, 0.03))

def kitaplik(c):
    box(c, AHS, (0, 1.1, 0.0), (1.6, 2.2, 0.38))
    box(c, AHS_A, (0, 1.05, -0.19), (1.52, 2.0, 0.005))
    for k in range(5):
        y = 0.1 + k * 0.44
        box(c, AHS, (0, y, -0.02), (1.52, 0.03, 0.36))
        x = -0.72
        while x < 0.68:
            w = random.uniform(0.03, 0.06)
            h = random.uniform(0.24, 0.36)
            if random.random() < 0.08:
                x += 0.1
                continue
            box(c, random.choice(KITAP), (x + w / 2, y + 0.015 + h / 2, -0.04), (w, h, random.uniform(0.2, 0.26)), roll=random.uniform(-0.04, 0.04))
            x += w + 0.003
    box(c, AHS, (0, 2.22, 0.0), (1.66, 0.06, 0.42))

def yastikli_panel(c):
    # 1 × 2.6 m kapitone duvar paneli: dikiş hatları + düğmeli şişkinlikler
    nx, ny = 3, 7
    w, h = 1.0, 2.6
    for i in range(nx):
        for j in range(ny):
            x = -w / 2 + (i + 0.5) * w / nx
            y = (j + 0.5) * h / ny
            blob(c, YASTIK, (x, y, 0.06), (w / nx * 0.55, h / ny * 0.56, 0.06), (0, 0, 0), 1)
    box(c, YASTIK_D, (0, h / 2, 0.02), (w, h, 0.04))

def yer_yatagi(c):
    box(c, YASTIK, (0, 0.12, 0), (0.95, 0.24, 2.0), bevel=0.08)
    for k in range(6):
        box(c, YASTIK_D, (0, 0.245, -0.85 + k * 0.34), (0.9, 0.006, 0.01))

def hucre_kapisi(c):
    # ağır çelik hücre kapısı (açık, duvara dönük), gözetleme penceresi + yemek kapağı; menteşe kökende
    box(c, METAL, (0.5, 1.1, 0), (1.0, 2.2, 0.07), bevel=0.01)
    box(c, CAM_D, (0.5, 1.6, -0.04), (0.25, 0.3, 0.01))
    box(c, SIYAH, (0.5, 0.95, -0.04), (0.4, 0.15, 0.01))
    box(c, KROM, (0.9, 1.05, -0.05), (0.04, 0.2, 0.04))
    for y in (0.3, 1.9):
        cyl(c, KROM, (0.0, y, 0), 0.03, 0.15, 8)

def pinpon(c):
    box(c, M("dh_pinpon", (0.05, 0.25, 0.45), 0.4), (0, 0.76, 0), (1.52, 0.04, 2.74))
    box(c, CARSAF, (0, 0.781, 0), (1.52, 0.003, 0.02))
    box(c, CARSAF, (0, 0.781, 0), (0.02, 0.003, 2.74))
    box(c, CARSAF, (0, 0.85, 0), (1.7, 0.15, 0.01))
    for (x, z) in ((-0.6, -1.2), (0.6, -1.2), (-0.6, 1.2), (0.6, 1.2)):
        box(c, SIYAH, (x, 0.37, z), (0.05, 0.74, 0.05))
    for z in (-1.1, 1.1):
        box(c, M("dh_raket", (0.75, 0.1, 0.1), 0.5), (0.3, 0.8, z), (0.15, 0.015, 0.16))
    blob(c, CARSAF, (0.0, 0.8, 0.6), (0.02, 0.02, 0.02), (0, 0, 0), 1)

def satranc(c):
    cyl(c, AHS, (0, 0.72, 0), 0.4, 0.04, 24)
    cyl(c, AHS, (0, 0.36, 0), 0.05, 0.7, 10)
    cyl(c, AHS, (0, 0.02, 0), 0.25, 0.04, 16)
    for i in range(8):
        for j in range(8):
            box(c, CARSAF if (i + j) % 2 == 0 else SIYAH, (-0.21 + i * 0.06, 0.745, -0.21 + j * 0.06), (0.06, 0.005, 0.06))
    for i in range(8):
        for side, mat in ((-1, CARSAF), (1, SIYAH)):
            cyl(c, mat, (-0.21 + i * 0.06, 0.765, side * 0.15), 0.015, 0.035, 8)
            cyl(c, mat, (-0.21 + i * 0.06, 0.775, side * 0.21), 0.019, 0.055 + (0.02 if i in (3, 4) else 0), 8)
    for side in (-1, 1):
        box(c, AHS, (0, 0.45, side * 0.65), (0.42, 0.05, 0.42))
        box(c, AHS, (0, 0.8, side * 0.84), (0.42, 0.6, 0.05))
        for (x, z) in ((-0.18, -0.18), (0.18, -0.18), (-0.18, 0.18), (0.18, 0.18)):
            box(c, AHS, (x, 0.22, side * 0.65 + z), (0.04, 0.44, 0.04))

def piyano(c):
    box(c, SIYAH, (0, 0.65, 0.15), (1.5, 1.3, 0.55), bevel=0.02)
    box(c, SIYAH, (0, 0.72, -0.25), (1.5, 0.1, 0.35))
    box(c, CARSAF, (0, 0.78, -0.3), (1.36, 0.02, 0.2))
    for k in range(36):
        if k % 7 in (0, 3):
            continue
        box(c, SIYAH, (-0.66 + k * 0.038, 0.8, -0.26), (0.02, 0.025, 0.11))
    for x in (-0.68, 0.68):
        box(c, SIYAH, (x, 0.36, -0.3), (0.06, 0.72, 0.06))
    cyl(c, ALTIN, (-0.4, 1.32, 0.1), 0.05, 0.12, 8)
    box(c, CARSAF, (0, 1.0, -0.12), (0.5, 0.3, 0.02), pitch=0.3)
    box(c, SIYAH, (0, 0.47, -0.75), (0.9, 0.06, 0.35), bevel=0.02)
    for (x, z) in ((-0.4, -0.88), (0.4, -0.88), (-0.4, -0.62), (0.4, -0.62)):
        box(c, SIYAH, (x, 0.22, z), (0.04, 0.44, 0.04))

def tv(c):
    box(c, AHS, (0, 0.3, 0), (1.8, 0.6, 0.45), bevel=0.01)
    for x in (-0.45, 0.45):
        box(c, AHS_A, (x, 0.3, -0.226), (0.86, 0.52, 0.01))
    box(c, SIYAH, (0, 1.12, 0.08), (1.4, 0.82, 0.05))
    box(c, EKRAN, (0, 1.12, 0.053), (1.34, 0.76, 0.01))
    box(c, SIYAH, (0, 0.65, 0.08), (0.3, 0.1, 0.2))

def tablo(c, k):
    box(c, ALTIN, (0, 0, 0), (1.2, 0.9, 0.06), bevel=0.02)
    box(c, TABLO[k % 5], (0, 0, -0.033), (1.04, 0.74, 0.01))
    for j in range(4):
        blob(c, TABLO[(k + j + 1) % 5], (random.uniform(-0.4, 0.4), random.uniform(-0.25, 0.25), -0.04), (random.uniform(0.08, 0.2), random.uniform(0.06, 0.15), 0.008), (0, 0, random.uniform(0, 3)), 1)

def tablo_kurucu(c):
    # lobide kurucu portresi çerçevesi (resim oyunda ad etiketiyle); büyük oymalı altın çerçeve
    box(c, ALTIN, (0, 0, 0), (2.6, 3.2, 0.12), bevel=0.04)
    for (x, y, sx, sy) in ((0, 1.55, 2.7, 0.18), (0, -1.55, 2.7, 0.18), (-1.25, 0, 0.18, 3.3), (1.25, 0, 0.18, 3.3)):
        box(c, ALTIN, (x, y, -0.04), (sx, sy, 0.1), bevel=0.03)
    box(c, M("dh_portre_fon", (0.12, 0.1, 0.14), 0.6), (0, 0, -0.065), (2.2, 2.8, 0.01))
    # stilize portre: siyah saçlı kadın silueti (yüz, saç, omuzlar)
    blob(c, M("dh_portre_ten", (0.9, 0.75, 0.62), 0.6), (0, 0.45, -0.075), (0.36, 0.48, 0.01), (0, 0, 0), 2)
    blob(c, SIYAH, (0, 0.62, -0.072), (0.52, 0.55, 0.01), (0, 0, 0), 2)
    blob(c, SIYAH, (-0.35, -0.05, -0.072), (0.22, 0.6, 0.01), (0, 0, 0.1), 2)
    blob(c, SIYAH, (0.35, -0.05, -0.072), (0.22, 0.6, 0.01), (0, 0, -0.1), 2)
    blob(c, M("dh_portre_ten", (0.9, 0.75, 0.62), 0.6), (0, 0.35, -0.079), (0.3, 0.38, 0.01), (0, 0, 0), 2)
    blob(c, M("dh_portre_kiyafet", (0.75, 0.08, 0.12), 0.5), (0, -0.85, -0.075), (0.8, 0.45, 0.01), (0, 0, 0), 2)
    blob(c, M("dh_portre_dudak", (0.75, 0.1, 0.15), 0.4), (0, 0.18, -0.085), (0.07, 0.025, 0.004), (0, 0, 0), 1)
    for s in (-1, 1):
        blob(c, SIYAH, (s * 0.11, 0.42, -0.085), (0.05, 0.022, 0.004), (0, 0, 0), 1)
    box(c, ALTIN, (0, -1.75, -0.02), (1.0, 0.16, 0.04))

def hemsire(c):
    box(c, M("dh_beyaz_banko", (0.95, 0.95, 0.94), 0.4), (0, 0.55, 0), (3.0, 1.1, 0.6), bevel=0.02)
    box(c, M("dh_beyaz_banko", (0.95, 0.95, 0.94), 0.4), (1.2, 0.55, 0.9), (0.6, 1.1, 1.8), bevel=0.02)
    box(c, DUVAR_A, (0, 0.55, -0.305), (2.9, 0.9, 0.01))
    box(c, MERMER, (0, 1.12, 0), (3.1, 0.04, 0.7))
    box(c, MERMER, (1.2, 1.12, 0.9), (0.7, 0.04, 1.9))
    box(c, AHS_A, (0, 0.75, 0.55), (2.6, 0.04, 0.5))
    box(c, SIYAH, (-0.6, 1.0, 0.55), (0.5, 0.33, 0.03), pitch=-0.15)
    box(c, EKRAN, (-0.6, 1.0, 0.535), (0.45, 0.28, 0.01), pitch=-0.15)
    for k in range(6):
        box(c, KITAP[k], (0.2 + k * 0.08, 0.86, 0.6), (0.06, 0.22, 0.3))
    box(c, M("dh_kirmizi_hac", (0.85, 0.1, 0.1), 0.5), (0, 0.6, -0.315), (0.3, 0.08, 0.01))
    box(c, M("dh_kirmizi_hac", (0.85, 0.1, 0.1), 0.5), (0, 0.6, -0.315), (0.08, 0.3, 0.01))

def ilac_dolabi(c):
    box(c, CARSAF, (0, 1.0, 0), (1.0, 2.0, 0.42))
    box(c, M("dh_cam_dolap", (0.8, 0.9, 0.95), 0.05, alpha=0.35), (0, 1.25, -0.215), (0.94, 1.4, 0.01))
    for k in range(4):
        y = 0.6 + k * 0.38
        box(c, METAL, (0, y, -0.02), (0.94, 0.02, 0.38))
        for j in range(8):
            mat = [M("dh_ilac1", (0.9, 0.9, 0.85), 0.4), M("dh_ilac2", (0.55, 0.3, 0.15), 0.3), M("dh_ilac3", (0.3, 0.5, 0.75), 0.4)][(j + k) % 3]
            cyl(c, mat, (-0.38 + j * 0.11, y + 0.09, -0.05), 0.035, 0.16, 10)
    box(c, CARSAF, (0, 0.28, -0.212), (0.94, 0.5, 0.01))
    box(c, KROM, (0.35, 1.25, -0.23), (0.02, 0.2, 0.02))
    box(c, M("dh_kirmizi_hac", (0.85, 0.1, 0.1), 0.5), (0, 2.08, -0.15), (0.3, 0.12, 0.02))

def tekerlekli(c):
    for s in (-1, 1):
        lathe(c, SIYAH, [(0.3, -0.02), (0.31, 0.0), (0.3, 0.02)], 24, None, 1, 1, (0, 0, 0)) if False else None
        cyl(c, SIYAH, (s * 0.3, 0.3, 0.05), 0.3, 0.035, 24, axis='X')
        cyl(c, KROM, (s * 0.32, 0.3, 0.05), 0.26, 0.01, 24, axis='X')
        cyl(c, SIYAH, (s * 0.22, 0.07, -0.3), 0.07, 0.03, 12, axis='X')
        box(c, KROM, (s * 0.25, 0.55, 0.0), (0.03, 0.03, 0.55))
        box(c, KROM, (s * 0.25, 0.75, 0.28), (0.03, 0.55, 0.03))
        box(c, KROM, (s * 0.25, 0.98, 0.36), (0.03, 0.03, 0.18))
    box(c, DOSEME, (0, 0.5, 0.0), (0.46, 0.04, 0.44))
    box(c, DOSEME, (0, 0.78, 0.25), (0.46, 0.45, 0.03))
    box(c, KROM, (0, 0.12, -0.4), (0.3, 0.02, 0.12))

def muayene(c):
    box(c, M("dh_muayene", (0.2, 0.45, 0.5), 0.5), (0, 0.72, 0), (0.7, 0.12, 1.9), bevel=0.04)
    box(c, M("dh_muayene", (0.2, 0.45, 0.5), 0.5), (0, 0.85, -0.75), (0.7, 0.12, 0.5), pitch=0.35, bevel=0.04)
    box(c, CARSAF, (0, 0.79, 0.15), (0.6, 0.01, 1.4))
    for (x, z) in ((-0.3, -0.85), (0.3, -0.85), (-0.3, 0.85), (0.3, 0.85)):
        box(c, KROM, (x, 0.33, z), (0.05, 0.66, 0.05))
    box(c, KROM, (0, 0.15, 0), (0.6, 0.03, 1.7))

def paravan(c):
    for k in range(3):
        x = -0.7 + k * 0.7
        box(c, KROM, (x, 0.95, 0), (0.7, 0.03, 0.03))
        box(c, M("dh_paravan", (0.75, 0.88, 0.85), 0.9), (x, 1.05, 0), (0.66, 1.3, 0.01))
        for s in (-1, 1):
            box(c, KROM, (x + s * 0.34, 0.9, 0), (0.025, 1.8, 0.025))
            blob(c, SIYAH, (x + s * 0.34, 0.03, 0), (0.03, 0.03, 0.03), (0, 0, 0), 1)

def bank(c):
    # koridor bankı (dökme ayak, ahşap çıta)
    for x in (-0.75, 0.75):
        box(c, DOKUM, (x, 0.22, 0.0), (0.06, 0.44, 0.45))
        box(c, DOKUM, (x, 0.65, 0.2), (0.06, 0.5, 0.05), pitch=-0.15)
    for k in range(4):
        box(c, AHS_A, (0, 0.46, -0.16 + k * 0.1), (1.7, 0.035, 0.07))
    for k in range(3):
        box(c, AHS_A, (0, 0.6 + k * 0.13, 0.22 + k * 0.02), (1.7, 0.08, 0.03), pitch=-0.15)

def perde(c):
    # yatak arası mahremiyet perdesi: tavan rayı + dalgalı kumaş (yarı açık)
    box(c, KROM, (0, 2.45, 0), (0.03, 0.03, 2.2))
    for k in range(2):
        cyl(c, KROM, (0, 1.95 + 0.0, -1.0 + k * 2.0), 0.012, 1.0, 6) if False else None
    n = 14
    for k in range(n):
        z = -1.05 + k * 0.08
        box(c, M("dh_perde", (0.55, 0.75, 0.78), 0.9), (0.025 * math.sin(k * 1.4), 1.3, z), (0.02, 2.1, 0.085), yaw=0.5 * math.sin(k * 1.4))
    cyl(c, KROM, (0, 3.6, 0), 0.012, 2.3, 6)

def hali(c, mat_a, mat_b):
    # v0.87.3: titremesin diye üst üste ince katman yok — taban + üstüne oturan, birbirine binmeyen desen parçaları (≥6 mm)
    box(c, mat_a, (0, 0.01, 0), (3.0, 0.02, 2.0))
    for sz in (-1, 1):
        box(c, mat_b, (0, 0.023, sz * 0.82), (2.76, 0.006, 0.12))
    for sx in (-1, 1):
        box(c, mat_b, (sx * 1.32, 0.023, 0), (0.12, 0.006, 1.52))
    lathe(c, ALTIN, [(0.42, 0.026), (0.5, 0.026)], 32, None, 1, 1, (0, 0, 0))
    cyl(c, mat_b, (0, 0.023, 0), 0.4, 0.006, 32)
    for sx in (-1, 1):
        for k in range(12):
            box(c, CARSAF, (sx * 1.53, 0.004, -0.9 + k * 0.165), (0.06, 0.006, 0.02))

def duvar_saati(c):
    cyl(c, SIYAH, (0, 0, 0), 0.22, 0.05, 32, axis='Z')
    cyl(c, SAAT, (0, 0, -0.027), 0.2, 0.005, 32, axis='Z')
    for h in range(12):
        a = h * math.pi / 6
        box(c, SIYAH, (math.sin(a) * 0.17, math.cos(a) * 0.17, -0.031), (0.012, 0.03, 0.003), roll=-a)
    box(c, SIYAH, (0.03, 0.06, -0.034), (0.012, 0.13, 0.003), roll=-0.5)
    box(c, SIYAH, (0.05, -0.02, -0.036), (0.1, 0.01, 0.003), roll=0.4)

def hastane_kapi(c):
    # v0.87: kolonsuz tatlı giriş kemeri (22 m açıklık): iki yuvarlak çiçek saksısından yükselen basık nane yeşili
    # boru kemer, kıvrımlı süsler, ortada zincirle asılı pembe tabela (yazı oyunda), renkli flama dizisi, fenerler
    for s_ in (-1, 1):
        x = s_ * 11.5
        lathe(c, TAS, [(1.1, 0.0), (1.2, 0.15), (1.15, 0.9), (1.25, 1.0), (1.0, 1.0)], 28, None, 1, 1, (x, 0, 0))
        cyl(c, TOPRAK, (x, 0.95, 0), 1.0, 0.06, 28)
        for k in range(14):
            a = k * 2.4
            r = 0.75 * math.sqrt((k + 0.5) / 14)
            blob(c, YAPRAK2 if k % 2 else YAPRAK, (x + math.cos(a) * r, 1.15, math.sin(a) * r), (0.3, 0.22, 0.3), (0, a, 0), 1)
            blob(c, CICEK[k % 5], (x + math.cos(a) * r * 1.1, 1.38, math.sin(a) * r * 1.1), (0.09, 0.09, 0.09), (0, 0, 0), 1)
    pts = []
    for k in range(25):
        t = k / 24.0
        a = math.pi * t
        pts.append((-math.cos(a) * 11.5, 1.0 + math.sin(a) * 5.2, 0.0))
    tube(c, TAS_K, pts, 0.16, 2)
    pts2 = [(p_[0] * 0.92, 1.0 + (p_[1] - 1.0) * 0.86, 0.0) for p_ in pts]
    tube(c, TAS, pts2, 0.07, 1)
    for k in range(1, 24, 2):
        a = math.pi * k / 24
        x0, y0 = -math.cos(a) * 11.5, 1.0 + math.sin(a) * 5.2
        x1, y1 = -math.cos(a) * 10.58, 1.0 + math.sin(a) * 4.47
        tube(c, TAS, [(x0, y0, 0), ((x0 + x1) / 2 + 0.15, (y0 + y1) / 2, 0.05), (x1, y1, 0)], 0.035, 0)
    # flama dizisi (renkli üçgenler)
    for k in range(1, 22):
        t = k / 22.0
        a = math.pi * t
        x, y = -math.cos(a) * 11.0, 1.0 + math.sin(a) * 4.6 - 0.25
        vs = [G(x - 0.22, y, 0.02), G(x + 0.22, y, 0.02), G(x, y - 0.45, 0.02)]
        _obj(c, vs, [(0, 1, 2)], CICEK[k % 5])
    # asılı tabela
    for s_ in (-1, 1):
        tube(c, ALTIN, [(s_ * 2.6, 6.15, 0), (s_ * 2.6, 5.4, 0)], 0.025, 0)
    box(c, PEMBE, (0, 4.85, 0), (6.4, 1.2, 0.12), bevel=0.25)
    box(c, TAS, (0, 4.85, 0), (6.7, 1.45, 0.08), bevel=0.3)
    for s_ in (-1, 1):
        blob(c, ALTIN, (s_ * 3.6, 4.85, 0), (0.18, 0.18, 0.1), (0, 0, 0), 1)
    # fenerler (kemer ayaklarında)
    for s_ in (-1, 1):
        x = s_ * 10.6
        tube(c, TAS_K, [(s_ * 11.4, 2.6, 0), (x, 2.7, 0), (x, 2.5, 0)], 0.03, 0)
        box(c, TAS_K, (x, 2.32, 0), (0.28, 0.06, 0.28))
        box(c, LAMBA, (x, 2.12, 0), (0.2, 0.34, 0.2))
        box(c, TAS_K, (x, 1.93, 0), (0.26, 0.05, 0.26))

TABELA = M("dh_tabela", (0.02, 0.09, 0.06), 0.4)
def tabela_duvar(c):
    """kapı üstü duvar tabelası (ön yüz −z): koyu yeşil pano, altın çerçeve, vida başları, sol uçta kalp"""
    box(c, TABELA, (0, 0, -0.025), (1.9, 0.44, 0.05), bevel=0.04)
    for (x, y, sx, sy) in ((0, 0.2, 1.86, 0.025), (0, -0.2, 1.86, 0.025), (-0.92, 0, 0.025, 0.42), (0.92, 0, 0.025, 0.42)):
        box(c, ALTIN, (x, y, -0.052), (sx, sy, 0.008))
    for x in (-0.86, 0.86):
        blob(c, ALTIN, (x, 0.0, -0.056), (0.014, 0.014, 0.006), (0, 0, 0), 1)
    # v0.88: sol uçtaki kalp kaldırıldı — yazıya çarpıyordu; pano artık yazıya göre Godot'da genişletiliyor

def tabela_asili(c):
    """tavandan asılı çift yüzlü yön tabelası (köken tavan): zincirler + pano (yüzler ±z)"""
    for x in (-1.1, 1.1):
        for k in range(8):
            blob(c, ALTIN, (x, -0.06 - k * 0.1, 0), (0.02, 0.05, 0.012), (0, k * 1.57, 0), 1)
        box(c, ALTIN, (x, -0.01, 0), (0.12, 0.02, 0.12))
    box(c, TABELA, (0, -1.15, 0), (2.6, 0.55, 0.06), bevel=0.05)
    for sz in (-1, 1):
        for (x, y, sx, sy) in ((0, -0.9, 2.56, 0.03), (0, -1.4, 2.56, 0.03), (-1.27, -1.15, 0.03, 0.52), (1.27, -1.15, 0.03, 0.52)):
            box(c, ALTIN, (x, y, sz * 0.033), (sx, sy, 0.008))

def tabela_danisma(c):
    """danışma bankosunun üstünde asılı büyük çift yüzlü tabela + bilgi (i) rozeti (köken tavan)"""
    for x in (-1.4, 1.4):
        for k in range(14):
            blob(c, ALTIN, (x, -0.06 - k * 0.1, 0), (0.024, 0.055, 0.014), (0, k * 1.57, 0), 1)
    box(c, TABELA, (0, -1.95, 0), (3.6, 0.95, 0.08), bevel=0.08)
    for sz in (-1, 1):
        for (x, y, sx, sy) in ((0, -1.5, 3.54, 0.04), (0, -2.4, 3.54, 0.04), (-1.77, -1.95, 0.04, 0.9), (1.77, -1.95, 0.04, 0.9)):
            box(c, ALTIN, (x, y, sz * 0.044), (sx, sy, 0.01))
        cyl(c, M("dh_bilgi", (0.95, 0.95, 0.92), 0.3), (-1.35, -1.95, sz * 0.046), 0.28, 0.01, 28, axis='Z')
        box(c, TABELA, (-1.35, -2.0, sz * 0.053), (0.07, 0.24, 0.006))
        blob(c, TABELA, (-1.35, -1.82, sz * 0.053), (0.045, 0.045, 0.004), (0, 0, 0), 1)

def tabela_ayakli(c):
    # yön levhası (lobi): ahşap direk + ok panoları
    cyl(c, ALTIN, (0, 0.02, 0), 0.25, 0.04, 16)
    cyl(c, AHS, (0, 1.0, 0), 0.04, 2.0, 10)
    for k in range(4):
        box(c, AHS_A, (0.3 if k % 2 == 0 else -0.3, 1.8 - k * 0.3, 0), (0.6, 0.2, 0.03), bevel=0.01)

# ----------------------------------------------------------------- YERLEŞİM
def yerlesim():
    # LOBİ
    P("resepsiyon", 0, 13.6, 0.0)
    P("cesme", 0, 6.0)
    P("avize", 0, 8.5, 0.0, HL)
    for z in (3.0, 6.0, 9.5):
        P("bekleme", -9.5, z, -HP)
        P("bekleme", 9.5, z, HP)
    for (x, z) in ((-12.6, 1.4), (12.6, 1.4), (-12.6, 16.6), (12.6, 16.6), (-6.8, 17.2), (6.8, 17.2), (-10.8, 0.9), (10.8, 0.9)):
        P("saksi", x, z)
    P("tablo_kurucu", 0, 17.78, math.pi, 6.6)
    P("tablo_0", -10.0, 17.83, math.pi, 2.4)
    P("tablo_1", 10.0, 17.83, math.pi, 2.4)
    P("tablo_2", -13.83, 4.5, -HP, 2.4)
    P("tablo_3", 13.83, 4.5, HP, 2.4)
    P("tabela_ayakli", 4.0, 16.2, 0.3)
    # KURUCU ODASI (Deli Balmis)
    P("masa_ofis", -26.5, 7.0, math.pi)
    P("ofis_koltugu", -26.5, 5.8, math.pi)
    for z in (3.5, 7.5, 11.5):
        P("kitaplik", -31.6, z, -HP)
    P("berjer", -28.0, 10.2, 0.25)
    P("berjer", -25.0, 10.2, -0.25)
    P("kanepe", -24.0, 15.8, math.pi * 0.0)
    P("saksi", -31.0, 16.8)
    P("saksi", -21.9, 1.0)
    P("tablo_4", -26.5, 0.17, 0.0, 2.6)
    # HEMŞİRE + İLAÇ
    P("hemsire", -17.8, 6.0, 0.0)
    for z in (2.0, 3.2):
        P("ilac_dolabi", -20.6, z, -HP)
    P("ilac_dolabi", -14.4, 14.0, HP)
    P("tekerlekli", -16.2, 15.6, 0.4)
    P("tekerlekli", -17.4, 15.4, -0.2)
    P("serum", -15.2, 11.0)
    # YEMEKHANE
    for x in (17.5, 22.0, 26.5):
        for z in (3.5, 8.0, 12.5):
            P("yemek_masasi", x, z, 0.0)
    P("tezgah", 31.1, 6.0, HP)
    P("tezgah", 31.1, 11.0, HP)
    P("tv", 14.4, 15.5, -HP, 0.0) if False else None
    for (x, z) in ((14.9, 1.0), (31.0, 1.0), (31.0, 16.9)):
        P("saksi", x, z)
    # KORİDOR
    for x in (-29.0, -16.0, -10.0, 1.0, 13.0, 19.0, 29.0):
        P("bank", x, 21.55, math.pi)
    # KOĞUŞ A (erkek) ve B (kadın)
    for z in (25.5, 30.0, 34.5, 39.0, 43.5):
        P("yatak", -30.7, z, HP)
        P("komodin", -31.55, z + 1.4, HP)
        P("yatak", -13.3, z, -HP)
        P("komodin", -12.45, z + 1.4, -HP)
        P("yatak", 17.3, z, HP)
        P("komodin", 16.45, z + 1.4, HP)
        P("yatak", 30.7, z, -HP)
        P("komodin", 31.55, z + 1.4, -HP)
    for (x, z) in ((-29.4, 30.0), (-14.6, 39.0), (18.6, 25.5), (29.4, 43.5)):
        P("serum", x, z + 0.6)
    for k in range(8):
        P("dolap", -26.0 + k * 0.62, 47.5, 0.0)
        P("dolap", 20.5 + k * 0.62, 47.5, 0.0)
    P("tekerlekli", -22.0, 46.0, 0.6)
    P("tekerlekli", 25.0, 24.0, -0.8)
    for (x, z) in ((-12.8, 22.8), (16.8, 22.8)):
        P("saksi", x, z)
    P("tablo_0", -22.0, 47.83, math.pi, 2.6) if False else None
    # ETKİNLİK SALONU
    P("pinpon", -7.0, 26.8, HP)
    P("satranc", -8.6, 32.6, 0.0)
    P("satranc", -4.8, 31.6, 0.4)
    P("piyano", -11.2, 31.0, -HP)
    P("tv", 3.5, 29.0, HP)
    P("kanepe", -0.5, 29.0, -HP)
    P("berjer", 0.2, 26.0, -HP + 0.5)
    P("berjer", 0.2, 32.2, -HP - 0.5)
    P("saksi", -11.3, 22.9)
    P("saksi", 3.3, 33.2)
    # YASTIKLI HÜCRELER (v0.93.0: 2 büyük hücre, her biri 8×13.85, salona 2 kapı): iç yüzler kapitone; yer yatakları
    for i, cx in enumerate((-8.0, 0.0)):
        x0, x1 = cx - 4.0, cx + 4.0
        for k in range(8):
            P("yastikli_panel", x0 + 0.5 + k * 1.0, 47.85 - 0.15, math.pi)
        for k in range(13):
            P("yastikli_panel", x0 + 0.15, 34.15 + 0.15 + 0.5 + k * 1.05, HP)
            P("yastikli_panel", x1 - 0.15, 34.15 + 0.15 + 0.5 + k * 1.05, -HP)
        for k in range(8):
            px = x0 + 0.5 + k * 1.0
            if min(abs(px - (cx - 2.0)), abs(px - (cx + 2.0))) > 0.6:
                P("yastikli_panel", px, 34.15 + 0.15, 0.0)
        P("yer_yatagi", cx - 2.6, 45.0, 0.0)
        P("yer_yatagi", cx + 2.6, 45.0, 0.0)
    for cx in (-10.0, -6.0, -2.0, 2.0):
        P("hucre_kapisi", cx + 0.5, 34.0, math.pi * 0.5)
    # TERAPİ
    # v0.87.3 düzen: kapı (x 10, z 22) önü boş; şezlong ortada halının üstünde, terapist berjeri baş ucunda,
    # çalışma masası doğu duvarına dönük köşede, kitaplıklar doğu duvarında, sehpa ve bitkiler köşelerde
    P("terapi_koltugu", 8.0, 29.6, HP)
    P("berjer", 6.0, 31.4, -HP + 0.5)
    P("masa_ofis", 13.6, 32.4, HP)
    P("ofis_koltugu", 14.7, 32.4, HP)
    P("kitaplik", 15.6, 25.4, HP)
    P("kitaplik", 15.6, 27.6, HP)
    P("kanepe", 4.8, 26.0, -HP)
    P("saksi", 4.9, 34.2)
    P("saksi", 15.1, 23.0)
    P("tablo_1", 6.5, 34.83, math.pi, 2.4)      # v0.93.0: x=4 duvarı kalktı → muayene duvarına
    # MUAYENE
    P("muayene", 7.0, 43.5, 0.0)
    P("paravan", 9.2, 41.0, 0.3)
    P("ilac_dolabi", 13.0, 47.6, 0.0)
    P("ilac_dolabi", 14.1, 47.6, 0.0)
    P("serum", 5.2, 45.6)
    P("tekerlekli", 13.5, 38.0, -0.4)
    # perdeler (yatak araları), halılar, duvar saatleri
    for z in (27.75, 32.25, 36.75, 41.25):
        for x in (-30.7, -13.3, 17.3, 30.7):
            P("perde", x, z, HP, 0.0) if False else P("perde", x + (0.0), z, HP)
    for (nm, x, z, yaw) in (("hali_kirmizi", -26.5, 9.5, 0.0), ("hali_kirmizi", -4.0, 30.5, 0.0), ("hali_yesil", 8.0, 29.6, HP),
                            ("hali_yesil", 0.0, 4.0, 0.0) if False else ("hali_yesil", -17.5, 10.5, 0.0)):
        P(nm, x, z, yaw)
    for (x, z, yaw) in ((-26.5, 17.83, math.pi), (23.0, 0.18, 0.0), (-22.0, 47.82, math.pi), (24.0, 47.82, math.pi),
                        (-4.0, 22.18, 0.0), (10.0, 35.18, 0.0), (0.0, 17.75, math.pi)):
        P("duvar_saati", x, z, yaw, 3.3 if z != 17.75 else 8.75)
    # ışıklar
    for (x, y, z, r, e) in ((0, 7.5, 8.5, 18, 2.2), (-9, 4.2, 6, 10, 1.0), (9, 4.2, 6, 10, 1.0), (-26, 4.4, 9, 11, 1.2), (-17.5, 4.4, 9, 8, 0.9),
                            (23, 4.4, 9, 12, 1.2), (-20, 4.5, 20, 12, 0.8), (20, 4.5, 20, 12, 0.8), (-22, 4.5, 35, 14, 1.2),
                            (-4, 4.5, 30, 10, 1.0), (-4, 4.3, 43, 9, 0.6), (10, 4.4, 29, 8, 0.9), (10, 4.4, 41.5, 8, 0.9), (24, 4.5, 35, 14, 1.2)):
        LIGHTS.append([x, y, z, r, e])

ITEMS = [("resepsiyon", resepsiyon, True), ("bekleme", bekleme, True), ("cesme", cesme, True), ("avize", avize, False),
         ("saksi", saksi, True), ("yatak", yatak, True), ("komodin", komodin, True), ("serum", serum, False),
         ("dolap", dolap, True), ("yemek_masasi", yemek_masasi, True), ("tezgah", tezgah, True),
         ("terapi_koltugu", terapi_koltugu, True), ("berjer", berjer, True), ("kanepe", kanepe, True),
         ("masa_ofis", masa_ofis, True), ("ofis_koltugu", ofis_koltugu, True), ("kitaplik", kitaplik, True),
         ("yastikli_panel", yastikli_panel, False), ("yer_yatagi", yer_yatagi, False), ("hucre_kapisi", hucre_kapisi, True),
         ("pinpon", pinpon, True), ("satranc", satranc, True), ("piyano", piyano, True), ("tv", tv, True),
         ("tablo_kurucu", tablo_kurucu, False), ("hemsire", hemsire, True), ("ilac_dolabi", ilac_dolabi, True),
         ("tekerlekli", tekerlekli, True), ("muayene", muayene, True), ("paravan", paravan, True), ("bank", bank, True),
         ("tabela_ayakli", tabela_ayakli, False), ("perde", perde, False),
         ("hali_kirmizi", lambda c: hali(c, KADIFE, M("dh_hali_krem", (0.9, 0.82, 0.65), 0.95)), False),
         ("hali_yesil", lambda c: hali(c, ZEMIN_B, M("dh_hali_krem", (0.9, 0.82, 0.65), 0.95)), False),
         ("duvar_saati", duvar_saati, False), ("hastane_kapi", hastane_kapi, False),
         ("tabela_duvar", tabela_duvar, False), ("tabela_asili", tabela_asili, False), ("tabela_danisma", tabela_danisma, False)]

kabuk()
for nm, fn, solid in ITEMS:
    item(nm, fn, solid)
for k in range(5):
    item("tablo_%d" % k, lambda c, k=k: tablo(c, k), False)
yerlesim()
data = {"koken_dunya": [648.0, 0.0, -206.0], "duvar": [[round(v, 3) for v in b] for b in COL], "esya": PLACE,
        "boyut": SIZES, "isik": LIGHTS}
with open(os.path.join(OUT, "duzen.json"), "w", encoding="utf-8") as fh:
    json.dump(data, fh, ensure_ascii=False, separators=(",", ":"))
result = {"stats": STATS, "n_esya": len(PLACE), "n_duvar": len(COL)}
