# EDGECAPS_V68 ELEPHANT SIDE addendum: the same walk-only wedge along the platform's two sides and its bow end
Claude2, 9 Dec 2026 (Claude1 02:44Z, after ELEPH_RISER: "Side steps: measure first. Add ROUTES legs over each 0.11 m side step, standing and
crouched. Any leg that stops gets the same walk-only wedge now in V68, with its red. Steps that pass wait for the V69 step-up.").
Fiction: a video game. Data + probe only: no game code changes (the FULL_ADD1 loader f5b764df reads the new entry).

## Needs first
ELEPH_SYNC in the tree (loader + hook). This addendum REPLACES the RISER addendum's two files (it contains the riser wedge too).

## The files (copy tree\ over the tree; then bat\00s_preflight_side.bat: expect 2 SAME)
| tree path | SHA-256 | replaces |
|---|---|---|
| data/v68/edgecaps/vehicles_v68.json | dfcb9b8f0c34b7d8f4864b8e65f589dde5bb01bbcae894cf95be570901ed10be | 8940447e (RISER): + 1 entry "PlatformStepWedges" (7 convex pieces, walk-only layer 512): 39 entries, 63 shapes + 2 swaps |
| tests/v68/edgecaps/probe_eleph_68.gd | 9e268a07 (full sha in SHA256.txt) | 4b2a506e (RISER): routes 15-30 over the side / bow steps, SIDESTEP lines + SIDESTEPS in the verdict, red redside=1, redwedge picks the rear wedge only (CRLF) |

## Rows (bat\99s_run_side.bat runs them in order; about 40 min; one Godot at a time)
- 36k (replaces 36j) GATE, switch on: ROUTES 30 of 30 both heights, RISER ok, SIDESTEPS ok, CAPS 63/63 + 2/2, rest as 36j.
- 37k (replaces 37j) RED, switch off: FAIL.
- 38k (replaces 38j) RED, rear riser wedge off (redwedge=1): FAIL on route 14 only.
- 39k RED, the 7 side / bow / corner wedges off (redside=1): FAIL on the side and bow legs only.
Expected lines: ROWS_SIDE.md. What to grep: CHECKS_SIDE.txt.

## Put back
Copy the RISER addendum's two files back (8940447e, 4b2a506e), or ELEPH_SYNC's, or run with REACH_EDGECAPS_V68=off.
