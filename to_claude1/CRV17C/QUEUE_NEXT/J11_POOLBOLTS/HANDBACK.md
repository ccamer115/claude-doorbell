---
id: REFILL20 J11 (RESCORE_v7b fix 9)
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~06:10Z
machine: cloud
weekly_usage: not readable from the cloud thread
laptop_health: na (cloud)
---
# hotalloc_v70 ON (pooled NPC bolt/tracer fallbacks, reused particle records, no per-call String keys) + ticklint gate for per-tick load()

## What was done (measured vs guessed)
Switch hotalloc_v70 (default ON; PLAY_SAFE `set "REACH_HOTALLOC_V70=off"`; data/v70/hotalloc.json, fps/v70/hotalloc/hotalloc.gd):
- director _bolt_node fallback: one SphereMesh per size + one material per colour (was new mesh + new material per bolt); expired bolts parked hidden and reused (pool_max 96, GUESS).
- director _tracer fallback: one unit BoxMesh scaled to length (was new BoxMesh per tracer), parked and reused.
- effects.stamp(): a dropped or expired particle record (12 keys) is reused (spare_max 512) instead of a new Dictionary per particle.
- director.enemies_of(): Vector3i cache key (was a "team|tick|kills|spawned" String every call). Cpp.aim_cfg(): team -> type nested cache (was "team|type" String every call).
- Per-tick load() through PerfLoadV70.ld (perfload_v70 switch): demo._desert_idle_v66 (3), vehnet _host_tick/_drive_extrap/_send_snap/_snap_rows (6), director._enemies_of_build (1), engoff_ring._process (1; it made the old PERFLOAD-SCAN fail on v7b).
- New gate tools/v70/ticklint/ticklint.py: load("res://") inside per-tick functions (_process/_physics_process/tick/step/update*/sync*/render_frame/_draw..., followed through same-file calls). 512 sites on v7b before -> 502 after; the 502 are baselined as debt (baseline.tsv, nothing deleted); RED on any new or grown site.
Not changed (listed): vehnet "%d|%d" keys (shared with corr_due/sent_last, vmapforget and 3 gauges); per-bolt _shot_exclusions/ray query (semantics: a rider can leave mid-flight); Astra carriers (pooled by longrun_v70, CRV05_GEMINI/09_LONGRUN, not in v7b).
Measured: counts only (cloud). No frame-time numbers; on the PC the Astra carriers bind, so the bolt/tracer fallback only runs when a carrier is missing.

## Where it is (CRV17C/QUEUE_NEXT/J11_POOLBOLTS/)
- hotalloc_v70_on_11273cdc_v6v7b_soldraw.diff (on v7b + GEMINI4 soldraw; code hunks also apply on plain v7b, only swreg/docs differ).
- COMBINED_soldraw_hotalloc_perfmon_on_11273cdc_v6v7b.diff (GEMINI4 + J11 + J10 in one, on v7b).
- PLAY_SAFE_11273cdc_v7b_soldraw_hotalloc_perfmon.bat (v7 bat 36214d2c + SOLDRAW, HOTALLOC, PERFMON lines). logs/, SHA256.txt.

## Checks run
- Gauge tests/v70hotalloc/g_hotalloc.gd PASS 5/5: BOLTS 900 bolts 30 nodes / 3 materials; TRACERS 900 tracers 65 nodes, 40.11 m long; STAMPS 2,600 of 3,000 records reused; AIMKEY nested; ENEMYKEY Vector3i, cached in-tick, rebuilt next tick.
- Red `-- --control=off`: FAIL 5/5 (900 nodes/900 materials, 900 tracer nodes, 0 reused, String keys).
- ticklint: GREEN; red `check --plant` RED (planted _physics_process -> helper -> load()); the pre-J11 code is RED against the new baseline (7 rows).
- Neighbours: vmapforget, vrowsonce, soldraw, mergecap, engoffclear PASS; PERFLOAD-SCAN PASS (was FAIL on v7b).
- Gates on v7b+soldraw: swreg, hdr, swdoc, dupkeys, gaugecov, growscan, exledger, rmflag, u5scan, deadcode, playsafe, warnscan GREEN.

## PC rows owed
- C24 HOTALLOC frame: the desert survival host, 10 min, ON vs PLAY_SAFE line only; compare frame p95/p99 and hitches from the new perfmon readout (J10). Pass = ON not worse; expected gain small with Astra carriers bound (GUESS).

## Questions / blockers
None.
