#!/usr/bin/env bash
# xrun.sh <scratch> <outname> <probe res path> <args...> : windowed run under Xvfb + Mesa llvmpipe with a shader compile counter
N=$1; O=$2; P=$3; shift 3
export MESA_SHADER_CACHE_DISABLE=true MESA_GLSL=dump REACH_NOGRAB=1 APPDATA=$HOME/out/$O.appdata
cd $HOME/lr/scratch/$N/source
timeout ${TMO:-1800} xvfb-run -a -s "-screen 0 1600x900x24" $HOME/lr/bin/godot --rendering-driver opengl3 --path . --resolution 1600x900 --script $P -- "$@" 2>&1 | awk -f $HOME/tools/cfilter.awk > $HOME/out/$O.log
echo "rc=${PIPESTATUS[0]}" >> $HOME/out/$O.log
