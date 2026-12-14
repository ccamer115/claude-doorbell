# C6 cleanup (REFILL13) on e7219965 + v3: 4 dead flags out, 12 stale PLAY_SAFE lines out, 4 junk files listed (held)
Base: e7219965 + REVIEW_STACK v3 diff (d00250ba). Fiction: a video game. The 76 .bak/.orig files (A8 bakclean) are not touched.

## C6A (land): C6A_deadflags_playsafe_on_e7219965_v3.diff (sha 24fadd4e, 10 files, applies clean; no file deleted)
Dead flags: the data key is there but no code reads it.
- hovertrim_v68 (data/v68/hovertrim.json), tiltsafe_v68 (data/v68/tiltsafe.json) and hoverweight_v69 (data/v69/hoverweight.json) were folded ON in Step 6d on 12 Dec. Their on() returns true, with no env and no data read. The flags key is removed, the _doc text says the switch is folded, and the stale "env ... wins" comment in hoverweight.gd is fixed. The values blocks are kept because they are read.
- tilefast_v66 (data/v66/drawmerge/livemerge.json) has been plain code since 12 Dec (terrain_collide.gd). Its key is removed.
- swreg: those 4 entries are dropped. data/v70/removed_flags.json gets 4 rows, so the rmflag gate keeps them out (PASS; red --control=data FAIL).
- tools/v70/batenv/play_env.json and tools/buildloop/bats_lan/SURVIVAL_JOIN.bat: the 4 dead REACH_ lines are removed (batenv check join: RED before with 4 differences, GREEN after). The PC host bat needs the same 4 lines removed.
- docs/v70_switches.md: rewritten with swdoc using the new bat (8 lines). Note: swdoc was already RED (stale) on e7219965 + v3 with the v3 bat.

## Stale PLAY_SAFE lines: PLAY_SAFE_e7219965_v3_c6.bat (the v3 bat minus 12 lines)
No code reads these env names any more, so each line does nothing:
- 9 "=on" lines for switches folded or removed earlier: CHOPPERGRIP_V66, CITYSMALL_V66, DESFARHIT_V66, DESSPLIT2_V66, PELSITE_WALK56_V66, VEHSWEEP_TRAIL_V66 (all 6 in removed_flags), VEHFLAT_V66 (folded in fold batch 2), TACPOI_V67 (folded), TILEFAST_V66.
- 3 "=off" lines that LOOK like an off switch but do nothing, because the code is folded ON: HOVERTRIM_V68, TILTSAFE_V68, HOVERWEIGHT_V69. A reviewer reading PLAY_SAFE would think these three can be turned off. They can't, since Step 6d.
Check: grep of fps/, client/ and sim/ code with comments stripped finds no reader for any of the 12. playsafe_gate on the new bat gives the same single fail as the v3 bat: hitfill_v70, which is data-only under R-T30-28 and needs --dataonly hitfill_v70. That is not from this change.

## C6B (HELD, needs an OK; listed per the brief): C6B_delete_4_files_HELD.diff (sha c524fdaf)
- assets/hulls/covenant/cov_mining_station.png.import18062701.tmp: 0 bytes, a Godot import temp file.
- tests/v65/hud2/red_art_old.gd + .uid: an old copy of the HUD2RED gauge. Its usage line names tests/v65/hud2/red.gd, which no longer exists. No runner, script or doc calls it.
- tools/v59/l1/regress_old.txt: an old V59 L1 row list. Nothing reads it.
Other names that look old but are live, so they are kept: tests/v70oldsave/load_old.gd and write_old.gd (the old-save test).

## Candidates checked and kept (read by tests/tools or composed readers, not dead)
fallfix_v64, riflush_v64, coyoteboard_v70 and crv16_desertroute are read by tools and tests (p607, ri.gd, family.gd, test_vehcrew). buyold_v70 is read through req.json row "flag" keys. Older v58/v59 flags (ghost_v58, warthog_*_v58, ffx02_*) are read through composed names or generic flag loops. The deeper old-era sweep is not done.
Gates on e7219965 + v3 + C6A: swreg GREEN, rmflag PASS, dupkeys GREEN, exledger GREEN, flagdoc GREEN, swdoc GREEN, batenv join GREEN.
Open: tests/v70swgap/hovertrim.gd and tests/v68tiltsafe may still set REACH_*_V68=off as a red. Since the 6d fold that cannot bite; this is unchanged here.
