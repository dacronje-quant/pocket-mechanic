#!/bin/sh
# Everything that can be checked without a screen, in parts side by side. Fails if anything is wrong.
cd "$(dirname "$0")/.."; d=$(mktemp -d); export d
printf '%s\n' check_scripts flow "solve 1 2 3 4" "solve 5 6 7 8" "fingers 1 2" "fingers 3" "fingers 4" "fingers 5" "fingers 6" "fingers 7" "fingers 8" \
	"mess 1 2" "mess 3 4" "mess 5 6" "mess 7 8" "sound 1 2 3" "sound 4 5 6" "sound 7 8" > "$d/jobs"
xargs -P "${JOBS:-$(nproc)}" -I{} sh -c 'f="$d/$(echo "{}" | tr " " _).out"
	timeout 300 godot --headless --fixed-fps 60 -s tests/run.gd -- {} > "$f" 2>&1; echo "exit $?" >> "$f"' < "$d/jobs"
bad=0
while read -r j; do
	f="$d/$(echo "$j" | tr " " _).out"; echo "$j: $(grep -E "^BAD|SCRIPT ERROR|Parse Error|scripts bad|^puzzles|^story told|^flow bad|^fingers|^mess|^sound" "$f")"
	if grep -q "SCRIPT ERROR" "$f" || ! grep -q "bad: 0" "$f" || ! grep -q "^exit 0" "$f"; then echo "FAILED $j"; bad=1; fi
done < "$d/jobs"
rm -r "$d"; exit $bad
