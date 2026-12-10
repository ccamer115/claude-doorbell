# PC rows: amalair_v68 v2 (cloud thread "Fix the Amalgam anti-air gauge", 10 Dec 2026). Fiction: a video game.
Package: claude-doorbell branch claude/project-thread-2iofcm, patches/pm/amalair_v68_v2/ (also /mnt/project-files/amalair-v68/amalair_v68_v2/).
Logic-only gauge: already green on the Linux runner (see APPLY.md table). The PC rows confirm on the real tree, then unblock the AIBUDGET and the engdmg2 v2.5 fly-over.
Quiet PC, watchdog 600 s a row (HUNG past it).

0. If v1 is still applied in the test tree: `python -I <v1>\tools\patch_amalair_v68.py <src> --revert`
1. `python -I tools\patch_amalair_v68.py <src> --check`   -> every anchor once (15 hooks, 5 files)
2. `python -I tools\patch_amalair_v68.py <src>`
3. godot import pass (no new .gdextension; nothing to add to extension_list.cfg)
4. Rows (`godot --headless --fixed-fps 60 --path <src> -s res://tests/v68amalair/amalair.gd -- <args>`), last line `AMAL: PASS|FAIL`:
| row | args | want |
|---|---|---|
| AA2_on | (none) | PASS, all 6 gates; "fixture hold order: ok"; fixture dead 0 of 4 |
| AA2_off | --control=off | FAIL: SEE, HIT, LEAD, NPC |
| AA2_nosight | --control=nosight | FAIL: SEE, HIT, LEAD, NPC |
| AA2_nolead | --control=nolead | FAIL: LEAD only (cloud 0.92 m) |
| AA2_chase | --control=chase | FAIL: HOLD only (cloud 14.8 m) |
5. Then the owed rows, unchanged from v1 APPLY.md: --core with the switch OFF = before, AIBUDGET n=200 + one craft on vs off with V66final control, real-input fly-over.
Do NOT run under V68_PLAY.bat env: survival parks every craft invisible and the gauge finds 0 craft (row env only, as the 9 Dec PC run did).
