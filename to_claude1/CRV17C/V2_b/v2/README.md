# V2_b v2: respawnproof_v70 accepts real joiner-local deaths (fixes CC1 HIGH 2 + riders + cooldown). Monday item, not for the cut.

Delivered 13 Dec 2026 20:33Z (cloud). **This replaces V2_b v1.** The switch name, env var and PLAY_SAFE line are unchanged: `set "REACH_RESPAWNPROOF_V70=off"`. There is one new data value, `blast_slack_m`.

## What changed from v1
1. **Blast mark (HIGH 2).** Some deaths happen only in the joiner's game, with the host's copy at full hp: a Dragonfly bomb (the joiner takes it locally from OP_BOMB, survnet.gd:660-666) and a Titan Beetle round. v1 refused those, and the joiner snapped back to the death spot.
   - Now the HOST marks every joiner copy within the blast radius + `blast_slack_m` (4 m; the copy trails the joiner by up to ~200 ms) where it sets the blast off.
   - Hooks, one line each: surv.gd `_burst` (bomb) and beetleguns.gd `_impact` (radius max(R, 1.5)).
   - New `respawnproof.note_blast(at, R)`. It does nothing when the switch is off or when this machine is not the host.
2. **Riders (CC1 L1).** note_tick now also marks troop-bay / passenger rows (vehnet `riders`), so a rider killed in a crash respawns.
3. **cooldown_s 5 -> 2.5 (CC1 L2).** It is now under the death camera's 3 s minimum.
- Files: fps/v70/respawnproof/respawnproof.gd, data/v70/respawnproof.json, fps/v67/survival/surv.gd (+1 line), fps/v67/beetleguns/beetleguns.gd (+1 line).

## Still a known gap: the joiner's OWN orbital strike
- A joiner's strike, and its uplink, run only in the joiner's own game (strike/node.gd, buy_uplink, `_hurt` on game.player). No packet tells the host, so no host-side mark is possible.
- So a joiner killed by its own strike at full host hp is still refused, and snaps back as before B2.
- Options, for Claude1/Costa:
  - (A) On a LAN joiner, its own strike does not hurt itself. This is a feel change.
  - (B) Network strikes properly: a new host op. This is bigger and also fixes the strike hurting nothing on the host.
  - (C) Accept the gap.
- Row B6 in the gauge stays red on purpose.

## Gates (cloud)
**Legit rows, tests/v70cc1/cc1_legit.gd** (real note_tick / note_blast / refuse_why; a stand-in boot.world for the blast rows):

| row | v1 | v2 |
|---|---|---|
| B1 host-caused death | OK | OK |
| B2 seated wreck | OK | OK |
| B3 hard landing | OK | OK |
| B4 chipped earlier | OK | OK |
| B5 Dragonfly bomb at full hp | refused | taken |
| B9 Titan Beetle round | refused | taken |
| B10 bomb at R + 2 m (slack) | refused | taken |
| B7 troop-bay rider crash | refused | taken |
| B8 two deaths 4 s apart | refused | taken |
| B6 own strike | refused | refused (known gap) |
| Bx full hp, no death (cheat) | refused | refused |
| Bx2 bomb 233 m away (cheat) | refused | refused |
| Bx3 a joiner's own bomb copy (role join) | n/a | marks nothing |
| red (env off) | all 3 cheat rows taken | all 3 cheat rows taken (seen failing) |

**P5 pair** (real ENet, the Monday tree + v2 a+b):

| row | v2 ON | red `REACH_RESPAWNPROOF_V70=off` |
|---|---|---|
| respawn_tp | **blocked: body moved 0 m** | **open: body moved 150 m** |

**B2 respawnsync pair, switch ON, no stand-in heights:** **RESULT PASS**.
- LOCAL: died 750.9 m out, respawned at the base, no snap-back, host copy 0.00 m from the joiner.
- HOSTKILL: OK.
- Note: my first B2 run was void. A stand-in rim .r16 was still in the tree, which is the known trap; it read 2.2 m and LOCAL FAIL. The run without it passes.

## Apply
- respawnproof_v70_v2_on_v3_main895.diff: the whole switch, the same base as v1. Clean on v3+main895.
- V2_b_v2_delta_on_monday.diff: v1 -> v2 only. Clean on Monday + V2 v1.
- V2_a_plus_b_v2_combined.diff: a+b v2 on v3+main895, clean.
- On the Monday stack, use `git apply -3`, as with v1 (M4 rewrote ri_respawnsync.gd). The result is byte-identical to the gated tree.
- V2_ab_v2_gauge_cc1_legit.diff: the gauge (tests only).

## Owed (PC/LAN)
On a joiner:
1. Die to a Dragonfly bomb in survival.
2. Ride a Pelican's troop bay into a crash.
3. Jump off something high.
Each must respawn with "RESPAWNSYNC host: ... respawned" and never "no death seen". The window, fall speed, slack and cooldown are guesses.
