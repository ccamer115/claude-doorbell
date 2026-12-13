# CRV17B item 7: vstate_v70 (the Elephant's deploy state, its roof AA seat and feet, over LAN)

Base: 8d973774 + CRV17 (1+2+12) + CRV17B/9. Patch: vstate_vsync8_v70_on_8d973774_plus_CRV17_plus_B9.diff (items 7 AND 8 together, separate
switches; same file as CRV17B/8). Everything in one: CRV17B/16/ALL_CRV17_CRV17B_on_8d973774.diff (applies on 8d973774, ac57a0e2 and stack tip d245499c).
Switch: data/v70/survremote.json flags.vstate_v70 = true; env REACH_VSTATE_V70=on|off. Off = no T_VSTATE packet sent or read (OFF-identical).

## Diagnosis
vehnet sends pose / occupancy / wreck / hidden bits only. ElephantDeploy state lives in a meta on each machine's copy and only the local
driver's mode key changes it: a joiner never sees the host's Elephant deploy (no roof AA seat, no feet, it looks driveable), a joiner driver's
Z deploys only his copy, and a joiner's copy that did deploy would run _spawn_tick locally (local-only squads/vehicles).

## Fix
- vehnet: new packet T_VSTATE (46). Host: every Elephant's state on change + every vstate_resend_s (2 s, late joiners), reliable. Joiner:
  apply_vstate (end states posed at once, seat.sync + arms.sync place/remove the roof AA seat and feet; transitions run on the copy's own clip).
- deploy.gd: a joiner driver's mode key goes to the host (vstate_request; host toggles only for the joiner who drives it); a joiner's copy never
  spawns (_net_copy()).
- Not covered: a JOINER SITTING in the roof AA seat (its seat is not in the vehnet seat table): Monday job.

## Gauges
1. tests/v70vsync/ri_vsync.gd (one process, real game, real _host_vstate -> _join_vstate): ON PASS (Elephant deployed + AA seat); RED REACH_VSTATE_V70=off FAIL.
2. REAL 2-process LAN pair (tests/v70netpair/c2_pair.sh, CRV17B/16): host buys an Elephant (pad D-G2) and deploys it; joiner row C2PAIR-VSTATE
   ON PASS (copy deployed, roof AA seat true); RED (all V70 net switches off) FAIL (copy stowed, no seat). Logs in CRV17B/16/logs.
