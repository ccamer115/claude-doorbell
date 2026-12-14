# What lands when: held items (D7, REFILL14, 14 Dec 22:30Z). Fiction: a video game.
Base e7219965 + v3 + v4. Nothing here lands without the trigger in its row. Times are UTC (Tue 15 Dec 13:00Z = 8 am ET).

| # | held item | diff (folder) | lands when (trigger) | owner | if it fails / no OK |
|---|---|---|---|---|---|
| 1 | C6B delete 4 junk files (list below) | QUEUE_NEXT/C6_CLEANUP/C6B_delete_4_files_HELD.diff (sha c524fdaf) | Costa's OK; any cut after | COSTA | files stay; no effect on play |
| 2 | A8 bakclean: git rm 76 .bak/.orig + backup gate goes RED on any tracked backup (list below) | QUEUE_NEXT/A8_BAKCLEAN/A8_bakclean_on_e7219965.diff (sha de0ec4aa) | Costa's OK; any cut after (git rm only, undo = revert) | COSTA | files stay; Gemini "77 .bak beside live code" stays open |
| 3 | W6 ffx02_crossbow_merge_v66 + ffx02_crossbow_fx_v66 ON | Q14R7/W6/ffx02_crossbow_merge_v66_ON_on_cdd5b0f4_HELD.diff | X7 E1 CROSSBOW_SWAP_LOOK pass, Tue 15 Dec by 14:00Z (lands automatically on pass, ruling item 2) | COSTA/PC | stays off |
| 4 | W6 ffx02_drawbridge_merge_v66 + ffx02_drawbridge_r4b_v66 ON | Q14R7/W6/ffx02_drawbridge_r4b_v66_ON_on_cdd5b0f4_HELD.diff | X7 E2 DRAWBRIDGE_R4B_LOOK pass, Tue 15 Dec by 14:00Z | COSTA/PC | both removed Wed 16 Dec |
| 5 | W6 ffx02_trebuchet_fx_v66 ON | Q14R7/W6/ffx02_trebuchet_fx_v66_ON_on_cdd5b0f4_HELD.diff | X7 E3 TREB_FX look pass, Tue 15 Dec | COSTA/PC | flag + vulture FX keys removed Wed 16 Dec |
| 6 | W6 ffx02_movers_v66 ON | Q14R7/W6/ffx02_movers_v66_ON_on_cdd5b0f4_HELD.diff | PC tests/v66ffx02/unit_ffx02_movers.gd PASS (red --red=off FAIL), Tue 15 Dec | PC | removed Wed 16 Dec |
| 7 | W6 geardmg_v67 ON | Q14R7/W6/geardmg_v67_ON_on_cdd5b0f4_HELD.diff | X7 B9: PC gear_core.gd + gear_pair.gd, Tue 15 Dec | PC | removed Wed 16 Dec |
| 8 | W6 n18_v70 ON | Q14R7/W6/n18_v70_ON_on_cdd5b0f4_HELD.diff | X7 L1: laptop storm ABAB spike count, Tue 15 Dec | LAPTOP | arm removed Wed 16 Dec |
| 9 | W6 poolwarm_v70 ON | Q14R7/W6/poolwarm_v70_ON_on_cdd5b0f4_HELD.diff | X7 L2: laptop Vulkan pipeline-compile count, Tue 15 Dec | LAPTOP | removed Wed 16 Dec |
| 10 | packsign_v70 ON (the "pin") | Q14R7/W6/packsign_v70_ON_on_cdd5b0f4_HELD.diff | X7 L3 PACKSIGN-CUT: only AFTER the first reach_build cut that ships raw_bundle.pck.sha256 (Tue 15 Dec). Landing it earlier makes the PC's own build refuse its bundle | PC | stays off until such a cut exists |
| 11 | W6 ffx02_ballista_fx_v66 | none (stays OFF) | X7 E11 only after an art socket remap (FAN_TILT_L/R) | PC | removed Wed 16 Dec |

Notes
- The W6 diffs are on cdd5b0f4; e7219965 = cdd5b0f4 + one PC diff, so they need a `git apply --3way` check on the landed stack before each lands. Add each row's PLAY_SAFE line (Q14R7/W6/PLAY_SAFE_cdd5b0f4_full_plus_W6.bat) in the same cut as its ON diff. W6_ALL_8 is for a stack test only; never land it whole.
- Not held (ready now, stack thread): C6A v2 dead-flag cleanup (QUEUE_NEXT/C6_CLEANUP/C6A_v2_on_e7219965_v3v4.diff), riderlos_v70 (in v4).

## Item 1: C6B, the 4 files (one per line)
assets/hulls/covenant/cov_mining_station.png.import18062701.tmp   (0 bytes, Godot import temp)
tests/v65/hud2/red_art_old.gd   (old HUD2RED gauge copy; nothing calls it)
tests/v65/hud2/red_art_old.gd.uid   (its Godot id file)
tools/v59/l1/regress_old.txt   (old V59 L1 row list; nothing reads it)

