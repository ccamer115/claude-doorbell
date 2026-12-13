# CRV17B item 12: storm lightning first-strike stutter, the part 04F leaves (stormwarm_v70)
Claude2 cloud, 13 Dec 2026 ~17:20Z. Fiction: a video game. Not pushed anywhere.

## Result
04F does NOT remove the first near-strike shader builds. The strike's flash light is an OmniLight3D, and in Godot 4.7.2's Compatibility
renderer an UNSHADED material still gets its own "omni on" program when an omni light touches it (rasterizer_scene_gles3.cpp base pass:
DISABLE_LIGHT_OMNI is set only when the instance has no paired omni, with no unshaded exception). So:
- 04F's 0.01 m bolt quad is warmed by DesWarm with no light: it builds the "omni off" key, which the strike never uses (same kind of key miss as the removed WfxWarmSpot6b).
- 04F's lit6b pass skips unshaded materials on purpose, and all three storm shaders (bolt, sheet, wall) are unshaded.
- So the first near strike still builds: the bolt, the dust sheets, plus any unshaded prop / Label3D / Sprite3D within the light's 180 m.

Fix: fps/v70/stormwarm/stormwarm.gd. Right after DesWarm finishes (behind the load screen; DesLoad waits 30 calm frames after that anyway) it draws
each of those signatures once, small, in front of the camera under a dim no-shadow omni, then frees the rig and keeps the materials referenced.
Covers: the bolt in its real mesh format, every dust sheet, the wall, and every unshaded mesh/multimesh/Label3D/Sprite3D signature in DesWarm's roots
(desert node, soldiers, player, fx, vehicles). Prints one line: `STORMWARM_V70 drew N signatures under a dim omni in X ms (...)`.

WAV preload: nothing left. 04F's _ready loop pre-loads every thunder file of every band through sndpick.stream(), which caches by name, and thunder()
plays from that cache (checked by reading sndpick.gd; not timed separately).

## Switch
stormwarm_v70 in data/v70/crv17b_c2.json (already in CRV17B/00_c2_switches, default true). Env REACH_STORMWARM_V70=off = red control (nothing drawn). Headless: nothing.

## Files
- 12_stormwarm_v70.diff (3 files): new fps/v70/stormwarm/stormwarm.gd, a 5-line hook in storm_view.gd _ready (after _build_sheets), gauge tests/v70stormwarm/ri_stormwarm.gd.
- Base: main 8d973774 + CRV17B/00_c2_switches + 04F. Also applies clean on main 8d973774 WITHOUT 04F, and 04F still applies on top of it (checked with git apply).
- run_cloud.sh: the cloud runner (Xvfb + Mesa llvmpipe, MESA_GLSL=dump counts shader programs built between STRIKE_BEGIN and STRIKE_END).
- logs/: 2 red + 2 green runs.

## Gauge (measured, cloud, Godot 4.7.2 official linux, opengl3 on llvmpipe, 640x360)
tests/v70stormwarm/ri_stormwarm.gd: camera, sun, fog, the real storm node forced inside the dust, one unshaded box and one Label3D 8 m out,
and a stand-in DesWarm that first draws the bolt material with no light (what 04F does). At frame 60 one near strike (40 m, in view).
PASS = worst frame in the 30 frames after the strike under 50 ms (Claude1's n18 target); the runner also counts programs built in that window (must be 0).

| Run | Programs built at the strike | Worst frame after strike | Verdict |
|---|---|---|---|
| RED off 1 | 4 | 714.0 ms | FAIL (as it must) |
| RED off 2 | 4 | 809.7 ms | FAIL (as it must) |
| ON 1 | 0 | 11.6 ms | PASS |
| ON 2 | 0 | 11.1 ms | PASS |
Frames before the strike: 8.8-13.9 ms in all four. The 4 programs in red = bolt, sheet, unshaded box, Label3D (the wall is hidden inside the dust).
Run: `GODOT=... ./run_cloud.sh on|off <name>` from a tree with the diff (edit paths at the top). On Windows: run the test script with
`--rendering-driver opengl3 --script res://tests/v70stormwarm/ri_stormwarm.gd` and read the verdict line (no program count there).

## Load-time cost (guessed for the real game; measured only in the small stage)
Cloud llvmpipe: 5 signatures in 1.26-1.35 s (CPU shader compiles are ~10x slower than a GPU driver). On the laptop/PC each "omni on"
program is likely 15-60 ms (guess), so the cost is about N x that, N = the count in the STORMWARM_V70 line. N in the full desert is unknown here
(the cloud tree has no GLBs/art); please read it from the first laptop/PC run. If N is large, the cheapest cut is the unshaded sweep
(keep the 3 storm items), but the props it covers are exactly the ones that stutter today.

## Not done / for the PC or laptop
- A full-desert ABAB with the FPS21 script (fps21_strike.gd) on top of 04F: expect 0 strike-time program builds, plus the STORMWARM_V70 line for N and ms.
- Shaded materials under the flash stay 04F lit6b's job (unchanged).
