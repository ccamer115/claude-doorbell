EDGECAPS_V68 Elephant, cloud material (Claude2, 8 Dec 2026). Fiction: a video game. Nothing here goes into the game tree.

Stub (the probe's): a project with the REAL fps/v58/vehicle_v58.gd (+ the hook line), fps/v61/veh/unstick.gd + loader.gd (95d),
fps/v66/elephantfix/toewedge.gd + data/v66/elephantfix/elephantfix.json, the collider glb
assets/official/UNSC/vehicles/n21_final_2026-11-24/elephant/vdmg01_r2_collision/M313_Elephant_R5d_COLLISION.glb, and this package's tree files.
  PT_REAL=1 REACH_UNSTICK_V61=on REACH_UNSTICKDEPTH_V68=on REACH_TOEWEDGE_V66=on REACH_EDGECAPS_V68=on|off \
    godot --headless --fixed-fps 60 --path <stub> --script res://tests/v68/edgecaps/probe_eleph_68.gd [-- ground=0,-0.15,0.03 ends=1]

Lab (how the caps were found): lab/lab_model.json = the 64 hulls of the collision glb in the model frame on a box ground (top y 0);
lab/edges_model.json = its sharp edges. tools/eleph_var.sh <variant> <ground_y>: eleph_caps.py (caps) -> cloud_tests/edge_sweep.gd (a body
pressed onto every sharp edge from 8 sides) -> lockwalk.gd (confirmed locks) -> whyblock.gd (walk-ins to each lock). grun.sh runs one from a
Godot project that has cloud_tests/ under res://tests/v68/edgecaps/.
tools/
  eleph_caps.py        the lab's first caps (15-cap "plan" form: skirts, gap fills, strut, WallEdge48)
  eleph_notch.py       the v3 additions on top: flags notch|block (track ends), bridge, ramp, rampp025 (panel 2.5 cm proud); veh_*.json
  eleph_lab_caps.py    a lab file + a caps file's shapes as layer-512 shapes (for eleph_clear.py)
  eleph_clear.py       NO INVISIBLE WALLS: how much nearer an upright body stops than on the drawn model (END, SIDE, RAMPSIDE lines) and
                       how far each cylinder stands proud (the 4 cm rule)
  eleph_endposes.py    adds the 224 "ends" spots per ride height to the pose file
  eleph_endfill.py, eleph_sponson.py   tried and dropped (NOTES_ELEPH.md section 5)
  eleph_data.py, eleph_world.py        the model-frame / world-frame helpers
  ship_check.sh        the shipped CRLF files in a fresh stub, on and off
  run_reds.sh          each v3 fix's own red
cloud_tests/  lab scripts (edge_sweep, lockwalk, whyblock) and the debug probes used to find the v3 causes (eleph_trace: one walk with
              contacts; eleph_overlap: overlap depth per shape; eleph_iso: one hull piece alone, a box wall in its place; eleph_colinfo)
variants/     vehicles_v68_shipped15.json (the 15-cap form, before the track-end walk-ins), veh_nr (end notches), veh_br (blocks, no bridge),
              veh_brb_v3_geometry (= the shipped file's geometry), veh_no<fix> (the shipped file minus one fix: the reds)
logs/
  lab/        caps off (app_model, lw_model, sw_model, why_*), the 15-cap plan form at 3 ride heights (*_plan_p48=1_*), clear_plan*.txt
  variants/   probe runs of the v3 steps: t_nr* (notches), t_br* (no bridge), t_brb* (= shipped), t_full_on / t_full_off (shipped, working stub)
  ship/       the shipped CRLF files in a fresh stub: ship_on (PASS), ship_off (FAIL); regr_e2_bare_on_0 = the E2 probe with this edgecaps.gd (PASS)
  reds/       red_no<fix>: each v3 fix taken out (CHECKS.txt 3)
  clear_v3.txt  eleph_clear.py on the shipped caps
