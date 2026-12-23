#!/bin/sh
# Everything that can be checked without a screen. Fails if anything is wrong.
cd "$(dirname "$0")/.."; bad=0
for t in check_scripts solve fingers mess flow; do
	out=$(timeout 600 godot --headless --fixed-fps 60 -s tests/run.gd -- $t 2>&1) || bad=1
	echo "$out" | grep -E "^BAD|SCRIPT ERROR|Parse Error|scripts bad|^puzzles|^story told|^flow bad|^fingers|^mess"
	echo "$out" | grep -q "SCRIPT ERROR" && bad=1
	case "$out" in *"scripts bad: 0"*|*"bad: 0"*) ;; *) echo "BAD $t did not finish"; bad=1 ;; esac
done
exit $bad
