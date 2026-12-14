# J-97 gun look: binds, LOOK-ONLY (2026-12-14T16:35:04Z, cloud, base fec5a422). Costa 16:18Z (ON WITH BINDS) + Claude1 16:32Z (all look-only).
Diffs (binds/):
- gunlook4_ON_plus_binds_LOOKONLY_on_fec5a422.diff: cumulative (flags ON + binds + look-only). git apply --check is clean on fec5a422.
- gunlook_binds_LOOKONLY_on_top_of_gunlook4.diff: for a stack that already has gunlook4_ON.
- The earlier 11-bind takeover diffs are in binds/superseded_11binds_takeover/. Do not land them.

Changes:
- data/v66/gunlook.json binds (9 rows). They are:
  - craft tracers: falcon, hawk, pelican, longsword.
  - rotary: warthog_lrv, look_only.
  - recoil: scorpion, rhino, grizzly, warthog_gauss.
  - salvo: none, with the reason in the file.
- fps/v66/gunlook/rotary.gd: look_only means fire_tick no longer owns LMB and step() fires no rounds of its own. The spin and heat look stay.
- fps/v66/gunlook/salvo.gd: a look_only salvo bind does nothing.
- probe_gunlook: SHIP-BOUND now wants 9.
- New tests/v66gunlook/g_binds.gd.

Checks:
- g_binds PASS 7/7: CRAFT, ROTARY, SALVO, RECOIL, COUNT 9, LIVE, LOOKONLY.
- LOOKONLY: the LRV bind owns LMB on 0 of 120 ticks and fires 0 rounds of its own. The barrels reach full spin. With every switch off it is the same: 0 and 0.
- Reds:
  - off: LIVE and LOOKONLY FAIL.
  - wide: CRAFT, ROTARY, SALVO, RECOIL and COUNT FAIL.
  - takeover (LRV bound without look_only): LOOKONLY FAIL, 120/120 ticks owned.
- probe_gunlook ON: PASS (0 failing rows). With each switch off, its own rows FAIL (red_probe_gunlook_each_off.log).

PLAY_SAFE: the 4 J-97 lines are already in the full bat. PC look row: GUNLOOK-BINDS, Tue 15 Dec (BIND_TABLE.md).
