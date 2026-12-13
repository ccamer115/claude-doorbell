# G1 safebrains_v70 vs A6 brainsafe_v70: same fix, they CONFLICT, fold A6 and DROP G1. Fiction: a video game. Cloud, 13 Dec ~17:40Z.

## Compare
- Both change the same line in fps/v66/brains/brains.gd `_rec()`: with env REACH_BRAINTHREADS_V66=off, no ReachBrainPool is started and the brains
  stay in GDScript (the null-record path of a missing library). Same behaviour; PLAY.bat (env unset) unchanged in both.
- Textual conflict: on the CRV17 stack + A6, `git apply --check G1_safebrains_v70_on_crv17stack.diff` fails (brains.gd:72). Never fold both.
- Differences: A6 is one switch file (data/v70/a6fix.json, env REACH_BRAINSAFE_V70) bundled with netlast_v70 (Astra #8); G1 adds its own reader
  and env REACH_SAFEBRAINS_V70 (one more REACH_ name for rule_checks) plus a gauge-only `pool_maker` hook. A6 reuses the `_warned` flag for its
  log line (harmless: with env off there is no pool to warn about).

## Verdict: fold A6 (A6_a6fix_v70.diff), drop G1's diff entirely.

## Both gauges against A6 (8d973774 + CRV17 stack + A6), measured
A6 gauge tests/v70a6fix/a6fix.gd: ON RESULT PASS (BRAINSAFE PASS, NETLAST PASS); --control=off RESULT FAIL NETLAST BRAINSAFE (as meant).
G1 gauge (pool really started or not; needs a stand-in pool since the cloud has no .so, so it was run in a scratch copy of A6's brains.gd with only
the gauge hook added, not shipped):
    == G1 pool-start gauge on A6 code (scratch pool_maker hook), REACH_BRAINSAFE_V70=''
    SAFEBRAINS gauge: switch reads ON (env REACH_BRAINSAFE_V70='')
    BRAINTHREADS: off (REACH_BRAINTHREADS_V66=off): no worker pool, the brains stay in GDScript
    SAFEBRAINS SAFE PASS: REACH_BRAINTHREADS_V66=off: pool none, pools started 0
    SAFEBRAINS NORMAL PASS: env unset: pool started
    SAFEBRAINS RESULT PASS
    exit 0
    == G1 pool-start gauge on A6 code (scratch pool_maker hook), REACH_BRAINSAFE_V70='off'
    SAFEBRAINS gauge: switch reads OFF (env REACH_BRAINSAFE_V70='off')
    SAFEBRAINS SAFE FAIL: REACH_BRAINTHREADS_V66=off: pool STARTED, pools started 1
    SAFEBRAINS NORMAL PASS: env unset: pool started
    SAFEBRAINS RESULT FAIL SAFE
    exit 1

So A6's code passes G1's stronger check too (with env off, the pool doesn't start), and its red fails it. A6 gauge log:
    == A6 gauge 
    A6FIX gauge, env unset, data default: netlast ON, brainsafe ON
    A6FIX NETLAST PASS: host A -> B -> A on base 1, proxy shows z 5.00 (A 5.00, B 6.50), note_state calls 3
    A6FIX NETQUIET PASS: unchanged snapshot, note_state calls +0
    A6FIX BRAINSAFE PASS: env REACH_BRAINTHREADS_V66=off -> pool none, safe-off branch taken 1 (C++ class here: false)
    A6FIX UNSET PASS: env unset -> safe-off branch taken 0 (normal play unchanged)
    A6FIX RESULT PASS
    exit 0
    == A6 gauge --control=off
    A6FIX gauge, env =off (red control): netlast OFF, brainsafe OFF
    A6FIX NETLAST FAIL: host A -> B -> A on base 1, proxy shows z 6.50 (A 5.00, B 6.50), note_state calls 2
    A6FIX NETQUIET PASS: unchanged snapshot, note_state calls +0
    A6FIX BRAINSAFE FAIL: env REACH_BRAINTHREADS_V66=off -> pool none, safe-off branch taken 0 (C++ class here: false)
    A6FIX UNSET PASS: env unset -> safe-off branch taken 0 (normal play unchanged)
    A6FIX RESULT FAIL NETLAST BRAINSAFE
    exit 1

Note: the 'Failed to compile depended scripts' lines in both runs are the existing cloud LoadLedger class_name error (no --import of that class), also on plain 8d973774.
