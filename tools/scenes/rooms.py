"""The inside of each machine, with a quiet wall in the middle for the puzzle."""
from town import *
Y = 3.2      # the back wall


def planks(c1, z0=LEDGE, z1=8.0, wide=33, up=True, w=1.15):
    n = int(wide / w); box((0, Y + .5, (z0 + z1) / 2), (wide + 4, .3, z1 - z0 + 1), "darkwood", 0)
    for i in range(n): box((-wide / 2 + (i + .5) * w, Y + .1 + R.uniform(-.02, .02), (z0 + z1) / 2), (w - .035, .2, z1 - z0), c1, .03, wob=.004)


def skirting(m, trim="brass", h=2.2, wide=33, panels=True, deep=False):
    if deep: box((0, Y - .06, LEDGE - 2), (wide, .2, 4.1), m, .02); box((0, 2.4, FEET - 1.0), (wide, 5, .2), "darkwood", .02)
    box((0, Y - .06, LEDGE + h / 2), (wide, .2, h), m, .02); tube([(-wide / 2, Y - .2, LEDGE + h), (wide / 2, Y - .2, LEDGE + h)], .09, trim, 12)
    if panels:
        for i in range(17):
            x = -wide / 2 + (i + .5) * wide / 17; box((x, Y - .2, LEDGE + h * .5), (wide / 17 - .4, .1, h - .7), m, .05)


def bench(top="wood", front="darkwood", drawer="wood", trim="brass", wide=27, pull=True, thin=False):
    for i in range(6): box((0, -1.72 + i * (.44 if thin else .86), LEDGE - .12 + R.uniform(-.006, .006)), (wide, .41 if thin else .83, .24), top, .035)
    box((0, -1.95, LEDGE - .42), (wide, .24, .34), front, .05); box((0, -.7 if thin else 0, LEDGE - 2.4), (wide, 2.0 if thin else 3.4, 4.0), front, .02)
    if pull:
        for i in range(8):
            x = (i - 3.5) * 3.1; box((x, -1.76, LEDGE - 1.32), (2.7, .2, 1.3), drawer, .08, seg=3); box((x, -1.86, LEDGE - 1.32), (2.2, .12, .86), drawer, .06); ball((x, -2.02, LEDGE - 1.3), .15, trim, (1.7, .8, .8))
    for x in (-10.9, 10.9): box((x, -1.9, LEDGE - 1.6), (.5, .4, 2.9), front, .08); [ball((x, -2.12, z), .1, trim) for z in (LEDGE - .7, LEDGE - 2.2)]


def ceiling(m="darkwood", z=4.75, posts=True, x=11.6):
    box((0, 1.6, z), (32, .7, .62), m, .09, wob=.02)
    if posts:
        for s in (-1, 1):
            box((s * x, 1.6, 1), (.62, .7, 8), m, .09, wob=.02); box((s * (x - 1.0), 1.6, z - 1.0), (.4, .4, 2.9), m, .07, (0, -s * .78, 0))


def pendant(x, y=0.6, z=3.65, m="teal", on=True, s=1.0):
    tube([(x, y, z + .6), (x, y, 6.5)], .035, "ink", 8); lathe([(.1, .62), (.16, .5), (.34, .42), (.82, .02), (.86, -.05), (.8, -.03), (.3, .34), (.1, .4)], m, (x, y, z), 40, size=(s, s, s)); ring((x, y, z - .04), .84 * s, .035, "brass", (0, 0, 0))
    if on: ball((x, y, z + .02), .22 * s, f"glow:#ffe0a0:4"); lamp((x, y - .1, z - .5), 60, r=.4)


def round_window(c, r, sky="day"):
    x, y, z = c; ring((x, y - .12, z), r, .17, "brass"); disc((x, y, z), r, .03, {"day": "glow:#9ed8f2:.9", "night": "glow:#24387a:.8", "dusk": "glow:#ffb27d:.9"}[sky])
    if sky == "night":
        ball((x + r * .35, y - .05, z + r * .4), r * .22, "glow:#fff3c4:1.4", (1, .1, 1)); [ball((x + a * r, y - .05, z + b * r), .035, "glow:#fff3c4:1.6", (1, .3, 1)) for a, b in ((-.5, .5), (-.2, .15), (.6, -.05), (-.65, 0), (0, .7), (-.35, -.2))]
    else:
        for a, b, q in ((-.4, .35, .2), (-.15, .42, .26), (.1, .35, .19)): ball((x + a * r, y - .05, z + b * r), q * r, "glow:#ffffff:.95", (1, .15, .8))
    hill_ = [(math.cos(math.tau * i / 40) * r, math.sin(math.tau * i / 40) * r) for i in range(41)]
    prism([(a, min(b, -.25 * r + .12 * r * math.sin(a * 3))) for a, b in hill_[20:]], -.06, -.03, mat("winhill" + sky, {"day": "#6fb06a", "night": "#1d2c5c", "dusk": "#8a6a86"}[sky], bump=0), (x, y, z), 0)
    box((x, y - .1, z), (.09, .08, r * 2), "brass", .02); box((x, y - .1, z), (r * 2, .08, .09), "brass", .02)


