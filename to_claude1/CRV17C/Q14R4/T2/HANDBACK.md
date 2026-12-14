---
id: QUEUE_NEXT refill 4 T2 (unbounded-growth scan)
from: Claude2 (cloud thread "Find and cap unbounded memory growth")
status: DONE (merged revision 14 Dec ~18:30Z: caps_v70 + smlogcap_v70 folded in)
finished_utc: see STATUS.md
machine: cloud
base: PC main fec5a422 + REVIEW_STACK_on_fec5a422.diff (136 commits), plus caps_v70 and tilecap_v70 from R3_17_HOSTMEM
weekly_usage: not visible from a thread
laptop_health: na (cloud only)
---
# MERGED REVISION (18:30Z): growcap_v70 now also carries caps_v70 and smlogcap_v70, one switch, one PLAY_SAFE line `set "REACH_GROWCAP_V70=off"`
- Supersedes list + which diff to apply: SUPERSEDES.md. Diffs: growcap_v70_MERGED_on_3eef2676.diff (sha e4735b91; applies on 3eef2676 and 3eef2676+tilecap),
  growcap_v70_MERGED_swap_from_caps_smlogcap.diff (sha 0defc63a; for a stack that already has caps + smlogcap). Old 12-cap diff moved to old_unmerged/.
- New rows: G13 squad_v58 tracks (keep 20,000), G14 surv _stale_mark (freed ids every prune_s), G15 weapon_sm log (keep 2,000). Same numbers as caps / smlogcap.
- Gauge: one gauge, one row per cap: ON **PASS 14/14**; red `-- off` **FAIL 6** (L1, L3, D1, D5, T13, S15). S15 runs 5,000 refused moves through the real
  weapon_sm.go(); M14 runs the real surv._stale 400 steps with and without the prune (90 vs 90 same answers). logs/merged/.
- swreg entry added (15 files), caps/smlogcap entries gone: swreg check GREEN.
- Warnings: warnscan found 5 new (4 integer_division, 1 shadowed "tr") in growcap.gd and the gauge; all fixed (int(x / n.0) on non-negative ints = same
  value). warnscan gate GREEN (0 new).
- growscan: gate scope now also covers the 6 older files holding a hook (arms, b8rest, squad_v58, vfx2 host, state_guard, weapon_sm); 7 new baseline rows
  with reasons (2 FOLLOW-UP: vfx2 host tank/u3 proxy fx per vehicle ever fired). GREEN; red = drop the G6 hook -> RED exit 1.
- parse_check (14 files incl. surv.gd, weapon_sm.gd): all OK. Goldens not rerun after the merge (pre-merge on/off 6/6 identical; the 3 new hooks are
  log/list caps far above golden-round sizes and a freed-id prune).

# growcap_v70: 12 more collections that only grew are bounded (default ON), and a growscan gate stops new ones

## What was done (measured vs guessed)
- **Scan:** tools/v70/growscan/growscan.py report over fps/ + client/: 506 member collections grow with no erase, clear, pop, slice, reassign or
  bounding helper on any path. The ones on the game's live paths were read by hand and ranked (RANKED.md). Rates are MEASURED where the
  R3_17 deep scan counted them (director kills +1,518 / 8 min, arms seen_dead +253 / 8 min) and GUESSED from the code path otherwise.
- **Fix (growcap_v70, one switch, fps/v70/growcap/growcap.gd, data/v70/growcap.json):** 12 hooks, each one line plus a preload.
  - LOGS keep their newest rows, cut in one slice past keep x 1.25: director.gd kills (20,000), vfx2/host.gd ledger (4,000; nothing reads it),
    squad_v58.gd log_lines (20,000), squad_pilot.gd log_lines (20,000), vehsweep/missiles.gd log_rows (2,000; nothing reads it).
  - DEAD KEYS go every 10 s: freed instance ids in arms_v58 seen_dead and _v59_run, state_guard last_good, tacmap3d vside, crash/mgr
    disabled_fx; b8rest last_muzzle entries at least npc_muzzle_gap_s old (they answer exactly like no entry, and _clock only grows).
  - **Biggest find, G11: perf68_node.gd shadow_list + veh_seen** (shadowcut_v68, ON). One row per mesh part of every vehicle ever seen.
    Freed parts were skipped but never removed, and the walk's per-frame count is size / 15, so dead rows also cost CPU as a match goes on.
    On: at each wrap of the walk, rows of freed parts and freed vehicle keys go; live rows keep their order.
  - **Nothing in use is ever dropped:** a freed object's instance id never comes back, so no later lookup can hit an erased key; log trims
    only drop the oldest rows of lists that tests read after short rounds (far under the caps).
