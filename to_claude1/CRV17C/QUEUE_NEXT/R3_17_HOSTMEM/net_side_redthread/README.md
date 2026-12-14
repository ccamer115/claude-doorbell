# R3_17 host memory, NET SIDE rows (cloud thread "Clear red items", 16:32Z 14 Dec; tree main fec5a422 + red-thread chain 1-11)
Verdict: the net side is NOT the source. Joined and alone hosts grow alike; ENet traffic alone is flat; the net histories are small and are bounded once netcap_v70 is ON.
The main suspect is the FF3 thread's squad.gd pending queue (sharecap_v70). These rows are for its merged HANDBACK.md.

| # | suspect | how measured | result | verdict |
|---|---|---|---|---|
| N1 | ENet send/receive buffers, packet queues | tests/v70hostmem/enet_bench.sh: two processes, no game, 60 Hz 4 KB unreliable + 20 Hz 1 KB reliable for 200 s; joiner services every 16 ms, and in a second arm every 250 ms (a slow joiner, rtt ~120 ms) | static 37.4 -> 37.5 MB in both arms (logs/enet_keepup.txt, enet_slow250.txt) | CLEARED |
| N2 | joiner-driven growth overall | tests/v70hostmem/pair_mem.sh, same survival env (SURVIVAL_JOIN.bat), ~8-9 min each: pair (host + 1 steady joiner) vs host alone | pair 534.3 -> 578.7 MB (t 43-465), alone 518.0 -> 576.8 MB (t 24-446): ~0.1-0.14 MB/s in BOTH arms; objects +2.5k and nodes +1k in both (waves) | the joiner adds nothing measurable |
| N3 | net diagnostic histories (world view_by_shift / view_err / view_err_best / host_cost_ms, vehnet view_err) | PSMEM scan of live containers, nested element counts, every 60 s | unbounded with netcap_v70 OFF (its data value on fec5a422): view_by_shift +33 elements/s, vehnet.view_err +15/s with one joiner; host_cost_ms capped at 4000. In bytes: under 0.01 MB/s | minor; bounded by netcap_v70 (cap 100k samples per array, ~2.4 MB worst per array) |
| N4 | netcap_v70 ON vs OFF | the same pair arm with REACH_NETCAP_V70=on | static 532.0 -> 580.8 MB (t 47-529) vs OFF 534.3 -> 578.7: equal within noise over 9 min (the cap is far above 9 min of samples) | netcap matters only on long nights. It is an OFF-backlog row: data says "DEFAULT ON (Costa 02:07Z)" but the flag is false; the stated reason is "cost with a friend joined not timed". Suggest ON + the PLAY_SAFE line already written. |
| N5 | world.hist (snapshot history) | scan | grows with the entity count (64 snapshots kept x records per snapshot): 6,976 -> 19,120 elements as waves add soldiers | bounded per entity; not a leak |
| N6 | static caches in every loaded script (fps/ sim/ net/ client/ tools/) | tests/v70hostmem/sscan.gd scan_static, nested | names.gd::_cache plateaus at ~59k after the first waves; survdrop.shot_log capped at 400; others in the hundreds | no net-side static grower |
| N7 | SCRIPT ERROR spam (cloud placeholders) | 120k script errors in a bare run | static 35.3 -> 35.3 MB (FF3 found the same) | CLEARED |

Not covered by this scan (by design): node instance vars other than world/session/vehnet/survnet. FF3's whole-tree scan covers those (squad.gd pending, squad_v58 tracks, terrain_collide _shape_cache).
Tests-only diff: hostmem_net_tests_only_on_chain11.diff (sha 47f9b8d3): sscan.gd, enet_bench.gd/.sh, pair_mem.sh, lr.gd (PS_ROSTER, PS_SSCAN with PSMEM lines incl. VmRSS). Logs: logs/.
PC row: none needed for the net side. The sharecap A/B on the PC covers the real growth.
