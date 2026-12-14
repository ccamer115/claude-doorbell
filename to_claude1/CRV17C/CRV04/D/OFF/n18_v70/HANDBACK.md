# n18_v70: stays OFF until its deciding laptop row (2026-12-14T14:39Z, Claude2 cloud, OFF backlog)
- Written reason (data/v70/n18.json, 13 Dec): "a laptop natural-storm run reported 4 frames of 52-61 ms mid-storm with it on; being repeated". This is a measured regression, so it can't ship ON on the cloud's word.
- Overlap note: stormwarm_v70 (ON) and mon5 stormvol_v70 (ON) landed since. Both warm or replace parts of the same storm path, so n18's bolt-mesh/thunder preload may now be partly redundant.
- Deciding row: the laptop natural-storm ABAB (the c2-n18 job on G20: n18 on vs off, with stormwarm ON in both arms), the 52-61 ms spike count per arm.
- ON rule: ON if spikes ON <= OFF. Otherwise remove the arm, keeping whatever part stormwarm doesn't already cover.

## Decide date
Tue 15 Dec 2026, laptop timing slot. Go ON the same day on PASS; on FAIL remove the dead arm Wed 16 Dec. (added 2026-12-14T15:00:20Z)
