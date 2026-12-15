# AA4 — per-frame allocation churn (refill 35, Claude2 cloud, 15 Dec)

**Result:** the 200-soldier desert fight made ~14,000 heap allocations a physics tick. Two fixes, both ON, cut **~2,100 a tick (~15%)**
with the same fight (shots 2831, kills 67 every run) and goldens 6/6 SAME. Cloud frame readout 17.65 -> 17.06 ms (shared cloud CPU:
a readout, not a timing; **PC row owed**).

## How it was measured
- `tests/v70hotload/mcount.c` = LD_PRELOAD shim counting malloc/calloc/realloc. GDScript reads the count with
  `int(OS.get_environment("REACH_MCOUNT"))`; `MCOUNT_REPORT=1` prints the whole-run total at exit.
- Fight: `tests/v66desert/des_skirmish.gd -- --n=200 --secs=60 --seed=1 --fight` (the `--fight` flag is in the JOLT71_PC diff, not in v7d).
- Scratch probes (in `logs/probe_scripts/`, NOT in the diff): per-function wrappers, and per-site counters for load(), `{}` defaults and
  `in [..]` literals.

## Top 5 allocators (per tick, fight, cloud)
| # | Allocator | per tick | Fixed? |
|---|---|---|---|
| 1 | Repeat `load("res://...")` of already-loaded scripts in AI helpers (107 calls a tick x 15 allocs) | ~1,600 | **YES: hotload_v70** |
| 2 | Brain perceive (near list, belief reads, sight batch) | ~1,670 | partly (its `{}` reads, fix 2); rest = C++ lane (Z_PERCEPTION) |
| 3 | Bolt step (ray result dict ~21 per bolt, near-miss grid rebuilt per tick) | ~1,320 | no: engine ray dict; grid-keep tried and dropped (saved ~2 a call) |
| 4 | Shots (`_fire_tick` -> `fire_shot`) | ~1,010 | no (real work) |
| 5 | Path moves (`_move_to`, path + legs) | ~960 | no (real work) |
| - | Fresh `{}` read defaults (16 hot sites) | ~400 | **YES: readdef_v70** |
| - | Per-call env reads of 4 gauge controls | ~170 | no: a gauge sets one at runtime (tests/v70turnhold) |
| - | `x in [..]` array literals | ~150 | no (small) |

## The fixes
1. **hotload_v70** (`fps/v70/hotload/hotload.gd`, data `data/v70/hotload.json`): 43 load() calls at 30 file/script pairs (every site the
   fight counted, plus the same script's other loads in those files) go through `ld()`, which keeps the script. Same resource as load().
   Measured 17 allocs a call -> 0. Fight: **-1,650 allocs a tick** (A/B with readdef off).
2. **readdef_v70** (`fps/v70/readdef/readdef.gd`, data `data/v70/readdef.json`): 16 read-only `get(k, {})` sites use `d()`, one shared
   read-only const. Saves one alloc per call. Fight: **-290 to -470 allocs a tick** (A/B either way round). The scan checks every `d()` is
   read straight through (`.get`/`.has`), so the read-only Dictionary is never written.

Both readers use SwReadV70.flag (swcopy gate). PLAY_SAFE lines: `set "REACH_HOTLOAD_V70=off"`, `set "REACH_READDEF_V70=off"`
(bat `PLAY_SAFE_40c89b29_v7d_AA4.bat` = v7d bat + those 2 lines, CRLF).

## Numbers (whole-run allocation totals, same seed; logs/fight_ab_*)
| hotload | readdef | total allocs | shots/kills |
|---|---|---|---|
| off | off | 67,561,610 | 2831/67 |
| on | off | 61,629,296 | 2831/67 |
| off | on | 66,530,705 | 2831/67 |
| on | on | 59,935,696 | 2831/67 |

Both on vs both off: -7,625,914 over 3,600 ticks = **-2,118 a tick**. Serial frame readout (logs/fight_ms_serial_*): off 17.92 / 17.37 ms,
on 17.00 / 17.12 ms (cloud, shared: readout only).

## Checks
- Gauges: `tests/v70hotload/run.sh` PASS (H1-H5; red 1 env off FAIL, red 2 one site put back FAIL);
  `tests/v70readdef/run.sh` PASS (R1-R4; red 1 env off FAIL, red 2 perceive site put back FAIL). H5/R4 need cc (they build the shim).
- Goldens 6/6 SAME vs v7d dumps (rc 4 = cloud NOTRUN rows from missing art, as base).
- Gates (U6 `ci/v70_gates.py`, v7d tree + AA4 bat): 40/41 PASS; envonce n/a (that tool is in U6_ENVREAD, not on v7d).

## Apply
- `AA4_hotload_readdef_on_v7d.diff` (sha256 4efd431f630b..., 54 files) = branch aa4 318ef675 on v7d 05cac3b0. Applies clean on v7d.
- On top of X3 or U6: `git apply --exclude=data/v70/envgate_names.json --exclude=docs/v70_switch_manual.md --exclude=docs/v70_switch_manual.tsv --exclude=docs/v70_switches.md <diff>`
  (checked clean on both), then regenerate: v70hdr write, swdoc write, swman write (--pcrows docs/v70_pc_rows.tsv), envgate build with the stacked bat.

## PC row owed
AIBUDGET-DESERT exclusive (or the fight with `--perf`) with the PLAY_SAFE pair: `REACH_HOTLOAD_V70` + `REACH_READDEF_V70` on vs off, frame mean + p95.
