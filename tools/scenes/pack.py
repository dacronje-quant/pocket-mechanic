"""python pack.py <folder with the finished pictures>: puts them into art/ and writes data/machines.json.
The folder holds m/ (from machines.py) and s/ (from scenes.py)."""
import sys, os, json, glob; from PIL import Image, ImageFilter
src = sys.argv[1]; root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."); out = os.path.join(root, "art/scenes"); os.makedirs(out, exist_ok=True)
IMPORT = '''[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://%s"

[params]

compress/mode=1
compress/lossy_quality=0.86
mipmaps/generate=true
process/fix_alpha_border=true
detect_3d/compress_to=0
'''
def save(im, path, q=90):
    im.save(path, quality=q, method=6, exact=False)
    if not os.path.exists(path + ".import"): open(path + ".import", "w").write(IMPORT % os.path.relpath(path, root))
for f in sorted(glob.glob(src + "/s/*.png")): 
    n = os.path.basename(f)[:-4]
    if n in ("fair-day_far", "street-feast_far", "hill-dusk_far", "hill-night_far") : continue    # the same as the street's
    save(Image.open(f), f"{out}/{n}.webp", 88)
info = {}
for f in sorted(glob.glob(src + "/m/*.json")):
    k = os.path.basename(f)[:-5]; b = json.load(open(src + "/bounds.json"))[k]; b["parts"] = {}
    save(Image.open(f"{src}/m/{k}.png"), f"{out}/{k}.webp")
    for p in json.load(open(f)):
        im = Image.open(f"{src}/m/{k}_{p['name']}.png"); save(im, f"{out}/{k}_{p['name']}.webp")
        b["parts"][p["name"]] = dict(pivot=[round(v, 2) for v in p["pivot"]], box=[round(v, 3) for v in p["box"]])
    info[k] = b
    for how in ("dark", "lit"):     # small, for the story and the shelf: cut to what is there
        im = Image.open(f"{src}/m/{k}_{how}.png"); im = im.crop(im.getbbox()); save(im, f"{root}/art/things/{k}{'' if how == 'dark' else '_lit'}.webp")
# Big Bertie walks about in the story too: the same robot, with a paper edge like the other people
big = f"{src}/m/bertie_big.png"
if os.path.exists(big):
    im = Image.open(big); im = im.crop(im.getbbox()); w = Image.new("RGBA", (im.width + 24, im.height + 24)); w.paste(im, (12, 12)); a = w.getchannel("A")
    ring = a.filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.GaussianBlur(1.2)); e = Image.new("RGBA", w.size, (250, 243, 226, 0)); e.putalpha(ring); e.alpha_composite(w); save(e, f"{root}/art/cast/bertie.webp")
json.dump(info, open(root + "/data/machines.json", "w"), indent=1, sort_keys=True)
print(len(info), "machines,", sum(os.path.getsize(f) for f in glob.glob(out + "/*.webp")) // 1024, "kB")
