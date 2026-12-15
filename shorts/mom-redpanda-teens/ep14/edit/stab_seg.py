# lock a segment to its background: track a static patch with phase correlation, shift frames back, slight zoom hides edges
import cv2, numpy as np, sys, subprocess
src,out,t0,t1=sys.argv[1],sys.argv[2],float(sys.argv[3]),float(sys.argv[4])
x0,y0,x1,y1=map(int,sys.argv[5:9]); zoom=1.04
cap=cv2.VideoCapture(src); fps=cap.get(5); W=int(cap.get(3)); H=int(cap.get(4))
cap.set(cv2.CAP_PROP_POS_MSEC,t0*1000)
p=subprocess.Popen(["ffmpeg","-v","error","-y","-f","rawvideo","-pix_fmt","bgr24","-s",f"{W}x{H}","-r",str(fps),"-i","-",
  "-c:v","libx264","-crf","14","-pix_fmt","yuv420p",out],stdin=subprocess.PIPE)
ref=None; n=0; acc=np.zeros(2)
while True:
    ok,f=cap.read()
    if not ok or n>=round((t1-t0)*fps): break
    g=cv2.cvtColor(f,cv2.COLOR_BGR2GRAY).astype(np.float32)[y0:y1,x0:x1]
    if ref is None: ref=g; d=(0,0)
    else:
        (dx,dy),r=cv2.phaseCorrelate(ref,g); d=(dx,dy) if r>0.3 and abs(dx)+abs(dy)<20 else tuple(acc)
    acc=np.array(d)
    M=np.array([[zoom,0,-d[0]*zoom+(1-zoom)*W/2],[0,zoom,-d[1]*zoom+(1-zoom)*H/2]],np.float32)
    p.stdin.write(cv2.warpAffine(f,M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT).tobytes()); n+=1
p.stdin.close(); p.wait(); print(out,n,"frames")
