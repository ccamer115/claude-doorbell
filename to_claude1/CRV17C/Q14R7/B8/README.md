# B8 (refill 12): squadbrain / squaddecide ON vs OFF, one PC command

Claude2 cloud, 14 Dec 2026 ~21:50Z. W9 suspect #1 (CRV17C/Q14R7/W9/HANDBACK.md). Base: cdd5b0f4 / e7219965 (no diff needed, env only).

## Run (quiet PC, game tree root, Git Bash installed)
    RUN: <this folder>\SQUADBRAIN_AB.bat                 (default -Ns "100 200" -Rounds 2, ~12 runs)
         <this folder>\SQUADBRAIN_AB.bat -Ns "100" -Rounds 3

Arms, interleaved ON OFF DECOFF per round, each one `bash tests/v63/aibudget/run.sh --arm=on --ns=<N>` (run.sh takes the exclusive Godot lock):
- ON: data as shipped (squadbrain_v66 + squaddecide_v66 true)
- OFF: REACH_SQUADBRAIN_V66=off REACH_SQUADDECIDE_V66=off
- DECOFF: REACH_SQUADDECIDE_V66=off only (splits the two halves)

Env names checked against fps/v66/brains/brains.gd flag(): "REACH_" + name.to_upper(); run.sh does not scrub env.

## Verdict (exit code), on AIBUDGET frame_mean, mean of rounds
- 0 KEEP ON: ON - OFF <= +0.5 ms at every N
- 1 COST: ON - OFF > +0.5 ms at some N; DECOFF shows which half; send SUMMARY.txt back
- 3 INCOMPLETE: a run VOID / NORUN / no AIBUDGET line, or ON and OFF identical in every round (red control: the env did not reach the game)
- 2 setup: not in tree root / Git Bash missing

Output: logs_squadbrain_ab\<stamp>\SUMMARY.txt, runs.tsv, one log per run.

## Checks done (cloud)
- Self-test with a fake bash (selftest/fakebash.sh): COST path gave exit 1 (selftest/20261214_213455); identical arms gave INCOMPLETE exit 3 (selftest/20261214_213456) = the red control fires.
- NOT run for real in the cloud: run.sh needs `pwd -W` (Git Bash) and the PC's load_check.ps1. No frame numbers here; all timing is PC-owed. Measured: nothing. Guessed: W9 ranks this #1 suspect.

## PC row
Listed for Tue 15 Dec as row C-SQB in CRV17C/Q14R7/Y9 (manual row pointing here). Owner PC, quiet window.
