# ENGOFFPAUSE (engoffpause_v70, ON): engines shut off stay off across a pause
Base: 11273cdc + v6 + v7a + ENGOFFCLEAR (../ENGOFFCLEAR_on_11273cdc_v7a.diff); apply this diff after it.
- Bug: engoff.gd drops the engine-off state after > 5 physics frames with no tick (Engine.get_physics_frames()), and physics frames keep counting
  while paused. So an Esc pause with the engines off turned them back on at unpause, and off() read false during the pause (rotors, plumes, sound).
- Fix: engoff's frame clock = physics frames minus frames spent paused (fps/v70/engoffpause/pausecount.gd, an always-processing node). Real gaps
  (get out, Z, seat switch) still drop the state after 5 live frames.
- Gauge tests/v70engoffpause/run.sh (real engoff.tick on the ENGOFFCLEAR stand-in): ON 5/5 (EP1 off through a 120-frame pause, EP2 still off after
  unpause, EP3 note still up, EP4 Space restarts, EP5 a real gap still drops). Red (-- red): EP1-EP3 FAIL. engoffclear gauge still GREEN (EC8 now:
  note up, engines off after a pause).
- Gates on v7a + ENGOFFCLEAR + this, all GREEN: swreg, hdr 214, swdoc, readers, gaugecov 227, u5scan, growscan, deadcode, covmap 247, playsafe 240.
- PLAY_SAFE: set "REACH_ENGOFFPAUSE_V70=off" (bat here = v7 + both engoff lines).
- PC row owed: in game, land a hover craft, hold Ctrl to engines off, Esc for 10 s, resume: engines stay off, Space restarts.
