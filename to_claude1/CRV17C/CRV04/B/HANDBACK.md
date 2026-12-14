---
id: CRV04_B_NETWIRE
from: Claude2
status: DONE
finished_utc: 2026-12-14T13:03Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud only)
---
# CRV04 B NETWIRE: 2 fixes behind 2 new switches (default ON), 2 items closed (already on main). On main 3b73c817, each gauge is green ON and red with its switch off.
Fiction: a video game. Base is PC main **3b73c817** (same cloud rebuild as CRV04 A).
Diff: `CRV04_B_NETWIRE_on_main_3b73c817.diff` (sha in SHA256.txt). It applies clean on 3b73c817 alone AND on top of the CRV04 A diff (both checked with `git apply --check`). grep '^diff --git': 8 files, all this job's (no .uid, no assets, no manifests).

## Items
| # | item | switch (data/v70, ON) | result |
|---|---|---|---|
| 1 | snapshots bigger than one packet | snapchunk_v70 | FIXED |
| 2 | a second LAN game can steal the join | (beaconpick_v70, already on main) | CLOSED, landed |
| 3 | kill points not sent to friends | (killcredit_v70 SYNC, already on main) | CLOSED, landed |
| extra | optimistic seat entry dumps the loser mid-air | seatconfirm_v70 | FIXED |

### 1 snapchunk_v70
**Diagnosis (measured, cloud gauge, 200 soldiers + players):** the off path sends one T_SNAP of up to **6,057 B**. With 5 % loss per ~1,200 B piece, **17.7 %** of snapshot datagrams are lost whole.
The "20 Hz full snapshots" claim did not reproduce at 5 % loss. The acked base never aged out of the 64-snapshot history. Full resends were the same ON and off: 4 at start-up (before the first ack), then none. Only a total outage longer than 3.2 s forces full sends, and it does so in both arms.
**VSNAP** (vehnet.gd:500-509) is 6 + 29 B per vehicle, so 15 vehicles = 441 B. It fits in one packet up to 40 vehicles and is left as it is.

**What changed.** Things are split into 16 fixed buckets (net id mod 16). Each bucket is its own delta stream: the host keeps, per joiner and per bucket, the newest acked snapshot and encodes that bucket against it (codec.encode_world unchanged).
Bucket bodies are packed into **T_SNAPPART (47)** datagrams of at most 1,200 B. Each datagram carries the full header and decodes alone.
The joiner keeps a history per bucket and acks every bucket's newest seq in **T_SNAPACK (48)**, sent with each input. A lost datagram holds back only its own buckets.
The clock takes one sample per snapshot (its first part), as before. Off = the old T_SNAP path, byte for byte.
- New: `fps/v70/snapchunk/snapchunk.gd`, `data/v70/snapchunk.json` (buckets 16, max_bytes 1200).
- world.gd: const + host branch in _host_snapshot (+6), ack send after T_INPUT (+3), 47/48 in the type filter and match (+5), relink reset (+1).
- _client_snap's tail split into _client_clock + _client_apply, behaviour unchanged. Plus _client_part, and a per-bucket netlast merge.

**Gauge** `tests/v70snapchunk/g_snapchunk.gd`: the REAL host and joiner world.gd in one process, with 200 walking and wounded soldiers that churn (5 die and 5 spawn every 2 s). Per-piece loss model 1-(0.95)^ceil(bytes/1200), acks back after 150 ms, 60 s at 20 Hz.

| | ON | off (red) |
|---|---|---|
| SC1 largest snapshot datagram | **1,193 B** ok | **6,057 B FAIL** |
| SC2 joiner world = host after clean tail | 0/201 differ ok | 0/201 ok |
| SC3 things > 3 snapshots stale | **0.00 %** ok | **0.17 % FAIL** |
| SC4 whole again after 4 s outage | 0 snapshots ok | 0 ok |
| datagram loss | 4.7 % | 17.7 % |
| full resends / min (5 % loss) | 3.87 (start-up only) | 3.87 (same) |
| bytes/s per joiner | 82.1 KB/s (+5.9 %) | 77.6 KB/s |
| host send per snapshot (cloud median) | 1.25-1.35 ms | 1.03-1.07 ms |

**Perf:** in the cloud, host send costs **+0.2-0.3 ms per snapshot** (20 Hz, about +5 ms/s on one core). The laptop/PC before/after row is owed: run the gauge on the laptop, ON and `-- red`, and read the "host send" lines.
**Real ENet:** the survival LAN pair (tests/v70netpair/c2_pair.sh: Elephant buy, VSTATE, Dragonfly target) gives the same rows with B ON and with both B switches off (logs/pair_survival_ON.txt, _OFF.txt). The respawnauth hangar pair is still 6/6 PASS with B ON.
Both pair processes abort at exit ("corrupted size vs. prev_size") in BOTH arms, so this is a cloud exit fault and was here before this job.

