# HIRT v0.86.2 — sudan rıhtıma tırmanma klipleri (Blender 5.x, HIRT_Rig + IK, kök hareketli)
# blender_all.py'nin iskelet/IK/pişirme hattını kurar, iki klip pişirir → anim_blender/tirmanma_klipler.json
#
# Koordinat: Godot ekseni, köken = rıhtım KENARI (duvar yüzü z=0, üst yüzey y=0), karakter +z'ye (duvara) bakar.
#   Su yüzeyi y = −1.14 (oyundaki rıhtım: kapak üstü 0.24, deniz −0.9). Korkuluk kenardan 0.75 m içeride,
#   üst boru 1.15 m, orta boru 0.65 m.
# Eller burada DÜNYA noktası olarak verilir ve her karede gövde uzayına çevrilir → tutunan el kenarda/boruda
#   gerçekten sabit kalır (kaymaz). Ayaklar zaten dünyaya bağlı IK: duvara basan ayak yerinde durur.
#
# tirmanma           (72 kare, 2.4 sn): su → yukarı uzan, kenarı yakala → ayakları duvara daya →
#                     kollarla çek + ayakla it → göğsü kenara at, kollarla bastır → sağ dizi kenara koy →
#                     sağ bacakla kalk → sol ayağı getir → doğrul.
# tirmanma_korkuluk  (100 kare, 3.3 sn): ilk 44 kare aynı (diz kenarda) → kalkarken üst boruyu yakala →
#                     sağ ayak orta boruya → sol bacak borunun üstünden aşar (ata biner gibi) → sağ bacak aşar →
#                     iki ayakla yere in (dizler yükü alır) → doğrul.
import os, math
from mathutils import Vector, Matrix

SRC = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "blender_all.py")
_code = open(SRC, encoding="utf-8").read()
_code = _code[:_code.index("OUT_DIR = os.path.join(")]
exec(compile(_code, SRC, "exec"), globals())
CLIPS.clear()

TJ = 0.98   # gövde eklemi yüksekliği (kökten)

def _rt(e):
    return Matrix.Rotation(e[1], 3, 'Y') @ Matrix.Rotation(e[0], 3, 'X') @ Matrix.Rotation(e[2], 3, 'Z')

def _smooth(u):
    return u * u * (3.0 - 2.0 * u)

def _lerp(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(len(a)))

# Her anahtar: kare → kanallar. Eller: ("W", (x,y,z)) dünya veya ("L", (x,y,z)) gövde uzayı.
# root: (x, y, z) ; torso/head: euler ; fr/fl: (x,y,z,yaw,pitch) dünya ; kr/kl, per/pel_l: kutuplar.
WALL = -1.2        # duvara basan ayak tabanı: parmak yukarı (pitch < 0)
POINT = 0.7        # suda uzatılmış ayak
FLAT = 0.0

def K(root, torso, head, hr, hl, fr, fl, per=(0.36, 0.22, -0.45), pel_l=(-0.36, 0.22, -0.45),
      kr=(0.1, 0.5, 0.7), kl=(-0.1, 0.5, 0.7)):
    return {"root": root, "torso": torso, "head": head, "hr": hr, "hl": hl, "fr": fr, "fl": fl,
            "per": per, "pel_l": pel_l, "kr": kr, "kl": kl}

def mir(v):
    return (-v[0],) + tuple(v[1:])

HL = 0.24   # el kenar üstünde (bilek), x yarı açıklık
GRAB_R = ("W", (HL, 0.05, 0.0))
GRAB_L = ("W", (-HL, 0.05, 0.0))
PRESS_R = ("W", (HL + 0.02, 0.06, 0.09))
PRESS_L = ("W", (-HL - 0.02, 0.06, 0.09))
REST_R = ("L", REST["hr"])
REST_L = ("L", REST["hl"])
P_OUT = (0.6, 0.3, -0.3)
P_PULL = (0.55, 0.2, -0.65)
P_PRESS = (0.38, 0.5, -0.75)
P_REST = (0.36, 0.22, -0.45)

