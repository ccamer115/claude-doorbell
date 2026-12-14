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

---

# Tier 2b (onebuilder fold)
Started 16:21Z and finished 16:44Z on 14 Dec 2026 (times from `date -u`). Machine: cloud, Godot 4.7.2 headless. Nothing was pushed. Ruling: COORD_RULINGS_1558Z item 1, "FOLD onebuilder_v59 (frees the 22 R2N tier-2 call sites); SAMEHANGAR goes with it if it is only dead code. Gauge + red, goldens identical."

**Verdict: DONE.** onebuilder_v59 is folded ON. The 22 kept call sites and every OFF arm of V58_1's builders are removed. SAMEHANGAR is retired (it only compared against those builders). SAMESCENES is re-aimed ON-only. ONEBUILDER's off control is now a planted red. The gauge is green, and its reds fail on purpose. Goldens and the dumps of all five one-builder worlds are byte-identical before and after. The PC still owes the art-dependent runs (section 2b.7).

## 2b.0 Base, commit and diffs (measured)
- Tree: `/root/w/r2n2`, with tier 2b committed on top of tier 2 (a76a17a6) as commit **09c1cbbc** (local only). `--import` ran clean: rc 0, 0 parse or script errors.
- **`r2n_tier2b_onebuilder_on_tier2_fec5a422.diff`** (tier 2b only, on top of tier 2):
  - sha256 `ed36bc71222244f2fa9a68789d524e29b143ed2218a5327fa9f7363e2f740631`
  - 138,556 B, 42 files, +254 / -1129 lines.
- **`r2n_tier2_all_on_tier1_fec5a422.diff`** (tier 2 and 2b together, on top of tier 1):
  - sha256 `ba52cc473e8eec08c23df23d28f8cd3e362ad8bd0d1478cc359086d206f80fc0`
  - 377,187 B, 57 files, +416 / -2574 lines.
  - Most of its size is tier 2's deleted .bak file.
- Both diffs were made with `git diff --binary`. `git apply --check` (against a temporary index, `--cached`) is clean in four cases:
  - tier 2b on a76a17a6;
  - the combined diff on 95a9ff7e;
  - the combined diff on fec5a422 with the tier-1 diff (0a494fbe…) freshly applied;
  - tier 2b on fec5a422 with the tier-1 and tier-2 diffs freshly applied. The resulting tree equals 09c1cbbc's tree exactly (325c2ec8…).
- `grep '^diff --git'` scope: only fps/, sim/, tests/, ci/, data/, tools/ paths. No assets, no official manifests, no .import files.
  - One .uid is in the diff, and it is **not a stray**: `tests/v59/l4b/test_samehangar.gd.uid` is deleted together with its retired script.

## 2b.1 The fold
| file | change |
|---|---|
| fps/v59/onebuilder/loader.gd | Reads no flag any more. Removed `flag()`, `_read()`, `_cache`, `_doc`, `_loaded` and `PATH` (the data/v59/onebuilder.json read). `on()`, `r7_on()` and `mapa_on()` are now `return true`. They are kept only because about 20 gauges and probes print or check them (test_sw2d_fold, test_mapsolid, test_noseout, test_reachall7, kspawn probes, ...); no game code calls them. `scene("spirit_hangar")` is always r7's document. `reset()` now clears only the scene cache. |
| sim/merge02/loader.gd | `r7_on()` is `return true` and no longer reads the `onebuilder_v59` override. The `not r7_on()` guards in `_hangar_r7` and `r7wave_on` are removed. WAVER7's `__r7_wave_off` red control stays. |
| data/v59/onebuilder.json | The key is removed (`"flags": {}`), and the comment says it is folded. Nothing reads the file now. |
| data/v70/swreg.json | The `onebuilder_v59` entry is removed. `swreg.py check` before and after: the same 24 pre-existing RED lines (unregistered v70 switches, not R2N). Switches and entries are each down by 1 (1048 to 1047 switches, 1024 to 1023 entries), and EXPIRED goes 893 to 892. Logs: `swreg_check_*.txt`. |
| tools/v59/alloff/switches.json | The onebuilder_v59 row is removed, as tier 2 did for mapspirit_v59. |
| tests/operational/test_old_model.gd | The onebuilder_v59 EXEMPT "why" text no longer claims an off arm. The table logic is unchanged. |

