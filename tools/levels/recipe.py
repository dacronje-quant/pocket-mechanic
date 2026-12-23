"""Secret tea: which spoonful goes into which bowl. Tasting tells more each time."""
import random

def one(r, n, kinds, twice):
    while True:
        jars = sorted(r.sample(range(6), kinds)); sol = [r.choice(jars) for _ in range(n)]
        if len(set(sol)) == n - twice: return dict(jars=jars, sol=sol)

def make():
    r = random.Random(6)
    return {"5-3": [one(r, 3, 3, 0), one(r, 4, 5, 0), one(r, 5, 6, 1)]}
