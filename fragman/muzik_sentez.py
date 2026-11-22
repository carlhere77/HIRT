#!/usr/bin/env python3
"""HIRT fragman müziği — tamamen özgün, kodla sentezlenir (telif/ lisans sorunu yok, ticari kullanım serbest).
Yapı (60 sn, 100 BPM): 0-10 karanlık atmosfer + hicaz motifi, 10-20 darbuka girer, 20 büyük vuruş,
20-35 tam davul + bas ostinato, 33-35 yükselme, 35-45 kovalamaca temposu, 45-55 montaj, 55 final vuruş, 55-60 logo kuyruğu.
Kullanım: python3 muzik_sentez.py cikti.wav ['{"dovus":21,"kovalamaca":32.2,"montaj":40.4,"logo":53,"toplam":59.5}']"""
import numpy as np, sys, wave
SR = 48000
import json as _j
_A = sys.argv[2] if len(sys.argv) > 2 else ""
_T = _j.loads(_A) if _A else {}
T_D = float(_T.get("dovus", 20.0)); T_K = float(_T.get("kovalamaca", 35.0)); T_M = float(_T.get("montaj", 45.0)); T_L = float(_T.get("logo", 55.0)); T_C = float(_T.get("karakter", 10.0))
DUR = float(_T.get("toplam", T_L + 5.0))
N = int(SR * DUR)
L = np.zeros(N); R = np.zeros(N)
rng = np.random.default_rng(7)
BEAT = 60.0 / 100.0

def t_arr(d): return np.arange(int(SR * d)) / SR
def add(sig, start, pan=0.0, gain=1.0):
    i = int(start * SR)
    if i >= N: return
    s = sig[:max(0, N - i)] * gain
    L[i:i+len(s)] += s * np.cos((pan + 1) * np.pi / 4)
    R[i:i+len(s)] += s * np.sin((pan + 1) * np.pi / 4)
def env(n, a=0.005, d=0.3, curve=4.0):
    t = np.arange(n) / SR
    e = np.minimum(1.0, t / max(a, 1e-4)) * np.exp(-t / max(d, 1e-4) * (curve / 4.0))
    return e
def lp(x, a):  # tek kutuplu alçak geçiren
    y = np.empty_like(x); acc = 0.0
    for i in range(len(x)):
        acc += a * (x[i] - acc); y[i] = acc
    return y
def lp_fast(x, a, passes=2):
    from scipy.signal import lfilter
    for _ in range(passes):
        x = lfilter([a], [1, -(1 - a)], x)
    return x
def hz(n): return 440.0 * 2 ** ((n - 69) / 12.0)
# D hicaz: D Eb F# G A Bb C
HICAZ = [0, 1, 4, 5, 7, 8, 10]

def kick(g=1.0, big=False):
    d = 0.9 if big else 0.45; t = t_arr(d)
    f = 45 + (110 if big else 80) * np.exp(-t * 28)
    ph = 2 * np.pi * np.cumsum(f) / SR
    s = np.sin(ph) * env(len(t), 0.002, 0.35 if big else 0.18)
    s += 0.25 * rng.standard_normal(len(t)) * env(len(t), 0.0005, 0.01)
    return np.tanh(s * 1.6) * g
def tom(freq, g=1.0):
    t = t_arr(0.7); f = freq * (1 + 0.5 * np.exp(-t * 30))
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(t), 0.002, 0.28)
    s += 0.15 * lp_fast(rng.standard_normal(len(t)), 0.2) * env(len(t), 0.001, 0.05)
    return np.tanh(s * 1.4) * g
def doum(g=1.0):   # darbuka düm
    t = t_arr(0.35); f = 120 * (1 + 0.6 * np.exp(-t * 40))
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(t), 0.001, 0.12) * g
def tek(g=1.0):    # darbuka tek
    n = int(0.12 * SR)
    s = rng.standard_normal(n); from scipy.signal import lfilter
    s = lfilter([1, -1], [1, -0.6], s)  # yüksek geçiren
    tt = np.arange(n) / SR
    s = s * env(n, 0.0005, 0.035) + 0.4 * np.sin(2 * np.pi * 780 * tt) * env(n, 0.0005, 0.03)
    return s * 0.5 * g
def snare(g=1.0):
    n = int(0.4 * SR); tt = np.arange(n) / SR
    s = rng.standard_normal(n) * env(n, 0.001, 0.12) * 0.7 + np.sin(2 * np.pi * 190 * tt) * env(n, 0.001, 0.07)
    return np.tanh(s * 1.3) * g
