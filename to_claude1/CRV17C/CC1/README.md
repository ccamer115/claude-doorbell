# CC1: skeptic review of the Monday net/guard stack (M1 excluded, it was written in this thread)

Reviewed: V2_a inputbudget, V2_b respawnproof, V2_c reqpoints, V2_d parkside, V2_e chatrole, K6 savefallback, M2 salvoclaim, M4 respawnhold.
Tree: cde18d0c (main 895bbfae + v3 + N1 + M8) + I3 + MONDAY_STACK.diff (R2) + V2_c, V2_d AFTER_M2, V2_e, V2_a+b combined (git apply -3, 0 conflicts).
Line numbers below are in that tree.

## Result in one line
No crash, null path or switch leak found. **2 HIGH**: V2_a drops a legit joiner's inputs whenever the host runs under 60 physics ticks a second, and V2_b refuses real deaths the host never sees. 1 MEDIUM, 6 LOW. Fixes for V2_a and part of V2_b are written and tested (diffs here, NOT applied to the stack).

## Proof gauge: tests/v70cc1/cc1_legit.gd (44 rows, real readers, headless)
At least 3 legit-player rows per switch, plus an attack row per guard. Run: `godot --headless --path . -s res://tests/v70cc1/cc1_legit.gd`.
| run | legit rows refused (FINDING) | attack rows let through |
|---|---|---|
| stack as is (legit_STACK_on.log) | 8: A3 A4 A5 B5 B6 B7 B8 S5 | 0 |
| + V2_a fix (legit_FIX_V2a_on.log) | 5: B5 B6 B7 B8 S5 | 0 |
| + V2_b fix only (legit_FIX_V2b_on.log) | 6: A3 A4 A5 B5 B6 S5 | 0 |
| red, all 8 env =off (legit_RED_all_off.log) | 6 (M2 off: S1-S5 refused = the E2 bug M2 fixes; K6 off: K3 no fallback) | 5 of 5 (every guard gone) |
What is measured: the rows call the real allow/spent, note_tick/refuse_why, counts + Ledger, parkside.why, chatrole.refuse, salvoclaim per_craft/per_joiner, skip_reconcile, SaveFile + savefallback.path. What is mirrored: the world.gd host-tick queue loop (12-input cut, cap 4) and survnet _rate / _airhit_rate_why (copied line for line). Not run: a real LAN pair (the cloud has no soldier art).

## HIGH
**H1. V2_a inputbudget: a host below 60 physics ticks/s drops a legit joiner's inputs.** world.gd:573-588, inputbudget.gd allow().
Credit is 1 per HOST tick. stepcap_v67 (data/v66/preload.json:13, ON) caps physics at 2 steps a frame, so any host frame over 33 ms loses ticks while the joiner still sends 60 inputs/s.
- host at 25 fps (50 ticks/s): 134 inputs dropped in 15 s, backlog pinned at 11 (183 ms behind). At 45 ticks/s: 208 dropped. OFF: 0 and 0.
- one 300 ms lag spike: the backlog of 6 never drains (+100 ms for the rest of the match). OFF drains to 0.
- The joiner rubber-bands and walks slower than its own screen. The laptop host in a desert fight is exactly this case.
Fix (CC1_V2a_inputbudget_walltime_fix.diff, tested): credit by wall time (elapsed ms x physics ticks/s), bank 12 (= the queue cut). A1-A5 then pass, and the 4-a-tick cheat is still held to 61 inputs/s (legit 60). A3's 7 dropped inputs are the old 12-input cut, the same with the switch off.

**H2. V2_b respawnproof: a death only the joiner's game sees, at full host hp, is refused, and the snap-back B2 fixed comes back.** respawnproof.gd refuse_why; respawnsync.gd:148.
The respawnproof header says "none known today". Two were found in code:
- Dragonfly bomb (survival): the joiner takes it locally (survnet.gd:660-666, from OP_BOMB). The host's surv.gd:833-837 hurts only its own player and soldiers, never a joiner's copy.
- The joiner's OWN orbital strike (strike/node.gd:575-584, game.player local).
- respawnsync's own header also lists Titan Beetle splash (code read only, not traced).
In each case the T_RESPAWN is refused, M4 holds the joiner at the base for 3 s, and then it snaps back to the death spot at full hp.
Fix idea (not written): the host marks a blast near each joiner copy where it detonates the bomb or strike (a `note_blast(w, at, R)` beside note_hit, called from surv.gd's bomb and the strike's detonation on the host). That keeps the 233 m free-teleport attack refused.

