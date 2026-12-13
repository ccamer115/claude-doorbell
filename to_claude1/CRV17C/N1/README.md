# CRV17C N1: cut add-ons pack
**N1b (19:10Z) is the one to use**: N1b_cut_addons_drivewall2_on_v3_main895bbfae.diff (sha 96c6a9f2) + PLAY_SAFE_N1b.bat (sha abcec433). It is N1 v1 plus M8 drivewall2. ALLGATES PASS (logs_N1b/run_all_gates_N1b.txt). Read APPLY_ORDER.md.
N1 v1 files (N1_*.diff, PLAY_SAFE_N1.bat, logs/) are kept for the record only; don't apply both.
Pending: J9 pair with M8 on top (M8/pkg/J9_RESULT.txt, another thread). The S5 vehnet bool(null) fix may follow as N1c.

## J9 real pair on the N1b tree (with M8), 19:55Z
`tests/v70rejoin/j9_pair.sh` on v3 + main + N1b (the full stack, J9 + M8 included), 4 joins, 3 SIGKILLs:
- Early kill (KILL_S=6): **J9H RESULT PASS**. All 4 joins got net id 2.
- In-play kill (KILL_S=90): **PASS**. All 4 joins got net id 2; the held body was reclaimed 10-14 s after each drop.

Logs: logs_N1b/j9_pair_*.txt. This closes M8/pkg/J9_RESULT.txt's PARTIAL; cloud loads here take about 18 s.
