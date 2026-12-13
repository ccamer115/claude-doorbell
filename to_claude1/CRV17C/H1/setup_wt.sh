#!/bin/bash
# H1 cloud stand-ins on the stacked tree, then --import and parse check
set -e; W=/home/user/g16/h1/wt; G=/home/user/g16/godot/Godot_v4.7.2-stable_linux.x86_64
cd /home/user/g16/m8; git ls-files -o -i --exclude-standard | grep -v '^\.godot/\|\.uid$' | while read f; do [ -e "$W/$f" ] || { mkdir -p "$W/$(dirname "$f")"; cp -a "$f" "$W/$f"; }; done
cd $W; [ -f fps/assets/models/dropship.glb.import ] && mv fps/assets/models/dropship.glb.import /home/user/g16/h1/aside/dropship.glb.import.wt || true
timeout 900 $G --headless --path . --import > /home/user/g16/h1/import.log 2>&1 || true
git diff --name-only 507913b1 HEAD -- '*.gd' > /home/user/g16/h1/gd.txt
n=0; : > /home/user/g16/h1/parse.txt
while read f; do [ -f "$f" ] || continue; o=$(timeout 60 $G --headless --path . --check-only --script "res://$f" 2>&1 | grep -E 'SCRIPT ERROR|Parse Error' || true); [ -n "$o" ] && { echo "== $f"; echo "$o"; } >> /home/user/g16/h1/parse.txt && n=$((n+1)); done < /home/user/g16/h1/gd.txt
echo "SETUP OK gd=$(wc -l < /home/user/g16/h1/gd.txt) files_with_parse_errors=$n"
