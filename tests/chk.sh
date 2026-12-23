#!/bin/sh
# Every script must load. Prints what is wrong, then "scripts bad: N".
cd "$(dirname "$0")/.."
godot --headless --import >/dev/null 2>&1
timeout 60 godot --headless -s tests/run.gd -- check_scripts 2>&1 | grep -vE "ALSA|vsync|^$|Godot Engine" 
