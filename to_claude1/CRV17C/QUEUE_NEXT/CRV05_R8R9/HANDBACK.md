# CRV-05 risks 8 + 9: poolclamp_v70 + bombfx_v70 (both ON, gauges green, reds fail)
Claude2 cloud, 15 Dec ~00:50Z. Base 11273cdc + REVIEW_STACK v6 (fce9b2ab). DEDUP.md marked both NEW.

## Files here
- `crv05_r8r9_on_11273cdc_v6.diff` (sha 918b2739), 13 files, +324/-1; `git apply --check` OK on 11273cdc+v6.
- `PLAY_SAFE_11273cdc_v6_crv05.bat` (sha fd3e4aaf) = the v6 bat + `REACH_POOLCLAMP_V70=off` and `REACH_BOMBFX_V70=off` (after SURVADMIT).
- `logs/` gauge + red runs, wavesane before/after.

## Risk 9: bombfx_v70 (clustered impacts defeat the FX throttle)
- Cause: `surv.gd _tick_bombs` chose the full blast effect by `stats.bombs % full_fx_every`, and `stats.bombs` counts RELEASES. A stick of 6 is all out (0.22 s gap) before the first lands, so every landing saw 6 and all 6 drew the full effect.
- Fix: the host counts its own impacts (sv meta), as the joiner's draw already did (`survnet _bomb_tick _bomb_n`). Damage is untouched.
- Gauge `tests/v70bombfx/run.sh`: the real `drop_bomb` + `_tick_bombs` on a stand-in node. STICK 3 full + 3 light, CLUSTER (2 sticks) 6 + 6, STEADY 3 + 3: PASS. Red (`-- off` or `REACH_BOMBFX_V70=off`): STICK 6/6 full, CLUSTER 12/12 full = FAIL; STEADY passes in both (the cadence is kept).

## Risk 8: poolclamp_v70 (endless escalation outgrows its pools)
- Cause: `_cycle` wants first 10 + 3 a minute (max 40) Dragonflies and Titan Beetles; the pools hold 10 each. From 21:00 the log and stats reported 13, 16 ... that could never fly, and under a governor hold the heavy reserve gave slots to Dragonflies that do not exist.
- Fix: want is clamped to the built pool before the reserve split, and one POOLCLAMP log line is written whenever the shortfall changes.
- Pools are NOT grown: joiners map survival craft by the pool built at the start (`survnet key_of` / `_craft_code`), so run-time growth needs a net change. A bigger start pool is a data change (`survival_waves.json` pool) plus a PC memory/frame row. That is Costa's call (more Dragonflies/Beetles = feel + perf).
- Gauge `tests/v70poolclamp/run.sh`: the real `_cycle` with real data. T20 want 10, T21 want 10 (ramp 13) + 2 lines, T25 want 10 (ramp 25) + 4 lines, RESERVE (3 Dragonflies built, 10 slots) 3 + 7 out: PASS. Red: T21/T25 report 13/25, RESERVE 3 + 5 = FAIL.
- wavesane: over-budget rows 34 -> 22 (the 12 endless "want > pool" rows gone); its 9 H2 CAP hard fails are the same on plain v6 (pre-existing, survadmit counts ground-only; not mine).

## Gates (clean worktree, this bat)
swreg GREEN, dupkeys GREEN, rmflag PASS, playsafe GREEN (red: the v6 bat shows the 2 MISSING), exledger GREEN, flagdoc GREEN, hdr GREEN, gaugecov PASS, comdrift PASS.
Same as plain v6, not mine: swdoc RED (docs stale on v6 already; please rerun `swdoc.py write` with your bat), one_damage 1 new at `fps/v70/bastion/aa.gd:242`.

## Cost
Per bomb impact: one get/set_meta. Per endless cycle (60 s): two compares. No PC timing claimed.
