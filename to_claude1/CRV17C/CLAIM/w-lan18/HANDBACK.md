---
id: w-lan18
from: Claude2
status: PARTIAL
finished_utc: 2026-12-14T13:17Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud only)
---
# w-lan18 (lan_18 veh_pair seat test): found why the gauge can't pass on current main (it starts inside the fly-in dropship) and fixed the gauge. The seat/drive rows still need the PC: the cloud's stand-in vehicle models have no seat anchor.
Fiction: a video game. Base main 3b73c817. Diff `w-lan18_vehpair_start_on_foot_on_main_3b73c817.diff` (sha 58adb432): 1 file, test code only (tests/v67vehnet/veh_pair.gd, +3 lines). It needs no switch and no PLAY_SAFE line.

## What was found (cloud, real 2-process ENet pair, script vp_cloud_runner.sh)
1. **On main, veh_pair starts inside the dropship.** flyin_v69 and dropin_v67 are ON in data. The host player is in mode DROPSHIP when it tries the Coyote, and every boarding is refused "Seat unavailable; stop / land first" (logs/dbg.txt).
   - The joiner's race try is refused for the wrong reason, "too far from the vehicle", where the gauge expects the seat to be taken.
   - The PC runner hits this too unless its bat sets the fly-in off. veh_pair is older than the fly-in.
   - **Fix (gauge only):** veh_pair sets REACH_FLYIN_V69=off and REACH_DROPIN_V67=off unless the runner set them. After it, the host is on foot and the joiner's race is refused "Seat refused by the host: seat taken", the right reason (logs/fixed.txt, logs/nofly.txt).
   - **Red:** without the patch, mode DROPSHIP (logs/dbg.txt, logs/base.txt).
2. **The cloud can't finish the seat/drive rows.** possession.gd:84 `seat.seat_anchor.global_transform` hits a null seat_anchor (logs/seat_anchor_null_error.txt) because the cloud's vehicles come from stand-in models with no anchor nodes (vehicle_v58.gd:197 setup errors).
   - The player is seated, but enter() stops at the error and returns false.
   - So NET-VEH-SEAT and REFUSE on the joiner, and FOLLOW/DRIVE/EXIT/SMOOTH (0 m driven), FAIL in the cloud on clean main too. This is the rig, not the code.
3. **CRV04 A+B (incl. seatconfirm_v70) on top of main gives the same rows as clean main** (logs/ab_on.txt vs logs/base.txt): MAP and PLACE PASS, host SEAT PASS, the rest rig-limited as above. No regression shown; not a full proof.

## Ready for the PC? (steps)
1. `git apply w-lan18_vehpair_start_on_foot_on_main_3b73c817.diff` (or set REACH_FLYIN_V69=off and REACH_DROPIN_V67=off in the veh_pair bat).
2. PC row owed: veh_pair host + joiner on the PC with real art, ON (all rows) and the usual VEH_NET_CONTROL reds (nosnap, noseatcheck, nodrive, noseat). Run it once also with CRV04 B applied (seatconfirm: the joiner drives only after the host's yes).

## Questions / blockers
- The PC row is the blocker (stand-in models in the cloud).
