# REFILL 36 (15 Dec 10:15Z) - coordinator filter ONLY: playtest notes / demo-critical (LAN, smoothness, perf, C++ soldier lane) / G22 PC-row prep. Base v7e + v7f queue. Rules: ship ON, PLAY_SAFE line + gauge + red seen failing first, no deletions applied (rule 14 lists only).
BB1. Fold crowdpass_v70 (Z_DRAWPASS) and the AA2 tests into v7f_QUEUE so G22 rows A14/A20 stop skipping; re-run the v7f gates and report shas.
BB2. Host-side "too old" refusals (X5 holdclaim): scan other claim/ack paths for the same stale-token refusal on a 6-player LAN with joiner churn; list any sibling, fix behind switches.
BB3. Joiner reconnect storm: 6 players dropping and rejoining within 30 s (X6 matrix extension), host RSS and snapshot bytes; name the first limit.
BB4. Host frame budget at 6 players + wave + 140 soldiers: split host ms by system (net send, AI, physics, draw) and give the top 3 cuts with ms; cloud proxy, PC row prepared.
BB5. Snapshot perception prototype (-1.5 ms est.) as a switch DEFAULT OFF with written reason + date, fight-changing, so ONLY a measured diff and a PC row; apply nothing until AIBUDGET-200 says over budget and Costa OKs.
BB6. Stall/gravity follow-up after AA1: if contactcap_v70 does not explain n09/n10, write the next two hypotheses with a recorder-only test each (no behaviour change).
BB7. Smoothness sweep of open playtest notes: list every Costa note not yet fixed in a build he plays (tracker Costa's notes tab, COSTA_NEXT_PLAY_CHECKLIST), pick the 3 cheapest to fix ON, fix with reds.
BB8. G22 runner dry-read: read G22_RUN.ps1 line by line for Windows-only traps (paths with spaces, quoting, exit codes, long-path, encoding) since it was only cloud-checked with stubs; fix and re-lint.
