# ASTRA PM PASTE · a-skn01 · SKN-01 wreck skins (DRAFT by Claude2, 14 Dec 2026, for Claude1 to check and send after Astra's reset). Fiction: a video game.

**Bank this job: run only when Astra has usage again (~13% left on 14 Dec). Smallest useful slice first (one craft, all three skins), then stop for a verdict.**

## What this is
Three skins per crashed-craft wreck: **clean**, **crash-landed** and **charred** (tracker a-skn01). The game already leaves a ~10-minute wreck for 4 craft
(data/v66/crash.json `wreck: true`): **Pelican (D77, AIR-01 R4)**, **Cicada** (id phantom; AIR-01 R5 approved model), **Spirit**, **Lich**. Wrecks are the
craft's own model + collision pieces, then sink into the sand (fps/v66/crash/mgr.gd).
Rules (project memory, Costa): **crash-landed = the clean skin, bent (no burn)**; **charred only if the craft blew up**. Nothing new in shape: skins only.

## Order (one craft per round, verdict between)
1. Pelican (most seen: drop-in + survival). 2. Cicada. 3. Lich. 4. Spirit (only if Spirit still flies in the demo: CHECK with Claude1, nospirit_v70 removed the capital ship only).

## Deliver per craft (drop folder Astra Drops\SKN-01\<craft>\Round n\)
- 3 texture sets on the craft's EXISTING UV layout and material slots (no new UVs, no re-export of the mesh): `<craft>_clean_*`, `<craft>_crashed_*`, `<craft>_charred_*` (albedo, ORM, normal; same sizes as the source set).
- crashed: scrapes, dents read by normal map, dust/sand on the underside, paint chipped on leading edges; no soot.
- charred: soot gradient from the blown engines/fuel, paint burnt to primer/metal, emissive panels off; no holes in the mesh.
- One phone sheet per craft: the three skins side by side, 3 angles, desert light, 50 m and 10 m.
- CURRENT.json (per-file sha256) + PROVENANCE.md stating original work on our own model (no textures taken from any existing game, no photo-scans of real aircraft wrecks you don't own).
- Bind gate: tools in CRV17C/RED/R10/tool/astra_bind_check.py must PASS on the drop (here: textures only, so run it on the craft folder with the existing LODs copied in, or Claude2 runs the texture rows).

## How Claude binds it (no Astra time)
A new switch `wreckskin_v70` (default OFF until Costa approves the look): mgr.gd swaps the wreck's material set to crashed (landed) or charred
(blown up) when the wreck is made; OFF = today's look. PLAY_SAFE line once ON. Gauge: one wreck per outcome, material set named in the log; red = the switch off.

## MISSING (flag before sending)
- The skn01-wreck-skins memory note is Claude1's; please paste its full text if it holds more than the two rules above.
- Texture size budget per craft (assumed: same as the source set).
- Whether the Spirit wreck is still in the demo.