## 2b.2 The 22 call sites tier 2 kept: all removed
| site (tier-2 line numbers) | now |
|---|---|
| fps/v60/mapfix_b/apply.gd:41 | `if not Loader.on()` only. No game code calls `cut_render` any more; BAYOPEN calls it directly. |
| fps/merge02/cfg.gd:45 | The mapa guard is gone. |
| fps/merge02/hangar_v572.gd:72 | `if not on("hangar_layout_v572")`. Also :49: doc_stand's `if not OneLoader.on(): return {}` is gone. |
| fps/merge02/director.gd:449 | `y_v61 := pos.y + 0.05` |
| fps/v58/objective_v58.gd:34 | `if not override.has("mapspirit_layout_v58"): return false` |
| fps/weapons/rifle.gd:165 | The `range(0 if r7_on() else 3)` loop that placed the target plates is removed: it always ran 0 times. |
| fps/v58/mapspirit_v58.gd:116, 156, 159 | Unconditional. Also :59 (mouths): the one builder's rows are always used. |
| fps/world/exterior.gd:24 | Only the r7 arm is left. The old `spirit-playable.glb` hull model arm is removed. |
| fps/world/exterior.gd:187 | `is_space` returns `R7Ext.is_space(self, p)`. The old box test is removed. |
| fps/systems/demo.gd:177 | The old map's `hangar_doors_v58.attach()` call is removed. |
| fps/v65/flyfeel/open_start.gd:65 | Unconditional. |
| fps/v59/onebuilder/loader.gd:61 | `if name == "spirit_hangar":` |
| fps/v59/onesave/payload.gd:184 | Always writes `"map": "sof_r7"`. |
| fps/v59/onesave/payload.gd:434 | `if map != "sof_r7"`. The value is the same as `true != (map == "sof_r7")`. |
| fps/v61/r7/exterior_r7.gd:14 | `on()` is removed (its only callers were exterior.gd and open_start.gd). |
| fps/v61/r7/layout_r7.gd:11 | `on()` and its 6 guards are removed. That includes the dead `R7_PERF_LOG and not on()` old-map probe. |
| fps/v61/r7/posts_r7.gd:39 | `if _on_r7_floor(p)` |
| fps/v61/r7/grid_r7.gd:18 | `active()` is `not floor_on()`. |
| sim/merge02/loader.gd:41, 65 | See 2b.1. |
| sim/operational/hull/loader.gd:934, 1087, 1115 (SOFCANON) | **Untouched.** They are live, and the ruling does not cover them. |

## 2b.3 onebuilder_v59's own OFF arms (V58_1's four builders): removed
- **Guards removed.** Each `if OneLoader.on(): <one builder> ... return` + `<V58_1 code>` became the one-builder code alone, in:
  - fps/world/ship_builder.gd `_ready`;
  - presentation.gd `setup`;
  - exterior.gd `setup` (the launch throat, the fill light and the two signs);
  - fps/board/board.gd `_make_world` and `_build_pieces`;
  - fps/builder/builder.gd `_make_world` and `_sync_nodes`;
  - fps/v58/ground_v58.gd `_make_env`, `_build_ground` and `_build_props`;
  - fps/v58/kerel_v58.gd `_box` and the lamp grid (the old loop broke on its first pass);
  - fps/merge02/hangar_cover.gd (both arms);
  - fps/v58/hangar_doors_v58.gd `records()`;
  - fps/v58/req/req.gd `setup` (the pad rows).
