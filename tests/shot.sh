#!/bin/sh
# tests/shot.sh out.jpg "room size [solved|N] [frames]" ...   several puzzles on one sheet
cd "$(dirname "$0")/.."; out=$1; shift; i=0; rm -f /tmp/pm_shot_*.png
pgrep Xvfb >/dev/null || { Xvfb :99 -screen 0 1600x900x24 -nolisten tcp >/dev/null 2>&1 & sleep 1; }
for r in "$@"; do n=$(printf %02d $i); DISPLAY=:99 timeout 60 godot --resolution ${RES:-1280x720} -s tests/run.gd -- play /tmp/pm_shot_$n.png $r 2>&1 | grep -A3 -E "SCRIPT|Parse|SHADER|ERROR: (Cond|Can)" | grep -vi "alsa\|status < 0\|init_output"; i=$((i+1)); done
python3 - "$out" <<'P'
import glob, sys
from PIL import Image
f = sorted(glob.glob('/tmp/pm_shot_*.png'))
c = 1 if len(f) == 1 else 2 if len(f) < 7 else 3
w = 1280 if c == 1 else 960 if c == 2 else 660
ims = [Image.open(x).convert('RGB') for x in f]
h = w * ims[0].height // ims[0].width
s = Image.new('RGB', (c * w, -(-len(f) // c) * h))
for i, m in enumerate(ims):
    s.paste(m.resize((w, h)), (i % c * w, i // c * h))
s.save(sys.argv[1])
P
