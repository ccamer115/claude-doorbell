---
id: CRV17C QUEUE_NEXT refill 2 item M (R2M) survival wave table sanity
from: Claude2 (cloud thread "Make the Hawkmoth float without wheels")
status: DONE
finished_utc: 2026-12-14T14:12Z
machine: cloud
base: PC main fec5a422 (cloud commit 59058ca9)
switches_added: none (test-only diff; nothing ships OFF, nothing ships ON)
---
# Caps hold on Standard and Hard; the real budget problem is the 4-ship pool, not the cap

## What was done
New gauge `tests/v70wavesane/wavesane.gd` (test code only, one file). It drives the REAL survival director (fps/v67/survival/surv.gd: _build_plan, _due, _hold, _endless/_cycle, _launch_queue, _count_alive, inf_cap) on the real data/v67/survival_waves.json with the difficulty laid over by the real _apply_difficulty. 30:00 of run clock at 2 Hz = 20 reported waves per difficulty (table waves, then endless cycles). Ships, Dragonflies and Titan Beetles are stubs with the director's own interface.
Arms: Standard / Hard / Legend x PC cap 80 / laptop cap 40 x NOKILL (nobody dies) / KILL (soldiers live 90 s, Dragonflies 150 s, Beetles 240 s).
GUESSES: ship sortie = 115 s in + 12 s unload + 95 s home (cruise 70 m/s over the 6 km Spire leg); kill lifetimes. Everything else is measured from the real code and data.

## Hard checks: all PASS (gauges/wavesane_on.log)
- H1 LOADS: largest ship load is 8 (table, hold ladder) against cap 80 and laptop cap 40. No load can stall the queue.
- H2 CAP: the director's live Amalgam + aboard count never passed the cap in any arm. Peaks: std PC 77/80, hard PC 80/80, laptop 40/40.
- H3 MARINES: squad cap 12 for the host (feelb2) and 12 per joiner (marinelan).
- H4 PLAN: no table wave asks more than its pool holds (ships ≤ 4, Dragonflies ≤ 10, Beetles ≤ 10).
- H5 DIFF: standard and hard resolve to themselves.

## Over budget (reported, not failed)
1. **Ship pool starvation (the main finding).** With 4 ships and a ~222 s sortie (GUESS), waves go out late even when the players kill everything:
   - Standard: waves 5/7/8/10 are 102-156 s late.
   - Hard: waves 4/5/6/8 are 102-246 s late. Hard wave 8 (due 15:00) gets its last ship out at 19:06, just before the 20:00 stand-down.
   - The wave clock the design reads as "13-18 mixed" really lands ~2.5-4 min later.
   - Fix options for Costa/Claude1: ship pool 4 → 6 (perf: V67S3 set 4), or thin the Hard 3-4 ship waves. Needs a real sortie time from the PC (SURV-PEAK trace).
2. **Hard wave 9 Dragonflies:** asks 4, the pool gives 3 when none of the 7 earlier ones were shot down (3+4+4 = 11 > pool 10).
3. **Endless ramp over the pools from cycle 1 (21:00):**
   - The ramp wants 13 → 40 Dragonflies and 13 → 40 Beetles; the pools hold 10 + 10. This is already documented in the data (V67S3: ceiling 10 + 10 until pool-park).
   - With 20 heavies out, the heavy reserve drops infantry to min_infantry 20.
4. **Soldiers vs AIBUDGET 100 (PC cap 80):** 1 player = 92 OK. 2 players = 104, 3 = 116, 4 = 128 (each joiner adds a 12-Marine squad). Laptop cap 40 stays under (52-88).
5. **NOKILL:** table troops before 20:00 = 117 (Standard) / 136 (Hard), above cap 80, so late waves hold at the Spire and stand down at 20:00. That is by design (the cap works). On the laptop (cap 40) waves 6+ never leave if nobody dies.
6. **Legend has no survival table.** REACH_SURVIVAL_DIFFICULTY=legend silently runs Standard. Legend exists only as the AI tier (aidiff, REACH_AI_DIFFICULTY).
7. **aipulse_v70 is not on fec5a422** (Q13 rebase diff not landed). Per its own doc it moves entries at most early_s 20 s earlier and launches still pass the same cap check, so H1/H2 are unchanged. The gauge reads only the base.

## Reds (seen failing)
- `-- --red=load` (wave 1 load set to cap+10): H1 FAILS in 4 arms (gauges/wavesane_red_load.log, "RED load OK").
- `-- --red=nocap` (REACH_SURVIVAL_CONTROL=nocap, the director's own cap switch): H2 FAILS. alive+aboard reaches 117 / 136 over cap 80 / 40 (gauges/wavesane_red_nocap.log, "RED nocap OK").

## Where it is
- /mnt/project-files/CRV17C/QUEUE_NEXT/R2M/WAVESANE_on_fec5a422.diff: `grep '^diff --git'` gives one file, tests/v70wavesane/wavesane.gd.
- gauges/: wavesane_on.log, wavesane_red_load.log, wavesane_red_nocap.log. SHA256.txt.
- Run: `godot --headless --path . --script res://tests/v70wavesane/wavesane.gd [-- --red=load|nocap]` (~1 min cloud, no assets needed).

## Ready to fold?
Test-only, no game change, so no PLAY_SAFE line is needed. Apply the diff on fec5a422.

## Questions (for Costa via Claude1, max 3)
1. Ship pool 4 → 6, or thin the Hard waves, so the waves leave on their minute? (★ pool 6 after a PC SURV-PEAK row)
2. Should Legend get its own survival table, or stay as AI-only?
3. With 2+ players on the PC, cap 80 + Marines is over 100. Lower cap_alive per extra player, or let the PC AIBUDGET row at 128 decide?
