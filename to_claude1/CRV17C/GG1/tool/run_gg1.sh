#!/bin/bash
# CRV17C GG1 height-patch harness: every check on one patches JSON. Fiction: a video game.
#   run_gg1.sh <patches.json> <out dir>
# Env: TREE (game tree with GG1_HARNESS.diff applied: tests/v70gg1, tests/v70navcheck, stamptri_v70, bake_nav DESERT_PROPS_IN),
#      HEIGHT (real height_2m.r16; the tree's data/v67/desertrim/height_2m.r16 must be the same file), GODOT, ROUTES (R1 routes.json),
#      AA1 (dir with nav_check.sh + base/ walk.json), GG1_ENTRY (the real ringshape height layer; default the stand-in), SKIP_NAV=1, HULL=1.
# Checks: 0/3/4/5 gg1.py (data), 1 + 2 gg1_ground.gd (switch off identical; collision = drawn = sampler in 3 lay orders),
#         6 gg1_hull.gd (only with HULL=1: GG1_HULL or the synthetic piece), 7 AA1 nav_check on the stamped height vs base.
# Exit 0 = all PASS. The stamped .r16 (72 MB) stays in <out> (scratch): never copy it to sync.
set -u
P=$(realpath "$1"); O=$(realpath -m "$2"); mkdir -p "$O"
HERE=$(dirname "$(realpath "$0")")
TREE=${TREE:?}; HEIGHT=${HEIGHT:?}; GODOT=${GODOT:?}; ROUTES=${ROUTES:?}; AA1=${AA1:-$HERE/aa1}
export REACH_DESERTRIM_V67=on REACH_RIDGEFIX_V68=on
rc=0
python3 -I "$HERE/gg1.py" --tree "$TREE" --height "$HEIGHT" --patches "$P" --routes "$ROUTES" --out "$O" --write-r16 | tee "$O/data.txt" || rc=1
BASE_SHA=$(sha256sum "$HEIGHT" | cut -c1-12)
( cd "$TREE" && GG1_PATCHES="$P" REACH_RINGSHAPE_V70=off GG1_BASE_SHA=$BASE_SHA GG1_OUT="$O/c1.json" timeout 600 "$GODOT" --headless --path . --script res://tests/v70gg1/gg1_ground.gd -- off 2>&1 | grep "^GG1G" ) | tee "$O/c1.txt"
grep -q "^GG1G PASS" "$O/c1.txt" || rc=1
for ord in before after cached; do
  ( cd "$TREE" && GG1_PATCHES="$P" GG1_OUT="$O/c2_$ord.json" timeout 900 "$GODOT" --headless --path . --script res://tests/v70gg1/gg1_ground.gd -- on $ord 2>&1 | grep "^GG1G" ) | tee "$O/c2_$ord.txt"
  grep -q "^GG1G PASS" "$O/c2_$ord.txt" || rc=1
done
if [ -n "${HULL:-}" ]; then
  ( cd "$TREE" && GG1_OUT="$O/c6.json" timeout 600 "$GODOT" --headless --path . --script res://tests/v70gg1/gg1_hull.gd -- synth 2>&1 | grep "^GG1H" ) | tee "$O/c6.txt"
  grep -q "^GG1H PASS" "$O/c6.txt" || rc=1
fi
if [ -z "${SKIP_NAV:-}" ]; then
  TREE="$TREE" HEIGHT="$O/height_2m_stamped.r16" GODOT="$GODOT" timeout 1800 bash "$AA1/nav_check.sh" "$TREE/data/v68/ridgefix/props.json" "$O/nav" "$AA1/base" > "$O/c7.txt" 2>&1
  r7=$?; grep -E "^NAVWALK|^NAVCMP RESULT" "$O/c7.txt"; [ $r7 -eq 0 ] || rc=1
  rm -f "$O/nav/"*.bin
fi
echo "GG1 ALL RESULT $([ $rc -eq 0 ] && echo PASS || echo FAIL)"
exit $rc
