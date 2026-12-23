"""Gives the painted cast and the painted things a cut-out paper edge, so they stand clear of
everything behind them. Reads art/cast and art/things as cut from the sheets; run once per new picture."""
import sys, glob
from PIL import Image, ImageFilter
for f in sys.argv[1:]:
    q = Image.open(f).convert("RGBA"); p = Image.new("RGBA", (q.width + 20, q.height + 20), (0, 0, 0, 0)); p.paste(q, (10, 10))
    a = p.getchannel("A")
    def grow(r): return a.filter(ImageFilter.GaussianBlur(r)).point(lambda v: max(0, min(255, (v - 34) * 9)))
    out = Image.new("RGBA", p.size, (43, 26, 18, 0)); out.putalpha(grow(10).filter(ImageFilter.GaussianBlur(.8)))
    cream = Image.new("RGBA", p.size, (255, 244, 220, 0)); cream.putalpha(grow(6.5).filter(ImageFilter.GaussianBlur(.8)))
    out = Image.alpha_composite(Image.alpha_composite(out, cream), p); out.save(f, quality=90)
