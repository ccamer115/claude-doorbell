#!/usr/bin/env bash
# FF2 runner: one Godot process per arm. ff2_run.sh <tree> <outdir> <f4v2 props_add json> [arm ...]. Fiction: a video game.
set -u
T="$1"; O="$2"; F4="$3"; shift 3
G="${GODOT:-$HOME/bin/godot}"; D="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$O"
ALL="${*:-today F2 F3 F4 F5 RS T1 ALL}"
for arm in $ALL; do
  cellenv=""; case "$arm" in *_c*) cellenv="${arm##*_c}";; esac; base="${arm%%_c*}"
  pc=off; S=off; v2=off; v3=off; v5=off; vs=off; f4=""
  case "$base" in
    today) ;; F2) v2=on;; F3) v3=on;; F4) f4="$F4";; F5) v5=on;; RS) vs=on;; T1) v2=on; v3=on; v5=on;;
    ALL) v2=on; v3=on; v5=on; vs=on; f4="$F4";;
    ALLP) v2=on; v3=on; v5=on; vs=on; f4="$F4"; pc=on;;
    P) pc=on;;
  esac
  ( cd "$T" && env REACH_RINGSTRIP_V70=$v2 REACH_RINGVAR_V70=$v3 REACH_RINGTOR_V70=$v5 REACH_RINGSHAPE_V70=$vs REACH_RINGCOVER_V70=off REACH_PIECES_V70=$pc FF2_PIECES=$pc REACH_ROCKFADE_V70="${ROCKFADE:-off}" REACH_ROCKCELL_V70="${ROCKCELL:-off}" \
      CITYM_ROCKCELL="$cellenv" FF2_F4_ADD="$f4" FF2_ARM="$arm" FF2_CAMS="$D/cams.json" FF2_OUT="$O/$arm.json" VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json \
      timeout 900 xvfb-run -a "$G" --path . --rendering-driver vulkan --resolution 640x360 -s "$D/ff2_count.gd" ) > "$O/$arm.log" 2>&1
  grep -a "^FF2" "$O/$arm.log"
done
