"""Light: mirrors are strewn about, the light is followed, and stars stand where it ends."""
import itertools, random
D = [(0, -1), (1, 0), (0, 1), (-1, 0)]

def trace(w, h, src, parts, turns, stars=()):
    """Where light ends at the edge: {(cell, dir): colour}; what each star gets; parts touched."""
    at = {(p[0], p[1]): i for i, p in enumerate(parts)}; ends = {}; got = {}; used = set(); path = {}; seen = set()
    todo = [((x, y), d, c) for x, y, d, c in src]; lamps = {(x, y) for x, y, _, _ in src}
    while todo:
        b = todo.pop()
        if b in seen: continue
        seen.add(b); p, d, c = b
        while True:
            q = (p[0] + D[d][0], p[1] + D[d][1])
            if not (0 <= q[0] < w and 0 <= q[1] < h):
                ends[p, d] = ends.get((p, d), 0) | c; break
            p = q
            if p in stars: got[p] = got.get(p, 0) | c; break
            if p in lamps: ends[p, -1] = c; break
            if p in at:
                i = at[p]; used.add(i); k = parts[i][2]
                b = ([1, 0, 3, 2] if turns[i] % 2 == 0 else [3, 2, 1, 0])[d]
                if k == "m": todo.append((p, b, c))
                if k == "h": todo += [(p, b, c), (p, d, c)]
                if k == "p": todo += [(p, e % 4, v) for e, v in ((d - 1, 1), (d, 2), (d + 1, 4)) if c & v]
                if k in "rgb" and c & "rg.b".index(k) + 1: todo.append((p, d, "rg.b".index(k) + 1))
                break
            path.setdefault(p, []).append((d, c))
    return ends, got, used, path

def one(r, w, h, src, kinds, stars_n, walls, wrong, colours=1):
    while True:
        cells = [(x, y) for x in range(w) for y in range(h) if all((x, y) != (s[0], s[1]) for s in src)]; r.shuffle(cells)
        parts = [[*cells[i], k, 0, 0] for i, k in enumerate(kinds)]
        sol = [r.randint(0, 1) for _ in parts]
        ends, _, used, path = trace(w, h, src, parts, sol)
        if len(used) < len(parts) - (len(parts) > 5): continue
        spots = [(p, c) for (p, d), c in ends.items() if d >= 0 and (p[0], p[1]) not in {(q[0], q[1]) for q in parts} and len(path.get(p, [])) == 1]
        if len(spots) != len(ends) or len(spots) != stars_n: continue
        if len({p for p, _ in spots}) != stars_n: continue
        if len({c for _, c in spots}) < colours: continue
        stars = {p: c for p, c in spots}
        if any(abs(p[0] - s[0]) + abs(p[1] - s[1]) < 2 for p in stars for s in src): continue
        turnable = [i for i, p in enumerate(parts) if p[2] in "mh"]
        wins = []
        for t in itertools.product((0, 1), repeat=len(turnable)):
            a = [0] * len(parts)
            for i, v in zip(turnable, t): a[i] = v
            if trace(w, h, src, parts, a, stars)[1] == stars: wins.append(a)
        if len(wins) != 1: continue
        sol = wins[0]; start = list(sol)
        for i in r.sample(turnable, min(wrong, len(turnable))): start[i] = 1 - start[i]
        free = [c for c in cells[len(parts):] if c not in path and c not in stars]
        r.shuffle(free)
        ps = [[p[0], p[1], p[2], s, 0] for p, s in zip(parts, start)] + [[*c, "w", 0, 1] for c in free[:walls]]
        return dict(w=w, h=h, src=src, parts=ps, stars=[[*p, c] for p, c in stars.items()], sol=sol + [0] * min(walls, len(free)))

def make():
    r = random.Random(17)
    return {
        "7-1": [one(r, 6, 4, [(0, 2, 1, 7)], "mm", 1, 3, 2), one(r, 7, 5, [(0, 2, 1, 7)], "mmhm", 2, 4, 3),
                one(r, 9, 6, [(0, 3, 1, 7)], "mmmhmhm", 3, 6, 5)],
        "7-3": [one(r, 7, 5, [(0, 2, 1, 7)], "pmm", 3, 3, 2, 3), one(r, 8, 6, [(0, 3, 1, 7)], "pmmmm", 3, 5, 3, 3),
                one(r, 10, 6, [(0, 3, 1, 7)], "pmmmhmm", 4, 6, 5, 3)],
        "8-5": [dict(one(r, *a), skin="faces") for a in ((7, 5, [(3, 2, 0, 7)], "hhh", 4, 3, 2), (8, 6, [(3, 3, 0, 7)], "mhmhh", 4, 4, 4),
                (10, 6, [(4, 3, 0, 7)], "mphmmmm", 4, 5, 6, 3))],
    }
