"""Gear trains: lays axles out so that the right gears mesh, and checks every other
way to fill them, so that no level can be won by accident or is impossible."""
import itertools
import math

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


def level(pegs, tray, sol, outs, power=0, turn=1):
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
    # the big one: two faces must run the other way, so they need a pair of gears each
    q1 = out(a, 20, 8, 48); q2 = out(q1, 8, 12, -8); f3 = out(q2, 12, 12, 8)
    m1 = out(a, 20, 12, -30); m2 = out(m1, 12, 16, -2); f4 = out(m2, 16, 12, -8)
    big = level([(*a, 20), (*p1, 0), (*f1, 12), (*p2, 0), (*f2, 12), (*q1, 0), (*q2, 0), (*f3, 12), (*m1, 0), (*m2, 0), (*f4, 12)],
                [one(8), one(12), one(12), one(12), one(16), one(16)], {1: 4, 3: 1, 5: 0, 6: 2, 8: 3, 9: 5},
                [dict(peg=2, what="face", dir=1), dict(peg=4, what="face", dir=1), dict(peg=7, what="face", dir=-1), dict(peg=10, what="face", dir=-1)])
    L["8-3"] = [small, mid, big]
    return L


if __name__ == "__main__":
    make()