def gauge(c, r, m="brass", a=.6):
    x, y, z = c; ring(c, r, r * .16, m); disc((x, y + .02, z), r * .96, .05, "white")
    for i in range(9): t = math.radians(-120 + i * 30); box((x + math.sin(t) * r * .74, y - .05, z + math.cos(t) * r * .74), (r * .06, .02, r * .2), "red" if i > 6 else "ink", 0, (0, t, 0))
    prism([(-r * .05, -r * .15), (r * .05, -r * .15), (0, r * .7)], -.09, -.05, "red", c, 0, (0, a, 0)); ball((x, y - .07, z), r * .1, m)


def wheel(c, r, m="red", spokes=5): ring(c, r, r * .13, m); [tube([c, (c[0] + math.cos(a) * r, c[1], c[2] + math.sin(a) * r)], r * .08, m, 8) for a in (math.tau * i / spokes + .3 for i in range(spokes))]; ball(c, r * .22, "brass")


def pipe(pts, r=.17, m="copper", joints=True):
    tube(pts, r, m, 18, smooth_line=0 if len(pts) == 2 else 7)
    if joints:
        for p, q in ((pts[0], pts[1]), (pts[-1], pts[-2])):
            d = (Vector(q) - Vector(p)).normalized(); e = d.to_track_quat("Z", "Y").to_euler(); ring(Vector(p) + d * .12, r * 1.15, r * .35, "brass", e, 10, 26)


def jars(x0, x1, y, z, seed=1, books=True):
    r = random.Random(seed); x = x0
    while x < x1:
        k = r.random()
        if books and k < .5:
            for i in range(r.randint(2, 4)): w = r.uniform(.13, .22); h = r.uniform(.6, .88); box((x + w / 2, y, z + h / 2), (w * .94, .5, h), r.choice(["red", "blue", "teal", "yellow", "rose", "cream"]), .02); x += w
        elif k < .75: s = r.uniform(.5, .66); lathe([(0, 0), (.4, 0), (.42, .1), (.42, .9), (.3, 1.1), (.3, 1.2), (0, 1.2)], r.choice(["copper", "brass", "teal", "cream", "terracotta"]), (x + .3, y, z), 26, size=(s, s, s)); x += .55
        else: s = r.uniform(.42, .55); lathe([(0, 0)] + soft([(.36, 0), (.5, .3), (.48, .6), (.24, .95), (.2, 1.15), (.28, 1.3)]) + [(0, 1.3)], r.choice(["brass", "rose", "blue", "purple"]), (x + .28, y, z), 26, size=(s, s, s)); x += .55
        x += r.uniform(.06, .3)


def shelf(x, z, w, y=Y - .5, seed=1, books=True):
    box((x, y, z), (w, .9, .12), "wood", .03); [box((x + s * (w / 2 - .35), y + .1, z - .22), (.1, .6, .4), "darkwood", .03) for s in (-1, 1)]; jars(x - w / 2 + .15, x + w / 2 - .5, y - .05, z + .06, seed, books)


def gearwall(items, y=Y - .12):
    for x, z, r, m, n in items: gear((x, y, z), r, .16, m, n, turn=x)


