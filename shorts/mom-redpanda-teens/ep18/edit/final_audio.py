# EP18 final audio, retimed to the Veo clips (she goes 2x when her hands fly up in B): daughter's real singing + synthesized whistle, placed on the shot timeline
import subprocess, numpy as np, soundfile as sf, sys
SR = 44100; PY = sys.executable; T = "tmp/au"
R = "../audio/raw"
def run(*a): subprocess.run(a, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
def seg(name, src, s, d, tempo=1.0):
    """voice + whistle for one source span, both time-stretched the same way"""
    run("ffmpeg", "-y", "-ss", str(s), "-t", str(d), "-i", src, "-ac", "1", "-ar", str(SR), f"{T}/{name}_v0.wav")
    run(PY, "-I", "make_whistle.py", src, f"{T}/{name}_w0.wav", str(s), str(d), "0.02")
    out = []
    for k in ("v", "w"):
        run("ffmpeg", "-y", "-i", f"{T}/{name}_{k}0.wav", "-af", f"atempo={tempo},afade=t=in:d=0.02", "-ar", str(SR), "-ac", "1", f"{T}/{name}_{k}.wav")
        out.append(sf.read(f"{T}/{name}_{k}.wav")[0])
    return out
def ramp(name, src, s, d, tempos):
    """split into chunks with falling tempo so the song slows down step by step"""
    n = len(tempos); cd = d / n; V = []; W = []
    for i, tp in enumerate(tempos):
        v, w = seg(f"{name}{i}", src, s + i*cd, cd + 0.03, tp)
        V.append(v); W.append(w)
    def join(xs):
        o = xs[0]
        for x in xs[1:]:
            f = int(0.015*SR); fade = np.linspace(0, 1, f)
            o = np.concatenate([o[:-f], o[-f:]*(1-fade) + x[:f]*fade, x[f:]])
        return o
    return join(V), join(W)
song1 = f"{R}/rec1_clean.wav"
parts = [  # (timeline start, voice, whistle)
    (0.00,) + tuple(seg("s1n", song1, 14.98, 3.5)),
    (3.50,) + tuple(seg("s1f", song1, 18.48, 6.2, 2.0)),
    (6.60,) + tuple(ramp("s1r", song1, 24.68, 2.82, [1.6, 1.25, 1.0, 0.8])),  # lands with A1's stop
    (10.20,) + tuple(seg("s2f", f"{R}/rec3.wav", 8.0, 5.0, 2.0)),
    (12.70,) + tuple(seg("s2n", f"{R}/rec3.wav", 13.0, 2.7)),
]
L = int(16.8*SR); voice = np.zeros(L); whis = np.zeros(L)
for t0, v, w in parts:
    i = int(t0*SR)
    v = v / (np.abs(v).max() + 1e-9) * 0.8
    voice[i:i+len(v)] += v[:L-i]
    j = i + int(0.10*SR)  # whistle trails her by a hair: he is following
    whis[j:j+len(w)] += w[:L-j] / (np.abs(w).max() + 1e-9) * 0.7
# whoever is on screen is louder; the other one comes through the open door
shots = [(0, 3.0, "A"), (3.0, 5.2, "B"), (5.2, 6.6, "C"), (6.6, 10.2, "A"), (10.2, 11.4, "B"),
         (11.4, 12.8, "C"), (12.8, 16.8, "A")]
gain = {"A": (0.8, 0.8), "B": (1.0, 0.5), "C": (0.55, 1.0)}
gv = np.zeros(L); gw = np.zeros(L)
for s, e, k in shots:
    gv[int(s*SR):int(e*SR)] = gain[k][0]; gw[int(s*SR):int(e*SR)] = gain[k][1]
sm = np.ones(int(0.05*SR)) / int(0.05*SR)
gv = np.convolve(gv, sm, "same"); gw = np.convolve(gw, sm, "same")
mix = voice*gv + whis*gw
# both stop the instant mom's line ends
cut = int(15.25*SR); f = int(0.06*SR)
mix[cut:cut+f] *= np.linspace(1, 0, f); mix[cut+f:] = 0
mom, msr = sf.read("../audio/m1_offscreen.wav")
if mom.ndim > 1: mom = mom.mean(1)
assert msr == SR, msr
mi = int(13.35*SR); mix[mi:mi+len(mom)] = mix[mi:mi+len(mom)]*0.45 + mom*1.1
mix = mix / np.abs(mix).max() * 0.9
sf.write("tmp/final_audio.wav", mix, SR)
print("ok", len(mix)/SR)
