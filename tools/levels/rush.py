"""Shunting yards: random crowds of wagons, kept when the shortest way out is long enough."""
import random
from collections import deque

N = 6
def solve(cars, limit=40000):
    s0 = tuple(c[1] if c[3] else c[0] for c in cars)
    prev = {s0: None}; q = deque([s0])
    while q and len(prev) < limit:
        s = q.popleft()
        if s[0] + cars[0][2] == N:
            out = []
            while prev[s]: s, m = prev[s]; out.append(m)
            return out[::-1]
        g = set()
        for c, a in zip(cars, s):
            for k in range(c[2]): g.add((c[0], a + k) if c[3] else (a + k, c[1]))
        for i, c in enumerate(cars):
            for d in (-1, 1):
                n = 0
                while True:
                    e = s[i] + n * d + (c[2] if d > 0 else -1)
                    if not 0 <= e < N or ((c[0], e) if c[3] else (e, c[1])) in g: break
                    n += 1
                    t = s[:i] + (s[i] + n * d,) + s[i + 1:]
                    if t not in prev: prev[t] = (s, [i, n * d]); q.append(t)
    return None

def one(r, count, lo, hi):
    while True:
        cars = [[0, 2, 2, 0]]; g = {(0, 2), (1, 2)}
        for _ in range(200):
            if len(cars) == count: break
            n = r.choice([2, 2, 2, 3]); d = r.randint(0, 1)
            x = r.randint(0, N - (1 if d else n)); y = r.randint(0, N - (n if d else 1))
            if not d and y == 2: continue
            c = [(x, y + k) if d else (x + k, y) for k in range(n)]
            if any(q in g for q in c): continue
            g |= set(c); cars.append([x, y, n, d])
        s = solve(cars)
        if s and lo <= len(s) <= hi: return dict(cars=cars, sol=s)

def make():
    r = random.Random(21)
    return {"3-3": [one(r, 6, 3, 4), one(r, 9, 7, 8), one(r, 11, 13, 16)]}

if __name__ == "__main__":
    for l in make()["3-3"]: print(len(l["cars"]), len(l["sol"]))
