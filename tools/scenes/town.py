"""Brasswick: its houses, its tower, its harbour, its fair."""
from lib import *

FEET, LEDGE = -4.3, -2.62


def roof(w, d, h, c, tiles="tile", over=.35, t=.42):
    """Two slopes of single tiles; the ridge runs away from us (gable to the front)."""
    k = "tileshape"
    if k not in _meshes_(): 
        v, f = [], []; n = 7
        for i in range(n + 1):
            a = i / n; x = (a - .5); z = .10 * math.cos((a - .5) * math.pi); y0 = -.62 - .12 * math.cos((a - .5) * math.pi)
            v += [(x, y0, z), (x, .5, z), (x, y0, z - .09), (x, .5, z - .09)]
        for i in range(n):
            b = i * 4; f += [(b, b + 4, b + 5, b + 1), (b, b + 2, b + 6, b + 4), (b + 2, b + 3, b + 7, b + 6)]
        _meshes_()[k] = mesh(k, v, f)
    sl = math.hypot(w / 2 + over, h * (1 + 2 * over / w)); ang = math.atan2(h, w / 2)
    for s in (-1, 1):
        prism([(0, 0), (s * (w / 2 + over), -h * (1 + 2 * over / w)), (s * (w / 2 + over), -h * (1 + 2 * over / w) - .16), (0, -.16)], -d / 2 - over, d / 2 + over, "darkwood", (c[0], c[1], c[2] + h), .02)
        nr, nc = max(2, round(sl / t)), max(2, round((d + 2 * over) / t))
        for i in range(nr):
            u = (i + .45) / nr * sl
            for j in range(nc + 1):
                y = -d / 2 - over + (j + (.5 if i % 2 else 0)) * (d + 2 * over) / nc
                if y > d / 2 + over + .05: continue
                p = Vector((s * u * math.cos(ang), y, h - u * math.sin(ang) + .1)) + Vector(c)
                m = Matrix.Rotation(-s * -ang if False else s * ang, 4, "Y") @ Matrix.Rotation(s * math.pi / 2, 4, "Z")
                o = obj(_meshes_()[k], p, m.to_euler(), (t * 1.02, t * 1.3, t), m=tiles)
                o.rotation_euler.rotate_axis("Z", R.uniform(-.05, .05)); o.location.z += R.uniform(0, .03)
    tube([(c[0], c[1] - d / 2 - over, c[2] + h + .1), (c[0], c[1] + d / 2 + over, c[2] + h + .1)], .13, tiles, 12)


def roof_side(w, d, h, c, tiles="tile", over=.3, t=.42):
    """The ridge runs along x: we look at one long slope."""
    k = "tileshape"
    if k not in _meshes_(): roof(1, .5, .3, (0, 900, 0), tiles)
    sl = math.hypot(d / 2 + over, h); ang = math.atan2(h, d / 2 + over)
    prism([(-w / 2 - over, 0), (w / 2 + over, 0), (w / 2 + over, .16), (-w / 2 - over, .16)], 0, sl, "darkwood", (c[0], c[1] - d / 2 - over, c[2] - .26), .02, (ang, 0, 0))
    for sx in (-1, 1): prism([(-d / 2 - over, 0), (d / 2 + over, 0), (0, h)], -.1, .1, "plaster", (c[0] + sx * (w / 2), c[1], c[2]), .02, (0, 0, math.pi / 2))
    nr, nc = max(2, round(sl / t)), max(2, round((w + 2 * over) / t))
    for i in range(nr):
        u = (i + .55) / nr * sl
        for j in range(nc + 1):
            x = -w / 2 - over + (j + (.5 if i % 2 else 0)) * (w + 2 * over) / nc
            if x > w / 2 + over + .05: continue
            obj(_meshes_()[k], (c[0] + x, c[1] - d / 2 - over + u * math.cos(ang), c[2] + u * math.sin(ang) + .1 + R.uniform(0, .03)), (ang - .07, 0, R.uniform(-.05, .05)), (t * 1.02, t * 1.3, t), m=tiles)
    tube([(c[0] - w / 2 - over, c[1], c[2] + h + .12), (c[0] + w / 2 + over, c[1], c[2] + h + .12)], .14, tiles, 12)


def _meshes_():
    import lib; return lib._meshes


def arch(w, h, round_=1.0, n=12):
    """Outline of an opening with a round top, standing on z = 0."""
    r = w / 2; q = min(r * round_, h); return [(-r, 0), (r, 0)] + [(r * math.cos(math.pi * i / n), h - q + q * math.sin(math.pi * i / n)) for i in range(n + 1)]


