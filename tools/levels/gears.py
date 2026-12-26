"""Gear trains: lays axles out so that the right gears mesh, and checks every other
way to fill them, so that no level can be won by accident or is impossible."""
import itertools
import math
import random

T = 0.06


def r(n):
    return n * T


def out(p, a, b, deg):
    d = r(a + b)
    return (p[0] + d * math.cos(math.radians(deg)), p[1] + d * math.sin(math.radians(deg)))


def meet(p, d1, q, d2, side=1):
    dx, dy = q[0] - p[0], q[1] - p[1]
    d = math.hypot(dx, dy)
    a = (d1 * d1 - d2 * d2 + d * d) / (2 * d)
    h = math.sqrt(d1 * d1 - a * a)
    return (p[0] + a * dx / d - side * h * dy / d, p[1] + a * dy / d + side * h * dx / d)


def spins(pegs, fill, power, turn=1):
    """turns of each shaft, or None for a jam. fill: peg -> (front, back)"""
    live = {power: float(turn)}
    todo = [power]
    while todo:
        a = todo.pop()
        for b in fill:
            if b == a:
                continue
            for l in (0, 1):
                ta, tb = fill[a][l], fill[b][l]
                if ta <= 0 or tb <= 0 or abs(math.dist(pegs[a][:2], pegs[b][:2]) - r(ta + tb)) > 0.09:
                    continue
                s = -live[a] * ta / tb
                if b not in live:
                    live[b] = s
                    todo.append(b)
                elif abs(live[b] - s) > 0.01:
                    return None
    return live


def fits(pegs, fill, i, g):
    for j in range(len(pegs)):
        if j == i:
            continue
        d = math.dist(pegs[i][:2], pegs[j][:2])
        for l in (0, 1):
            if g[l] <= 0:
                continue
            if j in fill and fill[j][l] > 0 and d < r(g[l] + fill[j][l]) - 0.09:
                return False
            if d < r(g[l]) + 0.12:
                return False
    return True


def good(live, outs):
    if live is None:
        return False
    for o in outs:
        s = live.get(o["peg"])
        if s is None or ("dir" in o and s * o["dir"] < 0) or ("speed" in o and abs(abs(s) - o["speed"]) > 0.02):
            return False
    return True


def level(pegs, tray, sol, outs, power=0, turn=1, only=False):
    """pegs: (x, y, front, back) with 0 for empty; tray: [front, back]; sol: peg -> tray index"""
    pegs = [(round(p[0], 3), round(p[1], 3), *(list(p[2:]) + [0, 0])[:2]) for p in pegs]
    fixed = {i: (p[2], p[3]) for i, p in enumerate(pegs) if p[2] or p[3]}
    empty = [i for i in range(len(pegs)) if i not in fixed]
    fill = dict(fixed)
    for i, k in sol.items():
        assert fits(pegs, fill, i, tray[k]), ("does not fit", i, tray[k])
        fill[i] = tuple(tray[k])
    assert good(spins(pegs, fill, power, turn), outs), ("not solved", spins(pegs, fill, power, turn))
    assert not good(spins(pegs, fixed, power, turn), outs), "already solved"
    wins, tries = set(), 0

    def fillup(k, fill, used):
        nonlocal tries
        tries += 1
        if good(spins(pegs, fill, power, turn), outs):
            wins.add(tuple(sorted((i, tuple(fill[i])) for i in empty if i in fill)))
        if k == len(empty):
            return
        fillup(k + 1, fill, used)
        for j, g in enumerate(tray):
            if j not in used and fits(pegs, fill, empty[k], g):
                f = dict(fill)
                f[empty[k]] = tuple(g)
                fillup(k + 1, f, used | {j})

    fillup(0, fixed, frozenset())
    assert not only or len(wins) == 1, "more than one way"
    small = min(len(w) for w in wins)
    print("   gears: axles %d, tray %d, ways to win %d, fewest gears %d (ours %d)" % (len(empty), len(tray), len(wins), small, len(sol)))
    xs = [(p[0] - r(max(p[2], p[3], 8)), p[0] + r(max(p[2], p[3], 8)), p[1] - r(max(p[2], p[3], 8)), p[1] + r(max(p[2], p[3], 8))) for p in pegs]
    box = (min(x[0] for x in xs), max(x[1] for x in xs), min(x[2] for x in xs), max(x[3] for x in xs))
    # move the lot to the middle of the board
    dx, dy = -(box[0] + box[1]) / 2, 0.95 - (box[2] + box[3]) / 2
    if box[1] - box[0] > 11.2 or box[3] - box[2] > 5.3:
        print("   !! too big", [round(b, 2) for b in box])
    pegs = [[round(p[0] + dx, 3), round(p[1] + dy, 3), p[2], p[3]] for p in pegs]
    return dict(pegs=pegs, tray=[list(g) for g in tray], sol={str(k): v for k, v in sol.items()}, out=outs, power=power, turn=turn)


