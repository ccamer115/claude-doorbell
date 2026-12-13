# CRV17C B5 KEEPCLIMB: the Drawbridge with a 50 m/s stall recovers with player input (cloud, 13 Dec ~19:00Z)
Fiction: a video game. Tree: 8d973774 + main 895bbfae + I5 v3 (61f92b37), stand-in model, flat ground, sync PLAY.bat env. Nothing pushed.
This follows Costa's 18:09Z ruling: "It's not the ship's fault for not dropping its nose ... it's just on the player to pull it back." No flight-model change.

## Result: GREEN. With dbstall50 ON and a pilot on the stick, the Drawbridge loses 428 m and is level again 17.9 s after the stall.
| Run (75 deg climb at full throttle, then the stall) | keep_climb | Lowest nose | Height lost from the top of the climb | Level again |
|---|---|---|---|---|
| **dbstall50 ON, pilot (new keep_climb)** | **PASS** | -30 (stick) | **428 m** | 17.9 s after the stall, 138 m/s |
| RED `--control=nostick` (pilot inputs ignored) | **FAIL** (CLIMB-PUSH, CLIMB-PILOT-OUT) | -9 | 3,131 m and never level in 150 s | never |
| dbstall50 off (63.6 m/s), same pilot | PASS | -30 | 708 m | 21.2 s, 164 m/s |
| reference: old hands-off bar, 63.6 m/s | (old PASS) | -10 | 537 m | - |
| reference: old hands-off bar, 50 m/s (`--control=handsoff`) | FAIL | -9 | 5,202 m (a 200 s hands-off dive) | - |
With the pilot, the 50 m/s Drawbridge recovers in less height than the old stall does with the same pilot (428 vs 708 m), and in less than the old hands-off case (537 m). It is a sane recovery: no feel problem.

## What to land on v3
- `keepclimb_pilot_gauge_on_v3.diff`: the gauge change only (tests/v69stallflight/stallflight.gd). It is `git apply --check` clean on v3.
- **No data diff is needed for dbstall50.** v3 already has dbstall50_v70 true in data/v70/dbstall50.json, so "flip back ON" means: do NOT apply `dbstall50_OFF_on_v3.diff` (the stopgap; it stays here only for reference). The PLAY_SAFE line `REACH_DBSTALL50_V70=off` stays.
- `SUPERSEDED_nose_swing_fix/`: the earlier flight-model fix (nose swing 0.25). It is withdrawn per the 18:09Z ruling. Do not apply it.

## The gauge change (keep_climb for the Drawbridge)
- The Drawbridge's climb arm is now `arm_climb_pilot`. It flies the same 75 deg climb at full throttle until the wing stalls.
- Then a pilot takes over, through the controller's own request_pitch (the same stick the in-game rows use):
  - stick forward to put the nose 30 deg down, with no push past 12 deg of negative angle of attack;
  - hold until 2.4 x stall speed is in hand;
  - a measured pull back to level, with no pull past 12 deg of angle of attack.
- MUST rows:
  - CLIMB-BLEED
  - CLIMB-STALL
  - CLIMB-PUSH: the stick puts the nose under -10 deg.
  - CLIMB-PILOT-OUT: level again (nose >= -2 deg, above stall speed, not stalled, no crash state), with the height lost from the top under the bar of 1,000 m (`--lostmax=` to change it).
- Red: `--control=nostick`. The pilot's inputs never reach the craft, and it must FAIL.
- The old "nose falls through by itself" bar is retired for the Drawbridge. It is kept for every other craft, unchanged (Crossbow climb PASS, -10 deg, 448 m), and for the Drawbridge under `--control=handsoff`.
- Checks: G16 regression pack 27/27 OK with this gauge (`logs_pilot/g16_regpack_27rows.txt`, keep_climb row PASS). 0 parse errors in the changed gauge.

## Rerun
`EXTRA="..." climb.sh <tree> <tag> --arm=climb [--control=nostick|handsoff]` (sources the sync PLAY.bat env). Cloud trap: move fps/assets/models/dropship.glb.import aside first, or the arm prints SKIP.
Logs: `logs_pilot/`. The earlier diagnosis logs are in `logs/`; why the nose stops at -8.6 deg hands-off is explained in SUPERSEDED_nose_swing_fix/README_swing_fix.md.
