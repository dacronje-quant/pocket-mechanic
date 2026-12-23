"""Button boards: buttons pressed at random from all lit; the fewest presses that undo it."""
import itertools, random

def near(w, h, i): return [i] + [j for j, ok in ((i - 1, i % w), (i + 1, i % w < w - 1), (i - w, i >= w), (i + w, i + w < w * h)) if ok]

def quiet(w, h):
    """Sets of presses that change nothing."""
    out = []; m = [sum(1 << j for j in near(w, h, i)) for i in range(w * h)]
    for top in range(1 << w):
        press = top; st = 0
        for i in range(w):
            if top >> i & 1: st ^= m[i]
        for i in range(w, w * h):
            if st >> (i - w) & 1: st ^= m[i]; press |= 1 << i
        if st == 0: out.append(press)
    return out

def one(r, w, h, n):
    q = quiet(w, h)
    while True:
        p = sum(1 << i for i in r.sample(range(w * h), n))
        p = min((p ^ z for z in q), key=lambda v: bin(v).count("1"))
        if bin(p).count("1") != n: continue
        on = [True] * (w * h); sol = [i for i in range(w * h) if p >> i & 1]
        for i in sol:
            for j in near(w, h, i): on[j] = not on[j]
        if sum(on) >= 2: return dict(w=w, h=h, on=[i for i, v in enumerate(on) if v], sol=sol)

def make():
    r = random.Random(3)
    return {"6-1": [one(r, 3, 3, 2), one(r, 4, 3, 4), one(r, 5, 4, 7)]}
