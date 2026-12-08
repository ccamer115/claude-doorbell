#!/bin/bash
# run1.sh <tag> <args...>  -> /home/user/w/add5/runs/<tag>.log
tag=$1; shift
cd /home/user/w/add5/${STUB:-stub}
PT_REAL=1 REACH_EDGECAPS_V68=${EC:-on} timeout 600 godot --headless --fixed-fps 60 --path . --script res://tests/v68/edgecaps/${SCR:-cocklab}.gd -- "$@" > /home/user/w/add5/runs/$tag.log 2>&1
