# buy_01 (buy-menu lane, 13 Dec 2026 ~15:45Z): the U menu shows and spawns old vehicles. Fiction: a video game.
Costa asked 13 Dec 14:51Z (thread "Update vehicles in the buy menu"); coordinator added 14:56Z: every vehicle he tests must be buyable in U (Moth included).
Aim: Check B cut (2:15 pm ET). NO Godot during Costa's play windows 10:30-11:00, 2:45-3:15, 6:00-6:40 pm ET. Watchdog 900 s on every run (HUNG past it, move on).

## Diagnosis (read from main ed0cec89, cloud)
- Coyote (Warthog card) builds factory_rover = the retired kit car rover.glb. Jackrabbit (Mongoose card) builds the n07_b9 mongoose row (the N21 package mongoose_r5 joins as a new row, never replaces it).
- Antelope + Coywolf/Lobo/Dingo (reqvar cards) build the old WarthogVar models because vehu `requisition_v65` is OFF (its hook would build the live N21 packages).
- Bull, Flea, Bombardier already SPAWN the new packages (scorpion R5, ghost_r3, wraith R5c) but their pictures were rendered 10 Nov from the old n07 models.
- Trebuchet: `ffx02_trebuchet_e2_v66` is OFF in data and in every G16 bat, so the game flies the old Vulture scene. The picture studio (factory_air) also loads the old scene.
- No new .gdextension. No patcher. 5 files.

## 1. Apply (integration repo Experiments\x_rebuild_2026-12-12\source, branch lane/buy from main)
GUARD: sha256 of the tree's files before copying must be (LF; if only CRLF differs say so and carry on; vehu/switches.json is CRLF in the tree and stays CRLF):
- data/v58/req.json                c330ab1d207451678b698a8c5a5dbda907e20534fdbae376d17f1c370f91ebf2
- data/v65/vehu/switches.json      1cb7eb9a1a4c32f04d5907717fc9aa7d2c7524325ed792862a3cdb550aa94ce6
- data/v66/ffx02/ffx02.json        6b62da21db78b312365906a65482f36800fc59097c17bf89ee40cff800221cd4
- fps/v67/survpad/factory_air.gd   66e0683bb028a3f3bc33380d54c2893be5eba920114e5896628d63069806d64e
- tests/v67s4g/probe_s4g_pads.gd   96c56f97df8fa3077e987a03e987dc15b086de7aedfa2eb5da02bd4e5d408330
Any other difference: STOP, write the RESULT with both shas.
Copy plans\aaa\requests\buy_01_files\* over the tree (shas after: buy_01_sha256.txt). Commit on lane/buy. `--check-only` factory_air.gd and probe_s4g_pads.gd: no errors.

What changes:
- req.json: new cards `coyote` (factory_veh, vehicle warthog_lrv) and `jackrabbit` (factory_veh, vehicle mongoose_r5) under flag `buynew_v70` (default ON); old `warthog` and `mongoose` cards under `buyold_v70` (OFF in req.json flags). Same prices and pad classes.
- vehu switches: requisition_v65 true (Antelope, Coywolf, Lobo, Dingo build the N21 R3/R5 packages).
- ffx02.json: ffx02_trebuchet_e2_v66 true (Trebuchet E2, merged path, approved 6 Dec; Claude 2's TRB_E2_FOLD gates were green on the laptop 7 Dec).
- factory_air.gd: the picture studio uses the FFX02 model swap when one is on.
- probe_s4g_pads.gd: one extra print per buy, `S4GPADS model <id>: <model file>`.

## 2. Before pictures (do this BEFORE step 4 overwrites them)
Copy every fps\assets\req\*.png that exists (plain copies, they are hardlinked) to plans\aaa\requests\buy_01_out\before\.

## 3. LOGIC (any time outside play windows, not timed)
a. S4GPADS probe on lane/buy with the G16 PLAY.bat env: `--fixed-fps 60 --audio-driver Dummy -s res://tests/v67s4g/probe_s4g_pads.gd`. Report every row, every `S4GPADS buy` line and every `S4GPADS model` line in the RESULT. Want: coyote -> .../warthog_lrv/M12_LRV_Warthog_R3.glb, jackrabbit -> .../mongoose_r5/M274_Mongoose_R5.glb, gungoose -> .../gungoose_r5/..., warthog_gauss/rocket/troop -> .../warthog_*/..._R3.glb, scorpion -> Scorpion_R5.glb, ghost -> KaroetbaGhost_R3.glb, wraith -> Wraith_R5c.glb, vulture -> trebuchet_e2 scene. MOTH = row `banshee`: Costa says he cannot get it from U. Report its buy line and reason exactly (listed? refused "Only one"? no parked banshee in game.aircraft?). Do not fix it; report.
b. Same probe on main (no copy) as the control, so the before/after model lines sit side by side.
c. Red: lane/buy with REACH_BUYNEW_V70=off REACH_BUYOLD_V70=on REACH_REQUISITION_V65=off REACH_FFX02_TREBUCHET_E2_V66=off must give main's model lines back (PLAY_SAFE identity).
d. The gauges the vehu switch doc names for requisition_v65 (V64 REQVAR, MONGOOSE, CREWYIELD; find them under tests/ by those names) with requisition_v65 on: PASS each, SCRIPT ERROR 0.
e. Golden `check --jobs 2` on lane/buy. E2 ON changes the parked Trebuchet, so boot_world may move. If it is red, list the exact diffs and do NOT re-record (Costa types the OK; I will ask him).

## 4. PICTURES (windowed, outside play windows; the game's own tool)
On lane/buy, G16 PLAY.bat env (survival + S4g on, so every card is in the catalogue):
`godot --path . --windowed --resolution 640x400 --position 2100,700 --script res://tools/v58/req_pictures.gd` (all rows, no --only), then `--import`.
Copy the new fps\assets\req\*.png + req_pictures_stamp.json to plans\aaa\requests\buy_01_out\after\. List any row the tool missed and why. Commit the PNGs + stamp + .import files on lane/buy.

## 5. TIMING (quiet PC only; check load, Astra and OneDrive first, else CONTENDED and skip)
TRB-E2-FRAME: desert survival, buy the Trebuchet, hover it in view 30 s; E2 on vs REACH_FFX02_TREBUCHET_E2_V66=off. Median + p95 + draw calls. Bar: p95 no worse than off by 0.3 ms. Skip if no quiet slot before the cut and say so.

## 6. Landing
If 1, 3a, 3c, 3d are green and 3e is green (or red only from E2 and parked until Costa OKs): tag lane-buy-1 and land on main for Check B with the usual guard.
PLAY_SAFE.bat at the next cut gets: REACH_BUYNEW_V70=off, REACH_BUYOLD_V70=on, REACH_REQUISITION_V65=off, REACH_FFX02_TREBUCHET_E2_V66=off. PLAY.bat needs no new line.
If 3e is red from E2 only: land WITHOUT the ffx02.json change (keep main's file) and say so; E2 waits for Costa's OK.
Write buy_01_RESULT.md (verdict per step, the model lines, the Moth finding, anything that looked wrong in the pictures).
