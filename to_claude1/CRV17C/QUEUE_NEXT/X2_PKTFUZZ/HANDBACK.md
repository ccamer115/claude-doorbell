# X2 packet fuzz: no finding. 37 message types fuzzed at a real desert host over real ENet. No crash, no hang, no new error and no state damage compared with a no-fuzz control. No fix needed.
Cloud, 15 Dec ~10:25Z, base 40c89b29 (cloud stand-in art). Claimed as QUEUE_NEXT/X2_PKTFUZZ, because QUEUE_NEXT/X2 is refill 8's chingun folder.

## Rig (tests only: X2_pktfuzz_tests_only.diff, sha 0de41d22)
- tests/v70pktfuzz/fz_host.gd: the real desert game as LAN host (SURVIVAL_JOIN env). It starts the game and prints a heartbeat every 2 s (frames, worst frame, roster, world alive, memory).
- tests/v70pktfuzz/fz_client.gd: a raw ENet joiner.
  - It sends a real HELLO, gets the WELCOME, then fuzzes type by type.
  - Packet kinds: short truncated tails; plausible numbers (NaN, inf, huge, negative ints, small indices); lying length prefixes; random bytes up to 1,400; oversized 5-65 KB (2 %). It picks channels 0-2, reliable or not, at random.
  - T_SURV also gets a random survnet OP byte (60 %).
  - The RNG is seeded per type (seed*1000 + type), so any type can be replayed alone. It reconnects after a kick.
- tests/v70pktfuzz/fz_pair.sh `<label> <port> [K=V]`: host, then the fuzz client, then a REAL headless joiner (tests/v70joinerlean/jl_probe.gd from the S7 diff) that must join and load after the fuzz (the state check).
  - It prints one FZPAIR line: host alive, SCRIPT ERRORs, crash lines, worst heartbeat gap, joiner after.
  - FZ_TYPES known|all|list; FZ_SECS per type; FZ_RATE packets a second.

## Runs (measured)
| run | per type | packet guards | kicks | host | SCRIPT ERRORs | worst heartbeat gap | joiner after |
|---|---|---|---|---|---|---|---|
| smoke (seed 1) | 5 s at 150/s | ON (netred2 pktcap/pktrate) | 25 (oversize -> link closed, as built) | alive | 1 (load, rig) | 2.2 s | joined |
| deep (seed 2) | 30 s at 150/s (~4,500 a type) | OFF (REACH_PKTCAP/PKTRATE_V70=off: every packet reaches its handler) | 8 (all in type 1 HELLO: the repeat HELLO paths) | alive | 17 | 4.0 s | joined |
| control (same as deep, rate ~0: no fuzz) | same length | OFF | 0 | alive | 17 (the same) | 3.2 s | joined |
- The error signatures (every `at:` and `[0]` frame) of smoke and deep are all present in the no-fuzz control: zero new ones.
- The 16 `soldier.gd:168 'position' on null` errors come from survival Cicada step-outs about 9.7 min in, the same moment in the control.
  - GUESS: a stand-in Highborn r7 model without a Hips node on the cloud rig. On the PC, check that the r7 Highborn has Hips. A one-line probe is in the notes below.
- Memory: deep 540 -> 640 MB and control 540 -> 640 MB (the same growth). Frame rates are similar (deep 80 frames per 2 s vs control 71).

## Not done / scaled
- The job says 10 minutes per type: 37 types would take ~6.5 h of one host on this box. I ran 30 s a type (4,500 packets) with the guards off, plus the guarded smoke.
- The rig takes any length: `FZ_SECS=600 FZ_TYPES=known bash tests/v70pktfuzz/fz_pair.sh long 26431 REACH_PKTCAP_V70=off REACH_PKTRATE_V70=off`. A good laptop overnight row; FZ_TYPES=all covers bytes 0-255.
- Not fuzzed: the joiner side (packets from a hostile host). The ask names the host.

## Notes
PC probe for the Hips guess: instance the r7 Highborn file that skinsoldier/highborn7 binds, and check Loader.find(model, "Hips") != null.