## Item 2: A8 bakclean, the 76 files (one per line)
data/v66/enginedmg.json.allv67.bak
data/v66/enginedmg.json.engdmg2_v68.bak
data/v67/net.json.allv67.bak
data/v69/stallflight.json.boost_v69.bak
data/v69/stallflight.json.rolltakeoff_v69.bak
fps/actors/dropship/controller.gd.allv67.bak
fps/actors/dropship/controller.gd.boost_v69.bak
fps/actors/dropship/controller.gd.engdmg2_v68.bak
fps/actors/dropship/controller.gd.orig
fps/actors/dropship/controller.gd.rolltakeoff_v69.bak
fps/actors/dropship/controller.gd.stallflight_v69.bak
fps/actors/rover/controller.gd.allv67.bak
fps/actors/rover/controller.gd.geardmg_v67.bak
fps/merge02/brain.gd.sightnative_v68.bak
fps/merge02/director.gd.allv67.bak
fps/merge02/director.gd.geardmg_v67.bak
fps/merge02/director.gd.net_v67.bak
fps/merge02/director.gd.orig
fps/merge02/director.gd.sqarrive_v67.bak
fps/merge02/spread_v571.gd.spreadpairs_v68.bak
fps/systems/demo.gd.allv67.bak
fps/systems/demo.gd.cmdloop_v67.bak
fps/systems/demo.gd.net_v67.bak
fps/systems/demo.gd.strike_v69.bak
fps/v58/crew_v58.gd.allv67.bak
fps/v58/crew_v58.gd.crew76_v67.bak
fps/v58/req/cfg.gd.strike_v69.bak
fps/v58/req/req.gd.strike_v69.bak
fps/v58/seat_v58.gd.allv67.bak
fps/v58/squad_v58.gd.allv67.bak
fps/v58/squad_v58.gd.net_v67.bak
fps/v58/vehdmg_v58.gd.allv67.bak
fps/v58/vehdmg_v58.gd.geardmg_v67.bak
fps/v58/vehdmg_v58.gd.vehnet_v67.bak
fps/v58/vehicle_v58.gd.allv67.bak
fps/v58/vehicle_v58.gd.geardmg_v67.bak
fps/v58/vehicle_v58.gd.orig
fps/v59/squadmind/mind.gd.sqarrive_v67.bak
fps/v61/squad/commit.gd.sqarrive_v67.bak
fps/v66/bfflight/orbit_pilot.gd.allv67.bak
fps/v66/crash/mgr.gd.allv67.bak
fps/v66/desert/desert_game_node.gd.allv67.bak
fps/v66/desert/desload.gd.allv67.bak
fps/v66/desert/tacmap3d.gd.cmdloop_v67.bak
fps/v66/desert/tacmap3d.gd.labelfix_v68.bak
fps/v66/desert/tacmap3d.gd.tacmapreal_v69.bak
fps/v66/desert/tacmap3d_terrain.gdshader.tacmapreal_v69.bak
fps/v66/desert/tacorders.gd.cmdloop_v67.bak
fps/v66/drawmerge/manualinterp.gd.allv67.bak
fps/v66/enginedmg/engines.gd.allv67.bak
fps/v66/enginedmg/engines.gd.engdmg2_v68.bak
fps/v66/enginedmg/engines.gd.rotorspool_v68.bak
fps/v66/hudc/hudc.gd.allv67.bak
fps/v66/l2feel/settle.gd.allv67.bak
fps/v66/lance/model.gd.allv67.bak
fps/v66/preload/warmsweep.gd.allv67.bak
fps/v67/net/boot.gd.allv67.bak
fps/v67/net/boot.gd.geardmg_v67.bak
fps/v67/net/boot.gd.vehnet_v67.bak
fps/v67/net/client_world.gd.allv67.bak
fps/v67/net/codec.gd.allv67.bak
fps/v67/net/joincode.gd.allv67.bak
fps/v67/net/loader.gd.allv67.bak
fps/v67/net/lobby.gd.allv67.bak
fps/v67/net/session.gd.allv67.bak
fps/v67/net/session.gd.vehnet_v67.bak
fps/v67/net/world.gd.allv67.bak
fps/v67/net/world.gd.vehnet_v67.bak
fps/v67/survival/bomber_pilot.gd.allv67.bak
fps/v67/survival/ship_pilot.gd.allv67.bak
fps/v67/survival/surv.gd.allv67.bak
fps/v69/rolltakeoff/rolltakeoff.gd.boost_v69.bak
fps/weapons/rifle.gd.allv67.bak
fps/weapons/rifle.gd.geardmg_v67.bak
tests/v66/enginedmg/test_enginedmg.gd.allv67.bak
tests/v66/enginedmg/test_enginedmg.gd.engdmg2_v68.bak
