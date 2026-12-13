#!/usr/bin/env bash
# CRV17C Y1: RINGGATES one command (Claude2, 13 Dec 2026), final_pass style. Fiction: a video game. Cloud only, read-only on the tree.
#   bash run_ring_gates.sh --tree <cut tree> --height <real Rim height_2m.r16>
#        [--diff <ringshape diff>]...      applied to a hard-link copy of the tree (the tree itself is never touched)
#        [--add-props <props.json>]...     extra props (same fields as props.json) laid over the tree's props
#        [--props <props.json>]            replace the tree's data/v68/ridgefix/props.json
#        [--routes <R1 routes.json>]       R1 mode (Claude1 20:01Z): path rules on the R1 routes instead of the 16 entry-point spokes
#        [--skip-red] [--logs DIR]
# Rows: (a) CAND  = ring_gates.py on the candidate (tree + diffs + props): every wave type reaches Anvil, every vehicle gate >= 28 m
#       (b) REDW  = the same candidate + a closed planted wall at r 1,000 m: must FAIL (the gauge still sees a wall)
#       (c) REDG  = the same candidate + a planted wall at r 600 m (inside the ring's rock belts) with one 20 m gap: the 3 vehicle width gates must FAIL
#       (d) DELTA = base tree (ring switches off) vs candidate: RED if the candidate makes a NEW vehicle route under 28 m (only with a candidate change)
#       (e) one PASS/RED table; exit 0 only if every row is PASS (CAND passes, both reds fail as they should, no new narrows). ~1 min per row (4 cores).
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
TREE=""; HEIGHT=""; SKIPRED=0; LOGS=""; declare -a DIFFS=(); declare -a XA=()
while [ $# -gt 0 ]; do
  case "$1" in
    --tree) TREE=$2; shift 2;; --height) HEIGHT=$2; shift 2;; --diff) DIFFS+=("$2"); shift 2;;
    --add-props) XA+=(--add-props "$(realpath "$2")"); shift 2;; --props) XA+=(--props "$(realpath "$2")"); shift 2;;
    --routes) XA+=(--routes "$(realpath "$2")"); shift 2;;
    --skip-red) SKIPRED=1; shift;; --logs) LOGS=$2; shift 2;;
    *) echo "unknown arg $1"; exit 2;;
  esac
