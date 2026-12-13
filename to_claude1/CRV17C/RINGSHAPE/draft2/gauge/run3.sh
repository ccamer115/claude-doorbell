#!/bin/bash
set -e
cd ~/w/rs; python3 gen3.py /tmp/rs_pieces_$1.json /tmp/p2/h/height_2m.r16 /mnt/project-files/CRV17C/R1/routes.json "${2:-{\}}" >/tmp/gen_$1.txt; python3 place.py /tmp/p2/h/height_2m.r16 /tmp/rs_pieces_$1.json ~/w/s1/data/v68/ridgefix/props.json /tmp/rs_props_$1.json >/dev/null
mkdir -p /tmp/$1; cd ~/w/t1f5
RING_TREE=$HOME/w/s1 RING_OUT=/tmp/$1 RING_HEIGHT=/tmp/p2/h/height_2m.r16 RING_PROPS=/tmp/rs_props_$1.json python3 ring.py >/dev/null
RING_TREE=$HOME/w/s1 RING_OUT=/tmp/$1 python3 ring2.py >/dev/null
cat /tmp/gen_$1.txt
python3 -I q1_check.py /tmp/$1/ring_part1.json /tmp/$1/ring_part2.json --only=F1,RW,F6 | grep -v RESULT || true
python3 ~/w/rs/paths2.py /tmp/$1 /tmp/rs_pieces_$1.json | grep -v "^  arrive"
