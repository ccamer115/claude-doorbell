#!/bin/bash
# run_arm.sh <arm>: P2 ring metrics + full q1_check for /tmp/x1/arms/<arm>.json
A=$1; O=/tmp/x1/p2_$A; mkdir -p $O
export RING_TREE=/home/user/w/x1 RING_HEIGHT=/tmp/x1/h/height_2m.r16 RING_PROPS=/tmp/x1/arms/$A.json RING_OUT=$O
case $A in F5|ALL|ALL_noF4|F2F5|F4F5) export RING_TORS=/tmp/x1/tors_top24.json;; *) unset RING_TORS;; esac
S=/mnt/project-files/CRV17C/T1/F5/gauge
cd /tmp && python3 -I $S/ring.py > $O/ring.log 2>&1 && python3 -I $S/ring2.py > $O/ring2.log 2>&1 && python3 -I /mnt/project-files/CRV17C/Q1/q1_check.py $O/ring_part1.json $O/ring_part2.json > $O/q1.txt 2>&1; echo "$A rc=$? $(tail -1 $O/q1.txt)"
