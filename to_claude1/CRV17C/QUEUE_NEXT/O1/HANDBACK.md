# O1 (REFILL 25): N8 bodyguard_v70, N9 dropcmp_v70, N11 datalits_v70 batch 1 - all ON, gauge + red each (15 Dec, cloud)
N10 (savehard) and N12 (claimtime) were skipped on the coordinator's word: other threads already built them.

## What to land
- **M1_N1_O1_on_v7c.diff** (sha256 4bb200a5...): on v7c d75ba7e0 (11273cdc + REVIEW_STACK_v6v7c). M1 switch manual + N1 + O1 in one diff, with register and docs merged.
- **O1_on_v7c_M1_N1.diff** (108d0ef9...): O1 alone, on top of M1+N1.
- **PLAY_SAFE_11273cdc_v7c_O1.bat** (645fa4c4...): the N1 bat plus a rem and 3 lines: REACH_BODYGUARD_V70 / REACH_DROPCMP_V70 / REACH_DATALITS_V70 = off.
- Per-item diffs, each on plain v7c, with full hand-backs: N8/, N9/, N11/. The three per-item diffs conflict with each other in swreg.json and the docs. Use the combined diff above.
- Rebasing to v7c.1 (N6 547c1e2b + the dupkeys fix) should be clean: O1 touches neither data/v70/dupkeys.json nor N6's files. The swdoc, covmap and swman docs need a write at the cut.

## Items
- **N8 bodyguard_v70** (fps/v67/net/world.gd, plus remotewatch.gd:67/73): a freed joiner body is checked before use.
  - The paths covered: the host tick (:566), _rejoin (falls back to _add_remote), _on_peer_left (:366), and the hit and claim paths (:1549, :1577, :1629). Those claims are now refused as "no body"; before, they were accepted.
  - Gauge tests/v70bodyguard: BG1-BG6 pass ON with 0 SCRIPT ERROR lines. Red (=off): every row FAILs with its SCRIPT ERROR.
  - Owed PC/LAN row: free a joiner's body mid-game, and drop and rejoin inside grace.
  - Not in scope: the respawn path at world.gd:547-550.
- **N9 dropcmp_v70** (fps/actors/dropship/controller.gd cp66_clear): `desert_v66 == from.y - h < reach` came in with the cdd5b0f4 import.
  - GDScript reads it as `(desert == dy) < reach`, which is a SCRIPT ERROR on every call. So cp66_clear always said "not open air".
  - It is reached only with bombardlag_v67 off. That flag is ON in data, so default play and the goldens never hit it.
  - Fix: `desert == true and dy < reach`, the rule from before the import.
  - Gauge tests/v70dropcmp: 6 rows pass. Red: 4 rows FAIL.
- **N11 datalits_v70 batch 1** moves these into data/v70/datalits.json with the same values:
  - world.gd input queue 12 and per tick 4;
  - vehnet history 400;
  - director dead-reap 14 s and shot-hear 4 s.
  - surv.gd now prints `DATALITS MISSING <key>` for required survival keys; OFF stays silent.
  - Gauge tests/v70datalits: parity 5/5, the J8 data-edit effect at the 3 sites, and the missing-key line. Red: the effect and missing-key rows FAIL.
  - Goldens damage_table and wave_schedule are the same on base and N11. The rest of the sites are in N11/REST_LIST.md for batch 2; one, demo.gd's deathcam path, needs a ruling.

## Gates on v7c + M1 + N1 + O1 (O1 bat)
- GREEN: swreg, swdoc, swman, exledger 511/0, covmap, gaugecov 273, comdrift, u5scan, hdr (0 of 260 stale), lint_skip.
- dupkeys: RED, with only the 2 rows already on plain v7c (pool_max, wait_s). O6 / v7c.1 fixes those; O1 adds none.
- Each gauge was run in its own imported tree. The combined commit only merges the register and docs.
