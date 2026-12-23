"""The name of the game in brass and copper letters: art/ui/logo.webp, and the icon."""
import math
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from PIL import Image, ImageDraw, ImageFilter, ImageFont
f = TTFont("art/fredoka.woff2"); f.flavor = None
axes = {a.axisTag: a.defaultValue for a in f["fvar"].axes}; axes["wght"] = 700
instantiateVariableFont(f, axes, inplace=True, overlap=True); f.save("/tmp/fredoka700.ttf")
W, H = 1500, 640
def ramp(stops, h):
    g = Image.new("RGB", (1, h))
    for y in range(h):
        t = y / (h - 1) * (len(stops) - 1); i = min(int(t), len(stops) - 2); u = t - i
        g.putpixel((0, y), tuple(int(a + (b - a) * u) for a, b in zip(stops[i], stops[i + 1])))
    return g
def line(text, size, y, stops, im):
    font = ImageFont.truetype("/tmp/fredoka700.ttf", size); m = Image.new("L", (W, H), 0); d = ImageDraw.Draw(m)
    w = d.textlength(text, font=font); x = (W - w) / 2
    for i, ch in enumerate(text):       # a little out of line, like letters nailed up by hand
        dy = [0, -7, 5, -4, 6, -6, 3, -5][i % 8]; d.text((x, y + dy), ch, font=font, fill=255); x += d.textlength(ch, font=font)
    grow = lambda r: m.filter(ImageFilter.GaussianBlur(r)).point(lambda v: max(0, min(255, (v - 26) * 9)))
    ink = Image.new("RGBA", (W, H), (43, 26, 18, 255)); ink.putalpha(grow(15)); low = Image.new("RGBA", (W, H), (0, 0, 0, 0)); low.paste(ink, (0, 14), ink)
    im.alpha_composite(low); im.alpha_composite(ink)
    cream = Image.new("RGBA", (W, H), (255, 240, 205, 255)); cream.putalpha(grow(5.5)); im.alpha_composite(cream)
    box = m.getbbox(); col = Image.new("RGB", (W, H)); col.paste(ramp(stops, box[3] - box[1]).resize((W, box[3] - box[1])), (0, box[1])); im.paste(col, (0, 0), m)
    hi = Image.new("L", (W, H), 0); hi.paste(m, (0, 7)); shine = Image.composite(Image.new("L", (W, H), 0), m, hi).filter(ImageFilter.GaussianBlur(1.2))
    im.paste(Image.new("RGB", (W, H), (255, 252, 230)), (0, 0), shine)
big = Image.new("RGBA", (W, H), (0, 0, 0, 0))
line("Mechanic", 300, 262, [(255, 178, 116), (226, 116, 62), (170, 66, 34)], big)
line("Pocket", 270, 10, [(255, 233, 130), (247, 184, 56), (196, 118, 26)], big)
big = big.crop(big.getbbox()); big.save("art/ui/logo.webp", quality=92); print(big.size)
