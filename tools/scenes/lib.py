"""The model shop: materials and shapes for the scenes and machines of the game, made with Blender (pip install bpy).
Same measures as in the game: x to the right, z up, y away from us; the eye is at (0, -16.8, 0)."""
import bpy, math, random
from mathutils import Vector, Matrix, Euler, noise as mnoise

EYE = 16.8
R = random.Random(4)
HAZE = {"on": 0.0, "colour": (0.75, 0.86, 0.95), "from": 26.0, "to": 120.0, "most": 0.8}
_mats, _meshes = {}, {}
KS = [1.0]      # how fine the paint is: small for big things


def lin(h, a=1.0):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((v / 12.92) if v <= .04045 else ((v + .055) / 1.055) ** 2.4) for v in c) + (a,)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _mats.clear(); _meshes.clear(); LAYERS.clear(); R.seed(4)


# ---- paint ----
class Net:
    def __init__(s, m):
        m.use_nodes = True; s.m = m; s.t = m.node_tree; s.t.nodes.clear()
    def n(s, kind, **k):
        q = s.t.nodes.new(kind)
        for a, v in k.items():
            if a.startswith("i_"): q.inputs[int(a[2:]) if a[2:].isdigit() else a[2:].replace("_", " ")].default_value = v
            else: setattr(q, a, v)
        return q
    def l(s, a, b): s.t.links.new(a, b)


