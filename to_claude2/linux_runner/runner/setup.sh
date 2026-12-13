#!/usr/bin/env bash
# Project Reach Linux runner setup (fiction: a video game). Fresh cloud machine -> ready tree in ~/lr/tree/source.
# Usage: bash setup.sh   (reads the cache in /mnt/project-files/linux-runner/cache/)
set -e
LR=${LR:-$HOME/lr}; CACHE=${CACHE:-/mnt/project-files/linux-runner/cache}; mkdir -p $LR/bin $LR/dl $LR/api $LR/build
T0=$(date +%s); say(){ echo "[setup $(( $(date +%s)-T0 ))s] $*"; }
# 1 Godot 4.7.2
if [ ! -x $LR/bin/godot ]; then
  curl -sSfL -o $LR/dl/godot.zip https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip
  (cd $LR/bin && unzip -oq ../dl/godot.zip && mv Godot_v4.7.2-stable_linux.x86_64 godot); fi
say "godot $($LR/bin/godot --version)"
# 2 tree from cache (sha-checked), in the background while godot-cpp builds
if [ ! -f $LR/tree/source/project.godot ]; then
  ( mkdir -p $LR/parts && ls $CACHE | grep -E "part[0-9]+$|native.tgz|MANIFEST.txt" | xargs -P 6 -I{} cp $CACHE/{} $LR/parts/ \
    && cd $LR/parts && awk '/v68src|native.tgz/ && NF==3 {print $1"  "$3}' MANIFEST.txt | sha256sum -c --quiet \
    && mkdir -p $LR/tree $LR/native && cat $LR/parts/v68src.tgz.part* | tar xzf - -C $LR/tree && tar xzf $LR/parts/native.tgz -C $LR/native && rm -rf $LR/parts \
    && echo ok > $LR/tree/.extracted ) > $LR/extract.log 2>&1 &
  EXPID=$!; fi
# 3 godot-cpp c83a651 static lib
pip -q install scons >/dev/null 2>&1 || true
[ -f $LR/api/extension_api.json ] || (cd $LR/api && $LR/bin/godot --headless --dump-extension-api >/dev/null 2>&1)
if [ ! -f $LR/godot-cpp/bin/libgodot-cpp.linux.template_debug.x86_64.a ]; then
  [ -d $LR/godot-cpp ] || git clone -q https://github.com/godotengine/godot-cpp.git $LR/godot-cpp
  (cd $LR/godot-cpp && git checkout -q c83a651 && python3 -m SCons platform=linux target=template_debug api_version=4.7 custom_api_file=$LR/api/extension_api.json -j$(nproc) > $LR/cpp_build.log 2>&1); fi
say "godot-cpp ready"
[ -n "$EXPID" ] && wait $EXPID; [ -f $LR/tree/.extracted ] || { echo "SETUP FAIL: extract (see $LR/extract.log)"; exit 1; }
say "tree extracted"
SRC=$LR/tree/source
# 4 Linux .so for every native lib, added to its .gdextension
for n in reach_soldier reach_sight reach_ai; do
  [ -d $LR/native/native/$n ] || continue
  SH=$(cd $LR/native/native && find $n -type f | sort | xargs cat | sha256sum | cut -c1-16)
  if grep -qx "$n $SH" $CACHE/so/SRC_SHAS.txt 2>/dev/null && [ -f $CACHE/so/$n.linux.template_debug.x86_64.so ]; then cp $CACHE/so/$n.linux.template_debug.x86_64.so $SRC/bin/; SO=cached
  else
  B=$LR/build/$n; rm -rf $B; mkdir -p $B/x/y; cp -r $LR/native/native/$n $B/x/y/native
  sed -i "s|^GCPP = .*|GCPP = \"$LR/godot-cpp\"|" $B/x/y/native/SConstruct
  (cd $B/x/y/native && REACH_GODOT_CPP=$LR/godot-cpp python3 -m SCons platform=linux target=template_debug api_version=4.7 custom_api_file=$LR/api/extension_api.json -j$(nproc) > $B/build.log 2>&1) || { echo "SETUP FAIL: build $n ($B/build.log)"; exit 1; }
  SO=$(find $B -name "*${n}*.linux.template_debug.x86_64.so" | head -1); cp "$SO" $SRC/bin/$n.linux.template_debug.x86_64.so; fi
  GE=$SRC/bin/$n.gdextension
  if [ ! -f $GE ]; then printf '[configuration]\nentry_symbol = "%s_init"\ncompatibility_minimum = "4.7"\nreloadable = false\n\n[libraries]\n' $n > $GE.new; echo "  (no $n.gdextension in tree; packages bring theirs)"; rm $GE.new; fi
  [ -f $GE ] && ! grep -q "linux.debug.x86_64" $GE && printf 'linux.editor.x86_64 = "res://bin/%s.linux.template_debug.x86_64.so"\nlinux.debug.x86_64 = "res://bin/%s.linux.template_debug.x86_64.so"\nlinux.release.x86_64 = "res://bin/%s.linux.template_debug.x86_64.so"\n' $n $n $n >> $GE
  say "built $n"
done
# 5 import pass (writes .godot/extension_list.cfg); then check every bin/*.gdextension is listed
(cd $SRC && timeout 3600 $LR/bin/godot --headless --import --path . > $LR/import.log 2>&1) || echo "import rc=$? (see $LR/import.log)"
for g in $SRC/bin/*.gdextension; do r="res://bin/$(basename $g)"; grep -qx "$r" $SRC/.godot/extension_list.cfg || { echo "$r" >> $SRC/.godot/extension_list.cfg; echo "  added $r to extension_list.cfg"; }; done
say "SETUP DONE. extension_list: $(tr '\n' ' ' < $SRC/.godot/extension_list.cfg)"
