"""The eight broken treasures. Each is one model with a window for every room inside; the same model stands on the
counter, on the shelf and in the story. python machines.py <what> <open|dark|lit> <out.png> [height in pixels] [samples]"""
import sys, os, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
import lib

W, H = 18.4, 9.6             # from one room to the next, as in kit/room_set.gd
OW, OH, OZ = 15.4, 8.0, .5   # a window, and how much higher it is than the middle of its room
two = [(-W / 2, 0), (W / 2, 0), (-W / 2, H), (W / 2, H)]
three = [(-W, 0), (0, 0), (W, 0)]
CELLS = {"clock": two + [(0, 2 * H + 1.2)], "radio": two + [(0, 2 * H + .6)], "tea": two + [(0, 2 * H + 3.7)], "bertie": two + [(0, 2 * H + 4.2)],
         "musicbox": three + [(-W, H + 3.4), (W, H + 3.4)], "train": three + [(-W, H + .6), (0, H + .6)], "orrery": three + [(-W / 2, H + 2.2), (W / 2, H + 2.2)],
         "tower": two + [(-W / 2, 2 * H), (W / 2, 2 * H)]}
# what the picture shows: left, right, below, above
BOX = {"clock": (-35, 35, -27, 52), "radio": (-29, 29, -14, 38.5), "tea": (-42, 37, -20.5, 50), "bertie": (-37, 38, -23, 53), "musicbox": (-36, 42, -14.5, 36.5), "train": (-36, 47, -15.5, 27), "orrery": (-38, 38, -16, 49), "tower": (-31, 31, -14.5, 56)}
PARTS = []                   # (name, pivot, objects) turned or moved by the game


def eye(k):
    a, b, c, d = BOX[k]; return ((a + b) / 2, (c + d) / 2, max((d - c) / 9.0, (b - a) / 16.0) * EYE * 1.03)


def rr(w, h, r, n=8, at=(0, 0)):
    out = []
    for sx, sz, q in ((1, 1, 0), (-1, 1, 1), (-1, -1, 2), (1, -1, 3)):
        for i in range(n + 1): a = math.pi / 2 * (q + i / n); out.append((at[0] + sx * (w / 2 - r) + r * math.cos(a), at[1] + sz * (h / 2 - r) + r * math.sin(a)))
    return out


class Cut:
    """All windows of a machine as one knife."""
    def __init__(s, k, r=1.8):
        s.k = k; s.r = r; v, f = [], []
        for x, z in CELLS[k]:
            p = rr(OW, OH, r, 8, (x, z + OZ)); n = len(p); b = len(v); v += [(a, -40, c) for a, c in p] + [(a, 40, c) for a, c in p]
            f += [tuple(b + i for i in range(n)), tuple(b + i for i in range(2 * n - 1, n - 1, -1))] + [(b + i, b + n + i, b + n + (i + 1) % n, b + (i + 1) % n) for i in range(n)]
        s.o = obj(mesh("knife", v, f), smooth=False); s.o.hide_render = True
    def __call__(s, o):
        m = o.modifiers.new("cut", "BOOLEAN"); m.object = s.o; m.operation = "DIFFERENCE"; m.solver = "EXACT"
        if len(o.modifiers) > 1: o.modifiers.move(len(o.modifiers) - 1, 0)
        return o
    def frames(s, y, m="brass", t=.55, bolts=True):
        for x, z in CELLS[s.k]:
            p = rr(OW + t, OH + t, s.r + t / 2, 8, (x, z + OZ)); line = [(a, y(a, c) if callable(y) else y, c) for a, c in p]; tube(line, t, m, 12, True)
            if bolts:
                for i in (4, 13, 22, 31): q = p[i]; ball((q[0], (y(*q) if callable(y) else y) - .3, q[1]), .72, m, (1, .6, 1))
    def panes(s, how, y=1.0):
        for i, (x, z) in enumerate(CELLS[s.k]):
            if how == "dark": prism(rr(OW + 2, OH + 2, 2, 8, (x, z + OZ)), y, y + .3, mat("pane", "#1c2344", rough=.12, second="#2c3a6a", amount=.5, scale=.5, bump=0, coat=.6), bevel=0)
            else: prism(rr(OW + 2, OH + 2, 2, 8, (x, z + OZ)), y, y + .3, "glow:#ffb84a:.75", bevel=0)
            if how == "lit": lamp((x, y - 2.2, z + 2), 500, r=1.5)
            for q, (gx, gz, g) in enumerate([(-3.6, -.3, 2.5), (.9, 1.0, 2.9), (4.9, -.8, 2.0)]):
                gear((x + gx * (-1 if i % 2 else 1), y - .4, z + OZ + gz), g, .5, "copper" if how == "lit" and q == 1 else ("brass" if how == "lit" else mat("gone", "#3b4470", rough=.6, bump=0)), [11, 12, 9][q], turn=i * .3 + q)


class part:
    def __init__(s, name, pivot): s.name, s.pivot = name, pivot
    def __enter__(s): s.before = set(bpy.context.scene.objects)
    def __exit__(s, *a): PARTS.append((s.name, s.pivot, [o for o in bpy.context.scene.objects if o not in s.before]))


def leafy(c, s, turn=0.0, m="wood"):
    """A carved leaf with its veins."""
    pts = []; n = 5
    for sd in (1, -1):
        for i in range(n * 2 + 1):
            t = i / (n * 2); w = math.sin(math.pi * min(1, t * .92 + .06)) ** .8 * (.52 if i % 2 else .38); pts.append((sd * w, t * 1.5) if sd > 0 else (sd * math.sin(math.pi * min(1, (1 - t) * .92 + .06)) ** .8 * (.52 if i % 2 else .38), (1 - t) * 1.5))
    prism([(a * s, b * s) for a, b in pts], -.12 * s, .1 * s, m, c, .05 * s, (0, turn, 0))
    e = Matrix.Rotation(turn, 3, "Y"); q = lambda a, b: Vector(c) + e @ Vector((a * s, -.15 * s, b * s))
    tube([q(0, .02), q(0, 1.4)], .035 * s, "darkwood", 6)
    for i in range(3):
        for sd in (-1, 1): tube([q(0, .3 + i * .3), q(sd * .3, .5 + i * .3)], .025 * s, "darkwood", 5)


