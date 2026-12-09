# APPLY SHELLOPEN_V68 ADD3 LICH = SHOTTRI_LICH_V68 (PC V68 fold tree, on top of ADD3 DRAWBRIDGE + ADD3 BOMBARD)
Claude2, 9 Dec 2026. Fiction: a video game. Claude1 08:35Z (ADD3 list: Drawbridge, then Bombard, then Lich; one zip and one switch per craft),
08:44Z (a MOVING perf row; POSE rows at 25 / 50 / 75% with a nofollow red that fails mid-blend; truth from the FULL drawn model, NEW HOLES 0;
report the relief dropped), 10:13Z (keep full hulls) and 11:18Z ("weld shared vertices after decimation (merge by distance on the shot mesh),
then gate CRACK = 0, with the red kept ... the corrected probe rides with the Lich package"). Pair rule: every earlier SHELLOPEN zip stays as it
is. This addendum replaces 8 files and adds 3, and adds NO hook. New switch shottri_lich_v68 (data "on": false; env REACH_SHOTTRI_LICH_V68=on|off
wins). Off = nothing built for the Lich. The Drawbridge and Bombard switches are unchanged (still off in data); their hull data is rebuilt here.

## Needs first
- ADD3 DRAWBRIDGE and ADD3 BOMBARD applied (li00 checks the files this package uses). shottri_node.gd's follow mode moves the Lich's engine,
  bridge and lift shapes; tests/v68/shottri/d77_fakecraft.gd is the bare stand-in (it takes the craft's actor id); bat\run_row.ps1 is ADD2b's.
- ADD2b's 19 hook points (li00 runs ADD2b's tool with --check). ADD2's set-up line in fps/v66/craftw1/aboard.gd setup():
  `load("res://fps/v68/shellopen/shellopen.gd").ensure(c)`; shellopen.gd's ensure() calls shottri.gd ensure() for every craftw1 craft.
- VehFix shot hulls on (shot_hulls_v58: VehFix.shot_mask() returns 128). The shot body sits on layer 128 only.
- The craftw1 Lich package (craftw1_v66 on): collision assets/v66/craftw1/lich-collision.json 762952a1 (36 hitbox parts; the guard checks
  each part's points and bounds within 2 mm, else REFUSE and nothing is built), model
  assets/official/Covenant/craft/wave1_fable_2026-11-26/lich/Lich.glb 2a380668 (the drawn hull came from it), tscn assets/v66/craftw1/lich_fps.tscn.
- OneDrive layout: this folder is deliverables\SHELLOPEN_V68\ADD3_LICH\. bat\hook_shottri_v68.py is ADD2b's tool (same bytes), --check only.

## 1. The files (copy tree\ over the tree; li00 then says 11 SAME)
| tree path | was | now | what |
|---|---|---|---|
| fps/v68/shottri/shottri.gd | c8d98c76 (ADD3 BOMBARD) | 5b7fa513 (CRLF) | + the Lich row in the W1 table (its data, collision, switch, 36 parts). Nothing else changed: D77, Longsword and E2 paths the same (cloud rows c31 / c33 / c67 PASS) |
| data/v68/shottri/lich_shot_v68.json | - | 4def089d | new: the Lich's drawn hull: 30 triangle shapes (16,897 triangles, both faces) + 102 convex hulls, 5 groups (Lich, BOARD_DOOR, GRAVLIFT, PIVOT_ENGINE_L, PIVOT_ENGINE_R) with rest transforms, zones and part centres |
| data/v68/shottri/shottri_lich_v68.json | - | 75d46720 | new: the switch ("on": false) |
| tests/v68/shottri/probe_shottri_w1.gd | fae7ed11 (ADD3 BOMBARD) | fc42bb89 (CRLF) | + craft=lich (poses REST, FLIGHT, PARKED, BRIDGEOUT, M25-M75; sets MOUTH, LIFT); + CRACK count (gated 0) and the probe red REACH_SHOTPROBE_RED=dropgroup:<node>; Longsword rows unchanged |
| tests/v68/shottri/w1_lich_lines_68.json | - | 4a1f9480 | new: the Lich probe's lines (craft frame) |
| tests/v68/shottri/probe_w1_realctl.gd | aee0ca53 (ADD3 BOMBARD) | 9521cd8a (CRLF) | + craft=lich; INFO: vehsweep clip node present, each moving group's offset from its data rest; ground=1 (INFO floor) |
| tests/v68/shottri/perf_shottri_w1.gd | b7736d7b (ADD3 BOMBARD) | bc16303e (CRLF) | + craft=lich; the driver's clip players hold only their own clip's tracks (see NOTES 4) |
| data/v68/shottri/longsword_shot_v68.json | c927aaca (ADD3 BOMBARD) | 05bcdd7a | REBUILT: closed bits up to 4 m as hulls (was 3 m), triangle shapes welded at 0.1 mm: 233 shapes (14,735 triangles, 210 hulls; was 196 / 16,269 / 173) |
| data/v68/shottri/pelican77_shot_v68.json | 8660450b (ADD3 DRAWBRIDGE) | 3a43927c | REBUILT the same way: 213 shapes (19,298 triangles, 105 hulls; was 205 / 19,729 / 97). Fixes the 0.89 m-deep launcher-journal line (NOTES 3) |
| tests/v68/shottri/probe_shottri_d77.gd | b8b4586e (ADD3 DRAWBRIDGE) | 66b4e1f4 (CRLF) | CORRECTED: per-clip players hold only their own clip's tracks (the shipped copy left the wings and engines at rest in every pose); + CRACK (gated 0) and dropgroup red |
| tests/v68/shottri/perf_shottri_d77.gd | 40a11119 (ADD3 DRAWBRIDGE) | 53f0cbeb (CRLF) | the driver's players corrected the same way (the moving D77 now moves its wings: 101 shape sets a moving tick, was 76) |

## 2. Rows (bat\li99_run_add3li.bat; one Godot at a time; logs\ and batch_summary.txt as before)
li00 preflight; li11 Lich bare on (GATE), reds li12 off, li13 noback, li14 noexclude, li15 nofollow, li16 zoneshift, li17 dropbridge; li21 real
controller on (GATE), li22 switch off, li23 switch off but want built (RED); li31 desert on (GATE, the real parked Lich), li32 desert off (RED);
li41 perf with a moving Lich (6 runs); li51 Lich desert heavy fire on / off (6 runs: the turn-on check); rechecks with the rebuilt hulls: li61
Drawbridge bare on (GATE) + reds li62 droppod, li63 off; li64 Bombard bare on (GATE) + red li65 dropramp; li66 perf Drawbridge + Bombard (12
runs). Then re-run ADD3 DRAWBRIDGE db31 / db51 and ADD3 BOMBARD bm31 / bm51 (desert, real craft) from their own bat folders: they now use the
rebuilt hulls and the corrected probe. Expected lines: ROWS_LI_ADD3.md.

## Put-back
Copy ADD3 BOMBARD's shottri.gd, longsword_shot_v68.json, probe_shottri_w1.gd, probe_w1_realctl.gd, perf_shottri_w1.gd and ADD3 DRAWBRIDGE's
pelican77_shot_v68.json, probe_shottri_d77.gd, perf_shottri_d77.gd back (their zips have them; shas in the "was" column) and delete the 3
new Lich files (lich_shot_v68.json, shottri_lich_v68.json, w1_lich_lines_68.json). Or switch off: REACH_SHOTTRI_LICH_V68=off (nothing built for the Lich).
