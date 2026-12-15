#!/usr/bin/env bash
# S7 leanjoin_v70 gauge: ON must PASS; the red (REACH_LEANJOIN_V70=off) must FAIL. Usage: GODOT=godot tests/v70leanjoin/run.sh
set -uo pipefail
cd "$(dirname "$0")/../.."
G="${GODOT:-godot}"
REACH_LEANJOIN_V70= "$G" --headless --path . -s res://tests/v70leanjoin/g_leanjoin.gd 2>&1 | grep -e '^LJROW' -e '^LEANJOIN' -e 'SCRIPT ERROR'
on=${PIPESTATUS[0]}
out=$(REACH_LEANJOIN_V70=off "$G" --headless --path . -s res://tests/v70leanjoin/g_leanjoin.gd 2>&1 | grep -e '^LJROW' -e '^LEANJOIN')
echo "$out" | sed 's/^/RED /'
redfail=0; echo "$out" | grep -q '^LEANJOIN FAIL' && redfail=1
[ "$on" = 0 ] && [ "$redfail" = 1 ] && { echo "LEANJOIN GAUGE GREEN"; exit 0; }   # TESTSKIP-OK: exit 0 only when the on run passed and the red failed (the FAIL text above is the red arm)
echo "LEANJOIN GAUGE RED (on rc $on, red failed $redfail)"; exit 1
