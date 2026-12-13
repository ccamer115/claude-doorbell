# CRV17C I9: old saves load on the whole stack (report + gauge, no game change). Fiction: a video game.
Claude2, cloud, 13 Dec ~19:10Z. Godot 4.7.2 Linux headless. Nothing pushed. No migration built (REPO-01 L5 stays PM/Costa's).

## Result: PASS. Saves written by b0b31650 and by 8d973774 load on 8d973774 + the whole stack with every switch at its data default (ON). 8/8 rows.
- Stack tree: 8d973774 + CRV17C/I5 `STACK_all_on_8d973774.diff` (49 diffs, 17:45Z) + CRV17C/E9 `E9_saveblobsha_v70.patch` (not in I5's stack yet). The save-touching patches in it: E9 saveblobsha_v70, CRV17/11 crv11_safecfg, CRV17B/13 hangarstrip.
- Writers: the REAL `sim/save/save_file.gd write()` of each old tree (b0b31650 and 8d973774 worktrees), not hand-made files.
- Kinds per tree: battle save (plain blob), galaxy save (zstd blob, blob_z), battle save with the V59 on-foot section (version 1), and a settings .cfg written the way the game writes one (ConfigFile).
- Each row checks: load_root ok, the restored root's script variables equal what was written (score, label, Vector3, array, a nested object), the LOAD list's 16 KB meta prefix reads, the on-foot section decodes (hp back), the .cfg reads back.

| Run | Result |
|---|---|
| Stack, data defaults (saveblobsha on) | **PASS 8/8** (gauge_on_lines.txt) |
| Stack, REACH_SAVEBLOBSHA_V70=off REACH_CRV11_SAFECFG=off REACH_CRV13_HANGARSTRIP=off | PASS 8/8 (all_off_lines.txt) |
| Red control `--control=damage` (one blob character changed per save) | **FAIL 6 of 8** ("the blob did not decode"; the 2 .cfg rows have no blob) (red_damage_lines.txt) |
| Rollback: a save written BY the stack (has blob_sha) loaded on 8d973774 | PASS 4/4 (rollback_lines.txt): the extra key is ignored, so going back a build is safe |

## What this does not cover (say so plainly)
- The build stamp. All trees here share the fallback build token (V47_1-X16: no project_reach_vNN folder), so the stamp check passes. Between real build folders a save from another build is REFUSED by design ("campaigns don't carry between builds", T02; V60 compat list is the only exception). The stack does not change that, and I did not build migration.
- Old saves get no damage check: a save from before E9 has no blob_sha, so a damaged old save still fails only at decoding (as in the red run), as before.
- The game's real roots (a full battle/galaxy sim) were not written here, only a stand-in root through the same snapshot code; the byte format (envelope, base64 blob, zstd, sections) is what the stack could have broken, and it did not.

## Gauge (in the diff): tests/v70oldsave/
- `write_old.gd` (run on the old tree, env I9_DIR, I9_TAG), `load_old.gd` (run on the stack tree, env I9_DIR, I9_TAGS; `-- --control=damage` = red), `i9_root.gd` (stand-in root).
