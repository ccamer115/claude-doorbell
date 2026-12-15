# CRV-05 Gemini item 6: joinerai_v70 (ON). LAN joiners in the worker brains, no UNSC friendly fire, and seen when seated.
Done 03:32Z 15 Dec, cloud, base 11273cdc + v6 + v7a (e2a0d35f). Builds on friendline_v70 (DEDUP.md): friendline stops UNSC AI choosing to shoot through a joiner; this switch makes the round itself pass through him.

## Gemini's claim, checked part by part (real-ENet pair, tests/v70joinerai/ji_pair.sh)
1. POOL: true. brains._publish_from_store (soldierstore_v66 ON = the live path) gave ReachBrainPool.publish_store only the host's player (6 floats). The C++ read exactly one record. Off: a grunt 30 m from the joiner had near list [12,10,11,7,9,8,4,3], without the joiner.
2. FF: true. director._shot_exclusions left out the host's player but not a joiner's proxy. Off: 12 Marine rounds through the joiner gave 12 hits, hp 100 -> 4.
3. VEH: true. A seated joiner is a hidden proxy inside the hull, so the Amalgam's LOS rays stop on the hull (a plain ray says hidden). Off: _can_see gave 0/5.
4. Wraith _detonate "-1000" credit: NOT a bug. Vehicle shells run on the shooter's own machine, where -1000 is that machine's player. A joiner's vehicle on the host is a ghost copy, which draws the blast only (LAN15). No change.

## Fix (fps/v70/joinerai/joinerai.gd + 3 hooks + C++)
- POOL: every live joiner proxy is added after the host's player as another 6-float record. In C++, ReachBrainPool.publish_store loops over the records, up to 16 (STORE_PLAYERS_MAX), and a new store_players_max() is bound. With an older library, GDScript sends only the host's record (exactly as before) and counts stats.pool_old_lib.
- FF: a UNSC shooter's exclusions add every UNSC joiner proxy's hit boxes, which is the same rule the host's player gets.
- VEH: in brain_base._can_see, a joiner proxy seated as driver or rider (vehnet seats/riders) uses foefire's rule: a ray that ends on his own vehicle counts as seen.
- Hooks are preloaded consts (no per-shot load()).

## Gauge (pair) ON: rc 0, 3/3 PASS (logs/ji_on4_rows.txt)
- J6-POOL: near list [12,10,11,7,9,8,-2002,4] holds the joiner (-2002), and 97 records were added.
- J6-FF: 0 hits from 12 rounds. Exclusions were 14 (6 of the joiner's boxes in it).
- J6-VEH: joiner in a parked Lance, Elite 35 m off: 5/5 seen, while a plain ray says the hull hides him.
## Red REACH_JOINERAI_V70=off: rc 1, all 3 FAIL (logs/ji_off_rows.txt).
A rerun after a one-line equivalent rewrite (warnscan: size/6 >= cap became size >= cap*6) : rc 0, 3/3 PASS again (logs/ji_on5_rows.txt).

## Gates (v7 bat + PLAY_SAFE_add lines after PILOTLOST)
swreg GREEN, playsafe GREEN (240), dupkeys GREEN, warnscan GREEN, hdr written.

## Files
- I6_joinerai_v70_on_v7a.diff (full) and I6_joinerai_v70_code_only_no_swreg.diff, plus swreg_entry_joinerai_v70.json (merge by key). PLAY_SAFE line: PLAY_SAFE_add_JOINERAI.txt.
- reach_soldier.linux.template_debug.x86_64.so: the cloud Linux build used by the gauge (godot-cpp c83a6514), for reference only.

## PC rows owed
1. Rebuild the reach_soldier DLL (native/build.sh) from this diff. Until then POOL stays as before on Windows (safe; the other two parts work).
2. LAN pair PC host + laptop joiner: Marines fire past a joiner without hurting him; an Amalgam squad engages a joiner driving a Warthog.
3. Host frame row ON/off with 1-2 joiners and 140 soldiers (expected ~0: a few records per publish and a 6-proxy loop per UNSC shot).
