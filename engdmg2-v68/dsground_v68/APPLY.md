# DSGROUND delta (dsground_v68, OFF) on top of ENGDMG v2 v1.6 — 9 Dec 2026

## The bug (V66 dead stick, live in play)
`fps/v66/crash/deadstick.gd` sets `ds_grounded` from `flight_state == "parked"`. HOVER mode never moves flight_state off "parked" (only the FLIGHT tick does).
So a Drawbridge Disabled while HOVERING, at any height, counts as "disabled on the ground". At touchdown, mgr.gd on_touchdown takes the grounded branch and blows it up where it stands, instead of judging belly / hard / fatal.
That breaks the survivable crash-landing ruling (3 Dec) for every hover-mode disable, and it refused the v2 repair recovery (PC e2_recover: grounded true from 455 m down to 320 m).
FLIGHT-mode disables are fine (flight_state changes there).

## The fix
- `engdmg2.gd`: `grounded_at_disable(c)`. With the switch ON, grounded = really on its gear: all 4 supports, or landed and still. OFF = the V66 expression exactly.
- deadstick.gd: one line swapped to call it (falls back to the old expression if the file is missing).
- The v2 recovery check asks the ground directly (`_on_ground`). Only matters with engdmg2_v68 ON.
- Red: `REACH_ENGDMG2_CONTROL=oldground`.

## Apply
`python -I tools/patch_dsground_v68.py <tree> --check`, then without --check (`--revert` undoes). The tree must already hold v1.6 (3 file shas checked).

## Rows (one Godot at a time, watchdog on)
| row | command | want |
|---|---|---|
| G1 | `--check` on a test copy, then apply | all OK |
| G2 | gauge `--arm=grounded` | PASS (GROUND-FLAG, GROUND-TOUCH) |
| G3 | gauge `--arm=grounded --control=oldground` | FAIL GROUND-FLAG |
| G4 | arms recover, f_recover, hover, f_fade + the E4 set | PASS as before |
| G5 | driver `ri_flight.gd --row=e2_recover --bat=<S4h PLAY.bat>` with `REACH_DSGROUND_V68=on` | repair gives the stick back |

Cloud (Godot 4.7.2, stand-in box): G2 PASS, G3 FAIL GROUND-FLAG, recover/f_recover/hover/f_fade PASS.
Switch OFF = no change. Turning it ON for a play build is Costa's call.
