# OFF BACKLOG on PC main fec5a422 (master table, owner: Claude2 CRV04 D thread)

Built 14:12Z 14 Dec from every bool in a data/**/*.json top-level flags table that is false (137 OFF + 1 mixed = 138), same scan as tools/v70/swreg. Costa's rule 14:07Z: no switch stays OFF without a written reason + an ON date or the deciding PC row.

**Claim a row:** `mkdir /mnt/project-files/CRV17C/CRV04/D/OFF/<switch>` (succeeds = yours). Put your result in that folder (diff turning it ON with gauge + red + PLAY_SAFE line, OR a removal diff deleting the dead arm with the reason). Tell the coordinator; this thread updates the status column.

Columns: born (version), data file, code refs (times the name appears in client/fps/sim .gd), perf? (name looks frame-cost: needs the PC before/after row before ON), data comment says, status.

| # | switch | born | data file | code refs | perf? | comment says | status  go-ON date / deciding PC row |
|---|---|---|---|---|---|---|---|---|
| 1 | aaridge_v68 | v68 | data/v68/aaridge.json | 7 |  |  | 15:32Z aaridge_v68 ON (data flip 95e01934; cloud rig with stand-in Firebase Command: LAND/RANGE/PLAN PASS, off and inrange red FAIL; ride-in rows owed on PC: cloud has no Millipede model) | ON now |
| 2 | aggro_air_v66 | v66 | data/v66/aggro.json | 9 |  |  | id: OFF backlog row 2 aggro_air_v66 |  |
| 3 | aifiremove_v70 | v70 | data/v70/aifiremove.json | 3 |  | Default ON (Costa 14 Dec 02:08Z: default on, before/after fr | HOLD OFF: PC AIBUDGET row (100 soldiers) tonight 14 Dec; ON if within budget (Costa rule; coordinator 14:08Z) | tonight |
| 4 | aigren_v70 | v70 | data/v70/aigren.json | 6 |  | Default ON (Costa 14 Dec 02:08Z: default on, before/after fr | HOLD OFF: PC AIBUDGET row tonight 14 Dec (same as aifiremove) | tonight |
| 5 | attack_jump_v53 | v53 | data/movement/travel_v53.json | 6 |  |  | claimed (folder, no status yet) |  |
| 6 | attack_land_v54 | v54 | data/movement/travel_v54.json | 4 |  |  | attack_land_v54 STAY-OFF 2026-12-14T15:08Z (date -u): strategy game; PLAY_FLAGS const fixes it false; written reason already in data (Costa G10 30 Oct: stopgap not needed with shield_two_rate_v55); retire with the OLDMODEL cleanup | Costa |
| 7 | badger_r9_v68 | v68 | data/v68/badger.json | 4 |  |  | 2026-12-14T15:00:40Z badger_r9_v68 ON bound to R10: gauge PASS 4/4 BADGER rows, red noswap FAIL; R10 glbs must be copied into the PC tree; PLAY_SAFE line missing from bat; PC seat row owed | ON now |
| 8 | bastionaa_v70 | v70 | data/v70/bastion.json | 4 |  |  | 14:50Z bastion trio ON (data+swreg diff on fec5a422), gauge 15/16 PASS, each red FAILS; D8 rider gap (LAN joiner on deck not carried), PC D8 + LAN rider row Tue 15 Dec | ON now |
| 9 | bastiondrive_v70 | v70 | data/v70/bastion.json | 5 |  |  | 14:50Z bastion trio ON (data+swreg diff on fec5a422), gauge 15/16 PASS, each red FAILS; D8 rider gap (LAN joiner on deck not carried), PC D8 + LAN rider row Tue 15 Dec | ON now |
| 10 | bastionnav_v70 | v70 | data/v70/bastion.json | 40 | perf? |  | 14:50Z bastion trio ON (data+swreg diff on fec5a422), gauge 15/16 PASS, each red FAILS; D8 rider gap (LAN joiner on deck not carried), PC D8 + LAN rider row Tue 15 Dec | ON now |
| 11 | beam_contact_v551 | v55 | data/fx/contact_heat_v551.json | 4 |  |  | 2026-12-14T15:08:26Z beam_contact_v551: STAYS OFF (art match fails its own CONTACTMATCH red; deciding PC row contact_match2 --control=contacton); no diff | MISSING (owner to add) |
| 12 | beamlock_v67 | v67 | data/v67/beetleguns.json | 3 |  |  | 2026-12-14T15:03Z beamlock_v67 REMOVED (Costa 14:56Z): removal diff 4 files, beetlegun gauge + boot_world/damage/hit/wave dumps identical before/after | remove (list to Costa) |
| 13 | beamlook_v66 | v66 | data/v66/beamlook.json | 5 |  |  | 2026-12-14T15:12:07Z REMOVED beamlook_v66 flag + enabled() (no caller; look always on since 30 Nov): diff e5e56609, probe 12/12, red FAIL 3, beetlegun gate identical before/after | remove (list to Costa) |
| 14 | beetlefit_v66 | v66 | data/v66/beetlefit.json | 4 |  |  | beetlefit_v66: STAYS OFF (Costa i41 closed 14 Dec: boarded only once downed); see OFF_REASON.md | Costa |
| 15 | bfinterp_v66 | v66 | data/v66/bfflight.json | 3 |  |  | bfinterp_v66 / RETIRED: removal diff retire/bfinterp_v66_RETIRE_on_main_fec5a422.diff (484a989d), goldens identical, check_row_pairs MANUALINTERP/BFINTERP exclusion to drop on PC / 2026-12-14T15:30:58Z | remove (list to Costa) |
| 16 | bfinvert_v66 | v66 | data/v66/bfflight.json | 8 |  |  | id: OFF backlog row 16 bfinvert_v66 |  |
| 17 | bfland_terrain_v66 | v66 | data/v66/bfflight.json | 7 |  |  | 2026-12-14T15:12:55Z bfland_terrain_v66: ALREADY COVERED by RED R4 i71 (Seraph landing): /mnt/project-files/CRV17C/RED/R4/i71/bfland_v70_on_3b73c817.diff turns it ON behind REACH_BFLAND_V70=off (PLAY_SAFE line), unit gauge PASS /  | ON now |
| 18 | bfmantle_v66 | v66 | data/v66/bfflight.json | 5 |  |  | 2026-12-14T15:14:50Z bfmantle_v66: STAYS OFF (its gauge's ON arm fails on fec5a422: no climb; unit gauge stale after 6d folds); deciding row = MANTLE PASS with switch on | RETIRE (coord ruling 14:49Z; removal diff by claimer) |
| 19 | bframpfit_v66 | v66 | data/v66/bfflight.json | 2 |  |  | id: OFF backlog row 19 bframpfit_v66 |  |
| 20 | boltspeed_j80 | v65 | data/v65/vfx2/vfx2.json | 4 |  |  | 2026-12-14T15:21:57Z boltspeed_j80 stays OFF: craft-only (not soldiers); Costa's yes 15:13Z was 'only soldiers'; question sent; default off + arm removed post-demo if no answer by 17 Dec. HANDBACK in boltspeed_j80/ | Costa |
| 21 | boltspeed_r2 | v65 | data/v65/vfx2/vfx2.json | 4 |  |  | 2026-12-14T15:21:57Z boltspeed_r2 ON (soldiers only: foot plasma rifle 120 / pistol 100 m/s), gauge g_j80_soldiers PASS, red FAIL; Titan Beetle unchanged (gauge rows); see ../boltspeed_j80/HANDBACK.md | ON now |
| 22 | bound_v64 | v64 | data/v64/bound.json | 9 |  |  | 2026-12-14T15:16:39Z bound_v64: HOLD OFF (AI behaviour change: needs the PC AIBUDGET row; add to tonight's batch with aifiremove/aigren) | tonight |
| 23 | brainlockstep_v66 | v66 | data/v66/brains.json | 3 |  |  | brainlockstep_v66 / STAYS OFF: test lever (golden soldier_trace env on), ON in play would block frames on brain ticks; OFF_REASON.md / 2026-12-14T15:18:22Z | MISSING (owner to add) |
| 24 | buyold_v70 | v70 | data/v58/req.json | 0 |  |  | 14:16Z buyold_v70: STAYS OFF (inverted switch; Costa 13 Dec ruling hides old cards; retire 2 rows after buynew build played) | Costa |
| 25 | cis_deck_explosions_cis03 | ? | data/fx/cis03_switches_v52.json (mixed) | 4 |  |  | cis_deck_explosions_cis03 / ALREADY ON in play, no change / 2026-12-14T15:18:33Z | ON now |
| 26 | citylod_v66 | v66 | data/v66/desert/desert.json | 2 | perf? |  | 14:32Z citylod_v66: STAYS OFF: draw-merge experiment, PC DRAWMERGE_4 row Tue 15 Dec, ON or remove 16 Dec | Tue 15 Dec |
| 27 | clearray_v68 | v68 | data/v68/freefall.json | 5 | perf? |  | clearray_v68 ON 2026-12-14T14:59Z (date -u): dead-stick fall-through fix taken out of the Step 6d fold (was hard-wired false); env REACH_CLEARRAY_V68=off PLAY_SAFE; gauge ri_clearray C1/C2 PASS, red C1 FAIL; boot_world + flight_ta | ON now |
| 28 | covenant_bays_fx07 | ? | data/combat/covenant_armed_fx07.json | 3 |  |  | covenant_bays_fx07 / STAYS OFF: written reason exists (RCS has no damage sections, DATA check red, gap V49-HULLS-G4); space layer, not in the desert demo; OFF_REASON.md / 2026-12-14T15:18:48Z | RETIRE (coord ruling 14:49Z; removal diff by claimer) |
| 29 | crashbake_v66 | v66 | data/v66/crash.json | 7 | perf? |  | open |  |
| 30 | cruise_lag_v51 | v51 | data/movement/cruise_x17.json | 7 |  |  | cruise_lag_v51 / STAYS OFF: written reason exists (exposed a fleet stall, D-V51-MOVEMENT-04); space layer, not in the desert demo; OFF_REASON.md / 2026-12-14T15:18:55Z | RETIRE (coord ruling 14:49Z; removal diff by claimer) |
| 31 | desert_v66 | v66 | data/v66/desert/desert.json | 50 |  |  | 14:32Z desert_v66: ON in data (only the Tests desert-map scene reads it; its row already set it on) | ON now |
| 32 | desfarall_v70 | v70 | data/v70/desfarall.json | 3 | perf? | Default ON (Claude1 ruling 13 Dec 16:56Z) | 2026-12-14T14:38Z DONE desfarall_v70 ON (data), gauge PASS from data, red FAIL; PC LAN frame row owed | ON now |
| 33 | desfarcache_v66 | v66 | data/v66/desert/desert.json | 3 | perf? |  | 14:32Z desfarcache_v66: ON (same answers, 2.4x cheaper per call); cloud red blind, PC red + soldier_trace Tue 15 Dec | ON now |
| 34 | desfront_v66 | v66 | data/v66/aggro.json | 3 |  |  | 2026-12-14T14:20Z desfront_v66 REMOVED (dead arm: desert_game_node hooks never folded; ON == OFF). Diff after R3_1, boot_world identical, deadcode PASS. HANDBACK.md | remove (list to Costa) |
| 35 | desnav_v66 | v66 | data/v66/desert/desert.json | 8 | perf? |  | 14:32Z desnav_v66: ON in data (already forced on by demo_desert.gd; no change) | ON now |
| 36 | destick30_v66 | v66 | data/v66/desert/desert.json | 2 |  |  | 14:32Z destick30_v66: STAYS OFF: 30 Hz experiment; PC DESTICK30 row Tue 15 Dec, else remove Wed 16 Dec | Tue 15 Dec |
| 37 | deswalk_v66 | v66 | data/v66/desert/desert.json | 5 |  |  | 14:32Z deswalk_v66: ON in data (already forced on by demo_desert.gd; no change) | ON now |
| 38 | dev_stutter_v60 | v60 | data/v60/devesc.json | 4 |  |  | dev_stutter_v60 REMOVED-deadflag 2026-12-14T14:52Z (date -u): never read (code, data rows, loader call sites); flag + swreg entry removed; deadflag.py PASS, red (flag back) FAIL; diff sha 38e43388 (4 flags in one diff). | remove (list to Costa) |
| 39 | drbc12_v69 | v69 | data/v69/drbc12.json | 15 |  |  | drbc12_v69 / STAYS OFF: art candidate awaiting Costa's host-check approval (5 sub-switches already ON behind it); OFF_REASON.md / 2026-12-14T15:19:23Z | Costa |
| 40 | elephantdrop_v66 | v66 | data/v66/desert/desert.json | 5 |  |  | 14:32Z elephantdrop_v66: STAYS OFF: adds a new wall line to the demo map; PC ELEPHANTDROP look row Tue 15 Dec | Tue 15 Dec |
| 41 | engglow_sockets_v68 | v68 | data/v68/engglow.json | 5 |  |  | claimed (folder, no status yet) |  |
| 42 | enginehold_v67 | v67 | data/v67/s4fix.json | 3 |  |  | 2026-12-14T14:48Z enginehold_v67 ON DONE cloud: audio-only; jumps ON 1 vs OFF 3 (red); climb half cloud-rig, PC owed; diff + PLAY_SAFE | ON now |
| 43 | face_first_v53 | v53 | data/movement/travel_v53.json | 4 |  |  | face_first_v53 STAY-OFF 2026-12-14T15:08Z (date -u): strategy game; PLAY_FLAGS const fixes it false; written reason already in data (superseded by face_first_v54 ON); retire with the OLDMODEL cleanup (needs OK). | HANDBACK: - Action: none. Retire candidate together with the whole V53 travel loader when the strategy game's OLDMODEL put-backs are retired (Costa's call; code deletion) |
| 44 | faction_balance_x20 | ? | data/combat/faction_doctrine_x20.json | 8 |  |  | faction_balance_x20 / STAYS OFF: unratified balance guesses (Costa's call), space layer, not in the desert demo; OFF_REASON.md / 2026-12-14T15:19:07Z | Costa |
| 45 | feelrange_v64 | v64 | data/v64/feel/feel.json | 5 |  |  | open |  |
| 46 | ffx02_ballista_fx_v66 | v66 | data/v66/ffx02/ffx02.json | 1 |  |  | 14:45Z ffx02_ballista_fx_v66: STAYS OFF: live Hawk lacks FAN_TILT sockets; remap + PC row Tue 15 Dec, else remove 16 Dec | Tue 15 Dec |
| 47 | ffx02_bombard_fx_v66 | v66 | data/v66/ffx02/ffx02.json | 0 |  |  | 14:19Z ffx02_bombard_fx_v66 ON (makes boostfx reach the Bombard), gauge 3/3, red 3/3 FAIL, PC look+frame owed | ON now |
| 48 | ffx02_crossbow_fx_v66 | v66 | data/v66/ffx02/ffx02.json | 0 |  |  | 14:19Z ffx02_crossbow_fx_v66: STAYS OFF: needs ffx02_crossbow_merge_v66 model (live Falcon lacks NACELLE/AIRFRAME sockets); ON with it | HANDBACK: # ffx02_crossbow_fx_v66: STAYS OFF for now, with a written reason (14:19Z 14 Dec, date -u, cloud, main fec5a422) |
| 49 | ffx02_crossbow_merge_v66 | v66 | data/v66/ffx02/ffx02.json | 0 | perf? |  | 14:19Z ffx02_crossbow_merge_v66: STAYS OFF: Crossbow model swap needs Costa's look + boarding PC row; then ON with crossbow_fx | Costa |
| 50 | ffx02_drawbridge_fx_v66 | v66 | data/v66/ffx02/ffx02.json | 0 | perf? |  | 14:19Z ffx02_drawbridge_fx_v66: removal candidate: superseded by engfx_v68 (ON); flag has no effect today; nothing deleted | remove (list to Costa) |
| 51 | ffx02_drawbridge_merge_v66 | v66 | data/v66/ffx02/ffx02.json | 0 | perf? |  | 14:19Z ffx02_drawbridge_merge_v66: STAYS OFF: rides with ffx02_drawbridge_r4b_v66 (row 52), decided together | HANDBACK: # ffx02_drawbridge_merge_v66: STAYS OFF, tied to ffx02_drawbridge_r4b_v66 (backlog row 52) (14:19Z 14 Dec, date -u, cloud) |
| 52 | ffx02_drawbridge_r4b_v66 | v66 | data/v66/ffx02/ffx02.json | 1 | perf? |  | 14:45Z ffx02_drawbridge_r4b_v66: STAYS OFF: Drawbridge R4b model swap, PC look row Tue 15 Dec, else remove 16 Dec | Tue 15 Dec |
| 53 | ffx02_hullparts_v66 | v66 | data/v66/ffx02/ffx02.json | 7 |  |  | open |  |
| 54 | ffx02_movers_v66 | v66 | data/v66/ffx02/ffx02.json | 3 |  |  | open |  |
| 55 | ffx02_trebuchet_fx_v66 | v66 | data/v66/ffx02/ffx02.json | 2 |  |  | 14:45Z ffx02_trebuchet_fx_v66: STAYS OFF: engine look change on the E2 Trebuchet, PC TREB_FX row Tue 15 Dec, else remove 16 Dec | Tue 15 Dec |
| 56 | ffx02_trebuchet_merge_v66 | v66 | data/v66/ffx02/ffx02.json | 0 | perf? |  | 14:19Z ffx02_trebuchet_merge_v66: removal candidate: T1 merge row never read while E2 is ON; nothing deleted | remove (list to Costa) |
| 57 | ffx02_trebuchet_t1_v66 | v66 | data/v66/ffx02/ffx02.json | 3 |  |  | 14:45Z ffx02_trebuchet_t1_v66: removal candidate: T1 never used while E2 ON; goes with trebuchet_merge removal, Wed 16 Dec | remove (list to Costa) |
| 58 | fire_lanes_v55 | v55 | data/combat/fire_lanes_v55.json | 14 |  |  | open |  |
| 59 | firerate_r2 | v65 | data/v65/vfx2/vfx2.json | 9 |  |  | 2026-12-14T15:21:57Z firerate_r2 stays OFF: craft-only (not soldiers); Costa's yes 15:13Z was 'only soldiers'; question sent; default off + arm removed post-demo if no answer by 17 Dec. HANDBACK in boltspeed_j80/ | Costa |
| 60 | flak_v43 | v43 | data/combat/flak_v43.json | 6 |  |  | open |  |
| 61 | flightdmg_overlay_v67 | v67 | data/v67/flightdmg.json | 5 | perf? |  | open |  |
| 62 | flux_charge | ? | data/combat/model.json | 16 |  |  | open |  |
| 63 | friendline_v70 | v70 | data/v70/friendline.json | 3 |  | DEFAULT ON (Costa 14 Dec 02:07Z) | 2026-12-14T14:22Z friendline_v70 ON (data flip + gauge tests/v70friendline/fl_on.gd PASS, red env off FAIL bad=2; cost <=2.3 us per Marine shot decision with 3 joiners). PLAY_SAFE set REACH_FRIENDLINE_V70=off. HANDBACK.md | ON now |
| 64 | g5rifles_v68 | v68 | data/v68/g5rifles.json | 3 |  |  | g5rifles_v68 ON-in-data 2026-12-14T14:46:49Z cloud: AR G5 probe PASS, red FAIL; BR row cloud artifact; PLAY_SAFE line missing from bat; PC probe row owed | ON now |
| 65 | geardmg_v67 | v67 | data/v67/gear.json | 8 |  |  | open |  |
| 66 | gearself_v66 | v66 | data/v66/pelmode.json | 3 |  |  | 2026-12-14T15:15Z gearself_v66 ON DONE cloud: unit gauge PASS / red FAIL, get_meta error fixed, golden dumps identical, PLAY_SAFE line; PC Pelican row recommended | ON now |
| 67 | gravlift_v66 | v66 | data/v66/gravlift.json | 3 |  |  | gravlift_v66: STAYS OFF (Costa i41 closed 14 Dec); see OFF_REASON.md | Costa |
| 68 | hawkfix_v70 | v70 | data/v70/hawkfix.json | 4 |  |  | hawkfix_v70: ALREADY FLIPPED ON by the Hawk thread: CRV17C/HAWKBEETLE/HAWK/J30_FLIP_hawkfix_all_mothfx_on_fec5a422.diff (hawkfix_v70 false -> true, gauges in HAWK/gauges). No new work here. 2026-12-14T14:27Z | ON now |
| 69 | helischeme_v2_v66 | v66 | data/v66/heli2.json | 4 |  |  | helischeme_v2_v66 RETIRE-READY 15:06Z (date -u): live hover on a seated Drawbridge = ruled scheme for the craft (W/S pitch +-10.7, A/D roll +-22, mouse X yaw -18, mouse Y craft 0, Alt free look cam +32/craft -1.3); camera gap: mou | remove (list to Costa) |
| 70 | hitcache_v66 | v66 | data/v66/cppsoldier.json | 4 | perf? |  | open |  |
| 71 | hitlod_v66 | v66 | data/v66/brains.json | 5 | perf? |  | open |  |
| 72 | hourtwo_countdown_v58 | v58 | data/v58/hourtwo.json | 2 |  |  | hourtwo_countdown_v58 DEAD-KEPT 2026-12-14T15:07Z (date -u): hourtwo.gd on()/sw() hard-wired false (proof gauge ri_hourtwo_dead: env on -> still false); flags kept because V58 loaders read a missing flag as ON; code-arm deletion n | ON now |
| 73 | hourtwo_kit_v58 | v58 | data/v58/hourtwo.json | 3 |  |  | hourtwo_kit_v58 DEAD-KEPT 2026-12-14T15:07Z (date -u): hourtwo.gd on()/sw() hard-wired false (proof gauge ri_hourtwo_dead: env on -> still false); flags kept because V58 loaders read a missing flag as ON; code-arm deletion needs C | ON now |
| 74 | hourtwo_payer_v58 | v58 | data/v58/hourtwo.json | 4 |  |  | hourtwo_payer_v58 DEAD-KEPT 2026-12-14T15:07Z (date -u): hourtwo.gd on()/sw() hard-wired false (proof gauge ri_hourtwo_dead: env on -> still false); flags kept because V58 loaders read a missing flag as ON; code-arm deletion needs | ON now |
| 75 | hourtwo_reflex_v58 | v58 | data/v58/hourtwo.json | 2 |  |  | hourtwo_reflex_v58 DEAD-KEPT 2026-12-14T15:07Z (date -u): hourtwo.gd on()/sw() hard-wired false (proof gauge ri_hourtwo_dead: env on -> still false); flags kept because V58 loaders read a missing flag as ON; code-arm deletion need | ON now |
| 76 | hourtwo_v58 | v58 | data/v58/hourtwo.json | 26 |  |  | hourtwo_v58 DEAD-KEPT 2026-12-14T15:07Z (date -u): hourtwo.gd on()/sw() hard-wired false (proof gauge ri_hourtwo_dead: env on -> still false); flags kept because V58 loaders read a missing flag as ON; code-arm deletion needs Costa | ON now |
| 77 | hudcentre_v66 | v66 | data/v66/hudc.json | 18 |  |  | 2026-12-14T15:04:19Z hudcentre_v66 ON in data: unit PASS + red FAIL; cloud HUDC/BORECACHE inconclusive (no vehicle colliders); PC rows borecache + hudc windowed + perf walk owed; remove REACH_HUDCENTRE_V66=off from the normal PLAY | remove (list to Costa) |
| 78 | in_system_jumps | ? | data/combat/model.json | 6 |  |  | open |  |
| 79 | interpvis_v66 | v66 | data/v66/drawmerge/livemerge.json | 3 |  |  | 2026-12-14T15:18Z interpvis_v66 ON DONE cloud: gauge PASS / red FAIL, golden dumps identical, inert unless physics interpolation is on; PLAY_SAFE line | ON now |
| 80 | jets_nohandover_v68 | v68 | data/v68/nohandover.json | 6 |  |  | jets_nohandover_v68: OFF and inert (empty jets list); retire proposed | remove (list to Costa) |
| 81 | lancefx_r3_v66 | v66 | data/v66/lance.json | 3 |  |  | 2026-12-14T15:10:04Z REMOVED lancefx_r3_v66 arm (Costa 1 Dec thrusters 'don't change'): diff 4a4028a5, probe_lance verdicts identical, env=on can't flip it, boot_world identical | remove (list to Costa) |
| 82 | lightbolt_j80 | v65 | data/v65/vfx2/vfx2.json | 7 | perf? |  | 2026-12-14T15:21:57Z lightbolt_j80 stays OFF: craft-only (not soldiers); Costa's yes 15:13Z was 'only soldiers'; question sent; default off + arm removed post-demo if no answer by 17 Dec. HANDBACK in boltspeed_j80/ | Costa |
| 83 | mothfx_v70 | v70 | data/v70/mothfx.json | 6 |  |  | 2026-12-14T14:40Z DONE mothfx_v70 ON (data): probe PASS from data; red FAIL on MF-TEX only (cloud Moth never reaches top speed: SIZE/BOOST red owed on the PC); PLAY_SAFE line missing from the full bat: add | ON now |
| 84 | n18_v70 | v70 | data/v70/n18.json | 2 |  | Default OFF (13 Dec: a laptop natural-storm run reported 4 f | 2026-12-14T14:39Z DECIDED n18_v70 stays OFF: written reason + deciding laptop row named in HANDBACK.md | MISSING (owner to add) |
| 85 | net_v67 | v67 | data/v67/net.json | 20 |  |  | net_v67 REMOVED-deadflag 2026-12-14T14:38Z: data flag never read (env-only REACH_NET_V67=host/join); flag + swreg entry removed, gauge deadflag.py PASS, red (flag back) FAIL; diff sha e3eadb49 on fec5a422+perfload. Scan: 16 more n | remove (list to Costa) |
| 86 | netcap_v70 | v70 | data/v70/netcap.json | 4 | perf? | DEFAULT ON (Costa 14 Dec 02:07Z) | 2026-12-14T14:42Z netcap_v70 ON DONE cloud: diff (data + swreg), unit PASS/red FAIL, pair ON <=70 vs OFF 1,191, golden unchanged, PLAY_SAFE line | ON now |
| 87 | noseout_v581 | v58 | data/v581/hangar.json | 4 |  | default ON, env REACH_<NAME>=off | 2026-12-14T14:39Z DECIDED noseout_v581 stays OFF: written reason (PARKED58 + PELICANDROP red with ON), Spirit hangar not in the desert demo (nospirit_v70 ON); goes to post-demo Spirit fold | post-demo |
| 88 | objectives_v59 | v59 | data/v59/mapb.json | 14 |  |  | open |  |
| 89 | orbital_slots | ? | data/stations/site_stations.json | 33 |  |  | open |  |
| 90 | packsign_v70 | v70 | data/v70/packsign.json | 2 |  |  | 2026-12-14T14:25Z packsign_v70 STAYS OFF: reach_build cuts ship no raw_bundle.pck.sha256/pin (ON would refuse the PC's own bundle). Deciding PC row PACKSIGN-CUT Mon 15 Dec first cut. HANDBACK.md | Mon 15 Dec |
| 91 | pathfix_v64 | v64 | data/v64/pathfix.json | 4 |  | default ON when green, and it is not green (REALMOVE 12 fail | open |  |
| 92 | pelsite_open95_v66 | v66 | data/v66/desert/desert.json | 3 |  |  | 14:27Z pelsite_open95_v66 ON (with rear95; diff 3fabbeaa) | ON now |
| 93 | pelsite_rear95_v68 | v68 | data/v66/desert/desert.json | 4 |  |  | 14:27Z pelsite_rear95_v68 + wreck95 + open95 ON, PEL95 4/4, red 4/4 FAIL, PC LIP95 01g + frame row Tue 15 Dec | ON now |
| 94 | pelsite_wreck95_v66 | v66 | data/v66/desert/desert.json | 4 |  |  | 14:27Z pelsite_wreck95_v66 ON (with rear95; diff 3fabbeaa) | ON now |
| 95 | perf_v61 | v61 | data/v61/perf.json | 20 | perf? |  | open |  |
| 96 | poolwarm_v70 | v70 | data/v70/crv17b_c2.json | 3 | perf? | Default ON (Claude1 16:56Z) except poolwarm_v70: OFF until i | 2026-12-14T14:39Z DECIDED poolwarm_v70 stays OFF: written reason + deciding laptop row named in HANDBACK.md | MISSING (owner to add) |
| 97 | raider_retask_v58 | v58 | data/v58/nightfix.json | 0 |  |  | 14:19Z raider_retask_v58: removal candidate: reader hard-wired false in director.gd:753; nothing deleted | remove (list to Costa) |
| 98 | recoilfeel_v66 | v66 | data/v66/gunlook.json | 8 |  |  | 2026-12-14T15:05:50Z recoilfeel_v66 ON in data (bind table empty = inert until a vehicle is bound); probe PASS, switch-off red FAIL; PLAY_SAFE line missing from bat; bind list decide Tue 15 Dec | ON now |
| 99 | restamp_v66 | v66 | data/v66/floorwalk.json | 6 |  |  | restamp_v66 REMOVED-deadflag 2026-12-14T14:52Z (date -u): never read (code, data rows, loader call sites); flag + swreg entry removed; deadflag.py PASS, red (flag back) FAIL; diff sha 38e43388 (4 flags in one diff). | remove (list to Costa) |
| 100 | rockall_v70 | v70 | data/v70/rockall.json | 3 | perf? |  | 14:18Z rockall_v70 ON (data), gauge PASS / red FAIL, PLAY_SAFE line to add, PC LAN frame row owed | ON now |
| 101 | rockrange_v70 | v70 | data/v70/rockrange.json | 2 | perf? | default ON | 14:51Z rockrange_v70: STAYS OFF: frame cost, PC TIMING_TERRAIN_S1S2 T0/T1 row tonight 14 Dec or Tue 15 Dec; ON diff ready | tonight |
| 102 | rockvar_v70 | v70 | data/v70/rockvar.json | 2 | perf? | default ON | 14:51Z rockvar_v70: STAYS OFF: gauge rig-blind in cloud, PC rockvar gauge + T2 row tonight 14 Dec or Tue 15 Dec; ON diff ready | tonight |
| 103 | rotary_v66 | v66 | data/v66/gunlook.json | 6 |  |  | 2026-12-14T15:05:50Z rotary_v66 ON in data (bind table empty = inert until a vehicle is bound); probe PASS, switch-off red FAIL; PLAY_SAFE line missing from bat; bind list decide Tue 15 Dec | ON now |
| 104 | rungpreset_v59 | v59 | data/v59/mapb.json | 6 |  |  | open |  |
| 105 | salvo_v66 | v66 | data/v66/gunlook.json | 8 |  |  | 2026-12-14T15:05:50Z salvo_v66 ON in data (bind table empty = inert until a vehicle is bound); probe PASS, switch-off red FAIL; PLAY_SAFE line missing from bat; bind list decide Tue 15 Dec | ON now |
| 106 | seatshadow_v70 | v70 | data/v70/seatshadow.json | 2 | perf? | Default OFF here (main cb14c736 landed the flag false, below | 14:33Z seatshadow_v70 ON (data flip e99229ad, gauge PASS, red FAIL; PC frame row owed: Mammoth seated on/off) | ON now |
| 107 | shadowcut_v68 | v68 | data/v68/perf68.json | 8 | perf? |  | open |  |
| 108 | shadowgun_v66 | v66 | data/v66/shadowgun.json | 3 | perf? |  | shadowgun_v66: STAYS OFF (superseded by bfseats_v66 ON; never wired; retire proposed) | RETIRE (coord ruling 14:49Z; removal diff by claimer) |
| 109 | sightnative_v68 | v68 | data/v68/sightnative.json | 5 | perf? |  | open |  |
| 110 | simlod_v65 | v65 | data/v65/lod/lod.json | 8 | perf? |  | open |  |
| 111 | soldierstore_v66 | v66 | data/v66/cppsoldier.json | 5 |  |  | open |  |
| 112 | spawnsnap_v66 | v66 | data/v66/floorwalk.json | 3 |  |  | spawnsnap_v66 REMOVED-deadflag 2026-12-14T14:52Z (date -u): never read (code, data rows, loader call sites); flag + swreg entry removed; deadflag.py PASS, red (flag back) FAIL; diff sha 38e43388 (4 flags in one diff). | remove (list to Costa) |
| 113 | spawnstagger_v66 | v66 | data/v66/spawnhitch.json | 5 |  |  | 2026-12-14T15:30Z spawnstagger_v66 STAYS OFF: dead path while survival_v67 ON; removal proposal waits for Costa | Costa |
| 114 | splashup_v66 | v66 | data/v66/splashup.json | 4 |  |  | splashup_v66: STAYS OFF (superseded by splashup_v67 ON; retire proposed) | RETIRE (coord ruling 14:49Z; removal diff by claimer) |
| 115 | squadbrain_v66 | v66 | data/v66/brains.json | 4 |  |  | open |  |
| 116 | squaddecide_v66 | v66 | data/v66/brains.json | 4 |  |  | open |  |
| 117 | squadmind_v59 | v59 | data/v59/squadmind.json | 35 |  |  | open |  |
| 118 | strike_v69 | v69 | data/v69/strike.json | 12 |  |  | 14:39Z strike_v69 ON (data flip 983c021a; unit + in-game key/hold/credits PASS, reds FAIL; PLAY_SAFE off arm PASS; boot_world golden re-record owed on PC) | ON now |
| 119 | survadmit_v70 | v70 | data/v70/survadmit.json | 5 |  |  | survadmit_v70 HOLD-OFF 2026-12-14T14:45Z (date -u): by design +48 live Amalgam (peak 188 vs 140) = frame cost; deciding row = PC survival host to 15:30 ON vs off, fps p50/p99 + peak live, with tonight's AIBUDGET row; ON 15 Dec via | tonight |
| 120 | survnet_v68 | v68 | data/v68/survnet.json | 5 |  |  | survnet_v68 ON 2026-12-14T14:44Z (date -u): vehnet_v67 + survnet_v68 ON in data (inert without REACH_NET_V67; goldens 4 identical A/B); LAN pair from data alone 3/3 PASS, red (env off) 0/3 FAIL; PLAY_SAFE REACH_VEHNET_V67=off / RE | ON now |
| 121 | tacboard_v68 | v68 | data/v68/pt66.json | 10 |  |  | open |  |
| 122 | tacbox_v67 | v67 | data/v67/s4fix.json | 3 |  |  | 2026-12-14T15:12Z tacbox_v67 ON DONE cloud: unit gauge PASS 5.0 m vs red 303 m, golden dumps identical, PLAY_SAFE line | ON now |
| 123 | tacmapreal_v69 | v69 | data/v69/tacmapreal.json | 6 |  |  | tacmapreal_v69: OFF until the PC row in OFF_REASON.md (cloud can't render the splat) |  |
| 124 | tacpilot_v68 | v68 | data/v68/pt66.json | 4 |  |  | open |  |
| 125 | tracer_r2 | ? | data/j50/aircraft_fx.json | 3 |  |  | 2026-12-14T15:33Z tracer_r2 ON DONE cloud (data only; r3 already forced it): r3-off arm now round 2 (probe PASS), red FAIL, golden identical | ON now |
| 126 | tracers_v66 | v66 | data/v66/gunlook.json | 10 |  |  | 2026-12-14T15:05:50Z tracers_v66 ON in data (bind table empty = inert until a vehicle is bound); probe PASS, switch-off red FAIL; PLAY_SAFE line missing from bat; bind list decide Tue 15 Dec | ON now |
| 127 | trip_pace_v51 | v51 | data/movement/trip_v50.json | 6 |  |  | claimed (folder, no status yet) |  |
| 128 | turnhold_post_holders_v63 | v63 | data/v63/turnhold.json | 2 |  |  | open |  |
| 129 | units_skin_v66 | v66 | data/v66/skinfold.json | 3 |  |  | open |  |
| 130 | unpausecap_v66 | v66 | data/v66/spawnhitch.json | 6 | perf? |  | 2026-12-14T15:30Z unpausecap_v66 ON DONE cloud: SH-CAP PASS / nocap red FAIL; boot_world +1 Node (guard), others identical; PLAY_SAFE line | ON now |
| 131 | vehcard_v66 | v66 | data/v66/desert/desert.json | 4 |  |  | 14:32Z vehcard_v66: STAYS OFF: draw-merge experiment, PC DRAWMERGE_4 row Tue 15 Dec, ON or remove 16 Dec | Tue 15 Dec |
| 132 | vehfoot_v66 | v66 | data/v66/floorwalk.json | 7 |  |  | vehfoot_v66 REMOVED-deadflag 2026-12-14T14:52Z (date -u): never read (code, data rows, loader call sites); flag + swreg entry removed; deadflag.py PASS, red (flag back) FAIL; diff sha 38e43388 (4 flags in one diff). | remove (list to Costa) |
| 133 | vehlot_v66 | v66 | data/v66/desert/desert.json | 3 |  |  | 14:32Z vehlot_v66: STAYS OFF: draw-merge experiment, PC DRAWMERGE_4 row Tue 15 Dec, ON or remove 16 Dec | Tue 15 Dec |
| 134 | vehnet_v67 | v67 | data/v67/vehnet.json | 5 |  |  | vehnet_v67 ON 2026-12-14T14:44Z (date -u): vehnet_v67 + survnet_v68 ON in data (inert without REACH_NET_V67; goldens 4 identical A/B); LAN pair from data alone 3/3 PASS, red (env off) 0/3 FAIL; PLAY_SAFE REACH_VEHNET_V67=off / REA | ON now |
| 135 | vehparts_v66 | v66 | data/v66/desert/desert.json | 5 |  |  | 14:32Z vehparts_v66: STAYS OFF: draw-merge experiment, PC DRAWMERGE_4 row Tue 15 Dec, ON or remove 16 Dec | Tue 15 Dec |
| 136 | visrange_v68 | v68 | data/v68/perf68.json | 7 |  |  | open |  |
| 137 | walkerfeet_nomerge_v66 | v66 | data/v65/walker/switches.json | 2 | perf? |  | 2026-12-14T15:10Z walkerfeet_nomerge_v66 RETIRED to gauge control (Claude1 14:49Z): diff 5 files, gauge PASS/red FAIL, golden dumps identical | remove (list to Costa) |
| 138 | zkeep_v67 | v67 | data/v67/s4fix.json | 4 |  |  | zkeep_v67: STAYS OFF (inert under zkeep2_v67 ON; retire proposed) | RETIRE (coord ruling 14:49Z; removal diff by claimer) |

_Refreshed 15:33Z 14 Dec: ? 4, CLAIMED 3, OFF 31, OFF-NODATE 4, ON 43, REMOVE 24, open 29_
