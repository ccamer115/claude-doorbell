#!/usr/bin/env bash
# mkscratch.sh <name>: ~/lr/scratch/<name>/source = pristine tree; assets + .godot/imported hard-linked (read-only), all else real copies (safe to patch).
set -e; S=$HOME/lr/tree/source; D=$HOME/lr/scratch/$1/source; rm -rf $HOME/lr/scratch/$1; mkdir -p $D/.godot
for e in "$S"/* "$S"/.[!.]*; do b=$(basename "$e"); [ "$b" = .godot ] && continue
  if [ "$b" = assets ]; then cp -al "$e" $D/; else cp -a "$e" $D/; fi; done
for e in $S/.godot/*; do b=$(basename $e); if [ "$b" = imported ]; then cp -al $e $D/.godot/; else cp -a $e $D/.godot/; fi; done
echo $D
