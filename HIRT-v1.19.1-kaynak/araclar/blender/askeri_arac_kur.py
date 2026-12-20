# HIRT askeri araçlar: Blender'da prosedürel model + GLB export.
# Koordinatlar Godot cinsinden yazılır: x=sağ, y=yukarı, z=ileri. Blender'a (x,-z,y) olarak çevrilir.
import bpy, bmesh, math, os
from mathutils import Vector, Matrix

MATS = {
 "olive": (0.30,0.33,0.18,0.0,0.7), "olive_dark": (0.20,0.22,0.12,0.0,0.75), "canvas": (0.52,0.47,0.33,0.0,0.95),
 "tire": (0.03,0.03,0.03,0.0,0.92), "rim": (0.26,0.28,0.16,0.3,0.6), "glass": (0.05,0.08,0.1,0.2,0.05),
 "black": (0.02,0.02,0.02,0.0,0.6), "metal": (0.45,0.46,0.47,0.9,0.35), "light": (0.95,0.92,0.75,0.0,0.2),
 "red": (0.75,0.04,0.05,0.0,0.5), "white": (0.95,0.95,0.95,0.0,0.5), "lamp_red": (0.6,0.02,0.02,0.0,0.3)}

def mat(n):
    m = bpy.data.materials.get(n)
    if m is None:
        m = bpy.data.materials.new(n); m.use_nodes = True
        r,g,b,me,ro = MATS[n]; bs = m.node_tree.nodes.get("Principled BSDF")
        bs.inputs["Base Color"].default_value = (r,g,b,1); bs.inputs["Metallic"].default_value = me; bs.inputs["Roughness"].default_value = ro
    return m

def G(x,y,z): return Vector((x,-z,y))

class V:
    def __init__(s, name):
        s.name=name; s.bm=bmesh.new(); s.mats=[]
    def mi(s,n):
        if n not in s.mats: s.mats.append(n)
        return s.mats.index(n)
    def _faces(s, verts, faces, m):
        vs=[s.bm.verts.new(v) for v in verts]
        for f in faces:
            try:
                fa=s.bm.faces.new([vs[i] for i in f]); fa.material_index=s.mi(m)
            except ValueError: pass
    def profile(s, pts, x0, x1, m, bevel=0.0):
        """Yan profil (z,y) noktaları, x0..x1 genişliğinde ekstrüzyon."""
        n=len(pts); verts=[]
        for x in (x0,x1):
            for (z,y) in pts: verts.append(G(x,y,z))
        faces=[list(range(n))[::-1], list(range(n,2*n))]
        for i in range(n):
            j=(i+1)%n; faces.append([i,j,n+j,n+i])
        # ön/arka kapak üçgenleme bmesh ngon olarak bırakılır
        s._faces(verts,faces,m)
    def box(s, c, sz, m, rx=0.0, ry=0.0):
        cx,cy,cz=c; hx,hy,hz=sz[0]/2,sz[1]/2,sz[2]/2
        R=Matrix.Rotation(ry,3,'Y')@Matrix.Rotation(rx,3,'X')
        pts=[]
        for dx,dy,dz in [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]:
            p=R@Vector((dx*hx,dy*hy,dz*hz)); pts.append(G(cx+p.x,cy+p.y,cz+p.z))
        s._faces(pts,[[0,3,2,1],[4,5,6,7],[0,1,5,4],[2,3,7,6],[1,2,6,5],[0,4,7,3]],m)
    def cyl_x(s, c, r, w, m, seg=20, r2=None):
        """X eksenli silindir (tekerlek gibi)."""
        r2=r if r2 is None else r2; cx,cy,cz=c; verts=[]
        for k,(x,rr) in enumerate(((cx-w/2,r),(cx+w/2,r2))):
            for i in range(seg):
                a=2*math.pi*i/seg; verts.append(G(x,cy+math.sin(a)*rr,cz+math.cos(a)*rr))
        faces=[list(range(seg))[::-1], list(range(seg,2*seg))]
        for i in range(seg):
            j=(i+1)%seg; faces.append([i,j,seg+j,seg+i])
        s._faces(verts,faces,m)
    def cyl_y(s, c, r, h, m, seg=16, r2=None):
        r2=r if r2 is None else r2; cx,cy,cz=c; verts=[]
        for (y,rr) in ((cy-h/2,r),(cy+h/2,r2)):
            for i in range(seg):
                a=2*math.pi*i/seg; verts.append(G(cx+math.cos(a)*rr,y,cz+math.sin(a)*rr))
        faces=[list(range(seg)), list(range(seg,2*seg))[::-1]]
        for i in range(seg):
            j=(i+1)%seg; faces.append([seg+i,seg+j,j,i])
        s._faces(verts,faces,m)
    def cyl_z(s, c, r, l, m, seg=12):
        cx,cy,cz=c; verts=[]
        for z in (cz-l/2,cz+l/2):
            for i in range(seg):
                a=2*math.pi*i/seg; verts.append(G(cx+math.cos(a)*r,cy+math.sin(a)*r,z))
        faces=[list(range(seg))[::-1], list(range(seg,2*seg))]
        for i in range(seg):
            j=(i+1)%seg; faces.append([i,j,seg+j,seg+i])
        s._faces(verts,faces,m)
    def wheel(s, x, z, r, w, rimm="rim"):
        s.cyl_x((x,r,z), r, w, "tire", 24)
        s.cyl_x((x,r,z), r*0.93, w*1.04, "tire", 24)  # yanak
        side = 1 if x>0 else -1
        s.cyl_x((x+side*w*0.5,r,z), r*0.55, 0.03, rimm, 16)
        s.cyl_x((x+side*w*0.53,r,z), r*0.18, 0.04, "olive_dark", 8)
        for i in range(8):
            a=2*math.pi*i/8
            s.box((x+side*w*0.54, r+math.sin(a)*r*0.38, z+math.cos(a)*r*0.38), (0.02,0.04,0.04), "metal")
        # diş tırtılları
        for i in range(18):
            a=2*math.pi*i/18
            s.box((x, r+math.sin(a)*r*1.0, z+math.cos(a)*r*1.0), (w*0.96,0.05,0.07), "tire", rx=-a)
    def flag(s, x, y, z, side):
        s.box((x,y,z),(0.01,0.2,0.3),"red")
        s.cyl_x((x+side*0.006,y,z-0.02),0.055,0.004,"white",12)
        s.cyl_x((x+side*0.008,y,z-0.005),0.045,0.004,"red",12)
    def finish(s, coll):
        me=bpy.data.meshes.new(s.name); bmesh.ops.remove_doubles(s.bm, verts=s.bm.verts, dist=0.0001)
        bmesh.ops.recalc_face_normals(s.bm, faces=s.bm.faces)
        s.bm.to_mesh(me); s.bm.free()
        for n in s.mats: me.materials.append(mat(n))
        ob=bpy.data.objects.new(s.name, me); coll.objects.link(ob)
        for p in me.polygons: p.use_smooth=False
        return ob

