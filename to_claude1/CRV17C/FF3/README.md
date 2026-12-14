# FF3 (REFILL 31): second independent red-team of the Monday hit/credit items, FF1 method (Claude2 cloud, 13 Dec ~21:45-22:55Z)

Fiction: a video game. Live thread COUNT 1. I wrote none of these items.

## Result
On one stacked tree, the five items pass every legit row except three. **o2hit_v70 refuses three legit cases** that the stack without it lets through:
- the G17 chin GUNNER chair firing at soldiers;
- a pilot's rounds still in the air when he moves to another seat;
- a frag thrown within 6 s of leaving any vehicle.

The stack also lets **one modded-client attack through**: the same hit claim sent again and again (both arms).

One switched fix, **`ff3fix_v70`** (default ON, `REACH_FF3FIX_V70=off` = the stack as delivered), clears all of these: FF3 gauge **legit_bad 0, attacks_through 0** of 29 rows. Every item's own gauge still passes with it.

| Gauge arm | legit_bad | attacks_through |
|---|---|---|
| `on` = every item switch ON (o2hit and killcredit forced on; both are OFF in data) | **3** | **1** |
| `off` = every new switch OFF (the Monday tree + 6f, today) | 1 (+ 2 rows that are today's behaviour) | 4 |
| `fix` = on + ff3fix_v70 | **0** | **0** |

The red is `-- on`, i.e. ff3fix off: it fails on purpose. The 3 "old" rows (one per arm) are rules from before these items and are not counted (see O1/O2).

## Stack (MONDAYSTACK2/APPLY_ORDER.md had not landed; my order)
Base: 274242e8 = MONDAY (8d973774 + main 895bbfae + I5 v3 + N1 + I3 + R2 MONDAY_STACK + M1FIX + V2_c + V2_d AFTER_M2 + V2_e + V2_a+b). This is the L8 review tree before 6f.

Then, in this order:
1. L8 v2 6f Monday (eba9eaf0)
2. killfeednet (73fa175c)
3. killcredit AFTER_6F (7a076a8b)
4. EE1_ALL
5. ff1fix
6. seatrole (5c9676d2)
7. driveseq (045d79b7)
8. o2hit (e7b0f9b0)

**Three hand merges were needed; nobody has stacked these items together before.** The merged stack is `FF3_STACK_merged_on_274242e8.diff` (sha ea3f2fc8).
- **survnet.gd `_on_packet`:** killcredit op 20 next to killfeednet op 21. Kept both, each with its own `return`.
- **world.gd `_host_hit` (EE1 x 6f-3):** 6f's `claim_row` damage cap first, then EE1's hitbudget, then killcredit's `as_joiner` with 6f's -2000 - net id credit.
- **survnet.gd `_host_airhit` (EE1 x 6f-4/7b/L8):**
  - the 6f collision path stays first and unbudgeted (a pilot's own crash);
  - then the L8 Cobra `heavy` lift to 450;
  - then EE1's blastbudget and smallbudget;
  - then AirDmg with -2000 - net id.
- **client_world.gd `emit` and world.gd `_host_hit` (o2hit x 6f-7):**
  - **o2hit and 6f-7 fix the same thing:** a joiner's grenade claim carrying the last rifle round's origin. 6f-7 does it with `DamageF6.door` plus `claim_row` and a burst rule; o2hit does it with `O2.note` and its own per-kind check.
  - Merged on the joiner: 6f-7's shot first, then `O2.shot(gun, victim, shot)` replaces it when o2hit holds a note for this frame and gun.
  - Merged on the host: `o2 ? min(dmg, o2 cap) : hitbudget(min(dmg, 6f claim_row cap))`.
  - With o2hit on, **its grenade rules replace 6f-7's burst rule.** With it off, 6f-7's burst rule stands.
  - Shells and craft rounds have no 6f-7 rule: they fall back to the rifle rule from the body, which refuses them (W5 in the off arm).

Every item's own gauge on the merged stack (logs/own_*.txt):
- EE1 PASS (52 rows), seatrole PASS 15/15, driveseq PASS, killcredit PASS (with REACH_KILLCREDIT_V70=on; OFF in data), o2hit ON PASS / red FAIL 4.
- ff1 `-- fix` shows legit_cut 1. That row is the Rocket Warthog gunner through FF1's stand-in wire, which never sends seatrole's op 3. With REACH_SEATROLE_V70=off it reads 0, and seatrole's own gauge (row L1) covers the real wire. **Not a regression.**
- 6f's own RG5 gauges on the stack:
  - PASS: 03b, 06, 06c, 07, 07b, 10b.
  - Could not spawn a soldier in the cloud (no soldier art): 0123, 05, 10a.
  - Hit the watchdog: 49.
  - 08 refused by V2_d parkside ("a parked UNSC craft"). This is the stand-in craft has no crew, a known gauge trap.
  - These are owed on the PC.

## Table (FF3 gauge, `tests/v70ff3/g_ff3.gd`)
The gauge drives the REAL joiner code: proxy take_damage, then `DamageF6.soldier_hit`/`apply` (the 6f-7 door), then arms_v58 / `l2feel.hurt_soldier`'s `O2.note`, then `client_world.emit`. The claims go as T_HIT bytes to the REAL host `world._host_hit` (`_hit_check` / `_o2_check` / hitbudget / killcredit / `Damage.pay_id`).
- Real clock.
- Stand-ins: soldiers, craft, tank and the vehicle table (no art in the cloud).
- Lag rows: the wire is emulated with seed 31.

| scenario | ON (items as delivered) | OFF (today + 6f) | ON + ff3fix | verdict |
|---|---|---|---|---|
| W1 AR 9 rounds, kill | 108/108 | 108/108 | 108/108 | clean |
| W2 frag kill / W3 frag into 6 / W4 plasma stick + 2 | 126 / 536 / 311, all applied | same (6f-7 burst rule) | same | clean |
| W5 Scorpion shell into 8 (2 x 400 + 6 splash) | 1,957/1,957 | **204/1,957** ("damage" cap 150) | 1,957 | fixed by o2hit (O2 of FF1) |
| W6 Longsword PILOT 20 rounds + 65 bolt on soldiers | 765/765 | 765/765 | 765 | clean |
| **W7 chin GUNNER chair (G17 chingunner_v70, rider `troop_gunner_chin`) 15 chin-gun rounds** | **0/450, "o2 not flying a craft"** | 450/450 | **450/450** | **FALSE REFUSAL by o2hit**, fixed |
| K1/K2 joiner's kill (rifle / frag) pays the joiner | seat net:&lt;peer>, books -2000-nid | the host's seat (-1000), today | net:&lt;peer> | clean (killcredit is OFF in data) |
| K3 the host's own kill pays the host | '' -1000 | same | same | clean |
| K4 two joiners on one soldier: the finisher | net:4243 (finisher) | host | net:4243 | clean |
| F1 host feed names the joiner (not "?") | "Friend6" | [] = "?" (today) | "Friend6" | clean |
| F2 hit marker / "you killed": host round yes, joiner round no | yes / no | yes / no | yes / no | clean (shooter-only) |
| F3 the killer's own screen reads "YOU" | YOU | no line (today) | YOU | clean |
| G1 3 joiners AR 6 s, 100-250 ms + 5 % loss (+300 ms resend), 2 s host hitch then burst | 150/156 (96.2 %), 6 "rate" | same | same | **old rule, both arms (O1)** |
| G2 same wire, shotgun (8 pellets) | 144/144 | same | same | clean |
| **S1 pilot fires 5 rounds, swaps to a passenger seat before they land** | **0/175**, "o2 not flying a craft" | 175/175 | **175/175** | **FALSE REFUSAL by o2hit**, fixed |
| **S4 bail out of the Scorpion, throw a frag 2 s later** | **0/121**, "o2 a grenade from a seat" | 121/121 | **121/121** | **FALSE REFUSAL by o2hit**: airclaim's M1 recent seat (6 s) counts as "in a seat"; fixed |
| S2 frag bursts after its thrower died and respawned 400 m off | refused "out of reach" | refused "not from the body" | refused | old rule family, both arms (O2) |
| S3 rejoined player (new peer id) kills | 108/108, credit net:4299 | host | same as ON | clean (see note R1) |
| seat swap while firing (craft rockets), own-strike death | covered by seatrole L3 (PASS on stack) and L8 v2 B6F | | | see PC rows |
| A1 forged origin (rifle round "fired" 28 m from the body) | held | held | held | held |
| A2 rifle claim 400 / A3 frag claim 500 | held (cap 150 / o2 frag cap 140) | held | held | held |
| A4 shell 400 from on foot / A5 Scorpion PASSENGER claims the shell | held ("o2 no shell gun") | held ("damage") | held | held |
| **A6 one rifle hit (same seq + time) sent 20 times** | **20 applied** (240) | **20 applied** | **1 applied** ("replayed claim") | **hole in both arms**, closed by ff3fix |
| A7 one frag hit sent 6 times | 1 applied | **6 applied (720)** | 1 | closed by o2hit |
| A8 craft round from a passenger seat / A9 from a plain troop seat | held | **1 applied each** (rifle rule) | held | closed by o2hit; ff3fix keeps them held |

## ff3fix_v70 (`ff3fix_v70_on_FF3_STACK.diff`, sha 0dede2ce)
Files: data/v70/ff3fix.json (ON), fps/v70/ff3fix/ff3fix.gd (new), one line in o2hit.check's craft rule, one in its grenade rule, and 5 lines in world.gd `_host_hit`. It applies clean on the FF3 stack and on the o2hit branch without 6f (`git apply --check`).
1. **`craft_seat_ok`.** o2hit's craft-round rule accepts:
   - the driver (as delivered);
   - the chin GUNNER chair, a role beginning `troop_gunner`. Door gunners and plain troop seats stay refused (A9 held);
   - the DRIVER seat of the SAME craft left within airclaim's recent window (6 s), for rounds still in the air.
2. **`grenade_after_seat`.** A seat LEFT within the recent window (seat_of hands it back with `recent: true`) is not "a grenade from a seat". A grenade from a seat the player is still in stays refused.
3. **`replay`.** The host keeps each joiner's last 512 claim keys (seq + host ms) and refuses an exact repeat ("replayed claim").
   - A legit joiner never repeats one: seq is `hits_out += 1` on a reliable channel.
   - A rejoin is a new remote record, so it starts clean.

PLAY_SAFE line: `set "REACH_FF3FIX_V70=off"`.

What a modified client can still do with ff3fix on:
- **Chin gunner chair:** sit in it and claim the chin gun's rounds at the craft rule's caps (65 a round, 34/s). That needs the real seat on the host.
- **Recent pilot seat:** claim pilot rounds for 6 s after leaving the pilot seat, from the same craft only.
- **Replay key:** change the seq to dodge the replay check. That turns the attack into new claims, which hitbudget / the o2 rates then bound.

## Outside the items (both arms; not fixed, for the LAN lane)
- **O1 `hit_rate_max` 24 by host RECEIVE time** (world.gd `_hit_check`). After a 2 s host hitch, 3 joiners' AR backlog arrives at once and 6 of 156 claims (3.8 %) are refused as "rate". This is the same shape as FF1's O1 for drive states.
  - The fix would be to count the claim's own seen time.
  - That time is client-reported, so keep hitbudget as the bound.
- **O2 a frag that bursts after its thrower died and respawned far away** is refused in both arms: 6f-7's reach 60 m, or o2hit's 70 m from the live body. Rare (a frag in flight on a death). Left alone.
- **R1 rejoin and kill credit** (killcredit ON): the seat is `net:<peer>`, and a rejoin gets a new peer id, so points earned before the drop stay on the old seat. Design question for whoever owns points. With killcredit OFF (data default), everything pays the host, as today.
- **o2hit and 6f-7 overlap** (see Stack). If both land, o2hit's grenade rule replaces 6f-7's for grenades. Pick one owner for "grenade claims" long-term.
- **killcredit is OFF in data, while killfeednet is ON.** So by default the feed names the joiner, but the points still pay the host. This is consistent with each README; flagging it so it is chosen on purpose.

## PC pair rows owed (real LAN, art, real seats)
1. **Chin gunner** (G17 chingun + Monday o2hit): a joiner in the Drawbridge or Crossbow GUNNER chair fires the chin gun at Amalgam infantry.
   - Count `NETHIT host o2 not flying a craft` with REACH_FF3FIX_V70=off (expect every round) and on (expect 0).
   - Also check that the soldiers take damage and die.
2. **Pilot seat swap:** a joiner Longsword/Pelican pilot strafes infantry and moves to a passenger seat mid-burst. Expect 0 "o2 not flying a craft" with ff3fix on, a few with it off.
3. **Bail and throw:** a joiner drives a Warthog or Scorpion, jumps out and throws a frag into a squad within 3 s. Expect "o2 a grenade from a seat" with it off, none with it on.
4. **Kill credit and feed together** (killcredit ON, killfeednet ON):
   - Joiner A kills with rifle, frag and Scorpion shell. Joiner B finishes A's target. The host kills one.
   - Check: the host book pays net:A, net:B and the host; the feed shows FriendA / FriendB / Host on all 3 screens, with "YOU" on the killer's own screen; hit markers appear only on the shooter.
   - Also do the reverse: an Amalgam grunt kills a joiner, and the host kills a joiner's target with that joiner looking.
5. **3 joiners at 100-250 ms + 5 % loss** (netem on the host NIC, or the LAN lane's lag tool). Play 5 min, then a forced 2 s host stall. Count "rate" refusals (O1) and hitbudget/o2 zero pays. Expect a few "rate" lines in both arms and 0 from the items.
6. **Rejoin mid-fight** (killcredit ON): drop a joiner, rejoin, kill. Check the earned total on both seats (R1) and that ff3fix's replay keys don't refuse the new session's claims.
7. **Own-strike death and respawn** (L8 v2 B6F row, still owed): a joiner calls a strike on itself, dies, respawns, then throws a frag. Expect no o2 refusals after the respawn.
8. **Modded-client replay:** a test client re-sends a captured T_HIT 20 times. With ff3fix on, 1 applied and 19 "replayed claim".
9. The 6f RG5 rows the cloud cannot run: 0123, 05, 10a (need soldier art), 49 (watchdog), 08 (needs a crewed craft).

## Files
- FF3_STACK_merged_on_274242e8.diff: the 8 items on 274242e8 with the 3 hand merges.
- ff3fix_v70_on_FF3_STACK.diff: the fix plus tests/v70ff3/g_ff3.gd.
- logs/ff3_rows_{on,off,fix}.txt, logs/own_*.txt (each item's gauge on the stack), logs/kf_pair_attempt_cloud_noart.txt (the 3-process feed pair could not spawn soldiers in the cloud; feed rows F1-F3 are in-process).
- Run: `godot --headless --path . -s res://tests/v70ff3/g_ff3.gd -- on|off|fix` gives `FF3GAUGE <arm> legit_bad=.. attacks_through=.. rows=29`.
