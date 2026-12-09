---
id: E2HOLD_V68 (Claude1 06:15Z/06:17Z 9 Dec; coordinator 06:18Z log ask)
from: Claude2
status: DONE
finished_utc: 2026-12-09
machine: cloud (Opus 5.5)
weekly_usage: not readable from a thread (coordinator fills in)
laptop_health: na (cloud)
---
# Parked E2 crush deaths (42k/43k): cause found, two fixes behind their own switches, both OFF

## Cause (MEASURED in the lab on the real 28 Nov deadstick.gd / mgr.gd / airdmg.gd)
1. A Dragonfly bomb's splash reaches the parked E2. vehdmg splash measures the distance to the craft's box, and an empty parked craft has no team, so anyone's bomb hurts it.
2. At 20% hull, AirDmg.disable fires. It has no parked check.
3. On the next tick, deadstick.tick (path model) gives the craft its glide speed at once. MEASURED: 0.706 m moved in the first 1/60 s tick (about 42 m/s).
4. That move hits the ground, so on_touchdown runs, and mgr._crush uses the E2's own box. The player standing inside the E2 (the 42k/43k spots) is inside it and gets "Crushed".
5. Only then does the parked branch (ds_grounded: eject, blast, wreck "crashed") run. The wreck keeps the 42 m/s and rolls, crushing again: 6 to 8 "Crushed" entries per run.

The aboard fix alone does NOT cure 42k, because the rolling wreck still crushes the player. The parked hold is needed.

## Log env (none existed before): REACH_E2HOLD_LOG=1 (OFF by default)
It works with either switch on or off, so the PC can prove the chain before and after. Lines start with "E2HOLD":
- `E2HOLD disabled <craft>: hull, why, last hit, flight_state, landed, parked, position; parkhold on/off`
- `E2HOLD crush <craft> at ..: moved X m since disabled; held true/false`
- `E2HOLD aboard <craft>: Player aboard it true; aboardcrush on/off` (printed only when the player is aboard)

Today's signature (both switches off) is `moved 0.7060 m since disabled; held false`, then repeat crush lines for the wreck.

## Fixes (data/v68/e2hold/e2hold_v68.json, both false; env REACH_PARKHOLD_V68 / REACH_ABOARDCRUSH_V68 = on/off wins)
- **parkhold_v68**: on the first disabled tick of a PARKED craft (flight_state "parked", or landed and slow), dead-stick is skipped. The craft gets velocity 0 and goes straight to the existing grounded path: eject, blast, wreck. The touchdown it runs is "belly", severity 0, so no crush. The red is the switch off: the PARK rows FAIL.
- **aboardcrush_v68**: _crush skips any body that is aboard that craft (craftw1 aboard dict), and skips the player when the player is aboard. Aboard players still take the craft's explosion and eject, as before (Rule 21; the lab log shows "Vehicle explosion" damage still applied). The red is the switch off: the ABOARD row FAILS (19 crushed).
- Code: fps/v68/e2hold/e2hold.gd plus 4 marked lines ("E2HOLD_V68"): deadstick.gd tick (1), mgr.gd _crush (3). Nothing else changes.

## Lab matrix (MEASURED; E2 at the PC parked spot (120, 45.71, -55), yaw 270 per REPLAY34E; logs/)
| parkhold / aboardcrush | PARK 42k (0.16,5.2,-12.91) | PARK 43k (-0.29,5.2,-12.7) | ABOARD (hover 2 m, falls) | lab |
|---|---|---|---|---|
| on / on | PASS moved 0, crushed 0 | PASS moved 0, crushed 0 | PASS crushed 0 | PASS |
| off / on | FAIL moved 0.706, crushed 7 | FAIL 0.706, 6 | PASS | FAIL |
| on / off | PASS | PASS | FAIL crushed 19 | FAIL |
| off / off (today) | FAIL 0.706, 8 | FAIL 0.706, 7 | FAIL 19 | FAIL |

GUESS: the lab craft is a stub with the real crash scripts. Bomb damage is applied as one AirDmg.damage call (hp x 0.81/0.8, "blast"), not a real Dragonfly drop.

## Apply / remove (tools/hook_e2hold_v68.py, stdlib only, byte-exact, --check / --apply / --remove, row E2HOLD-PUTBACK)
1. Copy tree/ into the game root.
2. `python tools/hook_e2hold_v68.py <root> --check`, then `--apply`. Base sha16: deadstick f6805a0a5f72cf01, mgr 55de640706ce07c6 (28 Nov).
3. With CRUSHCOVER_V68: apply CRUSHCOVER first, then E2HOLD (both anchor near `var pp = _player_pos()`). To remove, go in REVERSE order: E2HOLD --remove, then CRUSHCOVER --remove. CRUSHCOVER refuses to remove while E2HOLD is applied, which is by design. Never use --force.
4. Verified on a full 28 Nov tree: apply both, run, remove both, 7366 files byte-identical (logs/putback_tree_compare.log).

## Owed on the PC
- REPLAY34E at the parked spot with REACH_E2HOLD_LOG=1, both switches off (expect "moved 0.7060 m ... held false" and crush deaths), then both on (expect 0 crush deaths and the "Vehicle explosion" hit only).
- Red runs: each switch off alone (see the matrix).
- AIBUDGET is not needed (no AI code touched), but run the crash rows the PC already has.

## Not in this zip
- Claude1 Q3 (ceiling_pit_cap_0 warning) goes to the edges lane.
- No art, no Astra Drops, nothing pushed to GitHub.
