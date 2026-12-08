EDGECAPS_V68 E2, cloud material (Claude2, 8 Dec 2026). Fiction: a video game. Nothing here goes into the game tree.

probe_yaw/   the probe (tree/tests/v68/edgecaps/probe_e2_68.gd) in the stub game, one log per craft heading (yaw 0, 15, ... 345).
             Prefix = which vulture_v68.json was in the stub:
               cyl_on_*, cyl_off_*   THE DELIVERED FILE (door split + slot fill + 9 true cylinders), switch on / off (the red). 24 + 24.
               cyl_*_desertpath      the probe's desert path in the stub (mode=desert), on / off.
               final2_on_*           v4: slot fill + 12-sided tubes + 12-sided console and jamb posts (5 of 24 headings locked).
               final_on_*, final_off_*, final_*_desertpath   v3: slot fill + 12-sided wedge tubes (1 of 24 locked; 27-walk probe).
               block_tube_*          v3 as a lab arm before the probe got the variant walks.
               block_*               v2: door split + slot fill (1 of 27 + the 45 deg -x slide lock).
               on_*, off_*           v1: door split + 12-sided console posts (4 of 13 locked), and the caps-off runs of that probe version.
logs/        e2v2_<arm>.log = the walk test (cloud_tests/e2walk.gd, routes + fan, real unstick, about 8,000 walks):
               ground = caps off (the game today); doorfix; posts (v1); block (v2); blocktube (v3); final2 (v4); cyl = the delivered fix.
               ground_nudge / ground_fanwho = caps off with the locking walks printed; ground_unstickexc = the unstick lab arm (section 6).
             e2fan_*.log, e2walk_fan.log, e2walk_routes*.log, e2r_lab_*.log = the first, smaller fan runs (about 2,300 walks).
             e2probe_*.log = earlier probe versions (fewer lock walks; REACH_M 0.25: the desert "crouched 22 of 23" there is the 1 cm
               seat-reach miss fixed by REACH_M 0.3). e2probe_crlf_on/off = the shipped CRLF tree files in a fresh stub (final file).
             e2_sw.log / e2_lw.log / e2_app.log / e2app*.log = the outside edge sweep of the model dump (3,543 spots, 0 confirmed).
             patcher_checks.log = the hook patcher on LF and CRLF copies, and its red (doubled anchor, rc 2).
             capfile_rebuild.log = vulture_v68.json rebuilt byte for byte from the laptop's collision file.
labs/        dump_e2.json (the model-only dump + ground) and lab_e2_<arm>.json (the walk test's inputs per arm).
inputs/      the builder inputs (door split, slot fill, posts, widen pieces) and the laptop's input hash list.
caps_variants/  vulture_v68.json files of v1-v4 (not to be folded).
stub_game/   the stub project the probe runs in (README inside). Godot 4.7.2:
               PT_REAL=1 REACH_EDGECAPS_V68=on godot --headless --fixed-fps 60 --path stub_game --script res://tests/v68/edgecaps/probe_e2_68.gd -- mode=bare yaw=0
