# phone-screen POV insert + floating hearts (free graphics)
import math
from PIL import Image, ImageDraw, ImageFilter, ImageFont
F = "../../edit/fonts/Pretendard-ExtraBold.otf"
def heart(d, cx, cy, s, fill):
    pts = [(cx + s*16*math.sin(t)**3, cy - s*(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t)))
           for t in [i*2*math.pi/120 for i in range(120)]]
    d.polygon(pts, fill=fill)
bg = Image.open("tmp/bg_ins.png").convert("RGB").filter(ImageFilter.GaussianBlur(28))
bg = Image.blend(bg, Image.new("RGB", bg.size, (10, 10, 15)), 0.35)
W, H = 640, 1240; x0, y0 = (1080-W)//2, (1920-H)//2 - 20
d = ImageDraw.Draw(bg)
d.rounded_rectangle([x0-22, y0-22, x0+W+22, y0+H+22], 96, fill=(28, 28, 32))
scr = Image.new("RGB", (W, H))
sd = ImageDraw.Draw(scr)
for y in range(H):
    k = y/H; sd.line([(0, y), (W, y)], fill=(int(70+90*k), int(40+30*k), int(90+40*k)))
m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, W, H], 80, fill=255)
bg.paste(scr, (x0, y0), m)
d = ImageDraw.Draw(bg)
d.rounded_rectangle([x0+W//2-80, y0+24, x0+W//2+80, y0+62], 19, fill=(10, 10, 12))
f1 = ImageFont.truetype(F, 40); f2 = ImageFont.truetype(F, 92); f3 = ImageFont.truetype(F, 34)
def ctext(t, y, f, c): w = d.textlength(t, font=f); d.text((540-w/2, y), t, font=f, fill=c)
ctext("전화 왔어요", y0+210, f1, (235, 225, 240))
cy = y0+420; d.ellipse([540-120, cy-120, 540+120, cy+120], fill=(255, 190, 215))
heart(d, 540, cy+8, 5.2, (235, 70, 120))
nm = "도윤이"; f2w = d.textlength(nm, font=f2)
d.text((540-f2w/2-34, y0+590), nm, font=f2, fill=(255, 255, 255))
heart(d, 540+f2w/2+10, y0+648, 2.4, (255, 90, 140))
ctext("휴대전화", y0+710, f3, (220, 210, 230))
by = y0+H-200
for bx, col in [(x0+150, (235, 70, 70)), (x0+W-150, (60, 200, 100))]:
    d.ellipse([bx-70, by-70, bx+70, by+70], fill=col)
d.text((x0+150-d.textlength("거절", font=f3)/2, by+86), "거절", font=f3, fill=(240, 240, 240))
d.text((x0+W-150-d.textlength("응답", font=f3)/2, by+86), "응답", font=f3, fill=(240, 240, 240))
bg.save("overlays/phone_insert.png")
h = Image.new("RGBA", (520, 360), (0, 0, 0, 0)); hd = ImageDraw.Draw(h)
for cx, cy, s, c in [(70, 250, 3.2, (255, 95, 150, 235)), (200, 120, 4.4, (255, 70, 130, 240)),
                     (360, 200, 3.0, (255, 140, 180, 230)), (460, 80, 2.4, (255, 95, 150, 220))]:
    heart(hd, cx, cy, s, c)
h.save("overlays/hearts.png")
