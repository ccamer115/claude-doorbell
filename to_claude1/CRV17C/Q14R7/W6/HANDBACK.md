---
id: REFILL 7 W6 (V3B OFF burn-down, next 15 rows)
from: Claude2 (cloud thread "Turn on the next 15 switched-off rows")
status: DONE
finished_utc: 2026-12-14T20:20Z (date -u)
machine: cloud
base: PC main cdd5b0f4 (cloud tree = source_8d973774_tracked + 6 main diffs; fec->cdd diff sha 801163e7 checked)
---
# W6: next 15 OFF rows after V3B (rows 44-96 still false on cdd5b0f4). 10 switches now have a ready ON diff on cdd5b0f4 + PLAY_SAFE line, held only for the PC/laptop row already named for Tue 15 Dec. 5 stay OFF to Mon 28 Dec with their written reason (unchanged). 0 removed.

Rows picked: every row after V3B's row 43 that is still `false` on cdd5b0f4, skipping rows already given a V3 date tonight (feelrange, hullparts, trebuchet_t1, hitlod, objectives, rungpreset) and the space-removal stack (fire_lanes, flak, flux_charge, orbital_slots, in_system_jumps). Claimed with mkdir OFF/<switch>/W6 (the row folders already existed).

| row | switch | result | lands when (deciding row, date) |
|---|---|---|---|
| 44 | faction_balance_x20 | STAYS OFF, reason unchanged (unratified X20 balance guesses, space layer, not in the demo; ruling 16:50Z items 6-7) | Mon 28 Dec: Costa ratifies X20 or it retires with the operational layer |
| 46 | ffx02_ballista_fx_v66 | STAYS OFF: its sockets hang FX on FAN_TILT_L/R, which the live Hawk does not have, so ON builds nothing. Needs an art-side socket remap first | Tue 15 Dec BALLISTA_FX PC row after a remap; else remove Wed 16 Dec |
| 48 | ffx02_crossbow_fx_v66 | ON diff ready (with 49) | PC CROSSBOW_SWAP_LOOK, Tue 15 Dec by 14:00Z (ruling item 2: lands automatically on pass) |
| 49 | ffx02_crossbow_merge_v66 | ON diff ready: ffx02_crossbow_merge_v66_ON_on_cdd5b0f4_HELD.diff (rebased from the fec5a422 HOLD diff; adds tests/v70crossbowswap/g_crossbow.gd) | same row |
| 51 | ffx02_drawbridge_merge_v66 | ON diff ready (with 52) | PC DRAWBRIDGE_R4B_LOOK, Tue 15 Dec by 14:00Z; FAIL -> both removed Wed 16 Dec |
| 52 | ffx02_drawbridge_r4b_v66 | ON diff ready: ffx02_drawbridge_r4b_v66_ON_on_cdd5b0f4_HELD.diff | same row |
| 54 | ffx02_movers_v66 | ON diff ready: ffx02_movers_v66_ON_on_cdd5b0f4_HELD.diff. Not proven in the cloud: unit_ffx02_movers.gd needs the real craftw1 models (rotor/tilt clips), a stand-in rig would only test our own fake model | PC: tests/v66ffx02/unit_ffx02_movers.gd PASS, -- --red=off FAIL, Tue 15 Dec |
| 55 | ffx02_trebuchet_fx_v66 | ON diff ready: ffx02_trebuchet_fx_v66_ON_on_cdd5b0f4_HELD.diff (engine look change on the E2) | PC TREB_FX look row, Tue 15 Dec; FAIL -> flag + craft/vulture FX keys removed Wed 16 Dec |
| 65 | geardmg_v67 | ON diff ready: geardmg_v67_ON_on_cdd5b0f4_HELD.diff (cloud can't drive vehicles, so its gauges can't run here) | PC gear_core.gd + gear_pair.gd, Tue 15 Dec |
| 67 | gravlift_v66 | STAYS OFF (Costa i41: Titan Beetle boarded only once downed, never ON). Not removed tonight: it shares its gauge tests/v66gl/probe_gl.gd with beetlefit_v66, so both retire together | Mon 28 Dec, removed with beetlefit_v66 (V3B date) |
| 84 | n18_v70 | ON diff ready: n18_v70_ON_on_cdd5b0f4_HELD.diff (PLAY_SAFE line already in the cdd5b0f4 bat) | laptop storm ABAB spike count, Tue 15 Dec; FAIL -> arm removed Wed 16 Dec |
| 87 | noseout_v581 | STAYS OFF, reason unchanged (ON turns PARKED58 + PELICANDROP red; Spirit hangar not in the desert demo) | Mon 28 Dec, post-demo Spirit fold |
| 90 | packsign_v70 | ON diff ready: packsign_v70_ON_on_cdd5b0f4_HELD.diff. Must not land before the cut ships raw_bundle.pck.sha256, or the PC's own build refuses its bundle | PC PACKSIGN-CUT, first reach_build cut Tue 15 Dec |
| 91 | pathfix_v64 | STAYS OFF, reason unchanged (measured worse ON: REALMOVE 12 fails vs 9 off; r7 hangar paths only) | Mon 28 Dec, retire with the r7 hangar maps |
| 96 | poolwarm_v70 | ON diff ready: poolwarm_v70_ON_on_cdd5b0f4_HELD.diff | laptop Vulkan pipeline-compile count, Tue 15 Dec |

## Checks run (cloud, Godot 4.7.2 headless, cdd5b0f4 tree imported)
- Each ON diff: `git apply --check` OK on clean cdd5b0f4; swreg check GREEN on each branch. The flips change the data flag and the swreg default only (plus the crossbow gauge file).
- Env check, all 8 applied (W6_ALL_8_ON_on_cdd5b0f4_HELD.diff, sha 81f47250): no env = all 7 ffx02/gear flags ON; with the PLAY_SAFE lines = all OFF. Red control: clean cdd5b0f4 reads all OFF.
- playsafe_gate.py runtime arm (filtered to the switch) on n18/poolwarm/packsign branches with PLAY_SAFE_cdd5b0f4_full_plus_W6.bat: OK each. Red: poolwarm with the old bat (no line) = FAIL MISSING / "line leaves it ON".
- Not run: the deciding gauges themselves (art, vehicles, Vulkan, cut tool are PC/laptop-only).

## PLAY_SAFE
PLAY_SAFE_cdd5b0f4_full_plus_W6.bat = GATES_cdd5b0f4/PLAY_SAFE_cdd5b0f4_full.bat + 9 lines (n18 was already there): FFX02_CROSSBOW_MERGE/FX, FFX02_DRAWBRIDGE_R4B/MERGE, FFX02_TREBUCHET_FX, FFX02_MOVERS (_V66), GEARDMG_V67, POOLWARM_V70, PACKSIGN_V70. Add each line in the same cut its ON diff lands.

## Ready to fold on the PC
Land a row's ON diff the moment its named row passes. W6_ALL is only for a stack test; don't land it whole.
