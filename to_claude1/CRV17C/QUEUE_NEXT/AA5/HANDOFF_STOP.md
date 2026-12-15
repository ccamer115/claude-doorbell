# AA5 HANDOFF_STOP (hard stop 98 %, 15 Dec 11:20Z). Claude2 cloud, thread "Clear red items". Fiction: a video game.

**State: PARTIAL, nothing landed, no switch shipped, no game file changed in any delivered diff.** Not demo-critical by itself (the demo draws
are already under the cap per earlier rows; AA5 is a margin hunt).

## Measured (cloud, lavapipe, STAND-IN art: absolute numbers are rig-limited, the PC must give real ones)
- Scene: real main.tscn survival, env from SURVIVAL_JOIN.bat minus net lines; falcon + hawk + sabre bought (player exits the seat after each buy),
  140 soldiers spawned (85 alive at measure), wave 1 launched (2 Spirits in the air, none landed in 1800 ticks), clock 3:22.
- Frozen frame (tree paused): **267 draws, 27 in the shadow pass, 0.92 M prims** (logs/render_r2.txt).
- Shares (hide group, re-measure; noise about +-4): **ReqV58/ReqPads 61 draws (18 shadow) from 45 nodes** = the biggest; desert_game_node 21;
  autoturret 13; CityChunk 12; terrain_view 12; fortturret 11; Pelican crash-site pieces ~4-11 each. Soldier/effects shares NOT measured yet
  (run 2 died on a freed node, fixed; run 3 killed at the stop).
- Census (all visible geometry, not frustum): logs/census_c5.txt.

## Cut 1 (designed, written, NOT wired, NOT gauged): padmerge_v70
- Cause: req.gd _build_pads -> ship_builder.lines() makes one MeshInstance3D + one ImmediateMesh + one NEW StandardMaterial3D per pad outline and
  per nose chevron (30 line nodes for 15 pads), so none share a draw.
- wip/padmerge.gd (sha 49a51ff3) = fps/v70/padmerge/padmerge.gd: add(points, nose) + build(world, color, parent) -> one ImmediateMesh, same points
  and order, one world.material(col, true). Red control REACH_PADMERGE_CONTROL=dropnose.
- Still to do: wire into fps/v58/req/req.gd _build_pads (lines 703-727: if on, collect instead of game.world.lines, build once after the loop);
  data/v70/padmerge.json; swreg entry (pattern = crowdpass_v70); PLAY_SAFE line REACH_PADMERGE_V70=off; gauge tests/v70padmerge = rendered-frame
  pixel compare on vs off (equal) and dropnose (differs) + draw count drop; v70hdr/swdoc write with the bat.
- Expected: about -29 main draws and -17 shadow draws when the pads are in view (measure on PC).

## Cuts 2 and 3: not chosen yet. Leads (unmeasured): per-node tracers (MergeSoldiers/Tracers 46 nodes) and plasma bolts (45 nodes) and
RTSEffects3D impacts/decals (71 nodes) as one MultiMesh per type (same mesh/material/transforms = same picture).

## Tree
- ~/w/v7d branch aa5 (from zdraw 40ef6b93 = 40c89b29 + v7d + crowdpass), untracked tests/v70aa5 + fps/v70/padmerge (copies in wip/). Lost on recycle:
  rebuild from the v7d rig recipe in memory (n4-lan-rehearsal-p5-runbook / step6f notes) and copy wip/ back.
- Run: `GODOT=<godot> bash tests/v70aa5/run.sh census <label>` (headless ~10 min) or `render <label>` (lavapipe+xvfb, ~25-30 min).

## Next step
Wire padmerge + gauge (about 1 h), then a full render run for soldier/effects shares to pick cuts 2-3; PC row: the same probe on the PC with
real art (draws, shadow draws, shares) with each switch on/off.
