# CRV17 item 1: survremote_v70 (bosses, bombers, Cicada gunners and the brain pool see LAN joiners)

Base: main 8d973774 (= ac57a0e2 + MAIN_8d973774 diff). Patch: survremote_v70_on_8d973774.diff (git apply -p1). Also applies clean on ac57a0e2 and on the 5 pm stack tip d245499c.
Switch: data/v70/survremote.json flags.survremote_v70 = true (the PC can ship it false); env REACH_SURVREMOTE_V70=on|off wins.
OFF = identical: every new branch is behind on(), or loops over SurvRemote.bodies()/proxies() which return [] when off. Solo (no joiners / not host) = OFF exactly.

## Diagnosis (source read, 8d973774)
- beetle_drive._target, bomber_pilot._pick_target, bomberruns._plan, survdrop._pick read game.player only; world.remotes never looked at.
- brains._publish sends d.player_proxy only to ReachBrainPool (id -1000); joiner proxies (id -2000-nid, Soldier nodes in world.proxy_dir) are left out, so LOD (pose_due / far_think via nearest_d2), squad contacts and friend_in_line ignore joiners.

## Fix (fps/v70/survremote/survremote.gd + 5 call sites)
- Beetle: nearest player wins, joiner by the same #121 rule (600 m old rule; 300 m and on the ground with beetlewalk; airborne = agl > beetle_air_agl_m 15, a guess).
- Bombers: host (if within 2.5 km of the firebase) + every joiner within 2.5 km; bomber idx + run (pairs: pair + run) take turns, host first. With no joiner near: the old pick.
- Cicada gunner: each joiner is a candidate "remote" with the player's weight (prefer_player); tracking and bolt bookkeeping treat it like "marine".
- Brains: joiner proxies published like the player (snapshot path); pose_due + far_think keep full rate when a joiner is within hitlod_near_m / farthink_m (GDScript check, both paths).
- NOT covered: the soldier-store path (soldierstore_v66, off in data) still sends only the host's player to C++ (publish_store takes one player: a C++ change). Joiner damage routing is unchanged (existing net code).

## Gauge: tests/v70survremote/ri_survremote.gd (gauge_and_rows.txt)
Stand-in host world with 1 joiner 180 m from the firebase, host 5 km out; runs the real pickers.
- ON: PASS (beetle both rules, bomber, bomberruns, Cicada all pick the joiner; SOLO keeps the old picks).
- RED REACH_SURVREMOTE_V70=off: FAIL (all pick the firebase / nothing). RED REACH_SURVREMOTE_CONTROL=nobody: FAIL.
- 0 parse errors on all 8 files. ri_flyin start/land PASS on 8d973774 + patch (survival boots and waves start, no script errors).
- Not run (cloud): brain-pool rows (no C++ .so here), a real 2-process LAN survival pair. Terrain p_offset errors in the gauge log are the cloud stand-in heights, harmless.
