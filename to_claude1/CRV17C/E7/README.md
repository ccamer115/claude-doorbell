# CRV17C E7: the snapshot world body is now encoded once per base, not once per peer

## How to apply
Base: 8d973774 plus CRV17 `00_switches`.
- `crv17c_e7_snaponce.diff` touches world.gd and adds the gauge. It applies on that base.
- `crv17c_e7_crv17json_doc.diff` adds the data row. Apply it after CRV17B 13 and E2. Without it the switch is still ON, because crv.gd defaults to true.
- **world.gd is an F1-F4 file.** The two anchors are the `var nodelta` / `for pid in remotes:` lines and the `C.encode_world(base, cur, b, counts)` line in `_host_snapshot`, plus one new var under `host_cost_ms`.

**Switch:** `crv17c_e7_snaponce`, ON. `REACH_CRV17C_E7_SNAPONCE=off` restores the encode per peer and is the red.
**Wire format:** unchanged (byte-identical, see below).

## Diagnosis
`_host_snapshot` ran `C.encode_world(base, cur, b, counts)` once for every joiner. The body depends only on (base_seq, cur). Joiners acked on the same snapshot got the same bytes, encoded again each time.

`encode_world` is position-independent (it only seeks back to its own count field). So encoding once into a scratch buffer and appending it with `put_data` gives the same bytes. The per-peer header (seq, base, tick, ms, last_seq, net_id) is still written per peer.

## Gauge: tests/crv17c/e7_snaponce.gd (exit 0 = PASS)
The gauge runs the real `_host_snapshot`. Only `_capture` (a moving world of 300 things), `now_ms` (a fixed clock) and `session.send` (records bytes) are stood in.
- 6 joiners: 3 acked on one snapshot, 2 on another, 1 never acked.
- 30 ticks.
- The run with the switch off is the reference.

| Run | Result |
|---|---|
| ON | 180 packets **byte-identical** to the per-peer encode (474,309 bytes). At most 3 encodes per tick, 87 in total vs 180. **PASS** |
| red off | 0 counted encodes. **FAIL** |

Host cost per snapshot (capture, encode and send for 6 peers and 300 things; cloud, noisy): **2.86 ms per-peer -> 0.98 ms once**.

## Not run
- No 2-process LAN pair and no 10k fuzz rerun. The bytes are proven identical at the encoder, so the fuzzers' inputs are unchanged.
- With every joiner acked on its own snapshot, the gain is 0. The gain is largest when joiners share an ack, which is the usual case on a LAN.
