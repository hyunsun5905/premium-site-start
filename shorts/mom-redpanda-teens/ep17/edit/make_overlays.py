# badges in the EP15 style (small coloured line + big white line)
from PIL import Image, ImageDraw, ImageFont
F = "../../edit/fonts/Pretendard-ExtraBold.otf"
def badge(name, small, big, col=(255, 214, 90), heart=False):
    fs, fb = ImageFont.truetype(F, 34), ImageFont.truetype(F, 54)
    d0 = ImageDraw.Draw(Image.new("RGB", (1, 1)))
    w = int(max(d0.textlength(small, font=fs), d0.textlength(big, font=fb))) + 56
    b = Image.new("RGBA", (w, 150), (0, 0, 0, 0)); d = ImageDraw.Draw(b)
    d.rounded_rectangle([0, 0, w-1, 149], 26, fill=(15, 15, 20, 215))
    d.text((28, 18), small, font=fs, fill=col); d.text((28, 62), big, font=fb, fill=(255, 255, 255))
    b.save(f"overlays/{name}.png")
badge("t_vac", "오전 8시", "방학 첫날")
badge("t_office", "오후 3시", "회사")
badge("t_10min", "10분 뒤", "또 전화")
badge("call_son", "전화 왔어요", "아들", col=(90, 220, 120))
badge("call_end", "통화 종료", "아들", col=(255, 110, 110))