def window(c, w, h, frame="cream", lit=None, shutters=None, box_=None, round_=0.0, sill="wood"):
    x, y, z = c; o = arch(w, h, round_) if round_ else [(-w / 2, 0), (w / 2, 0), (w / 2, h), (-w / 2, h)]
    prism([(a * 1.22, b * 1.11 - .02) for a, b in o], -.1, .06, frame, c, .03)
    prism(o, -.13, .0, lit or "glass", c, .01)
    box((x, y - .15, z + h / 2), (.07, .06, h), frame, .01); box((x, y - .15, z + h * .52), (w, .06, .07), frame, .01)
    box((x, y - .2, z - .08), (w * 1.42, .34, .12), sill, .03)
    if shutters:
        for s in (-1, 1):
            q = (x + s * w * .93, y - .1, z + h * .46); box(q, (w * .55, .09, h * 1.02), shutters, .025)
            for i in range(5): box((q[0], y - .16, z + h * (.12 + .17 * i)), (w * .42, .04, h * .1), shutters, .015, (.5, 0, 0))
    if box_:
        box((x, y - .4, z - .22), (w * 1.3, .36, .3), "terracotta", .05)
        for i in range(4):
            q = (x + (i - 1.5) * w * .34, y - .45, z + .02); puff(q, .24, "leaf", 60, .3); blooms((q[0], q[1] - .1, q[2] + .08), .27, box_, 9, .26)


def lantern(c, s=1.0, lit=True, arm=None):
    x, y, z = c
    if arm is not None:
        tube([(x + arm * s, y, z + .1 * s), (x + arm * .6 * s, y, z + .62 * s), (x, y, z + .7 * s), (x, y, z + .5 * s)], .035 * s, "iron", 8, smooth_line=6)
    lathe([(0, .5), (.05, .46), (.24, .3), (.25, .26), (.2, .26)], "iron", c, 6, size=(s, s, s))
    lathe([(.17, -.2), (.2, .26)], f"glow:{WARM}:3.2" if lit else "glass", c, 6, size=(s, s, s)); lathe([(0, -.3), (.12, -.28), (.19, -.2), (.17, -.2)], "iron", c, 6, size=(s, s, s))
    for i in range(6): a = math.tau * i / 6; tube([(x + .17 * s * math.cos(a), y + .17 * s * math.sin(a), z - .2 * s), (x + .2 * s * math.cos(a), y + .2 * s * math.sin(a), z + .26 * s)], .018 * s, "iron", 5)
    if lit: lamp((x, y - .5, z), 14 * s * s)


def post_lamp(c, h=3.4, lit=True):
    x, y, z = c; lathe([(.3, 0), (.3, .15), (.16, .3), (.1, .6), (.075, h * .5), (.1, h * .52), (.07, h * .55), (.06, h)], "iron", c, 16)
    lantern((x, y, z + h + .3), 1.35, lit)


def barrel(c, s=1.0):
    lathe([(0, .02), (.36, 0), (.45, .3), (.48, .55), (.45, .8), (.36, 1.1), (.33, 1.1), (.32, 1.02), (0, 1.02)], "woodup", c, 18, size=(s, s, s))
    for h, r in ((.22, .44), (.88, .44)): ring((c[0], c[1], c[2] + h * s), r * s, .03 * s, "iron", (0, 0, 0))


def pot(c, s=1.0, flower="pink"):
    lathe([(0, 0), (.26, 0), (.36, .5), (.42, .5), (.42, .62), (.34, .62), (.33, .52), (0, .5)], "terracotta", c, 28, size=(s, s, s)); bush((c[0], c[1], c[2] + .8 * s), .52 * s, flower)


def crate(c, s=1.0, rot=0.0, fill=None):
    p = bpy.data.objects.new("crate", None); bpy.context.scene.collection.objects.link(p); p.location = c; p.rotation_euler = (0, 0, rot)
    for i in range(3):
        for y in (-.5, .5): box((0, y * s, (.18 + .3 * i) * s), (1.05 * s, .07 * s, .26 * s), "wood", .02, parent=p)
        for x in (-.5, .5): box((x * s, 0, (.18 + .3 * i) * s), (.07 * s, 1.0 * s, .26 * s), "wood", .02, parent=p)
    for x in (-.5, .5):
        box((x * s, -.55 * s, .48 * s), (.14 * s, .06 * s, .98 * s), "darkwood", .02, parent=p)
    if fill:
        for i in range(12): ball((c[0] + R.uniform(-.38, .38) * s, c[1] + R.uniform(-.38, .38) * s, c[2] + (.88 + R.uniform(0, .1)) * s), .15 * s, fill)