def one(n):
    return [n, 0]


def wide(l):
    """Too big for the board, too crowded, or two gears that nearly catch."""
    fill = {i: p[2] for i, p in enumerate(l["pegs"]) if p[2]}
    fill.update({int(k): l["tray"][v][0] for k, v in l["sol"].items()})
    if any(.01 < math.dist(l["pegs"][a][:2], l["pegs"][b][:2]) - r(fill[a] + fill[b]) < .16 for a in fill for b in fill if a < b): return True
    faces = [l["pegs"][o["peg"]] for o in l["out"]]
    if any(math.dist(a[:2], b[:2]) < 1.7 for a in faces for b in faces if a is not b): return True
    if any(math.dist(a[:2], b[:2]) < 1.0 for a in faces for b in l["pegs"] if a is not b): return True
    x = [p[0] for p in l["pegs"]]; y = [p[1] for p in l["pegs"]]
    return max(x) - min(x) > 8.6 or max(y) - min(y) > 3.4 or min(math.dist(a[:2], b[:2]) for a in l["pegs"] for b in l["pegs"] if a is not b) < .95


def some(make_one):
    """Tries until a random train of gears works and fits the board."""
    while True:
        try:
            l = make_one()
        except (AssertionError, ValueError):
            continue
        if not wide(l): return l


def cathedral(r):
    """All four faces the same way round: one gear between is right, two would turn it back."""
    faces = [dict(peg=q, what="face", dir=1) for q in (2, 4, 6, 8)]
    def go():
        a = (0, 0); pegs = [(*a, 20)]; t = r.choice([[16, 12, 12, 16], [16, 12, 16, 8], [12, 16, 8, 16]])
        for k, (lo, hi) in enumerate(((140, 160), (200, 225), (25, 45), (-50, -25))):
            p = out(a, 20, t[k], r.uniform(lo, hi)); f = out(p, t[k], 12, r.uniform(150, 210) if k < 2 else r.uniform(-30, 30))
            pegs += [(*p, 0), (*f, 12)]
        # the wrong road: two small gears to one of the faces at the right
        f = pegs[r.choice([6, 8])]; p = out(a, 20, 8, r.uniform(-20, 20)); q = meet(p, r_(8 + 12), f, r_(12 + 12), r.choice([-1, 1]))
        pegs += [(*p, 0), (*q, 0)]
        tray = sorted(t) + [8, 12]
        sol = {}
        for k in range(4): sol[1 + 2 * k] = next(i for i, g in enumerate(tray) if g == t[k] and i not in sol.values())
        order = list(range(6)); r.shuffle(order)
        return level(pegs, [one(tray[i]) for i in order], {k: order.index(v) for k, v in sol.items()}, faces)
    return some(go)


def chain(r, teeth, holes, extra, whats):
    """Gears in a winding row, some of them missing."""
    def go():
        t = [r.choice(x) for x in teeth]; at = [(0, 0)]; pegs = [(0, 0, t[0])]
        for i in range(1, len(t)):
            at.append(out(at[-1], t[i - 1], t[i], r.uniform(-50, 50))); pegs.append((*at[-1], 0 if i in holes else t[i]))
        tray = [t[i] for i in holes] + r.sample([g for g in (8, 12, 16, 20) if g not in [t[i] for i in holes]], extra)
        order = list(range(len(tray))); r.shuffle(order)
        return level(pegs, [one(tray[i]) for i in order], {h: order.index(k) for k, h in enumerate(holes)}, [dict(peg=len(t) - 1, what=whats)])
    return some(go)


r_ = r


