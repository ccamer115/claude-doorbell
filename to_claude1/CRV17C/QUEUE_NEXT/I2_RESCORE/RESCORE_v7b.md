# I2 RESCORE: blind CRV-05 rubric on REVIEW_STACK v7b (cloud, 15 Dec 04:05Z)

**93 / 190 = 48.9 / 100.** Tree: plain cdd5b0f4 -> e7219965 -> 9eafa8af -> 11273cdc (RED/in diffs) + REVIEW_STACK_v6v7_on_11273cdc.diff (35c1a255) = v7b.
Method: the CRV-05 method (blind static source trace, path:line one-based at v7b, no Godot runs, failure cases are conditional deductions,
same 19 areas and the same scope line: Desert Firebase survival 26 Dec, AAA bar, PC host + 6 LAN clients + 200 live soldiers, legacy counts only for dead code/upkeep).
Four independent reviewers (areas 1-5, 6/7/8/10, 9/11/12/18, 13-17/19) were barred from /mnt/project-files. Their full reports, with 3-5 refs per area, are alongside:
A_areas_1-5.md, B_areas_6-8-10.md, C_areas_9-11-12-18.md, D_areas_13-17-19.md.
Blindness note: the coordinating thread saw the CRV-05 file's header (area names, scope, method) and, by accident, the first four rows of the Astra scorecard while extracting the area list. The reviewers saw none of it.
Spot-checked by me: per-peer forget() never called (confirmed), CPU-name wave profile (confirmed). The crash-path deadlock claim in area 14 is weakened: Godot's Mutex is recursive, so only a cross-thread crash while the log writer holds it is exposed. I left the score unchanged.

## Scorecard
| # | Area | /10 | One-line finding (detail + refs in the area file) |
|--:|:--|--:|:--|
| 1 | Architecture | 3 | Per-version lanes hooked into god routines (demo.gd _physics_process 610-673, director.gd step 906-1027); ~3,700 string load() calls; net "single door" bypassed (damage.gd:141, surv.gd:473, vehnet.gd:168) |
| 2 | Code craft | 3 | Same 15-line switch reader copied into 195 fps/v70 files; folded-switch dead branches (`if true:` brain_act.gd:189); untyped dict records |
| 3 | Calls | 4 | soldier_store.cpp:230-247 makes 5 Variant calls per soldier per tick; per-peer/per-vehicle load() + getenv in world.gd:556-618, vehnet.gd:410-524 |
| 4 | Tuning in data | 5 | Mostly data, but the survival cap has a code fallback of 60 against 80 in data (surv.gd:224), and there are hot-loop literals and a hard-coded desert roster (desert_map.gd:244) |
| 5 | Built for the full game | 4 | 7 seats fine; soldier cap 80, nothing reaches 200; whole-world snapshot to every peer (world.gd:699-835) |
| 6 | Performance engineering | 5 | Good budgets, but no NPC effect pooling (director.gd:641-678), per-call allocations, ~1,830 runtime load(), shader cache off (project.godot:46) |
| 7 | Memory | 6 | 16 caps added; 20k-row guess caps that trim by copying; 674 static containers; strike/flyin logs uncapped |
| 8 | Threading | 7 | Brain pool locks correctly; full copy under the lock in take(), 3 fixed workers, mixed bg/plain loads |
| 9 | Correctness and robustness | 6 | safe_buf decoding solid; freed-body ordering world.gd:561 and _rejoin 470-487; 203 switch readers fail OPEN on missing/corrupt JSON |
| 10 | Determinism | 6 | Seeded RNGs, but 3 ms wall-clock brain-answer timeout (brains.gd:79-92), wave budget picked by CPU name (surv.gd:944-952), no per-run seed |
| 11 | Networking | 6 | Seq/stale handling sound; no reconnect after START (session.gd:353-357), lanpick listens on all adapters (lanpick.gd:101), refused peers keep their slot, no HELLO deadline |
| 12 | Save safety | 7 | safe_cfg tmp+rename+version; no .tmp recovery, every slider move rewrites the file, values not type-checked |
| 13 | Built-in measuring | 4 | Heartbeat + overlay; no frame-ms percentiles, hitch counts, per-system times or per-peer RTT/loss; stallwatch.gd never loaded |
| 14 | Logging and crash trail | 5 | Good crash trail (ring, crash JSON, .prev); no levels, ~680 bare prints double as gauge verdicts; ring re-slices every line |
| 15 | Testing | 4 | ~2,150 gauges with reds, but CI never runs goldens or the 6-player hold; the v70 tier parser lets a summary line override SCRIPT ERROR (ci/v70_tier.py:56-61); tests preload deleted files |
| 16 | Dead code | 3 | 1,027 switches, 984 ON everywhere, 758 past expiry and the gate still GREEN; 141 game files carry *_CONTROL sabotage arms; legacy RTS reachable from app.tscn |
| 17 | Build and upkeep | 3 | export_presets.cfg still "V58 friend test build" and packs every lane's data (~230 MB); 915 register owners seeded by default; native DLLs not rebuildable from repo; STATE.md from 26 Nov |
| 18 | Net/cheat safety | 7 | Thorough host validation; replay key is joiner-chosen (ff3mfix.gd:69); budgets reset on rejoin because forget()/token keying missing; limits fail open |
| 19 | Files and secrets | 5 | No keys/emails; a personal user-profile path in ~211 files, some in exported JSON; root debris (stats.jsonl 3 MB, logs, _J50_FOLD), 30 MB JSON without LFS, a committed .pyc |

