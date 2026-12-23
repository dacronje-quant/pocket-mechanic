"""Mr. Finch's tools: each has a place on the wall. Some look alike, and some must be turned first."""
import random
KINDS = 6     # hammer, spanner, driver, key, saw, brush: each in three makes

def one(r, n, alike, extra, turn):
    """alike: how many kinds come in several makes"""
    kinds = r.sample(range(KINDS), KINDS); all_ = [(k, v) for k in kinds[:alike] for v in range(3)]
    r.shuffle(all_); rest = [(k, r.randrange(3)) for k in kinds[alike:]]
    pick = (all_ + rest)[:n + extra]
    r.shuffle(pick); assert len(pick) == n + extra
    cols = n if n <= 4 else (n + 1) // 2
    wall = []
    for i, (k, v) in enumerate(pick[:n]):
        row = i // cols; many = min(cols, n - row * cols)
        x = (i % cols - (many - 1) / 2) * min(2.7, 9.6 / many); y = .95 if n <= 4 else (2.25, -.35)[row]
        wall.append([k, v, r.randrange(4) if turn else 0, round(x, 2), y])
    bench = [[k, v, r.randrange(4) if turn else 0] for k, v in pick]
    r.shuffle(bench)
    return dict(wall=wall, bench=bench, turn=turn)

def make():
    r = random.Random(2)
    return {"1-3": [one(r, 3, 0, 0, False), one(r, 6, 2, 0, False), one(r, 6, 3, 1, True)]}