COMMON = [
    # su: hafif eğik, eller göğüs önünde, ayaklar yumurta çırpıcı
    (0, K((0, -2.42, -0.5), (0.15, 0, 0), (-0.3, 0, 0), ("L", (0.33, 0.1, 0.25)), ("L", (-0.33, 0.1, 0.25)),
          (0.18, -2.0, -0.42, 0.3, POINT), (-0.18, -2.05, -0.55, -0.3, POINT), kr=(0.25, 0.75, 0.7), kl=(-0.25, 0.75, 0.7))),
    # güçlü bacak vuruşuyla yüksel, iki kol yukarı uzanır
    (6, K((0, -2.28, -0.42), (-0.08, 0, 0), (-0.45, 0, 0), ("W", (0.28, -0.6, -0.28)), ("W", (-0.28, -0.62, -0.3)),
          (0.12, -2.35, -0.55, 0.0, POINT), (-0.12, -2.25, -0.45, 0.0, POINT), P_OUT, mir(P_OUT))),
    (10, K((0, -2.0, -0.33), (-0.14, 0, 0), (-0.5, 0, 0), ("W", (HL, 0.14, -0.03)), ("W", (-HL, 0.13, -0.04)),
           (0.12, -2.1, -0.42, 0.0, POINT), (-0.12, -2.05, -0.4, 0.0, POINT), P_OUT, mir(P_OUT))),
    # yakala: eller kenarda; vücut asılı, kollar gergin
    (12, K((0, -1.93, -0.3), (-0.1, 0, 0), (-0.45, 0, 0), GRAB_R, GRAB_L,
           (0.12, -1.92, -0.36, 0.0, POINT), (-0.12, -1.9, -0.34, 0.0, POINT), P_OUT, mir(P_OUT))),
    # ayaklar duvara (önce sağ, sonra sol), dizler kırık
    (15, K((0, -1.95, -0.3), (-0.05, 0, 0), (-0.4, 0, 0), GRAB_R, GRAB_L,
           (0.13, -1.5, -0.08, 0.0, WALL), (-0.12, -1.75, -0.25, 0.0, POINT), P_OUT, mir(P_OUT), kr=(0.1, 0.6, 1.0))),
    (18, K((0, -1.93, -0.31), (0.0, 0, 0), (-0.35, 0, 0), GRAB_R, GRAB_L,
           (0.13, -1.5, -0.08, 0.0, WALL), (-0.13, -1.42, -0.08, 0.0, WALL), P_OUT, mir(P_OUT), kr=(0.1, 0.6, 1.0), kl=(-0.1, 0.6, 1.0))),
    # çekiş başlar: dirsekler geriye
    (22, K((0, -1.75, -0.31), (0.05, 0, 0), (-0.3, 0, 0), GRAB_R, GRAB_L,
           (0.13, -1.5, -0.08, 0.0, WALL), (-0.13, -1.42, -0.08, 0.0, WALL), P_PULL, mir(P_PULL), kr=(0.1, 0.6, 1.0), kl=(-0.1, 0.6, 1.0))),
    # tam çekiş + ayakla duvardan itiş
    (28, K((0, -1.33, -0.29), (0.18, 0, 0), (-0.15, 0, 0), GRAB_R, GRAB_L,
           (0.13, -1.12, -0.07, 0.0, WALL), (-0.13, -1.05, -0.07, 0.0, WALL), P_PULL, mir(P_PULL), kr=(0.1, 0.6, 1.0), kl=(-0.1, 0.6, 1.0))),
    # göğüs kenarın üstüne: eller ileri kayıp bastırır, kollar uzar
    (36, K((0, -0.86, -0.2), (0.55, 0, 0), (0.1, 0, 0), PRESS_R, PRESS_L,
           (0.12, -0.5, -0.13, 0.0, 0.3), (-0.12, -0.76, -0.08, 0.0, WALL), P_PRESS, mir(P_PRESS), kr=(0.1, 0.85, 0.9), kl=(-0.1, 0.6, 1.0))),
    # sağ dizi göğse çekip ayağı kenarın üstüne koy (sol bacak sarkık)
    (44, K((0, -0.7, -0.1), (0.62, 0.08, 0), (0.15, 0, 0), PRESS_R, PRESS_L,
           (0.12, 0.06, 0.22, 0.0, FLAT), (-0.12, -0.6, -0.09, 0.0, 0.4), P_PRESS, mir(P_PRESS), kr=(0.12, 1.05, 0.8), kl=(-0.1, 0.55, 0.9))),
]

