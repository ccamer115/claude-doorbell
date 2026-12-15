#!/usr/bin/env bash
# wm_cost.sh <arm> [secs] [wave N]: one headless --fixed-fps 60 run of tests/v70wmcost/wm_cost.gd (arms off|on|tanks|transports|parked), the PC row's start
# (20:00 + (N-1) min - 5 s, N default 6). REACH_SURVEND_CONTROL=nolose: with no defenders the headless base falls and the clock stops. Log logs/wmc_<arm>.txt (WMC + SURVIVAL WAVEMIX lines). Cloud CPU attribution, not PC timing.
cd "$(dirname "$0")/../.."
arm=$1; secs=${2:-180}; n=${3:-6}
: "${GODOT:?GODOT=path}"
P=$(mktemp -d)
WMC_ARM=$arm REACH_SURVEND_CONTROL=nolose REACH_DESERTRIM_V67=on REACH_SURVIVAL_V67=on REACH_SURVIVAL_START_S=$((1200 + (n - 1) * 60 - 5)) REACH_SETTINGS_DIR=$P/s REACH_SAVES_ROOT_V53=$P/v REACH_NOGRAB=1 \
  timeout 2400 "$GODOT" --headless --fixed-fps 60 --audio-driver Dummy --path . --script res://tests/v70wmcost/wm_cost.gd -- --gate=peak --secs=$secs 2>&1 \
  | grep -a -E --line-buffered '^WMC|WAVEMIX|^SURVPROBE|SCRIPT ERROR' > "logs/wmc_${WMC_TAG:-$arm}.txt"
rm -rf "$P"
grep -h "^WMC SUMMARY\|^WMC STATS" "logs/wmc_${WMC_TAG:-$arm}.txt"
