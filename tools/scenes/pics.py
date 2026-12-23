"""The pictures inside two puzzles: python pics.py <folder of all.sh>
sky1-3 for the star rings, locket3 for the last slide. They show the people and the town of the game itself."""
import sys, os, math, random; from PIL import Image, ImageDraw, ImageFilter
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."); A = os.path.join(root, "art")

def rgb(c): return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))
def fall(size, top, low):
    im = Image.new("RGB", (1, size[1])); a, b = rgb(top), rgb(low)
    for y in range(size[1]): t = y / (size[1] - 1); im.putpixel((0, y), tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3)))
    return im.resize(size).convert("RGBA")

def sky(n, who, top, low, hill, front, high, at):
    S = 1536; r = random.Random(n); im = fall((S, S), top, low); d = ImageDraw.Draw(im)
    for _ in range(90):
        a, q, s = r.uniform(0, math.tau), S * .49 * math.sqrt(r.random()), r.choice((3, 4, 5, 8)); x, y = S / 2 + math.cos(a) * q, S / 2 + math.sin(a) * q; d.ellipse((x - s, y - s, x + s, y + s), fill=(255, 246, 214, 255))
    for a, q, s in ((2.5, .40, 30), (3.7, .36, 24), (5.0, .41, 26), (.35, .40, 30)):        # a few large ones that say which way is up
        x, y = S / 2 + math.cos(a) * q * S, S / 2 - math.sin(a) * q * S; d.polygon([(x + math.sin(math.pi * i / 5) * (s if i % 2 == 0 else s * .45), y - math.cos(math.pi * i / 5) * (s if i % 2 == 0 else s * .45)) for i in range(10)], fill=(255, 224, 122, 255))
    glow = Image.new("RGBA", (S, S)); g = ImageDraw.Draw(glow); mx, my = S * .735, S * .235; g.ellipse((mx - 190, my - 190, mx + 190, my + 190), fill=(255, 236, 170, 110)); im.alpha_composite(glow.filter(ImageFilter.GaussianBlur(60)))
    m = Image.new("L", (S, S)); g = ImageDraw.Draw(m); g.ellipse((mx - 110, my - 110, mx + 110, my + 110), fill=255); g.ellipse((mx - 160, my - 140, mx + 50, my + 70), fill=0); im.paste((255, 240, 190, 255), (0, 0), m)
    d = ImageDraw.Draw(im); d.ellipse((-S * .5, S * .74, S * 1.1, S * 1.9), fill=rgb(hill)); d.ellipse((S * .1, S * .80, S * 1.7, S * 1.9), fill=rgb(front))
    p = Image.open(f"{A}/cast/{who}.webp").convert("RGBA"); h = round(S * high); p = p.resize((round(p.width * h / p.height), h), Image.LANCZOS)
    sh = Image.new("RGBA", (S, S)); ImageDraw.Draw(sh).ellipse((S * at[0] - p.width * .36, S * at[1] - 34, S * at[0] + p.width * .36, S * at[1] + 34), fill=(10, 8, 30, 120)); 
    if who != "luma": im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(14)))
    im.alpha_composite(p, (round(S * at[0] - p.width / 2), round(S * at[1] - h))); im.resize((896, 896), Image.LANCZOS).convert("RGB").save(f"{A}/pics/sky{n}.webp", quality=90, method=6)

sky(1, "luma", "#20226a", "#5a5cb8", "#3f3a86", "#322b6c", .62, (.49, .82))
sky(2, "pigeon", "#123a5e", "#3f9aa6", "#2f7078", "#235960", .62, (.5, .88))
sky(3, "clementine", "#3b1f66", "#c25f8c", "#7d3a70", "#5f2b5c", .66, (.49, .9))
near = sys.argv[1] + "/s/street-day_near.png"
if os.path.exists(near):
    n = Image.open(near).convert("RGBA"); im = fall(n.size, "#3f9fe6", "#d6f1fb"); c = Image.open(sys.argv[1] + "/s/cloud-1.png").convert("RGBA"); k = n.width / 2304
    for x, y, s in ((760, 40, .62), (1180, 150, .4)): q = c.resize((round(c.width * s * k), round(c.height * s * k)), Image.LANCZOS); im.alpha_composite(q, (round(x * k), round(y * k)))
    im.alpha_composite(Image.open(near.replace("near", "far")).convert("RGBA")); im.alpha_composite(n)
    im = im.crop([round(v * k) for v in (652, 14, 1660, 770)])
    im.resize((1152, 864), Image.LANCZOS).convert("RGB").save(f"{A}/pics/locket3.webp", quality=90, method=6)
