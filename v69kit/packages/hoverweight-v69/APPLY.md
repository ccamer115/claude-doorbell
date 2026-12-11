# hoverweight_v69 v1: heavy hover for every hover craft (10 Dec 2026)

Costa 10 Dec 11:48Z after flying V68_2: Drawbridge hover has no weight, "way too responsive", "stopped way too quickly"; 12:06Z: in hover he could fly as fast as flight mode. He wants his Crash Lab feel carried into HOVER for all hover craft.

## What it does
Switch `hoverweight_v69` (OFF by default; env `REACH_HOVERWEIGHT_V69=on|off`). With it on, the seated pilot of a hover aircraft in HOVER, flying the flightctl_v67 keys, gets the Crash Lab hover model (lab.js `tickHover`, spec `crash-lab/CROSSBOW_HOVER_FOR_GAME.md`) in place of the bfheli lift / drag / height hold:
- lift only along the craft's own up; hands off = exactly the weight, so any tilt costs height; past `acos(1/max_lift_g)` it sinks even with Space;
- lift follows Space/Ctrl through a spool; the rotors' damping caps the climb;
- drag sized so `top_tilt_deg` held level settles at `top_mps`; the pilot stops by tilting back;
- pitch / roll / yaw rates each build at their own acceleration (pitch laziest); nothing levels the hull; no height hold (bfhelihold's push is dropped);
- above hover top (speed carried out of FLIGHT) the drag stops growing (gentle bleed, #92) and the engines add no speed along the travel: fixes hover out-running FLIGHT (cause: vtolmomentum_v66 removed the clamp and capped the drag at 6 m/s2, and nothing limits tilt);
- the engine-damage layer's own tilt push in `_hover_post` is dropped while this flies; the engines' live share (`f_fwd`) scales the lift instead. Its torque / roll-over / repair logic is untouched.
Keys unchanged: W/S pitch, A/D roll, mouse X yaw, mouse Y nothing to the hull, Alt free look, Space/Ctrl lift, Shift = rear engines on craft that have `rear_thrust_g` (Drawbridge, Trebuchet).

Numbers: `data/v69/hoverweight.json` rows. falcon (Crossbow) = Costa's signed-off lab rev 19. vulture (Trebuchet) = his 6 Dec paste. pelican, hawk, phantom, spirit, lich = GUESS, not flown. A craft with no row keeps the old hover.

## Apply
1. Copy `files/` over the game tree (adds `data/v69/hoverweight.json`, `fps/v69/hoverweight/hoverweight.gd`, `tests/v69hoverweight/hw_logic.gd`).
2. `python tools/patch_hoverweight_v69.py <tree>` (3 inserted lines in `fps/v66/bfflight/flight.gd` heli_tick, 1 in `fps/v66/enginedmg/engines.gd` _hover_post; anchored, idempotent; `--check` dry run; `--revert` = byte-identical to before).
3. Play bats: `REACH_HOVERWEIGHT_V69=on`. MUST also have `REACH_HOVERTRIM_V68=on` (MOTH_V68e): without it an undamaged Crossbow is disabled as "pitched over" just after lift-off (Costa's 10 Dec kick-out; reproduced in cloud, fixed by hovertrim).

Order with other V69 packages: any. stallflight_v69 / rolltakeoff / boost_v69 hook controller.gd tick_plane (FLIGHT); hovertrim hooks other lines of engines.gd; none touch heli_tick.

## Cloud results
`ROWS_CLOUD_2026-12-10.txt`: logic rig 7 craft all PASS (10 checks each), 4 red controls each FAIL as they must; in-game smoke for Drawbridge and Crossbow.
Measured Drawbridge (guess row): W held = 30 deg in 1.95 s (old 1.4 s); rest to 30 m/s 8.2 s; hover top 40 m/s at 30 deg; levelled hands off from 30 m/s still 16 m/s after 10 s and 235 m; full stop by tilting back 30 deg 6.8 s and 137 m; Space climb 9.7 m/s; holds height only to 40 deg of tilt.

## PC rows owed (quiet PC not needed for 1-5; no timing)
1. `godot --headless --path <tree> -s res://tests/v69hoverweight/hw_logic.gd -- --craft=pelican` (and falcon, vulture): `HW RESULT ... fails=0`.
2. Same with `--control=snappy`, `tiltcomp`, `nocap`, `brake` (pelican): each must FAIL.
3. ri_flight (Drawbridge real-input row) with the switch on: takes off, flies, lands; no script errors. Its landing / speed bars were written for the old hover and may need report-only.
4. Engine damage with the switch on: e2_recover + rot_r6 (rotorspool) rows: a shot rotor still winds down, craft sinks, repair gives control back.
5. HOVER -> FLIGHT -> HOVER with stallflight_v69 + freefall_v68 on (sf_handover): arriving in HOVER at speed bleeds at about 5.7 m/s2, no jolt.
6. AIBUDGET not needed (player-flown only, no AI path). AI / squad pilots that sit in the pilot seat of a hover craft (orbit pilot, flyin) DO get this model: check the door-gun orbit pilot still flies (bfdoorpilot) before the switch goes on in a play build.
7. Costa flies it: Drawbridge numbers are a first guess for him to tune.
