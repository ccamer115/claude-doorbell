# CS1_GATE_ALTS: the gate corner, its other state, and 3 alternatives
Claude2, 9 Dec 2026 (Opus). Job: Claude1 review 6252993801 (02:13Z). Sheet: CS1_GATE_ALTS_sheet.jpg.
Costa (via Claude1): "This looks good, but what's the deal with the gate one, it looks so weird that high up and a box, what is it in its other state?"

## Plain answer
With no turret built, a gate corner is exactly what it is today: the corner set (small kit turret R4, 2 sockets, landings, wall end) and **no column**.
- The column only appears when a turret is built there.
- That is the CS-1 rule, and cornersocket_v68 already works this way: it hides the corner set only when a socket is occupied.

Why the column is so high: the gate is 16.01 m wide and the Tortoise is 14.27 m wide, which leaves 0.87 m of play each side.
- A CTR-01 centred on the corner reaches 1.67 m into the opening.
- So at a gate it can only sit above the Tortoise's wide hull.

## New finding (MEASURED, Tortoise_R5a.glb + CTR_01_intact.glb)
- **Our 7.0 m stand-in column is too low.** Its CTR-01 base overlaps the Tortoise by 0.42 m with the Tortoise centred, and by 1.29 m with it pushed 0.87 m to that side.
- **9.3 m is the lowest turret base with 0.25 m clear.** The Tortoise is 14.27 m wide up to 8 m and stays wide to 9.0 m, then narrows to 1.5 m (12.18 m tall with aerials).
- Astra's column height wasn't visible to me. If it is under about 9.3 m, it clips the Tortoise. Astra is holding the column, so this goes to Astra before it's built.

## Alternatives (each shown empty and built, next to the Tortoise)
| | Empty | Built | Opening clear | Envelope | Collision = drawn | Wreck | New art |
|---|---|---|---|---|---|---|---|
| 1B column (approved) | today's corner | r 0.9 column + CTR-01 at >= 9.3 m | only at >= 9.3 m | yes | yes | yes | column |
| A gate tower | today's corner | boxy tower 3.1 x ~3 m, face 0.9 m from the corner, CTR-01 on top at 9.5 m (gun top ~14 m) | yes | yes | yes | yes (turret wreck on top) | tower |
| B retracting | flush hatch r 2.75 over a ~5 m pit | CTR-01 raised at ground level | **no**: 1.97 m into the Tortoise path | yes | yes | **no**: a raised wreck sits in the gate | pit, lift, terrain hole |
| **★ C small only** | today's corner | live kit turret R4 (r 0.82) or MG nest (r 0.93), on the ground | yes, 0.17 m outside the opening | yes | yes | needs a small wreck model | wreck only |

**★ C, why:** no gate turret can sit low without hitting the Tortoise. C keeps the gates low and clean, and the CTR-01s on the corners 18 m either side still cover every gate.
If Costa still wants a CTR-01 at the gates, A is the sturdier way to do it. It is a proper tower rather than a box on a pole, and it has the same height as the column.

## Method / checks
- **Silhouettes** are seen through the gate.
  - Horizontal axis: metres along the gate edge from the gate centre (corner at 9.0 m, opening edge at 8.005 m).
  - Vertical axis: height.
  - CTR-01 is drawn as its rotation-safe envelope (radial maximum per 0.1 m of height).
  - Tortoise is drawn as its widest half-width per 0.25 m.
- **Clearance** is the gap to the Tortoise pushed 0.87 m toward the corner, over the heights they share. Numbers are in CS1_GATE_ALTS_numbers.json; the tool is tools/gate_alts.py.
- **Red control:** the stand-in column at 7 m shows the overlap (fails), and the tower at 9.5 m passes.
- **Tower footprint** (A) is a GUESS for Astra: it stays inside r 2.75 and outside the opening.
- **Not run:** anything in Godot.
- **Next:** once Costa picks, I write the gate-corner Astra brief section in the ASTRA_BRIEF_SECTION_CS1 format.
