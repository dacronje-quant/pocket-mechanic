"""Pistons: a valve pushes some up and lets others down. From wherever one gets to, there is a way to the end."""
import itertools, random
from collections import deque

def go(s, v, top):
    t = tuple(a + b for a, b in zip(s, v))
    return t if all(0 <= a <= top for a in t) else None

def far(goal, valves, top):
    """Steps to the goal from everywhere it can be reached."""
    d = {goal: 0}; q = deque([goal])
    while q:
        s = q.popleft()
        for v in valves:
            t = go(s, [-x for x in v], top)
            if t and t not in d: d[t] = d[s] + 1; q.append(t)
    return d

def one(r, n, top, kinds, least, most):
    """kinds: what a valve may do to its own piston and to others"""
    while True:
        valves = []
        for i in range(n):
            v = [0] * n
            own, other = r.choice(kinds)
            v[i] = own
            for k, o in zip(r.sample([j for j in range(n) if j != i], len(other)), other): v[k] = o
            valves.append(v)
        if len({tuple(v) for v in valves}) < n: continue
        goal = tuple(r.randint(1, top) for _ in range(n))
        if len(set(goal)) < min(n - 1, 3): continue
        d = far(goal, valves, top)
        starts = [s for s, k in d.items() if least <= k <= most]
        r.shuffle(starts)
        for s in starts[:20]:
            seen = {s}; todo = [s]; ok = True
            while todo and ok:
                a = todo.pop()
                if a not in d: ok = False
                for v in valves:
                    t = go(a, v, top)
                    if t and t not in seen: seen.add(t); todo.append(t)
            # every valve must be wanted
            if ok: return dict(top=top, start=s, goal=goal, valves=valves, least=d[s])

def make():
    r = random.Random(8)
    return {"5-5": [one(r, 3, 3, [(1, (-1,)), (1, (-1,)), (-1, ())], 3, 4),
                    one(r, 4, 4, [(1, (-1,)), (2, (-1,)), (1, (1, -1)), (-1, ())], 6, 7),
                    one(r, 5, 4, [(1, (-1,)), (2, (-1, -1)), (1, (1, -1)), (-2, (1,)), (-1, (1,))], 9, 11)]}
