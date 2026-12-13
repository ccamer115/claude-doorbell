#!/bin/bash
# usage: run.sh <fieldspacing> <outdir>
set -e
cd ~/w/rs; python3 gen.py /tmp/rs_pieces_$2.json - $1 /root/w/rsw/data/v70/ringtor/tors.json >/tmp/gen_$2.txt; python3 place.py /tmp/p2/h/height_2m.r16 /tmp/rs_pieces_$2.json ~/w/s1/data/v68/ridgefix/props.json /tmp/rs_props_$2.json >/dev/null
mkdir -p /tmp/$2; cd ~/w/t1f5
RING_TREE=$HOME/w/s1 RING_OUT=/tmp/$2 RING_HEIGHT=/tmp/p2/h/height_2m.r16 RING_PROPS=/tmp/rs_props_$2.json python3 ring.py >/dev/null
RING_TREE=$HOME/w/s1 RING_OUT=/tmp/$2 python3 ring2.py >/dev/null
cat /tmp/gen_$2.txt
python3 -I q1_check.py /tmp/$2/ring_part1.json /tmp/$2/ring_part2.json --only=F1,RW | grep -v RESULT || true
python3 -c "
import json;a=json.load(open('/tmp/$2/ring_part1.json'));w=a['lanes']['wraith'];print('reached',w['reached'],'/',w['targets'], 'sectors',{k:round(v,3) for k,v in a['layers']['by_sector'].items()})
for c in w['corridors']: print(c['bearings_deg'],round(c['len_m']),round(c['len_m']/1690,2),round(c['width_p10_m'],1))"
