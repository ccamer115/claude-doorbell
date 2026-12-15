# bgnodraw_v70: no more effect pops in front of the camera after a slow-load lift (review MED on loadfinish_v70)
Cloud, 15 Dec ~04:15Z. Base 11273cdc + v6 + v7a + v7b + survceilfloor (d174d595). Default ON; PLAY_SAFE `set "REACH_BGNODRAW_V70=off"` (right after REACH_LOADFINISH_V70).

## The bug (R6_LOADFINISH_review.md, v2 re-review "effect draws come back after the lift")
loadfinish v2 clears preload's queued draws once at the lift, but preload keeps loading in the background and _after_load queues every effect scene that finishes later; preload's _process (PROCESS_MODE_ALWAYS) then draws them 2.5 m in front of the gameplay camera mid-play. Slow-PC path (stall lift: laptop / a friend's PC on LAN night).

## Fix
- fps/v70/bgnodraw/bgnodraw.gd: loadfinish.begin marks the preload node (meta) at the lift; a marked preload skips queueing effect scenes in _after_load and its draw loop draws nothing. Loads still finish and are held; effects warm on first use. The mark dies with that game's preload node.
- Normal loads (no lift) unchanged.

## Checks
- Gauge tests/v70bgnodraw (real preload node + real loadfinish.begin, 3D stand-in with a gameplay camera): ND1 an effect scene loading after the lift is not queued; ND2 a queued draw is not drawn; ND3 no lift still queues. Red `-- off`: ND1 + ND2 FAIL. run.sh GREEN.
- tests/v70loadfinish ON PASS 4/4; its reds (--control=off / startstages) still FAIL. logs/gauges.txt.
- Gates on the commit with the v7c bat (+ SURVCEILFLOOR and BGNODRAW lines): swreg, dupkeys, playsafe 255, hdr, u5scan, growscan, gaugecov, comdrift, flagdoc, exledger, deadcode, rmflag GREEN; one_damage only the pre-existing aa.gd:242.
- Not run: a real slow-load lift (the cloud can't force the PC stall honestly); the PC row has a windowed look step.

## Files
bgnodraw_on_v7b_survceilfloor.diff (commit d174d595..e430f5ff: swreg, preload.gd, loadfinish.gd + new files), PLAY_SAFE_11273cdc_v7c_bgnodraw.bat (v7c bat + SURVCEILFLOOR + BGNODRAW lines), PC_ROW_BGNODRAW.bat, SHA256.txt.
