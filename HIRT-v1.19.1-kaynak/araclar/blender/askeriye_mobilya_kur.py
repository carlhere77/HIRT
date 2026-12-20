# HIRT askeriye iç mobilyaları: Kling referans sayfalarına göre Blender'da prosedürel modelleme.
# Koordinatlar Godot cinsinden: x sağ, y yukarı, z ön (mobilyanın önü +z). Orijin: zemin merkezi.
# Her parça ayrı GLB olarak dışa aktarılır; malzeme adları Godot'ta gerçek malzemelere eşlenir.
import bpy, bmesh, math, os
from mathutils import Vector, Matrix

COL = {
 "celik": (0.62,0.63,0.64,0.9,0.32), "krom": (0.8,0.8,0.82,1.0,0.12), "gri_metal": (0.36,0.37,0.38,0.7,0.45),
 "haki_metal": (0.24,0.27,0.15,0.4,0.5), "haki_kumas": (0.22,0.25,0.13,0.0,0.95), "carsaf": (0.88,0.88,0.86,0.0,0.9),
 "yastik": (0.93,0.93,0.92,0.0,0.85), "ahsap_koyu": (0.25,0.11,0.06,0.0,0.45), "ahsap_acik": (0.55,0.35,0.18,0.0,0.55),
 "deri_siyah": (0.03,0.03,0.035,0.0,0.4), "kumas_yesil": (0.08,0.28,0.1,0.0,0.9), "beyaz_emaye": (0.92,0.92,0.9,0.1,0.3),
 "porselen": (0.95,0.95,0.94,0.0,0.15), "cam": (0.55,0.7,0.72,0.0,0.05), "ayna": (0.75,0.78,0.8,1.0,0.03),
 "kirmizi": (0.75,0.04,0.05,0.0,0.5), "siyah_plastik": (0.04,0.04,0.045,0.0,0.6), "lastik": (0.02,0.02,0.02,0.0,0.9),
 "ekran": (0.1,0.35,0.4,0.0,0.2), "led_yesil": (0.2,1.0,0.3,0.0,0.3), "led_kirmizi": (1.0,0.15,0.1,0.0,0.3),
 "harita": (0.62,0.55,0.38,0.0,0.8), "kitap1": (0.55,0.08,0.07,0.0,0.7), "kitap2": (0.08,0.2,0.45,0.0,0.7),
 "kitap3": (0.15,0.35,0.15,0.0,0.7), "kitap4": (0.7,0.6,0.35,0.0,0.7), "pirinc": (0.8,0.62,0.28,1.0,0.3),
 "sari_stensil": (0.85,0.7,0.15,0.0,0.7), "tahta_beyaz": (0.97,0.97,0.96,0.0,0.1), "yemek": (0.78,0.45,0.15,0.0,0.6),
 "kraft": (0.55,0.42,0.25,0.0,0.8), "atistirmalik": (0.85,0.2,0.15,0.0,0.6), "mavi_plastik": (0.1,0.25,0.6,0.0,0.5)}

def mat(n):
    m = bpy.data.materials.get(n)
    if m is None:
        m = bpy.data.materials.new(n); m.use_nodes = True
        r,g,b,me,ro = COL[n]; bs = m.node_tree.nodes.get("Principled BSDF")
        bs.inputs["Base Color"].default_value = (r,g,b,1); bs.inputs["Metallic"].default_value = me; bs.inputs["Roughness"].default_value = ro
    return m

def G(x,y,z): return Vector((x,-z,y))

