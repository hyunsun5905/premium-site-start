# son's whistle: follow the daughter's sung melody (pyin) an octave up, with breath noise
import librosa, numpy as np, soundfile as sf, sys
from scipy.ndimage import median_filter
src, dst = sys.argv[1], sys.argv[2]
start = float(sys.argv[3]) if len(sys.argv) > 3 else 0
dur = float(sys.argv[4]) if len(sys.argv) > 4 else None
sr = 44100; hop = 256
y, _ = librosa.load(src, sr=sr, offset=start, duration=dur)
f0, vflag, vprob = librosa.pyin(y, fmin=180, fmax=1100, sr=sr, frame_length=2048, hop_length=hop)
f0 = np.where(vflag, f0, np.nan)
# fill gaps shorter than 0.12s so notes don't stutter
idx = np.arange(len(f0)); good = ~np.isnan(f0)
gap = np.zeros(len(f0), bool); run = 0
for i in range(len(f0)):
    run = 0 if good[i] else run + 1
filled = np.interp(idx, idx[good], f0[good]) if good.any() else np.zeros(len(f0))
nanrun = np.zeros(len(f0), int); c = 0
for i in range(len(f0)):
    c = 0 if good[i] else c + 1; nanrun[i] = c
on = good.copy()
maxgap = int(0.12 * sr / hop)
for i in range(len(f0)):
    if not good[i]:
        j = i
        while j < len(f0) and not good[j]: j += 1
        k = i
        while k > 0 and not good[k - 1]: k -= 1
        if j - k <= maxgap and k > 0 and j < len(f0): on[i] = True
f = median_filter(filled, 5) * 2.0          # whistle sits an octave above her voice
rms = librosa.feature.rms(y=y, frame_length=2048, hop_length=hop)[0][:len(f)]
env = np.clip(rms / (np.percentile(rms[on], 90) + 1e-6), 0, 1) * on
env = np.convolve(env, np.ones(6) / 6, 'same')
t = np.arange(len(y)) / sr
fr = np.interp(t, np.arange(len(f)) * hop / sr, f)
fr *= 1 + 0.006 * np.sin(2 * np.pi * 5.5 * t)   # gentle vibrato
ph = 2 * np.pi * np.cumsum(fr) / sr
tone = np.sin(ph) + 0.08 * np.sin(2 * ph)
noise = np.random.randn(len(t))
from scipy.signal import butter, lfilter
BREATH = float(sys.argv[5]) if len(sys.argv) > 5 else 0.02   # breath hiss level (0.10 sounded too windy)
b, a = butter(2, [1000 / (sr / 2), 2500 / (sr / 2)], "band")
breath = lfilter(b, a, noise) * BREATH
e = np.interp(t, np.arange(len(env)) * hop / sr, env)
out = (tone + breath) * e * 0.35
sf.write(dst, out.astype(np.float32), sr)
print('voiced', round(on.mean(), 2), 'median whistle Hz', round(float(np.median(f[on])) if on.any() else 0))
