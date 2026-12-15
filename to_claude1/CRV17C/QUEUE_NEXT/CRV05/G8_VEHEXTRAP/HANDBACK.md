---
id: CRV-05 Determinism, vehnet.gd:418 (split with FF3: they take world.gd:1064 as G9_NETCLOCK)
from: Claude2
status: DONE
finished_utc: 2026-12-15T01:30Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud only)
---
# vehxtick_v70 (ON): the host extrapolates joiner-driven vehicles by host ticks since arrival, not wall-clock ms

## Finding (confirmed in code, base 11273cdc + v6)
vehnet.gd _host_tick placed each joiner-driven vehicle at pos + vel x age, with age = now_ms() - rx_ms (wall clock), capped at extrap_ms 200. That copy is authoritative: every machine sees it and hits test against it. So the same packets on the same host ticks put the vehicle somewhere else when the host's frames ran early, late or hitched.

## Fix
vehxtick_v70 (default ON; data/v70/vehxtick.json; reader fps/v70/vehxtick/vehxtick.gd; env REACH_VEHXTICK_V70=off).
- Every place the host stamps a drive state's arrival (receive accept, refusal re-anchor, host correction, driver seat-in: 4 sites) also stores the physics frame (rx_tick).
- The age is (physics frames since then) / ticks per second, with the same cap. The wall stamp stays for everything else (refusal windows, keepalive).
- The extrapolation loop moved verbatim into _drive_extrap() (called from the same place) so the gauge can drive the real code.
- A drive dict with no rx_tick falls back to the wall age.

## Checks run (cloud, measured)
- Gauge tests/v70vehxtick/vx_gauge.gd: the REAL vehnet.gd with only now_ms() faked, plus 1 vehicle. A 20 m/s drive state arrives every 3rd tick for 180 ticks. Arm A has host frames on time; arm B has the same ticks with +-6 ms jitter and a 120 ms hitch every second.
  - ON: **PASS**, identical on every tick (worst 0.000 m, end 60.67 m).
  - Red REACH_VEHXTICK_V70=off (the old code): **FAIL**, split from tick 1, worst 2.5 m, end 60.66 vs 63.16 m.
- Regression, ON and off: driveseq PASS, drivewall PASS (6 rows), ri_drivetop PASS.
- Not run in the cloud: the LAN pair veh_pair, because the cloud joiner is unreliable (PC/LAN row).
- swreg GREEN; playsafe vehxtick_v70 OK. Only the existing hitfill_v70 gap remains. warnscan GREEN (0 new); dupkeys GREEN.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/CRV05/G8_VEHEXTRAP/
- G8_vehxtick_v70_on_11273cdc_v6.diff (sha256 0abb9f03883783206743de985ae1e55ba4ba0638b017188911b7d61a126d9df5). Applies clean on 11273cdc+v6, after CRV05_10 + G8_TACTICK, and after C2_RISK4_RISK5 (vehstale/brainmiss). Files: fps/v67/vehnet/vehnet.gd, fps/v70/vehxtick/, data/v70/vehxtick.json, data/v70/swreg.json (+1), tests/v70vehxtick/.
- PLAY_SAFE_add.txt: set "REACH_VEHXTICK_V70=off"; logs/gauge_on.txt, gauge_off.txt

## Ready to fold in on the PC?
Apply the diff and add the line. PC/LAN row: veh_pair, joiner driving with a host hitch (F11 overlay); expect no jump.

## Questions / blockers
None. Under a long host stall the physics catch-up steps still count, so the vehicle advances by the ticks actually simulated. Same 200 ms cap as before.
