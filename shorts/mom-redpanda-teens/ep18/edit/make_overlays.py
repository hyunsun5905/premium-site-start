# EP18 badges in the EP15/17 style (small coloured line + big white line)
from PIL import Image, ImageDraw, ImageFont
import os
F = "../../edit/fonts/Pretendard-ExtraBold.otf"
os.makedirs("overlays", exist_ok=True)
def badge(name, small, big, col=(255, 214, 90)):
    fs, fb = ImageFont.truetype(F, 34), ImageFont.truetype(F, 54)
    d0 = ImageDraw.Draw(Image.new("RGB", (1, 1)))
    w = int(max(d0.textlength(small, font=fs), d0.textlength(big, font=fb))) + 56
    b = Image.new("RGBA", (w, 150), (0, 0, 0, 0)); d = ImageDraw.Draw(b)
    d.rounded_rectangle([0, 0, w-1, 149], 26, fill=(15, 15, 20, 215))
    d.text((28, 18), small, font=fs, fill=col); d.text((28, 62), big, font=fb, fill=(255, 255, 255))
    b.save(f"overlays/{name}.png")
badge("t_night", "밤 9시", "공부 중")
badge("song1", "1곡째", "만찬가", col=(120, 200, 255))
badge("song2", "2곡째", "연애의 조건", col=(120, 200, 255))
badge("song3", "3곡째", "하얀 그리움", col=(120, 200, 255))
badge("x2", "속도", "×2", col=(255, 110, 110))
badge("slow", "속도", "점점 느리게…", col=(90, 220, 120))
badge("x17", "속도", "×1.7", col=(255, 110, 110))
