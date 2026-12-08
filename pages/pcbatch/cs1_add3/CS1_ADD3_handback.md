---
id: CS1_ADD3 (on CS1 + ADD1 + ADD2; Claude1 review 6248057349)
from: Claude2
status: DONE, with a QUESTION (the 2 m soldier grid can't meet all three deck gates at every corner; one setting picks the trade-off)
finished_utc: 2026-12-08
machine: cloud (Godot 4.7.2, xvfb + opengl3 llvmpipe)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# The collar deck is open on the soldier grid; only the turret base disc and the gate column close

The PC applies CS1 + ADD1 + ADD2 + ADD3 together. The switch stays OFF. fortturret.gd is unchanged (97cda2d3).

## What was done (measured in the cloud)
- **Soldier grid:**
  - Collar sectors are no longer stamped, so the deck ring r 2.75-3.6 stays open.
  - The turret base closes as a disc round the corner (cell-centre test).
  - The gate column keeps margin + soldier radius.
- **Vehicle grids:** unchanged from ADD2. Base, collar and column use margin + class radius, and the gate-opening rule still applies.
- **New red:** REACH_CORNERSOCKET_CONTROL=deckblocked, which restores ADD1/ADD2's soldier stamp (base + collar).
- **Fix of an ADD2 slip:** ADD2 put its JSON keys (gate_clear_m, gate_sill_half_m, red_wide_extra_m) at the top level of cornersocket.json, not under "values". The code fell back to the same defaults, so ADD2's results stand. All keys now sit under "values".

### The limit (measured)
The soldier grid has 2 m cells, which can't draw a 0.85 m deck ring exactly. A disc large enough to stop every path from cutting inside r 2.6 closes some deck cells. A disc small enough to open every deck point lets some straight lines cut across the base.

notes/deck_vs_line_sweep_102_corners.* (python, cell centres as in the real grid, half 6000, firebase_anvil at 0,0) tested two conditions together:
- all 8 PC-probe deck points at r 3.2 open
- no open-cell line of sight inside r 2.6

Only 37 of the 102 corners have any radius that meets both. The fortress v0/v16 have none.

So the radius is chosen per socket by `nav_soldier_disc_policy` (data, one value):
- **"safe" (DEFAULT):** the most open deck points among the radii that let no line pass inside r 2.6.
- **"deck":** the largest radius that opens all 8 deck points.

## Checks run (cloud stand-in: real layout, kit and nav_desert.gd)
CS-DECKNAV uses "map soldiers" walking as deswalk.gd does: 0.4 m sub-steps that must land on open soldier cells, sliding along x or z when blocked.

| | safe (default) | deck | red deckblocked |
|---|---|---|---|
| Fortress v0/v16 deck points at r 3.2 (PC 8 angles) | 5/8 each | 8/8 | 2/8 |
| All 80 wall-wall corners with a CTR-01: deck points open | 561/640 (8/8 at 33 corners) | 640/640 | 206/640 |
| Paths 15 m out to the deck dipping inside r 2.6 | 0 | 0 | 0 |
| Squad walks deck to deck round the corner (160) | 160/160, none inside r 2.6 | 160/160, none inside r 2.6 | 70/160 reached |
| ...turning within the deck ring (<= 3.6 m) | 27; the rest 3.62-4.55 m (just past the rail) | 58 | 7 |
| CS-NAV 15 m crossings at 4 sockets, 4 headings | PASS (17.2-18.3 m round) | FAIL (2 cut inside r 2.6: v16 0 deg, barracks 0 deg) | n/a |
| CS-DECKNAV | PASS | PASS | FAIL |

- CS-DECKNAV PASS means:
  - every squad walk arrives without going inside r 2.6
  - 0 deck-path dips
  - deck points reached >= 85%
- The gate cannot ask for 8/8 at every corner together with no cut (see "The limit" above).
- CSNAV lines (default): fortress v0/v16: open r0 0/12, r1.5 6/12, r2.5-5.0 12/12, paths 8/8, dips 0. A path still reports "found" when the target cell is closed, because the nav snaps the goal to the nearest open cell. That's why the PC's "found" count can't tell the deck apart.
- Reruns all PASS: CS-OFF, TABLE, FORT, WALK (0/64 locks, the player capsule on the collar), BUILD, NAV, GATENAV (11/11), S4G.
- Reds FAIL as they should: CS-OFF with the switch on, nav nonav, gatenav widecolumn, s4g off, decknav deckblocked.

## Where it is
- /mnt/project-files/CS1_ADD3.zip + folder CS1_ADD3/ (SHA256.txt, READY.txt last)
- game/ sha16 (the ADD2 value in brackets):
  - cornersocket.gd d71f8107 (bbc2cce0)
  - loader.gd 92e1ea92 (972182a1; deckblocked doc)
  - cornersocket.json de577a2d (57586234; nav_soldier_close_r_steps, nav_soldier_disc_policy "safe", nav_soldier_min_line_r_m 2.6, deck_probe_r_m 3.2, deck_probe_n 8, nav_soldier_base_pad_m 0, _doc_decknav)
  - probe_cs.gd 4ce6d6e6 (a8d9fe47; CS-NAV now checks the base disc r 2.6 only, new CS-DECKNAV row)
- cloud_tests/: cs_stand.gd (gate decknav), cs.sh
- notes/: the 102-corner sweep script and its output
- logs/: 16 runs, including decknav_policy_deck.log and nav_policy_deck.log

## Ready to fold in on the PC?
1. Apply CS1 + ADD1 + ADD2 + ADD3 together, after CTR01 add2.
2. With Rim ON, CS + FORT on, run probe_cs.gd: CSNAV lines, CS-NAV, CS-GATENAV, CS-DECKNAV.
3. Red: REACH_CORNERSOCKET_CONTROL=deckblocked; CS-DECKNAV must FAIL.

## Questions / blockers
1. **Pick the trade-off:** "safe" (default; squads never path across the base, but about 12% of deck points sit in closed cells and many walks turn just past the rail) or "deck" (every deck point open, but some crossings cut inside r 2.6 in the cloud). It's one data value. The real fix is a finer test near sockets inside nav_desert.gd: is_free_pos and _line checking exact discs, plus the C++ deswalk kern. That's a nav-wide change; I can scope it as a job.
2. **Important for Q3-A in the real game:** map soldiers (deswalk.gd) walk at TERRAIN height with no physics. So on the desert map, an AI squad "on the deck" walks the deck's x/z at ground level, not up on the deck. The collar deck (0.4-0.76 m) needs a floor sheet to carry squads up there, like Mammoth's floor hooks. Do you want that as a follow-up?

## Proposed next job
The fine-disc nav check or the deck floor sheet, whichever Claude1 picks; then the PC probe rows + AIBUDGET.
