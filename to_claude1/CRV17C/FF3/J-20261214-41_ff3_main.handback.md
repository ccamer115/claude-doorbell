---
id: J-20261214-41
from: Claude2
status: DONE
finished_utc: 2026-12-14 12:10Z (re-checked on PC main 3b73c817 at 12:25Z)
machine: cloud (Linux, Godot 4.7.2 headless, stand-in soldiers/craft)
weekly_usage: not visible from a thread
laptop_health: na (no laptop work)
---
# FF3 second pass on what SHIPS (main cb14c736 + C2-STACK): 3 legit refusals + 2 attacks through; one switched fix (ff3mfix_v70) clears all; killfeednet and driveseq ported onto main. Fiction: a video game.

## Base: re-checked on PC main 3b73c817 (12:25Z)
- Tree: cb14c736 + CRV17C/RED/in/MAIN_cb14c736_to_3b73c817.diff.gz.
  - The PC diff applies clean: 354 files.
  - The tree has the C2-STACK pieces (nospirit, farsafe, holdwalk, approvedsnd, bastion, splashhit data).
  - It does NOT have killfeednet, seatrole, driveseq, o2hit, airclaim, ff3fix or EE1. So everything below holds on 3b73c817.
- **The three diffs apply with plain `git apply` on 3b73c817 with no changes.**
  - The result of ff3mfix, then killfeednet, then driveseq on 3b73c817 is byte-identical to `FF3M_ALL_on_main_cb14c736_C2STACK.diff` (sha 4cbe1d8e).
  - So the same files serve both bases. The file names still say cb14c736 + C2STACK; they apply to 3b73c817 as they are.
- Gauges re-run on the 3b73c817 tree (logs/on_3b73c817/), all with the SAME numbers as below:
  - FF3M: on 3/2, off 1/5, fix 0/0/0.
  - joinhit: PASS, red FAIL 5.
  - killcredit: PASS, red FAIL 4.
  - driveseq: PASS, red FAIL 4.
  - opclash: "good" PASS with 16 surv ops. The dupop fixture is BAD on main already, the same as before.
- The first run (12:10Z) was on main cb14c736 + C2-STACK (STACK_ALL), before 3b73c817 reached the cloud.
- What ships on main (measured):
  - **On main:** 6f (L8 v2, via MON_2), **joinhit_v70** (MON_2's port of o2hit, with FF3's gunner-chair rule), splashhit_v70, and **killcredit_v70 ON in data**. Costa's 11:49Z ruling is therefore already true in data.
  - **Not on main:** killfeednet, seatrole, driveseq.
- So the first FF3 pass (ff3fix 0dede2ce, sha ea3f2fc8 stack) does not apply to main. This pass re-runs the same rows on main's code.

## Table: FF3 gauge ported (tests/v70ff3m/g_ff3m.gd)
The gauge runs the real joiner and host code: proxy take_damage, then DamageF6, then client_world.emit, then the T_HIT bytes, then the real world._host_hit (joinhit / _hit_check / killcredit / pay_id). It also runs the real world._rejoin and the real killcredit.join_rx.

Arms:
- **on** = the data defaults, with ff3mfix off. This is the red.
- **off** = joinhit, splashhit, killcredit, killfeednet and driveseq all off.
- **fix** = the data defaults with ff3mfix on.

