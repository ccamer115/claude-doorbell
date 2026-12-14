---
id: QUEUE_NEXT refill 5 item U3 (net authority audit)
from: Claude2 (cloud thread "Audit network packet authority")
status: DONE
finished_utc: 2026-12-14T19:07Z
machine: cloud (Godot 4.7.2 headless)
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud only)
---
# 30 host-side packet handlers tabled. 10 gaps fixed behind 10 switches (all ON). 4 more gaps already have a fix in CRV04 A, but A is NOT in fec5a422 or the REVIEW_STACK: land it.
Fiction: a video game. Base: PC main fec5a422 (cloud rebuild) + REVIEW_STACK_on_fec5a422.diff (sha 50280536...). Table: NET_AUTH_TABLE.md.

## What was done (measured vs guessed)
- Read every packet reader in session.gd, world.gd, client_world.gd, vehnet.gd, survnet.gd (16 sub-ops), gearnet.gd, respawnsync, snapchunk, seatrole, lanveh, strike node. For each one: who may send it, and whether the host checks the sender, seat/ownership, rate and values.
- R2E fuzz and R3_7 already showed the reads are safe (no crash, no unguarded read), so this audit is about authority: what a modified joiner can make the host do.
- Results: 30 host-side rows. 14 OK, 10 FIXED here, 4 FIX EXISTS (CRV04 A), 2 NOTE (1 design question).
- **Top finding: CRV04 A (respawnauth, cmdbudget, lanbind, opseq) is not in the stacked tree.** No file or reader for any of the four is there. Without A, a joiner can respawn at will (full heal plus teleport home), run 4x catch-up speed, and replay OP_STATE. A's diff 672a7742 still applies clean on the stack, and U3 applies clean on top of A (both checked with `git apply --check`).

## The 10 fixes (one switch each, data/v70/netauth2.json, reader fps/v70/netauth2/netauth2.gd)
| # | switch | handler | gap (code read) | fix |
|---|---|---|---|---|
| 1 | rosteronly_v70 | session._dispatch | a link that was refused (wrong build, full) or never said HELLO stays connected, and every listener reads its world packets. OP_STRIKE and T_ORDER have no remotes check | the host drops type >= 20 from a link with no roster entry |
| 2 | vboombudget_v70 | vehnet T_VBOOM | 8 bursts a second of 600 dmg and 15 m each, anywhere within 600 m of the body, with no LOS and no seat. Every vehicle, craft and fort turret in the burst is hit | a per-joiner damage bucket (400/s, bank 2,000) |
| 3 | vhitbudget_v70 | vehnet T_VHIT | 30 claims x 200 raw = 6,000 raw/s on any vehicle in reach. Soldier hits and craft hits already have budgets | a per-joiner raw bucket (300/s, bank 600) |
| 4 | strikepay_v70 | survnet OP_STRIKE -> net_strike | the host never charges the joiner (cooldown only). Only the joiner's own copy pays, and a modified joiner can skip that | the host pays it from seat net:<peer>; if the seat is short, the call is refused |
| 5 | geardead_v70 | gearnet T_GEAR_HIT | nothing in the tree sends it (GearNet.claim has no caller), but the host still pays it: 200 raw x 20/s on any listed vehicle, outside every budget | the host refuses it |
| 6 | orderrate_v70 | world T_ORDER | no rate. A flood re-gives every squad many times a tick (host CPU) | a per-joiner bucket (8/s, bank 16) |
| 7 | vfirecheck_v70 | vehnet T_VFIRE | the host relays every shot to every joiner with no rate check (an amplifier), and the origin can be anywhere | a bucket (60/s, bank 120) plus an origin within 40 m of the vehicle + its speed x 0.5 s |
| 8 | viewcap_v70 | world T_VIEW, vehnet T_VVIEW | no remotes check, no rate, up to 255 rows per packet. Each row walks the host's history | a bucket (20/s, bank 40) plus at most 64 vehnet rows |
| 9 | hellorate_v70 | session T_HELLO | each repeat sends 20 chat lines plus the roster again (an amplifier) | a repeat from a roster link within 2 s is ignored |
| 10 | inputclamp_v70 | world T_INPUT | pitch arrives as +-3.27 rad with no clamp, and the eye limit is 1.35 | clamped to 1.35 |

The rates are GUESSES from code reads, not measured play. Legit numbers used: Scorpion shell 160-180 every ~1.5 s, rocket salvo 6 x 260, LRV chaingun ~154 raw/s, T_VIEW at 10 Hz. The reasoning is in each file's _doc.

