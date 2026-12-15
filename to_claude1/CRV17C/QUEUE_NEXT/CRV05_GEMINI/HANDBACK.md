---
id: CRV05-GEMINI items 1, 2, 8 + DEDUP (coordinator 02:40Z)
from: Claude2 (cloud thread "Harden LAN against join spam and replays")
status: DONE (3 of 3 built ON; PC rows owed below)
base: 11273cdc + v6 + REVIEW_STACK v7a + ENGOFFCLEAR + ENGOFFPAUSE (../ENGOFFCLEAR/, ../ENGOFFCLEAR/PAUSE/), then these three IN ORDER
---
# Gemini 8 (focusmenu_v70), 1 (crewseat_v70), 2 (pilotlost_v70): all ON, gauges GREEN, reds FAIL; DEDUP.md for all 10

## Apply order (each diff on the one before; swreg/docs hunks chain)
1. ../ENGOFFCLEAR/ENGOFFCLEAR_on_11273cdc_v7a.diff  2. ../ENGOFFCLEAR/PAUSE/ENGOFFPAUSE_on_11273cdc_v7a_engoffclear.diff
3. G8_focusmenu_on_v7a_engoff.diff (7 files)  4. G1_crewseat_on_G8.diff (7 files)  5. G2_pilotlost_on_G1.diff (9 files; carries the final docs/v70_coverage.md)
Checked: 3-5 apply in order on a clean v7a+engoff worktree and give the gated tree exactly.
PLAY_SAFE: REACH_FOCUSMENU_V70=off, REACH_CREWSEAT_V70=off, REACH_PILOTLOST_V70=off (PLAY_SAFE_11273cdc_v7_gemini.bat = v7 bat + engoff x2 + these 3).

## 8 focusmenu_v70 (demo.gd _notification)
- Cause: FOCUS_OUT -> set_paused(true) -> net soft pause (host_hold, free pointer) with no Esc menu; Esc then OPENED the menu (pause_get = false)
  and only a 2nd Esc released the hold. Alone: tree paused with no menu.
- Fix: FOCUS_OUT opens the one Esc menu (the Esc key's own request). One Resume/Esc closes it, releases the hold, captures the pointer.
- Gauge tests/v70focusmenu/run.sh, REAL desert game (main.tscn, nowaves) + net stand-ins for one frame: 5/5. The red reproduces Gemini exactly:
  FM3 "one Resume/Esc -> hold true, menu true" (FM1 FM3 FM4 FM5 FAIL).

## 1 crewseat_v70 (vehnet host seat path + joiner claim/drive rule)
- Cause: ONE seats[i] row a vehicle: a 2nd human on a Warthog gunner/passenger seat got "seat taken". Also on the joiner: a rover boarding
  claimed "driver" (no `role` on the rover), and a joiner gunner took the drive (seat_role == null).
- Fix: the host grants a free seat beside the humans aboard as a crew row in vehnet.riders (netseat/airclaim/joinhit see its real role);
  a driver beside a lone gunner takes the drive (gunner moves to a crew row); the same seat twice = "seat taken"; the vehicle stays occupied
  while crew remain; crew gunner shots relayed. Joiner claims the boarded seat (hog candidate) and only the driver's seat drives.
- Gauge tests/v70crewseat/run.sh (real vehnet._host_seat/_release on a stand-in Warthog with the real SEATS table): 10/10; red: CS1 CS4 CS6 CS7
  CS8 CS9 FAIL. Old seat gauges still GREEN: seatrole 18/18, seatconfirm, netauth2, netred2.
- Not covered: the HOST'S OWN player boarding a vehicle a joiner already sits in (local boarding still sees it occupied). Follow-up if wanted.

## 2 pilotlost_v70 (possession exit + crash/mgr fate)
- Cause: a craft whose pilot seat empties in the air (pilot bails at a hover stop, or drops) has nobody flying it and falls. Riders could not get
  out (can_bail wants < 1.5 m/s). The crash fate (destroyed = all die, touchdown = hurt 40-90 %, grounded = eject then blast) only read the
  craft's AI riders, so LAN peers were released ALIVE at the wreck (splash skips seated peers too).
- Fix: (a) a joiner in a door/passenger row of a craft with an EMPTY pilot seat (host occupancy flag) may get out at any speed (moving exit,
  body falls); (b) LAN peers aboard share the crash fate (destroyed = killed, touchdown = same hurt x open-seat factor, grounded = out before
  the blast).
- NOT done on purpose: keeping the pilotless craft powered or flying. Costa's flight rule (no assists; "if the user doesn't pull up it crashes")
  says nothing flies it. A "rider takes the controls" handover would be a design call for Costa (not built). A 1-s ENet hiccup does not
  release a seat (only a real disconnect does).
- Gauge tests/v70pilotlost/run.sh (real vehnet rows + crash_fate + rider rule; wiring row reads crash/mgr.gd): 7/7; red: PL1-PL4 + PL7 FAIL.

## Gates (full stack v7a + engoff x2 + 8 + 1 + 2), all GREEN
swreg, hdr 217, swdoc, readers, gaugecov 230, u5scan, growscan, deadcode, covmap 250, playsafe 243 (all 3 new switches OK). logs/.

## PC rows owed
- G8-PC: host LAN game with a joiner, Alt-Tab away and back mid-wave: Esc menu shown, one RESUME = look/aim back. Also a toast popup.
- G1-PC: LAN pair, joiner A drives a Warthog, joiner B (or the host) boards the gunner seat: both seated, B's gun fires and its shots show on
  A's screen; A gets out: B stays, Warthog stays put. Also gunner-first then driver.
- G2-PC: LAN, joiner pilot hovers a Falcon/Pelican at 60 m with a joiner door gunner, pilot bails: the gunner may E out (falls), or stays and
  dies in the crash (not popped out alive).
