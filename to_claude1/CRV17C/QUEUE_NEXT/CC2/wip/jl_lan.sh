#!/usr/bin/env bash
# jl_lan.sh <label> <port> <joiners> [KEY=VAL ...]: S7 JOINERLEAN probe: host + N headless joiners on 127.0.0.1, SURVIVAL_JOIN.bat env;
# extra KEY=VAL go to every process; JLENV<j>="K=V ..." to joiner j only (JLW="1 2" makes joiners 1 and 2 windowed: Xvfb + llvmpipe GL compatibility, for draw counts). Logs logs/jl_<label>_*.txt.
set -uo pipefail
cd "$(dirname "$0")/../.."
label="$1"; port="$2"; nj="$3"; shift 3
G="${GODOT:?GODOT=path}"
mkdir -p logs
while IFS= read -r line; do line="${line%$'\r'}"
  [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
done < tools/buildloop/bats_lan/SURVIVAL_JOIN.bat
for kv in "$@"; do export "$kv"; done
unset REACH_NET_NAME_V67; export REACH_NOGRAB=1 REACH_NET_PORT_V67="$port" JL_N="$nj"
sd=$(mktemp -d)
F='^JL|LOADLEDGER |SCRIPT ERROR|NET join|^ +at: '
( export REACH_SETTINGS_DIR="$sd/h" REACH_SAVES_ROOT_V53="$sd/hs" REACH_NET_V67=host REACH_NET_CODE_V67= REACH_NET_NAME_V67=Host
  exec timeout 2400 "$G" --headless --path . --script res://tests/v70joinerlean/jl_probe.gd ) 2>&1 | grep -a -E --line-buffered "$F" > "logs/jl_${label}_host.txt" &
rdy="JL host ready"; [[ "${JL_LATE:-}" == 1 ]] && rdy="JL host late ready"   # CC2: late joiners launch once the host is in the game with its field
for i in $(seq 1 1500); do grep -q "$rdy" "logs/jl_${label}_host.txt" 2>/dev/null && break; sleep 1; done
for j in $(seq 1 "$nj"); do
  ( export REACH_SETTINGS_DIR="$sd/j$j" REACH_SAVES_ROOT_V53="$sd/js$j" REACH_NET_V67=join REACH_NET_CODE_V67="127.0.0.1:$port" REACH_NET_NAME_V67="Friend$j"
    ev="JLENV$j"; for kv in ${!ev:-}; do export "$kv"; done   # JLENV<j>="K=V ...": env for joiner j only (the lean arm)
    if [[ " ${JLW:-0} " == *" $j "* ]]; then
      export JL_TAG=-windowed
      exec timeout 2400 xvfb-run -a -s "-screen 0 1280x720x24" "$G" --rendering-method gl_compatibility --rendering-driver opengl3 --path . --script res://tests/v70joinerlean/jl_probe.gd
    fi
    exec ${JLNICE:+nice -n 19} timeout 2400 "$G" --headless --path . --script res://tests/v70joinerlean/jl_probe.gd ) 2>&1 | grep -a -E --line-buffered "$F" > "logs/jl_${label}_j$j.txt" &
  sleep 3
done
( while pgrep -f jl_probe.gd >/dev/null; do echo "JLRSS $(date -u +%H:%M:%S) $(top -b -n 2 -d 2 -c -w 400 | awk '/jl_probe.gd/ && !/xvfb-run|timeout|awk/' | tail -n "$((nj + 1))" | awk '{printf "%s%%/%.0fMB ", $9, $6/1024}')"; sleep 13; done ) > "logs/jl_${label}_rss.txt" &
wait
grep -h "^JLMEM\|^JLDRAW\|^JLRES" logs/jl_${label}_*.txt
