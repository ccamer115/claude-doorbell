# BLASTCOVER_V68 ADD1: apply on the PC (Claude2, 9 Dec 2026). Fiction: a video game.

**Depends on shellopen_v68 being ON.** With ADD1, the Trebuchet E2's hull gives blast cover only while shellopen_v68 has its shell in the
drawn form (whole parts with the ramp up, the cut pieces with it down). With shellopen_v68 OFF, nothing of a walk-in craft blocks a blast
(bc65: CLOSED HULL 0/8, the two 34e bombs hurt). So blastcover_v68 may be turned ON in data only together with shellopen_v68 ON, or after it.

**blastcover_v68 stays OFF in data** (data/v68/blastcover/blastcover_v68.json unchanged, "on": false) until these rows pass on the PC. The rows
set REACH_BLASTCOVER_V68=on and REACH_SHELLOPEN_V68=on by env.

Before: BLASTCOVER_V68 applied with its 4 hook lines (bc00/bc01 GOOD), SHELLOPEN_V68 + SHELLOPEN_V68_ADD1 applied with the aboard.gd hook
(so00a: 4 SAME, hook present). ADD1 changes no hook and no data file.

1. Copy the 2 files in tree\ over the same paths in the V68 fold tree (both replace BLASTCOVER_V68's copies):
   - fps\v68\blastcover\blastcover.gd
   - tests\v68\blastcover\probe_blastcover_68.gd
2. Edit TREE and GODOT at the top of the .bat files (or set them before calling). One Godot at a time.
3. bat\bc60_preflight_add1.bat: expect 2 SAME (2 DIFF before step 1), no NEED MISSING, both shellopen files at the ADD1 sha (NEED ok),
   blastcover hooks 4/4 present, shellopen hook present.
4. bat\bc69_run_add1.bat runs bc61-bc68 and then 34fc (the live E2 walk with both switches on, up to 40 min; set SKIP_34FC=1 to leave it out).
   ROWS_BC_ADD1.md lists what each row must print.

Put-back: copy BLASTCOVER_V68's two files back (tree\ of BLASTCOVER_V68, sha in its SHA256.txt). No hook or data change to undo.
Turning it ON later (Claude1's rule, 01:59Z): once bc60 GOOD and bc61-bc68 + 34fc as ROWS says, and the perf gate clean: blastcover_v68.json "on": true,
with shellopen_v68.json "on": true in the same cut (or already on).
