# ffx02_drawbridge_fx_v66: removal candidate, superseded by engfx_v68 (14:19Z 14 Dec, date -u, cloud, main fec5a422)
- loader.craft('pelican') returns the Drawbridge FX row when this flag is on OR engfx_v68 is on (fps/v66/ffx02/loader.gd:50). engfx_v68 is ON in data (data/v68/engfx.json), so this flag changes nothing in the game today.
- Under PLAY_SAFE (engfx off) it stays off too, so that is no change either.
- Proposal after Costa's OK: drop the flag and gate the pelican row on engfx_v68 alone (1 line in loader.gd plus the data line). Nothing deleted now.

## REMOVED-arm diff built (14:25Z 14 Dec, date -u; coordinator 14:20Z). Ship as a diff; Claude1 decides whether to land it
- Diff: REMOVE_ffx02_drawbridge_fx_v66_on_main_fec5a422.diff (sha256 f86fe5f5), files: data/v66/ffx02/ffx02.json data/v70/swreg.json tests/operational/outside_frozen_2026-12-02.json 
- Golden before/after: the three removals applied together on main fec5a422 + J-42.
  - boot_world: byte-identical to the base dump (cmp).
  - wave_schedule: byte-identical (cmp).
  - Both run in the cloud. The PC-only goldens (hit/damage, soldier_trace, flight_tape) don't read these flags.
- Touched tests: tests/operational/outside_frozen_2026-12-02.json (row dropped).
- The pelican row keeps its "_flag_removed" note. loader.gd craft() now passes "" to flag() (false), so the row draws exactly when engfx_v68 is on, as today.

## Missing-flag check (15:07Z 14 Dec, date -u)
- Safe. fps/v66/ffx02/loader.gd flag() reads a missing flag as FALSE (flags.get(name, false), line 30), not the V58 missing = ON rule. No v58 loader reads ffx02 flags.
