# V70 switch register (generated, do not edit by hand)

Written by `python -I tools/v70/swdoc/swdoc.py write` from data/v70/swreg.json and the tree (data/**/*.json flags, fps/client/sim .gd env readers, tests/). Rerun after any switch change; `swdoc.py check` is RED when this file is stale. Fiction: a video game.

PLAY_SAFE input: `PLAY_SAFE_fec5a422_full.bat`

Status / PC row input: OFF backlog STATUS.md first lines (`OFF`)

## Counts

| what | count |
|---|---|
| registered switches | 1013 |
| v70 switches registered | 182; v70 ON in data (registered or not) 175 |
| v70 ON with no test dir naming it | 6 |
| v70 ON with no env reader found | 0 |
| v70 ON with no PLAY_SAFE off line | 7 |
| register default differs from data now | 40 |
| in data, NOT registered (swreg RED) | 0 |
| registered, no longer in data | 0 |
| control arms / code kept | 112 / 3 |

## In data but not registered (the swreg gate's RED rows; add with `swreg.py seed`)

none

## V70 switches

| switch | default (reg) | data now | data file | env reader | tests | PLAY_SAFE | job | owner | born / expires | status / PC row |
|---|---|---|---|---|---|---|---|---|---|---|
| aatgt_v70 | ON | ON | data/v70/survremote.json | fps/v70/survremote/survremote.gd | tests/v70aatgt, tests/v70netpair | off line | CRV17 | Claude1 | 70 / 73 | - |
| aidiff_v70 | ON | ON | data/v70/aidiff.json | fps/v70/aidiff/aidiff.gd | tests/v70aibench, tests/v70aidiff | off line | AIR-01 | Claude2 | 70 / 73 | - |
| aifiremove_v70 | ON | ON | data/v70/aifiremove.json | fps/v70/aifiremove/aifiremove.gd | tests/v70aibench, tests/v70aifiremove | off line | AIR-01 | Claude2 | 70 / 73 | 2026-12-14T15:50Z aifiremove_v70 + aigren_v70 ON DONE cloud: gauges PASS (aigren ERRORS = missing grenade art in cloud) / reds FAIL, golden ... |
| aigren_v70 | ON | ON | data/v70/aigren.json | fps/v70/aigren/aigren.gd | tests/v70aibench, tests/v70aigren, tests/v70aitells | off line | AIR-01 | Claude2 | 70 / 73 | 2026-12-14T15:50Z aigren_v70 ON with aifiremove_v70: see ../aifiremove_v70/ |
| aipulse_v70 | ON | ON | data/v70/aipulse.json | fps/v70/aipulse/aipulse.gd | tests/v70aibench, tests/v70aipulse | off line | AIR-01 | Claude2 | 70 / 73 | - |
| airbrake_v70 | ON | ON | data/v70/g19fix.json | fps/v70/g19fix/g19fix.gd | tests/v70g19fix | off line |  | Claude1 | 70 / 73 | - |
| airclaim_v70 | ON | ON | data/v70/airclaim.json | fps/v70/airclaim/airclaim.gd | tests/crv17c, tests/v70airclaim, tests/v70ff1 | off line | CRV17C M1 | Claude1 | 70 / 73 | - |
| aitells_v70 | ON | ON | data/v70/aitells.json | fps/v70/aitells/aitells.gd | tests/v70aibench, tests/v70aitells | off line | AIR-01 | Claude2 | 70 / 73 | - |
| approvedsnd_v70 | ON | ON | data/v70/approvedsnd.json | fps/v70/approvedsnd/approvedsnd.gd | tests/v70approvedsnd | off line | J-20261214-06 | Claude1 | 70 / 73 | - |
| basegunsnd_v70 | ON | ON | data/v70/basegunsnd.json | fps/v70/basegunsnd/basegunsnd.gd | tests/v70basegunsnd, tests/v70craftgunsnd | off line | Q28 | Claude2 | 70 / 73 | - |
| bastionaa_v70 | ON | ON | data/v70/bastion.json | fps/v70/bastion/bastion.gd | tests/v70bastion | off line |  | Claude2 | 70 / 73 | 14:50Z bastion trio ON (data+swreg diff on fec5a422), gauge 15/16 PASS, each red FAILS; D8 rider gap (LAN joiner on deck not carried), PC D8... |
| bastiondrive_v70 | ON | ON | data/v70/bastion.json | fps/v70/bastion/bastion.gd | tests/v70bastion | off line |  | Claude2 | 70 / 73 | 14:50Z bastion trio ON (data+swreg diff on fec5a422), gauge 15/16 PASS, each red FAILS; D8 rider gap (LAN joiner on deck not carried), PC D8... |
| bastionnav_v70 | ON | ON | data/v70/bastion.json | fps/v70/bastion/bastion.gd | tests/v70bastion | off line |  | Claude2 | 70 / 73 | 14:50Z bastion trio ON (data+swreg diff on fec5a422), gauge 15/16 PASS, each red FAILS; D8 rider gap (LAN joiner on deck not carried), PC D8... |
| beaconfirst_v70 | ON | ON | data/v70/beaconfirst.json | fps/v70/beaconfirst/beaconfirst.gd | tests/v70beaconfirst | off line | CRV17C A2 | Claude1 | 70 / 73 | - |
| beaconpick_v70 | ON | ON | data/v70/beaconpick.json | fps/v70/beaconpick/beaconpick.gd | tests/v70beaconpick | off line | MON_2 | Claude1 | 70 / 73 | - |
| beetlewalk_v70 | ON | ON | data/v70/beetlewalk.json | fps/v70/beetlewalk/beetlewalk.gd | tests/v70beetlewalk | off line | V70 BEETLEWALK (Costa 14 Dec 12 | Claude2 | 70 / 73 | - |
| bisoncam_v70 | ON | ON | data/v70/bisoncam.json | fps/v70/bisoncam/bisoncam.gd | tests/v70bisoncam | off line |  | Claude1 | 70 / 73 | - |
| blastbudget_v70 | ON | ON | data/v70/blastbudget.json | fps/v70/blastbudget/blastbudget.gd | tests/v70ee1, tests/v70ff1 | off line | CRV17C | Claude1 | 70 / 73 | - |
| blastq_v70 | ON | ON | data/v70/blastq.json | fps/v70/blastq/blastq.gd | tests/v70blastq | off line | CRV17B | Claude1 | 70 / 73 | - |
| boostfx_v70 | ON | ON | data/v70/crv17b_c2.json | fps/v70/c2b/boostfx.gd | tests/v70bombardfx, tests/v70boostfx | off line | CRV17B | Claude1 | 70 / 73 | - |
| brainsafe_v70 | ON | ON | data/v70/a6fix.json | (composed) fps/v70/a6fix/a6fix.gd | tests/v70a6fix | exempt (must stay ON) | CRV17C A6 | Claude1 | 70 / 73 | - |
| buyold_v70 | OFF | OFF | data/v58/req.json | (composed) fps/v58/loader.gd +1 | none | REACH_BUYOLD_V70=on | REQ1 | Claude1 | 70 / 73 | 14:16Z buyold_v70: STAYS OFF (inverted switch; Costa 13 Dec ruling hides old cards; retire 2 rows after buynew build played) |
| camcast_v70 | ON | ON | data/v70/camcast.json | fps/v70/camcast/camcast.gd | tests/v70camcast | off line | CRV17C F5 | Claude1 | 70 / 73 | - |
| cfgmigrate_v70 | ON | ON | data/v70/cfgmigrate.json | fps/v70/savesafe/sw.gd | none | off line | CRV04 C1 | Claude2 | 70 / 73 | - |
| chatrate_v70 | ON | ON | data/v70/chatrate.json | fps/v70/chatrate/chatrate.gd | tests/v70ee1, tests/v70ff1 | off line | CRV17C | Claude1 | 70 / 73 | - |
| chingunner_v70 | ON | ON | data/v70/chingunner.json | fps/v70/chingun/chingun.gd | tests/v70chingun, tests/v70ff3m | off line | V70 CHINGUNNER (Costa 13 Dec 2026 16 | Claude1 | 70 / 73 | - |
| coyoteboard_v70 | ON | ON | data/v70/crv17b_c2.json | (composed) fps/v70/c2b/flags.gd | tests/v58, tests/v70board | off line | CRV17B | Claude1 | 70 / 73 | - |
| craftgunsnd_v70 | ON | ON | data/v70/craftgunsnd.json | fps/v70/craftgunsnd/craftgunsnd.gd | tests/v70craftgunsnd | off line | Q28 | Claude2 | 70 / 73 | - |
| crv11_safecfg | ON | ON | data/v70/crv17.json | fps/v70/crv/cfg11.gd | tests/crv17, tests/v70oldsave | off line |  | Claude1 | 70 / 73 | - |
| crv13_hangarstrip | ON | ON | data/v70/crv17.json | fps/v70/crv/hangarstrip13.gd | tests/crv17b, tests/v70oldsave, tests/v70z1 | off line |  | Claude1 | 70 / 73 | - |
| crv16_desertroute | ON | ON | data/v70/crv17.json | (composed) fps/v70/crv/crv.gd | tests/v58 | off line |  | Claude1 | 70 / 73 | - |
| crv17c_e2_airhit | ON | ON | data/v70/crv17.json | (composed) fps/v70/crv/crv.gd | tests/crv17c, tests/v70salvoclaim | off line |  | Claude1 | 70 / 73 | - |
| crv17c_e7_snaponce | ON | ON | data/v70/crv17.json | (composed) fps/v70/crv/crv.gd | tests/crv17c | off line |  | Claude1 | 70 / 73 | - |
| crv17c_f1_stalecap | ON | ON | data/v70/crv17.json | (composed) fps/v70/crv/crv.gd | tests/crv17c | off line |  | Claude1 | 70 / 73 | - |
| crv17c_f6_sweepfast | ON | ON | data/v70/crv17.json | (composed) fps/v70/crv/crv.gd | tests/crv17c | off line |  | Claude1 | 70 / 73 | - |
| ctlrole_v70 | ON | ON | data/v70/ctlrole.json | fps/v70/ctlrole/ctlrole.gd | tests/v70gauge5 | off line | CRV17C K5 | Claude1 | 70 / 73 | - |
| cutsync_v70 | ON | ON | data/v67/dropin.json | fps/v70/cutsync/cutsync.gd | tests/v70cuthitch | off line | T26 | Claude1 | 70 / 73 | - |
| dbmissilefx_v70 | ON | ON | data/v70/dbmissilefx.json | fps/v70/dbmissilefx/dbmissilefx.gd | tests/v70dbmissilefx | off line |  | Claude2 | 70 / 73 | - |
| dbstall50_v70 | ON | ON | data/v70/dbstall50.json | fps/v70/dbstall50/dbstall50.gd | tests/v69stallflight | off line | CRV17C B5 | Claude1 | 70 / 73 | - |
| deadstop_v70 | ON | ON | data/v70/deadstop.json | fps/v68/fortturret/fortturret.gd +1 | tests/v70deadstop | off line | CRV17 | Claude1 | 70 / 73 | - |
| deathsnd_v70 | ON | ON | data/v70/deathsnd.json | fps/v70/deathsnd/deathsnd.gd | tests/v70deathsnd | off line | Q28 | Claude2 | 70 / 73 | - |
| desert_nospirit_v70 | ON | ON | data/v70/desert_nospirit.json | fps/v70/nospirit/nospirit.gd | tests/v70nospirit | off line | J-20261214-01 | Claude1 | 70 / 73 | - |
| desfarall_v70 | OFF | ON (reg OFF) | data/v70/desfarall.json | fps/v70/desfarall/desfarall.gd | tests/v70desfarall | off line | CRV17B | Claude1 | 70 / 73 | 2026-12-14T14:38Z DONE desfarall_v70 ON (data), gauge PASS from data, red FAIL; PC LAN frame row owed |
| drbc12aft_v70 | ON | ON | data/v69/drbc12.json | fps/v69/drbc12/drbc12.gd | tests/v69drbc12 | MISSING | DRBC12 | Claude1 | 70 / 73 | - |
| drbc12gear_v70 | ON | ON | data/v69/drbc12.json | fps/v69/drbc12/drbc12.gd | tests/v69drbc12 | MISSING | DRBC12 | Claude1 | 70 / 73 | - |
| drbc12onepane_v70 | ON | ON | data/v69/drbc12.json | fps/v69/drbc12/drbc12.gd | tests/v69drbc12 | MISSING | DRBC12 | Claude1 | 70 / 73 | - |
| drbc12pit_v70 | ON | ON | data/v69/drbc12.json | fps/v69/drbc12/drbc12.gd | tests/v69drbc12, tests/v70c12pit | MISSING | DRBC12 | Claude1 | 70 / 73 | - |
| drbc12turret_v70 | ON | ON | data/v69/drbc12.json | fps/v69/drbc12/drbc12.gd | tests/v69drbc12 | MISSING | DRBC12 | Claude1 | 70 / 73 | - |
| drivepace_v70 | ON | ON | data/v70/drivepace.json | fps/v70/drivepace/drivepace.gd | tests/v70ee1, tests/v70ff1 | off line | CRV17C | Claude1 | 70 / 73 | - |
| driveseq_v70 | ON | ON | data/v70/driveseq.json | (composed) fps/v70/driveseq/driveseq.gd | tests/v70driveseq | off line | CRV17C | Claude1 | 70 / 73 | - |
| drivetop_v70 | ON | ON | data/v70/survremote.json | (composed) fps/v70/survremote/survremote.gd | tests/v70drivetop | off line | CRV17 | Claude1 | 70 / 73 | - |
| drivewall2_v70 | ON | ON | data/v70/drivewall2.json | fps/v70/drivewall2/drivewall2.gd | tests/v70drivewall | off line | CRV17C M8 | Claude1 | 70 / 73 | - |
| drivewall_v70 | ON | ON | data/v70/drivewall.json | fps/v70/drivewall/drivewall.gd | tests/v70drivewall | off line | CRV17C E1 | Claude1 | 70 / 73 | - |
| edgecapsbuilt_v70 | ON | ON | data/v68/edgecaps/edgecaps.json | fps/v68/edgecaps/edgecaps.gd | tests/v70capsplace | off line | CRV17 | Claude1 | 70 / 73 | - |
| engoff_v70 | ON | ON | data/v70/engoff.json | fps/v70/engoff/engoff.gd | tests/v70engoff, tests/v70engoffsand | off line | V70 ENGOFF (engoff_v70) | Claude1 | 70 / 73 | - |
| engoffsand_v70 | ON | ON | data/v70/engoffsand.json | fps/v70/engoffsand/engoffsand.gd | tests/v70engoffsand | off line |  | Claude1 | 70 / 73 | - |
| farhitnow_v70 | ON | ON | data/v70/farhitnow.json | fps/v70/farhitnow/farhitnow.gd | tests/v70farhitnow | off line | CRV17C F4 | Claude1 | 70 / 73 | - |
| farsafe_v70 | ON | ON | data/v70/farsafe.json | fps/v70/farsafe/farsafe.gd | tests/v70farsafe | off line | J-20261214-19 | Claude1 | 70 / 73 | - |
| ff1fix_v70 | ON | ON | data/v70/ff1fix.json | (composed) fps/v70/ff1fix/ff1fix.gd | tests/v70ee1, tests/v70ff1 | off line | CRV17C | Claude1 | 70 / 73 | - |
| ff3mfix_v70 | ON | ON | data/v70/ff3mfix.json | fps/v70/ff3mfix/ff3mfix.gd | tests/v70ff3m | off line | J-20261214-41 | Claude1 | 70 / 73 | - |
| flyhitch_v70 | ON | ON | data/v70/flyhitch.json | fps/v70/flyhitch/flyhitch.gd | tests/v70gauge5 | off line | FLYHITCH_V70 (switch for the fly-in hitc | Claude1 | 70 / 73 | - |
| flyinfar_v70 | ON | ON | data/v70/g19fix.json | fps/v70/g19fix/g19fix.gd | tests/v70g19fix | off line |  | Claude1 | 70 / 73 | - |
| flyinflags_v70 | ON | ON | data/v70/flyinflags.json | fps/v70/flyinflags/flyinflags.gd | tests/operational, tests/v70flyinflags | off line |  | Claude1 | 70 / 73 | - |
| flyinstay_v70 | ON | ON | data/v70/g19fix.json | fps/v70/g19fix/g19fix.gd | tests/v70g19fix | off line |  | Claude1 | 70 / 73 | - |
| fogdark_v70 | ON | ON | data/v70/fogdark.json | fps/v70/fogdark/fogdark.gd | tests/v70fogdark, tests/v70tacmap | off line |  | Claude2 | 70 / 73 | - |
| foldforce_v70 | ON | ON | data/v70/crv17b_c2.json | (composed) fps/v70/c2b/flags.gd | tests/v70foldforce | off line | CRV17B | Claude1 | 70 / 73 | - |
| followlan_v70 | ON | ON | data/v70/followlan.json | fps/v70/followlan/followlan.gd | tests/v70followlan, tests/v70marinelan | off line |  | Claude1 | 70 / 73 | - |
| fps3drec_v70 | ON | ON | data/v70/fps3drec.json | fps/v70/fps3drec/fps3drec.gd | tests/v70fps3drec | off line | CRV17 | Claude1 | 70 / 73 | - |
| friendline_v70 | OFF | ON (reg OFF) | data/v70/friendline.json | fps/v70/friendline/friendline.gd | tests/v70friendhost, tests/v70friendline | off line | MON_2 | Claude1 | 70 / 73 | 2026-12-14T14:22Z friendline_v70 ON (data flip + gauge tests/v70friendline/fl_on.gd PASS, red env off FAIL bad=2; cost <=2.3 us per Marine s... |
| friendpack_v70 | ON | ON | data/v70/friendpack.json | fps/v70/friendpack/friendpack.gd | tests/v70friendpack | off line | CRV-02 | Claude1 | 70 / 73 | - |
| friendreact_v70 | ON | ON | data/v70/friendreact.json | fps/v70/friendreact/friendreact.gd | tests/v70friendreact, tests/v70i132bench | off line |  | Claude2 | 70 / 73 | - |
| frozenfix_v70 | ON | ON | data/v70/frozenfix.json | fps/v70/frozenfix/frozenfix.gd | tests/v70frozenfix, tests/v70joinspawn | off line | CRV17C A4 | Claude1 | 70 / 73 | - |
| ftendline_v70 | ON | ON | data/v70/hookwire.json | fps/v70/hookwire/hookwire.gd | tests/v70hookwire | off line | CRV17C | Claude2 | 70 / 72 | - |
| hawkfix_v70 | OFF | ON (reg OFF) | data/v70/hawkfix.json | fps/v70/hawkfix/hawkfix.gd | tests/v70hawkfix | off line |  | Claude1 | 70 / 73 | hawkfix_v70: ALREADY FLIPPED ON by the Hawk thread: CRV17C/HAWKBEETLE/HAWK/J30_FLIP_hawkfix_all_mothfx_on_fec5a422.diff (hawkfix_v70 false -... |
| hawkfloat_v70 | ON | ON | data/v70/hawkfloat.json | fps/v70/hawkfloat/hawkfloat.gd | tests/v70hawkfloat | off line |  | Claude2 | 70 / 72 | - |
| heatmap_v70 | ON | ON | data/v70/heatmap.json | fps/v70/heatmap/heatmap.gd | tests/v70heatmap, tests/v70tacmap | off line |  | Claude2 | 70 / 73 | - |
| heldatomic_v70 | ON | ON | data/v70/heldatomic.json | fps/v70/savesafe/sw.gd | none | off line | CRV04 C2 | Claude2 | 70 / 73 | - |
| heldtoken_v70 | ON | ON | data/v70/heldtoken.json | fps/v70/heldtoken/heldtoken.gd | tests/v70ff3m, tests/v70fuzz, tests/v70heldtoken +1 | off line | CRV-02 | Claude1 | 70 / 73 | - |
| heli2once_v70 | ON | ON | data/v70/heli2once.json | fps/v70/heli2once/heli2once.gd | tests/v70heli2once | off line | CRV17 | Claude1 | 70 / 73 | - |
| hitbudget_v70 | ON | ON | data/v70/hitbudget.json | fps/v70/hitbudget/hitbudget.gd | tests/v70ee1, tests/v70ff1 | off line | CRV17C | Claude1 | 70 / 73 | - |
| hitfill_v70 | ON | ON | data/v70/hitfill.json | (composed) fps/v70/hitfill/hitfill.gd | tests/v58 | data-only (R-T30-28) |  | Claude1 | 70 / 73 | - |
| holdwalk_v70 | ON | ON | data/v70/holdwalk.json | fps/v70/holdwalk/holdwalk.gd | tests/v70holdwalk | off line | J-20261214-20 | Claude1 | 70 / 73 | - |
| hostlost_v70 | ON | ON | data/v70/hostlost.json | fps/v70/hostlost/hostlost.gd | tests/v70friendhost | off line | MON_2 | Claude1 | 70 / 73 | - |
| hovercamlock_v70 | ON | ON | data/v67/flightctl.json | fps/v67/flightctl/flightctl.gd | tests/v70hovercam | MISSING |  | Claude2 | 70 / 73 | - |
| hoverground_v70 | ON | ON | data/v70/mon5.json | (composed) fps/v70/mon5/mon5.gd | tests/v70mon5 | off line | MON_5 | Claude1 | 70 / 73 | - |
| hovernoboost_v70 | ON | ON | data/v70/hovernoboost.json | fps/v70/hovernoboost/hovernoboost.gd | tests/v70hovernoboost | off line | CRV17C | Claude1 | 70 / 73 | - |
| hudcache_v70 | ON | ON | data/v70/hudcache.json | fps/v70/hudcache/hudcache.gd | tests/operational, tests/v70hudcache | off line |  | Claude1 | 70 / 73 | - |
| hudpolish_v70 | ON | ON | data/v70/hudpolish.json | fps/v70/hudpolish/hudpolish.gd | tests/v70hudpolish | off line | QUEUE_NEXT refill | Claude2 | 70 / 73 | - |
| hurtswing_v70 | ON | ON | data/v70/hurtswing.json | fps/v70/hurtswing/hurtswing.gd | tests/v70hurtswing, tests/v70i132bench | off line |  | Claude2 | 70 / 73 | - |
| inputflood_v70 | ON | ON | data/v70/inputflood.json | fps/v70/inputflood/inputflood.gd | tests/v70ee1, tests/v70ff1 | off line | CRV17C | Claude1 | 70 / 73 | - |
| inputkeep_v70 | ON | ON | data/v70/inputkeep.json | fps/v70/inputkeep/inputkeep.gd | tests/v70inputkeep | off line | MON_2 | Claude1 | 70 / 73 | - |
| jetkeep_v70 | ON | ON | data/v70/jetkeep.json | fps/v70/jetkeep/jetkeep.gd | tests/v70veltrace | off line | CRV17C F11 | Claude1 | 70 / 73 | - |
| joinhit_v70 | ON | ON | data/v70/joinhit.json | (composed) fps/v70/joinhit/joinhit.gd | tests/v70ff3m, tests/v70joinhit, tests/v70splashhit | off line | MON_2 | Claude1 | 70 / 73 | - |
| joinspawn_v70 | ON | ON | data/v70/joinspawn.json | fps/v70/joinspawn/joinspawn.gd | tests/v70joinspawn | off line | MON_3 | Claude1 | 70 / 73 | - |
| killcredit_v70 | ON | ON | data/v70/killcredit.json | fps/v70/killcredit/killcredit.gd | tests/v69dmg, tests/v70ff3m, tests/v70hostbench +1 | off line | CRV17C | Claude1 | 70 / 73 | - |
| killfeednet_v70 | ON | ON | data/v70/killfeednet.json | fps/v70/killfeednet/killfeednet.gd | tests/v70ff3m, tests/v70killfeednet | off line | KILLFEEDNET (killfeednet_v70, REFILL 19  | Claude1 | 70 / 73 | - |
| lancerow_v70 | ON | ON | data/v70/g19fix.json | (composed) fps/v70/g19fix/g19fix.gd | tests/v69stallflight | off line |  | Claude1 | 70 / 73 | - |
| lancetick_v70 | ON | ON | data/v70/lancetick.json | fps/v66/lance/guns.gd +1 | tests/v70lancetick | off line | CRV17 | Claude1 | 70 / 73 | - |
| lightcap_v70 | ON | ON | data/v70/lightcap.json | fps/v70/lightcap/lightcap.gd | none | off line | V70 LIGHTCAP (RED R8, 14 Dec 2026, Claud | Claude1 | 70 / 73 | - |
| loadgate2_v70 | ON | ON | data/v70/loadgate2.json | fps/v70/loadgate2/loadgate2.gd | tests/v70loadgate2 | off line | MON_3 | Claude1 | 70 / 73 | - |
| loadgate_v70 | ON | ON | data/v70/loadgate.json | fps/v70/loadgate/loadgate.gd | tests/v70loadgate, tests/v70loadgate2 | off line | CRV17C F2 | Claude1 | 70 / 73 | - |
| longray_v70 | ON | ON | data/v70/longray.json | fps/v70/longray/longray.gd | tests/v70longray | off line | CRV17C F7 | Claude1 | 70 / 73 | - |
| marinelan_v70 | ON | ON | data/v70/marinelan.json | fps/v70/marinelan/marinelan.gd | tests/v70ff3m, tests/v70followlan, tests/v70marinelan +1 | off line |  | Claude1 | 70 / 73 | - |
| mergecap_v70 | ON | ON | data/v70/mergecap.json | fps/v70/mergecap/mergecap.gd | tests/v70mergecap | off line | CRV17B | Claude1 | 70 / 73 | - |
| moralebreak_v70 | ON | ON | data/v70/moralebreak.json | fps/v70/moralebreak/moralebreak.gd | tests/v70i132bench, tests/v70moralebreak | off line |  | Claude2 | 70 / 73 | - |
| mothfx_v70 | OFF | ON (reg OFF) | data/v70/mothfx.json | fps/v70/mothfx/mothfx.gd | tests/v70mothfx | off line |  | Claude1 | 70 / 73 | 2026-12-14T14:40Z DONE mothfx_v70 ON (data): probe PASS from data; red FAIL on MF-TEX only (cloud Moth never reaches top speed: SIZE/BOOST r... |
| n18_v70 | OFF | OFF | data/v70/n18.json | fps/v66/desert/storm/storm_view.gd +2 | tests/v70n18 | off line | N18 | Claude1 | 70 / 73 | 2026-12-14T16:14:20Z DATE: deciding laptop row runs Tue 15 Dec 2026 (laptop timing slot); PASS -> ON same day, FAIL -> arm removed Wed 16 De... |
| navbakesafe_v70 | ON | ON | data/v70/navbakesafe.json | fps/v70/navbakesafe/navbakesafe.gd | tests/v70navbakesafe | off line | CRV-02 | Claude1 | 70 / 73 | - |
| nearmiss_v70 | ON | ON | data/v70/nearmiss.json | fps/v70/nearmiss/nearmiss.gd | tests/v70i132bench, tests/v70nearmiss | off line |  | Claude2 | 70 / 73 | - |
| netcap_v70 | ON | ON | data/v70/netcap.json | fps/v70/netcap/netcap.gd | tests/v70netcap | off line | MON_2 | Claude2 | 70 / 73 | 2026-12-14T14:42Z netcap_v70 ON DONE cloud: diff (data + swreg), unit PASS/red FAIL, pair ON <=70 vs OFF 1,191, golden unchanged, PLAY_SAFE ... |
| netlast_v70 | ON | ON | data/v70/a6fix.json | (composed) fps/v70/a6fix/a6fix.gd | tests/v70a6fix, tests/v70snapprev | off line | CRV17C A6 | Claude1 | 70 / 73 | - |
| nocapaim_v70 | ON | ON | data/v70/g19fix.json | (composed) fps/v70/g19fix/g19fix.gd | tests/v70g19fix | off line |  | Claude1 | 70 / 73 | - |
| packsign_v70 | OFF | OFF | data/v70/packsign.json | fps/v70/packsign/packsign.gd | tests/v70packsign | - |  | Claude1 | 70 / 73 | 2026-12-14T14:25Z packsign_v70 STAYS OFF: reach_build cuts ship no raw_bundle.pck.sha256/pin (ON would refuse the PC's own bundle). Deciding... |
| padseam_v70 | ON | ON | data/v70/mon5.json | fps/v70/mon5/mon5.gd | tests/v70mon5 | off line | MON_5 | Claude1 | 70 / 73 | - |
| padspawn_v70 | ON | ON | data/v70/padspawn.json | fps/v70/padspawn/padspawn.gd | tests/v70padspawn | off line |  | Claude1 | 70 / 73 | - |
| payloadmig_v70 | ON | ON | data/v70/payloadmig.json | fps/v70/savesafe/sw.gd | none | off line | CRV04 C4 | Claude2 | 70 / 73 | - |
| perfload_v70 | ON | ON | data/v70/perfload.json | fps/v70/perfload/perfload.gd | tests/v70perfload | off line | V70 PERFLOAD (perfload_v70) | Claude2 | 70 / 73 | - |
| perid_v70 | ON | ON | data/v70/crv17b_c2.json | (composed) fps/v70/c2b/flags.gd | tests/v70gauge5, tests/v70perid | off line | CRV17B | Claude1 | 70 / 73 | - |
| poolwarm_v70 | OFF | OFF | data/v70/crv17b_c2.json | fps/v70/c2b/poolwarm.gd | tests/v70poolwarm | - | CRV17B | Claude1 | 70 / 73 | 2026-12-14T16:14:20Z DATE: deciding laptop row runs Tue 15 Dec 2026 (laptop timing slot); PASS -> ON same day, FAIL -> arm removed Wed 16 De... |
| poseguard_v70 | ON | ON | data/v70/poseguard.json | fps/v70/poseguard/poseguard.gd | tests/v70poseguard | off line | CRV17B | Claude1 | 70 / 73 | - |
| poseskip_v70 | ON | ON | data/v70/poseskip.json | fps/v70/poseskip/poseskip.gd | tests/v70poseskip | off line | CRV17B | Claude1 | 70 / 73 | - |
| rampwall_v70 | ON | ON | data/v70/mon5.json | (composed) fps/v70/mon5/mon5.gd | tests/v70mon5 | off line | MON_5 | Claude1 | 70 / 73 | - |
| reapcap_v70 | ON | ON | data/v70/reapcap.json | fps/v70/reapcap/reapcap.gd | tests/v70reapcap | off line | CRV17 | Claude1 | 70 / 73 | - |
| remotewatch_v70 | ON | ON | data/v70/remotewatch.json | fps/v70/remotewatch/remotewatch.gd | tests/v70inputkeep, tests/v70remotewatch, tests/v70snapchunk | off line | CRV17C A1 | Claude1 | 70 / 73 | - |
| renamelock_v70 | ON | ON | data/v70/renamelock.json | fps/v70/renamelock/renamelock.gd | tests/v70ee1, tests/v70ff1 | off line | CRV17C | Claude1 | 70 / 73 | - |
| reqpoints_v70 | ON | ON | data/v70/reqpoints.json | fps/v70/reqpoints/reqpoints.gd | tests/v70killcredit, tests/v70reqpoints | off line | CRV17C | Claude1 | 70 / 73 | - |
| respawnsync_v70 | ON | ON | data/v70/respawnsync.json | fps/v70/respawnsync/respawnsync.gd | tests/v70respawnsync | off line | CRV17C B2 | Claude1 | 70 / 73 | - |
| ridgeline_v70 | ON | ON | data/v70/ridgeline.json | fps/v70/ridgeline/ridgeline.gd | tests/v70ridgeline, tests/v70widefront | off line |  | Claude2 | 70 / 73 | - |
| ringcover_v70 | ON | ON | data/v70/ringcover.json | fps/v70/ringstrip/ringstrip.gd +1 | tests/v70ringbake, tests/v70ringcover, tests/v70rockcell | off line | Q2 | Claude1 | 70 / 73 | - |
| ringstrip_v70 | ON | ON | data/v70/ringstrip.json | fps/v70/ringstrip/ringstrip.gd | tests/v70ringbake, tests/v70ringstrip, tests/v70rockcell | off line | J-20261214-27 | Claude1 | 70 / 73 | - |
| rockall_v70 | OFF | ON (reg OFF) | data/v70/rockall.json | fps/v70/rockall/rockall.gd | tests/v70rockall | off line | MON_3 | Claude1 | 70 / 73 | 14:18Z rockall_v70 ON (data), gauge PASS / red FAIL, PLAY_SAFE line to add, PC LAN frame row owed |
| rockcell_v70 | ON | ON | data/v70/rockcell.json | fps/v70/rockcell/rockcell.gd | tests/v70rockcell, tests/v70rockrange | off line | CRV17C | Claude1 | 70 / 73 | - |
| rockfade_v70 | ON | ON | data/v70/rockfade.json | fps/v70/rockfade/rockfade.gd | tests/v70rockcell, tests/v70rockfade | off line | CRV17C N2 | Claude1 | 70 / 73 | - |
| rockrange_v70 | OFF | OFF | data/v70/rockrange.json | fps/v70/rockrange/rockrange.gd | tests/v70rockrange | - | J-20261214-21 | Claude1 | 70 / 73 | 14:51Z rockrange_v70: STAYS OFF: frame cost, PC TIMING_TERRAIN_S1S2 T0/T1 row tonight 14 Dec or Tue 15 Dec; ON diff ready |
| rockvar_v70 | OFF | OFF | data/v70/rockvar.json | fps/v70/rockvar/rockvar.gd | tests/v70rockvar | - | J-20261214-22 | Claude1 | 70 / 73 | 14:51Z rockvar_v70: STAYS OFF: gauge rig-blind in cloud, PC rockvar gauge + T2 row tonight 14 Dec or Tue 15 Dec; ON diff ready |
| rotaryfire_v70 | ON | ON | data/v66/gunlook.json | fps/v66/gunlook/rotary.gd | tests/v66gunlook | off line | J-20261128-97 | Claude2 | 70 / 73 | - |
| salvobank_v70 | ON | ON | data/v70/salvobank.json | fps/v70/salvobank/salvobank.gd | tests/v70ee1, tests/v70ff1, tests/v70salvoclaim | off line | CRV17C | Claude1 | 70 / 73 | - |
| salvoclaim_v70 | ON | ON | data/v70/salvoclaim.json | fps/v68/survnet/survnet.gd +1 | tests/crv17c, tests/v70ee1, tests/v70ff1 +1 | off line |  | Claude1 | 70 / 73 | - |
| salvofire_v70 | ON | ON | data/v66/gunlook.json | (composed) fps/v66/gunlook/loader.gd +1 | tests/v66gunlook | off line | J-20261128-97 | Claude2 | 70 / 73 | - |
| saveblobsha_v70 | ON | ON | data/v70/saveblobsha.json | fps/v70/saveblobsha/saveblobsha.gd | tests/v70oldsave, tests/v70saveblobsha, tests/v70savesafe | off line | CRV17C E9 | Claude1 | 70 / 73 | - |
| scrapecrash_v70 | ON | ON | data/v70/scrapecrash.json | fps/v70/scrapecrash/scrapecrash.gd | tests/v70scrapecrash | off line |  | Claude2 | 70 / 73 | - |
| seatbool_v70 | ON | ON | data/v70/seatbool.json | fps/v70/seatbool/seatbool.gd | tests/v70seatbool | off line | CRV17C X2 | Claude1 | 70 / 73 | - |
| seatconfirm_v70 | ON | ON | data/v70/seatconfirm.json | fps/v70/seatconfirm/seatconfirm.gd | tests/v70seatconfirm | off line | CRV04 B | Claude1 | 70 / 73 | - |
| seatgun_v70 | ON | ON | data/v70/seatgun.json | fps/v70/seatgun/seatgun.gd | tests/v70ee1, tests/v70ff1 | off line | CRV17C | Claude1 | 70 / 73 | - |
| seatrace_v70 | ON | ON | data/v70/seatrace.json | fps/v70/seatrace/seatrace.gd | tests/v70seatrace | off line | CRV17C E4 | Claude1 | 70 / 73 | - |
| seatrole_v70 | ON | ON | data/v70/seatrole.json | (composed) fps/v70/seatrole/seatrole.gd | tests/v70ff1, tests/v70seatrole | off line | CRV17C | Claude2 | 70 / 73 | - |
| seatshadow_v70 | OFF | ON (reg OFF) | data/v70/seatshadow.json | fps/v70/seatshadow/seatshadow.gd | tests/v70seatshadow | off line | CRV17 | Claude1 | 70 / 73 | 14:33Z seatshadow_v70 ON (data flip e99229ad, gauge PASS, red FAIL; PC frame row owed: Mammoth seated on/off) |
| settingsmerge_v70 | ON | ON | data/v70/settingsmerge.json | fps/v70/settingsmerge/settingsmerge.gd | tests/v70settingsmerge | off line | CRV-03 | Claude1 | 70 / 73 | - |
| sharecap_v70 | ON | ON | data/v70/sharecap.json | fps/v70/sharecap/sharecap.gd | none | off line | V70 SHARECAP (R3_17 HOSTMEM, Claude2 clo | Claude2 | 70 / 73 | - |
| shastamp_v70 | ON | ON | data/v70/shastamp.json | fps/v70/savesafe/sw.gd | tests/v70saveblobsha | off line | CRV04 C3 | Claude2 | 70 / 73 | - |
| shellair_v70 | ON | ON | data/v70/shellair.json | fps/v70/shellair/shellair.gd | tests/crv17c, tests/v70airclaim, tests/v70shellair | off line |  | Claude1 | 70 / 73 | - |
| sightcast_v70 | ON | ON | data/v70/sightcast.json | fps/v70/sightcast/sightcast.gd | tests/v70sightcast | off line | CRV17B | Claude1 | 70 / 73 | - |
| smallbudget_v70 | ON | ON | data/v70/smallbudget.json | fps/v70/smallbudget/smallbudget.gd | tests/v70ee1, tests/v70ff1 | off line | CRV17C | Claude1 | 70 / 73 | - |
| snapchunk_v70 | ON | ON | data/v70/snapchunk.json | fps/v70/snapchunk/snapchunk.gd | tests/v70snapchunk | off line | CRV04 B | Claude1 | 70 / 73 | - |
| sootshare_v70 | ON | ON | data/v70/crv17b_c2.json | fps/v66/crash/mgr.gd +1 | tests/v70gauge5, tests/v70sootshare | off line | CRV17B | Claude1 | 70 / 73 | - |
| splashhit_v70 | ON | ON | data/v70/splashhit.json | fps/v70/joinhit/joinhit.gd | tests/v70ff3m, tests/v70splashhit | off line | J-20261214-24 | Claude1 | 70 / 73 | - |
| stallpair_v70 | ON | ON | data/v70/stallpair.json | fps/v70/stallpair/stallpair.gd | tests/v70stallpair | off line | CRV17C Q20 | Claude2 | 70 / 73 | - |
| stalltp_v70 | ON | ON | data/v70/stalltp.json | fps/v70/stalltp/stalltp.gd | tests/v70hawkfix, tests/v70hawkfloat | off line | CRV17C Z3 | Claude1 | 70 / 73 | - |
| stamptri_v70 | ON | ON | data/v66/desert/desert.json | sim/v66/desert/terrain.gd | none | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 70 / 73 | - |
| stormq_v70 | ON | ON | data/v70/stormq.json | fps/v70/stormq/stormq.gd | tests/v70stormq | off line | CRV17C M6 | Claude1 | 70 / 73 | - |
| stormvol_v70 | ON | ON | data/v70/mon5.json | (composed) fps/v70/mon5/mon5.gd | tests/v70mon5 | off line | MON_5 | Claude1 | 70 / 73 | - |
| stormwarm_v70 | ON | ON | data/v70/crv17b_c2.json | fps/v70/stormwarm/stormwarm.gd | tests/v70stormwarm | off line | CRV17B | Claude1 | 70 / 73 | - |
| survadmit_v70 | OFF | OFF | data/v70/survadmit.json | fps/v70/survadmit/survadmit.gd | tests/v70survadmit | off line | MON_3 | Claude1 | 70 / 73 | survadmit_v70 HOLD-OFF 2026-12-14T14:45Z (date -u): by design +48 live Amalgam (peak 188 vs 140) = frame cost; deciding row = PC survival ho... |
| survnet_noguns_v70 | ON | ON | data/v70/survremote.json | fps/v70/survremote/survremote.gd | tests/v70noguns | off line | CRV17 | Claude1 | 70 / 73 | - |
| survremote_v70 | ON | ON | data/v70/survremote.json | fps/v70/survremote/survremote.gd | tests/v70netpair, tests/v70survremote | off line | CRV17 | Claude1 | 70 / 73 | - |
| tacflyer_v70 | ON | ON | data/v70/tacflyer.json | fps/v70/tacflyer/tacflyer.gd | tests/v70tacflyer | off line |  | Claude2 | 70 / 73 | - |
| tackey_v70 | ON | ON | data/v70/tackey.json | fps/v70/tackey/tackey.gd | tests/v70tackey | off line |  | Claude2 | 70 / 73 | - |
| tacsort_v70 | ON | ON | data/v70/tacsort.json | fps/v70/tacsort/tacsort.gd | tests/v70tacsort | off line | CRV-02 | Claude1 | 70 / 73 | - |
| tankfp_v70 | ON | ON | data/v70/tankfp.json | fps/v70/tankfp/tankfp.gd | tests/v70tankfp | off line |  | Claude1 | 70 / 73 | - |
| tokenkick_v70 | ON | ON | data/v70/tokenkick.json | fps/v70/tokenkick/tokenkick.gd | tests/v70gauge5 | off line | CRV17C J9 | Claude1 | 70 / 73 | - |
| tortfix_v70 | ON | ON | data/v70/tortfix.json | fps/v70/tortfix/tortfix.gd | tests/v70tortfix | off line |  | Claude1 | 70 / 73 | - |
| trebfan_v70 | ON | ON | data/v70/g19fix.json | (composed) fps/v70/g19fix/g19fix.gd | tests/v70g19fix | off line |  | Claude1 | 70 / 73 | - |
| trebmissile_v70 | ON | ON | data/v70/trebmissile.json | fps/v70/trebmissile/trebmissile.gd | tests/v70dbmissilefx, tests/v70trebmissile | off line |  | Claude2 | 70 / 73 | - |
| vsnapchunk_v70 | ON | ON | data/v70/vsnapchunk.json | fps/v70/vsnapchunk/vsnapchunk.gd | tests/v70vsnapchunk | off line | CRV17C | Claude2 | 70 / 73 | - |
| vstate_v70 | ON | ON | data/v70/survremote.json | (composed) fps/v70/survremote/survremote.gd | tests/v70netpair, tests/v70vsync | off line | CRV17 | Claude1 | 70 / 73 | - |
| vsync8_v70 | ON | ON | data/v70/survremote.json | (composed) fps/v70/survremote/survremote.gd | tests/v70vsync | off line | CRV17 | Claude1 | 70 / 73 | - |
| walkinlan_v70 | ON | ON | data/v70/walkinlan.json | fps/v70/walkinlan/walkinlan.gd | tests/v70walkinlan | off line |  | Claude1 | 70 / 73 | - |
| widefront_v70 | ON | ON | data/v70/widefront.json | fps/v70/widefront/widefront.gd | tests/v70widefront | off line |  | Claude2 | 70 / 73 | - |
| wreckaboard_v70 | ON | ON | data/v70/hookwire.json | fps/v70/hookwire/hookwire.gd | tests/v70hookwire | off line | CRV17C | Claude2 | 70 / 72 | - |
| wreckdig_v70 | ON | ON | data/v70/wreckdig.json | fps/v70/wreckdig/wreckdig.gd | tests/v70wreckdig | off line | V70 WRECKDIG (wreckdig_v70, env REACH_WR | Claude1 | 70 / 73 | - |
| wreckfloor_v70 | ON | ON | data/v70/g19fix.json | (composed) fps/v70/g19fix/g19fix.gd | tests/v70g19fix | off line |  | Claude1 | 70 / 73 | - |
| zkeepsink_v70 | ON | ON | data/v70/zkeepsink.json | fps/v70/zkeepsink/zkeepsink.gd | tests/v68moth | off line | ZKEEP2 | Claude1 | 70 / 73 | - |

## Older switches (v40-v69)

| switch | default (reg) | data now | data file | env reader | tests | PLAY_SAFE | job | owner | born / expires | status / PC row |
|---|---|---|---|---|---|---|---|---|---|---|
| aaridge_v68 | OFF | ON (reg OFF) | data/v68/aaridge.json | fps/v68/aaridge/aaridge.gd | tests/operational | MISSING |  | Claude1 | 68 / 71 | 15:32Z aaridge_v68 ON (data flip 95e01934; cloud rig with stand-in Firebase Command: LAND/RANGE/PLAN PASS, off and inrange red FAIL; ride-in... |
| adopt_on_order_v54 | ON | ON | data/movement/travel_v54.json | none found | tests, tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| aftermath_v50 | ON | ON | data/combat/aftermath_v50.json | (composed) sim/operational/aftermath/loader.gd | tests/operational, tests/v50 | MISSING |  | Claude1 | 50 / 53 | - |
| aggro_air_v66 | OFF | ON (reg OFF) | data/v66/aggro.json | fps/v68/amalair/amalair.gd | tests/v66aggro, tests/v66aggroair, tests/v68amalair +1 | off line | J-20261128-96 | Claude1 | 66 / 69 | - |
| aggro_squad_v66 | ON | ON | data/v66/aggro.json | (composed) fps/v66/aggro/aggro.gd | tests/v66aggro | REACH_AGGRO_SQUAD_V66=on | J-20261128-96 | Claude1 | 66 / 69 | - |
| aggro_v66 | ON | ON | data/v66/aggro.json | (composed) fps/v66/aggro/aggro.gd | tests/v66aggro, tests/v66aggroair | REACH_AGGRO_V66=on | J-20261128-96 | Claude1 | 66 / 69 | - |
| ai_reads_fog | ON | ON | data/sensors/fog.json | none found | tests/operational, tests/v41 | MISSING |  | Claude1 | None / 70 | - |
| aibudget_rays_v66 | ON | ON | data/v66/aggro.json | (composed) fps/v66/aggro/aggro.gd | tests/v66aggro | REACH_AIBUDGET_RAYS_V66=on | J-20261128-96 | Claude1 | 66 / 69 | - |
| aim_point_v58 | ON | ON | data/v58/aim.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | V58 lane AIM switches and numbers, read  | Claude1 | 58 / 61 | - |
| airbal_v68 | ON | ON | data/v68/airbal.json | fps/v68/airbal/airbal.gd | tests/crv17c, tests/v68airbal, tests/v70airclaim +1 | off line |  | Claude1 | 68 / 71 | - |
| airdmg_v66 | ON | ON | data/v66/crash.json | (composed) fps/v66/crash/loader.gd | tests/golden, tests/golden/s3, tests/v66/crash +10 | MISSING |  | Claude1 | 66 / 69 | - |
| alarmone_v65 | ON | ON | data/v65/r7wave/alarmone.json | fps/v65/r7wave/alarmone.gd | tests/operational, tests/v63/alarm, tests/v65/r7wave | MISSING | V65 lane R7WAVE (S-2026-11-25-V65), swit | Claude1 | 65 / 68 | - |
| amalair_v68 | ON | ON | data/v68/amalair.json | fps/v68/amalair/amalair.gd | tests/v66aggroair, tests/v68amalair | REACH_AMALAIR_V68=on |  | Claude1 | 68 / 71 | - |
| anchor_follow_v54 | ON | ON | data/movement/travel_v54.json | none found | tests, tests/operational | MISSING |  | Claude1 | 54 / 57 | - |
| anvil_layout_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/operational, tests/v66desert, tests/v67anvil +2 | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| anvilcoll_v66 | ON | ON | data/v66/desert/desert.json | fps/v66/desert/anvil_layout.gd | tests/operational, tests/v66desert, tests/v68/edgecaps +1 | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| anvilcollmerge_v67 | ON | ON | data/v66/desert/desert.json | fps/v66/desert/anvil_layout.gd | tests/operational, tests/v68/edgecaps | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 67 / 70 | - |
| arc_clear_v561 | ON | ON | data/orders/lane_a_v561.json | none found | tests, tests/operational, tests/v56_1 | MISSING |  | Claude1 | 56 / 59 | - |
| arc_groups_v53 | ON | ON | data/bench/sandbox_v53.json | (composed) sim/bench/sandbox_v53/loader.gd | tests/operational | MISSING |  | Claude1 | 53 / 56 | - |
| arc_pick_v54 | ON | ON | data/bench/bench_v54.json | (composed) sim/bench/bench_v54/loader.gd | tests/operational, tests/v53, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| archer_pd_v56 | ON | ON | data/combat/combatfix_v56.json | (composed) sim/operational/weapons/v56_combatfix/loader.gd | tests, tests/operational, tests/v55 +1 | MISSING |  | Claude1 | 56 / 59 | - |
| archer_v2 | ON | ON | data/archer/archer_v2.json | sim/operational/weapons/archer_v2/loader.gd | tests/operational, tests/v52 | MISSING |  | Claude1 | None / 70 | - |
| armour_activity_v59 | ON | ON | data/v59/armour.json | sim/v59/armour/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | P58 | Claude1 | 59 / 62 | - |
| arrival_orders_v59 | ON | ON | data/v59/frigates.json | none found | tests, tests/architecture, tests/operational +1 | MISSING | H4 | Claude1 | 59 / 62 | - |
| asteroid_sight_smooth | ON | ON | data/sensors/fog.json | none found | tests/fogx, tests/operational, tests/v44 | MISSING |  | Claude1 | None / 70 | - |
| asteroids_wg4 | ON | ON | data/art/_asteroids_warm_graphite_v4.json | sim/operational/environment/asteroid_art/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| astra_fx06b_x22 | ON | ON | data/deaths/deaths_x13.json | sim/operational/deaths/loader.gd | tests/operational, tests/v49, tests/x13 +1 | MISSING |  | Claude1 | None / 70 | - |
| astra_fx08_x22 | ON | ON | data/combat/model.json | client/shields/loader.gd +1 | tests/x22 | MISSING |  | Claude1 | None / 70 | - |
| astra_guns_v58 | ON | ON | data/v58/world.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58, tests/v66skinfold | MISSING | V58 lane WORLD switches and numbers, rea | Claude1 | 58 / 61 | - |
| attack_jump_v53 | OFF | OFF | data/movement/travel_v53.json | none found | tests, tests/operational, tests/v53 +2 | - |  | Claude1 | 53 / 56 | - |
| attack_jump_v54 | ON | ON | data/movement/travel_v54.json | none found | tests, tests/operational, tests/v54 +1 | MISSING |  | Claude1 | 54 / 57 | - |
| attack_land_v54 | OFF | OFF | data/movement/travel_v54.json | none found | tests, tests/operational, tests/v53 +2 | - |  | Claude1 | 54 / 57 | 2026-12-14T17:12Z REMOVAL DIFF PREPARED + HELD (Claude1 16:50Z rule 8-13); see REMOVE_HELD.md |
| attack_move_v52 | ON | ON | data/movement/movement_v52.json | none found | tests, tests/operational, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| b8_casing_v58 | ON | ON | data/v58/astra2.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | ASTRA2 | Claude1 | 58 / 61 | - |
| b8_grenade_v58 | ON | ON | data/v58/astra2.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | ASTRA2 | Claude1 | 58 / 61 | - |
| b8_hangar_v58 | ON | ON | data/v58/astra2.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v64/wfx | MISSING | ASTRA2 | Claude1 | 58 / 61 | - |
| b8_npc_v58 | ON | ON | data/v58/astra2.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | ASTRA2 | Claude1 | 58 / 61 | - |
| badger_r9_v68 | OFF | ON (reg OFF) | data/v68/badger.json | fps/v68/badger/badger.gd | tests/operational | off line |  | Claude1 | 68 / 71 | 2026-12-14T15:00:40Z badger_r9_v68 ON bound to R10: gauge PASS 4/4 BADGER rows, red noswap FAIL; R10 glbs must be copied into the PC tree; P... |
| balance_bench_x28 | ON | ON | data/bench/bench_x28.json | client/bench/bench_view.gd +1 | tests/operational, tests/v54, tests/v55 +3 | MISSING |  | Claude1 | None / 70 | - |
| banshee_nohandover_v68 | ON | ON | data/v68/nohandover.json | (composed) fps/v68/nohandover/nohandover.gd | tests/v68/oldmodel, tests/v68jetstall, tests/v68moth | MISSING |  | Claude1 | 68 / 71 | - |
| banshee_nolegs_v60 | ON | ON | data/v60/look.json | (composed) fps/v60/look/loader.gd | tests/architecture, tests/operational, tests/v60 +3 | MISSING | P59 | Claude1 | 60 / 63 | - |
| banshee_v59 | ON | ON | data/v59/banshee.json | fps/v59/banshee/loader.gd | tests/architecture, tests/operational, tests/v59 +4 | MISSING | C-13 | Claude1 | 59 / 62 | - |
| bansheesit_v61 | ON | ON | data/v61/look2.json | (composed) fps/v61/look2/loader.gd | tests/architecture, tests/operational, tests/v61 +3 | MISSING | LOOK2 | Claude1 | 61 / 64 | - |
| bansheewave_v59 | ON | ON | data/v59/banshee2.json | none found | tests, tests/architecture, tests/merge02 +2 | MISSING | C-13 | Claude1 | 59 / 62 | - |
| basedrop_v67 | ON | ON | data/v67/dropin.json | (composed) fps/v67/dropin/loader.gd +1 | tests/golden, tests/operational, tests/v67/dropin +14 | REACH_BASEDROP_V67=on | T26 | Claude1 | 67 / 70 | - |
| baserespawn_v68 | ON | ON | data/v68/baserespawn.json | fps/v68/baserespawn/baserespawn.gd | tests/v68baserespawn | off line |  | Claude1 | 68 / 71 | - |
| bayexit_v69 | ON | ON | data/v69/bayexit.json | fps/v69/bayexit/bayexit.gd | tests/v69bayexit | off line | V69 BAYEXIT (bayexit_v69) | Claude1 | 69 / 72 | - |
| beam_contact_v551 | OFF | OFF | data/fx/contact_heat_v551.json | none found | tests, tests/operational, tests/v55_1 +1 | - |  | Claude1 | 55 / 58 | 2026-12-14T15:08:26Z beam_contact_v551: STAYS OFF (art match fails its own CONTACTMATCH red; deciding PC row contact_match2 --control=contac... |
| beam_reach_v56 | ON | ON | data/combat/combatfix_v56.json | (composed) sim/operational/weapons/v56_combatfix/loader.gd | tests, tests/operational, tests/v54 +1 | MISSING |  | Claude1 | 56 / 59 | - |
| beetlefit_v66 | OFF | OFF | data/v66/beetlefit.json | fps/v66/beetlefit/beetlefit.gd | tests/v66beetletop, tests/v66gl, tests/v67beetle88 | - | J-20261128-117 | Claude1 | 66 / 69 | beetlefit_v66: STAYS OFF (Costa i41 closed 14 Dec: boarded only once downed); see OFF_REASON.md |
| beetlefix_v68 | ON | ON | data/v68/beetlefix.json | fps/v68/beetlefix/beetlefix.gd | tests/v68beetlefix | off line |  | Claude1 | 68 / 71 | - |
| beetleguns_v67 | ON | ON | data/v67/beetleguns.json | fps/v67/beetleguns/beetleguns.gd | tests/operational, tests/v67s4_beetlegun | REACH_BEETLEGUNS_V67=on |  | Claude1 | 67 / 70 | - |
| beetleslow_v68 | ON | ON | data/v68/beetleslow.json | fps/v68/beetleslow/beetleslow.gd | tests/v68beetleslow | REACH_BEETLESLOW_V68=on |  | Claude1 | 68 / 71 | - |
| belt_box_v50 | ON | ON | data/ui/ui_v50.json | none found | tests, tests/operational, tests/v50 | MISSING |  | Claude1 | 50 / 53 | - |
| bench_battle_v56 | ON | ON | data/combat/combatfix_v56.json | (composed) sim/operational/weapons/v56_combatfix/loader.gd | tests, tests/operational, tests/v54 +1 | MISSING |  | Claude1 | 56 / 59 | - |
| bench_clean_v52 | ON | ON | data/ui/ui_v52.json | client/hud/ui_v52/bench_clean.gd +1 | tests/operational, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| bench_threaded_v53 | ON | ON | data/combat/perf_v53.json | none found | tests, tests/operational, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| bfboard_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight | REACH_BFBOARD_V66=on |  | Claude1 | 66 / 69 | - |
| bfcam_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v67s4_tankcam, tests/v70bisoncam | REACH_BFCAM_V66=on |  | Claude1 | 66 / 69 | - |
| bfcamlag_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | none | REACH_BFCAMLAG_V66=on |  | Claude1 | 66 / 69 | - |
| bfdoorpilot_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v67stormrun | REACH_BFDOORPILOT_V66=on |  | Claude1 | 66 / 69 | - |
| bfdoorseat_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v66dg, tests/v66heli2 +4 | REACH_BFDOORSEAT_V66=on |  | Claude1 | 66 / 69 | - |
| bfground_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight | REACH_BFGROUND_V66=on |  | Claude1 | 66 / 69 | - |
| bfhatch_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v66entry | REACH_BFHATCH_V66=on |  | Claude1 | 66 / 69 | - |
| bfheli_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66/enginedmg, tests/v66bfflight, tests/v66heli2 +4 | REACH_BFHELI_V66=on |  | Claude1 | 66 / 69 | - |
| bfhelihold_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66nose | REACH_BFHELIHOLD_V66=on |  | Claude1 | 66 / 69 | - |
| bfheliproxy_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66nose, tests/v68dbslide | REACH_BFHELIPROXY_V66=on |  | Claude1 | 66 / 69 | - |
| bfinvert_v66 | OFF | ON (reg OFF) | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v66bfinvert, tests/v67s4_flight | off line |  | Claude1 | 66 / 69 | - |
| bfjet_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v66hudc, tests/v66yawmouse +2 | REACH_BFJET_V66=on |  | Claude1 | 66 / 69 | - |
| bfland_terrain_v66 | OFF | ON (reg OFF) | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight | MISSING |  | Claude1 | 66 / 69 | 2026-12-14T15:12:55Z bfland_terrain_v66: ALREADY COVERED by RED R4 i71 (Seraph landing): /mnt/project-files/CRV17C/RED/R4/i71/bfland_v70_on_... |
| bfmantle_v66 | OFF | OFF | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight | - |  | Claude1 | 66 / 69 | 2026-12-14T15:14:50Z bfmantle_v66: STAYS OFF (its gauge's ON arm fails on fec5a422: no climb; unit gauge stale after 6d folds); deciding row... |
| bfmapzoom_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight | REACH_BFMAPZOOM_V66=on |  | Claude1 | 66 / 69 | - |
| bfnoq_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight | REACH_BFNOQ_V66=on |  | Claude1 | 66 / 69 | - |
| bframpfit_v66 | OFF | ON (reg OFF) | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v66rampfit | off line |  | Claude1 | 66 / 69 | - |
| bfseats_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v66dg, tests/v70chingun | REACH_BFSEATS_V66=on |  | Claude1 | 66 / 69 | - |
| bfspeed_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight | REACH_BFSPEED_V66=on |  | Claude1 | 66 / 69 | - |
| bfwalkin_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight | REACH_BFWALKIN_V66=on |  | Claude1 | 66 / 69 | - |
| bfwalkinpilot_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight | REACH_BFWALKINPILOT_V66=on |  | Claude1 | 66 / 69 | - |
| bigfirst_v50 | ON | ON | data/combat/aftermath_v50.json | (composed) sim/operational/aftermath/loader.gd | tests/operational, tests/v50 | MISSING |  | Claude1 | 50 / 53 | - |
| blastwall_v68 | ON | ON | data/v68/blastwall.json | fps/v68/blastwall/blastwall.gd | tests/v68blastwall | off line |  | Claude1 | 68 / 71 | - |
| bloom | ON | ON | data/archer/tunables.json | (composed) sim/operational/weapons/archer_v2/loader.gd | tests/operational, tests/v49, tests/v51 +7 | MISSING |  | Claude1 | None / 70 | - |
| boltorphan_v67 | ON | ON | data/v67/sqarrive.json | (composed) fps/v67/sqarrive/sqarrive.gd | tests/operational, tests/v67cmd | MISSING |  | Claude1 | 67 / 70 | - |
| boltspeed_j80 | OFF | ON (reg OFF) | data/v65/vfx2/vfx2.json | fps/v65/vfx2/boltspeed.gd | tests/j80, tests/operational | off line | VFX2 | Claude1 | 65 / 68 | 2026-12-14T15:34:49Z boltspeed_j80 ON (Costa yes 15:13Z + Claude1 correction 15:24Z; Titan Beetle excluded via keep_lead): diff b26551e5, ga... |
| boltspeed_r2 | OFF | ON (reg OFF) | data/v65/vfx2/vfx2.json | fps/v65/vfx2/boltspeed.gd | tests/j80, tests/operational | off line | VFX2 | Claude1 | 65 / 68 | 2026-12-14T15:34:49Z boltspeed_r2 ON (all four ON per Claude1 15:24Z; Beetle excluded): diff b26551e5, gauge 11/11, reds fail; see ../boltsp... |
| bombardlag2_v67 | ON | ON | data/v67/bombardlag2.json | fps/v67/bombardlag2/bombardlag2.gd | tests/operational, tests/v67s4_board, tests/v67s4_bombardlag +1 | REACH_BOMBARDLAG2_V67=on |  | Claude1 | 67 / 70 | - |
| bombardlag_v67 | ON | ON | data/v67/flightctl.json | fps/v67/flightctl/flightctl.gd | tests/operational, tests/v67s4_bombardlag, tests/v67s4_flight | REACH_BOMBARDLAG_V67=on |  | Claude1 | 67 / 70 | - |
| bomberruns_v67 | ON | ON | data/v67/survival_waves.json | fps/v67/survival/bomberruns.gd | tests/operational, tests/v67surv | REACH_BOMBERRUNS_V67=on | J-126 | Claude1 | 67 / 70 | - |
| boost_v69 | ON | ON | data/v69/boost.json | (composed) fps/v69/boost/boost.gd | tests/v69boost, tests/v69rolltakeoff, tests/v69stallflight +1 | off line |  | Claude1 | 69 / 72 | - |
| bound_v64 | OFF | OFF | data/v64/bound.json | fps/v64/bound/bound.gd | tests/operational, tests/v64/bound | - | V64 lane BOUND (S-2026-11-24-V64) | Claude1 | 64 / 67 | 2026-12-14T15:16:39Z bound_v64: HOLD OFF (AI behaviour change: needs the PC AIBUDGET row; add to tonight's batch with aifiremove/aigren) |
| brainlockstep_v66 | OFF | OFF | data/v66/brains.json | fps/v66/brains/brains.gd | tests/golden | - | BRAINTHREADS (S-2026-11-27, Experiments/ | Claude1 | 66 / 69 | brainlockstep_v66 / STAYS OFF: test lever (golden soldier_trace env on), ON in play would block frames on brain ticks; OFF_REASON.md / 2026-... |
| brburst_v64 | ON | ON | data/v64/guns/guns.json | (composed) fps/v64/guns/loader.gd | tests/operational, tests/v64/guns | MISSING | V64 GUNS (S-2026-11-24-V64) | Claude1 | 64 / 67 | - |
| breakup_rules_v49 | ON | ON | data/deaths/breakup_rules_v49.json | sim/operational/deaths/rules_v49/loader.gd | tests/operational | MISSING |  | Claude1 | 49 / 52 | - |
| breakup_stagger_v49 | ON | ON | data/deaths/breakup_rules_v49.json | sim/operational/deaths/rules_v49/loader.gd | tests/operational, tests/v49, tests/x13 | MISSING |  | Claude1 | 49 / 52 | - |
| breakup_x11 | ON | ON | data/breakup/breakup_x11.json | sim/operational/breakup/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| build_anywhere | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/operational, tests/x1 | MISSING |  | Claude1 | None / 70 | - |
| bullrange_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v67s4_fix | REACH_BULLRANGE_V67=on |  | Claude1 | 67 / 70 | - |
| canopy | ON | ON | data/archer/tunables.json | (composed) sim/operational/weapons/archer_v2/loader.gd | tests/merge02, tests/operational, tests/trebuchet_e2 +25 | MISSING |  | Claude1 | None / 70 | - |
| canopy_rim_batch_v55 | ON | ON | data/shields/rim_batch_v55.json | client/shields/rim_batch_v55/loader.gd | tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| canopy_rim_fast_v55 | ON | ON | data/shields/rim_batch_v55.json | client/shields/rim_batch_v55/loader.gd | tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| canopy_rim_ssbf2 | ON | ON | data/shields/x14.json | (composed) client/shields/loader.gd | tests/operational, tests/x14 | MISSING |  | Claude1 | None / 70 | - |
| capital_no_guard_v561 | ON | ON | data/orders/lane_a_v561.json | none found | tests, tests/operational, tests/v56_1 | MISSING |  | Claude1 | 56 / 59 | - |
| carpool_v61 | ON | ON | data/v61/look2.json | (composed) fps/v61/look2/loader.gd | tests/architecture, tests/operational, tests/v61 +2 | MISSING | LOOK2 | Claude1 | 61 / 64 | - |
| ceiling_v581 | ON | ON | data/v581/hangar.json | (composed) sim/v581/loader_sim.gd | tests/operational, tests/v581, tests/v59 | MISSING | P58 | Claude1 | 58 / 61 | - |
| chairgunner_v59 | ON | ON | data/v59/feelb1.json | (composed) fps/v59/feelb1/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | FEELB1 | Claude1 | 59 / 62 | - |
| cis01_deaths_v49 | ON | ON | data/fx/cis01_v49.json | client/render/cis01/loader.gd | tests/operational, tests/v49 | MISSING |  | Claude1 | 49 / 52 | - |
| cis01_seams_v49 | ON | ON | data/fx/cis01_v49.json | client/render/cis01/loader.gd | tests/operational, tests/v49 | MISSING |  | Claude1 | 49 / 52 | - |
| cis_beat_peaks_v52 | ON | ON | data/audio/sound_snd04.json | client/audio/snd04/cis_peaks.gd | tests, tests/operational, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| cis_death_kits_cis03 | ON | ON | data/fx/cis03_switches_v52.json +1 | client/render/cis03/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| cis_deck_death_only_v53 | ON | ON | data/fx/cis03_switches_v53.json | client/render/cis03/loader.gd | tests/operational, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| cis_deck_explosions_cis03 | ON | MIXED (reg ON) | data/fx/cis03_switches_v52.json +1 | client/render/cis03/loader.gd | tests/operational, tests/v53 | MISSING |  | Claude1 | None / 70 | cis_deck_explosions_cis03 / ALREADY ON in play, no change / 2026-12-14T15:18:33Z |
| cis_fractures_cis02 | ON | ON | data/deaths/deaths_x13.json | client/render/cis01/loader.gd +2 | tests/client, tests/operational, tests/v51 | MISSING |  | Claude1 | None / 70 | - |
| cis_fx03_v51 | ON | ON | data/deaths/deaths_v51.json | sim/operational/deaths/v51/loader.gd | tests/operational, tests/v51, tests/v52 +1 | MISSING |  | Claude1 | 51 / 54 | - |
| cis_pd_hull_v55 | ON | ON | data/combat/weapons_v55.json | (composed) sim/operational/weapons/v55/loader.gd | tests, tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| cis_pd_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v54 +2 | MISSING |  | Claude1 | 54 / 57 | - |
| cis_refire_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| citadel_rot_v56 | ON | ON | data/combat/combatfix_v56.json | (composed) sim/operational/weapons/v56_combatfix/loader.gd | tests, tests/operational, tests/v56 | MISSING |  | Claude1 | 56 / 59 | - |
| citycoll_v68 | ON | ON | data/v68/citycoll/citycoll.json | fps/v68/citycoll/citycoll.gd | tests/v68citycoll, tests/v68groundsweep | MISSING | CITYCOLL_V68 (Costa 10 Dec | Claude1 | 68 / 71 | - |
| citylod_v66 | OFF | OFF | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | none | - | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:32Z citylod_v66: STAYS OFF: draw-merge experiment, PC DRAWMERGE_4 row Tue 15 Dec, ON or remove 16 Dec |
| citymerge_v66 | ON | ON | data/v66/desert/desert.json | fps/v66/desert/citymerge.gd | tests/v66desert, tests/v66deslight, tests/v66vulghost | REACH_CITYMERGE_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| clearray_v68 | ON | ON | data/v68/freefall.json | fps/v68/freefall/freefall.gd | tests/operational, tests/v68ff, tests/v70offrows | off line |  | Claude1 | 68 / 71 | clearray_v68 ON 2026-12-14T14:59Z (date -u): dead-stick fall-through fix taken out of the Step 6d fold (was hard-wired false); env REACH_CLE... |
| climb_v61 | ON | ON | data/v61/veh.json | fps/v61/veh/climb.gd | tests/operational, tests/v61 | MISSING | P60 | Claude1 | 61 / 64 | - |
| clipcheap_v66 | ON | ON | data/v66/desert/desert.json | fps/v66/clipcheap/clipcheap.gd | tests/v66clip | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| cmdloop_v67 | ON | ON | data/v67/cmdloop.json | fps/v67/cmdloop/cmdloop.gd | tests/operational, tests/v67cmd, tests/v67putback | MISSING |  | Claude1 | 67 / 70 | - |
| coarse_pace_v56 | ON | ON | data/orders/guard_v56.json | none found | tests, tests/operational, tests/v56 | MISSING |  | Claude1 | 56 / 59 | - |
| coarse_platform_lines_v53 | ON | ON | data/combat/coarse_platform_lines_v53.json | sim/operational/coarse/platform_lines_v53/loader.gd +1 | tests/operational, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| coarse_types_v551 | ON | ON | data/combat/unwatched_v551.json | none found | tests, tests/operational | MISSING |  | Claude1 | 55 / 58 | - |
| cobraground_v66 | ON | ON | data/v66/cobralock/cobralock.json | (composed) fps/v66/cobralock/loader.gd | none | MISSING | V66 COBRALOCK (S-2026-11-28-COBRA; Costa | Claude1 | 66 / 69 | - |
| cobralock_v66 | ON | ON | data/v66/cobralock/cobralock.json | (composed) fps/v66/cobralock/loader.gd | tests/v66deslight, tests/v70vsync | REACH_COBRALOCK_V66=on | V66 COBRALOCK (S-2026-11-28-COBRA; Costa | Claude1 | 66 / 69 | - |
| coilgun_burst_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| colliders_m02 | ON | ON | data/merge02/merge02.json | (composed) sim/merge02/loader.gd | tests, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| colliders_n01_v56 | ON | ON | data/combat/n01_colliders_v56.json | sim/operational/hull/n01_colliders_v56/loader.gd | tests/data, tests/operational, tests/v48 | MISSING |  | Claude1 | 56 / 59 | - |
| confirm_step | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| construct_fill | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| contact_radius_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v54 +1 | MISSING |  | Claude1 | 54 / 57 | - |
| contrails | ON | ON | data/archer/tunables.json | (composed) sim/operational/weapons/archer_v2/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| converge_v54 | ON | ON | data/movement/travel_v54.json | none found | tests, tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| counted_band_v53 | ON | ON | data/combat/counted_band_v53.json | sim/operational/ai/counted_band_v53/loader.gd | tests/operational, tests/v50, tests/v53 +2 | MISSING |  | Claude1 | 53 / 56 | - |
| cov_yard_l2_v53 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd +1 | tests/operational | MISSING |  | Claude1 | 53 / 56 | - |
| covenant_armed_fx07 | ON | ON | data/combat/covenant_armed_fx07.json | sim/operational/combat/cov_armed_fx07/loader.gd | tests/data, tests/operational, tests/v49 +1 | MISSING |  | Claude1 | None / 70 | - |
| covenant_bays_fx07 | OFF | OFF | data/combat/covenant_armed_fx07.json | sim/operational/combat/cov_armed_fx07/loader.gd | tests/operational, tests/v49, tests/v51 | - |  | Claude1 | None / 70 | covenant_bays_fx07 / STAYS OFF: written reason exists (RCS has no damage sections, DATA check red, gap V49-HULLS-G4); space layer, not in th... |
| covlight_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v66deslight, tests/v66vehsweep | REACH_COVLIGHT_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| cphull_v67 | ON | ON | data/v67/cphull.json | fps/v67/cphull/cphull.gd | tests/operational, tests/v67cphull | MISSING |  | Claude1 | 67 / 70 | - |
| cppsoldier_v66 | ON | ON | data/v66/cppsoldier.json | fps/v66/cpp/cpp.gd | tests/v66/crash, tests/v66cpp, tests/v66crowd +3 | REACH_CPPSOLDIER_V66=on | CPPSOLDIER lane (S-2026-11-26-CPPSOLDIER | Claude1 | 66 / 69 | - |
| cpwarm_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66deslight | REACH_CPWARM_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| craft_deaths_fx10 | ON | ON | data/fx/craft_deaths_fx10.json | client/render/craft_deaths/loader.gd | tests/operational, tests/v49 | MISSING |  | Claude1 | None / 70 | - |
| craft_hull_x5 | ON | ON | data/craft/craft_tuning_x5.json | sim/operational/craft/tuning/loader.gd | tests/operational, tests/transitions | MISSING |  | Claude1 | None / 70 | - |
| craft_place_v54 | ON | ON | data/bench/bench_v54.json | (composed) sim/bench/bench_v54/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| craft_reach_v55 | ON | ON | data/movement/travel_v55.json | none found | tests, tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| craftfx_v64 | ON | ON | data/v64/wfx.json | (composed) fps/v64/wfx/loader.gd | tests/operational, tests/v64/wfx | MISSING | WFX-01 | Claude1 | 64 / 67 | - |
| craftground_v66 | ON | ON | data/v66/l2feel.json | (composed) fps/v66/l2feel/loader.gd | tests/v66l2 | REACH_CRAFTGROUND_V66=on | J-20261128-97 | Claude1 | 66 / 69 | - |
| craftguns_v66 | ON | ON | data/v66/l2feel.json | (composed) fps/v66/l2feel/loader.gd | tests/v66l2 | REACH_CRAFTGUNS_V66=on | J-20261128-97 | Claude1 | 66 / 69 | - |
| craftproxy_v66 | ON | ON | data/v66/desert/desert.json | fps/actors/dropship/controller.gd | tests/v66bfflight, tests/v66desert, tests/v66deslight +4 | REACH_CRAFTPROXY_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| craftw1_roster_v66 | ON | ON | data/v66/craftw1/craft.json | (composed) fps/v66/craftw1/loader.gd +2 | tests/elephantfix, tests/golden, tests/golden/s3 +14 | REACH_CRAFTW1_ROSTER_V66=on | CRAFTW1 | Claude1 | 66 / 69 | - |
| craftw1_seats_v66 | ON | ON | data/v66/craftw1/craft.json | (composed) fps/v66/craftw1/loader.gd +2 | tests/v66/craftw1, tests/v66/crash, tests/v66bfflight +6 | REACH_CRAFTW1_SEATS_V66=on | CRAFTW1 | Claude1 | 66 / 69 | - |
| craftw1_v66 | ON | ON | data/v66/craftw1/craft.json | (composed) fps/v66/craftw1/loader.gd +2 | tests/elephantfix, tests/golden, tests/golden/s3 +14 | REACH_CRAFTW1_V66=on | CRAFTW1 | Claude1 | 66 / 69 | - |
| craftw1_walk_v66 | ON | ON | data/v66/craftw1/craft.json | (composed) fps/v66/craftw1/loader.gd +2 | tests/elephantfix, tests/golden, tests/golden/s3 +11 | REACH_CRAFTW1_WALK_V66=on | CRAFTW1 | Claude1 | 66 / 69 | - |
| craftw1_zones_v66 | ON | ON | data/v66/craftw1/craft.json | (composed) fps/v66/craftw1/loader.gd +2 | tests/elephantfix, tests/golden, tests/golden/s3 +10 | REACH_CRAFTW1_ZONES_V66=on | CRAFTW1 | Claude1 | 66 / 69 | - |
| crashbake_v66 | OFF | ON (reg OFF) | data/v66/crash.json | (composed) fps/v66/crash/loader.gd | tests/v66/crash | off line |  | Claude1 | 66 / 69 | 2026-12-14T16:13:59Z crashbake_v66 ON: CRASH-BAKE PASS, red nobake FAIL; Trebuchet only. PC Tue 15 Dec: pattern_desert + look clip. Diff e36... |
| crashcontact_v66 | ON | ON | data/v66/crash.json | (composed) fps/v66/crash/loader.gd | tests/v66crash, tests/v66deslight | REACH_CRASHCONTACT_V66=on |  | Claude1 | 66 / 69 | - |
| crashctl_v66 | ON | ON | data/v66/crash.json | (composed) fps/v66/crash/loader.gd | tests/v66bfflight | MISSING |  | Claude1 | 66 / 69 | - |
| crashfx_v66 | ON | ON | data/v66/crash.json | (composed) fps/v66/crash/loader.gd | none | MISSING |  | Claude1 | 66 / 69 | - |
| crashobj_v67 | ON | ON | data/v67/crashobj.json | (composed) fps/v67/crashobj/loader.gd | tests/operational, tests/v66use, tests/v67/crashobj +2 | MISSING | V67 crunch C8 (crashobj_v67) | Claude1 | 67 / 70 | - |
| crashrockwarm_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66crash, tests/v66deslight | REACH_CRASHROCKWARM_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| crashsurv_v66 | ON | ON | data/v66/crash.json | (composed) fps/v66/crash/loader.gd | none | MISSING |  | Claude1 | 66 / 69 | - |
| crashwarm_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | none | REACH_CRASHWARM_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| crew76_v67 | ON | ON | data/v67/crew76.json | fps/v67/crew76/crew76.gd | tests/operational, tests/v67putback, tests/v67seat76 | MISSING |  | Claude1 | 67 / 70 | - |
| cruise_100k_v51 | ON | ON | data/movement/cruise_x17.json | sim/operational/movement/cruise/loader.gd | tests/operational, tests/v51 | MISSING |  | Claude1 | 51 / 54 | - |
| cruise_lag_v51 | OFF | OFF | data/movement/cruise_x17.json | sim/operational/movement/cruise/loader.gd | tests/operational | - |  | Claude1 | 51 / 54 | 2026-12-14T15:18:55Z claimed by another thread (see OFF_BACKLOG.md row); 15:33Z Claude2 overwrote this file by mistake, see note in OFF_REAS... |
| cruise_rings_x21 | ON | ON | data/movement/cruise_x17.json | sim/operational/movement/cruise/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| cruise_v50 | ON | ON | data/movement/cruise_x17.json | sim/operational/movement/cruise/loader.gd | tests/operational, tests/v50 | MISSING |  | Claude1 | 50 / 53 | - |
| cruise_x17 | ON | ON | data/movement/cruise_x17.json | sim/operational/movement/cruise/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| damage_matrix_v51 | ON | ON | data/combat/damage_matrix_v51.json | sim/operational/combat/damage_matrix_v51/loader.gd | tests/operational, tests/v51, tests/v55_1 +2 | MISSING |  | Claude1 | 51 / 54 | - |
| deathclips_v66 | ON | ON | data/v66/deathclips/deathclips.json | fps/v66/deathclips/deathclips.gd | tests/v66dc | REACH_DEATHCLIPS_V66=on | J-66 | Claude1 | 66 / 69 | - |
| deaths_x13 | ON | ON | data/deaths/deaths_x13.json | sim/operational/deaths/loader.gd | tests/operational, tests/v49, tests/v50 +3 | MISSING |  | Claude1 | None / 70 | - |
| defence_orders_x28i2 | ON | ON | data/combat/defence_x28i2.json | none found | tests, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| defence_pivot_x28i2 | ON | ON | data/combat/defence_x28i2.json | sim/operational/combat/defence_x28i2/pivot.gd | tests, tests/operational, tests/x28i2 | MISSING |  | Claude1 | None / 70 | - |
| demo_map_x19 | ON | ON | data/galaxy/demo_map_x19.json | client/app.gd +1 | tests/environment, tests/operational, tests/v50 +7 | MISSING |  | Claude1 | None / 70 | - |
| departure_contract_v52 | ON | ON | data/stations/civilian_yard_departure_v52.json | sim/stations/departure/loader.gd | tests/operational, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| desdraw_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66/crash, tests/v66crash, tests/v66desert +3 | REACH_DESDRAW_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desert_v66 | OFF | ON (reg OFF) | data/v66/desert/desert.json | fps/v66/desert/desert_map.gd | tests/golden, tests/v66/crash, tests/v66bfflight +44 | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:32Z desert_v66: ON in data (only the Tests desert-map scene reads it; its row already set it on) |
| desertgame_v66 | ON | ON | data/v66/desert/desert.json | fps/v66/craftw1/loader.gd +2 | tests/crv17b, tests/elephantfix, tests/golden +17 | REACH_DESERTGAME_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desertrim_v67 | ON | ON | data/v67/desertrim.json | sim/v67/desertrim/rim.gd | tests/operational, tests/v67s4_board, tests/v67s4_flight +11 | REACH_DESERTRIM_V67=on |  | Claude1 | 67 / 70 | - |
| desfar_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66/crash, tests/v66crash, tests/v66desert +5 | REACH_DESFAR_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desfarcache_v66 | OFF | ON (reg OFF) | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v70desfarall | off line | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:32Z desfarcache_v66: ON (same answers, 2.4x cheaper per call); cloud red blind, PC red + soldier_trace Tue 15 Dec |
| desfps_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | none | REACH_DESFPS_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| deslight_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66deslight | REACH_DESLIGHT_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desload_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66crash, tests/v66desert, tests/v66deslight +1 | REACH_DESLOAD_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desmerge_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66/crash, tests/v66crash, tests/v66desert +7 | REACH_DESMERGE_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desmergefix_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v66deslight, tests/v66draw +2 | REACH_DESMERGEFIX_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desnav_v66 | OFF | ON (reg OFF) | data/v66/desert/desert.json | fps/v66/desert/demo_desert.gd +1 | tests/golden, tests/v66/craftw1, tests/v66desert +3 | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:32Z desnav_v66: ON in data (already forced on by demo_desert.gd; no change) |
| desquiet_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66deslight | REACH_DESQUIET_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desrise_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66bfflight, tests/v66desert, tests/v66deslight +2 | REACH_DESRISE_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desscale_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v66deslight, tests/v66vulghost +1 | REACH_DESSCALE_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desstorm_calm_v66 | ON | ON | data/v66/desert/desert.json | fps/v66/desert/storm/storm_view.gd | none | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| desstorm_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| destick30_v66 | OFF | OFF | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v70interpvis | - | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:32Z destick30_v66: STAYS OFF: 30 Hz experiment; PC DESTICK30 row Tue 15 Dec, else remove Wed 16 Dec |
| desuncap_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v66deslight | REACH_DESUNCAP_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| deswalk_v66 | OFF | ON (reg OFF) | data/v66/desert/desert.json | fps/v66/desert/demo_desert.gd +1 | tests/golden, tests/v66/craftw1, tests/v66desert +3 | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:32Z deswalk_v66: ON in data (already forced on by demo_desert.gd; no change) |
| deswarm_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v66deslight, tests/v66vulghost +1 | REACH_DESWARM_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| dev_panel_esc_v60 | ON | ON | data/v60/devesc.json | client/v60/devesc/esc_pass.gd | tests/operational, tests/v60 | MISSING | P59 | Claude1 | 60 / 63 | - |
| dev_panel_v551 | ON | ON | data/ui/bugfix_v551.json | client/hud/bugfix_v551/loader.gd | tests/operational, tests/v49, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| dev_strips_v54 | ON | ON | data/ui/dev_strips_v54.json | client/hud/dev_strips_v54/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| dev_view_v53 | ON | ON | data/bench/sandbox_v53.json | (composed) sim/bench/sandbox_v53/loader.gd | tests/operational | MISSING |  | Claude1 | 53 / 56 | - |
| dgtick_v66 | ON | ON | data/v66/desert/desert.json | fps/v66/desert/dgtick.gd | tests/v66dg | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| dogfight_v58 | ON | ON | data/merge021/slice_flight_v571.json | none found | tests, tests/operational, tests/v58 | MISSING |  | Claude1 | 58 / 61 | - |
| doorgun_v66 | ON | ON | data/v66/doorgun.json | fps/v66/doorgun/doorgun.gd | tests/v66bfflight, tests/v66dg, tests/v70joinhit | REACH_DOORGUN_V66=on |  | Claude1 | 66 / 69 | - |
| doorturn_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v67s4_fix | REACH_DOORTURN_V67=on |  | Claude1 | 67 / 70 | - |
| dps_half_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v53 +1 | MISSING |  | Claude1 | 54 / 57 | - |
| dragbox_v54 | ON | ON | data/bench/bench_v54.json | (composed) sim/bench/bench_v54/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| draw_min_12_v56 | ON | ON | data/combat/combatfix_v56.json | (composed) sim/operational/weapons/v56_combatfix/loader.gd | tests, tests/operational, tests/v56 | MISSING |  | Claude1 | 56 / 59 | - |
| drbc12_merge_v69 | ON | ON | data/v69/drbc12.json | fps/v69/drbc12/drbc12.gd | tests/v70g19fix | MISSING | DRBC12 | Claude1 | 69 / 72 | - |
| drbc12_v69 | OFF | OFF | data/v69/drbc12.json | fps/v69/drbc12/drbc12.gd | tests/v69drbc12, tests/v70c12pit, tests/v70g19fix | off line | DRBC12 | Claude1 | 69 / 72 | drbc12_v69 / STAYS OFF: art candidate awaiting Costa's host-check approval (5 sub-switches already ON behind it); OFF_REASON.md / 2026-12-14... |
| drop_points_v58 | ON | ON | data/v58/roles.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | N13 | Claude1 | 58 / 61 | - |
| dropin_v67 | ON | ON | data/v67/dropin.json | (composed) fps/v67/dropin/loader.gd +1 | tests/golden, tests/operational, tests/v67/dropin +14 | REACH_DROPIN_V67=on | T26 | Claude1 | 67 / 70 | - |
| dropmode_npc_v65 | ON | ON | data/v65/dropmode/modes.json | none found | tests, tests/operational, tests/v65/dropmode | MISSING |  | Claude1 | 65 / 68 | - |
| dropmode_v65 | ON | ON | data/v65/dropmode/modes.json | none found | tests, tests/engglow, tests/operational +32 | MISSING |  | Claude1 | 65 / 68 | - |
| dropstall_v67 | ON | ON | data/v67/dropin.json | fps/v67/dropin/basedrop.gd | tests/operational, tests/v67dropin, tests/v70flyinflags | MISSING | T26 | Claude1 | 67 / 70 | - |
| dsground_v68 | ON | ON | data/v68/engdmg2.json | (composed) fps/v68/engdmg2/engdmg2.gd | tests/operational, tests/v66/enginedmg, tests/v68/ri_flight | REACH_DSGROUND_V68=on |  | Claude1 | 68 / 71 | - |
| edgecaps_v68 | ON | ON | data/v68/edgecaps/edgecaps.json | fps/v68/edgecaps/edgecaps.gd +1 | tests/operational, tests/v68/edgecaps, tests/v68/oldmodel +1 | MISSING | CRV17 | Claude1 | 68 / 71 | - |
| elephantaa_v66 | ON | ON | data/v66/elephantaa.json | fps/v66/elephantaa/pod.gd | tests/v66eaa | REACH_ELEPHANTAA_V66=on | J-20261128-90 | Claude1 | 66 / 69 | - |
| elephantarms_v66 | ON | ON | data/v66/elephantarms.json | fps/v66/elephantdeploy/arms.gd | tests/v66ed, tests/v70tortfix | REACH_ELEPHANTARMS_V66=on | J-20261128-90 | Claude1 | 66 / 69 | - |
| elephantdeploy_v66 | ON | ON | data/v66/elephantdeploy.json | (composed) fps/v66/elephantdeploy/loader.gd | tests/v66eaa, tests/v66ed | REACH_ELEPHANTDEPLOY_V66=on | J-20261128-90 | Claude1 | 66 / 69 | - |
| elephantdrop_v66 | OFF | OFF | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v66deslight, tests/v66draw +1 | off line | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:32Z elephantdrop_v66: STAYS OFF: adds a new wall line to the demo map; PC ELEPHANTDROP look row Tue 15 Dec |
| elephantspawn_v66 | ON | ON | data/v66/elephantdeploy.json | (composed) fps/v66/elephantdeploy/loader.gd | tests/v66ed | REACH_ELEPHANTSPAWN_V66=on | J-20261128-90 | Claude1 | 66 / 69 | - |
| elevup_v68 | ON | ON | data/v68/elevup.json | fps/v68/elevup/elevup.gd | tests/v68elevup | off line |  | Claude1 | 68 / 71 | - |
| engdmg2_v68 | ON | ON | data/v68/engdmg2.json | fps/v68/engdmg2/engdmg2.gd | tests/operational, tests/v66/enginedmg, tests/v68/ri_flight | MISSING |  | Claude1 | 68 / 71 | - |
| engfx_v68 | ON | ON | data/v68/engfx.json | fps/v68/engfx/engfx.gd | tests/operational, tests/v68engfx, tests/v69drbc12 | REACH_ENGFX_V68=on | ENGFX V68 (PM-20261206-01, Claude2 6 Dec | Claude1 | 68 / 71 | - |
| engglow_sockets_v68 | OFF | ON (reg OFF) | data/v68/engglow.json | fps/v68/engglow/engglow.gd | tests/engglow, tests/engsock, tests/operational +1 | MISSING |  | Claude1 | 68 / 71 | engglow_sockets_v68 / ON: data diff + cloud unit gauge 4/4, red FLAG FAIL, goldens identical; Costa APPROVE 7 Dec; laptop in-game row owed; ... |
| enginedmg_v66 | ON | ON | data/v66/enginedmg.json | fps/v66/enginedmg/loader.gd | tests/golden, tests/golden/s3, tests/v66/enginedmg +5 | MISSING |  | Claude1 | 66 / 69 | - |
| enginehold_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v67s4_fix | off line |  | Claude2 | 67 / 70 | 2026-12-14T14:48Z enginehold_v67 ON DONE cloud: audio-only; jumps ON 1 vs OFF 3 (red); climb half cloud-rig, PC owed; diff + PLAY_SAFE |
| engines | ON | ON | data/archer/tunables.json | (composed) sim/operational/weapons/archer_v2/loader.gd | tests/client, tests/data, tests/engglow +41 | MISSING |  | Claude1 | None / 70 | - |
| entryzone_v66 | ON | ON | data/v66/entryzone.json | fps/v66/entryzone/entryzone.gd | tests/v66entry | REACH_ENTRYZONE_V66=on |  | Claude1 | 66 / 69 | - |
| esc_galaxy_v55 | ON | ON | data/ui/ui_v55.json | client/hud/ui_v55/loader.gd | tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| esc_ladder_v551 | ON | ON | data/ui/keys_v551.json | client/hud/keys_v551/loader.gd | tests/operational | MISSING |  | Claude1 | 55 / 58 | - |
| esc_menu_v52 | ON | ON | data/ui/ui_v52.json | client/hud/esc_menu.gd +1 | tests/operational, tests/v49, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| esc_pause_cmd_v60 | ON | ON | data/v60/devesc.json | client/v60/devesc/esc_pause.gd | tests/operational, tests/v60 | MISSING | P59 | Claude1 | 60 / 63 | - |
| escmenu_v59 | ON | ON | data/v59/escmenu.json | (composed) fps/v59/escmenu/loader.gd | tests/architecture, tests/operational, tests/v58 +1 | MISSING | P58 | Claude1 | 59 / 62 | - |
| escort_v58 | ON | ON | data/v58/night3.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58 | MISSING | NIGHT3 | Claude1 | 58 / 61 | - |
| escort_ward_v59 | ON | ON | data/v59/frigates.json | none found | tests, tests/architecture, tests/operational +1 | MISSING | H4 | Claude1 | 59 / 62 | - |
| escorthull_v59 | ON | ON | data/v59/escort.json | none found | tests, tests/architecture, tests/operational +1 | MISSING | P58 | Claude1 | 59 / 62 | - |
| exithold_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v67s4g, tests/v68_survnet +3 | REACH_EXITHOLD_V66=on |  | Claude1 | 66 / 69 | - |
| exitlatch_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v66dg | REACH_EXITLATCH_V66=on |  | Claude1 | 66 / 69 | - |
| face_first_v53 | OFF | OFF | data/movement/travel_v53.json | none found | tests, tests/operational, tests/v53 | - |  | Claude1 | 53 / 56 | face_first_v53 STAY-OFF 2026-12-14T15:08Z (date -u): strategy game; PLAY_FLAGS const fixes it false; written reason already in data (superse... |
| face_first_v54 | ON | ON | data/movement/travel_v54.json | none found | tests, tests/operational | MISSING |  | Claude1 | 54 / 57 | - |
| faction_balance_x20 | OFF | OFF | data/combat/faction_doctrine_x20.json | sim/operational/combat/doctrine_x20.gd | tests/operational, tests/x20 | - |  | Claude1 | None / 70 | 2026-12-14T16:56Z faction_balance_x20: LEAVE UNTIL AFTER THE DEMO (ruling REVIEW_STACK/COORD_COSTA_ASKS_RULINGS.md items 6-7, 16:50Z). Stays... |
| faction_quotes_v51 | ON | ON | data/ui/halo_quotes_v51.json +1 | client/front_door/quotes.gd | tests/operational, tests/v67/quotes | MISSING |  | Claude1 | 51 / 54 | - |
| fallfix_v64 | ON | ON | data/v64/fallfix.json | (composed) fps/v64/fallfix/loader.gd | tests/operational | MISSING | DIAG4 | Claude1 | 64 / 67 | - |
| falling_refund | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| far_glows_fx14 | ON | ON | data/combat/fx14_v56.json | none found | tests, tests/operational, tests/v56 | MISSING |  | Claude1 | None / 70 | - |
| farshell_v68 | ON | ON | data/v68/firesnd.json | fps/v68/firesnd/firesnd.gd | tests/v68firesnd | REACH_FARSHELL_V68=on | V68 FIRESND (Costa 10 Dec 2026, about hi | Claude1 | 68 / 71 | - |
| feel_v64 | ON | ON | data/v64/feel/feel.json | (composed) fps/v64/feel/loader.gd | tests/operational, tests/v49, tests/v572 +3 | MISSING | FEEL1 | Claude1 | 64 / 67 | - |
| feelart_v64 | ON | ON | data/v64/feel/feel.json | (composed) fps/v64/feel/loader.gd | tests/operational, tests/v64/feel1, tests/v64/feel2r | MISSING | FEEL1 | Claude1 | 64 / 67 | - |
| feelrange_v64 | OFF | OFF | data/v64/feel/feel.json | (composed) fps/v64/feel/loader.gd | tests/operational, tests/v64/feel1 | - | FEEL1 | Claude1 | 64 / 67 | feelrange_v64 / STAYS OFF: demo/test firing range (ON removes the Kerel garrison posts); OFF_REASON.md / 2026-12-14T15:35:24Z |
| feelshield_v64 | ON | ON | data/v64/feel/feel.json | (composed) fps/v64/feel/loader.gd | tests/operational, tests/v64/feel1 | MISSING | FEEL1 | Claude1 | 64 / 67 | - |
| ffx02_ballista_fx_v66 | OFF | OFF | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/v66ffx02 | - | FFX02 | Claude1 | 66 / 69 | 14:45Z ffx02_ballista_fx_v66: STAYS OFF: live Hawk lacks FAN_TILT sockets; remap + PC row Tue 15 Dec, else remove 16 Dec |
| ffx02_bombard_fx_v66 | OFF | ON (reg OFF) | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/v70bombardfx | off line | FFX02 | Claude1 | 66 / 69 | 14:19Z ffx02_bombard_fx_v66 ON (makes boostfx reach the Bombard), gauge 3/3, red 3/3 FAIL, PC look+frame owed |
| ffx02_childfollow_v68 | ON | ON | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/v68/r4bcheck | off line | FFX02 | Claude1 | 68 / 71 | - |
| ffx02_crossbow_fx_v66 | OFF | OFF | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/v66ffx02 | - | FFX02 | Claude1 | 66 / 69 | 14:19Z ffx02_crossbow_fx_v66: STAYS OFF: needs ffx02_crossbow_merge_v66 model (live Falcon lacks NACELLE/AIRFRAME sockets); ON with it |
| ffx02_crossbow_merge_v66 | OFF | OFF | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/v66ffx02, tests/v68/r4bcheck | - | FFX02 | Claude1 | 66 / 69 | 14:19Z ffx02_crossbow_merge_v66: STAYS OFF: Crossbow model swap needs Costa's look + boarding PC row; then ON with crossbow_fx |
| ffx02_crumpledark_v68 | ON | ON | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/v68/r4bcheck | off line | FFX02 | Claude1 | 68 / 71 | - |
| ffx02_drawbridge_merge_v66 | OFF | OFF | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/operational, tests/v66ffx02, tests/v68/r4bcheck | - | FFX02 | Claude1 | 66 / 69 | 14:19Z ffx02_drawbridge_merge_v66: STAYS OFF: rides with ffx02_drawbridge_r4b_v66 (row 52), decided together |
| ffx02_drawbridge_r4b_v66 | OFF | OFF | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/v66ffx02, tests/v68/r4bcheck | - | FFX02 | Claude1 | 66 / 69 | 14:45Z ffx02_drawbridge_r4b_v66: STAYS OFF: Drawbridge R4b model swap, PC look row Tue 15 Dec, else remove 16 Dec |
| ffx02_hullparts_v66 | OFF | OFF | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/operational, tests/v66ffx02, tests/v68/r4bcheck +1 | - | FFX02 | Claude1 | 66 / 69 | ffx02_hullparts_v66 / OFF: follows the FFX02 model-swap rows (crossbow_merge, r4b PC Tue 15 Dec; t1 removal); merged Drawbridge already cove... |
| ffx02_movers_v66 | OFF | OFF | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/operational, tests/v66ffx02 | - | FFX02 | Claude1 | 66 / 69 | ffx02_movers_v66 / OFF until PC row Tue 15 Dec (unit_ffx02_movers needs real models; cloud placeholders fail); data-flip diff ready, boot_wo... |
| ffx02_shearpose_v68 | ON | ON | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/v66ffx02, tests/v68/r4bcheck | off line | FFX02 | Claude1 | 68 / 71 | - |
| ffx02_trebuchet_e2_merge_v66 | ON | ON | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/operational | MISSING | FFX02 | Claude1 | 66 / 69 | - |
| ffx02_trebuchet_e2_v66 | ON | ON | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/operational, tests/trbe2_smoke, tests/v68trbscreens | off line | FFX02 | Claude1 | 66 / 69 | - |
| ffx02_trebuchet_fx_v66 | OFF | OFF | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/trbe2_smoke | - | FFX02 | Claude1 | 66 / 69 | 14:45Z ffx02_trebuchet_fx_v66: STAYS OFF: engine look change on the E2 Trebuchet, PC TREB_FX row Tue 15 Dec, else remove 16 Dec |
| ffx02_trebuchet_t1_v66 | OFF | OFF | data/v66/ffx02/ffx02.json | (composed) fps/v66/ffx02/loader.gd | tests/trbe2_smoke, tests/v66ffx02, tests/v68/r4bcheck | - | FFX02 | Claude1 | 66 / 69 | 14:45Z ffx02_trebuchet_t1_v66: removal candidate: T1 never used while E2 ON; goes with trebuchet_merge removal, Wed 16 Dec |
| fighter_swarm_x5 | ON | ON | data/craft/fighter_swarm_x5.json | sim/operational/craft/swarm/loader.gd | tests/operational, tests/x18 | MISSING |  | Claude1 | None / 70 | - |
| fighters_real_v44 | ON | ON | data/craft/fighters_real_v44.json | sim/operational/craft/loader.gd | tests/client, tests/data, tests/operational +7 | MISSING |  | Claude1 | 44 / 47 | - |
| fire_burn_fx14 | ON | ON | data/combat/fx14_v56.json | none found | tests, tests/operational, tests/v56 | MISSING |  | Claude1 | None / 70 | - |
| fire_lanes_v55 | OFF | OFF | data/combat/fire_lanes_v55.json | sim/operational/ai/fire_lanes_v55/loader.gd +1 | tests/operational, tests/v55, tests/v55_1 +1 | - |  | Claude1 | 55 / 58 | 2026-12-14T17:19Z REMOVAL DIFF PREPARED + HELD (Claude1 16:50Z rule 8-13); see REMOVE_HELD.md |
| fire_lines_v551 | ON | ON | data/combat/fire_lines_v551.json | sim/operational/ai/fire_lines_v551/loader.gd | tests/operational, tests/v54, tests/v55_1 +2 | MISSING |  | Claude1 | 55 / 58 | - |
| firerate_r2 | OFF | ON (reg OFF) | data/v65/vfx2/vfx2.json | (composed) fps/v65/vfx2/loader.gd | tests/j80, tests/operational | off line | VFX2 | Claude1 | 65 / 68 | 2026-12-14T15:34:49Z firerate_r2 ON (Costa yes 15:13Z + Claude1 correction 15:24Z; Titan Beetle excluded via keep_lead): diff b26551e5, gaug... |
| firesnd_v68 | ON | ON | data/v68/firesnd.json | fps/v68/firesnd/firesnd.gd | tests/v68firesnd | MISSING | V68 FIRESND (Costa 10 Dec 2026, about hi | Claude1 | 68 / 71 | - |
| fireteam_sid_v63 | ON | ON | data/v63/kspawn.json | (composed) fps/v63/kspawn/loader.gd | tests/operational, tests/v63/fireteam_orders | MISSING | Lane KSPAWN (S-2026-11-22-KSPAWN; Costa  | Claude1 | 63 / 66 | - |
| firetime_v68 | ON | ON | data/v68/firesnd.json | fps/v68/firesnd/firesnd.gd | tests/v68firetime | off line | V68 FIRESND (Costa 10 Dec 2026, about hi | Claude1 | 68 / 71 | - |
| firstshot_v64 | ON | ON | data/v64/feel/feel.json | (composed) fps/v64/feel/loader.gd | tests/operational, tests/v64/feel1 | MISSING | FEEL1 | Claude1 | 64 / 67 | - |
| firstshot_v67 | ON | ON | data/v67/firstshot.json | fps/v67/firstshot/firstshot.gd | tests/operational, tests/v67firstshot, tests/v67putback +1 | MISSING |  | Claude1 | 67 / 70 | - |
| fix1_v60 | ON | ON | data/v60/fix1.json | (composed) fps/v60/fix1/loader.gd | tests/operational, tests/v58 | MISSING | FIX1 | Claude1 | 60 / 63 | - |
| flak_v43 | OFF | OFF | data/combat/flak_v43.json | sim/operational/combat/flak/loader.gd | tests/client, tests/operational | - |  | Claude1 | 43 / 46 | 2026-12-14T17:12Z REMOVAL DIFF PREPARED + HELD (Claude1 16:50Z rule 8-13); see REMOVE_HELD.md |
| fleet_flag_hover_v52 | ON | ON | data/ui/ui_v52.json | client/hud/ui_v52/loader.gd | tests/operational | MISSING |  | Claude1 | 52 / 55 | - |
| fleet_marker_select_v49 | ON | ON | data/ui/ui_v49.json | none found | tests, tests/operational, tests/v49 | MISSING |  | Claude1 | 49 / 52 | - |
| fleet_pace_v56 | ON | ON | data/orders/guard_v56.json | none found | tests, tests/operational | MISSING |  | Claude1 | 56 / 59 | - |
| fleet_pick_v60 | ON | ON | data/v60/fix2.json | fps/v60/fix2/loader.gd | tests/operational, tests/v60 | MISSING | FIX2 | Claude1 | 60 / 63 | - |
| flight3d_m021 | ON | ON | data/merge02/merge02.json | (composed) sim/merge02/loader.gd | tests, tests/merge02, tests/operational +1 | MISSING |  | Claude1 | None / 70 | - |
| flightctl_v67 | ON | ON | data/v67/flightctl.json | fps/v67/flightctl/flightctl.gd | tests/operational, tests/v67s4_flight, tests/v68dbslide +3 | REACH_FLIGHTCTL_V67=on |  | Claude1 | 67 / 70 | - |
| flightdmg_overlay_v67 | OFF | OFF | data/v67/flightdmg.json | (composed) fps/v67/flightdmg/loader.gd | tests/operational, tests/v66/enginedmg, tests/v67putback | - | V67 F1 (flightdmg_v67) | Claude1 | 67 / 70 | 2026-12-14T15:40Z flightdmg_overlay_v67 STAYS OFF: dev debug overlay (not for players); retire-to-dev-env proposal |
| flightdmg_v67 | ON | ON | data/v67/flightdmg.json | (composed) fps/v67/flightdmg/loader.gd | tests/golden, tests/golden/s3, tests/operational +7 | MISSING | V67 F1 (flightdmg_v67) | Claude1 | 67 / 70 | - |
| flightmap_yawmouse_v66 | ON | ON | data/v66/yawmouse.json | fps/v66/yawmouse/yawmouse.gd | tests/v66yawmouse, tests/v67s4_flight | REACH_FLIGHTMAP_YAWMOUSE_V66=on |  | Claude1 | 66 / 69 | - |
| flipeject_v59 | ON | ON | data/v59/feelb1.json | (composed) fps/v59/feelb1/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | FEELB1 | Claude1 | 59 / 62 | - |
| floor | ON | ON | data/archer/tunables.json | (composed) sim/operational/weapons/archer_v2/loader.gd | tests/architecture, tests/client, tests/diag_v62 +141 | MISSING |  | Claude1 | None / 70 | - |
| floor_r7_v61 | ON | ON | data/v61/floor.json | fps/v61/r7/grid_r7.gd | tests/operational, tests/v61/floor, tests/v64/pathfix | MISSING | T24 | Claude1 | 61 / 64 | - |
| flow_v50 | ON | ON | data/movement/flow_v50.json | sim/operational/movement/flow/loader.gd +1 | tests/operational | MISSING |  | Claude1 | 50 / 53 | - |
| flux_charge | OFF | OFF | data/combat/model.json | (composed) sim/operational/combat/loader.gd | tests/operational | - |  | Claude1 | None / 70 | 2026-12-14T17:19Z REMOVAL DIFF PREPARED + HELD (Claude1 16:50Z rule 8-13); see REMOVE_HELD.md |
| flyfeel_v65 | ON | ON | data/v65/flyfeel/profiles.json | fps/v65/flyfeel/loader.gd | tests/operational, tests/v65/flyfeel, tests/v66/crash/fixtures +1 | MISSING |  | Claude1 | 65 / 68 | - |
| flyin_v69 | ON | ON | data/v69/flyin.json | (composed) fps/v69/flyin/loader.gd | tests/golden, tests/v69bayexit, tests/v69flyin +10 | off line | V69 FLYIN (flyin_v69) | Claude1 | 69 / 72 | - |
| focus_flash_v52 | ON | ON | data/ui/ui_v52.json | client/hud/ui_v52/loader.gd +1 | tests/operational, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| focus_spread_v52 | ON | ON | data/combat/focus_spread_v52.json | sim/operational/ai/focus_spread_v52/loader.gd | tests/operational, tests/v47_1, tests/v51 +2 | MISSING |  | Claude1 | 52 / 55 | - |
| followpace_v61 | ON | ON | data/v61/look2.json | (composed) fps/v61/look2/loader.gd | tests/architecture, tests/operational, tests/v61 +1 | MISSING | LOOK2 | Claude1 | 61 / 64 | - |
| formation_slots_v52 | ON | ON | data/movement/movement_v52.json | none found | tests, tests/operational, tests/v52 +2 | MISSING |  | Claude1 | 52 / 55 | - |
| fps_sounds_v58 | ON | ON | data/v58/world.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58 | MISSING | V58 lane WORLD switches and numbers, rea | Claude1 | 58 / 61 | - |
| freefall_v68 | ON | ON | data/v68/freefall.json | (composed) fps/v68/freefall/freefall.gd | tests/operational, tests/v68/ri_flight, tests/v68ff +2 | off line |  | Claude1 | 68 / 71 | - |
| friend_paths_v58 | ON | ON | data/v58/split.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | V58 lane SPLIT switches and numbers, rea | Claude1 | 58 / 61 | - |
| friendly_fire | ON | ON | data/combat/model.json | (composed) sim/operational/combat/loader.gd | tests/operational, tests/x2 | MISSING |  | Claude1 | None / 70 | - |
| front_door_x23 | ON | ON | data/ui/front_door_x23.json | client/front_door/contributions.gd +2 | tests/operational, tests/v51, tests/v52 +9 | MISSING |  | Claude1 | None / 70 | - |
| fuelrod_r3 | ON | ON | data/v65/vfx2/vfx2.json | (composed) fps/v65/vfx2/loader.gd | tests/operational | MISSING | VFX2 | Claude1 | 65 / 68 | - |
| fx09_stage2_n24 | ON | ON | data/interdict/interdictor_x9.json | client/fx/fx09/loader.gd | tests, tests/operational, tests/v52 +1 | MISSING |  | Claude1 | None / 70 | - |
| fxwarm_v572 | ON | ON | data/v572/hangar.json | (composed) sim/merge02/loader.gd | tests, tests/operational | MISSING |  | Claude1 | 57 / 60 | - |
| g5rifles_v68 | OFF | ON (reg OFF) | data/v68/g5rifles.json | fps/v68/g5rifles/g5rifles.gd | tests/operational, tests/v68g5rifles | off line |  | Claude1 | 68 / 71 | g5rifles_v68 ON-in-data 2026-12-14T14:46:49Z cloud: AR G5 probe PASS, red FAIL; BR row cloud artifact; PLAY_SAFE line missing from bat; PC p... |
| gait_v61 | ON | ON | data/v61/look2.json | (composed) fps/v61/look2/loader.gd | tests/architecture, tests/operational, tests/v58 +2 | MISSING | LOOK2 | Claude1 | 61 / 64 | - |
| galaxy_pan_v49 | ON | ON | data/ui/ui_v49.json | none found | tests, tests/operational, tests/v49 | MISSING |  | Claude1 | 49 / 52 | - |
| galaxy_planets_v50 | ON | ON | data/ui/galaxy_planets_v50.json | client/galaxy/planets_v50/loader.gd | tests/operational, tests/v51 | MISSING |  | Claude1 | 50 / 53 | - |
| gamer_tag_v54 | ON | ON | data/ui/ui_v54.json | client/hud/ui_v54/loader.gd | tests/operational, tests/v53, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| geardmg_v67 | OFF | OFF | data/v67/gear.json | fps/v67/gear/gear.gd | tests/operational, tests/v67gear, tests/v67putback +1 | - |  | Claude1 | 67 / 70 | 15:45Z geardmg_v67 STAYS OFF: gauges can't run in cloud (no drivable vehicles, no wheel nodes); 2 PC rows decide (OFF_REASON.md); ON date Tu... |
| gearfast_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v67s4_fix, tests/v70gearlow | REACH_GEARFAST_V67=on |  | Claude1 | 67 / 70 | - |
| gearself_v66 | ON | ON | data/v66/pelmode.json | fps/v66/pelmode/pelmode.gd | tests/operational, tests/v66pelmode, tests/v70gearself | MISSING |  | Claude2 | 66 / 69 | 2026-12-14T15:15Z gearself_v66 ON DONE cloud: unit gauge PASS / red FAIL, get_meta error fixed, golden dumps identical, PLAY_SAFE line; PC P... |
| getin_v59 | ON | ON | data/v59/feelb2.json | (composed) fps/v59/feelb2/loader.gd | tests/architecture, tests/operational | MISSING | FEELB2 | Claude1 | 59 / 62 | - |
| gfxlevel_v69 | ON | ON | data/v69/gfxlevel.json | fps/v69/gfxlevel/gfxlevel.gd | tests/v69gfx | off line |  | Claude1 | 69 / 72 | - |
| ghost_fix_v54 | ON | ON | data/bench/bench_v54.json | (composed) sim/bench/bench_v54/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| ghost_v58 | ON | ON | data/v58/vehicles.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | N07 | Claude1 | 58 / 61 | - |
| ghostfix_v66 | ON | ON | data/v66/vulghost/vulghost.json | (composed) fps/v66/vulghost/loader.gd | tests/v66vulghost | REACH_GHOSTFIX_V66=on | VULGHOST lane (S-2026-11-28, Costa's des | Claude1 | 66 / 69 | - |
| gm_panel_v58 | ON | ON | data/v58/roles.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | N13 | Claude1 | 58 / 61 | - |
| gravlift_v66 | OFF | OFF | data/v66/gravlift.json | fps/v66/gravlift/gravlift.gd | tests/v66gl | - | P46 | Claude1 | 66 / 69 | gravlift_v66: STAYS OFF (Costa i41 closed 14 Dec); see OFF_REASON.md |
| grenadebounce_v59 | ON | ON | data/v59/feela.json | (composed) fps/v59/feela/loader.gd | tests/architecture, tests/operational, tests/v58 +1 | MISSING | V59 lane FEELA (feel list A; Fri 13 Nov  | Claude1 | 59 / 62 | - |
| groundstep_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v67s4_rim | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| guard_close_v56 | ON | ON | data/orders/guard_v56.json | none found | tests, tests/operational | MISSING |  | Claude1 | 56 / 59 | - |
| guard_default_v551 | ON | ON | data/orders/fleetinfo_v551.json | none found | tests, tests/client, tests/operational +5 | MISSING |  | Claude1 | 55 / 58 | - |
| guard_fresh_order_v58 | ON | ON | data/v58/fixmisc6.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58, tests/x9 | MISSING |  | Claude1 | 58 / 61 | - |
| guard_room_v561 | ON | ON | data/orders/lane_a_v561.json | none found | tests, tests/operational, tests/v56_1 | MISSING |  | Claude1 | 56 / 59 | - |
| guard_screen_v55 | ON | ON | data/orders/orders_v55.json | none found | tests, tests/operational, tests/v55 +3 | MISSING |  | Claude1 | 55 / 58 | - |
| guard_spread_v551 | ON | ON | data/orders/fleetinfo_v551.json | none found | tests, tests/operational, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| guard_spread_v56 | ON | ON | data/orders/guard_v56.json | none found | tests, tests/operational, tests/v58 +1 | MISSING |  | Claude1 | 56 / 59 | - |
| guard_standing_v56 | ON | ON | data/orders/guard_v56.json | none found | tests, tests/operational, tests/v55 +3 | MISSING |  | Claude1 | 56 / 59 | - |
| guards_v58 | ON | ON | data/v58/econ.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58 | MISSING | V58 lane ECON switches and numbers, read | Claude1 | 58 / 61 | - |
| guncache_v66 | ON | ON | data/v66/preload.json | fps/v66/preload/preload.gd | tests/v66pre, tests/v66walk | REACH_GUNCACHE_V66=on | PRELOAD (playtest checklist #2, Claude2  | Claude1 | 66 / 69 | - |
| gungoose_v58 | ON | ON | data/v58/reqvar.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | M12R | Claude1 | 58 / 61 | - |
| hangar_cover_m02 | ON | ON | data/merge02/merge02.json | (composed) sim/merge02/loader.gd | tests, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| hangar_layout_v572 | ON | ON | data/v572/hangar.json | (composed) sim/merge02/loader.gd | tests, tests/architecture, tests/operational +1 | MISSING |  | Claude1 | 57 / 60 | - |
| hangar_v581 | ON | ON | data/v581/hangar.json | (composed) sim/v581/loader_sim.gd | tests/operational | MISSING | P58 | Claude1 | 58 / 61 | - |
| hangars_x8 | ON | ON | data/craft/hangars_x8.json | sim/operational/craft/hangars/loader.gd | tests/client, tests/operational, tests/transitions +3 | MISSING |  | Claude1 | None / 70 | - |
| hdgfix_v68 | ON | ON | data/v68/hdgfix.json | fps/v68/hdgfix/hdgfix.gd | tests/operational, tests/v68/oldmodel, tests/v68hdgfix | MISSING |  | Claude1 | 68 / 71 | - |
| health_bars_setting_v551 | ON | ON | data/orders/fleetinfo_v551.json | none found | tests, tests/operational, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| hearnative_v68 | ON | ON | data/v68/sightnative.json | fps/v68/sightnative/sightnative.gd | tests/v68sight | off line | SIGHTNATIVE (9 Dec 2026). Read only by f | Claude1 | 68 / 71 | - |
| heatcool_v64 | ON | ON | data/v64/vitals/vitals.json | (composed) fps/v64/vitals/loader.gd | tests/operational, tests/v64/feel2h | MISSING | FEEL2H | Claude1 | 64 / 67 | - |
| hexgrid_v69 | ON | ON | data/v69/hexgrid.json | fps/v69/hexgrid/hexgrid.gd | tests/v69hexgrid | off line |  | Claude1 | 69 / 72 | - |
| hide_unseen_fire | ON | ON | data/sensors/fog.json | none found | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| hierophant_bays_v53 | ON | ON | data/combat/binds_v53.json | none found | tests, tests/operational, tests/v53 +1 | MISSING |  | Claude1 | 53 / 56 | - |
| hierophant_shield_v51 | ON | ON | data/shields/smooth_v51.json | client/shields/smooth_v51/loader.gd | tests/operational, tests/v51 | MISSING |  | Claude1 | 51 / 54 | - |
| highborn7_v66 | ON | ON | data/v66/highborn7/highborn7.json | fps/v66/highborn7/highborn7.gd | tests/v66dc, tests/v66highborn7, tests/v66skinfold | REACH_HIGHBORN7_V66=on |  | Claude1 | 66 / 69 | - |
| hit_outline_v551 | ON | ON | data/ui/bugfix_v551.json | client/hud/bugfix_v551/loader.gd | tests/operational, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| hit_shape_v55 | ON | ON | data/combat/hit_shape_v55.json | sim/operational/hull/hit_shape_v55/loader.gd | tests/data, tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| hitbox_sim_v63 | ON | ON | data/v63/determ.json | (composed) fps/v63/determ/loader.gd | tests/operational, tests/v63/aibudget, tests/v63/determ +1 | MISSING | V63 lane DETERM (S-2026-11-24-V63; Costa | Claude1 | 63 / 66 | - |
| hitcache_v66 | OFF | ON (reg OFF) | data/v66/cppsoldier.json | (composed) fps/v66/cpp/cpp.gd | tests/v66hitcache | off line | CPPSOLDIER lane (S-2026-11-26-CPPSOLDIER | Claude1 | 66 / 69 | 2026-12-14T15:54:54Z hitcache_v66 ON (with soldierstore_v66): g_hitcache EXACT 0/6600, pose 32.6->18.1 us stand-in; reds FAIL. PC: AIBUDGET-... |
| hitfx_v60 | ON | ON | data/v60/shots.json | (composed) fps/v60/shots/loader.gd | tests/operational, tests/v60/shots | MISSING | P59 | Claude1 | 60 / 63 | - |
| hitlerp_v66 | ON | ON | data/v66/floorwalk.json | (composed) fps/v66/floorwalk/loader.gd | tests/v66/crash, tests/v66desert, tests/v66deslight +3 | REACH_HITLERP_V66=on | Q1 | Claude1 | 66 / 69 | - |
| hitlod_v66 | OFF | OFF | data/v66/brains.json | (composed) fps/v66/brains/brains.gd | none | - | BRAINTHREADS (S-2026-11-27, Experiments/ | Claude1 | 66 / 69 | 2026-12-14T16:04:50Z hitlod_v66 OFF until tonight's AIBUDGET-DESERT row (Claude1 15:58Z). Reason + row in HANDBACK.md |
| hitmark_v572 | ON | ON | data/v572/hangar.json | (composed) sim/merge02/loader.gd | tests, tests/architecture, tests/operational +3 | MISSING |  | Claude1 | 57 / 60 | - |
| hitmarkers_v59 | ON | ON | data/v59/feela.json | (composed) fps/v59/feela/loader.gd | tests/architecture, tests/operational, tests/v58 +1 | MISSING | V59 lane FEELA (feel list A; Fri 13 Nov  | Claude1 | 59 / 62 | - |
| hitshape_craft_v60 | ON | ON | data/v60/shots.json | (composed) fps/v60/shots/loader.gd | tests/operational, tests/v60/shots | MISSING | P59 | Claude1 | 60 / 63 | - |
| hitsound_v59 | ON | ON | data/v59/feela.json | (composed) fps/v59/feela/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | V59 lane FEELA (feel list A; Fri 13 Nov  | Claude1 | 59 / 62 | - |
| hold_fire_v50 | ON | ON | data/combat/hold_v50.json | sim/operational/ai/hold_fire/loader.gd | tests/operational, tests/v50 | MISSING |  | Claude1 | 50 / 53 | - |
| hold_point_v58 | ON | ON | data/v58/mapspirit.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v572, tests/v58 +2 | MISSING | V58 MAPSPIRIT (S-2026-11-06-V58, wave 12 | Claude1 | 58 / 61 | - |
| hostilered_v64 | ON | ON | data/v64/hostile.json | client/v64/hostile/loader.gd | tests/client, tests/operational, tests/v64/feel1 +2 | MISSING | FEEL1 | Claude1 | 64 / 67 | - |
| hover_card_all_v54 | ON | ON | data/ui/ui_v54.json | client/hud/ui_v54/loader.gd | tests/operational, tests/v53, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| hover_card_v53 | ON | ON | data/ui/ui_v53.json | client/hud/ui_v53/loader.gd | tests/operational, tests/v41, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| hover_lag_v53 | ON | ON | data/ui/ui_v53.json | client/hud/ui_v53/loader.gd | tests/operational, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| hoverdrop_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v67s4_fix | REACH_HOVERDROP_V67=on |  | Claude1 | 67 / 70 | - |
| hoverproxy_v66 | ON | ON | data/v66/vulghost/vulghost.json | (composed) fps/v66/vulghost/loader.gd | tests/v66turn, tests/v66vulghost, tests/v67s4_flight +2 | REACH_HOVERPROXY_V66=on | VULGHOST lane (S-2026-11-28, Costa's des | Claude1 | 66 / 69 | - |
| hovertrim_v68 | ON | ON | data/v68/hovertrim.json | (composed) fps/v68/hovertrim/hovertrim.gd | tests/v70swgap | off line |  | Claude1 | 68 / 71 | - |
| hoverweight_v69 | ON | ON | data/v69/hoverweight.json | fps/v69/hoverweight/hoverweight.gd | tests/v69hoverweight | off line |  | Claude1 | 69 / 72 | - |
| hud2_v65 | ON | ON | data/v65/hud2/hud2.json | fps/v65/hud2/loader.gd | tests/operational, tests/v65/hud2 | MISSING | HUD2 | Claude1 | 65 / 68 | - |
| hud_clock_v58 | ON | ON | data/v58/hudkeys.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58 | MISSING | V58 lane HUDKEYS switches and numbers, r | Claude1 | 58 / 61 | - |
| hud_impeccable_v67 | ON | ON | data/v67/hud_impeccable.json | fps/v67/hudimp/hudimp.gd | tests/operational, tests/v67hudimp | MISSING |  | Claude1 | 67 / 70 | - |
| hud_theme_v58 | ON | ON | data/v58/hudkeys.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v581, tests/v59 | MISSING | V58 lane HUDKEYS switches and numbers, r | Claude1 | 58 / 61 | - |
| hudcentre_v66 | OFF | ON (reg OFF) | data/v66/hudc.json | fps/v66/hudc/hudc.gd +1 | tests/v66hudc, tests/v66lance, tests/v67hudc2 +3 | off line |  | Claude1 | 66 / 69 | 2026-12-14T15:04:19Z hudcentre_v66 ON in data: unit PASS + red FAIL; cloud HUDC/BORECACHE inconclusive (no vehicle colliders); PC rows borec... |
| hudtext_v59 | ON | ON | data/v59/hudtext.json | client/view3d_m01/dev_panel_v58.gd | tests/architecture, tests/operational, tests/v59 | MISSING | H5 | Claude1 | 59 / 62 | - |
| hull_blocks_v60 | ON | ON | data/v60/shots.json | (composed) fps/v60/shots/loader.gd | tests/operational, tests/v60/shots | MISSING | P59 | Claude1 | 60 / 63 | - |
| hull_collision_v52 | ON | ON | data/movement/movement_v52.json | none found | tests, tests/operational, tests/strategic +3 | MISSING |  | Claude1 | 52 / 55 | - |
| hull_number_v52 | ON | ON | data/ui/ui_v52.json | client/hud/ui_v52/hull_text.gd +1 | tests/operational, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| hull_yard_tags | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| hulldmg_v66 | ON | ON | data/v66/crash.json | (composed) fps/v66/crash/loader.gd | tests/v66/crash, tests/v66ffx02, tests/v68/r4bcheck +2 | MISSING |  | Claude1 | 66 / 69 | - |
| i2_lod1_heavy_v58 | ON | ON | data/v58/fix3d.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v572 | MISSING | FIX3D | Claude1 | 58 / 61 | - |
| identify_3s | ON | ON | data/sensors/fog.json | none found | tests/operational, tests/v41, tests/v53 | MISSING |  | Claude1 | None / 70 | - |
| impact3d_v64 | ON | ON | data/v64/wfx.json | (composed) fps/v64/wfx/loader.gd | tests/operational, tests/v64/wfx | MISSING | WFX-01 | Claude1 | 64 / 67 | - |
| in_system_jumps | OFF | OFF | data/combat/model.json | (composed) sim/operational/combat/loader.gd | tests/client, tests/operational | - |  | Claude1 | None / 70 | 2026-12-14T17:23Z REMOVAL PLAN ONLY (live test subject; needs scope OK); see REMOVE_HELD.md |
| insideboard_v66 | ON | ON | data/v66/elephantfix/elephantfix.json | fps/v66/elephantfix/insideboard.gd | none | MISSING |  | Claude1 | 66 / 69 | - |
| instantdrop_v59 | ON | ON | data/v59/l2.json | (composed) fps/v59/instantdrop/loader.gd | tests/architecture, tests/merge01, tests/operational +1 | MISSING | V59 lane L2 (S-2026-11-13-V59) | Claude1 | 59 / 62 | - |
| interdict_at_war_v52 | ON | ON | data/interdict/interdictor_x9.json | (composed) sim/operational/interdict/loader.gd | tests, tests/operational, tests/v52 +1 | MISSING |  | Claude1 | 52 / 55 | - |
| interdict_build_v52 | ON | ON | data/interdict/interdictor_x9.json | (composed) sim/operational/interdict/loader.gd | tests, tests/operational, tests/v52 +2 | MISSING |  | Claude1 | 52 / 55 | - |
| interdict_microjump_v52 | ON | ON | data/interdict/interdictor_x9.json | (composed) sim/operational/interdict/loader.gd | tests, tests/operational, tests/v52 +1 | MISSING |  | Claude1 | 52 / 55 | - |
| interdictor_x9 | ON | ON | data/interdict/interdictor_x9.json | sim/operational/interdict/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| interpvis_v66 | ON | ON | data/v66/drawmerge/livemerge.json | (composed) fps/v66/drawmerge/loader.gd | tests/v70interpvis | off line | J-20261128-95 | Claude2 | 66 / 69 | 2026-12-14T15:18Z interpvis_v66 ON DONE cloud: gauge PASS / red FAIL, golden dumps identical, inert unless physics interpolation is on; PLAY... |
| investigate_contacts | ON | ON | data/sensors/fog.json | none found | tests/operational, tests/v41, tests/v41_1 | MISSING |  | Claude1 | None / 70 | - |
| ion_broadside_v56 | ON | ON | data/combat/subjugator_ion_fx12.json | sim/operational/combat/subjugator_ion_fx12/loader.gd | tests/operational | MISSING |  | Claude1 | 56 / 59 | - |
| j50_fence | ON | ON | data/j50/aircraft_fx.json | none found | tests/j41, tests/j50r2, tests/operational | MISSING | J-20261128-50 | Claude1 | None / 70 | - |
| jetstall_craftstall_v68 | ON | ON | data/v66/bfflight.json | fps/v69/stallflight/stallflight.gd | tests/v69stallflight | off line |  | Claude1 | 68 / 71 | - |
| jetstall_nodouble_v68 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v68/oldmodel, tests/v68jetstall, tests/v68moth | off line |  | Claude1 | 68 / 71 | - |
| jetstall_onegee_v68 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v70swgap | off line |  | Claude1 | 68 / 71 | - |
| jetstall_v66 | ON | ON | data/v66/bfflight.json | (composed) fps/v66/bfflight/loader.gd +1 | tests/v66bfflight, tests/v67s4_flight, tests/v68/ri_flight +2 | REACH_JETSTALL_V66=on |  | Claude1 | 66 / 69 | - |
| jump_area_v55 | ON | ON | data/movement/travel_v55.json | none found | tests, tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| jump_hold_v55 | ON | ON | data/movement/travel_v55.json | none found | tests, tests/operational | MISSING |  | Claude1 | 55 / 58 | - |
| jump_markers_v54 | ON | ON | data/ui/ui_v54.json | client/hud/ui_v54/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| jump_refill_v561 | ON | ON | data/orders/lane_a_v561.json | none found | tests, tests/operational, tests/v53 +2 | MISSING |  | Claude1 | 56 / 59 | - |
| junk_outline_v54 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| junk_rect_v53 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd | tests/operational, tests/v49, tests/v52 +3 | MISSING |  | Claude1 | 53 / 56 | - |
| junk_slots_v52 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd | tests/operational, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| junk_station_v54 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| kerel_floor_v62 | ON | ON | data/v62/kerel_floor.json | (composed) fps/v62/kerel_floor/loader.gd | tests/operational, tests/v62/chk_kerel_on, tests/v62/kerel_floor +6 | MISSING | V62 lane KEREL-FLOOR (S-2026-11-20-V62;  | Claude1 | 62 / 65 | - |
| kerel_garrison_v62 | ON | ON | data/v62/kerel_garrison.json | (composed) fps/v62/kerel_garrison/loader.gd | tests/operational, tests/v62/chk_kerel_on, tests/v62/kerel_garrison +4 | MISSING | LEAD-9 | Claude1 | 62 / 65 | - |
| kerel_r2_v62 | ON | ON | data/v62/kerel/kerel.json | (composed) fps/v62/kerel/loader.gd | tests/chk1b, tests/kspawn_step0, tests/operational +9 | MISSING | V62 KEREL-MAP (S-2026-11-20-V62). Switch | Claude1 | 62 / 65 | - |
| kerel_split_v63 | ON | ON | data/v62/kerel/kerel.json | (composed) fps/v62/kerel/loader.gd | tests/operational, tests/v63/ksplit | MISSING | V62 KEREL-MAP (S-2026-11-20-V62). Switch | Claude1 | 63 / 66 | - |
| kerelfall_v59 | ON | ON | data/v59/feela.json | (composed) fps/v59/feela/loader.gd | tests/architecture, tests/operational, tests/v58 +1 | MISSING | V59 lane FEELA (feel list A; Fri 13 Nov  | Claude1 | 59 / 62 | - |
| keymap_v572 | ON | ON | data/v572/input.json | (composed) fps/v572/loader.gd | tests/architecture, tests/operational, tests/v55_1 +2 | MISSING | V57_2 lane INPUT (S-2026-11-06-V572). On | Claude1 | 57 / 60 | - |
| keys_v551 | ON | ON | data/ui/keys_v551.json | client/hud/keys_v551/loader.gd | tests/operational, tests/v55, tests/v55_1 +2 | MISSING |  | Claude1 | 55 / 58 | - |
| keys_v58 | ON | ON | data/v58/hudkeys.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v572, tests/v58 | MISSING | V58 lane HUDKEYS switches and numbers, r | Claude1 | 58 / 61 | - |
| killcredit_v68 | ON | ON | data/v68/crewfix.json | fps/v68/crewfix/loader.gd | tests/v68crewfix | off line | V68 CREWFIX (Costa 10 Dec 12 | Claude1 | 68 / 71 | - |
| knockback_heavy_only_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| know_jump_v53 | ON | ON | data/interdict/know_jump_v53.json | none found | tests, tests/operational, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| kpost_v63 | ON | ON | data/v63/kpost.json | (composed) fps/v63/kpost/loader.gd | tests/operational | MISSING | Lane KPOST (S-2026-11-24-V63; the lead's | Claude1 | 63 / 66 | - |
| labelfix_v68 | ON | ON | data/v68/labelfix.json | fps/v68/labelfix/labelfix.gd | tests/v70swgap | off line |  | Claude1 | 68 / 71 | - |
| lance_air01_v66 | ON | ON | data/v66/lance.json | fps/v66/lance/bind.gd | tests/v66lance | REACH_LANCE_AIR01_V66=on | AIR-01 | Claude1 | 66 / 69 | - |
| lanceguns_v66 | ON | ON | data/v66/lance.json | (composed) fps/v66/lance/loader.gd | tests/v66lance, tests/v70lancetick | REACH_LANCEGUNS_V66=on | AIR-01 | Claude1 | 66 / 69 | - |
| landproxy_v66 | ON | ON | data/v66/vulghost/vulghost.json | (composed) fps/v66/vulghost/loader.gd | tests/v67s4_flight | REACH_LANDPROXY_V66=on | VULGHOST lane (S-2026-11-28, Costa's des | Claude1 | 66 / 69 | - |
| leanacc_v66 | ON | ON | data/v66/l2feel.json | (composed) fps/v66/l2feel/loader.gd | tests/v66l2 | REACH_LEANACC_V66=on | J-20261128-97 | Claude1 | 66 / 69 | - |
| leanwg_v59 | ON | ON | data/v59/feela.json | (composed) fps/v59/feela/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | V59 lane FEELA (feel list A; Fri 13 Nov  | Claude1 | 59 / 62 | - |
| leash_cover_v58 | ON | ON | data/v58/fixsoldier.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58, tests/v63/memory | MISSING | V58 lane FIXSOLDIER switches (wave 15),  | Claude1 | 58 / 61 | - |
| legrest_v66 | ON | ON | data/v66/skinfold.json | fps/v66/skinfold/skinfold.gd | tests/v66skinfold | REACH_LEGREST_V66=on | J-20261128-122 | Claude1 | 66 / 69 | - |
| lift_v58 | ON | ON | data/v58/anim2.json | fps/v58/lift_v58.gd | tests/operational, tests/v58 | MISSING | ANIM2 | Claude1 | 58 / 61 | - |
| lightbolt_j80 | OFF | ON (reg OFF) | data/v65/vfx2/vfx2.json | fps/v65/vfx2/lightbolt.gd | tests/j80, tests/operational | off line | VFX2 | Claude1 | 65 / 68 | 2026-12-14T15:34:49Z lightbolt_j80 ON (Costa yes 15:13Z + Claude1 correction 15:24Z; Titan Beetle excluded via keep_lead): diff b26551e5, ga... |
| lightdoor_v61 | ON | ON | data/v61/lightdoor.json | (composed) fps/v61/lightdoor/loader.gd | tests/operational | MISSING | V61 lane LIGHTDOOR-A switches (Tue 17 No | Claude1 | 61 / 64 | - |
| livemerge_v66 | ON | ON | data/v66/drawmerge/livemerge.json | fps/v66/drawmerge/livemerge.gd | none | REACH_LIVEMERGE_V66=on | J-20261128-95 | Claude1 | 66 / 69 | - |
| loadscreen_v60 | ON | ON | data/v60/loadscreen.json | client/app.gd | tests/operational, tests/v64/detfix | MISSING | LEAD-3 | Claude1 | 60 / 63 | - |
| lrv_v59 | ON | ON | data/v59/feelb2.json | (composed) fps/v59/feelb2/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | FEELB2 | Claude1 | 59 / 62 | - |
| lsstrip_v66 | ON | ON | data/v66/vulghost/vulghost.json | (composed) fps/v66/vulghost/loader.gd | none | REACH_LSSTRIP_V66=on | VULGHOST lane (S-2026-11-28, Costa's des | Claude1 | 66 / 69 | - |
| mac_bow_v49 | ON | ON | data/combat/mac_bow_v49.json | sim/operational/hull/mac_bow/loader.gd | tests/client, tests/operational, tests/v49 | MISSING |  | Claude1 | 49 / 52 | - |
| mac_fx04 | ON | ON | data/combat/unsc_v47.json | none found | tests, tests/client, tests/operational +3 | MISSING |  | Claude1 | None / 70 | - |
| mac_ladder_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| mac_tight_v53 | ON | ON | data/combat/mac_tight_v53.json | sim/operational/combat/mac_tight_v53/loader.gd | tests/client, tests/operational, tests/v49 +1 | MISSING |  | Claude1 | 53 / 56 | - |
| mammoth_greybox_v68 | ON | ON | data/v68/mammoth_greybox.json | fps/v68/mammoth/mammoth_greybox.gd +1 | tests/v68/mammoth | off line |  | Claude1 | 68 / 71 | - |
| manualinterp_v66 | ON | ON | data/v66/drawmerge/livemerge.json | (composed) fps/v66/drawmerge/loader.gd | tests/v66nose, tests/v66onew, tests/v67crew77 +1 | REACH_MANUALINTERP_V66=on | J-20261128-95 | Claude1 | 66 / 69 | - |
| mapfix_v60 | ON | ON | data/v60/mapfix_a.json +1 | fps/v60/mapfix_a/loader.gd +1 | tests/architecture, tests/operational, tests/v60/mapfix_a +1 | MISSING | P59 | Claude1 | 60 / 63 | - |
| mapspirit_v59 | ON | ON | data/v59/mapa.json | (composed) fps/v59/mapa/loader.gd | tests/architecture, tests/operational, tests/v58 +5 | MISSING | C-2 | Claude1 | 59 / 62 | - |
| member_join_v59 | ON | ON | data/v59/frigates.json | none found | tests, tests/architecture, tests/operational +1 | MISSING | H4 | Claude1 | 59 / 62 | - |
| menu_load_v59 | ON | ON | data/v59/onesave.json | (composed) fps/v59/onesave/loader.gd | tests/operational, tests/v59 | MISSING | P58 | Claude1 | 59 / 62 | - |
| meshlod_v65 | ON | ON | data/v65/lod/lod.json | (composed) fps/v65/lod/loader.gd | tests/operational, tests/v65/lod, tests/v66/crash/fixtures | MISSING | V65 lane LOD (S-2026-11-25-V65; Costa ap | Claude1 | 65 / 68 | - |
| micro_jump_travel_v52 | ON | ON | data/movement/micro_jump_x27.json | client/fx/fx09/catch_notice.gd +2 | tests/operational, tests/v50, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| micro_jump_x27 | ON | ON | data/movement/micro_jump_x27.json | sim/operational/movement/micro_jump/loader.gd | tests/operational, tests/v52 | MISSING |  | Claude1 | None / 70 | - |
| mining_v58 | ON | ON | data/v58/econ.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | V58 lane ECON switches and numbers, read | Claude1 | 58 / 61 | - |
| minspeed_v571 | ON | ON | data/merge021/slice_flight_v571.json | none found | tests, tests/operational, tests/v65/dropmode/fixtures +4 | MISSING |  | Claude1 | 57 / 60 | - |
| mongoose_v58 | ON | ON | data/v58/vehicles.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | N07 | Claude1 | 58 / 61 | - |
| morale_cause_v51 | ON | ON | data/leaders/morale_cause_v51.json | sim/operational/admirals/morale_cause/loader.gd | tests/operational, tests/v51 | MISSING |  | Claude1 | 51 / 54 | - |
| morale_floors_v49 | ON | ON | data/leaders/morale_floors_v49.json | sim/operational/admirals/morale_floors/loader.gd | tests/operational, tests/v49, tests/x7 | MISSING |  | Claude1 | 49 / 52 | - |
| morale_loss_v50 | ON | ON | data/leaders/morale_loss_v50.json | sim/operational/admirals/morale_loss/loader.gd | tests/operational, tests/v49, tests/v50 +2 | MISSING |  | Claude1 | 50 / 53 | - |
| mothp3_v69 | ON | ON | data/v69/mothp3.json | fps/v69/mothp3/mothp3.gd | tests/v69mothp3 | off line | MOTHP3 | Claude1 | 69 / 72 | - |
| motion_m021 | ON | ON | data/merge02/merge02.json | (composed) sim/merge02/loader.gd | tests, tests/merge021, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| movenoise_v67 | ON | ON | data/v67/movenoise.json | fps/v67/movenoise/movenoise.gd | tests/operational, tests/v67s4_noise | REACH_MOVENOISE_V67=on |  | Claude1 | 67 / 70 | - |
| movepace_v67 | ON | ON | data/v67/survival_waves.json | fps/v67/survival/movepace.gd | tests/operational, tests/v67surv | MISSING | J-126 | Claude1 | 67 / 70 | - |
| movmerge_v66 | ON | ON | data/v66/desert/desert.json | fps/v66/desert/movmerge.gd | tests/v66dg, tests/v66walk | REACH_MOVMERGE_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| mults_v54 | ON | ON | data/bench/bench_v54.json | (composed) sim/bench/bench_v54/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| names_v1 | ON | ON | data/v66/names/names_v1.json | fps/v66/names/names.gd +1 | tests/v66ffx02, tests/v66names, tests/v68moth | REACH_NAMES_V1=on | J-20261128-111 | Claude1 | 66 / 69 | - |
| navguard_v60 | ON | ON | data/v60/squad.json | (composed) fps/v60/squad/loader.gd | tests/operational | MISSING | V60 lane SQUAD (S-2026-11-15-V60; Costa  | Claude1 | 60 / 63 | - |
| nebula_sight | ON | ON | data/sensors/fog.json | none found | tests/operational, tests/v41_1 | MISSING |  | Claude1 | None / 70 | - |
| net_m02 | ON | ON | data/merge02/merge02.json | client/merge02/net/m02_host_main.gd | tests, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| no_keep_v53 | ON | ON | data/bench/sandbox_v53.json | (composed) sim/bench/sandbox_v53/loader.gd | tests/operational | MISSING |  | Claude1 | 53 / 56 | - |
| no_tracer_v54 | ON | ON | data/fx/shot_looks_v54.json | none found | tests, tests/operational | MISSING |  | Claude1 | 54 / 57 | - |
| nopush_v571 | ON | ON | data/merge021/slice_flight_v571.json | none found | tests, tests/operational | MISSING |  | Claude1 | 57 / 60 | - |
| nosefwd_v68 | ON | ON | data/v68/nosefwd.json | fps/v68/nosefwd/nosefwd.gd | tests/v68nosefwd | REACH_NOSEFWD_V68=on |  | Claude1 | 68 / 71 | - |
| noseout_v581 | OFF | OFF | data/v581/hangar.json | (composed) sim/v581/loader_sim.gd | tests/operational, tests/v581 | - | P58 | Claude1 | 58 / 61 | 2026-12-14T14:39Z DECIDED noseout_v581 stays OFF: written reason (PARKED58 + PELICANDROP red with ON), Spirit hangar not in the desert demo ... |
| npcdoors_v59 | ON | ON | data/v59/npcdoors.json | fps/v59/npcdoors/planner.gd | tests/architecture, tests/operational, tests/v59 | MISSING | P58 | Claude1 | 59 / 62 | - |
| nuke_pd_v52 | ON | ON | data/combat/nukes_v52.json | (composed) sim/bench/stats_v551/loader.gd | tests, tests/operational, tests/v52 +1 | MISSING |  | Claude1 | 52 / 55 | - |
| nukes_capitals_v52 | ON | ON | data/combat/nukes_v52.json | (composed) sim/bench/stats_v551/loader.gd | tests, tests/data, tests/operational +3 | MISSING |  | Claude1 | 52 / 55 | - |
| objectives_v59 | OFF | OFF | data/v59/mapb.json | fps/v59/mapb/loader.gd | tests/architecture, tests/operational, tests/v59/mapb | - | MAP5 | Claude1 | 59 / 62 | objectives_v59 / OFF: written blocker (MAPA fold) now cleared, walk check owed (proposed queue item), not in the desert demo; OFF_REASON.md ... |
| one_clock_v551 | ON | ON | data/ui/keys_v551.json | client/hud/keys_v551/loader.gd | tests/operational | MISSING |  | Claude1 | 55 / 58 | - |
| one_voice_v551 | ON | ON | data/ui/keys_v551.json | client/hud/keys_v551/loader.gd | tests/operational, tests/v55_1, tests/x2 | MISSING |  | Claude1 | 55 / 58 | - |
| onereticle_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational | REACH_ONERETICLE_V67=on |  | Claude1 | 67 / 70 | - |
| onesave_v59 | ON | ON | data/v59/onesave.json | (composed) fps/v59/onesave/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | P58 | Claude1 | 59 / 62 | - |
| oobmissile_v66 | ON | ON | data/v66/oobmissile.json | fps/v66/oobmissile/oobmissile.gd | tests/v66oob | REACH_OOBMISSILE_V66=on |  | Claude1 | 66 / 69 | - |
| orbital_slots | OFF | OFF | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/campaign, tests/client, tests/operational +1 | - |  | Claude1 | None / 70 | 2026-12-14T17:23Z REMOVAL DIFF PREPARED + HELD (Claude1 16:50Z rule 8-13); see REMOVE_HELD.md |
| order_icons_v52 | ON | ON | data/ui/ui_v52.json | client/hud/ui_v52/loader.gd | tests/operational | MISSING |  | Claude1 | 52 / 55 | - |
| ors_shield_v53 | ON | ON | data/combat/binds_v53.json | none found | tests, tests/operational, tests/v53 +2 | MISSING |  | Claude1 | 53 / 56 | - |
| outline_shadows | ON | ON | data/sensors/fog.json | none found | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| outpost_field_v52 | ON | ON | data/interdict/interdictor_x9.json | (composed) sim/operational/interdict/loader.gd | tests, tests/operational, tests/v52 +1 | MISSING |  | Claude1 | 52 / 55 | - |
| outpost_mounts_v53 | ON | ON | data/combat/binds_v53.json | none found | tests, tests/operational, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| over_command_pause_v52 | ON | ON | data/ui/ui_v52.json | client/hud/ui_v52/loader.gd | tests/operational, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| over_command_v551 | ON | ON | data/orders/fleetinfo_v551.json | none found | tests, tests/operational, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| pace_x21 | ON | ON | data/movement/cruise_x17.json | sim/operational/movement/cruise/loader.gd +1 | tests/operational, tests/x7, tests/x9 | MISSING |  | Claude1 | None / 70 | - |
| pathfix_gate_v64 | ON | ON | data/v64/pathfix.json | (composed) fps/v64/pathfix/loader.gd | tests/operational, tests/v64/pathfix | MISSING | DIAG3 | Claude1 | 64 / 67 | - |
| pathfix_legcut_v64 | ON | ON | data/v64/pathfix.json | (composed) fps/v64/pathfix/loader.gd | tests/operational, tests/v64/pathfix | MISSING | DIAG3 | Claude1 | 64 / 67 | - |
| pathfix_v64 | OFF | OFF | data/v64/pathfix.json | (composed) fps/v64/pathfix/loader.gd | tests/operational, tests/v64/pathfix | - | DIAG3 | Claude1 | 64 / 67 | pathfix_v64 / STAYS OFF: measured worse ON (REALMOVE 12 vs 9 fail, ZONEPATH red), r7 hangar paths only; OFF_REASON.md / 2026-12-14T15:37:18Z |
| pathstep_v63 | ON | ON | data/v63/pathstep.json | (composed) fps/v63/pathstep/loader.gd | tests/operational | MISSING | WAVEFIX Step 3 (S-2026-11-22-WAVEFIX, fo | Claude1 | 63 / 66 | - |
| pdhits_v61 | ON | ON | data/v61/veh.json | (composed) fps/v61/veh/loader.gd | tests/operational, tests/v61 | MISSING | P60 | Claude1 | 61 / 64 | - |
| pelcrab_v66 | ON | ON | data/v66/l2feel.json | (composed) fps/v66/l2feel/loader.gd | tests/v66l2 | REACH_PELCRAB_V66=on | J-20261128-97 | Claude1 | 66 / 69 | - |
| pelmerge_v68 | ON | ON | data/v68/perf68.json | (composed) fps/v68/perf68/perf68.gd | tests/operational, tests/v68pelmerge, tests/v69drbc12 | MISSING |  | Claude1 | 68 / 71 | - |
| pelmodefx_v66 | ON | ON | data/v66/pelmode.json | fps/v66/pelmode/pelmode.gd | tests/v66pelmode, tests/v68engfx | REACH_PELMODEFX_V66=on |  | Claude1 | 66 / 69 | - |
| pelsite_open95_v66 | OFF | ON (reg OFF) | data/v66/desert/desert.json | fps/v66/desert/pelsite.gd | tests/operational, tests/v70pel95 | off line | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:27Z pelsite_open95_v66 ON (with rear95; diff 3fabbeaa) |
| pelsite_rear95_v68 | OFF | ON (reg OFF) | data/v66/desert/desert.json | fps/v66/desert/pelsite.gd | tests/operational, tests/v68wreck, tests/v70pel95 | off line | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 68 / 71 | 14:27Z pelsite_rear95_v68 + wreck95 + open95 ON, PEL95 4/4, red 4/4 FAIL, PC LIP95 01g + frame row Tue 15 Dec |
| pelsite_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v66deslight | REACH_PELSITE_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| pelsite_wreck95_v66 | OFF | ON (reg OFF) | data/v66/desert/desert.json | fps/v66/desert/pelsite.gd | tests/operational, tests/v68wreck, tests/v70pel95 | off line | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:27Z pelsite_wreck95_v66 ON (with rear95; diff 3fabbeaa) |
| perf_v61 | OFF | ON (reg OFF) | data/v61/perf.json | (composed) fps/v61/perf/loader.gd | tests/operational, tests/v61, tests/v61perf | off line | V61 lane PERF (S-2026-11-17-V61; Costa,  | Claude1 | 61 / 64 | 2026-12-14T16:12:32Z perf_v61 ON: g_perf61 3/3, red FAIL, hangar AI log == base. PC: SPIKES61 3-min + GAIT/GAITR7 (14 Dec evening, fallback ... |
| phantom_wave_v58 | ON | ON | data/merge021/slice_flight_v571.json | none found | tests, tests/operational, tests/v58 | MISSING |  | Claude1 | 58 / 61 | - |
| plan_budget_v54 | ON | ON | data/pathing/plan_budget_v54.json | none found | tests, tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| planet_double_v53 | ON | ON | data/ui/ui_v53.json | client/hud/ui_v53/loader.gd | tests/operational, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| plasma_bolt_hit_fx14c | ON | ON | data/combat/fx14_v56.json | none found | tests, tests/operational, tests/v54 +1 | MISSING |  | Claude1 | None / 70 | - |
| plasma_bolt_orientation_fx14c | ON | ON | data/combat/fx14_v56.json | none found | tests, tests/operational, tests/v56 | MISSING |  | Claude1 | None / 70 | - |
| plasmaflip_v67 | ON | ON | data/v67/s4g.json | (composed) fps/v67/s4g/s4g.gd | tests/operational | REACH_PLASMAFLIP_V67=on |  | Claude1 | 67 / 70 | - |
| play_beats_default_v56 | ON | ON | data/orders/guard_v56.json | none found | tests, tests/operational, tests/v56 +2 | MISSING |  | Claude1 | 56 / 59 | - |
| playbook_v54 | ON | ON | data/combat/playbook_v54.json | sim/operational/ai/playbook_v54/loader.gd | tests/operational, tests/v50, tests/v53 +4 | MISSING |  | Claude1 | 54 / 57 | - |
| playerbody_v66 | ON | ON | data/v66/seatprompt.json | (composed) fps/v66/seatprompt/loader.gd | none | MISSING | V66 SEATPROMPT (Costa 27 Nov) | Claude1 | 66 / 69 | - |
| portal_shake_x27 | ON | ON | data/movement/micro_jump_x27.json | sim/operational/movement/micro_jump/loader.gd | tests/operational, tests/v52 | MISSING |  | Claude1 | None / 70 | - |
| preload_v66 | ON | ON | data/v66/preload.json | fps/v66/preload/preload.gd | tests/v66pre, tests/v66walk, tests/v70loadgate2 | REACH_PRELOAD_V66=on | PRELOAD (playtest checklist #2, Claude2  | Claude1 | 66 / 69 | - |
| press_v571 | ON | ON | data/merge021/slice_flight_v571.json | none found | tests, tests/operational | MISSING |  | Claude1 | 57 / 60 | - |
| preview_label | ON | ON | data/archer/tunables.json | (composed) sim/operational/weapons/archer_v2/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| pulse_pd_v56 | ON | ON | data/combat/combatfix_v56.json | (composed) sim/operational/weapons/v56_combatfix/loader.gd | tests, tests/operational, tests/v56 | MISSING |  | Claude1 | 56 / 59 | - |
| quitclear_v66 | ON | ON | data/v66/quitclear.json | (composed) fps/v66/quitclear/loader.gd | tests/v66quit | MISSING | V66 QUITCRASH (S-2026-11-28-QUITCRASH) | Claude1 | 66 / 69 | - |
| quotes_original_v67 | ON | ON | data/v67/quotes_original.json | client/front_door/quotes_original_v67.gd | tests/v67/quotes | MISSING |  | Claude1 | 67 / 70 | - |
| r7map_ship_v63 | ON | ON | data/v63/kspawn.json | (composed) fps/v63/kspawn/loader.gd | tests/operational, tests/v63/spawnsane | MISSING | Lane KSPAWN (S-2026-11-22-KSPAWN; Costa  | Claude1 | 63 / 66 | - |
| r7wave_v63 | ON | ON | data/v63/r7wave.json | sim/merge02/loader.gd | tests/operational, tests/v63, tests/v65/r7wave | MISSING | WAVEFIX step 4 (S-2026-11-22-WAVEFIX), s | Claude1 | 63 / 66 | - |
| r7wave_v65 | ON | ON | data/v65/r7wave/r7wave.json | sim/v65/r7wave/loader.gd | tests/operational, tests/v65/r7wave | MISSING | V65 lane R7WAVE (S-2026-11-25-V65), swit | Claude1 | 65 / 68 | - |
| radar_v64 | ON | ON | data/v64/radar/radar.json | (composed) fps/v64/radar/loader.gd | tests/operational, tests/v64/feel2r | MISSING | FEEL2R | Claude1 | 64 / 67 | - |
| raider_picket_v56 | ON | ON | data/orders/guard_v56.json | none found | tests, tests/operational | MISSING |  | Claude1 | 56 / 59 | - |
| ramfeel_v66 | ON | ON | data/v66/ramfeel.json | fps/v66/ramfeel/ramfeel.gd | tests/v66rf | REACH_RAMFEEL_V66=on | J-20261128-102 | Claude1 | 66 / 69 | - |
| ramgate_v66 | ON | ON | data/v66/ramgate.json | fps/v66/ramgate/ramgate.gd | tests/v66grip, tests/v66rg | REACH_RAMGATE_V66=on | RAMGATE package 2 (Claude2, 1 Dec 2026;  | Claude1 | 66 / 69 | - |
| range_from_mount | ON | ON | data/combat/model.json | sim/operational/combat/loader.gd | tests/client, tests/v52, tests/x20 +1 | MISSING |  | Claude1 | None / 70 | - |
| range_v50 | ON | ON | data/combat/range_v50.json | sim/operational/weapons/range/loader.gd | tests/operational, tests/v50, tests/x28 | MISSING |  | Claude1 | 50 / 53 | - |
| range_x2_launchers_v55 | ON | ON | data/combat/weapons_v55.json | (composed) sim/operational/weapons/v55/loader.gd | tests, tests/operational, tests/v53 +1 | MISSING |  | Claude1 | 55 / 58 | - |
| range_x2_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| rclick_jump_v55 | ON | ON | data/orders/orders_v55.json | none found | tests, tests/operational, tests/v55 +1 | MISSING |  | Claude1 | 55 / 58 | - |
| react_v571 | ON | ON | data/merge021/slice_flight_v571.json | none found | tests, tests/merge021, tests/operational | MISSING |  | Claude1 | 57 / 60 | - |
| readonly_map_v58 | ON | ON | data/v58/roles.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | N13 | Claude1 | 58 / 61 | - |
| recoilfeel_v66 | OFF | ON (reg OFF) | data/v66/gunlook.json | (composed) fps/v66/gunlook/loader.gd +1 | tests/v66gunlook | off line | J-20261128-97 | Claude1 | 66 / 69 | 2026-12-14T15:05:50Z recoilfeel_v66 ON in data (bind table empty = inert until a vehicle is bound); probe PASS, switch-off red FAIL; PLAY_SA... |
| recoilsusp_v66 | ON | ON | data/v66/l2feel.json | (composed) fps/v66/l2feel/loader.gd | tests/v66gunlook, tests/v66l2 | REACH_RECOILSUSP_V66=on | J-20261128-97 | Claude1 | 66 / 69 | - |
| regen_overrides | ON | ON | data/combat/model.json | (composed) sim/operational/combat/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | None / 70 | - |
| reload_class_v64 | ON | ON | data/v64/feel/feel.json | fps/v64/feel/reload_class.gd | tests/operational, tests/v64/feel1 | MISSING | FEEL1 | Claude1 | 64 / 67 | - |
| reqclose_v59 | ON | ON | data/v59/feelb2.json | (composed) fps/v59/feelb2/loader.gd | tests/architecture, tests/operational, tests/v58 | MISSING | FEELB2 | Claude1 | 59 / 62 | - |
| reqinside_v68 | ON | ON | data/v68/reqinside.json | fps/v68/reqinside/reqinside.gd | tests/v68reqinside | REACH_REQINSIDE_V68=on |  | Claude1 | 68 / 71 | - |
| requisition_v65 | ON | ON | data/v65/vehu/switches.json | fps/v65/vehu/vehu.gd | none | off line | VEH0 | Claude1 | 65 / 68 | - |
| reserve_footprints | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| reversesteer_v61 | ON | ON | data/v61/veh.json | fps/v61/veh/reverse.gd | tests/operational, tests/v61, tests/v65/veh0 | MISSING | P60 | Claude1 | 61 / 64 | - |
| rider77_v67 | ON | ON | data/v67/rider77.json | fps/v67/rider77/rider77.gd | tests/operational, tests/v67crew77, tests/v67putback +1 | MISSING |  | Claude1 | 67 / 70 | - |
| rider_v60 | ON | ON | data/v60/look.json | (composed) fps/v60/look/loader.gd | tests/architecture, tests/operational, tests/v60 | MISSING | P59 | Claude1 | 60 / 63 | - |
| riderfire_v68 | ON | ON | data/v68/crewfix.json | fps/v68/crewfix/loader.gd | tests/v68crewfix | off line | V68 CREWFIX (Costa 10 Dec 12 | Claude1 | 68 / 71 | - |
| riflush_v64 | ON | ON | data/v64/detfix.json | (composed) fps/v64/detfix/loader.gd | tests/operational, tests/v64/detfix, tests/v65/rifix | MISSING | V64 lane DETFIX (S-2026-11-24-V64; Costa | Claude1 | 64 / 67 | - |
| rim_idle_skip_v551 | ON | ON | data/shields/rim_shader_v551.json | client/shields/rim_shader_v551/loader.gd | tests/operational, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| rim_shader_v551 | ON | ON | data/shields/rim_shader_v551.json | client/shields/rim_shader_v551/loader.gd | tests/operational, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| rmfix_v65 | ON | ON | data/v65/rifix/rifix.json | (composed) fps/v65/rifix/loader.gd | none | MISSING | V65 lane RIFIX (S-2026-11-25-V65; cause | Claude1 | 65 / 68 | - |
| rockcell_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v66deslight, tests/v66vulghost | REACH_ROCKCELL_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| rockfit_v68 | ON | ON | data/v68/rockfit/rockfit.json | fps/v68/rockfit/rockfit.gd | tests/v68rockfit, tests/v70beetlewalk | off line | ROCKFIT_V68 (Costa 10 Dec | Claude1 | 68 / 71 | - |
| roles_v55 | ON | ON | data/combat/playbook_v55.json | sim/operational/ai/playbook_v55/loader.gd | tests/operational, tests/v54, tests/v55 +1 | MISSING |  | Claude1 | 55 / 58 | - |
| rollland_v69 | ON | ON | data/v69/rolltakeoff.json | (composed) fps/v69/rolltakeoff/rolltakeoff.gd | tests/v69rolltakeoff, tests/v70foldforce | off line |  | Claude1 | 69 / 72 | - |
| rolltakeoff_v69 | ON | ON | data/v69/rolltakeoff.json | (composed) fps/v69/rolltakeoff/rolltakeoff.gd | tests/v69boost, tests/v69rolltakeoff, tests/v69stallflight +1 | off line |  | Claude1 | 69 / 72 | - |
| rotary_v66 | OFF | ON (reg OFF) | data/v66/gunlook.json | (composed) fps/v66/gunlook/loader.gd +1 | tests/v66gunlook | off line | J-20261128-97 | Claude1 | 66 / 69 | 2026-12-14T15:05:50Z rotary_v66 ON in data (bind table empty = inert until a vehicle is bound); probe PASS, switch-off red FAIL; PLAY_SAFE l... |
| rotate_all_v54 | ON | ON | data/bench/bench_v54.json | (composed) sim/bench/bench_v54/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| rotate_handle_v55 | ON | ON | data/ui/ui_v55.json | client/hud/ui_v55/loader.gd | tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| rotorspool_v68 | ON | ON | data/v68/rotorspool.json | fps/v68/rotorspool/loader.gd | tests/operational, tests/v66/enginedmg, tests/v68/ri_flight +1 | MISSING | V68 ROTORSPOOL (rotorspool_v68) | Claude1 | 68 / 71 | - |
| route_jump_v55 | ON | ON | data/movement/travel_v55.json | none found | tests, tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| route_on_click_v49 | ON | ON | data/ui/ui_v49.json | none found | tests, tests/operational, tests/v49 | MISSING |  | Claude1 | 49 / 52 | - |
| runfix_v60 | ON | ON | data/v60/look.json | (composed) fps/v60/look/loader.gd | tests/architecture, tests/operational, tests/v60 | MISSING | P59 | Claude1 | 60 / 63 | - |
| rungpreset_v59 | OFF | OFF | data/v59/mapb.json | fps/v59/mapb/loader.gd | tests/architecture, tests/operational, tests/v59/mapb | - | MAP5 | Claude1 | 59 / 62 | rungpreset_v59 / OFF: written blocker (MAPA fold) now cleared, walk check owed (proposed queue item), not in the desert demo; OFF_REASON.md ... |
| s4gairsink_v67 | ON | ON | data/v67/s4g.json | (composed) fps/v67/s4g/s4g.gd | tests/operational, tests/v67s4g | REACH_S4GAIRSINK_V67=on |  | Claude1 | 67 / 70 | - |
| s4gpads_v67 | ON | ON | data/v67/s4g.json | (composed) fps/v67/s4g/s4g.gd | tests/operational, tests/v67s4g, tests/v68reqinside | REACH_S4GPADS_V67=on |  | Claude1 | 67 / 70 | - |
| s4gplate_v67 | ON | ON | data/v67/s4g.json | (composed) fps/v67/s4g/s4g.gd | tests/operational | REACH_S4GPLATE_V67=on |  | Claude1 | 67 / 70 | - |
| s4grim_v67 | ON | ON | data/v67/s4g.json | (composed) fps/v67/s4g/s4g.gd | tests/operational | REACH_S4GRIM_V67=on |  | Claude1 | 67 / 70 | - |
| s4gskip_v67 | ON | ON | data/v67/s4g.json | (composed) fps/v67/s4g/s4g.gd | tests/operational | REACH_S4GSKIP_V67=on |  | Claude1 | 67 / 70 | - |
| s4gspawn_v67 | ON | ON | data/v67/s4g.json | (composed) fps/v67/s4g/s4g.gd | tests/operational, tests/v68baserespawn | REACH_S4GSPAWN_V67=on |  | Claude1 | 67 / 70 | - |
| s4gsquads_v67 | ON | ON | data/v67/s4g.json | (composed) fps/v67/s4g/s4g.gd | tests/operational | REACH_S4GSQUADS_V67=on |  | Claude1 | 67 / 70 | - |
| s4gstairs_v67 | ON | ON | data/v67/s4g.json | (composed) fps/v67/s4g/s4g.gd | tests/operational, tests/v67s4g | REACH_S4GSTAIRS_V67=on |  | Claude1 | 67 / 70 | - |
| s4gstart_v67 | ON | ON | data/v67/s4g.json | (composed) fps/v67/s4g/s4g.gd | tests/golden, tests/operational, tests/v70capsplace +4 | REACH_S4GSTART_V67=on |  | Claude1 | 67 / 70 | - |
| sabre_m02 | ON | ON | data/merge02/merge02.json | (composed) sim/merge02/loader.gd | tests, tests/architecture, tests/merge02 +3 | MISSING |  | Claude1 | None / 70 | - |
| salvage_fx_v49 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd | tests/operational | MISSING |  | Claude1 | 49 / 52 | - |
| salvage_x15 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd | tests/data, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| salvage_zoom_v50 | ON | ON | data/combat/aftermath_v50.json | (composed) sim/operational/aftermath/loader.gd | tests/operational, tests/v50, tests/v51 +1 | MISSING |  | Claude1 | 50 / 53 | - |
| salvo_v66 | OFF | ON (reg OFF) | data/v66/gunlook.json | (composed) fps/v66/gunlook/loader.gd +1 | tests/v66gunlook | off line | J-20261128-97 | Claude1 | 66 / 69 | 2026-12-14T15:05:50Z salvo_v66 ON in data (bind table empty = inert until a vehicle is bound); probe PASS, switch-off red FAIL; PLAY_SAFE li... |
| sandbox_menu_v53 | ON | ON | data/bench/sandbox_v53.json | (composed) sim/bench/sandbox_v53/loader.gd | tests/operational, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| save_banks_v49 | ON | ON | data/save/save_x16.json | sim/save/banks.gd +1 | tests/operational | MISSING |  | Claude1 | 49 / 52 | - |
| save_compat_v60 | ON | ON | data/v60/save_compat.json | client/save/save_ui.gd +1 | tests/architecture, tests/operational, tests/v60 | MISSING | V60 lane LOAD (S-2026-11-15-V60, the lea | Claude1 | 60 / 63 | - |
| save_galaxy_v50 | ON | ON | data/save/save_x16.json | sim/save/loader.gd | tests/operational | MISSING |  | Claude1 | 50 / 53 | - |
| save_history_v53 | ON | ON | data/save/save_x16.json | sim/save/loader.gd | tests/operational, tests/v70oldsave, tests/v70saveblobsha +1 | MISSING |  | Claude1 | 53 / 56 | - |
| save_meta_v51 | ON | ON | data/save/save_x16.json | sim/save/loader.gd | tests/operational | MISSING |  | Claude1 | 51 / 54 | - |
| save_x16 | ON | ON | data/save/save_x16.json | sim/save/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| scar_carry_v50 | ON | ON | data/combat/aftermath_v50.json | (composed) sim/operational/aftermath/loader.gd | tests/operational, tests/v50 | MISSING |  | Claude1 | 50 / 53 | - |
| score_v64 | ON | ON | data/v64/score.json | (composed) fps/v64/score/loader.gd | tests/operational, tests/v64/feel2s | MISSING | FEEL2S | Claude1 | 64 / 67 | - |
| scorpion_v58 | ON | ON | data/v58/vehicles.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | N07 | Claude1 | 58 / 61 | - |
| screens_v581 | ON | ON | data/v581/screens.json | (composed) fps/v581/screens/loader.gd | tests/operational, tests/v581 | MISSING | V58_1 lane SCREENS switch (Costa's play  | Claude1 | 58 / 61 | - |
| screens_v59 | ON | ON | data/v59/screens.json | (composed) fps/v59/screens/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | C-4 | Claude1 | 59 / 62 | - |
| sdv_mirror_v55 | ON | ON | data/combat/sdv_mirror_v55.json | sim/operational/ai/hold_fire/sdv_mirror_v55/loader.gd | tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| seatdoor_guard_turrets_v59 | ON | ON | data/v59/seatdoor.json | (composed) fps/v59/seatdoor/loader.gd | tests/architecture, tests/operational, tests/v58 | MISSING | P58 | Claude1 | 59 / 62 | - |
| seatdoor_kerel_v59 | ON | ON | data/v59/seatdoor.json | (composed) fps/v59/seatdoor/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | P58 | Claude1 | 59 / 62 | - |
| seatdoor_split_v59 | ON | ON | data/v59/seatdoor.json | (composed) fps/v59/seatdoor/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | P58 | Claude1 | 59 / 62 | - |
| seatdoor_v59 | ON | ON | data/v59/seatdoor.json | fps/v59/seatdoor/door.gd | tests/architecture, tests/operational, tests/v59 +2 | MISSING | P58 | Claude1 | 59 / 62 | - |
| seatprompt_v66 | ON | ON | data/v66/seatprompt.json | (composed) fps/v66/seatprompt/loader.gd | tests/v66desert | MISSING | V66 SEATPROMPT (Costa 27 Nov) | Claude1 | 66 / 69 | - |
| seen_field_v53 | ON | ON | data/interdict/know_jump_v53.json | none found | tests, tests/operational, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| sensor_fog | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/operational, tests/v41 | MISSING |  | Claude1 | None / 70 | - |
| sensor_ratio | ON | ON | data/sensors/fog.json | none found | tests/operational, tests/v41, tests/v44 | MISSING |  | Claude1 | None / 70 | - |
| settle_v66 | ON | ON | data/v66/l2feel.json | (composed) fps/v66/l2feel/loader.gd | tests/v66l2, tests/v67beetle88 | REACH_SETTLE_V66=on | J-20261128-97 | Claude1 | 66 / 69 | - |
| settleveh_v67 | ON | ON | data/v67/settleveh.json | fps/v67/settleveh/settleveh.gd | tests/operational, tests/v67beetle88, tests/v67putback | MISSING |  | Claude1 | 67 / 70 | - |
| shadowcut_v68 | OFF | ON (reg OFF) | data/v68/perf68.json | (composed) fps/v68/perf68/perf68.gd | tests/operational, tests/v68perf68, tests/v70seatshadow | off line |  | Claude1 | 68 / 71 | 2026-12-14T15:42:51Z visrange_v68 + shadowcut_v68 ON in data: gauge g_perf68 8/8, reds FAIL; PC perf walk + look row decides (GUESS numbers)... |
| shake_click_v551 | ON | ON | data/ui/bugfix_v551.json | client/hud/bugfix_v551/loader.gd | tests/operational, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| shake_v49 | ON | ON | data/ui/ui_v49.json | none found | tests, tests/operational, tests/v49 | MISSING |  | Claude1 | 49 / 52 | - |
| shellkill_v66 | ON | ON | data/v66/l2feel.json | (composed) fps/v66/l2feel/loader.gd | tests/v66l2, tests/v67s4_fix | REACH_SHELLKILL_V66=on | J-20261128-97 | Claude1 | 66 / 69 | - |
| shellspeed_v61 | ON | ON | data/v61/veh.json | fps/v61/veh/shell.gd | tests/operational, tests/v61 | MISSING | P60 | Claude1 | 61 / 64 | - |
| shield_blocks_all | ON | ON | data/combat/model.json | sim/operational/combat/loader.gd | tests/client, tests/operational, tests/v47_1 +2 | MISSING |  | Claude1 | None / 70 | - |
| shield_bubble_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v53 +1 | MISSING |  | Claude1 | 54 / 57 | - |
| shield_edge_v50 | ON | ON | data/combat/aftermath_v50.json | (composed) sim/operational/aftermath/loader.gd | tests/operational, tests/v50 | MISSING |  | Claude1 | 50 / 53 | - |
| shield_hit_v551 | ON | ON | data/combat/shield_hit_v551.json | sim/operational/combat/shield_hit_v551/loader.gd | tests/operational, tests/v47_1, tests/v52 +3 | MISSING |  | Claude1 | 55 / 58 | - |
| shield_r7_v61 | ON | ON | data/v61/shield.json | sim/operational/combat/shield_r7_v61/loader.gd | tests/operational, tests/v61/shield | MISSING |  | Claude1 | 61 / 64 | - |
| shield_regen_tenth_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| shield_ripple_face_v52 | ON | ON | data/combat/focus_spread_v52.json | sim/operational/ai/focus_spread_v52/loader.gd | tests/operational, tests/v47_1, tests/v52 +1 | MISSING |  | Claude1 | 52 / 55 | - |
| shield_two_rate_v55 | ON | ON | data/combat/weapons_v55.json | (composed) sim/operational/weapons/v55/loader.gd | tests, tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| shields_x14 | ON | ON | data/shields/x14.json | client/shields/loader.gd | tests/operational, tests/x14 | MISSING |  | Claude1 | None / 70 | - |
| shift_queue_v55 | ON | ON | data/orders/orders_v55.json | none found | tests, tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| ship_materialise | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/client, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| ship_panel_v49 | ON | ON | data/ui/ui_v49.json | none found | tests, tests/operational, tests/v49 | MISSING |  | Claude1 | 49 / 52 | - |
| ship_panel_v50 | ON | ON | data/ui/ui_v50.json | none found | tests, tests/operational, tests/v49 +2 | MISSING |  | Claude1 | 50 / 53 | - |
| shipcoll_v68 | ON | ON | data/v68/shipcoll/shipcoll.json | fps/v68/shipcoll/shipcoll.gd | tests/v70swgap | off line | SHIPCOLL_V68 (Costa 10 Dec | Claude1 | 68 / 71 | - |
| shot_sounds_v45 | ON | ON | data/audio/shot_sounds_v45.json | client/audio/config.gd | tests/client, tests/operational | MISSING |  | Claude1 | 45 / 48 | - |
| shots_k_v561 | ON | ON | data/combat/shots_v561.json | (composed) sim/operational/weapons/shots_v561/loader.gd | tests, tests/operational, tests/v56 +1 | MISSING |  | Claude1 | 56 / 59 | - |
| shots_live_v561 | ON | ON | data/combat/shots_v561.json | (composed) sim/operational/weapons/shots_v561/loader.gd | tests, tests/operational, tests/v56 +1 | MISSING |  | Claude1 | 56 / 59 | - |
| shots_m02 | ON | ON | data/merge02/merge02.json | client/merge02/fps_door_m02.gd | tests, tests/merge02, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| siege_cannon_v54 | ON | ON | data/combat/siege_v54.json | sim/operational/combat/siege_v54/loader.gd | tests/operational, tests/v49 | MISSING |  | Claude1 | 54 / 57 | - |
| siege_hardware_v54 | ON | ON | data/combat/siege_v54.json | client/fx/siege_v54/draw.gd +2 | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| siege_impact_fx14 | ON | ON | data/combat/fx14_v56.json | none found | tests, tests/operational, tests/v56 | MISSING |  | Claude1 | None / 70 | - |
| siege_range_v55 | ON | ON | data/combat/weapons_v55.json | (composed) sim/operational/weapons/v55/loader.gd | tests, tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| sight_by_class | ON | ON | data/sensors/fog.json | none found | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| sightnative_v68 | OFF | ON (reg OFF) | data/v68/sightnative.json | fps/v68/sightnative/sightnative.gd | none | off line | SIGHTNATIVE (9 Dec 2026). Read only by f | Claude1 | 68 / 71 | 2026-12-14T16:02:01Z sightnative_v68 ON: shadow 33,086 answers 0 diffs, AI log ON==OFF, red nohead FAIL. PC: AIBUDGET-DESERT tonight + run_s... |
| sights_low_v58 | ON | ON | data/v58/world.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58 | MISSING | V58 lane WORLD switches and numbers, rea | Claude1 | 58 / 61 | - |
| silhouette_v55 | ON | ON | data/ui/ui_v55.json | client/hud/ui_v55/loader.gd | tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| simeye_v64 | ON | ON | data/v64/detfix.json | (composed) fps/v64/detfix/loader.gd | tests/operational, tests/v64/detfix, tests/v64/prep1 | MISSING | V64 lane DETFIX (S-2026-11-24-V64; Costa | Claude1 | 64 / 67 | - |
| sins_models_v572 | ON | ON | data/v572/models.json | client/merge02/sins_v572.gd | tests/architecture, tests/operational | MISSING |  | Claude1 | 57 / 60 | - |
| site_yards | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| size_draw_v55 | ON | ON | data/ui/size_draw_v55.json | client/render/size_draw_v55/loader.gd | tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| skinsoldier_v66 | ON | ON | data/v66/skinsoldier.json | fps/v66/skinsoldier/skinsoldier.gd | tests/v66skin, tests/v66skinfold | REACH_SKINSOLDIER_V66=on | J-20261128-122 | Claude1 | 66 / 69 | - |
| slopehug_v68 | ON | ON | data/v68/bulltrack.json | fps/v68/bulltrack/loader.gd | tests/v68bulltrack | MISSING | V68 BULLTRACK (Costa 10 Dec 01 | Claude1 | 68 / 71 | - |
| smp1_v58 | ON | ON | data/v58/smp1.json | sim/merge02/transport_sm.gd | tests/operational, tests/v58 | MISSING | SMP1 | Claude1 | 58 / 61 | - |
| snd04_buses_v50 | ON | ON | data/audio/sound_snd04.json | none found | tests, tests/operational, tests/v50 | MISSING |  | Claude1 | 50 / 53 | - |
| snd04_levels_v50 | ON | ON | data/audio/sound_snd04.json | none found | tests, tests/operational, tests/v50 | MISSING |  | Claude1 | 50 / 53 | - |
| sndguard_v66 | ON | ON | data/v66/sndguard.json | fps/v66/sndguard/sndguard.gd | tests/v66snd, tests/v66sndguard | REACH_SNDGUARD_V66=on |  | Claude1 | 66 / 69 | - |
| sndpick_v67 | ON | ON | data/v67/s4g.json | fps/v67/s4g/sndpick.gd | tests/operational, tests/v67s4g | REACH_SNDPICK_V67=on |  | Claude1 | 67 / 70 | - |
| sndtail_v64 | ON | ON | data/v64/wfx.json | (composed) fps/v64/wfx/loader.gd | tests/operational, tests/v64/wfx | MISSING | WFX-01 | Claude1 | 64 / 67 | - |
| soak_x31 | ON | ON | data/soak/soak_x31.json | sim/soak/loader.gd | tests/operational, tests/x31 | MISSING |  | Claude1 | None / 70 | - |
| sof_canon_m02 | ON | ON | data/merge02/merge02.json | (composed) sim/merge02/loader.gd | tests, tests/merge02, tests/merge021 +2 | MISSING |  | Claude1 | None / 70 | - |
| sof_r7_v61 | ON | ON | data/v61/r7/r7.json | none found | tests, tests/operational, tests/v59/l4b +4 | MISSING | V61 lane SHIP-A switch (night boss, Tue  | Claude1 | 61 / 64 | - |
| soldier_spread_v571 | ON | ON | data/merge021/slice_soldiers_v571.json | fps/merge02/spread_v571.gd | tests/architecture, tests/operational, tests/v571 | MISSING |  | Claude1 | 57 / 60 | - |
| soldierclock30_v66 | ON | ON | data/v66/floorwalk.json | (composed) fps/v66/floorwalk/loader.gd | tests/v66/crash, tests/v66desert, tests/v66deslight +3 | REACH_SOLDIERCLOCK30_V66=on | Q1 | Claude1 | 66 / 69 | - |
| soldiers_m02 | ON | ON | data/merge02/merge02.json | fps/systems/demo.gd | tests, tests/merge02, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| soldierstore_v66 | OFF | ON (reg OFF) | data/v66/cppsoldier.json | (composed) fps/v66/cpp/cpp.gd | tests/v66cpp, tests/v66desert | off line | CPPSOLDIER lane (S-2026-11-26-CPPSOLDIER | Claude1 | 66 / 69 | 2026-12-14T15:54:54Z soldierstore_v66 ON (with hitcache_v66): STORE-UNIT PASS, STOREMIRROR 22/22 hangar, AI log ON==OFF; reds FAIL. PC: AIBU... |
| soldierwarm_v572 | ON | ON | data/v572/hangar.json | (composed) sim/merge02/loader.gd | tests, tests/operational | MISSING |  | Claude1 | 57 / 60 | - |
| sound_snd04 | ON | ON | data/audio/sound_snd04.json | none found | tests, tests/client, tests/operational +1 | MISSING |  | Claude1 | None / 70 | - |
| space_pause_v53 | ON | ON | data/bench/sandbox_v53.json | (composed) sim/bench/sandbox_v53/loader.gd | tests/operational | MISSING |  | Claude1 | 53 / 56 | - |
| spawnface_v59 | ON | ON | data/v59/feelb2.json | (composed) fps/v59/feelb2/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | FEELB2 | Claude1 | 59 / 62 | - |
| spawnstagger_v66 | OFF | OFF | data/v66/spawnhitch.json | (composed) fps/v66/spawnhitch/spawnhitch.gd | tests/v66pre, tests/v66sh | - | J-20261128-107 | Claude1 | 66 / 69 | 2026-12-14T15:41Z spawnstagger_v66 STAYS OFF, KEPT (Claude1 15:41Z): only dead while survival is on; other modes still use it. Removal propo... |
| spbpaint_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66deslight | REACH_SPBPAINT_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| splashup_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v67s4_fix | REACH_SPLASHUP_V67=on |  | Claude1 | 67 / 70 | - |
| spot_v64 | ON | ON | data/v64/spot.json | (composed) fps/v64/spot/loader.gd | tests/operational, tests/v59, tests/v64/feel2s | MISSING | FEEL2S | Claude1 | 64 / 67 | - |
| sqarrive_v67 | ON | ON | data/v67/sqarrive.json | (composed) fps/v67/sqarrive/sqarrive.gd | tests/operational, tests/v67cmd | MISSING |  | Claude1 | 67 / 70 | - |
| squadbrain_v66 | ON | ON | data/v66/brains.json | (composed) fps/v66/brains/brains.gd | tests/v66desert | MISSING | BRAINTHREADS (S-2026-11-27, Experiments/ | Claude2 | 66 / 69 | 2026-12-14T15:50Z squadbrain_v66 + squaddecide_v66 ON DONE cloud: counters ON / red 0, no new errors, golden identical; squaddecide inert un... |
| squaddecide_v66 | ON | ON | data/v66/brains.json | (composed) fps/v66/brains/brains.gd | tests/v66desert | MISSING | BRAINTHREADS (S-2026-11-27, Experiments/ | Claude2 | 66 / 69 | 2026-12-14T15:50Z squaddecide_v66 ON with squadbrain_v66: see ../squadbrain_v66/ (needs soldierstore_v66 ON to act) |
| squaddrop_v59 | ON | ON | data/v59/feelb1.json | (composed) fps/v59/feelb1/loader.gd | tests/architecture, tests/operational, tests/v59 +1 | MISSING | FEELB1 | Claude1 | 59 / 62 | - |
| squadmind_main_v60 | ON | ON | data/v60/squad.json | (composed) fps/v60/squad/loader.gd | tests/operational, tests/v58 | MISSING | V60 lane SQUAD (S-2026-11-15-V60; Costa  | Claude1 | 60 / 63 | - |
| stallflight_v69 | ON | ON | data/v69/stallflight.json | (composed) fps/v69/stallflight/stallflight.gd | tests/v69boost, tests/v69rolltakeoff, tests/v69stallflight +2 | off line |  | Claude1 | 69 / 72 | - |
| standoff_v561 | ON | ON | data/orders/lane_a_v561.json | none found | tests, tests/operational, tests/v56_1 | MISSING |  | Claude1 | 56 / 59 | - |
| start_circle | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/client, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| station_collision | ON | ON | data/combat/model.json | (composed) sim/operational/combat/loader.gd | tests/campaign, tests/client, tests/operational +1 | MISSING |  | Claude1 | None / 70 | - |
| station_deaths_stn01 | ON | ON | data/deaths/station_deaths_stn01.json | sim/operational/deaths/loader.gd | tests/operational, tests/v53 | MISSING |  | Claude1 | None / 70 | - |
| stations_clear_sight | ON | ON | data/sensors/fog.json | none found | tests/operational, tests/v44 | MISSING |  | Claude1 | None / 70 | - |
| stats_page_v54 | ON | ON | data/bench/stats_v54.json | sim/bench/stats_v54/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| stats_tables_v551 | ON | ON | data/bench/stats_tables_v551.json | sim/bench/stats_v551/loader.gd | tests/operational, tests/v54, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| steady_marks | ON | ON | data/sensors/fog.json | none found | tests/operational, tests/v41 | MISSING |  | Claude1 | None / 70 | - |
| stormrun_v67 | ON | ON | data/v67/stormrun.json | fps/v67/stormrun/stormrun.gd | tests/operational, tests/v67putback, tests/v67stormrun | MISSING |  | Claude1 | 67 / 70 | - |
| strike_v69 | OFF | ON (reg OFF) | data/v69/strike.json | fps/v69/strike/strike.gd | tests/v69dmg, tests/v69strike, tests/v70hostbench +1 | off line |  | Claude1 | 69 / 72 | 14:39Z strike_v69 ON (data flip 983c021a; unit + in-game key/hold/credits PASS, reds FAIL; PLAY_SAFE off arm PASS; boot_world golden re-reco... |
| stutter_readout_v61 | ON | ON | data/v61/perf.json | (composed) fps/v61/perf/loader.gd | tests/operational, tests/v61/perf | MISSING | V61 lane PERF (S-2026-11-17-V61; Costa,  | Claude1 | 61 / 64 | - |
| subj_blast_v551 | ON | ON | data/deaths/subj_blast_v551.json | sim/operational/deaths/subj_blast_v551/loader.gd | tests/operational, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| subjugator_death_v53 | ON | ON | data/deaths/subjugator_death_v53.json | sim/operational/deaths/subjugator_v53/loader.gd | tests/operational, tests/v49, tests/v51 +2 | MISSING |  | Claude1 | 53 / 56 | - |
| subjugator_ion_fx12 | ON | ON | data/combat/subjugator_ion_fx12.json | sim/operational/combat/subjugator_ion_fx12/loader.gd | tests/data, tests/operational, tests/v54 +1 | MISSING |  | Claude1 | None / 70 | - |
| survcicada_v67 | ON | ON | data/v67/survival_waves.json | fps/v67/survival/ship_pilot.gd | tests/operational, tests/v67surv | MISSING | J-126 | Claude1 | 67 / 70 | - |
| survclear_v67 | ON | ON | data/v67/survpad.json | (composed) fps/v67/survpad/survpad.gd | tests/golden, tests/operational, tests/v67s4_pad +5 | REACH_SURVCLEAR_V67=on |  | Claude1 | 67 / 70 | - |
| survcredits_v67 | ON | ON | data/v67/survpad.json | (composed) fps/v67/survpad/survpad.gd | tests/operational, tests/v67s4_pad | REACH_SURVCREDITS_V67=on |  | Claude1 | 67 / 70 | - |
| survdrop_v67 | ON | ON | data/v67/survdrop.json | fps/v67/survdrop/survdrop.gd | tests/operational, tests/v67s4_dropship | REACH_SURVDROP_V67=on |  | Claude1 | 67 / 70 | - |
| survend_v67 | ON | ON | data/v67/survival_waves.json | fps/v67/survival/survend.gd | tests/operational, tests/v67surv | MISSING | J-126 | Claude1 | 67 / 70 | - |
| survival_v67 | ON | ON | data/v67/survival_waves.json | fps/v67/survival/surv.gd | tests/golden, tests/operational, tests/v66use +27 | REACH_SURVIVAL_V67=on | J-126 | Claude1 | 67 / 70 | - |
| survnet_v68 | ON | ON | data/v68/survnet.json | fps/v68/survnet/survnet.gd | tests/operational, tests/v68_survnet, tests/v69dmg +1 | off line |  | Claude1 | 68 / 71 | survnet_v68 ON 2026-12-14T14:44Z (date -u): vehnet_v67 + survnet_v68 ON in data (inert without REACH_NET_V67; goldens 4 identical A/B); LAN ... |
| survpad_v67 | ON | ON | data/v67/survpad.json | (composed) fps/v67/survpad/survpad.gd | tests/operational | REACH_SURVPAD_V67=on |  | Claude1 | 67 / 70 | - |
| swarm_flow_x18 | ON | ON | data/craft/swarm_flow_x18.json | sim/operational/craft/swarm_flow/loader.gd | tests/operational, tests/x18 | MISSING |  | Claude1 | None / 70 | - |
| swing_late_v51 | ON | ON | data/combat/hold_v50.json | sim/operational/ai/hold_fire/loader.gd | tests/operational, tests/v50 | MISSING |  | Claude1 | 51 / 54 | - |
| tacboard_v68 | ON | ON | data/v68/pt66.json | (composed) fps/v68/pt66/pt66.gd | tests/operational, tests/v70tacboard | MISSING |  | Claude2 | 68 / 71 | 2026-12-14T15:40Z tacboard_v68 + tacpilot_v68 ON DONE cloud: unit gauge PASS / red FAIL 3/3, golden identical; in-game d100 row owed on PC |
| tacbox_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v67s4_fix, tests/v70tacbox | MISSING |  | Claude2 | 67 / 70 | 2026-12-14T15:12Z tacbox_v67 ON DONE cloud: unit gauge PASS 5.0 m vs red 303 m, golden dumps identical, PLAY_SAFE line |
| tacmap3d_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66c1, tests/v66desert, tests/v67s4_fix | REACH_TACMAP3D_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| tacmapreal_v69 | OFF | OFF | data/v69/tacmapreal.json | fps/v69/tacmapreal/tacmapreal.gd | tests/v69tacmapreal | off line | V69 TACMAPREAL (tacmapreal_v69; Costa 10 | Claude1 | 69 / 72 | tacmapreal_v69: OFF until the PC row in OFF_REASON.md (cloud can't render the splat) |
| tacmodels_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v67s4_fix | REACH_TACMODELS_V67=on |  | Claude1 | 67 / 70 | - |
| tacorders_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66c1, tests/v66desert | REACH_TACORDERS_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| tacpilot_v68 | ON | ON | data/v68/pt66.json | (composed) fps/v68/pt66/pt66.gd | tests/operational, tests/v70tacboard | MISSING |  | Claude2 | 68 / 71 | 2026-12-14T15:40Z tacpilot_v68 ON together with tacboard_v68: see ../tacboard_v68/ (one diff, HANDBACK, PLAY_SAFE) |
| tacpoi_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v67s4_fix | REACH_TACPOI_V67=on |  | Claude1 | 67 / 70 | - |
| tacwasd_v66 | ON | ON | data/v66/tacwasd.json | fps/v66/tacwasd/tacwasd.gd | tests/v66tacwasd | REACH_TACWASD_V66=on |  | Claude1 | 66 / 69 | - |
| tankcam_v67 | ON | ON | data/v67/tankcam.json | fps/v67/tankcam/tankcam.gd | tests/operational, tests/v67s4_tankcam, tests/v70bisoncam | REACH_TANKCAM_V67=on |  | Claude1 | 67 / 70 | - |
| tankfollow_v68 | ON | ON | data/v68/tankfollow.json | fps/v68/tankfollow/tankfollow.gd | tests/v70swgap | off line |  | Claude1 | 68 / 71 | - |
| tankgunner_v68 | ON | ON | data/v68/crewfix.json | fps/v68/crewfix/loader.gd | tests/v68crewfix | off line | V68 CREWFIX (Costa 10 Dec 12 | Claude1 | 68 / 71 | - |
| tankreport_v66 | ON | ON | data/v66/tankreport.json | fps/v66/tankreport/loader.gd | tests/v66tr | REACH_TANKREPORT_V66=on | J-20261128-100 | Claude1 | 66 / 69 | - |
| tanktilt_v581 | ON | ON | data/v581/tanktilt.json | fps/v581/tanktilt.gd | tests/operational, tests/v581, tests/v59 | MISSING | P58 | Claude1 | 58 / 61 | - |
| tankturn_v65 | ON | ON | data/v65/vehu/switches.json | fps/v65/vehu/vehu.gd | tests/v65/vehu | MISSING | VEH0 | Claude1 | 65 / 68 | - |
| tankvol_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v67s4_fix | REACH_TANKVOL_V67=on |  | Claude1 | 67 / 70 | - |
| targeting_v51 | ON | ON | data/combat/targeting_v51.json | sim/operational/ai/targeting_v51/loader.gd | tests/operational, tests/v51, tests/v52 | MISSING |  | Claude1 | 51 / 54 | - |
| termmarines_v59 | ON | ON | data/v59/feelb2.json | (composed) fps/v59/feelb2/loader.gd | tests/architecture, tests/operational, tests/v59 | MISSING | FEELB2 | Claude1 | 59 / 62 | - |
| tests_menu_v51 | ON | ON | data/ui/tests_menu_v51.json | client/front_door/tests_menu.gd | tests/operational, tests/v51, tests/v52 | MISSING |  | Claude1 | 51 / 54 | - |
| tests_menu_v52 | ON | ON | data/ui/tests_menu_v52.json +8 | client/front_door/tests_menu.gd | tests/operational, tests/v51, tests/v52 +1 | MISSING |  | Claude1 | 52 / 55 | - |
| tests_menu_v53 | ON | ON | data/ui/tests_menu_v53.json +7 | client/front_door/loader.gd | tests/operational, tests/v53, tests/v54 +2 | MISSING |  | Claude1 | 53 / 56 | - |
| tests_menu_v54 | ON | ON | data/ui/tests_menu_v54.json +7 | client/front_door/loader.gd +1 | tests/operational, tests/v54, tests/v55 +1 | MISSING |  | Claude1 | 54 / 57 | - |
| tests_menu_v55 | ON | ON | data/ui/tests_menu_v55.json +6 | client/front_door/loader.gd +1 | tests/operational, tests/v55, tests/v55_1 +1 | MISSING |  | Claude1 | 55 / 58 | - |
| tests_menu_v551 | ON | ON | data/ui/tests_menu_v55_1.json +4 | client/front_door/loader.gd | tests/operational, tests/v55_1, tests/v56 | MISSING |  | Claude1 | 55 / 58 | - |
| tests_menu_v56 | ON | ON | data/ui/tests_menu_v56.json +3 | client/front_door/loader.gd | tests/operational, tests/v55_1, tests/v56 +1 | MISSING |  | Claude1 | 56 / 59 | - |
| tests_menu_v561 | ON | ON | data/ui/tests_menu_v561.json +2 | client/front_door/loader.gd | tests/operational, tests/v56, tests/v56_1 +1 | MISSING |  | Claude1 | 56 / 59 | - |
| tests_menu_v57 | ON | ON | data/ui/tests_menu_v57.json +1 | client/front_door/loader.gd | tests/operational, tests/v52, tests/v56_1 +3 | MISSING |  | Claude1 | 57 / 60 | - |
| tests_menu_v58 | ON | ON | data/ui/tests_menu_v58.json | client/front_door/loader.gd | tests/operational, tests/v52, tests/v57 +3 | MISSING |  | Claude1 | 58 / 61 | - |
| tests_menu_v59 | ON | ON | data/ui/tests_menu_v59.json | client/front_door/loader.gd | tests/cobralock, tests/operational, tests/v52 +111 | MISSING |  | Claude1 | 59 / 62 | - |
| tests_save_v59 | ON | ON | data/v59/onesave.json | (composed) fps/v59/onesave/loader.gd | tests/operational, tests/v59 | MISSING | P58 | Claude1 | 59 / 62 | - |
| testspage_v67 | ON | ON | data/v67/testspage.json | client/front_door/tests_page_v67.gd | tests/v67/testspage | MISSING |  | Claude1 | 67 / 70 | - |
| texcap_v58 | ON | ON | data/v58/perf.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | V58 lane PERF switches and numbers, read | Claude1 | 58 / 61 | - |
| texture_stream_v54 | ON | ON | data/render/stream_v54.json | client/render/stream_v54/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| theme_v46 | ON | ON | data/ui/theme.json | client/hud/style.gd +1 | tests/client, tests/operational, tests/v41 +1 | MISSING |  | Claude1 | 46 / 49 | - |
| tilefast_v66 | ON | ON | data/v66/drawmerge/livemerge.json | (composed) fps/v66/drawmerge/loader.gd | none | REACH_TILEFAST_V66=on | J-20261128-95 | Claude1 | 66 / 69 | - |
| tiltcap_v66 | ON | ON | data/v66/heliclean.json | (composed) fps/v66/heliclean/heliclean.gd | tests/v66onew | MISSING |  | Claude1 | 66 / 69 | - |
| tiltinterp_v66 | ON | ON | data/v66/heliclean.json | (composed) fps/v66/heliclean/heliclean.gd | tests/v66nose, tests/v66onew | MISSING |  | Claude1 | 66 / 69 | - |
| tiltsafe_v68 | ON | ON | data/v68/tiltsafe.json | none found | tests/v68tiltsafe | off line |  | Claude1 | 68 / 71 | - |
| toewedge_v66 | ON | ON | data/v66/elephantfix/elephantfix.json | fps/v66/elephantfix/toewedge.gd | tests/v68/edgecaps | MISSING |  | Claude1 | 66 / 69 | - |
| topdown_m02 | ON | ON | data/merge02/merge02_t1.json | none found | tests, tests/operational, tests/v572 | MISSING |  | Claude1 | None / 70 | - |
| towercoll_v68 | ON | ON | data/v68/towercoll/towercoll.json | fps/v68/towercoll/towercoll.gd | tests/v68groundsweep | MISSING | TOWERCOLL_V68 (Costa NO INVISIBLE WALLS; | Claude1 | 68 / 71 | - |
| tracer_r2 | ON | ON | data/j50/aircraft_fx.json | none found | tests/j50r2, tests/operational | MISSING | J-20261128-50 | Claude2 | None / 70 | 2026-12-14T15:33Z tracer_r2 ON DONE cloud (data only; r3 already forced it): r3-off arm now round 2 (probe PASS), red FAIL, golden identical |
| tracer_r3 | ON | ON | data/j50/aircraft_fx.json | none found | tests/j50r3, tests/operational | MISSING | J-20261128-50 | Claude1 | None / 70 | - |
| tracers_v66 | OFF | ON (reg OFF) | data/v66/gunlook.json | (composed) fps/v66/gunlook/loader.gd +1 | tests/v66gunlook | off line | J-20261128-97 | Claude1 | 66 / 69 | 2026-12-14T16:42Z J-97 binds FULL (Costa 16:38Z): 11 binds ON, rotaryfire_v70 + salvofire_v70 ON (gameplay), PLAY_SAFE 2 lines, gauge PASS +... |
| tracksnd_v66 | ON | ON | data/v66/tracksnd.json | fps/v66/tracksnd/tracksnd.gd | tests/v66tracksnd | REACH_TRACKSND_V66=on |  | Claude1 | 66 / 69 | - |
| trails2d_v572 | ON | ON | data/v572/flight.json | none found | tests, tests/operational, tests/v572 +1 | MISSING |  | Claude1 | 57 / 60 | - |
| trails_v571 | ON | ON | data/merge021/slice_flight_v571.json | none found | tests, tests/operational | MISSING |  | Claude1 | 57 / 60 | - |
| treadroll_v68 | ON | ON | data/v68/bulltrack.json | fps/v68/bulltrack/loader.gd | tests/v68bulltrack | MISSING | V68 BULLTRACK (Costa 10 Dec 01 | Claude1 | 68 / 71 | - |
| treadseat_v61 | ON | ON | data/v61/veh.json | fps/v61/veh/treadseat.gd | tests/operational, tests/v58, tests/v61 | MISSING | P60 | Claude1 | 61 / 64 | - |
| trip_estimate_v55 | ON | ON | data/movement/travel_v55.json | none found | tests, tests/operational, tests/v55 | MISSING |  | Claude1 | 55 / 58 | - |
| trip_legs_v51 | ON | ON | data/movement/trip_v50.json | sim/transitions/trip/loader.gd | tests/operational, tests/v51 | MISSING |  | Claude1 | 51 / 54 | - |
| trip_open_v54 | ON | ON | data/movement/travel_v54.json | none found | tests, tests/operational | MISSING |  | Claude1 | 54 / 57 | - |
| trip_pace_v51 | OFF | OFF | data/movement/trip_v50.json | sim/transitions/trip/loader.gd | tests/operational, tests/v51 | - |  | Claude1 | 51 / 54 | 2026-12-14T16:56Z trip_pace_v51: LEAVE UNTIL AFTER THE DEMO (ruling REVIEW_STACK/COORD_COSTA_ASKS_RULINGS.md items 6-7, 16:50Z). Stays OFF; ... |
| trip_v50 | ON | ON | data/movement/trip_v50.json | sim/transitions/trip/loader.gd | tests/operational, tests/v50, tests/v51 | MISSING |  | Claude1 | 50 / 53 | - |
| ttk_v58 | ON | ON | data/v58/ttk.json | sim/v58/ttk/ttk.gd | tests/operational, tests/transitions, tests/v52 +4 | MISSING | P-7 | Claude1 | 58 / 61 | - |
| tug_route_v51 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd | tests/operational | MISSING |  | Claude1 | 51 / 54 | - |
| tugs_home_v51 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd | tests/operational, tests/v49 | MISSING |  | Claude1 | 51 / 54 | - |
| tugs_v49 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd | tests/operational | MISSING |  | Claude1 | 49 / 52 | - |
| tune_bench_v56 | ON | ON | data/bench/tune_v56.json | sim/bench/tune_v56/loader.gd | tests/operational, tests/v54, tests/v55_1 +1 | MISSING |  | Claude1 | 56 / 59 | - |
| turn2x_v58 | ON | ON | data/merge021/slice_flight_v571.json | none found | tests, tests/merge021, tests/operational +3 | MISSING |  | Claude1 | 58 / 61 | - |
| turnhold_route_cause_v63 | ON | ON | data/v63/turnhold.json | (composed) fps/v63/turnhold/loader.gd | tests/operational | MISSING | WAVEFIX Step 2 (S-2026-11-22-WAVEFIX, fo | Claude1 | 63 / 66 | - |
| turnhold_v63 | ON | ON | data/v63/turnhold.json | (composed) fps/v63/turnhold/loader.gd | tests/operational, tests/v70turnhold | MISSING | WAVEFIX Step 2 (S-2026-11-22-WAVEFIX, fo | Claude1 | 63 / 66 | - |
| turntrade_v571 | ON | ON | data/merge021/slice_flight_v571.json | none found | tests, tests/operational, tests/v65/dropmode/fixtures +2 | MISSING |  | Claude1 | 57 / 60 | - |
| turretbody_v61 | ON | ON | data/v61/veh.json | fps/v61/veh/turretbody.gd | tests/operational, tests/v61, tests/v66bfflight | MISSING | P60 | Claude1 | 61 / 64 | - |
| typing_keys_v54 | ON | ON | data/ui/ui_v54.json | client/hud/ui_v54/loader.gd | tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| ui_a_v56 | ON | ON | data/ui/ui_a_v56.json | client/hud/ui_a_v56/loader.gd | tests/client, tests/operational, tests/v49 +8 | MISSING |  | Claude1 | 56 / 59 | - |
| ui_build_v56 | ON | ON | data/ui/ui_build_v56.json | client/sites/ui_build_v56/loader.gd | tests/client, tests/operational, tests/v44 +1 | MISSING |  | Claude1 | 56 / 59 | - |
| ui_icons_ui01 | ON | ON | data/ui/icons_ui01.json | client/hud/ui_icons/loader.gd | tests/operational, tests/v49 | MISSING |  | Claude1 | None / 70 | - |
| ui_reports_v56 | ON | ON | data/ui/ui_reports_v56.json | client/hud/ui_a_v56/reports/loader.gd | tests/operational, tests/v56 | MISSING |  | Claude1 | 56 / 59 | - |
| ui_scale_follow_v561 | ON | ON | data/ui/ui_scale_follow_v561.json | client/hud/ui_follow_v561/loader.gd | tests/operational, tests/v56_1 | MISSING |  | Claude1 | 56 / 59 | - |
| ui_scale_v49 | ON | ON | data/ui/ui_v49.json | none found | tests, tests/operational, tests/v49 | MISSING |  | Claude1 | 49 / 52 | - |
| unflat_j50 | ON | ON | data/j50/aircraft_fx.json | fps/merge02/director.gd +2 | tests/j41, tests/j50, tests/j50r2 +1 | MISSING | J-20261128-50 | Claude1 | None / 70 | - |
| units_skin_v66 | OFF | OFF | data/v66/skinfold.json | fps/v66/skinfold/skinfold.gd | tests/v66skinfold | - | J-20261128-122 | Claude1 | 66 / 69 | 2026-12-14T15:51Z units_skin_v66 STAYS OFF (look row): PC Tue 15 Dec look check + in-game 100-soldier row decides; cloud can't see the art |
| unpausecap_v66 | ON | ON | data/v66/spawnhitch.json | (composed) fps/v66/spawnhitch/spawnhitch.gd | tests/v66pre, tests/v66sh | MISSING | J-20261128-107 | Claude2 | 66 / 69 | 2026-12-14T15:30Z unpausecap_v66 ON DONE cloud: SH-CAP PASS / nocap red FAIL; boot_world +1 Node (guard), others identical; PLAY_SAFE line |
| unsc_guns_v2 | ON | ON | data/combat/unsc_v47.json | none found | tests, tests/client, tests/operational +3 | MISSING |  | Claude1 | None / 70 | - |
| unsc_match_v54 | ON | ON | data/combat/weapons_v54.json | none found | tests, tests/operational, tests/v54 | MISSING |  | Claude1 | 54 / 57 | - |
| unsc_soldiers_v572 | ON | ON | data/v572/soldiers.json | fps/merge02/kit_v572/loader.gd | tests/operational, tests/v572 | MISSING |  | Claude1 | 57 / 60 | - |
| unsc_stations_v48 | ON | ON | data/stations/site_stations.json | sim/stations/loader.gd | tests/operational, tests/v48 | MISSING |  | Claude1 | 48 / 51 | - |
| unstick_v61 | ON | ON | data/v61/veh.json | fps/v61/veh/unstick.gd | tests/operational, tests/v61, tests/v68/edgecaps +1 | MISSING | P60 | Claude1 | 61 / 64 | - |
| unstickdepth_v68 | ON | ON | data/v61/veh.json | fps/v61/veh/unstick.gd | tests/operational, tests/v68/edgecaps, tests/v68/oldmodel +1 | MISSING | P60 | Claude1 | 68 / 71 | - |
| unstickexc_v68 | ON | ON | data/v61/veh.json | fps/v61/veh/unstick.gd | tests/v68/edgecaps | off line | P60 | Claude1 | 68 / 71 | - |
| unwatched_orders_v551 | ON | ON | data/combat/unwatched_v551.json | none found | tests, tests/operational, tests/v55_1 | MISSING |  | Claude1 | 55 / 58 | - |
| unwedge_all_v59 | ON | ON | data/v59/squadmind.json | fps/v59/squadmind/unwedge.gd | tests/architecture, tests/operational, tests/v59 | MISSING | V59 lane L3 (S-2026-11-13-V59) | Claude1 | 59 / 62 | - |
| upgrades | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/data, tests/operational, tests/planet_node +1 | MISSING |  | Claude1 | None / 70 | - |
| usegate_v66 | ON | ON | data/v66/desert/desert.json | fps/v66/usegate/usegate.gd | none | MISSING | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| variety_v571 | ON | ON | data/merge021/slice_flight_v571.json | none found | tests, tests/merge021, tests/operational | MISSING |  | Claude1 | 57 / 60 | - |
| veh0_v65 | ON | ON | data/v65/veh0/switches.json | (composed) fps/v65/vehicles/loader.gd | tests/operational, tests/v65/veh0, tests/v65/vehc | MISSING | VEH0 | Claude1 | 65 / 68 | - |
| veh2_engine_pause_v58 | ON | ON | data/v58/veh2.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v66snd | MISSING | VEH2 | Claude1 | 58 / 61 | - |
| veh2_minimap_v58 | ON | ON | data/v58/veh2.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58 | MISSING | VEH2 | Claude1 | 58 / 61 | - |
| veh2_plate_v58 | ON | ON | data/v58/veh2.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58 | MISSING | VEH2 | Claude1 | 58 / 61 | - |
| veh2_secondary_v58 | ON | ON | data/v58/veh2.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | VEH2 | Claude1 | 58 / 61 | - |
| veh2_tuner_v58 | ON | ON | data/v58/veh2.json | (composed) fps/v58/loader.gd +1 | tests/operational, tests/v58 | MISSING | VEH2 | Claude1 | 58 / 61 | - |
| veh_u_v65 | ON | ON | data/v65/vehu/switches.json | fps/v65/vehu/vehu.gd | tests/v65/vehu, tests/v66desert, tests/v67s4_rim +2 | MISSING | VEH0 | Claude1 | 65 / 68 | - |
| vehcard_v66 | OFF | OFF | data/v66/desert/desert.json | fps/v66/desert/vehcard.gd | none | - | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:32Z vehcard_v66: STAYS OFF: draw-merge experiment, PC DRAWMERGE_4 row Tue 15 Dec, ON or remove 16 Dec |
| vehflat_v66 | ON | ON | data/v66/desert/desert.json | (composed) sim/v66/desert/loader.gd | tests/v66desert, tests/v66deslight, tests/v66vulghost | REACH_VEHFLAT_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| vehicle_grid_v58 | ON | ON | data/v58/fixfps.json | fps/merge02/nav.gd | tests/operational | MISSING | V58 lane FIXFPS switches (Merge 4 fix pa | Claude1 | 58 / 61 | - |
| vehlot_v66 | OFF | OFF | data/v66/desert/desert.json | fps/v66/desert/vehlot.gd | none | - | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:32Z vehlot_v66: STAYS OFF: draw-merge experiment, PC DRAWMERGE_4 row Tue 15 Dec, ON or remove 16 Dec |
| vehnet_v67 | ON | ON | data/v67/vehnet.json | fps/v67/vehnet/vehnet.gd | tests/operational, tests/v67putback, tests/v67vehnet +3 | off line |  | Claude1 | 67 / 70 | vehnet_v67 ON 2026-12-14T14:44Z (date -u): vehnet_v67 + survnet_v68 ON in data (inert without REACH_NET_V67; goldens 4 identical A/B); LAN p... |
| vehparts_v66 | OFF | OFF | data/v66/desert/desert.json | fps/v66/desert/vehparts.gd | none | - | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | 14:32Z vehparts_v66: STAYS OFF: draw-merge experiment, PC DRAWMERGE_4 row Tue 15 Dec, ON or remove 16 Dec |
| vehreport_v66 | ON | ON | data/v66/seatprompt.json | (composed) fps/v66/seatprompt/loader.gd | tests/v66tr | MISSING | V66 SEATPROMPT (Costa 27 Nov) | Claude1 | 66 / 69 | - |
| vehsmoke_more_v68 | ON | ON | data/v68/vehsmoke.json | fps/v68/vehsmoke/vehsmoke.gd | tests/v68vehsmoke | off line | V68 VEHSMOKE (Costa 10 Dec 2026, playing | Claude1 | 68 / 71 | - |
| vehsmoke_v68 | ON | ON | data/v68/vehsmoke.json | fps/v68/vehsmoke/vehsmoke.gd | tests/v68vehsmoke | off line | V68 VEHSMOKE (Costa 10 Dec 2026, playing | Claude1 | 68 / 71 | - |
| vehsweep_clips_v66 | ON | ON | data/v66/vehsweep.json | (composed) fps/v66/vehsweep/loader.gd | tests/v66clip, tests/v66deslight, tests/v66ffx02 +3 | REACH_VEHSWEEP_CLIPS_V66=on | VEHSWEEP lane (S-2026-11-28-VEHSWEEP, Co | Claude1 | 66 / 69 | - |
| vehsweep_edge_v66 | ON | ON | data/v66/vehsweep.json | (composed) fps/v66/vehsweep/loader.gd | tests/v66deslight, tests/v66vehsweep | REACH_VEHSWEEP_EDGE_V66=on | VEHSWEEP lane (S-2026-11-28-VEHSWEEP, Co | Claude1 | 66 / 69 | - |
| vehsweep_exit_v66 | ON | ON | data/v66/vehsweep.json | (composed) fps/v66/vehsweep/loader.gd | tests/v66deslight, tests/v66vehsweep | REACH_VEHSWEEP_EXIT_V66=on | VEHSWEEP lane (S-2026-11-28-VEHSWEEP, Co | Claude1 | 66 / 69 | - |
| vehsweep_flight_v66 | ON | ON | data/v66/vehsweep.json | (composed) fps/v66/vehsweep/loader.gd | tests/v66deslight, tests/v66vehsweep, tests/v66vulghost +2 | REACH_VEHSWEEP_FLIGHT_V66=on | VEHSWEEP lane (S-2026-11-28-VEHSWEEP, Co | Claude1 | 66 / 69 | - |
| vehsweep_pelican_v66 | ON | ON | data/v66/vehsweep.json | (composed) fps/v66/vehsweep/loader.gd | tests/v66pelmode, tests/v66vehsweep | REACH_VEHSWEEP_PELICAN_V66=on | VEHSWEEP lane (S-2026-11-28-VEHSWEEP, Co | Claude1 | 66 / 69 | - |
| vehsweep_speed_v66 | ON | ON | data/v66/vehsweep.json | (composed) fps/v66/vehsweep/loader.gd | tests/v66deslight, tests/v66vehsweep | REACH_VEHSWEEP_SPEED_V66=on | VEHSWEEP lane (S-2026-11-28-VEHSWEEP, Co | Claude1 | 66 / 69 | - |
| vehsweep_susp_v66 | ON | ON | data/v66/vehsweep.json | (composed) fps/v66/vehsweep/loader.gd | tests/v66deslight, tests/v66vehsweep | REACH_VEHSWEEP_SUSP_V66=on | VEHSWEEP lane (S-2026-11-28-VEHSWEEP, Co | Claude1 | 66 / 69 | - |
| vehsweep_tilt_v66 | ON | ON | data/v66/vehsweep.json | (composed) fps/v66/vehsweep/loader.gd | tests/v66deslight, tests/v66nose, tests/v66onew | REACH_VEHSWEEP_TILT_V66=on | VEHSWEEP lane (S-2026-11-28-VEHSWEEP, Co | Claude1 | 66 / 69 | - |
| vehsweep_torch_v66 | ON | ON | data/v66/vehsweep.json | (composed) fps/v66/vehsweep/loader.gd | tests/v66deslight | REACH_VEHSWEEP_TORCH_V66=on | VEHSWEEP lane (S-2026-11-28-VEHSWEEP, Co | Claude1 | 66 / 69 | - |
| vehsweep_zoom_v66 | ON | ON | data/v66/vehsweep.json | (composed) fps/v66/vehsweep/loader.gd | tests/v66bfflight, tests/v66deslight, tests/v66vehsweep +2 | REACH_VEHSWEEP_ZOOM_V66=on | VEHSWEEP lane (S-2026-11-28-VEHSWEEP, Co | Claude1 | 66 / 69 | - |
| vfx2_v65 | ON | ON | data/v65/vfx2/vfx2.json | (composed) fps/v65/vfx2/loader.gd | tests/operational, tests/v65/vfx2 | MISSING | VFX2 | Claude1 | 65 / 68 | - |
| vgwarm_v66 | ON | ON | data/v66/vulghost/vulghost.json | (composed) fps/v66/vulghost/loader.gd | tests/v66vulghost | REACH_VGWARM_V66=on | VULGHOST lane (S-2026-11-28, Costa's des | Claude1 | 66 / 69 | - |
| view3d_m01 | ON | ON | data/view3d/view3d_m01.json | client/merge02/t1_perf_autoplay.gd +1 | tests/architecture, tests/client, tests/kspawn_step0 +24 | MISSING |  | Claude1 | None / 70 | - |
| visrange_v68 | OFF | ON (reg OFF) | data/v68/perf68.json | (composed) fps/v68/perf68/perf68.gd | tests/operational, tests/v68perf68, tests/v70seatshadow | off line |  | Claude1 | 68 / 71 | 2026-12-14T15:42:51Z visrange_v68 + shadowcut_v68 ON in data: gauge g_perf68 8/8, reds FAIL; PC perf walk + look row decides (GUESS numbers)... |
| vitals_v64 | ON | ON | data/v64/vitals/vitals.json | (composed) fps/v64/vitals/loader.gd | tests/operational, tests/v64/feel2h | MISSING | FEEL2H | Claude1 | 64 / 67 | - |
| vrecoil_v64 | ON | ON | data/v64/wfx.json | (composed) fps/v64/wfx/loader.gd | tests/operational, tests/v64/wfx, tests/v66l2 | MISSING | WFX-01 | Claude1 | 64 / 67 | - |
| vtolmomentum_v66 | ON | ON | data/v66/vtolkeep.json | fps/v66/vtolkeep/vtolkeep.gd | tests/v66vtolkeep | REACH_VTOLMOMENTUM_V66=on |  | Claude1 | 66 / 69 | - |
| vulengines_v66 | ON | ON | data/v66/vulghost/vulghost.json | (composed) fps/v66/vulghost/loader.gd | tests/engglow, tests/v66desert, tests/v66vulghost +1 | REACH_VULENGINES_V66=on | VULGHOST lane (S-2026-11-28, Costa's des | Claude1 | 66 / 69 | - |
| vulfix_v66 | ON | ON | data/v66/vulghost/vulghost.json | (composed) fps/v66/vulghost/loader.gd | tests/v66vulghost, tests/v68/edgecaps | REACH_VULFIX_V66=on | VULGHOST lane (S-2026-11-28, Costa's des | Claude1 | 66 / 69 | - |
| vulguns_v66 | ON | ON | data/v66/vulghost/vulghost.json | (composed) fps/v66/vulghost/loader.gd | tests/trbe2_smoke, tests/v66l2, tests/v66vulghost +2 | REACH_VULGUNS_V66=on | VULGHOST lane (S-2026-11-28, Costa's des | Claude1 | 66 / 69 | - |
| walker_v65 | ON | ON | data/v65/walker/switches.json | fps/v65/walker/walker.gd | tests/v65/intdiag, tests/v65/walker, tests/v67s4_beetlegun | MISSING | VEH0 | Claude1 | 65 / 68 | - |
| walkerfeet_v66 | ON | ON | data/v65/walker/switches.json | fps/v65/walker/rig.gd | tests/v66desert, tests/v66deslight, tests/v66vulghost +2 | REACH_WALKERFEET_V66=on | VEH0 | Claude1 | 66 / 69 | - |
| wallmerge_v66 | ON | ON | data/v66/desert/desert.json | fps/v66/desert/wallmerge.gd | tests/v66draw, tests/v66walk | REACH_WALLMERGE_V66=on | DESERTMAP lane (S-2026-11-26-DFBMAP). Ev | Claude1 | 66 / 69 | - |
| warmsweep_v66 | ON | ON | data/v66/preload.json | fps/v66/preload/warmsweep.gd | tests/v66pre, tests/v66walk, tests/v69lan +1 | REACH_WARMSWEEP_V66=on | PRELOAD (playtest checklist #2, Claude2  | Claude1 | 66 / 69 | - |
| warthog_gauss_v58 | ON | ON | data/v58/reqvar.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | M12R | Claude1 | 58 / 61 | - |
| warthog_rocket_v58 | ON | ON | data/v58/reqvar.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | M12R | Claude1 | 58 / 61 | - |
| warthog_troop_v58 | ON | ON | data/v58/reqvar.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | M12R | Claude1 | 58 / 61 | - |
| watched_trip_v53 | ON | ON | data/movement/travel_v53.json | none found | tests, tests/operational, tests/v53 | MISSING |  | Claude1 | 53 / 56 | - |
| wave_director_v58 | ON | ON | data/v58/waves.json | sim/v58/waves/director.gd | tests/operational, tests/v58, tests/v59 +1 | MISSING | WAVES-1 | Claude1 | 58 / 61 | - |
| wave_m02 | ON | ON | data/merge02/merge02.json | (composed) sim/merge02/loader.gd | tests, tests/kspawn_step0, tests/merge02 +10 | MISSING |  | Claude1 | None / 70 | - |
| weapon_table_v50 | ON | ON | data/combat/weapon_table_v50.json | sim/operational/weapons/weapon_table/loader.gd | tests/client, tests/operational, tests/v50 | MISSING |  | Claude1 | 50 / 53 | - |
| wfxshare_v66 | ON | ON | data/v66/wfxshare.json | fps/v66/wfxshare/share.gd | tests/v66desert, tests/v66deslight, tests/v66vehsweep +1 | REACH_WFXSHARE_V66=on | WFX-01 | Claude1 | 66 / 69 | - |
| wfxwarm_v66 | ON | ON | data/v66/wfxshare.json | fps/v66/wfxwarm/warm.gd | tests/v66c1, tests/v66desert, tests/v66deslight +4 | REACH_WFXWARM_V66=on | WFX-01 | Claude1 | 66 / 69 | - |
| world_captions | ON | ON | data/stations/site_stations.json | (composed) sim/stations/loader.gd | tests/client, tests/operational | MISSING |  | Claude1 | None / 70 | - |
| world_names_v50 | ON | ON | data/ui/world_names_v50.json | client/system/world_names/loader.gd | tests/operational | MISSING |  | Claude1 | 50 / 53 | - |
| wraith_v58 | ON | ON | data/v58/vehicles.json | (composed) fps/v58/loader.gd +1 | tests/operational | MISSING | N07 | Claude1 | 58 / 61 | - |
| wraithaoe_v61 | ON | ON | data/v61/veh.json | fps/v61/veh/shell.gd | tests/operational, tests/v61 | MISSING | P60 | Claude1 | 61 / 64 | - |
| wreck_v66 | ON | ON | data/v66/crash.json | (composed) fps/v66/crash/loader.gd | tests/v66ffx02 | MISSING |  | Claude1 | 66 / 69 | - |
| wreck_zoom_v51 | ON | ON | data/deaths/deaths_v51.json | sim/operational/deaths/v51/loader.gd | tests/operational, tests/v50, tests/v51 +1 | MISSING |  | Claude1 | 51 / 54 | - |
| wreck_zoom_v52 | ON | ON | data/economy/salvage.json | sim/operational/salvage/loader.gd | tests/operational, tests/v52 | MISSING |  | Claude1 | 52 / 55 | - |
| wrecknav_v66 | ON | ON | data/v66/crash.json | (composed) fps/v66/crash/loader.gd | none | MISSING |  | Claude1 | 66 / 69 | - |
| wreckrest_v68 | ON | ON | data/v68/wreckrest.json | fps/v68/wreckrest/wreckrest.gd | tests/v68wreckrest | off line | V68 WRECKREST (wreckrest_v68, env REACH_ | Claude1 | 68 / 71 | - |
| x26_contact_stage2 | ON | ON | data/sensors/x26_contact_stage2.json | (composed) client/sensors/x26_icons/loader.gd | tests/operational | MISSING |  | Claude1 | None / 70 | - |
| zkeep2_v67 | ON | ON | data/v67/s4fix.json | (composed) fps/v67/s4fix/s4fix.gd | tests/operational, tests/v68/ri_flight | REACH_ZKEEP2_V67=on |  | Claude1 | 67 / 70 | - |

## Control arms (*_CONTROL red arms) and code kept on purpose

| name | kind | files | owner | born / expires |
|---|---|---|---|---|
| REACH_AARIDGE_CONTROL | control arm | fps/v68/aaridge/aaridge.gd +1 | Claude1 | 68 / 71 |
| REACH_AGGRO_CONTROL | control arm | fps/v66/aggro/aggro.gd | Claude1 | 66 / 69 |
| REACH_AIRBAL_CONTROL | control arm | fps/v68/airbal/airbal.gd | Claude1 | 68 / 71 |
| REACH_ALARMONE_CONTROL | control arm | fps/v65/r7wave/alarmone.gd | Claude1 | 65 / 68 |
| REACH_AMALAIR_CONTROL | control arm | fps/v68/amalair/amalair.gd | Claude1 | 68 / 71 |
| REACH_ANVILCOLL_CONTROL | control arm | fps/v66/desert/anvil_layout.gd | Claude1 | 66 / 69 |
| REACH_BADGER_CONTROL | control arm | fps/v68/badger/badger.gd | Claude1 | 68 / 71 |
| REACH_BASEGUN_CONTROL | control arm | fps/v67/survival/baseguns.gd | Claude1 | 67 / 70 |
| REACH_BASERESPAWN_CONTROL | control arm | fps/v68/baserespawn/baserespawn.gd | Claude1 | 68 / 71 |
| REACH_BAYEXIT_CONTROL | control arm | fps/v69/bayexit/bayexit.gd | Claude1 | 69 / 72 |
| REACH_BEETLEFIT_CONTROL | control arm | fps/v66/beetlefit/beetlefit.gd | Claude1 | 66 / 69 |
| REACH_BEETLEFIX_CONTROL | control arm | fps/v68/beetlefix/beetlefix.gd | Claude1 | 68 / 71 |
| REACH_BEETLEGUNS_CONTROL | control arm | fps/v67/beetleguns/beam_node.gd +1 | Claude1 | 67 / 70 |
| REACH_BEETLESLOW_CONTROL | control arm | fps/v68/beetleslow/beetleslow.gd | Claude1 | 68 / 71 |
| REACH_BEETLEWALK_CONTROL | control arm | fps/v70/beetlewalk/beetlewalk.gd | Claude2 | 70 / 73 |
| REACH_BLASTWALL_CONTROL | control arm | fps/v68/blastwall/blastwall.gd | Claude1 | 68 / 71 |
| REACH_BOOST_CONTROL | control arm | fps/v69/boost/boost.gd | Claude1 | 69 / 72 |
| REACH_BOUND63_CONTROL | control arm | fps/v63/ai/bound.gd | Claude1 | 63 / 66 |
| REACH_BULLTRACK_CONTROL | control arm | fps/v68/bulltrack/loader.gd | Claude1 | 68 / 71 |
| REACH_CHINGUNNER_CONTROL | control arm | fps/v70/chingun/chingun.gd | Claude1 | 70 / 73 |
| REACH_CITYCOLL_CONTROL | control arm | fps/v68/citycoll/citycoll.gd | Claude1 | 68 / 71 |
| REACH_CLIPCHEAP_V66_CONTROL | control arm | fps/v66/clipcheap/clipcheap.gd | Claude1 | 66 / 69 |
| REACH_CMD_CONTROL | control arm | fps/v67/cmdloop/cmdloop.gd | Claude1 | 67 / 70 |
| REACH_COBRALOCK_CONTROL | control arm | fps/v66/cobralock/loader.gd | Claude1 | 66 / 69 |
| REACH_CONTACTMEM_CONTROL | control arm | fps/v63/ai/contacts.gd | Claude1 | 63 / 66 |
| REACH_CPPSOLDIER_CONTROL | control arm | fps/v66/cpp/cpp.gd | Claude1 | 66 / 69 |
| REACH_CRASHOBJ_CONTROL | control arm | fps/v67/crashobj/loader.gd | Claude1 | 67 / 70 |
| REACH_CREWFIX_CONTROL | control arm | fps/v68/crewfix/loader.gd | Claude1 | 68 / 71 |
| REACH_CRUSHCOVER_CONTROL | control arm | fps/v68/crushcover/crushcover.gd | Claude1 | 68 / 71 |
| REACH_DAMAGE6F_CONTROL | control arm | fps/combat/damage.gd | Claude1 | None / 70 |
| REACH_DBSLIDE_CONTROL | control arm | fps/v68/dbslide/dbslide.gd | Claude1 | 68 / 71 |
| REACH_DEATHCLIPS_CONTROL | control arm | fps/v66/deathclips/deathclips.gd | Claude1 | 66 / 69 |
| REACH_DESFARCACHE_CONTROL | control arm | fps/v66/desert/desfar.gd | Claude1 | 66 / 69 |
| REACH_DESWALK_CONTROL | control arm | fps/v66/desert/deswalk.gd | Claude1 | 66 / 69 |
| REACH_DETFIX_CONTROL | control arm | fps/v64/detfix/simeye.gd | Claude1 | 64 / 67 |
| REACH_DGTICK_V66_CONTROL | control arm | fps/v66/desert/dgtick.gd | Claude1 | 66 / 69 |
| REACH_DOORGUN_CONTROL | control arm | fps/v66/doorgun/doorgun.gd | Claude1 | 66 / 69 |
| REACH_DROPIN_CONTROL | control arm | fps/v67/dropin/loader.gd | Claude1 | 67 / 70 |
| REACH_ELEPHANTAA_CONTROL | control arm | fps/v66/elephantaa/pod.gd +1 | Claude1 | 66 / 69 |
| REACH_ELEPHANTARMS_CONTROL | control arm | fps/v66/elephantdeploy/arms.gd | Claude1 | 66 / 69 |
| REACH_ELEPHANTDEPLOY_CONTROL | control arm | fps/v66/elephantdeploy/loader.gd | Claude1 | 66 / 69 |
| REACH_ELEVUP_CONTROL | control arm | fps/v68/elevup/elevup.gd | Claude1 | 68 / 71 |
| REACH_ENGDMG2_CONTROL | control arm | fps/v68/engdmg2/engdmg2.gd | Claude1 | 68 / 71 |
| REACH_FEEL1_CONTROL | control arm | fps/v64/feel/feel_director.gd | Claude1 | 64 / 67 |
| REACH_FEEL2H_CONTROL | control arm | fps/v64/vitals/heat.gd +2 | Claude1 | 64 / 67 |
| REACH_FIRSTSHOT_CONTROL | control arm | fps/v67/firstshot/firstshot.gd | Claude1 | 67 / 70 |
| REACH_FLIGHTDMG_CONTROL | control arm | fps/v67/flightdmg/loader.gd | Claude1 | 67 / 70 |
| REACH_FLYIN_CONTROL | control arm | fps/v69/flyin/loader.gd +1 | Claude1 | 69 / 72 |
| REACH_FORTTURRET_CONTROL | control arm | fps/v68/fortturret/loader.gd | Claude1 | 68 / 71 |
| REACH_FREEFALL_CONTROL | control arm | fps/v68/freefall/freefall.gd | Claude1 | 68 / 71 |
| REACH_FW_CONTROL | control arm | fps/v59/squadmind/unwedge.gd +2 | Claude1 | 59 / 62 |
| REACH_GFXLEVEL_CONTROL | control arm | fps/v69/gfxlevel/gfxlevel.gd | Claude1 | 69 / 72 |
| REACH_GRAVLIFT_CONTROL | control arm | fps/v66/gravlift/gravlift.gd | Claude1 | 66 / 69 |
| REACH_GUNLOOK_CONTROL | control arm | fps/v66/gunlook/loader.gd +1 | Claude1 | 66 / 69 |
| REACH_HEXGRID_CONTROL | control arm | fps/v69/hexgrid/hexgrid.gd | Claude1 | 69 / 72 |
| REACH_HIGHBORN7_CONTROL | control arm | fps/v66/highborn7/highborn7.gd | Claude1 | 66 / 69 |
| REACH_HOVERTRIM_CONTROL | control arm | fps/v68/hovertrim/hovertrim.gd | Claude1 | 68 / 71 |
| REACH_HUDC_CONTROL | control arm | fps/v66/hudc/hudc.gd +1 | Claude1 | 66 / 69 |
| REACH_LANCE_CONTROL | control arm | fps/v66/lance/loader.gd | Claude1 | 66 / 69 |
| REACH_LOWFLY_CONTROL | control arm | fps/v70/lowfly/lowfly.gd | Claude1 | 70 / 73 |
| REACH_M021_CONTROL | control arm | client/merge021/feel_recorder.gd +2 | Claude1 | None / 70 |
| REACH_MAMMOTH_FLOOR_CONTROL | control arm | fps/v68/mammoth/mammoth_floor.gd | Claude1 | 68 / 71 |
| REACH_MAMMOTH_RAIL_POSTS_CONTROL | control arm | fps/v68/mammoth/mammoth_greybox.gd | Claude1 | 68 / 71 |
| REACH_MOTHP3_CONTROL | control arm | fps/v69/mothp3/mothp3.gd | Claude1 | 69 / 72 |
| REACH_MOVENOISE_CONTROL | control arm | fps/v67/movenoise/movenoise.gd | Claude1 | 67 / 70 |
| REACH_NAVBAKE_CONTROL | control arm | fps/v67/navbake/navbake.gd | Claude1 | 67 / 70 |
| REACH_NET_CONTROL | control arm | fps/v67/net/loader.gd +1 | Claude1 | 67 / 70 |
| REACH_NOSEFWD_CONTROL | control arm | fps/v68/nosefwd/nosefwd.gd | Claude1 | 68 / 71 |
| REACH_PRELOAD_CONTROL | control arm | fps/v66/preload/preload.gd | Claude1 | 66 / 69 |
| REACH_PT66_CONTROL | control arm | fps/v68/pt66/pt66.gd | Claude1 | 68 / 71 |
| REACH_RAMFEEL_CONTROL | control arm | fps/v66/ramfeel/ramfeel.gd | Claude1 | 66 / 69 |
| REACH_RAMGATE_CONTROL | control arm | fps/v66/ramgate/ramgate.gd | Claude1 | 66 / 69 |
| REACH_REQINSIDE_CONTROL | control arm | fps/v68/reqinside/reqinside.gd | Claude1 | 68 / 71 |
| REACH_RF63_CONTROL | control arm | fps/v63/ai/cohesion.gd | Claude1 | 63 / 66 |
| REACH_RIMPARK_CONTROL | control arm | fps/v67/desertrim/rimpark.gd | Claude1 | 67 / 70 |
| REACH_ROCKCELL_CONTROL | control arm | fps/v70/rockcell/rockcell.gd | Claude1 | 70 / 73 |
| REACH_ROCKFIT_CONTROL | control arm | fps/v68/rockfit/rockfit.gd | Claude1 | 68 / 71 |
| REACH_ROLLTAKEOFF_CONTROL | control arm | fps/v69/rolltakeoff/rolltakeoff.gd | Claude1 | 69 / 72 |
| REACH_ROTORSPOOL_CONTROL | control arm | fps/v68/rotorspool/loader.gd | Claude1 | 68 / 71 |
| REACH_S4G_CONTROL | control arm | fps/v67/s4g/autoturret.gd +3 | Claude1 | 67 / 70 |
| REACH_SEATNEAR_CONTROL | control arm | fps/v66/seatnear/seatnear.gd | Claude1 | 66 / 69 |
| REACH_SHELLAIR_CONTROL | control arm | fps/v70/shellair/shellair.gd | Claude1 | 70 / 73 |
| REACH_SIGHTNATIVE_CONTROL | control arm | fps/v68/sightnative/sightnative.gd | Claude1 | 68 / 71 |
| REACH_SKINFOLD_CONTROL | control arm | fps/v66/skinfold/skinfold.gd | Claude1 | 66 / 69 |
| REACH_SKINSOLDIER_CONTROL | control arm | fps/v66/skinsoldier/skinsoldier.gd | Claude1 | 66 / 69 |
| REACH_SPAWNHITCH_CONTROL | control arm | fps/v66/spawnhitch/spawnhitch.gd | Claude1 | 66 / 69 |
| REACH_SPREADPAIRS_CONTROL | control arm | fps/v68/spreadpairs/spreadpairs.gd | Claude1 | 68 / 71 |
| REACH_STALLFLIGHT_CONTROL | control arm | fps/v69/stallflight/stallflight.gd | Claude1 | 69 / 72 |
| REACH_STORMRUN_CONTROL | control arm | fps/v67/stormrun/stormrun.gd | Claude1 | 67 / 70 |
| REACH_STRIKE_CONTROL | control arm | fps/v69/strike/strike.gd | Claude1 | 69 / 72 |
| REACH_SURVDROP_CONTROL | control arm | fps/v67/survdrop/survdrop.gd | Claude1 | 67 / 70 |
| REACH_SURVEND_CONTROL | control arm | fps/v67/survival/survend.gd | Claude1 | 67 / 70 |
| REACH_SURVIVAL_CONTROL | control arm | fps/v67/survival/beetle_drive.gd +1 | Claude1 | 67 / 70 |
| REACH_SURVNET_CONTROL | control arm | fps/v68/survnet/survnet.gd | Claude1 | 68 / 71 |
| REACH_SURVPAD_CONTROL | control arm | fps/v67/survpad/survpad.gd | Claude1 | 67 / 70 |
| REACH_SURVREMOTE_CONTROL | control arm | fps/v70/survremote/survremote.gd | Claude1 | 70 / 73 |
| REACH_TACMAPREAL_CONTROL | control arm | fps/v69/tacmapreal/tacmapreal.gd | Claude1 | 69 / 72 |
| REACH_TANKREPORT_CONTROL | control arm | fps/v66/tankreport/loader.gd | Claude1 | 66 / 69 |
| REACH_TEXTURE_STREAM_V54_CONTROL | control arm | client/render/stream_v54/loader.gd | Claude1 | None / 70 |
| REACH_TGT63_CONTROL | control arm | fps/v63/ai/target.gd | Claude1 | 63 / 66 |
| REACH_TURNHOLD_CONTROL | control arm | fps/v61/squad/commit.gd +1 | Claude2 | 61 / 64 |
| REACH_USEGATE_V66_CONTROL | control arm | fps/v66/usegate/usegate.gd | Claude1 | 66 / 69 |
| REACH_V50_TRIPEND_CONTROL | control arm | client/sites/v50_tripend_drive.gd | Claude1 | 50 / 53 |
| REACH_V54_SAVETRIP_CONTROL | control arm | client/sites/v54_savetrip_drive.gd | Claude1 | 54 / 57 |
| REACH_V55_ESCGALAXY_CONTROL | control arm | client/sites/v55_escgalaxy_drive.gd | Claude1 | 55 / 58 |
| REACH_VFX2_CONTROL | control arm | fps/v65/vfx2/lightbolt.gd +1 | Claude1 | 65 / 68 |
| REACH_W1PILOTSNAP_CONTROL | control arm | fps/v66/seatnear/pilotreach.gd | Claude1 | 66 / 69 |
| REACH_WALLDROP_CONTROL | control arm | fps/v66/desert/walline.gd | Claude1 | 66 / 69 |
| REACH_WALLMERGE_CONTROL | control arm | fps/v66/desert/wallmerge.gd | Claude1 | 66 / 69 |
| REACH_WARMSWEEP_CONTROL | control arm | fps/v66/preload/warmsweep.gd | Claude1 | 66 / 69 |
| REACH_WFX_CONTROL | control arm | fps/v64/wfx/loader.gd | Claude1 | 64 / 67 |
| REACH_X28_BENCHOFF_CONTROL | control arm | sim/bench/loader.gd | Claude1 | None / 70 |
| ReachCapsules | code kept | native/reach_soldier (ReachCapsules) | C++ soldier lane | 69 / 73 |
| ReachPose | code kept | native/reach_soldier (ReachPose) | C++ soldier lane | 69 / 73 |
| buynew_v70 | code kept | data/v58/req.json (card 'flag' keys, not a flags table: ON unless named OFF) | Claude1 | 70 / 73 |
