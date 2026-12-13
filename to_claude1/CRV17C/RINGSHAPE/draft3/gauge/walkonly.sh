# re-walk a baked folder with path dump: walkonly.sh <dir>
cd /root/w/rsw && REACH_DESERTRIM_V67=on REACH_RIDGEFIX_V68=on NAV_PATHS=1 NAV_DIR="$1" NAV_OUT="$1/walkp.json" timeout 1800 /root/bin/godot --headless --path . --script res://tests/v70navcheck/nav_walk.gd > "$1/walkp.log" 2>&1; grep -c NAVWALK "$1/walkp.log"
