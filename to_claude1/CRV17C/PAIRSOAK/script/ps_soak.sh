#!/usr/bin/env bash
# ps_soak.sh <on|safe> <port>: CRV17C REFILL 26 PAIRSOAK, host + joiner A + joiner B (leaves at its cycle 4, rejoins) on 127.0.0.1. GODOT=path.
# on   = the Monday stack as in data, + REACH_KILLCREDIT_V70=on and REACH_O2HIT_V70=on (both data default off)
# safe = every Monday-stack switch =off (PLAY_SAFE for the stack). Both arms: REACH_STRIKE_V69=on (the own-strike death needs the designator).
# Logs are filtered at the source (only PS*, SCRIPT ERROR, NETHIT, VEHNET, LANVEH, SURV lines). Fiction: a video game.
set -uo pipefail
cd "$(dirname "$0")/../.."
arm="$1"; port="$2"; shift 2
G="${GODOT:?GODOT=path}"; O=logs/ps_${PS_TAG:-$arm}; rm -rf $O; mkdir -p $O
while IFS= read -r line; do line="${line%$'\r'}"
  [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
done < tools/buildloop/bats_lan/SURVIVAL_JOIN.bat
export REACH_STRIKE_V69=on
STACK="RESPAWNHOLD RESPAWNONCE O2HIT FF3FIX AIRCLAIM BLASTBUDGET CHATRATE CHATROLE CTLROLE DRIVEPACE DRIVESEQ FF1FIX HITBUDGET INPUTBUDGET INPUTFLOOD KILLCREDIT KILLFEEDNET LIFECOUNT PARKSIDE RENAMELOCK REQPOINTS RESPAWNPROOF ROCKFADE ROCKVARY SALVOBANK SALVOCLAIM SAVEFALLBACK SEATGUN SEATROLE SMALLBUDGET STORMQ TOKENKICK"
if [ "$arm" = safe ] && [ -n "${PS_SAFE_BAT:-}" ]; then   # the real PLAY_SAFE.bat (every set line), + RESPAWNONCE off (respawnfix is newer than the bat)
  while IFS= read -r line; do line="${line%$'\r'}"
    [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
  done < "$PS_SAFE_BAT"; export REACH_RESPAWNONCE_V70=off
elif [ "$arm" = safe ]; then for s in $STACK; do export REACH_${s}_V70=off; done; else export REACH_KILLCREDIT_V70=on REACH_O2HIT_V70=${REACH_O2HIT_V70:-on}; fi
env | grep -E "^REACH_[A-Z0-9_]+_V70=" | sort > $O/env_v70.txt
unset REACH_NET_NAME_V67; export REACH_NOGRAB=1 REACH_NET_PORT_V67="$port"
sd=$(mktemp -d)
F='^PS|LCDBG|^RESPAWNSYNC|^NETRESPAWN|SCRIPT ERROR|^NETHIT|^VEHNET|^LANVEH|^SURV|^NETCHAT'
run() { local nm=$1; shift; ( export "$@"; exec timeout 2400 "$G" --headless --path . --script res://tests/v70pairsoak/ps_soak.gd ) 2>&1 | grep -a -E --line-buffered "$F" >> "$O/$nm.txt" & }
note() { echo "PSSH $(date -u +%H:%M:%S) $*" | tee -a $O/script.txt; }
run host PS_ROLE=host REACH_SETTINGS_DIR=$sd/h REACH_SAVES_ROOT_V53=$sd/hs REACH_NET_V67=host REACH_NET_CODE_V67= REACH_NET_NAME_V67=Host PS_FIGHT_S=${PS_FIGHT_S:-720}
for i in $(seq 1 900); do grep -q "PSH loaded" $O/host.txt 2>/dev/null && break; sleep 1; done
J="REACH_NET_V67=join REACH_NET_CODE_V67=127.0.0.1:$port"
run A PS_ROLE=A REACH_SETTINGS_DIR=$sd/a REACH_SAVES_ROOT_V53=$sd/as $J REACH_NET_NAME_V67=FriendA PS_PLAN=${PS_PLAN_A:-rifle,grenade,tank,swap,craft,strike,chat,buy,rifle,grenade,rifle,rifle,rifle,rifle}
sleep 5
note "B run 1"
run B1 PS_ROLE=B REACH_SETTINGS_DIR=$sd/b REACH_SAVES_ROOT_V53=$sd/bs $J REACH_NET_NAME_V67=FriendB PS_PLAN=${PS_PLAN_B1:-rifle,chat,grenade,leave}
for i in $(seq 1 1500); do grep -q "PSB SUM" $O/B1.txt 2>/dev/null && break; grep -q "PSH SUM" $O/host.txt && break; sleep 1; done
note "B run 1 left"; sleep 25
note "B run 2 (rejoin)"
run B2 PS_ROLE=B REACH_SETTINGS_DIR=$sd/b REACH_SAVES_ROOT_V53=$sd/bs $J REACH_NET_NAME_V67=FriendB PS_PLAN=rifle,strike,buy,grenade,rifle,rifle,rifle,rifle,rifle,rifle
for i in $(seq 1 2400); do grep -q "PSH SUM" $O/host.txt 2>/dev/null && break; sleep 1; done
note "host summary"; sleep 20
pkill -f "ps_soak.gd" 2>/dev/null; sleep 2
grep -h "SUM\|CK " $O/*.txt | cut -c1-400
