"""The nest has no wrong answers, only more places and more things."""
import random
SPOTS = [[-2.2, 3.1], [2.3, 3.2], [-3.1, 1.5], [3.3, 1.6], [-4.6, 0.6], [4.9, 2.0], [-4.7, 3.0], [-2.2, -1.0], [2.2, -1.0]]
ALL = ["gear", "bulb", "bell", "star", "mirror", "ribbon", "heart", "lamp", "button", "moon"]
def make():
    return {"8-6": [dict(spots=SPOTS[:3], tray=ALL[:4], need=3), dict(spots=SPOTS[:5], tray=ALL[2:9], need=5), dict(spots=SPOTS, tray=ALL, need=9)]}


# ---- Magnus's wishes: cards with scraps of the box on them, and only one way to fill it that agrees with all of them.
# On a card a thing is itself, "?" something, "star*" any star, "*1" anything blue.
def says(what, thing):
    return what == "?" or what == thing or (what[-1] == "*" and thing[:-1] == what[:-1]) or (what[0] == "*" and thing[-1] == what[1:])


def places(card, w, h):
    cw = 1 + max(c[0] for c in card); ch = 1 + max(c[1] for c in card)
    return [[(x + dx, y + dy, what) for x, y, what in card] for dx in range(w - cw + 1) for dy in range(h - ch + 1)]


SEEN = {}


def agree(card, w, h, things, all_):
    """Which of all the ways to fill the box have this scrap in them somewhere."""
    import numpy as np
    def at(i, what):
        k = (tuple(things), i, what)
        if k not in SEEN: SEEN[k] = np.array([says(what, t) for t in things])[all_[:, i]]
        return SEEN[k]
    yes = np.zeros(len(all_), bool)
    for p in places(card, w, h):
        a = np.ones(len(all_), bool)
        for x, y, what in p:
            if what != "?": a &= at(y * w + x, what)
        yes |= a
    return yes


def wish(r, w, h, things, cards, cells, vague):
    """cards: how many there may be; cells: how big; vague: how much of a card is only half told."""
    import itertools
    import numpy as np
    n = len(things); all_ = np.array(list(itertools.permutations(range(n))), dtype=np.uint8); kinds = things[0][-1].isdigit()
    while True:
        sol = r.sample(range(n), n); me = np.array(sol); left = np.ones(len(all_), bool); got = []; masks = []
        for _ in range(cards[1]):
            best = None
            for _ in range(5):
                k = r.randint(*cells); c = {(r.randrange(w), r.randrange(h))}
                while len(c) < k: c.add(r.choice([(x + a, y + b) for x, y in sorted(c) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + a < w and 0 <= y + b < h]))
                x0 = min(x for x, _ in c); y0 = min(y for _, y in c); card = []
                for x, y in sorted(c):
                    t = things[sol[y * w + x]]
                    if r.random() < vague: t = r.choice([t[:-1] + "*", "*" + t[-1]]) if kinds and r.random() < .8 else "?"
                    card.append((x - x0, y - y0, t))
                if sum(t != "?" for *_, t in card) < 2 or card in got: continue
                m = agree(card, w, h, things, all_); rest = int((left & m).sum())
                if rest < int(left.sum()) and (best is None or abs(rest - left.sum() ** .5) < best[0]): best = (abs(rest - left.sum() ** .5), card, m)
            if best is None: break
            got.append(best[1]); masks.append(best[2]); left &= best[2]
            if left.sum() == 1: break
        if left.sum() != 1 or len(got) < cards[0]: continue
        # no card too many, a card that can only lie in one place to begin with, and every thing to be seen for what it is
        if any(np.logical_and.reduce([m for j, m in enumerate(masks) if j != i]).sum() == 1 for i in range(len(masks))): continue
        if not any(len(places(c, w, h)) == 1 for c in got): continue
        assert (all_[left][0] == me).all()
        return dict(kind="wish", w=w, h=h, things=things, sol=sol, cards=[[list(q) for q in c] for c in got])


def more():
    r = random.Random(11); mark = lambda s, c: [a + str(b) for a in s for b in c]
    return {"8-6": [[wish(r, 2, 2, ["bell", "star", "heart", "moon"], (2, 3), (2, 3), .3), wish(r, 4, 1, ["gear", "button", "mirror", "ribbon"], (2, 3), (2, 4), .5)],
                    [wish(r, 3, 2, ["bell", "gear", "heart", "lamp", "button", "moon"], (3, 4), (2, 4), .25), wish(r, 3, 2, mark(("star", "heart"), (0, 1, 2)), (3, 4), (3, 4), .5)],
                    [wish(r, 3, 3, ["gear", "bulb", "bell", "star", "mirror", "ribbon", "heart", "lamp", "moon"], (4, 6), (3, 5), .25), wish(r, 3, 3, mark(("star", "heart", "moon"), (0, 1, 2)), (4, 6), (4, 6), .5)]]}
