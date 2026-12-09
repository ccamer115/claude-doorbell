#!/bin/bash
# copy ADD2b src into the lab tree: .gd as CRLF, json as is
set -e
S=/home/user/w/shell/add2b/src; L=/home/user/w/shell/lab/tree
cd $S
find . -type f | while read f; do
  mkdir -p "$L/$(dirname "$f")"
  if [[ "$f" == *.gd ]]; then sed 's/\r$//; s/$/\r/' "$f" > "$L/$f"; else cp "$f" "$L/$f"; fi
done
find . -type f | sort | while read f; do echo "$(sha256sum < "$L/$f" | cut -c1-8) $f"; done
