#!/usr/bin/env bash
# REFILL 32 count matrix: 6 configs x 5 rock sets
cd ~
for cfg in "TODAY off off off off" "N2 on off off off" "C512 off c512 off off" "C512PAL off c512 on off" "C512FAR off c512 off on" "COMBO off c512 on on"; do
  set -- $cfg
  ROCKFADE=$2 ROCKCELL=$3 ROCKPAL=$4 ROCKFAR=$5 bash ~/ff2/tool/ff2_run.sh ~/ff2/t ~/ff2/r32_$1 ~/step3/v3/v33/f4v2_r1v33.json today F4 RS F3 ALL > /dev/null 2>&1
  echo "$1 $(ls ~/ff2/r32_$1/*.json | wc -l)"
done
