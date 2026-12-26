"""Shadow pictures: what stands in the light, and how it is turned at first (radians)."""
def one(pale, size, flat, *things):
    return dict(pale=pale, size=size, flat=flat, things=[dict(pic=p, at=at, seed=s, start=st, size=z) for p, at, s, st, z in things])

def make():
    p = [2.3, 0.85]
    return {
        "7-5": [
            one(p, 1.4, False, ("cat", [-3.0, 0.9], 1, [1.5, -0.6], 1.05)),
            one([2.6, 0.7], 1.35, False, ("tower", [-3.7, 1.9], 1, [-1.4, -0.7], 0.85), ("spire", [-2.3, -0.5], 2, [1.9, 0.6], 0.85)),
            one([2.6, 0.8], 1.45, False, ("rocket", [-3.7, 2.0], 3, [2.0, 0.8], 0.85), ("stars", [-2.3, -0.4], 2, [-1.6, -0.9], 0.85)),
        ],
    }

def more():
    p = [2.3, 0.85]
    return {"7-5": [[one([2.4, 0.35], 1.3, True, ("house", [-3.0, 0.9], 1, [1.2, 0], 1.05)), one(p, 1.45, False, ("bird", [-3.0, 0.9], 2, [-1.7, 0.8], 1.05))],
                    [one([2.6, 0.6], 1.4, False, ("hull", [-3.6, 2.2], 1, [1.5, -0.7], 0.8), ("sails", [-2.6, -0.5], 3, [-1.3, 0.9], 0.85)),
                     one([2.65, 0.95], 1.25, False, ("fish", [-3.8, 1.75], 1, [1.6, 0.7], 0.72), ("reef", [-2.4, -0.15], 2, [-1.8, -0.6], 0.66))],
                    # three things in the light: a rabbit in the moon among stars, a bird on its nest on a bough
                    [one([2.6, 1.15], 1.18, False, ("rabbit", [-4.0, 2.05], 1, [1.5, -0.7], 0.66), ("crescent", [-1.8, 1.0], 1, [-1.9, 0.6], 0.62), ("twinkle", [-4.0, -0.75], 2, [1.8, 0.9], 0.66)),
                     one([2.6, 1.2], 1.12, False, ("bird", [-4.0, 2.05], 2, [-1.6, 0.7], 0.66), ("nest", [-1.9, 1.5], 3, [1.4, -0.8], 0.66), ("bough", [-3.9, 0.35], 1, [2.0, 0.6], 0.52))]]}
