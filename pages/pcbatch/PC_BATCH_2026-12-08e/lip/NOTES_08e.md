# NOTES 08e: Claude1's 01e questions (review 6238907681), answered from the PC's logs

Source: PCLOGS_08d.zip (sha256 63e99f66...), logs/01e_lip95_on.log and 02e_lip95_red_off.log. Every number below is read from those logs (measured on the PC), unless it says guessed.

## Why are 5 of 23 lines not in?
| line x | what the PC printed | why |
|---|---|---|
| -1.60 | blocked at hull z -13.86, stop (-1.60, 0.90, -13.86); side step moved 1.00 m | The line runs into the drawn hull beside the bay opening, on the sand (y 0.90). It never reaches the lip. Not a lock. |
| -0.60 | blocked at hull z -14.41; side step 1.16 m | same, on the other side of the opening |
| -0.50 | blocked at hull z -15.62; side step 1.18 m | same |
| -0.75 | **AT THE BAY LIP**, deepest z -8.23, stop (-0.78, 1.77, -8.25) | it got onto the lip and stopped there, 0.4 m short of the bay floor |
| -0.65 | **AT THE BAY LIP**, deepest z -8.25, same stop | same |

- The 23-line window (x -1.60..-0.50) is wider than the opening on purpose, so its outer lines meet the hull. With caps on, 3 lines are hull stops and 2 are lip stops.
- **The 2 lip stops are a probe bug:** fbwalk.gd (08d) set `lip` but never counted it. So the verdict said "0 stopped at the bay lip" and PASS. By its own rule, 01e is a **FAIL**. 08e fixes the counter.
- Caps on vs off on the PC: 2 lip stops vs 8 (02e). The cloud replay of 01d's colliders had 0 vs 10. So the caps cut the lip stops on the PC but do not remove them.
- Both on-stops end at the same spot, hull x -0.78, the +x end of the lip. The side jamb of the opening is about 0.35 m further on. **Guessed:** that jamb corner holds the body, as the console corner did on the E2.
- 08e side-steps the lip stops, so 01f will say whether they are locks or only blocked. If they are locks, the fix is a true cylinder on that jamb in pelsite95.json (a 95e, since 95d is approved and frozen). I would ask before touching 95d.

## Why only 8 of 18 back out? (and did the walk-out really try?)
- All 18 that got in walked back out. None stayed in the bay.
  - 8 (x -1.05..-0.55) reached hull z -14 straight back: "out OK".
  - 10 (x -1.55..-1.10) stopped at hull (-1.33, 0.90, -12.47). That is 3.9 m past the lip and down on the sand (y 0.90; the bay floor is y 1.8-1.9). They left the bay.
- Those 10 walked 7.5 m back, from z -5 to -12.47, before stopping. The side step then moved each 1.04-1.13 m. So the walk-out did try, and this is not a lock or a trap.
- **Why they stop at -12.47:** on the way in, these 10 lines drifted from their own x (-1.55..-1.10) to x -1.29 at the lip. The caps' slope funnels them there. Walking straight back from x -1.33, they pass under the hull's tail overhang, which has 1.13 m of room. A crouched body is 1.15 m tall. This is the same stop as 01d's "OUT x -1.50 TRAPPED at z -12.47" (08d item A: blocked straight back only).
- 08d counted "out" only at hull z -14, so these 10 looked like failures. 08e counts "left the bay" (past z -9.5) apart from that. PASS now needs every walk that got in to leave the bay.

## 02e (red) for the record
- 11 of 23 in, 8 stopped AT THE BAY LIP, 4 blocked; 10 of 11 back out. The verdict said "0 stopped at the bay lip" because of the same bug.
- It still FAILed, on "in" (11 < 15).