# ---- eight rooms ----
def clock():
    planks("woodup"); skirting("teal"); bench(); ceiling()
    gearwall([(8.6, 1.9, 1.75, "brass", 18), (10.9, .05, 1.2, "copper", 13), (7.2, 4.4, 1.0, "copper", 11), (-7.4, 4.3, 1.1, "brass", 12), (-9.2, 4.7, .9, "copper", 10), (4.6, 4.9, .8, "brass", 9), (-3.6, 5.0, .9, "copper", 10)])
    round_window((-9.0, Y - .05, 1.7), 1.25); pendant(-3.4); pendant(3.4)
    for i, (x, h) in enumerate(((7.5, .1), (8.6, -.5), (9.7, -.1))): tube([(x, 2.0, 4.6), (x, 2.0, h)], .03, "brass", 8); lathe([(0, 0), (.2, 0), (.24, -.1), (.24, -.9), (.2, -1), (0, -1)], "brass", (x, 2.0, h), 24)
    jars(-11, -8.2, 2.2, LEDGE, 5); ivy([(-11.6, 1.2, 5), (-11.4, 1.2, 2.2)], .4, 1.1); ivy([(11.6, 1.2, 5), (11.3, 1.2, 1.4)], .4, 1.1)


def music():
    planks(mat("wall", "#c96a78", second="#b9596a", rough=.8, amount=.3, bump=.08)); skirting(mat("wall2", "#8e3a50", second="#7a2c42", rough=.45, amount=.2, coat=.3, bump=.05)); bench(); 
    for s in (-1, 1):
        for i in range(7): x = s * (12.6 - i * .62); lathe([(.36, -7), (.34, 0), (.36, 6)], "velvet", (x, 2.4 - .22 * (i % 2), 0), 20)
        ring((s * 9.4, 2.0, -.4), .9, .1, "brass", (.3, 0, 0), size=(1.7, .5, 1))
    for i in range(12): x = (i - 5.5) * 2.2; lathe([(0, 0), (1.3, .1), (1.45, .5), (1.3, 1.2)], "velvet", (x, 1.6, 4.35), 28, size=(1, .4, 1)); ball((x + 1.1, 1.1, 4.7), .17, "brass")
    o = lathe([(0, 0), (.6, 0), (.62, .1), (.62, 9.9), (.6, 10), (0, 10)], "brass", (-5, 1.0, 4.35), 48, (0, math.pi / 2, 0))
    for i in range(70): a = R.uniform(2.4, 5.2); x = R.uniform(-4.7, 4.7); ball((x, 1.0 + math.cos(a) * .64 * (1 if math.cos(a) < 0 else -1), 4.35 + math.sin(a) * .64), .055, "copper")
    for s in (-1, 1): gear((s * 5.3, 1.0, 4.35), .85, .22, "copper", 14)
    for i, (x, q) in enumerate(((8.2, .62), (9.5, .5), (10.6, .4))): tube([(x, 1.5, 4.4), (x, 1.5, 1.9 + i * .3)], .03, "ink", 6); lathe([(0, 0), (.2, -.05), (.5, -.35), (.62, -1.1), (.95, -1.55), (0, -1.3)], "brass", (x, 1.5, 1.9 + i * .3), 36, size=(q * 1.3,) * 3); ball((x, 1.5, 1.9 + i * .3 - 1.55 * q * 1.3), .13, "copper")
    pendant(-8.8, z=2.9, m="rose"); lamp((8, -2, 2), 60)


def train():
    box((0, Y + 4, 2), (60, .1, 20), "glow:#8fd0f0:.85", 0)
    for i, (x, z, w) in enumerate(((-7.5, 4.0, 2.4), (.5, 4.6, 2.8), (8.0, 4.1, 2.3))): cloud((x, Y + 3, z - .3), w, i + 1).visible_shadow = False
    hill((-9, Y + 2.8, -4.4), 6, "grass", (1.3, .3, .75)); hill((9.6, Y + 2.7, -4.4), 6.2, "grass", (1.2, .3, .85)); hill((0, Y + 3.2, -6.4), 8, "leafdark", (1.7, .2, .62)); hill((11.4, Y + 1.4, -4.0), 3.6, "grass", (1.1, .4, 1.0)); hill((-11.6, Y + 1.4, -4.0), 3.6, "grass", (1.1, .4, .95))
    for x, y, z, s in ((-10.4, 4.8, .2, 1.4), (-8.6, 5, -.1, 1.2), (8.4, 5, .3, 1.3), (10.6, 4.2, .8, 1.5), (-7.2, 5.4, -.4, 1.0), (12, 4.5, .4, 1.4)): tree((x, y, z), s * 1.4, "leafdark" if s > 1.25 else "leaf")
    house(9.7, 4.2, 1.5, 1.2, -.55, "plaster", "tile", rows=1, d=1.0, shut=None, rh=.9); house(-11.0, 3.6, 1.3, 1.1, -.9, "plaster4", "tileblue", rows=1, d=1.0, shut=None, rh=.8)
    prism(arch(2.3, 2.1), -.5, .4, "stone", (10.2, 2.2, LEDGE), .1); prism(arch(1.6, 1.7), -.56, -.45, "ink", (10.2, 2.2, LEDGE), .02)
    for i in range(3): box((-9.2 + (i - 1) * .9, 2.2, -1.5), (.12, .12, 2.3), "darkwood", .02)
    lathe([(0, 0), (.85, 0), (.85, 1.3), (0, 1.3)], "woodup", (-9.2, 2.2, -.4), 24); lathe([(1.0, 0), (0, .7)], "red", (-9.2, 2.2, .9), 24); [ring((-9.2, 2.2, z), .87, .05, "iron", (0, 0, 0)) for z in (-.2, .7)]
    bench("wood", "darkwood", "blue"); ceiling("red", 4.75); pendant(-3.4, m="red"); pendant(3.4, m="red")
    for x in range(-13, 14): box((x * 1.0, 1.7, LEDGE + .06), (.34, 1.5, .1), "darkwood", .02)
    for y in (1.25, 2.1): box((0, y, LEDGE + .17), (27, .1, .14), "steel", .03)


