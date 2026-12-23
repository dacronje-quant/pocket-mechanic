"""Railway fields: trees and rocks, people waiting, and just enough rails."""
import random
from collections import deque

def ways(w, h, start, goal, stops, rocks, n, cap=6):
    """All simple ways of at most n rails that pass every stop."""
    out = []; need = set(stops)
    def far(c, left):
        return max([abs(c[0] - goal[0]) + abs(c[1] - goal[1])] + [abs(c[0] - s[0]) + abs(c[1] - s[1]) + abs(s[0] - goal[0]) + abs(s[1] - goal[1]) for s in left])
    def go(path, seen, left):
        if len(out) >= cap: return
        c = path[-1]
        if c == goal:
            if not left: out.append(list(path))
            return
        if len(path) - 1 + far(c, left) > n: return
        for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (c[0] + d[0], c[1] + d[1])
            if 0 <= q[0] < w and 0 <= q[1] < h and q not in seen and q not in rocks:
                path.append(q); seen.add(q); go(path, seen, left - {q}); path.pop(); seen.discard(q)
    go([start], {start}, need)
    return out

def one(r, w, h, stops_n, rocks_n, least, most_ways):
    while True:
        cells = [(x, y) for x in range(w) for y in range(h)]; r.shuffle(cells)
        start = (0, r.randrange(h)); goal = (w - 1, r.randrange(h))
        cells = [c for c in cells if c not in (start, goal)]
        stops, rocks = cells[:stops_n], set(cells[stops_n:stops_n + rocks_n])
        if any(abs(a[0] - b[0]) + abs(a[1] - b[1]) < 2 for a in stops for b in stops if a != b): continue
        for n in range(least, least + 8):
            s = ways(w, h, start, goal, stops, rocks, n)
            if s: break
        if s and n > least and len(s) <= most_ways:
            return dict(w=w, h=h, start=start, goal=goal, stops=stops, rocks=sorted(rocks), rails=n, sol=s[0])

def make():
    r = random.Random(8)
    return {"3-1": [one(r, 6, 3, 2, 3, 6, 3), one(r, 8, 4, 3, 7, 12, 2), one(r, 9, 5, 5, 11, 19, 1)]}

if __name__ == "__main__":
    for l in make()["3-1"]: print(l)
