# Q20 stall / max speed re-tune (Claude2 cloud, 14 Dec, finished 13:20Z per date -u): PROPOSE ONLY, nothing switched. Base main 3b73c817. Fiction: a video game.

## Verdict
- **The G19 note itself is CLOSED-already-landed.** "Stall about 40, max speed down 15-20" was the Crossbow. The PC landed it as commit 339bba75 (Crossbow: top 162, Shift 212, stalls at 40).
  It is in 3b73c817's data: bfflight air.falcon.top 162, stallflight craft.falcon.stall_mps 40. PC gauge rows are in PCIN_g19fix_08_RESULT.md (TOP-REACH 161 of 162).
- **Proposal for Costa:** the same rule on the two other player dropships that have no ruling yet (Option B below). Every other craft has its own ruling or is AI-only.

## Table (table.md; script stall_table.py reads 3b73c817's data and applies stallflight.gd's own formulas)
- Stall with no own number = 0.4 x top / sqrt(lift_g 2.0) = 28 % of top.
- An own stall lays the reference speed there and scales the plain drag by (vr2/vr)^2. Top speed is unchanged by construction (stallflight.gd 262-275).
| craft | now top m/s | boost top | hover top | now stall m/s | how | top / stall | option B (G19 rule) stall / top | B top / stall | B plain-drag x | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| Lance (sabre) | 325 | 406 | - | 75.0 | own | 4.3 | Costa 14 Dec 01:28Z lancerow (stall 75) | - | - | - |
| Dragonfly (AI) (seraph) | 300 | - | - | 84.9 | derived 0.4 x top / sqrt(lift_g) | 3.5 | no change (fighter or AI craft) | - | - | - |
| Bombard (longsword) | 300 | 360 | - | 84.9 | derived 0.4 x top / sqrt(lift_g) | 3.5 | no change (fighter or AI craft) | - | - | - |
| Hawkmoth (gigas) | 300 | - | - | 84.9 | derived 0.4 x top / sqrt(lift_g) | 3.5 | no change (fighter or AI craft) | - | - | - |
| Moth (banshee) | 365 | 420 | - | 44.0 | own | 8.3 | Moth: old flight model (skip), 44 m/s jetstall row | - | - | - |
| Drawbridge (pelican) | 202 | 284 | 20.0 | 50.0 | own | 4.0 | Costa 13 Dec 17:34Z stall 50 (dbstall50) + G19 top x0.9 (airbrake) | - | - | - |
| Trebuchet (vulture) | 243 | - | 12.0 | 68.7 | derived 0.4 x top / sqrt(lift_g) | 3.5 | 40 / 225 | 5.6 | 0.40 | R1 top>=2.5x stall ok; R2 Shift entry 32 m/s > hover top 12.0; R3 drag x 0.40 ok |
| Crossbow (falcon) | 162 | 212 | 26.0 | 40.0 | own | 4.0 | Costa 14 Dec G19 (landed 339bba75) | - | - | - |
| Ballista (hawk) | 180 | 235 | 30.0 | 50.0 | own | 3.6 | 40 / 162 | 4.0 | 0.76 | R1 top>=2.5x stall ok; R2 Shift entry 32 m/s > hover top 30.0; R3 drag x 0.76 ok |
| Lich (AI) (lich) | 122 | - | 8.0 | 34.5 | derived 0.4 x top / sqrt(lift_g) | 3.5 | no change | - | - | - |

RULE CHECK FAILS: 0

### Option B, plainly
- **Ballista:** 50 / 180 becomes 40 / 162, the Crossbow's exact numbers (they were twins until G19).
- **Trebuchet:** its derived stall of 68.7 m/s (no own number) becomes 40, and top 243 becomes 225 (-18).
- **Option A** = keep everything as is.

## Checks (tier 2: formulas, not a flown stall; the PC's own words for the Crossbow row)
- **R1:** top >= 2.5 x stall.
- **R2:** where Shift's take-off push stops (0.8 x stall) vs the hover top.
- **R3:** plain-drag factor >= 0.3 (below that the craft coasts too far).

Option B passes all three: 0 fails.

Red control (`--red`, seen failing on purpose): Ballista stall 80 / top 162 and Trebuchet stall 8 both fail (`red.txt`: RULE CHECK FAILS 2).

## Owed if Costa picks B
- A data-only diff: two rows in stallflight craft, plus bfflight air.hawk.top and air.vulture.top, behind a switch `stall40_v70` with PLAY_SAFE off.
- Flown checks on the PC: STALLPROBE + TOP-REACH per craft, as g19fix_08 did for the Crossbow.
- No ON until Costa picks (the item's rule).

## Question for Costa (one tap)
Ballista and Trebuchet like the Crossbow (stall 40, top -18)? A keep / **B like the Crossbow** ★ / C Ballista only.
