# deswalk_v66 -> ON in data (14:32Z 14 Dec, date -u, cloud). No change in the game.
- Same as desnav_v66: demo_desert.gd:29 forces REACH_DESWALK_V66=on in the desert game. It only acts for soldiers whose nav is the desert's.
- Diff DESERT4_ON_on_main_fec5a422.diff (sha256 d7b0a51c; data/v66/desert/desert.json only, 4 flags: desert_v66, desnav_v66, deswalk_v66, desfarcache_v66). Goldens (cloud, main fec5a422 + J-42): boot_world and wave_schedule byte-identical ON vs before.
- PC row: none needed.