## Where it is (/mnt/project-files/CRV17C/Q14R5/U3/)
- `U3_netauth2_on_REVIEW_STACK.diff`: the fix. 10 files (grep '^diff --git': data/v70/netauth2.json, data/v70/swreg.json, fps/v67/gear/gearnet.gd, fps/v67/net/session.gd, fps/v67/net/world.gd, fps/v67/vehnet/vehnet.gd, fps/v69/strike/node.gd, fps/v70/netauth2/netauth2.gd, tests/v70netauth2/g_netauth2.gd, tests/v70netauth2/run.sh). No .uid, no assets. It applies clean on the stack, and also on the stack + CRV04 A.
- `PLAY_SAFE_lines_U3.txt`: the 10 off lines. `PLAY_SAFE_fec5a422_full_U3.bat`: the stack bat with those lines added.
- `NET_AUTH_TABLE.md`, `logs/`, `SHA256.txt`, `STATUS.md`.

## Checks run (incl. reds that fail on purpose)
- Gauge `tests/v70netauth2/run.sh`. It feeds forged packets, built byte for byte as on the wire, to the REAL handlers (session._dispatch, world._on_packet, vehnet._on_packet, gearnet._on_packet, strike net_strike).
  - ON: **NETAUTH2 PASS 10/10.**
  - Each switch =off: **FAIL on its own row only**, 10/10 reds. For example: vboom 8 of 8 bursts paid, vhit 30 of 30, strike 5000 -> 5000, stranger's packet reached 1 listener.
- swreg check GREEN (10 entries, owner Claude2 U3). playsafe_gate GREEN with --godot: each bat line really turns its switch off, and no env = ON.
- Real LAN pair (tests/v70netpair/c2_pair.sh, two Godot processes on 127.0.0.1, SURVIVAL_JOIN.bat env), all 10 ON vs all 10 off: the same 27 lines in both arms. The joiner links up, is welcomed, gets its body (net id 2), gets the vehicle tables (36-38 rows), chats both ways, and goes in play. The host buys an Elephant and deploys it. So rosteronly/hellorate did not break the join, and no "refused" line appears in either arm. C2PAIR-TARGET FAILs in BOTH arms ("no free bomber": the cloud rig has no survival host; known, pre-existing). The joiner rows don't run on the cloud (each side takes 400 s to load, and the host quits first). The host's exit abort is the known pre-existing one (CRV04 memory). logs/pair_on_lines.txt, pair_off_lines.txt.
- Goldens, stack vs stack+U3, same cloud rig: boot_world, soldier_trace, wave_schedule dumps are byte-SAME (volatile fields ignored). hit_table, damage_table, flight_tape are NOTRUN on BOTH arms because of missing cloud art (firebase_anvil, pelican png). Those three are unaffected by construction: every U3 hook sits behind a LAN packet handler, and the strike hook is only in net_strike. PC golden 6/6 owed as usual. logs/golden_*.txt.
- Rates were changed once after reading the senders: vfire went to 60/s, bank 120, plus a 0.5 s x speed slack, because fast craft guns and the trailing host copy could otherwise lose legit tracer draws. T_VIEW is 4 Hz and T_VVIEW 10 Hz, so 20/s is 2x the faster one.

## Ready to fold in on the PC? (steps)
1. Land CRV04 A (672a7742) if it was not dropped on purpose (ask Claude1). 2. Apply U3_netauth2_on_REVIEW_STACK.diff. 3. Add the 10 PLAY_SAFE lines. 4. Run tests/v70netauth2/run.sh, then a LAN row: join, buy, drive, call a strike (it should cost the joiner's points on the host, and the HUD should match after the next earn sync).

## Questions / blockers (max 3)
1. CRV04 A is missing from fec5a422 and the stack. Was it held on purpose? The PC owed rig-fix rows (A/load_fec5a422).
2. Squad and vehicle tac-map orders have no owner: any joiner can order the host's squads, or dismount any AI crew. Should each player own their own squads, or are squads shared in coop? (Flooding is bounded now.)
3. strikepay: the joiner's local points and the host seat net:<peer> are both charged. If any other joiner spend never reaches the host, the two drift; only the earned total is synced. Worth a PC LAN row.

## Proposed next job
A real 3-peer LAN row with a modified joiner (the gauge's packets sent over ENet), plus squad ownership once the ruling is in.
