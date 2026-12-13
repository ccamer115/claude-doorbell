# CRV17C F4: far soldiers' hit boxes trail their card by a whole step. CONFIRMED and fixed (farhitnow_v70, ON in data).

Base: main 8d973774. Patch: F4_farhitnow_v70_on_8d973774.diff (git apply -p1, clean on 8d973774). No other CRV17/17B/17C patch touches floorwalk.gd.
Switch: data/v70/farhitnow.json flags.farhitnow_v70 = true. Env REACH_FARHITNOW_V70=off is the red and the PLAY_SAFE value. Reader: fps/v70/farhitnow/farhitnow.gd.

## Diagnosis (source + measured)
- On the desert (desfar_v66 ON), a soldier more than 300 m from the player steps every 6 ticks with 6 ticks of time (director.gd:950-962). With desfarhit_v66 ON, his boxes are placed only on his step ticks.
- floorwalk.gd:955 place_hits computes fr = (t - step_tick) / div, which is **0 on the step tick**. So the boxes go to the **previous** pose and stay there for the whole step.
- Past soldier_full_m = 300 m the soldier is drawn as the flat card. The card is a child of the soldier node, so it stands on the **current** pose. The boxes trail the card by one full far step in every phase.
- Measured with the real note_step/place_hits: a soldier running at 5 m/s is off by **0.50 m** at all 6 phases, and one turning at 90 deg/s by **9 deg**. A shot at the centre of the card mostly misses (the card is 0.7 m wide).

## Fix
place_hits: when the step covered more than 2 ticks (the far rule) and the switch is on, fr = 1. The boxes go to the current pose (the card's) and stay with it until the next step. Near soldiers (2-tick steps, Q6 = B glide) are unchanged.

## Gauge: tests/v70farhitnow/farhitnow_gauge.gd (headless, about 1 s)
It drives the real FloorWalkV66.note_step + place_hits the way the director does, on a stand-in soldier.
| Run | FARPOS | FARYAW | NEAR | Verdict |
|---|---|---|---|---|
| ON | PASS (gap 0.000 m) | PASS (0.00 deg) | PASS (0.1667 m = designed Q6 = B) | **PASS 3/3** |
| RED REACH_FARHITNOW_V70=off | FAIL (gap 0.500 m) | FAIL (9.00 deg) | PASS | **FAIL 1/3** |
Not run: an in-game desert sniper check. The cloud tree has no nav_soldier.bin, and a far fight needs the PC. Suggested PC check: shoot a running soldier 350 m out at the card centre, compare the hit rate ON vs off.
