"""Wagons full of parcels: a floor cut into shapes; how many ways they fit is counted."""
import random

def norm(c):
    x = min(a for a, _ in c); y = min(b for _, b in c)
    return tuple(sorted((a - x, b - y) for a, b in c))
def turn(c):
    h = max(b for _, b in c)
    return norm([(h - b, a) for a, b in c])

def ways(w, h, gone, pieces, can_turn, cap=40):
    forms = []
    for p in pieces:
        f = [p]
        if can_turn:
            for _ in range(3): f.append(turn(f[-1]))
        forms.append(set(f))
    free0 = {(x, y) for x in range(w) for y in range(h)} - set(gone); n = 0
    def go(free, left):
        nonlocal n
        if n >= cap: return
        if not free: n += 1; return
        a = min(free, key=lambda c: (c[1], c[0])); tried = set()
        for i in left:
            for f in forms[i]:
                if f in tried: continue
                tried.add(f)
                o = min(f, key=lambda c: (c[1], c[0])); c = {(x - o[0] + a[0], y - o[1] + a[1]) for x, y in f}
                if c <= free: go(free - c, left - {i})
    go(free0, frozenset(range(len(pieces)))); return n

def one(r, w, h, gone, sizes, can_turn, most):
    while True:
        free = {(x, y) for x in range(w) for y in range(h)} - set(gone); cuts = []; ok = True
        assert len(free) == sum(sizes), len(free)
        for n in r.sample(sizes, len(sizes)):
            c = {min(free, key=lambda q: sum((q[0] + d[0], q[1] + d[1]) in free for d in ((1, 0), (-1, 0), (0, 1), (0, -1))) + r.random() * .5)}
            while len(c) < n:
                edge = [q for q in free - c if any((q[0] + d[0], q[1] + d[1]) in c for d in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
                if not edge: ok = False; break
                c.add(r.choice(sorted(edge)))
            if not ok: break
            free -= c; cuts.append(c)
        if not ok: continue
        shapes = [norm(c) for c in cuts]
        if len(set(shapes)) < len(shapes) - (0 if len(shapes) < 5 else 1): continue
        if max(max(a for a, _ in s) for s in shapes) > 3 or max(max(b for _, b in s) for s in shapes) > 2: continue
        if ways(w, h, gone, shapes, can_turn) > most: continue
        turns = [r.randint(0, 3) if can_turn else 0 for _ in shapes]
        return dict(w=w, h=h, gone=gone, pieces=shapes, turn=can_turn, turns=turns,
                    sol=[[min(a for a, _ in c), min(b for _, b in c), 0] for c in cuts])

def make():
    r = random.Random(6)
    return {"3-4": [one(r, 5, 2, [], [3, 4, 3], False, 1),
                    one(r, 5, 4, [(0, 0), (4, 0)], [3, 4, 4, 4, 3], False, 2),
                    one(r, 6, 4, [(0, 0), (5, 3)], [4, 4, 4, 5, 5], True, 2)]}

def more():
    return {"3-4": [[one(random.Random(8), 4, 3, [], [4, 5, 3], False, 1)], [], []]}
