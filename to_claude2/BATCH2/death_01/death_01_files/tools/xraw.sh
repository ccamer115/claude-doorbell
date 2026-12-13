#!/usr/bin/env bash
# xraw.sh <scratch> <outname> <start regex> <probe> <args...> : like xrun.sh but also keeps the raw Mesa dump after the first line matching the regex
N=$1; O=$2; RX=$3; P=$4; shift 4
export MESA_SHADER_CACHE_DISABLE=true MESA_GLSL=dump REACH_NOGRAB=1 APPDATA=$HOME/out/$O.appdata
cd $HOME/lr/scratch/$N/source
timeout ${TMO:-1800} xvfb-run -a -s "-screen 0 1600x900x24" $HOME/lr/bin/godot --rendering-driver opengl3 --path . --resolution 1600x900 --script $P -- "$@" 2>&1 | awk -v rx="$RX" -v raw="$HOME/out/$O.raw" '$0 ~ rx {p=1} p {print > raw} {print}' | awk -f $HOME/tools/cfilter.awk > $HOME/out/$O.log
echo "rc=${PIPESTATUS[0]}" >> $HOME/out/$O.log
