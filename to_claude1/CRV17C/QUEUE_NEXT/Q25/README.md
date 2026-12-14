# Q25 lint pass on PC main 3b73c817 + the 5 Q8 diffs stacked (cloud, 13:30Z 14 Dec). Fiction: a video game.

## Hand-back line
Q25: **DONE.** Every tracked GDScript (main 3b73c817 + Q8 01-05) was compiled headless with the cache bypassed: **4,215 scripts, 0 parse errors in game code.** 2 real parse errors fixed (test/tool code, no switch needed), 2 stale tools and 2 cloud-only failures reported. Warnings: Godot prints no per-script warnings in a headless load (3 engine lines at exit, leak notices, not script warnings).

## Results
| file | failure | verdict |
|---|---|---|
| tests/v66desert/rim_drives.gd:369-370 | "Cannot infer the type of x / z" (untyped f in the sum) | **FIXED** (var x: float =), compiles |
| tools/v59/check2_NPCDOORS/rays.gd:194, 211 | "Cannot infer the type of space / h" | **FIXED** (typed), compiles |
| tests/v68/crushcover/lab_crushcover.gd | preloads fps/v68/shellopen/shellopen.gd, which is not on main (SHELLOPEN lane went to Claude 1) | STALE test, not loaded by anything. Left as is (no deletion). Claude 1: fix the path or drop it with SHELLOPEN |
| tools/v66fw/diag_strip.gd | preloads res://logs/cf3/samp.gd (a scratch log folder, gitignored) | STALE one-off tool, not loaded by anything. Left as is |
| wfx01/grizzly_cannons/textures.gd, wfx01/scorpion_cannon/textures.gd | atlas0.png missing in the cloud tree (pngs are not in the tracked zip) | CLOUD ARTIFACT. PC owed: lint.sh on the PC tree should show 0 here |
| assets/astra/FX-11/.../reference/*.gd (20 files) | preloads res://client/fx/fx11/* (absent) | NOT PROJECT CODE: inside a .gdignore folder, Godot never loads them. lint.gd now skips .gdignore folders |
No game script failed to compile. First pass (before skips and fixes): 4,238 files, 26 failed (lint_first_pass.txt).

## Gauge + red
- tests/v70lint/lint.sh: lints every git-tracked .gd. ON (this tree): LINT 4215 files, 4 failed (the 4 left above, 2 of them cloud-only).
- Red: lint.sh red (a deliberate syntax error, red_bad.gd.txt copied to .gd only for the run) -> LINT 1 files, 1 failed. Bites.

## Files
- q25_lint_on_main_3b73c817.diff: the 2 fixes + tests/v70lint (lint.gd, lint.sh, red_bad.gd.txt). Applies on 3b73c817 alone and on the Q8 stack. No switch, no PLAY_SAFE line (test/tool code only).
- lint_final.txt, lint_first_pass.txt.

## PC owed
Run tests/v70lint/lint.sh on the PC tree (expect 2 failed: the 2 stale tools).
