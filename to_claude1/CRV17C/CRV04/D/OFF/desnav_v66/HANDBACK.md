# desnav_v66 -> ON in data (14:32Z 14 Dec, date -u, cloud). No change in the game.
- The desert game already forces it ON: fps/v66/desert/demo_desert.gd:28 sets REACH_DESNAV_V66=on, and desert_map.gd:35 does the same. So data OFF only misled the backlog scan. Elsewhere the hook needs a node in group desert_map_v66, so the hangar/space scenes are unchanged.
- Diff DESERT4_ON_on_main_fec5a422.diff (sha256 d7b0a51c; data/v66/desert/desert.json only, 4 flags: desert_v66, desnav_v66, deswalk_v66, desfarcache_v66). Goldens (cloud, main fec5a422 + J-42): boot_world and wave_schedule byte-identical ON vs before.
- Gauges: the DESNAV-SAME / DESNAV-FRESH rows (existing) are unchanged.
- Red: PLAY_SAFE env off is overridden by demo_desert.gd's force. That is intended: the desert can't walk without it. The PLAY_SAFE line is documentation only.
- PC row: none needed (no behaviour change).

## PLAY_SAFE check (14:54Z 14 Dec, date -u; asked by the 6f bat check)
- I ran the desert under the full PLAY_SAFE_fec5a422_full.bat (415 env lines) plus REACH_DESERT_V66/DESNAV_V66/DESWALK_V66=off: it loads and plays (90 s, 16 soldiers, fps 127 on the cloud CPU).
- boot_world with only those three off is byte-identical to ON. demo_desert.gd:28-29 forces DESNAV/DESWALK on at runtime, and desert_v66 only gates the Tests map scene.
- The off lines do nothing, so they are DROPPED from PLAY_SAFE: these three are not kill switches for the game.
