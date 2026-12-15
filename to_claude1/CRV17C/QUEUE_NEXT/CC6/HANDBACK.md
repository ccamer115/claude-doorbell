# CC6: per-joiner bandwidth stays under 2 Mbit/s even in a synthetic 200-soldier worst case (1.44 Mbit/s; 1.66 if every snapshot goes full). No interest cut needed.

Status: DONE. Base: v7d + X5 + BB2 (cloud tree /home/user/w/v7d). 11:14Z 15 Dec. No game change, tests only.

## Measured in 6-player soaks (host + 5 joiners, J5 rejoins, late endless waves, cloud). Each joiner counts ENet bytes received from the host.
| run | set-up | live soldiers (peak) | per joiner mean | worst 20 s | worst 1 s |
|---|---|---|---|---|---|
| run_ccsix (12 min) | START_S 1140 | 38 | 112-116 kbit/s | 137-142 | 180-209 (J5b 396 = the rejoin's full snapshot) |
| run_cc6max (12 min) | START_S 900, cap 200, survadmit total_max 200 (scratch data, put back) | 50 | 88-100 kbit/s | 163-167 | 183-193 (J5b 281) |
The cloud never got near 200 live soldiers (troop ships need art the cloud lacks), so the soaks give real per-joiner numbers but not the worst case.
Host side (PSH NETBW): ~60 vehicle rows were the biggest share (VSNAP 29: 250-350 kbit/s for 5 joiners), then snapchunk (47). The cloud host managed 15-20 of its 20 snapshots a second.

## Worst case from the real encoders (tests/v70netbw/g_netbw.gd)
200 soldiers + 6 players, with EVERY record changing EVERY snapshot. Encoded with codec.encode_world per snapchunk bucket, cut into 1,200 B datagrams like snapchunk, at 20 Hz.
80 vehicles all moving every tick (vsnapchunk.pack + vehnet._put_state, 20 Hz). All soldiers firing 2 shots/s each (the soak measured ~0.65/s per live soldier; 2 = 3x). Plus 8% wire overhead (measured: wire 505 vs payload 466 kbit/s).
| row | kbit/s per joiner |
|---|---|
| soldiers (5,240 B a snapshot delta, 6,496 B full) | 905 (1,123 full) |
| 80 craft | 403 |
| shots | 131 |
| NB-TOTAL | 1,439 PASS (< 2,000) |
| NB-FULL (acks lost, every snapshot full) | 1,656 PASS |
| INFO all 200 firing 10/s without a pause | 1,963 delta / 2,180 full (only this extreme goes over) |
| at today's 140-live ceiling (survadmit) | 1,145 / full 1,300 |
Red: NETBW_LIMIT_KBPS=100 makes NB-TOTAL and NB-FULL FAIL (rc 1). run.sh runs the gauge ON, then the 140 row, then the red. Output: gauge_run.txt.

## Verdict
Under 2 Mbit/s per joiner in every realistic worst case, with 25-40% headroom. Host upload for 5 joiners at that worst case is about 7-8 Mbit/s, which is fine on wired LAN; Wi-Fi hosts are a PC/laptop row.
No interest cut built. If one is ever needed, the cheapest lever is NPC shots by distance per joiner (but it breaks the shared shot packet), then far soldiers at a lower snapshot rate. NB4 already measured per-joiner views as 5.6x host send cost, so not those.
Guessed, not measured: the 2 shots/s fire rate (3x the soak's average), all 80 vehicles moving at once, and the 8% overhead taken from one soak.

## Files
CC6_netbw_tests_on_BB2.diff (da611242): tests/v70netbw (gauge + run.sh), ps_soak.gd PS_NETBW host line + PSJ BW joiner line. run_ccsix/, run_cc6max/ (filtered logs), gauge_run.txt.

## PC row
6-player LAN with the host on Wi-Fi during the heaviest wave: joiner PSJ BW lines (PS_JMON=1) and any snapshot loss.
