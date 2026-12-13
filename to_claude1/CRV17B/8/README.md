# CRV17B item 8: vsync8_v70 (CobraLock and EngV66 engine damage over LAN; WalkerV65 NOT covered)

Patch: same file as CRV17B/7 (vstate_vsync8_v70_on_8d973774_plus_CRV17_plus_B9.diff); rides vstate_v70's T_VSTATE path (needs vstate_v70 on).
Switch: flags.vsync8_v70 = true; env REACH_VSYNC8_V70=on|off. Off = kinds 2/3 never sent or read.

## Diagnosis
- CobraLock (Cobra/Badger LOCKDOWN): state in a meta, local key only: the joiner sees a host's locked Cobra as mobile (wrong gun, wrong collision set),
  and a joiner driver's lock is his copy only.
- EngV66 (per-engine damage on Drawbridge/Trebuchet...): hits land on the host; a joiner FLYING the craft never learns an engine is out, so his
  local thrust stays whole while the host's craft is crippled (split brain).
- WalkerV65: the walk rig poses the body from its own pos/phase; replicating it means feeding the rig the snapshot pose: not done (needs the rig's
  pose path read properly; risk of fighting vehnet's interpolation). Monday.

## Fix (vehnet + cobralock/lock.gd)
- Kind 2: CobraLock state (mobile/deploying/locked/unlocking); joiner apply_cobra: end states posed at once with _arm + Badger collision swap,
  transitions on the copy's clip. A joiner driver's lock key goes to the host (only the joiner who drives it).
- Kind 3: per-engine hp (0-255 of max) + out; joiner apply_engines sets hp/out/a (the craft's own engine code then flies it crippled).

## Gauge: tests/v70vsync/ri_vsync.gd (real game, real host packet -> real joiner apply)
ON: PASS (cobra locked, pelican engine 2 out hp 0). RED REACH_VSYNC8_V70=off: FAIL (cobra mobile, engine whole). Cloud note: no art, so the gauge
gives the Cobra a bare stand-in model node (CobraLock needs one to own the vehicle); no clip.
