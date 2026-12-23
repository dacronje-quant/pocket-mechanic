"""Rods to sort: shuffled, and tried by the same rules as in the game."""
import heapq, random

def run(t):
    n = 0
    while n < len(t) and t[-1 - n] == t[-1]: n += 1
    return n

def solve(tubes, cap, limit=60000):
    start = tuple(map(tuple, tubes)); seen = {tuple(sorted(start))}; q = [(0, 0, 0, start)]; c = 0
    while q and limit:
        limit -= 1
        _, d, _, s = heapq.heappop(q)
        if all(not t or (len(t) == cap and run(t) == cap) for t in s): return d
        for a in range(len(s)):
            for b in range(len(s)):
                if a == b or not s[a] or len(s[b]) >= cap or (s[b] and s[b][-1] != s[a][-1]): continue
                n = min(run(s[a]), cap - len(s[b]))
                t = list(s); t[b] = s[b] + s[a][-n:]; t[a] = s[a][:-n]; t = tuple(t); k = tuple(sorted(t))
                if k in seen: continue
                seen.add(k); c += 1
                heapq.heappush(q, (d + 1 + 0 * c, d + 1, c, t))
    return None

def one(r, skin, colours, cap, empty, least):
    while True:
        bag = [c for c in colours for _ in range(cap)]; r.shuffle(bag)
        tubes = [bag[i * cap:(i + 1) * cap] for i in range(len(colours))] + [[] for _ in range(empty)]
        if any(run(t) == cap for t in tubes if t): continue
        d = solve(tubes, cap)
        if d and d >= least: return dict(skin=skin, cap=cap, tubes=tubes, least=d)

def make():
    r = random.Random(5)
    return {"2-1": [one(r, "spool", [0, 1], 3, 1, 4), one(r, "spool", [0, 1, 2, 3], 3, 1, 8), one(r, "spool", [0, 1, 2, 3, 4], 4, 2, 13)],
            "5-3": [one(r, "tea", [2, 3, 5], 3, 1, 6), one(r, "tea", [0, 2, 3, 5], 4, 2, 10), one(r, "tea", [0, 1, 2, 3, 4, 5], 4, 2, 17)]}

if __name__ == "__main__":
    for k, v in make().items(): print(k, [l["least"] for l in v])
