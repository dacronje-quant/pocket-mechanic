#!/bin/sh
# sh tools/scenes/all.sh <folder> [python]: every picture at full size, two at a time (about half an hour on four cores).
# What the folder holds already is left alone, so delete the pictures of what was changed. Then they are put into the game.
S=$(cd "$(dirname "$0")" && pwd); D=$1; P=${2:-python3}; mkdir -p "$D/m" "$D/s"; export OMP_NUM_THREADS=${OMP_NUM_THREADS:-2}
( for k in clock musicbox train radio tea bertie orrery tower; do
	[ -f "$D/m/$k.json" ] || echo "$P $S/machines.py $k open $D/m/$k.png 1100 14 --parts"
	for h in dark lit; do [ -f "$D/m/${k}_$h.png" ] || echo "$P $S/machines.py $k $h $D/m/${k}_$h.png 640 14"; done; done
  [ -f "$D/m/bertie_big.png" ] || echo "$P $S/machines.py bertie lit $D/m/bertie_big.png 860 14"
  for k in $("$P" -c "import sys; sys.path.insert(0, '$S'); import scenes; print(*scenes.WANTED)"); do
	ls "$D/s/$k"*.png >/dev/null 2>&1 || case $k in cloud*) echo "$P $S/scenes.py $k $D/s/$k.png 48 16";; *) echo "$P $S/scenes.py $k $D/s/$k.png 96 12";; esac; done
) | xargs -P2 -I{} sh -c "{} 2>&1 | grep -E 'done|Error|error'"
"$P" -c "import sys, json; sys.path.insert(0, '$S'); import machines; json.dump(machines.bounds(), open('$D/bounds.json', 'w'))"
"$P" "$S/pack.py" "$D" && "$P" "$S/pics.py" "$D"