- **Functions removed.** Each had no caller left; I grepped every .gd, .sh, .py and .txt file (backup copies excluded):
  - ship_builder: `build_environment`, `build_layout`, `contains_ring`, `inside_floor`, `_inside_floor_v59`, the `_rings*` vars and the InstantDropV59 preload;
  - presentation: `box`, `floor_text`, `build_hangar_structure`;
  - exterior: `build_launch_throat`;
  - ground_v58: `_aabb_of`.
- **Kept on purpose:**
  - ship_builder's `material`, `vec`, `triangle_mesh`, `lines`, `box_body` and `sign_text`. Other game scripts and fps/tests call them through `game.world.*`.
  - `ship_builder.hangar_height`. The hangar dumps print it (tests/v59/l4b/hangar_dump.gd, tools/v59/l4b/dump_hangar.gd).
- **Now without a game caller, but kept** (other users exist; Costa or the PC can decide):
  - `hangar_doors_v58.attach()` and the doors module. The npcdoors planner preloads it, and test_fixseat, test_npcdoors and tools use `records()`.
  - `AstraProps.build_hangar`, which tests/v58/test_astra2cover.gd calls.
  - `mapfix_b/apply.gd cut_render`, which BAYOPEN calls.

## 2b.4 Tests (each deletion with its reason)
- **DELETED: `tests/v59/l4b/test_samehangar.gd` and its `.uid`.**
  - Every verdict in it (WORLD, STAND, MOUTH, DOOR, NAV, PADS, 2PROC, NOISE) compares the one builder against V58_1's builders, through `sw2d_pins.builder(false)` or `REACH_ONEBUILDER_V59=off`. Those builders are gone now.
  - Its count bars (18 pads, 2 mouths) are old-map facts.
  - Its only ON-only arm was REBUILD (the ON hangar built twice). That arm is **lost**. If Costa wants it back, it is a new 20-line gauge, not a re-aim.
  - Removed with it:
    - ci/verify.sh: 8 rows (the check, 4 controls, OLD), the `samehangar_2proc()` function and its 2 calls, 4 header comment lines, and `SAMEHANGAR` in the `_SOF_PIN` family regex (line 1331). `bash -n ci/verify.sh` passes.
    - ci/core_sections_v551.txt: 8 rows.
    - tools/v59/l4b/run_gauges.sh: 11 lines, plus a one-line note.
    - tools/v59/check_L4B_r2/gauges.sh: 4 case branches.
  - No Tests-page (data/ui) row referenced it.
  - Not edited: docs/notes/verify_ledger_core.tsv still lists the SAMEHANGAR rows (lines 1498+), because it is under docs.
