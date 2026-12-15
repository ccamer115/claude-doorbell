#!/usr/bin/env bash
# JOLT71 PC re-run of row 7.1 (joltbody_v70 + goldenengine_v70). Fiction: a video game. Run from the build tree (v7 applied), quiet PC, nothing else running.
#   bash tests/v70joltbody/PC_ROW_JOLT71.sh            (steps 1-4; about 25 min)
# v2 (JOLT71-PC, 15 Dec, PC HEAD 29f0868c / 40c89b29): row C now FIGHTS (--fight: sides start 120 m apart; the old row's squads started
#   2.5 km apart and walked ~150 m in 120 s, so nobody fired). C0 = fight gauge + its red. E = NATIVESTAMP, platform-aware.
# Pass criteria:
#   C0 des_skirmish --fight 60 s: DESKIRMISH-FIGHT: PASS (shots > 0 and kills > 0); red --control=nofire: DESKIRMISH-FIGHT: FAIL (shots 0)
#   E  NATIVESTAMP: PASS for this platform's binaries; red REACH_NATIVEPLAT_V70=off: RED (other platforms' binaries required); selftest GREEN
#   A  Jolt gauge: JOLTBODY: PASS (exit 0); red REACH_JOLTBODY_V70=off: JOLTBODY: FAIL JB-STATIC (exit 1)
#   B  golden gauge: GOLDENENGINE: PASS; red REACH_GOLDENENGINE_V70=off: FAIL GE-JOLT,GE-SPLIT
#   C  timing (exclusive): des_skirmish 100 soldiers, Jolt + joltbody ON frame mean <= 1.05 x Godot Physics mean (PC 7.1 had 3.56 vs 2.88 ms);
#      Jolt + joltbody OFF should reproduce the old gap (the red)
#   D  goldens on Jolt: check -> 6/6 PASS (flight_tape against tests/golden/data/jolt/, recorded in the cloud from a Jolt run: if the PC's Jolt
#      dump differs, `record --tests flight_tape` in the Jolt copy makes the PC's own, then check again); self-test flight_tape -> SEEN RED.
#      Godot tree: check -> 6/6 PASS as before.
set -uo pipefail
J="${JOLT_COPY_DEST:-$(cd ../../.. && pwd)/Experiments/v63_jolt_copy/source}"
echo "== 0 refresh the Jolt copy ($J)"; bash tools/v63/jolt/jolt_copy.sh refresh && bash tools/v63/jolt/jolt_copy.sh check
G() { local tree="$1" label="$2"; shift 2; ( cd "$tree" && bash tools/v38_godot.sh "${LOCK:-shared}" "$label" "$@" ); }
echo "== A joltbody gauge (Jolt copy)"
G "$J" jb_on --headless --fixed-fps 60 --audio-driver Dummy --script res://tests/v70joltbody/jb_gauge.gd | grep -E "^\[|JOLTBODY"
REACH_JOLTBODY_V70=off G "$J" jb_off --headless --fixed-fps 60 --audio-driver Dummy --script res://tests/v70joltbody/jb_gauge.gd | grep -E "JOLTBODY:"
echo "== B goldenengine gauge"
( cd "$J" && python -I tests/v70goldenengine/ge_gauge.py; REACH_GOLDENENGINE_V70=off python -I tests/v70goldenengine/ge_gauge.py | tail -1 )
echo "== C0 fight gauge + red"
G . sk_fight --headless --fixed-fps 60 --audio-driver Dummy --script res://tests/v66desert/des_skirmish.gd -- --n=100 --secs=60 --seed=1 --fight | grep -E "DESKIRMISH done|^DESKIRMISH-FIGHT"
G . sk_nofire --headless --fixed-fps 60 --audio-driver Dummy --script res://tests/v66desert/des_skirmish.gd -- --n=100 --secs=60 --seed=1 --fight --control=nofire | grep -E "^DESKIRMISH-FIGHT"
echo "== C timing (exclusive): Godot, Jolt ON, Jolt OFF"
for row in "godot:.:" "jolt_on:$J:on" "jolt_off:$J:off"; do
  IFS=: read -r name tree sw <<< "$row"
  REACH_JOLTBODY_V70="${sw:-on}" LOCK=exclusive G "$tree" "sk_$name" --headless --fixed-fps 60 --audio-driver Dummy --script res://tests/v66desert/des_skirmish.gd -- --n=100 --secs=120 --seed=1 --perf --fight | grep -E "DESKIRMISH perf|^DESKIRMISH-FIGHT" | sed "s/^/$name: /"
done
echo "== D goldens"
( cd "$J" && python -I tests/golden/run_golden.py check && python -I tests/golden/run_golden.py self-test --tests flight_tape )
python -I tests/golden/run_golden.py check
echo "== E nativestamp (platform-aware) + red + selftest"
python -I tools/v70/nativestamp/native_stamp.py check . | tail -2
REACH_NATIVEPLAT_V70=off python -I tools/v70/nativestamp/native_stamp.py check . | tail -2
python -I tools/v70/nativestamp/native_stamp.py selftest | tail -1
