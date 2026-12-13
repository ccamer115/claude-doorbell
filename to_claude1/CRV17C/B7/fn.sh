G=/home/user/g16/godot/Godot_v4.7.2-stable_linux.x86_64; O=/tmp/b7; cd /home/user/g16/src
run() { id=$1; arm=$2; if [ $arm = on ]; then e="X=1"; w=on; else e="REACH_WRECKDIG_V70=off"; w=off; fi
  env $e timeout 600 $G --headless --fixed-fps 60 --path . --script res://tests/v70wreckdig/test_wreckdig.gd -- --want=$w --ids=$id > $O/${id}_$arm.log 2>&1; }
