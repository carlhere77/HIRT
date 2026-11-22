#!/usr/bin/env python3
"""HIRT — otomatik fragman kurgusu (FFmpeg).

Girdi : Godot Movie Maker çıktısı (fragman_ham.avi) + Trailer Director'ın yazdığı timeline.json
        + seslendirme mp3'leri + müzik wav.
Çıktı : 1920x1080 H.264 MP4 (Steam fragmanı), AAC 48 kHz stereo, -14 LUFS.

Kullanım:
  python fragman_kurgu.py --ham fragman_ham.avi --timeline timeline.json --ses ses --muzik hirt_muzik.wav \
         --cikti HIRT_Fragman.mp4 [--fps 60] [--genislik 1920] [--yukseklik 1080] [--onizleme]

Kurgu kuralları:
  * Sadece gerçek oynanış görüntüsü kullanılır (yapay zekâ çekimi bu betiğe girmez; ayrı klasörde tutulur).
  * Her çekim kendi dosyasına kodlanır (aynı ayarlar), sonra concat ile birleşir (-c copy).
  * Bölüm başlarında kısa karartma, sinematik şerit (2.39:1), hafif renk/vinyet.
  * Müzik seslendirme sırasında otomatik kısılır (sidechain).
"""
import argparse, json, os, shutil, subprocess, sys, tempfile

FONT_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FONT_COND = "/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf"
if os.name == "nt":
    FONT_BOLD = "C\\:/Windows/Fonts/arialbd.ttf"
    FONT_COND = "C\\:/Windows/Fonts/arialbd.ttf"

# Çekim başına kurgu notları: başta/sonda kırpma (sn), karartma, ekran yazısı
NOTLAR = {
    "01_kus_bakisi":   {"fade_in": 0.8},
    "02_cay_ocagi":    {},
    "03_minare":       {"fade_out": 0.25},
    "04_hirt_yuruyus": {"fade_in": 0.25, "gamma": 1.08},
    "05_necmi":        {"gamma": 1.18, "fade_out": 0.2},
    "06_dovus":        {"gamma": 1.18},
    "07_silah":        {"gamma": 1.18, "fade_out": 0.2},
    "08_kovalamaca":   {"gamma": 1.18, "fade_in": 0.15},
    "09_kovalamaca_on": {"gamma": 1.18},
    "10_agir_yumruk":  {"gamma": 1.18},
    "11_drift":        {"gamma": 1.18},
    "12_ekip":         {"gamma": 1.18},
    "13_final":        {"fade_out": 0.5, "gamma": 1.05},
}
# Seslendirme yerleşimi (dosya, başlangıç sn) — çekim id'sine göre
ANLATIM = [("anlatim_a1.mp3", "01_kus_bakisi", 0.9), ("anlatim_a2.mp3", "04_hirt_yuruyus", 0.4),
           ("anlatim_a3.mp3", "06_dovus", 0.2), ("anlatim_a4.mp3", "08_kovalamaca", 0.6)]
LOGO_SURE = 6.5


def run(cmd):
    r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    if r.returncode != 0:
        sys.stderr.write(r.stderr[-3000:])
        raise SystemExit("ffmpeg hata verdi: " + " ".join(cmd[:6]) + " ...")
    return r


_FPS_CACHE = {}
def video_fps(path):
    if path not in _FPS_CACHE:
        try:
            r = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=r_frame_rate",
                                "-of", "csv=p=0", path], stdout=subprocess.PIPE, text=True)
            num, den = r.stdout.strip().split("/")
            _FPS_CACHE[path] = round(float(num) / float(den))
        except Exception:
            _FPS_CACHE[path] = 0
    return _FPS_CACHE[path]


def enc_args(fps, onizleme):
    return ["-c:v", "libx264", "-preset", "veryfast" if onizleme else "slow", "-crf", "20" if onizleme else "16",
            "-pix_fmt", "yuv420p", "-r", str(fps), "-g", str(fps), "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-ac", "2"]


