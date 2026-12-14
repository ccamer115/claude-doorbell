#!/usr/bin/env bash
# run.sh <label> [KEY=VAL ...]: one headless single-player survival with the SURVIVAL_JOIN.bat switch env (net off, fly-in/drop-in/base drop off),
# ERRSWEEP_SECS of play (default 600); log logs/<label>_sweep.txt, then classify.py. Fiction: a video game. Test code only.
set -uo pipefail
cd "$(dirname "$0")/../.."
label="$1"; shift
G="${GODOT:?GODOT=path}"
mkdir -p logs
while IFS= read -r line; do
  line="${line%$'\r'}"
  [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
done < tools/buildloop/bats_lan/SURVIVAL_JOIN.bat
export REACH_NET_V67=off REACH_FLYIN_V69=off REACH_DROPIN_V67=off REACH_BASEDROP_V67=off REACH_NOGRAB=1
unset REACH_NET_CODE_V67 REACH_NET_NAME_V67
for kv in "$@"; do export "$kv"; done
sd=$(mktemp -d)
REACH_SETTINGS_DIR="$sd/s" REACH_SAVES_ROOT_V53="$sd/v" timeout 1200 "$G" --headless --path . --script res://tests/v70errsweep/sweep.gd > "logs/${label}_sweep.txt" 2>&1
python3 -I tests/v70errsweep/classify.py "logs/${label}_sweep.txt"
