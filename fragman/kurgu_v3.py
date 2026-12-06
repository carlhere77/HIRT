#!/usr/bin/env python3
"""HIRT fragman kurgusu v3 — gerçek oyun kayıtlarından (Trailer Director v0.90.1 kare kaydı).
Kullanım: python3 kurgu_v3.py steam|dikey
Yalnızca gerçek oyun görüntüsü + kodla çizilmiş logo kartı. Müzik: muzik_sentez.py (özgün, geçici).
"""
import json, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

MOD = sys.argv[1] if len(sys.argv) > 1 else "steam"
SRC = "/mnt/user-data/uploads/HIRT-v0.24.3-Yeni/HIRT_Fragman/cikti_v3/"
FPS = 60
W, H = (1920, 1080) if MOD == "steam" else (1080, 1920)
WORK = f"/home/claude/fragman_kurgu/{MOD}_parca"
os.makedirs(WORK, exist_ok=True)
tl = {s["id"]: s for s in json.load(open(SRC + f"{MOD}_timeline.json"))["shots"]}
VIDEO = SRC + f"{MOD}_ham.mp4"
FONT = "/usr/share/fonts/opentype/inter/"

# (çekim id, çıkış süresi sn, kaynakta başlangıç sn)
KLING = os.environ.get("KLING") == "1" and MOD == "steam"
SURUM = "v2_kling" if KLING else "v1"
if MOD == "steam":
    KURGU = [
        ("14_sahilkent_hava", 5.0, 0.6), ("01_kus_bakisi", 3.0, 1.2), ("02_cay_ocagi", 4.0, 0.0),
        ("03_minare", 3.0, 0.3), ("04_hirt_yuruyus", 5.0, 0.0), ("21_yakin_plan", 4.0, 0.0),
        ("05_necmi", 4.0, 0.2), ("12_ekip", 3.0, 0.0), ("06_dovus", 6.0, 0.6),
        ("10_agir_yumruk", 2.0, 0.3), ("19_sanayi_gece", 2.0, 1.2), ("11_drift", 4.0, 0.0),
        ("15_fener_gecis", 4.0, 0.6), ("16_sahil_yolu", 6.0, 0.0), ("17_sk_kapi", 5.0, 0.0),
        ("08_kovalamaca", 5.0, 0.3), ("09_kovalamaca_on", 3.0, 0.2), ("20_gece_sehir", 4.0, 1.0),
        ("18_iskele", 4.0, 0.6), ("13_final", 4.0, 0.0), ("LOGO", 5.0, 0),
    ]
    if KLING:   # Kling ara çekimleri yalnızca gerçek kareden devam eder; süreler v1 ile aynı
        K = dict((k[0], k) for k in KURGU)
        yeni = []
        for k in KURGU:
            if k[0] == "14_sahilkent_hava": yeni += [("14_sahilkent_hava", 2.5, 3.5), ("KLING:K1_a", 2.5, 0.0, 1.0)]
            elif k[0] == "15_fener_gecis": yeni += [("15_fener_gecis", 1.5, 3.5), ("KLING:K3_b", 2.5, 0.0, 1.3)]
            elif k[0] == "16_sahil_yolu": yeni += [("16_sahil_yolu", 3.0, 0.0), ("KLING:K2_b", 3.0, 0.0, 1.0)]
            elif k[0] == "20_gece_sehir": yeni += [("20_gece_sehir", 2.0, 4.0), ("KLING:K4_a", 2.0, 0.0, 1.25)]
            else: yeni.append(k)
        KURGU = yeni
        WORK = WORK + "_kling"; os.makedirs(WORK, exist_ok=True)
    # (başlangıç, bitiş, metin) — seslendirme satırları ekran yazısı olarak (geçici)
    YAZI = [
        (5.3, 7.8, "Bazı şehirler vardır…"), (8.3, 11.6, "Sokağında hikâyeler yazılır."),
        (15.4, 19.5, "Her mahallenin bir düzeni…"), (20.3, 23.6, "Her sokağın bir hikâyesi…"),
        (24.4, 27.7, "Her insanın kendi mücadelesi vardır."), (31.4, 35.5, "Burada kim olduğun değil…"),
        (36.9, 39.0, "…ne yapacağın önemlidir."), (41.4, 44.6, "Görevler seni bekliyor."),
        (49.6, 54.4, "Sokaklar seni tanıyor."), (55.5, 59.6, "Ve bu şehirde hiçbir şey…"),
        (60.4, 64.6, "…göründüğü kadar basit değil."), (68.5, 71.6, "Kendi yolunu çiz."),
        (72.5, 75.6, "Kendi hikâyeni yaz."),
    ]
    YAZI_Y = H - 150
    YAZI_PT = 46
