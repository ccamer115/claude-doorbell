#!/bin/bash
# run_p2.sh <props.json> <outdir>: P2 ring metrics (shared P2 scripts, RING_* env) for one props file
set -e
export RING_TREE=$HOME/a3/k2 RING_HEIGHT=$HOME/t1f2/h/height_2m.r16 RING_PROPS=$1 RING_OUT=$2; mkdir -p $2
cd /tmp && python3 -I /mnt/project-files/CRV17C/P2/scripts/ring.py > $2/ring.log 2>&1 && python3 -I /mnt/project-files/CRV17C/P2/scripts/ring2.py > $2/ring2.log 2>&1
ls $2
