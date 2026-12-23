"""Cam wheels: which one belongs under each rod, and its quarter turn."""
def one(skin, rods, extra, spin=False, turned=()):
    tray = [[c, t if not spin else turned[i]] for i, (c, t) in enumerate(rods)] + [[c, 0] for c in extra]
    if spin: assert any(a[1] != b[1] for a, b in zip(tray, rods))
    tray = tray[1::2] + tray[0::2]
    return dict(skin=skin, rods=[dict(cam=c, turn=t) for c, t in rods], tray=tray, spin=spin)

def make():
    return {"2-5": [one("stage", [(1, 0), (3, 0)], [0]),
                    one("stage", [(2, 0), (1, 0), (3, 0)], [4, 5]),
                    one("stage", [(1, 2), (4, 1), (1, 0), (5, 3)], [2], True, [0, 0, 1, 0])],
            "5-4": [one("cups", [(5, 0), (2, 0)], [1]),
                    one("cups", [(1, 1), (1, 3), (2, 0)], [5], True, [0, 0, 1]),
                    one("cups", [(1, 0), (1, 1), (1, 2), (1, 3)], [4, 2], True, [1, 3, 0, 2])]}

def more():
    return {"2-5": [[one("stage", [(4, 0), (1, 0)], [3]), one("stage", [(5, 0), (3, 0)], [2])],
                    [one("stage", [(5, 0), (4, 0), (2, 0)], [1, 3]), one("stage", [(3, 0), (5, 0), (1, 0)], [2, 4])],
                    [one("stage", [(4, 3), (1, 1), (5, 0), (2, 0)], [3], True, [0, 0, 2, 1]), one("stage", [(5, 2), (3, 0), (4, 0), (1, 3)], [2], True, [0, 0, 1, 0])]],
            "5-4": [[one("cups", [(1, 0), (4, 0)], [3]), one("cups", [(3, 0), (5, 0)], [4])],
                    [one("cups", [(4, 1), (4, 3), (3, 0)], [1], True, [0, 0, 0]), one("cups", [(5, 0), (5, 2), (1, 1)], [2], True, [1, 0, 0])],
                    [one("cups", [(5, 1), (4, 2), (5, 3), (1, 0)], [3, 2], True, [0, 0, 0, 2]), one("cups", [(4, 0), (4, 1), (1, 2), (1, 3)], [5, 3], True, [2, 0, 1, 0])]]}
