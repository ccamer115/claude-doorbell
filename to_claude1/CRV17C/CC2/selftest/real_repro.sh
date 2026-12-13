#!/usr/bin/env bash
# CC2 real-game repro (cloud selftest): boot the desert as a LAN host (I7 soak_pair.gd) with the round's env, until "SOAK host loaded" (max 300 s),
# then stop; exit 0 = the bug showed (the planted push_error line), 1 = it did not. usage: real_repro.sh <tree> <BISECT_ROUND.env>. Fiction: a video game.
set -uo pipefail
tree="$1"; envf="$2"; G="${GODOT:?GODOT=path}"
cd "$tree"
while IFS= read -r line; do line="${line%$'\r'}"
  [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
done < tools/buildloop/bats_lan/SURVIVAL_JOIN.bat
for kv in $(cat "$envf"); do export "$kv"; done
sd=$(mktemp -d); log="$sd/host.txt"
( export REACH_NOGRAB=1 REACH_NET_PORT_V67=47990 REACH_SETTINGS_DIR="$sd/h" REACH_SAVES_ROOT_V53="$sd/hs" REACH_NET_V67=host REACH_NET_CODE_V67= REACH_NET_NAME_V67=Host
  exec timeout 300 "$G" --headless --path . --script res://tests/v70netpair/soak_pair.gd ) > "$log" 2>&1 &
p=$!
for i in $(seq 1 300); do grep -q "SOAK host loaded" "$log" 2>/dev/null && break; kill -0 $p 2>/dev/null || break; sleep 1; done
kill $p 2>/dev/null; wait $p 2>/dev/null
grep -q "CC2 PLANTED REAL FAULT" "$log"; r=$?
echo "REALREPRO $( [ $r -eq 0 ] && echo BUG || echo clean ) (loaded: $(grep -c 'SOAK host loaded' "$log"))"
rm -rf "$sd"; exit $r
