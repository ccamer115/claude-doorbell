# FARSHELL_V68 PC rows (10 Dec 2026). Apply firesnd_v68 first, then tools\patch_farshell_v68.py --check / --apply.
All rows: probe res://tests/v68firesnd/probe_firesnd.gd, headless, PLAY.bat REACH_* env + REACH_FIRESND_V68=on, watchdog 8 min each, pass line "FSPROBE: PASS|FAIL".
| Row | Extra env | Want |
|---|---|---|
| fw_wraith_on | REACH_FARSHELL_V68=on FS_MODE=far FS_VEH=wraith | PASS |
| fw_wraith_off_red | REACH_FARSHELL_V68=off FS_MODE=far FS_VEH=wraith | FAIL (PKG, BOOM, NEWFX) |
| fw_revenant_on / _off_red | same, FS_VEH=revenant | PASS / FAIL |
| fw_scorpion_on / _off_red | same, FS_VEH=scorpion | PASS / FAIL |
| fw_grizzly_on / _off_red | same, FS_VEH=grizzly | PASS / FAIL |
| fs_level_farshell_on | REACH_FARSHELL_V68=on FS_VEH=scorpion,grizzly,wraith,revenant,elephant,rhino FS_WATCHDOG_S=1500 (limit 26 min) | PASS (firesnd level checks unchanged) |
Cloud 10 Dec: the 8 far rows all OK (results-2026-12-10/). Level row: Scorpion + Wraith all PASS, then the cloud row hit its time limit (shared machine); finish it on the PC.
Then: Costa flight check with REACH_FARSHELL_V68=on: a Wraith lob 300+ m out of base should boom like a near one and burst with the package explosion, not the older V64 one.
