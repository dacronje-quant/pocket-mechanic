"""Rings: turned away from the whole picture by turns that are remembered."""
def one(n, links, turns, pic):
    """turns: what each ring must be turned by hand to make it whole."""
    at = [0] * n
    for i, t in enumerate(turns):
        at[i] -= t
        for a, b, s in links:
            if a == i: at[b] -= t * s
    assert all(v % 12 for v in at), at
    return dict(n=n, links=links, start=at, todo=turns, pic=pic)

def make():
    return {"7-2": [one(3, [], [4, -3, 5], "sky1"),
                    one(4, [[3, 1, 1], [2, 0, -1]], [2, -4, 3, 5], "sky2"),
                    one(5, [[4, 2, -1], [3, 1, 1], [2, 0, 1], [1, 3, -1]], [3, -2, 4, 5, -4], "sky3")]}
