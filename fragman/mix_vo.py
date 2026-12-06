#!/usr/bin/env python3
"""HIRT fragman — ElevenLabs seslendirmesini satırlara böl, zaman çizelgesine yerleştir, müzikle miksle.
Müzik konuşma sırasında yan zincirle (sidechain) kısılır. Görüntü kopyalanır (yeniden kodlanmaz).
Kullanım: python3 mix_vo.py [A|B]"""
import os, subprocess, sys

TAKE = sys.argv[1] if len(sys.argv) > 1 else "A"
SRC = f"/mnt/user-data/uploads/HIRT-v0.24.3-Yeni/HIRT_Fragman/ses/elevenlabs/anlatim_{TAKE}.mp3"
W = "/home/claude/vo"; os.makedirs(W, exist_ok=True)
O = "/mnt/user-data/outputs/fragman/"

# Kelime zaman damgalarından satır sınırları (sn): (ilk kelime başı, son kelime sonu)
SATIR = {
 "A": [(0.24, 1.96), (3.20, 5.36), (6.56, 8.24), (9.36, 11.32), (12.48, 14.92), (16.21, 18.24), (18.84, 20.56),
       (21.12, 23.08), (23.59, 25.32), (26.48, 28.44), (29.09, 30.76), (31.92, 33.56), (34.00, 35.72),
       (36.08, 36.79), (37.65, 40.24)],
 "B": [(0.24, 1.92), (3.28, 5.39), (6.72, 8.44), (9.60, 11.48), (12.56, 15.00), (16.16, 17.99), (18.77, 20.12),
       (21.09, 22.52), (23.36, 25.08), (26.14, 28.04), (28.76, 30.44), (31.44, 33.12), (33.52, 35.20),
       (35.60, 36.20), (37.12, 39.76)],
}[TAKE]
# 0 Bazı şehirler · 1 Sokağında · 2 Her mahallenin · 3 Her sokağın · 4 Her insanın · 5 Burada kim · 6 …ne yapacağın
# 7 Görevler · 8 Sokaklar · 9 Ve bu şehirde · 10 …göründüğü · 11 Kendi yolunu · 12 Kendi hikâyeni · 13 Hırt · 14 Bu sokaklarda
YER = {
 "steam": {0: 5.3, 1: 8.3, 2: 15.4, 3: 20.3, 4: 24.4, 5: 31.4, 6: 36.9, 7: 41.4, 8: 49.6, 9: 55.5, 10: 60.4,
           11: 68.5, 12: 72.5, 13: 80.6, 14: 81.6},
 "dikey": {2: 5.2, 4: 11.0, 5: 18.0, 6: 21.0, 8: 29.0, 11: 33.1, 12: 34.85, 13: 36.6, 14: 37.3},
}
SURE = {"steam": 85.0, "dikey": 40.0}


def run(c):
    r = subprocess.run(c, capture_output=True, text=True)
    if r.returncode: print(r.stderr[-1500:]); sys.exit(1)


# 1) satır klipleri: başlangıç = kelime damgasından geriye doğru ilk sessizlik (−55 dB altı), son = ilk sessizlik
import numpy as np
_x = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", SRC, "-f", "f32le", "-ac", "1", "-ar", "16000", "-"],
                                  capture_output=True).stdout, np.float32)
def _db(t):
    s = _x[max(0, int(t * 16000)):int((t + 0.02) * 16000)]
    return 20 * np.log10(np.sqrt(np.mean(s ** 2)) + 1e-9) if len(s) else -120
def _sessiz_geri(t, alt):
    while t > alt and _db(t - 0.02) > -55: t -= 0.01
    return max(alt, t - 0.06)
def _sessiz_ileri(t, ust):
    while t < ust and _db(t) > -55: t += 0.01
    return min(ust, t + 0.12)
for i, (a, b) in enumerate(SATIR):
    onc = SATIR[i - 1][1] if i else 0.0
    nxt = SATIR[i + 1][0] if i + 1 < len(SATIR) else b + 0.6
    s = _sessiz_geri(a, onc + 0.05)
    e = _sessiz_ileri(b, nxt - 0.1)
    run(["ffmpeg", "-v", "error", "-y", "-ss", f"{s:.3f}", "-to", f"{e:.3f}", "-i", SRC,
         "-af", f"afade=t=in:d=0.03,afade=t=out:st={e-s-0.06:.3f}:d=0.06,aresample=48000",
         "-ac", "2", f"{W}/{TAKE}_{i:02d}.wav"])

for mod in ("steam", "dikey"):
    T = SURE[mod]
    yer = YER[mod]
    ins, flt = [], []
    for k, (i, t) in enumerate(sorted(yer.items(), key=lambda x: x[1])):
        ins += ["-i", f"{W}/{TAKE}_{i:02d}.wav"]
        ms = int(t * 1000)
        flt.append(f"[{k}:a]adelay={ms}|{ms}[v{k}]")
    n = len(yer)
    flt.append("".join(f"[v{k}]" for k in range(n)) + f"amix=inputs={n}:normalize=0,apad=whole_dur={T},atrim=duration={T},"
               "highpass=f=70,acompressor=threshold=-20dB:ratio=3:attack=5:release=120:makeup=3,loudnorm=I=-16:TP=-2[vo]")
    vo = f"{W}/vo_{mod}_{TAKE}.wav"
    run(["ffmpeg", "-v", "error", "-y", *ins, "-filter_complex", ";".join(flt), "-map", "[vo]", "-ar", "48000", vo])

    muz = f"/home/claude/fragman_kurgu/muzik_{mod}.wav"
    lufs = "-14" if mod == "steam" else "-13"
    mix = f"{W}/mix_{mod}_{TAKE}.wav"
    fc = (f"[0:a]atrim=duration={T},afade=t=out:st={T-1.2}:d=1.2,volume=0.8[m];[1:a]asplit=2[vk][vm];"
          f"[m][vk]sidechaincompress=threshold=0.04:ratio=6:attack=25:release=350:makeup=1[md];"
          f"[md][vm]amix=inputs=2:normalize=0,loudnorm=I={lufs}:TP=-1.5:LRA=11,alimiter=limit=0.84:level=false[out]")
    run(["ffmpeg", "-v", "error", "-y", "-i", muz, "-i", vo, "-filter_complex", fc, "-map", "[out]", "-ar", "48000", mix])

    surumler = ["v1_yazili", "v1_temiz"] + (["v2_kling_yazili", "v2_kling_temiz"] if mod == "steam" else [])
    for sv in surumler:
        vid = f"{O}HIRT_{mod}_kurgu_{sv}.mp4"
        out = f"{O}HIRT_{mod}_kurgu_{sv}_seslendirmeli.mp4"
        tmp = out[:-4] + ".tmp.mp4"
        run(["ffmpeg", "-v", "error", "-y", "-i", vid, "-i", mix, "-map", "0:v", "-map", "1:a", "-c:v", "copy",
             "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart", "-t", str(T), tmp])
        os.replace(tmp, out)
        print("BITTI", out)
