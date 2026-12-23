"""The nest has no wrong answers, only more places and more things."""
SPOTS = [[-2.2, 3.1], [2.3, 3.2], [-3.1, 1.5], [3.3, 1.6], [-4.6, 0.6], [4.9, 2.0], [-4.7, 3.0], [-2.2, -1.0], [2.2, -1.0]]
ALL = ["gear", "bulb", "bell", "star", "mirror", "ribbon", "heart", "lamp", "button", "moon"]
def make():
    return {"8-6": [dict(spots=SPOTS[:3], tray=ALL[:4], need=3), dict(spots=SPOTS[:5], tray=ALL[2:9], need=5), dict(spots=SPOTS, tray=ALL, need=9)]}
