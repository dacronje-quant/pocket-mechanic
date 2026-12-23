"""Trays: random walls; kept when the shortest way is long enough and few marbles go astray."""
import random
from collections import deque
D = [(0, -1), (1, 0), (0, 1), (-1, 0)]

def solve(l, limit=6000):
    walls = {tuple(q) for q in l["walls"]}; blocks = {tuple(q) for q in l["blocks"]}; cups = {(x, y): c for x, y, c in l["cups"]}
    col = [m[2] for m in l["marbles"]]; w, h = l["w"], l["h"]
    def shut(c, d):
        n = (c[0] + D[d][0], c[1] + D[d][1])
        if not (0 <= n[0] < w and 0 <= n[1] < h) or n in blocks: return True
        return [(*n, 2), (*c, 1), (*c, 2), (*n, 1)][d] in walls
    s0 = tuple((m[0], m[1]) for m in l["marbles"]); seen = {s0: 0}; q = deque([s0])
    while q and len(seen) < limit:
        s = q.popleft()
        if all(c[0] < 0 for c in s): return seen[s]
        for d in range(4):
            o = list(s)
            for i in sorted(range(len(s)), key=lambda i: -(s[i][0] * D[d][0] + s[i][1] * D[d][1])):
                c = s[i]
                if c[0] < 0: continue
                while True:
                    if cups.get(c) == col[i]: c = (-1, -1); break
                    n = (c[0] + D[d][0], c[1] + D[d][1])
                    if shut(c, d) or any(j != i and o[j] == n for j in range(len(s))): break
                    c = n
                o[i] = c
            t = tuple(o)
            if t not in seen: seen[t] = seen[s] + 1; q.append(t)
    return None

def one(r, w, h, colours, walls, blocks, lo, hi):
    while True:
        cells = [(x, y) for x in range(w) for y in range(h)]; r.shuffle(cells)
        n = len(colours)
        l = dict(w=w, h=h, marbles=[[*cells[i], c] for i, c in enumerate(colours)],
                 cups=[[*cells[n + i], c] for i, c in enumerate(sorted(set(colours)))],
                 blocks=cells[2 * n:2 * n + blocks],
                 walls=[[x, y, d] for x, y, d in {(r.randrange(w - 1), r.randrange(h), 1) if r.random() < .5 else (r.randrange(w), r.randrange(h - 1), 2) for _ in range(walls)}])
        d = solve(l)
        if d and lo <= d <= hi: return dict(l, least=d)

def make():
    r = random.Random(14)
    return {"6-2": [one(r, 5, 4, [0], 2, 3, 4, 4), one(r, 6, 5, [0, 1], 4, 3, 7, 8), one(r, 7, 5, [0, 1, 2], 6, 4, 11, 14)]}