def mat(name, base, rough=0.5, metal=0.0, second=None, amount=0.35, scale=1.2, bump=0.15, kind="blotch", vary=0.0, glow=0.0, coat=0.0, sheen=0.0, trans=0.0, edge=None, grain=(1, 1, 1)):
    """One paint for everything: a colour, a second that comes through in blotches, planks, cobbles or tiles;
    worn bright edges; a little different on each object."""
    if name in _mats: return _mats[name]
    m = bpy.data.materials.new(name); N = Net(m); _mats[name] = m; scale = scale * KS[0]
    co = N.n("ShaderNodeTexCoord"); mp = N.n("ShaderNodeMapping"); mp.inputs["Scale"].default_value = grain
    N.l(co.outputs["Object"], mp.inputs["Vector"])
    rnd = N.n("ShaderNodeObjectInfo")
    off = N.n("ShaderNodeVectorMath", operation="ADD"); N.l(mp.outputs[0], off.inputs[0])
    big = N.n("ShaderNodeVectorMath", operation="SCALE"); N.l(rnd.outputs["Random"], big.inputs["Scale"]); big.inputs[0].default_value = (37, 19, 53)
    N.l(big.outputs[0], off.inputs[1])
    ns = N.n("ShaderNodeTexNoise"); ns.inputs["Scale"].default_value = scale; ns.inputs["Detail"].default_value = 5; ns.inputs["Roughness"].default_value = .62
    N.l(off.outputs[0], ns.inputs["Vector"])
    fine = N.n("ShaderNodeTexNoise"); fine.inputs["Scale"].default_value = scale * 7; fine.inputs["Detail"].default_value = 3
    N.l(off.outputs[0], fine.inputs["Vector"])
    ramp = N.n("ShaderNodeMapRange", interpolation_type="SMOOTHSTEP"); ramp.inputs[1].default_value = .62 - amount * .5; ramp.inputs[2].default_value = .78 - amount * .3
    N.l(ns.outputs[0], ramp.inputs[0])
    mix = N.n("ShaderNodeMix", data_type="RGBA"); mix.inputs[6].default_value = lin(base)
    mix.inputs[7].default_value = lin(second or base) if second else tuple(v * .6 for v in lin(base)[:3]) + (1,)
    N.l(ramp.outputs[0], mix.inputs[0]); col = mix.outputs[2]
    hsv = N.n("ShaderNodeHueSaturation")
    v = N.n("ShaderNodeMapRange"); v.inputs[3].default_value = 1 - vary; v.inputs[4].default_value = 1 + vary; N.l(rnd.outputs["Random"], v.inputs[0]); N.l(v.outputs[0], hsv.inputs["Value"])
    hv = N.n("ShaderNodeMapRange"); hv.inputs[3].default_value = .5 - vary * .07; hv.inputs[4].default_value = .5 + vary * .07
    fr = N.n("ShaderNodeMath", operation="FRACT"); mu = N.n("ShaderNodeMath", operation="MULTIPLY"); mu.inputs[1].default_value = 17.3
    N.l(rnd.outputs["Random"], mu.inputs[0]); N.l(mu.outputs[0], fr.inputs[0]); N.l(fr.outputs[0], hv.inputs[0]); N.l(hv.outputs[0], hsv.inputs["Hue"])
    N.l(col, hsv.inputs["Color"]); col = hsv.outputs[0]
    if edge:
        g = N.n("ShaderNodeNewGeometry"); er = N.n("ShaderNodeMapRange", interpolation_type="SMOOTHSTEP"); er.inputs[1].default_value = .52; er.inputs[2].default_value = .62
        N.l(g.outputs["Pointiness"], er.inputs[0]); e = N.n("ShaderNodeMix", data_type="RGBA"); e.inputs[7].default_value = lin(edge); N.l(col, e.inputs[6]); N.l(er.outputs[0], e.inputs[0]); col = e.outputs[2]
    b = N.n("ShaderNodeBsdfPrincipled"); N.l(col, b.inputs["Base Color"])
    b.inputs["Metallic"].default_value = metal
    rr = N.n("ShaderNodeMapRange"); rr.inputs[3].default_value = max(.03, rough - .12); rr.inputs[4].default_value = min(1, rough + .16); N.l(ns.outputs[0], rr.inputs[0]); N.l(rr.outputs[0], b.inputs["Roughness"])
    b.inputs["Coat Weight"].default_value = coat; b.inputs["Coat Roughness"].default_value = .12
    b.inputs["Sheen Weight"].default_value = sheen
    if trans: b.inputs["Subsurface Weight"].default_value = trans; b.inputs["Subsurface Radius"].default_value = (.5, .5, .2); b.inputs["Subsurface Scale"].default_value = .1
    if glow: N.l(col, b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = glow
    if bump:
        ad = N.n("ShaderNodeMath", operation="MULTIPLY_ADD"); ad.inputs[1].default_value = .4; N.l(fine.outputs[0], ad.inputs[0]); N.l(ns.outputs[0], ad.inputs[2])
        bp = N.n("ShaderNodeBump"); bp.inputs["Strength"].default_value = bump; bp.inputs["Distance"].default_value = .1 / KS[0]; N.l(ad.outputs[0], bp.inputs["Height"]); N.l(bp.outputs[0], b.inputs["Normal"])
    out = N.n("ShaderNodeOutputMaterial"); s = b.outputs[0]
    if HAZE["on"]:
        cd = N.n("ShaderNodeCameraData"); h = N.n("ShaderNodeMapRange"); h.inputs[1].default_value = HAZE["from"]; h.inputs[2].default_value = HAZE["to"]; h.inputs[4].default_value = HAZE["most"] * HAZE["on"]
        N.l(cd.outputs["View Distance"], h.inputs[0]); em = N.n("ShaderNodeEmission"); em.inputs[0].default_value = HAZE["colour"] + (1,)
        lp = N.n("ShaderNodeLightPath"); only = N.n("ShaderNodeMath", operation="MULTIPLY"); N.l(h.outputs[0], only.inputs[0]); N.l(lp.outputs["Is Camera Ray"], only.inputs[1])
        mx = N.n("ShaderNodeMixShader"); N.l(only.outputs[0], mx.inputs[0]); N.l(s, mx.inputs[1]); N.l(em.outputs[0], mx.inputs[2]); s = mx.outputs[0]
    N.l(s, out.inputs[0])
    return m


P = {   # the paint box
    "plaster": dict(base="#fbe8c2", second="#ecca98", rough=.85, amount=.16, scale=.7, bump=.35),
    "plaster2": dict(base="#f6c9a0", second="#dd9f78", rough=.85, amount=.16, scale=.7, bump=.35),
    "plaster3": dict(base="#cfe0d2", second="#a5c0b2", rough=.85, amount=.16, scale=.7, bump=.35),
    "plaster4": dict(base="#f5d98b", second="#dfb565", rough=.85, amount=.16, scale=.7, bump=.35),
    "plaster5": dict(base="#e9b7a8", second="#cf8f80", rough=.85, amount=.16, scale=.7, bump=.35),
    "stone": dict(base="#dcc6a2", second="#b99c7c", rough=.85, amount=.3, scale=1.4, bump=.4, vary=.13),
    "cobble": dict(base="#ead2aa", second="#cbac88", rough=.75, amount=.3, scale=1.5, bump=.3, vary=.15),
    "wood": dict(base="#a86a3a", second="#6f4022", rough=.55, amount=.45, scale=1.6, bump=.25, vary=.12, grain=(.25, 2.4, 2.4), coat=.15, edge="#d79a5e"),
    "woodup": dict(base="#94592f", second="#5f361d", rough=.6, amount=.45, scale=1.6, bump=.25, vary=.12, grain=(2.4, 2.4, .25), coat=.1, edge="#c88a52"),
    "darkwood": dict(base="#6b3f24", second="#432414", rough=.55, amount=.45, scale=1.6, bump=.25, vary=.1, grain=(.25, 2.4, 2.4), coat=.15, edge="#a26a3e"),
    "tile": dict(base="#ea7646", second="#c04f30", rough=.6, amount=.35, scale=1.5, bump=.2, vary=.17),
    "tileblue": dict(base="#4f93a0", second="#33697c", rough=.6, amount=.35, scale=1.5, bump=.25, vary=.2),
    "tilegreen": dict(base="#4aa386", second="#2f8070", rough=.6, amount=.35, scale=1.5, bump=.25, vary=.2),
    "teal": dict(base="#249a8f", second="#1a7a76", rough=.36, amount=.2, bump=.12, coat=.35, edge="#7fd0c0"),
    "red": dict(base="#d63b26", second="#b22c20", rough=.34, amount=.2, bump=.1, coat=.4, edge="#f08a63"),
    "blue": dict(base="#3f78b8", second="#285488", rough=.38, amount=.3, bump=.1, coat=.4, edge="#8dbce6"),
    "navy": dict(base="#2a3f8c", second="#1f2f6c", rough=.34, amount=.2, bump=.1, coat=.4, edge="#7a93d8"),
    "rose": dict(base="#e47c84", second="#cf626e", rough=.36, amount=.2, bump=.1, coat=.4, edge="#f9bdb2"),
    "cream": dict(base="#fdf0d2", second="#ead2a0", rough=.45, amount=.25, bump=.08, coat=.3),
    "white": dict(base="#fbf6ea", second="#e9dfc8", rough=.5, amount=.2, bump=.05),
    "copper": dict(base="#f08a55", second="#b8542c", rough=.24, metal=1., amount=.4, scale=.9, bump=.05, edge="#ffc79c"),
    "brass": dict(base="#f7bf4e", second="#b87c26", rough=.22, metal=1., amount=.35, scale=.9, bump=.05, edge="#ffe6a0"),
    "steel": dict(base="#aab4bc", second="#77808a", rough=.28, metal=1., amount=.35, scale=.9, bump=.05, edge="#e8eef2"),
    "iron": dict(base="#4a4b5a", second="#363644", rough=.36, metal=.7, amount=.2, bump=.12, edge="#8d8c9a"),
    "leaf": dict(base="#6aa843", second="#3f7a2e", rough=.55, amount=.5, scale=.8, bump=0, vary=.32, trans=.3),
    "leafdark": dict(base="#437f3b", second="#2b5a30", rough=.55, amount=.5, scale=.8, bump=0, vary=.3, trans=.3),
    "grass": dict(base="#93c35a", second="#6a9f42", rough=.9, amount=.5, scale=.4, bump=.4),
    "pink": dict(base="#f58aa5", second="#e0607f", rough=.6, amount=.4, bump=0, vary=.15, trans=.2),
    "yellow": dict(base="#ffcf3f", second="#f0a52a", rough=.6, amount=.4, bump=0, vary=.12, trans=.2),
    "purple": dict(base="#9a7be0", second="#7355b8", rough=.6, amount=.4, bump=0, vary=.15, trans=.2),
    "cloud": dict(base="#ffffff", second="#fff4e6", rough=1., amount=.2, bump=0, glow=.35),
    "velvet": dict(base="#a8203c", second="#8a1a34", rough=.9, amount=.2, bump=.1, sheen=.6),
    "cloth": dict(base="#f7e7c4", second="#e6cc9a", rough=.95, amount=.3, bump=.1, sheen=.2),
    "ink": dict(base="#2b1d1a", second="#1d1312", rough=.6, amount=.3, bump=0),
    "rope": dict(base="#c9a26a", second="#93703f", rough=.9, amount=.4, bump=.4),
    "terracotta": dict(base="#d07a4c", second="#a65936", rough=.8, amount=.3, bump=.2),
    "sail": dict(base="#fff3da", second="#f0dcb0", rough=.9, amount=.3, bump=.05, trans=.2),
    "winter": dict(base="#7fb8cf", second="#5a93b0", rough=.9, amount=.3, bump=.05),
}
WARM = "#ffc461"


def paint(n):
    if n in _mats: return _mats[n]
    if n.startswith("glow:"):
        _, c, s = n.split(":")
        return mat(n, c, glow=float(s), bump=0, amount=.1, rough=.6)
    if n.startswith("#"): return mat(n, n, rough=.45, amount=.25, bump=.08, coat=.3)
    return mat(n, **P[n])


# ---- shapes ----
def obj(mesh, at=(0, 0, 0), rot=(0, 0, 0), size=(1, 1, 1), m=None, bevel=0.0, seg=2, smooth=True, parent=None):
    o = bpy.data.objects.new(mesh.name, mesh); bpy.context.scene.collection.objects.link(o)
    o.location = at; o.rotation_euler = rot; o.scale = size
    if m and not mesh.materials: mesh.materials.append(paint(m) if isinstance(m, str) else m)
    elif m: o.material_slots[0].link = "OBJECT"; o.material_slots[0].material = paint(m) if isinstance(m, str) else m
    if smooth and not mesh.get("sm"): mesh.shade_smooth(); mesh["sm"] = 1
    if bevel:
        b = o.modifiers.new("b", "BEVEL"); b.width = bevel; b.segments = seg; b.limit_method = "ANGLE"; b.angle_limit = .6; b.harden_normals = True
    if parent: o.parent = parent
    return o


def mesh(name, v, f):
    m = bpy.data.meshes.new(name); m.from_pydata([tuple(q) for q in v], [], f); m.update(); return m


def box(c, s, m, bevel=.04, rot=(0, 0, 0), seg=2, wob=0.0, parent=None):
    x, y, z = (q / 2 for q in s)
    v = [(i * x, j * y, k * z) for i in (-1, 1) for j in (-1, 1) for k in (-1, 1)]
    if wob: v = [tuple(q + R.uniform(-wob, wob) for q in p) for p in v]
    f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    return obj(mesh("box", v, f), c, rot, m=m, bevel=min(bevel, min(s) * .45), seg=seg, parent=parent)


def prism(pts, y0, y1, m, at=(0, 0, 0), bevel=.04, rot=(0, 0, 0), seg=2, parent=None):
    """An outline (x, z), counter-clockwise, cut from y0 (front) to y1."""
    n = len(pts); a = sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n))
    if a < 0: pts = pts[::-1]
    v = [(x, y0, z) for x, z in pts] + [(x, y1, z) for x, z in pts]
    f = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
    return obj(mesh("prism", v, f), at, rot, m=m, bevel=bevel, seg=seg, parent=parent)


