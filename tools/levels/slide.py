"""Sliding pictures: the hole wanders off from the finished picture."""
import random

def one(r, w, h, pic, steps):
    a = list(range(w * h)); hole = w - 1; a[hole] = -1; last = None
    while steps:
        x, y = hole % w, hole // w
        to = r.choice([p for p, ok in ((hole - 1, x > 0), (hole + 1, x < w - 1), (hole - w, y > 0), (hole + w, y < h - 1)) if ok and p != last])
        a[hole] = a[to]; a[to] = -1; last = hole; hole = to; steps -= 1
    assert sum(v >= 0 and v != i for i, v in enumerate(a)) > 1
    return dict(w=w, h=h, pic=pic, order=a)

def make():
    r = random.Random(3)
    return {"2-4": [one(r, 3, 2, "locket1", 5), one(r, 3, 3, "locket2", 18), one(r, 4, 3, "locket3", 46)]}
