#!/bin/bash
# parse every modified .gd in /root/w/fec; print failures only
cd /root/w/fec
for f in $(git diff --name-only -- '*.gd'); do
  out=$(timeout 60 godot --headless --path . --check-only --script res://$f 2>&1 | grep -E "SCRIPT ERROR|Parse Error|ERROR: Failed to load script" | head -2)
  [ -n "$out" ] && echo "BAD $f: $out"
done
echo parsecheck done
