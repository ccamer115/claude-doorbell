# ffx02_drawbridge_fx_v66: removal candidate, superseded by engfx_v68 (14:19Z 14 Dec, date -u, cloud, main fec5a422)
- loader.craft('pelican') returns the Drawbridge FX row when this flag is on OR engfx_v68 is on (fps/v66/ffx02/loader.gd:50). engfx_v68 is ON in data (data/v68/engfx.json), so this flag changes nothing in the game today.
- Under PLAY_SAFE (engfx off) it stays off too, so that is no change either.
- Proposal after Costa's OK: drop the flag and gate the pelican row on engfx_v68 alone (1 line in loader.gd plus the data line). Nothing deleted now.
