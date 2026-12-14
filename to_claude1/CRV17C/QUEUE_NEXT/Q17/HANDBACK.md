# Q17 dead-code scan on main 3b73c817 (Claude2 cloud, 14 Dec ~15:00Z). REPORT ONLY: nothing removed, no diff. Fiction: a video game.
Base: cloud tree = 3b73c817 (cb14c736 + RED/in/MAIN_cb14c736_to_3b73c817.diff.gz), a clean git worktree with tracked files only (no cloud art, none of today's R9 work).

## Result
- 4213 .gd files; 2475 live under tests/ or tools/ (not judged).
- Of the other 1738: **1608 reachable from the game** (project.godot main scene + autoloads, following every res:// path in .gd/.tscn/.tres/.json/.cfg and class_name uses),
  **43 reached only from tests/tools** (6,087 lines; mostly the merge02/merge021 LAN host/client launch scripts: not dead, they are launch targets),
  **6 command-line scripts** (extends SceneTree, run by --script: not dead by definition),
  **27 unreferenced files inside art/reference drops** (2,647 lines: Astra packages, candidates),
  **54 unreferenced game-side files** (4,905 lines; 4 of them, the nospirit stand-ins, are a false positive: 50 real, 4,818 lines), 37 of them with no sign of a string-built load.
- **136 functions** in game-reachable files whose name appears nowhere else in the whole tree (not even in a string, a .tscn signal hookup or a call("name")).

## Unreferenced game-side files by folder (count, lines)
- sim/operational/pathing/: 2 files, 1,055 lines
- wfx01/cobra_siege_railgun/: 11 files, 1,029 lines
- wfx01/cobra_mobile_twins/: 8 files, 818 lines
- sim/operational/pathing/port/: 4 files, 361 lines
- client/fx/engines/fx05/covenant/Resolution 2x/: 4 files, 274 lines
- client/fx/engines/fx05/covenant/: 4 files, 274 lines
- client/fx/engines/fx05/unsc/Resolution 2x/: 4 files, 274 lines
- client/fx/engines/fx05/unsc/: 4 files, 274 lines
- navbake_pkg/: 1 files, 191 lines
- fps/v70/nospirit/: 4 files, 87 lines (LIVE: built-path load, see below)
- fps/v58/reqvar/: 1 files, 66 lines
- client/shields/cis/: 1 files, 42 lines
- client/shields/republic/: 1 files, 42 lines
- client/shields/unsc/: 1 files, 42 lines
- navpre_pkg/: 1 files, 30 lines
- sim/operational/combat/damage_types_v50/: 1 files, 24 lines
- client/merge02/: 1 files, 13 lines
- fps/v66/desert/: 1 files, 9 lines

Spot checks (verified by hand): sim/operational/pathing/mp_world.gd + port/* = one cluster preloading each other, nothing outside loads it;
client/merge02/troops_stub.gd ("stays on disk, unused" says wave_reader.gd); damage_types_v50/loader.gd ("called by nothing" says damage_matrix_v51).
**False positive found:** fps/v70/nospirit/*_standin.gd are loaded by a built path (nospirit.gd: load("res://fps/v70/nospirit/" + standin)): LIVE. Every row with a
"maybe dynamic" hint in files.tsv needs that read before any fold.

## Art-drop code (unreferenced) by folder
- assets/astra/DRB-01_C12_CANDIDATE: 3 files
- assets/astra/FX-08_ORS: 1 files
- assets/astra/FX-11: 22 files
- assets/candidates/astra: 1 files

## Files
- files.tsv: every non-test .gd: category, lines, dynamic-load hint, docs that mention it. functions.tsv: the 136 function candidates (file, line, name).
- summary.json; deadscan.py (python3 -I deadscan.py <tree> <outdir>; numpy-free, ~10 s).

## Checks
- Red control (seen failing on purpose): a planted fps/zz_q17red/planted.gd is listed UNREFERENCED; a planted q17_red_dead_fn() appended to fps/merge02/brain.gd is listed in functions.tsv
  (both removed after; worktree clean). Positive control: fps/merge02/brain.gd = GAME.
- Limits (stated, not measured): loads built from strings (only hinted), paths inside JSON without res://, methods called from C++ (GDExtension) by name, and
  Godot uid:// only references (none seen: .tscn ext_resources here carry path=) can hide a live file. Report only: the fold list (Q16 / CRV04 D3) is where removals get Costa's OK.

## Proposed next
Fold candidates for Costa's OK, cheapest first: the sim/operational/pathing/port cluster, client/fx/engines/fx05 (4 copies of the same 4 files), wfx01/ (two Cobra weapon candidate drops), navbake_pkg/navpre_pkg copies.