else:
    KURGU = [
        ("10_agir_yumruk", 2.0, 0.3), ("14_sahilkent_hava", 2.0, 1.0), ("04_hirt_yuruyus", 3.0, 0.5),
        ("02_cay_ocagi", 3.0, 0.3), ("21_yakin_plan", 2.3, 0.6), ("05_necmi", 2.4, 0.6),
        ("12_ekip", 2.3, 0.3), ("06_dovus", 4.0, 1.2), ("08_kovalamaca", 4.0, 0.6),
        ("19_sanayi_gece", 3.0, 0.5), ("15_fener_gecis", 2.5, 1.2), ("16_sahil_yolu", 2.5, 1.0),
        ("20_gece_sehir", 3.0, 1.5), ("LOGO", 4.0, 0),
    ]
    YAZI = [
        (0.15, 2.0, "Bu mahallede kuralları sen koyarsın."),
        (5.2, 9.6, "Her mahallenin bir düzeni…"), (11.0, 16.6, "Her insanın kendi mücadelesi vardır."),
        (18.0, 20.8, "Burada kim olduğun değil…"), (21.0, 24.6, "…ne yapacağın önemlidir."),
        (29.0, 32.6, "Sokaklar seni tanıyor."), (33.1, 34.9, "Kendi yolunu çiz."),
    ]
    YAZI_Y = 1330   # güvenli alan: üst 220 px, alt 420 px boş
    YAZI_PT = 52

GRADE = "eq=contrast=1.07:saturation=1.14:gamma=0.97,vignette=angle=PI/5"
ENC = ["-c:v", "libx264", "-preset", "medium", "-crf", "16", "-pix_fmt", "yuv420p", "-r", str(FPS)]


def run(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stderr[-2000:]); sys.exit(1)


