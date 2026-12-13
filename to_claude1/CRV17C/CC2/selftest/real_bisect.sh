#!/usr/bin/env bash
# CC2 real-game selftest: bisect.py driven by real_repro.sh answers until DONE. usage: real_bisect.sh <tree>. Fiction: a video game.
set -uo pipefail
K="$(cd "$(dirname "$0")/.." && pwd)"; tree="$1"
export BISECT_STATE=$(mktemp) BISECT_OUT=$(mktemp -d); rm -f "$BISECT_STATE"
python3 -I "$K/bisect.py" start | head -1
for i in $(seq 1 10); do
  python3 -I - "$BISECT_STATE" <<'PY' && break
import json,sys; s=json.load(open(sys.argv[1])); sys.exit(0 if s.get("done") else 1)
PY
  if bash "$K/selftest/real_repro.sh" "$tree" "$BISECT_OUT/BISECT_ROUND.env"; then a=still; else a=gone; fi
  python3 -I "$K/bisect.py" $a | grep -E "^BISECT (round|DONE)"
done
