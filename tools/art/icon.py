"""Puts the picture of Kip (tests/icon.gd) on a blue-green disc: icon.png and the Android layers."""
import sys
from PIL import Image, ImageDraw
k = Image.open(sys.argv[1]).convert("RGBA"); n = 1024
bg = Image.new("RGB", (1, n))
for y in range(n): bg.putpixel((0, y), tuple(int(a + (b - a) * y / n) for a, b in zip((94, 170, 164), (40, 84, 92))))
bg = bg.resize((n, n)).convert("RGBA")
ImageDraw.Draw(bg).ellipse((n * .14, n * .14, n * .86, n * .86), fill=(255, 226, 150, 255))
def on(back, s):
    q = k.resize((int(n * s),) * 2, Image.LANCZOS); out = back.copy(); out.alpha_composite(q, ((n - q.width) // 2, (n - q.height) // 2 + 14)); return out
m = Image.new("L", (n, n), 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, n - 1, n - 1), 210, fill=255)
full = on(bg, .98); full.putalpha(m); full.resize((512, 512), Image.LANCZOS).save("icon.png")
bg.convert("RGB").resize((432, 432)).save("art/ui/icon_back.png"); on(Image.new("RGBA", (n, n), (0, 0, 0, 0)), .72).resize((432, 432), Image.LANCZOS).save("art/ui/icon_front.png")
