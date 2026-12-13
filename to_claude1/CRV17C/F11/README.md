# CRV17C F11: flight velocity layers. Gauge written; ONE real clobber found and fixed (jetkeep_v70, ON in data).

Base: main 8d973774. Patch: F11_jetkeep_v70_veltrace_on_8d973774.diff (flight_plane.gd recorder hooks, jetstall.gd fix, data/v70/jetkeep.json, fps/v70/jetkeep, fps/v70/veltrace, tests/v70veltrace). The I5/I8 stacks touch neither flight_plane.gd nor jetstall.gd.

## Gauge
- **Recorder:** VELTRACE (fps/v70/veltrace/veltrace.gd; on only with env REACH_VELTRACE=1, otherwise one bool test per layer). It is hooked after each velocity layer of the plane tick: base > zkeep2 > flyfeel > jetstall > boost > stallflight > landing.
- **How a clobber is found:** every one of these layers overwrites (it sets c.velocity from its own state). So two layers that both change the velocity in one tick mean the earlier result was thrown away, unless the pair is on the written designed-supersede list (stallflight replacing the older layers, per Costa's 5 Dec ruling, and so on).
- **The rig:** tests/v70veltrace/veltrace_gauge.gd runs the real controller through the tests/v69stallflight rig.
- **Run 1, the stallflight arms:** 5 crafts x 6 arms (off, nohelp, climb, dive, boost, nostop). Only designed pairs were seen.
- **Run 2, the gauge arms:**
| Row | Result |
|---|---|
| vt_demo drawbridge / sabre / falcon / vulture / longsword (desert, 18 s level+climb+idle) | PASS, 0 clobbers |
| vt_entry sabre / longsword / dropship (HOVER exit, travel 40 deg below nose) | PASS: moved 34.1 / 34.6 / 35.7 deg off the nose |
| vt_latent sabre (off desert) jetkeep on | PASS, no clobber, 22.1 deg |
| RED vt_entry sabre / longsword, REACH_JETKEEP_V70=off | FAIL: 0.1 deg (kept travel thrown away) |
| vt_latent sabre, jetkeep off (detector check) | clobber zkeep2>jetstall SEEN |
| RED vt_demo sabre, REACH_VELTRACE_CONTROL=nosupersede | FAIL (designed pairs counted) |
Full lines: gauge_rows.txt.

## The real conflict (on the demo path)
- **What breaks:** for every jet with a HOVER mode (sabre/Lance, longsword/Bombard, seraph, space banshee, gigas), jetstall_v66 rebuilt the velocity as nose x speed + sink each tick. That threw away ZKEEP2's HOVER-exit travel (Claude1's #103 ruling).
- **Why it reaches the demo:** on the desert, STALLFLIGHT's first tick takes c.velocity as its state, so the jet started FLIGHT moving straight along its nose (0.1 deg) while the Drawbridge keeps its travel (35.7 deg).
- **Fix:** while zkeep2's meta is present, jetstall uses that travel as the direction. Speed, sink and the nose drop are unchanged, and nothing changes for crafts without the meta. This adds no assist: it keeps the motion the craft really had.
- **Not changed:** FLYFEEL's travel would also be overwritten by jetstall, but with drift off (data default) its travel is the nose, so the effect is nil. Logged, not patched.
- **PC row owed:** Z out of HOVER in a Lance while sliding sideways. With jetkeep on the slide carries on; with it off the jet snaps onto its nose.
