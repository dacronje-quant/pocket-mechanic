"""Writes data/levels.json: python3 tools/levels/make.py [kind ...]
For every room: small, middle and big, and of each size a few puzzles, so that who comes again finds a new one."""
import importlib
import json
import os
import random
import sys
from multiprocessing import Pool

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
path = os.path.join(here, "../../data/levels.json")
TIMES = 3
Real = random.Random


def work(job):
    kind, turn = job
    m = importlib.import_module(kind)
    if turn == "more":
        return kind, turn, json.loads(json.dumps(m.more()))
    random.Random = lambda seed=0: Real(seed if turn == 0 or not isinstance(seed, int) else seed + 7919 * turn)
    made = {k: [[l] for l in v] for k, v in m.make().items()}
    random.Random = Real
    return kind, turn, json.loads(json.dumps(made))


if __name__ == "__main__":
    d = json.load(open(path)) if os.path.exists(path) else {}
    kinds = sys.argv[1:] or sorted(f[:-3] for f in os.listdir(here) if f.endswith(".py") and f != "make.py")
    jobs = [(k, t) for t in range(TIMES) for k in kinds]
    jobs += [(k, "more") for k in kinds if hasattr(importlib.import_module(k), "more")]
    got = {}
    with Pool(4) as p:
        for kind, turn, made in p.imap_unordered(work, jobs):
            print(kind, turn, flush=True)
            got[kind, turn] = made
    new = {}
    for k in kinds:
        for turn in [0, "more", 1, 2]:
            for room, sizes in got.get((k, turn), {}).items():
                have = new.setdefault(room, [[], [], []])
                for i, some in enumerate(sizes):
                    have[i] += [l for l in some if l not in have[i] and len(have[i]) < TIMES]
    d.update(new)
    json.dump(dict(sorted(d.items())), open(path, "w"), separators=(",", ":"))
    print("puzzles:", sum(len(s) for r in d.values() for s in r))
