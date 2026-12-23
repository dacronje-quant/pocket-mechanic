"""Tunes for the pin garden. Letters are steps of the scale; '.' is a rest."""
import random

STEP = dict(zip("cdefgabCDEFG", range(12)))

def one(tune, gone, bent=(), ghost=(), pace=1.0):
    tune = tune.replace(" ", "")
    used = sorted({STEP[c] for c in tune if c != "."})
    lo, hi = used[0], used[-1]
    notes = used if hi - lo > 6 else list(range(lo, hi + 1))
    song = [notes.index(STEP[c]) if c != "." else -1 for c in tune]
    start = list(song)
    r = random.Random(tune)
    for b in gone:
        assert song[b] >= 0, b
        start[b] = -1
    for b in bent:
        start[b] = r.choice([x for x in range(len(notes)) if x != song[b]])
    return dict(rows=len(notes), notes=notes, song=song, start=start, ghost=list(ghost), pace=pace)

def make():
    return {"2-2": [
        # Lullaby (Brahms): small; Twinkle: middle; Ode to Joy, the second half: big
        one("eeg.eeg.", [2, 4, 5], ghost=[2, 4, 5]),
        one("ccggaag.ffeeddc.", [4, 5, 9, 10, 14], ghost=[9]),
        one("eefggfedccdeedd.", [2, 5, 9, 12], bent=[3, 7, 10, 14], pace=1.15),
    ]}
