# B2: Veo turned mom's brown eyes green -> find the two irises (a side-by-side pair) and recolor only inside small circles around them
import cv2, numpy as np, sys, subprocess
src, dst = sys.argv[1], sys.argv[2]
cap = cv2.VideoCapture(src); fps = cap.get(5)
w, h = int(cap.get(3)), int(cap.get(4))
# only the recolored irises go out as an alpha layer; ffmpeg overlays them so every other pixel stays untouched
ff = subprocess.Popen(['ffmpeg','-v','error','-y','-i',src,'-f','rawvideo','-pix_fmt','bgra','-s',f'{w}x{h}','-r',str(fps),'-i','-',
                       '-filter_complex','[1]format=yuva420p[e];[0][e]overlay=format=yuv420','-c:v','libx264','-crf','12','-preset','slow','-pix_fmt','yuv420p',dst], stdin=subprocess.PIPE)
prev = None; R = 30
yy, xx = np.mgrid[0:h, 0:w]
while True:
    ok, f = cap.read()
    if not ok: break
    x = f.astype(np.float32); B, G, Rr = x[..., 0], x[..., 1], x[..., 2]
    raw = ((G >= 0.78 * Rr) & (G > B * 1.2) & (G > 35)).astype(np.uint8)
    n, lab, st, cen = cv2.connectedComponentsWithStats(raw, 8)
    cand = [(cen[i][0], cen[i][1], st[i][4]) for i in range(1, n)
            if 30 <= st[i][4] <= 900 and 260 < cen[i][0] < 540 and 330 < cen[i][1] < 560 and st[i][2] <= 70 and st[i][3] <= 70]
    best = None
    for i in range(len(cand)):
        for j in range(len(cand)):
            a, b = cand[i], cand[j]
            dx, dy = b[0] - a[0], abs(b[1] - a[1])
            if 75 <= dx <= 170 and dy <= 30:
                score = min(a[2], b[2]) - (0 if prev is None else 2 * (abs(a[0] - prev[0][0]) + abs(a[1] - prev[0][1])))
                if best is None or score > best[0]: best = (score, (a[0], a[1]), (b[0], b[1]))
    if best: prev = (best[1], best[2])
    m = np.zeros((h, w), np.float32)
    if prev:
        circ = np.zeros((h, w), np.uint8)
        for cx, cy in prev: cv2.circle(circ, (int(cx), int(cy)), R, 1, -1)
        m = (raw * circ).astype(np.uint8)
        m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8)).astype(np.float32)
        m = cv2.GaussianBlur(m, (5, 5), 0)
    m = m[..., None]
    hsv = cv2.cvtColor(f, cv2.COLOR_BGR2HSV).astype(np.float32)
    hsv[..., 0] = 12; hsv[..., 1] = np.clip(hsv[..., 1] * 0.9, 0, 255); hsv[..., 2] *= 0.7
    brown = cv2.cvtColor(hsv.astype(np.uint8), cv2.COLOR_HSV2BGR).astype(np.float32)
    ff.stdin.write(np.dstack([brown, m * 255]).astype(np.uint8).tobytes())
ff.stdin.close(); ff.wait()
