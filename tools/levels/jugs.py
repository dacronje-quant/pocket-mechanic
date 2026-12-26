"""Jugs: tried by the rules; the fewest pours are counted."""
from collections import deque

def least(caps, start, goal, tap):
    s0 = tuple(start); seen = {s0: 0}; q = deque([s0]); n = len(caps)
    while q:
        s = q.popleft()
        if all(g < 0 or a == g for a, g in zip(s, goal)): return seen[s]
        nxt = []
        for a in range(n):
            if tap: nxt += [s[:a] + (caps[a],) + s[a + 1:], s[:a] + (0,) + s[a + 1:]]
            for b in range(n):
                m = min(s[a], caps[b] - s[b])
                if a != b and m: t = list(s); t[a] -= m; t[b] += m; nxt.append(tuple(t))
        for t in nxt:
            if t not in seen: seen[t] = seen[s] + 1; q.append(t)

def one(caps, start, goal, want, tap=False):
    n = least(caps, start, goal, tap); assert n == want, (caps, goal, n)
    return dict(caps=caps, start=start, goal=goal, tap=tap, least=n)

def make():
    return {"5-1": [one([5, 3, 2], [5, 0, 0], [-1, 3, 2], 2),
                    one([7, 4, 3], [7, 0, 0], [2, 4, -1], 5),
                    one([5, 3], [0, 0], [4, 3], 6, True)]}

def more():
    """A fair share for everyone, two at once, the classic of the eight, the five and the three, and one with four jugs."""
    return {"5-1": [[one([6, 3, 2], [6, 0, 0], [2, 2, 2], 3), one([5, 4, 3], [3, 2, 2], [-1, 3, 3], 2)],
                    [one([6, 4, 3], [6, 0, 0], [-1, 4, 1], 5), one([7, 5, 2], [7, 0, 0], [3, 4, -1], 4)],
                    [one([8, 5, 3], [8, 0, 0], [4, 4, -1], 7), one([6, 5, 3, 2], [6, 0, 0, 0], [4, 1, 1, -1], 6)]]}
