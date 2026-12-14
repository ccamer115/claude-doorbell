---
id: CRV17C QUEUE_NEXT REFILL 9 Y7 (net round 4: fuzz the T_* handlers)
from: Claude2
status: DONE
finished_utc: 2026-12-14T21:25Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# ~44,700 fuzzed packets from a real joiner to a real host: 0 new script errors, the host never froze or dropped the fuzzer, nothing was accepted. No fix needed.

Base: PC main e7219965 (tree also carries X4 tokenname). Seat claims and rejoin under loss are covered by X4 (CRV17C/QUEUE_NEXT/X4). Round 2 (W4 netred2: join rate, held cap, packet size and rate, buy cap) is not in e7219965; this fuzz ran without it.

## Method (new test tools: Y7_netfuzz_tools_new_files.diff, sha 425cfb2e)
- `tests/v70netfuzz/fz_soak.gd` adds a plan step "fuzz" to the pair-soak joiner. A real ENet joiner, after a normal join, sends 120 packets a second through its own session.send for FZ_S seconds:
  - every type id 0..63, plus T_SURV (37) with every op 0..31;
  - reliable and unreliable, channels 0..2;
  - empty bodies, or random field streams of extreme values: u8/u16/u32 at 0 and max, f32 NaN, ±INF and ±1e30, strings whose length prefix lies (up to 2^32-1), random bytes, and truncations.
  - Seeded with FZ_SEED.
- `fz_run.sh` runs host + fuzzer. The host log keeps every SCRIPT ERROR with its GDScript backtrace. `fz_sum.py` tables the errors by message and top frame, minus a no-fuzz control run (`ctl`) of the same host. That removes the cloud placeholder-art noise.

## Results (measured)
| run | seed | packets | kinds | fuzzer link at end | new host script errors vs control |
|---|---|---|---|---|---|
| base | 7 | 4,164 | 96 | lost (see below) | 0 |
| s11 | 11 | 9,589 | 95 | connected | 0 |
| s23 | 23 | 9,746 | 95 | connected | 0 |
| s31 (REACH_STRIKE_V69=on) | 31 | 21,228 | 95 | connected | 0 |
- The single listed error in each run (light_energy on Nil, from rifle.gd:294) is placeholder-art noise that also appears in the control. The diff by top frame lists it because its frame differs. It is not from net code.
- "base" lost its link because the fuzzer sent itself a malformed T_HELLO (type 1): wrong protocol, and the host answered T_REFUSE. That is by design; a forger can only kick itself. Later runs skip type 1.
- Every host reply line was a refusal: no such gun or vehicle, too far, point off the vehicle, bad numbers, unknown class, unknown strike (including NaN/INF positions and garbage kind strings). No strike was scheduled, no vehicle bought, no damage paid. Logs: logs/fz_*_host_net.txt, fz_*_new_errors.txt, fz_*_fuzzer.txt.

## Limits (say what isn't covered)
- Random fields seldom form a *valid* packet with an in-range index, so semantic attacks with well-formed packets are the job of the netauth2/netred2/CRV04 A gauges, not this fuzz.
- Host to joiner traffic is not fuzzed (the host is trusted).
- The A6 thread (refill 11) runs a deterministic length sweep of T_VSEAT, OP_STRIKE, REQBUY and T_RESPAWN (tests/v70lenfuzz). No overlap.

## Fixes
None. Nothing failed. The NO-OFF rule is not touched.
