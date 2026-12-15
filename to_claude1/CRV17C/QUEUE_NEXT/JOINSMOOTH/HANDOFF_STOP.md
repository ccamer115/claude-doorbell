# JOINSMOOTH HANDOFF_STOP (hard stop 11:20Z, 98% usage). Status: PARTIAL, measurement only, no game change.

Tree: cloud /home/user/w/v7d (worktree, branch-less HEAD 2cf79b39 = v7d + X5 + BB2 + CC6 + this WIP commit). Lost when the container recycles; the diff is here.
Half-applied: nothing in game code. Tests WIP diff JOINSMOOTH_wip_tests.diff (sha 00dc2f2b) on top of CC6_netbw_tests_on_BB2.diff:
tests/v70lossnet/lossproxy.py (copied from the X4 tree), tests/v70lossnet/js_pair.sh (host + J1 behind 3% loss / 50+-30 ms / reordering + clean J2 in the same game),
ps_soak.gd PS_SMOOTH (PSJ SMOOTH lines: snaps and back-steps per 1,000 drawn frames, soldiers and vehicles).

## First measurement (run_base3, 8 min, survival, cloud)
| joiner | soldier snaps /1k | soldier back-steps /1k | vehicle snaps /1k | vehicle back-steps /1k |
|---|---|---|---|---|
| J1 lossy (3%, 20-80 ms jitter) | 0.56 | 18.7 | 6.85 | 10.7 |
| J2 clean | 0.34 | 18.3 | 0.91 | 0.17 |
Reading: soldiers are about as smooth on the lossy link as on the clean one (the back-steps are the same on both, so they come from the monitor or the AI, not the network).
VEHICLES are the clear gap: about 7x the snaps and 60x the back-steps under loss and jitter. Likely suspects (NOT yet diagnosed): the vehnet joiner buffer playing out reordered or late VSNAPs (interp_ms 100 vs jitter up to 80 ms), and extrapolation then correction.
Late hit feedback: not measured yet.

## Next step
1. Re-run js_pair.sh with JS_LOSS=0 JS_JITTER_MS=30 and then JS_LOSS=0.03 JS_JITTER_MS=0 to split jitter from loss for vehicles.
2. Read the vehnet joiner play-out (fps/v67/vehnet/vehnet.gd: interp_ms, _join_snap ordering, vehstale) for out-of-order rows and the extrapolation cap. Fix behind a switch (ON + PLAY_SAFE line), with the vehicle snap/back rates of J1 vs J2 as the gauge and the switch off as the red.
3. Hit feedback: time from send_hit to the host's kill/marker reaching the joiner, lossy vs clean.
Not demo-critical as a blocker: LAN play works. It is a feel item for the 26 Dec LAN demo on a lossy Wi-Fi link.