NORAIL = COMMON + [
    # sağ bacakla kalk, eller bırakır ve dengeye açılır; sol ayak kenarın üstünden gelir
    (52, K((0, -0.3, 0.12), (0.45, 0, 0), (0.05, 0, 0), ("W", (0.32, 0.42, 0.3)), ("W", (-0.32, 0.38, 0.28)),
           (0.12, 0.06, 0.22, 0.0, FLAT), (-0.12, 0.26, 0.05, 0.0, 0.5), P_REST, mir(P_REST), kr=(0.1, 0.6, 0.8), kl=(-0.1, 1.0, 0.8))),
    (58, K((0, -0.08, 0.26), (0.2, 0, 0), (0.0, 0, 0), ("L", (0.28, -0.08, 0.16)), ("L", (-0.28, -0.08, 0.14)),
           (0.12, 0.06, 0.22, 0.0, FLAT), (-0.11, 0.06, 0.34, 0.0, FLAT), P_REST, mir(P_REST))),
    (66, K((0, 0.0, 0.3), (0.04, 0, 0), (0.0, 0, 0), REST_R, REST_L,
           (0.1, 0.06, 0.29, 0.0, FLAT), (-0.1, 0.06, 0.33, 0.0, FLAT))),
    (72, K((0, 0.0, 0.31), REST["torso"], (0.0, 0, 0), REST_R, REST_L,
           (0.1, 0.06, 0.29, 0.0, FLAT), (-0.1, 0.06, 0.33, 0.0, FLAT))),
]

RZ = 0.75    # korkuluk kenardan içeride
RT = 1.17    # üst boru (tutunma)
RM = 0.70    # orta boru + taban (basma)
BAR_R = ("W", (0.25, RT, RZ - 0.03))
BAR_L = ("W", (-0.25, RT, RZ - 0.03))
RAIL = COMMON + [
    # kalkarken iki el üst boruyu yakalar
    (52, K((0, -0.22, 0.18), (0.35, 0, 0), (-0.2, 0, 0), ("W", (0.26, RT + 0.05, RZ - 0.06)), ("W", (-0.26, RT + 0.04, RZ - 0.07)),
           (0.12, 0.06, 0.22, 0.0, FLAT), (-0.12, 0.2, 0.06, 0.0, 0.5), P_OUT, mir(P_OUT), kr=(0.1, 0.6, 0.8), kl=(-0.1, 1.0, 0.8))),
    (58, K((0, -0.02, 0.36), (0.2, 0, 0), (-0.25, 0, 0), BAR_R, BAR_L,
           (0.12, 0.06, 0.3, 0.0, FLAT), (-0.11, 0.06, 0.4, 0.0, FLAT), P_PULL, mir(P_PULL))),
    # sağ ayak orta boruya
    (64, K((0, 0.05, 0.42), (0.28, 0, 0), (-0.2, 0, 0), BAR_R, BAR_L,
           (0.13, RM, RZ - 0.08, 0.0, 0.2), (-0.11, 0.06, 0.42, 0.0, 0.3), P_PULL, mir(P_PULL), kr=(0.15, 1.0, 0.9))),
    # yüklen: sağ ayak boruda doğrul, sol diz yukarı (borunun üstüne)
    (70, K((0, 0.4, 0.58), (0.42, -0.1, 0), (0.0, 0, 0), BAR_R, BAR_L,
           (0.13, RM, RZ - 0.08, 0.0, 0.2), (-0.2, 1.33, 0.78, -0.3, 0.4), P_PRESS, mir(P_PRESS), kr=(0.15, 0.9, 0.9), kl=(-0.3, 1.5, 0.9))),
    # sol bacak boru üstünden dışarı, ata biner gibi
    (76, K((0, 0.4, 0.74), (0.25, -0.25, 0.05), (0.05, -0.15, 0), BAR_R, BAR_L,
           (0.13, RM, RZ - 0.08, 0.0, 0.2), (-0.14, 0.62, 1.05, -0.2, 0.3), P_PRESS, mir(P_PRESS), kr=(0.15, 0.9, 0.9), kl=(-0.2, 0.9, 1.2))),
    # sağ bacak da aşar: sol el bırakır, sağ el boruda
    (82, K((0, 0.28, 0.92), (0.3, 0.2, -0.05), (0.1, 0.15, 0), BAR_R, ("W", (-0.42, 1.2, 1.1)),
           (0.2, 1.3, 0.84, 0.3, 0.4), (-0.13, 0.2, 1.22, 0.0, 0.3), P_PRESS, mir(P_OUT), kr=(0.3, 1.5, 0.9), kl=(-0.1, 0.6, 1.0))),
    # yere iniş: dizler yükü alır
    (88, K((0, -0.2, 1.42), (0.45, 0, 0), (0.15, 0, 0), ("W", (0.32, 0.55, 1.62)), ("W", (-0.34, 0.52, 1.6)),
           (0.12, 0.06, 1.44, 0.0, FLAT), (-0.12, 0.06, 1.4, 0.0, FLAT), P_REST, mir(P_REST), kr=(0.1, 0.6, 1.0), kl=(-0.1, 0.6, 1.0))),
    (94, K((0, -0.03, 1.5), (0.12, 0, 0), (0.0, 0, 0), ("L", (0.27, -0.1, 0.14)), ("L", (-0.27, -0.1, 0.12)),
           (0.1, 0.06, 1.48, 0.0, FLAT), (-0.1, 0.06, 1.46, 0.0, FLAT))),
    (100, K((0, 0.0, 1.52), REST["torso"], (0.0, 0, 0), REST_R, REST_L,
            (0.1, 0.06, 1.5, 0.0, FLAT), (-0.1, 0.06, 1.48, 0.0, FLAT))),
]

