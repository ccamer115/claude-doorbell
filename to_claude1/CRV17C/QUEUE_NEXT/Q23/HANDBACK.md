# Q23 sync-snapshot size budget (Claude2 cloud, 14 Dec, finished 13:25Z per date -u): DONE. Budget 1,200 B per piece holds for 100 soldiers + 40 vehicles. Fiction: a video game.
Base: main 3b73c817 + CRV04 B NETWIRE diff (snapchunk_v70 ON). The new gauge alone applies on 3b73c817 too (it reads vehnet.gd only).
Diff: Q23_snapsize_gauge_on_main_3b73c817.diff (sha 81ff56ad, 1 file: tests/v70snapsize/g_snapsize.gd). A gauge only: no game code, no switch, so no PLAY_SAFE line.

## Rows (measured)
| packet | case | largest datagram | budget | result |
|---|---|---|---|---|
| T_SNAP (soldiers/things), snapchunk ON | 200 soldiers churning, 5 % loss, 60 s (tests/v70snapchunk/g_snapchunk.gd, re-run here; 200 is a superset of Q23's 100) | **1,193 B** | 1,200 | ok (off arm: 6,057 B) |
| VSNAP (vehicles, not chunked) | **40 vehicles** worst case: all moving, every flag bit, far coordinates, full velocities; built with the real vehnet._put_state | **1,166 B** | 1,200 | ok |
| VSNAP headroom | most vehicles in one piece | **41** | | ok (>= 40) |

Red (seen failing): `-- vehicles=48` gives 1,398 B, VS1 FAIL (logs/snapsize_red48.txt). The snapchunk red (off) gives 6,057 B, SC1 FAIL (CRV04 B logs).

## What it means
- VSNAP has 34 B of room at 40 vehicles and breaks at **42**.
  - Nothing caps the vehicle count today: survival pads plus motor pool plus Amalgam craft could pass 41 in a long run.
  - Then every vehicle datagram goes over one piece, and at 5 % loss about 10 % of them are lost whole.
  - Proposed follow-up (not built): split VSNAP rows into <= 1,200 B datagrams (each carries its own header; the joiner already applies rows one by one), behind a switch vsnapsplit_v70.
- T_SNAP after snapchunk: a full-base bucket is about 30 B per thing (6,057 B / 200). One bucket overflows alone only past ~40 things per bucket, about 640 soldiers at 16 buckets. The snapchunk counter over_parts reports it.

## Owed
Nothing PC-only. The real-ENet pair sizes were already read by CRV04 B (c2_pair survival rows same with B ON).