def face(c, r, m="brass", hour=10, minute=10, roman=True, dial="cream"):
    x, y, z = c; ring((x, y, z), r, r * .11, m); disc((x, y + .1, z), r, .3, dial); ring((x, y - .28, z), r * .66, r * .018, "ink")
    for i in range(12):
        a = math.tau * i / 12; n = [1, 2, 3, 2][i % 4] if roman else 1
        for j in range(n): o = (j - (n - 1) / 2) * r * .07; box((x + math.sin(a) * r * .82 + math.cos(a) * o, y - .3, z + math.cos(a) * r * .82 - math.sin(a) * o), (r * .045, .12, r * (.2 if i % 3 == 0 else .15)), "ink", .02, (0, a, 0))
    for nm, L, a, w in (("hour", .5, math.tau * (hour + minute / 60) / 12, .1), ("minute", .74, math.tau * minute / 60, .07)):
        with part(nm, (x, z)):
            q = r * L; prism([(-r * w * .4, -r * .12), (r * w * .4, -r * .12), (r * w, q * .62), (0, q), (-r * w, q * .62)], -.1, .1, "ink", (x, y - .5 - (.2 if nm == "minute" else 0), z), .04, (0, a, 0))
    ball((x, y - .8, z), r * .08, m, (1, .6, 1))


def rivets(pts, y, r=.35, m="brass"):
    for x, z in pts: ball((x, y, z), r, m, (1, .6, 1))


def foot(x, z, s, m="brass", y=-1.5):
    lathe([(0, -3), (1.5, -3), (2.1, -2.5), (1.9, -1.9), (1.0, -1.5), (.8, -.6), (1.3, .2), (0, .2)], m, (x, y, z), 32, size=(s, s, s))


def vent(c, s, m="brass"):
    lathe([(0, 0), (1.5, 0), (1.6, .3), (1.2, .7), (1.1, 1.6), (1.7, 2.3), (1.6, 3.0), (.7, 3.8), (.5, 4.5), (.8, 5.0), (.75, 5.6), (0, 6.1)], m, c, 40, size=(s, s, s))


# ---- the machines ----
def clock(cut):
    b = 2 * H - H / 2; body = [(-20, -5.6), (20, -5.6), (20, 15.2), (-20, 15.2)]
    cut(prism([(-20.5, -6), (20.5, -6), (20.5, 15), (0, 41.5), (-20.5, 15)], -2.2, 2.0, "wood", bevel=.3))
    for x in (-20.2, 20.2): box((x, -2.4, 4.6), (2.4, 2.4, 21), "darkwood", .35)
    box((0, -2.6, -6.2), (45, 3.4, 2.2), "darkwood", .5); box((0, -2.5, 15.0), (43, 1.6, 1.3), "darkwood", .3)
    # the roof: shingles in teal, a carved edge under it
    L = math.hypot(29, 31); a = math.atan2(31, 29)
    for s in (-1, 1):
        prism([(0, 42.6), (s * 27.5, 13.2), (s * 27.5, 10.0), (0, 38.2)], -4.6, -3.2, "darkwood", bevel=.3)
        n = 13
        for i in range(n):
            u = (i + .5) / n; x, z = s * 28.6 * u, 44.2 - 30.6 * u
            for j in range(3): box((x, -4.4 + j * 2.6, z + .1 * (j % 2)), (L / n * 1.22, 2.7, 1.1), "tilegreen", .3, (0, s * a - s * .1, R.uniform(-.03, .03)), wob=.12)
        for i in range(6): u = (i + .6) / 6.4; ball((s * 26.4 * u, -4.7, 40.4 - 28.6 * u - 1.3), .8, "brass")
        for i, (x, z, q, t) in enumerate(((23.0, 9.5, 6.2, .7), (23.4, 2.5, 6.6, 1.5), (22.0, -5.0, 6.0, 2.2), (15.5, -8.0, 5.4, 2.9))): leafy((s * x * .93, -4.4, z), q, s * t, "wood" if i % 2 else "leafwood")
    for i, t in enumerate((-1.1, 1.1, -.5, .5, 0)): leafy((0, -5.6 - i * .12, 41.0), 6.2 - abs(t), t, "leafwood" if i % 2 else "wood")
    ball((0, -7, 41.4), 1.2, "brass"); leafy((-3, -4.6, -8), 5, 2.3, "leafwood"); leafy((3, -4.6, -8), 5, -2.3, "leafwood"); leafy((0, -5, -7.6), 5.4, math.pi)
    face((0, -3.0, H / 2 + OZ), 5.0)
    # the little door of the bird
    prism([(-2.4, 0), (2.4, 0), (2.4, 3.4), (0, 5.6), (-2.4, 3.4)], -2.9, -2.0, "darkwood", (0, 0, 28.0), .2); prism([(-1.7, .4), (1.7, .4), (1.7, 3.2), (0, 4.7), (-1.7, 3.2)], -3.1, -2.8, "ink", (0, 0, 28.0), .1)
    for s in (-1, 1): box((s * 3.5, -3.4, 30), (2.2, .35, 3.6), "tilegreen", .1, (0, 0, s * .5))
    for i, (x, q) in enumerate(((-9, 6), (0, 9.5), (9, 4.5))):
        with part(f"cone{i}", (x, -7)):
            for j in range(int(q * 1.4)): ring((x, -1, -7.6 - j * .7), .3, .09, "brass", (math.pi / 2 if j % 2 else 0, 0, 0), 8, 14)
            z = -7.4 - q; lathe([(0, 0), (1.0, -.3), (1.9, -1.6), (2.0, -3.0), (1.4, -5.0), (.5, -6.4), (0, -6.8)], "wood", (x, -1, z), 24)
            for r_ in range(6):
                for k in range(9): h = -.7 - r_ * .95; w = [1.6, 2.05, 2.15, 1.9, 1.45, .95][r_]; an = math.tau * (k + r_ * .5) / 9; ball((x + math.cos(an) * w, -1 + math.sin(an) * w, z + h), .5, "leafwood", (1, .7, .8), rot=(0, 0, an))


