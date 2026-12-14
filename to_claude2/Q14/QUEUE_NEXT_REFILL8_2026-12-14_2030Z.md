# REFILL 8 (broker 20:30Z) - live 7; spawn a thread per item. Ship rule as always. Base: cdd5b0f4 until MAIN_e7219965 diff lands, then rebase.
X1 Drawbridge fans (REACH_DRBFAN_V70 ON): prep on cdd5b0f4 + C12_FINISH R3 + a07b26bc files, rebase to e7219965 when available.
X2 Tidy remaining long functions flagged by the code review gate; scoped diffs, goldens identical.
X3 Review R2H/R3 leftovers: residual +10-15 MB/min memory growth; find the owner (cloud probe, no timing claims).
X4 Net round 3: rejoin + seat claims under packet loss; fix with ON switches + reds.
X5 Read tonight's OFF_BACKLOG: any switch still OFF without date -> add reason + date or flip ON.
X6 Test-honesty pass on all tests touched today (0 untracked skips).
X7 Prepare PC row list for Tue 15 Dec 14:00Z in one file (row, command, expected, owner).
X8 Pull next 3 open playtest checklist items and fix.