def tube_(c, s, glow="#ff9a3c"):
    x, y, z = c; lathe([(0, 0), (.5, 0), (.52, .1), (.52, .5), (.44, .6), (0, .6)], "brass", c, 36, size=(s, s, s)); g = mat("valve", "#fff4e2", rough=.04, bump=0, amount=0); b = [n for n in g.node_tree.nodes if n.type == "BSDF_PRINCIPLED"][0]; b.inputs["Transmission Weight"].default_value = 1; b.inputs["IOR"].default_value = 1.12
    lathe(soft([(.4, .6), (.46, .9), (.5, 1.6), (.42, 2.2), (.2, 2.55), (.01, 2.65)]), "valve", c, 40, size=(s, s, s)); 
    for i in range(3): tube([(x - .16 * s, y, z + (.8 + i * .4) * s), (x + .16 * s, y, z + (.95 + i * .4) * s), (x - .16 * s, y, z + (1.15 + i * .4) * s)], .05 * s, f"glow:{glow}:3", 8)
    tube([(x - .22 * s, y, z + .6 * s), (x - .22 * s, y, z + 2.1 * s)], .025 * s, "steel", 6); tube([(x + .22 * s, y, z + .6 * s), (x + .22 * s, y, z + 2.1 * s)], .025 * s, "steel", 6); lamp((x, y - .9, z + 1.5 * s), 45 * s, glow, .3)


def radio():
    planks("woodup"); skirting("darkwood"); bench("wood", "darkwood", "wood"); ceiling("darkwood")
    cl = mat("cone", "#8a5a34", second="#5e3a20", rough=.9, amount=.5, scale=6, bump=.5)
    ring((-8.9, Y - .3, 1.6), 1.75, .22, "brass"); disc((-8.9, Y - .1, 1.6), 1.7, .06, cl); lathe([(0, .35), (.4, .3), (.6, 0)], "copper", (-8.9, Y - .16, 1.6), 32, (math.pi / 2, 0, 0)); [ring((-8.9, Y - .2, 1.6), q, .03, "darkwood") for q in (.9, 1.3)]
    for x, y, s in ((7.6, 1.9, 1.0), (8.9, 2.1, 1.3), (10.3, 1.9, 1.05), (-10.6, 1.6, .85), (-7.9, 2.2, .7)): tube_((x, y, LEDGE), s)
    for i in range(5): ring((8.2 + i * .62, 2.4, 2.4), .62, .1, "copper", (0, math.pi / 2, 0))
    box((9.4, 2.4, 1.6), (4.2, 1.0, .14), "wood", .03)
    for i in range(4): pipe([(-13, 2.7, 3.9 + i * .2), (-5 + i * .5, 2.7, 4.0 + i * .2), (4 + i, 2.7, 3.9 + i * .2), (13, 2.7, 4.0 + i * .2)], .07, ["red", "yellow", "teal", "copper"][i], False)
    pendant(-3.4, m="copper"); pendant(3.4, m="copper"); lamp((0, -3, 3), 60)


