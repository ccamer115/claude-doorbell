#!/bin/bash
# AA1 nav_check.sh: bake the AI walk grids for a props.json with the game's own bake (tools/desert/bake_nav.py), walk every mover type on them
# with the game's own pathfinder (tests/v70navcheck/nav_walk.gd -> fps/v66/desert/nav_desert.gd find_path_cls), and diff the grids vs a base.
#   nav_check.sh <props.json> <out dir> [<base out dir>]       ~3 min on 4 cloud cores (bake ~85 s, walkers ~60 s)
# With a base: the verdict is walk_compare.py (no walker that reached in base may fail; detours over 1.5x listed). Without: every walker must reach.
# Env: TREE (game tree, default /home/user/w/x1), HEIGHT (Rim v4 height_2m.r16, sha 57fd7601), GODOT, MAPDIR (desert_map.json + cover_plan.json;
#      default $TREE/data/v68/ridgefix, the map the game reads with Rim + ridgefix on). Exit 0 = pass, 1 = fail, 2 = bake failed.
# Fiction: a video game.
set -u
P=$(realpath "$1"); O=$(realpath -m "$2"); B=${3:+$(realpath "$3")}
TREE=${TREE:-/home/user/w/x1}; HEIGHT=${HEIGHT:-/tmp/x1/h/height_2m.r16}; GODOT=${GODOT:-/home/user/tc/Godot_v4.7.2-stable_linux.x86_64}
MAPDIR=${MAPDIR:-$TREE/data/v68/ridgefix}; HERE=$(dirname "$(realpath "$0")")
mkdir -p "$O"; cp "$MAPDIR/desert_map.json" "$MAPDIR/cover_plan.json" "$O/"; ln -sf "$HEIGHT" "$O/height_2m.r16"
cp "$P" "$O/props_in.json"; [ -n "${WALK_ONLY:-}" ] || rm -f "$O/nav_index.json"
echo "NAVCHECK props $(sha256sum "$P" | cut -c1-12) height $(sha256sum "$HEIGHT" | cut -c1-12) -> $O"
if [ -n "${WALK_ONLY:-}" ] && [ -f "$O/nav_index.json" ]; then echo "NAVCHECK walk only (bake kept)"; else
( cd "$TREE" && DESERT_DATA_DIR="$O" DESERT_PROPS_IN="$O/props_in.json" python3 -I tools/desert/bake_nav.py ) > "$O/bake.log" 2>&1 || { echo "NAVCHECK bake FAILED"; tail -5 "$O/bake.log"; exit 2; }
tail -1 "$O/bake.log"; fi
( cd "$TREE" && REACH_DESERTRIM_V67=on REACH_RIDGEFIX_V68=on NAV_DIR="$O" NAV_OUT="$O/walk.json" timeout 1800 "$GODOT" --headless --path . --script res://tests/v70navcheck/nav_walk.gd ) > "$O/walk.log" 2>&1; rc=$?
grep "^NAVWALK" "$O/walk.log"
python3 -I "$HERE/nav_diff.py" "$O" $B > "$O/grid.json" && python3 -I -c "
import json,sys; g=json.load(open('$O/grid.json'))
for k,v in g.items(): print('NAVGRID %-8s ring open %9d  main share %.4f%s' % (k, v['ring_open_cells'], v['ring_main_share'], ('  vs base: closed %d (%d m2) opened %d (%d m2)' % (v['closed_vs_base'], v['closed_vs_base_m2'], v['opened_vs_base'], v['opened_vs_base_m2'])) if 'closed_vs_base' in v else ''))"
if [ -n "$B" ]; then python3 -I "$HERE/walk_compare.py" "$O/walk.json" "$B/walk.json"; rc=$?; fi
exit $rc
