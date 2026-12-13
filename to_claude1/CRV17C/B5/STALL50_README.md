# CRV17C B5 STALL50: the Drawbridge stalls at 50 m/s (dbstall50_v70)
Costa 13 Dec 2026 17:34Z (via Claude1): "Yeah, let's make it 50 meters per second stall." Claude2 cloud, ~17:48Z. Fiction: a video game. Nothing pushed.

## Patch: B5_stall50_with_gauge_on_8d973774.diff
It applies clean on main 8d973774 and contains the earlier slowlevel gauge too, so use it INSTEAD of B5_slowlevel_gauge.diff.
- data/v70/dbstall50.json: flags.dbstall50_v70 true; values.stall_mps 50.0 and craft_ids ["pelican"]. That is the "one data line", behind its own switch.
- fps/v70/dbstall50/dbstall50.gd: the reader. Env REACH_DBSTALL50_V70=on|off wins.
- fps/v69/stallflight/stallflight.gd travel(): 3 lines after `var own := own_stall_mps(_cid)`. The switch's value replaces the craft's own stall speed.
  The rest is the existing OWN STALL SPEED rule, the same one the Crossbow and Ballista rows use: the reference speed is laid at 50 x sqrt(2) = 70.7, and the plain drag is scaled so level drag at top speed is unchanged.
  The hook sits in travel() (the only caller), not inside own_stall_mps(), so it does not clash with F10 (perid_v70), which edits that function.
- PLAY_SAFE.bat line: `set REACH_DBSTALL50_V70=off`

## Gauge: tests/v69stallflight/stallflight.gd --arm=slowlevel --control=stall50 (red: --control=stall50red, or env REACH_DBSTALL50_V70=off)
| Run | Result |
|---|---|
| `--control=stall50` | PASS: SLOW-STALL50 stall 50.00 m/s; held 60 m/s (1.2 x stall) level, unstalled |
| RED `--control=stall50red` (switch off) | FAIL: stall 63.64 m/s; asked for 60 m/s it stalls and falls 607 m in 15 s |
| default data (switch ON), asked 70 | PASS, stall speed 50.0 (lever 0.89 at 70 m/s; it was 1.00 at 63.6 stall) |
| RED env REACH_DBSTALL50_V70=off, asked 70 | stall 63.6 m/s again; level flight at 70 holds as before (PASS, the pre-ruling behaviour) |
| `--control=oldmodel` (old 90 m/s floor) | still FAIL SLOW-SPEED at exactly 90.0 m/s: the floor is unchanged where stall flight is off |
| other arms: unit, topspeed, boost, nostop | all PASS with the switch on (top speed unchanged; the Shift kick now stops at 80 % of 50 = 40 m/s) |
| with F10 perid_v70 applied (REACH_PERID_V70=on) | stall50 PASS 50.00, red FAIL 63.64, unit PASS |
All runs: cloud, Godot 4.7.2 headless, stand-in model, logic only. Logs in logs_stall50/.

## Note for Costa's feel pass
- The Drawbridge's Shift entry kick follows the stall speed. It now stops at 40 m/s, not 51.
- Its slowest steady level flight goes from about 70 m/s to about 60 m/s.
