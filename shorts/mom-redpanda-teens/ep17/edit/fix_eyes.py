# B2: Veo turned mom's brown eyes green -> find the green iris rings and recolor them brown
import cv2, numpy as np, sys, subprocess
src, dst = sys.argv[1], sys.argv[2]
cap = cv2.VideoCapture(src); fps = cap.get(5)
w, h = int(cap.get(3)), int(cap.get(4))
# pipe raw frames to x264 (cv2's mp4v writer blurred the fur)
# only the recolored irises go out as an alpha layer; ffmpeg overlays them so every other pixel stays untouched
ff = subprocess.Popen(['ffmpeg','-v','error','-y','-i',src,'-f','rawvideo','-pix_fmt','bgra','-s',f'{w}x{h}','-r',str(fps),'-i','-','-filter_complex','[1]format=yuva420p[e];[0][e]overlay=format=yuv420','-c:v','libx264','-crf','12','-preset','slow','-pix_fmt','yuv420p',dst], stdin=subprocess.PIPE)
while True:
    ok, f = cap.read()
    if not ok: break
    x = f.astype(np.float32); B, G, R = x[..., 0], x[..., 1], x[..., 2]
    raw = ((G >= 0.78 * R) & (G > B * 1.2) & (G > 35)).astype(np.uint8)
    raw[:150] = 0; raw[650:] = 0
    n, lab, st, _ = cv2.connectedComponentsWithStats(raw, 8)
    m = np.zeros((h, w), np.uint8)
    for i in range(1, n):
        bx, by, bw, bh, a = st[i]
        if 8 <= bw <= 70 and 3 <= bh <= 70 and 0.5 <= bw / bh <= 6 and a >= 10 and (a / (bw * bh) < 0.85 or bh < 12) and 150 < bx < 600:
            m[lab == i] = 1
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
    m = cv2.GaussianBlur(m.astype(np.float32), (5, 5), 0)[..., None]
    hsv = cv2.cvtColor(f, cv2.COLOR_BGR2HSV).astype(np.float32)
    hsv[..., 0] = 12; hsv[..., 1] = np.clip(hsv[..., 1] * 0.9, 0, 255); hsv[..., 2] *= 0.7
    brown = cv2.cvtColor(hsv.astype(np.uint8), cv2.COLOR_HSV2BGR).astype(np.float32)
    ff.stdin.write(np.dstack([brown, m * 255]).astype(np.uint8).tobytes())
ff.stdin.close(); ff.wait()
