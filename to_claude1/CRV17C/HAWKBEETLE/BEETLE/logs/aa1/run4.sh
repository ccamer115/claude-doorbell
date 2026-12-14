export TREE=/root/bw HEIGHT=/tmp/h/height_2m.r16 GODOT=/usr/local/bin/godot
cd /root/aa1
bash tool/nav_check.sh base.json runs/base_off > runs_base_off.txt 2>&1 &
DESNAV_SCARAB_WALKOVER=boulder bash tool/nav_check.sh base.json runs/base_on > runs_base_on.txt 2>&1 &
wait
bash tool/nav_check.sh full.json runs/full_off runs/base_off > runs_full_off.txt 2>&1 &
DESNAV_SCARAB_WALKOVER=boulder bash tool/nav_check.sh full.json runs/full_on runs/base_off > runs_full_on.txt 2>&1 &
wait
echo ALLDONE > done.txt
