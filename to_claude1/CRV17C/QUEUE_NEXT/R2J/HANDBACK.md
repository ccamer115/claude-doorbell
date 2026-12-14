---
id: QUEUE_NEXT refill 2 item J (R2J) switch register doc
from: Claude2 (cloud)
status: DONE
finished_utc: 2026-12-14T14:02Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# docs/v70_switches.md is now generated from the register: 1,024 switches + 112 control arms + 3 code blocks, one row each, with a stale-doc gate.

## What
- tools/v70/swdoc/swdoc.py (new; tooling only, no game switch): write / check / selftest. Reads data/v70/swreg.json (tools/v70/swreg's own scan and loader, imported, so both see the same switches), then for each switch: register default vs data now, data file, env reader (.gd that reads REACH_<NAME> literally; else "(composed)" = a .gd that loads the switch json and builds the REACH_ name), tests/ dirs naming the switch or env, PLAY_SAFE line (from --playsafe <bat>), job id (parsed from the json _comment: J-..., CRV04 B, Q29, MON_2, AIR-01 ...), owner, born/expires.
- Switches in data but not in the register get their own table at the top (they are swreg's RED rows).
- Doc has no time stamp: same inputs = same bytes. check = RED (exit 1) when docs/v70_switches.md differs from a fresh write. REACH_SWDOC_V70=off makes check print only (gate red control).
- Diff R2J_swdoc_on_fec5a422.diff (2 files: tools/v70/swdoc/swdoc.py, docs/v70_switches.md), applies on a fresh fec5a422. No flag flipped, no data touched.
- Written with PLAY_SAFE input = R2B's PLAY_SAFE_MONDAYSTACK2_plus_36.bat (the newest full bat in the cloud, built for 3b73c817). The PC should rerun write with the cut's real PLAY_SAFE.bat.

## What the doc shows on fec5a422 (measured)
- 131 v70 switches ON in data; 126 v70 registered.
- 24 switches in data NOT registered (same 24 as the swreg RED in README_REBASE_TASKS item 5).
- 18 v70 ON switches have no off line in that bat: cfgmigrate, drbc12aft/gear/onepane/pit/turret, ff3mfix, followlan, heldatomic, lightcap, marinelan, payloadmig, seatconfirm, shastamp, snapchunk, stamptri, tankfp, zkeepsink (most landed in fec5a422 after the bat was made; R2B's bat predates them). brainsafe_v70 and hitfill_v70 show their written exemptions (same as playsafe_gate.py).
- 4 v70 ON switches with no env reader found (no REACH_ literal and no composed reader): cfgmigrate_v70, heldatomic_v70, payloadmig_v70, shastamp_v70 (CRV04 C saves group); PLAY_SAFE can't turn these off by env, so they need a reader or a data-only ruling.
- 5 v70 ON switches with no tests/ dir naming them.
- 1 switch whose register default differs from data: cis_deck_explosions_cis03 (data MIXED across 2 files, register ON).

## Checks
- selftest PASS (selftest.log): a filled row (reader, test, PLAY_SAFE off, job); fresh doc GREEN; adding a switch -> check RED exit 1 (seen failing); after write it is listed unregistered + MISSING.
- On the tree: check GREEN with the same bat (check_green.log); check without the bat = RED exit 1 (check_red_no_bat.log: PLAY_SAFE column differs, so the doc is stale).

## Ready to fold on the PC
git apply R2J_swdoc_on_fec5a422.diff; then python -I tools/v70/swdoc/swdoc.py write . --playsafe <cut's PLAY_SAFE.bat>; add swdoc.py check to precut next to swreg check if wanted.