def tea():
    for i in range(29):
        for j in range(10): box((-15.8 + i * 1.13, Y + .08, LEDGE + .55 + j * 1.13), (1.1, .16, 1.1), mat("tilew", "#dcebd6", second="#c6dcc4", rough=.25, amount=.2, bump=.02, coat=.5, vary=.05) if (i + j) % 2 else mat("tilew2", "#b9d8c2", second="#a5c8b0", rough=.25, amount=.2, bump=.02, coat=.5, vary=.05), .03)
    skirting("teal", "copper"); bench("wood", "darkwood", "teal", "brass"); ceiling("darkwood", posts=False)
    # the copper boiler
    lathe([(0, 0), (1.55, 0), (1.6, .15)] + soft([(1.6, 3.5), (1.52, 4.1), (1.05, 4.7), (.42, 5.0), (.3, 5.3)]) + [(0, 5.3)], "copper", (9.4, 2.0, LEDGE), 72); [ring((9.4, 2.0, LEDGE + z), 1.62, .1, "brass", (0, 0, 0)) for z in (.3, 1.9, 3.6)]; gauge((9.0, .32, .55), .55); prism(arch(1.1, .9), -.1, .1, "brass", (9.2, .45, LEDGE + .45), .05); prism(arch(.8, .66), -.16, -.08, "glow:#ff7a1c:1.0", (9.2, .45, LEDGE + .53), .02); lamp((9.2, -.6, LEDGE + .8), 30, "#ff9a4c")
    pipe([(9.4, 2, 2.6), (9.4, 2, 4.2), (8.6, 2, 4.55), (-13, 2, 4.55)], .2); pipe([(11.6, 2.4, LEDGE), (11.6, 2.4, 5.4)], .24); pipe([(-11.4, 2.4, 5.4), (-11.4, 2.4, .2), (-10.6, 2.4, -.7), (-7.2, 2.6, -.7)], .2); wheel((-11.4, 1.9, 1.6), .5); wheel((7.0, 1.7, 4.55), .42); pipe([(-6.7, 2.4, 4.5), (-6.7, 2.4, 3.6)], .13)
    shelf(-9.2, 1.0, 3.0, seed=9, books=False); shelf(-9.2, 2.5, 3.0, seed=4, books=False)
    def pot_(x, y, z, s, m): lathe([(0, 0)] + soft([(.36, 0), (.58, .2), (.66, .45), (.6, .7), (.42, .9), (.26, .98), (.1, 1.04), (.13, 1.14), (.09, 1.22), (.01, 1.25)]), m, (x, y, z), 36, size=(s, s, s)); tube([(x + .5 * s, y, z + .4 * s), (x + .85 * s, y, z + .6 * s), (x + 1.0 * s, y, z + .95 * s)], .1 * s, m, 12, smooth_line=5); tube([(x - .55 * s, y, z + .78 * s), (x - .95 * s, y, z + .75 * s), (x - .9 * s, y, z + .3 * s), (x - .58 * s, y, z + .25 * s)], .06 * s, m, 10, smooth_line=5)
    pot_(-10.3, 1.9, LEDGE, 1.15, "rose"); pot_(-8.6, 2.2, LEDGE, .95, "blue"); pendant(-3.4, m="copper"); pendant(3.4, m="copper"); ivy([(-6.0, 1.9, 4.6), (-6.4, 1.9, 3.7)], .3, 1.2)


def bertie():
    for i in range(23): box((-15.4 + i * 1.4, Y + .1, 3), (1.38, .2, 12), mat("tent1", "#ef9a7c", second="#e88b6e", rough=.85, amount=.2, bump=.06) if i % 2 else mat("tent2", "#fbe9c6", second="#f3deb4", rough=.85, amount=.2, bump=.06), .05)
    skirting("teal", "brass", 1.5); bench("wood", "teal", "red", "brass")
    pts = [(-13.5, 6), (-13.5, 4.0)] + [(-13.5 + i * 27 / 20, 4.35 - .0 * i) for i in range(21)] + [(13.5, 6)]; box((0, 1.7, 4.95), (32, .5, 1.1), "teal", .1); [ball((-12.5 + i * 1.25, 1.4, 4.95), .13, "brass") for i in range(21)]
    for s in (-1, 1):
        box((s * 11.6, 1.7, 1), (1.0, .7, 8), "teal", .1); [ball((s * 11.6, 1.3, z), .13, "brass") for z in (-2, -.8, .4, 1.6, 2.8)]
    gearwall([(8.7, 2.4, 1.3, "brass", 14), (10.3, .7, .95, "copper", 10), (-9.4, 2.6, 1.2, "copper", 13), (-7.8, 3.9, .75, "brass", 9)])
    gauge((-9.0, Y - .3, .2), .8); box((8.6, 2.3, LEDGE + .8), (1.7, 1.3, 1.6), "blue", .12, seg=3); box((8.6, 1.62, LEDGE + .8), (1.2, .1, 1.1), "yellow", .06)
    [ball((8.6 + (i - 1) * .42, 1.52, LEDGE + 1.05), .14, f"glow:{c}:2") for i, c in enumerate(("#ff5a4a", "#ffd24a", "#5ad28a"))]
    for i, m in enumerate(("red", "yellow", "blue")): ball((-10.6 + i * 1.0, 2.0, LEDGE + .45), .45, m)
    bunting((-13, 1.2, 4.5), (0, 1.2, 4.5), .22, 12, .55); bunting((0, 1.2, 4.5), (13, 1.2, 4.5), .22, 12, .55); lamp((-4, -2, 3.4), 90); lamp((4, -2, 3.4), 90)


