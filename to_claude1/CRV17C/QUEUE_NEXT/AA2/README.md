# AA2 cold-load sweep (refill 35, 15 Dec ~10:50Z, cloud, v7e). Result: no new preload to ship from the cloud. A sweep tool and a PC row are ready.

## Findings
1. **Only one tracked scene is over 2 MB:** assets/v68/pelmerge/pelican77_skin.tscn (12.1 MB text, S5's 1.03 s parse).
   - Every other craft, weapon and FX scene in git is a small wrapper (under 1 KB) around a .glb.
   - The .glb art is not in the cloud tree (0 of 0 tracked; PC/laptop only), so real model and texture load times can only be measured on the PC.
   - The other big files are data bakes (floor_kerel.json 29.7 MB, props.json ~5 MB x3, floor_r7 4.9 MB). They are read at boot or map load, not on first use in the fight.
2. **The first-use paths that matter are already warmed behind the desert load screen, by four existing stages:**

   | stage | what it covers |
   |---|---|
   | preload_v66 | preload_seen events (the first shot, explosion, spawn and menu exit) |
   | killwarm_v70 (W9) | the first ship kill |
   | wfxwarm_v66 | every bound WFX-01 vehicle-gun package, loaded, fired silently and held |
   | firstshot_v67 | every craft, vehicle and package model held, plus B8 carriers and sounds. This includes the Pelican's merged scene, which is how a windowed joiner avoids S5's spike |

3. **Cloud sweep** (tests/v70coldload/cold_sweep.gd, headless, after pumping preload and firstshot): 2,468 paths are named in code and data.
   - 67 are cached after the stages; 53 still load cold, and 10 of those take over 20 ms. None of the 10 is a real demo hitch:
   - **6 legacy scenes not loaded by the desert survival:** client/app.tscn 424-466 ms, client/bench 177, fps/board 159-187, fps/builder 114-129, fps/v58/split 50-59, fps/v58/ground_v58 42-46.
   - **4 WFX-01 packages** (grizzly_cannons 207, scorpion_cannon 167-175, seraph_pod_cannons 34, banshee_fuel_rod 30 ms): a **cloud artifact**. wfxwarm only warms packages of vehicles whose model has muzzle nodes, and the cloud has no vehicle glb, so it warmed none. On the PC, wfxwarm loads and holds them during the opening menu (its own gauge and the 27-29 Nov rows).
   - So a coldwarm_v70 list built from cloud data would preload nothing real, and I did not build one (no switch without a measured cause, Rule 5 / 12).

## Delivered (tests only, no game code)
- AA2_coldsweep_tests_on_v7e.diff (sha 03cb79d8, 2 new files, applies on v7e):
  - **tests/v70coldload/cold_sweep.gd:** boots survival.
    - Windowed: it waits for the real load screen to lift (DesLoadV66 gone and firstshot done).
    - Headless: it pumps preload + firstshot.
    - Then it times every still-cold resource path. It prints COLD <ms> <bytes> <path> (over 20 ms or 2 MB), a COLDSWEEP summary, and a TSV (--out).
  - **tests/v70coldload/PC_ROW_COLD.bat:** batlint GREEN, CRLF.
- **Red control** (--nowarm, the stages skipped): cached after boot goes 67 -> 65 and cold loads 53 -> 55, so the sweep sees what the stages warm. In headless the stages warm mostly scripts (.gd), which the sweep does not list; that is why the gap is small. The PC gap is larger (wfxwarm + models).
- Cloud outputs: cloud/cold_sweep_cloud.tsv, cloud/run_cloud.txt, cloud/run_cloud_red_nowarm.txt.

## PC row C-COLD (quiet PC, windowed, real art, v7e)
- `set GODOT=...` then `tests\v70coldload\PC_ROW_COLD.bat`, then the red: `tests\v70coldload\PC_ROW_COLD.bat red`.
- Read logs\COLD_ROW\SUMMARY.txt.
- **What to do with it:** any COLD line for a craft, vehicle, weapon or FX path (not client\ or the legacy fps\board / builder / split / ground_v58) is a real first-use hitch.
  - Send the list back. It becomes data/v70/coldwarm.json, a preload list in the killwarm pattern: switch coldwarm_v70 ON, PLAY_SAFE line, gauge = this sweep showing those paths cached, red = the switch off.
  - Built the same day the list arrives (about 1 h).
- Expected: few or none, because of the four existing stages. pelican77 should NOT show (firstshot holds it).