def beams(x, y, z0, w, h, cross=True):
    for s in (-1, 1): box((x + s * w / 2, y, z0 + h / 2), (.2, .16, h), "darkwood", .03, wob=.012)
    for q in (0, h): box((x, y - .01, z0 + q), (w + .3, .2, .2), "darkwood", .03, wob=.012)
    if cross:
        for s in (-1, 1): box((x + s * w * .36, y, z0 + h * .5), (.15, .12, h * 1.04), "darkwood", .03, (0, s * .42, 0), wob=.012)


def chimney(c, h=1.1):
    box((c[0], c[1], c[2] + h / 2), (.6, .6, h), "stone", .05, wob=.03); box((c[0], c[1], c[2] + h), (.75, .75, .16), "stone", .04)
    for x in (-.15, .15): lathe([(.1, 0), (.12, .4), (.09, .42), (.08, .1)], "terracotta", (c[0] + x, c[1], c[2] + h + .06), 14)


def quoins(x, y, z0, h, side):
    n = int(h / .42)
    for i in range(n): box((x + side * (.02 if i % 2 else -.06), y - .03, z0 + .21 + i * .42), (.5 if i % 2 else .34, .2, .38), "stone", .05, wob=.02)


def house(x, y, w, h, z=FEET - .8, wall="plaster", tiles="tile", rh=None, d=3.0, lit=None, shut="teal", side=False, flower="pink", timber=False, door=None, rows=2, turn=0.0):
    rh = rh or w * .62; before = set(bpy.context.scene.objects)
    box((x, y + d / 2, z + h / 2), (w, d, h), wall, .06, wob=.03)
    for s in (-1, 1): quoins(x + s * (w / 2 - .12), y, z, h * (.55 if timber else 1), s)
    box((x, y - .04, z + .35), (w + .16, .3, .7), "stone", .05, wob=.02)
    if side: roof_side(w, d, rh * .8, (x, y + d / 2, z + h), tiles)
    else:
        prism([(-w / 2, 0), (w / 2, 0), (0, rh)], 0, d, wall, (x, y, z + h), .03); roof(w, d, rh, (x, y + d / 2, z + h), tiles)
        window((x, y, z + h + rh * .2), w * .16, w * .22, lit=lit, round_=1.0)
        for s in (-1, 1): box((x + s * (w / 4 + .16), y - .38, z + h + rh / 2 - .12), (math.hypot(w / 2, rh) + .62, .12, .22), "darkwood", .03, (0, s * math.atan2(rh, w / 2), 0))
    if timber: beams(x, y - .06, z + h * .52, w * .96, h * .46)
    n = 2 if w > 3 else 1
    for r in range(rows):
        for i in range(n):
            if r == 0 and door is not None and i == door: continue
            wx = x + ((i - .5) * w * .5 if n == 2 else 0)
            window((wx, y, z + h * (.24 + .44 * r)), w * .19, h * .2, lit=lit, shutters=shut if not timber or r == 0 else None, box_=flower if (r + i) % 2 or n == 1 else None)
    if door is not None:
        dx = x + (door - .5) * w * .5; doorway((dx, y, z), w * .27, h * .42, shut)
    chimney((x + w * .28 * R.choice([-1, 1]), y + d * .55, z + h + rh * .35), 1.2)
    if turn:
        e = bpy.data.objects.new("turn", None); bpy.context.scene.collection.objects.link(e); e.location = (x, y, 0); bpy.context.view_layer.update()
        for o in set(bpy.context.scene.objects) - before - {e}:
            if o.parent is None: o.parent = e; o.matrix_parent_inverse = e.matrix_world.inverted()
        e.rotation_euler = (0, 0, turn)


def doorway(c, w, h, m="teal"):
    prism([(a * 1.35, b * 1.12) for a, b in arch(w, h)], -.12, .1, "stone", c, .05); prism(arch(w, h), -.2, .0, m, c, .03)
    for i in range(-1, 2): box((c[0] + i * w * .27, c[1] - .205, c[2] + h * .3), (.035, .02, h * .55), "ink", 0)
    ball((c[0] + w * .33, c[1] - .28, c[2] + h * .45), .08, "brass"); prism([(a * .5, b * .3) for a, b in arch(w, h)], -.23, -.18, f"glow:{WARM}:0.8", (c[0], c[1], c[2] + h * .58), .02)
    box((c[0], c[1] - .45, c[2] + .1), (w * 1.6, .9, .2), "stone", .05)


