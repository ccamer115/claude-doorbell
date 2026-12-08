extends SceneTree

## V36 A7 — OLDMODEL: WITH EVERY RULE 18 FLAG BACK AT ITS V35 VALUE, ONE FIXTURE
## REPRODUCES ITS V35 HASH EXACTLY. That is the proof the change is contained.
##
##   godot --headless --path . --script res://tests/operational/test_old_model.gd
##   ... -- --self-test     the flags left at the FILE's values (the V36 model): HASH red once any flag is V36
##
## V37 A8 — THE SECOND ARM (V37 Rule 18): every flag V37 added set back to its
## V36 value (`CombatModel.force_v36()`, the file's `v36` block) and every golden
## battle fixture must reproduce V36's hash exactly (the six below; `live`'s V36
## arm is `test_live_fixture.gd -- --force-v36`, OLDMODEL-LIVE). V36's own
## seven flags stay at their V36 values for this arm, and the V35 arm above
## still sets EVERY flag (V37's included, at their `v35` values) back to V35.
## FLAGS36: every flag the file names that V36 did not have carries a `v36`
## value. The self-test (flags left at the file's values) reddens both arms.
##
## `CombatModel.force_v35()` puts every flag in `data/combat/model.json` back to
## its `v35` value in memory before the battle is built; `venator` (the
## Venator-vs-Lucrehulk bench, V35 close) and `siege` (a station, craft, three
## hull classes: A review) then run to their ends and each state hash
## (headless_battle's own) must be V35's. The flag table and which flags the
## file has flipped are printed. FLAGS asserts every flag the file names has a
## `v35` value (a flag with no way back is not a Rule 18 flag); NAMES asserts
## every `CombatModel.flag("x")` / `force("x"` under sim/ names a flag in the
## file and every flag in the file is read somewhere under sim/ (a mistyped
## name would only push_error and run the V35 branch silently: A review).
##
## V44 (S-2026-10-11, kickoff §2.5; V43's NEW red) — THE FLAGS KEPT OUTSIDE
## model.json. V43 turned `flak_v43` on, and it lives in its own file
## (data/combat/flak_v43.json), so force_v35()/force_v36() never reached it and
## both replays moved (OLDMODEL red in V43's gate). Every Rule 18 flag kept in
## another file is now put back to its pre-V37 value too, through its own
## reader's `force_*` (PUTBACK below), before both arms, and reset after.
##   OUTSIDE  every flag a data file declares in a top-level "flags" block
##            (and every key PUTBACK names) has a row in PUTBACK whose reader
##            and method exist: a new flag in its own file with no way back
##            turns this red instead of moving the replays two hours into a gate.
##   ... -- --self-test-outside   the control: fighters_real_v44's row dropped from PUTBACK
##            (X5: was flak_v43's; flak is off by default since X5, real fighters on).
##            OUTSIDE and the replays it moves must go red.

const HB := preload("res://tools/headless_battle.gd")
const FIXED_DT := 1.0 / 60.0
## V45 B11 (lead, D-V45-29; hash events 5 and 6): the four Outpost boards (X4-R2: the slipways retired) and the
## live fixture's platform ring (Rule 6) changed as DATA, which no flag puts back, so the V35/V36-flag replays were
## re-recorded on V45's data (docs/notes/v45/HASH_EVENTS.md). They are no longer V35's/V36's own values: the arms
## still prove every flag's put-back path reproduces a fixed replay.
## V46 B11 (lead, D-V46-23; hash events 3 and 4): the Paris / Acclamator / Venator socket rebinds (B5a, the accepted
## 12 Oct metadata) and the flak removal (B9) changed the fixtures as DATA, which no flag puts back, so the V35/V36-flag
## replays were re-recorded on V46's data (docs/notes/v46/HASH_EVENTS.md). They are no longer V35's/V36's own values: the
## arms still prove every flag's put-back path reproduces a fixed replay.
const V35_VENATOR := "a31fed98d0a6c8d7"
const V35_SIEGE := "71024b3f874a55e6"
## V36's close (tools/golden.txt at 4b04e81; docs/notes/v37_baseline/hashes_v36_close.txt)
const V36_HASHES := {"main": "ba38653a01a18fff", "duel": "5b687b1fc1a73be9", "screen": "5e52e8471a7ad8ab",
	"siege": "9fff8c757defd62f", "tyrant": "9f6c467b2af37c0f", "venator": "df40dcd306407baf"}
## V36's seven flags (the V35 arm's): everything else in the file is V37's.
const V36_FLAG_NAMES := ["flux_charge", "shield_model", "damage_model", "weapon_model", "blast_model",
	"friendly_fire", "station_collision"]

