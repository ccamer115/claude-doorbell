# CRV17C M7 check (Claude1 ask 18:35Z): do rock bodies match the drawn rock?
Cloud, Godot 4.7.2, tree = 8d973774 + main 895bbfae + v3 + M7 diff. All numbers measured.

## Answers
1. **Same shape, scale and tilt: YES (code and gauge).** `_rock_bodies` uses `RockVaryV70.body_xform(r)` (same yaw, tilt, sink as the draw) and `RockVaryV70.fit_shape(r, …)` (rockfit height field scaled by the same h/y; box sized by h,y,h). Gauge: the worst collision above the drawn rock is 0.009 m and the worst drawn rock above its collision is 0.193 m (table boulder; ratio snap 0.02 + tilt). Limit 0.30 m. 18 of the 54 rocks tested were drawn scaled or tilted. M7 does NOT bring back the V68_2 invisible-rock fault.
2. **Gauge + red:** `tests/v70rockvary/rockvary_fit_gauge.gd` (method from tests/v68rockfit/rockfit_gauge.gd: lay the drawn trimesh on its own layer, ray every 0.25 m, compare to the body).
   - OFF arm (env REACH_ROCKVARY_V70=off): PASS, 0.000 / 0.000 m.
   - ON arm: PASS, 0.009 / 0.193 m (fit_on.txt).
   - RED `FIT_ARM=red_unitbody` (rocks drawn varied, bodies built from the old unit-scale shape): **FAIL** shelf 2.733 m, miss 2.091 m, exit 1 (fit_red_unitbody.txt).
   - Also patched `tests/v68rockfit/rockfit_gauge.gd` (2 lines) so it lays the drawn rock with RockVaryV70.xform when M7 is ON; without it the PC rockfit gauge would falsely FAIL with M7 on.
3. **L4 follow-up: undrawn boulders still get bodies. YES, a second source of invisible bumps. It is pre-existing and the same in all three arms, so M7 does not cause it.** (200 player spots, Rim ON):
   - Bodies built: 20,710. Of these, 7,123 (34.4 %) belong to rocks that are NOT drawn; 2,384 of those are in the 850-950 m flicker band.
   - Undrawn bodies within 50 m of the player: 344. Undrawn bodies under 2 m tall: 1,896.
   - Spots with at least one invisible body: 86 of 200 (43 %).
   - Other direction: drawn rocks within 300 m: 11,203, of which 0 have no body. Drawn rocks 300-900 m with no body: 54,703. Bodies exist only within 300 m of the player, so only AI vehicles far from the player could meet these.
   - Cause: rocks are drawn per 2 km cell (L4 rockcell, 900 m cell-centre range), but bodies are chosen per rock within 300 m. Fix idea (not done): build bodies only for rocks whose cell batch is drawn, or apply L4's fix (a). This needs its own switch + red.

## Cloud method notes
- A full desert boot needs PC art (.so, vehicles, far_16m). The gauge builds the real desert_game_node and calls `_rocks()` and `_rock_bodies()` directly.
- The rock GLBs are not in the tracked zip. Cloud stand-ins were generated from rockfit_hf.json (`mk_rock_standins_cloud_only.gd`, NOT for delivery), split along HeightMapShape3D's own diagonal [[0,3,1],[1,3,2]], so the OFF arm reads 0.000. On the PC, run with the real meshes. The OFF arm will then show the real drawn-vs-rockfit gap (V68 numbers).
- Headless reads MultiMesh transforms back as identity, so use a real renderer: `VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a godot --rendering-driver vulkan --resolution 320x240 -s res://tests/v70rockvary/rockvary_fit_gauge.gd`. On the PC, a normal windowed run is enough.
- Env: FIT_ARM=on|off|red_unitbody, FIT_PER (6), FIT_SPOTS (200).

## Files
- `M7_ADD1_fitgauge_on_M7.diff`: apply after the M7 diff (new gauge + 2-line rockfit_gauge patch). Overlay copies in files/tests/.
- fit_on.txt, fit_off.txt, fit_red_unitbody.txt.

## Follow-up (coordinator 18:44Z): the both-ways check on M7 + N2 rockfade
Tree = M7 tree + `N2_rockfade_v70_MONDAY_on_v3_main895.diff`. A 3-way merge (git merge-file against the v3 base) gives the same file as `patch -p1`, with no conflict. Same gauge, same 200 spots, same seed.
| row | M7 only (N2 off) | M7 + N2 |
|---|---|---|
| bodies built | 20,710 | 20,710 |
| bodies for rocks NOT drawn | 7,123 (34.4 %) | **0 (0 %)** |
| of them in the 850-950 m band | 2,384 | **0** |
| undrawn bodies within 50 m of the player | 344 | **0** |
| spots with >= 1 invisible body | 86 / 200 (43 %) | **0 / 200** |
| drawn rocks within 300 m | 11,203 | 20,710 |
| drawn rocks within 300 m with no body | 0 | 0 |
| drawn rocks 300-900 m with no body | 54,703 | 125,531 (by design: bodies stop at 300 m) |
| FIT rows (shape match) | PASS 0.009 / 0.193 m | PASS 0.009 / 0.193 m (red unit-body still FAILS 2.733 / 2.091 m) |
Verdict: with N2 on, the "bodies for undrawn rocks" source is **gone** in both directions within the player's 300 m body range. The 300-900 m rows count only rocks that the gauge sees as drawn but that have no body, which only an AI vehicle far from the player could meet. The count rises because N2 now draws them (before N2 they were popped out), and this is not new invisible collision.
Limit: the gauge models Godot's range rule (box centre vs end ± margin). It does not model the fade alpha. With N2 every rock within 900 m sits fully inside its range end, so no body is under a faded rock.
Logs: fit_M7N2_on.txt, fit_M7N2_red_unitbody.txt, fit_M7N2_fadeoff.txt (REACH_ROCKFADE_V70=off reproduces the M7-only numbers).