def radio(cut):
    pts = [(-23, -7), (23, -7), (23, 14)] + [(23 * math.cos(a), 14 + 22.5 * math.sin(a) ** .92) for a in (math.pi * i / 40 for i in range(1, 40))] + [(-23, 14)]
    cut(prism(pts, -2.4, 6, "wood", bevel=.7, seg=4))
    rim = [(x * 1.0, -2.6, z) for x, z in pts[2:]]; tube(rim, .9, "darkwood", 14); tube([(x * .945, -2.7, 14 + (z - 14) * .945 if z > 14 else z) for x, _, z in rim], .28, "brass", 10)
    box((0, -1.6, -8.4), (52, 10, 3.0), "darkwood", .8, seg=3); box((0, -2.0, -6.4), (49, 9, 1.2), "wood", .4); tube([(-24.5, -6.8, -7.0), (24.5, -6.8, -7.0)], .3, "brass")
    for s in (-1, 1): lathe([(0, 0), (3.4, 0), (3.8, -1), (3.2, -2), (0, -2)], "brass", (s * 20, -2, -9.8), 32)
    # gold cloth behind bars, left and right of the upper room and above it
    cl = mat("grille", "#7a4a26", second="#3f2414", rough=.9, amount=.6, scale=14, bump=.6)
    for x, z0, h in ((-18.4, 15.3, 6.2), (-13.6, 15.3, 0), (18.4, 15.3, 6.2)):
        if h: prism([(-2.2, 0), (2.2, 0)] + [(2.2 * math.cos(a), h + 2.4 * math.sin(a)) for a in (math.pi * i / 12 for i in range(13))], -2.75, -2.3, cl, (x * .84, 0, z0), .05); ring_ = [(-2.2, 0), (2.2, 0)] + [(2.2 * math.cos(a), h + 2.4 * math.sin(a)) for a in (math.pi * i / 12 for i in range(13))]; tube([(x * .84 + a, -2.8, z0 + b) for a, b in ring_], .4, "brass", 10, True)
    for x, h in ((-8, 3.2), (-4, 5.0), (0, 5.6), (4, 5.0), (8, 3.2)):
        o = [(-1.4, 0), (1.4, 0)] + [(1.4 * math.cos(a), h + 1.4 * math.sin(a)) for a in (math.pi * i / 12 for i in range(13))]; prism(o, -2.75, -2.3, cl, (x, 0, 26.2 + .6), .05); tube([(x + a, -2.8, 26.8 + b) for a, b in o], .36, "brass", 10, True)
    # the dial in the middle, and its knobs
    x, z = 0, H / 2 + OZ; ring((x, -3.0, z), 4.8, .6, "brass"); disc((x, -2.8, z), 4.6, .35, "glow:#ffe3a0:.75")
    for i in range(25): a = math.radians(-120 + i * 10); box((x + math.sin(a) * 3.8, -3.2, z + math.cos(a) * 3.8), (.16, .1, .9 if i % 4 == 0 else .5), "ink", .02, (0, a, 0))
    with part("needle", (x, z)): prism([(-.2, -.6), (.2, -.6), (0, 3.7)], -3.6, -3.3, "red", (x, 0, z), .03, (0, -.6, 0))
    lathe([(0, 1.6), (1.5, 1.6), (1.7, 1.3), (1.9, 0)], "brass", (x, -3.2, z), 32, (math.pi / 2, 0, 0))
    for i, x in enumerate((-15, -7.5, 7.5, 15)):
        with part(f"knob{i}", (x, -5.6)):
            o = lathe([(0, 2.2), (1.3, 2.2), (1.6, 1.8), (1.7, .4), (2.1, 0)], "brass", (x, -2.4, -5.6), 32, (math.pi / 2, 0, 0)); box((x, -4.7, -5.0), (.25, .2, 1.1), "ink", .05)


