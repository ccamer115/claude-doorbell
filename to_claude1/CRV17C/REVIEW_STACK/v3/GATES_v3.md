# REVIEW_STACK v3 gates on e7219965 + v3. Fiction: a video game.
Diff: REVIEW_STACK_v3_on_e7219965.diff, sha256 d00250ba2136b66895a304c57db4d8c29dee077db7c4bc115a982d0e9a54a986. 251 files, +3885/-1332. `git apply --check` is clean on plain e7219965.
Bat: PLAY_SAFE_e7219965_full.bat. Cloud rig (stand-in art). Run 21:05Z 14 Dec.

| gate | result |
|---|---|
| swreg | GREEN |
| playsafe | GREEN, 207 switches, 0 missing |
| dupkeys | GREEN |
| exledger | GREEN, 509 |
| batenv | GREEN |
| rmflag | PASS |
| growscan | GREEN |
| u5scan | GREEN, 0 (with X2 splits) |
| deadcode | PASS |
| sound (v70_sound_approved) | PASS, 66 approved / 3 ruling-B / 0 unapproved |
| hdr (T6) | GREEN, 0/180 stale |
| swdoc (T7) | GREEN |
| testskip (W8) | PASS, 0 rows, 2283 files |
| comdrift (Y8) | PASS, 0 rows |
| import | 0 script errors |
| covmap | GREEN, 213 switches, 0 red |
| warnscan | GREEN, 0 new (after the rockvar gauge int-stride fix) |

## Golden: e7219965 vs e7219965 + v3, same rig
6/6 SAME: boot_world, damage_table, flight_tape, hit_table, soldier_trace, wave_schedule. In the cloud, rockvar ON does not move boot_world.
The PC re-blesses nothing for v3 (the boot_world re-bless for survpool6 is from v2).

## Own gauges (ON PASS / red FAIL)
- fold batch 4 reds: 7/7 fail
- netred2: GREEN, 5 reds fail
- rockpal: PASS / off FAIL
- capaim (W10): PASS / off FAIL
- spawnslide snap: 7/7 PASS / off FAIL (W1, W6)
- netauth2: 12/12 (in e7219965)
- X2 rockvar, X8 seatcap and nativestamp: owner runs (QUEUE_NEXT/X2_ROCKVAR, X8)
- The rockvar gauge rerun after the int-stride edit timed out under CPU load. The edit gives the same stride for non-negative sizes.

## PC steps
Apply the diff on e7219965. Copy PLAY_SAFE_e7219965_full.bat. Rerun `swdoc.py write` only if the bat changes.
