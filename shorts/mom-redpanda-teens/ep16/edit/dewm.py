# remove semi-transparent sparkle watermarks by reverse alpha blending with a template taken from frame B
import cv2, numpy as np
def gray(im): return cv2.cvtColor(im, cv2.COLOR_BGR2GRAY).astype(np.float32)
B = cv2.imread("raw_B.webp"); h, w = B.shape[:2]; x0, y0 = w-220, h-220
g = gray(B)[y0:, x0:]; bg = cv2.medianBlur(g.astype(np.uint8), 41).astype(np.float32)
d = g - bg
m = (d > 12).astype(np.uint8)
n, lab, st, _ = cv2.connectedComponentsWithStats(m)
i = 1 + np.argmax(st[1:, cv2.CC_STAT_AREA]); x, y, ww, hh = st[i, :4]
pad = 6
alpha = np.clip(d / np.maximum(255 - bg, 1), 0, 1)[y-pad:y+hh+pad, x-pad:x+ww+pad]
core = (lab == i)[y-pad:y+hh+pad, x-pad:x+ww+pad].astype(np.uint8)
ff = core.copy(); cv2.floodFill(ff, None, (0, 0), 2); hole = (ff == 0)
amax = np.percentile(alpha[core > 0], 90)
alpha[hole] = amax  # the bright centre is pure watermark too
alpha = cv2.GaussianBlur(alpha, (3, 3), 0)
np.save("../edit/tmp/alpha.npy", alpha)
print("template", alpha.shape, "amax", round(float(amax), 3))

def remove(src, dst, nstars, ks=None):
    im = cv2.imread(src).astype(np.float32); H, W = im.shape[:2]
    gg = gray(im.astype(np.uint8)); X0, Y0 = W-240, H-240
    roi = gg[Y0:, X0:]; dd = roi - cv2.medianBlur(roi.astype(np.uint8), 41).astype(np.float32)
    found = []
    for s in np.arange(0.5, 1.31, 0.05):
        t = cv2.resize(alpha, None, fx=s, fy=s)
        if t.shape[0] >= roi.shape[0]: continue
        r = cv2.matchTemplate(dd, (t*60).astype(np.float32), cv2.TM_CCOEFF_NORMED)
        for _ in range(nstars):
            _, mv, _, ml = cv2.minMaxLoc(r); found.append((mv, s, ml))
            cv2.rectangle(r, (ml[0]-20, ml[1]-20), (ml[0]+20, ml[1]+20), -1, -1)
    found.sort(key=lambda f: -f[0]); picks = []
    for f in found:
        c = (f[2][0] + alpha.shape[1]*f[1]/2, f[2][1] + alpha.shape[0]*f[1]/2)
        if all(abs(c[0]-p[3][0]) > 15 or abs(c[1]-p[3][1]) > 15 for p in picks): picks.append((*f, c))
        if len(picks) == nstars: break
    picks.sort(key=lambda p: p[2][1])
    for j, (mv, s, ml, c) in enumerate(picks):
        t = cv2.resize(alpha, None, fx=s, fy=s); th, tw = t.shape
        px, py = X0 + ml[0], Y0 + ml[1]
        best = None
        for k in ([ks[j]] if ks else np.arange(0.6, 2.6, 0.05)):
            a = np.clip(t*k, 0, 0.95)[..., None]
            patch = im[py:py+th, px:px+tw]
            fix = (patch - a*255) / (1 - a)
            inner = t > 0.5*t.max(); ring = t < 0.02
            err = abs(fix[inner].mean() - patch[ring].mean())
            if best is None or err < best[0]: best = (err, k, fix)
        im[py:py+th, px:px+tw] = np.clip(best[2], 0, 255)
        # clean the faint anti-aliased outline left by the blend
        band = ((t > 0.03) & (t < 0.6*t.max())).astype(np.uint8)
        band = cv2.dilate(band, np.ones((3, 3), np.uint8))
        mk = np.zeros((H, W), np.uint8); mk[py:py+th, px:px+tw] = band*255
        im = cv2.inpaint(np.clip(im, 0, 255).astype(np.uint8), mk, 3, cv2.INPAINT_TELEA).astype(np.float32)
        print(src, "star at", (px, py), "scale", round(s, 2), "score", round(mv, 2), "k", round(best[1], 2))
    cv2.imwrite(dst, im.astype(np.uint8))
remove("raw_A.webp", "frame_A.png", 2, ks=[1.05, 1.75])  # tuned by eye on the beige sofa
remove("raw_B.webp", "frame_B.png", 1)
remove("raw_C.webp", "frame_C.png", 1)