def hat(g=1.0):
    n = int(0.06 * SR); from scipy.signal import lfilter
    s = lfilter([1, -1], [1, -0.2], rng.standard_normal(n)) * env(n, 0.0005, 0.015)
    return s * 0.25 * g
def braam(root=38, d=3.5, g=1.0):
    t = t_arr(d); s = np.zeros(len(t))
    for k, iv in enumerate([0, 7, 12, 13]):
        f = hz(root + iv)
        for det in (-0.25, 0.0, 0.25):
            ph = 2 * np.pi * f * (1 + det / 100) * t
            s += (2 * ((ph / (2 * np.pi)) % 1) - 1) * (0.6 if iv != 13 else 0.25)
    s = lp_fast(s, 0.03 + 0.05 * 1.0, 3)
    e = np.minimum(1, t / 0.03) * np.exp(-t / (d * 0.45))
    return np.tanh(s * e * 0.9) * g
def pad(root=38, d=10.0, g=1.0):
    t = t_arr(d); s = np.zeros(len(t))
    for iv, a in [(0, 1.0), (7, 0.6), (12, 0.4)]:
        f = hz(root + iv)
        for det in (-0.12, 0.12):
            s += np.sin(2 * np.pi * f * (1 + det / 100) * t + np.sin(2 * np.pi * 0.2 * t)) * a
    s += 0.25 * lp_fast(rng.standard_normal(len(t)), 0.004, 2) * 6
    e = np.minimum(1, t / 2.5) * np.minimum(1, (d - t) / 2.0)
    return s * e * 0.12 * g
def pluck(note, d=1.2, g=1.0):  # saz benzeri (Karplus-Strong)
    f = hz(note); p = int(SR / f); n = int(d * SR)
    buf = rng.uniform(-1, 1, p); out = np.empty(n)
    for i in range(n):
        out[i] = buf[i % p]
        buf[i % p] = 0.5 * (buf[i % p] + buf[(i + 1) % p]) * 0.996
    return out * env(n, 0.001, d * 0.5) * 0.5 * g
def riser(d=2.0, g=1.0):
    t = t_arr(d); from scipy.signal import lfilter
    nz = rng.standard_normal(len(t))
    out = np.zeros(len(t)); seg = 2400
    for i in range(0, len(t), seg):
        a = 0.02 + 0.5 * (i / len(t)) ** 2
        out[i:i+seg] = lfilter([a], [1, -(1 - a)], nz[i:i+seg])
    f = 200 * 2 ** (4 * t / d)
    s = out * 3 + 0.3 * np.sin(2 * np.pi * np.cumsum(f) / SR)
    return s * (t / d) ** 2 * g
def boom(g=1.0):
    t = t_arr(4.0); f = 32 + 40 * np.exp(-t * 6)
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 1.4)
    s += 0.3 * lp_fast(rng.standard_normal(len(t)), 0.01) * np.exp(-t / 0.6) * 5
    return np.tanh(s * 1.5) * g

ROOT = 38  # D2
# ---- 0-10: atmosfer
add(pad(ROOT + 12, T_D + 1.0, 1.0), 0.0)
for k in range(5):
    add(kick(0.35), 1.0 + k * 2 * BEAT * 2)          # yavaş kalp atışı
motif = [ROOT + 24 + HICAZ[i] for i in (0, 1, 2, 1, 0, 4, 3, 2)]
for i, nt in enumerate(motif):
    add(pluck(nt, 1.4, 0.55), 2.0 + i * BEAT * 0.75, pan=0.25)
# ---- 10-20: darbuka
t0 = T_C
while t0 < T_D - 1e-6:
    for off, f, gg in [(0, doum, 0.7), (1, tek, 0.6), (1.5, tek, 0.4), (2, doum, 0.6), (3, tek, 0.6)]:
        add(f(gg), t0 + off * BEAT / 2, pan=-0.2)
    t0 += 2 * BEAT
for i, nt in enumerate(motif):
    add(pluck(nt, 1.0, 0.6), T_C + 2.0 + i * BEAT * 0.5, pan=0.3)
