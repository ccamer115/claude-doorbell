#!/usr/bin/env bash
# hb.sh <tag> <on|safe> [ENV=val ...]: one host-alone bench run (hb.gd). GODOT=path. Same env as ps_soak.sh (LAN bat + strike on). Fiction: a video game.
set -uo pipefail
cd "$(dirname "$0")/../.."
tag="$1"; arm="$2"; shift 2
G="${GODOT:?GODOT=path}"; O=logs/hb; mkdir -p $O
while IFS= read -r line; do line="${line%$'\r'}"
  [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
done < tools/buildloop/bats_lan/SURVIVAL_JOIN.bat
export REACH_STRIKE_V69=on
STACK="RESPAWNHOLD RESPAWNONCE O2HIT FF3FIX AIRCLAIM BLASTBUDGET CHATRATE CHATROLE CTLROLE DRIVEPACE DRIVESEQ FF1FIX HITBUDGET INPUTBUDGET INPUTFLOOD KILLCREDIT KILLFEEDNET LIFECOUNT PARKSIDE RENAMELOCK REQPOINTS RESPAWNPROOF ROCKFADE ROCKVARY SALVOBANK SALVOCLAIM SAVEFALLBACK SEATGUN SEATROLE SMALLBUDGET STORMQ TOKENKICK"
if [ "$arm" = safe ]; then for s in $STACK; do export REACH_${s}_V70=off; done; else export REACH_KILLCREDIT_V70=on REACH_O2HIT_V70=on; fi
for kv in "$@"; do export "$kv"; done
unset REACH_NET_NAME_V67; export REACH_NOGRAB=1 REACH_NET_PORT_V67=$((26000 + RANDOM % 1000)) REACH_NET_V67=host REACH_NET_CODE_V67= REACH_NET_NAME_V67=Host
sd=$(mktemp -d); export REACH_SETTINGS_DIR=$sd/h REACH_SAVES_ROOT_V53=$sd/hs
env | grep -E "^REACH_[A-Z0-9_]+_V70=" | sort > $O/$tag.env
timeout 1500 "$G" --headless --path . --script res://tests/v70hostbench/hb.gd 2>&1 | grep -a -E --line-buffered '^HB|^PROF' > $O/$tag.txt
grep "HB SUM" $O/$tag.txt | sed "s/^/$tag /"
