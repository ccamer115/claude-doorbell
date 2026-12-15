# Refill 32 W10 (and W2-W6 cross-check): Costa's G19 notes vs v7d (15 Dec ~08:55Z, cloud, tree v7d+O1)
Costa's notes (Q28/in/G19_NOTES_n35_n78.md) still mark these "[open]", but the fixes landed after G19 and are ON in v7d. Evidence = the data flag in v7d + the PLAY_SAFE line in the v7d bat.
Nothing was rebuilt. What each still owes is a PC look/feel row, so Costa can close the note.

| note | Costa's words (short) | fixed by (ON in v7d) | PLAY_SAFE | still owed |
|---|---|---|---|---|
| n58 | Moth engine FX way too strong | mothfx_v70 (MON_4) | yes | PC look |
| n59 | storm looks like a flat plane | stormvol_v70 (MON_5, world-anchored volumes) | yes | PC look |
| n60 | base guns heard far away | basegunsnd_v70 + craftgunsnd_v70 (Q28) | yes | PC listen row |
| n61, n75 (+n62) | Tortoise driver can fire; lockdown lifts off; gunner view | tortfix_v70 (Q28 CLOSED-already-landed) | yes | PC probe (no Elephant glb in cloud) |
| n63 | Tortoise deploy arms not visible | not found by note id in v7d; Q28 lists n61 fix "also covers n62/n75" only | - | **open: check** |
| n64 (W2) | Hawkmoth sticks to terrain on Space, blows up | hawkfix_v70 (MON_4) + flightrays | yes | PC fly row. n09/n10 (Trebuchet, small MAD flyers) not found by id: W2 owner please check |
| n66 | Lance barely fighting stall vs Moth | lancerow_v70 (g19fix_06: sabre stall row, induced 1.2, stall 75) + Costa's 01:52Z stall verdicts (Lance 260/300, alt push 0.9 -> 0.6, in the stall thread) | yes | PC fly row after the stall fold |
| n68 | Sabre 3% health stuck at 212 m/s | scrapecrash_v70 (Q28) | yes | PC skim row |
| n69 | Bison gunner looks through the gun | bisoncam_v70 (MON_4) | yes | PC look |
| n71 | Crossbow hover bounce 2 km out | hoverground_v70 (MON_5) | yes | PC fly row |
| n74 | Trebuchet fans don't spin | trebfan_v70 (g19fix_08) | yes | PC look |
| n52 (W3) | Trebuchet legs go up on their own low | gearlow_v70 (Q28) | **NO line** | **gap: gearlow reads REACH_GEARLOW_V70 but its data uses "switches" not "flags", so swreg/playsafe gates don't see it and no bat sets it off** |
| n47 (W4) | pad: sink + stuck, squares | padseam_v70 (MON_5) | yes | PC look |
| n54 (W5) | black wall after the ramp, phase through | rampwall_v70 (MON_5) | yes | PC look |
| n57 (W6) | fast repeating death sound | deathsnd_v70 (Q28) | yes | PC listen |
| n02 (W1) | reached base 5-7 s not 40 s | flyhitch_v70 covers n01/n02 hitch only; the 40 s number itself not found | yes | W1 owner |

Not found in v7d by note id: n09, n10, n55, n43, n53, n63 (W2, W7, W8, W9 owners have them; n63 is unclaimed).
