"""Songs for the hum-bugs: phrases that grow, on a scale where nothing sounds wrong."""
def grow(song, cuts): return [song[:c] for c in cuts]

def make():
    return {"4-3": [
        dict(notes=[0, 2, 4], songs=[[0, 1], [2, 1, 0], [0, 1, 2, 0]]),
        dict(notes=[0, 2, 4, 5], songs=[[0, 0, 2], [2, 3, 3, 2], [0, 0, 2, 2, 3, 3, 2]]),
        # each phrase answers the one before; the last is the whole tune
        dict(notes=[0, 1, 2, 4, 5], songs=[[2, 1, 0, 1], [2, 2, 2, 1, 1], [2, 3, 3, 2, 1, 0], [2, 1, 0, 1, 2, 2, 2, 1]]),
    ]}

def more():
    three, four, five = [0, 2, 4], [0, 1, 2, 4], [0, 1, 2, 3, 4]
    return {"4-3": [[dict(notes=three, songs=[[2, 1], [2, 1, 0], [2, 1, 0, 1]]), dict(notes=three, songs=[[0, 2], [0, 2, 1], [0, 2, 1, 1]])],
                    # Mary's lamb; Brother John
                    [dict(notes=four, songs=[[2, 1, 0], [2, 1, 0, 1], [2, 1, 0, 1, 2, 2, 2]]), dict(notes=four, songs=[[0, 1, 2], [0, 1, 2, 0], [0, 1, 2, 0, 0, 1, 2, 0]])],
                    [dict(notes=five, songs=[[0, 1, 2, 0], [2, 3, 4, 4], [4, 3, 2, 1, 0], [0, 1, 2, 0, 2, 3, 4, 4]]),
                     dict(notes=five, songs=[[2, 2, 3, 4], [4, 3, 2, 1], [0, 0, 1, 2, 1], [2, 2, 3, 4, 4, 3, 2, 1]])]]}
