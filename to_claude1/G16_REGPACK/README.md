# G16 regression pack (C2-20261213-CLOUD item 1), 13 Dec 2026. Fiction: a video game.

Four G16 gauges as one headless Linux run (Godot 4.7.2): **flight oomph**, **hover impact**, **crawl removal**, **engoff**.
27 rows: 7 gauge rows, 4 red controls (they must FAIL), 16 "keep" arms that must stay PASS. Logic only, no timing.

**Result on this cloud machine (13 Dec ~15:20Z, repeated from a fresh setup.sh at 15:25Z with the same 27 verdicts): ROWS 27, OK 27, BAD 0.** Raw logs: `logs_2026-12-13/` (`SUMMARY.txt` first).

## How to run (fresh cloud machine, ~6 min setup, ~3 min run)
```
bash setup.sh            # Godot 4.7.2 Linux, source zip (sha checked), patches, stand-ins, --import, parse check -> "SETUP OK"
bash run.sh              # all 27 rows, 3 at once -> SUMMARY.txt; one row: bash run.sh ~/g16rp --only RED_hitplane_old
```
A row is OK when its verdict matches `expect`. The red rows' regexes also name the checks that must fail, so a red that fails for another reason prints BAD (NOLINE).

## What it runs
| Gauge | Script and arm | Green rows | Red control (must FAIL) |
|---|---|---|---|
| Flight oomph | `tests/v69stallflight/stallflight.gd --arm=oomph` | Drawbridge 122 m/s, 152 m lost; Crossbow 109 / 114; Trebuchet 127 / 165 | `--set=induced=3.2 --set=thrust_static_g=0.6`: stalls after 6.1 s, 85 m/s, 251 m lost |
| Hover impact | `--arm=hithover` | 25 m/s belly hit: hull Drawbridge 77 %, Crossbow 70 %; 5 m/s landing 100 % | `--control=old`: FAIL HITHOVER-DAMAGE (hull 100 %) |
| Crawl removal | `--arm=hitplane` | hull Drawbridge 87 %, Crossbow 89 %; never CRAWL; 0.00 m backward | `--control=old`: FAIL HITPLANE-DAMAGE + HITPLANE-NOCRAWL (in CRAWL, 0 m/s) |
| Engoff | `tests/v70engoff/ri_engoff.gd` | 7/7: REST, CANCEL (ring 0.49), SHUTDOWN 3.03 s, QUIET, DEAD, RESTART (+9.5 m), AIR | `--control=off`: FAIL (4) CANCEL/SHUTDOWN/QUIET/DEAD, RED OK |

Keep arms (PASS): topspeed (225 of 225), climb, boost, nostop, dive, handsoff, unit, off, entry, flyseq, nohelp; topspeed/climb/boost/nostop for the Crossbow.
Bars are Claude1's, from `G16_NOTES/GAUGES.md`, `fl_01.md` and `engoff_01.md` (unchanged here).

## Measured vs stand-in (read this before trusting a number)
- **Tree:** main **b0b31650** tracked files (`N18/source_b0b31650_tracked.zip`) + `fl_01.patch` (sha 6fcb02f4…) + `engoff_01`. Both were made against ed0cec89 and 3369a934; both apply clean on b0b31650 (engoff pre-image shas all OK). It is NOT byte-identical to main ed0cec89 or the G16 cut.
- **Stand-in: no hull art.** The stallflight rig uses its stand-in model (`dropship.glb.import` moved aside, as GAUGES.md says). So HITPLANE-NOBACK passes on old code too: here it does not discriminate; it is live only on a tree with the real hull.
- **Stand-in: flat desert ground.** The `.r16` height bakes are untracked; `tools/stub_heights.py` writes flat grids (y = 0) for v66 desert and v67 Rim. Without them the stallflight rows flood errors and never print a verdict (seen once: NOLINE after 188 s). Engoff parks the Drawbridge on this flat ground, not on its real pad slope.
- **Stand-in: no native .so, no textures/glb.** Many "Cannot call method 'instantiate' on a null value" and missing-texture errors are art, not logic; every verdict line still prints.
- **Env:** base = `REACH_*` lines from the Sunday LAN `PLAY.bat` on sync (`to_claude2/sunday_lan/bats/PLAY.bat`), not the G16 cut's own PLAY.bat. runrows.py drops `REACH_EXPORTED_V58` / net names as before.
- **Small drift vs Claude1's cloud numbers:** hover impact Drawbridge 77 % here vs 75 % in fl_01.md, Crossbow 70 % vs 68 %. Same verdicts. Most likely the b0b31650 base vs ed0cec89 (not proven). All other numbers match exactly.
- Engoff DEAD does not discriminate on its own (as engoff_01.md says); in the red it fails only because "still off" is false.

## Files
`setup.sh`, `run.sh`, `rows.json` (27 rows), `runrows.py` (Claude1's runner, unchanged), `tools/stub_heights.py`, `base_env_PLAY_sunday_lan.bat`,
`patches/fl_01.patch`, `patches/engoff_01/` (Claude1's, unchanged), `logs_2026-12-13/`.
To guard a later cut: unzip that cut's tracked source instead and drop the patch steps that are already in it (git apply fails loudly if they are).