def orrery():
    planks(mat("nav", "#4a62b4", second="#4158a6", rough=.7, amount=.3, bump=.06)); skirting(mat("nav2", "#354a94", second="#2e4286", rough=.4, amount=.2, bump=.04, coat=.3)); bench("wood", "darkwood", mat("nav3", "#4663b0", rough=.4, amount=.2, coat=.3))
    r = random.Random(3)
    for i in range(46):
        x, z, q = r.uniform(-12, 12), r.uniform(.2, 5.2), r.uniform(.05, .13)
        prism([(math.sin(math.tau * k / 8) * q * (1 if k % 2 == 0 else .4), math.cos(math.tau * k / 8) * q * (1 if k % 2 == 0 else .4)) for k in range(8)], -.02, .02, "glow:#ffe9a8:1.3", (x, Y - .04, z), 0)
    for q, t in ((9.0, .16), (7.4, .1)): tube([(math.cos(a) * q * 1.32, 1.8, 9.6 - math.sin(a) * q * .66) for a in (math.pi * i / 40 for i in range(41))], t, "brass", 12)
    for x, z, s, m, rg in ((-9.0, 2.6, .85, "rose", 1), (-6.9, 3.9, .42, "teal", 0), (7.3, 3.5, .5, "yellow", 0), (9.2, 2.3, 1.0, "blue", 0), (11.0, 3.8, .45, "red", 0), (-11.2, 3.9, .5, "yellow", 0)):
        tube([(x, 1.7, z), (x, 1.7, 6)], .022, "brass", 6); ball((x, 1.7, z), s, m)
        if rg: ring((x, 1.7, z), s * 1.6, .07, "brass", (.35, .35, 0), size=(1, 1, .5))
    for a in (-.5, 0, .5): tube([(9.4, 1.9, -1.0), (9.4 + a * 2.0, 1.9 + (.5 if a == 0 else -.2), LEDGE)], .07, "wood", 10)
    o = lathe([(0, 0), (.26, 0), (.26, 1.2), (.34, 1.25), (.34, 2.4), (.42, 2.45), (.42, 2.7), (0, 2.7)], "brass", (10.5, 1.9, -1.6), 32, (0, -.95, 0)); lathe([(.37, 1.6), (.37, 2.1)], "navy", (10.5, 1.9, -1.6), 32, (0, -.95, 0))
    jars(-10.8, -7.9, 2.2, LEDGE, 12); pendant(-3.4, m="navy", z=3.75); pendant(3.4, m="navy", z=3.75); lamp((0, -3, 3), 90, "#cfd8ff")


