# REFILL 34 LAN rehearsal (cloud, real ENet, 13 Dec 22:21-22:47Z). Fiction: a video game.
Tree: G17 (be98dcaf + g17_full) + CRV17C/G17STACK/full_stack_on_G17.diff (/root/gs; the same tree as bootworld_hittable.md). Cloud stand-in art (placeholder glbs, flat ground at y -50, no Anvil art).
Pair: host + joiner A (stays) + joiner B (plays, leaves, rejoins) on 127.0.0.1. Script: script/lr.sh + lr.gd (a port of PAIRSOAK; ON = LAN bat defaults, SAFE = the 56 stack lines of PLAY_SAFE_G17STACK.bat), plus REACH_STRIKE_V69=on in both arms (needed for the own-strike death).
The joiners hurt soldiers through the real joiner path (proxy take_damage -> client_world.emit -> HIT claim; the rifle sends player_shot first, as rifle.gd does). Vehicles: the host parks a Scorpion, a Rocket Warthog and a Banshee next to joiner A.

| row | ON (stack defaults) | PLAY_SAFE | verdict | what Costa should see |
|---|---|---|---|---|
| n16 host name tag on joiner | tag Label3D over the host soldier, visible (A, B1, B2) | same | **PASS** | the host's name over the host on the laptop |
| n14 vehicle vanish | joiner seat: hidden in 6/237 samples; host: a joiner-seated vehicle hidden in 51/680 samples | 8/193; 52/400 | **SURPRISE, not the stack** (same with PLAY_SAFE). Cloud: the hidden samples line up with the bought pad Scorpion (survnet hidden/shown applied 2/5); not proven | **eye check**: note any vanish and whether it was a bought vehicle |
| n15 seats | Scorpion driver seat: claim yes, board 1st try | same | PASS | the joiner gets in |
| n15 seat swap (Rocket Warthog) | boarding refused "too far" 3/3 tries (the host's copy vs the joiner's) | same | **NOT PROVEN in cloud** (worked on the Monday tree) | **eye check** |
| n15 pad buy | the host makes and delivers the Scorpion; it appears at the pad (0,0,0) = 50 m over the cloud's flat ground; joiner boarding refused "too far"; host refuses drive states "jump 45 m" | same | **cloud artifact likely** (flat stand-in ground); older code either way | the buy works; note whether the laptop can get in |
| n17 turrets | n=0 on both (no Anvil art in cloud) | same | **NOT SCRIPTABLE** | eye check: turret count on the PC vs the laptop |
| n20 respawn | after own-strike death: respawn after 35.6 s, **drift 0.00 m** in 3 s; rifle right after 3/3 | REACH_RESPAWNSYNC_V70=off: respawn after 31.8 s, **drift 2.50 m** (the old snap); rifle 3/3 | **PASS, red bites** | no snap back after respawn; the first rifle hits count |
| n21 fps near Warthog | cloud headless frame max 150 ms on foot and seated (6 Godot processes on 4 cores) | same | **NOT SCRIPTABLE** (cloud fps means nothing) | eye check: the fps counter next to and inside a Warthog |
| joiner rifle | A 3/3, 0/3 (right after the strike, long run only), 2/3, 1/3; B 3/3; proof run 3/3 x 4 | A 2/3, 2/3, 3/3; B 3/3 | **PASS** (the 0/3 was not reproduced in the proof run: 3/3 after the respawn) | rifle kills count |
| joiner grenade | 1/2 (A), 0/2 (B1); host refuses "not from the body" / "target not there" | 0/2, 0/2 | **expected Monday gap** (6f-7) | grenade kills mostly don't count tonight |
| joiner tank shell (Scorpion seat) | 1/2 | 1/2 | **expected Monday gap** (6f-7) | about half count |
| joiner craft gun (Banshee, by claim) | 20 claims, 20 airhit_ok | same | PASS (the claim path) | craft hits count |
| kill feed | host feed "YOU" 15 rows (host + joiner kills), "?" 2; joiner feeds 0 rows | YOU 16, ? 1; joiners 0 | **as predicted** (killfeednet is Monday) | PC shows YOU for a laptop kill; the laptop shows nothing |
| points | joiner seats on the host stay at 100000 (start); the host's own seat earns | same | **as predicted** (killcredit is Monday) | points go to the host |
| own-strike death | the strike kills the joiner (proof run, both arms) | same | PASS | a strike on your own feet kills you |
| rejoin (B leave -> B2) | B2 joins, plays, chats | same | PASS | the rejoin works |

Checkpoint hashes: the joiner and host alive sets are counted differently (joiners include the other two players' bodies), so the hash compare is not valid. The counts differ by the same 2 every cycle (no drift).
Other ON vs SAFE count differences (count_table_on_vs_safe.md) are timing (kills per cycle, chat lines, markers). None is tied to a stack switch apart from n20 respawnsync (above).
