# R2K triage, cloud thread "Clear red items" (16:07Z 14 Dec, base main fec5a422 + red-thread chain)
21 own-test rows (14 switches' tests) taken from OWN_TEST_RED_ON_MAIN.tsv. Nothing hidden or retired: each row has a verdict below.
Verdicts: FIXED = a code or harness defect fixed with a gauge and a red. CLOUD-ONLY = the remaining failure comes from the cloud rig (stand-in models, missing bakes, line endings, png imports); a PC row is owed.

## Fixes (in CRV04/D/OFF/CHAIN_redthread_fec5a422.md order)
- chain 9 radarseat_on_fec5a422_chain09.diff (sha a365a9b5): fps/v66/c1/radarriders.gd:25 read game.possession.seat; the Kerel hall's possession (KPoss) has no seat, so it raised a SCRIPT ERROR on every radar build in the Kerel rows. Now .get("seat"). Gauge tests/v70r2k/run_radarseat.sh: PASS; the red (.seat put back) FAILs with 1 SCRIPT ERROR.
- chain 11 hangarpin_on_fec5a422_chain11.diff (sha 5809c0de, harness only): tools/realinput/v58_craft_boot.gd drop_in (used by 108 test files) sets REACH_DESERTGAME_V66=off unless the row names the world. Since desertgame_v66 went ON in data, F8 landed in the desert and every "dropped into the hangar" SETUP failed. That fails on the PC too, so it is not a cloud artifact. Gauge test_flip SETUP: PASS; red REACH_DESERTGAME_V66=on: FAIL.
- HARNESS NOTE for whoever re-runs the table: the R2K baseline ran these tests with no arguments. Their own run lines (tools/v59/l1/regress_*.txt, tools/*/*.sh) pass -- --scenario=merge02_reach. With no arguments the app opens the galaxy and never a battle, so "SETUP the real app dropped into the hangar" fails whatever the switch does.

## Per row (run = --scenario=merge02_reach, hangar pinned)
| test | switch(es) | verdict | remaining failure after the fixes |
|---|---|---|---|
| tests/v58/test_round2.gd | kerelfall_v59 | FIXED (script error) + CLOUD-ONLY | "no Kerel hall": data/v62/kerel_floor/floor_kerel.json stamp needs rooms.json with CRLF (the PC checkout); the cloud LF copy hashes 7c62d727 vs stamp 8771682f, and CRLF gives exactly 8771682f. derived/draw.bin (needs the Kerel interior glb) is missing in the cloud. PC row. |
| tests/v59/test_kerelfall.gd | kerelfall_v59 | FIXED (script error) + CLOUD-ONLY | same as above |
| tests/v63/aibudget/aibudget.gd | kerel_floor_v62 hitbox_sim_v63 | FIXED (script error) + CLOUD-ONLY | 0 script errors now; FAIL = frame time (30.5 ms mean, cloud CPU, run beside 4 other Godots). AIBUDGET is a PC perf gate. PC row. |
| tests/v63/fireteam_orders/test_fireteam_orders.gd | fireteam_sid_v63 kerel_floor_v62 | FIXED (script error) + CLOUD-ONLY | ADOPT PASS; MENU fails: walking to the leader needs the Kerel floor (stale in the cloud as above). PC row. |
| tests/v58/test_veh2.gd | veh2_minimap_v58 veh2_plate_v58 | FIXED (setup) + CLOUD-ONLY | seats[0] empty: vehicle_v58._build_seats finds seats by glb node name; the cloud stand-in glbs are boxes with no seat nodes. PC row. |
| tests/v581/test_tiltdir.gd | tanktilt_v581 | FIXED (setup) + CLOUD-ONLY | same (seats from glb nodes) |
| tests/v59/test_leanclimb.gd | leanwg_v59 tanktilt_v581 | FIXED (setup) + CLOUD-ONLY | same |
| tests/v59/test_leanwg.gd | leanwg_v59 | FIXED (setup) + CLOUD-ONLY | same |
| tests/v61/test_veh.gd | pdhits_v61 shellspeed_v61 reversesteer_v61 | FIXED (setup) + CLOUD-ONLY | same |
| tests/v64/wfx/test_wfx.gd | b8_hangar_v58 | FIXED (setup) + CLOUD-ONLY | same |
| tests/v65/veh0/test_vehr5.gd | veh0_v65 reversesteer_v61 | FIXED (setup) + CLOUD-ONLY | same, plus REST collider bottom 0.47 m (box stand-in) |
| tests/v65/vehc/test_vehc.gd | veh0_v65 | FIXED (setup) + CLOUD-ONLY | same (IDENT: no package boxes in the stand-in) |
| tests/v65/vehu/test_vehu.gd | tankturn_v65 | FIXED (setup) + CLOUD-ONLY | same (boarding: no seat/door nodes); 12 PASS |
| tests/v65/vehu/test_vehu_plot.gd | tankturn_v65 | FIXED (setup) + CLOUD-ONLY | same |
| tests/v59/test_chairfire.gd | chairgunner_v59 | FIXED (setup) + CLOUD-ONLY | Drawbridge remote turrets never link (the turret nodes come from the Drawbridge glb, a stand-in in the cloud) |
| tests/v58/test_req.gd | reqclose_v59 | FIXED (setup) + CLOUD-ONLY | LISTED: warthog not on the req menu; the menu lists only items whose icons import (fps/assets/req/*.png missing in the cloud, PAIRSOAK lesson) |
| tests/v58/test_hudtheme.gd | hud_clock_v58 | FIXED (setup) + CLOUD-ONLY (suspected) | HUDCLOCK PASS; TH-ON/TH-DRAWN: plate drawn 0 times headless (the dummy renderer never draws). PC row decides. |
| tests/v59/test_feelb2.gd | spawnface_v59 | FIXED (setup) + PC row | 2 PASS; OPEN: E at the terminal does not open the menu (cause not found in the cloud; terminal model is a stand-in) |
| tests/v59/test_flip.gd | flipeject_v59 | FIXED (setup) + PC row | SETUP PASS; then timed out at 420 s under cloud load |
| tests/v60/shots/test_shots.gd | hull_blocks_v60 | FIXED (setup) + PC row | SETUP + MOUSE PASS; then timed out at 420 s under cloud load |
| tests/v58/test_squad.gd | seatdoor_guard_turrets_v59 | FIXED (setup) + PC row | MENU-MARKER PASS; then timed out at 420 s under cloud load |

## PC rows owed (one batch)
Run each test above on the PC with -- --scenario=merge02_reach after chain 9 + 11. Expected: the cloud-only failures go away; any that stay are real reds and come back to this table.
Logs: logs/clusterAB_summary.txt (b = desert world, h = hangar pinned, a = cluster A v63 rows), logs/radarseat_*, logs/hangarpin_*.