def soft(p, n=5):
    """The same line with its corners taken off."""
    out = []
    for i in range(len(p) - 1):
        a, b, c, d = p[max(i - 1, 0)], p[i], p[i + 1], p[min(i + 2, len(p) - 1)]
        for k in range(n): t = k / n; out.append(tuple(.5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t * t + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t ** 3) for j in (0, 1)))
    return out + [p[-1]]


def lathe(prof, m, at=(0, 0, 0), seg=48, rot=(0, 0, 0), size=(1, 1, 1), smooth=True, bevel=0.0, arc=1.0, parent=None):
    """Turned round z: a list of (radius, height)."""
    v, f, n = [], [], len(prof); full = arc >= 1.0; cols = seg if full else seg + 1
    for i in range(cols):
        a = math.tau * arc * i / seg
        v += [(max(r, 1e-4) * math.cos(a), max(r, 1e-4) * math.sin(a), h) for r, h in prof]
    up = sum((prof[k][0] + prof[k + 1][0]) * (prof[k + 1][1] - prof[k][1]) for k in range(n - 1)) >= 0
    for i in range(seg):
        j = (i + 1) % cols
        for k in range(n - 1):
            q = (i * n + k, j * n + k, j * n + k + 1, i * n + k + 1); f.append(q if up else q[::-1])
    o = obj(mesh("lathe", v, f), at, rot, size, m=m, bevel=bevel, parent=parent)
    if smooth:
        w = o.modifiers.new("w", "WELD"); w.merge_threshold = .0005
        e = o.modifiers.new("e", "EDGE_SPLIT"); e.split_angle = math.radians(38)
    return o


