# close-up that follows the face: track a face patch (template match) and move the crop with it
import cv2, numpy as np, sys, subprocess
src,out,t0,t1=sys.argv[1],sys.argv[2],float(sys.argv[3]),float(sys.argv[4])
cx,cy,cw,ch=map(int,sys.argv[5:9]); tx0,ty0,tx1,ty1=map(int,sys.argv[9:13])
cap=cv2.VideoCapture(src); fps=cap.get(5); cap.set(cv2.CAP_PROP_POS_MSEC,t0*1000)
frames=[]
for _ in range(round((t1-t0)*fps)):
    ok,f=cap.read()
    if not ok: break
    frames.append(f)
tpl=cv2.cvtColor(frames[0],cv2.COLOR_BGR2GRAY)[ty0:ty1,tx0:tx1]; offs=[]
for f in frames:
    g=cv2.cvtColor(f,cv2.COLOR_BGR2GRAY); m=60
    sx0,sy0=max(0,tx0-m),max(0,ty0-m); win=g[sy0:ty1+m,sx0:tx1+m]
    r=cv2.matchTemplate(win,tpl,cv2.TM_CCOEFF_NORMED); _,mx,_,loc=cv2.minMaxLoc(r)
    offs.append((sx0+loc[0]-tx0, sy0+loc[1]-ty0) if mx>0.5 else (offs[-1] if offs else (0,0)))
o=np.array(offs,float); k=np.ones(3)/3
o=np.stack([np.convolve(np.pad(o[:,i],1,mode='edge'),k,'valid') for i in range(2)],1)
p=subprocess.Popen(["ffmpeg","-v","error","-y","-f","rawvideo","-pix_fmt","bgr24","-s",f"{cw}x{ch}","-r",str(fps),"-i","-",
  "-c:v","libx264","-crf","14","-pix_fmt","yuv420p",out],stdin=subprocess.PIPE)
H,W=frames[0].shape[:2]
for f,(dx,dy) in zip(frames,o):
    M=np.array([[1,0,-(cx+dx)],[0,1,-(cy+dy)]],np.float32)
    p.stdin.write(cv2.warpAffine(f,M,(cw,ch),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT).tobytes())
p.stdin.close(); p.wait(); print(out,len(frames),"frames, offset range x",o[:,0].min().round(1),o[:,0].max().round(1),"y",o[:,1].min().round(1),o[:,1].max().round(1))
