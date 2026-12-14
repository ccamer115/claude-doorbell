# flak_v43 stays OFF (Claude2, 2026-12-14T15:33Z): Costa ruling, flak set aside

Reason: data/combat/flak_v43.json: 'OFF since X5 (Costa A2, S-2026-10-11e: "Flak is off and set aside. No weapon in the game is flak; it is PD.")'. It was ON from V43 (Costa R-M3) and Costa turned it off on purpose. Off = PD at full damage into strike craft (V42). Space battle sim only (sim/operational/battle_sim.gd), not the desert demo.
Deciding: Costa. Proposal: remove the lever (flak loader + the two battle_sim.gd call sites + data file) as a dead arm, since his ruling sets it aside; needs Costa's OK before any delete.