def tree(r, links, teeth, holes, outs, decoys, turn=1):
    """Shafts that hang on one another: links[i] = (shaft before, layer, from angle, to angle). teeth[i] is a list of
    (front, back) to choose from. The missing gears can be put back in one way only, and nothing nearly catches."""
    def go():
        t = [r.choice(x) for x in teeth]; at = [(0, 0)]; joined = set()
        for i, (b, l, lo, hi) in enumerate(links, 1):
            assert t[b][l] and t[i][l]
            at.append(out(at[b], t[b][l], t[i][l], r.uniform(lo, hi))); joined.add((b, i, l))
        n = len(at); live = {0: float(turn)}
        for i, (b, l, *_) in enumerate(links, 1): live[i] = -live[b] * t[b][l] / t[i][l]
        for a in range(n):
            for b in range(a + 1, n):
                d = math.dist(at[a], at[b]); assert d > 1.0
                for l in (0, 1):
                    if t[a][l] and t[b][l] and (a, b, l) not in joined: assert d > r_(t[a][l] + t[b][l]) + .16
                    for g in (t[a][l], t[b][l]): assert not g or d > r_(g) + .2
        big = [r_(max(g)) for g in t]
        assert max(p[0] + g for p, g in zip(at, big)) - min(p[0] - g for p, g in zip(at, big)) < 10.4
        assert max(p[1] + g for p, g in zip(at, big)) - min(p[1] - g for p, g in zip(at, big)) < 4.1
        o = []
        for q, what, *wish in outs:
            d = dict(peg=q, what=what)
            if "speed" in wish:
                d["speed"] = round(abs(live[q]), 4); assert .08 <= d["speed"] <= 1.6 and abs(d["speed"] - 1) > .2
            if "dir" in wish: d["dir"] = 1 if live[q] > 0 else -1
            o.append(d)
        speeds = [d["speed"] for d in o if "speed" in d]
        assert len(speeds) < 2 or max(speeds) > 1.9 * min(speeds)       # one sees which is the slow one
        for a in o:
            for b in o:
                if a is not b: assert math.dist(at[a["peg"]], at[b["peg"]]) > 2.2
        gone = [t[i] for i in holes]; more = [g for g in decoys if g not in gone]; assert len(set(gone)) == len(gone)
        tray = gone + r.sample(more, min(len(more), max(1, 5 - len(gone)) if len(gone) > 1 else 2))
        order = list(range(len(tray))); r.shuffle(order)
        return level([(*p, *((0, 0) if i in holes else g)) for i, (p, g) in enumerate(zip(at, t))], [list(tray[i]) for i in order],
                     {h: order.index(k) for k, h in enumerate(holes)}, o, turn=turn, only=True)
    while True:
        try: return go()
        except (AssertionError, ValueError, ZeroDivisionError): pass


F = [(8, 0), (12, 0), (16, 0), (20, 0)]
B = [(0, 8), (0, 12), (0, 16), (0, 20)]
TWO = [(a, b) for a in (8, 12, 16, 20) for b in (8, 12, 16, 20) if a != b]
SLOW = [(a, b) for a, b in TWO if a > b]


def fans(r):
    """Two gears on one axle turn fast into slow; then a train of them, and a fast fan beside a slow one."""
    return [[tree(r, [(0, 0, -10, 25), (1, 1, -35, 10)], [F[:2], SLOW, B[1:]], [1], [(2, "fan", "speed")], TWO),
             tree(r, [(0, 0, 10, 40), (1, 0, -40, -10), (2, 1, 0, 30)], [F[:2], F[:3], SLOW, B[1:]], [3], [(3, "fan", "speed")], B)],
            [tree(r, [(0, 0, 0, 30), (1, 1, -40, -5), (2, 1, 5, 40)], [F[:2], SLOW, B, B], [1, 2], [(3, "fan", "speed")], SLOW + B),
             tree(r, [(0, 0, 100, 160), (0, 0, -10, 30), (2, 1, -30, 20)], [F[1:3], F[:3], SLOW, B[1:]], [1, 2], [(1, "star", "dir"), (3, "fan", "speed")], TWO[:6] + F)],
            [tree(r, [(0, 0, 10, 40), (1, 1, -40, 0), (2, 0, 0, 40)], [F[:2], SLOW, [(b, a) for a, b in SLOW], F[1:]], [1, 2, 3], [(3, "fan", "speed")], TWO + F),
             tree(r, [(0, 0, 10, 40), (1, 1, -60, -20), (1, 1, 20, 60), (2, 1, -10, 20)], [F[:2], SLOW, B, B, B], [1, 2, 3], [(3, "fan", "speed"), (4, "fan", "speed")], SLOW + B)]]