- **Re-aimed: ONEBUILDER** (tests/v59/l4b/test_onebuilder.gd).
  - ROUTED now means "calls `OneBuilder.build(` and reads no `OneLoader.on()`", checked on the in-memory text so plants count.
  - `--control=off` used to pin the switch off at run time (TALLY / PADSRC red). It now re-plants V58_1's OFF arm behind `OneLoader.on()` in ship_builder.gd's text in memory, which turns **ROUTED red**. The CI row keeps its label `ONEBUILDER-OFF`; its needle is now `ONEBUILDER-ROUTED`.
  - RECORDED_ROUTED: exterior `setup` goes from 2 to 1 (the old Spirit hull model instance is gone), and builder `_make_world` gets 2 (the editor's match marks, which used to sit after the guard).
  - OFF_ONLY is pruned to the 4 surviving primitives. The TALLY r7 check no longer calls `r7_on()`.
- **Re-aimed: SAMESCENES** (tests/v59/l4b/test_samescenes.gd), ON-only.
  - Each scene is opened twice through the one entry. `OneLoader.reset()` runs before each opening, so the documents are re-read and a control's mutation never leaks into the reference. The two dumps are compared within 1 mm.
  - Arm names, controls and the CI needles are unchanged. The CI and header text are updated.
- **tests/sw2d_pins.gd:** `builder()` is removed, and so is its preload of the one builder's loader. It had three callers, all re-aimed or retired above.
- **tests/v70r2n/tier2_gauge.gd:** extended (section 2b.5).

## 2b.5 Gauge and reds (measured; logs in `logs/tier2b/`)
- **Green: `R2NT2: PASS (48 pass, 0 fail)`, rc 0.** Ran twice: `tier2b_gauge_green.log` and `green2`.
- **The new tier-2b arms:**
  - SWITCHREAD: 1657 scripts under fps/, sim/ and client/; none contains `"onebuilder_v59"`, `OneLoader.on()`, `.r7_on()`, `.mapa_on()`, `R7Ext.on()` or `not r7_on()`. Comments are skipped.
  - LOADER: no `flag(` / `_cache` / `onebuilder.json`, and the 3 readers are `return true`.
  - LEGACY-<file>: 15 files, one marker each. Each marker was present in a76a17a6 and is absent now.
  - DATA-onebuilder and DATA-swreg.
  - ALLOFF: onebuilder_v59 is added to the v59 table check.
  - CI-SAMEHANGAR.
  - GONE: test_samehangar.gd.
  - PINS: sw2d_pins has no `builder(`; SAMESCENES and ONEBUILDER no longer use sw2d_pins.
  - EQUIV-2B: every reader is true, and the sim's ignores the old onebuilder_v59 and sof_r7_v61 overrides. It replaces tier 2's EQUIV-ON, EQUIV-OFF and SIMR7-ONEBUILDER, which pinned the builder off.
- **Red 1, built-in `--control=plant2b`:** V58_1's OFF arm is re-planted in ship_builder.gd's scanned text. Result: `RED (expected) (2 fail)`, with SWITCHREAD and LEGACY-ship_builder red.
- **Red 2, a real file:** I put a76a17a6's ship_builder.gd back in the tree. Result: `R2NT2: FAIL (46 pass, 2 fail)`, rc 1, with SWITCHREAD and LEGACY-ship_builder red (`build_environment`, `build_layout`, `inside_floor`).
- **Red 3, a real file:** I restored test_samehangar.gd. Result: `FAIL (47 pass, 1 fail)`, rc 1, with GONE red.
- **Tier 2's `--control=plant`:** still `RED (expected) (2 fail)`.
- Green again after the restores: PASS 48/0.
- **ONEBUILDER** (logs `onebuilder_*.log`):
  - ROUTED PASS, SECOND-ROUTED PASS (19 functions), PADSRC PASS, TALLY ship_builder / presentation / split screen / host hangar / board spirit / ground / editor PASS.
  - **3 FAILs that are identical on the tier-2 base** (`onebuilder_base_tier2.log`), so they are not caused by 2b:
    - SECOND-OTHER: fps/v61/lightdoor/door.gd functions are unrecorded;
    - TALLY: exterior's stage was not asked in the cloud;
    - TALLY: kerel built 0 boxes.
  - `--print-scan` before and after differs in exactly the 2 RECORDED_ROUTED rows I changed.
  - `--control=off`: ROUTED red, `CONTROL off: RED (expected)`, and the CI needle `ONEBUILDER-ROUTED` is caught.
  - `--control=guardless`: SECOND-ROUTED red (its CI needle).
- **SAMESCENES** (re-aimed):
  - BOARD-KEREL, BUILDER and GROUND PASS.
  - **BOARD-SPIRIT FAIL: 1 soldier at y 0.46 vs 0.42 (4 cm).**
    - It is the same 4 cm as tier 1 alone and tier 2 (predecessor's OFF-vs-ON run).
    - It is now measured **ON vs ON**: the first opening against the second. So it is not an OFF/ON difference at all. It is run-to-run soldier settling at 8 frames, at least in the cloud. PC to confirm.
  - Controls: `sky` is RED on GROUND (works). `piece` prints RED, but only because of the soldier row. In the cloud the 1 m piece shift adds no difference (21 rows, no piece art), so the piece control is **unproven in the cloud** (PC).
- **Other checks:**
  - Tier 1's fold_probe: PASS.
  - tests/test_sw2d_fold.gd: `checked=143 failed=0`.
  - `--check-only` on all 33 changed .gd files: clean, after filtering out the missing native GDExtension .so lines. A planted bad file gives "Parse Error", so the check catches errors. Log: `check_only.log`.

## 2b.6 Goldens and world dumps: identical (measured)
- **Goldens:**
  - Method: `GOLDEN_DIRECT=1 run_golden.py check` on a76a17a6 (my changes stashed) and on 09c1cbbc, in the same tree. Script: `logs/tier2b/tools/gold_run.sh`.
  - wave_schedule `a0e96364ab10`, boot_world `60a6f572e3c3`, flight_tape `c00027a7aa73`, soldier_trace `4ce61ed60a31` and damage_table `538a5bb875be` are all **byte-identical** before and after. They also equal the predecessor's tier-1 and tier-2 hashes.
  - wave_schedule equals the PC golden. The others differ from the PC golden because the cloud has no art and no native libs (expected).
  - The same limits as tier 2 apply: soldier_trace is empty (0 soldiers), and damage_table and hit_table are not real in the cloud.
- **New, stronger evidence:**
  - boot_world is the desert, so it does not exercise the hangar builders. I wrote a cloud-only probe (`logs/tier2b/tools/scene_dump.gd`, not in the diff). It dumps every world the one builder makes with tests/v59/l4b/hangar_dump.gd:
    - the R23 hangar through tests/merge02/lib.gd (2762 rows),
    - both boarding scenes,
    - the piece-map editor,
    - the ground.
  - Results on a76a17a6 vs 09c1cbbc: **all 5 dumps byte-identical** (hangar `b8e5c577c9b4`). Logs: `scenedump_compare.txt`, `scenedump_sha256.txt`.
  - Limit: the art is missing. The cloud logs the same 558 script errors (null `instantiate` on absent models) before and after.

## 2b.7 Left as is (no-ops after the fold; for the PC or Costa to tidy if wanted)
- **`REACH_ONEBUILDER_V59` pins** in tools/v59/alloff/alloff.env and alloff_table.md (generated by list_switches.py; mapspirit_v59 is still there too).
- **Lane helper tools** under tools/v59/check_L4B/, check_L4B_r2/run.sh and chk.gd, tools/v59/l4b/dump_hangar.gd, stills.gd, run_hangar_checks.sh and compare_dumps.py. Their OFF arm now builds the same ON world.
- **`*.bak` / `*.orig` copies** of director, demo, rifle and req. They still hold the old reads; Godot does not load them.
- **ci/verify.sh line 10887.** A historical comment that mentions SAMEHANGAR.

## 2b.8 PC owed
1. Land tier 1 + the combined tier2+2b diff (or tier 2 then tier 2b).
2. Run `tests/v70r2n/tier2_gauge.gd` (PASS 48/0), plus `--control=plant2b` and `--control=plant` (RED).
3. Run ONEBUILDER with its 4 controls.
   - In particular `--control=off`, which must be ROUTED red.
   - Check whether the 3 base FAILs also show on the PC. If they do, they are pre-existing record debt: lightdoor door.gd is not in RECORDED_OTHER.
4. Run SAMESCENES and its `piece` control (needs piece art).
   - Does BOARD-SPIRIT's 4 cm soldier row also differ ON vs ON on the PC? If yes, it is run-to-run settling: let the soldier settle longer or drop actor rows from the dump.
5. Run the 6 goldens.
6. OLDMODEL (not run in the cloud).
7. Run the hangar gauge families (MAPSOLID, REACHALL7, WAVER7 + OLDTABLE, BAYOPEN, HANGARDOORS (with `attach()` no longer called by demo; same as before on r7), FIXSEAT, NPCDOORS).
8. A Costa decision: should SAMEHANGAR's REBUILD (the ON hangar built twice) come back as a small new gauge?