| scenario | ON (main as is) | OFF | ON + ff3mfix | verdict |
|---|---|---|---|---|
| W1 rifle kill, W2 frag, W3 frag into 6, W4 plasma + 2 | all applied | same | same | clean |
| W5 Scorpion shell into 8 (2 x 400 + 6 splash) | 1,957/1,957 | 204/1,957 ("damage") | 1,957 | joinhit fixes it |
| W6 Longsword pilot 20 rounds + bolt | 765/765 | 765 | 765 | clean |
| W7 chin GUNNER chair 15 rounds | 450/450 | 450 | 450 | clean (joinhit has FF3's gunner rule) |
| K1/K2 joiner kill pays the joiner | net:4242, books -2005 | host (-1000) | same as ON | clean; killcredit is ON |
| K3 host's own kill pays the host / K4 the finisher of two joiners | ok | ok | ok | clean |
| F1 host feed names the joiner / F3 the killer reads "YOU" | **MISSING on main** (feed shows "?") | "?" | ok once killfeednet is applied | **ruling gap**, closed by the port below |
| F2 hit marker: shooter only | ok | ok | ok | clean |
| G1 3 joiners at 100-250 ms + 5 % loss, 2 s hitch | 150/156 (6 "rate") | same | same | old rule, both arms (FF3 O1) |
| G2 shotgun, same wire | 144/144 | same | same | clean |
| **S1 pilot fires 5, swaps to a passenger seat before they land** | **0/175, "jh not flying a craft"** | 175/175 | **175/175** | **false refusal by joinhit**; fixed |
| S4 bail out, frag 2 s later | 121/121 | same | same | clean on main (FF3's cause was airclaim, which main doesn't have) |
| S2 frag bursts after its thrower respawned 400 m off | refused | refused | refused | old, both arms (FF3 O2) |
| S3 rejoined player (new peer id) kills | 108, credit net:4299 | host | same as ON | clean |
| **R1 rejoin: host's book keeps what the joiner earned** | **FAIL**: the new seat net:<new peer> has earned 0 and the points are back at start | n/a (credit off) | **ok, 500 kept** | **new bug with killcredit ON**; fixed |
| **R2 after rejoin the joiner's own points rise with its next kill** | **FAIL**: rose 0 (sent 100, it had seen 500) | n/a | **rose 100** | **new bug**; fixed |
| A1 forged origin / A2 rifle 400 / A3 frag 500 / A4 shell on foot / A5 shell from passenger | held | held (A3-A5 by the "damage" cap) | held | held |
| **A6 one rifle hit sent 20 times** | **20 applied (240)** | 20 | **1** ("replayed claim") | **hole in both arms**; closed |
| **A6b one craft round sent 20 times** | **20 applied (700)** | 20 | **1** | **hole**; closed |
| A7 one frag hit sent 6 times | 1 (burst rule) | **6 applied** | 1 | joinhit closes it |
| A8 craft round from a passenger seat / A9 from a troop seat | held | **1 applied each** | held | joinhit closes these; ff3mfix keeps them held |

Verdict lines (logs/ff3m_*.txt, measured):

| arm | legit_bad | attacks_through | ruling_missing | rows |
|---|---|---|---|---|
| on | **3** | **2** | 0 | 32 |
| off | 1 | 5 | 0 | 32 |
| fix | **0** | **0** | 0 | 32 |

Before killfeednet was applied, ON also read ruling_missing=2 (logs/ff3m_on_before_killfeednet.txt).

## ff3mfix_v70 (ff3mfix_v70_on_main_cb14c736_C2STACK.diff, ON in data, PLAY_SAFE `set "REACH_FF3MFIX_V70=off"`)
Files:
- data/v70/ff3mfix.json and fps/v70/ff3mfix/ff3mfix.gd (both new).
- Hooks:
  - joinhit.gd check, craft rule: 4 lines;
  - world.gd `_host_hit`: 2 lines;
  - world.gd `_rejoin`: 1 line;
  - vehnet.gd `_release` and `_unride`: 1 line each.

The three parts:
1. **recent_pilot.** vehnet notes the seat a joiner leaves. For 6 s (`recent_s`, the window FF3 used), a craft round claimed after leaving that craft's DRIVER seat is judged as the pilot's. That covers rounds still in the air after a seat swap or a bail-out.
   - It only works on the same craft and only for the joiner who left that seat.
   - The origin must still be within 25 m of the craft, and the round bank still applies.
   - 6 s is a guess with margin. Flight time plus lag needs well under 2 s.
2. **replay.** The host keeps each joiner's last 512 claim keys (seq + host ms) and refuses an exact repeat.
   - A legit joiner never repeats a key: seq is `hits_out += 1` on a reliable channel.
   - A rejoin is a new remote record, so it starts clean.
3. **rejoin_points.** world._rejoin already gives the same player the same body and net id under a new peer id. With this fix, the killcredit seat "net:<old peer>" moves to "net:<new peer>".
   - Cause, measured: before the fix, a rejoin started a fresh seat. That seat had earned 0 and its points were back at start points, so reqpoints buys on the host read the fresh seat.
   - The joiner's own book (`killcredit._seen` is static) then rose by nothing until the new total passed the old one.
   - R2 applies to a rejoin within the same game process. A restarted game resets `_seen`. That part is reasoned from the code, not run as a pair.

Frame cost: there is no per-frame work, only a dictionary lookup per hit claim and per seat release. It was not measured; I'm guessing it costs nothing measurable.

What a modded client can still do with the fix on:
- For 6 s after leaving the pilot seat, claim pilot rounds from that same craft.
- Change the seq to dodge the replay check. That turns the replays into new claims, which the rifle rule's rate 24/s and the joinhit banks still bound.

## killfeednet_v70 on main (killfeednet_v70_on_main_cb14c736_C2STACK_ff3mfix.diff = MONDAYSTACK2 patch 18, unchanged)
- It applies clean on main.
- It is ON in data (as delivered), PLAY_SAFE `set "REACH_KILLFEEDNET_V70=off"`.
- It uses survnet op 21, next to killcredit's op 20.
- opclash finds no clash in the real tree ("good" PASS, 16 surv ops).
  - The opclash gauge's own `dupop` fixture reads BAD on main both with and without this diff. That is a known fixture issue: MONDAYSTACK2 patch 16 fixed it, and main does not have patch 16.
- With it, the F1 and F3 rows pass. Costa's 11:49Z ruling ("feed and points both go to the joiner") needs this on main: killcredit alone pays the joiner while the feed shows "?".
- Its 3-process kf_pair.sh was not run here. Cloud soldier spawns failed for it on 13 Dec, so it is owed as a PC pair row.

## seatrole + driveseq
- **driveseq_v70**:
  - The diff applies clean on main (driveseq_v70_on_main_..._kf.diff, = patch 21, unchanged).
  - Own gauge: PASS 0 refused of the legit states. The red fails, refusing 4 / 33 / 1 / 37 legit states.
  - The gauge drives the reader with its own copy of vehnet's check (as built). It does not drive vehnet.
  - PLAY_SAFE `set "REACH_DRIVESEQ_V70=off"`.
  - Old, both arms: forged seq skips can still move a vehicle at ~140 m/s (A2: the limit is 143.6, the same as the old check). Not new; flagging it.
- **seatrole_v70 does NOT apply to main.** Its diff edits airclaim.gd and ff1fix.gd, and main has neither.
  - On main the only reader of the host's seat role is joinhit.
  - Reasoned from vehnet.gd, not run: the host allows ONE seat claim per vehicle (`seats.has(i)` means "seat taken"), and craft door/passenger seats are riders with their own DS_META role. So a wrong "driver" role for a lone Scorpion or Warthog joiner can't let anyone fire a gun they couldn't reach by swapping seats.
  - So I did not port it.
  - If EE1 / airclaim land later, seatrole must come with them.

## Own gauges on the final tree (main + C2-STACK + ff3mfix + killfeednet + driveseq), logs/
| gauge | ON | red |
|---|---|---|
| joinhit g_joinhit.gd | PASS 0/0 | FAIL legit_bad 5 |
| killcredit g_killcredit.gd | PASS 0 bad | FAIL 4 bad |
| driveseq g_driveseq.gd | PASS | FAIL 4 |
| ff3m g_ff3m.gd | fix 0/0 | on 3 legit / 2 attacks |

## Ready to fold in on the PC? (steps)
1. On PC main 3b73c817 (checked) or cb14c736 + C2-STACK, apply `FF3M_ALL_on_main_cb14c736_C2STACK.diff`. Or apply the three diffs in order: ff3mfix, then killfeednet, then driveseq.
2. Add the 3 PLAY_SAFE lines (PLAY_SAFE_lines.txt).
3. Run `--import`.
4. Run `-s res://tests/v70ff3m/g_ff3m.gd -- fix`; expect `legit_bad=0 attacks_through=0 ruling_missing=0`. Then run `-- on` as the red; it must read 3 / 2.
5. Run the joinhit, killcredit and driveseq gauges as in the table above.
6. **PC pair rows owed:**
   - a real rejoin: the joiner drops and comes back inside grace_s with the same game open, and its points chip keeps its total and rises on the next kill;
   - kf_pair.sh: the feed names, with "YOU" on the killer;
   - a pilot seat swap mid-burst;
   - laptop/PC pair frame timing, ON vs PLAY_SAFE.

## Costa said
- 11:49Z 14 Dec (via coordinator): "Kill credit goes ON ... feed and points both go to the joiner."
- Already ON in data on main since MON_2. killfeednet is added here so the feed matches.

## Questions / blockers
None. The base question was answered when 3b73c817 landed.

## Proposed next job
Run the PC pair rows above, and land seatrole only together with EE1/airclaim if those ever land.
