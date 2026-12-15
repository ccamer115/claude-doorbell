#!/usr/bin/env bash
# AA5 runner: GODOT=godot tests/v70aa5/run.sh <census|render> <label> [KEY=VAL...]; env = the LAN launcher list (SURVIVAL bats) minus the net lines.
set -uo pipefail
cd "$(dirname "$0")/../.."
mode="$1"; label="$2"; shift 2
G="${GODOT:?}"
mkdir -p logs
while IFS= read -r line; do
  line="${line%$'\r'}"
  [[ "$line" =~ ^set\ \"?(REACH_[A-Z0-9_]+)=([^\"%]*)\"?$ ]] && export "${BASH_REMATCH[1]}=${BASH_REMATCH[2]}"
done < tools/buildloop/bats_lan/SURVIVAL_JOIN.bat
unset REACH_NET_V67 REACH_NET_NAME_V67 REACH_NET_CODE_V67 REACH_NET_CODE_SRC_V70
for kv in "$@"; do export "$kv"; done
export REACH_NOGRAB=1 REACH_SETTINGS_DIR=$(mktemp -d)
if [ "$mode" = render ]; then
  VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json timeout 2400 xvfb-run -a -s "-screen 0 1280x720x24" "$G" --rendering-driver vulkan --path . --script res://tests/v70aa5/aa5_scene.gd -- --mode=render > logs/aa5_$label.txt 2>&1
else
  timeout 2400 "$G" --headless --path . --script res://tests/v70aa5/aa5_scene.gd -- --mode=census > logs/aa5_$label.txt 2>&1
fi
grep -h '^AA5' logs/aa5_$label.txt
echo "SCRIPT ERROR lines: $(grep -c 'SCRIPT ERROR' logs/aa5_$label.txt)"
