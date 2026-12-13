# CRV17B item 5: blastq_v70 (survival bomb burst: radius test first). Fiction: a video game.
Base: main 8d973774 + CRV17 stack. surv.gd also carries CRV17/3's const line, so **apply CRV17/3 first** (this patch's anchor is the line after it). Godot 4.7.2 Linux headless, cloud. Nothing pushed.
Switch **blastq_v70**: default ON in `data/v70/blastq.json`; env `REACH_BLASTQ_V70=off` wins (PLAY_SAFE.bat). Reader `fps/v70/blastq/blastq.gd`.

## Diagnosis (read in code, then measured): the review overstates this one
`surv.gd _burst` (every Dragonfly bomb) loops over all soldiers. **The raycasts are NOT O(200):** the blastwall ray (`frac` -> `clear`) runs only for soldiers already inside the radius (the `if dd <= R` guard), and only when blastwall_v68 is on. What is O(200) per bomb is the GDScript pass itself: `is_instance_valid`, `alive`, `String(team)` and a `distance_to` for every soldier before the radius test.
Measured with 200 stand-in soldiers before the fix: ~70 µs per burst (bare stand-ins, 3 runs 69-81 µs). A salvo of 6 bombs landing in one frame is ~0.4 ms. It is real but small, not a "risk 9" stall. Replacing it with a physics sphere query on the hit layer would change which soldiers are found (hit boxes, dead bodies, riders) and their order, so it is not done before a freeze.

## Fix (exact)
With the switch on, each soldier first gets the squared distance test (with a 0.01% slack so the old `distance_to <= R` test still decides at the edge). Only soldiers inside the radius get the old checks, in the same order with the same numbers.

## Gauge `tests/v70blastq/blastq.gd` (measured)
Real `_burst`, 200 stand-ins on 600 x 600 m (half Amalgam), 300 seeded bursts of R 12 m (a third right on a soldier); compared against a switch-off run on an identical field.
| Row | ON | red env =off |
|---|---|---|
| EXACT: same (soldier, damage, order) as switch off | 85 events identical, PASS | PASS |
| WORK: team/alive checks <= soldiers inside the radius | 181 (183 inside), PASS | **60,000, FAIL** |
BENCH (info; the stand-ins count every `team` read, which makes both slower): 108 -> 52 µs per burst.
Not done: the other 5 splash loops (baseguns etc.) that the review also lists; they are out of this item's scope.