def _hand_world(spec, root, torso):
    if spec[0] == "W":
        return Vector(spec[1])
    J = Vector(root) + Vector((0, TJ, 0))
    return J + _rt(torso) @ Vector(spec[1])

def _hand_local(W, root, torso):
    J = Vector(root) + Vector((0, TJ, 0))
    return tuple(_rt(torso).transposed() @ (W - J))

def densify(keys, length, step=2):
    """anahtarlar arasını yumuşak (smoothstep) ara kareyle doldur; elleri her karede dünyadan gövde uzayına çevir"""
    out = []
    for f in list(range(0, length, step)) + [length]:
        i = 0
        while i < len(keys) - 2 and f > keys[i + 1][0]:
            i += 1
        fa, A = keys[i]
        fb, B = keys[min(i + 1, len(keys) - 1)]
        u = 0.0 if fb == fa else max(0.0, min(1.0, (f - fa) / float(fb - fa)))
        e = _smooth(u)
        st = {}
        for k in ("root", "torso", "head", "fr", "fl", "per", "pel_l", "kr", "kl"):
            st[k] = _lerp(A[k], B[k], e)
        for h in ("hr", "hl"):
            wa = _hand_world(A[h], A["root"], A["torso"])
            wb = _hand_world(B[h], B["root"], B["torso"])
            st[h] = _hand_local(wa.lerp(wb, e), st["root"], st["torso"])
        r = st.pop("root")
        st["root"] = (r[0], r[1], r[2], 0.0)
        st["pel"] = (0.0, 0.0, 0.0)
        out.append((f, st))
    return out

clip("tirmanma", 72, densify(NORAIL, 72))
clip("tirmanma_korkuluk", 100, densify(RAIL, 100))

OUT = os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop", "HIRT-v0.24.3-Yeni", "anim_blender", "tirmanma_klipler.json")
names = run_all(OUT)

# kontrol: tutunma anlarında gerçek el (bilek) dünya konumu — kaymıyor mu?
chk = {}
sc = bpy.context.scene
for nm, fr_list in (("tirmanma", (12, 20, 28, 36, 44)), ("tirmanma_korkuluk", (58, 64, 70, 76))):
    act = bpy.data.actions.get(nm)
    if act is None:
        continue
    RIG.animation_data.action = act
    row = []
    for f in fr_list:
        sc.frame_set(f)
        bpy.context.view_layer.update()
        hr_w = RIG.matrix_world @ PB["hand_r"].head
        hl_w = RIG.matrix_world @ PB["hand_l"].head
        row.append([f, [round(v, 3) for v in B2G(hr_w)], [round(v, 3) for v in B2G(hl_w)]])
    chk[nm] = row
result = {"clips": names, "out": OUT, "el_kontrol": chk}