def logo_png(path):
    """HIRT logo kartı (geçici; Blender 3D logo gelince değişecek)."""
    S = 2
    im = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 255))
    d = ImageDraw.Draw(im)
    big = ImageFont.truetype(FONT + "InterDisplay-Black.otf", int((300 if MOD == "steam" else 260) * S))
    txt = "HIRT"
    sp = int(40 * S)
    widths = [d.textbbox((0, 0), c, font=big)[2] for c in txt]
    tw = sum(widths) + sp * (len(txt) - 1)
    cy = int(H * S * (0.44 if MOD == "steam" else 0.40))
    # metal gradyan maske
    mask = Image.new("L", im.size, 0); md = ImageDraw.Draw(mask)
    x = (W * S - tw) // 2
    for c, w in zip(txt, widths):
        md.text((x, cy), c, font=big, fill=255, anchor="ls"); x += w + sp
    grad = Image.new("RGB", im.size)
    gd = ImageDraw.Draw(grad)
    top, bot = cy - big.size, cy
    for y in range(im.size[1]):
        t = min(1, max(0, (y - top) / max(1, bot - top)))
        r = int(235 - 70 * t); g = int(225 - 85 * t); b = int(205 - 120 * t)
        gd.line([(0, y), (im.size[0], y)], fill=(r, g, b))
    glow = mask.filter(ImageFilter.GaussianBlur(28 * S))
    im.paste((120, 70, 20), (0, 0), glow.point(lambda v: int(v * 0.55)))
    im.paste(grad, (0, 0), mask)
    # ince altın çizgi + alt yazılar
    lw = int(tw * 0.62); ly = cy + int(60 * S)
    d.rectangle([(W * S - lw) // 2, ly, (W * S + lw) // 2, ly + 2 * S], fill=(200, 150, 70))
    f2 = ImageFont.truetype(FONT + "Inter-Light.otf", int((40 if MOD == "steam" else 44) * S))
    f3 = ImageFont.truetype(FONT + "Inter-SemiBold.otf", int((30 if MOD == "steam" else 40) * S))
    d.text((W * S // 2, ly + int(80 * S)), "Bu sokaklarda kendi kuralların var.", font=f2, fill=(230, 230, 230), anchor="mm")
    d.text((W * S // 2, ly + int(170 * S)), "STEAM'DE İSTEK LİSTENE EKLE", font=f3, fill=(200, 160, 90), anchor="mm")
    im.resize((W, H), Image.LANCZOS).convert("RGB").save(path)


def logo_yazi_png(path):
    S = 2
    im = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    f2 = ImageFont.truetype(FONT + "Inter-Light.otf", int((40 if MOD == "steam" else 46) * S))
    f3 = ImageFont.truetype(FONT + "Inter-SemiBold.otf", int((30 if MOD == "steam" else 40) * S))
    y1, y2 = (0.79, 0.865) if MOD == "steam" else (0.68, 0.725)
    sh = Image.new("RGBA", im.size, (0, 0, 0, 0)); sd = ImageDraw.Draw(sh)
    for dd, col in [(sd, (0, 0, 0, 200)), (d, None)]:
        dd.text((W * S // 2, int(H * S * y1)), "Bu sokaklarda kendi kuralların var.", font=f2, fill=col or (235, 235, 235, 255), anchor="mm")
        dd.text((W * S // 2, int(H * S * y2)), "STEAM'DE İSTEK LİSTENE EKLE", font=f3, fill=col or (205, 160, 90, 255), anchor="mm")
    sh = sh.filter(ImageFilter.GaussianBlur(6 * S))
    Image.alpha_composite(sh, im).resize((W, H), Image.LANCZOS).save(path)


def alt_karartma_png(path):
    g = Image.new("RGBA", (W, H), (0, 0, 0, 0)); px = g.load()
    for y in range(H):
        t = min(1.0, max(0.0, (y / H - 0.58) / 0.16))
        a = int(255 * t * t * (3 - 2 * t))
        for x in range(W): px[x, y] = (0, 0, 0, a)
    g.save(path)


def parca(i, sid, dur, bas, hiz=1.0, son=False):
    out = f"{WORK}/{i:02d}_{sid.replace(':', '_')}.mp4"
    if os.path.exists(out):
        return out
    tmp = out[:-4] + ".tmp.mp4"
    blend = f"/mnt/user-data/uploads/HIRT-v0.24.3-Yeni/HIRT_Fragman/blender/logo_{'yatay' if MOD == 'steam' else 'dikey'}_1080.mp4"
    if sid.startswith("KLING:"):
        src = f"/mnt/user-data/uploads/HIRT-v0.24.3-Yeni/HIRT_Fragman/kling/kling_{sid[6:]}.mp4"
        vf = (f"trim=start={bas}:duration={dur * hiz:.3f},setpts=(PTS-STARTPTS)/{hiz},framerate=fps={FPS},"
              f"scale={W}:{H},{GRADE},trim=duration={dur:.4f}")
        if son: vf += f",fade=t=out:st={dur-0.5:.3f}:d=0.5"
        run(["ffmpeg", "-v", "error", "-y", "-i", src, "-vf", vf + ",format=yuv420p", "-an", *ENC, tmp])
    elif sid == "LOGO" and os.path.exists(blend):
        p = f"{WORK}/logo_yazi.png"; logo_yazi_png(p)
        ek, giris = [], ""
        if MOD == "dikey":
            gp = f"{WORK}/alt_karartma.png"; alt_karartma_png(gp)
            ek = ["-loop", "1", "-framerate", str(FPS), "-i", gp]
            giris = "[b][2:v]overlay=0:0[b2];"
        bb = "b2" if ek else "b"
        vf = (f"[0:v]framerate=fps={FPS},scale={W}:{H},trim=duration={dur},setpts=PTS-STARTPTS[b];{giris}"
              f"[1:v]format=rgba,fade=t=in:st=2.0:d=0.8:alpha=1[t];[{bb}][t]overlay=0:0:shortest=0,"
              f"fade=t=in:st=0:d=0.6,fade=t=out:st={dur-0.5}:d=0.5,format=yuv420p")
        run(["ffmpeg", "-v", "error", "-y", "-i", blend, "-loop", "1", "-framerate", str(FPS), "-i", p, *ek,
             "-filter_complex", vf, "-frames:v", str(int(dur * FPS)), *ENC, tmp])
    elif sid == "LOGO":
        p = f"{WORK}/logo.png"; logo_png(p)
        n = int(dur * FPS)
        vf = (f"scale={W*2}:{H*2},zoompan=z='1.0+0.035*on/{n}':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d={n}:s={W}x{H}:fps={FPS},"
              f"fade=t=in:st=0:d=1.2,fade=t=out:st={dur-0.6}:d=0.6,format=yuv420p")
        run(["ffmpeg", "-v", "error", "-y", "-loop", "1", "-framerate", str(FPS), "-i", p, "-vf", vf, "-frames:v", str(n), *ENC, tmp])
    else:
        s = tl[sid]
        src_len = (s["kare_son"] - s["kare_bas"]) / FPS
        t0 = s["kare_bas"] / FPS + min(bas, max(0, src_len - dur))
        use = min(dur, src_len)
        if use < dur - 0.02:   # kaynak kısa: yumuşak ağır çekim
            t0 = s["kare_bas"] / FPS
            use = src_len - 1 / FPS
            k = dur / use
            vf = f"trim=duration={use:.4f},setpts=(PTS-STARTPTS)*{k:.5f},framerate=fps={FPS}:interp_start=0:interp_end=255"
        else:
            vf = f"trim=duration={dur:.4f},setpts=PTS-STARTPTS"
        vf += f",scale={W}:{H},{GRADE},trim=duration={dur:.4f}"
        if son:
            vf += f",fade=t=out:st={dur-0.5:.3f}:d=0.5"
        vf += ",format=yuv420p"
        run(["ffmpeg", "-v", "error", "-y", "-ss", f"{t0:.4f}", "-i", VIDEO, "-vf", vf, "-an", *ENC, tmp])
    os.replace(tmp, out)
    print("parça", i, sid, dur)
    return out


parts = [parca(i, *k, son=(i + 1 < len(KURGU) and KURGU[i + 1][0] == "LOGO")) for i, k in enumerate(KURGU)]
toplam = sum(k[1] for k in KURGU)
lst = f"{WORK}/liste_{SURUM}.txt"
open(lst, "w").write("".join(f"file '{p}'\n" for p in parts))
run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", lst, "-c", "copy", f"{WORK}/goruntu_{SURUM}.mp4"])

# Yazı ve son geçişler
def esc(t): return t.replace("\\", "\\\\").replace(":", "\\:").replace("'", "’").replace("%", "\\%")
dt = []
for a, b, t in YAZI:
    al = f"if(lt(t,{a}+0.35),(t-{a})/0.35,if(gt(t,{b}-0.35),({b}-t)/0.35,1))"
    dt.append(f"drawtext=fontfile={FONT}Inter-Light.otf:text='{esc(t)}':fontsize={YAZI_PT}:fontcolor=white:"
              f"shadowcolor=black@0.7:shadowx=0:shadowy=3:x=(w-text_w)/2:y={YAZI_Y}-text_h/2:"
              f"alpha='{al}':enable='between(t,{a},{b})'")
logo_bas = toplam - KURGU[-1][1]
vf = ",".join(["fade=t=in:st=0:d=1.0:color=black"] + dt)
vf_temiz = "fade=t=in:st=0:d=1.0:color=black"
muz = f"/home/claude/fragman_kurgu/muzik_{MOD}.wav"
lufs = "-14" if MOD == "steam" else "-13"
af = f"atrim=duration={toplam},afade=t=out:st={toplam-1.2}:d=1.2,loudnorm=I={lufs}:TP=-1.5:LRA=11,alimiter=limit=0.84:level=false"
os.makedirs("/mnt/user-data/outputs/fragman", exist_ok=True)
for ad, v in [("yazili", vf), ("temiz", vf_temiz)]:
    out = f"/mnt/user-data/outputs/fragman/HIRT_{MOD}_kurgu_{SURUM}_{ad}.mp4"
    tmp = out[:-4] + ".tmp.mp4"
    run(["ffmpeg", "-v", "error", "-y", "-i", f"{WORK}/goruntu_{SURUM}.mp4", "-i", muz, "-vf", v, "-af", af,
         "-map", "0:v", "-map", "1:a", "-c:v", "libx264", "-preset", "medium", "-crf", "17", "-pix_fmt", "yuv420p",
         "-c:a", "aac", "-b:a", "256k", "-ar", "48000", "-movflags", "+faststart", "-t", str(toplam), tmp])
    os.replace(tmp, out)
    print("BITTI", out)
