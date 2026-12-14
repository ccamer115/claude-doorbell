#!/usr/bin/env bash
# J-20261214-27 PC ring re-bake (ringstrip_v70 + ringcover_v70). Run in the PC tree (main with the J-08 F2 + F4 v33 diffs + this diff), Git Bash.
# Needs the LIVE ridgefix height: data/v68/ridgefix/height_2m.r16 (sha 5e9edd82..., as data/v68/ridgefix/desert_map.json says). ~3 min.
#   GODOT=<Godot 4.7.2> bash tests/v70ringbake/pc_ringbake.sh
# Steps: 1 merge (F2's 744 moves + F4's 638 clumps onto ridgefix props, y from the live height) 2 bake_nav into data/v70/ringcover/
# 3 stamp 4 gauges (ringstrip 744/744 through the bake, RC-1..RC-8, desert boot reads the ringcover folder) 5 the red (env off -> ridgefix).
# Exit 0 = every step green. The baked files stay in data/v70/ringcover/ (gitignored, like data/v68/ridgefix's nav bins): ship them with the build.
# Fiction: a video game.
set -uo pipefail
cd "$(dirname "$0")/../.."
G="${GODOT:?GODOT=path to Godot 4.7.2}"
PY="${PYTHON:-python}"
fail=0
step() { echo "== $*"; }
step "1 merge"; $PY -I tools/desert/ringcover_v70.py merge || exit 1
cp data/v68/ridgefix/cover_plan.json data/v70/ringcover/cover_plan.json
step "2 bake_nav (DESERT_PROPS_IN)"; DESERT_DATA_DIR=data/v70/ringcover DESERT_PROPS_IN=data/v70/ringcover/props.json $PY -I tools/desert/bake_nav.py || exit 1
step "3 stamp"; $PY -I tools/desert/ringcover_v70.py stamp || exit 1
rm -f data/v70/ringcover/height_2m.r16   # merge's copy for the bake only; the game reads data/v68/ridgefix's
export REACH_DESERTRIM_V67=on REACH_RIDGEFIX_V68=on
unset REACH_RINGSTRIP_V70 REACH_RINGCOVER_V70
step "4a ringstrip gauge (data ON, through the bake)"; "$G" --headless --path . -s res://tests/v70ringstrip/ringstrip_gauge.gd 2>&1 | grep -E "^RINGSTRIP" | tee /tmp/rb_rs.txt
grep -q "moved=744/744 wrong=0 on_pad=0 -> PASS" /tmp/rb_rs.txt || fail=1
step "4b RC-1..RC-8"; "$G" --headless --path . -s res://tests/v70ringcover/ri_ringcover.gd 2>&1 | grep -E "RINGCOVER (RC|RESULT)" | tee /tmp/rb_rc.txt
grep -q "RC-8 PASS" /tmp/rb_rc.txt && grep -q "RESULT PASS" /tmp/rb_rc.txt || fail=1
step "4c boot"; "$G" --headless --fixed-fps 60 --path . -s res://tests/v70ringbake/ri_boot.gd 2>&1 | grep -E "^RINGBOOT" | tee /tmp/rb_boot.txt
grep -q "props res://data/v70/ringcover/props.json nav res://data/v70/ringcover/nav_soldier.bin ringcover on true" /tmp/rb_boot.txt || fail=1
step "5 red: PLAY_SAFE off lines"; REACH_RINGSTRIP_V70=off REACH_RINGCOVER_V70=off "$G" --headless --path . -s res://tests/v70ringstrip/ringstrip_gauge.gd 2>&1 | grep -E "^RINGSTRIP GAUGE" | tee /tmp/rb_red.txt
grep -q "moved=0/744" /tmp/rb_red.txt || fail=1
echo "RINGBAKE PC $([ $fail = 0 ] && echo PASS || echo FAIL)"
exit $fail
