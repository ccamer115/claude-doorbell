EDGECAPS_V68 e2c, cloud material (Claude2, 8 Dec 2026). Fiction: a video game. Nothing here goes into the game tree.

Stub: e2b's stub (e2's cloud/stub_game + e2b's files) with e2c's two tree files copied in. Godot 4.7.2:
  PT_REAL=1 REACH_EDGECAPS_V68=on|off godot --headless --fixed-fps 60 --path stub_game --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare yaw=<deg>
  desert path: add REACH_CRAFTW1_V66=on REACH_CRAFTW1_ROSTER_V66=on REACH_CRAFTW1_WALK_V66=on and mode=desert
tools/
  e2c_variant.py   builds vulture_v68.json variants from e2b's file: flags gap, slab, seats, pilotfill, plateedge, rampcorner, nookfill, srNN (seat
                   cylinder radius, cm), slrNN (slab cylinder radius). The shipped file = gap,slab,seats,sr02,slr02,rampcorner,nookfill
  capproud.py      how far each cylinder stands proud of the drawn walk shapes (and of drawn + fills); the 4 cm check
  e2_lab_fix.py    the walk test's lab: e2's door-fixed lab + a file's fills and cylinders
  e2b_yaws.sh      the probe at 48 craft headings (7.5 deg steps), 4 at a time; e2c_reds.sh the same at 12 headings (0, 30 .. 330)
  e2c_sum.py       sums a tag's logs: PASS / FAIL count and the locks per verdict zone
  reds_queue.sh, v8reds.sh, ship_queue.sh   the queues that ran the reds and the shipped-file check
variants/   the variant json files (not to be folded). vulture_e2c_v8.json = the shipped geometry (the shipped file differs only in one "why" text)
  v5 = v6 without rampcorner; v6 = v7 without nookfill; v7 = v8 + pilotfill + plateedge; e2c7_no* = v7 minus one; e2c8_no* = v8 minus one;
  nogap / noslab = v6 minus one; sr02 / v3 / v4 = the first tries (one gap piece; slab r 0.04; pilot fill)
logs/
  headings_e2c_v8/       the shipped geometry, fix on, 48 headings: PASS 48 of 48
  reds/                  e2c_v6_off = fix off (12 headings); e2c_e2bfile_on = e2b's file with this probe; e2c_no<fix> / e2c8_no<fix> = each fix's red;
                         e2c_nopilotfill / e2c_noplateedge = the two dropped fixes (never failed); e2c8_nonook stopped after its first FAIL (67.5)
  variants/              v5, v6, v7 at 48 headings; the first tries (yaw_sr02, yaw_v3, yaw_v4); single-heading checks
  ship/                  the shipped CRLF files in a fresh stub: bare on/off at 0 and 45 deg, desert path on/off
  fan_e2walk_e2c.log     the walk test on lab_e2_e2c.json (23 routes + 8,032 fan walks); fan_e2walk_e2c_v7.log = v7's
  capproud_e2c.txt       the 4 cm check on the shipped geometry
lab_e2_e2c.json          the walk test's input