## V44: Rule 18 flags kept outside data/combat/model.json, and the call that
## puts each back to the value it had before it existed (V42 or older is V35's
## and V36's behaviour for all of them). Readers are loaded by path, so a row
## whose reader is missing is a named red, not a parse error.
const PUTBACK := [
	# V54 lane WEAPONS (S-2026-10-29-V54, L1): Costa's 29 Oct numbers (data/combat/weapons_v54.json, nine switches, one put-back); every battle fixture CAN see the guns' reach, refire and damage, the shield recharge and the shield stat
	{"keys": ["cis_refire_v54", "unsc_match_v54", "coilgun_burst_v54", "range_x2_v54", "mac_ladder_v54", "dps_half_v54", "shield_regen_tenth_v54", "knockback_heavy_only_v54", "shield_bubble_v54", "contact_radius_v54", "cis_pd_v54"], "reader": "res://sim/operational/weapons/v54/loader.gd", "back": "force_v53", "reset": "reset"},
	# V55 lane COMBAT (S-2026-10-30-V55, L3): the battle timer + two-rate shields, launcher range x2, the siege cannon at 28,000, the rapid laser's hull fallback (data/combat/weapons_v55.json, four switches, one put-back); the fixtures CAN see all four
	{"keys": ["shield_two_rate_v55", "range_x2_launchers_v55", "siege_range_v55", "cis_pd_hull_v55"], "reader": "res://sim/operational/weapons/v55/loader.gd", "back": "force_v54", "reset": "reset"},
	# V56 lane COMBATFIX (S-2026-11-01-V56, L7): the bench battle, the Citadel's placed heading, the projector lance, Archer and pulse-laser point defence, the 12 px weapon-art floor (data/combat/combatfix_v56.json, six switches, one put-back). A battle replay CAN see archer_pd_v56 and pulse_pd_v56 (a Covenant fight; an Archer meeting point defence); the other four are bench, placement or draw only (no replay reaches them) and ride the same put-back
	{"keys": ["bench_battle_v56", "citadel_rot_v56", "beam_reach_v56", "archer_pd_v56", "pulse_pd_v56", "draw_min_12_v56"], "reader": "res://sim/operational/weapons/v56_combatfix/loader.gd", "back": "force_v551", "reset": "reset"},
	# V56_1 lane B (S-2026-11-03-OVERNIGHT): every gun family at k = 0.6 (shots_k_v561: a battle replay CAN see it, so the replays move with it on) and the slider's live copy (shots_live_v561: bench only, no replay reaches it) (data/combat/shots_v561.json, two switches, one put-back)
	{"keys": ["shots_k_v561", "shots_live_v561"], "reader": "res://sim/operational/weapons/shots_v561/loader.gd", "back": "force_v56", "reset": "reset"},
	{"keys": ["flak_v43"], "reader": "res://sim/operational/combat/flak/loader.gd", "back": "force_v42", "reset": "reset"},
	{"keys": ["owners_v42"], "reader": "res://sim/common/owners/loader.gd", "back": "force_v41_1", "reset": "reset"},
	{"keys": ["fleets_v43"], "reader": "res://sim/common/fleets/loader.gd", "back": "force_v42", "reset": "reset"},
	{"keys": ["fighters_real_v44"], "reader": "res://sim/operational/craft/loader.gd", "back": "force_v43", "reset": "reset"},
	{"keys": ["fighter_swarm_x5"], "reader": "res://sim/operational/craft/swarm/loader.gd", "back": "force_v44_1", "reset": "reset"},   ## X5: the swarm (acts only on a board with rocks; no replay has one)
	{"keys": ["craft_hull_x5"], "reader": "res://sim/operational/craft/tuning/loader.gd", "back": "force_v44_1", "reset": "reset"},   ## X5b: strike-craft hull x2
	{"keys": ["asteroid_sight_x", "asteroid_sight_smooth", "stations_clear_sight", "sensor_ratio"], "reader": "res://sim/operational/sensors/loader.gd", "back": "force_v43", "reset": "reset"},
	# X2 (S-2026-10-11-X2): fleet move orders, data/pathing/x2.json
	{"keys": ["fleet_moves_x2", "station_flythru_v45"], "reader": "res://sim/common/pathing/loader.gd", "back": "force_v44_1", "reset": "reset"},   ## V45 B6: the fly-through (R-X1-4) shares X2's loader and its v44_1 block
	# V46 B7 (lead, S-2026-10-12-V46): the Warm Graphite v4.2 SIM HOOK (B7B-G4): with the flag on the sim's rock pieces and
	# circles are the package's, so a replay CAN see it; the row moves here from EXEMPT (D-V46-14).
	{"keys": ["asteroids_wg4"], "reader": "res://sim/operational/environment/asteroid_art/loader.gd", "back": "force_v44_1", "reset": "reset"},
	# V46 BX (lead wires; lane H): X10 relations, data/strategic/relations.json. No replay can see either switch (every
	# fixture's sides are stand-ins, so every consumer takes V45's fallback); the row is the way back.
	{"keys": ["relations_x10", "relations_drift"], "reader": "res://sim/common/relations/loader.gd", "back": "force_v45", "reset": "reset"},
	# V46 B3 (lead wires; lane C): P5's AI approach through X2's planner and P6's start-system station owners
	# (data/pathing/x2.json `v45` block).
	{"keys": ["ai_planner_x2", "start_stations_owned"], "reader": "res://sim/common/pathing/loader.gd", "back": "force_v45", "reset": "reset"},
	# X11 (S-2026-10-12-X11): the breakup (pieces, pooled scrap), data/breakup/breakup_x11.json; `v45` puts V45 back
	{"keys": ["breakup_x11"], "reader": "res://sim/operational/breakup/loader.gd", "back": "force_v45", "reset": "reset"},
	# X13 (S-2026-10-15-X13): the death script (momentum, damage-weighted seams, timed beats, lifetime), data/deaths/deaths_x13.json; `v46_1` puts the base back
	# V48 B9 (lane REDSE, D-V48-REDSE-01): X22's `astra_fx06b_x22` lives in the same file and its `v46_1` block; force_v46_1() puts both back
	{"keys": ["deaths_x13", "astra_fx06b_x22", "cis_fractures_cis02"], "reader": "res://sim/operational/deaths/loader.gd", "back": "force_v46_1", "reset": "reset"},
	# X15 (S-2026-10-17-X15): salvage for real (yards, tugs, towing, payouts), data/economy/salvage.json; `v47_1` puts the base back
	{"keys": ["salvage_x15"], "reader": "res://sim/operational/salvage/loader.gd", "back": "force_v47_1", "reset": "reset"},
	# V49 lane SALVAGE (S-2026-10-18-V49, B7): the tug fixes (R-P48-14, 16, 17) and the SAL-02 / FX-06 C binding, same file, its `v48` block
	{"keys": ["tugs_v49", "salvage_fx_v49"], "reader": "res://sim/operational/salvage/loader.gd", "back": "force_v48", "reset": "reset"},
	# V51 lane SALVAGE (S-2026-10-23-V51, L3): tugs retreat to their yard (R-T7-9) and route round hulls and loose pieces (R-P50-6), same file, its `v50` block
	{"keys": ["tugs_home_v51", "tug_route_v51"], "reader": "res://sim/operational/salvage/loader.gd", "back": "force_v50", "reset": "reset"},
	# V52 lane SALVAGE (S-2026-10-25-V52, L6): the junkyard's 5 drop-off slots (R-P51-16, sim) and delivered pieces at zoom (R-P51-15, presentation), same file, its `v51` block
	{"keys": ["junk_slots_v52", "wreck_zoom_v52"], "reader": "res://sim/operational/salvage/loader.gd", "back": "force_v51_back", "reset": "reset"},
	# V53 lane TRAVEL (S-2026-10-28-V53, L4): the turn-back bug, facing first and attack jumps, data/movement/travel_v53.json `v52` block. A battle replay
	# CAN see two of them (face_first_v53 turns a charging hull and waits; attack_jump_v53 starts a jump from a focus order), so the row is the way back.
	{"keys": ["watched_trip_v53", "face_first_v53", "attack_jump_v53"], "reader": "res://sim/operational/movement/travel_v53/loader.gd", "back": "force_v52", "reset": "reset"},
	# V54 lane TRAVEL (S-2026-10-29-V54, L5): adopt-on-order, the stopped-clock trip, converge, face first / attack jump ON, the admiral's anchor; data/movement/travel_v54.json `v53` block.
	# A battle replay can see converge_v54 (a micro-jump of separate hulls), face_first_v54 / attack_jump_v54 (V53's loader asks them too) and anchor_follow_v54 (a jump moves the admiral's anchor), so the row is here.
	{"keys": ["adopt_on_order_v54", "trip_open_v54", "converge_v54", "face_first_v54", "attack_jump_v54", "anchor_follow_v54", "attack_land_v54"], "reader": "res://sim/operational/movement/travel_v54/loader.gd", "back": "force_v53", "reset": "reset"},
	# V55 lane TRAVEL (S-2026-10-30-V55, L1): the admiral's leash leaves a spooling hull alone (jump_hold_v55), the route search prices a jump (route_jump_v55), the attack jump counts a carrier's craft
	# (craft_reach_v55), the jump area is 2,600 u (jump_area_v55); data/movement/travel_v55.json `v54` block. A battle replay CAN see jump_hold_v55 (X7's leash) and craft_reach_v55 (the attack jump), so the row is here.
	{"keys": ["jump_hold_v55", "route_jump_v55", "craft_reach_v55", "jump_area_v55", "trip_estimate_v55"], "reader": "res://sim/operational/movement/travel_v55/loader.gd", "back": "force_v54", "reset": "reset"},
	# V55 lane ORDERS (S-2026-10-30-V55, L2): the right-click jump, the Shift queue, guard and screen; data/orders/orders_v55.json `v54` block. No golden fixture posts a right-click, a q_append, a guard or a screen order,
	# but a battle replay CAN see them (the order log carries the kinds), so the row is the way back.
	{"keys": ["rclick_jump_v55", "shift_queue_v55", "guard_screen_v55"], "reader": "res://sim/operational/orders_v55/loader.gd", "back": "force_v54", "reset": "reset"},
	# V55_1 lane DOOR (S-2026-10-31-V551, L1): the order door and the destination record, data/orders/order_door_v551.json `v55` block. No golden fixture posts a decorated order (battle_view._post_order
	# is the only decorator) and the map's door is campaign-level, so no battle replay can see it; the row is the way back.
	{"keys": ["order_door_v551"], "reader": "res://sim/common/orders_v551/loader.gd", "back": "force_v55", "reset": "reset"},
	# V55_1 lane FLEETINFO (S-2026-10-31-V551, L11): over command takes the admiral's buffs (a fleet over its cap), PD ships guard their fleet's biggest ship by default, the Always show health bars row;
	# data/orders/fleetinfo_v551.json `v55` block. A battle replay CAN see the first two (the hulls' x7_rank, the guard_screen_v55 records), so the row is the way back.
	{"keys": ["over_command_v551", "guard_default_v551", "health_bars_setting_v551", "guard_spread_v551"], "reader": "res://sim/operational/fleetinfo_v551/loader.gd", "back": "force_v55", "reset": "reset"},
	# V56 lane GUARD (S-2026-11-01-V56, L1): standing guard / screen, the spread, the close station, plays beat the default guard, the Raider picket, fleet pace in the fine and the coarse model;
	# data/orders/guard_v56.json `v551` block. A battle replay CAN see all of them (guard records, a fleet closing speed, the coarse closing speed), so the row is the way back.
	{"keys": ["guard_standing_v56", "guard_spread_v56", "guard_close_v56", "play_beats_default_v56", "raider_picket_v56", "fleet_pace_v56", "coarse_pace_v56"], "reader": "res://sim/operational/guard_v56/loader.gd", "back": "force_v551", "reset": "reset"},
	# V56_1 lane A (S-2026-11-03-OVERNIGHT): guards stand off the ward, Archer-pod Hunters stand off, an Archer salvo holds for a friendly hull in its arc, a micro-jump lands far enough out for the shields to refill, a capital takes no default guard;
	# data/orders/lane_a_v561.json `v56` block. A battle replay CAN see all five (a guard station, a Halberd's band, an Archer pod's trigger, a jump landing, a default guard), so the row is the way back.
	{"keys": ["guard_room_v561", "standoff_v561", "arc_clear_v561", "jump_refill_v561", "capital_no_guard_v561"], "reader": "res://sim/operational/lane_a_v561/loader.gd", "back": "force_v56", "reset": "reset"},   # V56_1 lane A
	# V55_1 lane UNWATCHED (S-2026-10-31-V551, L2): the coarse step rides the player's plans and ticks the queue and guard / screen (unwatched_orders_v551), and the coarse hit takes the damage matrix
	# by its side's weapon mix (coarse_types_v551); data/combat/unwatched_v551.json `v55` block. A battle replay CAN see them (a board stepped coarse), so the row is the way back.
	{"keys": ["unwatched_orders_v551", "coarse_types_v551"], "reader": "res://sim/operational/unwatched_v551/loader.gd", "back": "force_v55", "reset": "reset"},
	# V55_1 lane SAMEPLAN (S-2026-10-31-V551, L6): a stop means the same in both views, data/orders/sameplan_v551.json `v55` block. It acts only through a resident campaign board (X6Link.begin_resident), which no
	# battle replay builds, and only on a decorated Hold / Clear / x2_cancel the view posts; no golden fixture reaches it. The row is the way back.
	{"keys": ["sameplan_fix_v551"], "reader": "res://sim/common/orders_v551/sameplan/loader.gd", "back": "force_v55", "reset": "reset"},
	# V55_1 lane ANYWHERE (S-2026-10-31-V551, L4): send a fleet anywhere from either view, data/orders/anywhere_v551.json `v55` block. It is a campaign-level and client order (a place inside a system is a galaxy plan
	# with one more leg); no golden fixture or battle replay posts one, so the row is the way back.
	{"keys": ["anywhere_v551"], "reader": "res://sim/common/anywhere_v551/loader.gd", "back": "force_v55", "reset": "reset"},
	# V55_1 lane QUEUE (S-2026-10-31-V551, L3): the fleet's Shift queue, data/orders/fleet_queue_v551.json `v55` block. No golden fixture posts a Shift-click (q_append) or a map send, and the queue lives on the
	# campaign registry (a bench board has none), so no battle replay can see it; the row is the way back.
	{"keys": ["fleet_queue_v551"], "reader": "res://sim/common/orders_v551/queue/loader.gd", "back": "force_v55", "reset": "reset"},
	# V56 lane ORDERS (S-2026-11-01-V56, L2): remote order, the chart's G/J/Shift+F, X aborts a micro-jump charge, a plain move replaces a galaxy trip, the bodies card and map-nav fixes; data/orders/orders_v56.json `v551` block.
	# A battle replay CAN see stop_charge_v56 (a Hold given to a hull that is charging a micro-jump); the rest are client or campaign-level, so the row is the way back.
	{"keys": ["remote_order_v56", "map_keys_v56", "stop_charge_v56", "trip_replace_v56", "card_fix_v56", "map_nav_v56"], "reader": "res://sim/common/orders_v56/loader.gd", "back": "force_v551", "reset": "reset"},   # V56 ORDERS
	# V53 lane SALVAGE (S-2026-10-28-V53, L11): the junkyard rectangle (R-T10-8, R-T10-9) over the V52 slots and the Covenant salvage yard L2 (PR-B3, G33), same file, its `v52` block
	{"keys": ["junk_rect_v53", "cov_yard_l2_v53"], "reader": "res://sim/operational/salvage/loader.gd", "back": "force_v52_back", "reset": "reset"},
	# V54 lane SALVAGE (S-2026-10-29-V54, L12): the rectangle counts station wreck pieces (G-V53-SALVAGE-7) and its outline is drawn (G-V53-SALVAGE-3), same file, its `v53` block
	{"keys": ["junk_station_v54", "junk_outline_v54"], "reader": "res://sim/operational/salvage/loader.gd", "back": "force_v53_back", "reset": "reset"},
	# X14 (S-2026-10-14-X14): the faction shields (data/shields/x14.json `v46` block). Presentation only:
	# nothing in sim/ reads it (PAINTONLY), so the replays cannot move; the row is the put-back the
	# kickoff asked for. Off = V46's box outline exactly.
	{"keys": ["shields_x14", "canopy_rim_ssbf2"], "reader": "res://client/shields/loader.gd", "back": "force_v46", "reset": "reset"},
	{"keys": ["hangars_x8"], "reader": "res://sim/operational/craft/hangars/loader.gd", "back": "force_v45", "reset": "reset"},   ## X8 (S-2026-10-12-X8): launches and recovery through Costa's bays; off = V45's launches
	# X18 (S-2026-10-17-X18): the fleet's re-form wait after a tight stretch, data/craft/swarm_flow_x18.json (acts only on an x2_move plan with a tight stretch; no replay gives one)
	{"keys": ["swarm_flow_x18"], "reader": "res://sim/operational/craft/swarm_flow/loader.gd", "back": "force_v47_1", "reset": "reset"},
	# X9 (S-2026-10-12-X9): the interdictor, data/interdict/interdictor_x9.json (its field acts only where an interdictor structure exists; no replay builds one)
	{"keys": ["interdictor_x9", "fx09_stage2_n24", "interdict_build_v52", "outpost_field_v52", "interdict_at_war_v52", "interdict_microjump_v52"], "reader": "res://sim/operational/interdict/loader.gd", "back": "force_v45", "reset": "reset"},   ## V52 lane INTERDICT: the four V52 interdictor switches ride the same reader; force_v45() also puts V51 back (force_v51())
	# V53 lane INTERDICT (L5; data/interdict/know_jump_v53.json): what a side knows of the interdictors (seen fields, the fuzzy cards) decides a micro-jump; it acts only where the sim keeps knowledge (a fogged resident system), which no replay is, so no replay can see it; force_v52() puts V52 back
	{"keys": ["seen_field_v53", "know_jump_v53"], "reader": "res://sim/operational/interdict/know/loader.gd", "back": "force_v52", "reset": "reset"},
	# V54 lane PERFDEV (L6, P5; data/pathing/plan_budget_v54.json): the plans an ADMIRAL asked for (X7Moves.go) are stepped and finished in slices; acts only where X7 admirals send hulls; force_v53() puts V53's budget back
	{"keys": ["plan_budget_v54"], "reader": "res://sim/operational/pathing/budget_v54/loader.gd", "back": "force_v53", "reset": "reset"},
	# V55 lane HITSHAPE (S-2026-10-30-V55, L10; G21; data/combat/hit_shape_v55.json): the CCS / ORS / RCS plating hit outline re-derived from their art. A battle replay CAN see it where a fixture carries one of the three (every other hull is untouched); force_v54() puts V54's outline back
	{"keys": ["hit_shape_v55"], "reader": "res://sim/operational/hull/hit_shape_v55/loader.gd", "back": "force_v54", "reset": "reset"},
	# V56 lane ASTRABIND (L6; G21; data/combat/n01_colliders_v56.json): Astra's accepted N01 collision supplements for cov_outpost_l4, unsc_large_shipyard and unsc_outpost_l4 (a replay with one of the three CAN see them); force_v551() puts V55_1's outlines back
	{"keys": ["colliders_n01_v56"], "reader": "res://sim/operational/hull/n01_colliders_v56/loader.gd", "back": "force_v551", "reset": "reset"},
	# V55_1 lane SHIELDHIT (S-2026-10-31-V551, L9; Q6 B, G14; data/combat/shield_hit_v551.json): while a pool is up a round lands on the drawn canopy outline, not the V36 box. A replay CAN see it (every shielded fight); force_v55() puts the box back
	{"keys": ["shield_hit_v551"], "reader": "res://sim/operational/combat/shield_hit_v551/loader.gd", "back": "force_v55", "reset": "reset"},
	# V61 lane SHIELD (S-2026-11-17-V61; Costa P60-2, G13; data/v61/shield.json): the Spirit of Fire's shield outline is derived from r7's hull, not the r003 sprite's alpha, and shots land on it (shield_hit_v551). A replay CAN see it (every fight with a shielded Spirit; no V35/V36 replay fields one, so its put-back is identity there); force_v60() puts the r003 outline back
	{"keys": ["shield_r7_v61"], "reader": "res://sim/operational/combat/shield_r7_v61/loader.gd", "back": "force_v60", "reset": "reset"},
	# V56 lane FX14 (S-2026-11-01-V56, L5; G15-G17; data/combat/fx14_v56.json): the siege hit's fire zones + the strike-craft burn (fire_burn_fx14 changes the sim: a replay with a siege cannon and craft CAN see it), the far glows and Part C (client only, read from the same file). force_v551() puts every flag back to false
	{"keys": ["siege_impact_fx14", "fire_burn_fx14", "far_glows_fx14", "plasma_bolt_hit_fx14c", "plasma_bolt_orientation_fx14c"], "reader": "res://sim/operational/combat/fx14_v56/loader.gd", "back": "force_v551", "reset": "reset"},
	# X6 (S-2026-10-12-X6): one fleet record across the zooms, data/fleets/x6.json
	{"keys": ["fleets_galaxy_x6"], "reader": "res://sim/common/fleets/x6/loader.gd", "back": "force_v45", "reset": "reset"},
	# X7 (S-2026-10-12-X7, lane G): real admirals, data/leaders/leaders.json; its `v45` block puts it back
	{"keys": ["admirals_x7", "admirals_x7i3"], "reader": "res://sim/common/leaders/loader.gd", "back": "force_v45", "reset": "reset"},   ## on = fleets on too (D-X7-01): put back, the replays run X7 off; X7 iteration 3's admirals_x7i3 rides the same v45 block
	{"keys": ["unsc_guns_v2", "mac_fx04"], "reader": "res://sim/operational/hull/unsc_v47/loader.gd", "back": "force_v46_1", "reset": "reset"},   ## V47 L6: the UNSC guns and the FX-04 MAC (off = the V46 stand-ins, V46_1 exactly)
	# X20 (S-2026-10-17-SAT, Costa R-T5-6): the faction doctrine table and the six Covenant warships, data/combat/faction_doctrine_x20.json;
	# it multiplies Republic and CIS hull, armour and gun numbers on every golden fixture, so the replays CAN see it: put back (off = V47_1 exactly)
	{"keys": ["faction_balance_x20"], "reader": "res://sim/operational/combat/doctrine_x20.gd", "back": "force_v47_1", "reset": "reset"},
	# ENV-03 (S-2026-10-20-ENV03, carried by V51 lane BINDS): the approved system art, data/env03/catalogue.json; ON swaps in the alternate system files (planet radii, moons, clearance, traffic routes). Off = V50 exactly (force_v50).
	{"keys": ["system_art_env03"], "reader": "res://sim/common/system_art/loader.gd", "back": "force_v50", "reset": "reset"},
	# V52 lane BINDS (ENV-04, Costa N24 12.1 A): the certified planet and moon outlines, data/env03/catalogue.json flags; ON replaces the registration, radius and outline of the 49 bodies and the moon colliders. Off = V51 exactly (force_v51).
	{"keys": ["planet_production_env04"], "reader": "res://sim/common/system_art/loader.gd", "back": "force_v51", "reset": "reset"},
	# V53 lane BINDS (L10; R-T10-2/R-T11-1, PR-B1 r2, PR-B2/COV-10): the ORS's shield + FX-08 fit, the outpost guns on PR-B1 r2's anchors, the Hierophant's H01-H04 bays and 12 + 8 wing, data/combat/binds_v53.json; its `v52` block puts all three back
	{"keys": ["ors_shield_v53", "outpost_mounts_v53", "hierophant_bays_v53"], "reader": "res://sim/operational/combat/binds_v53/loader.gd", "back": "force_v52", "reset": "reset"},
	# V51 lane BINDS (R-P50-9): every morale drop logged with its cause (data/leaders/morale_cause_v51.json); it records what the loss module took and moves no number, so no replay can see it; the row is the way back (off = V50 exactly)
	{"keys": ["morale_cause_v51"], "reader": "res://sim/operational/admirals/morale_cause/loader.gd", "back": "force_v50", "reset": "reset"},
	# V48 lane STATIONS (S-2026-10-17-SATNIGHT): the nine UNSC-01 stations on the UNSC bar, data/stations/site_stations.json; its `v47_1` block puts it back
	{"keys": ["unsc_stations_v48"], "reader": "res://sim/stations/loader.gd", "back": "force_v47_1", "reset": "reset"},
	# V49 lane ART (S-2026-10-18-V49, B8): the seven UNSC station additions on the UNSC bar, data/stations/site_stations.json; its `v48` block puts it back
	{"keys": ["unsc_stations_add_v49"], "reader": "res://sim/stations/loader.gd", "back": "force_v48", "reset": "reset"},
	# V48 B9 (lane REDSE, D-V48-REDSE-01): the five V48 switches folded with no row (X16, X17, X19 and X21 never added one;
	# OUTSIDE red in V48's gate). Each puts V47_1 back through its own reader.
	# X19 (S-2026-10-17-X19): the demo map as the galaxy of record, data/galaxy/demo_map_x19.json `v47_1` block (OFF in the file)
	{"keys": ["demo_map_x19"], "reader": "res://sim/common/demo_map/loader.gd", "back": "force_v47_1", "reset": "reset"},
	# X17 cruise + X21 round 2 (cruise round the rings, Costa's 3 s / 30 s jump spool `pace_x21`, read by sim/operational/hull/ship.gd,
	# so a replay CAN see it): data/movement/cruise_x17.json `v47_1` block. The hyperlanes' half of pace_x21 (data/traffic/traffic.json
	# `pace_x21.on`) is the strategic layer's, read only by sim/strategic/traffic/loader.gd: no battle replay reaches it.
	{"keys": ["cruise_x17", "cruise_rings_x21", "pace_x21", "cruise_v50"], "reader": "res://sim/operational/movement/cruise/loader.gd", "back": "force_v47_1", "reset": "reset"},   ## V50 L4: cruise_v50 rides the v47_1 put-back (older than V49 is V49's cruise too)
	{"keys": ["cruise_lag_v51"], "reader": "res://sim/operational/movement/cruise/loader.gd", "back": "force_v50_lag", "reset": "reset"},   ## V51 L2: the lead waits for a member far behind its slot before a climb (cruise only; no replay flies a cruise plan)
	{"keys": ["cruise_100k_v51"], "reader": "res://sim/operational/movement/cruise/loader.gd", "back": "force_v50_speed", "reset": "reset"},   ## V51 L2 (R-T7-5): the 100,000 u/s default step; the replays fly no cruise plan, the row is the way back (off = V50's 150,000)
	{"keys": ["trip_pace_v51"], "reader": "res://sim/transitions/trip/loader.gd", "back": "force_v50_pace", "reset": "reset"},   ## V51 L2: the galaxy leg estimate at the fleet's in-system pace (X6 only: no battle replay reaches it)
	{"keys": ["trip_legs_v51"], "reader": "res://sim/transitions/trip/loader.gd", "back": "force_v50_legs", "reset": "reset"},   ## V51 L2: the watched fleet is towed on every leg of its order (X6 only: no battle replay reaches it)
	{"keys": ["trip_v50"], "reader": "res://sim/transitions/trip/loader.gd", "back": "force_v49", "reset": "reset"},   ## V50 L4: the galaxy leg at cruise pace + the on-screen fleet's flight (X6 only: no battle replay reaches it)
	# X16 (S-2026-10-17-X16): save and load, data/save/save_x16.json. Read only by the client (Esc menu, autosave); the row is the way back (off = V47_1)
	{"keys": ["save_x16"], "reader": "res://sim/save/loader.gd", "back": "force_v47_1", "reset": "reset"},
	# V49 lane START (S-2026-10-18-V49, B3): the start flow's fix and the starting destroyer, data/start/start_v49.json
	# (`v48` block = V48). They act only in a new player's first-outpost founding on the demo map; no replay founds one.
	{"keys": ["startflow_fix_v49", "start_ship_v49"], "reader": "res://sim/common/start/loader.gd", "back": "force_v48", "reset": "reset"},
	# V49 lane COMBAT (S-2026-10-18-V49, B4): the MAC bow gun (R-P48-4), data/combat/mac_bow_v49.json `v48` block (a replay with a UNSC MAC hull CAN see it)
	{"keys": ["mac_bow_v49"], "reader": "res://sim/operational/hull/mac_bow/loader.gd", "back": "force_v48", "reset": "reset"},
	# V53 lane COMBAT (S-2026-10-28-V53, L2): ship MACs +-1 deg and the strict gate (R-T12-22), data/combat/mac_tight_v53.json `v52` block (a replay with a UNSC MAC hull CAN see it)
	{"keys": ["mac_tight_v53"], "reader": "res://sim/operational/combat/mac_tight_v53/loader.gd", "back": "force_v52", "reset": "reset"},
	# V54 lane SIEGE (S-2026-10-29-V54, L2): the siege cannon and its hardware, data/combat/siege_v54.json `v53` block (a replay with an r5 family-S slot CAN see the gun; the hardware is client-only)
	{"keys": ["siege_cannon_v54", "siege_hardware_v54"], "reader": "res://sim/operational/combat/siege_v54/loader.gd", "back": "force_v53", "reset": "reset"},
	# V54 lane ASTRA (L4): the Subjugator ion cannons as independent fixed-bore weapons (FX-12 R5), data/combat/subjugator_ion_fx12.json `v53` block (ships OFF; a replay with a Subjugator CAN see it once on)
	{"keys": ["subjugator_ion_fx12", "ion_broadside_v56"], "reader": "res://sim/operational/combat/subjugator_ion_fx12/loader.gd", "back": "force_v53", "reset": "reset"},
	# V56 lane ASTRABIND (L6; Costa 1 Nov, G20 ruled): the ion cannons are ON in data now (force_v53 puts the V54/V55_1 value, OFF, back) and the ion broadside (`ion_broadside_v56`, the steering hook and the coarse arc weight) lives in the same file: a replay with a Subjugator CAN see both; with the cannons back OFF the broadside has nothing to turn
	# V54 lane PLAYBOOK (L9; R-T12-4...21): the plays feed the hold band of every hull with a recommended play (a replay with a demo-faction hull CAN see it), data/combat/playbook_v54.json `v53` block
	{"keys": ["playbook_v54"], "reader": "res://sim/operational/ai/playbook_v54/loader.gd", "back": "force_v53", "reset": "reset"},
	# V55 lane ROLES (L5; R-T14-23...27): the role table on top of the plays (Hammer retired, the Halcyon a Brawler, the Hillsborough Line), data/combat/playbook_v55.json `v54` block (a replay with a Halcyon or a Hillsborough CAN see it)
	{"keys": ["roles_v55"], "reader": "res://sim/operational/ai/playbook_v55/loader.gd", "back": "force_v54", "reset": "reset"},
	# V54 lane PLAYBOOK (L9; R-T12-21, G34): the per-hull handling pass, the ship table's `handling_v54` block (its own flag; the table off already hides it, the row is the way back for the table-on replays)
	{"keys": ["handling_pass_v54"], "reader": "res://sim/common/ship_table/loader.gd", "back": "force_v53", "reset": "reset"},
	# V55 lane SDVBIAS (L6; R-T14-19, G16): two exact head-on ties in the hold band (flank, drift) broken by a fixed rule, data/combat/sdv_mirror_v55.json `v54` block (a replay with two broadside hulls meeting head-on CAN see it)
	{"keys": ["sdv_mirror_v55"], "reader": "res://sim/operational/ai/hold_fire/sdv_mirror_v55/loader.gd", "back": "force_v54", "reset": "reset"},
	# V55 lane FIRELANES (L4; scope item 6, G14): the fire-lane guard in Ship.apply_movement, data/combat/fire_lanes_v55.json `v54` block (a replay with allied guns and movers CAN see it)
	{"keys": ["fire_lanes_v55"], "reader": "res://sim/operational/ai/fire_lanes_v55/loader.gd", "back": "force_v54", "reset": "reset"},
	# V551 lane FIRELINES (L8; Costa's G14 ruling, G13): the fire-line rule in Ship.apply_movement (took over V55's hook), data/combat/fire_lines_v551.json `v55` block (a replay with allied guns and movers CAN see it)
	{"keys": ["fire_lines_v551"], "reader": "res://sim/operational/ai/fire_lines_v551/loader.gd", "back": "force_v55", "reset": "reset"},
	# V53 lane COMBAT (L2): the hold band follows the counted damage (R-T10-1), data/combat/counted_band_v53.json `v52` block (a replay with a mixed-range hull CAN see it)
	{"keys": ["counted_band_v53"], "reader": "res://sim/operational/ai/counted_band_v53/loader.gd", "back": "force_v52", "reset": "reset"},
	# V53 DM27 (R-V53-DM27-1): the coarse resolver sees a platform-only side, data/combat/coarse_platform_lines_v53.json `v52` block (a coarse replay with a side of decides_battle:false hulls only CAN see it)
	{"keys": ["coarse_platform_lines_v53"], "reader": "res://sim/operational/coarse/platform_lines_v53/loader.gd", "back": "force_v52", "reset": "reset"},
	# V49 lane COMBAT (B4): the morale floors (R-P48-19), data/leaders/morale_floors_v49.json `v48` block (X7I3 morale is put back by admirals_x7i3's row; this is the way back for its own key)
	{"keys": ["morale_floors_v49"], "reader": "res://sim/operational/admirals/morale_floors/loader.gd", "back": "force_v48", "reset": "reset"},
	# V50 B1 (lead, S-2026-10-20-V50): the range plumbing (R-V50K-9), data/combat/range_v50.json `v49` block (a replay CAN see it once a term exists; with no term it reads the raw range)
	{"keys": ["range_v50"], "reader": "res://sim/operational/weapons/range/loader.gd", "back": "force_v49", "reset": "reset"},
	# V50 lane WEAPONS (S-2026-10-20-V50, L2): the weapon table (R-V50K-9), data/combat/weapon_table_v50.json; every changed weapon file's `v49` block is V49's numbers (a replay CAN see it: range, shot, reload of the MACs and guns)
	{"keys": ["weapon_table_v50"], "reader": "res://sim/operational/weapons/weapon_table/loader.gd", "back": "force_v49", "reset": "reset"},
	# V50 lane BATTLE (S-2026-10-20-V50, L1): hold and fire (R-P49-9, R-V50K-1), data/combat/hold_v50.json `v49` block (a replay CAN see it: off = V49's legs, anchors and come-about)
	{"keys": ["hold_fire_v50"], "reader": "res://sim/operational/ai/hold_fire/loader.gd", "back": "force_v49", "reset": "reset"},
	{"keys": ["swing_late_v51"], "reader": "res://sim/operational/ai/hold_fire/loader.gd", "back": "force_v50_swing", "reset": "reset"},   ## V51 L2: a broadside hull swings to its aspect only inside the band (off = V50's early swing); the replays CAN see it
	# V51 lane TABLE (S-2026-10-23-V51, L8; Costa R-T8-11): the one master ship table, data/ships/ship_table_v51.json (`v50` block = V50). A replay CAN see it: off = the hull files' numbers x hull_scale (the V35 / V36 replays force hull_scale 1.0 and need exactly that path)
	{"keys": ["ship_table_v51"], "reader": "res://sim/common/ship_table/loader.gd", "back": "force_v50", "reset": "reset"},
	# V49 lane UI (S-2026-10-18-V49): the two save banks, data/save/save_x16.json; client only, the row is the way back (off = V48)
	{"keys": ["save_banks_v49"], "reader": "res://sim/save/loader.gd", "back": "force_v48", "reset": "reset"},
	# V49 lane HULLS (S-2026-10-18-V49, B6): the Covenant armed with FX-07 r5 and the RCS bays, data/combat/covenant_armed_fx07.json;
	# HullLoader reads it on every hull record, so a replay CAN see it: put back (off = V48 exactly, its `v48` block)
	{"keys": ["covenant_armed_fx07", "covenant_bays_fx07"], "reader": "res://sim/operational/combat/cov_armed_fx07/loader.gd", "back": "force_v48", "reset": "reset"},
	# V49 lane HULLS: the 16 Oct breakup rules and the staggered splits on X13's death path, data/deaths/breakup_rules_v49.json (off = V48)
	{"keys": ["breakup_rules_v49", "breakup_stagger_v49"], "reader": "res://sim/operational/deaths/rules_v49/loader.gd", "back": "force_v48", "reset": "reset"},
	# V50 lane FIXES (S-2026-10-20-V50, L8): set morale losses by size class (R-P49-18), data/leaders/morale_loss_v50.json `v49` block;
	# a replay with an admiral's fleet that loses a ship CAN see it (the morale multiplier reaches the guns): put back (off = V49)
	{"keys": ["morale_loss_v50"], "reader": "res://sim/operational/admirals/morale_loss/loader.gd", "back": "force_v49", "reset": "reset"},
	# V50 lane AFTERMATH (S-2026-10-20-V50, L7): data/combat/aftermath_v50.json, five switches, its `v49` block puts all back. aftermath_v50 (a decided
	# scenario board keeps stepping its deaths) and bigfirst_v50 (tugs) are SIM switches a replay CAN see; scar_carry_v50, shield_edge_v50 and
	# salvage_zoom_v50 are presentation only (nothing in sim/ reads them) and ride the same reader.
	{"keys": ["aftermath_v50", "bigfirst_v50", "scar_carry_v50", "shield_edge_v50", "salvage_zoom_v50"], "reader": "res://sim/operational/aftermath/loader.gd", "back": "force_v49", "reset": "reset"},
	# V51 lane DEATHS (S-2026-10-23-V51, L1): data/deaths/deaths_v51.json. cis_fx03_v51 is a SIM switch (the CIS death clock: the first split, the split gap, the
	# compact hull's release): a replay that kills a CIS hull sees it. wreck_zoom_v51 is presentation (the wreck art by size). Its `v50` block puts both back.
	{"keys": ["cis_fx03_v51", "wreck_zoom_v51"], "reader": "res://sim/operational/deaths/v51/loader.gd", "back": "force_v50", "reset": "reset"},
	# V50 lane GALAXY (S-2026-10-20-V50, L6): the demo map's stand-in start stockpile (R-P49-3, data/start/start_stock_v50.json `v49` block) and the
	# `player` mark on the fleets the player makes (R-P49-5, data/ui/relation_cards_v50.json `v49` block). Neither is reachable from a battle fixture
	# (no replay places a first outpost or makes a fleet through form()), so the replays cannot move; the rows are the way back (off = V49 exactly).
	{"keys": ["start_stock_v50"], "reader": "res://sim/common/start/stock_v50/loader.gd", "back": "force_v49", "reset": "reset"},
	{"keys": ["relation_cards_v50"], "reader": "res://sim/common/relcard/loader.gd", "back": "force_v49", "reset": "reset"},
	# V50 lane FLOW (S-2026-10-20-V50, L3): ships flow round each other (R-P49-14), data/movement/flow_v50.json `v49` block;
	# the pass runs on every battle step, so a replay CAN see it: put back (off = V49 exactly)
	{"keys": ["flow_v50"], "reader": "res://sim/operational/movement/flow/loader.gd", "back": "force_v49", "reset": "reset"},
	# V52 lane MOVEMENT (S-2026-10-25-V52, L1): real hull collision, formation slots, attack-move at fleet pace (R-P51-4/5/17), data/movement/movement_v52.json
	{"keys": ["hull_collision_v52", "formation_slots_v52", "attack_move_v52"], "reader": "res://sim/operational/movement/movement_v52/loader.gd", "back": "force_v51", "reset": "reset"},
	# V51 lane COMBAT (S-2026-10-23-V51, L4): targeting (R-T8-1), data/combat/targeting_v51.json `v50` block; replaces R-V50K-3, a replay CAN see it: put back (off = V50 exactly)
	# V51 lane COMBAT (L4): the damage-type matrix and the plasma / ion re-tags (V50 strike 6, T08/D18), data/combat/damage_matrix_v51.json `v50` block; a replay CAN see it
	{"keys": ["damage_matrix_v51"], "reader": "res://sim/operational/combat/damage_matrix_v51/loader.gd", "back": "force_v50", "reset": "reset"},
	# V51 lane COMBAT (L4): the Hierophant's smoothed canopy row (R-P50-4), data/shields/smooth_v51.json `v50` block; presentation only (no replay sees it), the row is the way back
	{"keys": ["hierophant_shield_v51"], "reader": "res://client/shields/smooth_v51/loader.gd", "back": "force_v50", "reset": "reset"},
	{"keys": ["targeting_v51"], "reader": "res://sim/operational/ai/targeting_v51/loader.gd", "back": "force_v50", "reset": "reset"},
	# V52 lane MICROJUMPS (S-2026-10-25-V52, L2): the micro-jump is the in-system travel and cruise reads OFF (R-P51-6), data/movement/micro_jump_x27.json
	# `v51` block. A replay CAN see it (an NPC's explicit long move order jumps; shields and rocks follow the jump rules): put back (off = V51 exactly)
	{"keys": ["micro_jump_x27", "micro_jump_travel_v52", "portal_shake_x27"], "reader": "res://sim/operational/movement/micro_jump/loader.gd", "back": "force_v51", "reset": "reset"},
	# V52 lane COMBAT (S-2026-10-25-V52, L4): Focus as the default stance, the pick kept until it dies, Spread per gun, the 2 s hold (R-P51-3),
	# data/combat/focus_spread_v52.json `v51` block; a replay CAN see it: put back (off = V51 exactly)
	{"keys": ["focus_spread_v52", "shield_ripple_face_v52"], "reader": "res://sim/operational/ai/focus_spread_v52/loader.gd", "back": "force_v51", "reset": "reset"},
	# V52 lane CRAFT (S-2026-10-25-V52, L5): capital nukes and point defence on a nuke in flight (data/combat/nukes_v52.json `v51` block), and the approved Archer
	# salvo v2 (data/archer/archer_v2.json `v51` block); a replay with an Epoch, a Halcyon, a Halberd or a platform CAN see them: put back (off = V51 exactly)
	{"keys": ["nukes_capitals_v52", "nuke_pd_v52"], "reader": "res://sim/operational/weapons/nukes_v52/loader.gd", "back": "force_v51", "reset": "reset"},
	{"keys": ["archer_v2"], "reader": "res://sim/operational/weapons/archer_v2/loader.gd", "back": "force_v51", "reset": "reset"},
	# V53 lane DEATHS (S-2026-10-28-V53, L9): STN-01 Round 3 station deaths (data/deaths/station_deaths_stn01.json, `v52` block) and PR-B5 R2's Subjugator
	# staged death (data/deaths/subjugator_death_v53.json, `v52` block); a replay that kills a station or a Subjugator CAN see them: put back (off = V52 exactly)
	{"keys": ["station_deaths_stn01"], "reader": "res://sim/operational/deaths/loader.gd", "back": "force_v52", "reset": "reset"},
	{"keys": ["subjugator_death_v53"], "reader": "res://sim/operational/deaths/subjugator_v53/loader.gd", "back": "force_v52", "reset": "reset"},
	# V53 lane PIRATES (S-2026-10-28-V53, L6): point defence on a proton torpedo in flight (data/pirates/pirates_v53.json `v52` block; it rides nuke_pd_v52's pass);
	# a replay with a torpedo launcher (the Lucrehulk, the Victory) against point defence CAN see it: put back (off = V52 exactly; force_v52 puts all three keys back)
	{"keys": ["torp_pd_v53"], "reader": "res://sim/common/pirates_v53/loader.gd", "back": "force_v52", "reset": "reset"},
	# V55_1 lane BUGFIX (L14; S-2026-10-31-V551): the route planner and the outpost-site picker read a system's files through Env03.alternate (data/pathing/planner_env03_v551.json); acts only where a board is planned through the circles (the galaxy leg planner, the trip estimate, the X6 link, the first outpost); a replay CAN see it where a fixture plans a leg: put back (off = V55: the old files)
	{"keys": ["planner_env03_v551"], "reader": "res://sim/common/pathing/planner_env03_v551/loader.gd", "back": "force_v55", "reset": "reset"},
	# V58 TTK (S-2026-11-06-V58 wave 12; R-V58-P-7, R-V58-C-1): the time-to-kill ladder and the nuke table (data/v58/ttk.json via sim/v58/loader_sim.gd, sim/v58/ttk/ttk.gd);
	# every battle replay CAN see it (every hit on a ship is scaled by its class), so the row is the way back: force_v57_2 = the switch off = V58 before the lane exactly
	{"keys": ["ttk_v58"], "reader": "res://sim/v58/ttk/ttk.gd", "back": "force_v57_2", "reset": "reset"},
	# V59 ARMOUR (S-2026-11-13-V59; Costa R-P58-B1): plating-panel armour counts as activity for the stagnation backstop (data/v59/armour.json, read only by sim/v59/armour/loader.gd);
	# a replay that runs into the 240 s backstop with panels being stripped CAN see it (E-ARMOUR-V59-1), so the row is the way back: force_v58_1 = the switch off = V58_1 exactly
	{"keys": ["armour_activity_v59"], "reader": "res://sim/v59/armour/loader.gd", "back": "force_v58_1", "reset": "reset"},
	# J-126 survival (data/v67/survival_waves.json flags): survival_v67 is OFF in the file; put back = no survival mode (the game before V67), via surv.gd's own switch (Claude1 2 Dec 03:43Z: put-back rows, not EXEMPT)
	{"keys": ["survival_v67"], "reader": "res://fps/v67/survival/surv.gd", "back": "force_v66", "reset": "reset"},
	{"keys": ["anvil_layout_v66", "anvilcoll_v66", "anvilcollmerge_v67"], "reader": "res://fps/v66/desert/anvil_layout.gd", "back": "force_v66", "reset": "reset"},   ## #119 ANVIL (Claude2 5 Dec): off = no Anvil layout, no layout collision, the old motor pool and start, the rows not cleared
	{"keys": ["desertrim_v67"], "reader": "res://sim/v67/desertrim/rim.gd", "back": "force_v67", "reset": "reset"},   ## V67S4b DESERTRIM (Claude1 lane RIM, folded by Claude2 5 Dec): off = V67S3's desert ground byte for byte (no Rim, no bridges/spires, crash site at the S3 spot)
	{"keys": ["pelsite_wreck95_v66"], "reader": "res://sim/v66/desert/loader.gd", "back": "force_wreck95", "reset": "reset"},
	{"keys": ["engfx_v68"], "reader": "res://fps/v68/engfx/engfx.gd", "back": "force_v68", "reset": "reset"},   ## ENGFX V68 (Claude2 6 Dec, OFF): off = the Drawbridge's generic plume + Astra ribbon, hulldmg's old D77 engine names
	{"keys": ["unflat_j50"], "reader": "res://wfx01/streak/j50_fx.gd", "back": "force_old", "reset": "reset"},   ## J-50 (Costa 6 Dec 16:13Z: ON): off = the UNSC craft gun and missile FX before J-50 (flat card tracer, old muzzle/contact)
	{"keys": ["boltspeed_j80", "boltspeed_r2", "lightbolt_j80", "firerate_r2", "fuelrod_r3"], "reader": "res://fps/v65/vfx2/loader.gd", "back": "force_pre_j80", "reset": "reset_j80"},   ## J-80 (plasmabolt r3 + fuel rod r3 ON; off also puts plasmabolt back to vivid, Costa via Claude1 6 Dec 22:02Z): off = the J-80 speed, light-bolt, fire-rate and fuel-rod switches all OFF
	{"keys": ["tracer_r3", "tracer_r2"], "reader": "res://wfx01/streak/j50_fx.gd", "back": "force_pre_r3", "reset": "reset_r2"},   ## J-50 r3 Lance tracer (Costa via Claude1 6 Dec 21:29Z: ON): off = round 1/2 tracer at 1,800 m/s (r2 off as in data before)
	{"keys": ["pelsite_rear95_v68"], "reader": "res://sim/v66/desert/loader.gd", "back": "force_rear95", "reset": "reset"},   ## #95 REAR (Claude2 6 Dec, OFF): off = no lip ramp at the rear bay mouth (the walk shell's 0.6-1.1 m wall there)
	{"keys": ["banshee_nohandover_v68", "jets_nohandover_v68"], "reader": "res://fps/v68/nohandover/nohandover.gd", "back": "force_v66", "reset": "reset"},   ## V68 NOHANDOVER (Claude2 7 Dec, OFF): off = the takeoff hands the jet to FLIGHT by itself
	{"keys": ["jetstall_nodouble_v68"], "reader": "res://fps/v66/bfflight/jetstall.gd", "back": "force_v66", "reset": "reset"},   ## V68 JETSTALL NODOUBLE (Claude2 7 Dec, OFF): off = the old re-read (the stall sink folded into airspeed)
	{"keys": ["engglow_sockets_v68"], "reader": "res://fps/v68/engglow/engglow.gd", "back": "force_v66", "reset": "reset"},   ## V68 ENGGLOW (Claude2 7 Dec, OFF): off = the engine glows on their old rest-pose points (ENGSOCK_3CRAFT sockets are empty nodes)
	{"keys": ["pelmerge_v68", "shadowcut_v68", "visrange_v68"], "reader": "res://fps/v68/perf68/perf68.gd", "back": "force_v68", "reset": "reset"},   ## #95 WRECK95 (Claude2, folded 5 Dec, OFF): off = the crash-site wreck's old COLLISION boxes, no lip ramps
	{"keys": ["bombardlag2_v67"], "reader": "res://fps/v67/bombardlag2/bombardlag2.gd", "back": "force_v66", "reset": "reset"},   ## V67S4b fold 8 BOMBARDLAG2 (Claude1, folded by Claude2 5 Dec; ships in S4c): off = the big-hull ground slide as V67S3 + FLIGHT
	{"keys": ["movepace_v67"], "reader": "res://fps/v67/survival/movepace.gd", "back": "force_v66", "reset": "reset"},   ## #122 MOVEPACE (Claude2 5 Dec): off = squads before contact travel at their slowest member's pace, as V67S4
	{"keys": ["bomberruns_v67"], "reader": "res://fps/v67/survival/bomberruns.gd", "back": "force_v66", "reset": "reset"},   ## #124 BOMBERRUNS (Claude2 5 Dec): off = the V67S4 level bomb run
	# V67 Claude1 switches (C2-20261203-01, Claude1 3 Dec): first-person only, no sim/ or client/ reader, no battle replay reaches them; put back through one helper so the owning packages stay untouched (firstshot frozen at v4). Each row: force_v66_<pkg> = switch OFF whatever file/env say; reset_<pkg> = read file/env again
	{"keys": ["firstshot_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_firstshot", "reset": "reset_firstshot"},   ## the first-shot warm (desload waits for it; B8 carriers, wreck models, grenade sounds, first-hit art, Lance mesh cache); off = no warm, desload does not wait
	{"keys": ["rider77_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_rider77", "reset": "reset_rider77"},   ## #77 the rider drawn in the vehicle's drawn seat (seat_v58 / manualinterp hooks); off = the seat as before
	{"keys": ["cmdloop_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_cmdloop", "reset": "reset_cmdloop"},   ## C11 the commander's order loop (Ctrl+right-click attack-move, arrive, 60 m zoom); off = V66's map orders exactly
	{"keys": ["vehnet_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_vehnet", "reset": "reset_vehnet"},   ## host-owned vehicles over net v67 (proto 3, hull claims); off = proto 2, every hook a no-op
	{"keys": ["crew76_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_crew76", "reset": "reset_crew76"},   ## #76 the Marine crew in the Bighorn; off = V66 crew rules
	{"keys": ["geardmg_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_geardmg", "reset": "reset_geardmg"},   ## wheel and tread damage zones beside the hull pool; off = hull pool only
	{"keys": ["settleveh_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_settleveh", "reset": "reset_settleveh"},   ## #88 settle rays leave out the vehicle stood on; off = as before
	{"keys": ["stormrun_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_stormrun", "reset": "reset_stormrun"},   ## C10 the storm grounds enemy air and NPC pilots land; off = no storm run
	{"keys": ["crashobj_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_crashobj", "reset": "reset_crashobj"},   ## C8 the crash-site objective; off = no objective
	{"keys": ["dropin_v67", "basedrop_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_dropin", "reset": "reset_dropin"},   ## C1/C2 the drop-in cutscene and the base drop; off = V66 spawn
	{"keys": ["flightdmg_v67", "flightdmg_overlay_v67"], "reader": "res://fps/v67/putback/putback_v67.gd", "back": "force_v66_flightdmg", "reset": "reset_flightdmg"},   ## F1 flight damage by engine and the dev overlay; off = V66 engine damage
	{"keys": ["cphull_v67"], "reader": "res://fps/v67/cphull/cphull.gd", "back": "force_v66", "reset": "reset"},   ## V67 CPHULL: the craft proxy hull box from shape parameters (headless crash fix); off = get_debug_mesh as before
	{"keys": ["movenoise_v67"], "reader": "res://fps/v67/movenoise/movenoise.gd", "back": "force_v66", "reset": "reset"},   ## V67S4b NOISE: AI movement noise; off = V67S3 paths exactly
	# SQARRIVE (V67, squad stall + orphan bolts; data/v67/sqarrive.json): put back = the master squad mind / bolt loop, one row per switch   # SQARRIVE PUTBACK
	{"keys": ["sqarrive_v67"], "reader": "res://fps/v67/sqarrive/sqarrive.gd", "back": "force_v66_sqarrive", "reset": "reset"},   # SQARRIVE PUTBACK
	{"keys": ["boltorphan_v67"], "reader": "res://fps/v67/sqarrive/sqarrive.gd", "back": "force_v66_bolts", "reset": "reset"},   # SQARRIVE PUTBACK
	# V67 HUDIMP H6 (data/v67/hud_impeccable.json flags): hud_impeccable_v67 is OFF in the file; presentation only (nothing in sim/ reads it), put back = the V66 HUD, via hudimp.gd's own switch (Claude1 2 Dec 03:43Z: put-back rows, not EXEMPT)
	{"keys": ["hud_impeccable_v67"], "reader": "res://fps/v67/hudimp/hudimp.gd", "back": "force_v66", "reset": "reset"},
	# J-126 C6C7 PUTBACK (data/v67/survival_waves.json flags; ON for V67 but they act only inside the survival run): put back = the gunner chairs and their hull guns as before / no Firebase Command health or end screen, each through its own switch (Claude1 2 Dec 03:43Z: put-back rows, not EXEMPT)
	{"keys": ["basegun_v67"], "reader": "res://fps/v67/survival/baseguns.gd", "back": "force_v66", "reset": "reset"},   # J-126 C6C7 PUTBACK
	{"keys": ["survend_v67"], "reader": "res://fps/v67/survival/survend.gd", "back": "force_v66", "reset": "reset"},   # J-126 C6C7 PUTBACK
	{"keys": ["survcicada_v67"], "reader": "res://fps/v67/survival/ship_pilot.gd", "back": "force_v66", "reset": "reset"},   # J-126 C6C7 PUTBACK (CICADA: back = the Horntail)
	{"keys": ["fortturret_v68"], "reader": "res://fps/v68/fortturret/loader.gd", "back": "force_v66", "reset": "reset"},   ## V68 FORTTURRET (Claude2 8 Dec, CTR01-FORT, OFF): off = no fortress turrets (the run as before: the two base-gun chairs only)
	{"keys": ["cornersocket_v68"], "reader": "res://fps/v68/cornersocket/loader.gd", "back": "force_v66", "reset": "reset"},   ## V68 CORNERSOCKET (Claude2 8 Dec, CS-1, OFF): off = no corner sockets (the kit corners as today; fortress turrets on their 2.75 m spots)
	# J-50 FENCE (data/j50/aircraft_fx.json) and PELMODE gearself (data/v66/pelmode.json), added after the 2 Dec freeze: put back = not fenced / gearself off (Claude1 22:23Z)
	{"keys": ["j50_fence"], "reader": "res://wfx01/streak/streak_batch.gd", "back": "force_v66", "reset": "reset"},
	{"keys": ["gearself_v66"], "reader": "res://fps/v66/pelmode/pelmode.gd", "back": "force_v66", "reset": "reset"},
	# FFX02 (J-126 FFX02 BIND, V67): the four FFX02 switches added after the 2 Dec freeze; presentation/first-person only (fps/v66/ffx02, hulldmg hooks H9-H14, movmerge H8), put back = every FFX02 switch off = V66
	{"keys": ["ffx02_drawbridge_merge_v66", "ffx02_trebuchet_merge_v66", "ffx02_movers_v66", "ffx02_hullparts_v66", "ffx02_trebuchet_e2_v66", "ffx02_trebuchet_e2_merge_v66"], "reader": "res://fps/v66/ffx02/loader.gd", "back": "force_v66", "reset": "reset"},
	# V67 DROPIN/BASEDROP (data/v67/dropin.json flags; both OFF in the file): put back = no cutscene, no base drop (V66 exactly), via the dropin loader's own override (Claude1 2 Dec 03:43Z: put-back rows, not EXEMPT)
	{"keys": ["dropin_v67", "basedrop_v67", "dropstall_v67"], "reader": "res://fps/v67/dropin/loader.gd", "back": "force_v66", "reset": "reset"},
	# V67 CRASHOBJ (data/v67/crashobj.json; OFF in the file): put back = no objective and the crash site unmoved (V66 exactly), via the crashobj loader's own override (Claude1 2 Dec 03:43Z)
	{"keys": ["crashobj_v67"], "reader": "res://fps/v67/crashobj/loader.gd", "back": "force_v66", "reset": "reset"},
	# V67S4b TANKCAM (data/v67/tankcam.json; ON): camera only, put back = bfcam shoulder + the turret-roof sight (V67S3 exactly), via tankcam.gd's own switch
	{"keys": ["tankcam_v67"], "reader": "res://fps/v67/tankcam/tankcam.gd", "back": "force_v66", "reset": "reset"},
	# V67S4b BEETLEGUN (data/v67/beetleguns.json; OFF in the file, ON in the S4b PLAY/HOST/JOIN bats): put back = the S3 Beetle (mortar lob, the old shot mask) via beetleguns.gd's own switch
	# V67S4b SURVDROP (data/v67/survdrop.json; OFF in the file, ON in the S4b PLAY/HOST/JOIN bats): put back = the V67S3 Cicada (no gun, 1600 hp, the straight leg)
	{"keys": ["survdrop_v67"], "reader": "res://fps/v67/survdrop/survdrop.gd", "back": "force_v66", "reset": "reset"},
	# V67S4e SURVPAD (data/v67/survpad.json, Costa 14:06Z; OFF in the file, ON in the S4e bats): put back = the V67S4c craft rows, the hangar pads at y 0, 0 start points
	{"keys": ["survclear_v67", "survpad_v67", "survcredits_v67"], "reader": "res://fps/v67/survpad/survpad.gd", "back": "force_v66", "reset": "reset"},
	{"keys": ["tacpoi_v67", "tankvol_v67", "bullrange_v67", "tacbox_v67", "hoverdrop_v67", "gearfast_v67", "tacmodels_v67", "onereticle_v67", "doorturn_v67", "enginehold_v67", "splashup_v67", "zkeep_v67", "zkeep2_v67"], "reader": "res://fps/v67/s4fix/s4fix.gd", "back": "force_v66", "reset": "reset"},   ## V67S4e tracker fixes (data/v67/s4fix.json; Claude2 5 Dec): off = V67S4c
	# V67S4b FLIGHT (data/v67/flightctl.json; both OFF in the file; flightctl ON in every S4b bat, bombardlag stays OFF): put back = V67S3 controls and the old open-air test
	{"keys": ["flightctl_v67", "bombardlag_v67"], "reader": "res://fps/v67/flightctl/flightctl.gd", "back": "force_v66", "reset": "reset"},
	{"keys": ["beetleguns_v67", "beamlock_v67"], "reader": "res://fps/v67/beetleguns/beetleguns.gd", "back": "force_v66", "reset": "reset"},
	{"keys": ["survnet_v68"], "reader": "res://fps/v68/survnet/survnet.gd", "back": "force_v66", "reset": "reset"},   ## V68 SURVNET (data/v68/survnet.json; Claude1 5 Dec, folded by Claude2): off = V67S4e (proto 3, no type 37)
	{"keys": ["tacboard_v68", "tacpilot_v68"], "reader": "res://fps/v68/pt66/pt66.gd", "back": "force_v66", "reset": "reset"},   ## V68 PT66 (data/v68/pt66.json; Claude1 5 Dec, folded by Claude2): off = V67S4e
]
## V44: flags kept outside model.json that no battle replay can reach, each with
## why. OUTSIDE accepts a flag only from PUTBACK or from here, so a NEW flag in
## its own file must be put in one or the other, by a person, with a reason.
const EXEMPT := [
	{"keys": ["sight_by_class", "steady_marks", "identify_3s", "ai_reads_fog", "hide_unseen_fire",
		"outline_shadows", "nebula_sight", "investigate_contacts"],
		"why": "V40/V41/V41_1 fog and sight (data/sensors/fog.json): they act only in a fogged resident system; no golden fixture is one, and OLDMODEL's replays matched V35/V36 with them all on (V41_1 to V44)"},
	{"keys": ["orbital_slots", "confirm_step", "construct_fill", "upgrades", "site_yards", "ship_materialise",
		"world_captions", "reserve_footprints", "hull_yard_tags", "falling_refund", "sensor_fog",
		"build_anywhere", "start_circle"],
		"why": "V38-V40 site stations and building (data/stations/site_stations.json): the campaign's site layer, never built by a battle fixture. V45 B2 (lead): X1's build_anywhere (the constructor's range) and X3's start_circle (the first outpost's circle) are placement rules in the same file; no golden fixture places a station"},
	# V45's asteroids_wg4 EXEMPT row moved to PUTBACK in V46 (B7's sim hook: the flag changes the sim now).
	{"keys": ["npc_high_command_v52"],
		"why": "V52 lane NPC (L10; data/strategic/npc_high_command_v52.json): the High Command runs only on the demo map (NpcData.active() needs DemoMapData.on(); the gate pins REACH_DEMO_MAP_X19 off), made by X6Link.attach_npc through TrafficRuntime.bind_clock, which no battle fixture goes through; no replay can see it (off = V51 exactly: NpcData.force_v51(), X6Link.npc stays null; NPCGROW's control proves the off path)"},
	# V53 lead (B0's X28 / X28I2 fold, D-V53-11): the bench and the defence platforms' two switches had no row (SOAKPREP's finding)
	{"keys": ["balance_bench_x28"],
		"why": "X28 the balance bench / Sandbox (data/bench/bench_x28.json, sim/bench/loader.gd): acts only while BenchData.active(), which only the bench scene (client/bench/bench_view.gd) sets; no battle replay opens it, so no replay can see it (BENCHOFF: the ten hashes equal V52's golden with it on and off)"},
	{"keys": ["defence_pivot_x28i2", "defence_orders_x28i2"],
		"why": "X28I2 the fixed defences pivot and take Attack / Focus / Clear (data/combat/defence_x28i2.json, sim/operational/combat/defence_x28i2/): sim behaviour, but only for a mobile:false hull with a turn rate (the MAC platforms) and for orders given to one; BENCHOFF ran the ten hashes with both on (b0_folded) and both off (benchoff_off) and every one equals V52's golden, so no fixture reaches them (off = V52 exactly: REACH_DEFENCE_PIVOT_X28I2=off / REACH_DEFENCE_ORDERS_X28I2=off; DEFPIVOT and DEFORDER's controls). A fixture with a MAC platform must move this to PUTBACK with a force_v52()"},
	{"keys": ["dev_strips_v54"],
		"why": "V54 lane PERFDEV (L6, P5, G27; data/ui/dev_strips_v54.json): the dev view's PERFORMANCE panel shows the worst frame of the last 5 s and two 10 s strips (client/hud/dev_strips_v54/, drawn by hud.gd); client only: nothing in sim/ reads it, so no replay or hash can see it (off = V53's panel: DevStripsCfg.force_v53(); DEVSPIKE's OFF and WIRING arms)"},
	{"keys": ["canopy_rim_fast_v55", "canopy_rim_batch_v55"],
		"why": "V55 lane PERF (L13, Costa's item 15; data/shields/rim_batch_v55.json, client/shields/rim_batch_v55/): the SSBF2 canopy rim's per-hit arithmetic hoisted and one draw_multiline_colors call for the frame's segments; client only (x14_rim.gd is a Node2D of the battle view): nothing in sim/ reads either switch, so no replay or hash can see it (off = V54's loop and per-segment draw_line exactly: RimBatch.force_v54(); RIMBATCH's SAME and OFF arms prove both paths return the same segments)"},
	# V551 RIMSHADER (L10): the canopy rim by shader and AUD-81's idle skip
	{"keys": ["rim_shader_v551", "rim_idle_skip_v551"],
		"why": "V55_1 lane RIMSHADER (L10, Costa Q15 A, AUD-81; data/shields/rim_shader_v551.json, client/shields/rim_shader_v551/): the SSBF2 canopy rim drawn by a shader (a mesh and rim.gdshader on the GPU) instead of GDScript and draw_multiline_colors, and the rim node no longer queuing a redraw every frame past the zoom ramp; client only (x14_rim.gd is a Node2D of the battle view): nothing in sim/ reads either switch, so no replay or hash can see it (off = V55's draw exactly: RimShaderLoader.force_v55(); RIMLOOK renders the same frame both ways and compares the pictures)"},
	{"keys": ["bench_threaded_v53"],
		"why": "V53 lane PERF (L3; data/combat/perf_v53.json): the Sandbox (client/bench/bench_view.gd) gives its battle view the sim host's thread, as the game does (V52's bench stepped inline). Client only: read by sim/operational/perf_v53/loader.gd from the one hook in the bench scene; BattleSim.step runs the same ticks on either thread and a --script run is never threaded (SimHost.wants_thread), so no replay or hash can see it (off = V52 exactly: PerfV53.force_v52(); FASTGUNS SWITCH and DAMAGE arms prove the off path, its THREAD arm the mirror)"},
	# V53 lead (S-2026-10-28-MEM, the MEMFIX fold): MEMGATE items 8-11's switch had no row
	{"keys": ["memfix_v53"],
		"why": "V53 MEMFIX (MEMGATE items 8-11, M3: zero visible change; data/memfix/memfix_v53.json, sim/common/memfix_v53/loader.gd): memory only. (1) the gravity well's ring meshes are cached by geometry (client/render/ring_cache.gd, client only); (2) the boards of one galaxy (X6Link, galaxy-file rebuilds) share one read-only hull catalogue instead of 108 ShipStats each. A battle replay builds no X6Link and draws nothing, and MEMFIX's SAME arm shows a fixture's state hash is the same shared or not; the ten hashes are identical on, off and on the base, so no replay can see it (off = V53 exactly: MemfixV53.force(0); MEMFIX-OFF and RINGLEAK-OFF prove the off path)"},
	{"keys": ["soak_x31"],
		"why": "X31 test-tools night (S-2026-10-25-TOOLS; data/soak/soak_x31.json): the six-seat soak is a TOOL (tools/soak/, sim/soak/), run by its own runner on an unwatched galaxy it builds itself (SoakCore); no battle fixture, replay or golden script loads it, and with it off or no seat started the game is V52 exactly (SoakData.force_v52(); the SOAKOFF gauge's ten hashes and its OFF and NOSEATS arms prove the off path; its control seats a bot in the normal game)"},
	{"keys": ["x26_contact_stage2"],
		"why": "V52 lane INTERDICT (X26 Stage 2; data/sensors/x26_contact_stage2.json): the estimated-contact card is drawn by client/sensors/x26_icons/ from the interdictor layer's plan and one switch-scoped minimap clearance in client/hud/system_panels.gd; nothing in the sim reads it, so no replay or hash can see it (off = V51 exactly: loader force_v51(); the HIDDENFIX and CATCH gauges prove the off path)"},
	{"keys": ["save_meta_v51"],
		"why": "V51 lane SAVEBUG (R-P50-8; data/save/save_x16.json): a save carries each object's metadata. Read by sim/save/loader.gd meta_on() and used only by the walker when a SAVE or LOAD runs (sim/save/snapshot.gd); a battle replay never saves, so no replay can see it (off = V50 exactly: loader force_v50(); YARDKEEP's control proves the off path)"},
	{"keys": ["save_galaxy_v50"],
		"why": "V50 lane SAVE (R-P49-7; data/save/save_x16.json): a save is the whole galaxy. Read by sim/save/loader.gd galaxy_on() and used only by the walker when a SAVE or LOAD runs (sim/save/snapshot.gd, galaxy_save.gd) and by client/save/*; a battle replay never saves, so no replay can see it (off = V49 exactly: loader force_v49(); GALAXYSAVE and GALSAVEUI-OLDDOORS prove the off path)"},
	{"keys": ["save_history_v53"],
		"why": "V53 lane SAVES (L8; Costa R-TT-2, R-TT-8, R-TT-13; data/save/save_x16.json): named saves in the shared Saves folder with a note, a 'Keep this for Claude' bank and the last minutes of orders. Read by sim/save/loader.gd history_on(), sim/save/history_v53.gd, banks.gd and save_file.gd, used only when a SAVE or LOAD runs, and by the order door's recorder (client/sim_host/sim_host.gd, client/app.gd), which only appends to a list in a static; nothing in BattleSim reads it, no golden fixture saves, so no replay can see it (off = V52 exactly: loader force_v52(); SHAREDDIR's OFF arm, FLAGKEEP's OFF arm and OLDSAVE prove the off path)"},
	{"keys": ["pirates_v53", "citadel_bays_v53"],
		"why": "V53 lane PIRATES (R-T10-6, G20-G22; data/pirates/pirates_v53.json): the pirate sites' v6 platforms and the Separatist Citadel (the board X6 builds from a site's V53 variant scenario on the demo map, which also carries the Citadel's two hangar pods) and a v6 rack's three tubes (a slot with `v53_tubes`, which only those hulls carry). A battle replay has no pirate side, no galaxy mover and no demo map (D-V49-16 pins it off), and no replayed hull carries a v6 platform, so no replay can see either switch (off = V52 exactly: PiratesV53.force_v52(); PIRATESTN's OFF arm, TORPRACK's controls and CITADEL's OFF arm prove the off path; tests/v52/test_piratestn.gd and test_piratehold.gd run with both off as V52's own gauges)"},
	{"keys": ["pirates_v52"],
		"why": "V52 lane PIRATES (G28-G31; data/pirates/pirates_v52.json): the pirate sites' gun platforms (the board X6 builds from a site's variant scenario on the demo map), the galaxy mover's refusal of a territorial faction's order and Relations' hostile-to-all rule for a listed faction. A battle replay has no pirate side, no galaxy mover and no demo map (D-V49-16 pins it off), so no replay can see it (off = V51 exactly: PiratesV52.force_v51(); PIRATESTN's OFF arm and PIRATEHOLD prove the off path)"},
	{"keys": ["preview_label", "engines", "canopy", "contrails", "floor", "bloom"],
		"why": "V52 lane CRAFT (L5): data/archer/tunables.json is the missile lab's approved_tunables_archer_v2.json BYTE FOR BYTE (sha256 1f26f5fd..., gauge ARCHER). Its top-level `flags` block is the lab preview's own presentation toggles (label, engine glow, canopy, contrails, floor, bloom); nothing in the game reads them (the only reader of the file, sim/operational/weapons/archer_v2/loader.gd, takes salvo / missile / target_ship). The game's switch is archer_v2 in data/archer/archer_v2.json (PUTBACK row above)"},
	{"keys": ["theme_v46"],
		"why": "V46 BT the theme tokens (data/ui/theme.json, UI theme rulings T1-T6, G1): presentation only, read by client/hud/theme/loader.gd and client/hud/style.gd; nothing in sim/ reads it, so no replay can see it (off = V45's tokens exactly: style.gd's V45_* block; UITOKENS' PUTBACK and UITOKENS-V45 arms)"},
	{"keys": ["shot_sounds_v45"],
		"why": "V45 B8 Astra's shot sounds (data/audio/shot_sounds_v45.json): presentation only, read by client/audio/config.gd; nothing in sim/ reads it, so no replay can see it (AUDIO's heard-vs-unheard battle check holds with it on)"},
	{"keys": ["missile_glow_a"],   ## V47 L6 (R-V47-8): the Archer engine glow, presentation only
		"why": "V47 L6 missile glow A at 4.5 px (data/fx/missile_glow_a.json): presentation only, read by client/fx/missile_glow/config.gd; nothing in sim/ reads it, so no replay can see it (off = V46_1's look: no glow sprite; L6NATIVE TRAILSAME shows the round untouched)"},
	{"keys": ["fighter_engines_x5", "engine_batch_v45"],   ## V45 B9: the batched trail drawing (off by the pixel rule), presentation only
		"why": "X5b Costa's approved fighter engines (data/fx/fighter_engines/engines_x5.json): presentation only, read by client/fx/fighter_engines/config.gd; nothing in sim/ reads it, so no replay can see it"},
	# V47 L5: FX-05 Stage 2 engines on UNSC / Covenant hulls (the way back is client/fx/engines/config.gd force_v46_1())
	{"keys": ["engines_fx05"],
		"why": "V47 L5 Costa's approved FX-05 Stage 2 engines (data/fx/engines_fx05.json): presentation only, read by client/fx/engines/config.gd and drawn by client/fx/engines/fx05_bridge.gd from the ship's state read-only; nothing in sim/ reads it, so no replay can see it (off = V46_1's plume / flare exactly: config.gd force_v46_1(); ENGINEFX05's SWITCH arm)"},
	{"keys": ["hull_damage_dmg01"],   ## V49 DAMAGE (B16): DMG-01 scars, fire, smoke trails, presentation only
		"why": "V49 lane DAMAGE DMG-01 on its ten capitals (data/fx/hull_damage_dmg01.json): presentation only, read by client/fx/hull_damage/loader.gd; the client resolves the sim's transient shot_hit events to hulls and never writes sim state, so no replay can see it (off = V48 exactly: no layer; HULLDAMAGE's OFF arm; loader force_v48())"},
	{"keys": ["dmg_floor_v52"],   ## V52 SALVAGE (G-DMG-4, N24 5 B): the fire / smoke pixel floor, presentation only
		"why": "V52 lane SALVAGE DMG-01's live pixel floor (fire never under 4 px, smoke never under 7 px; data/fx/hull_damage_dmg01.json): presentation only, read by client/fx/hull_damage/loader.gd and applied in layer.gd's draw; nothing in sim/ reads it, so no replay can see it (off = V51 exactly: DMGFLOOR's OFF arm; loader force_v51_back())"},
	# V49 SOUND (B17): Costa's SND-04 picks and Settings > Audio (the way back is client/audio/snd04/loader.gd force_v48())
	{"keys": ["sound_snd04"],
		"why": "V49 SOUND Costa's SND-04 picks + Settings > Audio (data/audio/sound_snd04.json): presentation only, read by client/audio/snd04/loader.gd; nothing in sim/ reads it, so no replay can see it (off = V48 exactly: loader.gd force_v48(); SND04's OFF arm; its A/B picks use the client's own rng, SND04 NORNG)"},
	# V49 lane ART (S-2026-10-18-V49, B8): Astra's FX-10 strike-craft deaths and UI-01 icons, presentation only
	{"keys": ["craft_deaths_fx10"],
		"why": "V49 ART FX-10 strike-craft deaths (data/fx/craft_deaths_fx10.json): presentation only, read by client/render/craft_deaths/loader.gd and drawn by client/render/craft_death_draw.gd from the sim's wrecks records read-only; nothing in sim/ reads it, so no replay can see it (off = V48's ring exactly: loader force_v48(); CRAFTDEATH's OFF arm)"},
	{"keys": ["ui_icons_ui01"],
		"why": "V49 ART UI-01 icons (data/ui/icons_ui01.json): presentation only, read by client/hud/ui_icons/loader.gd and drawn by client/hud/ui_icons.gd in four HUD slots; nothing in sim/ reads it, so no replay can see it (off = V48's marks exactly: loader force_v48(); UIICONS' OFF arm)"},
	{"keys": ["cis01_deaths_v49", "cis01_seams_v49"],
		"why": "V49 ART CIS-01's FX-06 r6 air and vents and its seams' owning-piece compositor (data/fx/cis01_v49.json): presentation only, read by client/render/cis01/loader.gd and drawn by client/render/cis01_draw.gd / cis01_pieces.gd from the sim's x13_deaths and wreck_pieces read-only; nothing in sim/ reads it, so no replay can see it (off = V48 exactly: loader force_v48(); CIS01's OFF arm)"},
	# V49 lane UI (S-2026-10-18-V49, kickoff B1): Costa's V48 play rulings R-P48-1/2/3/5/6/13/18/23 (the way back is client/hud/ui_v49/config.gd force_v48())
	# V50 lane GALAXY (S-2026-10-20-V50, L6): the galaxy map's ENV-02 planets and the world's own name, presentation only
	{"keys": ["galaxy_planets_v50", "world_names_v50"],
		"why": "V50 lane GALAXY the galaxy map's planets (data/ui/galaxy_planets_v50.json, R-P49-2) and each system's main world named by its own name (data/ui/world_names_v50.json): presentation only, read by client/galaxy/planets_v50/loader.gd and client/system/world_names/loader.gd; nothing in sim/ reads either, so no replay can see them (off = V49 exactly: loader force_v49(); MAPPLANETS' OFF arm, WORLDNAME's OFF arm)"},
	{"keys": ["shake_v49", "ui_scale_v49", "ship_panel_v49", "galaxy_pan_v49", "fleet_marker_select_v49", "route_on_click_v49"],
		"why": "V49 lane UI (data/ui/ui_v49.json): camera shake, UI zoom steps, the ship box, galaxy pan, the fleet-marker click, route on click; presentation and input only, read by client/hud/ui_v49/config.gd; nothing in sim/ reads it, so no replay can see it (off = V48 exactly; the ten hashes were run both ways)"},
	# V50 lane FIXES (S-2026-10-20-V50, L8): Costa's V49 play rulings R-P49-6/8/17 (the way back is each reader's force_v49())
	{"keys": ["snd04_levels_v50", "snd04_buses_v50"],
		"why": "V50 lane FIXES SND-04's levels and bus order (data/audio/sound_snd04.json): presentation only, read by client/audio/snd04/loader.gd and volume.gd; nothing in sim/ reads it, so no replay can see it (off = V49 exactly: loader force_v49(); SNDPLUMB's OFF arm, BUSROUTE's V49 arm)"},
	# V52 lane BINDS (S-2026-10-25-V52, L11; R-WOC-3, G-SOUND-12): the CIS death beats' sound peaks
	{"keys": ["cis_beat_peaks_v52"],
		"why": "V52 lane BINDS G-SOUND-12 the CIS death beats' sounds land on the peak of Astra's CIS FX-03 kit (data/audio/sound_snd04.json, client/audio/snd04/cis_peaks.gd): presentation only, read by client/audio/snd04/mix.gd; nothing in sim/ reads it, so no replay can see it (off = V51 exactly: loader.gd force_v51(); SNDCISPEAK's OFF arm)"},
	# V52 lane BINDS (S-2026-10-25-V52, L11; V48-ST-G3 first half): the civilian yard departure token module
	{"keys": ["departure_contract_v52"],
		"why": "V52 lane BINDS V48-ST-G3 the civilian yard departure token (data/stations/civilian_yard_departure_v52.json, sim/stations/departure/): the module exists and is gauged but no game system calls it yet, so no replay can see it (off = V51 exactly: loader.gd force_v51(); DEPARTURE needs the switch on to mint)"},
	{"keys": ["ship_panel_v50", "belt_box_v50"],
		"why": "V50 lane FIXES the ship panel at 75 % and the belt's box (data/ui/ui_v50.json): presentation only, read by client/hud/ui_v50/config.gd; nothing in sim/ reads it, so no replay can see it (off = V49 exactly: force_v49(); SHIPPANEL50's OFF arm, RINGBOX's V49 arm)"},
	# V51 lane MENU (S-2026-10-23-V51, L6; R-P50-11, R-T7-15): the front door (X23, adopted) and what L6 added to it
	{"keys": ["front_door_x23", "tests_menu_v51", "faction_quotes_v51"],
		"why": "V51 L6 MENU the front door (data/ui/front_door_x23.json, X23 adopted; data/ui/tests_menu_v51.json; data/ui/halo_quotes_v51.json): client entry routing and menu screens, read by client/front_door/*.gd and client/app.gd; nothing in sim/ reads them, so no replay can see them (off = V50's no-argument opening: REACH_FRONT_DOOR_X23=off; Tests.force_v50() and Quotes.force_v50() put back X23's menu and faction screen; MENUROUTE's MENU arm and STARTROUTE's QUOTE arm prove the off paths)"},
	# V52 lane DEATHS (S-2026-10-25-V52, L7; R-V52K-5): CIS-03's death kits and deck explosions
	{"keys": ["cis_death_kits_cis03", "cis_deck_explosions_cis03"],
		"why": "V52 L7 DEATHS CIS-03's exact archive (data/fx/cis_death_kits_cis03.json, frozen; data/fx/cis03_switches_v52.json has the V52 defaults and a `v51` block): presentation only, read by client/render/cis03/loader.gd and drawn by cis_fx03_v51.gd / cis01_draw.gd / cis03/alive_deck.gd from the sim's x13_deaths and live hulls read-only; nothing in sim/ reads it, so no replay can see it (off = V51 exactly: loader force_v51(); CIS03KIT's OFF arm)"},
	# V53 lane DEATHS (S-2026-10-28-V53, L9; R-P52-3, G27): CIS-03's live low-hull deck bursts off (the death keeps its bursts)
	{"keys": ["cis_deck_death_only_v53"],
		"why": "V53 L9 DEATHS R-P52-3 a living CIS hull draws no low-hull deck bursts (data/fx/cis03_switches_v53.json): presentation only, read by client/render/cis03/loader.gd and used by cis03/alive_deck.gd from live hulls read-only; nothing in sim/ reads it, so no replay can see it (off = V52 exactly: loader force_v52(); CISDEATHONLY's OFF arm)"},
	{"keys": ["fx07_stage2_v52"],
		"why": "V52 L7 DEATHS FX-07 Stage 2's Covenant torpedo / siege / comet looks and the large emitter's wind-up (data/fx/fx07_stage2_v52.json, D22 item 13 A): presentation only, read by client/fx/fx07_stage2/loader.gd and drawn by draw.gd from live mounts and rounds read-only; nothing in sim/ reads it, so no replay can see it (off = V51 exactly: loader force_v51(); FX07V's OFF arm)"},
	# V52 lane UI (S-2026-10-25-V52, L8; R-P51-7, R-P51-8, R-P51-11, R-V52K-6, R-WOC-1): the grouped Tests list and the UI switches
	{"keys": ["tests_menu_v53", "hover_card_v53", "planet_double_v53", "hover_lag_v53"],
		"why": "V53 L7 UI (data/ui/tests_menu_v53.json, data/ui/ui_v53.json): the V53 Tests list, the four-line ship hover card, the galaxy map's double-click window and the fleet-icon hover cache are client presentation and input, read by client/front_door/loader.gd, client/hud/ui_v53/loader.gd and the galaxy map; nothing in sim/ reads them, so no replay can see them (off = V52: Tests.force_v52() and UiV53.force_v52(); TESTSV53's OFF arm, HOVERCARD's OFF arm, PLANETDBL's RELAXED arm and HOVERLAG's V52SPIKE arm prove the off paths)"},
	# V54 lane UI (S-2026-10-29-V54, L10): the hover card on every hull, the gamer tag, no camera keys while typing, the jump point circles, the V54 Tests list
	{"keys": ["hover_card_all_v54", "gamer_tag_v54", "typing_keys_v54", "jump_markers_v54", "tests_menu_v54"],
		"why": "V54 L10 UI (data/ui/ui_v54.json, data/ui/tests_menu_v54.json): the always-on four-line hover card (and its Sandbox seat), the gamer tag in its brackets, the camera keys standing down while a text box has focus, the jump point circles and labels and the V54 Tests list are client presentation and input, read by client/hud/ui_v54/loader.gd and client/front_door/loader.gd; nothing in sim/ reads them, so no replay can see them (off = V53: UiV54.force_v53() and Tests.force_v53(); HOVERALL's V53 control, GAMERTAG's OFF arm, TYPINGKEYS' OFF arm, JUMPMARK's OFF arm and TESTSV54's OFF arm prove the off paths)"},
	# V55_1 lane KEYS (S-2026-10-31-V551, L5; AUD-22/23/26/32, G6-G9): the one key map, the one voice, the one clock, the one Esc ladder
	{"keys": ["keys_v551", "one_voice_v551", "one_clock_v551", "esc_ladder_v551"],
		"why": "V55_1 L5 KEYS (data/ui/keys_v551.json, read by client/hud/keys_v551/loader.gd): the key table both views read, Feedback.say's words, place and time, the campaign clock as the one clock (a watched board follows economy.speed) and the Esc ladder. Input and presentation only: nothing in sim/ reads the file, no battle replay can see it (off = V55's key handlers, toasts, two clocks and ladders exactly: REACH_KEYS_V551 / REACH_ONE_VOICE_V551 / REACH_ONE_CLOCK_V551 / REACH_ESC_LADDER_V551=off; KEYMAP, ONEVOICE, ONECLOCK and ESCLADDER's controls). The ten hashes run once with them ON: nothing moves"},
	# V55 lane FIXES (S-2026-10-30-V55, L9; items 3, 9, 10): Esc on the galaxy map, the bench's rotate handle, the Epoch silhouettes, the V55 Tests list
	{"keys": ["esc_galaxy_v55", "rotate_handle_v55", "silhouette_v55", "tests_menu_v55"],
		"why": "V55 L9 FIXES (data/ui/ui_v55.json, data/ui/tests_menu_v55.json): the Esc menu's layer going back to the end of the root after an app restart (client/hud/esc_menu.gd), the bench's rotate handle taking a press while a row is armed (client/bench/arena/placer.gd), the shield canopy bridge replacing a node made for another hull (client/shields/x14_bridge.gd) and the V55 Tests list are client presentation and input, read by client/hud/ui_v55/loader.gd and client/front_door/loader.gd; nothing in sim/ reads them, so no replay can see them (off = V54: UiV55.force_v54() and Tests.force_v54(); ESCGALAXY's OFF arm, ROTHANDLE's and NOSILHOUETTE's v54 controls and TESTSV55's OFF arm prove the off paths)"},
	{"keys": ["tests_menu_v52", "esc_menu_v52", "hull_number_v52", "focus_flash_v52", "over_command_pause_v52", "fleet_flag_hover_v52", "bench_clean_v52", "order_icons_v52"],
		"why": "V52 L8 UI (data/ui/tests_menu_v52.json, data/ui/ui_v52.json): the grouped Tests cards, the Esc menu rows, the ship box's hull number, the focus order's flash, the over-command clock, the fleet-flag hover card, the bench headers/log and the order icons are client presentation, read by client/front_door/tests_menu.gd and client/hud/ui_v52/loader.gd; nothing in sim/ reads them, so no replay can see them (off = V51: Tests.force_v51() and UiV52.force_v51(); TESTSGROUPS' OFF arm, ESCROUTE's ROWS arm, HULLNUM's OFF arm, FOCUSFLASH's control and UIFIXES' control prove the off paths)"},
	# V53 lane SANDBOX (L1) also wrote a row for balance_bench_x28 / defence_pivot_x28i2 / defence_orders_x28i2; the lead kept D-V53-11's rows above (one row per key).
	{"keys": ["sandbox_menu_v53", "arc_groups_v53", "dev_view_v53", "space_pause_v53", "strip_refusal_v53", "no_keep_v53"],
		"why": "V53 lane SANDBOX (data/bench/sandbox_v53.json): the main menu's Sandbox row, the arc groups and their opacity, the dev readout, SPACE, the strip's Move refusal and the closed Sandbox forgetting its edits are client presentation read by client/front_door/front_door.gd and client/bench/ through sim/bench/sandbox_v53/loader.gd; nothing in a battle sim reads them, so no replay can see them (off = X28I2's bench and V52's menu: force_v52(); SANDBOXROUTE's NOROW, ARCGROUPS' ONEHIDES, SPACEPAUSE's V52BINDING, DEVVIEW's EMPTY, NOKEEP's KEEP and STRIPMOVE's OFF controls prove the off paths)"},
	# V54 STREAM (S-2026-10-29-V54, L11, G37)
	{"keys": ["texture_stream_v54"],
		"why": "V54 STREAM (data/render/stream_v54.json): texture streaming, near/far, is client presentation: client/environment/approved_worlds.gd asks client/render/stream_v54/loader.gd which texture an ENV-03 planet, moon or ring draws (the master, or its generated BC7 copy); nothing in sim/ reads it, so no replay can see it (off = V53 exactly: REACH_TEXTURE_STREAM_V54=off, loader force_v53(); gauges STREAMBAND, STREAMMEM, STREAMLOOK)"},
	# V54 lane SHOTFX (S-2026-10-29-V54, L3): the shot looks and the Subjugator's three blasts at play zoom
	{"keys": ["bolt_smooth_v54", "heavy_bolt_short_v54", "coil_min_size_v54", "no_tracer_v54", "fx07_full_v54", "subj_play_zoom_v54"],
		"why": "V54 L3 SHOTFX (data/fx/shot_looks_v54.json + fx07_full_v54.json): rounds drawn between ticks, the heavy bolt's drawn length, the coilgun's screen floor, the plasma cannon's comet alone, the rest of FX-07 Stage 2 and the Subjugator's blasts at lod 0 are presentation only, read by client/fx/shot_looks_v54/loader.gd and drawn from live rounds and mounts read-only; nothing in sim/ reads them, so no replay can see them (off = V53 exactly: loader force_v53(); BOLTSMOOTH, FX07FULL and SUBJ3 control arms)"},
	{"keys": ["ghost_fix_v54", "rotate_all_v54", "craft_place_v54", "arc_pick_v54", "mults_v54", "dragbox_v54"],
		"why": "V54 lane BENCH (data/bench/bench_v54.json): the armed ghost idle fade and the deleted hull leaving no wreck, Q / E and the rotate handle, the placeable fighters and bombers, the per-weapon arc dropdown and its 0.5 opacity, the multipliers and the selection box fill are bench client code and bench commands read through sim/bench/bench_v54/loader.gd (BenchX28.active() only; the normal game never builds a board through BenchLayout, posts a bench command or opens the bench scene), and the box fix is a client draw; no battle replay can see any of them (off = V53 Sandbox: BenchV54.force_v53(); the controls of NOGHOST, ROTATEALL, ARCPICK, MULTS, DRAGBOX and CRAFTPLACE prove the off paths)"},
	# V54 lane STATS (L8; S-2026-10-29-V54)
	{"keys": ["stats_page_v54"],
		"why": "V54 lane STATS (data/bench/stats_v54.json): the stats page, its STATS button and the replay recorder are client presentation opened from the bench scene (BenchX28.active()); the headless runs read no sim state a battle replay can see and write none. Nothing in sim/operational reads the switch."},
	# V55_1 lane STATS (L12; S-2026-10-31-V551)
	{"keys": ["stats_tables_v551"],
		"why": "V55_1 lane STATS (data/bench/stats_tables_v551.json): the TABLES tab of the Sandbox stats page (the PD ratio, G19; the exchange rates, G20) is client presentation that only READS a results file written by tools/v551_stats_tables.gd; its rig (sim/bench/stats_v551/) runs only under BenchX28.active() from that tool or the gauges, never in a battle replay. Nothing in sim/operational reads the switch (off = V55 exactly: TablesV551.force_v55(); gauge STATSTABLES's TAB arm and its notab control)"},
	# V56 lane TUNE (L8; S-2026-11-01-V56)
	{"keys": ["tune_bench_v56"],
		"why": "V56 lane TUNE (data/bench/tune_v56.json): the SHOTS tab of the Sandbox stats page (a per-gun-family 'fewer, heavier shots' control, G29; the crowding readout, G30) and the PD table's Run button (GAP-V551-STATS-2) are client presentation opened from the bench scene (BenchX28.active()). The control writes only the Sandbox's own tuning overlay (damage a shot and reload of a weapon type), which the Sandbox forgets on close; the crowding sample reads the live sim between ticks and writes only its own table; the Run button starts a child process on the game's own data. Nothing in sim/operational reads the switch, so no battle replay can reach it (off = V55_1 exactly: TuneV56.force_v551(); gauges TUNEUI's OFF arm and SHOTSCALE, NOKEEP2, PDRUN with their controls)"},
	# V55 lane ASTRA (L12; S-2026-10-30-V55)
	{"keys": ["wake_n01_v56", "damage_8a_n01_v56", "ion_ring_v56", "canopies_n01_v56", "no_flare_v56"],
		"why": "V56 lane ASTRABIND (L6; data/fx/n01_v56.json, bound from Astra's accepted N01 packages by tools/v56_n01_bind.py; read by its ONE loader client/fx/n01_v56/loader.gd, which has force_v551(), reset() and the env overrides REACH_<SWITCH>): the new nuke wake, damage 8A on fresh hits, the FX-12 ion ring, the three CIS canopies and the retired engine flare are client drawing only (layers that read the sim and write nothing; the canopies are an X14 presentation row; no sim state, no sim RNG), so no battle replay or hash can see them. OFF = V55_1 is proved by gauges WAKEMATCH LIVE-OFF, CANOPYN01 OFF and NOFLARE DRAWN (the switch off draws what V55_1 drew) and the ten hashes equal the golden with them ON"},
	{"keys": ["fx11_deaths_v55"],
		"why": "V55 lanes ASTRA + FX11PORT (data/fx/fx11_deaths_v55.json, bound by tools/v54_fx11_bind.py from the accepted FX-11 Stage 2 archive; read by its ONE loader client/fx/fx11_v55/loader.gd, which has force_v54(), reset() and the env override REACH_FX11_DEATHS_V55): the approved FX-11 death looks are client drawing only (a layer under the World that reads the sim and writes nothing; no sim state, no sim RNG), so no battle replay or hash can see them. OFF = V54 exactly is proved by FX11DEATHS PROV-OFF (no node, no texture, V54 CIS layers) and the ten hashes equal the golden with the switch ON"},
	# V55 lane SIEGEFX (S-2026-10-30-V55, L7): Astra's siege comet / three-fan impact / beam contact / hull heat
	{"keys": ["siege_comet_v55", "siege_rupture_v55"],
		"why": "V55 L7 SIEGEFX (data/fx/siege_fx_v55.json): Astra's S-family shader looks for the siege round (the comet with its orbiters, the three-fan impact) are presentation only, read by client/fx/siege_fx_v55/loader.gd and drawn from live rounds and ships read-only in an HDR viewport laid over the canvas; nothing in sim/ reads them and no replay can see them (off = V54 exactly: loader force_v54(); SIEGECOMET control v54, SIEGERUPTURE control norupture)"},
	# V55_1 lane FX (S-2026-10-31-V551, L13; T14-O2 G22, G17-G18 G23): the Subjugator's centre blast on the split that happens, the beam contact and the hull heat
	{"keys": ["subj_blast_v551"],
		"why": "V55_1 L13 FX (data/deaths/subj_blast_v551.json, read only by sim/operational/deaths/subj_blast_v551/loader.gd): the Subjugator's centre blast on the first main split is a PURE function of the death record (pr_b5_center.gd event_v551 reads split_t, seam_t, open and the layout's seam points; it stores nothing, adds no key and no state, and no sim step calls it); only the client blast layer (client/render/pr_b5_blast_draw.gd) asks for it, so no battle replay or hash can see it (off = V55 exactly: BlastV551.force_v55() / REACH_SUBJ_BLAST_V551=off; SUBJBLAST's control --control=v55 and its OFF arm prove the off path)"},
	{"keys": ["beam_contact_v551", "hull_heat_v551"],
		"why": "V55_1 L13 FX (data/fx/contact_heat_v551.json, read only by client/fx/contact_heat_v551/loader.gd): Astra's beam contact and hull heat shader quads are presentation only, drawn by a layer that reads live beams, hulls and the hull art's transform and writes nothing; nothing in sim/ reads them, so no replay can see them (both OFF as shipped, G23: no Astra still; off = V55 exactly: no layer node, loader force_v55(); CONTACTHEAT's OFF arm and its data-gate control prove it)"},
	# V57 A3 (FIXSIM, S-2026-11-05-V57): the merge experiments' switches had no row (OUTSIDE red in V57's first lean gate).
	# Each is exempt with a reason that was CHECKED, not assumed: the OLDMODEL replays (venator, siege at V35; main at V36) run in this very file
	# with every one of them at its shipped value (ON) and still reproduce the recorded hashes, and the ten golden hashes equal V56_1's with them
	# on (docs/notes/v57/hashes_a1_copy_on.raw.txt). The readers named below are the only places they act.
	{"keys": ["tests_menu_v57"],
		"why": "V57 A1 (data/ui/tests_menu_v57.json): the V57 Tests list (V56_1's rows plus the merge's three '3D and boarding' rows), read by client/front_door/loader.gd (gauge TESTSLIST57); menu data, nothing under sim/ reads it"},
	{"keys": ["view3d_m01", "system3d_m02", "topdown_m02", "drop_m04"],
		"why": "MERGE-01 / MERGE-02 / MERGE-04 3D view and landing (data/view3d/view3d_m01.json, data/view3d/reach3d_m02.json, data/merge02/merge02_t1.json, data/fps/drop_m04.json): draw-side only, read by client/view3d_m01/ and client/battle_view.gd (a camera and a SubViewport that read the sim, never write it, R2); nothing under sim/ reads these four"},
	{"keys": ["net_m02", "soldiers_m02", "sabre_m02", "hangar_cover_m02", "motion_m021", "soldiers_net_m021", "colliders_m02", "rereg_m02"],
		"why": "MERGE-02 / MERGE-02_1 seats, soldiers and the hangar (data/merge02/merge02.json, data/merge021/motion.json): the two-seat network (client/merge02/net/), the R23 first-person world (fps/), the soldiers' motion and the bodies the 3D layer draws (client/merge02/hull_colliders_m02.gd, client/view3d_m01/drop_m04.gd); none is read under sim/, so no battle replay can reach them"},
	{"keys": ["sof_canon_m02", "wave_m02", "flight3d_m021", "shots_m02"],
		"why": "MERGE-02 / MERGE-02_1 sim hooks (data/merge02/merge02.json; sim/merge02/sof_canon.gd, wave.gd, door_m02.gd, sim/merge021/flight3d.gd). They are sim code but each acts only on its own object: sof_canon_m02 scales the Spirit of Fire hull alone (factor() is 1.0 for every other hull before any arithmetic); wave_m02 and flight3d_m021 act only while BattleSim.wave_m02 is non-empty, which only a scenario with \"merge02_wave\": true builds (merge02_reach, F9); shots_m02 only opens for a merge02 shot kind posted by the first-person world. No golden fixture or OLDMODEL replay carries any of the four, proved by the replays above matching with them on"},
	{"keys": ["tests_menu_v58"],
		"why": "V58 MENU (data/ui/tests_menu_v58.json): the V58 Tests list (V57's rows plus the V58 lanes' rows in 'V58 weekend'), read by client/front_door/loader.gd (gauge TESTSLIST58); menu data, nothing under sim/ reads it"},
	# V59 L3 (tests_menu_v59, S-2026-11-13-V59): the V59 Tests rows (data/ui/tests_menu_v59.json), read only by client/front_door/loader.gd
	{"keys": ["tests_menu_v59"],
		"why": "V59 L3 MENU (data/ui/tests_menu_v59.json): the V59 Tests rows (every row of the file, group(s) first) laid in front of the V58 list, read by client/front_door/loader.gd (gauge TESTSV59); menu data, nothing under sim/ reads it (off = the V58 list exactly: REACH_TESTS_MENU_V59=off)"},
	# V57_1 C3 (S-2026-11-05-V57, Part C): the slice-feel switches. Checked the same way as the merge rows above: the OLDMODEL replays and the ten
	# golden hashes reproduce with all nine ON (docs/notes/v571/hashes_c3_on.raw.txt = V57's).
	{"keys": ["minspeed_v571", "turntrade_v571", "nearhangar_v571", "variety_v571", "react_v571", "press_v571", "nopush_v571"],
		"why": "V57_1 C1 (data/merge021/slice_flight_v571.json, read only by sim/merge021/slice_v571/loader.gd through sim/merge021/slice_flight_v571.gd): the Spirit wave's flight feel (speed floors, the turn trade, the bay floor, seeded variety, reactions, pressing, steering-only avoidance). Sim code, but every use sits in sim/merge02/wave.gd and sim/merge021/flight3d.gd, which act only while BattleSim.wave_m02 is non-empty (a scenario with merge02_wave, F9), plus the player's own craft in fps/; no golden fixture or OLDMODEL replay flies a wave, proved by the replays and hashes matching with them on (off = V57 exactly: REACH_<FLAG>=off)"},
	{"keys": ["trails_v571"],
		"why": "V57_1 C1 (data/merge021/slice_flight_v571.json): engine ribbons in the 3D layer (client/merge021/trails_v571.gd): draw-side only, reads the sim, writes nothing; nothing under sim/ reads it"},
	{"keys": ["reaim_v572", "trails2d_v572"],
		"why": "V57_2 FLIGHT (data/v572/flight.json, read only by sim/v572/flight/loader.gd; the Python judge reads the reaim flag): reaim_v572 only picks which bars the feel judge (tools/merge021/feel_flight.py) holds the Spirit wave to, no game code reads it; trails2d_v572 is the 2D engine trail layer (client/merge021/trails2d_v572.gd, one hook in client/render/world_view.gd): draw-side only, reads the sim, writes nothing, nothing under sim/ reads it, so no battle replay can reach it (off = V57_1 exactly: REACH_TRAILS2D_V572=off)"},
	# V57_2 SOLDIERS: the UNSC kit bodies (data/v572/soldiers.json, read only by fps/merge02/kit_v572/loader.gd). First-person world only (fps/merge02/ph_loader.gd picks the model file, soldier.gd and fps/merge021/motion.gd drive the extra joints); nothing under sim/ reads it, so no battle replay can reach it (off = V57_1 exactly: REACH_UNSC_SOLDIERS_V572=off)
	{"keys": ["unsc_soldiers_v572"],
		"why": "V57_2 SOLDIERS (data/v572/soldiers.json, read only by fps/merge02/kit_v572/loader.gd): the UNSC Marine and ODST bodies with elbows and knees replace the placeholder boxes in the first-person world (ph_loader.gd, soldier.gd, motion.gd); nothing under sim/ reads it, so no battle replay or hash can see it (off = V57_1 exactly: REACH_UNSC_SOLDIERS_V572=off; SOLDIERKIT's OFF arm and its stuck control prove the off path)"},
	{"keys": ["sins_models_v572"],
		"why": "V57_2 MODELS (data/v572/models.json, read only by client/merge02/sins_v572.gd): the Sins model rows of the 3D view (client/merge02/model_table.gd) and the FPS Sabre mesh; draw side only, nothing under sim/ reads it; the ten golden hashes are unmoved with it ON (client-only change)"},
	{"keys": ["soldier_spread_v571"],
		"why": "V57_1 C2 (data/merge021/slice_soldiers_v571.json, read only by fps/merge02/spread_v571.gd): soldiers spread by move orders instead of a position push (R-T18-7); first-person world only (fps/merge02/director.gd, brain.gd); nothing under sim/ reads it, so no battle replay can reach it (off = V57 exactly: REACH_SOLDIER_SPREAD_V571=off)"},
	# V58 CRAFT (S-2026-11-06-V58): the craft switches (data/v58/craft.json via fps/v58/loader.gd; turn2x_v58 in data/merge021/slice_flight_v571.json via sim/merge021/slice_flight_v571.gd)
	{"keys": ["nostuck_v58", "exit_always_v58", "esc_seated_v58", "sabre_title_v58", "turn2x_v58"],
		"why": "V58 CRAFT: the first-person craft rules (crash rule G4, crawl, exit, Esc menu status line, HUD title; fps/ only) and turn2x_v58, the turn radius 2x of the MERGE-02 wave escort (sim/merge021/flight3d.gd fighter_step, only the merge02_reach slice's wave calls it; no golden battle fixture runs the wave, ten hashes unmoved); off = V57_2 exactly (REACH_NOSTUCK_V58=off and so on)"},
	# V58 WAVES (S-2026-11-07): the Covenant wave director (data/v58/waves.json via sim/v58/loader_sim.gd)
	{"keys": ["wave_director_v58", "wave_scale_v58", "wave_depart_v58", "npc_fight_v58"],
		"why": "V58 WAVES: the wave director's timetable, scaling, the Spirits' leaving after they unload and the NPC overlay run only from BattleSim.step's `not wave_m02.is_empty()` block and the F9 door of a board whose scenario says wave_director_v58 (data/scenarios/waves_v58.json); no golden battle fixture has a wave board (wave_m02 stays {}), ten hashes unmoved; off = V57_2 exactly (REACH_WAVE_DIRECTOR_V58=off and so on)"},
	# V58 SIX (S-2026-11-07, wave 4): six seats on one host (data/v58/six.json via fps/v58/loader.gd and sim/v58/loader_sim.gd)
	{"keys": ["digest_negzero_v58", "digest_state_v58", "seats_v58", "rejoin_v58"],
		"why": "V58 SIX: the net digest and the seats (client/merge02/net/*, sim/merge02/door_m02.gd seat_ok): they run only in the M02 host/seat processes and the MERGE-02 net gauges, never in a golden battle fixture or the old-model checks; digest_negzero_v58 normalises a negative zero after the float32 narrowing, digest_state_v58 puts the wave director and the pool in the digest and mirrors the pool, seats_v58 lets commander2..pilot6 join (up to six), rejoin_v58 lets a seat come back; off = V57_2 exactly (REACH_SEATS_V58=off and so on)"},
	# V58 PATHC (S-2026-11-06-V58): craft pathing (data/v58/pathc.json via fps/v58/loader.gd; dogfight_v58, weave_v58, phantom_wave_v58 in data/merge021/slice_flight_v571.json via sim/merge021/slice_flight_v571.gd)
	{"keys": ["dogfight_v58", "weave_v58", "phantom_wave_v58", "trails2d_astra_v58", "astra_craft3d_v58"],
		"why": "V58 PATHC: the MERGE-02 wave's escort pass cycle, the dropship weave and the Phantom's name (sim/merge021/flight3d.gd, sim/merge02/wave.gd; only the merge02_reach slice's wave calls them, no golden battle fixture runs the wave, ten hashes unmoved), the 2D trail's life and colours (client/merge021/trails2d_v572.gd) and the 3D candidate model rows (client/merge02/astra_b1_v58.gd): none is read by a battle fixture; off = V57_2 exactly (REACH_DOGFIGHT_V58=off and so on)"},
	# V58 REACH (S-2026-11-07-V58, wave 3): the Reach map and its candidate models (data/v58/reach.json via fps/v58/loader.gd and sim/v58/loader_sim.gd)
	{"keys": ["reach_map_v58", "astra_stations_v58"],
		"why": "V58 REACH (data/v58/reach.json): reach_map_v58 names the new scenario data/scenarios/reach_v58.json and its table (sim/v58/reach/map.gd, read by ECON/SCRIPT/ROLES); no golden fixture names that scenario and nothing in a battle reads the table, so no replay can reach it; astra_stations_v58 layers Astra's N07-B2/B3 candidate 3D model rows over the model table (client/merge02/astra_b23_v58.gd, 3D view only, nothing under sim/); the ten golden hashes are unmoved with both ON; off = V57_2 exactly (REACH_REACH_MAP_V58=off, REACH_ASTRA_STATIONS_V58=off)"},
	# V58 ANIMVEH (S-2026-11-06-V58): the animation and vehicle switches (data/v58/animveh.json via fps/v58/loader.gd)
	{"keys": ["kit_doors_v58", "hangar_doors_v58", "gear_v58", "canopy_v58", "hog_turret_v58", "hog_seats_v58", "hog_wheels_v58", "pelican_carry_v58"],
		"why": "V58 ANIMVEH (data/v58/animveh.json, read only by fps/v58/loader.gd): sliding kit doors in builder maps, landing gear and canopy animation, the Warthog's chaingun, seats, steering wheel and shocks, the Pelican's cargo hook; first-person world and the builder only (fps/, nothing under sim/ reads them), so no battle replay can reach them; off = V57_2 exactly (REACH_KIT_DOORS_V58=off and so on)"},
	# V58 SPACEFX (S-2026-11-07-V58, wave 5): the 3D commander view's space art (data/v58/spacefx.json via fps/v58/loader.gd)
	{"keys": ["astra_craft_i2_v58", "shield_fx_v58", "damage_fx_v58", "debris_fx_v58", "jump_fx_v58", "interdictor_fx_v58", "phantom_r08_v58"],
		"why": "V58 SPACEFX (data/v58/spacefx.json, read only by fps/v58/loader.gd): Astra's N07-B5 shield fits, damage stages and debris/wreck pieces, N07-B6 jump boundary and interdictor emissions, N07-B11 second-pass craft rows and the R08 Phantom, drawn on the 3D commander view's models (client/view3d_m01/space_fx_v58.gd, client/merge02/astra_b11_v58.gd); presentation only: they read the sim (shield_hit events, hit points, wrecks, jump points, the interdiction plan) and write nothing, nothing under sim/ reads them, so no battle replay can reach them (off = V57_2 exactly)."},
	# V58 SPACEFX2 (S-2026-11-07-V58, wave 6): the 3D commander view's space art round two (data/v58/spacefx2.json via fps/v58/loader.gd)
	{"keys": ["hulls_i2_v58", "platforms_i2_v58", "cov_interdictor_v58", "death_burst_v58", "fresh_flash_v58", "shield_life_v58", "salvage_fx3d_v58", "r08_stations_v58"],
		"why": "V58 SPACEFX2 (data/v58/spacefx2.json, read only by fps/v58/loader.gd): N07-B11 I2 rows of the other 13 hulls, the B2 platform I2 and the Covenant interdictor module row (client/merge02/astra_b11b_v58.gd), death bursts, fresh-hit flashes, the shield lifecycle, the salvage cues and the R08 turret stations (client/view3d_m01/space_fx_v58.gd), drawn on the 3D commander view; presentation only: they read the sim (hit points, shot_hit events, wrecks, gen_online, the yards' jobs) and write nothing, nothing under sim/ reads them, so no battle replay can reach them (off = SPACEFX's tree exactly)"},
	# V58 FIXFX (S-2026-11-07-V58, wave 7): a presentation fix (data/v58/fixfx.json via fps/v58/loader.gd)
	{"keys": ["burst_seed_v58"],
		"why": "V58 FIXFX (data/v58/fixfx.json, read only by fps/v58/loader.gd): the death burst's noise seed is bounded (client/view3d_m01/space_fx_v58.gd) so the burst draws; presentation only: it reads the sim's wreck seed and writes nothing, nothing under sim/ reads it, so no battle replay can reach it (off = SPACEFX2's tree exact: REACH_BURST_SEED_V58=off)"},
	# V58 ESCMENU (S-2026-11-08-V58, wave 12): the level pause menu and the scene-exit frees (data/v58/escmenu.json via fps/v58/loader.gd)
	{"keys": ["esc_menu_levels_v58", "scene_exit_free_v58"],
		"why": "V58 ESCMENU (data/v58/escmenu.json, read only by fps/v58/loader.gd): Esc in a level scene (fps/board, fps/v58/ground_v58, fps/v58/split, fps/builder, the bodies catalogue) opens the level pause menu (fps/v58/level_menu_v58.gd) instead of quitting, and the interior kit's cached template models (fps/builder/lib.gd) are freed when a level leaves the tree; presentation and teardown only: nothing under sim/ reads either, so no battle replay can reach them (off = Esc quits and the templates are left at exit: REACH_ESC_MENU_LEVELS_V58=off, REACH_SCENE_EXIT_FREE_V58=off)"},
	# V58 KEREL (S-2026-11-09-V58, wave 13): the Kerel, map 2 (data/v58/kerel.json via fps/v58/loader.gd)
	{"keys": ["kerel_map_v58", "kerel_fuse_v58", "kerel_defence_v58", "kerel_fireteam_v58", "kerel_arms_v58"],
		"why": "V58 KEREL (data/v58/kerel.json, read only by fps/v58/loader.gd): the Kerel boarding scene's big hangar (fps/v58/kerel_v58.gd built in fps/board/board.gd), its 30 s fuse, the defenders' hearing, chase and plant alarm, the Marines' fireteam, the boarder's rifle and the fight's library sounds (fps/v58/kerel_arms_v58.gd, fps/board/night3_v58.gd, the soldiers' public API); first-person boarding scene only, nothing under sim/ reads them, so no battle replay or hash can reach them (off = the wave-13 base exactly: REACH_KEREL_MAP_V58=off, REACH_KEREL_FUSE_V58=off, REACH_KEREL_DEFENCE_V58=off, REACH_KEREL_FIRETEAM_V58=off, REACH_KEREL_ARMS_V58=off)"},
	# V58 MAPSPIRIT (S-2026-11-08-V58, wave 12): the Spirit hangar map and its hold point (data/v58/mapspirit.json via fps/v58/loader.gd)
	{"keys": ["mapspirit_layout_v58", "hold_point_v58"],
		"why": "V58 MAPSPIRIT (data/v58/mapspirit.json, read only by fps/v58/loader.gd): the FPS Spirit hangar's layout (parked craft against the walls, the cover list, the trench, the soldiers' walking grid reaching the forward door) and the King of the Hill hold point (the Marines' posts, the Covenant squads' goal, the HUD and M-map marker), all in the body/FPS world (fps/merge02, fps/v58/objective_v58.gd, fps/ui); nothing under sim/ reads them and the Spirit landing slots (data/v572/hangar.json, read by sim/merge02/loader.gd) are unchanged, so no battle replay or hash can reach them (off = the wave-12 hangar exactly: REACH_MAPSPIRIT_LAYOUT_V58=off, REACH_HOLD_POINT_V58=off)"},
	# V58 MAPSPIRIT2 (S-2026-11-09-V58, wave 14): the symmetric Spirit hangar (Costa's ruling R-V58-P-10)
	{"keys": ["mapspirit_sym_v58", "mapspirit_twins_v58"],
		"why": "V58 MAPSPIRIT2 (data/v58/mapspirit.json values.sym, read only by fps/v58/loader.gd through fps/v58/mapspirit_v58.gd): the FPS Spirit hangar's mirrored layout (cover and trench about the centre line, the Marines facing aft, goals and lane waypoints in pairs, static parked twins of the paired craft, the rover and its road on the line); body/FPS world only (fps/merge02, fps/world/presentation.gd); nothing under sim/ reads it and the Spirit landing slots (data/v572/hangar.json, read by sim/merge02/loader.gd) are unchanged, so no battle replay or hash can reach it (off = the wave-13 hangar exactly: REACH_MAPSPIRIT_SYM_V58=off)"},
	# V58 SOUNDS (S-2026-11-09-V58, wave 13): the body's walking and reload sound slots (data/v58/sounds.json via fps/v58/loader.gd)
	{"keys": ["body_sounds_v58"],
		"why": "V58 SOUNDS (data/v58/sounds.json, read only by fps/v58/loader.gd): which file the FPS body plays for its footstep, land, jump and reload ids (fps/systems/audio.gd foley_source); a presentation choice in the body/FPS world, nothing under sim/ reads it, so no battle replay or hash can reach it (off = R23's own files exactly: REACH_BODY_SOUNDS_V58=off)"},
	# V58 VEHCREW (S-2026-11-09-V58, wave 13): the body seated in vehicles, getting out while moving, crews in vehicles (data/v58/vehcrew.json via fps/v58/loader.gd)
	{"keys": ["seat_figure_v58", "exit_moving_v58", "exit_drift_v58", "crew_ai_v58", "crew_cov_v58"],
		"why": "V58 VEHCREW (data/v58/vehcrew.json, read only by fps/v58/loader.gd): the first-person hangar only (fps/v58/seat_v58.gd, fps/v58/crew_v58.gd, hooks in fps/systems/possession.gd, fps/actors/rover/controller.gd, fps/actors/dropship/controller.gd, fps/v58/vehicle_v58.gd, fps/merge02/brain.gd, fps/merge02/soldier.gd, fps/merge02/director.gd, fps/systems/demo.gd): a seated figure drawn in a land vehicle, E out of a moving vehicle or a hangar craft (the vehicle coasts, the craft drifts and settles), Marines and Covenant crewing vehicles; nothing under sim/ reads them, so no battle replay or hash can reach them (off = the wave-13 base exactly: REACH_SEAT_FIGURE_V58=off, REACH_EXIT_MOVING_V58=off, REACH_EXIT_DRIFT_V58=off, REACH_CREW_AI_V58=off, REACH_CREW_COV_V58=off)"},
	# V58 VEHEXIT (S-2026-11-09-V58, wave 14): leaving a moving craft keeps a share of its velocity and falls (data/v58/vehexit.json via fps/v58/loader.gd)
	{"keys": ["exit_fall_v58", "seat_swap_one_v58"],
		"why": "V58 VEHEXIT (data/v58/vehexit.json, read only by fps/v58/loader.gd; Costa R-V58-C-11): E out of a craft at speed inside the first-person hangar puts the body behind the tail at the craft's height with a share of its velocity, so it falls under the body's own gravity and lands by the body's existing landing rule (fps/v58/seat_v58.gd, hook in fps/systems/possession.gd); the body/FPS world only, nothing under sim/ reads it, so no battle replay or hash can reach it (off = VEHCREW's exit exactly: REACH_EXIT_FALL_V58=off)"},
	# V58 SMP1 (S-2026-11-06-V58, wave 15, Mon 9 Nov): the Spirit as a shared transport (data/v58/smp1.json via sim/v58/loader_sim.gd)
	{"keys": ["smp1_v58"],
		"why": "V58 SMP1 (data/v58/smp1.json, read by sim/v58/loader_sim.gd; R-T20-2, SM-A1-10, SM-A1-11): a Spirit's wave record gets an orders machine and a cargo machine (sim/merge02/transport_sm.gd), the wave director issues its leave, recall, reap and summon through BattleSim.apply_order (`merge02_transport`) and reads the state through WaveM02.transport_read, and a Spirit left on its pad can be told to leave by any driver. A sim change that moves nothing: the old `state` and `t` fields stay in the record, derived, and gauge SMTRANSPORT proves the waves_v58 board ends on the same signature ON and OFF (3D and flat flight), and that a base save loads. Off = the wave-14 base exactly (REACH_SMP1_V58=off: the old words written directly, the director writing members, slots and Ship.state itself)"},
	# V58 NIGHTFIX (S-2026-11-06-V58, wave 15): the night can be lost; the wave director re-tasks or retires its idle raiders (data/v58/nightfix.json via sim/v58/loader_sim.gd)
	{"keys": ["night_loss_v58", "raider_retask_v58"],
		"why": "V58 NIGHTFIX (data/v58/nightfix.json, read by sim/v58/loader_sim.gd; review cards C5-01, C5-03): night_loss_v58 raises the night's reach_falls in the beat runner (sim/v58/night/beats.gd) when the main base hull is gone; the beat state lives in a sim object's meta and only a night run (NIGHTRUN, the Tests overlay) steps beats, so no battle fixture, replay or golden hash sees it. raider_retask_v58 changes only the wave director's fallback scan (sim/v58/waves/director.gd), which runs only on a board that opts into the director's timetable (reach_v58) after the Spirit of Fire is gone: the nine golden fixtures never run it (off = the wave-14 merge copy: REACH_NIGHT_LOSS_V58=off, REACH_RAIDER_RETASK_V58=off)"},
	# V58 SMP2 (S-2026-11-06-V58, wave 15): the one weapon machine of the player's rifle and the soldier's gun, bug 3's throw gate (data/v58/smp2.json via fps/v58/loader.gd)
	{"keys": ["weapon_sm_v58", "throw_gate_v58"],
		"why": "V58 SMP2 (data/v58/smp2.json, read only by fps/v58/loader.gd; listed in sim/v58/loader_sim.gd's reader table, which reads no SMP2 flag): the first-person guns only (fps/weapons/weapon_sm.gd, fps/weapons/rifle.gd, fps/merge02/weapon.gd, hooks in fps/v58/arms_v58.gd and fps/ui/hud.gd): weapon_sm_v58 names the gun's state through one table (a mirror of the timers; the soldier fight is equal ON and OFF, SMWEAPON-GUN/-FIGHT), throw_gate_v58 makes a grenade throw block the rifle's shot and cancel its reload (bug 3); nothing under sim/ reads them, so no battle replay or hash can reach them (off = the wave-14 base exactly: REACH_WEAPON_SM_V58=off, REACH_THROW_GATE_V58=off)"},
	# V58 FIXSEAT (S-2026-11-06-V58, wave 15): the review's seat and door fixes (data/v58/fixseat.json via fps/v58/loader.gd)
	{"keys": ["release_crew_v58", "bail_settle_v58", "refuse_keep_crew_v58", "door_vehicles_v58"],
		"why": "V58 FIXSEAT (data/v58/fixseat.json, read only by fps/v58/loader.gd; cards C3-01, C4-02, C4-01, C4-09, C4-07): the first-person hangar only (fps/systems/possession.gd, fps/v58/seat_v58.gd, fps/v58/crew_v58.gd, fps/v58/hangar_doors_v58.gd, fps/v58/foefire_v58.gd, fps/actors/rover/controller.gd): a death or reset in a crewed vehicle keeps it crewed, a bailed-out craft lands itself, a refused boarding keeps a lone Marine in his seat, the hangar doors open for every vehicle; nothing under sim/ reads them, so no battle replay or hash can reach them (off = the wave-14 base exactly: REACH_RELEASE_CREW_V58=off, REACH_BAIL_SETTLE_V58=off, REACH_REFUSE_KEEP_CREW_V58=off, REACH_DOOR_VEHICLES_V58=off)"},
	# V58 FIXSOLDIER (S-2026-11-06-V58, wave 15): soldiers that hold, retreat and fill (data/v58/fixsoldier.json via fps/v58/loader.gd)
	{"keys": ["leash_cover_v58", "retreat_hold_v58", "npc60_mix_v58"],
		"why": "V58 FIXSOLDIER (data/v58/fixsoldier.json, read only by fps/v58/loader.gd; listed in sim/v58/loader_sim.gd's reader table, which reads none of these flags): the first-person hangar soldiers only (fps/merge02/brain.gd, fps/v58/objective_v58.gd, fps/v58/npc60_v58.gd): a holding soldier's cover and flank stay inside his leash, the plain retreat keeps its state, the NPC60 top-up keeps the Elites; the battle sim and its replays never load R23's soldiers, no golden hash reads them (off = the wave-14 tree: REACH_LEASH_COVER_V58=off, REACH_RETREAT_HOLD_V58=off, REACH_NPC60_MIX_V58=off)"},
	# V58 REQ1 (S-2026-11-06-V58, wave 16): the vehicle requisition terminal, Stage 1 (data/v58/req.json via fps/v58/loader.gd)
	{"keys": ["req_terminal_v58", "req_key_v58", "req_unlimited_v58", "req_esc_v58", "req_preload_v58"],
		"why": "V58 REQ1 (data/v58/req.json, read only by fps/v58/loader.gd through fps/v58/req/cfg.gd; listed in sim/v58/loader_sim.gd's reader table, which reads none of these flags): the first-person Spirit hangar only (fps/v58/req/*, hooks in fps/systems/demo.gd, ship_systems.gd, input_router.gd, fps/ui/hud.gd, fps/points/ledger.gd, fps/v58/helpkeys_v58.gd, fps/v58/crew_v58.gd): a terminal, pads and a menu that requisitions a vehicle through the factories and seats the asker through the existing seat doors; nothing under sim/ reads them, so no battle replay or hash can reach them (off = the wave-15 base exactly: REACH_REQ_TERMINAL_V58=off, REACH_REQ_KEY_V58=off, REACH_REQ_UNLIMITED_V58=off, REACH_REQ_ESC_V58=off, REACH_REQ_PRELOAD_V58=off)"},
	# V58 SQUAD (S-2026-11-06-V58, wave 17, R-V58-CP6-M9): the Marine squad the player commands (data/v58/squad.json via fps/v58/loader.gd)
	{"keys": ["squad_v58", "squad_spirit_v58", "squad_follow_v58", "squad_board_v58", "squad_seats_v58", "squad_guard_v58", "squad_crew_priority_v58"],
		"why": "V58 SQUAD (data/v58/squad.json, read only by fps/v58/loader.gd; listed in sim/v58/loader_sim.gd's reader table, which reads none of these flags): the first-person hangar soldiers only (fps/v58/squad_v58.gd, hooks in fps/systems/demo.gd, fps/systems/possession.gd, fps/v58/crew_v58.gd, fps/actors/dropship/controller.gd): a four-Marine squad with a leader, E on the leader opens Guard here / Follow me, followers board the player's vehicle through the crew seat door, guards take cover; the battle sim and its replays never load R23's soldiers, no golden hash reads them (off = the wave-16 base: REACH_SQUAD_V58=off and the others)"},
	# V58_1 HANGAR (S-2026-11-13-V581, lead, D-V581-16): the Spirits stay under the hangar roof; nose-out parking (ships OFF) (data/v581/hangar.json, read only by sim/v581/loader_sim.gd)
	{"keys": ["hangar_v581", "ceiling_v581", "noseout_v581"],
		"why": "V58_1 HANGAR (data/v581/hangar.json, read only by sim/v581/loader_sim.gd): ceiling_v581 is sim code, but its only use sits in sim/merge02/wave.gd (the height of the Spirits' queue front place and an enter guard), which acts only while BattleSim.wave_m02 is non-empty (a scenario with merge02_wave, F9); no golden fixture or OLDMODEL replay flies a wave, proved by the ten hashes matching golden with it on (docs/notes/v581/merge/). noseout_v581 (ships OFF) turns parked craft in the first-person hangar only (fps/merge02/hangar_v572.gd, fps/v58/mapspirit_v58.gd); nothing a battle fixture reads (off = V58 exactly: REACH_CEILING_V581=off, REACH_NOSEOUT_V581=off, REACH_HANGAR_V581=off)"},
	# V58_1 TANKTILT (S-2026-11-13-V581, lead, D-V581-16): the sign of the Scorpion's drawn throttle lean (data/v581/tanktilt.json, read only by fps/v581/tanktilt.gd)
	{"keys": ["tanktilt_v581"],
		"why": "V58_1 TANKTILT (data/v581/tanktilt.json, read only by fps/v581/tanktilt.gd): the sign of the Scorpion's drawn throttle lean (fps/v58/vehicle_v58.gd, the Model node only; the physics body is untouched); first-person drawing, nothing under sim/ reads it and no battle replay reaches it (off = V58: REACH_TANKTILT_V581=off)"},
	# V59 HUDTEXT (S-2026-11-13-V59): no text over its neighbour or cut at an edge (data/v59/hudtext.json, read only by fps/v59/hudtext/loader.gd)
	{"keys": ["hudtext_v59"],
		"why": "V59 HUDTEXT (data/v59/hudtext.json, read only by fps/v59/hudtext/loader.gd): the DEV panel steps clear of the OUTPOST FOUNDED banner (client/view3d_m01/dev_panel_v58.gd, client/sites/first_outpost_ui.gd), the FPS minimap's labels and the weapon-rack tags are placed clear of each other and inside their edges (fps/ui/minimap.gd, fps/v58/arms_v58.gd, fps/v59/hudtext/place.gd), the pause and Settings footnote wraps inside its panel (client/hud/esc_menu.gd); client drawing only, nothing under sim/ reads it and no battle replay reaches it (off = V58_1: REACH_HUDTEXT_V59=off)"},
	# V59 NPCDOORS (S-2026-11-13-V59, lane NPCDOORS): crewed vehicles plan their own route (data/v59/npcdoors.json, read only by fps/v59/npcdoors/loader.gd)
	{"keys": ["npcdoors_v59"],
		"why": "V59 NPCDOORS (data/v59/npcdoors.json, read only by fps/v59/npcdoors/loader.gd): the route a crewed vehicle drives in the first-person hangar (fps/v59/npcdoors/planner.gd, one hook in fps/v58/crew_v58.gd _think); it never touches the soldiers' grid or planner and nothing under sim/ reads it, so no battle replay can reach it (off = V58_1: REACH_NPCDOORS_V59=off)"},
	# V59 L3 (squadmind_v59, S-2026-11-13-V59): the soldiers' proof (data/v59/squadmind.json, read only by fps/v59/squadmind/loader.gd)
	{"keys": ["squadmind_v59", "unwedge_all_v59"],
		"why": "V59 L3 SQUADMIND (data/v59/squadmind.json, read only by fps/v59/squadmind/loader.gd): squadmind_v59 = the Tests row 'Squad fight (V59 proof)' (OFF in its file, ON only by the row's env) and unwedge_all_v59 = today's brain ends any pinned move, not only a run to cover (hunt card H3-4); the soldiers live in fps/, nothing under sim/ reads it and no battle replay reaches it (off = V58_1: REACH_SQUADMIND_V59=off, REACH_UNWEDGE_ALL_V59=off)"},
	# V59 ESCMENU (S-2026-11-14-V59, W2b): one Esc menu in every scene (data/v59/escmenu.json, read only by fps/v59/escmenu/loader.gd)
	{"keys": ["escmenu_v59"],
		"why": "V59 ESCMENU (data/v59/escmenu.json, read only by fps/v59/escmenu/loader.gd): Esc opens the commander's menu (client/hud/esc_menu.gd) in every scene, R23's pause panel and V58's level menu never show (fps/ui/hud.gd, fps/systems/demo.gd, fps/v58/level_menu_v58.gd, fps/v59/escmenu/level_host.gd), Esc inside SETTINGS or LOAD on the title screen goes back one step, every pointer change goes through fps/v59/escmenu/pointer.gd; client and first-person scenes only, nothing under sim/ reads it and no battle replay reaches it (off = V58_1: REACH_ESCMENU_V59=off)"},
	# V58_1 F8BODY (S-2026-11-13-V581, lead, D-V581-16): F8 back returns the player to the body he left (data/v581/f8body.json, read only by fps/v581/f8body/loader.gd)
	{"keys": ["f8body_v581"],
		"why": "V58_1 F8BODY (data/v581/f8body.json, read only by fps/v581/f8body/loader.gd): the drop into a hangar keeps the on-foot body's place, facing, gun and health on a return (client/view3d_m01/drop_m04.gd, fps/v581/f8body/keep.gd); client only, nothing under sim/ reads it and no battle replay reaches it (off = V58: REACH_F8BODY_V581=off)"},
	# V59 FEELB2 (S-2026-11-14-V59, W2b lane FEELB2): the requisition terminal's Marines, GET IN, the menu closing when enemies arrive, spawn facing, Astra's LRV (data/v59/feelb2.json, read only by fps/v59/feelb2/loader.gd)
	{"keys": ["termmarines_v59", "getin_v59", "reqclose_v59", "spawnface_v59", "lrv_v59"],
		"why": "V59 FEELB2 (data/v59/feelb2.json, read only by fps/v59/feelb2/loader.gd): the first-person hangar's requisition terminal only (fps/v58/req/req.gd, cfg.gd, panel.gd and fps/v59/feelb2/*): a Marine fire team row, a GET IN row per requisitioned vehicle, the menu closing when enemies arrive, the pads' vehicles facing square to the nearest wall, the standing Warthog as Astra's LRV candidate; nothing under sim/ reads it and no battle replay reaches it (off = V58_1: REACH_<NAME>_V59=off)"},
	# V59 MAPA (S-2026-11-14-V59, lane MAPA): the Spirit of Fire map from the measured layout (data/v59/mapa.json, read only by fps/v59/mapa/loader.gd)
	{"keys": ["mapspirit_v59"],
		"why": "V59 MAPA (data/v59/mapa.json, read only by fps/v59/mapa/loader.gd): the Spirit of Fire hangar scene document (fps/v59/onebuilder/loader.gd scene()), the stand rows, the walking grid's bounds and the parked craft's stamp; the first-person hangar only, nothing under sim/ reads it and no battle replay reaches it (off = V58_1: REACH_MAPSPIRIT_V59=off)"},
	# V59 FEELA (S-2026-11-13-V59, lane FEELA): feel list A (data/v59/feela.json, read only by fps/v59/feela/loader.gd)
	{"keys": ["hitmarkers_v59", "hitsound_v59", "grenadebounce_v59", "kerelfall_v59", "leanwg_v59"],
		"why": "V59 FEELA (data/v59/feela.json, read only by fps/v59/feela/loader.gd): the first-person hangar and the Kerel board only (fps/v59/feela/*, hooks in fps/merge02/soldier.gd, director.gd, fps/weapons/rifle.gd, fps/ui/hitmarker_v572.gd, fps/merge021/host_shots.gd, fps/v58/arms_v58.gd, fps/v58/round2/bays_v58.gd, fps/v581/tanktilt.gd): the player's hit marker, hit sound and hit counter, the frag's rebound numbers, the Kerel bay kill and respawn, the Wraith's and Ghost's drawn lean; nothing under sim/ reads them and no battle replay reaches them (off = V58_1: REACH_HITMARKERS_V59=off, REACH_HITSOUND_V59=off, REACH_GRENADEBOUNCE_V59=off, REACH_KERELFALL_V59=off, REACH_LEANWG_V59=off)"},
	# V59 MAPB (S-2026-11-14-V59, lane MAPB: R-MAP5-23 real objectives, R-MAP5-25 the rung as a preset): data/v59/mapb.json, read only by fps/v59/mapb/loader.gd
	{"keys": ["objectives_v59", "rungpreset_v59"],
		"why": "V59 MAPB (data/v59/mapb.json, read only by fps/v59/mapb/loader.gd): the first-person Spirit hangar only (fps/v59/mapb/*; hooks marked V59 MAPB in fps/merge02/director.gd, fps/v58/objective_v58.gd, fps/ui/hud.gd, fps/ui/minimap.gd): where the boarders head and what the UNSC garrison is; nothing under sim/ reads it and no battle replay reaches it (shipped OFF = V58_1: REACH_OBJECTIVES_V59 / REACH_RUNGPRESET_V59 = on turns it on)"},
	# V59 BANSHEE1 (S-2026-11-13-V59, R-V59-C-13): Astra's N12 Banshee candidates as flyable craft (data/v59/banshee.json, read only by fps/v59/banshee/loader.gd)
	{"keys": ["banshee_v59"],
		"why": "V59 BANSHEE1 (data/v59/banshee.json, read only by fps/v59/banshee/loader.gd): two Astra Banshee candidates (guess G2) join the on-foot game's craft roster (fps/systems/demo.gd, fps/merge02/sabre_m02.gd lists, fps/systems/vehicle_tuning.gd, effects, HUD line); the first-person world only, nothing under sim/ reads it and no battle replay reaches it (off = V58_1: REACH_BANSHEE_V59=off)"},
	# V59 ESCORT BEGIN (S-2026-11-13-V59, W2b lane ESCORT): the Seraph escorts fly clear of the host's measured hull (data/v59/escort.json and data/v59/escort_shape.json, read only by sim/v59/escort/loader.gd)
	{"keys": ["escorthull_v59"],
		"why": "V59 ESCORT (data/v59/escort.json + the derived data/v59/escort_shape.json, read only by sim/v59/escort/loader.gd): sim code in one place a replay can reach, sim/merge02/wave.gd _air_f3 (the escort's last heading before F3.fighter_step is checked against the host's measured hull shell, sim/v59/escort/guard.gd, and a player inside the hull is attacked where the line to the escort leaves the shell); it acts only on a MERGE-02 wave's Seraph escorts, and no golden fixture sends a wave (none of the hash scripts or their scenarios posts merge02_wave; _air_f3 runs only inside a wave's step); the lane's ten-hash run with the switch on is in docs/notes/v59/escort/NOTES.md, the off run was not made (the lead's fold re-checks golden). Off = V58_1 exactly: REACH_ESCORTHULL_V59=off"},
	# V59 ESCORT END
	# V59 BANSHEE2 (S-2026-11-14-V59, R-V59-C-13 / R-P58-BANSHEE): Banshees fly with the night's waves (data/v59/banshee2.json, read only by sim/v59/banshee2/loader.gd)
	{"keys": ["bansheewave_v59"],
		"why": "V59 BANSHEE2 (data/v59/banshee2.json, read only by sim/v59/banshee2/loader.gd): sim/merge02/wave.gd launches two Banshees (hull cov_banshee_wave_v59, Astra's N12 R2 art as a candidate model) with each wing of a wave as extra escort-role members, held outside a hard shell round the host (client/merge02/wave_view_m02.gd draws them); only a board that hosts a wave runs it (merge02_wave: the Reach map and the Tests scenarios), no golden fixture hosts one and the ten hashes are run ON and OFF to prove it (off = V58_1 + part one: REACH_BANSHEEWAVE_V59=off)"},
	# V59 FRIGATES (S-2026-11-13-V59, hunt card H4-1): a move order during the scripted arrival moves every ship and keeps it there (data/v59/frigates.json, read only by sim/v59/frigates/loader.gd)
	{"keys": ["arrival_orders_v59", "member_join_v59", "escort_ward_v59"],
		"why": "V59 FRIGATES (data/v59/frigates.json, read only by sim/v59/frigates/loader.gd): sim code, in two places a replay can reach: member_join_v59 in sim/operational/pathing/x2_fleet_moves.gd _drive_member (a member of a multi-ship X2 plan that reads ahead of its slot on a later leg of the track, the track turning over 90 degrees between them, flies to its slot; a member ahead of its slot on its own leg keeps at least 0.5 x the lead's speed instead of the 0 clamp) and escort_ward_v59 in sim/operational/orders_v55/guard.gd on_order (a guard_standing_v56 fleet order does not keep an escort whose ward is not in the order). Both act only on a multi-ship move (a player's or an admiral's); no golden fixture changes, proved by the ten hashes matching golden with the switch on and off (docs/notes/v59/frigates/NOTES.md, hashes_frigates_on3 / hashes_frigates_off2, the final tree). Off = V58_1 exactly: REACH_ARRIVAL_ORDERS_V59=off"},
	# V59 L4B ONEBUILDER (S-2026-11-13-V59, lane L4B): every scene's world built through one builder (data/v59/onebuilder.json, read only by fps/v59/onebuilder/loader.gd)
	{"keys": ["onebuilder_v59"],
		"why": "V59 L4B ONEBUILDER (data/v59/onebuilder.json, read only by fps/v59/onebuilder/loader.gd): the Spirit hangar, the boarding scenes, the piece-map editor and the ground are built through fps/v59/onebuilder/onebuilder.gd from scene documents (data/v59/onebuilder/*.json); first-person scene construction only (fps/), nothing under sim/ reads it and no battle replay reaches it (the same dump of every body, mesh, light and the soldiers' grid is proved by SAMEHANGAR and SAMESCENES; off = V58_1: REACH_ONEBUILDER_V59=off)"},
	# V59 L2 (S-2026-11-13-V59): the instant body drop (data/v59/l2.json, read only by fps/v59/instantdrop/loader.gd)
	{"keys": ["instantdrop_v59"],
		"why": "V59 L2 (data/v59/l2.json, read only by fps/v59/instantdrop/loader.gd): how the hangar scene behind F8 is made ready and kept between drops (client/v58/predrop_v58.gd, client/view3d_m01/drop_m04.gd, the floor test on converted rings in fps/world/ship_builder.gd, the requisition pictures' loader in fps/v58/req/req.gd); client and first-person only, nothing under sim/ reads it and no battle replay reaches it (off = V58_1: REACH_INSTANTDROP_V59=off)"},
	# V59 L1 SEATDOOR (S-2026-11-13-V59): the one seat door for every body (data/v59/seatdoor.json, read only by fps/v59/seatdoor/loader.gd)
	{"keys": ["seatdoor_v59", "seatdoor_guard_turrets_v59", "seatdoor_kerel_v59", "seatdoor_split_v59"],
		"why": "V59 L1 SEATDOOR (data/v59/seatdoor.json, read only by fps/v59/seatdoor/loader.gd): every seat entry and exit of a first-person body, player or soldier, goes through fps/v59/seatdoor/door.gd (who may sit where is the file's table), the E key reads one list (fps/v59/seatdoor/use_list.gd), Marines on Guard man the gunnery chairs, the Kerel's E and its fireteam, split screen's use key (fps/systems/possession.gd, fps/v58/crew_v58.gd, fps/v58/squad_v58.gd, fps/board/board.gd, fps/v58/split_rig.gd); bodies and seats under fps/ only, nothing under sim/ reads it and no battle replay reaches it (off = V58_1: REACH_SEATDOOR_V59=off)"},
	# V59 ONESAVE (S-2026-11-14-V59): the one save carries the on-foot game (data/v59/onesave.json, read only by fps/v59/onesave/loader.gd)
	{"keys": ["onesave_v59", "tests_save_v59", "menu_load_v59"],
		"why": "V59 ONESAVE (data/v59/onesave.json, read only by fps/v59/onesave/loader.gd): a save made in a battle view or the galaxy also writes the first-person game (body, vehicles, wrecks, soldiers, the squad, seats) as one opaque section of the same file, and a load puts it back through the seat door; tests_save_v59: the player's own SAVE is taken in a Tests window, the autosave stays refused (client/save/save_ui.gd, client/save/galaxy_save_client.gd, client/view3d_m01/drop_m04.gd, fps/v59/onesave/payload.gd); sim/save/save_file.gd moves the section without reading it, nothing under sim/ reads the switch and no battle replay reaches it (off = V58_1: REACH_ONESAVE_V59=off)"},
	# V59 FEELB1 BEGIN (S-2026-11-14-V59, lane FEELB1): flip and eject, the chair gunner, the squad on every hangar drop (data/v59/feelb1.json, read only by fps/v59/feelb1/loader.gd)
	{"keys": ["flipeject_v59", "chairgunner_v59", "squaddrop_v59"],
		"why": "V59 FEELB1 (data/v59/feelb1.json, read only by fps/v59/feelb1/loader.gd): the first-person hangar only: a flipped ground vehicle ejects everyone through the seat door and E flips it back (fps/v59/feelb1/flip.gd, hook in fps/systems/demo.gd), a Marine seated in a gunnery chair works its turret (fps/v59/feelb1/chairgun.gd, hook in fps/systems/combat.gd), the squad is made on the first hangar drop and arrives beside you on every later one (fps/v59/feelb1/squaddrop.gd, hooks in client/view3d_m01/drop_m04.gd and fps/v58/squad_v58.gd); nothing under sim/ reads it and no battle replay reaches it (off = V58_1: REACH_FLIPEJECT_V59=off, REACH_CHAIRGUNNER_V59=off, REACH_SQUADDROP_V59=off)"},
	# V59 FEELB1 END
	# V58_1 SCREENS (S-2026-11-13-V581): Costa's three screen fixes (data/v581/screens.json, read only by fps/v581/screens/loader.gd)
	{"keys": ["screens_v581"],
		"why": "V58_1 SCREENS (data/v581/screens.json, read only by fps/v581/screens/loader.gd): the Tests page layout (client/front_door/front_door.gd), the vehicle key list and its hide key and the toast's place (fps/ui/hud.gd, fps/ui/hud_theme_v58.gd, fps/v581/screens/help.gd, fps/systems/input_router.gd): client drawing and a key binding, nothing under sim/ reads it and no battle replay reaches it (off = V58: REACH_SCREENS_V581=off)"},
	# V59 SCREENS (S-2026-11-13-V59): every screen fits at every UI zoom, the window and zoom are remembered (data/v59/screens.json, read only by fps/v59/screens/loader.gd)
	{"keys": ["screens_v59"],
		"why": "V59 SCREENS (data/v59/screens.json, read only by fps/v59/screens/loader.gd): layouts (client/front_door/front_door.gd, client/hud/esc_menu.gd, fps/ui/hud_theme_v58.gd, fps/v58/objective_hud_v58.gd, fps/v58/arms_v58.gd, client/hud/system_panels.gd), the UI zoom floor (client/hud/ui_zoom.gd) and the remembered window (client/app.gd, fps/v59/screens/display.gd): client drawing and the window only, nothing under sim/ reads it and no battle replay reaches it (off = V58_1: REACH_SCREENS_V59=off)"},
	# V58 FIXOWED (S-2026-11-08-V58, wave 11): the help box rows (data/v58/fixowed.json via fps/v58/loader.gd)
	{"keys": ["help_keys_v58"],
		"why": "V58 FIXOWED (data/v58/fixowed.json, read only by fps/v58/loader.gd): the body's pause-panel help text lists the V58 keys (fps/ui/hud.gd, fps/v58/helpkeys_v58.gd); text only, it reads the input map and writes nothing, nothing under sim/ reads it, so no battle replay can reach it (off = the V57_2 text: REACH_HELP_KEYS_V58=off)"},
	# V58 FIXMISC6 (S-2026-11-06-V58, wave 13, Mon 9 Nov): CP5 calls D and E, the Warthog skirt (data/v58/fixmisc6.json via fps/v58/loader.gd and sim/v58/loader_sim.gd)
	{"keys": ["burst_handoff_v58"],
		"why": "V58 FIXMISC6 (data/v58/fixmisc6.json): burst_handoff_v58 (client/view3d_m01/space_fx_v58.gd) draws a death's burst, wreck piece and debris on the 3D commander view only where the layer drew the dying hull on the frame before: presentation only, it reads the sim and writes nothing, nothing under sim/ reads it, so no battle replay can reach it (off = the wave-13 base exactly: REACH_BURST_HANDOFF_V58=off)"},
	{"keys": ["guard_fresh_order_v58"],
		"why": "V58 FIXMISC6 (data/v58/fixmisc6.json, read by sim/v58/loader_sim.gd; CP5 call E, FIXCORE5's finding): the default guard's FIRST look at a PD ship (sim/operational/fleetinfo_v551/guard_default.gd step 2, guard_v56/std.gd step) leaves a ship that already carries an order alone instead of posting a guard over it (GuardV55.order cleared the order); V56 looks again once the ship is idle. A sim change, but only for a ship ordered before the default first saw it, which a player cannot do by hand: the ten golden hashes are unchanged with it on (docs/notes/v58/fixmisc6/HANDBACK.md); off = G17 as built (REACH_GUARD_FRESH_ORDER_V58=off)"},
	# V58 TESTSCARDS (S-2026-11-08-V58, wave 12): the Tests page as cards (data/v58/testscards.json via fps/v58/loader.gd)
	{"keys": ["testscards_v58"],
		"why": "V58 TESTSCARDS (data/v58/testscards.json, read only by fps/v58/loader.gd): the main menu's Tests page draws picture cards in tabs from data/ui/tests_menu_v58_cards.json (client/front_door/tests_menu.gd, front_door.gd); menu presentation only: it reads the Tests list and writes nothing, nothing under sim/ reads it, so no battle replay can reach it (off = the V52 grouped card list: REACH_TESTSCARDS_V58=off)"},
	# V58 FIXGUNS (S-2026-11-10-V58, wave 15): the player's round meets the hull first, the player's shots are heard, the frag slides, regrid, solid pillars (data/v58/fixguns.json via fps/v58/loader.gd)
	{"keys": ["player_hull_v58", "player_noise_v58", "frag_friction_v58", "regrid_hulls_v58", "pillars_solid_v58"],
		"why": "V58 FIXGUNS (data/v58/fixguns.json, read only by fps/v58/loader.gd; listed in sim/v58/loader_sim.gd's reader table): first-person body and the FPS hangar only (the player's rifle and vehicle guns through director.player_hit, the player's shots in director.shot_events, the grenade's flight in fps/v58/arms_v58.gd, the walking grid's re-probe after a gauge reset, the hangar pillars' bodies); no battle sim, no replay, nothing under sim/ reads it (off = the wave-14 base: REACH_PLAYER_HULL_V58=off, REACH_PLAYER_NOISE_V58=off, REACH_FRAG_FRICTION_V58=off, REACH_REGRID_HULLS_V58=off, REACH_PILLARS_SOLID_V58=off)"},
	# V58 REQVAR (S-2026-11-10-V58, wave 16): the Warthog variants and the Gungoose (data/v58/reqvar.json via fps/v58/loader.gd)
	{"keys": ["reqvar_v58", "warthog_gauss_v58", "warthog_rocket_v58", "warthog_troop_v58", "gungoose_v58", "reqvar_park_v58"],
		"why": "V58 REQVAR (data/v58/reqvar.json, read only by fps/v58/loader.gd; listed in sim/v58/loader_sim.gd's reader table, which reads none of these flags): the first-person hangar only (fps/v58/reqvar/factory_v58.gd makes the four vehicles on the requisition terminal's call, fps/v58/hog_v58.gd and fps/v58/vehicle_v58.gd run them); the battle sim and its replays never load R23's vehicles, no golden hash reads them (off = the wave-15 tree: REACH_REQVAR_V58=off, REACH_WARTHOG_GAUSS_V58=off, REACH_WARTHOG_ROCKET_V58=off, REACH_WARTHOG_TROOP_V58=off, REACH_GUNGOOSE_V58=off; reqvar_park_v58 is OFF in the data: the Tests row turns it on)"},
	# V58 BODYFIX (S-2026-11-08-V58, wave 12): stand-up, hit markers, F8 in a craft (data/v58/bodyfix.json via fps/v58/loader.gd)
	{"keys": ["upright_exit_v58", "hitmark_all_v58", "f8_craft_v58"],
		"why": "V58 BODYFIX (data/v58/bodyfix.json, read only by fps/v58/loader.gd): the body stands upright on leaving a craft (fps/systems/possession.gd), every player hit on a Covenant soldier draws the hit marker (fps/merge02/director.gd player_hit, fps/weapons/rifle.gd shotgun rule), F8 back into a craft keeps its seat (client/view3d_m01/drop_m04.gd); first-person body presentation and input only: it reads the sim and writes nothing, nothing under sim/ reads it, so no battle replay can reach it (off = the wave-12 base: REACH_UPRIGHT_EXIT_V58=off, REACH_HITMARK_ALL_V58=off, REACH_F8_CRAFT_V58=off)"},
	# V58 VEHDRIVE (S-2026-11-09-V58, wave 13): tank guns aim at the cross, treads roll, tanks climb, the Scorpion camera (data/v58/vehdrive.json via fps/v58/loader.gd)
	{"keys": ["veh_aim_v58", "veh_treads_v58", "veh_climb_v58", "veh_cam_v58"],
		"why": "V58 VEHDRIVE (data/v58/vehdrive.json, read only by fps/v58/loader.gd): in the first-person hangar the Scorpion's and Wraith's main guns fire toward the point under the cross with no arc assist, the Scorpion's tread shoes roll with each side's ground speed, the tanks ride up a step instead of stopping dead, and the Scorpion's driver camera sits higher (fps/v58/vehicle_v58.gd, fps/systems/camera_director.gd); body/FPS world only, nothing under sim/ reads them, so no battle replay or hash can reach them (off = the wave-13 base: REACH_VEH_AIM_V58=off, REACH_VEH_TREADS_V58=off, REACH_VEH_CLIMB_V58=off, REACH_VEH_CAM_V58=off)"},
	# V58 VEHDMG (S-2026-11-06-V58, wave 14): vehicle hit points, damage, explosions and wrecks; the Covenant crew the Wraith (data/v58/vehdmg.json via fps/v58/loader.gd)
	{"keys": ["vehdmg_v58", "vehdmg_smoke_v58", "vehdmg_ai_v58"],
		"why": "V58 VEHDMG (data/v58/vehdmg.json, read only by fps/v58/loader.gd): in the first-person hangar every land vehicle has hit points and wears them from the player's guns, grenades and shells and from soldiers' and vehicles' weapons, smokes and burns, and at zero blows up (bodies hurt and thrown, crew killed or thrown, the player killed) and leaves a darkened wreck (fps/v58/vehdmg_v58.gd, hooks in fps/merge02/director.gd, fps/v58/crew_v58.gd, fps/v58/foefire_v58.gd, fps/v58/arms_v58.gd, fps/v58/vehicle_v58.gd, fps/v58/hog_v58.gd, fps/weapons/rifle.gd, fps/actors/rover/controller.gd, fps/systems/possession.gd, fps/systems/demo.gd); the Covenant may crew the Wraith and throw grenades at a Marine-crewed vehicle; body/FPS world only, nothing under sim/ reads them, so no battle replay or hash can reach them (off = the CP6 merge copy: REACH_VEHDMG_V58=off, REACH_VEHDMG_SMOKE_V58=off, REACH_VEHDMG_AI_V58=off)"},
	# V58 VEHFIX (S-2026-11-08-V58, wave 12): shots meet the craft in the hangar; the impact hitch (data/v58/vehfix.json via fps/v58/loader.gd)
	{"keys": ["shot_hulls_v58", "impact_warm_v58"],
		"why": "V58 VEHFIX (data/v58/vehfix.json, read only by fps/v58/loader.gd): the body-side physics bodies of hulls drawn in the hangar take shots on a shot-only layer, and a vehicle's first impact is warmed (fps/v58/vehfix_v58.gd, fps/v58/vehicle_v58.gd, client/merge02/hull_colliders_m02.gd, the shot queries); nothing under sim/ reads either, so no battle replay can reach them (off = the base: REACH_SHOT_HULLS_V58=off, REACH_IMPACT_WARM_V58=off)"},
	# V58 NPC60 (S-2026-11-06-V58, wave 13): 60 soldiers in the hangar fight and the dev slider (data/v58/npc60.json via fps/v58/loader.gd)
	{"keys": ["npc60_v58", "npc60_slider_v58", "npc60_perf_v58"],
		"why": "V58 NPC60 (data/v58/npc60.json, read only by fps/v58/loader.gd): the first-person hangar fight's size (how many Marines start at their posts and how many Covenant each landed Spirit unloads, fps/merge02/director.gd, fps/v58/npc60_v58.gd) and the debug-build dev panel's SOLDIERS row (client/view3d_m01/dev_panel_v58.gd); npc60_perf_v58: the soldiers' near-miss test through a 4 m grid, the same answer as the old loop (fps/v58/npc60_perf_v58.gd); first-person world and dev UI only, nothing under sim/ reads them, so no battle replay or hash can reach them (off = the W13 base exactly: REACH_NPC60_V58=off, REACH_NPC60_SLIDER_V58=off, REACH_NPC60_PERF_V58=off)"},
	# V58 FOEFIRE (S-2026-11-08-V58, wave 12): the Covenant fight a player in a vehicle; soldiers in cover face their belief (data/v58/foefire.json via fps/v58/loader.gd)
	{"keys": ["foe_vehicle_v58", "foe_grenade_v58", "cover_look_v58", "charge_burst_v58"],
		"why": "V58 FOEFIRE (data/v58/foefire.json, read only by fps/v58/loader.gd): the first-person hangar's soldiers (fps/merge02/brain.gd, director.gd, fps/v58/foefire_v58.gd) target a player seated in a land vehicle, wear its hull and throw plasma grenades at it, a Covenant soldier in cover faces where it believes its target is, and a plasma pistol charges only on a burst held long enough to release the bolt; first-person world only, nothing under sim/ reads them, so no battle replay or hash can reach them (off = the W12 tree exactly: REACH_FOE_VEHICLE_V58=off, REACH_FOE_GRENADE_V58=off, REACH_COVER_LOOK_V58=off, REACH_CHARGE_BURST_V58=off)"},
	# V58 FIX3D (S-2026-11-06-V58, wave 8): the 3D model budget (data/v58/fix3d.json via fps/v58/loader.gd)
	{"keys": ["i2_lod1_heavy_v58"],
		"why": "V58 FIX3D (data/v58/fix3d.json, read only by fps/v58/loader.gd): the six heaviest N07-B11 I2 model rows (Epoch, ORS, Infinity, RCS, CCS, Halcyon) draw Astra's LOD1 of the same delivery in the 3D commander view (client/merge02/astra_b11b_v58.gd, data/models3d/astra_b11b_v58.json glb_lod1) so the MODELS board fits the 600,000-triangle budget (G-MODELS-1); presentation only: nothing under sim/ reads it, so no battle replay or hash can reach it (off = the LOD0 rows, the Merge 4 table: REACH_I2_LOD1_HEAVY_V58=off)"},
	# V58 FIXFPS (S-2026-11-08-V58, wave 8): a presentation fix (data/v58/fixfps.json via fps/v58/loader.gd)
	{"keys": ["dev_panel_clear_v58", "vehicle_grid_v58"],
		"why": "V58 FIXFPS (data/v58/fixfps.json, read only by fps/v58/loader.gd): the debug-build dev panel (client/view3d_m01/dev_panel_v58.gd) is hidden and takes no click while the first-outpost picker is up, so its PLACE STATION / CANCEL buttons get the click; presentation and UI only, nothing under sim/ reads it, so no battle replay can reach it (off = wave 7's panel exact: REACH_DEV_PANEL_CLEAR_V58=off); vehicle_grid_v58: the soldiers' walking grid (fps/merge02/nav.gd) stamps Astra's drivable vehicles at their parking spots instead of probing them where they stand; first-person hangar only, so no battle replay or hash can reach it (off = wave 7's grid exact: REACH_VEHICLE_GRID_V58=off)"},
	# V58 VEHICLES (S-2026-11-07-V58, wave 5): Astra's N07-B9 vehicles in the body game (data/v58/vehicles.json via fps/v58/loader.gd)
	{"keys": ["vehicles_v58", "mongoose_v58", "ghost_v58", "scorpion_v58", "wraith_v58"],
		"why": "V58 VEHICLES (data/v58/vehicles.json, read only by fps/v58/loader.gd): the Mongoose, Ghost, Scorpion and Wraith in the first-person hangar (fps/v58/vehicle_v58.gd, fps/systems/demo.gd); nothing under sim/ reads them, so no battle replay can reach them; off = V57_2 exactly (REACH_VEHICLES_V58=off, REACH_MONGOOSE_V58=off and so on)"},
	# V58 VEH2 (S-2026-11-07-V58, wave 6): vehicles round 2 (data/v58/veh2.json via fps/v58/loader.gd)
	{"keys": ["veh2_v58", "veh2_place_v58", "veh2_engine_pause_v58", "veh2_secondary_v58", "veh2_rounds_v58", "veh2_minimap_v58", "veh2_plate_v58", "veh2_tuner_v58"],
		"why": "V58 VEH2 (data/v58/veh2.json, read only by fps/v58/loader.gd): the four N07-B9 vehicles' builder placement, engine loops on the pause list, coaxial guns, arcing rounds with splash, minimap icons, plate names and F6 rows (fps/v58/vehicle_v58.gd, fps/v58/veh2_props.gd and marked hunks in fps/); first-person and builder only, nothing under sim/ reads them, so no battle replay or hash can reach them; off = the VEHICLES state exactly (REACH_VEH2_V58=off and so on)"},
	# V58 ANIM2 (S-2026-11-06-V58): ship and station animation (data/v58/anim2.json via fps/v58/loader.gd)
	{"keys": ["turret_track_v58", "turret_recoil_v58", "bay_doors_3d_v58", "weapon_fx_b4_v58", "lift_v58"],
		"why": "V58 ANIM2 (data/v58/anim2.json, read only by fps/v58/loader.gd): turret rigs, recoil, bay doors and Astra's N07-B4 muzzle presentations on the 3D commander view's models (client/view3d_m01/ship_anim_v58.gd, one hook in view3d.gd; it reads the sim's gun mounts, hangars and ships and writes nothing) and the interior lift (fps/v58/lift_v58.gd, builder maps only); presentation and first-person only, nothing under sim/ reads them, so no battle replay or hash can see them (off = V57_2 exactly: REACH_TURRET_TRACK_V58=off and so on)"},
	# V57_2 INPUT (S-2026-11-06-V572): the input switches (data/v572/input.json, read only by fps/v572/loader.gd)
	{"keys": ["seats_v572", "keymap_v572", "pause_all_v572"],
		"why": "V57_2 INPUT (data/v572/input.json, read only by fps/v572/loader.gd): the first-person body's key delivery, the one key map and the one pause; client/fps input only, nothing under sim/ reads it, so no battle replay can reach it (off = V57_1 exactly: REACH_SEATS_V572=off, REACH_KEYMAP_V572=off, REACH_PAUSE_ALL_V572=off)"},
	# V58 AIM (S-2026-11-06-V58): the aim switches (data/v58/aim.json, read only by fps/v58/loader.gd)
	{"keys": ["cockpit_cam_v58", "aim_point_v58", "leads_v58", "target_lock_v58", "seat_zoom_v58"],
		"why": "V58 AIM (data/v58/aim.json, read only by fps/v58/loader.gd): the cockpit view and angled third person, the aim point, lead circles, the target lock and gunner-seat zoom of the first-person world (fps/v58/aim_v58.gd, fps/ui/aim_v58.gd, hooks in fps/systems/camera_director.gd, demo.gd, combat.gd, ui/hud.gd); client/fps presentation and input only, it reads the sim and writes nothing, nothing under sim/ reads it, so no battle replay or hash can see it (off = V57_2 exactly: REACH_<NAME>=off; gauge AIMOFF)"},
	# V58 RELAY (S-2026-11-06-V58; data/v58/relay.json, read only by fps/v58/loader.gd)
	{"keys": ["relay_map_v58", "warm_all_v58", "grid_predrop_v58"],
		"why": "V58 RELAY (data/v58/relay.json): relay_map_v58 posts the player's nuke and blast as avatars through the existing merge02_avatar door (client/v58/relay_v58.gd, fps_door_m02.gd) and draws the avatar table on the map (client/v58/relay_map_v58.gd): first-person/commander presentation only; the avatars are not ships and live in sim.m02_avatars, which no battle fixture or golden hash reads, and the door is reached only by a player's input (off = V57_2: REACH_RELAY_MAP_V58=off). grid_predrop_v58 and warm_all_v58 (client/v58/predrop_v58.gd) build R23's scene, its walking grid (Nav/Tactics begin+step: the one-shot build is the same code) and its shaders in a hidden stage before the first F8: first-person world only, nothing under sim/ reads them (off = V57_2: REACH_GRID_PREDROP_V58=off, REACH_WARM_ALL_V58=off)"},
	# V58 PERF (S-2026-11-07-V58; data/v58/perf.json, read only by fps/v58/loader.gd)
	{"keys": ["texcap_v58", "soldier_cost_v58"],
		"why": "V58 PERF (data/v58/perf.json): texcap_v58 is the texture size cap on the Sins and Astra-candidate model maps, baked at import by tools/v58_perf_texcap.py (process/size_limit in the maps' .import files; off = the script's --revert = V57_2's import settings): a presentation-only memory and sampling change on the 3D models; no battle replay loads a model and nothing under sim/ reads it (REACH_TEXCAP_V58=off steers the tool: it then reverts). soldier_cost_v58 (fps/v58/lod_v58.gd, fps/merge02/soldier.gd) builds a far soldier's drawn pose every 2nd or 4th rendered frame (never headless, never with Motion.external_render) and skips repeated identical capsule-height writes: R23's first-person soldiers only, presentation and a no-op write, the battle sim never loads them (REACH_SOLDIER_COST_V58=off)"},
	# V58 PERF2 (S-2026-11-07-V58 wave 5; data/v58/perf2.json, read only by fps/v58/loader.gd)
	{"keys": ["stage_warm2_v58"],
		"why": "V58 PERF2 (data/v58/perf2.json): stage_warm2_v58 (client/v58/warm2_v58.gd, two hunks in client/v58/predrop_v58.gd) draws, once each in RELAY's hidden pre-drop stage, the 3D layer's shot/rock/wreck batches and trail mesh (sharing their mesh and material), the system's bodies and far copies of the layer's models, so the GL shader programs the body needs are built before the first F8: presentation and render timing only, never headless (the stage is off headless), nothing under sim/ reads it and no battle replay draws a frame (off = RELAY's warm-up exactly: REACH_STAGE_WARM2_V58=off)"},
	{"keys": ["cover_query_fast_v58"],
		"why": "V58 PERF2 (data/v58/perf2.json): cover_query_fast_v58 (fps/merge02/tactics.gd query_cover) takes the cover candidates from a bucket index and filters the reservations once per query; the answer is the same dictionary for every input (gauge COVERFAST compares both paths on every query of the S5 fight): R23's first-person soldiers only, the battle sim and its replays never load them, no golden hash reads them (off = the old loops: REACH_COVER_QUERY_FAST_V58=off)"},
	# V58 DETERM (S-2026-11-07-V58 wave 6; data/v58/determ.json, read only by fps/v58/loader.gd)
	{"keys": ["cov_peek_eye_v58"],
		"why": "V58 FIXCOV (data/v58/fixcov.json): cov_peek_eye_v58 (fps/merge02/tactics.gd peek_eye_h) tests a first-person soldier's cover peek line from its own standing eye capped at 1.6 m instead of 1.6 m for every body (Grunts and Jackals peek round low cover they cannot see over): R23's first-person soldiers only, the battle sim and its replays never load them, no golden hash reads them (off = 1.6 m for all, V57_2: REACH_COV_PEEK_EYE_V58=off)"},
	# V58 FIXLATE (S-2026-11-08-V58 wave 11; data/v58/fixlate.json, read only by fps/v58/loader.gd)
	{"keys": ["sentry_watch_v58", "cover_wedge_v58", "veh_skirt_v58"],
		"why": "V58 FIXLATE (data/v58/fixlate.json): sentry_watch_v58 (fps/merge02/brain.gd _act_look_aim) turns a boarding defender's head round its post while it stands with nothing in sight; cover_wedge_v58 (brain.gd _unwedge_v58) ends a first-person soldier's run to cover pinned for 2 s; veh_skirt_v58 (fps/v58/vehicle_v58.gd, fps/actors/infantry/controller.gd) puts a box under a wheeled vehicle's chassis that only the walking body collides with: R23's first-person world and the boarding only, the battle sim and its replays never load them, no golden hash reads them (off = the W11 tree exactly: REACH_SENTRY_WATCH_V58=off, REACH_COVER_WEDGE_V58=off, REACH_VEH_SKIRT_V58=off)"},
	{"keys": ["sim_muzzle_v58"],
		"why": "V58 DETERM (data/v58/determ.json): sim_muzzle_v58 (fps/merge02/soldier.gd muzzle_pos) makes R23's first-person soldiers aim and fire from a muzzle point computed from their sim state (eye, yaw, crouch, aim) instead of the drawn gun node, which is posed per rendered frame: first-person soldiers only, the battle sim and its replays never load them, no golden hash reads them (off = the drawn muzzle, V57_2: REACH_SIM_MUZZLE_V58=off)"},
	# V58 PERF3 (S-2026-11-07-V58 wave 6; data/v58/perf3.json, read only by fps/v58/loader.gd)
	{"keys": ["cover_query_p3_v58", "nav_line_p3_v58"],
		"why": "V58 PERF3 (data/v58/perf3.json): cover_query_p3_v58 (fps/merge02/tactics.gd _query_cover_p3) classifies the cover search disc in one pass over packed copies of the points and scores only the candidates that pass the cheap tests; nav_line_p3_v58 (fps/merge02/nav.gd line_free) writes cell_of/is_solid out in the loop. Both give the same answer for every input and the cover query leaves the same debug counters (gauge COVERFAST3 compares both bodies on every call of the S5 fight): R23's first-person soldiers only, the battle sim and its replays never load them, no golden hash reads them (off = PERF2's path and the old line body: REACH_COVER_QUERY_P3_V58=off, REACH_NAV_LINE_P3_V58=off)"},
	# V57_2 lead (S-2026-11-06-V572, M): the HANGAR lane's switches (data/v572/hangar.json, read by fps/merge02/hangar_v572.gd and, for the Spirit slots only, sim/merge02/loader.gd); the lane added no row (core run 1 OLDMODEL OUTSIDE red)
	{"keys": ["hangar_layout_v572", "hitmark_v572", "headref_v572", "motion_cache_v572", "fxwarm_v572", "soldierwarm_v572"],
		"why": "V57_2 HANGAR (data/v572/hangar.json): hangar_layout_v572 moves craft parking and marine posts in the first-person world and the Spirit touchdown slots of the MERGE-02 wave (sim/merge02/loader.gd overlays wave_m02.hangar.slots); the wave runs only in the merge02_reach slice, which no golden fixture or OLDMODEL replay builds (the ten golden hashes are unmoved with it ON). hitmark_v572, headref_v572 (two-seat host referee), motion_cache_v572, fxwarm_v572 and soldierwarm_v572 are first-person world only (fps/). Off = V57_1 exactly: REACH_<NAME>=off"},
	# V58 SPLIT (S-2026-11-07-V58): split screen, the version check on join, the friend-install paths (data/v58/split.json, read by fps/v58/loader.gd and sim/v58/loader_sim.gd)
	{"keys": ["split_screen_v58"],
		"why": "V58 SPLIT (data/v58/split.json): split screen for two shooters on the server desktop (fps/v58/split_rig.gd, the Tests scene fps/v58/split.tscn): two first-person bodies, two cameras and HUDs in one window; its own scene reads no battle state and nothing under sim/ reads it, so no battle replay can reach it (off = the scene shows a switched-off notice: REACH_SPLIT_SCREEN_V58=off)"},
	{"keys": ["version_check_v58"],
		"why": "V58 SPLIT (data/v58/split.json): the build id on the front door and the host's refusal of a seat with a different build (client/merge02/net/version_v58.gd): network join handshake and a menu label; the sim never sees a HELLO, so no replay can reach it (off = any build joins, as V57_2: REACH_VERSION_CHECK_V58=off; gauge VERSIONCHECK's control)"},
	{"keys": ["friend_paths_v58"],
		"why": "V58 SPLIT (data/v58/split.json, read by sim/v58/loader_sim.gd): where an EXPORTED build keeps saves, maps, variants and reads its library (sim/v58/export_paths.gd); true only without the editor feature (or REACH_EXPORTED_V58=on), so in the project every path is the one V57_2 used and no battle replay can reach it (off: REACH_FRIEND_PATHS_V58=off; gauge BUNDLE's PATHS arm and its ungated control)"},
	# V58 FIXMENU (S-2026-11-06-V58, wave 15; data/v58/fixmenu.json, read by fps/v58/loader.gd)
	{"keys": ["esc_pick_v58", "esc_shop_v58", "shop_craft_hidden_v58", "tests_judge_v58", "tests_nosave_v58"],
		"why": "V58 FIXMENU (data/v58/fixmenu.json): esc_pick_v58 adds the open pick window (client/system/anywhere_client.gd, client/galaxy/anywhere_map.gd) as a rung of the Esc ladder (client/battle_view.gd, client/galaxy/republic_map.gd, client/hud/keys_v551): input handling in the client, nothing under sim/ reads it; esc_shop_v58 closes the body's field shop on Esc before the pause (fps/systems/demo.gd, client/view3d_m01/drop_m04.gd); shop_craft_hidden_v58 hides three shop items the ledger never delivered (fps/points/ledger.gd, a points shop of the first-person body that no battle replay builds); tests_judge_v58 is the main menu's Tests page text; tests_nosave_v58 stops a Tests child window from saving (client/save/save_ui.gd), a file write outside the sim. No battle replay reaches any of them (off: REACH_ESC_PICK_V58, REACH_ESC_SHOP_V58, REACH_SHOP_CRAFT_HIDDEN_V58, REACH_TESTS_JUDGE_V58 =off)"},
	# V58 BUILDER (S-2026-11-06-V58): the Interior Map Builder switch (data/v58/builder.json, read only by fps/v58/loader.gd)
	{"keys": ["map_builder_v58"],
		"why": "V58 BUILDER (data/v58/builder.json): the Interior Map Builder (Main menu -> Tests, fps/builder/): a map editor over the interior-kit library with a soldier walk-in; it places library pieces in its own scene and reads no battle state; nothing under sim/ reads it, so no battle replay can reach it (off = the scene shows a switched-off notice: REACH_MAP_BUILDER_V58=off)"},
	# V58 BUILDER2 (S-2026-11-06-V58): builder part 2 (data/v58/builder2.json, read only by fps/v58/loader.gd)
	{"keys": ["builder_prefabs_v58", "builder_bots_v58", "astra_cover_v58", "astra_hangar_v58"],
		"why": "V58 BUILDER2 (data/v58/builder2.json): prefabs, spawn / cover / objective markers and play-with-bots in the Interior Map Builder scene (fps/builder/), and Astra's N06-A6 cover pieces (candidates): astra_cover_v58 = the builder's props palette, astra_hangar_v58 = the Spirit hangar's cover props with hangar_int01_v58 (fps/merge02/hangar_cover.gd, first-person world only); the bots only call the soldier director's public spawn API in the builder scene; nothing under sim/ reads any of the three, so no battle replay can reach them (off = V58 wave 1 / V57_2: REACH_<NAME>=off)"},
	# V58 SCRIPT (S-2026-11-07): the night's beats switch (data/v58/script.json, read by fps/v58/loader.gd and sim/v58/loader_sim.gd)
	{"keys": ["night_beats_v58"],
		"why": "V58 SCRIPT (data/v58/script.json): the night's beat runner (sim/v58/night/beats.gd) and its on-screen overlay (fps/v58/night_overlay_v58.gd). It keeps its state in a sim object's meta, only a NIGHTRUN stand-in or the overlay creates one, and only the Tests row \"The night, start to finish\" (env REACH_NIGHT_RUN_V58) starts it: no battle fixture, replay or golden hash steps a beat (off = no beats, no overlay: REACH_NIGHT_BEATS_V58=off)"},
	# V58 NIGHT3 (S-2026-11-07 wave 6): the night's shortfalls (data/v58/night3.json, read by fps/v58/loader.gd and sim/v58/loader_sim.gd)
	{"keys": ["outpost_l1_fit_v58", "escort_v58", "board_director_v58", "boarding_defenders_v58", "boarding_dock_v58", "rescue_v58", "station_ground_v58"],
		"why": "V58 NIGHT3 (data/v58/night3.json): no battle fixture, replay or golden hash runs any of it. outpost_l1_fit_v58: two more plasma cannon slots on the Covenant Outpost L1 record only (sim/v58/night3/outpost_l1.gd, called from cov_armed_fx07 overlay; no golden fixture places a cov_outpost_l1); escort_v58: acts only on a beat action `night3.escort` (enc_escort_1 of the night's data), judges and orders nothing; board_director_v58, boarding_defenders_v58, boarding_dock_v58, rescue_v58: fps/board/night3_v58.gd attaches only with the Tests row's env REACH_BOARD_MODE (the body view); station_ground_v58: fps/v58/ground_v58.tscn, its own scene"},
	# V58 FIXNIGHT (S-2026-11-07 wave 7): the night's hour two (data/v58/fixnight.json, read by fps/v58/loader.gd and sim/v58/loader_sim.gd)
	{"keys": ["wave_fallback_target_v58"],
		"why": "V58 FIXNIGHT (data/v58/fixnight.json): sim/v58/waves/director.gd acts only when its wave board has no live Spirit of Fire and something summons a wave (a beat, the GM panel, F9) or the board's own timetable fires; the director runs only on a board that hosts a wave (merge02_reach, reach_v58, waves_v58), never on a golden fixture, a replay or an econ_hash board (off = the director refuses with 'no Spirit of Fire to attack', as Merge 4: REACH_WAVE_FALLBACK_TARGET_V58=off)"},
	# V58 NIGHT2 (S-2026-11-07 wave 5): the night's open items (data/v58/night2.json, read by fps/v58/loader.gd and sim/v58/loader_sim.gd)
	{"keys": ["objective_feed_v58", "night_overlay_2d_v58", "night_pace_v58", "econ_slot_v58", "void_grid_v58"],
		"why": "V58 NIGHT2 (data/v58/night2.json): no battle fixture, replay or golden hash runs any of it. objective_feed_v58: BOARD's system-down and capture events count a Points objective, the FPS door and the host feed the wave director from the counts (only the FPS / body views; sim/v58/waves/feed.gd); night_overlay_2d_v58: client/app.gd adds the night's overlay only with the Tests row's env REACH_NIGHT_RUN_V58; night_pace_v58: `pace` rows exist only on hour-two beats of the night's data and fire only in a night run (sim/v58/night/beats.gd); econ_slot_v58: sim/v58/econ/build.gd frees a slot only on a board with an econ_v58 overlay (the nine golden fixtures have none); void_grid_v58: fps/merge02/nav.gd, the hangar's walking grid in the body view only"},
	# V58 ENCOUNTERS (S-2026-11-07): the encounter-plan checker switch (data/v58/encounters.json, read by sim/v58/loader_sim.gd and fps/v58/loader.gd)
	{"keys": ["encounters_v58"],
		"why": "V58 ENCOUNTERS (data/v58/encounters.json): the written encounter plan and the checker that judges the night's timeline against it (sim/v58/encounters/plan.gd, gauge ENCOUNTERPLAN). It only reads data and the beat runner's report; nothing in a battle, a replay or a golden hash calls it, so there is no old model to compare (off = the gauge prints 'switched off': REACH_ENCOUNTERS_V58=off)"},
	# V58 BOARD (S-2026-11-06-V58): the boarding switches (data/v58/board.json, read only by fps/v58/loader.gd)
	# V58 ECON (S-2026-11-07): the commanders' global resource pool (data/v58/econ.json via sim/v58/loader_sim.gd and fps/v58/loader.gd)
	# V58 HOURTWO (S-2026-11-08): High Command builds and defends on the night board (data/v58/hourtwo.json via sim/v58/loader_sim.gd and fps/v58/loader.gd)
	{"keys": ["hourtwo_v58", "hourtwo_payer_v58", "hourtwo_kit_v58", "hourtwo_reflex_v58", "hourtwo_countdown_v58"],
		"why": "V58 HOURTWO (data/v58/hourtwo.json, read only by the two V58 loaders; R-V58-CP4-2): V52's High Command in a board mode builds and defends for the UNSC side through the strategy game's own doors (ECON's econ_build, the V38-V40 site doors paid from the pool, guard / screen). It acts only on a board named in the file's `boards` (reach_v58) that also carries ECON's pool; every golden fixture and econ_hash board has none, so BattleSim.hourtwo_v58 stays {} and both hooks return at once (ten hashes unmoved, gauge HTOFF); it also needs npc_high_command_v52 ON (V52's put-back keeps its meaning); off = today exactly (REACH_HOURTWO_V58=off and so on)"},
	{"keys": ["econ_pool_v58", "mining_v58", "raids_v58", "guards_v58", "econ_panel_v58"],
		"why": "V58 ECON (data/v58/econ.json, read only by the two V58 loaders): the shared resource pool, the miners, the pirate raids on them, the guard duty of built frigates (sim/v58/econ/) and the pool panel (client/v58/econ_panel_v58.gd). The sim side acts only on a board whose scenario carries an `econ_v58` overlay (merge02_reach); every golden fixture and econ_hash board has none, so BattleSim.econ_v58 stays {} and all hooks return at once (ten hashes unmoved, gauge ECONOFF); off = V57_2 exactly (REACH_ECON_POOL_V58=off and so on)"},
	{"keys": ["boarding_v58", "drafts_v58"],
		"why": "V58 BOARD (data/v58/board.json): boarding_v58 runs the boarding objectives (fps/board/: systems, reactor overload, bridge capture) and drafts_v58 allows the two Claude's-draft interiors to load (maps/*.json, Tests rows); both live in the body/FPS scene fps/board/board.tscn only, nothing under sim/ reads them, so no battle replay can reach them (off = the scene shows a switched-off notice: REACH_BOARDING_V58=off, REACH_DRAFTS_V58=off)"},
	# V58 WORLD (S-2026-11-06-V58): the WORLD lane's switches (data/v58/world.json, read only by fps/v58/loader.gd)
	{"keys": ["planet_still_v58", "sabre_trailpos_v58", "sins_picks_v58", "sights_low_v58", "fps_sounds_v58", "astra_guns_v58", "astra_trails3d_v58"],
		"why": "V58 WORLD (data/v58/world.json, read only by fps/v58/loader.gd): the far planet held still in a body and its picture fixed to the world (client/view3d_m01/system3d_m02.gd), the Sabre trail sockets (fps/systems/effects.gd), Costa's D1-D7 Sins rows (client/merge02/sins_v572.gd), the low front sight (fps/weapons/sights_v58.gd), library weapon sounds (fps/systems/audio.gd, combat.gd, merge02/director.gd) and Astra's candidate guns and 3D trails (fps/merge02/ph_loader.gd, effects.gd); first-person and 3D view only, draw and sound side, nothing under sim/ reads it, so no battle replay can reach it (off = V57_2 exactly: REACH_<NAME>=off)"},
	# V58 ARMS (S-2026-11-06-V58): the ARMS lane's switches (data/v58/arms.json, read only by fps/v58/loader.gd)
	{"keys": ["grenades_v58", "reloads_astra_v58", "pickup_swap_v58", "loadout_v58", "player_ar_astra_v58", "seraph_pods_v58"],
		"why": "V58 ARMS (data/v58/arms.json, read only by fps/v58/loader.gd): the player's weapons on foot (fps/v58/arms_v58.gd, fps/weapons/rifle.gd: grenades, Astra's reload timelines, dropped guns and the E pickup, two slots, the AR candidate) and the Seraph's two gun pods with a 3D bolt (fps/v58/seraph_pods_v58.gd, combat.gd, effects.gd); first-person world only, client presentation and the player's own body; nothing under sim/ reads them, so no battle replay can reach them and no golden hash moves (off = V57_2: REACH_<NAME>=off)"},
	# V58 ASTRAFPS (S-2026-11-07-V58): the ASTRAFPS lane's switches (data/v58/astrafps.json, read only by fps/v58/loader.gd)
	{"keys": ["ads_v58", "vent_reload_v58", "cover_a6r2_v58", "hangar_cover_r2_v58", "props_b7_v58", "a7_r2_v58", "a2_fairings_v58", "weapon_fx_b8_v58"],
		"why": "V58 ASTRAFPS (data/v58/astrafps.json, read only by fps/v58/loader.gd): the body's weapon sights, venting, props and effects (fps/v58/ads_v58.gd: aim down sight through a lens, the plasma pistol venting; fps/v58/astra_props_v58.gd: ten more cover pieces and 28 FPS props in the builder palette and the hangar; fps/v58/fpsfx_v58.gd: N07-B8 muzzle, tracer and impact carriers) and two presentation swaps (the second-iteration Marine and ODST bodies in fps/merge02/ph_loader.gd, the Seraph gun fairings in fps/v58/seraph_pods_v58.gd); nothing under sim/ reads them, so no battle fixture can see them (off = the wave-2 ARMS behaviour: REACH_<NAME>=off)"},
	# V58 ADS (S-2026-11-09-V58 wave 13): the ADS lane's switches (data/v58/ads.json, read only by fps/v58/loader.gd)
	{"keys": ["ads_scope_v58", "ads_blur_v58", "ads_sens_v58"],
		"why": "V58 ADS (data/v58/ads.json, read only by fps/v58/loader.gd): aim down sight on foot (fps/v58/adsview_v58.gd: the full-screen scope overlay on the 2x guns, the gentle zoom and soft edges on the iron-sight guns; fps/weapons/rifle.gd takes the eye camera's ADS field from it; fps/systems/demo.gd scales the ADS mouse turn rate by the zoom); first-person body only, camera and canvas presentation and the player's own look; nothing under sim/ reads them, so no battle replay can reach them and no golden hash moves (off = the wave-12 picture-in-picture lens, 75 -> 52 deg, mouse x0.55: REACH_<NAME>=off)"},
	# V58 ROUND2 (S-2026-11-10): the ROUND2 lane's switches (data/v58/round2.json, read only by fps/v58/loader.gd)
	{"keys": ["scope_rim_v58", "sounds_audition_round2_v58", "kerel_bays_open_v58"],
		"why": "V58 ROUND2 (data/v58/round2.json, read only by fps/v58/loader.gd; listed in sim/v58/loader_sim.gd's reader table, which reads none of these flags): first-person body only: the scope view keeps the gun drawn (fps/v58/adsview_v58.gd), the audition set of CC0 step, jump and reload candidates is reachable only from its audition page (fps/v58/round2/audition_v58.gd; bound nowhere), the Kerel's bay fields stop nobody and a body past the hull line drifts then dies (fps/v58/kerel_v58.gd deck, fps/v58/round2/bays_v58.gd); the battle sim and its replays never load the board scene or the FPS body, no golden hash reads them (off = the wave-15 tree: REACH_<NAME>=off)"},
	# V58 ASTRA2 (S-2026-11-07-V58 wave 6): the ASTRA2 lane's switches (data/v58/astra2.json, read only by fps/v58/loader.gd)
	{"keys": ["seraph_i3_v58", "soldiers_i5i8_v58", "sights_r3_v58", "cov_cover_r3_v58", "b8_npc_v58", "b8_grenade_v58", "b8_casing_v58", "b8_hangar_v58"],
		"why": "V58 ASTRA2 (data/v58/astra2.json, read only by fps/v58/loader.gd): Costa's recorded Astra picks as presentation swaps (Seraph pods I3 in fps/v58/seraph_pods_v58.gd, Marine I5 and ODST I8 in fps/merge02/ph_loader.gd, the round-3 body-mounted 1x sights in fps/v58/ads_v58.gd, fifteen Covenant cover pieces in fps/v58/astra_props_v58.gd and the builder palette and the hangar's Covenant side) and the rest of the N07-B8 effects on real events (fps/v58/b8rest_v58.gd: NPC muzzles, tracers and bolts, grenade blasts, casings, the hangar contact); nothing under sim/ reads them, so no battle fixture can see them (off = ASTRAFPS behaviour: REACH_<NAME>=off)"},
	# V58 lane SOLDIERS (S-2026-11-06-V58): data/v58/soldiers.json, read only by fps/v58/loader.gd
	{"keys": ["brain_speed_v58"],
		"why": "V58 lead (data/v58/soldiers.json via fps/v58/loader.gd): the hangar soldiers hear the player by its velocity instead of a missing speed_now (a V57_2 script error); fps/merge02 only, nothing under sim/ reads it (off = V57_2: REACH_BRAIN_SPEED_V58=off)"},
	{"keys": ["smooth_limbs_v58", "soldier_path_v58", "squads_v58", "astra_unsc_bodies_v58"],
		"why": "V58 PATHS (data/v58/paths.json, read only by fps/v58/loader.gd): soldier movement in the first-person world: the legs never stretch past 5 % (the hips sink to the reach, the foot swings on a Hermite curve), braking jerk 110 m/s3, a lane and a slot for each squad member, orders a beat apart, one flanker, a retreat in two waves, a regroup for a straggler, a path through a seeded point, one soldier at a time through a door, and Astra's candidate Marine and ODST bodies; fps/merge02 and fps/merge021 only, nothing under sim/ reads them, so no battle replay can reach them and no golden hash moves (off = V57_2: REACH_SMOOTH_LIMBS_V58=off, REACH_SOLDIER_PATH_V58=off, REACH_SQUADS_V58=off, REACH_ASTRA_UNSC_BODIES_V58=off; each PATHS gauge carries a control that proves it)"},
	{"keys": ["cov_accuracy_v58", "cover_v58", "hangar_int01_v58", "cov_bodies_astra_v58"],
		"why": "V58 SOLDIERS (data/v58/soldiers.json, read only by fps/v58/loader.gd): the Covenant's aim error per species, the cover rules (flanked, flushed, suppression that fades, near misses), the INT-01 parking and cover field of the hangar and Astra's candidate Covenant bodies; all first-person world only (fps/merge02/brain.gd, director.gd, tactics.gd, hangar_v572.gd, hangar_cover.gd, ph_loader.gd); nothing under sim/ reads them, so no battle replay can reach them and no golden hash moves (off = V57_2 exactly: REACH_COV_ACCURACY_V58=off, REACH_COVER_V58=off, REACH_HANGAR_INT01_V58=off, REACH_COV_BODIES_ASTRA_V58=off; ACCURACY, COVERUSE, PARKED58 and COVKIT each carry a control that proves the off path)"},
	# V55 lane ZOOMDRAW (L8; S-2026-10-30-V55)
	{"keys": ["size_draw_v55"],
		"why": "V55 lane ZOOMDRAW (data/ui/size_draw_v55.json): the world drawing's zoom-band gates (hull hardware and shields, engine flares and plumes, wind-up and beam sprites, ripples, warp sprites, the death and breakup glow layers) are replaced by one size-on-screen rule (>= 2 px, G19); it is client presentation read by client/render/size_draw_v55/loader.gd and draws from live state read-only; nothing in sim/ reads it, so no battle replay can see it (off = V54 exactly: loader force_v54(); SIZEDRAW control --control=v54)"},
	# V56 lane UICORE (L3; S-2026-11-01-V56)
	{"keys": ["ui_a_v56", "tests_menu_v56"],
		"why": "V56 lane UICORE (data/ui/ui_a_v56.json, data/ui/tests_menu_v56.json; client/hud/ui_a_v56/ and the hooks in hud.gd, battle_view.gd, republic_map.gd, x2_route_layer.gd, system_panels.gd, app.gd, front_door/loader.gd): the A interface (ribbon, tag, combined command dock, scale watcher) and the V56 Tests list are client presentation and input. The dock reads the view and the sim and posts orders only through the view's own key and order paths (the same orders the V55_1 buttons and keys post); nothing in sim/ reads either switch, so no battle replay or hash can see them (off = V55_1 exactly: UiAV56.force_v551() / REACH_UI_A_V56=off, Tests.force_v551(); gauge UIAHASH proves the same commands give the same sim ON and OFF, its control writes_sim proves it can see a UI that writes the sim)"},
	# V56_1 lane C (S-2026-11-03-OVERNIGHT, item 8)
	{"keys": ["ui_scale_follow_v561"],
		"why": "V56_1 lane C (data/ui/ui_scale_follow_v561.json, read only by client/hud/ui_follow_v561/loader.gd; the hooks in client/hud/ui_zoom.gd, client/hud/ui_a_v56/loader.gd, client/hud/esc_menu.gd): the A UI's scale follows the screen the window is on (R-P56-8). It chooses the window's content-scale factor from the screen's size and OS scale and nothing else: a presentation number read by the window and the HUD layout, never by anything in sim/, so no battle replay or hash can see it (off = V56 exactly: UiFollow.force_v56() / REACH_UI_SCALE_FOLLOW_V561=off; gauge UIFOLLOW, its control no_follow goes red)"},
	# V56_1 lane B (S-2026-11-03-OVERNIGHT, item 7)
	{"keys": ["tests_menu_v561"],
		"why": "V56_1 lane B (data/ui/tests_menu_v561.json; client/front_door/loader.gd, tests_menu.gd): the cleaned Tests list (V56's rows minus the ones no check or recent brief uses). It is the main menu's list of review scenarios: client presentation only, nothing in sim/ reads the switch, so no battle replay or hash can see it (off = V56's list exactly: Tests.force_v56() / REACH_TESTS_MENU_V561=off; gauge TESTSLIST561 proves it)"},
	# V56 lane UIREPORTS (L9; S-2026-11-01-V56)
	{"keys": ["ui_reports_v56"],
		"why": "V56 lane UIREPORTS (data/ui/ui_reports_v56.json, read only by client/hud/ui_a_v56/reports/loader.gd; the hooks in hud.gd, system_panels.gd, republic_map.gd): the report and contact bars in the A interface's report slot are client presentation. Rows come from the player's own sensor knowledge (FogState) and the chart's fleets in contact, read only; a click on the bar flips presentation state (open, tracked, read) and posts no order and cancels none (UIA-D06), so no battle replay or hash can see them (off = V55_1 exactly: Rep.force_v551() / REACH_UI_REPORTS_V56=off; gauge REPORTFOLD proves the bar posts no order, takes no focus, never opens on a refresh and leaks no hidden name, its controls order and leak go red)"},
	# V55_1 lane BUGFIX (L14; S-2026-10-31-V551)
	{"keys": ["shake_click_v551", "hit_outline_v551", "dev_panel_v551", "tests_menu_v551"],
		"why": "V55_1 lane BUGFIX (data/ui/bugfix_v551.json, data/ui/tests_menu_v55_1.json): the system view's clicks going through to_world() (the arrival shake included), the dev view's cyan contact-hull outline skipping a retired wreck piece, the dev PERFORMANCE panel stepping left of the two-ship LOCK ON button and the V55_1 Tests list are client presentation and input, read by client/hud/bugfix_v551/loader.gd and client/front_door/loader.gd; nothing in sim/ reads them, so no replay can see them (off = V55: BugfixV551.force_v55() and Tests.force_v55(); SHAKECLICK, HITOUTLINE, DEVPANEL and TESTSLIST551 prove the off paths)"},
	# V58 lane HUDKEYS (S-2026-11-06-V58; data/v58/hudkeys.json, read only by fps/v58/loader.gd)
	{"keys": ["keys_v58", "hud_theme_v58", "hud_clock_v58", "dev_panel_v58"],
		"why": "V58 HUDKEYS (data/v58/hudkeys.json, read only by fps/v58/loader.gd): keys_v58 is the key map (P pauses, Space also in the commander views and the Sandbox, N = the ground below, O = the surface props, F1-F4 in the body; fps/v572/keymap.gd and the key table's rows in client/hud/keys_v551/loader.gd), hud_theme_v58 / hud_clock_v58 the FPS HUD in the game's theme with the world clock (fps/ui/), dev_panel_v58 Costa's dev panel (client/view3d_m01/dev_panel_v58.gd, dev builds only); client and first-person input / presentation only: nothing under sim/ reads any of them, so no battle replay or golden hash can see them (all off = V57_2: REACH_KEYS_V58 / REACH_HUD_THEME_V58 / REACH_HUD_CLOCK_V58 / REACH_DEV_PANEL_V58 = off)"},
	# V58 lane POINTS (S-2026-11-07-V58; data/v58/points.json, read only by fps/v58/loader.gd)
	{"keys": ["points_v58", "shop_v58"],
		"why": "V58 POINTS (data/v58/points.json, read only by fps/v58/loader.gd): points_v58 is the shooter's points ledger (fps/points/), earned from the soldiers' deaths, capital damage and objectives and lost in part on the body's death, with armour reducing damage taken; shop_v58 the shop panel and its key. First-person / client state only: nothing under sim/ reads either, so no battle replay or golden hash can see them (all off = V57_2: REACH_POINTS_V58 / REACH_SHOP_V58 = off)"},
	# V58 lane ROLES (S-2026-11-07-V58 wave 3; data/v58/roles.json, read only by fps/v58/loader.gd)
	{"keys": ["drop_points_v58", "readonly_map_v58", "gm_panel_v58"],
		"why": "V58 ROLES (data/v58/roles.json, read only by fps/v58/loader.gd): drop_points_v58 is the commander's drop at a set point of the board (scenario key drop_points; F8 and Shift+F8 in client/view3d_m01/drop_m04.gd), readonly_map_v58 the shooter's read-only map (the host door refuses a read-only role's orders, client/sim_host/sim_host.gd and client/battle_view.gd _post_order; the pilot seat is a shooter), gm_panel_v58 the GM panel on the dev panel (client/view3d_m01/dev_panel_v58.gd, dev builds only, calls the wave director's contract); client input / presentation and the host door only, a battle with no read-only role and no GM press posts exactly what V57_2 posted, so no battle replay or golden hash can see them (all off = V57_2: REACH_DROP_POINTS_V58 / REACH_READONLY_MAP_V58 / REACH_GM_PANEL_V58 = off)"},
	# V56 lane UIBUILD (S-2026-11-01-V56, L4; kickoff G13)
	{"keys": ["ui_build_v56"],
		"why": "V56 lane UIBUILD (data/ui/ui_build_v56.json): the A UI's building and yard (the M11 tray, the catalogue above the dock, the construction card, the system overview slot); presentation and input only, read by client/sites/ui_build_v56/loader.gd and drawn by client/sites/build_ui.gd and client/hud/system_panels.gd from the mirror read-only, paying only through V55_1's doors; nothing in sim/ reads it, so no replay can see it (off = V55_1 exactly: loader force_v551(); BUILDPAY's and YARDTRAY's OFF arms)"},
	# V60 (S-2026-11-15-V60; ALLOFF, OUTSIDE's finding): the V60 switches. None is read by a battle replay: every reader is under fps/v60/ or client/v60/, except save_compat_v60 (sim/save/compat_v60.gd), which only answers whether SaveFile.stamp_check accepts a V59-stamped save. Off = V59 exactly (the ten hashes equal golden with all of them off: docs/notes/v60/hashes_alloff.raw.txt).
	{"keys": ["dev_teleport_v60", "dev_panel_esc_v60", "esc_pause_cmd_v60", "dev_stutter_v60"],
		"why": "V60 DEVESC (data/v60/devesc.json, read only by fps/v60/devesc/loader.gd): the dev panel's TELEPORT row, the panel taking clicks while the Esc menu is open, Esc stopping the one clock in the commander views, the stutter readout; client and first-person only (client/v60/devesc/, client/view3d_m01/): nothing in sim/ reads them, so no replay can see them (off = V59: REACH_<NAME>=off)"},
	{"keys": ["fleet_pick_v60"],
		"why": "V60 FIX2 (data/v60/fix2.json, read only by fps/v60/fix2/loader.gd): a click on your own fleet's flag selects the fleet's hulls; client only (the selection), nothing in sim/ reads it (off = V59: REACH_FLEET_PICK_V60=off)"},
	{"keys": ["loadscreen_v60"],
		"why": "V60 LOAD (data/v60/loadscreen.json, read only by fps/v60/loadscreen/loader.gd): one load screen with the world clock held behind it at the start of a process that hosts the hangar; client only (client/v60/loadscreen/, client/v58/predrop_v58.gd), never in a headless run, so no replay can see it (off = V59: REACH_LOADSCREEN_V60=off)"},
	{"keys": ["runfix_v60", "rider_v60", "banshee_nolegs_v60"],
		"why": "V60 LOOK (data/v60/look.json, read only by fps/v60/look/loader.gd): the soldier's alternating run legs, the player's body on the Mongoose, the Banshees without landing legs; first-person drawing and animation only (fps/merge021/motion.gd and the craft models): nothing in sim/ reads them (off = V59: REACH_<NAME>=off)"},
	{"keys": ["mapfix_v60"],
		"why": "V60 MAPFIX-A and MAPFIX-B (data/v60/mapfix_a.json and mapfix_b.json, read only by fps/v60/mapfix_a/loader.gd and fps/v60/mapfix_b/loader.gd; one env, REACH_MAPFIX_V60): the Spirit of Fire scene document's overlay (holes, lintels, closures) and the render mesh's cut plates, built by the one map builder; the first-person hangar only, nothing in sim/ reads it (off = V59 exactly: REACH_MAPFIX_V60=off)"},
	{"keys": ["save_compat_v60"],
		"why": "V60 LOAD (data/v60/save_compat.json, read only by sim/save/compat_v60.gd): SaveFile.stamp_check accepts a save stamped with the base build (V59); read only when a SAVE or LOAD runs, never by a battle replay, and SAVERESUME's saves carry this build's own stamp (off = V59: another build's stamp is refused; REACH_SAVE_COMPAT_V60=off)"},
	{"keys": ["hitshape_craft_v60", "hull_blocks_v60", "hitfx_v60"],
		"why": "V60 SHOTS (data/v60/shots.json, read only by fps/v60/shots/loader.gd): a Spirit's and a Phantom's shot body follows the drawn model, the hull blocks the escort's and Banshee's fire roll on the player inside it, bullet hits draw Astra's 3D carrier; the first-person world only (fps/v60/shots/, hooks in fps/merge02/, fps/weapons/): no battle replay runs a player body, so none can see them (off = V59: REACH_<NAME>=off)"},
	{"keys": ["navguard_v60", "squadmind_main_v60"],
		"why": "V60 SQUAD (data/v60/squad.json, read only by fps/v60/squad/loader.gd): the walking grid's guard (fps/merge02/nav.gd) and the squad brain in the ordinary Spirit wave; soldiers on the first-person hangar's grid only, nothing in sim/ reads them, no battle replay walks that grid (off = V59: REACH_<NAME>=off)"},
	{"keys": ["fix1_v60"],
		"why": "V60 FIX1 (data/v60/fix1.json, read only by fps/v60/fix1/loader.gd; night boss): the parked craft's re-probe under the load screen, E at an aimed-at squad leader, the F7 HUD line; first-person hangar and HUD only, nothing in sim/ reads it, no battle replay (off = V59: REACH_FIX1_V60=off)"},
	# V61 (S-2026-11-17-V61; lane VEH): the vehicle switches. data/v61/veh.json, read only by fps/v61/veh/loader.gd.
	{"keys": ["turretbody_v61", "treadseat_v61", "reversesteer_v61", "climb_v61", "shellspeed_v61", "wraithaoe_v61"],
		"why": "V61 VEH (data/v61/veh.json, read only by fps/v61/veh/loader.gd): the Warthog gunner's body turning with the turret, the Scorpion's tread seats, a tank's reverse steering, its climb reach, the Scorpion's and the Wraith's shell numbers; first-person hangar vehicles only (fps/v58/vehicle_v58.gd, seat_v58.gd, crew_v58.gd), nothing in sim/ reads them, no battle replay drives a vehicle (off = V60: REACH_<NAME>=off)"},
	{"keys": ["pdhits_v61"],
		"why": "V61 VEH (data/v61/veh.json, read only by fps/v61/veh/loader.gd): the PD chair posts the weapon id turret_pd_v61 instead of turret_pd (fps/systems/combat.gd); the sim reads the new row of data/merge02/shots_m02.json only for a merge02_shot command the first-person world posts, which no golden fixture or replay carries (the old turret_pd row is untouched; off = V60: REACH_PDHITS_V61=off)"},
	{"keys": ["unstick_v61"],
		"why": "V61 VEH-FIX (data/v61/veh.json, read only by fps/v61/veh/loader.gd): a first-person body resting inside the hangar's collision is set down on the nearest free spot (fps/v61/veh/unstick.gd, called after move_and_slide in fps/actors/infantry/controller.gd); the first-person hangar only, nothing in sim/ reads it and no battle replay walks a player body (off = V60: REACH_UNSTICK_V61=off)"},
	# V61 (S-2026-11-17-V61; lane LOOK2): the look switches. data/v61/look2.json, read only by fps/v61/look2/loader.gd.
	{"keys": ["gait_v61", "bansheesit_v61", "followpace_v61", "carpool_v61"],
		"why": "V61 LOOK2 (data/v61/look2.json, read only by fps/v61/look2/loader.gd): a Marine's phase-driven leg cycle (fps/merge021/motion.gd, presentation only), the parked Banshee resting on its floor points, a follower's pace and the squad taking a free ground vehicle (fps/v58/squad_v58.gd); first-person hangar bodies only, nothing in sim/ reads them, no battle replay drives a soldier or a parked Banshee (off = V60: REACH_<NAME>=off)"},
	# V61 (S-2026-11-17-V61; lane PERF): the stutter fixes and the readout. data/v61/perf.json, read only by fps/v61/perf/loader.gd.
	{"keys": ["perf_v61", "stutter_readout_v61"],
		"why": "V61 PERF (data/v61/perf.json, read only by fps/v61/perf/loader.gd): the first-person hangar's frame split, step cap, half-rate legs and the dev panel's FRAMES line; presentation and the first-person soldiers' tick only, nothing in sim/ reads them, no battle replay runs the hangar (off = V60: REACH_<NAME>=off)"},
	# V61 SHIP-A (S-2026-11-17-V61): the Spirit of Fire's hangar is r7 (data/v61/r7/r7.json, read by fps/v61/r7/loader.gd and, for the wave's landing only, sim/merge02/loader.gd)
	{"keys": ["sof_r7_v61"],
		"why": "V61 SHIP-A (data/v61/r7/r7.json): r7 bound from Official Sprites through the one map builder (fps/v61/r7/, the first-person hangar) and, in the sim, the MERGE-02 wave's landing table (sim/merge02/loader.gd _hangar_r7 lays data/v61/r7/wave_hangar.json's six keys over wave_m02.hangar, as hangar_layout_v572 does; sim/merge02/wave.gd's ceiling guard reads hangar.beam_bottom_r23_m when present, a key only that file carries, D-V61-BOSS-13); the wave runs only in the merge02_reach slice, which no golden fixture or OLDMODEL replay builds (the ten golden hashes are checked equal with it ON and OFF). Off = V60 exactly: REACH_SOF_R7_V61=off"},
	{"keys": ["floor_r7_v61"],   # V61 FLOOR-A
		"why": "V61 FLOOR-A (data/v61/floor.json, read only by fps/v61/floor/loader.gd): the walking floor baked from r7, its zone map and hints, handed out as the soldiers' nav only when an R7Ship is in the soldiers' world and the bake is fresh; the first-person hangar only, nothing in sim/ reads it, no battle replay walks it (off = V60's walking grid exactly: REACH_FLOOR_R7_V61=off)"},
	# V61 (S-2026-11-17-V61; lane LIGHTDOOR-A): lights and doors on r7. data/v61/lightdoor.json.
	{"keys": ["lightdoor_v61"],
		"why": "V61 LIGHTDOOR-A (data/v61/lightdoor.json): r7's 206 derived light sources and 42 blast doors and shutters, built only when SHIP-A's r7 scene attaches them; first-person hangar presentation and door bodies only, nothing in sim/ reads them, no battle replay builds a hangar (off = V60: REACH_LIGHTDOOR_V61=off)"},
	# V61 (S-2026-11-17-V61; lane SQUAD): the squad brain on the zone map. data/v61/squad.json, read only by fps/v61/squad/loader.gd.
	{"keys": ["squadbrain_v61", "squadcommit_v61", "squadcmd_v61", "squadmove_v61", "squadmem_v61", "squadlearn_v61", "squaddeck_v61"],
		"why": "V61 SQUAD (data/v61/squad.json, read only by fps/v61/squad/loader.gd): the first-person soldiers' commitment, per-side commander jobs on zones and links, zone routes and door stacks, memory of losses by zone, learned hint weights (off) and the deck layer; soldiers on the first-person hangar's grid only, nothing in sim/ reads them, no battle replay walks that grid (off = V60: the master squadbrain_v61 off, REACH_<NAME>=off)"},
	# V64 (S-2026-11-24-V64; lane FEEL2S): the score and spot switches.
	{"keys": ["score_v64", "spot_v64"],
		"why": "V64 FEEL2S (data/v64/score.json, data/v64/spot.json, read only by fps/v64/score/loader.gd and fps/v64/spot/loader.gd): the player's kill / vehicle / assist / spot-assist points and the spot key with its red arrow; first-person body only (fps/v64/, hooks in fps/merge02/soldier.gd, director.gd, fps/systems/input_router.gd, demo.gd), observers only: nothing in sim/ reads them and no battle replay runs a player body (off = V63: REACH_SCORE_V64=off, REACH_SPOT_V64=off)"},
	# V65 V64REDS (S-2026-11-25-V65): the V62-V65 first-person switches that had no row (OLDMODEL's OUTSIDE arm listed 60). Each row below was checked by a grep of sim/ and client/
	# for the flag names: no battle-replay code reads any of them (the two exceptions are named in their rows). Rows are per data file, with the way back each file already documents.
	{"keys": ["kerel_r2_v62", "kerel_split_v63", "kerel_floor_v62", "kerel_garrison_v62"],
		"why": "V62/V63 the Kerel board's first-person layout, floor and garrison (data/v62/kerel/kerel.json, kerel_floor.json, kerel_garrison.json; read by fps/v62/): the first-person Kerel raid only, no sim/ or client/ reader, no battle replay builds a Kerel board (off = V61: REACH_KEREL_R2_V62=off, REACH_KEREL_FLOOR_V62=off, REACH_KEREL_GARRISON_V62=off, REACH_KEREL_SPLIT_V63=off)"},
	{"keys": ["sofpath_v62", "sofpath_cover_v62", "sofpath_open_v62", "sofpath_gate_v62", "sofpath_turn_v62"],
		"why": "V62 SOF-PATH-FIX (data/v62/sofpath.json, read by fps/v62/sofpath/loader.gd): how first-person soldiers route on the hangar zone map; the first-person hangar's grid only, nothing in sim/ or client/ reads it, no battle replay walks that grid (off = V61: REACH_SOFPATH_V62=off)"},
	{"keys": ["contactmem_v63", "coverhabit_v63", "alarm_v63", "hearing_v63", "threattgt_v63", "closethreat_v63", "cohesion_v63", "retreatfire_v63", "bound_v63", "sentrypace_v63"],
		"why": "V63 the first-person soldiers' AI ladder (data/v63/ai.json, read by fps/v63/ai/): contact memory, cover habit, alarm, hearing, threat targets, close threat, cohesion, retreat fire, bounding, sentry pace; the first-person soldiers on the hangar / Kerel only (fps/merge02 brains), nothing in sim/ or client/ reads them (the ten ship-battle AI switches live in model.json), no replay runs them (off = V62: REACH_<NAME>=off)"},
	{"keys": ["hitbox_sim_v63", "simmuzzle_v63", "countbudget_v63", "doorclock_v63", "ridedraw_v63", "warmghost_v63", "kpost_v63", "r7map_ship_v63", "fireteam_sid_v63", "pathstep_v63", "turnhold_v63", "turnhold_route_cause_v63", "turnhold_post_holders_v63"],
		"why": "V63 determinism, Kerel posts and spawns, path steps and turn hold (data/v63/determ.json, kpost.json, kspawn.json, pathstep.json, turnhold.json; read by fps/v63/): first-person fight rules (muzzle and hit boxes by the sim tick, door clock, ride draw, spawn ids, path stepping, turn hold); no sim/ or client/ reader, no battle replay runs a first-person fight (off = V62: REACH_<NAME>=off)"},
	{"keys": ["r7wave_v63"],
		"why": "V63 WAVEFIX (data/v63/r7wave.json): the first-person hangar raid's wave table. Read by sim/merge02/loader.gd and wave.gd and client/merge02/wave_reader.gd: sim/merge02 is the first-person raid's own director data, which no ship-battle replay (the fixtures OLDMODEL runs) loads; a first-person fight is gauged by KSAME and the wave rows (off = V62: REACH_R7WAVE_V63=off)"},
	{"keys": ["bound_v64", "simeye_v64", "riflush_v64", "fallfix_v64", "pathfix_v64", "pathfix_gate_v64", "pathfix_legcut_v64", "guns_v64", "brburst_v64", "vitals_v64", "heatcool_v64", "radar_v64"],
		"why": "V64 first-person lanes BOUND, DETFIX, FALLFIX, PATHFIX, GUNS, FEEL2H, FEEL2R (data/v64/bound.json, detfix.json, fallfix.json, pathfix.json, guns/, vitals/, radar/; read by fps/v64/): the first-person bounding code, the sim eye and event flush for a moving player, the p607 landing snap, the zone-link crossing, the final guns, shield / health / heat and the hexagon radar; nothing in sim/ or client/ reads them, no battle replay runs them (all off = V63, REACH_<NAME>=off; the shield-off hash run in V64_HASH_EVENTS.md)"},
	{"keys": ["feel_v64", "feelshield_v64", "feelrange_v64", "feelart_v64", "reload_class_v64", "feelbloom_v64", "firstshot_v64", "reloadfill_v64", "hostilered_v64", "vrecoil_v64", "impact3d_v64", "sndtail_v64", "craftfx_v64"],
		"why": "V64 FEEL1, WFX (data/v64/feel/feel.json, hostile.json, wfx.json; read by fps/v64/feel/, client/v64/hostile/loader.gd, fps/v64/wfx/): the unified feel HUD and sounds, hostile red in the commander view (client/v64/hostile/loader.gd: a colour only), vehicle recoil, 3D impacts, sound tails; presentation only, nothing in sim/ reads them (off = V63: REACH_<NAME>=off)"},
	{"keys": ["flyfeel_v65", "hud2_v65"],
		"why": "V65 FLYFEEL, HUD2 (data/v65/flyfeel/profiles.json, data/v65/hud2/hud2.json): the flying feel profile and the second HUD pass; first-person presentation, no sim/ reader, no battle replay runs them (off = V64: REACH_FLYFEEL_V65=off, REACH_HUD2_V65=off)"},
	{"keys": ["simlod_v65", "meshlod_v65"],
		"why": "V65 LOD (data/v65/lod/lod.json, read by fps/v65/lod/loader.gd): meshlod sets visibility ranges on a vehicle's drawn meshes (the first-person vehicle sites and, as a presentation call only, client/view3d_m01 and client/merge02/wave_view_m02.gd); simlod (ships OFF) thins first-person soldiers' thinking when far from every player. No battle-replay code in sim/ reads either (grep of sim/ for the flag names and the loader: none); off = V64: REACH_MESHLOD_V65=off, REACH_SIMLOD_V65=off"},
	{"keys": ["alarmone_v65", "r7wave_v65"],
		"why": "V65 R7WAVE (data/v65/r7wave/alarmone.json, r7wave.json): alarmone puts the alarm circle in the tasked squad's own beliefs (fps/v65/r7wave/alarmone.gd; first-person soldiers only); r7wave_v65 lays a 3 km wave start over the first-person hangar raid's wave table, read only by sim/v65/r7wave/loader.gd and the one hook in sim/merge02/loader.gd _hangar_r7 (the r7 raid, as r7wave_v63 above: no battle replay runs it). Off = V64: REACH_ALARMONE_V65=off, REACH_R7WAVE_V65=off"},
	{"keys": ["veh0_v65"],
		"why": "V65 VEH0/VEHC (data/v65/veh0/switches.json; packages data/v65/vehicles/*.json, read by fps/v65/vehicles/loader.gd): the first-person vehicle packages (R5 Scorpion, the Covenant set); no reader in sim/ or client/. Off = V64: REACH_VEH0_V65=off"},
	{"keys": ["vfx2_v65"],
		"why": "V65 VFX2 (data/v65/vfx2/vfx2.json, read by fps/v65/vfx2/loader.gd; hooks in fps/v58/vehicle_v58.gd and fps/systems/combat.gd): the vehicle shot effects, presentation only, no reader in sim/ or client/. Off = V64: REACH_VFX2_V65=off"},
	# V65 DROPMODE (S-2026-11-25-V65): the dropship HOVER / FLIGHT modes.
	{"keys": ["dropmode_v65"],
		"why": "V65 DROPMODE (data/v65/dropmode/modes.json, read by fps/v65/dropmode/loader.gd): the player's dropship HOVER / FLIGHT modes, the Z toggle and the wing / engine tilt (hooks in fps/actors/dropship/controller.gd, fps/systems/input_router.gd, fps/ui/hud.gd); first-person only, no reader in sim/ or client/ (off = V64: REACH_DROPMODE_V65=off, gauged by DROPMODE-OFF)"},
	# dropmode_npc_v65 SHIPS ON and sim/ reads it (sim/v65/dropmode/loader.gd; sim/merge021/flight3d.gd vtol_step caps a Spirit wave dropship's speed and acceleration; sim/merge02/wave.gd marks the r7 interior route en route). Handled like r7wave_v63 / r7wave_v65 above, an EXEMPT row, not a PUTBACK: both readers run only for a Spirit wave on the board (the merge02_wave command and the director), which no fixture OLDMODEL replays issues, so the V35/V36 replays never reach the code. A PUTBACK would need a force_/reset pair in the sim loader to change nothing. What measures it instead: the ten golden hashes with the switch ON (V65 fold, bash tools/v64_hashes.sh v65fold_dm shared: 6/6 fixtures, live, traffic, fleets, econ equal golden) and the lane's own gauges (DROPMODE-NPCWAVE, its ignore control, DROPMODE-OFF).
	{"keys": ["dropmode_npc_v65"],
		"why": "V65 DROPMODE NPC (data/v65/dropmode/modes.json flags): the sim-flown Spirit wave dropships fly the HOVER / FLIGHT profiles (sim/v65/dropmode/loader.gd, hooks in sim/merge021/flight3d.gd and sim/merge02/wave.gd). SIM-READ, ships ON: exempt only because the wave director is not run by any fixture OLDMODEL replays (no merge02_wave command), the same ground as r7wave_v63; golden hashes unmoved with it on (off = V64: REACH_DROPMODE_NPC_V65=off, gauged by DROPMODE-NPCWAVE and its ignore control)"},
]

var checks := 0
var failures: Array = []
var putback: Array = []


func _ok(name: String, cond: bool, d: String = "") -> void:
	checks += 1
	print("  [%s] %-40s %s" % ["PASS" if cond else "FAIL", name, d])
	if not cond:
		failures.append(name)


## OUTSIDE freeze (Claude1 2 Dec 03:21Z): the flags in FROZEN were accepted as they were on 2 Dec; any other flag outside model.json needs PUTBACK or EXEMPT.
const FROZEN := "res://tests/operational/outside_frozen_2026-12-02.json"
var fake_new_flag := false   ## --self-test-newflag: a fake new flag outside model.json; OUTSIDE must go red


func _initialize() -> void:
	var control := false
	putback = PUTBACK.duplicate(true)
	for a in OS.get_cmdline_user_args():
		if String(a) == "--self-test":
			control = true
		elif String(a) == "--self-test-newflag":
			fake_new_flag = true
			print("    SELF-TEST (newflag): a fake new flag zz_fake_new_flag_v99 is declared outside model.json; OUTSIDE must go red")
		elif String(a) == "--self-test-outside":
			putback = putback.filter(func(r): return not (r["keys"] as Array).has("fighters_real_v44"))
			print("    SELF-TEST (outside): fighters_real_v44's row is dropped from PUTBACK; OUTSIDE and the replays must go red")
	print("--- tests/operational — V36 A7 OLDMODEL: every Rule 18 flag at V35 reproduces V35%s ---" % (
		"  [SELF-TEST: flags left at the file's values]" if control else ""))
	var file_flags: Dictionary = CombatModel.all_flags()
	var v35: Dictionary = CombatModel.v35_flags()
	var flipped: Array = []
	var no_way_back: Array = []
	for k in file_flags:
		if not v35.has(k):
			no_way_back.append(String(k))
		elif file_flags[k] != v35[k]:
			flipped.append("%s: %s (V35 %s)" % [k, str(file_flags[k]), str(v35[k])])
	print("  the file flips %d of %d flags: %s" % [flipped.size(), file_flags.size(),
		", ".join(PackedStringArray(flipped)) if not flipped.is_empty() else "none"])
	_ok("FLAGS every flag has a v35 value", no_way_back.is_empty(),
		"%d flags" % file_flags.size() if no_way_back.is_empty() else "no v35 value: " + ", ".join(PackedStringArray(no_way_back)))
	_outside_arm()
	if not control:
		CombatModel.force_v35()
		_put_back()
	for pair in [["venator", V35_VENATOR], ["siege", V35_SIEGE]]:
		var sim: BattleSim = ShipData.build_named(String(pair[0]))
		var steps := 0
		while not sim.finished and steps < int(4000.0 / FIXED_DT):
			sim.step(FIXED_DT)
			steps += 1
		var h: String = HB.state_hash(sim)
		_ok("HASH %s at V35" % pair[0], h == String(pair[1]), "%s %s %.1f s (V35 %s)" % [h, sim.winner, sim.time, pair[1]])
	_names(file_flags)
	CombatModel.reload()
	_v36_arm(file_flags, control)
	CombatModel.reload()
	_reset_outside()
	if failures.is_empty():
		print("OLDMODEL: all %d checks passed" % checks)
	else:
		print("OLDMODEL: FAILED %d of %d — %s" % [failures.size(), checks, ", ".join(PackedStringArray(failures))])
	quit(0 if failures.is_empty() else 1)


## V37 A8 — the second arm: every V37 flag at V36 reproduces V36's six hashes.
func _v36_arm(file_flags: Dictionary, control: bool) -> void:
	# dynamic, so this file also parses on a tree with no V37 flags (Phase A):
	# there the arm is the identity and the six fixtures are simply V36's
	var has36: bool = false
	for k0 in file_flags:
		if not V36_FLAG_NAMES.has(String(k0)):
			has36 = true
	var cm = load("res://sim/operational/combat/loader.gd")
	var v36: Dictionary = cm.v36_flags() if has36 else {}
	var missing: Array = []
	for k in file_flags:
		if not V36_FLAG_NAMES.has(String(k)) and not v36.has(k):
			missing.append(String(k))
	_ok("FLAGS36 every V37 flag has a v36 value", missing.is_empty(),
		"%d V37 flags: %s" % [v36.size(), str(v36.keys())] if missing.is_empty() else "no v36 value: " + ", ".join(PackedStringArray(missing)))
	if not control and has36:
		cm.force_v36()
	if not control:
		_put_back()
	print("  V36 arm flags: %s" % str(CombatModel.all_flags()))
	for f in ["main", "duel", "screen", "siege", "tyrant", "venator"]:
		var sim: BattleSim = ShipData.build_named(String(f))
		var steps := 0
		while not sim.finished and steps < int(4000.0 / FIXED_DT):
			sim.step(FIXED_DT)
			steps += 1
		var h: String = HB.state_hash(sim)
		_ok("HASH %s at V36" % f, h == String(V36_HASHES[f]), "%s %s %.1f s (V36 %s)" % [h, sim.winner, sim.time, V36_HASHES[f]])


func _names(file_flags: Dictionary) -> void:
	var used: Dictionary = {}
	var unknown: Array = []
	var re := RegEx.new()
	re.compile("CombatModel\\.(?:flag|force|is_v36)\\(\"([a-z_]+)\"")
	var files: Array = []
	_files("res://sim", files)
	for path in files:
		var f := FileAccess.open(path, FileAccess.READ)
		var txt: String = f.get_as_text()
		f.close()
		for m in re.search_all(txt):
			var n: String = m.get_string(1)
			used[n] = true
			if not file_flags.has(n) and not unknown.has(n):
				unknown.append("%s (%s)" % [n, path.replace("res://", "")])
	# the loader's cached readers name their flags in _refresh()
	var lf := FileAccess.open("res://sim/operational/combat/loader.gd", FileAccess.READ)
	var ltxt: String = lf.get_as_text()
	lf.close()
	var re2 := RegEx.new()
	re2.compile("_flags\\.get\\(\"([a-z_]+)\"")
	for m in re2.search_all(ltxt):
		used[m.get_string(1)] = true
	var unread: Array = []
	for k in file_flags:
		if not used.has(k):
			unread.append(String(k))
	_ok("NAMES every flag named exists and is read", unknown.is_empty(),
		("%d flags read under sim/%s" % [used.size(), ("; not read yet (their phase has not landed): " + ", ".join(PackedStringArray(unread))) if not unread.is_empty() else ""]) if unknown.is_empty() else "unknown: " + ", ".join(PackedStringArray(unknown)))


static func _files(dir: String, out: Array) -> void:
	var da := DirAccess.open(dir)
	if da == null:
		return
	for f in da.get_files():
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d in da.get_directories():
		_files(dir.path_join(d), out)


## V44 — put every outside flag back (PUTBACK), and say which.
func _put_back() -> void:
	var done: Array = []
	for r in putback:
		var sc = load(String(r["reader"]))
		if sc != null and sc.has_method(String(r["back"])):
			sc.call(String(r["back"]))
			done.append("%s (%s)" % [", ".join(PackedStringArray(r["keys"])), r["back"]])
	print("  outside flags put back: %s" % (", ".join(PackedStringArray(done)) if not done.is_empty() else "none"))


func _reset_outside() -> void:
	for r in PUTBACK:
		var sc = load(String(r["reader"]))
		if sc != null and sc.has_method(String(r["reset"])):
			sc.call(String(r["reset"]))


## V44 OUTSIDE — every flag declared in a data file's top-level "flags" block,
## outside model.json, has a PUTBACK row whose reader and methods exist.
func _outside_arm() -> void:
	var declared: Dictionary = {}     ## key -> file
	var files: Array = []
	_json_files("res://data", files)
	for path in files:
		if String(path) == "res://data/combat/model.json":
			continue
		var f := FileAccess.open(path, FileAccess.READ)
		if f == null:
			continue
		var d = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(d) != TYPE_DICTIONARY or typeof(d.get("flags")) != TYPE_DICTIONARY:
			continue
		for k in (d["flags"] as Dictionary):
			if not String(k).begins_with("_"):
				declared[String(k)] = String(path).replace("res://", "")
	if fake_new_flag:
		declared["zz_fake_new_flag_v99"] = "data/fake/new_flag.json"
	var covered: Dictionary = {}
	var broken: Array = []
	var frozen_n := 0
	var ff := FileAccess.open(FROZEN, FileAccess.READ)
	if ff != null:
		var fd = JSON.parse_string(ff.get_as_text())
		ff.close()
		if typeof(fd) == TYPE_DICTIONARY and typeof(fd.get("frozen")) == TYPE_DICTIONARY:
			for k in (fd["frozen"] as Dictionary):
				covered[String(k)] = true
				frozen_n += 1
	for e in EXEMPT:
		for k in (e["keys"] as Array):
			covered[String(k)] = true
	for r in putback:
		var sc = load(String(r["reader"]))
		if sc == null or not sc.has_method(String(r["back"])) or not sc.has_method(String(r["reset"])):
			broken.append("%s: %s has no %s/%s" % [str(r["keys"]), r["reader"], r["back"], r["reset"]])
			continue
		for k in (r["keys"] as Array):
			covered[String(k)] = true
	var missing: Array = []
	for k in declared:
		if not covered.has(k):
			missing.append("%s (%s)" % [k, declared[k]])
	_ok("OUTSIDE every flag outside model.json has a way back", missing.is_empty() and broken.is_empty(),
		("%d flags: %d put back by %d rows, the rest exempt with a reason or frozen on 2 Dec (%d frozen)" % [declared.size(), declared.keys().filter(func(k): return not _exempt(String(k))).size(), putback.size(), frozen_n]) if missing.is_empty() and broken.is_empty()
		else "no put-back (not frozen, %d frozen): %s%s" % [frozen_n, ", ".join(PackedStringArray(missing)), ("; broken rows: " + "; ".join(PackedStringArray(broken))) if not broken.is_empty() else ""])


static func _json_files(dir: String, out: Array) -> void:
	var da := DirAccess.open(dir)
	if da == null:
		return
	for f in da.get_files():
		if f.ends_with(".json"):
			out.append(dir.path_join(f))
	for d in da.get_directories():
		_json_files(dir.path_join(d), out)


static func _exempt(k: String) -> bool:
	for e in EXEMPT:
		if (e["keys"] as Array).has(k):
			return true
	return false
