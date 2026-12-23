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
