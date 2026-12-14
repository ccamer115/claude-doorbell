# Q29 vsnapchunk_v70: vehicle snapshots split into <= 1,200 B datagrams (cloud, 2026-12-14T13:57Z)
Status: DONE (cloud), real-ENet 42+ vehicle row PC owed.

## What
- Q23 found VSNAP (vehnet T_VSNAP) is one datagram: 6 B header + 29 B per vehicle, 1,166 B at 40 vehicles, over 1,200 B at 42, and capped at 255 rows (u8 count).
- ON: vehnet._send_snap sends as many whole VSNAPs as needed, each <= max_bytes 1,200 (41 rows each). Same packet type and layout, so the joiner's _join_snap is untouched; each piece applies alone (rows keyed by host ms per vehicle), so a lost piece only loses its rows for that tick.
- OFF: one datagram of the first 255 rows, byte for byte as before.
- Files (grep '^diff --git' checked): data/v70/vsnapchunk.json (ON), fps/v70/vsnapchunk/vsnapchunk.gd, fps/v67/vehnet/vehnet.gd (one call in _send_snap), tests/v70vsnapchunk/g_vsnapchunk.gd.
- Diff: Q29_vsnapchunk_v70_on_3b73c817.diff (sha256 592d95f6...). Also applies on fec5a422 (+ Q13 chain) and passes there.
- PLAY_SAFE: set "REACH_VSNAPCHUNK_V70=off"

## Gauge (real vehnet._send_snap on a host node -> real _join_snap on a joiner node; measured)
| row | ON | red (=off) |
|---|---|---|
| VC1 42 vehicles | 2 datagrams, largest 1,195 B, 42/42 | 1 datagram 1,224 B (over) |
| VC2 300 vehicles | 8 datagrams, 300/300 | 255/300 |
| VC3 40 vehicles | 1 datagram 1,166 B, identical bytes to the old send | same |
| VC4 42, 2nd piece lost | 41 rows still apply | 0 apply |
ON: PASS bad=0. Red: FAIL bad=3. Logs: logs/g_on.txt, g_red.txt, fec5a422_on.txt, fec5a422_red.txt.

## Pair test
- tests/v70netpair/c2_pair.sh ON run (logs/pair_on_C2PAIR_lines.txt): joined, vehnet live (vstate rx 2), host Elephant deployed. Rows inconclusive: the joiner never read the "#c2 eleph" chat line under ~110k cloud rifle.gd stand-in SCRIPT ERRORs (known cloud noise, not net). The cloud pair can't put 42+ vehicles on the map either.
- PC owed: LAN pair with 45+ vehicles (spawn script or survival late wave), joiner sees all vehicles move; then the same with REACH_VSNAPCHUNK_V70=off (vehicles past row 41 freeze/vanish on MTU-limited links). Frame cost: one extra loop per 41 vehicles on the host, nothing new on the joiner (no timing needed beyond the AIBUDGET rows).
