"""Pendulums: places to start and to end; a shared rope keeps the sum of its two bobs."""
def one(x, n, start, goal, links=()):
    for i, j in links: assert start[i] + start[j] == goal[i] + goal[j]
    assert all(0 <= v < n for v in start + goal) and all(a != b for a, b in zip(start, goal))
    return dict(x=x, n=n, start=start, goal=goal, links=[list(l) for l in links])

def make():
    return {
        "1-4": [one([-2.2, 2.2], 5, [0, 4], [3, 1]),
                one([-3.6, 0, 3.6], 6, [1, 0, 5], [4, 3, 2], [(0, 2)]),
                one([-4.2, -1.4, 1.4, 4.2], 6, [5, 0, 2, 1], [2, 4, 5, 3], [])],
        "8-4": [one([-3.4, 0, 3.4], 5, [0, 4, 1], [2, 1, 3]),
                one([-4.2, -1.4, 1.4, 4.2], 6, [0, 5, 4, 2], [3, 2, 1, 5], [(0, 1), (2, 3)]),
                one([-4.6, -2.3, 0, 2.3, 4.6], 6, [5, 1, 0, 3, 3], [2, 4, 3, 5, 0], [(0, 2), (1, 4)])],
    }

def more():
    import random
    r = random.Random(5)
    def some(x, n, links=()):
        while True:
            a, b = ([r.randrange(n) for _ in x] for _ in range(2))
            for i, j in links: b[j] = a[i] + a[j] - b[i]
            if all(0 <= v < n and abs(u - v) > 1 for u, v in zip(a, b)) and len(set(b)) > 1: return one(x, n, a, b, links)
    four, five = [-4.2, -1.4, 1.4, 4.2], [-4.6, -2.3, 0, 2.3, 4.6]
    return {"1-4": [[some([-2.2, 2.2], 5) for _ in "ab"], [some([-3.6, 0, 3.6], 6, [(0, 1)]), some([-3.6, 0, 3.6], 6, [(1, 2)])], [some(four, 6), some(four, 6, [(0, 3)])]],
            "8-4": [[some([-3.4, 0, 3.4], 5) for _ in "ab"], [some(four, 6, [(0, 2), (1, 3)]), some(four, 6, [(0, 3), (1, 2)])], [some(five, 6, [(0, 4), (1, 3)]), some(five, 6, [(1, 2), (3, 4)])]]}
