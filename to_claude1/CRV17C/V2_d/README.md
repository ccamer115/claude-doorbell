# CRV17C V2_d: forged hits on parked UNSC craft (parkside_v70). MONDAY. Fiction: a video game.
Base: v3 + main 895bbfae + N1b. Diff: `V2_d_parkside_v70_on_v3_main_N1b.diff`. If M2 (salvoclaim) is already applied, use `V2_d_parkside_v70_AFTER_M2.diff` instead (same change; the context differs). Data ON (data/v70/parkside.json); red: `REACH_PARKSIDE_V70=off`.

## Cause (P5 row 4, repro'd)
AirDmg's team check needs a crew: team_of() is "" for an empty craft. survnet's _host_airhit has no team test, so a joiner's forged claims wrecked our own parked craft. In P5 that was the desert's parked Longsword: 37,440 raw in 6 s on the cut.

## Fix
_host_airhit refuses a joiner's claim on an empty craft that is UNSC: one that was pad-bought (req_v58 meta), or whose actor id is in unsc_ids (pelican, longsword, vulture, sabre, falcon, hawk, plus the new names).
- Survival pools (phantom/Cicada, seraph/Dragonfly), Amalgam ids and unknown ids stay hittable, so the rule fails open.
- A crewed craft keeps AirDmg's own team rule.

## Gauges
- **Pair** `tests/v70redteam/v2_gauge.sh air_friendly REACH_PARKSIDE_V70 <port>`:
  - ON: the parked Longsword took 0 raw (blocked).
  - OFF: it took 37,440 raw (open).
  - Result: PASS.
- **Unit** `tests/v70parkside/g_parkside.gd` (enemy side stays hittable): 13 cases.
  - ON: PASS, 0 bad.
  - Red off: FAIL, 6 bad.
- **Note for P5's own table:** with this on, P5's air_heavy/air_small rows hit the same Longsword (P5 found no crewed enemy craft in the cloud list), so they now read blocked. That is this fix working, not M1/E2. Legal hits on enemy craft are covered by the unit gauge; a PC row on a live Cicada is owed.

PLAY_SAFE line `REACH_PARKSIDE_V70=off`: see V2_c (all three lines, GREEN).
