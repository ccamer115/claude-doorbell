#!/bin/bash
# e2c reds, after the v6 48-heading run: each at 12 headings (0..330)
E=/home/user/w/edge; cd $E
while pgrep -f "e2b_yaws.sh" > /dev/null; do sleep 10; done
tools/e2c_reds.sh $E/stube2_e2c e2c_v6 off
tools/e2c_reds.sh $E/stube2_e2c_e2b e2c_e2bfile on
for r in gap slab seats pilotfill plateedge; do tools/e2c_reds.sh $E/stube2_e2c_no$r e2c_no$r on; done
echo ALLDONE
