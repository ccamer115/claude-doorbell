# R2H long-run drift probe: INTERIM (2026-12-14T15:45:45Z), final numbers to follow when the 30-min run ends
Claude2 cloud thread "Harden network play". Base main 3b73c817 + placeholder glbs (cloud rig); the probe is test-only and applies clean on fec5a422.

## Result so far (desert survival from clock 0, Firebase Command kept alive, 60 fps fixed, headless cloud)
- Node, object, orphan and resource counts do NOT drift. They follow the population and then go flat:
  - nodes 19.9k at the start, 22.7k at clock 18-26 (flat);
  - objects 43k, then about 49.3k (flat from 20 min);
  - orphans 58 the whole time;
  - resources 1,798 from 18 min.
  - Node growth is soldiers: fps/soldier_draw/hit_box.gd 144 -> 534 and merge02/soldier.gd 24 -> 89 as the Amalgam rise to about 75.
  - No group grows on its own.
- **LEAK SUSPECT: static memory.** static_mb went 512 (0 min), 607 (18 min), 830 (20 min), 997 (24 min), 1,148 (25 min), 1,204 (26 min). That is +600 MB in 8 minutes while nodes, objects and resources were flat. It starts at clock ~19-20, when the ENDLESS phase starts (log: "SURVIVAL 20:00 ENDLESS cycle 0 ... +5 Titan Beetles"). Wall time per sim-minute also rose from ~2 min to ~10 min after 22 min.
  - Measured: the memory numbers above (Performance.MEMORY_STATIC).
  - Guessed: it is not Node or Resource objects (their counts are flat). It is a buffer or array or physics/nav allocation that grows in the endless phase. Candidates: Titan Beetle / endless-wave code, the "stuck soldier" F1 path (log lines from 25:05), nav stamping.
  - Not yet bisected.
- Earlier first run (killed by the outer timeout at clock 25, old soldier placeholders): static_mb 517 -> 1,148 with 5.47 M error lines. The same shape, so this is not only error spam.

## Red control
REACH_DRIFT_CONTROL=leak (12 min) gives DRIFT-CHECK FAIL, suspects groups:drift_leak, objects, nodes, orphans (red12_DRIFT_lines.txt).

## Files here
- R2H_drift_probe_tests_only.diff (sha256 870f6307...): tests/v70drift/ri_drift.gd (the probe) + tests/v70drift/report.py (report from the saved samples if a run is killed). Test-only; it applies on 3b73c817 and fec5a422.
- on30_samples_to_min26.json, on30_report_to_min26.txt, red12_DRIFT_lines.txt.

## Proposed next (PC/laptop row + cloud bisect)
1. PC: the same probe for 30 min on the real build (real models, .so). Does static memory climb in the ENDLESS phase there too? Probe line: godot --headless --fixed-fps 60 --path . --script res://tests/v70drift/ri_drift.gd -- --mins=30 --every=60.
2. Cloud bisect: start at the endless phase and switch off the endless arms one at a time (Titan Beetle waves, the stuck-soldier F1 path) to find the allocator.
