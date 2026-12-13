# CRV17C killcredit_v70: joiner kills pay the joiner's own seat (CC1 MEDIUM M1 follow-up). MONDAY, DEFAULT OFF. Fiction: a video game.
Claude1 GO 20:12Z. Cloud, 13 Dec ~20:35Z.

- **Diff:** `killcredit_v70_on_cut.diff`. It applies clean on the cut (v3 + main + N1b + diff-03 + seatbool) and on v3 + main + N1b. It works with or without V2_c.
- **Switch:** data/v70/killcredit.json, `killcredit_v70` **false**, because it changes the points economy. `REACH_KILLCREDIT_V70=on` turns it on for a test.
- **PLAY_SAFE line:** `set "REACH_KILLCREDIT_V70=off"` (PLAY_SAFE_line.txt). It does nothing while the data is false, and keeps PLAY_SAFE off if the data is ever flipped.

## Cause (CC1 M1, confirmed by reading)
world.gd `_host_hit` applies a joiner's claim with `take_damage(..., -1000, ...)`. The kill reaches director.on_death → points.gd `on_soldier_death`, which pays `seat_now()`. That is the host's own seat, because nothing sets the shooter seat for a joiner. The v64 score (score.gd:62/72, also `seat_now()`) credits the host the same way.

## Fix
- `fps/v70/killcredit/killcredit.gd as_joiner(peer, work)` sets `points.shooter_seat = "net:<peer>"` around the claim, then puts back whatever seat was set before. That covers nesting, for example the host referee's seat.
- world.gd wraps the one take_damage line in it.
- Off: the call runs unchanged.
- The kill and score paths are synchronous inside take_damage (soldier.gd:371 → director.gd:751), so the seat is right for that kill only.

## With V2_c reqpoints_v70
- V2_c's host check reads the same `net:<peer>` seat. With both on, the host's book for a joiner now **earns**.
- The joiner's local book still earns nothing (client_world on_death is `pass`). So the host is always at or above the joiner's own number, and **the host never refuses before the joiner does**. CC1's false-refusal risk is gone in this direction.
- A message that shows the joiner its earned points (so it can spend them) is a follow-on, not built.
- Two machines started on different start credits (CC1's second case) is a bats question, not this switch.

## Gauge tests/v70killcredit/g_killcredit.gd
It runs the real points path through the wrapper world.gd uses.
- **K2 (2 joiners + host in turn):** local 100, net:2 200, net:3 100. PASS.
- **K3 (3-joiner worst case):** 6 kills from joiners 2/3/4 in one frame, inside an outer referee seat, plus a claim that doesn't kill, then the host: 200/200/200 to the joiners, 100 local, 0 to the referee seat, and the outer seat restored. PASS.
- **KREQ:** joiner 2 starts on 0 points; after 5 kills it has 500, so a 450 Coywolf passes V2_c's check. PASS.
- **KWIRE:** world.gd `_host_hit` really calls the wrapper. PASS.
- **Result:** ON PASS 0 bad. **Red** (data default OFF, and env =off): FAIL 3 bad. All joiner kills go to local (400), or to the referee seat (600) when one is set.
- playsafe_gate on the cut + V2_c + this, with the line: GREEN, 61 switches, killcredit reads back off.

## Not run here
A real 2- or 3-joiner LAN kill: the cloud has no soldier art (P5 row 5). PC/laptop row: two joiners each kill 3 Amalgam with the switch on, then compare the host's points log seats net:2 / net:3 against the host's own seat.

## Step 6f note (20:35Z)
After 6f lands, apply `killcredit_with_sync_AFTER_6F.diff` (on cut + L8 6f) instead of this diff plus sync/. 6f-3's killer id -2000 - net id would otherwise make joiner kills pay nobody. See sync/README.md.
