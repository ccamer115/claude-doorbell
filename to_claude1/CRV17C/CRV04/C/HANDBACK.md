---
id: CRV04_C SAVES
from: Claude2
status: DONE
finished_utc: 2026-12-14 12:15Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Saves survive a crash and an update: 4 switches ON + a crash-at-every-step test (area 12 Save safety)

Base: PC main 3b73c817 (cb14c736 + RED/in/MAIN_cb14c736_to_3b73c817.diff). CRV-03 quick win 4 (settingsmerge_v70) is landed and ON there (data/v70/settingsmerge.json), checked first.
Diff: CRV04_C_SAVES_on_main_3b73c817.diff (14 files, every one belongs to these switches; `grep '^diff --git'` checked, no strays). PLAY_SAFE: PLAY_SAFE_lines.txt.

## Cited line table (reviewers read G19 da2ae5e8; read at main 3b73c817 first)
| # | Reviewer, file:line | What it said | At main before | Now |
|---|---|---|---|---|
| 1 | Gemini area 12, fps/systems/safe_cfg.gd:9-22 | .cfg lacks migration | no version, no upgrade | cfgmigrate_v70: [meta] cfg_version stamped on every SafeCfg write; STEPS table (v0 -> v1 = stamp); a file stamped by a NEWER build is never overwritten (ERR_FILE_NO_PERMISSION, warning once, read_only()) |
| 2 | Gemini, fps/v70/heldtoken/heldtoken.gd:44-46 (+ builder map files) | written in place | still in place (also fps/builder/map.gd save:307 and save_prefab:504) | heldatomic_v70: all three go through new safe_cfg.save_text (tmp + rename) |
| 3 | Astra area 12, fps/v70/saveblobsha/saveblobsha.gd:44 | missing check sum passes silently | still silent | shastamp_v70: loads, warns once ("SAVE no check sum ..."), and save_file.gd now stamps blob_sha when saveblobsha OR shastamp is on, so it can't stay missing. Damaged blob with a sum still refused |
| 4 | Astra, fps/v59/onesave/payload.gd:96 | refuses an older on-foot version | still refused | payloadmig_v70: older version goes through payload.gd MIGRATE steps; newer still refused. HONEST NOTE: payload has been version 1 since V59 (data/v59/onesave.json), so no real older section exists; G19 saves are v1 and load either way. The table is empty; the gauge proves the path with a test step |
| 5 | Astra, "interrupted replacement remain unverified" | no test | no test | tests/v70savesafe C5: kill at half .tmp / whole .tmp before rename / after rename, for a ConfigFile and a text file: next read is always a whole good file |

## Checks run (cloud Godot 4.7.2 headless, MEASURED; logs/)
- tests/v70savesafe/g_savesafe.gd ON: 16/16 PASS (C1-OLD, C1-FUTURE, C2-WIRED, C2-KILL x2, C2-WRITE x2, C3-OLD, C3-STAMP, C3-DAMAGE, C4-CURRENT, C4-OLDER, C4-NEWER, C5 x3).
- Reds, each seen failing: REACH_CFGMIGRATE_V70=off FAIL C1-OLD (cfg_version 0) + C1-FUTURE (newer file overwritten); REACH_HELDATOMIC_V70=off FAIL C2-KILL token (8 of 16 bytes) + map (1713 of 2725 bytes) + C5 text; REACH_SHASTAMP_V70=off FAIL C3-OLD (no note) + C3-STAMP; REACH_PAYLOADMIG_V70=off FAIL C4-OLDER (refused); --red=c5 (old in-place cfg write) FAIL C5-tmp_half (torn file, load error 43).
- Older gauges still green on the change: v69review/safe_cfg_unit RVSAFECFG PASS, crv17/g11_safecfg G11 PASS, v70saveblobsha PASS (its red still FAILS DAMAGE/SILENT; GOOD line now expects stamp_on(), since shastamp also stamps), v70heldtoken 6/6 PASS, v70settingsmerge SM-1..4 PASS.
- Golden: all 6 dumps byte-identical with the 4 switches ON vs all OFF (cloud). Versus the PC golden the cloud gives the known picture (damage_table + wave_schedule PASS; hit_table/soldier_trace differ only by cloud placeholder models; boot_world/flight_tape NOTRUN for missing Pelican art). PC 6/6 owed.
- Code review (self, on the bundle): no frame cost (settings writes are rare; one extra small file read per write). quotes.gd skips the new [meta] section (it iterated every section as a faction); vehicle_tuning reads by id, unaffected. Off paths are the old code.

## Ready to fold in on the PC? 
git apply CRV04_C_SAVES_on_main_3b73c817.diff on 3b73c817; add PLAY_SAFE_lines.txt to PLAY_SAFE.bat; run tests/v70savesafe/g_savesafe.gd ON + the 4 env reds; golden 6/6.

## Questions / blockers
None. Item 4 has no real older save to migrate today (see table).
