#!/usr/bin/env python3
"""COBRAFIX v6 (Claude1, 10 Dec 2026): tests/cobralock/probe_cobra.gd skips Cobras that survival put away.

Cause (found in the cloud on the V68 fold2 tree): with REACH_SURVIVAL_V67=on (the V68 PLAY bat), desert_game_node._clear_rows_v67()
puts every motor-pool vehicle away at (2400+30n, ground, 2400+..) : hidden, collision layer/mask 0, PROCESS_MODE_DISABLED, meta rows_cleared_v67.
The Cobra lands at (2610, 75.8, 2400) flat over a 13 deg slope, 1.7-3.3 m above the sand. Nothing ticks it, so its velocity reading is frozen at
(0,-0.2,0) (the 'creep': its position never changes), its wheel rays (1.8 m) never reach the sand, so can_exit_at_rest is false -> may_board false
-> "Seat unavailable; stop / land first". Not a physics creep; the probe was boarding a put-away vehicle.

Fix: the Cobra rows run with REACH_SURVIVAL_V67=off (row env, see APPLY.md). This patch adds a fail-fast so the probe never again tries a put-away
Cobra: it prefers a Cobra without rows_cleared_v67, and if only put-away ones exist it FAILs COBRA-BOARD at once with the reason.
Usage: python patch_cobrafix_v6.py <source dir> [--check]. Idempotent. Fiction: a video game.
"""
import sys, pathlib
src = pathlib.Path(sys.argv[1]); check = "--check" in sys.argv
p = src / "tests/cobralock/probe_cobra.gd"
s = p.read_text(encoding="utf-8")
MARK = "COBRAFIX v6"
if MARK in s:
    print("COBRAFIX-V6: already applied"); sys.exit(0)
old = '''	for vv in game.veh58:
		if is_instance_valid(vv) and String(vv.get("actor_id")) == "cobra":
			v = vv
'''
new = '''	var put_away := 0   # COBRAFIX v6: survival_v67 puts the motor pool away (hidden, no collision, not processed, meta rows_cleared_v67): never board one of those
	for vv in game.veh58:
		if is_instance_valid(vv) and String(vv.get("actor_id")) == "cobra":
			if vv.has_meta("rows_cleared_v67"):
				put_away += 1
				continue
			v = vv
	if v == null and put_away > 0:
		_check("COBRA-BOARD", false, "COBRAFIX v6: every Cobra (%d) was put away by survival (rows_cleared_v67); run this row with REACH_SURVIVAL_V67=off" % put_away)
		quit(1)
		return
'''
if s.count(old) != 1:
    print("COBRAFIX-V6: FAIL anchor not found once (%d)" % s.count(old)); sys.exit(2)
if check:
    print("COBRAFIX-V6: check OK (anchor found)"); sys.exit(0)
p.write_text(s.replace(old, new), encoding="utf-8")
print("COBRAFIX-V6: applied")
