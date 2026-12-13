# CRV17C Z1: posts_r7.gd:24 SCRIPT ERRORs on v3+main+N1b (diagnosis + one-line fix)

Claude2 cloud, 13 Dec 2026 ~20:00Z. Tree: 8d973774 + main 895bbfae + v3 (61f92b37) + N1b. The fix also applies clean on plain v3.

## Diagnosis
- **Line:** fps/v61/r7/posts_r7.gd:24, in `_on_r7_floor()`:
  `if hb != null and not ((hb as MeshInstance3D).global_transform * (hb as MeshInstance3D).mesh.get_aabb()).has_point(p):`
  Error: `SCRIPT ERROR: Cannot call method 'get_aabb' on a null value. at: _on_r7_floor (res://fps/v61/r7/posts_r7.gd:24)`, called from `place` (:39). Reproduced in the cloud with the same text.
- **Cause:** v3's CRV17B item 13 **crv13_hangarstrip** (fps/v70/crv/hangarstrip13.gd, default ON in data/v70/crv17.json, called from desert_game_node.gd:319 right after `_hide_ship`).
  - It sets `mesh = null` on every MeshInstance3D of the hidden Spirit hangar, and that includes the r7 ship's `Hull/outer_hull`.
  - The r7 ship is still registered as `R7.scene()`, so posts_r7's floor test reads outer_hull's mesh, which is now null.
  - v3 does not edit posts_r7.gd; it adds the strip that leaves the null behind.
- **Trigger:** every soldier spawn in the desert game that goes through `PostsR7V61.place()`:
  - fps/merge02/director.gd:281, the director's spawns;
  - fps/v64/fallfix/deck_snap.gd:31/33;
  - only at a spot with y between -2 and 125 m, which covers almost all desert ground.
  - The PC's 12 errors are about 12 spawns.
- **Why only the PC's run shows it:**
  - Under -s/--script (gauges, goldens, the cloud K2 smoke) the strip does nothing unless REACH_CRV13_HANGARSTRIP=on.
  - PLAY_SAFE*.bat sets REACH_CRV13_HANGARSTRIP=off.
  - So only a real PLAY.bat run (the strip ON from data) hits it.
- **Effect on the player:** none in play. After the error, `_on_r7_floor` returns false. `place()` then returns the asked spot, because `demo_desert.active` is true, so every soldier still spawns where it was asked to (the gauge checks this: `place_same=true`). The cost is one SCRIPT ERROR line plus a stack trace in the log per spawn, and a small print cost at spawn time.
- **Base:** not present in 8d973774, main 895bbfae or main be98dcaf. None of them has hangarstrip13; the be98 diff touches only n18, storm_view and wfxwarm. So outer_hull's mesh is never null there. The error exists only with v3, and v3+main+N1b inherits it.

## Fix (one line, no switch)
posts_r7.gd:24 now reads: a hull whose mesh has been released is "not r7's floor":
`if hb != null and ((hb as MeshInstance3D).mesh == null or not (...).has_point(p)):`
- With the strip ON, the result is the same as today (false, and the spot is unchanged), just without the error.
- With the strip OFF, or anywhere outside the desert, nothing changes: the mesh is present and the old test runs as before.
- No switch is needed: the fixed line does exactly what the old line did whenever the hull mesh exists.

## Gauge + red
tests/v70z1/z1_posthull_gauge.gd + run_z1.sh:
- builds a stand-in r7 ship (Hull/outer_hull with a box mesh) and registers it with R7;
- lowers it 6 km as _hide_ship does, sets the desert active, and runs the REAL hangarstrip13.strip() with the env forced on;
- calls `_on_r7_floor` and `place()` on a desert spot.
- PASS = stripped, floor false, spot unchanged, and 0 SCRIPT ERROR lines from posts_r7.gd.

| Run | Result |
|---|---|
| Fixed | `Z1 RESULT PASS (posts_r7 errors=0)` |
| Red: unpatched posts_r7.gd | `Z1 RESULT FAIL (posts_r7 errors=2)`, the same error text as the PC |

## PC check
Apply z1_posthull_fix_on_v3_main_N1b.diff and re-run the stack smoke with PLAY.bat (strip ON). Expect 0 `posts_r7.gd` SCRIPT ERRORs, with the same spawn count and spots.

## Files
z1_posthull_fix_on_v3_main_N1b.diff (3 files: posts_r7.gd one line, the gauge, the runner), cloud_logs/gauge_fixed.txt, cloud_logs/red_unpatched.txt, SHA256.txt.
