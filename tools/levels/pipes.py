"""Pipes: trees of pipe grown from each source to its cups, then every piece is turned."""
import random
DIR = [(0, -1), (1, 0), (0, 1), (-1, 0)]
def spun(m, n): n %= 4; return ((m << n) | (m >> (4 - n))) & 15

def one(r, w, h, src, cups, bends, fixed_n=0, decoys=3):
    """src and cups: (cell x, y, side, colour)"""
    while True:
        mask = {}; own = {}; ok = True
        def add(c, d): mask[c] = mask.get(c, 0) | 1 << d
        for x, y, side, col in src: own[x, y] = col; add((x, y), side)
        for x, y, side, col in sorted(cups, key=lambda _: r.random()):
            goal = (x, y)
            if own.get(goal, col) != col: ok = False; break
            # a wandering way from the tree of that colour to the cup
            tree = [c for c in own if own[c] == col]
            if goal in own: add(goal, side); continue
            prev = {c: None for c in tree}; todo = [(0, c) for c in tree]
            while todo:
                todo.sort(key=lambda q: q[0]); d, c = todo.pop(0)
                if c == goal: break
                for k, (a, b) in enumerate(DIR):
                    q = (c[0] + a, c[1] + b)
                    if 0 <= q[0] < w and 0 <= q[1] < h and q not in prev and q not in own:
                        prev[q] = (c, k); todo.append((d + 1 + r.random() * bends, q))
            if goal not in prev: ok = False; break
            c = goal; add(goal, side)
            while prev[c]:
                p, k = prev[c]; add(p, k); add(c, (k + 2) % 4); own[c] = col; c = p
        if not ok: continue
        if any(bin(m).count("1") == 4 for m in mask.values()): continue
        if sum(bin(m).count("1") == 3 for m in mask.values()) < len(cups) - len(src): continue
        used = len(mask)
        if used < w * h * .6: continue
        empty = [(x, y) for x in range(w) for y in range(h) if (x, y) not in mask]
        for c in r.sample(empty, min(decoys, len(empty))): mask[c] = r.choice([3, 5, 7])
        real = [c for c in own]
        fixed = r.sample(real, fixed_n)
        full = [mask.get((x, y), 0) for y in range(h) for x in range(w)]
        start = [0 if (i % w, i // w) in fixed else r.choice([1, 2, 3]) for i in range(w * h)]
        start = [s if spun(m, s) != m or m == 0 or (i % w, i // w) in fixed else 1 for i, (m, s) in enumerate(zip(full, start))]
        n = lambda x, y: y * w + x
        return dict(w=w, h=h, mask=full, start=start, fixed=sorted(n(*c) for c in fixed),
                    src=[[n(x, y), s, c] for x, y, s, c in src], cups=[[n(x, y), s, c] for x, y, s, c in cups])

def make():
    r = random.Random(9)
    return {
        "5-2": [one(r, 4, 3, [(0, 1, 3, 0)], [(3, 0, 1, 0), (3, 2, 1, 0)], 3),
                one(r, 6, 4, [(0, 1, 3, 0)], [(5, 0, 1, 0), (5, 3, 1, 0), (2, 3, 2, 0)], 4),
                one(r, 7, 5, [(0, 2, 3, 0)], [(6, 0, 1, 0), (6, 2, 1, 0), (6, 4, 1, 0), (2, 4, 2, 0)], 4, 3)],
        "5-5": [one(r, 4, 4, [(0, 0, 3, 0), (0, 3, 3, 1)], [(3, 0, 1, 0), (3, 3, 1, 1)], 6, 0, 2),
                one(r, 6, 4, [(0, 0, 3, 0), (0, 3, 3, 1)], [(5, 0, 1, 0), (2, 0, 0, 0), (5, 3, 1, 1), (5, 2, 1, 1)], 6, 2, 2),
                one(r, 8, 5, [(0, 1, 3, 0), (0, 4, 3, 1)], [(7, 0, 1, 0), (7, 1, 1, 1), (7, 4, 1, 1), (4, 0, 0, 0), (4, 4, 2, 1)], 5, 4, 3)],
        "8-2": [one(r, 5, 4, [(0, 3, 3, 0)], [(4, 0, 1, 0), (0, 0, 0, 0)], 6),
                one(r, 7, 4, [(0, 3, 3, 0), (6, 3, 1, 1)], [(1, 0, 0, 0), (3, 0, 0, 0), (5, 0, 0, 1)], 6, 2),
                one(r, 9, 5, [(0, 4, 3, 0), (8, 4, 1, 1), (4, 4, 2, 2)], [(1, 0, 0, 0), (0, 1, 3, 0), (7, 0, 0, 1), (8, 1, 1, 1), (3, 0, 0, 2), (5, 0, 0, 2)], 4, 4)],
    }
