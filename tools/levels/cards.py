"""Bertie's cards: the shortest list of cards that lights every lamp is searched for."""
import itertools
D = [(0, -1), (1, 0), (0, 1), (-1, 0)]

def play(m, start, prog, loop):
    x, y, d = start; lamps = {(i, j) for j, r in enumerate(m) for i, c in enumerate(r) if c == "o"}; lit = set()
    for _ in range(max(1, 60 // len(prog)) if loop else 1):
        for c in prog:
            if c == "go":
                q = (x + D[d][0], y + D[d][1])
                if 0 <= q[1] < len(m) and 0 <= q[0] < len(m[0]) and m[q[1]][q[0]] != "#": x, y = q
            elif c == "left": d = (d - 1) % 4
            elif c == "right": d = (d + 1) % 4
            elif (x, y) in lamps:
                lit ^= {(x, y)}
                if lit == lamps: return True
    return False

def one(m, start, slots, cards, loop=False):
    if loop:
        for n in range(1, slots + 1):
            for p in itertools.product(cards, repeat=n):
                if "stamp" in p and play(m, start, p, True):
                    return dict(map=m, start=start, slots=n + (n < 5), cards=cards, loop=True, sol=list(p))
        raise SystemExit("no dance " + str(m))
    from collections import deque
    lamps = frozenset((i, j) for j, r in enumerate(m) for i, c in enumerate(r) if c == "o")
    s0 = (*start, frozenset()); seen = {s0: None}; q = deque([s0])
    while q:
        s = q.popleft(); x, y, d, lit = s
        if lit == lamps:
            out = []
            while seen[s]: s, c = seen[s]; out.append(c)
            out = out[::-1]; assert len(out) <= slots, len(out)
            return dict(map=m, start=start, slots=slots, cards=cards, loop=False, sol=out)
        for c in cards:
            t = s
            if c == "go":
                e = (x + D[d][0], y + D[d][1])
                if 0 <= e[1] < len(m) and 0 <= e[0] < len(m[0]) and m[e[1]][e[0]] != "#": t = (*e, d, lit)
            elif c == "left": t = (x, y, (d - 1) % 4, lit)
            elif c == "right": t = (x, y, (d + 1) % 4, lit)
            elif (x, y) in lamps: t = (x, y, d, lit | {(x, y)})
            if t not in seen: seen[t] = (s, c); q.append(t)

ALL = ["go", "left", "right", "stamp"]
def make():
    return {"6-4": [one(["...o"], [0, 0, 1], 4, ["go", "stamp"]),
                    one(["..o.", ".##.", "...o"], [0, 0, 1], 9, ALL),
                    one(["..o.", ".##.", "o..o"], [1, 0, 1], 12, ALL)],
            "6-5": [one([".o.o.o.o"], [0, 0, 1], 4, ["go", "stamp"], True),
                    one(["o..o", ".##.", ".##.", "o..o"], [0, 3, 0], 6, ALL, True),
                    one(["####o", "###o.", "##o.#", "#o.##", "o.###"], [0, 4, 0], 6, ALL, True)]}


def more():
    def way(m, start, cards=ALL):
        l = one(m, start, 12, cards); l["slots"] = len(l["sol"]); return l
    GO = ["go", "stamp"]
    return {"6-4": [[way([".o.o"], [0, 0, 1], GO), way(["o...."], [4, 0, 3], GO)],
                    [way(["...o", "o##.", "...."], [0, 2, 0]), way(["#o.", "..#", ".oo"], [2, 0, 3])],
                    [way(["o.o", "#.#", ".o."], [2, 0, 3]), way(["oo.", "..o", "#.#"], [1, 2, 0])]],
            "6-5": [[one([".oooo"], [0, 0, 1], 4, GO, True), one(["o..o..o"], [0, 0, 1], 5, GO, True)],
                    [one(["ooo", "o#o", "ooo"], [0, 0, 1], 6, ALL, True), one(["o.o", "...", "o.o"], [0, 2, 0], 6, ALL, True)],
                    [one(["o..####", "##o..##", "####o.."], [0, 0, 1], 6, ALL, True), one(["###.o", "##.o#", "#.o##", ".o###"], [0, 3, 1], 6, ALL, True)]]}

if __name__ == "__main__":
    for k, v in make().items():
        for l in v: print(k, l["slots"], l["sol"])