def ball(c, r, m, size=(1, 1, 1), parent=None, rot=(0, 0, 0)):
    k = "ball"
    if k not in _meshes:
        import bmesh
        me = bpy.data.meshes.new(k); b = bmesh.new(); bmesh.ops.create_icosphere(b, subdivisions=4, radius=1); b.to_mesh(me); b.free(); _meshes[k] = me
    me = _meshes[k].copy()
    return obj(me, c, rot, tuple(r * q for q in size), m=m, parent=parent)


def tube(line, r, m, sides=16, closed=False, radii=None, parent=None, smooth_line=0):
    pts = [Vector(p) for p in line]
    if smooth_line:
        q = []
        n = len(pts)
        for i in range(n if closed else n - 1):
            p0, p1, p2, p3 = (pts[(i + k) % n] if closed else pts[min(max(i + k, 0), n - 1)] for k in (-1, 0, 1, 2))
            for s in range(smooth_line):
                t = s / smooth_line; q.append(.5 * ((2 * p1) + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
        if not closed: q.append(pts[-1])
        if radii: radii = [radii[min(int(i / smooth_line), len(radii) - 1)] * (1 - (i % smooth_line) / smooth_line) + radii[min(int(i / smooth_line) + 1, len(radii) - 1)] * (i % smooth_line) / smooth_line for i in range(len(q))]
        pts = q
    n = len(pts); v, f = [], []; up = None
    for i, p in enumerate(pts):
        a = pts[(i - 1) % n] if closed or i else p; b = pts[(i + 1) % n] if closed or i < n - 1 else p
        d = (b - a).normalized()
        if up is None: up = d.orthogonal().normalized()
        up = (up - d * up.dot(d)).normalized(); s = d.cross(up)
        rr = r * (radii[i] if radii else 1)
        for k in range(sides):
            t = math.tau * k / sides; v.append(p + (up * math.cos(t) + s * math.sin(t)) * rr)
    for i in range(n if closed else n - 1):
        for k in range(sides):
            f.append((i * sides + k, i * sides + (k + 1) % sides, (i + 1) % n * sides + (k + 1) % sides, (i + 1) % n * sides + k))
    if not closed: f += [tuple(range(sides))[::-1], tuple(range((n - 1) * sides, n * sides))]
    return obj(mesh("tube", v, f), m=m, parent=parent)


def ring(c, big, small, m, rot=(math.pi / 2, 0, 0), sides=14, seg=56, parent=None, size=(1, 1, 1)):
    v, f = [], []
    for i in range(seg):
        a = math.tau * i / seg
        for k in range(sides):
            t = math.tau * k / sides; q = big + small * math.cos(t); v.append((q * math.cos(a), q * math.sin(a), small * math.sin(t)))
    for i in range(seg):
        for k in range(sides): f.append((i * sides + k, (i + 1) % seg * sides + k, (i + 1) % seg * sides + (k + 1) % sides, i * sides + (k + 1) % sides))
    return obj(mesh("ring", v, f), c, rot, size, m=m, parent=parent)


def disc(c, r, t, m, bevel=.05, seg=56, parent=None):
    """A coin facing us, its back at c."""
    return prism([(r * math.cos(math.tau * i / seg), r * math.sin(math.tau * i / seg)) for i in range(seg)], -t, 0, m, c, bevel, parent=parent)


def gear(c, r, t, m, teeth=12, hole=.3, spokes=5, turn=0.0, parent=None):
    pts = []
    for i in range(teeth):
        for u, q in ((-.27, .84), (-.17, 1), (.17, 1), (.27, .84)): a = math.tau * (i + u) / teeth + turn; pts.append((r * q * math.cos(a), r * q * math.sin(a)))
    n = len(pts); ri = r * .62; f = []
    v = [(x, -t, z) for x, z in pts] + [(x, 0, z) for x, z in pts]
    ins = [(ri * x / math.hypot(x, z), ri * z / math.hypot(x, z)) for x, z in pts]
    v += [(x, -t, z) for x, z in ins] + [(x, 0, z) for x, z in ins]
    for i in range(n):
        j = (i + 1) % n
        f += [(i, j, 2 * n + j, 2 * n + i), (n + j, n + i, 3 * n + i, 3 * n + j), (i, n + i, n + j, j), (2 * n + i, 2 * n + j, 3 * n + j, 3 * n + i)]
    o = obj(mesh("gear", v, f), c, m=m, bevel=r * .025, parent=parent)
    for i in range(spokes):
        a = math.tau * i / spokes + turn
        box((c[0] + math.cos(a) * ri * .55, c[1] - t * .5, c[2] + math.sin(a) * ri * .55), (ri * 1.1, t * .7, r * .15), m, r * .03, (0, -a, 0), parent=parent)
    lathe([(0, t * .75), (r * .24, t * .75), (r * .26, t * .6), (r * .26, -t * .75)], m, (c[0], c[1] - t * .5, c[2]), 28, (math.pi / 2, 0, 0), parent=parent)
    return o


# ---- green ----
def _clump(n, big, seed, shape="leaf"):
    k = f"clump{n}{big}{seed}{shape}"
    if k in _meshes: return _meshes[k]
    r = random.Random(seed); v, f = [], []
    for i in range(n):
        d = Vector((r.gauss(0, 1), r.gauss(0, 1), r.gauss(0, 1))).normalized(); p = d * (r.random() ** .33)
        nn = (d + Vector((r.uniform(-.6, .6), r.uniform(-.6, .6), r.uniform(-.2, .8)))).normalized(); u = nn.orthogonal().normalized(); u.rotate(Matrix.Rotation(r.uniform(0, 6.3), 3, nn)); w = nn.cross(u); s = big * r.uniform(.7, 1.25); b = len(v)
        if shape == "leaf":
            v += [p - u * s, p + w * s * .55 + nn * s * .15, p + u * s * 1.1 - nn * s * .25, p - w * s * .55 + nn * s * .15, p + nn * 0]; f += [(b, b + 4, b + 1), (b + 4, b + 2, b + 1), (b, b + 3, b + 4), (b + 4, b + 3, b + 2)]
        else:
            v.append(p + nn * s * .1)
            for i5 in range(10): a = math.tau * i5 / 10; q = s * (1 if i5 % 2 == 0 else .55); v.append(p + (u * math.cos(a) + w * math.sin(a)) * q + nn * s * .22)
            f += [(b, b + 1 + i5, b + 1 + (i5 + 1) % 10) for i5 in range(10)]
    m = mesh(k, v, f); _meshes[k] = m; return m


def puff(c, r, m="leaf", n=170, leaf=.2, size=(1, 1, 1)):
    return obj(_clump(n, leaf, R.randrange(5)), c, (R.uniform(0, 6), R.uniform(0, 6), R.uniform(0, 6)), tuple(r * q for q in size), m=m)


def blooms(c, r, m="pink", n=14, big=.2, size=(1, 1, 1)):
    return obj(_clump(n, big, R.randrange(5), "bloom"), c, (R.uniform(0, 6), R.uniform(0, 6), R.uniform(0, 6)), tuple(r * q for q in size), m=m)


def bush(c, r, flower=None, m="leaf"):
    for i in range(5):
        a = R.uniform(0, 6.3); q = (c[0] + math.cos(a) * r * .5, c[1] + math.sin(a) * r * .4, c[2] + R.uniform(-.1, .5) * r); puff(q, r * R.uniform(.5, .75), m if i % 3 else "leafdark", 150)
        if flower: blooms((q[0], q[1] - r * .12, q[2] + r * .1), r * .72, flower, 12, .17)


def ivy(line, wide=.35, thick=1.0, flower=None):
    pts = [Vector(p) for p in line]
    for a, b in zip(pts, pts[1:]):
        n = max(1, int((b - a).length / (wide * .55) * thick))
        for i in range(n):
            p = a.lerp(b, (i + R.random()) / n) + Vector((R.gauss(0, wide * .4), R.uniform(-.1, .02), R.gauss(0, wide * .4)))
            puff(p, wide * R.uniform(.6, 1.1), R.choice(["leaf", "leaf", "leafdark"]), 40, .32, (1, .5, 1))
            if flower and R.random() < .28: blooms(p + Vector((0, -wide * .3, 0)), wide * .7, flower, 5, .34)


def tree(c, h, m="leaf"):
    tube([c, (c[0] + .1 * h * .3, c[1], c[2] + h * .5)], h * .05, "darkwood", 10)
    for i in range(9):
        a = i * 2.4; q = h * .2 * (i / 9) ** .5; puff((c[0] + math.cos(a) * q, c[1] + math.sin(a) * q, c[2] + h * (.62 + .24 * (1 - i / 9))), h * R.uniform(.16, .23), m, 260, .13)


def cloud(c, w, seed=1, m="cloud"):
    r = random.Random(seed); k = f"cloud{seed}"
    if k not in _meshes:
        import bmesh
        b = bmesh.new()
        for i in range(17):
            x = r.uniform(-1, 1); s = (.34 * (1 - abs(x) ** 1.6) + .1) * r.uniform(.75, 1.15)
            t = bmesh.ops.create_icosphere(b, subdivisions=3, radius=s); bmesh.ops.translate(b, verts=t["verts"], vec=(x, r.uniform(-.15, .15), s * .55 + r.uniform(0, .15) * (1 - abs(x))))
        for q in b.verts:
            if q.co.z < 0: q.co.z *= .25
        me = bpy.data.meshes.new(k); b.to_mesh(me); b.free(); _meshes[k] = me
    o = obj(_meshes[k], c, size=(w, w, w), m=m)
    q = o.modifiers.new("r", "REMESH"); q.mode = "VOXEL"; q.voxel_size = .035; q.use_smooth_shade = True
    s = o.modifiers.new("s", "SMOOTH"); s.iterations = 6; s.factor = .5
    d = o.modifiers.new("d", "DISPLACE"); tx = bpy.data.textures.new("cl", "CLOUDS"); tx.noise_scale = .16; d.texture = tx; d.strength = .07
    return o


# ---- light and picture ----
def world(top, low, power=1.0, stars=False):
    w = bpy.data.worlds.new("w"); bpy.context.scene.world = w; w.use_nodes = True; t = w.node_tree; t.nodes.clear()
    c = t.nodes.new("ShaderNodeTexCoord"); s = t.nodes.new("ShaderNodeSeparateXYZ"); r = t.nodes.new("ShaderNodeValToRGB"); b = t.nodes.new("ShaderNodeBackground"); o = t.nodes.new("ShaderNodeOutputWorld")
    r.color_ramp.elements[0].position = .0; r.color_ramp.elements[0].color = lin(low); r.color_ramp.elements[1].position = .34; r.color_ramp.elements[1].color = lin(top)
    t.links.new(c.outputs["Generated"], s.inputs[0]); t.links.new(s.outputs["Z"], r.inputs[0]); t.links.new(r.outputs[0], b.inputs[0]); b.inputs[1].default_value = power; t.links.new(b.outputs[0], o.inputs[0])


def sun(rot, power, colour, soft=.06):
    l = bpy.data.lights.new("sun", "SUN"); l.energy = power; l.color = lin(colour)[:3]; l.angle = soft
    o = bpy.data.objects.new("sun", l); o.rotation_euler = rot; bpy.context.scene.collection.objects.link(o); return o


def lamp(c, power, colour=WARM, r=.3, seen=False):
    l = bpy.data.lights.new("lamp", "POINT"); l.energy = power; l.color = lin(colour)[:3]; l.shadow_soft_size = r
    o = bpy.data.objects.new("lamp", l); o.location = c; o.visible_camera = seen; bpy.context.scene.collection.objects.link(o); return o


def area(c, look, power, size, colour="#ffffff"):
    l = bpy.data.lights.new("area", "AREA"); l.energy = power; l.color = lin(colour)[:3]; l.shape = "RECTANGLE"; l.size, l.size_y = size
    o = bpy.data.objects.new("area", l); o.location = c; o.rotation_euler = (Vector(look) - Vector(c)).to_track_quat("-Z", "Y").to_euler(); o.visible_camera = False
    bpy.context.scene.collection.objects.link(o); return o


LAYERS = {}


class layer:
    """What is made inside belongs to a picture of its own."""
    def __init__(s, name): s.name = name
    def __enter__(s): s.before = set(bpy.context.scene.objects)
    def __exit__(s, *a): LAYERS.setdefault(s.name, []).extend(o for o in bpy.context.scene.objects if o not in s.before)


def show(name):
    mine = set(LAYERS.get(name, [])); named = {o for v in LAYERS.values() for o in v}
    for o in bpy.context.scene.objects:
        if o.type == "MESH": o.visible_camera = (o in mine) if name != "near" else (o not in named)


def shoot(path, wide=24.0, high=11.0, px=100, samples=48, eye=(0, -EYE, 0), clear=False, exposure=0.0, look="None"):
    """A picture of everything that is seen through a frame of wide x high at y = 0."""
    s = bpy.context.scene; c = bpy.data.cameras.new("c"); o = bpy.data.objects.new("c", c); s.collection.objects.link(o); s.camera = o
    o.location = eye; o.rotation_euler = (math.pi / 2, 0, 0); c.sensor_fit = "HORIZONTAL"; c.sensor_width = 36; c.lens = 36 * -eye[1] / wide; c.clip_end = 600
    s.render.engine = "CYCLES"; y = s.cycles; y.device = "CPU"; y.samples = samples; y.use_adaptive_sampling = True; y.adaptive_threshold = .06; y.use_denoising = True
    y.max_bounces = 4; y.diffuse_bounces = 2; y.glossy_bounces = 3; y.transmission_bounces = 4; y.caustics_reflective = False; y.caustics_refractive = False; y.sample_clamp_indirect = 4
    s.render.threads_mode = "AUTO"
    s.render.resolution_x = round(wide * px); s.render.resolution_y = round(high * px); s.render.resolution_percentage = 100; s.render.film_transparent = clear
    s.view_settings.view_transform = "Khronos PBR Neutral"; s.view_settings.look = look; s.view_settings.exposure = exposure
    s.render.image_settings.file_format = "PNG"; s.render.image_settings.color_mode = "RGBA" if clear else "RGB"; s.render.filepath = path
    bpy.ops.render.render(write_still=True)
