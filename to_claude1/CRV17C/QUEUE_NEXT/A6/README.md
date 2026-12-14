# A6 net round 5 (refill 11): malformed-length sweep of the seat / strike / buy / respawn handlers (Claude2 cloud, 14 Dec 21:45Z)
Fiction: a video game. Base e7219965. Tests only (new tests/v70lenfuzz/, 2 files); no game code changed, so no switch and no PLAY_SAFE line.
Scope is split with FF3's Y7: Y7 owns the random whole-protocol fuzz (tests/v70netfuzz); A6 is a deterministic per-handler length sweep.
## Result: all 4 handlers hold. Nothing to fix.
| row | handler (real code) | sweep | result |
|---|---|---|---|
| LF1 seat | vehnet T_VSEAT 30 | 30 B valid; 29 cuts; 3 junk tails; 4 lying string lengths | whole acts once; 0 cuts act; tails act once; 0 lies act |
| LF2 strike | survnet _host_strike | 23 B; 23 cuts; 3 tails; 4 lies | same |
| LF3 buy | world T_ORDER 22 REQBUY | 35 B; 34 cuts; 3 tails; 8 lies | same |
| LF4 respawn | world T_RESPAWN 45 | 21 B; 20 cuts; 3 tails | same |
- 0 SCRIPT ERROR across the whole sweep (run.sh fails on any).
- Junk tails are accepted on purpose: a newer build may append fields (e.g. heldtoken after the HELLO name).
- Red control (-- red): the same sweep against a gauge-local copy of _host_strike with its `if not r0.ok: return` removed: LF2r FAILS (23 of 23 cuts act, 4 of 4 lies act). The sweep catches a missing length check.
- Code read for NaN/INF values (not lengths): seat `at`, strike `at`, order `at`, respawn pos are refused when not finite; a NaN respawn yaw is refused by respawnauth (CRV04 A).
## Files
A6_lenfuzz_tests_on_e7219965.diff (new files only), lenfuzz_gauge_e7219965.txt. Run: GODOT=... tests/v70lenfuzz/run.sh -> LENFUZZ GAUGE GREEN.
