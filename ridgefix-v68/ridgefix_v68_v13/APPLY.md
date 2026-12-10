# RIDGEFIX_V68 v1.2 (10 Dec 2026, Costa's V68 play notes): ridge paths, old flat pads, fighter strip
Fiction: a video game. Switch: env `REACH_RIDGEFIX_V68=on` in the play bats (needs `REACH_DESERTRIM_V67=on`, already on). OFF = V68 byte for byte.

## What it changes (data only, plus one resolver line)
1. **Ridge paths (Spire side).** The Rim v4 ledge roads only ever faced Anvil (P1, P2 on the NW face; P3's runs SE). Two new 32 m ledge roads,
   traced with rim_layer_v4's own `trace()` + `carve()` (9 deg design grade, cut wall, spoil shoulder, runout onto the floor):
   P1 Spire side 1,161 m (max grade 9.7 deg, foot 686, 3595), P2 Spire side 1,454 m (max 8.0 deg, foot 2881, 1166; its head sits on
   the ridge's east lobe at 2280, 1610, 211 m). v1.2: P1 re-routed (v1 folded under itself), each foot graded into the ground (P2 ended on a 17 m lip).
2. **Old flat pads.** The rolling-hills layer was bilinear-upsampled from a coarse grid, so gentle ground is a quilt of dead-flat 30 m facets
   with creases (red patches in review/flatpads_before_after.png, worst between the ridge and Bunker Sierra9). Gaussian smoothing (16 m)
   on ground under 4-7 deg only, capped at +-1.5 m, kept clear of every POI pad, bridge, road, trail and the crash pad. POI pads and Anvil
   layout points move 0.00 m.
3. **Fighter strip.** 800 m x 60 m flat strip centred (250, -750), heading 202.5, height 59.0 m, 8 deg side blend, rocks kept 20 m clear.
4. Rocks/cover re-baked on the new ground (bake_nav, cover_plan, bake_nav), walk grids re-baked. Rocks are kept off the new roads and strip
   (rim_keepout.py + bake_nav.py read features.rim.ridgefix_v68).

Not in v1: the roads keep the cliff's rock texture (no gravel splat yet); the tac-map 2D preview png is left as V68 (a new png needs an import).

## Files
- tree/sim/v67/desertrim/rim.gd (path() reads data/v68/ridgefix/ first when the switch is on; base sha in BASE_SHAS.txt)
- tree/tools/desert/rim_keepout.py, bake_nav.py (read features.rim.ridgefix_v68), ref_nodes_rf.py
- tree/tests/v68ridgefix/test_dterr_rf.gd, drive_up_rf.gd
- tools/ridgefix.py, tools/finish_data.py (bake data/v68/ridgefix/ from data/v67/desertrim/)
- No .glb, no textures, no import needed. New data files are read with FileAccess (r16, bin, json).

## PC steps (V68_1 cut)
1. `python -I apply_ridgefix_v68.py "<V68_1 source>"` . It checks BASE_SHAS, copies tree/, bakes data/v68/ridgefix/ (about 4 min). Must end `RIDGEFIX-APPLY: PASS`.
   If it says base differs: stop and report (the bake assumes the V68 Rim v4 ground).
2. Add `set "REACH_RIDGEFIX_V68=on"` next to `REACH_DESERTRIM_V67=on` in PLAY.bat / MENU.bat / PLAY_BASE.bat.
3. Export/pack as usual: data/v68/ridgefix/*.r16 *.bin *.json must be in the pack (export filter must include *.r16, *.bin like data/v67/desertrim).
4. Gates (headless, REACH_DESERTRIM_V67=on, REACH_RIDGEFIX_V68=on):
   - `--script res://tests/v68ridgefix/test_dterr_rf.gd` : DTERR-DECODE, DTERR-COLL, DTERR-PICK all PASS
   - `--script res://tests/v67s4_rim/test_desnav_rim.gd` : DESNAV-REACH (0 of 76 bad), GASH, REFUSE, SAME, OBST PASS
   - `--fixed-fps 60 --script res://tests/v68ridgefix/drive_up_rf.gd -- --secs=420` (REACH_SURVIVAL_V67=off). Cloud v1.2: both AI Warthogs
     drive their road to the head on the top (P1 9.7 m from it at 190.7 m, P2 9.2 m at 211.0 m); P2's Scorpion is on the top (226 m) but
     wandered 748 m; P1's Scorpion was half way up (101 m) when time ran out. So RIMRP-TOP reads 1 of 4 low: slow tank, not a blocked road.
     Red (REACH_RIDGEFIX_V68=off): RIMRP-TOP FAIL 4/4 as wanted. Logs: /mnt/project-files/ridgefix-v68/results/v12_gates/.
   - apply prints RFROAD-ALL: PASS (both roads 20 m+ clear end to end, no step over 14 deg)
   - frame time: the usual MENU walk / perf_game hold vs V68 (data only change; rock count 27.7k as before within a few %)
