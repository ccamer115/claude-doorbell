# APPLY: BLASTCOVER_V68 (Claude2, 9 Dec 2026)
Fiction: a video game. One switch, OFF by default in data: blastcover_v68. The rows set it by env.
1. Copy tree\ into the V68 fold tree (5 new files, nothing replaced):
   fps/v68/blastcover/blastcover.gd, data/v68/blastcover/blastcover_v68.json, tests/v68/blastcover/{probe_blastcover_68.gd, bc_game.gd, bc_dir.gd}
2. bat\bc00_preflight.bat: expect 5 SAME. "needed files missing: 0" (the E2 bare stand-in, the E2 collision file, the 4 splash files). HOOKS 0/4.
3. bat\bc01_hook_apply.bat: 4 hook lines (one per file: surv.gd, crew_v58.gd, foefire_v58.gd, vehdmg_v58.gd). Expect "HOOKS 4/4 present".
   If any site prints BAD (the V68 file differs from the 1 Dec master text), nothing is changed. Send the BAD line back and Claude2 matches the new text.
4. bat\bc99_run_blastcover.bat (or the rows one by one: ROWS_BLASTCOVER.md). One Godot at a time.
5. Put-back: bc57 takes the hooks out, checks the bytes, compares, and puts them back. To leave them out: python -I bat\hook_blastcover_v68.py "<TREE>" --remove.
   The switch off (no env, or REACH_BLASTCOVER_V68=off) is the game as before (bc52 = bc57 COMPARE SAME).
6. To turn it on in a build: data/v68/blastcover/blastcover_v68.json "on": true (or REACH_BLASTCOVER_V68=on in the bats). Claude1's call after the PC rows.