def tea(cut):
    k = .42; prof = [(0, -8), (17, -8), (19.5, -7), (20.5, -5), (21.6, 2), (21.8, 9), (21, 14.5), (17.6, 17.6), (14.2, 18.4), (12.4, 19), (12.2, 24), (12.4, 30.0), (13.6, 30.6), (0, 31)]
    def at(r_of):
        def y(x, z):
            r = max(a[0] for a in prof if abs(a[1] - z) < 6); return -math.sqrt(max(.02, 1 - min(.98, (x / 21.8) ** 2))) * 21.8 * k - .2 if z < 18 else -math.sqrt(max(.05, 1 - min(.95, (x / 12.4) ** 2))) * 12.4 * k - .2
        return y
    cut(lathe(soft(prof[1:8]) + prof[8:-1], "copper", seg=120, size=(1, k, 1)))
    for z, r, t in ((-7.4, 20, .9), (15.6, 20.7, .5), (30.8, 13.6, .9), (18.4, 13.8, .55)): ring((0, 0, z), r, t, "brass", (0, 0, 0), size=(1, k, 1 / 1), seg=100)
    cut.frames(at(0), "brass", .6)
    # the lid, with its knob; it rattles
    with part("lid", (0, 31.2)):
        lathe(soft([(13.4, 0), (13.6, .8), (12.4, 2.6), (9, 5.2), (5, 6.7), (3.4, 7.1)]) + [(3.2, 7.8), (0, 8)], "copper", (0, 0, 31.2), 80, size=(1, k, 1)); ring((0, 0, 31.8), 13.5, .5, "brass", (0, 0, 0), size=(1, k, 1)); vent((0, 0, 38.6), 1.35)
    # the fire below, on four feet
    lathe([(17.4, -8), (16.6, -10), (14, -13.2), (15.4, -14), (15.6, -15), (0, -15)], "brass", (0, 0, 0), 80, size=(1, k, 1))
    for i in range(7): x = (i - 3) * 4.0; prism(rr(2.6, 3.4, 1.2, 6), -.6, .2, "glow:#ff7a1c:1.0", (x, -math.sqrt(1 - (x / 17) ** 2) * 16.0 * k - .1, -10.9), .05)
    for x in (-13.5, 13.5): tube([(x, -5, -13), (x * 1.18, -6.4, -14.6), (x * 1.26, -7, -16.6)], 1.2, "brass", 16, smooth_line=6); ball((x * 1.3, -7, -16.9), 1.7, "brass", (1.2, 1, .7))
    # gauge in the middle, tap at the right, handles, and a cup
    c = (0, -21.8 * k - 1.0, H / 2 + OZ); ring(c, 3.9, .6, "brass"); disc((c[0], c[1] + .1, c[2]), 3.8, .4, "white")
    for i in range(11): a = math.radians(-120 + i * 24); box((c[0] + math.sin(a) * 3.0, c[1] - .35, c[2] + math.cos(a) * 3.0), (.2, .1, .8), "red" if i > 7 else "ink", .02, (0, a, 0))
    with part("needle", (c[0], c[2])): prism([(-.25, -.7), (.25, -.7), (0, 2.9)], -.7, -.5, "red", c, .03, (0, -1.4, 0))
    ball((c[0], c[1] - .7, c[2]), .5, "brass")
    tube([(20.5, -3, 0), (25, -4, 0), (28.5, -4.5, -.4), (31, -4.7, -2.2), (31.2, -4.7, -4.6)], 1.45, "brass", 20, smooth_line=8, radii=[1.2, 1, 1, 1, 1.15]); ring((31.2, -4.7, -4.6), 1.6, .4, "brass", (0, 0, 0)); ring((22, -3.4, 0), 2.2, .6, "brass", (0, math.pi / 2, 0)); vent((27.2, -4.2, 1.0), .85)
    with part("tap", (27.2, 5.4)): tube([(24.2, -4.2, 5.6), (30.2, -4.2, 5.6)], .6, "brass"); ball((24.0, -4.2, 5.6), .95, "teal"); ball((30.4, -4.2, 5.6), .95, "teal")
    for s in (-1, 1): tube([(s * 18, -1, 13.8), (s * 21, -2, 14.2), (s * 25.5, -2, 15), (s * 26.5, -2, 11), (s * 24.4, -2, 7.4), (s * 21.4, -2, 7.4), (s * 18, -1, 7.4)], .95, "brass", 16, smooth_line=8); tube([(s * 25.9, -2, 13.5), (s * 26.2, -2, 9)], 1.5, "teal", 18)
    lathe([(0, 0), (3, 0), (3.2, .5), (6.2, 1.5), (6.4, 1.9), (0, .9)], "white", (-29, -7, -17.6), 48); ring((-29, -7, -15.8), 6.3, .16, "brass", (0, 0, 0))
    lathe([(0, 1), (2.4, 1), (2.6, 1.4), (4.2, 3.4), (4.8, 6.4), (4.9, 6.8), (4.5, 6.7), (3.9, 3.7), (0, 2)], "white", (-29, -7, -17.4), 48); ring((-29, -7, -10.7), 4.8, .2, "brass", (0, 0, 0)); disc((-29, -7, -11.6), .01, .01, "brass")
    lathe([(0, 0), (4.4, 0)], mat("teaw", "#b5562a", rough=.08, bump=0, coat=1), (-29, -7, -11.5), 40); tube([(-33.6, -7, -11.8), (-36.6, -7, -11.6), (-36.6, -7, -14.6), (-33.0, -7, -15.0)], .5, "white", 12, smooth_line=6)
    for i in range(5): a = math.tau * i / 5; ball((-29 + math.cos(a) * 1.0, -11.7, -13.6 + math.sin(a) * 1.0), .75, "blue", (1, .3, 1))
    ball((-29, -11.9, -13.6), .55, "yellow", (1, .4, 1))


