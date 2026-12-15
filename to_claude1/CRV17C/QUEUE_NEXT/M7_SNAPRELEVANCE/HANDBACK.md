# M7 per-peer snapshot relevance (CRV-05 fix 12, cloud cut): netinterest_v70 ON, -27 % snapshot bytes per joiner at real ack lag
Base: tag j12 (= PAIRS + J1 + J3 + J12). Diff M7_netinterest_on_J12.diff. PLAY_SAFE: set "REACH_NETINTEREST_V70=off" (bat here, carries all earlier lines).

## Design (what was tried, measured, cloud, tests/v70netinterest: real host + 7 real joiner worlds, 200 soldiers over 3 x 3 km, snapchunk path)
1. Per-joiner views (each joiner gets its own distance tiers): -40 % bytes, but host send 9.5 vs 1.7 ms a snapshot (5.6x), because the shared encodes
   are lost. REJECTED (NB4, 02:05Z).
2. One shared thinned view, fixed 1-in-4 / 1-in-20 hold by distance to the NEAREST player (NB4 parked diff): 0 % saved with acks 3 snapshots late. A
   delta is coded against the joiner's last ACKED snapshot, so a held record still differs from that base until the ack passes. NOT SHIPPED then.
3. THIS CUT: the same shared view (so bases stay exact and encodes stay shared) with a dead-band hold. Past near_m (450 m, above the 400 m hit range) a
   soldier's record goes again only when it has moved more than 1 m (mid, to 1.5 km) / 3 m (far), or after 1 s / 3 s. Deaths go at once; players are
   never thinned; the host's own history (hit checks, lag compensation) stays the truth.
   Measured: 57.1 vs 78.7 KB/s per joiner (-27 %) at ack lag 3, 52.6 vs 77.9 KB/s (-32 %) at ack lag 1. Host send +0.45-0.8 ms a snapshot (cloud).
   The floor (mid soldiers never resent) is 43.6 KB/s (-45 %), so near soldiers are the rest of the bytes.
   Correctness: NI-NEAR 0 / 72,778 near records differ, NI-AGE 0 over max hold (mid max age 19), NI-DEATH 0 missing, NI-TRUTH 0 / 1,456 after a
   lossy run (5 % loss) with a still tail.
## Checks
Gauge tests/v70netinterest/run.sh: ON PASS (NI-BYTES 72.6 % <= 80 %); red env REACH_NETINTEREST_V70=off: NI-BYTES FAIL (78,666 vs 78,664).
Gates: hdr 222, swreg, swdoc, readers, gaugecov 235, u5scan, growscan, deadcode, covmap 255, playsafe 248, all GREEN. tests/v70netpair/run_all.sh GREEN.
## Trade-off to know
Mid-range soldiers (450 m-1.5 km from every player) now update on the joiner's screen at about 1 Hz or every 1 m (a walker about every 0.7 s), not
20 Hz. At 450 m+, 1 m is about 0.13 degrees. The next lever, if bandwidth ever matters: a band on near soldiers' yaw/velocity fields. It isn't worth
the risk now: 57 KB/s per joiner is small on a LAN.
## PC rows owed
M7-SOAK: a LAN 4-player match for 20 min, netinterest ON vs PLAY_SAFE off: host frame ms p95 and bytes/s per joiner (PSH lines); eyeball distant soldiers
through a scope at 500-1000 m for stepping.