def logo_png(path, W, H, icon=None):
    from PIL import Image, ImageDraw, ImageFont, ImageFilter
    img = Image.new("RGB", (W, H), (6, 5, 5))
    d = ImageDraw.Draw(img)
    s = H / 1080.0
    # koyu kırmızı ışık lekesi
    glow = Image.new("RGB", (W, H), (0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([W * 0.25, H * 0.18, W * 0.75, H * 0.72], fill=(90, 12, 10))
    glow = glow.filter(ImageFilter.GaussianBlur(220 * s))
    img = Image.blend(img, glow, 0.85)
    d = ImageDraw.Draw(img)
    f_big = ImageFont.truetype(FONT_BOLD.replace("C\\:", "C:"), int(250 * s))
    f_mid = ImageFont.truetype(FONT_COND.replace("C\\:", "C:"), int(62 * s))
    f_sm = ImageFont.truetype(FONT_COND.replace("C\\:", "C:"), int(40 * s))

    def ctext(y, txt, font, fill, spacing=0):
        if spacing:
            widths = [d.textlength(c, font=font) for c in txt]
            tw = sum(widths) + spacing * (len(txt) - 1)
            x = (W - tw) / 2
            for c, w in zip(txt, widths):
                d.text((x, y), c, font=font, fill=fill)
                x += w + spacing
        else:
            tw = d.textlength(txt, font=font)
            d.text(((W - tw) / 2, y), txt, font=font, fill=fill)
    ctext(H * 0.22, "HIRT", f_big, (236, 230, 220), spacing=int(30 * s))
    d.rectangle([W * 0.36, H * 0.505, W * 0.64, H * 0.509], fill=(190, 30, 24))
    ctext(H * 0.535, "SOKAKLARIN HÂKİMİ", f_mid, (220, 210, 196), spacing=int(10 * s))
    # Steam çağrısı kutusu
    bw, bh = 760 * s, 92 * s
    bx, by = (W - bw) / 2, H * 0.72
    d.rounded_rectangle([bx, by, bx + bw, by + bh], radius=int(10 * s), outline=(230, 225, 215), width=max(2, int(3 * s)))
    ctext(by + bh * 0.24, "STEAM'DE İSTEK LİSTENE EKLE", f_sm, (240, 236, 228))
    img.save(path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ham", required=True)
    ap.add_argument("--timeline", required=True)
    ap.add_argument("--ses", default="ses")
    ap.add_argument("--muzik", default="otomatik", help="wav dosyası ya da 'otomatik' (kesimlere göre yeniden bestelenir)")
    ap.add_argument("--cikti", default="HIRT_Fragman.mp4")
    ap.add_argument("--fps", type=int, default=60)
    ap.add_argument("--ham-fps", type=int, default=0, help="Godot --fixed-fps değeri (verilmezse --fps)")
    ap.add_argument("--genislik", type=int, default=1920)
    ap.add_argument("--yukseklik", type=int, default=1080)
    ap.add_argument("--onizleme", action="store_true")
    ap.add_argument("--ek", action="append", default=[], metavar="AVI::TIMELINE",
                    help="yeniden çekilen çekimler: bu kayıttaki çekimler ana kayıttakilerin yerine geçer (tekrarlanabilir)")
    ap.add_argument("--serit", type=float, default=2.2, help="sinematik şerit en-boy oranı (0 = şerit yok)")
    a = ap.parse_args()
    W, H, FPS = a.genislik, a.yukseklik, a.fps
    tl = json.load(open(a.timeline, encoding="utf-8"))
    HFPS = a.ham_fps or (int(tl.get("kare_hizi", 0)) if isinstance(tl, dict) else 0) or FPS
    shots = tl["shots"] if isinstance(tl, dict) else tl
    for s_ in shots:
        s_.setdefault("dosya", a.ham)
    for ek in a.ek:
        avi, tlp = ek.split("::", 1)
        t2 = json.load(open(tlp, encoding="utf-8"))
        for e in (t2["shots"] if isinstance(t2, dict) else t2):
            e["dosya"] = avi
            for k_, s_ in enumerate(shots):
                if s_["id"] == e["id"]:
                    shots[k_] = e
                    print(f"  {e['id']} yeniden çekimden alındı ({os.path.basename(avi)})")
    tmp = tempfile.mkdtemp(prefix="hirt_kurgu_")
    enc = enc_args(FPS, a.onizleme)
    bar = 0
    if a.serit > 0:
        bar = int(round((H - W / a.serit) / 2 / 2)) * 2
    parts, starts, t = [], {}, 0.0
    for i, s in enumerate(shots):
        sid = s["id"]
        n = NOTLAR.get(sid, {})
        fr = a.ham_fps or video_fps(s["dosya"]) or HFPS   # kare hızı doğrudan kayıttan okunur
        t0 = s["start_frame"] / fr + n.get("trim_in", 0.0)
        t1 = s["end_frame"] / fr - n.get("trim_out", 0.0)
        dur = max(0.2, t1 - t0)
        vf = [f"scale={W}:{H}:flags=lanczos", f"eq=contrast=1.06:saturation=1.08:gamma={n.get('gamma', 0.97)}",
              "vignette=angle=PI/5"]
        if bar:
            vf.append(f"drawbox=x=0:y=0:w=iw:h={bar}:color=black:t=fill,drawbox=x=0:y=ih-{bar}:w=iw:h={bar}:color=black:t=fill")
        if n.get("fade_in"):
            vf.append(f"fade=t=in:st=0:d={n['fade_in']}")
        if n.get("fade_out"):
            vf.append(f"fade=t=out:st={dur - n['fade_out']:.3f}:d={n['fade_out']}")
        vf.append(f"fps={FPS}")
        out = os.path.join(tmp, f"p{i:02d}.mp4")
        run(["ffmpeg", "-y", "-v", "error", "-ss", f"{t0:.4f}", "-t", f"{dur:.4f}", "-i", s["dosya"],
             "-vf", ",".join(vf), "-af", "aresample=48000", "-shortest"] + enc + [out + ".tmp.mp4"])
        os.replace(out + ".tmp.mp4", out)
        starts[sid] = t
        parts.append(out)
        t += dur
        print(f"  çekim {sid:18s} {dur:5.2f} sn  (kurguda {starts[sid]:5.2f})")
    # logo kartı
    png = os.path.join(tmp, "logo.png")
    logo_png(png, W, H)
    lg = os.path.join(tmp, "plogo.mp4")
    run(["ffmpeg", "-y", "-v", "error", "-framerate", str(FPS), "-i", png, "-f", "lavfi", "-t", str(LOGO_SURE),
         "-i", "anullsrc=r=48000:cl=stereo",
         "-vf", f"format=yuv420p,loop=-1:1,trim=duration={LOGO_SURE},"
                f"zoompan=z='1.0+0.0006*on':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s={W}x{H}:fps={FPS},"
                f"fade=t=in:st=0:d=0.35,fade=t=out:st={LOGO_SURE - 0.8}:d=0.8",
         "-t", str(LOGO_SURE)] + enc + [lg + ".tmp.mp4"])
    os.replace(lg + ".tmp.mp4", lg)
    logo_at = t
    parts.append(lg)
    total = t + LOGO_SURE
    if a.muzik == "otomatik":
        g = lambda k_, d_: starts.get(k_, d_)
        hits = {"karakter": g("04_hirt_yuruyus", 10.0), "dovus": g("06_dovus", 20.0), "kovalamaca": g("08_kovalamaca", 35.0),
                "montaj": g("10_agir_yumruk", 45.0), "logo": logo_at, "toplam": total,
                "kesimler": [starts[x] for x in ("11_drift", "12_ekip", "13_final") if x in starts]}
        a.muzik = os.path.join(tmp, "muzik.wav")
        run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), "muzik_sentez.py"), a.muzik, json.dumps(hits)])
        print("  müzik kesimlere göre bestelendi:", hits)
    lst = os.path.join(tmp, "liste.txt")
    with open(lst, "w") as f:
        for p in parts:
            f.write(f"file '{p}'\n")
    video = os.path.join(tmp, "video.mp4")
    run(["ffmpeg", "-y", "-v", "error", "-f", "concat", "-safe", "0", "-i", lst, "-c", "copy", video])
    # ---- ses miksi: oyun sesi (videodan) + müzik (seslendirmede kısılır) + seslendirme
    ins = ["-i", video, "-i", a.muzik]
    nar = []
    for fn, sid, off in ANLATIM:
        p = os.path.join(a.ses, fn)
        if os.path.exists(p) and sid in starts:
            nar.append((p, starts[sid] + off))
    p5 = os.path.join(a.ses, "anlatim_a5.mp3")
    if os.path.exists(p5):
        nar.append((p5, logo_at + 0.45))
    for p, _ in nar:
        ins += ["-i", p]
    fc = [f"[0:a]volume=0.55,highpass=f=60[g]",
          f"[1:a]atrim=0:{total:.3f},volume=0.9[m]"]
    labels = []
    for k, (p, st) in enumerate(nar):
        ms = int(st * 1000)
        fc.append(f"[{k + 2}:a]aresample=48000,pan=stereo|c0=c0|c1=c0,volume=1.6,"
                  f"acompressor=threshold=-20dB:ratio=3:attack=5:release=120,adelay={ms}|{ms}[n{k}]")
        labels.append(f"[n{k}]")
    if labels:
        fc.append("".join(labels) + f"amix=inputs={len(labels)}:normalize=0,apad=whole_dur={total:.3f}[nar]")
        fc.append("[nar]asplit=2[nar1][nar2]")
        fc.append("[m][nar1]sidechaincompress=threshold=0.03:ratio=6:attack=20:release=400[md]")
        fc.append("[g][md][nar2]amix=inputs=3:normalize=0,alimiter=limit=0.95[pre]")
    else:
        fc.append("[g][m]amix=inputs=2:normalize=0,alimiter=limit=0.95[pre]")
    fc.append(f"[pre]loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000,atrim=0:{total:.3f}[aout]")
    mix = os.path.join(tmp, "miks.wav")
    run(["ffmpeg", "-y", "-v", "error"] + ins + ["-filter_complex", ";".join(fc), "-map", "[aout]",
         "-c:a", "pcm_s24le", "-ar", "48000", mix])
    # ayrı adımda tepe sınırlayıcı (AAC kodlamasından sonra da -1 dBTP altında kalsın)
    tmp_out = a.cikti + ".tmp.mp4"
    run(["ffmpeg", "-y", "-v", "error", "-i", video, "-i", mix, "-map", "0:v", "-map", "1:a",
         "-af", "alimiter=limit=0.84:level=false", "-c:v", "copy", "-c:a", "aac", "-b:a", "256k", "-ar", "48000",
         "-movflags", "+faststart", tmp_out])
    os.replace(tmp_out, a.cikti)
    shutil.rmtree(tmp, ignore_errors=True)
    print(f"HAZIR: {a.cikti}  ({total:.2f} sn, {W}x{H}@{FPS})")


if __name__ == "__main__":
    main()