class P:
    def __init__(s, name):
        s.name=name; s.bm=bmesh.new(); s.mats=[]
    def mi(s,n):
        if n not in s.mats: s.mats.append(n)
        return s.mats.index(n)
    def _tag(s, faces, m):
        i=s.mi(m)
        for f in faces: f.material_index=i
    def box(s, c, size, m, bevel=0.0, rx=0.0, ry=0.0, rz=0.0):
        """Godot merkez c ve boyut size; isteğe bağlı pah (bevel) ve dönüş (Godot eksenlerinde)."""
        R = Matrix.Rotation(ry,4,'Z') @ Matrix.Rotation(rx,4,'X') @ Matrix.Rotation(-rz,4,'Y')
        M = Matrix.Translation(G(*c)) @ R @ Matrix.Diagonal((size[0], size[2], size[1], 1.0))
        r = bmesh.ops.create_cube(s.bm, size=1.0, matrix=M)
        vs = r["verts"]
        faces = list({f for v in vs for f in v.link_faces})
        s._tag(faces, m)
        if bevel > 0.0:
            edges = list({e for v in vs for e in v.link_edges})
            b = bmesh.ops.bevel(s.bm, geom=edges + vs, offset=bevel, segments=2, affect='EDGES', profile=0.5)
            s._tag(b.get("faces", []), m)
    def tube(s, a, b, r, m, seg=10, r2=None):
        a=G(*a); b=G(*b); d=b-a; L=d.length
        if L < 1e-5: return
        q = Vector((0,0,1)).rotation_difference(d.normalized()).to_matrix().to_4x4()
        M = Matrix.Translation((a+b)/2) @ q
        res = bmesh.ops.create_cone(s.bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r, radius2=(r if r2 is None else r2), depth=L, matrix=M)
        s._tag(list({f for v in res["verts"] for f in v.link_faces}), m)
    def cyl(s, c, r, h, m, seg=16, r2=None, axis='y'):
        x,y,z=c
        if axis=='y': s.tube((x,y-h/2,z),(x,y+h/2,z),r,m,seg,r2)
        elif axis=='x': s.tube((x-h/2,y,z),(x+h/2,y,z),r,m,seg,r2)
        else: s.tube((x,y,z-h/2),(x,y,z+h/2),r,m,seg,r2)
    def sphere(s, c, r, m, sx=1.0, sy=1.0, sz=1.0, seg=12):
        M = Matrix.Translation(G(*c)) @ Matrix.Diagonal((r*sx, r*sz, r*sy, 1.0))
        res = bmesh.ops.create_uvsphere(s.bm, u_segments=seg, v_segments=max(6,seg//2), radius=1.0, matrix=M)
        s._tag(list({f for v in res["verts"] for f in v.link_faces}), m)
    def finish(s, coll):
        me=bpy.data.meshes.new(s.name)
        bmesh.ops.recalc_face_normals(s.bm, faces=s.bm.faces)
        s.bm.to_mesh(me); s.bm.free()
        for n in s.mats: me.materials.append(mat(n))
        for p in me.polygons: p.use_smooth = False
        ob=bpy.data.objects.new(s.name, me); coll.objects.link(ob)
        return ob

# ------------------------------------------------------------------ koğuş
def ranza():
    p=P("ranza"); W=0.92; L=2.0; H=1.78
    for sx in (-1,1):
        for sz in (-1,1):
            p.tube((sx*W/2,0,sz*L/2),(sx*W/2,H,sz*L/2),0.025,"haki_metal",10)
            p.sphere((sx*W/2,H,sz*L/2),0.03,"haki_metal",seg=8)
        for y in (0.28,1.25):
            p.tube((sx*W/2,y,-L/2),(sx*W/2,y,L/2),0.02,"haki_metal",8)
    for sz in (-1,1):
        for y in (0.28,0.55,1.25,1.55,H-0.05):
            p.tube((-W/2,y,sz*L/2),(W/2,y,sz*L/2),0.016,"haki_metal",8)
        for k in range(1,4):
            x=-W/2+W*k/4
            p.tube((x,0.28,sz*L/2),(x,0.55,sz*L/2),0.012,"haki_metal",6)
            p.tube((x,1.25,sz*L/2),(x,1.55,sz*L/2),0.012,"haki_metal",6)
    for y in (0.3,1.27):
        p.box((0,y,0),(W-0.04,0.03,L-0.04),"gri_metal")
        p.box((0,y+0.09,0),(W-0.06,0.14,L-0.06),"carsaf",bevel=0.03)
        p.box((0,y+0.18,0.18),(W-0.02,0.05,L-0.46),"haki_kumas",bevel=0.02)
        p.box((0,y+0.12,0.18-(L-0.46)/2-0.01),(W-0.02,0.12,0.04),"haki_kumas",bevel=0.015)
        p.box((0,y+0.21,-L/2+0.27),(0.55,0.1,0.32),"yastik",bevel=0.04)
    # merdiven
    for k in range(4):
        p.tube((W/2-0.01,0.45+k*0.28,L/2-0.25),(W/2-0.01,0.45+k*0.28,L/2-0.05),0.012,"haki_metal",6)
    return p

def dolap():
    p=P("dolap"); W=0.9; H=1.9; D=0.5
    p.box((0,H/2+0.04,0),(W,H,D),"haki_metal",bevel=0.008)
    p.box((0,0.02,0),(W-0.04,0.04,D-0.04),"siyah_plastik")
    for sx in (-1,1):
        x=sx*W/4
        p.box((x,H/2+0.04,D/2+0.004),(W/2-0.025,H-0.06,0.01),"haki_metal")
        for k in range(5):
            p.box((x,H-0.12-k*0.035,D/2+0.011),(0.2,0.012,0.005),"siyah_plastik")
            p.box((x,0.25+k*0.035,D/2+0.011),(0.2,0.012,0.005),"siyah_plastik")
        p.box((x-sx*0.17,H*0.55,D/2+0.02),(0.03,0.12,0.02),"krom")
        p.box((x-sx*0.17,H*0.62,D/2+0.012),(0.05,0.07,0.006),"tahta_beyaz")
    p.box((0,H/2+0.04,D/2+0.006),(0.006,H-0.06,0.012),"siyah_plastik")
    return p

def komodin():
    p=P("komodin"); W=0.45; H=0.62; D=0.42
    for sx in (-1,1):
        for sz in (-1,1):
            p.box((sx*(W/2-0.02),H/2,sz*(D/2-0.02)),(0.03,H,0.03),"haki_metal")
    p.box((0,H-0.015,0),(W,0.03,D),"haki_metal",bevel=0.006)
    p.box((0,0.08,0),(W-0.02,0.02,D-0.02),"haki_metal")
    p.box((0,0.33,-0.01),(W-0.04,0.02,D-0.04),"haki_metal")
    p.box((0,H-0.1,D/2-0.005),(W-0.05,0.13,0.015),"haki_metal",bevel=0.004)
    p.box((0,H-0.1,D/2+0.008),(0.1,0.015,0.015),"krom")
    for sx in (-1,1): p.box((sx*(W/2-0.006),0.35,0),(0.008,0.5,D-0.05),"haki_metal")
    p.box((0,0.35,-D/2+0.006),(W-0.05,0.5,0.008),"haki_metal")
    return p

def sandik():
    p=P("sandik"); W=0.9; H=0.48; D=0.5
    p.box((0,H*0.42,0),(W,H*0.84,D),"ahsap_acik",bevel=0.01)
    p.box((0,H*0.91,0),(W+0.01,H*0.18,D+0.01),"ahsap_acik",bevel=0.02)
    for sx in (-1,0,1):
        x=sx*(W/2-0.04) if sx else 0.0
        if sx==0: continue
        p.box((x,H/2,0),(0.05,H+0.012,D+0.014),"siyah_plastik")
    for sz in (-1,1):
        for sx in (-1,1):
            p.box((sx*(W/2-0.02),H/2,sz*(D/2-0.02)),(0.05,H+0.014,0.05),"gri_metal")
    p.box((0,H*0.8,D/2+0.012),(0.1,0.12,0.02),"pirinc")
    for sx in (-1,1): p.box((sx*(W/2+0.015),H*0.6,0),(0.02,0.04,0.16),"gri_metal")
    return p

# ------------------------------------------------------------------ yemekhane / mutfak
def yemek_masasi():
    p=P("yemek_masasi"); L=2.4; D=0.8; H=0.76
    p.box((0,H-0.015,0),(L,0.03,D),"celik",bevel=0.006)
    p.box((0,H-0.06,0),(L-0.1,0.06,D-0.1),"celik")
    for sx in (-1,1):
        for sz in (-1,1):
            p.box((sx*(L/2-0.1),(H-0.06)/2,sz*(D/2-0.1)),(0.04,H-0.06,0.04),"celik")
        p.box((sx*(L/2-0.1),0.12,0),(0.03,0.03,D-0.2),"celik")
    p.box((0,0.12,0),(L-0.2,0.03,0.03),"celik")
    return p

def bank():
    p=P("bank"); L=2.4; D=0.32; H=0.45
    p.box((0,H-0.02,0),(L,0.04,D),"celik",bevel=0.006)
    for sx in (-1,1):
        p.box((sx*(L/2-0.12),(H-0.04)/2,0),(0.04,H-0.04,D-0.08),"celik")
    p.box((0,0.1,0),(L-0.24,0.03,0.03),"celik")
    return p

def servis_tezgahi():
    p=P("servis_tezgahi"); L=2.0; D=0.75; H=0.88
    p.box((0,H/2+0.08,0),(L,H-0.16,D),"celik",bevel=0.006)
    p.box((0,H-0.01,0),(L+0.04,0.03,D+0.04),"celik",bevel=0.006)
    for k in range(4):
        x=-L/2+0.28+k*0.48
        p.box((x,H+0.005,0.02),(0.42,0.02,0.5),"krom")
        p.box((x,H+0.02,0.02),(0.38,0.02,0.44),"yemek")
    p.box((0,H+0.32,-D/2+0.05),(L,0.02,0.18),"cam",rx=0.3)
    for sx in (-1,1):
        p.tube((sx*(L/2-0.03),H,-D/2+0.06),(sx*(L/2-0.03),H+0.38,-D/2+0.06),0.012,"krom")
    for sx in (-1,1):
        p.box((sx*L/4,H*0.45,D/2+0.004),(L/2-0.06,H*0.55,0.01),"celik")
        p.box((sx*L/4,H*0.65,D/2+0.02),(0.3,0.02,0.02),"krom")
    p.box((0,H+0.1,D/2+0.12),(L,0.03,0.25),"krom")
    for sx in (-1,1):
        for sz in (-1,1):
            p.cyl((sx*(L/2-0.08),0.04,sz*(D/2-0.08)),0.04,0.03,"lastik",12,axis='x')
    return p

def ocak():
    p=P("ocak"); W=1.2; D=0.8; H=0.88
    p.box((0,H/2,0),(W,H,D),"celik",bevel=0.008)
    p.box((0,H+0.01,0),(W+0.02,0.02,D+0.02),"siyah_plastik")
    for i in range(2):
        for j in range(2):
            c=(-0.28+i*0.56,H+0.03,-0.17+j*0.34)
            p.cyl(c,0.11,0.02,"siyah_plastik",14)
            for a in range(4):
                ang=a*math.pi/4
                p.box((c[0],c[1]+0.02,c[2]),(0.22,0.012,0.012),"siyah_plastik",ry=ang)
    p.box((0,H+0.17,-D/2+0.02),(W,0.3,0.04),"celik")
    for sx in (-1,1):
        p.box((sx*W/4,H*0.42,D/2+0.005),(W/2-0.05,H*0.55,0.01),"celik")
        p.box((sx*W/4,H*0.42,D/2+0.008),(0.3,0.18,0.006),"cam")
        p.box((sx*W/4,H*0.72,D/2+0.04),(0.4,0.02,0.02),"krom")
    for k in range(6):
        p.cyl((-W/2+0.12+k*0.19,H-0.06,D/2+0.02),0.025,0.03,"siyah_plastik",10,axis='z')
    # büyük tencere
    p.cyl((0.28,H+0.18,0.17),0.17,0.28,"krom",18)
    p.cyl((0.28,H+0.33,0.17),0.175,0.02,"krom",18)
    p.sphere((0.28,H+0.355,0.17),0.03,"siyah_plastik",seg=8)
    for sx in (-1,1): p.box((0.28+sx*0.19,H+0.26,0.17),(0.05,0.02,0.05),"siyah_plastik")
    return p

def calisma_masasi():
    p=P("calisma_masasi"); L=1.6; D=0.7; H=0.9
    p.box((0,H-0.02,0),(L,0.04,D),"celik",bevel=0.006)
    p.box((0,H+0.1,-D/2+0.01),(L,0.2,0.02),"celik")
    p.box((0,0.2,0),(L-0.06,0.025,D-0.06),"celik")
    for sx in (-1,1):
        for sz in (-1,1):
            p.cyl((sx*(L/2-0.04),(H-0.04)/2,sz*(D/2-0.04)),0.022,H-0.04,"celik",10)
    for k in range(3):
        p.cyl((-0.5+k*0.5,0.24,0.0),0.12-k*0.02,0.12,"krom",14)
    return p

def buzdolabi():
    p=P("buzdolabi"); W=0.8; H=1.9; D=0.72
    p.box((0,H/2,0),(W,H,D),"celik",bevel=0.02)
    p.box((0,H*0.73,D/2+0.008),(W-0.03,H*0.5,0.012),"celik",bevel=0.004)
    p.box((0,H*0.24,D/2+0.008),(W-0.03,H*0.44,0.012),"celik",bevel=0.004)
    for y in (H*0.55,H*0.4):
        p.box((W/2-0.07,y,D/2+0.035),(0.025,0.3,0.03),"krom")
    p.box((-W/4,H-0.06,D/2+0.016),(0.2,0.04,0.004),"siyah_plastik")
    return p

# ------------------------------------------------------------------ ofis
def makam_masasi():
    p=P("makam_masasi"); L=2.1; D=0.95; H=0.76
    p.box((0,H-0.025,0),(L,0.05,D),"ahsap_koyu",bevel=0.012)
    p.box((0,H-0.003,0.05),(L*0.55,0.006,D*0.45),"deri_siyah")
    for sx in (-1,1):
        x=sx*(L/2-0.25)
        p.box((x,(H-0.05)/2,0),(0.48,H-0.05,D-0.04),"ahsap_koyu",bevel=0.008)
        for k in range(3):
            y=0.12+k*0.2
            p.box((x,y+0.07,-D/2+0.015),(0.42,0.17,0.02),"ahsap_koyu",bevel=0.006)
            p.box((x,y+0.12,-D/2-0.003),(0.12,0.015,0.015),"pirinc")
        p.box((x,0.03,0),(0.5,0.06,D),"ahsap_koyu")
    p.box((0,H*0.55,D/2-0.03),(L-1.0,H*0.75,0.03),"ahsap_koyu",bevel=0.005)
    for k in range(3):
        p.box((0,0.18+k*0.17,D/2-0.012),(L-1.06,0.012,0.01),"ahsap_acik")
    # masa üstü: telefon, kalemlik, dosyalar
    p.box((0.55,H+0.025,0.05),(0.18,0.05,0.2),"siyah_plastik",bevel=0.01)
    p.cyl((-0.7,H+0.05,0.15),0.035,0.1,"deri_siyah",12)
    p.box((-0.45,H+0.02,0.1),(0.3,0.04,0.22),"mavi_plastik",ry=0.2)
    p.box((-0.15,H+0.12,0.25),(0.5,0.32,0.02),"siyah_plastik")
    p.box((-0.15,H+0.12,0.238),(0.46,0.28,0.004),"ekran")
    p.box((-0.15,H+0.02,0.25),(0.18,0.04,0.12),"siyah_plastik")
    return p

def makam_koltugu():
    p=P("makam_koltugu")
    for k in range(5):
        a=k*2*math.pi/5
        e=(math.cos(a)*0.32,0.06,math.sin(a)*0.32)
        p.tube((0,0.1,0),e,0.02,"krom",8)
        p.sphere((e[0],0.035,e[2]),0.035,"siyah_plastik",seg=8)
    p.cyl((0,0.28,0),0.03,0.38,"krom",12)
    p.box((0,0.5,0.02),(0.56,0.12,0.54),"deri_siyah",bevel=0.04)
    p.box((0,0.95,-0.26),(0.54,0.82,0.12),"deri_siyah",bevel=0.05,rx=-0.12)
    p.box((0,1.36,-0.3),(0.42,0.16,0.14),"deri_siyah",bevel=0.05,rx=-0.12)
    for sx in (-1,1):
        p.box((sx*0.31,0.68,0.0),(0.07,0.05,0.42),"deri_siyah",bevel=0.02)
        p.box((sx*0.31,0.6,0.08),(0.03,0.16,0.03),"krom")
    return p

def misafir_koltugu():
    p=P("misafir_koltugu"); W=0.82; D=0.78
    p.box((0,0.3,0.02),(W-0.24,0.22,D-0.16),"kumas_yesil",bevel=0.05)
    p.box((0,0.43,0.06),(W-0.26,0.1,D-0.22),"kumas_yesil",bevel=0.05)
    p.box((0,0.6,-D/2+0.1),(W-0.06,0.58,0.18),"kumas_yesil",bevel=0.06,rx=-0.1)
    for sx in (-1,1):
        p.box((sx*(W/2-0.08),0.42,0.0),(0.16,0.42,D-0.04),"kumas_yesil",bevel=0.05)
        p.cyl((sx*(W/2-0.08),0.62,0.0),0.085,D-0.06,"kumas_yesil",14,axis='z')
        for sz in (-1,1):
            p.cyl((sx*(W/2-0.1),0.08,sz*(D/2-0.1)),0.025,0.16,"ahsap_koyu",8,r2=0.02)
    return p

def toplanti_masasi():
    p=P("toplanti_masasi"); L=3.6; D=1.3; H=0.76
    p.box((0,H-0.025,0),(L,0.05,D),"ahsap_koyu",bevel=0.015)
    p.box((0,H-0.06,0),(L-0.2,0.06,D-0.2),"ahsap_koyu")
    for sx in (-1,1):
        p.box((sx*(L/2-0.4),(H-0.06)/2,0),(0.12,H-0.06,D-0.4),"ahsap_koyu",bevel=0.01)
        p.box((sx*(L/2-0.4),0.03,0),(0.3,0.06,D-0.3),"ahsap_koyu",bevel=0.01)
    p.box((0,0.35,0),(L-1.0,0.08,0.08),"ahsap_koyu")
    return p

def sandalye():
    p=P("sandalye")
    for sx in (-1,1):
        p.box((sx*0.2,0.23,0.18),(0.04,0.46,0.04),"ahsap_koyu")
        p.box((sx*0.2,0.5,-0.2),(0.04,1.0,0.04),"ahsap_koyu",rx=0.06)
    p.box((0,0.46,0),(0.46,0.04,0.44),"ahsap_koyu",bevel=0.008)
    p.box((0,0.5,0.01),(0.42,0.05,0.4),"deri_siyah",bevel=0.015)
    p.box((0,0.78,-0.21),(0.4,0.38,0.03),"deri_siyah",bevel=0.012,rx=0.06)
    p.box((0,0.99,-0.22),(0.44,0.04,0.04),"ahsap_koyu")
    for sz in (-1,1): p.box((0,0.12,sz*0.18),(0.4,0.025,0.025),"ahsap_koyu")
    return p

def dosya_dolabi():
    p=P("dosya_dolabi"); W=0.47; H=1.32; D=0.62
    p.box((0,H/2,0),(W,H,D),"gri_metal",bevel=0.006)
    for k in range(4):
        y=0.17+k*0.31
        p.box((0,y,D/2+0.005),(W-0.04,0.29,0.012),"gri_metal",bevel=0.004)
        p.box((0,y+0.06,D/2+0.02),(0.14,0.02,0.02),"krom")
        p.box((0,y+0.1,D/2+0.013),(0.08,0.035,0.004),"tahta_beyaz")
    return p

def vitrin():
    p=P("vitrin"); W=1.0; H=2.0; D=0.42
    p.box((0,H/2,0),(W,H,D),"ahsap_koyu",bevel=0.008)
    p.box((0,H+0.02,0),(W+0.06,0.05,D+0.04),"ahsap_koyu",bevel=0.01)
    p.box((0,0.03,0),(W+0.02,0.06,D+0.02),"ahsap_koyu")
    # alt kapaklar
    for sx in (-1,1):
        p.box((sx*W/4,0.38,D/2+0.006),(W/2-0.03,0.6,0.012),"ahsap_koyu",bevel=0.004)
        p.box((sx*0.05,0.5,D/2+0.02),(0.015,0.08,0.015),"pirinc")
    # üst camlı bölüm + klasörler
    p.box((0,1.36,D/2-0.04),(W-0.06,1.18,0.02),"ahsap_koyu")
    for lv in range(3):
        y=0.85+lv*0.38
        p.box((0,y,0),(W-0.06,0.02,D-0.06),"ahsap_koyu")
        for k in range(10):
            p.box((-W/2+0.08+k*0.085,y+0.15,0.0),(0.06,0.28,0.26),["mavi_plastik","kitap1","gri_metal","kitap3"][(k+lv)%4])
    for sx in (-1,1):
        p.box((sx*W/4,1.37,D/2+0.004),(W/2-0.04,1.16,0.006),"cam")
        p.box((sx*(W/2-0.02),1.37,D/2+0.01),(0.03,1.18,0.02),"ahsap_koyu")
    p.box((0,1.37,D/2+0.01),(0.03,1.18,0.02),"ahsap_koyu")
    return p

def danisma():
    p=P("danisma"); L=3.0; H=1.08; D=0.8
    p.box((0,H/2,0.2),(L,H,0.08),"ahsap_koyu",bevel=0.01)
    p.box((0,H+0.02,0.15),(L+0.06,0.04,0.32),"ahsap_acik",bevel=0.008)
    p.box((0,0.74,-0.15),(L-0.1,0.04,0.62),"ahsap_koyu")
    for sx in (-1,1): p.box((sx*(L/2-0.04),0.37,-0.1),(0.06,0.74,0.62),"ahsap_koyu")
    p.box((0,0.6,0.245),(L-0.2,0.08,0.01),"kirmizi")
    p.box((0.6,0.95,-0.15),(0.5,0.32,0.02),"siyah_plastik")
    p.box((0.6,0.95,-0.138),(0.46,0.28,0.004),"ekran")
    return p

# ------------------------------------------------------------------ revir / berber / lavabo
def hasta_yatagi():
    p=P("hasta_yatagi"); W=0.9; L=2.0
    for sx in (-1,1):
        p.tube((sx*W/2,0.48,-L/2),(sx*W/2,0.48,L/2),0.02,"krom",8)
        for sz in (-1,1):
            p.tube((sx*(W/2-0.02),0.06,sz*(L/2-0.05)),(sx*(W/2-0.02),0.48,sz*(L/2-0.05)),0.02,"krom",8)
            p.cyl((sx*(W/2-0.02),0.04,sz*(L/2-0.05)),0.04,0.03,"lastik",12,axis='x')
        p.tube((sx*W/2,0.62,0.2),(sx*W/2,0.62,L/2-0.1),0.015,"krom",8)
        for z in (0.25,0.75):
            p.tube((sx*W/2,0.48,z),(sx*W/2,0.62,z),0.012,"krom",6)
    p.box((0,0.5,0.25),(W-0.04,0.03,L-0.55),"krom")
    p.box((0,0.58,0.25),(W-0.06,0.12,L-0.55),"carsaf",bevel=0.025)
    p.box((0,0.75,-L/2+0.33),(W-0.06,0.12,0.64),"carsaf",bevel=0.025,rx=0.45)
    p.box((0,0.92,-L/2+0.18),(0.5,0.1,0.3),"yastik",bevel=0.04,rx=0.45)
    for sz in (-1,1):
        p.tube((-W/2,0.48,sz*L/2),(W/2,0.48,sz*L/2),0.02,"krom",8)
    return p

def ilac_dolabi():
    p=P("ilac_dolabi"); W=0.7; H=1.85; D=0.48
    p.box((0,H/2+0.06,0),(W,H,D),"beyaz_emaye",bevel=0.012)
    p.box((0,H/2+0.06,D/2+0.005),(W-0.04,H-0.04,0.012),"beyaz_emaye",bevel=0.004)
    p.box((W/2-0.06,H*0.55,D/2+0.025),(0.02,0.18,0.025),"krom")
    # kırmızı hilal
    p.cyl((0.0,H*0.8,D/2+0.014),0.11,0.006,"kirmizi",24,axis='z')
    p.cyl((0.035,H*0.8,D/2+0.018),0.09,0.006,"beyaz_emaye",24,axis='z')
    for sx in (-1,1):
        for sz in (-1,1):
            p.cyl((sx*(W/2-0.06),0.03,sz*(D/2-0.06)),0.03,0.025,"lastik",10,axis='x')
    return p

def berber_koltugu():
    p=P("berber_koltugu")
    p.cyl((0,0.03,0),0.3,0.06,"krom",24)
    p.cyl((0,0.3,0),0.07,0.5,"krom",16,r2=0.06)
    p.box((0,0.58,0.03),(0.55,0.14,0.52),"beyaz_emaye",bevel=0.04)
    p.box((0,0.98,-0.26),(0.52,0.72,0.12),"beyaz_emaye",bevel=0.05,rx=-0.18)
    p.box((0,1.42,-0.34),(0.26,0.14,0.08),"beyaz_emaye",bevel=0.03,rx=-0.18)
    p.tube((0,1.3,-0.34),(0,1.38,-0.35),0.012,"krom",8)
    for sx in (-1,1):
        p.box((sx*0.32,0.82,0.04),(0.09,0.06,0.48),"beyaz_emaye",bevel=0.025)
        p.tube((sx*0.32,0.62,0.22),(sx*0.32,0.8,0.22),0.018,"krom",8)
        p.tube((sx*0.32,0.62,-0.15),(sx*0.32,0.8,-0.15),0.018,"krom",8)
    p.box((0,0.32,0.42),(0.4,0.03,0.22),"krom",rx=0.6)
    p.tube((0,0.5,0.2),(0,0.36,0.36),0.015,"krom",8)
    return p

def ayna():
    p=P("ayna")
    p.box((0,0.0,0),(0.66,0.82,0.04),"beyaz_emaye",bevel=0.01)
    p.box((0,0.02,0.022),(0.56,0.66,0.004),"ayna")
    p.box((0,-0.47,0.06),(0.6,0.025,0.14),"cam")
    return p

def lavabo():
    p=P("lavabo")
    p.cyl((0,0.38,-0.06),0.09,0.76,"porselen",16,r2=0.07)
    p.box((0,0.82,0.0),(0.56,0.14,0.44),"porselen",bevel=0.05)
    p.box((0,0.885,0.03),(0.42,0.02,0.3),"krom")
    p.box((0,0.9,0.03),(0.4,0.02,0.28),"porselen")
    p.tube((0,0.89,-0.16),(0,1.03,-0.16),0.018,"krom",10)
    p.tube((0,1.03,-0.16),(0,1.0,-0.06),0.014,"krom",10)
    p.box((0,1.05,-0.16),(0.1,0.02,0.04),"krom")
    return p

def dus_kabini():
    p=P("dus_kabini"); W=0.9; H=2.0
    p.box((0,0.06,0),(W,0.12,W),"porselen",bevel=0.02)
    for sx in (-1,1):
        p.box((sx*(W/2-0.01),H/2+0.1,0),(0.02,H,W),"cam")
        p.box((sx*(W/2-0.01),H+0.1,0),(0.03,0.03,W),"krom")
        p.box((sx*(W/2-0.01),H/2+0.1,W/2-0.01),(0.03,H,0.03),"krom")
    p.box((0,H/2+0.1,-W/2+0.01),(W,H,0.02),"beyaz_emaye")
    p.box((-W/4,H/2+0.1,W/2-0.01),(W/2-0.02,H,0.012),"cam")
    p.box((W/4,H/2+0.1,W/2-0.03),(W/2-0.02,H,0.012),"cam")
    p.box((0,H+0.1,W/2-0.01),(W,0.03,0.03),"krom")
    p.box((0.05,1.0,W/2+0.003),(0.015,0.3,0.02),"krom")
    p.tube((0,1.0,-W/2+0.03),(0,1.95,-W/2+0.03),0.012,"krom",8)
    p.cyl((0,1.95,-W/2+0.12),0.09,0.02,"krom",16)
    return p

# ------------------------------------------------------------------ derslik / spor / kütüphane / çamaşır
def ogrenci_sirasi():
    p=P("ogrenci_sirasi")
    for sx in (-1,1):
        for sz in (-1,1):
            p.tube((sx*0.2,0.0,sz*0.2),(sx*0.21,0.44,sz*0.2),0.012,"gri_metal",8)
        p.tube((sx*0.2,0.44,-0.2),(sx*0.2,0.85,-0.24),0.012,"gri_metal",8)
    p.box((0,0.45,0),(0.44,0.025,0.42),"siyah_plastik",bevel=0.008)
    p.box((0,0.72,-0.24),(0.4,0.26,0.02),"siyah_plastik",bevel=0.008,rx=0.1)
    p.tube((0.22,0.44,0.1),(0.24,0.7,0.12),0.012,"gri_metal",8)
    p.box((0.18,0.72,0.2),(0.44,0.022,0.34),"ahsap_acik",bevel=0.006,ry=0.1)
    return p

def yazi_tahtasi():
    p=P("yazi_tahtasi"); W=1.6; H=1.0
    p.box((0,1.25,0),(W,H,0.03),"tahta_beyaz")
    p.box((0,1.25,-0.012),(W+0.04,H+0.04,0.03),"gri_metal")
    p.box((0,0.73,0.04),(W*0.6,0.02,0.06),"gri_metal")
    for sx in (-1,1):
        p.tube((sx*(W/2+0.04),0.06,0),(sx*(W/2+0.04),1.85,0),0.02,"gri_metal",8)
        p.tube((sx*(W/2+0.04),0.06,-0.3),(sx*(W/2+0.04),0.06,0.3),0.02,"gri_metal",8)
        for sz in (-1,1):
            p.cyl((sx*(W/2+0.04),0.03,sz*0.3),0.03,0.03,"lastik",10,axis='x')
    return p

def agirlik_sehpasi():
    p=P("agirlik_sehpasi")
    p.box((0,0.45,0.15),(0.3,0.08,1.1),"deri_siyah",bevel=0.02)
    for z in (-0.3,0.6):
        p.tube((0,0.0,z),(0,0.41,z),0.025,"siyah_plastik",8)
        p.tube((-0.25,0.0,z),(0.25,0.0,z),0.025,"siyah_plastik",8)
    for sx in (-1,1):
        p.tube((sx*0.45,0.0,-0.45),(sx*0.45,1.15,-0.45),0.03,"siyah_plastik",8)
        p.tube((sx*0.45,0.0,-0.75),(sx*0.45,0.0,-0.15),0.025,"siyah_plastik",8)
        p.box((sx*0.45,1.05,-0.4),(0.06,0.05,0.12),"siyah_plastik")
    p.tube((-0.85,1.1,-0.42),(0.85,1.1,-0.42),0.014,"krom",10)
    for sx in (-1,1):
        for k,r in enumerate((0.22,0.17)):
            p.cyl((sx*(0.62+k*0.05),1.1,-0.42),r,0.04,"siyah_plastik",20,axis='x')
            p.cyl((sx*(0.62+k*0.05),1.1,-0.42),0.03,0.045,"krom",10,axis='x')
    return p

def kum_torbasi():
    p=P("kum_torbasi")
    p.cyl((0,1.1,0),0.18,1.0,"kirmizi",18)
    p.sphere((0,0.6,0),0.18,"kirmizi",sy=0.3,seg=16)
    p.cyl((0,1.62,0),0.17,0.05,"siyah_plastik",18)
    for k in range(4):
        a=k*math.pi/2
        p.tube((math.cos(a)*0.15,1.64,math.sin(a)*0.15),(0,1.95,0),0.006,"krom",6)
    p.tube((0,1.95,0),(0,2.3,0),0.008,"krom",6)
    p.cyl((0,0.85,0),0.182,0.06,"siyah_plastik",18)
    return p

def kitaplik():
    p=P("kitaplik"); W=1.2; H=2.0; D=0.4
    p.box((0,H/2,-D/2+0.01),(W,H,0.02),"ahsap_acik")
    for sx in (-1,1): p.box((sx*(W/2-0.015),H/2,0),(0.03,H,D),"ahsap_acik",bevel=0.004)
    p.box((0,H-0.015,0),(W+0.04,0.03,D+0.02),"ahsap_acik",bevel=0.006)
    p.box((0,0.3,0),(W-0.03,0.6,D-0.02),"ahsap_acik")
    for sx in (-1,1):
        p.box((sx*W/4,0.3,D/2+0.004),(W/2-0.03,0.56,0.01),"ahsap_koyu",bevel=0.004)
    import random
    rng=random.Random(7)
    for lv in range(4):
        y=0.62+lv*0.34
        p.box((0,y,0),(W-0.03,0.02,D-0.02),"ahsap_acik")
        x=-W/2+0.05
        while x < W/2-0.06:
            bw=rng.uniform(0.025,0.05); bh=rng.uniform(0.2,0.29)
            p.box((x+bw/2,y+0.01+bh/2,0.02),(bw-0.003,bh,0.26),"kitap%d"%rng.randint(1,4))
            x+=bw
    return p

def camasir_makinesi():
    p=P("camasir_makinesi"); W=0.6; H=0.85; D=0.6
    p.box((0,H/2,0),(W,H,D),"gri_metal",bevel=0.02)
    p.box((0,H-0.06,D/2+0.006),(W-0.03,0.1,0.01),"siyah_plastik")
    p.cyl((0.2,H-0.06,D/2+0.015),0.03,0.02,"krom",12,axis='z')
    p.box((-0.15,H-0.06,D/2+0.013),(0.14,0.04,0.004),"ekran")
    p.cyl((0,0.4,D/2+0.01),0.2,0.03,"krom",28,axis='z')
    p.cyl((0,0.4,D/2+0.02),0.16,0.02,"cam",28,axis='z')
    p.box((0,0.03,0),(W-0.02,0.06,D-0.02),"siyah_plastik")
    return p

# ------------------------------------------------------------------ askerî
def silah_rafi():
    p=P("silah_rafi"); L=1.3; H=1.3
    p.box((0,0.05,0),(L,0.1,0.5),"haki_metal",bevel=0.01)
    for sx in (-1,1):
        p.box((sx*(L/2-0.03),H/2,0),(0.05,H,0.08),"haki_metal")
        p.box((sx*(L/2-0.03),0.08,0),(0.08,0.05,0.7),"haki_metal")
    p.box((0,H-0.03,0),(L,0.05,0.1),"haki_metal")
    p.box((0,0.11,0.1),(L-0.06,0.04,0.2),"haki_metal")
    for k in range(6):
        x=-L/2+0.14+k*0.2
        p.box((x,H-0.07,0.06),(0.05,0.04,0.1),"siyah_plastik")
        p.box((x,0.15,0.1),(0.06,0.06,0.12),"lastik")
    p.box((0,H-0.03,0.06),(L-0.08,0.015,0.02),"krom")
    return p

def cephane_sandigi():
    p=P("cephane_sandigi"); L=0.8; H=0.38; D=0.42
    p.box((0,H/2,0),(L,H,D),"haki_metal",bevel=0.012)
    p.box((0,H+0.01,0),(L-0.04,0.02,D-0.04),"haki_metal",bevel=0.005)
    for sx in (-1,1):
        p.box((sx*(L/2+0.012),H*0.6,0),(0.02,0.05,0.18),"siyah_plastik")
        p.box((sx*(L/2-0.12),H*0.5,D/2+0.01),(0.05,0.12,0.02),"gri_metal")
    p.box((0,H*0.55,D/2+0.004),(0.42,0.09,0.004),"sari_stensil")
    p.box((0,H*0.35,D/2+0.004),(0.24,0.04,0.004),"sari_stensil")
    for k in range(3):
        p.box((-0.25+k*0.25,H+0.015,0),(0.06,0.012,D-0.02),"haki_metal")
    return p

def harita_masasi():
    p=P("harita_masasi"); L=1.9; D=1.2; H=0.92
    p.box((0,H-0.04,0),(L,0.08,D),"haki_metal",bevel=0.01)
    p.box((0,H+0.003,0),(L-0.1,0.006,D-0.1),"harita")
    for sx in (-1,1):
        for sz in (-1,1):
            p.box((sx*(L/2-0.1),(H-0.08)/2,sz*(D/2-0.1)),(0.07,H-0.08,0.07),"haki_metal",rz=sx*0.12)
        p.box((sx*(L/2-0.13),0.25,0),(0.05,0.05,D-0.15),"haki_metal")
    p.box((0,0.25,0),(L-0.25,0.05,0.05),"haki_metal")
    # taktik işaretler
    for k,(x,z,m) in enumerate([(-0.5,0.2,"kirmizi"),(0.1,-0.25,"mavi_plastik"),(0.45,0.15,"kirmizi"),(-0.2,-0.1,"mavi_plastik"),(0.7,-0.3,"sari_stensil")]):
        p.box((x,H+0.025,z),(0.06,0.04,0.06),m,bevel=0.008)
    p.box((-0.75,H+0.012,0.4),(0.3,0.02,0.04),"pirinc",ry=0.4)
    return p

def harekat_konsolu():
    p=P("harekat_konsolu"); L=1.7; D=0.8; H=0.76
    p.box((0,H-0.025,0),(L,0.05,D),"haki_metal",bevel=0.01)
    for sx in (-1,1):
        p.box((sx*(L/2-0.04),(H-0.05)/2,0),(0.06,H-0.05,D-0.06),"haki_metal")
    p.box((0.45,H*0.45,0.0),(0.45,H*0.8,D-0.1),"haki_metal",bevel=0.005)
    for k in range(3):
        p.box((0.45,0.15+k*0.18,D/2-0.04),(0.38,0.14,0.02),"haki_metal",bevel=0.004)
    for k,ang in enumerate((0.35,0.0,-0.35)):
        x=(k-1)*0.52
        p.box((x,H+0.03,-0.18),(0.16,0.012,0.12),"siyah_plastik")
        p.box((x,H+0.12,-0.2),(0.04,0.18,0.03),"siyah_plastik")
        p.box((x,H+0.33,-0.2),(0.5,0.3,0.025),"siyah_plastik",ry=ang)
        p.box((x+0.0,H+0.33,-0.186),(0.46,0.26,0.004),"ekran",ry=ang)
    p.box((0,H+0.012,0.15),(0.45,0.02,0.15),"siyah_plastik")
    p.box((0.35,H+0.012,0.18),(0.07,0.02,0.11),"siyah_plastik")
    # tepe göstergesi
    p.box((0,H+0.8,-0.32),(0.6,0.4,0.08),"haki_metal",bevel=0.01)
    p.box((0,H+0.8,-0.278),(0.5,0.3,0.004),"ekran")
    for k in range(6):
        p.box((-0.22+k*0.09,H+0.62,-0.276),(0.03,0.03,0.006),"led_yesil" if k%2 else "led_kirmizi")
    p.tube((0,H+0.48,-0.32),(0,H+0.6,-0.32),0.02,"haki_metal",8)
    return p

def telsiz_dolabi():
    p=P("telsiz_dolabi"); W=0.8; H=1.9; D=0.65
    p.box((0,H/2,0),(W,H,D),"siyah_plastik",bevel=0.01)
    for k in range(7):
        y=0.2+k*0.24
        p.box((0,y,D/2+0.006),(W-0.08,0.2,0.012),"haki_metal",bevel=0.004)
        for j in range(5):
            p.box((-0.28+j*0.09,y+0.04,D/2+0.015),(0.025,0.025,0.008),"led_yesil" if (j+k)%3 else "led_kirmizi")
        for j in range(3):
            p.cyl((0.12+j*0.08,y-0.03,D/2+0.02),0.02,0.02,"krom",10,axis='z')
        p.box((-0.15,y-0.04,D/2+0.013),(0.18,0.06,0.004),"ekran")
    p.tube((0.3,H,0.0),(0.3,H+0.5,0.0),0.008,"siyah_plastik",6)
    p.box((0,0.03,0),(W-0.02,0.06,D-0.02),"gri_metal")
    return p

def kantin_tezgahi():
    p=P("kantin_tezgahi"); L=1.6; H=1.0; D=0.7
    p.box((0,0.45,0),(L,0.9,D),"haki_metal",bevel=0.01)
    p.box((0,0.92,0),(L+0.04,0.04,D+0.04),"ahsap_acik",bevel=0.006)
    p.box((0,1.12,0.05),(L-0.1,0.36,D-0.2),"cam")
    for sx in (-1,1): p.box((sx*(L/2-0.05),1.12,0.05),(0.03,0.38,D-0.18),"krom")
    p.box((0,1.31,0.05),(L-0.06,0.02,D-0.16),"krom")
    import random
    rng=random.Random(3)
    for k in range(18):
        x=-L/2+0.13+(k%9)*0.17; z=-0.05+(k//9)*0.2
        p.box((x,0.99,z),(0.12,0.1,0.08),rng.choice(["atistirmalik","kitap4","mavi_plastik","sari_stensil","kitap3"]))
    p.box((0,0.5,D/2+0.005),(L-0.1,0.35,0.01),"haki_metal",bevel=0.004)
    return p

PARCALAR = [ranza, dolap, komodin, sandik, yemek_masasi, bank, servis_tezgahi, ocak, calisma_masasi, buzdolabi,
    makam_masasi, makam_koltugu, misafir_koltugu, toplanti_masasi, sandalye, dosya_dolabi, vitrin, danisma,
    hasta_yatagi, ilac_dolabi, berber_koltugu, ayna, lavabo, dus_kabini,
    ogrenci_sirasi, yazi_tahtasi, agirlik_sehpasi, kum_torbasi, kitaplik, camasir_makinesi,
    silah_rafi, cephane_sandigi, harita_masasi, harekat_konsolu, telsiz_dolabi, kantin_tezgahi]

def kur(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    coll=bpy.data.collections.get("HIRT_AskeriyeMobilya") or bpy.data.collections.new("HIRT_AskeriyeMobilya")
    if coll.name not in bpy.context.scene.collection.children: bpy.context.scene.collection.children.link(coll)
    for o in list(coll.objects): bpy.data.objects.remove(o, do_unlink=True)
    res={}
    for i,f in enumerate(PARCALAR):
        pc=f(); ob=pc.finish(coll)
        res[ob.name]=len(ob.data.polygons)
        bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active=ob
        bpy.ops.export_scene.gltf(filepath=os.path.join(out_dir, ob.name+".glb"), use_selection=True, export_format='GLB', export_apply=True)
        ob.location = ((i%6)*2.8 - 7.0, -(i//6)*2.8 + 18.0, 0.0)
    return res

# ================================================================== v1.16: merdiven + kapı + dekor (Kling ref 9, 11)
COL.update({"terrazzo": (0.62,0.62,0.6,0.0,0.35), "siyah_mat": (0.03,0.03,0.03,0.0,0.7), "beyaz_boya": (0.9,0.9,0.88,0.0,0.6),
    "kapi_ahsap": (0.55,0.32,0.15,0.0,0.45), "mantar": (0.62,0.42,0.22,0.0,0.95), "kagit": (0.95,0.95,0.92,0.0,0.9),
    "yaprak": (0.12,0.42,0.1,0.0,0.7), "saksi": (0.86,0.8,0.68,0.0,0.4), "toprak": (0.2,0.13,0.08,0.0,1.0),
    "tablo_gok": (0.45,0.62,0.8,0.0,0.6), "tablo_dag": (0.32,0.42,0.3,0.0,0.6), "tablo_deniz": (0.15,0.32,0.5,0.0,0.4)})

FL_N=10; FL_T=0.36; FL_R=0.18; FL_W=2.6
def merdiven_kol():
    """Tek merdiven kolu: z=0'dan -z yönünde yükselir (10 basamak, 0.36 x 0.18)."""
    p=P("merdiven_kol")
    for i in range(FL_N):
        z0=-i*FL_T; y=(i+1)*FL_R
        p.box((0,y-0.09,z0-FL_T/2),(FL_W,0.18,FL_T),"terrazzo")
        p.box((0,y+0.004,z0-0.05),(FL_W-0.3,0.008,0.06),"siyah_mat")
        p.box((0,y-0.02,z0-0.005),(FL_W,0.04,0.012),"siyah_mat")
    # alt dolgu (eğik plaka) ve yan kiriş
    L=math.hypot(FL_N*FL_T, FL_N*FL_R); ang=math.atan2(FL_R,FL_T)
    p.box((0, FL_N*FL_R/2-0.17, -FL_N*FL_T/2),(FL_W,0.18,L),"beyaz_boya",rx=ang)
    for sx in (-1,1):
        p.box((sx*(FL_W/2+0.03), FL_N*FL_R/2+0.0, -FL_N*FL_T/2),(0.06,0.32,L),"siyah_mat",rx=ang)
    return p

def merdiven_korkuluk():
    """Kol boyunca siyah dikmeli korkuluk (eğimli), merdiven_kol ile aynı yerel eksende, x=0 çizgisinde."""
    p=P("merdiven_korkuluk")
    ang=math.atan2(FL_R,FL_T); H=0.95
    for i in range(FL_N*2+1):
        z=-i*FL_T/2; y=min(i/2.0,FL_N)*FL_R
        p.tube((0,y,z),(0,y+H,z),0.011,"siyah_mat",6)
    L=math.hypot(FL_N*FL_T, FL_N*FL_R)
    p.box((0, FL_N*FL_R/2+H, -FL_N*FL_T/2),(0.06,0.045,L+0.1),"siyah_mat",rx=ang,bevel=0.01)
    p.box((0, FL_N*FL_R/2+0.1, -FL_N*FL_T/2),(0.03,0.03,L),"siyah_mat",rx=ang)
    return p

def duvar_tirabzan():
    """Duvara tutturulmuş eğimli çelik tırabzan; duvar yüzü x=0, tırabzan +x tarafında."""
    p=P("duvar_tirabzan")
    ang=math.atan2(FL_R,FL_T)
    L=math.hypot(FL_N*FL_T, FL_N*FL_R)
    p.tube((0.07,0.9,0.2),(0.07,0.9+FL_N*FL_R,-FL_N*FL_T-0.2),0.022,"krom",10)
    for k in range(4):
        t=(k+0.5)/4.0
        z=-t*FL_N*FL_T; y=0.9+t*FL_N*FL_R
        p.tube((0.0,y-0.05,z),(0.07,y-0.01,z),0.008,"krom",6)
        p.cyl((0.004,y-0.05,z),0.03,0.008,"krom",10,axis='x')
    return p

def sahanlik_korkuluk():
    p=P("sahanlik_korkuluk"); W=2.6; H=0.95
    for k in range(13):
        x=-W/2+k*W/12
        p.tube((x,0,0),(x,H,0),0.011,"siyah_mat",6)
    p.box((0,H,0),(W+0.06,0.045,0.06),"siyah_mat",bevel=0.01)
    p.box((0,0.1,0),(W,0.03,0.03),"siyah_mat")
    return p

def kapi():
    """Kapı kanadı (0.95 x 2.15), menteşe x=0'da, kanat +x yönüne uzanır, ön yüz +z."""
    p=P("kapi"); W=0.95; H=2.15; T=0.045
    p.box((W/2,H/2,0),(W,H,T),"kapi_ahsap",bevel=0.004)
    for y0,h in ((0.15,0.85),(1.15,0.85)):
        for sz in (-1,1):
            p.box((W/2,y0+h/2,sz*(T/2+0.004)),(W-0.2,h,0.008),"kapi_ahsap",bevel=0.003)
            p.box((W/2,y0+h/2,sz*(T/2+0.009)),(W-0.28,h-0.08,0.004),"ahsap_koyu")
    for sz in (-1,1):
        p.box((W-0.08,1.0,sz*(T/2+0.02)),(0.03,0.06,0.03),"krom")
        p.box((W-0.13,1.03,sz*(T/2+0.04)),(0.12,0.02,0.02),"krom",bevel=0.006)
        p.cyl((W-0.08,0.88,sz*(T/2+0.006)),0.012,0.012,"krom",8,axis='z')
    for y in (0.3,1.85):
        p.cyl((0.0,y,0),0.012,0.1,"krom",8)
    return p

def kapi_kasasi():
    """1.0 m geniş, 2.25 m yüksek kapı boşluğu için beyaz kasa (duvar kalınlığı 0.18)."""
    p=P("kapi_kasasi"); W=1.0; H=2.25; D=0.26
    for sx in (-1,1):
        p.box((sx*(W/2+0.04),H/2,0),(0.08,H,D),"beyaz_boya",bevel=0.006)
        for sz in (-1,1):
            p.box((sx*(W/2+0.09),H/2,sz*(D/2+0.005)),(0.1,H+0.05,0.012),"beyaz_boya")
    p.box((0,H+0.04,0),(W+0.16,0.08,D),"beyaz_boya",bevel=0.006)
    for sz in (-1,1):
        p.box((0,H+0.09,sz*(D/2+0.005)),(W+0.3,0.1,0.012),"beyaz_boya")
    return p

def stor():
    """Pencere storu (1.8 x 1.5), arka yüz z=0 cama yaslanır, ön +z."""
    p=P("stor"); W=1.76; H=1.5
    p.box((0,H+0.03,0.03),(W+0.04,0.05,0.05),"beyaz_boya",bevel=0.008)
    for k in range(22):
        y=H-0.06-k*0.066
        p.box((0,y,0.03),(W,0.006,0.05),"beyaz_boya",rx=-0.25)
    for sx in (-1,1): p.tube((sx*0.5,0.03,0.04),(sx*0.5,H,0.04),0.002,"kagit",4)
    p.box((0,0.02,0.03),(W,0.02,0.04),"beyaz_boya")
    p.tube((W/2-0.05,H,0.06),(W/2-0.05,H*0.55,0.06),0.003,"kagit",4)
    return p

def yangin_tupu():
    p=P("yangin_tupu")
    p.cyl((0,0.3,0.1),0.075,0.5,"kirmizi",18)
    p.sphere((0,0.55,0.1),0.075,"kirmizi",sy=0.5,seg=14)
    p.cyl((0,0.62,0.1),0.022,0.06,"siyah_plastik",10)
    p.box((0.02,0.66,0.1),(0.08,0.02,0.03),"siyah_plastik")
    p.tube((-0.02,0.64,0.1),(-0.09,0.5,0.15),0.008,"siyah_plastik",6)
    p.tube((-0.09,0.5,0.15),(-0.09,0.2,0.17),0.008,"siyah_plastik",6)
    p.box((0,0.35,0.01),(0.1,0.25,0.02),"gri_metal")
    p.cyl((0,0.35,0.1),0.078,0.03,"siyah_plastik",18)
    p.box((0,0.32,0.176),(0.08,0.1,0.004),"kagit")
    return p

def duvar_saati():
    p=P("duvar_saati")
    p.cyl((0,0,0.025),0.16,0.05,"ahsap_koyu",28,axis='z')
    p.cyl((0,0,0.052),0.14,0.006,"kagit",28,axis='z')
    for k in range(12):
        a=k*math.pi/6
        p.box((math.sin(a)*0.12,math.cos(a)*0.12,0.057),(0.01,0.025,0.003),"siyah_mat",ry=0.0,rz=-a)
    p.box((0.0,0.045,0.06),(0.008,0.09,0.003),"siyah_mat")
    p.box((0.04,0.0,0.062),(0.08,0.006,0.003),"siyah_mat")
    p.cyl((0,0,0.058),0.17,0.004,"cam",28,axis='z')
    return p

def saksi_bitki():
    p=P("saksi_bitki")
    p.cyl((0,0.17,0),0.17,0.34,"saksi",18,r2=0.2)
    p.cyl((0,0.33,0),0.18,0.02,"toprak",18)
    p.tube((0,0.33,0),(0.02,1.0,0.02),0.02,"ahsap_koyu",6)
    import random
    rng=random.Random(5)
    for k in range(26):
        a=rng.uniform(0,6.28); h=rng.uniform(0.75,1.45); r=rng.uniform(0.05,0.32)*(1.5-h*0.6)
        p.sphere((math.cos(a)*r,h,math.sin(a)*r),0.07,"yaprak",sx=1.0,sy=0.35,sz=0.6,seg=8)
    return p

def pano():
    p=P("pano"); W=0.9; H=0.65
    p.box((0,0,0.01),(W,H,0.02),"mantar")
    for sx in (-1,1):
        p.box((sx*(W/2+0.015),0,0.015),(0.03,H+0.06,0.03),"ahsap_acik")
    for sy in (-1,1):
        p.box((0,sy*(H/2+0.015),0.015),(W+0.06,0.03,0.03),"ahsap_acik")
    for (x,y,w,h) in ((-0.25,0.12,0.2,0.27),(0.05,0.15,0.2,0.2),(0.28,-0.05,0.2,0.27),(-0.15,-0.17,0.24,0.18)):
        p.box((x,y,0.023),(w,h,0.003),"kagit")
        p.sphere((x,y+h/2-0.02,0.028),0.01,"kirmizi",seg=6)
    return p

def cop_kovasi():
    p=P("cop_kovasi")
    p.cyl((0,0.2,0),0.14,0.4,"krom",18,r2=0.16)
    p.cyl((0,0.4,0),0.165,0.02,"krom",18)
    return p

def tablo():
    """Genel manzara tablosu (gerçek kişi portresi yok)."""
    p=P("tablo"); W=0.8; H=0.6
    p.box((0,0,0.02),(W+0.1,H+0.1,0.04),"ahsap_koyu",bevel=0.01)
    p.box((0,0,0.041),(W-0.02,H-0.02,0.004),"kagit")
    p.box((0,0.12,0.044),(W-0.12,H*0.4,0.003),"tablo_gok")
    p.box((0,-0.04,0.046),(W-0.12,0.14,0.003),"tablo_dag")
    p.box((0,-0.18,0.046),(W-0.12,0.12,0.003),"tablo_deniz")
    return p

PARCALAR2 = [merdiven_kol, merdiven_korkuluk, duvar_tirabzan, sahanlik_korkuluk, kapi, kapi_kasasi, stor,
    yangin_tupu, duvar_saati, saksi_bitki, pano, cop_kovasi, tablo]

def kur2(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    coll=bpy.data.collections.get("HIRT_AskeriyeMobilya2") or bpy.data.collections.new("HIRT_AskeriyeMobilya2")
    if coll.name not in bpy.context.scene.collection.children: bpy.context.scene.collection.children.link(coll)
    for o in list(coll.objects): bpy.data.objects.remove(o, do_unlink=True)
    res={}
    for i,f in enumerate(PARCALAR2):
        pc=f(); ob=pc.finish(coll)
        res[ob.name]=len(ob.data.polygons)
        bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active=ob
        bpy.ops.export_scene.gltf(filepath=os.path.join(out_dir, ob.name+".glb"), use_selection=True, export_format='GLB', export_apply=True)
        ob.location = ((i%6)*2.8 - 7.0, -(i//6)*2.8 - 2.0, 0.0)
    return res
