# desert_v66 -> ON in data (14:32Z 14 Dec, date -u, cloud). Game unchanged.
- The only flag reader is fps/v66/desert/desert_map.gd:37 (the Tests-page desert map scene), and its Tests row already sets REACH_DESERT_V66=on. The game's desert is desertgame_v66 (ON). game.desert_v66 in other files is a node property, not this flag.
- Diff DESERT4_ON_on_main_fec5a422.diff (sha256 d7b0a51c; data/v66/desert/desert.json only, 4 flags: desert_v66, desnav_v66, deswalk_v66, desfarcache_v66). Goldens (cloud, main fec5a422 + J-42): boot_world and wave_schedule byte-identical ON vs before.
- Red: REACH_DESERT_V66=off brings back the 'desert map is switched off' banner on the Tests scene.
- PC row: none needed.

## PLAY_SAFE check (14:54Z 14 Dec, date -u; asked by the 6f bat check)
- I ran the desert under the full PLAY_SAFE_fec5a422_full.bat (415 env lines) plus REACH_DESERT_V66/DESNAV_V66/DESWALK_V66=off: it loads and plays (90 s, 16 soldiers, fps 127 on the cloud CPU).
- boot_world with only those three off is byte-identical to ON. demo_desert.gd:28-29 forces DESNAV/DESWALK on at runtime, and desert_v66 only gates the Tests map scene.
- The off lines do nothing, so they are DROPPED from PLAY_SAFE: these three are not kill switches for the game.
