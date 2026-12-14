# A4 gauge coverage: 190 switches ON on e7219965 + REVIEW_STACK v3 that were OFF or absent on cb14c736 (start of 14 Dec)

tier: STRONG = the red line names this switch (env/flag off, red, control); SET = gauge/red set by hand from the switch handback (folder-level or shared red); GAP = red known not to bite in the cloud.

| switch | gauge | red (file:line \| what fails) | tier |
|---|---|---|---|
| aarexit_v70 | tests/v70aarexit/g_aarexit.gd | tests/v70aarexit/g_aarexit.gd:1 \| ## V70 AAREXIT gauge (aarexit_v70, PC red item 2). Drives the REAL ride._unload (fps/v68/aaridge/ride.gd) and aarexit.se | STRONG |
| aaridge_v68 | tests/v68aaridge/probe_aaridge.gd | tests/v68aaridge/probe_aaridge.gd:16 \| switch off: AAR-LAND/RANGE/PLAN FAIL | SET |
| aggro_air_v66 | tests/v66aggroair/g_aggroair.gd | tests/v66aggroair/g_aggroair.gd:7 \| ##                                   AMALAIR=off     -> on   (aggro_air_v66 ON in data carries it)          red: data fl | STRONG |
| aidiff_v70 | tests/v70aidiff/aidiff.gd | tests/v70aidiff/aidiff.gd:1 \| ## V70 AIDIFF gauge (aidiff_v70, AIR-01 plan item 3; CRV17C Q13). Headless: godot --headless --path . --script res://tes | STRONG |
| aifiremove_v70 | tests/v70aifiremove/aifiremove.gd | tests/v70aifiremove/aifiremove.gd:72 \| OS.set_environment("REACH_AIFIREMOVE_V70", "off") | STRONG |
| aigren_v70 | tests/v70aigren/aigren.gd | tests/v70aigren/aigren.gd:103 \| OS.set_environment("REACH_AIGREN_V70", "off") | STRONG |
| aipulse_v70 | tests/v70aipulse/aipulse.gd | tests/v70aipulse/aipulse.gd:1 \| ## V70 AIPULSE gauge (aipulse_v70, AIR-01 plan item 4; CRV17C Q13). Headless: godot --headless --path . --script res://t | STRONG |
| airclaim_v70 | tests/v70airclaim/ri_airclaim.gd | tests/v70airclaim/ri_airclaim.gd:8 \| ## Red: REACH_AIRCLAIM_V70=off -> FAIL. Run: godot --headless --path . -s tests/v70airclaim/ri_airclaim.gd (exit 0 = PAS | STRONG |
| aitells_v70 | tests/v70aitells/aitells.gd | tests/v70aitells/aitells.gd:1 \| ## V70 AITELLS gauge (aitells_v70, AIR-01 plan item 6; CRV17C Q13). Headless: godot --headless --path . --script res://t | STRONG |
| approvedsnd_v70 | tests/v70approvedsnd/g_playlog.gd | tests/v70approvedsnd/g_playlog.gd:13 \| ## Red control: REACH_APPROVEDSND_V70=off must FAIL (the old code-made sounds come back). | STRONG |
| badger_r9_v68 | tests/cobralock/probe_cobra.gd | fps/v68/badger/badger.gd:31 \| REACH_BADGER_CONTROL=noswap: BADGER-COLLOCK FAIL | SET |
| basegunsnd_v70 | tests/v70basegunsnd/g_basegunsnd.gd | tests/v70basegunsnd/g_basegunsnd.gd:13 \| ## Red: REACH_BASEGUNSND_V70=off -> the 2D voice: -18 dB at every distance, BGS-FAR FAILS. | STRONG |
| bastionaa_v70 | tests/v70bastion/g_bastion.gd | tests/v70bastion/g_bastion.gd:7 \| ## Reds: REACH_BASTIONDRIVE_V70=off (D rows FAIL), REACH_BASTIONNAV_V70=off (N rows FAIL), REACH_BASTIONAA_V70=off (A ro | STRONG |
| bastiondrive_v70 | tests/v70bastion/g_bastion.gd | tests/v70bastion/g_bastion.gd:7 \| ## Reds: REACH_BASTIONDRIVE_V70=off (D rows FAIL), REACH_BASTIONNAV_V70=off (N rows FAIL), REACH_BASTIONAA_V70=off (A ro | STRONG |
| bastionnav_v70 | tests/v70bastion/g_bastion.gd | tests/v70bastion/g_bastion.gd:7 \| ## Reds: REACH_BASTIONDRIVE_V70=off (D rows FAIL), REACH_BASTIONNAV_V70=off (N rows FAIL), REACH_BASTIONAA_V70=off (A ro | STRONG |
| beaconpick_v70 | tests/v70beaconpick/g_beaconpick.gd | tests/v70beaconpick/g_beaconpick.gd:2 \| ## MON_2 BEACONPICK gauge (beaconpick_v70). Run: godot --headless --path . -s res://tests/v70beaconpick/g_beaconpick.gd | STRONG |
| beetlewalk_v70 | tests/v70beetlewalk/run_gauge.sh | tests/v70beetlewalk/run_gauge.sh:5 \| #   off_carpet  (REACH_BEETLEWALK_V70=off: the packed boulders stop it, PROGRESS red) | STRONG |
| bfinvert_v66 | tests/v66bfinvert/g_bfinvert.gd | tests/v66bfinvert/g_bfinvert.gd:7 \| ##   OFFLINE  REACH_BFINVERT_V66=off (the PLAY_SAFE line): air_dy returns the caller's own dy untouched (V65) | STRONG |
| bfland_terrain_v66 | tests/v66bfflight/probe_seraph.gd | tests/v66bfflight/run_bfflight_tests.gd:1323 \| L.force("bfland_terrain_v66", false) | STRONG |
| bfmantle_v66 | tests/v66bfflight/probe_v8.gd | tests/v66bfflight/probe_v8.gd:698 \| ## FAILS: that is the red control in the game, run once with REACH_BFMANTLE_V66=off). | STRONG |
| bframpfit_v66 | tests/v66bfflight/run_bfflight_tests.gd | tests/v66rampfit/g_rampfit.gd:7 \| ##   OFFLINE REACH_BFRAMPFIT_V66=off (the PLAY_SAFE line): v9's line again (worst gap over 0.2 m) | STRONG |
| bisoncam_v70 | tests/v70bisoncam/probe_bisoncam.gd | tests/v70bisoncam/probe_bisoncam.gd:4 \| ## Reds: REACH_BISONCAM_V70=off (CENTRE, BARREL and INSIDE must fail: the bfcam shoulder pivot and turret sight). | STRONG |
| blastbudget_v70 | tests/v70ee1/ee1_gauge.gd | tests/v70ee1/ee1_gauge.gd:4 \| -- red: every EE1 env =off, the attack rows get through (FAIL) | SET |
| boltspeed_j80 | tests/j80/g_j80_soldiers.gd | tests/j80/g_j80_soldiers.gd:9 \| ## REDs: REACH_BOLTSPEED_R2=off -> INF rows FAIL; REACH_FIRERATE_R2=off -> CRAFT-ON + CRAFT-RATE FAIL; REACH_BOLTSPEED_J | STRONG |
| boltspeed_r2 | tests/j80/g_j80_soldiers.gd | tests/j80/g_j80_soldiers.gd:9 \| ## REDs: REACH_BOLTSPEED_R2=off -> INF rows FAIL; REACH_FIRERATE_R2=off -> CRAFT-ON + CRAFT-RATE FAIL; REACH_BOLTSPEED_J | STRONG |
| brainfixlag_v70 | tests/v70replay/replay_gauge.py | tests/v70replay/replay_gauge.py:10 \| Red: --control=off runs with REACH_BRAINFIXLAG_V70=off (the newest finished answers every tick): must read FAIL (seen 4  | STRONG |
| buycap_v70 | tests/v70netred2/g_netred2.gd | tests/v70netred2/g_netred2.gd:5 \| ## Covmap: joinrate_v70 heldcap_v70 pktcap_v70 pktrate_v70 buycap_v70 -- each red here is the same as its env off: | STRONG |
| c12safe_v70 | tests/v70c12safe/run.sh | tests/v70c12safe/run.sh:3 \| # Red: REACH_C12SAFE_V70=off tests/v70c12safe/run.sh -> 200+ errors, FAIL. | STRONG |
| cfgmigrate_v70 | tests/v70savesafe/g_savesafe.gd | tests/v70savesafe/g_savesafe.gd:186 \| REACH_CFGMIGRATE_V70=off: C1 rows FAIL (CRV04 C) | SET |
| chatrate_v70 | tests/v70ee1/ee1_gauge.gd | tests/v70ee1/ee1_gauge.gd:4 \| -- red: every EE1 env =off, the attack rows get through (FAIL) | SET |
| clearray_v68 | tests/operational/test_old_model.gd | tests/v68ff/test_freefall.gd:15 \| ##   fly   REACH_FREEFALL_CONTROL=sag (a hidden nose sag: NOSE-HANDSOFF); --set=weathervane=-1 (NOSE-HANDSOFF: the nose  | STRONG |
| cmdbudget_v70 | tests/v70cmdbudget/g_cmdbudget.gd | tests/v70cmdbudget/g_cmdbudget.gd:2 \| ## V70 CMDBUDGET gauge (cmdbudget_v70, CRV04 A item 2). Run: godot --headless --path . -s res://tests/v70cmdbudget/g_cmd | STRONG |
| craftgunsnd_v70 | tests/v70craftgunsnd/g_craftgunsnd.gd | tests/v70craftgunsnd/g_craftgunsnd.gd:14 \| ## Red: REACH_CRAFTGUNSND_V70=off -> AI / ghost shots on the 2D voice, -18 dB at 5000 m: CGS-AI, CGS-VUL, CGS-GHOST  | STRONG |
| crashbake_v66 | tests/v66/crash/test_crash.gd | tests/v66/crash/test_crash.gd:649 \| --control=nobake: BAKE-PLAYS FAIL | SET |
| dbmissilefx_v70 | tests/v70dbmissilefx/g_dbmissilefx.gd | tests/v70dbmissilefx/g_dbmissilefx.gd:9 \| ## Red: REACH_DBMISSILEFX_V70=off (MODEL, TRAIL, FADE fail: the old 1.6 / 6 m light and no trail; WARM still passes w | STRONG |
| deathsnd_v70 | tests/v70deathsnd/probe_deathsnd.gd | tests/v70deathsnd/probe_deathsnd.gd:14 \| ## Red control: REACH_DEATHSND_V70=off (DS-FALL, DS-STEP, DS-FIRE fail: 60 / s and 10 / s). | STRONG |
| desert_nospirit_v70 | tests/v70g19fix/test_capaim.gd | tests/v70g19fix/test_capaim.gd:19 \| # W10 (14 Dec, U6 gauge run "RED INERT"): desert_nospirit_v70 (ON) removes the Spirit from the desert, so with it on the | STRONG |
| desert_v66 | tests/v66desert/probe_board_all.gd | tests/v68moth/flylab_game.gd:17 \| var desert_v66 := false | STRONG |
| desfarall_v70 | tests/v70desfarall/desfarall.gd | tests/v70desfarall/desfarall.gd:9 \| ## --force-on: env on (the green arm while the data still ships OFF, MON_3). --control=off: env REACH_DESFARALL_V70=off  | STRONG |
| desfarcache_v66 | tests/v66desert/desfar_same.gd | tests/v66desert/desfar_same.gd:3 \| REACH_DESFARCACHE_CONTROL=skew must FAIL; BLIND headless (needs a player 75-300 m away): PC row Tue 15 Dec | GAP (cloud-blind red, PC Tue 15 Dec) |
| desnav_v66 | tests/golden/g_hit_damage.gd | fps/v66/desert/demo_desert.gd:28 \| no red by design: demo_desert.gd forces it on in play; the data flip is inert there | SET (no red by design: forced on in play) |
| deswalk_v66 | tests/golden/g_hit_damage.gd | tests/v66desert/run_all.sh:31 \| REACH_DESWALK_V66=off g fin_desk_nowalk --headless --fixed-fps 60 --script res://tests/v66desert/des_skirmish.gd -- --n= | STRONG |
| drbc12aft_v70 | tests/v69drbc12/probe_aftwalk.gd | tests/v69drbc12/probe_aftwalk.gd:5 \| ## Then W keeps going to the back wall: he stops at it (z < back wall + 0.3). Red control: REACH_DRBC12AFT_V70=off must  | STRONG |
| drbc12turret_v70 | tests/v69drbc12/probe_rearturret.gd | tests/v69drbc12/probe_rearturret.gd:6 \| ## Red control: REACH_DRBC12TURRET_V70=off must FAIL. | STRONG |
| drivepace_v70 | tests/v70ee1/ee1_gauge.gd | tests/v70ff1/ff1_gauge.gd:284 \| OS.set_environment("REACH_DRIVEPACE_V70", "off") | STRONG |
| driveseq_v70 | tests/v70driveseq/g_driveseq.gd | tests/v70driveseq/g_driveseq.gd:3 \| ## Run: godot --headless --path . -s res://tests/v70driveseq/g_driveseq.gd [-- red]   (red = REACH_DRIVESEQ_V70=off: the | STRONG |
| engglow_sockets_v68 | tests/engglow/gauge.gd | tests/v68engglowon/g_engglowon.gd:4 \| ## Red: REACH_ENGGLOW_SOCKETS_V68=off -> FLAG FAIL. Fiction: a video game. | STRONG |
| enginehold_v67 | tests/v67s4_fix/probe_enginehold.gd | tests/v67s4_fix/probe_enginehold.gd:5 \| ##   S4FIX-ENGINEHOLD  frames before the craft is 1 m up: load jumps (\|step\| > 0.25) <= 1 (the one spool-up), and the | STRONG |
| engoffsand_v70 | tests/v70engoffsand/ri_engoffsand.gd | tests/v70engoffsand/ri_engoffsand.gd:11 \| ## Red (must FAIL): --control=off or env REACH_ENGOFFSAND_V70=off ( engoff's own 3-feet rule; SAND never fills). | STRONG |
| fallguard_v70 | tests/v70fallguard/g_fallguard.gd | tests/v70fallguard/g_fallguard.gd:9 \| ## Red: REACH_FALLGUARD_V70=off -> FG-LOW and FG-FLATUNDER FAIL (the old absolute line). Exit 0 PASS / 1 FAIL. | STRONG |
| farsafe_v70 | tests/v70farsafe/g_farsafe.gd | tests/v70farsafe/g_farsafe.gd:2 \| ## J-20261214-19 FARSAFE gauge (farsafe_v70). Run: godot --headless --path . -s res://tests/v70farsafe/g_farsafe.gd [--  | STRONG |
| ff1fix_v70 | tests/v70ee1/ee1_gauge.gd | tests/v70ee1/ee1_gauge.gd:4 \| -- red: every EE1 env =off, the attack rows get through (FAIL) | SET |
| ff3mfix_v70 | tests/v70ff3m/g_ff3m.gd | tests/v70ff3m/g_ff3m.gd:7 \| ##   on  = data defaults (what ships), ff3mfix_v70 forced OFF = the red | STRONG |
| ffx02_bombard_fx_v66 | tests/v70bombardfx/g_bombardfx.gd | tests/v70bombardfx/g_bombardfx.gd:7 \| ## Red: REACH_FFX02_BOMBARD_FX_V66=off -> BF-1..3 FAIL (nothing built: the generic plume stays). Fiction: a video game.  | STRONG |
| firerate_r2 | tests/j80/g_j80_soldiers.gd | tests/j80/g_j80_soldiers.gd:9 \| ## REDs: REACH_BOLTSPEED_R2=off -> INF rows FAIL; REACH_FIRERATE_R2=off -> CRAFT-ON + CRAFT-RATE FAIL; REACH_BOLTSPEED_J | STRONG |
| flyinflags_v70 | tests/v70flyinflags/ri_flyinflags.gd | tests/v70flyinflags/ri_flyinflags.gd:8 \| ## PASS = all four. Red control: REACH_FLYINFLAGS_V70=off -> all four fail (the copy-paste; FF-2 because the old reset | STRONG |
| fogdark_v70 | tests/v70fogdark/fogdark.gd | tests/v70fogdark/fogdark.gd:3 \| ##   REACH_FOGDARK_V70=off (same)                                                             -> red: RINGS, LIGHT, TOGG | STRONG |
| followlan_v70 | tests/v70followlan/ri_followlan.gd | tests/v70followlan/ri_followlan.gd:10 \| ## PASS = all. Red control: REACH_FOLLOWLAN_V70=off -> no node, posts stay where called (MF-1/MF-2/MF-4 FAIL). | STRONG |
| friendline_v70 | tests/v70friendline/fl_on.gd | tests/v70friendline/fl_on.gd:3 \| ## Run: godot --headless --path . -s res://tests/v70friendline/fl_on.gd          (red: REACH_FRIENDLINE_V70=off in the e | STRONG |
| friendreact_v70 | tests/v70friendreact/friendreact.gd | tests/v70friendreact/friendreact.gd:2 \| ##   ON: every row PASS, exit 0.   REACH_FRIENDREACT_V70=off: DEATH, RESCORE, NEAR FAIL, exit 1 (the red). | STRONG |
| ftendline_v70 | tests/v70hookwire/g_hookwire.gd | tests/v70hookwire/g_hookwire.gd:4 \| ## Red: REACH_WRECKABOARD_V70=off REACH_FTENDLINE_V70=off in the env: WA1 and FT1 FAIL (no override here: data + env, as | STRONG |
| ftkkit_v70 | tests/v70ftkkit/ftk_gamestills.gd | tests/v70ftkkit/ftk_gamestills.gd:4 \| ## move between arms (only the shape drawn there), so run once with REACH_FTKKIT_V70=off and once =on. | STRONG |
| g5rifles_v68 | tests/v68g5rifles/probe_g5look.gd | tests/v68g5rifles/probe_g5look.gd:9 \| OFF with --expect=g5 FAILs | SET |
| geardead_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:9 \| ##   geardead_v70: red -- red=geardead, same as REACH_GEARDEAD_V70=off | STRONG |
| gearself_v66 | tests/v70gearself/ri_gearself.gd | tests/v70gearself/ri_gearself.gd:6 \| ##   SELF    craft 30 m up: the gear ray does NOT meet the craft's own floor (so it is not read as landed while hovering | STRONG |
| growcap_v70 | tests/v70growcap/g_growcap.gd | tests/v70growcap/g_growcap.gd:2 \| ## Switch growcap_v70 (env REACH_GROWCAP_V70); red arm: -- off (the module off; T2 run: 6 rows FAIL). [U-R3 covmap namin | STRONG |
| hawkfix_v70 | tests/v70hawkfix/probe_airstart_all.gd | tests/v70hawkfix/probe_airstart_all.gd:5 \| ## Red: REACH_HAWKFIX_V70=off (every AS-<id> must fail: parked on its pad). | STRONG |
| hawkfloat_v70 | tests/v70hawkfloat/probe_hawkfloat.gd | tests/v70hawkfloat/probe_hawkfloat.gd:18 \| ## Red: REACH_HAWKFLOAT_V70=off (NOFEET, PAD, SETTLE, PULSE, LIGHTS must fail; PRESS/THRUST/TAKEOFF/LAND/EXIT must s | STRONG |
| heatmap_v70 | tests/v70heatmap/heatmap.gd | tests/v70heatmap/heatmap.gd:3 \| ##   REACH_HEATMAP_V70=off (same)                                                             -> red: SEEN, DECAY, UPLOA | STRONG |
| heldatomic_v70 | tests/v70savesafe/g_savesafe.gd | tests/v70savesafe/g_savesafe.gd:186 \| REACH_HELDATOMIC_V70=off: C2 rows FAIL (CRV04 C) | SET |
| heldcap_v70 | tests/v70netred2/g_netred2.gd | tests/v70netred2/g_netred2.gd:5 \| ## Covmap: joinrate_v70 heldcap_v70 pktcap_v70 pktrate_v70 buycap_v70 -- each red here is the same as its env off: | STRONG |
| hellorate_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:3 \| ##   hellorate_v70: red -- red=hellorate, same as REACH_HELLORATE_V70=off | STRONG |
| hitbudget_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:7 \| ##   vhitbudget_v70: red -- red=vhitbudget, same as REACH_VHITBUDGET_V70=off | STRONG |
| hitcache_v66 | tests/v66hitcache/g_hitcache.gd | tests/v66hitcache/g_hitcache.gd:1 \| ## HITCACHE gauge (hitcache_v66, OFF backlog 14 Dec). Headless: godot --headless --path . --script res://tests/v66hitcac | STRONG |
| holdwalk_v70 | tests/v70holdwalk/run.sh | tests/v70holdwalk/hold_pair.gd:11 \| ## red: REACH_HOLDWALK_V70=off (both rows FAIL on cb14c736: the body stays at the spawn, the Dragonfly aims at the empty | STRONG |
| hostlost_v70 | tests/v70friendhost/g_friendhost.gd | tests/v70friendhost/g_friendhost.gd:3 \| -- red: HL1 FAIL | SET |
| hovercamlock_v70 | tests/v70hovercam/run.sh | tests/v70hovercam/run.sh:5 \| # Red: REACH_HOVERCAMLOCK_V70=off -> "mouse Y moves the camera not at all" NO (the camera swings 60 deg) -> FAIL. | STRONG |
| hoverground_v70 | tests/v70mon5/hoverbob.gd | tests/v70mon5/hoverbob.gd:6 \| ## climbs more than 3 m (y range) or jolts more than 20 m/s2 vertically; red REACH_HOVERGROUND_V70=off must FAIL. Fictio | STRONG |
| hudcache_v70 | tests/v70hudcache/ri_hudcache.gd | tests/v70hudcache/ri_hudcache.gd:10 \| ## PASS = all four. Red control: REACH_HUDCACHE_V70=off -> HC-1 and HC-3 fail. | STRONG |
| hudcentre_v66 | tests/v66hudc/probe_hudc.gd | tests/v66hudc/probe_hudc.gd:9 \| ## Arms: REACH_HUDCENTRE_V66=off (today: expect FAIL rows, the readout of the cause) and =on (every gun row PASS). | STRONG |
| hudpolish_v70 | tests/v70hudpolish/g_hudpolish.gd | tests/v70hudpolish/g_hudpolish.gd:3 \| ##   godot --headless --path . -s res://tests/v70hudpolish/g_hudpolish.gd [-- red]   (red = REACH_HUDPOLISH_V70=off: eve | STRONG |
| hurtswing_v70 | tests/v70hurtswing/hurtswing.gd | tests/v70hurtswing/hurtswing.gd:2 \| ##   ON: every row PASS, exit 0.   REACH_HURTSWING_V70=off: SWING, NUDGE, MOST FAIL, exit 1 (the red). | STRONG |
| inputclamp_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:11 \| ##   inputclamp_v70: red -- red=inputclamp, same as REACH_INPUTCLAMP_V70=off | STRONG |
| inputflood_v70 | tests/v70ee1/ee1_gauge.gd | tests/v70ff1/ff1_gauge.gd:436 \| OS.set_environment("REACH_INPUTFLOOD_V70", "off") | STRONG |
| inputkeep_v70 | tests/v70inputkeep/g_inputkeep.gd | tests/v70inputkeep/g_inputkeep.gd:2 \| ## MON_2 INPUTKEEP gauge (inputkeep_v70). Run: godot --headless --path . -s res://tests/v70inputkeep/g_inputkeep.gd [--  | STRONG |
| interpvis_v66 | tests/v70interpvis/ri_interpvis.gd | tests/v70interpvis/ri_interpvis.gd:5 \| ##   INTERP   physics interpolation on (the J-110 case, 1,552 vs 841 draws on foot): the gate opens.   Red: REACH_INTERP | STRONG |
| joinhit_v70 | tests/v70joinhit/g_joinhit.gd | tests/v70joinhit/g_joinhit.gd:6 \| ## Run: godot --headless --path . -s res://tests/v70joinhit/g_joinhit.gd [-- red]   (red = REACH_JOINHIT_V70=off: the le | STRONG |
| joinrate_v70 | tests/v70netred2/g_netred2.gd | tests/v70netred2/g_netred2.gd:5 \| ## Covmap: joinrate_v70 heldcap_v70 pktcap_v70 pktrate_v70 buycap_v70 -- each red here is the same as its env off: | STRONG |
| joinspawn_v70 | tests/v70joinspawn/joinspawn.gd | tests/v70joinspawn/joinspawn.gd:8 \| ## --control=off: env REACH_JOINSPAWN_V70=off: GAP stays frozen over the gap -> FAIL. Fiction: a video game. | STRONG |
| killcredit_v70 | tests/v70killcredit/g_killcredit.gd | tests/v70killcredit/g_killcredit.gd:4 \| ##   ON:  REACH_KILLCREDIT_V70=on  must PASS      red: default data (OFF) or REACH_KILLCREDIT_V70=off must FAIL | STRONG |
| killfeednet_v70 | tests/v70killfeednet/kf_pair.gd | tests/v70killfeednet/kf_pair.gd:7 \| ## Red: REACH_KILLFEEDNET_V70=off on all three -> FAIL (host rows "?", joiners get nothing). Fiction: a video game. Test | STRONG |
| lanbind_v70 | tests/v70lanbind/g_lanbind.gd | tests/v70lanbind/g_lanbind.gd:6 \| ## Run: tests/v70lanbind/run_pair.sh [off]. "off" = red (REACH_LANBIND_V70=off on both): LB2 binds nothing, LB3 joins. F | STRONG |
| lancerow_v70 | tests/v69stallflight/stallflight.gd | tests/v69stallflight/stallflight.gd:538 \| --craft=sabre --table --control=off: the Lance row is not laid over | SET |
| lightbolt_j80 | tests/j80/g_j80_soldiers.gd | tests/j80/g_j80_soldiers.gd:9 \| ## REDs: REACH_BOLTSPEED_R2=off -> INF rows FAIL; REACH_FIRERATE_R2=off -> CRAFT-ON + CRAFT-RATE FAIL; REACH_BOLTSPEED_J | STRONG |
| lightcap_v70 | tests/v68moth/gauge_moth.gd | tests/v68moth/gauge_moth.gd:2 \| ## Reds (RED R8, measured on 3b73c817, CRV17C/RED/R8/README.md): REACH_LIGHTCAP_V70=off -> zspeed FAIL (HOVER top 174.8  | STRONG |
| loadgate2_v70 | tests/v70loadgate2/loadgate2.gd | tests/v70loadgate2/loadgate2.gd:5 \| ##            lifted "done" at >= 4.0 s                                                 red (REACH_LOADGATE2_V70=off): l | STRONG |
| marinelan_v70 | tests/v70marinelan/ml_pair.gd | tests/v70marinelan/ml_pair.gd:8 \| ## red: REACH_MARINELAN_V70=off on both (the joiner makes them locally, the host never hears). Fiction: a video game. Te | STRONG |
| moralebreak_v70 | tests/v70moralebreak/moralebreak.gd | tests/v70moralebreak/moralebreak.gd:2 \| ##   ON: every row PASS, exit 0.   REACH_MORALEBREAK_V70=off: QUICK, LEADER, RALLY FAIL, exit 1 (the red). | STRONG |
| mothfx_v70 | tests/v70mothfx/probe_mothfx.gd | tests/v70mothfx/probe_mothfx.gd:8 \| ## Red: REACH_MOTHFX_V70=off (MF-SIZE, MF-BOOST and MF-TEX must fail). | STRONG |
| nearmiss_v70 | tests/v70nearmiss/nearmiss.gd | tests/v70nearmiss/nearmiss.gd:2 \| ##   ON: every row PASS, exit 0.   REACH_NEARMISS_V70=off: FLINCH, CAP, LEARN FAIL, exit 1 (the red). | STRONG |
| netcap_v70 | tests/v70netcap/g_netcap.gd | tests/v70netcap/g_netcap.gd:2 \| ## MON_2 item 3 unit gauge (netcap_v70). Fiction: a video game. Run: godot --headless --path . -s res://tests/v70netcap/ | STRONG |
| nocapaim_v70 | tests/v70g19fix/test_capaim.gd | tests/v70g19fix/test_capaim.gd:4 \| ## ON: no target id starts "cap_" (PASS). RED (REACH_NOCAPAIM_V70=off): "cap_spirit" is listed (FAIL). The Spirit is kep | STRONG |
| opseq_v70 | tests/v70opseq/g_opseq.gd | tests/v70opseq/g_opseq.gd:8 \| -- red (opseq off): OS2/OS3 FAIL | SET |
| orderrate_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:4 \| ##   orderrate_v70: red -- red=orderrate, same as REACH_ORDERRATE_V70=off | STRONG |
| padseam_v70 | tests/v70mon5/padaudit.gd | tests/v70mon5/padaudit.gd:2 \| ## padseam_v70 fill (via fps/v70/mon5/mon5.gd, so REACH_PADSEAM_V70=off gives none = the red). PADAUDIT_OFF shifts the g | STRONG |
| padspawn_v70 | tests/v70padspawn/probe_padspawn.gd | tests/v70padspawn/probe_padspawn.gd:8 \| ## Red: REACH_PADSPAWN_V70=off (PS-GROUND and PS-AIR must fail: "No free pad", as in G19). | STRONG |
| payloadmig_v70 | tests/v70savesafe/g_savesafe.gd | tests/v70savesafe/g_savesafe.gd:186 \| REACH_PAYLOADMIG_V70=off: C4-OLDER FAIL (CRV04 C) | SET |
| pelsite_open95_v66 | tests/v70pel95/g_pel95.gd | tests/v70pel95/g_pel95.gd:9 \| pel95 switches off: P95-1..4 FAIL | SET |
| pelsite_rear95_v68 | tests/v68wreck/probe_rear95.gd | tests/v70pel95/g_pel95.gd:9 \| ## Red: REACH_PELSITE_WRECK95_V66=off REACH_PELSITE_REAR95_V68=off -> P95-1..4 FAIL. Fiction: a video game. Test code on | STRONG |
| pelsite_wreck95_v66 | tests/v68wreck/probe_mouth95.gd | tests/v70pel95/g_pel95.gd:9 \| ## Red: REACH_PELSITE_WRECK95_V66=off REACH_PELSITE_REAR95_V68=off -> P95-1..4 FAIL. Fiction: a video game. Test code on | STRONG |
| perf_v61 | tests/v61perf/g_perf61.gd | tests/v61perf/g_perf61.gd:1 \| ## PERF61 unit gauge (perf_v61 ON, OFF backlog 14 Dec 2026). Headless: godot --headless --path . --script res://tests/v6 | STRONG |
| perfload_v70 | tests/v70perfload/run.sh | tests/v70perfload/run.sh:8 \| echo "-- red 1: REACH_PERFLOAD_V70=off (must FAIL)" | STRONG |
| pktcap_v70 | tests/v70netred2/g_netred2.gd | tests/v70netred2/g_netred2.gd:5 \| ## Covmap: joinrate_v70 heldcap_v70 pktcap_v70 pktrate_v70 buycap_v70 -- each red here is the same as its env off: | STRONG |
| pktrate_v70 | tests/v70netred2/g_netred2.gd | tests/v70netred2/g_netred2.gd:5 \| ## Covmap: joinrate_v70 heldcap_v70 pktcap_v70 pktrate_v70 buycap_v70 -- each red here is the same as its env off: | STRONG |
| pointsfresh_v70 | tests/v70pointsfresh/g_pointsfresh.gd | tests/v70pointsfresh/g_pointsfresh.gd:3 \| ##   REACH_POINTSFRESH_V70=off godot --headless --path <tree> -s res://tests/v70pointsfresh/g_pointsfresh.gd   (red:  | STRONG |
| rampwall_v70 | tests/v70mon5/rampwall_gauge.gd | tests/v70mon5/rampwall_gauge.gd:5 \| ## Red: REACH_RAMPWALL_V70=off must FAIL both. Fiction: a video game. | STRONG |
| recoilfeel_v66 | tests/v66gunlook/g_binds.gd | tests/v66gunlook/g_binds.gd:18 \| ## Reds: --control=off (REACH_TRACERS/ROTARY/SALVO/RECOILFEEL_V66=off: LIVE, FIRE FAIL); --control=wide (REACH_GUNLOOK_B | STRONG |
| renamelock_v70 | tests/v70ee1/ee1_gauge.gd | tests/v70ee1/ee1_gauge.gd:4 \| -- red: every EE1 env =off, the attack rows get through (FAIL) | SET |
| reqpoints_v70 | tests/v70reqpoints/ri_reqpoints.gd | tests/v70reqpoints/ri_reqpoints.gd:10 \| ## PASS = all three. Red control: REACH_REQPOINTS_V70=off -> RP-1 fails (the forged buy passes the points check, as tod | STRONG |
| respawnauth_v70 | tests/v70respawnauth/run_pair.sh | tests/v70respawnauth/run_pair.sh:3 \| # (REACH_RESPAWNAUTH_V70=off on both). Exit 0 = PASS. Logs /tmp/ra_host.log /tmp/ra_join.log. Fiction: a video game. | STRONG |
| ridgeline_v70 | tests/v70ridgeline/ridgeline.gd | tests/v70ridgeline/ridgeline.gd:2 \| ##   ON: every row PASS, exit 0.   REACH_RIDGELINE_V70=off: CREST, RANK, FLAT, DEPTH FAIL, exit 1 (the red). | STRONG |
| ringcover_v70 | tests/v70ringcover/ri_ringcover.gd | tests/v70ringcover/ri_ringcover.gd:81 \| OS.set_environment("REACH_RINGCOVER_V70", "off") | STRONG |
| ringstrip_v70 | tests/v70ringstrip/ringstrip_gauge.gd | tests/v70ringstrip/ringstrip_gauge.gd:3 \| ## every moved rock is off the spokes' 12 m strip and off any POI pad band. Red: REACH_RINGSTRIP_V70=off -> 0 moved - | STRONG |
| rockall_v70 | tests/v70rockall/rockall.gd | tests/v70rockall/rockall.gd:8 \| ## --force-on: env on (green arm while the data ships OFF until laptop timing). --control=off: env REACH_ROCKALL_V70=off | STRONG |
| rockcell_v70 | tests/v70rockcell/pop_compare.py | tests/v70rockcell/pop_compare.py:4 \| candidate TODAY (rockcell off) FAILs (hard pops) | SET |
| rockfade_v70 | tests/v70rockfade/ri_rockfade.gd | tests/v70rockfade/ri_rockfade.gd:13 \| ## PASS = ROCKS equal, NEAREST >= 900, MISS50 = 0, LOD0 <= 400, DRAWS mean <= 250. Red: REACH_ROCKFADE_V70=off (the 2,04 | STRONG |
| rockpal_v70 | tests/v70rockpal/ri_rockpal.gd | tests/v70rockpal/ri_rockpal.gd:7 \| ## Red: REACH_ROCKPAL_V70=off -> RP-1 FAIL; REACH_ROCKPAL_FIT=off -> RP-5 FAIL. Fiction: a video game. | STRONG |
| rockrange_v70 | tests/v70rockrange/rockrange_gauge.gd | tests/v70rockrange/rockrange_gauge.gd:10 \| ## Red: REACH_ROCKRANGE_V70=off -> RR-FAR FAIL. Fiction: a video game. | STRONG |
| rockvar_v70 | tests/v70rockvar/rockvar_gauge.gd | tests/v70rockvar/rockvar_gauge.gd:10 \| ## Red: REACH_ROCKVAR_V70=off -> RV-VARY and RV-TWIN FAIL. RV-MATCH red: REACH_FTKKIT_CONTROL=shift (FTK bodies 1 m off  | STRONG |
| rosteronly_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:2 \| ##   rosteronly_v70: red -- red=rosteronly, same as REACH_ROSTERONLY_V70=off | STRONG |
| rotary_v66 | tests/v66gunlook/g_binds.gd | tests/v66gunlook/g_binds.gd:162 \| var keys: Array = ["REACH_ROTARY_V66", "REACH_SALVO_V66"] if "--control=leak" in a else PLAY | STRONG |
| rotaryfire_v70 | tests/v66gunlook/g_binds.gd | tests/v66gunlook/g_binds.gd:16 \| ##   PLAYSAFE the PLAY_SAFE lines REACH_ROTARYFIRE_V70=off + REACH_SALVOFIRE_V70=off give today's gameplay back: no bind | STRONG |
| salvo_v66 | tests/v66gunlook/g_binds.gd | tests/v66gunlook/g_binds.gd:162 \| var keys: Array = ["REACH_ROTARY_V66", "REACH_SALVO_V66"] if "--control=leak" in a else PLAY | STRONG |
| salvobank_v70 | tests/v70salvoclaim/g_salvoclaim.gd | tests/v70salvoclaim/g_salvoclaim.gd:2 \| salvo claim switches off must FAIL | SET |
| salvoclaim_v70 | tests/v70salvoclaim/g_salvoclaim.gd | tests/v70salvoclaim/g_salvoclaim.gd:2 \| ## Run: godot --headless --path . -s res://tests/v70salvoclaim/g_salvoclaim.gd   (red: REACH_SALVOCLAIM_V70=off must FA | STRONG |
| salvofire_v70 | tests/v66gunlook/g_binds.gd | tests/v66gunlook/g_binds.gd:16 \| ##   PLAYSAFE the PLAY_SAFE lines REACH_ROTARYFIRE_V70=off + REACH_SALVOFIRE_V70=off give today's gameplay back: no bind | STRONG |
| scrapecrash_v70 | tests/v70scrapecrash/probe_scrape.gd | tests/v70scrapecrash/run_scrape.sh:3 \| # off = the red control: REACH_SCRAPECRASH_V70=off (every row must FAIL). | STRONG |
| seatcap_v70 | tests/v70seatcap/ri_seatcap.gd | tests/v70seatcap/ri_seatcap.gd:10 \| ## PASS = all four. Red control: REACH_SEATCAP_V70=off -> the 6th friend is refused "game is full (6/6 players)" (SC-1,  | STRONG |
| seatconfirm_v70 | tests/v70seatconfirm/g_seatconfirm.gd | tests/v70seatconfirm/g_seatconfirm.gd:2 \| ## V70 SEATCONFIRM gauge (seatconfirm_v70, CRV04 B extra; Gemini risk #7). Run: godot --headless --path . -s res://te | STRONG |
| seatgun_v70 | tests/v70ee1/ee1_gauge.gd | tests/v70ee1/ee1_gauge.gd:4 \| -- red: every EE1 env =off, the attack rows get through (FAIL) | SET |
| seatrole_v70 | tests/v70seatrole/g_seatrole.gd | tests/v70seatrole/g_seatrole.gd:3 \| ## Run: godot --headless --path . -s res://tests/v70seatrole/g_seatrole.gd [-- red]   (red = REACH_SEATROLE_V70=off) | STRONG |
| seatshadow_v70 | tests/v70seatshadow/seatshadow.gd | tests/v70seatshadow/seatshadow.gd:5 \| ## --control=off: seatshadow_v70 off (the old read of possession "current"): MINE must FAIL. Fiction: a video game. | STRONG |
| sessfresh_v70 | tests/v70sessfresh/g_sessfresh.gd | tests/v70sessfresh/g_sessfresh.gd:3 \| ##   REACH_SESSFRESH_V70=off godot ... -s res://tests/v70sessfresh/g_sessfresh.gd        (red: SF-NEWHOST + SF-CARRY + S | STRONG |
| settingsmerge_v70 | tests/v70settingsmerge/ri_settingsmerge.gd | tests/v70settingsmerge/ri_settingsmerge.gd:5 \| ## Red: REACH_SETTINGSMERGE_V70=off -> SM-1/SM-2 FAIL (the old rewrite wipes them). Fiction: a video game. | STRONG |
| sharecap_v70 | tests/v70sharecap/g_sharecap.gd | tests/v70sharecap/g_sharecap.gd:2 \| ## Switch sharecap_v70 (env REACH_SHARECAP_V70); red arm: -- off (Q1 FAIL, 3,000 kept). [U-R3 covmap naming line] | STRONG |
| shastamp_v70 | tests/v70saveblobsha/saveblobsha.gd | tests/v70saveblobsha/saveblobsha.gd:45 \| REACH_SHASTAMP_V70=off: C3-STAMP FAIL (CRV04 C) | SET |
| sightnative_v68 | tests/v70sightgate/run.sh | tests/v70sightgate/sightgate_gauge.gd:2 \| ## SIGHTGATE gauge (PC red item 4, 14 Dec 2026): sightnative_v68 must not reach a reach_sight see() that wraps the sp | STRONG |
| skyskip_v70 | tests/v70skyskip/g_skyskip.gd | tests/v70skyskip/g_skyskip.gd:2 \| ## Switch skyskip_v70 (env REACH_SKYSKIP_V70); red arms: run.sh red (margin 0: S1/S2 FAIL), REACH_SKYSKIP_CONTROL=churn  | STRONG |
| smallbudget_v70 | tests/v70ee1/ee1_gauge.gd | tests/v70ee1/ee1_gauge.gd:4 \| -- red: every EE1 env =off, the attack rows get through (FAIL) | SET |
| snapchunk_v70 | tests/v70snapchunk/g_snapchunk.gd | tests/v70snapchunk/g_snapchunk.gd:2 \| ## V70 SNAPCHUNK gauge (snapchunk_v70, CRV04 B item 1). Run: godot --headless --path . -s res://tests/v70snapchunk/g_sna | STRONG |
| soldierstore_v66 | tests/v66desert/probe_vulfly.gd | tests/v66cpp/store_hangar.gd:4 \| ## Red: env REACH_SOLDIERSTORE_V66=off (no store: STOREMIRROR FAIL). The harness's AI log is the A/B (ON vs off must be  | STRONG |
| spawnslide_v70 | tests/v70spawnslide/g_spawnslide.gd | tests/v70spawnslide/g_spawnslide.gd:5 \| -- off: W1 and W6 FAIL | SET |
| splashhit_v70 | tests/v70splashhit/g_splashhit.gd | tests/v70splashhit/g_splashhit.gd:6 \| ## Run: godot --headless --path . -s res://tests/v70splashhit/g_splashhit.gd [-- red]   (red = REACH_SPLASHHIT_V70=off:  | STRONG |
| squadbrain_v66 | tests/v66desert/des_skirmish.gd | tests/v66desert/des_skirmish.gd:4 \| REACH_SQUADBRAIN_V66=off: DESKIRMISH brains counters read 0 (squad_learned/used) | SET |
| squaddecide_v66 | tests/v66desert/des_skirmish.gd | tests/v66desert/des_skirmish.gd:4 \| REACH_SQUADDECIDE_V66=off: decide counters 0; inert until soldierstore_v66 ON | SET |
| squadowner_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:12 \| ##   squadowner_v70: red -- red=squadowner, same as REACH_SQUADOWNER_V70=off | STRONG |
| stallpair_v70 | tests/v70stallpair/g_stallpair.gd | tests/v70stallpair/g_stallpair.gd:4 \| ##   godot --headless --path . --script res://tests/v70stallpair/g_stallpair.gd        (red: REACH_STALLPAIR_V70=off mus | STRONG |
| stamptri_v70 | tests/v70stamptri/g_stamptri.gd | tests/v70stamptri/g_stamptri.gd:7 \| ## Red: REACH_STAMPTRI_V70=off (the old sum: base triangle + the patch's own bilinear grid): SURFACE FAIL (GG1 measured  | STRONG |
| stormq_v70 | tests/v70stormq/stormq.gd | tests/v70stormq/stormq.gd:3 \| ##   REACH_STORMQ_V70=off ... same command                                       -> red: WAIT, DROP, REAL FAIL, exit 1 ( | STRONG |
| stormvol_v70 | tests/v70mon5/stormvol_gauge.gd | tests/v70mon5/stormvol_gauge.gd:8 \| ## Red: REACH_STORMVOL_V70=off must FAIL SV-TURN, SV-FLY and SV-CLIMB. Fiction: a video game. | STRONG |
| strike_v69 | tests/v69strike/unit.gd | tests/v69strike/unit.gd:103 \| Strike.override["strike_v69"] = false | STRONG |
| strikepay_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:10 \| ##   strikepay_v70: red -- red=strikepay, same as REACH_STRIKEPAY_V70=off | STRONG |
| strikerange_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:13 \| ##   strikerange_v70: red -- red=strikerange, same as REACH_STRIKERANGE_V70=off | STRONG |
| survlegend_v70 | tests/v70wavesane/wavesane.gd | tests/v70wavesane/wavesane.gd:28 \| ## --red=legend (REACH_SURVLEGEND_V70=off: H5 must fail), --red=ceiling (ceiling 100: H7 must fail). | STRONG |
| survnet_v68 | tests/operational/test_old_model.gd | tests/v68_survnet/surv_pair.gd:50 \| OS.set_environment("REACH_SURVNET_V68", "off" if off else "on") | STRONG |
| survpick_v70 | tests/v70survpick/g_survpick.gd | tests/v70survpick/g_survpick.gd:10 \| ## Red: REACH_SURVPICK_V70=off (no picker, nothing sent: SP1 and SP7 fail, exit 1). | STRONG |
| survpool6_v70 | tests/v70wavesane/wavesane.gd | tests/v70wavesane/wavesane.gd:27 \| ## cap-check switch: H2 must fail). Both are seen failing in the handback logs. R2M reds: --red=pool (REACH_SURVPOOL6_V7 | STRONG |
| tacboard_v68 | tests/v70tacboard/ri_tacboard.gd | tests/v70tacboard/ri_tacboard.gd:10 \| ## Red: REACH_TACBOARD_V68=off REACH_TACPILOT_V68=off -> all three FAIL. | STRONG |
| tacbox_v67 | tests/v70tacbox/ri_tacbox.gd | tests/v70tacbox/ri_tacbox.gd:5 \| ##   TACBOX  box length with the shell <= 1.5 x the box without it.   Red: REACH_TACBOX_V67=off (the box takes the shell | STRONG |
| tacflyer_v70 | tests/v70tacflyer/tacflyer.gd | tests/v70tacflyer/tacflyer.gd:3 \| ##   REACH_TACFLYER_V70=off (same command)                                       -> red: LINE, FADE, MERGE, NEWEST, RESI | STRONG |
| tackey_v70 | tests/v70tackey/tackey.gd | tests/v70tackey/tackey.gd:3 \| ##   REACH_TACKEY_V70=off (same)                                                            -> red: PANEL, CLICK, KEYALT | STRONG |
| tacpilot_v68 | tests/operational/test_old_model.gd | tests/v70tacboard/ri_tacboard.gd:10 \| ## Red: REACH_TACBOARD_V68=off REACH_TACPILOT_V68=off -> all three FAIL. | STRONG |
| tankfp_v70 | tests/v70tankfp/run.sh | tests/v70tankfp/run.sh:4 \| #   RED: REACH_TANKFP_V70=off with the same command -> CENTRE, INSIDE, FRAME, BARREL, TOGGLE FAIL (bfcam's shoulder pivo | STRONG |
| tilecap_v70 | tests/v70tilecap/g_tilecap.gd | tests/v70tilecap/g_tilecap.gd:3 \| ##  T1 the shape cache stays within live tiles + cap + batch (on) -- off, it holds every tile visited (the red: REACH_TI | STRONG |
| tortfix_v70 | tests/v70tortfix/probe_tortfix.gd | tests/v70tortfix/probe_tortfix.gd:7 \| ## Reds: REACH_TORTFIX_V70=off (DRIVERGUN, GUNCAM and LIFT must fail, as in G19). | STRONG |
| tracer_r2 | tests/j50r2/probe_j50r2.gd | tests/j50r2/probe_j50r2.gd:11 \| ## Red control: REACH_J50_TRACER_R2=off (round 1's tracer) must FAIL NEEDLE and WISP. | STRONG |
| tracers_v66 | tests/v66gunlook/g_binds.gd | tests/v66gunlook/probe_gunlook.gd:8 \| switch off: its check FAILs (REACH_GUNLOOK_CONTROL) | SET |
| trebfan_v70 | tests/v70g19fix/test_fans.gd | tests/v70g19fix/test_fans.gd:6 \| ## RED (REACH_TREBFAN_V70=off): the rotors never move, FAIL. | STRONG |
| trebmissile_v70 | tests/v70trebmissile/g_trebmissile.gd | tests/v70trebmissile/g_trebmissile.gd:14 \| ## Red: REACH_TREBMISSILE_V70=off -> SALVO, ARC, SLOW, PLUME, BLAST fail. | STRONG |
| unpausecap_v66 | tests/v66pre/probe_pre.gd | tests/v66pre/probe_pre.gd:71 \| OS.get_environment("REACH_UNPAUSECAP_V66"), OS.get_environment("REACH_PRELOAD_CONTROL"), bar]) | STRONG |
| vboombudget_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:8 \| ##   vboombudget_v70: red -- red=vboombudget, same as REACH_VBOOMBUDGET_V70=off | STRONG |
| vehnet_v67 | tests/v67vehnet/veh_boom.gd | tests/v67vehnet/veh_pair.gd:24 \| OS.set_environment("REACH_VEHNET_V67", "off" if OS.get_environment("VEH_NET_MODE") == "off" else "on") | STRONG |
| vfirecheck_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:6 \| ##   vfirecheck_v70: red -- red=vfirecheck, same as REACH_VFIRECHECK_V70=off | STRONG |
| vhitbudget_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:7 \| ##   vhitbudget_v70: red -- red=vhitbudget, same as REACH_VHITBUDGET_V70=off | STRONG |
| viewcap_v70 | tests/v70netauth2/g_netauth2.gd | tests/v70netauth2/g_netauth2.gd:5 \| ##   viewcap_v70: red -- red=viewcap, same as REACH_VIEWCAP_V70=off | STRONG |
| vsnapchunk_v70 | tests/v70vsnapchunk/g_vsnapchunk.gd | tests/v70vsnapchunk/g_vsnapchunk.gd:1 \| ## V70 VSNAPCHUNK gauge (vsnapchunk_v70, CRV17C Q29). Run: godot --headless --path . -s res://tests/v70vsnapchunk/g_vsn | STRONG |
| walkinlan_v70 | tests/v70walkinlan/ri_walkinlan.gd | tests/v70walkinlan/ri_walkinlan.gd:9 \| ## PASS = all three. Red control: REACH_WALKINLAN_V70=off -> no order to the host; the joiner's own door runs (WL-1 FAIL | STRONG |
| widefront_v70 | tests/v70widefront/widefront.gd | tests/v70widefront/widefront.gd:3 \| ##   REACH_WIDEFRONT_V70=off (same command)                                         -> red: SPREAD and GAP FAIL, exit 1  | STRONG |
| wreckaboard_v70 | tests/v70hookwire/g_hookwire.gd | tests/v70hookwire/g_hookwire.gd:4 \| ## Red: REACH_WRECKABOARD_V70=off REACH_FTENDLINE_V70=off in the env: WA1 and FT1 FAIL (no override here: data + env, as | STRONG |
| zkeepsink_v70 | tests/v68moth/gauge_moth.gd | tests/v68moth/gauge_moth.gd:3 \| ##   REACH_ZKEEPSINK_V70=off -> zclimb FAIL (airspeed step 0.436 m/s + 7 sign flips at 60 Hz). Both ON = PASS. | STRONG |
