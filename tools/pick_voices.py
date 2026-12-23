"""Picks the recorded lines the game speaks out of the old game's 2443, cuts some to the words
that still fit, and writes audio/voice/*.ogg and data/lines.json.

    python3 tools/pick_voices.py <folder of the old web game> <its lines.json>

The old game is in this repository's history (commit 5e3eba9)."""
import json, os, re, subprocess, sys

OLD, CATALOGUE = sys.argv[1], sys.argv[2]
# shop.done was afterwards cut by hand to its first sentence (3.62 s); do that again after running this.
# room: (what is said on the way in, what the lamp says). (id, words) keeps only those words.
ROOMS = {
    "1-1": ("1-2.intro", ("1-2.hint.1", "Gears only turn each other when their teeth just touch.")),
    "1-2": (("1-1.engineer.intro.guided", "Balance the beam exactly: hang drawer weights so both sides turn the same."), "1-1.engineer.hint.0"),
    "1-3": ("1-7.shadow.fixer.intro", ("1-7.shadow.engineer.intro", "Turn and combine them to cover the whole shadow.")),
    "1-4": (("1-4.engineer.intro.guided", "Slide the brass bob along its rod"), ("1-4.engineer.hint.1.guided", "Longer swings are slower. Shorter swings are faster.")),
    "1-5": ("1-5.intro", "1-5.hint.1"),
    "2-2": ("2-3.intro", "2-3.hint.1"),
    "2-3": ("2-5.intro", "2-5.hint.0"),
    "2-4": ("2-7.slide.fixer.intro", "2-7.slide.fixer.hint.1"),
    "2-5": ("2-6.intro", "2-6.hint.0"),
    "3-1": (("3-1.intro", "Track pieces are missing!"), "3-1.tinker.hint.0.guided"),
    "3-2": ("3-2.symmetry.fixer.intro", "3-2.symmetry.tinker.hint.0"),
    "3-3": (("3-4.hint.0", "Uh-oh, bump! They need to pass."), None),
    "3-4": ("3-4.packing.fixer.intro", "3-4.packing.fixer.hint.1"),
    "3-5": ("3-2.hint.0", None),
    "4-1": ("4-2.intro", ("4-2.hint.1", "Wires must join end to end.")),
    "4-2": ("4-4.sudoku.fixer.intro", "4-4.sudoku.fixer.hint.1"),
    "4-4": ("4-5.intro", "4-5.hint.2"),
    "4-5": ("4-6.intro", ("4-2.hint.1", "Wires must join end to end.")),
    "5-1": (("5-1.jugs.tinker.intro", "Bring both water levels to their golden lines."), "5-1.jugs.fixer.hint.0"),
    "5-2": ("5-2.hint.0", None),
    "5-4": ("5-6.intro", "5-6.hint.0"),
    "5-5": (("5-bf.intro", "Water to steam, steam to push, push to pour!"), "5-4.hint.0"),
    "6-1": ("6-1.intro", "6-1.tinker.hint.0"),
    "6-2": (("6-7.tilt.fixer.intro", "Bertie's fairground game rolls every marble when you tilt the board."), "6-7.tilt.fixer.hint.2"),
    "6-4": (("6-5.intro", "Bertie's dance cards got scrambled! Punch them in order"), None),
    "6-5": (("6-bf.intro", "Showtime! Program Bertie's whole dance for the fairground crowd"), None),
    "7-1": ("7-2.intro", "7-1.hint.1"),
    "7-3": (("7-5.intro", "Split the white light into a rainbow"), "7-5.hint.1"),
    "7-5": (("1-7.shadow.engineer.intro", "Turn and combine them to cover the whole shadow."), None),
    "8-1": (("8-1.intro", "These tower weights are enormous!"), "1-1.engineer.hint.0"),
    "8-2": ("8-2.intro", "5-4.hint.0"),
    "8-3": ("8-3.intro", "8-3.hint.1"),
    "8-4": (("8-4.intro.guided", "Match the two pendulum lengths."), ("8-4.hint.0.guided", "Longer pendulums swing more slowly. Equal lengths have the same beat.")),
    "8-5": (("8-5.intro", "Light all four clock faces from inside"), "7-2.hint.1"),
    "8-6": ("8-7.intro", "8-7.hint.0"),
}
STORY = r"(prologue|r\dd|r\dr|a1c|mr|tb|bs|mn|ep|ct|treasure|town)\.|room\.(fixed|wrong|funny|gold|treasure|jam)$|shop\.(hello|done|job|shelf|pudding|whisker|tess|window|paint)$|title\.(who|new)$|reveal\.go$|rewards\.thanks$|festival\.hello$|radio\.harbour$|bench\.magnus\.\d$"

lines = {l["id"]: l for l in json.load(open(CATALOGUE))}
want = {i: i for i in lines if re.match(STORY, i)}
for room, (a, b) in ROOMS.items():
    want["in." + room] = a
    if b: want["tip." + room] = b

def gaps(path):
    r = subprocess.run(["ffmpeg", "-i", path, "-af", "silencedetect=n=-36dB:d=0.09", "-f", "null", "-"], capture_output=True, text=True).stderr
    h, m, s = re.search(r"Duration: (\d+):(\d+):([\d.]+)", r).groups()
    st = [float(x) for x in re.findall(r"silence_start: (-?[\d.]+)", r)]; en = [float(x) for x in re.findall(r"silence_end: ([\d.]+)", r)]
    return int(m) * 60 + float(s), list(zip(st, en))

os.makedirs("audio/voice", exist_ok=True)
out, made = {}, {}
for new, src in sorted(want.items()):
    old, words = src if isinstance(src, tuple) else (src, None)
    l = lines[old]; path = os.path.join(OLD, "public/audio", l["file"])
    if not os.path.exists(path): path = os.path.join(OLD, l["file"])
    key = (old, words); cut = []
    if key not in made:
        name = new.replace(".", "_"); made[key] = name
        if words:
            at = l["text"].index(words); n = len(l["text"]); dur, gs = gaps(path)
            near = lambda t: min(gs, key=lambda g: abs((g[0] + g[1]) / 2 - t) - (g[1] - g[0]) * 1.2)
            a = 0.0 if at == 0 else near(dur * at / n)[1] - 0.06
            end = at + len(words); b = dur if end >= n else near(dur * end / n)[0] + 0.09
            cut = ["-ss", f"{a:.3f}", "-to", f"{b:.3f}"]; print(new, f"{dur:.2f}s -> {a:.2f}..{b:.2f}  (words {dur*at/n:.2f}..{dur*end/n:.2f})")
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", path, *cut, "-ac", "1", "-ar", "32000", "-c:a", "libvorbis", "-q:a", "2.5", "-map_metadata", "-1", f"audio/voice/{name}.ogg"], check=True)
    out[new] = {"who": l["who"], "text": (words or l["text"]).rstrip(":,"), "file": made[key]}
json.dump(out, open("data/lines.json", "w"), ensure_ascii=False, indent=0)
print(len(out), "lines")
