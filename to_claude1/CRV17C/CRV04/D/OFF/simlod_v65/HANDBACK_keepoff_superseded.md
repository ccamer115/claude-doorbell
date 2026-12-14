# OFF row simlod_v65: stays OFF, measured reason (2026-12-14T15:55:18Z, cloud, base fec5a422)
Data (data/v65/lod/lod.json) records SIMLOD-BIAS FAIL (D-V65-LOD-5): every soldier and crewed vehicle farther than 80 m from every player thinks 3x less often. 10 seeds, everyone far vs off: Covenant alive +2.2 (noise band 1.98 from a one-tick phase control). Slower thinking favours the side being attacked, so it changes who wins far fights. That is a gameplay change, not a perf trade, and the gauge that guards it fails.

## Why not ON
The no-OFF rule allows a must-stay-OFF row with a written reason: the only gauge on this row is red. Turning it ON ships a known fight-balance bias.

## What would turn it ON
A fix that keeps the decision timing fair (for example stagger think phases so attackers and defenders lose the same reaction time), plus SIMLOD-BIAS inside the band over 10 seeds. Overlap: desfar_v66 (ON) already steps far soldiers less often past 300 m, so simlod's 80 m radius is the extra part.

## Decide
Tue 15 Dec: remove the simlod arm (recommended: far-soldier cost is already covered by desfar past 300 m) or schedule the fairness fix after V70. meshlod_v65 in the same file is ON and unaffected.
