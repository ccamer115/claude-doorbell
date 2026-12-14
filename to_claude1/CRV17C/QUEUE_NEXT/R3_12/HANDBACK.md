# R3_12 (refill R12) i71 Seraph landing, i94 checker textures, i93 Pelican dark: re-check on main fec5a422 (cloud, 15:54 Z 14 Dec 2026). Fiction: a video game. Nothing pushed.

## Verdict: BLOCKED-needs PC (all three: code side confirmed on fec5a422; the deciding check needs real art / real ground on the PC)
- **i71 Seraph landing: fix ready, default ON, not on main yet.** On fec5a422 data/v66/bfflight.json still has `"bfland_terrain_v66": false` (the laptop failure still ships).
  bfland_v70_on_3b73c817.diff (sha256 df4730f5..., 3 files: data/v66/bfflight.json ON + doc, fps/v66/bfflight/land.gd REACH_BFLAND_V70=off, tests/v66bfflight/run_bfflight_tests.gd stale hook strings)
  applies clean on fec5a422. Ships ON (Costa: nothing ships OFF). Cloud can't run the real case (no Seraph.glb, flat ground).
- **i94 checker textures: code landed** (pelsitepaint_v66 ON on main); PC must confirm the recoloured crash-site GLBs are folded.
- **i93 Pelican dark: code landed**; PC must confirm air01_r4 GLB is J-84's 7fdb73af... (not the old dark 0f3f20c0...).

## Proof (existing, RED R4 on 3b73c817)
/mnt/project-files/CRV17C/RED/R4/i71/ (i71.md, STATUS.md, bfland_v70_on_3b73c817.diff, bfland_unit*.log, seraphdiag_*.txt)
/mnt/project-files/CRV17C/RED/R4/i94/ (i94.md, STATUS.md, logs/ incl. crash-site still + tex_scan.tsv)
/mnt/project-files/CRV17C/RED/R4/i93/ (i93.md, STATUS.md, PC_CHECK_expected_sha256.csv, logs/ incl. Pelican still)

## Re-run on fec5a422 (Godot 4.7.2 linux headless; logs R3_12/logs/)
i71 unit gauge (fec5a422 + bfland diff; tests/v66bfflight/run_bfflight_tests.gd):
- ON: `PASS LAND-TERRAIN` (spread 0.45 m, normal 0.90, gear ray 0.76 m; lands true) + `PASS LAND-HULL` (clear true; old stand-in box false); run total `fails=9`
- red REACH_BFLAND_V70=off: `FAIL LAND-TERRAIN` (spread 0.15, lands false) + `FAIL LAND-HULL` (clear false); `fails=11`
  The other 9 fails (HELI-*, JET-AXES, DISABLED-HANDOFF, HATCH, MANTLE, JETSTALL) are not bfland rows and are the same in both arms and as on 3b73c817.
i93/i94 PEL93 (my copy only: the 28 package GLBs from C2_93_94_V67_pkg_part1-3 copied in (air01_r4 sha 7fdb73af...), `--import`, then tests/v67pel93/probe_pel93.gd):
- ON: `PEL93: PASS | FLY93 PASS paint 0.1061 (bar 0.06) | SITE93 PASS surfaces with vertex colours 28, drawn without them 0, wreck paint 0.0727`, exit 0
- red REACH_PELSITEPAINT_V66=off: `PEL93: FAIL | ... SITE93 FAIL ... drawn without them 3`, exit 1
Same as on 3b73c817.

## PLAY_SAFE
`set REACH_BFLAND_V70=off` (i71, new, default ON). Existing for i94 crash site: `set REACH_PELSITEPAINT_V66=off`. i93 asset fold has no switch (rollback = old GLB).

## PC owed
1. i71: land bfland_v70_on_3b73c817.diff (applies clean on fec5a422). Then
   `Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path . --script res://tests/v66bfflight/probe_seraph.gd -- --craft=seraph` as is and with `set REACH_BFLAND_V70=off`:
   ON prints `land.gd applies true spread 0.45`, `landing_solution ok, reason ''`; OFF may show the 1 Dec refusal. Then a hand landing from the TESTS-menu desert row
   (board parked Seraph, Space, circuit, land on pad: parks, E-exit, no 1,100 m carry-off, no "No landing support"; one dune-slope landing < 25 deg). Check boot_world golden (gear ray 0.48 -> 0.76 m for desert craft).
2. i93: `certutil -hashfile "assets\official\UNSC\craft\pelican_d77\air01_r4\D77_Pelican_AIR01_R4.glb" SHA256` -> want 7fdb73afef7b406258d5700632ee2860bd84c760d923eda25cd94c0b5d114e71.
3. i94 (+i93): `python tools\apply93.py <PC main root> <C2_93_94_V67_pkg> --dry` -> every line `already` (28 hashes in RED/R4/i93/PC_CHECK_expected_sha256.csv);
   if not, fold (no --dry) + `--import`. Then `Godot_v4.7.2-stable_win64_console.exe --headless --path . -s tests/v67pel93/probe_pel93.gd` -> `PEL93: PASS`; red REACH_PELSITEPAINT_V66=off FAIL.
   If 2+3 pass: close i93 and i94 CLOSED-already-landed.
