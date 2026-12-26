"""The tower of weights: never a bigger one on a smaller one."""
import random
from collections import deque

def least(start, n, to):
    q = deque([start]); seen = {start: 0}
    while q:
        s = q.popleft()
        if len(s[to]) == n: return seen[s]
        for a in range(3):
            for b in range(3):
                if a != b and s[a] and (not s[b] or s[b][-1] > s[a][-1]):
                    t = list(s); t[b] = s[b] + s[a][-1:]; t[a] = s[a][:-1]; t = tuple(t)
                    if t not in seen: seen[t] = seen[s] + 1; q.append(t)

def one(r, n, to, lo, hi):
    while True:
        posts = [(), (), ()]
        for k in range(n, 0, -1):
            i = r.randrange(3); posts[i] += (k,)
        d = least(tuple(posts), n, to)
        if lo <= d <= hi: return dict(posts=posts, to=to, least=d)

def make():
    r = random.Random(4)
    return {"8-1": [one(r, 3, 2, 3, 4), one(r, 3, r.choice([0, 1]), 7, 7), one(r, 4, r.randrange(3), 13, 15)]}

def more():
    return {"8-1": [[], [one(random.Random(9), 3, 1, 6, 6)], []]}
