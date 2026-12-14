# REVIEW_STACK 30-min LAN soak: stack vs bare fec5a422 (Claude2 cloud, FF3 thread, done 18:24Z 14 Dec)

**Result:** no blocker for the review stack.
- Memory: the stack held 803 -> 870 MB (flat after warm-up). Bare fec5a422 climbed 790 -> 1,446 MB (squad.pending reached 5.0M entries; sharecap is missing there).
- Orphans, kill credit and seats are the same in both arms. Frames are faster on the stack.
- Two small stack-only error sources were found and fixed (patch below).
- One open observation (the host's player squad tracks) is listed for the PC LAN rehearsal.

Rig (both arms):
- Cloud headless; host + 2 joiners (FriendA, FriendB, both stay) on 127.0.0.1.
- SURVIVAL_JOIN.bat env with REACH_SURVIVAL_START_S=1140 (from clock 19:00, endless waves with Titan Beetles), REACH_STRIKE_V69=on, PS_FIGHT_S 1800.
- Joiners run rifle/grenade plans (A also strike + buy).
- Probe: tests/v70pairsoak/ps_soak.gd (soak additions: ps_soak_soakprobe_on_REVIEW_STACK.diff, 9a9fe41f..., test only).
- Script: soak30/stack_soak.sh; summariser: soak30/summ.py.
- Arms run one after the other, not side by side.
- stack = fec5a422 + REVIEW_STACK_on_fec5a422.diff + sharecap_v70 + caps_v70 (cloud tree /home/user/w/stk).
- bare = fec5a422 (/home/user/w/bare). Both trees carry the same cloud rig: placeholder glbs, stub r16 and nav.

| | stack | bare fec5a422 |
|---|---|---|
| MEMORY_STATIC t40 -> t1820 | 803 -> 870 MB (t340 854, t960 863, t1560 869) | 790 -> 1,446 MB (t360 1,214, t720 1,418, t1680 1,446) |
| squad.pending at 30 min | 0 (sharecap) | 5,001,703 |
| nodes / objects start -> end | 20,097 -> 20,366 / 42.9k -> 45.6k | 20,142 -> 20,209 / 42.9k -> 45.7k |
| orphan nodes (every 120 s) | 70 flat | 70 flat |
| host frame mean, thirds of the run (ms) | 24.6 / 10.2 / 12.5 | 54.1 / 15.6 / 19.8 |
| host frames / over 50 ms | 139,614 / 2,325 | 85,776 / 5,659 |
| kill credit FriendA (rifle claims/kills, frag) | 75/72, 8/8 | 84/72, 8/8 |
| kill credit FriendB | 83/75, 8/8 | 93/75, 8/8 |
| deaths = respawns (A, B) | 15=15, 13=13 | 18=18, 16=16 |
| points book at end (A / B) | 106,300 / 107,050 | 107,200 / 107,800 |
| seats / seats_gone / book_gone | 0 / 0 / 0 | 0 / 0 / 0 |
| killcredit earn_tx (host) | 89 | 100 |
| net histories (vehnet view_err) | 105.6k (netcap holds it at 100k+10k) | 365.9k, still growing |
| squad_v58 pending_orders / director squads | 4 / 4 | 8 / 5 |

Frame times are cloud CPU (4 cores, headless, 3 Godot processes). Compare them only stack vs bare, never with the PC.

## Script error groups (soak30/<arm>/error_groups.txt; message + first "at:" line, per process)
- The same in both arms (cloud rig noise, not code):
  - rifle.gd:96/294 viewmodel / muzzle_light on Nil: rifle.glb placeholder, ~100-200k lines per process.
  - fx_binding_reference.gd set_meta on Nil + assertion: missing astra fx glbs.
  - "Can't open file" astra/n07 tracer and impact glbs.
- **Stack only, FIXED** (soak30/soak_fixes_on_REVIEW_STACK.diff, 594f89ec..., 2 files, 4 lines):
  1. fps/v68/perf68/perf68_node.gd _is_vehicle_part: `k in game.vehicles` asked the typed Array[PhysicsBody3D] about meshes. That gave 2,501 engine errors ("find ... does not inherit from PhysicsBody3D") on every boot, host and each joiner, because shadowcut/visrange are ON in the stack. The fix asks only for a PhysicsBody3D, so the answer is the same.
     - Checked: boot errors 2,501 -> 0; static memory identical (772.7 MB); tests/v68perf68/g_perf68.gd PERF68 PASS.
  2. fps/v70/aigren/aigren.gd _cluster: a freed or non-body target raised "global_position on Nil" (3,297x on the host, aigren ON in the stack) and aborted the throw. It now returns 0, so there is still no throw, just without the error.
     - tests/v70aigren rows TOKEN/STALE PASS. Its ERRORS row fails in the cloud only on the missing grenade_plasma.glb, which is a rig limit.
- Stack-only loads of missing glbs (Badger R10, Pelican wreck, frontier gun, grenade_plasma): cloud rig, models not in the cloud tree.

## Open (not fixed; PC LAN rehearsal row)
- **Host player-squad tracks:** on the stack the host's squad_v58 recorded 212 rows in the first ~4 min and then none. On bare it recorded for all 30 min (~19.5k rows).
  - Not aigren: a 7-min stack run with REACH_AIGREN_V70=off shows the same, soak30 stack_nogren.
  - A host-alone boot spawns no player squad in either tree, so this comes from the LAN/survival path.
  - Not diagnosed in time. It may only be the squad wiped early; it may also mean the host's Marines leave him.
  - PC row: in the LAN rehearsal, check the host still has his Marines after 5 and 15 min of endless survival, stack vs bare.

## Not in this soak
- Titan Beetle leg/static memory (R2H): the endless window had Beetles. The stack stayed flat at +3.7 MB/min after warm-up, against the R2H base +38 MB/min. That run had no sharecap, so the difference is not Beetle-specific.
- PC frame numbers.
