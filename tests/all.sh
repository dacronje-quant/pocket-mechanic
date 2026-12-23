#!/bin/sh
# Everything that can be checked without a screen, side by side. Fails if anything is wrong.
cd "$(dirname "$0")/.."; d=$(mktemp -d)
for t in check_scripts solve fingers mess flow; do
	{ timeout 600 godot --headless --fixed-fps 60 -s tests/run.gd -- $t > "$d/$t" 2>&1; echo "exit $?" >> "$d/$t"; } &
done
wait; bad=0
for t in check_scripts solve fingers mess flow; do
	grep -E "^BAD|SCRIPT ERROR|Parse Error|scripts bad|^puzzles|^story told|^flow bad|^fingers|^mess" "$d/$t"
	if grep -q "SCRIPT ERROR" "$d/$t" || ! grep -q "bad: 0" "$d/$t" || ! grep -q "^exit 0" "$d/$t"; then echo "FAILED $t"; bad=1; fi
done
rm -r "$d"; exit $bad