def jeep():
    v=V("askeri_jip"); W=1.0
    v.profile([(2.3,0.55),(2.35,0.95),(2.2,1.08),(1.25,1.15),(0.8,1.15),(0.8,0.55)], -0.92,0.92,"olive")  # kaput
    v.profile([(0.8,0.55),(0.8,1.15),(0.55,1.85),(-0.55,1.88),(-0.6,1.15),(-0.6,0.55)], -0.95,0.95,"olive")  # kabin
    v.profile([(-0.6,0.55),(-0.6,1.15),(-2.25,1.15),(-2.3,0.55)], -0.97,0.97,"olive")  # kasa
    v.box((0,0.42,0),(1.7,0.22,4.2),"olive_dark")  # şasi
    v.box((0,1.16,-1.45),(1.8,0.04,1.6),"olive_dark")
    # camlar
    v.box((0,1.5,0.69),(1.7,0.55,0.04),"glass",rx=-0.4)
    for sx in (-1,1):
        v.box((sx*0.955,1.5,0.1),(0.02,0.48,0.95),"glass")
        v.box((sx*0.96,0.85,0.1),(0.02,0.04,1.1),"olive_dark")
        v.box((sx*0.99,0.95,0.05),(0.02,0.04,0.15),"black")  # kapı kolu
        # çamurluk kemerleri
        for z in (1.55,-1.45):
            v.box((sx*1.0,0.98,z),(0.14,0.08,1.05),"olive_dark")
        v.flag(sx*0.97,0.92,1.6 if False else -0.05,sx) if False else None
        # arka korkuluk
        v.box((sx*0.9,1.55,-1.45),(0.05,0.05,1.6),"olive_dark")
        for z in (-0.7,-1.45,-2.2):
            v.box((sx*0.9,1.36,z),(0.05,0.4,0.05),"olive_dark")
        v.box((sx*0.9,1.36,-1.45),(0.03,0.03,1.6),"olive_dark")
        v.wheel(sx*0.88, 1.5, 0.42, 0.32)
        v.wheel(sx*0.88, -1.45, 0.42, 0.32)
        v.box((sx*1.0,1.85,0.62),(0.05,0.12,0.1),"black")  # ayna
    v.box((0,1.55,-2.2),(1.8,0.05,0.05),"olive_dark")
    # ızgara, farlar, tampon
    v.box((0,0.85,2.36),(1.2,0.3,0.03),"black")
    for i in range(7): v.box((-0.45+i*0.15,0.85,2.37),(0.03,0.28,0.02),"olive_dark")
    for sx in (-1,1):
        v.cyl_z((sx*0.68,0.88,2.36),0.1,0.05,"light",14); v.cyl_z((sx*0.68,0.88,2.34),0.12,0.04,"olive_dark",14)
        v.box((sx*0.8,0.75,-2.31),(0.12,0.08,0.03),"lamp_red")
    v.box((0,0.55,2.42),(1.9,0.18,0.14),"olive_dark"); v.box((0,0.55,-2.32),(1.9,0.18,0.12),"olive_dark")
    v.cyl_y((0.75,1.75,-2.0),0.012,1.4,"black",6)  # anten
    v.box((-0.85,1.0,-2.28),(0.25,0.4,0.1),"olive_dark")  # yedek bidon
    v.box((0,1.9,0.0),(1.75,0.05,1.2),"olive_dark")  # tavan
    # bayrak (kapı)
    for sx in (-1,1):
        v.box((sx*0.962,1.05,0.15),(0.006,0.14,0.22),"red")
        v.cyl_x((sx*0.966,1.05,0.13),0.04,0.004,"white",12); v.cyl_x((sx*0.968,1.05,0.145),0.033,0.004,"red",12)
    return v

