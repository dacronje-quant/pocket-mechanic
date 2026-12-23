"""python scenes.py <scene> <out.png> [pixels per unit] [samples]: makes one picture."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from town import *
import rooms

TIMES = {  # sky above, sky below, power, sun turned, strength, colour, haze
    "day": ("#3f9fe0", "#cdeefc", 1.0, (.80, .0, -.62), 5.2, "#ffdfa8", (.62, .84, .98)),
    "dusk": ("#4a4f9e", "#ffc09a", .85, (1.05, .0, -.9), 2.3, "#ffc490", (.95, .62, .52)),
    "night": ("#0e1b4d", "#2f4a94", .75, (.7, .0, .6), .9, "#9db8ff", (.13, .2, .48)),
    "storm": ("#3d5068", "#93a9b8", .85, (.7, .0, .5), .9, "#cfe0ee", (.45, .55, .63)),
}


def air(time):
    t = TIMES[time]; HAZE.update(on=1.0, colour=t[6]); world(t[0], t[1], t[2]); HAZE["colour"] = tuple(v * t[2] * (.93 if time == "day" else .8) for v in lin(t[1])[:3]); sun(t[3], t[4], t[5]); return time in ("night", "dusk")


def common(time):
    n = time == "night"
    mat("glass", WARM if n or time == "dusk" else "#9fd3e6", rough=.08, amount=.4, second="#ffe2a0" if n or time == "dusk" else "#dff4fa", bump=.02, coat=.6, glow=2.2 if n else (1.4 if time == "dusk" else .12))
    c = {"day": ("#ffffff", .75), "dusk": ("#ffc3a0", .35), "night": ("#4a62a8", .1), "storm": ("#8b9cab", .12)}[time]
    mat("cloud", c[0], rough=1., amount=.1, bump=0, glow=c[1])


def afar(time, dark):
    """The hill with the great clock across the bay, and the town around it."""
    sea(-7.4, 34)
    hill((9, 92, -12), 26, "grass", (1.25, .5, .52)); hill((-22, 120, -12), 30, "grass", (1.3, .4, .42)); hill((48, 130, -12), 30, "grass", (1.3, .4, .45))
    clocktower((8.5, 80, .2), 1.0, {"day": 12, "dusk": 7, "night": 9}.get(time, 4), 0, dark)
    for i in range(22):
        a = i / 21; x = -12 + a * 40 + R.uniform(-1, 1); y = 68 + R.uniform(0, 9); q = 1 - abs(x - 8.5) / 24
        house(x, y, R.uniform(3, 4), R.uniform(2.5, 4), -7.6 + q * 6.5 + R.uniform(0, 1), R.choice(["plaster", "plaster2", "plaster4", "plaster5", "plaster3"]), R.choice(["tile", "tile", "tileblue", "tilegreen"]), rows=1, d=2.4, shut=None)
    for i in range(14): tree((R.uniform(-14, 34), R.uniform(66, 78), -7 + R.uniform(0, 4)), R.uniform(2.5, 4), "leafdark")
    for x, y, s, m in ((-5, 48, 1.1, "red"), (3.5, 56, 1.0, "blue"), (15, 50, 1.2, "yellow")): boat((x, y, -7.3), s, m, R.uniform(-.5, .5))


def street(time="day", feast=False):
    dark = air(time); common(time); lit = None
    with layer("far"): afar(time, dark)
    # the street
    cobbles(-15, 15, 1.2, 30, FEET - .85, .75, 1.0)
    house(-3.6, 24, 4.2, 5.4, wall="plaster5", tiles="tile", flower="pink", shut="teal", rows=2, turn=.25)
    house(-4.9, 18, 4.3, 6.2, wall="plaster2", tiles="tileblue", timber=True, flower="yellow", door=1, shut="blue", turn=.32)
    house(-8.6, 13.5, 4.6, 7.2, wall="plaster4", tiles="tile", flower="purple", door=1, shut="red", turn=.34)
    house(10.2, 25, 4.0, 5.6, wall="plaster4", tiles="tileblue", flower="purple", shut="blue", turn=-.25)
    house(11.4, 19, 4.4, 6.2, wall="plaster5", tiles="tilegreen", timber=True, flower="pink", door=0, shut="teal", turn=-.3)
    house(11.9, 11.5, 5.4, 6.4, wall="plaster3", tiles="tile", flower="pink", door=0, shut="blue", turn=-.36)
    tree((7.9, 27, FEET - .9), 8.0); tree((-1.6, 29, FEET - .9), 6.5); tree((8.6, 15.5, FEET - .9), 5.2)
    for i in range(9): box((-3.4 + i * 1.5, 31, FEET - .1), (.4, .4, 1.4), "stone", .06)
    box((2.5, 31, FEET + .65), (14, .6, .24), "stone", .06)
    for i in range(5): bush((-2.6 + i * 2.6, 30.4, FEET - .4), .8, R.choice(["pink", "yellow", "purple"]))
    shopfront(-10.6, 6.2, dark)
    post_lamp((5.9, 9.0, FEET - .8), 5.0, dark); post_lamp((-2.6, 15.5, FEET - .8), 4.6, dark)
    for x, y, s, f in ((-5.0, 5.4, 1.3, "pink"), (7.4, 8.4, 1.3, "yellow"), (-4.4, 10.5, 1.1, "purple"), (9.0, 7.0, 1.5, "pink"), (7.4, 13, 1.1, "purple"), (-13.6, 4.9, 1.5, "yellow")): pot((x, y, FEET - .85), s, f)
    barrel((10.6, 6.0, FEET - .85), 1.5); crate((12.7, 5.0, FEET - .85), 1.5, .2, "red"); crate((12.9, 5.3, FEET + .75), 1.2, -.2, "yellow")
    bunting((-6.2, 6.0, 3.9), (8.8, 10.6, 3.3), .55, 20, .75)
    if feast:
        bunting((-13, 4.5, 4.9), (2, 9, 6.2), 1.0, 18); bunting((2, 9, 6.2), (13, 4.5, 4.9), .9, 14); bunting((-9, 14, 6.6), (13, 15, 6.6), 1.2, 24, .8)
    ledge(stone=True)
    for x in (-12.6, 12.4): bush((x, -.2, LEDGE + .3), .7, "pink")
    ivy([(-13.5, -2.1, LEDGE - .1), (-10.5, -2.1, LEDGE - .3), (-9.4, -2.1, LEDGE - 1.3)], .4, 1.2, "yellow"); ivy([(13.5, -2.1, LEDGE - .1), (11.0, -2.1, LEDGE - .4), (10.4, -2.1, LEDGE - 1.2)], .4, 1.2, "pink")
    if dark: lamp((-6, 1, 1.5), 120); lamp((6, 3, 2.5), 90)


def shopfront(x, y, dark):
    """The Tick and Tinker."""
    z = FEET - .8; w, h = 9.4, 8.0
    box((x, y + 1.6, z + h / 2), (w, 3.2, h), "plaster", .08); quoins(x + w / 2 - .15, y, z, h, 1)
    roof_side(w, 3.6, 3.2, (x, y + 1.6, z + h), "tilegreen", t=.5)
    box((x, y - .1, z + .5), (w + .1, .4, 1.0), "stone", .06)
    # bow window
    wx = x + 1.2
    box((wx, y - .35, z + 1.25), (4.3, 1.2, .35), "teal", .06); box((wx, y - .2, z + .75), (3.8, .9, .8), "teal", .06)
    box((wx, y - .5, z + 2.95), (3.9, .5, 3.0), f"glow:{WARM}:{1.5 if dark else .75}", .02)
    for i in range(5): box((wx - 1.95 + i * .975, y - .8, z + 2.95), (.12, .14, 3.1), "teal", .03)
    for q in (1.5, 2.95, 4.35): box((wx, y - .8, z + q), (4.05, .14, .12 if q == 2.95 else .2), "teal", .03)
    for i in range(4):
        q = (wx - 1.46 + i * .975, y - .8, z + 1.5)
        if i == 0: lathe([(.3, 0), (.3, .6), (.24, .8), (.08, .95), (.1, 1.05), (0, 1.1)], "copper", q, 24); tube([(q[0] - .28, q[1], q[2] + .5), (q[0] - .5, q[1], q[2] + .8)], .06, "copper")
        if i == 1: gear((q[0], q[1], q[2] + .5), .42, .1, "brass", 11)
        if i == 2: box((q[0], q[1], q[2] + .4), (.62, .25, .8), "wood", .1); disc((q[0], q[1] - .12, q[2] + .5), .22, .04, "white")
        if i == 3: ball((q[0], q[1], q[2] + .42), .36, "red"); ball((q[0], q[1], q[2] + .95), .2, "yellow")
        lathe([(.05, .5), (.1, .45), (.28, .2), (.28, .15), (0, .15)], ["teal", "red", "yellow", "blue"][i], (q[0], q[1], z + 3.55), 20)
    prism([(-2.35, 0), (2.35, 0), (2.0, .75), (-2.0, .75)], -1.05, .2, "tilegreen", (wx, y, z + 4.5), .05)
    doorway((x + 4.0 - .15, y, z), 1.35, 3.9, "red")
    box((x + .8, y - .35, z + 6.05), (7.6, .22, 1.05), "darkwood", .08); box((x + .8, y - .42, z + 6.05), (7.3, .2, .8), "navy", .06)
    for i, q in enumerate((-2.6, 0, 2.6)): gear((x + .8 + q, y - .5, z + 6.05), .42 if i != 1 else .5, .1, "brass", 10 if i != 1 else 12)
    window((x + 3.2, y, z + 6.95 + .1), .01, .01)
    ivy([(x + 4.75, y - .1, z + .4), (x + 4.7, y - .15, z + 5.2), (x + 3.6, y - .2, z + 7.4), (x - 1, y - .3, z + 7.9)], .5, 1.3, "pink")
    lantern((x + 5.3, y - .5, z + 4.7), 1.2, True, -.65)


SCENES = {"street-day": lambda: street("day"), "street-dusk": lambda: street("dusk"), "street-night": lambda: street("night"), "street-feast": lambda: street("day", True)}
def harbour(time="storm"):
    dark = air(time); common(time)
    with layer("far"):
        sea(-6.2, 12, "#5d8ba0" if time == "storm" else "#4fb3c4", "#3c6480" if time == "storm" else "#2f86a8", .16, .9)
        hill((-30, 120, -10), 30, "grass", (1.4, .4, .4)); hill((40, 130, -10), 34, "grass", (1.4, .4, .42))
        for i in range(12): house(-36 + i * 3.4 + R.uniform(-1, 1), 84 + R.uniform(0, 8), R.uniform(3, 4), R.uniform(3, 5), -4 + R.uniform(0, 2.5), R.choice(["plaster", "plaster2", "plaster4", "plaster5"]), R.choice(["tile", "tileblue"]), rows=1, d=2.4, shut=None)
        # the lighthouse on its rock
        for i in range(16): a = R.uniform(0, 6.3); q = R.uniform(1, 4.4); box((-11 + math.cos(a) * q, 26 + math.sin(a) * q * .7, -5.6 - q * .22), (R.uniform(1.6, 3), R.uniform(1.6, 3), R.uniform(1.6, 3.4)), "stone", .3, (R.uniform(-.4, .4), R.uniform(-.4, .4), R.uniform(0, 3)))
        for i in range(5): lathe([(2.0 - i * .16, 0), (1.86 - i * .16, 2.2)], "white" if i % 2 == 0 else "red", (-11, 26, -5.4 + i * 2.2), 48)
        lathe([(0, 0), (1.7, 0), (1.8, .3), (1.3, .35), (0, .35)], "iron", (-11, 26, 5.6), 40); [tube([(-11 + math.cos(a) * 1.65, 26 + math.sin(a) * 1.65, 5.9), (-11 + math.cos(a) * 1.65, 26 + math.sin(a) * 1.65, 6.7)], .04, "iron", 6) for a in (math.tau * i / 16 for i in range(16))]; ring((-11, 26, 6.7), 1.65, .06, "iron", (0, 0, 0))
        lathe([(.85, 0), (.85, 1.7)], "glow:#ffe49a:2.4", (-11, 26, 5.95), 12); lathe([(1.25, 0), (1.2, .2), (.5, 1.3), (.16, 1.7), (0, 2.1)], "red", (-11, 26, 7.6), 40); ball((-11, 26, 9.8), .2, "brass"); window((-11, 24.2, 1.2), .6, .9, round_=1); window((-11, 24.0, -3.0), .7, 1.0, round_=1)
        for x, y, q, m in ((3.4, 26, 1.7, "red"), (9.6, 32, 1.7, "yellow"), (-3.6, 40, 1.5, "blue"), (16, 26, 1.8, "teal")): boat((x, y, -6.0), q, m, R.uniform(-.5, .5))
    # the quay: posts with rope, barrels, nets
    for x in (-12.4, -6.6, 6.2, 12.0): lathe([(.42, -8), (.42, 1.5), (.5, 1.6), (.5, 1.9), (.36, 2.05), (0, 2.1)], "darkwood", (x, 2.6, LEDGE - .5), 20); ring((x, 2.6, LEDGE + .5), .47, .09, "rope", (0, 0, 0)); ring((x, 2.6, LEDGE + .7), .47, .09, "rope", (0, 0, 0))
    for a, b in ((-12.4, -6.6), (6.2, 12.0)): tube([(a + (b - a) * i / 14, 2.6, LEDGE + .6 - 1.1 * 4 * (i / 14) * (1 - i / 14) * .6) for i in range(15)], .08, "rope", 10)
    ledge("wood", "darkwood"); barrel((-10.6, 1.0, LEDGE), 1.3); barrel((-12.0, .8, LEDGE), 1.3); crate((11.0, .9, LEDGE), 1.4, .2); crate((11.2, .9, LEDGE + 1.32), 1.0, -.2, "red"); ring((9.2, .7, LEDGE + .55), .55, .16, "red", (math.pi / 2 - .25, 0, 0)); 
    lantern((-7.8, 2.2, 1.0), 1.4); tube([(-7.8, 2.4, LEDGE - 1), (-7.8, 2.4, 1.6)], .09, "iron", 10); lamp((-4, -5, 3), 420, "#ffdca8"); lamp((6, -5, 3), 380, "#ffdca8")


def fair(time="day"):
    dark = air(time); common(time)
    with layer("far"):
        afar(time, dark)
        for i in range(9): tree((-20 + i * 5 + R.uniform(-1, 1), 34 + R.uniform(-2, 2), -6.4), R.uniform(5, 7), R.choice(["leaf", "leafdark"]))
    with layer("wheel"):
        c = (8.2, 25, 4.2)
        for y in (24.4, 25.6): ring((c[0], y, c[2]), 7.2, .16, "white"); ring((c[0], y, c[2]), 5.9, .1, "red")
        for i in range(12):
            a = math.tau * i / 12
            for y in (24.4, 25.6): tube([(c[0], y, c[2]), (c[0] + math.cos(a) * 7.2, y, c[2] + math.sin(a) * 7.2)], .08, "white", 8)
            with layer("cabins"): p = (c[0] + math.cos(a) * 7.3, 25, c[2] + math.sin(a) * 7.3); lathe([(0, -1.0), (.8, -.95), (1.0, -.5), (1.0, -.1), (.92, -.1), (0, -.4)], ["red", "yellow", "teal", "blue", "rose", "purple"][i % 6], p, 28); lathe([(1.15, .7), (.6, 1.1), (0, 1.35)], ["red", "yellow", "teal", "blue", "rose", "purple"][i % 6], p, 28); [tube([(p[0] + q, 25, p[2] - .3), (p[0] + q, 25, p[2] + .8)], .05, "white", 6) for q in (-.85, .85)]
        gear((c[0], 24.2, c[2]), 1.3, .3, "brass", 14)
    # the feet of the wheel, tents, stalls
    for y in (24.0, 26.0):
        for s in (-1, 1): tube([(8.2, y, 4.2), (8.2 + s * 4.2, y, -6)], .26, "blue", 14)
    box((0, 26, FEET - 1.2), (90, 50, .6), "grass", .1)
    def tent(x, y, w, h, m, z=FEET - .9):
        n = 24; r = w / 2
        for i in range(n):
            a0, a1 = math.tau * i / n, math.tau * (i + 1) / n; mm = m if i % 2 else "cloth"; q = lambda a, rr_, zz: (x + math.cos(a) * rr_, y + math.sin(a) * rr_, z + zz)
            obj(mesh("tw", [q(a0, r, 0), q(a1, r, 0), q(a1, r * .97, h), q(a0, r * .97, h)], [(0, 1, 2, 3)]), m=mm, smooth=False)
            rows = [(1.14, h - .25), (.78, h + w * .16), (.4, h + w * .36), (.05, h + w * .62)]; v = []
            for rr_, zz in rows: v += [q(a0, r * rr_, zz), q(a1, r * rr_, zz)]
            obj(mesh("tr", v, [(k * 2, k * 2 + 1, k * 2 + 3, k * 2 + 2) for k in range(3)]), m=mm, smooth=False)
            am = (a0 + a1) / 2; obj(mesh("tv", [q(a0, r * 1.145, h - .2), q(a1, r * 1.145, h - .2), q(a1, r * 1.145, h - .62), q(am, r * 1.145, h - .95), q(a0, r * 1.145, h - .62)], [(0, 1, 2, 3, 4)]), m=m if i % 2 == 0 else "cloth", smooth=False)
        prism([(-w * .14, 0), (w * .14, 0), (.12, h * .82), (-.12, h * .82)], -r - .12, -r + .3, "ink", (x, y, z), .02); tube([(x, y, z + h + w * .6), (x, y, z + h + w * .6 + 1.5)], .07, "brass"); prism([(0, 0), (1.3, .35), (0, .75)], -.03, .03, "yellow", (x, y, z + h + w * .6 + .7), .01)
    tent(-9.6, 14, 8.4, 4.6, "red"); tent(-.4, 21, 6.4, 4.0, "teal"); tent(14.6, 13, 7.0, 4.2, "yellow")
    for x, m in ((-3.2, "blue"), (5.6, "rose")):
        y = 12.5; box((x, y, FEET - .1), (3.0, 1.4, 1.6), "wood", .06); [tube([(x + s * 1.35, y - .5, FEET - .8), (x + s * 1.35, y - .5, FEET + 2.7)], .07, "white", 8) for s in (-1, 1)]
        for i in range(8): prism([(-.2, 0), (.2, 0), (.2, -.9), (0, -1.15), (-.2, -.9)], -.04, .04, m if i % 2 else "cloth", (x + (i - 3.5) * .4, y - .9, FEET + 3.0), .02, (-.5, 0, 0))
        for i in range(9): ball((x + (i % 5 - 2) * .5, y - .2 - (i // 5) * .3, FEET + .9 + (i // 5) * .3), .23, ["red", "yellow", "teal"][i % 3])
    for i, (x, z) in enumerate(((-5.4, 1.2), (-4.8, 2.0), (-5.0, 2.9), (11.6, 2.6), (12.2, 1.7), (11.3, 1.4))): ball((x, 8, z), .62, ["red", "yellow", "blue", "rose", "teal", "purple"][i], (.9, .9, 1.1)); tube([(x, 8, z - .7), (x * .98, 8, -5)], .02, "ink", 5)
    bunting((-14, 4.5, 4.9), (0, 7, 5.6), .9, 18); bunting((0, 7, 5.6), (14, 4.5, 4.9), .9, 18); post_lamp((3.1, 9.0, FEET - .9), 5.0, False)
    for x, f in ((-12.8, "yellow"), (12.8, "pink")): bush((x, 1.2, LEDGE), .9, f)
    ledge("wood", "red")
    for i in range(27): x = -13 + i; prism([(-.5, 0), (.5, 0), (.5, -1.1), (0, -1.5), (-.5, -1.1)], -.03, .03, "red" if i % 2 else "cloth", (x, -2.16, LEDGE - .5), .01)


def hilltop(time="dusk"):
    dark = air(time); common(time)
    with layer("far"):
        afar(time, True)
    for i in range(34): p = (R.uniform(-15, 15), R.uniform(3, 8.5)); puff((p[0], p[1], -4.6 + p[1] * .16), .55, "grass" if i % 3 else "leaf", 90, .3, (1.4, 1, .55)); (blooms((p[0], p[1] - .3, -4.25 + p[1] * .16), .5, R.choice(["pink", "yellow", "purple"]), 9, .2, (1.4, 1, .4)) if i % 2 else None)
    hill((0, 12, -14.2), 14, "grass", (2.2, .8, .78)); tree((-12.0, 7.5, -4.2), 8.6, "leafdark"); tree((12.8, 9, -4.0), 6.6, "leaf")
    for i in range(9): box((-13 + i * 1.15, 6.2 - i * .06, -3.0), (.24, .14, 1.7), "white", .04)
    box((-8.4, 6.0, -2.7), (10.4, .1, .18), "white", .03); box((-8.4, 6.0, -3.3), (10.4, .1, .18), "white", .03)
    lantern((8.6, 3.4, -.6), 1.5); tube([(8.6, 3.6, -6), (8.6, 3.6, .1)], .1, "darkwood", 10)
    # the great telescope
    tube([(10.8, 2.8, -1.0), (10.2, 2.6, LEDGE - 1)], .09, "wood", 10); tube([(10.8, 2.8, -1.0), (11.6, 2.6, LEDGE - 1)], .09, "wood", 10); lathe([(0, 0), (.24, 0), (.24, 1.1), (.32, 1.15), (.32, 2.4), (.42, 2.45), (.42, 2.8), (0, 2.8)], "brass", (11.4, 2.6, -1.6), 32, (0, -.85, 0))
    ledge(stone=True); lamp((-5, -4, 2.5), 190, "#ffdcb0"); lamp((6, -4, 2.5), 170, "#ffdcb0")
    for x in (-12.4, 12.2): bush((x, -.1, LEDGE + .3), .75, "yellow")


def nest(time="dusk"):
    dark = air(time); common(time)
    with layer("far"):
        sea(-13, 60); hill((-30, 130, -22), 30, "grass", (1.4, .4, .42)); hill((36, 140, -22), 34, "grass", (1.4, .4, .45))
        for i in range(34): house(R.uniform(-34, 34), 52 + R.uniform(0, 26), R.uniform(4, 5.5), R.uniform(4, 6), -13.5 + R.uniform(0, 3), R.choice(["plaster", "plaster2", "plaster4", "plaster5", "plaster3"]), R.choice(["tile", "tile", "tileblue", "tilegreen"]), rows=1, d=3, shut=None)
    r = random.Random(8)
    for x in (-13.4, -4.6, 4.6, 13.4):
        for i in range(9): box((x, 3.2, LEDGE - .4 + i * 1.0), (1.35 + .14 * (i % 2), 1.3, .95), "stone", .12, wob=.03)
        box((x, 3.0, 2.2), (1.9, 1.7, .4), "stone", .1)
    for x in (-9.0, 0, 9.0):
        # stones of the same length all the way round the bow
        q = [(-math.cos(t) * 4.0, math.sin(t) * 2.7) for t in (math.pi * i / 200 for i in range(201))]; way = [0]
        for i in range(200): way.append(way[-1] + math.dist(q[i], q[i + 1]))
        for i in range(15):
            j = min(range(201), key=lambda j: abs(way[j] - way[-1] * (i + .5) / 15)); t = math.pi * j / 200
            box((x + q[j][0], 3.0, 2.3 + q[j][1]), (way[-1] / 15 + .03, 1.25, .8), "stone", .08, (0, -math.atan2(math.cos(t) * 2.7, math.sin(t) * 4.0), 0), wob=.01)
    for i in range(5):      # the wall between the bows
        for j in range(31):
            x, z = -15 + j + (i % 2) * .5, 2.7 + i * .72
            if min(((x - c) / 4.25) ** 2 + ((z - 2.3) / 2.95) ** 2 for c in (-9.0, 0, 9.0)) > 1: box((x, 3.5, z), (1.02, 1.0, .74), "stone", .06, wob=.02)
    for i in range(3):
        x = -15.0
        while x < 15: w = r.uniform(1.3, 2.0); box((x + w / 2, 3.2, 5.6 + i * .8), (w - .05, 1.2, .76), "stone", .1, wob=.03); x += w
    box((0, 2.6, LEDGE + .1), (30, 1.4, .5), "stone", .12); [lathe([(.3, 0), (.36, .1), (.2, .35), (.28, .8), (.2, 1.2), (.34, 1.45), (.34, 1.6)], "stone", (x, 3.0, LEDGE + .3), 16) for x in (-7.6, -6.4, -10.4, -11.6, 1.5, 3.0, -1.5, -3.0, 6.2, 7.5, 10.4, 11.7)]; box((0, 3.0, LEDGE + 2.0), (30, .8, .25), "stone", .08)
    ledge(stone=True); ivy([(-13.4, 2.3, 5), (-13.0, 2.3, 0)], .45, 1.2, "pink"); ivy([(13.4, 2.3, 5), (13.0, 2.3, 1)], .45, 1.2, "pink"); ivy([(-5.4, 2.2, 4.6), (-4.4, 2.2, 3.0), (-4.6, 2.2, .8)], .4, 1.1)
    lamp((-5, -4, 3), 200, "#ffd8a8"); lamp((6, -4, 3), 180, "#ffd8a8")


def inside(k, time="day"):
    HAZE["on"] = 0; common("day"); rooms.light(k, time)
    if k == "stand": rooms.stand()
    elif k == "shop": rooms.shop(time)
    else: rooms.ROOMS[k]()


def one_cloud(i):
    t = TIMES["day"]; HAZE["on"] = 0; world("#9fd0ff", "#e8f2ff", .9); sun((.8, 0, -.62), 3.2, "#fff0d0"); mat("cloud", "#ffffff", rough=1., amount=.1, bump=0, glow=.12); cloud((0, 0, -2.4), 8.5, i)


SCENES.update({f"cloud-{i}": (lambda i: lambda: one_cloud(i))(i) for i in (1, 2, 3)})
SCENES.update({"harbour-storm": harbour, "fair-day": fair, "hill-dusk": hilltop, "hill-night": lambda: hilltop("night"), "nest-dusk": nest})
for k_ in rooms.ROOMS: SCENES["room-" + k_] = (lambda k: lambda: inside(k))(k_)
SCENES["stand"] = lambda: inside("stand")
for k_ in ("day", "night", "storm"): SCENES["shop-" + k_] = (lambda k: lambda: inside("shop", k))(k_)
# the ones the game uses
WANTED = ["street-day", "street-dusk", "street-feast", "fair-day", "harbour-storm", "hill-dusk", "hill-night", "nest-dusk", "stand",
          "shop-day", "shop-night", "shop-storm", *("room-" + k for k in rooms.ROOMS), "cloud-1", "cloud-2", "cloud-3"]
if __name__ == "__main__":
    import time as T; t = T.time(); reset(); SCENES[sys.argv[1]](); print("built", len(bpy.data.objects), round(T.time() - t, 1), flush=True)
    out = os.path.abspath(sys.argv[2]); px = int(sys.argv[3]) if len(sys.argv) > 3 else 40; smp = int(sys.argv[4]) if len(sys.argv) > 4 else 16
    if not LAYERS: shoot(out, px=px, samples=smp, clear="cloud" in sys.argv[1])
    else:
        for n in list(LAYERS) + ["near"]:
            show(n); shoot(out.replace(".png", f"_{n}.png"), px=px, samples=smp, clear=True); print(n, round(T.time() - t, 1), flush=True)
    print("done", round(T.time() - t, 1))
