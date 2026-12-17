# phone POV inserts (lock screen, chess) + time badge, all free graphics
import math
from PIL import Image, ImageDraw, ImageFilter, ImageFont
F = "../../edit/fonts/Pretendard-ExtraBold.otf"
SYM = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
def phone(bgsrc, out, draw_screen, glow=(0, 0, 0)):
    bg = Image.open(bgsrc).convert("RGB").resize((1080, 1920)).filter(ImageFilter.GaussianBlur(28))
    bg = Image.blend(bg, Image.new("RGB", bg.size, (10, 10, 15)), 0.4)
    W, H = 640, 1240; x0, y0 = (1080-W)//2, (1920-H)//2 - 20
    d = ImageDraw.Draw(bg); d.rounded_rectangle([x0-22, y0-22, x0+W+22, y0+H+22], 96, fill=(28, 28, 32))
    scr = Image.new("RGB", (W, H)); draw_screen(scr, ImageDraw.Draw(scr), W, H)
    m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, W, H], 80, fill=255)
    bg.paste(scr, (x0, y0), m)
    ImageDraw.Draw(bg).rounded_rectangle([x0+W//2-80, y0+24, x0+W//2+80, y0+62], 19, fill=(10, 10, 12))
    bg.save(out)
def ctext(d, t, y, f, c, W): d.text(((W-d.textlength(t, font=f))/2, y), t, font=f, fill=c)
def lock(scr, d, W, H):
    for y in range(H): k = y/H; d.line([(0, y), (W, y)], fill=(int(25+20*k), int(30+25*k), int(60+50*k)))
    # padlock
    cx, cy = W//2, 420
    d.rounded_rectangle([cx-70, cy-150, cx+70, cy+10], 70, outline=(240, 240, 245), width=26)
    d.rounded_rectangle([cx-110, cy-40, cx+110, cy+130], 30, fill=(240, 240, 245))
    d.ellipse([cx-18, cy+20, cx+18, cy+56], fill=(40, 50, 90)); d.rectangle([cx-8, cy+40, cx+8, cy+90], fill=(40, 50, 90))
    ctext(d, "사용 시간이 끝났어요", 640, ImageFont.truetype(F, 50), (255, 255, 255), W)
    ctext(d, "22:00 ~ 07:00 잠금", 720, ImageFont.truetype(F, 40), (190, 200, 230), W)
    ctext(d, "자녀 폰 관리", H-150, ImageFont.truetype(F, 34), (150, 160, 200), W)
def chess(scr, d, W, H):
    d.rectangle([0, 0, W, H], fill=(38, 36, 33))
    fs = ImageFont.truetype(F, 34)
    d.rounded_rectangle([W//2-150, 80, W//2+150, 130], 25, fill=(60, 170, 90))
    d.rounded_rectangle([W//2-128, 96, W//2-104, 120], 4, fill=(255, 255, 255))
    d.arc([W//2-124, 80, W//2-100, 104], 180, 360, fill=(255, 255, 255), width=5)
    d.text((W//2-92, 84), "잠금 해제됨", font=ImageFont.truetype(F, 32), fill=(255, 255, 255))
    d.text((40, 150), "상대 1,180", font=fs, fill=(200, 200, 200)); d.text((W-150, 150), "0:42", font=fs, fill=(200, 200, 200))
    s = 70; bx, by = (W-8*s)//2, 300
    board = ["r...k..r", "ppp..ppp", "..n.....", "...Qp...", "....P...", "..N..q..", "PPP..PPP", "R...K..R"]
    pf = ImageFont.truetype(SYM, 58)
    G = {"k": "♚", "q": "♛", "r": "♜", "b": "♝", "n": "♞", "p": "♟"}
    for r in range(8):
        for c in range(8):
            col = (238, 238, 210) if (r+c) % 2 == 0 else (118, 150, 86)
            if (r, c) in [(3, 3), (5, 5)]: col = (246, 246, 105) if (r+c) % 2 == 0 else (186, 202, 68)
            d.rectangle([bx+c*s, by+r*s, bx+(c+1)*s, by+(r+1)*s], fill=col)
            ch = board[r][c]
            if ch != ".":
                g = G[ch.lower()]; fill = (250, 250, 250) if ch.isupper() else (25, 25, 25)
                tw = d.textlength(g, font=pf)
                d.text((bx+c*s+(s-tw)/2, by+r*s+2), g, font=pf, fill=fill, stroke_width=2, stroke_fill=(25, 25, 25) if ch.isupper() else (250, 250, 250))
    d.text((40, by+8*s+30), "나 1,204", font=fs, fill=(255, 255, 255)); d.text((W-150, by+8*s+30), "1:15", font=fs, fill=(255, 255, 255))
    d.rounded_rectangle([60, H-230, W-60, H-130], 24, fill=(129, 182, 76))
    ctext(d, "한 판 더", H-215, ImageFont.truetype(F, 50), (255, 255, 255), W)
phone("../assets/frame_A.png", "overlays/ins_lock.png", lock)
phone("../assets/frame_B.png", "overlays/ins_chess.png", chess)
# time badge in the EP15 style
b = Image.new("RGBA", (300, 150), (0, 0, 0, 0)); d = ImageDraw.Draw(b)
d.rounded_rectangle([0, 0, 299, 149], 26, fill=(15, 15, 20, 215))
d.text((26, 18), "밤 10시", font=ImageFont.truetype(F, 34), fill=(255, 214, 90))
d.text((26, 62), "거실", font=ImageFont.truetype(F, 54), fill=(255, 255, 255))
b.save("overlays/t_night.png")
