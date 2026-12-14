# R2N TIER 2 list (rule 14): what each item is, newer one, who runs it. Delete NOTHING until Costa OKs. Base main fec5a422 + tier 1 (0a494fbe).
Method: first ## doc line; "newer" = same file name elsewhere or a stated successor in its doc line; "runs it" = grep of the file path / file stem over every tracked .gd/.json/.bat/.sh/.py/.ps1/.tscn (docs excluded). CI = ci/verify.sh, ci/v61_rows/* and .apply_all*.json (no .github/workflows); the Tests page = data/ui/tests_menu*.json. Fiction: a video game.

**Summary (14:15Z 14 Dec, date -u):** Of the 43 scripts, 20 are run by CI (ci/verify.sh, ci/v61_rows, .apply_all) or by a bat or the Tests page, and 15 are only called by other scripts. 8 have no runner found. Seven of those are candidates once Costa OKs: test_old_model.gd.allv67.bak, tests/v63/memory/run_rm.sh, tests/v65/flyfeel/run_fix1.sh, tools/merge02/w1_run_all.sh, tools/v572_merge_gauges.sh, tools/v59/mapa/run_checks.sh, tools/v61/ma_core.sh. The 8th is my new tests/v70r2n/fold_probe.gd, which stays.
- 'newer' lists files with the same name in other version folders; the higher version is the newer one (e.g. tools/v62/alloff supersedes v61).
- '?' means a shell, env or md file with no ## doc line.
- No HTML viewer or Crash Lab is among the 43.
- The gauges CI runs (test_old_model, test_mapspirit*, test_samehangar, ...) must be re-aimed, not deleted, because they hold the r7/mapa ON checks.
- 38 game call sites are listed below; removing their dead OFF branch is tier 2.
- Nothing deleted; this waits on Costa's OK.