def hands(r):
    """The long hand and the short hand: one quick and one slow, or each its own way round."""
    return [tree(r, [(0, 0, 0, 40), (1, 0, 10, 50), (1, 1, -60, -20), (3, 1, -20, 30)], [F[1:3], SLOW, F[:3], B, B[1:]], [1, 3, 4], [(2, "hands", "speed"), (4, "hand", "speed")], SLOW + B),
            tree(r, [(0, 0, 20, 60), (1, 0, -10, 40), (0, 0, -60, -20), (3, 0, -20, 30), (4, 0, -10, 40)], [F[1:3], F, F[1:3], F, F, F[1:3]], [1, 3, 4], [(2, "hands", "dir"), (5, "hand", "dir")], F)]


def faces(r):
    """Clock faces that must all go the same way round."""
    A = [(12, 0)]; big = [(20, 0)]; same = lambda *k: [(q, "face", "dir") for q in k]
    def ok(l): return len({o["dir"] for o in l["out"]}) == 1
    def tries(f):
        while True:
            l = f()
            if ok(l): return l
    return [[tree(r, [(0, 0, 130, 220), (1, 0, 160, 215), (0, 0, -40, 50), (3, 0, -30, 30)], [[(16, 0)], F[:3], A, F[:3], A], [1, 3], same(2, 4), F, -1),
             tree(r, [(0, 0, 130, 220), (1, 0, 160, 215), (0, 0, 10, 60), (3, 0, 0, 30), (0, 0, -60, -10), (5, 0, -30, 0)], [big, F[:3], A, F[:3], A, F[:3], A], [1, 5], same(2, 4, 6), F)],
            [tree(r, [(0, 0, 130, 160), (1, 0, 160, 215), (0, 0, 200, 230), (3, 0, 150, 200), (0, 0, 15, 60), (5, 0, -20, 30), (0, 0, -60, -20), (7, 0, 0, 40)],
                  [big, F[:3], A, F[:3], A, F[:3], A, F[:3], A], [1, 5, 7], same(2, 4, 6, 8), F, s) for s in (-1, 1)]]


def more():
    r = random.Random(6); A = (8, 12, 16); B = (12, 16, 20)
    return {"2-3": fans(random.Random(5)),
            "1-1": [[chain(r, [B, A, B], [1], 1, "star") for _ in "ab"], [chain(r, [A[1:], B, A, B, B], [1, 3], 1, "star") for _ in "ab"],
                    [chain(r, [A[1:], B, A, A, B, B], [1, 2, 4], 1, "star") for _ in "ab"]],
            "1-5": [[chain(r, [A[1:], A, A, B], [1, 2], 1, "hands") for _ in "ab"], [chain(r, [A[1:], B, A, B, A, B], [1, 2, 4], 1, "hands") for _ in "ab"], hands(random.Random(2))],
            "8-3": [*faces(random.Random(4)), [cathedral(r) for _ in "ab"]]}


