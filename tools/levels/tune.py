"""Dials: where they stand and where the voice is."""
def one(dials, start, goal, steps=8):
    assert all(a != b for a, b in zip(start, goal))
    return dict(dials=dials, start=start, goal=goal, steps=steps)

def make():
    return {"4-4": [one(["high", "wide"], [1, 1], [6, 3]),
                    one(["high", "wide", "shift"], [7, 5, 0], [3, 2, 5]),
                    one(["high", "wide", "shift", "high2", "wide2"], [2, 5, 1, 0, 6], [6, 2, 4, 5, 3])]}

def more():
    import random
    r = random.Random(3)
    def some(dials):
        while True:
            a, b = ([r.randrange(8) for _ in dials] for _ in range(2))
            if all(abs(x - y) > 1 for x, y in zip(a, b)) and b[0] > 1: return one(dials, a, b)
    return {"4-4": [[some(["high", "wide"]) for _ in "ab"], [some(["high", "wide", "shift"]) for _ in "ab"], [some(["high", "wide", "shift", "high2", "wide2"]) for _ in "ab"]]}
