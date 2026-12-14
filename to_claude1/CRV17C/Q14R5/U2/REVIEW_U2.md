# U2 self-review round 2 (refill 5): the next 25 hunks + everything landed since 17:16Z. Fiction: a video game.
Tree: cloud /root/w/t1 branch u2 = REVIEW_STACK + the 18:20Z REFRESH_QUEUE in order: T1 01-03, tilecap, skyskip, T1 04, T7, T6 01/02, T5,
FALLGUARD v2, hogsalvo 04/05, perfload T4, REMOVALS_SPACE 01-06, growcap MERGED (on 3eef2676, caps/smlogcap superseded), T10 bfmantle ON + flightdmg overlay dev env.
All apply; two hand merges: terrain_collide.gd tail preloads (tilecap+skyskip vs perfload: keep all three) and data/v66/bfflight.json (stack's
bfland_terrain/bframpfit true + bfmantle true). R2M survival (pool 6, Legend table) has not landed yet: not reviewed.

| # | Hunk | Risk class | Verdict |
|---|---|---|---|
| 1 | hogsalvo 04 x T1 03 airclaim: a joiner's Rocket Warthog salvo on a craft | net authority, damage | FIXED U2/02: T1 03 counted a salvo only on a vehicle_v58 body; hogsalvo moved the Rocket Warthog salvo onto hog_v58 (a child with _ray). The host capped the joiner's 260 rocket at the hog's own 120 (46 %). Now the hog's salvo counts for the rocket seat (same rule as the hog rocket row). Rows L6 (gunner, not capped) + A6 (driver, small). Control REACH_AIRCLAIM_CONTROL=hogsalvo FAILs L6; red arm FAILs (bad 11). |
| 2 | REMOVALS_SPACE 01-06 (six flags) | removals, V58 missing-flag-ON trap | TEST U2/01: ledger data/v70/removed_flags.json + 6 names; gate PASS, --control=reader FAIL. orbital_slots is also the world slot ARRAY key in 4 files: allowed with reason. flux_charge's loader defaulted missing to TRUE: the reader went with it (checked: no literal left). |
| 3 | REMOVALS_SPACE 02 travel_v54 PLAY_FLAGS | removals | SAFE: anchor_follow_v54 kept (only the trailing comma moved). |
| 4 | REMOVALS_SPACE old walk scripts (tools/v54/v55 switch walks) still set REACH_ATTACK_LAND_V54 / REACH_FIRE_LANES_V55 | dead env | NOTE: historical walk tools; the envs are now no-ops. No game effect. |
| 5 | fallguard out_of_world | hot path, vehicles | SAFE: Terrain.height_at includes ground stamps (craters), so a vehicle in a crater is not sent home; non-finite still resets; off-grid / hangar = old line. FG rows 7/7 PASS on this tree. |
| 6 | fallguard on the hog (warthog_var tick) | vehicles | SAFE: same helper, one line. |
| 7 | hogsalvo 04 hog_v58 new fields (actor_id, row, turret_node ...) | shared state | SAFE: on the hog CHILD node, not the rover; is_vehicle / vid read the rover; HOGSALVO PASS on this tree. |
| 8 | hogsalvo _play_shot(where, sound) | sound | SAFE: ternary is right-assoc, old one-arg calls unchanged. |
| 9 | hogsalvo 05 recoil rows (warthog_gauss, rhino) | feel | SAFE (GUESS numbers, PC look row owed by its author). |
| 10 | growcap G1 kills trim | memory | SAFE: only tests read director.kills; counters use stats.kills. |
| 11 | growcap G2 Vfx2Host ledger trim (4000) | memory, tests | SAFE: no game reader; no gauge reads it with a cursor. |
| 12 | growcap G3/G4 squad / pilot log trims (20000) | tests that cannot fail | NOTE: tests/v66bfflight/probe_v8.gd reads SQ.log_lines from a saved size cursor; a trim mid-probe (past 25,000 lines) would make it read nothing. Unlikely in a probe run; flag for the owner. |
| 13 | growcap G5 missile log (2000) | memory | SAFE: readers iterate (probe_hoverdrop) or count new rows in one call (stormq). |
| 14 | growcap G11 perf68 compact_parts at cursor wrap | hot path | SAFE: runs when the cursor is already 0; freed parts were skipped anyway. |
| 15 | growcap G6-G10, G12, G14 prune_freed / prune_older | shared state | SAFE: only freed ids or entries past their own gap; ids never reused. |
| 16 | perfload T4 json() cache | shared state | SAFE: both readers (deathcam cfg, firstshot _doc) only read the returned Dictionary. |
| 17 | perfload T4 ld() sites (HUD draw, clips gearlow, desert_game_node) | hot path | SAFE: same script object as load(); off = load() each call. |
| 18 | terrain_collide tail merge (tilecap/skyskip/perfload preloads) | merge | SAFE: three consts, no duplicates; --import result below. |
| 19 | bfmantle_v66 ON | gameplay | SAFE: gauge fixed for spartanjump (2.77 m housing), reds fail; PLAY_SAFE REACH_BFMANTLE_V66=off is in the refresh list. |
| 20 | flightdmg_overlay_v67 to dev env | removals | SAFE: loader.flag defaults a missing key to false (checked fps/v67/flightdmg/loader.gd:32): the overlay stays hidden. |
| 21 | T6 v70 headers (954 comment lines) | comments | SAFE: comment lines only (no other +/- lines in the diff). |
| 22 | T5 leaks gauge | tests | SAFE: lk.sh exits with Godot's code (rc kept before grep). |
| 23 | T7 swdoc status column | docs/tool | SAFE: tool + doc only. |
| 24 | stallpair air_row | hot path | SAFE: duplicates the air row per call for vulture/hawk only; no caller writes to the row. NOTE: on() reads env every call (cheap per T4's measure). |
| 25 | tilecap/skyskip run.sh exit codes | tests | Already FIXED in T1/04 (pipefail). |