## MEDIUM
**M1. V2_c reqpoints holds only because nobody earns.** req.gd:464/488.
The joiner's book never earns: client_world.gd:108 `on_death` is `pass`. The host's `net:<peer>` seat never earns either. A joiner's kill claim is applied with killer -1000 (world.gd:1400), so points.gd `seat_now()` pays the HOST's own seat. Pre-existing: joiner kills pay the host.
Today both books start equal and only fall, so the host never refuses first. Gauge rows C1-C4 pass: 4 buys at 25,000 from 100,000, then a rejoin gets a fresh seat and a joiner-local strike spend.
Two ways this breaks into false refusals:
- Joiners get earning on their own machine only.
- The two machines start with different points (bats differ on survcredits / s4g start points).
Recommended fix, when joiner earning is fixed: `set_shooter_seat("net:%d")` around world.gd:1400, so the host's seat earns too.

## LOW
- **L1. V2_b riders.** note_tick marks vn.seats only (respawnproof.gd:51), so a troop-bay rider killed in a crash is refused (B7). Fixed in CC1_V2b_respawnproof_riders_cooldown_fix.diff (also reads vn.riders). Tested: B7 now taken.
- **L2. V2_b cooldown_s 5 is longer than the death camera's minimum of 3 s** (deathcam.gd:76 clamp 3-10). With the default 7 s it is not hit today. The same diff sets 2.5 (B8 taken).
- **L3. V2_b: the host's hp record never regenerates** (world.gd:507, only on_proxy_hit lowers it). One old chip under 99.9 lets every later T_RESPAWN through, limited only by the cooldown. This weakens the guard; it is not a false refusal.
- **L4. M2 salvoclaim.** A 3.6 s freeze spanning the end of one salvo and the start of the next refuses 10 rockets' claims (S5). 1 s spikes, 3 craft per burst and 150 ms jitter are all taken. Acceptable.
- **L5. M4 respawnhold.** A T_RESPAWN still unanswered after confirm_s 3 s ends the hold, and the joiner is corrected to the death spot until the host catches up (H4). Paired with H2, a refused respawn shows as 3 s at the base, then the snap back.
- **L6. K6 savefallback.** After a crash between the roll and the rename, LOAD offers save.1.json even though save.json.tmp holds the newer, complete save (it is fully written before the roll, save_file.gd:150-164). Possible follow-up: offer the tmp if its header check passes. Otherwise clean:
  - K1: no saves at all = "No save yet", as X16.
  - K2: a present save.json is untouched.
  - K4: the next save rolls normally (save.2 = the old save.1), and the fallback turns off again.
  - With the switch off, path() returns "" and load_save / load_row_text are the X16 code.
- **L7. V2_d parkside uses a hard UNSC id list** (data/v70/parkside.json). Ids not on it fail open (hittable). data/j50/aircraft_fx.json already has a faction per craft and could replace the list. Legit rows D1-D5 are taken: empty phantom, banshee, gigas and seraph, and a Longsword the host flies. A UNSC craft flown by a JOINER is probably not in crew_v58, so team_of is "" and another joiner's hits on it are now refused (friendly fire). This is read from code, not run.

## Clean
- V2_e chatrole: only a joiner, and only from peer 1, takes T_CHAT (session.gd:567). The relay, the echo (session.gd:565) and the history replay (:497) all come from 1. A rejoin sets role "join" before connecting (session.gd:140).
- Switch coverage: every change sits behind its own on(); env =off restores the old code.
- M2's off path matches the pre-stack survnet.gd:1243-1249: same keys, same order.
- No new null paths. parkside: team_of takes a null game; craft validity is checked first in _host_airhit. respawnproof: vn validity checked. respawnhold: the meta pair is set and removed together.

## Files
README.md; cc1_legit.gd + CC1_gauge_add.diff (tests/v70cc1/); CC1_V2a_inputbudget_walltime_fix.diff; CC1_V2b_respawnproof_riders_cooldown_fix.diff; ib_model.py / ib_model.txt (the first, Python model of H1); legit_*.log; SHA256.txt.
