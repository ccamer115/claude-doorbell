#!/usr/bin/env bash
# six_soak.sh <tag> <port> [KEY=VAL ...]: P6 (refill 26) 6-player 3-hour LAN soak, the PC row for longrun_v70 / perfmon_v70 / growcap_v70.
# Host (pair-soak host + ch_host fill to SIX_FILL live soldiers with real AI, survival waves on, base kept standing by the gauge env
# REACH_SURVEND_HP) + 5 joiners on 127.0.0.1 for SIX_S seconds (default 10800 = 3 h):
#   A, C, D, E stay the whole run and play a mixed plan every host minute (rifle, grenade, tank, craft, strike, chat, buy ...).
#   B joins, plays, leaves cleanly and rejoins every SIX_REJOIN_S (default 1800 s): 6 leave/rejoin rounds in 3 h.
# Every 20 s the host prints PSH LEAK, PSH CHURN (nodes added / fresh materials since the last line, PS_CHURN) and PSH PERFMON (perfmon_v70's
# readout, longrun_v70's counters, marker_rows, nodes/objects/resources/memory). six_judge.py reads them and gives PASS / FAIL / INCOMPLETE.
# Arms: SIX_ARM=on (data defaults: longrun/perfmon/growcap ON) or SIX_ARM=off (REACH_LONGRUN_V70=off: the red, churn must come back).
# GODOT=path (console exe). Windows: run from Git Bash in the game tree root, or SIX_SOAK.bat. Fiction: a video game. Test code only.
set -uo pipefail
cd "$(dirname "$0")/../.."
tag="$1"; port="$2"; shift 2 || shift $#
G="${GODOT:?GODOT=path}"; O=logs/six_$tag; rm -rf "$O"; mkdir -p "$O"
while IFS= read -r line; do line="${line%$'\r'}"
  [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
done < tools/buildloop/bats_lan/SURVIVAL_JOIN.bat
for kv in "$@"; do export "$kv"; done
S=${SIX_S:-10800}; RJ=${SIX_REJOIN_S:-1800}
export REACH_SURVIVAL_CAP=${SIX_CAP:-100} REACH_SURVIVAL_START_S=${SIX_START_S:-0} REACH_SURVEND_HP=${SIX_BASE_HP:-100000000} REACH_STRIKE_V69=on
[ "${SIX_ARM:-on}" = off ] && export REACH_LONGRUN_V70=off
env | grep -E "^REACH_" | sort > "$O/env.txt"
unset REACH_NET_NAME_V67; export REACH_NOGRAB=1 REACH_NET_PORT_V67="$port" PS_HOST_ROSTER=2
sd=$(mktemp -d)
F='^PS|^NETREJOIN|HELDTOKEN|^NET host|^NET join|SCRIPT ERROR|^ +at: |^VEHNET|^NETCHAT|refus|^SURVIVAL .*(LOST|wave)'
note() { echo "SIXSH $(date -u +%H:%M:%S) $*" | tee -a "$O/script.txt"; }
note "start arm ${SIX_ARM:-on} secs $S fill ${SIX_FILL:-100} cap $REACH_SURVIVAL_CAP"
( export PS_ROLE=host REACH_SETTINGS_DIR=$sd/h REACH_SAVES_ROOT_V53=$sd/hs REACH_NET_V67=host REACH_NET_CODE_V67= REACH_NET_NAME_V67=Host \
    PS_FIGHT_S=$S CH_FILL=${SIX_FILL:-100} PS_CHURN=1 PS_PERFMON=1 PS_GROWCAP=1
  exec timeout $((S + 1800)) "$G" --headless --path . --script res://tests/v70churn/ch_host.gd ) 2>&1 | grep -a -E --line-buffered "$F" >> "$O/host.txt" &
HP=$!
for i in $(seq 1 900); do grep -q "PSH loaded" "$O/host.txt" 2>/dev/null && break; sleep 1; done
note "host loaded"
J="REACH_NET_V67=join REACH_NET_CODE_V67=127.0.0.1:$port"
PLAN=rifle,grenade,tank,swap,craft,craftsoldier,strike,chat,buy,rifle,grenade,rifle
stay() { local r=$1 off=$2; sleep "$off"
  ( export PS_ROLE=$r REACH_SETTINGS_DIR=$sd/$r REACH_SAVES_ROOT_V53=$sd/${r}s $J REACH_NET_NAME_V67=Friend$r PS_PLAN=$PLAN
    exec timeout $((S + 1800)) "$G" --headless --path . --script res://tests/v70pairsoak/ps_soak.gd ) 2>&1 | grep -a -E --line-buffered "$F" >> "$O/$r.txt"; }
stay A 0 & stay C 10 & stay D 20 & stay E 30 &
( n=1; t0=$(date +%s)
  while [ $(( $(date +%s) - t0 )) -lt $((S - 300)) ]; do
    note "B round $n join"
    ( export PS_ROLE=B REACH_SETTINGS_DIR=$sd/b REACH_SAVES_ROOT_V53=$sd/bs $J REACH_NET_NAME_V67=FriendB PS_PLAN=rifle,chat,grenade,buy,rifle,leave
      exec timeout 1200 "$G" --headless --path . --script res://tests/v70pairsoak/ps_soak.gd ) 2>&1 | grep -a -E --line-buffered "$F" | sed -u "s/^/[r$n] /" >> "$O/B.txt"
    note "B round $n left"; n=$((n + 1))
    grep -q "PSH SUM" "$O/host.txt" && break
    sleep $((RJ > 400 ? RJ - 400 : 30))
  done ) &
wait $HP
note "host done"; sleep 30
pkill -f "ps_soak.gd" 2>/dev/null; sleep 2
python3 -I tests/v70sixsoak/six_judge.py "$O"