def truck():
    v=V("askeri_kamyon")
    v.box((0,0.75,-0.2),(1.1,0.3,7.6),"olive_dark")  # şasi
    v.profile([(3.95,0.95),(4.0,1.55),(3.9,2.85),(2.45,2.9),(2.35,0.95)], -1.22,1.22,"olive")  # kabin
    v.box((0,0.85,4.05),(2.4,0.35,0.25),"olive_dark")  # tampon
    v.box((0,1.25,3.99),(1.5,0.45,0.04),"black")
    for i in range(9): v.box((-0.6+i*0.15,1.25,4.0),(0.04,0.4,0.03),"olive_dark")
    v.box((0,2.35,3.97),(2.2,0.75,0.04),"glass",rx=-0.08)
    v.box((0,2.35,3.985),(0.06,0.75,0.04),"olive_dark",rx=-0.08)
    for sx in (-1,1):
        v.box((sx*1.225,2.3,3.2),(0.02,0.55,0.8),"glass")
        v.box((sx*1.26,1.7,3.3),(0.04,0.04,0.3),"black")
        v.box((sx*1.35,2.4,3.75),(0.06,0.35,0.12),"black")
        v.cyl_z((sx*0.85,1.05,4.06),0.11,0.05,"light",14)
        v.box((sx*1.23,1.8,3.0),(0.006,0.18,0.27),"red")
        v.cyl_x((sx*1.234,1.8,2.98),0.05,0.004,"white",12); v.cyl_x((sx*1.236,1.8,2.995),0.04,0.004,"red",12)
        # yakıt deposu, basamak
        v.cyl_z((sx*0.95,1.0,1.8),0.28,1.0,"olive_dark",14)
        v.box((sx*1.2,0.65,2.9),(0.3,0.05,0.5),"metal")
        for z in (3.15,-1.45,-2.95):
            v.wheel(sx*1.02, z, 0.55, 0.42)
        v.box((sx*1.22,1.25,-2.2),(0.04,0.05,3.0),"olive_dark")  # çamurluk
        v.box((sx*1.24,0.8,-0.2),(0.03,0.3,0.9),"olive_dark")
    v.box((0,2.95,3.2),(2.3,0.12,1.4),"olive_dark")
    # kasa
    v.box((0,1.25,-1.3),(2.5,0.16,5.2),"olive_dark")
    for sx in (-1,1): v.box((sx*1.24,1.6,-1.3),(0.04,0.55,5.2),"olive")
    v.box((0,1.6,-3.88),(2.5,0.55,0.04),"olive"); v.box((0,1.6,1.28),(2.5,0.55,0.04),"olive")
    # branda
    pts=[(1.3,1.88),(1.3,3.05),(1.25,3.2),(-3.85,3.2),(-3.9,3.05),(-3.9,1.88)]
    v.profile(pts,-1.27,1.27,"canvas")
    for z in (0.6,-0.6,-1.8,-3.0):
        v.box((0,3.21,z),(2.56,0.03,0.07),"olive_dark")
        for sx in (-1,1): v.box((sx*1.275,2.55,z),(0.02,1.3,0.06),"canvas")
    for sx in (-1,1): v.box((sx*0.8,0.9,-3.95),(0.15,0.1,0.03),"lamp_red")
    v.cyl_y((1.0,3.5,2.6),0.012,1.3,"black",6)
    return v

