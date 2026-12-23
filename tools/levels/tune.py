"""Dials: where they stand and where the voice is."""
def one(dials, start, goal, steps=8):
    assert all(a != b for a, b in zip(start, goal))
    return dict(dials=dials, start=start, goal=goal, steps=steps)

def make():
    return {"4-4": [one(["high", "wide"], [1, 1], [6, 3]),
                    one(["high", "wide", "shift"], [7, 5, 0], [3, 2, 5]),
                    one(["high", "wide", "shift", "high2", "wide2"], [2, 5, 1, 0, 6], [6, 2, 4, 5, 3])]}