## Biggest remaining gaps = candidate fixes (points per effort first)
| # | Fix | Areas | Effort |
|--:|:--|:--|:--|
| 1 | Call the 5 dead per-peer forget()s on leave; key damage budgets + replay check to the machine token | 9, 18 | S |
| 2 | Security/guard switches fail CLOSED when their JSON is missing/corrupt; read env once | 9, 18 | S |
| 3 | Disconnect refused links (full / wrong proto); HELLO deadline; bind the picked adapter, not all | 11, 18 | S |
| 4 | v70 tier: SCRIPT ERROR always fails; add goldens (cloud-runnable 2-3) + six_hold to CI; gate for missing res:// preloads | 15 | S-M |
| 5 | Swreg gate goes RED on expired demo-path entries; fold the 984 always-ON switches in batches; strip *_CONTROL arms from shipping files (keep in tests) | 16, 17, 2 | L (batchable) |
| 6 | One shared switch reader (replace 195 copies) + delete folded `if true:` branches | 2, 16 | S |
| 7 | Demo-only export preset with include list and V70 metadata; refresh STATE.md/TELEMETRY.md; clean the repo root and personal paths in exported JSON; .gitignore __pycache__ | 17, 19 | S-M |
| 8 | Brain-answer miss tick-based not wall-clock; wave budget from data/env not CPU name; logged per-run seed | 10 | M |
| 9 | Pool NPC bolts/tracers/impacts; integer cache keys; per-tick load() through PerfLoad with a lint | 6, 3, 7 | M |
| 10 | Perf overlay with frame-ms p95/p99, hitch count, per-system ms, per-peer RTT/loss (add_custom_monitor) | 13 | M |
| 11 | Auto-rejoin after START with body held by token | 11 | M |
| 12 | Per-peer snapshot relevance + 200-soldier soak row with a frame gate (PC) | 5, 6 | L / PC |

## New reds (not seen in earlier work, for the tracker)
- forget() never called for netauth2/hitbudget/inputflood/chatrate/joinhit (session.gd:347 calls only NetRed2.forget): rejoin = full damage budget, state grows with peer churn.
- Switch readers fail open: a missing data/v70/<guard>.json silently turns a security guard off.
- ci/v70_tier.py verdict parser: a gauge summary "OK" outranks SCRIPT ERROR lines.
- swreg: 758 expired entries pass the gate.
- export_presets.cfg V58 label/version and all-lanes include.
- surv.gd:224 cap fallback 60 vs data 80.
