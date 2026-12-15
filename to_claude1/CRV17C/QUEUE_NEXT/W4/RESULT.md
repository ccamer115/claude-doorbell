# W4 (refill 32, n47 Air Pad: ~0.25 m sink near an inner ring, stuck, odd squares): ALREADY FIXED on v7d. Reproduced as fixed; PC look row owed (15 Dec ~09:20Z, Claude2 cloud)

No new code. padseam_v70 (MON_5, 14 Dec) is the fix. It is ON in data on PC main 40c89b29 and on v7d, and PLAY_SAFE has `REACH_PADSEAM_V70=off`.

## What was checked (tree /root/w/w4 = 40c89b29 + REVIEW_STACK_v7d_on_40c89b29.diff, commit ef860366)
- Code and data on v7d are the same as the MON_5 delivery: padseam_rows.json is JSON-equal, and mon5.gd differs only in the generated header and one comment line.
- Hooks are live:
  - anvil_layout.gd:139 pad_art (art lift for the squares) and :148 add_pad (seam fill + walk-only slopes).
  - The game loads unsc_fb_air_pad_R3b.glb, the name both hooks check.
  - The infantry mask includes layer 512 (controller.gd:36/83), so the walk-only slopes are walked on.
- Walk gauge tests/v70mon5/padwalk.gd: the game's own infantry body walks 58 lines over the pad's real collision rows (anvil_collision_art.json) + add_pad.
  - ON: **PASS**, 0 lip snags, 0 sunk, 24 wall stops (real parts). Exit 0.
  - Red (REACH_PADSEAM_V70=off): **FAIL**, 57 of 58 legs stuck on ring lips. Exit 1.
  - Logs: walk_on.txt.gz, walk_off.txt.gz.
- Not run in the cloud: padaudit.gd and padzfight.gd. Both need the drawn Air Pad art (unsc_fb_air_pad_R3b_V2.glb), which isn't in any cloud zip (only .import files). padaudit hangs after a null instantiate without it. Note for the gauge owner: it should exit 3 when the glb is missing.

## PC row owed (W4-PC, look and feel; ~5 min)
1. In the PC tree: `godot --headless --script res://tests/v70mon5/padaudit.gd` (expect "PADAUDIT holes ...: 0" and PASS) and `padzfight.gd` (expect 0). Then each again with `REACH_PADSEAM_V70=off` (expect FAIL / 1,103).
2. Survival, on foot: walk across the inner rings (18.98 / 19.09 / 19.20 m) and the apron's outer edge, with the PLAY bat, then the PLAY_SAFE bat. Expect no 0.25 m drop or snag on the play bat.
3. Look at the apron edges from 20-70 m for flickering squares. The squares = z-fight was a guess from geometry (MON_5 README). If they remain with padseam on, film or screenshot them and the art owner raises pad_lift_m (data/v70/mon5.json values).
- If Costa's n47 note came from a build before 14 Dec (pre-MON_5), it is likely closed. Worth asking which build he was in.
