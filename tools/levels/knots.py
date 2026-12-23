"""Tangled wires: a tidy net without one crossing is drawn first, then its plugs are mixed up on a ring."""
import math, random

def cross(p, q, a, b):
    """Do two wires cross, or does one lie on a plug of the other?"""
    side = lambda o, u, v: (u[0] - o[0]) * (v[1] - o[1]) - (u[1] - o[1]) * (v[0] - o[0])
    return side(p, q, a) * side(p, q, b) < 0 and side(a, b, p) * side(a, b, q) < 0

def gap(c, a, b):
    d = (b[0] - a[0], b[1] - a[1]); u = max(0, min(1, ((c[0] - a[0]) * d[0] + (c[1] - a[1]) * d[1]) / (d[0] ** 2 + d[1] ** 2)))
    return math.dist(c, (a[0] + d[0] * u, a[1] + d[1] * u))

def knots(at, edges):
    return sum(not set(e) & set(f) and cross(at[e[0]], at[e[1]], at[f[0]], at[f[1]]) for i, e in enumerate(edges) for f in edges[:i])

def clear(at, edges, by):
    return all(gap(at[c], at[a], at[b]) > by for a, b in edges for c in range(len(at)) if c not in (a, b))

def one(r, n, m, least):
    while True:
        at = []
        while len(at) < n:
            p = (round(r.uniform(-4.3, 4.3), 2), round(r.uniform(-1.1, 3.0), 2))
            if all(math.dist(p, q) > 1.5 for q in at): at.append(p)
            elif r.random() < .02: at = []
        pairs = [(a, b) for a in range(n) for b in range(a)]; pairs.sort(key=lambda e: math.dist(at[e[0]], at[e[1]]) + r.random())
        edges = []
        for e in pairs:
            if len(edges) < m and knots(at, edges + [e]) == 0 and clear(at, [e], .6): edges.append(e)
        deg = [sum(i in e for e in edges) for i in range(n)]
        if len(edges) < m or min(deg) < 2 or max(deg) > 5: continue
        for _ in range(60):
            seats = list(range(n)); r.shuffle(seats)
            start = [(round(4.2 * math.cos(math.tau * (s + .5) / n), 2), round(.95 + 2.05 * math.sin(math.tau * (s + .5) / n), 2)) for s in seats]
            if knots(start, edges) >= least and clear(start, edges, .35): return dict(nodes=start, edges=edges, sol=at)

def make():
    r = random.Random(31)
    return {"4-5": [one(r, 5, 6, 2), one(r, 7, 10, 8), one(r, 9, 14, 18)]}
