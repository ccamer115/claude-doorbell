# Z3: PC ri_flyin "crash" row freezes at 300 m on main 50040a12; the cloud passed (13 Dec, cloud, measured)

## Verdict
The PC FAIL is the honest result. The cloud PASS was a rescue, not a crash. Flyhitch is NOT the cause: the same thing happens with and without it.

## Root cause (measured in the cloud on 50040a12, sunday_lan PLAY.bat env, real Rim v4 heights)
1. The crash row's setup teleports the craft from ~6.9 km up to 300 m AGL in the middle of flight.
2. On the next FlightPlane step, StallV69.travel (fps/v69/stallflight/stallflight.gd ~l.264) works out "real velocity" = (pos - last pos)/dt = about -393,000 m/s. It reads that as a contact and moves the craft to y = -6,189. That is below the exterior box (y -800).
3. The state guard sees out_of_bounds, stops the craft and calls safe_reset:
   - Cloud: the pad is clear, so the craft is put back on the pad (73, 45.7, -78) (FPS_STATE_RECOVERED). It "crashes" on the pad, so the row says PASS. That is a false pass.
   - PC: the pad is blocked (log "seat entry refused ... supports 3"), so safe_reset fails and state_guard calls `game.set_paused(true)`. That is the freeze: 300 m, speed 0, for 90 s. The RECOVERED pose in the PC log (-5526, 360.5, 5521) is last_good.
- With the flat stand-in heights the cloud row died at 1.5 s ("state down agl 22"), which was another false PASS (logs/z3_crash_flat.txt, logs/z3_crash_rim.txt).
- Game hazard, not only a test bug: any teleport in mid flight (test setup, state recovery, a net correction) is read as velocity.
- Second hazard (not fixed here, reported): when safe_reset fails, the state guard pauses the whole game. That is a soft lock.

## MammothGreybox compile error (Claude1's question, already answered)
It is at line 75 of the PC log during boot, about 1,200 lines before FLYIN. It breaks only factory_mammoth.gd. Fly-in runs normally. It is not the cause. A clean --import on the PC should clear it.

## Fix 1: stalltp_v70 (ON in data, red env REACH_STALLTP_V70=off)
- `stalltp_v70_on_50040a12.diff` adds data/v70/stalltp.json (tp_min_m 30, tp_k 4) and fps/v70/stalltp/stalltp.gd. In stallflight.travel, a move bigger than max(30 m, 4 x speed x dt) counts as a teleport, and kept velocity is used instead of being read as a contact.
- Gauge: tests/v69flyin/ri_flyin.gd crash row now FAILS if the state guard rescued the craft (FPS_STATE_RECOVERED). That closes the false-pass hole.
- Results:
  - Crash row, ON: PASS "crash-dead after 4.4 s, on foot, 14 m from wreck, guard rescues 0".
  - Crash row, env off: FAIL (rescue 1).
  - Other ri_flyin rows with ON: start PASS (879 m in 5 s), high PASS (down 2,353 m, 0 jumps, 0 stops), land PASS, cap PASS.
- stallflight logic gauge, sabre: unit, off, handsoff, dive, climb, nostop, topspeed, nohelp and boost PASS. transition FAILS TRANS-CARRY with stalltp both ON and OFF, so it predates this change (worth a separate look). drawbridge SKIP (no plane mode).
- No flight assist is added (FLIGHT RULE kept): only a teleport is ignored. Real speed is unchanged.
- Applies clean on v3+main (tJ tree) and on the cut test tree (v3+main+N1+J8+M4).

## Fix 2: flyhitch_v70 switch (the switch flyhitch landed without)
- `flyhitch_v70_on_50040a12.diff` adds data/v70/flyhitch.json (ON) and fps/v70/flyhitch/flyhitch.gd. It gates flyin.gd `_warp` (static place) and `_resync_parked`. Off = the old plain teleports with no resync (same as REACH_FLYIN_CONTROL=sweep).
- Gauge tests/v70flyhitch/ri_flyhitch.gd:
  - ON: PASS (max 150 pairs, first frame 50 ms).
  - env off: FAIL (549,832 pairs, first frame 382 ms).
- Fly-in start row PASS in both.

`Z3_both_on_50040a12.diff` = both fixes together.

## PLAY_SAFE lines
    set "REACH_STALLTP_V70=off"
    set "REACH_FLYHITCH_V70=off"

## PC rows owed
1. ri_flyin --row=crash on 50040a12 + stalltp diff, G16b env. Expect PASS and no FPS_STATE_RECOVERED in the log. Red: REACH_STALLTP_V70=off -> FAIL.
2. ri_flyhitch on + off (red).
3. Re-import once to clear MammothGreybox.

Base: 8d973774 + 895bbfae + be98dcaf + 50040a12 delta (cloud tree ~/w/tZ). Fiction: a video game.
