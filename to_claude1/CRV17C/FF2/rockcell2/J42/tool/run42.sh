#!/usr/bin/env bash
# J-42 count matrix on main cb14c736+MON5+S1+S2 (+J-42): today's rocks only (main has no ring switches). One Godot per arm.
# run42.sh <tree> <outdir> <lod_px> [res]. Fiction: a video game.
T="$1"; O="$2"; L="$3"; RES="${4:-1920x1080}"; D="$(cd "$(dirname "$0")" && pwd)"; G="${GODOT:-/root/w/Godot_v4.7.2-stable_linux.x86_64}"
mkdir -p "$O"
for cfg in ${ARMS:-"TODAY off off off off" "N2 on off off off" "C512 off c512 off off" "C512PAL off c512 on off" "C512FAR off c512 off on" "COMBO off c512 on on"}; do
  set -- $cfg
  ( cd "$T" && env REACH_ROCKFADE_V70=$2 REACH_ROCKCELL_V70=$3 REACH_ROCKPAL_V70=$4 REACH_ROCKFAR_V70=$5 FF2_LOD_PX="$L" FF2_ARM="$1" FF2_CAMS="$D/cams.json" FF2_OUT="$O/$1.json" \
      VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json timeout 900 xvfb-run -a -s "-screen 0 ${RES}x24" "$G" --path . --rendering-driver vulkan --resolution "$RES" -s "$D/ff2_count.gd" ) > "$O/$1.log" 2>&1
  echo "$1 rc=$? $(grep -a '^FF2ARM\|FF2FARNODES' "$O/$1.log" | tr '\n' ' ' | cut -c1-260)"
done
