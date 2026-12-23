"""Rings: turned away from the whole picture by turns that are remembered."""
def one(n, links, turns, pic):
    """turns: what each ring must be turned by hand to make it whole."""
    at = [0] * n
    for i, t in enumerate(turns):
        at[i] -= t
        for a, b, s in links:
            if a == i: at[b] -= t * s
    assert all(v % 12 for v in at), at
    return dict(n=n, links=links, start=at, todo=turns, pic=pic)

def make():
    return {"7-2": [one(3, [], [4, -3, 5], "sky1"),
                    one(4, [[3, 1, 1], [2, 0, -1]], [2, -4, 3, 5], "sky2"),
                    one(5, [[4, 2, -1], [3, 1, 1], [2, 0, 1], [1, 3, -1]], [3, -2, 4, 5, -4], "sky3")]}

def more():
    import random
    r = random.Random(2)
    def turns(n): return [r.choice([-5, -4, -3, -2, 2, 3, 4, 5]) for _ in range(n)]
    def some(n, links, pic):
        while True:
            try: return one(n, links, turns(n), pic)
            except AssertionError: pass
    return {"7-2": [[some(3, [], p) for p in ("sky2", "sky3")], [some(4, [[3, 0, 1], [1, 2, -1]], "sky3"), some(4, [[0, 2, 1], [3, 1, -1]], "sky1")],
                    [some(5, [[4, 1, 1], [3, 0, -1], [2, 4, 1], [0, 3, 1]], "sky1"), some(5, [[4, 3, -1], [3, 2, -1], [2, 1, -1], [1, 0, -1]], "sky2")]]}
