#!/usr/bin/env bash
# V70 W8 look A/B (refill 32 W8, Costa n43). PC row (the cloud tree has no textures, so its stills are not the game's look). Fiction: a video game.
#   GODOT=<Godot console exe> tests/v70w8look/run.sh [out dir]   (Git Bash, ~5 min, game window shows)
# Renders the played desert once and shoots the same camera spots with 4 light presets (tests/v70w8look/presets.json, applied at run time
# through fps/v66/desert/deslight.gd apply(); data/v66/desert/desert.json is NOT changed), then joins them into one 2x2 sheet per spot:
#   top-left A_now | top-right B_lighter_shadows (shadow_opacity 1.0->0.85, ambient 0.18->0.24, sky share 0.6->0.7)
#   bottom-left C_more_vivid (saturation 1.2->1.35, contrast 1.05->1.1) | bottom-right D_both
cd "$(dirname "$0")/../.."
G=${GODOT:-godot}
OUT=${1:-$(pwd)/w8look_out}
mkdir -p "$OUT/png" "$OUT/sheets"
"$G" --rendering-driver opengl3 --resolution 1600x900 --path . --script res://tests/v66deslight/sweep_stills.gd -- --out="$OUT/png" --presets="$(pwd)/tests/v70w8look/presets.json" > "$OUT/sweep.log" 2>&1
grep -E "^SWEEP" "$OUT/sweep.log"
"$G" --headless --path . --script res://tests/v70w8look/sheet.gd -- --in="$OUT/png" --out="$OUT/sheets" 2>&1 | grep W8SHEET
ls "$OUT/sheets"
