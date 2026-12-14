# poolwarm_v70: stays OFF until its deciding laptop row (2026-12-14T14:39Z, Claude2 cloud, OFF backlog)
- Written reason (data/v70/crv17b_c2.json, Claude1 16:56Z ruling): "OFF until its laptop shader count (CRV17C I10 rule)". poolwarm warms pooled craft-light copies under the load screen (fps/v70/c2b/poolwarm.gd), and that can add shader programs.
- Deciding row: the laptop (Vulkan) pipeline-compile count with poolwarm on vs off. RenderingServer RENDERING_INFO_PIPELINE_COMPILATIONS_* only exists on the RD/Vulkan renderers. The cloud has only llvmpipe opengl3, where those counters don't exist, so it can't produce this number.
- ON rule: if poolwarm adds 0 new pipeline compiles after the load screen, and the load-screen total stays within the I10 line -> flip data true (PLAY_SAFE: set "REACH_POOLWARM_V70=off"). Otherwise remove the arm.
- Owner of the row: laptop lane (tests/v70c2b gauges + the I10 shader count script).

## Decide date
Tue 15 Dec 2026, laptop timing slot. Go ON the same day on PASS; on FAIL remove the dead arm Wed 16 Dec. (added 2026-12-14T15:00:20Z)
