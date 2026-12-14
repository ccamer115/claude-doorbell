cis_deck_explosions_cis03 | ALREADY ON in play, no change | 2026-12-14T15:18:33Z
- Live value: data/fx/cis03_switches_v52.json flags = true. client/render/cis03/loader.gd:45-46 reads env > this switches file > the plan's own flags, so the switches file wins.
- The two "false" the scan saw are records, not live: data/fx/cis_death_kits_cis03.json:5 is the frozen CIS-03 archive (sha-proofed; dupkeys group flags.cis_deck_explosions_cis03 already marks it as a layer, "over" the switches file), and cis03_switches_v52.json "v51" block is the V51 rollback set used by force_v51().
- PLAY_SAFE: REACH_CIS_DECK_EXPLOSIONS_CIS03=off (loader line 7). Suggest the OFF scan skip the archive file and the "v51" block.

2026-12-14T19:36Z V3B (cdd5b0f4): ALREADY ON in play (no change)
