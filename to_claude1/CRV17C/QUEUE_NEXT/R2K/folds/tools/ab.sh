#!/bin/bash
# ab.sh <tag> <tests...>: run each test on the clean main tree (/root/w/fbase) and on the fold tree (/root/w/fec); print rc pairs
tag=$1; shift; mkdir -p /tmp/r2k/ab/$tag
for t in "$@"; do
  ( cd /root/w/fbase && timeout 180 godot --headless --path . --script res://$t > /tmp/r2k/ab/$tag/base_$(basename $t).txt 2>&1; echo $? > /tmp/r2k/ab/$tag/base_$(basename $t).rc ) &
  ( cd /root/w/fec && timeout 180 godot --headless --path . --script res://$t > /tmp/r2k/ab/$tag/fold_$(basename $t).txt 2>&1; echo $? > /tmp/r2k/ab/$tag/fold_$(basename $t).rc ) &
  wait
  b=$(cat /tmp/r2k/ab/$tag/base_$(basename $t).rc); f=$(cat /tmp/r2k/ab/$tag/fold_$(basename $t).rc)
  v=$(grep -E "^[A-Z0-9_-]+: |passed|FAILED" /tmp/r2k/ab/$tag/fold_$(basename $t).txt | tail -1 | cut -c1-80)
  echo "$t main=$b fold=$f  $v"
done