def bertie(cut):
    cut(prism(rr(42, 23.4, 3.2, 8, (0, 5.2)), -2.4, 5, "teal", bevel=.8, seg=4))
    for x in (-19.4, 19.4): rivets([(x, -3.6 + i * 2.95) for i in range(7)], -2.5, .55)
    rivets([(i * 4.2, 15.9) for i in range(-4, 5)], -2.5, .5); rivets([(i * 4.2, -5.4) for i in range(-4, 5)], -2.5, .5)
    # the heart: gears behind a brass ring
    c = (0, -3.0, H / 2 + OZ); ring(c, 4.6, .7, "brass"); disc((0, -2.7, c[2]), 4.5, .3, "ink")
    with part("heart", (0, c[2])): prism([(t[0] * .19, t[1] * .19 + .3) for t in ((16 * math.sin(a) ** 3, 13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)) for a in (math.tau * i / 44 for i in range(44)))], -3.9, -3.1, "glow:#ff4a3c:.65", (0, 0, c[2]), .3)
    # neck and head; its mouth is a room
    lathe([(5.5, 0), (5.5, 3.4)], "copper", (0, 4.2, 16.6), 40)
    for z in (17.4, 18.4): ring((0, 4.2, z), 5.6, .5, "brass", (0, 0, 0))
    hz = 2 * H + 4.2
    cut(prism(rr(33, 26, 5.5, 10, (0, hz + 6.4)), -3.2, 5, "teal", bevel=.9, seg=4)); prism(rr(28, 10.6, 4, 10, (0, hz + 11.8)), -3.7, -2.9, "cream", bevel=.3)
    for s in (-1, 1):
        ring((s * 6.4, -4.0, hz + 11.8), 3.6, .65, "brass"); disc((s * 6.4, -3.8, hz + 11.8), 3.5, .4, "white"); ball((s * 6.0, -4.2, hz + 11.6), 2.3, "ink", (1, .4, 1)); ball((s * 6.0 + .8, -5.1, hz + 12.7), .75, "glow:#ffffff:1.5", (1, .4, 1)); ball((s * 11.8, -3.8, hz + 8.4), 1.5, "rose", (1.2, .25, .7))
        lathe([(0, 2.6), (2.8, 2.4), (3.4, 1.4), (3.4, 0), (4.0, -.6)], "brass", (s * 16.4, 0, hz + 6.6), 40, (0, s * math.pi / 2, 0)); lathe([(0, 1.0), (1.4, .8), (1.6, 0)], "red", (s * 19.0, 0, hz + 6.6), 32, (0, s * math.pi / 2, 0))
    lathe([(0, 0), (4.0, 0), (3.4, 1.4), (1.2, 2.0), (.8, 4.6), (0, 4.6)], "brass", (0, 0, hz + 19.2), 40)
    with part("bulb", (0, hz + 24)): ball((0, 0, hz + 25.2), 2.3, "glow:#ffac30:1.0")
    # arms; the right one waves
    for s in (-1, 1):
        with part("armL" if s < 0 else "armR", (s * 22.6, 13)):
            ball((s * 22.8, 0, 13), 3.6, "brass")
            if s < 0:
                for i in range(5): ring((-24.6 - i * .5, -.4, 10 - i * 1.5), 2.2, .8, "copper", (0, 0, 0))
                lathe([(2.4, 0), (3.6, -.6), (3.8, -8), (3.0, -8.8)], "teal", (-27.4, -.6, 2.8), 36); ring((-27.4, -.6, -5.6), 3.4, .5, "brass", (0, 0, 0)); ball((-27.4, -1, -8.6), 3.7, "copper")
            else:
                for i in range(5): ring((25.6 + i * 1.0, -.4, 14.6 + i * 1.2), 2.2, .8, "copper", (0, .7, 0))
                lathe([(2.4, 0), (3.6, .6), (3.8, 8), (3.0, 8.8)], "teal", (30.8, -.6, 20.2), 36); ring((30.8, -.6, 28.8), 3.4, .5, "brass", (0, 0, 0)); ball((30.8, -1, 31.8), 3.7, "copper")
                for q in (-1, 0, 1): ball((30.8 + q * 2.4, -1.2, 35.0 - abs(q) * .7), 1.3, "copper", (.8, .8, 1.5))
    for s in (-1, 1):
        for i in range(3): ring((s * 10.5, 0, -7.6 - i * 1.5), 3.4, .85, "copper", (0, 0, 0))
        o = lathe([(0, 7.6), (3.6, 7.2), (6.2, 5.4), (7.8, 2.8), (8.2, .8), (0, .8)], "teal", (s * 11.5, -3, -19.4), 48, size=(1, .9, 1)); lathe([(0, 0), (8.6, 0), (8.8, .5), (8.6, 1.2), (0, 1.2)], "red", (s * 11.5, -3, -19.6), 48, size=(1, .9, 1)); ball((s * 11.5, -9.4, -15.8), 1.5, "brass")
    with part("key", (-35, 9)): pass


def musicbox(cut):
    # the open lid behind, lined with velvet
    cut(prism(rr(60, 20.4, 3, 8, (0, 17.0)), 0, 4, "rose", bevel=.6, seg=3)); cut(prism(rr(55.6, 16.8, 2, 8, (0, 16.6)), -.6, .4, "velvet", bevel=.3))
    tube([(a, -.3, c) for a, c in rr(60, 20.4, 3, 8, (0, 17.0))], .75, "brass", 14, True); tube([(a, -.7, c) for a, c in rr(55.6, 16.8, 2, 8, (0, 16.6))], .35, "brass", 10, True)
    for i, t in enumerate((-.9, .9, 0)): leafy((0, -1.4 - .3 * i, 26.0), 5.0, t, "brass")
    for i in range(9): x = (i - 4) * 1.4; tube([(x, -1.0, 10.0), (x * 3.4, -.9, 24.3)], .16, mat("vel2", "#c8485e", rough=.9, bump=0), 6)
    # the chest
    cut(prism([(-30.5, -7.4), (30.5, -7.4), (30.0, 7.4), (-30.0, 7.4)], -3.6, 5, "rose", bevel=.5, seg=3))
    for z, t in ((-7.2, 1.6), (6.9, 1.6)): box((0, -3.8, z), (62.6, 2.0, t), "brass", .5, seg=3)
    for x in (-29.8, -W / 2, W / 2, 29.8): box((x, -3.9, 0), (1.6 if abs(x) > 20 else 1.3, 1.7, 13.6), "brass", .4, seg=3)
    for s in (-1, 1):
        for z in (-7.2, 7.0): ball((s * 30.2, -4.4, z), 2.0, "brass", (1, .7, 1))
        tube([(s * 28.5, -3.6, -7.6), (s * 31.4, -4.6, -8.8), (s * 30.6, -4.8, -10.6), (s * 32.0, -5, -11.4)], 1.25, "brass", 16, smooth_line=6)
        for x in (s * 9.2,):
            for k in range(3): leafy((x, -5.0, -6.6 + k * .1), 2.6, (k - 1) * .9, "teal")
    ball((0, -5.6, 7.2), 2.6, "brass", (1, .5, 1.15)); ball((0, -6.8, 6.8), .8, "ink", (1, .3, 1.3))
    # the stage where she dances, between the two upper rooms
    lathe([(0, 1.6), (6.4, 1.6), (6.6, 1.2), (6.2, .6), (7.2, 0), (0, 0)], "brass", (0, -4.4, 8.0), 56, size=(1, .5, 1)); lathe([(0, 0), (5.4, 0), (5.4, .2)], "red", (0, -4.4, 9.6), 48, size=(1, .5, 1))
    with part("crank", (31.6, 0)): tube([(30.4, -1, 0), (35.6, -1, 0)], .7, "brass"); tube([(35.6, -1, 0), (35.6, -1, 5)], .65, "brass"); ball((35.6, -1, 0), 1.0, "brass"); tube([(35.6, -1, 5), (38.4, -1, 5)], .6, "brass"); ball((38.2, -1.4, 5), 1.9, "red")