- **Not redone:** sharecap, caps (tracks, _stale_mark), tilecap, particles, pending_orders, netcap/netring/reapcap histories (RANKED.md).

## Checks run (each with a red)
- Gauge tests/v70growcap/g_growcap.gd: ON **PASS 10/10** (L1/L3 logs bounded with the newest rows kept in place, L2 untouched under the line,
  H1 all 12 hooks + preloads present, D1 freed key erased / live kept, D2 arms seen_dead gives the same 3,000 answers with a prune every
  step as with none, D3 b8rest gives the same 5,000 answers with prune_older every call, D4 rate limit, D5 perf68 list: 30 rows -> 15 live
  rows in order). **RED `-- off`: FAIL 4** (L1 26,000 kept, L3 26,000, D1 freed key kept, D5 30 rows kept). logs/gauge_on.txt, gauge_red_off.txt.
- Parse check tests/v70growcap/parse_check.gd: all 12 touched files compile; red (a syntax error planted in growcap.gd) FAILs. logs/parse_check.txt.
- **growscan gate** (tools/v70/growscan/growscan.py check, scope fps/merge02 + fps/v66..v70, baseline.tsv with a written reason per row):
  GREEN (149 rows, 0 new). RED: a planted file with one append-only member -> "new unbounded member", exit 1. logs/growscan_check_*.txt.
- Goldens, data flag on vs off (run_golden strips REACH_* env, so the arm is the data flag), cloud tree with stand-in soldier models and
  baked nav: **6/6 dumps byte-identical** (soldier_trace 36 KB, damage_table 17 KB, hit_table 9 KB, wave_schedule, boot_world, flight_tape;
  logs/golden_ab_compare.txt). Verdicts against the PC golden files mean nothing in the cloud (stand-in models); the on/off compare is the check.
- **MEMORY_STATIC A/B**, host + 1 joiner, survival (SURVIVAL_JOIN.bat env), 600 s of fight, sharecap + caps + tilecap ON in both arms,
  stand-in soldier models (tests/v70growcap/gc_pair.sh; logs/pair_*_host.txt, pair_summary.txt):

  | arm | MEMORY_STATIC start -> t 620 s | kills | seen_dead | _v59_run | last_muzzle | shadow_list rows |
  |---|---|---|---|---|---|---|
  | growcap ON | 807 -> 834 MB | 46 | 0 | 7 | 2 | 2,263 (32 dead rows dropped) |
  | growcap OFF | 815 -> 834 MB | 43 | 43 | 48 | 29 | 2,295 |

  MEASURED: same memory within noise over 10 minutes; OFF keeps every dead key, ON keeps only live ones. These are long-night hygiene
  (KB to a few MB per hour each), not a second big leak: the cloud fight is light (46 kills in 10 min vs 1,518 in 8 min on the R3_17 rig).

## Where it is
- /mnt/project-files/CRV17C/Q14R4/T2/growcap_v70_on_REVIEW_STACK.diff (sha in SHA256.txt; 20 files, +734). `git apply --check` clean on
  the REVIEW_STACK tree with or without caps_v70/tilecap_v70. It does not apply on plain fec5a422 (it needs the stack).
- RANKED.md (ranked list, 12 fixed + 8 small follow-ups), logs/.

## Ready to fold in (steps)
1. `git apply growcap_v70_on_REVIEW_STACK.diff` on the stack tree. It adds data/v70/growcap.json (flag true) and the swreg entry.
2. PLAY_SAFE.bat line: `set "REACH_GROWCAP_V70=off"`.
3. Gates: `godot --headless --path . --script res://tests/v70growcap/g_growcap.gd` (exit 0), red `... -- off` (exit 1);
   `python -I tools/v70/growscan/growscan.py check` (GREEN). Note: swreg check on stack + caps is RED today on **caps_v70** (that diff has no
   swreg entry); growcap_v70 has its entry.
4. PC row owed: a 30-min LAN host + joiner with growcap ON vs REACH_GROWCAP_V70=off, PSH GROWCAP census (PS_GROWCAP=1) + MEMORY_STATIC,
   and a frame row for the shadow walk late in a long match (perf68 cost should stop creeping with ON).

## Questions / blockers
- None blocking. Follow-ups 13-20 in RANKED.md are small; session.gd round_trips (13) is a net file, so it is left to the netcap owner.

## Proposed next job
- Fold follow-ups 13-15 into growcap (round_trips trim, spread_v571 cool_until and squad.gd speaker_last via prune_older) after the review.