def tower():
    r = random.Random(6); z = LEDGE - .2; j = 0
    while z < 8:
        x = -16 - (j % 2) * .8
        while x < 16: w = r.uniform(1.4, 2.3); box((x + w / 2, Y + .1 + r.uniform(-.04, .04), z + .42), (w - .05, .3, .8), "stone", .08, wob=.02); x += w
        z += .84; j += 1
    bench(); ceiling("darkwood", 4.8)
    for x, s in ((-9.1, "day"),): prism([(a * 1.25, b * 1.1) for a, b in arch(2.1, 3.9)], -.2, .1, "stone", (x, Y - .1, -.9), .08); prism(arch(2.1, 3.9), -.26, -.1, "glow:#9ed8f2:.9", (x, Y - .1, -.9), .02); [cloud((x + q, Y - .45, z), .55, i + 1) for i, (q, z) in enumerate(((-.3, 1.6), (.4, .7)))]; box((x, Y - .4, .9), (.1, .1, 3.6), "iron", .02); box((x, Y - .4, .9), (2.0, .1, .1), "iron", .02)
    tube([(8.9, 1.4, 4.6), (8.9, 1.4, 3.0)], .12, "iron", 10); lathe(soft([(.01, 0), (.4, -.06), (.85, -.5), (1.0, -1.7), (1.4, -2.4), (1.6, -2.7)]) + [(0, -2.3)], "brass", (8.9, 1.4, 3.1), 64); ring((8.9, 1.4, 1.4), 1.02, .06, "copper", (0, 0, 0)); ball((8.9, 1.4, .25), .3, "copper"); tube([(10.9, 1.2, 5), (10.9, 1.1, 1), (11.0, 1.1, -1.6)], .06, "rope", 8); ball((11.0, 1.1, -1.7), .2, "red", (1, 1, 1.5))
    gearwall([(6.9, 4.4, .9, "copper", 10), (-6.7, 4.4, .95, "brass", 11), (11.6, 3.6, 1.3, "brass", 14)]); barrel((9.9, 2.2, LEDGE), 1.25); crate((8.2, 2.3, LEDGE), 1.0, .2)
    ivy([(-11.6, 1.2, 5), (-11.4, 1.2, 1.4)], .4, 1.2, "pink"); ivy([(-10.8, Y - .3, 3.6), (-7.4, Y - .3, 3.9)], .35, 1.0); ivy([(11.6, 1.2, 5), (11.3, 1.2, 2.4)], .4, 1.1); pendant(-3.4); pendant(3.4)


def attic():
    planks(mat("att", "#a8705a", second="#925c4a", rough=.75, amount=.35, bump=.12, vary=.06, grain=(2.4, 2.4, .25)), z0=FEET - 1.2, z1=11); box((0, 2.4, FEET - 1.0), (33, 5, .2), "darkwood", .02); bench("wood", "darkwood", "wood", pull=False, thin=True)
    for s in (-1, 1): box((s * 7.4, 1.2, 4.9), (17.5, .6, .7), "darkwood", .1, (0, s * .3, 0), wob=.02); prism([(0, 7.0), (s * 15, 2.4), (s * 15, 9)], .8, 1.0, "woodup", (0, .8, .7), .02)
    round_window((-6.6, Y - .1, 1.75), 1.75, "night"); lamp((-6.6, 1, 2), 60, "#a8c0ff")
    # the shelf for the sixteen treasures: x -2.6 .. 7.3
    box((2.35, 2.9, .95), (9.9, .2, 4.4), mat("backs", "#5e3428", second="#4c281f", rough=.8, amount=.3, bump=.1), .02)
    for z in (3.15, .85, -1.1): box((2.35, 2.3, z), (10.1, 1.3, .2), "wood", .05)
    for x in (-2.62, 7.32): box((x, 2.3, 1.0), (.22, 1.3, 4.5), "wood", .05)
    crate((9.6, 1.8, FEET - .9), 2.4, .2); crate((12.0, 2.0, FEET - .9), 2.2, -.1); box((9.7, 1.8, FEET + 1.8), (1.8, 1.2, .7), "red", .1); barrel((-10.4, 2.1, FEET - .9), 2.0); pendant(2.4, .2, 3.9, "red"); lamp((2.3, -1.5, 2.8), 260); lamp((-5, -3.5, 2.0), 260)
    ivy([(8.0, 1.0, 4.4), (9.4, 1.0, 3.6), (9.6, 1.0, 2.0)], .35, 1.0)


