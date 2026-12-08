EDGECAPS_V68 e2b, cloud material (Claude2, 8 Dec 2026). Fiction: a video game. Nothing here goes into the game tree.

Stub: e2's cloud/stub_game (EDGECAPS_V68_E2 package) with e2b's two tree files copied in. Godot 4.7.2:
  PT_REAL=1 REACH_EDGECAPS_V68=on|off godot --headless --fixed-fps 60 --path stub_game --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare yaw=<deg>
  desert path: add REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on and mode=desert
tools/
  e2b_variant.py   builds vulture_v68.json variants from e2's file: corner | trim | trimb | final (= the shipped e2b) | final_<flags> (noslant, sNN, notch, wfull, lip, bridge)
  capproud.py      how far each cylinder stands proud of the drawn walk shapes (and of drawn + fills); the 4 cm check
  e2b_yaws.sh      the probe at 48 craft headings (7.5 deg steps), 4 at a time; e2b_some.sh the same at listed headings
logs/
  headings_e2b/              the shipped file, fix on, 48 headings (final_on_<yaw>.log); final_on_352.5_zone.log = 352.5 again with the shipped probe
  headings_e2_delivered/     e2's file with the new probe, 48 headings (deliv2_on_<yaw>.log): wedge-zone locks at 8 of 48
  reds_and_ship/             e2b_off_<yaw> = fix off at 11 headings (+ ship_bare_off_0 = the 12th); e2b_ship_* = the shipped CRLF files in a fresh stub (bare 0/45 on/off, desert on/off)
  variants/                  variant runs at the headings that failed (noslant, nslip, noslant_bridge, s20, s28, s28_wfull, s28_notch) and the yaw-0 sweeps t_sweep_*.log
  first_final_with_t1_37/    the run before t1_37's fill was dropped (48 of 48 PASS; the walk test's end-seat route stopped 0.28 m short with it)
  fan_e2walk_e2b.log         the walk test on lab_e2_e2b.json (routes + 8,032 fan walks); fan_e2walk_e2_delivered.log = e2's for comparison
  capproud_e2b.txt / capproud_e2_delivered.txt   the 4 cm check on both files
variants/                    the variant json files (not to be folded)
lab_e2_e2b.json              the walk test's input (e2's door-fixed lab + e2b's fills and cylinders)
