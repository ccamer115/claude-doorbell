#!/usr/bin/env bash
# run_one.sh <shared|exclusive> <label> <repo root> <build folder> <env file K=V per line> <log> <timeout s> <exe> -- [game args]
# One game run under the Godot lock (same pattern as run_s4c.sh / run_aibud.sh). Called by reach_build.py.
lock=$1; label=$2; R=$(cygpath -u "$3" 2>/dev/null || echo "$3"); T=$(cygpath -u "$4" 2>/dev/null || echo "$4")
envf=$5; log=$6; to=$7; exe=$8; shift 8; [ "${1:-}" = "--" ] && shift
mapfile -t E < <(tr -d '\r' < "$envf" | grep -E '^[A-Za-z0-9_]+=')
export GODOT_LOCK_OWNER_PID=$$
bash "$R/godot_lock.sh" take "$lock" "$label" >/dev/null 2>&1 || { echo "$label: lock refused"; exit 9; }
(cd "$T" && env "${E[@]}" timeout "$to" "./$exe" "$@" > "$log" 2>&1); rc=$?
bash "$R/godot_lock.sh" free "$label" >/dev/null 2>&1
exit $rc