def train(cut):
    # cab at the left, over two floors
    cut(prism([(-28.6, -6), (-9.6, -6), (-9.6, 15.6), (-28.6, 15.6)], -2.6, 5, "red", bevel=.5, seg=3)); prism([(-31.5, 16.2), (-7.6, 16.2)] + [(-19.55 + 11.95 * math.cos(math.pi * i / 40), 16.9 + 3.6 * math.sin(math.pi * i / 40) ** .8) for i in range(41)], -5, 6, "tilegreen", bevel=.5, seg=3); tube([(-31.6, -5, 16.4), (-7.5, -5, 16.4)], .5, "brass")
    for z in (-5.4, 5.6, 15.0): box((-19.1, -2.9, z), (19.8, .8, .8), "brass", .25)
    rivets([(-28.0, -3.8 + i * 1.9) for i in range(10)], -2.7, .3)
    # the boiler: a long round tank, teal with bands of brass, and a taller part in the middle
    def barrel_(x0, x1, z, r, m):
        o = lathe([(0, 0), (r, 0), (r, x1 - x0), (0, x1 - x0)], m, (x0, 1, z), 96, (0, math.pi / 2, 0), size=(1, .55, 1)); return o
    cut(barrel_(-10, 29.5, .4, 6.2, "teal")); cut(prism(rr(20, 12.6, 3.4, 8, (.1, 10.6)), -2.4, 5, "teal", bevel=.6, seg=4))
    for x in (-9.2, 9.2, 28.2): tube([(x, 1 - 3.5 * math.cos(a), .4 + 6.35 * math.sin(a)) for a in (math.pi * (i / 24 - .5) for i in range(25))], .75, "brass", 12)
    for x in (-9.6, 9.8): tube([(x, -2.7, 5.4), (x, -2.7, 14.6)], .6, "brass"); 
    tube([(-9.4, -2.7, 16.9), (9.6, -2.7, 16.9)], .5, "brass")
    vent((0, 0, 16.6), 1.5); vent((-5.8, 0, 16.4), .9)
    with part("bell", (6.4, 21.6)): lathe([(0, 0), (.5, -.1), (1.1, -.7), (1.4, -2.2), (2.0, -3.4), (0, -3.0)], "brass", (6.4, 0, 21.4), 32); ball((6.4, 0, 17.9), .5, "ink")
    tube([(4.2, 0, 16.6), (4.2, 0, 22), (8.6, 0, 22), (8.6, 0, 16.6)], .3, "iron", 8)
    # smoke box, chimney, lamp, plough
    lathe([(0, 0), (6.8, 0), (7, .6), (7, 5), (6.4, 5.8), (3, 6.4), (0, 6.6)], "iron", (29.0, 1, .4), 80, (0, math.pi / 2, 0), size=(1, .55, 1)); ring((34.4, 1, .4), 6.0, .5, "brass", (0, math.pi / 2, 0)); lathe([(0, 1.4), (1.2, 1.2), (1.5, 0)], "brass", (35.4, 1, .4), 32, (0, math.pi / 2, 0))
    lathe([(4.0, 0), (3.2, .8), (2.6, 2), (2.6, 11), (3.2, 13), (4.8, 15.6), (5.2, 16.2), (5.2, 17.2), (4.4, 17.2), (4.2, 16.2), (0, 14)], "iron", (24, 0, 6.6), 56); ring((24, 0, 23.4), 5.0, .5, "brass", (0, 0, 0)); ring((24, 0, 9.0), 2.8, .45, "brass", (0, 0, 0))
    lathe([(0, 0), (1.7, 0), (2.4, 2.6), (2.5, 3.0), (0, 3.0)], "brass", (33.2, -1, 9.0), 36, (0, math.pi / 2, 0)); lathe([(0, .5), (1.6, .3), (2.2, 0)], "glow:#ffeaa0:1.0", (36.2, -1, 9.0), 36, (0, math.pi / 2, 0)); box((33.6, -1, 7), (2.2, 1.6, 1.6), "iron", .2)
    box((4, -1.8, -6.6), (66, 5, 1.7), "red", .4, seg=3); tube([(-29, -4.6, -6.0), (37, -4.6, -6.0)], .35, "brass")
    for i in range(7): tube([(37 + i * .55, -5.0 + i * .5, -6.4), (38.4 + i * .95, -5.6 + i * .5, -13.2)], .5, "red", 10)
    prism([(36.4, -6.6), (38.4, -6.6), (44.4, -13), (36.4, -13)], -4.0, 4, "red", bevel=.3); tube([(36.6, -5.6, -13.2), (44.6, -3.4, -13.2)], .7, "brass"); box((37.6, -2.6, -6.6), (2.4, 6, 2.2), "red", .4)
    # wheels
    for i, (x, r) in enumerate(((-22.5, 5.4), (-9.6, 5.4), (3.3, 5.4), (17, 3.5), (27, 3.5))):
        z = -13.4 + r
        with part(f"wheel{i}", (x, z)):
            ring((x, -4.0, z), r - .6, .75, "iron"); ring((x, -4.4, z), r - 1.5, .55, "red")
            for k in range(8 if r > 4 else 6): a = math.tau * k / (8 if r > 4 else 6); tube([(x, -4.2, z), (x + math.cos(a) * (r - 1.4), -4.2, z + math.sin(a) * (r - 1.4))], .4, "red", 8)
            ball((x, -4.8, z), 1.2, "brass", (1, .6, 1))
            if r > 4: ball((x + 2.2, -5.2, z), .7, "brass")
    with part("rod", (0, 0)): tube([(-20.3, -5.9, -8.0), (5.5, -5.9, -8.0)], .62, "steel", 12); [ball((x, -6.2, -8.0), .95, "brass", (1, .6, 1)) for x in (-20.3, -7.4, 5.5)]


