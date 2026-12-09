# APPLY SHELLOPEN_V68 ADD3 BOMBARD = SHOTTRI_LONGSWORD_V68 (PC V68 fold tree, on top of ADD3 DRAWBRIDGE)
Claude2, 9 Dec 2026. Fiction: a video game. Claude1 08:35Z (ADD3 list: Drawbridge, then Bombard, then Lich; one zip and one switch per craft),
08:44Z (a MOVING perf row; POSE rows at 25 / 50 / 75% with a nofollow red that fails mid-blend; truth from the FULL drawn model, NEW HOLES 0;
report the relief dropped) and 10:13Z (keep full hulls, decide from the PC fire rows; "Bombard, then Lich: go"). Pair rule: SHELLOPEN_V68's,
ADD1's, ADD2's, ADD2b's and ADD3 DRAWBRIDGE's zips stay as they are. This addendum replaces 1 file (shottri.gd), adds 6, and adds NO hook.
New switch shottri_longsword_v68 (data "on": false; env REACH_SHOTTRI_LONGSWORD_V68=on|off wins). Off = nothing built for the Bombard.

## Needs first
- ADD3 DRAWBRIDGE applied (its 12 tree files SAME; bm00 checks the ones this package uses): shottri_node.gd's follow mode moves the
  Bombard's ramp and bay-door shapes; tests/v68/shottri/d77_fakecraft.gd is the bare stand-in here too (it takes the craft's actor id);
  bat\run_row.ps1 is ADD2b's runner (same bytes).
- ADD2b's 19 hook points (every shot query skips the convex shell of a craft that has a shot body; bm00 runs ADD2b's tool with --check).
- ADD2's set-up line in fps/v66/craftw1/aboard.gd setup(): `load("res://fps/v68/shellopen/shellopen.gd").ensure(c)`. shellopen.gd's ensure()
  calls shottri.gd ensure() for every craftw1 craft; this package teaches ensure() the Longsword (its own switch). No new hook line.
- VehFix shot hulls on (shot_hulls_v58: VehFix.shot_mask() returns 128). The shot body sits on layer 128 only.
- The craftw1 Longsword package (craftw1_v66 on): collision assets/v66/craftw1/longsword-collision.json 3d666ac2 (19 hitbox parts; the guard
  checks each part's points and bounds within 2 mm, else REFUSE and nothing is built), model
  assets/official/UNSC/craft/wave1_fable_2026-11-26/longsword/Longsword.glb 420c11c0 (the drawn hull came from it), tscn
  assets/v66/craftw1/longsword_fps.tscn; data/v66/vulghost/vulghost.json values.longsword_strip (the probe leaves the 2 ghost-quad
  triangles out of its truth, as vulmodel.gd strips them in the game with lsstrip_v66 on; the shot data leaves them out too).
- OneDrive layout: this folder is deliverables\SHELLOPEN_V68\ADD3_BOMBARD\. bat\hook_shottri_v68.py is ADD2b's tool (same bytes), --check only.

## 1. The files (copy tree\ over the tree; bm00 then says 7 SAME)
| tree path | was (ADD3 DRAWBRIDGE) | now | what |
|---|---|---|---|
| fps/v68/shottri/shottri.gd | c9beb026 | c8d98c76 (CRLF) | + W1 table (longsword: its data, collision, switch, 19 parts); ensure() builds a craftw1 craft's body by its own switch (shottri_v68 still decides the E2); on_cfg() / on_craft(); the Drawbridge's builder made generic (_build_follow: the same code for the D77 and the Longsword). D77 and E2 paths unchanged (cloud regression rows b16 / b17 PASS as before) |
| data/v68/shottri/longsword_shot_v68.json | - | c927aaca | new: the Longsword's drawn hull: 23 triangle shapes (16,269 triangles, both faces) + 173 convex hulls, 4 groups (model root, RAMP, BAY_DOOR_L, BAY_DOOR_R) with rest transforms, zones and part centres |
| data/v68/shottri/shottri_longsword_v68.json | - | 0a3728e8 | new: the switch ("on": false) |
| tests/v68/shottri/probe_shottri_w1.gd | - | fae7ed11 (CRLF) | new: the craftw1 probe (craft=longsword; bare, or mode=desert = the real game) |
| tests/v68/shottri/w1_longsword_lines_68.json | - | 9d67949f | new: the probe's lines (craft frame) |
| tests/v68/shottri/probe_w1_realctl.gd | - | aee0ca53 (CRLF) | new: the REAL dropship controller with the game's Longsword row; its aboard set-up builds the body |
| tests/v68/shottri/perf_shottri_w1.gd | - | b7736d7b (CRLF) | new: the perf row with a MOVING Longsword |

## 2. Rows (bat\bm99_run_add3bm.bat; one Godot at a time; logs\ and batch_summary.txt as before)
bm00 preflight; bm11 bare on (GATE), reds bm12 off, bm13 noback, bm14 noexclude, bm15 nofollow, bm16 zoneshift; bm21 real controller on
(GATE), bm22 switch off (nothing built), bm23 switch off but want built (RED); bm31 desert on (GATE, the real parked Longsword), bm32 desert
off (RED); bm41 perf with a moving Longsword (6 runs); bm51 Longsword desert heavy fire on / off (6 runs: the turn-on check). Expected
lines: ROWS_BM_ADD3.md. About 4 min bare + 1 min perf + 2 desert probe loads + 6 fire runs (about 25 min).

## Put-back
Copy ADD3 DRAWBRIDGE's shottri.gd back (its zip has it, c9beb026) and delete the 6 new files. Or switch off:
REACH_SHOTTRI_LONGSWORD_V68=off (nothing built for the Bombard; the D77 and the E2 as ADD3 DRAWBRIDGE).