def apc():
    v=V("zirhli_arac")
    # V gövde yan profili
    pts=[(3.55,1.05),(3.0,0.6),(-3.2,0.6),(-3.5,1.0),(-3.5,1.95),(-3.3,2.15),(2.0,2.15),(3.25,1.55)]
    v.profile(pts,-1.05,1.05,"olive")
    # yan eğimli plakalar
    for sx in (-1,1):
        x0=sx*1.05; x1=sx*1.3
        v.profile([(3.2,1.1),(2.9,0.7),(-3.1,0.7),(-3.35,1.1),(-3.35,1.75),(1.9,1.75),(3.0,1.45)], min(x0,x1),max(x0,x1),"olive")
        v.box((sx*1.18,1.95,-0.6),(0.25,0.4,5.0),"olive",rx=0.0)
    v.box((0,0.52,-0.2),(1.6,0.25,5.6),"olive_dark")
    # tekerlekler
    for sx in (-1,1):
        for z in (2.15,-0.75,-2.2):
            v.wheel(sx*1.15, z, 0.55, 0.48)
        # zırh panelleri / kapaklar
        for z in (0.9,-0.3,-1.5,-2.6):
            v.box((sx*1.31,1.45,z),(0.04,0.32,0.5),"olive_dark")
        v.box((sx*1.31,1.55,1.6),(0.04,0.4,0.45),"glass")
        v.box((sx*1.33,1.35,2.6),(0.006,0.16,0.24),"red")
        v.cyl_x((sx*1.337,1.35,2.58),0.045,0.004,"white",12); v.cyl_x((sx*1.339,1.35,2.595),0.036,0.004,"red",12)
        v.cyl_z((sx*0.75,1.3,3.42),0.08,0.05,"light",12)
        v.box((sx*1.32,2.05,2.6),(0.06,0.22,0.1),"black")
    # ön cam blokları
    v.box((0,1.95,2.35),(1.4,0.3,0.04),"glass",rx=-0.9)
    # kule
    v.cyl_y((0,2.4,-0.4),0.62,0.5,"olive",16,0.55)
    v.box((0,2.4,0.1),(0.6,0.35,0.5),"olive")
    v.cyl_z((0,2.45,0.95),0.05,1.4,"olive_dark",10)
    v.cyl_z((0,2.45,1.62),0.07,0.12,"black",10)
    v.box((0.35,2.75,-0.4),(0.12,0.1,0.25),"glass")
    v.cyl_y((-0.4,2.72,-0.6),0.18,0.12,"olive_dark",12)
    # arka kapı, egzoz, anten
    v.box((0,1.4,-3.51),(1.1,1.0,0.04),"olive_dark")
    v.box((0,1.4,-3.53),(0.05,0.9,0.03),"black")
    v.cyl_y((-0.9,2.8,-3.0),0.012,1.3,"black",6); v.cyl_y((0.9,2.8,-3.0),0.012,1.0,"black",6)
    for sx in (-1,1): v.box((sx*0.8,1.9,-3.52),(0.12,0.1,0.03),"lamp_red")
    # tavan kapakları
    for z in (-1.6,-2.5):
        v.cyl_y((0,2.18,z),0.3,0.06,"olive_dark",14)
    return v

def kur(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    coll=bpy.data.collections.get("HIRT_AskeriAraclar") or bpy.data.collections.new("HIRT_AskeriAraclar")
    if coll.name not in bpy.context.scene.collection.children: bpy.context.scene.collection.children.link(coll)
    for o in list(coll.objects): bpy.data.objects.remove(o, do_unlink=True)
    res={}
    for i,f in enumerate((jeep,truck,apc)):
        v=f(); ob=v.finish(coll); ob.location.x = i*4.0 - 4.0
        res[ob.name]=len(ob.data.polygons)
        bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active=ob
        loc=ob.location.copy(); ob.location=(0,0,0)
        bpy.ops.export_scene.gltf(filepath=os.path.join(out_dir, ob.name+".glb"), use_selection=True, export_format='GLB', export_apply=True)
        ob.location=loc
    return res
