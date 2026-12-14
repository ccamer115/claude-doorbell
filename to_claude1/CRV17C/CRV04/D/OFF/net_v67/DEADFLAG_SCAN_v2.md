# DEADFLAG scan v2 (data-row flag fields counted; tree fec5a422 + perfload, before the removals), 14:59Z 14 Dec (date -u)
7 OFF flags with no reader anywhere. All 7 are now handled: raider_retask_v58 (FF2 thread), dev_stutter/spawnsnap/vehfoot/restamp + net_v67 (removed here), helischeme_v2_v66 (HOLD OFF: thrust hook missing).
Not caught by this scan: flags overridden by a FOLDED const in their loader (Step 6d), e.g. clearray_v68 (freefall.gd FOLDED false); see OFF/clearray_v68.

raider_retask_v58	data/v58/nightfix.json
dev_stutter_v60	data/v60/devesc.json
spawnsnap_v66	data/v66/floorwalk.json
vehfoot_v66	data/v66/floorwalk.json
restamp_v66	data/v66/floorwalk.json
helischeme_v2_v66	data/v66/heli2.json
net_v67	data/v67/net.json

[exited with code 0]
