#!/usr/bin/env bash
# CRV17C J4: one-command cut gate runner (Claude2, 13 Dec 2026). Fiction: a video game. Tooling only.
# Runs, in order: APPLY (the stack applies on the base and gives exactly the cut tree), PARSE (I5), OPCLASH (I4), ENVGATE (I3),
# PLAYSAFE (I2) and OFFDRILL (J1), then prints one PASS/RED table. Exit 0 = every row PASS.
#
#   GODOT=<godot> bash run_all_gates.sh --tree <cut tree, stack committed> --base <base commit, 8d973774 or its local sha>
#        --bats <folder with PLAY_SAFE.bat and the cut's other bats> [--stack <list file: one diff path per line, in apply order>]
#        [--j1 "<J1 drill command>"] [--allow-missing] [--jobs N] [--logs DIR]
#
# A row that cannot run (no --stack list, no J1 drill found) is MISSING. MISSING counts as RED unless --allow-missing.
# J1 drill: --j1 "<cmd>" or env J1_DRILL, else <tree>/tools/v70/cut/offdrill.sh if present. It is run from the tree with
#   TREE BASE BATS GODOT in its environment and must exit 0 for PASS.
# Gate tools: opclash.py and envgate.py are read from the tree (tools/v70/cut, from I4 and I3). playsafe_gate.py and
#   stack_parse_gate.sh are taken from the tree's tools/v70/cut if there, else from gates/ next to this script.
# Expected runtime (cloud, 4 cores, Godot 4.7.2 headless): APPLY ~20 s, PARSE ~6-9 min (one --import ~5 min if the tree was never
#   imported, then ~230 --check-only runs at 3 jobs), OPCLASH <1 s, ENVGATE ~3 s, PLAYSAFE ~3-4 min (52 one-switch Godot probes),
#   OFFDRILL = the J1 drill's own time. Total ~12-15 min without J1. A PC with an imported tree is faster.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
TREE=""; BASE=""; BATS=""; STACK=""; J1=${J1_DRILL:-}; ALLOW=0; JOBS=3; LOGS=""
while [ $# -gt 0 ]; do
  case "$1" in
    --tree) TREE=$2; shift 2;; --base) BASE=$2; shift 2;; --bats) BATS=$2; shift 2;; --stack) STACK=$2; shift 2;;
    --j1) J1=$2; shift 2;; --allow-missing) ALLOW=1; shift;; --jobs) JOBS=$2; shift 2;; --logs) LOGS=$2; shift 2;;
    *) echo "unknown arg $1"; exit 2;;
  esac
done
G=${GODOT:-godot}
PY=${PYTHON:-python3}
[ -n "$TREE" ] && [ -n "$BASE" ] && [ -n "$BATS" ] || { echo "usage: see the header"; exit 2; }
TREE=$(cd "$TREE" && pwd); BATS=$(cd "$BATS" && pwd)
[ -n "$STACK" ] && [ -f "$STACK" ] && STACK=$(cd "$(dirname "$STACK")" && pwd)/$(basename "$STACK")
LOGS=${LOGS:-$TREE/../gates_logs_$(date -u +%Y%m%d_%H%M%S)}
mkdir -p "$LOGS"; LOGS=$(cd "$LOGS" && pwd)
tool() { if [ -f "$TREE/tools/v70/cut/$1" ]; then echo "$TREE/tools/v70/cut/$1"; elif [ -f "$HERE/gates/$1" ]; then echo "$HERE/gates/$1"; else echo ""; fi; }
ROWS=()
row() {  # name verdict seconds note
  ROWS+=("$(printf '%-9s %-8s %6ss  %s' "$1" "$2" "$3" "$4")")
  printf 'GATE %-9s %-8s %6ss  %s\n' "$1" "$2" "$3" "$4"
}
run() {  # name log cmd...   -> PASS / RED by exit code
  local n=$1 log=$2; shift 2
  local t0=$(date +%s)
  ( "$@" ) > "$log" 2>&1
  local rc=$? t=$(( $(date +%s) - t0 ))
  local last=$(grep -v '^\s*$' "$log" | tail -1 | cut -c1-110)
  if [ $rc = 0 ]; then row "$n" PASS "$t" "$last"; else row "$n" RED "$t" "rc $rc: $last"; fi
}
cd "$TREE" || exit 2
git rev-parse --verify -q "$BASE^{commit}" >/dev/null || { echo "base $BASE is not a commit in $TREE"; exit 2; }
if [ -n "$(git status --porcelain --untracked-files=no -- . ':!*.uid')" ]; then echo "NOTE: $TREE has uncommitted changes; PARSE reads HEAD's file list, APPLY compares HEAD"; fi

