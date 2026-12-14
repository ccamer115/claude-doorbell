# ffx02_ballista_fx_v66: STAYS OFF, socket mismatch (14:45Z 14 Dec, date -u, cloud)
- NOT dead: loader.craft('hawk') reads it through the row's "flag" field; torch.gd:112 steps aside when bind.takes() is true.
- It can't build on the live Ballista. Its sockets json (assets/v66/ffx02/sockets/ballista.json) hangs FX under FAN_TILT_L/R + FX_THRUST_L/R. The live Hawk (assets/v66/craftw1/hawk-collision.json) has FX_THRUST_L/R and FAN_L/R but no FAN_TILT_L/R, so build() would fail and the torch stays (no harm, no gain).
- Fix path: either remap the two anchors' parents to FAN_L/R in a ballista_live.json (art-side check needed), or keep the torch.
- Decide row + date: PC row BALLISTA_FX (env on, look from behind incl. hover/flight, frame row), Tue 15 Dec by 14:00Z, after a socket remap I can build on request. If no remap is wanted, remove the flag + craft/hawk row Wed 16 Dec.