def orrery(cut):
    k = .4
    # a drum of three rooms on a round foot, stars all round
    cut(lathe([(29.6, -6.2), (30.4, -5.4), (30.4, 5.2), (29.4, 6.2)], "navy", seg=120, size=(1, k, 1)))
    for z, r, t in ((-6.4, 30.2, .9), (6.4, 30.0, .8)): ring((0, 0, z), r, t, "brass", (0, 0, 0), size=(1, k, 1), seg=110)
    lathe([(29, -7), (31.5, -8.4), (34, -11.4), (34.4, -13), (0, -13)], "navy", (0, 0, 0), 110, size=(1, k, 1)); ring((0, 0, -12.6), 34.2, .8, "brass", (0, 0, 0), size=(1, k, 1), seg=110)
    def star(c, s, m="brass"): prism([(math.sin(math.tau * i / 10) * s * (1 if i % 2 == 0 else .42), math.cos(math.tau * i / 10) * s * (1 if i % 2 == 0 else .42)) for i in range(10)], -.3, .2, m, c, .08)
    for i in range(11): x = (i - 5) * 5.6; star((x, -math.sqrt(max(0, 1 - (x / 33) ** 2)) * 33 * k - .5, -10.0), 1.35 if i % 2 else .8)
    lathe([(24, 0), (22.6, 1.4), (22.2, 2)], "navy", (0, 0, 6.2), 100, size=(1, k, 1))
    cut(lathe([(20.4, 6.6), (21.2, 7.6), (21.2, 16.8), (20.2, 17.8)], "navy", seg=110, size=(1, k, 1)))
    for z, r in ((7.4, 21.2), (17.6, 20.6)): ring((0, 0, z), r, .75, "brass", (0, 0, 0), size=(1, k, 1), seg=100)
    y = lambda x, z: -math.sqrt(max(.03, 1 - min(.97, (x / (30.4 if z < 6.8 else 21.2)) ** 2))) * (30.4 if z < 6.8 else 21.2) * k - .3
    cut.frames(y, "brass", .6)
    lathe([(16, 0), (13, 2), (6, 3.6), (2.6, 5), (2.2, 6), (3, 7), (0, 7)], "brass", (0, 0, 17.8), 80, size=(1, k * 1.6, 1))
    # sun and planets
    c = (0, 0, 32.2)
    for r, t, u in ((14, .5, .32), (20.5, .5, -.26), (27, .55, .3)): ring(c, r, t, "brass", (math.pi / 2 - .98, u, 0), 14, 120)
    with part("sun", (0, 32.2)):
        ball(c, 6.4, "glow:#ffb224:.85")
        for i in range(12): a = math.tau * i / 12; prism([(-1.1, 0), (1.1, 0), (0, 3.6 if i % 2 else 2.4)], -.4, .4, "brass", (c[0] + math.sin(a) * 6.6, 0, c[2] + math.cos(a) * 6.6), .1, (0, a, 0))
    for i, (r, u, a, s, m, rg) in enumerate(((14, .32, 3.6, 2.2, "teal", 0), (20.5, -.26, 5.4, 2.9, "blue", 0), (20.5, -.26, 2.5, 2.0, "red", 0), (27, .3, 3.45, 3.6, "rose", 1), (27, .3, 6.1, 2.6, "yellow", 0))):
        p = Matrix.Rotation(u, 3, "Y") @ (Matrix.Rotation(-.98 + math.pi / 2, 3, "X") @ Vector((math.cos(a) * r, math.sin(a) * r, 0)))
        p = Euler((math.pi / 2 - .98, u, 0)).to_matrix() @ Vector((math.cos(a) * r, math.sin(a) * r, 0)) + Vector(c)
        with part(f"planet{i}", (p.x, p.z)):
            ball(p, s, m)
            if rg: ring(p, s * 1.7, .5, "brass", (.35, .3, 0), size=(1, 1, .4))


def tower(cut):
    st = "stone"; box_ = cut(prism([(-21, -7), (21, -7), (20, 24.6), (-20, 24.6)], -2.2, 6, "plaster", bevel=.3))
    R2 = random.Random(3)
    for s in (-1, 1):
        for i in range(16): w = 3.2 if i % 2 else 2.3; box((s * (20.6 - w / 2 + .3 - i * .06), -2.4, -6 + i * 1.94), (w, 1.6, 1.8), st, .35, wob=.1)
    for z in (-6.8, H - H / 2 + .2, 2 * H - H / 2 + .1): box((0, -2.6, z), (42.6, 1.8, 1.0), st, .25, wob=.06)
    for i in range(3): box((0, -2.6 - i * 1.2, -8.0 - i * 1.5), (46 + i * 4, 8 + i, 1.6), st, .35, wob=.08)
    box((0, -2.0, 25.4), (45, 6, 2.0), st, .4)
    for i in range(12): box(((i - 5.5) * 3.8, -4.2, 23.7), (1.6, 2, 1.8), st, .3)
    # belfry with the great face
    prism([(-13.5, 26), (13.5, 26), (13.5, 41), (-13.5, 41)], -1.8, 6, "plaster", bevel=.3)
    for s in (-1, 1):
        for i in range(7): w = 2.6 if i % 2 else 1.9; box((s * (13.6 - w / 2 + .3), -2.0, 27.6 + i * 1.98), (w, 1.4, 1.8), st, .3, wob=.08)
        lathe([(3.2, 0), (3.2, 7.4), (3.8, 8), (3.8, 9)], "plaster", (s * 18, -1, 26.2), 28); lathe([(4.6, 0), (3.6, 1.4), (1.6, 6), (.4, 9.4), (0, 9.8)], "tilegreen", (s * 18, -1, 35), 28); ball((s * 18, -1, 45), .8, "brass"); prism([(a * 1.0, b * 1.0) for a, b in ((-.9, 0), (.9, 0), (.9, 2.6), (0, 3.6), (-.9, 2.6))], -.3, .3, f"glow:{WARM}:1.5", (s * 18, -4.1, 28.6), .05)
    box((0, -1.4, 41.4), (30, 8, 1.6), st, .35); face((0, -2.6, 33.6), 6.2, hour=11, minute=50)
    # the green roof with its tiles
    n = 11; w_ = lambda u: 15.2 * (1 - u) ** 1.35 + .35; h_ = 42.0
    prism([(-w_(i / 20), h_ + i / 20 * 11.4) for i in range(21)] + [(w_(i / 20), h_ + i / 20 * 11.4) for i in range(20, -1, -1)], -1.0, 3, "tilegreen", bevel=.05)
    for i in range(n):
        u = (i + .3) / n; r0 = w_(u); cnt = max(2, round(r0 * 1.25)); lean = math.atan2(w_(u) - w_(u + .06), .06 * 11.4)
        for j in range(cnt + (i % 2)):
            x = ((j + .5 - .5 * (i % 2)) / cnt * 2 - 1) * r0; q = max(-1, min(1, x / r0)); box((x * .97, -1.7 - .09 * (n - i), h_ + u * 11.4 + .35), (2 * r0 / cnt * .98, .7, 1.75), "tilegreen", .3, (.22, -q * lean, R2.uniform(-.04, .04)), wob=.04)
    for s in (-1, 1): prism([(-1.7, 0), (1.7, 0), (1.7, 2.6), (0, 4.2), (-1.7, 2.6)], -1.4, 1, "plaster", (s * 6.2, -2.2, 43.4), .1); prism([(-.9, .5), (.9, .5), (.9, 2.3), (0, 3.2), (-.9, 2.3)], -1.7, -1.3, f"glow:{WARM}:1.5", (s * 6.2, -2.2, 43.4), .05)
    tube([(0, 0, 52.6), (0, 0, 55.4)], .35, "brass"); ball((0, 0, 53.4), .9, "brass")
    lib.KS[0] = .16; ivy([(-21, -4.2, -7), (-20.6, -3.8, 4), (-19.6, -3.6, 13), (-20.4, -3.6, 20)], 1.7, 1.0, "pink"); ivy([(21.4, -4.4, -7), (20.8, -4, 2), (20.2, -3.8, 8)], 1.7, 1.0, "yellow")
    for x in (-24.5, -19, 19.5, 25): bush((x, -6.4, -10.0), 2.6, "pink" if x < 0 else "yellow")