# 1 APPLY: the stack list applies on a clean base checkout, in order, and the result equals HEAD (*.uid and .godot ignored)
apply_check() {
  local wt; wt=$(mktemp -d); git worktree add -q --detach "$wt" "$BASE" || return 3
  local bad=0
  while IFS= read -r p; do
    p=${p%%#*}; p=$(echo "$p" | xargs); [ -z "$p" ] && continue
    if (cd "$wt" && git apply --exclude='*.uid' "$p" 2>/dev/null); then echo "OK    $p"
    elif (cd "$wt" && git apply --3way --exclude='*.uid' "$p" 2>/dev/null); then echo "3WAY  $p"
    else echo "FAIL  $p"; bad=1; fi
    (cd "$wt" && git add -A >/dev/null 2>&1)   # --3way needs the earlier patches in the index
  done < "$STACK"
  (cd "$wt" && git add -A && git -c user.email=g@x -c user.name=gate commit -qm stack >/dev/null)
  local diff; diff=$(git diff --name-only "$(git -C "$wt" rev-parse HEAD)" HEAD -- . ':!*.uid' ':!.godot')
  git worktree remove --force "$wt"
  if [ -n "$diff" ]; then echo "TREE DIFFERS from base + stack in:"; echo "$diff" | head -40; bad=1; fi
  [ $bad = 0 ] && echo "APPLY all clean, the result equals the cut tree" || echo "APPLY failed"
  return $bad
}
if [ -n "$STACK" ] && [ -f "$STACK" ]; then run APPLY "$LOGS/apply.log" apply_check
else row APPLY MISSING 0 "no --stack list given"; fi

# 2 PARSE (I5)
PG=$(tool stack_parse_gate.sh)
if [ -n "$PG" ]; then run PARSE "$LOGS/parse.log" env GODOT="$G" bash "$PG" "$TREE" "$BASE" "$JOBS"
else row PARSE MISSING 0 "stack_parse_gate.sh not found"; fi

# 3 OPCLASH (I4)
OC=$(tool opclash.py)
if [ -n "$OC" ]; then run OPCLASH "$LOGS/opclash.log" $PY -I "$OC" --root "$TREE"
else row OPCLASH MISSING 0 "tools/v70/cut/opclash.py not in the tree (I4 patch)"; fi

# 4 ENVGATE (I3), V70 scope, against the cut's bats
EG=$(tool envgate.py)
if [ -n "$EG" ]; then run ENVGATE "$LOGS/envgate.log" $PY -I "$EG" --root "$TREE" --bats "$BATS" --scope v70
else row ENVGATE MISSING 0 "tools/v70/cut/envgate.py not in the tree (I3 patch)"; fi

# 5 PLAYSAFE (I2): static + one Godot probe per switch
PS=$(tool playsafe_gate.py)
if [ -n "$PS" ] && [ -f "$BATS/PLAY_SAFE.bat" ]; then
  OTHER=(); for b in "$BATS"/*.bat; do [ "$(basename "$b")" = PLAY_SAFE.bat ] || OTHER+=("$b"); done
  run PLAYSAFE "$LOGS/playsafe.log" $PY -I "$PS" "$TREE" "$BATS/PLAY_SAFE.bat" --base "$BASE" --godot "$G" ${OTHER[@]:+--other "${OTHER[@]}"}
else row PLAYSAFE MISSING 0 "playsafe_gate.py or $BATS/PLAY_SAFE.bat not found"; fi

# 6 OFFDRILL (J1)
[ -z "$J1" ] && [ -f "$TREE/tools/v70/cut/offdrill.sh" ] && J1="bash $TREE/tools/v70/cut/offdrill.sh"
if [ -n "$J1" ]; then run OFFDRILL "$LOGS/offdrill.log" env TREE="$TREE" BASE="$BASE" BATS="$BATS" GODOT="$G" bash -c "$J1"
else row OFFDRILL MISSING 0 "no J1 drill (--j1, J1_DRILL or tools/v70/cut/offdrill.sh)"; fi

echo
echo "=== CUT GATES: $TREE (HEAD $(git rev-parse --short HEAD), base $BASE), logs $LOGS"
printf '%s\n' "${ROWS[@]}"
nred=$(printf '%s\n' "${ROWS[@]}" | grep -c ' RED ')
nmiss=$(printf '%s\n' "${ROWS[@]}" | grep -c ' MISSING ')
if [ "$nred" = 0 ] && { [ "$nmiss" = 0 ] || [ "$ALLOW" = 1 ]; }; then
  echo "ALLGATES PASS ($nmiss missing$([ "$nmiss" != 0 ] && echo ', allowed'))"; exit 0
else
  echo "ALLGATES RED ($nred red, $nmiss missing)"; exit 1
fi
