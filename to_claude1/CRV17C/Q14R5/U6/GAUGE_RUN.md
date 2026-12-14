# U6 gauge run: every v70 gauge + its red on REVIEW_STACK v1 (cloud, 14 Dec, written 19:54Z)

Tree: fec5a422 + REVIEW_STACK_on_fec5a422.diff (v1, 17:14Z) + U6, with cloud stand-ins (flat height_2m.r16, far_16m.r16, L3 native .so built on v3). Not the 20:30Z refresh.
Runner: tools in U6/runner/ (grun.py picks for each *_v70 switch in swreg the gauge covmap says carries its red, preferring tests/v70<stem>/; ON = header run line; red = the header's red arm, else REACH_<X>=off). Verdict = the gauge's own summary line, else exit code. 2 min cap, 3-5 gauges in parallel on 4 cores, so timing rows are not trustworthy here.

## Counts (175 switches)
{"OK": 108, "CLOUD-ART": 23, "TIMEOUT": 9, "ALLOW": 1, "REAL FAIL": 3, "NOT RUN": 1, "ARGS": 7, "ON ONLY": 2, "CLOUD-RIG": 7, "PAIR": 2, "NO GAUGE IN v1": 2, "TIMING": 2, "RED INERT": 1, "FIXED": 1, "OFF IN DATA": 1, "OK (rerun)": 4, "OK (new)": 1}

- **Verified (ON PASS + red FAIL): 108 by the runner + 4 rerun by hand + 1 new (stamptri) = 113.**
- **Fixed here: perid_v70** (U6_fix3_perid_gauge_vs_stallpair.diff, sha a2dd078f, tests only). The gauge planted a Hawk stall of 61, but stallpair_v70 (Costa 13:35Z, Ballista stall 40) replaced it. The gauge now pins stallpair off inside itself: PASS 0 bad, red REACH_PERID_V70=off FAIL 5 bad.
- **REAL FAIL, sent to the owner: seatrole/seatgun/ff1fix share tests/v70seatrole/g_seatrole.gd row A1.** "Lone Warthog DRIVER claims the pod" is paid heavy, want small (1 bad of 15). In airclaim.heavy_gun, ff1fix rocket_driver is false while seatrole is on, so the heavy comes from another branch.
- **OFF IN DATA: poolwarm_v70** is false in data/v70/crv17b_c2.json on the stack. Its gauge fails because the switch is off. NO-OFF rule: it needs ON or a written reason.
- **RED INERT: nocapaim_v70.** Its red (env off) still PASSes because desert_nospirit_v70 removed the Spirit, so there is no cap_ target left to aim at. The red needs nospirit off as well.
- **Owed PC/laptop (cloud can't): CLOUD-ART 23** (C12, Bastion/Mammoth, Titan Beetle, Badger, Tortoise, building glbs, sound files, raw pck), **CLOUD-RIG 7, PAIR 2** (two-process LAN gauges), **TIMEOUT 9** (long rows), **TIMING 2** (loadgate, stormwarm: wall-clock under load).
- **ARGS 7:** gauges that need an --arm or row the runner didn't give (g19fix flyinstay, flyinfar, lancerow, flyhitch, jetkeep, salvobank, stalltp). Not failures of the code; rows owed.

## Table
| switch | gauge | ON | red | class | note |
|---|---|---|---|---|---|
| aatgt_v70 | tests/v70aatgt/ri_aatgt.gd | PASS | FAIL | OK |  |
| aidiff_v70 | tests/v70aidiff/aidiff.gd | PASS | FAIL | OK |  |
| aifiremove_v70 | tests/v70aifiremove/aifiremove.gd | PASS | FAIL | OK |  |
| aigren_v70 | tests/v70aigren/aigren.gd | FAIL | FAIL | CLOUD-ART | all 5 behaviour rows PASS; FAIL only on the ERRORS row (12 engine errors = missing grenade_plasma.glb import) |
| aipulse_v70 | tests/v70aipulse/aipulse.gd | PASS | FAIL | OK |  |
| airbrake_v70 | tests/v70g19fix/test_g19fix.gd | FAIL | FAIL | CLOUD-ART | rerun --arm=brake: ON and off give the same 157.8/116.2 m/s, so the brake never acts on the cloud Drawbridge stand-in (C12 art missing). PC row owed |
| airclaim_v70 | tests/v70airclaim/ri_airclaim.gd | PASS | FAIL | OK |  |
| aitells_v70 | tests/v70aitells/aitells.gd | PASS | FAIL | OK |  |
| approvedsnd_v70 | tests/v70approvedsnd/g_playlog.gd | FAIL | FAIL | CLOUD-ART | 9-min rerun: CUT 0, GENERATED 0, plays 0: the sound files are gitignored and not in the cloud tree. PC row owed |
| basegunsnd_v70 | tests/v70basegunsnd/g_basegunsnd.gd | PASS | FAIL | OK |  |
| bastionaa_v70 | tests/v70bastion/g_bastion.gd | FAIL | FAIL | CLOUD-ART | no Bastion (Mammoth GB3 glbs not in this cloud tree) |
| bastiondrive_v70 | tests/v70bastion/g_bastion.gd | FAIL | FAIL | CLOUD-ART | no Bastion (Mammoth GB3 glbs) |
| bastionnav_v70 | tests/v70bastion/g_bastion.gd | FAIL | FAIL | CLOUD-ART | no Bastion (Mammoth GB3 glbs) |
| beaconfirst_v70 | tests/v70beaconfirst/ri_beaconfirst.gd | PASS | FAIL | OK |  |
| beaconpick_v70 | tests/v70beaconpick/g_beaconpick.gd | PASS | FAIL | OK |  |
| beetlewalk_v70 | tests/v70beetlewalk/bw_course.gd | FAIL | FAIL | CLOUD-ART | rig incomplete (Titan Beetle art) |
| bisoncam_v70 | tests/v70bisoncam/probe_bisoncam.gd | TIMEOUT | TIMEOUT | TIMEOUT | no verdict in 2 min, and the 9-min rerun was still running at hand-back. Long row: PC/laptop owed |
| blastbudget_v70 | tests/v70ee1/ee1_gauge.gd | PASS | PASS | OK | ee1_gauge red mode prints PASS when attacks get through (EE1GAUGE PASS attacks_through=14 mode=red) = red bites |
| blastq_v70 | tests/v70blastq/blastq.gd | PASS | FAIL | OK |  |
| boostfx_v70 | tests/v70boostfx/g_boostfx.gd | PASS | FAIL | OK |  |
| brainsafe_v70 | tests/v70a6fix/a6fix.gd | PASS | FAIL | OK |  |
| buyold_v70 | - | - | - | ALLOW | OFF inverted, deletion after tonight (Costa ruling 4) |
| camcast_v70 | tests/v70camcast/ri_camcast.gd | PASS | FAIL | OK |  |
| cfgmigrate_v70 | tests/v70savesafe/g_savesafe.gd | PASS | FAIL | OK |  |
| chatrate_v70 | tests/v70ee1/ee1_gauge.gd | PASS | PASS | OK | ee1_gauge red mode prints PASS when attacks get through (EE1GAUGE PASS attacks_through=14 mode=red) = red bites |
| chingunner_v70 | tests/v70chingun/probe_cg.gd | FAIL | FAIL | CLOUD-ART | Pelican/D77 chin gun art |
| coyoteboard_v70 | tests/v70board/g_family.gd | PASS | FAIL | OK |  |
| craftgunsnd_v70 | tests/v70craftgunsnd/g_craftgunsnd.gd | PASS | FAIL | OK |  |
| ctlrole_v70 | tests/v70gauge5/ri_ctlrole.gd | PASS | FAIL | OK |  |
| cutsync_v70 | tests/v70cuthitch/ri_cuthitch.gd | TIMEOUT | TIMEOUT | TIMEOUT | no verdict in 2 min, and the 9-min rerun was still running at hand-back. Long row: PC/laptop owed |
| dbmissilefx_v70 | tests/v70dbmissilefx/g_dbmissilefx.gd | PASS | FAIL | OK |  |
| dbstall50_v70 | tests/v69stallflight/stallflight.gd | FAIL | FAIL | CLOUD-ART | rerun --arm=slowlevel --control=stall50 / stall50red: both SKIP, the cloud Drawbridge (dropship) has no plane mode in this tree (C12 art). PC row owed |
| deadstop_v70 | tests/v70deadstop/deadstop.gd | PASS | FAIL | OK |  |
| deathsnd_v70 | tests/v70deathsnd/probe_deathsnd.gd | PASS | FAIL | OK |  |
| desert_nospirit_v70 | tests/v70nospirit/ri_nospirit.gd | PASS | FAIL | OK |  |
| desfarall_v70 | tests/v70desfarall/desfarall.gd | PASS | FAIL | OK |  |
| drbc12aft_v70 | tests/v69drbc12/probe_aftwalk.gd | FAIL | FAIL | CLOUD-ART | no C12 model (ADD3 art) |
| drbc12gear_v70 | tests/v69drbc12/probe_gear.gd | FAIL | FAIL | CLOUD-ART | no C12 model |
| drbc12onepane_v70 | tests/v69drbc12/vcycle.gd | FAIL | FAIL | CLOUD-ART | no C12 model |
| drbc12pit_v70 | tests/v69drbc12/probe_pit.gd | FAIL | FAIL | CLOUD-ART | no C12 model |
| drbc12turret_v70 | tests/v69drbc12/probe_rearturret.gd | FAIL | FAIL | CLOUD-ART | no C12 model |
| drivepace_v70 | tests/v70ee1/ee1_gauge.gd | PASS | PASS | OK | ee1_gauge red mode prints PASS when attacks get through (EE1GAUGE PASS attacks_through=14 mode=red) = red bites |
| driveseq_v70 | tests/v70driveseq/g_driveseq.gd | PASS | FAIL | OK |  |
| drivetop_v70 | tests/v70drivetop/ri_drivetop.gd | PASS | FAIL | OK |  |
| drivewall2_v70 | tests/v70drivewall/drivewall2.gd | PASS | FAIL | OK |  |
| drivewall_v70 | tests/v70drivewall/drivewall.gd | PASS | FAIL | OK |  |
| edgecapsbuilt_v70 | tests/v70capsplace/ri_capsplace.gd | FAIL | FAIL | CLOUD-ART | firebase building glbs missing (47 refusals) |
| engoff_v70 | tests/v70engoff/ri_engoff.gd | PASS | FAIL | OK |  |
| engoffsand_v70 | tests/v70engoffsand/ri_engoffsand.gd | PASS | FAIL | OK |  |
| farhitnow_v70 | tests/v70farhitnow/farhitnow_gauge.gd | TIMEOUT | TIMEOUT | TIMEOUT | no verdict in 2 min, and the 9-min rerun was still running at hand-back. Long row: PC/laptop owed |
| farsafe_v70 | tests/v70farsafe/g_farsafe.gd | PASS | FAIL | OK |  |
| ff1fix_v70 | tests/v70seatrole/g_seatrole.gd | FAIL | FAIL | REAL FAIL | same gauge and row as seatrole A1 |
| ff3mfix_v70 | - | - | - | NOT RUN | g_ff3m.gd arm on/fix: runner had no gauge (covmap missed it before fix 2) |
| flyhitch_v70 | tests/v70flyhitch/ri_flyhitch.gd | FAIL | FAIL | ARGS | ri_flyin needs a row name |
| flyinfar_v70 | tests/v70g19fix/probe_bodies.gd | NOVERDICT | NOVERDICT | ARGS | probe_bodies.gd prints no verdict line (diagnostic); real gauge test_g19fix --arm owed |
| flyinflags_v70 | tests/v70flyinflags/ri_flyinflags.gd | PASS | FAIL | OK |  |
| flyinstay_v70 | tests/v70g19fix/test_g19fix.gd | FAIL | FAIL | ARGS | test_g19fix.gd needs --arm=<arm>; PC/laptop row owed |
| fogdark_v70 | tests/v70fogdark/fogdark.gd | PASS | FAIL | OK |  |
| foldforce_v70 | tests/v70foldforce/g_foldforce.gd | PASS | FAIL | OK |  |
| followlan_v70 | tests/v70followlan/ri_followlan.gd | PASS | FAIL | OK |  |
| fps3drec_v70 | tests/v70fps3drec/ri_fps3drec.gd | FAIL | FAIL | CLOUD-ART | renders/recording rows need a display + art |
| friendline_v70 | tests/v70friendline/fl_on.gd | PASS | FAIL | OK |  |
| friendpack_v70 | tests/v70friendpack/ri_friendpack.gd | FAIL | FAIL | CLOUD-ART | no raw_bundle.pck in cloud |
| friendreact_v70 | tests/v70friendreact/friendreact.gd | PASS | FAIL | OK |  |
| frozenfix_v70 | tests/v70frozenfix/frozenfix.gd | PASS | FAIL | OK |  |
| ftendline_v70 | tests/v70hookwire/g_hookwire.gd | PASS | FAIL | OK |  |
| hawkfix_v70 | tests/v70hawkfix/probe_airstart_all.gd | PASS | FAIL | OK |  |
| hawkfloat_v70 | tests/v70hawkfloat/probe_hawkfloat.gd | PASS | TIMEOUT | ON ONLY | ON PASS; red run passed 9 min without ending (rerun still running at hand-back) |
| heatmap_v70 | tests/v70heatmap/heatmap.gd | PASS | FAIL | OK |  |
| heldatomic_v70 | tests/v70savesafe/g_savesafe.gd | PASS | FAIL | OK |  |
| heldtoken_v70 | tests/v70heldtoken/ri_heldtoken.gd | PASS | FAIL | OK |  |
| heli2once_v70 | tests/v70heli2once/heli2once.gd | PASS | FAIL | OK |  |
| hitbudget_v70 | tests/v70ee1/ee1_gauge.gd | PASS | PASS | OK | ee1_gauge red mode prints PASS when attacks get through (EE1GAUGE PASS attacks_through=14 mode=red) = red bites |
| hitfill_v70 | tests/v58/test_covkit.gd | FAIL | TIMEOUT | CLOUD-RIG | test_covkit watchdog: tools/soldier_kit/rig_check.py missing in this tree. PC row owed |
| holdwalk_v70 | tests/v70holdwalk/hold_pair.gd | FAIL | FAIL | PAIR | two-process LAN gauge (run.sh), single run says net off |
| hostlost_v70 | tests/v70friendhost/g_friendhost.gd | PASS | FAIL | OK |  |
| hovercamlock_v70 | tests/v70hovercam/run.sh | PASS | - | ON ONLY | run.sh, ON PASS; red arm not driven by the runner |
| hoverground_v70 | tests/v70mon5/hoverbob.gd | TIMEOUT | TIMEOUT | TIMEOUT | no verdict in 2 min, and the 9-min rerun was still running at hand-back. Long row: PC/laptop owed |
| hovernoboost_v70 | tests/v70hovernoboost/g_hovernoboost.gd | PASS | FAIL | OK |  |
| hudcache_v70 | tests/v70hudcache/ri_hudcache.gd | PASS | FAIL | OK |  |
| hudpolish_v70 | tests/v70hudpolish/g_hudpolish.gd | PASS | FAIL | OK |  |
| hurtswing_v70 | tests/v70hurtswing/hurtswing.gd | PASS | FAIL | OK |  |
| inputflood_v70 | tests/v70ee1/ee1_gauge.gd | PASS | PASS | OK | ee1_gauge red mode prints PASS when attacks get through (EE1GAUGE PASS attacks_through=14 mode=red) = red bites |
| inputkeep_v70 | tests/v70inputkeep/g_inputkeep.gd | PASS | FAIL | OK |  |
| jetkeep_v70 | tests/v70veltrace/veltrace_gauge.gd | FAIL | FAIL | ARGS | veltrace gauge needs REACH_VELTRACE=1 |
| joinhit_v70 | tests/v70joinhit/g_joinhit.gd | PASS | FAIL | OK |  |
| joinspawn_v70 | tests/v70joinspawn/joinspawn.gd | PASS | FAIL | OK |  |
| killcredit_v70 | tests/v70killcredit/g_killcredit.gd | PASS | FAIL | OK |  |
| killfeednet_v70 | tests/v70killfeednet/kf_pair.gd | TIMEOUT | TIMEOUT | TIMEOUT | no verdict in 2 min, and the 9-min rerun was still running at hand-back. Long row: PC/laptop owed |
| lancerow_v70 | tests/v69stallflight/stallflight.gd | FAIL | FAIL | ARGS | stallflight.gd needs --arm; not rerun in time |
| lancetick_v70 | tests/v70lancetick/lancetick.gd | PASS | FAIL | OK |  |
| lightcap_v70 | - | - | - | NO GAUGE IN v1 | gauge_moth rows; reds measured in RED R8 (cloud lab), not rerun |
| loadgate2_v70 | tests/v70loadgate2/loadgate2.gd | PASS | FAIL | OK |  |
| loadgate_v70 | tests/v70loadgate/loadgate.gd | FAIL | FAIL | TIMING | cap/stall rows are wall-clock; failed twice with 4-5 gauges in parallel on 4 cores (EARLY stalled 1.0 s at 2.5 s). Needs a quiet machine: PC/laptop row owed |
| longray_v70 | tests/v70longray/ri_longray.gd | PASS | FAIL | OK |  |
| marinelan_v70 | tests/v70marinelan/ri_marinelan.gd | PASS | FAIL | OK |  |
| mergecap_v70 | tests/v70mergecap/mergecap.gd | PASS | FAIL | OK |  |
| moralebreak_v70 | tests/v70moralebreak/moralebreak.gd | PASS | FAIL | OK |  |
| mothfx_v70 | tests/v70mothfx/probe_mothfx.gd | PASS | FAIL | OK |  |
| n18_v70 | tests/v70n18/n18_switch.gd | PASS | FAIL | OK |  |
| navbakesafe_v70 | tests/v70navbakesafe/ri_navbakesafe.gd | PASS | FAIL | OK |  |
| nearmiss_v70 | tests/v70nearmiss/nearmiss.gd | PASS | FAIL | OK |  |
| netcap_v70 | tests/v70netcap/g_netcap.gd | PASS | FAIL | OK |  |
| netlast_v70 | tests/v70a6fix/a6fix.gd | PASS | FAIL | OK |  |
| nocapaim_v70 | tests/v70g19fix/test_capaim.gd | PASS | PASS | RED INERT | red REACH_NOCAPAIM_V70=off still PASS: desert_nospirit_v70 removed the Spirit, so no cap_ target exists to aim at. Gauge red needs nospirit off too |
| packsign_v70 | tests/v70packsign/ri_packsign.gd | FAIL | FAIL | CLOUD-ART | no raw_bundle.pck in cloud (friend pack is a PC/laptop build) |
| padseam_v70 | tests/v70mon5/padaudit.gd | TIMEOUT | TIMEOUT | TIMEOUT | no verdict in 2 min, and the 9-min rerun was still running at hand-back. Long row: PC/laptop owed |
| padspawn_v70 | tests/v70padspawn/probe_padspawn.gd | FAIL | FAIL | CLOUD-ART | PS-GROUND: Badger (Cobra) art missing, spawns at origin (known cloud trap) |
| payloadmig_v70 | tests/v70savesafe/g_savesafe.gd | PASS | FAIL | OK |  |
| perfload_v70 | tests/v70perfload/ri_perfload.gd | PASS | FAIL | OK |  |
| perid_v70 | tests/v70perid/g_perid.gd | FAIL | FAIL | FIXED | gauge planted hawk stall 61 but stallpair_v70 (Costa 13:35Z, Ballista stall 40) replaced it -> FAIL. Fix 3 pins stallpair off inside this gauge only: PASS 0 bad, red REACH_PERID_V70=off FAIL 5 bad |
| poolwarm_v70 | tests/v70poolwarm/g_poolwarm.gd | FAIL | FAIL | OFF IN DATA | data/v70/crv17b_c2.json has poolwarm_v70 false on the stack: the gauge runs with the switch off. NO-OFF rule: needs ON or a written reason |
| poseguard_v70 | tests/v70poseguard/poseguard.gd | PASS | FAIL | OK |  |
| poseskip_v70 | tests/v70poseskip/poseskip.gd | PASS | FAIL | OK |  |
| rampwall_v70 | tests/v70mon5/rampwall_gauge.gd | TIMEOUT | TIMEOUT | TIMEOUT | no verdict in 2 min, and the 9-min rerun was still running at hand-back. Long row: PC/laptop owed |
| reapcap_v70 | tests/v70reapcap/reapcap.gd | PASS | FAIL | OK |  |
| remotewatch_v70 | tests/v70remotewatch/ri_remotewatch.gd | FAIL | FAIL | CLOUD-RIG | joiner lands at y -50 (cloud flat stand-in ground); laptop/PC row owed |
| renamelock_v70 | tests/v70ee1/ee1_gauge.gd | PASS | PASS | OK | ee1_gauge red mode prints PASS when attacks get through (EE1GAUGE PASS attacks_through=14 mode=red) = red bites |
| reqpoints_v70 | tests/v70reqpoints/ri_reqpoints.gd | PASS | FAIL | OK |  |
| respawnsync_v70 | tests/v70respawnsync/ri_respawnsync.gd | FAIL | FAIL | PAIR | two-process LAN gauge, single run says net off |
| ridgeline_v70 | tests/v70ridgeline/ridgeline.gd | PASS | FAIL | OK |  |
| ringcover_v70 | tests/v70ringcover/ri_ringcover.gd | PASS | FAIL | OK |  |
| ringstrip_v70 | tests/v70ringstrip/ringstrip_gauge.gd | FAIL | FAIL | CLOUD-RIG | moved 0/744: ringstrip moves rocks only through the bake (J-27 note); cloud has no ring bake |
| rockall_v70 | tests/v70rockall/rockall.gd | PASS | FAIL | OK |  |
| rockcell_v70 | tests/v70rockcell/ri_rockcell.gd | NOVERDICT | NOVERDICT | OK (rerun) | render gauge: lavapipe + xvfb-run, vulkan: ON PASS (shadow 1221 vs 1229 px), red REACH_ROCKCELL_CONTROL=lightcam FAIL RC-4 (0 px) |
| rockfade_v70 | tests/v70rockfade/ri_rockfade.gd | PASS | FAIL | OK |  |
| rockrange_v70 | tests/v70rockrange/rockrange_gauge.gd | TIMEOUT | TIMEOUT | TIMEOUT | no verdict in 2 min, and the 9-min rerun was still running at hand-back. Long row: PC/laptop owed |
| rockvar_v70 | tests/v70rockvar/rockvar_gauge.gd | FAIL | FAIL | CLOUD-RIG | rock rows need the PC TIMING_TERRAIN row (stays with PC) |
| rotaryfire_v70 | tests/v66gunlook/g_binds.gd | PASS | FAIL | OK |  |
| salvobank_v70 | tests/v70salvoclaim/g_salvoclaim.gd | PASS | PASS | ARGS | runner picked g_salvoclaim.gd (salvoclaim's red: REACH_SALVOCLAIM_V70=off FAIL 4 bad, verified); salvobank's own red not identified in time |
| salvoclaim_v70 | tests/v70salvoclaim/g_salvoclaim.gd | PASS | FAIL | OK |  |
| salvofire_v70 | tests/v66gunlook/g_binds.gd | PASS | FAIL | OK |  |
| saveblobsha_v70 | tests/v70saveblobsha/saveblobsha.gd | PASS | FAIL | OK |  |
| scrapecrash_v70 | tests/v70scrapecrash/run_scrape.sh | FAIL | - | CLOUD-ART | run_scrape.sh flight film rig; PC/laptop row |
| seatbool_v70 | tests/v70seatbool/g_seatbool.gd | PASS | PASS | OK (rerun) | red REACH_SEATBOOL_V70=off with want=on: FAIL rows=8 (verified) |
| seatconfirm_v70 | tests/v70seatconfirm/g_seatconfirm.gd | PASS | FAIL | OK |  |
| seatgun_v70 | tests/v70seatrole/g_seatrole.gd | FAIL | FAIL | REAL FAIL | same gauge and row as seatrole A1 |
| seatrace_v70 | tests/v70seatrace/seatrace.gd | PASS | FAIL | OK |  |
| seatrole_v70 | tests/v70seatrole/g_seatrole.gd | FAIL | FAIL | REAL FAIL | A1 'lone Warthog DRIVER claims the pod' paid heavy, want small (also fails ff1fix/seatgun rows: same gauge). airclaim.heavy_gun gives the driver a heavy gun on the stack; ff1fix rocket_driver is off when seatrole is on, so the source is elsewhere (salvo/hog row). Sent to the stack thread for the seatrole/airclaim owner |
| seatshadow_v70 | tests/v70seatshadow/seatshadow.gd | PASS | FAIL | OK |  |
| settingsmerge_v70 | tests/v70settingsmerge/ri_settingsmerge.gd | PASS | FAIL | OK |  |
| sharecap_v70 | tests/v70sharecap/g_sharecap.gd | PASS | FAIL | OK |  |
| shastamp_v70 | tests/v70savesafe/g_savesafe.gd | PASS | FAIL | OK |  |
| shellair_v70 | tests/v70shellair/shellair.gd | PASS | PASS | OK (rerun) | red REACH_SHELLAIR_CONTROL=nocraft: FAIL gate_on (verified) |
| sightcast_v70 | tests/v70sightcast/sightcast_gauge.gd | PASS | FAIL | OK |  |
| smallbudget_v70 | tests/v70ee1/ee1_gauge.gd | PASS | PASS | OK | ee1_gauge red mode prints PASS when attacks get through (EE1GAUGE PASS attacks_through=14 mode=red) = red bites |
| snapchunk_v70 | tests/v70snapchunk/g_snapchunk.gd | PASS | FAIL | OK |  |
| sootshare_v70 | tests/v70sootshare/g_sootlineage.gd | PASS | FAIL | OK |  |
| splashhit_v70 | tests/v70splashhit/g_splashhit.gd | PASS | FAIL | OK |  |
| stallpair_v70 | tests/v70stallpair/g_stallpair.gd | PASS | FAIL | OK |  |
| stalltp_v70 | tests/v70hawkfix/probe_hawkfix.gd | PASS | PASS | ARGS | runner picked probe_hawkfix (its red is REACH_HAWKFIX_V70); stalltp red is in stallflight --arm, not rerun |
| stamptri_v70 | - | - | - | OK (new) | tests/v70stamptri/g_stamptri.gd (fix 2): ON PASS 4/4, red FAIL |
| stormq_v70 | tests/v70stormq/stormq.gd | PASS | FAIL | OK |  |
| stormvol_v70 | tests/v70mon5/stormvol_gauge.gd | PASS | FAIL | OK |  |
| stormwarm_v70 | tests/v70stormwarm/ri_stormwarm.gd | FAIL | PASS | TIMING | frame-time probe: one 53.5 ms frame after the strike with 5 gauges in parallel; red also PASS so the probe cannot tell under load. Quiet-machine row owed |
| survadmit_v70 | tests/v70survadmit/survadmit.gd | FAIL | FAIL | CLOUD-RIG | AIRHOLD launched false / RUN peak 140: dropship + nav bins in cloud; PC row owed |
| survnet_noguns_v70 | tests/v70noguns/ri_noguns.gd | PASS | FAIL | OK |  |
| survremote_v70 | tests/v70survremote/ri_survremote.gd | PASS | FAIL | OK |  |
| tacflyer_v70 | tests/v70tacflyer/tacflyer.gd | PASS | FAIL | OK |  |
| tackey_v70 | tests/v70tackey/tackey.gd | PASS | FAIL | OK |  |
| tacsort_v70 | tests/v70tacsort/ri_tacsort.gd | PASS | FAIL | OK |  |
| tankfp_v70 | tests/v70tankfp/run.sh | TIMEOUT | - | TIMEOUT | no verdict in 2 min, and the 9-min rerun was still running at hand-back. Long row: PC/laptop owed |
| tokenkick_v70 | tests/v70gauge5/ri_tokenkick.gd | PASS | FAIL | OK |  |
| tortfix_v70 | tests/v70tortfix/probe_tortfix.gd | FAIL | FAIL | CLOUD-ART | Tortoise needs its VDMG collision glb |
| trebfan_v70 | tests/v70g19fix/test_fans.gd | FAIL | FAIL | CLOUD-ART | Trebuchet E2 scene has no FAN_ROTOR nodes in cloud (art) |
| trebmissile_v70 | tests/v70trebmissile/g_trebmissile.gd | PASS | FAIL | OK |  |
| vsnapchunk_v70 | tests/v70vsnapchunk/g_vsnapchunk.gd | PASS | FAIL | OK |  |
| vstate_v70 | tests/v70vsync/ri_vsync.gd | FAIL(rc-6) | FAIL | CLOUD-RIG | ri_vsync aborts rc -6 (native .so built on v3, not this stack); PC row owed |
| vsync8_v70 | tests/v70vsync/ri_vsync.gd | FAIL(rc-6) | FAIL | CLOUD-RIG | same ri_vsync abort rc -6 |
| walkinlan_v70 | tests/v70walkinlan/ri_walkinlan.gd | FAIL | FAIL | CLOUD-ART | 'Not on the menu: bastion' (Bastion art missing so it is not buyable in cloud) |
| widefront_v70 | tests/v70widefront/widefront.gd | PASS | FAIL | OK |  |
| wreckaboard_v70 | tests/v70hookwire/g_hookwire.gd | PASS | FAIL | OK |  |
| wreckdig_v70 | tests/v70wreckdig/test_wreckdig.gd | PASS | PASS | OK (rerun) | red REACH_WRECKDIG_V70=off with --want=on: FAIL switch off (verified) |
| wreckfloor_v70 | tests/v70cov/g_wreckfloor.gd | PASS | FAIL | OK |  |
| zkeepsink_v70 | - | - | - | NO GAUGE IN v1 | gauge_moth rows; reds measured in RED R8, not rerun |

Logs: U6/gauge_logs.tar.gz (one file per switch and arm, first line = exact command + env).
