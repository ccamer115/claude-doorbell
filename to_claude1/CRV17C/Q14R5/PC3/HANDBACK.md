---
id: PC red item 3 (PC_RED_ITEMS_cdd5b0f4.md): REALFALL fails in both arms
from: Claude2
status: DONE
finished_utc: 2026-12-14T19:04Z
machine: cloud
weekly_usage: unknown (threads cannot read Settings > Usage)
laptop_health: na (cloud only)
---
# REALFALL is the RIG, not the game: reproduced with the real Rim heights, fixed in the gauge (test-only)
## Cause (measured)
- Cloud tree: REVIEW_STACK + the 18:20Z refresh queue + CRV04 A netauth (on 3b73c817, applied) + rigfix 307e3b99. cdd5b0f4 itself is not on sync; it carries the same netauth + rigfix.
- Without the desert height file: PASS 6/6 (the cloud's old result). With the real Rim height_2m.r16 (sha 57fd7601, parts 01-04) in data/v67/desertrim/: REALFALL FAIL, exactly the PC's row. Red arm (respawnauth off): REALFALL fails too, because the same distance check refuses it. That is why it fails in BOTH arms.
- Why: the base respawn spot is Terrain.floor_at(0, 4) (s4g spawn_point, baserespawn target). Terrain loads lazily. The rig turns the desert game off (rigfix 307e3b99), so only some host-side code loads the heights. The host's base spot was the Rim's 45.7 m, while the joiner's own game (heights never loaded) respawned it at y 0.1 on the rig floor. The host refused the real respawn as "45.7 m from the base and the start" and the joiner snapped back to where it died (logs/before_fix_*).
- Game: no bug in the desert. With the desert on, both machines load the heights and agree; the fixed rig shows the joiner placed at (0, 45.6, 4), the host copy 0.00 m off, and no refusal. A latent split remains only on a non-desert map where the host loads the heights lazily and the joiner does not. That is not a LAN play case today.
## Fix (test-only, no game file, no switch, no PLAY_SAFE line)
PC3_respawnauth_rig_basefloor_after_rigfix_307e3b99.diff: one file, tests/v70respawnauth/ri_respawnauth.gd. Both machines load the heights in the rig, and the base floor goes at Terrain.floor_at(0, 4) - 0.5: 45.6 with the file, -50 without it (as before). Control REACH_RESPAWNAUTH_RIG=old = the old floor.
## Checks run (cloud, real Rim heights)
| arm | result |
|---|---|
| fix, heights present | PASS 6/6, rc 0 (logs/pc3_fix_rim.txt) |
| fix, heights absent | PASS 6/6, rc 0 (logs/pc3_fix_nofile.txt) |
| red: run_pair.sh off (respawnauth off), heights present | FAIL CHEAT, NANYAW_REFUSED, NANYAW_THEN_REAL, REPLAY, rc 1; REALFALL OK there (logs/pc3_red_off_rim.txt) |
| control REACH_RESPAWNAUTH_RIG=old, heights present | FAIL REALFALL, rc 1 = the PC's failure (logs/pc3_ctl_old_rim.txt) |
## Ready to fold in on the PC?
git apply after rigfix 307e3b99 (it touches only that gauge file). PC re-run: tests/v70respawnauth/run_pair.sh, and again with "off". Expect PASS and FAIL.
## Note
On this cloud tree swreg is RED only for the 4 netauth switches, because the 3b73c817 netauth swreg hunk was not applied here. cdd5b0f4 has those entries (the PC gates are green). Not caused by this diff.
