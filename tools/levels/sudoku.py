"""Fuse boxes: as few fuses given as still leave one answer."""
import random

def solve(g, n, bw, bh, cap=2):
    best = None
    for i in range(n * n):
        if g[i] < 0:
            no = {g[j] for j in range(n * n) if j % n == i % n or j // n == i // n or ((j % n) // bw == (i % n) // bw and (j // n) // bh == (i // n) // bh)}
            c = [v for v in range(n) if v not in no]
            if best is None or len(c) < len(best[1]): best = (i, c)
    if best is None: return [list(g)]
    out = []
    for v in best[1]:
        g[best[0]] = v; out += solve(g, n, bw, bh, cap - len(out)); g[best[0]] = -1
        if len(out) >= cap: break
    return out

def one(r, n, bw, bh, keep):
    while True:
        g = [-1] * (n * n); row = list(range(n)); r.shuffle(row); g[:n] = row
        col = [i * n for i in range(1, n)]
        full = solve(g, n, bw, bh, 1)[0]
        # shuffle names and rows within boxes for variety
        names = list(range(n)); r.shuffle(names); full = [names[v] for v in full]
        rows = [b * bh + k for b in r.sample(range(n // bh), n // bh) for k in r.sample(range(bh), bh)]
        full = [full[y * n + x] for y in rows for x in range(n)]
        given = list(full); order = list(range(n * n)); r.shuffle(order)
        for i in order:
            if sum(v >= 0 for v in given) <= keep: break
            v = given[i]; given[i] = -1
            if len(solve(list(given), n, bw, bh)) != 1: given[i] = v
        if sum(v >= 0 for v in given) <= keep: return dict(n=n, bw=bw, bh=bh, given=given, sol=full)

def make():
    r = random.Random(2)
    return {"4-2": [one(r, 4, 2, 2, 11), one(r, 4, 2, 2, 5), one(r, 6, 3, 2, 14)]}
