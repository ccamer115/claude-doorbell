#!/usr/bin/env bash
# c2_pair.sh <label> <port> [KEY=VAL ...]: host + headless joiner on 127.0.0.1 with the SURVIVAL_JOIN.bat env; extra KEY=VAL go to both. Logs logs/<label>_host.txt, _join.txt
set -uo pipefail
cd "$(dirname "$0")/../.."
label="$1"; port="$2"; shift 2
G="${GODOT:?GODOT=path}"
mkdir -p logs
while IFS= read -r line; do
  line="${line%$'\r'}"
  [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
done < tools/buildloop/bats_lan/SURVIVAL_JOIN.bat
for kv in "$@"; do export "$kv"; done
unset REACH_NET_NAME_V67
export REACH_NOGRAB=1 REACH_NET_PORT_V67="$port"
sd=$(mktemp -d)
( export REACH_SETTINGS_DIR="$sd/h" REACH_SAVES_ROOT_V53="$sd/hs" REACH_NET_V67=host REACH_NET_CODE_V67= REACH_NET_NAME_V67=Host
  exec timeout 2400 "$G" --headless --path . --script res://tests/v70netpair/soak_pair.gd ) > "logs/${label}_host.txt" 2>&1 &
hp=$!
for i in $(seq 1 600); do grep -q "SOAK host loaded" "logs/${label}_host.txt" 2>/dev/null && break; sleep 1; done
( export REACH_SETTINGS_DIR="$sd/j" REACH_SAVES_ROOT_V53="$sd/js" REACH_NET_V67=join REACH_NET_CODE_V67="127.0.0.1:$port" REACH_NET_NAME_V67=Friend
  exec timeout 2400 "$G" --headless --path . --script res://tests/v70netpair/soak_pair.gd ) > "logs/${label}_join.txt" 2>&1 &
jp=$!
python3 -I "$(dirname "$0")/rss_sample.py" "logs/${label}_rss.txt" $hp $jp &
sp=$!
wait $hp $jp
sleep 3; kill $sp 2>/dev/null; cat "logs/${label}_rss.txt"
grep -h "^SOAK" "logs/${label}_host.txt" "logs/${label}_join.txt"