done
[ -n "$TREE" ] && [ -n "$HEIGHT" ] || { echo "usage: see the header"; exit 2; }
PY=${PYTHON:-python3}
"$PY" -c "import numpy, scipy" 2>/dev/null || { echo "needs numpy + scipy (pip install scipy)"; exit 2; }
TREE=$(realpath "$TREE"); HEIGHT=$(realpath "$HEIGHT")
LOGS=${LOGS:-$HERE/logs_ringgates_$(date -u +%Y%m%d_%H%M%S)}
mkdir -p "$LOGS"; LOGS=$(realpath "$LOGS")
T2="$TREE"
if [ ${#DIFFS[@]} -gt 0 ]; then
  T2=$(mktemp -d /tmp/ringgates_tree.XXXXXX)
  cp -al "$TREE/." "$T2/" 2>/dev/null || cp -a "$TREE/." "$T2/"
  for d in "${DIFFS[@]}"; do
    # git apply replaces whole files (new inode), so the hard links back to the real tree are never written through
    (cd "$T2" && git apply --whitespace=nowarn "$(realpath "$d")") > "$LOGS/apply_$(basename "$d").log" 2>&1 \
      || { echo "DIFF $(basename "$d") does not apply (see $LOGS)"; echo "RINGGATES ALL RESULT RED"; exit 1; }
  done
fi
declare -a T
add() { T+=("$(printf '%-5s %-5s %s' "$1" "$2" "$3")"); }
G=("$PY" -I "$HERE/ring_gates.py" --tree "$T2" --height "$HEIGHT" "${XA[@]}")
"${G[@]}" --json "$LOGS/cand.json" --png "$LOGS/cand_wraith_widths.png" > "$LOGS/cand.log" 2>&1; rc=$?
add CAND "$([ $rc -eq 0 ] && echo PASS || echo RED)" "$(grep '^RINGGATES RESULT' "$LOGS/cand.log" | sed 's/^RINGGATES RESULT: //'); $(grep '^FAIL' "$LOGS/cand.log" | cut -c6- | cut -d: -f1 | tr '\n' ';')"
if [ $SKIPRED -eq 0 ]; then
  "${G[@]}" --plant-wall 1000 --json "$LOGS/redw.json" > "$LOGS/redw.log" 2>&1; rcw=$?
  "${G[@]}" --plant-wall 600:20@0 --json "$LOGS/redg.json" > "$LOGS/redg.log" 2>&1; rcg=$?
  while IFS='|' read -r row verdict txt; do add "$row" "$verdict" "$txt"; done < <("$PY" -I - "$LOGS/redw.json" "$LOGS/redg.json" "$rcw" "$rcg" <<'PYEOF'
import json, sys
w, g = (json.load(open(p))["gates"] for p in sys.argv[1:3])
rcw, rcg = sys.argv[3:5]
ring = lambda gs, types: [x for x in gs if x["gate"].split(" ")[0] in types and ("reach" in x["gate"] or "R1 routes" in x["gate"])]
vw = lambda gs: [x for x in gs if x["gate"].split(" ")[0] in ("tanks", "light", "hover") and ("min gate width" in x["gate"] or "R1 routes" in x["gate"])]
a = ring(w, ("tanks", "light", "foot", "hover")); nf = sum(not x["pass"] for x in a)
print(f"REDW|{'PASS' if rcw != '0' and a and nf == len(a) else 'RED'}|closed wall r 1000: rc {rcw}, {nf}/{len(a)} ring wave-type gates refused (want all)")
b = vw(g); nf = sum(not x["pass"] for x in b); fo = [x for x in g if x["gate"].startswith("foot ") and ("reach" in x["gate"] or "R1" in x["gate"])]
print(f"REDG|{'PASS' if rcg != '0' and b and nf == len(b) else 'RED'}|one 20 m gap in a wall at r 600: rc {rcg}, {nf}/{len(b)} vehicle width gates FAIL (want all); foot {'passes' if fo and fo[0]['pass'] else 'fails'} (info)")
PYEOF
)
else
  add REDW SKIP "--skip-red"; add REDG SKIP "--skip-red"
fi
# (d) DELTA: the base tree (no diffs, no extra props, ring switches off) vs the candidate, per entry point and vehicle class:
#     RED when the candidate narrows any route below 28 m that is >= 28 m today (a gate the ring itself made). Runs only when there is a candidate change.
NCH=0; for x in "${XA[@]}"; do case "$x" in --add-props|--props) NCH=1;; esac; done
if [ ${#DIFFS[@]} -gt 0 ] || [ $NCH -eq 1 ] || [ -n "${REACH_RINGSHAPE_V70:-}${REACH_RINGTOR_V70:-}" ]; then
  declare -a RT=(); for ((i=0; i<${#XA[@]}; i++)); do [ "${XA[$i]}" = "--routes" ] && RT=(--routes "${XA[$((i+1))]}"); done
  REACH_RINGSHAPE_V70=off REACH_RINGTOR_V70=off "$PY" -I "$HERE/ring_gates.py" --tree "$TREE" --height "$HEIGHT" "${RT[@]}" --json "$LOGS/base.json" > "$LOGS/base.log" 2>&1
  dl=$("$PY" -I - "$LOGS/base.json" "$LOGS/cand.json" <<'PYEOF'
import json, sys
b, c = (json.load(open(p)) for p in sys.argv[1:3])
new, old = [], []
if "r1_routes" in c:
    key = lambda o: (o["route"], o["type"])
    bb = {key(o): o for o in b.get("r1_routes", [])}
    for o in c["r1_routes"]:
        ob = bb.get(key(o))
        if ob is None:
            continue
        if not o["pass"] and ob["pass"]: new.append(f"{o['type']}@{o['route']}:{ob['gate_w_m']:g}->{o['gate_w_m']:g}{'' if o['reach'] else ' no-reach'}")
        elif not o["pass"]: old.append(f"{o['type']}@{o['route']}:{o['gate_w_m']:g}")
    print(("RED" if new else "PASS") + " routes the candidate breaks: " + (" ".join(new) or "none") + "; already failing in the base: " + (" ".join(old) or "none"))
    sys.exit(0)
for wt in ("tanks", "light", "hover"):
    for rb, rc in zip(b["routes"][wt]["rows"], c["routes"][wt]["rows"]):
        wb, wc = rb["gate_w_m"] or 0, rc["gate_w_m"] or 0
        if wc < 28 and wb >= 28: new.append(f"{wt}@{rb['bearing']:g}:{wb:g}->{wc:g}")
        elif wc < 28: old.append(f"{wt}@{rb['bearing']:g}:{wc:g}")
print(("RED" if new else "PASS") + " new sub-28 m routes: " + (" ".join(new) or "none") + "; already under 28 m in the base: " + (" ".join(old) or "none"))
PYEOF
)
  add DELTA "$(echo "$dl" | cut -d' ' -f1)" "$(echo "$dl" | cut -d' ' -f2-)"
fi
[ "$T2" != "$TREE" ] && rm -rf "$T2"
echo "RINGGATES table (logs $LOGS):"
grep -E '^(ROUTES|R1 |BEETLES|PASS|FAIL|INFO|N/A|NOTE)' "$LOGS/cand.log" | sed 's/^/  cand  /'
red=0
for r in "${T[@]}"; do echo "$r"; echo "$r" | grep -qE '^\S+ +RED' && red=1; done
echo "RINGGATES ALL RESULT $([ $red -eq 0 ] && echo PASS || echo RED)"
exit $red
