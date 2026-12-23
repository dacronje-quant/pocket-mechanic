"""Mobiles: every beam level, every hook filled, one way only."""
import itertools, random

def level_all(beams, pick):
    it = iter(pick)
    val = {(bi, ai): next(it) for bi, b in enumerate(beams) for ai, a in enumerate(b["arms"]) if a[1] == "h"}
    def load(bi): return sum(w(bi, ai, a) for ai, a in enumerate(beams[bi]["arms"]))
    def w(bi, ai, a): return a[2] if a[1] == "w" else load(a[2]) if a[1] == "b" else val[bi, ai]
    return all(sum(a[0] * w(bi, ai, a) for ai, a in enumerate(b["arms"])) == 0 for bi, b in enumerate(beams))

def solutions(beams, hooks, tray):
    return {p for p in set(itertools.permutations(tray, hooks)) if level_all(beams, p)}

def one(rng, shape, tray_n, hi):
    """shape: beams with 'w' values None to be chosen."""
    while True:
        beams = [dict(b, arms=[list(a) for a in b["arms"]]) for b in shape]
        for b in beams:
            for a in b["arms"]:
                if a[1] == "w": a[2] = rng.randint(1, hi)
        hooks = sum(a[1] == "h" for b in beams for a in b["arms"])
        every = [p for p in itertools.product(range(1, hi + 1), repeat=hooks) if level_all(beams, p)]
        for _ in range(20):
            if not every: break
            sol = list(rng.choice(every))
            tray = sol + [rng.randint(1, hi) for _ in range(tray_n - hooks)]
            if len(set(sol)) < hooks - (hooks > 3) or len(set(tray)) < len(tray) - 1: continue
            if len(solutions(beams, hooks, tray)) == 1:
                return dict(beams=beams, tray=sorted(tray), sol=sol)

def make():
    r = random.Random(12)
    H = lambda o, d: [o, "h", 0, d]
    W = lambda o, d: [o, "w", None, d]
    B = lambda o, i, d: [o, "b", i, d]
    L = {}
    L["1-2"] = [
        one(r, [dict(at=[0, 2.7], arms=[W(-3, 1.1), H(3, 1.1)])], 3, 6),
        one(r, [dict(at=[0, 2.7], arms=[H(-3, 1.4), H(-1, 0.8), H(2, 1.1)])], 4, 6),
        one(r, [dict(at=[0, 2.9], arms=[B(-3, 1, 0.8), H(1, 1.2), H(4, 0.7)]),
                 dict(arms=[H(-2, 0.8), H(1, 1.1)])], 5, 7),
    ]
    L["8-1"] = [
        one(r, [dict(at=[0, 2.8], arms=[H(-4, 0.9), W(-2, 1.4), H(3, 1.1)])], 4, 7),
        one(r, [dict(at=[0, 3.0], arms=[B(-2, 1, 1.3), B(3, 2, 0.7)]),
                 dict(arms=[H(-2, 0.7), H(1, 1.0)]), dict(arms=[H(-3, 0.8), H(1, 0.6)])], 5, 7),
        one(r, [dict(at=[0, 3.1], arms=[B(-4, 1, 0.7), H(1, 1.1), B(4, 2, 0.9)]),
                 dict(arms=[H(-2, 0.8), H(1, 1.2)]), dict(arms=[H(-3, 1.0), H(1, 0.7)])], 6, 8),
    ]
    return L

if __name__ == "__main__":
    for k, v in make().items():
        for l in v: print(k, l["tray"], l["sol"], [[a[:3] for a in b["arms"]] for b in l["beams"]])
