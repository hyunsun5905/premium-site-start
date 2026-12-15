from PIL import Image, ImageDraw, ImageFont
F="../../edit/fonts/Pretendard-ExtraBold.otf"
def badge(name, big, small=None):
    fb=ImageFont.truetype(F,84); fs=ImageFont.truetype(F,40)
    w=max(fb.getbbox(big)[2], fs.getbbox(small)[2] if small else 0)+90
    h=150 if small else 120
    im=Image.new("RGBA",(w,h),(0,0,0,0)); d=ImageDraw.Draw(im)
    d.rounded_rectangle([0,0,w-1,h-1],radius=34,fill=(20,20,26,215))
    y=8
    if small:
        d.text((w//2,10),small,font=fs,fill=(255,214,90),anchor="ma"); y=52
    d.text((w//2,y),big,font=fb,fill=(255,255,255),anchor="ma")
    im.save(f"overlays/{name}.png")
badge("t0920","9:20","토요일 오전")
badge("t0925","9:25","토요일 오전")
badge("t0933","9:33","토요일 오전")
badge("t0941","9:41","토요일 오전")
badge("t0949","9:49","토요일 오전")
badge("t0956","9:56","학원 10시 시작")
