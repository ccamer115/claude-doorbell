# R2N tier 2: HANDBACK (cloud; PC main fec5a422 + tier 1 0a494fbe). Fiction: a video game.
Started 15:04Z and finished 15:19Z on 14 Dec 2026 (times from `date -u`). Machine: cloud. Nothing was pushed. The coordinator sends this to the PC to land.

**Verdict: PARTIAL.** The diff is built and verified. But Costa's OK assumed "38 dead call sites", and only 13 of them are dead. The other 25 still have a reachable branch, so I kept them; see section 3. SAMEHANGAR cannot be re-aimed in place (section 4).

## 0. Inputs and the base (measured)
- Tier 1 diff `../r2n_spirit_fold_on_main_fec5a422.diff`: sha256 `0a494fbedec796f8a603abe4b8ea6abd78deadf4e8874dd3c42a536007ca3359`. The prefix 0a494fbe is verified.
- Tree: `cp -a /root/w/fec /root/w/r2n2` (after fec.IMPORTED existed). Tier 1 went in with `git apply` and is commit 95a9ff7e. Tier 2 is commit a76a17a6 (local only). I ran `--import` before and after the change, and both came back rc 0.
- Diff: `r2n_tier2_on_tier1_fec5a422.diff`, sha256 `e8689321cae705955cbc6044076b3306ba65c5dced2a98b43dd8e791761ae706`, 23 files, made with `git diff --binary`. `git apply --check` is clean on 95a9ff7e and also on fec5a422 + the tier 1 diff. Most of its 253 KB is the deleted .bak.
- `grep '^diff --git'` lists 23 paths. All of them are tier-2 files: no assets, no official manifests, no .uid files.

## 1. Deleted: the 7 scripts with no runner (each one is in Costa's OK; tests/v70r2n/fold_probe.gd stays)
I checked each path by grepping every tracked file outside docs/, .txt CI rows included. Nothing runs any of them.
| file | why it can go | newer / what covers it |
|---|---|---|
| tests/operational/test_old_model.gd.allv67.bak | A V67 backup copy of OLDMODEL, never run. Only tools/v70/backups/backups_list.tsv row 76 names it, and that is the V70 backup survey, which proposed archiving it. | tests/operational/test_old_model.gd (git keeps the history) |
| tests/v63/memory/run_rm.sh | A one-off V63 MEMORY REALMOVE arm runner that pins the old hangar (REACH_SOF_R7_V61=off). | The REALMOVE rows in ci/verify.sh and tests/v64/pathfix/run.sh p607 |
| tests/v65/flyfeel/run_fix1.sh | A V65 FLYFEEL fix-round-1 batch (Windows paths, REACH_MAPSPIRIT_V59=off on NOSTUCK). | The FLYFEEL rows in ci/verify.sh |
| tools/merge02/w1_run_all.sh | A MERGE-02 W1 batch. It pins REACH_SOF_CANON_M02=off for the OFF hashes. | tools/merge02/w1_run_wave.sh plus the hash rows |
| tools/v572_merge_gauges.sh | A V57_2 copy of tools/v57_merge_gauges.sh whose ALLOFF list turns sof_canon_m02 off. | tools/v57_merge_gauges.sh (kept; it still lists REACH_SOF_CANON_M02=off, which is now a no-op) |
| tools/v59/mapa/run_checks.sh | The V59 MAPA ON/OFF re-run helper. Its OFF arm is REACH_MAPSPIRIT_V59=off, which no longer exists. | The verify rows it copied |
| tools/v61/ma_core.sh | The V61 ENDGAME-PREP core run on a copy of the tree. | ci/verify.sh --core |