def make():
    L = {}
    # ---- the Gear Gallery: a gap, two gaps, then two roads of which one turns the wrong way
    a = (0, 0)
    b = out(a, 16, 12, 12)
    c = out(b, 12, 16, -12)
    small = level([(*a, 16), (*b, 0), (*c, 16)], [one(8), one(12)], {1: 1}, [dict(peg=2, what="star")])
    a = (0, 0); b = out(a, 12, 16, 25); c = out(b, 16, 8, -25); d = out(c, 8, 12, 30); e = out(d, 12, 20, -15)
    mid = level([(*a, 12), (*b, 0), (*c, 8), (*d, 0), (*e, 20)], [one(8), one(16), one(12), one(20)], {1: 1, 3: 2}, [dict(peg=4, what="star")])
    # driver and star are joined by one big gear above, or by two small ones below
    a = (0, 0); o = (4.0, 0)
    up = meet(a, r(12 + 20), o, r(20 + 16), 1)
    p = out(a, 12, 12, -48)
    q = meet(p, r(12 + 16), o, r(16 + 16), -1)
    big = level([(*a, 12), (*o, 16), (*up, 0), (*p, 0), (*q, 0)], [one(20), one(12), one(16), one(8)], {3: 1, 4: 2}, [dict(peg=1, what="star", dir=-1)])
    L["1-1"] = [small, mid, big]
    # ---- the Hands Room: two hands on one train; the big one asks each hand its own way round
    a = (0, 0); b = out(a, 12, 12, 30); c = out(b, 12, 8, -20); d = out(c, 8, 16, 15)
    small = level([(*a, 12), (*b, 0), (*c, 0), (*d, 16)], [one(8), one(12), one(16)], {1: 1, 2: 0}, [dict(peg=3, what="hands")])
    a = (0, 0); b = out(a, 12, 20, 0); c = out(b, 20, 8, 48); d = out(c, 8, 16, 10); e = out(b, 20, 12, -38); f = out(e, 12, 12, 8)
    mid = level([(*a, 12), (*b, 0), (*c, 0), (*d, 16), (*e, 0), (*f, 12)], [one(8), one(20), one(12), one(16)], {1: 1, 2: 0, 4: 2},
                [dict(peg=3, what="hands"), dict(peg=5, what="hand")])
    a = (0, 0); b = out(a, 12, 16, 20); c = out(b, 16, 12, -8); d = out(c, 12, 8, 52); e = out(d, 8, 12, 5)
    f = out(c, 12, 16, -50); g = out(f, 16, 8, 25); h = out(g, 8, 12, -5)
    alt = meet(c, r(12 + 24), e, r(24 + 12), -1)
    big = level([(*a, 12), (*b, 0), (*c, 12), (*d, 0), (*e, 12), (*f, 0), (*g, 0), (*h, 12)],
                [one(16), one(8), one(16), one(8), one(12), one(12)], {1: 0, 3: 1, 5: 2, 6: 3},
                [dict(peg=4, what="hands", dir=1), dict(peg=7, what="hand", dir=-1)])
    L["1-5"] = [small, mid, big]
    # ---- the Governor's Fan: two gears on one axle make fast into slow
    a = (0, 0); b = out(a, 12, 12, 10); c = out(b, 8, 16, -10)
    small = level([(*a, 12), (*b, 12, 8), (*c, 0)], [[0, 8], [0, 16]], {2: 1}, [dict(peg=2, what="fan", speed=0.5)])
    mid = level([(*a, 12), (*b, 0), (*c, 0)], [[12, 16], [12, 8], [12, 12], [0, 16], [0, 8], [0, 12]], {1: 1, 2: 3}, [dict(peg=2, what="fan", speed=0.5)])
    b = out(a, 8, 16, 20); c = out(b, 8, 20, -25); d = out(c, 8, 16, 25)
    big = level([(*a, 8), (*b, 0), (*c, 0), (*d, 16)], [[8, 20], [16, 12], [16, 8], [12, 16], [8, 16]], {1: 2, 2: 0}, [dict(peg=3, what="fan", speed=0.1)])
    L["2-3"] = [small, mid, big]
    # ---- the Gear Cathedral: every face the same way round
    a = (0, 0)
    l = out(a, 16, 12, 160); l2 = out(l, 12, 12, 185); e = out(a, 16, 8, 20); e2 = out(e, 8, 12, -5)
    small = level([(*a, 16), (*l, 0), (*l2, 12), (*e, 0), (*e2, 12)], [one(12), one(8), one(16)], {1: 0, 3: 1}, [dict(peg=2, what="face"), dict(peg=4, what="face")])
    p1 = out(a, 20, 16, 148); f1 = out(p1, 16, 12, 185)
    p2 = out(a, 20, 12, 214); f2 = out(p2, 12, 12, 178)
    p3 = out(a, 20, 8, 40); f3 = out(p3, 8, 12, 5)
    p4 = out(a, 20, 20, -32); f4 = out(p4, 20, 12, 15)
    faces = lambda *k: [dict(peg=q, what="face") for q in k]
    mid = level([(*a, 20), (*p1, 0), (*f1, 12), (*p2, 0), (*f2, 12), (*p3, 0), (*f3, 12), (*p4, 0), (*f4, 12)],
                [one(8), one(12), one(16), one(20)], {1: 2, 3: 1, 5: 0, 7: 3}, faces(2, 4, 6, 8))
    big = cathedral(random.Random(3))
    L["8-3"] = [small, mid, big]
    return L


if __name__ == "__main__":
    make()
