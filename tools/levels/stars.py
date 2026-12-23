"""Star pictures that can be drawn in one go; the way is found here."""
def euler(n, edges):
    deg = [0] * n
    for a, b in edges: deg[a] += 1; deg[b] += 1
    odd = [i for i in range(n) if deg[i] % 2]; assert len(odd) in (0, 2), odd
    left = list(edges)
    def go(at, left, out):
        if not left: return out
        for i, (a, b) in enumerate(left):
            if at in (a, b):
                r = go(b if at == a else a, left[:i] + left[i + 1:], out + [b if at == a else a])
                if r: return r
    s = odd[0] if odd else 0
    return go(s, left, [s])

def one(nodes, edges):
    assert len({tuple(sorted(e)) for e in edges}) == len(edges)
    return dict(nodes=nodes, edges=edges, sol=euler(len(nodes), edges))

def make():
    return {"7-4": [
        # a house; a fish; a dragon with wings
        one([[-1.6, -1.0], [1.6, -1.0], [1.6, 1.2], [-1.6, 1.2], [0, 3.0]], [[0, 1], [1, 2], [2, 3], [3, 0], [2, 4], [4, 3], [0, 2]]),
        one([[-3.9, 2.4], [-3.9, -0.6], [-2.3, 0.9], [-0.3, 2.6], [2.2, 2.2], [3.9, 0.9], [2.2, -0.5], [-0.3, -0.8], [1.2, 0.9]],
            [[0, 1], [0, 2], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7], [7, 2], [4, 8], [8, 6]]),
        one([[-4.7, 0.2], [-3.4, 1.4], [-3.2, -0.3], [-1.7, 0.7], [-1.0, 3.1], [0.5, 1.3], [1.6, 3.2], [2.2, 0.8], [0.4, -0.8], [3.6, -0.7], [4.9, 0.6]],
            [[0, 1], [0, 2], [1, 3], [2, 3], [3, 4], [4, 5], [3, 5], [5, 6], [6, 7], [5, 7], [3, 8], [8, 7], [7, 9], [9, 10], [7, 10]]),
    ]}


def more():
    import math
    ring = lambda rad, off, n=5: [[round(rad * math.cos(math.tau * (i + off) / n + math.pi / 2), 2), round(.8 + rad * math.sin(math.tau * (i + off) / n + math.pi / 2), 2)] for i in range(n)]
    return {"7-4": [
        [one([[0, 3.0], [-1.7, 1.2], [1.7, 1.2], [0, -1.2]], [[0, 1], [0, 2], [1, 3], [2, 3], [1, 2]]),       # a kite
         one([[0, 1], [-2.6, 2.5], [-2.6, -.5], [2.6, 2.5], [2.6, -.5]], [[0, 1], [1, 2], [2, 0], [0, 3], [3, 4], [4, 0]])],      # a bow
        [one([[-2.4, 3.1], [-1.2, 2.1], [1.2, 2.1], [2.4, 3.1], [2.5, .5], [0, -1.1], [-2.5, .5], [0, .6]],
             [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 0], [1, 7], [7, 2]]),       # a cat
         one([[-2.8, 0], [2.8, 0], [1.7, -1.2], [-1.7, -1.2], [0, 0], [0, 3.2], [-1.8, 1.4]],
             [[0, 4], [4, 1], [1, 2], [2, 3], [3, 0], [4, 5], [5, 1], [5, 6], [6, 4]])],      # a boat
        [one(ring(2.4, 0) + ring(1.0, .5), [[i, 5 + i] for i in range(5)] + [[5 + i, (i + 1) % 5] for i in range(5)] + [[5 + i, 5 + (i + 1) % 5] for i in range(5)]),    # a great star
         one([[0, 1.8], [0, .2], [-2.2, 3.2], [-4.4, 2.2], [2.2, 3.2], [4.4, 2.2], [-3.6, 0], [-1.6, -1.2], [3.6, 0], [1.6, -1.2]],
             [[0, 1], [0, 2], [2, 3], [3, 0], [0, 4], [4, 5], [5, 0], [1, 6], [6, 7], [7, 1], [1, 8], [8, 9], [9, 1]])]]}      # a butterfly

if __name__ == "__main__":
    for l in make()["7-4"]: print(l["sol"])