def make(k, how):
    lib.KS[0] = .16; PARTS.clear(); mat("leafwood", "#b06a34", second="#7e4a26", rough=.5, amount=.4, scale=1.4, bump=.2, coat=.2, edge="#eab878")
    c = Cut(k); globals()[k](c)
    if k not in ("tea", "orrery"): c.frames({"clock": -2.5, "radio": -2.7, "bertie": lambda x, z: -3.6 if z > 18 else -2.8, "musicbox": lambda x, z: -4.0 if z < 7 else -.9, "train": -3.2, "tower": -2.7}[k], "brass", .55, k != "tower")
    if how != "open": c.panes(how)
    if k == "clock" and how != "open":      # off the wall it hangs in a stand of its own
        for x in (-15, 15): lathe(soft([(1.5, 0), (1.9, 2), (1.1, 4), (1.3, 12), (1.0, 22), (1.6, 25), (1.2, 30)]), "darkwood", (x, 3.5, -29.4), 32)
        prism(rr(46, 2.6, 1.2, 6, (0, -30.4)), -3.4, 9, "darkwood", bevel=.5, seg=3); box((0, -3.6, -29.2), (43, .8, .7), "brass", .25)
    world("#e6eeff", "#e0b48a", .42); sun((.75, 0, -.55), 2.5, "#ffe4bd", .12)
    e = eye(k); area((e[0] - 40, -60, e[1] + 45), (e[0], 0, e[1]), 26000, (60, 40), "#fff4e0"); area((e[0] + 60, -30, e[1] + 10), (e[0], 0, e[1]), 12000, (30, 60), "#bcd8ff")
    for x, a in ((-30, .4), (25, .25)): area((e[0] + x, -70, e[1]), (e[0], 0, e[1]), 5000, (12, 70), "#ffffff")


def bounds(): return {k: dict(cells=[[round(q, 2) for q in c] for c in CELLS[k]], box=BOX[k], eye=[round(q, 3) for q in eye(k)]) for k in CELLS}


if __name__ == "__main__":
    k, how, out = sys.argv[1:4]; high = int(sys.argv[4]) if len(sys.argv) > 4 else 400; smp = int(sys.argv[5]) if len(sys.argv) > 5 else 16
    import time as T; t = T.time(); reset(); HAZE["on"] = 0; make(k, how); a, b, c, d = BOX[k]; e = eye(k)
    if k == "clock" and how != "open": c -= 6.4
    print(k, "built", round(T.time() - t, 1), flush=True)
    cam = dict(wide=b - a, high=d - c, px=high / (d - c), samples=smp, clear=True)
    def shot(path):     # from where the game looks, straight on
        shoot(path, eye=(e[0], -e[2], e[1]), **cam)
    if how == "open" and "--parts" in sys.argv:
        info = []; mine = {o for p in PARTS for o in p[2]}; rest = [o for o in bpy.context.scene.objects if o.type == "MESH" and o not in mine]
        for o in mine: o.visible_camera = o.visible_shadow = o.visible_diffuse = o.visible_glossy = False
        shot(out)
        for n, piv, os_ in PARTS:
            if not os_: continue
            for o in bpy.context.scene.objects:
                if o.type == "MESH": o.visible_camera = o.visible_shadow = o.visible_diffuse = o.visible_glossy = o in os_      # the light reaches all of it
            bpy.context.view_layer.update(); co = [o.matrix_world @ Vector(q) for o in os_ for q in o.bound_box]; f = [(e[0] + (q.x - e[0]) * e[2] / (e[2] + q.y), e[1] + (q.z - e[1]) * e[2] / (e[2] + q.y)) for q in co]
            m = 1.0; x0, x1, z0, z1 = min(q[0] for q in f) - m, max(q[0] for q in f) + m, min(q[1] for q in f) - m, max(q[1] for q in f) + m
            s = bpy.context.scene; shot_ = dict(cam); r = s.render; r.use_border = True; r.use_crop_to_border = True
            r.border_min_x = max(0, (x0 - a) / (b - a)); r.border_max_x = min(1, (x1 - a) / (b - a)); r.border_min_y = max(0, (z0 - c) / (d - c)); r.border_max_y = min(1, (z1 - c) / (d - c))
            shot(out.replace(".png", f"_{n}.png")); r.use_border = False
            info.append(dict(name=n, pivot=piv, box=[a + r.border_min_x * (b - a), a + r.border_max_x * (b - a), c + r.border_min_y * (d - c), c + r.border_max_y * (d - c)]))
        json.dump(info, open(out.replace(".png", ".json"), "w"))
    else: shot(out)
    print(k, how, "done", round(T.time() - t, 1), flush=True)