## 43 test/tool scripts that set REACH_SOF_R7_V61 / SOF_CANON_M02 / MAPSPIRIT_* (their OFF arms stop meaning anything after tier 1)
- `tests/merge02/test_topdown98.gd`: MERGE-02 lane B (T1) gauge TOPDOWN98, the CAPTURE half (R-T17-8, G19): straight down, the 3D view must look about 98 % like the 2D game | newer: none found | referenced by 4 file(s): tests/merge021/test_topdown98_wave.gd, tools/merge02/t1_topdown98.sh, tools/merge02/t1_topdown98_compare.py
- `tests/merge021/test_topdown98_wave.gd`: MERGE-02_1 lane G1: a COPY of tests/merge02/test_topdown98.gd with the Spirit wave on screen (FL-7: the commander's straight-down still must match the | newer: none found | referenced by 1 file(s): tools/merge021/t1_topdown98_wave.sh
- `tests/operational/test_old_model.gd`: V36 A7 — OLDMODEL: WITH EVERY RULE 18 FLAG BACK AT ITS V35 VALUE, ONE FIXTURE | newer: none found | RUN BY: CI .apply_all_v67.json; CI ci/v61_rows/shield.txt; CI ci/verify.sh (+31 more refs)
- `tests/operational/test_old_model.gd.allv67.bak`: V36 A7 — OLDMODEL: WITH EVERY RULE 18 FLAG BACK AT ITS V35 VALUE, ONE FIXTURE | newer: none found | nothing runs it (no reference found)
- `tests/sw2d_pins.gd`: Legacy fixture coordinates apply to both readers. Game loaders never read these pins. | newer: none found | referenced by 25 file(s): tests/v572/test_landzone.gd, tests/v572/test_parked.gd, tests/v58/test_astra7.gd
- `tests/v58/test_fixcov.gd`: V58 lane FIXCOV gauge FIXCOV (cov_peek_eye_v58, data/v58/fixcov.json): a Grunt or a Jackal takes cover it can actually fire from. | newer: none found | RUN BY: CI ci/verify.sh (+2 more refs)
- `tests/v58/test_mapspirit.gd`: V58 MAPSPIRIT gauges (Costa's play addendum 8 Nov, section 3; the Spirit of Fire hangar map). Everything here is fiction (a video game). | newer: none found | RUN BY: CI ci/verify.sh (+6 more refs)
- `tests/v58/test_mapspirit2.gd`: V58 MAPSPIRIT2 gauges (Costa's map symmetry ruling R-V58-P-10, addendum C; the built Spirit of Fire hangar). Everything here is fiction (a video game) | newer: none found | RUN BY: CI ci/verify.sh (+3 more refs)
- `tests/v58/test_vehfix.gd`: V58 lane VEHFIX gauges (play notes 1 and 2; Rule 12: real Input.parse_input_event keys, mouse motion and buttons through the action map; the body WALK | newer: none found | RUN BY: CI ci/verify.sh (+2 more refs)
- `tests/v59/l4b/test_samehangar.gd`: V59 lane L4B gauge SAMEHANGAR (R-V59-C-11, R-P58-ONEGAME): the Spirit of Fire hangar built through the one builder (onebuilder_v59 ON) is the SAME han | newer: none found | RUN BY: CI ci/verify.sh (+3 more refs)
- `tests/v59/mapa/test_mapsolid.gd`: V59 lane MAPA gauge MAPSOLID (R-V59-C-17: "Anything that's in there should be solid, like the crane rail."; R-MAP5-22: nothing claimed that a tool did | newer: none found | RUN BY: CI ci/verify.sh
- `tests/v60/mapfix_b/test_bayopen.gd`: V60 lane MAPFIX-B gauge BAYOPEN (Costa P59-5: "the second side of the hangar door is covered by a texture that blocks the view"; P59-10: craft "clippe | newer: none found | RUN BY: CI ci/v60_rows/mapfix_b.txt; CI ci/verify.sh
- `tests/v61/r7/test_reachall7.gd`: V61 SHIP-A gauge REACHALL7 (kickoff SHIP-A; Costa: "Every part craft can be boarded"; Rule 12 real input). The real app (client/app.tscn, merge02_reac | newer: none found | RUN BY: CI ci/v61_rows/ship-a.txt; CI ci/verify.sh
- `tests/v61/r7/test_wave_r7.gd`: V61 SHIP-A gauge WAVER7 (kickoff SHIP-A: "the Spirit wave's dropships land in the new hangar"; D-SHIPA-7: r7's starboard gate throat). Everything here | newer: none found | RUN BY: CI ci/v61_rows/ship-a.txt; CI ci/verify.sh (+1 more refs)
- `tests/v61/test_gait_r7.gd`: V61 FIX-CHECKS gauge GAITR7: GAIT's twin on r7, the approved Spirit of Fire (S-2026-11-17-V61; Costa P60-12 "I still saw Marines hopping with both the | newer: none found | RUN BY: CI ci/v61_rows/look2.txt; CI ci/verify.sh
- `tests/v63/memory/run_rm.sh`: ? | newer: none found | nothing runs it (no reference found)
- `tests/v64/pathfix/run.sh`: ? | newer: tests/v63/aibudget/run.sh, tests/v63/spawnsane/run.sh | RUN BY: BAT PLAY_DESERT.bat; BAT PLAY_V65.bat; BAT SURVNET_PAIR.ps1; CI ci/core_sections_v551.txt (+2410 more refs)
- `tests/v64/pathfix/test_legcut.gd`: V64 PATHFIX LEGCUT (S-2026-11-24-V64): a jittered 12 m leg cut stays on its own floor sheet (pathfix_legcut_v64). Fiction (a video game). | newer: none found | RUN BY: CI ci/verify.sh (+1 more refs)
- `tests/v65/flyfeel/run_fix1.sh`: ? | newer: none found | nothing runs it (no reference found)
- `tests/v66names/corpus.json`: ? | newer: none found | referenced by 3 file(s): tests/v581/test_helpfit.gd, tests/v66names/probe_names.gd, tools/names_v1/names_ref.py
- `tests/v70r2n/fold_probe.gd`: R2N fold probe: prints the 4 folded readers. PASS when all are true with REACH_MAPSPIRIT_V59=off set (the folded readers ignore it). | newer: none found | nothing runs it (no reference found)
- `tools/merge02/t1_topdown98.sh`: ? | newer: none found | referenced by 10 file(s): tests/merge02/test_topdown98.gd, tests/merge021/test_topdown98_wave.gd, tools/merge02/m02_m1_batch.sh
- `tools/merge02/w1_run_all.sh`: ? | newer: none found | nothing runs it (no reference found)
- `tools/merge021/t1_topdown98_wave.sh`: ? | newer: none found | referenced by 1 file(s): tools/merge021/fl7.sh
- `tools/v572_merge_gauges.sh`: ? | newer: none found | nothing runs it (no reference found)
- `tools/v57_merge_gauges.sh`: ? | newer: none found | referenced by 1 file(s): tools/v572_merge_gauges.sh
- `tools/v58/mapspirit2_rounds.sh`: ? | newer: none found | referenced by 1 file(s): tools/v58/mapspirit2_round_all.sh
- `tools/v58/mapspirit_rounds.sh`: ? | newer: none found | referenced by 2 file(s): tools/v58/mapspirit2_rounds.sh, tools/v58/mapspirit_round_all.sh
- `tools/v59/alloff/alloff.env`: ? | newer: tools/v60/alloff/alloff.env, tools/v61/alloff/alloff.env | referenced by 36 file(s): STATE.md, tools/v59/alloff/alloff_table.md, tools/v59/alloff/list_switches.py
- `tools/v59/alloff/alloff_table.md`: ? | newer: tools/v60/alloff/alloff_table.md, tools/v61/alloff/alloff_table.md | referenced by 5 file(s): STATE.md, tools/v59/alloff/list_switches.py, tools/v60/alloff/list_switches.py
- `tools/v59/alloff/switches.json`: ? | newer: data/v65/veh0/switches.json, data/v65/vehu/switches.json | RUN BY: CI ci/v60_rows/SHOTS.txt; CI ci/v61_rows/perf.txt; CI ci/v63_rows/alarm.txt; CI ci/v63_rows/ladder.txt (+569 more refs)
- `tools/v59/mapa/probe_world.gd`: V59 MAPA probe (not a gauge): builds R23's real scene (tests/merge02/lib.gd) with the map as the environment says (REACH_MAPSPIRIT_V59) and prints wha | newer: tests/v64/feel2r/probe_world.gd, tools/v66/craftw1/probe_world.gd | referenced by 3 file(s): data/v66/craftw1/craft.json, tests/v64/feel2r/probe_world.gd, tools/x7_fix_c_ui.gd
- `tools/v59/mapa/run_checks.sh`: ? | newer: none found | nothing runs it (no reference found)
- `tools/v61/alloff/alloff.env`: ? | newer: tools/v59/alloff/alloff.env, tools/v60/alloff/alloff.env | referenced by 36 file(s): STATE.md, tools/v59/alloff/alloff_table.md, tools/v59/alloff/list_switches.py
- `tools/v61/alloff/alloff.sh`: ? | newer: tools/v62/alloff/alloff.sh | referenced by 35 file(s): STATE.md, tools/v59/alloff/alloff_table.md, tools/v59/alloff/list_switches.py
- `tools/v61/alloff/alloff_table.md`: ? | newer: tools/v59/alloff/alloff_table.md, tools/v60/alloff/alloff_table.md | referenced by 5 file(s): STATE.md, tools/v59/alloff/list_switches.py, tools/v60/alloff/list_switches.py
- `tools/v61/alloff/switches.json`: ? | newer: data/v65/veh0/switches.json, data/v65/vehu/switches.json | RUN BY: CI ci/v60_rows/SHOTS.txt; CI ci/v61_rows/perf.txt; CI ci/v63_rows/alarm.txt; CI ci/v63_rows/ladder.txt (+569 more refs)
- `tools/v61/lightdoor/dooropen.gd`: V61 LIGHTDOOR-A gauge DOOROPEN (Rule 12; DESIGN_CALLS call 4 items 7 and 10): a player by real input, an NPC squad and a Warthog each pass a | newer: none found | RUN BY: CI ci/v61_rows/lightdoor-a.txt; CI ci/v62_rows/sofpath.txt; CI ci/verify.sh
- `tools/v61/lightdoor/lightwalk_app.gd`: V61 LIGHTDOOR-A gauge LIGHTLOOK, real-game half (windowed, 1920x1080; CHK2-LIGHTDOOR-A card 2): in the real app on r7 (F8 drop, HUD and Marines in | newer: none found | RUN BY: CI ci/v61_rows/lightdoor-a.txt; CI ci/verify.sh
- `tools/v61/ma_core.sh`: ? | newer: none found | nothing runs it (no reference found)
- `tools/v61/squad/deck_walk.gd`: V61 SQUAD gauge DECKS (CHK3, Boss 3: "squads never leave the main deck, following the player or guarding"). Everything here is fiction (a video game). | newer: none found | RUN BY: CI ci/v61_rows/squad.txt; CI ci/verify.sh
- `tools/v62/sofpath/gatepath.gd`: V62 SOF-PATH-FIX GATEPATH (CAUSES item 4: a zone link is crossed at its middle point only, so a soldier beside a wide opening walks to its centre firs | newer: none found | RUN BY: CI ci/v62_rows/sofpath.txt; CI ci/verify.sh (+1 more refs)
- `tools/v63/determ/paths.sh`: ? | newer: none found | RUN BY: CI ci/core_sections_v551.txt; CI ci/v60_rows/checkdebt.txt; CI ci/verify.sh; TESTS PAGE data/ui/tests_menu_v58.json (+390 more refs)

## Tools flagged on their own (viewers, labs, probes a person runs by hand)
- none of the 43 is an HTML viewer or Crash Lab (checked names + doc lines for html/viewer/lab). See also the note below.

## Dead call sites in game code (the OFF branch becomes dead after tier 1; tier 2 would remove only the dead branch)
- `fps/v60/mapfix_b/apply.gd:41`: if not Loader.on() or not OneLoader.mapa_on():
- `fps/merge02/cfg.gd:45`: if d.is_empty() or not d.has("nav") or not load("res://fps/v59/onebuilder/loader.gd").mapa_on():
- `fps/merge02/hangar_v572.gd:72`: if not OneLoader.mapa_on() or not on("hangar_layout_v572"):
- `fps/merge02/director.gd:449`: var y_v61 := (pos.y + 0.05) if PostsR7V61.OneLoader.r7_on() else 0.05   # V61 SHIP-A (sof_r7_v61): the boarders step out at the Spirit's own deck (r7's gate throat is 119
- `fps/merge02/nav.gd:182`: if load("res://fps/v59/mapa/loader.gd").raw_on():   # V59 MAPA (mapspirit_v59): a hull part whose underside is lower than the tallest soldier (an Elite, 2.6 m) blocks the
- `fps/merge02/nav.gd:205`: elif cs.shape is BoxShape3D and load("res://fps/v59/mapa/loader.gd").raw_on():   # V59 MAPA (mapspirit_v59): a craft built of box parts (the Pelican) is stamped too
- `fps/v58/objective_v58.gd:34`: if not override.has("mapspirit_layout_v58") and load("res://fps/v59/onebuilder/loader.gd").r7_on():   # V61 SHIP-A (sof_r7_v61): option C's layout (twins, trench, posts) 
- `fps/weapons/rifle.gd:165`: for i in range(0 if load("res://fps/v59/onebuilder/loader.gd").r7_on() else 3):   # V61 SHIP-A (sof_r7_v61): the old map's three target plates are not built on r7 (CHK-SH
- `fps/v58/mapspirit_v58.gd:116`: if OneLoader.mapa_on() and rows is Array:   # V59 MAPA (mapspirit_v59): the twins of the new map are the stand rows marked twin in the scene document (the Longsword and t
- `fps/v58/mapspirit_v58.gd:156`: if OneLoader.mapa_on():   # V59 MAPA: the soldiers' walking grid holds every parked craft (hunt card H3-4: the grid was built without the twins)
- `fps/v58/mapspirit_v58.gd:159`: if OneLoader.mapa_on():
- `fps/v581/f8body/keep.gd:42`: if MapaV59.raw_on() and not gauge_no_lift:   # V59 B3FIXD: the walking floor under the body is not "something"
- `fps/world/exterior.gd:24`: if R7Ext.on():   # V61 SHIP-A (sof_r7_v61): no old hull model and no cuts (r7 has real openings); spirit = R7Ship, the mouth = the wave's gate (data/v61/r7/spirit_r7.json
- `fps/world/exterior.gd:48`: game.review_starts["hangar_mouth"] = R7Ext.mouth_start(mouth) if R7Ext.on() else {"position":[mouth.x,0.05,mouth.z+8],"yaw":0.0}   # V61 SHIP-A
- `fps/world/exterior.gd:57`: game.review_starts["hangar_mouth"] = R7Ext.mouth_start(mouth) if R7Ext.on() else {"position":[mouth.x,0.05,mouth.z+8],"yaw":0.0}   # V61 SHIP-A
- `fps/world/exterior.gd:87`: if not OneLoader.mapa_on():
- `fps/world/exterior.gd:187`: if R7Ext.on():   # V61 SHIP-A (sof_r7_v61): outside r7's hull box, or under open sky (the landing decks)
- `fps/systems/demo.gd:177`: if not load("res://fps/v59/onebuilder/loader.gd").r7_on(): # V58 ANIMVEH (hangar_doors_v58): sliding doors in the hangar's 6 m doorways   # V61 SHIP-A: the old map's door
- `fps/v65/flyfeel/open_start.gd:65`: if R7Ext.on():
- `fps/v59/mapa/loader.gd:39`: ## The switch alone. The game asks `OneLoader.mapa_on()`, which also needs onebuilder_v59 (the document is built by the one builder).
- `fps/v59/onebuilder/loader.gd:47`: return on() and MapaLoader.raw_on()
- `fps/v59/onebuilder/loader.gd:52`: return on() and R7L.on()
- `fps/v59/onebuilder/loader.gd:61`: if name == "spirit_hangar" and r7_on():   # V61 SHIP-A (sof_r7_v61): r7's generated document (data/v61/r7/spirit_r7.json); MAPFIX-A's and -B's overlays do not apply to
- `fps/v59/onebuilder/loader.gd:66`: if name == "spirit_hangar" and mapa_on():   # V59 MAPA
- `fps/v59/onebuilder/loader.gd:73`: if name == "spirit_hangar" and mapa_on():   # V60 MAPFIX-B (mapfix_v60): the overlay's rows (closures) over the final document
- `fps/v59/onesave/payload.gd:184`: if load("res://fps/v59/onebuilder/loader.gd").r7_on():   # V61 SHIP-A (sof_r7_v61): the save says which map it was made on (no key when OFF: V60's payload exactly)
- `fps/v59/onesave/payload.gd:434`: if load("res://fps/v59/onebuilder/loader.gd").r7_on() != (String(st.get("map", "")) == "sof_r7"):   # V61 SHIP-A (sof_r7_v61): a save made on the other map (old <-> r7
- `fps/v61/r7/exterior_r7.gd:14`: return OneLoader.r7_on()
- `fps/v61/r7/layout_r7.gd:11`: return OneLoader.r7_on()
- `fps/v61/r7/posts_r7.gd:39`: if not OneLoader.r7_on() or _on_r7_floor(p):
- `fps/v61/r7/grid_r7.gd:18`: return OneLoader.r7_on() and not floor_on()
- `fps/v61/r7/r7.gd:3`: ##   R7.on()              the switch sof_r7_v61
- `sim/merge02/loader.gd:41`: if not r7_on() or bool(override.get("__r7_wave_off", false)) or not (d.get("wave_m02", null) is Dictionary):   # __r7_wave_off: gauge WAVER7's control only (the old table
- `sim/merge02/loader.gd:62`: ## On = env REACH_R7WAVE_V63=on|off, else the file's flags.r7wave_v63, AND r7 in play (r7_on()). Off = V62 exactly.
- `sim/merge02/loader.gd:65`: if not r7_on():
- `sim/operational/hull/loader.gd:934`: var k_canon: float = SofCanonM02.factor(s.base_id, float(s.sprite.get("length", 0.0)))   # MERGE-02 K1 (G18): 1.0 unless sof_canon_m02 is on and this is the Spirit
- `sim/operational/hull/loader.gd:1087`: ## SofCanonM02.control_half (SOFCANON's control only): the sprite and outline grow, the guns, hangars and bays stay where the package put them.
- `sim/operational/hull/loader.gd:1115`: if SofCanonM02.control_half:
