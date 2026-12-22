# EP18 v5 audio: his real whistle is already in her recordings, so no synth whistle; was v4 audio (만찬가 fast at 1.7x and longer, 연애의 조건 at normal speed and longer); was v3: 만찬가 (new take n4, his voice at 15.5-19.5s skipped) -> 연애의 조건 (n3); retimed to the Veo clips (she goes 2x when her hands fly up in B): daughter's real singing + synthesized whistle, placed on the shot timeline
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
    """split into chunks with falling tempo; whistle is tracked on the whole span (short chunks lose pitch)"""
    run("ffmpeg", "-y", "-ss", str(s), "-t", str(d), "-i", src, "-ac", "1", "-ar", str(SR), f"{T}/{name}_v0.wav")
    run(PY, "-I", "make_whistle.py", src, f"{T}/{name}_w0.wav", str(s), str(d), "0.02")
    n = len(tempos); cd = d / n; out = []
    for k in ("v", "w"):
        xs = []
        for i, tp in enumerate(tempos):
            run("ffmpeg", "-y", "-i", f"{T}/{name}_{k}0.wav", "-af", f"atrim={i*cd}:{(i+1)*cd + 0.015},asetpts=N/SR/TB,atempo={tp}", "-ar", str(SR), "-ac", "1", f"{T}/{name}{i}_{k}.wav")
            xs.append(sf.read(f"{T}/{name}{i}_{k}.wav")[0])
        o = xs[0]
        for x in xs[1:]:
            f = int(0.015*SR); fade = np.linspace(0, 1, f)
            o = np.concatenate([o[:-f], o[-f:]*(1-fade) + x[:f]*fade, x[f:]])
        out.append(o)
    return out
song1 = f"{R}/n4_clean.wav"
song2 = f"{R}/n3_clean.wav"
WH = 0.0  # real whistle is in the recordings
parts = [  # (timeline start, voice, whistle)
    (0.00,) + tuple(seg("t1n", song1, 0.5, 3.5)),
    (3.50,) + tuple(seg("t1f", song1, 4.0, 7.65, 1.7)),
    (8.00,) + tuple(ramp("t1r", song1, 11.65, 2.8, [1.5, 1.25, 1.0, 0.8])),  # lands with A1's stop at 10.6
    (11.60,) + tuple(seg("w2n", song2, 0.5, 5.3)),
]
L = int(18.2*SR); voice = np.zeros(L); whis = np.zeros(L)
for t0, v, w in parts:
    i = int(t0*SR)
    v = v / (np.abs(v).max() + 1e-9) * 0.8
    voice[i:i+len(v)] += v[:L-i]
    j = i + int(0.10*SR)  # whistle trails her by a hair: he is following
    whis[j:j+len(w)] += w[:L-j] / (np.abs(w).max() + 1e-9) * 0.7 * WH
# whoever is on screen is louder; the other one comes through the open door
shots = [(0, 3.0, "A"), (3.0, 5.2, "B"), (5.2, 8.0, "C"), (8.0, 11.6, "A"), (11.6, 12.8, "B"),
         (12.8, 14.2, "C"), (14.2, 18.2, "A")]
gain = {"A": (1.0, 0.0), "B": (1.0, 0.0), "C": (1.0, 0.0)}  # one mixed track, keep it steady
gv = np.zeros(L); gw = np.zeros(L)
for s, e, k in shots:
    gv[int(s*SR):int(e*SR)] = gain[k][0]; gw[int(s*SR):int(e*SR)] = gain[k][1]
sm = np.ones(int(0.05*SR)) / int(0.05*SR)
gv = np.convolve(gv, sm, "same"); gw = np.convolve(gw, sm, "same")
mix = voice*gv + whis*gw
# both stop the instant mom's line ends
cut = int(16.65*SR); f = int(0.06*SR)
mix[cut:cut+f] *= np.linspace(1, 0, f); mix[cut+f:] = 0
mom, msr = sf.read("../audio/m1_offscreen.wav")
if mom.ndim > 1: mom = mom.mean(1)
assert msr == SR, msr
mi = int(14.7*SR); mix[mi:mi+len(mom)] = mix[mi:mi+len(mom)]*0.45 + mom*1.1
mix = mix / np.abs(mix).max() * 0.9
sf.write("tmp/final_audio_v5.wav", mix, SR)
print("ok", len(mix)/SR)