def clocktower(c, s=1.0, hour=12, minute=0, lit=False):
    e = bpy.data.objects.new("tower", None); sc = bpy.context.scene; before = set(sc.objects); sc.collection.objects.link(e)
    lathe([(2.2, 0), (2.2, .5), (1.95, .8), (1.75, 1.2), (1.6, 8.2), (1.85, 8.5), (1.85, 8.8)], "plaster", (0, 0, 0), 8, (0, 0, math.pi / 8), smooth=False, bevel=.05)
    for z in (3.0, 5.6): lathe([(1.72, 0), (1.86, .05), (1.86, .25), (1.7, .3)], "stone", (0, 0, z), 8, (0, 0, math.pi / 8), smooth=False)
    for z in (1.6, 3.8, 6.2): window((0, -1.62, z), .55, 1.1, "stone", f"glow:{WARM}:1.2" if lit else None, round_=1.0)
    box((0, 0, 10.4), (3.5, 3.5, 3.3), "plaster", .08); 
    for x in (-1, 1): quoins(x * 1.65, -1.78, 8.8, 3.3, x)
    for z in (8.8, 12.05): box((0, 0, z), (3.95, 3.95, .3), "stone", .06)
    ring((0, -1.82, 10.45), 1.33, .15, "brass"); disc((0, -1.75, 10.45), 1.28, .06, "glow:#fff0c8:0.9" if lit else "white")
    for i in range(12): a = math.tau * i / 12; box((math.sin(a) * 1.06, -1.83, 10.45 + math.cos(a) * 1.06), (.07 if i % 3 else .12, .03, .22), "ink", .01, (0, a, 0))
    for L, a, w in ((.62, math.tau * (hour + minute / 60) / 12, .13), (.95, math.tau * minute / 60, .09)): box((math.sin(a) * L * .45, -1.87, 10.45 + math.cos(a) * L * .45), (w, .04, L), "ink", .02, (0, a, 0))
    ball((0, -1.9, 10.45), .1, "brass")
    for x in (-1.6, 1.6):
        for y in (-1.6, 1.6): lathe([(.24, 0), (.24, .9), (.34, .95), (0, 1.9)], "tilegreen", (x, y, 12.1), 12)
    lathe([(2.0, 0), (1.85, .35), (1.2, 1.7), (.7, 3.2), (.3, 5.0), (.1, 6.2)], "tilegreen", (0, 0, 12.2), 8, (0, 0, math.pi / 8), smooth=False, bevel=.05)
    ball((0, 0, 18.5), .26, "brass"); tube([(0, 0, 18.5), (0, 0, 19.9)], .06, "brass"); prism([(0, 0), (1.0, .22), (0, .5)], -.03, .03, "brass", (0, 0, 19.2), .01)
    bpy.context.view_layer.update()
    for o in set(sc.objects) - before - {e}:
        if o.parent is None: o.parent = e
    e.location = c; e.scale = (s, s, s); return e


def cobbles(x0, x1, y0, y1, z, size=.62, far=1.0):
    y = y0; i = 0
    while y < y1:
        s = size * (1 + (y - y0) / (y1 - y0) * far); x = x0 + (i % 2) * s * .5
        while x < x1:
            w = s * R.uniform(.86, 1.12)
            o = obj(_stone(R.randrange(6)), (x + w / 2, y + s * .4 + R.uniform(-.03, .03), z + R.uniform(-.03, .02)), (0, 0, R.uniform(-.12, .12)), (w * .95, s * .78, .3), m="cobble"); x += w
        y += s * .8; i += 1
    box(((x0 + x1) / 2, (y0 + y1) / 2, z - .16), (x1 - x0, y1 - y0, .3), "#8d7a66", 0)


def _stone(i):
    k = f"cob{i}"
    if k not in _meshes_():
        r = random.Random(i + 40); n = 14; v, f = [(0, 0, .5)], []
        rad = [.5 / max(abs(math.cos(math.tau * j / n)) ** 1, abs(math.sin(math.tau * j / n)) ** 1) ** .72 * r.uniform(.92, 1.03) for j in range(n)]
        for q, z in ((.55, .48), (.86, .36), (1.0, .05), (1.0, -.4)): v += [(math.cos(math.tau * j / n) * rad[j] * q, math.sin(math.tau * j / n) * rad[j] * q, z) for j in range(n)]
        f += [(0, 1 + j, 1 + (j + 1) % n) for j in range(n)]
        for a in range(3): f += [(1 + a * n + j, 1 + (a + 1) * n + j, 1 + (a + 1) * n + (j + 1) % n, 1 + a * n + (j + 1) % n) for j in range(n)]
        _meshes_()[k] = mesh(k, v, f)
    return _meshes_()[k]


