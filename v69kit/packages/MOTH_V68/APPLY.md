# MOTH_V68e = MOTH_V68d + HOVERTRIM (switch `hovertrim_v68`, OFF). 10 Dec 2026. Fiction: a video game.

## The fault (mo01: "HOVER sinks 3 m after takeoff, then not seated")
Not a sink. Two seconds after takeoff ENGDMG disabled an undamaged Moth with "Engine failure" (hull 100 %):
`engines.gd _hover_post -> _go_down ("pitched over")`. With `flightdmg_v67` on, the hover torque is every live engine's thrust about the
centre of mass, and by Costa's no-assist rule nothing trims it. That is right for LOST thrust. But the Moth's two engines both sit aft
of its centre of mass, so it has that torque with every engine whole: it pitched past `upset_disable_deg` (70) in about 2 s, went dead
stick, hit the ground, and every later arm found the pilot thrown out ("not seated"). The Drawbridge never showed it because its four
engines balance. Any hover craft with an uneven engine layout has the same fault once `enginedmg_v66` is on (it is, in V68).

## The fix
`fps/v68/hovertrim/hovertrim.gd`: the torque of the same craft with all engines whole is taken out; what an engine loss changes is
left in full (still no assist, nothing levels a damaged craft). Two lines in `fps/v66/enginedmg/engines.gd` (a const and one call right
after `var ta := F.torque(c, s, tw)`), both a pass-through while the switch is off.
Data `data/v68/hovertrim.json`; env `REACH_HOVERTRIM_V68=on|off` wins; red `REACH_HOVERTRIM_CONTROL=notrim`.

## Apply (after MOTH_V68d and its PC_BATCH 08/08c prerequisites; order against stallflight does not matter)
`python -I tools/patch_hovertrim_v68.py <source_dir> --check`, then without `--check` (copies `files/`, adds the 2 lines; `--revert`
restores engines.gd byte for byte: checked).

## Cloud results (V68 fold2 + PC_BATCH 08/08c + MOTH_V68d + stallflight v1.4f + driver v2.16)
/mnt/project-files/linux-runner/results-2026-12-10/moth_v68e_hovertrim/
- mo01 (MOTHFLY, 8 bars) with REACH_HOVERTRIM_V68=on: PASS 8 of 8 (hands off 3 s lost 0.01 m; W 6 s reaches 38.8 m/s; stall at 44 m/s).
- Red, REACH_HOVERTRIM_CONTROL=notrim: FAIL (the old crash). Switch off: FAIL the same way (seen 3 times).
- Drawbridge unchanged: ri_flight `e2_recover` and `rot_r6` give the same verdict lines to the last digit with the switch on and off.
- Moth under stall flight (mo01 with REACH_STALLFLIGHT_V69=on, REACH_FREEFALL_V68=on, hovertrim on): hover, z0 and drop40 PASS; zspeed FAILS
  on one bar only, "climbing at the end": after Z at 163 m/s hands off, the old model climbs by itself and stall flight does not (no
  assists: it holds its nose and sinks a little until the pilot pulls). That bar is jetstall's and should be REPORT-only when
  stall flight is on. The Moth stalls at 44 m/s under stall flight (stallflight v1.4d reads MOTH's own row).

## Rows for the PC
| row | env added to MOTH's mo01 row | want |
|---|---|---|
| mo01 | REACH_HOVERTRIM_V68=on | PASS 8 bars |
| mo01 red | REACH_HOVERTRIM_V68=on, REACH_HOVERTRIM_CONTROL=notrim | FAIL |
| e2_recover, rot_r6 (ri_flight v2.16) | REACH_HOVERTRIM_V68=on | PASS, same numbers as off |
Also owed on the PC: AIBUDGET is not needed (not AI); core gate with the switch off.

## Not done
- No in-game stall flight row flown BY the Moth with the real-input driver (ri_flight boards a Drawbridge only). The MOTHFLY gauge with
  stall flight on is the coverage for now.
- Other hover craft with uneven layouts (Trebuchet, Falcon, Hawk, Lich) were not flown; the fix applies to all of them the same way.
