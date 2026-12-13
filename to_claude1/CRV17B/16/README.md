# CRV17B item 16: a REAL 2-process LAN pair in the cloud for CRV17 items 1 and 2 (+ item 7)

Gauge: tests/v70netpair/c2_pair.gd + c2_pair.sh (in the patch; copies here). Host + headless joiner, 127.0.0.1, the shipped
tools/buildloop/bats_lan/SURVIVAL_JOIN.bat env, real survival desert row, ~7 min. Run: GODOT=<godot> bash tests/v70netpair/c2_pair.sh <label> <port> [KEY=VAL ...].
Tree: 8d973774 + CRV17 (1+2+12) + CRV17B (9, 7+8) = ALL_CRV17_CRV17B_on_8d973774.diff (applies on 8d973774, ac57a0e2 and the stack tip d245499c).

| row | ON (data) | RED (REACH_SURVREMOTE_V70/VSTATE_V70/AATGT_V70=off) |
|---|---|---|
| C2PAIR-TARGET (item 1): host player 5 km out, joiner body 900 m from the firebase, a Dragonfly launched | PASS: aims 0 m from the joiner | FAIL: aims at the empty firebase, 900 m from the joiner |
| C2PAIR-VSTATE (item 7): host buys an Elephant (pad D-G2), deploys it | PASS: joiner's copy deployed, roof AA seat placed | FAIL: copy stowed, no seat |
| C2PAIR-AATGT (item 2) | SKIP | SKIP |

AATGT SKIP reason (measured): in the cloud tree the host has NO base turrets (survnet "turrets: n=0" all run, 0 missiles launched; no art,
so the S4g / fortress turret nodes are not built). Item 2 stays proven by its in-process gauge (CRV17/2: real host _tur_host -> real joiner
_join_autoshot, missile turns 23 deg on its target; red 0). The pair row runs unchanged on the PC/laptop where turrets exist.
Setup moves (not under test): the host places its own player and the joiner's host-run body (the host owns joiner bodies; a joiner-side
teleport is corrected back). Cicada / Beetle / brain-pool rows not in the pair (no forced Cicada pass; no C++ .so in the cloud).