def hill(c, r, m="grass", size=(1, .5, .5)):
    o = ball(c, r, m, size); d = o.modifiers.new("d", "DISPLACE"); t = bpy.data.textures.new("h", "CLOUDS"); t.noise_scale = .6; d.texture = t; d.strength = .16; return o


def sea(z=-7.0, y0=8, colour="#4fb3c4", deep="#2f86a8", rough=.12, wave=.5):
    o = box((0, 160, z - .5), (700, 330, 1), mat("sea", colour, second=deep, rough=rough, amount=.5, scale=.05, bump=wave, grain=(.6, 2.2, 1), coat=.4), 0); o.location.y = y0 + 165; return o


def bunting(a, b, dip=1.0, n=14, s=.7):
    a, b = Vector(a), Vector(b); line = [a.lerp(b, i / 30) - Vector((0, 0, dip * 4 * (i / 30) * (1 - i / 30))) for i in range(31)]; tube(line, .03, "rope", 6)
    for i in range(n):
        u = (i + .5) / n; p = a.lerp(b, u) - Vector((0, 0, dip * 4 * u * (1 - u)))
        q = [(-.42 * s, 0), (.42 * s, 0), (0, -1.05 * s)]
        prism(q, -.015, .015, ["red", "yellow", "teal", "cream", "blue"][i % 5], p, 0, (R.uniform(-.2, .2), R.uniform(-.08, .08), 0))


def boat(c, s=1.0, hull="red", turn=0.0, sail=True):
    e = bpy.data.objects.new("boat", None); sc = bpy.context.scene; before = set(sc.objects); sc.collection.objects.link(e)
    v, f = [], []; n = 13
    for i in range(n):
        t = i / (n - 1) * 2 - 1; w = .62 * (1 - abs(t) ** 2.6) + .02; k = .16 * t * t
        for q, z in ((1.0, .55 + k), (.8, .12 + k * .5), (.0, -.15 + k * .4)): v.append((t * 1.8, -w * q, z)); 
        for q, z in ((.8, .12 + k * .5), (1.0, .55 + k)): v.append((t * 1.8, w * q, z))
    for i in range(n - 1):
        for k in range(4): f.append((i * 5 + k, (i + 1) * 5 + k, (i + 1) * 5 + k + 1, i * 5 + k + 1))
    o = obj(mesh("hull", v, f), m=hull); q = o.modifiers.new("s", "SOLIDIFY"); q.thickness = .07
    tube([(v[i * 5][0], v[i * 5][1] - .02, v[i * 5][2] + .03) for i in range(n)], .05, "cream", 8)
    box((0, 0, .3), (2.6, .8, .06), "wood", .01)
    if sail:
        tube([(0, 0, .2), (0, 0, 4.0)], .06, "woodup", 10)
        for pts in ([(.12, .8), (1.65, .95), (.12, 3.8)], [(-.12, .9), (-1.3, 1.0), (-.12, 3.3)]): prism(pts, -.02, .02, "sail", bevel=0)
        prism([(0, 0), (.6, .16), (0, .34)], -.02, .02, "red", (0, 0, 3.95), 0)
    bpy.context.view_layer.update()
    for o in set(sc.objects) - before - {e}:
        if o.parent is None: o.parent = e
    e.location = c; e.scale = (s, s, s); e.rotation_euler = (R.uniform(-.03, .03), R.uniform(-.05, .05), turn)


def ledge(top="wood", front="darkwood", trim="brass", stone=False, wide=27.0):
    """What Kip stands on. From y = -2.05 to 0.85, its top at LEDGE."""
    if stone:
        x = -wide / 2
        while x < wide / 2:
            w = R.uniform(1.3, 2.1); box((x + w / 2, -.6, LEDGE - .16), (w - .05, 2.94, .32), "cobble", .07, wob=.015)
            x += w
        for r in range(4):
            x = -wide / 2 - (r % 2) * .6
            while x < wide / 2: w = R.uniform(.9, 1.6); box((x + w / 2, -.45, LEDGE - .62 - r * .62), (w - .06, 2.6, .56), "stone", .09, wob=.03); x += w
    else:
        for i in range(5): box((0, -1.78 + i * .58, LEDGE - .11 + R.uniform(-.008, .008)), (wide, .56, .22), top, .035)
        box((0, -.55, LEDGE - 2.2), (wide, 2.5, 3.9), front, .02); box((0, -2.02, LEDGE - .34), (wide, .16, .3), front, .04)
