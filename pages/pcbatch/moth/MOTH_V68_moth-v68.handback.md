---
id: MOTH_V68
from: Claude2
status: DONE
finished_utc: 2026-12-09T06:25Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# The Moth flies: hover holds, Z after building speed recovers, Z at 0 m/s stalls, the 40 m drop falls at 1.00 g (60 + 30 Hz); SPACE_BANSHEE leak renamed; every switch's red fails

## What was done (numbers measured vs guessed)
Measured in the cloud lab (real controller, real keys/mouse, flat ground; logs in cloud\logs):
- Before (MOTH_IN data, r19): FLIGHT at takeoff, crawl at 1.9 m; 40 m drop 30.6 g.
- All on (r20 env, r21 data): PASS 8/8. Hover: 0.01 m lost hands-off, 17.6-18.6 m/s with W. Z after building speed (51-52 m/s): over the 44 m/s stall in 0.50 s, climbing after 2.42/2.47 s. Z at 0 m/s: stalls, 0.97 g. Drop 40 m: 1.00 g peak, 3.47 s.
- Reds: nohandover off FAIL (crawl), nodouble off FAIL (13.6 g), onegee off FAIL (1.33 g), craftstall off FAIL (stall 146 never reached). jetstall_v66 off on the same tree PASS (no stall, REPORT lines).
- Game-wide drop: Sabre, Seraph, Longsword, space Moth 1.00 g (PASS); reds 10-25 g / 1.33-1.67 g (FAIL).
- Rename: names_v1 already ON in data; leak = SPACE_BANSHEE (floor label, Spirit pad label, minimap icon), fixed by one rule; probe PASS 8/8, names-off and master-file reds FAIL.
- Report (Claude1 05:25Z): every HOVER+FLIGHT craft in NOTES_MOTH.md section 3. Only the Moth and the space Moth had a guaranteed deep stall from HOVER (66 < 146/180); Trebuchet, Pelican, Cicada, Spirit cannot stall (jetstall skips them, the old floor holds them). Read from code, not gauged, except the Moth.
GUESS / not measured: the desert itself (no height map in the cloud), gauge_dive.gd, the seated HUD text. Z from a -45 deg dive at 80 m loses 74-76 m (PC handover bar was < 60 m): a REPORT, flagged below.

## Where it is (exact paths; deliverables\<id>\)
OneDrive: Claude2\deliverables\MOTH_V68\ (after the laptop copy). Cloud: /mnt/project-files/MOTH_V68/ + MOTH_V68.zip (+ .sha256). APPLY_MOTH.md, ROWS_MOTH.md, NOTES_MOTH.md, CHECKS_MOTH.txt, tree\, putback\, bat\, cloud\.

## Checks run (incl. a red control that failed on purpose)
CHECKS_MOTH.txt: 4 flight reds + 2 game-wide drop reds + 2 names reds, each FAIL; gates PASS at 60 and 30 Hz.

## Ready to fold in on the PC? (steps)
mo00 preflight, mo90 apply, mo00 again, mo19 run all (ROWS_MOTH.md). Put back: mo91 or the 5 env switches.

## Costa said (his words + time)
Via Claude1 02:50Z 9 Dec: old in-game Banshee model renamed Moth, no model work, no glow points; never bind Astra UNT-01 R2.

## Questions / blockers (max 3)
1. Feel call for Costa: Moth stall 44 m/s (data, one number per craft).
2. Z pressed nose-down at -45 deg from 80 m bottoms out 4-6 m over the ground (74-76 m lost). Keep as is (no assist), or a higher stall margin / a different gauge start (level the nose before Z)?
3. If the other jets get HOVER later (jets_nohandover_v68), they need their own stall_mps_by_craft row or Z from hover is a deep stall again.

## Proposed next job
SHELLOPEN ADD2 (pod/strip/gear-well air, part 8 / part 7 stops, part 7 piece 27), then ADD3 (walk-in craft cuts, Drawbridge first).
