"""Wires: a walk through the whole board, cut into pieces; kept if there is only one way."""
import random, sys
sys.setrecursionlimit(10000)

def walk(r, w, h):
    p = [(r.randrange(w), r.randrange(h))]
    while len(p) < w * h or r.random() < .9 and len(p) < w * h:
        if r.random() < .5: p.reverse()
        x, y = p[-1]
        q = r.choice([(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + a < w and 0 <= y + b < h])
        if q in p:
            i = p.index(q); p[i + 1:] = p[i + 1:][::-1]
        else: p.append(q)
    for _ in range(w * h * 4):
        if r.random() < .5: p.reverse()
        x, y = p[-1]
        q = r.choice([(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + a < w and 0 <= y + b < h])
        i = p.index(q); p[i + 1:] = p[i + 1:][::-1]
    return p

def count(w, h, pairs, cap=2, budget=[0]):
    ends = {}; budget[0] = 60000
    for i, (a, b) in enumerate(pairs): ends[a] = i; ends[b] = i
    used = {a for a, _ in pairs}; n = 0
    def near(c): return [(c[0] + a, c[1] + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= c[0] + a < w and 0 <= c[1] + b < h]
    def go(i, c):
        nonlocal n
        budget[0] -= 1
        if n >= cap or budget[0] < 0: return
        if c == pairs[i][1]:
            if i + 1 == len(pairs): n += len(used) == w * h
            else: go(i + 1, pairs[i + 1][0])
            return
        for q in near(c):
            if q in used or (q in ends and q != pairs[i][1]): continue
            used.add(q)
            # no empty socket may be left alone
            ok = all(sum((z not in used) or z == q or (z in ends and ends[z] >= i and z not in used) or z in ends and ends[z] > i for z in near(e)) >= 2
                     for e in near(c) if e not in used and e not in ends)
            if ok: go(i, q)
            used.discard(q)
    go(0, pairs[0][0])
    return 99 if budget[0] < 0 else n

def one(r, w, h, k, least=3):
    while True:
        p = walk(r, w, h); cuts = sorted(r.sample(range(1, w * h), k - 1)); parts = [p[a:b] for a, b in zip([0] + cuts, cuts + [w * h])]
        if min(map(len, parts)) < least or max(map(len, parts)) > w * h * .5: continue
        if any(abs(q[0][0] - q[-1][0]) + abs(q[0][1] - q[-1][1]) < 2 for q in parts): continue
        # a wire never lies beside itself: that would be a needless loop
        if any(abs(q[i][0] - q[j][0]) + abs(q[i][1] - q[j][1]) == 1 for q in parts for i in range(len(q)) for j in range(i + 2, len(q))) and w * h > 20: continue
        pairs = [(q[0], q[-1]) for q in parts]
        if count(w, h, pairs) == 1: return dict(w=w, h=h, pairs=pairs, sol=parts)

def make():
    r = random.Random(11)
    return {"4-1": [one(r, 4, 3, 2), one(r, 5, 5, 4), one(r, 6, 6, 5)],
            "4-5": [one(r, 5, 4, 3), one(r, 6, 5, 5), one(r, 8, 6, 7)]}