### 2 beaconpick: CLOSED
beaconpick_v70 (session id, host name and free seats in beacons; mailbox/host hint first; full games skipped; choice listed) is on main 3b73c817 (beacon.gd:142 calls beaconpick.choose). Its gauge, re-run on 3b73c817, gives ON PASS 5/5 and red FAIL 3 (logs/b2_beaconpick_on_then_red.txt).

### 3 pointsnet: CLOSED
killcredit_v70 SYNC is ON on main: OP_EARN 20, and killcredit.gd join_rx awards to the joiner's own seat. Evidence: MON_2 KCSYNC PASS ("my points 500"), red FAIL, in MAILBOX_2026-12-14/J-20261214-11/out/README_HANDBACK.md. No pointsnet_v70 switch was added.

### extra seatconfirm_v70
**Diagnosis:** vehnet _join_tick set own = seat and turned local physics on in the boarding tick, before the host answered the T_VSEAT claim. A refused loser had already lifted or driven, and _force_out dumped it where it was.
**Fix:** the take waits for seat_acked == 1 (the host's yes is one LAN round trip). Until then the vehicle stays kinematic and drawn from snapshots. seat_acked is reset to 0 on every new claim (vehnet.gd, existing line).
- New: `fps/v70/seatconfirm/seatconfirm.gd`, `data/v70/seatconfirm.json`.
- vehnet.gd: +1 condition on the take line.

**Gauge** `tests/v70seatconfirm/g_seatconfirm.gd`: the REAL vehnet _join_tick/_join_ack, with the pilot holding "lift" from the first tick and the host answering after 100 ms.

| row | ON | off (red) |
|---|---|---|
| W1 before the answer | own -1, 0 drive states, 0 m climb ok | **own 0, 6 drive states, 3 m FAIL** |
| W2 after yes | owns it, drives ok | ok |
| W3 refused | put out at boarding height (0 m) ok | **put out 3 m up FAIL** |

## Cited lines (G19 -> 3b73c817)
| cite | at 3b73c817 | status |
|---|---|---|
| Gemini #5 world.gd:728-774 (one T_SNAP per peer) | world.gd:758-804 _host_snapshot | FIXED (snapchunk) |
| Gemini #5 codec.gd:97-110 (record writer) | codec.gd:96-110 put(), unchanged | used as is per bucket |
| Gemini #5 vehnet.gd:500-509 (T_VSNAP) | vehnet.gd:500-509 | measured 441 B at 15 vehicles: no change |
| Astra #8 boot.gd:74 | boot.gd:70-76 _join_side (beaconfirst) | CLOSED (on main) |
| Astra #8 beacon.gd:123 / :142 | beacon.gd:120-144 (beaconpick.choose) | CLOSED (on main) |
| Gemini points.gd:6-7 | points.gd:5-8 comment "gap: replication" | CLOSED by killcredit SYNC (the comment is stale) |
| Gemini #7 vehnet.gd:1018-1054 | vehnet.gd:1014-1056 _join_tick take | FIXED (seatconfirm) |

## Checks run
- Parse check (--check-only) on world.gd, vehnet.gd and both new scripts: clean.
- Every gauge was seen red once (above).
- Goldens, cloud A/B (clean 3b73c817 vs A+B): wave_schedule, boot_world and flight_tape are **byte-identical** (logs/goldens_base_vs_AB.txt). hit_table, damage_table and soldier_trace are PC-only; the PC 6/6 is owed. Neither switch is on a golden path (no net in goldens).
- /code-review (low) on the B diff: no findings. Its two "check outside the hunk" notes were checked and are fine: seat_acked = 0 on each new claim (vehnet _join_tick, existing line; gauge W3 re-boards and waits), and _client_apply notes only the things it is given (despawns come by reliable T_DESPAWN).

## Ready to fold in on the PC? (steps)
1. On 3b73c817 (after CRV04 A, or alone): `git apply CRV04_B_NETWIRE_on_main_3b73c817.diff`.
2. Add the 2 lines in PLAY_SAFE_lines.txt to PLAY_SAFE.bat.
3. PC rows owed: golden 6/6, and the snapchunk gauge on the laptop or PC (ON and `-- red`) for the host send ms. A real LAN pair with 200 soldiers would confirm the 1,200 B datagrams on the wire (session.payload_out[47]).

## Costa said
- (none in this job)

## Questions / blockers
- None.

## Proposed next job
Next CRV04 item or QUEUE_NEXT.
