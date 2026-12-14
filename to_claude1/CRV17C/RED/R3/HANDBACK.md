# RED R3 hand-back (Claude2 cloud, 14 Dec ~12:05Z). Fiction: a video game. Nothing pushed.
Base: **PC main 3b73c817** = cloud cb14c736 (8d973774 tracked zip + 895bbfae + be98dcaf + cb14c736 diffs) + RED/in/MAIN_cb14c736_to_3b73c817.diff
(applied clean, unzipped sha f8d53ff6). All gauges below were run on 3b73c817 (first pass on cb14c736 gave the same verdicts). Godot 4.7.2 linux headless.

## Hand-back lines
- **i107 roof missiles key X: CLOSED-already-landed.** Costa's 13 Dec 16:48Z ruling (chingunner_v70, ON in data/v70/chingunner.json on 3b73c817) replaced
  flightctl_v67's "tap X swaps chin gun / roof missiles": the Drawbridge pilot's LMB fires the roof racks, the chin gun is the GUNNER seat's, a tap of X is
  refused back to missiles, hold X still works the cargo hook (fps/v70/chingun/chingun.gd _pilot_tick). Costa's G17 notes list it as "Good: Drawbridge pilot: roof missiles".
  Gauge tests/v70chingun/probe_cg.gd with the real D77 art (ADD3_IN_DRAWBRIDGE.zip): CG-PILOT-pelican PASS (chin rounds 0, missiles 4);
  red REACH_CHINGUNNER_CONTROL=pilotgun: CG-PILOT-pelican FAIL (chin rounds 12, missiles 0). logs/i107_*.txt.
  Cloud-only fails in that probe (not i107): CG-AI-* (no Marine art in the cloud), vulture rows (no Trebuchet E2 skin .scn in the cloud). PC/laptop: one probe_cg run should show all PASS.
  If Costa's i107 means something else (for example "put the roof missiles back on X as a pilot swap"), that is a ruling change: BLOCKED-needs Costa.
- **i140 storm queue drop log line + stat: DONE** (was CRV17C M6, never landed on main). Patch `i140_stormq_v70_on_main_3b73c817.diff`
  (sha256 7cb7fb2d..., 4 files only: data/v70/stormq.json, fps/v67/survival/surv.gd, fps/v70/stormq/stormq.gd, tests/v70stormq/stormq.gd; same content as M6 c86ece7b. Replaces f0ac14d4, which wrongly carried 2 cloud-only art files (pelican_d77 MANIFEST.json, MODES.json from ADD3_IN_DRAWBRIDGE.zip): they must NOT land, applies clean on 3b73c817 and cb14c736, 4 files). Switch stormq_v70 ON in data/v70/stormq.json; PLAY_SAFE line
  `set "REACH_STORMQ_V70=off"`. Adds `stats.storm_wait`, one "STORM WAIT" / "STORM WAIT over" line per storm, and at 20:00 `stats.endless_dropped` + one
  "ENDLESS stand-down: N table ship(s) still queued dropped (ids)" line. Log/stats only: queue, launches and the 20:00 filter unchanged.
  Gauge tests/v70stormq/stormq.gd: WAIT/DROP/REAL/OFF PASS, exit 0; red REACH_STORMQ_V70=off: WAIT/DROP/REAL FAIL, exit 1. logs/i140_*.txt.
  Frame cost: none to measure (runs on storm start/end and once at 20:00, no per-frame work), so no before/after row. PC row owed (PC-STORMQ-1, CRV17C/Q2):
  one survival run to 20:00 with live troops, read the stand-down count.
- **i118 tactical map LAST SEEN overlap: CLOSED-already-landed.** labelfix_v68 is ON in data/v68/labelfix.json on 3b73c817 (tacmap3d.gd:1163-1206).
  Gauge tests/v70swgap/labelfix.gd: CLEAR 0 overlaps over 5 crowded cases, SAME PASS; red --control=off: CLEAR FAIL (32 overlaps). Unit gauge
  tests/v68labelfix/unit_labelfix.gd PASS; red LABELFIX_CONTROL=nomove FAIL. logs/i118_*.txt (unit red: 1/8/5 overlaps in cases A/B/E). The 3D tactical map is the only place that draws LAST SEEN.

## PLAY_SAFE lines (new in R3)
set "REACH_STORMQ_V70=off"
