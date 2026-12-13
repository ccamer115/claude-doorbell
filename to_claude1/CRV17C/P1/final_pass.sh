#!/usr/bin/env bash
# CRV17C P1: CUT-LANDED final pass (Claude2, 13 Dec 2026). Fiction: a video game. Tooling only, read-only on the tree.
#   GODOT=<godot> bash final_pass.sh --tree <PC cut tree> --bats <folder with the cut's PLAY_SAFE.bat>
#        [--base <base commit> --stack <stack list>]   (passed to run_all_gates.sh; without them its APPLY row is MISSING)
#        [--docs "<doc1.md> <doc2.md>"]                (default: the L1 player notes + the O3 field guide)
#        [--skip-gates]                               (rows b-c only, ~2 s; the gates take ~12-15 min)
#        [--logs DIR]
# Rows: (a) GATES   = J4 run_all_gates.sh (APPLY PARSE OPCLASH ENVGATE PLAYSAFE OFFDRILL), --allow-missing
#       (b) PSGEN   = make_playsafe.py: PLAY_SAFE off lines regenerated from data + code env reads, diffed against the cut's PLAY_SAFE.bat
#       (c) NAMES   = check_names.py: every REACH_* named in the docs exists in the cut tree
#       (d) one PASS/RED table; exit 0 only if every row that ran is PASS. The generated off lines go to <logs>/PLAY_SAFE_generated.txt.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
TREE=""; BATS=""; BASE=""; STACK=""; DOCS=""; SKIP=0; LOGS=""
while [ $# -gt 0 ]; do
  case "$1" in
    --tree) TREE=$2; shift 2;; --bats) BATS=$2; shift 2;; --base) BASE=$2; shift 2;; --stack) STACK=$2; shift 2;;
    --docs) DOCS=$2; shift 2;; --skip-gates) SKIP=1; shift;; --logs) LOGS=$2; shift 2;;
    *) echo "unknown arg $1"; exit 2;;
  esac
done
[ -n "$TREE" ] && [ -n "$BATS" ] || { echo "usage: see the header"; exit 2; }
PY=${PYTHON:-python3}
PF=/mnt/project-files/CRV17C
DOCS=${DOCS:-"$PF/L1/COSTA_PLAYER_NOTES_v3.md $PF/O3/FIELD_GUIDE_6PM.md"}
LOGS=${LOGS:-$HERE/logs_final_$(date -u +%Y%m%d_%H%M%S)}
mkdir -p "$LOGS"
BAT="$BATS/PLAY_SAFE.bat"
[ -f "$BAT" ] || { echo "no PLAY_SAFE.bat in $BATS"; exit 2; }
declare -a T
add() { T+=("$(printf '%-7s %-8s %s' "$1" "$2" "$3")"); }
if [ $SKIP -eq 0 ]; then
  RAG="$HERE/run_all_gates.sh"; [ -f "$RAG" ] || RAG="$PF/J4/run_all_gates.sh"
  ga=(--tree "$TREE" --bats "$BATS" --allow-missing --logs "$LOGS/gates")
  [ -n "$BASE" ] && ga+=(--base "$BASE") || ga+=(--base HEAD)
  [ -n "$STACK" ] && ga+=(--stack "$STACK")
  bash "$RAG" "${ga[@]}" > "$LOGS/gates.log" 2>&1; rc=$?
  add GATES "$([ $rc -eq 0 ] && echo PASS || echo RED)" "run_all_gates rc $rc: $(grep '^GATE ' "$LOGS/gates.log" | awk '{print $2"="$3}' | tr '\n' ' ')"
else
  add GATES SKIPPED "--skip-gates"
fi
"$PY" -I "$HERE/make_playsafe.py" --tree "$TREE" --bat "$BAT" --out "$LOGS/PLAY_SAFE_generated.txt" > "$LOGS/psgen.log" 2>&1; rc=$?
add PSGEN "$([ $rc -eq 0 ] && echo PASS || echo RED)" "$(tail -1 "$LOGS/psgen.log" | sed 's/^MAKEPLAYSAFE RESULT //'); $(grep -E 'MISSING|NOREADER|EXEMPT_BAD|STRAY' "$LOGS/psgen.log" | awk '{ if ($2=="(bat") print $4" STRAY"; else print $2" "$NF }' | tr '\n' ';')"
# shellcheck disable=SC2086
"$PY" -I "$HERE/check_names.py" --tree "$TREE" $DOCS > "$LOGS/names.log" 2>&1; rc=$?
add NAMES "$([ $rc -eq 0 ] && echo PASS || echo RED)" "$(tail -1 "$LOGS/names.log" | sed 's/^CHECKNAMES RESULT //'); $(grep 'UNKNOWN' "$LOGS/names.log" | awk '{print $2}' | tr '\n' ' ')"
echo "FINALPASS table (logs: $LOGS)"
red=0
for r in "${T[@]}"; do echo "FINALPASS $r"; case "$r" in *" RED "*) red=1;; esac; done
echo "FINALPASS RESULT $([ $red -eq 0 ] && echo PASS || echo RED)"
exit $red
