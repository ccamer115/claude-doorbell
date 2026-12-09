# GSSTUCK delta v2 (gsstuck_v68, OFF) on top of gscrape_v68 v1 — 9 Dec 2026

## Why
Costa's band ruling (4 Dec): a light kiss = sparks, a little slower, some hull damage. Never a crawl.
Cloud real-input run (ri_flight v2.5, gs_bands): kiss at sink 2.4, slide 90, then "STUCK · CRAWL" at 77.8 m/s, AGL 0.2.
Cause: the V58 stuck rule in controller.gd v58_crash_tick ("flight + rotation_blocked (or throttle up and not moving)" for 0.5 s). The belly on the sand blocks the pull-up's pitch, and gscrape never touched that rule.

## Fix (switch gsstuck_v68 in data/v68/gscrape.json, OFF; needs gscrape_v68 ON)
- gscrape.gd: `holds_slide(c)` is true while the module holds a KISS, SCRAPE or STRIKE touch sliding above min_slide_mps (12). (v2: STRIKE added after cloud ri_flight v2.13 crawled at 21.6 m/s right after a belly strike; Costa: a strike is recoverable.)
- controller.gd: the stuck rule also needs `not GScrapeV68.holds_slide(self)`. One line.
- Off the ground (no gscrape touch), the V58 stuck rule works exactly as before.
- Red: `REACH_GSCRAPE_CONTROL=stuckcrawl`.

## Apply
`python -I tools/patch_gsstuck_v68.py <tree> --check`, then without --check (`--revert` undoes). The tree must already hold gscrape v1; the patcher checks 3 file shas.

## Rows
| row | command | want |
|---|---|---|
| S1 | `--check` on a test copy, then apply | all OK |
| S2 | `tests/v68gscrape/gscrape.gd --arm=stuck` | PASS (STUCK-GATE, STUCK-STRIKE, STUCK-FREE) |
| S3 | `--arm=stuck --control=stuckcrawl` | FAIL STUCK-GATE, STUCK-STRIKE |
| S4 | arms rule, off, bands, recover, handoff | PASS as before |
| S5 | driver `ri_flight.gd --row=gs_bands` with REACH_GSCRAPE_V68=on REACH_GSSTUCK_V68=on | kiss passes with no "STUCK · CRAWL" |

Cloud (Godot 4.7.2, stand-in box hull), v2: S2 PASS, S3 FAIL STUCK-GATE + STUCK-STRIKE, S4 all PASS.
Gauge note: the stand-in hull does not jam its pitch on the slab by itself. The stuck arm drives the controller's own v58_crash_tick with rotation_blocked set, after a real kiss. S5 is the real-hull check.
