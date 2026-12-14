#!/usr/bin/env bash
# stack_soak.sh <tree> <port> <tag>: REVIEW_STACK 30-min LAN soak. Host + joiner A + joiner B (both stay) on 127.0.0.1, survival from clock 19:00
# (REACH_SURVIVAL_START_S=1140: endless waves with Titan Beetles inside the window), SURVIVAL_JOIN.bat env + data defaults of the tree,
# PS_FIGHT_S 1800. Host prints PSH LEAK (MEMORY_STATIC, nodes, objs, seats, book ...) every 20 s and frame windows every 30 s.
# Logs keep PS*, SCRIPT ERROR / ERROR lines and their "at:" lines. GODOT=path. Fiction: a video game.
set -uo pipefail
tree="$1"; port="$2"; tag="$3"; cd "$tree"
G="${GODOT:?GODOT=path}"; O=/home/user/w/soak/$tag; rm -rf $O; mkdir -p $O
while IFS= read -r line; do line="${line%$'\r'}"
  [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
done < tools/buildloop/bats_lan/SURVIVAL_JOIN.bat
export REACH_STRIKE_V69=on REACH_SURVIVAL_START_S=${SOAK_START_S:-1140}
unset REACH_NET_NAME_V67; export REACH_NOGRAB=1 REACH_NET_PORT_V67="$port"
env | grep -E "^REACH_" | sort > $O/env.txt
sd=$(mktemp -d)
F='^PS|ZZDBG|^\[|^Frame|SCRIPT ERROR|^ERROR|^WARNING: .*leak|^ +at: |^SURV|^NETREJOIN|^LCDBG'
run() { local nm=$1; shift; ( export "$@"; exec timeout 3000 "$G" --headless --path . --script res://tests/v70pairsoak/ps_soak.gd ) 2>&1 | grep -a -E --line-buffered "$F" >> "$O/$nm.txt" & }
run host PS_ROLE=host PS_HOST_ROSTER=3 PS_SQDBG=1 PS_MEMSCAN=2 "PS_DEEPKEYS=rc squad.gd.pending_orders,rc squad.gd.order_log,director.gd.squads,rc squad.gd.pending,squad_v58.gd.tracks,surv.gd._stale_mark" PS_FIGHT_S=${SOAK_FIGHT_S:-1800} REACH_SETTINGS_DIR=$sd/h REACH_SAVES_ROOT_V53=$sd/hs REACH_NET_V67=host REACH_NET_CODE_V67= REACH_NET_NAME_V67=Host
for i in $(seq 1 900); do grep -q "PSH loaded" $O/host.txt 2>/dev/null && break; sleep 1; done
J="REACH_NET_V67=join REACH_NET_CODE_V67=127.0.0.1:$port"
R=rifle,rifle,grenade,rifle,rifle,rifle,grenade,rifle,rifle,rifle,rifle,grenade,rifle,rifle,rifle,rifle,rifle,rifle,rifle,rifle,rifle,rifle,rifle,rifle,rifle,rifle
run A PS_ROLE=A REACH_SETTINGS_DIR=$sd/a REACH_SAVES_ROOT_V53=$sd/as $J REACH_NET_NAME_V67=FriendA PS_PLAN=rifle,grenade,strike,buy,$R
sleep 5
run B PS_ROLE=B REACH_SETTINGS_DIR=$sd/b REACH_SAVES_ROOT_V53=$sd/bs $J REACH_NET_NAME_V67=FriendB PS_PLAN=rifle,chat,grenade,$R
for i in $(seq 1 3000); do grep -q "PSH SUM" $O/host.txt 2>/dev/null && break; sleep 1; done
sleep 15; for p in $(pgrep -f "ps_soak.gd"); do grep -qa "REACH_NET_PORT_V67=$port" /proc/$p/environ 2>/dev/null && kill $p; done   # only this run (other soaks may share the box)
echo "SOAK $tag done $(date -u +%H:%M:%S)"
