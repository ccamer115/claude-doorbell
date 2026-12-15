#!/usr/bin/env bash
# aa7_load.sh <label> <port> <joiners> [KEY=VAL ...]: AA7 load-time probe: host + N headless joiners on 127.0.0.1 (SURVIVAL_JOIN.bat env).
# AA7_COLD=1 drops the OS file cache before the launch and gives every process a fresh settings/saves dir (cold); otherwise the dirs in
# /tmp/aa7_dirs are reused (warm). AA7_STAGGER=<s> between joiner launches (default 0 = everyone launches together, as at a LAN night).
# AA7_PACK=<pck> runs host and joiners from an exported pack (binary scripts, as the PC build ships) instead of the source tree.
# Logs logs/aa7_<label>_{host,j<n>}.txt (AA7 + LOADLEDGER lines only).
set -uo pipefail
cd "$(dirname "$0")/../.."
label="$1"; port="$2"; nj="$3"; shift 3
G="${GODOT:?GODOT=path}"
mkdir -p logs
while IFS= read -r line; do line="${line%$'\r'}"
  [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
done < tools/buildloop/bats_lan/SURVIVAL_JOIN.bat
for kv in "$@"; do export "$kv"; done
unset REACH_NET_NAME_V67; export REACH_NOGRAB=1 REACH_NET_PORT_V67="$port" AA7_N="$nj"
sd=/tmp/aa7_dirs
if [ "${AA7_COLD:-0}" = 1 ]; then rm -rf "$sd"; sync; echo 3 > /proc/sys/vm/drop_caches 2>/dev/null && echo "AA7 cold: OS file cache dropped" || echo "AA7 cold: could not drop the OS file cache (fresh dirs only)"; fi
mkdir -p "$sd"
F='^AA7|^LOADLEDGER|SCRIPT ERROR|NET join'
( export REACH_SETTINGS_DIR="$sd/h" REACH_SAVES_ROOT_V53="$sd/hs" REACH_NET_V67=host REACH_NET_CODE_V67= REACH_NET_NAME_V67=Host AA7_T0=$(date +%s%3N)
  exec timeout 900 "$G" --headless ${AA7_PACK:+--main-pack "$AA7_PACK"} ${AA7_PACK:---path .} --script res://tests/v70aa7/aa7_probe.gd ) 2>&1 | grep -a -E --line-buffered "$F" > "logs/aa7_${label}_host.txt" &
for i in $(seq 1 600); do grep -q "AA7 host ready" "logs/aa7_${label}_host.txt" 2>/dev/null && break; sleep 0.5; done
for j in $(seq 1 "$nj"); do
  ( export REACH_SETTINGS_DIR="$sd/j$j" REACH_SAVES_ROOT_V53="$sd/js$j" REACH_NET_V67=join REACH_NET_CODE_V67="127.0.0.1:$port" REACH_NET_NAME_V67="Friend$j" AA7_T0=$(date +%s%3N)
    exec timeout 900 "$G" --headless ${AA7_PACK:+--main-pack "$AA7_PACK"} ${AA7_PACK:---path .} --script res://tests/v70aa7/aa7_probe.gd ) 2>&1 | grep -a -E --line-buffered "$F" > "logs/aa7_${label}_j$j.txt" &
  sleep "${AA7_STAGGER:-0}"
done
wait
grep -h "^AA7 " logs/aa7_${label}_j*.txt | grep -e "controls a body" -e watchdog
