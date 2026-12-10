# UNSTICKEXC v1 (E2WEDGE thread, 10 Dec 2026): unstick ignores floor touches, no new geometry

## Why
E2WEDGE v4 PC rows: every e2s1 set-down was under 5 mm deep against everything the player really collides with, with unstickdepth on and on floor true.
The cause: fps/v61/veh/unstick.gd's overlap test counted the player's COLLISION EXCEPTIONS. Aboard a walk-in craft, aboard.gd gives the player an
exception with the craft's solid outer shell (layer 4) and he walks on the walk floor inside it, so unstick always read him as "inside" the shell.
When he stalled 20 frames against a wall it set him down on the nearest spot clear of the shell (the +z 0.05-0.4 m pops).

## What (switch unstickexc_v68, default OFF; data/v61/veh.json flag or env REACH_UNSTICKEXC_V68=on|off)
- unstick._free skips the body's collision exceptions, the same bodies move_and_slide passes through.
- With the switch on, a floor stop counts as "inside" only if the overlap is deeper than TOUCH_EXC = 25 mm (the switch does this itself, so it works
  on trees that lack unstickdepth_v68). Why 25 mm and not 5: in the cloud bare probe, once the shell stopped counting, a crouched capsule's rounded top
  nicked the console-screen ledge 5-20 mm deep, and unstick then popped it (5 pops at 5 mm, 1 at 15 mm, 0 at 25 mm). HUNT-A1's real pin (~30 mm) is still caught.
- The E2WEDGE geometry is NOT needed for this. If u1 passes, I recommend dropping E2WEDGE (never fold vulture_e2wedge_v68.json).
- sdwatch WHO line (v5) now also prints `unstickexc_v68 on/off` and which collision-exception bodies the capsule overlaps.

## Apply (on x_pcbatch; x_v68fold2 untouched)
1. Back up to a LOCAL folder outside OneDrive (e.g. Experiments\backup\UNSTICKEXC_pre\): fps\v61\veh\unstick.gd, tests\v68\edgecaps\sdwatch_68.gd.
2. Check bases: unstick.gd 9d6da3a2 (if different, STOP and send its sha; do not copy), sdwatch_68.gd 0d7428df (E2WEDGE v4) or d1ddad70 (pre-v1).
3. Copy tree\ over x_pcbatch. sha256 (first 8; full list in SHA256.txt): unstick.gd cef3b6ae, sdwatch_68.gd 8a702ca1, unstickexc_68.gd 3f3460f1 (new).
   Leave the E2WEDGE v4 files as they are (the wedge add-on stays OFF unless a row turns it on).
4. Put back: restore the 2 backed-up files, delete tests\v68\edgecaps\unstickexc_68.gd.

## Rows (watchdog: u0/u3 2 min, desert 30 min. Desert = the e2s1 command line, REACH_E2HOLD_LOG=1, REACH_PARKHOLD_V68=on, REACH_ABOARDCRUSH_V68=on, REACH_E2WEDGE_V68=off unless listed)
Unit rows need REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on REACH_EDGECAPS_V68=on and
`godot --headless --path <tree> --script res://tests/v68/edgecaps/unstickexc_68.gd`.
| row | what | REACH_UNSTICKEXC_V68 | expect |
|---|---|---|---|
| u0 | unit gate | on | `UNSTICKEXC68: PASS ... 0 of 6`, exit 0 |
| u3 (red) | unit gate | off | `UNSTICKEXC68: FAIL ... 6 of 6`, exit 1 |
| u1 | desert e2s1, wedge OFF | on | PASS: SETDOWNS player in the verdict zones 0, ROUTES 23/23 both, LOCK 0, SWEEP 0, JAMB34C 0 |
| u2 | bare probe_e2_68 yaw=31 | on | PASS, unstick set-downs 0 (regression check) |
| red for u1 | (no rerun) | off | E2WEDGE v4 row w2d (wedge off, depth on) = 25 set-downs, same base |
Send back: u0/u3/u2 verdict lines; u1's SETDOWNS + verdict lines, plus every SETDOWN + WHO line in full if any.

## Cloud results (cloud/, stand-in craft; the stand-in never pinned before, so the desert row is the real test)
- unit: off FAIL 6/6 (red), on PASS 0/6.
- bare probe: off PASS 0 set-downs; on PASS 0 (two runs, craft jitter 1 and 2 cm); on + wedge PASS 0.
