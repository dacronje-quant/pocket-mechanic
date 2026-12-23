#!/bin/sh
# tests/shot.sh out.jpg "room size [solved|N] [frames]" ...   several puzzles on one sheet
cd "$(dirname "$0")/.."; out=$1; shift; d=$(mktemp -d)
pgrep Xvfb >/dev/null || { Xvfb :99 -screen 0 1600x900x24 -nolisten tcp >/dev/null 2>&1 & sleep 1; }
DISPLAY=:99 timeout 110 godot --resolution ${RES:-1280x720} -s tests/run.gd -- look "$d" "$@" 2>&1 | grep -A3 -E "SCRIPT|Parse|SHADER|ERROR" | sed "/Pages in use/,\$d;/never freed/,\$d" | grep -vi "audio\|alsa\|status < 0\|init_output" | head -${LINES_MAX:-30}
python3 - "$out" "$d" <<'P'
import glob, sys
from PIL import Image
f = sorted(glob.glob(sys.argv[2] + "/pm_shot_*.png"))
c = 1 if len(f) == 1 else 2 if len(f) < 7 else 3
w = 1280 if c == 1 else 960 if c == 2 else 660
ims = [Image.open(x).convert('RGB') for x in f]
h = w * ims[0].height // ims[0].width
s = Image.new('RGB', (c * w, -(-len(f) // c) * h))
for i, m in enumerate(ims):
    s.paste(m.resize((w, h)), (i % c * w, i // c * h))
s.save(sys.argv[1])
P
rm -rf "$d"
