"""Points: the trains' colours come from a setting of the switches that works, the only one."""
import itertools, random

def run(nodes, st, trains, flip):
    st = list(st); out = []
    for _ in range(trains):
        i = 0
        while i >= 0:
            c = nodes[i][2 + st[i]]
            if flip: st[i] = 1 - st[i]
            i = c
        out.append(-i - 1)
    return out

T3 = ([[-3.2, 1.0, 1, 2], [0.2, 2.3, -1, -2], [0.2, -0.3, -3, -4]],
      [[4.2, 3.1], [4.2, 1.7], [4.2, 0.3], [4.2, -1.1]])
T4 = ([[-3.6, 1.0, 1, 2], [-0.9, 2.2, -1, 3], [-0.6, -0.4, -4, -5], [1.7, 1.5, -2, -3]],
      [[4.3, 3.2], [4.3, 2.1], [4.3, 1.0], [4.3, -0.1], [4.3, -1.2]])

def one(r, tree, trains, flip, colours):
    nodes, homes = tree
    homes = [[*h, c] for h, c in zip(homes, colours)]
    while True:
        sol = [r.randint(0, 1) for _ in nodes]
        start = [r.randint(0, 1) for _ in nodes]
        if flip:
            ends = run(nodes, sol, trains, True)
            if sum(run(nodes, s, trains, True) == ends for s in itertools.product((0, 1), repeat=len(nodes))) != 1: continue
            if sum(a != b for a, b in zip(sol, start)) < 2 or len(set(ends)) < min(4, trains): continue
        else:
            ends = r.sample(range(len(homes)), trains); sol = []
            for e in ends:
                sol.append(next([s[i] if i in used else -1 for i in range(len(nodes))] for s in itertools.product((0, 1), repeat=len(nodes))
                                for ok, used in [path(nodes, s, e)] if ok))
        return dict(nodes=nodes, homes=homes, trains=[colours[e] for e in ends], start=start, flip=flip, sol=sol)

def path(nodes, s, e):
    i = 0; used = []
    while i >= 0: used.append(i); i = nodes[i][2 + s[i]]
    return -i - 1 == e, used

def make():
    r = random.Random(4)
    return {"3-5": [one(r, T3, 3, False, [0, 1, 2, 3]), one(r, T3, 4, True, [0, 1, 2, 3]), one(r, T4, 6, True, [0, 1, 2, 3, 4])]}
