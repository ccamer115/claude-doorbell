# C2-20261213-STACK: pre-check of the 5 pm ET cut stack (cloud, 13 Dec ~16:15Z). Fiction: a video game.

Base: b0b31650 + `STACK_CHECK/main/main_from_b0b31650.diff` (= ac57a0e2: G16, G16b, engoff). Main is now 2b7c8097; its 3 later changes
(HITS_SHADOW removal, PB-ORDER, S4-TROOP) were not in the diff and are not in this tree. Godot 4.7.2 Linux headless. No art, no native .so,
flat stand-in desert ground (see G16_REGPACK README). Nothing pushed.

## Verdict
The stack applies with **0 conflicts and 0 parse errors**. There are **2 real new reds**, both from the REVIEW_2b diff 03 follow-up:
BFFLIGHT DOORPILOT and DOORPILOT-SQUAD. There is also **1 landing trap** in buy_01: the new cards are hidden until their pictures are rendered.
**boot_world moves**, and fl_01 is part of the cause, which fl_01.md did not predict.

## Per step (landing order)
| # | Step | Apply | Parse | Gauges on the full stack |
|---|---|---|---|---|
| 1 | main diff (G16 + G16b + engoff) | clean | 0 errors (26 files) | engoff PASS 7/7; red --control=off FAIL (4) RED OK |
| 2 | engoff_01 | already in (patcher refuses: audio.gd pre-image DIFFERS, as expected) | - | - |
| 3 | fl_01 | clean (`git apply -p2`) | 0 errors | oomph x3 PASS, hithover x2 PASS, hitplane x2 PASS, 16 keep arms PASS; all 3 reds FAIL as wanted |
| 4a | buy_01 | clean; after-shas OK. Guard: vehu/switches.json pre-sha differs from the note's (tracked zip line endings); content differs only in the intended line | 0 errors | see buy below |
| 4b | buy_02 | clean; after-shas OK | 0 errors **after one `--import`** (before it, 16 "Identifier not found: MammothFloor/MammothGreybox" from new class_names) | GB3C PASS (red posts-off FAIL 2), FLOOR PROBE PASS (10/10 reds), WALK PASS 134/134 |
| 5 | SHELLAIR_V70 | clean (7 edits) | 0 errors | SHELLAIR_RESULT PASS; red nocraft FAIL [gate_on]; red nox FAIL (all craft rows) |
| 6 | wreckdig_v70 | clean (24 edits) | 0 errors | WRECKDIG PASS; WRECKDIG-RED PASS (old bounces seen, switch off) |
| 7 | REVIEW_2b diff 03 follow-up (the diff block in the md) | clean on ac57a0e2 | 0 errors; every name it calls exists (_motion, holds_body, rolling, _mgr, _crew_of, _drop_job, support_count...) | **BFFLIGHT: 13 fails vs 11 on main. New reds: DOORPILOT, DOORPILOT-SQUAD** |

## The 2 new reds (step 7)
- `tests/v66bfflight/run_bfflight_tests.gd`: DOORPILOT "seated false" and DOORPILOT-SQUAD "door gun taken false". They PASS on main. They FAIL on main + the REVIEW_2b fix alone (no other step), so step 7 is the cause.
- Likely cause (read, not proven): the new `doorseat._boardable()` drops main's `flight_state == "parked"` acceptance whenever the craft has gear, and asks for `support_count() >= 2` instead. The test's stub craft (`tests/v66bfflight/stub_craft.gd`, parked at (-1200, 0.2, -400)) has 4 gear points but no floor its gear rays hit, so the door gun is refused. The review's "c.gear empty fallback" covers a different test (line 1599), not this one.
- Choice for the PC: fix the fixture (give the stub a floor), or keep a `flight_state == "parked"` fallback in `_boardable`. Real-game effect not seen in the cloud. A parked craft whose gear rays hit nothing (a deck or pad edge) would also refuse boarding now.

## Landing trap (buy_01 / buy_02)
- `req.listed()` hides any card whose picture file is missing. `coyote.png`, `jackrabbit.png` and `bastion.png` do not exist until buy_01 step 4 (`req_pictures.gd`, windowed) renders them.
- With buy_01 landed and step 4 skipped, the U menu shows **no Warthog-type and no Mongoose-type card at all** (buyold OFF hides the old two, the new two have no picture), and no Bastion. Seen in the cloud: 31 listed, coyote/jackrabbit/bastion missing.
- With stand-in pictures: 34 listed. `coyote` -> warthog_lrv/M12_LRV_Warthog_R3.glb, `jackrabbit` -> mongoose_r5/M274_Mongoose_R5.glb, `bastion` ok on pad A-X1 (air_xl), charged 8000 of 8000, "walk aboard by the side step". `vulture` -> trebuchet_e2 scene; `banshee` (Moth) buys ok on A-2 -> moth_p3_fps.tscn.
- Red, PLAY_SAFE identity (BUYNEW off, BUYOLD on, REQUISITION off, E2 off): warthog + mongoose back (mongoose -> n07_b9 mongoose_LOD0.glb), vulture -> old vulture_fps.tscn. Red REACH_MAMMOTH_GREYBOX_V68=off: bastion not listed. Both as wanted.
- Note: the 4 Mammoth asset files (3 .glb + FLOOR.bin) are **gitignored** (`.gitignore: *.glb`, *.bin). "Commit on lane/buy" will not carry them. A cut built from git, or a fresh worktree, will lack them; only the meta json and .gdignore are committed.
- S4GPADS overall is FAIL (4 rows: BASE, PADS, BUY, ONEEACH) on **main too** with the same 4 rows. That comes from the cloud tree: no buildings, the D77 Pelican on A-1, ground vehicles not seated with no art. It is not caused by the stack.

## Golden-style A/B (headless, main vs full stack; not against the PC's recorded files)
- **boot_world MOVES.** (a) The boot-time Drawbridge ("pelican" in aircraft) position changes by ~1 m (-5464102,6873328,5459102 -> -5463091,6872810,5458091 mm). This comes from **fl_01 alone**: main + fl_01 gives the same new value. (b) MeshInstance3D -12, CollisionShape3D +33, OmniLight3D -2, Node3D -4, Node +1. This is most likely the Trebuchet E2 swap in buy_01, which buy_01.md predicts; it was not isolated.
- fl_01.md expected only flight_tape to move. On the PC expect **boot_world red from fl_01 too**: treat it as part of RR-F2, not as a stop.
- flight_tape, wave_schedule: same dump on main and stack (the cloud tape does not fly properly with no art, so it can't judge fl_01's tape move). hit_table / damage_table: empty dumps here (no soldier art), so they say nothing.
- run_golden.py itself reports CRASH in the cloud (no native .so). The A/B above compares the dumps directly.

## Not run / can't judge in the cloud
CREWYIELD (SETUP fails, hangar app, same on main), MONGOOSE (watchdog), six_hold LAN (6 desert instances, too heavy here), soldier_trace, all timing (TRB-E2-FRAME, BASTION-FRAME), pictures, export check of the .gdignore folder.

## Files
`stack_on_ac57a0e2_text.diff` (the whole stack on top of ac57a0e2, text files only; the Mammoth binaries are in buy_02_files), `stack_commits.txt`, `logs/`.
