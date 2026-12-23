"""Marble runs: parts for the empty places are tried in every order; only one way may work."""
import itertools, random

def run(spots, parts, rows, n):
    st = {(x, y): p for (x, y), p in zip(spots, parts)}; out = []
    for _ in range(n):
        x = 0
        for y in range(rows):
            p = st[x, y]
            if p == "F": st[x, y] = "G"
            if p == "G": st[x, y] = "F"
            x += -1 if p in "LF" else 1
        out.append(x)
    return out

def one(r, rows, empty, marbles, extra, kinds):
    spots = [(x, y) for y in range(rows) for x in range(-y, y + 1, 2)]
    while True:
        parts = [r.choice(kinds) for _ in spots]
        ends = run(spots, parts, rows, marbles); tins = sorted(set(ends))
        if len(tins) < 2 + (rows > 2): continue
        # only places a marble really comes past may be left open
        used = set(); st = dict(zip(spots, parts))
        for _ in range(marbles):
            x = 0
            for y in range(rows):
                used.add((x, y)); p = st[x, y]
                if p == "F": st[x, y] = "G"
                if p == "G": st[x, y] = "F"
                x += -1 if p in "LF" else 1
        if len(used) < max(empty, [0, 0, 3, 5, 8][rows]): continue
        hole = r.sample(sorted(used), empty)
        idx = [i for i, s in enumerate(spots) if s in hole]
        sol = [parts[i] for i in idx]; tray = sol + [r.choice(kinds) for _ in range(extra)]
        if len(set(sol)) < 2: continue
        wins = set()
        for pick in set(itertools.permutations(tray, empty)):
            q = list(parts)
            for i, p in zip(idx, pick): q[i] = p
            if run(spots, q, rows, marbles) == ends: wins.add(pick)
        if len(wins) != 1: continue
        r.shuffle(tray); colour = {t: i for i, t in enumerate(tins)}
        return dict(rows=rows, spots=[[*s, "" if s in hole else p] for s, p in zip(spots, parts) if s in used or s in hole], tray=sorted(tray),
                    marbles=[colour[e] for e in ends], tins=[[t, colour[t]] for t in tins], sol=sol)

def make():
    r = random.Random(5)
    return {"6-3": [one(r, 2, 2, 2, 1, "LRF"), one(r, 3, 3, 4, 1, "LRFG"), one(r, 4, 5, 6, 1, "LRFG")]}
