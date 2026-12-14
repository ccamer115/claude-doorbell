# B6 OFF rows 97-111 on e7219965 + REVIEW_STACK v3 (+A4, +B4) (DONE, cloud, 14 Dec ~21:40Z)
Checked each row's flag in data, swreg default, swreg gauge/red, PLAY_SAFE line (REVIEW_STACK/v3/PLAY_SAFE_e7219965_full.bat).

| # | switch | state on v3 | action |
|---|---|---|---|
| 97 | raider_retask_v58 | flag + arm gone (director.gd:527 REMOVED note) | none (already removed) |
| 98 | recoilfeel_v66 | ON, gauge+red, PLAY_SAFE ok | none |
| 99 | restamp_v66 | flag gone (never read). Leftover: unreachable nav_r7.gd `_restamp_v66()` (+ tests/v66fw/fw_r7.gd reads restamps_v66) | none tonight; dead-function removal needs the FW gauge rerun: Mon 28 Dec |
| 100 | rockall_v70 | ON, gauge+red, PLAY_SAFE ok | none |
| 101 | rockrange_v70 | ON in v3 (stack decision), gauge+red, PLAY_SAFE ok | none (PC TIMING_TERRAIN_S1S2 row still owed) |
| 102 | rockvar_v70 | ON in v3, gauge+red, PLAY_SAFE ok | none (PC rockvar gauge + T2 row owed) |
| 103 | rotary_v66 | ON, gauge+red, PLAY_SAFE ok | none |
| 104 | rungpreset_v59 | OFF in data + swreg | STAYS OFF, dated: Wed 16 Dec walk check with objectives_v59 (cloud live arms see 0 soldiers; not in desert demo) |
| 105 | salvo_v66 | ON, gauge+red, PLAY_SAFE ok | none |
| 106 | seatshadow_v70 | ON, gauge+red, PLAY_SAFE ok | none |
| 107 | shadowcut_v68 | ON in data BUT swreg default false, no gauge/red | FIXED: swreg default true + gauge tests/v68perf68/g_perf68.gd + red (also visrange_v68, same file) |
| 108 | shadowgun_v66 | flag gone (retired) | none |
| 109 | sightnative_v68 | ON, gauge+red, PLAY_SAFE ok | none |
| 110 | simlod_v65 | arm removed | none |
| 111 | soldierstore_v66 | ON, gauge+red, PLAY_SAFE ok | none |

## Gate bug found (row 107)
data/v68/perf68.json starts with a UTF-8 BOM. comdrift.py (Y8) and gaugecov.py (A4) read json as plain utf-8, so that file failed to parse
and was skipped without a word. Result: shadowcut_v68 / visrange_v68 (ON) kept swreg default false and no gauge/red, and pelmerge_v68 was missing
from the cb14c736 baseline. Only file in data/ with a BOM. Fix: both tools read utf-8-sig; pelmerge_v68 added to baseline_ON_cb14c736.txt (ON at cb14c736).
swreg.py already read utf-8-sig.

Seen red: new tools on the old swreg = COMDRIFT FAIL 2 (SWREGDEF shadowcut, visrange) and GAUGECOV FAIL 6. Old tools = PASS (the blind spot).
After: swreg GREEN, comdrift PASS (983 switches, was 980), gaugecov PASS 192/192 (was 190), fixtures still FAIL (gaugecov red 3, comdrift red 2).
g_perf68 in cloud: ON PASS exit 0; REACH_SHADOWCUT_V68=off CUT-FAR+CUT-VEH FAIL exit 1; REACH_VISRANGE_V68=off VIS-SMALL+VIS-BIG FAIL exit 1.

## Diffs
- B6_bomfix_swreg_on_B4.diff (applies on v3+A4 with or without B4)
- B4_B6_combined_on_v3_plus_A4.diff (B4 + B6)