def shop(time="day"):
    n = time != "day"; planks(mat("shopwall", "#7fb0a0", second="#75a696", rough=.8, amount=.2, bump=.1)); skirting("teal", deep=True); bench("wood", "darkwood", "wood", thin=True); ceiling("darkwood", 4.75, False); [box((x, 2.6, 1), (.5, .6, 8.4), "darkwood", .08, wob=.02) for x in (-11.4, 5.35, 11.6)]
    # the door with its pane
    box((8.3, 3.0, -.75), (3.5, .4, 8.3), "wood", .08); box((8.3, 2.85, -.85), (2.9, .3, 7.9), "red", .08); prism(rr_(2.0, 2.7, .95), -.1, .05, {"day": "glow:#a8dcf2:.95", "night": "glow:#22357a:.8", "storm": "glow:#5d7086:.7"}[time], (8.3, 2.7, 1.45), .02)
    tube([(a + 8.3, 2.56, b + 1.45) for a, b in rr_(2.05, 2.75, .97)], .09, "brass", 10, True); box((8.3, 2.58, 1.45), (.1, .08, 2.7), "red", .02); box((8.3, 2.58, 1.45), (2, .08, .1), "red", .02)
    for x in (-.65, .65): box((8.3 + x, 2.68, -2.0), (.95, .1, 2.2), "red", .06)
    ball((7.2, 2.5, -.5), .16, "brass")
    if time == "storm": round_window((-8.2, Y - .1, 1.7), 1.75, "night")
    else: round_window((-8.2, Y - .1, 1.7), 1.75, time)
    # the shelf for the eight: x -2.75 .. 4.75, boards at .6, 2.55 and 4.5
    box((1.0, 3.0, 2.55), (7.6, .2, 4.0), mat("backs", "#6b3f2a", second="#573020", rough=.8, amount=.3, bump=.1), .02)
    for z in (.6, 2.55, 4.45): box((1.0, 2.5, z), (8.0, 1.0, .17), "wood", .05)
    for i in range(5): box((1.0 + (i - 2) * 1.9, 2.5, 2.55), (.15, 1.0, 4.0), "wood", .04)
    for i in range(6): x = -5.9 + i * .52; tube([(x, Y - .15, 1.1), (x, Y - .15, .2)], .05, "wood", 8); ball((x, Y - .15, .1), .13 + .03 * (i % 2), ["steel", "brass", "copper"][i % 3], (1, .5, 1.4))
    box((-4.6, Y - .1, 1.2), (3.4, .16, .2), "darkwood", .04); pot((-10.3, 1.9, FEET - .9), 2.0, "pink"); pot((10.9, 1.8, FEET - .9), 2.0, "yellow"); barrel((-8.2, 2.2, FEET - .9), 1.9)
    ivy([(-11.3, 2.2, 4.8), (-11.2, 2.2, 1.8)], .4, 1.1, "pink"); ivy([(-6.4, 2.2, 4.5), (-3.4, 2.2, 4.6)], .3, 1.0); pendant(-4.4, z=3.55); pendant(5.9, z=3.55)
    if n: lamp((-2, -3, 3), 150); lamp((4, -3, 2), 90)


def stand():
    """A calm wall and a table: what a machine stands on when we look at the whole of it."""
    planks(mat("shopwall", "#86b8a8", second="#7cae9d", rough=.8, amount=.2, bump=.08), z0=-9, z1=12, wide=40, w=1.6); box((0, Y - .06, -4.2), (40, .2, 2.0), "teal", .02); tube([(-20, Y - .2, -3.2), (20, Y - .2, -3.2)], .09, "brass", 12)
    for i in range(5): box((0, -1.4 + i * .98, -4.6), (40, .95, .3), "wood", .035)
    box((0, -1.7, -5.0), (40, .3, .5), "darkwood", .06); box((0, -1.4, -7), (40, .4, 4), "darkwood", .02); lamp((0, -3, 6), 260)


def rr_(w, h, r, n=8):
    out = []
    for sx, sz, q in ((1, 1, 0), (-1, 1, 1), (-1, -1, 2), (1, -1, 3)):
        for i in range(n + 1): a = math.pi / 2 * (q + i / n); out.append((sx * (w / 2 - r) + r * math.cos(a), sz * (h / 2 - r) + r * math.sin(a)))
    return out


def light(kind, time="day"):
    if kind in ("radio", "orrery", "attic") or time in ("night", "storm"): world("#7a8cc8", "#c08a62", .6); sun((.7, 0, -.5), 1.3, "#c8d4ff", .2); area((-8, -14, 9), (0, 2, 0), 1100, (12, 9), "#ffe0b0")
    else: world("#cfe6ff", "#e8b88a", .5); sun((.72, .0, -.62), 3.0, "#ffe0ad", .08); area((8, -15, 7), (0, 2, 0), 500, (12, 8), "#d8e8ff")
ROOMS = dict(clock=clock, music=music, train=train, radio=radio, tea=tea, bertie=bertie, orrery=orrery, tower=tower, attic=attic)
