# APPLY SHELLOPEN_V68 ADD3 DRAWBRIDGE = SHOTTRI_PELICAN_V68 + the E2 tail-deck split (PC V68 fold tree, on top of ADD2b)
Claude2, 9 Dec 2026. Fiction: a video game. Claude1 08:35Z (ADD3 list: Drawbridge first, one zip and one switch per craft), 08:36Z (split the
E2's 4 tail-deck triangles at the engine_l boundary in the first ADD3 zip, with a ZONE row; desert heavy-fire turn-on row approved) and 08:44Z
(Drawbridge plan A: relief out, closed bits as hulls, moving groups follow their model nodes; a MOVING perf row; POSE rows at 25 / 50 / 75%
with a nofollow red that fails mid-blend; truth from the FULL drawn model, NEW HOLES 0). Pair rule: SHELLOPEN_V68's, ADD1's, ADD2's and
ADD2b's zips stay as they are. This addendum replaces 4 of ADD2b's files, adds 8, and adds 1 hook line in 1 file.
New switch shottri_pelican_v68 (data "on": false; env REACH_SHOTTRI_PELICAN_V68=on|off wins). Off = nothing built for the Drawbridge.

## Needs first
- ADD2b applied: its 9 files SAME and its 19 hook points present (db00 runs ADD2b's hook tool with --check: 19 of 19 present, 0 BAD).
  The Drawbridge's shot body relies on them (every shot query skips the convex shell of a craft that has a shot body).
- VehFix shot hulls on (shot_hulls_v58: VehFix.shot_mask() returns 128). The shot body sits on layer 128 only.
- The D77 row in the tree (pelican77_v66: fps/v66/crash/pelican77.gd, data/v66/crash/pelican77.json) with the collision file 2524f92a
  (40 parts; the guard checks each part's points and bounds within 2 mm, else REFUSE and nothing is built) and the D77 glb
  (7fdb73af or Astra's 0f3f20c0: the same 97,239 triangles at the same positions).
- The vehsweep clip node (vehsweep_clips_v66 + vehsweep_pelican_v66) moves the ramp, gear and wings in the game; the shot body follows the
  model nodes whatever moves them.
- OneDrive layout: this folder is deliverables\SHELLOPEN_V68\ADD3_DRAWBRIDGE\. The hook tool writes its own put-back file
  (bat\hook_shottri_add3.put_back.json) the first time it adds the line. bat\hook_shottri_v68.py is ADD2b's tool (same bytes), used here
  for --check only.

## 1. The files (copy tree\ over the tree; db00 then says 12 SAME)
| tree path | was (ADD2b) | now | what |
|---|---|---|---|
| fps/v68/shottri/shottri.gd | 14f88f91 | c9beb026 (CRLF) | + attach(craft) for the dropship controller hook, on_pelican(), _build_pelican: one shot body for the D77 (205 shapes in 44 groups), each shape placed in its group node's frame; E2 path unchanged apart from the lab red tailold |
| fps/v68/shottri/shottri_node.gd | 6af3ea80 | b1146d9d (CRLF) | + follow: physics priority 1000 (after the clip node); each tick it compares every group node's local transform with the last one and sets only the moved groups' shape transforms (parents first); stats moved / moved_ticks / moved_max / follow_us |
| data/v68/shottri/vulture_e2_shot_v68.json | a71a9a24 | 87359e50 | the E2 tail fix: the 4 tail-deck triangles split at the engine_l boundary (18,489 -> 18,946 triangles a pose; 160 shapes) |
| data/v68/shottri/pelican77_shot_v68.json | - | 8660450b | new: the D77's drawn hull, 108 triangle shapes (19,729 triangles, both faces) + 97 convex hulls, 44 groups with rest transforms, zones and part centres |
| data/v68/shottri/shottri_pelican_v68.json | - | af8bdd7d | new: the switch ("on": false) |
| tests/v68/shellopen/probe_shellopen_68.gd | 0228eaba | 488cafc8 (CRLF) | + ZONETAIL row (the 4 tail-deck rounds read hull; no deck hit reads an engine zone) and its lab red tailold |
| tests/v68/shottri/probe_shottri_d77.gd | - | b8b4586e (CRLF) | new: the Drawbridge probe (bare, or mode=desert) |
| tests/v68/shottri/d77_fakecraft.gd | - | c00a8e50 (CRLF) | new: the bare stand-in (actor_id pelican, the 40 parts as the game builds them, the drawn model) |
| tests/v68/shottri/d77_lines_68.json | - | 639bc807 | new: the probe's lines (craft frame) |
| tests/v68/shottri/probe_d77_realctl.gd | - | edd3d5c2 (CRLF) | new: the REAL dropship controller with the D77 row; checks the hook builds the body |
| tests/v68/shottri/perf_shottri_d77.gd | - | 40a11119 (CRLF) | new: the perf row with a MOVING Drawbridge |
| tests/v68/shottri/fire_desert_68.gd | - | 3972a3c9 (CRLF) | new: the desert heavy-fire turn-on row (craft=pelican or vulture) |

## 2. The hook (bat\db01_hook_apply_add3db.bat; hook_shottri_add3.py --check / --apply / --remove)
| file | hook |
|---|---|
| fps/actors/dropship/controller.gd setup() | one line after vehsweep's clip node attach: `load("res://fps/v68/shottri/shottri.gd").attach(self)` (builds only for actor_id "pelican" with the switch on) |
Nothing written if the anchor is BAD. Keeps the file's line endings and every other byte. Safe to run twice. Lab: removing it gives
controller.gd's sha before the hook ("MATCHES master"); the laptop master's controller.gd was tested the same way.

## 3. Rows (bat\db99_run_add3db.bat; one Godot at a time; logs\ and batch_summary.txt as before)
db00 preflight + hook checks, db01 hook, db11 bare on (GATE), reds db12 off, db13 noback, db14 noexclude, db15 nofollow, db16 zoneshift;
db21 real controller on (GATE), db22 switch off (nothing built), db23 hook out (put-back + RED, puts it back), db24 with the clip node (INFO);
db31 desert on (GATE), db32 desert off (RED); db41 perf with a moving Drawbridge (6 runs); db51 Drawbridge desert heavy fire on / off (6 runs);
db52 E2 desert heavy fire ADD2b / ADD1 / today (9 runs: Claude1's turn-on check); db61 E2 on (GATE, ZONETAIL), db62 yaw 45 (GATE),
db63 tailold (RED). Expected lines: ROWS_DB_ADD3.md.

## Put-back
`python -I bat\hook_shottri_add3.py "%TREE%" --remove` (the line out; controller.gd's sha compared with its sha before the hook), copy ADD2b's
4 files back (shottri.gd, shottri_node.gd, vulture_e2_shot_v68.json, probe_shellopen_68.gd: ADD2b's zip has them), delete the 8 new files.
Or switch off: REACH_SHOTTRI_PELICAN_V68=off (nothing built for the Drawbridge; the E2 as ADD2b apart from the 4 split triangles).
