#!/bin/bash
E="REACH_CORNERSOCKET_V68=on REACH_FORTTURRET_V68=on"
run(){ echo "== $1 [$2]"; CS_HEAD=60 ~/cs.sh $1 $2 2>&1 | grep -E '^CS-|SCRIPT ERROR|Parse Error' | grep -v '^CSNAV' | sed -E 's/floor stats.*//' | cut -c1-260; }
run off "REACH_FORTTURRET_V68=on"
for g in table fort walk build nav gatenav decknav gates deckfloor deckfloorrow; do run $g "$E"; done
run build "REACH_CORNERSOCKET_V68=on"
run s4g "$E CS_S4G_STUB=on REACH_ANVIL_LAYOUT_ONLY=buildings"
run gates "$E CS_S4G_STUB=on REACH_ANVIL_LAYOUT_ONLY=buildings"
for c in nodeckfloor nodecklink nodeckslack; do run deckfloor "$E REACH_CORNERSOCKET_CONTROL=$c"; done
run gates "$E REACH_CORNERSOCKET_CONTROL=gatebuild"
run gatenav "$E REACH_CORNERSOCKET_CONTROL=noopening"