add(riser(2.0, 0.5), T_D - 2.0)
# ---- 20: büyük vuruş, 20-35 tam davul
add(braam(ROOT, 4.0, 0.9), T_D); add(kick(1.0, True), T_D); add(boom(0.6), T_D)
bt = T_D; b = 0
bass = [0, 0, 1, 0, 0, 0, 4, 1]
while bt < T_K - 2.0:
    add(kick(0.8), bt) if b % 2 == 0 else add(snare(0.55), bt)
    for s16 in range(4):
        add(tek(0.35 if s16 % 2 else 0.55), bt + s16 * BEAT / 4, pan=0.3)
    if b % 4 == 3: add(tom(110, 0.6), bt + BEAT * 0.5, pan=-0.3); add(tom(85, 0.6), bt + BEAT * 0.75, pan=0.3)
    bn = hz(ROOT + bass[b % len(bass)])
    tt = t_arr(BEAT * 0.9)
    bs = np.tanh(np.sin(2 * np.pi * bn * tt) * 2.2) * env(len(tt), 0.005, 0.25) * 0.35
    add(bs, bt)
    bt += BEAT; b += 1
for i, nt in enumerate(motif * 2):
    add(pluck(nt + 12, 0.8, 0.45), T_D + 4.0 + i * BEAT * 0.5, pan=0.35)
add(braam(ROOT + 1, 3.0, 0.5), T_D + 7.2)
add(riser(2.2, 0.8), T_K - 2.2)
# 35.0 sessizlik → vuruş
add(braam(ROOT, 3.5, 1.0), T_K); add(kick(1.0, True), T_K); add(boom(0.7), T_K)
# ---- 35-45: kovalamaca temposu (yarım vuruşta sekizlik bas + hihat)
bt = T_K; b = 0
while bt < T_M:
    add(kick(0.85), bt)
    add(snare(0.6), bt + BEAT / 2) if b % 2 else None
    for e8 in range(4):
        add(hat(1.0), bt + e8 * BEAT / 4, pan=0.4)
    tt = t_arr(BEAT / 2 * 0.9)
    for e in range(2):
        bn = hz(ROOT + (0 if (b + e) % 4 else 1))
        add(np.tanh(np.sin(2 * np.pi * bn * tt) * 2.5) * env(len(tt), 0.003, 0.12) * 0.35, bt + e * BEAT / 2)
    if b % 4 == 0: add(tom(70, 0.7), bt + BEAT * 0.75, pan=-0.4)
    bt += BEAT; b += 1
add(riser(1.6, 0.6), T_M - 1.6)
# ---- 45-55: montaj — her kesimde vuruş
add(braam(ROOT, 2.0, 0.8), T_M); add(kick(1.0, True), T_M)
cuts = [T_M] + [float(c) for c in _T.get("kesimler", [T_M + 2.6, T_M + 5.0, T_M + 8.0])]
for c in cuts[1:]:
    add(kick(0.9, True), c); add(tom(90, 0.7), c); add(braam(ROOT + 7, 1.2, 0.4), c)
bt = T_M
while bt < T_L - 1.0:
    for s16 in range(4):
        add(tek(0.45), bt + s16 * BEAT / 4, pan=0.2)
    add(doum(0.8), bt)
    bt += BEAT
add(riser(2.0, 0.9), T_L - 2.0)
# ---- 55: final vuruş + logo kuyruğu
add(braam(ROOT, 5.0, 1.0), T_L); add(kick(1.2, True), T_L); add(boom(1.0), T_L)
add(pluck(ROOT + 24, 3.0, 0.6), T_L + 1.5, pan=0.2)
add(pad(ROOT + 12, max(2.5, DUR - T_L - 1.0), 0.6), T_L + 1.0)

# basit oda yankısı
def reverb(x, mix=0.22):
    y = x.copy()
    for dl, g in [(0.029, 0.5), (0.037, 0.45), (0.041, 0.4), (0.053, 0.35), (0.067, 0.3), (0.081, 0.25)]:
        d = int(dl * SR)
        z = np.zeros_like(x); z[d:] = x[:-d] * g
        y += z
    return x * (1 - mix) + y * mix
L = reverb(L); R = reverb(R)
st = np.stack([L, R], axis=1)
st = np.tanh(st / (np.max(np.abs(st)) + 1e-9) * 1.3)
st = st / np.max(np.abs(st)) * 0.89
fade = np.ones(N); fade[-int(SR * 1.5):] = np.linspace(1, 0, int(SR * 1.5))
st *= fade[:, None]
out = sys.argv[1] if len(sys.argv) > 1 else "hirt_muzik.wav"
with wave.open(out, "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((st * 32767).astype(np.int16).tobytes())
print("yazildi", out)
