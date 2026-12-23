"""Cakes: every sweet has its twin across the lines, or one in every slice."""
def one(orbits, extra, lines=0, turn=0, near=.62):
    """orbits: (radius, turn 0..1 of the one that is given, kind, how many of the orbit are given)"""
    slots, want, given = [], [], []
    for rad, at, kind, n in orbits:
        if turn: spots = [(at + i / turn) % 1 for i in range(turn)]
        else:
            spots = [at]
            for i in range(lines):
                for s in list(spots):
                    m = (i / lines - s) % 1
                    if all(min(abs(m - q), 1 - abs(m - q)) > .001 for q in spots): spots.append(m)
        for i, s in enumerate(spots):
            if i < n: given.append(len(slots))
            slots.append([rad, round(s, 4)]); want.append(kind)
    for i, a in enumerate(slots):
        import math
        for b in slots[:i]:
            d = math.dist([a[0] * math.cos(a[1] * 6.2832), a[0] * math.sin(a[1] * 6.2832)], [b[0] * math.cos(b[1] * 6.2832), b[0] * math.sin(b[1] * 6.2832)])
            assert d > near, (a, b, d)
    return dict(slots=slots, want=want, given=given, extra=extra, lines=lines, turn=turn)

def make():
    return {"3-2": [
        one([(1.8, .10, 0, 1), (1.0, .17, 1, 1), (1.75, .36, 4, 1), (.8, .42, 2, 1)], [], lines=1),
        one([(1.9, .06, 0, 1), (1.2, .125, 3, 1), (1.95, .19, 2, 1), (.75, .03 + .22, 5, 1)], [1, 6], lines=2),
        one([(1.95, .02, 1, 1), (1.95, .12, 0, 1), (1.3, .08, 6, 1), (1.3, .2, 4, 1), (.6, .15, 2, 1)], [3, 5], turn=4),
    ]}

def more():
    import random
    r = random.Random(7)
    def some(n, lines=0, turn=0, extra=0):
        while True:
            top = .47 if lines == 1 else .22
            kinds = r.sample(range(7), n + extra)
            orbits = [(round(r.uniform(.6, 1.95), 2), round(r.uniform(.03, top), 3), k, 1) for k in kinds[:n]]
            if lines == 2: orbits[-1] = (orbits[-1][0], r.choice([0, .25]), kinds[n - 1], 1)
            try: return one(orbits, kinds[n:], lines, turn, .85 if lines == 1 else .74)
            except AssertionError: pass
    return {"3-2": [[some(4, 1) for _ in "ab"], [some(4, 2, 0, 2) for _ in "ab"], [some(5, 0, 4, 2), some(5, 0, 3, 2)]]}
