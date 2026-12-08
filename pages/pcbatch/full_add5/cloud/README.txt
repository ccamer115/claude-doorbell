EDGECAPS_V68 FULL ADD5 cloud material (Claude2, 8 Dec 2026). Fiction: a video game. NOT game files.
Stub: /home/user/w/edge/stube2_e2c_ship (the e2c ship stub: the REAL aboard.gd + loader.gd + edgecaps.gd + unstick.gd, the E2 collision file 69eb44ca;
its walk pieces equal TRB_E2_SCREENS_c's 61dfd390 file) with the 2 ADD5 tree files = the ship check (logs/ship).
lab/cocklab.gd   walks from cockpit starts (args yaw= tilt=px,rz at= starts= hd=a:b:step crouch=0|1|2 full=1 v=1); extends the probe
lab/cockpose.gd  8-direction test on a grid round a pose + what the capsule touches and how deep (bb=1: the touched piece's box)
lab/e2_bare_game_lab.gd  the bare game + craft tilt (craft_tilt_deg), CROUCH_H and CRAFT_BOB env (lab only)
lab/near_e2.py   walk/hull shapes near a box in a model dump (craft frame)
lab/run1.sh, ship5.sh  runners; vulture_add5_shelf25_tried.json = the r 0.025 variant (not shipped)
tools/patch_probe.py  FULL's probe_e2_68.gd (be40ef36) -> ADD5's (c38288ee)
logs/: cockpit_walks_FULLfile_summary.txt (every attempt to reproduce the hold), jamb_sweep_compare.txt (corner stops, 3 files),
  pose_grid/ (676 poses round the stop), p5_y0/ (the ADD5 probe on FULL's file = red, on ADD5's = green, yaw 0), headings48/ (ADD5 at 48 craft headings),
  ship/ (the exact package files: bare, desert path, reds), capproud_add5.txt (4 cm rule).
