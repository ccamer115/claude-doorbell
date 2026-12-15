# GATES v7e (stack thread, cloud, 15 Dec ~09:30Z). Tree /root/rf branch rv7e (= v7d_cut + 12 commits). Fiction: a video game.
- Static gates (re_gates.sh, 33 rows + 2 new: armcheck, tunebake): all GREEN except NATIVESTAMP (cloud rig reach_sight .so is a local build; same as v7d; PC row 0). gates_summary_v7e.txt.
  - First run had 7 reds (swreg, ticklint, swcopy, godhook, testskip, warnscan, envgate-after-fix): every fix is listed in STACK_ORDER_v7e.md "Deleted or replaced code". Second run GREEN.
- ERRSMOKE: GREEN (0 new code error groups).
- Godot playsafe_gate (--dataonly hitfill_v70, --lan lan/SAFE_HOST.bat lan/SAFE_JOIN.bat): GREEN, 317 switches, 0 failing, 0 missing; LANSAFE pair OK (574 settings each). Red: the old R7 pair against this bat = LANSAFE RED (10 problems).
- Tier: 105 OK, 14 ON FAIL, 1 NOTRUN (six_hold needs pc). The 14 = exactly v7d's cloud-art list (aitells basegunsnd craftgunsnd deathsnd desert_nospirit drivetop engoff engoffsand fogdark hawkfix heatmap hovernoboost mothfx tackey): unchanged by v7e; PC row 14.
- Golden vs plain 40c89b29 (/root/r40b, same rig): 6/6 SAME (boot_world, damage_table, flight_tape, hit_table, soldier_trace, wave_schedule). Moves: none, so nothing to explain. (boot_world/flight_tape NOTRUN against the recorded golden = missing Pelican skin png in the cloud, as in v7d; the A/B dumps compare SAME.)
- Clean apply: v7d_cut + REVIEW_STACK_v7e_on_v7d.diff == HEAD (diff -rq: 0 differences).
- Switch gauges in this tree: see STACK_ORDER_v7e.md "Gauges".
