# CRV17C C2 part 2: the 13 "NO TEST" switches

The gauge added in part 2 is `tests/v70swgap/dessplit2.gd` (C2_swgap_gauges_part2.patch, apply after part 1).
- As is, it runs the real DrawBudget.sun: 2 shadow splits out to 200 m. PASS.
- Red (`--control=off`, REACH_DESSPLIT2_V66=off): the 4 splits stay. FAIL.
- Note: data has split2_shadow_m = 200, not the 300 the J-95 comment says.

Verdicts for the other 12 (one line each; none is a bug found, these are test gaps):
| switch | verdict |
|---|---|
| tilefast_v66 | Retired: plain code since lane fps 12 Dec (terrain_collide.gd:161). The data flag is stale and can be dropped. No gauge needed. |
| desfps_v66 | Top-left fps/draws readout. Display only, with no behaviour to gauge. |
| desstorm_calm_v66 | Storm look (calm vs rejected). A look call needs the GPU/PC eye, not a headless gauge. |
| playerbody_v66 | Player legs and shadow on foot. A visual check on the PC. |
| lsstrip_v66 | Longsword cabin-entry quad strip (J-104). Could be gauged by loading the model. Owed, low. |
| bfcamlag_v66 | Camera trail in the craft frame (#4 jitter). Needs the camera_director rig; the PC jitter row is the real check. Owed. |
| cobraground_v66 | Lockdown rays past the 128 m tiles meet the terrain sampler. Needs the desert terrain sampler loaded. Owed. |
| insideboard_v66 | Elephant inside-hull seats. Needs the Elephant vehicle scene. Owed. |
| crashsurv_v66, crashfx_v66, wrecknav_v66, crashwarm_v66 | Crash manager. They run inside tests/v66/crash bulk clips (pattern_desert, clip_desert) but have no own red. Owed as one crash gauge pack. |

I'm stopping C2 here to take REFILL 2 items (coordinator 17:25Z). The owed gauges above are listed so they can be claimed.