## 2. Removed: the dead call sites (13 of the 38 listed), game code
"Dead" means unreachable in every state after tier 1, the one builder pinned off included. The gauge checks each row.
| # | site | change |
|---|---|---|
| 5 | fps/merge02/nav.gd:182 | The `raw_on()` guard is gone. `hi = floor_y + 2.7` always (the same value as before). |
| 6 | fps/merge02/nav.gd:205 | `elif cs.shape is BoxShape3D and raw_on()` became `elif cs.shape is BoxShape3D`. |
| 12 | fps/v581/f8body/keep.gd:42 | `MapaV59.raw_on() and` is removed, and so is the unused MapaV59 preload. |
| 14 | fps/world/exterior.gd:48 | This line sits inside `if OneLoader.on():`, where R7Ext.on() is always true. Only `R7Ext.mouth_start(mouth)` is left. |
| 15 | fps/world/exterior.gd:57 | This line sits past the one builder's return, where R7Ext.on() is always false. Only the old start dict is left. |
| 16 | fps/world/exterior.gd:87 | `_hull_cuts()` was called only in the old-hull arm (one builder off), where mapa_on() is false, so it always returned []. I removed `_hull_cuts`, `_cut_shape`, the `cuts` parameter of add_hull_collision, the `MapfixBApply.cut_render(spirit)` call (it returned at once there too) and the MapfixBApply preload, 52+ lines in all. `hull_faces_cut` stays, always 0, because MAPSOLID prints it. |
| 21 | fps/v59/onebuilder/loader.gd:47 | `mapa_on()` is now `return on()`. |
| 22 | fps/v59/onebuilder/loader.gd:52 | `r7_on()` is now `return on()`. |
| 24 | fps/v59/onebuilder/loader.gd:66 | The MAPA document swap is removed: it had the same condition as the r7 early return just above it, so it never ran. |
| 25 | fps/v59/onebuilder/loader.gd:73 | The MAPFIX-B overlay is removed for the same reason, and so is the unused MapfixBLoader preload. |
| 20 | fps/v59/mapa/loader.gd:39 | Doc comment: the switch is folded. |
| 32 | fps/v61/r7/r7.gd:3 | Doc comment: R7.on() is always true. |
| 34 | sim/merge02/loader.gd:62 | Comment updated. Same file, line 37: `r7_on()` no longer reads the old `sof_r7_v61` gauge pin. Only the one builder's pin is read, the same as OneLoader.r7_on(). Before this, tests/sw2d_pins.gd old_hangar() could still turn the sim's r7 wave table off while the FPS stayed on r7, a mixed state that tier 1 created. |

