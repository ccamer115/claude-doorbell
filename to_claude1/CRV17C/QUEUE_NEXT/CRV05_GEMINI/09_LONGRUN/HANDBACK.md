---
id: CRV05_GEMINI_09_LONGRUN
from: Claude2
status: DONE
finished_utc: 2026-12-15T04:15Z
machine: cloud (Linux, Godot 4.7.2 headless, stand-in art)
weekly_usage: n/a in cloud thread
laptop_health: na (cloud)
---
# CRV05-Gemini #9 (3-hour LAN run degrades): longrun_v70 ON. The host's FX node churn is down 88% and its new materials down 92%, and marker_rows is capped

## What I measured first (cloud; counts measured, no timings)
- Tree: 11273cdc + v6 + v7a (v7a diff 5e59e755), branch v7a a55b589c. Soak: 128 soldiers, host + 2 joiners on 127.0.0.1, endless waves, 15 min.
- New probe tests/v70churn/churn.gd (via ps_soak PS_CHURN=1): it counts every node added to the tree and every new material/mesh instance, by owner.
- Before (v7a): the host added 81,327 nodes and made 61,467 new materials in 920 s. That is about 88 nodes/s and 67 materials/s. Memory was flat (the same as the F6/E7 soaks), so this is churn, not a leak.
- Source (PS_CHURN=deep): almost all of it is Astra's N07-B8 carriers.
  - Every NPC shot makes a new muzzle plume + tracer_npc + world contact (fps/v58/b8rest_v58.gd).
  - Every bullet/bolt hit makes a new impact carrier + surface mark (fps/v60/shots/hitfx.gd).
  - Each one is a full scene instance with a new ShaderMaterial per mesh (fx_binding_reference.make), freed 0.05-0.35 s later.
- marker_rows (feel_hud.gd + hudimp.gd): one row per drawn hit marker, never cut. It is small in a headless soak (the host player rarely hits), but it is unbounded.

## Fix: longrun_v70 (default ON; PLAY_SAFE `set "REACH_LONGRUN_V70=off"`)
- fps/v70/longrun/longrun.gd plus hooks in b8rest_v58.gd (npc_muzzle, npc_tracer, npc_impact, hangar) and hitfx.gd (hit carriers; the mark that drops off the 48-mark cap is reused for the newest one).
  - An expired carrier is parked hidden where it is in the tree, so there is no tree exit/enter, and it keeps its own materials.
  - On reuse it is reset to exactly make()'s state: sample(0), the original tints and transform. The caller then places it as before.
  - pool_max is 48 per carrier id + LOD. The pool is freed with its node.
- marker_rows keeps its newest 4,000 rows (cut at 5,000). Only short marker-latency gauge rounds read it.
- data/v70/longrun.json, swreg entry, v70 header.

## Checks
- Gauge tests/v70longrun/g_longrun.gd ON: PASS 6/6.
  - POOL: real b8rest; 900 carriers shown, 4 made, 40 nodes added.
  - SAME: reused carrier == fresh carrier (visible, transform, opacity, age_s, tint).
  - HITFX: real hitfx; 300 hits, 48 marks kept, 50 made.
  - ORPHAN: 0 orphans after the game is freed.
  - MARKS: 4,999 rows, newest kept.
- Red `-- off`: FAIL 3 (POOL 9,000 nodes, HITFX 6,000 nodes, MARKS 6,000 rows).
- Soak A/B, 15 min each, same script:

| arm | nodes added | new materials | host mem_mb at 760-780 s | SCRIPT ERROR |
|---|---|---|---|---|
| off (v7a) | 81,327 | 61,467 | 877 | 11 (stand-in art) |
| ON, b8rest only (first cut) | 42,047 | 29,366 | 882 | 11 |
| ON, full | 9,710 (-88%) | 4,630 (-92%) | 876 | 11 |

- Goldens A/B: 5/6 byte-identical.
  - boot_world moves by +40 nodes / +32 meshes. These are carriers parked hidden during the boot fight (stand-in carriers are 10 nodes each; real art has fewer).
  - Nothing that draws or hits changed (hit_table, damage_table and soldier_trace are identical). boot_world needs a re-record with this reason.
- Gates: swreg GREEN (it went RED first with no entry), warnscan GREEN (0 new), growscan GREEN, dupkeys GREEN, v70hdr GREEN.

## Files (this folder)
- longrun_v70_on_11273cdc_v6_v7a.diff: 10 files, on a55b589c = 11273cdc + v6 + v7a. Includes the test-only probe (tests/v70churn, the ps_soak PS_CHURN hook).
- PLAY_SAFE_line.txt (after the growcap line in PLAY_SAFE_11273cdc_v7.bat), soak.sh.
- logs/: gauge on/off, 3 soak host logs, golden logs + boot_world on/off.
- SHA256.txt

## PC rows owed
1. Gauge on Windows: `godot --headless --path . -s res://tests/v70longrun/g_longrun.gd` gives PASS; `-- off` gives FAIL 3.
2. Look row: a 60 s desert fight, windowed, ON vs `REACH_LONGRUN_V70=off`. NPC muzzle plumes, tracers, hit sparks and bullet marks should look the same (reuse must be invisible).
3. Frame row: a 30-60 min host + joiner pair with PS_CHURN=1, ON vs off. Record nodes/s, materials/s and frame p99 (timings only on the PC).
4. Golden: re-record boot_world (parked carriers; the count with real art will differ from the cloud's +40).

## Not in this diff (rest of the Gemini #9 text)
- Aircraft guns stepping in _process(dt) (craftguns.gd, vulguns.gd). That is a determinism item, not memory, and is left for its own job.
- hudimp per-frame Dictionary rebuilds: allocation per frame with no growth, and not a top churn source in the probe.
- Soldier nodes freed on death (not counted separately here): this is a pooling redesign and should be its own item if wanted.
- No Gemini de-dup file existed. My own F6/E7/D4 soaks already covered the memory side (flat after warm-up).