## 3. Kept: 25 of the 38 are NOT dead (finding; a Costa call is needed before removing them)
- **22 sites ask `OneLoader.r7_on()` / `mapa_on()`**, or the r7 wrappers that return it. Tier 1 made both of them equal to `OneLoader.on()`, the **onebuilder_v59** switch, which R2N does not fold. Their OFF arm is the one-builder-OFF arm (V58_1's builders). It is still reachable: tests/sw2d_pins.gd builder(false) is used by the ONEBUILDER --control=off, SAMEHANGAR and SAMESCENES gauges.
- These arms are also not interchangeable with the ON arm. For example, exterior.gd:24's OFF arm builds the old hull, while R7Ext.spirit_node() returns null without the one builder. Taking the ON arm everywhere would break the onebuilder-OFF build.
- The 22 sites:
  - fps/v60/mapfix_b/apply.gd:41
  - fps/merge02/cfg.gd:45
  - fps/merge02/hangar_v572.gd:72
  - fps/merge02/director.gd:449
  - fps/v58/objective_v58.gd:34
  - fps/weapons/rifle.gd:165
  - fps/v58/mapspirit_v58.gd:116, 156, 159
  - fps/world/exterior.gd:24, 187
  - fps/systems/demo.gd:177
  - fps/v65/flyfeel/open_start.gd:65
  - fps/v59/onebuilder/loader.gd:61
  - fps/v59/onesave/payload.gd:184, 434
  - fps/v61/r7/exterior_r7.gd:14
  - fps/v61/r7/layout_r7.gd:11
  - fps/v61/r7/posts_r7.gd:39
  - fps/v61/r7/grid_r7.gd:18
  - sim/merge02/loader.gd:41, 65 (line 41 also keeps WAVER7's `__r7_wave_off` red control)
- The gauge's EQUIV checks prove that r7_on() and mapa_on() equal on() with the one builder on and with it pinned off.
- **The 3 SOFCANON sites in sim/operational/hull/loader.gd (934, 1087, 1115) are live.** `factor()` is the hook for every hull and returns 1.0 for any hull that is not the Spirit. `SofCanonM02.force(false)` (gauge SOFCANON) still reaches the OFF arm, and `control_half` is SOFCANON's red.
- To delete the 22, fold onebuilder_v59 (a possible "R2N tier 3"). That needs Costa's OK and the 3 gauges above re-aimed or retired.

## 4. The 20 CI/bat/Tests-page scripts
Measured: **no game code reads the REACH_SOF_R7_V61 or REACH_SOF_CANON_M02 environment variables.** The r7 loader's flag() has no env read. Before tier 1, the only reader of REACH_SOF_R7_V61=off was tests/sw2d_pins.gd check_hangar(), through `R7._cache` and `Merge.override`. So every `REACH_SOF_R7_V61=off` pin was either a no-op or that gauge pin.

| script | what I did |
|---|---|
| tests/operational/test_old_model.gd | Re-aimed. The 3 EXEMPT "why" texts (sof_canon_m02, mapspirit_v59, sof_r7_v61) no longer claim an off arm (`REACH_X=off`). The table logic is unchanged, and the rows stay because the data files keep the keys (OUTSIDE needs them). |
| tests/v58/test_vehfix.gd | Re-aimed. Removed the `check_hangar()` call (the old-hangar pin). |
| tests/v59/mapa/test_mapsolid.gd | Re-aimed. Removed the `check_hangar()` call. Its SETUP check `mapa_on()` stays. |
| tests/v64/pathfix/run.sh | Re-aimed. p607h no longer pins REACH_SOF_R7_V61=off. Nothing read that pin, so p607h was already p607's run. |
| tools/v63/determ/paths.sh | Re-aimed. Removed `export REACH_SOF_R7_V61=off` (a no-op). |
| tools/v59/alloff/switches.json | Re-aimed. Dropped the mapspirit_v59 row, so probe_alloff no longer expects an OFF that cannot happen. |
| tools/v61/alloff/switches.json | Re-aimed. Dropped the sof_r7_v61 row and its on() wrapper row. |
| tests/v58/test_fixcov.gd, tests/v58/test_mapspirit.gd | Unchanged. They only set REACH_MAPSPIRIT_LAYOUT_V58, a V58 switch that R2N does not fold. |
| tests/v58/test_mapspirit2.gd | Unchanged. It sets REACH_MAPSPIRIT_SYM_V58. Pre-existing, not R2N: sym was folded before R2N, so its O-FLAG check (`not sym_on()` with that env off) cannot pass. Owed by the PC or the Costa list. |
| tests/v61/r7/test_reachall7.gd, test_wave_r7.gd, tests/v61/test_gait_r7.gd, tests/v64/pathfix/test_legcut.gd, tools/v61/lightdoor/dooropen.gd, lightwalk_app.gd, tools/v61/squad/deck_walk.gd, tools/v62/sofpath/gatepath.gd | Unchanged. They set REACH_SOF_R7_V61=**on**, which is a harmless no-op and not an off arm. WAVER7's `--control=oldtable` (`__r7_wave_off`) is a red control and stays. These are the r7 ON checks, and they keep running untouched. |
| tests/v60/mapfix_b/test_bayopen.gd | Unchanged. It sets REACH_MAPSPIRIT_V59=on (a no-op) and calls cut_render directly, which still works with the one builder on. |
| tests/v59/l4b/test_samehangar.gd | **Not re-aimed (needs a Costa call: retire or rewrite).** Its whole check is "the one builder builds the same hangar as V58_1's builders". After tier 1 the one builder can only build r7, so WORLD, STAND, MOUTH and NAV must differ. Its ON-side counts (18 pads, 2 mouths) are old-map facts. The only r7 check left in it is REBUILD (the ON world built twice). I can't test a rewrite in the cloud (no r7 hull art). |

- **Also touched:** tests/sw2d_pins.gd, a script-only helper. `old_hangar()` and `check_hangar()` are now no-ops, and the unused R7 preload is removed. 17 gauge scripts still call `check_hangar()` (they still load), and tests/v61/test_gait.gd calls `old_hangar()`.
- **Left as no-ops, for the PC to tidy if wanted:**
  - REACH_MAPSPIRIT_V59=off on 27 ci/verify.sh lines (SAMEHANGAR, ONEESC59, FLIP59, NOSTUCK, ...).
  - REACH_SOF_R7_V61=off on 12 verify.sh lines, 4 in ci/v61_rows/squad.txt, 1 in ci/v61_rows/ship-a.txt (a comment) and 1 in ci/v63_rows/memory.txt.
  - verify.sh's `_SOF_PIN` family list (line 1331).
  - tools/v61/alloff/alloff.sh:109 and the alloff.env files.
  - tools/v57_merge_gauges.sh REACH_SOF_CANON_M02=off.
- **Tests page:** data/ui/tests_menu_v59.json has a row that says "old hangar (V60's map, REACH_SOF_R7_V61=off)". It now opens r7. I left it for Costa to decide (rename or retire), because it is a player-facing tool row.
- **Consequence of tier 1, made visible by tier 2:**
  - These families pin the old hangar through check_hangar: EXITDRIFT, SEATBAIL, SHOTHULLS, TAKEOFF59, MAPHOLES, WALKGRID59, MAPSOLID, SAMEHANGAR, COVERUSE, COVKIT, MAPSPIRIT2, KEREL, REQ*, ASTRA7, RUNGAIT, UNDERCRAFT, UNDERCLEAR, HULLBLOCK, REACHALL, plus the other check_hangar users (VEHFIX, FIXSEAT, VEHCREW, ROUND2, SHOTS, RIFLUSH65, FEELB2, KEREL-LEADERDOWN, GAIT).
  - Tier 1 already put their FPS side on r7. Before tier 2 their sim side could still be on the old table; now both sides run on r7.
  - Any of them that holds old-map coordinates will be red on the PC. Each needs re-aiming to r7's stands or retiring. This is a guess from their doc lines; I did not run them, because the cloud has no hull art.

## 5. Gauge and red (measured, cloud, Godot 4.7.2 headless)
New file: `tests/v70r2n/tier2_gauge.gd`. Logs are in `logs/`.
- **Green: `R2NT2: PASS (27 pass, 0 fail)`, rc 0.** It checks:
  - DEAD rows for 6 files.
  - RAWON: 1657 scripts under fps/, sim/ and client/; 0 call raw_on().
  - GONE rows for the 7 deleted scripts.
  - PINS rows for 6 files.
  - ALLOFF rows for the 2 tables.
  - EQUIV-ON and EQUIV-OFF.
  - SIMR7-PIN and SIMR7-ONEBUILDER.
  - FOLD: the 4 readers are true with REACH_MAPSPIRIT_V59=off.
- **Red 1, a real dead call site re-planted:** I put tier 1's nav.gd back in the tree. Result: `R2NT2: FAIL (25 pass, 2 fail)`, rc 1, with DEAD-fps/merge02/nav.gd and RAWON red.
- **Red 2, a deleted script restored:** I put tools/v61/ma_core.sh back. Result: `R2NT2: FAIL (26 pass, 1 fail)`, rc 1, with GONE-tools/v61/ma_core.sh red.
- **Built-in control `--control=plant`:** it re-plants the raw_on() guard into the scanned text. Result: `R2NT2 CONTROL plant: RED (expected) (2 fail)`.
- **Green again** after both files were restored: PASS 27/0.
- **Tier 1's fold_probe** with REACH_MAPSPIRIT_V59=off: `R2NFOLD r7=true canon=true mapa=true sym=true -> PASS`.
- **`--check-only`** on all 12 changed .gd files is clean. I proved it catches errors on a planted bad file, which gave "Parse Error".

## 6. boot_world and goldens: identical before and after (measured)
- **Method:** `GOLDEN_DIRECT=1 python tests/golden/run_golden.py check --tests <t>` on tier 1 (before) and on tier 2 (after), in the same tree. Then I compared the dump JSONs.
- The cloud has no native GDExtension .so (reach_ai, reach_sight, reach_soldier) and no glb art. Because of that, run_golden reports "CRASH: native library failure" for every test, so its own verdict is not usable here. The dumps themselves are written and compared below.

| dump | before vs after | vs PC golden (tests/golden/data) |
|---|---|---|
| boot_world (main.tscn desert: 19,268 nodes, 484 static bodies, 16,581 shapes, 25 aircraft, 50 vehicles, 3 soldiers) | **byte-identical** (sha256 60a6f572e3c3…) | differs (the cloud has no art; expected) |
| wave_schedule | **byte-identical** (a0e96364ab10…) | **equal** |
| flight_tape (seated, 25 samples) | **byte-identical** (c00027a7aa73…) | differs (cloud) |
| soldier_trace | byte-identical, but empty: 0 soldiers spawn without the native libs and soldier glbs, so it proves nothing | n/a |
| damage_table, hit_table | not run in the cloud: the dump is `{"_mutate": ""}` (the script errors without the native soldier lib) | PC owed |

- **Extra check:** SAMESCENES (one builder ON vs OFF, boarding scenes) gives the same result before and after tier 2: BOARD-KEREL, BUILDER and GROUND PASS; BOARD-SPIRIT FAIL with 1 soldier y 0.46 vs 0.42. That red is the same on tier 1 alone, so it is not caused by tier 2. It is a cloud or pre-existing finding.

## 7. PC owed
1. Land tier 1 and tier 2 together. Then run `tests/v70r2n/tier2_gauge.gd` (PASS) and its `--control=plant` (RED).
2. Run `python tests/golden/run_golden.py check` (all 6) on the PC: boot_world, hit_table and damage_table must match the PC goldens.
3. The hangar gauges (no ship art in the cloud):
   - R7BIND, REACHALL7, WAVER7 (+ OLDTABLE red), SHOTFILL, ROOMHIDE, DECKS, DOOROPEN-R7, ALARMRUN-R7, MAPSOLID.
   - The check_hangar old-map families listed in section 4: expect reds wherever a gauge holds old-map coordinates (tier 1's consequence).
   - SAMEHANGAR (expect red, see section 4), ONEBUILDER --control=off, and SAMESCENES BOARD-SPIRIT.
4. Costa decisions:
   - (a) Fold onebuilder_v59 (it would let the 22 kept sites go).
   - (b) Retire or rewrite SAMEHANGAR.
   - (c) The Tests page row "old hangar" in tests_menu_v59.json.
   - (d) Re-aim or retire the old-map gauge families.
   - (e) Optionally, strip the no-op env pins from ci/verify.sh and ci/v6x_rows.
